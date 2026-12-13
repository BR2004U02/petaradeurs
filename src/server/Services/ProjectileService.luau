--[[
	ProjectileService : projectiles simulés côté serveur (pansements, pétards).
	Le serveur décide des touches, des soins et des explosions ; les clients
	reçoivent l'apparition et la fin de chaque projectile et l'affichent avec
	la même physique (Shared.Projectile).
]]

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local WeaponMath = require(Shared.WeaponMath)
local Projectile = require(Shared.Projectile)
local Combatants = require(script.Parent.Combatants)
local StructureService = require(script.Parent.StructureService)

local ProjectileService = {}

local remotes = {
	ProjectileFx = Net.get("ProjectileFx"),
	ProjectileEnd = Net.get("ProjectileEnd"),
	Explosion = Net.get("Explosion"),
}

type Live = {
	id: number,
	shooter: Combatants.Info,
	team: string,
	weaponId: string,
	weapon: any,
	state: Projectile.State,
}

local live: { Live } = {}
local nextId = 0

local function combatantFrom(instance: Instance?): Combatants.Info?
	local model = instance and instance:FindFirstAncestorWhichIsA("Model")
	while model do
		local info = Combatants.get(model)
		if info then
			return info
		end
		model = model:FindFirstAncestorWhichIsA("Model")
	end
	return nil
end

local function isSolidWorld(instance: Instance): boolean
	return combatantFrom(instance) == nil
end

-- Les pétards traversent les coéquipiers ; les pansements les touchent (pour soigner).
local function paramsFor(p: Live): RaycastParams
	local exclude: { Instance } = { p.shooter.model }
	for _, folderName in { "Ragdolls", "Fx" } do
		local f = workspace:FindFirstChild(folderName)
		if f then
			table.insert(exclude, f)
		end
	end
	if not p.weapon.Heal then
		for model, info in Combatants.byModel do
			if WeaponMath.allies(info.team, p.team) then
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

local function worldParams(): RaycastParams
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = Combatants.models()
	return params
end

local function explode(p: Live, position: Vector3, directVictim: Combatants.Info?)
	local weapon = p.weapon
	local shooter = p.shooter
	if directVictim and directVictim.alive then
		Combatants.damage(directVictim, weapon.DirectDamage, {
			attacker = shooter,
			weaponId = p.weaponId,
			headshot = false,
			direction = p.state.velocity.Magnitude > 0 and p.state.velocity.Unit or Vector3.yAxis,
		})
	end
	local params = worldParams()
	for _, info in Combatants.all() do
		if info ~= directVictim and info.alive and info ~= shooter and WeaponMath.canDamage(p.team, info.team) then
			local center = info.root.Position
			local distance = (center - position).Magnitude
			if distance <= weapon.SplashRadius then
				-- Pas de dégâts à travers un mur.
				local blocked = workspace:Raycast(position, center - position, params)
				if not blocked then
					local alpha = distance / weapon.SplashRadius
					local amount = math.floor(weapon.SplashMax + (weapon.SplashMin - weapon.SplashMax) * alpha + 0.5)
					local push = (center - position)
					Combatants.damage(info, amount, {
						attacker = shooter,
						weaponId = p.weaponId,
						headshot = false,
						direction = if push.Magnitude > 0.1 then push.Unit else Vector3.yAxis,
					})
				end
			end
		end
	end
	StructureService.splash(position, weapon.SplashRadius, weapon.SplashMax, weapon.SplashMin, shooter)
	remotes.Explosion:FireAllClients(position, weapon.SplashRadius)
end

local function finish(index: number, position: Vector3)
	local p = table.remove(live, index)
	if p then
		remotes.ProjectileEnd:FireAllClients(p.id, position, p.shooter.model)
	end
end

function ProjectileService.spawn(shooter: Combatants.Info, weaponId: string, origin: Vector3, direction: Vector3)
	local weapon = Config.Weapons[weaponId]
	nextId += 1
	local p: Live = {
		id = nextId,
		shooter = shooter,
		team = shooter.team,
		weaponId = weaponId,
		weapon = weapon,
		state = Projectile.new(origin, direction, weapon.Speed),
	}
	table.insert(live, p)
	remotes.ProjectileFx:FireAllClients(p.id, weaponId, origin, p.state.velocity, shooter.model)
end

function ProjectileService.clear()
	for i = #live, 1, -1 do
		finish(i, live[i].state.position)
	end
end

RunService.Heartbeat:Connect(function(dt)
	for i = #live, 1, -1 do
		local p = live[i]
		local event = Projectile.step(p.state, p.weapon, dt, paramsFor(p), isSolidWorld)
		if event then
			local weapon = p.weapon
			local victim = combatantFrom(event.instance)
			if weapon.Heal then
				-- Lance-pansements : soigne un allié, blesse un ennemi.
				if victim and victim.alive then
					if WeaponMath.allies(victim.team, p.team) and victim ~= p.shooter then
						Combatants.heal(victim, weapon.Heal, p.shooter)
					elseif WeaponMath.canDamage(p.team, victim.team) then
						Combatants.damage(victim, weapon.Damage, {
							attacker = p.shooter,
							weaponId = p.weaponId,
							headshot = false,
							direction = p.state.velocity.Unit,
						})
					end
				end
			elseif weapon.SplashRadius then
				local direct = if victim and WeaponMath.canDamage(p.team, victim.team) then victim else nil
				explode(p, event.position, direct)
			end
			finish(i, event.position)
		end
	end
end)

return ProjectileService
