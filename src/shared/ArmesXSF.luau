--[[
	ArmesXSF : nos armes (Config.Weapons) adaptées au système XSF.

	- Chaque arme listée dans Config.ArmesXSF a un dossier XSF
	  (xsf/ReplicatedStorage/XSF/Weapons/<Id>/) dont les deux modules se contentent
	  d'appeler ArmesXSF.config et ArmesXSF.anims : les chiffres restent dans
	  Config.Weapons (modifiables dans l'Atelier), rien n'est recopié.
	- Animations : celles de l'arme XSF « Base » (ex. M4A1 pour le Fusil à rivets).
	- Modèle 3D : le nôtre (WeaponModels : modèle importé ou pièces Roblox),
	  converti par FPS/ModeleXSF au démarrage du serveur.
	- Armes du catalogue XSF (110 armes réalistes) : elles n'entrent dans le jeu
	  qu'une fois « Validée » dans le menu admin (vérification manuelle par BRU).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(script.Parent.Config)

local ArmesXSF = {}

ArmesXSF.Statuts = { "AVerifier", "Validee", "Refusee" }

local function bibliotheque(nom: string): any
	return require(
		ReplicatedStorage:WaitForChild("Bibliotheques"):WaitForChild("FPS"):WaitForChild(nom) :: ModuleScript
	)
end

-- Fiche XSF d'une de nos armes (appelée par Weapons.<Id>.Config côté XSF).
function ArmesXSF.config(id: string): { [string]: any }
	local fiche = Config.Weapons[id]
	local x = Config.ArmesXSF[id]
	assert(fiche and x, "ArmesXSF : arme inconnue " .. tostring(id))
	return bibliotheque("ConversionXSF").convertir(fiche, {
		Classe = x.Classe,
		Reserve = x.Reserve,
		VitesseBalle = x.VitesseBalle,
		ModeleProjectile = x.ModeleProjectile,
	})
end

-- Animations d'une de nos armes : celles de son arme XSF de base.
function ArmesXSF.anims(dossier: Instance): any
	local x = Config.ArmesXSF[dossier.Name]
	assert(x, "ArmesXSF : arme inconnue " .. dossier.Name)
	local base = (dossier.Parent :: Instance):WaitForChild(x.Base)
	return require(base:WaitForChild("Anims") :: ModuleScript)
end

-- Échelle du modèle : prise du jeu (WeaponHolds.Scale) × Taille propre à XSF.
function ArmesXSF.echelle(id: string): number
	local prise = Config.WeaponHolds[id]
	local x = Config.ArmesXSF[id]
	return (if prise and prise.Scale then prise.Scale else 1) * (if x and x.Taille then x.Taille else 1)
end

-- Serveur : modèles XSF de toutes nos armes adaptées, prêts pour PontXSF.demarrer.
function ArmesXSF.modeles(): { [string]: Model }
	local WeaponModels = require(script.Parent.WeaponModels)
	local ModeleXSF = bibliotheque("ModeleXSF")
	local sortie = {}
	for id, x in Config.ArmesXSF do
		local fiche = Config.Weapons[id]
		if fiche then
			local brut = WeaponModels.build(id, fiche, { rarity = x.Rarete or "Commun", scale = ArmesXSF.echelle(id) })
			sortie[id] = ModeleXSF.depuisOffsets(brut, { nom = id, classe = x.Classe })
			brut:Destroy()
		end
	end
	return sortie
end

-- Soins des armes qui soignent les alliés (Lance-pansements) : { [Id] = points }.
function ArmesXSF.soins(): { [string]: number }
	local sortie = {}
	for id in Config.ArmesXSF do
		local fiche = Config.Weapons[id]
		if fiche and fiche.Heal then
			sortie[id] = fiche.Heal
		end
	end
	return sortie
end

-- Est-ce une de nos armes (et pas une arme du catalogue XSF) ?
function ArmesXSF.estNotre(nom: string): boolean
	return Config.ArmesXSF[nom] ~= nil
end

--[[
	Statut de vérification d'une arme du catalogue XSF. statuts = ceux enregistrés
	par le menu admin (DataStore), qui passent avant Config.VerificationXSF.
]]
function ArmesXSF.statut(nom: string, statuts: { [string]: any }?): string
	if ArmesXSF.estNotre(nom) then
		return "Validee"
	end
	local e = statuts and statuts[nom]
	if type(e) == "table" and table.find(ArmesXSF.Statuts, e.Statut) then
		return e.Statut
	end
	local defaut = Config.VerificationXSF[nom]
	if defaut and table.find(ArmesXSF.Statuts, defaut.Statut) then
		return defaut.Statut
	end
	return "AVerifier"
end

-- Une arme peut entrer dans le jeu (classes, boutique, butin) seulement si validée.
function ArmesXSF.introduisible(nom: string, statuts: { [string]: any }?): boolean
	return ArmesXSF.statut(nom, statuts) == "Validee"
end

return ArmesXSF
