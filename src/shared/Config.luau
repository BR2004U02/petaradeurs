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
		Cooldown = 1.5, -- réarmement de la culasse
		ChargeTime = 1.2, -- la charge monte seulement dans la lunette
		MaxRange = 1200,
		-- Lunette (clic droit) : zoom, balancement, tir à la hanche imprécis
		ScopeFov = 20,
		ScopeTime = 0.22,
		ScopeSensitivity = 0.35, -- souris ralentie dans la lunette
		ScopeSway = 0.45, -- balancement dans la lunette (moitié moins à pleine charge)
		ScopeSwayRate = 0.8,
		HipSpread = 5, -- dispersion sans lunette
		RecoilPitch = 7,
		RecoilYaw = 1.2,
		RecoilReturnTime = 0.18,
		RecoilShake = 2.5, -- secousse de la caméra au tir
		ViewmodelKick = 0.9,
		Color = Color3.fromRGB(90, 90, 110),
	},
	Manivelle = {
		Name = "Mitrailleuse à manivelle",
		Kind = "Auto",
		Damage = 12,
		HeadMultiplier = 1.5,
		FireRate = 15, -- cadence max une fois lancée
		SpinUpTime = 0.6, -- montée en cadence
		SpinUpStartRate = 6,
		FalloffStart = 20 * 3,
		FalloffEnd = 40 * 3,
		FalloffMinMultiplier = 0.6,
		MaxRange = 300,
		SpreadFreeShots = 6,
		SpreadPerShot = 0.15,
		SpreadMax = 3,
		SpreadResetTime = 0.3,
		RecoilPitch = 0.3,
		RecoilYaw = 0.2,
		RecoilReturnTime = 0.05,
		ViewmodelKick = 0.1,
		Color = Color3.fromRGB(110, 110, 100),
	},
	Bouchons = {
		Name = "Pistolet à bouchons double",
		Kind = "Burst",
		Damage = 20,
		HeadMultiplier = 1.5,
		BurstCount = 3,
		BurstInterval = 0.06,
		BurstsPerSecond = 3,
		FireRate = 9, -- 3 rafales de 3 : sert à la validation serveur
		FalloffStart = 10 * 3,
		FalloffEnd = 20 * 3,
		FalloffMinMultiplier = 0.5, -- -50 % au-delà de 10 m
		MaxRange = 250,
		SpreadFreeShots = 3,
		SpreadPerShot = 0.4,
		SpreadMax = 2,
		SpreadResetTime = 0.3,
		RecoilPitch = 0.6,
		RecoilYaw = 0.25,
		RecoilReturnTime = 0.05,
		ViewmodelKick = 0.15,
		Color = Color3.fromRGB(230, 120, 160),
	},
	Pansements = {
		Name = "Lance-pansements",
		Kind = "Projectile",
		Damage = 25,
		Heal = 30, -- soigne les alliés touchés
		FireRate = 3,
		Speed = 170,
		Gravity = 0,
		Radius = 0.6,
		Bounces = 0,
		MaxRange = 20 * 3,
		RecoilPitch = 0.5,
		RecoilYaw = 0.1,
		RecoilReturnTime = 0.05,
		ViewmodelKick = 0.15,
		Color = Color3.fromRGB(240, 240, 240),
		ProjectileColor = Color3.fromRGB(255, 225, 200),
	},
	Petards = {
		Name = "Lance-pétards",
		Kind = "Projectile",
		DirectDamage = 85,
		SplashMax = 60,
		SplashMin = 30,
		SplashRadius = 4 * 3,
		FireRate = 1.2,
		Magazine = 4,
		ReloadTime = 2.2, -- rechargement complet si on ne tire pas pendant ce temps, ou chargeur vide
		Speed = 95,
		Gravity = 45,
		Radius = 0.7,
		Bounces = 2,
		Bounciness = 0.55,
		Fuse = 1.6, -- explose au bout de 1,6 s même sans rien toucher
		MaxRange = 400,
		RecoilPitch = 2.5,
		RecoilYaw = 0.3,
		RecoilReturnTime = 0.08,
		ViewmodelKick = 0.4,
		Color = Color3.fromRGB(180, 60, 50),
		ProjectileColor = Color3.fromRGB(220, 40, 40),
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
	Baguette = {
		Name = "Baguette de pain",
		Kind = "Melee",
		Damage = 55,
		HeadMultiplier = 1,
		Cooldown = 0.6,
		Range = 7,
		MaxRange = 7,
		Color = Color3.fromRGB(215, 160, 80),
	},
}

----------------------------------------------------------------------
-- Classes du prototype
----------------------------------------------------------------------
Config.Classes = {
	Bagarreur = {
		UnlockLevel = 1,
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
		UnlockLevel = 1,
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
	GrosCalibre = {
		UnlockLevel = 10,
		DisplayName = "Gros Calibre",
		Role = "Soldat lourd, tient une zone",
		Health = 260,
		SpeedMultiplier = 0.8,
		Weapon = "Manivelle",
		Ability = "Barrique",
		Melee = "Poele",
		Order = 3,
		-- Silhouette : énorme, petite tête, ventre rond
		Scale = { Height = 1.05, Width = 1.0, Depth = 1.0, Head = 0.95 },
	},
	DocteurRustine = {
		UnlockLevel = 3,
		DisplayName = "Docteur Rustine",
		Role = "Soigneur",
		Health = 125,
		SpeedMultiplier = 1.0,
		Weapon = "Pansements",
		Ability = "PiqueNique",
		Melee = "Baguette",
		Order = 4,
		Scale = { Height = 1.0, Width = 0.85, Depth = 0.85, Head = 1.0 },
	},
	Boumboum = {
		UnlockLevel = 5,
		DisplayName = "Boumboum",
		Role = "Démolisseur, dégâts de zone",
		Health = 175,
		SpeedMultiplier = 0.9,
		Weapon = "Petards",
		Ability = "SautFusee",
		Melee = "Cle",
		Order = 5,
		-- Silhouette : tonneau sur pattes, mèche sur la tête
		Scale = { Height = 0.9, Width = 1.0, Depth = 1.0, Head = 1.0 },
	},
	Fouine = {
		UnlockLevel = 8,
		DisplayName = "Fouine",
		Role = "Flanqueur rapide",
		Health = 100,
		SpeedMultiplier = 1.25,
		Weapon = "Bouchons",
		Ability = "Furtif",
		Melee = "Baguette",
		Order = 6,
		-- Silhouette : petit, longue écharpe
		Scale = { Height = 0.9, Width = 0.75, Depth = 0.75, Head = 1.0 },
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
	Barrique = {
		Name = "Bouclier-barrique",
		Cooldown = 15,
		Lifetime = 6, -- le bouclier arrête les tirs pendant 6 s
		Size = Vector3.new(8, 7, 1.5),
		Distance = 5,
	},
	PiqueNique = {
		Name = "Pique-nique",
		Cooldown = 14,
		Lifetime = 6,
		Radius = 10,
		HealPerSecond = 25,
	},
	SautFusee = {
		Name = "Saut-fusée",
		Cooldown = 10,
		Lift = 85,
		Forward = 30,
		Radius = 14, -- projette les ennemis proches
		Damage = 20,
		Knockback = 70,
	},
	Furtif = {
		Name = "Glissade invisible",
		Cooldown = 12,
		Distance = 18,
		Duration = 0.35,
		Invisibility = 2, -- tirer met fin à l'invisibilité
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
-- Progression (XP, niveaux, Pièces)
----------------------------------------------------------------------
Config.Progression = {
	MaxLevel = 100, -- puis prestige
	LevelBaseXp = 250, -- niveau 2 en une partie (~300 XP)
	LevelStepXp = 60, -- niveau 10 en environ deux heures de jeu
	MaxClassLevel = 20,
	ClassLevelBaseXp = 400,
	ClassLevelStepXp = 100,
	Xp = {
		MatchComplete = 100,
		Win = 50,
		Kill = 10,
		HealPer100 = 5, -- assistance ou soin de 100 PV
		Capture = 15,
		Title = 25,
		FirstWinOfDay = 200,
	},
	Coins = {
		MatchComplete = 40,
		Win = 20,
		PerKill = 2,
		MaxFromKills = 20, -- 40 à 80 Pièces par partie
		PerLevelUp = 100,
	},
	MinMatchTimeForReward = 90, -- secondes jouées pour compter la partie
}

Config.Data = {
	StoreName = "PlayerData_v1",
	AutosaveInterval = 120,
	SessionLockTimeout = 600, -- un verrou plus vieux que 10 min est considéré comme abandonné
	LoadAttempts = 6,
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
	-- La touche du compteur FPS/ping (F3 par défaut) est dans Shared.Controls.
	-- Dans Roblox Studio seulement : profil de test au niveau max (toutes les classes,
	-- tutoriel passé, onglets ouverts), gardé en mémoire et jamais sauvegardé.
	-- La sauvegarde en ligne n'est ni lue ni touchée. Mettre false pour tester
	-- avec son vrai profil (ou le parcours d'un nouveau joueur).
	StudioMaxLevel = true,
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
	AfkTimeout = 60, -- secondes sans bouger ni tirer en partie : retour au port, un bot prend la place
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
	PistonBoum = { Id = "rbxasset://sounds/collide.wav", Volume = 0.8, Pitch = 0.6 },
	Culasse = { Id = "rbxasset://sounds/clickfast.wav", Volume = 0.8, Pitch = 0.55 },
	Lunette = { Id = "rbxasset://sounds/swoosh.wav", Volume = 0.35, Pitch = 2.2 },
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
	Explosion = { Id = "rbxasset://sounds/collide.wav", Volume = 1, Pitch = 0.45 },
	Heal = { Id = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.4, Pitch = 1.8 },
	Hurt = { Id = "rbxasset://sounds/uuhhh.mp3", Volume = 0.5, Pitch = 1.3 },
}

----------------------------------------------------------------------
-- Économie (jalon M4) : boutique, missions, passe, achats Robux
-- Règle du design doc : on vend du style et du confort, jamais de puissance,
-- et aucune caisse aléatoire payante.
----------------------------------------------------------------------
Config.Economy = {
	-- Prix par rareté. Une rareté sans prix en Pièces ne s'achète qu'en Sardines d'or.
	Prices = {
		Commun = { Coins = 250 },
		Rare = { Coins = 600 },
		Epique = { Coins = 1500, Sardines = 300 },
		Legendaire = { Sardines = 800 },
	},
	DailyOffers = 4, -- objets dans la boutique du jour (même boutique pour tous)
	FeaturedDiscount = 0.2, -- remise sur la Vedette de la semaine
	Missions = {
		DailyCount = 3,
		WeeklyCount = 3,
		DailyReward = { coins = 100, passXp = 300 },
		WeeklyReward = { coins = 400, passXp = 1500 },
		ClassReward = { coins = 300, classXp = 600 },
	},
	MaxReceipts = 200, -- reçus d'achat gardés pour ne jamais créditer deux fois
}

-- Saison et passe de combat. À mettre à jour à chaque saison.
Config.Season = {
	Id = "S1",
	Name = "Saison 1 : Marée haute",
	StartUnix = 1796601600, -- lundi 7 déc. 2026 00:00 UTC (date de test, à caler sur la sortie)
	Weeks = 8,
	Tiers = 50,
	TierXp = 1000, -- XP de passe par palier (l'XP de partie compte aussi pour le passe)
	PremiumSardines = 800,
}

-- Produits développeur (packs de Sardines d'or), créés le 12 déc. 2026 dans le Creator
-- Dashboard de l'expérience 10785392337. ProductId = 0 : le bouton affiche « Bientôt ».
Config.Products = {
	-- Robux : prix à donner au produit développeur dans le Creator Dashboard (choisis par BRU) ;
	-- le prix affiché en jeu vient de MarketplaceService, pas de ce champ.
	{ Key = "Sardines100", Name = "Boîte de sardines", Sardines = 100, Robux = 50, ProductId = 3743610625 },
	{ Key = "Sardines550", Name = "Caisse de sardines", Sardines = 550, Robux = 250, ProductId = 3743611072 },
	{ Key = "Sardines1200", Name = "Chalutier de sardines", Sardines = 1200, Robux = 500, ProductId = 3743612161 },
	{ Key = "Sardines2500", Name = "Banc de sardines", Sardines = 2500, Robux = 1000, ProductId = 3743612567 },
}

----------------------------------------------------------------------
-- Structures (objets du décor) : une fiche par valeur de l'attribut « Objet »
-- (Props). Réglables dans l'Atelier : destructible, PV, retour, taille voulue
-- du modèle 3D (studs), table de butin (à venir).
----------------------------------------------------------------------
Config.Structures = {
	Caisse = {
		Name = "Caisse",
		Map = "Commun",
		Destructible = true,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(8, 8, 8),
	},
	Tonneau = {
		Name = "Tonneau",
		Map = "Commun",
		Destructible = true,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(3, 4, 3),
	},
	Echelle = {
		Name = "Échelle",
		Map = "Commun",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(2, 16, 1),
	},
	Trampoline = {
		Name = "Trampoline",
		Map = "Commun",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(6, 1.5, 6),
	},
	Barriere = {
		Name = "Barrière",
		Map = "Commun",
		Destructible = true,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(40, 3.2, 0.5),
	},
	Reverbere = {
		Name = "Réverbère",
		Map = "Commun",
		Destructible = true,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(0.6, 10, 0.6),
	},
	ToilettesPortables = {
		Name = "Toilettes portables",
		Map = "Commun",
		Destructible = true,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(4, 8, 4),
	},
	Maison = {
		Name = "Maison",
		Map = "PortFrites",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(24, 14, 12),
	},
	Entrepot = {
		Name = "Entrepôt",
		Map = "PortFrites",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(24, 14, 12),
	},
	Immeuble = {
		Name = "Immeuble",
		Map = "PortFrites",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(24, 18, 26),
	},
	Cabane = {
		Name = "Cabane",
		Map = "PortFrites",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(12, 10, 10),
	},
	Kiosque = {
		Name = "Kiosque",
		Map = "PortFrites",
		Destructible = true,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(8, 8, 8),
	},
	Etal = {
		Name = "Étal du marché",
		Map = "PortFrites",
		Destructible = true,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(8, 6, 6),
	},
	Bateau = {
		Name = "Bateau",
		Map = "PortFrites",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(26, 6, 10),
	},
	CuveSardines = {
		Name = "Cuve à sardines",
		Map = "PortFrites",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(6, 10, 6),
	},
	Grue = {
		Name = "Grue de port",
		Map = "PortFrites",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(30, 30, 3),
	},
	Manege = {
		Name = "Manège",
		Map = "PortFrites",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(22, 15, 22),
	},
	ChambouleTout = {
		Name = "Chamboule-tout",
		Map = "PortFrites",
		Destructible = true,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(16, 10, 16),
	},
	GrandeRoueTombee = {
		Name = "Grande roue tombée",
		Map = "PortFrites",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(60, 40, 10),
	},
	Nacelle = {
		Name = "Nacelle",
		Map = "PortFrites",
		Destructible = true,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(4.5, 4.5, 4.5),
	},
	Bitte = {
		Name = "Bitte d'amarrage",
		Map = "PortFrites",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(2, 3, 2),
	},
	Hachoir = {
		Name = "Hachoir géant",
		Map = "Saucisserie",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(16, 13, 16),
	},
	Fumoir = {
		Name = "Fumoir",
		Map = "Saucisserie",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(14, 11, 16),
	},
	GrandePoele = {
		Name = "Grande poêle",
		Map = "Saucisserie",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(54, 3, 28),
	},
	SaucisseGeante = {
		Name = "Saucisse géante",
		Map = "Saucisserie",
		Destructible = true,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(3, 3, 16),
	},
	TapisRoulant = {
		Name = "Tapis roulant",
		Map = "Saucisserie",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(30, 2, 6),
	},
	MachineSaucisses = {
		Name = "Machine à saucisses",
		Map = "Saucisserie",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(10, 17, 8),
	},
	Bac = {
		Name = "Bac à viande",
		Map = "Saucisserie",
		Destructible = true,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(10, 5, 10),
	},
	Armoire = {
		Name = "Armoire électrique",
		Map = "Saucisserie",
		Destructible = true,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(4, 8, 10),
	},
	Stock = {
		Name = "Stock",
		Map = "Saucisserie",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(20, 8, 12),
	},
	Ketchup = {
		Name = "Bouteille de ketchup",
		Map = "Saucisserie",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(5, 12, 5),
	},
	Moutarde = {
		Name = "Bouteille de moutarde",
		Map = "Saucisserie",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(5, 12, 5),
	},
	PasserelleUsine = {
		Name = "Passerelle d'usine",
		Map = "Saucisserie",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(60, 4, 8),
	},
	Chapiteau = {
		Name = "Chapiteau",
		Map = "Foire",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(36, 22, 36),
	},
	TrainFantome = {
		Name = "Train fantôme",
		Map = "Foire",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(36, 22, 36),
	},
	PisteAutos = {
		Name = "Piste d'autos tamponneuses",
		Map = "Foire",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(40, 14, 34),
	},
	AutoTamponneuse = {
		Name = "Auto tamponneuse",
		Map = "Foire",
		Destructible = true,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(5.6, 8, 7.6),
	},
	StandChambouleTout = {
		Name = "Stand de chamboule-tout",
		Map = "Foire",
		Destructible = true,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(12, 10, 6),
	},
	StandConfiserie = {
		Name = "Stand de confiserie",
		Map = "Foire",
		Destructible = true,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(12, 10, 6),
	},
	StandFlechettes = {
		Name = "Stand de fléchettes",
		Map = "Foire",
		Destructible = true,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(12, 10, 6),
	},
	StandPecheAuxCanards = {
		Name = "Pêche aux canards",
		Map = "Foire",
		Destructible = true,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(12, 10, 6),
	},
	Guichet = {
		Name = "Guichet",
		Map = "Foire",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(8, 8, 6),
	},
	MontagnesRusses = {
		Name = "Montagnes russes",
		Map = "Foire",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(56, 12, 8),
	},
	Wagonnet = {
		Name = "Wagonnet",
		Map = "Foire",
		Destructible = true,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(6, 4, 8),
	},
	BarbeAPapa = {
		Name = "Barbe à papa",
		Map = "Foire",
		Destructible = true,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(2, 8, 2),
	},
	Roulotte = {
		Name = "Roulotte",
		Map = "Foire",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(20, 12, 10),
	},
	TourToboggan = {
		Name = "Tour toboggan",
		Map = "Foire",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(10, 40, 10),
	},
	GrandeRoue = {
		Name = "Grande roue debout",
		Map = "Foire",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(60, 70, 10),
	},
	Palissade = {
		Name = "Palissade",
		Map = "Foire",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(16, 8, 1),
	},
	GrandPanneau = {
		Name = "Grand Panneau JOUER",
		Map = "Lobby",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(18, 19, 1),
	},
	StandTir = {
		Name = "Stand de tir",
		Map = "Lobby",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(2, 12, 46),
	},
	Mannequin = {
		Name = "Mannequin d'entraînement",
		Map = "Lobby",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(2.5, 6, 1.5),
	},
	Plongeoir = {
		Name = "Plongeoir",
		Map = "Lobby",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(4, 1, 14),
	},
	Contremaitre = {
		Name = "Contremaître",
		Map = "Lobby",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(2.6, 6, 1.4),
	},
	SocleMascotte = {
		Name = "Socle de mascotte",
		Map = "Lobby",
		Destructible = false,
		Health = 100,
		RespawnTime = 60,
		Size = Vector3.new(6, 4, 6),
	},
}

----------------------------------------------------------------------
-- Places et matchmaking (jalon M5)
-- Tant que les PlaceId valent 0 (ou dans Studio), tout se passe sur un seul
-- serveur : lobby et partie au même endroit, comme dans le prototype.
----------------------------------------------------------------------
Config.Places = {
	Lobby = 83963343925437, -- PlaceId de la place de départ (la Place du Port)
	Match = 90392099647365, -- PlaceId de la place « Partie » (serveurs réservés)
	-- PlaceId du lieu privé « Atelier » (admin). 0 tant qu'il n'est pas créé : le lieu
	-- est aussi reconnu à l'attribut Atelier du Workspace (build atelier.project.json).
	Atelier = 125464726913928,
}

----------------------------------------------------------------------
-- L'Atelier (plateforme admin) et la banque de contenu
----------------------------------------------------------------------
Config.Atelier = {
	-- UserId Roblox des Propriétaires écrits en dur (en plus du créateur de l'expérience).
	Owners = {},
	StoreName = "Contenu_v1", -- DataStore de la banque de contenu
	Topic = "ContenuPublie", -- MessagingService : « nouvelle version publiée »
	MaxVersions = 200, -- versions gardées pour le retour arrière
	WritesPerMinute = 30, -- écritures par minute et par admin
	CheckInterval = 600, -- relecture de secours de la version publiée (s)
	ChangeWarn = 0.5, -- alerte si un chiffre change de plus de 50 %
	MinTtk = 0.4, -- alerte si le temps pour abattre passe sous 0,4 s…
	TtkHealth = 150, -- … sur une cible de 150 PV
}

Config.Matchmaking = {
	MaxPlayers = 8, -- humains par partie, = 2 x Match.TeamSize (les bots complètent)
	MaxPartySize = 4, -- passera à 6 avec le 6 contre 6 (un groupe tient toujours dans une équipe)
	MinWait = 45, -- secondes avant de lancer une partie incomplète avec des bots (design doc)
	PollInterval = 2,
	QueueTtl = 60, -- une entrée de file non rafraîchie disparaît
	AssignmentTtl = 60,
	OpenMatchTtl = 15,
	BackfillMinTimeLeft = 90, -- on ne remplit plus une partie qui finit bientôt
	PrivateCodeTtl = 2 * 3600,
	PrivateCodeLength = 6,
	InviteTtl = 60,
}

----------------------------------------------------------------------
-- La Bétonnière (jalon M6)
----------------------------------------------------------------------
Config.Payload = {
	RoundDuration = 5 * 60,
	Speed = 2.2, -- studs/s avec un seul pousseur (~2 min 30 pour tout le chemin sans opposition)
	ExtraPusherBonus = 0.35, -- +35 % par pousseur en plus, jusqu'à 3
	Radius = 12, -- distance pour pousser ou bloquer
	RollbackDelay = 10, -- laissée seule plus de 10 s, elle recule…
	RollbackSpeed = 1.5,
	Checkpoints = { 1 / 3, 2 / 3 }, -- …mais jamais avant le dernier point de passage
}

----------------------------------------------------------------------
-- Social (jalon M7) : messages rapides, ping, signalements, bonus entre amis
----------------------------------------------------------------------
-- Mode économie automatique (petits téléphones) : mesure des FPS après l'arrivée en jeu.
Config.Performance = {
	WarmupSeconds = 20,
	SampleSeconds = 15,
	AutoLowFps = 35, -- objectif du design doc : 30 FPS sur un Android 3 Go
}

Config.Social = {
	-- T puis 1 à 6 (ou bouton 💬) : messages prédéfinis, envoyés à son équipe
	QuickChat = { "Besoin de soin !", "Suivez-moi !", "Zone A !", "Zone B !", "Zone C !", "Bien joué !" },
	QuickChatCooldown = 1.5,
	PingCooldown = 2, -- G : marque l'endroit visé pour son équipe
	PingDuration = 4,
	PingMaxDistance = 600,
	FriendXpBonus = 0.1, -- +10 % d'XP en fin de partie si un ami Roblox joue sur le serveur
	ReportStore = "Reports_v1",
	ReportCooldown = 60,
	ReportReasons = { "Triche", "Insultes", "Antijeu", "Autre" },
}

----------------------------------------------------------------------
-- Accueil des nouveaux joueurs (jalon M7)
----------------------------------------------------------------------
Config.Onboarding = {
	-- Parties jouées avant qu'un onglet du menu s'allume (le Casier dès la première).
	TabUnlocks = { Casier = 1, Missions = 2, Boutique = 3, Passe = 4, Groupe = 0, Reglages = 0 },
}

return Config
