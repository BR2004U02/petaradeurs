-- FN M249 SAW, 5.56. A 100 round belt: hold the trigger and keep the other team's heads down.
return {
	Class = "Rifle",
	Fire = { RPM = 800, Modes = { "Auto" }, MuzzleVelocity = 915, TracerEvery = 4 },
	Ammo = { Magazine = 100, Reserve = 200, Chamber = false },
	Damage = { Head = 130, Torso = 50, Limb = 34, FalloffStart = 120, FalloffEnd = 400 },
	Handling = { Mass = 7.5, AimTime = 0.45, AimFov = 58, EyeRelief = 0.65, ReloadSpeed = 0.55,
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
	Recoil = { Pitch = { 1.9, 2.6 }, Yaw = { -1.3, 1.3 }, Roll = { -1.6, 1.6 }, Back = 0.12, Shake = 1.4,
		Kick = 1, Climb = { 0.32, 0.5 }, ClimbYaw = { -0.3, 0.3 } },
	Sway = { InertiaMax = 9, InertiaGain = 0.024 },
	SlideTravel = CFrame.new(0, 0, -0.35),
	Attachments = { UnderBarrel = "Bipod" },
	-- fire sound: takes from Roblox's free audio library, tuned for this gun
	Sounds = { Fire = { 9114727561, 9114726684, 9114727096 }, Pitch = 1.05, Volume = 1.05 },
}
