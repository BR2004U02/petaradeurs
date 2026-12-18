-- Mosin-Nagant M91, 7.62x54R. Long, heavy and very accurate.
return {
	Feed = "Stripper", -- loaded from the top with five round stripper clips through the open bolt
	Class = "Sniper",
	Fire = { RPM = 45, Modes = { "Bolt" }, MuzzleVelocity = 865, TracerEvery = 0, Dispersion = 0.01, Zero = 100, ZeroSteps = { 100, 200, 300, 400, 600, 800 } },
	Ammo = { Magazine = 5, Reserve = 30, Chamber = false },
	Damage = { Head = 300, Torso = 112, Limb = 74, FalloffStart = 500, FalloffEnd = 1200, MinMultiplier = 0.8 },
	Handling = {
		-- where the right hand works the bolt (handle space), the bolt's turn and pull
		Bolt = { Knob = Vector3.new(0.085, 0.225, -0.35), Axis = 0.2, Lift = 90, Travel = 0.28 }, Mass = 4.2, AimTime = 0.42, AimFov = 52,
		-- inspect keyframes: turn (degrees pitch, yaw, roll), move (studs) and hold (seconds)
		Inspect = {
			{ Rot = Vector3.new(-1.4, 11.2, 2.1), Pos = Vector3.new(-0.09, 0.02, -0.23), Hold = 0.45 },
			{ Rot = Vector3.new(-4, 32, 6), Pos = Vector3.new(-0.42, 0.1, -1.05), Hold = 1.05 },
			{ Rot = Vector3.new(-13, 39, -6), Pos = Vector3.new(-0.44, 0.14, -1.07), Hold = 0.75 },
			{ Rot = Vector3.new(4, 20, -6), Pos = Vector3.new(-0.36, 0.18, -1.05), Hold = 0.5 },
			{ Rot = Vector3.new(8, -14, -28), Pos = Vector3.new(-0.24, 0.18, -0.9), Hold = 1.05 },
			{ Rot = Vector3.new(-16, -5.6, -12.6), Pos = Vector3.new(-0.17, 0.13, -0.65), Hold = 0.8 },
			{ Rot = Vector3.new(8, 8, 18), Pos = Vector3.new(-0.08, 0, -0.29), Hold = 0.65 },
			{ Rot = Vector3.new(0, 0, 0), Pos = Vector3.new(0, 0, 0), Hold = 0.45 },
		},
	},
	Recoil = { Pitch = { 6.5, 8 }, Yaw = { -1.6, 1.6 }, Roll = { -3, 3 }, Back = 0.3, Rise = 0.06, Shake = 0.9,
		RotSpring = { 4.8, 0.4 }, Kick = 2.4, Climb = { 1.8, 2.4 }, ClimbYaw = { -0.45, 0.45 }, Recovery = 0.65 },
	Sway = { InertiaMax = 9, InertiaGain = 0.022, BreathAmount = 0.45 },
	SlideTravel = CFrame.new(0, 0, -0.3),
	Attachments = {},
	Sounds = { Fire = { 9118173739, 9118173988, 9118173999, 9118173992, 9118174272, 9118174270, 9118174271, 9118174539 }, Pitch = 1.2, Volume = 0.88, Cut = 0.95 },
}
