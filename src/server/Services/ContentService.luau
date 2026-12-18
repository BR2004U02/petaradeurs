--[[
	ContentService : dans chaque serveur de jeu, applique la version publiée de
	la banque de contenu (réglages faits dans l'Atelier) par-dessus Config.

	- Au démarrage : lit la version publiée, la vérifie (Content.sanitize) et
	  l'applique avant que les autres services ne démarrent. Banque injoignable
	  ou abîmée : on joue avec les valeurs du code, le jeu ne tombe jamais.
	- Les clients reçoivent les mêmes surcharges (StringValue « ContenuActif »
	  dans ReplicatedStorage, en JSON) pour afficher les bons chiffres.
	- À chaque publication, l'Atelier prévient par MessagingService : le serveur
	  relit la banque et applique la nouvelle version entre deux manches (jamais
	  au milieu d'un combat). Relecture de secours toutes les CheckInterval s.
	Une seule lecture DataStore par serveur et par publication.
]]

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local MessagingService = game:GetService("MessagingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)
local Net = require(Shared.Net)

local ContentBank = require(script.Parent.ContentBank)

local ContentService = {}
ContentService.version = 0
ContentService.defaults = nil :: any

local bank: any = nil
local pending: any = nil -- version reçue, en attente de la fin de la manche
local holder: StringValue

local function publishToClients(version: number, overrides: any)
	holder.Value = HttpService:JSONEncode({ version = version, overrides = overrides })
	holder:SetAttribute("Version", version)
end

-- Applique une entrée « publie » de la banque (déjà lue).
local function applyEntry(entry: any)
	local clean, errors = Content.sanitize(entry.overrides, ContentService.defaults)
	for _, e in errors do
		warn("[Contenu] valeur écartée :", e)
	end
	Content.apply(Config, ContentService.defaults, clean)
	ContentService.version = entry.version or 0
	publishToClients(ContentService.version, clean)
	print(string.format("[Contenu] version v%d appliquée", ContentService.version))
end

local function fetch(): any?
	if not bank then
		return nil
	end
	local ok, entry = pcall(function()
		return bank:published()
	end)
	if not ok then
		warn("[Contenu] banque injoignable, on garde la version actuelle :", entry)
		return nil
	end
	return entry
end

-- Applique la version en attente si on n'est pas en plein combat.
local function tryApplyPending(force: boolean?)
	if not pending then
		return
	end
	local phase = Net.gameState():GetAttribute("Phase")
	if phase == "Match" and not force then
		return
	end
	local entry = pending
	pending = nil
	applyEntry(entry)
end

local function check()
	local entry = fetch()
	if entry and (entry.version or 0) ~= ContentService.version then
		pending = entry
		tryApplyPending()
	end
end

function ContentService.init()
	ContentService.defaults = Content.capture(Config)
	holder = Instance.new("StringValue")
	holder.Name = "ContenuActif"
	holder.Parent = ReplicatedStorage
	publishToClients(0, {})

	local ok, store = pcall(function()
		return DataStoreService:GetDataStore(Config.Atelier.StoreName)
	end)
	if ok then
		bank = ContentBank.new(store, ContentService.defaults, Config.Atelier)
		local entry = fetch()
		if entry and (entry.version or 0) > 0 then
			applyEntry(entry)
		end
	else
		warn("[Contenu] DataStore indisponible, valeurs du code :", store)
	end

	-- Abonnement en tâche à part : dans Studio (lieu non publié), SubscribeAsync peut
	-- attendre indéfiniment et bloquait tout le démarrage du serveur.
	if bank then
		task.spawn(function()
			local subscribed, err = pcall(function()
				MessagingService:SubscribeAsync(Config.Atelier.Topic, function(message)
					local data = message.Data
					local urgent = type(data) == "table" and data.urgent == true
					task.spawn(function()
						check()
						tryApplyPending(urgent)
					end)
				end)
			end)
			if not subscribed then
				warn("[Contenu] avis de l'Atelier indisponibles :", err)
			end
		end)
	end

	-- Fin de manche : la version en attente s'applique ; relecture de secours.
	Net.gameState():GetAttributeChangedSignal("Phase"):Connect(function()
		tryApplyPending()
	end)
	task.spawn(function()
		while true do
			task.wait(Config.Atelier.CheckInterval)
			check()
		end
	end)
end

return ContentService
