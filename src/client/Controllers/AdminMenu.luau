--[[
	AdminMenu : petit menu admin, Studio seulement (F5, action « Admin » de Controls).
	Bascule entre le profil « nouveau joueur » (sauvegardé à part) et le profil
	« tout débloqué », ou remet le profil nouveau joueur à zéro.
	Le serveur refuse hors Studio (DataService.switchStudioProfile).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Net = require(ReplicatedStorage:WaitForChild("Shared").Net)
local Hud = require(script.Parent.Hud)

local AdminMenu = {}

local player = Players.LocalPlayer
local ui = Hud.ui
local panel: Frame? = nil
local status: TextLabel? = nil
local busy = false

local NAMES = {
	Nouveau = "Nouveau joueur",
	Complet = "Tout débloqué",
}

local function refresh()
	if not status then
		return
	end
	local current = player:GetAttribute("ProfilChoisi")
	if player:GetAttribute("StudioTestProfile") then
		current = "Complet"
	elseif player:GetAttribute("StudioNewPlayer") then
		current = "Nouveau"
	end
	local saved = player:GetAttribute("DataInMemory") ~= true
	status.Text = "Profil : "
		.. (NAMES[current :: any] or "?")
		.. (if current == "Nouveau" and not saved then " (non sauvegardé)" else "")
end

local function ask(mode: string)
	if busy then
		return
	end
	busy = true
	task.spawn(function()
		local ok, success, message = pcall(function()
			return Net.get("Meta"):InvokeServer("StudioProfile", mode)
		end)
		busy = false
		if status then
			status.Text = if ok and message then message else "Erreur"
		end
		task.delay(1.5, refresh)
		local _ = success
	end)
end

function AdminMenu.toggle()
	if panel then
		panel.Visible = not panel.Visible
		refresh()
	end
end

function AdminMenu.init()
	if not RunService:IsStudio() then
		return
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "PetaradeursAdmin"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 20
	gui.Parent = player:WaitForChild("PlayerGui")
	local frame = ui.frame(gui, {
		Name = "MenuAdmin",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, 80),
		Size = UDim2.fromOffset(250, 190),
		BackgroundTransparency = 0.15,
		Visible = false,
	})
	ui.corner(frame, 12)
	panel = frame
	ui.text(frame, {
		Position = UDim2.fromOffset(10, 6),
		Size = UDim2.new(1, -20, 0, 24),
		Text = "Admin (Studio) · F5",
	})
	status = ui.text(frame, {
		Position = UDim2.fromOffset(10, 30),
		Size = UDim2.new(1, -20, 0, 20),
		Text = "",
	})
	local buttons = {
		{ "Nouveau joueur", "Nouveau", Color3.fromRGB(120, 220, 110) },
		{ "Tout débloqué", "Complet", Color3.fromRGB(255, 214, 40) },
		{ "Nouveau joueur à zéro", "NouveauZero", Color3.fromRGB(255, 150, 130) },
	}
	for i, spec in buttons do
		ui.button(frame, spec[1], spec[3], {
			Position = UDim2.fromOffset(10, 56 + (i - 1) * 44),
			Size = UDim2.new(1, -20, 0, 38),
		}, function()
			ask(spec[2])
		end)
	end
	for _, name in { "ProfilChoisi", "StudioTestProfile", "StudioNewPlayer", "DataInMemory" } do
		player:GetAttributeChangedSignal(name):Connect(refresh)
	end
	refresh()
end

return AdminMenu
