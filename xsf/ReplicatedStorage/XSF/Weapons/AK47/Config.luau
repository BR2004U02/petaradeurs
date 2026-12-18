-- AK-47, 7.62x39. Hits hard and climbs hard, slower cyclic than the ARs.
return {
	Class = "Rifle",
	Fire = { RPM = 600, Modes = { "Auto", "Semi" }, MuzzleVelocity = 715, TracerEvery = 3 },
	Ammo = { Magazine = 30, Reserve = 90, Chamber = true },
	Damage = { Head = 170, Torso = 68, Limb = 42 },
	Handling = { InspectStyle = "AK", Mass = 3.9, AimTime = 0.32, AimFov = 60,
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
	Recoil = { Pitch = { 3.2, 4.2 }, Yaw = { -1.6, 1.6 }, Roll = { -2, 2 }, Back = 0.14, Shake = 1.2,
		Kick = 1.3, Climb = { 0.55, 0.8 }, ClimbYaw = { -0.35, 0.35 } },
	SlideTravel = CFrame.new(0, 0, -0.45),
	Attachments = {},
}
