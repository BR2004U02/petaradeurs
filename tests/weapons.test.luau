-- Modèles 3D des armes : chaque arme se construit, chaque pièce porte un
-- Materiau du schéma (une texture par couple Objet / Materiau dans l'admin),
-- la bouche du canon existe, et le nombre de pièces reste raisonnable sur mobile.
local H = require("./harness")
local roblox = require("@lune/roblox")
local check = H.check

local game = roblox.Instance.new("DataModel")
H.services.ReplicatedStorage = game:GetService("ReplicatedStorage")
H.globals = { Instance = roblox.Instance }

local Config = H.load("shared", "Config")
local Schema = H.load("shared", "Schema")
local WeaponModels = H.load("shared", "WeaponModels")

local MAX_PARTS = 45 -- par arme (8 joueurs : ~360 pièces soudées au pire)

for id, def in Config.Weapons do
	if def.Kind ~= "Melee" then
		local ok, model = pcall(WeaponModels.build, id, def, { paint = roblox.Color3.new(1, 0, 0) })
		check(ok, id .. " : construction (" .. tostring(model) .. ")")
		if ok then
			check(model:GetAttribute("Objet") == "Arme_" .. id, id .. " : attribut Objet")
			check(model.PrimaryPart ~= nil, id .. " : pièce principale")
			check(
				model.PrimaryPart ~= nil and model.PrimaryPart:FindFirstChild("Muzzle") ~= nil,
				id .. " : bouche du canon"
			)
			local parts = 0
			for _, p in model:GetDescendants() do
				if p:IsA("BasePart") then
					parts += 1
					local m = p:GetAttribute("Materiau")
					check(
						m ~= nil and table.find(Schema.Materials, m) ~= nil and p.Name == m,
						id .. " : pièce " .. p.Name .. " sans Materiau du schéma"
					)
					check(typeof(p:GetAttribute("Offset")) == "CFrame", id .. " : pièce sans Offset")
					check(not p.CanCollide and not p.CanQuery, id .. " : une pièce d'arme ne bloque rien")
					if m == "Peinture" then
						check(p.Color == roblox.Color3.new(1, 0, 0), id .. " : la peinture prend la couleur demandée")
					end
				end
			end
			check(parts > 0 and parts <= MAX_PARTS, id .. " : " .. parts .. " pièces (max " .. MAX_PARTS .. ")")
		end
	end
end

-- Le fusil de précision a sa lunette et sa culasse animée.
local sniper = WeaponModels.build("Piston", Config.Weapons.Piston)
local roles = {}
for _, p in sniper:GetDescendants() do
	if p:IsA("BasePart") and p:GetAttribute("Role") then
		roles[p:GetAttribute("Role")] = true
	end
end
check(roles.Bolt == true, "Piston : culasse animée")
check(roles.Lens == true, "Piston : lentilles de la lunette")
check(Config.Weapons.Piston.ScopeFov < 70, "Piston : la lunette zoome")
check(Config.Weapons.Piston.HipSpread > 0, "Piston : imprécis sans lunette")

-- Un modèle importé (Meshy découpé par matériau) remplace les pièces Roblox.
local assets = roblox.Instance.new("Folder")
assets.Name = "Assets"
local armes = roblox.Instance.new("Folder")
armes.Name = "Armes"
armes.Parent = assets
local template = roblox.Instance.new("Model")
template.Name = "Piston"
template:SetAttribute("Muzzle", roblox.Vector3.new(0, 0.3, -4.5))
template:SetAttribute("Sight", roblox.Vector3.new(0, 0.8, 0.55))
for _, name in { "Bois", "Metal", "Laiton" } do
	local p = roblox.Instance.new("Part")
	p.Name = name
	p.Parent = template
end
template.PrimaryPart = template:FindFirstChild("Metal")
template.Parent = armes
assets.Parent = H.services.ReplicatedStorage
local ok, imported = pcall(WeaponModels.build, "Piston", Config.Weapons.Piston, { scale = 0.5 })
check(ok, "modèle importé : construction (" .. tostring(imported) .. ")")
if ok then
	local count = 0
	for _, p in imported:GetDescendants() do
		if p:IsA("BasePart") then
			count += 1
			check(p:GetAttribute("Materiau") == p.Name, "importé : Materiau posé d'après le nom")
		end
	end
	check(count == 3, "importé : les pièces du modèle importé")
	check(
		(imported:GetAttribute("Sight") - roblox.Vector3.new(0, 0.4, 0.275)).Magnitude < 1e-3,
		"importé : oculaire à l'échelle"
	)
end

-- Les modèles importés du dépôt (src/assets/Armes) : pièces nommées par matériau
-- du schéma, bouche du canon et oculaire renseignés.
local fs = require("@lune/fs")
local ROLES = { "Body", "Bolt", "Lens", "Magazine", "Cylinder", "Drum", "Crank", "Fan", "Piston", "Cork", "Coils" }
local function checkVersion(m, label: string)
	check(typeof(m:GetAttribute("Muzzle")) == "Vector3", label .. " : attribut Muzzle")
	check(m.PrimaryPart ~= nil, label .. " : pièce principale (porte le pivot)")
	local parts = 0
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			parts += 1
			check(
				table.find(Schema.Materials, p.Name) ~= nil,
				label .. " : pièce " .. p.Name .. " hors Schema.Materials"
			)
			local role = p:GetAttribute("Role")
			check(role == nil or table.find(ROLES, role) ~= nil, label .. " : rôle inconnu " .. tostring(role))
		end
	end
	check(parts > 0 and parts <= MAX_PARTS, label .. " : " .. parts .. " pièces")
end
-- Soit un fichier par arme (src/assets/Armes/<Id>.rbxm), soit tout le dossier
-- enregistré depuis Studio (src/assets/Armes.rbxm, voir tools/import_armes.luau).
local imports = {}
if fs.isFile("src/assets/Armes.rbxm") then
	for _, m in roblox.deserializeModel(fs.readFile("src/assets/Armes.rbxm"))[1]:GetChildren() do
		imports["Armes.rbxm/" .. m.Name] = m
	end
end
if fs.isDir("src/assets/Armes") then
	for _, file in fs.readDir("src/assets/Armes") do
		imports[file] = roblox.deserializeModel(fs.readFile("src/assets/Armes/" .. file))[1]
	end
end
for file, m in imports do
	check(Config.Weapons[m.Name] ~= nil, file .. " : arme connue de Config")
	if m:FindFirstChildWhichIsA("BasePart") then
		checkVersion(m, file) -- ancien format : un seul modèle
	else
		-- Une version par rareté (Armes.<Id>.<Rareté>), la Commune au moins,
		-- plus les modèles des skins « Modele » de l'Armurerie (Armes.<Id>.<Model>).
		local skinModels = {}
		for _, skin in Config.WeaponSkins do
			if skin.Source == "Modele" and (skin.Weapon == nil or skin.Weapon == m.Name) then
				skinModels[skin.Model] = true
			end
		end
		check(m:FindFirstChild(Config.DefaultWeaponRarity) ~= nil, file .. " : version Commune")
		for _, version in m:GetChildren() do
			check(
				Config.WeaponRarities[version.Name] ~= nil or skinModels[version.Name] == true,
				file .. " : rareté ou skin inconnu " .. version.Name
			)
			checkVersion(version, file .. "/" .. version.Name)
		end
	end
end

-- Raretés : 5 niveaux, dans l'ordre, et la rareté choisit la version importée.
local orders = {}
for id, rarity in Config.WeaponRarities do
	check(rarity.Order >= 1 and rarity.Order <= 5 and not orders[rarity.Order], id .. " : niveau unique de 1 à 5")
	orders[rarity.Order] = id
end
check(#orders == 5, "5 raretés d'arme")
check(Config.WeaponRarities[Config.DefaultWeaponRarity].Order == 1, "rareté par défaut = niveau 1")

local rivets = roblox.Instance.new("Model")
rivets.Name = "Rivets"
for _, rarity in { "Commun", "Legendaire" } do
	local version = roblox.Instance.new("Model")
	version.Name = rarity
	version:SetAttribute("Muzzle", roblox.Vector3.new(0, 0.3, -3))
	local body = roblox.Instance.new("Part")
	body.Name = "Corps"
	body:SetAttribute("Role", "Body")
	body.Parent = version
	local mag = roblox.Instance.new("Part")
	mag.Name = "Chargeur"
	mag:SetAttribute("Role", "Magazine")
	mag.Parent = version
	version.PrimaryPart = body
	version.Parent = rivets
end
rivets.Parent = armes
local function builtRarity(rarity: string?)
	local m = WeaponModels.build("Rivets", Config.Weapons.Rivets, { rarity = rarity })
	return m:GetAttribute("Importe"), m:GetAttribute("Rarete"), m.PrimaryPart and m.PrimaryPart.Name
end
local imp, rar, primary = builtRarity("Legendaire")
check(imp == true and rar == "Legendaire" and primary == "Corps", "version Légendaire importée, corps principal")
imp = builtRarity("Epique")
check(imp == true, "rareté sans modèle : la Commune la remplace")
check(WeaponModels.hasImport("Rivets") and not WeaponModels.hasImport("Bouchons"), "hasImport")

-- Skins de l'Armurerie : Cubique force les blocs, Meshy prend les raretés,
-- AR15 attend son modèle (Assets.Armes.Rivets.AR15) et reste réservé aux Rivets.
local Skins = Config.WeaponSkins
check(Skins[Config.DefaultWeaponSkin] ~= nil, "skin par défaut connu")
for id, skin in Skins do
	check(skin.Weapon == nil or Config.Weapons[skin.Weapon] ~= nil, id .. " : arme du skin inconnue")
	check(skin.Source ~= "Modele" or typeof(skin.Model) == "string", id .. " : skin Modele sans nom de modèle")
end
check(WeaponModels.skinAvailable("Bouchons", "Cubique"), "Cubique toujours disponible")
check(not WeaponModels.skinAvailable("Bouchons", "Meshy"), "Meshy sans import : indisponible")
check(WeaponModels.skinAvailable("Rivets", "Meshy"), "Meshy disponible avec les raretés")
check(not WeaponModels.skinAvailable("Rivets", "AR15"), "AR15 sans modèle : bientôt")
check(not WeaponModels.skinAvailable("Piston", "AR15"), "AR15 réservé au fusil à rivets")
check(not WeaponModels.skinAvailable("Rivets", "Inconnu"), "skin inconnu refusé")
local cube = WeaponModels.build("Rivets", Config.Weapons.Rivets, { skin = "Cubique", rarity = "Legendaire" })
check(cube:GetAttribute("Importe") == nil and cube:GetAttribute("Skin") == "Cubique", "skin Cubique : blocs Roblox")
check(not WeaponModels.hasImport("Rivets", "Cubique"), "hasImport suit le skin")
local ar = roblox.Instance.new("Model")
ar.Name = "AR15"
local arBody = roblox.Instance.new("Part")
arBody.Name = "Culasse"
arBody:SetAttribute("Role", "Body")
arBody.Parent = ar
ar.Parent = rivets
check(WeaponModels.skinAvailable("Rivets", "AR15"), "AR15 disponible une fois importé")
local arModel = WeaponModels.build("Rivets", Config.Weapons.Rivets, { skin = "AR15" })
check(arModel.PrimaryPart and arModel.PrimaryPart.Name == "Culasse", "skin AR15 : son propre modèle")
ar.Parent = nil

-- Peintures du Casier sur l'AR15 (Config.WeaponPaints) : le vrai modèle du dépôt
-- prend la peinture sur ses pièces listées, le reste garde sa couleur.
for key, entry in Config.WeaponPaints do
	for name in string.gmatch(entry.Parts, "[^,%s]+") do
		check(table.find(Schema.Materials, name) ~= nil, key .. " : pièce peinte hors Schema.Materials " .. name)
	end
end
local realRivets = imports["Armes.rbxm/Rivets"]
local realAr = realRivets and realRivets:FindFirstChild("AR15")
check(realAr ~= nil, "AR15 présent dans src/assets/Armes.rbxm")
if realAr then
	local copy = realAr:Clone()
	copy.Parent = rivets
	local red = roblox.Color3.new(1, 0, 0)
	local painted = WeaponModels.paintedParts("Rivets", "AR15") or {}
	local function look(opts)
		local m = WeaponModels.build("Rivets", Config.Weapons.Rivets, opts)
		local got = {}
		for _, p in m:GetDescendants() do
			if p:IsA("BasePart") then
				got[p.Name] = p
			end
		end
		return got
	end
	local withPaint =
		look({ skin = "AR15", paint = red, paintMaterial = roblox.Enum.Material.Wood, lockerPaint = true })
	local count = 0
	for name, p in withPaint do
		local original = copy:FindFirstChild(name)
		if painted[name] then
			count += 1
			check(p.Color == red and p.Material == roblox.Enum.Material.Wood, "AR15 : " .. name .. " prend la peinture")
		else
			check(original and p.Color == original.Color, "AR15 : " .. name .. " garde sa couleur")
		end
	end
	check(count >= 1, "AR15 : au moins une pièce peinte (" .. count .. ")")
	local teamOnly = look({ skin = "AR15", paint = red })
	for name, p in teamOnly do
		check(p.Color ~= red, "AR15 sans peinture du Casier : " .. name .. " pas à la couleur d'équipe")
	end
	copy.Parent = nil
end
-- Fusil du Bagarreur : AR15 (par défaut) et Cubique, deux skins de la même arme,
-- tous deux à colorier ; pas de skin Meshy IA (Fusil.Commun est l'AR15).
local realFusil = imports["Armes.rbxm/Fusil"]
check(realFusil ~= nil and realFusil:FindFirstChild("AR15") ~= nil, "Fusil.AR15 présent dans src/assets/Armes.rbxm")
if realFusil then
	local fusil = realFusil:Clone()
	fusil.Parent = armes
	check(WeaponModels.defaultSkin("Fusil") == "AR15", "Fusil : AR15 par défaut")
	check(WeaponModels.skinAvailable("Fusil", "Cubique"), "Fusil : skin Cubique")
	check(not WeaponModels.skinAvailable("Fusil", "Meshy"), "Fusil : pas de skin Meshy IA")
	check(
		WeaponModels.takesPaint("Fusil", "AR15") and WeaponModels.takesPaint("Fusil", "Cubique"),
		"Fusil : coloriable"
	)
	local red = roblox.Color3.new(1, 0, 0)
	for _, skin in { "AR15", "Cubique" } do
		local m = WeaponModels.build("Fusil", Config.Weapons.Fusil, { skin = skin, paint = red, lockerPaint = true })
		local hit = false
		for _, p in m:GetDescendants() do
			if p:IsA("BasePart") and p.Color == red then
				hit = true
			end
		end
		check(hit, "Fusil " .. skin .. " : le coloris s'applique")
		check(m:GetAttribute("Skin") == skin, "Fusil " .. skin .. " : skin construit")
	end
	local default = WeaponModels.build("Fusil", Config.Weapons.Fusil, {})
	check(default:GetAttribute("Skin") == "AR15" and default:GetAttribute("Importe") == true, "Fusil sans choix : AR15")
	fusil.Parent = nil
end
check(WeaponModels.paintedParts("Piston") == nil, "Piston : pas de pièces peintes en plus")

-- Animations et chargeurs : les rôles animés ont leurs réglages.
for id, def in Config.Weapons do
	if def.Magazine then
		check((def.ReloadTime or 0) > 0, id .. " : chargeur sans temps de rechargement")
	end
	local anim = def.Animation
	if anim and anim.MagazineDrop then
		check(def.Magazine ~= nil, id .. " : chargeur animé sans chargeur")
	end
end

print(string.format("%d vérifications, %d échecs", H.passes, H.failures))
require("@lune/process").exit(if H.failures == 0 then 0 else 1)
