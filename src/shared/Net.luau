--[[
	Net : crée (serveur) ou récupère (client) les RemoteEvents du jeu.
	Client -> serveur : Fire, Melee, FireProjectile, UseAbility, ChooseClass, SetReady, QuickChat, Ping, Meta (fonction)
	Serveur -> client : tout le reste
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local RELIABLE = {
	"Fire",
	"Melee",
	"FireProjectile",
	"ProjectileFx",
	"ProjectileEnd",
	"Explosion",
	"HealFx",
	"Knockback",
	"UseAbility",
	"ChooseClass",
	"SetReady",
	"HitConfirm",
	"Damaged",
	"KillFeed",
	"KillReward",
	"DeathFx",
	"AbilityFx",
	"ZoneCaptured",
	"MatchResults",
	"Notify",
	"ChestOpened",
	"Profile",
	"QuickChat",
	"QuickChatFx",
	"Ping",
	"PingFx",
}
local UNRELIABLE = { "ShotFx" }
local FUNCTIONS = { "Meta" } -- client -> serveur, avec réponse (achats, Casier)

local Net = {}

local folder: Instance
if RunService:IsServer() then
	folder = ReplicatedStorage:FindFirstChild("Remotes") or Instance.new("Folder")
	folder.Name = "Remotes"
	for _, name in RELIABLE do
		if not folder:FindFirstChild(name) then
			local remote = Instance.new("RemoteEvent")
			remote.Name = name
			remote.Parent = folder
		end
	end
	for _, name in UNRELIABLE do
		if not folder:FindFirstChild(name) then
			local remote = Instance.new("UnreliableRemoteEvent")
			remote.Name = name
			remote.Parent = folder
		end
	end
	for _, name in FUNCTIONS do
		if not folder:FindFirstChild(name) then
			local remote = Instance.new("RemoteFunction")
			remote.Name = name
			remote.Parent = folder
		end
	end
	folder.Parent = ReplicatedStorage
else
	folder = ReplicatedStorage:WaitForChild("Remotes")
end

function Net.get(name: string): any
	if RunService:IsServer() then
		return folder:FindFirstChild(name)
	end
	return folder:WaitForChild(name)
end

-- Dossier d'attributs répliqués décrivant l'état de la partie.
function Net.gameState(): Folder
	if RunService:IsServer() then
		local state = ReplicatedStorage:FindFirstChild("GameState")
		if not state then
			state = Instance.new("Folder")
			state.Name = "GameState"
			state.Parent = ReplicatedStorage
		end
		return state :: Folder
	end
	return ReplicatedStorage:WaitForChild("GameState") :: Folder
end

return Net
