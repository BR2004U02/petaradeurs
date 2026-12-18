-- Thompson M1928, .45 ACP. The Tommy gun.
return {
	Class = "SMG",
	Fire = { RPM = 700, Modes = { "Auto", "Semi" }, MuzzleVelocity = 285, TracerEvery = 3 },
	Ammo = { Magazine = 30, Reserve = 120, Chamber = true },
	Damage = { Head = 118, Torso = 40, Limb = 28, FalloffStart = 45, FalloffEnd = 170 },
	Handling = {
		-- short guns sit further forward and higher at the hip, or the low carry hides them
		HipOffset = CFrame.new(0.07, 0.04, -0.85), Mass = 4.9, AimTime = 0.26, AimFov = 62,
		-- inspect keyframes: turn (degrees pitch, yaw, roll), move (studs) and hold (seconds)
		Inspect = {
			{ Rot = Vector3.new(-2.8, 18.2, 4.2), Pos = Vector3.new(-0.06, 0.04, -0.09), Hold = 0.45 },
			{ Rot = Vector3.new(-8, 52, 12), Pos = Vector3.new(-0.26, 0.18, -0.42), Hold = 1.05 },
			{ Rot = Vector3.new(-17, 59, 0), Pos = Vector3.new(-0.28, 0.22, -0.44), Hold = 0.75 },
			{ Rot = Vector3.new(8, 36, -6), Pos = Vector3.new(-0.22, 0.26, -0.45), Hold = 0.5 },
			{ Rot = Vector3.new(14, -26, -40), Pos = Vector3.new(-0.12, 0.22, -0.36), Hold = 1.05 },
			{ Rot = Vector3.new(-16, -10.4, -18), Pos = Vector3.new(-0.09, 0.16, -0.26), Hold = 0.8 },
			{ Rot = Vector3.new(8, 8, 18), Pos = Vector3.new(-0.05, 0, -0.12), Hold = 0.65 },
			{ Rot = Vector3.new(0, 0, 0), Pos = Vector3.new(0, 0, 0), Hold = 0.45 },
		},
	},
	Recoil = { Pitch = { 1.5, 2.1 }, Yaw = { -0.9, 0.9 }, Roll = { -1.3, 1.3 }, Back = 0.09, Shake = 0.95,
		Kick = 0.75, Climb = { 0.26, 0.4 }, ClimbYaw = { -0.2, 0.2 } },
	Sway = { InertiaGain = 0.013, InertiaSpring = { 5.3, 0.45 } },
	SlideTravel = CFrame.new(0, 0, -0.3),
	Attachments = {},
	Sounds = { Fire = { 9114729252, 9114728793 }, Pitch = 0.86, Volume = 1.06 },
}
