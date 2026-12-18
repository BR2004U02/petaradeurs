--[[
	ModeleXSF : transforme le modèle 3D d'une arme (convention de FPS/ModeleArme et
	de WeaponModels : chaque pièce porte l'attribut « Offset », CFrame dans le repère
	de l'arme ; un Attachment « Muzzle » sur la pièce principale ; attribut « Sight »)
	en modèle d'arme XSF (ReplicatedStorage.XSF.Assets.GunModels.<nom>) :

	- Handle : petite pièce invisible à la poignée (origine du repère), qui porte
	  les Attachments « Muzzle » (bouche du canon) et « Chamber » (éjection) ;
	- AimPart : point de visée derrière les organes de visée (œilleton) ;
	- Nodes : dossier des points de fixation des accessoires (vide : nos armes n'en ont pas) ;
	- Mag / Bolt : la pièce de rôle Magazine (ou matériau Chargeur) et celle de rôle
	  Bolt (ou matériau Culasse) prennent ces noms, que les animations d'XSF déplacent ;
	- toutes les pièces sont ancrées, sans collision : XSF les soude lui-même.

	Repère XSF : identique au nôtre (poignée à l'origine, canon vers -Z, Y en haut).
]]

local ModeleXSF = {}

export type Options = {
	nom: string,
	classe: string?, -- classe XSF (attribut XSF_Class)
	visee: Vector3?, -- point de visée (sinon l'attribut « Sight », sinon au-dessus de la poignée)
}

local function piece(nom: string, cf: CFrame): Part
	local p = Instance.new("Part")
	p.Name = nom
	p.Size = Vector3.new(0.1, 0.1, 0.1)
	p.CFrame = cf
	p.Transparency = 1
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	return p
end

function ModeleXSF.depuisOffsets(source: Model, options: Options): Model
	local model = source:Clone()
	model.Name = options.nom

	-- Bout du canon dans le repère de l'arme (avant de déplacer les pièces).
	local bouche = Vector3.new(0, 0, -3)
	for _, a in model:GetDescendants() do
		if a:IsA("Attachment") and a.Name == "Muzzle" and a.Parent and a.Parent:IsA("BasePart") then
			local offset = a.Parent:GetAttribute("Offset")
			if typeof(offset) == "CFrame" then
				bouche = (offset * a.CFrame).Position
			end
			a:Destroy()
		end
	end

	local roles: { [string]: { BasePart } } = { Mag = {}, Bolt = {} }
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			local offset = part:GetAttribute("Offset")
			if typeof(offset) == "CFrame" then
				part.CFrame = offset
			end
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.Massless = true
			local role = part:GetAttribute("Role")
			local materiau = part:GetAttribute("Materiau")
			if role == "Magazine" or materiau == "Chargeur" then
				table.insert(roles.Mag, part)
			elseif role == "Bolt" or materiau == "Culasse" then
				table.insert(roles.Bolt, part)
			end
		elseif part:IsA("JointInstance") or part:IsA("WeldConstraint") or part:IsA("BaseScript") then
			part:Destroy()
		end
	end
	-- Une seule pièce de ce rôle : elle prend le nom qu'XSF anime.
	for nom, liste in roles do
		if #liste == 1 then
			liste[1].Name = nom
		end
	end

	local handle = piece("Handle", CFrame.new())
	local muzzle = Instance.new("Attachment")
	muzzle.Name = "Muzzle"
	muzzle.CFrame = CFrame.new(bouche)
	muzzle.Parent = handle
	local chambre = Instance.new("Attachment")
	chambre.Name = "Chamber"
	chambre.CFrame = CFrame.new(0.12, bouche.Y * 0.8, bouche.Z * 0.15)
	chambre.Parent = handle
	handle.Parent = model

	local sight = source:GetAttribute("Sight")
	local visee = options.visee or (if typeof(sight) == "Vector3" then sight else Vector3.new(0, bouche.Y + 0.05, 0.3))
	piece("AimPart", CFrame.new(visee)).Parent = model

	local nodes = Instance.new("Folder")
	nodes.Name = "Nodes"
	nodes.Parent = model

	model.PrimaryPart = handle
	model.WorldPivot = CFrame.new()
	if options.classe then
		model:SetAttribute("XSF_Class", options.classe)
	end
	model:SetAttribute("XSF_ModelCredit", "Les Pétaradeurs")
	model:SetAttribute("Petaradeurs", true)
	return model
end

return ModeleXSF
