--[[
	PayloadMode : La Bétonnière.
	Deux manches. À chaque manche, une équipe escorte une bétonnière le long
	d'un chemin vers la base adverse ; l'autre la bloque. Puis on échange.
	- La bétonnière avance si au moins un attaquant est à côté et aucun défenseur ;
	  plus vite avec 2 ou 3 attaquants.
	- Un défenseur à côté la bloque. Laissée seule, elle recule doucement,
	  jamais en deçà du dernier point de passage atteint.
	- Gagne l'équipe qui l'a poussée le plus loin ; si les deux vont au bout,
	  la plus rapide.
	La logique de progression (sans Roblox) est dans PayloadMode.advance, testée hors Studio.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Signal = require(Shared.Signal)

local PayloadMode = {}
PayloadMode.Pushed = Signal.new() -- (info) : un attaquant a poussé 10 s de plus

local P = Config.Payload
local gameState = Net.gameState()

type RoundResult = { progress: number, time: number }

local state = {
	path = {} :: { Vector3 },
	lengths = {} :: { number }, -- longueur cumulée à chaque point
	total = 0,
	distance = 0, -- distance parcourue sur le chemin, dans le sens de l'attaquant
	checkpoint = 0,
	round = 1,
	attacker = "Rouge",
	roundStart = 0,
	lastPush = 0,
	finished = false,
	results = {} :: { [string]: RoundResult },
	model = nil :: Model?,
	pushTime = {} :: { [any]: number },
}

----------------------------------------------------------------------
-- Logique pure
----------------------------------------------------------------------
-- Nouvelle distance de la bétonnière pour un pas de temps.
-- attackers / defenders : nombre de joueurs vivants à portée.
function PayloadMode.advance(
	distance: number,
	checkpoint: number,
	total: number,
	attackers: number,
	defenders: number,
	idleTime: number,
	dt: number
): number
	if defenders > 0 then
		return distance -- bloquée
	end
	if attackers > 0 then
		local speed = P.Speed * (1 + P.ExtraPusherBonus * (math.min(attackers, 3) - 1))
		return math.min(total, distance + speed * dt)
	end
	if idleTime >= P.RollbackDelay then
		return math.max(checkpoint, distance - P.RollbackSpeed * dt)
	end
	return distance
end

-- Dernier point de passage franchi (fractions de Config.Payload.Checkpoints).
function PayloadMode.checkpointFor(distance: number, total: number): number
	local best = 0
	for _, fraction in P.Checkpoints do
		if distance >= fraction * total then
			best = math.max(best, fraction * total)
		end
	end
	return best
end

-- Équipe gagnante à partir des deux manches.
function PayloadMode.winnerOf(results: { [string]: RoundResult }): string?
	local red, blue = results.Rouge, results.Bleu
	if not red or not blue then
		return nil
	end
	if math.abs(red.progress - blue.progress) > 1e-3 then
		return if red.progress > blue.progress then "Rouge" else "Bleu"
	end
	if red.progress >= 1 and math.abs(red.time - blue.time) > 0.5 then
		return if red.time < blue.time then "Rouge" else "Bleu"
	end
	return nil
end

----------------------------------------------------------------------
-- Chemin et modèle
----------------------------------------------------------------------
local function pointAt(distance: number): (Vector3, Vector3)
	-- Le chemin est parcouru dans un sens ou l'autre selon l'attaquant.
	local d = if state.attacker == "Rouge" then distance else state.total - distance
	local path, lengths = state.path, state.lengths
	for i = 2, #path do
		if d <= lengths[i] or i == #path then
			local segment = lengths[i] - lengths[i - 1]
			local alpha = if segment > 0 then math.clamp((d - lengths[i - 1]) / segment, 0, 1) else 0
			local a, b = path[i - 1], path[i]
			local forward = (b - a).Unit
			if state.attacker ~= "Rouge" then
				forward = -forward
			end
			return a:Lerp(b, alpha), forward
		end
	end
	return path[1], Vector3.xAxis
end

local function buildModel(): Model
	local model = Instance.new("Model")
	model.Name = "Betonniere"
	local function piece(name: string, size: Vector3, color: Color3, shape: Enum.PartType?): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.Color = color
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Material = Enum.Material.SmoothPlastic
		if shape then
			p.Shape = shape
		end
		p.Parent = model
		return p
	end
	piece("Chassis", Vector3.new(5, 1.5, 9), Color3.fromRGB(70, 70, 75))
	piece("Cabine", Vector3.new(5, 4, 3), Color3.fromRGB(240, 200, 60))
	piece("Cuve", Vector3.new(6, 4.6, 4.6), Color3.fromRGB(230, 230, 230), Enum.PartType.Cylinder)
	for i = 1, 4 do
		piece("Roue" .. i, Vector3.new(0.8, 2.2, 2.2), Color3.fromRGB(30, 30, 30), Enum.PartType.Cylinder)
	end
	local ring =
		piece("Zone", Vector3.new(0.2, P.Radius * 2, P.Radius * 2), Color3.new(1, 1, 1), Enum.PartType.Cylinder)
	ring.Material = Enum.Material.Neon
	ring.Transparency = 0.75
	model.PrimaryPart = model:FindFirstChild("Chassis") :: BasePart
	model.Parent = workspace
	return model
end

local function placeModel(spin: number)
	local model = state.model
	if not model then
		return
	end
	local position, forward = pointAt(state.distance)
	local base = CFrame.lookAt(position + Vector3.new(0, 1.8, 0), position + Vector3.new(0, 1.8, 0) + forward)
	local function set(name: string, cf: CFrame)
		local p = model:FindFirstChild(name)
		if p and p:IsA("BasePart") then
			p.CFrame = cf
		end
	end
	set("Chassis", base)
	set("Cabine", base * CFrame.new(0, 2.6, -3))
	-- La cuve tourne pendant qu'on pousse
	set("Cuve", base * CFrame.new(0, 3.2, 1.5) * CFrame.Angles(0, math.rad(90), 0) * CFrame.Angles(spin, 0, 0))
	set("Roue1", base * CFrame.new(-2.7, -0.6, -3))
	set("Roue2", base * CFrame.new(2.7, -0.6, -3))
	set("Roue3", base * CFrame.new(-2.7, -0.6, 3))
	set("Roue4", base * CFrame.new(2.7, -0.6, 3))
	set("Zone", CFrame.new(position + Vector3.new(0, 0.15, 0)) * CFrame.Angles(0, 0, math.rad(90)))
	local cuve = model:FindFirstChild("Cuve")
	local color = Config.Teams[state.attacker].Color
	if cuve and cuve:IsA("BasePart") then
		cuve.Color = color:Lerp(Color3.new(1, 1, 1), 0.35)
	end
	local zone = model:FindFirstChild("Zone")
	if zone and zone:IsA("BasePart") then
		zone.Color = color
	end
end

local function publish()
	local fraction = if state.total > 0 then state.distance / state.total else 0
	gameState:SetAttribute("PayloadProgress", fraction)
	gameState:SetAttribute("PayloadAttacker", state.attacker)
	gameState:SetAttribute("PayloadRound", state.round)
	-- Le tableau des scores montre la meilleure progression de chaque équipe, en %
	for _, team in { "Rouge", "Bleu" } do
		local result = state.results[team]
		local value = if team == state.attacker then fraction elseif result then result.progress else 0
		gameState:SetAttribute("Score" .. team, math.floor(value * 100))
	end
end

----------------------------------------------------------------------
-- API pour GameService
----------------------------------------------------------------------
function PayloadMode.setup(path: { Vector3 })
	state.path = path
	state.lengths = { 0 }
	for i = 2, #path do
		state.lengths[i] = state.lengths[i - 1] + (path[i] - path[i - 1]).Magnitude
	end
	state.total = state.lengths[#path] or 0
end

local function startRound(round: number, now: number)
	state.round = round
	state.attacker = if round == 1 then "Rouge" else "Bleu"
	state.distance = 0
	state.checkpoint = 0
	state.roundStart = now
	state.lastPush = now
	state.finished = false
	state.pushTime = {}
	if not state.model then
		state.model = buildModel()
	end
	placeModel(0)
	publish()
end

function PayloadMode.start(now: number)
	state.results = {}
	startRound(1, now)
end

function PayloadMode.attacker(): string
	return state.attacker
end

function PayloadMode.round(): number
	return state.round
end

-- Position actuelle (objectif des bots).
function PayloadMode.position(): Vector3?
	if not state.model then
		return nil
	end
	return (pointAt(state.distance))
end

local spin = 0
function PayloadMode.tick(dt: number, combatants: { any }, now: number)
	if state.finished or state.total <= 0 then
		return
	end
	local position = pointAt(state.distance)
	local attackers, defenders = 0, 0
	local pushers = {}
	for _, info in combatants do
		if info.alive then
			local offset = info.root.Position - position
			if Vector3.new(offset.X, 0, offset.Z).Magnitude <= P.Radius and math.abs(offset.Y) < 10 then
				if info.team == state.attacker then
					attackers += 1
					table.insert(pushers, info)
				elseif info.team == "Rouge" or info.team == "Bleu" then
					defenders += 1
				end
			end
		end
	end
	if attackers > 0 and defenders == 0 then
		state.lastPush = now
		for _, info in pushers do
			local total = (state.pushTime[info] or 0) + dt
			if math.floor(total / 10) > math.floor((state.pushTime[info] or 0) / 10) then
				PayloadMode.Pushed:Fire(info)
			end
			state.pushTime[info] = total
		end
	end
	local before = state.distance
	state.distance = PayloadMode.advance(
		state.distance,
		state.checkpoint,
		state.total,
		attackers,
		defenders,
		now - state.lastPush,
		dt
	)
	local checkpoint = PayloadMode.checkpointFor(state.distance, state.total)
	if checkpoint > state.checkpoint then
		state.checkpoint = checkpoint
		gameState:SetAttribute("PayloadCheckpoint", now)
	end
	if state.distance ~= before then
		spin += dt * 4
	end
	placeModel(spin)
	publish()
	if state.distance >= state.total then
		state.finished = true
	end
end

-- La manche en cours est-elle finie (bétonnière arrivée ou temps écoulé) ?
function PayloadMode.roundOver(now: number): boolean
	return state.finished or now - state.roundStart >= P.RoundDuration
end

-- Termine la manche. Retourne true s'il reste une manche à jouer.
function PayloadMode.endRound(now: number): boolean
	state.results[state.attacker] = {
		progress = if state.total > 0 then state.distance / state.total else 0,
		time = now - state.roundStart,
	}
	if state.round == 1 then
		startRound(2, now)
		return true
	end
	state.finished = true
	publish()
	return false
end

function PayloadMode.winner(): string?
	return PayloadMode.winnerOf(state.results)
end

function PayloadMode.clear()
	if state.model then
		state.model:Destroy()
		state.model = nil
	end
	state.results = {}
	state.finished = false
	for _, name in { "PayloadProgress", "PayloadAttacker", "PayloadRound", "PayloadCheckpoint" } do
		gameState:SetAttribute(name, nil)
	end
end

return PayloadMode
