--[[
	StructureService : les objets du décor destructibles.

	Un objet (Model portant l'attribut « Objet », voir Props) dont la fiche
	Config.Structures dit Destructible = true encaisse des dégâts (tirs, corps à
	corps, explosions). À 0 PV il disparaît, puis revient après RespawnTime
	secondes (0 = à la manche suivante, quand la carte est reconstruite).
	Les PV restants sont dans l'attribut « PV » du modèle (lisible par le client).
	Le butin (LootTable) viendra plus tard.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)

local StructureService = {}
StructureService.Destroyed = nil :: ((Model, string, any?) -> ())? -- branchement futur (butin, missions)

-- Remonte d'une pièce touchée jusqu'au modèle d'objet, s'il y en a un.
function StructureService.modelOf(instance: Instance?): (Model?, any?)
	local current = instance
	while current and current ~= workspace do
		if current:IsA("Model") and current:GetAttribute("Objet") then
			local fiche = Config.Structures[current:GetAttribute("Objet")]
			return current :: Model, fiche
		end
		current = current.Parent
	end
	return nil, nil
end

-- Inflige des dégâts à un modèle d'objet. Renvoie true s'il vient d'être détruit.
function StructureService.applyDamage(model: Model, amount: number, attacker: any?): boolean
	local fiche = Config.Structures[model:GetAttribute("Objet")]
	if not fiche or not fiche.Destructible or amount <= 0 or not model.Parent then
		return false
	end
	local health = model:GetAttribute("PV")
	if typeof(health) ~= "number" then
		health = fiche.Health
	end
	health = math.max(0, health - amount)
	model:SetAttribute("PV", health)
	if health > 0 then
		return false
	end
	-- Détruit : on le retire, et il revient plus tard avec tous ses PV.
	local parent = model.Parent
	model.Parent = nil
	if StructureService.Destroyed then
		task.spawn(StructureService.Destroyed, model, model:GetAttribute("Objet"), attacker)
	end
	if fiche.RespawnTime > 0 then
		task.delay(fiche.RespawnTime, function()
			if parent and parent.Parent then -- la carte existe encore (pas reconstruite)
				model:SetAttribute("PV", Config.Structures[model:GetAttribute("Objet")].Health)
				model.Parent = parent
			else
				model:Destroy()
			end
		end)
	end
	return true
end

-- Tir ou coup qui touche une pièce du décor.
function StructureService.hit(instance: Instance?, amount: number, attacker: any?): boolean
	local model, fiche = StructureService.modelOf(instance)
	if model and fiche and fiche.Destructible then
		return StructureService.applyDamage(model, amount, attacker)
	end
	return false
end

-- Explosion : dégâts aux objets destructibles dans le rayon (du centre au bord).
function StructureService.splash(
	position: Vector3,
	radius: number,
	maxDamage: number,
	minDamage: number,
	attacker: any?
)
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {}
	local seen = {}
	for _, part in workspace:GetPartBoundsInRadius(position, radius, params) do
		local model, fiche = StructureService.modelOf(part)
		if model and fiche and fiche.Destructible and not seen[model] then
			seen[model] = true
			local _, size = model:GetBoundingBox()
			local center = model:GetPivot().Position
			local distance = math.max(0, (center - position).Magnitude - size.Magnitude / 4)
			local alpha = math.clamp(distance / radius, 0, 1)
			StructureService.applyDamage(model, math.floor(maxDamage + (minDamage - maxDamage) * alpha + 0.5), attacker)
		end
	end
end

return StructureService
