--[[
	Armes du lieu d'essai du système FPS (fps_systeme). Mêmes valeurs que les
	armes du jeu (Config.Weapons.Fusil et Bouchons, Config.WeaponHolds), avec les
	noms de la bibliothèque FPS : on règle ici, puis on reporte dans le jeu.
]]

export type Arme = {
	Nom: string,
	Modele: string, -- ReplicatedStorage.Assets.Armes.<Modele>.Commun
	Gabarit: string, -- ReplicatedStorage.Assets.Rigs.<Gabarit>
	Echelle: number,
	Ancrage: Vector3, -- position du gabarit devant la caméra
	Rotation: Vector3?, -- degrés
	DecalageGabarit: Vector3, -- notre poignée dans le repère du gabarit
	Mire: Vector3?, -- ligne de mire (repère de l'arme, avant l'échelle)
	DistanceMire: number?,
	Visee: boolean,
	FovVisee: number?,
	DureeVisee: number?,
	DispersionVisee: number?, -- multiplicateur en visant
	ReculVisee: number?,
	Degats: number,
	MultiplicateurTete: number,
	Portee: number,
	Son: string,
	-- FPS/Tir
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

local Armes: { [string]: Arme } = {
	Fusil = {
		Nom = "Fusil d'assaut",
		Modele = "Fusil",
		Gabarit = "Fusil",
		Echelle = 1.0,
		Ancrage = Vector3.new(0.9, -1.3, -1.3),
		DecalageGabarit = Vector3.new(0, 0.06, 0.36),
		Mire = Vector3.new(0, 0.43, 0.15),
		DistanceMire = 0.55,
		Visee = true,
		FovVisee = 55,
		DureeVisee = 0.16,
		DispersionVisee = 0.35,
		ReculVisee = 0.7,
		Degats = 20,
		MultiplicateurTete = 1.5,
		Portee = 400,
		Son = "Tir_Fusil",
		Cadence = 10,
		Chargeur = 30,
		Rechargement = 2.0,
		Automatique = true,
		DispersionLibre = 4,
		DispersionParTir = 0.35,
		DispersionMax = 2.5,
		DispersionRetour = 0.25,
		ReculVertical = 0.55,
		ReculHorizontal = 0.12,
	},
	Pistolet = {
		Nom = "Pistolet à bouchons",
		Modele = "Bouchons",
		Gabarit = "Pistolet",
		Echelle = 0.936,
		Ancrage = Vector3.new(0.9, -1.3, -1.3),
		Rotation = Vector3.new(0, 6, 0),
		DecalageGabarit = Vector3.new(0, 0, 0.58),
		Visee = false,
		Degats = 20,
		MultiplicateurTete = 1.5,
		Portee = 250,
		Son = "Tir_Pistolet",
		Cadence = 6,
		Chargeur = 12,
		Rechargement = 1.4,
		Automatique = false,
		DispersionLibre = 3,
		DispersionParTir = 0.4,
		DispersionMax = 2,
		DispersionRetour = 0.3,
		ReculVertical = 0.6,
		ReculHorizontal = 0.25,
	},
}

-- Ordre des touches 1, 2…
local Ordre = { "Fusil", "Pistolet" }

-- Sons : tirs, et marqueurs des animations des gabarits (<Gabarit>_<nom>).
local Sons = {
	Tir_Fusil = { Id = "rbxasset://sounds/paintball.wav", Volume = 0.6, Pitch = 0.9 },
	Tir_Pistolet = { Id = "rbxasset://sounds/paintball.wav", Volume = 0.5, Pitch = 1.3 },
	Fusil_MagOut = { Id = "rbxassetid://17682717977", Volume = 0.5, Pitch = 1 },
	Fusil_MagIn = { Id = "rbxassetid://17682720701", Volume = 0.5, Pitch = 1 },
	Fusil_Charger = { Id = "rbxassetid://17682723174", Volume = 0.5, Pitch = 1 },
	Fusil_Equip = { Id = "rbxassetid://17682721374", Volume = 0.25, Pitch = 1 },
	Pistolet_MagOut = { Id = "rbxassetid://17682718926", Volume = 0.5, Pitch = 1 },
	Pistolet_MagIn = { Id = "rbxassetid://17682720424", Volume = 0.5, Pitch = 1 },
	Pistolet_Equip = { Id = "rbxassetid://17682721729", Volume = 0.25, Pitch = 1 },
	Touche = { Id = "rbxasset://sounds/clickfast.wav", Volume = 0.5, Pitch = 1.6 },
	Tete = { Id = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.6, Pitch = 1.3 },
}

return { Armes = Armes, Ordre = Ordre, Sons = Sons }
