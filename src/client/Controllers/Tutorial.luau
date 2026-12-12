--[[
	Tutorial : le contremaître guide un nouveau joueur sur la Place du Port.
	Le serveur tient l'étape (attribut TutorialStep) ; ce contrôleur affiche la bulle
	du contremaître, une flèche au-dessus de l'objectif, et signale le geste 1
	(courir et sauter) qui ne se voit bien que côté client.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared.Net)

local Controllers = script.Parent
local Hud = require(Controllers.Hud)
local LocalCharacter = require(Controllers.LocalCharacter)
local Movement = require(Controllers.Movement)
local Input = require(Controllers.Input)

local Tutorial = {}

local player = Players.LocalPlayer
local metaRemote = Net.get("Meta")
local ui = Hud.ui

local INK = Color3.fromRGB(25, 22, 30)
local PAPER = Color3.fromRGB(250, 244, 230)
local YELLOW = Color3.fromRGB(255, 214, 40)

local card: Frame
local speech: TextLabel
local arrowPart: Part
local arrowGui: BillboardGui

local startPos: Vector3? = nil
local jumped = false
local movedSent = false
local matchCardUntil = 0

local function lines(): { [number]: string }
	local touch = Hud.isTouch()
	return {
		[1] = if touch
			then "Salut l'apprenti ! Je suis le contremaître. Cours jusqu'au stand de tir avec le joystick, et saute un coup !"
			else string.format(
				"Salut l'apprenti ! Je suis le contremaître. Cours jusqu'au stand de tir (%s pour sprinter) et saute un coup (%s) !",
				Input.label("Sprint"),
				Input.label("Jump")
			),
		[2] = if touch
			then "Bien ! Maintenant, tire sur trois mannequins différents avec le gros bouton de tir."
			else string.format(
				"Bien ! Maintenant, tire sur trois mannequins différents (%s).",
				Input.label("Fire")
			),
		[3] = "Parfait, t'es prêt. Entre dans le cercle JOUER pour ta première partie !",
		[4] = "Prends les cercles A, B et C. Les bots sont gentils aujourd'hui, profites-en !",
	}
end

local function invoke(action: string)
	task.spawn(function()
		pcall(function()
			metaRemote:InvokeServer(action)
		end)
	end)
end

local function lobbyTarget(step: number): Vector3?
	local lobby = workspace:FindFirstChild("Lobby")
	if not lobby then
		return nil
	end
	local name = if step == 3 then "TutoPlay" else "TutoRange"
	local value = lobby:GetAttribute(name)
	return if typeof(value) == "Vector3" then value else nil
end

local function currentStep(): number?
	local step = player:GetAttribute("TutorialStep")
	return if typeof(step) == "number" then step else nil
end

local function refresh()
	local step = currentStep()
	local inMatch = player:GetAttribute("InMatch") == true
	local text = step and lines()[step]
	if step == 2 then
		local hits = player:GetAttribute("TutorialHits")
		text = (text or "") .. "  (" .. tostring(if typeof(hits) == "number" then hits else 0) .. "/3)"
	end
	-- Étape 4 : la bulle s'affiche quelques secondes au début de la partie, puis s'efface.
	local visible = text ~= nil and (step ~= 4 or os.clock() < matchCardUntil)
	card.Visible = visible
	if visible then
		speech.Text = text :: string
	end
	local target = if step and step <= 3 and not inMatch then lobbyTarget(step) else nil
	arrowGui.Enabled = target ~= nil
	if target then
		arrowPart.Position = target + Vector3.new(0, 9, 0)
	end
end

function Tutorial.init()
	local gui = Instance.new("ScreenGui")
	gui.Name = "PetaradeursTuto"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 5
	gui.Parent = player:WaitForChild("PlayerGui")

	card = ui.frame(gui, {
		Name = "Contremaitre",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 66), -- juste sous la barre du haut
		Size = UDim2.fromOffset(560, 92),
		BackgroundColor3 = PAPER,
		Visible = false,
	})
	ui.corner(card, 14)
	ui.stroke(card, 3)
	ui.text(card, {
		Position = UDim2.fromOffset(8, 10),
		Size = UDim2.fromOffset(72, 72),
		Text = "👷",
		TextStrokeTransparency = 1,
	})
	speech = ui.text(card, {
		Position = UDim2.fromOffset(84, 8),
		Size = UDim2.new(1, -184, 1, -16),
		Text = "",
		TextColor3 = INK,
		TextStrokeTransparency = 1,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 22
	limit.Parent = speech
	ui.button(card, "Passer ⏭", YELLOW, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(90, 44),
	}, function()
		invoke("TutorialSkip")
	end)
	-- Petits écrans : la bulle se réduit
	local scale = Instance.new("UIScale")
	scale.Parent = card
	local function updateScale()
		local viewport = workspace.CurrentCamera.ViewportSize
		-- Téléphone à l'horizontale : écran bas, on réduit aussi selon la hauteur
		scale.Scale = math.min(1, (viewport.X - 20) / 560, viewport.Y / 620)
	end
	updateScale()
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)

	-- Flèche 3D au-dessus de l'objectif (pièce locale, invisible)
	arrowPart = Instance.new("Part")
	arrowPart.Name = "FlecheTuto"
	arrowPart.Anchored = true
	arrowPart.CanCollide = false
	arrowPart.CanQuery = false
	arrowPart.CanTouch = false
	arrowPart.Transparency = 1
	arrowPart.Size = Vector3.one
	arrowPart.Parent = workspace
	arrowGui = Instance.new("BillboardGui")
	arrowGui.Size = UDim2.fromOffset(70, 70)
	arrowGui.AlwaysOnTop = true
	arrowGui.LightInfluence = 0
	arrowGui.Enabled = false
	arrowGui.Adornee = arrowPart
	arrowGui.Parent = arrowPart
	local arrow = ui.text(arrowGui, { Size = UDim2.fromScale(1, 1), Text = "⬇", TextColor3 = YELLOW })
	arrow.TextStrokeTransparency = 0

	player:GetAttributeChangedSignal("TutorialStep"):Connect(function()
		if currentStep() == 1 then
			startPos, jumped, movedSent = nil, false, false
		end
		refresh()
	end)
	player:GetAttributeChangedSignal("TutorialHits"):Connect(refresh)
	Input.Changed:Connect(refresh)
	player:GetAttributeChangedSignal("InMatch"):Connect(function()
		if player:GetAttribute("InMatch") and currentStep() == 4 then
			matchCardUntil = os.clock() + 10
		end
		refresh()
	end)

	Movement.Jumped:Connect(function()
		if currentStep() == 1 then
			jumped = true
		end
	end)

	local clock = 0
	local bob = 0
	RunService.Heartbeat:Connect(function(dt)
		local step = currentStep()
		if step == nil then
			if card.Visible or arrowGui.Enabled then
				refresh()
			end
			return
		end
		if arrowGui.Enabled then
			bob += dt * 4
			arrowGui.StudsOffsetWorldSpace = Vector3.new(0, math.sin(bob) * 1.2, 0)
		end
		-- Geste 1 : 30 studs parcourus et au moins un saut
		if step == 1 and not movedSent and LocalCharacter.alive() then
			local root, humanoid = LocalCharacter.root, LocalCharacter.humanoid
			if root and humanoid then
				startPos = startPos or root.Position
				if jumped and (root.Position - (startPos :: Vector3)).Magnitude >= 30 then
					movedSent = true
					invoke("TutorialMoved")
				end
			end
		end
		clock += dt
		if clock >= 0.5 then
			clock = 0
			refresh()
		end
	end)
	refresh()
end

return Tutorial
