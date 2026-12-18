-- FN Five-seveN, 5.7x28. Twenty rounds, light recoil, goes through vests.
return {
	Class = "Pistol",
	Fire = { RPM = 480, Modes = { "Semi" }, MuzzleVelocity = 650, TracerEvery = 0 },
	Ammo = { Magazine = 20, Reserve = 80, Chamber = true },
	Damage = { Head = 96, Torso = 34, Limb = 24, FalloffStart = 60, FalloffEnd = 200 },
	Handling = { InspectStyle = "Strip", Mass = 1, AimTime = 0.2, AimFov = 66, HipPivot = Vector3.new(0.15, -0.6, -0.6), HipOffset = CFrame.new(0.14, 0.02, -0.45),
		-- inspect keyframes: turn (degrees pitch, yaw, roll), move (studs) and hold (seconds)
		Inspect = {
			{ Rot = Vector3.new(-2.1, 20.3, 5.6), Pos = Vector3.new(-0.05, 0.04, -0.07), Hold = 0.45 },
			{ Rot = Vector3.new(-6, 58, 16), Pos = Vector3.new(-0.22, 0.18, -0.34), Hold = 1.05 },
			{ Rot = Vector3.new(-15, 65, 4), Pos = Vector3.new(-0.24, 0.22, -0.36), Hold = 0.75 },
			{ Rot = Vector3.new(-14, 74, 30), Pos = Vector3.new(-0.24, 0.24, -0.34), Hold = 0.5 },
			{ Rot = Vector3.new(8, -38, -54), Pos = Vector3.new(-0.08, 0.22, -0.32), Hold = 1.05 },
			{ Rot = Vector3.new(-16, -15.2, -24.3), Pos = Vector3.new(-0.06, 0.16, -0.23), Hold = 0.8 },
			{ Rot = Vector3.new(8, 8, 18), Pos = Vector3.new(-0.04, 0, -0.1), Hold = 0.65 },
			{ Rot = Vector3.new(0, 0, 0), Pos = Vector3.new(0, 0, 0), Hold = 0.45 },
		},
	},
	Recoil = { Pitch = { 4.5, 5.8 }, Yaw = { -1.5, 1.5 }, Roll = { -3.5, 3.5 }, Back = 0.18, Rise = 0.07, Shake = 0.85,
		RotSpring = { 6.5, 0.42 }, Kick = 1.5, Climb = { 0.9, 1.3 }, ClimbYaw = { -0.4, 0.4 }, Recovery = 0.42 },
	SlideTravel = CFrame.new(0, 0, -0.16),
	SlideLock = true,
	Attachments = {},
	Sounds = { Fire = { 9114729252, 9114728793 }, Pitch = 1.1, Volume = 0.9, FireSuppressed = 9117399029 },
}
