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

	Modèle importé (Meshy retravaillé dans Blender, une MeshPart par matériau) : s'il
	existe dans ReplicatedStorage.Assets.Structures.<Objet>, il remplace les pièces
	Roblox. Il est mis à l'échelle de la taille voulue (proportions gardées), posé au
	sol, et ses maillages ne bloquent rien : une boîte invisible (dossier Collision)
	garde exactement la collision de la version en pièces.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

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

-- Dossier des modèles importés (ReplicatedStorage.Assets.Structures), s'il existe.
local function templateFolder(): Instance?
	-- pcall : hors Roblox (tests Lune), ReplicatedStorage n'a pas FindFirstChild.
	local ok, assets = pcall(function()
		return ReplicatedStorage:FindFirstChild("Assets")
	end)
	return ok and assets and assets:FindFirstChild("Structures") or nil
end

-- Le modèle importé d'un objet, s'il existe.
function Props.template(name: string): Model?
	local folder = templateFolder()
	local template = folder and folder:FindFirstChild(name)
	if template and template:IsA("Model") then
		return template
	end
	return nil
end

function Props.hasTemplates(): boolean
	local folder = templateFolder()
	return folder ~= nil and #folder:GetChildren() > 0
end

-- Les modèles Meshy regardent vers +Z une fois importés : on les tourne de 180° pour
-- que leur face avant suive -Z, l'avant des objets du jeu (CFrame.lookAt). Un modèle
-- déjà tourné dans Blender porte l'attribut « Avant » (degrés) qui remplace ce réglage.
Props.TemplateYaw = 180

-- Boîte englobante d'un modèle importé. Hors Roblox (outils Lune), GetBoundingBox
-- n'existe pas : on la calcule à partir des pièces (axes du monde).
local function templateBox(template: Model): (CFrame, Vector3)
	local ok, cf, size = pcall(function()
		return template:GetBoundingBox()
	end)
	if ok then
		return cf, size
	end
	local mn, mx
	for _, p in template:GetDescendants() do
		if p:IsA("BasePart") then
			local c, h = p.CFrame, p.Size / 2
			local half = Vector3.new(
				math.abs(c.RightVector.X) * h.X + math.abs(c.UpVector.X) * h.Y + math.abs(c.LookVector.X) * h.Z,
				math.abs(c.RightVector.Y) * h.X + math.abs(c.UpVector.Y) * h.Y + math.abs(c.LookVector.Y) * h.Z,
				math.abs(c.RightVector.Z) * h.X + math.abs(c.UpVector.Z) * h.Y + math.abs(c.LookVector.Z) * h.Z
			)
			mn = if mn then mn:Min(c.Position - half) else c.Position - half
			mx = if mx then mx:Max(c.Position + half) else c.Position + half
		end
	end
	return CFrame.new((mn + mx) / 2), mx - mn
end

export type PlaceOptions = {
	tile: boolean?, -- répéter le modèle sur la longueur (X) au lieu de l'étirer
	fit: string?, -- "height" : seule la hauteur fixe l'échelle
}

--[[
	Pose une copie du modèle importé `templateName` (sans collision) : `base` est le
	centre au sol, l'avant vers -Z local ; `size` la boîte voulue (largeur X, hauteur,
	profondeur Z). L'échelle garde les proportions du modèle.
]]
function Props.placeTemplate(
	templateName: string,
	objet: string,
	parent: Instance,
	base: CFrame,
	size: Vector3,
	options: PlaceOptions?
): Model?
	local template = Props.template(templateName)
	if not template then
		return nil
	end
	local opts = options or {}
	local avant = template:GetAttribute("Avant")
	local yaw = math.rad(if typeof(avant) == "number" then avant else Props.TemplateYaw)
	local box, ext = templateBox(template)
	-- Échelle par axe : le modèle remplit la boîte voulue (les murs invisibles du
	-- gameplay restent couverts), sans déformer plus que ×3 par rapport à la hauteur
	-- (au-delà, un immeuble fin laissait des murs invisibles autour de lui).
	local sy = size.Y / ext.Y
	local function clampAxis(v: number): number
		return math.clamp(v, sy * 0.4, sy * 3)
	end
	local sx, sz
	local count = 1
	if opts.fit == "height" then
		sx, sz = sy, sy
	elseif opts.tile then
		sz = clampAxis(size.Z / ext.Z)
		count = math.max(1, math.floor(size.X / (ext.X * sy) + 0.5))
		sx = size.X / count / ext.X
	else
		sx, sz = clampAxis(size.X / ext.X), clampAxis(size.Z / ext.Z)
	end
	local scale = Vector3.new(sx, sy, sz)
	local holder = Instance.new("Model")
	holder.Name = objet
	holder:SetAttribute("Objet", objet)
	for i = 1, count do
		local x = if count > 1 then -size.X / 2 + size.X * (i - 0.5) / count else 0
		-- Posé au sol, centré : on part de la boîte englobante, pas du pivot importé.
		local target = base * CFrame.new(x, 0, 0) * CFrame.Angles(0, yaw, 0) * CFrame.new(0, ext.Y * sy / 2, 0)
		for _, d in template:GetDescendants() do
			if d:IsA("BasePart") then
				local rel = box:ToObjectSpace(d.CFrame)
				local p = d:Clone()
				for _, child in p:GetChildren() do
					if child:IsA("BasePart") then
						child:Destroy()
					end
				end
				-- Taille dans le repère de la pièce (les pièces importées ne sont pas tournées).
				local r = rel.Rotation
				local function axisScale(v: Vector3): number
					return math.abs(v.X) * scale.X + math.abs(v.Y) * scale.Y + math.abs(v.Z) * scale.Z
				end
				p.Size = Vector3.new(
					d.Size.X * axisScale(r.RightVector),
					d.Size.Y * axisScale(r.UpVector),
					d.Size.Z * axisScale(-r.LookVector)
				)
				p.CFrame = target * CFrame.new(rel.Position * scale) * r
				p.Anchored = true
				p.CanCollide = false
				p.CanQuery = false
				p.CanTouch = false
				p.Parent = holder
			end
		end
	end
	holder.Parent = parent
	return holder
end

--[[
	Pose le modèle importé `name` si il existe, sinon renvoie nil (l'appelant
	construit alors la version en pièces). `size` : boîte voulue en studs (largeur,
	hauteur, profondeur) ; `collision` : boîtes {taille, décalage depuis le centre au
	sol} qui bloquent joueurs et tirs (par défaut, toute la boîte).
	`templateName` : modèle à utiliser s'il diffère de `name` (fiche « Objet »).
]]
function Props.fromTemplate(
	name: string,
	parent: Instance,
	base: CFrame,
	size: Vector3,
	collision: { { Vector3 } }?,
	templateName: string?,
	options: PlaceOptions?
): Model?
	local m = Props.placeTemplate(templateName or name, name, parent, base, size, options)
	if not m then
		return nil
	end
	local hit = Instance.new("Folder")
	hit.Name = "Collision"
	for _, c in collision or { { size, Vector3.new(0, size.Y / 2, 0) } } do
		local p = Instance.new("Part")
		p.Name = "Collision"
		p.Anchored = true
		p.Transparency = 1
		p.CastShadow = false
		p.Size = c[1]
		p.CFrame = base * CFrame.new(c[2])
		p.Parent = hit
	end
	hit.Parent = m
	return m
end

local piece = Props.piece
local C = Props.Colors
local UPRIGHT = CFrame.Angles(0, 0, math.rad(90)) -- cylindres Roblox : axe X → axe Y

-- Caisse en bois avec renforts métalliques. `base` : centre au sol.
function Props.crate(parent: Instance, base: CFrame, size: number, wood: Color3?): Model
	local imported = Props.fromTemplate("Caisse", parent, base, Vector3.new(size, size, size))
	if imported then
		return imported
	end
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
	local imported = Props.fromTemplate("Tonneau", parent, base, Vector3.new(diameter, height, diameter))
	if imported then
		return imported
	end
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
-- `base` : centre au sol, le comptoir regarde vers -Z local. Modèle importé haut de
-- 14 studs (~2,5 personnages) : l'auvent passe au-dessus des têtes.
function Props.stand(parent: Instance, base: CFrame, width: number, stripe: Color3, name: string?): Model
	local imported = Props.fromTemplate(name or "Stand", parent, base, Vector3.new(width, 14, 8), {
		{ Vector3.new(width, 4, 3), Vector3.new(0, 2, -2.5) },
		{ Vector3.new(width, 13, 1), Vector3.new(0, 6.5, 3) },
	}, "StandJeu")
	if imported then
		return imported
	end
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
	local imported = Props.fromTemplate("Reverbere", parent, base, Vector3.new(1.6, h + 1.4, 1.6), {
		{ Vector3.new(0.6, h, 0.6), Vector3.new(0, h / 2, 0) },
	}, nil, { fit = "height" })
	if imported then
		return imported
	end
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
-- `name` : « Wagonnet » pour les wagonnets des montagnes russes (même gabarit).
function Props.bumperCar(parent: Instance, base: CFrame, paint: Color3, name: string?): Model
	local objet = name or "AutoTamponneuse"
	local imported = Props.fromTemplate(objet, parent, base, Vector3.new(5.6, 8, 7.6), {
		{ Vector3.new(5.6, 3.2, 7.6), Vector3.new(0, 1.6, 0) },
	}, nil, { fit = if objet == "Wagonnet" then "height" else nil })
	if imported then
		-- La pièce « Peinture » prend la couleur de la voiture (rouge, bleu, rose…).
		local body = imported:FindFirstChild("Peinture")
		if body and body:IsA("BasePart") then
			body.Color = paint
		end
		return imported
	end
	local m = model(objet, parent)
	piece(m, "Caoutchouc", Vector3.new(5.6, 1.2, 7.6), base * CFrame.new(0, 0.6, 0), C.Caoutchouc, true)
	piece(m, "Metal", Vector3.new(5, 2.4, 7), base * CFrame.new(0, 2, 0), paint, true)
	piece(m, "Metal", Vector3.new(4.2, 1.6, 2), base * CFrame.new(0, 3.6, 2.4), paint:Lerp(Color3.new(1, 1, 1), 0.3))
	piece(m, "Metal", Vector3.new(0.3, 8, 0.3), base * CFrame.new(0, 7, 3), C.Metal)
	return m
end

-- Kiosque à frites : cabane en bois, comptoir devant (-Z local), auvent rayé,
-- cornet de frites géant sur le toit. Le modèle importé fait 18 × 20 × 18 : à
-- l'échelle des maisons voisines (21 de haut) et du personnage (5,5). Collision :
-- la cabane (14 × 10 × 14), le cornet du toit reste décoratif.
function Props.kiosk(parent: Instance, base: CFrame, stripe: Color3?): Model
	local imported = Props.fromTemplate("Kiosque", parent, base, Vector3.new(18, 20, 18), {
		{ Vector3.new(14, 10, 14), Vector3.new(0, 5, 0) },
	})
	if imported then
		return imported
	end
	local m = model("Kiosque", parent)
	local red = stripe or Color3.fromRGB(226, 72, 52)
	piece(m, "Bois", Vector3.new(8, 6, 8), base * CFrame.new(0, 3, 0), C.Bois, true)
	piece(m, "BoisFonce", Vector3.new(8.4, 0.6, 1.4), base * CFrame.new(0, 3, -4.3), C.BoisFonce)
	for i = 0, 3 do
		piece(
			m,
			"Toile",
			Vector3.new(2, 0.3, 3),
			base * CFrame.new(-3 + 2 * i, 5.6, -5) * CFrame.Angles(math.rad(-18), 0, 0),
			if i % 2 == 0 then red else C.Toile
		)
	end
	piece(m, "Toile", Vector3.new(2.4, 2.4, 2.4), base * CFrame.new(0, 7, 0), red, false, Enum.PartType.Ball)
	piece(m, "Toile", Vector3.new(1.6, 1.4, 1.6), base * CFrame.new(0, 8.3, 0), Color3.fromRGB(255, 214, 40))
	return m
end

-- Barrière basse en bois (lisses et poteaux), le long de l'axe X local.
function Props.fence(parent: Instance, base: CFrame, length: number, color: Color3?): Model
	local imported = Props.fromTemplate("Barriere", parent, base, Vector3.new(length, 3.2, 0.6), {
		{ Vector3.new(length, 3.2, 0.5), Vector3.new(0, 1.6, 0) },
	}, nil, { tile = true })
	if imported then
		return imported
	end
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
	local imported = Props.fromTemplate("BarbeAPapa", parent, base, Vector3.new(5, h + 4, 5), {
		{ Vector3.new(0.6, h, 0.6), Vector3.new(0, h / 2, 0) },
	}, nil, { fit = "height" })
	if imported then
		return imported
	end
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
