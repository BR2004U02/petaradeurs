-- Objets du décor destructibles : dégâts, destruction, retour, objets solides.
local H = require("./harness")
local roblox = require("@lune/roblox")
local taskLib = require("@lune/task")
local check = H.check

local game = roblox.Instance.new("DataModel")
local workspace = game:GetService("Workspace")
H.globals = { workspace = workspace, Instance = roblox.Instance }

local Config = H.load("shared", "Config")
local StructureService = H.load("server/Services", "StructureService")

local function object(name)
	local m = roblox.Instance.new("Model")
	m.Name = name
	m:SetAttribute("Objet", name)
	local p = roblox.Instance.new("Part")
	p.Name = "Bois"
	p.Parent = m
	m.Parent = workspace
	return m, p
end

check(Config.Structures.Caisse.Destructible and Config.Structures.Caisse.Health == 100, "caisse destructible, 100 PV")
check(not Config.Structures.Maison.Destructible, "les maisons tiennent les couloirs")

local crate, plank = object("Caisse")
local model = StructureService.modelOf(plank)
check(model == crate, "la pièce touchée mène au modèle")
check(not StructureService.hit(plank, 60), "60 dégâts : encore debout")
check(crate:GetAttribute("PV") == 40, "40 PV restants")
local destroyed = nil
StructureService.Destroyed = function(_, objet)
	destroyed = objet
end
check(StructureService.hit(plank, 50), "détruite au-delà de ses PV")
check(crate.Parent == nil, "retirée de la carte")
taskLib.wait()
check(destroyed == "Caisse", "branchement prévu pour le butin")
check(not StructureService.hit(plank, 50), "pas détruite deux fois")

-- Retour après RespawnTime, avec tous ses PV
Config.Structures.Caisse.RespawnTime = 0.05
local crate2, plank2 = object("Caisse")
StructureService.hit(plank2, 1000)
taskLib.wait(0.2)
check(crate2.Parent == workspace and crate2:GetAttribute("PV") == 100, "revenue avec 100 PV")
Config.Structures.Caisse.RespawnTime = 60

-- Indestructible ou sans fiche : rien ne bouge
local house, wall = object("Maison")
check(not StructureService.hit(wall, 10000) and house.Parent == workspace, "maison indestructible")
local _, unknown = object("Inconnu")
check(not StructureService.hit(unknown, 10000), "objet sans fiche ignoré")
check(StructureService.modelOf(workspace) == nil, "le décor nu n'est pas un objet")

print(string.format("%d vérifications, %d échecs", H.passes, H.failures))
require("@lune/process").exit(if H.failures == 0 then 0 else 1)
