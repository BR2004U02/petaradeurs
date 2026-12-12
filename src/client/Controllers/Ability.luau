--[[
	Ability : une capacité par classe, un bouton.
	- Ruade (Bagarreur) : bond horizontal de 8 m.
	- Perchoir (Pistonneur) : grappin vers un toit proche.
	Le client se déplace tout de suite ; le serveur tient le temps de recharge.
]]

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Sound = require(Shared.Sound)
local LocalCharacter = require(script.Parent.LocalCharacter)
local Effects = require(script.Parent.Effects)
local Movement = require(script.Parent.Movement)
local Hud = require(script.Parent.Hud)

local useAbilityRemote = Net.get("UseAbility")

local Ability = {}

local readyAt = 0
local active: RBXScriptConnection? = nil

local function stopActive()
	if active then
		active:Disconnect()
		active = nil
	end
end

local function flatLook(): Vector3
	local look = workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)
	return if look.Magnitude > 0.01 then look.Unit else Vector3.new(0, 0, -1)
end

local function ruade(): boolean
	local humanoid, root = LocalCharacter.humanoid, LocalCharacter.root
	if not humanoid or not root then
		return false
	end
	local def = Config.Abilities.Ruade
	local move = humanoid.MoveDirection
	local dir = if move.Magnitude > 0.1 then move.Unit else flatLook()
	local speed = def.Distance / def.Duration
	local finish = os.clock() + def.Duration
	Movement.takeControl(def.Duration)
	root.AssemblyLinearVelocity = dir * speed + Vector3.new(0, def.Lift, 0)
	Effects.puff(root.Position - Vector3.new(0, 2.5, 0), 2)
	stopActive()
	active = RunService.Heartbeat:Connect(function()
		if os.clock() >= finish or not LocalCharacter.alive() then
			stopActive()
			return
		end
		local v = root.AssemblyLinearVelocity
		root.AssemblyLinearVelocity = Vector3.new(dir.X * speed, v.Y, dir.Z * speed)
	end)
	return true
end

local function perchoir(): boolean
	local humanoid, root, character = LocalCharacter.humanoid, LocalCharacter.root, LocalCharacter.character
	if not humanoid or not root or not character then
		return false
	end
	local def = Config.Abilities.Perchoir
	local camera = workspace.CurrentCamera
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local exclude: { Instance } = { character, camera, Effects.folder }
	for _, folderName in { "Bots", "Dummies", "Ragdolls" } do
		local f = workspace:FindFirstChild(folderName)
		if f then
			table.insert(exclude, f)
		end
	end
	params.FilterDescendantsInstances = exclude
	local hit = workspace:Raycast(camera.CFrame.Position, camera.CFrame.LookVector * def.Range, params)
	if not hit or not hit.Instance:IsA("BasePart") then
		Hud.notify("Rien à agripper par là")
		return false
	end
	-- Viser un mur : on monte sur le dessus du bloc ; viser un toit : on y va.
	local target: Vector3
	if hit.Normal.Y > 0.6 then
		target = hit.Position + Vector3.new(0, 3.5, 0)
	else
		local part = hit.Instance :: BasePart
		local top = part.Position.Y + part.Size.Y / 2
		if top - hit.Position.Y > 30 then
			Hud.notify("Trop haut pour le grappin")
			return false
		end
		target = Vector3.new(hit.Position.X, top + 3.5, hit.Position.Z) - hit.Normal * 2
	end
	if target.Y < root.Position.Y - 2 then
		Hud.notify("Le Perchoir sert à monter !")
		return false
	end

	local started = os.clock()
	Movement.takeControl(def.MaxPullTime)
	humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
	Effects.rope(root, hit.Position, def.MaxPullTime)
	stopActive()
	active = RunService.Heartbeat:Connect(function()
		local offset = target - root.Position
		if offset.Magnitude < 3 or os.clock() - started > def.MaxPullTime or not LocalCharacter.alive() then
			stopActive()
			Movement.takeControl(0)
			root.AssemblyLinearVelocity = Vector3.new(0, 25, 0) + flatLook() * 8
			return
		end
		root.AssemblyLinearVelocity = offset.Unit * def.PullSpeed
	end)
	return true
end

-- Saut-fusée (Boumboum) : grand bond vers le haut et l'avant ; le serveur projette les ennemis proches.
local function sautFusee(): boolean
	local humanoid, root = LocalCharacter.humanoid, LocalCharacter.root
	if not humanoid or not root then
		return false
	end
	local def = Config.Abilities.SautFusee
	humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
	Movement.takeControl(0.6)
	root.AssemblyLinearVelocity = flatLook() * def.Forward + Vector3.new(0, def.Lift, 0)
	Effects.puff(root.Position - Vector3.new(0, 2.5, 0), 3)
	Effects.confetti(root.Position - Vector3.new(0, 2.5, 0), Vector3.yAxis, 16, 30)
	return true
end

-- Glissade invisible (Fouine) : petite ruée, le serveur rend le personnage invisible 2 s.
local function furtif(): boolean
	local humanoid, root = LocalCharacter.humanoid, LocalCharacter.root
	if not humanoid or not root then
		return false
	end
	local def = Config.Abilities.Furtif
	local move = humanoid.MoveDirection
	local dir = if move.Magnitude > 0.1 then move.Unit else flatLook()
	local speed = def.Distance / def.Duration
	local finish = os.clock() + def.Duration
	Movement.takeControl(def.Duration)
	humanoid.CameraOffset = Vector3.new(0, -1.4, 0)
	stopActive()
	active = RunService.Heartbeat:Connect(function()
		if os.clock() >= finish or not LocalCharacter.alive() then
			humanoid.CameraOffset = Vector3.zero
			stopActive()
			return
		end
		local v = root.AssemblyLinearVelocity
		root.AssemblyLinearVelocity = Vector3.new(dir.X * speed, v.Y, dir.Z * speed)
	end)
	Hud.notify("Invisible ! (tirer te fait repérer)")
	return true
end

-- Capacités entièrement gérées par le serveur (bouclier, pique-nique)
local function serverOnly(): boolean
	return LocalCharacter.alive()
end

local HANDLERS: { [string]: () -> boolean } = {
	Ruade = ruade,
	Perchoir = perchoir,
	SautFusee = sautFusee,
	Furtif = furtif,
	Barrique = serverOnly,
	PiqueNique = serverOnly,
}

function Ability.use()
	if not LocalCharacter.alive() then
		return
	end
	local class = LocalCharacter.class()
	local def = Config.Abilities[class.Ability]
	if not def or os.clock() < readyAt then
		return
	end
	local handler = HANDLERS[class.Ability]
	local ok = if handler then handler() else false
	if ok then
		readyAt = os.clock() + def.Cooldown
		Sound.play("Ability", nil, 0.05)
		useAbilityRemote:FireServer(class.Ability)
	end
end

function Ability.init()
	LocalCharacter.Changed:Connect(function()
		readyAt = 0
		stopActive()
	end)
	RunService.RenderStepped:Connect(function()
		local class = LocalCharacter.class()
		local def = Config.Abilities[class.Ability]
		if def then
			Hud.setAbility(def.Name, readyAt - os.clock(), def.Cooldown)
		end
	end)
	-- Effet des capacités des autres joueurs (nuage de poussière)
	Net.get("AbilityFx").OnClientEvent:Connect(function(model: Model, _name: string)
		if model and model ~= LocalCharacter.character then
			local root = model:FindFirstChild("HumanoidRootPart") :: BasePart?
			if root then
				Effects.puff(root.Position - Vector3.new(0, 2.5, 0), 2)
			end
		end
	end)
end

return Ability
