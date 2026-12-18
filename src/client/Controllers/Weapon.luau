--[[
	Weapon : le tir côté client, réglé pour être agréable (le « gunfeel »).
	- Rayon lancé localement, impact, son, recul et marqueur affichés sans attendre.
	- Pas de dispersion au premier tir ; elle monte seulement en tir prolongé.
	- Recul de caméra court, qui revient au centre en moins de 0,15 s.
	- Le serveur reçoit le tir, le valide et confirme les dégâts (chiffre flottant).
]]

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Sound = require(Shared.Sound)
local WeaponMath = require(Shared.WeaponMath)
local WeaponModels = require(Shared.WeaponModels)
local BrasVue = require(ReplicatedStorage:WaitForChild("Bibliotheques"):WaitForChild("Bras"):WaitForChild("BrasVue"))
local LocalCharacter = require(script.Parent.LocalCharacter)
local Effects = require(script.Parent.Effects)
local Movement = require(script.Parent.Movement)
local Hud = require(script.Parent.Hud)
local Projectiles = require(script.Parent.Projectiles)
local VueRig = require(ReplicatedStorage:WaitForChild("Bibliotheques"):WaitForChild("FPS"):WaitForChild("Vue"))
local LobbyCamera = require(script.Parent.LobbyCamera)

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
local readyAt = 0

-- Lunette (fusil de précision) : 0 = à la hanche, 1 = œil dans la lunette.
local aimHeld = false
local fireLatched = false -- un tir par appui : il faut relâcher la détente
local scopeAlpha = 0
local scopedSince = -1 -- début de la charge (œil dans la lunette, culasse prête)
local swayClock = 0
local shake = 0
local boltSoundStep = 0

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
local flashSize = 1 -- taille du flash selon la rareté

-- Pièces mobiles des armes importées (Config.Weapons.<Id>.Animation)
local drumAngle, drumTarget = 0, 0 -- barillet qui tourne d'un cran par tir
local spinAngle = 0 -- canons de la mitrailleuse, manivelle, ventilateur
local partKick = 0 -- piston ou bouchon poussé au tir (1 → 0)
local reloadClick = false -- clic du chargeur neuf déjà joué
local boltClick = false -- claquement de la culasse relâchée déjà joué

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

-- Placement de l'arme à l'écran. Les armes détaillées ont leur réglage ;
-- les autres gardent la position du modèle simple.
type ViewSpec = {
	Anchor: CFrame, -- à la hanche, dans le repère de la caméra
	Scale: number,
	RightHand: Vector3,
	LeftHand: Vector3?, -- nil : arme tenue à une main
	ReloadHand: Vector3?, -- où va la main gauche pendant le rechargement (chargeur)
	Sight: Vector3?, -- oculaire de la lunette (repère de l'arme, échelle comprise), pour épauler
	AimDistance: number?, -- recul de l'œil derrière ce point en visant
	RightShoulder: Vector3?, -- épaule, repère de la caméra (sinon Config.Viewmodel)
	LeftShoulder: Vector3?,
	LeftElbow: Vector3?, -- point sous l'écran vers lequel file l'avant-bras gauche
	Rig: string?, -- gabarit animé (Assets.Rigs) : bras et animations du modèle FPS de Roblox
	RigOffset: CFrame?, -- poignée de notre arme dans le repère du corps du gabarit
}
local VIEW: { [string]: ViewSpec } = {
	Piston = {
		Anchor = CFrame.new(0.75, -0.78, -1.15),
		Scale = 0.75,
		RightHand = Vector3.new(0.05, -0.55, 0.5),
		LeftHand = Vector3.new(-0.05, -0.3, -1.8),
	},
}

-- Modèles importés (origine à la poignée, canon vers -Z) : taille, placement
-- et prise des mains dans Config.WeaponHolds.
local function importedView(id: string): ViewSpec?
	local h = Config.WeaponHolds[id]
	if not h then
		return nil
	end
	return {
		Anchor = CFrame.new(h.Anchor) * CFrame.Angles(
			math.rad(h.Rotation and h.Rotation.X or 0),
			math.rad(h.Rotation and h.Rotation.Y or 0),
			math.rad(h.Rotation and h.Rotation.Z or 0)
		),
		Scale = h.Scale,
		RightHand = h.RightHand,
		LeftHand = h.LeftHand,
		ReloadHand = h.ReloadHand,
		RightShoulder = h.RightShoulder,
		LeftShoulder = h.LeftShoulder,
		LeftElbow = h.LeftElbow,
		Rig = h.Rig,
		RigOffset = if h.RigOffset then CFrame.new(h.RigOffset) else nil,
		Sight = if h.Sight then h.Sight * h.Scale else nil,
		AimDistance = h.AimDistance,
	}
end

local viewSpec: ViewSpec? = nil
local vmParts: { BasePart } = {}
local rig: VueRig.Rig? = nil -- arme posée sur un gabarit animé (sinon nil)

----------------------------------------------------------------------
-- Bras à la première personne : les vrais bras de l'avatar (bibliothèque
-- Bras), posés à chaque image par cinématique inverse. L'épaule est un point
-- fixe sous la caméra (calculé pour chaque arme) ; la main suit la poignée,
-- donc le recul, le balancement et le rechargement font plier les coudes.
----------------------------------------------------------------------
local function easeInOut(x: number): number
	return x * x * (3 - 2 * x)
end

local A = Config.Viewmodel
local arms: { [string]: any } = {} -- Right / Left : BrasVue.Bras
local shoulders: { [string]: Vector3 } = {} -- épaules, repère de la caméra

local function clearArms()
	for _, b in arms do
		BrasVue.detruire(b)
	end
	table.clear(arms)
	table.clear(shoulders)
end

-- Épaule virtuelle : depuis la main au repos, on recule vers l'épaule
-- « anatomique » d'une longueur fixe du bras : le coude reste plié et
-- l'épaule hors de l'écran, quelle que soit la taille de l'arme.
local function restShoulder(rest: Vector3, nominal: Vector3, reach: number): Vector3
	local dir = nominal - rest
	dir = if dir.Magnitude > 1e-3 then dir.Unit else Vector3.new(0, -1, 1).Unit
	return rest + dir * reach * A.ArmBend
end

local function buildArms(model: Model, view: ViewSpec)
	clearArms()
	local character = LocalCharacter.character
	if not character then
		return
	end
	local s = view.Scale
	local hands = { Right = view.RightHand, Left = view.LeftHand }
	for side, hand in hands do
		if hand then
			local b = BrasVue.construire(character, side, model, A.ArmScale, A.ArmThickness)
			if b then
				arms[side] = b
				local rest = (view.Anchor * CFrame.new(hand * s)).Position
				local nominal = if side == "Right"
					then view.RightShoulder or A.RightShoulder
					else view.LeftShoulder or A.LeftShoulder
				shoulders[side] = restShoulder(rest, nominal, b.portee)
			end
		end
	end
end

-- Pose les bras sur l'arme (base = repère de l'arme à l'écran, cette image).
local function poseArms(base: CFrame, view: ViewSpec, reload: number?, def, hidden: boolean)
	local s = view.Scale
	for side, b in arms do
		local hand = if side == "Right" then view.RightHand else view.LeftHand
		if hand then
			local target = hand * s
			if side == "Left" and reload and view.ReloadHand then
				-- La main gauche va saisir le chargeur, descend avec lui, en
				-- remonte un neuf, puis revient sous le canon.
				local anim = def.Animation or {}
				local grab = math.clamp(reload / 0.1, 0, 1) - math.clamp((reload - 0.85) / 0.15, 0, 1)
				local out = math.clamp((reload - 0.1) / 0.2, 0, 1) - math.clamp((reload - 0.55) / 0.25, 0, 1)
				target += (view.ReloadHand - hand) * s * easeInOut(grab)
				target += Vector3.new(0, -(anim.MagazineDrop or 1) * s * easeInOut(out), 0)
			end
			local world = base * target
			local outward = if side == "Right" then camera.CFrame.RightVector else -camera.CFrame.RightVector
			local pole = outward * A.ElbowOut - camera.CFrame.UpVector
			if side == "Left" then
				-- Main d'appui : avant-bras seul, qui monte du bas de l'écran vers le
				-- garde-main (comme dans les jeux de tir à la première personne).
				local elbow = camera.CFrame * (view.LeftElbow or A.LeftElbow)
				BrasVue.poserAvantBras(b, elbow, world, pole)
			else
				BrasVue.poser(b, camera.CFrame * shoulders[side], world, pole)
			end
		end
		BrasVue.visible(b, not hidden)
	end
end

local function buildViewmodel()
	if rig then
		VueRig.destroy(rig)
		rig = nil
	end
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

	-- Peinture du Casier (attributs posés par le serveur à l'apparition)
	local localPlayer = Players.LocalPlayer
	local paintColor = localPlayer:GetAttribute("PaintColor")
	local paintMaterial = localPlayer:GetAttribute("PaintMaterial")
	local material = if typeof(paintMaterial) == "string" then (Enum.Material :: any)[paintMaterial] else nil
	local rarityId = localPlayer:GetAttribute("WeaponRarity")
	local rarity = Config.WeaponRarities[rarityId] or Config.WeaponRarities[Config.DefaultWeaponRarity]
	-- Skin choisi à l'Armurerie ; un skin « Modele » peut avoir son propre réglage
	-- de prise (Config.WeaponHolds["<Arme>_<Skin>"]), sinon celui de l'arme.
	local skinId = localPlayer:GetAttribute("WeaponSkin")
	local weaponSkin = if typeof(skinId) == "string" then skinId else nil
	local spec = (
		if WeaponModels.hasImport(id, weaponSkin)
			then importedView(id .. "_" .. tostring(weaponSkin)) or importedView(id)
			else nil
	) or VIEW[id]
	local model = WeaponModels.build(id, def, {
		skin = weaponSkin,
		paint = if typeof(paintColor) == "Color3" then paintColor elseif spec then teamColor else def.Color,
		paintMaterial = material,
		lockerPaint = typeof(paintColor) == "Color3",
		scale = if spec then spec.Scale else 1,
		rarity = if typeof(rarityId) == "string" then rarityId else nil,
	})
	flashSize = rarity.FlashSize or 1
	model.Name = "Viewmodel"
	if not spec then
		-- Modèle simple : le corps de l'arme reste où il était avant (centre à l'écran).
		local body = model.PrimaryPart
		local bodyOffset = if body then body:GetAttribute("Offset") :: CFrame else CFrame.new()
		local length = if body then body.Size.Z else 2.4
		spec = {
			Anchor = CFrame.new(0.9, -0.85, -1.6) * CFrame.new(-bodyOffset.Position),
			Scale = 1,
			RightHand = bodyOffset.Position + Vector3.new(0.05, -0.45, 0.5),
			LeftHand = bodyOffset.Position + Vector3.new(-0.1, -0.3, -length / 2 + 0.3),
		}
	end
	local view = table.clone(spec :: ViewSpec)
	local sight = model:GetAttribute("Sight")
	view.Sight = if typeof(sight) == "Vector3" then sight else view.Sight
	if not (view.Rig and VueRig.exists(view.Rig)) then
		buildArms(model, view)
	else
		clearArms()
	end

	local m = model.PrimaryPart and model.PrimaryPart:FindFirstChild("Muzzle")
	muzzle = if m and m:IsA("Attachment") then m else nil
	local muzzleOffset = if muzzle and model.PrimaryPart
		then (model.PrimaryPart:GetAttribute("Offset") :: CFrame) * muzzle.CFrame
		else CFrame.new(0, 0, -3)
	local f = vmPart(
		model,
		"Flash",
		Vector3.new(0.6, 0.6, 0.6),
		CFrame.new(muzzleOffset.Position + Vector3.new(0, 0, -0.1)),
		rarity.FlashColor or Color3.fromRGB(255, 220, 90),
		Enum.PartType.Ball
	)
	f.Material = Enum.Material.Neon
	f.Transparency = 1
	flash = f

	table.clear(vmParts)
	viewSpec = view
	if view.Rig and VueRig.exists(view.Rig) then
		-- Gabarit animé : nos pièces sont soudées à ses repères, les animations
		-- du modèle FPS de Roblox font le reste (tir, rechargement, sortie).
		rig = VueRig.build(view.Rig, model, view.RigOffset or CFrame.new(), character, workspace)
		if rig then
			viewmodel = rig.model
			return
		end
	end
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
			table.insert(vmParts, part)
		end
	end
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

-- Repère de l'arme à la dernière image (pour sortir la douille de la fenêtre).
local lastBase: CFrame? = nil

local function ejectShell(big: boolean?)
	local m = muzzle
	if not m then
		return
	end
	local def = weaponDef()
	local port = def.Animation and def.Animation.EjectPort
	local shell = Instance.new("Part")
	shell.Size = if big then Vector3.new(0.18, 0.18, 0.55) else Vector3.new(0.12, 0.12, 0.3)
	shell.Color = Color3.fromRGB(220, 180, 60)
	shell.Material = Enum.Material.SmoothPlastic
	shell.CanCollide = false
	shell.CanQuery = false
	shell.CanTouch = false
	shell.CastShadow = false
	if port and lastBase and viewSpec then
		-- Douille éjectée par la fenêtre de la culasse : vers la droite, un peu
		-- vers l'arrière et le haut, en tournoyant.
		local base = lastBase
		shell.Size = Vector3.new(0.07, 0.07, 0.2)
		shell.CFrame = base * CFrame.new(port * viewSpec.Scale) * CFrame.Angles(0, math.rad(90), 0)
		local side = if port.X < 0 then -1 else 1 -- la douille part du côté de la fenêtre
		shell.AssemblyLinearVelocity = base.RightVector * side * (9 + math.random() * 3)
			+ base.UpVector * (6 + math.random() * 2)
			+ base.LookVector * -2
	else
		shell.CFrame = camera.CFrame * CFrame.new(1.1, -0.6, -1.4)
		shell.AssemblyLinearVelocity = camera.CFrame.RightVector * 12 + Vector3.new(0, 10, 0)
	end
	shell.AssemblyAngularVelocity = Vector3.new(math.random(-30, 30), math.random(-30, 30), 0)
	shell.Parent = Effects.folder
	Debris:AddItem(shell, if big then 1.5 else 0.8)
end

-- Avancement du réarmement de la culasse (0 → 1), ou nil hors réarmement.
local function boltAlpha(def): number?
	if def.Kind ~= "Charge" or lastShotAt <= 0 then
		return nil
	end
	local t = os.clock()
	local start, finish = lastShotAt + 0.15, readyAt - 0.1
	if t < start or t > finish or finish <= start then
		return nil
	end
	return (t - start) / (finish - start)
end

-- Rechargement en cours (0 → 1), ou nil : chargeur vide, il se remplit en ReloadTime.
local function reloadAlpha(def): number?
	if not def.Magazine or ammo == nil or ammo > 0 then
		return nil
	end
	local alpha = (os.clock() - lastShotAt) / def.ReloadTime
	if alpha < 0 or alpha >= 1 then
		return nil
	end
	return alpha
end

-- Position d'une pièce mobile (rôle posé à l'import) dans le repère de l'arme.
local function animatedOffset(part: BasePart, offset: CFrame, def, scale: number, reload: number?): CFrame
	local role = part:GetAttribute("Role")
	if role == nil or role == "Body" then
		return offset
	end
	local anim = def.Animation or {}
	local turn = function(angles: CFrame, pivot: Vector3?): CFrame
		local center = pivot or offset.Position
		return CFrame.new(center) * angles * CFrame.new(-center) * offset
	end
	if role == "Cylinder" then
		-- Barillet (lance-pétards) ou canons (mitrailleuse) : axe du canon.
		local angle = if anim.SpinSpeed then spinAngle else drumAngle
		return turn(CFrame.Angles(0, 0, math.rad(angle)))
	elseif role == "Drum" then
		-- Tambour de pansements : tourne sur le côté.
		return turn(CFrame.Angles(math.rad(drumAngle), 0, 0))
	elseif role == "Crank" or role == "Fan" then
		local pivot = part:GetAttribute("Pivot")
		local ratio = (anim.CrankSpeed or 0) / math.max(anim.SpinSpeed or 1, 1)
		return turn(
			CFrame.Angles(math.rad(spinAngle * (if role == "Crank" then ratio else 1)), 0, 0),
			if typeof(pivot) == "Vector3" then pivot else nil
		)
	elseif role == "Piston" then
		return CFrame.new(0, 0, (anim.PartKick or 0) * scale * partKick) * offset
	elseif role == "Cork" then
		return CFrame.new(0, 0, -(anim.PartKick or 0) * scale * partKick) * offset
	elseif role == "Bolt" then
		-- Culasse d'arme automatique : recule à chaque tir, puis on la tire en
		-- fin de rechargement (chargeur neuf en place) et elle claque en avant.
		local back = (anim.BoltKick or 0) * partKick
		if reload then
			local pull = math.clamp((reload - 0.78) / 0.08, 0, 1) - math.clamp((reload - 0.9) / 0.05, 0, 1)
			back = math.max(back, (anim.BoltPull or 0) * pull)
		end
		return CFrame.new(0, 0, back * scale) * offset
	elseif role == "Magazine" and reload then
		-- Le chargeur tombe, puis un neuf remonte et claque.
		local out = math.clamp((reload - 0.1) / 0.2, 0, 1) - math.clamp((reload - 0.55) / 0.25, 0, 1)
		return CFrame.new(0, -(anim.MagazineDrop or 1) * scale * easeInOut(out), 0) * offset
	end
	return offset
end

local function updateViewmodel(dt: number)
	local model = viewmodel
	local view = viewSpec
	if not model or not view then
		return
	end
	local alive = LocalCharacter.alive()
	local def = weaponDef()
	local humanoid = LocalCharacter.humanoid
	local speed = if humanoid then humanoid.MoveDirection.Magnitude else 0
	local aim = easeInOut(scopeAlpha)
	bobClock += dt * (if Movement.isSprinting() then 14 else 9) * speed
	local bobSize = 0.05 * speed * (1 - 0.8 * aim)
	local bob = CFrame.new(math.sin(bobClock) * bobSize, math.abs(math.cos(bobClock)) * bobSize, 0)
	viewKick = viewKick * math.exp(-dt / 0.08)
	-- Recul de l'arme : elle part en arrière et se cabre, puis revient.
	local kick = CFrame.new(0, viewKick * 0.15, viewKick) * CFrame.Angles(math.rad(viewKick * 25), 0, 0)
	local sprintPose = if Movement.isSprinting()
		then CFrame.new(-0.2, -0.3, 0) * CFrame.Angles(math.rad(-20), math.rad(35), 0)
		else CFrame.new()
	-- Épauler : l'oculaire vient devant l'œil.
	local anchor = view.Anchor
	if view.Sight and aim > 0 then
		-- Gabarit : l'arme est placée par Root, la mire est dans le repère de l'arme.
		local sightPos = if rig then VueRig.restWeapon(rig) * view.Sight else view.Sight
		local eye = CFrame.new(-sightPos + Vector3.new(0, 0, -(view.AimDistance or 0.35)))
		anchor = anchor:Lerp(eye, aim)
	end
	-- Réarmement : l'arme bascule sur le côté pendant qu'on tire la culasse.
	local tilt = CFrame.new()
	local boltOffset = CFrame.new()
	local bolt = boltAlpha(def)
	if bolt then
		local swing = math.sin(bolt * math.pi)
		tilt = CFrame.new(-0.1 * swing, 0.08 * swing, 0) * CFrame.Angles(0, 0, math.rad(22 * swing))
		local lift = math.clamp(bolt / 0.25, 0, 1) - math.clamp((bolt - 0.75) / 0.25, 0, 1)
		local pull = math.clamp((bolt - 0.25) / 0.25, 0, 1) - math.clamp((bolt - 0.5) / 0.25, 0, 1)
		boltOffset = CFrame.new(0, 0.1 * lift * view.Scale, 0.45 * pull * view.Scale)
		-- Sons et douille au bon moment
		if boltSoundStep == 0 and bolt >= 0.3 then
			boltSoundStep = 1
			Sound.play("Culasse", nil, 0.05)
			ejectShell(true)
		elseif boltSoundStep == 1 and bolt >= 0.6 then
			boltSoundStep = 2
			Sound.play("Culasse", nil, 0.05)
		end
	end
	-- Pièces mobiles : barillet qui rattrape son cran, canons qui tournent avec la cadence.
	local anim = def.Animation or {}
	drumAngle += (drumTarget - drumAngle) * (1 - math.exp(-dt / 0.06))
	local spinRate = if def.SpinUpTime then spin / def.SpinUpTime else 0
	spinAngle = (spinAngle + (anim.SpinSpeed or 0) * spinRate * dt) % 360
	partKick *= math.exp(-dt / 0.07)
	local reload = reloadAlpha(def)
	-- Clics du rechargement (gabarit : ses animations jouent leurs propres sons).
	if not reload then
		reloadClick = false
		boltClick = false
	elseif reload >= 0.75 and not reloadClick and not rig then
		reloadClick = true
		Sound.play("Culasse", nil, 0.05)
	elseif anim.BoltPull and reload >= 0.9 and not boltClick and not rig then
		boltClick = true
		Sound.play("Culasse", nil, 0.05)
	end
	if reload then
		local lean = math.sin(reload * math.pi)
		tilt = tilt
			* CFrame.new(-0.1 * lean, -0.15 * lean, 0)
			* CFrame.Angles(math.rad(8 * lean), 0, math.rad((anim.ReloadTilt or 20) * lean))
	end
	local dip = CFrame.new()
	local alpha = swingAlpha()
	if alpha then
		dip = CFrame.new(0.3, -1.2 * math.sin(alpha * math.pi), 0)
	end
	if rig then
		-- Gabarit animé : le recul, le rechargement et la culasse sont dans les
		-- animations ; on ne fait que le placer devant la caméra.
		VueRig.pose(rig, camera.CFrame * anchor * sprintPose * bob * dip)
		VueRig.setReloading(rig, reload ~= nil, def.ReloadTime * (1 - (reload or 0)))
		VueRig.setHidden(
			rig,
			not alive
				or (def.Kind == "Charge" and aim > 0.9)
				or not LobbyCamera.weaponAllowed()
				or LobbyCamera.thirdPerson()
		)
		lastBase = VueRig.weaponFrame(rig)
		return
	end
	local base = camera.CFrame * anchor * sprintPose * bob * kick * tilt * dip
	lastBase = base
	-- Dans la lunette, l'arme disparaît : on regarde par l'overlay.
	-- Au lobby hors du stand de tir, ou en 3e personne (LobbyCamera), l'arme se cache aussi.
	local hidden = not alive
		or (def.Kind == "Charge" and aim > 0.9)
		or not LobbyCamera.weaponAllowed()
		or LobbyCamera.thirdPerson()
	for _, part in vmParts do
		local offset = part:GetAttribute("Offset")
		if typeof(offset) == "CFrame" then
			if bolt and part:GetAttribute("Role") == "Bolt" then
				part.CFrame = base * boltOffset * offset
			else
				part.CFrame = base * animatedOffset(part, offset, def, view.Scale, reload)
			end
		end
		if part ~= flash then
			part.LocalTransparencyModifier = if hidden then 1 else 0
		end
	end
	poseArms(base, view, reload, def, hidden)
end

----------------------------------------------------------------------
-- Recul de caméra (appliqué après la caméra Roblox, par différence)
----------------------------------------------------------------------
local function updateRecoil(dt: number)
	local def = weaponDef()
	local tau = def.RecoilReturnTime or 0.05
	local decay = math.exp(-dt / tau)
	recoilPitch *= decay
	recoilYaw *= decay
	shake *= math.exp(-dt / 0.12)
	-- Balancement dans la lunette (un huit lent), moitié moins à pleine charge,
	-- deux fois plus en bougeant.
	local swayPitch, swayYaw = 0, 0
	if def.ScopeSway and scopeAlpha > 0 then
		swayClock += dt * math.pi * 2 * (def.ScopeSwayRate or 0.8)
		local charge = if scopedSince >= 0 then math.clamp((os.clock() - scopedSince) / def.ChargeTime, 0, 1) else 0
		local humanoid = LocalCharacter.humanoid
		local moving = humanoid ~= nil and humanoid.MoveDirection.Magnitude > 0.1
		local amp = def.ScopeSway * scopeAlpha * (1 - 0.5 * charge) * (if moving then 2 else 1)
		swayYaw = math.sin(swayClock) * amp
		swayPitch = math.sin(swayClock * 2) * amp * 0.5
	end
	local targetPitch, targetYaw = recoilPitch + swayPitch, recoilYaw + swayYaw
	local dPitch, dYaw = targetPitch - appliedPitch, targetYaw - appliedYaw
	appliedPitch, appliedYaw = targetPitch, targetYaw
	if math.abs(dPitch) > 1e-4 or math.abs(dYaw) > 1e-4 then
		camera.CFrame = camera.CFrame * CFrame.Angles(math.rad(dPitch), math.rad(dYaw), 0)
	end
	-- La caméra Roblox repart de la direction du regard à chaque image : la
	-- secousse (roulis) s'applique donc en entier, sans s'accumuler.
	if shake > 0.01 then
		camera.CFrame = camera.CFrame * CFrame.Angles(0, 0, math.rad(math.sin(os.clock() * 47) * shake))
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

local function shoot(charge: number?, extraSpread: number?)
	local def = weaponDef()
	local id = weaponId()
	local origin = camera.CFrame.Position
	local base = WeaponMath.spread(def, consecutive)
	if def.Aim then
		-- En visant par la mire, la dispersion fond.
		base *= 1 + ((def.AimSpread or 1) - 1) * easeInOut(scopeAlpha)
	end
	local direction = spreadDirection(camera.CFrame.LookVector, base + (extraSpread or 0))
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
	local rarity = Config.WeaponRarities[Players.LocalPlayer:GetAttribute("WeaponRarity")]
	local tracerColor = rarity and rarity.TracerColor
	Effects.tracer(
		from,
		hitPos,
		tracerColor or (if def.Kind == "Charge" then Color3.fromRGB(255, 250, 200) else nil),
		if def.Kind == "Charge" then 0.25 else 0.12
	)
	if result then
		if target then
			Effects.flash(target)
			Effects.puff(hitPos, if def.Kind == "Charge" then 1.4 else 0.6)
			Hud.hitmarker(if headshot then "head" else "hit")
		else
			Effects.impact(hitPos, result.Normal)
		end
	end
	if flash then
		local f = flash
		f.Transparency = 0
		f.Size = Vector3.one * (0.5 + math.random() * 0.4) * (if def.Kind == "Charge" then 2 else 1) * flashSize
		task.delay(0.04, function()
			f.Transparency = 1
		end)
	end
	if def.Kind ~= "Charge" then
		ejectShell()
	end
	partKick = 1
	if rig then
		VueRig.shoot(rig)
	end
	drumTarget += (def.Animation and def.Animation.SpinPerShot) or 0
	Sound.play(id, nil, 0.06)
	if def.Kind == "Charge" then
		Sound.play("PistonBoum", nil, 0.05)
	end
	local strength = if def.Kind == "Charge" then 0.75 + 0.25 * math.clamp((charge or 0) / def.ChargeTime, 0, 1) else 1
	if def.Aim then
		strength *= 1 + ((def.AimRecoil or 1) - 1) * easeInOut(scopeAlpha)
	end
	recoilPitch += def.RecoilPitch * strength
	recoilYaw += (math.random() * 2 - 1) * def.RecoilYaw
	viewKick += def.ViewmodelKick * strength
	shake += (def.RecoilShake or 0) * strength
	Hud.scopeKick(def.RecoilPitch * strength)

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
	partKick = 1
	if rig then
		VueRig.shoot(rig)
	end
	drumTarget += (def.Animation and def.Animation.SpinPerShot) or 0
	if flash then
		local f = flash
		f.Size = Vector3.one * 0.7 * flashSize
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
	return LocalCharacter.alive() and Movement.canFire() and not Hud.menuOpen() and LobbyCamera.weaponAllowed()
end

----------------------------------------------------------------------
-- Fusil de précision : lunette au clic droit, charge dans la lunette,
-- un tir par appui, puis réarmement de la culasse (lunette quittée).
----------------------------------------------------------------------
local function resetScope()
	if scopeAlpha > 0 or scopedSince >= 0 then
		scopeAlpha = 0
		scopedSince = -1
		UserInputService.MouseDeltaSensitivity = 1
		Hud.setScope(false, 0)
	end
end

local function updateScope(def, dt: number)
	local t = os.clock()
	local ready = t >= readyAt
	local canScope = aimHeld and ready and canShoot() and not Movement.isSprinting() and swingStart < 0
	local before = scopeAlpha
	local step = dt / math.max(def.ScopeTime or 0.2, 0.01)
	scopeAlpha = math.clamp(scopeAlpha + (if canScope then step else -step * 1.5), 0, 1)
	if before == 0 and scopeAlpha > 0 then
		Sound.play("Lunette", nil, 0.05)
	end
	local inScope = scopeAlpha >= 1
	if inScope and scopedSince < 0 then
		scopedSince = t
	elseif not inScope then
		scopedSince = -1
	end
	local charge = if scopedSince >= 0 then math.min(t - scopedSince, def.ChargeTime) else 0

	-- Détente : un tir par appui.
	if not triggerHeld then
		fireLatched = false
	elseif not fireLatched and ready and canShoot() then
		fireLatched = true
		readyAt = t + def.Cooldown
		boltSoundStep = 0
		-- À la hanche (ou à moitié épaulé), la balle part de travers.
		local spreadDeg = (def.HipSpread or 0) * (1 - scopeAlpha)
		shoot(if inScope then charge else 0, spreadDeg)
	end

	local aim = easeInOut(scopeAlpha)
	local fov = def.ScopeFov or 40
	local base = BASE_FOV + Movement.fovBonus() * (1 - aim)
	camera.FieldOfView = base + (fov - base) * aim
	UserInputService.MouseDeltaSensitivity = 1 + ((def.ScopeSensitivity or 1) - 1) * aim
	Hud.setScope(aim > 0.9, if inScope then charge / def.ChargeTime else 0)
	Hud.setCharge(if inScope then charge / def.ChargeTime elseif not ready then 0 else nil)
end

local function updateFiring(dt: number)
	local def = weaponDef()
	local t = os.clock()
	if t - lastShotAt > (def.SpreadResetTime or 0.25) then
		consecutive = 0
	end

	if def.Kind == "Charge" then
		updateScope(def, dt)
	else
		Hud.setCharge(nil)
		local aim = 0
		if def.Aim then
			-- Visée par la mire : clic droit maintenu, pas en sprint ni en rechargement.
			local canAim = aimHeld and canShoot() and not Movement.isSprinting() and swingStart < 0
			local step = dt / math.max(def.AimTime or 0.15, 0.01)
			scopeAlpha = math.clamp(scopeAlpha + (if canAim then step else -step * 1.3), 0, 1)
			aim = easeInOut(scopeAlpha)
			UserInputService.MouseDeltaSensitivity = 1 + ((def.AimSensitivity or 1) - 1) * aim
		else
			resetScope()
		end
		-- Champ de vision : un peu plus large quand on va vite (glissade, saut glissé),
		-- resserré en visant.
		local hipFov = BASE_FOV + Movement.fovBonus()
		local targetFov = hipFov + ((def.AimFov or hipFov) - hipFov) * aim
		if math.abs(camera.FieldOfView - targetFov) > 0.01 then
			camera.FieldOfView += (targetFov - camera.FieldOfView) * 0.35
		end
		-- Chargeur (si l'arme en a un) : vide, elle se recharge pendant ReloadTime.
		local loaded = currentAmmo(def)
		local reloading = loaded ~= nil and loaded <= 0
		local function useRound()
			if ammo then
				ammo -= 1
			end
		end
		if def.Kind == "Burst" then
			-- Pistolet à bouchons : rafales de 3, 3 rafales par seconde.
			if burstLeft > 0 then
				if reloading then
					burstLeft = 0
				elseif t >= nextShot and LocalCharacter.alive() then
					burstLeft -= 1
					nextShot = t + def.BurstInterval
					useRound()
					shoot(nil)
				end
			elseif triggerHeld and canShoot() and t >= burstReadyAt and not reloading then
				burstLeft = def.BurstCount - 1
				burstReadyAt = t + 1 / def.BurstsPerSecond
				nextShot = t + def.BurstInterval
				useRound()
				shoot(nil)
			end
		elseif def.Kind == "Projectile" then
			if triggerHeld and canShoot() and t >= nextShot and not reloading then
				nextShot = t + 1 / def.FireRate
				useRound()
				shootProjectile()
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
			if triggerHeld and canShoot() and t >= nextShot and not reloading then
				-- Cadence régulière : on garde le rythme si on tire en continu, sinon on repart de maintenant.
				nextShot = (if t - nextShot < 0.05 then nextShot else t) + 1 / rate
				useRound()
				shoot(nil)
			end
		end
		if loaded and LobbyCamera.weaponAllowed() then
			Hud.setAmmo(if reloading then "Recharge…" else string.format("%d / %d", ammo or loaded, def.Magazine))
		else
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
	if
		not def
		or t < meleeReadyAt
		or not LocalCharacter.alive()
		or Hud.menuOpen()
		or not LobbyCamera.weaponAllowed()
	then
		return
	end
	meleeReadyAt = t + def.Cooldown
	swingStart = t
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
		Effects.puff(hitPos, 0.8) -- discret : l'effet d'élimination du Casier reste la vedette
		Hud.hitmarker("hit")
		Sound.play("Bonk", nil, 0.1)
		viewKick += 0.3
		recoilPitch -= 1.5 -- petit choc dans la caméra
	end
	remotes.Melee:FireServer(target)
end

-- Rechargement à la demande (touche R) : on vide le chargeur entamé, il se
-- remplit en ReloadTime comme un chargeur vide. Le serveur fait de même
-- (chargeur plein après ReloadTime sans tirer).
function Weapon.reload()
	local def = weaponDef()
	if not def.Magazine or ammo == nil or ammo <= 0 or ammo >= def.Magazine then
		return
	end
	if not LocalCharacter.alive() then
		return
	end
	ammo = 0
	lastShotAt = os.clock()
end

-- Lunette : clic droit maintenu (ou bouton Visée sur mobile, qui bascule).
function Weapon.setAim(held: boolean)
	aimHeld = held
end

function Weapon.toggleAim()
	aimHeld = not aimHeld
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
	local gunModel = gear and gear:FindFirstChild("Arme")
	local gun = if gunModel and gunModel:IsA("Model") then gunModel.PrimaryPart else gunModel
	local attachment = gun and gun:FindFirstChild("Muzzle")
	if attachment and attachment:IsA("Attachment") then
		start = attachment.WorldPosition
	end
	local def = Config.Weapons[id]
	local isCharge = def and def.Kind == "Charge"
	Effects.tracer(start, to, if isCharge then Color3.fromRGB(255, 250, 200) else nil, if isCharge then 0.25 else 0.12)
	if hitModel then
		Effects.flash(hitModel)
		Effects.puff(to, 0.6)
	else
		Effects.impact(to, nil)
	end
	if gun and gun:IsA("BasePart") then
		Sound.play(id, gun, 0.06)
	end
end

function Weapon.init()
	VueRig.configurer({
		jouerSon = function(nom: string)
			Sound.play(nom, nil, 0.03)
		end,
	})
	LocalCharacter.Changed:Connect(function()
		resetScope()
		readyAt = 0
		fireLatched = false
		consecutive = 0
		spin = 0
		burstLeft = 0
		ammo = nil
		drumAngle, drumTarget, spinAngle, partKick = 0, 0, 0, 0
		buildViewmodel()
		buildMelee()
	end)
	for _, attribute in { "PaintColor", "WeaponRarity", "WeaponSkin" } do
		Players.LocalPlayer:GetAttributeChangedSignal(attribute):Connect(function()
			if LocalCharacter.character then
				buildViewmodel()
			end
		end)
	end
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
