--[[
	Input : branche les touches du registre Shared.Controls sur les actions du jeu.

	- Touches du clavier et boutons de manette : ContextActionService, avec une
	  priorité au-dessus des contrôles par défaut de Roblox. Une touche qu'on
	  prend (ex. Espace donnée à la glissade) n'agit donc plus que pour nous.
	- Boutons de la souris : UserInputService, en ignorant les clics sur l'interface.
	- Input.capture : attend la prochaine touche (onglet Réglages > Commandes).

	Les chiffres 1 à 6 (classe, messages rapides) restent fixes, dans Main.
]]

local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Controls = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Controls"))

local Input = {}

local PRIORITY = Enum.ContextActionPriority.High.Value
local PREFIX = "Peta_"
-- Touches de saut de Roblox : laissées à Roblox tant qu'elles servent au saut,
-- coupées si le saut a été déplacé ailleurs.
local DEFAULT_JUMP = { "Space", "ButtonA" }

type Handler = (pressed: boolean) -> ()

local handlers: { [string]: Handler } = {}
local binds: Controls.Binds = Controls.resolve(nil)
local mouseMap: { [string]: string } = {} -- "MouseButton1" -> action
local heldMouse: { [string]: string } = {}
local holding: { [string]: boolean } = {}
local changedEvent = Instance.new("BindableEvent")
Input.Changed = changedEvent.Event

type Capture = { kind: string, callback: (string?) -> (), started: number }
local capturing: Capture? = nil
local capturedAt = 0 -- la touche qui termine une capture ne déclenche pas son action
local lastGamepad = false

local function dispatch(id: string, pressed: boolean)
	local action = Controls.get(id)
	if not pressed and not (action and action.Hold) then
		return
	end
	if pressed then
		holding[id] = true
	elseif not holding[id] then
		return
	else
		holding[id] = nil
	end
	local handler = handlers[id]
	if handler then
		handler(pressed)
	end
end

local function releaseAll()
	for id in holding do
		dispatch(id, false)
	end
end

local function finishCapture(name: string?)
	local c = capturing
	capturing = nil
	capturedAt = os.clock()
	if c then
		c.callback(name)
	end
end

-- Pendant une capture : renvoie true si l'entrée a été prise.
local function tryCapture(input: InputObject): boolean
	local c = capturing
	if not c then
		return false
	end
	if os.clock() - c.started < 0.15 then
		return true
	end
	local key = input.KeyCode
	if key == Enum.KeyCode.Escape or key == Enum.KeyCode.ButtonStart then
		finishCapture(nil)
		return true
	end
	if key == Enum.KeyCode.Backspace then
		finishCapture("") -- efface la touche de ce slot
		return true
	end
	local inputType = input.UserInputType
	if c.kind == "keyboard" then
		if inputType == Enum.UserInputType.Keyboard then
			finishCapture(key.Name)
		elseif
			inputType == Enum.UserInputType.MouseButton1
			or inputType == Enum.UserInputType.MouseButton2
			or inputType == Enum.UserInputType.MouseButton3
		then
			finishCapture(inputType.Name)
		end
	elseif inputType.Name:find("^Gamepad") and Controls.allowed("g", key.Name) then
		finishCapture(key.Name)
	end
	return true
end

local function rebind()
	releaseAll()
	for _, action in Controls.Actions do
		ContextActionService:UnbindAction(PREFIX .. action.Id)
	end
	ContextActionService:UnbindAction(PREFIX .. "SinkJump")
	table.clear(mouseMap)
	local used: { [string]: boolean } = {}
	for _, action in Controls.Actions do
		local codes = {}
		for _, slot in Controls.Slots do
			local name = (binds[action.Id] :: any)[slot]
			if name ~= "" then
				used[name] = true
				if Controls.robloxHandles(action.Id, name) then
					continue -- Roblox s'en charge (saut sur Espace / A)
				elseif name:find("^MouseButton") then
					mouseMap[name] = mouseMap[name] or action.Id
				else
					table.insert(codes, (Enum.KeyCode :: any)[name])
				end
			end
		end
		if #codes > 0 then
			local id = action.Id
			ContextActionService:BindActionAtPriority(PREFIX .. id, function(_, state, input)
				if capturing then
					if state == Enum.UserInputState.Begin then
						tryCapture(input)
					end
					return Enum.ContextActionResult.Sink
				end
				if state == Enum.UserInputState.Begin then
					if os.clock() - capturedAt > 0.1 then
						dispatch(id, true)
					end
				elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
					dispatch(id, false)
				end
				return Enum.ContextActionResult.Sink
			end, false, PRIORITY, table.unpack(codes))
		end
	end
	local sink = {}
	for _, name in DEFAULT_JUMP do
		if not used[name] then
			table.insert(sink, (Enum.KeyCode :: any)[name])
		end
	end
	if #sink > 0 then
		ContextActionService:BindActionAtPriority(PREFIX .. "SinkJump", function(_, state, input)
			if capturing and state == Enum.UserInputState.Begin then
				tryCapture(input)
			end
			return Enum.ContextActionResult.Sink
		end, false, PRIORITY, table.unpack(sink))
	end
	changedEvent:Fire()
end

local function signature(b: Controls.Binds): string
	local parts = {}
	for _, action in Controls.Actions do
		local x = b[action.Id]
		table.insert(parts, x.k1 .. "|" .. x.k2 .. "|" .. x.g)
	end
	return table.concat(parts, ";")
end

-- Touches du joueur (table sauvegardée dans ses réglages, ou nil pour les défauts).
-- Rien ne bouge si elles n'ont pas changé (le profil est renvoyé souvent).
function Input.setBinds(saved: any)
	local nextBinds = Controls.resolve(saved)
	if signature(nextBinds) == signature(binds) then
		return
	end
	binds = nextBinds
	rebind()
end

function Input.binds(): Controls.Binds
	return binds
end

-- Touches dont le caractère dépend de la disposition du clavier.
local LAYOUT_KEYS = {
	Semicolon = true,
	Comma = true,
	Period = true,
	Quote = true,
	LeftBracket = true,
	RightBracket = true,
	Minus = true,
	Equals = true,
	BackSlash = true,
}

-- Texte d'une touche, avec les lettres du clavier du joueur (AZERTY, QWERTZ…).
function Input.keyText(name: string): string
	if #name == 1 or LAYOUT_KEYS[name] then
		local ok, text = pcall(function()
			return UserInputService:GetStringForKeyCode((Enum.KeyCode :: any)[name])
		end)
		if ok and typeof(text) == "string" and text ~= "" then
			return string.upper(text)
		end
	end
	return Controls.keyName(name)
end

local function gamepadActive(): boolean
	return UserInputService:GetLastInputType().Name:find("^Gamepad") ~= nil
end

-- Touche à montrer pour une action (« E », « Clic gauche », « RB »…), "" si aucune.
function Input.label(id: string): string
	local b = binds[id]
	if not b then
		return ""
	end
	if gamepadActive() and b.g ~= "" then
		return Controls.keyName(b.g)
	end
	local name = if b.k1 ~= "" then b.k1 else b.k2
	return if name ~= "" then Input.keyText(name) else ""
end

-- Attend la prochaine touche (kind : "keyboard" ou "gamepad"). callback("") avec
-- Retour arrière (effacer), callback(nil) si le joueur annule (Échap) ou
-- n'appuie sur rien pendant 8 s.
function Input.capture(kind: string, callback: (string?) -> ())
	if capturing then
		finishCapture(nil)
	end
	local c = { kind = kind, callback = callback, started = os.clock() }
	capturing = c
	task.delay(8, function()
		if capturing == c then
			finishCapture(nil)
		end
	end)
end

function Input.isCapturing(): boolean
	return capturing ~= nil
end

function Input.init(actionHandlers: { [string]: Handler })
	handlers = actionHandlers
	UserInputService.InputBegan:Connect(function(input, processed)
		if capturing then
			tryCapture(input)
			return
		end
		local id = mouseMap[input.UserInputType.Name]
		if id and not processed then
			heldMouse[input.UserInputType.Name] = id
			dispatch(id, true)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		local id = heldMouse[input.UserInputType.Name]
		if id then
			heldMouse[input.UserInputType.Name] = nil
			dispatch(id, false)
		end
	end)
	-- Les libellés passent de « E » à « LB » quand le joueur prend sa manette.
	lastGamepad = gamepadActive()
	UserInputService.LastInputTypeChanged:Connect(function()
		local now = gamepadActive()
		if now ~= lastGamepad then
			lastGamepad = now
			changedEvent:Fire()
		end
	end)
	rebind()
end

return Input
