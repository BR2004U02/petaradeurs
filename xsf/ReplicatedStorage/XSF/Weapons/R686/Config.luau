-- Smith & Wesson 686, .357 Magnum revolver. Six big shots, then a slow reload.
return {
	Feed = "Revolver", -- swing out cylinder: cases punched out together, reloaded with a speedloader
	Class = "Pistol",
	Fire = { RPM = 150, Modes = { "Semi" }, MuzzleVelocity = 440, TracerEvery = 0 },
	Ammo = { Magazine = 6, Reserve = 36, Chamber = false },
	Damage = { Head = 180, Torso = 64, Limb = 40, FalloffStart = 45, FalloffEnd = 170 },
	Handling = { Mass = 1.2, AimTime = 0.22, AimFov = 66, ReloadSpeed = 0.75, HipPivot = Vector3.new(0.15, -0.6, -0.6), HipOffset = CFrame.new(0.14, 0.02, -0.45),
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
	Recoil = { Pitch = { 8, 10 }, Yaw = { -2.2, 2.2 }, Roll = { -5, 5 }, Back = 0.26, Rise = 0.1, Shake = 1,
		RotSpring = { 6, 0.4 }, Kick = 2.4, Climb = { 2, 2.6 }, ClimbYaw = { -0.55, 0.55 }, Recovery = 0.5 },
	SlideTravel = CFrame.new(0, 0, -0.05),
	SlideLock = false,
	-- fire sound: takes from Roblox's free audio library, tuned for this gun
	Sounds = { Fire = 9118163044, Pitch = 0.9, Volume = 1.1, Cut = 0.45 },
}
