-- AKS-74U, 5.45x39. The short Krinkov: loud, fast and a little wild.
return {
	Class = "Rifle",
	Fire = { RPM = 700, Modes = { "Auto", "Semi" }, MuzzleVelocity = 735, TracerEvery = 3 },
	Ammo = { Magazine = 30, Reserve = 120, Chamber = true },
	Damage = { Head = 138, Torso = 50, Limb = 34 },
	Handling = { InspectStyle = "AK", Mass = 2.7, AimTime = 0.3, AimFov = 62,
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
	Recoil = { Pitch = { 2.8, 3.6 }, Yaw = { -1.5, 1.5 }, Roll = { -1.8, 1.8 }, Back = 0.12, Shake = 1.15,
		Kick = 1.2, Climb = { 0.5, 0.72 }, ClimbYaw = { -0.34, 0.34 } },
	Sway = { InertiaGain = 0.013, InertiaSpring = { 5.3, 0.45 } },
	SlideTravel = CFrame.new(0, 0, -0.36),
	Attachments = {},
	Sounds = { Fire = { 9114727561, 9114726684, 9114727096 }, Pitch = 1.08, Volume = 1.06 },
}
