--[[
	Lieu d'essai du système FPS : un stand de tir et des mannequins. Le serveur
	vérifie chaque tir avec FPS/Validation (cadence, chargeur, historique des
	positions), comme le fera le jeu.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local FPS = ReplicatedStorage:WaitForChild("Bibliotheques"):WaitForChild("FPS")
local Validation = require(FPS:WaitForChild("Validation"))
local Donnees = require(ReplicatedStorage:WaitForChild("Essai"):WaitForChild("Armes"))

local TOLERANCE_ORIGINE = 14 -- studs entre la tête du tireur et l'origine du tir
local REAPPARITION = 2 -- secondes

----------------------------------------------------------------------
-- Réseau
----------------------------------------------------------------------
local reseau = Instance.new("Folder")
reseau.Name = "EssaiReseau"
local function remote(nom: string): RemoteEvent
	local r = Instance.new("RemoteEvent")
	r.Name = nom
	r.Parent = reseau
	return r
end
local tirRemote = remote("Tir")
local changerRemote = remote("Changer")
local impactRemote = remote("Impact")
reseau.Parent = ReplicatedStorage

----------------------------------------------------------------------
-- Stand de tir
----------------------------------------------------------------------
local decor = Instance.new("Folder")
decor.Name = "Stand"
decor.Parent = workspace

local function bloc(nom: string, taille: Vector3, cf: CFrame, couleur: Color3, materiau: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Name = nom
	p.Anchored = true
	p.Size = taille
	p.CFrame = cf
	p.Color = couleur
	p.Material = materiau or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = decor
	return p
end

bloc("Sol", Vector3.new(220, 2, 220), CFrame.new(0, -1, 0), Color3.fromRGB(196, 170, 120), Enum.Material.Sand)
-- Repères de distance tous les 10 studs, devant le joueur (vers -Z).
for d = 10, 100, 10 do
	bloc("Repere" .. d, Vector3.new(30, 0.05, 0.4), CFrame.new(0, 0.03, -d), Color3.fromRGB(255, 255, 255))
end
-- Abris et caisses pour tester les tirs bloqués.
bloc("Muret", Vector3.new(10, 4, 1), CFrame.new(-12, 2, -25), Color3.fromRGB(150, 150, 160), Enum.Material.Concrete)
bloc("Caisse", Vector3.new(5, 5, 5), CFrame.new(12, 2.5, -35), Color3.fromRGB(176, 120, 70), Enum.Material.WoodPlanks)
bloc(
	"Mur du fond",
	Vector3.new(120, 30, 2),
	CFrame.new(0, 15, -110),
	Color3.fromRGB(120, 140, 170),
	Enum.Material.Concrete
)

local apparition = Instance.new("SpawnLocation")
apparition.Name = "Depart"
apparition.Anchored = true
apparition.Size = Vector3.new(8, 1, 8)
apparition.CFrame = CFrame.new(0, 0.5, 8)
apparition.Transparency = 0.5
apparition.Duration = 0
apparition.Parent = decor

----------------------------------------------------------------------
-- Mannequins : immobiles ou qui vont et viennent (compensation du ping)
----------------------------------------------------------------------
type Cible = {
	modele: Model,
	humanoid: Humanoid,
	racine: BasePart,
	tete: BasePart,
	historique: Validation.Historique,
	depart: CFrame,
	amplitude: number,
	vitesse: number,
}

local cibles: { [Model]: Cible } = {}

local function creerMannequin(nom: string, position: Vector3, amplitude: number, vitesse: number)
	local description = Instance.new("HumanoidDescription")
	local modele = Players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R15)
	modele.Name = nom
	local humanoid = modele:FindFirstChildOfClass("Humanoid") :: Humanoid
	local racine = modele:FindFirstChild("HumanoidRootPart") :: BasePart
	local tete = modele:FindFirstChild("Head") :: BasePart
	humanoid.MaxHealth = 150
	humanoid.Health = 150
	humanoid.BreakJointsOnDeath = false
	humanoid.RequiresNeck = false
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOn
	local depart = CFrame.new(position) * CFrame.Angles(0, 0, 0)
	modele:PivotTo(depart)
	racine.Anchored = true
	modele:SetAttribute("Mannequin", true)
	modele.Parent = workspace
	cibles[modele] = {
		modele = modele,
		humanoid = humanoid,
		racine = racine,
		tete = tete,
		historique = Validation.historique(),
		depart = racine.CFrame,
		amplitude = amplitude,
		vitesse = vitesse,
	}
end

creerMannequin("Mannequin 10 m", Vector3.new(-6, 3, -10), 0, 0)
creerMannequin("Mannequin 25 m", Vector3.new(4, 3, -25), 0, 0)
creerMannequin("Mannequin 40 m (mobile)", Vector3.new(0, 3, -40), 10, 0.6)
creerMannequin("Mannequin 60 m", Vector3.new(-10, 3, -60), 0, 0)
creerMannequin("Mannequin 80 m (mobile)", Vector3.new(8, 3, -80), 14, 0.4)

RunService.Heartbeat:Connect(function()
	local t = os.clock()
	for _, c in cibles do
		if c.amplitude > 0 then
			c.racine.CFrame = c.depart * CFrame.new(math.sin(t * c.vitesse * math.pi) * c.amplitude, 0, 0)
		end
		Validation.noter(c.historique, t, c.racine.Position, c.tete.Position)
	end
end)

----------------------------------------------------------------------
-- Tirs des joueurs
----------------------------------------------------------------------
type Joueur = { arme: string, tireur: Validation.Tireur }
local joueurs: { [Player]: Joueur } = {}

Players.PlayerAdded:Connect(function(player)
	joueurs[player] = { arme = Donnees.Ordre[1], tireur = Validation.tireur() }
end)
Players.PlayerRemoving:Connect(function(player)
	joueurs[player] = nil
end)

changerRemote.OnServerEvent:Connect(function(player, arme: any)
	local j = joueurs[player]
	if j and typeof(arme) == "string" and Donnees.Armes[arme] then
		j.arme = arme
		Validation.changerArme(j.tireur)
	end
end)

local function blesser(c: Cible, degats: number): boolean
	if c.humanoid.Health <= 0 then
		return false
	end
	c.humanoid.Health = math.max(0, c.humanoid.Health - degats)
	if c.humanoid.Health > 0 then
		return false
	end
	task.delay(REAPPARITION, function()
		c.humanoid.Health = c.humanoid.MaxHealth
	end)
	return true
end

tirRemote.OnServerEvent:Connect(function(player, origine: any, direction: any, cible: any, tete: any)
	local j = joueurs[player]
	local personnage = player.Character
	local teteTireur = personnage and personnage:FindFirstChild("Head")
	if not j or not teteTireur or not teteTireur:IsA("BasePart") then
		return
	end
	if typeof(origine) ~= "Vector3" or typeof(direction) ~= "Vector3" then
		return
	end
	if origine ~= origine or direction ~= direction then
		return -- NaN
	end
	local longueur = direction.Magnitude
	if longueur < 0.9 or longueur > 1.1 then
		return
	end
	direction = direction.Unit
	if (origine - teteTireur.Position).Magnitude > TOLERANCE_ORIGINE then
		return
	end
	local arme = Donnees.Armes[j.arme]
	local t = os.clock()
	if not Validation.accepterTir(j.tireur, arme, t) then
		return
	end
	local c = if typeof(cible) == "Instance" then cibles[cible :: any] else nil
	if not c or c.humanoid.Health <= 0 then
		return
	end
	local actuel = { t = t, corps = c.racine.Position, tete = c.tete.Position }
	local verdict = Validation.verifierImpact(c.historique, actuel, origine, direction, t, tete == true)
	if not verdict.touche or verdict.distance > arme.Portee then
		return
	end
	-- Ligne de vue : rien de solide entre l'origine et la cible.
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { decor }
	local obstacle = workspace:Raycast(origine, direction * verdict.distance, params)
	if obstacle and (obstacle.Position - origine).Magnitude < verdict.distance - 2.5 then
		return
	end
	local degats = arme.Degats * (if verdict.tete then arme.MultiplicateurTete else 1)
	local tue = blesser(c, degats)
	impactRemote:FireClient(player, c.modele, degats, verdict.tete, tue)
end)
