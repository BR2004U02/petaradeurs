-- Bibliothèque Mouvement (bibliotheques/Mouvement/Noyau) : physique de
-- déplacement simulée sur un sol plat, sans Roblox. Vérifie les sensations
-- voulues : on atteint vite sa vitesse, l'élan est gardé en l'air, sauts
-- tolérants, glissade réservée, saut glissé, plafond de vitesse.
local H = require("./harness")
local check = H.check
local Noyau = require("../bibliotheques/Mouvement/Noyau")

local DT = 1 / 60
local G = 196.2

local function reglages(glissade: boolean)
	return {
		VitesseMarche = 18,
		VitesseSprint = 26,
		AccelSol = 12,
		FrictionSol = 8,
		VitesseArret = 6,
		FrictionSurVitesse = 2.5,
		AccelAir = 8,
		ControleAir = 8,
		GainAir = false,
		Gravite = G,
		HauteurSaut = 9,
		HauteurDoubleSaut = 6,
		TamponSaut = 0.12,
		DelaiRebord = 0.1,
		GraceAtterrissage = 0.12,
		VitesseMax = 45,
		Glissade = {
			Active = glissade,
			VitesseEntree = 34,
			VitesseMinPourGlisser = 14,
			Deceleration = 14,
			VitesseFin = 18,
			DureeMax = 1,
			Recharge = 0.5,
			MultiplicateurSaut = 1.15,
			Virage = 60,
			TamponAppui = 0.15,
		},
		InclinaisonGlissade = 6,
		InclinaisonPasChasse = 2,
		FovBonusMax = 8,
		LissageCamera = 10,
	}
end

-- Petit monde : sol plat en y = 0, gravité, un « rebord » optionnel (sol absent après x > bord).
local function monde(glissade: boolean?)
	local w = {
		r = reglages(glissade == true),
		etat = Noyau.nouvelEtat(),
		x = 0,
		y = 0,
		z = 0,
		vx = 0,
		vy = 0,
		vz = 0,
		bord = math.huge, -- au-delà de z < -bord, plus de sol
		sortie = nil :: any,
		evenements = {} :: { string },
	}
	function w.pas(entree)
		local auSol = w.y <= 0.001 and -w.z < w.bord
		local s = Noyau.pas(w.etat, {
			dt = DT,
			vx = w.vx,
			vy = w.vy,
			vz = w.vz,
			auSol = auSol,
			dirX = entree.dirX or 0,
			dirZ = entree.dirZ or 0,
			regardX = 0,
			regardZ = -1,
			sprint = entree.sprint == true,
			sautAppuye = entree.saut == true,
			glissadeAppuyee = entree.glisse == true,
		}, w.r)
		w.sortie = s
		for _, e in s.evenements do
			table.insert(w.evenements, e)
		end
		w.vx, w.vz = s.vx, s.vz
		if s.vy then
			w.vy = s.vy
		end
		-- intégration verticale
		local solSous = -w.z < w.bord
		if w.y > 0.001 or w.vy > 0 or not solSous then
			w.vy -= G * DT
			w.y += w.vy * DT
			if w.y <= 0 and solSous then
				w.y, w.vy = 0, 0
			end
		end
		w.x += w.vx * DT
		w.z += w.vz * DT
		return s
	end
	function w.pendant(secondes, entree)
		for _ = 1, math.floor(secondes / DT + 0.5) do
			w.pas(entree)
		end
	end
	function w.vitesse()
		return math.sqrt(w.vx * w.vx + w.vz * w.vz)
	end
	function w.a(evenement)
		return table.find(w.evenements, evenement) ~= nil
	end
	return w
end

local AVANT = { dirZ = -1 }
local SPRINT = { dirZ = -1, sprint = true }

-- 1. Au sol : on atteint vite sa vitesse, sans la dépasser, et on s'arrête vite.
do
	local w = monde()
	w.pendant(0.25, AVANT)
	check(w.vitesse() > 17, ("marche atteinte en 0,25 s (%.1f)"):format(w.vitesse()))
	w.pendant(1, AVANT)
	check(math.abs(w.vitesse() - 18) < 0.5, ("vitesse de marche stable (%.1f)"):format(w.vitesse()))
	w.pendant(0.4, SPRINT)
	check(math.abs(w.vitesse() - 26) < 0.5, ("sprint atteint (%.1f)"):format(w.vitesse()))
	w.pendant(0.3, {})
	check(w.vitesse() < 0.5, ("arrêt en 0,3 s (%.2f)"):format(w.vitesse()))
end

-- 2. Glissade réservée : sans le droit, rien ne se passe.
do
	local w = monde(false)
	w.pendant(0.5, SPRINT)
	w.pas({ dirZ = -1, sprint = true, glisse = true })
	w.pendant(0.1, SPRINT)
	check(not w.a("Glissade"), "pas de glissade sans le droit")
	check(w.vitesse() <= 26.01, "pas d'élan sans glissade")
end

-- 3. Glissade : coup d'élan, ralentissement progressif, fin propre.
do
	local w = monde(true)
	w.pendant(0.5, SPRINT)
	w.pas({ dirZ = -1, sprint = true, glisse = true })
	check(w.a("Glissade"), "la glissade démarre")
	check(w.vitesse() >= 33.5, ("élan de glissade (%.1f)"):format(w.vitesse()))
	check(w.sortie.glisse and w.sortie.baisse > 0, "caméra abaissée en glissade")
	w.pendant(0.3, {})
	check(w.vitesse() > 28 and w.vitesse() < 34, ("ralentit doucement (%.1f)"):format(w.vitesse()))
	check(w.sortie.inclinaison > 1, ("caméra penchée en glissade (%.1f°)"):format(w.sortie.inclinaison))
	check(w.sortie.fovBonus > 0.5, "champ de vision élargi par la vitesse")
	w.pendant(1, {})
	check(w.a("FinGlissade"), "la glissade se termine")
	check(not w.sortie.glisse, "plus de glissade après 1 s")
end

-- 4. Après la glissade, l'élan fond en douceur (pas de coupure nette).
do
	local w = monde(true)
	w.pendant(0.5, SPRINT)
	w.pas({ dirZ = -1, sprint = true, glisse = true })
	local fin = false
	for _ = 1, 120 do
		w.pas(SPRINT)
		if not w.sortie.glisse and not fin then
			fin = true
			local avant = w.vitesse()
			w.pas(SPRINT)
			check(avant - w.vitesse() < 1.5, ("pas de coupure à la fin (%.1f → %.1f)"):format(avant, w.vitesse()))
		end
	end
	check(fin, "fin de glissade atteinte en courant")
	check(math.abs(w.vitesse() - 26) < 1, ("retour au sprint (%.1f)"):format(w.vitesse()))
end

-- 5. Saut glissé : l'élan part dans les airs et y reste.
do
	local w = monde(true)
	w.pendant(0.5, SPRINT)
	w.pas({ dirZ = -1, sprint = true, glisse = true })
	w.pendant(0.1, SPRINT)
	local avant = w.vitesse()
	w.pas({ dirZ = -1, sprint = true, saut = true })
	check(w.a("SautGlisse"), "saut glissé déclenché")
	check(w.vitesse() > avant * 1.1, ("saut glissé plus rapide (%.1f → %.1f)"):format(avant, w.vitesse()))
	check(w.vitesse() <= 45, "plafond de vitesse respecté")
	local envol = w.vitesse()
	w.pendant(0.4, {})
	check(w.y > 0, "toujours en l'air")
	check(math.abs(w.vitesse() - envol) < 0.01, "en l'air, sans touche, l'élan est gardé")
	w.pendant(0.4, SPRINT)
	check(w.vitesse() <= envol + 0.01, "en l'air, pas de gain de vitesse")
end

-- 6. Hauteur de saut et double saut (une seule fois).
do
	local w = monde()
	w.pas({ saut = true })
	check(w.a("Saut"), "saut au sol")
	local haut = 0
	for _ = 1, 60 do
		w.pas({})
		haut = math.max(haut, w.y)
	end
	check(math.abs(haut - 9) < 0.6, ("hauteur de saut ~9 (%.2f)"):format(haut))
	check(w.a("Atterrissage"), "atterrissage signalé")
	w = monde()
	w.pas({ saut = true })
	w.pendant(0.2, {})
	w.pas({ saut = true })
	check(w.a("DoubleSaut"), "double saut en l'air")
	w.evenements = {}
	w.pendant(0.05, {})
	w.pas({ saut = true })
	check(not w.a("DoubleSaut"), "pas de troisième saut")
end

-- 7. Saut tolérant : appui juste avant de toucher le sol.
do
	local w = monde()
	w.pas({ saut = true })
	w.pas({}) -- décolle
	-- redescendre jusqu'à 0,05 s du sol, puis appuyer
	local t = 0
	while w.y > 0 or w.vy > 0 do
		local tempsRestant = if w.vy < 0 then w.y / -w.vy else math.huge
		if tempsRestant < 0.06 and not w.etat.doubleSautFait then
			-- double saut déjà possible : on l'utilise d'abord pour tester le tampon seul
			w.etat.doubleSautFait = true
			w.pas({ saut = true })
		else
			w.pas({})
		end
		t += DT
		if t > 3 then
			break
		end
	end
	w.evenements = {}
	w.pendant(0.1, {})
	check(w.a("Saut"), "l'appui juste avant le sol fait sauter à l'atterrissage")
end

-- 8. Rebord : on peut encore sauter un instant après l'avoir quitté.
do
	local w = monde()
	w.bord = 5
	w.pendant(1, AVANT) -- passe le rebord à 18 studs/s
	-- trouver le moment où le sol disparaît
	w = monde()
	w.bord = 5
	local quitte = false
	for _ = 1, 120 do
		w.pas(AVANT)
		if -w.z >= w.bord then
			quitte = true
			break
		end
	end
	check(quitte, "rebord atteint")
	w.pendant(0.05, AVANT)
	w.evenements = {}
	w.pas({ dirZ = -1, saut = true })
	check(w.a("Saut"), "saut permis juste après le rebord")
	check(not w.a("DoubleSaut"), "ce n'est pas le double saut")
end

-- 9. Sauts enchaînés : ressauter dès l'atterrissage garde la vitesse.
do
	local w = monde(true)
	w.pendant(0.5, SPRINT)
	w.pas({ dirZ = -1, sprint = true, glisse = true })
	w.pas({ dirZ = -1, sprint = true, saut = true })
	local envol = w.vitesse()
	for _ = 1, 3 do
		local garde = 0
		while not (w.y <= 0 and w.vy == 0) and garde < 300 do
			w.pas({})
			garde += 1
		end
		w.pas({ saut = true })
	end
	check(w.vitesse() > envol - 2, ("élan gardé sur 3 sauts enchaînés (%.1f → %.1f)"):format(envol, w.vitesse()))
end

-- 10. Plafond de vitesse : une poussée extérieure énorme est ramenée au maximum.
do
	local w = monde()
	w.vz = -200
	w.y, w.vy = 5, 0
	w.pas({})
	check(w.vitesse() <= 45.001, "vitesse plafonnée")
	check(Noyau.vitesseMaxPossible(w.r) == 45, "vitesse max exposée pour le serveur")
end

-- 11. Pas chassé : la caméra penche du côté opposé au déplacement.
do
	local w = monde()
	w.pendant(0.5, { dirX = 1 })
	check(w.sortie.inclinaison < -0.5, ("roulis en pas chassé (%.2f°)"):format(w.sortie.inclinaison))
end

print(string.format("%d vérifications, %d échecs", H.passes, H.failures))
require("@lune/process").exit(if H.failures == 0 then 0 else 1)
