--[[
	CombatService : le client affiche tout de suite, le serveur décide.
	1. Le client tire et envoie origine, direction, instant du tir, cible touchée.
	2. Le serveur vérifie cadence, origine, distance, ligne de vue et la position
	   passée de la cible (historique de Combatants), puis retire les PV.
	3. Le serveur diffuse le tir aux autres clients pour les traçantes.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local WeaponMath = require(Shared.WeaponMath)
local Combatants = require(script.Parent.Combatants)
local ProjectileService = require(script.Parent.ProjectileService)
local AbilityService = require(script.Parent.AbilityService)
local StructureService = require(script.Parent.StructureService)
local PontXSF = require(ReplicatedStorage:WaitForChild("Bibliotheques"):WaitForChild("FPS"):WaitForChild("PontXSF"))

local CombatService = {}

-- Branché par GameService : le combat est-il autorisé en ce moment pour ce combattant ?
CombatService.canFight = function(_info: Combatants.Info): boolean
	return true
end

local remotes = {
	Fire = Net.get("Fire"),
	Melee = Net.get("Melee"),
	FireProjectile = Net.get("FireProjectile"),
	ShotFx = Net.get("ShotFx"),
	UseAbility = Net.get("UseAbility"),
	AbilityFx = Net.get("AbilityFx"),
}

local function worldParams(): RaycastParams
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = Combatants.models()
	params.IgnoreWater = true
	return params
end

local function broadcastShot(shooter: Combatants.Info, from: Vector3, to: Vector3, weaponId: string, hitModel: Model?)
	for _, player in Players:GetPlayers() do
		if player ~= shooter.player then
			remotes.ShotFx:FireClient(player, shooter.model, from, to, weaponId, hitModel)
		end
	end
end

local function weaponOf(info: Combatants.Info): (string, any)
	local class = Config.Classes[info.class]
	local weaponId = class and class.Weapon or "Rivets"
	return weaponId, Config.Weapons[weaponId]
end

-- Vérifie la cadence. Retourne (ok, charge plafonnée).
local function checkRate(info: Combatants.Info, weapon, charge: number?): (boolean, number)
	local t = Combatants.now()
	local fire = info.fire
	if weapon.Kind == "Charge" then
		local since = t - fire.lastShot
		if since < weapon.Cooldown * 0.85 then
			return false, 0
		end
		-- On ne peut pas avoir chargé plus longtemps que le temps écoulé depuis que l'arme est prête.
		local maxCharge = math.clamp(since - weapon.Cooldown + 0.25, 0, weapon.ChargeTime)
		fire.lastShot = t
		return true, math.min(charge or 0, maxCharge)
	end
	-- Seau de jetons : absorbe la gigue réseau sans permettre de tirer plus vite.
	local rate = weapon.FireRate * Config.Combat.FireRateTolerance
	fire.tokens = math.min(Config.Combat.FireBurstAllowance, fire.tokens + (t - fire.last) * rate)
	fire.last = t
	if fire.tokens < 1 then
		return false, 0
	end
	fire.tokens -= 1
	fire.lastShot = t
	return true, 0
end

-- Chargeur : rechargé quand il est vide ou après un temps sans tirer.
local function checkAmmo(info: Combatants.Info, weapon): boolean
	if not weapon.Magazine then
		return true
	end
	local t = Combatants.now()
	local since = t - info.fire.lastShot
	if info.ammo == nil or since >= weapon.ReloadTime * 0.9 then
		info.ammo = weapon.Magazine
	end
	if (info.ammo :: number) <= 0 then
		return false
	end
	info.ammo = (info.ammo :: number) - 1
	return true
end

local function onFire(
	player: Player,
	origin: any,
	direction: any,
	shotTime: any,
	target: any,
	headshot: any,
	charge: any
)
	if typeof(origin) ~= "Vector3" or typeof(direction) ~= "Vector3" or typeof(shotTime) ~= "number" then
		return
	end
	if origin ~= origin or direction ~= direction or shotTime ~= shotTime then
		return -- NaN
	end
	local shooter = Combatants.forPlayer(player)
	if not shooter or not shooter.alive or not CombatService.canFight(shooter) then
		return
	end
	local magnitude = direction.Magnitude
	if magnitude < 0.9 or magnitude > 1.1 then
		return
	end
	direction = direction.Unit
	if (origin - shooter.head.Position).Magnitude > Config.Combat.OriginTolerance then
		return
	end
	local weaponId, weapon = weaponOf(shooter)
	if weapon.Kind == "Projectile" then
		return -- ces armes passent par FireProjectile
	end
	local lastShot = shooter.fire.lastShot
	local ok, cappedCharge = checkRate(shooter, weapon, if typeof(charge) == "number" then charge else 0)
	if not ok then
		return
	end
	-- Chargeur (fusil à rivets, pistolet à bouchons) : vérifié avec l'heure du tir précédent.
	if weapon.Magazine then
		local now = shooter.fire.lastShot
		shooter.fire.lastShot = lastShot
		local hasAmmo = checkAmmo(shooter, weapon)
		shooter.fire.lastShot = now
		if not hasAmmo then
			return
		end
	end
	shooter.spawnProtectedUntil = 0 -- tirer retire la protection d'apparition
	Combatants.reveal(shooter) -- et l'invisibilité

	-- Point d'arrivée dans le décor (pour les traçantes des autres joueurs).
	local params = worldParams()
	local worldHit = workspace:Raycast(origin, direction * weapon.MaxRange, params)
	local endPos = if worldHit then worldHit.Position else origin + direction * weapon.MaxRange
	local hitModel: Model? = nil

	local victim = Combatants.get(target)
	if victim and victim ~= shooter and victim.alive and WeaponMath.canDamage(shooter.team, victim.team) then
		local bodyDist, headDist, along = Combatants.closestToRay(victim, origin, direction, shotTime)
		local headOk = headDist <= Config.Combat.HeadTolerance
		local bodyOk = bodyDist <= Config.Combat.BodyTolerance
		local inRange = along <= weapon.MaxRange
		-- Ligne de vue : rien de solide entre l'origine et le point touché.
		local blocked = worldHit ~= nil and (worldHit.Position - origin).Magnitude < along - 2.5
		if (headOk or bodyOk) and inRange and not blocked then
			local isHead = headshot == true and headOk
			local amount = WeaponMath.damage(weaponId, along, isHead, cappedCharge)
			Combatants.damage(victim, amount, {
				attacker = shooter,
				weaponId = weaponId,
				headshot = isHead,
				direction = direction,
			})
			endPos = origin + direction * along
			hitModel = victim.model
		end
	end

	-- Tir dans le décor : un objet destructible encaisse les dégâts.
	if not hitModel and worldHit then
		local distance = (worldHit.Position - origin).Magnitude
		StructureService.hit(worldHit.Instance, WeaponMath.damage(weaponId, distance, false, cappedCharge), shooter)
	end

	broadcastShot(shooter, origin, endPos, weaponId, hitModel)
end

----------------------------------------------------------------------
-- Armes à projectiles : le serveur crée et simule le projectile
----------------------------------------------------------------------
local function onFireProjectile(player: Player, origin: any, direction: any)
	if typeof(origin) ~= "Vector3" or typeof(direction) ~= "Vector3" then
		return
	end
	if origin ~= origin or direction ~= direction or direction.Magnitude < 0.9 or direction.Magnitude > 1.1 then
		return
	end
	local shooter = Combatants.forPlayer(player)
	if not shooter or not shooter.alive or not CombatService.canFight(shooter) then
		return
	end
	local weaponId, weapon = weaponOf(shooter)
	if weapon.Kind ~= "Projectile" then
		return
	end
	if (origin - shooter.head.Position).Magnitude > Config.Combat.OriginTolerance then
		return
	end
	local lastShot = shooter.fire.lastShot
	local ok = checkRate(shooter, weapon, 0)
	if not ok then
		return
	end
	-- checkRate a mis à jour lastShot : on vérifie le chargeur avec l'ancienne valeur.
	shooter.fire.lastShot = lastShot
	local hasAmmo = checkAmmo(shooter, weapon)
	shooter.fire.lastShot = Combatants.now()
	if not hasAmmo then
		return
	end
	shooter.spawnProtectedUntil = 0
	Combatants.reveal(shooter)
	ProjectileService.spawn(shooter, weaponId, origin, direction.Unit)
end

----------------------------------------------------------------------
-- Corps à corps (poêle, clé à molette)
----------------------------------------------------------------------
local function onMelee(player: Player, target: any)
	local attacker = Combatants.forPlayer(player)
	if not attacker or not attacker.alive or not CombatService.canFight(attacker) then
		return
	end
	local class = Config.Classes[attacker.class]
	local meleeId = class and class.Melee
	local weapon = meleeId and Config.Weapons[meleeId]
	if not weapon then
		return
	end
	local t = Combatants.now()
	local last = attacker.meleeLast or 0
	if t - last < weapon.Cooldown * 0.85 then
		return
	end
	attacker.meleeLast = t
	attacker.spawnProtectedUntil = 0
	Combatants.reveal(attacker)

	local victim = Combatants.get(target)
	if not victim or victim == attacker or not victim.alive or not WeaponMath.canDamage(attacker.team, victim.team) then
		return
	end
	-- Portée : on accepte la position actuelle ou une position récente (latence).
	local reach = weapon.Range + Config.Combat.MeleeTolerance
	local origin = attacker.root.Position
	local closest = (victim.root.Position - origin).Magnitude
	for _, sample in victim.history do
		if sample.t >= t - Config.Combat.LagCompensation then
			closest = math.min(closest, (sample.root - origin).Magnitude)
		end
	end
	if closest > reach then
		return
	end
	-- Pas de coup dans le dos de l'attaquant : la cible doit être plutôt devant lui.
	local toVictim = (victim.root.Position - origin) * Vector3.new(1, 0, 1)
	if toVictim.Magnitude > 2 and attacker.root.CFrame.LookVector:Dot(toVictim.Unit) < -0.2 then
		return
	end
	local direction = if toVictim.Magnitude > 0.1 then toVictim.Unit else attacker.root.CFrame.LookVector
	Combatants.damage(victim, WeaponMath.damage(meleeId, 0, false, nil), {
		attacker = attacker,
		weaponId = meleeId,
		headshot = false,
		direction = direction,
	})
end

----------------------------------------------------------------------
-- Tirs des bots (décidés entièrement côté serveur)
----------------------------------------------------------------------
function CombatService.botShoot(
	bot: Combatants.Info,
	victim: Combatants.Info,
	willHit: boolean,
	headshot: boolean,
	charge: number?
)
	if not bot.alive or not CombatService.canFight(bot) then
		return
	end
	local weaponId, weapon = weaponOf(bot)
	local origin = bot.head.Position + bot.root.CFrame.LookVector * 1.5
	if weapon.Kind == "Projectile" then
		-- Visée avec anticipation du mouvement de la cible, plus une erreur si le tir doit rater.
		local target = victim.root.Position
		local travel = (target - origin).Magnitude / weapon.Speed
		local aim = target + victim.root.AssemblyLinearVelocity * Vector3.new(1, 0, 1) * travel
		aim += Vector3.new(0, 0.5 * (weapon.Gravity or 0) * travel * travel, 0)
		if not willHit then
			aim += Vector3.new(math.random() * 8 - 4, math.random() * 3, math.random() * 8 - 4)
		end
		if (aim - origin).Magnitude > 0.1 then
			bot.fire.lastShot = Combatants.now()
			ProjectileService.spawn(bot, weaponId, origin, (aim - origin).Unit)
		end
		return
	end
	local aimPoint = if headshot then victim.head.Position else victim.root.Position + Vector3.new(0, 0.5, 0)
	if not willHit then
		aimPoint += Vector3.new(math.random() * 6 - 3, math.random() * 4 - 1, math.random() * 6 - 3)
	end
	local toTarget = aimPoint - origin
	local distance = toTarget.Magnitude
	if distance < 0.1 then
		return
	end
	local direction = toTarget.Unit
	local params = worldParams()
	local worldHit = workspace:Raycast(origin, direction * math.min(weapon.MaxRange, distance + 40), params)
	local endPos = if worldHit then worldHit.Position else origin + direction * math.min(weapon.MaxRange, distance + 40)
	local hitModel: Model? = nil

	local blocked = worldHit ~= nil and (worldHit.Position - origin).Magnitude < distance - 2.5
	if willHit and not blocked and victim.alive and distance <= weapon.MaxRange then
		local amount = WeaponMath.damage(weaponId, distance, headshot, charge)
		Combatants.damage(victim, amount, {
			attacker = bot,
			weaponId = weaponId,
			headshot = headshot,
			direction = direction,
		})
		endPos = aimPoint
		hitModel = victim.model
	end
	bot.fire.lastShot = Combatants.now()
	broadcastShot(bot, origin, endPos, weaponId, hitModel)
end

-- Ligne de vue serveur entre deux combattants (utilisée par les bots).
function CombatService.hasLineOfSight(from: Combatants.Info, to: Combatants.Info): boolean
	local origin = from.head.Position
	local target = to.root.Position + Vector3.new(0, 0.5, 0)
	local hit = workspace:Raycast(origin, target - origin, worldParams())
	return hit == nil
end

----------------------------------------------------------------------
-- Capacités : le client se déplace lui-même (il possède la physique de son
-- personnage), le serveur tient le temps de recharge et diffuse l'effet.
----------------------------------------------------------------------
local function onAbility(player: Player, abilityName: any)
	if typeof(abilityName) ~= "string" then
		return
	end
	local info = Combatants.forPlayer(player)
	if not info or not info.alive or not CombatService.canFight(info) then
		return
	end
	local class = Config.Classes[info.class]
	if not class or class.Ability ~= abilityName then
		return
	end
	local ability = Config.Abilities[abilityName]
	local t = Combatants.now()
	if t < info.abilityReadyAt - 0.3 then
		return -- trop tôt (petite marge pour la latence)
	end
	info.abilityReadyAt = t + ability.Cooldown
	-- Bond, grappin, saut-fusée, glissade : déplacements qu'XSF ne voit pas.
	PontXSF.autoriserMouvement(player)
	AbilityService.apply(info, abilityName)
	remotes.AbilityFx:FireAllClients(info.model, abilityName)
end

function CombatService.init()
	remotes.Fire.OnServerEvent:Connect(onFire)
	remotes.Melee.OnServerEvent:Connect(onMelee)
	remotes.FireProjectile.OnServerEvent:Connect(onFireProjectile)
	remotes.UseAbility.OnServerEvent:Connect(onAbility)
end

return CombatService
