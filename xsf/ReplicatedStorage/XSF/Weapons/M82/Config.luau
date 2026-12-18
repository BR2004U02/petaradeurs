-- Barrett M82A1, .50 BMG. Semi-auto anti-materiel rifle. Nothing walks away from a hit.
return {
	Class = "Sniper",
	Fire = { RPM = 120, Modes = { "Semi" }, MuzzleVelocity = 853, TracerEvery = 0, Dispersion = 0.008, Zero = 200, ZeroSteps = { 100, 200, 300, 400, 600, 800, 1000, 1500 } },
	Ammo = { Magazine = 10, Reserve = 30, Chamber = true },
	Damage = { Head = 500, Torso = 190, Limb = 120, FalloffStart = 1000, FalloffEnd = 2500, MinMultiplier = 0.9 },
	Handling = { Mass = 13, AimTime = 0.6, AimFov = 45,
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
	Recoil = { Pitch = { 8.5, 10 }, Yaw = { -2, 2 }, Roll = { -4, 4 }, Back = 0.4, Rise = 0.08, Shake = 1.4,
		RotSpring = { 4.4, 0.4 }, Kick = 3.2, Climb = { 2.4, 3 }, ClimbYaw = { -0.6, 0.6 }, Recovery = 0.8 },
	Sway = { InertiaMax = 11, InertiaGain = 0.026, BreathAmount = 0.5 },
	SlideTravel = CFrame.new(0, 0, -0.45),
	Attachments = { Sight = "PM II", UnderBarrel = "Bipod" },
	Sounds = { Fire = { 9118173739, 9118173988, 9118173999, 9118173992, 9118174272, 9118174270, 9118174271, 9118174539 }, Pitch = 0.95, Volume = 1.2 },
}
