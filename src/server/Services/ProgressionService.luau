--[[
	ProgressionService : XP, niveaux, niveaux de classe et Pièces.
	Pendant la partie, on compte ce que chaque joueur fait (avec la classe
	jouée à ce moment) ; à la fin de la manche, on crédite et on renvoie un
	résumé affiché sur l'écran de fin.
	L'objectif rapporte autant que les kills : un soigneur qui joue l'objectif
	gagne autant qu'un tueur.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Progression = require(Shared.Progression)
local DataService = require(script.Parent.DataService)
local Analytics = require(script.Parent.Analytics)

local ProgressionService = {}
ProgressionService.rewardMultiplier = 1 -- 0,5 en Entraînement

local P = Config.Progression

type Tally = {
	joinedAt: number,
	xp: number,
	kills: number,
	captures: number,
	healed: number,
	healXpGiven: number,
	classXp: { [string]: number },
}

local tallies: { [Player]: Tally } = {}

local function currentClass(player: Player): string
	local class = player:GetAttribute("Class")
	return if typeof(class) == "string" and Config.Classes[class] then class else Config.DefaultClass
end

local function tally(player: Player): Tally
	local t = tallies[player]
	if not t then
		t = { joinedAt = os.clock(), xp = 0, kills = 0, captures = 0, healed = 0, healXpGiven = 0, classXp = {} }
		tallies[player] = t
	end
	return t
end

local function addXp(player: Player, amount: number)
	local t = tally(player)
	t.xp += amount
	local class = currentClass(player)
	t.classXp[class] = (t.classXp[class] or 0) + amount
end

-- Met à jour les attributs que le HUD affiche (bandeau niveau, XP, monnaies, classes).
function ProgressionService.publish(player: Player)
	local data = DataService.get(player)
	if not data then
		return
	end
	local level, into, need = Progression.levelFromXp(data.xp)
	player:SetAttribute("Level", level)
	player:SetAttribute("LevelXp", into)
	player:SetAttribute("LevelXpNext", need)
	player:SetAttribute("Prestige", data.prestige)
	player:SetAttribute("Coins", data.coins)
	player:SetAttribute("Sardines", data.sardines)
	for className in Config.Classes do
		local classLevel = Progression.classLevelFromXp(data.classXp[className] or 0)
		player:SetAttribute("ClassLevel_" .. className, classLevel)
	end
	local leaderstats = player:FindFirstChild("leaderstats")
	local levelValue = leaderstats and leaderstats:FindFirstChild("Niveau")
	if levelValue and levelValue:IsA("IntValue") then
		levelValue.Value = level
	end
end

function ProgressionService.level(player: Player): (number, number)
	local data = DataService.get(player)
	if not data then
		return 1, 0
	end
	return (Progression.levelFromXp(data.xp)), data.prestige
end

function ProgressionService.isUnlocked(player: Player, className: string): boolean
	local level, prestige = ProgressionService.level(player)
	return Progression.isClassUnlocked(className, level, prestige)
end

----------------------------------------------------------------------
-- Événements de partie
----------------------------------------------------------------------
-- Bonus d'XP de fin de partie (fraction), branché par SocialService (+10 % entre amis).
ProgressionService.xpBonus = function(_player: Player): (number, string?)
	return 0, nil
end

-- Bonus de boutique (fractions d'XP et de Pièces, noms affichés), branché par ShopService :
-- Café du contremaître et Carte du Port VIP.
ProgressionService.shopBonus = function(_player: Player): (number, number, { string })
	return 0, 0, {}
end

function ProgressionService.matchStarted()
	tallies = {}
end

function ProgressionService.joined(player: Player)
	tally(player)
end

-- Renvoyé de la partie (inactif) : pas de récompense de fin de manche.
function ProgressionService.forfeit(player: Player)
	tallies[player] = nil
end

function ProgressionService.kill(player: Player)
	tally(player).kills += 1
	addXp(player, P.Xp.Kill)
end

-- XP en bonus d'un moment fort (double élimination, série, revanche).
function ProgressionService.bonusXp(player: Player, amount: number)
	if amount > 0 then
		addXp(player, amount)
	end
end

function ProgressionService.capture(player: Player)
	tally(player).captures += 1
	addXp(player, P.Xp.Capture)
end

function ProgressionService.healed(player: Player, amount: number)
	local t = tally(player)
	t.healed += amount
	local earned = math.floor(t.healed / 100)
	if earned > t.healXpGiven then
		addXp(player, (earned - t.healXpGiven) * P.Xp.HealPer100)
		t.healXpGiven = earned
	end
end

-- Fin de manche : crédite chaque joueur et retourne { [Player] = résumé }.
function ProgressionService.matchEnded(winner: string?, titled: { [string]: number }, teamOf: (Player) -> string?)
	local summaries = {}
	local today = math.floor(os.time() / 86400)
	for player, t in tallies do
		if player.Parent and DataService.get(player) then
			local team = teamOf(player)
			local played = os.clock() - t.joinedAt
			local xp = t.xp
			local bonuses = {}
			if played >= P.MinMatchTimeForReward then
				xp += P.Xp.MatchComplete
			end
			local won = winner ~= nil and team == winner
			if won then
				xp += P.Xp.Win
			end
			local titles = titled[player.DisplayName] or 0
			xp += titles * P.Xp.Title
			local coins = 0
			if played >= P.MinMatchTimeForReward then
				coins = P.Coins.MatchComplete
					+ (if won then P.Coins.Win else 0)
					+ math.min(P.Coins.MaxFromKills, t.kills * P.Coins.PerKill)
			end

			local bonus, bonusName = ProgressionService.xpBonus(player)
			if bonus > 0 then
				xp = math.floor(xp * (1 + bonus))
				table.insert(bonuses, bonusName or ("+" .. math.floor(bonus * 100) .. " % d'XP"))
			end
			local shopXp, shopCoins, shopNames = ProgressionService.shopBonus(player)
			if shopXp > 0 then
				xp = math.floor(xp * (1 + shopXp))
			end
			if shopCoins > 0 then
				coins = math.floor(coins * (1 + shopCoins))
			end
			for _, name in shopNames do
				table.insert(bonuses, name)
			end

			local factor = ProgressionService.rewardMultiplier
			if factor ~= 1 then
				xp = math.floor(xp * factor)
				coins = math.floor(coins * factor)
			end

			local before, after
			local fracBefore, fracAfter = 0, 0
			DataService.update(player, function(data)
				if won and data.lastFirstWinDay ~= today then
					data.lastFirstWinDay = today
					xp += P.Xp.FirstWinOfDay
					table.insert(bonuses, "Première victoire du jour")
				end
				local intoBefore, needBefore
				before, intoBefore, needBefore = Progression.levelFromXp(data.xp)
				fracBefore = if needBefore > 0 then intoBefore / needBefore else 1
				data.xp += xp
				-- XP de classe : la part gagnée avec chaque classe, plus la participation pour la dernière jouée
				local scaled = math.floor(t.xp * factor)
				local extra = math.max(0, xp - scaled)
				local last = currentClass(player)
				for className, amount in t.classXp do
					data.classXp[className] = (data.classXp[className] or 0) + math.floor(amount * factor)
				end
				data.classXp[last] = (data.classXp[last] or 0) + extra
				local intoAfter, needAfter
				after, intoAfter, needAfter = Progression.levelFromXp(data.xp)
				fracAfter = if needAfter > 0 then intoAfter / needAfter else 1
				-- Prestige après le niveau 100 : retour au niveau 1 avec un badge.
				if after >= P.MaxLevel then
					data.prestige += 1
					data.xp = 0
					table.insert(bonuses, "Prestige " .. data.prestige .. " !")
				end
				coins += math.max(0, after - before) * P.Coins.PerLevelUp
				data.coins += coins
				data.stats.matches += 1
				data.stats.kills += t.kills
				data.stats.captures += t.captures
				if won then
					data.stats.wins += 1
				end
			end)
			ProgressionService.publish(player)
			local saved = DataService.get(player)
			if saved then
				Analytics.economy(player, "Source", "Pieces", coins, saved.coins, "Gameplay", "FinDePartie")
			end
			local unlocked = {}
			for _, class in Config.Classes do
				local need = class.UnlockLevel or 1
				if before and after and before < need and after >= need then
					table.insert(unlocked, class.DisplayName)
				end
			end
			summaries[player] = {
				xp = xp,
				coins = coins,
				levelBefore = before,
				levelAfter = after,
				levelFracBefore = fracBefore, -- barre d'XP de l'écran de fin
				levelFracAfter = fracAfter,
				bonuses = bonuses,
				unlocked = unlocked,
				counted = played >= P.MinMatchTimeForReward,
				won = won,
				class = currentClass(player),
			}
			task.spawn(DataService.saveNow, player)
		end
	end
	tallies = {}
	return summaries
end

function ProgressionService.init()
	DataService.Loaded:Connect(function(player: Player)
		ProgressionService.publish(player)
	end)
	Players.PlayerRemoving:Connect(function(player)
		tallies[player] = nil
	end)
end

return ProgressionService
