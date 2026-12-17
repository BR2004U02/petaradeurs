--[[
	FPS/Validation : contrôles du serveur sur les tirs d'un joueur, sans Roblox
	(testable avec Lune). Le serveur fait autorité : le client annonce un tir et
	la cible visée, le serveur vérifie qu'il était possible.

	- Cadence : seau de jetons (absorbe la gigue du réseau sans permettre de
	  tirer plus vite que la fiche).
	- Chargeur : compté côté serveur, rechargé quand il est vide ou après un
	  temps sans tirer.
	- Historique des positions : on garde les positions récentes de chaque
	  cible et on accepte un tir sur l'une d'elles (compensation du ping).
	- Distance entre le rayon du tir et la tête ou le corps de la cible.

	Réglages (facultatifs) :
		ToleranceCadence  marge sur la cadence (1,2 = 20 %)
		RafaleAdmise      jetons en réserve
		Compensation      secondes de retard acceptées sur la position d'une cible
		Historique        secondes d'historique gardées
		ToleranceCorps    studs entre le rayon et le corps
		ToleranceTete     studs entre le rayon et la tête
]]

local Validation = {}

export type Reglages = {
	ToleranceCadence: number?,
	RafaleAdmise: number?,
	Compensation: number?,
	Historique: number?,
	ToleranceCorps: number?,
	ToleranceTete: number?,
}

local DEFAUT = {
	ToleranceCadence = 1.2,
	RafaleAdmise = 3,
	Compensation = 0.25,
	Historique = 1,
	ToleranceCorps = 3.2,
	ToleranceTete = 1.8,
}

local function reglage(r: Reglages?, nom: string): number
	local v = r and (r :: any)[nom]
	return if v ~= nil then v else (DEFAUT :: any)[nom]
end

----------------------------------------------------------------------
-- Tireur : cadence et chargeur
----------------------------------------------------------------------
export type Tireur = {
	jetons: number,
	dernier: number,
	dernierTir: number,
	balles: number?,
}

function Validation.tireur(): Tireur
	return { jetons = DEFAUT.RafaleAdmise, dernier = -math.huge, dernierTir = -math.huge, balles = nil }
end

-- fiche : Cadence, Chargeur?, Rechargement? (mêmes noms que FPS/Tir).
function Validation.accepterTir(tireur: Tireur, fiche: any, t: number, reglages: Reglages?): boolean
	local reserve = reglage(reglages, "RafaleAdmise")
	local cadence = fiche.Cadence * reglage(reglages, "ToleranceCadence")
	local ecoule = if tireur.dernier == -math.huge then math.huge else t - tireur.dernier
	tireur.jetons = math.min(reserve, tireur.jetons + ecoule * cadence)
	tireur.dernier = t
	if tireur.jetons < 1 then
		return false
	end
	if fiche.Chargeur then
		local depuis = t - tireur.dernierTir
		if tireur.balles == nil or depuis >= (fiche.Rechargement or 1.5) * 0.9 then
			tireur.balles = fiche.Chargeur
		end
		if (tireur.balles :: number) <= 0 then
			return false
		end
		tireur.balles = (tireur.balles :: number) - 1
	end
	tireur.jetons -= 1
	tireur.dernierTir = t
	return true
end

-- Changement d'arme : le chargeur repart plein (comme côté client).
function Validation.changerArme(tireur: Tireur)
	tireur.balles = nil
end

----------------------------------------------------------------------
-- Historique des positions d'une cible
----------------------------------------------------------------------
export type Echantillon = { t: number, corps: Vector3, tete: Vector3 }
export type Historique = { Echantillon }

function Validation.historique(): Historique
	return {}
end

function Validation.noter(h: Historique, t: number, corps: Vector3, tete: Vector3, reglages: Reglages?)
	table.insert(h, { t = t, corps = corps, tete = tete })
	local limite = t - reglage(reglages, "Historique")
	while #h > 0 and h[1].t < limite do
		table.remove(h, 1)
	end
end

-- Distance la plus courte entre un rayon (origine, direction unitaire) et un
-- point ; rend aussi la distance le long du rayon (0 si le point est derrière).
function Validation.distanceRayon(origine: Vector3, direction: Vector3, point: Vector3): (number, number)
	local leLong = math.max(0, (point - origine):Dot(direction))
	local proche = origine + direction * leLong
	return (point - proche).Magnitude, leLong
end

export type Verdict = {
	touche: boolean,
	tete: boolean,
	distance: number, -- le long du rayon
}

--[[
	Le rayon passe-t-il assez près de la cible, à sa position actuelle ou à une
	position récente ? teteAnnoncee : le client dit avoir touché la tête.
	hauteursCorps : décalages verticaux testés autour du centre du corps.
]]
function Validation.verifierImpact(
	h: Historique,
	actuel: Echantillon,
	origine: Vector3,
	direction: Vector3,
	t: number,
	teteAnnoncee: boolean,
	reglages: Reglages?,
	hauteursCorps: { number }?
): Verdict
	local depuis = t - reglage(reglages, "Compensation")
	local hauteurs = hauteursCorps or { -1.5, 0, 1 }
	local meilleurCorps, meilleureTete, distance = math.huge, math.huge, math.huge
	local function tester(e: Echantillon)
		local dTete, lTete = Validation.distanceRayon(origine, direction, e.tete)
		if dTete < meilleureTete then
			meilleureTete = dTete
			if dTete < meilleurCorps then
				distance = lTete
			end
		end
		for _, dy in hauteurs do
			local d, l = Validation.distanceRayon(origine, direction, e.corps + Vector3.new(0, dy, 0))
			if d < meilleurCorps then
				meilleurCorps = d
				distance = l
			end
		end
	end
	for _, e in h do
		if e.t >= depuis then
			tester(e)
		end
	end
	tester(actuel)
	local teteOk = meilleureTete <= reglage(reglages, "ToleranceTete")
	local corpsOk = meilleurCorps <= reglage(reglages, "ToleranceCorps")
	return {
		touche = teteOk or corpsOk,
		tete = teteAnnoncee and teteOk,
		distance = distance,
	}
end

return Validation
