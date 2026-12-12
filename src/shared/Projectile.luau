--[[
	Projectile : physique partagée des projectiles (pansements, pétards).
	Le serveur s'en sert pour décider des touches ; les clients pour l'affichage,
	avec les mêmes règles, pour que le pétard rebondisse au même endroit.
]]

local Projectile = {}

export type State = {
	position: Vector3,
	velocity: Vector3,
	age: number,
	travelled: number,
	bounces: number,
}

export type Event = {
	kind: string, -- "hit" (touche quelque chose qui l'arrête), "expire" (portée ou mèche)
	instance: Instance?,
	position: Vector3,
	normal: Vector3?,
}

function Projectile.new(origin: Vector3, direction: Vector3, speed: number): State
	return {
		position = origin,
		velocity = direction.Unit * speed,
		age = 0,
		travelled = 0,
		bounces = 0,
	}
end

-- isSolidWorld(instance) -> true si l'objet touché est du décor (où l'on peut rebondir)
function Projectile.step(
	state: State,
	weapon: any,
	dt: number,
	params: RaycastParams,
	isSolidWorld: (Instance) -> boolean
): Event?
	state.age += dt
	if weapon.Fuse and state.age >= weapon.Fuse then
		return { kind = "expire", position = state.position }
	end
	local gravity = Vector3.new(0, -(weapon.Gravity or 0), 0)
	local velocity = state.velocity + gravity * dt
	local move = (state.velocity + velocity) * 0.5 * dt
	state.velocity = velocity

	local hit
	if weapon.Radius and weapon.Radius > 0 then
		hit = workspace:Spherecast(state.position, weapon.Radius, move, params)
	end
	hit = hit or workspace:Raycast(state.position, move, params)
	if hit then
		local canBounce = isSolidWorld(hit.Instance) and state.bounces < (weapon.Bounces or 0)
		if canBounce then
			-- Rebond : on réfléchit la vitesse sur la normale et on la freine.
			state.bounces += 1
			local v = state.velocity
			local reflected = v - 2 * v:Dot(hit.Normal) * hit.Normal
			state.velocity = reflected * (weapon.Bounciness or 0.5)
			state.position = hit.Position + hit.Normal * ((weapon.Radius or 0) + 0.05)
			state.travelled += (hit.Position - state.position).Magnitude
			return nil
		end
		return { kind = "hit", instance = hit.Instance, position = hit.Position, normal = hit.Normal }
	end
	state.position += move
	state.travelled += move.Magnitude
	if weapon.MaxRange and state.travelled >= weapon.MaxRange then
		return { kind = "expire", position = state.position }
	end
	return nil
end

return Projectile
