--[[
	DataService : sauvegarde des joueurs dans un DataStore.
	- Chargement avec plusieurs essais et verrou de session (un seul serveur
	  écrit les données d'un joueur à la fois, pour ne jamais perdre d'achat).
	- Sauvegarde automatique, à la déconnexion et à l'arrêt du serveur.
	- Dans Studio sans accès aux API (ou jeu non publié), on joue avec des
	  données en mémoire et on prévient le joueur.
]]

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Signal = require(Shared.Signal)
local Progression = require(Shared.Progression)
local Catalog = require(Shared.Catalog)

local DataService = {}
DataService.Loaded = Signal.new() -- (player, data)
DataService.available = true

local DATA_VERSION = 1

export type Data = {
	version: number,
	xp: number,
	prestige: number,
	coins: number,
	sardines: number,
	classXp: { [string]: number },
	stats: { matches: number, wins: number, kills: number, deaths: number, captures: number },
	lastFirstWinDay: number, -- jour (UTC) de la dernière « première victoire du jour »
	receipts: { [string]: number }, -- achats Robux déjà crédités : PurchaseId -> date
	owned: { [string]: boolean }, -- cosmétiques possédés (jalon M4)
	equipped: { [string]: any },
	tutorialDone: boolean,
	settings: {
		sens: number,
		low: boolean,
		colorblind: boolean,
		volume: number,
		lang: string?, -- "auto", "fr" ou "en"
		binds: { [string]: { [string]: string } }?, -- touches changées (Shared.Controls)
	}, -- onglet Réglages (M7)
	-- Jalon M4
	missions: {
		day: number,
		daily: { { id: string, p: number, done: boolean } },
		week: number,
		weekly: { { id: string, p: number, done: boolean } },
		classWeek: number,
		class: { [string]: { id: string, p: number, done: boolean } },
	},
	login: { lastDay: number, count: number },
	lastMode: string, -- dernier mode choisi (présélectionné, jalon M6)
	pass: { season: string, xp: number, premium: boolean, free: number, prem: number },
	lock: { job: string, time: number }?,
	weaponLevels: { [string]: number }, -- niveau 1 à 5 de chaque arme (= sa rareté)
	weaponSkins: { [string]: string }, -- skin choisi à l'Armurerie, par arme
	boosts: { stock: number, untilTime: number }, -- cafés en réserve, fin du café en cours (os.time)
	bought: { [string]: boolean }, -- offres uniques déjà achetées (Trousse de l'apprenti)
	firstPacks: { [string]: boolean }, -- packs de Sardines déjà achetés une fois (bonus x2 utilisé)
	plans: { [string]: number }, -- plans d'arme possédés, clé « <Arme>_<niveau> » (Arsenal)
	trees: { prestige: number, compte: number, classes: { [string]: number } }, -- arbres : dernier niveau récompensé
	chests: { [string]: number }, -- coffres gardés, par sorte (Config.Chests)
	club: { lastDay: number }, -- abonnement Club du Port : dernier jour où les Sardines ont été données
	gifts: { day: number, count: number, received: number }, -- cadeaux faits aujourd'hui, reçus au total
}

local function defaultData(): Data
	return {
		version = DATA_VERSION,
		xp = 0,
		prestige = 0,
		coins = 0,
		sardines = 0,
		classXp = {},
		stats = { matches = 0, wins = 0, kills = 0, deaths = 0, captures = 0 },
		lastFirstWinDay = 0,
		receipts = {},
		owned = {},
		equipped = {},
		tutorialDone = false,
		settings = { sens = 1, low = false, colorblind = false, volume = 1, lang = "auto", binds = {} },
		missions = { day = 0, daily = {}, week = 0, weekly = {}, classWeek = 0, class = {} },
		login = { lastDay = 0, count = 0 },
		lastMode = "Chantier",
		pass = { season = "", xp = 0, premium = false, free = 0, prem = 0 },
		lock = nil,
		weaponLevels = {},
		weaponSkins = {},
		boosts = { stock = 0, untilTime = 0 },
		bought = {},
		firstPacks = {},
		plans = {},
		trees = { prestige = 0, compte = 1, classes = {} },
		chests = {},
		club = { lastDay = 0 },
		gifts = { day = 0, count = 0, received = 0 },
	}
end

-- Complète les anciennes sauvegardes avec les champs ajoutés depuis.
local function migrate(data: any): Data
	local base = defaultData()
	for key, value in base do
		if data[key] == nil then
			data[key] = value
		end
	end
	for key, value in base.stats do
		if data.stats[key] == nil then
			data.stats[key] = value
		end
	end
	data.version = DATA_VERSION
	return data
end

local store: DataStore? = nil
local save: (Player, boolean) -> boolean
local profiles: { [Player]: Data } = {}
local dirty: { [Player]: boolean } = {}

local function keyFor(player: Player): string
	-- Profil « Nouveau » de Studio : sauvegarde à part (Config.Debug.StudioProfile).
	local suffix = player:GetAttribute("SaveSuffix")
	return "u_" .. player.UserId .. (if typeof(suffix) == "string" then suffix else "")
end

-- Profil de test choisi dans Studio : attribut « ProfilTest » de Workspace, sinon Config.
-- Hors Studio : toujours "Reel".
function DataService.studioProfile(player: Player?): string
	if not RunService:IsStudio() then
		return "Reel"
	end
	-- Choix du menu admin (F5), puis attribut de Workspace, puis Config.
	local chosen = player and player:GetAttribute("ProfilChoisi")
	if typeof(chosen) ~= "string" or chosen == "" then
		chosen = workspace:GetAttribute("ProfilTest")
	end
	if typeof(chosen) ~= "string" or chosen == "" then
		chosen = Config.Debug.StudioProfile
	end
	if chosen == "Complet" or chosen == "NouveauZero" or chosen == "Reel" then
		return chosen
	end
	return "Nouveau"
end

local function jobId(): string
	return if game.JobId ~= "" then game.JobId else "studio"
end

local function initStore()
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(Config.Data.StoreName)
	end)
	if ok then
		store = result
	else
		DataService.available = false
		warn("[Pétaradeurs] DataStore indisponible, données en mémoire seulement :", result)
	end
end

----------------------------------------------------------------------
-- Chargement
----------------------------------------------------------------------
local function tryLoad(player: Player, steal: boolean, fresh: boolean?): Data?
	local ds = store :: DataStore
	local lockedByUs = false
	local ok, result = pcall(function()
		return ds:UpdateAsync(keyFor(player), function(old)
			local data = migrate(if fresh then defaultData() else old or defaultData())
			local lock = data.lock
			if
				lock
				and lock.job ~= jobId()
				and os.time() - lock.time < Config.Data.SessionLockTimeout
				and not steal
			then
				return nil -- un autre serveur tient ces données : on n'écrit pas
			end
			data.lock = { job = jobId(), time = os.time() }
			lockedByUs = true
			return data
		end)
	end)
	if ok and lockedByUs and result then
		return migrate(result)
	end
	if not ok then
		warn("[Pétaradeurs] Échec de chargement pour", player.Name, result)
		-- « Publish the place » / pas d'accès API : on passe en mémoire.
		if typeof(result) == "string" and (result:find("publish") or result:find("API") or result:find("403")) then
			DataService.available = false
		end
	end
	return nil
end

-- Profil de test de Studio (Config.Debug.StudioProfile = "Complet") : tout est débloqué pour tester
-- cosmétiques, classes, passe et prestige. Gardé en mémoire, jamais sauvegardé.
local function studioProfile(): Data
	local debug = Config.Debug
	local data = defaultData()
	data.xp = Progression.totalXpForLevel(Config.Progression.MaxLevel)
	data.prestige = debug.StudioPrestige or 0
	data.coins = debug.StudioCoins or 0
	data.sardines = debug.StudioSardines or 0
	data.tutorialDone = true
	local unlocks = 0
	for _, matches in Config.Onboarding.TabUnlocks do
		unlocks = math.max(unlocks, matches)
	end
	data.stats.matches = unlocks
	data.boosts = { stock = 5, untilTime = 0 } -- de quoi essayer le Café du contremaître
	data.chests = { Petit = 2, Coffre = 1, Tresor = 1, Royal = 1 } -- de quoi essayer les coffres
	-- De quoi essayer l'amélioration de chaque arme de classe à l'Armurerie.
	for _, class in Config.Classes do
		data.plans[class.Weapon .. "_1"] = Config.Arsenal.PlansPerLevel
	end
	-- Tous les cosmétiques du catalogue (boutique, passe, connexion, accueil).
	for _, item in Catalog.Items do
		data.owned[item.Id] = true
	end
	-- Toutes les classes au niveau de classe max.
	local classXp = Progression.totalClassXpForLevel(Config.Progression.MaxClassLevel)
	for className in Config.Classes do
		data.classXp[className] = classXp
	end
	-- Passe premium de la saison en cours, tous les paliers atteints et déjà reçus.
	local tiers = Config.Season.Tiers
	data.pass = {
		season = Config.Season.Id,
		xp = tiers * Config.Season.TierXp,
		premium = true,
		free = tiers,
		prem = tiers,
	}
	return data
end

-- Choix du profil de test Studio (menu admin F5), gardé d'une session Studio à l'autre.
local function choiceKey(player: Player): string
	return "u_" .. player.UserId .. "_studio_choix"
end

local function readStudioChoice(player: Player): string?
	if not store or not DataService.available then
		return nil
	end
	local ds = store :: DataStore
	local ok, value = pcall(function()
		return ds:GetAsync(choiceKey(player))
	end)
	return if ok and typeof(value) == "string" then value else nil
end

function DataService.load(player: Player): Data
	local data: Data? = nil
	if RunService:IsStudio() and player:GetAttribute("ProfilChoisi") == nil then
		player:SetAttribute("ProfilChoisi", readStudioChoice(player))
	end
	local mode = DataService.studioProfile(player)
	local fresh = mode == "NouveauZero" or player:GetAttribute("ProfilRemiseAZero") == true
	player:SetAttribute("ProfilRemiseAZero", nil)
	if mode == "Nouveau" or fresh then
		player:SetAttribute("SaveSuffix", "_studio_nouveau")
		player:SetAttribute("StudioNewPlayer", true)
	end
	if mode == "Complet" then
		-- On ne lit ni n'écrit la sauvegarde en ligne (pas de verrou posé non plus).
		data = studioProfile()
		player:SetAttribute("DataInMemory", true)
		player:SetAttribute("StudioTestProfile", true)
	elseif store and DataService.available then
		for attempt = 1, Config.Data.LoadAttempts do
			-- Au dernier essai, on reprend le verrou : l'autre serveur est sans doute arrêté.
			data = tryLoad(player, attempt == Config.Data.LoadAttempts, fresh)
			if data or not DataService.available or not player.Parent then
				break
			end
			task.wait(math.min(2 * attempt, 8))
		end
	end
	if not data then
		data = defaultData()
		player:SetAttribute("DataInMemory", true)
	end
	profiles[player] = data :: Data
	if player.Parent then
		DataService.Loaded:Fire(player, data)
	else
		-- Le joueur est parti pendant le chargement : on rend le verrou tout de suite.
		save(player, true)
		profiles[player] = nil
	end
	return data :: Data
end

----------------------------------------------------------------------
-- Sauvegarde
----------------------------------------------------------------------
function save(player: Player, release: boolean): boolean
	local data = profiles[player]
	if not data or not store or not DataService.available or player:GetAttribute("DataInMemory") then
		return false
	end
	local ds = store :: DataStore
	for attempt = 1, 3 do
		local stolen = false
		local ok, err = pcall(function()
			ds:UpdateAsync(keyFor(player), function(old)
				-- Ne jamais écraser des données reprises par un autre serveur.
				if old and old.lock and old.lock.job ~= jobId() then
					stolen = true
					return nil
				end
				stolen = false
				local copy = table.clone(data)
				copy.lock = if release then nil else { job = jobId(), time = os.time() }
				return copy
			end)
		end)
		if ok and stolen then
			-- Un autre serveur a repris le joueur : on arrête d'écrire ici.
			warn("[Pétaradeurs] Données reprises par un autre serveur pour", player.Name)
			player:SetAttribute("DataInMemory", true)
			return false
		end
		if ok then
			dirty[player] = nil
			return true
		end
		warn("[Pétaradeurs] Échec de sauvegarde pour", player.Name, err)
		task.wait(attempt)
	end
	return false
end

function DataService.get(player: Player): Data?
	return profiles[player]
end

-- Modifie les données et les marque à sauvegarder.
function DataService.update(player: Player, fn: (Data) -> ())
	local data = profiles[player]
	if data then
		fn(data)
		dirty[player] = true
	end
end

-- Sauvegarde immédiate (après un achat, par exemple).
function DataService.saveNow(player: Player): boolean
	return save(player, false)
end

-- Studio seulement (menu admin F5) : change de profil de test sans relancer.
-- mode : "Nouveau", "Complet" ou "NouveauZero" (remise à zéro du profil Nouveau).
function DataService.switchStudioProfile(player: Player, mode: string): (boolean, string)
	if not RunService:IsStudio() then
		return false, "Seulement dans Studio"
	end
	if mode ~= "Nouveau" and mode ~= "Complet" and mode ~= "NouveauZero" then
		return false, "Profil inconnu"
	end
	save(player, true) -- garde la progression du profil quitté (rien pour Complet, en mémoire)
	profiles[player] = nil
	dirty[player] = nil
	for _, name in { "SaveSuffix", "StudioNewPlayer", "StudioTestProfile", "DataInMemory" } do
		player:SetAttribute(name, nil)
	end
	local chosen = if mode == "NouveauZero" then "Nouveau" else mode
	player:SetAttribute("ProfilChoisi", chosen)
	player:SetAttribute("ProfilRemiseAZero", mode == "NouveauZero")
	if store and DataService.available then
		local ds = store :: DataStore
		task.spawn(pcall, function()
			ds:SetAsync(choiceKey(player), chosen)
		end)
	end
	DataService.load(player)
	if mode == "NouveauZero" then
		return true, "Profil nouveau joueur remis à zéro"
	end
	return true, if chosen == "Complet" then "Profil tout débloqué" else "Profil nouveau joueur"
end

function DataService.init()
	initStore()
	Players.PlayerRemoving:Connect(function(player)
		save(player, true)
		profiles[player] = nil
		dirty[player] = nil
	end)
	game:BindToClose(function()
		if RunService:IsStudio() and not DataService.available then
			return
		end
		local pending = 0
		for player in profiles do
			pending += 1
			task.spawn(function()
				save(player, true)
				pending -= 1
			end)
		end
		local started = os.clock()
		while pending > 0 and os.clock() - started < 25 do
			task.wait(0.2)
		end
	end)
	task.spawn(function()
		while true do
			task.wait(Config.Data.AutosaveInterval)
			for player in profiles do
				-- On rafraîchit aussi le verrou, même sans changement.
				task.spawn(save, player, false)
			end
		end
	end)
end

return DataService
