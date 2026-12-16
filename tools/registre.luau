-- Registre des structures : construit chaque carte et le lobby avec les modèles
-- importés (src/assets/Structures.rbxmx) et liste chaque structure habillée
-- (objet, nombre, taille, hauteur en personnages). Sortie JSON sur stdout.
-- Lancer depuis la racine du dépôt : lune run tools/registre.luau
local H = require("../tests/harness")
local roblox = require("@lune/roblox")
local fs = require("@lune/fs")
local serde = require("@lune/serde")

local game = roblox.Instance.new("DataModel")
local workspace = game:GetService("Workspace")
local rs = game:GetService("ReplicatedStorage")
local assets = roblox.Instance.new("Folder")
assets.Name = "Assets"
assets.Parent = rs
for _, inst in roblox.deserializeModel(fs.readFile("src/assets/Structures.rbxmx")) do
	inst.Parent = assets
end
H.services.Lighting = game:GetService("Lighting")
local shared = setmetatable({}, {
	__index = function(_, k)
		return { __dir = "shared", __name = k }
	end,
})
H.services.ReplicatedStorage = {
	WaitForChild = function(_, n)
		return if n == "Shared" then shared else rs:WaitForChild(n)
	end,
	FindFirstChild = function(_, n)
		return rs:FindFirstChild(n)
	end,
}
H.globals = { workspace = workspace, Instance = roblox.Instance, Random = H.Random }

local MapBuilder = H.load("server/Services", "MapBuilder")
local PERSO = 5.5
local Vector3 = roblox.Vector3

local function bounds(m)
	local mn, mx
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 1 then
			local cf, s = p.CFrame, p.Size / 2
			local half = Vector3.new(
				math.abs(cf.RightVector.X) * s.X + math.abs(cf.UpVector.X) * s.Y + math.abs(cf.LookVector.X) * s.Z,
				math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z,
				math.abs(cf.RightVector.Z) * s.X + math.abs(cf.UpVector.Z) * s.Y + math.abs(cf.LookVector.Z) * s.Z
			)
			local a, b = cf.Position - half, cf.Position + half
			mn = if mn then mn:Min(a) else a
			mx = if mx then mx:Max(b) else b
		end
	end
	return mn, mx
end

local function collect(root)
	local out = {}
	for _, m in root:GetDescendants() do
		if m:IsA("Model") and m:GetAttribute("Objet") then
			local objet = m:GetAttribute("Objet")
			local mn, mx = bounds(m)
			if mn then
				local size = mx - mn
				local e = out[objet] or { objet = objet, n = 0, exemples = {} }
				e.n += 1
				table.insert(e.exemples, {
					x = math.floor((mn.X + mx.X) / 2 + 0.5),
					y = math.floor(mn.Y * 10 + 0.5) / 10,
					z = math.floor((mn.Z + mx.Z) / 2 + 0.5),
					l = math.floor(size.X * 10 + 0.5) / 10,
					h = math.floor(size.Y * 10 + 0.5) / 10,
					p = math.floor(size.Z * 10 + 0.5) / 10,
					perso = math.floor(size.Y / PERSO * 10 + 0.5) / 10,
				})
				out[objet] = e
			end
		end
	end
	local list = {}
	for _, e in out do
		table.insert(list, e)
	end
	table.sort(list, function(a, b)
		return a.objet < b.objet
	end)
	return list
end

local result = {}
for _, def in MapBuilder.Maps do
	local ok, err = pcall(def.build)
	assert(ok, tostring(err))
	table.insert(result, { carte = def.Name, id = def.Id, structures = collect(workspace.Map) })
end
local ok, err = pcall(MapBuilder.buildLobby)
assert(ok, err)
table.insert(
	result,
	{ carte = "Place du Port (lobby)", id = "Lobby", structures = collect(workspace:FindFirstChild("Lobby")) }
)
print(serde.encode("json", result, true))
