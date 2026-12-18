-- Accuracy International AWM, .338 Lapua Magnum. One hit to the chest drops most targets.
return {
	Class = "Sniper",
	Fire = { RPM = 40, Modes = { "Bolt" }, MuzzleVelocity = 936, TracerEvery = 0, Dispersion = 0.008, Zero = 200, ZeroSteps = { 100, 200, 300, 400, 600, 800, 1000 } },
	Ammo = { Magazine = 5, Reserve = 25, Chamber = false },
	Damage = { Head = 400, Torso = 150, Limb = 100, FalloffStart = 800, FalloffEnd = 2000, MinMultiplier = 0.85 },
	Handling = {
		-- where the right hand works the bolt (handle space), the bolt's turn and pull
		Bolt = { Knob = Vector3.new(0.19, 0.27, 0.04), Axis = 0.33, Lift = 60, Travel = 0.32 }, Mass = 6.5, AimTime = 0.5, AimFov = 45,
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
	Recoil = { Pitch = { 7.5, 9 }, Yaw = { -1.8, 1.8 }, Roll = { -3.5, 3.5 }, Back = 0.35, Rise = 0.06, Shake = 0.9,
		RotSpring = { 4.6, 0.4 }, Kick = 2.8, Climb = { 2.2, 2.8 }, ClimbYaw = { -0.5, 0.5 }, Recovery = 0.7 },
	Sway = { InertiaMax = 10, InertiaGain = 0.024, BreathAmount = 0.5 },
	SlideTravel = CFrame.new(0, 0, -0.22),
	Attachments = { Sight = "PM II", UnderBarrel = "Bipod" },
}
