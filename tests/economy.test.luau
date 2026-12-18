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
local function remote(name)
	return {
		FireClient = function(_, _p, payload)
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
