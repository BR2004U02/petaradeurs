--[[
	Clock : jours, semaines et saison, en temps UTC du serveur.
	Le serveur utilise os.time(), le client l'heure du serveur
	(workspace:GetServerTimeNow) pour que les comptes à rebours collent.
]]

local RunService = game:GetService("RunService")

local Config = require(script.Parent.Config)

local Clock = {}

local DAY = 86400
local WEEK = 7 * DAY

function Clock.now(): number
	if RunService:IsServer() then
		return os.time()
	end
	return workspace:GetServerTimeNow()
end

-- Numéro du jour UTC (change à minuit UTC).
function Clock.day(t: number?): number
	return math.floor((t or Clock.now()) / DAY)
end

-- Numéro de la semaine, qui commence le lundi à minuit UTC (le 1er janvier 1970 était un jeudi).
function Clock.week(t: number?): number
	return math.floor((Clock.day(t) + 3) / 7)
end

function Clock.secondsToNextDay(t: number?): number
	local now = t or Clock.now()
	return (Clock.day(now) + 1) * DAY - now
end

function Clock.secondsToNextWeek(t: number?): number
	local now = t or Clock.now()
	return (Clock.week(now) + 1) * WEEK - 3 * DAY - now
end

function Clock.seasonEnd(): number
	return Config.Season.StartUnix + Config.Season.Weeks * WEEK
end

function Clock.seasonActive(t: number?): boolean
	local now = t or Clock.now()
	return now >= Config.Season.StartUnix and now < Clock.seasonEnd()
end

-- « 3 j 04 h », « 05:12:33 »
function Clock.format(seconds: number): string
	seconds = math.max(0, math.floor(seconds))
	if seconds >= DAY then
		return string.format("%d j %02d h", seconds // DAY, (seconds % DAY) // 3600)
	end
	return string.format("%02d:%02d:%02d", seconds // 3600, (seconds % 3600) // 60, seconds % 60)
end

return Clock
