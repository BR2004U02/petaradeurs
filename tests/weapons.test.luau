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

print(string.format("%d vérifications, %d échecs", H.passes, H.failures))
require("@lune/process").exit(if H.failures == 0 then 0 else 1)
