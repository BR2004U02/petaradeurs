-- Traduction FR → EN : exemples, puis balayage de tous les textes affichés du code.
local fs = require("@lune/fs")
local H = require("./harness")
local check = H.check
local Lang = H.load("shared", "Lang")

local function same(fr, en)
	local got = Lang.translate(fr)
	check(got == en, string.format("« %s » → « %s » (attendu « %s »)", fr, got, en))
end

-- Exemples : exact, modèles, captures traduites, découpages, emojis, texte riche
same("Casier", "Locker")
same("🎒 Casier", "🎒 Locker")
same("Faire 12 éliminations en Docteur Rustine", "Get 12 eliminations as Doc Patch")
same(
	"Manche 2 : la Fanfare Rouge escorte la bétonnière, la Compagnie Bleue la bloque !",
	"Round 2: the Red Brass Band escorts the cement mixer, the Blue Company blocks it!"
)
same("Bagarreur · Fusil à rivets", "Brawler · Rivet Rifle")
same("Niveau 4 → 5", "Level 4 → 5")
same("Niveau 12", "Level 12")
same("PRÊT ! ✔", "READY! ✔")
same("Tu finis 3e sur 8", "You finished #3 of 8")
same('<font color="#E24834">Lulu</font> a bu la tasse 🐟', '<font color="#E24834">Lulu</font> fell in the drink 🐟')
same(
	'<font color="#E24834">Momo</font> 🔩 Fusil à rivets <font color="#46A0EB">Lulu</font>',
	'<font color="#E24834">Momo</font> 🔩 Rivet Rifle <font color="#46A0EB">Lulu</font>'
)
same(
	"Mission accomplie (Gagner 2 parties) : 50 💰 · +100 XP de passe",
	"Mission complete (Win 2 matches): 50 💰 · +100 pass XP"
)
same(
	"🔒 🎒 Casier s'ouvre après 2 parties de plus.\nVa d'abord t'amuser un peu !",
	"🔒 🎒 Locker opens after 2 more matches.\nGo have some fun first!"
)
same(
	"Bien ! Maintenant, tire sur trois mannequins différents (Clic gauche).  (2/3)",
	"Good! Now shoot three different dummies (Left click).  (2/3)"
)
same(
	"Cercle jaune ou Entrée : JOUER · 1 à 6 : classe · M : classes · B : menu et groupe",
	"Yellow circle or Enter: PLAY · 1 to 6: class · M: classes · B: menu and party"
)
same("Perchoir [Clic droit]", "Perch [Right click]")
same("Touche F retirée de « Corps à corps »", "Key F removed from “Melee”")
same("⭐ Passe premium : 800 🐟", "⭐ Premium pass: 800 🐟")
same("Lulu Rivet", "Lulu Rivet") -- les noms restent
same("12:30", "12:30")

Lang.choice = "fr"
check(Lang.t("Casier") == "Casier", "le choix fr garde le français")
Lang.choice = "auto"
Lang.localeId = "en-us"
check(Lang.t("Casier") == "Locker", "compte anglais → anglais")
Lang.localeId = "fr-ca"
check(Lang.t("Casier") == "Casier", "compte français → français")
Lang.localeId = "es-es"
check(Lang.current() == "en", "autre langue → anglais")

-- Aucun modèle trop vague (au moins 2 caractères de texte fixe)
for fr in Lang.EN do
	if fr:find("{}", 1, true) then
		local fixed = fr:gsub("{}", "")
		check(#fixed >= 2, "modèle trop vague : " .. fr)
	end
end

----------------------------------------------------------------------
-- Balayage : tout texte qui ressemble à une phrase affichée doit être traduit.
----------------------------------------------------------------------
-- Textes jamais montrés aux joueurs (journaux, noms internes) ou volontairement gardés.
local IGNORE = {
	["Combattant sans Humanoid, HumanoidRootPart ou Head"] = true, -- erreur interne
	["Victoire"] = true, -- champs AnalyticsService
	["Défaite"] = true,
	["Arrivée"] = true,
	["La mer"] = true, -- cause de mort interne (le fil affiche « a bu la tasse »)
	["Gégé la Clé"] = true, -- noms des bots
	["Raoul Pétard"] = true,
	["Bébert Grue"] = true,
	-- étiquettes des journaux de réessai du matchmaking
	["téléportation"] = true,
	["entraînement"] = true,
	["affectation lue"] = true,
	["élection"] = true,
	["serveur réservé"] = true,
	["nouvelle partie"] = true,
	["serveur privé"] = true,
	["code privé"] = true,
	["lecture du code"] = true,
	-- morceaux de phrases assemblées (la phrase entière est testée plus haut)
	["Mission accomplie ("] = true,
	["Partie entre amis +"] = true,
	["ta prochaine partie"] = true,
}
-- Fichiers sans texte affiché aux joueurs (journaux, et libellés de la future admin en français).
local LOG_FILES = {
	["server/Services/Analytics.luau"] = true,
	["shared/Lang.luau"] = true,
	["shared/Schema.luau"] = true,
	-- L'Atelier (plateforme admin) est un outil interne en français seulement.
	["client/Atelier.client.luau"] = true,
	["server/Services/AtelierApi.luau"] = true,
	["server/Services/AtelierService.luau"] = true,
	-- Menu admin des armes XSF : outil interne, en français seulement.
	["client/Controllers/MenuAdminXSF.luau"] = true,
	["server/Services/AdminXSF.luau"] = true,
	["server/Services/ContentBank.luau"] = true,
	["shared/Content.luau"] = true,
}

local function scan(dir, rel)
	for _, name in fs.readDir(dir) do
		local path = dir .. "/" .. name
		local relPath = rel .. name
		if fs.isDir(path) then
			scan(path, relPath .. "/")
		elseif name:match("%.luau$") and not LOG_FILES[relPath] then
			local src = fs.readFile(path)
			src = src:gsub("%-%-%[%[.-%]%]", ""):gsub("%-%-[^\n]*", "")
			for line in src:gmatch("[^\n]+") do
				local isLog = line:find("warn%(") or line:find("print%(") or line:find("error%(")
				if not isLog then
					for s in line:gmatch('"([^"\n]*)"') do
						-- phrase française : une minuscule accentuée ou deux mots dont un en minuscules
						local sentence = s:find("[\195][\160-\191]") or s:find("%a+ %l%l")
						local fragment = s:sub(1, 1) == " " or s:sub(-1) == " "
						local technical = s:find("^rbxasset") or s:find("^%[") or s:find("^[%w_]+$")
						if sentence and not fragment and not technical then
							local sample = s:gsub("%%[%-%d%.]*[dsf]", "7"):gsub("\\n", "\n")
							if IGNORE[sample] == nil then
								check(Lang.known(sample), "pas traduit (" .. relPath .. ") : " .. sample)
							end
						end
					end
				end
			end
		end
	end
end
scan("src", "")

-- Panneaux de la carte (souvent en capitales, donc pas vus par le balayage)
local mapSrc = fs.readFile("src/server/Services/MapBuilder.luau")
for text in mapSrc:gmatch('sign%(%s*"([^"]+)"') do
	check(Lang.known(text), "panneau pas traduit : " .. text)
end
for text in mapSrc:gmatch('buildBase%(%-?1, "%a+", "([^"]+)"%)') do
	check(Lang.known(text), "base pas traduite : " .. text)
end
for text in mapSrc:gmatch('Name = "([^"]+)", build') do
	check(Lang.known(text), "carte pas traduite : " .. text)
end

print(string.format("%d vérifications, %d échecs", H.passes, H.failures))
if H.failures > 0 then
	error("tests en échec")
end
