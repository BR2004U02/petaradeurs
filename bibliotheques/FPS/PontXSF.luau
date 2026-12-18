--[[
	PontXSF (serveur) : démarre XSF et relie le reste du code (capacités, jeu,
	lieu d'essai) à son API serveur (ServerScriptService.XSF.Server).

	Démarrage : le script « Main » d'XSF est livré désactivé dans le dépôt
	(xsf/ServerScriptService/XSF/Main.rbxm). PontXSF.demarrer range d'abord nos
	modèles d'armes dans ReplicatedStorage.XSF.Assets.GunModels, puis active Main :
	XSF trouve ainsi nos armes dès son lancement.

	Toutes les fonctions marchent aussi sans XSF (jeu actuel) : elles retombent
	sur le comportement Roblox normal ou ne font rien.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local PontXSF = {}

local api: any = nil

-- XSF est-il démarré dans ce serveur ?
function PontXSF.actif(): boolean
	return api ~= nil
end

-- L'API serveur d'XSF (nil s'il n'est pas démarré).
function PontXSF.api(): any
	return api
end

--[[
	demarrer(modeles) : modeles = { [nom] = Model } prêts pour XSF (ModeleXSF).
	Rend l'API serveur d'XSF, ou nil si XSF n'est pas installé dans ce lieu.
]]
function PontXSF.demarrer(modeles: { [string]: Model }?): any
	if api then
		return api
	end
	local partage = ReplicatedStorage:FindFirstChild("XSF")
	local serveur = ServerScriptService:FindFirstChild("XSF")
	if not partage or not serveur then
		warn("[PontXSF] XSF n'est pas installé dans ce lieu (ReplicatedStorage.XSF / ServerScriptService.XSF)")
		return nil
	end
	local dossier = partage:WaitForChild("Assets"):WaitForChild("GunModels")
	for nom, modele in modeles or {} do
		local ancien = dossier:FindFirstChild(nom)
		if ancien then
			ancien:Destroy()
		end
		modele.Name = nom
		modele.Parent = dossier
	end
	local main = serveur:FindFirstChild("Main")
	if main and main:IsA("Script") then
		main.Enabled = true
	end
	task.wait() -- Main démarre avant nous (licence, services d'XSF)
	api = require(serveur:WaitForChild("Server") :: ModuleScript)
	return api
end

----------------------------------------------------------------------
-- Pont pour les capacités
----------------------------------------------------------------------

-- Dégâts passés par XSF (fil des éliminations, marqueurs de touche, anti-triche)
-- quand il est démarré, sinon dégâts Roblox normaux.
function PontXSF.degats(humanoid: Humanoid, montant: number, attaquant: Player?, arme: string?, origine: Vector3?)
	if api then
		return api.Damage(humanoid, montant, attaquant, "Torso", { from = origine, weapon = arme })
	end
	humanoid:TakeDamage(montant)
	return nil
end

-- Un déplacement qu'XSF ne voit pas (bond, grappin, saut-fusée, poussée) ne doit
-- pas compter comme de la triche : on prévient XSF juste avant.
function PontXSF.autoriserMouvement(joueur: Player?)
	if api and joueur then
		api.AllowMovement(joueur)
	end
end

-- Pièce qui arrête toutes les balles d'XSF (bouclier-barrique) : XSF la traite
-- comme une vitre blindée (elle se fissure mais ne laisse rien passer).
function PontXSF.bouclier(piece: BasePart)
	piece:SetAttribute("XSF_Glass", "Bulletproof")
end

-- Explosion d'XSF (dégâts de zone, souffle, vitres) ; sans XSF, rien.
function PontXSF.explosion(position: Vector3, rayon: number, degats: number, attaquant: Player?, arme: string?)
	if api then
		api.Explode(position, { Radius = rayon, Damage = degats }, attaquant, arme)
	end
end

--[[
	soins(armes, estAllie) : les tirs de ces armes (ex. Lance-pansements) soignent
	les alliés au lieu de les blesser. armes = { [nom] = points de soin }.
	estAllie(attaquant, humanoid) -> boolean. Passe par GameConfig.Damage.Modify.
	Note : avec FriendlyFire = false, XSF peut écarter un tir allié avant cette
	fonction ; le soin des alliés se vérifie donc en partie à plusieurs.
]]
function PontXSF.soins(armes: { [string]: number }, estAllie: (Player?, Humanoid) -> boolean)
	if not api then
		return
	end
	local degats = api.Config.Damage
	if type(degats) ~= "table" then
		return
	end
	local precedent = degats.Modify
	degats.Modify = function(humanoid: Humanoid, montant: number, info: any)
		local soin = info and info.weapon and armes[info.weapon]
		if soin and estAllie(info.attacker, humanoid) then
			humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + soin)
			return 0
		end
		if precedent then
			return precedent(humanoid, montant, info)
		end
		return montant
	end
end

return PontXSF
