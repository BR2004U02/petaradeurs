--[[
	import_armes.luau : range les 30 armes Meshy (6 armes × 5 raretés) dans
	ReplicatedStorage.Assets.Armes.<Arme>.<Rareté>, prêtes pour WeaponModels.

	Dans Studio :
	1. Importer meshy/armes/Armes30.glb (Fichier > Importer 3D), dans Workspace
	   (ou Fusil_sans_lunette.glb pour le fusil d'assaut seul).
	2. Coller ce script dans la barre de commande et l'exécuter.
	3. Clic droit sur ReplicatedStorage.Assets.Armes > Enregistrer dans un fichier :
	   src/assets/Armes.rbxm (remplace le dossier src/assets/Armes du dépôt).

	Le fichier vient de Blender (fichiers du projet petaradeurs/armes/meshy30/) :
	chaque pièce s'appelle <Arme>_<Rareté>__<Pièce> ; deux petits cubes repères
	(poignée, bouche du canon) permettent de corriger l'échelle et l'orientation
	que l'importateur peut changer, puis ils sont supprimés.
]]

-- Repère de l'arme (en studs) : origine à la poignée, canon vers -Z, Y vers le haut.
local DATA = {
	Rivets_Commun = { Muzzle = Vector3.new(0.000, 0.591, -2.595) },
	Rivets_PeuCommun = { Muzzle = Vector3.new(0.000, 0.412, -2.237) },
	Rivets_Rare = { Muzzle = Vector3.new(0.000, 0.429, -2.380) },
	Rivets_Epique = { Muzzle = Vector3.new(0.000, 0.519, -2.273) },
	Rivets_Legendaire = { Muzzle = Vector3.new(0.000, 0.412, -2.577) },
	Piston_Commun = { Muzzle = Vector3.new(0.000, 0.626, -5.084), Sight = Vector3.new(0.000, 0.995, 0.442) },
	Piston_PeuCommun = { Muzzle = Vector3.new(0.000, 0.589, -5.084), Sight = Vector3.new(0.000, 1.032, 0.221) },
	Piston_Rare = { Muzzle = Vector3.new(0.000, 0.553, -4.753), Sight = Vector3.new(0.000, 0.958, 0.774) },
	Piston_Epique = { Muzzle = Vector3.new(0.000, 0.553, -5.084), Sight = Vector3.new(0.000, 1.068, 0.221) },
	Piston_Legendaire = { Muzzle = Vector3.new(0.000, 0.626, -4.568), Sight = Vector3.new(0.000, 1.547, 0.737) },
	Manivelle_Commun = {
		Muzzle = Vector3.new(0.000, 0.363, -3.075),
		Pivots = { Manivelle = Vector3.new(0.000, 0.412, 0.436) },
	},
	Manivelle_PeuCommun = {
		Muzzle = Vector3.new(0.000, 0.339, -3.051),
		Pivots = { Manivelle = Vector3.new(0.000, 0.484, 0.920) },
	},
	Manivelle_Rare = { Muzzle = Vector3.new(0.000, 0.291, -3.075) },
	Manivelle_Epique = { Muzzle = Vector3.new(0.000, 0.266, -3.075) },
	Manivelle_Legendaire = { Muzzle = Vector3.new(0.000, 0.218, -3.051) },
	Pansements_Commun = { Muzzle = Vector3.new(0.000, 0.411, -1.916) },
	Pansements_PeuCommun = { Muzzle = Vector3.new(0.000, 0.493, -1.916) },
	Pansements_Rare = { Muzzle = Vector3.new(0.000, 0.479, -1.779) },
	Pansements_Epique = { Muzzle = Vector3.new(0.000, 0.493, -1.984) },
	Pansements_Legendaire = { Muzzle = Vector3.new(0.000, 0.328, -0.889) },
	Petards_Commun = { Muzzle = Vector3.new(0.000, 0.644, -2.956) },
	Petards_PeuCommun = { Muzzle = Vector3.new(0.000, 0.606, -1.099) },
	Petards_Rare = { Muzzle = Vector3.new(0.000, 0.682, -2.008) },
	Petards_Epique = { Muzzle = Vector3.new(0.000, 0.720, -2.293) },
	Petards_Legendaire = { Muzzle = Vector3.new(0.000, 0.568, -2.482) },
	Bouchons_Commun = { Muzzle = Vector3.new(0.000, 0.531, -1.857) },
	Bouchons_PeuCommun = { Muzzle = Vector3.new(0.000, 0.505, -1.604) },
	Bouchons_Rare = { Muzzle = Vector3.new(0.000, 0.568, -1.731) },
	Bouchons_Epique = { Muzzle = Vector3.new(0.000, 0.505, -1.794) },
	Bouchons_Legendaire = { Muzzle = Vector3.new(0.000, 0.581, -1.857) },
	-- Fusil d'assaut (AR15 de BRU sans lunette, fichiers du projet
	-- petaradeurs/armes/fusil/Fusil_sans_lunette.glb) : une seule rareté.
	Fusil_Commun = {
		Muzzle = Vector3.new(0.000, 0.220, -2.600),
		Colors = {
			Corps = Color3.fromRGB(60, 62, 68),
			Acier = Color3.fromRGB(48, 50, 56),
			Polymere = Color3.fromRGB(34, 35, 38),
			Culasse = Color3.fromRGB(70, 72, 78),
			Chargeur = Color3.fromRGB(44, 45, 50),
		},
	},
}

local ROLES = {
	Corps = "Body",
	Chargeur = "Magazine",
	Barillet = "Cylinder",
	Tambour = "Drum",
	Manivelle = "Crank",
	Ventilateur = "Fan",
	Piston = "Piston",
	Bobines = "Coils",
	Bouchon = "Cork",
	Culasse = "Bolt", -- recule à chaque tir, tirée en fin de rechargement
}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local source = workspace:FindFirstChild("Armes30") or workspace:FindFirstChild("Fusil_sans_lunette") or workspace
local groups = {}
for _, part in source:GetDescendants() do
	if part:IsA("BasePart") then
		local key, piece = part.Name:match("^(%w+_%w+)__([%w_]+)")
		if key and DATA[key] then
			piece = piece:gsub("%d+$", ""):gsub("_$", "")
			groups[key] = groups[key] or {}
			groups[key][piece] = part
		end
	end
end

local assets = ReplicatedStorage:FindFirstChild("Assets") or Instance.new("Folder")
assets.Name = "Assets"
assets.Parent = ReplicatedStorage
local armes = assets:FindFirstChild("Armes") or Instance.new("Folder")
armes.Name = "Armes"
armes.Parent = assets

local done = 0
for key, parts in groups do
	local arme, rarete = key:match("^(%w+)_(%w+)$")
	local info = DATA[key]
	local grip, mouth = parts.Repere_Poignee, parts.Repere_Bouche
	if not (grip and mouth and parts.Corps) then
		warn("Incomplet :", key)
		continue
	end
	local g, m = grip.Position, mouth.Position
	local scale = info.Muzzle.Magnitude / (m - g).Magnitude
	local a = Vector3.new(m.X - g.X, 0, m.Z - g.Z).Unit
	local b = Vector3.new(info.Muzzle.X, 0, info.Muzzle.Z).Unit
	local turn = CFrame.Angles(0, math.atan2(a:Cross(b).Y, a:Dot(b)), 0)

	local model = Instance.new("Model")
	model.Name = rarete
	for piece, part in parts do
		if piece:sub(1, 7) == "Repere_" then
			part:Destroy()
			continue
		end
		local rel = part.CFrame - g
		part.Size *= scale
		part.CFrame = turn * (CFrame.new(rel.Position * scale) * rel.Rotation)
		part.Name = piece
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part:SetAttribute("Materiau", piece)
		part:SetAttribute("Role", ROLES[piece])
		local color = info.Colors and info.Colors[piece]
		if color then
			part.Color = color
			if part:IsA("MeshPart") then
				part.TextureID = ""
			end
		end
		local pivot = info.Pivots and info.Pivots[piece]
		if pivot then
			part:SetAttribute("Pivot", pivot)
		end
		part.Parent = model
	end
	model.PrimaryPart = model:FindFirstChild("Corps") :: BasePart
	model.WorldPivot = CFrame.new()
	model:SetAttribute("Muzzle", info.Muzzle)
	if info.Sight then
		model:SetAttribute("Sight", info.Sight)
	end

	local entry = armes:FindFirstChild(arme)
	if entry and entry:FindFirstChildWhichIsA("BasePart") then
		-- Ancien modèle unique (sans rareté) : mis de côté dans ServerStorage.
		entry.Name = arme .. "_ancien"
		entry.Parent = ServerStorage
		entry = nil
	end
	if not entry then
		entry = Instance.new("Model")
		entry.Name = arme
		entry.Parent = armes
	end
	local old = entry:FindFirstChild(rarete)
	if old then
		old:Destroy()
	end
	model.Parent = entry
	done += 1
end
if source ~= workspace then
	source:Destroy() -- ce qui reste de l'import (repères, nœuds vides)
end
print(("Armes rangées : %d"):format(done))
