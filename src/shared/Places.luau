--[[
	Places : rôle de ce serveur.
	- "single" : lobby et partie sur le même serveur (prototype, Studio, ou places pas configurées) ;
	- "lobby"  : Place du Port, file d'attente partagée, téléportation vers les parties ;
	- "match"  : serveur réservé qui ne fait que des parties.
]]

local RunService = game:GetService("RunService")

local Config = require(script.Parent.Config)

local Places = {}

function Places.configured(): boolean
	return Config.Places.Lobby ~= 0 and Config.Places.Match ~= 0
end

function Places.role(): string
	if not Places.configured() or RunService:IsStudio() then
		return "single"
	end
	if game.PlaceId == Config.Places.Match then
		return "match"
	end
	return "lobby"
end

return Places
