--[[
	Combatants : registre de tout ce qui peut prendre des dégâts
	(joueurs, bots, mannequins), avec l'historique de positions pour
	compenser la latence, et l'application des dégâts.
]]

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Signal = require(Shared.Signal)
local Net = require(Shared.Net)
local WeaponMath = require(Shared.WeaponMath)

export type HitInfo = {
	attacker: any?, -- Info du tireur
	weaponId: string,
	headshot: boolean,
	direction: Vector3,
	cause: string?, -- "La mer", etc.
}

export type Info = {
	model: Model,
	humanoid: Humanoid,
	root: BasePart,
	head: BasePart,
	team: string,
	class: string,
	name: string,
	player: Player?,
	isBot: boolean,
	isDummy: boolean,
	alive: boolean,
	history: { { t: number, root: Vector3, head: Vector3 } },
	lastHit: HitInfo?,
	spawnProtectedUntil: number,
	fire: { tokens: number, last: number, lastShot: number },
	abilityReadyAt: number,
	lastDamagedAt: number,
	firstHitAt: number?, -- début de la série de coups en cours (mesure du TTK)
	meleeLast: number?,
	ammo: number?,
	invisibleUntil: number?,
	speedCheck: { pos: Vector3, t: number, strikes: number, safe: CFrame }?,
}

local Combatants = {}
Combatants.damageMultiplier = 1 -- « Une balle, un kill » du mode du week-end
Combatants.equalWeapons = false -- mode Armes égales : pas de bonus d'Arsenal
Combatants.byModel = {} :: { [Model]: Info }
Combatants.Died = Signal.new() -- (victim: Info, hit: HitInfo?)
Combatants.Damaged = Signal.new() -- (victim: Info, amount: number, hit: HitInfo)
Combatants.Healed = Signal.new() -- (target: Info, amount: number, healer: Info?)

local remotes = {
	HitConfirm = Net.get("HitConfirm"),
	Damaged = Net.get("Damaged"),
	HealFx = Net.get("HealFx"),
}

local function now(): number
	return workspace:GetServerTimeNow()
end
Combatants.now = now

function Combatants.register(model: Model, opts: { [string]: any }): Info
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	local head = model:FindFirstChild("Head") :: BasePart
	assert(humanoid and root and head, "Combattant sans Humanoid, HumanoidRootPart ou Head")

	local info: Info = {
		model = model,
		humanoid = humanoid,
		root = root,
		head = head,
		team = opts.team,
		class = opts.class or Config.DefaultClass,
		name = opts.name or model.Name,
		player = opts.player,
		isBot = opts.isBot == true,
		isDummy = opts.isDummy == true,
		alive = true,
		history = {},
		lastHit = nil,
		spawnProtectedUntil = opts.spawnProtection and (now() + opts.spawnProtection) or 0,
		fire = { tokens = Config.Combat.FireBurstAllowance, last = now(), lastShot = 0 },
		abilityReadyAt = 0,
		lastDamagedAt = 0,
	}

	model:SetAttribute("Team", info.team)
	model:SetAttribute("Class", info.class)
	model:SetAttribute("Alive", true)
	model:SetAttribute("DisplayName", info.name)
	CollectionService:AddTag(model, "Combatant")

	humanoid.BreakJointsOnDeath = false
	humanoid.Died:Connect(function()
		if not info.alive then
			return
		end
		info.alive = false
		model:SetAttribute("Alive", false)
		Combatants.Died:Fire(info, info.lastHit)
	end)

	model.Destroying:Connect(function()
		Combatants.byModel[model] = nil
	end)
	model.AncestryChanged:Connect(function(_, parent)
		if parent == nil then
			Combatants.byModel[model] = nil
		end
	end)

	Combatants.byModel[model] = info
	return info
end

function Combatants.get(model: Instance?): Info?
	if typeof(model) ~= "Instance" or not model:IsA("Model") then
		return nil
	end
	return Combatants.byModel[model :: Model]
end

function Combatants.forPlayer(player: Player): Info?
	local character = player.Character
	if not character then
		return nil
	end
	return Combatants.byModel[character]
end

function Combatants.all(): { Info }
	local list = {}
	for _, info in Combatants.byModel do
		table.insert(list, info)
	end
	return list
end

-- Liste des modèles à ignorer pour les tests de ligne de vue.
function Combatants.models(): { Instance }
	local list = {}
	for model in Combatants.byModel do
		table.insert(list, model)
	end
	local ragdolls = workspace:FindFirstChild("Ragdolls")
	if ragdolls then
		table.insert(list, ragdolls)
	end
	local fx = workspace:FindFirstChild("Fx")
	if fx then
		table.insert(list, fx)
	end
	return list
end

-- Bonus de dégâts de l'arme de classe selon son niveau (Arsenal, WeaponMath.rarityBonus).
function Combatants.rarityBonus(hit: HitInfo): number
	local attacker = hit.attacker
	local player = attacker and attacker.player
	if not player or not hit.weaponId or Combatants.equalWeapons then
		return 1
	end
	return WeaponMath.rarityBonus(player:GetAttribute("Class"), player:GetAttribute("WeaponRarity"), hit.weaponId)
end

-- Applique des dégâts décidés par le serveur. Retourne (dégâts appliqués, tué ?).
function Combatants.damage(target: Info, amount: number, hit: HitInfo): (number, boolean)
	if not target.alive or amount <= 0 then
		return 0, false
	end
	if now() < target.spawnProtectedUntil then
		return 0, false
	end
	amount *= Combatants.damageMultiplier * Combatants.rarityBonus(hit)
	local humanoid = target.humanoid
	local before = humanoid.Health
	local applied = math.min(before, amount)
	target.lastHit = hit
	if target.firstHitAt == nil or now() - target.lastDamagedAt > 2.9 then
		target.firstHitAt = now()
	end
	target.lastDamagedAt = now()
	humanoid.Health = math.max(0, before - amount)
	local killed = humanoid.Health <= 0

	Combatants.Damaged:Fire(target, applied, hit)

	-- Retour pour le tireur : chiffre de dégâts confirmé, marqueur de kill.
	local attacker = hit.attacker
	if attacker and attacker.player then
		remotes.HitConfirm:FireClient(attacker.player, target.model, amount, hit.headshot, killed, target.head.Position)
	end
	-- Retour pour la victime : direction des dégâts.
	if target.player then
		local fromPos = if attacker then attacker.root.Position else target.root.Position
		remotes.Damaged:FireClient(target.player, fromPos, amount)
	end

	if killed and target.alive then
		-- Humanoid.Died se déclenche aussi, mais on n'attend pas le moteur.
		target.alive = false
		target.model:SetAttribute("Alive", false)
		Combatants.Died:Fire(target, hit)
	end
	return applied, killed
end

-- Invisibilité de la Fouine : presque transparente pour les autres, sans contour d'équipe.
function Combatants.setInvisible(info: Info, duration: number)
	info.invisibleUntil = now() + duration
	info.model:SetAttribute("Invisible", true)
	for _, part in info.model:GetDescendants() do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			if part:GetAttribute("BaseTransparency") == nil then
				part:SetAttribute("BaseTransparency", part.Transparency)
			end
			part.Transparency = 0.9
		elseif part:IsA("Decal") then
			part.Transparency = 0.9
		end
	end
	local outline = info.model:FindFirstChild("TeamOutline")
	if outline and outline:IsA("Highlight") then
		outline.Enabled = false
	end
	task.delay(duration, function()
		if info.invisibleUntil and now() >= info.invisibleUntil - 0.05 then
			Combatants.reveal(info)
		end
	end)
end

function Combatants.reveal(info: Info)
	if not info.invisibleUntil then
		return
	end
	info.invisibleUntil = nil
	if not info.model.Parent then
		return
	end
	info.model:SetAttribute("Invisible", nil)
	for _, part in info.model:GetDescendants() do
		if part:IsA("BasePart") then
			local base = part:GetAttribute("BaseTransparency")
			if typeof(base) == "number" then
				part.Transparency = base
			end
		elseif part:IsA("Decal") then
			part.Transparency = 0
		end
	end
	local outline = info.model:FindFirstChild("TeamOutline")
	if outline and outline:IsA("Highlight") then
		outline.Enabled = true
	end
end

-- Soigne un combattant (Docteur Rustine). Retourne les PV rendus.
function Combatants.heal(target: Info, amount: number, healer: Info?): number
	if not target.alive or amount <= 0 then
		return 0
	end
	local humanoid = target.humanoid
	local healed = math.min(amount, humanoid.MaxHealth - humanoid.Health)
	if healed <= 0 then
		return 0
	end
	humanoid.Health += healed
	local position = target.head.Position
	if healer and healer.player then
		remotes.HealFx:FireClient(healer.player, position, math.floor(healed + 0.5))
	end
	if target.player and (not healer or healer.player ~= target.player) then
		remotes.HealFx:FireClient(target.player, position, math.floor(healed + 0.5))
	end
	Combatants.Healed:Fire(target, healed, healer)
	return healed
end

function Combatants.kill(target: Info, cause: string)
	if not target.alive then
		return
	end
	target.lastHit = { attacker = nil, weaponId = "", headshot = false, direction = Vector3.yAxis, cause = cause }
	target.spawnProtectedUntil = 0
	target.humanoid.Health = 0
	target.alive = false
	target.model:SetAttribute("Alive", false)
	Combatants.Died:Fire(target, target.lastHit)
end

-- Cherche, dans l'historique récent de la cible, la position la plus proche du rayon.
-- Retourne (distance corps, distance tête, distance le long du rayon).
local BODY_OFFSETS = { -2.2, -1, 0.3, 1.4 }

function Combatants.closestToRay(target: Info, origin: Vector3, direction: Vector3, shotTime: number)
	local tStart = math.max(shotTime, now() - Config.Combat.LagCompensation) - 0.12
	local bestBody, bestHead, bestAlong = math.huge, math.huge, 0

	local function test(rootPos: Vector3, headPos: Vector3)
		local headDist, headAlong = WeaponMath.rayPointDistance(origin, direction, headPos)
		if headDist < bestHead then
			bestHead = headDist
			if headDist < bestBody then
				bestAlong = headAlong
			end
		end
		for _, offset in BODY_OFFSETS do
			local d, along = WeaponMath.rayPointDistance(origin, direction, rootPos + Vector3.new(0, offset, 0))
			if d < bestBody then
				bestBody = d
				bestAlong = along
			end
		end
	end

	for _, sample in target.history do
		if sample.t >= tStart then
			test(sample.root, sample.head)
		end
	end
	test(target.root.Position, target.head.Position)
	return bestBody, bestHead, bestAlong
end

-- Vérification grossière de la vitesse horizontale des joueurs (appelée 4 fois par seconde).
-- Le mouvement est géré par le client : on ne fait que repérer les téléportations
-- et vitesses impossibles, et on ramène le joueur à sa dernière position valide.
function Combatants.checkSpeeds()
	local t = now()
	for _, info in Combatants.byModel do
		if info.player and info.alive then
			local pos = info.root.Position
			local check = info.speedCheck
			if not check then
				info.speedCheck = { pos = pos, t = t, strikes = 0, safe = info.root.CFrame }
			else
				local dt = t - check.t
				if dt > 0.05 then
					local flat = (pos - check.pos) * Vector3.new(1, 0, 1)
					local speed = flat.Magnitude / dt
					if speed > Config.Combat.MaxHorizontalSpeed then
						check.strikes += 1
						if check.strikes >= Config.Combat.SpeedStrikesBeforeReset then
							warn(
								("[Pétaradeurs] Vitesse suspecte pour %s : %d studs/s, retour en arrière"):format(
									info.name,
									math.floor(speed)
								)
							)
							info.root.CFrame = check.safe
							info.root.AssemblyLinearVelocity = Vector3.zero
							check.strikes = 0
							pos = check.safe.Position
						end
					else
						check.strikes = 0
						check.safe = info.root.CFrame
					end
					check.pos = pos
					check.t = t
				end
			end
		end
	end
end

-- Historique de positions (Heartbeat), gardé sur Config.Combat.HistoryLength secondes.
RunService.Heartbeat:Connect(function()
	local t = now()
	local cutoff = t - Config.Combat.HistoryLength
	for _, info in Combatants.byModel do
		if info.alive then
			local history = info.history
			table.insert(history, { t = t, root = info.root.Position, head = info.head.Position })
			while #history > 0 and history[1].t < cutoff do
				table.remove(history, 1)
			end
		end
	end
end)

return Combatants
