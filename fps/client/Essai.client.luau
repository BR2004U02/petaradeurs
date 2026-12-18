--[[
	Lieu d'essai XSF, côté client : menu admin des armes (F7), deux capacités
	d'essai (E : Ruade, H : Bouclier-barrique) et un petit aide-mémoire.
	Le reste (arme, bras, visée, tir, rechargement, HUD) est géré par XSF.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local MenuAdminXSF = require(script.Parent.Parent:WaitForChild("MenuAdminXSF"))

local joueur = Players.LocalPlayer
local capacite = ReplicatedStorage:WaitForChild("EssaiCapacite") :: RemoteFunction

task.spawn(MenuAdminXSF.init)

-- Aide-mémoire en haut à gauche.
local gui = Instance.new("ScreenGui")
gui.Name = "AideEssai"
gui.ResetOnSpawn = false
local aide = Instance.new("TextLabel")
aide.BackgroundTransparency = 0.4
aide.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
aide.TextColor3 = Color3.new(1, 1, 1)
aide.Font = Enum.Font.FredokaOne
aide.TextSize = 14
aide.TextXAlignment = Enum.TextXAlignment.Left
aide.TextYAlignment = Enum.TextYAlignment.Top
aide.Position = UDim2.fromOffset(12, 100)
aide.Size = UDim2.fromOffset(300, 150)
aide.Text = table.concat({
	" Lieu d'essai XSF",
	" 1-5 : armes · clic gauche : tir · clic droit : visée",
	" R : recharger · Maj : sprint · C : s'accroupir / glisser",
	" Espace face à un muret : l'escalader · I ou J : inspecter",
	" E : Ruade · H : Bouclier-barrique",
	" F7 : menu admin des armes XSF · Alt : libérer la souris",
}, "\n")
aide.Parent = gui
gui.Parent = joueur:WaitForChild("PlayerGui")

local function ruade()
	local personnage = joueur.Character
	local racine = personnage and personnage:FindFirstChild("HumanoidRootPart")
	if not racine or not racine:IsA("BasePart") then
		return
	end
	if not capacite:InvokeServer("Ruade") then
		return
	end
	local def = Config.Abilities.Ruade
	local devant = racine.CFrame.LookVector * Vector3.new(1, 0, 1)
	devant = if devant.Magnitude > 0.1 then devant.Unit else Vector3.new(0, 0, -1)
	racine.AssemblyLinearVelocity = devant * (def.Distance / def.Duration) + Vector3.new(0, def.Lift, 0)
end

UserInputService.InputBegan:Connect(function(entree, traite)
	if traite or MenuAdminXSF.ouvert() then
		return
	end
	if entree.KeyCode == Enum.KeyCode.E then
		ruade()
	elseif entree.KeyCode == Enum.KeyCode.H then
		capacite:InvokeServer("Barrique")
	end
end)
