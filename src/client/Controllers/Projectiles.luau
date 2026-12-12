--[[
	Projectiles (client) : affichage des pansements et des pétards.
	Le tireur voit son projectile partir tout de suite (prédiction locale) ;
	les autres joueurs le voient à partir de l'annonce du serveur. La physique
	est la même partout (Shared.Projectile), le serveur reste seul juge des touches.
]]

local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Sound = require(Shared.Sound)
local Projectile = require(Shared.Projectile)
local LocalCharacter = require(script.Parent.LocalCharacter)
local Effects = require(script.Parent.Effects)

local Projectiles = {}

type Visual = {
	weaponId: string,
	weapon: any,
	state: Projectile.State,
	part: BasePart,
	shooter: Model?,
	team: string?,
	spin: number,
}

local remote: { [number]: Visual } = {} -- projectiles des autres, par id serveur
local mine: { Visual } = {} -- mes projectiles prédits, du plus ancien au plus récent

local function makePart(weaponId: string, weapon): BasePart
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.SmoothPlastic
	part.Color = weapon.ProjectileColor or Color3.new(1, 1, 1)
	if weaponId == "Petards" then
		part.Shape = Enum.PartType.Cylinder
		part.Size = Vector3.new(1.4, 0.7, 0.7)
		local tip = Instance.new("Part")
		tip.Name = "Meche"
		tip.Anchored = true
		tip.CanCollide = false
		tip.CanQuery = false
		tip.CanTouch = false
		tip.Material = Enum.Material.Neon
		tip.Color = Color3.fromRGB(255, 210, 60)
		tip.Shape = Enum.PartType.Ball
		tip.Size = Vector3.new(0.4, 0.4, 0.4)
		tip.Parent = part
	else
		part.Size = Vector3.new(0.9, 0.45, 0.45)
	end
	part.Parent = Effects.folder
	return part
end

local function isSolidWorld(instance: Instance): boolean
	local model = instance:FindFirstAncestorWhichIsA("Model")
	while model do
		if CollectionService:HasTag(model, "Combatant") then
			return false
		end
		model = model:FindFirstAncestorWhichIsA("Model")
	end
	return true
end

local function paramsFor(v: Visual): RaycastParams
	local exclude: { Instance } = { Effects.folder, workspace.CurrentCamera }
	if v.shooter then
		table.insert(exclude, v.shooter)
	end
	local ragdolls = workspace:FindFirstChild("Ragdolls")
	if ragdolls then
		table.insert(exclude, ragdolls)
	end
	if not v.weapon.Heal and v.team then
		for _, model in CollectionService:GetTagged("Combatant") do
			if model:GetAttribute("Team") == v.team then
				table.insert(exclude, model)
			end
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude
	params.IgnoreWater = true
	return params
end

local function newVisual(weaponId: string, origin: Vector3, velocity: Vector3, shooter: Model?): Visual
	local weapon = Config.Weapons[weaponId]
	local state = Projectile.new(origin, velocity, velocity.Magnitude)
	local team = shooter and shooter:GetAttribute("Team")
	return {
		weaponId = weaponId,
		weapon = weapon,
		state = state,
		part = makePart(weaponId, weapon),
		shooter = shooter,
		team = if typeof(team) == "string" then team else nil,
		spin = 0,
	}
end

local function destroy(v: Visual)
	v.part:Destroy()
end

-- Mon tir : on affiche tout de suite, le serveur confirmera.
function Projectiles.fireLocal(weaponId: string, origin: Vector3, direction: Vector3)
	local weapon = Config.Weapons[weaponId]
	table.insert(mine, newVisual(weaponId, origin, direction.Unit * weapon.Speed, LocalCharacter.character))
end

local function render(v: Visual, dt: number): boolean
	local event = Projectile.step(v.state, v.weapon, dt, paramsFor(v), isSolidWorld)
	v.spin += dt * 12
	local velocity = v.state.velocity
	local look = if velocity.Magnitude > 0.1 then velocity.Unit else Vector3.zAxis
	v.part.CFrame = CFrame.lookAt(v.state.position, v.state.position + look)
		* CFrame.Angles(0, 0, v.spin)
		* CFrame.Angles(0, math.rad(90), 0)
	local tip = v.part:FindFirstChild("Meche")
	if tip and tip:IsA("BasePart") then
		tip.Position = v.state.position - look * 0.8
	end
	return event ~= nil
end

RunService.RenderStepped:Connect(function(dt)
	for id, v in remote do
		if render(v, dt) then
			-- Arrêt visuel : le serveur annoncera la fin (et l'explosion) de son côté.
			destroy(v)
			remote[id] = nil
		end
	end
	for i = #mine, 1, -1 do
		local v = mine[i]
		if render(v, dt) then
			destroy(v)
			table.remove(mine, i)
		end
	end
end)

function Projectiles.init()
	Net.get("ProjectileFx").OnClientEvent
		:Connect(function(id: number, weaponId: string, origin: Vector3, velocity: Vector3, shooter: Model?)
			if shooter and shooter == LocalCharacter.character then
				return -- déjà affiché par la prédiction locale
			end
			if Config.Weapons[weaponId] then
				remote[id] = newVisual(weaponId, origin, velocity, shooter)
			end
		end)
	Net.get("ProjectileEnd").OnClientEvent:Connect(function(id: number, position: Vector3, shooter: Model?)
		local v = remote[id]
		if v then
			destroy(v)
			remote[id] = nil
		elseif shooter and shooter == LocalCharacter.character and #mine > 0 then
			-- Le serveur a terminé mon plus vieux projectile : on cale l'affichage dessus.
			destroy(table.remove(mine, 1) :: Visual)
		end
		Effects.impact(position, nil)
	end)
	Net.get("Explosion").OnClientEvent:Connect(function(position: Vector3, radius: number)
		Effects.confetti(position, Vector3.yAxis, 24, 40)
		Effects.puff(position, radius * 0.35)
		Effects.impact(position, Vector3.yAxis)
		Sound.play("Explosion", nil, 0.1)
	end)
end

return Projectiles
