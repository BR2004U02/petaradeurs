--[[
	Sol : habille le sol des cartes pour qu'elles aient l'air vécues, pas vides.

	Après la construction en blocs (MapBuilder) et l'habillage des structures
	(Dressing), on pose sur le sol, d'après la fiche Config.Sols.<carte> :
	- la matière du sol (sable, béton, herbe…) au lieu du plastique uni ;
	- de grandes taches de teinte douce (sable mouillé, herbe pelée), comme un
	  sol peint à la main ;
	- les chemins de la carte (pavés, allées peintes) et la piste de la Bétonnière,
	  usée, avec ses ornières ;
	- des détails plats (flaques, taches d'huile, plaques d'égout, fissures,
	  confettis…) et des déchets en 3D (papiers, canettes, barquettes de frites…),
	  souvent poussés contre les murs comme dans une vraie rue.

	Rien de tout ça ne bloque les joueurs ni les tirs : le jeu ne change pas.
	Chaque élément est un Model « Objet » découpé par « Materiau », comme les
	autres décors (Props) : l'admin pourra poser une texture par couple.
	Les éléments évitent les bâtiments (blocs qui collisionnent) et se posent sur
	le plus haut sol plat (allées, piste des autos tamponneuses…).
]]

local Props = require(script.Parent.Props)

local Sol = {}

type Box = { minX: number, maxX: number, minZ: number, maxZ: number, top: number }

-- Hauteur au-dessus du sol de chaque couche plate (évite le scintillement entre couches).
local LAYER = {
	Teinte = 0.02,
	Chemin = 0.05,
	Bord = 0.08,
	Detail = 0.11,
}
local THICK = 0.05

----------------------------------------------------------------------
-- Lecture de la carte : bâtiments à éviter, sols plats où se poser
----------------------------------------------------------------------
local function worldBox(p: BasePart): (Vector3, Vector3)
	local cf, s = p.CFrame, p.Size / 2
	local half = Vector3.new(
		math.abs(cf.RightVector.X) * s.X + math.abs(cf.UpVector.X) * s.Y + math.abs(cf.LookVector.X) * s.Z,
		math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z,
		math.abs(cf.RightVector.Z) * s.X + math.abs(cf.UpVector.Z) * s.Y + math.abs(cf.LookVector.Z) * s.Z
	)
	return cf.Position - half, cf.Position + half
end

type Scene = {
	obstacles: { Box },
	floors: { Box },
	bounds: Box,
	rng: Random,
	def: any,
	folders: { [string]: Folder },
}

local function scan(map: Instance, ground: BasePart, def: any): Scene
	local obstacles, floors = {}, {}
	for _, d in map:GetDescendants() do
		if d:IsA("BasePart") and d.CanCollide and d ~= ground then
			local mn, mx = worldBox(d)
			local b = { minX = mn.X, maxX = mx.X, minZ = mn.Z, maxZ = mx.Z, top = mx.Y }
			if mx.Y > 0.5 and mn.Y < 6 then
				table.insert(obstacles, b)
			elseif mx.Y <= 0.5 and mx.Y > -0.5 and mx.Y - mn.Y <= 4.5 then
				table.insert(floors, b)
			end
		end
	end
	local mn, mx = worldBox(ground)
	local margin = def.Margin or 4
	return {
		obstacles = obstacles,
		floors = floors,
		bounds = { minX = mn.X + margin, maxX = mx.X - margin, minZ = mn.Z + margin, maxZ = mx.Z - margin, top = mx.Y },
		rng = Random.new(def.Seed or 1),
		def = def,
		folders = {},
	}
end

-- Hauteur du sol plat le plus haut sous (x, z).
local function surfaceY(scene: Scene, x: number, z: number): number
	local y = scene.bounds.top
	for _, f in scene.floors do
		if x >= f.minX and x <= f.maxX and z >= f.minZ and z <= f.maxZ and f.top > y then
			y = f.top
		end
	end
	return y
end

-- Vrai si un cercle de rayon r en (x, z) ne touche aucun bâtiment.
local function isFree(scene: Scene, x: number, z: number, r: number): boolean
	local b = scene.bounds
	if x < b.minX or x > b.maxX or z < b.minZ or z > b.maxZ then
		return false
	end
	for _, o in scene.obstacles do
		if x > o.minX - r and x < o.maxX + r and z > o.minZ - r and z < o.maxZ + r then
			return false
		end
	end
	return true
end

-- Un point libre : au hasard, ou (souvent) le long d'un mur, là où les déchets s'entassent.
local function findSpot(scene: Scene, r: number, nearWall: number): Vector2?
	local rng, b = scene.rng, scene.bounds
	for _ = 1, 16 do
		local x, z
		if #scene.obstacles > 0 and rng:NextNumber() < nearWall then
			local o = scene.obstacles[rng:NextInteger(1, #scene.obstacles)]
			local gap = r + rng:NextNumber(0.3, 2)
			local side = rng:NextInteger(1, 4)
			if side == 1 then
				x, z = o.minX - gap, rng:NextNumber(o.minZ, o.maxZ)
			elseif side == 2 then
				x, z = o.maxX + gap, rng:NextNumber(o.minZ, o.maxZ)
			elseif side == 3 then
				x, z = rng:NextNumber(o.minX, o.maxX), o.minZ - gap
			else
				x, z = rng:NextNumber(o.minX, o.maxX), o.maxZ + gap
			end
		else
			x, z = rng:NextNumber(b.minX, b.maxX), rng:NextNumber(b.minZ, b.maxZ)
		end
		if isFree(scene, x, z, r) then
			return Vector2.new(x, z)
		end
	end
	return nil
end

----------------------------------------------------------------------
-- Pièces
----------------------------------------------------------------------
local function newModel(scene: Scene, folderName: string, objet: string): Model
	local folder = scene.folders[folderName]
	local m = Instance.new("Model")
	m.Name = objet
	m:SetAttribute("Objet", objet)
	m.Parent = folder
	return m
end

local function material(name: string?): Enum.Material
	local ok, value = pcall(function()
		return (Enum.Material :: any)[name or "SmoothPlastic"]
	end)
	return if ok and value then value else Enum.Material.SmoothPlastic
end

-- Pièce de décor (ne bloque rien).
local function piece(
	m: Model,
	materiau: string,
	size: Vector3,
	cframe: CFrame,
	color: Color3,
	shape: Enum.PartType?,
	opts: { [string]: any }?
): Part
	local p = Props.piece(m, materiau, size, cframe, color, false, shape)
	if opts then
		for key, value in opts do
			(p :: any)[key] = value
		end
	end
	return p
end

-- Disque plat de diamètre d, posé à la hauteur y.
local function disc(m: Model, materiau: string, x: number, z: number, y: number, d: number, color: Color3, opts: any?)
	return piece(
		m,
		materiau,
		Vector3.new(THICK, d, d),
		CFrame.new(x, y, z) * CFrame.Angles(0, 0, math.rad(90)),
		color,
		Enum.PartType.Cylinder,
		opts
	)
end

-- Rectangle plat (largeur X, longueur Z) tourné de `yaw`.
local function flat(m: Model, materiau: string, cf: CFrame, w: number, l: number, color: Color3, opts: any?)
	return piece(m, materiau, Vector3.new(w, THICK, l), cf, color, nil, opts)
end

-- Tache irrégulière : quelques disques qui se chevauchent.
local function blob(
	scene: Scene,
	m: Model,
	materiau: string,
	x: number,
	z: number,
	y: number,
	size: number,
	color: Color3,
	opts: any?
)
	local rng = scene.rng
	disc(m, materiau, x, z, y, size, color, opts)
	for _ = 1, rng:NextInteger(2, 3) do
		local a = rng:NextNumber(0, math.pi * 2)
		local dist = size * rng:NextNumber(0.25, 0.4)
		disc(
			m,
			materiau,
			x + math.cos(a) * dist,
			z + math.sin(a) * dist,
			y,
			size * rng:NextNumber(0.45, 0.7),
			color,
			opts
		)
	end
end

local function jitter(rng: Random, color: Color3, amount: number): Color3
	local h, s, v = color:ToHSV()
	return Color3.fromHSV(h, s, math.clamp(v + rng:NextNumber(-amount, amount), 0, 1))
end

----------------------------------------------------------------------
-- Détails plats (au ras du sol)
----------------------------------------------------------------------
type Spot = { scene: Scene, x: number, z: number, y: number, yaw: number }

local GREY_DARK = Color3.fromRGB(70, 66, 62)

Sol.Details = {
	Flaque = {
		radius = 3,
		build = function(s: Spot, m: Model)
			local water = Color3.fromRGB(120, 160, 190)
			blob(s.scene, m, "Eau", s.x, s.z, s.y + LAYER.Detail, s.scene.rng:NextNumber(3, 6), water, {
				Reflectance = 0.35,
				Transparency = 0.25,
				Material = Enum.Material.Glass,
			})
		end,
	},
	TacheHuile = {
		radius = 2.5,
		build = function(s: Spot, m: Model)
			blob(
				s.scene,
				m,
				"Huile",
				s.x,
				s.z,
				s.y + LAYER.Detail,
				s.scene.rng:NextNumber(2.5, 5),
				Color3.fromRGB(35, 32, 40),
				{
					Transparency = 0.3,
					Reflectance = 0.15,
				}
			)
		end,
	},
	Eclaboussure = { -- ketchup ou moutarde renversés
		radius = 2,
		build = function(s: Spot, m: Model)
			local rng = s.scene.rng
			local color = if rng:NextNumber() < 0.5 then Color3.fromRGB(200, 35, 35) else Color3.fromRGB(235, 195, 35)
			local y = s.y + LAYER.Detail
			disc(m, "Nourriture", s.x, s.z, y, rng:NextNumber(1.8, 3), color)
			for _ = 1, 5 do
				local a = rng:NextNumber(0, math.pi * 2)
				local dist = rng:NextNumber(1.6, 3.2)
				disc(
					m,
					"Nourriture",
					s.x + math.cos(a) * dist,
					s.z + math.sin(a) * dist,
					y,
					rng:NextNumber(0.3, 0.8),
					color
				)
			end
		end,
	},
	PlaqueEgout = {
		radius = 2.2,
		build = function(s: Spot, m: Model)
			local y = s.y + LAYER.Detail
			disc(m, "Metal", s.x, s.z, y, 4.2, Color3.fromRGB(80, 80, 88), { Material = Enum.Material.DiamondPlate })
			local cf = CFrame.new(s.x, y + 0.03, s.z) * CFrame.Angles(0, s.yaw, 0)
			for i = -1, 1 do
				flat(m, "Metal", cf * CFrame.new(i * 1.1, 0, 0), 0.35, 3, Color3.fromRGB(55, 55, 62))
			end
		end,
	},
	Fissure = {
		radius = 3,
		build = function(s: Spot, m: Model)
			local rng = s.scene.rng
			local cf = CFrame.new(s.x, s.y + LAYER.Detail, s.z) * CFrame.Angles(0, s.yaw, 0)
			for _ = 1, rng:NextInteger(3, 5) do
				local len = rng:NextNumber(1.2, 2.6)
				local turn = CFrame.Angles(0, rng:NextNumber(-0.7, 0.7), 0)
				cf = cf * turn
				flat(m, "Sol", cf * CFrame.new(0, 0, -len / 2), 0.22, len, GREY_DARK)
				cf = cf * CFrame.new(0, 0, -len)
				if rng:NextNumber() < 0.35 then
					local branch = cf
						* CFrame.Angles(0, rng:NextNumber(0.6, 1.2) * (if rng:NextNumber() < 0.5 then -1 else 1), 0)
					flat(m, "Sol", branch * CFrame.new(0, 0, -0.6), 0.15, 1.2, GREY_DARK)
				end
			end
		end,
	},
	Paves = { -- îlot de vieux pavés qui ressortent
		radius = 3,
		build = function(s: Spot, m: Model)
			blob(
				s.scene,
				m,
				"Pierre",
				s.x,
				s.z,
				s.y + LAYER.Detail,
				s.scene.rng:NextNumber(4, 7),
				Color3.fromRGB(165, 158, 146),
				{
					Material = Enum.Material.Cobblestone,
				}
			)
		end,
	},
	Terre = { -- herbe pelée, terre battue
		radius = 3,
		build = function(s: Spot, m: Model)
			local color = jitter(s.scene.rng, Color3.fromRGB(150, 118, 80), 0.05)
			blob(s.scene, m, "Terre", s.x, s.z, s.y + LAYER.Detail, s.scene.rng:NextNumber(5, 9), color, {
				Material = Enum.Material.Ground,
			})
		end,
	},
	Marquage = { -- bandes de sécurité jaunes et noires peintes au sol
		radius = 3,
		build = function(s: Spot, m: Model)
			local cf = CFrame.new(s.x, s.y + LAYER.Detail, s.z) * CFrame.Angles(0, s.yaw, 0)
			flat(m, "Peinture", cf, 1.4, 7, Color3.fromRGB(245, 200, 30))
			for i = -2, 2 do
				flat(
					m,
					"Peinture",
					cf * CFrame.new(0, 0.02, i * 1.4) * CFrame.Angles(0, math.rad(35), 0),
					0.5,
					1.2,
					Color3.fromRGB(30, 30, 30)
				)
			end
		end,
	},
	Confettis = {
		radius = 2,
		build = function(s: Spot, m: Model)
			local rng = s.scene.rng
			for _ = 1, 9 do
				local a, dist = rng:NextNumber(0, math.pi * 2), rng:NextNumber(0, 2.2)
				local cf = CFrame.new(s.x + math.cos(a) * dist, s.y + LAYER.Detail, s.z + math.sin(a) * dist)
					* CFrame.Angles(0, rng:NextNumber(0, math.pi), 0)
				flat(m, "Papier", cf, 0.35, 0.35, Color3.fromHSV(rng:NextNumber(), 0.7, 1))
			end
		end,
	},
	Touffe = { -- herbes folles qui poussent entre les dalles
		radius = 1,
		build = function(s: Spot, m: Model)
			local rng = s.scene.rng
			local green = jitter(rng, Color3.fromRGB(110, 160, 70), 0.08)
			for i = 1, 4 do
				local a = i / 4 * math.pi * 2 + rng:NextNumber(-0.4, 0.4)
				local h = rng:NextNumber(0.8, 1.6)
				local cf = CFrame.new(s.x, s.y, s.z)
					* CFrame.Angles(0, a, 0)
					* CFrame.Angles(math.rad(rng:NextNumber(15, 35)), 0, 0)
					* CFrame.new(0, h / 2, 0)
				piece(m, "Herbe", Vector3.new(0.25, h, 0.12), cf, green)
			end
		end,
	},
	Traces = { -- traces de dérapage noires en arc
		radius = 3,
		build = function(s: Spot, m: Model)
			local rng = s.scene.rng
			local bend = rng:NextNumber(0.15, 0.3) * (if rng:NextNumber() < 0.5 then -1 else 1)
			for _, offset in { -0.9, 0.9 } do
				local cf = CFrame.new(s.x, s.y + LAYER.Detail, s.z)
					* CFrame.Angles(0, s.yaw, 0)
					* CFrame.new(offset, 0, 0)
				for _ = 1, 4 do
					cf = cf * CFrame.Angles(0, bend, 0)
					flat(
						m,
						"Caoutchouc",
						cf * CFrame.new(0, 0, -0.9),
						0.45,
						1.9,
						Color3.fromRGB(40, 38, 40),
						{ Transparency = 0.35 }
					)
					cf = cf * CFrame.new(0, 0, -1.8)
				end
			end
		end,
	},
}

----------------------------------------------------------------------
-- Déchets (petits objets 3D posés au sol)
----------------------------------------------------------------------
local function lying(s: Spot, height: number): CFrame
	return CFrame.new(s.x, s.y + height / 2, s.z) * CFrame.Angles(0, s.yaw, 0)
end

local CAN_COLORS = {
	Color3.fromRGB(220, 50, 50),
	Color3.fromRGB(60, 160, 80),
	Color3.fromRGB(50, 110, 210),
	Color3.fromRGB(240, 190, 40),
}

Sol.Dechets = {
	Papier = {
		radius = 0.8,
		build = function(s: Spot, m: Model)
			local rng = s.scene.rng
			local white = jitter(rng, Color3.fromRGB(240, 236, 225), 0.06)
			if rng:NextNumber() < 0.5 then
				piece(m, "Papier", Vector3.new(0.9, 0.9, 0.9), lying(s, 0.8), white, Enum.PartType.Ball)
			else
				local cf = CFrame.new(s.x, s.y + LAYER.Detail + 0.03, s.z)
					* CFrame.Angles(0, s.yaw, math.rad(rng:NextNumber(-4, 4)))
				piece(m, "Papier", Vector3.new(1.4, 0.06, 1.9), cf, white)
			end
		end,
	},
	Canette = {
		radius = 0.8,
		build = function(s: Spot, m: Model)
			local rng = s.scene.rng
			local color = CAN_COLORS[rng:NextInteger(1, #CAN_COLORS)]
			local squashed = rng:NextNumber() < 0.4
			local h = if squashed then 0.5 else 1.3
			-- couchée : l'axe du cylindre (X) reste horizontal
			piece(m, "Metal", Vector3.new(h, 0.7, 0.7), lying(s, 0.7), color, Enum.PartType.Cylinder)
			piece(
				m,
				"Metal",
				Vector3.new(0.06, 0.6, 0.6),
				lying(s, 0.7) * CFrame.new(h / 2, 0, 0),
				Color3.fromRGB(200, 200, 205),
				Enum.PartType.Cylinder
			)
		end,
	},
	BarquetteFrites = {
		radius = 1.2,
		build = function(s: Spot, m: Model)
			local rng = s.scene.rng
			local base = lying(s, 0.9) * CFrame.Angles(0, 0, math.rad(80))
			piece(m, "Papier", Vector3.new(0.9, 1.2, 0.8), base, Color3.fromRGB(220, 45, 40))
			local fry = Color3.fromRGB(250, 210, 90)
			for i = 1, 5 do
				local cf = CFrame.new(s.x, s.y + 0.12, s.z)
					* CFrame.Angles(0, s.yaw + rng:NextNumber(-1, 1), 0)
					* CFrame.new(rng:NextNumber(0.6, 1.8), 0, rng:NextNumber(-0.6, 0.6))
				piece(m, "Nourriture", Vector3.new(0.18, 0.18, 1), cf * CFrame.Angles(0, i, 0), fry)
			end
		end,
	},
	Arete = { -- arête de sardine
		radius = 1.4,
		build = function(s: Spot, m: Model)
			local bone = Color3.fromRGB(235, 232, 220)
			local cf = lying(s, 0.15)
			piece(m, "Nourriture", Vector3.new(0.12, 0.12, 2.4), cf, bone)
			for i = -2, 2 do
				for _, side in { -1, 1 } do
					piece(
						m,
						"Nourriture",
						Vector3.new(0.6, 0.08, 0.08),
						cf * CFrame.new(side * 0.3, 0, i * 0.35) * CFrame.Angles(0, side * 0.5, 0),
						bone
					)
				end
			end
			piece(
				m,
				"Nourriture",
				Vector3.new(0.5, 0.35, 0.55),
				cf * CFrame.new(0, 0.1, -1.4),
				Color3.fromRGB(170, 180, 190)
			)
		end,
	},
	Corde = { -- rouleau de corde
		radius = 1.5,
		build = function(s: Spot, m: Model)
			local rope = Color3.fromRGB(180, 145, 95)
			disc(m, "Toile", s.x, s.z, s.y + 0.2, 2.8, rope, { Size = Vector3.new(0.4, 2.8, 2.8) })
			disc(
				m,
				"Toile",
				s.x,
				s.z,
				s.y + 0.45,
				1.3,
				Color3.fromRGB(120, 92, 60),
				{ Size = Vector3.new(0.1, 1.3, 1.3) }
			)
		end,
	},
	Pneu = {
		radius = 1.8,
		build = function(s: Spot, m: Model)
			disc(
				m,
				"Caoutchouc",
				s.x,
				s.z,
				s.y + 0.45,
				3.2,
				Color3.fromRGB(40, 40, 45),
				{ Size = Vector3.new(0.9, 3.2, 3.2) }
			)
			disc(
				m,
				"Caoutchouc",
				s.x,
				s.z,
				s.y + 0.92,
				1.6,
				Color3.fromRGB(20, 20, 22),
				{ Size = Vector3.new(0.05, 1.6, 1.6) }
			)
		end,
	},
	Bouteille = {
		radius = 0.8,
		build = function(s: Spot, m: Model)
			local glass = Color3.fromRGB(70, 150, 90)
			local cf = lying(s, 0.6)
			piece(m, "Verre", Vector3.new(1.2, 0.6, 0.6), cf, glass, Enum.PartType.Cylinder, { Transparency = 0.2 })
			piece(
				m,
				"Verre",
				Vector3.new(0.6, 0.25, 0.25),
				cf * CFrame.new(0.85, 0, 0),
				glass,
				Enum.PartType.Cylinder,
				{ Transparency = 0.2 }
			)
		end,
	},
	Planche = {
		radius = 1.6,
		build = function(s: Spot, m: Model)
			local rng = s.scene.rng
			local cf = lying(s, 0.25) * CFrame.Angles(0, 0, math.rad(rng:NextNumber(-3, 3)))
			piece(
				m,
				"Bois",
				Vector3.new(0.9, 0.25, rng:NextNumber(2.5, 3.5)),
				cf,
				jitter(rng, Color3.fromRGB(170, 130, 85), 0.08)
			)
		end,
	},
	Carton = {
		radius = 1.6,
		build = function(s: Spot, m: Model)
			local brown = Color3.fromRGB(190, 150, 100)
			if s.scene.rng:NextNumber() < 0.5 then
				piece(m, "Papier", Vector3.new(2.6, 0.12, 2), lying(s, 0.12), brown)
			else
				local cf = lying(s, 1.4)
				piece(m, "Papier", Vector3.new(1.8, 1.4, 1.6), cf, brown)
				piece(
					m,
					"Papier",
					Vector3.new(1.8, 0.08, 0.8),
					cf * CFrame.new(0, 0.9, 1.1) * CFrame.Angles(math.rad(-50), 0, 0),
					brown:Lerp(Color3.new(), 0.1)
				)
			end
		end,
	},
	Palette = {
		radius = 2.2,
		build = function(s: Spot, m: Model)
			local wood = Color3.fromRGB(185, 145, 95)
			local cf = lying(s, 0.5)
			for i = -1, 1 do
				piece(
					m,
					"Bois",
					Vector3.new(0.6, 0.3, 3),
					cf * CFrame.new(i * 1.4, -0.1, 0),
					wood:Lerp(Color3.new(), 0.15)
				)
			end
			for i = -2, 2 do
				piece(m, "Bois", Vector3.new(3.4, 0.15, 0.45), cf * CFrame.new(0, 0.12, i * 0.65), wood)
			end
		end,
	},
	SaucisseTombee = {
		radius = 1,
		build = function(s: Spot, m: Model)
			local color = Color3.fromRGB(200, 95, 70)
			local cf = lying(s, 0.5)
			piece(m, "Nourriture", Vector3.new(1.4, 0.5, 0.5), cf, color, Enum.PartType.Cylinder)
			for _, side in { -1, 1 } do
				piece(
					m,
					"Nourriture",
					Vector3.new(0.5, 0.5, 0.5),
					cf * CFrame.new(side * 0.7, 0, 0),
					color,
					Enum.PartType.Ball
				)
			end
		end,
	},
	Gobelet = {
		radius = 0.8,
		build = function(s: Spot, m: Model)
			local rng = s.scene.rng
			local cf = lying(s, 0.7)
			piece(
				m,
				"Plastique",
				Vector3.new(1.1, 0.7, 0.7),
				cf,
				if rng:NextNumber() < 0.5 then Color3.fromRGB(240, 90, 120) else Color3.fromRGB(80, 190, 220),
				Enum.PartType.Cylinder
			)
			piece(
				m,
				"Plastique",
				Vector3.new(1.4, 0.1, 0.1),
				cf * CFrame.new(0.9, 0.1, 0) * CFrame.Angles(0, 0, 0.3),
				Color3.fromRGB(250, 250, 250)
			)
		end,
	},
	Ticket = {
		radius = 1,
		build = function(s: Spot, m: Model)
			local rng = s.scene.rng
			for _ = 1, 3 do
				local cf = CFrame.new(
					s.x + rng:NextNumber(-1, 1),
					s.y + LAYER.Detail + 0.03,
					s.z + rng:NextNumber(-1, 1)
				) * CFrame.Angles(0, rng:NextNumber(0, math.pi), 0)
				piece(
					m,
					"Papier",
					Vector3.new(0.5, 0.05, 1),
					cf,
					if rng:NextNumber() < 0.5 then Color3.fromRGB(230, 60, 60) else Color3.fromRGB(250, 200, 50)
				)
			end
		end,
	},
	PopCorn = {
		radius = 1.2,
		build = function(s: Spot, m: Model)
			local rng = s.scene.rng
			local cf = lying(s, 0.9) * CFrame.Angles(0, 0, math.rad(85))
			piece(m, "Papier", Vector3.new(0.9, 1.3, 0.9), cf, Color3.fromRGB(230, 50, 50))
			piece(m, "Papier", Vector3.new(0.92, 0.3, 0.92), cf, Color3.fromRGB(250, 250, 250))
			for _ = 1, 6 do
				local p = CFrame.new(s.x, s.y + 0.18, s.z)
					* CFrame.Angles(0, s.yaw, 0)
					* CFrame.new(rng:NextNumber(0.8, 2), 0, rng:NextNumber(-0.7, 0.7))
				piece(
					m,
					"Nourriture",
					Vector3.new(0.35, 0.35, 0.35),
					p,
					Color3.fromRGB(255, 245, 210),
					Enum.PartType.Ball
				)
			end
		end,
	},
	BatonBarbeAPapa = {
		radius = 1,
		build = function(s: Spot, m: Model)
			local cf = lying(s, 0.12)
			piece(m, "Bois", Vector3.new(0.12, 0.12, 2.2), cf, Color3.fromRGB(240, 230, 210))
			piece(
				m,
				"Sucre",
				Vector3.new(0.9, 0.9, 0.9),
				cf * CFrame.new(0, 0.3, -1.1),
				Color3.fromRGB(255, 150, 200),
				Enum.PartType.Ball
			)
		end,
	},
}

----------------------------------------------------------------------
-- Chemins et piste de la Bétonnière
----------------------------------------------------------------------
-- Bande le long d'une ligne brisée, découpée en morceaux qui suivent les sols plats.
local function ribbon(scene: Scene, m: Model, points: { Vector3 }, style: any)
	local width, chunkLen = style.width, 24
	for i = 1, #points - 1 do
		local a, b = Vector3.new(points[i].X, 0, points[i].Z), Vector3.new(points[i + 1].X, 0, points[i + 1].Z)
		local len = (b - a).Magnitude
		if len < 0.1 then
			continue
		end
		local dir = (b - a) / len
		local n = math.max(1, math.ceil(len / chunkLen))
		for k = 0, n - 1 do
			local p0 = a + dir * (len * k / n)
			local p1 = a + dir * (len * (k + 1) / n)
			local mid = (p0 + p1) / 2
			local y = surfaceY(scene, mid.X, mid.Z)
			local cf =
				CFrame.lookAt(Vector3.new(mid.X, y + style.layer, mid.Z), Vector3.new(p1.X, y + style.layer, p1.Z))
			local segLen = len / n + 0.2
			flat(m, style.materiau, cf, width, segLen, style.color, style.opts)
			for _, line in style.lines or {} do
				flat(
					m,
					line.materiau,
					cf * CFrame.new(line.offset, line.layer - style.layer, 0),
					line.width,
					segLen,
					line.color,
					line.opts
				)
			end
		end
		-- Coin arrondi au bout du segment
		if i < #points - 1 then
			local y = surfaceY(scene, b.X, b.Z)
			disc(m, style.materiau, b.X, b.Z, y + style.layer, width, style.color, style.opts)
		end
	end
end

local function buildPaths(scene: Scene, paths: { { Vector3 } }, payloadPath: { Vector3 }?)
	local def = scene.def
	if def.PathWidth and def.PathWidth > 0 then
		local lines = nil
		if def.PathBorder then
			lines = {}
			for _, side in { -1, 1 } do
				table.insert(lines, {
					materiau = "Peinture",
					offset = side * (def.PathWidth / 2 - 0.3),
					width = 0.5,
					color = def.PathBorder,
					layer = LAYER.Bord,
				})
			end
		end
		for _, points in paths do
			local m = newModel(scene, "Chemins", "Chemin")
			ribbon(scene, m, points, {
				width = def.PathWidth,
				materiau = "Sol",
				color = def.PathColor or Color3.fromRGB(170, 160, 145),
				layer = LAYER.Chemin,
				opts = { Material = material(def.PathMaterial) },
				lines = lines,
			})
		end
	end
	if payloadPath and def.TrackWidth and def.TrackWidth > 0 then
		local m = newModel(scene, "Chemins", "PisteBetonniere")
		local lines = nil
		if def.Ruts then
			lines = {}
			for _, side in { -1, 1 } do
				table.insert(lines, {
					materiau = "Caoutchouc",
					offset = side * def.TrackWidth * 0.27,
					width = 0.8,
					color = (def.TrackColor or Color3.fromRGB(150, 120, 90)):Lerp(Color3.new(), 0.35),
					layer = LAYER.Bord,
					opts = { Transparency = 0.25 },
				})
			end
		end
		ribbon(scene, m, payloadPath, {
			width = def.TrackWidth,
			materiau = "Terre",
			color = def.TrackColor or Color3.fromRGB(150, 120, 90),
			layer = LAYER.Chemin,
			opts = { Material = material(def.TrackMaterial) },
			lines = lines,
		})
	end
end

----------------------------------------------------------------------
-- Habillage complet
----------------------------------------------------------------------
--[[
	Habille le sol de la carte `map` d'après la fiche `def` (Config.Sols.<carte>).
	`paths` : chemins de la carte (lignes brisées), `payloadPath` : chemin de la
	Bétonnière. Renvoie le nombre d'éléments posés.
]]
function Sol.apply(map: Instance, def: any, paths: { { Vector3 } }?, payloadPath: { Vector3 }?): number
	local ground = map:FindFirstChild("Sol")
	if not (def and ground and ground:IsA("BasePart")) then
		return 0
	end
	ground.Material = material(def.Material)
	if def.Color then
		ground.Color = def.Color
	end
	-- Les allées déjà dessinées par la carte prennent la matière des chemins.
	for _, d in map:GetChildren() do
		if d:IsA("BasePart") and string.sub(d.Name, 1, 5) == "Allee" then
			d.Material = material(def.PathMaterial)
		end
	end

	local scene = scan(map, ground, def)
	local root = Instance.new("Folder")
	root.Name = "HabillageSol"
	root.Parent = map
	for _, name in { "Teintes", "Chemins", "Details", "Dechets" } do
		local f = Instance.new("Folder")
		f.Name = name
		f.Parent = root
		scene.folders[name] = f
	end
	local rng, b = scene.rng, scene.bounds
	local count = 0

	-- Grandes taches de teinte (ignorent les bâtiments : elles passent dessous).
	local tints = { def.TintColor, def.TintColor2 }
	for i = 1, def.Tints or 0 do
		local color = tints[(i % 2) + 1] or tints[1]
		if color then
			local m = newModel(scene, "Teintes", "Teinte")
			-- La tache reste sur le sol : son centre est assez loin du bord (≈ 0,75 × taille).
			local size = rng:NextNumber(0.5, 1) * (def.TintSize or 24)
			local edge = size * 0.75
			local function inside(lo: number, hi: number): number
				return if hi > lo then rng:NextNumber(lo, hi) else (lo + hi) / 2
			end
			local x = inside(b.minX + edge, b.maxX - edge)
			local z = inside(b.minZ + edge, b.maxZ - edge)
			blob(scene, m, "Sol", x, z, b.top + LAYER.Teinte, size, color, {
				Material = ground.Material,
			})
			count += 1
		end
	end

	buildPaths(scene, paths or {}, payloadPath)

	local function scatter(kinds: { [string]: any }, counts: { [string]: number }?, folder: string, nearWall: number)
		if not counts then
			return
		end
		-- Ordre stable (les tables Luau ne le garantissent pas) : même carte à chaque partie.
		local names = {}
		for name in counts do
			table.insert(names, name)
		end
		table.sort(names)
		for _, name in names do
			local kind = kinds[name]
			for _ = 1, if kind then counts[name] else 0 do
				local spot = findSpot(scene, kind.radius, nearWall)
				if spot then
					local m = newModel(scene, folder, name)
					kind.build({
						scene = scene,
						x = spot.X,
						z = spot.Y,
						y = surfaceY(scene, spot.X, spot.Y),
						yaw = rng:NextNumber(0, math.pi * 2),
					}, m)
					count += 1
				end
			end
		end
	end
	scatter(Sol.Details, def.Details, "Details", 0.25)
	scatter(Sol.Dechets, def.Dechets, "Dechets", def.NearWalls or 0.5)
	return count
end

return Sol
