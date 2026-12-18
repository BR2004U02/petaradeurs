--[[
	Modes : les modes de jeu et les règles du mode du week-end.
	Kind dit quelles règles de score s'appliquent :
	- "Capture" : Prise de chantier (zones) ;
	- "FFA"     : Mêlée générale, chacun pour soi ;
	- "Payload" : La Bétonnière.
	Le chef de groupe choisit le mode ; le dernier choisi est présélectionné.
]]

local Clock = require(script.Parent.Clock)

local Modes = {}

export type Mode = {
	Id: string,
	Name: string,
	Short: string, -- une ligne pour le menu
	Kind: string,
	Order: number,
	Duration: number,
	Training: boolean?, -- contre des bots, sans file d'attente
	RewardMultiplier: number?,
	WeekendOnly: boolean?,
	Easy: boolean?, -- bots faciles
	Hidden: boolean?, -- jamais proposé dans le choix du mode
	KillTarget: number?,
	EqualWeapons: boolean?, -- armes à égalité : pas de bonus de dégâts de l'Arsenal
}

Modes.List = {
	Chantier = {
		Id = "Chantier",
		Name = "Prise de chantier",
		Short = "Tenez les 3 zones · 8 min",
		Kind = "Capture",
		Order = 1,
		Duration = 8 * 60,
	},
	WeekEnd = {
		Id = "WeekEnd",
		Name = "Mode du week-end",
		Short = "Prise de chantier avec une règle absurde · vendredi au dimanche",
		Kind = "Capture",
		Order = 4,
		Duration = 6 * 60,
		WeekendOnly = true,
	},
	Betonniere = {
		Id = "Betonniere",
		Name = "La Bétonnière",
		Short = "Escortez ou bloquez la bétonnière · 2 manches de 5 min",
		Kind = "Payload",
		Order = 2,
		Duration = 10 * 60,
	},
	Melee = {
		Id = "Melee",
		Name = "Mêlée générale",
		Short = "Chacun pour soi · premier à 20 éliminations · 6 min",
		Kind = "FFA",
		Order = 3,
		Duration = 6 * 60,
		KillTarget = 20,
	},
	-- Même partie que Prise de chantier, mais le niveau des armes (Arsenal) ne compte pas.
	ArmesEgales = {
		Id = "ArmesEgales",
		Name = "Armes égales",
		Short = "Prise de chantier sans bonus d'arme · 8 min",
		Kind = "Capture",
		Order = 5,
		Duration = 8 * 60,
		EqualWeapons = true,
	},
	-- Première partie d'un nouveau joueur : contre des bots faciles, courte, gagnée presque à coup sûr.
	Premiere = {
		Id = "Premiere",
		Name = "Première partie",
		Short = "Contre des bots faciles",
		Kind = "Capture",
		Order = 99,
		Duration = 4 * 60,
		Training = true,
		Easy = true,
		Hidden = true,
	},
	Entrainement = {
		Id = "Entrainement",
		Name = "Entraînement",
		Short = "Seul ou en groupe contre des bots · XP réduite",
		Kind = "Capture",
		Order = 6,
		Duration = 8 * 60,
		Training = true,
		RewardMultiplier = 0.5,
	},
} :: { [string]: Mode }

Modes.Default = "Chantier"

-- Règles absurdes du mode du week-end (une par semaine, à tour de rôle).
Modes.Mutators = {
	{ Id = "ToutBoum", Name = "Tout le monde en Boumboum", ForceClass = "Boumboum" },
	{ Id = "Lune", Name = "Gravité de la lune", Gravity = 0.35 },
	{ Id = "UneBalle", Name = "Une balle, un kill", DamageMultiplier = 100 },
}

-- Vendredi, samedi et dimanche (UTC). Jour 0 = jeudi 1er janvier 1970.
function Modes.isWeekend(t: number?): boolean
	return (Clock.day(t) + 3) % 7 >= 4
end

function Modes.mutator(t: number?): { [string]: any }
	local list = Modes.Mutators
	return list[(Clock.week(t) % #list) + 1]
end

function Modes.get(id: any): Mode?
	if typeof(id) ~= "string" then
		return nil
	end
	return Modes.List[id]
end

-- Le mode est-il jouable maintenant ?
function Modes.available(id: any, t: number?): boolean
	local mode = Modes.get(id)
	if not mode then
		return false
	end
	return not mode.WeekendOnly or Modes.isWeekend(t)
end

-- Modes jouables, dans l'ordre du menu.
function Modes.ordered(): { Mode }
	local list = {}
	for _, mode in Modes.List do
		table.insert(list, mode)
	end
	table.sort(list, function(a, b)
		return a.Order < b.Order
	end)
	return list
end

return Modes
