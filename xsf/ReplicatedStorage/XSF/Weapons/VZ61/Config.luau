-- Skorpion vz. 61, .32 ACP. Tiny machine pistol, very easy to control.
return {
	Class = "SMG",
	Fire = { RPM = 850, Modes = { "Auto", "Semi" }, MuzzleVelocity = 400, TracerEvery = 4 },
	Ammo = { Magazine = 20, Reserve = 100, Chamber = true },
	Damage = { Head = 92, Torso = 30, Limb = 21, FalloffStart = 60, FalloffEnd = 200 },
	Handling = { Mass = 2.6, AimTime = 0.24, AimFov = 62,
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
	Recoil = { Pitch = { 1.6, 2.2 }, Yaw = { -1, 1 }, Roll = { -1.5, 1.5 }, Back = 0.1, Shake = 1.1,
		Kick = 0.8, Climb = { 0.28, 0.45 }, ClimbYaw = { -0.2, 0.2 } },
	Sway = { InertiaGain = 0.014, InertiaSpring = { 5.2, 0.45 } },
	SlideTravel = CFrame.new(0, 0, -0.3),
	Attachments = { Barrel = "Suppressor", Other = "Flashlight" },
}
