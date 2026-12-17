--[[
	Point d'entrée serveur des Pétaradeurs.
	Lieu « Atelier » (plateforme admin) : seulement l'interface d'édition, aucune partie.
	Autres lieux : la banque de contenu est appliquée avant de démarrer le jeu.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Services = script.Parent:WaitForChild("Services")
local Places = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Places"))

if Places.role() == "atelier" then
	require(Services.AtelierService).init()
	print("[Pétaradeurs] Atelier ouvert.")
	return
end

local ContentService = require(Services.ContentService)
local DataService = require(Services.DataService)
local ProgressionService = require(Services.ProgressionService)
local MetaService = require(Services.MetaService)
local CombatService = require(Services.CombatService)
local GameService = require(Services.GameService)
local SocialService = require(Services.SocialService)

ContentService.init() -- avant tout le reste : les fiches de Config reçoivent les réglages publiés
DataService.init()
ProgressionService.init()
MetaService.init()
SocialService.init()
CombatService.init()
GameService.init()

print("[Pétaradeurs] Serveur prêt : Place du Port ouverte, Port-Frites construit.")
