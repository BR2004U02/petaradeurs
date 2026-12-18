--[[
	ArbreService : arbres de récompenses (Config.RewardTrees).
	- Compte : une récompense à certains niveaux de compte ; repart à zéro au prestige.
	- Classe : une récompense à certains niveaux de chaque classe.
	Les récompenses arrivent toutes seules (au chargement et après chaque partie),
	rattrapage compris. Les plans vont à l'arme de la classe (ArsenalService), les
	coffres (Reward.chests = { [coffre] = nombre }) dans l'Inventaire (ChestService).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Progression = require(Shared.Progression)
local Catalog = require(Shared.Catalog)
local DataService = require(script.Parent.DataService)
local Economy = require(script.Parent.Economy)
local ArsenalService = require(script.Parent.ArsenalService)
local Analytics = require(script.Parent.Analytics)
local ChestService = require(script.Parent.ChestService)

local ArbreService = {}

local function classOf(player: Player): string
	local class = player:GetAttribute("Class")
	return if typeof(class) == "string" and Config.Classes[class] then class else Config.DefaultClass
end

-- Donne une récompense d'arbre : Pièces et Sardines par Economy, plans par ArsenalService.
local function give(player: Player, className: string, reward: any, title: string)
	local plain = table.clone(reward)
	plain.plans = nil
	plain.chests = nil
	for chestId, count in reward.chests or {} do
		for _ = 1, count do
			ChestService.give(player, chestId, "Arbre")
		end
	end
	local plans = reward.plans or 0
	if plans > 0 then
		local weapon = Config.Classes[className].Weapon
		if not ArsenalService.givePlans(player, weapon, plans) then
			plain.coins = (plain.coins or 0) + plans * Config.RewardTrees.MaxedPlanCoins
		end
	end
	if next(plain) then
		Economy.grant(player, plain, nil, "Gameplay")
	end
	Economy.notify(player, title .. " : " .. Catalog.describe(reward))
end

-- Additionne les récompenses des niveaux (from, to] d'un arbre (un seul message en rattrapage).
local function gather(tree: { any }, from: number, to: number): { [string]: any }?
	local total: { [string]: any } = {}
	local any = false
	for _, node in tree do
		if node.Level > from and node.Level <= to then
			any = true
			for key, value in node.Reward do
				if key == "chests" then
					local chests = (total.chests or {}) :: any
					for chestId, count in value do
						chests[chestId] = (chests[chestId] or 0) + count
					end
					total.chests = chests
				else
					total[key] = (total[key] or 0) + value
				end
			end
		end
	end
	return if any then total else nil
end

-- Donne toutes les récompenses pas encore reçues jusqu'aux niveaux atteints.
function ArbreService.claim(player: Player)
	local data = DataService.get(player)
	if not data then
		return
	end
	local trees = Config.RewardTrees
	local level = Progression.levelFromXp(data.xp)
	if data.trees.prestige ~= data.prestige then
		-- Nouveau prestige : l'arbre du compte repart du niveau 1.
		DataService.update(player, function(d)
			d.trees.prestige = d.prestige
			d.trees.compte = 1
		end)
	end
	local claimedAccount = data.trees.compte
	if level > claimedAccount then
		DataService.update(player, function(d)
			d.trees.compte = level
		end)
		local total = gather(trees.Compte, claimedAccount, level)
		if total then
			give(player, classOf(player), total, "Arbre du compte, niveau " .. level)
			Analytics.custom(player, "ArbreCompte", level)
		end
	end
	for className in Config.Classes do
		local classLevel = Progression.classLevelFromXp(data.classXp[className] or 0)
		local claimed = data.trees.classes[className] or 1
		if classLevel > claimed then
			DataService.update(player, function(d)
				d.trees.classes[className] = classLevel
			end)
			local name = Config.Classes[className].DisplayName
			local total = gather(trees.Classe, claimed, classLevel)
			if total then
				give(player, className, total, "Arbre " .. name .. ", niveau " .. classLevel)
			end
		end
	end
end

-- Pour le menu : prochaine récompense de chaque arbre.
-- { compte = { level, next = { Level, text }? }, classes = { [classe] = { level, next } } }
function ArbreService.summary(data: any)
	local function nextNode(tree: { any }, level: number)
		for _, node in tree do
			if node.Level > level then
				return { Level = node.Level, text = Catalog.describe(node.Reward) }
			end
		end
		return nil
	end
	local level = Progression.levelFromXp(data.xp)
	local out = { compte = { level = level, next = nextNode(Config.RewardTrees.Compte, level) }, classes = {} }
	for className in Config.Classes do
		local classLevel = Progression.classLevelFromXp(data.classXp[className] or 0)
		out.classes[className] = { level = classLevel, next = nextNode(Config.RewardTrees.Classe, classLevel) }
	end
	return out
end

return ArbreService
