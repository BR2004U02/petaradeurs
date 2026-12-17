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

-- Démarre un service ; s'il reste bloqué plus de 5 s, la Sortie de Studio le nomme
-- (sinon le serveur se tait et le joueur n'apparaît jamais).
local function start(name: string, init: () -> ())
	local done = false
	task.delay(5, function()
		if not done then
			warn("[Pétaradeurs] démarrage bloqué dans " .. name .. ".init")
		end
	end)
	init()
	done = true
end

start("ContentService", ContentService.init) -- avant tout le reste : les fiches de Config reçoivent les réglages publiés
start("DataService", DataService.init)
start("ProgressionService", ProgressionService.init)
start("MetaService", MetaService.init)
start("SocialService", SocialService.init)
start("CombatService", CombatService.init)
start("GameService", GameService.init)

print("[Pétaradeurs] Serveur prêt : Place du Port ouverte, Port-Frites construit.")
