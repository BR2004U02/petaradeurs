--[[
	AbilityService : effets serveur des capacités qui touchent les autres.
	- Barrique (Gros Calibre) : bouclier qui arrête les tirs pendant 6 s.
	- PiqueNique (Docteur Rustine) : zone au sol qui soigne les alliés.
	- SautFusee (Boumboum) : projette et blesse les ennemis proches.
	- Furtif (Fouine) : invisibilité de 2 s (le mouvement est fait par le client).
	Ruade et Perchoir ne demandent rien au serveur en dehors du temps de recharge.
]]

local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local WeaponMath = require(Shared.WeaponMath)
local Combatants = require(script.Parent.Combatants)
-- Pont vers le système de combat XSF (refonte en cours) : sans XSF, ne fait rien.
local PontXSF = require(ReplicatedStorage:WaitForChild("Bibliotheques"):WaitForChild("FPS"):WaitForChild("PontXSF"))

local AbilityService = {}

local knockbackRemote = Net.get("Knockback")

local function deployables(): Folder
	local folder = workspace:FindFirstChild("Deployables")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "Deployables"
		folder.Parent = workspace
	end
	return folder :: Folder
end

local function teamColor(team: string): Color3
	local def = Config.Teams[team]
	return if def then def.Color else Color3.fromRGB(200, 200, 200)
end

----------------------------------------------------------------------
-- Bouclier-barrique
----------------------------------------------------------------------
local function barrique(info: Combatants.Info)
	local def = Config.Abilities.Barrique
	local look = info.root.CFrame.LookVector * Vector3.new(1, 0, 1)
	if look.Magnitude < 0.1 then
		look = Vector3.new(0, 0, -1)
	end
	look = look.Unit
	local feet = info.root.Position - Vector3.new(0, info.humanoid.HipHeight + info.root.Size.Y / 2, 0)
	local center = feet + look * def.Distance + Vector3.new(0, def.Size.Y / 2, 0)
	local shield = Instance.new("Model")
	shield.Name = "BouclierBarrique"
	-- Trois tonneaux côte à côte : ils bloquent les balles comme un mur.
	for i = -1, 1 do
		local barrel = Instance.new("Part")
		barrel.Name = "Tonneau"
		barrel.Shape = Enum.PartType.Cylinder
		barrel.Size = Vector3.new(def.Size.Y, def.Size.X / 3, def.Size.X / 3)
		local right = look:Cross(Vector3.yAxis)
		barrel.CFrame = CFrame.lookAt(
			center + right * i * (def.Size.X / 3),
			center + right * i * (def.Size.X / 3) + look
		) * CFrame.Angles(0, 0, math.rad(90))
		barrel.Anchored = true
		barrel.Material = Enum.Material.SmoothPlastic
		barrel.Color = Color3.fromRGB(150, 100, 60)
		PontXSF.bouclier(barrel) -- arrête aussi les balles d'XSF
		barrel.Parent = shield
		local hoop = Instance.new("Part")
		hoop.Name = "Cerclage"
		hoop.Shape = Enum.PartType.Cylinder
		hoop.Size = Vector3.new(0.5, def.Size.X / 3 + 0.2, def.Size.X / 3 + 0.2)
		hoop.CFrame = barrel.CFrame
		hoop.Anchored = true
		hoop.CanCollide = false
		hoop.CanQuery = false
		hoop.Material = Enum.Material.SmoothPlastic
		hoop.Color = teamColor(info.team)
		hoop.Parent = shield
	end
	shield.Parent = deployables()
	Debris:AddItem(shield, def.Lifetime)
end

----------------------------------------------------------------------
-- Pique-nique (zone de soin)
----------------------------------------------------------------------
type Picnic = { position: Vector3, team: string, healer: Combatants.Info, untilT: number }
local picnics: { Picnic } = {}

local function piqueNique(info: Combatants.Info)
	local def = Config.Abilities.PiqueNique
	local feet = info.root.Position - Vector3.new(0, info.humanoid.HipHeight + info.root.Size.Y / 2, 0)
	local blanket = Instance.new("Part")
	blanket.Name = "NappePiqueNique"
	blanket.Shape = Enum.PartType.Cylinder
	blanket.Size = Vector3.new(0.2, def.Radius * 2, def.Radius * 2)
	blanket.CFrame = CFrame.new(feet + Vector3.new(0, 0.15, 0)) * CFrame.Angles(0, 0, math.rad(90))
	blanket.Anchored = true
	blanket.CanCollide = false
	blanket.CanQuery = false
	blanket.CanTouch = false
	blanket.Material = Enum.Material.SmoothPlastic
	blanket.Color = teamColor(info.team):Lerp(Color3.new(1, 1, 1), 0.5)
	blanket.Transparency = 0.25
	blanket.Parent = deployables()
	local basket = Instance.new("Part")
	basket.Name = "Panier"
	basket.Size = Vector3.new(2, 1.4, 1.4)
	basket.CFrame = CFrame.new(feet + Vector3.new(0, 0.7, 0))
	basket.Anchored = true
	basket.CanCollide = false
	basket.CanQuery = false
	basket.Material = Enum.Material.SmoothPlastic
	basket.Color = Color3.fromRGB(190, 140, 80)
	basket.Parent = blanket
	Debris:AddItem(blanket, def.Lifetime)
	table.insert(
		picnics,
		{ position = feet, team = info.team, healer = info, untilT = Combatants.now() + def.Lifetime }
	)
end

local healClock = 0
RunService.Heartbeat:Connect(function(dt)
	if #picnics == 0 then
		return
	end
	healClock += dt
	if healClock < 0.25 then
		return
	end
	local step = healClock
	healClock = 0
	local t = Combatants.now()
	local def = Config.Abilities.PiqueNique
	for i = #picnics, 1, -1 do
		local picnic = picnics[i]
		if t >= picnic.untilT then
			table.remove(picnics, i)
		else
			for _, info in Combatants.byModel do
				if info.alive and (info == picnic.healer or WeaponMath.allies(info.team, picnic.team)) then
					local offset = info.root.Position - picnic.position
					if Vector3.new(offset.X, 0, offset.Z).Magnitude <= def.Radius and math.abs(offset.Y) < 8 then
						Combatants.heal(info, def.HealPerSecond * step, picnic.healer)
					end
				end
			end
		end
	end
end)

----------------------------------------------------------------------
-- Saut-fusée : les ennemis proches sont projetés
----------------------------------------------------------------------
local function sautFusee(info: Combatants.Info)
	local def = Config.Abilities.SautFusee
	local origin = info.root.Position
	for _, other in Combatants.all() do
		if other ~= info and other.alive and WeaponMath.canDamage(info.team, other.team) then
			local offset = other.root.Position - origin
			if offset.Magnitude <= def.Radius then
				local flat = offset * Vector3.new(1, 0, 1)
				local away = if flat.Magnitude > 0.1 then flat.Unit else Vector3.xAxis
				local velocity = away * def.Knockback + Vector3.new(0, def.Knockback * 0.6, 0)
				Combatants.damage(other, def.Damage, {
					attacker = info,
					weaponId = "Petards",
					headshot = false,
					direction = away,
				})
				if other.player then
					-- Le personnage d'un joueur est simulé par son client : c'est lui qui applique la poussée.
					PontXSF.autoriserMouvement(other.player)
					knockbackRemote:FireClient(other.player, velocity)
				elseif other.alive then
					other.root.AssemblyLinearVelocity = velocity
				end
			end
		end
	end
end

function AbilityService.apply(info: Combatants.Info, abilityName: string)
	if abilityName == "Barrique" then
		barrique(info)
	elseif abilityName == "PiqueNique" then
		piqueNique(info)
	elseif abilityName == "SautFusee" then
		sautFusee(info)
	elseif abilityName == "Furtif" then
		Combatants.setInvisible(info, Config.Abilities.Furtif.Invisibility)
	end
end

function AbilityService.clear()
	picnics = {}
	local folder = workspace:FindFirstChild("Deployables")
	if folder then
		folder:ClearAllChildren()
	end
end

return AbilityService
