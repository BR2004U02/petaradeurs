--[[
	ContentSync : pose sur la copie client de Config les réglages publiés depuis
	l'Atelier (envoyés par ContentService dans ReplicatedStorage.ContenuActif),
	pour que l'affichage (cadence, recharge, zoom…) suive le serveur.
]]

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Content = require(Shared.Content)

local ContentSync = {}
ContentSync.version = 0

local defaults = nil :: any

local function apply(holder: StringValue)
	local ok, data = pcall(function()
		return HttpService:JSONDecode(holder.Value)
	end)
	if not ok or type(data) ~= "table" then
		return
	end
	local clean = Content.sanitize(data.overrides, defaults)
	Content.apply(Config, defaults, clean)
	ContentSync.version = data.version or 0
end

function ContentSync.init()
	defaults = Content.capture(Config)
	local holder = ReplicatedStorage:WaitForChild("ContenuActif", 10) :: StringValue?
	if not holder then
		return -- serveur sans banque de contenu : valeurs du code
	end
	apply(holder)
	holder:GetPropertyChangedSignal("Value"):Connect(function()
		apply(holder)
	end)
end

return ContentSync
