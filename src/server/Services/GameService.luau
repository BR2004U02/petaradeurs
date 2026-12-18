--[[
	GameService : le déroulé d'une session.
	Lobby (Place du Port) -> compte à rebours -> partie Prise de chantier -> fin de manche
	-> Rejouer (par défaut) ou Retour au lobby.

	État répliqué dans ReplicatedStorage.GameState (attributs) :
	Phase, CountdownEnd, MatchEnd, ScoreRouge, ScoreBleu, Winner.
	Attributs joueur : Class, PendingClass, Ready, InMatch, RespawnAt.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Teams = game:GetService("Teams")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)

local Combatants = require(script.Parent.Combatants)
local ShopService = require(script.Parent.ShopService)
local CharacterService = require(script.Parent.CharacterService)
local CombatService = require(script.Parent.CombatService)
local CaptureMode = require(script.Parent.CaptureMode)
local BotService = require(script.Parent.BotService)
local MapBuilder = require(script.Parent.MapBuilder)
local ProjectileService = require(script.Parent.ProjectileService)
local AbilityService = require(script.Parent.AbilityService)
local PayloadMode = require(script.Parent.PayloadMode)
local DataService = require(script.Parent.DataService)
local ProgressionService = require(script.Parent.ProgressionService)
local MetaService = require(script.Parent.MetaService)
local OnboardingService = require(script.Parent.OnboardingService)
local Analytics = require(script.Parent.Analytics)
local PartyService = require(script.Parent.PartyService)
local Matchmaking = require(script.Parent.Matchmaking)
local Places = require(Shared.Places)
local MatchPlanner = require(Shared.MatchPlanner)
local Modes = require(Shared.Modes)

local GameService = {}

local gameState = Net.gameState()
local remotes = {
	ChooseClass = Net.get("ChooseClass"),
	SetReady = Net.get("SetReady"),
	KillFeed = Net.get("KillFeed"),
	KillReward = Net.get("KillReward"),
	DeathFx = Net.get("DeathFx"),
	MatchResults = Net.get("MatchResults"),
	Notify = Net.get("Notify"),
}

type Stat = {
	name: string,
	team: string,
	isBot: boolean,
	kills: number,
	deaths: number,
	captures: number,
	headshots: number,
}

local state = {
	activity = {} :: { [Player]: { pos: Vector3, shot: number, t: number, warned: boolean? } }, -- anti-AFK
	testBots = false, -- Studio : partie de test entre bots seulement (attribut TestBots du Workspace)
	phase = "Lobby",
	mode = Modes.Default,
	mutator = nil :: { [string]: any }?,
	baseGravity = workspace.Gravity,
	mapIndex = 0,
	mapPlayed = false, -- la carte en place a déjà servi : on passe à la suivante
	countdownEnd = nil :: number?,
	matchEnd = 0,
	endUntil = 0,
	replay = false,
	map = nil :: any,
	lobby = nil :: any,
	stats = {} :: { [string]: Stat },
	respawns = {} :: { [Player]: number },
	deaths = {} :: { [Player]: { number } },
	highlights = {} :: { [string]: { streak: number, multi: number, lastKill: number, nemesis: string? } }, -- moments forts, par nom
	onPad = {} :: { [Player]: boolean },
}

local teamObjects: { [string]: Team } = {}

local function now(): number
	return Combatants.now()
end

local function setPhase(phase: string)
	state.phase = phase
	gameState:SetAttribute("Phase", phase)
end

local function notify(target: Player?, text: string)
	if target then
		remotes.Notify:FireClient(target, text)
	else
		remotes.Notify:FireAllClients(text)
	end
end

----------------------------------------------------------------------
-- Équipes et apparitions
----------------------------------------------------------------------
local function createTeams()
	for id, def in Config.Teams do
		local team = Instance.new("Team")
		team.Name = def.Name
		team.TeamColor = BrickColor.new(def.Color)
		team.AutoAssignable = false
		team:SetAttribute("TeamId", id)
		team.Parent = Teams
		teamObjects[id] = team
	end
end

local function randomSpawn(list: { CFrame }): CFrame
	return list[math.random(1, #list)]
end

local function modeKind(): string
	local mode = Modes.List[state.mode]
	return if mode then mode.Kind else "Capture"
end

local function isFfa(): boolean
	local mode = Modes.List[state.mode]
	return mode ~= nil and mode.Kind == "FFA"
end

local function matchTeamOf(player: Player): string?
	if not player:GetAttribute("InMatch") then
		return nil
	end
	if isFfa() then
		return "Melee"
	end
	local team = player.Team
	return team and team:GetAttribute("TeamId") :: string?
end

local function classFor(player: Player): string
	local forced = state.mutator and state.mutator.ForceClass
	if forced and player:GetAttribute("InMatch") then
		return forced
	end
	local pending = player:GetAttribute("PendingClass")
	if typeof(pending) == "string" and Config.Classes[pending] and ProgressionService.isUnlocked(player, pending) then
		return pending
	end
	return Config.DefaultClass
end

local function spawnInLobby(player: Player, at: CFrame?)
	state.respawns[player] = nil
	player.Neutral = true
	player.Team = nil
	CharacterService.spawnPlayer(player, "Lobby", classFor(player), at or randomSpawn(state.lobby.Spawns), 0)
end

-- Mêlée générale : le point d'apparition le plus éloigné des adversaires vivants.
local function ffaSpawn(): CFrame
	local candidates = {}
	for _, list in state.map.Spawns do
		for _, cf in list do
			table.insert(candidates, cf)
		end
	end
	for _, zone in state.map.Zones do
		table.insert(candidates, CFrame.new(zone.position + Vector3.new(0, 1, 0)))
	end
	local best, bestScore = candidates[1], -1
	for _, cf in candidates do
		local nearest = math.huge
		for _, info in Combatants.byModel do
			if info.alive and info.team == "Melee" then
				nearest = math.min(nearest, (info.root.Position - cf.Position).Magnitude)
			end
		end
		local score = nearest + math.random() * 20 -- un peu de hasard entre les bons endroits
		if score > bestScore then
			best, bestScore = cf, score
		end
	end
	return best
end

local function spawnFor(team: string): CFrame
	if team == "Melee" then
		return ffaSpawn()
	end
	return randomSpawn(state.map.Spawns[team])
end

local function spawnInMatch(player: Player)
	local team = matchTeamOf(player)
	if not team then
		return
	end
	state.respawns[player] = nil
	player:SetAttribute("RespawnAt", nil)
	CharacterService.spawnPlayer(player, team, classFor(player), spawnFor(team), Config.Combat.SpawnProtection)
end

local function humansIn(team: string): number
	local n = 0
	for _, player in Players:GetPlayers() do
		if matchTeamOf(player) == team then
			n += 1
		end
	end
	return n
end

local function humansTotal(): number
	return humansIn("Rouge") + humansIn("Bleu") + humansIn("Melee")
end

-- Ajuste le nombre de bots pour que chaque équipe ait TeamSize membres.
local function refillBots()
	if state.phase ~= "Match" then
		return
	end
	local counts = {}
	if isFfa() then
		counts.Melee = Config.Matchmaking.MaxPlayers - humansIn("Melee")
		counts.Rouge, counts.Bleu = 0, 0
	else
		counts.Melee = 0
		for team in Config.Teams do
			counts[team] = Config.Match.TeamSize - humansIn(team)
		end
	end
	for team, missing in counts do
		local wanted = if Config.Match.FillWithBots then math.max(0, missing) else 0
		local current = BotService.count(team)
		while current < wanted do
			BotService.add(team)
			current += 1
		end
		while current > wanted do
			if not BotService.removeOne(team) then
				break
			end
			current -= 1
		end
	end
end

local function statFor(name: string, team: string, isBot: boolean): Stat
	local stat = state.stats[name]
	if not stat then
		stat = { name = name, team = team, isBot = isBot, kills = 0, deaths = 0, captures = 0, headshots = 0 }
		state.stats[name] = stat
	end
	stat.team = team
	return stat
end

----------------------------------------------------------------------
-- Déroulé de la partie
----------------------------------------------------------------------
local function joinMatch(player: Player, team: string)
	player:SetAttribute("InMatch", true)
	player.Neutral = team == "Melee"
	player.Team = teamObjects[team]
	statFor(player.DisplayName, team, false)
	ProgressionService.joined(player)
	spawnInMatch(player)
end

-- Mode de la prochaine manche : celui du serveur de partie, sinon le choix du chef.
local function pickMode(ready: { Player }): string
	if state.testBots and Modes.get(workspace:GetAttribute("TestBots")) then
		return workspace:GetAttribute("TestBots") :: string
	end
	local serverMode = Matchmaking.serverMode()
	if serverMode and Modes.available(serverMode) then
		return serverMode
	end
	local first = ready[1]
	if first then
		local leader = PartyService.members(first)[1] or first
		return Matchmaking.modeOf(leader)
	end
	return Modes.Default
end

local function applyMode(modeId: string)
	local mode = Modes.List[modeId] or Modes.List[Modes.Default]
	state.mode = mode.Id
	state.mutator = if mode.WeekendOnly then Modes.mutator() else nil
	gameState:SetAttribute("Mode", mode.Id)
	gameState:SetAttribute("Mutator", if state.mutator then state.mutator.Name else nil)
	workspace.Gravity = state.baseGravity
		* (if state.mutator and state.mutator.Gravity then state.mutator.Gravity else 1)
	Combatants.damageMultiplier = if state.mutator and state.mutator.DamageMultiplier
		then state.mutator.DamageMultiplier
		else 1
	Combatants.equalWeapons = mode.EqualWeapons == true
	ProgressionService.rewardMultiplier = mode.RewardMultiplier or 1
	BotService.skill = if mode.Easy then 0.45 else 1
	return mode
end

local function clearMode()
	state.mutator = nil
	workspace.Gravity = state.baseGravity
	Combatants.damageMultiplier = 1
	Combatants.equalWeapons = false
	ProgressionService.rewardMultiplier = 1
	BotService.skill = 1
	gameState:SetAttribute("Mutator", nil)
end

-- Construit une carte de la rotation et y branche les modes.
local function loadMap(index: number)
	local def = MapBuilder.Maps[index]
	state.mapIndex = index
	state.map = def.build()
	CaptureMode.setup(state.map.Zones)
	PayloadMode.setup(state.map.PayloadPath)
	gameState:SetAttribute("MapName", def.Name)
end

local function startMatch(ready: { Player })
	-- Carte tirée au hasard ; en rejouant sur le même serveur, jamais deux fois la même d'affilée.
	if state.mapPlayed or state.mapIndex == 0 then
		loadMap(MatchPlanner.randomMap(#MapBuilder.Maps, state.mapIndex))
	end
	state.mapPlayed = true
	local mode = applyMode(pickMode(ready))
	setPhase("Match")
	state.countdownEnd = nil
	gameState:SetAttribute("CountdownEnd", nil)
	gameState:SetAttribute("Winner", nil)
	state.stats = {}
	state.deaths = {}
	state.highlights = {}
	CaptureMode.reset()
	ProgressionService.matchStarted()
	state.matchEnd = now() + mode.Duration
	local testDuration = workspace:GetAttribute("TestDuration")
	if state.testBots and typeof(testDuration) == "number" then
		state.matchEnd = now() + testDuration
	end
	gameState:SetAttribute("MatchEnd", state.matchEnd)

	-- Répartition équilibrée des joueurs prêts, sans jamais séparer un groupe
	local groups, byKey = {}, {}
	for _, player in ready do
		local key = PartyService.keyOf(player)
		if not byKey[key] then
			byKey[key] = { size = 0, power = 0, players = {} }
			table.insert(groups, byKey[key])
		end
		byKey[key].size += 1
		-- Puissance d'arsenal (bonus de dégâts de l'arme de classe) pour équilibrer les équipes
		local rarity = Config.WeaponRarities[player:GetAttribute("WeaponRarity") or ""]
		byKey[key].power += if rarity and not mode.EqualWeapons then rarity.DamageBonus or 0 else 0
		table.insert(byKey[key].players, player)
	end
	for i = #groups, 2, -1 do
		local j = math.random(1, i)
		groups[i], groups[j] = groups[j], groups[i]
	end
	local teams = MatchPlanner.splitTeams(groups)
	if mode.Training then
		-- Entraînement : tous les humains ensemble contre une équipe de bots
		for i in groups do
			teams[i] = "Rouge"
		end
	end
	local teamOf = {}
	for i, group in groups do
		for _, player in group.players do
			teamOf[player] = teams[i]
		end
	end
	for _, player in ready do
		local team = if mode.Kind == "FFA" then "Melee" else teamOf[player]
		player:SetAttribute("InMatch", true)
		player.Neutral = team == "Melee"
		player.Team = teamObjects[team]
		statFor(player.DisplayName, team, false)
		ProgressionService.joined(player)
	end
	refillBots()
	for _, player in ready do
		task.spawn(spawnInMatch, player)
	end
	BotService.mode = mode.Kind
	if mode.Kind == "Payload" then
		PayloadMode.start(now())
		state.matchEnd = now() + Config.Payload.RoundDuration
		gameState:SetAttribute("MatchEnd", state.matchEnd)
	end
	for _, player in Players:GetPlayers() do
		player:SetAttribute("MatchKills", nil)
	end
	gameState:SetAttribute("FfaTop", if mode.Kind == "FFA" then 0 else nil)
	gameState:SetAttribute("FfaLeader", nil)
	notify(nil, "Carte : " .. MapBuilder.Maps[state.mapIndex].Name)
	if mode.Kind == "FFA" then
		notify(nil, string.format("Mêlée générale ! Premier à %d éliminations.", mode.KillTarget or 20))
	elseif mode.Kind == "Payload" then
		notify(
			nil,
			"Manche 1 : la "
				.. Config.Teams.Rouge.Name
				.. " escorte la bétonnière, la "
				.. Config.Teams.Bleu.Name
				.. " la bloque !"
		)
	elseif state.mutator then
		notify(nil, "Mode du week-end : " .. state.mutator.Name .. " !")
	elseif mode.Easy then
		notify(nil, "Ta première partie ! Entre dans les cercles A, B et C pour les prendre.")
	elseif mode.Training then
		notify(nil, "Entraînement contre les bots : tenez les zones A, B et C.")
	else
		notify(nil, "Prise de chantier ! Tenez les zones A, B et C.")
	end
end

-- Personnage (vivant ou à terre) d'un combattant, par son nom, pour le podium de fin.
local function modelOf(name: string): Model?
	for _, info in Combatants.all() do
		if info.name == name and info.model and info.model.Parent then
			return info.model
		end
	end
	return nil
end

local function computeResults(winner: string?)
	local byTeam = { Rouge = {}, Bleu = {} }
	local all = {}
	for _, stat in state.stats do
		local entry = {
			name = stat.name,
			isBot = stat.isBot,
			kills = stat.kills,
			deaths = stat.deaths,
			captures = stat.captures,
			score = stat.kills * 10 + stat.captures * 15,
			model = modelOf(stat.name), -- pour le podium 3D de l'écran de fin (peut manquer)
		}
		if byTeam[stat.team] then
			table.insert(byTeam[stat.team], entry)
		end
		table.insert(all, stat)
	end
	for _, list in byTeam do
		table.sort(list, function(a, b)
			return a.score > b.score
		end)
		while #list > 3 do
			table.remove(list)
		end
	end

	-- Titres rigolos de fin de manche
	local titles = {}
	local function award(title: string, field: string)
		local best, bestValue = nil, 0
		for _, stat in all do
			local value = (stat :: any)[field]
			if value > bestValue then
				best, bestValue = stat, value
			end
		end
		if best then
			table.insert(titles, { title = title, name = best.name, value = bestValue })
		end
	end
	award("Terreur du port", "kills")
	award("Roi du chantier", "captures")
	award("Chasseur de casques", "headshots")
	award("Aimant à rivets", "deaths")

	local scores = CaptureMode.scores()
	if modeKind() == "Payload" then
		scores = { Rouge = gameState:GetAttribute("ScoreRouge") or 0, Bleu = gameState:GetAttribute("ScoreBleu") or 0 }
	end
	local results: { [string]: any } = {
		winner = winner,
		scoreRouge = scores.Rouge,
		scoreBleu = scores.Bleu,
		podium = byTeam,
		titles = titles,
		mode = state.mode,
	}
	if isFfa() then
		-- Classement complet de la Mêlée générale (8 joueurs au plus)
		local ranking = {}
		for _, stat in state.stats do
			if stat.team == "Melee" then
				table.insert(ranking, {
					name = stat.name,
					kills = stat.kills,
					deaths = stat.deaths,
					isBot = stat.isBot,
					model = modelOf(stat.name),
				})
			end
		end
		table.sort(ranking, function(a, b)
			if a.kills ~= b.kills then
				return a.kills > b.kills
			end
			return a.deaths < b.deaths
		end)
		results.ranking = ranking
	end
	return results
end

local function endMatch(winner: string?)
	if state.phase ~= "Match" then
		return
	end
	setPhase("End")
	state.endUntil = now() + Config.Match.EndScreenTime
	gameState:SetAttribute("Winner", winner or "")
	state.respawns = {}
	for _, info in Combatants.byModel do
		if info.team == "Rouge" or info.team == "Bleu" or info.team == "Melee" then
			info.humanoid.WalkSpeed = 0
			info.humanoid.JumpHeight = 0
		end
	end
	for _, player in Players:GetPlayers() do
		if player:GetAttribute("InMatch") then
			player:SetAttribute("Ready", true) -- Rejouer par défaut
			player:SetAttribute("RespawnAt", nil)
		end
	end
	local results = computeResults(winner)
	if state.testBots then
		print(
			string.format(
				"[Pétaradeurs] Test bots terminé : mode %s, carte %d, gagnant %s, %d titres",
				state.mode,
				state.mapIndex,
				tostring(winner),
				#results.titles
			)
		)
	end
	-- Un titre de fin de manche rapporte de l'XP.
	local titled = {}
	for _, entry in results.titles do
		titled[entry.name] = (titled[entry.name] or 0) + 1
	end
	local summaries
	if isFfa() then
		local podium = {}
		for i, entry in results.ranking or {} do
			if i <= 3 then
				podium[entry.name] = true
			end
		end
		summaries = ProgressionService.matchEnded("Podium", titled, function(player: Player)
			return if podium[player.DisplayName] then "Podium" else "Hors"
		end)
	else
		summaries = ProgressionService.matchEnded(winner, titled, matchTeamOf)
	end
	MetaService.matchEnded(summaries)
	local hidden = Modes.List[state.mode] and Modes.List[state.mode].Hidden
	for player, summary in summaries do
		OnboardingService.matchEnded(player, summary.counted)
		Analytics.custom(player, "FinDePartie", 1, {
			[Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = state.mode,
			[Enum.AnalyticsCustomFieldKeys.CustomField02.Name] = summary.class or "",
			[Enum.AnalyticsCustomFieldKeys.CustomField03.Name] = if summary.won then "Victoire" else "Défaite",
		})
		-- Après la première partie, retour à la Place du Port pour découvrir le Casier.
		if hidden and Places.role() == "match" then
			player:SetAttribute("Ready", false)
		end
	end
	for _, player in Players:GetPlayers() do
		local personal = table.clone(results)
		personal.me = summaries[player]
		remotes.MatchResults:FireClient(player, personal)
	end
end

local function finishMatch()
	if state.testBots then
		state.testBots = false
		workspace:SetAttribute("TestBots", nil)
	end
	clearMode()
	PayloadMode.clear()
	BotService.clear()
	ProjectileService.clear()
	AbilityService.clear()
	CaptureMode.reset()
	setPhase("Lobby")
	state.replay = true
	state.countdownEnd = nil
	for _, player in Players:GetPlayers() do
		if player:GetAttribute("InMatch") then
			player:SetAttribute("InMatch", false)
			if Places.role() == "match" and not player:GetAttribute("Ready") and Matchmaking.toLobby(player) then
				continue
			end
			task.spawn(spawnInLobby, player)
		end
	end
end

----------------------------------------------------------------------
-- Morts, kill feed, réapparitions
----------------------------------------------------------------------
local function respawnDelay(player: Player): number
	local t = now()
	local log = state.deaths[player] or {}
	local recent = {}
	for _, time in log do
		if t - time <= Config.Match.RecentDeathWindow then
			table.insert(recent, time)
		end
	end
	table.insert(recent, t)
	state.deaths[player] = recent
	return math.min(
		Config.Match.RespawnBase + (#recent - 1) * Config.Match.RespawnPerRecentDeath,
		Config.Match.RespawnMax
	)
end

-- Moments forts d'une élimination (rapport attractivité, étape 1) : double élimination,
-- série sans mourir, revanche. Retourne ce qu'on annonce au tireur et l'XP en bonus.
local function highlightFor(killer: Combatants.Info, victim: Combatants.Info): { [string]: any }
	local H, Xp = Config.Highlights, Config.Progression.Xp
	local function track(name: string)
		local h = state.highlights[name]
		if not h then
			h = { streak = 0, multi = 0, lastKill = -math.huge, nemesis = nil }
			state.highlights[name] = h
		end
		return h
	end
	local mine, theirs = track(killer.name), track(victim.name)
	local t = now()
	mine.multi = if t - mine.lastKill <= H.MultiKillWindow then mine.multi + 1 else 1
	mine.lastKill = t
	mine.streak += 1
	local revenge = mine.nemesis == victim.name
	if revenge then
		mine.nemesis = nil
	end
	-- La victime : sa série s'arrête, et elle pourra prendre sa revanche.
	local endedStreak = theirs.streak
	theirs.streak = 0
	theirs.multi = 0
	theirs.nemesis = killer.name
	local announced = table.find(H.Streaks, mine.streak) ~= nil
	local bonus = (if mine.multi > 1 then Xp.MultiKill else 0)
		+ (if announced then Xp.Streak else 0)
		+ (if revenge then Xp.Revenge else 0)
	return {
		xp = Xp.Kill + bonus,
		bonus = bonus,
		multi = mine.multi,
		streak = if announced then mine.streak else nil,
		revenge = revenge,
		shutdown = endedStreak >= H.Streaks[1],
	}
end

local function onDied(victim: Combatants.Info, hit: Combatants.HitInfo?)
	local killer = hit and hit.attacker
	local direction = if hit and hit.direction then hit.direction else Vector3.yAxis

	local entry = {
		killer = killer and killer.name,
		killerTeam = killer and killer.team,
		victim = victim.name,
		victimTeam = victim.team,
		weapon = hit and hit.weaponId,
		headshot = hit and hit.headshot,
		cause = hit and hit.cause,
	}
	if victim.isDummy then
		-- Un mannequin du stand de tir : seul le tireur le voit dans son kill feed.
		if killer and killer.player then
			remotes.KillFeed:FireClient(killer.player, entry)
		end
	else
		remotes.KillFeed:FireAllClients(entry)
	end
	-- Effet d'élimination du Casier du tireur (sinon les confettis d'origine).
	local effectId = nil
	if killer and killer.player and killer ~= victim then
		local look = ShopService.lookFor(killer.player, killer.class)
		effectId = look and look.Effet and look.Effet.Id
	end
	remotes.DeathFx:FireAllClients(victim.root.Position, direction, effectId)
	CharacterService.ragdoll(victim.model, direction)

	if state.phase == "Match" and (victim.team == "Rouge" or victim.team == "Bleu" or victim.team == "Melee") then
		statFor(victim.name, victim.team, victim.isBot).deaths += 1
		if killer and killer ~= victim then
			local stat = statFor(killer.name, killer.team, killer.isBot)
			stat.kills += 1
			if hit and hit.headshot then
				stat.headshots += 1
			end
			if killer.team == "Melee" then
				if killer.player then
					killer.player:SetAttribute("MatchKills", stat.kills)
				end
				if stat.kills > (gameState:GetAttribute("FfaTop") or 0) then
					gameState:SetAttribute("FfaTop", stat.kills)
					gameState:SetAttribute("FfaLeader", stat.name)
				end
			end
			local highlight = highlightFor(killer, victim)
			if killer.player then
				ProgressionService.kill(killer.player)
				ProgressionService.bonusXp(killer.player, highlight.bonus)
				highlight.headshot = hit and hit.headshot or false
				remotes.KillReward:FireClient(killer.player, highlight)
				MetaService.stat(killer.player, "kills", 1, killer.class)
				if hit and hit.headshot then
					MetaService.stat(killer.player, "headshots", 1, killer.class)
				end
				local weaponDef = hit and Config.Weapons[hit.weaponId]
				if weaponDef and weaponDef.Kind == "Melee" then
					MetaService.stat(killer.player, "meleeKills", 1, killer.class)
				end
			end
			if killer.player then
				local leaderstats = killer.player:FindFirstChild("leaderstats")
				local kills = leaderstats and leaderstats:FindFirstChild("Kills")
				if kills then
					(kills :: IntValue).Value += 1
				end
			end
		end
	end

	local player = victim.player
	if player then
		local leaderstats = player:FindFirstChild("leaderstats")
		local deaths = leaderstats and leaderstats:FindFirstChild("Deaths")
		if deaths and state.phase == "Match" then
			(deaths :: IntValue).Value += 1
		end
		if state.phase == "Match" and player:GetAttribute("InMatch") then
			DataService.update(player, function(data)
				data.stats.deaths += 1
			end)
		end
		if player:GetAttribute("InMatch") and state.phase == "Match" then
			local at = now() + respawnDelay(player)
			state.respawns[player] = at
			player:SetAttribute("RespawnAt", at)
		elseif not player:GetAttribute("InMatch") then
			state.respawns[player] = now() + 1.5
		end
	elseif victim.isBot then
		BotService.onDeath(victim)
	elseif victim.isDummy then
		-- Outil de playtest : temps pour abattre le mannequin (cible du design doc : 0,6 à 0,9 s).
		if Config.Debug.ShowTtkOnDummies and killer and killer.player and victim.firstHitAt then
			local ttk = now() - victim.firstHitAt
			local weapon = hit and Config.Weapons[hit.weaponId]
			local label = string.format("%.2f", ttk):gsub("%.", ",")
			notify(killer.player, ("Mannequin abattu en %s s (%s)"):format(label, if weapon then weapon.Name else "?"))
		end
		local spot = victim.model:GetAttribute("SpotIndex")
		task.delay(2, function()
			GameService.spawnDummy(spot)
		end)
	end
end

----------------------------------------------------------------------
-- Mannequins du stand de tir
----------------------------------------------------------------------
function GameService.spawnDummy(index: number)
	local spot = state.lobby.DummySpots[index]
	if not spot then
		return
	end
	local info = CharacterService.spawnDummy(spot.cframe, spot.name)
	info.model:SetAttribute("SpotIndex", index)
	if spot.path then
		task.spawn(function()
			local i = 2
			while info.alive and info.model.Parent do
				info.humanoid:MoveTo(spot.path[i])
				info.humanoid.MoveToFinished:Wait()
				i = if i == 1 then 2 else 1
			end
		end)
	end
end

local function onDamaged(victim: Combatants.Info, _amount: number, hit: Combatants.HitInfo?)
	if victim.isDummy then
		local attacker = hit and hit.attacker
		if attacker and attacker.player then
			OnboardingService.dummyHit(attacker.player, victim.model)
		end
		-- Les mannequins se soignent 3 s après le dernier coup.
		task.delay(3, function()
			if victim.alive and now() - victim.lastDamagedAt >= 2.9 then
				victim.humanoid.Health = victim.humanoid.MaxHealth
			end
		end)
	end
end

----------------------------------------------------------------------
-- Joueurs
----------------------------------------------------------------------
local function onPlayerAdded(player: Player)
	player:SetAttribute("Class", Config.DefaultClass)
	player:SetAttribute("PendingClass", Config.DefaultClass)
	player:SetAttribute("Ready", Places.role() == "match") -- serveur de partie : on joue tout de suite
	player:SetAttribute("InMatch", false)

	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	for _, statName in { "Niveau", "Kills", "Deaths" } do
		local value = Instance.new("IntValue")
		value.Name = statName
		value.Parent = leaderstats
	end
	leaderstats.Parent = player

	-- Les données se chargent pendant qu'on apparaît dans le lobby.
	task.spawn(function()
		DataService.load(player)
		if player:GetAttribute("StudioTestProfile") then
			notify(
				player,
				"Studio : profil de test, tout est débloqué (classes, cosmétiques, passe, monnaies). Rien n'est sauvegardé."
			)
		elseif player:GetAttribute("StudioNewPlayer") and not player:GetAttribute("DataInMemory") then
			notify(player, "Studio : profil nouveau joueur, sauvegardé à part d'une session à l'autre")
		elseif player:GetAttribute("DataInMemory") then
			notify(player, "Sauvegarde désactivée ici (Studio sans accès aux API ou jeu non publié)")
		end
	end)
	spawnInLobby(player)
end

local function onPlayerRemoving(player: Player)
	state.activity[player] = nil
	state.respawns[player] = nil
	state.deaths[player] = nil
	state.onPad[player] = nil
	if player:GetAttribute("InMatch") then
		player:SetAttribute("InMatch", false)
		task.defer(refillBots)
	end
end

local function onChooseClass(player: Player, className: any)
	if typeof(className) ~= "string" or not Config.Classes[className] then
		return
	end
	if not ProgressionService.isUnlocked(player, className) then
		local class = Config.Classes[className]
		notify(player, class.DisplayName .. " se débloque au niveau " .. tostring(class.UnlockLevel))
		player:SetAttribute("PendingClass", player:GetAttribute("Class"))
		return
	end
	player:SetAttribute("PendingClass", className)
	if state.mutator and state.mutator.ForceClass and player:GetAttribute("InMatch") then
		notify(
			player,
			"Ce week-end, tout le monde joue " .. Config.Classes[state.mutator.ForceClass].DisplayName .. " !"
		)
		return
	end
	local info = Combatants.forPlayer(player)
	if not player:GetAttribute("InMatch") then
		-- Dans le lobby : on change tout de suite, sur place.
		local at = if info and info.alive then info.root.CFrame - Vector3.new(0, 3, 0) else nil
		spawnInLobby(player, at)
	elseif info and info.alive then
		notify(player, Config.Classes[className].DisplayName .. " au prochain respawn")
	end
end

local function onSetReady(player: Player, ready: any)
	if typeof(ready) ~= "boolean" then
		return
	end
	if not player:GetAttribute("InMatch") then
		local members = PartyService.members(player)
		if #members > 1 and not PartyService.isLeader(player) then
			if ready then
				notify(player, "Seul le chef du groupe lance la partie")
			end
			player:SetAttribute("Ready", false)
			return
		end
		if ready then
			-- Tutoriel : entrer dans le cercle JOUER lance la première partie (bots faciles)
			OnboardingService.ready(player)
		end
		if Places.role() == "lobby" then
			-- Place du Port : on cherche une partie sur un autre serveur
			Matchmaking.setSearching(player, ready)
			for _, member in members do
				member:SetAttribute("Ready", ready)
			end
			return
		end
		for _, member in members do
			member:SetAttribute("Ready", ready)
		end
		return
	end
	player:SetAttribute("Ready", ready)
	if not ready and player:GetAttribute("InMatch") and state.phase == "End" then
		notify(player, "Retour au lobby après le podium")
	end
end

----------------------------------------------------------------------
-- Boucle principale
----------------------------------------------------------------------
local zoneClock, botClock, slowClock, advertiseClock = 0, 0, 0, 0

local function readyLobbyPlayers(): { Player }
	local list = {}
	for _, player in Players:GetPlayers() do
		if player:GetAttribute("Ready") and not player:GetAttribute("InMatch") then
			table.insert(list, player)
		end
	end
	return list
end

-- Anti-AFK (design doc) : 60 s sans bouger ni tirer en partie, retour au port et un bot
-- prend la place. Le temps passé mort ne compte pas.
local function checkAfk(t: number)
	if state.phase ~= "Match" then
		table.clear(state.activity)
		return
	end
	for _, player in Players:GetPlayers() do
		local info = Combatants.forPlayer(player)
		if not player:GetAttribute("InMatch") or not info or not info.alive then
			local entry = state.activity[player]
			if entry then
				entry.t = t
			end
			continue
		end
		local pos = info.root.Position
		local entry = state.activity[player]
		if not entry or (pos - entry.pos).Magnitude > 3 or info.fire.lastShot ~= entry.shot then
			state.activity[player] = { pos = pos, shot = info.fire.lastShot, t = t }
		elseif t - entry.t >= Config.Match.AfkTimeout then
			state.activity[player] = nil
			player:SetAttribute("InMatch", false)
			player:SetAttribute("Ready", false)
			player:SetAttribute("RespawnAt", nil)
			state.respawns[player] = nil
			ProgressionService.forfeit(player)
			notify(player, "Tu étais inactif : retour au port. Un bot a pris ta place.")
			if not (Places.role() == "match" and Matchmaking.toLobby(player)) then
				task.spawn(spawnInLobby, player)
			end
			task.defer(refillBots)
		elseif t - entry.t >= Config.Match.AfkTimeout - 15 and not entry.warned then
			entry.warned = true
			notify(player, "Tu ne bouges plus : retour au port dans 15 s si tu restes inactif.")
		end
	end
end

local function slowTick()
	local t = now()
	Combatants.checkSpeeds()
	-- Tomber à l'eau
	for _, info in Combatants.byModel do
		if info.alive and info.root.Position.Y < Config.Combat.KillHeight then
			Combatants.kill(info, "La mer")
		end
	end
	-- Cercle JOUER du lobby
	local pad = state.lobby.PlayPad
	for _, player in Players:GetPlayers() do
		local info = Combatants.forPlayer(player)
		local inside = false
		if info and info.alive and not player:GetAttribute("InMatch") then
			local offset = info.root.Position - pad.position
			inside = Vector3.new(offset.X, 0, offset.Z).Magnitude <= pad.radius and math.abs(offset.Y) < 8
		end
		if inside and not state.onPad[player] and not player:GetAttribute("Ready") then
			task.spawn(onSetReady, player, true)
		end
		state.onPad[player] = inside
	end
	checkAfk(t)
	-- Réapparitions
	for player, at in state.respawns do
		if t >= at then
			state.respawns[player] = nil
			if player:GetAttribute("InMatch") then
				if state.phase == "Match" then
					task.spawn(spawnInMatch, player)
				end
			else
				task.spawn(spawnInLobby, player)
			end
		end
	end
end

-- Bétonnière : on échange les rôles, tout le monde repart de sa base.
local function startPayloadRound2()
	state.matchEnd = now() + Config.Payload.RoundDuration
	gameState:SetAttribute("MatchEnd", state.matchEnd)
	state.respawns = {}
	for _, player in Players:GetPlayers() do
		if player:GetAttribute("InMatch") then
			player:SetAttribute("RespawnAt", nil)
			task.spawn(spawnInMatch, player)
		end
	end
	BotService.clear()
	refillBots()
	notify(
		nil,
		"Manche 2 : la "
			.. Config.Teams.Bleu.Name
			.. " escorte la bétonnière, la "
			.. Config.Teams.Rouge.Name
			.. " la bloque !"
	)
end

local function step(dt: number)
	local t = now()
	slowClock += dt
	if slowClock >= 0.25 then
		slowClock = 0
		slowTick()
	end

	advertiseClock += dt
	if advertiseClock >= 5 and Places.role() == "match" then
		advertiseClock = 0
		local timeLeft = if state.phase == "Match" then state.matchEnd - t else Config.Match.Duration
		Matchmaking.advertise(humansTotal(), timeLeft, state.phase)
	end

	if state.phase == "Lobby" and Places.role() == "lobby" then
		return -- la Place du Port ne lance pas de partie : Matchmaking téléporte les joueurs
	elseif
		state.phase == "Lobby"
		and RunService:IsStudio()
		and typeof(workspace:GetAttribute("TestBots")) == "string"
	then
		-- Studio (bouton Exécuter / F8) : workspace:SetAttribute("TestBots", "Chantier") lance une
		-- partie entre bots, pour vérifier modes et cartes sans jouer. TestDuration (s) la raccourcit.
		state.testBots = true
		print("[Pétaradeurs] Test bots : " .. tostring(workspace:GetAttribute("TestBots")))
		startMatch({})
	elseif state.phase == "Lobby" then
		local ready = readyLobbyPlayers()
		if #ready > 0 then
			if not state.countdownEnd then
				local delay = if state.replay then Config.Match.ReplayCountdown else Config.Match.LobbyCountdown
				state.countdownEnd = t + delay
				gameState:SetAttribute("CountdownEnd", state.countdownEnd)
			elseif t >= (state.countdownEnd :: number) then
				state.replay = false
				startMatch(ready)
			end
		elseif state.countdownEnd then
			state.countdownEnd = nil
			gameState:SetAttribute("CountdownEnd", nil)
		end
	elseif state.phase == "Match" then
		-- Rejoindre en cours de manche plutôt qu'attendre
		for _, player in readyLobbyPlayers() do
			local team = if humansIn("Rouge") <= humansIn("Bleu") then "Rouge" else "Bleu"
			for _, mate in PartyService.members(player) do
				local mateTeam = matchTeamOf(mate)
				if mate ~= player and mateTeam then
					team = mateTeam
				end
			end
			if Modes.List[state.mode].Training then
				team = "Rouge"
			elseif isFfa() then
				team = "Melee"
			end
			joinMatch(player, team)
			refillBots()
			notify(
				player,
				if Config.Teams[team]
					then "Tu rejoins la " .. Config.Teams[team].Name .. " en cours de manche !"
					else "Tu rejoins la Mêlée générale en cours !"
			)
		end

		zoneClock += dt
		if isFfa() then
			zoneClock = 0
		elseif modeKind() == "Payload" then
			if zoneClock >= 0.1 then
				local alive = {}
				for _, info in Combatants.byModel do
					if info.alive and (info.team == "Rouge" or info.team == "Bleu") then
						table.insert(alive, info)
					end
				end
				PayloadMode.tick(zoneClock, alive, t)
				zoneClock = 0
			end
		elseif zoneClock >= 0.1 then
			local alive = {}
			for _, info in Combatants.byModel do
				if info.alive and (info.team == "Rouge" or info.team == "Bleu") then
					table.insert(alive, info)
				end
			end
			CaptureMode.tick(zoneClock, alive)
			zoneClock = 0
		end
		botClock += dt
		if botClock >= 0.1 then
			botClock = 0
			BotService.update()
		end

		local scores = CaptureMode.scores()
		local mode = Modes.List[state.mode]
		if modeKind() == "Payload" then
			if PayloadMode.roundOver(t) then
				if PayloadMode.endRound(t) then
					startPayloadRound2()
				else
					endMatch(PayloadMode.winner())
				end
			elseif humansTotal() == 0 and not state.testBots then
				endMatch(nil)
			end
		elseif isFfa() then
			local top = gameState:GetAttribute("FfaTop") or 0
			if top >= (mode.KillTarget or 20) or t >= state.matchEnd then
				endMatch(gameState:GetAttribute("FfaLeader"))
			elseif humansTotal() == 0 and not state.testBots then
				endMatch(nil)
			end
		elseif
			scores.Rouge >= Config.Match.ScoreToWin
			or scores.Bleu >= Config.Match.ScoreToWin
			or t >= state.matchEnd
		then
			local winner = if scores.Rouge > scores.Bleu
				then "Rouge"
				elseif scores.Bleu > scores.Rouge then "Bleu"
				else nil
			endMatch(winner)
		elseif humansTotal() == 0 and not state.testBots then
			endMatch(nil) -- plus aucun joueur humain
		end
	elseif state.phase == "End" then
		if t >= state.endUntil then
			finishMatch()
		end
	end
end

function GameService.init()
	PartyService.init()
	CharacterService.startLobbyHolster()
	Matchmaking.init()
	-- Menu B : quitter la partie en cours et revenir au port (un bot prend la place).
	MetaService.register("LeaveMatch", function(player: Player)
		if not player:GetAttribute("InMatch") then
			return false, "Tu n'es pas en partie"
		end
		state.activity[player] = nil
		player:SetAttribute("InMatch", false)
		player:SetAttribute("Ready", false)
		player:SetAttribute("RespawnAt", nil)
		state.respawns[player] = nil
		ProgressionService.forfeit(player)
		if not (Places.role() == "match" and Matchmaking.toLobby(player)) then
			task.spawn(spawnInLobby, player)
		end
		task.defer(refillBots)
		return true, "Retour au port"
	end)
	MetaService.register("PartyInvite", PartyService.invite)
	MetaService.register("PartyAccept", PartyService.accept)
	MetaService.register("PartyDecline", PartyService.decline)
	MetaService.register("PartyLeave", function(player: Player)
		if Matchmaking.isSearching(player) then
			Matchmaking.setSearching(player, false)
		end
		return PartyService.leave(player)
	end)
	MetaService.register("PrivateCreate", Matchmaking.createPrivate)
	MetaService.register("SetMode", function(player: Player, modeId: any)
		if not Modes.available(modeId) or Modes.List[modeId].Hidden then
			return false, "Ce mode n'est pas disponible en ce moment"
		end
		if Matchmaking.isSearching(player) then
			return false, "Annule la recherche pour changer de mode"
		end
		player:SetAttribute("ModeChoice", modeId)
		DataService.update(player, function(data)
			data.lastMode = modeId
		end)
		return true, Modes.List[modeId].Name
	end)
	DataService.Loaded:Connect(function(player: Player, data: any)
		player:SetAttribute("ModeChoice", if Modes.available(data.lastMode) then data.lastMode else Modes.Default)
	end)
	MetaService.register("PrivateJoin", Matchmaking.joinPrivate)
	MetaService.register("TutorialMoved", OnboardingService.moved)
	MetaService.register("TutorialSkip", OnboardingService.skip)
	OnboardingService.init()
	createTeams()
	-- La Place du Port (rôle lobby) n'a pas besoin de carte de combat : moins de pièces à charger.
	if Places.role() ~= "lobby" then
		loadMap(MatchPlanner.randomMap(#MapBuilder.Maps)) -- chaque serveur de partie démarre sur une carte au hasard
	end
	state.lobby = MapBuilder.buildLobby()
	PayloadMode.Pushed:Connect(function(info: Combatants.Info)
		statFor(info.name, info.team, info.isBot).captures += 1
		if info.player then
			ProgressionService.capture(info.player)
		end
	end)
	BotService.getObjective = function(): Vector3?
		return if modeKind() == "Payload" then PayloadMode.position() else nil
	end
	setPhase("Lobby")

	CombatService.canFight = function(info)
		if info.team == "Lobby" then
			return true
		end
		return state.phase == "Match"
	end
	BotService.getSpawn = function(team)
		return spawnFor(team)
	end
	BotService.isActive = function()
		return state.phase == "Match"
	end

	Combatants.Died:Connect(onDied)
	Combatants.Damaged:Connect(onDamaged)
	Combatants.Healed:Connect(function(target: Combatants.Info, amount: number, healer: Combatants.Info?)
		if state.phase == "Match" and healer and healer.player and healer ~= target then
			ProgressionService.healed(healer.player, amount)
			MetaService.stat(healer.player, "healed", amount, healer.class)
		end
	end)
	CaptureMode.ZoneCaptured:Connect(function(zoneId: string, team: string, capturers: { Combatants.Info })
		for _, info in capturers do
			statFor(info.name, team, info.isBot).captures += 1
			if info.player then
				ProgressionService.capture(info.player)
				MetaService.stat(info.player, "captures", 1, info.class)
			end
		end
		notify(nil, Config.Teams[team].Name .. " prend le chantier " .. zoneId .. " !")
	end)

	for index in state.lobby.DummySpots do
		GameService.spawnDummy(index)
	end

	remotes.ChooseClass.OnServerEvent:Connect(onChooseClass)
	remotes.SetReady.OnServerEvent:Connect(onSetReady)
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end

	RunService.Heartbeat:Connect(step)
end

return GameService
