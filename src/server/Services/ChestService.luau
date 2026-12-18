--[[
	ChestService : coffres (Config.Chests), façon Clash Royale.
	- Gagnés à la victoire (un tirage, chances WinDrop) et gardés dans la sauvegarde.
	- Achetés en Sardines d'or : achat aléatoire payant, donc chances affichées avant
	  l'achat (menu) et achat refusé aux comptes restreints (PolicyService).
	- Ouverts depuis la boutique : Drops tirages dans la table Loot.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Catalog = require(Shared.Catalog)
local DataService = require(script.Parent.DataService)
local Economy = require(script.Parent.Economy)
local ArsenalService = require(script.Parent.ArsenalService)
local Analytics = require(script.Parent.Analytics)
local Net = require(Shared.Net)

local ChestService = {}

local openedRemote = Net.get("ChestOpened") -- le client joue l'animation d'ouverture

local rng = Random.new()
ChestService.random = function(): number
	return rng:NextNumber()
end

-- Chances affichées dans le menu : part de chaque contenu, par tirage (somme = 1).
function ChestService.odds(chestId: string): { { entry: any, chance: number } }
	local def = Config.Chests.Types[chestId]
	local out = {}
	if not def then
		return out
	end
	local total = 0
	for _, entry in def.Loot do
		total += entry.Weight
	end
	for _, entry in def.Loot do
		table.insert(out, { entry = entry, chance = entry.Weight / total })
	end
	return out
end

local function pick(def: any): any
	local total = 0
	for _, entry in def.Loot do
		total += entry.Weight
	end
	local roll = ChestService.random() * total
	for _, entry in def.Loot do
		roll -= entry.Weight
		if roll < 0 then
			return entry
		end
	end
	return def.Loot[#def.Loot]
end

-- Cosmétique de boutique pas encore possédé, de la rareté voulue.
local function randomItem(data: any, rarity: string): string?
	local pool = {}
	for _, item in Catalog.Items do
		if item.Rarity == rarity and item.Source == "shop" and not data.owned[item.Id] then
			table.insert(pool, item.Id)
		end
	end
	table.sort(pool)
	if #pool == 0 then
		return nil
	end
	return pool[math.clamp(math.floor(ChestService.random() * #pool) + 1, 1, #pool)]
end

-- Comptes pour qui les objets aléatoires payants sont interdits (pays, âge).
local restricted: { [Player]: boolean } = {}

local function checkPolicy(player: Player)
	if RunService:IsStudio() then
		restricted[player] = false
	else
		local ok, info = pcall(function()
			return game:GetService("PolicyService"):GetPolicyInfoForPlayerAsync(player)
		end)
		-- Sans réponse, on bloque par prudence.
		restricted[player] = not ok or (typeof(info) == "table" and info.ArePaidRandomItemsRestricted == true)
	end
	player:SetAttribute("CoffresPayantsInterdits", restricted[player])
end

ChestService.refreshPolicy = checkPolicy

function ChestService.isRestricted(player: Player): boolean
	if restricted[player] == nil then
		checkPolicy(player)
	end
	return restricted[player] == true
end

-- Ajoute un coffre au stock (ou l'ouvre tout de suite si le stock est plein).
function ChestService.give(player: Player, chestId: string, source: string): boolean
	local data = DataService.get(player)
	if not data or not Config.Chests.Types[chestId] then
		return false
	end
	Analytics.custom(player, "CoffreGagne", 1, {
		[Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = chestId,
		[Enum.AnalyticsCustomFieldKeys.CustomField02.Name] = source,
	})
	if (data.chests[chestId] or 0) >= Config.Chests.MaxStock then
		ChestService.openNow(player, chestId)
		return true
	end
	DataService.update(player, function(d)
		d.chests[chestId] = (d.chests[chestId] or 0) + 1
	end)
	Economy.onChanged(player)
	return true
end

-- Tire le contenu et le donne. Renvoie le texte du contenu.
function ChestService.openNow(player: Player, chestId: string): string
	local data = DataService.get(player)
	local def = Config.Chests.Types[chestId]
	if not data or not def then
		return ""
	end
	local reward = { coins = 0, sardines = 0, passXp = 0 }
	local plans = 0
	local items = {}
	for _ = 1, def.Drops do
		local entry = pick(def)
		if entry.Kind == "coins" then
			reward.coins += entry.Min + math.floor(ChestService.random() * (entry.Max - entry.Min + 1))
		elseif entry.Kind == "passXp" then
			reward.passXp += entry.Amount
		elseif entry.Kind == "sardines" then
			reward.sardines += entry.Amount
		elseif entry.Kind == "plans" then
			plans += entry.Amount
		elseif entry.Kind == "item" then
			local id = randomItem(data, entry.Rarity)
			if id and not table.find(items, id) then
				table.insert(items, id)
			else
				-- Plus rien à gagner dans cette rareté : des Pièces à la place.
				reward.coins += 100 * Catalog.rarityRank({ Rarity = entry.Rarity } :: any)
			end
		end
	end
	if plans > 0 then
		local class = Config.Classes[player:GetAttribute("Class")] or Config.Classes[Config.DefaultClass]
		if not ArsenalService.givePlans(player, class.Weapon, plans) then
			reward.coins += plans * Config.RewardTrees.MaxedPlanCoins
		end
	end
	local parts = {}
	local plain: { [string]: any } = {}
	for key, value in reward do
		if value > 0 then
			plain[key] = value
		end
	end
	if next(plain) then
		Economy.grant(player, plain, nil, "Gameplay")
		table.insert(parts, Catalog.describe(plain))
	end
	if plans > 0 then
		table.insert(parts, Catalog.describe({ plans = plans }))
	end
	for _, id in items do
		Economy.grant(player, { item = id }, nil, "Gameplay")
		table.insert(parts, Catalog.describe({ item = id }))
	end
	Analytics.custom(player, "CoffreOuvert", 1, {
		[Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = chestId,
	})
	-- Animation d'ouverture côté client (le contenu est déjà donné et sauvegardé ici).
	openedRemote:FireClient(player, chestId, {
		coins = reward.coins,
		sardines = reward.sardines,
		passXp = reward.passXp,
		plans = plans,
		items = items,
	})
	return def.Name .. " : " .. table.concat(parts, " · ")
end

-- Ouvre un coffre du stock.
function ChestService.open(player: Player, chestId: any): (boolean, string)
	local data = DataService.get(player)
	local def = if typeof(chestId) == "string" then Config.Chests.Types[chestId] else nil
	if not data or not def then
		return false, "Coffre inconnu"
	end
	if (data.chests[chestId] or 0) <= 0 then
		return false, "Tu n'as pas ce coffre"
	end
	DataService.update(player, function(d)
		d.chests[chestId] -= 1
		if d.chests[chestId] <= 0 then
			d.chests[chestId] = nil
		end
	end)
	ChestService.openNow(player, chestId)
	task.spawn(DataService.saveNow, player)
	return true, ""
end

-- Prend un coffre en boutique (gratuit pendant les essais, sinon payé en Sardines d'or) :
-- il va dans l'Inventaire, d'où on l'ouvre.
function ChestService.buy(player: Player, chestId: any): (boolean, string)
	local def = if typeof(chestId) == "string" then Config.Chests.Types[chestId] else nil
	local data = DataService.get(player)
	if not def or not def.Sardines or not data then
		return false, "Coffre inconnu"
	end
	if (data.chests[chestId] or 0) >= Config.Chests.MaxStock then
		return false, "Inventaire plein pour ce coffre : ouvre-en d'abord"
	end
	if def.Sardines > 0 then
		if ChestService.isRestricted(player) then
			return false, "Les coffres payants ne sont pas disponibles sur ton compte"
		end
		if not Economy.spend(player, 0, def.Sardines, "Coffre_" .. chestId) then
			return false, "Pas assez de Sardines d'or"
		end
		Analytics.custom(player, "CoffreAchete", def.Sardines, {
			[Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = chestId,
		})
	end
	ChestService.give(player, chestId, "Boutique")
	task.spawn(DataService.saveNow, player)
	return true, def.Name .. " ajouté à ton inventaire"
end

-- Victoire : un tirage pour un coffre (chances exclusives, du plus rare au plus courant).
function ChestService.winDrop(player: Player, roll: number?): string?
	local r = roll or ChestService.random()
	local order = Config.Chests.Order
	local acc = 0
	for i = #order, 1, -1 do
		local id = order[i]
		acc += Config.Chests.WinDrop[id] or 0
		if r < acc then
			ChestService.give(player, id, "Victoire")
			Economy.notify(player, "Victoire : " .. Config.Chests.Types[id].Name .. " gagné !")
			return id
		end
	end
	return nil
end

function ChestService.init()
	DataService.Loaded:Connect(function(player: Player)
		task.spawn(checkPolicy, player)
	end)
	Players.PlayerRemoving:Connect(function(player)
		restricted[player] = nil
	end)
end

return ChestService
