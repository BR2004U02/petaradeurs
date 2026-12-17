--[[
	Movement : déplacements du joueur local (sprint, sauts, glissade, tyrolienne,
	trampolines). La physique elle-même (accélération, friction, élan, sauts
	tolérants, glissade et saut glissé) vient de la bibliothèque réutilisable
	ReplicatedStorage.Bibliotheques.Mouvement ; ce fichier la branche sur le jeu :
	réglages lus dans Config.Movement et la classe, sons, effets, caméra.
	Le client possède la physique de son personnage : tout s'applique ici, sans
	attendre le serveur (qui garde son contrôle anti-vitesse).
]]

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Bibliotheques = ReplicatedStorage:WaitForChild("Bibliotheques")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Sound = require(Shared.Sound)
local MouvementNoyau = require(Bibliotheques.Mouvement.Noyau)
local MouvementHumanoide = require(Bibliotheques.Mouvement.Humanoide)
local LocalCharacter = require(script.Parent.LocalCharacter)
local Effects = require(script.Parent.Effects)

local player = Players.LocalPlayer
local gameState = Net.gameState()
local M = Config.Movement

local Movement = {}

local jumpedEvent = Instance.new("BindableEvent")
Movement.Jumped = jumpedEvent.Event -- chaque saut du personnage (tutoriel)
local landedEvent = Instance.new("BindableEvent")
Movement.Landed = landedEvent.Event -- atterrissage, avec la vitesse de chute (studs/s)

local sprintHeld = false
local firingHeld = false
local sprinting = false
local lastSprintEnd = 0
local forwardSince: number? = nil
local lastJumpRequest = 0
local pendingJump = false
local pendingSlide = false
local externalControlUntil = 0 -- capacités qui pilotent la vitesse (Ruade, Perchoir)
local camera = workspace.CurrentCamera

-- Effets de caméra rendus par la physique (lissés)
local cameraTilt = 0
local fovBonus = 0
local cameraDrop = 0
local appliedTilt = 0

-- Réglages de la bibliothèque pour la classe du joueur
local function settingsFor(class): MouvementNoyau.Reglages
	local k = class.SpeedMultiplier or 1
	return {
		VitesseMarche = M.WalkSpeed * k,
		VitesseSprint = M.SprintSpeed * k,
		AccelSol = M.GroundAccel,
		FrictionSol = M.GroundFriction,
		VitesseArret = M.StopSpeed,
		FrictionSurVitesse = M.OverspeedFriction,
		AccelAir = M.AirAccel,
		ControleAir = M.AirControl,
		GainAir = false,
		Gravite = workspace.Gravity,
		HauteurSaut = M.JumpHeight,
		HauteurDoubleSaut = M.DoubleJumpHeight,
		TamponSaut = M.JumpBuffer,
		DelaiRebord = M.CoyoteTime,
		GraceAtterrissage = M.LandingGrace,
		VitesseMax = M.MaxSpeed,
		Glissade = {
			Active = class.Slide == true,
			VitesseEntree = M.SlideEntrySpeed * k,
			VitesseMinPourGlisser = M.SlideMinSpeed * k,
			Deceleration = M.SlideDeceleration,
			VitesseFin = M.SlideEndSpeed * k,
			DureeMax = M.SlideDuration,
			Recharge = M.SlideCooldown,
			MultiplicateurSaut = M.SlideJumpMultiplier,
			Virage = M.SlideSteer,
			TamponAppui = 0.15,
		},
		InclinaisonGlissade = M.CameraTiltSlide,
		InclinaisonPasChasse = M.CameraTiltStrafe,
		FovBonusMax = M.FovBonusMax,
		LissageCamera = M.CameraSmoothing,
	}
end

local pilote = MouvementHumanoide.nouveau(settingsFor(LocalCharacter.class()))

function Movement.setSprintHeld(held: boolean)
	sprintHeld = held
end

function Movement.setFiringHeld(held: boolean)
	firingHeld = held
end

function Movement.isSliding(): boolean
	return pilote:glisse()
end

function Movement.isSprinting(): boolean
	return sprinting or pilote:glisse()
end

-- La classe du joueur a-t-elle la glissade ? (bouton mobile, tutoriel)
function Movement.canSlide(): boolean
	return LocalCharacter.class().Slide == true
end

-- Degrés à ajouter au champ de vision (vitesse), lus par Weapon.
function Movement.fovBonus(): number
	return fovBonus
end

-- On ne tire pas en sprint, et on reprend le tir 0,15 s après.
function Movement.canFire(): boolean
	return not Movement.isSprinting() and (os.clock() - lastSprintEnd) >= M.SprintFireRecovery
end

function Movement.takeControl(duration: number)
	externalControlUntil = os.clock() + duration
	pilote.etat.glisse = false
end

local function frozen(): boolean
	return gameState:GetAttribute("Phase") == "End" and player:GetAttribute("InMatch") == true
end

local function flatLook(): Vector3
	local look = camera.CFrame.LookVector * Vector3.new(1, 0, 1)
	return if look.Magnitude > 0.01 then look.Unit else Vector3.new(0, 0, -1)
end

-- Glissade : la demande est gardée un court instant (la bibliothèque décide).
function Movement.slide()
	if Movement.canSlide() then
		pendingSlide = true
	end
end

-- Tyrolienne
type Ride = { from: Vector3, to: Vector3, length: number, distance: number }
local ride: Ride? = nil
local zipReadyAt = 0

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
							pilote:reinitialiser()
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
	local t = os.clock()
	local newPress = t - lastJumpRequest > 0.12
	lastJumpRequest = t
	if not LocalCharacter.alive() or frozen() or not newPress then
		return
	end
	if ride then
		endRide(false) -- Saut : on lâche la tyrolienne
		return
	end
	pendingJump = true
end

-- Saut sur une touche choisie par le joueur (Input). Espace et A passent par
-- UserInputService.JumpRequest ; les deux arrivent dans la bibliothèque.
function Movement.jump()
	onJumpRequest()
end

local function hookHumanoid()
	local humanoid, root = LocalCharacter.humanoid, LocalCharacter.root
	pilote:changerReglages(settingsFor(LocalCharacter.class()))
	if not humanoid or not root then
		pilote:detacher()
		return
	end
	ride = nil
	humanoid.CameraOffset = Vector3.zero
	if pilote.humanoid ~= humanoid then
		pilote:attacher(humanoid, root)
	end
end

local function onEvents(sortie, root: BasePart)
	for _, event in sortie.evenements do
		if event == "Saut" then
			Sound.play("Jump", nil, 0.1)
			jumpedEvent:Fire()
		elseif event == "SautGlisse" then
			Sound.play("Jump", nil, 0.1)
			Effects.puff(root.Position - Vector3.new(0, 2.5, 0), 1)
			jumpedEvent:Fire()
		elseif event == "DoubleSaut" then
			-- Le « boing » loufoque avec un petit nuage sous les pieds
			Effects.puff(root.Position - Vector3.new(0, 3, 0), 1.5)
			Sound.play("Boing", nil, 0.1)
		elseif event == "Glissade" then
			Effects.puff(root.Position - Vector3.new(0, 2.5, 0), 1.2)
		elseif event == "FinGlissade" then
			lastSprintEnd = os.clock()
		elseif event == "Atterrissage" then
			landedEvent:Fire(sortie.chute)
		end
	end
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function updateSprint(humanoid: Humanoid, t: number)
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
end

local function step(dt: number)
	local humanoid, root = LocalCharacter.humanoid, LocalCharacter.root
	if not humanoid or not root or not LocalCharacter.alive() then
		sprinting = false
		pendingJump, pendingSlide = false, false
		if ride then
			ride = nil
		end
		return
	end
	if pilote.humanoid ~= humanoid then
		hookHumanoid()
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
	local t = os.clock()
	if frozen() then
		humanoid.WalkSpeed = 0
		humanoid:Move(Vector3.zero, false)
		sprinting = false
		pendingJump, pendingSlide = false, false
		return
	end
	updateSprint(humanoid, t)

	-- Capacité ou poussée qui pilote la vitesse : la bibliothèque attend, puis
	-- repart de la vitesse réelle (l'élan reçu est donc gardé).
	if t < externalControlUntil then
		pendingJump, pendingSlide = false, false
	else
		local sortie = pilote:pas(dt, {
			sprint = sprinting,
			sautAppuye = pendingJump,
			glissadeAppuyee = pendingSlide,
		}, camera)
		pendingJump, pendingSlide = false, false
		if sortie then
			onEvents(sortie, root)
			cameraTilt, fovBonus, cameraDrop = sortie.inclinaison, sortie.fovBonus, sortie.baisse
			if sortie.glisse then
				sprinting = false
			end
		end
	end

	-- Trampolines
	local character = LocalCharacter.character
	if character then
		rayParams.FilterDescendantsInstances = { character, camera, Effects.folder }
		local hit = workspace:Raycast(root.Position, Vector3.new(0, -4.5, 0), rayParams)
		if hit and hit.Instance:GetAttribute("Trampoline") and root.AssemblyLinearVelocity.Y <= 2 then
			local v = root.AssemblyLinearVelocity
			humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
			root.AssemblyLinearVelocity = Vector3.new(v.X, M.TrampolineVelocity, v.Z)
			Sound.play("Boing", nil, 0.15)
			Effects.puff(hit.Position, 1.5)
		end
	end
end

-- Caméra : roulis (glissade, pas chassé) et hauteur (glissade). Appliqué après
-- la caméra Roblox et après l'arme, par différence pour ne pas s'accumuler.
local function updateCamera()
	local humanoid = LocalCharacter.humanoid
	if humanoid then
		humanoid.CameraOffset = Vector3.new(0, -1.6 * cameraDrop, 0)
	end
	local roll = if LocalCharacter.alive() and not ride then cameraTilt else 0
	-- La caméra Roblox repart de la direction du regard à chaque image : le
	-- roulis s'applique donc en entier à chaque image.
	appliedTilt = roll
	if math.abs(appliedTilt) > 0.01 then
		camera.CFrame = camera.CFrame * CFrame.Angles(0, 0, math.rad(-appliedTilt))
	end
end

function Movement.init()
	UserInputService.JumpRequest:Connect(onJumpRequest)
	LocalCharacter.Changed:Connect(hookHumanoid)
	RunService.PreSimulation:Connect(step)
	RunService:BindToRenderStep("PetaradeursMovement", Enum.RenderPriority.Camera.Value + 2, updateCamera)
end

return Movement
