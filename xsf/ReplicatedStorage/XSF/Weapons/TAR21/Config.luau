-- IWI Tavor TAR-21, 5.56. Short bullpup with a long barrel.
return {
	Class = "Rifle",
	Fire = { RPM = 850, Modes = { "Auto", "Semi" }, MuzzleVelocity = 910, TracerEvery = 3 },
	Ammo = { Magazine = 30, Reserve = 120, Chamber = true },
	Damage = { Head = 140, Torso = 52, Limb = 35 },
	Handling = {
		-- short guns sit further forward and higher at the hip, or the low carry hides them
		HipOffset = CFrame.new(0.07, 0.04, -0.95), Mass = 3.3, AimTime = 0.3, AimFov = 60,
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
	Recoil = { Pitch = { 2.2, 2.9 }, Yaw = { -1.1, 1.1 }, Roll = { -1.5, 1.5 }, Back = 0.1, Shake = 1,
		Kick = 0.95, Climb = { 0.34, 0.5 }, ClimbYaw = { -0.24, 0.24 } },
	SlideTravel = CFrame.new(0, 0, -0.3),
	Attachments = { Sight = "Reflex" }, -- no iron sights on a Tavor
	Sounds = { Fire = { 9114727561, 9114726684, 9114727096 }, Pitch = 1.06, Volume = 0.98 },
}
