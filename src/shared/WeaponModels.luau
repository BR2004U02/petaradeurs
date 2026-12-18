--[[
	WeaponModels : le modèle 3D de chaque arme, partagé par la vue à la première
	personne (client) et l'arme portée par le personnage (serveur).

	Même convention que les objets du décor (Props) pour la plateforme admin :
	- le Model porte l'attribut « Objet » = "Arme_<Id>" (ex. Arme_Piston) ;
	- chaque pièce porte l'attribut « Materiau » et s'appelle comme lui ;
	- l'admin pose une texture par couple (Objet, Materiau) : « Arme_Piston / Bois »
	  habille toute la crosse et le garde-main d'un coup.

	Deux sources possibles, dans cet ordre :
	1. un modèle importé (Meshy retravaillé dans Blender) rangé dans
	   ReplicatedStorage.Assets.Armes.<Id>.<Rareté> (une version par rareté :
	   Commun, PeuCommun, Rare, Epique, Legendaire ; à défaut la Commune, ou un
	   Model Armes.<Id> sans rareté) : pivot (WorldPivot) à la poignée, canon vers -Z ;
	   attributs du Model « Muzzle » et « Sight » (Vector3, repère de l'arme) ;
	   une pièce peut porter « Role » (Body, Bolt, Magazine, Cylinder, Drum, Crank,
	   Fan, Piston, Cork, Coils) et « Pivot » (Vector3, axe de rotation) ;
	   tools/import_armes.luau prépare ces modèles dans Studio ;
	2. sinon, le modèle en pièces Roblox décrit ici (Parts), toujours disponible.
	Le skin choisi à l'Armurerie (Config.WeaponSkins, option « skin ») choisit la
	source : « Pieces » force les blocs, « Modele » prend Assets.Armes.<Id>.<Model>.
	Peinture du Casier : les blocs ont leur pièce « Peinture » ; sur un modèle
	importé, Config.WeaponPaints dit quelles pièces la prennent (ex. AR15 :
	Polymere et Corps).

	Repère : origine à la poignée (main droite), l'arme pointe vers -Z, Y vers le haut.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(script.Parent.Config)

local WeaponModels = {}

-- Couleurs de base par matériau (l'admin les remplacera par des textures).
WeaponModels.Colors = {
	Bois = Color3.fromRGB(196, 132, 78),
	BoisFonce = Color3.fromRGB(120, 76, 46),
	Metal = Color3.fromRGB(92, 98, 112),
	Laiton = Color3.fromRGB(226, 178, 64),
	Caoutchouc = Color3.fromRGB(40, 40, 45),
	Acier = Color3.fromRGB(48, 50, 56),
	Polymere = Color3.fromRGB(34, 35, 38),
	Culasse = Color3.fromRGB(70, 72, 78),
	Verre = Color3.fromRGB(120, 210, 255),
	Peinture = Color3.fromRGB(226, 72, 52), -- remplacée par la couleur d'équipe ou du Casier
}

export type PartSpec = {
	M: string, -- matériau (Schema.Materials)
	Size: Vector3,
	At: CFrame, -- position dans le repère de l'arme
	Shape: string?, -- "Cylinder", "Ball" ou "Wedge"
	Role: string?, -- "Muzzle" (bouche du canon), "Bolt" (culasse animée), "Lens"
	Neon: boolean?,
}

local ALONG_Z = CFrame.Angles(0, math.rad(90), 0) -- cylindre Roblox : axe X → axe Z
local UP = CFrame.Angles(0, 0, math.rad(90)) -- cylindre Roblox : axe X → axe Y

local function cyl(m: string, diameter: number, length: number, at: Vector3, role: string?): PartSpec
	return {
		M = m,
		Size = Vector3.new(length, diameter, diameter),
		At = CFrame.new(at) * ALONG_Z,
		Shape = "Cylinder",
		Role = role,
	}
end

local function box(m: string, size: Vector3, at: CFrame, role: string?): PartSpec
	return { M = m, Size = size, At = at, Role = role }
end

----------------------------------------------------------------------
-- Canon à piston (Pistonneur) : fusil de précision à lunette, cartoon et
-- trapu, avec son gros piston en laiton sous le canon.
----------------------------------------------------------------------
local Piston: { PartSpec } = {
	-- Crosse en bois, talon en caoutchouc, appui-joue foncé, bande peinte
	box("Bois", Vector3.new(0.42, 0.62, 1.5), CFrame.new(0, -0.12, 1.35)),
	{
		M = "Bois",
		Size = Vector3.new(0.42, 0.34, 1.2),
		At = CFrame.new(0, -0.6, 1.45) * CFrame.Angles(0, math.rad(180), 0),
		Shape = "Wedge",
	},
	box("Caoutchouc", Vector3.new(0.46, 0.98, 0.16), CFrame.new(0, -0.28, 2.15)),
	box("BoisFonce", Vector3.new(0.44, 0.16, 0.9), CFrame.new(0, 0.25, 1.4)),
	box("Peinture", Vector3.new(0.47, 0.16, 0.9), CFrame.new(0, -0.05, 1.45)),
	-- Poignée pistolet et pontet
	box("BoisFonce", Vector3.new(0.32, 0.72, 0.36), CFrame.new(0, -0.42, 0.42) * CFrame.Angles(math.rad(-18), 0, 0)),
	box("Metal", Vector3.new(0.08, 0.06, 0.5), CFrame.new(0, -0.5, 0.05)),
	box("Metal", Vector3.new(0.08, 0.3, 0.06), CFrame.new(0, -0.37, -0.2)),
	box("Laiton", Vector3.new(0.06, 0.2, 0.06), CFrame.new(0, -0.32, 0.08)),
	-- Boîtier de culasse et manomètre
	box("Metal", Vector3.new(0.48, 0.5, 1.3), CFrame.new(0, 0.05, 0)),
	box("Laiton", Vector3.new(0.5, 0.12, 1.3), CFrame.new(0, -0.18, 0)),
	{
		M = "Laiton",
		Size = Vector3.new(0.1, 0.36, 0.36),
		At = CFrame.new(-0.27, 0.05, -0.2),
		Shape = "Cylinder",
	},
	{
		M = "Verre",
		Size = Vector3.new(0.04, 0.28, 0.28),
		At = CFrame.new(-0.33, 0.05, -0.2),
		Shape = "Cylinder",
		Role = "Lens",
	},
	-- Culasse (levier à boule), animée au réarmement
	{
		M = "Metal",
		Size = Vector3.new(0.4, 0.09, 0.09),
		At = CFrame.new(0.38, 0.12, 0.35),
		Shape = "Cylinder",
		Role = "Bolt",
	},
	{
		M = "Laiton",
		Size = Vector3.new(0.18, 0.18, 0.18),
		At = CFrame.new(0.6, 0.12, 0.35),
		Shape = "Ball",
		Role = "Bolt",
	},
	-- Garde-main en bois
	box("Bois", Vector3.new(0.46, 0.4, 1.6), CFrame.new(0, -0.04, -1.4)),
	box("BoisFonce", Vector3.new(0.48, 0.08, 1.6), CFrame.new(0, -0.22, -1.4)),
	-- Canon, frein de bouche à fentes, guidon
	cyl("Metal", 0.22, 2.6, Vector3.new(0, 0.1, -2.9)),
	cyl("Metal", 0.3, 0.12, Vector3.new(0, 0.1, -2.25)),
	cyl("Laiton", 0.4, 0.5, Vector3.new(0, 0.1, -4.35)),
	cyl("Metal", 0.44, 0.08, Vector3.new(0, 0.1, -4.2)),
	cyl("Metal", 0.44, 0.08, Vector3.new(0, 0.1, -4.5)),
	box("Metal", Vector3.new(0.06, 0.18, 0.1), CFrame.new(0, 0.28, -4.2)),
	-- Le gros piston sous le canon, avec ses colliers
	cyl("Laiton", 0.3, 1.9, Vector3.new(0, -0.24, -3)),
	cyl("Metal", 0.38, 0.12, Vector3.new(0, -0.24, -2.1)),
	cyl("Metal", 0.38, 0.12, Vector3.new(0, -0.24, -3.9)),
	box("Metal", Vector3.new(0.1, 0.36, 0.1), CFrame.new(0, -0.07, -3.9)),
	-- Lunette : tube, cloche avant, oculaire, tourelle, colliers, lentilles
	cyl("Metal", 0.28, 1.6, Vector3.new(0, 0.6, -0.15)),
	cyl("Metal", 0.44, 0.42, Vector3.new(0, 0.62, -1.1)),
	cyl("Metal", 0.38, 0.32, Vector3.new(0, 0.6, 0.78)),
	cyl("Caoutchouc", 0.4, 0.1, Vector3.new(0, 0.6, 0.98)),
	{
		M = "Laiton",
		Size = Vector3.new(0.18, 0.2, 0.2),
		At = CFrame.new(0, 0.82, -0.15) * UP,
		Shape = "Cylinder",
	},
	box("Laiton", Vector3.new(0.34, 0.08, 0.08), CFrame.new(0, 0.62, -0.15)),
	box("Metal", Vector3.new(0.16, 0.3, 0.16), CFrame.new(0, 0.38, -0.55)),
	box("Metal", Vector3.new(0.16, 0.3, 0.16), CFrame.new(0, 0.38, 0.3)),
	{
		M = "Verre",
		Size = Vector3.new(0.04, 0.38, 0.38),
		At = CFrame.new(0, 0.62, -1.32) * ALONG_Z,
		Shape = "Cylinder",
		Role = "Lens",
		Neon = true,
	},
	{
		M = "Verre",
		Size = Vector3.new(0.04, 0.3, 0.3),
		At = CFrame.new(0, 0.6, 0.95) * ALONG_Z,
		Shape = "Cylinder",
		Role = "Lens",
	},
}

WeaponModels.Parts = {
	Piston = Piston,
}

-- Position de la bouche du canon (départ des traçantes), par arme.
WeaponModels.Muzzle = {
	Piston = Vector3.new(0, 0.1, -4.65),
}

-- Oculaire de la lunette (pour épauler), par arme.
WeaponModels.Sight = {
	Piston = Vector3.new(0, 0.6, 1.05),
}

----------------------------------------------------------------------
-- Modèle simple pour les armes pas encore détaillées
----------------------------------------------------------------------
local LENGTHS = { Manivelle = 3, Bouchons = 1.5, Petards = 3, Fusil = 2.6 }

local function generic(id: string, def: { [string]: any }): ({ PartSpec }, Vector3)
	local length = LENGTHS[id] or 2.4
	local specs: { PartSpec } = {
		box("Peinture", Vector3.new(0.45, 0.55, length), CFrame.new(0, 0, -length / 2 + 0.5)),
		box("Metal", Vector3.new(0.47, 0.15, length * 0.6), CFrame.new(0, 0.25, -length / 2 + 0.5)),
		cyl("Metal", 0.32, 0.9, Vector3.new(0, 0.05, -length - 0.05)),
		box("Laiton", Vector3.new(0.35, 0.7, 0.6), CFrame.new(0, -0.5, -length / 2 + 0.2)),
	}
	specs[1].Role = "Body"
	if def.Kind == "Charge" then
		specs[4] = cyl("Laiton", 0.5, 1.2, Vector3.new(0, 0.1, 1.1))
	end
	return specs, Vector3.new(0, 0.05, -length - 0.5)
end

function WeaponModels.objectName(id: string): string
	return "Arme_" .. id
end

-- Fiche du skin demandé (Config.WeaponSkins), ou nil pour le skin par défaut.
local function skinDef(skin: string?): { [string]: any }?
	return if skin then Config.WeaponSkins[skin] else nil
end

-- Le modèle importé (Meshy, Studio) s'il existe : la version de la rareté
-- demandée, sinon la Commune, sinon un modèle unique sans rareté.
-- skin « Pieces » : aucun import (modèle en blocs) ; skin « Modele » :
-- Assets.Armes.<Id>.<Model>, ou à défaut le modèle Meshy.
local function imported(id: string, rarity: string?, skin: string?): Model?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = assets and assets:FindFirstChild("Armes")
	local entry = folder and folder:FindFirstChild(id)
	if not entry then
		return nil
	end
	local def = skinDef(skin)
	if def and def.Source == "Pieces" then
		return nil
	end
	if def and def.Source == "Modele" and def.Model then
		local model = entry:FindFirstChild(def.Model)
		if model and model:IsA("Model") then
			return model
		end
	end
	for _, name in { rarity or "Commun", "Commun" } do
		local version = entry:FindFirstChild(name)
		if version and version:IsA("Model") then
			return version
		end
	end
	if entry:IsA("Model") and entry:FindFirstChildWhichIsA("BasePart") then
		return entry
	end
	return nil
end

local skinAvailable: (id: string, skin: string, def: { [string]: any }?) -> boolean
-- Skin d'une arme quand le joueur n'en a choisi aucun (ou un indisponible) :
-- son DefaultSkin, sinon Config.DefaultWeaponSkin, sinon Cubique (toujours là).
function WeaponModels.defaultSkin(id: string): string
	local weapon = Config.Weapons[id]
	for _, skin in { weapon and weapon.DefaultSkin, Config.DefaultWeaponSkin } do
		if typeof(skin) == "string" and skinAvailable(id, skin) then
			return skin
		end
	end
	return "Cubique"
end

-- Le skin choisi s'il habille cette arme, sinon celui par défaut.
function WeaponModels.resolveSkin(id: string, skin: string?): string
	if typeof(skin) == "string" and skinAvailable(id, skin) then
		return skin
	end
	return WeaponModels.defaultSkin(id)
end

-- Vrai si l'arme a un modèle importé (réglages d'affichage propres).
function WeaponModels.hasImport(id: string, skin: string?): boolean
	return imported(id, nil, WeaponModels.resolveSkin(id, skin)) ~= nil
end

-- Vrai si le skin peut habiller cette arme maintenant : réservé à une autre arme
-- ou modèle pas encore importé = indisponible. Partagé par le serveur (vérifie
-- l'équipement) et l'Armurerie (tuile « bientôt »).
skinAvailable = function(id: string, skin: string, def: { [string]: any }?): boolean
	local d = def or skinDef(skin)
	if not d then
		return false
	end
	if d.Weapon and d.Weapon ~= id then
		return false
	end
	if d.Source == "Pieces" then
		return true
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = assets and assets:FindFirstChild("Armes")
	local entry = folder and folder:FindFirstChild(id)
	if not entry then
		return false
	end
	if d.Source == "Modele" then
		local model = d.Model and entry:FindFirstChild(d.Model)
		return model ~= nil and model:IsA("Model")
	end
	local weapon = Config.Weapons[id]
	if weapon and weapon.NoMeshy then
		return false
	end
	return imported(id, nil, nil) ~= nil
end
WeaponModels.skinAvailable = skinAvailable

-- Pièces d'un modèle importé qui prennent la peinture du Casier
-- (Config.WeaponPaints["<Arme>_<Skin>"], sinon Config.WeaponPaints["<Arme>"]),
-- en ensemble de Materiau. nil si l'arme n'en a pas.
function WeaponModels.paintedParts(id: string, skin: string?): { [string]: boolean }?
	local paints = Config.WeaponPaints or {}
	local entry = paints[id .. "_" .. WeaponModels.resolveSkin(id, skin)] or paints[id]
	if not entry or typeof(entry.Parts) ~= "string" then
		return nil
	end
	local set = {}
	for name in string.gmatch(entry.Parts, "[^,%s]+") do
		set[name] = true
	end
	return set
end

-- Vrai si une peinture change l'allure de l'arme dans ce skin : blocs Roblox
-- (pièce « Peinture »), modèle importé avec une pièce « Peinture » ou des pièces
-- listées dans Config.WeaponPaints. Faux pour les modèles Meshy sculptés d'un bloc.
function WeaponModels.takesPaint(id: string, skin: string?): boolean
	local resolved = WeaponModels.resolveSkin(id, skin)
	local template = imported(id, nil, resolved)
	if not template then
		return true
	end
	return template:FindFirstChild("Peinture", true) ~= nil or WeaponModels.paintedParts(id, resolved) ~= nil
end

export type BuildOptions = {
	rarity: string?, -- version du modèle importé (Config.WeaponRarities)
	skin: string?, -- skin choisi à l'Armurerie (Config.WeaponSkins)
	paint: Color3?, -- couleur des pièces « Peinture » (Casier ou équipe)
	paintMaterial: Enum.Material?,
	lockerPaint: boolean?, -- vrai : paint vient du Casier (peint aussi les pièces de Config.WeaponPaints)
	scale: number?,
	visual: boolean?, -- true : pièces sans collision ni requêtes (toujours le cas ici)
}

--[[
	Construit le modèle. Chaque pièce reçoit l'attribut « Offset » (CFrame dans le
	repère de l'arme, échelle comprise) : le client la place chaque image, le serveur
	la soude au personnage. Un Attachment « Muzzle » est posé sur la pièce principale.
]]
function WeaponModels.build(id: string, def: { [string]: any }, options: BuildOptions?): Model
	local opts = options or {}
	local scale = opts.scale or 1
	local model: Model
	local muzzlePos: Vector3

	local sight: Vector3? = nil
	local skin = WeaponModels.resolveSkin(id, opts.skin)
	local template = imported(id, opts.rarity, skin)
	-- Modèle importé : pièces peintes en plus de « Peinture », seulement avec une
	-- peinture du Casier (sans elle, l'arme garde ses couleurs d'origine).
	local painted = if template and opts.lockerPaint then WeaponModels.paintedParts(id, skin) else nil
	if template then
		model = template:Clone()
		model:SetAttribute("Importe", true)
		-- Les pièces sont rangées dans le repère de l'arme (origine à la poignée,
		-- canon vers -Z) par tools/import_armes.luau. Ne pas utiliser GetPivot :
		-- avec un PrimaryPart, il renvoie le centre (et la rotation) du corps,
		-- ce qui retournait l'arme et la collait à la caméra.
		local pivot = CFrame.new()
		local m = template:GetAttribute("Muzzle")
		local sg = template:GetAttribute("Sight")
		muzzlePos = (if typeof(m) == "Vector3" then m else Vector3.new(0, 0, -3)) * scale
		sight = if typeof(sg) == "Vector3" then sg * scale else nil
		for _, part in model:GetDescendants() do
			if part:IsA("BasePart") then
				if part:GetAttribute("Materiau") == nil then
					part:SetAttribute("Materiau", part.Name)
				end
				local offset = pivot:ToObjectSpace(part.CFrame)
				if scale ~= 1 then
					part.Size *= scale
					offset = CFrame.new(offset.Position * scale) * offset.Rotation
					local axis = part:GetAttribute("Pivot")
					if typeof(axis) == "Vector3" then
						part:SetAttribute("Pivot", axis * scale)
					end
				end
				part:SetAttribute("Offset", offset)
			end
		end
	else
		model = Instance.new("Model")
		local specs = WeaponModels.Parts[id]
		if specs then
			muzzlePos = WeaponModels.Muzzle[id] or Vector3.new(0, 0, -3)
		else
			specs, muzzlePos = generic(id, def)
		end
		muzzlePos *= scale
		local sp = WeaponModels.Sight[id]
		sight = if sp then sp * scale else nil
		for _, spec in specs do
			local p = Instance.new("Part")
			p.Name = spec.M
			p.Size = spec.Size * scale
			p.Color = WeaponModels.Colors[spec.M] or def.Color or Color3.new(0.6, 0.6, 0.6)
			p.Material = if spec.Neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
			p.TopSurface = Enum.SurfaceType.Smooth
			p.BottomSurface = Enum.SurfaceType.Smooth
			if spec.Shape then
				p.Shape = (Enum.PartType :: any)[spec.Shape]
			end
			if spec.M == "Verre" and not spec.Neon then
				p.Reflectance = 0.3
			end
			p:SetAttribute("Materiau", spec.M)
			if spec.Role then
				p:SetAttribute("Role", spec.Role)
			end
			p:SetAttribute("Offset", CFrame.new(spec.At.Position * scale) * spec.At.Rotation)
			p.Parent = model
		end
	end

	model.Name = "Arme"
	model:SetAttribute("Sight", sight)
	model:SetAttribute("Objet", WeaponModels.objectName(id))
	model:SetAttribute("Arme", id)
	model:SetAttribute("Rarete", opts.rarity or "Commun")
	model:SetAttribute("Skin", skin)
	local primary: BasePart? = nil
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = false
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			part.Massless = true
			local materiau = part:GetAttribute("Materiau")
			if materiau == "Peinture" or (painted and painted[materiau]) then
				if opts.paint then
					part.Color = opts.paint
				end
				if opts.paintMaterial then
					part.Material = opts.paintMaterial
				end
			end
			if not primary or part:GetAttribute("Role") == "Body" then
				primary = part
			end
		end
	end
	if primary then
		model.PrimaryPart = primary
		local offset = primary:GetAttribute("Offset") :: CFrame
		local muzzle = Instance.new("Attachment")
		muzzle.Name = "Muzzle"
		muzzle.CFrame = offset:Inverse() * CFrame.new(muzzlePos)
		muzzle.Parent = primary
	end
	return model
end

return WeaponModels
