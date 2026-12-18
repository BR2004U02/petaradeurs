-- USP, .45 pistol. Snappy flip, quick recovery, very little mass.
return {
	Class = "Pistol",
	Fire = { RPM = 450, Modes = { "Semi" }, MuzzleVelocity = 270, TracerEvery = 0 },
	Ammo = { Magazine = 12, Reserve = 60, Chamber = true },
	Damage = { Head = 90, Torso = 32, Limb = 22, FalloffStart = 40, FalloffEnd = 150 },
	Handling = { InspectStyle = "Strip", Mass = 0.9, AimTime = 0.18, AimFov = 68, HipPivot = Vector3.new(0.15, -0.6, -0.6), HipOffset = CFrame.new(0.14, 0.02, -0.45),
		-- inspect keyframes: turn (degrees pitch, yaw, roll), move (studs) and hold (seconds)
		Inspect = {
			{ Rot = Vector3.new(-2.8, 21.7, 6.3), Pos = Vector3.new(-0.05, 0.04, -0.07), Hold = 0.45 },
			{ Rot = Vector3.new(-8, 62, 18), Pos = Vector3.new(-0.22, 0.2, -0.32), Hold = 1.05 },
			{ Rot = Vector3.new(-17, 69, 6), Pos = Vector3.new(-0.24, 0.24, -0.34), Hold = 0.75 },
			{ Rot = Vector3.new(-16, 78, 32), Pos = Vector3.new(-0.24, 0.26, -0.32), Hold = 0.5 },
			{ Rot = Vector3.new(10, -42, -58), Pos = Vector3.new(-0.08, 0.24, -0.3), Hold = 1.05 },
			{ Rot = Vector3.new(-16, -16.8, -26.1), Pos = Vector3.new(-0.06, 0.17, -0.22), Hold = 0.8 },
			{ Rot = Vector3.new(8, 8, 18), Pos = Vector3.new(-0.04, 0, -0.09), Hold = 0.65 },
			{ Rot = Vector3.new(0, 0, 0), Pos = Vector3.new(0, 0, 0), Hold = 0.45 },
		},
	},
	Recoil = { Pitch = { 5, 6.5 }, Yaw = { -1.5, 1.5 }, Roll = { -4, 4 }, Back = 0.2, Rise = 0.06, Shake = 0.7,
		RotSpring = { 8, 0.42 }, Kick = 1.6, Climb = { 0.9, 1.3 }, ClimbYaw = { -0.3, 0.3 }, Recovery = 0.55 },
	Sway = { InertiaGain = 0.011, InertiaMax = 5, InertiaSpring = { 6, 0.5 }, LeadMax = 4 },
	SlideTravel = CFrame.new(0, 0, -0.3),
	SlideLock = true,
}
