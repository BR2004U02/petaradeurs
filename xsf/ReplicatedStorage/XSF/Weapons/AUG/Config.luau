-- Steyr AUG A1, 5.56. Bullpup with a 1.5x scope built into the carry handle.
return {
	Class = "Rifle",
	Fire = { RPM = 700, Modes = { "Auto", "Semi" }, MuzzleVelocity = 970, TracerEvery = 3 },
	Ammo = { Magazine = 30, Reserve = 90, Chamber = true },
	Damage = { Head = 145, Torso = 54, Limb = 36 },
	Handling = { Mass = 3.6, AimTime = 0.3, AimFov = 55,
		-- inspect keyframes: turn (degrees pitch, yaw, roll), move (studs) and hold (seconds)
		Inspect = {
			{ Rot = Vector3.new(-2.1, 16.8, 3.5), Pos = Vector3.new(-0.07, 0.04, -0.11), Hold = 0.45 },
			{ Rot = Vector3.new(-6, 48, 10), Pos = Vector3.new(-0.3, 0.18, -0.5), Hold = 1.05 },
			{ Rot = Vector3.new(-15, 55, -2), Pos = Vector3.new(-0.32, 0.22, -0.52), Hold = 0.75 },
			{ Rot = Vector3.new(6, 34, -4), Pos = Vector3.new(-0.26, 0.26, -0.55), Hold = 0.5 },
			{ Rot = Vector3.new(12, -24, -38), Pos = Vector3.new(-0.14, 0.22, -0.42), Hold = 1.05 },
			{ Rot = Vector3.new(-16, -9.6, -17.1), Pos = Vector3.new(-0.1, 0.16, -0.3), Hold = 0.8 },
			{ Rot = Vector3.new(8, 8, 18), Pos = Vector3.new(-0.05, 0, -0.14), Hold = 0.65 },
			{ Rot = Vector3.new(0, 0, 0), Pos = Vector3.new(0, 0, 0), Hold = 0.45 },
		},
	},
	Recoil = { Pitch = { 2.4, 3.1 }, Yaw = { -1.2, 1.2 }, Roll = { -1.6, 1.6 }, Back = 0.11, Shake = 1,
		Kick = 1, Climb = { 0.38, 0.55 }, ClimbYaw = { -0.25, 0.25 } },
	SlideTravel = CFrame.new(0, 0, -0.35),
	Attachments = { Sight = "Aimpoint" },
	-- fire sound: takes from Roblox's free audio library, tuned for this gun
	Sounds = { Fire = { 9114727561, 9114726684, 9114727096 }, Pitch = 1.08, Volume = 0.97 },
}
