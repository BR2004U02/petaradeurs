--[[
	Schema : description des données de contenu (armes, capacités, classes,
	matériaux des objets 3D), pour le jeu, les tests et la future plateforme admin.

	Principe (celui des studios : « data-driven ») :
	- le contenu vit dans des fiches de données (Config.Weapons, Config.Abilities,
	  Config.Classes…) ; le code du jeu lit ces fiches ;
	- ce schéma dit, pour chaque champ d'une fiche, son type, ses limites, son
	  unité et le groupe où le ranger ;
	- l'admin construira ses formulaires à partir de ce schéma, et validera ce
	  qu'on y saisit avec Schema.validate avant de l'appliquer au jeu.
	Un champ ajouté à une fiche doit être déclaré ici (tests/schema.test.luau
	échoue sinon) : il devient alors éditable dans l'admin sans code de plus.

	Types de champ :
	  number (Min, Max, Unit), integer, text (MaxLength), bool, color (Color3),
	  vector3, enum (Options), ref (Ref = autre type de contenu), struct (Fields).
]]

local Schema = {}

export type Field = {
	Key: string,
	Type: string,
	Label: string,
	Group: string?,
	Min: number?,
	Max: number?,
	Unit: string?,
	MaxLength: number?,
	Options: { string }?,
	Ref: string?,
	Fields: { Field }?,
	Required: boolean?,
}

export type ContentType = {
	Label: string,
	Source: string, -- table de Config qui contient les fiches
	Fields: { Field },
}

local function num(key: string, label: string, group: string, min: number, max: number, unit: string?): Field
	return { Key = key, Type = "number", Label = label, Group = group, Min = min, Max = max, Unit = unit }
end

local function int(key: string, label: string, group: string, min: number, max: number, unit: string?): Field
	return { Key = key, Type = "integer", Label = label, Group = group, Min = min, Max = max, Unit = unit }
end

-- Matériaux des pièces d'objets 3D (attribut « Materiau » posé par Props) :
-- l'admin posera une texture par couple (Objet, Materiau).
Schema.Materials = {
	"Bois",
	"BoisFonce",
	"Metal",
	"Toile",
	"Caoutchouc",
	"Verre",
	"Sucre",
	"Pierre",
	"Plastique",
	"Laiton",
	"Acier", -- fusil AR15 : canon, organes de visée
	"Polymere", -- fusil AR15 : crosse, poignée, garde-main
	"Culasse",
	"Peinture", -- pièce aux couleurs de l'équipe ou de la peinture du Casier
	-- habillage du sol (Sol.luau)
	"Sol",
	"Terre",
	"Herbe",
	"Eau",
	"Huile",
	"Papier",
	"Nourriture",
	-- pièces des armes importées (une texture Meshy par pièce, mobiles ou non)
	"Corps",
	"Chargeur",
	"Barillet",
	"Tambour",
	"Manivelle",
	"Ventilateur",
	"Piston",
	"Bobines",
	"Bouchon",
}

-- Matières Roblox proposées pour le sol des cartes.
Schema.GroundMaterials = {
	"SmoothPlastic",
	"Sand",
	"Concrete",
	"Grass",
	"LeafyGrass",
	"Ground",
	"Mud",
	"Cobblestone",
	"Pavement",
	"Asphalt",
	"Slate",
	"Brick",
	"WoodPlanks",
	"Limestone",
	"Sandstone",
}

-- Détails plats et déchets posés par Sol.luau (quantité de chaque sorte par carte).
Schema.GroundDetails = {
	"Flaque",
	"TacheHuile",
	"Eclaboussure",
	"PlaqueEgout",
	"Fissure",
	"Paves",
	"Terre",
	"Marquage",
	"Confettis",
	"Touffe",
	"Traces",
}
Schema.GroundLitter = {
	"Papier",
	"Canette",
	"BarquetteFrites",
	"Arete",
	"Corde",
	"Pneu",
	"Bouteille",
	"Planche",
	"Carton",
	"Palette",
	"SaucisseTombee",
	"Gobelet",
	"Ticket",
	"PopCorn",
	"BatonBarbeAPapa",
}

local function counts(names: { string }, group: string): { Field }
	local fields = {}
	for _, name in names do
		table.insert(
			fields,
			{ Key = name, Type = "integer", Label = name, Group = group, Min = 0, Max = 80, Unit = "objets" }
		)
	end
	return fields
end

Schema.Types = {
	Weapon = {
		Label = "Arme",
		Source = "Weapons",
		Fields = {
			{ Key = "Name", Type = "text", Label = "Nom", Group = "Général", MaxLength = 40, Required = true },
			{
				Key = "Kind",
				Type = "enum",
				Label = "Type de tir",
				Group = "Général",
				Options = { "Auto", "Charge", "Burst", "Projectile", "Melee" },
				Required = true,
			},
			{ Key = "Color", Type = "color", Label = "Couleur de l'arme", Group = "Apparence" },
			{ Key = "ProjectileColor", Type = "color", Label = "Couleur du projectile", Group = "Apparence" },
			{ Key = "DefaultSkin", Type = "ref", Label = "Skin par défaut", Group = "Apparence", Ref = "WeaponSkin" },
			{ Key = "NoMeshy", Type = "bool", Label = "Sans skin Meshy IA", Group = "Apparence" },
			num("Damage", "Dégâts par tir", "Dégâts", 0, 500, "PV"),
			num("MinDamage", "Dégâts sans charge", "Dégâts", 0, 500, "PV"),
			num("MaxDamage", "Dégâts à pleine charge", "Dégâts", 0, 500, "PV"),
			num("DirectDamage", "Dégâts du coup direct", "Dégâts", 0, 500, "PV"),
			num("HeadMultiplier", "Multiplicateur tête", "Dégâts", 1, 4, "×"),
			num("Heal", "Soin aux alliés touchés", "Dégâts", 0, 300, "PV"),
			num("SplashMax", "Dégâts de zone au centre", "Zone", 0, 500, "PV"),
			num("SplashMin", "Dégâts de zone au bord", "Zone", 0, 500, "PV"),
			num("SplashRadius", "Rayon de la zone", "Zone", 0, 60, "studs"),
			num("FireRate", "Cadence", "Cadence", 0.1, 30, "tirs/s"),
			num("Cooldown", "Temps entre deux tirs", "Cadence", 0, 10, "s"),
			num("ChargeTime", "Temps de charge", "Cadence", 0, 5, "s"),
			num("SpinUpTime", "Montée en cadence", "Cadence", 0, 5, "s"),
			num("SpinUpStartRate", "Cadence au départ", "Cadence", 0, 30, "tirs/s"),
			int("BurstCount", "Tirs par rafale", "Cadence", 1, 10),
			num("BurstInterval", "Écart dans la rafale", "Cadence", 0, 1, "s"),
			num("BurstsPerSecond", "Rafales par seconde", "Cadence", 0.1, 10),
			int("Magazine", "Chargeur", "Cadence", 1, 200, "coups"),
			num("ReloadTime", "Rechargement", "Cadence", 0, 10, "s"),
			num("FalloffStart", "Début de la baisse de dégâts", "Portée", 0, 2000, "studs"),
			num("FalloffEnd", "Fin de la baisse de dégâts", "Portée", 0, 2000, "studs"),
			num("FalloffMinMultiplier", "Dégâts restants au loin", "Portée", 0, 1, "×"),
			num("MaxRange", "Portée maximale", "Portée", 1, 3000, "studs"),
			num("Range", "Portée du coup", "Portée", 1, 30, "studs"),
			int("SpreadFreeShots", "Tirs précis avant dispersion", "Précision", 0, 50),
			num("SpreadPerShot", "Dispersion par tir", "Précision", 0, 10, "°"),
			num("SpreadMax", "Dispersion maximale", "Précision", 0, 20, "°"),
			num("SpreadResetTime", "Retour de la précision", "Précision", 0, 3, "s"),
			num("HipSpread", "Dispersion sans lunette", "Précision", 0, 20, "°"),
			num("ScopeFov", "Zoom de la lunette", "Lunette", 5, 70, "°"),
			num("ScopeTime", "Temps pour épauler", "Lunette", 0, 1, "s"),
			num("ScopeSensitivity", "Sensibilité dans la lunette", "Lunette", 0.1, 1, "×"),
			num("ScopeSway", "Balancement de la lunette", "Lunette", 0, 3, "°"),
			num("ScopeSwayRate", "Vitesse du balancement", "Lunette", 0, 3, "Hz"),
			-- Visée par la mire (organes de visée, sans lunette) : option propre à chaque
			-- arme, car elle dépend de sa conception (point de visée : WeaponHolds.Sight).
			{ Key = "Aim", Type = "bool", Label = "Visée par la mire (clic droit)", Group = "Visée" },
			num("AimFov", "Zoom en visant", "Visée", 30, 70, "°"),
			num("AimTime", "Temps pour viser", "Visée", 0, 1, "s"),
			num("AimSensitivity", "Sensibilité en visant", "Visée", 0.1, 1, "×"),
			num("AimSpread", "Dispersion gardée en visant", "Visée", 0, 1, "×"),
			num("AimRecoil", "Recul gardé en visant", "Visée", 0, 1, "×"),
			num("RecoilPitch", "Recul vertical", "Recul", 0, 20, "°"),
			num("RecoilYaw", "Recul horizontal", "Recul", 0, 10, "°"),
			num("RecoilReturnTime", "Retour du recul", "Recul", 0, 1, "s"),
			num("RecoilShake", "Secousse de la caméra", "Recul", 0, 10, "°"),
			num("ViewmodelKick", "Secousse de l'arme", "Recul", 0, 2),
			num("Speed", "Vitesse du projectile", "Projectile", 1, 1000, "studs/s"),
			num("Gravity", "Gravité du projectile", "Projectile", 0, 400, "studs/s²"),
			num("Radius", "Taille du projectile", "Projectile", 0.1, 5, "studs"),
			int("Bounces", "Rebonds", "Projectile", 0, 10),
			num("Bounciness", "Élasticité des rebonds", "Projectile", 0, 1),
			num("Fuse", "Mèche", "Projectile", 0, 10, "s"),
			{
				Key = "Animation",
				Type = "struct",
				Label = "Animation des pièces mobiles",
				Group = "Animation",
				Fields = {
					num("PartKick", "Recul du piston ou du bouchon", "Animation", 0, 3, "studs"),
					num("SpinPerShot", "Rotation du barillet à chaque tir", "Animation", 0, 360, "°"),
					num("SpinSpeed", "Rotation des canons à pleine cadence", "Animation", 0, 3600, "°/s"),
					num("CrankSpeed", "Rotation de la manivelle", "Animation", 0, 3600, "°/s"),
					num("MagazineDrop", "Descente du chargeur au rechargement", "Animation", 0, 5, "studs"),
					num("ReloadTilt", "Inclinaison de l'arme au rechargement", "Animation", 0, 90, "°"),
					num("BoltKick", "Recul de la culasse à chaque tir", "Animation", 0, 2, "studs"),
					num("BoltPull", "Culasse tirée en fin de rechargement", "Animation", 0, 2, "studs"),
					{
						Key = "EjectPort",
						Type = "vector3",
						Label = "Fenêtre d'éjection des douilles",
						Group = "Animation",
					},
				},
			},
		},
	},
	WeaponRarity = {
		Label = "Rareté d'arme",
		Source = "WeaponRarities",
		Fields = {
			{ Key = "Name", Type = "text", Label = "Nom", Group = "Général", MaxLength = 30, Required = true },
			int("Order", "Niveau d'amélioration", "Général", 1, 5),
			{ Key = "Color", Type = "color", Label = "Couleur d'interface", Group = "Apparence" },
			{ Key = "FlashColor", Type = "color", Label = "Couleur du flash au tir", Group = "Effets" },
			num("FlashSize", "Taille du flash", "Effets", 0.5, 3, "×"),
			{ Key = "TracerColor", Type = "color", Label = "Couleur de la traçante", Group = "Effets" },
		},
	},
	WeaponSkin = {
		Label = "Skin d'arme",
		Source = "WeaponSkins",
		Fields = {
			{ Key = "Name", Type = "text", Label = "Nom", Group = "Général", MaxLength = 30, Required = true },
			int("Order", "Ordre dans l'Armurerie", "Général", 1, 99),
			{
				Key = "Source",
				Type = "enum",
				Label = "Source du modèle 3D",
				Group = "Modèle",
				Options = { "Pieces", "Meshy", "Modele" },
				Required = true,
			},
			{ Key = "Model", Type = "text", Label = "Nom du modèle importé", Group = "Modèle", MaxLength = 40 },
			{ Key = "Weapon", Type = "ref", Label = "Réservé à l'arme", Group = "Modèle", Ref = "Weapon" },
			{ Key = "Description", Type = "text", Label = "Phrase", Group = "Général", MaxLength = 120 },
		},
	},
	WeaponPaint = {
		Label = "Peinture d'un modèle d'arme importé",
		Source = "WeaponPaints",
		Fields = {
			{
				Key = "Parts",
				Type = "text",
				Label = "Pièces peintes (matériaux séparés par des virgules)",
				Group = "Modèle",
				MaxLength = 120,
				Required = true,
			},
		},
	},
	Ability = {
		Label = "Capacité",
		Source = "Abilities",
		Fields = {
			{ Key = "Name", Type = "text", Label = "Nom", Group = "Général", MaxLength = 40, Required = true },
			num("Cooldown", "Recharge", "Général", 0, 120, "s"),
			num("Duration", "Durée du mouvement", "Mouvement", 0, 5, "s"),
			num("Distance", "Distance", "Mouvement", 0, 200, "studs"),
			num("Lift", "Poussée vers le haut", "Mouvement", 0, 300, "studs/s"),
			num("Forward", "Poussée vers l'avant", "Mouvement", 0, 300, "studs/s"),
			num("Range", "Portée", "Mouvement", 0, 500, "studs"),
			num("PullSpeed", "Vitesse de traction", "Mouvement", 0, 400, "studs/s"),
			num("MaxPullTime", "Traction maximale", "Mouvement", 0, 10, "s"),
			num("Lifetime", "Durée de l'objet posé", "Effet", 0, 60, "s"),
			{ Key = "Size", Type = "vector3", Label = "Taille de l'objet posé", Group = "Effet", Min = 0, Max = 50 },
			num("Radius", "Rayon d'effet", "Effet", 0, 100, "studs"),
			num("HealPerSecond", "Soin par seconde", "Effet", 0, 200, "PV/s"),
			num("Damage", "Dégâts", "Effet", 0, 500, "PV"),
			num("Knockback", "Projection des ennemis", "Effet", 0, 300, "studs/s"),
			num("Invisibility", "Invisibilité", "Effet", 0, 10, "s"),
		},
	},
	Class = {
		Label = "Classe",
		Source = "Classes",
		Fields = {
			{ Key = "DisplayName", Type = "text", Label = "Nom", Group = "Général", MaxLength = 30, Required = true },
			{ Key = "Role", Type = "text", Label = "Rôle", Group = "Général", MaxLength = 60 },
			int("Order", "Ordre (touche 1 à 6)", "Général", 1, 6),
			int("UnlockLevel", "Niveau de déblocage", "Général", 1, 100),
			num("Health", "Points de vie", "Combat", 1, 1000, "PV"),
			num("SpeedMultiplier", "Vitesse", "Combat", 0.3, 2, "×"),
			{ Key = "Slide", Type = "bool", Label = "Glissade et saut glissé", Group = "Déplacement" },
			{ Key = "Weapon", Type = "ref", Label = "Arme", Group = "Équipement", Ref = "Weapon", Required = true },
			{
				Key = "Melee",
				Type = "ref",
				Label = "Corps à corps",
				Group = "Équipement",
				Ref = "Weapon",
				Required = true,
			},
			{
				Key = "Ability",
				Type = "ref",
				Label = "Capacité",
				Group = "Équipement",
				Ref = "Ability",
				Required = true,
			},
			{
				Key = "Scale",
				Type = "struct",
				Label = "Silhouette",
				Group = "Apparence",
				Fields = {
					num("Height", "Hauteur", "Apparence", 0.5, 1.5, "×"),
					num("Width", "Largeur", "Apparence", 0.5, 1.5, "×"),
					num("Depth", "Épaisseur", "Apparence", 0.5, 1.5, "×"),
					num("Head", "Tête", "Apparence", 0.5, 1.5, "×"),
				},
			},
		},
	},
	WeaponHold = {
		Label = "Prise en main d'arme",
		Source = "WeaponHolds",
		Fields = {
			num("Scale", "Taille à l'écran", "Taille", 0.2, 3, "×"),
			{
				Key = "Anchor",
				Type = "vector3",
				Label = "Position de la poignée à l'écran",
				Group = "Taille",
				Min = -6,
				Max = 6,
			},
			{
				Key = "Rotation",
				Type = "vector3",
				Label = "Rotation à l'écran (degrés)",
				Group = "Taille",
				Min = -45,
				Max = 45,
			},
			{
				Key = "RightHand",
				Type = "vector3",
				Label = "Main droite",
				Group = "Mains",
				Min = -6,
				Max = 6,
				Required = true,
			},
			{
				Key = "LeftHand",
				Type = "vector3",
				Label = "Main gauche (vide : une main)",
				Group = "Mains",
				Min = -6,
				Max = 6,
			},
			{
				Key = "ReloadHand",
				Type = "vector3",
				Label = "Main gauche au rechargement",
				Group = "Mains",
				Min = -6,
				Max = 6,
			},
			{
				Key = "Rig",
				Type = "text",
				Label = "Gabarit animé (Assets.Rigs : Fusil, Pistolet ; vide : bras posés à la main)",
				Group = "Gabarit",
				MaxLength = 40,
			},
			{
				Key = "RigOffset",
				Type = "vector3",
				Label = "Poignée de l'arme dans le repère du gabarit",
				Group = "Gabarit",
				Min = -5,
				Max = 5,
			},
			{
				Key = "Sight",
				Type = "vector3",
				Label = "Point de visée (œil derrière la mire)",
				Group = "Visée",
				Min = -6,
				Max = 6,
			},
			{
				Key = "AimDistance",
				Type = "number",
				Label = "Distance de l'œil à la mire en visant",
				Group = "Visée",
				Min = 0,
				Max = 2,
			},
			{
				Key = "RightShoulder",
				Type = "vector3",
				Label = "Épaule droite (repère de la caméra)",
				Group = "Bras",
				Min = -5,
				Max = 5,
			},
			{
				Key = "LeftShoulder",
				Type = "vector3",
				Label = "Épaule gauche (repère de la caméra)",
				Group = "Bras",
				Min = -5,
				Max = 5,
			},
			{
				Key = "LeftElbow",
				Type = "vector3",
				Label = "Bras gauche : point sous l'écran où file l'avant-bras",
				Group = "Bras",
				Min = -5,
				Max = 5,
			},
		},
	},
	Ground = {
		Label = "Sol de carte",
		Source = "Sols",
		Fields = {
			{ Key = "Name", Type = "text", Label = "Carte", Group = "Général", MaxLength = 40, Required = true },
			int("Seed", "Graine du hasard (change la disposition)", "Général", 1, 100000),
			{
				Key = "Material",
				Type = "enum",
				Label = "Matière du sol",
				Group = "Sol",
				Options = Schema.GroundMaterials,
				Required = true,
			},
			{ Key = "Color", Type = "color", Label = "Couleur du sol", Group = "Sol" },
			int("Tints", "Taches de teinte", "Sol", 0, 60, "taches"),
			{ Key = "TintColor", Type = "color", Label = "Teinte 1", Group = "Sol" },
			{ Key = "TintColor2", Type = "color", Label = "Teinte 2", Group = "Sol" },
			num("TintSize", "Taille des taches", "Sol", 4, 60, "studs"),
			num("Margin", "Marge au bord de la carte", "Sol", 0, 30, "studs"),
			{
				Key = "PathMaterial",
				Type = "enum",
				Label = "Matière des chemins",
				Group = "Chemins",
				Options = Schema.GroundMaterials,
			},
			{ Key = "PathColor", Type = "color", Label = "Couleur des chemins", Group = "Chemins" },
			num("PathWidth", "Largeur des chemins (0 : aucun)", "Chemins", 0, 30, "studs"),
			{ Key = "PathBorder", Type = "color", Label = "Bordure peinte des chemins", Group = "Chemins" },
			{
				Key = "TrackMaterial",
				Type = "enum",
				Label = "Matière de la piste de la Bétonnière",
				Group = "Chemins",
				Options = Schema.GroundMaterials,
			},
			{ Key = "TrackColor", Type = "color", Label = "Couleur de la piste", Group = "Chemins" },
			num("TrackWidth", "Largeur de la piste (0 : aucune)", "Chemins", 0, 30, "studs"),
			{ Key = "Ruts", Type = "bool", Label = "Ornières sur la piste", Group = "Chemins" },
			num("NearWalls", "Part des déchets poussés contre les murs", "Déchets", 0, 1),
			{
				Key = "Details",
				Type = "struct",
				Label = "Détails au sol",
				Group = "Détails",
				Fields = counts(Schema.GroundDetails, "Détails"),
			},
			{
				Key = "Dechets",
				Type = "struct",
				Label = "Déchets",
				Group = "Déchets",
				Fields = counts(Schema.GroundLitter, "Déchets"),
			},
		},
	},
	-- Système XSF : nos armes adaptées (Config.ArmesXSF) et verdicts sur les
	-- armes du catalogue XSF (Config.VerificationXSF).
	ArmeXSF = {
		Label = "Arme adaptée à XSF",
		Source = "ArmesXSF",
		Fields = {
			{
				Key = "Base",
				Type = "text",
				Label = "Arme XSF dont on reprend les animations",
				Group = "Général",
				MaxLength = 30,
				Required = true,
			},
			{
				Key = "Classe",
				Type = "enum",
				Label = "Classe XSF",
				Group = "Général",
				Options = { "Rifle", "SMG", "Sniper", "Shotgun", "Pistol", "Melee", "Launcher" },
				Required = true,
			},
			num("Taille", "Taille du modèle (× prise du jeu)", "Apparence", 0.3, 3, "×"),
			{ Key = "Rarete", Type = "ref", Label = "Modèle (rareté)", Group = "Apparence", Ref = "WeaponRarity" },
			int("Reserve", "Munitions de réserve", "Munitions", 0, 999, "balles"),
			num("VitesseBalle", "Vitesse de la balle", "Tir", 5, 2000, "m/s"),
			{
				Key = "ModeleProjectile",
				Type = "text",
				Label = "Modèle XSF du projectile",
				Group = "Tir",
				MaxLength = 30,
			},
		},
	},
	VerificationXSF = {
		Label = "Vérification d'une arme XSF",
		Source = "VerificationXSF",
		Fields = {
			{
				Key = "Statut",
				Type = "enum",
				Label = "Statut",
				Group = "Général",
				Options = { "AVerifier", "Validee", "Refusee" },
				Required = true,
			},
			{ Key = "Note", Type = "text", Label = "Remarque", Group = "Général", MaxLength = 200 },
		},
	},
	Structure = {
		Label = "Structure",
		Source = "Structures",
		Fields = {
			{ Key = "Name", Type = "text", Label = "Nom", Group = "Général", MaxLength = 40, Required = true },
			{
				Key = "Map",
				Type = "enum",
				Label = "Carte",
				Group = "Général",
				Options = { "Commun", "PortFrites", "Saucisserie", "Foire", "Lobby" },
			},
			{ Key = "Destructible", Type = "bool", Label = "Destructible", Group = "Solidité", Required = true },
			num("Health", "Points de vie", "Solidité", 1, 5000, "PV"),
			num("RespawnTime", "Retour après destruction (0 = manche suivante)", "Solidité", 0, 600, "s"),
			{
				Key = "Size",
				Type = "vector3",
				Label = "Taille du modèle 3D",
				Group = "Modèle 3D",
				Min = 0.1,
				Max = 400,
			},
			-- Le butin n'existe pas encore : ce champ deviendra une référence vers les fiches Butin.
			{ Key = "LootTable", Type = "text", Label = "Table de butin (bientôt)", Group = "Butin", MaxLength = 40 },
		},
	},
} :: { [string]: ContentType }

local function fieldMap(fields: { Field }): { [string]: Field }
	local map = {}
	for _, f in fields do
		map[f.Key] = f
	end
	return map
end

local function checkValue(f: Field, value: any, path: string, errors: { string }, content: any?)
	local t = typeof(value)
	if f.Type == "number" or f.Type == "integer" then
		if t ~= "number" or value ~= value then
			table.insert(errors, path .. " : nombre attendu")
			return
		end
		if f.Type == "integer" and value % 1 ~= 0 then
			table.insert(errors, path .. " : nombre entier attendu")
		end
		if (f.Min and value < f.Min) or (f.Max and value > f.Max) then
			table.insert(
				errors,
				string.format("%s : %s hors limites [%s, %s]", path, tostring(value), tostring(f.Min), tostring(f.Max))
			)
		end
	elseif f.Type == "text" then
		if t ~= "string" then
			table.insert(errors, path .. " : texte attendu")
		elseif f.MaxLength and utf8.len(value) and (utf8.len(value) :: number) > f.MaxLength then
			table.insert(errors, path .. " : texte trop long")
		end
	elseif f.Type == "bool" then
		if t ~= "boolean" then
			table.insert(errors, path .. " : vrai/faux attendu")
		end
	elseif f.Type == "color" then
		if t ~= "Color3" then
			table.insert(errors, path .. " : couleur attendue")
		end
	elseif f.Type == "vector3" then
		if t ~= "Vector3" then
			table.insert(errors, path .. " : Vector3 attendu")
		elseif
			f.Min and math.min(value.X, value.Y, value.Z) < f.Min
			or f.Max and math.max(value.X, value.Y, value.Z) > f.Max
		then
			table.insert(errors, path .. " : taille hors limites")
		end
	elseif f.Type == "enum" then
		if not (f.Options and table.find(f.Options, value)) then
			table.insert(errors, path .. " : valeur inconnue " .. tostring(value))
		end
	elseif f.Type == "ref" then
		local target = f.Ref and Schema.Types[f.Ref]
		local source = target and content and content[target.Source]
		if t ~= "string" then
			table.insert(errors, path .. " : identifiant attendu")
		elseif source and source[value] == nil then
			table.insert(errors, path .. " : " .. tostring(f.Ref) .. " inconnu " .. value)
		end
	elseif f.Type == "struct" then
		if t ~= "table" then
			table.insert(errors, path .. " : groupe de champs attendu")
			return
		end
		local sub = fieldMap(f.Fields or {})
		for key, v in value do
			local sf = sub[key]
			if sf then
				checkValue(sf, v, path .. "." .. tostring(key), errors, content)
			else
				table.insert(errors, path .. "." .. tostring(key) .. " : champ non déclaré dans Schema")
			end
		end
	end
end

-- Vérifie une fiche. `content` (Config) sert à vérifier les références.
-- Renvoie la liste des erreurs (vide si tout va bien).
function Schema.validate(typeName: string, id: string, def: any, content: any?): { string }
	local errors = {}
	local ct = Schema.Types[typeName]
	if not ct then
		return { "type de contenu inconnu " .. typeName }
	end
	if typeof(def) ~= "table" then
		return { id .. " : fiche attendue" }
	end
	local fields = fieldMap(ct.Fields)
	for key, value in def do
		local f = fields[key]
		local path = typeName .. "." .. id .. "." .. tostring(key)
		if not f then
			table.insert(errors, path .. " : champ non déclaré dans Schema")
		else
			checkValue(f, value, path, errors, content)
		end
	end
	for _, f in ct.Fields do
		if f.Required and def[f.Key] == nil then
			table.insert(errors, typeName .. "." .. id .. "." .. f.Key .. " : champ obligatoire manquant")
		end
	end
	return errors
end

-- Description d'un champ (nil s'il n'est pas déclaré).
function Schema.field(typeName: string, key: string): Field?
	local ct = Schema.Types[typeName]
	if not ct then
		return nil
	end
	for _, f in ct.Fields do
		if f.Key == key then
			return f
		end
	end
	return nil
end

-- Vérifie une seule valeur de champ (ce que l'Atelier envoie champ par champ).
function Schema.checkField(typeName: string, id: string, key: string, value: any, content: any?): { string }
	local f = Schema.field(typeName, key)
	if not f then
		return { typeName .. "." .. id .. "." .. key .. " : champ non déclaré dans Schema" }
	end
	local errors = {}
	checkValue(f, value, typeName .. "." .. id .. "." .. key, errors, content)
	return errors
end

-- Vérifie toutes les fiches de tous les types déclarés.
function Schema.validateAll(content: any): { string }
	local errors = {}
	for typeName, ct in Schema.Types do
		local source = content[ct.Source]
		if typeof(source) ~= "table" then
			table.insert(errors, "Config." .. ct.Source .. " introuvable")
		else
			for id, def in source do
				for _, e in Schema.validate(typeName, tostring(id), def, content) do
					table.insert(errors, e)
				end
			end
		end
	end
	return errors
end

return Schema
