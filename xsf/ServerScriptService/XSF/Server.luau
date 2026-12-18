--!strict
-- Public server API. Other scripts can require this module:
--   local XSF = require(game.ServerScriptService.XSF.Server)
--   XSF.Give(player, "MP5")
--   XSF.Damaged:Connect(function(victim, attacker, amount, zone, weapon) end)
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local XSFShared = RS:WaitForChild("XSF")
local Net = require(XSFShared.Shared.Net)
local Config = require(XSFShared.Shared.Config)
local LagComp = require(script.Parent.LagComp)
local Damage = require(script.Parent.Damage)
local Downed = require(script.Parent.Downed)
local Weapons = require(script.Parent.Weapons)
require(script.Parent.Relay)
require(script.Parent.SettingsStore)
local Throwables = require(script.Parent.Throwables)
local Pickups = require(script.Parent.Pickups)
local Explosives = require(script.Parent.Explosives)
local Ragdoll = require(script.Parent.Ragdoll)
local Ownership = require(script.Parent.Ownership)
local Guard = require(script.Parent.Guard)
local Pings = require(script.Parent.Pings)
local CharMoves = require(script.Parent.CharMoves)
require(script.Parent.Reports)
local Skins = require(XSFShared.Shared.Skins)
Ownership.onRevoke = Weapons.revalidate

Damage.Downed = Downed

local API = {}
API.Version = require(XSFShared.Version)
API.Config = Config.Game
API.Give = Weapons.give
API.Remove = Weapons.remove
API.SetLoadout = Weapons.setLoadout
API.AddAmmo = Weapons.addAmmo
API.GetEquipped = Weapons.equipped
API.SetAttachments = Weapons.setAttachments
API.Attachments = require(XSFShared.Shared.Attachments).List
-- opts (optional): { from = Vector3, weapon = "AC-130" }. from is where the hit
-- came from (the victim's hit direction marker points there), weapon is the
-- name passed on to XSF.Damaged and XSF.Killed (for kill feeds)
API.Damage = function(hum: Humanoid, amount: number, attacker: Player?, zone: string?, opts: { from: Vector3?, weapon: string? }?)
	local o = if type(opts) == "table" then opts else {}
	return Damage.apply(hum, amount, {
		attacker = attacker, zone = zone,
		from = if typeof(o.from) == "Vector3" then o.from else nil,
		weapon = if type(o.weapon) == "string" then o.weapon else nil,
	})
end

-- reading what a player carries
API.GetInventory = function(plr: Player): { string }
	local s = Weapons.states[plr]
	local out = {}
	if s then for _, sl in ipairs(s.slots) do table.insert(out, sl.name) end end
	return out
end
local function slotOf(plr: Player, weapon: string)
	local s = Weapons.states[plr]
	if not s then return nil end
	for _, sl in ipairs(s.slots) do if sl.name == weapon then return sl end end
	return nil
end
-- mag, reserve (nil if they don't carry it)
API.GetAmmo = function(plr: Player, weapon: string): (number?, number?)
	local sl = slotOf(plr, weapon)
	if not sl then return nil, nil end
	return sl.mag, sl.reserve
end
API.GetAttachments = function(plr: Player, weapon: string): { [string]: string }?
	local sl = slotOf(plr, weapon)
	return sl and table.clone(sl.atts or {}) or nil
end
-- XSF.SetCustomizeCheck(fn): fn(player, weapon, kit) returns false (and a reason
-- the player sees) to refuse a loadout change, for example mid match. kit is the
-- whole new setup as slot -> name, empty when everything was taken off. nil removes it
API.SetCustomizeCheck = function(fn: ((Player, string, { [string]: string }) -> (boolean?, string?))?)
	Weapons.customizeCheck = fn
end
API.Equipped = Weapons.Equipped   -- (player, weaponName, slot)
API.Holstered = Weapons.Holstered -- (player) empty hands
API.Reloaded = Weapons.Reloaded   -- (player, weaponName, mag, reserve)
API.Revive = Downed.revive
API.SpawnGrenade = Throwables.spawn
-- XSF.SpawnPickup("AK47", cframe, { mag = 30, reserve = 60, atts = { Sight = "Acog" } })
-- XSF.SpawnPickup("Ammo", cframe, { Mags = 3, Uses = 4 })
API.SpawnPickup = Pickups.spawn
API.PickedUp = Pickups.PickedUp
API.Dropped = Pickups.Dropped
-- XSF.Explode(position, { Radius = 20, Damage = 200 }, attacker?) for your own barrels, mines, airstrikes
API.Explode = function(pos: Vector3, spec, attacker: Player?, weapon: string?)
	Explosives.blast(pos, spec or {}, attacker, weapon, "HE")
end
API.Exploded = Throwables.Exploded
API.MountWeapon = Weapons.mountGun
API.IsDowned = Downed.isDowned
API.Fired = Weapons.Fired
API.Rejected = Weapons.Rejected
-- Anti-cheat reports. XSF never kicks or bans: it adds points to a per player
-- score that drains over time (Security.SuspicionDecay) and tells you why.
--   XSF.SuspicionChanged:Connect(function(player, score, reason) end)
-- reason is a short text such as "origin", "fast reload", "speed 61 studs/s",
-- "teleport", "flying" or "spamming Equip".
API.SuspicionChanged = Guard.SuspicionChanged
API.GetSuspicion = Guard.score
API.ResetSuspicion = Guard.reset
-- call before moving a player in a way XSF can't see (a launch pad, a
-- vehicle you drive from the client). Moves made by server scripts are
-- already forgiven on their own
API.AllowMovement = Guard.allowMovement
-- (player, position, kind) a player pinged a spot or an enemy ("Spot" | "Enemy")
API.Pinged = Pings.Placed
-- takes a player's ping marker away (for example at the end of a round)
API.ClearPing = function(plr: Player) Pings.remove(plr) end
API.Damaged = Damage.Damaged
API.Killed = Damage.Killed
API.PlayerDowned = Downed.Downed
API.Revived = Downed.Revived
API.BledOut = Downed.BledOut

-- Unlocks. By default players only get attachments and skins the game gives
-- them (Customization.Ownership in GameConfig). weapon is optional: leave it
-- out to unlock the item for every weapon, or name one weapon ("AK47").
API.Skins = Skins.List
API.GrantAttachment = function(plr: Player, name: string, weapon: string?) Ownership.grant(plr, "Attachments", name, weapon) end
API.RevokeAttachment = function(plr: Player, name: string, weapon: string?) Ownership.revoke(plr, "Attachments", name, weapon) end
API.OwnsAttachment = function(plr: Player, name: string, weapon: string?): boolean return Ownership.owns(plr, "Attachments", name, weapon) end
API.GrantSkin = function(plr: Player, name: string, weapon: string?) Ownership.grant(plr, "Skins", name, weapon) end
API.RevokeSkin = function(plr: Player, name: string, weapon: string?) Ownership.revoke(plr, "Skins", name, weapon) end
API.OwnsSkin = function(plr: Player, name: string, weapon: string?): boolean return Ownership.owns(plr, "Skins", name, weapon) end
-- everything at once, for saving and loading in your own DataStore
API.GetOwned = Ownership.get
API.SetOwned = Ownership.set
API.OwnershipChanged = Ownership.Changed
-- random skin by rarity weights, for crates: XSF.RollSkin({ Common = 60, Rare = 30, Legendary = 10 })
API.RollSkin = Skins.roll
-- puts a skin on a gun the player is carrying (as if they picked it), if they own it
API.EquipSkin = function(plr: Player, weapon: string, skin: string?): boolean
	local s = Weapons.states[plr]
	if not s then return false end
	if skin and not Ownership.owns(plr, "Skins", skin, weapon) then return false end
	for _, sl in ipairs(s.slots) do
		if sl.name == weapon then
			local list = table.clone(sl.atts)
			list.Skin = skin
			return Weapons.setAttachments(plr, weapon, list)
		end
	end
	return false
end

local function onPlayer(plr: Player)
	plr.CharacterAdded:Connect(function(char)
		Weapons.onCharacter(plr, char)
		Ragdoll.watch(char)
		CharMoves.apply(plr, char)
	end)
	if plr.Character then
		Weapons.onCharacter(plr, plr.Character)
		Ragdoll.watch(plr.Character)
		CharMoves.apply(plr, plr.Character)
	end
end
Players.PlayerAdded:Connect(onPlayer)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(onPlayer, p) end

-- (2.5) the most common broken install: the server half runs (the gun appears
-- on the body) but XSF never starts on the player's side, so the gun sits still
-- in third person and Output stays empty. Say so, once per server
local HELP = " Need help? https://discord.gg/W8mWeGqMeJ"
local sps = game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts")
local boot = sps and sps:FindFirstChild("XSF_Boot")
if not boot then
	warn("[XSF] XSF_Boot is missing from StarterPlayer > StarterPlayerScripts, so XSF can't start for players. Put the XSF_Boot LocalScript from the download back there." .. HELP)
elseif boot:IsA("LocalScript") and boot.Disabled then
	warn("[XSF] XSF_Boot in StarterPlayerScripts is disabled, so XSF can't start for players. Turn it back on." .. HELP)
end
local toldNoClient = false
local function watchClient(plr: Player)
	task.delay(30, function()
		if toldNoClient or plr.Parent ~= Players or plr:GetAttribute("XSF_ClientReady") then return end
		-- an unlicensed copy stops on purpose and shows its own key panel
		if XSFShared:GetAttribute("XSF_Licensed") ~= true then return end
		toldNoClient = true
		warn("[XSF] " .. plr.Name .. " joined 30 seconds ago but XSF never started on their side (guns stay still, third person, nothing in Output). Check that the XSF_Boot LocalScript is in StarterPlayer > StarterPlayerScripts, is enabled, and that nothing in your game deletes PlayerScripts or the XSF folder in ReplicatedStorage." .. HELP)
	end)
end
Players.PlayerAdded:Connect(watchClient)
for _, p in ipairs(Players:GetPlayers()) do watchClient(p) end

-- anything else with a Humanoid (NPCs, test dummies) can be shot too
local function maybeNPC(h: Instance)
	if h:IsA("Humanoid") and h.Parent and h.Parent:IsA("Model") and not Players:GetPlayerFromCharacter(h.Parent) then
		task.defer(function()
			local model = h.Parent :: Model?
			if not model then return end
			LagComp.track(model)
			Ragdoll.watch(model)
			local function sync()
				local name = model:GetAttribute("XSF_Weapon")
				local current = model:FindFirstChild("XSF_Gun")
				if type(name) == "string" and name ~= "" then
					if not current or current:GetAttribute("XSF_Weapon") ~= name then
						local atts = model:GetAttribute("XSF_Attachments")
						Weapons.mountGun(model, name, if type(atts) == "string" then require(XSFShared.Shared.Attachments).decode(atts) else nil)
					end
				elseif current then
					current:Destroy()
				end
			end
			sync()
			model:GetAttributeChangedSignal("XSF_Weapon"):Connect(sync)
			local base = h.HipHeight
			local function stance()
				if h.RigType ~= Enum.HumanoidRigType.R15 then
					-- R6 kneels instead (ThirdPerson), the hitbox goes down with it
					local crouch = model:GetAttribute("XSF_Stance") == "Crouch" or model:GetAttribute("XSF_Sliding") == true
					LagComp.drop[model] = if crouch then (if model:GetAttribute("XSF_Sliding") == true then 1.3 else 1.0) else nil
					return
				end
				h.HipHeight = if model:GetAttribute("XSF_Stance") == "Crouch" then math.max(0.35, base - 1.05) else base
			end
			stance()
			model:GetAttributeChangedSignal("XSF_Stance"):Connect(stance)
			model:GetAttributeChangedSignal("XSF_Sliding"):Connect(stance)
		end)
	end
end
workspace.DescendantAdded:Connect(maybeNPC)
for _, d in ipairs(workspace:GetDescendants()) do maybeNPC(d) end

Weapons.Rejected:Connect(function(plr, why)
	if Config.Game.Debug and Config.Game.Debug.LogRejects then
		warn("[XSF] rejected " .. plr.Name .. ": " .. why)
	end
end)

if game:GetService("RunService"):IsStudio() then
	local bf = Instance.new("BindableFunction")
	bf.Name = "XSF_ServerDebug"
	bf.OnInvoke = function(cmd, a, b)
		if cmd == "damage" then
			local plr = Players:GetPlayers()[1]
			local hum = plr and plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
			if hum then return Damage.apply(hum, a, { zone = b or "Torso", from = (plr.Character :: Model):GetPivot().Position + Vector3.new(10, 0, 0) }) end
		elseif cmd == "give" then
			local plr = Players:GetPlayers()[1]
			if plr then Weapons.give(plr, a) end
		elseif cmd == "revive" then
			local plr = Players:GetPlayers()[1]
			local hum = plr and plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
			if hum then Downed.revive(hum, nil) end
		end
		return true
	end
	bf.Parent = game:GetService("ServerStorage")

	-- the server half of the weapon self test (Client.SelfTest, F6 in a playtest)
	local LogService = game:GetService("LogService")
	local logged: { string } = {}
	local logConn: RBXScriptConnection? = nil
	local rf = Instance.new("RemoteFunction")
	rf.Name = "XSF_SelfTest"
	rf.OnServerInvoke = function(plr: Player, cmd: string, a: any)
		local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
		if cmd == "begin" then
			table.clear(logged)
			if logConn then logConn:Disconnect() end
			logConn = LogService.MessageOut:Connect(function(msg, kind)
				if kind == Enum.MessageType.MessageError or (kind == Enum.MessageType.MessageWarning and string.find(msg, "[XSF]", 1, true)) then
					table.insert(logged, msg)
				end
			end)
			-- nothing in the run may kill the tester
			if hum then
				hum.MaxHealth = 1e7
				hum.Health = 1e7
			end
		elseif cmd == "loadout" and type(a) == "string" then
			if hum then hum.Health = hum.MaxHealth end
			Weapons.setLoadout(plr, { a })
		elseif cmd == "logs" then
			local out = table.clone(logged)
			table.clear(logged)
			return out
		elseif cmd == "finish" then
			if logConn then logConn:Disconnect() logConn = nil end
			for _, f in ipairs({ "XSF_Thrown", "XSF_Pickups" }) do
				local folder = workspace:FindFirstChild(f)
				if folder then folder:ClearAllChildren() end
			end
			plr:LoadCharacter()
		end
		return true
	end
	rf.Parent = game:GetService("ReplicatedStorage"):WaitForChild("XSF")
end

return API
