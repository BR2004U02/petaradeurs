-- RPG-7. A rocket propelled grenade: it leaves the tube slowly, the motor
-- lights a moment later and it streaks off. Loaded one rocket at a time from
-- the front of the tube, and the back blast is felt by anyone behind you.
return {
	Class = "Launcher",
	Feed = "Muzzle",
	Fire = { RPM = 30, Modes = { "Semi" }, MuzzleVelocity = 115, Zero = 150, TracerEvery = 0 },
	Ammo = { Magazine = 1, Reserve = 3, Chamber = false },
	-- Speed and MaxSpeed in m/s, Arm and Radius in studs. Arm is how far it
	-- flies before it can go off (closer, only the direct hit hurts). 0 means it
	-- goes off on anything, so firing at your own feet hurts you
	Projectile = { Speed = 45, MaxSpeed = 110, Ignite = 0.12, Burn = 0.7, Drop = 0.12, Life = 5,
		Arm = 0, Radius = 24, Damage = 260, Impact = 120, Blast = "HE", ShowRound = true },
	-- carried on the right shoulder, the way it is really held, not low at the hip
	Handling = { Mass = 7, AimTime = 0.55, AimFov = 55, EyeRelief = 0.7, ReloadSpeed = 1, HipOffset = CFrame.new(0.34, 0.24, 0.02) },
	Recoil = { Pitch = { 5, 7 }, Yaw = { -1.5, 1.5 }, Roll = { -3, 3 }, Back = 0.45, Rise = 0.06, Shake = 2.2,
		Kick = 3.5, Climb = { 0.5, 0.8 }, ClimbYaw = { -0.3, 0.3 } },
	Sounds = { MagIn = { Id = 873135562, Volume = 0.8, Pitch = 0.55 } },
}
