-- KRISS Vector, .45 ACP. Very fast cyclic, the recoil system keeps it flat.
return {
	Class = "SMG",
	Fire = { RPM = 1100, Modes = { "Auto", "Semi" }, MuzzleVelocity = 290, TracerEvery = 4 },
	Ammo = { Magazine = 25, Reserve = 100, Chamber = true },
	Damage = { Head = 110, Torso = 38, Limb = 26, FalloffStart = 50, FalloffEnd = 180 },
	Handling = { Mass = 2.7, AimTime = 0.22, AimFov = 62,
		-- the Vector is short: the support hand holds the front of the frame, behind the muzzle
		LeftHandShift = Vector3.new(0, 0, 0.42),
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
	Recoil = { Pitch = { 1.1, 1.6 }, Yaw = { -0.8, 0.8 }, Roll = { -1, 1 }, Back = 0.08, Shake = 0.9,
		Kick = 0.6, Climb = { 0.18, 0.3 }, ClimbYaw = { -0.15, 0.15 } },
	Sway = { InertiaGain = 0.014, InertiaSpring = { 5.2, 0.45 } },
	SlideTravel = CFrame.new(0, 0, -0.25),
	Attachments = {},
}
