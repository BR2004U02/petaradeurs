--[[
	PartyService : groupes d'amis sur un même serveur.
	Le chef invite, l'invité accepte ; le groupe joue toujours dans la même
	équipe et part ensemble en partie. Seul le chef lance la recherche.
	Attributs répliqués sur chaque joueur :
	- PartyId : UserId du chef (texte), absent si seul ;
	- InviteFrom / InviteName : invitation en attente.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)

local PartyService = {}

local notifyRemote = Net.get("Notify")
local invites: { [Player]: { from: Player, t: number } } = {}

local function notify(player: Player, text: string)
	notifyRemote:FireClient(player, text)
end

-- Clé du groupe d'un joueur (son propre UserId s'il est seul).
function PartyService.keyOf(player: Player): string
	local id = player:GetAttribute("PartyId")
	return if typeof(id) == "string" then id else tostring(player.UserId)
end

-- Membres présents sur ce serveur, chef en premier.
function PartyService.members(player: Player): { Player }
	local key = PartyService.keyOf(player)
	local list = {}
	for _, other in Players:GetPlayers() do
		if PartyService.keyOf(other) == key then
			if tostring(other.UserId) == key then
				table.insert(list, 1, other)
			else
				table.insert(list, other)
			end
		end
	end
	return list
end

function PartyService.isLeader(player: Player): boolean
	return PartyService.keyOf(player) == tostring(player.UserId)
end

function PartyService.invite(player: Player, targetUserId: any): (boolean, string)
	if typeof(targetUserId) ~= "number" then
		return false, "Joueur inconnu"
	end
	local target = Players:GetPlayerByUserId(targetUserId)
	if not target or target == player then
		return false, "Ce joueur n'est pas sur ce serveur"
	end
	if not PartyService.isLeader(player) then
		return false, "Seul le chef du groupe peut inviter"
	end
	if #PartyService.members(player) >= Config.Matchmaking.MaxPartySize then
		return false, "Groupe complet"
	end
	if #PartyService.members(target) > 1 then
		return false, target.DisplayName .. " est déjà dans un groupe"
	end
	invites[target] = { from = player, t = os.clock() }
	target:SetAttribute("InviteFrom", player.UserId)
	target:SetAttribute("InviteName", player.DisplayName)
	notify(target, player.DisplayName .. " t'invite dans son groupe (menu 🎒 > Groupe)")
	return true, "Invitation envoyée à " .. target.DisplayName
end

local function clearInvite(player: Player)
	invites[player] = nil
	player:SetAttribute("InviteFrom", nil)
	player:SetAttribute("InviteName", nil)
end

function PartyService.accept(player: Player): (boolean, string)
	local invite = invites[player]
	clearInvite(player)
	if not invite or os.clock() - invite.t > Config.Matchmaking.InviteTtl then
		return false, "Invitation expirée"
	end
	local leader = invite.from
	if not leader.Parent or not PartyService.isLeader(leader) then
		return false, "Ce groupe n'existe plus"
	end
	if #PartyService.members(leader) >= Config.Matchmaking.MaxPartySize then
		return false, "Groupe complet"
	end
	if player:GetAttribute("InMatch") or leader:GetAttribute("InMatch") then
		return false, "Attends la fin de la partie"
	end
	PartyService.leave(player, true)
	leader:SetAttribute("PartyId", tostring(leader.UserId))
	player:SetAttribute("PartyId", tostring(leader.UserId))
	player:SetAttribute("Ready", false)
	for _, member in PartyService.members(leader) do
		if member ~= player then
			notify(member, player.DisplayName .. " rejoint le groupe")
		end
	end
	return true, "Tu rejoins le groupe de " .. leader.DisplayName
end

function PartyService.decline(player: Player): (boolean, string)
	clearInvite(player)
	return true, ""
end

-- Quitter le groupe. Si le chef part, le groupe se dissout.
function PartyService.leave(player: Player, silent: boolean?): (boolean, string)
	local members = PartyService.members(player)
	if #members <= 1 then
		player:SetAttribute("PartyId", nil)
		return true, ""
	end
	if PartyService.isLeader(player) then
		for _, member in members do
			member:SetAttribute("PartyId", nil)
			if member ~= player and not silent then
				notify(member, "Le chef a quitté : groupe dissous")
			end
		end
	else
		player:SetAttribute("PartyId", nil)
		local rest = PartyService.members(members[1])
		if #rest <= 1 then
			members[1]:SetAttribute("PartyId", nil)
		end
		for _, member in rest do
			if not silent then
				notify(member, player.DisplayName .. " a quitté le groupe")
			end
		end
	end
	return true, "Tu as quitté le groupe"
end

-- Groupe reçu par téléportation (serveur de partie) : on garde l'identifiant.
function PartyService.restore(player: Player, key: any)
	if typeof(key) == "string" and key ~= tostring(player.UserId) then
		player:SetAttribute("PartyId", key)
	end
end

function PartyService.init()
	Players.PlayerRemoving:Connect(function(player)
		invites[player] = nil
		if not player:GetAttribute("Teleporting") then
			PartyService.leave(player)
		end
	end)
end

return PartyService
