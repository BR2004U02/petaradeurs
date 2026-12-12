--[[
	Props : objets du décor en plusieurs pièces, une pièce par matériau.

	Convention (pour la future plateforme admin qui posera les textures) :
	- chaque objet est un Model dont l'attribut « Objet » donne le type (Caisse, Tonneau…) ;
	- chaque pièce porte l'attribut « Materiau » (Bois, Metal, Toile, Plastique, Verre,
	  Caoutchouc, Pierre…) et s'appelle comme lui ;
	- une texture se pose donc par couple (Objet, Materiau) : « Caisse / Metal » habille
	  tous les renforts de toutes les caisses d'un coup.
	La pièce principale garde la collision ; les détails (renforts, cerclages, rayures)
	ne bloquent ni les tirs ni les joueurs, pour garder le même gameplay qu'en greybox.
]]

local Props = {}

Props.Colors = {
	Bois = Color3.fromRGB(196, 150, 100),
	BoisFonce = Color3.fromRGB(120, 88, 60),
	Metal = Color3.fromRGB(150, 155, 165),
	Toile = Color3.fromRGB(245, 240, 230),
	Caoutchouc = Color3.fromRGB(40, 40, 45),
	Verre = Color3.fromRGB(255, 235, 150),
	Pierre = Color3.fromRGB(150, 145, 135),
}

local function model(name: string, parent: Instance): Model
	local m = Instance.new("Model")
	m.Name = name
	m:SetAttribute("Objet", name)
	m.Parent = parent
	return m
end

-- Une pièce d'objet. `solid` : bloque joueurs et tirs (sinon simple détail visuel).
function Props.piece(
	m: Model,
	materiau: string,
	size: Vector3,
	cframe: CFrame,
	color: Color3,
	solid: boolean?,
	shape: Enum.PartType?
): Part
	local p = Instance.new("Part")
	p.Name = materiau
	p.Anchored = true
	p.Size = size
	p.CFrame = cframe
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then
		p.Shape = shape
	end
	if not solid then
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
	end
	p:SetAttribute("Materiau", materiau)
	p.Parent = m
	return p
end

local piece = Props.piece
local C = Props.Colors
local UPRIGHT = CFrame.Angles(0, 0, math.rad(90)) -- cylindres Roblox : axe X → axe Y

-- Caisse en bois avec renforts métalliques. `base` : centre au sol.
function Props.crate(parent: Instance, base: CFrame, size: number, wood: Color3?): Model
	local m = model("Caisse", parent)
	local center = base * CFrame.new(0, size / 2, 0)
	piece(m, "Bois", Vector3.new(size, size, size), center, wood or C.Bois, true)
	local band = 0.12 * size
	for _, y in { -0.5 + 0.06, 0.5 - 0.06 } do
		piece(m, "Metal", Vector3.new(size + 0.2, band, size + 0.2), center * CFrame.new(0, y * size, 0), C.Metal)
	end
	piece(m, "Metal", Vector3.new(size + 0.2, size + 0.2, band), center, C.Metal)
	return m
end

-- Tonneau en bois cerclé de métal.
function Props.barrel(parent: Instance, base: CFrame, height: number, diameter: number, hoop: Color3?): Model
	local m = model("Tonneau", parent)
	piece(
		m,
		"Bois",
		Vector3.new(height, diameter, diameter),
		base * CFrame.new(0, height / 2, 0) * UPRIGHT,
		C.BoisFonce,
		true,
		Enum.PartType.Cylinder
	)
	for _, y in { 0.2, 0.8 } do
		piece(
			m,
			"Metal",
			Vector3.new(0.4, diameter + 0.2, diameter + 0.2),
			base * CFrame.new(0, height * y, 0) * UPRIGHT,
			hoop or C.Metal,
			false,
			Enum.PartType.Cylinder
		)
	end
	return m
end

-- Stand de fête foraine : comptoir en bois, fond, auvent rayé en toile.
-- `base` : centre au sol, le comptoir regarde vers -Z local.
function Props.stand(parent: Instance, base: CFrame, width: number, stripe: Color3, name: string?): Model
	local m = model(name or "Stand", parent)
	piece(m, "Bois", Vector3.new(width, 4, 3), base * CFrame.new(0, 2, -2.5), C.Bois, true)
	piece(m, "Bois", Vector3.new(width, 10, 1), base * CFrame.new(0, 5, 3), C.BoisFonce, true)
	for _, x in { -width / 2, width / 2 } do
		piece(m, "Bois", Vector3.new(0.6, 10, 0.6), base * CFrame.new(x, 5, -3.5), C.BoisFonce)
	end
	local stripes = math.max(2, math.floor(width / 2))
	local w = width / stripes
	for i = 0, stripes - 1 do
		piece(
			m,
			"Toile",
			Vector3.new(w, 0.4, 8),
			base * CFrame.new(-width / 2 + w * (i + 0.5), 10.4, -0.5) * CFrame.Angles(math.rad(12), 0, 0),
			if i % 2 == 0 then stripe else C.Toile
		)
	end
	return m
end

-- Réverbère : poteau en métal, globe en verre lumineux.
function Props.lamp(parent: Instance, base: CFrame, height: number?): Model
	local h = height or 12
	local m = model("Reverbere", parent)
	piece(m, "Metal", Vector3.new(0.6, h, 0.6), base * CFrame.new(0, h / 2, 0), Color3.fromRGB(50, 55, 60), true)
	local bulb = piece(
		m,
		"Verre",
		Vector3.new(1.6, 1.6, 1.6),
		base * CFrame.new(0, h + 0.6, 0),
		C.Verre,
		false,
		Enum.PartType.Ball
	)
	bulb.Material = Enum.Material.Neon
	return m
end

-- Auto-tamponneuse : carrosserie en métal peint, pare-chocs en caoutchouc, perche.
function Props.bumperCar(parent: Instance, base: CFrame, paint: Color3): Model
	local m = model("AutoTamponneuse", parent)
	piece(m, "Caoutchouc", Vector3.new(5.6, 1.2, 7.6), base * CFrame.new(0, 0.6, 0), C.Caoutchouc, true)
	piece(m, "Metal", Vector3.new(5, 2.4, 7), base * CFrame.new(0, 2, 0), paint, true)
	piece(m, "Metal", Vector3.new(4.2, 1.6, 2), base * CFrame.new(0, 3.6, 2.4), paint:Lerp(Color3.new(1, 1, 1), 0.3))
	piece(m, "Metal", Vector3.new(0.3, 8, 0.3), base * CFrame.new(0, 7, 3), C.Metal)
	return m
end

-- Barrière basse en bois (lisses et poteaux), le long de l'axe X local.
function Props.fence(parent: Instance, base: CFrame, length: number, color: Color3?): Model
	local m = model("Barriere", parent)
	piece(m, "Bois", Vector3.new(length, 0.5, 0.4), base * CFrame.new(0, 2.6, 0), color or C.Toile, true)
	piece(m, "Bois", Vector3.new(length, 0.5, 0.4), base * CFrame.new(0, 1.4, 0), color or C.Toile, true)
	local posts = math.max(2, math.floor(length / 6) + 1)
	for i = 0, posts - 1 do
		local x = -length / 2 + length * i / (posts - 1)
		piece(m, "Bois", Vector3.new(0.5, 3.2, 0.5), base * CFrame.new(x, 1.6, 0), C.BoisFonce, true)
	end
	return m
end

-- Barbe à papa géante : bâton en bois, nuage rose.
function Props.cottonCandy(parent: Instance, base: CFrame, height: number?): Model
	local h = height or 10
	local m = model("BarbeAPapa", parent)
	piece(m, "Bois", Vector3.new(0.6, h, 0.6), base * CFrame.new(0, h / 2, 0), C.Bois)
	piece(
		m,
		"Sucre",
		Vector3.new(5, 5, 5),
		base * CFrame.new(0, h + 1.5, 0),
		Color3.fromRGB(255, 170, 210),
		false,
		Enum.PartType.Ball
	)
	return m
end

return Props
