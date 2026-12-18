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
	SprintFireRecovery = 0.15, -- reprise du tir après un sprint
	TrampolineVelocity = 110, -- ~31 studs : atteint les toits et passerelles hautes
	-- Physique de déplacement (bibliothèque bibliotheques/Mouvement). Les vitesses
	-- sont multipliées par le SpeedMultiplier de la classe.
	GroundAccel = 12, -- on atteint sa vitesse en ~0,1 s
	GroundFriction = 8, -- on s'arrête en ~0,15 s
	StopSpeed = 6, -- studs/s
	OverspeedFriction = 2.5, -- l'élan d'une glissade fond en ~1 s au lieu de tomber d'un coup
	AirAccel = 8,
	AirControl = 8, -- studs/s qu'on peut ajouter dans une direction en l'air
	JumpBuffer = 0.12, -- appui mémorisé juste avant de toucher le sol (s)
	CoyoteTime = 0.1, -- saut encore permis après avoir quitté un rebord (s)
	LandingGrace = 0.12, -- pas de friction juste après l'atterrissage : sauts enchaînés (s)
	MaxSpeed = 45, -- plafond horizontal (studs/s), sous Combat.MaxHorizontalSpeed
	-- Glissade (seulement pour les classes qui ont Slide = true)
	SlideEntrySpeed = 34, -- studs/s au départ (~130 % du sprint)
	SlideMinSpeed = 14, -- il faut au moins courir
	SlideDeceleration = 14, -- studs/s perdus chaque seconde
	SlideEndSpeed = 18,
	SlideDuration = 1.0, -- s au plus
	SlideCooldown = 0.5,
	SlideJumpMultiplier = 1.15, -- saut pendant la glissade : vitesse gardée × 1,15 dans les airs
	SlideSteer = 60, -- degrés par seconde
	-- Caméra
	CameraTiltSlide = 6, -- degrés de roulis en glissade
	CameraTiltStrafe = 2, -- degrés de roulis en pas chassé
	FovBonusMax = 8, -- degrés de champ de vision en plus à la vitesse max
	CameraSmoothing = 10,
}

----------------------------------------------------------------------
-- Bras à la première personne (Weapon.luau). Distances en studs, dans le
-- repère de l'arme vue à l'écran (x à droite, y en haut, z vers l'arrière).
----------------------------------------------------------------------
Config.Viewmodel = {
	ArmScale = 0.75, -- bras de l'avatar à l'écran (1 = taille du personnage)
	ArmBend = 0.85, -- distance main → épaule au repos, en part de la longueur du bras (coude plié)
	RightShoulder = Vector3.new(0.9, -1.4, 0.3), -- épaule droite « anatomique », sous la caméra
	LeftShoulder = Vector3.new(-0.9, -1.4, 0.3), -- (bras gauche posé par l'épaule : plus utilisé, voir LeftElbow)
	-- Bras gauche (main d'appui) : avant-bras seul, qui file de la main vers ce
	-- point sous le bord de l'écran ; le haut du bras n'est jamais affiché.
	LeftElbow = Vector3.new(-0.5, -2.6, -1.4),
	ArmThickness = 0.65, -- épaisseur des bras à l'écran (1 = celle de l'avatar) : plus fins, moins de « blocs »
	ElbowOut = 0.6, -- le coude part vers l'extérieur (0) ou vers le bas seulement
}

-- Prise en main des armes importées, arme par arme (référence : document
-- « Armes : taille, prise en main et animations », lien dans le README).
-- Repère de l'arme : origine en haut de la poignée, canon vers -Z, Y vers le
-- haut, X vers la droite ; mains en studs du modèle d'origine (avant Scale).
-- Anchor : position de la poignée à l'écran (repère de la caméra).
-- LeftHand absent : arme tenue à une main.
Config.WeaponHolds = {
	Rivets = {
		Scale = 0.936,
		Anchor = Vector3.new(1.05, -1.05, -2.3),
		Rotation = Vector3.new(0, 7, 0), -- degrés : canon tourné vers la gauche, on voit le flanc
		RightHand = Vector3.new(0, -0.35, 0.12), -- poignée
		LeftHand = Vector3.new(0, 0.2, -1.75), -- sous le garde-main, devant le chargeur
		ReloadHand = Vector3.new(0, -0.85, -1.2), -- bas du chargeur
	},
	Piston = {
		Scale = 0.84,
		Anchor = Vector3.new(0.95, -0.95, -2.3),
		Rotation = Vector3.new(0, 5, 0), -- degrés : canon tourné vers la gauche, on voit le flanc
		RightHand = Vector3.new(0, -0.3, 0.25), -- poignée pistolet
		LeftHand = Vector3.new(0, 0.05, -1.5), -- sous le fût, derrière le piston
	},
	Manivelle = {
		Scale = 1.25, -- +60 % (voir le document)
		Anchor = Vector3.new(1.2, -1.55, -3.3),
		Rotation = Vector3.new(0, 8, 0), -- degrés : canon tourné vers la gauche, on voit le flanc
		RightHand = Vector3.new(0, 0.15, 0.7), -- arrière du corps, près de la manivelle
		LeftHand = Vector3.new(-0.8, -0.05, -0.9), -- flanc gauche, sous les canons
	},
	Pansements = {
		Scale = 0.936,
		Anchor = Vector3.new(1.0, -1.0, -2.2),
		Rotation = Vector3.new(0, 7, 0), -- degrés : canon tourné vers la gauche, on voit le flanc
		RightHand = Vector3.new(0, -0.4, 0.22),
		LeftHand = Vector3.new(0, -0.15, -1.35), -- sous l'avant du canon
	},
	Petards = {
		Scale = 1.47, -- +70 %
		Anchor = Vector3.new(1.4, -1.8, -3.1),
		Rotation = Vector3.new(0, 4, 0), -- degrés : canon tourné vers la gauche, on voit le flanc
		RightHand = Vector3.new(0, -0.4, 0.2), -- poignée arrière
		LeftHand = Vector3.new(0, -0.5, -2.3), -- poignée avant verticale
	},
	-- Fusil et pistolet : gabarits animés repris du modèle « FPS System » de
	-- Roblox (Assets.Rigs) : position de l'arme et des mains, animations de tir
	-- et de rechargement. Anchor = place du gabarit devant la caméra (celle du
	-- modèle) ; RigOffset = poignée de notre arme dans le repère de son corps.
	Fusil = {
		Rig = "Fusil",
		Scale = 1.0,
		Anchor = Vector3.new(0.9, -1.3, -1.3),
		RigOffset = Vector3.new(0, 0.06, 0.36), -- canon à la hauteur de celui du modèle, chargeur au-dessus du sien
		RightHand = Vector3.new(0, -0.25, 0.1), -- (prise posée par les animations du gabarit)
		LeftHand = Vector3.new(0, -0.2, -1.6),
		Sight = Vector3.new(0, 0.43, 0.15), -- ligne de mire : œilleton arrière → guidon
		AimDistance = 0.55,
	},
	Bouchons = {
		Rig = "Pistolet",
		RigOffset = Vector3.new(0, 0, 0.58), -- poignée sur le chargeur du pistolet du modèle
		Scale = 0.936,
		Anchor = Vector3.new(0.9, -1.3, -1.3),
		Rotation = Vector3.new(0, 6, 0), -- degrés : canon tourné vers la gauche, on voit le flanc
		RightHand = Vector3.new(0, -0.35, 0.2), -- pistolet : une seule main
	},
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
		Magazine = 30, -- rivets par chargeur
		ReloadTime = 1.6, -- chargeur vide, ou rien tiré pendant ce temps
		Animation = { MagazineDrop = 1.2, ReloadTilt = 25 },
		Color = Color3.fromRGB(120, 100, 80),
	},
	-- Fusil d'assaut d'essai (modèle AR15 de BRU, sans lunette) : culasse qui
	-- recule à chaque tir, douille éjectée par la fenêtre, rechargement complet.
	Fusil = {
		Name = "Fusil d'assaut",
		Kind = "Auto",
		Damage = 20,
		HeadMultiplier = 1.5,
		FireRate = 10,
		FalloffStart = 25 * 3,
		FalloffEnd = 50 * 3,
		FalloffMinMultiplier = 0.6,
		MaxRange = 400,
		SpreadFreeShots = 4,
		SpreadPerShot = 0.35,
		SpreadMax = 2.5,
		SpreadResetTime = 0.25,
		RecoilPitch = 0.55,
		RecoilYaw = 0.12,
		RecoilReturnTime = 0.05,
		ViewmodelKick = 0.18,
		Magazine = 30,
		ReloadTime = 2.0, -- un peu plus long : on manœuvre la culasse à la fin
		-- Visée par la mire (clic droit) : l'œil vient derrière l'œilleton.
		Aim = true,
		AimFov = 55,
		AimTime = 0.16,
		AimSensitivity = 0.7,
		AimSpread = 0.35, -- dispersion × 0,35 en visant
		AimRecoil = 0.7,
		Animation = {
			MagazineDrop = 1.1,
			ReloadTilt = 22,
			BoltKick = 0.3, -- recul de la culasse à chaque tir (studs)
			BoltPull = 0.45, -- course de la culasse tirée à la fin du rechargement
			EjectPort = Vector3.new(-0.17, 0.26, -0.05), -- fenêtre d'éjection, côté gauche (repère de l'arme)
		},
		Color = Color3.fromRGB(60, 62, 68),
		-- Armurerie : deux skins, AR15 (par défaut) et Cubique, tous deux à colorier.
		-- Assets.Armes.Fusil.Commun n'est pas un modèle Meshy (c'est l'AR15, gardé
		-- pour le lieu d'essai FPS) : pas de skin Meshy IA.
		DefaultSkin = "AR15",
		NoMeshy = true,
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
		Animation = { PartKick = 0.5 },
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
		Animation = { SpinSpeed = 1080, CrankSpeed = 540 },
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
		Magazine = 12, -- 4 rafales
		ReloadTime = 1.4,
		Animation = { PartKick = 0.35, ReloadTilt = 20 },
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
		Magazine = 8,
		ReloadTime = 1.5,
		Animation = { ReloadTilt = 20 },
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
		Animation = { SpinPerShot = 90, ReloadTilt = 30 },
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
-- Raretés des armes : une arme a 5 niveaux d'amélioration, chaque niveau a
-- son modèle 3D (ReplicatedStorage.Assets.Armes.<Arme>.<Rareté>) et ses effets.
-- Les effets restent visuels : aucun avantage de visée.
----------------------------------------------------------------------
Config.WeaponRarities = {
	Commun = {
		Name = "Commune",
		Order = 1,
		DamageBonus = 0, -- dégâts en plus de l'arme de classe à ce niveau
		Color = Color3.fromRGB(170, 180, 190),
		FlashColor = Color3.fromRGB(255, 220, 90),
		FlashSize = 1,
	},
	PeuCommun = {
		Name = "Peu commune",
		Order = 2,
		DamageBonus = 0.04, -- dégâts en plus de l'arme de classe à ce niveau
		Color = Color3.fromRGB(80, 190, 90),
		FlashColor = Color3.fromRGB(255, 220, 90),
		FlashSize = 1,
	},
	Rare = {
		Name = "Rare",
		Order = 3,
		DamageBonus = 0.08, -- dégâts en plus de l'arme de classe à ce niveau
		Color = Color3.fromRGB(70, 150, 255),
		FlashColor = Color3.fromRGB(255, 230, 120),
		FlashSize = 1.1,
	},
	Epique = {
		Name = "Épique",
		Order = 4,
		DamageBonus = 0.12, -- dégâts en plus de l'arme de classe à ce niveau
		Color = Color3.fromRGB(180, 90, 240),
		FlashColor = Color3.fromRGB(120, 230, 255),
		FlashSize = 1.25,
	},
	Legendaire = {
		Name = "Légendaire",
		Order = 5,
		DamageBonus = 0.16, -- dégâts en plus de l'arme de classe à ce niveau
		Color = Color3.fromRGB(255, 170, 30),
		FlashColor = Color3.fromRGB(255, 90, 220),
		FlashSize = 1.4,
		TracerColor = Color3.fromRGB(110, 240, 255),
	},
}
Config.DefaultWeaponRarity = "Commun"

-- Arbres de récompenses : un pour le niveau de compte (repart à zéro à chaque prestige)
-- et un par classe (niveaux de classe 2 à 20). Une récompense par niveau listé, donnée
-- toute seule en arrivant au niveau (rattrapage compris). plans = plans de l'arme de la
-- classe (compte : la classe jouée au moment du gain ; arme déjà Légendaire : 150 Pièces
-- par plan à la place). Coffres : à ajouter quand ils existeront.
local function accountTree()
	local tree = {}
	for level = 2, 100 do
		local reward
		if level % 25 == 0 then
			reward = { plans = 1, coins = 300, sardines = 50 }
		elseif level % 5 == 0 then
			reward = { plans = 1, coins = 200 }
		elseif level % 2 == 0 then
			reward = { coins = 100 }
		end
		-- Coffres : un Coffre tous les 10 niveaux, un Coffre aux trésors aux niveaux 50 et 100.
		if level % 50 == 0 then
			reward.chests = { Tresor = 1 }
		elseif level % 10 == 0 then
			reward.chests = { Coffre = 1 }
		end
		if reward then
			table.insert(tree, { Level = level, Reward = reward })
		end
	end
	return tree
end
Config.RewardTrees = {
	Compte = accountTree(),
	Classe = {
		{ Level = 2, Reward = { coins = 150 } },
		{ Level = 4, Reward = { plans = 1 } },
		{ Level = 5, Reward = { chests = { Coffre = 1 } } },
		{ Level = 6, Reward = { coins = 250 } },
		{ Level = 8, Reward = { plans = 1 } },
		{ Level = 10, Reward = { plans = 1, sardines = 50, chests = { Tresor = 1 } } },
		{ Level = 12, Reward = { coins = 400 } },
		{ Level = 14, Reward = { plans = 1 } },
		{ Level = 15, Reward = { chests = { Coffre = 1 } } },
		{ Level = 16, Reward = { coins = 600 } },
		{ Level = 18, Reward = { plans = 1 } },
		{ Level = 20, Reward = { plans = 2, sardines = 100, chests = { Royal = 1 } } },
	},
	MaxedPlanCoins = 150, -- Pièces données à la place d'un plan pour une arme déjà Légendaire
}

-- Coffres (4 niveaux, façon Clash Royale). Gagnés à la victoire (WinDrop : un seul tirage,
-- chances exclusives) ou achetés en Sardines d'or (sauf le Petit coffre, sans prix). Achat aléatoire payant : TOUTES les
-- chances sont affichées avant l'achat (règle Roblox) et l'achat est refusé aux comptes
-- pour qui PolicyService interdit les objets aléatoires payants (ils peuvent les gagner).
-- Contenu : Drops tirages dans Loot (poids). Kind : "coins" (Min-Max), "passXp", "plans"
-- (arme de la classe jouée ; Pièces si elle est Légendaire), "item" (cosmétique de boutique
-- pas encore possédé de cette rareté ; Pièces s'il n'y en a plus), "sardines".
-- stylua: ignore start
Config.Chests = {
	Order = { "Petit", "Coffre", "Tresor", "Royal" },
	MaxStock = 20, -- coffres de chaque sorte gardés au plus (au-delà : ouverts tout de suite)
	WinDrop = { Petit = 0.5, Coffre = 0.25, Tresor = 0.05, Royal = 0.001 },
	-- 18 déc. (BRU, phase d'essai) : chaque coffre donne seulement des Pièces (1, 10, 100, 1 000)
	-- et se prend GRATUITEMENT en boutique (Sardines = 0) ; il va dans l'Inventaire du menu.
	-- Contenu prévu ensuite (rapport) : Pièces, XP de passe, plans, cosmétique, Sardines ;
	-- prix prévus 100 / 250 / 600 Sardines, le Petit coffre ne se vend pas (Sardines = nil).
	-- Image : ID de l'image 2D (« rbxassetid://… ») une fois importée dans Roblox (images dans
	-- art/coffres, rendues par tools/coffres_images.py) ; vide = aperçu 3D à la place.
	-- Rarity : couleur et effets de l'ouverture (rayons, étincelles, bandeau).
	Types = {
		Petit = { Name = "Petit coffre", Rarity = "Commun", Image = "", ImageOuvert = "", Sardines = 0, Drops = 1, Color = Color3.fromRGB(190, 140, 90), Loot = {
			{ Kind = "coins", Min = 1, Max = 1, Weight = 1 },
		} },
		Coffre = { Name = "Coffre", Rarity = "Rare", Image = "", ImageOuvert = "", Sardines = 0, Drops = 1, Color = Color3.fromRGB(70, 150, 255), Loot = {
			{ Kind = "coins", Min = 10, Max = 10, Weight = 1 },
		} },
		Tresor = { Name = "Coffre aux trésors", Rarity = "Epique", Image = "", ImageOuvert = "", Sardines = 0, Drops = 1, Color = Color3.fromRGB(180, 90, 240), Loot = {
			{ Kind = "coins", Min = 100, Max = 100, Weight = 1 },
		} },
		Royal = { Name = "Trésor royal", Rarity = "Legendaire", Image = "", ImageOuvert = "", Sardines = 0, Drops = 1, Color = Color3.fromRGB(255, 170, 30), Loot = {
			{ Kind = "coins", Min = 1000, Max = 1000, Weight = 1 },
		} },
	},
}
-- stylua: ignore end

-- Arsenal : chaque arme de classe monte de Commune (niveau 1) à Légendaire (niveau 5).
-- Passer au niveau suivant coûte PlansPerLevel plans du niveau actuel et des Pièces.
-- Les plans se gagnent (petite chance à chaque victoire, plus tard arbres et coffres)
-- ou s'achètent un par un en Sardines d'or (achat direct, rien d'aléatoire).
-- Écart de puissance plafonné : DamageBonus de Config.WeaponRarities (16 % au plus).
-- Rythme visé : arme principale Légendaire en 6 à 8 semaines pour un joueur gratuit (~1 h/jour).
Config.Arsenal = {
	PlansPerLevel = 3,
	UpgradeCoins = { 400, 1200, 3000, 7000 }, -- Pièces pour passer du niveau i au niveau i + 1
	PlanSardines = { 40, 80, 160, 300 }, -- prix d'un plan du niveau i en Sardines d'or
	WinPlanChance = 0.1, -- chance de gagner un plan de son arme à chaque victoire comptée
}

----------------------------------------------------------------------
-- Skins des armes (onglet Armurerie du menu) : l'allure du modèle 3D, sans
-- aucun effet sur le tir. Source :
-- - « Pieces » : le modèle en blocs Roblox (WeaponModels), toujours disponible ;
-- - « Meshy » : les modèles Meshy par rareté (Assets.Armes.<Arme>.<Rareté>) ;
-- - « Modele » : un modèle importé unique, Assets.Armes.<Arme>.<Model>.
-- Weapon (facultatif) : réservé à une seule arme. Un skin « Modele » n'est proposé
-- qu'aux armes qui ont ce modèle (AR15 : Rivets et Fusil). Skin par défaut d'une
-- arme : son champ DefaultSkin, sinon DefaultWeaponSkin, sinon Cubique.
----------------------------------------------------------------------
Config.WeaponSkins = {
	Cubique = {
		Name = "Cubique",
		Order = 1,
		Source = "Pieces",
		Description = "Le modèle de base en blocs, simple et lisible de loin.",
	},
	Meshy = {
		Name = "Meshy IA",
		Order = 2,
		Source = "Meshy",
		Description = "Le modèle détaillé généré par IA, qui change avec la rareté de l'arme.",
	},
	AR15 = {
		Name = "AR15",
		Order = 3,
		Source = "Modele",
		Model = "AR15",
		Description = "Fusil d'assaut en pièces séparées : culasse qui recule, chargeur amovible.",
	},
}
Config.DefaultWeaponSkin = "Meshy"

-- Peinture du Casier sur les modèles importés : les blocs (skin Cubique) ont leur
-- pièce « Peinture », mais un modèle importé (AR15…) n'en a pas. Cette table dit
-- quelles pièces (Materiau) prennent la peinture choisie au Casier. Clé :
-- « <Arme>_<Skin> » (ex. Rivets_AR15), sinon « <Arme> » pour tous ses skins importés.
-- Sans peinture équipée, ces pièces gardent leur couleur d'origine (pas celle de l'équipe).
-- Parts : matériaux séparés par des virgules (Schema.Materials).
Config.WeaponPaints = {
	Rivets_AR15 = { Parts = "Polymere, Corps" }, -- crosse, poignée, garde-main et boîtier
	Fusil_AR15 = { Parts = "Polymere, Corps" }, -- le Fusil d'assaut du Bagarreur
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
		Weapon = "Fusil", -- essai : fusil AR15 (avant : "Rivets")
		Ability = "Ruade",
		Melee = "Poele",
		Slide = true, -- glissade et saut glissé : propres au Bagarreur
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
		MultiKill = 5, -- par élimination en plus dans une série rapide (Config.Highlights)
		Streak = 10, -- à chaque palier de série annoncé
		Revenge = 10, -- éliminer celui qui vient de nous éliminer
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
	-- Dans Roblox Studio seulement, profil de test du joueur (StudioProfile) :
	-- - "Complet" : niveau max, tout débloqué (classes, cosmétiques, passe, monnaies),
	--   gardé en mémoire et jamais sauvegardé ; la sauvegarde en ligne n'est pas touchée ;
	-- - "Nouveau" : parcours d'un vrai nouveau joueur (niveau 1, 0 Pièce, tutoriel) dans une
	--   sauvegarde à part, gardée d'une session Studio à l'autre (accès aux API requis) ;
	-- - "NouveauZero" : comme "Nouveau", mais on efface cette sauvegarde à part et on repart de zéro ;
	-- - "Reel" : sa vraie sauvegarde.
	-- Sans toucher au code : attribut « ProfilTest » (texte) sur Workspace, qui remplace ce réglage.
	StudioProfile = "Nouveau",
	-- Ce que contient en plus ce profil de test (Studio seulement, jamais sauvegardé) :
	-- tous les cosmétiques, toutes les classes au niveau de classe max, le passe premium
	-- complet, et de quoi tout acheter. Au niveau max, la partie suivante fait passer
	-- un prestige (pour le tester) ; StudioPrestige fixe le prestige de départ.
	StudioCoins = 100000,
	StudioSardines = 100000,
	StudioPrestige = 1,
}

----------------------------------------------------------------------
-- Mode Prise de chantier
----------------------------------------------------------------------
-- Moments forts (étape 1 du rapport attractivité) : annonces et XP en bonus à chaque élimination.
Config.Highlights = {
	MultiKillWindow = 4, -- secondes entre deux éliminations pour une double, triple…
	Streaks = { 3, 5, 8, 12 }, -- séries annoncées (éliminations sans mourir)
	PodiumSize = 3, -- personnages de l'équipe gagnante sur le podium de fin
}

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
	Fusil = { Id = "rbxasset://sounds/paintball.wav", Volume = 0.6, Pitch = 0.9 },
	-- Sons des animations des gabarits (modèle « FPS System » de Roblox), joués
	-- par leurs marqueurs : <Gabarit>_<nom>.
	Fusil_MagOut = { Id = "rbxassetid://17682717977", Volume = 0.5, Pitch = 1 },
	Fusil_MagIn = { Id = "rbxassetid://17682720701", Volume = 0.5, Pitch = 1 },
	Fusil_Charger = { Id = "rbxassetid://17682723174", Volume = 0.5, Pitch = 1 },
	Fusil_Equip = { Id = "rbxassetid://17682721374", Volume = 0.25, Pitch = 1 },
	Pistolet_MagOut = { Id = "rbxassetid://17682718926", Volume = 0.5, Pitch = 1 },
	Pistolet_MagIn = { Id = "rbxassetid://17682720424", Volume = 0.5, Pitch = 1 },
	Pistolet_Equip = { Id = "rbxassetid://17682721729", Volume = 0.25, Pitch = 1 },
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
-- Modèle semi pay-to-win choisi par BRU (16-18 déc. 2026) : tout se gagne en jouant,
-- payer fait gagner du temps (plans, coffres). Coffres payants : chances toujours affichées.
----------------------------------------------------------------------
Config.Economy = {
	-- Prix par rareté. Une rareté sans prix en Pièces ne s'achète qu'en Sardines d'or.
	Prices = {
		Commun = { Coins = 250 },
		PeuCommun = { Coins = 400 },
		Rare = { Coins = 600 },
		Epique = { Coins = 1500, Sardines = 300 },
		Legendaire = { Sardines = 800 },
	},
	DailyOffers = 6, -- objets dans la boutique du jour (même boutique pour tous)
	FeaturedDiscount = 0.2, -- remise sur la Vedette de la semaine
	Missions = {
		DailyCount = 3,
		WeeklyCount = 3,
		DailyReward = { coins = 100, passXp = 300 },
		WeeklyReward = { coins = 400, passXp = 1500 },
		ClassReward = { coins = 300, classXp = 600 },
	},
	MaxReceipts = 200, -- reçus d'achat gardés pour ne jamais créditer deux fois
	FirstPurchaseBonus = true, -- chaque pack de Sardines rapporte le double à son premier achat
}

-- Caméra du lobby : 3e personne et pas d'arme pour voir sa tenue ; 1re personne et
-- arme dans la zone du stand de tir ; en partie : 1re personne bloquée.
Config.LobbyCamera = {
	Enabled = true,
	Zoom = 10, -- distance de départ (studs)
	MinZoom = 4, -- molette : pas plus près (la 1re personne est pour le stand de tir)
	MaxZoom = 16,
	GlideTime = 0.4, -- secondes de glissade de la caméra en entrant / sortant du stand
}

-- Café du contremaître : XP de fin de partie multipliée pendant quelques minutes.
-- S'achète en Robux (produit « Cafe ») ou en Sardines d'or ; la Trousse en donne aussi.
Config.Boosts = {
	Minutes = 30,
	XpMultiplier = 2,
	SardinePrice = 100,
}

-- Passes de jeu (achat unique, à vie). GamePassId = 0 : le bouton affiche « Bientôt ».
-- À créer dans le Creator Dashboard (Monétisation > Passes) au prix indiqué.
Config.GamePasses = {
	{ Key = "CarteDuPort", Name = "Carte du Port VIP", Robux = 399, GamePassId = 0, CoinBonus = 0.1 },
}

-- Abonnement mensuel (abonnement d'expérience Roblox, payé en Robux chaque mois).
-- SubscriptionId = "" : le bouton affiche « Bientôt ». À créer dans le Creator Dashboard
-- (Monétisation > Abonnements, paiement en Robux, prix Robux) puis copier l'ID « EXP-… » ici.
-- DailySardines : Sardines d'or données chaque jour de connexion tant que l'abonnement est actif.
-- XpBonus : XP de fin de partie en plus (0.1 = +10 %), s'ajoute au café.
Config.Subscriptions = {
	{ Key = "ClubDuPort", Name = "Club du Port", Robux = 299, SubscriptionId = "", DailySardines = 40, XpBonus = 0.1 },
}

-- Cadeaux entre joueurs du même serveur.
-- Un objet de la boutique du jour s'offre en Sardines d'or seulement (pas en Pièces, pour
-- qu'un second compte ne puisse pas vider ses Pièces dans le compte principal).
-- Un pack de Sardines s'offre en Robux avec les produits « Cadeau » de Config.Products.
Config.Gifts = {
	Enabled = true,
	MaxPerDay = 5, -- cadeaux en Sardines qu'un joueur peut faire par jour
	IntentSeconds = 300, -- délai pour payer un cadeau Robux après avoir choisi l'ami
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
	-- Kind : "Sardines" (pack), "Trousse" (offre de bienvenue, une fois par compte), "Boost" (café)
	-- ou "Cadeau" (pack offert à un autre joueur).
	-- Les produits à ProductId = 0 sont à créer dans le Creator Dashboard (ProductId à remplir).
	-- stylua: ignore start
	{ Key = "Sardines100", Kind = "Sardines", Name = "Boîte de sardines", Sardines = 100, Robux = 50, ProductId = 3743610625 },
	{ Key = "Sardines550", Kind = "Sardines", Name = "Caisse de sardines", Sardines = 550, Robux = 250, ProductId = 3743611072 },
	{ Key = "Sardines1200", Kind = "Sardines", Name = "Chalutier de sardines", Sardines = 1200, Robux = 500, ProductId = 3743612161 },
	{ Key = "Sardines2500", Kind = "Sardines", Name = "Banc de sardines", Sardines = 2500, Robux = 1000, ProductId = 3743612567 },
	{ Key = "Trousse", Kind = "Trousse", Name = "Trousse de l'apprenti", Sardines = 400, Item = "CasquetteContremaitre", Boosts = 3, OncePerAccount = true, Robux = 99, ProductId = 0 },
	{ Key = "Cafe", Kind = "Boost", Name = "Café du contremaître", Sardines = 0, Boosts = 1, Robux = 49, ProductId = 0 },
	-- Cadeaux : le pack va à l'ami choisi (s'il a quitté le serveur, à l'acheteur). Sans bonus x2.
	{ Key = "Cadeau550", Kind = "Cadeau", Name = "Caisse de sardines (cadeau)", Sardines = 550, Robux = 250, ProductId = 0 },
	{ Key = "Cadeau1200", Kind = "Cadeau", Name = "Chalutier de sardines (cadeau)", Sardines = 1200, Robux = 500, ProductId = 0 },
	-- stylua: ignore end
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

-- Détails du sol posés par Sol.luau (Config.Sols) : décor plat, jamais destructible,
-- listé dans l'Atelier pour recevoir ses textures par matériau.
for objet, name in
	{
		Teinte = "Tache de teinte du sol",
		Chemin = "Chemin",
		PisteBetonniere = "Piste de la Bétonnière",
		Flaque = "Flaque",
		TacheHuile = "Tache d'huile",
		Eclaboussure = "Éclaboussure",
		PlaqueEgout = "Plaque d'égout",
		Fissure = "Fissure",
		Paves = "Pavés",
		Terre = "Terre",
		Marquage = "Marquage au sol",
		Confettis = "Confettis",
		Touffe = "Touffe d'herbe",
		Traces = "Traces de pneus",
		Papier = "Papier froissé",
		Canette = "Canette",
		BarquetteFrites = "Barquette de frites",
		Arete = "Arête de poisson",
		Corde = "Corde",
		Pneu = "Pneu",
		Bouteille = "Bouteille",
		Planche = "Planche",
		Carton = "Carton",
		Palette = "Palette",
		SaucisseTombee = "Saucisse tombée",
		Gobelet = "Gobelet",
		Ticket = "Ticket",
		PopCorn = "Pop-corn",
		BatonBarbeAPapa = "Bâton de barbe à papa",
	}
do
	if not Config.Structures[objet] then
		Config.Structures[objet] = { Name = name, Map = "Commun", Destructible = false }
	end
end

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
	MinWait = 20, -- secondes avant de lancer une partie incomplète avec des bots (rapport attractivité)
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
	TabUnlocks = {
		Casier = 1,
		Armurerie = 1,
		Inventaire = 0,
		Missions = 2,
		Boutique = 3,
		Passe = 4,
		Groupe = 0,
		Reglages = 0,
	},
}

----------------------------------------------------------------------
-- Sol des cartes (Sol.luau) : matière, taches de teinte, chemins, piste de la
-- Bétonnière, détails plats et déchets. Une fiche par carte (Id de MapBuilder.Maps).
-- Les nombres de Details / Dechets sont des quantités posées sur toute la carte.
----------------------------------------------------------------------
Config.Sols = {
	PortFrites = {
		Name = "Port-Frites",
		Seed = 7,
		Material = "Sand",
		Color = Color3.fromRGB(222, 196, 150),
		Tints = 22,
		TintColor = Color3.fromRGB(204, 176, 130), -- sable mouillé
		TintColor2 = Color3.fromRGB(234, 214, 172), -- sable sec
		TintSize = 30,
		PathMaterial = "Cobblestone",
		PathColor = Color3.fromRGB(172, 160, 142),
		PathWidth = 9,
		TrackMaterial = "Ground",
		TrackColor = Color3.fromRGB(205, 175, 130),
		TrackWidth = 8,
		Ruts = true,
		NearWalls = 0.55,
		Details = { Flaque = 14, TacheHuile = 10, PlaqueEgout = 8, Fissure = 10, Paves = 10, Touffe = 29, Traces = 5 },
		Dechets = {
			Papier = 26,
			Canette = 19,
			BarquetteFrites = 22,
			Arete = 19,
			Corde = 8,
			Pneu = 6,
			Bouteille = 10,
			Planche = 10,
			Carton = 8,
		},
	},
	Saucisserie = {
		Name = "La Saucisserie",
		Seed = 11,
		Material = "Concrete",
		Color = Color3.fromRGB(170, 168, 160),
		Tints = 18,
		TintColor = Color3.fromRGB(150, 148, 140), -- béton taché
		TintColor2 = Color3.fromRGB(186, 184, 176),
		TintSize = 26,
		PathMaterial = "Pavement",
		PathColor = Color3.fromRGB(120, 140, 125), -- allées piétonnes peintes en vert
		PathWidth = 8,
		PathBorder = Color3.fromRGB(245, 200, 30),
		TrackMaterial = "Asphalt",
		TrackColor = Color3.fromRGB(120, 116, 110),
		TrackWidth = 8,
		Ruts = true,
		NearWalls = 0.6,
		Details = { TacheHuile = 19, Eclaboussure = 19, PlaqueEgout = 10, Fissure = 16, Marquage = 13, Traces = 8 },
		Dechets = { Papier = 19, Canette = 13, Carton = 16, Palette = 10, SaucisseTombee = 19, Planche = 6, Pneu = 3 },
	},
	Foire = {
		Name = "La Fête Foraine",
		Seed = 5,
		Material = "Grass",
		Color = Color3.fromRGB(120, 180, 90),
		Tints = 24,
		TintColor = Color3.fromRGB(104, 160, 76), -- herbe foncée
		TintColor2 = Color3.fromRGB(150, 196, 104), -- herbe sèche
		TintSize = 30,
		PathMaterial = "Sand",
		PathColor = Color3.fromRGB(222, 200, 150),
		PathWidth = 0, -- les allées sont déjà dessinées par la carte
		TrackMaterial = "Ground",
		TrackColor = Color3.fromRGB(200, 165, 118),
		TrackWidth = 7,
		Ruts = true,
		NearWalls = 0.5,
		Details = { Terre = 22, Flaque = 10, Confettis = 35, Touffe = 32 },
		Dechets = {
			Papier = 19,
			Gobelet = 19,
			Ticket = 19,
			PopCorn = 16,
			BatonBarbeAPapa = 16,
			Canette = 13,
			Carton = 5,
		},
	},
}

return Config
