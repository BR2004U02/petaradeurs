--[[
	MissionService : missions du jour (3), de la semaine (3), de classe (1 par
	classe, change chaque lundi) et récompense de connexion sur 7 jours.
	Les missions se valident toutes seules et donnent leur récompense tout de suite.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Missions = require(Shared.Missions)
local Clock = require(Shared.Clock)
local DataService = require(script.Parent.DataService)
local Economy = require(script.Parent.Economy)

local MissionService = {}

local function fresh(ids: { string }): { { id: string, p: number, done: boolean } }
	local list = {}
	for _, id in ids do
		table.insert(list, { id = id, p = 0, done = false })
	end
	return list
end

-- Renouvelle les missions si le jour ou la semaine a changé. Retourne true si quelque chose a changé.
function MissionService.refresh(player: Player): boolean
	local data = DataService.get(player)
	if not data then
		return false
	end
	local day, week = Clock.day(), Clock.week()
	local M = Config.Economy.Missions
	local changed = false
	DataService.update(player, function(d)
		local m = d.missions
		if m.day ~= day then
			m.day = day
			m.daily = fresh(Missions.pick(Missions.DailyPool, M.DailyCount, day * 7 + player.UserId % 100003))
			changed = true
		end
		if m.week ~= week then
			m.week = week
			m.weekly = fresh(Missions.pick(Missions.WeeklyPool, M.WeeklyCount, week * 13 + player.UserId % 100003))
			changed = true
		end
		if m.classWeek ~= week then
			m.classWeek = week
			m.class = {}
			for className in Config.Classes do
				local id = Missions.classMission(className, week)
				if id then
					m.class[className] = { id = id, p = 0, done = false }
				end
			end
			changed = true
		end
	end)
	return changed
end

local function advance(player: Player, entry: any, stat: string, amount: number, kind: string)
	if entry.done then
		return
	end
	local def = Missions.get(entry.id)
	if not def or def.Stat ~= stat then
		return
	end
	entry.p = math.min(def.Target, entry.p + amount)
	if entry.p >= def.Target then
		entry.done = true
		local reward = table.clone(Missions.rewardFor(kind))
		if def.Class then
			reward.class = def.Class
		end
		-- Différé : on ne modifie pas les données pendant qu'on les parcourt.
		task.defer(Economy.grant, player, reward, "Mission accomplie (" .. Missions.text(def) .. ")")
	end
end

-- Fait avancer les missions qui suivent cette statistique.
function MissionService.progress(player: Player, stat: string, amount: number, className: string?)
	if amount <= 0 or not DataService.get(player) then
		return
	end
	MissionService.refresh(player)
	DataService.update(player, function(d)
		local m = d.missions
		for _, entry in m.daily do
			advance(player, entry, stat, amount, "daily")
		end
		for _, entry in m.weekly do
			advance(player, entry, stat, amount, "weekly")
		end
		local classEntry = className and m.class[className]
		if classEntry then
			advance(player, classEntry, stat, amount, "class")
		end
	end)
	Economy.onChanged(player)
end

-- Récompense de connexion : une par jour UTC, 7 récompenses qui tournent.
function MissionService.login(player: Player)
	local data = DataService.get(player)
	if not data then
		return
	end
	local day = Clock.day()
	if data.login.lastDay == day then
		return
	end
	local count = 0
	DataService.update(player, function(d)
		d.login.lastDay = day
		d.login.count += 1
		count = d.login.count
	end)
	local index = ((count - 1) % #Missions.LoginRewards) + 1
	Economy.grant(player, Missions.LoginRewards[index], "Connexion, jour " .. index, "TimedReward")
end

return MissionService
