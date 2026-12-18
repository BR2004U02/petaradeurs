-- HK UMP45, .45 ACP. Slower cyclic than most SMGs, but every hit counts.
return {
	Class = "SMG",
	Fire = { RPM = 600, Modes = { "Auto", "Semi" }, MuzzleVelocity = 285, TracerEvery = 4 },
	Ammo = { Magazine = 25, Reserve = 100, Chamber = true },
	Damage = { Head = 118, Torso = 40, Limb = 28, FalloffStart = 45, FalloffEnd = 170 },
	Handling = { Mass = 2.5, AimTime = 0.23, AimFov = 62, EyeRelief = 0.6,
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
	Recoil = { Pitch = { 1.7, 2.3 }, Yaw = { -1, 1 }, Roll = { -1.5, 1.5 }, Back = 0.1, Shake = 1,
		Kick = 0.85, Climb = { 0.3, 0.46 }, ClimbYaw = { -0.22, 0.22 } },
	Sway = { InertiaGain = 0.014, InertiaSpring = { 5.2, 0.45 } },
	SlideTravel = CFrame.new(0, 0, -0.28),
	Attachments = {},
	-- fire sound: takes from Roblox's free audio library, tuned for this gun
	Sounds = { Fire = { 9114729252, 9114728793 }, Pitch = 0.88, Volume = 1.02 },
}
