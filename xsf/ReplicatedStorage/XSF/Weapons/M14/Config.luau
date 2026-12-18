-- Springfield M14, 7.62x51. Wood stock battle rifle, best on semi.
return {
	Class = "Rifle",
	Fire = { RPM = 700, Modes = { "Semi", "Auto" }, MuzzleVelocity = 850, TracerEvery = 3 , Zero = 100, ZeroSteps = { 100, 200, 300, 400, 500, 600 } },
	Ammo = { Magazine = 20, Reserve = 80, Chamber = true },
	Damage = { Head = 185, Torso = 72, Limb = 46, FalloffStart = 150, FalloffEnd = 500 },
	Handling = { Mass = 4.5, AimTime = 0.3, AimFov = 58,
		-- inspect keyframes: turn (degrees pitch, yaw, roll), move (studs) and hold (seconds)
		Inspect = {
			{ Rot = Vector3.new(-2.1, 16.8, 3.5), Pos = Vector3.new(-0.07, 0.04, -0.11), Hold = 0.45 },
			{ Rot = Vector3.new(-6, 48, 10), Pos = Vector3.new(-0.3, 0.18, -0.5), Hold = 1.05 },
			{ Rot = Vector3.new(-15, 55, -2), Pos = Vector3.new(-0.32, 0.22, -0.52), Hold = 0.75 },
			{ Rot = Vector3.new(6, 34, -4), Pos = Vector3.new(-0.26, 0.26, -0.55), Hold = 0.5 },
			{ Rot = Vector3.new(12, -24, -38), Pos = Vector3.new(-0.14, 0.22, -0.42), Hold = 1.05 },
			{ Rot = Vector3.new(-16, -9.6, -17.1), Pos = Vector3.new(-0.1, 0.16, -0.3), Hold = 0.8 },
			{ Rot = Vector3.new(8, 8, 18), Pos = Vector3.new(-0.05, 0, -0.14), Hold = 0.65 },
			{ Rot = Vector3.new(0, 0, 0), Pos = Vector3.new(0, 0, 0), Hold = 0.45 },
		},
	},
	Recoil = { Pitch = { 3.6, 4.5 }, Yaw = { -1.8, 1.8 }, Roll = { -2, 2 }, Back = 0.15, Shake = 1.3,
		Kick = 1.45, Climb = { 0.6, 0.85 }, ClimbYaw = { -0.38, 0.38 } },
	SlideTravel = CFrame.new(0, 0, -0.4),
	Attachments = {},
	Sounds = { Fire = { 9114727561, 9114726684, 9114727096 }, Pitch = 0.87, Volume = 1.1 },
}
