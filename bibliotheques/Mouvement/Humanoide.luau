--[[
	Mouvement / Humanoide : branche le Noyau sur un personnage Roblox (Humanoid).

	Réutilisable dans n'importe quel jeu Roblox : on crée un pilote avec ses
	réglages, on l'attache au Humanoid du joueur local, et on l'appelle à chaque
	image AVANT la physique (RunService.PreSimulation), avec l'intention du joueur.

	Ce que fait le pilote :
	- lit la direction voulue (Humanoid.MoveDirection, posée par les commandes
	  Roblox), la vitesse réelle et le contact avec le sol ;
	- calcule le mouvement avec le Noyau ;
	- impose la vitesse horizontale au personnage, et règle WalkSpeed et Move
	  pour que le Humanoid aille dans le même sens (il ne freine plus l'élan) ;
	- gère lui-même les sauts : le saut automatique de Roblox est coupé.

	Le jeu garde la main sur le reste (caméra, sons, effets) avec la Sortie rendue.
]]

local Noyau = require(script.Parent.Noyau)

export type Intention = {
	sprint: boolean,
	sautAppuye: boolean,
	glissadeAppuyee: boolean,
	accroupi: boolean?,
}

local Humanoide = {}
Humanoide.__index = Humanoide

export type Pilote = typeof(setmetatable(
	{} :: {
		reglages: Noyau.Reglages,
		etat: Noyau.Etat,
		humanoid: Humanoid?,
		root: BasePart?,
	},
	Humanoide
))

function Humanoide.nouveau(reglages: Noyau.Reglages): Pilote
	return setmetatable({
		reglages = reglages,
		etat = Noyau.nouvelEtat(),
		humanoid = nil,
		root = nil,
	}, Humanoide)
end

function Humanoide.changerReglages(self: Pilote, reglages: Noyau.Reglages)
	self.reglages = reglages
end

function Humanoide.attacher(self: Pilote, humanoid: Humanoid, root: BasePart)
	self.humanoid = humanoid
	self.root = root
	self.etat = Noyau.nouvelEtat()
	-- Les sauts passent par le Noyau (tampon, rebord, saut glissé).
	humanoid.UseJumpPower = false
	humanoid.JumpHeight = 0
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
end

function Humanoide.detacher(self: Pilote)
	self.humanoid = nil
	self.root = nil
end

-- Oublie l'élan et la glissade (après une capacité qui a piloté le personnage, une mort…).
function Humanoide.reinitialiser(self: Pilote)
	self.etat = Noyau.nouvelEtat()
end

function Humanoide.glisse(self: Pilote): boolean
	return self.etat.glisse
end

-- Une image de mouvement. `camera` donne la direction du regard.
function Humanoide.pas(self: Pilote, dt: number, intention: Intention, camera: Camera): Noyau.Sortie?
	local humanoid, root = self.humanoid, self.root
	if not humanoid or not root or not humanoid.Parent then
		return nil
	end
	local v = root.AssemblyLinearVelocity
	local voulu = humanoid.MoveDirection
	local regard = camera.CFrame.LookVector * Vector3.new(1, 0, 1)
	regard = if regard.Magnitude > 1e-3 then regard.Unit else Vector3.new(0, 0, -1)
	local auSol = humanoid.FloorMaterial ~= Enum.Material.Air
		and humanoid:GetState() ~= Enum.HumanoidStateType.Freefall
		and humanoid:GetState() ~= Enum.HumanoidStateType.Jumping

	local sortie = Noyau.pas(self.etat, {
		dt = dt,
		vx = v.X,
		vy = v.Y,
		vz = v.Z,
		auSol = auSol,
		dirX = voulu.X,
		dirZ = voulu.Z,
		regardX = regard.X,
		regardZ = regard.Z,
		sprint = intention.sprint,
		sautAppuye = intention.sautAppuye,
		glissadeAppuyee = intention.glissadeAppuyee,
		accroupi = intention.accroupi,
	}, self.reglages)

	local horizontal = Vector3.new(sortie.vx, 0, sortie.vz)
	humanoid.WalkSpeed = sortie.vitesse
	humanoid:Move(if sortie.vitesse > 0.05 then horizontal.Unit else Vector3.zero, false)
	local vy = v.Y
	if sortie.vy then
		vy = sortie.vy
		humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
	end
	root.AssemblyLinearVelocity = Vector3.new(sortie.vx, vy, sortie.vz)
	return sortie
end

return Humanoide
