--[[
	ArsenalService : niveaux des armes de classe (Commune 1 → Légendaire 5) et plans.
	- Améliorer : PlansPerLevel plans du niveau actuel + des Pièces (Config.Arsenal).
	- Plans : achetés un par un en Sardines d'or (achat direct, rien d'aléatoire),
	  gagnés avec une petite chance à chaque victoire, plus tard dans les arbres et coffres.
	Le niveau donne la rareté de l'arme (apparence et bonus de dégâts plafonné,
	appliqué par Combatants.rarityBonus). Le serveur vérifie tout.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local DataService = require(script.Parent.DataService)
local Economy = require(script.Parent.Economy)
local Analytics = require(script.Parent.Analytics)

local ArsenalService = {}

local MAX_LEVEL = 5
local rng = Random.new()

-- Vrai si l'arme est l'arme principale d'une classe (les seules qui montent de niveau).
function ArsenalService.isClassWeapon(weaponId: any): boolean
	if typeof(weaponId) ~= "string" then
		return false
	end
	for _, class in Config.Classes do
		if class.Weapon == weaponId then
			return true
		end
	end
	return false
end

function ArsenalService.level(data: any, weaponId: string): number
	local levels = data and data.weaponLevels
	local level = if typeof(levels) == "table" then levels[weaponId] else nil
	return if typeof(level) == "number" then math.clamp(math.floor(level), 1, MAX_LEVEL) else 1
end

function ArsenalService.planKey(weaponId: string, level: number): string
	return weaponId .. "_" .. level
end

-- Plans du niveau actuel de l'arme.
function ArsenalService.plans(data: any, weaponId: string): number
	local plans = data and data.plans
	local count = if typeof(plans) == "table"
		then plans[ArsenalService.planKey(weaponId, ArsenalService.level(data, weaponId))]
		else nil
	return if typeof(count) == "number" then count else 0
end

-- Donne des plans du niveau actuel d'une arme (victoire, arbres, coffres). Sans sauvegarde immédiate.
function ArsenalService.givePlans(player: Player, weaponId: string, count: number): boolean
	local data = DataService.get(player)
	if not data or count <= 0 or not ArsenalService.isClassWeapon(weaponId) then
		return false
	end
	local level = ArsenalService.level(data, weaponId)
	if level >= MAX_LEVEL then
		return false -- arme au maximum : plus besoin de plans
	end
	local key = ArsenalService.planKey(weaponId, level)
	DataService.update(player, function(d)
		d.plans[key] = (d.plans[key] or 0) + count
	end)
	Economy.onChanged(player)
	return true
end

-- Améliore l'arme d'une classe au niveau suivant.
function ArsenalService.upgrade(player: Player, weaponId: any): (boolean, string)
	local data = DataService.get(player)
	if not data or not ArsenalService.isClassWeapon(weaponId) then
		return false, "Arme inconnue"
	end
	local level = ArsenalService.level(data, weaponId)
	if level >= MAX_LEVEL then
		return false, "Arme déjà Légendaire"
	end
	local arsenal = Config.Arsenal
	local need = arsenal.PlansPerLevel
	if ArsenalService.plans(data, weaponId) < need then
		return false, "Il te faut " .. need .. " plans"
	end
	local coins = arsenal.UpgradeCoins[level] or 0
	if not Economy.spend(player, coins, 0, "Amelioration_" .. weaponId) then
		return false, "Pas assez de Pièces"
	end
	local key = ArsenalService.planKey(weaponId, level)
	DataService.update(player, function(d)
		d.plans[key] = math.max(0, (d.plans[key] or 0) - need)
		if d.plans[key] == 0 then
			d.plans[key] = nil
		end
		d.weaponLevels[weaponId] = level + 1
	end)
	local rarityName = ""
	for _, rarity in Config.WeaponRarities do
		if rarity.Order == level + 1 then
			rarityName = rarity.Name
		end
	end
	Analytics.custom(player, "AmeliorationArme", level + 1, {
		[Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = weaponId,
	})
	task.spawn(DataService.saveNow, player)
	Economy.onChanged(player)
	return true, Config.Weapons[weaponId].Name .. " : " .. rarityName .. " !"
end

-- Achète un plan du niveau actuel de l'arme en Sardines d'or.
function ArsenalService.buyPlan(player: Player, weaponId: any): (boolean, string)
	local data = DataService.get(player)
	if not data or not ArsenalService.isClassWeapon(weaponId) then
		return false, "Arme inconnue"
	end
	local level = ArsenalService.level(data, weaponId)
	if level >= MAX_LEVEL then
		return false, "Arme déjà Légendaire"
	end
	local price = Config.Arsenal.PlanSardines[level]
	if not price then
		return false, "Plan indisponible"
	end
	if not Economy.spend(player, 0, price, "Plan_" .. weaponId .. "_" .. level) then
		return false, "Pas assez de Sardines d'or"
	end
	ArsenalService.givePlans(player, weaponId, 1)
	task.spawn(DataService.saveNow, player)
	return true, "Plan ajouté"
end

-- Fin de partie : petite chance de gagner un plan de l'arme de sa classe en cas de victoire.
-- Renvoie l'arme du plan gagné (pour le message), sinon nil.
function ArsenalService.winPlan(player: Player, className: string?, roll: number?): string?
	local class = if className then Config.Classes[className] else nil
	if not class then
		return nil
	end
	if (roll or rng:NextNumber()) >= Config.Arsenal.WinPlanChance then
		return nil
	end
	if ArsenalService.givePlans(player, class.Weapon, 1) then
		Economy.notify(player, "Plan trouvé sur le chantier : " .. Config.Weapons[class.Weapon].Name)
		Analytics.custom(player, "PlanGagne", 1, {
			[Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = class.Weapon,
		})
		return class.Weapon
	end
	return nil
end

return ArsenalService
