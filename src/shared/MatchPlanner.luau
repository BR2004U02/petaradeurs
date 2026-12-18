--[[
	MatchPlanner : décide qui va où, à partir de la file d'attente et des parties
	ouvertes. Fonction pure (pas d'accès réseau), testée hors Studio.
	1. Les groupes les plus anciens d'abord.
	2. On remplit d'abord les parties en cours qui ont de la place (la plus pleine
	   qui peut accueillir tout le groupe), pour remplacer leurs bots.
	3. Le reste forme de nouvelles parties : dès qu'il y a assez de monde, ou dès
	   que le plus ancien a attendu MinWait secondes (les bots complètent).
	Un groupe n'est jamais coupé en deux.
]]

local MatchPlanner = {}

export type QueueEntry = { key: string, size: number, t: number }
export type OpenMatch = { id: string, code: string, free: number }
export type Plan = {
	fills: { { key: string, code: string, id: string } },
	news: { { string } }, -- chaque nouvelle partie : liste de clés de groupes
}

function MatchPlanner.plan(
	queue: { QueueEntry },
	open: { OpenMatch },
	now: number,
	maxPlayers: number,
	minWait: number
): Plan
	local plan: Plan = { fills = {}, news = {} }
	local waiting = table.clone(queue)
	table.sort(waiting, function(a, b)
		if a.t ~= b.t then
			return a.t < b.t
		end
		return a.key < b.key
	end)
	local slots = {}
	for _, match in open do
		if match.free > 0 then
			table.insert(slots, { id = match.id, code = match.code, free = match.free })
		end
	end

	-- 2. Remplissage des parties en cours
	local rest = {}
	for _, entry in waiting do
		local best = nil
		for _, slot in slots do
			if slot.free >= entry.size and (not best or slot.free < best.free) then
				best = slot
			end
		end
		if best then
			best.free -= entry.size
			table.insert(plan.fills, { key = entry.key, code = best.code, id = best.id })
		else
			table.insert(rest, entry)
		end
	end

	-- 3. Nouvelles parties
	while #rest > 0 do
		local oldest = rest[1]
		local total = 0
		for _, entry in rest do
			total += entry.size
		end
		if total < maxPlayers and now - oldest.t < minWait then
			break -- on attend encore un peu d'autres joueurs
		end
		local group, count, remaining = {}, 0, {}
		for _, entry in rest do
			if count + entry.size <= maxPlayers then
				table.insert(group, entry.key)
				count += entry.size
			else
				table.insert(remaining, entry)
			end
		end
		if #group == 0 then
			break
		end
		table.insert(plan.news, group)
		rest = remaining
	end
	return plan
end

-- Répartit des groupes en deux équipes équilibrées sans jamais séparer un groupe.
-- groups : { { size = n, power = p?, ... } } ; retourne la liste des équipes ("Rouge"/"Bleu")
-- dans le même ordre. Équilibre d'abord le nombre de joueurs, puis la puissance d'arsenal
-- (power : somme des bonus de dégâts des armes du groupe) : à nombre égal, le groupe va dans
-- l'équipe la moins puissante, et les groupes les plus puissants sont placés en premier.
function MatchPlanner.splitTeams(
	groups: { { size: number, power: number? } },
	startRed: number?,
	startBlue: number?
): { string }
	local order = {}
	for i in groups do
		table.insert(order, i)
	end
	table.sort(order, function(a, b)
		if groups[a].size ~= groups[b].size then
			return groups[a].size > groups[b].size
		end
		local pa, pb = groups[a].power or 0, groups[b].power or 0
		if pa ~= pb then
			return pa > pb
		end
		return a < b
	end)
	local red, blue = startRed or 0, startBlue or 0
	local redPower, bluePower = 0, 0
	local result = {}
	for _, i in order do
		local power = groups[i].power or 0
		if red < blue or (red == blue and redPower <= bluePower) then
			result[i] = "Rouge"
			red += groups[i].size
			redPower += power
		else
			result[i] = "Bleu"
			blue += groups[i].size
			bluePower += power
		end
	end
	return result
end

-- Tire au hasard la carte de la prochaine partie parmi `count` cartes.
-- avoid : index à éviter (la carte qu'on vient de jouer sur ce serveur), ignoré s'il n'y a qu'une carte.
-- roll(a, b) : tirage entier entre a et b (math.random par défaut, remplaçable pour les tests).
function MatchPlanner.randomMap(count: number, avoid: number?, roll: ((number, number) -> number)?): number
	if count <= 0 then
		return 0
	end
	local draw = roll or math.random
	if count == 1 or not avoid or avoid < 1 or avoid > count then
		return draw(1, count)
	end
	local index = draw(1, count - 1)
	return if index >= avoid then index + 1 else index
end

return MatchPlanner
