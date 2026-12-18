-- Menu (Casier, Boutique, Passe) : chaque écran se construit sans erreur avec de vraies
-- instances Roblox (Lune vérifie le nom de chaque propriété), pour tous les cas :
-- objet porté, d'origine, verrouillé, à toi, en boutique, Vedette, aperçus 3D compris.
local H = require("./harness")
local check = H.check
local roblox = require("@lune/roblox")
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local Instance = roblox.Instance
H.globals.Instance = Instance
H.globals.ColorSequence = roblox.ColorSequence
H.globals.UDim = roblox.UDim
local sig = {
	Connect = function()
		return { Disconnect = function() end }
	end,
}
H.services.RunService = {
	RenderStepped = sig,
	Heartbeat = sig,
	IsServer = function()
		return false
	end,
	IsStudio = function()
		return false
	end,
}
local shared = setmetatable({}, {
	__index = function(_, k)
		return { __dir = "shared", __name = k }
	end,
})
H.services.ReplicatedStorage = {
	WaitForChild = function()
		return shared
	end,
	FindFirstChild = function()
		return nil
	end,
}
H.services.UserInputService = { InputChanged = sig, InputEnded = sig }
H.services.MarketplaceService = { PromptProductPurchaseFinished = sig }
H.services.StarterGui = {}
local attrs = { Class = "Pistonneur" }
local me = {
	UserId = 1,
	DisplayName = "Moi",
	GetAttribute = function(_, k)
		return attrs[k]
	end,
}
local friend = { UserId = 2, DisplayName = "Copain" }
local others = { me, friend }
H.services.Players = {
	LocalPlayer = me,
	GetPlayers = function()
		return others
	end,
	GetPlayerByUserId = function(_, id)
		for _, p in others do
			if p.UserId == id then
				return p
			end
		end
		return nil
	end,
}
H.isServer = false
-- ItemPreview réel pour buildModel, mount simplifié (pas d'événements dans Lune)
local IP = H.load("client/Controllers", "ItemPreview")
local built = 0
H.overrides.ItemPreview = {
	mount = function(parent, item, props, opts)
		local m = IP.buildModel(item, opts and opts.weaponId)
		built += #m:GetDescendants()
		local f = Instance.new("ViewportFrame")
		for k, v in props do
			f[k] = v
		end
		f.Parent = parent
		return f
	end,
}
local function frame(parent, props)
	local f = Instance.new("Frame")
	for k, v in props do
		f[k] = v
	end
	f.Parent = parent
	return f
end
local function text(parent, props)
	local t = Instance.new("TextLabel")
	t.TextScaled = true
	for k, v in props do
		t[k] = v
	end
	t.Parent = parent
	return t
end
H.overrides.Hud = {
	ui = {
		frame = frame,
		corner = function(p, r)
			local c = Instance.new("UICorner")
			c.CornerRadius = roblox.UDim.new(0, r or 10)
			c.Parent = p
		end,
		stroke = function(p, t)
			local s = Instance.new("UIStroke")
			s.Thickness = t or 3
			s.Parent = p
		end,
		text = text,
		button = function(parent, label, color, props, _)
			local b = Instance.new("TextButton")
			b.Text = label
			b.BackgroundColor3 = color
			for k, v in props do
				b[k] = v
			end
			local s = Instance.new("UIStroke")
			s.Thickness = 3
			s.Parent = b
			b.Parent = parent
			return b
		end,
	},
	setOverlay = function() end,
	notify = function() end,
}
H.overrides.Settings = { apply = function() end }
H.overrides.Input = {}
H.overrides.Net = {
	get = function()
		return {}
	end,
}
-- Menu avec un accès de test aux fonctions locales
local src = fs.readFile("src/client/Controllers/Menu.luau")
src = src:gsub(
	"\nreturn Menu%s*$",
	"\nMenu._t = { casier = function() renderCasier() end, armurerie = function() renderArmurerie() end, armClass = function(c) armurerieClass = c end, armPick = function(w, k) armureriePick[w] = k end, armPaint = function(c, id, focus) armureriePaint[c] = id armurerieFocus = focus end, boutique = function() renderBoutique() end, passe = function() renderPasse() end, missions = function() renderMissions() end, inventaire = function() renderInventaire() end, shop = function(section) shopSection = section renderShop() end, set = function(p, c) profile = p content = c timers = {} end, kind = function(k) casierKind = k end, pick = function(k, id) casierPick[k] = id end, shopPick = function(id) shopPick = id end, gift = function(open, target) giftOpen = open giftTarget = target end, chest = function(id) chestOpen = id end }\nreturn Menu\n"
)
fs.writeFile("src/client/Controllers/_MenuTest.luau", src)
local ok, Menu = pcall(H.load, "client/Controllers", "_MenuTest")
fs.removeFile("src/client/Controllers/_MenuTest.luau")
assert(ok, Menu)
local Catalog = H.load("shared", "Catalog")
local profile = {
	coins = 1250,
	sardines = 340,
	owned = { CornetFrites = true, Lave = true, Beret = true, EffetSardines = true },
	equipped = { Pistonneur = { Chapeau = "CornetFrites", Peinture = "Lave" } },
	shop = { featured = "CornetFrites", offers = { "ConeChantier", "CouronneCarton", "HautDeFormeOr", "NoirMat" } },
	pass = { tier = 3, premium = false, xp = 0 },
}
local function run(name, fn)
	local content = Instance.new("Frame")
	Menu._t.set(profile, content)
	local ok2, err = pcall(fn)
	check(ok2, name .. " : " .. tostring(err))
	check(#content:GetDescendants() > 20, name .. " : écran vide")
	return content
end
-- Les peintures ont quitté le Casier (coloris à l'Armurerie) : le Casier retombe alors sur le 1er emplacement.
for _, kind in { "Chapeau", "Peinture", "Effet", "Trainee" } do
	Menu._t.kind(kind)
	run("Casier " .. kind .. " (porté)", Menu._t.casier)
	Menu._t.pick(kind, "")
	run("Casier " .. kind .. " (d'origine)", Menu._t.casier)
	for _, id in
		{ "HautDeFormeOr", "Abysses", "CasqueApprenti", "Lave", "BobPecheur", "EffetSardines", "TraineeArcEnCiel" }
	do
		if Catalog.get(id).Kind == kind then
			Menu._t.pick(kind, id)
			run("Casier " .. id, Menu._t.casier)
		end
	end
end
-- Armurerie : chaque classe, skin porté, autre skin, skin pas encore importé
profile.weaponSkins = { Rivets = "Cubique" }
for _, classId in { "Bagarreur", "Pistonneur", "Fouine" } do
	Menu._t.armClass(classId)
	run("Armurerie " .. classId, Menu._t.armurerie)
end
Menu._t.armClass("Bagarreur")
for _, skin in { "Meshy", "AR15", "Cubique" } do
	Menu._t.armPick("Rivets", skin)
	run("Armurerie Rivets " .. skin, Menu._t.armurerie)
end
-- Arsenal : plans prêts pour l'amélioration, puis arme au niveau max
local armWeapon = H.load("shared", "Config").Classes.Bagarreur.Weapon
profile.plans = { [armWeapon .. "_1"] = 3 }
local armScreen = run("Armurerie plans prêts", Menu._t.armurerie)
check(armScreen:FindFirstChild("Ameliorer", true) ~= nil, "bouton Améliorer")
check(armScreen:FindFirstChild("Plan", true) ~= nil, "bouton d'achat de plan")
profile.weaponLevels = { [armWeapon] = 5 }
armScreen = run("Armurerie arme Légendaire", Menu._t.armurerie)
check(armScreen:FindFirstChild("Ameliorer", true) == nil, "plus de bouton au niveau max")
profile.weaponLevels, profile.plans = nil, nil
-- Coloris à l'Armurerie : porté, possédé, verrouillé, d'origine
for _, classId in { "Pistonneur", "Bagarreur" } do
	Menu._t.armClass(classId)
	for _, paint in { "Lave", "Abysses", "NoirMat", "" } do
		Menu._t.armPaint(classId, paint, "Coloris")
		run("Armurerie " .. classId .. " coloris " .. paint, Menu._t.armurerie)
	end
end
Menu._t.armPaint("Bagarreur", "", "Skin")
run("Boutique", Menu._t.boutique)
Menu._t.shopPick("NoirMat")
run("Boutique NoirMat", Menu._t.boutique)
-- Club du Port (pas membre, puis membre) et fenêtre « Offrir » (sans ami choisi, avec ami, seul).
profile.club = { ClubDuPort = true }
profile.clubToday = true
profile.giftsLeft = 3
run("Boutique membre du Club", Menu._t.boutique)
Menu._t.gift(true, nil)
run("Boutique cadeau (choix de l'ami)", Menu._t.boutique)
Menu._t.gift(true, 2)
local giftScreen = run("Boutique cadeau pour Copain", Menu._t.boutique)
local giftBox = giftScreen:FindFirstChild("Cadeau")
check(giftBox ~= nil and giftBox:FindFirstChild("Joueur_2", true) ~= nil, "fenêtre Offrir : Copain dans la liste")
others = { me }
run("Boutique cadeau seul sur le serveur", Menu._t.boutique)
Menu._t.gift(false, nil)
-- Boutique en deux sections : Cosmétiques et Coffres
local shopCos = run("Boutique section Cosmétiques", function()
	Menu._t.shop("Cosmetiques")
end)
check(shopCos:FindFirstChild("Section_Coffres") ~= nil, "bouton de la section Coffres")
local shopCh = run("Boutique section Coffres", function()
	Menu._t.shop("Coffres")
end)
local chestGrid = shopCh:FindFirstChild("Coffres", true)
check(chestGrid ~= nil and chestGrid:FindFirstChild("Royal") ~= nil, "carte du Trésor royal en boutique")
check(chestGrid and chestGrid.Royal:FindFirstChild("Prendre") ~= nil, "bouton pour prendre le coffre")
-- Coffres : cartes, fenêtre des chances (avec et sans coffre en réserve, Petit coffre sans prix)
profile.chests = { Coffre = 2 }
for _, id in { "Petit", "Coffre", "Royal" } do
	Menu._t.chest(id)
	local screen = run("Fenêtre " .. id, function()
		Menu._t.shop("Coffres")
	end)
	local box = screen:FindFirstChild("FenetreCoffre", true)
	check(box ~= nil, id .. " : fenêtre ouverte")
	if box then
		local price = H.load("shared", "Config").Chests.Types[id].Sardines or 0
		check((box:FindFirstChild("Acheter") ~= nil) == (price > 0), id .. " : bouton Acheter seulement si payant")
	end
end
Menu._t.chest(nil)
-- Inventaire : un coffre par sorte, bouton Ouvrir, aperçus 3D
profile.chests = { Petit = 3, Royal = 1 }
local inv = run("Inventaire", Menu._t.inventaire)
local invGrid = inv:FindFirstChild("Coffres")
check(invGrid ~= nil and #invGrid:GetChildren() >= 5, "inventaire : 4 coffres")
check(
	invGrid and invGrid:FindFirstChild("Royal") and invGrid.Royal:FindFirstChild("Ouvrir", true) ~= nil,
	"bouton Ouvrir"
)
check(inv:FindFirstChild("Apercu", true) ~= nil, "aperçu 3D du coffre")
-- Animation d'ouverture : scène construite, couvercle ouvert et compteur à la fin
local ChestOpening = H.load("client/Controllers", "ChestOpening")
local screen = Instance.new("Folder")
ChestOpening.play("Royal", { coins = 1000, plans = 1 }, screen)
local cur = ChestOpening.current
check(cur ~= nil and screen:FindFirstChild("OuvertureCoffre") ~= nil, "fenêtre d'ouverture")
if cur then
	local okSteps, errSteps = pcall(function()
		for t = 0, 3.6, 0.1 do
			cur.step(t)
		end
	end)
	check(okSteps, "animation pas à pas : " .. tostring(errSteps))
	local gui = screen:FindFirstChild("OuvertureCoffre")
	local amountText = gui:FindFirstChild("Montant", true).Text
	check(amountText == "+1 000 💰", "compteur final : " .. amountText)
	check(gui:FindFirstChild("Autres", true).Text:find("plan") ~= nil, "autres gains affichés")
	local scene = gui:FindFirstChild("Scene")
	local lid = scene:FindFirstChild("Coffre_Royal"):FindFirstChild("Couronne")
	local socle = scene:FindFirstChild("Coffre_Royal"):FindFirstChild("Socle")
	check(lid.CFrame.Position.Z < -0.5 and socle ~= nil, "couvercle ouvert (couronne basculée en arrière)")
	check(gui:FindFirstChild("Gain", true).Transparency == 0, "la pièce est sortie")
	local openChest = gui:FindFirstChild("CoffreOuvert", true)
	check(openChest ~= nil and openChest.Visible, "seconde image : coffre ouvert visible en fin d'animation")
	check(openChest and openChest:FindFirstChild("Apercu") ~= nil, "seconde image : aperçu du coffre ouvert")
	cur.step(1)
	check(openChest and not openChest.Visible, "seconde image cachée pendant l'animation")
	ChestOpening.close()
	check(screen:FindFirstChild("OuvertureCoffre") == nil, "fermée")
end
run("Passe", Menu._t.passe)
-- Missions avec les arbres de récompenses (en cours, puis arbre terminé)
profile.login = { count = 2, lastDay = 0 }
profile.missions = { daily = {}, weekly = {}, class = {} }
profile.trees = {
	compte = { level = 7, next = { Level = 8, text = "100 💰" } },
	classes = { Pistonneur = { level = 20 }, Bagarreur = { level = 3, next = { Level = 4, text = "+1 plan d'arme" } } },
}
local missionsScreen = run("Missions et arbres", Menu._t.missions)
local rows = 0
for _, d in missionsScreen:GetDescendants() do
	if d.Name == "Arbre" then
		rows += 1
	end
end
check(rows == 3, "arbres : compte et deux classes (" .. rows .. ")")
check(built > 500, "aperçus 3D construits")
print(string.format("%d vérifications, %d échecs", H.passes, H.failures))
if H.failures > 0 then
	error("tests en échec")
end
