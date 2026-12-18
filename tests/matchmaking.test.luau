-- Tests du planificateur de matchmaking et de la répartition des équipes.
local H = require("./harness")
local check = H.check
local MatchPlanner = H.load("shared", "MatchPlanner")

local function sizeOf(queue, keys)
	local n = 0
	for _, key in keys do
		for _, e in queue do
			if e.key == key then
				n += e.size
			end
		end
	end
	return n
end

-- Un joueur seul attend d'abord, puis part avec des bots après MinWait
local queue = { { key = "A", size = 1, t = 100 } }
local plan = MatchPlanner.plan(queue, {}, 103, 8, 8)
check(#plan.news == 0 and #plan.fills == 0, "attente avant MinWait")
plan = MatchPlanner.plan(queue, {}, 108, 8, 8)
check(#plan.news == 1 and plan.news[1][1] == "A", "départ après MinWait")

-- Deux groupes lancés en même temps se retrouvent dans la même partie
queue = { { key = "A", size = 3, t = 100 }, { key = "B", size = 2, t = 101 } }
plan = MatchPlanner.plan(queue, {}, 110, 8, 8)
check(#plan.news == 1 and #plan.news[1] == 2, "deux groupes dans la même partie")

-- Partie pleine immédiatement sans attendre
queue = {}
for i = 1, 8 do
	table.insert(queue, { key = "P" .. i, size = 1, t = 100 })
end
plan = MatchPlanner.plan(queue, {}, 100, 8, 8)
check(#plan.news == 1 and #plan.news[1] == 8, "8 joueurs : départ immédiat")

-- 11 joueurs : une partie pleine, le reste attend puis part
table.insert(queue, { key = "Q1", size = 3, t = 101 })
plan = MatchPlanner.plan(queue, {}, 102, 8, 8)
check(#plan.news == 1 and sizeOf(queue, plan.news[1]) == 8, "première partie pleine")
plan = MatchPlanner.plan(queue, {}, 120, 8, 8)
check(#plan.news == 2, "le reste part après attente")

-- Remplissage d'une partie en cours : la plus pleine qui peut accueillir le groupe
queue = { { key = "A", size = 2, t = 100 }, { key = "B", size = 4, t = 101 } }
local open =
	{ { id = "m1", code = "c1", free = 3 }, { id = "m2", code = "c2", free = 2 }, { id = "m3", code = "c3", free = 5 } }
plan = MatchPlanner.plan(queue, open, 101, 8, 8)
local dest = {}
for _, f in plan.fills do
	dest[f.key] = f.code
end
check(dest.A == "c2", "groupe de 2 dans la partie à 2 places : " .. tostring(dest.A))
check(dest.B == "c3", "groupe de 4 dans la partie à 5 places : " .. tostring(dest.B))
check(#plan.news == 0, "pas de nouvelle partie si tout le monde est placé")

-- Un groupe n'est jamais coupé, même s'il ne rentre nulle part
queue = { { key = "A", size = 4, t = 100 } }
open = { { id = "m1", code = "c1", free = 3 } }
plan = MatchPlanner.plan(queue, open, 100, 8, 8)
check(#plan.fills == 0, "groupe trop grand pour la partie ouverte")
plan = MatchPlanner.plan(queue, open, 110, 8, 8)
check(#plan.news == 1, "nouvelle partie pour le groupe trop grand")

-- Les plus anciens d'abord quand la place manque
queue = { { key = "Late", size = 1, t = 200 }, { key = "Early", size = 1, t = 100 } }
open = { { id = "m1", code = "c1", free = 1 } }
plan = MatchPlanner.plan(queue, open, 200, 8, 8)
check(#plan.fills == 1 and plan.fills[1].key == "Early", "le plus ancien est servi d'abord")

-- Équipes : groupes jamais séparés, équilibre
local groups = { { size = 3 }, { size = 1 }, { size = 2 }, { size = 1 }, { size = 1 } }
local teams = MatchPlanner.splitTeams(groups)
local red, blue = 0, 0
for i, g in groups do
	if teams[i] == "Rouge" then
		red += g.size
	else
		blue += g.size
	end
end
check(math.abs(red - blue) <= 1, string.format("équipes équilibrées %d/%d", red, blue))
check(MatchPlanner.splitTeams({ { size = 4 } })[1] ~= nil, "un groupe seul a une équipe")
-- Puissance d'arsenal : à nombre égal, les deux joueurs Légendaires ne finissent pas ensemble
local strong = {
	{ size = 1, power = 0.16 },
	{ size = 1, power = 0.16 },
	{ size = 1, power = 0 },
	{ size = 1, power = 0 },
}
local split = MatchPlanner.splitTeams(strong)
check(split[1] ~= split[2] and split[3] ~= split[4], "puissance d'arsenal répartie entre les équipes")

-- Choix de la carte : tirage au hasard, jamais deux fois de suite la même sur un serveur
local seen = {}
for _ = 1, 300 do
	local index = MatchPlanner.randomMap(3)
	seen[index] = true
	check(index >= 1 and index <= 3, "carte tirée dans la liste")
end
check(seen[1] and seen[2] and seen[3], "les trois cartes sortent")
for avoid = 1, 3 do
	for roll = 1, 2 do
		local index = MatchPlanner.randomMap(3, avoid, function()
			return roll
		end)
		check(index ~= avoid and index >= 1 and index <= 3, "rejouer : jamais la même carte")
	end
end
check(MatchPlanner.randomMap(1, 1) == 1, "une seule carte : on la garde")
check(MatchPlanner.randomMap(0) == 0, "aucune carte")

print(string.format("%d vérifications, %d échecs", H.passes, H.failures))
require("@lune/process").exit(if H.failures == 0 then 0 else 1)
