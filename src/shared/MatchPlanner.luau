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
-- groups : { { size = n, ... } } ; retourne la liste des équipes ("Rouge"/"Bleu") dans le même ordre.
function MatchPlanner.splitTeams(groups: { { size: number } }, startRed: number?, startBlue: number?): { string }
	local order = {}
	for i in groups do
		table.insert(order, i)
	end
	table.sort(order, function(a, b)
		if groups[a].size ~= groups[b].size then
			return groups[a].size > groups[b].size
		end
		return a < b
	end)
	local red, blue = startRed or 0, startBlue or 0
	local result = {}
	for _, i in order do
		if red <= blue then
			result[i] = "Rouge"
			red += groups[i].size
		else
			result[i] = "Bleu"
			blue += groups[i].size
		end
	end
	return result
end

-- Choisit la carte de la prochaine partie.
-- ids : Id des cartes, dans l'ordre de la rotation ; current : index de la carte en place (0 = aucune) ;
-- mustChange : la carte en place a déjà servi ; lastPlayed : Id de la dernière carte jouée par
-- chaque joueur prêt. On évite la carte que le plus de joueurs viennent de faire ; à égalité, on
-- garde la carte en place si elle n'a pas servi, sinon la suivante dans la rotation.
-- Chaque partie a son propre serveur : sans cet historique, on retomberait toujours sur la première carte.
function MatchPlanner.chooseMap(ids: { string }, current: number, mustChange: boolean, lastPlayed: { string }): number
	local n = #ids
	if n == 0 then
		return 0
	end
	local seen = {}
	for _, id in lastPlayed do
		seen[id] = (seen[id] or 0) + 1
	end
	local best, bestScore = 0, math.huge
	local start = if current >= 1 and current <= n and not mustChange then current else (current % n) + 1
	for step = 0, n - 1 do
		local index = ((start - 1 + step) % n) + 1
		if not (mustChange and index == current and n > 1) then
			local score = seen[ids[index]] or 0
			if score < bestScore then
				best, bestScore = index, score
			end
		end
	end
	return best
end

return MatchPlanner
