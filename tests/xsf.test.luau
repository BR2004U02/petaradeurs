-- Système XSF : nos armes adaptées (conversion des fiches, dossiers XSF, animations
-- de base), statuts de vérification des armes du catalogue, réglages de GameConfig.
local H = require("./harness")
local check = H.check
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local Config = H.load("shared", "Config")
local ArmesXSF = H.load("shared", "ArmesXSF")
local ConversionXSF = require("../bibliotheques/FPS/ConversionXSF")

local ARMES = "xsf/ReplicatedStorage/XSF/Weapons/"

----------------------------------------------------------------------
-- Chaque arme adaptée : fiche du jeu, dossier XSF, animations de base
----------------------------------------------------------------------
local configType = nil
for id, x in Config.ArmesXSF do
	check(Config.Weapons[id] ~= nil, id .. " : arme de Config.Weapons")
	check(ConversionXSF.classeValide(x.Classe), id .. " : classe XSF " .. tostring(x.Classe))
	check(fs.isFile(ARMES .. id .. "/Config.luau"), id .. " : dossier XSF avec Config")
	check(fs.isFile(ARMES .. id .. "/Anims.luau"), id .. " : dossier XSF avec Anims")
	check(fs.isFile(ARMES .. x.Base .. "/Anims.luau"), id .. " : animations de base " .. x.Base .. " présentes")
	check(Config.ArmesXSF[x.Base] == nil, id .. " : la base est une arme du catalogue XSF")
	-- Le module Config est le même pour toutes nos armes (le nom du dossier donne l'Id).
	local source = fs.readFile(ARMES .. id .. "/Config.luau")
	configType = configType or source
	check(source == configType, id .. " : module Config générique")
	check(string.find(source, "ArmesXSF.config(script.Parent.Name)", 1, true) ~= nil, id .. " : lit Config.Weapons")
end

----------------------------------------------------------------------
-- Conversion des fiches
----------------------------------------------------------------------
local function convertir(id: string)
	local x = Config.ArmesXSF[id]
	return ConversionXSF.convertir(Config.Weapons[id], {
		Classe = x.Classe,
		Reserve = x.Reserve,
		VitesseBalle = x.VitesseBalle,
		ModeleProjectile = x.ModeleProjectile,
	})
end

for id in Config.ArmesXSF do
	local c = convertir(id)
	check(type(c.Class) == "string", id .. " : classe")
	check(type(c.Damage) == "table" or type(c.Projectile) == "table", id .. " : dégâts ou projectile")
	check(type(c.Ammo) == "table", id .. " : munitions")
	if c.Class ~= "Melee" then
		check(c.Fire.RPM > 0 and #c.Fire.Modes == 1, id .. " : cadence et mode de tir")
		check(c.Fire.MuzzleVelocity > 0, id .. " : vitesse de balle")
		check(c.Ammo.Magazine > 0 and c.Ammo.Reserve >= c.Ammo.Magazine, id .. " : chargeur et réserve")
		check(#c.Recoil.Pitch == 2 and c.Recoil.Pitch[1] <= c.Recoil.Pitch[2], id .. " : recul vertical")
		check(c.Handling.AimFov >= 10 and c.Handling.AimFov <= 90, id .. " : champ de vision en visée")
	end
end

-- Fusil d'assaut : 20 dégâts, 10 tirs/s → 600 RPM, 30 au chargeur, temps pour abattre 150 PV.
local fusil = convertir("Fusil")
check(fusil.Fire.RPM == 600, "Fusil : 600 coups/min (" .. fusil.Fire.RPM .. ")")
check(fusil.Fire.Modes[1] == "Auto", "Fusil : automatique")
check(fusil.Damage.Torso == 20 and fusil.Damage.Head == 30, "Fusil : 20 au corps, 30 à la tête")
check(fusil.Damage.FalloffStart == 75 and fusil.Damage.MinMultiplier == 0.6, "Fusil : baisse des dégâts à distance")
check(fusil.Ammo.Magazine == 30, "Fusil : 30 balles")
local ttk = (math.ceil(150 / fusil.Damage.Torso) - 1) * 60 / fusil.Fire.RPM
check(ttk >= 0.6 and ttk <= 0.9, string.format("Fusil : %.2f s pour abattre 150 PV (cible 0,6 à 0,9 s)", ttk))
check(fusil.Handling.ReloadSpeed == 1.2, "Fusil : rechargement en 2 s (vitesse XSF × 1,2)")

-- Canon à piston : verrou, tête à pleine charge (coup unique).
local piston = convertir("Piston")
check(piston.Class == "Sniper" and piston.Fire.Modes[1] == "Bolt", "Piston : sniper à verrou")
check(piston.Damage.Head == 300 and piston.Damage.Torso == 100, "Piston : 300 à la tête, 100 au corps")
check(piston.Handling.AimFov == 20, "Piston : zoom de la lunette")

-- Pistolet à bouchons : rafales.
local bouchons = convertir("Bouchons")
check(bouchons.Fire.Modes[1] == "Burst" and bouchons.Fire.RPM == 1000, "Bouchons : rafales (1 000 coups/min)")

-- Lance-pétards : obus explosif (dégâts de zone, coup direct, mèche, chute).
local petards = convertir("Petards")
check(petards.Projectile ~= nil, "Pétards : projectile")
check(petards.Projectile.Blast == "HE" and petards.Projectile.Model == "M320", "Pétards : obus explosif")
check(petards.Projectile.Radius == 12 and petards.Projectile.Damage == 60, "Pétards : zone de 12 studs, 60 dégâts")
check(petards.Projectile.Impact == 85 and petards.Projectile.Life == 1.6, "Pétards : coup direct 85, mèche 1,6 s")
check(math.abs(petards.Projectile.Speed - 95 * 0.28) < 0.1, "Pétards : vitesse convertie en m/s")
check(petards.Projectile.Drop > 1 and petards.Projectile.Drop < 1.5, "Pétards : chute un peu plus forte qu'XSF")

-- Manivelle : pas de chargeur dans le jeu → bande de 100.
check(convertir("Manivelle").Ammo.Magazine == 100, "Manivelle : bande de 100")

-- Lance-pansements : balle lente (170 studs/s), soin des alliés repris de la fiche.
local pansements = convertir("Pansements")
check(math.abs(pansements.Fire.MuzzleVelocity - 47.6) < 0.1, "Pansements : 170 studs/s = 47,6 m/s")
check(ArmesXSF.soins().Pansements == 30, "Pansements : soigne de 30 PV")
check(ArmesXSF.soins().Fusil == nil, "Fusil : ne soigne pas")

-- Objets de corps à corps.
local poele = convertir("Poele")
check(poele.Class == "Melee" and poele.Kind == "Melee", "Poêle : corps à corps")
check(
	poele.Damage.Torso == 55 and poele.Melee.Range == 7 and poele.Melee.Cooldown == 0.6,
	"Poêle : 55 dégâts, 7 studs"
)

----------------------------------------------------------------------
-- Vérification des armes du catalogue XSF
----------------------------------------------------------------------
check(ArmesXSF.statut("AK47", nil) == "AVerifier", "arme XSF : à vérifier par défaut")
check(not ArmesXSF.introduisible("AK47", nil), "arme XSF non vérifiée : n'entre pas dans le jeu")
check(ArmesXSF.introduisible("AK47", { AK47 = { Statut = "Validee" } }), "arme validée : peut entrer dans le jeu")
check(ArmesXSF.statut("AK47", { AK47 = { Statut = "Refusee" } }) == "Refusee", "arme refusée")
check(ArmesXSF.statut("AK47", { AK47 = { Statut = "Nimporte" } }) == "AVerifier", "statut inconnu ignoré")
check(ArmesXSF.introduisible("Fusil", nil), "nos armes n'ont pas besoin de vérification")
for nom, e in Config.VerificationXSF do
	check(fs.isDir(ARMES .. nom), "VerificationXSF : " .. nom .. " est une arme XSF")
	check(table.find(ArmesXSF.Statuts, e.Statut) ~= nil, "VerificationXSF : statut de " .. nom)
end

----------------------------------------------------------------------
-- GameConfig réglé pour Les Pétaradeurs
----------------------------------------------------------------------
local gc = luau.load(fs.readFile("xsf/ReplicatedStorage/XSF/GameConfig.luau"), {
	environment = { Color3 = roblox.Color3, Vector3 = roblox.Vector3, CFrame = roblox.CFrame },
})()
check(gc.GiveLoadout == false, "GameConfig : le jeu donne les armes lui-même")
check(gc.UseWebsite == false and gc.SettingsSave == "Game", "GameConfig : rien de réglé sur le site XSF")
check(gc.PerformanceReports == false and gc.Remote.Enabled == false, "GameConfig : aucun rapport envoyé à XSF")
check(gc.Providers.Arms == "Avatar", "GameConfig : bras de l'avatar")
check(gc.Effects.Blood == "Off", "GameConfig : pas de sang")
check(gc.Downed.Enabled == false and gc.Stances.Prone == false, "GameConfig : arcade (pas à terre, pas couché)")
check(#gc.Keybinds.Prone == 0 and #gc.Keybinds.LeanLeft == 0, "GameConfig : Z et Q libres (AZERTY)")
for _, nom in gc.Loadout do
	check(fs.isDir(ARMES .. nom), "GameConfig.Loadout : " .. nom .. " existe")
end

-- Le script Main d'XSF est livré désactivé : PontXSF l'active après avoir rangé nos modèles.
local main = roblox.deserializeModel(fs.readFile("xsf/ServerScriptService/XSF/Main.rbxm"))[1]
check(main.Disabled == true, "Main d'XSF désactivé dans le dépôt")
check(fs.isFile("xsf/StarterPlayerScripts/XSF_Boot.rbxm"), "XSF_Boot présent")

----------------------------------------------------------------------
-- ModeleXSF : modèle à repères « Offset » → modèle d'arme XSF
----------------------------------------------------------------------
do
	local env = setmetatable(
		{ Instance = roblox.Instance, Vector3 = roblox.Vector3, CFrame = roblox.CFrame },
		{ __index = _G }
	)
	local ModeleXSF = luau.load(fs.readFile("bibliotheques/FPS/ModeleXSF.luau"), { environment = env })()
	local m = roblox.Instance.new("Model")
	local corps = roblox.Instance.new("Part")
	corps.Name = "Corps"
	corps:SetAttribute("Offset", roblox.CFrame.new(0, 0.2, -1))
	corps.Parent = m
	local bouche = roblox.Instance.new("Attachment")
	bouche.Name = "Muzzle"
	bouche.CFrame = roblox.CFrame.new(0, 0.1, -1.5)
	bouche.Parent = corps
	local chargeur = roblox.Instance.new("Part")
	chargeur.Name = "Chargeur"
	chargeur:SetAttribute("Materiau", "Chargeur")
	chargeur:SetAttribute("Offset", roblox.CFrame.new(0, -0.4, -0.6))
	chargeur.Parent = m
	m:SetAttribute("Sight", roblox.Vector3.new(0, 0.5, 0.2))
	local x = ModeleXSF.depuisOffsets(m, { nom = "Essai", classe = "Rifle" })
	local function pres(a, b)
		return (a - b).Magnitude < 1e-3
	end
	check(x.Name == "Essai" and x:GetAttribute("XSF_Class") == "Rifle", "ModeleXSF : nom et classe")
	check(x.PrimaryPart ~= nil and x.PrimaryPart.Name == "Handle", "ModeleXSF : Handle = pièce principale")
	check(pres(x.Handle.Muzzle.CFrame.Position, roblox.Vector3.new(0, 0.3, -2.5)), "ModeleXSF : bouche du canon")
	check(pres(x.AimPart.CFrame.Position, roblox.Vector3.new(0, 0.5, 0.2)), "ModeleXSF : point de visée = Sight")
	check(x:FindFirstChild("Mag") ~= nil, "ModeleXSF : le chargeur s'appelle Mag (animé par XSF)")
	check(x:FindFirstChild("Nodes") ~= nil, "ModeleXSF : dossier Nodes")
	check(
		pres(x.Corps.CFrame.Position, roblox.Vector3.new(0, 0.2, -1)) and x.Corps.Anchored,
		"ModeleXSF : pièces placées et ancrées"
	)
end

print(string.format("%d vérifications, %d échecs", H.passes, H.failures))
require("@lune/process").exit(if H.failures == 0 then 0 else 1)
