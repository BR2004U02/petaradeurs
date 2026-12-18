-- Benelli M1014, 12 gauge. Semi-auto: eight pellets every time you pull the trigger.
return {
	Class = "Shotgun",
	Fire = { RPM = 220, Modes = { "Semi" }, Pellets = 8, PelletSpread = 3.4, MuzzleVelocity = 400, TracerEvery = 0 },
	Ammo = { Magazine = 7, Reserve = 28, Chamber = false },
	Damage = { Head = 52, Torso = 24, Limb = 14, FalloffStart = 22, FalloffEnd = 80, MinMultiplier = 0.25 },
	Handling = { Mass = 3.8, AimTime = 0.3, AimFov = 64,
		-- inspect keyframes: turn (degrees pitch, yaw, roll), move (studs) and hold (seconds)
		Inspect = {
			{ Rot = Vector3.new(-2.1, 15.4, 3.5), Pos = Vector3.new(-0.07, 0.04, -0.13), Hold = 0.45 },
			{ Rot = Vector3.new(-6, 44, 10), Pos = Vector3.new(-0.32, 0.16, -0.6), Hold = 1.05 },
			{ Rot = Vector3.new(-15, 51, -2), Pos = Vector3.new(-0.34, 0.2, -0.62), Hold = 0.75 },
			{ Rot = Vector3.new(4, 30, -4), Pos = Vector3.new(-0.28, 0.24, -0.62), Hold = 0.5 },
			{ Rot = Vector3.new(10, -20, -34), Pos = Vector3.new(-0.16, 0.2, -0.5), Hold = 1.05 },
			{ Rot = Vector3.new(-16, -8, -15.3), Pos = Vector3.new(-0.12, 0.14, -0.36), Hold = 0.8 },
			{ Rot = Vector3.new(8, 8, 18), Pos = Vector3.new(-0.06, 0, -0.17), Hold = 0.65 },
			{ Rot = Vector3.new(0, 0, 0), Pos = Vector3.new(0, 0, 0), Hold = 0.45 },
		},
	},
	Recoil = { Pitch = { 6, 7.5 }, Yaw = { -2, 2 }, Roll = { -4, 4 }, Back = 0.3, Rise = 0.07, Shake = 1.3,
		RotSpring = { 5.5, 0.4 }, Kick = 2.6, Climb = { 1.3, 1.8 }, ClimbYaw = { -0.5, 0.5 }, Recovery = 0.55 },
	ShellInsert = true,
	ShellColor = Color3.fromRGB(150, 30, 26),
	ShellSize = Vector3.new(0.3, 0.12, 0.12),
	SlideTravel = CFrame.new(0, 0, -0.25),
	Attachments = {},
	-- fire sound: takes from Roblox's free audio library, tuned for this gun
	Sounds = { Pitch = 1.04 },
}
