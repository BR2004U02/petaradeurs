--[[
	Movement : sprint, double saut, glissade, trampolines.
	Le client possède la physique de son personnage (Humanoid Roblox) :
	les mouvements sont donc appliqués ici, sans attendre le serveur.
]]

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Sound = require(Shared.Sound)
local LocalCharacter = require(script.Parent.LocalCharacter)
local Effects = require(script.Parent.Effects)

local player = Players.LocalPlayer
local gameState = Net.gameState()
local M = Config.Movement

local Movement = {}

local jumpedEvent = Instance.new("BindableEvent")
Movement.Jumped = jumpedEvent.Event -- chaque saut du personnage (tutoriel)

local sprintHeld = false
local firingHeld = false
local sprinting = false
local lastSprintEnd = 0
local forwardSince: number? = nil
local doubleJumped = false
local jumpStartedAt = 0
local lastJumpRequest = 0
local sliding = false
local slideEnd = 0
local slideReadyAt = 0
local slideDir = Vector3.zero
local slideSpeed = 0
local externalControlUntil = 0 -- capacités qui pilotent la vitesse (Ruade, Perchoir)

-- Tyrolienne
type Ride = { from: Vector3, to: Vector3, length: number, distance: number }
local ride: Ride? = nil
local zipReadyAt = 0

function Movement.setSprintHeld(held: boolean)
	sprintHeld = held
end

function Movement.setFiringHeld(held: boolean)
	firingHeld = held
end

function Movement.isSprinting(): boolean
	return sprinting or sliding
end

-- On ne tire pas en sprint, et on reprend le tir 0,15 s après.
function Movement.canFire(): boolean
	return not sprinting and not sliding and (os.clock() - lastSprintEnd) >= M.SprintFireRecovery
end

function Movement.takeControl(duration: number)
	externalControlUntil = os.clock() + duration
	sliding = false
end

local function frozen(): boolean
	return gameState:GetAttribute("Phase") == "End" and player:GetAttribute("InMatch") == true
end

local function flatLook(): Vector3
	local look = workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)
	return if look.Magnitude > 0.01 then look.Unit else Vector3.new(0, 0, -1)
end

function Movement.slide()
	local humanoid, root = LocalCharacter.humanoid, LocalCharacter.root
	if not humanoid or not root or not LocalCharacter.alive() or frozen() then
		return
	end
	if sliding or os.clock() < slideReadyAt or humanoid.FloorMaterial == Enum.Material.Air then
		return
	end
	if not sprinting then
		return -- la glissade se déclenche après un sprint
	end
	local move = humanoid.MoveDirection
	slideDir = if move.Magnitude > 0.1 then move.Unit else flatLook()
	slideSpeed = M.SprintSpeed * LocalCharacter.class().SpeedMultiplier * M.SlideMultiplier
	sliding = true
	slideEnd = os.clock() + M.SlideDuration
	slideReadyAt = slideEnd + M.SlideCooldown
	humanoid.CameraOffset = Vector3.new(0, -1.6, 0)
	Effects.puff(root.Position - Vector3.new(0, 2.5, 0), 1.2)
end

----------------------------------------------------------------------
-- Tyrolienne : on l'attrape en passant près d'une poignée, on lâche avec Saut.
----------------------------------------------------------------------
local Z = Config.Zipline

local function zipPoint(r: Ride, distance: number): Vector3
	local alpha = math.clamp(distance / r.length, 0, 1)
	local sag = Z.Sag * 4 * alpha * (1 - alpha)
	return r.from:Lerp(r.to, alpha) - Vector3.new(0, sag + Z.HangOffset, 0)
end

local function endRide(boost: boolean)
	local humanoid, root = LocalCharacter.humanoid, LocalCharacter.root
	local r = ride
	ride = nil
	zipReadyAt = os.clock() + Z.Cooldown
	if humanoid then
		humanoid.PlatformStand = false
		humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
	end
	if root and r then
		local dir = ((r.to - r.from) * Vector3.new(1, 0, 1)).Unit
		root.AssemblyLinearVelocity = dir * (if boost then Z.Speed * 0.6 else Z.Speed * 0.4) + Vector3.new(0, 25, 0)
	end
	Movement.takeControl(0.3)
end

function Movement.isRiding(): boolean
	return ride ~= nil
end

local function tryGrabZipline(root: BasePart)
	if ride or os.clock() < zipReadyAt then
		return
	end
	local map = workspace:FindFirstChild("Map")
	local folder = map and map:FindFirstChild("Tyroliennes")
	if not folder then
		return
	end
	for _, rope in folder:GetChildren() do
		if rope:GetAttribute("Zipline") then
			for _, side in { "A", "B" } do
				local grab = rope:GetAttribute("Grab" .. side)
				if typeof(grab) == "Vector3" then
					local offset = root.Position - grab
					local flat = Vector3.new(offset.X, 0, offset.Z).Magnitude
					if flat <= Z.GrabRadius and math.abs(offset.Y) < 4 then
						local from = rope:GetAttribute("End" .. side)
						local to = rope:GetAttribute(if side == "A" then "EndB" else "EndA")
						if typeof(from) == "Vector3" and typeof(to) == "Vector3" then
							ride = { from = from, to = to, length = (to - from).Magnitude, distance = 0 }
							sliding = false
							if LocalCharacter.humanoid then
								LocalCharacter.humanoid.PlatformStand = true
								LocalCharacter.humanoid.CameraOffset = Vector3.zero
							end
							Sound.play("Ability", nil, 0.05)
							return
						end
					end
				end
			end
		end
	end
end

local function updateRide(dt: number, root: BasePart)
	local r = ride
	if not r then
		return
	end
	r.distance += Z.Speed * dt
	if r.distance >= r.length then
		endRide(true)
		return
	end
	local pos = zipPoint(r, r.distance)
	local ahead = zipPoint(r, math.min(r.length, r.distance + 1))
	local dir = ahead - pos
	-- On garde l'orientation horizontale de la caméra (vue à la première personne).
	root.CFrame = CFrame.lookAt(pos, pos + flatLook())
	root.AssemblyLinearVelocity = if dir.Magnitude > 0 then dir.Unit * Z.Speed else Vector3.zero
	Movement.takeControl(0.1)
end

local function onJumpRequest()
	local humanoid, root = LocalCharacter.humanoid, LocalCharacter.root
	local t = os.clock()
	local newPress = t - lastJumpRequest > 0.12
	lastJumpRequest = t
	if not humanoid or not root or not LocalCharacter.alive() or frozen() or not newPress then
		return
	end
	if ride then
		endRide(false) -- Saut : on lâche la tyrolienne
		return
	end
	local state = humanoid:GetState()
	local airborne = state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Jumping
	if airborne and not doubleJumped and t - jumpStartedAt > 0.12 then
		-- Double saut : le « boing » loufoque avec un petit nuage sous les pieds
		doubleJumped = true
		local velocity = root.AssemblyLinearVelocity
		local up = math.sqrt(2 * workspace.Gravity * M.DoubleJumpHeight)
		root.AssemblyLinearVelocity = Vector3.new(velocity.X, up, velocity.Z)
		Effects.puff(root.Position - Vector3.new(0, 3, 0), 1.5)
		Sound.play("Boing", nil, 0.1)
	end
end

-- Saut sur une touche choisie par le joueur (Input). Espace et A restent gérés
-- par Roblox (JumpRequest). Roblox réécrit Humanoid.Jump à chaque image : on
-- passe donc directement le personnage en état de saut.
function Movement.jump()
	local humanoid = LocalCharacter.humanoid
	local riding = ride ~= nil
	onJumpRequest() -- double saut en l'air, lâcher la tyrolienne
	if not humanoid or riding or not LocalCharacter.alive() or frozen() then
		return
	end
	local grounded = humanoid.FloorMaterial ~= Enum.Material.Air
		and humanoid:GetState() ~= Enum.HumanoidStateType.Seated
	if grounded and humanoid.JumpHeight > 0 then
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end

local function hookHumanoid()
	local humanoid = LocalCharacter.humanoid
	if not humanoid then
		return
	end
	doubleJumped = false
	sliding = false
	ride = nil
	humanoid.CameraOffset = Vector3.zero
	humanoid.StateChanged:Connect(function(_, new)
		if new == Enum.HumanoidStateType.Jumping then
			jumpStartedAt = os.clock()
			Sound.play("Jump", nil, 0.1)
			jumpedEvent:Fire()
		elseif new == Enum.HumanoidStateType.Landed or new == Enum.HumanoidStateType.Running then
			doubleJumped = false
		end
	end)
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function step(dt: number)
	local humanoid, root = LocalCharacter.humanoid, LocalCharacter.root
	if not humanoid or not root or not LocalCharacter.alive() then
		sprinting = false
		if ride then
			ride = nil
		end
		return
	end
	if ride then
		if frozen() then
			endRide(false)
		else
			updateRide(dt, root)
		end
		sprinting = false
		return
	end
	tryGrabZipline(root)
	if frozen() then
		humanoid.WalkSpeed = 0
		humanoid.JumpHeight = 0
		sprinting = false
		return
	end
	humanoid.JumpHeight = M.JumpHeight
	local t = os.clock()
	local multiplier = LocalCharacter.class().SpeedMultiplier

	-- Glissade
	if sliding then
		if t >= slideEnd then
			sliding = false
			humanoid.CameraOffset = Vector3.zero
			lastSprintEnd = t
		else
			local v = root.AssemblyLinearVelocity
			root.AssemblyLinearVelocity = Vector3.new(slideDir.X * slideSpeed, v.Y, slideDir.Z * slideSpeed)
			return
		end
	end

	-- Sprint : Maj sur PC, automatique après 0,5 s de course vers l'avant sur mobile
	local move = humanoid.MoveDirection
	local forwardDot = if move.Magnitude > 0.1 then move.Unit:Dot(flatLook()) else 0
	local movingForward = move.Magnitude > 0.5 and forwardDot > 0.6
	if movingForward then
		forwardSince = forwardSince or t
	else
		forwardSince = nil
	end
	local autoSprint = UserInputService.TouchEnabled
		and not UserInputService.KeyboardEnabled
		and forwardSince ~= nil
		and t - (forwardSince :: number) >= M.SprintAutoDelay
	local wantSprint = (sprintHeld or autoSprint) and movingForward and not firingHeld
	if sprinting and not wantSprint then
		lastSprintEnd = t
	end
	sprinting = wantSprint
	if t >= externalControlUntil then
		humanoid.WalkSpeed = (if sprinting then M.SprintSpeed else M.WalkSpeed) * multiplier
	end

	-- Trampolines
	local character = LocalCharacter.character
	if character then
		rayParams.FilterDescendantsInstances = { character, workspace.CurrentCamera, Effects.folder }
		local hit = workspace:Raycast(root.Position, Vector3.new(0, -4.5, 0), rayParams)
		if hit and hit.Instance:GetAttribute("Trampoline") and root.AssemblyLinearVelocity.Y <= 2 then
			local v = root.AssemblyLinearVelocity
			root.AssemblyLinearVelocity = Vector3.new(v.X, M.TrampolineVelocity, v.Z)
			doubleJumped = false
			Sound.play("Boing", nil, 0.15)
			Effects.puff(hit.Position, 1.5)
		end
	end
end

function Movement.init()
	UserInputService.JumpRequest:Connect(onJumpRequest)
	LocalCharacter.Changed:Connect(hookHumanoid)
	RunService.Heartbeat:Connect(step)
end

return Movement
