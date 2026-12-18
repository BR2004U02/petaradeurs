-- C4. Throw it and it sticks to whatever it lands on. Right click sets off
-- every charge you have out; with none left in hand the clacker stays out
-- and left click does it too. Up to four out at once.
return {
	Class = "Grenade",
	Kind = "Grenade",
	Grenade = { Type = "C4", ThrowSpeed = 34, LobSpeed = 20, Radius = 22, Damage = 300, MaxPlaced = 4, Cook = false },
	Ammo = { Magazine = 1, Reserve = 2, Chamber = false },
	Handling = { Mass = 0.6 },
}
