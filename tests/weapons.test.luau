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
for _, file in fs.readDir("src/assets/Armes") do
	local m = roblox.deserializeModel(fs.readFile("src/assets/Armes/" .. file))[1]
	check(Config.Weapons[m.Name] ~= nil, file .. " : arme connue de Config")
	check(typeof(m:GetAttribute("Muzzle")) == "Vector3", file .. " : attribut Muzzle")
	check(m.PrimaryPart ~= nil, file .. " : pièce principale (porte le pivot)")
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			check(
				table.find(Schema.Materials, p.Name) ~= nil,
				file .. " : pièce " .. p.Name .. " hors Schema.Materials"
			)
		end
	end
end

print(string.format("%d vérifications, %d échecs", H.passes, H.failures))
require("@lune/process").exit(if H.failures == 0 then 0 else 1)
