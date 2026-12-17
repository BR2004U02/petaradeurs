-- Construit les cartes et le lobby dans un DataModel Lune : aucune erreur,
-- zones, points d'apparition, chemin de la Bétonnière et budget de pièces.
local H = require("./harness")
local roblox = require("@lune/roblox")
local check = H.check

local game = roblox.Instance.new("DataModel")
local workspace = game:GetService("Workspace")
H.services.Lighting = game:GetService("Lighting")
H.globals = { workspace = workspace, Instance = roblox.Instance, Random = H.Random }

local MapBuilder = H.load("server/Services", "MapBuilder")
local Schema = H.load("shared", "Schema")

-- Objets 3D découpés par matériau : chaque pièce porte un Materiau connu du
-- schéma (l'admin posera une texture par couple Objet / Materiau).
local function checkProps(mapName, root)
	local objects = 0
	for _, d in root:GetDescendants() do
		if d:IsA("Model") and d:GetAttribute("Objet") then
			objects += 1
			check(
				H.load("shared", "Config").Structures[d:GetAttribute("Objet")] ~= nil,
				mapName .. " : objet " .. d:GetAttribute("Objet") .. " sans fiche Config.Structures"
			)
			for _, p in d:GetChildren() do
				if p:IsA("BasePart") then
					local m = p:GetAttribute("Materiau")
					check(
						m ~= nil and table.find(Schema.Materials, m) ~= nil and p.Name == m,
						mapName .. " : pièce " .. d.Name .. "/" .. p.Name .. " sans Materiau du schéma"
					)
				end
			end
		end
	end
	return objects
end

local function countParts(root)
	local n = 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end

for _, def in MapBuilder.Maps do
	local ok, result = pcall(def.build)
	check(ok, def.Name .. " se construit : " .. tostring(result))
	if ok then
		check(#result.Zones == 3, def.Name .. " : 3 zones")
		check(#result.Spawns.Rouge == 3 and #result.Spawns.Bleu == 3, def.Name .. " : apparitions")
		check(#result.PayloadPath >= 8, def.Name .. " : chemin de la Bétonnière")
		local map = workspace:FindFirstChild("Map")
		check(map ~= nil and map:FindFirstChild("Zones") ~= nil, def.Name .. " : dossier Map.Zones")
		local parts = countParts(map)
		print(def.Name, parts, "pièces", checkProps(def.Name, map), "objets découpés")
		check(parts < 2500, def.Name .. " : budget de pièces (" .. parts .. ")")
		local habillage = map:FindFirstChild("HabillageSol")
		check(
			habillage ~= nil and #habillage.Dechets:GetChildren() > 20,
			def.Name .. " : sol habillé (déchets posés)"
		)
		-- Symétrie du chemin
		local path = result.PayloadPath
		local first, last = path[1], path[#path]
		check(
			math.abs(first.X + last.X) < 1e-6 and math.abs(first.Z - last.Z) < 1e-6,
			def.Name .. " : chemin symétrique"
		)
	end
end
-- Habillage du sol : une fiche par carte, et chaque sorte de détail ou de déchet
-- construite par Sol.luau est déclarée dans le schéma (et inversement).
local Config = H.load("shared", "Config")
local Sol = H.load("server/Services", "Sol")
for _, def in MapBuilder.Maps do
	check(Config.Sols[def.Id] ~= nil, def.Name .. " : fiche Config.Sols")
end
for kinds, names in { [Sol.Details] = Schema.GroundDetails, [Sol.Dechets] = Schema.GroundLitter } do
	for name in kinds do
		check(table.find(names, name) ~= nil, "sorte " .. name .. " déclarée dans Schema")
	end
	for _, name in names do
		check(kinds[name] ~= nil, "sorte " .. name .. " construite par Sol")
	end
end

local okLobby, lobby = pcall(MapBuilder.buildLobby)
check(okLobby, "le lobby se construit : " .. tostring(lobby))
check(#workspace:GetChildren() >= 2, "carte et lobby coexistent")

print(string.format("%d vérifications, %d échecs", H.passes, H.failures))
require("@lune/process").exit(if H.failures == 0 then 0 else 1)
