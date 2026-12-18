--[[
	Lieu d'essai du système de combat XSF (fps.project.json → fps_systeme.rbxlx).

	Carte : XSF_TestMap (maison à nettoyer, stand de tir jusqu'à 150 studs,
	parcours d'escalade, murs à traverser, mannequins, zone d'explosifs).
	Au démarrage : nos armes (Config.ArmesXSF) sont converties pour XSF, puis XSF
	démarre (PontXSF). Le menu admin (F7) donne n'importe quelle arme XSF et
	enregistre les verdicts de vérification. Deux capacités d'essai passent par
	le pont XSF : Ruade (E) et Bouclier-barrique (H).

	À activer dans Studio : Paramètres du jeu > Sécurité > Autoriser les requêtes
	HTTP (XSF vérifie sa licence en ligne ; le projet Rojo le règle déjà).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Debris = game:GetService("Debris")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local ArmesXSF = require(ReplicatedStorage.Shared:WaitForChild("ArmesXSF"))
local PontXSF = require(ReplicatedStorage:WaitForChild("Bibliotheques"):WaitForChild("FPS"):WaitForChild("PontXSF"))
local AdminXSF = require(ServerScriptService:WaitForChild("AdminXSF"))

-- Armes données à chaque apparition (le reste : menu admin F7).
local EQUIPEMENT = { "Fusil", "Piston", "Petards", "Bouchons", "Poele" }

----------------------------------------------------------------------
-- Capacités d'essai (réseau créé avant le démarrage d'XSF : le client l'attend)
----------------------------------------------------------------------
local capacite = Instance.new("RemoteFunction")
capacite.Name = "EssaiCapacite"
capacite.Parent = ReplicatedStorage

----------------------------------------------------------------------
-- Démarrage d'XSF avec nos armes
----------------------------------------------------------------------
local debut = os.clock()
local api = PontXSF.demarrer(ArmesXSF.modeles())
print(string.format("[Essai] XSF démarré en %.2f s avec nos armes", os.clock() - debut))
AdminXSF.init(api)
PontXSF.soins(ArmesXSF.soins(), function(attaquant: Player?, humanoid: Humanoid): boolean
	local cible = Players:GetPlayerFromCharacter(humanoid.Parent)
	return attaquant ~= nil
		and cible ~= nil
		and attaquant ~= cible
		and attaquant.Team ~= nil
		and attaquant.Team == cible.Team
end)

local function equiper(joueur: Player)
	if not api then
		return
	end
	task.defer(function()
		local ok, err = pcall(api.SetLoadout, joueur, EQUIPEMENT)
		if not ok then
			warn("[Essai] équipement refusé : " .. tostring(err))
		end
	end)
end

Players.PlayerAdded:Connect(function(joueur)
	joueur.CharacterAdded:Connect(function()
		equiper(joueur)
	end)
end)

----------------------------------------------------------------------
-- Capacités : le client se déplace lui-même ; le serveur tient la recharge,
-- prévient XSF (pas de soupçon de triche) et pose le bouclier.
----------------------------------------------------------------------
local pretA: { [Player]: { [string]: number } } = {}

local function barrique(racine: BasePart, humanoid: Humanoid)
	local def = Config.Abilities.Barrique
	local devant = racine.CFrame.LookVector * Vector3.new(1, 0, 1)
	devant = if devant.Magnitude > 0.1 then devant.Unit else Vector3.new(0, 0, -1)
	local pieds = racine.Position - Vector3.new(0, humanoid.HipHeight + racine.Size.Y / 2, 0)
	local centre = pieds + devant * def.Distance + Vector3.new(0, def.Size.Y / 2, 0)
	local droite = devant:Cross(Vector3.yAxis)
	local bouclier = Instance.new("Model")
	bouclier.Name = "BouclierBarrique"
	for i = -1, 1 do
		local p = Instance.new("Part")
		p.Name = "Tonneau"
		p.Shape = Enum.PartType.Cylinder
		p.Size = Vector3.new(def.Size.Y, def.Size.X / 3, def.Size.X / 3)
		local c = centre + droite * i * (def.Size.X / 3)
		p.CFrame = CFrame.lookAt(c, c + devant) * CFrame.Angles(0, 0, math.rad(90))
		p.Anchored = true
		p.Material = Enum.Material.WoodPlanks
		p.Color = Color3.fromRGB(150, 100, 60)
		PontXSF.bouclier(p)
		p.Parent = bouclier
	end
	bouclier.Parent = workspace
	Debris:AddItem(bouclier, def.Lifetime)
end

capacite.OnServerInvoke = function(joueur: Player, nom: any): boolean
	if nom ~= "Ruade" and nom ~= "Barrique" then
		return false
	end
	local personnage = joueur.Character
	local humanoid = personnage and personnage:FindFirstChildOfClass("Humanoid")
	local racine = personnage and personnage:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not racine or not racine:IsA("BasePart") then
		return false
	end
	local t = os.clock()
	local recharges = pretA[joueur] or {}
	pretA[joueur] = recharges
	if t < (recharges[nom] or 0) - 0.3 then
		return false
	end
	recharges[nom] = t + Config.Abilities[nom].Cooldown
	if nom == "Ruade" then
		PontXSF.autoriserMouvement(joueur)
	else
		barrique(racine, humanoid)
	end
	return true
end

Players.PlayerRemoving:Connect(function(joueur)
	pretA[joueur] = nil
end)
