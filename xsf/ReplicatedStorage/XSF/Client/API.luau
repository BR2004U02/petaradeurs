--!strict
-- Client side API for your own LocalScripts:
--   local XSF = require(game.ReplicatedStorage.XSF.Client.API)
--   XSF.Fired:Connect(function(weapon, origin, direction) end)
local Client = require(script.Parent.Client)
local WC = require(script.Parent.WeaponController)
local Input = require(script.Parent.Input)
local Settings = require(script.Parent.Settings)
local Cam = require(script.Parent.CameraController)
local Remote = require(script.Parent.Remote)
local Stance = require(script.Parent.Stance)
local Audio = require(script.Parent.Audio)
local XSF = script.Parent.Parent
local Config = require(XSF.Shared.Config)
local Net = require(XSF.Shared.Net)
local Attachments = require(XSF.Shared.Attachments)
local Signal = require(XSF.Shared.Signal)
local UIKit = require(script.Parent.UI)

local API = {}

API.Fired = WC.Fired                 -- (weaponName, origin, direction)
API.WeaponChanged = WC.Changed       -- ("equip" | "ammo" | "reload" | "mode" | "check" | "empty" | "fire" | "inventory" | "zero")
API.Hurt = Remote.Hurt               -- (damage, fromPosition, zone)
API.HitConfirmed = Remote.HitConfirm -- (zone, killed, damage)
API.Suppressed = Remote.Suppressed   -- (amount, position)
API.StanceChanged = Stance.Changed   -- (new, old)
API.SettingChanged = Settings.Changed
API.InputBegan = Input.Began        -- (action) an XSF action was pressed, by its Keybinds name
API.InputEnded = Input.Ended        -- (action) and let go
API.MenuChanged = Input.MenuChanged -- (name, open) "Settings" | "Loadout" | "Backpack" | your own names
API.OtherFired = Remote.OtherFired  -- (shooter, weaponName, origin, direction) another player fired, as this client hears it
API.Equipped = WC.Equipped          -- (weaponName, slot) the local player took a weapon out
API.ReloadStarted = WC.ReloadStarted -- (weaponName, slot)
API.Reloaded = WC.Reloaded          -- (weaponName, slot, mag, reserve) after each magazine, or each shell
API.ArmsBuilt = WC.ArmsBuilt        -- (armsModel, weaponName?) new first person arms; nil weapon = empty hands
API.Holstered = Signal.new()        -- () the local player put their weapon away
WC.Changed:Connect(function(what) if what == "holster" then API.Holstered:Fire() end end)

function API.GetWeapon(): { name: string, slot: number, mag: number, reserve: number, mode: string }?
	local w = WC.current
	if not w then return nil end
	return { name = w.name, slot = w.slot, mag = w.mag, reserve = w.reserve, mode = WC.mode() }
end

function API.Equip(slot: number) WC.equip(slot) end
-- empty hands. The gun comes off the body for other players too
function API.Unequip() WC.holster() end
function API.IsHolstered(): boolean return WC.current == nil and WC.holstered == true end
function API.GetInventory(): { string } return table.clone(WC.inventory) end
function API.IsAiming(): boolean return WC.aim > 0.5 end
function API.GetStance(): string return Stance.state end

-- true while an XSF action is held, by its Keybinds name ("Sprint", "Aim", "Fire", ...)
function API.IsDown(action: string): boolean return Input.isDown(action) end

-- everything about how the local player is moving right now
function API.GetMovementState()
	local h = Client.humanoid
	return {
		stance = Stance.state,                         -- "Stand" | "Crouch" | "Prone"
		sprinting = WC.sprint > 0.5 or WC.sprintRun == true,
		sprintReload = WC.sprintRun == true,           -- running while reloading (Movement.SprintReload)
		sprintHeld = Input.isDown("Sprint") or Stance.sprintLatched == true,
		sliding = Stance.sliding == true,
		exhausted = Stance.exhausted == true,          -- out of stamina, can't sprint until it refills a bit
		stamina = Stance.stamina,                      -- 0 to 1
		lean = Stance.lean,                            -- -1 left to 1 right
		aiming = WC.aim > 0.5,
		reloading = WC.current ~= nil and WC.current.busy == "reload",
		grounded = h ~= nil and h.FloorMaterial ~= Enum.Material.Air,
		speed = if h then h.WalkSpeed else 0,
	}
end
Client.moveState = API.GetMovementState

-- runs every frame after XSF has moved the player: fn(dt, state). Returns a
-- function that stops it
function API.OnMovement(fn: (number, any) -> ()): () -> ()
	local warned = false
	local hook = function(dt)
		local ok, err = pcall(fn, dt, API.GetMovementState())
		if not ok and not warned then warned = true warn("[XSF] OnMovement error: " .. tostring(err)) end
	end
	Client.addHook(hook)
	return function()
		local i = table.find(Client.hooks, hook)
		if i then table.remove(Client.hooks, i) end
	end
end

-- changes the walk speed XSF sets each frame: fn(speed, state) returns the new
-- speed. Runs after sprint, aim, stance and dragging. Returns a function that removes it
function API.AddSpeedModifier(fn: (number, any) -> number): () -> ()
	table.insert(Client.speedMods, fn)
	return function()
		local i = table.find(Client.speedMods, fn)
		if i then table.remove(Client.speedMods, i) end
	end
end

-- stop XSF from reading input (menus, cutscenes); call again with true to resume
function API.SetInputEnabled(on: boolean)
	if on then Input.unblock() else Input.block() end
end

-- for your own menus: frees the cursor, stops XSF input (no shooting through
-- your UI) and fires MenuChanged. name keeps several menus apart; opening the
-- same one twice is fine. XSF.SetMenuOpen(false, name) closes it
function API.SetMenuOpen(open: boolean, name: string?)
	Input.setMenu(name or "Custom", open == true)
end
-- any menu (or one by name), XSF's own included
function API.IsMenuOpen(name: string?): boolean return Input.menuOpen(name) end
-- true while the cursor is free: a menu, a Modal button, or the FreeCursor key
function API.IsCursorFree(): boolean return Input.cursorFree() end

-- hides XSF's HUD (killstreak cameras, cutscenes) until called with true
function API.SetHUDVisible(on: boolean)
	Client.hudHidden = on == false
end

-- XSF's sound groups { World, Own, Body }, to route or duck them yourself
function API.GetSoundGroups(): { [string]: SoundGroup }
	return table.clone(Audio.groups)
end

-- Kits: the attachments a player runs on a gun, the same ones the loadout
-- screen shows. GetKit works for any gun, carried or not
function API.GetKit(weapon: string): { [string]: string }
	local i = table.find(WC.inventory, weapon)
	if i and WC.atts[i] then return table.clone(WC.atts[i]) end
	local saved = Settings.get("Kit_" .. weapon)
	if type(saved) == "string" then return Attachments.decode(saved) end
	local ok, cfg = pcall(Config.weapon, weapon)
	return if ok then table.clone(cfg.Attachments or {}) else {}
end
-- what fits this gun for this player: (available, locked), both { [slot]: { names } }
function API.GetAttachmentOptions(weapon: string)
	local cfg = Config.weapon(weapon)
	return Attachments.options(weapon, cfg, game:GetService("Players").LocalPlayer)
end
-- the combined stat changes of a set of attachments, and one attachment's info
function API.GetAttachmentStats(atts: { [string]: string }) return Attachments.stats(atts) end
function API.GetAttachmentInfo(name: string) return Attachments.info(name) end
-- sets a gun's kit like the loadout screen's Apply: checked by the server,
-- saved with the player's settings. Yields. Returns ok, and why not if it failed
function API.SetKit(weapon: string, atts: { [string]: string }): (boolean, string?)
	local ok0, cfg = pcall(Config.weapon, weapon)
	if not ok0 then return false, "Unknown weapon" end
	local clean = {}
	for slot, a in pairs(atts or {}) do
		local info = Attachments.info(a)
		if not info or info.Slot ~= slot then return false, tostring(a) .. " is not a " .. tostring(slot) .. " attachment" end
		-- nothing is sent unless every part of the kit fits and is owned
		if not Attachments.fits(weapon, cfg, a, game:GetService("Players").LocalPlayer) then
			return false, tostring(a) .. " does not fit " .. weapon .. " or is not unlocked"
		end
		clean[slot] = a
	end
	local ok, a, b = pcall(function() return Net.Customize:InvokeServer(weapon, clean) end)
	if not ok then return false, "The server did not answer" end
	if not a then return false, if b then tostring(b) else "Not allowed" end
	Settings.set("Kit_" .. weapon, Attachments.encode(clean))
	task.spawn(function() pcall(function() Net.Settings:InvokeServer("set", Settings.all()) end) end)
	return true, nil
end

-- hand the camera back to Roblox (cutscenes, spectating); true to take it again
function API.SetCameraEnabled(on: boolean)
	Cam.enabled = on
	WC.blocked = not on
	if not on then WC.unequip() end
end

function API.Shake(amount: number) Cam.shake(amount) end
function API.Flash(amount: number)
	local fx = Client.modules.StressFX
	if fx then fx.flashbang(amount) end
end
function API.Suppress(amount: number)
	local fx = Client.modules.StressFX
	if fx then fx.suppressed(amount) end
end

-- the license passed and XSF is running. fn runs straight away if it already is
function API.IsReady(): boolean return Client.started == true end
function API.OnReady(fn: () -> ())
	if Client.started then task.spawn(fn) else table.insert(Client.onReady, fn) end
end

-- XSF.SetGunshotHandler(fn): fn(info) runs before every shot XSF would play
-- (yours and other players'). Return true and XSF plays nothing for that shot.
-- info: weapon, class, position, own, suppressed, subsonic, distance, indoor
-- (0 to 1). Pass nil to remove it
function API.SetGunshotHandler(fn: ((any) -> boolean?)?)
	Audio.gunshotHandler = fn
end

-- a kit as the short text XSF saves ("Sight=Acog;Barrel=Suppressor") and back
function API.EncodeAttachments(atts: { [string]: string }?): string return Attachments.encode(atts) end
function API.DecodeAttachments(s: string?): { [string]: string } return Attachments.decode(s) end

-- every setting the player has, as one table (a copy)
function API.GetAllSettings(): { [string]: any } return table.clone(Settings.all()) end

function API.GetSetting(key: string): any return Settings.get(key) end
function API.SetSetting(key: string, value: any) Settings.set(key, value) end

-- XSF's screens. Names: XSF_HUD, XSF_Hotbar, XSF_Backpack, XSF_Settings,
-- XSF_Loadout, XSF_Death. Their look lives in ReplicatedStorage.XSF.UI.
API.UI = {
	-- the live ScreenGui, or nil if it has not been built yet
	Get = UIKit.get,
	-- fn(screenGui) once the screen is built (straight away if it already is),
	-- and again whenever it is rebuilt. Good for adding your own bits to it
	OnBuilt = UIKit.onBuilt,
	-- hides a screen whatever XSF does with it, until you show it again
	SetVisible = UIKit.setVisible,
	-- the colours and fonts in use (from XSF.UI.Theme)
	Colors = UIKit.Color,
	Fonts = UIKit.Font,
}

return API
