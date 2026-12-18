--[[
	MapBuilder : construit en code la carte Port-Frites en greybox, et le lobby
	« Place du Port ». Tout est en blocs simples, sans asset, pour pouvoir
	régler la géométrie avant la passe artistique.

	Repère : le sol est à Y = 0. Base rouge à l'ouest (X négatif), base bleue à
	l'est (X positif). Nord = Z négatif (les quais), sud = Z positif (les toits).
	La carte est symétrique par rapport à X = 0 : les fonctions reçoivent `s`
	(-1 pour l'ouest, +1 pour l'est) et multiplient leurs X par `s`.
]]

local Lighting = game:GetService("Lighting")

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)
local Props = require(script.Parent.Props)
local Dressing = require(script.Parent.Dressing)
local Sol = require(script.Parent.Sol)

-- Hauteur des bâtiments (maisons, entrepôts, immeubles, cabanes…) par rapport aux
-- blocs d'origine : à 1, une porte de maison importée était plus petite que le
-- personnage (~5,5 studs). Les toits accessibles, échelles et passerelles suivent.
local HB = 1.5

-- Bassins du quai de Port-Frites : le quai commence à QUAI_Z (vers la mer, Z
-- négatif). La coque des bateaux plonge de BASSIN_COQUE studs dans l'eau ; marge
-- d'eau autour des bateaux et profondeur du fond (on en ressort en sautant).
local QUAI_Z = -60
local BASSIN_COQUE = 3
local BASSIN_MARGE = 3
local BASSIN_PROF = 4

local MapBuilder = {}

local C = {
	Sand = Color3.fromRGB(222, 196, 150),
	Brick = Color3.fromRGB(176, 98, 74),
	Wood = Color3.fromRGB(196, 158, 110),
	BlueGray = Color3.fromRGB(116, 132, 148),
	Olive = Color3.fromRGB(128, 136, 88),
	Stone = Color3.fromRGB(150, 145, 135),
	DarkWood = Color3.fromRGB(120, 88, 60),
	Water = Color3.fromRGB(60, 120, 160),
	Rouge = Color3.fromRGB(226, 72, 52),
	Bleu = Color3.fromRGB(70, 160, 235),
	Yellow = Color3.fromRGB(255, 214, 40),
	White = Color3.fromRGB(245, 240, 230),
}

local currentParent: Instance = workspace

local function part(name: string, size: Vector3, cframe: CFrame, color: Color3, opts: { [string]: any }?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cframe
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if opts then
		for key, value in opts do
			(p :: any)[key] = value
		end
	end
	p.Parent = currentParent
	return p
end

local function box(name: string, size: Vector3, pos: Vector3, color: Color3, opts: { [string]: any }?): Part
	return part(name, size, CFrame.new(pos), color, opts)
end

-- Bloc posé au sol : `pos` donne le centre au sol (Y = bas du bloc).
local function block(name: string, size: Vector3, x: number, z: number, color: Color3, y: number?): Part
	return box(name, size, Vector3.new(x, (y or 0) + size.Y / 2, z), color)
end

local function decor(name: string, size: Vector3, cframe: CFrame, color: Color3, shape: Enum.PartType?): Part
	local p =
		part(name, size, cframe, color, { CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
	if shape then
		p.Shape = shape
	end
	return p
end

local function cylinder(
	name: string,
	height: number,
	diameter: number,
	pos: Vector3,
	color: Color3,
	collide: boolean?
): Part
	-- Les cylindres Roblox ont leur axe sur X : on les redresse.
	local p =
		part(name, Vector3.new(height, diameter, diameter), CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90)), color)
	p.Shape = Enum.PartType.Cylinder
	if collide == false then
		p.CanCollide = false
		p.CanQuery = false
	end
	return p
end

local function sign(text: string, adornee: BasePart, offset: Vector3, color: Color3?, size: number?)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Sign"
	gui.Size = UDim2.fromScale(size or 14, (size or 14) * 0.3)
	gui.StudsOffsetWorldSpace = offset
	gui.LightInfluence = 0
	gui.MaxDistance = 400
	gui.Adornee = adornee
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextScaled = true
	label.Font = Enum.Font.FredokaOne
	label.TextColor3 = color or C.White
	label.TextStrokeTransparency = 0
	label.Parent = gui
	gui.Parent = adornee
end

local function truss(height: number, x: number, z: number, faceYaw: number?)
	local t = Instance.new("TrussPart")
	t.Name = "Echelle"
	t.Anchored = true
	t.Size = Vector3.new(2, height, 2)
	t.CFrame = CFrame.new(x, height / 2, z) * CFrame.Angles(0, faceYaw or 0, 0)
	t.Color = C.DarkWood
	t.Parent = currentParent
	return t
end

local function trampoline(x: number, z: number, y: number?)
	local base = y or 0
	local pad = part(
		"Trampoline",
		Vector3.new(0.6, 7, 7),
		CFrame.new(x, base + 0.8, z) * CFrame.Angles(0, 0, math.rad(90)),
		Color3.fromRGB(80, 230, 120),
		{
			Material = Enum.Material.Neon,
		}
	)
	pad.Shape = Enum.PartType.Cylinder
	pad:SetAttribute("Trampoline", true)
	cylinder("PiedTrampoline", 0.6, 7.6, Vector3.new(x, base + 0.3, z), C.DarkWood)
	return pad
end

local function crates(x: number, z: number, count: number, seed: number)
	local rng = Random.new(seed)
	for i = 1, count do
		local size = if rng:NextNumber() < 0.5 then 4 else 8
		local cx = x + rng:NextNumber(-6, 6)
		local cz = z + rng:NextNumber(-6, 6)
		local stackY = if i > 2 and rng:NextNumber() < 0.4 then 8 else 0
		-- Caisse en deux matériaux (bois + renforts métal), texturables séparément.
		Props.crate(currentParent, CFrame.new(cx, stackY, cz), size, if i % 2 == 0 then C.Wood else C.DarkWood)
	end
end

----------------------------------------------------------------------
-- Bases (salles d'apparition protégées, trois sorties)
----------------------------------------------------------------------
local function buildBase(s: number, team: string, label: string): { CFrame }
	local folder = Instance.new("Folder")
	folder.Name = "Base" .. team
	folder.Parent = currentParent
	local previous = currentParent
	currentParent = folder

	local teamColor = C[team]
	local wallColor = if team == "Rouge" then C.Brick else C.BlueGray
	local H = 22
	-- Mur du fond
	box("MurFond", Vector3.new(2, H, 64), Vector3.new(161 * s, H / 2, 0), wallColor)
	-- Façade vers le centre avec une grande porte
	box("Facade", Vector3.new(2, H, 25), Vector3.new(130 * s, H / 2, -18.5), wallColor)
	box("Facade", Vector3.new(2, H, 25), Vector3.new(130 * s, H / 2, 18.5), wallColor)
	local lintel = box("Linteau", Vector3.new(2, H - 12, 12), Vector3.new(130 * s, 12 + (H - 12) / 2, 0), wallColor)
	sign(label, lintel, Vector3.new(0, 4, 0), teamColor, 30)
	-- Murs nord et sud avec une porte chacun
	for _, z in { -31, 31 } do
		box("MurCote", Vector3.new(10, H, 2), Vector3.new(135 * s, H / 2, z), wallColor)
		box("MurCote", Vector3.new(14, H, 2), Vector3.new(155 * s, H / 2, z), wallColor)
		box("Linteau", Vector3.new(8, H - 12, 2), Vector3.new(144 * s, 12 + (H - 12) / 2, z), wallColor)
	end
	box("Toit", Vector3.new(34, 1.5, 64), Vector3.new(146 * s, H + 0.75, 0), C.DarkWood)
	box("SolEquipe", Vector3.new(28, 0.2, 60), Vector3.new(146 * s, 0.1, 0), teamColor:Lerp(C.Sand, 0.5))

	-- Décor : conserverie (rouge) ou chantier naval (bleu), même encombrement.
	if team == "Rouge" then
		for _, z in { -24, 24 } do
			cylinder("CuveSardines", 10, 6, Vector3.new(156 * s, 5, z), C.Stone)
		end
		decor("PancarteSardine", Vector3.new(0.5, 4, 12), CFrame.new(161.5 * s, 16, 0), C.Yellow)
	else
		for _, z in { -24, 24 } do
			box("CoqueBateau", Vector3.new(5, 6, 9), Vector3.new(156 * s, 3, z), C.Wood)
		end
		decor("Echafaudage", Vector3.new(1, 14, 1), CFrame.new(150 * s, 7, -12), C.DarkWood)
		decor("Echafaudage", Vector3.new(1, 14, 1), CFrame.new(150 * s, 7, 12), C.DarkWood)
	end
	-- Grue devant la base
	box("PiedGrue", Vector3.new(3, 30, 3), Vector3.new(124 * s, 15, -52), C.Yellow)
	decor("BrasGrue", Vector3.new(30, 2, 2), CFrame.new(112 * s, 29, -52), C.Yellow)
	decor("Cable", Vector3.new(0.3, 12, 0.3), CFrame.new(100 * s, 23, -52), C.DarkWood)
	decor("CaisseSuspendue", Vector3.new(5, 4, 5), CFrame.new(100 * s, 15, -52), C.Wood)
	crates(122 * s, 14, 4, if s < 0 then 11 else 12)

	currentParent = previous

	local spawns = {}
	for _, z in { -14, 0, 14 } do
		local pos = Vector3.new(152 * s, 0, z)
		table.insert(spawns, CFrame.lookAt(pos, pos + Vector3.new(-s, 0, 0)))
	end
	return spawns
end

----------------------------------------------------------------------
-- Zones A et C : manège / chamboule-tout près de chaque base
----------------------------------------------------------------------
local function buildCarousel(x: number, z: number, stripe: Color3)
	cylinder("PlateauManege", 1.2, 18, Vector3.new(x, 0.6, z), C.Wood)
	cylinder("MatManege", 13, 1.6, Vector3.new(x, 6.5, z), C.White)
	cylinder("ToitManege", 1, 22, Vector3.new(x, 13.5, z), stripe, false)
	decor("Pointe", Vector3.new(3, 3, 3), CFrame.new(x, 15, z), C.Yellow, Enum.PartType.Ball)
	for i = 0, 5 do
		local angle = i * math.pi / 3
		local hx = x + math.cos(angle) * 6
		local hz = z + math.sin(angle) * 6
		box("ChevalDeBois", Vector3.new(1.2, 2.5, 3.5), Vector3.new(hx, 3, hz), C.White)
		decor("BarreCheval", Vector3.new(0.3, 9, 0.3), CFrame.new(hx, 7.5, hz), C.Yellow)
	end
end

local function buildCoconutShy(x: number, z: number, stripe: Color3)
	block("Comptoir", Vector3.new(4, 4, 16), x, z, C.Wood)
	block("FondStand", Vector3.new(1, 10, 16), x + 7, z, stripe)
	decor(
		"AuventStand",
		Vector3.new(9, 0.5, 18),
		CFrame.new(x + 3, 10.5, z) * CFrame.Angles(0, 0, math.rad(-10)),
		C.White
	)
	for i = -2, 2 do
		decor(
			"Boite",
			Vector3.new(1, 1.5, 1),
			CFrame.new(x + 3, 4.8, z + i * 2.5),
			Color3.fromHSV((i + 3) / 6, 0.6, 0.9)
		)
	end
	block("Comptoir", Vector3.new(16, 4, 4), x - 4, z - 10, C.Wood)
	block("Comptoir", Vector3.new(16, 4, 4), x - 4, z + 10, C.Wood)
end

----------------------------------------------------------------------
-- Zone B : la grande roue tombée sur la place
----------------------------------------------------------------------
local function buildFerrisWheel()
	local radius = 21
	local segments = 20
	local tilt = CFrame.Angles(math.rad(10), 0, 0)
	for i = 0, segments - 1 do
		-- On laisse quatre ouvertures pour entrer dans la zone.
		if i % 5 ~= 2 then
			local angle = (i + 0.5) / segments * math.pi * 2
			local offset = Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
			local cf = CFrame.new(0, 1.8, 0) * tilt * CFrame.new(offset) * CFrame.Angles(0, -angle, 0)
			part("RoueSegment", Vector3.new(1.6, 3, 2 * math.pi * radius / segments + 0.4), cf, C.White)
		end
	end
	for i = 0, 5 do
		local angle = i / 6 * math.pi * 2 + 0.3
		local pos = CFrame.new(0, 1.8, 0)
			* tilt
			* CFrame.new(math.cos(angle) * (radius + 3), 1.5, math.sin(angle) * (radius + 3))
		part("Nacelle", Vector3.new(4.5, 4.5, 4.5), pos, Color3.fromHSV(i / 6, 0.55, 0.95))
	end
	cylinder("Moyeu", 4, 5, Vector3.new(0, 2, 0), C.Stone)
	for i = 0, 3 do
		local angle = i / 4 * math.pi
		decor(
			"Rayon",
			Vector3.new(0.6, 0.6, radius * 2),
			CFrame.new(0, 2, 0) * tilt * CFrame.Angles(0, angle, 0),
			C.White
		)
	end
end

----------------------------------------------------------------------
-- Tyrolienne au-dessus de la place : d'un toit de la rangée sud à l'autre
----------------------------------------------------------------------
local function buildZipline()
	local folder = Instance.new("Folder")
	folder.Name = "Tyroliennes"
	folder.Parent = currentParent
	local previous = currentParent
	currentParent = folder

	local roofY = 14 * HB -- toits des maisons de la rangée sud (X = ±70, Z = 44)
	local topY = roofY + 12
	local z = 44
	local ends = {}
	for _, s in { -1, 1 } do
		box("PoteauTyrolienne", Vector3.new(1.5, 12, 1.5), Vector3.new(66 * s, roofY + 6, z - 3), C.DarkWood)
		box("PoteauTyrolienne", Vector3.new(1.5, 12, 1.5), Vector3.new(66 * s, roofY + 6, z + 3), C.DarkWood)
		decor("Traverse", Vector3.new(1, 1, 7.5), CFrame.new(66 * s, topY, z), C.DarkWood)
		local grab = decor(
			"Poignee",
			Vector3.new(1.6, 1.6, 1.6),
			CFrame.new(62 * s, roofY + 3.5, z),
			C.Yellow,
			Enum.PartType.Ball
		)
		grab.Material = Enum.Material.Neon
		sign("Tyrolienne", grab, Vector3.new(0, 3, 0), C.Yellow, 7)
		table.insert(ends, Vector3.new(64 * s, topY - 0.5, z))
	end
	local a, b = ends[1], ends[2]
	local rope = decor("Corde", Vector3.new(0.25, 0.25, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), C.DarkWood)
	rope:SetAttribute("Zipline", true)
	rope:SetAttribute("EndA", a)
	rope:SetAttribute("EndB", b)
	-- Zones où l'on attrape la tyrolienne (près des poignées, sur les toits)
	rope:SetAttribute("GrabA", Vector3.new(-62, roofY + 3, z))
	rope:SetAttribute("GrabB", Vector3.new(62, roofY + 3, z))

	currentParent = previous
end

----------------------------------------------------------------------
-- Moitié de carte (miroir) : rangées de bâtiments, marché, quais, toits
----------------------------------------------------------------------
local function buildHalf(s: number)
	local seed = if s < 0 then 100 else 200
	-- Rangée nord (sépare les quais du marché)
	block("Entrepot", Vector3.new(20, 14 * HB, 12), 112 * s, -44, C.Brick)
	block("Entrepot", Vector3.new(24, 14 * HB, 12), 70 * s, -44, C.Wood)
	Props.kiosk(currentParent, CFrame.new(34 * s, 0, -44) * CFrame.Angles(0, math.pi, 0))
	-- Rangée sud (toits accessibles par échelles)
	block("Maison", Vector3.new(20, 14 * HB, 12), 112 * s, 44, C.BlueGray)
	block("Maison", Vector3.new(24, 14 * HB, 12), 70 * s, 44, C.Brick)
	truss(14 * HB, 112 * s + 11 * s, 44)
	truss(14 * HB, 70 * s, 51)

	-- Marché (couloir central) : étals serrés
	for _, z in { -16, 16 } do
		block("Etal", Vector3.new(10, 6, 8), 62 * s, z, C.Wood)
		decor("Auvent", Vector3.new(9, 0.4, 7), CFrame.new(62 * s, 7.5, z) * CFrame.Angles(math.rad(8), 0, 0), C.White)
	end
	block("Etal", Vector3.new(8, 6, 10), 118 * s, -16, C.Wood)
	crates(50 * s, 22, 3, seed + 1)
	crates(50 * s, -22, 3, seed + 2)
	-- Petits toits autour de la place centrale
	block("Cabane", Vector3.new(12, 10 * HB, 10), 38 * s, -22, C.Olive)
	block("Cabane", Vector3.new(12, 10 * HB, 10), 38 * s, 22, C.Wood)
	truss(10 * HB, 38 * s + 7 * s, -22)
	truss(10 * HB, 38 * s + 7 * s, 22)

	-- Quais (couloir nord) : long et ouvert, des bateaux comme couvertures
	-- Les bateaux flottent dans des bassins creusés dans le quai (BASSINS) : la coque
	-- plonge de BASSIN_COQUE studs, le pont reste à la même hauteur (couverture).
	block("Bateau", Vector3.new(26, 6 + BASSIN_COQUE, 10), 64 * s, -76, C.BlueGray, -BASSIN_COQUE)
	block("Cabine", Vector3.new(8, 5, 7), 68 * s, -76, C.White, 6)
	block("Bateau", Vector3.new(18, 5 + BASSIN_COQUE, 8), 108 * s, -88, C.Olive, -BASSIN_COQUE)
	crates(92 * s, -64, 3, seed + 3)
	block("Bitte", Vector3.new(2, 3, 2), 40 * s, -96, C.Stone)
	block("Bitte", Vector3.new(2, 3, 2), 86 * s, -96, C.Stone)
	block("ToilettesPortables", Vector3.new(4, 8, 4), 126 * s, -64, C.Bleu:Lerp(C.White, 0.3))

	-- Toits et passerelles (couloir sud) : vertical
	block("Immeuble", Vector3.new(24, 18 * HB, 26), 115 * s, 80, C.Brick)
	block("Immeuble", Vector3.new(22, 18 * HB, 20), 65 * s, 75, C.BlueGray)
	box("Passerelle", Vector3.new(27, 1, 6), Vector3.new(89.5 * s, 18 * HB - 0.5, 78), C.DarkWood)
	box("Passerelle", Vector3.new(41, 1, 6), Vector3.new(33.5 * s, 20 * HB - 0.5, 82), C.DarkWood)
	truss(18 * HB, 115 * s, 66)
	truss(18 * HB, 65 * s, 64)
	trampoline(90 * s, 60)
	trampoline(40 * s, 64)
	crates(88 * s, 96, 3, seed + 4)
end

----------------------------------------------------------------------
-- Construction de la carte
----------------------------------------------------------------------
-- Détruit la carte en place et prépare un modèle « Map » vide.
local function prepareMap(): Model
	local existing = workspace:FindFirstChild("Map")
	if existing then
		existing:Destroy()
	end
	-- Le gabarit Baseplate de Studio boucherait la mer et ferait apparaître au centre.
	for _, name in { "Baseplate", "SpawnLocation" } do
		local leftover = workspace:FindFirstChild(name)
		if leftover and leftover:IsA("BasePart") then
			leftover:Destroy()
		end
	end
	local map = Instance.new("Model")
	map.Name = "Map"
	map.Parent = workspace
	currentParent = map
	return map
end

-- Disques des zones de capture (dossier Map.Zones, lu par le HUD).
local function makeZones(map: Model, defs: { { id: string, position: Vector3 } })
	local zonesFolder = Instance.new("Folder")
	zonesFolder.Name = "Zones"
	zonesFolder.Parent = map
	local zones = {}
	for _, def in defs do
		local pos = def.position
		local disc = part(
			def.id,
			Vector3.new(0.3, 28, 28),
			CFrame.new(pos.X, pos.Y + 0.2, pos.Z) * CFrame.Angles(0, 0, math.rad(90)),
			C.White,
			{
				CanCollide = false,
				CanQuery = false,
				CanTouch = false,
				Material = Enum.Material.Neon,
				Transparency = 0.55,
			}
		)
		disc.Shape = Enum.PartType.Cylinder
		disc.Parent = zonesFolder
		disc:SetAttribute("Owner", "")
		disc:SetAttribute("Progress", 0)
		disc:SetAttribute("Contested", false)
		local pole = decor(
			"Pancarte" .. def.id,
			Vector3.new(0.6, 10, 0.6),
			CFrame.new(pos.X + 9, pos.Y + 5, pos.Z - 9),
			C.DarkWood
		)
		pole.Parent = disc
		sign("Chantier " .. def.id, pole, Vector3.new(0, 7, 0), C.Yellow, 10)
		table.insert(zones, { id = def.id, position = pos, part = disc })
	end
	return zones
end

----------------------------------------------------------------------
-- Quai de Port-Frites : plancher en bois percé de bassins pour les bateaux
----------------------------------------------------------------------
-- Rectangles (minX, maxX, minZ, maxZ) des bassins : le bateau + une marge d'eau.
local function quayBasins(): { { number } }
	local basins = {}
	local function add(x: number, z: number, sx: number, sz: number)
		local m = BASSIN_MARGE
		table.insert(basins, { x - sx / 2 - m, x + sx / 2 + m, z - sz / 2 - m, z + sz / 2 + m })
	end
	for _, s in { -1, 1 } do
		add(64 * s, -76, 26, 10)
		add(108 * s, -88, 18, 8)
	end
	add(0, -80, 30, 10)
	return basins
end

local function buildQuay()
	local basins = quayBasins()
	local x0, x1, z0, z1 = -170, 170, -100, QUAI_Z
	-- Découpe en grille aux bords des bassins, puis on garde les cases hors bassin
	-- (fusionnées le long de X pour limiter le nombre de pièces).
	local xs, zs = { x0, x1 }, { z0, z1 }
	for _, b in basins do
		table.insert(xs, b[1])
		table.insert(xs, b[2])
		table.insert(zs, b[3])
		table.insert(zs, b[4])
	end
	table.sort(xs)
	table.sort(zs)
	local function inBasin(x: number, z: number): boolean
		for _, b in basins do
			if x > b[1] and x < b[2] and z > b[3] and z < b[4] then
				return true
			end
		end
		return false
	end
	local planks = { Material = Enum.Material.WoodPlanks }
	for j = 1, #zs - 1 do
		local za, zb = zs[j], zs[j + 1]
		if zb - za < 0.01 then
			continue
		end
		local runStart: number? = nil
		for i = 1, #xs do
			local xa, xb = xs[i], xs[i + 1]
			local solid = xb ~= nil and xb - xa > 0.01 and not inBasin((xa + xb) / 2, (za + zb) / 2)
			local empty = xb ~= nil and xb - xa <= 0.01
			if solid and not runStart then
				runStart = xa
			elseif not solid and not empty and runStart then
				local w = xa - runStart
				box(
					"Quai",
					Vector3.new(w, 4, zb - za),
					Vector3.new(runStart + w / 2, -2, (za + zb) / 2),
					C.DarkWood,
					planks
				)
				runStart = nil
			end
		end
	end
	for _, b in basins do
		local w, d = b[2] - b[1], b[4] - b[3]
		local cx, cz = (b[1] + b[2]) / 2, (b[3] + b[4]) / 2
		box("FondBassin", Vector3.new(w, 1, d), Vector3.new(cx, -BASSIN_PROF - 0.5, cz), C.Stone)
		box("EauBassin", Vector3.new(w, 0.4, d), Vector3.new(cx, -1.4, cz), C.Water, {
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			Transparency = 0.2,
		})
	end
end

function MapBuilder.buildMap()
	local map = prepareMap()

	-- Sol, quai et mer. Le quai (Z < QUAI_Z) est un plancher en bois percé de
	-- bassins où flottent les bateaux.
	box("Sol", Vector3.new(340, 4, 110 - QUAI_Z), Vector3.new(0, -2, (110 + QUAI_Z) / 2), C.Sand)
	buildQuay()
	box("MurDuQuai", Vector3.new(340, 14, 2), Vector3.new(0, -7, -101), C.Stone)
	box("Mer", Vector3.new(420, 1, 80), Vector3.new(0, -14.5, -140), C.Water, {
		CanCollide = false,
		CanQuery = false,
		Transparency = 0.15,
	})
	box("Rambarde", Vector3.new(340, 0.4, 0.4), Vector3.new(0, 2.2, -99.6), C.DarkWood)
	for x = -160, 160, 16 do
		box("PoteauRambarde", Vector3.new(0.5, 2.2, 0.5), Vector3.new(x, 1.1, -99.6), C.DarkWood)
	end
	-- Limites invisibles
	local invisible = { Transparency = 1, CanQuery = false }
	box("Limite", Vector3.new(2, 120, 260), Vector3.new(-171, 60, 0), C.Stone, invisible)
	box("Limite", Vector3.new(2, 120, 260), Vector3.new(171, 60, 0), C.Stone, invisible)
	box("Limite", Vector3.new(344, 120, 2), Vector3.new(0, 60, 111), C.Stone, invisible)
	box("Limite", Vector3.new(344, 120, 2), Vector3.new(0, 60, -116), C.Stone, invisible)

	local spawns = {
		Rouge = buildBase(-1, "Rouge", "CONSERVERIE"),
		Bleu = buildBase(1, "Bleu", "CHANTIER NAVAL"),
	}
	buildHalf(-1)
	buildHalf(1)

	-- Centre : place, grande roue, bâtiment central nord et sud
	block("HalleCentrale", Vector3.new(20, 14 * HB, 12), 0, -44, C.Olive)
	block("MaisonCentrale", Vector3.new(20, 14 * HB, 12), 0, 44, C.Wood)
	truss(14 * HB, 0, 51)
	buildFerrisWheel()
	buildZipline()
	block("ImmeubleCentral", Vector3.new(26, 20 * HB, 22), 0, 85, C.Olive)
	truss(20 * HB, 0, 73)
	block("BateauCentral", Vector3.new(30, 7 + BASSIN_COQUE, 10), 0, -80, C.Wood, -BASSIN_COQUE)
	block("CabineCentrale", Vector3.new(9, 5, 7), -4, -80, C.White, 7)

	-- Détails absurdes
	local statueBase = block("SocleSardine", Vector3.new(6, 4, 6), 0, 60, C.Stone)
	decor(
		"StatueSardine",
		Vector3.new(14, 5, 5),
		CFrame.new(0, 9, 60) * CFrame.Angles(0, 0, math.rad(25)),
		Color3.fromRGB(190, 200, 210),
		Enum.PartType.Cylinder
	)
	decor(
		"QueueSardine",
		Vector3.new(1, 5, 5),
		CFrame.new(-6.5, 5.5, 60) * CFrame.Angles(0, 0, math.rad(25)),
		Color3.fromRGB(170, 180, 190)
	)
	sign("Notre fondatrice", statueBase, Vector3.new(0, 14, 0), C.Yellow, 10)
	local stand = block("StandLancerDePoisson", Vector3.new(10, 6, 6), 22, -62, C.Wood)
	sign("LANCER DE POISSON", stand, Vector3.new(0, 7, 0), C.Yellow, 12)
	local crate = block("CaisseDuChat", Vector3.new(4, 4, 4), -22, -62, C.DarkWood)
	decor("ChatQuiDort", Vector3.new(2.6, 1.2, 1.4), CFrame.new(-22, 4.6, -62), Color3.fromRGB(240, 150, 60))
	sign("zzz", crate, Vector3.new(0, 4, 0), C.White, 4)

	-- Zones
	buildCarousel(-95, 0, C.Rouge:Lerp(C.White, 0.4))
	buildCoconutShy(95, 0, C.Bleu:Lerp(C.White, 0.4))
	local zones = makeZones(map, {
		{ id = "A", position = Vector3.new(-95, 0, 0) },
		{ id = "B", position = Vector3.new(0, 0, 0) },
		{ id = "C", position = Vector3.new(95, 0, 0) },
	})

	-- Ambiance coucher de soleil
	if not Lighting:FindFirstChildOfClass("Atmosphere") then
		local atmosphere = Instance.new("Atmosphere")
		atmosphere.Density = 0.28
		atmosphere.Color = Color3.fromRGB(255, 200, 160)
		atmosphere.Decay = Color3.fromRGB(200, 130, 110)
		atmosphere.Haze = 1.2
		atmosphere.Parent = Lighting
	end
	if not Lighting:FindFirstChildOfClass("ColorCorrectionEffect") then
		local cc = Instance.new("ColorCorrectionEffect")
		cc.Saturation = 0.1
		cc.Contrast = 0.05
		cc.TintColor = Color3.fromRGB(255, 244, 232)
		cc.Parent = Lighting
	end

	-- Chemin de la Bétonnière (d'ouest en est ; la manche bleue le parcourt à l'envers).
	-- Il contourne le manège par le nord et traverse la grande roue par ses ouvertures.
	local payloadPath = {}
	local half = {
		Vector3.new(-122, 0, 0),
		Vector3.new(-108, 0, 0),
		Vector3.new(-95, 0, -15),
		Vector3.new(-80, 0, 0),
		Vector3.new(-50, 0, 0),
		Vector3.new(-28, 0, -12),
		Vector3.new(-15, 0, -15),
	}
	for _, point in half do
		table.insert(payloadPath, point)
	end
	table.insert(payloadPath, Vector3.new(0, 0, -7))
	for i = #half, 1, -1 do
		local point = half[i]
		table.insert(payloadPath, Vector3.new(-point.X, point.Y, point.Z))
	end

	currentParent = workspace
	return { Spawns = spawns, Zones = zones, PayloadPath = payloadPath }
end

----------------------------------------------------------------------
-- Deuxième carte : La Saucisserie (usine de saucisses en greybox)
-- Même gabarit que Port-Frites (bases à X = ±130..161, trois couloirs,
-- zones A / B / C sur l'axe central), pour garder les mêmes repères de jeu :
-- couloir nord = tapis roulants (long, couvertures basses),
-- couloir central = salle des machines, couloir sud = passerelles (vertical).
----------------------------------------------------------------------
local S = {
	Concrete = Color3.fromRGB(170, 168, 160),
	Steel = Color3.fromRGB(140, 150, 160),
	Sausage = Color3.fromRGB(200, 95, 70),
	Mustard = Color3.fromRGB(240, 200, 40),
	Ketchup = Color3.fromRGB(210, 40, 40),
	Tile = Color3.fromRGB(235, 235, 225),
}

local function sausage(x: number, z: number, y: number, length: number, yaw: number?)
	decor(
		"Saucisse",
		Vector3.new(length, 3, 3),
		CFrame.new(x, y, z) * CFrame.Angles(0, yaw or 0, 0),
		S.Sausage,
		Enum.PartType.Cylinder
	)
	-- les bouts arrondis, pour la silhouette
	for _, side in { -1, 1 } do
		local tip = CFrame.new(x, y, z) * CFrame.Angles(0, yaw or 0, 0) * CFrame.new(side * length / 2, 0, 0)
		decor("BoutSaucisse", Vector3.new(3, 3, 3), tip, S.Sausage, Enum.PartType.Ball)
	end
end

local function saucisserieHalf(s: number)
	-- Couloir nord : tapis roulants et caisses de saucisses
	for _, x in { 112, 70 } do
		box("TapisRoulant", Vector3.new(30, 2, 6), Vector3.new(x * s, 1, -60), S.Steel)
		decor("BandeTapis", Vector3.new(30, 0.2, 5), CFrame.new(x * s, 2.1, -60), Color3.fromRGB(50, 50, 55))
		sausage(x * s - 6 * s, -60, 3.6, 8)
		sausage(x * s + 7 * s, -60, 3.6, 8)
	end
	block("Bac", Vector3.new(10, 5, 10), 92 * s, -78, S.Steel)
	block("Bac", Vector3.new(8, 5, 8), 48 * s, -50, S.Steel)
	crates(90 * s, -42, 3, if s < 0 then 31 else 32)

	-- Couloir central : salle des machines
	for _, z in { -18, 18 } do
		block("Machine", Vector3.new(10, 9, 8), 62 * s, z, S.Steel)
		cylinder("Cheminee", 8, 3, Vector3.new(62 * s, 13, z), S.Concrete, false)
	end
	block("Armoire", Vector3.new(4, 8, 10), 118 * s, -18, S.Steel)
	crates(48 * s, 24, 3, if s < 0 then 33 else 34)
	crates(48 * s, -24, 3, if s < 0 then 35 else 36)
	block("Cabane", Vector3.new(12, 10 * HB, 10), 36 * s, -24, S.Tile)
	block("Cabane", Vector3.new(12, 10 * HB, 10), 36 * s, 24, S.Tile)
	truss(10 * HB, 36 * s + 7 * s, -24)
	truss(10 * HB, 36 * s + 7 * s, 24)

	-- Couloir sud : passerelles à 12 studs, échelles et trampolines
	box("Passerelle", Vector3.new(60, 1, 8), Vector3.new(85 * s, 12, 50), S.Steel)
	box("RambardePasserelle", Vector3.new(60, 3, 0.4), Vector3.new(85 * s, 14, 54), Color3.fromRGB(240, 180, 40))
	for _, x in { 60, 110 } do
		box("Pilier", Vector3.new(2, 12, 2), Vector3.new(x * s, 6, 47), S.Steel)
	end
	truss(12, 112 * s, 44)
	trampoline(70 * s, 40)
	block("Stock", Vector3.new(20, 8, 12), 85 * s, 76, S.Concrete)
	sausage(100 * s, 66, 1.5, 10, math.rad(90))

	-- Zone A / C : le hachoir (ouest) et le fumoir (est)
	if s < 0 then
		cylinder("Hachoir", 9, 12, Vector3.new(90 * s, 4.5, 0), S.Steel)
		local funnel = cylinder("Entonnoir", 3, 16, Vector3.new(90 * s, 10.5, 0), S.Concrete)
		decor("Manivelle", Vector3.new(1, 1, 9), CFrame.new(90 * s + 7, 7, 0), S.Mustard)
		sign("LE HACHOIR", funnel, Vector3.new(0, 4, 0), S.Mustard, 10)
	else
		for _, z in { -7, 7 } do
			box("MurFumoir", Vector3.new(12, 10, 1), Vector3.new(90 * s, 5, z), Color3.fromRGB(110, 80, 60))
		end
		box("ToitFumoir", Vector3.new(14, 1, 16), Vector3.new(90 * s, 10.5, 0), Color3.fromRGB(80, 60, 45))
		for i = -2, 2 do
			sausage(90 * s, i * 2.5, 8.5, 9)
		end
	end
end

function MapBuilder.buildSaucisserie()
	local map = prepareMap()

	box("Sol", Vector3.new(340, 4, 210), Vector3.new(0, -2, 0), S.Concrete)
	-- Murs d'usine tout autour (pas de mer ici)
	local wall = Color3.fromRGB(150, 140, 130)
	box("MurUsine", Vector3.new(344, 34, 2), Vector3.new(0, 17, -106), wall)
	box("MurUsine", Vector3.new(344, 34, 2), Vector3.new(0, 17, 106), wall)
	box("MurUsine", Vector3.new(2, 34, 214), Vector3.new(-171, 17, 0), wall)
	box("MurUsine", Vector3.new(2, 34, 214), Vector3.new(171, 17, 0), wall)
	for x = -150, 150, 50 do
		decor("Poutre", Vector3.new(2, 2, 210), CFrame.new(x, 33, 0), S.Steel)
	end

	local spawns = {
		Rouge = buildBase(-1, "Rouge", "SAUCISSES ROUGES"),
		Bleu = buildBase(1, "Bleu", "SAUCISSES BLEUES"),
	}
	saucisserieHalf(-1)
	saucisserieHalf(1)

	-- Centre : la grande poêle surélevée (zone B), avec des rampes
	cylinder("GrandePoele", 3, 28, Vector3.new(0, 1.5, 0), Color3.fromRGB(60, 60, 65))
	decor("ManchePoele", Vector3.new(26, 2, 3), CFrame.new(0, 2.5, -27), Color3.fromRGB(40, 30, 25))
	for _, x in { -16, 16 } do
		part(
			"Rampe",
			Vector3.new(8, 1, 8),
			CFrame.new(x, 1.2, 0) * CFrame.Angles(0, 0, math.rad(if x < 0 then 20 else -20)),
			S.Steel
		)
	end
	sausage(-5, 4, 4.5, 8, math.rad(30))
	sausage(6, -4, 4.5, 8, math.rad(-20))
	block("Bureau", Vector3.new(20, 14 * HB, 12), 0, -48, S.Tile)
	block("Vestiaire", Vector3.new(20, 14 * HB, 12), 0, 48, S.Tile)
	truss(14 * HB, 0, 55)
	box("PasserelleCentrale", Vector3.new(50, 1, 8), Vector3.new(0, 14 * HB, 62), S.Steel)

	-- Détails absurdes
	local mascot = block("SocleMascotte", Vector3.new(6, 4, 6), 0, 82, S.Concrete)
	decor(
		"Mascotte",
		Vector3.new(12, 5, 5),
		CFrame.new(0, 10, 82) * CFrame.Angles(0, 0, math.rad(80)),
		S.Sausage,
		Enum.PartType.Cylinder
	)
	sign("SAUCISSE DU MOIS", mascot, Vector3.new(0, 16, 0), S.Mustard, 12)
	cylinder("Moutarde", 12, 5, Vector3.new(-140, 6, -85), S.Mustard)
	cylinder("Ketchup", 12, 5, Vector3.new(140, 6, -85), S.Ketchup)
	local panel = box("Panneau", Vector3.new(30, 6, 1), Vector3.new(0, 24, -104.5), S.Ketchup)
	sign("ZÉRO ACCIDENT DEPUIS 2 JOURS", panel, Vector3.new(0, 0, 1), Color3.new(1, 1, 1), 14)

	local zones = makeZones(map, {
		{ id = "A", position = Vector3.new(-90, 0, 0) },
		{ id = "B", position = Vector3.new(0, 3, 0) },
		{ id = "C", position = Vector3.new(90, 0, 0) },
	})

	-- Chemin de la Bétonnière : contourne le hachoir et la poêle par le sud
	local payloadPath = {}
	local half = {
		Vector3.new(-122, 0, 0),
		Vector3.new(-108, 0, 0),
		Vector3.new(-90, 0, 16),
		Vector3.new(-70, 0, 0),
		Vector3.new(-40, 0, 0),
		Vector3.new(-20, 0, 20),
	}
	for _, point in half do
		table.insert(payloadPath, point)
	end
	table.insert(payloadPath, Vector3.new(0, 0, 22))
	for i = #half, 1, -1 do
		local point = half[i]
		table.insert(payloadPath, Vector3.new(-point.X, point.Y, point.Z))
	end

	currentParent = workspace
	return { Spawns = spawns, Zones = zones, PayloadPath = payloadPath }
end

----------------------------------------------------------------------
-- Troisième carte : La Fête Foraine
-- Même gabarit (bases à X = ±130..161, trois couloirs, zones A / B / C) :
-- couloir nord = montagnes russes (voie surélevée), couloir central = chapiteau
-- (zone A), autos tamponneuses (zone B) et train fantôme (zone C), couloir sud =
-- allée des stands (couvertures basses, toits accessibles).
-- Les objets passent par Props : une pièce par matériau, prête pour les textures.
----------------------------------------------------------------------
local F = {
	Grass = Color3.fromRGB(120, 180, 90),
	Path = Color3.fromRGB(225, 205, 160),
	Rail = Color3.fromRGB(230, 60, 60),
	Pole = Color3.fromRGB(70, 70, 80),
	Purple = Color3.fromRGB(130, 80, 170),
	Pink = Color3.fromRGB(255, 120, 180),
	Teal = Color3.fromRGB(60, 190, 180),
}

-- Chapiteau (zone A) ou train fantôme (zone C) : un anneau de murs avec deux grandes
-- ouvertures sur l'axe X (passage de la Bétonnière) et deux petites au nord et au sud.
local function ringBuilding(x: number, radius: number, wallColor: Color3, roofColor: Color3, ghost: boolean)
	local segments = 16
	for i = 0, segments - 1 do
		local angle = (i + 0.5) / segments * math.pi * 2
		local c = math.cos(angle)
		local sAngle = math.sin(angle)
		local doorX = math.abs(sAngle) < 0.3 -- ouvertures est et ouest
		local doorZ = math.abs(c) < 0.15 -- petites ouvertures nord et sud
		if not doorX and not doorZ then
			local pos = Vector3.new(x + c * radius, 5, sAngle * radius)
			part(
				if ghost then "MurTrainFantome" else "ToileChapiteau",
				Vector3.new(1.2, 10, 2 * math.pi * radius / segments + 0.3),
				CFrame.new(pos) * CFrame.Angles(0, -angle, 0),
				if i % 2 == 0 then wallColor else C.White
			)
		end
	end
	-- Toit en décor, haut pour ne pas gêner les tirs
	local roof = decor(
		if ghost then "ToitTrainFantome" else "ToitChapiteau",
		Vector3.new(3, radius * 2 + 4, radius * 2 + 4),
		CFrame.new(x, 16, 0) * CFrame.Angles(0, 0, math.rad(90)),
		roofColor,
		Enum.PartType.Cylinder
	)
	decor("Fanion", Vector3.new(1, 6, 1), CFrame.new(x, 20.5, 0), C.Yellow)
	decor("Drapeau", Vector3.new(0.2, 2, 3), CFrame.new(x, 22.5, 1.5), wallColor)
	for _, side in { -1, 1 } do
		decor("PoteauToit", Vector3.new(0.8, 16, 0.8), CFrame.new(x + side * radius * 0.7, 8, radius * 0.7), F.Pole)
		decor("PoteauToit", Vector3.new(0.8, 16, 0.8), CFrame.new(x + side * radius * 0.7, 8, -radius * 0.7), F.Pole)
	end
	if ghost then
		-- Fantômes en drap et pancarte
		for i = -1, 1 do
			decor("Fantome", Vector3.new(3, 4, 3), CFrame.new(x + i * 4, 13, 0), C.White, Enum.PartType.Ball)
		end
		sign("TRAIN FANTÔME", roof, Vector3.new(0, 4, 0), F.Teal, 14)
	else
		-- Piste de cirque au centre (couverture basse)
		cylinder("PisteCirque", 1.2, 9, Vector3.new(x, 0.6, 0), Color3.fromRGB(230, 60, 60))
		sign("GRAND CHAPITEAU", roof, Vector3.new(0, 4, 0), C.Yellow, 14)
	end
end

local function foireHalf(s: number)
	local seed = if s < 0 then 300 else 400
	local stripe = if s < 0 then C.Rouge else C.Bleu

	-- Couloir nord : montagnes russes, voie surélevée à 10 studs avec rampe
	box("VoieMontagnesRusses", Vector3.new(56, 1, 8), Vector3.new(86 * s, 10, -62), F.Rail)
	for _, x in { 62, 86, 110 } do
		box("PilierVoie", Vector3.new(1.6, 10, 1.6), Vector3.new(x * s, 5, -59), F.Pole)
		box("PilierVoie", Vector3.new(1.6, 10, 1.6), Vector3.new(x * s, 5, -65), F.Pole)
	end
	part(
		"RampeVoie",
		Vector3.new(24, 1, 8),
		CFrame.new(51 * s - 0 * s, 5, -62) * CFrame.Angles(0, 0, math.rad(if s < 0 then -25 else 25)),
		F.Rail
	)
	box("RambardeVoie", Vector3.new(56, 2, 0.4), Vector3.new(86 * s, 11.5, -66), C.Yellow)
	-- Wagonnets sous la voie et le long du couloir : couvertures
	for _, x in { 74, 98 } do
		local car = Props.bumperCar(
			currentParent,
			CFrame.new(x * s, 0, -80) * CFrame.Angles(0, math.rad(90), 0),
			stripe,
			"Wagonnet"
		)
		car.Name = "Wagonnet"
	end
	crates(116 * s, -84, 3, seed + 1)
	Props.barrel(currentParent, CFrame.new(46 * s, 0, -84), 4, 3)
	Props.barrel(currentParent, CFrame.new(50 * s, 0, -88), 4, 3)

	-- Couloir central : guichets et petites couvertures entre bases et zones
	local ticket = block("Guichet", Vector3.new(8, 8 * HB, 6), 116 * s, -18, F.Purple)
	sign("TICKETS", ticket, Vector3.new(0, 4 * HB + 2, 0), C.Yellow, 6)
	block("Guichet", Vector3.new(8, 8 * HB, 6), 116 * s, 18, F.Purple)
	for _, z in { -22, 22 } do
		Props.stand(
			currentParent,
			CFrame.new(56 * s, 0, z) * CFrame.Angles(0, if z < 0 then 0 else math.pi, 0),
			10,
			stripe,
			"StandConfiserie"
		)
	end
	crates(40 * s, -30, 2, seed + 2)
	crates(40 * s, 30, 2, seed + 3)
	block("Cabane", Vector3.new(12, 10 * HB, 10), 30 * s, -44, F.Pink)
	block("Cabane", Vector3.new(12, 10 * HB, 10), 30 * s, 44, F.Teal)
	truss(10 * HB, 30 * s + 7 * s, -44)
	truss(10 * HB, 30 * s + 7 * s, 44)

	-- Couloir sud : l'allée des stands, toits accessibles
	for i, x in { 66, 88, 110 } do
		Props.stand(
			currentParent,
			CFrame.new(x * s, 0, 70) * CFrame.Angles(0, math.pi, 0),
			12,
			if i % 2 == 0 then F.Pink else stripe,
			({ "StandFlechettes", "StandPecheAuxCanards", "StandChambouleTout" })[i]
		)
	end
	block("Roulotte", Vector3.new(20, 12 * HB, 10), 88 * s, 92, F.Purple)
	truss(12 * HB, 88 * s + 11 * s, 92)
	trampoline(52 * s, 56)
	Props.cottonCandy(currentParent, CFrame.new(76 * s, 0, 52))
	Props.cottonCandy(currentParent, CFrame.new(100 * s, 0, 52), 8)
	for _, x in { 46, 78, 120 } do
		Props.lamp(currentParent, CFrame.new(x * s, 0, 38))
		Props.lamp(currentParent, CFrame.new(x * s, 0, -38))
	end
	Props.fence(currentParent, CFrame.new(86 * s, 0, 100), 40)
end

function MapBuilder.buildFoire()
	local map = prepareMap()

	box("Sol", Vector3.new(340, 4, 210), Vector3.new(0, -2, 0), F.Grass)
	box("Allee", Vector3.new(320, 0.2, 18), Vector3.new(0, 0.1, 0), F.Path)
	box("AlleeNord", Vector3.new(320, 0.2, 14), Vector3.new(0, 0.1, -72), F.Path)
	box("AlleeSud", Vector3.new(320, 0.2, 14), Vector3.new(0, 0.1, 60), F.Path)
	-- Limites : palissade visible tout autour
	for _, z in { -104, 104 } do
		box("Palissade", Vector3.new(344, 8, 1), Vector3.new(0, 4, z), C.DarkWood)
	end
	local invisible = { Transparency = 1, CanQuery = false }
	box("Limite", Vector3.new(2, 120, 260), Vector3.new(-171, 60, 0), C.Stone, invisible)
	box("Limite", Vector3.new(2, 120, 260), Vector3.new(171, 60, 0), C.Stone, invisible)
	box("Limite", Vector3.new(344, 120, 2), Vector3.new(0, 60, 106), C.Stone, invisible)
	box("Limite", Vector3.new(344, 120, 2), Vector3.new(0, 60, -106), C.Stone, invisible)

	local spawns = {
		Rouge = buildBase(-1, "Rouge", "ROULOTTES ROUGES"),
		Bleu = buildBase(1, "Bleu", "ROULOTTES BLEUES"),
	}
	foireHalf(-1)
	foireHalf(1)

	-- Zones A et C
	ringBuilding(-92, 14, C.Rouge, C.Rouge:Lerp(C.White, 0.3), false)
	ringBuilding(92, 14, F.Purple, Color3.fromRGB(60, 50, 70), true)

	-- Zone B : la piste des autos tamponneuses (muret bas, quatre entrées)
	for _, z in { -15, 15 } do
		box("MuretPiste", Vector3.new(12, 3, 1), Vector3.new(-10, 1.5, z), C.Yellow)
		box("MuretPiste", Vector3.new(12, 3, 1), Vector3.new(10, 1.5, z), C.Yellow)
	end
	for _, x in { -18, 18 } do
		box("MuretPiste", Vector3.new(1, 3, 8), Vector3.new(x, 1.5, -11), C.Yellow)
		box("MuretPiste", Vector3.new(1, 3, 8), Vector3.new(x, 1.5, 11), C.Yellow)
	end
	box("SolPiste", Vector3.new(36, 0.2, 30), Vector3.new(0, 0.15, 0), Color3.fromRGB(70, 70, 80))
	local colors = { C.Rouge, C.Bleu, C.Yellow, F.Teal, F.Pink }
	local carSpots = {
		{ -11, -8, 30 },
		{ 10, 8, 200 },
		{ -6, 9, 120 },
		{ 12, -10, -60 },
		{ 1, -10, 80 },
	}
	for i, spot in carSpots do
		Props.bumperCar(
			currentParent,
			CFrame.new(spot[1], 0, spot[2]) * CFrame.Angles(0, math.rad(spot[3]), 0),
			colors[i]
		)
	end
	-- Toit grillagé en décor, haut
	decor("ToitPiste", Vector3.new(40, 0.6, 34), CFrame.new(0, 14, 0), F.Pole)
	for _, x in { -19, 19 } do
		for _, z in { -16, 16 } do
			decor("PoteauPiste", Vector3.new(0.8, 14, 0.8), CFrame.new(x, 7, z), F.Pole)
		end
	end
	local panel = decor("PanneauPiste", Vector3.new(16, 3, 0.5), CFrame.new(0, 16, -17), C.Rouge)
	sign("AUTOS TAMPONNEUSES", panel, Vector3.new(0, 1, 0), C.Yellow, 14)

	-- Centre nord et sud : bâtiments à toits, comme sur les autres cartes
	block("Boutique", Vector3.new(20, 14 * HB, 12), 0, -44, F.Pink)
	block("Buvette", Vector3.new(20, 14 * HB, 12), 0, 44, F.Teal)
	truss(14 * HB, 0, 51)

	-- Décor lointain : grande roue debout et tour toboggan
	local wheelZ = 118
	for i = 0, 15 do
		local angle = i / 16 * math.pi * 2
		decor(
			"GrandeRoue",
			Vector3.new(1, 1, 10),
			CFrame.new(0, 36, wheelZ) * CFrame.Angles(angle, 0, 0) * CFrame.new(0, 0, 0) * CFrame.new(0, 28, 0),
			C.White
		)
		decor(
			"NacelleRoue",
			Vector3.new(4, 4, 4),
			CFrame.new(0, 36 + math.cos(angle) * 30, wheelZ + math.sin(angle) * 30),
			Color3.fromHSV(i / 16, 0.6, 0.95)
		)
	end
	cylinder("MoyeuRoue", 3, 6, Vector3.new(0, 36, wheelZ), C.Stone, false)
	for _, x in { -10, 10 } do
		decor(
			"PiedRoue",
			Vector3.new(2, 40, 2),
			CFrame.new(x, 18, wheelZ) * CFrame.Angles(0, 0, math.rad(x * 1.2)),
			F.Pole
		)
	end
	cylinder("TourToboggan", 40, 10, Vector3.new(-60, 20, -124), C.Yellow, false)
	decor("ToitToboggan", Vector3.new(14, 6, 14), CFrame.new(-60, 43, -124), C.Rouge, Enum.PartType.Ball)

	local zones = makeZones(map, {
		{ id = "A", position = Vector3.new(-92, 0, 0) },
		{ id = "B", position = Vector3.new(0, 0, 0) },
		{ id = "C", position = Vector3.new(92, 0, 0) },
	})

	-- Chemin de la Bétonnière : traverse le chapiteau, la piste et le train fantôme
	-- par leurs grandes ouvertures est-ouest.
	local payloadPath = {}
	local half = {
		Vector3.new(-122, 0, 0),
		Vector3.new(-108, 0, 0),
		Vector3.new(-92, 0, 0),
		Vector3.new(-74, 0, 0),
		Vector3.new(-48, 0, 6),
		Vector3.new(-24, 0, 0),
	}
	for _, point in half do
		table.insert(payloadPath, point)
	end
	table.insert(payloadPath, Vector3.new(0, 0, 0))
	for i = #half, 1, -1 do
		local point = half[i]
		table.insert(payloadPath, Vector3.new(-point.X, point.Y, point.Z))
	end

	currentParent = workspace
	return { Spawns = spawns, Zones = zones, PayloadPath = payloadPath }
end

-- Chemin symétrique : la moitié ouest (X <= 0) est recopiée en miroir vers l'est.
local function mirrored(half: { { number } }): { Vector3 }
	local points = {}
	for _, p in half do
		table.insert(points, Vector3.new(p[1], 0, p[2]))
	end
	for i = #half, 1, -1 do
		local p = half[i]
		if p[1] < 0 then
			table.insert(points, Vector3.new(-p[1], 0, p[2]))
		end
	end
	return points
end

-- Chemins dessinés au sol (Sol.luau) : des portes des bases vers le centre.
local Paths = {
	PortFrites = {
		-- (le quai, au nord de Z = -60, est déjà en planches : pas de chemin dessus)
		mirrored({ { -144, -31 }, { -142, -54 }, { -100, -55 }, { -50, -54 }, { -20, -55 }, { 0, -55 } }),
		mirrored({ { -144, 31 }, { -142, 56 }, { -100, 58 }, { -50, 60 }, { -20, 58 }, { 0, 64 } }),
	},
	Saucisserie = {
		mirrored({ { -144, -31 }, { -140, -40 }, { -60, -40 }, { -30, -36 }, { 0, -36 } }),
		mirrored({ { -144, 31 }, { -140, 38 }, { -60, 36 }, { 0, 34 } }),
	},
	Foire = {},
}

-- Cartes en rotation (une partie sur chaque, à tour de rôle).
-- Chaque carte est construite en blocs, habillée des modèles 3D importés (Dressing),
-- puis son sol est habillé (Sol : matière, chemins, flaques, déchets).
local function dressed(id: string, build: () -> any): () -> any
	return function()
		local result = build()
		local map = workspace:FindFirstChild("Map")
		if map then
			Dressing.apply(map, Vector3.zero)
			Sol.apply(map, Config.Sols[id], Paths[id], result.PayloadPath)
		end
		return result
	end
end

MapBuilder.Maps = {
	{ Id = "PortFrites", Name = "Port-Frites", build = dressed("PortFrites", MapBuilder.buildMap) },
	{ Id = "Saucisserie", Name = "La Saucisserie", build = dressed("Saucisserie", MapBuilder.buildSaucisserie) },
	{ Id = "Foire", Name = "La Fête Foraine", build = dressed("Foire", MapBuilder.buildFoire) },
}

----------------------------------------------------------------------
-- Lobby « Place du Port » : on court, on saute, on tire tout de suite
----------------------------------------------------------------------
MapBuilder.LobbyCenter = Vector3.new(0, 0, 330)

function MapBuilder.buildLobby()
	local existing = workspace:FindFirstChild("Lobby")
	if existing then
		existing:Destroy()
	end
	local lobby = Instance.new("Model")
	lobby.Name = "Lobby"
	lobby.Parent = workspace
	currentParent = lobby
	local o = MapBuilder.LobbyCenter

	box("SolLobby", Vector3.new(130, 4, 100), o + Vector3.new(0, -2, 0), Color3.fromRGB(236, 210, 160))
	box("Pave", Vector3.new(40, 0.2, 40), o + Vector3.new(15, 0.1, -5), C.Stone)
	local invisible = { Transparency = 1, CanQuery = false }
	box("Limite", Vector3.new(2, 80, 100), o + Vector3.new(-66, 40, 0), C.Stone, invisible)
	box("Limite", Vector3.new(2, 80, 100), o + Vector3.new(66, 40, 0), C.Stone, invisible)
	box("Limite", Vector3.new(130, 80, 2), o + Vector3.new(0, 40, -51), C.Stone, invisible)
	box("Limite", Vector3.new(130, 80, 2), o + Vector3.new(0, 40, 51), C.Stone, invisible)

	-- Point d'apparition Roblox par défaut (on repositionne ensuite)
	local spawnLocation = Instance.new("SpawnLocation")
	spawnLocation.Name = "LobbySpawn"
	spawnLocation.Anchored = true
	spawnLocation.Neutral = true
	spawnLocation.Size = Vector3.new(8, 1, 8)
	spawnLocation.CFrame = CFrame.new(o + Vector3.new(0, 0.5, 38))
	spawnLocation.Color = C.Yellow
	spawnLocation.Duration = 0
	spawnLocation.Parent = lobby

	-- Le Grand Panneau : cercle JOUER
	local playPos = o + Vector3.new(15, 0, -5)
	local pad = part(
		"CercleJouer",
		Vector3.new(0.4, 16, 16),
		CFrame.new(playPos + Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		C.Yellow,
		{
			Material = Enum.Material.Neon,
			CanCollide = false,
			CanQuery = false,
		}
	)
	pad.Shape = Enum.PartType.Cylinder
	local panel = box("GrandPanneau", Vector3.new(18, 9, 1), playPos + Vector3.new(0, 14, -10), C.Rouge)
	box("PiedPanneau", Vector3.new(1, 10, 1), playPos + Vector3.new(-7, 5, -10), C.DarkWood)
	box("PiedPanneau", Vector3.new(1, 10, 1), playPos + Vector3.new(7, 5, -10), C.DarkWood)
	sign("JOUER", panel, Vector3.new(0, 0, 0), C.Yellow, 16)
	sign("Entre dans le cercle", pad, Vector3.new(0, 4, 0), C.White, 10)

	-- Le Stand de tir : mannequins fixes et un mannequin mobile
	local wall = box("FondStandTir", Vector3.new(2, 12, 46), o + Vector3.new(-58, 6, -5), C.Wood)
	sign("STAND DE TIR", wall, Vector3.new(0, 9, 0), C.Yellow, 14)
	block("Comptoir", Vector3.new(2, 3.5, 40), o.X - 25, o.Z - 5, C.DarkWood)
	local dummySpots = {}
	for i, z in { -20, -10, 0, 10 } do
		local pos = o + Vector3.new(-50, 0, z)
		table.insert(dummySpots, {
			cframe = CFrame.lookAt(pos, pos + Vector3.new(1, 0, 0)),
			name = "Mannequin " .. i,
		})
	end
	-- Zone du stand de tir : au lobby, on n'a son arme (et la 1re personne) que là
	-- (client : LobbyCamera). Une ligne jaune au sol en marque l'entrée.
	box("ZoneStandTir", Vector3.new(54, 30, 54), o + Vector3.new(-33, 15, -5), C.White, {
		Transparency = 1,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
	})
	decor("LigneStandTir", Vector3.new(0.6, 0.1, 54), CFrame.new(o + Vector3.new(-6, 0.06, -5)), C.Yellow)
	decor("LigneStandTir", Vector3.new(54, 0.1, 0.6), CFrame.new(o + Vector3.new(-33, 0.06, -32)), C.Yellow)
	decor("LigneStandTir", Vector3.new(54, 0.1, 0.6), CFrame.new(o + Vector3.new(-33, 0.06, 22)), C.Yellow)
	local moverA = o + Vector3.new(-40, 0, -24)
	local moverB = o + Vector3.new(-40, 0, 14)
	table.insert(dummySpots, {
		cframe = CFrame.lookAt(moverA, moverA + Vector3.new(1, 0, 0)),
		name = "Mannequin pressé",
		path = { moverA, moverB },
	})

	-- Le Plongeoir (avec un trampoline en dessous, évidemment)
	truss(30, o.X + 50, o.Z - 40)
	box("Plongeoir", Vector3.new(4, 1, 14), o + Vector3.new(50, 30, -32), C.White)
	trampoline(o.X + 50, o.Z - 18)
	trampoline(o.X + 35, o.Z + 25)

	-- Décor festif
	for i = 0, 7 do
		local x = o.X - 40 + i * 12
		decor("Fanion", Vector3.new(3, 3, 0.2), CFrame.new(x, 14, o.Z + 20), Color3.fromHSV(i / 8, 0.6, 1))
	end
	decor("Guirlande", Vector3.new(90, 0.2, 0.2), CFrame.new(o.X + 2, 15.5, o.Z + 20), C.DarkWood)
	block("MatGuirlande", Vector3.new(1, 16, 1), o.X - 44, o.Z + 20, C.DarkWood)
	block("MatGuirlande", Vector3.new(1, 16, 1), o.X + 48, o.Z + 20, C.DarkWood)
	local title = box("PanneauTitre", Vector3.new(30, 6, 1), o + Vector3.new(0, 10, 49), C.Bleu)
	sign("LA PLACE DU PORT", title, Vector3.new(0, 0, 0), C.White, 20)
	crates(o.X + 40, o.Z + 5, 4, 7)

	-- Le contremaître (tutoriel) : bonhomme en briques, casque de chantier et gilet orange
	local foremanPos = o + Vector3.new(-12, 0, 30)
	local face = CFrame.lookAt(foremanPos, foremanPos + Vector3.new(1, 0, 1))
	local foreman = Instance.new("Model")
	foreman.Name = "Contremaitre"
	foreman.Parent = lobby
	currentParent = foreman
	local skin = Color3.fromRGB(240, 190, 150)
	part("Jambes", Vector3.new(2, 2.4, 1), face * CFrame.new(0, 1.2, 0), C.DarkWood)
	local torso = part("Gilet", Vector3.new(2.6, 2.4, 1.4), face * CFrame.new(0, 3.6, 0), Color3.fromRGB(255, 140, 20))
	part("Bande", Vector3.new(2.7, 0.3, 1.5), face * CFrame.new(0, 3.4, 0), C.Yellow, { Material = Enum.Material.Neon })
	part("BrasG", Vector3.new(0.8, 2.2, 0.8), face * CFrame.new(-1.7, 3.7, 0), skin)
	part(
		"BrasD",
		Vector3.new(0.8, 2.2, 0.8),
		face * CFrame.new(1.8, 4.4, -0.4) * CFrame.Angles(math.rad(-40), 0, math.rad(25)),
		skin
	)
	part("Tete", Vector3.new(1.6, 1.6, 1.6), face * CFrame.new(0, 5.6, 0), skin)
	part("Moustache", Vector3.new(1.2, 0.25, 0.2), face * CFrame.new(0, 5.35, -0.82), C.DarkWood)
	local helmet = part("Casque", Vector3.new(2, 0.8, 2), face * CFrame.new(0, 6.6, 0), C.Yellow)
	helmet.Shape = Enum.PartType.Ball
	part("Visiere", Vector3.new(2.2, 0.15, 2.4), face * CFrame.new(0, 6.3, -0.2), C.Yellow)
	part("Socle", Vector3.new(5, 0.4, 5), CFrame.new(foremanPos + Vector3.new(0, 0.2, 0)), C.Stone)
	sign("Le contremaître", torso, Vector3.new(0, 6, 0), C.Yellow, 8)
	currentParent = lobby
	-- Repères du tutoriel lus par le client (flèches, objectifs)
	lobby:SetAttribute("TutoForeman", foremanPos)
	lobby:SetAttribute("TutoRange", o + Vector3.new(-20, 0, -5))
	lobby:SetAttribute("TutoPlay", playPos)

	currentParent = workspace
	Dressing.apply(lobby, o)

	local spawns = {}
	for _, x in { -8, 0, 8 } do
		local pos = o + Vector3.new(x, 0, 36)
		table.insert(spawns, CFrame.lookAt(pos, pos + Vector3.new(0, 0, -1)))
	end
	return {
		Spawns = spawns,
		PlayPad = { position = playPos, radius = 8 },
		DummySpots = dummySpots,
	}
end

return MapBuilder
