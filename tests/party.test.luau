-- Tests des groupes (invitation, acceptation, départ du chef).
local H = require("./harness")
local check = H.check

local playerList = {}
H.services.Players = {
	GetPlayers = function()
		local alive = {}
		for _, p in playerList do
			if p.Parent then
				table.insert(alive, p)
			end
		end
		return alive
	end,
	GetPlayerByUserId = function(_, id)
		for _, p in playerList do
			if p.UserId == id and p.Parent then
				return p
			end
		end
		return nil
	end,
	PlayerRemoving = { Connect = function() end },
}
H.overrides.Net = {
	get = function()
		return { FireClient = function() end }
	end,
}

local function fakePlayer(id)
	local attrs = {}
	local p = { UserId = id, Name = "J" .. id, DisplayName = "J" .. id, Parent = true }
	function p:GetAttribute(k)
		return attrs[k]
	end
	function p:SetAttribute(k, v)
		attrs[k] = v
	end
	table.insert(playerList, p)
	return p
end

local Config = H.load("shared", "Config")
local Party = H.load("server/Services", "PartyService")
local a, b, c, d, e = fakePlayer(1), fakePlayer(2), fakePlayer(3), fakePlayer(4), fakePlayer(5)

check(Party.keyOf(a) == "1" and Party.isLeader(a), "seul = son propre chef")
check(Party.invite(a, 2), "invitation")
check(b:GetAttribute("InviteFrom") == 1, "invitation visible")
check(Party.accept(b), "acceptation")
check(Party.keyOf(b) == "1" and #Party.members(a) == 2, "groupe formé")
check(Party.members(b)[1] == a, "chef en premier")
check(not Party.invite(b, 3), "seul le chef invite")
check(not Party.accept(c), "pas d'invitation = refus")
Party.invite(a, 3)
Party.accept(c)
Party.invite(a, 4)
Party.accept(d)
check(#Party.members(a) == Config.Matchmaking.MaxPartySize, "groupe complet")
check(not Party.invite(a, 5), "invitation refusée quand le groupe est complet")
check(not Party.invite(e, 2), "joueur déjà dans un groupe")
Party.leave(d)
check(Party.keyOf(d) == "4" and #Party.members(a) == 3, "un membre quitte")
Party.leave(a)
check(Party.keyOf(b) == "2" and Party.keyOf(c) == "3" and Party.keyOf(a) == "1", "le chef part : groupe dissous")
Party.invite(e, 1)
Party.accept(a)
Party.leave(a)
check(e:GetAttribute("PartyId") == nil, "groupe de deux : le chef redevient seul")
a:SetAttribute("InMatch", true)
Party.invite(e, 1)
check(not Party.accept(a), "pas de groupe pendant une partie")

print(string.format("%d vérifications, %d échecs", H.passes, H.failures))
require("@lune/process").exit(if H.failures == 0 then 0 else 1)
