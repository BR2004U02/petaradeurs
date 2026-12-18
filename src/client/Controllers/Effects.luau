--[[
	Effects : retours visuels côté client (traçantes, impacts, confettis,
	chiffres de dégâts, flash de la cible). Objets réutilisés quand c'est
	fréquent (traçantes, chiffres), pour ne pas créer et détruire en boucle.
]]

local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local Effects = {}

local fx = workspace:FindFirstChild("Fx")
if not fx then
	fx = Instance.new("Folder")
	fx.Name = "Fx"
	fx.Parent = workspace
end
Effects.folder = fx
Effects.lowQuality = false -- onglet Réglages : moins de confettis et de nuages

-- Mode économie : les déchets posés au sol (Map.HabillageSol.Dechets, voir Sol.luau)
-- sont retirés sur ce client seulement ; ils reviennent quand le mode est coupé.
local clutter: Instance? = nil
local clutterHome: Instance? = nil

local function applyClutter()
	if Effects.lowQuality then
		local map = workspace:FindFirstChild("Map")
		local habillage = map and map:FindFirstChild("HabillageSol")
		local dechets = habillage and habillage:FindFirstChild("Dechets")
		if dechets then
			clutter, clutterHome = dechets, habillage
			dechets.Parent = nil
		end
	elseif clutter and clutterHome and clutterHome.Parent then
		clutter.Parent = clutterHome
		clutter, clutterHome = nil, nil
	end
end

function Effects.setLowQuality(low: boolean)
	Effects.lowQuality = low
	applyClutter()
end

-- Une nouvelle carte arrive à chaque partie : on réapplique le réglage.
workspace.ChildAdded:Connect(function(child)
	if child.Name == "Map" then
		task.spawn(function()
			local habillage = child:WaitForChild("HabillageSol", 20)
			if habillage and habillage:WaitForChild("Dechets", 10) then
				if clutter and clutterHome ~= habillage then
					clutter:Destroy() -- déchets de l'ancienne carte, gardés hors du jeu
				end
				clutter, clutterHome = nil, nil
				applyClutter()
			end
		end)
	end
end)

local CONFETTI_COLORS = {
	Color3.fromRGB(255, 90, 90),
	Color3.fromRGB(255, 214, 40),
	Color3.fromRGB(80, 200, 255),
	Color3.fromRGB(120, 230, 120),
	Color3.fromRGB(240, 120, 255),
	Color3.fromRGB(255, 255, 255),
}

local function basicPart(size: Vector3, color: Color3): Part
	local p = Instance.new("Part")
	p.Size = size
	p.Color = color
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.Neon
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	return p
end

----------------------------------------------------------------------
-- Traçantes (pool)
----------------------------------------------------------------------
local tracerPool: { Part } = {}
local activeTracers: { { part: Part, t: number, life: number } } = {}

function Effects.tracer(from: Vector3, to: Vector3, color: Color3?, width: number?)
	local length = (to - from).Magnitude
	if length < 0.5 then
		return
	end
	local part = table.remove(tracerPool) or basicPart(Vector3.one, Color3.new(1, 1, 1))
	local w = width or 0.12
	part.Size = Vector3.new(w, w, length)
	part.CFrame = CFrame.lookAt((from + to) / 2, to)
	part.Color = color or Color3.fromRGB(255, 230, 140)
	part.Transparency = 0.1
	part.Parent = fx
	table.insert(activeTracers, { part = part, t = 0, life = 0.07 })
end

----------------------------------------------------------------------
-- Étincelles et poussière (un émetteur réutilisé)
----------------------------------------------------------------------
local emitterHost = basicPart(Vector3.one, Color3.new(1, 1, 1))
emitterHost.Transparency = 1
emitterHost.Name = "EmitterHost"
emitterHost.Parent = fx
local emitterAttachment = Instance.new("Attachment")
emitterAttachment.Parent = emitterHost

local sparks = Instance.new("ParticleEmitter")
sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
sparks.Color = ColorSequence.new(Color3.fromRGB(255, 230, 120), Color3.fromRGB(255, 140, 40))
sparks.Size = NumberSequence.new(0.35, 0)
sparks.Lifetime = NumberRange.new(0.15, 0.3)
sparks.Speed = NumberRange.new(12, 22)
sparks.SpreadAngle = Vector2.new(60, 60)
sparks.LightEmission = 1
sparks.Enabled = false
sparks.Parent = emitterAttachment

local dust = Instance.new("ParticleEmitter")
dust.Texture = "rbxasset://textures/particles/smoke_main.dds"
dust.Color = ColorSequence.new(Color3.fromRGB(230, 210, 180))
dust.Size = NumberSequence.new(0.6, 1.8)
dust.Transparency = NumberSequence.new(0.3, 1)
dust.Lifetime = NumberRange.new(0.3, 0.5)
dust.Speed = NumberRange.new(2, 5)
dust.SpreadAngle = Vector2.new(40, 40)
dust.Enabled = false
dust.Parent = emitterAttachment

function Effects.impact(position: Vector3, normal: Vector3?)
	-- On oriente l'émetteur (qui émet vers son haut) selon la normale de la surface.
	local up = normal or Vector3.yAxis
	local side = if math.abs(up.Y) > 0.95 then Vector3.xAxis else Vector3.yAxis
	local right = side:Cross(up).Unit
	emitterHost.CFrame = CFrame.fromMatrix(position, right, up)
	sparks:Emit(6)
	dust:Emit(2)
end

----------------------------------------------------------------------
-- Confettis (à la place du sang, évidemment)
----------------------------------------------------------------------
function Effects.confetti(position: Vector3, direction: Vector3?, count: number?, power: number?)
	local n = count or 20
	if Effects.lowQuality then
		n = math.ceil(n * 0.35)
	end
	local strength = power or 30
	local push = (direction or Vector3.zero) * strength * 0.6
	for _ = 1, n do
		local p = basicPart(Vector3.new(0.5, 0.06, 0.35), CONFETTI_COLORS[math.random(1, #CONFETTI_COLORS)])
		p.Material = Enum.Material.SmoothPlastic
		p.Anchored = false
		p.CanCollide = true -- les confettis retombent sur le sol
		p.Massless = true
		p.CFrame = CFrame.new(position) * CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6)
		p.Parent = fx
		p.AssemblyLinearVelocity = push
			+ Vector3.new(math.random() * 2 - 1, math.random() * 1.2 + 0.4, math.random() * 2 - 1) * strength
		p.AssemblyAngularVelocity = Vector3.new(math.random(-20, 20), math.random(-20, 20), math.random(-20, 20))
		Debris:AddItem(p, 1.6 + math.random() * 0.6)
	end
end

-- Effets d'élimination du Casier (Shared.Catalog, sorte « Effet »).
local function pick(colors: { Color3 }): Color3
	return colors[math.random(1, #colors)]
end

local function fling(p: BasePart, push: Vector3, strength: number, life: number)
	p.Anchored = false
	p.CanCollide = true
	p.Massless = true
	p.Parent = fx
	p.AssemblyLinearVelocity = push
		+ Vector3.new(math.random() * 2 - 1, math.random() * 1.2 + 0.4, math.random() * 2 - 1) * strength
	p.AssemblyAngularVelocity = Vector3.new(math.random(-15, 15), math.random(-15, 15), math.random(-15, 15))
	Debris:AddItem(p, life + math.random() * 0.5)
end

function Effects.killEffect(item: any, position: Vector3, direction: Vector3?)
	local colors = item.Colors or { item.Color or Color3.new(1, 1, 1) }
	local style = item.Style
	local scale = if Effects.lowQuality then 0.35 else 1
	local push = (direction or Vector3.zero) * 12
	if style == "Bulles" then
		for _ = 1, math.ceil(14 * scale) do
			local s = 0.5 + math.random() * 0.9
			local ball = basicPart(Vector3.one * s, pick(colors))
			ball.Shape = Enum.PartType.Ball
			ball.Material = Enum.Material.Glass
			ball.Transparency = 0.45
			ball.CFrame =
				CFrame.new(position + Vector3.new(math.random() * 3 - 1.5, math.random() * 2, math.random() * 3 - 1.5))
			ball.Parent = fx
			local rise = 2.5 + math.random() * 3
			local tween = TweenService:Create(ball, TweenInfo.new(1.1 + math.random() * 0.5, Enum.EasingStyle.Sine), {
				CFrame = ball.CFrame + Vector3.new(0, rise, 0),
				Size = Vector3.one * s * 1.4,
				Transparency = 1,
			})
			tween:Play()
			Debris:AddItem(ball, 1.8)
		end
	elseif style == "Etoiles" then
		for _ = 1, math.ceil(16 * scale) do
			local star = basicPart(Vector3.new(0.6, 0.6, 0.12), pick(colors))
			star.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(45))
			fling(star, push, 26, 1.2)
		end
	elseif style == "Sardines" then
		-- Une pluie de petits poissons argentés qui retombent sur la victime.
		for _ = 1, math.ceil(12 * scale) do
			local fish = basicPart(Vector3.new(0.35, 0.3, 1.1), pick(colors))
			fish.Material = Enum.Material.Foil
			fish.CFrame = CFrame.new(
				position + Vector3.new(math.random() * 4 - 2, 5 + math.random() * 3, math.random() * 4 - 2)
			) * CFrame.Angles(math.random() * 6, math.random() * 6, 0)
			fling(fish, Vector3.zero, 3, 1.8)
		end
	elseif style == "Frites" then
		for _ = 1, math.ceil(16 * scale) do
			local fry = basicPart(Vector3.new(0.22, 0.22, 1.2), colors[1])
			fry.Material = Enum.Material.SmoothPlastic
			fry.CFrame = CFrame.new(position) * CFrame.Angles(math.random() * 6, math.random() * 6, 0)
			fling(fry, push, 28, 1.6)
		end
		for _ = 1, math.ceil(5 * scale) do
			local drop = basicPart(Vector3.one * 0.35, colors[2] or colors[1])
			drop.Shape = Enum.PartType.Ball
			drop.CFrame = CFrame.new(position)
			fling(drop, push, 22, 1.2)
		end
	elseif style == "Artifice" then
		-- Une fusée qui monte, puis éclate en étincelles de toutes les couleurs.
		local rocket = basicPart(Vector3.one * 0.6, pick(colors))
		rocket.Shape = Enum.PartType.Ball
		rocket.CFrame = CFrame.new(position)
		rocket.Parent = fx
		local top = position + Vector3.new(0, 7, 0)
		TweenService:Create(rocket, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			CFrame = CFrame.new(top),
		}):Play()
		Debris:AddItem(rocket, 0.45)
		task.delay(0.4, function()
			for _ = 1, math.ceil(26 * scale) do
				local spark = basicPart(Vector3.one * 0.4, pick(colors))
				spark.CFrame = CFrame.new(top)
				fling(spark, Vector3.zero, 24, 1.1)
			end
		end)
	else
		-- Confettis aux couleurs de l'objet
		for _ = 1, math.ceil(30 * scale) do
			local p = basicPart(Vector3.new(0.5, 0.06, 0.35), pick(colors))
			p.Material = Enum.Material.SmoothPlastic
			p.CFrame = CFrame.new(position) * CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6)
			fling(p, push, 34, 1.6)
		end
	end
end

-- Petit nuage rond (double saut, Ruade)
function Effects.puff(position: Vector3, size: number?)
	local s = size or 2
	for i = 1, 4 do
		local ball = basicPart(Vector3.one * s, Color3.new(1, 1, 1))
		ball.Shape = Enum.PartType.Ball
		ball.Material = Enum.Material.SmoothPlastic
		ball.Transparency = 0.2
		local angle = i / 4 * math.pi * 2
		ball.CFrame = CFrame.new(position + Vector3.new(math.cos(angle), 0, math.sin(angle)) * s * 0.4)
		ball.Parent = fx
		local tween = TweenService:Create(ball, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = Vector3.one * s * 2,
			Transparency = 1,
			CFrame = ball.CFrame + Vector3.new(math.cos(angle), 0.3, math.sin(angle)) * s,
		})
		tween:Play()
		Debris:AddItem(ball, 0.4)
	end
end

----------------------------------------------------------------------
-- Flash blanc de la cible touchée
----------------------------------------------------------------------
function Effects.flash(model: Instance)
	if not model:IsA("Model") then
		return
	end
	local existing = model:FindFirstChild("HitFlash")
	if existing then
		existing:Destroy()
	end
	local highlight = Instance.new("Highlight")
	highlight.Name = "HitFlash"
	highlight.FillColor = Color3.new(1, 1, 1)
	highlight.FillTransparency = 0.25
	highlight.OutlineTransparency = 1
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.Parent = model
	Debris:AddItem(highlight, 0.08)
end

----------------------------------------------------------------------
-- Chiffres de dégâts flottants (pool), jaunes pour la tête
----------------------------------------------------------------------
type Number = { part: Part, gui: BillboardGui, label: TextLabel, t: number, origin: Vector3, drift: Vector3 }
local numberPool: { Number } = {}
local activeNumbers: { Number } = {}

local function newNumber(): Number
	local part = basicPart(Vector3.new(0.1, 0.1, 0.1), Color3.new(1, 1, 1))
	part.Transparency = 1
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(120, 50)
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	gui.Adornee = part
	gui.Parent = part
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextStrokeTransparency = 0
	label.Parent = gui
	return { part = part, gui = gui, label = label, t = 0, origin = Vector3.zero, drift = Vector3.zero }
end

function Effects.damageNumber(position: Vector3, amount: number, headshot: boolean, killed: boolean, heal: boolean?)
	local n = table.remove(numberPool) or newNumber()
	n.t = 0
	n.origin = position + Vector3.new(0, 1.5, 0)
	n.drift = Vector3.new(math.random() * 2 - 1, 0, math.random() * 2 - 1)
	n.label.Text = if heal then "+" .. tostring(amount) else tostring(amount)
	n.label.TextColor3 = if heal
		then Color3.fromRGB(110, 235, 110)
		elseif headshot then Color3.fromRGB(255, 220, 40)
		else Color3.new(1, 1, 1)
	n.label.TextTransparency = 0
	n.label.TextStrokeTransparency = 0
	n.gui.Size = if killed
		then UDim2.fromOffset(170, 70)
		elseif headshot then UDim2.fromOffset(140, 58)
		else UDim2.fromOffset(110, 46)
	n.part.Position = n.origin
	n.part.Parent = fx
	table.insert(activeNumbers, n)
end

----------------------------------------------------------------------
-- Corde du grappin (Perchoir)
----------------------------------------------------------------------
function Effects.rope(fromPart: BasePart, to: Vector3, duration: number)
	local anchor = basicPart(Vector3.new(0.4, 0.4, 0.4), Color3.fromRGB(200, 170, 60))
	anchor.Material = Enum.Material.SmoothPlastic
	anchor.Position = to
	anchor.Parent = fx
	local a0 = Instance.new("Attachment")
	a0.Parent = fromPart
	local a1 = Instance.new("Attachment")
	a1.Parent = anchor
	local beam = Instance.new("Beam")
	beam.Attachment0 = a0
	beam.Attachment1 = a1
	beam.Width0 = 0.25
	beam.Width1 = 0.25
	beam.Color = ColorSequence.new(Color3.fromRGB(120, 90, 60))
	beam.FaceCamera = true
	beam.Segments = 1
	beam.Parent = anchor
	task.delay(duration, function()
		a0:Destroy()
		anchor:Destroy()
	end)
end

----------------------------------------------------------------------
-- Animation des objets du pool
----------------------------------------------------------------------
RunService.RenderStepped:Connect(function(dt)
	for i = #activeTracers, 1, -1 do
		local tracer = activeTracers[i]
		tracer.t += dt
		local alpha = tracer.t / tracer.life
		if alpha >= 1 then
			tracer.part.Parent = nil
			table.insert(tracerPool, tracer.part)
			table.remove(activeTracers, i)
		else
			tracer.part.Transparency = 0.1 + 0.9 * alpha
		end
	end
	for i = #activeNumbers, 1, -1 do
		local n = activeNumbers[i]
		n.t += dt
		local life = 0.9
		if n.t >= life then
			n.part.Parent = nil
			table.insert(numberPool, n)
			table.remove(activeNumbers, i)
		else
			local rise = 1 - (1 - n.t / life) ^ 3
			n.part.Position = n.origin + Vector3.new(0, rise * 3, 0) + n.drift * rise
			local fade = math.clamp((n.t - 0.55) / (life - 0.55), 0, 1)
			n.label.TextTransparency = fade
			n.label.TextStrokeTransparency = fade
		end
	end
end)

return Effects
