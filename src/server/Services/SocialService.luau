--[[
	SocialService (jalon M7, design doc « Social ») :
	- messages rapides prédéfinis (T + 1 à 6) et ping sur la carte (G), envoyés à son
	  équipe (à tout le monde au lobby et en Mêlée générale) ;
	- signalement d'un joueur (gardé dans le DataStore Reports_v1, à consulter par
	  l'équipe de modération) ; le blocage passe par la fenêtre Roblox côté client ;
	- bonus de 10 % d'XP en fin de partie quand un ami Roblox joue sur le serveur.
]]

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Combatants = require(script.Parent.Combatants)
local ProgressionService = require(script.Parent.ProgressionService)
local MetaService = require(script.Parent.MetaService)

local SocialService = {}

local S = Config.Social
local remotes = {
	QuickChat = Net.get("QuickChat"),
	QuickChatFx = Net.get("QuickChatFx"),
	Ping = Net.get("Ping"),
	PingFx = Net.get("PingFx"),
}

local lastChat: { [Player]: number } = {}
local lastPing: { [Player]: number } = {}
local lastReport: { [Player]: number } = {}
local friends: { [Player]: { [number]: boolean } } = {}
local reportStore: DataStore? = nil

-- Qui reçoit un message de `sender` : ses coéquipiers en partie, tout le monde sinon.
function SocialService.recipients(sender: Player): { Player }
	local team = sender:GetAttribute("InMatch") and sender.Team
	local list = {}
	for _, p in Players:GetPlayers() do
		if not team or team.Name == "Melee" or p.Team == team then
			table.insert(list, p)
		end
	end
	return list
end

local function teamOf(player: Player): string
	local info = Combatants.forPlayer(player)
	return if info then info.team else "Lobby"
end

local function onQuickChat(player: Player, index: any)
	if typeof(index) ~= "number" or not S.QuickChat[index] then
		return
	end
	local t = os.clock()
	if t - (lastChat[player] or 0) < S.QuickChatCooldown then
		return
	end
	lastChat[player] = t
	for _, p in SocialService.recipients(player) do
		remotes.QuickChatFx:FireClient(p, player.DisplayName, index, teamOf(player))
	end
end

local function onPing(player: Player, position: any)
	if typeof(position) ~= "Vector3" or position ~= position then
		return
	end
	local info = Combatants.forPlayer(player)
	if not info or not info.alive or (position - info.root.Position).Magnitude > S.PingMaxDistance then
		return
	end
	local t = os.clock()
	if t - (lastPing[player] or 0) < S.PingCooldown then
		return
	end
	lastPing[player] = t
	for _, p in SocialService.recipients(player) do
		remotes.PingFx:FireClient(p, position, player.DisplayName, teamOf(player))
	end
end

-- Signalement : une entrée par joueur signalé, les 50 derniers signalements.
local function report(player: Player, userId: any, reasonIndex: any): (boolean, string)
	local target = typeof(userId) == "number" and Players:GetPlayerByUserId(userId)
	local reason = typeof(reasonIndex) == "number" and S.ReportReasons[reasonIndex]
	if not target or target == player or not reason then
		return false, "Signalement impossible"
	end
	local t = os.time()
	if t - (lastReport[player] or 0) < S.ReportCooldown then
		return false, "Un signalement par minute, pas plus"
	end
	lastReport[player] = t
	local entry = { by = player.UserId, reason = reason, time = t, job = game.JobId, place = game.PlaceId }
	if reportStore then
		task.spawn(function()
			local ok, err = pcall(function()
				(reportStore :: DataStore):UpdateAsync("u_" .. target.UserId, function(old: any)
					local list = if typeof(old) == "table" then old else {}
					table.insert(list, entry)
					while #list > 50 do
						table.remove(list, 1)
					end
					return list
				end)
			end)
			if not ok then
				warn("[Pétaradeurs] Signalement non enregistré :", err)
			end
		end)
	end
	print(string.format("[Pétaradeurs] Signalement : %d signale %d (%s)", player.UserId, target.UserId, reason))
	return true,
		"Merci, "
			.. target.DisplayName
			.. " est signalé. Tu peux aussi le bloquer, ou le signaler à Roblox (menu Échap)."
end

-- Amis Roblox présents sur le serveur (vérifié une fois à l'arrivée de chacun).
local function checkFriends(a: Player, b: Player)
	if a == b then
		return
	end
	local ok, isFriend = pcall(function()
		return a:IsFriendsWith(b.UserId)
	end)
	if ok and isFriend then
		if friends[a] then
			friends[a][b.UserId] = true
		end
		if friends[b] then
			friends[b][a.UserId] = true
		end
	end
end

function SocialService.hasFriendHere(player: Player): boolean
	for userId in friends[player] or {} do
		local other = Players:GetPlayerByUserId(userId)
		if other and other:GetAttribute("InMatch") then
			return true
		end
	end
	return false
end

function SocialService.init()
	remotes.QuickChat.OnServerEvent:Connect(onQuickChat)
	remotes.Ping.OnServerEvent:Connect(onPing)
	MetaService.register("Report", report)
	ProgressionService.xpBonus = function(player: Player)
		if SocialService.hasFriendHere(player) then
			return S.FriendXpBonus, "Partie entre amis +" .. math.floor(S.FriendXpBonus * 100) .. " %"
		end
		return 0, nil
	end
	if not RunService:IsStudio() or game.PlaceId ~= 0 then
		local ok, store = pcall(function()
			return DataStoreService:GetDataStore(S.ReportStore)
		end)
		reportStore = if ok then store else nil
	end

	local function added(player: Player)
		friends[player] = {}
		for _, other in Players:GetPlayers() do
			task.spawn(checkFriends, player, other)
		end
	end
	Players.PlayerAdded:Connect(added)
	for _, player in Players:GetPlayers() do
		added(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		friends[player] = nil
		lastChat[player] = nil
		lastPing[player] = nil
		lastReport[player] = nil
		for _, set in friends do
			set[player.UserId] = nil
		end
	end)
end

return SocialService
