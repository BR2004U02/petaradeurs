-- Bibliothèque FPS (bibliotheques/FPS) : Tir (cadence, chargeur, rechargement,
-- dispersion) et Validation (contrôles du serveur), sans Roblox.
local H = require("./harness")
local check = H.check
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local Tir = require("../bibliotheques/FPS/Tir")
local env = setmetatable({ Vector3 = roblox.Vector3 }, { __index = _G })
local Validation = luau.load(fs.readFile("bibliotheques/FPS/Validation.luau"), { environment = env })()
local V = roblox.Vector3.new

local function zero()
	return 0
end

----------------------------------------------------------------------
-- Tir : un fusil automatique, 10 tirs/s, 30 balles
----------------------------------------------------------------------
local fusil = {
	Cadence = 10,
	Chargeur = 30,
	Rechargement = 2,
	Automatique = true,
	DispersionLibre = 4,
	DispersionParTir = 0.35,
	DispersionMax = 2.5,
	DispersionRetour = 0.25,
	ReculVertical = 0.55,
	ReculHorizontal = 0.12,
}
local etat = Tir.nouveau(fusil)
local tirs, t = 0, 0
local derniere = nil
while t < 1.0 - 1e-9 do
	local coup = Tir.detente(etat, t, true, zero)
	if coup then
		tirs += 1
		derniere = coup
	end
	t += 1 / 60
end
check(tirs == 10, "10 tirs en 1 s à 10 tirs/s (" .. tirs .. ")")
check(etat.balles == 20, "20 balles restantes")
check(derniere and derniere.dispersion > 0, "la dispersion grandit en rafale")
check(derniere and derniere.dispersion <= 2.5, "dispersion plafonnée")
check(derniere and derniere.reculVertical == 0.55, "recul vertical de la fiche")

-- Image longue (saccade) : pas de rafale de rattrapage.
etat = Tir.nouveau(fusil)
check(Tir.detente(etat, 0, true, zero) ~= nil, "premier tir")
check(Tir.detente(etat, 0.5, true, zero) ~= nil, "tir après une longue image")
check(Tir.detente(etat, 0.51, true, zero) == nil, "pas de tir de rattrapage juste après")

-- Retour de la dispersion après une pause.
Tir.maj(etat, 2)
check(Tir.dispersion(etat) == 0 and etat.suite == 0, "dispersion remise à zéro après une pause")

-- Chargeur vide : rechargement automatique, puis plein.
etat = Tir.nouveau(fusil)
t = 0
for _ = 1, 30 do
	Tir.detente(etat, t, true, zero)
	t += 0.1
end
check(etat.balles == 0, "chargeur vidé")
check(Tir.detente(etat, t, true, zero) == nil, "pas de tir à vide")
check(Tir.enRechargement(etat), "rechargement lancé tout seul")
check(Tir.detente(etat, t + 1, true, zero) == nil, "pas de tir pendant le rechargement")
local a = Tir.avancementRechargement(etat, t + 1)
check(a and math.abs(a - 0.5) < 1e-6, "avancement du rechargement à mi-chemin")
check(Tir.detente(etat, t + 2.01, true, zero) ~= nil, "tir après le rechargement")
check(etat.balles == 29, "chargeur plein puis une balle tirée")

-- Rechargement manuel refusé si plein.
etat = Tir.nouveau(fusil)
check(not Tir.recharger(etat, 0), "pas de rechargement avec un chargeur plein")

-- Semi-automatique : il faut relâcher la détente.
local pistolet = { Cadence = 6, Chargeur = 12, Rechargement = 1.4, Automatique = false }
etat = Tir.nouveau(pistolet)
check(Tir.detente(etat, 0, true, zero) ~= nil, "pistolet : premier tir")
check(Tir.detente(etat, 0.5, true, zero) == nil, "pistolet : détente tenue, pas de second tir")
Tir.detente(etat, 0.6, false, zero)
check(Tir.detente(etat, 0.7, true, zero) ~= nil, "pistolet : tir après avoir relâché")

----------------------------------------------------------------------
-- Validation : cadence et chargeur côté serveur
----------------------------------------------------------------------
local tireur = Validation.tireur()
local acceptes = 0
for i = 0, 99 do
	if Validation.accepterTir(tireur, fusil, i * 0.02) then -- client tricheur : 50 tirs/s
		acceptes += 1
	end
end
check(acceptes <= 3 + 2 * 12 + 1, "cadence trop rapide refusée (" .. acceptes .. " acceptés en 2 s)")

tireur = Validation.tireur()
acceptes = 0
for i = 0, 29 do
	if Validation.accepterTir(tireur, fusil, i * 0.1) then
		acceptes += 1
	end
end
check(acceptes == 30, "cadence normale acceptée")
check(not Validation.accepterTir(tireur, fusil, 3.0), "31e balle sans recharger refusée")
check(Validation.accepterTir(tireur, fusil, 3.0 + 2), "accepté après le temps de rechargement")

----------------------------------------------------------------------
-- Validation : impact, avec l'historique des positions
----------------------------------------------------------------------
local h = Validation.historique()
-- La cible était à x = 0 il y a 0,1 s, elle est maintenant à x = 8.
Validation.noter(h, 9.9, V(0, 3, -30), V(0, 5, -30))
local actuel = { t = 10, corps = V(8, 3, -30), tete = V(8, 5, -30) }
local verdict = Validation.verifierImpact(h, actuel, V(0, 5, 0), V(0, 0, -1), 10, true)
check(verdict.touche and verdict.tete, "tir sur la position d'il y a 0,1 s accepté (tête)")
check(math.abs(verdict.distance - 30) < 1e-6, "distance le long du rayon")

local vieux = Validation.historique()
Validation.noter(vieux, 9.0, V(0, 3, -30), V(0, 5, -30))
verdict = Validation.verifierImpact(vieux, actuel, V(0, 5, 0), V(0, 0, -1), 10, true)
check(not verdict.touche, "position trop ancienne (1 s) refusée")

verdict = Validation.verifierImpact(h, actuel, V(0, 3, 0), V(0, 0, -1), 10, true)
check(verdict.touche and not verdict.tete, "tête annoncée mais rayon au corps : dégâts du corps")

Validation.noter(h, 20, V(0, 0, 0), V(0, 2, 0))
check(#h == 1, "l'historique oublie les positions trop anciennes")

print(string.format("%d vérifications, %d échecs", H.passes, H.failures))
require("@lune/process").exit(if H.failures == 0 then 0 else 1)
