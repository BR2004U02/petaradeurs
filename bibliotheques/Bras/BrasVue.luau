--[[
	Bras / BrasVue : les vrais bras de l'avatar, vus à la première personne.

	Bibliothèque réutilisable (Roblox, avatars R15). On copie les trois pièces
	d'un bras du personnage (haut du bras, avant-bras, main), avec leurs
	couleurs, maillages et points d'articulation (attachments R15), puis on les
	pose à chaque image par cinématique inverse : l'épaule est un point fixe
	sous la caméra, la main va sur la poignée de l'arme, le coude plie tout seul.
	Résultat : le joueur voit ses propres bras tenir l'arme, et chaque mouvement
	de l'arme (recul, balancement, rechargement) fait travailler les bras.

	Utilisation :
		local bras = BrasVue.construire(personnage, "Right", dossier, 0.85)
		-- à chaque image, après la caméra :
		BrasVue.poser(bras, epauleMonde, cibleMonde, poleMonde)
		-- ou, pour un bras qui ne doit pas boucher l'écran (main d'appui) :
		BrasVue.poserAvantBras(bras, coudeSousLEcran, cibleMonde, poleMonde)
	construire accepte une épaisseur (X et Z) en plus de l'échelle : bras plus fins.
]]

local IK = require(script.Parent.IK)

local BrasVue = {}

export type Bras = {
	haut: BasePart,
	bas: BasePart,
	main: BasePart,
	-- Points d'articulation dans le repère de chaque pièce (échelle comprise)
	hautEpaule: Vector3,
	hautCoude: Vector3,
	basCoude: Vector3,
	basPoignet: Vector3,
	mainPoignet: Vector3,
	l1: number, -- épaule → coude
	l2: number, -- coude → prise de la main
	portee: number,
	mainLongueur: number, -- poignet → prise
	avantBrasSeul: boolean?,
}

local NOMS = {
	Right = { "RightUpperArm", "RightLowerArm", "RightHand" },
	Left = { "LeftUpperArm", "LeftLowerArm", "LeftHand" },
}

local function attachment(part: BasePart, nom: string, defaut: Vector3): Vector3
	local a = part:FindFirstChild(nom)
	return if a and a:IsA("Attachment") then a.Position else defaut
end

-- Copie une pièce du corps : apparence gardée, articulations et physique retirées.
local function copier(source: BasePart, echelle: number, parent: Instance, epaisseur: number): BasePart
	local p = source:Clone()
	for _, enfant in p:GetChildren() do
		if not enfant:IsA("Attachment") and not enfant:IsA("SpecialMesh") and not enfant:IsA("Decal") then
			enfant:Destroy()
		end
	end
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Massless = true
	p.LocalTransparencyModifier = 0
	p.Transparency = 0
	-- Échelle (longueur, axe Y) et épaisseur (X et Z) : un bras plus fin à l'écran.
	local facteur = Vector3.new(echelle * epaisseur, echelle, echelle * epaisseur)
	if facteur ~= Vector3.one then
		p.Size *= facteur
		for _, a in p:GetChildren() do
			if a:IsA("Attachment") then
				a.Position *= facteur
			end
		end
	end
	p.Parent = parent
	return p
end

-- Rend nil si le personnage n'a pas ce bras (mort, avatar R6…).
function BrasVue.construire(
	personnage: Model,
	cote: string,
	parent: Instance,
	echelle: number,
	epaisseur: number?
): Bras?
	local ep = epaisseur or 1
	local noms = NOMS[cote]
	local sources = {}
	for i, nom in noms do
		local part = personnage:FindFirstChild(nom)
		if not part or not part:IsA("BasePart") then
			return nil
		end
		sources[i] = part
	end
	local haut = copier(sources[1], echelle, parent, ep)
	local bas = copier(sources[2], echelle, parent, ep)
	local main = copier(sources[3], echelle, parent, ep)
	local hy, by, my = haut.Size.Y / 2, bas.Size.Y / 2, main.Size.Y / 2
	local hautEpaule = attachment(haut, cote .. "ShoulderRigAttachment", Vector3.new(0, hy * 0.7, 0))
	local hautCoude = attachment(haut, cote .. "ElbowRigAttachment", Vector3.new(0, -hy * 0.6, 0))
	local basCoude = attachment(bas, cote .. "ElbowRigAttachment", Vector3.new(0, by * 0.5, 0))
	local basPoignet = attachment(bas, cote .. "WristRigAttachment", Vector3.new(0, -by, 0))
	local mainPoignet = attachment(main, cote .. "WristRigAttachment", Vector3.new(0, my * 0.8, 0))
	local mainPrise = attachment(main, cote .. "GripAttachment", Vector3.new(0, -my, 0))
	local l1 = (hautCoude - hautEpaule).Magnitude
	local l2 = (basPoignet - basCoude).Magnitude + (mainPrise - mainPoignet).Magnitude
	return {
		haut = haut,
		bas = bas,
		main = main,
		hautEpaule = hautEpaule,
		hautCoude = hautCoude,
		basCoude = basCoude,
		basPoignet = basPoignet,
		mainPoignet = mainPoignet,
		l1 = l1,
		l2 = l2,
		portee = l1 + l2,
		mainLongueur = (mainPrise - mainPoignet).Magnitude,
	}
end

-- Pose le bras : épaule, point de prise et pôle (direction où va le coude), en monde.
function BrasVue.poser(b: Bras, epaule: Vector3, cible: Vector3, pole: Vector3)
	local coude, bout = IK.deuxOs(epaule, cible, b.l1, b.l2, pole)
	local r1 = IK.repereOs(epaule, coude, pole)
	local r2 = IK.repereOs(coude, bout, pole)
	b.haut.CFrame = CFrame.new(epaule) * r1 * CFrame.new(-b.hautEpaule)
	b.bas.CFrame = CFrame.new(coude) * r2 * CFrame.new(-b.basCoude)
	-- Poignet droit : la main prolonge l'avant-bras.
	b.main.CFrame = b.bas.CFrame * CFrame.new(b.basPoignet) * CFrame.new(-b.mainPoignet)
end

-- Avant-bras seul (vue à la première personne) : la main tient la cible et
-- l'avant-bras file jusqu'à un point donné, choisi sous le bord de l'écran
-- (il s'allonge pour l'atteindre) ; le haut du bras est caché. Aucun bout de
-- bras ne flotte ni ne bouche le milieu de l'écran.
function BrasVue.poserAvantBras(b: Bras, versCoude: Vector3, cible: Vector3, pole: Vector3)
	local dir = versCoude - cible
	dir = if dir.Magnitude > 1e-4 then dir.Unit else Vector3.new(0, -1, 0)
	local poignet = cible + dir * b.mainLongueur
	local longueur = math.max((versCoude - poignet).Magnitude, 0.2)
	local taille = b.bas.Size
	if math.abs(taille.Y - longueur) > 0.01 then
		b.bas.Size = Vector3.new(taille.X, longueur, taille.Z)
	end
	local r = IK.repereOs(versCoude, poignet, pole)
	b.bas.CFrame = CFrame.new((versCoude + poignet) / 2) * r
	b.main.CFrame = CFrame.new(poignet) * r * CFrame.new(-b.mainPoignet)
	b.avantBrasSeul = true
end

function BrasVue.visible(b: Bras, visible: boolean)
	local t = if visible then 0 else 1
	b.haut.LocalTransparencyModifier = if b.avantBrasSeul then 1 else t
	b.bas.LocalTransparencyModifier = t
	b.main.LocalTransparencyModifier = t
end

function BrasVue.detruire(b: Bras)
	b.haut:Destroy()
	b.bas:Destroy()
	b.main:Destroy()
end

return BrasVue
