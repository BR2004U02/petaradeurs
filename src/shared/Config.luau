--[[
	Config : toutes les valeurs de jeu au même endroit.
	On règle le TTK, les vitesses ou les règles du mode en changeant un chiffre ici,
	sans toucher au code. Les distances sont en studs (1 m du design doc ≈ 3 studs).
]]

local Config = {}

Config.StudsPerMeter = 3

----------------------------------------------------------------------
-- Équipes
----------------------------------------------------------------------
Config.Teams = {
	Rouge = {
		Name = "Fanfare Rouge",
		Color = Color3.fromRGB(226, 72, 52), -- rouge tomate
		Secondary = Color3.fromRGB(245, 232, 205), -- crème
	},
	Bleu = {
		Name = "Compagnie Bleue",
		Color = Color3.fromRGB(70, 160, 235), -- bleu ciel
		Secondary = Color3.fromRGB(232, 184, 60), -- jaune moutarde
	},
}

----------------------------------------------------------------------
-- Mouvement (classe à 100 %)
----------------------------------------------------------------------
Config.Movement = {
	WalkSpeed = 18,
	SprintSpeed = 26,
	SprintAutoDelay = 0.5, -- mobile : sprint auto après 0,5 s de course vers l'avant
	JumpHeight = 9,
	DoubleJumpHeight = 6,
	SlideDuration = 0.6,
	SlideMultiplier = 1.3,
	SlideCooldown = 0.6,
	SprintFireRecovery = 0.15, -- reprise du tir après un sprint
	TrampolineVelocity = 95,
}

----------------------------------------------------------------------
-- Armes
----------------------------------------------------------------------
Config.Weapons = {
	Rivets = {
		Name = "Fusil à rivets",
		Kind = "Auto",
		Damage = 20,
		HeadMultiplier = 1.5,
		FireRate = 10, -- tirs par seconde
		FalloffStart = 25 * 3, -- 25 m
		FalloffEnd = 50 * 3, -- 50 m
		FalloffMinMultiplier = 0.6, -- -40 % à 50 m
		MaxRange = 400,
		-- Pas de dispersion au premier tir : elle monte seulement en tir prolongé.
		SpreadFreeShots = 4,
		SpreadPerShot = 0.35, -- degrés
		SpreadMax = 2.5,
		SpreadResetTime = 0.25,
		RecoilPitch = 0.55, -- degrés, recul visuel et prévisible
		RecoilYaw = 0.12,
		RecoilReturnTime = 0.05, -- constante de retour (retour quasi complet en 0,15 s)
		ViewmodelKick = 0.18,
		Color = Color3.fromRGB(120, 100, 80),
	},
	Piston = {
		Name = "Canon à piston",
		Kind = "Charge",
		MinDamage = 50,
		MaxDamage = 150,
		HeadMultiplier = 2,
		Cooldown = 1.5,
		ChargeTime = 1.2,
		MaxRange = 1200,
		ChargeFov = 45, -- zoom pendant la charge
		RecoilPitch = 3.5,
		RecoilYaw = 0.4,
		RecoilReturnTime = 0.07,
		ViewmodelKick = 0.5,
		Color = Color3.fromRGB(90, 90, 110),
	},
	-- Objets de corps à corps comiques : 55 dégâts, un coup toutes les 0,6 s.
	Poele = {
		Name = "Poêle",
		Kind = "Melee",
		Damage = 55,
		HeadMultiplier = 1,
		Cooldown = 0.6,
		Range = 7,
		MaxRange = 7,
		Color = Color3.fromRGB(60, 60, 70),
	},
	Cle = {
		Name = "Clé à molette",
		Kind = "Melee",
		Damage = 55,
		HeadMultiplier = 1,
		Cooldown = 0.6,
		Range = 7,
		MaxRange = 7,
		Color = Color3.fromRGB(170, 170, 180),
	},
}

----------------------------------------------------------------------
-- Classes du prototype
----------------------------------------------------------------------
Config.Classes = {
	Bagarreur = {
		DisplayName = "Bagarreur",
		Role = "Assaut polyvalent",
		Health = 150,
		SpeedMultiplier = 1.0,
		Weapon = "Rivets",
		Ability = "Ruade",
		Melee = "Poele",
		Order = 1,
		-- Silhouette : carré et trapu
		Scale = { Height = 0.9, Width = 1.0, Depth = 1.0, Head = 1.0 },
	},
	Pistonneur = {
		DisplayName = "Pistonneur",
		Role = "Tireur d'élite",
		Health = 110,
		SpeedMultiplier = 1.05,
		Weapon = "Piston",
		Ability = "Perchoir",
		Melee = "Cle",
		Order = 2,
		-- Silhouette : grand et maigre
		Scale = { Height = 1.05, Width = 0.7, Depth = 0.75, Head = 0.95 },
	},
}
Config.DefaultClass = "Bagarreur"

----------------------------------------------------------------------
-- Capacités
----------------------------------------------------------------------
Config.Abilities = {
	Ruade = {
		Name = "Ruade",
		Cooldown = 8,
		Distance = 8 * 3, -- bond horizontal de 8 m
		Duration = 0.25,
		Lift = 18,
	},
	Perchoir = {
		Name = "Perchoir",
		Cooldown = 12,
		Range = 90,
		PullSpeed = 110,
		MaxPullTime = 1.5,
	},
}

----------------------------------------------------------------------
-- Combat et validation serveur
----------------------------------------------------------------------
Config.Combat = {
	HistoryLength = 1, -- secondes d'historique de positions
	LagCompensation = 0.25, -- on accepte un tir sur une position vieille de 250 ms max
	BodyTolerance = 3.2, -- studs entre le rayon et le corps (au serveur)
	HeadTolerance = 1.8,
	OriginTolerance = 14, -- distance max entre la tête du tireur et l'origine du tir
	FireRateTolerance = 1.2, -- marge de 20 % sur la cadence (gigue réseau)
	FireBurstAllowance = 3,
	SpawnProtection = 2,
	MaxRagdolls = 4,
	RagdollLifetime = 3,
	RagdollImpulse = 70,
	KillHeight = -12, -- tomber à l'eau = mort
	MobileAimAssistRadius = 0.8, -- rayon du spherecast sur mobile
	MobileAimAssistAngle = 5, -- degrés : aimantation si la cible est à moins de 5° du viseur
	MobileAimAssistRate = 10, -- degrés par seconde vers la cible, seulement en tirant
	MeleeTolerance = 3, -- studs de marge serveur sur la portée du corps à corps
	-- Vérification grossière de la vitesse (anti-triche simple) :
	MaxHorizontalSpeed = 120, -- studs/s, couvre sprint, glissade, Ruade, Perchoir, tyrolienne
	SpeedStrikesBeforeReset = 3, -- mesures consécutives trop rapides avant de ramener le joueur
}

----------------------------------------------------------------------
-- Tyrolienne
----------------------------------------------------------------------
Config.Zipline = {
	Speed = 50,
	GrabRadius = 4,
	Sag = 2, -- creux de la corde au milieu
	HangOffset = 4, -- le personnage pend sous la corde
	Cooldown = 1,
}

----------------------------------------------------------------------
-- Outils de playtest
----------------------------------------------------------------------
Config.Debug = {
	ShowTtkOnDummies = true, -- annonce le temps pour abattre un mannequin du stand de tir
	PerfOverlayKey = Enum.KeyCode.F3,
}

----------------------------------------------------------------------
-- Mode Prise de chantier
----------------------------------------------------------------------
Config.Match = {
	TeamSize = 4, -- 4 contre 4 pour le prototype (bots en complément)
	ScoreToWin = 300,
	Duration = 8 * 60,
	PointInterval = 2, -- 1 point toutes les 2 s par zone tenue
	ZoneRadius = 14,
	ZoneHeight = 12,
	CaptureTime = 6, -- zone neutre avec un joueur
	CaptureBonusPerPlayer = 0.75,
	CaptureMaxMultiplier = 2.5, -- atteint à 3 joueurs
	RespawnBase = 4,
	RespawnPerRecentDeath = 1,
	RespawnMax = 7,
	RecentDeathWindow = 20,
	LobbyCountdown = 10,
	ReplayCountdown = 5,
	EndScreenTime = 10,
	FillWithBots = true,
}

----------------------------------------------------------------------
-- Bots basiques
----------------------------------------------------------------------
Config.Bots = {
	ReactionTime = 0.4,
	ViewRange = 170,
	Accuracy = 0.4, -- chance de toucher à courte distance
	HeadshotChance = 0.1,
	BurstMin = 5,
	BurstMax = 10,
	BurstPause = 0.6,
	PistonChargeTime = 1.0,
	PistonAccuracy = 0.35,
	Names = {
		"Gégé la Clé",
		"Mamie Turbo",
		"Jojo Boulon",
		"Raoul Pétard",
		"Lulu Rivet",
		"Bébert Grue",
		"Nono Sardine",
		"Fifi Piston",
		"Tata Tornade",
		"Momo Moule",
	},
}

----------------------------------------------------------------------
-- Sons (sons intégrés au client Roblox, à remplacer par les nôtres)
----------------------------------------------------------------------
Config.Sounds = {
	Rivets = { Id = "rbxasset://sounds/paintball.wav", Volume = 0.55, Pitch = 1.1 },
	Piston = { Id = "rbxasset://sounds/swordlunge.wav", Volume = 0.9, Pitch = 0.6 },
	Hit = { Id = "rbxasset://sounds/clickfast.wav", Volume = 0.5, Pitch = 1.6 },
	Headshot = { Id = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.6, Pitch = 1.3 },
	Kill = { Id = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.8, Pitch = 0.8 },
	Jump = { Id = "rbxasset://sounds/action_jump.mp3", Volume = 0.5, Pitch = 1.4 },
	Boing = { Id = "rbxasset://sounds/action_jump.mp3", Volume = 0.6, Pitch = 2 },
	Ability = { Id = "rbxasset://sounds/swoosh.wav", Volume = 0.7, Pitch = 1 },
	Capture = { Id = "rbxasset://sounds/victory.wav", Volume = 0.6, Pitch = 1 },
	Splash = { Id = "rbxasset://sounds/impact_water.mp3", Volume = 0.8, Pitch = 1 },
	Swing = { Id = "rbxasset://sounds/swordslash.wav", Volume = 0.6, Pitch = 0.9 },
	Bonk = { Id = "rbxasset://sounds/collide.wav", Volume = 0.9, Pitch = 0.7 },
	Hurt = { Id = "rbxasset://sounds/uuhhh.mp3", Volume = 0.5, Pitch = 1.3 },
}

return Config
