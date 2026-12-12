--[[
	Season : contenu du passe de combat (50 paliers, deux pistes).
	Piste gratuite : des Pièces, quelques Sardines et 3 objets exclusifs.
	Piste premium (achetée en Sardines d'or) : une récompense à chaque palier,
	6 objets exclusifs, et assez de Sardines pour rembourser une bonne partie du passe.
	Les récompenses ne donnent jamais de puissance.
]]

local Config = require(script.Parent.Config)

local Season = {}

local FREE_ITEMS = { [10] = "BoueeCanard", [25] = "Rouille", [50] = "CasquetteMarin" }
local PREMIUM_ITEMS = {
	[1] = "ChapeauCapitaine",
	[12] = "Algues",
	[24] = "CasqueScaphandre",
	[36] = "Nacre",
	[45] = "Abysses",
	[50] = "CouronneCorail",
}

-- Récompense d'un palier sur une piste ("free" ou "premium"), ou nil.
function Season.reward(tier: number, track: string): { [string]: any }?
	if tier < 1 or tier > Config.Season.Tiers then
		return nil
	end
	if track == "free" then
		if FREE_ITEMS[tier] then
			return { item = FREE_ITEMS[tier] }
		elseif tier == 15 or tier == 35 or tier == 45 then
			return { sardines = 20 }
		elseif tier % 2 == 0 then
			return { coins = 75 }
		end
		return nil
	end
	if PREMIUM_ITEMS[tier] then
		return { item = PREMIUM_ITEMS[tier] }
	elseif tier % 4 == 0 then
		return { sardines = 50 }
	end
	return { coins = 100 }
end

function Season.tierFromXp(xp: number): number
	return math.clamp(math.floor(xp / Config.Season.TierXp), 0, Config.Season.Tiers)
end

return Season
