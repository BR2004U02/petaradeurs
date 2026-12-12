--[[
	Translator : affiche le jeu en anglais pour les joueurs qui ne sont pas francophones.

	Chaque TextLabel / TextButton de l'interface (PlayerGui) et des panneaux de la
	carte (workspace) est suivi : quand le jeu y écrit un texte français, on le
	remplace par sa traduction (module Lang). Le texte d'origine est gardé pour
	pouvoir revenir au français si le joueur change de langue dans Réglages.
	Les champs de saisie (TextBox) ne sont pas touchés, seul leur texte d'aide l'est.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Lang = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Lang"))

local Translator = {}

-- Texte source (français) et dernier texte posé par nous, par objet.
local sources: { [Instance]: string } = setmetatable({}, { __mode = "k" }) :: any
local shown: { [Instance]: string } = setmetatable({}, { __mode = "k" }) :: any
local placeholders: { [Instance]: string } = setmetatable({}, { __mode = "k" }) :: any

local function render(obj: TextLabel | TextButton)
	local source = sources[obj]
	if not source then
		return
	end
	local wanted = Lang.t(source)
	if obj.Text ~= wanted then
		shown[obj] = wanted
		obj.Text = wanted
	end
end

local function onText(obj: TextLabel | TextButton)
	local text = obj.Text
	if shown[obj] == text then
		return -- c'est notre propre traduction
	end
	sources[obj] = text
	shown[obj] = nil
	if Lang.current() == "en" then
		render(obj)
	end
end

local function watch(obj: Instance)
	if obj:IsA("TextLabel") or obj:IsA("TextButton") then
		local o = obj :: TextLabel
		o.AutoLocalize = false -- notre traduction remplace celle de Roblox
		o:GetPropertyChangedSignal("Text"):Connect(function()
			onText(o)
		end)
		onText(o)
	elseif obj:IsA("TextBox") then
		local box = obj :: TextBox
		box.AutoLocalize = false
		placeholders[box] = box.PlaceholderText
		if Lang.current() == "en" then
			box.PlaceholderText = Lang.translate(box.PlaceholderText)
		end
	end
end

-- Repasse sur tous les textes suivis (changement de langue).
function Translator.refresh()
	for obj in sources do
		if obj.Parent then
			render(obj :: any)
		end
	end
	for box, text in placeholders do
		if box.Parent then
			(box :: TextBox).PlaceholderText = Lang.t(text)
		end
	end
end

function Translator.setChoice(choice: string?)
	local before = Lang.current()
	Lang.choice = if choice == "fr" or choice == "en" then choice else "auto"
	if Lang.current() ~= before then
		Translator.refresh()
	end
end

function Translator.init()
	local player = Players.LocalPlayer
	Lang.localeId = player.LocaleId
	local gui = player:WaitForChild("PlayerGui")
	for _, root in { gui, workspace } do
		root.DescendantAdded:Connect(watch)
		for _, obj in root:GetDescendants() do
			watch(obj)
		end
	end
	player:GetPropertyChangedSignal("LocaleId"):Connect(function()
		local before = Lang.current()
		Lang.localeId = player.LocaleId
		if Lang.current() ~= before then
			Translator.refresh()
		end
	end)
end

return Translator
