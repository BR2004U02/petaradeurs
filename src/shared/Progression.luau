--[[
	Progression : courbes de niveau et règles d'XP, partagées serveur et client.
	Règle absolue du design doc : la progression débloque de la variété,
	jamais de la puissance. Les PV et dégâts ne dépendent pas du niveau.
]]

local Config = require(script.Parent.Config)

local Progression = {}

local P = Config.Progression

-- XP nécessaire pour passer du niveau `level` au suivant.
function Progression.xpToNext(level: number): number
	return P.LevelBaseXp + P.LevelStepXp * (level - 1)
end

-- XP totale qu'il faut pour atteindre ce niveau (profil de test Studio).
function Progression.totalXpForLevel(level: number): number
	local total = 0
	for l = 1, math.min(level, P.MaxLevel) - 1 do
		total += Progression.xpToNext(l)
	end
	return total
end

-- Convertit une XP totale en (niveau, XP dans le niveau, XP pour le suivant).
function Progression.levelFromXp(totalXp: number): (number, number, number)
	local level = 1
	local remaining = totalXp
	while level < P.MaxLevel do
		local need = Progression.xpToNext(level)
		if remaining < need then
			return level, remaining, need
		end
		remaining -= need
		level += 1
	end
	return P.MaxLevel, 0, 0
end

function Progression.classXpToNext(level: number): number
	return P.ClassLevelBaseXp + P.ClassLevelStepXp * (level - 1)
end

-- XP de classe totale qu'il faut pour atteindre ce niveau de classe (profil de test Studio).
function Progression.totalClassXpForLevel(level: number): number
	local total = 0
	for l = 1, math.min(level, P.MaxClassLevel) - 1 do
		total += Progression.classXpToNext(l)
	end
	return total
end

function Progression.classLevelFromXp(totalXp: number): (number, number, number)
	local level = 1
	local remaining = totalXp
	while level < P.MaxClassLevel do
		local need = Progression.classXpToNext(level)
		if remaining < need then
			return level, remaining, need
		end
		remaining -= need
		level += 1
	end
	return P.MaxClassLevel, 0, 0
end

function Progression.isClassUnlocked(className: string, level: number, prestige: number?): boolean
	local class = Config.Classes[className]
	if not class then
		return false
	end
	return (prestige or 0) > 0 or level >= (class.UnlockLevel or 1)
end

return Progression
