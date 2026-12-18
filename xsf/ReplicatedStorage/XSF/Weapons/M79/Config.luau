-- M79, 40mm. The Thumper: a break action grenade launcher. Rounds fly in a
-- high, slow arc, so use the ladder (] and [) to set the range before you fire.
return {
	Class = "Launcher",
	Feed = "Breech",
	Fire = { RPM = 30, Modes = { "Semi" }, MuzzleVelocity = 76, Zero = 100, ZeroSteps = { 50, 100, 150, 200, 250, 300 }, TracerEvery = 0 },
	Ammo = { Magazine = 1, Reserve = 6, Chamber = false },
	Projectile = { Speed = 76, Drop = 1, Life = 8, Arm = 0, Radius = 16, Damage = 190, Impact = 90, Blast = "HE", Model = "M320" },
	Handling = { Load = { Swing = 42, Move = Vector3.new(0.1, -0.1, -0.45), Rot = Vector3.new(-6, -10, -24) }, Mass = 2.6, AimTime = 0.32, AimFov = 62, EyeRelief = 0.75 },
	Recoil = { Pitch = { 4, 5.5 }, Yaw = { -1.2, 1.2 }, Roll = { -2.5, 2.5 }, Back = 0.3, Shake = 1.6,
		Kick = 2.4, Climb = { 0.4, 0.6 }, ClimbYaw = { -0.2, 0.2 } },
	ShellColor = Color3.fromRGB(150, 152, 150),
	Sounds = { Fire = 9125579324, Pitch = 2.1, Volume = 0.75, Cut = 0.55,
		CylinderOut = { Id = 414941654, Volume = 0.7, Pitch = 0.75 },
		CylinderIn = { Id = 414941594, Volume = 0.8, Pitch = 0.7 },
		MagIn = { Id = 873135562, Volume = 0.7, Pitch = 0.8 } },
}
