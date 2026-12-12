--[[
	Point d'entrée serveur des Pétaradeurs (prototype).
]]

local Services = script.Parent:WaitForChild("Services")

local DataService = require(Services.DataService)
local ProgressionService = require(Services.ProgressionService)
local MetaService = require(Services.MetaService)
local CombatService = require(Services.CombatService)
local GameService = require(Services.GameService)
local SocialService = require(Services.SocialService)

DataService.init()
ProgressionService.init()
MetaService.init()
SocialService.init()
CombatService.init()
GameService.init()

print("[Pétaradeurs] Serveur prêt : Place du Port ouverte, Port-Frites construit.")
