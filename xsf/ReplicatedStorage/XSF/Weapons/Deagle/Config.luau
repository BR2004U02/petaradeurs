-- Desert Eagle Mark XIX, .50 AE. Gas operated hand cannon: huge hits, huge kick.
return {
	Class = "Pistol",
	Fire = { RPM = 200, Modes = { "Semi" }, MuzzleVelocity = 470, TracerEvery = 0 },
	Ammo = { Magazine = 7, Reserve = 35, Chamber = true },
	Damage = { Head = 190, Torso = 70, Limb = 45, FalloffStart = 50, FalloffEnd = 200 },
	Handling = { InspectStyle = "Strip", Mass = 2.0, AimTime = 0.24, AimFov = 66, HipPivot = Vector3.new(0.15, -0.6, -0.6), HipOffset = CFrame.new(0.14, 0.02, -0.45),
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
	Recoil = { Pitch = { 9, 11 }, Yaw = { -2.5, 2.5 }, Roll = { -6, 6 }, Back = 0.3, Rise = 0.12, Shake = 1.0,
		RotSpring = { 6, 0.4 }, Kick = 2.6, Climb = { 2.2, 2.8 }, ClimbYaw = { -0.6, 0.6 }, Recovery = 0.5 },
	Sway = { InertiaGain = 0.012, InertiaMax = 5, InertiaSpring = { 5.6, 0.5 }, LeadMax = 4 },
	SlideTravel = CFrame.new(0, 0, -0.2),
	SlideLock = true,
	ShellSize = 1.3,
	-- .50 AE report from the Roblox audio library (public)
	Sounds = { Fire = 128736498931696, FireThird = 128736498931696, Cut = 0.9, Volume = 1.1, Pitch = 0.9 },
}
