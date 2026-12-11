--[[
	LocalCharacter : suit le personnage du joueur local (classe, équipe, état).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Signal = require(Shared.Signal)

local player = Players.LocalPlayer

local LocalCharacter = {}
LocalCharacter.character = nil :: Model?
LocalCharacter.humanoid = nil :: Humanoid?
LocalCharacter.root = nil :: BasePart?
LocalCharacter.Changed = Signal.new() -- nouveau personnage ou nouvelle classe

function LocalCharacter.alive(): boolean
	local character = LocalCharacter.character
	local humanoid = LocalCharacter.humanoid
	return character ~= nil
		and humanoid ~= nil
		and character.Parent ~= nil
		and humanoid.Health > 0
		and character:GetAttribute("Alive") ~= false
end

function LocalCharacter.className(): string
	local character = LocalCharacter.character
	local className = character and character:GetAttribute("Class") or player:GetAttribute("Class")
	if typeof(className) == "string" and Config.Classes[className] then
		return className
	end
	return Config.DefaultClass
end

function LocalCharacter.class()
	return Config.Classes[LocalCharacter.className()]
end

function LocalCharacter.team(): string?
	local character = LocalCharacter.character
	local team = character and character:GetAttribute("Team")
	return if typeof(team) == "string" then team else nil
end

local function onCharacter(character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid?
	local root = character:WaitForChild("HumanoidRootPart", 10) :: BasePart?
	if not humanoid or not root or player.Character ~= character then
		return
	end
	LocalCharacter.character = character
	LocalCharacter.humanoid = humanoid
	LocalCharacter.root = root
	LocalCharacter.Changed:Fire()
	character:GetAttributeChangedSignal("Class"):Connect(function()
		LocalCharacter.Changed:Fire()
	end)
	character:GetAttributeChangedSignal("Team"):Connect(function()
		LocalCharacter.Changed:Fire()
	end)
end

function LocalCharacter.init()
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then
		task.spawn(onCharacter, player.Character)
	end
end

return LocalCharacter
