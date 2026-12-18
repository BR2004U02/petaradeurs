--[[
	MenuAdminXSF (client) : menu admin des armes XSF (touche F7 ou bouton « 🔧 Armes XSF »).

	Liste toutes les armes XSF (nos armes adaptées en premier), avec filtre et
	recherche. Pour chacune : s'équiper (seule), l'ajouter à l'inventaire, la
	valider, la refuser ou la remettre « à vérifier », et noter une remarque.
	« Exporter » affiche les verdicts au format de Config.VerificationXSF.

	Outil interne de l'équipe, en français seulement (comme l'Atelier).
	N'apparaît que pour un admin (le serveur répond nil aux autres).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local MenuAdminXSF = {}

local TOUCHE = Enum.KeyCode.F7
local FONT = Enum.Font.FredokaOne
local NOM_MENU = "AdminArmesXSF"

local COULEURS = {
	Fond = Color3.fromRGB(28, 30, 38),
	Ligne = Color3.fromRGB(42, 45, 56),
	Texte = Color3.fromRGB(240, 240, 245),
	Gris = Color3.fromRGB(160, 165, 180),
	AVerifier = Color3.fromRGB(240, 180, 60),
	Validee = Color3.fromRGB(90, 200, 110),
	Refusee = Color3.fromRGB(225, 80, 70),
	Bouton = Color3.fromRGB(70, 110, 200),
	Notre = Color3.fromRGB(226, 72, 52),
}
local LIBELLES = { AVerifier = "À vérifier", Validee = "Validée", Refusee = "Refusée" }
local FILTRES = {
	{ Id = "Toutes", Texte = "Toutes" },
	{ Id = "AVerifier", Texte = "À vérifier" },
	{ Id = "Validee", Texte = "Validées" },
	{ Id = "Refusee", Texte = "Refusées" },
	{ Id = "Notre", Texte = "Nos armes" },
}

local remote: RemoteFunction? = nil
local fenetre: Frame? = nil
local listeUI: ScrollingFrame? = nil
local message: TextLabel? = nil
local recherche: TextBox? = nil
local export: TextBox? = nil
local donnees: { any } = {}
local filtre = "Toutes"

local function api(): any
	local xsf = ReplicatedStorage:FindFirstChild("XSF")
	local client = xsf and xsf:FindFirstChild("Client")
	local module = client and client:FindFirstChild("API")
	if module and module:IsA("ModuleScript") then
		local ok, a = pcall(require, module)
		if ok then
			return a
		end
	end
	return nil
end

local function texte(parent: Instance, t: string, taille: number, couleur: Color3?): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = FONT
	l.Text = t
	l.TextSize = taille
	l.TextColor3 = couleur or COULEURS.Texte
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextTruncate = Enum.TextTruncate.AtEnd
	l.Parent = parent
	return l
end

local function bouton(parent: Instance, t: string, couleur: Color3, quand: () -> ()): TextButton
	local b = Instance.new("TextButton")
	b.AutoButtonColor = true
	b.BackgroundColor3 = couleur
	b.Font = FONT
	b.Text = t
	b.TextSize = 15
	b.TextColor3 = Color3.new(1, 1, 1)
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0, 6)
	coin.Parent = b
	b.Activated:Connect(quand)
	b.Parent = parent
	return b
end

local function dire(t: string, erreur: boolean?)
	if message then
		message.Text = t
		message.TextColor3 = if erreur then COULEURS.Refusee else COULEURS.Gris
	end
end

local rafraichir: () -> ()

local function demander(quoi: string, nom: string?, valeur: any?): (any, any)
	if not remote then
		return nil, "Pas de serveur admin"
	end
	local ok, r1, r2 = pcall(function()
		return (remote :: RemoteFunction):InvokeServer(quoi, nom, valeur)
	end)
	if not ok then
		return false, tostring(r1)
	end
	return r1, r2
end

local function ligne(arme: any, ordre: number)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, -8, 0, 58)
	f.BackgroundColor3 = COULEURS.Ligne
	f.LayoutOrder = ordre
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0, 8)
	coin.Parent = f

	local nom = texte(f, arme.Nom .. (if arme.NomJeu then "  ·  " .. arme.NomJeu else ""), 18)
	nom.Position = UDim2.fromOffset(10, 4)
	nom.Size = UDim2.new(0.5, -10, 0, 24)
	if arme.Notre then
		nom.TextColor3 = COULEURS.Notre
	end
	local info = texte(f, arme.Classe .. (if arme.Credit ~= "" then "  ·  " .. arme.Credit else ""), 12, COULEURS.Gris)
	info.Position = UDim2.fromOffset(10, 28)
	info.Size = UDim2.new(0.5, -10, 0, 14)
	local note = Instance.new("TextBox")
	note.BackgroundTransparency = 1
	note.Font = FONT
	note.TextSize = 12
	note.TextColor3 = COULEURS.Texte
	note.PlaceholderText = if arme.Notre then "" else "Remarque…"
	note.PlaceholderColor3 = COULEURS.Gris
	note.Text = arme.Note or ""
	note.ClearTextOnFocus = false
	note.TextEditable = not arme.Notre
	note.TextXAlignment = Enum.TextXAlignment.Left
	note.Position = UDim2.fromOffset(10, 41)
	note.Size = UDim2.new(0.5, -10, 0, 14)
	note.FocusLost:Connect(function()
		if note.Text ~= (arme.Note or "") then
			local ok, err = demander("note", arme.Nom, note.Text)
			if ok then
				arme.Note = note.Text
				dire("Remarque enregistrée pour " .. arme.Nom)
			else
				dire(tostring(err), true)
			end
		end
	end)
	note.Parent = f

	local statut = texte(f, LIBELLES[arme.Statut] or arme.Statut, 15, COULEURS[arme.Statut])
	statut.Position = UDim2.new(0.5, 0, 0, 0)
	statut.Size = UDim2.new(0, 90, 1, 0)
	statut.TextXAlignment = Enum.TextXAlignment.Center

	local boutons = Instance.new("Frame")
	boutons.BackgroundTransparency = 1
	boutons.Position = UDim2.new(0.5, 95, 0, 13)
	boutons.Size = UDim2.new(0.5, -100, 0, 32)
	local disposition = Instance.new("UIListLayout")
	disposition.FillDirection = Enum.FillDirection.Horizontal
	disposition.Padding = UDim.new(0, 6)
	disposition.HorizontalAlignment = Enum.HorizontalAlignment.Right
	disposition.Parent = boutons
	boutons.Parent = f

	local function agir(quoi: string, valeur: string?, reussite: string)
		local ok, err = demander(quoi, arme.Nom, valeur)
		if ok then
			dire(reussite)
			if quoi == "statut" then
				arme.Statut = valeur
				rafraichir()
			end
		else
			dire(tostring(err or "Refusé"), true)
		end
	end
	bouton(boutons, "Équiper", COULEURS.Bouton, function()
		agir("equiper", nil, arme.Nom .. " en main (seule)")
	end).Size =
		UDim2.fromOffset(78, 32)
	bouton(boutons, "+ Ajouter", COULEURS.Bouton, function()
		agir("ajouter", nil, arme.Nom .. " ajoutée à l'inventaire")
	end).Size =
		UDim2.fromOffset(78, 32)
	if not arme.Notre then
		bouton(boutons, "✔", COULEURS.Validee, function()
			agir("statut", "Validee", arme.Nom .. " validée")
		end).Size =
			UDim2.fromOffset(36, 32)
		bouton(boutons, "✖", COULEURS.Refusee, function()
			agir("statut", "Refusee", arme.Nom .. " refusée")
		end).Size =
			UDim2.fromOffset(36, 32)
		bouton(boutons, "↺", COULEURS.AVerifier, function()
			agir("statut", "AVerifier", arme.Nom .. " à vérifier")
		end).Size =
			UDim2.fromOffset(36, 32)
	end
	f.Parent = listeUI
end

rafraichir = function()
	if not listeUI then
		return
	end
	for _, c in listeUI:GetChildren() do
		if c:IsA("Frame") then
			c:Destroy()
		end
	end
	local cherche = if recherche then string.lower(recherche.Text) else ""
	local n, compte = 0, { AVerifier = 0, Validee = 0, Refusee = 0 }
	for _, arme in donnees do
		if not arme.Notre then
			compte[arme.Statut] = (compte[arme.Statut] or 0) + 1
		end
		local garde = filtre == "Toutes"
			or (filtre == "Notre" and arme.Notre)
			or (filtre ~= "Notre" and not arme.Notre and arme.Statut == filtre)
		if garde and cherche ~= "" then
			local cible = string.lower(arme.Nom .. " " .. (arme.NomJeu or "") .. " " .. arme.Classe)
			garde = string.find(cible, cherche, 1, true) ~= nil
		end
		if garde then
			n += 1
			ligne(arme, n)
		end
	end
	listeUI.CanvasSize = UDim2.fromOffset(0, n * 64)
	dire(
		string.format(
			"%d armes affichées · catalogue XSF : %d à vérifier, %d validées, %d refusées",
			n,
			compte.AVerifier,
			compte.Validee,
			compte.Refusee
		)
	)
end

local function charger(): boolean
	local r = demander("liste")
	if type(r) ~= "table" then
		return false
	end
	donnees = r.Armes or {}
	rafraichir()
	if not r.XSF then
		dire("XSF n'est pas démarré : vérifie la licence et « Autoriser les requêtes HTTP ».", true)
	elseif r.Persistance ~= "DataStore" then
		dire("Fichier local : les verdicts restent en mémoire. Publie le lieu pour les garder, ou utilise Exporter.")
	end
	return true
end

local function ouvrir(visible: boolean)
	if not fenetre then
		return
	end
	fenetre.Visible = visible
	local a = api()
	if a and a.SetMenuOpen then
		a.SetMenuOpen(visible, NOM_MENU)
	end
	if visible then
		charger()
	end
end

local function construire(playerGui: PlayerGui)
	local g = Instance.new("ScreenGui")
	g.Name = "MenuAdminXSF"
	g.ResetOnSpawn = false
	g.DisplayOrder = 50
	g.IgnoreGuiInset = true

	local bascule = bouton(g, "🔧 Armes XSF (F7)", COULEURS.Fond, function()
		ouvrir(not (fenetre :: Frame).Visible)
	end)
	bascule.Position = UDim2.fromOffset(12, 60)
	bascule.Size = UDim2.fromOffset(170, 34)

	local f = Instance.new("Frame")
	f.Name = "Fenetre"
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(0.5, 0.5)
	f.Size = UDim2.new(0.8, 0, 0.82, 0)
	f.BackgroundColor3 = COULEURS.Fond
	f.Visible = false
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0, 12)
	coin.Parent = f
	f.Parent = g

	local titre = texte(f, "Armes XSF : essai et vérification", 24)
	titre.Position = UDim2.fromOffset(16, 10)
	titre.Size = UDim2.new(1, -140, 0, 30)

	-- Bouton Modal : Roblox libère la souris à la première personne tant qu'il est affiché.
	local fermer = bouton(f, "Fermer", COULEURS.Refusee, function()
		ouvrir(false)
	end)
	fermer.Modal = true
	fermer.AnchorPoint = Vector2.new(1, 0)
	fermer.Position = UDim2.new(1, -12, 0, 10)
	fermer.Size = UDim2.fromOffset(100, 32)

	local barre = Instance.new("Frame")
	barre.BackgroundTransparency = 1
	barre.Position = UDim2.fromOffset(16, 48)
	barre.Size = UDim2.new(1, -32, 0, 32)
	local disposition = Instance.new("UIListLayout")
	disposition.FillDirection = Enum.FillDirection.Horizontal
	disposition.Padding = UDim.new(0, 6)
	disposition.SortOrder = Enum.SortOrder.LayoutOrder
	disposition.Parent = barre
	barre.Parent = f
	local boutonsFiltre: { [string]: TextButton } = {}
	local function marquer()
		for id, b in boutonsFiltre do
			b.BackgroundColor3 = if id == filtre then COULEURS.Bouton else COULEURS.Ligne
		end
	end
	for i, def in FILTRES do
		local b = bouton(barre, def.Texte, COULEURS.Ligne, function()
			filtre = def.Id
			marquer()
			rafraichir()
		end)
		b.LayoutOrder = i
		b.Size = UDim2.fromOffset(100, 32)
		boutonsFiltre[def.Id] = b
	end
	marquer()
	local r = Instance.new("TextBox")
	r.LayoutOrder = 10
	r.Size = UDim2.fromOffset(200, 32)
	r.BackgroundColor3 = COULEURS.Ligne
	r.Font = FONT
	r.TextSize = 15
	r.TextColor3 = COULEURS.Texte
	r.PlaceholderText = "🔍 Rechercher (AK, Sniper…)"
	r.PlaceholderColor3 = COULEURS.Gris
	r.Text = ""
	r.ClearTextOnFocus = false
	r:GetPropertyChangedSignal("Text"):Connect(function()
		rafraichir()
	end)
	r.Parent = barre
	recherche = r
	local exporter = bouton(barre, "Exporter", COULEURS.Ligne, function()
		local t = demander("exporter")
		if type(t) == "string" and export then
			export.Text = t
			export.Visible = true
			dire("Verdicts copiables ci-dessous (aussi dans la sortie du serveur).")
		end
	end)
	exporter.LayoutOrder = 11
	exporter.Size = UDim2.fromOffset(100, 32)

	local m = texte(f, "", 14, COULEURS.Gris)
	m.Position = UDim2.fromOffset(16, 84)
	m.Size = UDim2.new(1, -32, 0, 18)
	message = m

	local l = Instance.new("ScrollingFrame")
	l.Position = UDim2.fromOffset(12, 108)
	l.Size = UDim2.new(1, -24, 1, -120)
	l.BackgroundTransparency = 1
	l.BorderSizePixel = 0
	l.ScrollBarThickness = 8
	l.AutomaticCanvasSize = Enum.AutomaticSize.None
	local dl = Instance.new("UIListLayout")
	dl.Padding = UDim.new(0, 6)
	dl.SortOrder = Enum.SortOrder.LayoutOrder
	dl.Parent = l
	l.Parent = f
	listeUI = l

	local e = Instance.new("TextBox")
	e.Visible = false
	e.AnchorPoint = Vector2.new(0.5, 1)
	e.Position = UDim2.new(0.5, 0, 1, -12)
	e.Size = UDim2.new(1, -24, 0.4, 0)
	e.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
	e.Font = Enum.Font.Code
	e.TextSize = 14
	e.TextColor3 = COULEURS.Texte
	e.TextXAlignment = Enum.TextXAlignment.Left
	e.TextYAlignment = Enum.TextYAlignment.Top
	e.ClearTextOnFocus = false
	e.MultiLine = true
	e.TextWrapped = true
	e.ZIndex = 5
	e.FocusLost:Connect(function()
		e.Visible = false
	end)
	e.Parent = f
	export = e

	fenetre = f
	g.Parent = playerGui
end

function MenuAdminXSF.init()
	local r = ReplicatedStorage:WaitForChild("AdminXSF", 30)
	if not r or not r:IsA("RemoteFunction") then
		return
	end
	remote = r
	-- Pas admin : le serveur ne répond rien, le menu n'existe pas.
	if type(demander("liste")) ~= "table" then
		return
	end
	local joueur = Players.LocalPlayer
	construire(joueur:WaitForChild("PlayerGui") :: PlayerGui)
	UserInputService.InputBegan:Connect(function(entree, traite)
		if entree.KeyCode == TOUCHE and not traite then
			ouvrir(not (fenetre :: Frame).Visible)
		end
	end)
end

function MenuAdminXSF.ouvert(): boolean
	return fenetre ~= nil and fenetre.Visible
end

return MenuAdminXSF
