--[[
	Missions : définitions et tirage des missions du jour, de la semaine et de classe.
	Les statistiques suivies : kills, headshots, meleeKills, captures, healed,
	matches, wins. Chaque joueur a son propre tirage, le même toute la journée.
]]

local Config = require(script.Parent.Config)

local Missions = {}

export type Def = { Id: string, Stat: string, Target: number, Text: string, Class: string? }

local defs: { [string]: Def } = {}

local function def(id: string, stat: string, target: number, text: string, class: string?): string
	defs[id] = { Id = id, Stat = stat, Target = target, Text = text, Class = class }
	return id
end

Missions.DailyPool = {
	def("D_Kills", "kills", 8, "Faire %d éliminations"),
	def("D_Headshots", "headshots", 5, "Toucher %d fois la tête pour achever"),
	def("D_Melee", "meleeKills", 2, "Faire %d éliminations au corps à corps"),
	def("D_Captures", "captures", 3, "Prendre %d chantiers"),
	def("D_Healed", "healed", 400, "Soigner %d PV d'alliés"),
	def("D_Matches", "matches", 3, "Terminer %d parties"),
	def("D_Wins", "wins", 2, "Gagner %d parties"),
}

Missions.WeeklyPool = {
	def("W_Kills", "kills", 50, "Faire %d éliminations"),
	def("W_Headshots", "headshots", 30, "Achever %d adversaires d'un tir à la tête"),
	def("W_Melee", "meleeKills", 10, "Faire %d éliminations au corps à corps"),
	def("W_Captures", "captures", 20, "Prendre %d chantiers"),
	def("W_Healed", "healed", 3000, "Soigner %d PV d'alliés"),
	def("W_Matches", "matches", 15, "Terminer %d parties"),
	def("W_Wins", "wins", 8, "Gagner %d parties"),
}

-- Une mission par classe, qui change chaque semaine.
Missions.ClassPool = {
	Bagarreur = {
		def("C_Bag_Kills", "kills", 20, "Faire %d éliminations en Bagarreur", "Bagarreur"),
		def("C_Bag_Caps", "captures", 8, "Prendre %d chantiers en Bagarreur", "Bagarreur"),
	},
	Pistonneur = {
		def("C_Pis_Heads", "headshots", 12, "Achever %d adversaires à la tête en Pistonneur", "Pistonneur"),
		def("C_Pis_Kills", "kills", 15, "Faire %d éliminations en Pistonneur", "Pistonneur"),
	},
	GrosCalibre = {
		def("C_Gro_Kills", "kills", 25, "Faire %d éliminations en Gros Calibre", "GrosCalibre"),
		def("C_Gro_Caps", "captures", 8, "Prendre %d chantiers en Gros Calibre", "GrosCalibre"),
	},
	DocteurRustine = {
		def("C_Doc_Heal", "healed", 2500, "Soigner %d PV en Docteur Rustine", "DocteurRustine"),
		def("C_Doc_Caps", "captures", 8, "Prendre %d chantiers en Docteur Rustine", "DocteurRustine"),
	},
	Boumboum = {
		def("C_Bou_Kills", "kills", 20, "Faire %d éliminations en Boumboum", "Boumboum"),
		def("C_Bou_Caps", "captures", 8, "Prendre %d chantiers en Boumboum", "Boumboum"),
	},
	Fouine = {
		def("C_Fou_Melee", "meleeKills", 6, "Faire %d éliminations au corps à corps en Fouine", "Fouine"),
		def("C_Fou_Kills", "kills", 15, "Faire %d éliminations en Fouine", "Fouine"),
	},
}

-- Récompenses des 7 jours de connexion (le compteur ne repart pas à zéro si on rate un jour).
Missions.LoginRewards = {
	{ coins = 100 },
	{ coins = 150 },
	{ passXp = 500 },
	{ coins = 200 },
	{ sardines = 20 },
	{ coins = 300 },
	{ item = "BobPecheur", sardines = 30 },
}

function Missions.get(id: any): Def?
	if typeof(id) ~= "string" then
		return nil
	end
	return defs[id]
end

function Missions.text(d: Def): string
	return string.format(d.Text, d.Target)
end

-- Tire `count` missions distinctes dans `pool`, toujours le même tirage pour la même graine.
function Missions.pick(pool: { string }, count: number, seed: number): { string }
	local rng = Random.new(seed)
	local copy = table.clone(pool)
	local out = {}
	for _ = 1, math.min(count, #copy) do
		local index = rng:NextInteger(1, #copy)
		table.insert(out, copy[index])
		table.remove(copy, index)
	end
	return out
end

function Missions.classMission(className: string, week: number): string?
	local pool = Missions.ClassPool[className]
	if not pool then
		return nil
	end
	return pool[(week % #pool) + 1]
end

function Missions.rewardFor(kind: string): { [string]: any }
	local M = Config.Economy.Missions
	if kind == "daily" then
		return M.DailyReward
	elseif kind == "weekly" then
		return M.WeeklyReward
	end
	return M.ClassReward
end

return Missions
