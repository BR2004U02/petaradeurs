--[[
	Cursor : le curseur de la souris n'apparaît que quand on en a besoin.
	En jeu (vue à la première personne), la croix de visée du HUD suffit : la
	flèche de Windows reste cachée. Dès qu'un bouton « Modal » est visible (menu,
	choix de classe, résultats…), Roblox libère la souris et on montre la flèche.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Cursor = {}

local CHECK_EVERY = 0.1 -- secondes

local playerGui: PlayerGui? = nil
local modals: { [GuiButton]: boolean } = {}

local function track(instance: Instance)
	if instance:IsA("GuiButton") then
		modals[instance] = true
	end
end

-- Un objet d'interface est-il vraiment affiché (lui, ses parents et son ScreenGui) ?
local function shown(gui: GuiObject): boolean
	local node: Instance? = gui
	while node and node ~= playerGui do
		if node:IsA("GuiObject") then
			if not node.Visible then
				return false
			end
		elseif node:IsA("LayerCollector") then
			return node.Enabled
		end
		node = node.Parent
	end
	return true
end

local function needsCursor(): boolean
	for button in modals do
		if button.Parent == nil then
			modals[button] = nil
		elseif button.Modal and shown(button) then
			return true
		end
	end
	return false
end

function Cursor.init()
	if not UserInputService.MouseEnabled then
		return -- mobile et console : pas de curseur
	end
	local gui = Players.LocalPlayer:WaitForChild("PlayerGui") :: PlayerGui
	playerGui = gui
	for _, d in gui:GetDescendants() do
		track(d)
	end
	gui.DescendantAdded:Connect(track)
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < CHECK_EVERY then
			return
		end
		elapsed = 0
		local want = needsCursor()
		if UserInputService.MouseIconEnabled ~= want then
			UserInputService.MouseIconEnabled = want
		end
	end)
end

return Cursor
