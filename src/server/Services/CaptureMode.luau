--[[
	CaptureMode : mode Prise de chantier.
	Trois zones. Une équipe gagne 1 point toutes les 2 s par zone tenue.
	Première à 300 points, ou meilleur score après 8 minutes.
	Capture d'une zone neutre : 6 s avec un joueur, plus rapide à plusieurs (max x2,5).
	Zone contestée : capture gelée tant que les deux équipes sont dedans.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Signal = require(Shared.Signal)
local Net = require(Shared.Net)

local CaptureMode = {}
CaptureMode.ZoneCaptured = Signal.new() -- (zoneId: string, team: string, capturers: { Info })

export type Zone = {
	id: string,
	position: Vector3,
	part: BasePart,
	owner: string?,
	progress: number, -- -1 (Bleu) .. 0 (neutre) .. 1 (Rouge)
	contested: boolean,
	machine: Model?,
}

local zones: { Zone } = {}
local scores = { Rouge = 0, Bleu = 0 }
local pointClock = 0
local gameState = Net.gameState()
local zoneCapturedRemote = Net.get("ZoneCaptured")

local function sideOf(team: string): number
	return if team == "Rouge" then 1 else -1
end

local function refreshZoneVisual(zone: Zone)
	local part = zone.part
	part:SetAttribute("Owner", zone.owner or "")
	part:SetAttribute("Progress", zone.progress)
	part:SetAttribute("Contested", zone.contested)
	local white = Color3.fromRGB(245, 240, 230)
	if zone.owner then
		part.Color = Config.Teams[zone.owner].Color
	elseif zone.progress > 0 then
		part.Color = white:Lerp(Config.Teams.Rouge.Color, zone.progress)
	elseif zone.progress < 0 then
		part.Color = white:Lerp(Config.Teams.Bleu.Color, -zone.progress)
	else
		part.Color = white
	end
end

-- Le petit plus loufoque : une machine absurde aux couleurs de l'équipe apparaît.
local function spawnMachine(zone: Zone, team: string)
	if zone.machine then
		zone.machine:Destroy()
	end
	local color = Config.Teams[team].Color
	local accent = Config.Teams[team].Secondary
	local model = Instance.new("Model")
	model.Name = "MachineAbsurde"
	local base = zone.position + Vector3.new(-9, 0, 9)

	local function piece(size: Vector3, cf: CFrame, c: Color3, shape: Enum.PartType?)
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Material = Enum.Material.SmoothPlastic
		p.Size = size
		p.CFrame = cf
		p.Color = c
		if shape then
			p.Shape = shape
		end
		p.Parent = model
		return p
	end

	if zone.id == "A" then
		-- Canon à confettis
		piece(Vector3.new(3, 2, 3), CFrame.new(base + Vector3.new(0, 1, 0)), accent)
		piece(
			Vector3.new(7, 2.4, 2.4),
			CFrame.new(base + Vector3.new(0, 4, 0)) * CFrame.Angles(0, 0, math.rad(60)),
			color,
			Enum.PartType.Cylinder
		)
	elseif zone.id == "B" then
		-- Nain de jardin géant
		piece(
			Vector3.new(6, 5, 5),
			CFrame.new(base + Vector3.new(0, 3, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			color,
			Enum.PartType.Cylinder
		)
		piece(
			Vector3.new(4, 4, 4),
			CFrame.new(base + Vector3.new(0, 8, 0)),
			Color3.fromRGB(255, 205, 160),
			Enum.PartType.Ball
		)
		piece(Vector3.new(3, 2.5, 2.5), CFrame.new(base + Vector3.new(0, 7, -1.2)), Color3.new(1, 1, 1))
		piece(
			Vector3.new(5, 3.6, 3.6),
			CFrame.new(base + Vector3.new(0, 11.5, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			accent,
			Enum.PartType.Cylinder
		)
	else
		-- Fontaine à soda
		piece(
			Vector3.new(2, 6, 6),
			CFrame.new(base + Vector3.new(0, 1, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			accent,
			Enum.PartType.Cylinder
		)
		piece(
			Vector3.new(6, 1.6, 1.6),
			CFrame.new(base + Vector3.new(0, 5, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			color,
			Enum.PartType.Cylinder
		)
		piece(
			Vector3.new(3.5, 3.5, 3.5),
			CFrame.new(base + Vector3.new(0, 8.5, 0)),
			color:Lerp(Color3.new(1, 1, 1), 0.4),
			Enum.PartType.Ball
		)
	end
	model.Parent = zone.part
	zone.machine = model
end

function CaptureMode.setup(zoneDefs: { { id: string, position: Vector3, part: BasePart } })
	zones = {}
	for _, def in zoneDefs do
		table.insert(zones, {
			id = def.id,
			position = def.position,
			part = def.part,
			owner = nil,
			progress = 0,
			contested = false,
			machine = nil,
		})
	end
	CaptureMode.reset()
end

function CaptureMode.reset()
	scores.Rouge = 0
	scores.Bleu = 0
	pointClock = 0
	for _, zone in zones do
		zone.owner = nil
		zone.progress = 0
		zone.contested = false
		if zone.machine then
			zone.machine:Destroy()
			zone.machine = nil
		end
		refreshZoneVisual(zone)
	end
	gameState:SetAttribute("ScoreRouge", 0)
	gameState:SetAttribute("ScoreBleu", 0)
end

function CaptureMode.zones(): { Zone }
	return zones
end

function CaptureMode.scores()
	return scores
end

local function isInside(zone: Zone, position: Vector3): boolean
	local offset = position - zone.position
	local flat = Vector3.new(offset.X, 0, offset.Z).Magnitude
	return flat <= Config.Match.ZoneRadius and offset.Y > -4 and offset.Y < Config.Match.ZoneHeight
end

-- combatants : combattants vivants des deux équipes de match.
function CaptureMode.tick(dt: number, combatants: { any })
	local rules = Config.Match
	for _, zone in zones do
		local present = { Rouge = {}, Bleu = {} }
		for _, info in combatants do
			if present[info.team] and isInside(zone, info.root.Position) then
				table.insert(present[info.team], info)
			end
		end
		local red, blue = #present.Rouge, #present.Bleu
		local before = zone.progress
		zone.contested = red > 0 and blue > 0

		if not zone.contested and (red > 0 or blue > 0) then
			local team = if red > 0 then "Rouge" else "Bleu"
			local count = math.max(red, blue)
			local side = sideOf(team)
			local multiplier = math.min(1 + (count - 1) * rules.CaptureBonusPerPlayer, rules.CaptureMaxMultiplier)
			local rate = multiplier / rules.CaptureTime
			if zone.owner ~= team then
				zone.progress = math.clamp(zone.progress + side * rate * dt, -1, 1)
				-- La zone adverse est d'abord neutralisée.
				if zone.owner and (zone.progress * sideOf(zone.owner)) <= 0 then
					zone.owner = nil
				end
				if zone.progress * side >= 1 then
					zone.owner = team
					zone.progress = side
					spawnMachine(zone, team)
					zoneCapturedRemote:FireAllClients(zone.id, team, zone.position)
					CaptureMode.ZoneCaptured:Fire(zone.id, team, present[team])
				end
			end
		elseif red == 0 and blue == 0 then
			-- Personne : la jauge revient doucement vers l'état du propriétaire.
			local target = if zone.owner then sideOf(zone.owner) else 0
			local step = dt / (rules.CaptureTime * 2)
			if zone.progress < target then
				zone.progress = math.min(target, zone.progress + step)
			elseif zone.progress > target then
				zone.progress = math.max(target, zone.progress - step)
			end
		end

		if zone.progress ~= before or zone.part:GetAttribute("Contested") ~= zone.contested then
			refreshZoneVisual(zone)
		end
	end

	-- Points : 1 point toutes les PointInterval secondes par zone tenue.
	pointClock += dt
	while pointClock >= rules.PointInterval do
		pointClock -= rules.PointInterval
		for _, zone in zones do
			if zone.owner then
				scores[zone.owner] += 1
			end
		end
	end
	gameState:SetAttribute("ScoreRouge", scores.Rouge)
	gameState:SetAttribute("ScoreBleu", scores.Bleu)
end

return CaptureMode
