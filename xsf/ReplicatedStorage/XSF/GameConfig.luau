-- XSF GameConfig
-- Réglé pour Les Pétaradeurs (shooter arcade et loufoque) : chaque valeur changée
-- porte « PÉTARADEURS » en commentaire. Le reste est la valeur d'origine de XSF 3.1.1.
-- Everything XSF lets you change lives in this one file. Every option is
-- listed with the value it ships with, so you can just edit what you want.
-- Delete a line and XSF quietly uses its built-in default instead.
-- Options marked (player) are only the starting value: players can change
-- those for themselves in the in-game settings menu (P or D-pad right).
return {
	-- Which part of XSF runs each system. "XSF..." are the built-in ones. You can
	-- also put a ModuleScript here to plug in your own.
	Providers = {
		Inventory = "XSF",          -- "XSF" = XSF's hotbar and slots, "RobloxTools" = normal Roblox backpack tools
		Arms      = "Avatar",       -- PÉTARADEURS : les vrais bras de l'avatar (choix BRU, 16 déc.)
		-- (origine : "XSFRealistic") -- "XSFRealistic" = gloved first person arms, "Avatar" = the player's own avatar arms (skin and shirt), "ACSClassic" = ACS style block arms
		HUD       = "XSFMinimal",   -- "XSFMinimal" = small ammo readout, "None" = no XSF HUD at all
	},

	-- (3.1) The first person arms. PlayerClothing: the arms wear each player's own
	-- shirt and skin colour (XSFRealistic tints its sleeves, Avatar and ACSClassic
	-- use the real shirt). SleeveColor: one Color3 every player's sleeves use, for a
	-- uniform. Color: a single colour for the ACSClassic block arms
	Arms = {
		PlayerClothing = true,
		SleeveColor    = nil,
		Color          = nil,
	},

	-- Which website preset this game uses (see the Presets page on your XSF
	-- dashboard). nil = the preset picked for this game on the website, or the
	-- one called Default. Anything you change in this file always beats the website.
	Preset = nil,

	-- false = this game never uses the website: no dashboard settings, presets or
	-- update notices, only this file and the weapon Configs. The license check
	-- still runs, so Allow HTTP Requests stays on.
	UseWebsite = false, -- PÉTARADEURS : tout se règle ici et dans le jeu, pas sur le site XSF

	-- Where each player's XSF settings, keybinds and loadout picks are saved.
	-- "Shared" = on the XSF website, so they follow the player into every XSF game.
	-- "Game" = this game's own DataStore only. "Off" = nothing is saved.
	-- UseWebsite = false makes "Shared" act like "Game".
	SettingsSave = "Game", -- PÉTARADEURS : réglages gardés dans notre DataStore, rien sur le site XSF

	-- The weapons every player spawns with, in slot order. Names are folder
	-- names inside ReplicatedStorage.XSF.Weapons (capitals matter).
	-- PÉTARADEURS : nos armes adaptées (la liste d'origine reprenait les 110 armes XSF)
	Loadout = { "Fusil", "Poele" },
	-- false = players spawn with nothing and your scripts hand out weapons
	-- (XSF.Give / XSF.SetLoadout on the server)
	GiveLoadout = false, -- PÉTARADEURS : le jeu (ou le menu admin) donne les armes avec XSF.Give / XSF.SetLoadout

	-- Empty hands. The Holster key puts the gun away and takes it out again; other
	-- players see the gun leave your hands too.
	Holster = {
		Enabled  = true,
		Reselect = true,  -- pressing the number key of the gun you hold puts it away too
		Hands    = true,  -- show your hands (walking, running) while nothing is held
	},

	Movement = {
		WalkSpeed        = 18,   -- PÉTARADEURS : vitesse du jeu (origine 12)   -- normal walking speed (studs per second)
		SprintSpeed      = 26,   -- PÉTARADEURS (origine 21)   -- sprinting speed
		AimSpeed         = 11,   -- PÉTARADEURS (origine 7.5)  -- speed while aiming down sights
		ReloadSpeed      = 15,   -- PÉTARADEURS (origine 10)   -- speed while reloading
		CrouchMultiplier = 0.55, -- crouched speed = current speed x this
		ProneSpeed       = 3.2,  -- crawling speed
		Stamina          = 12,   -- PÉTARADEURS (origine 7)    -- seconds of sprint from a full bar
		StaminaRegen     = 3,    -- PÉTARADEURS (origine 4.5)  -- seconds to refill the bar from empty
		SprintReload     = true, -- PÉTARADEURS : arcade, on court en rechargeant -- keep sprinting while you reload (sprint speed, uses stamina)
		-- press crouch while sprinting to slide
		Slide = {
			Enabled  = true,
			Speed    = 38,   -- PÉTARADEURS : glissade plus longue, façon RIVALS (origine 30)
			EndSpeed = 7,    -- speed it slows down to
			Duration = 0.8,  -- seconds
			Cooldown = 0.7,  -- seconds before you can slide again
			CanShoot = true, -- allow firing mid-slide
		},
	},

	Camera = {
		Style          = "Standard", -- PÉTARADEURS : image nette et colorée (origine "Bodycam") -- "Standard" or "Bodycam" (wide lens, vignette, grain, bleached colour)
		BodycamFov     = 100,   -- field of view used by the Bodycam style
		ViewmodelFov   = 74,    -- the gun is drawn as if the view were this wide, so a wide camera doesn't shrink it. 0 = off
		PistolEyeRelief = 1.3,  -- studs from the eye to a pistol's rear sight when aimed. Higher = arms out further, gun smaller
		FirstPersonBody = "Off",   -- (V3) your own avatar in first person: "Off" (default), "Legs" or "Body" (torso too)
		RobloxCameraWhenUnarmed = false, -- (3.1) true: with no gun in hand players get Roblox's normal camera and mouse; XSF's camera comes back when they draw a gun
		ViewmodelSide  = "Right", -- (player) where the gun sits on screen: "Right", "Center" or "Left"
		-- Over the shoulder camera (new in 2.5, all-person in V3).
		-- Mode: "Both" lets players switch (ThirdPerson key, or Settings > Camera),
		-- "First" keeps everyone in first person, "Third" keeps everyone over the
		-- shoulder. Default = true starts players in third. Right, Up and Back place
		-- the camera (studs). AimMode "Shoulder": aiming pulls the camera in to
		-- AimRight, AimUp, AimBack and narrows the view to AimZoom of the field of
		-- view, like most third person shooters; magnified scopes still go to the
		-- sights. AimMode "Sights": every aim goes back into the sights
		ThirdPerson    = { Allowed = false, Default = false, Mode = "First", -- PÉTARADEURS : toujours à la première personne
			 AimMode = "Shoulder", Right = 3.6, Up = 0.9, Back = 6, AimRight = 2.5, AimUp = 1, AimBack = 4.4, AimZoom = 0.82, Fov = 70 },
		FieldOfView    = 80,    -- (player) field of view in the Standard style
		Sensitivity    = 1,     -- (player) mouse sensitivity multiplier
		AimSensitivity = 0.85,  -- extra sensitivity multiplier while aiming
		GamepadSpeed   = 260,   -- (player) controller look speed, degrees per second at full stick
		GamepadCurve   = 1.8,   -- controller stick curve, higher = finer control near the centre
		TouchSpeed     = 0.28,  -- mobile look speed, degrees per pixel dragged
		EyeHeight      = nil,   -- camera height above the HumanoidRootPart; nil = worked out from the character
		-- camera effects: 0 = off, 1 = normal, above 1 = stronger (player)
		Tilt       = 1, -- the view leans into strafes
		Bob        = 1, -- the view bobs as you walk
		RecoilKick = 1, -- the view kicks when you fire
		Landing    = 1, -- the view dips when you land from a jump
	},

	Motion = {
		-- how much the gun moves in your hands: 0 = off, 1 = normal (player)
		Inertia = 1, -- the gun lags behind and settles when you turn
		Lead    = 1, -- the muzzle leads into turns
		Bob     = 1, -- the gun bobs as you walk
		Breath  = 1, -- slow breathing sway while standing still
	},

	-- Bodycam style aiming: small mouse movements turn the gun first, the body
	-- only follows once the gun reaches the edge of this box. Players cannot
	-- change this, only you can.
	FreeAim = {
		Enabled = false, -- PÉTARADEURS : l'arme suit la souris tout de suite (origine true)
		Yaw     = 9, -- how far the gun can swing left or right before the body turns (degrees)
		Pitch   = 5, -- how far it can swing up or down (degrees)
		Return  = 0.4, -- how fast the body squares up behind the gun when you hold still (0 = never)
	},
	-- The loadout screen (N / Y / the KIT button). Players fit attachments,
	-- pick ammo and put skins on each gun or knife. Choices are checked on the
	-- server and saved with their settings, with three presets per gun.
	Customization = {
		Enabled = false, -- PÉTARADEURS : skins et coloris restent à l'Armurerie du jeu (origine true)
		-- which slots players may change
		Slots = { Sight = true, Barrel = true, UnderBarrel = true, Other = true, Ammo = true, Skin = true },
		Allowed = nil, -- per gun: { AK47 = { "Acog", "Woodland" } } limits that gun to these attachments and skins
		Blocked = nil, -- a list of attachment or skin names nobody can pick. (3.1.1) Per gun too: { "Thermal", AK47 = { "PM II", "UnderBarrel" } } (a slot name blocks the whole slot)
		-- Unlocks. By default every player can use every attachment and skin.
		-- Set Attachments = true (or Skins = true) to lock them, so players only
		-- get what you give them with XSF.GrantAttachment / XSF.GrantSkin (crates,
		-- shops, levels, gamepasses). A gun's own default attachments are always free.
		Ownership = { Attachments = false, Skins = false },
		Starter = { "FMJ" }, -- free for everyone; "AK47:Acog" frees one item on one gun
		-- true: XSF remembers unlocks in its own DataStore. false: save
		-- XSF.GetOwned(player) yourself and load it with XSF.SetOwned(player, data).
		SaveOwnership = false,
		-- where players can open it: "Anywhere" = any time with the Customize key,
		-- "Workbench" = only at a workbench while holding the gun. Place benches by
		-- copying ReplicatedStorage.XSF.Assets.Workbench into your map.
		Access  = "Off", -- PÉTARADEURS (origine "Anywhere") -- "Anywhere", "Workbench" or "Off" (same as Enabled = false)
		-- slots players can't leave empty, for example { "Sight" }. Only counts on a
		-- gun that has something for that slot
		Required = nil,
		-- iron sights fold away under an optic. Parts named IS, ISa or IronSight,
		-- or tagged XSF_IronSight; set XSF_Fold (degrees) on a part to tip it flat
		FoldIronSights = true,
	},

	-- "XSF" uses XSF's own draw, reload, jam clearing and inspect for magazine
	-- guns, fitted to the arms. "Imported" keeps each gun's own clips
	Animations = "XSF",

	-- Jump at a ledge to get over it: up to VaultHeight it is vaulted (over and
	-- down the far side), up to MaxHeight it is climbed onto
	Vault = {
		Enabled     = true,
		MaxHeight   = 7,   -- highest ledge you can climb (studs)
		VaultHeight = 3.6, -- highest wall you vault over
		Reach       = 3.2, -- how far ahead a ledge can be
	},

	-- Guns and ammo on the ground. Dropped guns keep their rounds, attachments and skin
	Pickups = {
		Enabled     = true,
		DropOnDeath = false, -- PÉTARADEURS : chaque classe garde ses armes (origine true) -- the gun in your hands falls when you die
		AllowDrop   = false, -- PÉTARADEURS (origine true) -- players can drop their gun (Drop key)
		Lifetime    = 90,   -- seconds before a dropped gun disappears (0 = never)
		MaxWeapons  = nil,  -- carrying this many, picking one up swaps it for the gun in your hands
	},

	-- false = characters fall apart the normal Roblox way instead of ragdolling
	Ragdoll = true,
	-- (V3) how bodies move in third person
	Body = {
		FootPlacement = true,      -- feet find uneven ground: the body drops and the higher leg bends
		TurnSteps = true,          -- small steps when turning on the spot
		LandingWeight = true,      -- a hard landing dips through the knees
		SprintLean = true,         -- lean into turns while sprinting
		StopStumble = true,        -- a short stumble forward when stopping a sprint hard
		ThirdPersonRecoil = 1,     -- how hard each shot kicks the gun in third person. 0 or false = off
		RagdollKeepMomentum = true, -- a body keeps moving the way it was going when it dies
		RagdollHitForce = 1,       -- how hard the killing hit pushes the body. 0 = no push
	},
	-- (3.1.1) real animations on the character (what other players see, and you in
	-- third person). Every slot left empty keeps XSF's own code animation, so you
	-- only fill in what you have. A slot takes:
	--   an id: 3972131105 or "rbxassetid://3972131105" (yours, or owned by Roblox)
	--   a Roblox one by name: "Roblox.RifleReload" (list in XSF.Shared.AnimPacks)
	--   nothing, with a KeyframeSequence named after the slot in
	--   ReplicatedStorage.XSF.CharacterAnims.<weapon or class>: toolbox and web
	--   animations play from there with no upload
	-- Slots: Hold, Aim, Sprint, Fire, Reload, ReloadEmpty, Equip. A clip moves
	-- the hands from where its first frame had them, on top of XSF's own grips,
	-- so clips made for any body or gun keep both hands on the XSF gun
	CharacterAnims = {
		Enabled = true,
		RobloxKit = false,   -- true = rifles, SMGs, snipers and shotguns use Roblox's free Weapons Kit hold, aim and reload
		BlendTime = 0.15,    -- seconds to fade a clip in and out
		-- walking, running, jumping: a Roblox pack by name (Rthro, Ninja, Stylish, Robot...)
		-- and/or single ids, e.g. { Pack = "Rthro", Run = 656118852 }
		Movement = {},
		-- by class: Rifle, SMG, Sniper, Shotgun, Pistol, Melee, Launcher, Grenade
		-- e.g. Rifle = { Reload = "Roblox.RifleReload" }
		Classes = {},
		-- by weapon, wins over the class, e.g. AK47 = { Reload = 1234567890 }
		Weapons = {},
	},
	-- (V3) hold the sprint key while aiming a scope to steady it for a few seconds
	HoldBreath = { Enabled = true, Seconds = 4, Recover = 3 },
	-- (V3) the reserve is real magazines: a tactical reload keeps the part used one,
	-- an empty one is thrown away. false = one shared pool of rounds like XSF 2.x
	RealMagazines = false, -- PÉTARADEURS : une réserve commune, plus simple (origine true)
	-- (V3) near misses blur and shake the view. false = off, a number scales it
	Suppression = 0.4, -- PÉTARADEURS : flou des balles frôlées plus léger (origine true)

	-- Guns can jam. Off by default. A jammed gun will not fire until the player
	-- reloads, which throws out the stuck round. Long bursts and suppressors
	-- make it a little more likely.
	Malfunctions = {
		Enabled = false,
		Chance  = 0.003, -- per shot, before heat (0.003 is about one jam every 300 rounds)
	},

	-- Default for the player's "Low effects" setting. Low effects cuts particles,
	-- drops brass and muzzle smoke and keeps fewer bullet holes, for weak phones.
	Performance = {
		LowEffects = false,
	},

	-- What shots leave behind (new in 2.5).
	Effects = {		MuzzleLight = true,        -- (V3) the flash lights the area around the gun
		MuzzleLightRange = 16,     -- (V3) studs the flash light reaches
		MuzzleLightShadows = false, -- (V3) the flash casts shadows (costs more on weak devices)
		WaterSplash = true,        -- (V3) rounds, feet and cases splash in water
		StepDust = true,           -- (V3) running on sand, dirt or snow kicks up dust
		-- "Off": no blood at all, so the game stays clear for every age rating.
		-- "Mist": a short red puff where a round hits a body.
		-- "Full": the puff, plus blood splashed on the wall or floor behind.
		Blood     = "Off", -- PÉTARADEURS : jeu loufoque, pas de sang (origine "Mist")
		ShellLife = 30,  -- seconds spent shells stay on the floor (0: gone once they land)
		HoleLife  = 60,  -- seconds bullet holes stay on walls
		MaxShells = 60,  -- most shells lying around at once (the oldest is reused)
	},

	-- Glass that reacts to rounds and blasts (new in 2.5). A part counts as glass
	-- when it has the attribute XSF_Glass set to "Normal" or "Bulletproof", or,
	-- with AutoDetect, when it is an anchored pane with the Glass material.
	--   Normal glass breaks after NormalHits rounds (cracking before that) and a
	--   round goes straight through it. Blasts within BlastRadius break it too.
	--   Bulletproof glass stops every round and cracks where it is hit. With
	--   BulletproofHits above 0 it gives way after that many hits.
	-- Broken panes come back after Respawn seconds (0: they stay broken).
	Glass = {
		Enabled         = true,
		AutoDetect      = true,
		NormalHits      = 1,
		BulletproofHits = 0,
		Respawn         = 90,
		BlastRadius     = 14,
		SoundId         = 118987440163311, -- played where a pane breaks (0: silent)
	},

	-- The primary weapon hangs on the player's back while they hold something
	-- else, so other players can see what they carry (new in 2.5).
	BackGun = {
		Enabled = true,
	},

	Stances = {
		Crouch     = true, -- allow crouching
		Prone      = false, -- PÉTARADEURS : pas de position couchée (origine true)
		Lean       = false, -- PÉTARADEURS : pas de penché, Q sert à aller à gauche en AZERTY (origine true)
		LeanAngle  = 22,   -- how far the view tilts when leaning (degrees)
		LeanOffset = 1.1,  -- how far the head moves sideways when leaning (studs)
		-- recoil multiplier in each stance, lower = steadier. Bipod applies
		-- when prone with a bipod attached
		Brace = { Crouch = 0.8, Prone = 0.62, Bipod = 0.42, Slide = 1.25 },
	},

	-- When a player would die they go down first and a teammate can revive them
	Downed = {
		Enabled      = false, -- PÉTARADEURS : on meurt et on réapparaît, pas de joueur à terre (origine true)
		BleedOutTime = 45,    -- seconds before a downed player dies
		ReviveTime   = 5,     -- seconds a teammate holds the revive prompt
		ReviveHealth = 35,    -- health after being revived
		DownedHealth = 40,    -- extra damage a downed player can take before dying
		TeamOnly     = true,  -- only teammates can revive (ignored in games without teams)
		CrawlSpeed   = 2.5,   -- crawling speed while downed
		AllowFiring  = false, -- let downed players shoot
		NPCs         = false, -- NPCs go down too instead of dying straight away
		Drag         = true,  -- teammates can drag a downed player to cover (H / D-pad up)
		DragSpeed    = 6,     -- walking speed while dragging someone
	},

	-- The XSF hotbar along the bottom of the screen and the backpack panel (B)
	Backpack = {
		Hotbar = "Always", -- "Always" = always on screen, "Fade" = only shows when you switch weapons
		HotbarSize = 5,    -- slots on the hotbar (number keys 1 to this). Everything else waits in the backpack (B)
	},

	Damage = {
		FriendlyFire = false, -- teammates can hurt each other
		FriendlyFireDowns = true, -- (3.1) false: a teammate's lethal hit kills outright instead of downing them
		Hitmarkers   = true, -- PÉTARADEURS (origine false) -- show a small marker when your shots land
		-- change any hit before it lands: function(humanoid, amount, info) return newAmount end
		-- info has attacker, zone, weapon, from. Return 0 to cancel the hit
		Modify = nil,
	},

	Audio = {
		Footsteps   = true,  -- XSF's own footstep sounds, which change with the floor material
		StepVolume  = 1,     -- footstep volume multiplier
		RobloxSteps = false, -- also keep Roblox's default running sound
		Ambience    = false, -- PÉTARADEURS : les cartes ont leur propre ambiance (origine true)  -- quiet wind and traffic outdoors, room tone indoors
		CutFade     = nil,   -- seconds a gunshot fades out at its Cut point. nil = picked from the sound's length (0.05 to 0.18)
		Voices      = nil,   -- how many copies of one sound can play over each other. nil = 8
		-- a SoundGroup (or the name of one in SoundService) that XSF's sounds go
		-- under, so your own master volume slider and effects cover XSF too
		ParentGroup = nil,
		-- your own footstep sounds per floor material (Enum.Material names).
		-- Default covers every material you don't list. Example:
		-- StepSets = { Grass = { Ids = { 123, 456 }, Volume = 0.8 }, Metal = { 789 }, Default = { 111, 222 } },
		StepSets = nil,
		-- when every copy of a sound is busy the oldest is reused; it fades out over
		-- this many seconds instead of stopping dead (0 = hard stop)
		StealFade = 0.08,
	},

	-- How grenades, smokes, flashbangs and C4 fly and land. Any weapon can set
	-- these for itself inside its Config's Grenade table, which beats these.
	Throwables = {
		Arc      = 0.12, -- how far above the crosshair a normal throw leaves
		LobArc   = 0.25, -- same for an underarm lob (hold aim while throwing)
		Lift     = 0.12, -- extra upward speed, as a share of the throw speed
		Gravity  = 1,    -- 1 = normal workspace gravity, 0.5 = floaty, 1.5 = drops fast (not C4)
		Bounce   = 0.18, -- 0 = dead stop, 1 = bouncy ball
		Friction = 1.2,  -- grip on the ground, 0 to 2
		Density  = 3,    -- heavier objects shove loose props harder
		Spin     = 12,   -- tumble on the way out
		RollDrag = 0,    -- share of speed lost per second on the ground. 0 = rolls freely, 3 = stops quickly
	},

	-- Controller only: looking slows down a little while an enemy is under the
	-- barrel, and the view eases toward them while the stick moves. Players can
	-- turn it down in Settings > CAMERA (Controller aim assist)
	AimAssist = {
		Enabled  = true,
		Slowdown = 0.55, -- look speed multiplier over a target, lower = stickier
		Pull     = 0.35, -- how strongly the view eases toward a target while the stick moves (0 = off)
		Angle    = 2.5,  -- how close to the barrel a target must be (degrees)
		Range    = 300,  -- furthest a target can be (studs)
	},

	-- Controller vibration when firing
	Rumble = { Enabled = true, Strength = 1 },

	Controls = {
		AimToggle       = false, -- (player) aim is a toggle instead of hold
		SprintToggle    = false, -- (player) sprint is a toggle instead of hold (always toggles on controller)
		LeanToggle      = false, -- (player) lean is a toggle instead of hold
		CrouchToggle    = true,  -- crouch is a toggle
		CrouchHoldProne = true,  -- (player) controller and touch: tap crouch to crouch, hold to go prone
		AutoReload      = true,  -- guns reload by themselves when the magazine runs dry
	},

	-- Default keys. Each action takes a list: keyboard/mouse keys and controller
	-- buttons can be mixed. Players can rebind all of these in the settings menu.
	-- Key names are Roblox KeyCode names (like "F" or "LeftControl"), or
	-- "MouseButton1" / "MouseButton2" / "MouseButton3".
	Keybinds = {
		Fire       = { "MouseButton1", "ButtonR2" },
		Aim        = { "MouseButton2", "ButtonL2" },
		Reload     = { "R", "ButtonX" },
		Sprint     = { "LeftShift", "ButtonL3" },
		Crouch     = { "C", "ButtonB" },
		Prone      = {}, -- PÉTARADEURS : Z = avancer en AZERTY (origine { "Z" })
		LeanLeft   = {}, -- PÉTARADEURS : Q = gauche en AZERTY (origine { "Q" })
		LeanRight  = {}, -- PÉTARADEURS : E sert aux capacités (origine { "E" })
		FireMode   = { "V", "DPadUp" },
		CheckMag   = { "T", "DPadLeft" },
		CheckGear  = { "G", "DPadLeft" }, -- shows the full HUD for a moment
		Inspect    = { "I", "J", "DPadDown" }, -- J too: Studio keeps I and O for itself during Play
		NextWeapon = {},
		PrevWeapon = { "ButtonL1" },
		WeaponWheel = { "ButtonR1" },          -- tap: next weapon, hold: weapon wheel
		Light      = { "L" },
		Laser      = { "K" },
		GearToggle = { "ButtonR3" },     -- controller: cycles light and laser
		ZeroUp     = { "RightBracket" }, -- raise the sight zero on guns that support it
		ZeroDown   = { "LeftBracket" },
		ZoomIn     = {},                 -- variable scopes; the mouse wheel zooms while aiming too
		ZoomOut    = {},
		Settings   = { "P", "DPadRight" },
		Customize  = { "N", "ButtonY" }, -- opens the loadout screen
		Backpack   = { "B", "ButtonSelect" }, -- opens the backpack panel
		Pickup     = { "F", "ButtonY" },     -- picks up guns and ammo on the ground
		Drop       = { "X" },                -- drops the gun in your hands (controller: hold D-pad down)
		Holster    = { "Y" },                -- empty hands, press again to take the gun back out
		ThirdPerson = { "O" },               -- over the shoulder camera and back (Camera.ThirdPerson). Not H: H drags a downed teammate
		QuickLethal   = {}, -- throws your frag, C4 or claymore without switching to it (e.g. { "G", "ButtonL1" })
		QuickTactical = {}, -- same for a flashbang or smoke
		FreeCursor = { "LeftAlt" },          -- hold to free the mouse; clicks go to your UI, not the gun
		Ping       = { "MouseButton3" },     -- mark what you look at for your team (middle mouse)
		Slot1 = { "One" }, Slot2 = { "Two" }, Slot3 = { "Three" }, Slot4 = { "Four" },
		Slot5 = { "Five" }, Slot6 = { "Six" }, Slot7 = { "Seven" }, Slot8 = { "Eight" }, Slot9 = { "Nine" },
	},

	Ballistics = {		Ricochet = true,           -- (V3) rounds glance off hard surfaces at shallow angles
		Penetration = true,        -- (V3) rounds go through walls by thickness, material and calibre
		StudsPerMeter = 1 / 0.28, -- world scale used for bullet drop and speed
		Gravity       = 9.81,     -- bullet gravity in m/s^2 (separate from workspace gravity)
		MaxLife       = 3,        -- seconds a bullet is simulated before it is removed
		MaxRange      = nil,      -- (3.1) the furthest any bullet can go, in studs (nil = no limit). A gun's Fire.MaxRange beats this
	},

	-- XSF's screens. To change how they look, edit the ScreenGuis and the Theme
	-- in ReplicatedStorage.XSF.UI (see UI in the docs)
	UI = {
		TopbarButton = true, -- a settings button in Roblox's top bar, next to Roblox's own
		-- the hip fire crosshair players start with: "Off", "Dot", "Cross",
		-- "Cross + dot", "Circle" or "T". Players tune it in Settings > HUD.
		-- Allowed = false removes it from the game completely
		-- FollowGun: the crosshair sits where the barrel points (players can turn it off)
		Crosshair = { Default = "Cross + dot", -- PÉTARADEURS (origine "Off")
			 Allowed = true, FollowGun = true },
		LowAmmoWarning = true, -- RELOAD / LOW AMMO under the crosshair when the magazine runs low
	},

	-- Ping markers (Ping key, middle mouse by default). Pinging marks what you look
	-- at for your team. A new ping replaces your old one, pinging your own marker
	-- removes it, pinging a teammate's marker gives it a thumbs up.
	Ping = {
		Enabled       = true,
		TeamOnly      = true,  -- only teammates see them (in a game without teams, only you)
		RemoveOnDeath = true,  -- your marker goes away when you die
		Lifetime      = 12,    -- seconds a marker stays
		MaxDistance   = 1000,  -- how far you can ping, in studs
	},

	-- Graphics modes. "Auto" measures each player's frame rate after they spawn and
	-- picks Full, Balanced or Performance for their device. Players can change it in
	-- Settings > EFFECTS. Set Default to "Full", "Balanced" or "Performance" to
	-- start everyone there instead.
	Graphics = {
		Default   = "Auto",
		AdaptDown = true, -- Auto drops one mode if the frame rate stays low for a while
		-- (3.1.1) Roblox's Glass material smears a ghost outline round the first
		-- person gun and arms when glass is behind them. true = while the gun is up
		-- in first person, see-through Glass is drawn as clear plastic on that
		-- player's screen only. false = glass always looks like Roblox glass
		GlassFix = true,
	},

	-- what players on phones and tablets may turn on for themselves (in MOBILE settings)
	Mobile = {
		AutoFire = true, -- fires while the crosshair is on an enemy (players turn it on themselves)
		Gyro     = true, -- turning the phone turns the view
	},

	-- Every 15 minutes each live server sends the XSF site a small performance
	-- summary: server and player frame rates, what XSF itself costs, and errors
	-- from XSF's scripts. Never names, user ids or chat. It is how lag gets found
	-- and fixed in XSF updates. Set to false to turn it off.
	PerformanceReports = false, -- PÉTARADEURS : aucun rapport envoyé au site XSF (la licence, elle, est toujours vérifiée)

	-- XSF Pro and Studio (needs a Pro or Studio account on the XSF site; does
	-- nothing on Free). What this game accepts from your live dashboard. The site
	-- can never run code in your game: only these fixed actions exist.
	Remote = {
		Enabled  = false, -- PÉTARADEURS : pas de tableau de bord XSF à distance (origine true)  -- false: no live servers list, settings, alerts or stats
		Config   = true,  -- apply preset changes to running servers, no restart
		Announce = true,  -- show dashboard announcements as a banner
		Kick     = true,  -- let the dashboard kick a player from a server
		Ban      = true,  -- let the dashboard ban a player (Roblox ban API, game wide)
	},

	-- Anti-cheat. XSF checks every shot, reload, throw and swing on the server
	-- and never kicks or bans on its own. Anything suspicious adds points to a
	-- score per player; listen with XSF.SuspicionChanged in your own script.
	Security = {
		MovementChecks = true,  -- report speed, teleports and flying beyond what XSF allows. Turn off if your game has jetpacks or vehicles XSF can't see
		SuspicionDecay = 1,     -- points drained per second
		LogSuspicion   = false, -- print every report in Output (testing)
	},

	Debug = {
		Overlay    = false, -- shows a performance readout on screen for everyone
		LogRejects = false, -- prints why the server refused a shot or reload (testing anti-cheat)
		LogDamage  = false, -- (3.1.1) prints why a hit did no damage (team, ForceField, Damage.Modify, armour...)
	},
}
