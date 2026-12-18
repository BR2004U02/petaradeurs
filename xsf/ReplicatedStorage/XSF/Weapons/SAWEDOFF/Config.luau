-- Sawed-off double barrel, 12 gauge. Two shells, both barrels mean it.
return {
	Class = "Shotgun",
	Feed = "Breech",
	Fire = { RPM = 400, Modes = { "Semi" }, Pellets = 8, PelletSpread = 3.4, MuzzleVelocity = 400, TracerEvery = 0 },
	Ammo = { Magazine = 2, Reserve = 24, Chamber = false },
	Damage = { Head = 66, Torso = 31, Limb = 18, FalloffStart = 18, FalloffEnd = 70, MinMultiplier = 0.2 },
	Handling = { Load = { Swing = 38, Move = Vector3.new(0.1, -0.1, -0.45), Rot = Vector3.new(-6, -10, -24) }, Mass = 3.4, AimTime = 0.3, AimFov = 64,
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
	Recoil = { Pitch = { 6.5, 8.5 }, Yaw = { -2, 2 }, Roll = { -4.5, 4.5 }, Back = 0.32, Rise = 0.08, Shake = 1.35,
		RotSpring = { 5.5, 0.4 }, Kick = 2.8, Climb = { 1.5, 2 }, ClimbYaw = { -0.5, 0.5 }, Recovery = 0.6 },
	ShellColor = Color3.fromRGB(150, 30, 26),
	ShellSize = Vector3.new(0.3, 0.12, 0.12),
	SlideTravel = CFrame.new(0, 0, -0.25),
	Attachments = {},
	Sounds = { Pitch = 0.93, Volume = 1.12 },
}
