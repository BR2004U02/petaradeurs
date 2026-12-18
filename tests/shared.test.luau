local H = require("./harness")
local check = H.check
local Config = H.load("shared", "Config")
local Catalog = H.load("shared", "Catalog")
local Season = H.load("shared", "Season")
local Missions = H.load("shared", "Missions")
local Clock = H.load("shared", "Clock")
local Progression = H.load("shared", "Progression")

-- Catalogue
local ids, kinds = {}, {}
for _, item in Catalog.Items do
	check(not ids[item.Id], "id en double " .. item.Id)
	ids[item.Id] = true
	kinds[item.Kind] = (kinds[item.Kind] or 0) + 1
	check(Config.Economy.Prices[item.Rarity] ~= nil, "rareté sans prix " .. item.Id)
	if item.Kind == "Chapeau" then
		check(item.Parts and #item.Parts > 0, "chapeau sans pièces " .. item.Id)
	end
end
print("objets", #Catalog.Items, "chapeaux", kinds.Chapeau, "peintures", kinds.Peinture)
for day = 20790, 20890 do
	local week = Clock.week(day * 86400 + 3600)
	local offers = Catalog.dailyOffers(day, week)
	local featured = Catalog.featured(week)
	check(#offers == Config.Economy.DailyOffers, "nombre d'offres jour " .. day)
	local seen, k = {}, {}
	for _, id in offers do
		check(not seen[id], "offre en double")
		seen[id] = true
		check(id ~= featured, "vedette en double")
		local item = Catalog.get(id)
		check(item and item.Source == "shop", "offre hors boutique " .. id)
		k[item.Kind] = true
	end
	check(k.Chapeau and k.Peinture, "il manque une sorte le jour " .. day)
	check(Catalog.rarityRank(Catalog.get(featured)) >= 3, "vedette pas assez rare")
	local again = Catalog.dailyOffers(day, week)
	check(table.concat(again, ",") == table.concat(offers, ","), "boutique pas déterministe")
end
local p = Catalog.price(Catalog.get("Sombrero"), true)
check(p.Coins == 1200 and p.Sardines == 240, "remise vedette " .. tostring(p.Coins) .. " " .. tostring(p.Sardines))
check(Catalog.price(Catalog.get("OrMassif")).Coins == nil, "légendaire achetable en Pièces")

-- Passe
local passItems, freeCoins, premCoins, premSardines, freeSardines = 0, 0, 0, 0, 0
for tier = 1, Config.Season.Tiers do
	for _, track in { "free", "premium" } do
		local r = Season.reward(tier, track)
		if r and r.item then
			passItems += 1
			local item = Catalog.get(r.item)
			check(item ~= nil and item.Source == "pass", "objet de passe invalide " .. r.item)
		end
		if r and r.coins then
			if track == "free" then
				freeCoins += r.coins
			else
				premCoins += r.coins
			end
		end
		if r and r.sardines then
			if track == "free" then
				freeSardines += r.sardines
			else
				premSardines += r.sardines
			end
		end
	end
end
check(Season.reward(1, "premium") ~= nil, "palier 1 premium vide")
check(
	Season.tierFromXp(0) == 0
		and Season.tierFromXp(999) == 0
		and Season.tierFromXp(1000) == 1
		and Season.tierFromXp(1e9) == 50,
	"tierFromXp"
)
print(
	"passe : objets",
	passItems,
	"pièces gratuites",
	freeCoins,
	"premium",
	premCoins,
	"sardines gratuites",
	freeSardines,
	"premium",
	premSardines
)
for _, item in Catalog.Items do
	if item.Source == "pass" then
		local found = false
		for tier = 1, 50 do
			for _, track in { "free", "premium" } do
				local r = Season.reward(tier, track)
				if r and r.item == item.Id then
					found = true
				end
			end
		end
		check(found, "objet de passe jamais donné " .. item.Id)
	end
end

-- Missions
for _, pool in { Missions.DailyPool, Missions.WeeklyPool } do
	for _, id in pool do
		local d = Missions.get(id)
		check(d ~= nil, "mission inconnue " .. id)
		check(not Missions.text(d):find("%%"), "texte de mission " .. id)
	end
end
for className in Config.Classes do
	for week = 1, 3 do
		local id = Missions.classMission(className, week)
		check(id and Missions.get(id).Class == className, "mission de classe " .. className)
	end
end
local picked = Missions.pick(Missions.DailyPool, 3, 42)
check(#picked == 3 and picked[1] ~= picked[2] and picked[2] ~= picked[3] and picked[1] ~= picked[3], "tirage distinct")
for _, r in Missions.LoginRewards do
	if r.item then
		check(Catalog.get(r.item) ~= nil, "objet de connexion")
	end
end

-- Horloge
local monday = Config.Season.StartUnix
check(Clock.week(monday) == Clock.week(monday + 6 * 86400 + 86399), "semaine lundi-dimanche")
check(Clock.week(monday - 1) == Clock.week(monday) - 1, "changement de semaine le lundi")
check(Clock.secondsToNextWeek(monday) == 7 * 86400, "secondes avant lundi " .. Clock.secondsToNextWeek(monday))
check(Clock.secondsToNextDay(monday + 10) == 86390, "secondes avant minuit")
check(
	Clock.seasonActive(monday) and not Clock.seasonActive(monday - 1) and not Clock.seasonActive(Clock.seasonEnd()),
	"saison active"
)
check(Clock.format(3 * 86400 + 4 * 3600) == "3 j 04 h", "format jours " .. Clock.format(3 * 86400 + 4 * 3600))
check(Clock.format(3725) == "01:02:05", "format heures")

-- Progression
check(select(1, Progression.levelFromXp(0)) == 1, "niveau 1")
check(select(1, Progression.levelFromXp(250)) == 2, "niveau 2")
check(Progression.isClassUnlocked("Fouine", 8) and not Progression.isClassUnlocked("Fouine", 7), "déblocage Fouine")

-- Modes
local Modes = H.load("shared", "Modes")
local friday = Config.Season.StartUnix + 4 * 86400 -- le 7 déc. 2026 est un lundi
check(not Modes.isWeekend(Config.Season.StartUnix), "lundi n'est pas le week-end")
check(Modes.isWeekend(friday) and Modes.isWeekend(friday + 2 * 86400 + 86399), "vendredi à dimanche")
check(not Modes.isWeekend(friday + 3 * 86400), "lundi suivant")
check(Modes.available("Chantier") and Modes.available("Entrainement"), "modes permanents")
check(
	Modes.available("WeekEnd", friday) and not Modes.available("WeekEnd", Config.Season.StartUnix),
	"mode du week-end"
)
check(not Modes.available("Inconnu"), "mode inconnu")
local seenMutators = {}
for w = 0, 5 do
	seenMutators[Modes.mutator(Config.Season.StartUnix + w * 7 * 86400).Id] = true
end
local nMut = 0
for _ in seenMutators do
	nMut += 1
end
check(nMut == #Modes.Mutators, "toutes les règles du week-end tournent")
for _, m in Modes.Mutators do
	if m.ForceClass then
		check(Config.Classes[m.ForceClass] ~= nil, "classe imposée inconnue")
	end
end

-- Règles d'équipe (Mêlée générale)
local WeaponMath = H.load("shared", "WeaponMath")
check(WeaponMath.canDamage("Melee", "Melee"), "Mêlée : tout le monde se touche")
check(not WeaponMath.allies("Melee", "Melee"), "Mêlée : pas d'alliés")
check(WeaponMath.allies("Rouge", "Rouge") and not WeaponMath.canDamage("Rouge", "Rouge"), "équipes classiques")
check(not WeaponMath.canDamage("Melee", "Lobby") and WeaponMath.canDamage("Melee", "Neutre"), "lobby et mannequins")
check(Modes.available("Melee") and Modes.List.Melee.KillTarget == 20, "Mêlée générale disponible, 20 éliminations")

-- Profil de test de Studio : le niveau max débloque toutes les classes.
do
	local maxLevel = Config.Progression.MaxLevel
	local lvl = Progression.levelFromXp(Progression.totalXpForLevel(maxLevel))
	check(lvl == maxLevel, "XP du niveau max " .. tostring(lvl))
	check(Progression.levelFromXp(Progression.totalXpForLevel(10)) == 10, "XP du niveau 10")
	for id in Config.Classes do
		check(Progression.isClassUnlocked(id, maxLevel, 0), "classe débloquée au niveau max " .. id)
	end
	check(
		table.find({ "Complet", "Nouveau", "NouveauZero", "Reel" }, Config.Debug.StudioProfile) ~= nil,
		"réglage StudioProfile valide"
	)
	local maxClass = Config.Progression.MaxClassLevel
	local classLvl = Progression.classLevelFromXp(Progression.totalClassXpForLevel(maxClass))
	check(classLvl == maxClass, "XP du niveau de classe max " .. tostring(classLvl))
	check(Progression.classLevelFromXp(Progression.totalClassXpForLevel(5)) == 5, "XP du niveau de classe 5")
	check((Config.Debug.StudioCoins or 0) > 0 and (Config.Debug.StudioSardines or 0) > 0, "monnaies du profil Studio")
end

-- Moments forts (rapport attractivité, étape 1)
do
	local Hl = Config.Highlights
	check(Hl.MultiKillWindow > 0 and Hl.PodiumSize >= 1 and Hl.PodiumSize <= 3, "réglages des moments forts")
	for i = 2, #Hl.Streaks do
		check(Hl.Streaks[i] > Hl.Streaks[i - 1], "séries annoncées dans l'ordre")
	end
	local Xp = Config.Progression.Xp
	check(Xp.MultiKill > 0 and Xp.Streak > 0 and Xp.Revenge > 0, "XP des moments forts")
	check(Config.Matchmaking.MinWait <= 20, "attente avant les bots de 20 s au plus")
end

print(string.format("%d vérifications, %d échecs", H.passes, H.failures))
require("@lune/process").exit(if H.failures == 0 then 0 else 1)
