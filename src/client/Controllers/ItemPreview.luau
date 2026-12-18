--[[
	ItemPreview : le vrai modèle 3D d'un objet du Casier, affiché dans l'interface
	(ViewportFrame). Chapeaux : les pièces décrites dans Shared.Catalog ; peintures :
	l'arme peinte (celle de la classe si on la connaît, sinon un petit blaster) ;
	skins de l'Armurerie : { Kind = "Arme", Weapon, Skin, WeaponRarity }.

	ItemPreview.mount(parent, item, props, options) renvoie le ViewportFrame.
	options.spin : le modèle tourne doucement ; options.drag : on le fait tourner
	en glissant (souris ou doigt). Une seule boucle anime tous les aperçus visibles.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local WeaponModels = require(Shared.WeaponModels)

local ItemPreview = {}

export type Options = {
	spin: boolean?,
	drag: boolean?,
	weaponId: string?, -- arme à peindre pour un aperçu de peinture
	skin: string?, -- skin de cette arme (Armurerie) pour l'aperçu de peinture
}

type View = {
	frame: ViewportFrame,
	camera: Camera,
	center: Vector3,
	distance: number,
	yaw: number,
	pitch: number,
	spin: boolean,
	dragging: boolean,
	idle: number, -- secondes depuis le dernier glissement (reprise de la rotation)
}

local SPIN_SPEED = 0.6 -- radians par seconde
local DRAG_SPEED = 0.012 -- radians par pixel
local FOV = 30

local views: { View } = {}
local looping = false

local function anchor(part: BasePart)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
end

local function hatModel(item: any): Model
	local model = Instance.new("Model")
	for i, spec in item.Parts or {} do
		local p = Instance.new("Part")
		p.Name = "Cosmetique" .. i
		if spec.shape then
			p.Shape = (Enum.PartType :: any)[spec.shape]
		end
		p.Size = spec.size
		p.Color = spec.color
		p.Material = Enum.Material.SmoothPlastic
		if spec.material and (Enum.Material :: any)[spec.material] then
			p.Material = (Enum.Material :: any)[spec.material]
		end
		p.Transparency = spec.transparency or 0
		p.CFrame = spec.offset
		anchor(p)
		p.Parent = model
	end
	return model
end

-- Arme posée dans son propre repère (pièces ancrées à leur « Offset »).
local function posed(model: Model): Model
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			local offset = part:GetAttribute("Offset")
			if typeof(offset) == "CFrame" then
				part.CFrame = offset
			end
			anchor(part)
		end
	end
	return model
end

local function paintModel(item: any, weaponId: string?, skin: string?): Model
	local id = if weaponId and Config.Weapons[weaponId] then weaponId else "Apercu"
	local material = if item.Material then (Enum.Material :: any)[item.Material] else nil
	local model = WeaponModels.build(id, Config.Weapons[id] or {}, {
		skin = if id == weaponId then skin else nil,
		paint = item.Color,
		paintMaterial = material,
		lockerPaint = true,
	})
	return posed(model)
end

-- Armurerie : l'arme d'une classe dans un skin, à la rareté du joueur, avec son
-- coloris. item = { Kind = "Arme", Weapon = id, Skin = skinId, WeaponRarity = rareté?,
-- Paint = peinture du Catalog? }
local function skinModel(item: any): Model
	local paint = item.Paint
	local model = WeaponModels.build(item.Weapon, Config.Weapons[item.Weapon] or {}, {
		skin = item.Skin,
		rarity = item.WeaponRarity,
		paint = if paint then paint.Color else nil,
		paintMaterial = if paint and paint.Material then (Enum.Material :: any)[paint.Material] else nil,
		lockerPaint = paint ~= nil,
	})
	return posed(model)
end

-- Effet d'élimination : une gerbe figée de ses éléments (confettis, sardines, frites…).
local function effectModel(item: any): Model
	local model = Instance.new("Model")
	local colors = item.Colors or { item.Color }
	local style = item.Style
	local rng = Random.new(#item.Id * 31 + 7) -- la même gerbe à chaque affichage
	for i = 1, 14 do
		local p = Instance.new("Part")
		local size = Vector3.new(0.5, 0.08, 0.35)
		local material = Enum.Material.SmoothPlastic
		if style == "Bulles" then
			p.Shape = Enum.PartType.Ball
			size = Vector3.one * rng:NextNumber(0.4, 0.9)
			material = Enum.Material.Glass
			p.Transparency = 0.35
		elseif style == "Sardines" then
			size = Vector3.new(0.3, 0.25, 1)
			material = Enum.Material.Foil
		elseif style == "Frites" then
			size = Vector3.new(0.2, 0.2, 1.1)
		elseif style == "Etoiles" or style == "Artifice" then
			size = Vector3.new(0.45, 0.45, 0.1)
			material = Enum.Material.Neon
		end
		p.Size = size
		p.Color = colors[(i - 1) % #colors + 1]
		p.Material = material
		local angle = i / 14 * math.pi * 2
		local radius = rng:NextNumber(0.6, 1.8)
		p.CFrame = CFrame.new(math.cos(angle) * radius, rng:NextNumber(-1, 1.2), math.sin(angle) * radius)
			* CFrame.Angles(rng:NextNumber(0, 6), rng:NextNumber(0, 6), rng:NextNumber(0, 6))
		anchor(p)
		p.Parent = model
	end
	return model
end

-- Traînée : un ruban en arc, aux couleurs du dégradé.
local function trailModel(item: any): Model
	local model = Instance.new("Model")
	local colors = item.Colors or { item.Color }
	local segments = 12
	for i = 1, segments do
		local t = (i - 1) / (segments - 1)
		local p = Instance.new("Part")
		p.Size = Vector3.new(0.35, 1.4 - t * 0.8, 0.5)
		local index = math.clamp(math.floor(t * (#colors - 1) + 0.5) + 1, 1, #colors)
		p.Color = colors[index]
		p.Material = Enum.Material.Neon
		p.Transparency = t * 0.6
		local angle = t * math.pi * 0.9
		p.CFrame = CFrame.new(math.cos(angle) * 2, math.sin(angle) * 0.8, math.sin(angle) * 1.4)
			* CFrame.Angles(0, -angle, 0)
		anchor(p)
		p.Parent = model
	end
	return model
end

function ItemPreview.buildModel(item: any, weaponId: string?, skin: string?): Model
	if item.Kind == "Chapeau" then
		return hatModel(item)
	elseif item.Kind == "Arme" then
		return skinModel(item)
	elseif item.Kind == "Effet" then
		return effectModel(item)
	elseif item.Kind == "Trainee" then
		return trailModel(item)
	end
	return paintModel(item, weaponId, skin)
end

local function place(view: View)
	local rot = CFrame.Angles(0, view.yaw, 0) * CFrame.Angles(-view.pitch, 0, 0)
	local eye = view.center + rot:VectorToWorldSpace(Vector3.new(0, 0, view.distance))
	view.camera.CFrame = CFrame.lookAt(eye, view.center)
end

local function startLoop()
	if looping then
		return
	end
	looping = true
	RunService.RenderStepped:Connect(function(dt)
		for i = #views, 1, -1 do
			local view = views[i]
			if not view.frame.Parent then
				table.remove(views, i)
			elseif view.spin and not view.dragging then
				view.idle += dt
				if view.idle > 1.5 then
					view.yaw += dt * SPIN_SPEED
					place(view)
				end
			end
		end
	end)
end

local function enableDrag(view: View)
	local last: Vector3? = nil
	view.frame.Active = true
	view.frame.InputBegan:Connect(function(input)
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
			view.dragging = true
			last = input.Position
		end
	end)
	local moved = UserInputService.InputChanged:Connect(function(input)
		if not view.dragging or not last then
			return
		end
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch then
			local delta = input.Position - last
			last = input.Position
			view.yaw -= delta.X * DRAG_SPEED
			view.pitch = math.clamp(view.pitch + delta.Y * DRAG_SPEED, -0.2, 1.1)
			view.idle = 0
			place(view)
		end
	end)
	local ended = UserInputService.InputEnded:Connect(function(input)
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
			view.dragging = false
			last = nil
		end
	end)
	view.frame.Destroying:Connect(function()
		moved:Disconnect()
		ended:Disconnect()
	end)
end

function ItemPreview.mount(parent: Instance, item: any, props: { [string]: any }, options: Options?): ViewportFrame
	local opts = options or {}
	local frame = Instance.new("ViewportFrame")
	frame.Name = "Apercu"
	frame.BackgroundTransparency = 1
	frame.Ambient = Color3.fromRGB(165, 160, 170)
	frame.LightColor = Color3.fromRGB(255, 250, 240)
	frame.LightDirection = Vector3.new(-0.6, -1, -0.8)
	for k, v in props do
		(frame :: any)[k] = v
	end

	local world = Instance.new("WorldModel")
	world.Parent = frame
	local model = ItemPreview.buildModel(item, opts.weaponId, opts.skin)
	model.Parent = world

	local camera = Instance.new("Camera")
	camera.FieldOfView = FOV
	camera.Parent = frame
	frame.CurrentCamera = camera

	local box, size = model:GetBoundingBox()
	local radius = math.max(size.Magnitude / 2, 0.5)
	local view: View = {
		frame = frame,
		camera = camera,
		center = box.Position,
		distance = radius / math.sin(math.rad(FOV / 2)) * 1.02,
		yaw = if item.Kind == "Chapeau" then 0.55 else 2.2,
		pitch = if item.Kind == "Chapeau" then 0.42 else 0.3,
		spin = opts.spin == true,
		dragging = false,
		idle = 2,
	}
	place(view)
	frame.Parent = parent
	if view.spin or opts.drag then
		table.insert(views, view)
		startLoop()
	end
	if opts.drag then
		enableDrag(view)
	end
	return frame
end

return ItemPreview
