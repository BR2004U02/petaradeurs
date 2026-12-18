--[[
	ShopService : boutique du jour, Vedette de la semaine, Casier (équiper),
	passe premium, achats Robux (produits développeur, passes, abonnement Club du
	Port), cadeaux entre joueurs et suivi des achats (Analytics).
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
local Analytics = require(script.Parent.Analytics)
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

-- Ce qu'un produit rapporte, appliqué dans la sauvegarde. Renvoie les Sardines créditées
-- et le message de remerciement.
local function grant(d: any, product: any): (number, string)
	local kind = product.Kind or "Sardines"
	if kind == "Sardines" then
		local amount = product.Sardines
		if Config.Economy.FirstPurchaseBonus and not d.firstPacks[product.Key] then
			amount *= 2
		end
		d.firstPacks[product.Key] = true
		d.sardines += amount
		return amount, "Merci ! +" .. amount .. " 🐟 Sardines d'or"
	end
	local sardines = product.Sardines or 0
	d.sardines += sardines
	d.boosts.stock += product.Boosts or 0
	if product.Item and Catalog.get(product.Item) then
		d.owned[product.Item] = true
	end
	if product.OncePerAccount then
		d.bought[product.Key] = true
	end
	if kind == "Cadeau" then
		-- L'ami a quitté le serveur avant la fin de l'achat : rien n'est perdu.
		return sardines, "Ton ami est parti : les " .. sardines .. " 🐟 Sardines d'or sont pour toi"
	end
	if kind == "Trousse" then
		return sardines, "Bienvenue sur le chantier ! Ta Trousse de l'apprenti est dans ton Casier"
	end
	return sardines, "Merci ! Le café est servi"
end

-- Cadeaux Robux : ami choisi avant d'ouvrir la fenêtre d'achat. { [UserId] = { target, key, time } }
local giftIntents: { [number]: { target: number, key: string, time: number } } = {}

-- Ami qui recevra le cadeau payé par buyer (nil s'il est parti ou si le choix est trop vieux).
local function giftTarget(buyer: Player, product: any): Player?
	local intent = giftIntents[buyer.UserId]
	if not intent or intent.key ~= product.Key or os.clock() - intent.time > Config.Gifts.IntentSeconds then
		return nil
	end
	local target = Players:GetPlayerByUserId(intent.target)
	if not target or target == buyer or not DataService.get(target) then
		return nil
	end
	if target:GetAttribute("DataInMemory") == true and not RunService:IsStudio() then
		return nil -- sa sauvegarde ne marche pas : le cadeau serait perdu
	end
	return target
end

-- Statistiques d'achat Robux (Creator Dashboard > Analytics > Événements personnalisés).
local function logPurchase(player: Player, product: any, robux: number?, first: boolean)
	Analytics.custom(player, "AchatRobux", robux or product.Robux or 0, {
		[Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = product.Key,
		[Enum.AnalyticsCustomFieldKeys.CustomField02.Name] = product.Kind or "Sardines",
		[Enum.AnalyticsCustomFieldKeys.CustomField03.Name] = if first then "PremierAchat" else "Rachat",
	})
	Analytics.funnel(player, "Achat", product.Key)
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
		local credited, message = 0, ""
		local first = next(data.receipts) == nil
		local friend = if product.Kind == "Cadeau" then giftTarget(player, product) else nil
		if friend then
			-- Le pack va à l'ami ; le reçu reste chez l'acheteur (c'est lui que Roblox relance).
			local friendData = DataService.get(friend) :: any
			local before = friendData.sardines
			DataService.update(friend, function(d)
				d.sardines += product.Sardines
				d.gifts.received += 1
			end)
			Economy.logGain(friend, friendData, friendData.coins, before, "IAP", product.Key)
			Economy.notify(
				friend,
				string.format("🎁 %s t'offre %d 🐟 Sardines d'or !", player.DisplayName, product.Sardines)
			)
			Economy.onChanged(friend)
			task.spawn(DataService.saveNow, friend)
			message = string.format("Cadeau envoyé à %s : %d 🐟", friend.DisplayName, product.Sardines)
		end
		giftIntents[player.UserId] = nil
		DataService.update(player, function(d)
			if not friend then
				credited, message = grant(d, product)
			end
			d.receipts[purchaseId] = os.time()
			pruneReceipts(d.receipts)
		end)
		pendingSave[purchaseId] = true
		if credited > 0 then
			Economy.logGain(player, data, data.coins, data.sardines - credited, "IAP", tostring(receipt.ProductId))
		end
		logPurchase(player, product, receipt.CurrencySpent, first)
		if product.Kind == "Boost" then
			ShopService.useBoost(player) -- le café acheté se boit tout de suite (ou s'ajoute au temps restant)
		end
		Economy.notify(player, message)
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

----------------------------------------------------------------------
-- Café du contremaître (XP x2 pendant Config.Boosts.Minutes)
----------------------------------------------------------------------
function ShopService.boostActive(player: Player): boolean
	local data = DataService.get(player)
	return data ~= nil and data.boosts.untilTime > os.time()
end

-- Boit un café de la réserve : le temps s'ajoute à celui du café en cours.
function ShopService.useBoost(player: Player): (boolean, string)
	local data = DataService.get(player)
	if not data then
		return false, "Données pas encore chargées"
	end
	if data.boosts.stock <= 0 then
		return false, "Plus de café en réserve"
	end
	DataService.update(player, function(d)
		d.boosts.stock -= 1
		d.boosts.untilTime = math.max(os.time(), d.boosts.untilTime) + Config.Boosts.Minutes * 60
	end)
	Economy.onChanged(player)
	return true, string.format("Café bu : XP x%d pendant %d min !", Config.Boosts.XpMultiplier, Config.Boosts.Minutes)
end

-- Achète un café avec des Sardines d'or et le boit.
function ShopService.buyBoost(player: Player): (boolean, string)
	local data = DataService.get(player)
	if not data then
		return false, "Données pas encore chargées"
	end
	if not Economy.spend(player, 0, Config.Boosts.SardinePrice, "Cafe") then
		return false, "Pas assez de Sardines d'or"
	end
	DataService.update(player, function(d)
		d.boosts.stock += 1
	end)
	local ok, message = ShopService.useBoost(player)
	task.spawn(DataService.saveNow, player)
	return ok, message
end

----------------------------------------------------------------------
-- Passes de jeu (Carte du Port VIP)
----------------------------------------------------------------------
local passOwned: { [Player]: { [string]: boolean } } = {}

local function setPass(player: Player, key: string, owned: boolean)
	passOwned[player] = passOwned[player] or {}
	passOwned[player][key] = owned
	player:SetAttribute("Pass_" .. key, owned)
end

function ShopService.ownsPass(player: Player, key: string): boolean
	local owned = passOwned[player]
	return owned ~= nil and owned[key] == true
end

-- { [Key] = true } des passes possédés, pour le menu.
function ShopService.passesOf(player: Player): { [string]: boolean }
	return passOwned[player] or {}
end

local function checkPasses(player: Player)
	for _, pass in Config.GamePasses do
		if player:GetAttribute("StudioTestProfile") then
			setPass(player, pass.Key, true) -- profil de test : tout est débloqué
		elseif pass.GamePassId ~= 0 then
			local ok, owned = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.GamePassId)
			end)
			if ok then
				setPass(player, pass.Key, owned == true)
			end
		end
	end
	Economy.onChanged(player)
end

----------------------------------------------------------------------
-- Abonnement Club du Port (abonnement d'expérience Roblox, en Robux)
----------------------------------------------------------------------
local members: { [Player]: { [string]: boolean } } = {}

function ShopService.isMember(player: Player, key: string): boolean
	local m = members[player]
	return m ~= nil and m[key] == true
end

-- { [Key] = true } des abonnements actifs, pour le menu.
function ShopService.membershipsOf(player: Player): { [string]: boolean }
	return members[player] or {}
end

-- Sardines du jour des abonnés (une fois par jour Clock.day, même sur plusieurs serveurs).
function ShopService.clubDaily(player: Player)
	local data = DataService.get(player)
	if not data then
		return
	end
	local today = Clock.day()
	for _, sub in Config.Subscriptions do
		if ShopService.isMember(player, sub.Key) and data.club.lastDay ~= today and (sub.DailySardines or 0) > 0 then
			DataService.update(player, function(d)
				d.club.lastDay = today
			end)
			Economy.grant(player, { sardines = sub.DailySardines }, sub.Name .. " : cadeau du jour", "TimedReward")
			Analytics.custom(player, "ClubSardinesDuJour", sub.DailySardines)
		end
	end
end

local function setMember(player: Player, key: string, active: boolean)
	members[player] = members[player] or {}
	local was = members[player][key] == true
	members[player][key] = active
	player:SetAttribute("Club_" .. key, active)
	if active ~= was then
		local sub
		for _, s in Config.Subscriptions do
			if s.Key == key then
				sub = s
			end
		end
		if active and sub then
			Analytics.custom(player, "AbonnementActif", 1, {
				[Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = key,
			})
		end
	end
end

-- Lit l'état des abonnements auprès de Roblox (à l'arrivée et à chaque changement).
local function checkSubscriptions(player: Player)
	for _, sub in Config.Subscriptions do
		if player:GetAttribute("StudioTestProfile") then
			setMember(player, sub.Key, true) -- profil de test : tout est débloqué
		elseif sub.SubscriptionId ~= "" then
			local ok, status = pcall(function()
				return (MarketplaceService :: any):GetUserSubscriptionStatusAsync(player, sub.SubscriptionId)
			end)
			if ok and typeof(status) == "table" then
				setMember(player, sub.Key, status.IsSubscribed == true)
			end
		end
	end
	ShopService.clubDaily(player)
	Economy.onChanged(player)
end
ShopService.checkSubscriptions = checkSubscriptions

----------------------------------------------------------------------
-- Cadeaux
----------------------------------------------------------------------
local function giftable(player: Player, targetId: any): (Player?, string?)
	if not Config.Gifts.Enabled then
		return nil, "Les cadeaux sont fermés pour l'instant"
	end
	local target = if typeof(targetId) == "number" then Players:GetPlayerByUserId(targetId) else nil
	if not target or not DataService.get(target) then
		return nil, "Ce joueur n'est plus sur le serveur"
	end
	if target == player then
		return nil, "Tu ne peux pas t'offrir un cadeau"
	end
	return target, nil
end

-- Offre un objet de la boutique du jour à un autre joueur, payé en Sardines d'or.
function ShopService.giftItem(player: Player, targetId: any, itemId: any): (boolean, string)
	local target, why = giftable(player, targetId)
	if not target then
		return false, why :: string
	end
	local item = Catalog.get(itemId)
	local data = DataService.get(player)
	local targetData = DataService.get(target)
	if not item or not data or not targetData then
		return false, "Objet introuvable"
	end
	local shop = ShopService.current()
	local featured = shop.featured == item.Id
	if not featured and not table.find(shop.offers, item.Id) then
		return false, "Cet objet n'est plus en boutique"
	end
	if targetData.owned[item.Id] then
		return false, target.DisplayName .. " a déjà cet objet"
	end
	local today = Clock.day()
	local count = if data.gifts.day == today then data.gifts.count else 0
	if count >= Config.Gifts.MaxPerDay then
		return false, "Assez de cadeaux pour aujourd'hui !"
	end
	local cost = Catalog.price(item, featured).Sardines
	if not cost then
		return false, "Cet objet ne s'offre pas"
	end
	if not Economy.spend(player, 0, cost, "Cadeau_" .. item.Id) then
		return false, "Pas assez de Sardines d'or"
	end
	DataService.update(player, function(d)
		d.gifts.day = today
		d.gifts.count = count + 1
	end)
	DataService.update(target, function(d)
		d.owned[item.Id] = true
		d.gifts.received += 1
	end)
	Analytics.custom(player, "CadeauObjet", cost, {
		[Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = item.Id,
	})
	Economy.notify(target, string.format("🎁 %s t'offre %s ! Il est dans ton Casier", player.DisplayName, item.Name))
	task.spawn(DataService.saveNow, player)
	task.spawn(DataService.saveNow, target)
	Economy.onChanged(player)
	Economy.onChanged(target)
	return true, string.format("%s offert à %s !", item.Name, target.DisplayName)
end

-- Note l'ami qui recevra le prochain pack Robux « Cadeau » ; le client ouvre ensuite l'achat.
function ShopService.giftIntent(player: Player, targetId: any, productKey: any): (boolean, string)
	local target, why = giftable(player, targetId)
	if not target then
		return false, why :: string
	end
	for _, product in Config.Products do
		if product.Key == productKey and product.Kind == "Cadeau" then
			if product.ProductId == 0 then
				return false, "Cette offre arrive bientôt"
			end
			giftIntents[player.UserId] = { target = target.UserId, key = product.Key, time = os.clock() }
			Analytics.funnel(player, "Fenetre", product.Key)
			return true, ""
		end
	end
	return false, "Offre inconnue"
end

----------------------------------------------------------------------
-- Suivi des achats : entonnoir Boutique ouverte -> fenêtre d'achat -> achat
----------------------------------------------------------------------
local OFFER_KEYS: { [string]: boolean } = {}

-- Le menu signale l'ouverture de la boutique et l'ouverture d'une fenêtre d'achat Robux.
function ShopService.track(player: Player, step: any, key: any): (boolean, string)
	if step == "Boutique" then
		Analytics.funnel(player, "Boutique", nil)
	elseif step == "Fenetre" and typeof(key) == "string" and OFFER_KEYS[key] then
		Analytics.funnel(player, "Fenetre", key)
	end
	return true, ""
end

-- Bonus de boutique en fin de partie : café (XP) et Carte du Port (Pièces).
local function shopBonus(player: Player): (number, number, { string })
	local xp, coins, names = 0, 0, {}
	if ShopService.boostActive(player) then
		xp += Config.Boosts.XpMultiplier - 1
		table.insert(names, "Café du contremaître : XP x" .. Config.Boosts.XpMultiplier)
	end
	for _, sub in Config.Subscriptions do
		if sub.XpBonus and ShopService.isMember(player, sub.Key) then
			xp += sub.XpBonus
			table.insert(names, sub.Name .. " : +" .. math.floor(sub.XpBonus * 100 + 0.5) .. " % d'XP")
		end
	end
	for _, pass in Config.GamePasses do
		if pass.CoinBonus and ShopService.ownsPass(player, pass.Key) then
			coins += pass.CoinBonus
			table.insert(names, pass.Name .. " : +" .. math.floor(pass.CoinBonus * 100 + 0.5) .. " % de Pièces")
		end
	end
	return xp, coins, names
end

function ShopService.init()
	for _, product in Config.Products do
		if product.ProductId and product.ProductId ~= 0 then
			productsById[product.ProductId] = product
		end
	end
	for _, product in Config.Products do
		OFFER_KEYS[product.Key] = true
	end
	for _, pass in Config.GamePasses do
		OFFER_KEYS[pass.Key] = true
	end
	for _, sub in Config.Subscriptions do
		OFFER_KEYS[sub.Key] = true
	end
	MarketplaceService.ProcessReceipt = processReceipt
	ProgressionService.shopBonus = shopBonus
	DataService.Loaded:Connect(function(player: Player)
		task.spawn(checkPasses, player)
		task.spawn(checkSubscriptions, player)
	end)
	-- Abonnement pris, renouvelé ou arrêté pendant la session.
	local statusChanged = (Players :: any).UserSubscriptionStatusChanged
	if statusChanged then
		statusChanged:Connect(function(player: Player, _subscriptionId: string)
			task.spawn(checkSubscriptions, player)
		end)
	end
	local subFinished = (MarketplaceService :: any).PromptSubscriptionPurchaseFinished
	if subFinished then
		subFinished:Connect(function(player: Player, subscriptionId: string, attempted: boolean)
			if not attempted then
				return
			end
			for _, sub in Config.Subscriptions do
				if sub.SubscriptionId == subscriptionId then
					-- L'inscription peut prendre quelques secondes chez Roblox.
					for _, delay in { 2, 10 } do
						task.delay(delay, function()
							if player.Parent and not ShopService.isMember(player, sub.Key) then
								checkSubscriptions(player)
								if ShopService.isMember(player, sub.Key) then
									Economy.notify(player, "Bienvenue au " .. sub.Name .. " !")
									logPurchase(
										player,
										{ Key = sub.Key, Kind = "Abonnement", Robux = sub.Robux },
										nil,
										false
									)
								end
							end
						end)
					end
				end
			end
		end)
	end
	if MarketplaceService.PromptGamePassPurchaseFinished then
		MarketplaceService.PromptGamePassPurchaseFinished:Connect(
			function(player: Player, gamePassId: number, purchased: boolean)
				if not purchased then
					return
				end
				for _, pass in Config.GamePasses do
					if pass.GamePassId == gamePassId then
						setPass(player, pass.Key, true)
						logPurchase(player, { Key = pass.Key, Kind = "Passe", Robux = pass.Robux }, nil, false)
						Economy.notify(player, "Merci ! " .. pass.Name .. " activée")
						Economy.onChanged(player)
					end
				end
			end
		)
	end
	-- Fenêtre d'achat fermée sans payer : utile pour voir quelle offre fait hésiter.
	if MarketplaceService.PromptProductPurchaseFinished then
		MarketplaceService.PromptProductPurchaseFinished:Connect(
			function(userId: number, productId: number, purchased: boolean)
				local player = Players:GetPlayerByUserId(userId)
				local product = productsById[productId]
				if player and product and not purchased then
					Analytics.custom(player, "AchatAnnule", 1, {
						[Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = product.Key,
					})
				end
			end
		)
	end
	Players.PlayerRemoving:Connect(function(player)
		passOwned[player] = nil
		members[player] = nil
		giftIntents[player.UserId] = nil
	end)
end

return ShopService
