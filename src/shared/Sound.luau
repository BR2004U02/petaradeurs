--[[
	Lecture de sons simple, avec une limite de sons simultanés (budget perf : 16).
]]

local SoundService = game:GetService("SoundService")
local Config = require(script.Parent.Config)

local Sound = {}

Sound.masterVolume = 1 -- onglet Réglages (côté client)

local MAX_SIMULTANEOUS = 16
local playing = 0

function Sound.play(name: string, parent: Instance?, pitchJitter: number?, pitchScale: number?)
	local def = Config.Sounds[name]
	if not def or def.Id == "" or playing >= MAX_SIMULTANEOUS or Sound.masterVolume <= 0 then
		return
	end
	local sound = Instance.new("Sound")
	sound.SoundId = def.Id
	sound.Volume = def.Volume * Sound.masterVolume
	local jitter = pitchJitter or 0
	sound.PlaybackSpeed = def.Pitch * (pitchScale or 1) * (1 + (math.random() * 2 - 1) * jitter)
	sound.RollOffMaxDistance = 250
	sound.Parent = parent or SoundService
	playing += 1
	sound.Ended:Once(function()
		playing -= 1
		sound:Destroy()
	end)
	sound:Play()
	task.delay(4, function()
		if sound.Parent then
			playing -= 1
			sound:Destroy()
		end
	end)
end

return Sound
