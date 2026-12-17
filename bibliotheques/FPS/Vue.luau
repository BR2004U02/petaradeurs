--[[
	FPS/Vue : arme à la première personne sur un gabarit animé (bras, articulations
	et animations repris du modèle « FPS System » de Roblox : Fusil, Pistolet).
	Les gabarits sont cherchés dans le dossier donné à Vue.configurer, sinon dans
	ReplicatedStorage.Assets.Rigs.

	Le gabarit contient : Root (point d'ancrage, invisible), RightArm et LeftArm
	(bras), et les repères invisibles de l'arme (Body, Magazine, ChargingHandle)
	reliés par des Motor6D. Les animations (Idle, Equip, Shoot, Reload) bougent
	ces articulations : on soude nos pièces d'arme aux repères, donc notre
	chargeur part avec la main gauche au rechargement et notre culasse est
	manœuvrée comme dans le modèle.

	Les sons sont posés dans les animations (marqueurs « Sound ») : on appelle
	jouerSon("<Gabarit>_<nom>") (ex. Fusil_MagOut), fourni par le jeu.

	Ne dépend de rien dans Les Pétaradeurs : réutilisable dans un autre jeu.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VueRig = {}

export type Options = {
	gabarits: Instance?, -- dossier des gabarits (défaut : ReplicatedStorage.Assets.Rigs)
	jouerSon: ((nom: string) -> ())?, -- sons des marqueurs d'animation
}

local options: Options = {}

function VueRig.configurer(o: Options)
	options = o
end

export type Rig = {
	model: Model,
	root: BasePart,
	body: BasePart,
	tracks: { [string]: AnimationTrack },
	visibles: { BasePart },
	-- Repère de notre arme (poignée, canon vers -Z) dans le repère de Body
	offset: CFrame,
	-- Root → Body au repos (pour viser par la mire)
	rootToBody: CFrame,
	reloading: boolean,
}

-- Rôle (attribut posé à l'import) → repère du gabarit auquel la pièce se soude.
local ROLE_TO_JOINT = {
	Magazine = "Magazine",
	Bolt = "ChargingHandle",
}

local function template(name: string): Model?
	local rigs = options.gabarits
	if not rigs then
		local assets = ReplicatedStorage:FindFirstChild("Assets")
		rigs = assets and assets:FindFirstChild("Rigs")
	end
	local rig = rigs and rigs:FindFirstChild(name)
	return if rig and rig:IsA("Model") then rig else nil
end

function VueRig.exists(name: string): boolean
	return template(name) ~= nil
end

-- Épaisseur de l'avant-bras à l'écran (celle des bras du gabarit : 0,6) et
-- longueur : il file loin derrière la caméra, on ne voit jamais son bout coupé.
local FOREARM_THICKNESS = 0.55
local FOREARM_LENGTH = 3.6
-- Axe du membre (Y d'une pièce R15) → axe du bras du gabarit (+Z, vers l'arrière).
local LIMB_TO_ARM = CFrame.Angles(math.pi / 2, 0, 0)

local function bodyPart(character: Model?, name: string): BasePart?
	local part = character and character:FindFirstChild(name)
	return if part and part:IsA("BasePart") then part else nil
end

local function copy(source: BasePart, size: Vector3): BasePart
	local p = source:Clone()
	for _, child in p:GetChildren() do
		if not child:IsA("SpecialMesh") and not child:IsA("Decal") then
			child:Destroy()
		end
	end
	p.Size = size
	p.Anchored = false
	p.Massless = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 0
	p.LocalTransparencyModifier = 0
	return p
end

--[[
	Bras du personnage sur un bras du gabarit (barre de 4 studs, avant à z = -2) :
	la main de l'avatar au bout, son avant-bras derrière, allongé pour sortir de
	l'écran. Le haut du bras n'est jamais affiché. Rend les pièces créées, ou nil
	(avatar sans bras R15 : on garde le bras du gabarit).
]]
local function avatarForearm(character: Model?, side: string, arm: BasePart): { BasePart }?
	local lower = bodyPart(character, side .. "LowerArm")
	local hand = bodyPart(character, side .. "Hand")
	if not (lower and hand) then
		return nil
	end
	local k = FOREARM_THICKNESS / math.max(lower.Size.X, 0.05)
	local handSize = hand.Size * k
	local front = arm.Size.Z / 2
	local handPart = copy(hand, handSize)
	handPart.CFrame = arm.CFrame * CFrame.new(0, 0, -front + handSize.Y / 2) * LIMB_TO_ARM
	local forearm = copy(lower, Vector3.new(FOREARM_THICKNESS, FOREARM_LENGTH, lower.Size.Z * k))
	forearm.CFrame = arm.CFrame * CFrame.new(0, 0, -front + handSize.Y + FOREARM_LENGTH / 2) * LIMB_TO_ARM
	local parts = { handPart, forearm }
	for _, part in parts do
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = arm
		weld.Part1 = part
		weld.Parent = part
		part.Parent = arm.Parent
	end
	arm.Transparency = 1
	return parts
end

--[[
	gun : modèle de l'arme (WeaponModels.build), pièces avec l'attribut Offset
	(repère de l'arme). offset : où se trouve la poignée de notre arme dans le
	repère de Body. Le modèle gun est vidé : ses pièces passent dans le gabarit.
]]
function VueRig.build(name: string, gun: Model, offset: CFrame, character: Model?, parent: Instance): Rig?
	local source = template(name)
	if not source then
		return nil
	end
	local model = source:Clone()
	local root = model:FindFirstChild("Root") :: BasePart
	local body = model:FindFirstChild("Body", true) :: BasePart
	if not root or not body then
		model:Destroy()
		return nil
	end
	local joint = body:FindFirstChild("BodyJoint") or root:FindFirstChild("BodyJoint")
	local rootToBody = if joint and joint:IsA("Motor6D") then joint.C0 * joint.C1:Inverse() else CFrame.new()

	-- Bras : l'avant-bras et la main de l'avatar remplacent les barres du gabarit.
	local visibles: { BasePart } = {}
	for _, side in { "Right", "Left" } do
		local arm = model:FindFirstChild(side .. "Arm")
		if arm and arm:IsA("BasePart") then
			local parts = avatarForearm(character, side, arm)
			if parts then
				table.move(parts, 1, #parts, #visibles + 1, visibles)
			else
				table.insert(visibles, arm)
			end
		end
	end

	-- Nos pièces, soudées aux repères (position de repos du gabarit).
	local bodyRest = root.CFrame * rootToBody
	for _, part in gun:GetDescendants() do
		if part:IsA("BasePart") then
			local partOffset = part:GetAttribute("Offset")
			if typeof(partOffset) ~= "CFrame" then
				continue
			end
			local role = part:GetAttribute("Role")
			local target = model:FindFirstChild(ROLE_TO_JOINT[role] or "Body", true)
			if not (target and target:IsA("BasePart")) then
				target = body
			end
			part.Anchored = false
			part.Massless = true
			part.CFrame = bodyRest * offset * partOffset
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = target :: BasePart
			weld.Part1 = part
			weld.Parent = part
			part.Parent = model
			table.insert(visibles, part)
		end
	end
	gun:Destroy()

	model.PrimaryPart = root
	model.Parent = parent
	local tracks = {}
	local controller = model:FindFirstChildOfClass("AnimationController")
	local animator = controller and controller:FindFirstChildOfClass("Animator")
	local folder = model:FindFirstChild("Animations")
	if animator and folder then
		for _, animation in folder:GetChildren() do
			if animation:IsA("Animation") then
				local track = animator:LoadAnimation(animation)
				tracks[animation.Name] = track
				track:GetMarkerReachedSignal("Sound"):Connect(function(param: string)
					if options.jouerSon then
						options.jouerSon(name .. "_" .. param)
					end
				end)
			end
		end
	end
	if tracks.Idle then
		tracks.Idle:Play()
	end
	if tracks.Equip then
		tracks.Equip:Play(0)
	end
	return {
		model = model,
		root = root,
		body = body,
		tracks = tracks,
		visibles = visibles,
		offset = offset,
		rootToBody = rootToBody,
		reloading = false,
	}
end

-- Place le gabarit (repère de Root dans le monde) ; à appeler chaque image.
function VueRig.pose(rig: Rig, rootCFrame: CFrame)
	rig.root.CFrame = rootCFrame
end

-- Repère de notre arme (poignée) cette image, animations comprises.
function VueRig.weaponFrame(rig: Rig): CFrame
	return rig.body.CFrame * rig.offset
end

-- Repère de notre arme dans celui de Root, au repos.
function VueRig.restWeapon(rig: Rig): CFrame
	return rig.rootToBody * rig.offset
end

function VueRig.shoot(rig: Rig)
	local track = rig.tracks.Shoot
	if track then
		track:Play(0)
	end
end

-- Lance le rechargement, étiré sur la durée voulue ; une seule fois par rechargement.
function VueRig.setReloading(rig: Rig, reloading: boolean, duration: number)
	if reloading == rig.reloading then
		return
	end
	rig.reloading = reloading
	local track = rig.tracks.Reload
	if not track then
		return
	end
	if reloading then
		if rig.tracks.Shoot then
			rig.tracks.Shoot:Stop()
		end
		local speed = if track.Length > 0 then track.Length / math.max(duration, 0.1) else 1
		track:Play(0.1, 1, speed)
	end
end

function VueRig.setHidden(rig: Rig, hidden: boolean)
	local t = if hidden then 1 else 0
	for _, part in rig.visibles do
		part.LocalTransparencyModifier = t
	end
end

function VueRig.destroy(rig: Rig)
	for _, track in rig.tracks do
		track:Stop(0)
	end
	rig.model:Destroy()
end

return VueRig
