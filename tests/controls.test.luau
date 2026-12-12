-- Registre des commandes : défauts valides, sans doublon, sauvegarde nettoyée,
-- échange de touches, et noms d'actions traduits.
local H = require("./harness")
local check = H.check
local Controls = H.load("shared", "Controls")
local Lang = H.load("shared", "Lang")

-- Défauts : touches permises, pas deux actions sur la même touche.
local ids, keys, pads = {}, {}, {}
for _, action in Controls.Actions do
	check(not ids[action.Id], "action en double " .. action.Id)
	ids[action.Id] = true
	check(table.find(Controls.Categories, action.Category) ~= nil, action.Id .. " : catégorie inconnue")
	check(Lang.known(action.Name), action.Id .. " : nom sans traduction anglaise « " .. action.Name .. " »")
	local d = Controls.default(action.Id)
	for _, slot in { "k1", "k2" } do
		local k = d[slot]
		check(Controls.allowed(slot, k), action.Id .. " : touche par défaut refusée " .. k)
		if k ~= "" then
			check(not keys[k], "touche par défaut en double " .. k)
			keys[k] = true
		end
	end
	check(Controls.allowed("g", d.g), action.Id .. " : bouton de manette refusé " .. d.g)
	if d.g ~= "" then
		check(not pads[d.g], "bouton de manette en double " .. d.g)
		pads[d.g] = true
	end
end
for _, category in Controls.Categories do
	check(Lang.known(category), "catégorie sans traduction " .. category)
end
for _, name in Controls.KeyNames do
	check(Lang.known(name) or #name <= 2, "nom de touche sans traduction " .. name)
end

-- Touches permises ou non
check(Controls.allowed("k1", "R"), "R permise")
check(Controls.allowed("k2", "MouseButton2"), "clic droit permis")
check(not Controls.allowed("k1", "W"), "W (avancer) réservée")
check(not Controls.allowed("k1", "One"), "1 réservée (classes)")
check(not Controls.allowed("k1", "Escape"), "Échap réservée")
check(not Controls.allowed("k1", "ButtonA"), "bouton de manette refusé au clavier")
check(not Controls.allowed("g", "E"), "touche clavier refusée à la manette")
check(not Controls.allowed("g", "ButtonStart"), "Start réservé")
check(not Controls.allowed("k1", "PasUneTouche"), "nom inconnu refusé")
check(not Controls.allowed("k1", 42), "nombre refusé")
check(Controls.allowed("k1", ""), "effacer permis")

-- Sauvegarde nettoyée par le serveur
local clean = Controls.sanitize({
	Ability = { k1 = "R", k2 = "Q", g = "ButtonStart" }, -- k2 = défaut, g réservé
	Inconnue = { k1 = "R" },
	Fire = "n'importe quoi",
	Jump = { k1 = "W" },
	Melee = { k2 = "" },
})
check(
	clean.Ability and clean.Ability.k1 == "R" and clean.Ability.k2 == nil and clean.Ability.g == nil,
	"nettoyage Ability"
)
check(clean.Inconnue == nil and clean.Fire == nil and clean.Jump == nil, "entrées invalides retirées")
check(clean.Melee and clean.Melee.k2 == "", "effacement gardé")
check(next(Controls.sanitize(nil)) == nil and next(Controls.sanitize("x")) == nil, "sauvegarde absente")

-- Résolution et différences
local binds = Controls.resolve({ Ability = { k1 = "R" } })
check(binds.Ability.k1 == "R" and binds.Ability.k2 == "Q", "résolution Ability")
check(binds.Fire.k1 == "MouseButton1", "défaut du tir")
local diff = Controls.diff(binds)
check(diff.Ability.k1 == "R" and diff.Fire == nil, "diff : seulement les changements")
check(next(Controls.diff(Controls.resolve(nil))) == nil, "diff vide pour les défauts")

-- Échange : donner F (corps à corps) à la capacité
binds = Controls.resolve(nil)
local swapped = Controls.assign(binds, "Ability", "k1", "F")
check(swapped == "Melee", "F reprise au corps à corps")
check(binds.Ability.k1 == "F" and binds.Melee.k1 == "E", "échange E <-> F")
-- Même action, autre slot : Q passe en k1, E en k2
binds = Controls.resolve(nil)
swapped = Controls.assign(binds, "Ability", "k1", "Q")
check(swapped == nil and binds.Ability.k1 == "Q" and binds.Ability.k2 == "E", "échange dans la même action")
-- Manette : RB au tir
binds = Controls.resolve(nil)
swapped = Controls.assign(binds, "Fire", "g", "ButtonR1")
check(swapped == "Melee" and binds.Melee.g == "ButtonR2", "échange manette")
-- Clavier et manette ne se mélangent pas ; touche refusée sans effet
binds = Controls.resolve(nil)
check(Controls.assign(binds, "Jump", "k1", "W") == nil and binds.Jump.k1 == "Space", "touche réservée ignorée")
Controls.assign(binds, "Jump", "k1", "")
check(binds.Jump.k1 == "", "effacer une touche")
check(Controls.diff(binds).Jump.k1 == "", "effacement sauvegardé")

-- Saut : Espace et A restent à Roblox (sinon plus de saut, Humanoid.Jump étant
-- réécrit par Roblox à chaque image).
local jumpDefault = Controls.default("Jump")
check(Controls.robloxHandles("Jump", jumpDefault.k1), "Espace laissé à Roblox pour le saut")
check(Controls.robloxHandles("Jump", jumpDefault.g), "A laissé à Roblox pour le saut")
check(not Controls.robloxHandles("Jump", "X"), "autre touche de saut gérée par le jeu")
check(not Controls.robloxHandles("Slide", "Space"), "Espace donné à la glissade géré par le jeu")

print(string.format("%d vérifications, %d échecs", H.passes, H.failures))
require("@lune/process").exit(if H.failures == 0 then 0 else 1)
