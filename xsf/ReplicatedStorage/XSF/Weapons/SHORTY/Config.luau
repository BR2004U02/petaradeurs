-- Serbu Super-Shorty, 12 gauge. Three shells in a gun that fits in a bag.
return {
	Class = "Shotgun",
	Fire = { RPM = 70, Modes = { "Pump" }, Pellets = 8, PelletSpread = 3.2, MuzzleVelocity = 400, TracerEvery = 0 },
	Ammo = { Magazine = 3, Reserve = 18, Chamber = false },
	Damage = { Head = 62, Torso = 29, Limb = 17, FalloffStart = 25, FalloffEnd = 90, MinMultiplier = 0.25 },
	Handling = { Mass = 3.6, AimTime = 0.3, AimFov = 64,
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
	Recoil = { Pitch = { 7, 9 }, Yaw = { -2, 2 }, Roll = { -5, 5 }, Back = 0.35, Rise = 0.08, Shake = 1.4,
		RotSpring = { 5.5, 0.4 }, Kick = 3, Climb = { 1.6, 2.2 }, ClimbYaw = { -0.5, 0.5 }, Recovery = 0.6 },
	ShellInsert = true,
	ShellColor = Color3.fromRGB(150, 30, 26),
	ShellSize = Vector3.new(0.3, 0.12, 0.12),
	SlideTravel = CFrame.new(0, 0, -0.2),
}
