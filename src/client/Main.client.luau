--[[
	Point d'entrée client des Pétaradeurs (prototype).
	Contrôles PC et manette : touches du registre Shared.Controls (modifiables
	dans Réglages > Commandes). Par défaut : souris pour viser/tirer, Maj sprint,
	Espace saut (deux fois : double saut), C ou Ctrl glissade, E ou Q capacité,
	F ou V corps à corps, Entrée JOUER, M classes, B menu, F3 FPS et ping,
	T messages rapides, G ping sur la carte. Fixes : 1 à 6 classe ou message rapide.
	Mobile : joystick, glisser pour viser, boutons à l'écran.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
if require(Shared.Places).role() == "atelier" then
	return -- lieu Atelier : interface d'admin (Atelier.client.luau), pas de jeu
end
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Sound = require(Shared.Sound)
local Catalog = require(Shared.Catalog)

local Controllers = script.Parent:WaitForChild("Controllers")
-- Réglages publiés depuis l'Atelier, posés sur Config avant que le jeu ne s'en serve.
require(Controllers.ContentSync).init()
local LocalCharacter = require(Controllers.LocalCharacter)
local Effects = require(Controllers.Effects)
local Hud = require(Controllers.Hud)
local Movement = require(Controllers.Movement)
local Weapon = require(Controllers.Weapon)
local Ability = require(Controllers.Ability)
local Projectiles = require(Controllers.Projectiles)
local Menu = require(Controllers.Menu)
local ChestOpening = require(Controllers.ChestOpening)
local Settings = require(Controllers.Settings)
local Tutorial = require(Controllers.Tutorial)
local Social = require(Controllers.Social)
local Translator = require(Controllers.Translator)
local Input = require(Controllers.Input)
local Cursor = require(Controllers.Cursor)
local LobbyCamera = require(Controllers.LobbyCamera)
local AdminMenu = require(Controllers.AdminMenu)

local player = Players.LocalPlayer

local remotes = {
	ChooseClass = Net.get("ChooseClass"),
	SetReady = Net.get("SetReady"),
}

local DIGITS = {
	Enum.KeyCode.One,
	Enum.KeyCode.Two,
	Enum.KeyCode.Three,
	Enum.KeyCode.Four,
	Enum.KeyCode.Five,
	Enum.KeyCode.Six,
}

local classOrder = {}
for id, class in Config.Classes do
	classOrder[class.Order] = id
end

local function chooseClass(id: string)
	if Config.Classes[id] then
		player:SetAttribute("PendingClass", id) -- affichage immédiat, le serveur confirme
		remotes.ChooseClass:FireServer(id)
		Hud.setClass(LocalCharacter.className())
		if not player:GetAttribute("InMatch") then
			Hud.toggleMenu(false)
		end
	end
end

Menu.onChooseClass = chooseClass

local function setReady(ready: boolean)
	remotes.SetReady:FireServer(ready)
	if ready then
		Hud.toggleMenu(false)
	end
end

Hud.init({
	onFire = function(held: boolean)
		Weapon.setTrigger(held)
	end,
	onAbility = Ability.use,
	onAim = Weapon.toggleAim,
	onMelee = Weapon.melee,
	onSlide = Movement.slide,
	onChooseClass = chooseClass,
	onReady = setReady,
	onOpenMenu = function()
		Menu.toggle()
	end,
	onCycleMode = function()
		Menu.cycleMode()
	end,
	onQuickChat = function()
		Social.toggle()
	end,
})
Translator.init()
Menu.init()
ChestOpening.init() -- animation d'ouverture des coffres (Inventaire)
Settings.init()
Tutorial.init()
Social.init()
LocalCharacter.init()
Movement.init()
Weapon.init()
Ability.init()
Projectiles.init()
Cursor.init()
LobbyCamera.init()
AdminMenu.init()

----------------------------------------------------------------------
-- Entrées : chaque action du registre Shared.Controls a sa fonction ici.
-- Les touches viennent du registre et des Réglages > Commandes du joueur.
----------------------------------------------------------------------
local function onPress(fn: () -> ()): (boolean) -> ()
	return function(pressed: boolean)
		if pressed then
			fn()
		end
	end
end

Input.init({
	Fire = function(pressed: boolean)
		Weapon.setTrigger(pressed)
	end,
	Aim = function(pressed: boolean)
		Weapon.setAim(pressed)
	end,
	Ability = onPress(Ability.use),
	Melee = onPress(Weapon.melee),
	Reload = onPress(Weapon.reload),
	Jump = onPress(Movement.jump),
	Sprint = function(pressed: boolean)
		Movement.setSprintHeld(pressed)
	end,
	Slide = onPress(Movement.slide),
	Ready = onPress(function()
		if not player:GetAttribute("InMatch") then
			setReady(not player:GetAttribute("Ready"))
		end
	end),
	ClassMenu = onPress(function()
		if Menu.isOpen() then
			Menu.setOpen(false)
		end
		Hud.toggleMenu()
	end),
	Menu = onPress(function()
		Menu.toggle()
	end),
	QuickChat = onPress(function()
		Social.toggle()
	end),
	Ping = onPress(Social.ping),
	Perf = onPress(Hud.togglePerf),
	Admin = onPress(AdminMenu.toggle),
})

-- Chiffres 1 à 6 (fixes) : classe, ou message rapide quand la roue est ouverte.
UserInputService.InputBegan:Connect(function(input, processed)
	if processed or Input.isCapturing() then
		return
	end
	local digit = table.find(DIGITS, input.KeyCode)
	if digit and Social.isOpen() then
		Social.say(digit)
	elseif digit and classOrder[digit] then
		chooseClass(classOrder[digit])
	end
end)

----------------------------------------------------------------------
-- Événements serveur
----------------------------------------------------------------------
Net.get("KillFeed").OnClientEvent:Connect(Hud.killFeed)
Net.get("KillReward").OnClientEvent:Connect(function(reward: { [string]: any })
	Hud.killReward(reward)
	-- Un son qui monte avec la série : double, triple…
	if (reward.multi or 1) >= 2 or reward.streak or reward.revenge then
		Sound.play("Kill", nil, 0.05, 1 + 0.12 * math.min((reward.multi or 1) - 1, 4))
	end
end)
Net.get("Notify").OnClientEvent:Connect(Hud.notify)
Net.get("MatchResults").OnClientEvent:Connect(Hud.showResults)

Net.get("DeathFx").OnClientEvent:Connect(function(position: Vector3, direction: Vector3, effectId: string?)
	-- Kill : l'effet d'élimination du tireur, sinon un nuage de confettis dans la direction du tir
	local effect = Catalog.get(effectId)
	if effect and effect.Kind == "Effet" then
		Effects.killEffect(effect, position, direction)
	else
		Effects.confetti(position, direction, 28, 34)
	end
	Effects.puff(position, 2.5)
	Sound.play("Hurt", nil, 0.2)
end)

Net.get("ZoneCaptured").OnClientEvent:Connect(function(zoneId: string, team: string, position: Vector3)
	Effects.confetti(position + Vector3.new(0, 4, 0), Vector3.yAxis, 40, 45)
	Sound.play("Capture")
	local def = Config.Teams[team]
	if def then
		Hud.notify(def.Name .. " prend le chantier " .. zoneId .. " !")
	end
end)

Net.get("HealFx").OnClientEvent:Connect(function(position: Vector3, amount: number)
	Effects.damageNumber(position, amount, false, false, true)
	if amount >= 10 then
		Sound.play("Heal", nil, 0.1)
	end
end)

-- Poussée du saut-fusée d'un Boumboum ennemi : notre client simule notre personnage.
Net.get("Knockback").OnClientEvent:Connect(function(velocity: Vector3)
	local root = LocalCharacter.root
	local humanoid = LocalCharacter.humanoid
	if root and humanoid and LocalCharacter.alive() then
		humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
		Movement.takeControl(0.4)
		root.AssemblyLinearVelocity = velocity
	end
end)

Net.get("Damaged").OnClientEvent:Connect(function(fromPos: Vector3, _amount: number)
	Hud.damageIndicator(fromPos)
end)

----------------------------------------------------------------------
-- Mise à jour du HUD
----------------------------------------------------------------------
LocalCharacter.Changed:Connect(function()
	Hud.setClass(LocalCharacter.className())
	Hud.setSlideAvailable(Movement.canSlide())
end)
player:GetAttributeChangedSignal("PendingClass"):Connect(function()
	Hud.setClass(LocalCharacter.className())
end)

RunService.RenderStepped:Connect(function()
	local alive = LocalCharacter.alive()
	local humanoid = LocalCharacter.humanoid
	if humanoid then
		Hud.setHealth(humanoid.Health, humanoid.MaxHealth)
	end
	if not alive then
		Weapon.setTrigger(false)
	end
	Hud.update(alive)
end)

print("[Pétaradeurs] Client prêt.")
