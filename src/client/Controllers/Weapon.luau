--[[
	Weapon : le tir côté client, réglé pour être agréable (le « gunfeel »).
	- Rayon lancé localement, impact, son, recul et marqueur affichés sans attendre.
	- Pas de dispersion au premier tir ; elle monte seulement en tir prolongé.
	- Recul de caméra court, qui revient au centre en moins de 0,15 s.
	- Le serveur reçoit le tir, le valide et confirme les dégâts (chiffre flottant).
]]

local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Sound = require(Shared.Sound)
local WeaponMath = require(Shared.WeaponMath)
local LocalCharacter = require(script.Parent.LocalCharacter)
local Effects = require(script.Parent.Effects)
local Movement = require(script.Parent.Movement)
local Hud = require(script.Parent.Hud)
local Projectiles = require(script.Parent.Projectiles)

local remotes = {
	Fire = Net.get("Fire"),
	FireProjectile = Net.get("FireProjectile"),
	Melee = Net.get("Melee"),
	HitConfirm = Net.get("HitConfirm"),
	ShotFx = Net.get("ShotFx"),
}

local Weapon = {}

local camera = workspace.CurrentCamera
local BASE_FOV = 70

local triggerHeld = false
local nextShot = 0
local consecutive = 0
local lastShotAt = 0
local charging = false
local chargeStart = 0
local readyAt = 0

-- Mitrailleuse à manivelle, pistolet à rafales, chargeur
local spin = 0
local burstLeft = 0
local burstReadyAt = 0
local ammo: number? = nil

-- Recul : décalage de caméra déjà appliqué et décalage visé (en degrés).
local recoilPitch, recoilYaw = 0, 0
local appliedPitch, appliedYaw = 0, 0
local viewKick = 0
local bobClock = 0

local viewmodel: Model? = nil
local muzzle: Attachment? = nil
local flash: BasePart? = nil

-- Corps à corps
local meleeModel: Model? = nil
local meleeReadyAt = 0
local swingStart = -1
local SWING_TIME = 0.28

local function weaponId(): string
	return LocalCharacter.class().Weapon
end

local function weaponDef()
	return Config.Weapons[weaponId()]
end

----------------------------------------------------------------------
-- Viewmodel en blocs (l'arme vue à la première personne)
----------------------------------------------------------------------
local function vmPart(
	model: Model,
	name: string,
	size: Vector3,
	offset: CFrame,
	color: Color3,
	shape: Enum.PartType?
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	if shape then
		p.Shape = shape
	end
	p:SetAttribute("Offset", offset)
	p.Parent = model
	return p
end

local function buildViewmodel()
	if viewmodel then
		viewmodel:Destroy()
		viewmodel = nil
	end
	local character = LocalCharacter.character
	if not character then
		return
	end
	local id = weaponId()
	local def = Config.Weapons[id]
	local team = LocalCharacter.team()
	local teamColor = if team and Config.Teams[team] then Config.Teams[team].Color else Color3.fromRGB(200, 200, 200)
	local skin = Color3.fromRGB(255, 205, 160)

	local model = Instance.new("Model")
	model.Name = "Viewmodel"
	local length = if def.Kind == "Charge"
		then 3.4
		elseif id == "Manivelle" then 3
		elseif id == "Bouchons" then 1.5
		elseif id == "Petards" then 3
		else 2.4
	-- Peinture du Casier (attributs posés par le serveur à l'apparition)
	local localPlayer = Players.LocalPlayer
	local paintColor = localPlayer:GetAttribute("PaintColor")
	local gunColor = if typeof(paintColor) == "Color3" then paintColor else def.Color
	local body = vmPart(model, "Corps", Vector3.new(0.45, 0.55, length), CFrame.new(), gunColor)
	local paintMaterial = localPlayer:GetAttribute("PaintMaterial")
	if typeof(paintMaterial) == "string" and (Enum.Material :: any)[paintMaterial] then
		body.Material = (Enum.Material :: any)[paintMaterial]
	end
	vmPart(model, "Bande", Vector3.new(0.47, 0.15, length * 0.6), CFrame.new(0, 0.25, 0), teamColor)
	vmPart(
		model,
		"Canon",
		Vector3.new(0.9, 0.32, 0.32),
		CFrame.new(0, 0.05, -length / 2 - 0.4) * CFrame.Angles(0, math.rad(90), 0),
		gunColor:Lerp(Color3.new(0, 0, 0), 0.3),
		Enum.PartType.Cylinder
	)
	if def.Kind == "Charge" then
		-- Le gros piston à l'arrière, qui recule pendant la charge
		vmPart(
			model,
			"Piston",
			Vector3.new(1.2, 0.5, 0.5),
			CFrame.new(0, 0.1, length / 2 + 0.3) * CFrame.Angles(0, math.rad(90), 0),
			Color3.fromRGB(200, 170, 60),
			Enum.PartType.Cylinder
		)
		vmPart(
			model,
			"LongueVue",
			Vector3.new(1.4, 0.22, 0.22),
			CFrame.new(0, 0.42, -0.2) * CFrame.Angles(0, math.rad(90), 0),
			Color3.fromRGB(200, 170, 60),
			Enum.PartType.Cylinder
		)
	else
		vmPart(model, "Reservoir", Vector3.new(0.35, 0.7, 0.6), CFrame.new(0, -0.5, -0.3), Color3.fromRGB(200, 170, 60))
	end
	vmPart(model, "MainDroite", Vector3.new(0.5, 0.6, 0.5), CFrame.new(0.05, -0.45, 0.5), skin)
	vmPart(model, "MainGauche", Vector3.new(0.5, 0.5, 0.5), CFrame.new(-0.1, -0.3, -length / 2 + 0.3), skin)
	vmPart(model, "Manche", Vector3.new(0.6, 0.6, 1.6), CFrame.new(0.15, -0.55, 1.4), teamColor)

	local f = vmPart(
		model,
		"Flash",
		Vector3.new(0.6, 0.6, 0.6),
		CFrame.new(0, 0.05, -length / 2 - 1.0),
		Color3.fromRGB(255, 220, 90),
		Enum.PartType.Ball
	)
	f.Material = Enum.Material.Neon
	f.Transparency = 1
	flash = f

	local m = Instance.new("Attachment")
	m.Name = "Muzzle"
	m.Position = Vector3.new(0, 0.05, -length / 2 - 0.9)
	m.Parent = body
	muzzle = m

	model.PrimaryPart = body
	model.Parent = camera
	viewmodel = model
end

----------------------------------------------------------------------
-- Objet de corps à corps (poêle ou clé à molette), visible pendant le coup
----------------------------------------------------------------------
local function buildMelee()
	if meleeModel then
		meleeModel:Destroy()
		meleeModel = nil
	end
	local meleeId = LocalCharacter.class().Melee
	local def = meleeId and Config.Weapons[meleeId]
	if not def then
		return
	end
	local model = Instance.new("Model")
	model.Name = "Melee"
	vmPart(model, "Manche", Vector3.new(0.25, 0.25, 1.8), CFrame.new(0, 0, 0.6), Color3.fromRGB(120, 80, 50))
	if meleeId == "Baguette" then
		vmPart(
			model,
			"Pain",
			Vector3.new(3.2, 0.55, 0.55),
			CFrame.new(0, 0, -0.8) * CFrame.Angles(0, math.rad(90), 0),
			def.Color,
			Enum.PartType.Cylinder
		)
	elseif meleeId == "Poele" then
		vmPart(
			model,
			"Poele",
			Vector3.new(0.15, 1.7, 1.7),
			CFrame.new(0, 0, -0.9) * CFrame.Angles(0, 0, math.rad(90)),
			def.Color,
			Enum.PartType.Cylinder
		)
	else
		vmPart(model, "Tete", Vector3.new(0.3, 0.9, 0.6), CFrame.new(0, 0.1, -0.5), def.Color)
		vmPart(model, "Machoire", Vector3.new(0.3, 0.25, 0.5), CFrame.new(0, 0.45, -0.75), def.Color)
	end
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			part.LocalTransparencyModifier = 1
		end
	end
	model.Parent = camera
	meleeModel = model
end

local function swingAlpha(): number?
	if swingStart < 0 then
		return nil
	end
	local alpha = (os.clock() - swingStart) / SWING_TIME
	if alpha >= 1 then
		swingStart = -1
		return nil
	end
	return alpha
end

local function updateMelee(alpha: number?)
	local model = meleeModel
	if not model then
		return
	end
	local visible = alpha ~= nil
	local swing = CFrame.new()
	if alpha then
		-- Grand arc de droite à gauche, avec un peu d'anticipation
		local eased = 1 - (1 - alpha) ^ 3
		swing = CFrame.new(1.4 - 2.6 * eased, -0.4 + 0.3 * math.sin(eased * math.pi), -2)
			* CFrame.Angles(math.rad(-20), math.rad(70 - 150 * eased), math.rad(-30))
	end
	local base = camera.CFrame * swing
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			local offset = part:GetAttribute("Offset")
			if typeof(offset) == "CFrame" then
				part.CFrame = base * offset
			end
			part.LocalTransparencyModifier = if visible then 0 else 1
		end
	end
end

local function updateViewmodel(dt: number)
	local model = viewmodel
	if not model then
		return
	end
	local alive = LocalCharacter.alive()
	local def = weaponDef()
	local humanoid = LocalCharacter.humanoid
	local speed = if humanoid then humanoid.MoveDirection.Magnitude else 0
	bobClock += dt * (if Movement.isSprinting() then 14 else 9) * speed
	local bob = CFrame.new(math.sin(bobClock) * 0.05 * speed, math.abs(math.cos(bobClock)) * 0.05 * speed, 0)
	viewKick = viewKick * math.exp(-dt / 0.06)
	local kick = CFrame.new(0, 0, viewKick) * CFrame.Angles(math.rad(viewKick * 25), 0, 0)
	local sprintPose = if Movement.isSprinting()
		then CFrame.new(-0.2, -0.3, 0) * CFrame.Angles(math.rad(-20), math.rad(35), 0)
		else CFrame.new()
	local chargePull = CFrame.new()
	if charging and def.Kind == "Charge" then
		local alpha = math.clamp((os.clock() - chargeStart) / def.ChargeTime, 0, 1)
		chargePull = CFrame.new(-0.35 * alpha, 0.1 * alpha, 0.2 * alpha) -- on épaule pour viser
	end
	local dip = CFrame.new()
	local alpha = swingAlpha()
	if alpha then
		dip = CFrame.new(0.3, -1.2 * math.sin(alpha * math.pi), 0)
	end
	local base = camera.CFrame * CFrame.new(0.9, -0.85, -1.6) * chargePull * sprintPose * bob * kick * dip
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			local offset = part:GetAttribute("Offset")
			if typeof(offset) == "CFrame" then
				part.CFrame = base * offset
			end
			if part ~= flash then
				part.LocalTransparencyModifier = if alive then 0 else 1
			end
		end
	end
end

----------------------------------------------------------------------
-- Recul de caméra (appliqué après la caméra Roblox, par différence)
----------------------------------------------------------------------
local function updateRecoil(dt: number)
	local tau = weaponDef().RecoilReturnTime or 0.05
	local decay = math.exp(-dt / tau)
	recoilPitch *= decay
	recoilYaw *= decay
	local dPitch, dYaw = recoilPitch - appliedPitch, recoilYaw - appliedYaw
	appliedPitch, appliedYaw = recoilPitch, recoilYaw
	if math.abs(dPitch) > 1e-4 or math.abs(dYaw) > 1e-4 then
		camera.CFrame = camera.CFrame * CFrame.Angles(math.rad(dPitch), math.rad(dYaw), 0)
	end
end

----------------------------------------------------------------------
-- Tir
----------------------------------------------------------------------
local function enemyModelFrom(instance: Instance): Model?
	local model = instance:FindFirstAncestorWhichIsA("Model")
	while model do
		if CollectionService:HasTag(model, "Combatant") then
			if model:GetAttribute("Alive") == false then
				return nil
			end
			local theirTeam = model:GetAttribute("Team")
			if
				WeaponMath.canDamage(LocalCharacter.team(), if typeof(theirTeam) == "string" then theirTeam else nil)
			then
				return model
			end
			return nil
		end
		model = model:FindFirstAncestorWhichIsA("Model")
	end
	return nil
end

local function shotParams(): RaycastParams
	local exclude: { Instance } = { camera, Effects.folder }
	local character = LocalCharacter.character
	if character then
		table.insert(exclude, character)
	end
	local ragdolls = workspace:FindFirstChild("Ragdolls")
	if ragdolls then
		table.insert(exclude, ragdolls)
	end
	-- Les balles traversent les coéquipiers.
	local myTeam = LocalCharacter.team()
	for _, model in CollectionService:GetTagged("Combatant") do
		if model ~= character and model:GetAttribute("Team") == myTeam and myTeam ~= nil and myTeam ~= "Lobby" then
			table.insert(exclude, model)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude
	params.IgnoreWater = true
	return params
end

local function spreadDirection(direction: Vector3, degrees: number): Vector3
	if degrees <= 0 then
		return direction
	end
	local angle = math.rad(degrees) * math.sqrt(math.random())
	local roll = math.random() * math.pi * 2
	local cf = CFrame.lookAt(Vector3.zero, direction) * CFrame.Angles(0, 0, roll) * CFrame.Angles(angle, 0, 0)
	return cf.LookVector
end

local function ejectShell()
	local m = muzzle
	if not m then
		return
	end
	local shell = Instance.new("Part")
	shell.Size = Vector3.new(0.12, 0.12, 0.3)
	shell.Color = Color3.fromRGB(220, 180, 60)
	shell.Material = Enum.Material.SmoothPlastic
	shell.CanCollide = false
	shell.CanQuery = false
	shell.CanTouch = false
	shell.CastShadow = false
	shell.CFrame = camera.CFrame * CFrame.new(1.1, -0.6, -1.4)
	shell.AssemblyLinearVelocity = camera.CFrame.RightVector * 12 + Vector3.new(0, 10, 0)
	shell.AssemblyAngularVelocity = Vector3.new(math.random(-30, 30), math.random(-30, 30), 0)
	shell.Parent = Effects.folder
	Debris:AddItem(shell, 0.8)
end

local function shoot(charge: number?)
	local def = weaponDef()
	local id = weaponId()
	local origin = camera.CFrame.Position
	local direction = spreadDirection(camera.CFrame.LookVector, WeaponMath.spread(def, consecutive))
	local params = shotParams()
	local result
	if Hud.isTouch() then
		-- Petite assistance de visée sur mobile : rayon un peu épais.
		result = workspace:Spherecast(origin, Config.Combat.MobileAimAssistRadius, direction * def.MaxRange, params)
	end
	result = result or workspace:Raycast(origin, direction * def.MaxRange, params)

	local hitPos = if result then result.Position else origin + direction * def.MaxRange
	local target: Model? = nil
	local headshot = false
	if result then
		target = enemyModelFrom(result.Instance)
		headshot = target ~= nil and result.Instance.Name == "Head"
	end

	-- Retours immédiats : flash, traçante, impact, son, recul.
	local from = if muzzle then muzzle.WorldPosition else origin
	Effects.tracer(
		from,
		hitPos,
		if def.Kind == "Charge" then Color3.fromRGB(255, 250, 200) else nil,
		if def.Kind == "Charge" then 0.25 else 0.12
	)
	if result then
		if target then
			Effects.flash(target)
			Effects.confetti(hitPos, -direction, if def.Kind == "Charge" then 10 else 3, 12)
			Hud.hitmarker(if headshot then "head" else "hit")
		else
			Effects.impact(hitPos, result.Normal)
		end
	end
	if flash then
		local f = flash
		f.Transparency = 0
		f.Size = Vector3.one * (0.5 + math.random() * 0.4) * (if def.Kind == "Charge" then 2 else 1)
		task.delay(0.04, function()
			f.Transparency = 1
		end)
	end
	if def.Kind ~= "Charge" then
		ejectShell()
	end
	Sound.play(id, nil, 0.06)
	local strength = if def.Kind == "Charge" then 0.6 + 0.4 * math.clamp((charge or 0) / def.ChargeTime, 0, 1) else 1
	recoilPitch += def.RecoilPitch * strength
	recoilYaw += (math.random() * 2 - 1) * def.RecoilYaw
	viewKick += def.ViewmodelKick * strength

	consecutive += 1
	lastShotAt = os.clock()
	remotes.Fire:FireServer(origin, direction, workspace:GetServerTimeNow(), target, headshot, charge)
end

----------------------------------------------------------------------
-- Aimantation légère sur mobile : en tirant, le viseur glisse doucement
-- vers un ennemi visible à moins de quelques degrés. Désactivée à la souris.
----------------------------------------------------------------------
local function aimAssist(dt: number)
	if not Hud.isTouch() or not triggerHeld or not LocalCharacter.alive() then
		return
	end
	local camCF = camera.CFrame
	local look = camCF.LookVector
	local maxAngle = math.rad(Config.Combat.MobileAimAssistAngle)
	local bestAngle, bestDir = maxAngle, nil
	local params = shotParams()
	for _, model in CollectionService:GetTagged("Combatant") do
		local root = model:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") and enemyModelFrom(root) == model then
			local offset = (root.Position + Vector3.new(0, 0.5, 0)) - camCF.Position
			local distance = offset.Magnitude
			if distance > 1 and distance < 250 then
				local dir = offset.Unit
				local angle = math.acos(math.clamp(look:Dot(dir), -1, 1))
				if angle < bestAngle then
					local hit = workspace:Raycast(camCF.Position, offset, params)
					if not hit or hit.Instance:IsDescendantOf(model) then
						bestAngle, bestDir = angle, dir
					end
				end
			end
		end
	end
	if bestDir and bestAngle > 1e-3 then
		local step = math.min(bestAngle, math.rad(Config.Combat.MobileAimAssistRate) * dt)
		local newLook = look:Lerp(bestDir, step / bestAngle).Unit
		camera.CFrame = CFrame.lookAt(camCF.Position, camCF.Position + newLook)
	end
end

-- Armes à projectiles : prédiction locale + demande au serveur.
local function shootProjectile()
	local def = weaponDef()
	local id = weaponId()
	local origin = camera.CFrame.Position + camera.CFrame.LookVector * 1.5
	local direction = camera.CFrame.LookVector
	Projectiles.fireLocal(id, origin, direction)
	if flash then
		local f = flash
		f.Transparency = 0
		task.delay(0.05, function()
			f.Transparency = 1
		end)
	end
	Sound.play(if id == "Petards" then "Piston" else "Rivets", nil, 0.08)
	recoilPitch += def.RecoilPitch
	recoilYaw += (math.random() * 2 - 1) * def.RecoilYaw
	viewKick += def.ViewmodelKick
	lastShotAt = os.clock()
	remotes.FireProjectile:FireServer(origin, direction)
end

-- Chargeur : plein si l'on n'a pas tiré depuis ReloadTime (ou après un chargeur vide).
local function currentAmmo(def): number?
	if not def.Magazine then
		return nil
	end
	if ammo == nil or os.clock() - lastShotAt >= def.ReloadTime then
		ammo = def.Magazine
	end
	return ammo
end

local function canShoot(): boolean
	return LocalCharacter.alive() and Movement.canFire() and not Hud.menuOpen()
end

local function updateFiring(dt: number)
	local def = weaponDef()
	local t = os.clock()
	if t - lastShotAt > (def.SpreadResetTime or 0.25) then
		consecutive = 0
	end

	if def.Kind == "Charge" then
		if charging then
			if not LocalCharacter.alive() or Movement.isSprinting() then
				charging = false
			elseif not triggerHeld then
				local charge = math.min(t - chargeStart, def.ChargeTime)
				charging = false
				readyAt = t + def.Cooldown
				shoot(charge)
			end
		elseif triggerHeld and t >= readyAt and canShoot() then
			charging = true
			chargeStart = t
		end
		local alpha = if charging then math.clamp((t - chargeStart) / def.ChargeTime, 0, 1) else 0
		Hud.setCharge(if charging then alpha elseif t < readyAt then 0 else nil)
		local targetFov = BASE_FOV + (def.ChargeFov - BASE_FOV) * alpha
		camera.FieldOfView += (targetFov - camera.FieldOfView) * math.min(1, 12 * (1 / 60))
	else
		Hud.setCharge(nil)
		if camera.FieldOfView ~= BASE_FOV then
			camera.FieldOfView += (BASE_FOV - camera.FieldOfView) * 0.25
		end
		if def.Kind == "Burst" then
			-- Pistolet à bouchons : rafales de 3, 3 rafales par seconde.
			if burstLeft > 0 then
				if t >= nextShot and LocalCharacter.alive() then
					burstLeft -= 1
					nextShot = t + def.BurstInterval
					shoot(nil)
				end
			elseif triggerHeld and canShoot() and t >= burstReadyAt then
				burstLeft = def.BurstCount - 1
				burstReadyAt = t + 1 / def.BurstsPerSecond
				nextShot = t + def.BurstInterval
				shoot(nil)
			end
		elseif def.Kind == "Projectile" then
			local loaded = currentAmmo(def)
			local reloading = loaded ~= nil and loaded <= 0
			if triggerHeld and canShoot() and t >= nextShot and not reloading then
				nextShot = t + 1 / def.FireRate
				if loaded then
					ammo = loaded - 1
				end
				shootProjectile()
			end
			if loaded then
				Hud.setAmmo(if reloading then "Recharge…" else string.format("%d / %d", ammo or loaded, def.Magazine))
			end
		else
			-- Armes automatiques ; la mitrailleuse à manivelle monte en cadence.
			local rate = def.FireRate
			if def.SpinUpTime then
				if triggerHeld and canShoot() then
					spin = math.min(def.SpinUpTime, spin + dt)
				else
					spin = math.max(0, spin - dt * 1.5)
				end
				rate = def.SpinUpStartRate + (def.FireRate - def.SpinUpStartRate) * (spin / def.SpinUpTime)
			end
			if triggerHeld and canShoot() and t >= nextShot then
				-- Cadence régulière : on garde le rythme si on tire en continu, sinon on repart de maintenant.
				nextShot = (if t - nextShot < 0.05 then nextShot else t) + 1 / rate
				shoot(nil)
			end
		end
		if not def.Magazine then
			Hud.setAmmo(nil)
		end
	end
	Hud.setSpread(WeaponMath.spread(def, consecutive) * 6 + (if Movement.isSprinting() then 8 else 0))
end

-- Coup de poêle (ou de clé à molette) : touche F ou V, bouton Coup sur mobile.
function Weapon.melee()
	local meleeId = LocalCharacter.class().Melee
	local def = meleeId and Config.Weapons[meleeId]
	local t = os.clock()
	if not def or t < meleeReadyAt or not LocalCharacter.alive() or Hud.menuOpen() then
		return
	end
	meleeReadyAt = t + def.Cooldown
	swingStart = t
	charging = false
	Sound.play("Swing", nil, 0.1)
	local origin = camera.CFrame.Position
	local direction = camera.CFrame.LookVector
	local result = workspace:Spherecast(origin, 1.5, direction * def.Range, shotParams())
	local target = if result then enemyModelFrom(result.Instance) else nil
	local hitPos = if result then result.Position else nil
	if not target then
		-- Ennemi collé à nous (le spherecast ne voit pas ce qui touche déjà la sphère) :
		-- on prend l'ennemi le plus proche dans un cône devant la caméra.
		local best = def.Range + 1
		for _, model in CollectionService:GetTagged("Combatant") do
			local root = model:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") and enemyModelFrom(root) == model then
				local offset = root.Position - origin
				if offset.Magnitude < best and offset.Magnitude > 0 and offset.Unit:Dot(direction) > 0.6 then
					best = offset.Magnitude
					target = model
					hitPos = root.Position
				end
			end
		end
	end
	if target and hitPos then
		Effects.flash(target)
		Effects.confetti(hitPos, direction, 8, 18)
		Hud.hitmarker("hit")
		Sound.play("Bonk", nil, 0.1)
		viewKick += 0.3
		recoilPitch -= 1.5 -- petit choc dans la caméra
	end
	remotes.Melee:FireServer(target)
end

function Weapon.setTrigger(held: boolean)
	triggerHeld = held
	Movement.setFiringHeld(held)
end

----------------------------------------------------------------------
-- Événements serveur
----------------------------------------------------------------------
local function onHitConfirm(_target: Model, damage: number, headshot: boolean, killed: boolean, position: Vector3)
	Effects.damageNumber(position, damage, headshot, killed)
	if killed then
		Hud.hitmarker("kill")
		Sound.play("Kill")
	elseif headshot then
		Sound.play("Headshot", nil, 0.05)
	else
		Sound.play("Hit", nil, 0.1)
	end
end

local function onShotFx(shooter: Model?, from: Vector3, to: Vector3, id: string, hitModel: Model?)
	if shooter and shooter == LocalCharacter.character then
		return
	end
	local start = from
	local gear = shooter and shooter:FindFirstChild("Gear")
	local gun = gear and gear:FindFirstChild("Arme")
	local attachment = gun and gun:FindFirstChild("Muzzle")
	if attachment and attachment:IsA("Attachment") then
		start = attachment.WorldPosition
	end
	local def = Config.Weapons[id]
	local isCharge = def and def.Kind == "Charge"
	Effects.tracer(start, to, if isCharge then Color3.fromRGB(255, 250, 200) else nil, if isCharge then 0.25 else 0.12)
	if hitModel then
		Effects.flash(hitModel)
		Effects.confetti(to, (to - start).Unit, 3, 10)
	else
		Effects.impact(to, nil)
	end
	if gun and gun:IsA("BasePart") then
		Sound.play(id, gun, 0.06)
	end
end

function Weapon.init()
	LocalCharacter.Changed:Connect(function()
		charging = false
		readyAt = 0
		consecutive = 0
		spin = 0
		burstLeft = 0
		ammo = nil
		buildViewmodel()
		buildMelee()
	end)
	Players.LocalPlayer:GetAttributeChangedSignal("PaintColor"):Connect(function()
		if LocalCharacter.character then
			buildViewmodel()
		end
	end)
	RunService:BindToRenderStep("PetaradeursWeapon", Enum.RenderPriority.Camera.Value + 1, function(dt)
		updateRecoil(dt)
		aimAssist(dt)
		updateFiring(dt)
		updateViewmodel(dt)
		updateMelee(swingAlpha())
	end)
	remotes.HitConfirm.OnClientEvent:Connect(onHitConfirm)
	remotes.ShotFx.OnClientEvent:Connect(onShotFx)
end

return Weapon
