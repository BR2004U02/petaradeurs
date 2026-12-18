-- Glock 17, 9x19. Light polymer frame, low bore axis, flat shooting and fast to recover.
return {
	Class = "Pistol",
	Fire = { RPM = 480, Modes = { "Semi" }, MuzzleVelocity = 375, TracerEvery = 0 },
	Ammo = { Magazine = 17, Reserve = 68, Chamber = true },
	Damage = { Head = 80, Torso = 28, Limb = 19, FalloffStart = 35, FalloffEnd = 140 },
	Handling = { InspectStyle = "Strip", Mass = 0.75, AimTime = 0.16, AimFov = 68, HipPivot = Vector3.new(0.15, -0.6, -0.6), HipOffset = CFrame.new(0.14, 0.02, -0.45),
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
	Recoil = { Pitch = { 4, 5.5 }, Yaw = { -1.3, 1.3 }, Roll = { -3.5, 3.5 }, Back = 0.17, Rise = 0.05, Shake = 0.6,
		RotSpring = { 8.5, 0.42 }, Kick = 1.35, Climb = { 0.8, 1.1 }, ClimbYaw = { -0.3, 0.3 }, Recovery = 0.6 },
	Sway = { InertiaGain = 0.01, InertiaMax = 4.5, InertiaSpring = { 6.2, 0.5 }, LeadMax = 4 },
	SlideTravel = CFrame.new(0, 0, -0.16),
	SlideLock = true,
}
