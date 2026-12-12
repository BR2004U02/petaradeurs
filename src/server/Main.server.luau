--[[
	Point d'entrée serveur des Pétaradeurs (prototype).
]]

local Services = script.Parent:WaitForChild("Services")

local DataService = require(Services.DataService)
local ProgressionService = require(Services.ProgressionService)
local CombatService = require(Services.CombatService)
local GameService = require(Services.GameService)

DataService.init()
ProgressionService.init()
CombatService.init()
GameService.init()

print("[Pétaradeurs] Serveur prêt : Place du Port ouverte, Port-Frites construit.")
