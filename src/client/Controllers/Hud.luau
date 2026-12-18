--[[
	Hud : toute l'interface, construite en code.
	Score et zones en haut, PV en bas à gauche, capacité en bas au centre,
	viseur et marqueur de touche au centre, kill feed en haut à droite,
	panneau du lobby (JOUER), écran de réapparition avec choix de classe,
	écran de fin de manche, et boutons tactiles sur mobile.
]]

local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Stats = game:GetService("Stats")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Modes = require(Shared.Modes)
local Net = require(Shared.Net)
local Input = require(script.Parent.Input)
local LobbyCamera = require(script.Parent.LobbyCamera)

local player = Players.LocalPlayer
local gameState = Net.gameState()

local Hud = {}

local YELLOW = Color3.fromRGB(255, 214, 40)
local INK = Color3.fromRGB(25, 22, 30)
local WHITE = Color3.new(1, 1, 1)
local FONT = Enum.Font.FredokaOne

local isTouch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local gui: ScreenGui
local refs: { [string]: any } = {}
local callbacks: { [string]: (...any) -> () } = {}
local menuOpen = false
local overlayOpen = false
local resultsUntil = 0

----------------------------------------------------------------------
-- Petits constructeurs
----------------------------------------------------------------------
local function frame(parent: Instance, props: { [string]: any }): Frame
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.BackgroundColor3 = INK
	for k, v in props do
		(f :: any)[k] = v
	end
	f.Parent = parent
	return f
end

local function corner(parent: Instance, radius: number?)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 10)
	c.Parent = parent
end

local function stroke(parent: Instance, thickness: number?)
	local s = Instance.new("UIStroke")
	s.Thickness = thickness or 3
	s.Color = INK
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
end

local function text(parent: Instance, props: { [string]: any }): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Font = FONT
	t.TextColor3 = WHITE
	t.TextScaled = true
	t.TextStrokeTransparency = 0.2
	for k, v in props do
		(t :: any)[k] = v
	end
	t.Parent = parent
	return t
end

local function button(
	parent: Instance,
	label: string,
	color: Color3,
	props: { [string]: any },
	onClick: () -> ()
): TextButton
	local b = Instance.new("TextButton")
	b.AutoButtonColor = true
	b.BackgroundColor3 = color
	b.BorderSizePixel = 0
	b.Font = FONT
	b.Text = label
	b.TextColor3 = INK
	b.TextScaled = true
	for k, v in props do
		(b :: any)[k] = v
	end
	corner(b, 12)
	stroke(b, 3)
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 6)
	pad.PaddingBottom = UDim.new(0, 6)
	pad.Parent = b
	b.Activated:Connect(function()
		-- Petit rebond élastique, dans le ton du jeu
		local size = b.Size
		local scale = Instance.new("UIScale")
		scale.Scale = 0.9
		scale.Parent = b
		TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
			:Play()
		task.delay(0.3, function()
			scale:Destroy()
		end)
		b.Size = size
		onClick()
	end)
	b.Parent = parent
	return b
end

local function formatTime(seconds: number): string
	seconds = math.max(0, math.floor(seconds))
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

----------------------------------------------------------------------
-- Construction
----------------------------------------------------------------------
local function buildScoreboard()
	local bar = frame(gui, {
		Name = "Score",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.fromOffset(380, 92),
		BackgroundTransparency = 1,
	})
	local red = frame(bar, { Size = UDim2.fromOffset(120, 48), BackgroundColor3 = Config.Teams.Rouge.Color })
	corner(red)
	stroke(red)
	local blue = frame(bar, {
		Size = UDim2.fromOffset(120, 48),
		Position = UDim2.fromOffset(260, 0),
		BackgroundColor3 = Config.Teams.Bleu.Color,
	})
	corner(blue)
	stroke(blue)
	local timer = frame(
		bar,
		{ Size = UDim2.fromOffset(120, 40), Position = UDim2.fromOffset(130, 4), BackgroundTransparency = 0.25 }
	)
	corner(timer)
	refs.scoreRed = text(red, { Size = UDim2.fromScale(1, 1), Text = "0" })
	refs.scoreBlue = text(blue, { Size = UDim2.fromScale(1, 1), Text = "0" })
	refs.timer = text(timer, { Size = UDim2.fromScale(1, 1), Text = "8:00", TextColor3 = YELLOW })
	-- Objectif du mode (Bétonnière : qui pousse et où elle en est)
	refs.objective = text(gui, {
		Name = "Objectif",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 104),
		Size = UDim2.fromOffset(440, 26),
		Text = "",
		Visible = false,
	})

	refs.zones = {}
	for i, id in { "A", "B", "C" } do
		local pill = frame(bar, {
			Size = UDim2.fromOffset(46, 34),
			Position = UDim2.fromOffset(190 - 23 + (i - 2) * 56, 54),
			BackgroundColor3 = WHITE,
			ClipsDescendants = true,
		})
		corner(pill, 17)
		stroke(pill, 3)
		local fill = frame(pill, { Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE })
		local label = text(pill, { Size = UDim2.fromScale(1, 1), Text = id, ZIndex = 2 })
		refs.zones[id] = { pill = pill, fill = fill, label = label }
	end
	refs.scoreboard = bar
end

local function buildCrosshair()
	local holder = frame(gui, {
		Name = "Viseur",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(80, 80),
		BackgroundTransparency = 1,
	})
	refs.crosshair = holder
	local dot = frame(holder, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(4, 4),
		BackgroundColor3 = WHITE,
	})
	corner(dot, 2)
	refs.crossLines = {}
	for i, dir in { Vector2.new(1, 0), Vector2.new(-1, 0), Vector2.new(0, 1), Vector2.new(0, -1) } do
		local horizontal = dir.Y == 0
		local line = frame(holder, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = if horizontal then UDim2.fromOffset(10, 2) else UDim2.fromOffset(2, 10),
			BackgroundColor3 = WHITE,
		})
		local outline = Instance.new("UIStroke")
		outline.Thickness = 1
		outline.Color = INK
		outline.Parent = line
		refs.crossLines[i] = { line = line, dir = dir }
	end
	-- Marqueur de touche : un X fait de quatre traits
	local marker = frame(holder, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(40, 40),
		BackgroundTransparency = 1,
		Visible = false,
	})
	refs.hitmarker = marker
	refs.hitLines = {}
	for i = 0, 3 do
		local angle = 45 + i * 90
		local rad = math.rad(angle)
		local line = frame(marker, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, math.cos(rad) * 11, 0.5, math.sin(rad) * 11),
			Size = UDim2.fromOffset(12, 3),
			Rotation = angle,
			BackgroundColor3 = WHITE,
		})
		table.insert(refs.hitLines, line)
	end
	-- Jauge de charge du Canon à piston
	local charge = frame(holder, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, 6),
		Size = UDim2.fromOffset(70, 8),
		BackgroundTransparency = 0.3,
		Visible = false,
	})
	corner(charge, 4)
	refs.chargeBar = charge
	refs.chargeFill = frame(charge, { Size = UDim2.fromScale(0, 1), BackgroundColor3 = YELLOW })
	refs.ammo = text(holder, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(1, 8, 0.5, 18),
		Size = UDim2.fromOffset(110, 22),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
		Visible = false,
	})
	corner(refs.chargeFill, 4)
end

local function buildVitals()
	local box = frame(gui, {
		Name = "Vitals",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 16, 1, -16),
		Size = UDim2.fromOffset(260, 70),
		BackgroundTransparency = 0.25,
	})
	corner(box, 12)
	refs.classLabel = text(box, {
		Position = UDim2.fromOffset(12, 4),
		Size = UDim2.new(1, -24, 0, 24),
		Text = "Bagarreur",
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local bar = frame(box, {
		Position = UDim2.fromOffset(12, 34),
		Size = UDim2.new(1, -24, 0, 26),
		BackgroundColor3 = Color3.fromRGB(60, 50, 55),
	})
	corner(bar, 8)
	refs.healthFill = frame(bar, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(120, 230, 110) })
	corner(refs.healthFill, 8)
	refs.healthText = text(bar, { Size = UDim2.fromScale(1, 1), Text = "150", ZIndex = 2 })
	refs.vitals = box

	local ability = frame(gui, {
		Name = "Capacite",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -16),
		Size = UDim2.fromOffset(190, 46),
		BackgroundTransparency = 0.25,
		ClipsDescendants = true,
	})
	corner(ability, 12)
	refs.abilityFill =
		frame(ability, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = YELLOW, BackgroundTransparency = 0.2 })
	refs.abilityText = text(ability, { Size = UDim2.fromScale(1, 1), Text = "Ruade [E]", ZIndex = 2 })
	refs.ability = ability
end

local function buildKillFeed()
	local list = frame(gui, {
		Name = "KillFeed",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 12),
		Size = UDim2.fromOffset(340, 200),
		BackgroundTransparency = 1,
	})
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 4)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	layout.Parent = list
	refs.killFeed = list
	refs.killOrder = 0
end

local function buildNotify()
	refs.notify = text(gui, {
		Name = "Notification",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 110),
		Size = UDim2.fromOffset(600, 34),
		Text = "",
		TextColor3 = YELLOW,
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	})
	refs.notifyUntil = 0
end

local function buildDamageEdges()
	refs.edges = {}
	local defs = {
		front = { UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0.12, 0), 90 },
		back = { UDim2.new(0, 0, 0.88, 0), UDim2.new(1, 0, 0.12, 0), -90 },
		left = { UDim2.new(0, 0, 0, 0), UDim2.new(0.1, 0, 1, 0), 0 },
		right = { UDim2.new(0.9, 0, 0, 0), UDim2.new(0.1, 0, 1, 0), 180 },
	}
	for key, def in defs do
		local edge = frame(gui, {
			Position = def[1],
			Size = def[2],
			BackgroundColor3 = Color3.fromRGB(255, 40, 40),
			BackgroundTransparency = 1,
			ZIndex = 0,
		})
		local gradient = Instance.new("UIGradient")
		gradient.Transparency = NumberSequence.new(0, 1)
		gradient.Rotation = def[3]
		gradient.Parent = edge
		refs.edges[key] = edge
	end
end

local function buildLobbyPanel()
	local panel = frame(gui, {
		Name = "Lobby",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -76),
		Size = UDim2.fromOffset(560, 64),
		BackgroundTransparency = 0.3,
	})
	corner(panel, 14)
	refs.lobbyStatus = text(panel, { Position = UDim2.fromOffset(12, 4), Size = UDim2.new(1, -24, 0, 30), Text = "" })
	refs.lobbyHint = text(panel, {
		Position = UDim2.fromOffset(12, 36),
		Size = UDim2.new(1, -24, 0, 22),
		TextColor3 = Color3.fromRGB(220, 220, 220),
		Text = "",
	})
	refs.lobbyPanel = panel

	-- Choix du mode (le chef du groupe choisit pour tout le monde)
	refs.modeButton = button(gui, "Mode", WHITE, {
		Name = "Mode",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -148),
		Size = UDim2.fromOffset(420, 42),
	}, function()
		if callbacks.onCycleMode then
			callbacks.onCycleMode()
		end
	end)

	refs.playButton = button(gui, "JOUER", YELLOW, {
		Name = "Jouer",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.fromOffset(200, 74),
	}, function()
		callbacks.onReady(not player:GetAttribute("Ready"))
	end)
end

local function buildClassPicker()
	local panel = frame(gui, {
		Name = "Classes",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(680, 340),
		BackgroundTransparency = 0.2,
		Visible = false,
	})
	corner(panel, 16)
	stroke(panel, 3)
	refs.pickerTitle = text(
		panel,
		{ Position = UDim2.fromOffset(16, 10), Size = UDim2.new(1, -32, 0, 40), Text = "Choisis ta classe" }
	)
	local order = {}
	for id, class in Config.Classes do
		table.insert(order, { id = id, class = class })
	end
	table.sort(order, function(a, b)
		return a.class.Order < b.class.Order
	end)
	refs.classButtons = {}
	for i, entry in order do
		local class = entry.class
		local b = button(panel, "", WHITE, {
			-- Grille de 3 colonnes sur 2 lignes
			Position = UDim2.fromOffset(16 + ((i - 1) % 3) * 220, 58 + ((i - 1) // 3) * 128),
			Size = UDim2.fromOffset(208, 120),
			Modal = true, -- libère la souris en vue à la première personne
		}, function()
			callbacks.onChooseClass(entry.id)
		end)
		b.TextScaled = false
		b.TextSize = 17
		b.TextWrapped = true
		local weapon = Config.Weapons[class.Weapon]
		local ability = Config.Abilities[class.Ability]
		b.Text = string.format(
			"%d. %s\n%s\n%d PV · %s\n%s",
			i,
			class.DisplayName,
			class.Role,
			class.Health,
			weapon.Name,
			ability.Name
		)
		refs.classButtons[entry.id] = b
		refs.classTexts = refs.classTexts or {}
		refs.classTexts[entry.id] = b.Text
	end
	refs.pickerHint = text(panel, {
		Position = UDim2.fromOffset(16, 300),
		Size = UDim2.new(1, -32, 0, 28),
		Text = "",
		TextColor3 = YELLOW,
	})
	refs.picker = panel
end

local RESULTS_W, RESULTS_H = 760, 600

-- Barre de progression de l'écran de fin : un libellé au-dessus, un remplissage animé.
local function resultBar(panel: Instance, x: number, y: number, color: Color3)
	local label = text(panel, {
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(350, 22),
		TextScaled = false,
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
		ZIndex = 6,
	})
	local track = frame(panel, {
		Position = UDim2.fromOffset(x, y + 24),
		Size = UDim2.fromOffset(350, 16),
		BackgroundColor3 = Color3.fromRGB(60, 56, 70),
		ZIndex = 6,
	})
	corner(track, 8)
	local fill = frame(track, {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = color,
		ZIndex = 7,
	})
	corner(fill, 8)
	return { label = label, track = track, fill = fill }
end

local function buildResults()
	local panel = frame(gui, {
		Name = "Resultats",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(RESULTS_W, RESULTS_H),
		BackgroundTransparency = 0.1,
		Visible = false,
		ZIndex = 5,
	})
	corner(panel, 18)
	stroke(panel, 4)
	-- Tient dans les petits écrans (téléphone à l'horizontale).
	local scale = Instance.new("UIScale")
	scale.Parent = panel
	local function fit()
		local viewport = workspace.CurrentCamera.ViewportSize
		scale.Scale = math.min(1, (viewport.X - 20) / RESULTS_W, (viewport.Y - 20) / RESULTS_H)
	end
	fit()
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)

	refs.resultTitle =
		text(panel, { Position = UDim2.fromOffset(20, 10), Size = UDim2.new(1, -40, 0, 50), Text = "", ZIndex = 6 })
	refs.resultScore =
		text(panel, { Position = UDim2.fromOffset(20, 60), Size = UDim2.new(1, -40, 0, 28), Text = "", ZIndex = 6 })

	-- Podium : les personnages de l'équipe gagnante, avec leur équipement.
	local podium = Instance.new("ViewportFrame")
	podium.Name = "Podium"
	podium.Position = UDim2.fromOffset(20, 94)
	podium.Size = UDim2.fromOffset(RESULTS_W - 40, 190)
	podium.BackgroundColor3 = Color3.fromRGB(70, 140, 200)
	podium.BorderSizePixel = 0
	podium.Ambient = Color3.fromRGB(170, 170, 170)
	podium.LightColor = Color3.new(1, 1, 1)
	podium.LightDirection = Vector3.new(-0.4, -1, -0.6)
	podium.ZIndex = 6
	podium.Parent = panel
	corner(podium, 12)
	refs.podium = podium
	refs.podiumNames = {}
	for i, xScale in { 0.5, 0.3, 0.7 } do
		refs.podiumNames[i] = text(podium, {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(xScale, 0, 1, -4),
			Size = UDim2.fromOffset(200, 24),
			Text = "",
			ZIndex = 8,
		})
	end

	refs.resultRed = text(panel, {
		Position = UDim2.fromOffset(20, 292),
		Size = UDim2.fromOffset(350, 96),
		TextScaled = false,
		TextSize = 18,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Config.Teams.Rouge.Color,
		Text = "",
		ZIndex = 6,
	})
	refs.resultBlue = text(panel, {
		Position = UDim2.fromOffset(390, 292),
		Size = UDim2.fromOffset(350, 96),
		TextScaled = false,
		TextSize = 18,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Config.Teams.Bleu.Color,
		Text = "",
		ZIndex = 6,
	})
	refs.resultTitles = text(panel, {
		Position = UDim2.fromOffset(20, 390),
		Size = UDim2.new(1, -40, 0, 26),
		TextScaled = false,
		TextSize = 17,
		TextWrapped = true,
		TextColor3 = YELLOW,
		Text = "",
		ZIndex = 6,
	})
	refs.levelBar = resultBar(panel, 20, 420, YELLOW)
	refs.passBar = resultBar(panel, 390, 420, Color3.fromRGB(90, 200, 255))
	refs.resultMe = text(panel, {
		Position = UDim2.fromOffset(20, 468),
		Size = UDim2.new(1, -40, 0, 50),
		TextScaled = false,
		TextSize = 18,
		TextWrapped = true,
		TextColor3 = Color3.fromRGB(140, 240, 140),
		Text = "",
		ZIndex = 6,
	})
	local replay = button(panel, "Rejouer", YELLOW, {
		Position = UDim2.new(0.5, -250, 1, -72),
		Size = UDim2.fromOffset(240, 56),
		Modal = true,
		ZIndex = 6,
	}, function()
		callbacks.onReady(true)
	end)
	local lobby = button(panel, "Retour au lobby", WHITE, {
		Position = UDim2.new(0.5, 10, 1, -72),
		Size = UDim2.fromOffset(240, 56),
		ZIndex = 6,
	}, function()
		callbacks.onReady(false)
	end)
	refs.replayButton = replay
	refs.lobbyButton = lobby
	refs.results = panel
end

-- Moments forts : « +10 XP » sous le viseur et grande annonce (double élimination, série…).
local function buildHighlights()
	refs.xpPopup = text(gui, {
		Name = "XpGagnee",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 46),
		Size = UDim2.fromOffset(160, 30),
		Text = "",
		TextColor3 = Color3.fromRGB(140, 240, 140),
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	})
	refs.announce = text(gui, {
		Name = "Annonce",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.3),
		Size = UDim2.fromOffset(520, 54),
		Text = "",
		TextColor3 = YELLOW,
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	})
	local scale = Instance.new("UIScale")
	scale.Parent = refs.announce
	refs.announceScale = scale
end

-- Outil de playtest : FPS, ping et mémoire (F3, ou bouton FPS sur mobile).
-- Bandeau permanent : niveau, barre d'XP et monnaies.
local function buildBand()
	local band = frame(gui, {
		Name = "Bandeau",
		Position = UDim2.fromOffset(16, 10),
		Size = UDim2.fromOffset(436, 42),
		BackgroundTransparency = 0.3,
	})
	corner(band, 12)
	-- Dans la barre du haut de Roblox, à droite de ses boutons (sinon ils cachent le niveau).
	local function place()
		local inset = GuiService.TopbarInset
		if inset.Width > 0 then
			band.Position = UDim2.fromOffset(inset.Min.X + 8, inset.Min.Y + math.max(0, (inset.Height - 42) / 2))
		else
			band.Position = UDim2.fromOffset(16, 64)
		end
	end
	place()
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(place)
	button(band, "🎒 Menu", YELLOW, {
		Name = "BoutonMenu",
		Position = UDim2.fromOffset(300, 4),
		Size = UDim2.fromOffset(86, 34),
	}, function()
		if callbacks.onOpenMenu then
			callbacks.onOpenMenu()
		end
	end)
	button(band, "💬", Color3.new(1, 1, 1), {
		Name = "BoutonMessages",
		Position = UDim2.fromOffset(392, 4),
		Size = UDim2.fromOffset(40, 34),
	}, function()
		if callbacks.onQuickChat then
			callbacks.onQuickChat()
		end
	end)
	refs.bandLevel = text(band, { Position = UDim2.fromOffset(8, 4), Size = UDim2.fromOffset(70, 34), Text = "Niv. 1" })
	local bar = frame(band, {
		Position = UDim2.fromOffset(82, 15),
		Size = UDim2.fromOffset(90, 12),
		BackgroundColor3 = Color3.fromRGB(60, 50, 55),
	})
	corner(bar, 6)
	refs.bandXp = frame(bar, { Size = UDim2.fromScale(0, 1), BackgroundColor3 = YELLOW })
	corner(refs.bandXp, 6)
	refs.bandMoney = text(band, {
		Position = UDim2.fromOffset(180, 6),
		Size = UDim2.fromOffset(114, 30),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "💰 0  🐟 0",
	})
	refs.band = band
end

local function buildPerfOverlay()
	refs.perf = text(gui, {
		Name = "Perf",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 16, 1, -96),
		Size = UDim2.fromOffset(300, 22),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
		Visible = false,
	})
	refs.perfFrames = 0
	refs.perfClock = os.clock()
end

-- Lunette du fusil de précision : cercle net au centre, noir autour,
-- réticule à graduations. Le noir autour du cercle est fait de quatre bandes
-- (hors du carré) et d'un contour épais (les coins entre le cercle et le carré).
local function buildScope()
	local holder = frame(gui, {
		Name = "Lunette",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 0,
	})
	refs.scope = holder
	local lens = frame(holder, {
		Name = "Verre",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.92, 0.92),
		BackgroundColor3 = Color3.fromRGB(150, 220, 255),
		BackgroundTransparency = 0.94,
	})
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 1
	ratio.DominantAxis = Enum.DominantAxis.Height
	ratio.Parent = lens
	corner(lens, 2000)
	local ring = Instance.new("UIStroke")
	ring.Color = INK
	ring.Thickness = 600
	ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	ring.Parent = lens
	refs.scopeLens = lens
	-- Bandes noires à gauche et à droite du cercle (écrans larges)
	for _, side in { -1, 1 } do
		frame(lens, {
			AnchorPoint = Vector2.new(if side < 0 then 1 else 0, 0.5),
			Position = UDim2.new(if side < 0 then 0 else 1, 0, 0.5, 0),
			Size = UDim2.new(4, 0, 4, 0),
			BackgroundColor3 = INK,
		})
	end
	for _, side in { -1, 1 } do
		frame(lens, {
			AnchorPoint = Vector2.new(0.5, if side < 0 then 1 else 0),
			Position = UDim2.new(0.5, 0, if side < 0 then 0 else 1, 0),
			Size = UDim2.new(1, 0, 4, 0),
			BackgroundColor3 = INK,
		})
	end
	-- Réticule : deux traits fins, plus épais vers le bord, et des graduations
	frame(lens, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = INK,
	})
	frame(lens, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0, 2, 1, 0),
		BackgroundColor3 = INK,
	})
	for _, side in { -1, 1 } do
		frame(lens, {
			AnchorPoint = Vector2.new(if side < 0 then 0 else 1, 0.5),
			Position = UDim2.fromScale(if side < 0 then 0 else 1, 0.5),
			Size = UDim2.new(0.3, 0, 0, 7),
			BackgroundColor3 = INK,
		})
		frame(lens, {
			AnchorPoint = Vector2.new(0.5, if side < 0 then 0 else 1),
			Position = UDim2.fromScale(0.5, if side < 0 then 0 else 1),
			Size = UDim2.new(0, 7, 0.3, 0),
			BackgroundColor3 = INK,
		})
		for i = 1, 4 do
			frame(lens, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5 + side * i * 0.04, 0.5),
				Size = UDim2.new(0, 2, 0, if i % 2 == 0 then 14 else 8),
				BackgroundColor3 = INK,
			})
			frame(lens, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5 + side * i * 0.04),
				Size = UDim2.new(0, if i % 2 == 0 then 14 else 8, 0, 2),
				BackgroundColor3 = INK,
			})
		end
	end
	-- Point rouge au centre, qui grossit avec la charge
	local dot = frame(lens, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(5, 5),
		BackgroundColor3 = Color3.fromRGB(255, 70, 50),
	})
	corner(dot, 4)
	refs.scopeDot = dot
	refs.scopeKick = 0
	refs.scopeClock = os.clock()
end

local function buildTouchControls()
	if not isTouch then
		return
	end
	local fire = Instance.new("TextButton")
	fire.Name = "Tir"
	fire.AnchorPoint = Vector2.new(1, 1)
	fire.Position = UDim2.new(1, -40, 1, -190)
	fire.Size = UDim2.fromOffset(110, 110)
	fire.BackgroundColor3 = Color3.fromRGB(255, 90, 70)
	fire.BackgroundTransparency = 0.2
	fire.Text = "TIR"
	fire.Font = FONT
	fire.TextScaled = true
	fire.TextColor3 = WHITE
	corner(fire, 55)
	stroke(fire, 3)
	fire.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			callbacks.onFire(true)
		end
	end)
	fire.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			callbacks.onFire(false)
		end
	end)
	fire.Parent = gui

	button(gui, "Capa", YELLOW, {
		Name = "BoutonCapacite",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -170, 1, -230),
		Size = UDim2.fromOffset(76, 76),
	}, function()
		callbacks.onAbility()
	end)
	refs.aimButton = button(gui, "Visée", WHITE, {
		Name = "BoutonVisee",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -40, 1, -310),
		Size = UDim2.fromOffset(84, 64),
		Visible = false,
	}, function()
		callbacks.onAim()
	end)
	button(gui, "Coup", WHITE, {
		Name = "BoutonCorpsACorps",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -260, 1, -190),
		Size = UDim2.fromOffset(70, 60),
	}, function()
		callbacks.onMelee()
	end)
	button(gui, "FPS", WHITE, {
		Name = "BoutonPerf",
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.new(0, 124, 0, 62),
		Size = UDim2.fromOffset(60, 44),
	}, function()
		Hud.togglePerf()
	end)
	refs.slideButton = button(gui, "Glisse", WHITE, {
		Name = "BoutonGlissade",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -170, 1, -140),
		Size = UDim2.fromOffset(70, 60),
	}, function()
		callbacks.onSlide()
	end)
	button(gui, "Classe", WHITE, {
		Name = "BoutonClasse",
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.new(0, 16, 0, 62),
		Size = UDim2.fromOffset(100, 44),
	}, function()
		Hud.toggleMenu()
	end)
end

----------------------------------------------------------------------
-- API
----------------------------------------------------------------------
-- Bouton mobile de glissade : seulement pour les classes qui glissent.
function Hud.setSlideAvailable(available: boolean)
	if refs.slideButton then
		refs.slideButton.Visible = available
	end
end

function Hud.init(cb: { [string]: (...any) -> () })
	callbacks = cb
	gui = Instance.new("ScreenGui")
	gui.Name = "PetaradeursHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")
	buildDamageEdges()
	buildScoreboard()
	buildScope()
	buildCrosshair()
	buildVitals()
	buildKillFeed()
	buildNotify()
	buildLobbyPanel()
	buildClassPicker()
	buildResults()
	buildHighlights()
	buildBand()
	buildPerfOverlay()
	buildTouchControls()
	Hud.refreshKeys()
	Input.Changed:Connect(function()
		Hud.refreshKeys()
	end)
end

function Hud.togglePerf()
	refs.perf.Visible = not refs.perf.Visible
end

function Hud.isTouch(): boolean
	return isTouch
end

function Hud.toggleMenu(force: boolean?)
	if force ~= nil then
		menuOpen = force
	else
		menuOpen = not menuOpen
	end
end

function Hud.menuOpen(): boolean
	return menuOpen or overlayOpen
end

-- Le grand menu à onglets (Menu.luau) bloque le tir pendant qu'il est ouvert.
function Hud.setOverlay(open: boolean)
	overlayOpen = open
	if open then
		menuOpen = false
	end
end

-- Constructeurs partagés avec le menu, pour garder le même style.
Hud.ui = {
	frame = frame,
	corner = corner,
	stroke = stroke,
	text = text,
	button = button,
}

function Hud.setHealth(health: number, maxHealth: number)
	local ratio = if maxHealth > 0 then math.clamp(health / maxHealth, 0, 1) else 0
	refs.healthFill.Size = UDim2.fromScale(ratio, 1)
	refs.healthFill.BackgroundColor3 = Color3.fromRGB(230, 70, 60):Lerp(Color3.fromRGB(120, 230, 110), ratio)
	refs.healthText.Text = tostring(math.ceil(health))
end

function Hud.setClass(className: string)
	local class = Config.Classes[className]
	if refs.aimButton then
		local weapon = class and Config.Weapons[class.Weapon]
		refs.aimButton.Visible = weapon ~= nil and (weapon.ScopeFov ~= nil or weapon.Aim == true)
	end
	refs.classLabel.Text = if class then class.DisplayName .. " · " .. Config.Weapons[class.Weapon].Name else className
	Hud.refreshClasses()
end

-- Boutons de classe : classe choisie en jaune, classes verrouillées en gris avec leur niveau.
function Hud.refreshClasses()
	local level = player:GetAttribute("Level") or 1
	local prestige = player:GetAttribute("Prestige") or 0
	local pending = player:GetAttribute("PendingClass")
	for id, b in refs.classButtons do
		local class = Config.Classes[id]
		local unlocked = prestige > 0 or level >= (class.UnlockLevel or 1)
		local classLevel = player:GetAttribute("ClassLevel_" .. id) or 1
		if unlocked then
			b.Text = refs.classTexts[id] .. string.format("\nNiveau de classe %d", classLevel)
			b.BackgroundColor3 = if id == pending then YELLOW else WHITE
			b.TextTransparency = 0
		else
			b.Text = refs.classTexts[id] .. string.format("\n🔒 Niveau %d", class.UnlockLevel)
			b.BackgroundColor3 = Color3.fromRGB(150, 150, 150)
			b.TextTransparency = 0.35
		end
	end
end

-- Rappel des touches au lobby (suit Réglages > Commandes).
local function lobbyHintText(): string
	if isTouch then
		return "Entre dans le cercle jaune ou appuie sur JOUER"
	end
	local parts = {}
	local ready, classes, menu = Input.label("Ready"), Input.label("ClassMenu"), Input.label("Menu")
	table.insert(parts, if ready ~= "" then "Cercle jaune ou " .. ready .. " : JOUER" else "Cercle jaune : JOUER")
	table.insert(parts, "1 à 6 : classe")
	if classes ~= "" then
		table.insert(parts, classes .. " : classes")
	end
	if menu ~= "" then
		table.insert(parts, menu .. " : menu et groupe")
	end
	return table.concat(parts, " · ")
end

local abilityState = { name = "", remaining = 0, cooldown = 1 }

-- Les touches ont changé (Réglages > Commandes, ou passage à la manette).
function Hud.refreshKeys()
	if refs.lobbyHint then
		refs.lobbyHint.Text = lobbyHintText()
	end
	if refs.abilityText and abilityState.name ~= "" then
		Hud.setAbility(abilityState.name, abilityState.remaining, abilityState.cooldown)
	end
end

function Hud.setAbility(name: string, remaining: number, cooldown: number)
	abilityState.name, abilityState.remaining, abilityState.cooldown = name, remaining, cooldown
	local label = Input.label("Ability")
	local key = if isTouch or label == "" then "" else " [" .. label .. "]"
	if remaining <= 0 then
		refs.abilityText.Text = name .. key
		refs.abilityFill.Size = UDim2.fromScale(1, 1)
	else
		refs.abilityText.Text = string.format("%s %.0f", name, math.ceil(remaining))
		refs.abilityFill.Size = UDim2.fromScale(1 - remaining / cooldown, 1)
	end
end

-- Lunette affichée (œil dans la lunette) ; charge de 0 à 1 (point rouge).
function Hud.setScope(visible: boolean, charge: number)
	local scope = refs.scope
	if not scope then
		return
	end
	scope.Visible = visible
	refs.crosshair.Visible = not visible
	local now = os.clock()
	local dt = now - refs.scopeClock
	refs.scopeClock = now
	refs.scopeKick *= math.exp(-dt / 0.15)
	if visible then
		-- Au tir, la lunette saute vers le bas puis revient.
		refs.scopeLens.Position = UDim2.new(0.5, 0, 0.5, refs.scopeKick * 9)
		local size = 5 + 5 * charge
		refs.scopeDot.Size = UDim2.fromOffset(size, size)
		refs.scopeDot.BackgroundColor3 = if charge >= 1
			then Color3.fromRGB(255, 220, 60)
			else Color3.fromRGB(255, 70, 50)
	end
end

function Hud.scopeKick(amount: number)
	if refs.scopeKick then
		refs.scopeKick += amount
	end
end

function Hud.setCharge(fraction: number?)
	if fraction then
		refs.chargeBar.Visible = true
		refs.chargeFill.Size = UDim2.fromScale(math.clamp(fraction, 0, 1), 1)
	else
		refs.chargeBar.Visible = false
	end
end

function Hud.setAmmo(label: string?)
	refs.ammo.Visible = label ~= nil
	if label then
		refs.ammo.Text = label
	end
end

function Hud.setSpread(gap: number)
	for _, entry in refs.crossLines do
		local offset = 7 + gap
		entry.line.Position = UDim2.new(0.5, entry.dir.X * offset, 0.5, entry.dir.Y * offset)
	end
end

local hitToken = 0
function Hud.hitmarker(kind: string)
	hitToken += 1
	local token = hitToken
	local color = if kind == "kill" then Color3.fromRGB(255, 60, 60) elseif kind == "head" then YELLOW else WHITE
	local size = if kind == "kill" then 56 else 40
	for _, line in refs.hitLines do
		line.BackgroundColor3 = color
	end
	refs.hitmarker.Size = UDim2.fromOffset(size, size)
	refs.hitmarker.Visible = true
	task.delay(if kind == "kill" then 0.3 else 0.12, function()
		if token == hitToken then
			refs.hitmarker.Visible = false
		end
	end)
end

function Hud.killFeed(entry: { [string]: any })
	refs.killOrder += 1
	local row = frame(refs.killFeed, {
		Size = UDim2.fromOffset(340, 28),
		BackgroundTransparency = 0.35,
		LayoutOrder = -refs.killOrder,
	})
	corner(row, 8)
	local function teamHex(team: string?): string
		local def = team and Config.Teams[team]
		local c = if def then def.Color else Color3.fromRGB(220, 220, 220)
		return string.format(
			"#%02X%02X%02X",
			math.floor(c.R * 255 + 0.5),
			math.floor(c.G * 255 + 0.5),
			math.floor(c.B * 255 + 0.5)
		)
	end
	local victim = string.format('<font color="%s">%s</font>', teamHex(entry.victimTeam), entry.victim or "?")
	local line
	if entry.killer then
		local weapon = entry.weapon and Config.Weapons[entry.weapon]
		local icon = if entry.headshot then "💥" elseif weapon and weapon.Kind == "Melee" then "🍳" else "🔩"
		line = string.format(
			'<font color="%s">%s</font> %s %s %s',
			teamHex(entry.killerTeam),
			entry.killer,
			icon,
			if weapon then weapon.Name else "",
			victim
		)
	elseif entry.cause == "La mer" then
		line = victim .. " a bu la tasse 🐟"
	else
		line = victim .. " a glissé sur une frite"
	end
	text(row, {
		Size = UDim2.new(1, -12, 1, 0),
		Position = UDim2.fromOffset(6, 0),
		RichText = true,
		Text = line,
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	local rows = {}
	for _, child in refs.killFeed:GetChildren() do
		if child:IsA("Frame") then
			table.insert(rows, child)
		end
	end
	table.sort(rows, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	for i = 6, #rows do
		rows[i]:Destroy()
	end
	task.delay(6, function()
		if row.Parent then
			row:Destroy()
		end
	end)
end

function Hud.notify(message: string)
	refs.notify.Text = message
	refs.notify.TextTransparency = 0
	refs.notify.TextStrokeTransparency = 0.2
	refs.notifyUntil = os.clock() + 3
end

function Hud.damageIndicator(fromPos: Vector3)
	local camera = workspace.CurrentCamera
	local look = camera.CFrame.LookVector * Vector3.new(1, 0, 1)
	local to = (fromPos - camera.CFrame.Position) * Vector3.new(1, 0, 1)
	local key = "front"
	if look.Magnitude > 0 and to.Magnitude > 0.5 then
		look = look.Unit
		to = to.Unit
		local right = look:Cross(Vector3.yAxis)
		local forwardDot, rightDot = look:Dot(to), right:Dot(to)
		if math.abs(forwardDot) >= math.abs(rightDot) then
			key = if forwardDot > 0 then "front" else "back"
		else
			key = if rightDot > 0 then "right" else "left"
		end
	end
	local edge = refs.edges[key]
	edge.BackgroundTransparency = 0.35
	TweenService:Create(edge, TweenInfo.new(0.6), { BackgroundTransparency = 1 }):Play()
end

-- Équipe du personnage local (attribut posé par le serveur sur le modèle).
local function localTeam(): string?
	local character = player.Character
	local team = character and character:GetAttribute("Team")
	return if typeof(team) == "string" then team else nil
end

local MULTI_NAMES = {
	[2] = "Double élimination !",
	[3] = "Triple élimination !",
	[4] = "Quadruple élimination !",
}

-- Élimination confirmée par le serveur : XP gagnée et moment fort éventuel.
-- reward = { xp, multi, streak?, revenge, shutdown, headshot }
function Hud.killReward(reward: { [string]: any })
	local popup = refs.xpPopup
	popup.Text = string.format("+%d XP", reward.xp or 0)
	popup.Position = UDim2.new(0.5, 0, 0.5, 46)
	popup.TextTransparency = 0
	popup.TextStrokeTransparency = 0.2
	local rise = TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(popup, rise, {
		Position = UDim2.new(0.5, 0, 0.5, 20),
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	}):Play()

	local message
	if reward.multi and reward.multi >= 2 then
		message = MULTI_NAMES[reward.multi] or "Pétarade générale !"
	elseif reward.streak then
		message = string.format("Série de %d !", reward.streak)
	elseif reward.revenge then
		message = "Revanche !"
	elseif reward.shutdown then
		message = "Série stoppée !"
	end
	if not message then
		return
	end
	local label = refs.announce
	label.Text = message
	label.TextTransparency = 0
	label.TextStrokeTransparency = 0.2
	refs.announceScale.Scale = 1.6
	TweenService
		:Create(refs.announceScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
		:Play()
	local token = (refs.announceToken or 0) + 1
	refs.announceToken = token
	task.delay(1.6, function()
		if refs.announceToken == token then
			TweenService:Create(label, TweenInfo.new(0.4), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		end
	end)
end

-- Copie d'un personnage pour le podium : sans scripts ni effets, articulations
-- remises en place s'il était à terre (ragdoll), racine ancrée.
local function podiumFigure(model: Model): Model?
	local wasArchivable = model.Archivable
	model.Archivable = true
	local ok, copy = pcall(function()
		return model:Clone()
	end)
	model.Archivable = wasArchivable
	if not ok or not copy then
		return nil
	end
	for _, d in copy:GetDescendants() do
		if d:IsA("BallSocketConstraint") and d.Attachment0 and d.Attachment1 then
			-- Ragdoll : on remet le Motor6D d'origine (ses C0 et C1 sont dans les attaches).
			local motor = Instance.new("Motor6D")
			motor.Part0 = d.Attachment0.Parent :: BasePart
			motor.Part1 = d.Attachment1.Parent :: BasePart
			motor.C0 = d.Attachment0.CFrame
			motor.C1 = d.Attachment1.CFrame
			motor.Parent = d.Attachment1.Parent
			d:Destroy()
		end
	end
	for _, d in copy:GetDescendants() do
		if
			d:IsA("LuaSourceContainer")
			or d:IsA("Sound")
			or d:IsA("ParticleEmitter")
			or d:IsA("Trail")
			or d:IsA("Beam")
			or d:IsA("BillboardGui")
			or d:IsA("Highlight")
			or d:IsA("Constraint")
			or d:IsA("BodyMover")
		then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = false
			d.CanCollide = false
			d.AssemblyLinearVelocity = Vector3.zero
			d.AssemblyAngularVelocity = Vector3.zero
		elseif d:IsA("Humanoid") then
			d.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			d.PlatformStand = true
		end
	end
	local root = copy:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		copy:Destroy()
		return nil
	end
	root.Anchored = true
	copy.PrimaryPart = root
	return copy
end

-- Remplit le podium 3D : 1er au centre (plus haut), 2e à gauche, 3e à droite.
local function showPodium(entries: { any }?, color: Color3?)
	local viewport = refs.podium
	for _, child in viewport:GetChildren() do
		if child:IsA("WorldModel") or child:IsA("Camera") then
			child:Destroy()
		end
	end
	for _, label in refs.podiumNames do
		label.Text = ""
	end
	if not entries or #entries == 0 then
		viewport.Visible = false
		return
	end
	viewport.Visible = true
	viewport.BackgroundColor3 = (color or YELLOW):Lerp(Color3.new(1, 1, 1), 0.45)
	local world = Instance.new("WorldModel")
	world.Parent = viewport
	local slots = {
		{ x = 0, h = 3 },
		{ x = -6, h = 2 },
		{ x = 6, h = 1.2 },
	}
	for i, slot in slots do
		local entry = entries[i]
		if not entry then
			continue
		end
		local block = Instance.new("Part")
		block.Anchored = true
		block.Size = Vector3.new(5, slot.h, 5)
		block.Position = Vector3.new(slot.x, slot.h / 2, 0)
		block.Color = color or YELLOW
		block.Material = Enum.Material.SmoothPlastic
		block.Parent = world
		refs.podiumNames[i].Text = string.format("%d. %s", i, entry.name or "?")
		local model = entry.model
		local figure = if typeof(model) == "Instance" and model:IsA("Model") then podiumFigure(model) else nil
		if figure then
			figure.Parent = world
			-- Debout, face à la caméra, les pieds sur le bloc.
			local base = Vector3.new(slot.x, slot.h, 0)
			figure:PivotTo(CFrame.lookAt(base + Vector3.new(0, 3, 0), base + Vector3.new(0, 3, 1)))
			local box, size = figure:GetBoundingBox()
			local bottom = box.Position.Y - size.Y / 2
			figure:PivotTo(figure:GetPivot() + Vector3.new(0, slot.h - bottom, 0))
		end
	end
	local camera = Instance.new("Camera")
	camera.FieldOfView = 40
	camera.CFrame = CFrame.lookAt(Vector3.new(0, 6, 19), Vector3.new(0, 3.6, 0))
	camera.Parent = viewport
	viewport.CurrentCamera = camera
end

-- Anime une barre de l'écran de fin : de fromFrac à toFrac, en passant par la barre
-- pleine à chaque niveau (ou palier) gagné. label(step) donne le texte affiché.
local function animateBar(bar: any, fromFrac: number, toFrac: number, gained: number, label: (number) -> string)
	local token = (bar.token or 0) + 1
	bar.token = token
	bar.fill.Size = UDim2.fromScale(math.clamp(fromFrac, 0, 1), 1)
	bar.label.Text = label(0)
	task.spawn(function()
		task.wait(0.6)
		for step = 1, math.min(gained, 5) do
			if bar.token ~= token then
				return
			end
			TweenService:Create(bar.fill, TweenInfo.new(0.45), { Size = UDim2.fromScale(1, 1) }):Play()
			task.wait(0.5)
			bar.fill.Size = UDim2.fromScale(0, 1)
			bar.label.Text = label(step)
		end
		if bar.token == token then
			TweenService:Create(
				bar.fill,
				TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ Size = UDim2.fromScale(math.clamp(toFrac, 0, 1), 1) }
			):Play()
		end
	end)
end

function Hud.showResults(results: { [string]: any })
	local winner = results.winner
	if winner and Config.Teams[winner] then
		refs.resultTitle.Text = Config.Teams[winner].Name .. " gagne le chantier !"
		refs.resultTitle.TextColor3 = Config.Teams[winner].Color
	else
		refs.resultTitle.Text = "Match nul, tout le monde au bistrot"
		refs.resultTitle.TextColor3 = WHITE
	end
	refs.resultScore.Text = string.format("%d  —  %d", results.scoreRouge or 0, results.scoreBleu or 0)
	local function podium(list): string
		local lines = {}
		for i, entry in list or {} do
			table.insert(
				lines,
				string.format(
					"%d. %s%s  %d K / %d M / %d zones",
					i,
					entry.name,
					if entry.isBot then " 🤖" else "",
					entry.kills,
					entry.deaths,
					entry.captures
				)
			)
		end
		return table.concat(lines, "\n")
	end
	refs.resultRed.Text = Config.Teams.Rouge.Name .. "\n" .. podium(results.podium and results.podium.Rouge)
	refs.resultBlue.Text = Config.Teams.Bleu.Name .. "\n" .. podium(results.podium and results.podium.Bleu)
	local winners = winner and results.podium and results.podium[winner]
	showPodium(
		if winners then { table.unpack(winners, 1, math.min(#winners, Config.Highlights.PodiumSize)) } else nil,
		if winner and Config.Teams[winner] then Config.Teams[winner].Color else nil
	)
	if results.ranking then
		-- Mêlée générale : un gagnant et un classement, pas d'équipes
		local lines, myRank = {}, nil
		for i, entry in results.ranking do
			if entry.name == player.DisplayName then
				myRank = i
			end
			if i <= 4 then
				table.insert(
					lines,
					string.format(
						"%d. %s%s  %d K / %d M",
						i,
						entry.name,
						if entry.isBot then " 🤖" else "",
						entry.kills,
						entry.deaths
					)
				)
			end
		end
		refs.resultTitle.Text = if winner and winner ~= ""
			then winner .. " gagne la Mêlée générale !"
			else "Mêlée générale"
		refs.resultTitle.TextColor3 = YELLOW
		refs.resultScore.Text = if myRank then string.format("Tu finis %de sur %d", myRank, #results.ranking) else ""
		refs.resultRed.Text = "Classement\n" .. table.concat(lines, "\n")
		refs.resultBlue.Text = ""
		showPodium(
			{ table.unpack(results.ranking, 1, math.min(#results.ranking, Config.Highlights.PodiumSize)) },
			YELLOW
		)
	end
	local titleLines = {}
	for _, entry in results.titles or {} do
		table.insert(titleLines, string.format("« %s » : %s", entry.title, entry.name))
	end
	refs.resultTitles.Text = table.concat(titleLines, " · ")
	local me = results.me
	refs.levelBar.track.Visible = me ~= nil
	refs.passBar.track.Visible = me ~= nil and me.passTierBefore ~= nil
	refs.levelBar.label.Text = ""
	refs.passBar.label.Text = ""
	if me then
		local parts = { string.format("+%d XP", me.xp), string.format("+%d Pièces", me.coins) }
		for _, bonus in me.bonuses or {} do
			table.insert(parts, bonus)
		end
		for _, name in me.unlocked or {} do
			table.insert(parts, "Débloqué : " .. name)
		end
		refs.resultMe.Text = table.concat(parts, " · ")
		-- Barres qui se remplissent : niveau du joueur, puis palier du passe.
		local levelBefore = me.levelBefore or 1
		local gained = math.max(0, (me.levelAfter or levelBefore) - levelBefore)
		animateBar(refs.levelBar, me.levelFracBefore or 0, me.levelFracAfter or 0, gained, function(step)
			return string.format("Niveau %d", levelBefore + step)
		end)
		if me.passTierBefore then
			local tierBefore = me.passTierBefore
			animateBar(
				refs.passBar,
				me.passFracBefore or 0,
				me.passFracAfter or 0,
				math.max(0, (me.passTierAfter or tierBefore) - tierBefore),
				function(step)
					return string.format("Passe : palier %d", tierBefore + step)
				end
			)
		end
	else
		refs.resultMe.Text = ""
	end
	resultsUntil = os.clock() + Config.Match.EndScreenTime
	refs.results.Visible = player:GetAttribute("InMatch") == true
end

-- Appelé à chaque image par Main : met à jour ce qui dépend de l'état de la partie.
function Hud.update(alive: boolean)
	local now = workspace:GetServerTimeNow()
	local phase = gameState:GetAttribute("Phase") or "Lobby"
	local inMatch = player:GetAttribute("InMatch") == true
	local ready = player:GetAttribute("Ready") == true

	-- Score et zones
	local showScore = phase ~= "Lobby" or inMatch
	refs.scoreboard.Visible = showScore
	if showScore then
		local currentMode = Modes.get(gameState:GetAttribute("Mode"))
		local attacker = gameState:GetAttribute("PayloadAttacker")
		refs.objective.Visible = phase == "Match" and currentMode ~= nil and currentMode.Kind == "Payload"
		if refs.objective.Visible and typeof(attacker) == "string" and Config.Teams[attacker] then
			local progress = gameState:GetAttribute("PayloadProgress") or 0
			local mine = localTeam() == attacker
			refs.objective.Text = string.format(
				"🚚 Manche %d · %s %d %%",
				gameState:GetAttribute("PayloadRound") or 1,
				if mine then "Poussez la bétonnière !" else "Bloquez la bétonnière !",
				math.floor(progress * 100)
			)
			refs.objective.TextColor3 = Config.Teams[attacker].Color
		end
		if currentMode and currentMode.Kind == "FFA" then
			-- Mêlée générale : mes éliminations contre celles du meneur
			refs.scoreRed.Text = "Toi " .. tostring(player:GetAttribute("MatchKills") or 0)
			refs.scoreBlue.Text = "1er " .. tostring(gameState:GetAttribute("FfaTop") or 0)
		else
			refs.scoreRed.Text = tostring(gameState:GetAttribute("ScoreRouge") or 0)
			refs.scoreBlue.Text = tostring(gameState:GetAttribute("ScoreBleu") or 0)
		end
		local matchEnd = gameState:GetAttribute("MatchEnd")
		refs.timer.Text = if phase == "Match" and matchEnd then formatTime(matchEnd - now) else "--:--"
		local zonesFolder = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Zones")
		if zonesFolder then
			for id, z in refs.zones do
				local part = zonesFolder:FindFirstChild(id)
				if part then
					local owner = part:GetAttribute("Owner")
					local progress = part:GetAttribute("Progress") or 0
					local ownerDef = owner and Config.Teams[owner]
					z.pill.BackgroundColor3 = if ownerDef then ownerDef.Color else WHITE
					local capTeam = if progress > 0 then "Rouge" else "Bleu"
					z.fill.BackgroundColor3 = Config.Teams[capTeam].Color
					z.fill.Size = UDim2.fromScale(if ownerDef then 0 else math.abs(progress), 1)
					z.label.TextColor3 = if part:GetAttribute("Contested") then YELLOW else WHITE
				end
			end
		end
	end

	-- Panneau du lobby et bouton JOUER
	local inLobby = not inMatch
	refs.lobbyPanel.Visible = inLobby
	refs.modeButton.Visible = inLobby and gameState:GetAttribute("Role") ~= "match"
	if refs.modeButton.Visible then
		local mode = Modes.get(player:GetAttribute("ModeChoice")) or Modes.List[Modes.Default]
		local extra = if mode.WeekendOnly then " : " .. Modes.mutator().Name else ""
		refs.modeButton.Text = "🎮 " .. mode.Name .. extra .. "  ▸"
		refs.modeButton.Modal = menuOpen
	end
	refs.playButton.Visible = inLobby and (isTouch or menuOpen)
	refs.playButton.Modal = menuOpen
	refs.playButton.Text = if player:GetAttribute("Searching")
		then "ANNULER"
		elseif ready then "PRÊT ! ✔"
		else "JOUER"
	if inLobby then
		local countdownEnd = gameState:GetAttribute("CountdownEnd")
		local searching = player:GetAttribute("Searching")
		local privateCode = gameState:GetAttribute("PrivateCode")
		if typeof(searching) == "number" then
			refs.lobbyStatus.Text = string.format(
				"Recherche d'une partie… %s · JOUER pour annuler",
				formatTime(workspace:GetServerTimeNow() - searching)
			)
		elseif phase == "Match" then
			refs.lobbyStatus.Text = if ready
				then "Tu rejoins la partie en cours…"
				else "Partie en cours : JOUER pour la rejoindre"
		elseif countdownEnd and ready then
			refs.lobbyStatus.Text =
				string.format("La partie commence dans %d s", math.max(0, math.ceil(countdownEnd - now)))
		elseif ready then
			refs.lobbyStatus.Text = "Prêt ! En attente…"
		elseif typeof(privateCode) == "string" then
			refs.lobbyStatus.Text = "Partie privée · code " .. privateCode
		else
			refs.lobbyStatus.Text = "La Place du Port"
		end
	end

	-- Écran de réapparition et choix de classe
	local respawnAt = player:GetAttribute("RespawnAt")
	local dead = inMatch and not alive and phase == "Match"
	refs.picker.Visible = (dead or menuOpen) and not refs.results.Visible
	if dead and respawnAt then
		refs.pickerTitle.Text = string.format("Réapparition dans %d s", math.max(0, math.ceil(respawnAt - now)))
	else
		refs.pickerTitle.Text = "Choisis ta classe"
	end
	refs.pickerHint.Text = if inMatch
		then "Changement appliqué à la réapparition"
		else "Change tout de suite dans le lobby"
	for _, b in refs.classButtons do
		b.Modal = refs.picker.Visible
	end

	-- Écran de fin
	if refs.results.Visible then
		if phase ~= "End" or os.clock() > resultsUntil + 1 then
			refs.results.Visible = false
		else
			refs.replayButton.BackgroundColor3 = if ready then YELLOW else WHITE
			refs.lobbyButton.BackgroundColor3 = if ready then WHITE else YELLOW
		end
	end

	-- Éléments de combat
	refs.crosshair.Visible = alive and not (refs.scope and refs.scope.Visible) and LobbyCamera.weaponAllowed()
	refs.vitals.Visible = alive
	refs.ability.Visible = alive

	local level = player:GetAttribute("Level") or 1
	local prestige = player:GetAttribute("Prestige") or 0
	refs.bandLevel.Text = if prestige > 0 then string.format("P%d · %d", prestige, level) else "Niv. " .. level
	local need = player:GetAttribute("LevelXpNext") or 0
	refs.bandXp.Size =
		UDim2.fromScale(if need > 0 then math.clamp((player:GetAttribute("LevelXp") or 0) / need, 0, 1) else 1, 1)
	refs.bandMoney.Text =
		string.format("💰 %d  🐟 %d", player:GetAttribute("Coins") or 0, player:GetAttribute("Sardines") or 0)
	if refs.picker.Visible then
		Hud.refreshClasses()
	end

	if refs.perf.Visible then
		refs.perfFrames += 1
		local elapsed = os.clock() - refs.perfClock
		if elapsed >= 0.5 then
			local fps = refs.perfFrames / elapsed
			refs.perfFrames = 0
			refs.perfClock = os.clock()
			local ping = math.floor(player:GetNetworkPing() * 1000 + 0.5)
			local memory = math.floor(Stats:GetTotalMemoryUsageMb() + 0.5)
			refs.perf.Text = string.format("%d FPS · %d ms · %d Mo", math.floor(fps + 0.5), ping, memory)
			refs.perf.TextColor3 = if fps < 30 then Color3.fromRGB(255, 90, 90) else WHITE
		end
	end

	if os.clock() > refs.notifyUntil and refs.notify.TextTransparency < 1 then
		refs.notify.TextTransparency = math.min(1, refs.notify.TextTransparency + 0.05)
		refs.notify.TextStrokeTransparency = refs.notify.TextTransparency
	end
end

return Hud
