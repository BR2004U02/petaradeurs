-- FN P90, 5.7x28. Bullpup with a 50 round top magazine and very little kick.
return {
	Class = "SMG",
	Fire = { RPM = 900, Modes = { "Auto", "Semi" }, MuzzleVelocity = 715, TracerEvery = 4 },
	Ammo = { Magazine = 50, Reserve = 150, Chamber = true },
	Damage = { Head = 92, Torso = 31, Limb = 22, FalloffStart = 65, FalloffEnd = 220 },
	Handling = { Mass = 2.6, AimTime = 0.22, AimFov = 58, EyeRelief = 0.55, ReloadSpeed = 0.9,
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
	Recoil = { Pitch = { 1, 1.45 }, Yaw = { -0.7, 0.7 }, Roll = { -1, 1 }, Back = 0.07, Shake = 0.8,
		Kick = 0.55, Climb = { 0.16, 0.28 }, ClimbYaw = { -0.14, 0.14 } },
	Sway = { InertiaGain = 0.013, InertiaSpring = { 5.2, 0.45 } },
	SlideTravel = CFrame.new(0, 0, -0.15),
	Attachments = {},
	-- fire sound: takes from Roblox's free audio library, tuned for this gun
	Sounds = { Fire = { 9114729252, 9114728793 }, Pitch = 1.12, Volume = 0.88 },
}
