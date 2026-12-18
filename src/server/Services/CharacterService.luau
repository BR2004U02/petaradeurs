--[[
	CharacterService : fait apparaître joueurs, bots et mannequins avec leur classe
	(silhouette, couleurs d'équipe, arme en blocs), et gère les ragdolls.
	Tout est en greybox : pas d'asset externe, uniquement des Parts.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local CollectionService = game:GetService("CollectionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Catalog = require(Shared.Catalog)
local WeaponModels = require(Shared.WeaponModels)
local Combatants = require(script.Parent.Combatants)

local CharacterService = {}

-- Fournisseur de tenue (cosmétiques équipés), branché par MetaService.
type LookProvider = (Player, string) -> { [string]: any }?
local holdWeapon: (Model) -> ()
local readAnimId: (Model, string, string) -> string
local lookProvider: LookProvider = function(_player: Player, _className: string)
	return nil
end

-- Couvre-chefs de classe remplacés par un chapeau du Casier.
local HEADWEAR = {
	Casque = true,
	Visiere = true,
	Chapeau = true,
	Ruban = true,
	Bonnet = true,
	Casquette = true,
	Meche = true,
	Etincelle = true,
}

local SKIN = Color3.fromRGB(255, 205, 160)
local DARK = Color3.fromRGB(60, 55, 60)
local LOBBY_COLOR = Color3.fromRGB(150, 150, 150)
local DUMMY_COLOR = Color3.fromRGB(210, 180, 120)
local MELEE_COLOR = Color3.fromRGB(240, 140, 40) -- Mêlée générale : tout le monde en orange

local function folder(name: string): Folder
	local f = workspace:FindFirstChild(name)
	if not f then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = workspace
	end
	return f :: Folder
end

local function teamColor(team: string): Color3
	local def = Config.Teams[team]
	if def then
		return def.Color
	end
	if team == "Neutre" then
		return DUMMY_COLOR
	end
	if team == "Melee" then
		return MELEE_COLOR
	end
	return LOBBY_COLOR
end

local function buildDescription(className: string, team: string): HumanoidDescription
	local class = Config.Classes[className]
	local desc = Instance.new("HumanoidDescription")
	local shirt = teamColor(team)
	desc.HeadColor = SKIN
	desc.TorsoColor = shirt
	desc.LeftArmColor = shirt
	desc.RightArmColor = shirt
	desc.LeftLegColor = DARK
	desc.RightLegColor = DARK
	desc.HeightScale = class.Scale.Height
	desc.WidthScale = class.Scale.Width
	desc.DepthScale = class.Scale.Depth
	desc.HeadScale = class.Scale.Head
	desc.BodyTypeScale = 0
	desc.ProportionScale = 0
	return desc
end

local function weld(part: BasePart, to: BasePart, offset: CFrame)
	part.CFrame = to.CFrame * offset
	local w = Instance.new("WeldConstraint")
	w.Part0 = to
	w.Part1 = part
	w.Parent = part
end

local function prop(parent: Instance, name: string, size: Vector3, color: Color3, shape: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	if shape then
		p.Shape = shape
	end
	p.Parent = parent
	return p
end

-- Accessoires en blocs qui font la silhouette de la classe, et l'arme visible des autres.
-- Rareté de l'arme portée : celle du joueur, sinon celle du test Studio
-- (workspace « TestRarete », pour voir les bots en Légendaire), sinon Commune.
local function weaponRarity(look: { [string]: any }?): string
	local rarity = look and look.Rarete
	if typeof(rarity) == "string" and Config.WeaponRarities[rarity] then
		return rarity
	end
	local test = workspace:GetAttribute("TestRarete")
	if typeof(test) == "string" and Config.WeaponRarities[test] then
		return test
	end
	return Config.DefaultWeaponRarity
end

-- Skin de l'arme portée (Armurerie), sinon le skin par défaut.
local function weaponSkin(look: { [string]: any }?, className: string): string
	local class = Config.Classes[className]
	local weaponId = if class then class.Weapon else "Rivets"
	local skin = look and look.Skin
	return WeaponModels.resolveSkin(weaponId, if typeof(skin) == "string" then skin else nil)
end

-- Bras droit levé qui tient l'arme (animation « toolnone » de Roblox), jouée côté
-- serveur pour les joueurs comme pour les bots ; une seule fois par personnage.
local HOLD_ANIM = "rbxassetid://507768375"

function holdWeapon(model: Model)
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if not humanoid or model:GetAttribute("TientArme") then
		return
	end
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end
	local anim = Instance.new("Animation")
	anim.AnimationId = readAnimId(model, "toolnone", HOLD_ANIM)
	local ok, track = pcall(function()
		return (animator :: Animator):LoadAnimation(anim)
	end)
	if ok and track then
		track.Looped = true
		track.Priority = Enum.AnimationPriority.Action
		track:Play(0.1)
		model:SetAttribute("TientArme", true)
	end
end

local function dress(model: Model, className: string, team: string, look: { [string]: any }?)
	local head = model:FindFirstChild("Head") :: BasePart
	local torso = (model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")) :: BasePart
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	if not head or not torso or not root then
		return
	end
	local color = teamColor(team)
	local accent = if Config.Teams[team] then Config.Teams[team].Secondary else Color3.new(1, 1, 1)
	local gear = Instance.new("Folder")
	gear.Name = "Gear"
	gear.Parent = model

	if className == "Bagarreur" then
		-- Casque de chantier jaune + gros sac à dos
		local helmet =
			prop(gear, "Casque", Vector3.new(0.9, 1.9, 1.9), Color3.fromRGB(250, 200, 40), Enum.PartType.Cylinder)
		weld(helmet, head, CFrame.new(0, 0.55, 0) * CFrame.Angles(0, 0, math.rad(90)))
		local brim =
			prop(gear, "Visiere", Vector3.new(0.15, 2.3, 2.3), Color3.fromRGB(250, 200, 40), Enum.PartType.Cylinder)
		weld(brim, head, CFrame.new(0, 0.2, -0.15) * CFrame.Angles(0, 0, math.rad(90)))
		local pack = prop(gear, "SacADos", Vector3.new(1.8, 2, 1), accent)
		weld(pack, torso, CFrame.new(0, 0.1, 1.05))
	elseif className == "Pistonneur" then
		-- Haut-de-forme démesuré + longue-vue sur l'œil
		local hat = prop(gear, "Chapeau", Vector3.new(2.2, 1.3, 1.3), DARK, Enum.PartType.Cylinder)
		weld(hat, head, CFrame.new(0, 1.4, 0) * CFrame.Angles(0, 0, math.rad(90)))
		local band = prop(gear, "Ruban", Vector3.new(0.3, 1.35, 1.35), color, Enum.PartType.Cylinder)
		weld(band, head, CFrame.new(0, 0.6, 0) * CFrame.Angles(0, 0, math.rad(90)))
		local scope =
			prop(gear, "LongueVue", Vector3.new(1.4, 0.35, 0.35), Color3.fromRGB(200, 170, 60), Enum.PartType.Cylinder)
		weld(scope, head, CFrame.new(0.3, 0.15, -0.9) * CFrame.Angles(0, math.rad(90), 0))
	elseif className == "GrosCalibre" then
		-- Ventre rond énorme et petit bonnet : la plus grosse silhouette du jeu
		local belly = prop(gear, "Ventre", Vector3.new(3.4, 3.4, 3.4), color, Enum.PartType.Ball)
		weld(belly, torso, CFrame.new(0, -0.4, -0.6))
		local shoulders = prop(gear, "Epaulettes", Vector3.new(4.2, 0.8, 1.6), accent)
		weld(shoulders, torso, CFrame.new(0, 0.9, 0))
		local beanie = prop(gear, "Bonnet", Vector3.new(0.7, 1.2, 1.2), accent, Enum.PartType.Cylinder)
		weld(beanie, head, CFrame.new(0, 0.6, 0) * CFrame.Angles(0, 0, math.rad(90)))
	elseif className == "DocteurRustine" then
		-- Blouse blanche, seringue géante dans le dos, lunettes rondes
		local coat = prop(gear, "Blouse", Vector3.new(2.3, 2.6, 1.3), Color3.fromRGB(245, 245, 245))
		weld(coat, torso, CFrame.new(0, -0.3, 0))
		local syringe =
			prop(gear, "Seringue", Vector3.new(4, 0.9, 0.9), Color3.fromRGB(200, 230, 255), Enum.PartType.Cylinder)
		weld(syringe, torso, CFrame.new(0, 0.6, 1) * CFrame.Angles(0, 0, math.rad(70)))
		local needle =
			prop(gear, "Aiguille", Vector3.new(1.2, 0.15, 0.15), Color3.fromRGB(180, 180, 190), Enum.PartType.Cylinder)
		weld(needle, torso, CFrame.new(0.85, 2.85, 1) * CFrame.Angles(0, 0, math.rad(70)))
		for _, x in { -0.3, 0.3 } do
			local lens =
				prop(gear, "Lunette", Vector3.new(0.1, 0.5, 0.5), Color3.fromRGB(40, 40, 40), Enum.PartType.Cylinder)
			weld(lens, head, CFrame.new(x, 0.15, -0.62) * CFrame.Angles(0, math.rad(90), 0))
		end
		local cross = prop(gear, "Croix", Vector3.new(0.9, 0.3, 0.05), color)
		weld(cross, torso, CFrame.new(0.5, 0.5, -0.67))
	elseif className == "Boumboum" then
		-- Tonneau sur pattes avec une mèche sur la tête
		local barrel =
			prop(gear, "Tonneau", Vector3.new(3.2, 3.2, 3.2), Color3.fromRGB(150, 100, 60), Enum.PartType.Cylinder)
		weld(barrel, torso, CFrame.new(0, -0.3, 0) * CFrame.Angles(0, 0, math.rad(90)))
		for _, y in { -1.2, 0.6 } do
			local hoop = prop(gear, "Cerclage", Vector3.new(0.3, 3.3, 3.3), color, Enum.PartType.Cylinder)
			weld(hoop, torso, CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.rad(90)))
		end
		local fuse = prop(gear, "Meche", Vector3.new(0.25, 1.6, 0.25), DARK)
		weld(fuse, head, CFrame.new(0.2, 1.3, 0) * CFrame.Angles(0, 0, math.rad(-15)))
		local spark =
			prop(gear, "Etincelle", Vector3.new(0.5, 0.5, 0.5), Color3.fromRGB(255, 200, 40), Enum.PartType.Ball)
		spark.Material = Enum.Material.Neon
		weld(spark, head, CFrame.new(0.42, 2.1, 0))
	elseif className == "Fouine" then
		-- Petit, longue écharpe qui flotte derrière, roller à un pied
		local scarf = prop(gear, "Echarpe", Vector3.new(1.6, 0.5, 1.3), color)
		weld(scarf, torso, CFrame.new(0, 1.1, -0.1))
		local tail = prop(gear, "BoutEcharpe", Vector3.new(0.5, 0.25, 3.2), color)
		weld(tail, torso, CFrame.new(0.4, 1, 2) * CFrame.Angles(math.rad(-15), 0, 0))
		local leg = model:FindFirstChild("RightFoot") or model:FindFirstChild("Right Leg")
		if leg and leg:IsA("BasePart") then
			local skate = prop(gear, "Roller", Vector3.new(0.9, 0.35, 1.6), accent)
			weld(skate, leg, CFrame.new(0, -0.35, 0))
		end
		local cap = prop(gear, "Casquette", Vector3.new(1.3, 0.5, 1.5), DARK)
		weld(cap, head, CFrame.new(0, 0.6, 0.1) * CFrame.Angles(0, math.rad(180), 0))
	end

	-- Arme visible en troisième personne (le joueur local voit son propre viewmodel).
	local weaponId = Config.Classes[className] and Config.Classes[className].Weapon or "Rivets"
	local weapon = Config.Weapons[weaponId]
	local paint = look and look.Peinture
	local paintMaterial = if paint and paint.Material then (Enum.Material :: any)[paint.Material] else nil
	local skin = weaponSkin(look, className)
	local detailed = WeaponModels.Parts[weaponId] ~= nil or WeaponModels.hasImport(weaponId, skin)
	local gunModel = WeaponModels.build(weaponId, weapon, {
		skin = skin,
		paint = if paint then paint.Color elseif detailed then color else weapon.Color,
		paintMaterial = paintMaterial,
		lockerPaint = paint ~= nil,
		scale = if detailed then 0.9 else 1,
		rarity = weaponRarity(look),
	})
	gunModel.Parent = gear
	-- L'arme est dans la main droite (origine du modèle = poignée, canon vers -Z), comme
	-- un outil Roblox ; holdWeapon lève le bras. Sans main R15 : à droite du torse.
	local hand = model:FindFirstChild("RightHand")
	local grip = hand and hand:FindFirstChild("RightGripAttachment")
	local anchorPart: BasePart = root
	local hold = CFrame.new(root.Size.X * 0.6 + 0.3, 0.6, -0.6)
	if hand and hand:IsA("BasePart") and grip and grip:IsA("Attachment") then
		anchorPart = hand
		hold = grip.CFrame
	end
	for _, part in gunModel:GetDescendants() do
		if part:IsA("BasePart") then
			local offset = part:GetAttribute("Offset")
			part.Massless = true
			weld(part, anchorPart, hold * (if typeof(offset) == "CFrame" then offset else CFrame.new()))
		end
	end
	holdWeapon(model)

	-- Chapeau du Casier : remplace le couvre-chef de la classe.
	local hat = look and look.Chapeau
	if hat and hat.Parts then
		for _, child in gear:GetChildren() do
			if HEADWEAR[child.Name] then
				child:Destroy()
			end
		end
		for i, spec in hat.Parts do
			local shape = if spec.shape then (Enum.PartType :: any)[spec.shape] else nil
			local part = prop(gear, "Cosmetique" .. i, spec.size, spec.color, shape)
			if spec.material and (Enum.Material :: any)[spec.material] then
				part.Material = (Enum.Material :: any)[spec.material]
			end
			if spec.transparency then
				part.Transparency = spec.transparency
				part:SetAttribute("BaseTransparency", spec.transparency)
			end
			weld(part, head, spec.offset)
		end
	end
	-- Traînée du Casier : un ruban qui suit le personnage quand il bouge.
	for _, name in { "TraineeHaut", "TraineeBas" } do
		local old = root:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end
	local trailItem = look and look.Trainee
	if trailItem and trailItem.Colors then
		local a0 = Instance.new("Attachment")
		a0.Name = "TraineeHaut"
		a0.Position = Vector3.new(0, 0.9, 0.4)
		a0.Parent = root
		local a1 = Instance.new("Attachment")
		a1.Name = "TraineeBas"
		a1.Position = Vector3.new(0, -0.9, 0.4)
		a1.Parent = root
		local ribbon = Instance.new("Trail")
		ribbon.Name = "Trainee"
		ribbon.Attachment0 = a0
		ribbon.Attachment1 = a1
		ribbon.Color = Catalog.colorSequence(trailItem.Colors)
		ribbon.Transparency = NumberSequence.new(0.15, 1)
		ribbon.Lifetime = 0.6
		ribbon.MinLength = 0.2
		ribbon.LightEmission = 0.35
		ribbon.FaceCamera = true
		ribbon.Parent = gear
	end

	model:SetAttribute("DressClass", className)
	model:SetAttribute("DressTeam", team)

	-- Contour d'équipe (lisibilité à distance) : seulement pour les équipes de match.
	if Config.Teams[team] then
		local outline = Instance.new("Highlight")
		outline.Name = "TeamOutline"
		outline.FillTransparency = 1
		outline.OutlineColor = color
		outline.OutlineTransparency = 0.1
		outline.DepthMode = Enum.HighlightDepthMode.Occluded
		outline.Parent = model
	end
end

local function applyStats(humanoid: Humanoid, className: string)
	local class = Config.Classes[className]
	humanoid.MaxHealth = class.Health
	humanoid.Health = class.Health
	humanoid.WalkSpeed = Config.Movement.WalkSpeed * class.SpeedMultiplier
	humanoid.UseJumpPower = false
	humanoid.JumpHeight = Config.Movement.JumpHeight
	humanoid.BreakJointsOnDeath = false
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
end

----------------------------------------------------------------------
-- Joueurs
----------------------------------------------------------------------
function CharacterService.spawnPlayer(
	player: Player,
	team: string,
	className: string,
	cframe: CFrame,
	protection: number?
)
	if not player.Parent then
		return nil
	end
	local desc = buildDescription(className, team)
	local look = lookProvider(player, className)
	local paint = look and look.Peinture
	-- Lu par le viewmodel du client pour peindre l'arme en vue à la première personne.
	player:SetAttribute("PaintColor", if paint then paint.Color else nil)
	player:SetAttribute("PaintMaterial", if paint then paint.Material else nil)
	player:SetAttribute("WeaponRarity", weaponRarity(look))
	player:SetAttribute("WeaponSkin", weaponSkin(look, className))
	local ok, err = pcall(function()
		player:LoadCharacterWithHumanoidDescription(desc)
	end)
	if not ok then
		warn("Échec d'apparition de", player.Name, err)
		return nil
	end
	local character = player.Character
	if not character then
		return nil
	end
	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	character:WaitForChild("HumanoidRootPart")
	character:WaitForChild("Head")
	applyStats(humanoid, className)
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
	humanoid.NameOcclusion = Enum.NameOcclusion.EnemyOcclusion
	character:PivotTo(cframe + Vector3.new(0, 3, 0))
	dress(character, className, team, look)

	local info = Combatants.register(character, {
		team = team,
		class = className,
		name = player.DisplayName,
		player = player,
		spawnProtection = protection,
	})
	if protection and protection > 0 then
		local ff = Instance.new("ForceField")
		ff.Visible = true
		ff.Parent = character
		Debris:AddItem(ff, protection)
	end
	player:SetAttribute("Class", className)
	return info
end

function CharacterService.setLookProvider(provider: LookProvider)
	lookProvider = provider
end

-- Rhabille le personnage actuel avec sa tenue à jour (après un changement dans le Casier).
function CharacterService.refreshLook(player: Player)
	local character = player.Character
	if not character then
		return
	end
	local className = character:GetAttribute("DressClass")
	local team = character:GetAttribute("DressTeam")
	if typeof(className) ~= "string" or typeof(team) ~= "string" then
		return
	end
	local old = character:FindFirstChild("Gear")
	if old then
		old:Destroy()
	end
	local outline = character:FindFirstChild("TeamOutline")
	if outline then
		outline:Destroy()
	end
	local look = lookProvider(player, className)
	local paint = look and look.Peinture
	player:SetAttribute("PaintColor", if paint then paint.Color else nil)
	player:SetAttribute("PaintMaterial", if paint then paint.Material else nil)
	player:SetAttribute("WeaponRarity", weaponRarity(look))
	player:SetAttribute("WeaponSkin", weaponSkin(look, className))
	dress(character, className, team, look)
end

----------------------------------------------------------------------
-- Bots et mannequins (modèles R15 sans joueur)
----------------------------------------------------------------------
local function buildNpc(name: string, className: string, team: string): Model
	local desc = buildDescription(className, team)
	local model = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	model.Name = name
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	applyStats(humanoid, className)
	humanoid.DisplayName = name
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
	humanoid.NameOcclusion = Enum.NameOcclusion.EnemyOcclusion
	return model
end

-- Animations par défaut jouées côté serveur pour les PNJ (le LocalScript Animate ne tourne pas sur un PNJ).
local DEFAULT_ANIMS = {
	run = "rbxassetid://507767714",
	idle = "rbxassetid://507766666",
}

function readAnimId(model: Model, folderName: string, fallback: string): string
	local animate = model:FindFirstChild("Animate")
	local holder = animate and animate:FindFirstChild(folderName)
	local anim = holder and holder:FindFirstChildWhichIsA("Animation")
	if anim and anim.AnimationId ~= "" then
		return anim.AnimationId
	end
	return fallback
end

function CharacterService.animateNpc(model: Model)
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end
	local tracks = {}
	for key, fallback in DEFAULT_ANIMS do
		local anim = Instance.new("Animation")
		anim.AnimationId = readAnimId(model, key, fallback)
		local ok, track = pcall(function()
			return (animator :: Animator):LoadAnimation(anim)
		end)
		if ok and track then
			track.Looped = true
			tracks[key] = track
		end
	end
	if tracks.idle then
		tracks.idle:Play()
	end
	humanoid.Running:Connect(function(speed)
		if not tracks.run then
			return
		end
		if speed > 1 then
			if not tracks.run.IsPlaying then
				tracks.run:Play(0.15)
			end
			tracks.run:AdjustSpeed(speed / 16)
		elseif tracks.run.IsPlaying then
			tracks.run:Stop(0.2)
		end
	end)
end

function CharacterService.spawnBot(name: string, team: string, className: string, cframe: CFrame)
	local model = buildNpc(name, className, team)
	model:PivotTo(cframe + Vector3.new(0, 3, 0))
	dress(model, className, team)
	model:SetAttribute("IsBot", true)
	model.Parent = folder("Bots")
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	pcall(function()
		root:SetNetworkOwner(nil)
	end)
	CharacterService.animateNpc(model)
	return Combatants.register(model, {
		team = team,
		class = className,
		name = name,
		isBot = true,
		spawnProtection = Config.Combat.SpawnProtection,
	})
end

function CharacterService.spawnDummy(cframe: CFrame, name: string?)
	local model = buildNpc(name or "Mannequin", "Bagarreur", "Neutre")
	model:PivotTo(cframe + Vector3.new(0, 3, 0))
	model:SetAttribute("IsDummy", true)
	model.Parent = folder("Dummies")
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	pcall(function()
		root:SetNetworkOwner(nil)
	end)
	CharacterService.animateNpc(model)
	return Combatants.register(model, {
		team = "Neutre",
		class = "Bagarreur",
		name = name or "Mannequin",
		isDummy = true,
	})
end

----------------------------------------------------------------------
-- Ragdoll loufoque : on projette le corps dans la direction du tir.
----------------------------------------------------------------------
local activeRagdolls: { Model } = {}

function CharacterService.ragdoll(model: Model, direction: Vector3)
	local ragdolls = folder("Ragdolls")
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.PlatformStand = true
		humanoid.EvaluateStateMachine = false
		humanoid.RequiresNeck = false
	end
	for _, motor in model:GetDescendants() do
		if motor:IsA("Motor6D") and motor.Part0 and motor.Part1 then
			local a0 = Instance.new("Attachment")
			a0.CFrame = motor.C0
			a0.Parent = motor.Part0
			local a1 = Instance.new("Attachment")
			a1.CFrame = motor.C1
			a1.Parent = motor.Part1
			local socket = Instance.new("BallSocketConstraint")
			socket.Attachment0 = a0
			socket.Attachment1 = a1
			socket.LimitsEnabled = true
			socket.TwistLimitsEnabled = true
			socket.UpperAngle = 60
			socket.TwistLowerAngle = -45
			socket.TwistUpperAngle = 45
			socket.Parent = motor.Part1
			motor:Destroy()
		end
	end
	local gear = model:FindFirstChild("Gear")
	local push = (direction.Unit * Config.Combat.RagdollImpulse) + Vector3.new(0, Config.Combat.RagdollImpulse * 0.6, 0)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			local isGear = gear ~= nil and part:IsDescendantOf(gear)
			if part.Name == "HumanoidRootPart" then
				part.CanCollide = false
			elseif not isGear then
				part.CanCollide = true
			end
			part.CanQuery = false
			pcall(function()
				part:SetNetworkOwner(nil)
			end)
			part.AssemblyLinearVelocity = push
			part.AssemblyAngularVelocity = Vector3.new(math.random(-10, 10), math.random(-10, 10), math.random(-10, 10))
		end
	end
	local outline = model:FindFirstChild("TeamOutline")
	if outline then
		outline:Destroy()
	end
	CollectionService:RemoveTag(model, "Combatant")
	model.Parent = ragdolls

	table.insert(activeRagdolls, model)
	while #activeRagdolls > Config.Combat.MaxRagdolls do
		local oldest = table.remove(activeRagdolls, 1)
		if oldest and oldest.Parent then
			oldest:Destroy()
		end
	end
	task.delay(Config.Combat.RagdollLifetime, function()
		local index = table.find(activeRagdolls, model)
		if index then
			table.remove(activeRagdolls, index)
		end
		if model.Parent then
			model:Destroy()
		end
	end)
end

----------------------------------------------------------------------
-- Lobby : l'arme est rangée (invisible pour tous) hors du stand de tir
----------------------------------------------------------------------
local function inShootingRange(position: Vector3): boolean
	local zone = workspace:FindFirstChild("ZoneStandTir", true)
	if not zone or not zone:IsA("BasePart") then
		return false
	end
	local p = zone.CFrame:PointToObjectSpace(position)
	local half = zone.Size / 2
	return math.abs(p.X) <= half.X and math.abs(p.Y) <= half.Y and math.abs(p.Z) <= half.Z
end

local function setWeaponHidden(character: Model, hidden: boolean)
	local gear = character:FindFirstChild("Gear")
	local gun = gear and gear:FindFirstChild("Arme")
	if not gun then
		return
	end
	for _, part in gun:GetDescendants() do
		if part:IsA("BasePart") then
			local base = part:GetAttribute("BaseTransparency")
			if base == nil then
				base = part.Transparency
				part:SetAttribute("BaseTransparency", base)
			end
			local want = if hidden then 1 else base
			if part.Transparency ~= want then
				part.Transparency = want
			end
		end
	end
end

-- Toutes les 0,2 s : au lobby, l'arme n'est visible que dans la zone du stand de tir.
function CharacterService.startLobbyHolster()
	task.spawn(function()
		while true do
			task.wait(0.2)
			if Config.LobbyCamera.Enabled then
				for _, player in Players:GetPlayers() do
					local character = player.Character
					local root = character and character:FindFirstChild("HumanoidRootPart")
					if character and root and root:IsA("BasePart") then
						local hidden = not player:GetAttribute("InMatch") and not inShootingRange(root.Position)
						setWeaponHidden(character, hidden)
					end
				end
			end
		end
	end)
end

return CharacterService
