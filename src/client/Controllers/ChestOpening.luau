--[[
	ChestOpening : coffres en 3D (aperçu de l'Inventaire) et animation d'ouverture
	façon Clash Royale, jouée quand le serveur envoie « ChestOpened » :
	1. le coffre tombe et rebondit ;
	2. il tremble de plus en plus fort ;
	3. le couvercle saute, un éclair de lumière et des rayons apparaissent ;
	4. l'objet gagné (pièce d'or pour les Pièces) sort du coffre en tournant ;
	5. la carte du gain monte, avec le compteur qui défile. « Super ! » ferme.
	6. en fin d'animation, la seconde image du coffre (grand ouvert) apparaît sur la carte.
	Un clic pendant l'animation la fait passer à la fin. Le contenu est déjà donné
	par le serveur : l'animation ne fait que le montrer.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Catalog = require(Shared.Catalog)
local Net = require(Shared.Net)
local ChestModels = require(Shared.ChestModels)

local ChestOpening = {}

local GOLD = Color3.fromRGB(255, 200, 40)
local GOLD_DARK = Color3.fromRGB(200, 140, 20)
local INK = Color3.fromRGB(25, 22, 30)
local WHITE = Color3.new(1, 1, 1)

-- Moments de l'animation (secondes).
local T_LAND = 0.45
local T_SHAKE = 1.35
local T_OPEN = 1.65
local T_RISE = 2.55
local T_CARD = 2.35
local T_COUNT = 0.7
local OPEN_ANGLE = math.rad(115)
local SCENE = 620 -- taille (px) de la scène 3D de l'animation
local PRIZE = 2.4 -- taille de l'objet qui sort du coffre (studs)

----------------------------------------------------------------------
-- Modèle 3D du coffre : socle, couvercle articulé (charnière à l'arrière), ferrures dorées
----------------------------------------------------------------------
export type Chest = {
	model: Model,
	size: Vector3, -- largeur, hauteur, profondeur (cadrage de la caméra)
	hinge: CFrame, -- charnière du couvercle, dans le repère du coffre
	base: { { part: BasePart, offset: CFrame } }, -- position dans le repère du coffre
	lid: { { part: BasePart, offset: CFrame } }, -- position dans le repère de la charnière
}

local MATERIALS = {
	Wood = Enum.Material.SmoothPlastic, -- rendu cartoon : couleurs à plat
	Metal = Enum.Material.SmoothPlastic,
	Neon = Enum.Material.Neon,
	SmoothPlastic = Enum.Material.SmoothPlastic,
}

-- Construit le coffre à partir de sa forme (Shared.ChestModels).
function ChestOpening.buildChest(chestId: string): Chest
	local shape = ChestModels.build(chestId)
	local model = Instance.new("Model")
	model.Name = "Coffre_" .. chestId
	local chest: Chest = {
		model = model,
		size = Vector3.new(shape.width, shape.height, shape.depth),
		hinge = shape.hinge,
		base = {},
		lid = {},
	}
	for _, piece in shape.pieces do
		local p = Instance.new("Part")
		p.Name = piece.name
		p.Anchored = true
		p.CanCollide = false
		p.CastShadow = false
		p.Shape = (Enum.PartType :: any)[piece.shape]
		p.Size = piece.size
		p.Color = piece.color
		p.Material = MATERIALS[piece.material] or Enum.Material.SmoothPlastic
		p.Reflectance = if piece.material == "Metal" then 0.12 else 0
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = model
		table.insert(if piece.group == "lid" then chest.lid else chest.base, { part = p, offset = piece.cf })
	end
	return chest
end

-- Place le coffre : rootCF = position du coffre, angle = ouverture du couvercle (radians).
function ChestOpening.pose(chest: Chest, rootCF: CFrame, angle: number)
	for _, e in chest.base do
		e.part.CFrame = rootCF * e.offset
	end
	local hinge = rootCF * chest.hinge * CFrame.Angles(-angle, 0, 0)
	for _, e in chest.lid do
		e.part.CFrame = hinge * e.offset
	end
end

local function viewport(parent: Instance, props: { [string]: any }): (ViewportFrame, Camera)
	local vp = Instance.new("ViewportFrame")
	vp.BackgroundTransparency = 1
	vp.Ambient = Color3.fromRGB(170, 170, 170)
	vp.LightColor = Color3.fromRGB(255, 245, 230)
	vp.LightDirection = Vector3.new(-1, -2, -1.5)
	for k, v in props do
		(vp :: any)[k] = v
	end
	local camera = Instance.new("Camera")
	camera.FieldOfView = 40
	camera.Parent = vp
	vp.CurrentCamera = camera
	vp.Parent = parent
	return vp, camera
end

-- Caméra qui cadre le coffre en entier (de trois quarts, un peu au-dessus).
local function frame(camera: Camera, chest: Chest, zoom: number, aimY: number?)
	local size = chest.size
	local radius = math.max(size.X, size.Y * 1.2) * zoom
	local target = Vector3.new(0, size.Y * (aimY or 0.45), 0)
	camera.CFrame = CFrame.lookAt(target + Vector3.new(radius * 0.55, radius * 0.6, radius * 1.85), target)
end

-- Aperçu fixe d'un coffre en 3D (angle = ouverture du couvercle, fermé par défaut).
function ChestOpening.mountPreview(parent: Instance, chestId: string, angle: number?): ViewportFrame
	local vp, camera = viewport(parent, { Name = "Apercu", Size = UDim2.fromScale(1, 1) })
	local chest = ChestOpening.buildChest(chestId)
	ChestOpening.pose(chest, CFrame.new(), angle or 0)
	chest.model.Parent = vp
	frame(camera, chest, if angle and angle > 0 then 1.2 else 1)
	return vp
end

-- Vignette d'un coffre : son image 2D si elle est importée, sinon l'aperçu 3D.
-- Fermé (boutique, Inventaire) : Config.Chests.Types.<Coffre>.Image.
-- Ouvert (fin de l'animation d'ouverture) : ...ImageOuvert.
function ChestOpening.mountIcon(parent: Instance, chestId: string, ouvert: boolean?): GuiObject
	local def = Config.Chests.Types[chestId]
	local image = def and (if ouvert then def.ImageOuvert else def.Image)
	if image and image ~= "" then
		local img = Instance.new("ImageLabel")
		img.Name = "Apercu"
		img.Size = UDim2.fromScale(1, 1)
		img.BackgroundTransparency = 1
		img.Image = image
		img.ScaleType = Enum.ScaleType.Fit
		img.Parent = parent
		return img
	end
	return ChestOpening.mountPreview(parent, chestId, if ouvert then math.rad(105) else nil)
end

----------------------------------------------------------------------
-- Animation d'ouverture
----------------------------------------------------------------------
local function easeOutBack(x: number): number
	local c1, c3 = 1.7, 2.7
	return 1 + c3 * (x - 1) ^ 3 + c1 * (x - 1) ^ 2
end

local function easeOutBounce(x: number): number
	local n, d = 7.5625, 2.75
	if x < 1 / d then
		return n * x * x
	elseif x < 2 / d then
		x -= 1.5 / d
		return n * x * x + 0.75
	elseif x < 2.5 / d then
		x -= 2.25 / d
		return n * x * x + 0.9375
	end
	x -= 2.625 / d
	return n * x * x + 0.984375
end

local function clamp01(x: number): number
	return math.clamp(x, 0, 1)
end

-- Texte d'un nombre avec espaces (1 000).
local function grouped(n: number): string
	local s = tostring(math.floor(n))
	local out = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return (out:gsub("^ ", ""))
end

-- Lignes du gain autres que les Pièces (plans, Sardines, XP, cosmétiques).
local function extraLines(result: { [string]: any }): { string }
	local lines = {}
	if (result.sardines or 0) > 0 then
		table.insert(lines, Catalog.describe({ sardines = result.sardines }))
	end
	if (result.passXp or 0) > 0 then
		table.insert(lines, Catalog.describe({ passXp = result.passXp }))
	end
	if (result.plans or 0) > 0 then
		table.insert(lines, Catalog.describe({ plans = result.plans }))
	end
	for _, id in result.items or {} do
		table.insert(lines, Catalog.describe({ item = id }))
	end
	return lines
end

ChestOpening.current = nil :: any -- animation en cours (tests : ChestOpening.current.step(t))

function ChestOpening.close()
	local cur = ChestOpening.current
	if cur then
		ChestOpening.current = nil
		if cur.connection then
			cur.connection:Disconnect()
		end
		cur.gui:Destroy()
	end
end

-- Joue l'animation dans playerGui (par défaut celui du joueur local).
function ChestOpening.play(chestId: string, result: { [string]: any }, playerGui: Instance?)
	ChestOpening.close()
	local def = Config.Chests.Types[chestId]
	if not def then
		return
	end
	local parent = playerGui or Players.LocalPlayer:WaitForChild("PlayerGui")
	local rarity = def.Rarity or "Commun"
	local rarityColor = Catalog.RarityColors[rarity] or WHITE
	local rank = ({ Commun = 1, PeuCommun = 1, Rare = 2, Epique = 3, Legendaire = 4 })[rarity] or 1
	local gui = Instance.new("ScreenGui")
	gui.Name = "OuvertureCoffre"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 40
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local backdrop = Instance.new("TextButton")
	backdrop.Name = "Fond"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.fromRGB(10, 8, 20)
	backdrop.BackgroundTransparency = 0.25
	backdrop.AutoButtonColor = false
	backdrop.Text = ""
	backdrop.Modal = true
	backdrop.Parent = gui

	local title = Instance.new("TextLabel")
	title.Name = "Titre"
	title.AnchorPoint = Vector2.new(0.5, 0)
	title.Position = UDim2.fromScale(0.5, 0.06)
	title.Size = UDim2.fromOffset(600, 50)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.FredokaOne
	title.TextSize = 40
	title.TextColor3 = WHITE
	title.TextStrokeTransparency = 0
	title.Text = def.Name
	title.Parent = gui

	-- Lumière derrière le coffre : disque qui grandit et rayons qui tournent.
	local center = UDim2.fromScale(0.5, 0.45)
	local glow = Instance.new("Frame")
	glow.Name = "Eclat"
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.Position = center
	glow.Size = UDim2.fromOffset(0, 0)
	glow.BackgroundColor3 = rarityColor:Lerp(WHITE, 0.45)
	glow.BackgroundTransparency = 1
	glow.BorderSizePixel = 0
	glow.Parent = gui
	local glowCorner = Instance.new("UICorner")
	glowCorner.CornerRadius = UDim.new(0.5, 0)
	glowCorner.Parent = glow
	local rays = Instance.new("Frame")
	rays.Name = "Rayons"
	rays.AnchorPoint = Vector2.new(0.5, 0.5)
	rays.Position = center
	rays.Size = UDim2.fromOffset(10, 10)
	rays.BackgroundTransparency = 1
	rays.Parent = gui
	local rayList = {}
	for i = 1, 4 + 3 * rank do
		local ray = Instance.new("Frame")
		ray.AnchorPoint = Vector2.new(0.5, 0.5)
		ray.Position = UDim2.fromScale(0.5, 0.5)
		ray.Size = UDim2.fromOffset(26, 0)
		ray.Rotation = i * 180 / (4 + 3 * rank)
		ray.BackgroundColor3 = rarityColor:Lerp(WHITE, 0.35)
		ray.BackgroundTransparency = 1
		ray.BorderSizePixel = 0
		ray.Parent = rays
		table.insert(rayList, ray)
	end

	-- Étincelles qui jaillissent à l'ouverture (plus nombreuses selon la rareté).
	local sparks = {}
	local seed = Random.new(#chestId * 7919)
	for i = 1, 4 + 6 * rank do
		local spark = Instance.new("TextLabel")
		spark.Name = "Etincelle"
		spark.AnchorPoint = Vector2.new(0.5, 0.5)
		spark.BackgroundTransparency = 1
		spark.Text = "✦"
		spark.Font = Enum.Font.GothamBold
		spark.TextSize = 18 + seed:NextInteger(0, 18)
		spark.TextColor3 = if i % 3 == 0 then WHITE else rarityColor:Lerp(WHITE, 0.3)
		spark.TextTransparency = 1
		spark.ZIndex = 3
		spark.Parent = gui
		table.insert(sparks, {
			label = spark,
			angle = seed:NextNumber(0, math.pi * 2),
			speed = seed:NextNumber(220, 420),
			delay = seed:NextNumber(0, 0.25),
		})
	end
	-- Bandeau de rareté (Épique, Légendaire).
	local banner = Instance.new("TextLabel")
	banner.Name = "Rarete"
	banner.AnchorPoint = Vector2.new(0.5, 0.5)
	banner.Position = UDim2.fromScale(0.5, 0.17)
	banner.Size = UDim2.fromOffset(520, 60)
	banner.BackgroundTransparency = 1
	banner.Font = Enum.Font.FredokaOne
	banner.TextSize = 52
	banner.TextColor3 = rarityColor
	banner.TextStrokeTransparency = 0
	banner.Text = ({ Epique = "ÉPIQUE !", Legendaire = "LÉGENDAIRE !" })[rarity] or ""
	banner.TextTransparency = 1
	banner.TextStrokeTransparency = 1
	banner.ZIndex = 4
	banner.Parent = gui

	local vp, camera = viewport(gui, {
		Name = "Scene",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = center,
		Size = UDim2.fromOffset(SCENE, SCENE),
	})
	local chest = ChestOpening.buildChest(chestId)
	chest.model.Parent = vp
	-- Cadrage large et visé plus haut : le coffre en bas, l'objet gagné au-dessus.
	frame(camera, chest, 1.45, 0.8)
	local top = chest.size.Y * 0.75 -- hauteur d'où sort le gain
	-- L'objet qui sort : une pièce d'or (Pièces) ou une étoile dorée (autre gain).
	local coins = result.coins or 0
	local prize = Instance.new("Part")
	prize.Name = "Gain"
	prize.Anchored = true
	prize.CanCollide = false
	prize.Shape = if coins > 0 then Enum.PartType.Cylinder else Enum.PartType.Ball
	prize.Size = if coins > 0 then Vector3.new(0.35, PRIZE, PRIZE) else Vector3.new(1, 1, 1) * PRIZE * 0.8
	prize.Color = GOLD
	prize.Material = Enum.Material.SmoothPlastic
	prize.Transparency = 1
	prize.Parent = vp
	local rim = Instance.new("Part")
	rim.Name = "Lisere"
	rim.Anchored = true
	rim.CanCollide = false
	rim.Shape = Enum.PartType.Cylinder
	rim.Size = Vector3.new(0.4, PRIZE * 0.72, PRIZE * 0.72)
	rim.Color = GOLD_DARK
	rim.Transparency = 1
	rim.Parent = vp

	-- Carte du gain (monte depuis le bas).
	local cardFrame = Instance.new("Frame")
	cardFrame.Name = "Carte"
	cardFrame.AnchorPoint = Vector2.new(0.5, 0)
	cardFrame.Position = UDim2.new(0.5, 0, 1, 20)
	cardFrame.Size = UDim2.fromOffset(500, 150)
	cardFrame.BackgroundColor3 = Color3.fromRGB(250, 244, 230)
	cardFrame.Parent = gui
	local cardCorner = Instance.new("UICorner")
	cardCorner.CornerRadius = UDim.new(0, 14)
	cardCorner.Parent = cardFrame
	local cardStroke = Instance.new("UIStroke")
	cardStroke.Thickness = 3
	cardStroke.Color = rarityColor:Lerp(INK, 0.25)
	cardStroke.Thickness = 2 + rank
	cardStroke.Parent = cardFrame
	local amountLabel = Instance.new("TextLabel")
	amountLabel.Name = "Montant"
	amountLabel.Position = UDim2.fromOffset(140, 8)
	amountLabel.Size = UDim2.new(1, -150, 0, 50)
	amountLabel.BackgroundTransparency = 1
	amountLabel.Font = Enum.Font.FredokaOne
	amountLabel.TextSize = 42
	amountLabel.TextColor3 = INK
	amountLabel.Text = if coins > 0 then "+0 💰" else ""
	amountLabel.Parent = cardFrame
	local lines = extraLines(result)
	local rarityLine = Instance.new("TextLabel")
	rarityLine.Name = "RareteGain"
	rarityLine.AnchorPoint = Vector2.new(0.5, 0.5)
	rarityLine.Position = UDim2.fromScale(0.5, 0)
	rarityLine.Size = UDim2.fromOffset(160, 26)
	rarityLine.BackgroundColor3 = rarityColor
	rarityLine.Font = Enum.Font.FredokaOne
	rarityLine.TextSize = 18
	rarityLine.TextColor3 = WHITE
	rarityLine.TextStrokeTransparency = 0.3
	rarityLine.Text = Catalog.RarityNames[rarity] or rarity
	rarityLine.Parent = cardFrame
	local rarityCorner = Instance.new("UICorner")
	rarityCorner.CornerRadius = UDim.new(0, 8)
	rarityCorner.Parent = rarityLine
	local extra = Instance.new("TextLabel")
	extra.Name = "Autres"
	extra.Position = UDim2.fromOffset(140, if coins > 0 then 58 else 14)
	extra.Size = UDim2.new(1, -150, 0, 36)
	extra.BackgroundTransparency = 1
	extra.Font = Enum.Font.GothamBold
	extra.TextSize = 18
	extra.TextWrapped = true
	extra.TextColor3 = INK
	extra.Text = table.concat(lines, " · ")
	extra.Parent = cardFrame
	local ok = Instance.new("TextButton")
	ok.Name = "Super"
	ok.AnchorPoint = Vector2.new(0.5, 1)
	ok.Position = UDim2.new(0.5, 65, 1, -10)
	ok.Size = UDim2.fromOffset(170, 42)
	ok.BackgroundColor3 = Color3.fromRGB(120, 220, 110)
	ok.Font = Enum.Font.FredokaOne
	ok.TextSize = 24
	ok.TextColor3 = INK
	ok.Text = "Super !"
	ok.Parent = cardFrame
	local okCorner = Instance.new("UICorner")
	okCorner.CornerRadius = UDim.new(0, 10)
	okCorner.Parent = ok
	local okStroke = Instance.new("UIStroke")
	okStroke.Thickness = 2
	okStroke.Color = INK
	okStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	okStroke.Parent = ok

	-- Seconde image : le coffre grand ouvert, qui apparaît sur la carte en fin d'animation
	-- (image 2D ImageOuvert si elle est importée, sinon aperçu 3D couvercle levé).
	local openHolder = Instance.new("Frame")
	openHolder.Name = "CoffreOuvert"
	openHolder.AnchorPoint = Vector2.new(0.5, 0.5)
	openHolder.Position = UDim2.fromOffset(72, 75)
	openHolder.Size = UDim2.fromOffset(140, 140)
	openHolder.BackgroundTransparency = 1
	openHolder.Visible = false
	openHolder.Parent = cardFrame
	local openScale = Instance.new("UIScale")
	openScale.Parent = openHolder
	ChestOpening.mountIcon(openHolder, chestId, true)

	local endTime = T_RISE + T_COUNT
	local cur: any = { gui = gui, t = 0 }

	-- Pose de toute la scène à l'instant t (secondes depuis le début).
	function cur.step(t: number)
		cur.t = t
		-- 1. Chute avec rebond
		local fall = easeOutBounce(clamp01(t / T_LAND))
		local y = (1 - fall) * 9
		-- 2. Tremblement qui grandit, 3. petit saut à l'ouverture
		local wobble = 0
		if t > T_LAND and t < T_OPEN then
			local k = clamp01((t - T_LAND) / (T_SHAKE - T_LAND))
			wobble = math.sin(t * 38) * math.rad(3 + 9 * k)
		end
		local hop = 0
		if t >= T_SHAKE and t < T_OPEN + 0.25 then
			hop = math.sin(clamp01((t - T_SHAKE) / (T_OPEN + 0.25 - T_SHAKE)) * math.pi) * 0.6
		end
		local squash = if t > T_SHAKE and t < T_OPEN then 1 - 0.08 * math.sin((t - T_SHAKE) * 20) else 1
		local root = CFrame.new(0, y + hop, 0) * CFrame.Angles(0, math.rad(-18), wobble)
		local angle = OPEN_ANGLE * easeOutBack(clamp01((t - T_SHAKE) / (T_OPEN - T_SHAKE)))
		if t < T_SHAKE then
			angle = 0
		end
		ChestOpening.pose(chest, root, angle)
		vp.Size = UDim2.fromOffset(SCENE, SCENE * squash)
		-- Les coffres les plus rares secouent l'écran à l'ouverture.
		local quake = if rank >= 3 and t > T_SHAKE and t < T_OPEN + 0.3 then (rank - 2) * 6 else 0
		vp.Position = center + UDim2.fromOffset(math.sin(t * 61) * quake, math.cos(t * 47) * quake)
		-- Étincelles
		for _, sp in sparks do
			local life = t - T_OPEN + 0.1 - sp.delay
			if life > 0 and life < 1.1 then
				local dist = sp.speed * life * (1 - life * 0.35)
				sp.label.Position = center + UDim2.fromOffset(math.cos(sp.angle) * dist, math.sin(sp.angle) * dist - 40)
				sp.label.TextTransparency = clamp01((life - 0.6) / 0.5)
				sp.label.Rotation = life * 220
			else
				sp.label.TextTransparency = 1
			end
		end
		-- Bandeau de rareté qui grossit
		local pop = clamp01((t - T_OPEN) / 0.3)
		banner.TextTransparency = if pop > 0 then 0 else 1
		banner.TextStrokeTransparency = if pop > 0 then 0 else 1
		banner.TextSize = 52 * (0.4 + 0.6 * easeOutBack(pop))
		-- Lumière : éclair à l'ouverture, puis halo qui reste
		local burst = clamp01((t - T_SHAKE) / 0.35)
		glow.Size = UDim2.fromOffset(520 * burst, 520 * burst)
		glow.BackgroundTransparency = if t < T_SHAKE then 1 else 0.35 + 0.35 * clamp01((t - T_OPEN) / 0.6)
		rays.Rotation = t * 25
		for _, ray in rayList do
			ray.Size = UDim2.fromOffset(26, 640 * burst)
			ray.BackgroundTransparency = if t < T_SHAKE then 1 else 0.65
		end
		-- 4. L'objet sort du coffre en tournant
		local rise = clamp01((t - T_OPEN + 0.15) / (T_RISE - T_OPEN))
		local visible = t > T_OPEN - 0.15
		local py = top * 0.6 + (chest.size.Y * 1.3 - top * 0.6) * easeOutBack(rise)
		local spin = t * 6
		local prizeCF = CFrame.new(0, py, 0.4) * CFrame.Angles(0, spin, 0)
		if coins > 0 then
			prizeCF *= CFrame.Angles(0, math.rad(90), 0) -- face plate vers la caméra au départ
		end
		local scale = 0.4 + 0.6 * rise
		prize.Size = if coins > 0
			then Vector3.new(0.35, PRIZE * scale, PRIZE * scale)
			else Vector3.new(1, 1, 1) * PRIZE * 0.8 * scale
		prize.CFrame = prizeCF
		prize.Transparency = if visible then 0 else 1
		rim.CFrame = prizeCF
		rim.Size = Vector3.new(0.4, PRIZE * 0.72 * scale, PRIZE * 0.72 * scale)
		rim.Transparency = if visible and coins > 0 then 0 else 1
		-- 5. Carte du gain et compteur
		local slide = clamp01((t - T_CARD) / 0.35)
		cardFrame.Position = UDim2.new(0.5, 0, 1, 20 - (190 * easeOutBack(slide)))
		if coins > 0 then
			local shown = coins * clamp01((t - T_CARD) / T_COUNT)
			amountLabel.Text = "+" .. grouped(shown) .. " 💰"
		end
		-- 6. Le coffre ouvert apparaît sur la carte (petit rebond)
		local openPop = clamp01((t - (endTime - 0.3)) / 0.3)
		openHolder.Visible = openPop > 0
		openScale.Scale = 0.3 + 0.7 * easeOutBack(openPop)
		openHolder.Rotation = (1 - openPop) * -12
	end

	-- Clic pendant l'animation : directement à la fin ; après : fermer.
	local function skipOrClose()
		if cur.t < endTime then
			cur.skip = true
		else
			ChestOpening.close()
		end
	end
	-- (pcall : les tests Lune construisent la scène sans événements d'interface)
	pcall(function()
		backdrop.MouseButton1Click:Connect(skipOrClose)
		ok.MouseButton1Click:Connect(ChestOpening.close)
	end)

	cur.step(0)
	gui.Parent = parent
	ChestOpening.current = cur
	local started = os.clock()
	cur.connection = RunService.RenderStepped:Connect(function()
		if ChestOpening.current ~= cur then
			return
		end
		local t = if cur.skip then math.max(endTime, os.clock() - started) else os.clock() - started
		if cur.skip and cur.t < endTime then
			started = os.clock() - endTime
		end
		cur.step(t)
	end)
end

function ChestOpening.init()
	Net.get("ChestOpened").OnClientEvent:Connect(function(chestId: string, result: any)
		if typeof(chestId) == "string" and typeof(result) == "table" then
			ChestOpening.play(chestId, result)
		end
	end)
end

return ChestOpening
