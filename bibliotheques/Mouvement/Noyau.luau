--[[
	Mouvement / Noyau : la physique de déplacement d'un personnage, en calcul pur.

	Bibliothèque réutilisable : aucun service Roblox, aucune donnée du jeu.
	On lui donne l'état du personnage (vitesse, au sol ou non) et ce que veut le
	joueur ; elle rend la nouvelle vitesse horizontale, une éventuelle impulsion
	de saut et des valeurs pour la caméra. Un adaptateur (Humanoide.luau pour
	Roblox) applique ces résultats au moteur du jeu.

	Principes (ceux des jeux de tir nerveux) :
	- au sol, accélération et friction : on atteint vite sa vitesse, on s'arrête vite ;
	- au-dessus de sa vitesse normale (après une glissade), la vitesse redescend
	  en douceur au lieu de tomber d'un coup ;
	- en l'air, pas de friction : l'élan est gardé, on peut seulement l'orienter ;
	- juste après un atterrissage, un court délai sans friction : ressauter
	  aussitôt garde la vitesse (sauts enchaînés) ;
	- saut « tolérant » : appui mémorisé un instant avant de toucher le sol, et
	  saut encore permis un instant après avoir quitté un rebord ;
	- glissade : coup d'élan, ralentissement progressif, et un saut pendant la
	  glissade emporte sa vitesse dans les airs.

	Repère : plan horizontal (x, z), y vers le haut. Unités libres mais
	cohérentes (Roblox : studs et secondes).
]]

local Noyau = {}

export type ReglagesGlissade = {
	Active: boolean, -- la glissade est-elle permise (ex. réservée à une classe)
	VitesseEntree: number, -- vitesse minimale donnée au début de la glissade
	VitesseMinPourGlisser: number, -- il faut aller au moins à cette vitesse
	Deceleration: number, -- perte de vitesse par seconde pendant la glissade
	VitesseFin: number, -- la glissade s'arrête sous cette vitesse
	DureeMax: number, -- secondes
	Recharge: number, -- secondes entre deux glissades
	MultiplicateurSaut: number, -- vitesse gardée × ce facteur en sautant pendant la glissade
	Virage: number, -- degrés par seconde : on peut infléchir sa glissade
	TamponAppui: number, -- appui mémorisé (secondes) s'il arrive juste avant le sol
}

export type Reglages = {
	VitesseMarche: number,
	VitesseSprint: number,
	AccelSol: number, -- facteur d'accélération au sol (1/s)
	FrictionSol: number, -- friction au sol (1/s)
	VitesseArret: number, -- sous cette vitesse, la friction agit comme si on allait à cette vitesse
	FrictionSurVitesse: number, -- retour en douceur vers la vitesse normale (1/s)
	AccelAir: number, -- facteur d'accélération en l'air (1/s)
	ControleAir: number, -- vitesse qu'on peut ajouter dans une direction en l'air
	GainAir: boolean, -- false : on ne peut pas dépasser en l'air sa vitesse de décollage
	Gravite: number,
	HauteurSaut: number,
	HauteurDoubleSaut: number, -- 0 = pas de double saut
	TamponSaut: number, -- secondes
	DelaiRebord: number, -- secondes où l'on peut encore sauter après avoir quitté le sol
	GraceAtterrissage: number, -- secondes sans friction après avoir touché le sol
	VitesseMax: number, -- plafond horizontal absolu
	Glissade: ReglagesGlissade,
	InclinaisonGlissade: number, -- degrés de roulis de caméra en glissade
	InclinaisonPasChasse: number, -- degrés de roulis en pas chassé, à pleine vitesse
	FovBonusMax: number, -- degrés de champ de vision en plus à la vitesse max
	LissageCamera: number, -- vitesse de lissage des effets de caméra (1/s)
}

export type Entree = {
	dt: number,
	-- Vitesse réelle du personnage, lue dans le moteur (après collisions)
	vx: number,
	vy: number,
	vz: number,
	auSol: boolean,
	-- Intention du joueur : direction voulue dans le plan (longueur 0 à 1)
	dirX: number,
	dirZ: number,
	-- Direction du regard dans le plan (pour le pas chassé et la glissade à l'arrêt)
	regardX: number,
	regardZ: number,
	sprint: boolean,
	sautAppuye: boolean, -- vrai seulement à l'image de l'appui
	glissadeAppuyee: boolean, -- vrai seulement à l'image de l'appui
	accroupi: boolean?, -- touche maintenue : la glissade continue tant qu'on la tient (facultatif)
}

export type Etat = {
	horloge: number,
	auSol: boolean,
	depuisSol: number, -- moment du dernier contact avec le sol
	atterriA: number,
	sautDemandeA: number,
	glissadeDemandeeA: number,
	sauteA: number, -- moment du dernier saut (le sol est ignoré juste après)
	doubleSautFait: boolean,
	vitesseDecollage: number,
	vyMin: number, -- vitesse de chute la plus forte depuis le décollage
	glisse: boolean,
	glisseDepuis: number,
	glissadeDispoA: number,
	glisseDirX: number,
	glisseDirZ: number,
	glisseVitesse: number,
	inclinaison: number,
	fovBonus: number,
	baisse: number,
}

export type Sortie = {
	vx: number,
	vz: number,
	vy: number?, -- impulsion verticale à appliquer (saut), sinon nil
	glisse: boolean,
	inclinaison: number, -- degrés de roulis de caméra (positif = penche à droite)
	fovBonus: number, -- degrés à ajouter au champ de vision
	baisse: number, -- 0 → 1 : caméra abaissée (glissade)
	vitesse: number, -- vitesse horizontale finale
	evenements: { string }, -- "Saut", "DoubleSaut", "SautGlisse", "Glissade", "FinGlissade", "Atterrissage"
	chute: number, -- vitesse verticale à l'impact (si "Atterrissage"), sinon 0
}

local IGNORE_SOL_APRES_SAUT = 0.15 -- secondes

function Noyau.nouvelEtat(): Etat
	return {
		horloge = 0,
		auSol = true,
		depuisSol = 0,
		atterriA = -math.huge,
		sautDemandeA = -math.huge,
		glissadeDemandeeA = -math.huge,
		sauteA = -math.huge,
		doubleSautFait = false,
		vitesseDecollage = 0,
		vyMin = 0,
		glisse = false,
		glisseDepuis = 0,
		glissadeDispoA = 0,
		glisseDirX = 0,
		glisseDirZ = -1,
		glisseVitesse = 0,
		inclinaison = 0,
		fovBonus = 0,
		baisse = 0,
	}
end

local function longueur(x: number, z: number): number
	return math.sqrt(x * x + z * z)
end

local function lisser(actuel: number, cible: number, taux: number, dt: number): number
	return cible + (actuel - cible) * math.exp(-taux * dt)
end

-- Accélération « à la Quake » : on ajoute de la vitesse dans la direction voulue
-- sans dépasser `cible` dans cette direction. Rend la nouvelle vitesse.
local function accelerer(
	vx: number,
	vz: number,
	dirX: number,
	dirZ: number,
	cible: number,
	facteur: number,
	plafondAjout: number,
	dt: number
): (number, number)
	local actuelle = vx * dirX + vz * dirZ
	local ajout = math.min(cible, plafondAjout) - actuelle
	if ajout <= 0 then
		return vx, vz
	end
	local pas = math.min(facteur * cible * dt, ajout)
	return vx + dirX * pas, vz + dirZ * pas
end

-- Friction au sol. Au-dessus de la vitesse voulue (élan d'une glissade), la
-- vitesse en trop fond en douceur ; sinon friction normale.
local function frotter(vx: number, vz: number, voulue: number, r: Reglages, dt: number): (number, number)
	local v = longueur(vx, vz)
	if v < 1e-4 then
		return 0, 0
	end
	local nouvelle
	if voulue > 0 and v > voulue then
		nouvelle = voulue + (v - voulue) * math.exp(-r.FrictionSurVitesse * dt)
		-- et un peu de friction normale pour ramener exactement sur la cible
		nouvelle = math.max(voulue, nouvelle - math.max(v, r.VitesseArret) * r.FrictionSol * dt * 0.1)
	else
		local perte = math.max(v, r.VitesseArret) * r.FrictionSol * dt
		nouvelle = math.max(0, v - perte)
	end
	local k = nouvelle / v
	return vx * k, vz * k
end

local function plafonner(vx: number, vz: number, max: number): (number, number)
	local v = longueur(vx, vz)
	if v > max and v > 0 then
		local k = max / v
		return vx * k, vz * k
	end
	return vx, vz
end

-- Fait tourner (x, z) vers (cx, cz) d'au plus `maxRad`.
local function tourner(x: number, z: number, cx: number, cz: number, maxRad: number): (number, number)
	local a = math.atan2(z, x)
	local b = math.atan2(cz, cx)
	local d = (b - a + math.pi) % (2 * math.pi) - math.pi
	d = math.clamp(d, -maxRad, maxRad)
	local n = a + d
	return math.cos(n), math.sin(n)
end

local function finirGlissade(etat: Etat, r: Reglages, evenements: { string })
	etat.glisse = false
	etat.glissadeDispoA = etat.horloge + r.Glissade.Recharge
	table.insert(evenements, "FinGlissade")
end

function Noyau.pas(etat: Etat, e: Entree, r: Reglages): Sortie
	local dt = math.max(e.dt, 0)
	etat.horloge += dt
	local t = etat.horloge
	local g = r.Glissade
	local evenements = {}
	local chute = 0
	local vy: number? = nil

	-- Le sol : juste après un saut, le moteur peut encore dire « au sol ».
	local auSol = e.auSol and (t - etat.sauteA) > IGNORE_SOL_APRES_SAUT
	if auSol and not etat.auSol then
		table.insert(evenements, "Atterrissage")
		chute = math.max(0, -etat.vyMin)
		etat.atterriA = t
		etat.doubleSautFait = false
	end
	if not auSol then
		etat.vyMin = math.min(etat.vyMin, e.vy)
	else
		etat.vyMin = 0
		etat.depuisSol = t
	end
	etat.auSol = auSol

	if e.sautAppuye then
		etat.sautDemandeA = t
	end
	if e.glissadeAppuyee then
		etat.glissadeDemandeeA = t
	end

	local vx, vz = e.vx, e.vz
	local dirLong = longueur(e.dirX, e.dirZ)
	local dirX, dirZ = 0, 0
	if dirLong > 1e-3 then
		dirX, dirZ = e.dirX / dirLong, e.dirZ / dirLong
	end
	local intensite = math.min(dirLong, 1)
	local voulue = (if e.sprint then r.VitesseSprint else r.VitesseMarche) * intensite

	-- Début de glissade
	local vitesse = longueur(vx, vz)
	if
		g.Active
		and not etat.glisse
		and auSol
		and t >= etat.glissadeDispoA
		and (t - etat.glissadeDemandeeA) <= g.TamponAppui
		and vitesse >= g.VitesseMinPourGlisser
	then
		etat.glissadeDemandeeA = -math.huge
		etat.glisse = true
		etat.glisseDepuis = t
		if vitesse > 1e-3 then
			etat.glisseDirX, etat.glisseDirZ = vx / vitesse, vz / vitesse
		else
			etat.glisseDirX, etat.glisseDirZ = e.regardX, e.regardZ
		end
		etat.glisseVitesse = math.min(math.max(vitesse, g.VitesseEntree), r.VitesseMax)
		table.insert(evenements, "Glissade")
	end

	-- Saut : sol, ou rebord quitté depuis peu, et appui récent
	local peutSauter = auSol or ((t - etat.depuisSol) <= r.DelaiRebord and (t - etat.sauteA) > r.DelaiRebord)
	local sautVoulu = (t - etat.sautDemandeA) <= r.TamponSaut
	if sautVoulu and peutSauter then
		etat.sautDemandeA = -math.huge
		etat.sauteA = t
		etat.auSol = false
		vy = math.sqrt(2 * r.Gravite * r.HauteurSaut)
		if etat.glisse then
			-- Saut glissé : la vitesse de glissade part dans les airs.
			local v = math.min(etat.glisseVitesse * g.MultiplicateurSaut, r.VitesseMax)
			vx, vz = etat.glisseDirX * v, etat.glisseDirZ * v
			etat.glisse = false
			etat.glissadeDispoA = t + g.Recharge
			table.insert(evenements, "SautGlisse")
		else
			table.insert(evenements, "Saut")
		end
		etat.vitesseDecollage = longueur(vx, vz)
		auSol = false
	elseif e.sautAppuye and not auSol and not peutSauter and r.HauteurDoubleSaut > 0 and not etat.doubleSautFait then
		etat.sautDemandeA = -math.huge
		etat.doubleSautFait = true
		vy = math.sqrt(2 * r.Gravite * r.HauteurDoubleSaut)
		table.insert(evenements, "DoubleSaut")
	end

	if etat.glisse then
		-- Glissade : on file droit (léger virage permis), en ralentissant.
		if not auSol then
			finirGlissade(etat, r, evenements) -- tombé d'un rebord : l'élan reste
		else
			if dirLong > 1e-3 then
				etat.glisseDirX, etat.glisseDirZ =
					tourner(etat.glisseDirX, etat.glisseDirZ, dirX, dirZ, math.rad(g.Virage) * dt)
			end
			-- Un mur a freiné le personnage (vitesse réelle bien sous celle donnée
			-- à l'image précédente) : on repart de la vitesse réelle.
			if t > etat.glisseDepuis and longueur(vx, vz) < etat.glisseVitesse - 2 then
				etat.glisseVitesse = longueur(vx, vz)
			end
			etat.glisseVitesse = math.max(0, etat.glisseVitesse - g.Deceleration * dt)
			vx, vz = etat.glisseDirX * etat.glisseVitesse, etat.glisseDirZ * etat.glisseVitesse
			local tenue = e.accroupi == nil or e.accroupi
			if etat.glisseVitesse <= g.VitesseFin or (t - etat.glisseDepuis) >= g.DureeMax or not tenue then
				finirGlissade(etat, r, evenements)
			end
		end
	elseif auSol then
		-- Au sol : friction (sauf juste après l'atterrissage), puis accélération.
		if (t - etat.atterriA) > r.GraceAtterrissage then
			vx, vz = frotter(vx, vz, voulue, r, dt)
		end
		if intensite > 0 then
			vx, vz = accelerer(vx, vz, dirX, dirZ, voulue, r.AccelSol, math.huge, dt)
		end
	else
		-- En l'air : pas de friction, on oriente son élan.
		if intensite > 0 then
			local avant = longueur(vx, vz)
			vx, vz = accelerer(vx, vz, dirX, dirZ, math.max(voulue, 1e-3), r.AccelAir, r.ControleAir, dt)
			if not r.GainAir then
				local plafond = math.max(avant, etat.vitesseDecollage, voulue)
				vx, vz = plafonner(vx, vz, plafond)
			end
		end
	end

	vx, vz = plafonner(vx, vz, r.VitesseMax)
	vitesse = longueur(vx, vz)

	-- Caméra : roulis (glissade, pas chassé), champ de vision, hauteur.
	local droiteX, droiteZ = -e.regardZ, e.regardX
	local lateral = vx * droiteX + vz * droiteZ
	local cibleInclinaison = if etat.glisse
		then r.InclinaisonGlissade
		else -math.clamp(lateral / math.max(r.VitesseSprint, 1e-3), -1, 1) * r.InclinaisonPasChasse
	local surplus = math.clamp((vitesse - r.VitesseMarche) / math.max(r.VitesseMax - r.VitesseMarche, 1e-3), 0, 1)
	etat.inclinaison = lisser(etat.inclinaison, cibleInclinaison, r.LissageCamera, dt)
	etat.fovBonus = lisser(etat.fovBonus, surplus * r.FovBonusMax, r.LissageCamera * 0.6, dt)
	etat.baisse = lisser(etat.baisse, if etat.glisse then 1 else 0, r.LissageCamera * 1.5, dt)

	return {
		vx = vx,
		vz = vz,
		vy = vy,
		glisse = etat.glisse,
		inclinaison = etat.inclinaison,
		fovBonus = etat.fovBonus,
		baisse = etat.baisse,
		vitesse = vitesse,
		evenements = evenements,
		chute = chute,
	}
end

-- Vitesse horizontale la plus forte que ces réglages peuvent produire (pour un
-- contrôle anti-triche côté serveur).
function Noyau.vitesseMaxPossible(r: Reglages): number
	return r.VitesseMax
end

return Noyau
