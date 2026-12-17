--[[
	AtelierService : serveur du lieu privé « Atelier » (plateforme admin).

	- À l'arrivée, tout compte sans rôle est expulsé (le lieu reste privé de toute façon).
	- L'interface envoie ses demandes par la RemoteFunction « Atelier » ;
	  AtelierApi vérifie le rôle, les limites et le schéma, puis écrit dans la banque.
	- Après une publication, les serveurs de jeu sont prévenus par MessagingService.
	- Dans Studio sans accès aux DataStores, la banque vit en mémoire (rien n'est gardé).
]]

local DataStoreService = game:GetService("DataStoreService")
local MessagingService = game:GetService("MessagingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)

local ContentBank = require(script.Parent.ContentBank)
local AtelierApi = require(script.Parent.AtelierApi)

local AtelierService = {}

local function groupRank(player: Player): number
	if game.CreatorType ~= Enum.CreatorType.Group then
		return 0
	end
	local ok, rank = pcall(function()
		return player:GetRankInGroup(game.CreatorId)
	end)
	return if ok then rank else 0
end

local function openBank(defaults: any): (any, boolean)
	local ok, store = pcall(function()
		return DataStoreService:GetDataStore(Config.Atelier.StoreName)
	end)
	if ok then
		-- Vérifie que les DataStores répondent vraiment (Studio sans accès aux API).
		local reachable = pcall(function()
			store:GetAsync("publie")
		end)
		if reachable then
			return ContentBank.new(store, defaults, Config.Atelier), true
		end
	end
	warn("[Atelier] DataStore indisponible : banque en mémoire, rien ne sera gardé.")
	return ContentBank.new(ContentBank.memoryStore(), defaults, Config.Atelier), false
end

function AtelierService.init()
	local defaults = Content.capture(Config)
	local bank, persistent = openBank(defaults)

	-- Rang dans le groupe propriétaire, lu une fois à l'arrivée.
	local ranks: { [number]: number } = {}

	local function ownerCheck(userId: number): boolean
		if RunService:IsStudio() then
			return true -- test local dans Studio : la personne devant l'écran est le Propriétaire
		end
		local creator = {
			type = if game.CreatorType == Enum.CreatorType.Group then "Group" else "User",
			id = game.CreatorId,
			groupRank = ranks[userId],
		}
		return AtelierApi.isOwner(userId, creator)
	end

	local api = AtelierApi.new(bank, ownerCheck, {
		onPublished = function(entry)
			task.spawn(function()
				local ok, err = pcall(function()
					MessagingService:PublishAsync(Config.Atelier.Topic, { version = entry.version })
				end)
				if not ok then
					warn("[Atelier] avis de publication non envoyé (les parties relisent d'elles-mêmes) :", err)
				end
			end)
		end,
	})

	local remote = Instance.new("RemoteFunction")
	remote.Name = "Atelier"
	remote.Parent = ReplicatedStorage
	ReplicatedStorage:SetAttribute("AtelierBanquePersistante", persistent)

	remote.OnServerInvoke = function(player: Player, request: any)
		local result = api:handle(player.UserId, request)
		if type(request) == "table" and request.action == "etat" and result.ok then
			result.persistent = persistent
		end
		return result
	end

	local function onPlayer(player: Player)
		ranks[player.UserId] = groupRank(player)
		local ok, role = pcall(function()
			return api:roleOf(player.UserId)
		end)
		if not ok then
			-- Banque injoignable : seul le Propriétaire en dur peut entrer.
			role = if ownerCheck(player.UserId) then "Proprietaire" else nil
		end
		if not role then
			player:Kick("L'Atelier est réservé à l'équipe des Pétaradeurs.")
			return
		end
		player:SetAttribute("AtelierRole", role)
		pcall(function()
			bank:log({ by = player.UserId, role = role, action = "connexion", target = player.Name })
		end)
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayer, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		ranks[player.UserId] = nil
	end)
end

return AtelierService
