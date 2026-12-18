--[[
	Catalog : tous les cosmétiques du jeu, et les règles de la boutique.
	Deux sortes d'objets, équipables classe par classe dans le Casier :
	- Chapeau : remplace le couvre-chef de la classe (les silhouettes de corps
	  restent, pour qu'on reconnaisse toujours la classe de loin) ;
	- Peinture : couleur et matière de l'arme.
	Les chapeaux sont faits de blocs en attendant les modèles de la passe artistique.
	Source : "shop" (boutique), "pass" (passe de combat), "login" (connexion 7 jours),
	"trousse" (Trousse de l'apprenti).
]]

local Config = require(script.Parent.Config)

local Catalog = {}

export type HatPart = {
	size: Vector3,
	offset: CFrame, -- par rapport au centre de la tête
	color: Color3,
	shape: string?, -- "Ball", "Cylinder" ou nil (bloc)
	material: string?,
	transparency: number?,
}

export type Item = {
	Id: string,
	Name: string,
	Kind: string, -- "Chapeau" | "Peinture" | "Effet" | "Trainee"
	Rarity: string, -- "Commun" | "PeuCommun" | "Rare" | "Epique" | "Legendaire"
	Source: string,
	Icon: string,
	Color: Color3,
	Material: string?,
	Parts: { HatPart }?,
	Style: string?, -- effet d'élimination : "Confettis", "Bulles", "Etoiles", "Sardines", "Frites", "Artifice"
	Colors: { Color3 }?, -- effet d'élimination et traînée
	Description: string?,
	Order: number,
}

Catalog.RarityNames = {
	Commun = "Commun",
	PeuCommun = "Peu commun",
	Rare = "Rare",
	Epique = "Épique",
	Legendaire = "Légendaire",
}

Catalog.RarityColors = {
	Commun = Color3.fromRGB(170, 180, 190),
	PeuCommun = Color3.fromRGB(80, 190, 90),
	Rare = Color3.fromRGB(70, 150, 255),
	Epique = Color3.fromRGB(180, 90, 240),
	Legendaire = Color3.fromRGB(255, 170, 30),
}

-- Peu commun s'intercale sans décaler les rangs (remboursements, vedette).
local RARITY_ORDER = { Commun = 1, PeuCommun = 1.5, Rare = 2, Epique = 3, Legendaire = 4 }

Catalog.Kinds = { "Chapeau", "Peinture", "Effet", "Trainee" }

-- Nom affiché de chaque emplacement du Casier.
Catalog.KindNames = {
	Chapeau = "Chapeau",
	Peinture = "Peinture",
	Effet = "Effet d'élimination",
	Trainee = "Traînée",
}

-- Petits raccourcis pour décrire les chapeaux
local function up(y: number, x: number?, z: number?): CFrame
	-- Cylindre debout (l'axe des cylindres Roblox est X)
	return CFrame.new(x or 0, y, z or 0) * CFrame.Angles(0, 0, math.rad(90))
end
local function at(x: number, y: number, z: number): CFrame
	return CFrame.new(x, y, z)
end
local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local function ring(
	y: number,
	radius: number,
	count: number,
	size: number,
	color: Color3,
	material: string?
): { HatPart }
	local parts = {}
	for i = 1, count do
		local a = (i / count) * math.pi * 2
		table.insert(parts, {
			size = Vector3.one * size,
			offset = at(math.cos(a) * radius, y, math.sin(a) * radius),
			color = color,
			shape = "Ball",
			material = material,
		})
	end
	return parts
end

local function concat(...: { HatPart }): { HatPart }
	local out = {}
	for _, list in { ... } do
		for _, part in list do
			table.insert(out, part)
		end
	end
	return out
end

local items: { Item } = {}
local byId: { [string]: Item } = {}

local function hat(id: string, name: string, rarity: string, source: string, icon: string, parts: { HatPart })
	local item: Item = {
		Id = id,
		Name = name,
		Kind = "Chapeau",
		Rarity = rarity,
		Source = source,
		Icon = icon,
		Color = parts[1].color,
		Parts = parts,
		Order = #items + 1,
	}
	table.insert(items, item)
	byId[id] = item
end

local function paint(id: string, name: string, rarity: string, source: string, color: Color3, material: string?)
	local item: Item = {
		Id = id,
		Name = name,
		Kind = "Peinture",
		Rarity = rarity,
		Source = source,
		Icon = "🎨",
		Color = color,
		Material = material,
		Order = #items + 1,
	}
	table.insert(items, item)
	byId[id] = item
end

----------------------------------------------------------------------
-- Chapeaux
----------------------------------------------------------------------
hat("Beret", "Béret du port", "Commun", "shop", "🎨", {
	{
		size = Vector3.new(1.6, 0.45, 1.6),
		offset = at(0.15, 0.62, 0) * CFrame.Angles(0, 0, math.rad(-12)),
		color = rgb(200, 40, 50),
		shape = "Ball",
	},
	{ size = Vector3.new(0.15, 0.25, 0.15), offset = at(0.15, 0.9, 0), color = rgb(200, 40, 50) },
})
hat("BonnetPompon", "Bonnet à pompon", "Commun", "shop", "🧶", {
	{ size = Vector3.new(0.8, 1.35, 1.35), offset = up(0.75), color = rgb(60, 110, 220), shape = "Cylinder" },
	{ size = Vector3.new(0.25, 1.4, 1.4), offset = up(0.4), color = rgb(240, 240, 240), shape = "Cylinder" },
	{ size = Vector3.one * 0.55, offset = at(0, 1.3, 0), color = rgb(240, 240, 240), shape = "Ball" },
})
hat("ChapeauPaille", "Chapeau de paille", "Commun", "shop", "👒", {
	{
		size = Vector3.new(0.12, 2.7, 2.7),
		offset = up(0.55),
		color = rgb(230, 200, 120),
		shape = "Cylinder",
		material = "Fabric",
	},
	{
		size = Vector3.new(0.6, 1.35, 1.35),
		offset = up(0.85),
		color = rgb(230, 200, 120),
		shape = "Cylinder",
		material = "Fabric",
	},
	{ size = Vector3.new(0.2, 1.38, 1.38), offset = up(0.7), color = rgb(200, 50, 50), shape = "Cylinder" },
})
hat("SeauPlage", "Seau de plage", "Commun", "shop", "🪣", {
	{ size = Vector3.new(1.1, 1.45, 1.45), offset = up(1.0), color = rgb(255, 140, 30), shape = "Cylinder" },
	{ size = Vector3.new(0.1, 1.6, 1.6), offset = up(0.48), color = rgb(255, 200, 60), shape = "Cylinder" },
})
hat("Antennes", "Antennes de martien", "Commun", "shop", "👽", {
	{
		size = Vector3.new(0.12, 1.2, 0.12),
		offset = at(-0.35, 1.1, 0) * CFrame.Angles(0, 0, math.rad(15)),
		color = rgb(90, 200, 90),
	},
	{
		size = Vector3.new(0.12, 1.2, 0.12),
		offset = at(0.35, 1.1, 0) * CFrame.Angles(0, 0, math.rad(-15)),
		color = rgb(90, 200, 90),
	},
	{
		size = Vector3.one * 0.4,
		offset = at(-0.5, 1.7, 0),
		color = rgb(255, 230, 60),
		shape = "Ball",
		material = "Neon",
	},
	{
		size = Vector3.one * 0.4,
		offset = at(0.5, 1.7, 0),
		color = rgb(255, 230, 60),
		shape = "Ball",
		material = "Neon",
	},
})
hat("ToqueChef", "Toque de friterie", "Rare", "shop", "👨‍🍳", {
	{
		size = Vector3.new(1.1, 1.3, 1.3),
		offset = up(1.05),
		color = rgb(250, 250, 250),
		shape = "Cylinder",
		material = "Fabric",
	},
	{
		size = Vector3.new(1.8, 0.9, 1.8),
		offset = at(0, 1.75, 0),
		color = rgb(250, 250, 250),
		shape = "Ball",
		material = "Fabric",
	},
})
hat("CasqueViking", "Casque de viking", "Rare", "shop", "🪖", {
	{
		size = Vector3.new(1.45, 1.05, 1.45),
		offset = at(0, 0.5, 0),
		color = rgb(150, 150, 160),
		shape = "Ball",
		material = "Metal",
	},
	{
		size = Vector3.new(1, 0.28, 0.28),
		offset = at(-0.85, 0.85, 0) * CFrame.Angles(0, 0, math.rad(-35)),
		color = rgb(245, 235, 210),
		shape = "Cylinder",
	},
	{
		size = Vector3.new(1, 0.28, 0.28),
		offset = at(0.85, 0.85, 0) * CFrame.Angles(0, 0, math.rad(35)),
		color = rgb(245, 235, 210),
		shape = "Cylinder",
	},
})
hat("ConeChantier", "Cône de chantier", "Rare", "shop", "🚧", {
	{ size = Vector3.new(0.45, 1.35, 1.35), offset = up(0.7), color = rgb(255, 110, 20), shape = "Cylinder" },
	{ size = Vector3.new(0.45, 1.0, 1.0), offset = up(1.15), color = rgb(250, 250, 250), shape = "Cylinder" },
	{ size = Vector3.new(0.45, 0.65, 0.65), offset = up(1.6), color = rgb(255, 110, 20), shape = "Cylinder" },
	{ size = Vector3.new(0.1, 1.9, 1.9), offset = up(0.48), color = rgb(255, 110, 20), shape = "Cylinder" },
})
-- Exclusive à la Trousse de l'apprenti (jamais en boutique).
hat("CasquetteContremaitre", "Casquette du contremaître", "Rare", "trousse", "🧢", {
	{ size = Vector3.new(1.45, 0.75, 1.45), offset = at(0, 0.5, 0), color = rgb(255, 190, 30), shape = "Ball" },
	{ size = Vector3.new(1.3, 0.12, 0.95), offset = at(0, 0.4, -0.8), color = rgb(255, 190, 30) },
	{ size = Vector3.new(0.22, 1.5, 1.5), offset = up(0.38), color = rgb(40, 40, 45), shape = "Cylinder" },
	{ size = Vector3.new(0.5, 0.3, 0.06), offset = at(0, 0.62, -0.72), color = rgb(250, 250, 250) },
})
hat("CasquetteHelice", "Casquette à hélice", "Rare", "shop", "🚁", {
	{ size = Vector3.new(1.4, 0.8, 1.4), offset = at(0, 0.55, 0), color = rgb(240, 60, 60), shape = "Ball" },
	{ size = Vector3.new(1.2, 0.12, 0.9), offset = at(0, 0.45, -0.75), color = rgb(60, 120, 240) },
	{ size = Vector3.new(0.12, 0.45, 0.12), offset = at(0, 1.05, 0), color = rgb(255, 220, 40) },
	{
		size = Vector3.new(2.2, 0.08, 0.3),
		offset = at(0, 1.28, 0) * CFrame.Angles(0, math.rad(30), 0),
		color = rgb(255, 220, 40),
	},
})
hat(
	"CouronneCarton",
	"Couronne en carton",
	"Epique",
	"shop",
	"👑",
	concat({
		{
			size = Vector3.new(0.5, 1.45, 1.45),
			offset = up(0.75),
			color = rgb(255, 200, 40),
			shape = "Cylinder",
			material = "Cardboard",
		},
	}, ring(1.1, 0.62, 5, 0.32, rgb(255, 200, 40), "Cardboard"), ring(0.75, 0.73, 5, 0.18, rgb(220, 40, 60), "Neon"))
)
hat("Sombrero", "Sombrero géant", "Epique", "shop", "🌵", {
	{
		size = Vector3.new(0.14, 3.8, 3.8),
		offset = up(0.6),
		color = rgb(220, 190, 80),
		shape = "Cylinder",
		material = "Fabric",
	},
	{
		size = Vector3.new(1.1, 1.3, 1.3),
		offset = up(1.1),
		color = rgb(220, 190, 80),
		shape = "Cylinder",
		material = "Fabric",
	},
	{ size = Vector3.new(0.25, 1.34, 1.34), offset = up(0.8), color = rgb(200, 40, 60), shape = "Cylinder" },
	{ size = Vector3.new(0.16, 3.82, 3.82), offset = up(0.58), color = rgb(40, 160, 80), shape = "Cylinder" },
})
hat("SardineTete", "Sardine sur la tête", "Epique", "shop", "🐟", {
	{
		size = Vector3.new(2.3, 0.75, 0.6),
		offset = at(0, 0.95, 0),
		color = rgb(170, 190, 210),
		shape = "Ball",
		material = "Metal",
	},
	{
		size = Vector3.new(0.1, 0.8, 0.6),
		offset = at(1.25, 1.0, 0) * CFrame.Angles(0, 0, math.rad(20)),
		color = rgb(120, 140, 170),
	},
	{ size = Vector3.one * 0.18, offset = at(-0.8, 1.05, -0.28), color = rgb(20, 20, 20), shape = "Ball" },
	{ size = Vector3.one * 0.18, offset = at(-0.8, 1.05, 0.28), color = rgb(20, 20, 20), shape = "Ball" },
})
hat("CornetFrites", "Cornet de frites", "Epique", "shop", "🍟", {
	{ size = Vector3.new(0.9, 1.1, 1.1), offset = up(0.95), color = rgb(220, 40, 40), shape = "Cylinder" },
	{ size = Vector3.new(0.2, 1.0, 0.2), offset = at(0, 1.6, 0), color = rgb(255, 210, 70) },
	{
		size = Vector3.new(0.2, 0.9, 0.2),
		offset = at(0.3, 1.55, 0.15) * CFrame.Angles(0, 0, math.rad(-12)),
		color = rgb(255, 210, 70),
	},
	{
		size = Vector3.new(0.2, 0.9, 0.2),
		offset = at(-0.3, 1.55, -0.1) * CFrame.Angles(0, 0, math.rad(14)),
		color = rgb(255, 210, 70),
	},
	{
		size = Vector3.new(0.2, 0.8, 0.2),
		offset = at(0.1, 1.5, -0.32) * CFrame.Angles(math.rad(12), 0, 0),
		color = rgb(255, 210, 70),
	},
	{
		size = Vector3.new(0.2, 0.85, 0.2),
		offset = at(-0.12, 1.52, 0.32) * CFrame.Angles(math.rad(-12), 0, 0),
		color = rgb(255, 210, 70),
	},
})
hat("HautDeFormeOr", "Haut-de-forme en or", "Legendaire", "shop", "🎩", {
	{
		size = Vector3.new(1.7, 1.3, 1.3),
		offset = up(1.3),
		color = rgb(255, 200, 50),
		shape = "Cylinder",
		material = "Foil",
	},
	{
		size = Vector3.new(0.1, 2.0, 2.0),
		offset = up(0.5),
		color = rgb(255, 200, 50),
		shape = "Cylinder",
		material = "Foil",
	},
	{ size = Vector3.new(0.28, 1.34, 1.34), offset = up(0.7), color = rgb(30, 30, 30), shape = "Cylinder" },
})
hat(
	"AureoleArtificier",
	"Auréole d'artificier",
	"Legendaire",
	"shop",
	"🎆",
	concat(ring(1.25, 0.8, 10, 0.3, rgb(255, 230, 80), "Neon"), ring(1.25, 0.8, 5, 0.18, rgb(255, 80, 60), "Neon"))
)

-- Exclusifs du passe de combat
hat(
	"BoueeCanard",
	"Bouée canard",
	"Rare",
	"pass",
	"🦆",
	concat(ring(0.75, 0.75, 12, 0.5, rgb(255, 220, 40)), {
		{ size = Vector3.one * 0.7, offset = at(0, 1.25, -0.75), color = rgb(255, 220, 40), shape = "Ball" },
		{ size = Vector3.new(0.4, 0.15, 0.4), offset = at(0, 1.2, -1.15), color = rgb(255, 140, 20) },
	})
)
hat("CasquetteMarin", "Casquette de matelot", "Rare", "pass", "⚓", {
	{ size = Vector3.new(0.45, 1.4, 1.4), offset = up(0.75), color = rgb(250, 250, 250), shape = "Cylinder" },
	{ size = Vector3.new(0.12, 1.5, 1.5), offset = up(0.98), color = rgb(40, 60, 140), shape = "Cylinder" },
})
hat("ChapeauCapitaine", "Bicorne de capitaine", "Epique", "pass", "🏴", {
	{ size = Vector3.new(2.6, 0.9, 0.7), offset = at(0, 0.95, 0), color = rgb(30, 30, 40), shape = "Ball" },
	{ size = Vector3.new(0.5, 0.5, 0.1), offset = at(0, 1.0, -0.35), color = rgb(255, 200, 50), material = "Foil" },
})
hat("CasqueScaphandre", "Casque de scaphandrier", "Epique", "pass", "🤿", {
	{
		size = Vector3.one * 2.0,
		offset = at(0, 0.15, 0),
		color = rgb(200, 230, 255),
		shape = "Ball",
		material = "Glass",
		transparency = 0.6,
	},
	{
		size = Vector3.new(0.3, 1.9, 1.9),
		offset = up(-0.75),
		color = rgb(200, 150, 60),
		shape = "Cylinder",
		material = "Metal",
	},
	{
		size = Vector3.new(0.12, 0.7, 0.7),
		offset = at(0, 0.2, -0.98) * CFrame.Angles(0, math.rad(90), 0),
		color = rgb(200, 150, 60),
		shape = "Cylinder",
		material = "Metal",
	},
})
hat(
	"CouronneCorail",
	"Couronne de corail",
	"Legendaire",
	"pass",
	"🪸",
	concat(ring(0.8, 0.65, 7, 0.45, rgb(255, 110, 150), "Neon"), ring(1.2, 0.5, 5, 0.35, rgb(255, 170, 200), "Neon"))
)

-- Cadeau de fin de tutoriel
hat("CasqueApprenti", "Casque d'apprenti", "Commun", "onboarding", "⛑️", {
	{
		size = Vector3.new(1.45, 0.9, 1.45),
		offset = at(0, 0.55, 0),
		color = rgb(255, 150, 30),
		shape = "Ball",
	},
	{ size = Vector3.new(0.15, 1.9, 1.9), offset = up(0.3), color = rgb(255, 150, 30), shape = "Cylinder" },
	{ size = Vector3.new(0.5, 0.3, 0.1), offset = at(0, 0.7, -0.72), color = rgb(255, 255, 255) },
})

-- Récompense du 7e jour de connexion
hat("BobPecheur", "Bob de pêcheur", "Rare", "login", "🎣", {
	{
		size = Vector3.new(0.7, 1.4, 1.4),
		offset = up(0.8),
		color = rgb(140, 150, 90),
		shape = "Cylinder",
		material = "Fabric",
	},
	{
		size = Vector3.new(0.18, 2.0, 2.0),
		offset = up(0.5),
		color = rgb(140, 150, 90),
		shape = "Cylinder",
		material = "Fabric",
	},
	{ size = Vector3.new(0.5, 0.1, 0.2), offset = at(0.5, 0.85, -0.6), color = rgb(255, 80, 40) },
})

----------------------------------------------------------------------
-- Peintures d'arme
----------------------------------------------------------------------
paint("RougePompier", "Rouge pompier", "Commun", "shop", rgb(220, 40, 40))
paint("VertPomme", "Vert pomme", "Commun", "shop", rgb(120, 210, 60))
paint("BleuLagon", "Bleu lagon", "Commun", "shop", rgb(40, 170, 220))
paint("RoseBonbon", "Rose bonbon", "Commun", "shop", rgb(255, 130, 190))
paint("NoirMat", "Noir mat", "Rare", "shop", rgb(35, 35, 40), "SmoothPlastic")
paint("BoisVerni", "Bois verni", "Rare", "shop", rgb(160, 100, 50), "Wood")
paint("Marbre", "Marbre de mairie", "Rare", "shop", rgb(235, 235, 240), "Marble")
paint("TolePlaque", "Tôle de chantier", "Rare", "shop", rgb(170, 175, 180), "DiamondPlate")
paint("Lave", "Coulée de lave", "Epique", "shop", rgb(255, 90, 30), "CrackedLava")
paint("Glace", "Glaçon", "Epique", "shop", rgb(170, 220, 255), "Ice")
paint("OrMassif", "Or massif", "Legendaire", "shop", rgb(255, 200, 50), "Foil")
paint("NeonMenthe", "Néon menthe", "Legendaire", "shop", rgb(80, 255, 180), "Neon")
paint("ChampDeForce", "Champ de force", "Legendaire", "shop", rgb(120, 140, 255), "ForceField")
paint("Rouille", "Vieille rouille", "Rare", "pass", rgb(150, 80, 40), "CorrodedMetal")
paint("Algues", "Algues", "Epique", "pass", rgb(50, 140, 70), "Grass")
paint("Nacre", "Nacre", "Epique", "pass", rgb(240, 230, 245), "Glass")
paint("Abysses", "Abysses", "Legendaire", "pass", rgb(20, 40, 120), "ForceField")

-- Une phrase d'ambiance par objet (fiche du Casier et de la boutique).
local DESCRIPTIONS: { [string]: string } = {
	Beret = "Le couvre-chef officiel des dockers qui se donnent un genre.",
	BonnetPompon = "Garde les oreilles au chaud et le pompon en l'air.",
	ChapeauPaille = "Pour se battre comme en vacances.",
	SeauPlage = "Il sent encore un peu le sable mouillé.",
	Antennes = "Captent très bien les radios de la foire.",
	ToqueChef = "Cuisson parfaite, deux fois dans l'huile.",
	CasqueViking = "Les cornes ne servent à rien, mais elles en jettent.",
	ConeChantier = "Attention, travaux sur ta tête.",
	CasquetteHelice = "Ne fait pas voler. On a vérifié.",
	CouronneCarton = "Roi ou reine de la galette, pour toujours.",
	Sombrero = "Assez d'ombre pour toute l'équipe.",
	SardineTete = "Fraîche du matin. Enfin, presque.",
	CornetFrites = "Croustillant, doré, et franchement trop grand.",
	HautDeFormeOr = "Le chic absolu sur un champ de bataille.",
	AureoleArtificier = "Des étincelles au-dessus de la tête, sans brûler les cheveux.",
	BoueeCanard = "Coin coin. On ne sait jamais, avec la mer.",
	CasquetteMarin = "Pour celles et ceux qui ont le pied marin.",
	ChapeauCapitaine = "Le port obéit à qui porte ce chapeau.",
	CasqueScaphandre = "Étanche, lourd, et très élégant.",
	CouronneCorail = "Remontée du fond du port, perle par perle.",
	CasqueApprenti = "Le premier casque de toute carrière qui pétarade.",
	CasquetteContremaitre = "La casquette des apprentis qui ont tout compris dès le premier jour.",
	BobPecheur = "Porte-bonheur pour la pêche aux sardines.",
	RougePompier = "Le rouge qui va plus vite.",
	VertPomme = "Acidulé à souhait.",
	BleuLagon = "Comme une journée sans nuages.",
	RoseBonbon = "Doux à l'œil, terrible au tir.",
	NoirMat = "Discret, sobre, efficace.",
	BoisVerni = "Vernie à la main par un vieil ébéniste.",
	Marbre = "Taillée dans les marches de la mairie.",
	TolePlaque = "Antidérapante, au cas où.",
	Lave = "Ne pas toucher sans gants.",
	Glace = "Garde ton arme au frais.",
	OrMassif = "Ça brille, donc c'est mieux.",
	NeonMenthe = "Se voit de l'autre bout de la carte.",
	ChampDeForce = "Une arme qui vibre d'énergie.",
	Rouille = "Elle a vécu, et elle tire encore.",
	Algues = "Remontée des profondeurs, encore humide.",
	Nacre = "L'intérieur d'un coquillage, en plus solide.",
	Abysses = "La couleur tout au fond de la mer.",
}
for _, item in items do
	item.Description = DESCRIPTIONS[item.Id] or ""
end

-- Nom affiché de la matière d'une peinture (jamais le nom technique Roblox).
Catalog.MaterialNames = {
	SmoothPlastic = "Mate",
	Wood = "Bois",
	Marble = "Marbre",
	DiamondPlate = "Tôle striée",
	CrackedLava = "Lave",
	Ice = "Glace",
	Foil = "Métal brillant",
	Neon = "Néon",
	ForceField = "Champ de force",
	CorrodedMetal = "Rouille",
	Grass = "Mousse",
	Glass = "Verre",
}

----------------------------------------------------------------------
-- Effets d'élimination et traînées (rapport attractivité, étape 2)
-- Effet : ce que voit tout le monde quand on élimine quelqu'un.
-- Traînée : ruban derrière le personnage quand il bouge (sauts, tyrolienne).
----------------------------------------------------------------------
local function effect(id: string, name: string, rarity: string, icon: string, style: string, colors: { Color3 })
	local item: Item = {
		Id = id,
		Name = name,
		Kind = "Effet",
		Rarity = rarity,
		Source = "shop",
		Icon = icon,
		Color = colors[1],
		Style = style,
		Colors = colors,
		Order = #items + 1,
	}
	table.insert(items, item)
	byId[id] = item
end

local function trail(id: string, name: string, rarity: string, icon: string, colors: { Color3 })
	local item: Item = {
		Id = id,
		Name = name,
		Kind = "Trainee",
		Rarity = rarity,
		Source = "shop",
		Icon = icon,
		Color = colors[1],
		Colors = colors,
		Order = #items + 1,
	}
	table.insert(items, item)
	byId[id] = item
end

Catalog.EffectStyles = { "Confettis", "Bulles", "Etoiles", "Sardines", "Frites", "Artifice" }

effect("EffetBulles", "Bulles de savon", "Commun", "🫧", "Bulles", { rgb(200, 235, 255), rgb(255, 255, 255) })
effect("EffetConfettis", "Confettis de fanfare", "Rare", "🎊", "Confettis", {
	rgb(230, 60, 60),
	rgb(255, 214, 40),
	rgb(60, 160, 240),
})
effect("EffetEtoiles", "Étoiles filantes", "Rare", "⭐", "Etoiles", { rgb(255, 220, 80), rgb(255, 255, 200) })
effect("EffetSardines", "Pluie de sardines", "Epique", "🐟", "Sardines", { rgb(170, 190, 210), rgb(90, 110, 140) })
effect("EffetFrites", "Frites volantes", "Epique", "🍟", "Frites", { rgb(250, 200, 70), rgb(230, 40, 40) })
effect("EffetAbysses", "Bulles des abysses", "Epique", "🌊", "Bulles", { rgb(30, 60, 140), rgb(80, 200, 255) })
effect("EffetArtifice", "Feu d'artifice", "Legendaire", "🎆", "Artifice", {
	rgb(255, 80, 160),
	rgb(80, 255, 200),
	rgb(255, 230, 60),
})

trail("TraineeBulles", "Traînée de bulles", "Commun", "🫧", { rgb(200, 235, 255), rgb(255, 255, 255) })
trail("TraineeFriture", "Fumée de friture", "Rare", "💨", { rgb(210, 200, 180), rgb(120, 110, 100) })
trail("TraineeKetchup", "Ketchup-moutarde", "Rare", "🌭", { rgb(220, 30, 30), rgb(255, 210, 40) })
trail("TraineeMaree", "Marée haute", "Epique", "🌊", { rgb(40, 120, 200), rgb(200, 240, 255) })
trail("TraineeEtincelles", "Étincelles", "Epique", "✨", { rgb(255, 240, 120), rgb(255, 120, 20) })
trail("TraineeArcEnCiel", "Arc-en-ciel", "Legendaire", "🌈", {
	rgb(255, 60, 60),
	rgb(255, 200, 40),
	rgb(60, 200, 90),
	rgb(60, 140, 255),
	rgb(170, 80, 240),
})

local NEW_DESCRIPTIONS: { [string]: string } = {
	EffetBulles = "Des bulles qui s'envolent en douceur.",
	EffetConfettis = "Toute la fanfare fête ton élimination.",
	EffetEtoiles = "Ta victime voit trente-six chandelles.",
	EffetSardines = "Il pleut des sardines sur ta victime.",
	EffetFrites = "Une barquette de frites qui explose.",
	EffetAbysses = "Des bulles remontées du fond du port.",
	EffetArtifice = "Une fusée, puis le bouquet final.",
	TraineeBulles = "Un sillage de bulles derrière toi.",
	TraineeFriture = "Ça sent la friterie quand tu passes.",
	TraineeKetchup = "Rouge et jaune, comme un bon hot-dog.",
	TraineeMaree = "La vague te suit partout.",
	TraineeEtincelles = "Tu fais des étincelles, au sens propre.",
	TraineeArcEnCiel = "Tous les regards sont sur toi.",
}
for id, text in NEW_DESCRIPTIONS do
	byId[id].Description = text
end

-- Dégradé d'une liste de couleurs (traînées, aperçus).
function Catalog.colorSequence(colors: { Color3 }): ColorSequence
	if #colors == 1 then
		return ColorSequence.new(colors[1])
	end
	local keys = {}
	for i, color in colors do
		table.insert(keys, ColorSequenceKeypoint.new((i - 1) / (#colors - 1), color))
	end
	return ColorSequence.new(keys)
end

----------------------------------------------------------------------
-- API
----------------------------------------------------------------------
Catalog.Items = items

function Catalog.get(id: any): Item?
	if typeof(id) ~= "string" then
		return nil
	end
	return byId[id]
end

-- Prix d'un objet de la boutique : { Coins = n?, Sardines = n? }, remisé si Vedette.
function Catalog.price(item: Item, featured: boolean?): { Coins: number?, Sardines: number? }
	local base = Config.Economy.Prices[item.Rarity] or {}
	local factor = if featured then 1 - Config.Economy.FeaturedDiscount else 1
	local function apply(n: number?): number?
		return if n then math.floor(n * factor / 10 + 0.5) * 10 else nil
	end
	return { Coins = apply(base.Coins), Sardines = apply(base.Sardines) }
end

local function shopPool(filter: ((Item) -> boolean)?): { Item }
	local pool = {}
	for _, item in items do
		if item.Source == "shop" and (not filter or filter(item)) then
			table.insert(pool, item)
		end
	end
	return pool
end

-- Vedette de la semaine : un objet Épique ou Légendaire, remisé.
function Catalog.featured(week: number): string
	local pool = shopPool(function(item)
		return RARITY_ORDER[item.Rarity] >= 3
	end)
	local rng = Random.new(week * 104729 + 7)
	return pool[rng:NextInteger(1, #pool)].Id
end

-- Boutique du jour : la même pour tous les joueurs, tirée à partir du numéro du jour.
-- Au moins un chapeau et une peinture ; jamais la Vedette en double.
function Catalog.dailyOffers(day: number, week: number): { string }
	local featured = Catalog.featured(week)
	local pool = shopPool(function(item)
		return item.Id ~= featured
	end)
	local rng = Random.new(day * 7919 + 13)
	local picked = {}
	local kinds = {}
	local count = math.min(Config.Economy.DailyOffers, #pool)
	local guard = 0
	while #picked < count and guard < 500 do
		guard += 1
		local item = pool[rng:NextInteger(1, #pool)]
		if not table.find(picked, item.Id) then
			-- Le dernier emplacement complète la sorte manquante.
			local missing = nil
			if #picked == count - 1 then
				if (kinds.Chapeau or 0) == 0 then
					missing = "Chapeau"
				elseif (kinds.Peinture or 0) == 0 then
					missing = "Peinture"
				end
			end
			if not missing or item.Kind == missing then
				table.insert(picked, item.Id)
				kinds[item.Kind] = (kinds[item.Kind] or 0) + 1
			end
		end
	end
	return picked
end

function Catalog.rarityRank(item: Item): number
	return RARITY_ORDER[item.Rarity] or 0
end

-- Texte d'une récompense { coins, sardines, passXp, item, classXp = { class, amount } }.
function Catalog.describe(reward: any): string
	if not reward then
		return ""
	end
	local parts = {}
	if reward.item then
		local item = byId[reward.item]
		if item then
			table.insert(parts, item.Icon .. " " .. item.Name)
		end
	end
	if reward.coins then
		table.insert(parts, reward.coins .. " 💰")
	end
	if reward.sardines then
		table.insert(parts, reward.sardines .. " 🐟")
	end
	if reward.plans then
		table.insert(parts, "+" .. reward.plans .. (if reward.plans > 1 then " plans d'arme" else " plan d'arme"))
	end
	if reward.passXp then
		table.insert(parts, "+" .. reward.passXp .. " XP de passe")
	end
	if reward.chests then
		for _, chestId in Config.Chests.Order do
			local count = reward.chests[chestId]
			local def = Config.Chests.Types[chestId]
			if count and count > 0 and def then
				table.insert(parts, "🎁 " .. def.Name .. (if count > 1 then " (" .. count .. ")" else ""))
			end
		end
	end
	if reward.classXp then
		table.insert(parts, "+" .. reward.classXp .. " XP de classe")
	end
	return table.concat(parts, " · ")
end

return Catalog
