--[[
	Point d'entrée serveur des Pétaradeurs (prototype).
]]

local Services = script.Parent:WaitForChild("Services")

local CombatService = require(Services.CombatService)
local GameService = require(Services.GameService)

CombatService.init()
GameService.init()

print("[Pétaradeurs] Serveur prêt : Place du Port ouverte, Port-Frites construit.")
