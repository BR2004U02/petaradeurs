--[[
	ConversionXSF : traduit la fiche d'une arme (format de la bibliothèque FPS et
	du jeu : Kind, Damage, FireRate, Magazine…) en fiche d'arme XSF (Class, Fire,
	Ammo, Damage, Recoil, Handling…), le format de ReplicatedStorage.XSF.Weapons.<nom>.Config.

	Pur : aucune dépendance à Roblox ni au jeu (testable avec Lune).

	Unités : nos vitesses sont en studs/s, celles d'XSF en m/s (XSF compte
	1 m = 1 / 0,28 stud, GameConfig.Ballistics.StudsPerMeter) ; nos dégâts sont
	des points de vie, comme ceux d'XSF.
]]

local ConversionXSF = {}

ConversionXSF.MetresParStud = 0.28
ConversionXSF.GraviteXSF = 9.81 -- m/s², GameConfig.Ballistics.Gravity

-- Classe XSF par défaut selon le genre de l'arme.
ConversionXSF.ClasseParGenre = {
	Auto = "Rifle",
	Burst = "Pistol",
	Charge = "Sniper",
	Projectile = "Launcher",
	Melee = "Melee",
}

ConversionXSF.Classes = { "Rifle", "SMG", "Sniper", "Shotgun", "Pistol", "Melee", "Launcher" }

-- Masse (kg) par classe : règle le balancement et le temps de visée d'XSF.
local MASSE = { Rifle = 3.3, SMG = 2.6, Sniper = 4.4, Shotgun = 3.4, Pistol = 0.8, Melee = 0.5, Launcher = 2.8 }

local function arrondi(x: number): number
	return math.floor(x + 0.5)
end

local function intervalle(base: number, a: number, b: number): { number }
	return { math.floor(base * a * 100 + 0.5) / 100, math.floor(base * b * 100 + 0.5) / 100 }
end

export type OptionsXSF = {
	Classe: string?, -- classe XSF (Rifle, SMG, Sniper, Shotgun, Pistol, Melee, Launcher)
	Reserve: integer?, -- munitions de réserve (défaut : 6 chargeurs)
	VitesseBalle: number?, -- m/s (défaut : celle de la fiche, ou 880 m/s pour une balle)
	ModeleProjectile: string?, -- modèle XSF des projectiles (Assets.Projectiles), ex. "M320"
}

--[[
	convertir(fiche, options) -> fiche XSF.
	fiche : Config.Weapons.<Id> du jeu (ou une arme d'essai au même format).
]]
function ConversionXSF.convertir(fiche: { [string]: any }, options: OptionsXSF?): { [string]: any }
	local o = options or {}
	local genre = fiche.Kind or "Auto"
	local classe = o.Classe or ConversionXSF.ClasseParGenre[genre] or "Rifle"
	local tete = fiche.HeadMultiplier or 1.5

	if genre == "Melee" then
		local d = fiche.Damage or 50
		return {
			Class = "Melee",
			Kind = "Melee",
			Melee = { Range = fiche.Range or 6, Cooldown = fiche.Cooldown or 0.6, HitDelay = 0.15 },
			Damage = { Head = arrondi(d * tete), Torso = d, Limb = arrondi(d * 0.8) },
			Handling = { Mass = MASSE.Melee },
			Ammo = { Magazine = 0, Reserve = 0, Chamber = false },
		}
	end

	local cfg: { [string]: any } = { Class = classe }

	-- Tir
	local cadence = fiche.FireRate or 1 -- tirs par seconde
	local modes, rpm
	if genre == "Burst" then
		modes = { "Burst" }
		rpm = 60 / math.max(fiche.BurstInterval or 0.08, 0.02)
	elseif genre == "Charge" then
		modes = { "Bolt" }
		rpm = 60 / math.max(fiche.Cooldown or 1, 0.1)
	elseif genre == "Projectile" then
		modes = { "Semi" }
		rpm = cadence * 60
	else
		modes = { "Auto" }
		rpm = cadence * 60
	end
	local vitesse = o.VitesseBalle or (if fiche.Speed then fiche.Speed * ConversionXSF.MetresParStud else nil) or 880
	cfg.Fire = {
		RPM = arrondi(rpm),
		Modes = modes,
		MuzzleVelocity = math.floor(vitesse * 10 + 0.5) / 10,
		TracerEvery = if genre == "Auto" then 3 else 0,
		MaxRange = fiche.MaxRange,
	}

	-- Munitions : la Manivelle n'a pas de chargeur dans le jeu (bande de 100).
	local chargeur = fiche.Magazine or (if genre == "Charge" then 5 else 100)
	cfg.Ammo = { Magazine = chargeur, Reserve = o.Reserve or chargeur * 6, Chamber = false }

	-- Dégâts
	if genre == "Projectile" and fiche.SplashMax then
		-- Lance-pétards : obus explosif qui rebondit peu, mèche = durée de vie.
		cfg.Projectile = {
			Speed = cfg.Fire.MuzzleVelocity,
			Drop = math.floor(
				(fiche.Gravity or 0) * ConversionXSF.MetresParStud / ConversionXSF.GraviteXSF * 100 + 0.5
			) / 100,
			Life = fiche.Fuse or 4,
			Arm = 0,
			Radius = fiche.SplashRadius or 12,
			Damage = fiche.SplashMax,
			Impact = fiche.DirectDamage or fiche.SplashMax,
			Blast = "HE",
			Model = o.ModeleProjectile or "M320",
		}
	else
		local corps
		if genre == "Charge" then
			-- XSF ne charge pas le tir : on garde le milieu de la charge au corps
			-- et le maximum à la tête (le tir chargé reste un coup unique à la tête).
			corps = arrondi(((fiche.MinDamage or 50) + (fiche.MaxDamage or 150)) / 2)
			cfg.Damage = {
				Head = arrondi((fiche.MaxDamage or 150) * tete),
				Torso = corps,
				Limb = arrondi(corps * 0.75),
			}
		else
			corps = fiche.Damage or 20
			cfg.Damage = { Head = arrondi(corps * tete), Torso = corps, Limb = arrondi(corps * 0.85) }
		end
		if fiche.FalloffStart then
			cfg.Damage.FalloffStart = fiche.FalloffStart
			cfg.Damage.FalloffEnd = fiche.FalloffEnd or fiche.FalloffStart * 2
			cfg.Damage.MinMultiplier = fiche.FalloffMinMultiplier or 0.6
		end
	end

	-- Recul : nos degrés par tir (visuels) → plages XSF.
	local p = fiche.RecoilPitch or 0.5
	local y = fiche.RecoilYaw or 0.1
	cfg.Recoil = {
		Pitch = intervalle(p, 2.5, 3.5),
		Yaw = intervalle(y, -4, 4),
		Roll = intervalle(p, -2, 2),
		Back = math.floor((fiche.ViewmodelKick or 0.15) * 60 + 0.5) / 100,
		Shake = math.floor(math.clamp((fiche.RecoilShake or 1) * 100, 30, 300) + 0.5) / 100,
		Kick = math.floor(math.clamp((fiche.ViewmodelKick or 0.2) * 5, 0.3, 3) * 100 + 0.5) / 100,
		Climb = intervalle(p, 0.5, 0.8),
		ClimbYaw = intervalle(y, -1, 1),
	}

	-- Prise en main et visée
	cfg.Handling = {
		Mass = MASSE[classe] or 3,
		AimTime = fiche.AimTime or fiche.ScopeTime or 0.25,
		AimFov = fiche.AimFov or fiche.ScopeFov or 60,
	}
	if fiche.ReloadTime then
		-- XSF anime ses rechargements en ~2,4 s : on accélère ou ralentit pour tenir notre durée.
		cfg.Handling.ReloadSpeed = math.floor(math.clamp(2.4 / fiche.ReloadTime, 0.4, 2.5) * 100 + 0.5) / 100
	end
	return cfg
end

-- Classe XSF valide ?
function ConversionXSF.classeValide(classe: string): boolean
	return table.find(ConversionXSF.Classes, classe) ~= nil
end

return ConversionXSF
