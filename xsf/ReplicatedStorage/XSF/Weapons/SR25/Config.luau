-- Knight's SR-25, 7.62x51. Semi-auto marksman rifle, twenty rounds.
return {
	Class = "Sniper",
	Fire = { RPM = 300, Modes = { "Semi" }, MuzzleVelocity = 830, TracerEvery = 0, Dispersion = 0.01, Zero = 100, ZeroSteps = { 100, 200, 300, 400, 600, 800, 1000 } },
	Ammo = { Magazine = 20, Reserve = 60, Chamber = true },
	Damage = { Head = 280, Torso = 100, Limb = 67, FalloffStart = 600, FalloffEnd = 1500, MinMultiplier = 0.8 },
	Handling = { InspectStyle = "AR", Mass = 4.3, AimTime = 0.42, AimFov = 45,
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
	Recoil = { Pitch = { 5, 6.2 }, Yaw = { -1.4, 1.4 }, Roll = { -2.5, 2.5 }, Back = 0.24, Rise = 0.05, Shake = 1,
		RotSpring = { 5, 0.42 }, Kick = 2, Climb = { 1.4, 1.9 }, ClimbYaw = { -0.4, 0.4 }, Recovery = 0.55 },
	Sway = { InertiaMax = 9, InertiaGain = 0.022, BreathAmount = 0.45 },
	SlideTravel = CFrame.new(0, 0, -0.3),
	Attachments = { Sight = "PM II" },
	-- fire sound: takes from Roblox's free audio library, tuned for this gun
	Sounds = { Fire = { 9118173739, 9118173988, 9118173999, 9118173992, 9118174272, 9118174270, 9118174271, 9118174539 }, Pitch = 1.18, Volume = 0.9, Cut = 0.9 },
}
