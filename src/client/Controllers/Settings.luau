--[[
	Settings : applique les réglages du joueur (onglet Réglages du menu).
	- Sensibilité de la souris (UserInputService.MouseDeltaSensitivity).
	- Mode économie : moins de particules, pas d'ombres, pas de contours (design doc,
	  « mode qualité bas » pour les petits téléphones).
	- Mode daltonien : la Fanfare Rouge passe en orange, chez ce joueur seulement.
	- Volume des effets sonores.
	- Langue : automatique (langue du compte Roblox), français ou anglais.
	- Commandes : touches changées par le joueur (registre Shared.Controls).
	Les valeurs sont gardées dans la sauvegarde (action Meta « SaveSettings »).
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Sound = require(Shared.Sound)

local Controllers = script.Parent
local Effects = require(Controllers.Effects)
local Translator = require(Controllers.Translator)
local Hud = require(Controllers.Hud)
local Input = require(Controllers.Input)

local Settings = {}

export type Values = {
	sens: number,
	low: boolean,
	colorblind: boolean,
	volume: number,
	lang: string?,
	binds: { [string]: { [string]: string } }?, -- seulement les touches changées
}

Settings.values = { sens = 1, low = false, colorblind = false, volume = 1, lang = "auto", binds = {} } :: Values

local RED = Config.Teams.Rouge.Color
local ORANGE = Color3.fromRGB(255, 150, 20)
local baseShadows = Lighting.GlobalShadows

local function close(a: Color3, b: Color3): boolean
	return math.abs(a.R - b.R) + math.abs(a.G - b.G) + math.abs(a.B - b.B) < 0.03
end

-- Recolore (ou remet) les couleurs d'équipe rouges d'un personnage, localement.
local function recolor(model: Instance)
	if model:GetAttribute("DressTeam") ~= "Rouge" then
		return
	end
	local on = Settings.values.colorblind
	local swap = on or model:GetAttribute("Daltonien") == true -- on ne remet en rouge que ce qu'on a changé
	model:SetAttribute("Daltonien", if on then true else nil)
	local from = if on then RED else ORANGE
	local to = if on then ORANGE else RED
	for _, child in model:GetDescendants() do
		if swap and child:IsA("BasePart") and close(child.Color, from) then
			child.Color = to
		elseif child:IsA("Highlight") and child.Name == "TeamOutline" then
			child.OutlineColor = to
			child.Enabled = not Settings.values.low
		end
	end
end

local function applyToAll()
	for _, model in CollectionService:GetTagged("Combatant") do
		recolor(model)
		if model:GetAttribute("DressTeam") ~= "Rouge" then
			local outline = model:FindFirstChild("TeamOutline")
			if outline and outline:IsA("Highlight") then
				outline.Enabled = not Settings.values.low
			end
		end
	end
end

-- Mode économie posé automatiquement quand l'appareil rame (jusqu'à ce que le joueur
-- touche lui-même aux réglages).
Settings.autoLow = false

function Settings.apply(values: Values, fromUser: boolean?)
	if fromUser then
		Settings.autoLow = false
	elseif Settings.autoLow and not values.low then
		values = table.clone(values)
		values.low = true
	end
	Settings.values = values
	UserInputService.MouseDeltaSensitivity = values.sens
	Sound.masterVolume = values.volume
	Effects.setLowQuality(values.low)
	Lighting.GlobalShadows = baseShadows and not values.low
	-- Couleur de la Fanfare Rouge dans l'interface (scores, zones, traçantes)
	Config.Teams.Rouge.Color = if values.colorblind then ORANGE else RED
	applyToAll()
	Translator.setChoice(values.lang)
	Input.setBinds(values.binds)
end

-- Mesure les images par seconde une fois en jeu ; sous le seuil, mode économie.
local function watchPerformance()
	local P = Config.Performance
	local player = Players.LocalPlayer
	while not player.Character do
		task.wait(1)
	end
	task.wait(P.WarmupSeconds)
	if Settings.values.low then
		return
	end
	local frames = 0
	local connection = RunService.RenderStepped:Connect(function()
		frames += 1
	end)
	local started = os.clock()
	task.wait(P.SampleSeconds)
	connection:Disconnect()
	local fps = frames / (os.clock() - started)
	if fps < P.AutoLowFps and not Settings.values.low then
		Settings.autoLow = true
		Settings.apply(Settings.values)
		Hud.notify("Mode économie activé : ton appareil rame un peu (Réglages pour le couper)")
	end
end

function Settings.init()
	task.spawn(watchPerformance)
	-- Les personnages sont habillés par le serveur un peu après leur apparition :
	-- on repasse dessus quand leur équipe ou leur tenue change.
	local function watch(model: Instance)
		model:GetAttributeChangedSignal("DressTeam"):Connect(function()
			task.defer(recolor, model)
		end)
		model.DescendantAdded:Connect(function(child)
			if child.Name == "TeamOutline" then
				task.defer(recolor, model)
				if child:IsA("Highlight") and model:GetAttribute("DressTeam") ~= "Rouge" then
					child.Enabled = not Settings.values.low
				end
			end
		end)
		task.defer(recolor, model)
	end
	CollectionService:GetInstanceAddedSignal("Combatant"):Connect(watch)
	for _, model in CollectionService:GetTagged("Combatant") do
		watch(model)
	end
end

return Settings
