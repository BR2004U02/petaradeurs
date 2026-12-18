-- HK MP7A2, 4.6x30. Tiny, fast and flat, the round punches through soft armor.
return {
	Class = "SMG",
	Fire = { RPM = 950, Modes = { "Auto", "Semi" }, MuzzleVelocity = 735, TracerEvery = 4 },
	Ammo = { Magazine = 40, Reserve = 160, Chamber = true },
	Damage = { Head = 96, Torso = 33, Limb = 23, FalloffStart = 70, FalloffEnd = 230 },
	Handling = {
		-- short guns sit further forward and higher at the hip, or the low carry hides them
		HipOffset = CFrame.new(0.07, 0.06, -0.95), Mass = 1.9, AimTime = 0.2, AimFov = 62, EyeRelief = 0.6,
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
	Recoil = { Pitch = { 1.2, 1.7 }, Yaw = { -0.8, 0.8 }, Roll = { -1.2, 1.2 }, Back = 0.08, Shake = 0.9,
		Kick = 0.6, Climb = { 0.2, 0.32 }, ClimbYaw = { -0.16, 0.16 } },
	Sway = { InertiaGain = 0.013, InertiaSpring = { 5.4, 0.45 } },
	SlideTravel = CFrame.new(0, 0, -0.18),
	Attachments = {},
	-- fire sound: takes from Roblox's free audio library, tuned for this gun
	Sounds = { Fire = 74343703436068, FireSuppressed = 73531376947351, Volume = 0.95 },
}
