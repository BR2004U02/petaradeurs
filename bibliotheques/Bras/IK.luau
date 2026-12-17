--[[
	Bras / IK : cinématique inverse à deux os (épaule → coude → poignet).

	Bibliothèque réutilisable, sans dépendance au jeu. On donne l'épaule, le
	point à atteindre, la longueur des deux os et une direction « pôle » (vers où
	plie le coude) ; elle rend la position du coude et le point réellement atteint
	(le bras ne s'étire jamais : une cible trop loin est atteinte bras tendu).
]]

local IK = {}

-- Rend (coude, bout) : positions dans le même repère que les entrées.
function IK.deuxOs(epaule: Vector3, cible: Vector3, l1: number, l2: number, pole: Vector3): (Vector3, Vector3)
	local vers = cible - epaule
	local d = vers.Magnitude
	if d < 1e-4 then
		vers, d = Vector3.new(0, 0, -1), 1e-4
	end
	local axe = vers / d
	local portee = l1 + l2
	-- Bras tendu au plus loin, et jamais replié au point de traverser l'épaule.
	local dc = math.clamp(d, math.abs(l1 - l2) + 1e-3, portee - 1e-4)
	local bout = epaule + axe * dc
	-- Loi des cosinus : distance de l'épaule au pied de la hauteur, et hauteur du coude.
	local a = (l1 * l1 - l2 * l2 + dc * dc) / (2 * dc)
	local h = math.sqrt(math.max(l1 * l1 - a * a, 0))
	-- Direction du coude : le pôle, rendu perpendiculaire à l'axe épaule → cible.
	local p = pole - axe * pole:Dot(axe)
	if p.Magnitude < 1e-4 then
		p = Vector3.new(0, -1, 0) - axe * -axe.Y
		if p.Magnitude < 1e-4 then
			p = Vector3.new(1, 0, 0)
		end
	end
	local coude = epaule + axe * a + p.Unit * h
	return coude, bout
end

-- Repère d'un os qui va de `haut` à `bas` : axe Y de `bas` vers `haut` (comme les
-- membres R15), axe X choisi perpendiculaire au plan du pôle.
function IK.repereOs(haut: Vector3, bas: Vector3, pole: Vector3): CFrame
	local y = haut - bas
	y = if y.Magnitude > 1e-5 then y.Unit else Vector3.new(0, 1, 0)
	local x = y:Cross(pole)
	if x.Magnitude < 1e-4 then
		x = y:Cross(Vector3.new(0, 0, 1))
		if x.Magnitude < 1e-4 then
			x = Vector3.new(1, 0, 0)
		end
	end
	x = x.Unit
	return CFrame.fromMatrix(Vector3.zero, x, y)
end

return IK
