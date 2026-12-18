-- M18A1 claymore. Set down in front of you facing where you look. It arms
-- after two seconds and fires a 60 degree fan of steel at the first enemy who
-- walks in front of it; behind it is mostly safe. Two out at once.
return {
	Class = "Grenade",
	Kind = "Grenade",
	Grenade = { Type = "Claymore", Radius = 20, Damage = 240, Cone = 60, Back = 0.1,
		Trigger = 8, TriggerCone = 70, Arm = 2, MaxPlaced = 2, ThrowSpeed = 0, LobSpeed = 0, Cook = false },
	Ammo = { Magazine = 1, Reserve = 1, Chamber = false },
	Handling = { Mass = 1.6 },
}
