local H = require("./harness")
local process = require("@lune/process")
local task = require("@lune/task")
local check = H.check
local Enum = require("@lune/roblox").Enum

-- Faux services Roblox ------------------------------------------------
local storeData = {}
local storeFails = false
local function deepCopy(v)
	if type(v) ~= "table" then
		return v
	end
	local t = {}
	for k, x in v do
		t[k] = deepCopy(x)
	end
	return t
end
H.services.DataStoreService = {
	GetDataStore = function()
		return {
			UpdateAsync = function(_, key, fn)
				if storeFails then
					error("DataStore indisponible (test)")
				end
				local result = fn(deepCopy(storeData[key]))
				if result ~= nil then
					storeData[key] = deepCopy(result)
				end
				return deepCopy(result)
			end,
		}
	end,
}
local playerList = {}
local function signal()
	return { Connect = function() end }
end
H.services.Players = {
	GetPlayers = function()
		return playerList
	end,
	PlayerRemoving = signal(),
	PlayerAdded = signal(),
	GetPlayerByUserId = function(_, id)
		for _, p in playerList do
			if p.UserId == id then
				return p
			end
		end
		return nil
	end,
}
H.services.MarketplaceService = {}
local notes = {}
local profiles = {}
local opened = {} -- coffres ouverts envoyés au client (animation)
local function remote(name)
	return {
		FireClient = function(_, _p, payload, result)
			if name == "ChestOpened" then
				table.insert(opened, { id = payload, result = result })
			end
			if name == "Notify" then
				table.insert(notes, payload)
			end
			if name == "Profile" then
				table.insert(profiles, payload)
			end
		end,
		FireAllClients = function() end,
	}
end
local remotes = {}
H.overrides.Net = {
	get = function(name)
		remotes[name] = remotes[name] or remote(name)
		return remotes[name]
	end,
}
H.overrides.CharacterService = {
	setLookProvider = function() end,
	refreshLook = function() end,
}

local function fakePlayer(id)
	local attrs = {}
	local p = { UserId = id, Name = "Testeur" .. id, DisplayName = "Testeur" .. id, Parent = true }
	function p:GetAttribute(k)
		return attrs[k]
	end
	function p:SetAttribute(k, v)
		attrs[k] = v
	end
	function p:FindFirstChild()
		return nil
	end
	return p
end

-- Chargement ---------------------------------------------------------
local Config = H.load("shared", "Config")
Config.Products[1].ProductId = 123
for _, product in Config.Products do
	if product.Key == "Trousse" then
		product.ProductId = 456
	elseif product.Key == "Cafe" then
		product.ProductId = 789
	elseif product.Key == "Cadeau550" then
		product.ProductId = 555
	end
end
Config.Progression.MinMatchTimeForReward = 0
local Catalog = H.load("shared", "Catalog")
local Season = H.load("shared", "Season")
local DataService = H.load("server/Services", "DataService")
local ProgressionService = H.load("server/Services", "ProgressionService")
local MetaService = H.load("server/Services", "MetaService")
local ShopService = H.load("server/Services", "ShopService")
local MissionService = H.load("server/Services", "MissionService")
local Economy = H.load("server/Services", "Economy")

DataService.init()
ProgressionService.init()
MetaService.init()

local player = fakePlayer(1001)
player:SetAttribute("Class", "Bagarreur")
table.insert(playerList, player)
DataService.load(player)
task.wait(0.1)
local data = DataService.get(player)
check(data ~= nil, "données chargées")
check(player:GetAttribute("DataInMemory") == nil, "pas en mémoire")
check(data.coins == 100, "récompense de connexion jour 1 : " .. tostring(data.coins))
check(data.login.count == 1, "compteur de connexion")
check(#data.missions.daily == 3 and #data.missions.weekly == 3, "missions tirées")
local classCount = 0
for _ in data.missions.class do
	classCount += 1
end
check(classCount == 6, "missions de classe : " .. classCount)
check(#profiles > 0, "profil envoyé au client")
check(player:GetAttribute("Coins") == 100, "attribut Pièces publié")

-- Pas de deuxième récompense de connexion le même jour
MissionService.login(player)
check(data.coins == 100, "connexion une seule fois par jour")

-- Missions
local daily1 = data.missions.daily[1]
local def = H.load("shared", "Missions").get(daily1.id)
local coinsBefore, passBefore = data.coins, data.pass.xp
MissionService.progress(player, def.Stat, def.Target, "Bagarreur")
task.wait(0.1)
check(daily1.done, "mission du jour accomplie")
check(data.coins >= coinsBefore + 100, "récompense de mission en Pièces")
check(data.pass.xp >= passBefore + 300, "récompense de mission en XP de passe")
local coinsAfter = data.coins
MissionService.progress(player, def.Stat, def.Target, "Bagarreur")
task.wait(0.1)
check(data.coins == coinsAfter, "mission pas récompensée deux fois")

-- Mission de classe : XP de classe à la bonne classe
local classEntry = data.missions.class.DocteurRustine
local cdef = H.load("shared", "Missions").get(classEntry.id)
MissionService.progress(player, cdef.Stat, cdef.Target, "Bagarreur")
task.wait(0.05)
check(not classEntry.done, "mission de classe ignorée avec une autre classe")
MissionService.progress(player, cdef.Stat, cdef.Target, "DocteurRustine")
task.wait(0.05)
check(classEntry.done and (data.classXp.DocteurRustine or 0) >= 600, "XP de classe Docteur Rustine")

-- Boutique
data.coins = 10000
local shop = ShopService.current()
local target
for _, id in shop.offers do
	if Catalog.price(Catalog.get(id)).Coins then
		target = id
		break
	end
end
local price = Catalog.price(Catalog.get(target)).Coins
local ok, msg = ShopService.buy(player, target, "Coins")
check(ok, "achat en Pièces : " .. msg)
check(data.owned[target] and data.coins == 10000 - price, "objet ajouté et Pièces retirées")
ok = ShopService.buy(player, target, "Coins")
check(not ok, "pas de double achat")
local notOffered
for _, item in Catalog.Items do
	if item.Source == "shop" and item.Id ~= shop.featured and not table.find(shop.offers, item.Id) then
		notOffered = item.Id
		break
	end
end
check(not ShopService.buy(player, notOffered, "Coins"), "objet hors boutique refusé")
check(not ShopService.buy(player, "BoueeCanard", "Coins"), "objet de passe refusé")
check(not ShopService.buy(player, target, "Robux"), "monnaie inconnue refusée")
data.coins = 0
local feat = Catalog.get(shop.featured)
local fprice = Catalog.price(feat, true)
if fprice.Coins then
	check(not ShopService.buy(player, shop.featured, "Coins"), "pas assez de Pièces")
	check(data.coins == 0, "rien retiré si refus")
end

-- Casier
local item = Catalog.get(target)
ok = ShopService.equip(player, "Bagarreur", item.Kind, target)
check(ok, "équiper un objet possédé")
local look = ShopService.lookFor(player, "Bagarreur")
check(look and look[item.Kind] and look[item.Kind].Id == target, "tenue du Bagarreur")
check(not ShopService.equip(player, "Bagarreur", "Chapeau", "HautDeFormeOr"), "objet non possédé refusé")
check(not ShopService.equip(player, "Inconnu", item.Kind, target), "classe inconnue refusée")
check(not ShopService.equip(player, "Bagarreur", "Chaussures", nil), "emplacement inconnu refusé")
ShopService.equip(player, "Bagarreur", item.Kind, nil)
check(ShopService.lookFor(player, "Bagarreur")[item.Kind] == nil, "retirer un objet")

-- Rareté de l'arme : niveau d'amélioration sauvegardé, ou test Studio
check(ShopService.weaponRarity(player, "Bagarreur") == "Commun", "arme Commune par défaut")
data.weaponLevels[Config.Classes.Bagarreur.Weapon] = 5
check(ShopService.lookFor(player, "Bagarreur").Rarete == "Legendaire", "niveau 5 = Légendaire")
check(ShopService.weaponRarity(player, "Pistonneur") == "Commun", "le niveau est propre à chaque arme")
H.workspaceAttributes.TestRarete = "Rare"
check(ShopService.weaponRarity(player, "Bagarreur") == "Rare", "TestRarete l'emporte dans Studio")
H.workspaceAttributes.TestRarete = "Inconnue"
check(ShopService.weaponRarity(player, "Bagarreur") == "Legendaire", "TestRarete inconnue ignorée")
H.workspaceAttributes.TestRarete = nil
data.weaponLevels.Rivets = nil

-- Passe
Economy.addPassXp(player, 5000)
task.wait(0.05)
local tier = Season.tierFromXp(data.pass.xp)
check(tier >= 5 and data.pass.free == tier, "paliers gratuits remis : " .. data.pass.free .. "/" .. tier)
check(data.pass.prem == 0, "pas de premium sans achat")
data.sardines = 100
check(not ShopService.buyPremium(player), "premium refusé sans assez de Sardines")
data.sardines = 800
ok, msg = ShopService.buyPremium(player)
check(ok, "achat du passe premium : " .. msg)
check(data.pass.premium and data.pass.prem == tier, "paliers premium rattrapés")
check(data.owned.ChapeauCapitaine, "objet premium du palier 1")
check(not ShopService.buyPremium(player), "pas de double premium")

-- Achats Robux
local receipt = { PlayerId = 1001, ProductId = 123, PurchaseId = "R1" }
local sardines0 = data.sardines
local decision = H.services.MarketplaceService.ProcessReceipt(receipt)
check(decision == Enum.ProductPurchaseDecision.PurchaseGranted, "reçu accordé")
check(data.sardines == sardines0 + 200, "Sardines créditées, doublées au premier achat du pack")
decision = H.services.MarketplaceService.ProcessReceipt(receipt)
check(
	decision == Enum.ProductPurchaseDecision.PurchaseGranted and data.sardines == sardines0 + 200,
	"reçu crédité une seule fois"
)
storeFails = true
local receipt2 = { PlayerId = 1001, ProductId = 123, PurchaseId = "R2" }
decision = H.services.MarketplaceService.ProcessReceipt(receipt2)
check(decision == Enum.ProductPurchaseDecision.NotProcessedYet, "pas accordé si la sauvegarde échoue")
check(data.sardines == sardines0 + 300, "crédité une fois en mémoire, sans bonus la deuxième fois")
storeFails = false
decision = H.services.MarketplaceService.ProcessReceipt(receipt2)
check(
	decision == Enum.ProductPurchaseDecision.PurchaseGranted and data.sardines == sardines0 + 300,
	"accordé au nouvel essai sans double crédit"
)
check(storeData["u_1001"].receipts.R2 ~= nil, "reçu sauvegardé")
check(
	H.services.MarketplaceService.ProcessReceipt({ PlayerId = 1001, ProductId = 999, PurchaseId = "R3" })
		== Enum.ProductPurchaseDecision.NotProcessedYet,
	"produit inconnu pas accordé"
)

-- Trousse de l'apprenti et Café du contremaître
local sardines1 = data.sardines
decision = H.services.MarketplaceService.ProcessReceipt({ PlayerId = 1001, ProductId = 456, PurchaseId = "T1" })
check(decision == Enum.ProductPurchaseDecision.PurchaseGranted, "Trousse accordée")
check(data.sardines == sardines1 + 400, "Trousse : Sardines")
check(data.owned.CasquetteContremaitre and data.bought.Trousse, "Trousse : casquette et achat unique noté")
check(data.boosts.stock == 3, "Trousse : 3 cafés en réserve")
check(not ShopService.boostActive(player), "pas de café en cours")
local okBoost = ShopService.useBoost(player)
check(okBoost and ShopService.boostActive(player) and data.boosts.stock == 2, "café bu depuis la réserve")
local until1 = data.boosts.untilTime
H.services.MarketplaceService.ProcessReceipt({ PlayerId = 1001, ProductId = 789, PurchaseId = "C1" })
check(data.boosts.stock == 2, "café acheté en Robux bu tout de suite")
check(data.boosts.untilTime == until1 + Config.Boosts.Minutes * 60, "le temps s'ajoute au café en cours")
local sardines2 = data.sardines
check(ShopService.buyBoost(player), "café acheté en Sardines")
check(data.sardines == sardines2 - Config.Boosts.SardinePrice, "café payé en Sardines")
local xpBonus, coinBonus, names = ProgressionService.shopBonus(player)
check(xpBonus == Config.Boosts.XpMultiplier - 1 and coinBonus == 0 and #names == 1, "bonus du café en fin de partie")
data.boosts.untilTime = 0

-- Abonnement Club du Port : Sardines une fois par jour, bonus d'XP
local subscribed = false
H.services.MarketplaceService.GetUserSubscriptionStatusAsync = function(_, _p, id)
	return { IsSubscribed = subscribed and id == "EXP-TEST" }
end
local club = Config.Subscriptions[1]
club.SubscriptionId = "EXP-TEST"
local sardines3 = data.sardines
ShopService.checkSubscriptions(player)
check(not ShopService.isMember(player, club.Key) and data.sardines == sardines3, "pas abonné : rien")
subscribed = true
ShopService.checkSubscriptions(player)
check(ShopService.isMember(player, club.Key), "abonné")
check(data.sardines == sardines3 + club.DailySardines, "Sardines du jour des abonnés")
ShopService.checkSubscriptions(player)
ShopService.clubDaily(player)
check(data.sardines == sardines3 + club.DailySardines, "une seule fois par jour")
local xpClub = ProgressionService.shopBonus(player)
check(math.abs(xpClub - club.XpBonus) < 1e-9, "bonus d'XP du Club en fin de partie")
data.club.lastDay = 0
ShopService.clubDaily(player)
check(data.sardines == sardines3 + 2 * club.DailySardines, "nouveau jour : nouvelles Sardines")
subscribed = false
ShopService.checkSubscriptions(player)
check(not ShopService.isMember(player, club.Key), "abonnement arrêté")

-- Cadeaux : objet de la boutique en Sardines, pack Robux pour un ami
local friend = fakePlayer(1002)
table.insert(playerList, friend)
DataService.load(friend)
task.wait(0.1)
local friendData = DataService.get(friend)
check(friendData ~= nil, "ami chargé")
data.sardines = 5000
local giftId
for _, id in ShopService.current().offers do
	local it = Catalog.get(id)
	if it and Catalog.price(it, false).Sardines and not friendData.owned[id] then
		giftId = id
		break
	end
end
check(giftId ~= nil, "un objet à offrir en Sardines")
if giftId then
	local cost = Catalog.price(Catalog.get(giftId), false).Sardines
	check(not ShopService.giftItem(player, 1001, giftId), "pas de cadeau à soi-même")
	check(not ShopService.giftItem(player, 4242, giftId), "joueur absent refusé")
	check(not ShopService.giftItem(player, 1002, "Inconnu"), "objet inconnu refusé")
	local okGift = ShopService.giftItem(player, 1002, giftId)
	check(okGift and friendData.owned[giftId], "objet offert à l'ami")
	check(data.sardines == 5000 - cost, "cadeau payé en Sardines par celui qui offre")
	check(friendData.gifts.received == 1 and data.gifts.count == 1, "cadeaux comptés")
	check(not ShopService.giftItem(player, 1002, giftId), "l'ami l'a déjà")
	data.gifts.count = Config.Gifts.MaxPerDay
	check(not ShopService.giftItem(player, 1002, shop.featured), "limite de cadeaux du jour")
	data.gifts.count = 1
end
check(not ShopService.giftIntent(player, 1002, "Sardines100"), "un pack normal ne s'offre pas")
check(not ShopService.giftIntent(player, 1001, "Cadeau550"), "pack cadeau pour soi refusé")
check(ShopService.giftIntent(player, 1002, "Cadeau550"), "ami noté pour le pack cadeau")
local mine, theirs = data.sardines, friendData.sardines
decision = H.services.MarketplaceService.ProcessReceipt({ PlayerId = 1001, ProductId = 555, PurchaseId = "G1" })
check(decision == Enum.ProductPurchaseDecision.PurchaseGranted, "pack cadeau accordé")
check(friendData.sardines == theirs + 550 and data.sardines == mine, "pack cadeau crédité à l'ami")
decision = H.services.MarketplaceService.ProcessReceipt({ PlayerId = 1001, ProductId = 555, PurchaseId = "G1" })
check(friendData.sardines == theirs + 550, "reçu cadeau pas crédité deux fois")
decision = H.services.MarketplaceService.ProcessReceipt({ PlayerId = 1001, ProductId = 555, PurchaseId = "G2" })
check(data.sardines == mine + 550 and friendData.sardines == theirs + 550, "sans ami choisi : pour l'acheteur")

-- Arsenal : plans achetés, amélioration, plan gagné à la victoire, bonus de dégâts
local ArsenalService = H.load("server/Services", "ArsenalService")
local rivets = Config.Classes.Bagarreur.Weapon
data.weaponLevels[rivets] = nil
data.plans = {}
data.coins, data.sardines = 10000, 1000
check(not ArsenalService.upgrade(player, rivets), "amélioration refusée sans plans")
check(not ArsenalService.upgrade(player, "Inconnue"), "arme inconnue refusée")
check(not ArsenalService.buyPlan(player, "Inconnue"), "plan d'arme inconnue refusé")
for _ = 1, Config.Arsenal.PlansPerLevel do
	ArsenalService.buyPlan(player, rivets)
end
check(ArsenalService.plans(data, rivets) == Config.Arsenal.PlansPerLevel, "plans achetés")
check(data.sardines == 1000 - Config.Arsenal.PlansPerLevel * Config.Arsenal.PlanSardines[1], "plans payés en Sardines")
local okUp = ArsenalService.upgrade(player, rivets)
check(okUp and ArsenalService.level(data, rivets) == 2, "arme au niveau 2")
check(data.coins == 10000 - Config.Arsenal.UpgradeCoins[1], "amélioration payée en Pièces")
check(ArsenalService.plans(data, rivets) == 0 and data.plans[rivets .. "_1"] == nil, "plans du niveau 1 utilisés")
check(ShopService.weaponRarity(player, "Bagarreur") == "PeuCommun", "niveau 2 = Peu commune")
check(ArsenalService.winPlan(player, "Bagarreur", 0.99) == nil, "pas de plan au mauvais tirage")
check(ArsenalService.winPlan(player, "Bagarreur", 0) == rivets, "plan gagné à la victoire")
check(data.plans[rivets .. "_2"] == 1, "le plan gagné est du niveau actuel")
data.weaponLevels[rivets] = 5
check(
	not ArsenalService.buyPlan(player, rivets) and not ArsenalService.upgrade(player, rivets),
	"rien après Légendaire"
)
check(ArsenalService.winPlan(player, "Bagarreur", 0) == nil, "pas de plan pour une arme au maximum")
data.weaponLevels[rivets] = nil
data.plans = {}
-- Bonus de dégâts : seulement l'arme de la classe, selon la rareté portée
local WeaponMath = H.load("shared", "WeaponMath")
local legend = 1 + Config.WeaponRarities.Legendaire.DamageBonus
check(WeaponMath.rarityBonus("Bagarreur", "Legendaire", rivets) == legend, "bonus Légendaire")
check(WeaponMath.rarityBonus("Bagarreur", "Legendaire", "Poele") == 1, "pas de bonus hors arme de classe")
check(WeaponMath.rarityBonus(nil, "Legendaire", rivets) == 1, "pas de bonus sans classe (bot)")
check(WeaponMath.rarityBonus("Bagarreur", "Commun", rivets) == 1, "pas de bonus en Commune")
check(Config.WeaponRarities.Legendaire.DamageBonus <= 0.2, "écart de puissance plafonné à 20 %")

-- Arbres de récompenses : compte (rattrapage en un message, prestige) et classe
local ArbreService = H.load("server/Services", "ArbreService")
local Progression = H.load("shared", "Progression")
local weaponOf = Config.Classes.Bagarreur.Weapon
data.plans, data.weaponLevels = {}, {}
data.trees = { prestige = data.prestige, compte = 1, classes = {} }
data.xp = Progression.totalXpForLevel(10)
data.classXp = { Bagarreur = Progression.totalClassXpForLevel(4) }
data.chests = {}
local coinsT = data.coins
local notesBefore = #notes
ArbreService.claim(player)
check(data.chests.Coffre == 1, "arbre du compte : un Coffre au niveau 10")
-- Compte niveaux 2 à 10 : 4 x 100 Pièces (2, 4, 6, 8) + 2 x (1 plan, 200 Pièces) (5, 10) ; classe : 150 + 1 plan.
check(data.coins == coinsT + 400 + 400 + 150, "Pièces des arbres : " .. tostring(data.coins - coinsT))
check(data.plans[weaponOf .. "_1"] == 3, "plans des arbres pour l'arme de la classe")
check(#notes - notesBefore == 2, "un message par arbre en rattrapage")
local summary = ArbreService.summary(data)
check(summary.compte.level == 10 and summary.compte.next.Level == 12, "prochaine récompense du compte")
check(summary.classes.Bagarreur.next.Level == 5, "prochaine récompense de classe (Coffre au niveau 5)")
coinsT = data.coins
ArbreService.claim(player)
check(data.coins == coinsT, "rien en double")
data.prestige += 1
data.xp = Progression.totalXpForLevel(2)
ArbreService.claim(player)
check(data.trees.compte == 2 and data.coins == coinsT + 100, "nouveau prestige : l'arbre du compte repart")
data.weaponLevels[weaponOf] = 5
data.classXp.Bagarreur = Progression.totalClassXpForLevel(8)
coinsT = data.coins
ArbreService.claim(player)
check(data.coins == coinsT + 250 + Config.RewardTrees.MaxedPlanCoins, "arme Légendaire : Pièces à la place du plan")
check(data.chests.Coffre == 2, "arbre de classe : un Coffre au niveau 5")
data.plans, data.weaponLevels = {}, {}

-- Coffres : chances, victoire, ouverture, achat (sauf Petit coffre), comptes restreints
local policyRestricted = false
H.services.PolicyService = {
	GetPolicyInfoForPlayerAsync = function()
		return { ArePaidRandomItemsRestricted = policyRestricted }
	end,
}
local ChestService = H.load("server/Services", "ChestService")
ChestService.refreshPolicy(player)
check(not ChestService.isRestricted(player), "compte autorisé")
for _, id in Config.Chests.Order do
	local sum = 0
	for _, o in ChestService.odds(id) do
		sum += o.chance
	end
	check(math.abs(sum - 1) < 1e-9, id .. " : chances qui font 100 %")
end
data.chests = {}
check(ChestService.winDrop(player, 0.9) == nil, "pas de coffre au-delà de 80,1 %")
check(ChestService.winDrop(player, 0.0005) == "Royal", "Trésor royal à 0,1 %")
check(ChestService.winDrop(player, 0.03) == "Tresor", "Coffre aux trésors à 5 %")
check(ChestService.winDrop(player, 0.2) == "Coffre", "Coffre à 25 %")
check(ChestService.winDrop(player, 0.6) == "Petit", "Petit coffre à 50 %")
check(data.chests.Petit == 1 and data.chests.Royal == 1, "coffres gardés")
check(
	not ChestService.open(player, "Inconnu") and not ChestService.open(player, "Tresor") == false,
	"coffre inconnu refusé"
)
-- Phase d'essai (18 déc.) : coffres gratuits en boutique -> Inventaire ; 1, 10, 100, 1 000 Pièces.
local coinsC = data.coins
local freshChest = ChestService
check(freshChest.open(player, "Petit"), "Petit coffre ouvert")
check(data.chests.Petit == nil, "coffre retiré du stock")
check(data.coins == coinsC + 1, "Petit coffre : 1 Pièce (" .. tostring(data.coins - coinsC) .. ")")
check(not freshChest.open(player, "Petit"), "plus de Petit coffre")
local sardC = data.sardines
local okFree, msgFree = freshChest.buy(player, "Petit")
check(
	okFree and data.chests.Petit == 1 and data.sardines == sardC,
	"coffre gratuit en boutique : " .. tostring(msgFree)
)
for _, id in { "Coffre", "Tresor", "Royal" } do
	data.chests[id] = nil
	check(freshChest.buy(player, id), id .. " pris en boutique")
end
local expected = { Petit = 1, Coffre = 10, Tresor = 100, Royal = 1000 }
for _, id in Config.Chests.Order do
	coinsC = data.coins
	freshChest.open(player, id)
	check(data.coins == coinsC + expected[id], id .. " : " .. expected[id] .. " Pièces")
end
check(
	#opened >= 4 and opened[#opened].id == "Royal" and opened[#opened].result.coins == 1000,
	"animation demandée au client"
)
data.chests.Coffre = Config.Chests.MaxStock
check(not freshChest.buy(player, "Coffre"), "inventaire plein refusé")
data.chests = {}
-- Coffre payant (plus tard) : comptes restreints bloqués
Config.Chests.Types.Coffre.Sardines = 100
data.sardines = 1000
check(freshChest.buy(player, "Coffre") and data.sardines == 900, "Coffre payant : 100 Sardines")
local restrictedPlayer = fakePlayer(1003)
policyRestricted = true
check(freshChest.isRestricted(restrictedPlayer), "compte restreint détecté")
check(restrictedPlayer:GetAttribute("CoffresPayantsInterdits") == true, "le menu cache l'achat")
policyRestricted = false
Config.Chests.Types.Coffre.Sardines = 0
data.chests = {}

-- Fin de partie
ProgressionService.matchStarted()
ProgressionService.joined(player)
for _ = 1, 3 do
	ProgressionService.kill(player)
end
local passXp0 = data.pass.xp
local matches0 = data.stats.matches
local summaries = ProgressionService.matchEnded("Rouge", {}, function()
	return "Rouge"
end)
MetaService.matchEnded(summaries)
task.wait(0.05)
local s = summaries[player]
check(s and s.counted and s.won, "résumé de partie")
check(s.passXp == s.xp and data.pass.xp == passXp0 + s.xp, "XP de passe de la partie")
check(data.stats.matches == matches0 + 1 and data.stats.wins == 1, "statistiques de partie")

-- Sauvegarde et verrou
check(DataService.saveNow(player), "sauvegarde")
check(storeData["u_1001"].owned[target] and storeData["u_1001"].lock.job == "test", "données et verrou sauvegardés")

print(string.format("%d vérifications, %d échecs", H.passes, H.failures))
process.exit(if H.failures == 0 then 0 else 1)
