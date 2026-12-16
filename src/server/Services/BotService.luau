--[[
	BotService : bots basiques pour tester seul et compléter les équipes.
	Ils vont vers les zones à prendre (PathfindingService), tirent sur les
	ennemis visibles après un temps de réaction, et straffent un peu.
	Leurs tirs passent par CombatService.botShoot (validés côté serveur).
]]

local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local WeaponMath = require(Shared.WeaponMath)
local Combatants = require(script.Parent.Combatants)
local CharacterService = require(script.Parent.CharacterService)
local CombatService = require(script.Parent.CombatService)
local CaptureMode = require(script.Parent.CaptureMode)

local BotService = {}

-- Branchés par GameService
BotService.skill = 1 -- 0,45 pour la toute première partie d'un nouveau joueur (bots faciles)
BotService.mode = "Capture" -- "FFA" en Mêlée générale, "Payload" pour la Bétonnière (posé par GameService)
BotService.getObjective = function(): Vector3?
	return nil
end
BotService.getSpawn = function(_team: string): CFrame
	return CFrame.new(0, 10, 0)
end
BotService.isActive = function(): boolean
	return true
end

type Brain = {
	team: string,
	class: string,
	name: string,
	info: Combatants.Info?,
	respawnAt: number?,
	-- déplacement
	goal: Vector3?,
	goalZone: string?,
	goalUntil: number,
	waypoints: { PathWaypoint },
	waypointIndex: number,
	computing: boolean,
	nextRepath: number,
	lastPos: Vector3,
	stuckSince: number,
	-- combat
	target: Combatants.Info?,
	targetSince: number,
	nextScan: number,
	nextShot: number,
	burstLeft: number,
	chargeStart: number?,
	strafeSide: number,
	strafeUntil: number,
}

local brains: { Brain } = {}

local function now(): number
	return Combatants.now()
end

local function pickName(): string
	local used = {}
	for _, brain in brains do
		used[brain.name] = true
	end
	for _, name in Config.Bots.Names do
		if not used[name] then
			return name
		end
	end
	return "Bot " .. tostring(#brains + 1)
end

-- Les bots se répartissent les six classes : on prend la moins jouée dans l'équipe.
local function pickClass(team: string): string
	local counts = {}
	for id in Config.Classes do
		counts[id] = 0
	end
	for _, brain in brains do
		if brain.team == team and counts[brain.class] then
			counts[brain.class] += 1
		end
	end
	local best, bestCount = {}, math.huge
	for id, count in counts do
		if count < bestCount then
			best, bestCount = { id }, count
		elseif count == bestCount then
			table.insert(best, id)
		end
	end
	return best[math.random(1, #best)]
end

local function spawnBrain(brain: Brain)
	local info = CharacterService.spawnBot(brain.name, brain.team, brain.class, BotService.getSpawn(brain.team))
	if not table.find(brains, brain) then
		info.model:Destroy() -- retiré pendant l'apparition
		return
	end
	brain.info = info
	brain.respawnAt = nil
	brain.goal = nil
	brain.goalZone = nil
	brain.goalUntil = 0
	brain.waypoints = {}
	brain.waypointIndex = 1
	brain.computing = false
	brain.nextRepath = 0
	brain.lastPos = (brain.info :: Combatants.Info).root.Position
	brain.stuckSince = now()
	brain.target = nil
	brain.targetSince = 0
	brain.nextScan = 0
	brain.nextShot = 0
	brain.burstLeft = 0
	brain.chargeStart = nil
	brain.strafeSide = 1
	brain.strafeUntil = 0
end

function BotService.add(team: string)
	local brain = {
		team = team,
		class = pickClass(team),
		name = pickName(),
		waypoints = {},
		waypointIndex = 1,
		computing = false,
		nextRepath = 0,
		goalUntil = 0,
		lastPos = Vector3.zero,
		stuckSince = 0,
		targetSince = 0,
		nextScan = 0,
		nextShot = 0,
		burstLeft = 0,
		strafeSide = 1,
		strafeUntil = 0,
	} :: Brain
	table.insert(brains, brain)
	spawnBrain(brain)
end

local function destroyBrain(index: number)
	local brain = table.remove(brains, index)
	if brain and brain.info and brain.info.model.Parent then
		brain.info.model:Destroy()
	end
end

function BotService.removeOne(team: string): boolean
	-- On retire en priorité un bot mort.
	for i, brain in brains do
		if brain.team == team and (not brain.info or not brain.info.alive) then
			destroyBrain(i)
			return true
		end
	end
	for i, brain in brains do
		if brain.team == team then
			destroyBrain(i)
			return true
		end
	end
	return false
end

function BotService.count(team: string): number
	local n = 0
	for _, brain in brains do
		if brain.team == team then
			n += 1
		end
	end
	return n
end

function BotService.clear()
	for i = #brains, 1, -1 do
		destroyBrain(i)
	end
end

function BotService.onDeath(info: Combatants.Info)
	for _, brain in brains do
		if brain.info == info then
			brain.respawnAt = now() + Config.Match.RespawnBase + math.random() * 1.5
			brain.target = nil
		end
	end
end

----------------------------------------------------------------------
-- Perception
----------------------------------------------------------------------
local function findTarget(brain: Brain): Combatants.Info?
	local me = brain.info :: Combatants.Info
	local best, bestDist = nil, Config.Bots.ViewRange
	for _, other in Combatants.byModel do
		if
			other.alive
			and other ~= me
			and (other.team == "Rouge" or other.team == "Bleu" or other.team == "Melee")
			and WeaponMath.canDamage(me.team, other.team)
			and not other.invisibleUntil -- la Fouine invisible n'est pas repérée
		then
			local dist = (other.root.Position - me.root.Position).Magnitude
			if dist < bestDist and CombatService.hasLineOfSight(me, other) then
				best, bestDist = other, dist
			end
		end
	end
	return best
end

----------------------------------------------------------------------
-- Déplacement
----------------------------------------------------------------------
-- Mêlée générale : on va vers l'adversaire le plus proche, sinon vers un point de la carte.
local function chooseHuntGoal(brain: Brain)
	local me = brain.info :: Combatants.Info
	local best, bestDist = nil, math.huge
	for _, other in Combatants.byModel do
		if other ~= me and other.alive and other.team == "Melee" then
			local dist = (other.root.Position - me.root.Position).Magnitude
			if dist < bestDist then
				best, bestDist = other, dist
			end
		end
	end
	local target = if best then best.root.Position else BotService.getSpawn(brain.team).Position
	brain.goal = target + Vector3.new(math.random(-10, 10), 0, math.random(-10, 10))
	brain.goalZone = nil
	brain.goalUntil = now() + 4
	brain.nextRepath = 0
end

local function chooseGoal(brain: Brain)
	if brain.team == "Melee" then
		chooseHuntGoal(brain)
		return
	end
	local objective = BotService.getObjective()
	if objective then
		-- Bétonnière : attaquants et défenseurs se retrouvent autour d'elle
		brain.goal = objective + Vector3.new(math.random(-9, 9), 0, math.random(-9, 9))
		brain.goalZone = nil
		brain.goalUntil = now() + 3
		brain.nextRepath = 0
		return
	end
	local me = brain.info :: Combatants.Info
	local zones = CaptureMode.zones()
	if #zones == 0 then
		return
	end
	local best, bestDist = nil, math.huge
	for _, zone in zones do
		if zone.owner ~= brain.team then
			local dist = (zone.position - me.root.Position).Magnitude
			if dist < bestDist then
				best, bestDist = zone, dist
			end
		end
	end
	if not best then
		best = zones[math.random(1, #zones)] -- tout est à nous : on défend
	end
	local jitter = Vector3.new(math.random(-8, 8), 0, math.random(-8, 8))
	brain.goal = best.position + jitter
	brain.goalZone = best.id
	brain.goalUntil = now() + 6
	brain.nextRepath = 0
end

local function computePath(brain: Brain)
	local me = brain.info
	local goal = brain.goal
	if not me or not goal or brain.computing then
		return
	end
	brain.computing = true
	task.spawn(function()
		local path = PathfindingService:CreatePath({
			AgentRadius = 2.5,
			AgentHeight = 6,
			AgentCanJump = true,
			AgentCanClimb = true,
			WaypointSpacing = 6,
		})
		local ok = pcall(function()
			path:ComputeAsync(me.root.Position, goal)
		end)
		if ok and path.Status == Enum.PathStatus.Success then
			brain.waypoints = path:GetWaypoints()
			brain.waypointIndex = math.min(2, #brain.waypoints)
		else
			brain.waypoints = {}
		end
		brain.computing = false
	end)
end

local function followPath(brain: Brain)
	local me = brain.info :: Combatants.Info
	local t = now()
	if not brain.goal or t > brain.goalUntil then
		chooseGoal(brain)
	end
	if t >= brain.nextRepath then
		brain.nextRepath = t + 3
		computePath(brain)
	end
	local waypoint = brain.waypoints[brain.waypointIndex]
	if waypoint then
		local flat = (waypoint.Position - me.root.Position) * Vector3.new(1, 0, 1)
		if flat.Magnitude < 3.5 then
			brain.waypointIndex += 1
			waypoint = brain.waypoints[brain.waypointIndex]
		end
	end
	if waypoint then
		me.humanoid:MoveTo(waypoint.Position)
		if waypoint.Action == Enum.PathWaypointAction.Jump then
			me.humanoid.Jump = true
		end
	elseif brain.goal then
		me.humanoid:MoveTo(brain.goal)
	end
end

local function unstick(brain: Brain)
	local me = brain.info :: Combatants.Info
	local t = now()
	local moved = (me.root.Position - brain.lastPos).Magnitude
	if moved > 2 then
		brain.lastPos = me.root.Position
		brain.stuckSince = t
	elseif t - brain.stuckSince > 1.2 then
		me.humanoid.Jump = true
		brain.nextRepath = 0
		brain.stuckSince = t
		if math.random() < 0.3 then
			brain.goal = nil -- change d'objectif
		end
	end
end

----------------------------------------------------------------------
-- Combat
----------------------------------------------------------------------
local function engage(brain: Brain, target: Combatants.Info)
	local me = brain.info :: Combatants.Info
	local t = now()
	local myPos = me.root.Position
	local targetPos = target.root.Position
	local distance = (targetPos - myPos).Magnitude

	-- Faire face à la cible
	me.humanoid.AutoRotate = false
	local look = Vector3.new(targetPos.X, myPos.Y, targetPos.Z)
	if (look - myPos).Magnitude > 0.5 then
		me.root.CFrame = CFrame.lookAt(myPos, look)
	end

	-- Strafe, et garder la bonne distance selon l'arme
	if t > brain.strafeUntil then
		brain.strafeSide = if math.random() < 0.5 then -1 else 1
		brain.strafeUntil = t + 0.7 + math.random() * 0.9
	end
	local forward = (look - myPos).Unit
	local right = forward:Cross(Vector3.yAxis)
	local wanted = if brain.class == "Pistonneur"
		then 90
		elseif brain.class == "Fouine" or brain.class == "Boumboum" then 18
		elseif brain.class == "DocteurRustine" then 30
		else 35
	local approach = if distance > wanted + 10 then 1 elseif distance < wanted - 15 then -1 else 0
	me.humanoid:MoveTo(myPos + right * brain.strafeSide * 8 + forward * approach * 8)

	if t - brain.targetSince < Config.Bots.ReactionTime / BotService.skill then
		return
	end

	local weaponId = Config.Classes[brain.class].Weapon
	local weapon = Config.Weapons[weaponId]
	if weapon.Kind == "Charge" then
		if not brain.chargeStart then
			if t - me.fire.lastShot >= weapon.Cooldown then
				brain.chargeStart = t
			end
		elseif t - brain.chargeStart >= Config.Bots.PistonChargeTime then
			local willHit = math.random() < Config.Bots.PistonAccuracy * BotService.skill
			local head = willHit and math.random() < 0.25
			CombatService.botShoot(me, target, willHit, head, t - brain.chargeStart)
			brain.chargeStart = nil
		end
	else
		if t < brain.nextShot then
			return
		end
		if brain.burstLeft <= 0 then
			if weapon.Magazine and weapon.Kind == "Projectile" then
				-- Chargeur vide : les bots rechargent comme les joueurs (les tirs
				-- directs des bots gardent leurs rafales courtes, plus lisibles).
				brain.burstLeft = weapon.Magazine
				brain.nextShot = t + weapon.ReloadTime
			else
				brain.burstLeft = math.random(Config.Bots.BurstMin, Config.Bots.BurstMax)
				brain.nextShot = t + Config.Bots.BurstPause
			end
			return
		end
		local falloff = WeaponMath.falloff(weapon, distance)
		local chance = Config.Bots.Accuracy * BotService.skill * math.clamp(1.2 - distance / 150, 0.3, 1) * falloff
		local willHit = math.random() < chance
		local head = willHit and math.random() < Config.Bots.HeadshotChance
		CombatService.botShoot(me, target, willHit, head, nil)
		brain.burstLeft -= 1
		brain.nextShot = t + 1 / weapon.FireRate
	end
end

----------------------------------------------------------------------
-- Boucle (appelée à 10 Hz par GameService)
----------------------------------------------------------------------
function BotService.update()
	local active = BotService.isActive()
	local t = now()
	for _, brain in brains do
		local me = brain.info
		if not me or not me.alive then
			if brain.respawnAt and t >= brain.respawnAt and active then
				brain.respawnAt = nil
				task.spawn(spawnBrain, brain)
			end
		elseif not active then
			me.humanoid:MoveTo(me.root.Position)
		else
			if t >= brain.nextScan then
				brain.nextScan = t + 0.3
				local target = findTarget(brain)
				if target ~= brain.target then
					brain.target = target
					brain.targetSince = t
					brain.chargeStart = nil
				end
			end
			local target = brain.target
			if target and target.alive then
				engage(brain, target)
			else
				brain.target = nil
				me.humanoid.AutoRotate = true
				followPath(brain)
			end
			unstick(brain)
		end
	end
end

return BotService
