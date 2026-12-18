--[[
	LobbyCamera : au lobby, caméra à la 3e personne et pas d'arme, pour voir sa
	tenue (chapeau, traînée, peinture). Dans la zone du stand de tir (partie
	« ZoneStandTir » posée par MapBuilder), la caméra glisse jusqu'à la tête :
	1re personne et arme en main. En partie : 1re personne bloquée, arme toujours là.
	Réglages : Config.LobbyCamera.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)

local LobbyCamera = {}

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local firstPerson = true -- mode voulu en ce moment
local glide: { from: number, to: number, start: number }? = nil
local zone: BasePart? = nil

local function settings()
	return Config.LobbyCamera
end

local function rootPosition(): Vector3?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	return root and root.Position
end

-- Vrai si le joueur est dans la zone du stand de tir.
function LobbyCamera.inRange(): boolean
	if not zone or not zone.Parent then
		zone = workspace:FindFirstChild("ZoneStandTir", true) :: BasePart?
	end
	local position = rootPosition()
	if not zone or not position then
		return false
	end
	local p = zone.CFrame:PointToObjectSpace(position)
	local half = zone.Size / 2
	return math.abs(p.X) <= half.X and math.abs(p.Y) <= half.Y and math.abs(p.Z) <= half.Z
end

-- Vrai si le joueur a son arme : en partie, ou au lobby dans la zone du stand de tir.
function LobbyCamera.weaponAllowed(): boolean
	return not settings().Enabled or player:GetAttribute("InMatch") == true or LobbyCamera.inRange()
end

-- Vrai quand la caméra est loin de la tête : l'arme vue à la 1re personne se cache.
function LobbyCamera.thirdPerson(): boolean
	local character = player.Character
	local head = character and character:FindFirstChild("Head") :: BasePart?
	if not head then
		return false
	end
	return (camera.CFrame.Position - head.Position).Magnitude > 2
end

local function setZoom(min: number, max: number)
	player.CameraMaxZoomDistance = math.max(min, max)
	player.CameraMinZoomDistance = min
end

local function currentDistance(): number
	return (camera.Focus.Position - camera.CFrame.Position).Magnitude
end

-- Passe en 1re ou 3e personne ; glide = la caméra glisse au lieu de sauter.
local function switch(wantFirst: boolean, smooth: boolean)
	firstPerson = wantFirst
	local C = settings()
	if not smooth then
		glide = nil
		if wantFirst then
			player.CameraMode = Enum.CameraMode.LockFirstPerson
			setZoom(0.5, 0.5)
		else
			player.CameraMode = Enum.CameraMode.Classic
			setZoom(C.Zoom, C.Zoom)
			task.defer(function()
				if not firstPerson and not glide then
					setZoom(C.MinZoom, C.MaxZoom)
				end
			end)
		end
		return
	end
	player.CameraMode = Enum.CameraMode.Classic
	glide = {
		from = math.clamp(currentDistance(), 0.5, C.MaxZoom),
		to = if wantFirst then 0.5 else C.Zoom,
		start = os.clock(),
	}
end

local function update()
	local C = settings()
	local inMatch = player:GetAttribute("InMatch") == true
	local wantFirst = not C.Enabled or inMatch or LobbyCamera.inRange()
	if wantFirst ~= firstPerson then
		-- Entrée en partie : direct ; au lobby (stand de tir) : glissade.
		switch(wantFirst, not inMatch and C.Enabled)
	end
	local g = glide
	if g then
		local alpha = math.clamp((os.clock() - g.start) / C.GlideTime, 0, 1)
		local eased = 1 - (1 - alpha) ^ 3
		local d = g.from + (g.to - g.from) * eased
		setZoom(d, d)
		if alpha >= 1 then
			glide = nil
			if firstPerson then
				player.CameraMode = Enum.CameraMode.LockFirstPerson
				setZoom(0.5, 0.5)
			else
				setZoom(C.MinZoom, C.MaxZoom)
			end
		end
	end
end

function LobbyCamera.init()
	player.CharacterAdded:Connect(function()
		-- Réapparition : pas de glissade, on se place tout de suite.
		task.defer(function()
			local C = settings()
			switch(not C.Enabled or player:GetAttribute("InMatch") == true or LobbyCamera.inRange(), false)
		end)
	end)
	switch(true, false)
	RunService.Heartbeat:Connect(update)
end

return LobbyCamera
