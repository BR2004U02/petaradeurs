-- L'Atelier : surcharges des fiches, banque de contenu (brouillon, publication,
-- retour arrière, journal, rôles) et sécurité des demandes.
local H = require("./harness")
local check = H.check
local roblox = require("@lune/roblox")
local Color3 = roblox.Color3
local Vector3 = roblox.Vector3

local Config = H.load("shared", "Config")
local Content = H.load("shared", "Content")
local ContentBank = H.load("server/Services", "ContentBank")
local AtelierApi = H.load("server/Services", "AtelierApi")

----------------------------------------------------------------------
-- Codage des valeurs
----------------------------------------------------------------------
local c = Content.decode(Content.encode(Color3.fromRGB(120, 100, 80)))
check(typeof(c) == "Color3" and math.floor(c.R * 255 + 0.5) == 120, "couleur codée puis décodée")
local v = Content.decode(Content.encode(Vector3.new(4, 6, 1)))
check(typeof(v) == "Vector3" and v.Y == 6, "Vector3 codé puis décodé")
check(Content.same({ a = 1, b = { 2 } }, { a = 1, b = { 2 } }), "égalité de tables")
check(not Content.same({ a = 1 }, { a = 1, b = 2 }), "tables différentes")
check(Content.format(0.25) == "0.25" and Content.format(20) == "20", "format des nombres")

----------------------------------------------------------------------
-- Application sur Config (en place) et retour aux valeurs du code
----------------------------------------------------------------------
local defaults = Content.capture(Config)
local rivets = Config.Weapons.Rivets -- référence gardée par le code du jeu
local dmg0 = rivets.Damage
Content.apply(Config, defaults, {
	Weapon = { Rivets = { Damage = dmg0 + 4, Color = Content.encode(Color3.fromRGB(1, 2, 3)) } },
	Class = { Bagarreur = { Scale = { Height = 1.2 } } },
})
check(rivets.Damage == dmg0 + 4, "la fiche gardée par le code voit la nouvelle valeur")
check(Config.Weapons.Rivets == rivets, "même table (modification en place)")
check(typeof(rivets.Color) == "Color3", "couleur décodée dans la fiche")
local scale = Config.Classes.Bagarreur.Scale
check(scale and scale.Height == 1.2 and scale.Width == defaults.Class.Bagarreur.Scale.Width, "silhouette fusionnée")
Content.apply(Config, defaults, {})
check(rivets.Damage == dmg0, "retour aux valeurs du code")
check(Config.Classes.Bagarreur.Scale.Height == defaults.Class.Bagarreur.Scale.Height, "silhouette d'origine")
check(defaults.Weapon.Rivets ~= rivets, "les défauts sont une copie")

----------------------------------------------------------------------
-- Nettoyage d'une banque abîmée : le jeu ne tombe jamais
----------------------------------------------------------------------
local clean, errors = Content.sanitize({
	Weapon = {
		Rivets = { Damage = 9999, FireRate = 12, Inconnu = 3 },
		Fantome = { Damage = 10 },
	},
	Class = { Bagarreur = { Weapon = "Fantome", Health = 175 } },
	Truc = {},
}, defaults)
check(Content.get(clean, "Weapon", "Rivets", "FireRate") == 12, "valeur valide gardée")
check(Content.get(clean, "Weapon", "Rivets", "Damage") == nil, "valeur hors limites écartée")
check(Content.get(clean, "Weapon", "Rivets", "Inconnu") == nil, "champ inconnu écarté")
check(clean.Weapon.Fantome == nil, "fiche inconnue écartée")
check(Content.get(clean, "Class", "Bagarreur", "Weapon") == nil, "référence cassée écartée")
check(Content.get(clean, "Class", "Bagarreur", "Health") == 175, "PV gardés")
check(#errors == 5, "5 erreurs signalées : " .. #errors)
local _, garbage = Content.sanitize("n'importe quoi", defaults)
check(#garbage == 1, "banque illisible signalée")

-- TTK et alertes d'équilibrage
check(math.abs(Content.ttk({ Kind = "Auto", Damage = 20, FireRate = 10 }, 150) - 0.7) < 1e-6, "TTK 8 tirs à 10/s")
local changes = Content.diff({}, { Weapon = { Rivets = { Damage = 75, FireRate = 20 } } }, defaults, {
	ChangeWarn = 0.5,
	MinTtk = 0.4,
	TtkHealth = 150,
})
check(#changes == 2, "deux champs changent")
local warned = 0
for _, ch in changes do
	if ch.Warning and ch.Warning:find("TTK") then
		warned += 1
	end
end
check(warned == 2, "alerte TTK sur l'arme trop forte")

----------------------------------------------------------------------
-- Banque : brouillon, conflits, publication, versions, retour arrière
----------------------------------------------------------------------
local now = 1000
local bank = ContentBank.new(ContentBank.memoryStore(), defaults, {
	MaxVersions = 3,
	now = function()
		return now
	end,
})
check(bank:published().version == 0, "aucune version au départ")
local ok, errs = bank:patch({ { Type = "Weapon", Id = "Rivets", Key = "Damage", Value = 24, From = nil } }, 1)
check(ok and #errs == 0, "champ du brouillon modifié")
check(#bank:pending() == 1, "un changement en attente")
ok = bank:patch({ { Type = "Weapon", Id = "Rivets", Key = "Damage", Value = 30, From = nil } }, 2)
check(not ok, "conflit : le second admin est prévenu, pas d'écrasement")
check(Content.get(bank:draft().overrides, "Weapon", "Rivets", "Damage") == 24, "valeur du premier gardée")
bank:patch({ { Type = "Weapon", Id = "Rivets", Key = "FireRate", Value = defaults.Weapon.Rivets.FireRate } }, 1)
check(
	Content.get(bank:draft().overrides, "Weapon", "Rivets", "FireRate") == nil,
	"valeur égale au défaut non gardée"
)

local entry = bank:publish("Rivets plus forts", 1)
check(entry and entry.version == 1, "publication v1")
check(#bank:pending() == 0, "brouillon = version publiée")
check(select(1, bank:publish("rien", 1)) == nil, "rien à publier")
bank:patch({ { Type = "Weapon", Id = "Rivets", Key = "Damage", Value = 26, From = 24 } }, 1)
bank:publish("v2", 1)
bank:patch({ { Type = "Weapon", Id = "Rivets", Key = "Damage", Value = nil, From = 26 } }, 1)
check(Content.get(bank:draft().overrides, "Weapon", "Rivets", "Damage") == nil, "retour au défaut dans le brouillon")
bank:publish("v3", 1)
check(bank:published().version == 3, "v3 en jeu")
local back = bank:rollback(1, "Retour à v1", 1)
check(back.version == 4 and back.from == 1, "retour arrière = nouvelle version v4")
check(Content.get(bank:published().overrides, "Weapon", "Rivets", "Damage") == 24, "valeurs de v1 en jeu")
check(bank:version(1) == nil, "seules les MaxVersions dernières versions sont gardées")
check(#bank:versions(10) == 3, "liste des versions")
bank:rollback(0, "Valeurs du code", 1)
check(next(bank:published().overrides) == nil, "v0 = valeurs du code")

----------------------------------------------------------------------
-- Journal en ajout seul, sur plusieurs pages
----------------------------------------------------------------------
for i = 1, 120 do
	bank:log({ by = 1, action = "test", target = tostring(i) })
end
local entries, head = bank:journal(1)
check(head == 3 and entries[1].target == "120", "dernière ligne en premier, page 3")
check(#bank:journal(3) == 120, "toutes les lignes relues")
check(ContentBank.clear == nil and ContentBank.deleteLog == nil, "aucune fonction d'effacement")

----------------------------------------------------------------------
-- Demandes de l'interface : rôles, validation, limite de débit
----------------------------------------------------------------------
local OWNER, DESIGNER, TESTER, STRANGER = 100, 200, 300, 400
local clock = 0
local published = 0
local api = AtelierApi.new(ContentBank.new(ContentBank.memoryStore(), defaults, { MaxVersions = 200 }), function(id)
	return id == OWNER
end, {
	now = function()
		return clock
	end,
	onPublished = function()
		published += 1
	end,
})
local r = api:handle(STRANGER, { action = "etat" })
check(not r.ok, "compte sans rôle refusé")
check(
	not api:handle(
		STRANGER,
		{ action = "modifier", ops = { { Type = "Weapon", Id = "Rivets", Key = "Damage", Value = 1 } } }
	).ok,
	"modification sans rôle refusée"
)
check(api:handle(OWNER, { action = "etat" }).role == "Proprietaire", "Propriétaire en dur")
check(api:handle(OWNER, { action = "role", userId = DESIGNER, role = "Concepteur" }).ok, "rôle Concepteur donné")
check(api:handle(OWNER, { action = "role", userId = TESTER, role = "Testeur" }).ok, "rôle Testeur donné")
check(
	not api:handle(OWNER, { action = "role", userId = 5, role = "Proprietaire" }).ok,
	"personne d'autre ne devient Propriétaire"
)
check(not api:handle(OWNER, { action = "role", userId = OWNER, role = nil }).ok, "le Propriétaire garde la main")
check(
	not api:handle(DESIGNER, { action = "role", userId = 7, role = "Testeur" }).ok,
	"seul le Propriétaire gère les rôles"
)

local function edit(user, key, value, from)
	return api:handle(
		user,
		{ action = "modifier", ops = { { Type = "Weapon", Id = "Rivets", Key = key, Value = value, From = from } } }
	)
end
check(not edit(TESTER, "Damage", 22).ok, "le Testeur ne modifie rien")
check(not edit(DESIGNER, "Damage", 9999).ok, "valeur hors limites refusée, pas corrigée")
check(not edit(DESIGNER, "Kind", "Lancer").ok, "option inconnue refusée")
check(not edit(DESIGNER, "PasUnChamp", 1).ok, "champ non déclaré refusé")
check(
	not api:handle(
		DESIGNER,
		{ action = "modifier", ops = { { Type = "Class", Id = "Bagarreur", Key = "Weapon", Value = "Fantome" } } }
	).ok,
	"référence inconnue refusée"
)
check(edit(DESIGNER, "Damage", 22).ok, "le Concepteur modifie le brouillon")
check(edit(DESIGNER, "Color", Content.encode(Color3.fromRGB(10, 20, 30))).ok, "couleur acceptée")
check(not api:handle(DESIGNER, { action = "publier", message = "test" }).ok, "le Concepteur ne publie pas")
check(not api:handle(OWNER, { action = "publier", message = "" }).ok, "message de publication obligatoire")
local pub = api:handle(OWNER, { action = "publier", message = "Rivets à 22" })
check(pub.ok and pub.version == 1 and pub.changes == 2, "publication par le Propriétaire")
check(published == 1, "les serveurs de jeu sont prévenus")
check(api:handle(OWNER, { action = "revenir", version = 0 }).ok, "retour aux valeurs du code")
local journal = api:handle(DESIGNER, { action = "journal" })
check(journal.ok and #journal.entries >= 6, "journal lisible par le Concepteur")
check(not api:handle(TESTER, { action = "journal" }).ok, "journal fermé au Testeur")
local found = false
for _, e in journal.entries do
	if e.action == "publication" and e.target == "Weapon.Rivets.Damage" and e.reason == "Rivets à 22" then
		found = e.version == 1 and e.before ~= nil and e.after == "22"
	end
end
check(found, "ligne de journal : cible, avant/après, motif, version")
check(not api:handle(OWNER, { action = "inconnue" }).ok, "action inconnue refusée")
check(not api:handle(OWNER, "pas une table").ok, "demande mal formée refusée")

-- Limite : WritesPerMinute écritures par minute et par admin
local limitApi = AtelierApi.new(ContentBank.new(ContentBank.memoryStore(), defaults), function()
	return true
end, {
	now = function()
		return clock
	end,
})
local accepted, last = 0, nil
for i = 1, Config.Atelier.WritesPerMinute + 5 do
	local res = limitApi:handle(1, {
		action = "modifier",
		ops = { { Type = "Weapon", Id = "Rivets", Key = "Damage", Value = 100 + i, From = last } },
	})
	if res.ok then
		accepted += 1
		last = 100 + i
	end
end
check(accepted == Config.Atelier.WritesPerMinute, "limite d'écritures par minute : " .. accepted)
clock += 61
check(
	limitApi:handle(
		1,
		{ action = "modifier", ops = { { Type = "Weapon", Id = "Rivets", Key = "Damage", Value = 50, From = last } } }
	).ok,
	"de nouveau permis une minute après"
)

print(string.format("%d vérifications, %d échecs", H.passes, H.failures))
require("@lune/process").exit(if H.failures == 0 then 0 else 1)
