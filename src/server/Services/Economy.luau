--[[
	Economy : remise des récompenses (Pièces, Sardines, objets, XP de classe)
	et passe de combat (XP de passe, paliers, récompenses automatiques).
	Tout passe par ici pour que les monnaies restent cohérentes et sauvegardées.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Catalog = require(Shared.Catalog)
local Season = require(Shared.Season)
local Clock = require(Shared.Clock)
local DataService = require(script.Parent.DataService)
local ProgressionService = require(script.Parent.ProgressionService)
local Analytics = require(script.Parent.Analytics)

local Economy = {}

-- Branché par MetaService : renvoie le profil au client après un changement.
Economy.onChanged = function(_player: Player) end

local notifyRemote = Net.get("Notify")

function Economy.notify(player: Player, text: string)
	notifyRemote:FireClient(player, text)
end

-- Remet à zéro le passe si la saison a changé.
function Economy.ensureSeason(data: any)
	if data.pass.season ~= Config.Season.Id then
		data.pass = { season = Config.Season.Id, xp = 0, premium = false, free = 0, prem = 0 }
	end
end

-- Statistiques : ce qui est entré dans les deux monnaies depuis (coins, sardines).
local function logGain(player: Player, data: any, coins: number, sardines: number, transaction: string, sku: string?)
	Analytics.economy(player, "Source", "Pieces", data.coins - coins, data.coins, transaction, sku)
	Analytics.economy(player, "Source", "Sardines", data.sardines - sardines, data.sardines, transaction, sku)
end
Economy.logGain = logGain

-- Applique une récompense aux données (sans sauvegarder). Un objet déjà possédé
-- est remplacé par des Pièces selon sa rareté, pour ne jamais rien perdre.
local function apply(player: Player, data: any, reward: { [string]: any }, notes: { string })
	if reward.coins then
		data.coins += reward.coins
	end
	if reward.sardines then
		data.sardines += reward.sardines
	end
	if reward.item then
		local item = Catalog.get(reward.item)
		if item then
			if data.owned[item.Id] then
				local refund = 100 * Catalog.rarityRank(item)
				data.coins += refund
				table.insert(notes, item.Name .. " déjà possédé : +" .. refund .. " 💰")
			else
				data.owned[item.Id] = true
			end
		end
	end
	if reward.classXp then
		local class = reward.class or player:GetAttribute("Class")
		if typeof(class) == "string" and Config.Classes[class] then
			data.classXp[class] = (data.classXp[class] or 0) + reward.classXp
		end
	end
end

-- Donne une récompense, avec un message optionnel. Retourne false si les données ne sont pas chargées.
-- transaction (statistiques) : "Gameplay" par défaut, "TimedReward", "Onboarding"…
function Economy.grant(player: Player, reward: { [string]: any }, message: string?, transaction: string?): boolean
	local data = DataService.get(player)
	if not data then
		return false
	end
	local notes = {}
	local coins, sardines = data.coins, data.sardines
	DataService.update(player, function(d)
		apply(player, d, reward, notes)
	end)
	logGain(player, data, coins, sardines, transaction or "Gameplay", reward.item)
	if reward.passXp then
		Economy.addPassXp(player, reward.passXp)
	end
	if message then
		Economy.notify(player, message .. " : " .. Catalog.describe(reward))
	end
	for _, note in notes do
		Economy.notify(player, note)
	end
	ProgressionService.publish(player)
	Economy.onChanged(player)
	return true
end

-- Donne toutes les récompenses de passe pas encore reçues jusqu'au palier atteint.
function Economy.claimPass(player: Player)
	local data = DataService.get(player)
	if not data then
		return
	end
	Economy.ensureSeason(data)
	local tier = Season.tierFromXp(data.pass.xp)
	local notes = {}
	local gained = {}
	local coins, sardines = data.coins, data.sardines
	DataService.update(player, function(d)
		while d.pass.free < tier do
			d.pass.free += 1
			local reward = Season.reward(d.pass.free, "free")
			if reward then
				apply(player, d, reward, notes)
				table.insert(gained, Catalog.describe(reward))
			end
		end
		if d.pass.premium then
			while d.pass.prem < tier do
				d.pass.prem += 1
				local reward = Season.reward(d.pass.prem, "premium")
				if reward then
					apply(player, d, reward, notes)
					table.insert(gained, Catalog.describe(reward))
				end
			end
		end
	end)
	logGain(player, data, coins, sardines, "Gameplay", "Passe")
	if #gained > 0 then
		Economy.notify(player, "Passe : " .. table.concat(gained, " · "))
	end
	for _, note in notes do
		Economy.notify(player, note)
	end
	ProgressionService.publish(player)
	Economy.onChanged(player)
end

-- Ajoute de l'XP de passe (pendant la saison seulement) et remet les paliers atteints.
function Economy.addPassXp(player: Player, amount: number)
	local data = DataService.get(player)
	if not data or amount <= 0 or not Clock.seasonActive() then
		return
	end
	Economy.ensureSeason(data)
	local before = Season.tierFromXp(data.pass.xp)
	DataService.update(player, function(d)
		d.pass.xp += amount
	end)
	local after = Season.tierFromXp(data.pass.xp)
	if after > before then
		Economy.notify(player, "Palier " .. after .. " du passe atteint !")
		Economy.claimPass(player)
	else
		Economy.onChanged(player)
	end
end

-- Dépense des monnaies si le joueur en a assez.
function Economy.spend(player: Player, coins: number, sardines: number, sku: string?): boolean
	local data = DataService.get(player)
	if not data or data.coins < coins or data.sardines < sardines then
		return false
	end
	DataService.update(player, function(d)
		d.coins -= coins
		d.sardines -= sardines
	end)
	Analytics.economy(player, "Sink", "Pieces", coins, data.coins, "Shop", sku)
	Analytics.economy(player, "Sink", "Sardines", sardines, data.sardines, "Shop", sku)
	ProgressionService.publish(player)
	return true
end

return Economy
