--[[
	LobbyCamera : au lobby, caméra à la 3e personne pour voir sa tenue (chapeau,
	traînée, peinture) ; en partie, retour à la 1re personne bloquée.
	Molette (ou pincer) pour rapprocher la caméra : tout près, on repasse en
	1re personne et l'arme réapparaît (stand de tir).
	Réglages : Config.LobbyCamera.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)

local LobbyCamera = {}

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- Vrai quand la caméra est loin de la tête : l'arme vue à la 1re personne se cache.
function LobbyCamera.thirdPerson(): boolean
	local character = player.Character
	local head = character and character:FindFirstChild("Head") :: BasePart?
	if not head then
		return false
	end
	return (camera.CFrame.Position - head.Position).Magnitude > 2
end

local function apply()
	local C = Config.LobbyCamera
	if C.Enabled and not player:GetAttribute("InMatch") then
		player.CameraMaxZoomDistance = C.MaxZoom
		player.CameraMode = Enum.CameraMode.Classic
		-- On part de la distance voulue, puis le joueur règle à la molette.
		player.CameraMinZoomDistance = C.Zoom
		task.defer(function()
			player.CameraMinZoomDistance = 0.5
		end)
	else
		player.CameraMode = Enum.CameraMode.LockFirstPerson
		player.CameraMinZoomDistance = 0.5
		player.CameraMaxZoomDistance = 0.5
	end
end

function LobbyCamera.init()
	player:GetAttributeChangedSignal("InMatch"):Connect(apply)
	player.CharacterAdded:Connect(function()
		task.defer(apply)
	end)
	apply()
end

return LobbyCamera
