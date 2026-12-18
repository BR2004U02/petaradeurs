--[[
	AdminXSF (serveur) : menu admin des armes XSF.

	Les 110 armes du catalogue XSF sont réalistes et n'entrent dans le jeu qu'après
	une vérification à la main. Ce service permet à un admin :
	- de lister toutes les armes XSF (catalogue + nos armes adaptées) ;
	- de s'en équiper pour l'essayer (XSF.SetLoadout) ou de l'ajouter à son inventaire (XSF.Give) ;
	- de la marquer « Validée », « Refusée » ou « À vérifier », avec une remarque ;
	- d'exporter les verdicts en texte, à recopier dans Config.VerificationXSF.

	Verdicts enregistrés dans le DataStore ArmesXSF_Verification_v1 (lieu publié) ;
	dans un fichier local ouvert dans Studio, ils restent en mémoire le temps de la partie.
	Admin : dans Studio, la personne devant l'écran ; en ligne, le créateur de
	l'expérience ou un Propriétaire de Config.Atelier.Owners.
]]

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local ArmesXSF = require(Shared:WaitForChild("ArmesXSF"))

local AdminXSF = {}

local MAGASIN = "ArmesXSF_Verification_v1"
local CLE = "statuts"

local api: any = nil
local statuts: { [string]: any } = {}
local persistance = "Memoire"
local magasin: DataStore? = nil

function AdminXSF.estAdmin(joueur: Player): boolean
	if RunService:IsStudio() then
		return true
	end
	if game.CreatorType == Enum.CreatorType.User and joueur.UserId == game.CreatorId then
		return true
	end
	return table.find(Config.Atelier.Owners, joueur.UserId) ~= nil
end

local function charger()
	local ok, resultat = pcall(function()
		magasin = DataStoreService:GetDataStore(MAGASIN)
		return (magasin :: DataStore):GetAsync(CLE)
	end)
	if ok then
		persistance = "DataStore"
		if type(resultat) == "table" then
			statuts = resultat
		end
	else
		magasin = nil
		warn(
			"[AdminXSF] verdicts gardés en mémoire seulement (DataStore indisponible : " .. tostring(resultat) .. ")"
		)
	end
end

local function sauver(nom: string)
	if not magasin then
		return
	end
	local entree = statuts[nom]
	task.spawn(function()
		local ok, err = pcall(function()
			(magasin :: DataStore):UpdateAsync(CLE, function(ancien)
				local t = if type(ancien) == "table" then ancien else {}
				t[nom] = entree
				return t
			end)
		end)
		if not ok then
			warn("[AdminXSF] verdict non enregistré : " .. tostring(err))
		end
	end)
end

local function dossierArmes(): Instance?
	local xsf = ReplicatedStorage:FindFirstChild("XSF")
	return xsf and xsf:FindFirstChild("Weapons")
end

local classes: { [string]: string } = {}
local function classeDe(arme: Instance): string
	if classes[arme.Name] then
		return classes[arme.Name]
	end
	local module = arme:FindFirstChild("Config")
	local classe = "?"
	if module and module:IsA("ModuleScript") then
		local ok, cfg = pcall(require, module)
		if ok and type(cfg) == "table" and type(cfg.Class) == "string" then
			classe = cfg.Class
		end
	end
	classes[arme.Name] = classe
	return classe
end

local function credit(nom: string): string
	local xsf = ReplicatedStorage:FindFirstChild("XSF")
	local modele = xsf and xsf:FindFirstChild("Assets") and xsf.Assets:FindFirstChild("GunModels")
	modele = modele and modele:FindFirstChild(nom)
	local c = modele and modele:GetAttribute("XSF_ModelCredit")
	return if type(c) == "string" then c else ""
end

local function liste(): { any }
	local sortie = {}
	local dossier = dossierArmes()
	if not dossier then
		return sortie
	end
	for _, arme in dossier:GetChildren() do
		local nom = arme.Name
		local e = statuts[nom]
		table.insert(sortie, {
			Nom = nom,
			Classe = classeDe(arme),
			Notre = ArmesXSF.estNotre(nom),
			NomJeu = if Config.Weapons[nom] then Config.Weapons[nom].Name else nil,
			Statut = ArmesXSF.statut(nom, statuts),
			Note = if type(e) == "table" and type(e.Note) == "string" then e.Note else "",
			Credit = credit(nom),
		})
	end
	table.sort(sortie, function(a, b)
		if a.Notre ~= b.Notre then
			return a.Notre
		end
		return a.Nom < b.Nom
	end)
	return sortie
end

-- Verdicts au format de Config.VerificationXSF (à recopier dans le code).
function AdminXSF.exporter(): string
	local noms = {}
	for nom, e in statuts do
		if type(e) == "table" and e.Statut ~= "AVerifier" then
			table.insert(noms, nom)
		end
	end
	table.sort(noms)
	local lignes = { "Config.VerificationXSF = {" }
	for _, nom in noms do
		local e = statuts[nom]
		local note = if type(e.Note) == "string" and e.Note ~= "" then string.format(", Note = %q", e.Note) else ""
		table.insert(lignes, string.format('\t["%s"] = { Statut = "%s"%s },', nom, e.Statut, note))
	end
	table.insert(lignes, "}")
	return table.concat(lignes, "\n")
end

local function existe(nom: any): boolean
	local dossier = dossierArmes()
	return type(nom) == "string" and dossier ~= nil and dossier:FindFirstChild(nom) ~= nil
end

local function vivant(joueur: Player): boolean
	local h = joueur.Character and joueur.Character:FindFirstChildOfClass("Humanoid")
	return h ~= nil and h.Health > 0
end

local function action(joueur: Player, quoi: any, nom: any, valeur: any): any
	if not AdminXSF.estAdmin(joueur) then
		return nil
	end
	if quoi == "liste" then
		return { Armes = liste(), Persistance = persistance, XSF = api ~= nil }
	elseif quoi == "exporter" then
		local texte = AdminXSF.exporter()
		print("[AdminXSF] verdicts à recopier dans Config.VerificationXSF :\n" .. texte)
		return texte
	end
	if not existe(nom) then
		return false, "Arme inconnue"
	end
	if quoi == "equiper" or quoi == "ajouter" then
		if not api then
			return false, "XSF n'est pas démarré (licence ?)"
		end
		if not vivant(joueur) then
			return false, "Réapparais d'abord"
		end
		local ok, err = pcall(function()
			if quoi == "equiper" then
				api.SetLoadout(joueur, { nom })
			else
				api.Give(joueur, nom)
			end
		end)
		return ok, if ok then nil else tostring(err)
	elseif quoi == "statut" then
		if type(valeur) ~= "string" or not table.find(ArmesXSF.Statuts, valeur) then
			return false, "Statut inconnu"
		end
		if ArmesXSF.estNotre(nom) then
			return false, "Nos armes n'ont pas besoin de vérification"
		end
		local e = if type(statuts[nom]) == "table" then statuts[nom] else {}
		e.Statut = valeur
		e.Par = joueur.UserId
		e.Quand = os.time()
		statuts[nom] = e
		sauver(nom)
		return true
	elseif quoi == "note" then
		if type(valeur) ~= "string" then
			return false, "Remarque invalide"
		end
		local e = if type(statuts[nom]) == "table" then statuts[nom] else { Statut = ArmesXSF.statut(nom, statuts) }
		e.Note = string.sub(valeur, 1, 200)
		statuts[nom] = e
		sauver(nom)
		return true
	end
	return false, "Action inconnue"
end

-- Verdicts actuels (pour le jeu : seules les armes validées peuvent y entrer).
function AdminXSF.statuts(): { [string]: any }
	return statuts
end

function AdminXSF.init(apiXSF: any)
	api = apiXSF
	charger()
	local remote = Instance.new("RemoteFunction")
	remote.Name = "AdminXSF"
	remote.OnServerInvoke = action
	remote.Parent = ReplicatedStorage
end

-- Pour les tests (Lune) : appelle une action comme le ferait le client.
AdminXSF._action = action

return AdminXSF
