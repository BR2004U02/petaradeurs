-- Exporte la forme des 4 coffres (src/shared/ChestModels.luau) en JSON pour
-- tools/coffres_images.py (images 2D de la boutique et de l'Inventaire).
-- Usage : lune run tools/export_coffres.luau > coffres.json
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

local source = fs.readFile("src/shared/ChestModels.luau")
local ChestModels = luau.load(source, {
	debugName = "ChestModels",
	environment = { Vector3 = roblox.Vector3, CFrame = roblox.CFrame, Color3 = roblox.Color3, math = math, table = table },
})()

local out = {}
for _, id in { "Petit", "Coffre", "Tresor", "Royal" } do
	local model = ChestModels.build(id)
	local pieces = {}
	for _, p in model.pieces do
		local c = { p.cf:GetComponents() }
		table.insert(pieces, {
			name = p.name,
			shape = p.shape,
			size = { p.size.X, p.size.Y, p.size.Z },
			cf = c,
			color = { p.color.R, p.color.G, p.color.B },
			material = p.material,
			group = p.group,
		})
	end
	local h = { model.hinge:GetComponents() }
	out[id] = { pieces = pieces, hinge = h, width = model.width, height = model.height, depth = model.depth }
end
print(serde.encode("json", out))
