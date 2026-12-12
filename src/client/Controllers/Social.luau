--[[
	Social (client) : messages rapides et ping sur la carte.
	- T (ou le bouton 💬 du bandeau) ouvre la liste des 6 messages ; 1 à 6 en choisit un.
	- G marque l'endroit visé ; l'équipe voit un « ! » quelques secondes.
	Les messages arrivent dans la fenêtre de discussion Roblox (message système).
]]

local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Lang = require(Shared.Lang)
local Net = require(Shared.Net)
local Sound = require(Shared.Sound)

local Controllers = script.Parent
local Hud = require(Controllers.Hud)
local Effects = require(Controllers.Effects)

local Social = {}

local player = Players.LocalPlayer
local ui = Hud.ui
local S = Config.Social
local YELLOW = Color3.fromRGB(255, 214, 40)

local remotes = {
	QuickChat = Net.get("QuickChat"),
	QuickChatFx = Net.get("QuickChatFx"),
	Ping = Net.get("Ping"),
	PingFx = Net.get("PingFx"),
}

local panel: Frame

local function colorOf(team: string): Color3
	local def = Config.Teams[team]
	return if def then def.Color else Color3.fromRGB(255, 170, 60)
end

local function hex(c: Color3): string
	return string.format(
		"#%02X%02X%02X",
		math.floor(c.R * 255 + 0.5),
		math.floor(c.G * 255 + 0.5),
		math.floor(c.B * 255 + 0.5)
	)
end

local function escape(s: string): string
	return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local function chatLine(text: string)
	text = Lang.t(text) -- le chat Roblox n'est pas suivi par le Translator
	local ok = pcall(function()
		local channels = TextChatService:FindFirstChild("TextChannels")
		local general = channels and channels:FindFirstChild("RBXGeneral")
		if not general then
			error("pas de canal")
		end
		(general :: TextChannel):DisplaySystemMessage(text)
	end)
	if not ok then
		Hud.notify((text:gsub("<[^>]+>", "")))
	end
end

function Social.isOpen(): boolean
	return panel ~= nil and panel.Visible
end

function Social.toggle(force: boolean?)
	panel.Visible = if force ~= nil then force else not panel.Visible
end

function Social.say(index: number)
	if S.QuickChat[index] then
		remotes.QuickChat:FireServer(index)
	end
	Social.toggle(false)
end

-- Ping : l'endroit visé au centre de l'écran.
function Social.ping()
	local camera = workspace.CurrentCamera
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character or workspace.Terrain, camera, Effects.folder }
	local result = workspace:Raycast(camera.CFrame.Position, camera.CFrame.LookVector * S.PingMaxDistance, params)
	if result then
		remotes.Ping:FireServer(result.Position)
	end
end

local function showPing(position: Vector3, name: string, team: string)
	local anchor = Instance.new("Part")
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one
	anchor.Position = position + Vector3.new(0, 3, 0)
	anchor.Parent = Effects.folder
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(90, 70)
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	gui.Adornee = anchor
	gui.Parent = anchor
	ui.text(gui, { Size = UDim2.fromScale(1, 0.65), Text = "❗", TextColor3 = YELLOW })
	ui.text(gui, {
		Position = UDim2.fromScale(0, 0.65),
		Size = UDim2.fromScale(1, 0.35),
		Text = name,
		TextColor3 = colorOf(team),
	})
	Sound.play("Hit", nil, 0)
	Debris:AddItem(anchor, S.PingDuration)
end

function Social.init()
	local gui = Instance.new("ScreenGui")
	gui.Name = "PetaradeursSocial"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 6
	gui.Parent = player:WaitForChild("PlayerGui")

	panel = ui.frame(gui, {
		Name = "MessagesRapides",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16, 0.5, 0),
		Size = UDim2.fromOffset(230, 8 + #S.QuickChat * 40),
		BackgroundTransparency = 0.3,
		Visible = false,
	})
	ui.corner(panel, 12)
	for i, text in S.QuickChat do
		ui.button(panel, i .. ". " .. text, Color3.new(1, 1, 1), {
			Position = UDim2.fromOffset(6, 4 + (i - 1) * 40),
			Size = UDim2.new(1, -12, 0, 36),
			TextXAlignment = Enum.TextXAlignment.Left,
		}, function()
			Social.say(i)
		end)
	end

	remotes.QuickChatFx.OnClientEvent:Connect(function(name: string, index: number, team: string)
		local text = S.QuickChat[index]
		if text then
			chatLine(string.format('<font color="%s">%s</font> : %s', hex(colorOf(team)), escape(name), text))
		end
	end)
	remotes.PingFx.OnClientEvent:Connect(showPing)
end

return Social
