--[[
	MetaService : le lien entre le menu du client et l'économie.
	- Envoie au client son « profil » (monnaies, Casier, missions, passe, boutique)
	  à chaque changement.
	- Reçoit les demandes du menu (acheter, équiper, passe premium) par la
	  RemoteFunction Meta, avec une limite de fréquence.
	- Branche les statistiques de partie sur les missions et le passe.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Clock = require(Shared.Clock)
local Season = require(Shared.Season)
local Controls = require(Shared.Controls)
local DataService = require(script.Parent.DataService)
local Economy = require(script.Parent.Economy)
local MissionService = require(script.Parent.MissionService)
local ShopService = require(script.Parent.ShopService)
local CharacterService = require(script.Parent.CharacterService)
local ArsenalService = require(script.Parent.ArsenalService)
local ArbreService = require(script.Parent.ArbreService)
local ChestService = require(script.Parent.ChestService)

local MetaService = {}

local profileRemote = Net.get("Profile")
local metaRemote = Net.get("Meta")

local pushQueued: { [Player]: boolean } = {}
local requestTimes: { [Player]: { number } } = {}

local function buildProfile(player: Player)
	local data = DataService.get(player)
	if not data then
		return nil
	end
	Economy.ensureSeason(data)
	return {
		coins = data.coins,
		sardines = data.sardines,
		owned = data.owned,
		equipped = data.equipped,
		weaponSkins = data.weaponSkins,
		weaponLevels = data.weaponLevels,
		plans = data.plans,
		trees = ArbreService.summary(data),
		chests = data.chests,
		missions = data.missions,
		login = data.login,
		pass = {
			xp = data.pass.xp,
			tier = Season.tierFromXp(data.pass.xp),
			premium = data.pass.premium,
		},
		shop = ShopService.current(),
		seasonActive = Clock.seasonActive(),
		inMemory = player:GetAttribute("DataInMemory") == true,
		settings = data.settings,
		matches = data.stats.matches, -- les onglets du menu s'allument au fil des parties
		tutorialDone = data.tutorialDone,
		boosts = { stock = data.boosts.stock, left = math.max(0, data.boosts.untilTime - os.time()) },
		bought = data.bought,
		firstPacks = data.firstPacks,
		passes = ShopService.passesOf(player),
		club = ShopService.membershipsOf(player),
		clubToday = data.club.lastDay == Clock.day(),
		giftsLeft = Config.Gifts.MaxPerDay - (if data.gifts.day == Clock.day() then data.gifts.count else 0),
	}
end

-- Envoie le profil au client (une seule fois par image, même après plusieurs changements).
function MetaService.push(player: Player)
	if pushQueued[player] then
		return
	end
	pushQueued[player] = true
	task.defer(function()
		pushQueued[player] = nil
		if player.Parent then
			local profile = buildProfile(player)
			if profile then
				profileRemote:FireClient(player, profile)
			end
		end
	end)
end

local function allowed(player: Player): boolean
	local now = os.clock()
	local times = requestTimes[player] or {}
	requestTimes[player] = times
	while times[1] and now - times[1] > 1 do
		table.remove(times, 1)
	end
	if #times >= 8 then
		return false
	end
	table.insert(times, now)
	return true
end

local ACTIONS: { [string]: (Player, ...any) -> (boolean, string) } = {
	Buy = function(player: Player, itemId: any, currency: any)
		return ShopService.buy(player, itemId, currency)
	end,
	Equip = function(player: Player, className: any, kind: any, itemId: any)
		local ok, message = ShopService.equip(player, className, kind, itemId)
		-- Dans le lobby, on voit tout de suite sa nouvelle tenue.
		if ok and not player:GetAttribute("InMatch") and player:GetAttribute("Class") == className then
			CharacterService.refreshLook(player)
		end
		return ok, message
	end,
	EquipSkin = function(player: Player, weaponId: any, skinId: any)
		local ok, message = ShopService.equipSkin(player, weaponId, skinId)
		local class = Config.Classes[player:GetAttribute("Class")]
		if ok and not player:GetAttribute("InMatch") and class and class.Weapon == weaponId then
			CharacterService.refreshLook(player)
		end
		return ok, message
	end,
	BuyPremium = function(player: Player)
		return ShopService.buyPremium(player)
	end,
	UseBoost = function(player: Player)
		return ShopService.useBoost(player)
	end,
	BuyBoost = function(player: Player)
		return ShopService.buyBoost(player)
	end,
	-- Arsenal : améliorer l'arme d'une classe, acheter un plan.
	UpgradeWeapon = function(player: Player, weaponId: any)
		local ok, message = ArsenalService.upgrade(player, weaponId)
		local class = Config.Classes[player:GetAttribute("Class")]
		if ok and not player:GetAttribute("InMatch") and class and class.Weapon == weaponId then
			CharacterService.refreshLook(player) -- nouvelle rareté visible tout de suite
		end
		return ok, message
	end,
	BuyPlan = function(player: Player, weaponId: any)
		return ArsenalService.buyPlan(player, weaponId)
	end,
	-- Coffres : ouvrir un coffre gardé, en acheter un en Sardines (ouvert tout de suite).
	OpenChest = function(player: Player, chestId: any)
		return ChestService.open(player, chestId)
	end,
	BuyChest = function(player: Player, chestId: any)
		return ChestService.buy(player, chestId)
	end,
	-- Cadeaux : objet de la boutique payé en Sardines, ou ami choisi avant un pack Robux.
	GiftItem = function(player: Player, targetId: any, itemId: any)
		return ShopService.giftItem(player, targetId, itemId)
	end,
	GiftIntent = function(player: Player, targetId: any, productKey: any)
		return ShopService.giftIntent(player, targetId, productKey)
	end,
	-- Suivi des achats (statistiques seulement).
	Track = function(player: Player, step: any, key: any)
		return ShopService.track(player, step, key)
	end,
	-- Onglet Réglages : valeurs bornées, appliquées par le client, gardées dans la sauvegarde.
	SaveSettings = function(player: Player, settings: any)
		if typeof(settings) ~= "table" then
			return false, ""
		end
		local function number(value: any, low: number, high: number, default: number): number
			return if typeof(value) == "number" and value == value then math.clamp(value, low, high) else default
		end
		DataService.update(player, function(d)
			d.settings = {
				sens = number(settings.sens, 0.2, 3, 1),
				low = settings.low == true,
				colorblind = settings.colorblind == true,
				volume = number(settings.volume, 0, 1, 1),
				lang = if settings.lang == "fr" or settings.lang == "en" then settings.lang else "auto",
				binds = Controls.sanitize(settings.binds),
			}
		end)
		return true, ""
	end,
	-- Studio seulement : menu admin (F5), profil nouveau joueur / tout débloqué.
	StudioProfile = function(player: Player, mode: any)
		if typeof(mode) ~= "string" then
			return false, "Profil inconnu"
		end
		local ok, message = DataService.switchStudioProfile(player, mode)
		if ok then
			if not player:GetAttribute("InMatch") then
				CharacterService.refreshLook(player)
			end
			MetaService.push(player)
		end
		return ok, message
	end,
	Refresh = function(player: Player)
		MetaService.push(player)
		return true, ""
	end,
}

-- Ajoute une action au menu (groupe, parties privées…), depuis un autre service.
function MetaService.register(action: string, handler: (Player, ...any) -> (boolean, string))
	ACTIONS[action] = handler
end

local function onInvoke(player: Player, action: any, ...: any): (boolean, string)
	if not allowed(player) then
		return false, "Doucement !"
	end
	local handler = typeof(action) == "string" and ACTIONS[action]
	if not handler then
		return false, "Action inconnue"
	end
	if not DataService.get(player) then
		return false, "Données en cours de chargement"
	end
	local ok, success, message = pcall(handler, player, ...)
	if not ok then
		warn("[Pétaradeurs] Erreur Meta", action, success)
		return false, "Erreur, réessaie"
	end
	return success, message
end

----------------------------------------------------------------------
-- Statistiques de partie -> missions et passe
----------------------------------------------------------------------
function MetaService.stat(player: Player, stat: string, amount: number, className: string?)
	MissionService.progress(player, stat, amount, className)
end

-- Après ProgressionService.matchEnded : missions « parties » et « victoires », XP de passe.
function MetaService.matchEnded(summaries: { [Player]: any })
	for player, summary in summaries do
		if player.Parent and summary.counted then
			MissionService.progress(player, "matches", 1, summary.class)
			if summary.won then
				MissionService.progress(player, "wins", 1, summary.class)
				summary.plan = ArsenalService.winPlan(player, summary.class)
				summary.chest = ChestService.winDrop(player)
			end
			if Clock.seasonActive() then
				local data = DataService.get(player)
				local passBefore = if data and data.pass.season == Config.Season.Id then data.pass.xp else 0
				Economy.addPassXp(player, summary.xp)
				summary.passXp = summary.xp
				-- Barre du passe de l'écran de fin : palier et avancée avant / après.
				local passAfter = if data then data.pass.xp else passBefore + summary.xp
				local tierXp, tiers = Config.Season.TierXp, Config.Season.Tiers
				summary.passTierBefore = math.min(tiers, math.floor(passBefore / tierXp))
				summary.passTierAfter = math.min(tiers, math.floor(passAfter / tierXp))
				summary.passFracBefore = if summary.passTierBefore >= tiers then 1 else (passBefore % tierXp) / tierXp
				summary.passFracAfter = if summary.passTierAfter >= tiers then 1 else (passAfter % tierXp) / tierXp
			end
			ArbreService.claim(player) -- niveaux de compte et de classe gagnés pendant la partie
			MetaService.push(player) -- nombre de parties : de nouveaux onglets peuvent s'allumer
		end
	end
end

function MetaService.init()
	Economy.onChanged = MetaService.push
	ShopService.init()
	ChestService.init()
	CharacterService.setLookProvider(ShopService.lookFor)
	metaRemote.OnServerInvoke = onInvoke

	DataService.Loaded:Connect(function(player: Player)
		MissionService.refresh(player)
		MissionService.login(player)
		ArbreService.claim(player) -- rattrapage des arbres de récompenses
		MetaService.push(player)
	end)
	Players.PlayerRemoving:Connect(function(player)
		pushQueued[player] = nil
		requestTimes[player] = nil
	end)

	-- Changement de jour en cours de session : nouvelles missions et nouvelle boutique.
	local lastDay = Clock.day()
	task.spawn(function()
		while true do
			task.wait(30)
			local day = Clock.day()
			if day ~= lastDay then
				lastDay = day
				for _, player in Players:GetPlayers() do
					if DataService.get(player) then
						MissionService.refresh(player)
						MissionService.login(player)
						ShopService.clubDaily(player)
						MetaService.push(player)
						Economy.notify(player, "Nouvelle journée : nouvelles missions et nouvelle boutique !")
					end
				end
			end
		end
	end)
	-- Rappel : sans produit configuré, les packs affichent « Bientôt ».
	local configured = 0
	for _, product in Config.Products do
		if product.ProductId ~= 0 then
			configured += 1
		end
	end
	if configured == 0 then
		warn("[Pétaradeurs] Aucun produit développeur configuré (Config.Products) : packs de Sardines désactivés")
	end
end

return MetaService
