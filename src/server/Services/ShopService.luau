--[[
	ShopService : boutique du jour, Vedette de la semaine, Casier (équiper),
	passe premium et achats Robux (produits développeur).
	Achats Robux : chaque reçu est crédité une seule fois, et on ne répond
	« accordé » à Roblox qu'une fois la sauvegarde faite. En cas d'échec,
	Roblox renverra le reçu plus tard et on réessaiera.
]]

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Catalog = require(Shared.Catalog)
local Clock = require(Shared.Clock)
local DataService = require(script.Parent.DataService)
local Economy = require(script.Parent.Economy)
local ProgressionService = require(script.Parent.ProgressionService)
local WeaponModels = require(Shared.WeaponModels)

local ShopService = {}

-- Boutique en cours : { day, week, offers = { id }, featured = id }
function ShopService.current()
	local day, week = Clock.day(), Clock.week()
	return {
		day = day,
		week = week,
		offers = Catalog.dailyOffers(day, week),
		featured = Catalog.featured(week),
	}
end

-- Achat d'un objet de la boutique. currency : "Coins" ou "Sardines".
function ShopService.buy(player: Player, itemId: any, currency: any): (boolean, string)
	local item = Catalog.get(itemId)
	local data = DataService.get(player)
	if not item or not data then
		return false, "Objet introuvable"
	end
	if data.owned[item.Id] then
		return false, "Déjà dans ton Casier"
	end
	local shop = ShopService.current()
	local featured = shop.featured == item.Id
	if not featured and not table.find(shop.offers, item.Id) then
		return false, "Cet objet n'est plus en boutique"
	end
	local price = Catalog.price(item, featured)
	local cost = if currency == "Sardines" then price.Sardines elseif currency == "Coins" then price.Coins else nil
	if not cost then
		return false, "Prix indisponible dans cette monnaie"
	end
	local coins = if currency == "Coins" then cost else 0
	local sardines = if currency == "Sardines" then cost else 0
	if not Economy.spend(player, coins, sardines, item.Id) then
		return false, if currency == "Coins" then "Pas assez de Pièces" else "Pas assez de Sardines d'or"
	end
	DataService.update(player, function(d)
		d.owned[item.Id] = true
	end)
	task.spawn(DataService.saveNow, player)
	Economy.onChanged(player)
	return true, item.Name .. " ajouté au Casier !"
end

function ShopService.buyPremium(player: Player): (boolean, string)
	local data = DataService.get(player)
	if not data then
		return false, "Données pas encore chargées"
	end
	if not Clock.seasonActive() then
		return false, "Aucune saison en cours"
	end
	Economy.ensureSeason(data)
	if data.pass.premium then
		return false, "Tu as déjà le passe premium"
	end
	if not Economy.spend(player, 0, Config.Season.PremiumSardines, "PassePremium") then
		return false, "Pas assez de Sardines d'or"
	end
	DataService.update(player, function(d)
		d.pass.premium = true
	end)
	Economy.claimPass(player) -- récompenses premium des paliers déjà atteints
	task.spawn(DataService.saveNow, player)
	return true, "Passe premium débloqué !"
end

-- Équipe (ou retire, si itemId est nil) un objet pour une classe.
function ShopService.equip(player: Player, className: any, kind: any, itemId: any): (boolean, string)
	local data = DataService.get(player)
	if not data or typeof(className) ~= "string" or not Config.Classes[className] then
		return false, "Classe inconnue"
	end
	if not table.find(Catalog.Kinds, kind) then
		return false, "Emplacement inconnu"
	end
	if itemId ~= nil then
		local item = Catalog.get(itemId)
		if not item or item.Kind ~= kind or not data.owned[item.Id] then
			return false, "Objet non possédé"
		end
	end
	DataService.update(player, function(d)
		local loadout = d.equipped[className]
		if typeof(loadout) ~= "table" then
			loadout = {}
			d.equipped[className] = loadout
		end
		loadout[kind] = itemId
	end)
	Economy.onChanged(player)
	return true, "Équipé"
end

-- Armurerie : choisit le skin d'une arme (les skins sont gratuits pour l'instant).
-- L'arme doit être celle d'une classe, et le skin disponible pour elle.
function ShopService.equipSkin(player: Player, weaponId: any, skinId: any): (boolean, string)
	local data = DataService.get(player)
	if not data then
		return false, "Données pas encore chargées"
	end
	local usable = false
	for _, class in Config.Classes do
		if class.Weapon == weaponId then
			usable = true
		end
	end
	if typeof(weaponId) ~= "string" or not usable then
		return false, "Arme inconnue"
	end
	local skin = if typeof(skinId) == "string" then Config.WeaponSkins[skinId] else nil
	if not skin or not WeaponModels.skinAvailable(weaponId, skinId, skin) then
		return false, "Skin indisponible"
	end
	DataService.update(player, function(d)
		if typeof(d.weaponSkins) ~= "table" then
			d.weaponSkins = {}
		end
		d.weaponSkins[weaponId] = skinId
	end)
	Economy.onChanged(player)
	return true, "Skin équipé"
end

-- Skin de l'arme d'une classe : celui choisi à l'Armurerie s'il est encore
-- disponible, sinon le skin par défaut de l'arme.
function ShopService.weaponSkin(player: Player, className: string): string
	local data = DataService.get(player)
	local class = Config.Classes[className]
	if not class then
		return Config.DefaultWeaponSkin
	end
	local skins = data and data.weaponSkins
	local chosen = if typeof(skins) == "table" then skins[class.Weapon] else nil
	return WeaponModels.resolveSkin(class.Weapon, if typeof(chosen) == "string" then chosen else nil)
end

-- Tenue d'un joueur pour une classe : { Chapeau = Item?, Peinture = Item? }
-- Rareté de l'arme de la classe : son niveau d'amélioration (1 = Commune).
-- Dans Studio, workspace:SetAttribute("TestRarete", "Legendaire") montre une rareté à tous.
function ShopService.weaponRarity(player: Player, className: string): string
	local test = workspace:GetAttribute("TestRarete")
	if typeof(test) == "string" and Config.WeaponRarities[test] then
		return test
	end
	local data = DataService.get(player)
	local class = Config.Classes[className]
	local levels = data and data.weaponLevels
	local level = if class and typeof(levels) == "table" then levels[class.Weapon] else nil
	if typeof(level) == "number" then
		for id, rarity in Config.WeaponRarities do
			if rarity.Order == level then
				return id
			end
		end
	end
	return Config.DefaultWeaponRarity
end

function ShopService.lookFor(player: Player, className: string): { [string]: any }?
	local data = DataService.get(player)
	local loadout = data and data.equipped[className]
	local rarity = ShopService.weaponRarity(player, className)
	local skin = ShopService.weaponSkin(player, className)
	if typeof(loadout) ~= "table" then
		return { Rarete = rarity, Skin = skin }
	end
	local look: { [string]: any } = { Rarete = rarity, Skin = skin }
	for _, kind in Catalog.Kinds do
		local item = Catalog.get(loadout[kind])
		if item and data.owned[item.Id] then
			look[kind] = item
		end
	end
	return look
end

----------------------------------------------------------------------
-- Achats Robux
----------------------------------------------------------------------
local productsById: { [number]: any } = {}
local pendingSave: { [string]: boolean } = {} -- reçus crédités en mémoire mais pas encore sauvegardés

local function pruneReceipts(receipts: { [string]: number })
	local list = {}
	for id, time in receipts do
		table.insert(list, { id = id, time = time })
	end
	if #list <= Config.Economy.MaxReceipts then
		return
	end
	table.sort(list, function(a, b)
		return a.time < b.time
	end)
	for i = 1, #list - Config.Economy.MaxReceipts do
		receipts[list[i].id] = nil
	end
end

local function processReceipt(receipt: any): Enum.ProductPurchaseDecision
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	local product = productsById[receipt.ProductId]
	if not player or not product then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	-- On attend que les données soient chargées (le joueur vient peut-être d'arriver).
	local started = os.clock()
	while not DataService.get(player) and player.Parent and os.clock() - started < 15 do
		task.wait(0.5)
	end
	local data = DataService.get(player)
	if not data then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local inMemory = player:GetAttribute("DataInMemory") == true
	if inMemory and not RunService:IsStudio() then
		-- Sauvegarde indisponible : on ne crédite pas un achat qu'on ne pourrait pas garder.
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local purchaseId = tostring(receipt.PurchaseId)
	if data.receipts[purchaseId] and not pendingSave[purchaseId] then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	if not data.receipts[purchaseId] then
		DataService.update(player, function(d)
			d.sardines += product.Sardines
			d.receipts[purchaseId] = os.time()
			pruneReceipts(d.receipts)
		end)
		pendingSave[purchaseId] = true
		Economy.logGain(player, data, data.coins, data.sardines - product.Sardines, "IAP", tostring(receipt.ProductId))
		Economy.notify(player, "Merci ! +" .. product.Sardines .. " 🐟 Sardines d'or")
		ProgressionService.publish(player)
		Economy.onChanged(player)
	end
	if inMemory or DataService.saveNow(player) then
		pendingSave[purchaseId] = nil
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	return Enum.ProductPurchaseDecision.NotProcessedYet
end

function ShopService.products()
	return Config.Products
end

function ShopService.init()
	for _, product in Config.Products do
		if product.ProductId and product.ProductId ~= 0 then
			productsById[product.ProductId] = product
		end
	end
	MarketplaceService.ProcessReceipt = processReceipt
end

return ShopService
