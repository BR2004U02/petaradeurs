--!strict
-- XSF / AnimPacks : animation ids that play in every game.
--
-- Roblox only lets a game play an animation owned by the game's creator or by
-- Roblox itself. Everything here is owned by Roblox, so it works in any game
-- without uploading. Use the short names ("Roblox.RifleReload") or the numbers
-- in GameConfig.CharacterAnims.
--
-- For animations from the toolbox or the web, drop the KeyframeSequence into
-- ReplicatedStorage.XSF.CharacterAnims (see Client.CharAnims): XSF plays those itself, so
-- they need no upload either. An animation you uploaded yourself works by id in
-- your own games.
local P = {}

-- Roblox's own Weapons Kit (made by Roblox, R15)
P.Roblox = {
	RifleHold = 3972164452,   -- rifle held at the ready, looped
	RifleAim = 3972157449,    -- rifle up to the eye, looped
	RifleReload = 3972131105, -- 1.5 s magazine reload
}

-- what RobloxKit = true fills in for each class when the game set nothing
P.Kit = {
	Rifle = { Hold = "Roblox.RifleHold", Aim = "Roblox.RifleAim", Reload = "Roblox.RifleReload" },
	SMG = { Hold = "Roblox.RifleHold", Aim = "Roblox.RifleAim", Reload = "Roblox.RifleReload" },
	Sniper = { Hold = "Roblox.RifleHold", Aim = "Roblox.RifleAim" },
	Shotgun = { Hold = "Roblox.RifleHold", Aim = "Roblox.RifleAim" },
}

-- Roblox's avatar animation packs (catalog bundles), for CharacterAnims.Movement.Pack.
-- Idle takes the first two ids. Source: create.roblox.com/docs/animation/using
P.Movement = {
	Astronaut = { Run = 891636393, Walk = 891636393, Jump = 891627522, Idle = { 891621366, 891633237 }, Fall = 891617961, Swim = 891639666, SwimIdle = 891663592, Climb = 891609353 },
	Bubbly = { Run = 910025107, Walk = 910034870, Jump = 910016857, Idle = { 910004836, 910009958 }, Fall = 910001910, Swim = 910028158, SwimIdle = 910030921, Climb = 909997997 },
	Cartoony = { Run = 742638842, Walk = 742640026, Jump = 742637942, Idle = { 742637544, 742638445 }, Fall = 742637151, Swim = 742639220, SwimIdle = 742639812, Climb = 742636889 },
	Elder = { Run = 845386501, Walk = 845403856, Jump = 845398858, Idle = { 845397899, 845400520 }, Fall = 845396048, Swim = 845401742, SwimIdle = 845403127, Climb = 845392038 },
	Knight = { Run = 657564596, Walk = 657552124, Jump = 658409194, Idle = { 657595757, 657568135 }, Fall = 657600338, Swim = 657560551, SwimIdle = 657557095, Climb = 658360781 },
	Levitation = { Run = 616010382, Walk = 616013216, Jump = 616008936, Idle = { 616006778, 616008087 }, Fall = 616005863, Swim = 616011509, SwimIdle = 616012453, Climb = 616003713 },
	Mage = { Run = 707861613, Walk = 707897309, Jump = 707853694, Idle = { 707742142, 707855907 }, Fall = 707829716, Swim = 707876443, SwimIdle = 707894699, Climb = 707826056 },
	Ninja = { Run = 656118852, Walk = 656121766, Jump = 656117878, Idle = { 656117400, 656118341 }, Fall = 656115606, Swim = 656119721, SwimIdle = 656121397, Climb = 656114359 },
	Pirate = { Run = 750783738, Walk = 750785693, Jump = 750782230, Idle = { 750781874, 750782770 }, Fall = 750780242, Swim = 750784579, SwimIdle = 750785176, Climb = 750779899 },
	Robot = { Run = 616091570, Walk = 616095330, Jump = 616090535, Idle = { 616088211, 616089559 }, Fall = 616087089, Swim = 616092998, SwimIdle = 616094091, Climb = 616086039 },
	Rthro = { Run = 2510198475, Walk = 2510202577, Jump = 2510197830, Idle = { 2510197257, 2510196951 }, Fall = 2510195892, Swim = 2510199791, SwimIdle = 2510201162, Climb = 2510192778 },
	Stylish = { Run = 616140816, Walk = 616146177, Jump = 616139451, Idle = { 616136790, 616138447 }, Fall = 616134815, Swim = 616143378, SwimIdle = 616144772, Climb = 616133594 },
	Superhero = { Run = 616117076, Walk = 616122287, Jump = 616115533, Idle = { 616111295, 616113536 }, Fall = 616108001, Swim = 616119360, SwimIdle = 616120861, Climb = 616104706 },
	Toy = { Run = 782842708, Walk = 782843345, Jump = 782847020, Idle = { 782841498, 782845736 }, Fall = 782846423, Swim = 782844582, SwimIdle = 782845186, Climb = 782843869 },
	Vampire = { Run = 1083462077, Walk = 1083473930, Jump = 1083455352, Idle = { 1083445855, 1083450166 }, Fall = 1083443587, Swim = 1083464683, SwimIdle = 1083467779, Climb = 1083439238 },
	Werewolf = { Run = 1083216690, Walk = 1083178339, Jump = 1083218792, Idle = { 1083195517, 1083214717 }, Fall = 1083189019, Swim = 1083222527, SwimIdle = 1083225406, Climb = 1083182000 },
	Zombie = { Run = 616163682, Walk = 616168032, Jump = 616161997, Idle = { 616158929, 616160636 }, Fall = 616157476, Swim = 616165109, SwimIdle = 616166655, Climb = 616156119 },
}

-- "Roblox.RifleReload", 3972131105 or "rbxassetid://3972131105" -> 3972131105
function P.id(v: any): number?
	if type(v) == "number" then return if v >= 1 and v % 1 == 0 then v else nil end
	if type(v) ~= "string" then return nil end
	local short = v:match("^Roblox%.(%w+)$")
	if short then return P.Roblox[short] end
	return tonumber(v:match("^rbxassetid://(%d+)$") or v:match("^(%d+)$"))
end

return P
