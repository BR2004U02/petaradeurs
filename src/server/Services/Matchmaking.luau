--[[
	Matchmaking : file d'attente partagée entre tous les serveurs de lobby,
	téléportation vers des serveurs réservés, remplissage des parties en cours
	et parties privées par code.
	Fonctionne avec MemoryStoreService (rapide, données temporaires) :
	- MM_Queue  : groupes qui cherchent une partie (clé = groupe) ;
	- MM_Open   : parties en cours qui ont de la place (clé = JobId du serveur de partie) ;
	- MM_Assign : destination trouvée pour un groupe (clé = groupe) ;
	- MM_Lock   : élit un seul serveur « chef d'orchestre » qui fait les plans ;
	- MM_Codes  : codes de parties privées.
	Rôle "single" (Studio, places pas configurées) : ce module ne fait rien.
]]

local MemoryStoreService = game:GetService("MemoryStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Places = require(Shared.Places)
local MatchPlanner = require(Shared.MatchPlanner)
local Modes = require(Shared.Modes)
local PartyService = require(script.Parent.PartyService)

local Matchmaking = {}

local MM = Config.Matchmaking
local notifyRemote = Net.get("Notify")
local gameState = Net.gameState()

local assignMap, lockMap, codeMap
local modeMaps: { [string]: { queue: any, open: any } } = {}
local searching: { [string]: { leader: Player, since: number, refreshed: number, mode: string } } = {}
local matchInfo = { code = nil :: string?, private = false, mode = nil :: string? }

-- Une file et une liste de parties ouvertes par mode.
local function mapsFor(mode: string)
	local maps = modeMaps[mode]
	if not maps then
		maps = {
			queue = MemoryStoreService:GetSortedMap("MM_Queue_" .. mode),
			open = MemoryStoreService:GetSortedMap("MM_Open_" .. mode),
		}
		modeMaps[mode] = maps
	end
	return maps
end

-- Mode choisi par le chef du groupe, s'il est jouable maintenant.
function Matchmaking.modeOf(player: Player): string
	local choice = player:GetAttribute("ModeChoice")
	return if Modes.available(choice) then choice :: string else Modes.Default
end

-- Mode du serveur de partie (reçu à la téléportation).
function Matchmaking.serverMode(): string?
	return matchInfo.mode
end

local function notify(player: Player, text: string)
	notifyRemote:FireClient(player, text)
end

local function safe(label: string, fn: () -> any): (boolean, any)
	local ok, result = pcall(fn)
	if not ok then
		warn("[Pétaradeurs] Matchmaking", label, result)
	end
	return ok, result
end

----------------------------------------------------------------------
-- Téléportation
----------------------------------------------------------------------
local function teleport(players: { Player }, placeId: number, code: string?, data: { [string]: any })
	local present = {}
	for _, player in players do
		if player.Parent then
			player:SetAttribute("Teleporting", true)
			table.insert(present, player)
		end
	end
	if #present == 0 then
		return false
	end
	local options = Instance.new("TeleportOptions")
	if code then
		options.ReservedServerAccessCode = code
	end
	options:SetTeleportData(data)
	local ok = safe("téléportation", function()
		return TeleportService:TeleportAsync(placeId, present, options)
	end)
	if not ok then
		for _, player in present do
			player:SetAttribute("Teleporting", nil)
			notify(player, "La téléportation a échoué, réessaie")
		end
	end
	return ok
end

-- Retour à la Place du Port (depuis un serveur de partie).
function Matchmaking.toLobby(player: Player): boolean
	if Places.role() ~= "match" then
		return false
	end
	return teleport({ player }, Config.Places.Lobby, nil, { party = PartyService.keyOf(player) })
end

-- Entraînement : un serveur réservé rien que pour le groupe, avec des bots.
local function startTraining(player: Player, mode: string): (boolean, string)
	local ok, access = safe("entraînement", function()
		return TeleportService:ReserveServer(Config.Places.Match)
	end)
	if not ok or not access then
		return false, "Impossible de lancer l'entraînement, réessaie"
	end
	teleport(PartyService.members(player), Config.Places.Match, access, {
		party = PartyService.keyOf(player),
		code = access,
		private = true,
		mode = mode,
	})
	return true, "Entraînement : téléportation…"
end

----------------------------------------------------------------------
-- Lobby : recherche de partie
----------------------------------------------------------------------
local function queueValue(key: string)
	local entry = searching[key]
	return { size = #PartyService.members(entry.leader), t = entry.since, job = game.JobId }
end

function Matchmaking.isSearching(player: Player): boolean
	return searching[PartyService.keyOf(player)] ~= nil
end

-- Lance ou arrête la recherche pour le groupe du joueur (le chef seulement).
function Matchmaking.setSearching(player: Player, on: boolean): (boolean, string)
	if Places.role() ~= "lobby" then
		return false, ""
	end
	local key = PartyService.keyOf(player)
	if not PartyService.isLeader(player) then
		return false, "Seul le chef du groupe lance la partie"
	end
	local mode = Matchmaking.modeOf(player)
	if on and Modes.List[mode].Training then
		return startTraining(player, mode)
	end
	if on and not searching[key] then
		local now = os.time()
		searching[key] = { leader = player, since = now, refreshed = 0, mode = mode }
		for _, member in PartyService.members(player) do
			member:SetAttribute("Searching", now)
		end
	elseif not on and searching[key] then
		local queueMap = mapsFor(searching[key].mode).queue
		searching[key] = nil
		for _, member in PartyService.members(player) do
			member:SetAttribute("Searching", nil)
			member:SetAttribute("Ready", false)
		end
		task.spawn(safe, "annulation", function()
			queueMap:RemoveAsync(key)
		end)
	end
	return true, ""
end

local function refreshQueue()
	local now = os.time()
	for key, entry in searching do
		local queueMap = mapsFor(entry.mode).queue
		if not entry.leader.Parent or not PartyService.isLeader(entry.leader) then
			searching[key] = nil
			task.spawn(safe, "nettoyage", function()
				queueMap:RemoveAsync(key)
			end)
		elseif now - entry.refreshed >= MM.QueueTtl / 3 then
			entry.refreshed = now
			local value = queueValue(key)
			task.spawn(safe, "file", function()
				queueMap:SetAsync(key, value, MM.QueueTtl)
			end)
		end
	end
end

local function pollAssignments()
	for key, entry in searching do
		local ok, assignment = safe("affectation", function()
			return assignMap:GetAsync(key)
		end)
		if ok and assignment and assignment.code then
			searching[key] = nil
			safe("affectation lue", function()
				assignMap:RemoveAsync(key)
			end)
			local members = PartyService.members(entry.leader)
			for _, member in members do
				notify(member, "Partie trouvée ! Téléportation…")
			end
			local sent = teleport(members, Config.Places.Match, assignment.code, {
				party = key,
				code = assignment.code,
				private = false,
				mode = entry.mode,
			})
			if not sent then
				for _, member in members do
					member:SetAttribute("Searching", nil)
					member:SetAttribute("Ready", false)
				end
			end
		end
	end
end

----------------------------------------------------------------------
-- Chef d'orchestre : un seul serveur à la fois fait les plans
----------------------------------------------------------------------
local function isConductor(): boolean
	local ok, holder = safe("élection", function()
		return lockMap:UpdateAsync("conductor", function(current)
			if current == nil or current == game.JobId then
				return game.JobId
			end
			return nil -- un autre serveur tient le rôle (l'entrée expire s'il disparaît)
		end, MM.PollInterval * 4)
	end)
	return ok and holder == game.JobId
end

local function readAll(map: any): { any }
	local ok, items = safe("lecture", function()
		return map:GetRangeAsync(Enum.SortDirection.Ascending, 200)
	end)
	return if ok and items then items else {}
end

local function conductMode(mode: string)
	local queueMap, openMap = mapsFor(mode).queue, mapsFor(mode).open
	local queue = {}
	for _, item in readAll(queueMap) do
		local value = item.value
		if typeof(value) == "table" and typeof(value.size) == "number" then
			table.insert(queue, { key = item.key, size = value.size, t = value.t or os.time() })
		end
	end
	if #queue == 0 then
		return
	end
	local open = {}
	for _, item in readAll(openMap) do
		local value = item.value
		if typeof(value) == "table" and typeof(value.code) == "string" then
			table.insert(open, { id = item.key, code = value.code, free = value.free or 0 })
		end
	end
	local plan = MatchPlanner.plan(queue, open, os.time(), MM.MaxPlayers, MM.MinWait)
	for _, fill in plan.fills do
		safe("remplissage", function()
			assignMap:SetAsync(fill.key, { code = fill.code }, MM.AssignmentTtl)
			queueMap:RemoveAsync(fill.key)
		end)
	end
	for _, keys in plan.news do
		local ok, code = safe("serveur réservé", function()
			return TeleportService:ReserveServer(Config.Places.Match)
		end)
		if ok and code then
			for _, key in keys do
				safe("nouvelle partie", function()
					assignMap:SetAsync(key, { code = code }, MM.AssignmentTtl)
					queueMap:RemoveAsync(key)
				end)
			end
		end
	end
end

local function conduct()
	for _, mode in Modes.ordered() do
		if not mode.Training and not mode.Hidden and Modes.available(mode.Id) then
			conductMode(mode.Id)
		end
	end
end

----------------------------------------------------------------------
-- Parties privées
----------------------------------------------------------------------
local CODE_CHARS = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789" -- sans 0/O ni 1/I

local function newCode(): string
	local rng = Random.new()
	local chars = {}
	for i = 1, MM.PrivateCodeLength do
		local index = rng:NextInteger(1, #CODE_CHARS)
		chars[i] = CODE_CHARS:sub(index, index)
	end
	return table.concat(chars)
end

function Matchmaking.createPrivate(player: Player): (boolean, string)
	if Places.role() ~= "lobby" then
		return false, "Parties privées disponibles une fois le jeu publié avec ses deux places"
	end
	if not PartyService.isLeader(player) then
		return false, "Seul le chef du groupe crée une partie privée"
	end
	local ok, access = safe("serveur privé", function()
		return TeleportService:ReserveServer(Config.Places.Match)
	end)
	if not ok or not access then
		return false, "Impossible de créer la partie, réessaie"
	end
	local code = newCode()
	local saved = safe("code privé", function()
		codeMap:SetAsync(code, access, MM.PrivateCodeTtl)
	end)
	if not saved then
		return false, "Impossible de créer la partie, réessaie"
	end
	local members = PartyService.members(player)
	teleport(members, Config.Places.Match, access, {
		party = PartyService.keyOf(player),
		code = access,
		private = true,
		privateCode = code,
		mode = Matchmaking.modeOf(player),
	})
	return true, "Partie privée " .. code .. " : donne ce code à tes amis"
end

function Matchmaking.joinPrivate(player: Player, code: any): (boolean, string)
	if Places.role() ~= "lobby" then
		return false, "Parties privées disponibles une fois le jeu publié avec ses deux places"
	end
	if typeof(code) ~= "string" or #code ~= MM.PrivateCodeLength then
		return false, "Code invalide"
	end
	code = code:upper()
	local ok, access = safe("lecture du code", function()
		return codeMap:GetAsync(code)
	end)
	if not ok or typeof(access) ~= "string" then
		return false, "Aucune partie avec ce code"
	end
	teleport(PartyService.members(player), Config.Places.Match, access, {
		party = PartyService.keyOf(player),
		code = access,
		private = true,
		privateCode = code,
	})
	return true, "Téléportation vers la partie " .. code
end

----------------------------------------------------------------------
-- Serveur de partie : places libres annoncées pour le remplissage
----------------------------------------------------------------------
-- Appelé par GameService : humains en partie et temps restant.
function Matchmaking.advertise(humans: number, timeLeft: number, phase: string)
	if Places.role() ~= "match" or not matchInfo.code or matchInfo.private then
		return
	end
	local openMap = mapsFor(matchInfo.mode or Modes.Default).open
	local free = MM.MaxPlayers - humans
	if phase == "End" or timeLeft < MM.BackfillMinTimeLeft then
		free = 0
	end
	task.spawn(safe, "annonce", function()
		if free > 0 then
			openMap:SetAsync(game.JobId, { code = matchInfo.code, free = free }, MM.OpenMatchTtl)
		else
			openMap:RemoveAsync(game.JobId)
		end
	end)
end

-- Arrivée d'un joueur sur un serveur de partie : groupe et code du serveur.
local function onArrival(player: Player)
	local joinData = player:GetJoinData()
	local data = joinData and joinData.TeleportData
	if typeof(data) ~= "table" then
		return
	end
	PartyService.restore(player, data.party)
	if typeof(data.code) == "string" and not matchInfo.code then
		matchInfo.code = data.code
		matchInfo.private = data.private == true
		matchInfo.mode = if Modes.get(data.mode) then data.mode else Modes.Default
		if typeof(data.privateCode) == "string" then
			gameState:SetAttribute("PrivateCode", data.privateCode)
		end
	end
end

function Matchmaking.init()
	local role = Places.role()
	gameState:SetAttribute("Role", role)
	if role == "single" then
		return
	end
	assignMap = MemoryStoreService:GetSortedMap("MM_Assign")
	lockMap = MemoryStoreService:GetSortedMap("MM_Lock")
	codeMap = MemoryStoreService:GetSortedMap("MM_Codes")

	if role == "match" then
		for _, player in Players:GetPlayers() do
			onArrival(player)
		end
		Players.PlayerAdded:Connect(onArrival)
		game:BindToClose(function()
			pcall(function()
				mapsFor(matchInfo.mode or Modes.Default).open:RemoveAsync(game.JobId)
			end)
		end)
		return
	end

	TeleportService.TeleportInitFailed:Connect(function(player: Player)
		player:SetAttribute("Teleporting", nil)
		player:SetAttribute("Searching", nil)
		player:SetAttribute("Ready", false)
		notify(player, "La téléportation a échoué, réessaie")
	end)
	task.spawn(function()
		while true do
			task.wait(MM.PollInterval)
			refreshQueue()
			if next(searching) then
				pollAssignments()
			end
			if isConductor() then
				conduct()
			end
		end
	end)
end

return Matchmaking
