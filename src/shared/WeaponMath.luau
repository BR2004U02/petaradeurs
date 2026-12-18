--[[
	Calculs d'armes partagés (dégâts, chute de dégâts, dispersion).
	Le serveur s'en sert pour décider ; le client seulement pour afficher.
]]

local Config = require(script.Parent.Config)

local WeaponMath = {}

-- Décroissance linéaire entre portée efficace et portée max, jamais brutale.
function WeaponMath.falloff(weapon, distance: number): number
	local startDist = weapon.FalloffStart
	local endDist = weapon.FalloffEnd
	if not startDist or not endDist then
		return 1
	end
	if distance <= startDist then
		return 1
	end
	local alpha = math.clamp((distance - startDist) / (endDist - startDist), 0, 1)
	return 1 + (weapon.FalloffMinMultiplier - 1) * alpha
end

-- Multiplicateur de dégâts de l'arme de classe selon sa rareté (Arsenal, Config.WeaponRarities).
-- Seulement l'arme principale de la classe (pas le corps à corps ni les capacités).
function WeaponMath.rarityBonus(className: any, rarityId: any, weaponId: string): number
	local class = if typeof(className) == "string" then Config.Classes[className] else nil
	local rarity = if typeof(rarityId) == "string" then Config.WeaponRarities[rarityId] else nil
	if not class or not rarity or class.Weapon ~= weaponId then
		return 1
	end
	return 1 + (rarity.DamageBonus or 0)
end

function WeaponMath.damage(weaponId: string, distance: number, headshot: boolean, charge: number?): number
	local weapon = Config.Weapons[weaponId]
	local base
	if weapon.Kind == "Charge" then
		local alpha = math.clamp((charge or 0) / weapon.ChargeTime, 0, 1)
		base = weapon.MinDamage + (weapon.MaxDamage - weapon.MinDamage) * alpha
	else
		base = weapon.Damage * WeaponMath.falloff(weapon, distance)
	end
	if headshot then
		base *= weapon.HeadMultiplier
	end
	return math.floor(base + 0.5)
end

-- Dispersion en degrés selon le nombre de tirs consécutifs.
function WeaponMath.spread(weapon, consecutiveShots: number): number
	if not weapon.SpreadPerShot then
		return 0
	end
	local extra = consecutiveShots - weapon.SpreadFreeShots
	if extra <= 0 then
		return 0
	end
	return math.min(weapon.SpreadMax, extra * weapon.SpreadPerShot)
end

-- Distance la plus courte entre un rayon (origine, direction unitaire) et un point.
function WeaponMath.rayPointDistance(origin: Vector3, direction: Vector3, point: Vector3): (number, number)
	local along = math.max(0, (point - origin):Dot(direction))
	return (origin + direction * along - point).Magnitude, along
end

function WeaponMath.canDamage(attackerTeam: string?, targetTeam: string?): boolean
	if attackerTeam == nil or targetTeam == nil then
		return false
	end
	if targetTeam == "Neutre" then
		return true -- mannequins du stand de tir
	end
	if attackerTeam == "Lobby" or targetTeam == "Lobby" then
		return false
	end
	if attackerTeam == "Melee" and targetTeam == "Melee" then
		return true -- Mêlée générale : chacun pour soi (l'appelant exclut le tireur lui-même)
	end
	return attackerTeam ~= targetTeam
end

-- Deux combattants sont-ils alliés (soins, tirs qui traversent) ? Jamais en Mêlée générale.
function WeaponMath.allies(teamA: string?, teamB: string?): boolean
	return teamA ~= nil and teamA == teamB and teamA ~= "Melee"
end

return WeaponMath
