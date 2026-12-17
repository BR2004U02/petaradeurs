--[[
	FPS/Tir : l'état d'une arme côté client, sans Roblox (testable avec Lune).
	Cadence, chargeur, rechargement, dispersion qui grandit en rafale et recul.

	Fiche d'arme attendue (champs facultatifs entre crochets) :
		Cadence            tirs par seconde
		Chargeur           [nombre de balles ; absent = infini]
		Rechargement       [secondes]
		Automatique        [true : on tire tant que la détente est tenue]
		DispersionLibre    [tirs sans dispersion au début d'une rafale]
		DispersionParTir   [degrés ajoutés par tir après les tirs libres]
		DispersionMax      [degrés]
		DispersionRetour   [secondes sans tirer pour revenir à 0]
		ReculVertical      [degrés par tir]
		ReculHorizontal    [degrés, au hasard à gauche ou à droite]

	Le temps t est fourni par le jeu (os.clock() par exemple).
]]

local Tir = {}

export type Fiche = {
	Cadence: number,
	Chargeur: number?,
	Rechargement: number?,
	Automatique: boolean?,
	DispersionLibre: number?,
	DispersionParTir: number?,
	DispersionMax: number?,
	DispersionRetour: number?,
	ReculVertical: number?,
	ReculHorizontal: number?,
}

export type Etat = {
	fiche: Fiche,
	balles: number?,
	pret: number, -- heure du prochain tir possible
	rechargeFin: number?, -- heure de fin du rechargement en cours
	rechargeDebut: number,
	suite: number, -- tirs consécutifs (rafale en cours)
	dernierTir: number,
	detenteRelachee: boolean,
}

export type Coup = {
	dispersion: number, -- degrés
	reculVertical: number,
	reculHorizontal: number,
}

function Tir.nouveau(fiche: Fiche): Etat
	return {
		fiche = fiche,
		balles = fiche.Chargeur,
		pret = 0,
		rechargeFin = nil,
		rechargeDebut = 0,
		suite = 0,
		dernierTir = -math.huge,
		detenteRelachee = true,
	}
end

-- Fait avancer le rechargement ; à appeler avant de lire l'état.
function Tir.maj(etat: Etat, t: number)
	if etat.rechargeFin and t >= etat.rechargeFin then
		etat.rechargeFin = nil
		etat.balles = etat.fiche.Chargeur
	end
	if t - etat.dernierTir >= (etat.fiche.DispersionRetour or 0.25) then
		etat.suite = 0
	end
end

function Tir.enRechargement(etat: Etat): boolean
	return etat.rechargeFin ~= nil
end

-- Avancement du rechargement entre 0 et 1, ou nil.
function Tir.avancementRechargement(etat: Etat, t: number): number?
	local fin = etat.rechargeFin
	if not fin then
		return nil
	end
	local duree = fin - etat.rechargeDebut
	return if duree > 0 then math.clamp((t - etat.rechargeDebut) / duree, 0, 1) else 1
end

-- Lance le rechargement ; faux si le chargeur est plein ou déjà en cours.
function Tir.recharger(etat: Etat, t: number): boolean
	local fiche = etat.fiche
	if not fiche.Chargeur or etat.rechargeFin or etat.balles == fiche.Chargeur then
		return false
	end
	etat.rechargeDebut = t
	etat.rechargeFin = t + (fiche.Rechargement or 1.5)
	return true
end

function Tir.dispersion(etat: Etat): number
	local fiche = etat.fiche
	local surplus = etat.suite - (fiche.DispersionLibre or 0)
	if surplus <= 0 or not fiche.DispersionParTir then
		return 0
	end
	return math.min(fiche.DispersionMax or math.huge, surplus * fiche.DispersionParTir)
end

--[[
	Détente tenue (ou non) à l'heure t. Rend un Coup si un tir part, sinon nil.
	Chargeur vide : le rechargement part tout seul.
	hasard : fonction rendant un nombre entre 0 et 1 (math.random par défaut).
]]
function Tir.detente(etat: Etat, t: number, tenue: boolean, hasard: (() -> number)?): Coup?
	Tir.maj(etat, t)
	if not tenue then
		etat.detenteRelachee = true
		return nil
	end
	local fiche = etat.fiche
	if etat.rechargeFin or t < etat.pret then
		return nil
	end
	if not fiche.Automatique and not etat.detenteRelachee then
		return nil
	end
	if etat.balles ~= nil and etat.balles <= 0 then
		Tir.recharger(etat, t)
		return nil
	end
	local intervalle = 1 / fiche.Cadence
	-- Pas de retard cumulé si une image a duré plus d'un intervalle.
	local base = if t - etat.pret > intervalle then t else etat.pret
	etat.pret = base + intervalle
	etat.detenteRelachee = false
	etat.suite += 1
	etat.dernierTir = t
	if etat.balles ~= nil then
		etat.balles -= 1
	end
	local r = hasard or math.random
	local cote = if r() < 0.5 then -1 else 1
	return {
		dispersion = Tir.dispersion(etat),
		reculVertical = fiche.ReculVertical or 0,
		reculHorizontal = cote * (fiche.ReculHorizontal or 0) * r(),
	}
end

return Tir
