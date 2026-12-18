-- Colt M1911A1, .45 ACP. The classic: slow, heavy bullets and a crisp single action trigger.
return {
	Class = "Pistol",
	Fire = { RPM = 380, Modes = { "Semi" }, MuzzleVelocity = 253, TracerEvery = 0 },
	Ammo = { Magazine = 7, Reserve = 42, Chamber = true },
	Damage = { Head = 140, Torso = 46, Limb = 30, FalloffStart = 40, FalloffEnd = 150 },
	Handling = { InspectStyle = "Strip", Mass = 1.1, AimTime = 0.2, AimFov = 66, HipPivot = Vector3.new(0.15, -0.6, -0.6), HipOffset = CFrame.new(0.14, 0.02, -0.45),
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
	Recoil = { Pitch = { 5.5, 7 }, Yaw = { -1.8, 1.8 }, Roll = { -4, 4 }, Back = 0.22, Rise = 0.08, Shake = 0.9,
		RotSpring = { 6.5, 0.42 }, Kick = 1.8, Climb = { 1.2, 1.6 }, ClimbYaw = { -0.45, 0.45 }, Recovery = 0.45 },
	SlideTravel = CFrame.new(0, 0, -0.18),
	SlideLock = true,
	ShellSize = 1.15,
	-- fire sound: takes from Roblox's free audio library, tuned for this gun
	Sounds = { Fire = { 9114729252, 9114728793 }, Pitch = 0.9, Volume = 1.08, FireSuppressed = 9117399029 },
}
