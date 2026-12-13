--[[
	Places : rôle de ce serveur.
	- "single" : lobby et partie sur le même serveur (prototype, Studio, ou places pas configurées) ;
	- "lobby"  : Place du Port, file d'attente partagée, téléportation vers les parties ;
	- "match"  : serveur réservé qui ne fait que des parties ;
	- "atelier": lieu privé de la plateforme admin (aucune partie, seulement l'interface).
]]

local RunService = game:GetService("RunService")

local Config = require(script.Parent.Config)

local Places = {}

function Places.configured(): boolean
	return Config.Places.Lobby ~= 0 and Config.Places.Match ~= 0
end

function Places.isAtelier(): boolean
	return workspace:GetAttribute("Atelier") == true
		or (Config.Places.Atelier ~= 0 and game.PlaceId == Config.Places.Atelier)
end

function Places.role(): string
	if Places.isAtelier() then
		return "atelier"
	end
	if not Places.configured() or RunService:IsStudio() then
		return "single"
	end
	if game.PlaceId == Config.Places.Match then
		return "match"
	end
	return "lobby"
end

return Places
