--[[
	L'Atelier : interface de la plateforme admin des Pétaradeurs (lieu privé).

	Une liste des fiches à gauche, la fiche au centre (formulaire construit à
	partir de Shared.Schema, sans écran codé à la main), les calculs et les
	changements en attente à droite, et en haut : Publier, Versions, Journal, Rôles.
	Chaque champ modifié est enregistré tout de suite dans le brouillon commun
	(côté serveur) ; les joueurs ne le voient qu'après « Publier ».

	L'Atelier est en français seulement (outil interne, voir le cahier des charges).
	Ne tourne que dans le lieu Atelier ; le jeu normal est dans Main.client.luau.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
if require(Shared.Places).role() ~= "atelier" then
	return
end
local Config = require(Shared.Config)
local Schema = require(Shared.Schema)
local Content = require(Shared.Content)

local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("Atelier") :: RemoteFunction

----------------------------------------------------------------------
-- Apparence (sobre, lisible pour travailler longtemps)
----------------------------------------------------------------------
local C = {
	bg = Color3.fromRGB(30, 31, 34),
	panel = Color3.fromRGB(43, 45, 49),
	panel2 = Color3.fromRGB(49, 51, 56),
	field = Color3.fromRGB(30, 31, 34),
	line = Color3.fromRGB(64, 66, 72),
	text = Color3.fromRGB(242, 243, 245),
	muted = Color3.fromRGB(154, 160, 166),
	accent = Color3.fromRGB(76, 141, 246),
	draft = Color3.fromRGB(240, 160, 48),
	danger = Color3.fromRGB(229, 83, 75),
	ok = Color3.fromRGB(63, 185, 80),
}
local FONT = Enum.Font.Gotham
local BOLD = Enum.Font.GothamBold
local TYPE_ORDER = { "Weapon", "Ability", "Class", "Structure" }

local function make(className: string, props: { [string]: any }, children: { Instance }?): any
	local obj = Instance.new(className)
	for k, v in props do
		if k ~= "Parent" then
			(obj :: any)[k] = v
		end
	end
	for _, child in children or {} do
		child.Parent = obj
	end
	if props.Parent then
		obj.Parent = props.Parent
	end
	return obj
end

local function corner(r: number?): UICorner
	return make("UICorner", { CornerRadius = UDim.new(0, r or 6) })
end

local function pad(px: number): UIPadding
	return make("UIPadding", {
		PaddingLeft = UDim.new(0, px),
		PaddingRight = UDim.new(0, px),
		PaddingTop = UDim.new(0, px),
		PaddingBottom = UDim.new(0, px),
	})
end

local function label(props: { [string]: any }): TextLabel
	local base = {
		BackgroundTransparency = 1,
		Font = FONT,
		TextSize = 15,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Size = UDim2.new(1, 0, 0, 20),
	}
	for k, v in props do
		base[k] = v
	end
	return make("TextLabel", base)
end

local function button(text: string, color: Color3?, props: { [string]: any }?): TextButton
	local base = {
		Text = text,
		Font = BOLD,
		TextSize = 14,
		TextColor3 = C.text,
		BackgroundColor3 = color or C.panel2,
		AutoButtonColor = true,
		Size = UDim2.new(0, 0, 0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
	}
	for k, v in props or {} do
		base[k] = v
	end
	return make("TextButton", base, { corner(6), pad(8) })
end

local function list(parent: Instance, padding: number?, horizontal: boolean?): UIListLayout
	return make("UIListLayout", {
		Parent = parent,
		Padding = UDim.new(0, padding or 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = if horizontal then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical,
		VerticalAlignment = if horizontal then Enum.VerticalAlignment.Center else Enum.VerticalAlignment.Top,
	})
end

local function scroller(props: { [string]: any }): ScrollingFrame
	local base = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = C.line,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
	}
	for k, v in props do
		base[k] = v
	end
	return make("ScrollingFrame", base)
end

local function clear(frame: Instance)
	for _, child in frame:GetChildren() do
		if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
			child:Destroy()
		end
	end
end

----------------------------------------------------------------------
-- État
----------------------------------------------------------------------
local defaults = Content.capture(Config)
local state = {
	role = nil :: string?,
	roleName = "",
	perms = {} :: { [string]: boolean },
	persistent = true,
	published = { version = 0, overrides = {} } :: any,
	draft = { rev = 0, overrides = {} } :: any,
	pending = {} :: { any },
	selected = nil :: { type: string, id: string }?,
	showAll = false,
	search = "",
}

local function call(request: any): any
	local ok, result = pcall(function()
		return remote:InvokeServer(request)
	end)
	if not ok or type(result) ~= "table" then
		return { ok = false, errors = { "le serveur de l'Atelier ne répond pas" } }
	end
	return result
end

local names: { [number]: string } = {}
local function nameOf(userId: number?): string
	if not userId or userId == 0 then
		return "—"
	end
	if names[userId] then
		return names[userId]
	end
	local ok, name = pcall(function()
		return Players:GetNameFromUserIdAsync(userId)
	end)
	names[userId] = if ok then name else ("joueur " .. userId)
	return names[userId]
end

local function ficheName(typeName: string, id: string): string
	local def = defaults[typeName] and defaults[typeName][id]
	return def and (def.Name or def.DisplayName) or id
end

local function fieldLabel(typeName: string, key: string): string
	local f = Schema.field(typeName, key)
	return f and f.Label or key
end

local function when(at: number?): string
	if not at or at == 0 then
		return "—"
	end
	return os.date("%d/%m/%Y %H:%M", at) :: string
end

-- Fiche effective (valeurs décodées) pour un jeu de surcharges.
local function effectiveFiche(overrides: any, typeName: string, id: string): any
	local fiche = Content.copy(defaults[typeName][id])
	local over = overrides and overrides[typeName] and overrides[typeName][id]
	for key, value in over or {} do
		local decoded = Content.decode(value)
		if type(decoded) == "table" and type(fiche[key]) == "table" then
			for sk, sv in decoded do
				fiche[key][sk] = sv
			end
		else
			fiche[key] = decoded
		end
	end
	return fiche
end

local function pendingFor(typeName: string, id: string, key: string?): { any }
	local out = {}
	for _, change in state.pending do
		if change.Type == typeName and change.Id == id and (key == nil or change.Key == key) then
			table.insert(out, change)
		end
	end
	return out
end

----------------------------------------------------------------------
-- Interface : cadre général
----------------------------------------------------------------------
pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end)
player.CameraMode = Enum.CameraMode.Classic
UserInputService.MouseIconEnabled = true
UserInputService.MouseBehavior = Enum.MouseBehavior.Default

local gui = make("ScreenGui", {
	Name = "Atelier",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Parent = player:WaitForChild("PlayerGui"),
})
local root = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.bg, BorderSizePixel = 0, Parent = gui })

local TOP = 52
local topBar = make("Frame", {
	Size = UDim2.new(1, 0, 0, TOP),
	BackgroundColor3 = C.panel,
	BorderSizePixel = 0,
	Parent = root,
}, { pad(10) })
label({
	Text = "L'Atelier · Les Pétaradeurs",
	Font = BOLD,
	TextSize = 18,
	Position = UDim2.new(0, 210, 0, 0), -- les boutons de Roblox occupent le coin haut gauche
	Size = UDim2.new(0, 240, 1, 0),
	Parent = topBar,
})

local actions = make("Frame", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, 0, 0, 0),
	Size = UDim2.new(0, 560, 1, 0),
	BackgroundTransparency = 1,
	Parent = topBar,
})
local actionsLayout = list(actions, 6, true)
actionsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right

local memoryBanner = label({
	Text = "  Banque en mémoire (Studio sans accès aux API) : rien n'est gardé, aucune partie n'est touchée.",
	BackgroundTransparency = 0,
	BackgroundColor3 = C.draft,
	TextColor3 = C.bg,
	Font = BOLD,
	TextSize = 13,
	Position = UDim2.new(0, 0, 0, TOP),
	Size = UDim2.new(1, 0, 0, 22),
	Visible = false,
	Parent = root,
})

local body = make("Frame", {
	Position = UDim2.new(0, 0, 0, TOP),
	Size = UDim2.new(1, 0, 1, -TOP),
	BackgroundTransparency = 1,
	Parent = root,
})

local LEFT, RIGHT = 270, 330
local leftPane = make("Frame", {
	Size = UDim2.new(0, LEFT, 1, 0),
	BackgroundColor3 = C.panel,
	BorderSizePixel = 0,
	Parent = body,
}, { pad(10) })
local statusLabel = label({
	Text = "",
	TextColor3 = C.muted,
	TextSize = 13,
	TextWrapped = true,
	TextTruncate = Enum.TextTruncate.None,
	TextYAlignment = Enum.TextYAlignment.Top,
	Size = UDim2.new(1, 0, 0, 36),
	Parent = leftPane,
})
local searchBox = make("TextBox", {
	PlaceholderText = "Rechercher une fiche…",
	Text = "",
	ClearTextOnFocus = false,
	Font = FONT,
	TextSize = 14,
	TextColor3 = C.text,
	PlaceholderColor3 = C.muted,
	BackgroundColor3 = C.field,
	TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.new(0, 0, 0, 40),
	Size = UDim2.new(1, 0, 0, 30),
	Parent = leftPane,
}, { corner(6), pad(8) })
local ficheList = scroller({ Position = UDim2.new(0, 0, 0, 80), Size = UDim2.new(1, 0, 1, -80), Parent = leftPane })
list(ficheList, 2)

local center = scroller({
	Position = UDim2.new(0, LEFT, 0, 0),
	Size = UDim2.new(1, -LEFT - RIGHT, 1, 0),
	Parent = body,
})
pad(18).Parent = center
list(center, 6)

local rightPane = scroller({
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, 0, 0, 0),
	Size = UDim2.new(0, RIGHT, 1, 0),
	BackgroundTransparency = 0,
	BackgroundColor3 = C.panel,
	Parent = body,
})
pad(12).Parent = rightPane
list(rightPane, 6)

-- Petits messages en bas de l'écran
local toastArea = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -16),
	Size = UDim2.new(0, 520, 0, 200),
	BackgroundTransparency = 1,
	ZIndex = 50,
	Parent = gui,
})
local toastLayout = list(toastArea, 6)
toastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom

local function toast(text: string, color: Color3?)
	local t = label({
		Text = text,
		TextWrapped = true,
		TextTruncate = Enum.TextTruncate.None,
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 0,
		BackgroundColor3 = color or C.panel2,
		TextColor3 = if color then C.bg else C.text,
		Font = BOLD,
		TextSize = 14,
		ZIndex = 51,
		Parent = toastArea,
	})
	corner(6).Parent = t
	pad(10).Parent = t
	task.delay(5, function()
		t:Destroy()
	end)
end

local function showErrors(result: any)
	for _, e in result.errors or { "erreur inconnue" } do
		toast(e, C.danger)
	end
end

----------------------------------------------------------------------
-- Fenêtres (publier, versions, journal, rôles)
----------------------------------------------------------------------
local overlay = make("TextButton", {
	Text = "",
	AutoButtonColor = false,
	BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 0.45,
	Size = UDim2.fromScale(1, 1),
	Visible = false,
	ZIndex = 20,
	Parent = gui,
})
local modal = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(0, 760, 0.8, 0),
	BackgroundColor3 = C.panel,
	ZIndex = 21,
	Parent = overlay,
}, { corner(8), pad(16) })
local modalTitle =
	label({ Text = "", Font = BOLD, TextSize = 18, Size = UDim2.new(1, -40, 0, 26), ZIndex = 22, Parent = modal })
local modalClose = button("✕", nil, {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, 0, 0, 0),
	AutomaticSize = Enum.AutomaticSize.None,
	Size = UDim2.new(0, 30, 0, 30),
	ZIndex = 22,
	Parent = modal,
})
local modalBody = scroller({
	Position = UDim2.new(0, 0, 0, 40),
	Size = UDim2.new(1, 0, 1, -40),
	ZIndex = 22,
	Parent = modal,
})
list(modalBody, 6)

local function closeModal()
	overlay.Visible = false
	clear(modalBody)
end
modalClose.MouseButton1Click:Connect(closeModal)

local function openModal(title: string)
	clear(modalBody)
	modalTitle.Text = title
	overlay.Visible = true
end

local function modalText(text: string, color: Color3?, order: number?): TextLabel
	return label({
		Text = text,
		TextColor3 = color or C.text,
		TextWrapped = true,
		TextTruncate = Enum.TextTruncate.None,
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 22,
		LayoutOrder = order or 0,
		Parent = modalBody,
	})
end

-- Ligne de changement : « Arme · Fusil à rivets · Dégâts par tir : 20 → 24 »
local function changeText(change: any): string
	local f = Schema.field(change.Type, change.Key)
	local unit = f and f.Unit and (" " .. f.Unit) or ""
	return string.format(
		"%s · %s · %s : %s → %s%s",
		Schema.Types[change.Type] and Schema.Types[change.Type].Label or change.Type,
		ficheName(change.Type, change.Id),
		fieldLabel(change.Type, change.Key),
		Content.format(change.Before),
		Content.format(change.After),
		unit
	)
end

----------------------------------------------------------------------
-- Rendu
----------------------------------------------------------------------
local render: () -> ()
local refresh: () -> ()
local windows: { [string]: () -> () } = {} -- fenêtres, définies plus bas

local function send(ops: { any })
	for _, op in ops do
		op.From = Content.get(state.draft.overrides, op.Type, op.Id, op.Key)
	end
	local result = call({ action = "modifier", ops = ops })
	if not result.ok then
		showErrors(result)
	end
	refresh()
end

local function renderList()
	clear(ficheList)
	local order = 0
	local query = string.lower(state.search)
	for _, typeName in TYPE_ORDER do
		local ct = Schema.Types[typeName]
		local ids = {}
		for id in defaults[typeName] or {} do
			local name = ficheName(typeName, id)
			if query == "" or string.find(string.lower(name .. " " .. id), query, 1, true) then
				table.insert(ids, id)
			end
		end
		if #ids == 0 then
			continue
		end
		table.sort(ids, function(a, b)
			return ficheName(typeName, a) < ficheName(typeName, b)
		end)
		order += 1
		label({
			Text = ct.Label .. "s",
			Font = BOLD,
			TextSize = 12,
			TextColor3 = C.muted,
			Size = UDim2.new(1, 0, 0, 26),
			TextYAlignment = Enum.TextYAlignment.Bottom,
			LayoutOrder = order,
			Parent = ficheList,
		})
		for _, id in ids do
			order += 1
			local selected = state.selected and state.selected.type == typeName and state.selected.id == id
			local hasDraft = #pendingFor(typeName, id) > 0
			local hasPublished = state.published.overrides[typeName] and state.published.overrides[typeName][id]
			local b = make("TextButton", {
				Text = "",
				AutoButtonColor = true,
				BackgroundColor3 = if selected then C.panel2 else C.panel,
				BorderSizePixel = 0,
				Size = UDim2.new(1, -6, 0, 30),
				LayoutOrder = order,
				Parent = ficheList,
			}, { corner(5) })
			label({
				Text = ficheName(typeName, id),
				Position = UDim2.new(0, 10, 0, 0),
				Size = UDim2.new(1, -40, 1, 0),
				Font = if selected then BOLD else FONT,
				Parent = b,
			})
			if hasDraft or hasPublished then
				label({
					Text = "●",
					TextColor3 = if hasDraft then C.draft else C.accent,
					TextXAlignment = Enum.TextXAlignment.Right,
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -8, 0, 0),
					Size = UDim2.new(0, 20, 1, 0),
					Parent = b,
				})
			end
			b.MouseButton1Click:Connect(function()
				state.selected = { type = typeName, id = id }
				render()
			end)
		end
	end
end

-- Liste déroulante sous un bouton (énumérations et références)
local function dropdown(anchor: GuiObject, options: { { value: string, text: string } }, onPick: (string) -> ())
	local catcher = make("TextButton", {
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 30,
		Parent = gui,
	})
	local height = math.min(#options * 28 + 8, 300)
	local pos = anchor.AbsolutePosition
	local box = scroller({
		Position = UDim2.fromOffset(pos.X, pos.Y + anchor.AbsoluteSize.Y + 2),
		Size = UDim2.fromOffset(math.max(anchor.AbsoluteSize.X, 200), height),
		BackgroundTransparency = 0,
		BackgroundColor3 = C.panel2,
		ZIndex = 31,
		Parent = catcher,
	})
	pad(4).Parent = box
	list(box, 2)
	for i, option in options do
		local item = button(option.text, C.panel2, {
			AutomaticSize = Enum.AutomaticSize.None,
			Size = UDim2.new(1, -8, 0, 26),
			Font = FONT,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 32,
			LayoutOrder = i,
			Parent = box,
		})
		item.MouseButton1Click:Connect(function()
			catcher:Destroy()
			onPick(option.value)
		end)
	end
	catcher.MouseButton1Click:Connect(function()
		catcher:Destroy()
	end)
end

local function parseNumbers(text: string, count: number): { number }?
	local out = {}
	for part in string.gmatch(text, "[^;%s]+") do
		local n = tonumber((string.gsub(part, ",", ".")))
		if n then
			table.insert(out, n)
		end
	end
	-- « 120, 100, 80 » : la virgule sert aussi de séparateur
	if #out ~= count then
		out = {}
		for part in string.gmatch(text, "[^,;%s]+") do
			local n = tonumber(part)
			if not n then
				return nil
			end
			table.insert(out, n)
		end
	end
	return if #out == count then out else nil
end

local function textInput(parent: Instance, text: string, editable: boolean, onCommit: (string) -> ()): TextBox
	local box = make("TextBox", {
		Text = text,
		PlaceholderText = "—",
		ClearTextOnFocus = false,
		TextEditable = editable,
		Font = FONT,
		TextSize = 14,
		TextColor3 = C.text,
		PlaceholderColor3 = C.muted,
		BackgroundColor3 = C.field,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, 0, 1, 0),
		Parent = parent,
	}, { corner(5), pad(6) })
	box.FocusLost:Connect(function()
		if box.Text ~= text then
			onCommit(box.Text)
		end
	end)
	return box
end

-- Éditeur d'un champ selon son type. `value` : valeur effective du brouillon (décodée).
local function fieldEditor(parent: Instance, f: any, value: any, commit: (any) -> ())
	local editable = state.perms.modifier == true
	local t = f.Type
	if t == "number" or t == "integer" then
		textInput(parent, if value == nil then "" else Content.format(value), editable, function(text)
			local n = tonumber((string.gsub(text, ",", ".")))
			if not n then
				toast(f.Label .. " : nombre attendu", C.danger)
				render()
				return
			end
			commit(n)
		end)
	elseif t == "text" then
		textInput(parent, value or "", editable, function(text)
			commit(text)
		end)
	elseif t == "bool" then
		local b = button(if value then "Oui" else "Non", if value then C.ok else C.panel2, {
			AutomaticSize = Enum.AutomaticSize.None,
			Size = UDim2.new(0, 80, 1, 0),
			Parent = parent,
		})
		b.MouseButton1Click:Connect(function()
			if editable then
				commit(not value)
			end
		end)
	elseif t == "enum" or t == "ref" then
		local options = {}
		if t == "enum" then
			for _, o in f.Options or {} do
				table.insert(options, { value = o, text = o })
			end
		else
			for refId in defaults[f.Ref] or {} do
				table.insert(options, { value = refId, text = ficheName(f.Ref, refId) .. "  (" .. refId .. ")" })
			end
			table.sort(options, function(a, b)
				return a.text < b.text
			end)
		end
		local shown = if value == nil then "—" elseif t == "ref" then ficheName(f.Ref, value) else tostring(value)
		local b = button(shown .. "  v", C.field, {
			AutomaticSize = Enum.AutomaticSize.None,
			Size = UDim2.new(1, 0, 1, 0),
			Font = FONT,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = parent,
		})
		b.MouseButton1Click:Connect(function()
			if editable then
				dropdown(b, options, function(picked)
					commit(picked)
				end)
			end
		end)
	elseif t == "color" then
		local text = ""
		if typeof(value) == "Color3" then
			text = string.format(
				"%d, %d, %d",
				math.floor(value.R * 255 + 0.5),
				math.floor(value.G * 255 + 0.5),
				math.floor(value.B * 255 + 0.5)
			)
			make("Frame", {
				BackgroundColor3 = value,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -4, 0.5, 0),
				Size = UDim2.new(0, 22, 0, 22),
				ZIndex = 3,
				Parent = parent,
			}, { corner(4) })
		end
		textInput(parent, text, editable, function(input)
			local rgb = parseNumbers(input, 3)
			if not rgb then
				toast(f.Label .. " : écrire trois nombres de 0 à 255, ex. 120, 100, 80", C.danger)
				render()
				return
			end
			commit(Color3.fromRGB(math.clamp(rgb[1], 0, 255), math.clamp(rgb[2], 0, 255), math.clamp(rgb[3], 0, 255)))
		end)
	elseif t == "vector3" then
		local text = ""
		if typeof(value) == "Vector3" then
			text =
				string.format("%s, %s, %s", Content.format(value.X), Content.format(value.Y), Content.format(value.Z))
		end
		textInput(parent, text, editable, function(input)
			local xyz = parseNumbers(input, 3)
			if not xyz then
				toast(f.Label .. " : écrire trois nombres, ex. 4; 6; 1", C.danger)
				render()
				return
			end
			commit(Vector3.new(xyz[1], xyz[2], xyz[3]))
		end)
	end
end

local rowOrder = 0
local function fieldRow(
	typeName: string,
	id: string,
	f: any,
	value: any,
	indent: number,
	commit: (any) -> (),
	key: string?
)
	rowOrder += 1
	local changes = if key then pendingFor(typeName, id, key) else {}
	local publishedOver = key and Content.get(state.published.overrides, typeName, id, key) ~= nil
	local draftOver = key and Content.get(state.draft.overrides, typeName, id, key) ~= nil
	local row = make("Frame", {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
		LayoutOrder = rowOrder,
		Parent = center,
	})
	if key then
		make("Frame", {
			Size = UDim2.new(0, 3, 1, -6),
			Position = UDim2.new(0, 0, 0, 3),
			BorderSizePixel = 0,
			BackgroundColor3 = if #changes > 0 then C.draft elseif publishedOver then C.accent else C.line,
			BackgroundTransparency = if #changes > 0 or publishedOver then 0 else 0.6,
			Parent = row,
		})
	end
	label({
		Text = f.Label .. (if f.Unit then "  (" .. f.Unit .. ")" else ""),
		TextColor3 = if indent > 0 then C.muted else C.text,
		Position = UDim2.new(0, 12 + indent, 0, 0),
		Size = UDim2.new(0.36, -12 - indent, 1, 0),
		Parent = row,
	})
	local slot = make("Frame", {
		Position = UDim2.new(0.36, 0, 0, 3),
		Size = UDim2.new(0.3, 0, 1, -6),
		BackgroundTransparency = 1,
		Parent = row,
	})
	fieldEditor(slot, f, value, commit)
	-- Valeur par défaut (code) et bouton « revenir au défaut »
	local default = key and defaults[typeName][id][key]
	local hint = ""
	if key and f.Type ~= "struct" then
		hint = "défaut " .. Content.format(Content.encode(default))
		if f.Min and f.Max then
			hint ..= string.format("  [%s à %s]", Content.format(f.Min), Content.format(f.Max))
		end
	elseif f.Min and f.Max then
		hint = string.format("[%s à %s]", Content.format(f.Min), Content.format(f.Max))
	end
	label({
		Text = hint,
		TextColor3 = C.muted,
		TextSize = 12,
		Position = UDim2.new(0.66, 10, 0, 0),
		Size = UDim2.new(0.34, -84, 1, 0),
		Parent = row,
	})
	if key and draftOver and state.perms.modifier then
		local reset = button("Défaut", nil, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			AutomaticSize = Enum.AutomaticSize.None,
			Size = UDim2.new(0, 64, 0, 26),
			Parent = row,
		})
		reset.MouseButton1Click:Connect(function()
			send({ { Type = typeName, Id = id, Key = key, Value = nil } })
		end)
	end
end

local function renderForm()
	clear(center)
	rowOrder = 0
	local sel = state.selected
	if not sel then
		label({
			Text = "Choisis une fiche dans la liste à gauche.",
			TextColor3 = C.muted,
			Size = UDim2.new(1, 0, 0, 40),
			Parent = center,
		})
		return
	end
	local typeName, id = sel.type, sel.id
	local ct = Schema.Types[typeName]
	local fiche = effectiveFiche(state.draft.overrides, typeName, id)
	label({ Text = ficheName(typeName, id), Font = BOLD, TextSize = 24, Size = UDim2.new(1, 0, 0, 30), Parent = center })
	rowOrder += 1
	local sub = make("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		LayoutOrder = rowOrder,
		Parent = center,
	})
	label({
		Text = ct.Label .. " · identifiant " .. id,
		TextColor3 = C.muted,
		TextSize = 13,
		Size = UDim2.new(0.6, 0, 1, 0),
		Parent = sub,
	})
	local toggle = button(if state.showAll then "Masquer les champs vides" else "Afficher tous les champs", nil, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Font = FONT,
		TextSize = 13,
		Parent = sub,
	})
	toggle.MouseButton1Click:Connect(function()
		state.showAll = not state.showAll
		renderForm()
	end)

	local groups, groupOrder = {}, {}
	for _, f in ct.Fields do
		local present = fiche[f.Key] ~= nil
		if present or state.showAll then
			local g = f.Group or "Général"
			if not groups[g] then
				groups[g] = {}
				table.insert(groupOrder, g)
			end
			table.insert(groups[g], f)
		end
	end
	for _, g in groupOrder do
		rowOrder += 1
		label({
			Text = g,
			Font = BOLD,
			TextSize = 12,
			TextColor3 = C.muted,
			Size = UDim2.new(1, 0, 0, 30),
			TextYAlignment = Enum.TextYAlignment.Bottom,
			LayoutOrder = rowOrder,
			Parent = center,
		})
		for _, f in groups[g] do
			local key = f.Key
			if f.Type == "struct" then
				fieldRow(typeName, id, { Label = f.Label, Type = "struct" }, nil, 0, function() end, key)
				local current = fiche[key] or {}
				for _, sf in f.Fields or {} do
					fieldRow(typeName, id, sf, current[sf.Key], 24, function(v)
						local whole = Content.copy(current)
						whole[sf.Key] = v
						send({ { Type = typeName, Id = id, Key = key, Value = Content.encode(whole) } })
					end)
				end
			else
				fieldRow(typeName, id, f, fiche[key], 0, function(v)
					send({ { Type = typeName, Id = id, Key = key, Value = Content.encode(v) } })
				end, key)
			end
		end
	end
end

local function rightText(text: string, color: Color3?, size: number?, bold: boolean?)
	return label({
		Text = text,
		TextColor3 = color or C.text,
		TextSize = size or 14,
		Font = if bold then BOLD else FONT,
		TextWrapped = true,
		TextTruncate = Enum.TextTruncate.None,
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = rightPane,
	})
end

local function renderRight()
	clear(rightPane)
	local sel = state.selected
	if sel and sel.type == "Weapon" then
		rightText("CALCULS", C.muted, 12, true)
		local hp = Config.Atelier.TtkHealth
		local before = effectiveFiche(state.published.overrides, "Weapon", sel.id)
		local after = effectiveFiche(state.draft.overrides, "Weapon", sel.id)
		local t0, t1 = Content.ttk(before, hp), Content.ttk(after, hp)
		local function fmt(t: number?): string
			return if t then string.format("%.2f s", t) else "—"
		end
		local warn = t1 and t1 < Config.Atelier.MinTtk
		rightText(
			string.format(
				"Temps pour abattre %d PV : %s%s",
				hp,
				fmt(t1),
				if t0 ~= t1 then "  (en jeu : " .. fmt(t0) .. ")" else ""
			),
			if warn then C.draft else C.text
		)
		if warn then
			rightText(string.format("⚠ Sous le minimum conseillé de %.1f s.", Config.Atelier.MinTtk), C.draft, 13)
		end
		rightText("Tirs au corps, à bout portant, sans rater.", C.muted, 12)
	end
	if sel then
		rightText("CHANGEMENTS EN ATTENTE SUR CETTE FICHE", C.muted, 12, true)
		local changes = pendingFor(sel.type, sel.id)
		if #changes == 0 then
			rightText("Aucun : la fiche est comme en jeu.", C.muted, 13)
		end
		for _, change in changes do
			local f = Schema.field(change.Type, change.Key)
			rightText(
				string.format(
					"%s : %s → %s%s",
					fieldLabel(change.Type, change.Key),
					Content.format(change.Before),
					Content.format(change.After),
					f and f.Unit and (" " .. f.Unit) or ""
				),
				C.draft,
				13
			)
		end
	end
	rightText("COMMENT ÇA MARCHE", C.muted, 12, true)
	rightText(
		"Chaque champ modifié est enregistré tout de suite dans le brouillon commun (trait orange). "
			.. "Les joueurs ne voient rien avant « Publier » : les parties reçoivent la nouvelle version "
			.. "à la manche suivante. Trait bleu : valeur déjà publiée, différente du code. "
			.. "« Défaut » remet la valeur du code.",
		C.muted,
		13
	)
end

local function renderTop()
	clear(actions)
	statusLabel.Text = string.format(
		"%s · en jeu : v%d\nBrouillon : %d changement%s",
		state.roleName,
		state.published.version,
		#state.pending,
		if #state.pending > 1 then "s" else ""
	)
	memoryBanner.Visible = not state.persistent
	body.Position = UDim2.new(0, 0, 0, if state.persistent then TOP else TOP + 22)
	body.Size = UDim2.new(1, 0, 1, if state.persistent then -TOP else -TOP - 22)

	local order = 0
	local function action(text: string, color: Color3?, fn: () -> ())
		order += 1
		local b = button(text, color, { LayoutOrder = order, Parent = actions })
		b.MouseButton1Click:Connect(fn)
	end
	if state.perms.journal then
		action("Journal", nil, function()
			windows.journal()
		end)
	end
	if state.perms.roles then
		action("Rôles", nil, function()
			windows.roles()
		end)
	end
	action("Versions", nil, function()
		windows.versions()
	end)
	if state.perms.modifier and #state.pending > 0 then
		action("Annuler le brouillon", nil, function()
			windows.discard()
		end)
	end
	if state.perms.publier then
		action(
			if #state.pending > 0 then "Publier…" else "Rien à publier",
			if #state.pending > 0 then C.accent else nil,
			function()
				if #state.pending > 0 then
					windows.publish()
				end
			end
		)
	end
end

render = function()
	renderTop()
	renderList()
	renderForm()
	renderRight()
end

refresh = function()
	local result = call({ action = "etat" })
	if not result.ok then
		showErrors(result)
		return
	end
	state.role = result.role
	state.roleName = result.roleName or ""
	state.perms = result.permissions or {}
	state.persistent = result.persistent ~= false
	state.published = result.published
	state.draft = result.draft
	state.pending = result.pending or {}
	render()
end

searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	state.search = searchBox.Text
	renderList()
end)

----------------------------------------------------------------------
-- Fenêtres
----------------------------------------------------------------------
local function confirmButton(text: string, color: Color3, confirmText: string, fn: () -> (), order: number?)
	local b = button(text, color, { ZIndex = 23, LayoutOrder = order or 0, Parent = modalBody })
	local armed = false
	b.MouseButton1Click:Connect(function()
		if not armed then
			armed = true
			b.Text = confirmText
			return
		end
		fn()
	end)
	return b
end

local function openPublish()
	openModal(string.format("Publier la version v%d", state.published.version + 1))
	modalText("Ces changements partiront dans toutes les parties, à la manche suivante :", C.muted, 1)
	local order = 1
	local warnings = 0
	for _, change in state.pending do
		order += 1
		modalText(changeText(change), C.text, order)
		if change.Warning then
			warnings += 1
			order += 1
			modalText("    ⚠ " .. change.Warning, C.draft, order)
		end
	end
	order += 1
	if warnings > 0 then
		modalText(
			string.format(
				"%d alerte%s d'équilibrage : explique ton choix dans le message.",
				warnings,
				if warnings > 1 then "s" else ""
			),
			C.draft,
			order
		)
		order += 1
	end
	local message = make("TextBox", {
		PlaceholderText = "Message de publication (obligatoire), ex. « Rivets un peu plus forts après le playtest »",
		Text = "",
		ClearTextOnFocus = false,
		MultiLine = true,
		TextWrapped = true,
		Font = FONT,
		TextSize = 14,
		TextColor3 = C.text,
		PlaceholderColor3 = C.muted,
		BackgroundColor3 = C.field,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Size = UDim2.new(1, 0, 0, 70),
		ZIndex = 23,
		LayoutOrder = order,
		Parent = modalBody,
	}, { corner(6), pad(8) })
	order += 1
	local b = button("Publier maintenant", C.accent, { ZIndex = 23, LayoutOrder = order, Parent = modalBody })
	b.MouseButton1Click:Connect(function()
		b.Text = "Publication…"
		local result = call({ action = "publier", message = message.Text })
		if result.ok then
			closeModal()
			toast(string.format("Version v%d publiée (%d champ(s)).", result.version, result.changes), C.ok)
		else
			b.Text = "Publier maintenant"
			showErrors(result)
		end
		refresh()
	end)
end

local function openVersions()
	openModal("Versions publiées")
	local result = call({ action = "versions" })
	if not result.ok then
		showErrors(result)
		return
	end
	modalText(
		"Revenir à une version publie une nouvelle version identique : l'historique n'est jamais effacé."
			.. (if #state.pending > 0 then " Attention : le brouillon en cours sera remplacé." else ""),
		C.muted,
		0
	)
	local order = 0
	local function versionRow(v: any)
		order += 1
		local row = make("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = C.panel2,
			ZIndex = 22,
			LayoutOrder = order,
			Parent = modalBody,
		}, { corner(6), pad(8) })
		list(row, 4)
		local current = v.version == state.published.version
		label({
			Text = string.format(
				"v%d%s · %s · %s",
				v.version,
				if current then " (en jeu)" else "",
				when(v.at),
				if v.version == 0 then "valeurs du code" else nameOf(v.by)
			),
			Font = BOLD,
			ZIndex = 23,
			Parent = row,
		})
		label({
			Text = (v.message or "")
				.. (if v.from then string.format("  (retour à v%d)", v.from) else "")
				.. (if v.fields then string.format(" · %d champ(s) différents du code", v.fields) else ""),
			TextColor3 = C.muted,
			TextWrapped = true,
			TextTruncate = Enum.TextTruncate.None,
			AutomaticSize = Enum.AutomaticSize.Y,
			ZIndex = 23,
			Parent = row,
		})
		local buttons =
			make("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, ZIndex = 23, Parent = row })
		list(buttons, 6, true)
		if not current then
			local diff = button("Voir les écarts", nil, { ZIndex = 24, Parent = buttons })
			diff.MouseButton1Click:Connect(function()
				local r = call({ action = "comparer", version = v.version })
				if not r.ok then
					showErrors(r)
					return
				end
				diff.Text = string.format("%d écart(s) avec la version en jeu", #r.changes)
				for _, change in r.changes do
					label({
						Text = "  " .. changeText(change),
						TextSize = 13,
						TextColor3 = C.muted,
						TextWrapped = true,
						TextTruncate = Enum.TextTruncate.None,
						AutomaticSize = Enum.AutomaticSize.Y,
						ZIndex = 23,
						Parent = row,
					})
				end
			end)
			if state.perms.publier then
				local back = button("Revenir à cette version", C.danger, { ZIndex = 24, Parent = buttons })
				local armed = false
				back.MouseButton1Click:Connect(function()
					if not armed then
						armed = true
						back.Text = string.format("Confirmer le retour à v%d ?", v.version)
						return
					end
					local r = call({ action = "revenir", version = v.version })
					if r.ok then
						closeModal()
						toast(string.format("Retour fait : v%d publiée (%d champ(s)).", r.version, r.changes), C.ok)
					else
						showErrors(r)
					end
					refresh()
				end)
			end
		end
	end
	for _, v in result.versions do
		versionRow(v)
	end
	versionRow({ version = 0, message = "État d'origine : les valeurs écrites dans le code.", at = 0 })
end

local function openJournal(page: number?)
	openModal("Journal")
	local result = call({ action = "journal", page = page })
	if not result.ok then
		showErrors(result)
		return
	end
	if #result.entries == 0 then
		modalText("Le journal est vide.", C.muted)
	end
	for i, e in result.entries do
		local who = nameOf(e.by)
		local text = string.format("%s · %s · %s", when(e.at), who, e.action or "")
		if e.target then
			text ..= " · " .. e.target
		end
		if e.before or e.after then
			text ..= string.format(" : %s → %s", e.before or "", e.after or "")
		end
		if e.version then
			text ..= " · v" .. e.version
		end
		if e.reason then
			text ..= "  « " .. e.reason .. " »"
		end
		modalText(text, nil, i)
	end
	local lastPage = (page or result.head) - 2
	if lastPage >= 1 then
		local more = button("Plus ancien", nil, { ZIndex = 23, LayoutOrder = 10000, Parent = modalBody })
		more.MouseButton1Click:Connect(function()
			openJournal(lastPage)
		end)
	end
end

local function openRoles()
	openModal("Rôles")
	local result = call({ action = "roles" })
	if not result.ok then
		showErrors(result)
		return
	end
	modalText(
		"Propriétaire : tout. Concepteur : modifie le brouillon. Artiste : modèles et textures (bientôt). "
			.. "Modérateur : joueurs et sanctions (bientôt). Testeur : entre et regarde, sans rien modifier.",
		C.muted,
		0
	)
	local order = 0
	for userId, entry in result.roles do
		order += 1
		local row = make("Frame", {
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundColor3 = C.panel2,
			ZIndex = 22,
			LayoutOrder = order,
			Parent = modalBody,
		}, { corner(6), pad(4) })
		label({
			Text = string.format(
				"%s (%s) · %s · depuis le %s",
				nameOf(tonumber(userId)),
				userId,
				entry.role,
				when(entry.at)
			),
			Size = UDim2.new(1, -110, 1, 0),
			Position = UDim2.new(0, 6, 0, 0),
			ZIndex = 23,
			Parent = row,
		})
		local remove = button("Retirer", C.danger, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			ZIndex = 24,
			Parent = row,
		})
		remove.MouseButton1Click:Connect(function()
			local r = call({ action = "role", userId = tonumber(userId), role = nil })
			if not r.ok then
				showErrors(r)
			end
			openRoles()
		end)
	end
	order += 1
	modalText("Ajouter une personne : pseudo Roblox ou identifiant.", C.muted, order)
	order += 1
	local form = make("Frame", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		ZIndex = 22,
		LayoutOrder = order,
		Parent = modalBody,
	})
	list(form, 6, true)
	local who = make("TextBox", {
		PlaceholderText = "Pseudo ou identifiant",
		Text = "",
		ClearTextOnFocus = false,
		Font = FONT,
		TextSize = 14,
		TextColor3 = C.text,
		PlaceholderColor3 = C.muted,
		BackgroundColor3 = C.field,
		Size = UDim2.new(0, 260, 0, 30),
		ZIndex = 23,
		Parent = form,
	}, { corner(6), pad(6) })
	local choices = { "Testeur", "Concepteur", "Artiste", "Moderateur" }
	local chosen = 1
	local roleButton = button("Rôle : Testeur", nil, { ZIndex = 23, Parent = form })
	roleButton.MouseButton1Click:Connect(function()
		chosen = chosen % #choices + 1
		roleButton.Text = "Rôle : " .. choices[chosen]
	end)
	local add = button("Ajouter", C.accent, { ZIndex = 23, Parent = form })
	add.MouseButton1Click:Connect(function()
		local id = tonumber(who.Text)
		if not id then
			local ok, found = pcall(function()
				return Players:GetUserIdFromNameAsync(who.Text)
			end)
			id = if ok then found else nil
		end
		if not id then
			toast("Joueur introuvable : " .. who.Text, C.danger)
			return
		end
		local r = call({ action = "role", userId = id, role = choices[chosen] })
		if not r.ok then
			showErrors(r)
		end
		openRoles()
	end)
end

local function confirmDiscard()
	openModal("Annuler le brouillon")
	modalText(
		string.format(
			"Les %d changement(s) non publiés seront perdus et les fiches reviendront à la version en jeu (v%d).",
			#state.pending,
			state.published.version
		),
		C.text,
		1
	)
	confirmButton("Annuler le brouillon", C.danger, "Confirmer : tout annuler ?", function()
		local r = call({ action = "annulerBrouillon" })
		if r.ok then
			closeModal()
			toast("Brouillon annulé.", C.ok)
		else
			showErrors(r)
		end
		refresh()
	end, 2)
end

windows.publish = openPublish
windows.versions = openVersions
windows.journal = function()
	openJournal(nil)
end
windows.roles = openRoles
windows.discard = confirmDiscard

----------------------------------------------------------------------
-- Démarrage : première fiche sélectionnée, état relu toutes les 15 s
-- (pour voir les changements des autres admins).
----------------------------------------------------------------------
local firstWeapon = nil
for id in defaults.Weapon do
	if not firstWeapon or ficheName("Weapon", id) < ficheName("Weapon", firstWeapon) then
		firstWeapon = id
	end
end
state.selected = firstWeapon and { type = "Weapon", id = firstWeapon }
refresh()
task.spawn(function()
	while true do
		task.wait(15)
		if not overlay.Visible and not UserInputService:GetFocusedTextBox() then
			refresh()
		end
	end
end)
