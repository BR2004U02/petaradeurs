--[[
	FPS/ModeleArme : prépare le modèle 3D d'une arme pour FPS/Vue.

	Le modèle source est rangé dans le repère de l'arme : origine à la poignée
	(main droite), canon vers -Z, Y vers le haut. Attributs facultatifs du Model :
	« Muzzle » (Vector3, bout du canon) et « Sight » (Vector3, ligne de mire).
	Une pièce peut porter « Role » (Magazine, Bolt…) : FPS/Vue la soude au repère
	du gabarit qui l'anime (le chargeur part avec la main au rechargement).

	Rend une copie à l'échelle voulue : chaque pièce reçoit l'attribut « Offset »
	(CFrame dans le repère de l'arme), et un Attachment « Muzzle » est posé sur
	la pièce principale.
]]

local ModeleArme = {}

function ModeleArme.preparer(source: Model, echelle: number?): Model
	local k = echelle or 1
	local model = source:Clone()
	local muzzle = source:GetAttribute("Muzzle")
	local sight = source:GetAttribute("Sight")
	local muzzlePos = (if typeof(muzzle) == "Vector3" then muzzle else Vector3.new(0, 0, -3)) * k
	model:SetAttribute("Sight", if typeof(sight) == "Vector3" then sight * k else nil)
	local principale: BasePart? = nil
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			local offset = part.CFrame
			part.Size *= k
			part:SetAttribute("Offset", CFrame.new(offset.Position * k) * offset.Rotation)
			part.Anchored = false
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			part.Massless = true
			if not principale or part:GetAttribute("Role") == "Body" then
				principale = part
			end
		end
	end
	if principale then
		model.PrimaryPart = principale
		local a = Instance.new("Attachment")
		a.Name = "Muzzle"
		a.CFrame = (principale:GetAttribute("Offset") :: CFrame):Inverse() * CFrame.new(muzzlePos)
		a.Parent = principale
	end
	return model
end

return ModeleArme
