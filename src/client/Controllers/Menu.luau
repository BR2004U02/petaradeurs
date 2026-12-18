--[[
	Menu : le grand menu à onglets (touche B ou bouton « Menu » du bandeau).
	- Casier : chapeaux, équipés classe par classe.
	- Armurerie : l'arme de chaque classe, son skin (Config.WeaponSkins) et son
	  coloris (peintures du Catalog, qui ne sont plus au Casier).
	- Inventaire : mes coffres, ouverts avec l'animation de ChestOpening.
	- Boutique : boutique du jour, Vedette de la semaine, packs de Sardines d'or,
	  offres (Trousse, Café, Carte du Port, abonnement Club du Port) et cadeaux.
	- Missions : connexion 7 jours, missions du jour, de la semaine et de classe.
	- Passe : 50 paliers, piste gratuite et piste premium.
	- Groupe : inviter, parties privées.
	- Réglages : Général (sensibilité, qualité, daltonien, son, langue) et
	  Commandes (touches du registre Shared.Controls, changées par le joueur).
	Les onglets s'allument au fil des premières parties (Config.Onboarding.TabUnlocks).
	Le serveur envoie le profil à chaque changement ; le menu ne fait que l'afficher
	et demander des actions (le serveur vérifie tout).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")
local StarterGui = game:GetService("StarterGui")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Catalog = require(Shared.Catalog)
local Missions = require(Shared.Missions)
local Season = require(Shared.Season)
local Clock = require(Shared.Clock)
local Modes = require(Shared.Modes)
local Hud = require(script.Parent.Hud)
local Settings = require(script.Parent.Settings)
local Input = require(script.Parent.Input)
local Controls = require(Shared.Controls)
local ItemPreview = require(script.Parent.ItemPreview)
local WeaponModels = require(Shared.WeaponModels)
local ChestOpening = require(script.Parent.ChestOpening)

local Menu = {}

local player = Players.LocalPlayer
local metaRemote = Net.get("Meta")

local INK = Color3.fromRGB(25, 22, 30)
local PAPER = Color3.fromRGB(250, 244, 230)
local WHITE = Color3.new(1, 1, 1)
local YELLOW = Color3.fromRGB(255, 214, 40)
local GREEN = Color3.fromRGB(120, 220, 110)
local GREY = Color3.fromRGB(170, 170, 170)
local GOLD = Color3.fromRGB(255, 170, 30)
local GREEN_DARK = Color3.fromRGB(40, 150, 60)
local GREY_TEXT = Color3.fromRGB(107, 101, 112)
local SARDINE_BLUE = Color3.fromRGB(168, 211, 255)

local TABS = { "Casier", "Armurerie", "Inventaire", "Boutique", "Missions", "Passe", "Groupe", "Reglages" }
local TAB_LABELS = {
	Casier = "🎒 Casier",
	Armurerie = "🔧 Armurerie",
	Inventaire = "📦 Inventaire",
	Boutique = "🛒 Boutique",
	Missions = "📋 Missions",
	Passe = "🎟️ Passe",
	Groupe = "👥 Groupe",
	Reglages = "⚙️ Réglages",
}
local SOURCE_LABELS = {
	shop = "Boutique",
	pass = "Passe de combat",
	login = "Connexion 7 jours",
	onboarding = "Offert au premier pas",
	trousse = "Trousse de l'apprenti",
}

local profile: any = nil
local gui: ScreenGui
local panel: Frame
local content: Frame
local money: Frame
local toast: TextLabel
local tabButtons: { [string]: TextButton } = {}
local currentTab = "Casier"
local casierClass: string? = nil
local casierKind = "Chapeau" -- Casier : sorte d'objet affichée dans la grille
local DEFAULT_LOOK: { [string]: { scene: string, text: string } }
local casierPick: { [string]: string } = {} -- Casier : objet choisi par sorte ("" = d'origine)
local armurerieClass: string? = nil
local armureriePick: { [string]: string } = {} -- Armurerie : skin montré, par arme
local armureriePaint: { [string]: string } = {} -- Armurerie : coloris montré, par classe ("" = d'origine)
local armurerieFocus = "Skin" -- Armurerie : la fiche montre le skin ou le coloris choisi
local shopPick: string? = nil -- Boutique : objet montré dans la fiche
local shopSection = "Cosmetiques" -- Boutique : section « Cosmetiques » ou « Coffres »
local giftOpen = false -- Boutique : fenêtre « Offrir » ouverte
local chestOpen: string? = nil -- Boutique : coffre dont la fenêtre (chances, ouvrir, acheter) est ouverte
local giftTarget: number? = nil -- Boutique : UserId de l'ami choisi pour le cadeau
local trackedTab: string? = nil -- onglet déjà signalé pour les statistiques (ouverture de la boutique)
local timers: { { label: TextLabel, fn: () -> string } } = {}
local productPrices: { [number]: number } = {}
local busy = false
local warnedMemory = false
local reportingUserId: number? = nil -- onglet Groupe : joueur en cours de signalement
local reglagesPage = "general" -- onglet Réglages : "general" ou "commandes"
local waitingKey: { id: string, slot: string }? = nil -- Commandes : touche en attente

local ui = Hud.ui

----------------------------------------------------------------------
-- Petits constructeurs
----------------------------------------------------------------------
local function label(parent: Instance, props: { [string]: any }, maxSize: number?): TextLabel
	local t = ui.text(parent, props)
	t.TextStrokeTransparency = if props.TextStrokeTransparency ~= nil then props.TextStrokeTransparency else 1
	if props.TextColor3 == nil then
		t.TextColor3 = INK
	end
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = maxSize or 20
	limit.Parent = t
	return t
end

local function card(parent: Instance, props: { [string]: any }): Frame
	local f = ui.frame(parent, props)
	if props.BackgroundColor3 == nil then
		f.BackgroundColor3 = WHITE
	end
	ui.corner(f, 10)
	ui.stroke(f, 2)
	return f
end

local function smallButton(parent: Instance, text: string, color: Color3, props: { [string]: any }, onClick: () -> ())
	local b = ui.button(parent, text, color, props, onClick)
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 18
	limit.Parent = b
	return b
end

local function clear(frame: Instance)
	for _, child in frame:GetChildren() do
		child:Destroy()
	end
end

local function showToast(text: string, good: boolean?)
	toast.Text = text
	toast.TextColor3 = if good == false then Color3.fromRGB(200, 40, 40) else INK
	toast.Visible = text ~= ""
	local stamp = os.clock()
	toast:SetAttribute("Stamp", stamp)
	task.delay(3, function()
		if toast:GetAttribute("Stamp") == stamp then
			toast.Visible = false
		end
	end)
end

-- Demande une action au serveur sans bloquer l'interface.
local function request(action: string, ...: any)
	if busy then
		return
	end
	busy = true
	local args = table.pack(...)
	task.spawn(function()
		local ok, success, message = pcall(function()
			return metaRemote:InvokeServer(action, table.unpack(args, 1, args.n))
		end)
		busy = false
		if not ok then
			showToast("Le serveur ne répond pas, réessaie", false)
		elseif message and message ~= "" then
			showToast(message, success)
		end
	end)
end

-- Statistiques d'achat (ouverture de la boutique, fenêtre d'achat) : sans attendre, sans bloquer.
local function trackShop(step: string, key: string?)
	task.spawn(pcall, function()
		metaRemote:InvokeServer("Track", step, key)
	end)
end

local function priceOf(productId: number, isPass: boolean?): string
	local key = if isPass then -productId else productId -- passes et produits dans le même cache
	local price = productPrices[key]
	if price then
		return "R$ " .. price
	end
	if productPrices[key] == nil then
		productPrices[key] = false :: any
		task.spawn(function()
			local ok, info = pcall(function()
				return MarketplaceService:GetProductInfo(
					productId,
					if isPass then Enum.InfoType.GamePass else Enum.InfoType.Product
				)
			end)
			if ok and info and info.PriceInRobux then
				productPrices[key] = info.PriceInRobux
				Menu.render()
			end
		end)
	end
	return "Acheter"
end

local function fixedText(parent: Instance, props: { [string]: any }, size: number): TextLabel
	local t = ui.text(parent, props)
	t.TextScaled = false
	t.TextSize = size
	t.TextWrapped = if props.TextWrapped ~= nil then props.TextWrapped else true
	t.TextStrokeTransparency = 1
	if props.TextColor3 == nil then
		t.TextColor3 = INK
	end
	return t
end

local function tint(color: Color3, amount: number): Color3
	return color:Lerp(WHITE, amount)
end

-- Couleur de rareté assez foncée pour être lue sur fond blanc.
local function rarityInk(item: any): Color3
	return Catalog.RarityColors[item.Rarity]:Lerp(INK, 0.3)
end

-- Fond légèrement teinté par la rareté (clair en haut, plus soutenu en bas).
local function rarityBackdrop(f: GuiObject, item: any)
	local c = Catalog.RarityColors[item.Rarity]
	f.BackgroundColor3 = WHITE
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(tint(c, 0.88), tint(c, 0.5))
	g.Rotation = 90
	g.Parent = f
end

-- Pièce dessinée : l'emoji de pièce ne s'affiche pas dans Roblox.
local function coinIcon(parent: Instance, size: number, props: { [string]: any }): Frame
	local c = ui.frame(parent, props)
	c.Size = UDim2.fromOffset(size, size)
	c.BackgroundColor3 = Color3.fromRGB(255, 200, 58)
	ui.corner(c, size)
	ui.stroke(c, 2)
	local inner = ui.frame(c, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.52, 0.52),
		BackgroundTransparency = 1,
	})
	ui.corner(inner, size)
	local ring = Instance.new("UIStroke")
	ring.Thickness = math.max(1, size / 12)
	ring.Color = Color3.fromRGB(224, 154, 18)
	ring.Parent = inner
	return c
end

-- Copie des propriétés sans la clé d'alignement (réservée au UIListLayout).
local function withoutAlign(props: { [string]: any }): ({ [string]: any }, Enum.HorizontalAlignment?)
	local copy = table.clone(props)
	local align = copy.HorizontalAlignment
	copy.HorizontalAlignment = nil
	return copy, align
end

-- Un montant suivi de l'icône de sa monnaie ("Coins" ou "Sardines"), centré.
local function amount(
	parent: Instance,
	value: number | string,
	currency: string,
	size: number,
	props: { [string]: any }
): Frame
	local frameProps, align = withoutAlign(props)
	local row = ui.frame(parent, frameProps)
	row.BackgroundTransparency = 1
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.HorizontalAlignment = align or Enum.HorizontalAlignment.Center
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.Padding = UDim.new(0, 5)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = row
	fixedText(row, {
		Text = tostring(value),
		Size = UDim2.new(0, 0, 0, size + 4),
		AutomaticSize = Enum.AutomaticSize.X,
		TextWrapped = false,
		LayoutOrder = 1,
	}, size)
	if currency == "Coins" then
		coinIcon(row, size, { LayoutOrder = 2 })
	else
		fixedText(row, { Text = "🐟", Size = UDim2.fromOffset(size + 6, size + 4), LayoutOrder = 2 }, size)
	end
	return row
end

local function priceButton(
	parent: Instance,
	value: number,
	currency: string,
	props: { [string]: any },
	onClick: () -> ()
): TextButton
	local b = smallButton(parent, "", if currency == "Coins" then YELLOW else SARDINE_BLUE, props, onClick)
	amount(b, value, currency, 17, { Size = UDim2.fromScale(1, 1) })
	return b
end

local function setRing(b: GuiObject, color: Color3, thickness: number)
	local s = b:FindFirstChildOfClass("UIStroke")
	if s then
		s.Color = color
		s.Thickness = thickness
	end
end

local function inShopToday(id: string): boolean
	local shop = profile.shop
	return shop ~= nil and (shop.featured == id or table.find(shop.offers, id) ~= nil)
end

local function passTier(itemId: string): (number?, string?)
	for tier = 1, Config.Season.Tiers do
		for _, track in { "free", "premium" } do
			local reward = Season.reward(tier, track)
			if reward and reward.item == itemId then
				return tier, track
			end
		end
	end
	return nil, nil
end

-- D'où vient un objet, en une ligne.
local function sourceText(item: any): string
	if item.Source == "shop" then
		return if inShopToday(item.Id) then "En boutique aujourd'hui" else "Revient parfois dans la boutique du jour"
	elseif item.Source == "pass" then
		local tier, track = passTier(item.Id)
		if tier then
			return string.format(
				"Passe de combat · palier %d%s",
				tier,
				if track == "premium" then " (premium)" else ""
			)
		end
		return "Passe de combat"
	end
	return SOURCE_LABELS[item.Source] or ""
end

-- Ce qu'on porte quand un emplacement du Casier est laissé « d'origine ».
DEFAULT_LOOK = {
	Chapeau = {
		scene = "Couvre-chef de la classe",
		text = "Le couvre-chef de base de la classe, reconnaissable de loin.",
	},
	Peinture = { scene = "Couleur de ton équipe", text = "L'arme prend la couleur de ton équipe." },
	Effet = { scene = "Confettis d'origine", text = "Un nuage de confettis à chaque élimination." },
	Trainee = { scene = "Aucune traînée", text = "Rien ne te suit quand tu bouges." },
}

-- « Épique · Chapeau » ou « Rare · Peinture · Bois »
local function kindLine(item: any): string
	local line = Catalog.RarityNames[item.Rarity] .. " · " .. (Catalog.KindNames[item.Kind] or item.Kind)
	if item.Material and Catalog.MaterialNames[item.Material] then
		line ..= " · " .. Catalog.MaterialNames[item.Material]
	end
	return line
end

local function addTimer(target: TextLabel, fn: () -> string)
	target.Text = fn()
	table.insert(timers, { label = target, fn = fn })
end

-- Skin porté : celui choisi s'il est encore disponible, sinon celui par défaut de l'arme.
local function wornSkin(weaponId: string): string
	local chosen = profile and profile.weaponSkins and profile.weaponSkins[weaponId]
	return WeaponModels.resolveSkin(weaponId, if typeof(chosen) == "string" then chosen else nil)
end

-- Grande fiche d'un objet : modèle 3D qui tourne, nom, rareté, phrase.
-- Renvoie la fiche et la hauteur déjà occupée (pour placer les boutons dessous).
local function detailCard(
	parent: Instance,
	item: any?,
	props: { [string]: any },
	stageHeight: number,
	weaponId: string?
): Frame
	local c = card(parent, props)
	ui.corner(c, 14)
	local stage = ui.frame(c, {
		Size = UDim2.new(1, 0, 0, stageHeight),
		BackgroundColor3 = PAPER,
		Name = "Scene",
	})
	ui.corner(stage, 14)
	local line = ui.frame(c, {
		Position = UDim2.fromOffset(0, stageHeight - 1),
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = INK,
	})
	line.ZIndex = 2
	if item then
		rarityBackdrop(stage, item)
		ItemPreview.mount(stage, item, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.52),
			Size = UDim2.new(1, -20, 1, -30),
		}, {
			spin = true,
			drag = true,
			weaponId = weaponId,
			-- la peinture s'essaie sur le skin porté (AR15 : crosse et boîtier peints)
			skin = if weaponId then wornSkin(weaponId) else nil,
		})
		fixedText(stage, {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -10, 1, -6),
			Size = UDim2.fromOffset(160, 14),
			Text = "⟲ glisse pour tourner",
			TextXAlignment = Enum.TextXAlignment.Right,
			TextColor3 = Color3.fromRGB(90, 85, 95),
		}, 11)
	end
	return c
end

local function detailTexts(c: Frame, top: number, name: string, kind: string, kindColor: Color3, description: string)
	fixedText(c, {
		Position = UDim2.fromOffset(12, top),
		Size = UDim2.new(1, -24, 0, 30),
		Text = name,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = false,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, 22)
	-- Une seule ligne : la taille baisse un peu si la ligne est longue.
	local kindLabel = fixedText(c, {
		Position = UDim2.fromOffset(12, top + 30),
		Size = UDim2.new(1, -24, 0, 18),
		Text = kind,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = kindColor,
	}, 14)
	kindLabel.TextScaled = true
	kindLabel.TextWrapped = false
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 14
	limit.Parent = kindLabel
	fixedText(c, {
		Position = UDim2.fromOffset(12, top + 52),
		Size = UDim2.new(1, -24, 0, 40),
		Text = description,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextColor3 = Color3.fromRGB(70, 65, 75),
	}, 14)
end

----------------------------------------------------------------------
-- Onglet Casier : emplacements équipés, tuiles 3D, fiche de l'objet
----------------------------------------------------------------------
local function classOrder(): { string }
	local list = {}
	for id, class in Config.Classes do
		list[class.Order] = id
	end
	return list
end

local function itemsOf(kind: string): { any }
	local items = {}
	for _, item in Catalog.Items do
		if item.Kind == kind then
			table.insert(items, item)
		end
	end
	table.sort(items, function(a, b)
		local ownA, ownB = profile.owned[a.Id] == true, profile.owned[b.Id] == true
		if ownA ~= ownB then
			return ownA
		end
		if a.Rarity ~= b.Rarity then
			return Catalog.rarityRank(a) > Catalog.rarityRank(b)
		end
		return a.Order < b.Order
	end)
	return items
end

-- Sortes d'objets du Casier : les peintures (coloris) se choisissent à l'Armurerie.
local CASIER_KINDS = {}
for _, k in Catalog.Kinds do
	if k ~= "Peinture" then
		table.insert(CASIER_KINDS, k)
	end
end

local function renderCasier()
	local classes = classOrder()
	casierClass = casierClass or (player:GetAttribute("Class") :: string?) or Config.DefaultClass
	local classId = casierClass :: string
	if not table.find(CASIER_KINDS, casierKind) then
		casierKind = CASIER_KINDS[1]
	end
	local kind = casierKind
	local loadout = profile.equipped[classId] or {}
	local weaponId = Config.Classes[classId].Weapon

	-- Classes (à gauche)
	local left = ui.frame(content, { Size = UDim2.new(0, 150, 1, 0), BackgroundTransparency = 1 })
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = left
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 3)
	pad.PaddingLeft = UDim.new(0, 3)
	pad.Parent = left
	for i, id in classes do
		local b = smallButton(left, Config.Classes[id].DisplayName, if id == classId then YELLOW else WHITE, {
			LayoutOrder = i,
			Size = UDim2.new(1, -6, 0, 44),
		}, function()
			casierClass = id
			Menu.render()
		end)
		b.Name = id
	end
	-- Changer de classe sans quitter le Casier (lobby compris).
	local playing = (player:GetAttribute("PendingClass") or player:GetAttribute("Class")) :: string?
	local isPlaying = playing == classId
	smallButton(left, if isPlaying then "✔ Classe jouée" else "Changer", if isPlaying then GREY else GREEN, {
		LayoutOrder = #classes + 1,
		Size = UDim2.new(1, -6, 0, 40),
	}, function()
		if not isPlaying and Menu.onChooseClass then
			Menu.onChooseClass(classId)
			showToast("Tu joues maintenant " .. Config.Classes[classId].DisplayName, true)
			Menu.render()
		end
	end)

	-- Objet choisi dans la grille (par défaut : celui qui est porté)
	local picked = casierPick[kind]
	if picked == nil or (picked ~= "" and not Catalog.get(picked)) then
		picked = loadout[kind] or ""
	end
	local pickedItem = Catalog.get(picked)

	-- Colonne du milieu : les emplacements (deux par ligne), puis la grille
	local mid = ui.frame(content, {
		Position = UDim2.fromOffset(158, 0),
		Size = UDim2.new(0, 400, 1, 0),
		BackgroundTransparency = 1,
	})
	for k, slotKind in CASIER_KINDS do
		local on = slotKind == kind
		local current = Catalog.get(loadout[slotKind])
		local slot = smallButton(mid, "", if on then INK else WHITE, {
			Position = UDim2.new(((k - 1) % 2) * 0.5, if k % 2 == 1 then 3 else 5, 0, 3 + math.floor((k - 1) / 2) * 64),
			Size = UDim2.new(0.5, -8, 0, 60),
		}, function()
			casierKind = slotKind
			Menu.render()
		end)
		slot.Name = "Emplacement" .. slotKind
		local thumb = ui.frame(slot, {
			Position = UDim2.fromOffset(4, 0),
			Size = UDim2.fromOffset(48, 48),
			BackgroundColor3 = PAPER,
		})
		ui.corner(thumb, 8)
		ui.stroke(thumb, 2)
		if current then
			rarityBackdrop(thumb, current)
			ItemPreview.mount(thumb, current, { Size = UDim2.fromScale(1, 1) })
		else
			fixedText(thumb, { Size = UDim2.fromScale(1, 1), Text = "—" }, 18)
		end
		local textColor = if on then WHITE else INK
		fixedText(slot, {
			Position = UDim2.fromOffset(60, 2),
			Size = UDim2.new(1, -64, 0, 16),
			Text = Catalog.KindNames[slotKind] or slotKind,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = if on then Color3.fromRGB(200, 195, 205) else GREY_TEXT,
		}, 12)
		fixedText(slot, {
			Position = UDim2.fromOffset(60, 18),
			Size = UDim2.new(1, -64, 0, 30),
			Text = if current then current.Name else "D'origine",
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextColor3 = textColor,
		}, 14)
	end

	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Objets"
	scroll.Position = UDim2.fromOffset(0, 136)
	scroll.Size = UDim2.new(1, 0, 1, -136)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 6
	scroll.ScrollBarImageColor3 = INK
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new()
	scroll.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
	scroll.Parent = mid
	-- Marge intérieure : les contours des tuiles ne sont plus rognés par le bord.
	local inner = Instance.new("UIPadding")
	inner.PaddingTop = UDim.new(0, 6)
	inner.PaddingBottom = UDim.new(0, 8)
	inner.PaddingLeft = UDim.new(0, 6)
	inner.PaddingRight = UDim.new(0, 4)
	inner.Parent = scroll
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(66, 66)
	grid.CellPadding = UDim2.fromOffset(9, 9)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = scroll

	-- Tuile « D'origine » : couvre-chef de la classe ou couleur de l'équipe
	local none = smallButton(scroll, "", PAPER, { LayoutOrder = 0 }, function()
		casierPick[kind] = ""
		Menu.render()
	end)
	fixedText(none, { Size = UDim2.fromScale(1, 1), Text = "D'origine" }, 12)
	if loadout[kind] == nil then
		setRing(none, GREEN_DARK, 3)
	end
	if picked == "" then
		setRing(none, GOLD, 4)
	end

	for i, item in itemsOf(kind) do
		local owned = profile.owned[item.Id] == true
		local equipped = loadout[kind] == item.Id
		local tile = smallButton(scroll, "", WHITE, { LayoutOrder = i }, function()
			casierPick[kind] = item.Id
			Menu.render()
		end)
		tile.Name = item.Id
		rarityBackdrop(tile, item)
		local view = ItemPreview.mount(tile, item, { Size = UDim2.fromScale(1, 1) })
		if not owned then
			view.ImageTransparency = 0.45
			view.ImageColor3 = Color3.fromRGB(150, 150, 160)
			fixedText(tile, {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, 2, 0, -4),
				Size = UDim2.fromOffset(16, 16),
				Text = "🔒",
			}, 11)
		end
		local bar = ui.frame(tile, {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 2, 1, 4),
			Size = UDim2.new(1, -4, 0, 4),
			BackgroundColor3 = Catalog.RarityColors[item.Rarity],
		})
		ui.corner(bar, 2)
		if equipped then
			setRing(tile, GREEN_DARK, 3)
			local check = ui.frame(tile, {
				Position = UDim2.fromOffset(-2, -4),
				Size = UDim2.fromOffset(18, 18),
				BackgroundColor3 = GREEN,
			})
			ui.corner(check, 9)
			ui.stroke(check, 2)
			fixedText(check, { Size = UDim2.fromScale(1, 1), Text = "✔" }, 11)
		end
		if picked == item.Id then
			setRing(tile, GOLD, 4)
		end
	end

	-- Fiche de l'objet choisi (à droite)
	local detail = detailCard(content, pickedItem, {
		Position = UDim2.fromOffset(568, 3),
		Size = UDim2.new(1, -571, 1, -6),
	}, 206, weaponId)
	local cta = {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -10),
		Size = UDim2.new(1, -20, 0, 42),
	}
	if not pickedItem then
		fixedText(detail:FindFirstChild("Scene") :: Instance, {
			Size = UDim2.fromScale(1, 1),
			Text = DEFAULT_LOOK[kind].scene,
			TextColor3 = GREY_TEXT,
		}, 16)
		detailTexts(detail, 214, "D'origine", Catalog.KindNames[kind] or kind, GREY_TEXT, DEFAULT_LOOK[kind].text)
		local worn = loadout[kind] == nil
		smallButton(detail, if worn then "✔ Porté" else "Remettre", if worn then GREEN else YELLOW, cta, function()
			if not worn then
				request("Equip", classId, kind, nil)
			end
		end)
		return
	end

	local item = pickedItem :: any
	local owned = profile.owned[item.Id] == true
	local equipped = loadout[kind] == item.Id
	detailTexts(detail, 214, item.Name, kindLine(item), rarityInk(item), item.Description or "")
	local status = if equipped
		then "✔ Porté par " .. Config.Classes[classId].DisplayName
		elseif owned then "Dans ton Casier"
		else "🔒 " .. sourceText(item)
	fixedText(detail, {
		Position = UDim2.fromOffset(12, 308),
		Size = UDim2.new(1, -24, 0, 34),
		Text = status,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextColor3 = if equipped then GREEN_DARK else GREY_TEXT,
	}, 13)
	if owned then
		smallButton(
			detail,
			if equipped then "Retirer" else "Équiper",
			if equipped then WHITE else YELLOW,
			cta,
			function()
				request("Equip", classId, kind, if equipped then nil else item.Id)
			end
		)
	elseif inShopToday(item.Id) then
		smallButton(detail, "Voir en boutique", YELLOW, cta, function()
			shopPick = item.Id
			currentTab = "Boutique"
			shopSection = "Cosmetiques"
			Menu.render()
		end)
	else
		local b = smallButton(detail, "Pas encore à toi", Color3.fromRGB(225, 220, 210), cta, function() end)
		b.AutoButtonColor = false
		b.TextColor3 = GREY_TEXT
	end
end

----------------------------------------------------------------------
-- Onglet Armurerie : l'arme de la classe, son skin (gratuits pour l'instant) et
-- son coloris (les peintures du Catalog, équipées classe par classe)
----------------------------------------------------------------------
local function skinsOf(weaponId: string): { string }
	local list = {}
	for id, skin in Config.WeaponSkins do
		if WeaponModels.skinAvailable(weaponId, id, skin) then
			table.insert(list, id)
		end
	end
	table.sort(list, function(a, b)
		return Config.WeaponSkins[a].Order < Config.WeaponSkins[b].Order
	end)
	return list
end

local function renderArmurerie()
	local classes = classOrder()
	armurerieClass = armurerieClass or (player:GetAttribute("Class") :: string?) or Config.DefaultClass
	local classId = armurerieClass :: string
	local weaponId = Config.Classes[classId].Weapon
	local weapon = Config.Weapons[weaponId]
	local loadout = profile.equipped[classId] or {}
	local worn = wornSkin(weaponId)
	local picked = armureriePick[weaponId]
	if not picked or not Config.WeaponSkins[picked] then
		picked = worn
	end
	-- Coloris : celui choisi dans la grille, sinon celui porté ("" = d'origine).
	local wornPaint = loadout.Peinture or ""
	local pickedPaint = armureriePaint[classId]
	if pickedPaint == nil or (pickedPaint ~= "" and not Catalog.get(pickedPaint)) then
		pickedPaint = wornPaint
	end
	local paintItem = Catalog.get(pickedPaint)
	local wornPaintItem = Catalog.get(wornPaint)
	-- Niveau de l'arme (Arsenal) : sa rareté. Pour la classe jouée, l'attribut du serveur
	-- (qui tient compte du test Studio « TestRarete »).
	local levels = profile.weaponLevels or {}
	local level = math.clamp(tonumber(levels[weaponId]) or 1, 1, 5)
	local rarity: string? = nil
	for id, def in Config.WeaponRarities do
		if def.Order == level then
			rarity = id
		end
	end
	if player:GetAttribute("Class") == classId and player:GetAttribute("WeaponRarity") then
		rarity = player:GetAttribute("WeaponRarity") :: string
	end
	local function preview(skinId: string, paint: any?)
		return { Kind = "Arme", Weapon = weaponId, Skin = skinId, WeaponRarity = rarity, Paint = paint }
	end

	-- Classes (à gauche)
	local left = ui.frame(content, { Size = UDim2.new(0, 150, 1, 0), BackgroundTransparency = 1 })
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = left
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 3)
	pad.PaddingLeft = UDim.new(0, 3)
	pad.Parent = left
	for i, id in classes do
		local b = smallButton(left, Config.Classes[id].DisplayName, if id == classId then YELLOW else WHITE, {
			LayoutOrder = i,
			Size = UDim2.new(1, -6, 0, 44),
		}, function()
			armurerieClass = id
			Menu.render()
		end)
		b.Name = id
	end

	-- Colonne du milieu : l'arme, ses skins, puis ses coloris
	local mid = ui.frame(content, {
		Position = UDim2.fromOffset(158, 0),
		Size = UDim2.new(0, 400, 1, 0),
		BackgroundTransparency = 1,
	})
	local function heading(text: string, y: number)
		fixedText(mid, {
			Position = UDim2.fromOffset(4, y),
			Size = UDim2.new(1, -8, 0, 18),
			Text = text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = GREY_TEXT,
		}, 13)
	end
	local function check(tile: GuiObject)
		setRing(tile, GREEN_DARK, 3)
		local mark = ui.frame(tile, {
			Position = UDim2.fromOffset(-2, -4),
			Size = UDim2.fromOffset(18, 18),
			BackgroundColor3 = GREEN,
		})
		ui.corner(mark, 9)
		ui.stroke(mark, 2)
		fixedText(mark, { Size = UDim2.fromScale(1, 1), Text = "✔" }, 11)
	end

	heading("Arme", 0)
	local weaponCard = smallButton(mid, "", INK, {
		Name = "Arme",
		Position = UDim2.fromOffset(3, 20),
		Size = UDim2.new(1, -8, 0, 50),
	}, function() end)
	weaponCard.AutoButtonColor = false
	-- Niveau, plans, et boutons Améliorer (Pièces) / Plan (Sardines d'or).
	local levelDef = Config.WeaponRarities[rarity or ""] or Config.WeaponRarities[Config.DefaultWeaponRarity]
	local arsenal = Config.Arsenal
	local plans = (profile.plans or {})[weaponId .. "_" .. level] or 0
	local maxed = level >= 5
	fixedText(weaponCard, {
		Position = UDim2.fromOffset(12, 4),
		Size = UDim2.new(1, -200, 0, 24),
		Text = weapon.Name,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = WHITE,
		TextWrapped = false,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, 18)
	fixedText(weaponCard, {
		Position = UDim2.fromOffset(12, 28),
		Size = UDim2.new(1, -200, 0, 16),
		Text = if maxed
			then string.format("%s · niveau max", levelDef.Name)
			else string.format(
				"%s · plans %d/%d · +%d %% dégâts",
				levelDef.Name,
				plans,
				arsenal.PlansPerLevel,
				math.floor((levelDef.DamageBonus or 0) * 100 + 0.5)
			),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = levelDef.Color,
		TextWrapped = false,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, 12)
	if not maxed then
		local ready = plans >= arsenal.PlansPerLevel
		local up = priceButton(weaponCard, arsenal.UpgradeCoins[level] or 0, "Coins", {
			Name = "Ameliorer",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -6, 1, -4),
			Size = UDim2.fromOffset(92, 28),
		}, function()
			if ready then
				request("UpgradeWeapon", weaponId)
			else
				showToast(string.format("Il te faut %d plans", arsenal.PlansPerLevel), false)
			end
		end)
		if not ready then
			up.BackgroundColor3 = GREY
		end
		fixedText(weaponCard, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -6, 0, 3),
			Size = UDim2.fromOffset(92, 13),
			Text = "Améliorer",
			TextColor3 = WHITE,
		}, 11)
		priceButton(weaponCard, arsenal.PlanSardines[level] or 0, "Sardines", {
			Name = "Plan",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -104, 1, -4),
			Size = UDim2.fromOffset(78, 28),
		}, function()
			request("BuyPlan", weaponId)
		end)
		fixedText(weaponCard, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -104, 0, 3),
			Size = UDim2.fromOffset(78, 13),
			Text = "+1 plan",
			TextColor3 = WHITE,
		}, 11)
	end

	-- Skins : un clic équipe directement le skin
	heading("Skin", 76)
	local skinRow = ui.frame(mid, {
		Name = "Skins",
		Position = UDim2.fromOffset(0, 94),
		Size = UDim2.new(1, 0, 0, 94),
		BackgroundTransparency = 1,
	})
	local rowPad = Instance.new("UIPadding")
	rowPad.PaddingTop = UDim.new(0, 4)
	rowPad.PaddingLeft = UDim.new(0, 6)
	rowPad.Parent = skinRow
	local rowGrid = Instance.new("UIGridLayout")
	rowGrid.CellSize = UDim2.fromOffset(118, 86)
	rowGrid.CellPadding = UDim2.fromOffset(9, 9)
	rowGrid.SortOrder = Enum.SortOrder.LayoutOrder
	rowGrid.Parent = skinRow
	for i, skinId in skinsOf(weaponId) do
		local skin = Config.WeaponSkins[skinId]
		local tile = smallButton(skinRow, "", WHITE, { LayoutOrder = i }, function()
			armureriePick[weaponId] = skinId
			armurerieFocus = "Skin"
			if skinId ~= worn then
				request("EquipSkin", weaponId, skinId)
			else
				Menu.render()
			end
		end)
		tile.Name = skinId
		local stage = ui.frame(tile, {
			Position = UDim2.fromOffset(4, 4),
			Size = UDim2.new(1, -8, 1, -28),
			BackgroundColor3 = PAPER,
		})
		ui.corner(stage, 8)
		ItemPreview.mount(stage, preview(skinId, wornPaintItem), { Size = UDim2.fromScale(1, 1) })
		fixedText(tile, {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 6, 1, -3),
			Size = UDim2.new(1, -12, 0, 20),
			Text = skin.Name,
			TextWrapped = false,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, 14)
		if skinId == worn then
			check(tile)
		end
		if armurerieFocus == "Skin" and skinId == picked then
			setRing(tile, GOLD, 4)
		end
	end

	-- Coloris (peintures du Catalog) : un clic sur un coloris possédé l'équipe
	-- directement sur l'arme de la classe ; sinon la fiche dit comment l'obtenir.
	local takesPaint = WeaponModels.takesPaint(weaponId, worn)
	heading(if takesPaint then "Coloris" else "Coloris (ce skin garde ses couleurs)", 192)
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Coloris"
	scroll.Position = UDim2.fromOffset(0, 210)
	scroll.Size = UDim2.new(1, 0, 1, -210)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 6
	scroll.ScrollBarImageColor3 = INK
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new()
	scroll.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
	scroll.Parent = mid
	local inner = Instance.new("UIPadding")
	inner.PaddingTop = UDim.new(0, 6)
	inner.PaddingBottom = UDim.new(0, 8)
	inner.PaddingLeft = UDim.new(0, 6)
	inner.PaddingRight = UDim.new(0, 4)
	inner.Parent = scroll
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(66, 66)
	grid.CellPadding = UDim2.fromOffset(9, 9)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = scroll

	local function pickPaint(id: string, owned: boolean)
		armureriePaint[classId] = id
		armurerieFocus = "Coloris"
		if owned and id ~= wornPaint then
			request("Equip", classId, "Peinture", if id == "" then nil else id)
		else
			Menu.render()
		end
	end
	local none = smallButton(scroll, "", PAPER, { LayoutOrder = 0, Name = "Origine" }, function()
		pickPaint("", true)
	end)
	fixedText(none, { Size = UDim2.fromScale(1, 1), Text = "D'origine" }, 12)
	if wornPaint == "" then
		check(none)
	end
	if armurerieFocus == "Coloris" and pickedPaint == "" then
		setRing(none, GOLD, 4)
	end
	for i, item in itemsOf("Peinture") do
		local owned = profile.owned[item.Id] == true
		local tile = smallButton(scroll, "", WHITE, { LayoutOrder = i }, function()
			pickPaint(item.Id, owned)
		end)
		tile.Name = item.Id
		rarityBackdrop(tile, item)
		local view = ItemPreview.mount(tile, preview(worn, item), { Size = UDim2.fromScale(1, 1) })
		if not owned then
			view.ImageTransparency = 0.45
			view.ImageColor3 = Color3.fromRGB(150, 150, 160)
			fixedText(tile, {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, 2, 0, -4),
				Size = UDim2.fromOffset(16, 16),
				Text = "🔒",
			}, 11)
		end
		local bar = ui.frame(tile, {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 2, 1, 4),
			Size = UDim2.new(1, -4, 0, 4),
			BackgroundColor3 = Catalog.RarityColors[item.Rarity],
		})
		ui.corner(bar, 2)
		if wornPaint == item.Id then
			check(tile)
		end
		if armurerieFocus == "Coloris" and pickedPaint == item.Id then
			setRing(tile, GOLD, 4)
		end
	end

	-- Fiche à droite : l'arme telle qu'elle sera (skin choisi + coloris choisi)
	local skin = Config.WeaponSkins[picked]
	local detail = detailCard(content, nil, {
		Position = UDim2.fromOffset(568, 3),
		Size = UDim2.new(1, -571, 1, -6),
	}, 206)
	ItemPreview.mount(detail:FindFirstChild("Scene") :: Instance, preview(picked, paintItem), {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.52),
		Size = UDim2.new(1, -20, 1, -30),
	}, { spin = true, drag = true })
	local cta = {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -10),
		Size = UDim2.new(1, -20, 0, 42),
	}
	local function status(text: string, good: boolean)
		fixedText(detail, {
			Position = UDim2.fromOffset(12, 308),
			Size = UDim2.new(1, -24, 0, 34),
			Text = text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextColor3 = if good then GREEN_DARK else GREY_TEXT,
		}, 13)
	end
	local function done()
		local b = smallButton(detail, "✔ Équipé", GREEN, cta, function() end)
		b.AutoButtonColor = false
	end

	if armurerieFocus == "Coloris" and paintItem then
		local item = paintItem :: any
		local owned = profile.owned[item.Id] == true
		local equipped = wornPaint == item.Id
		detailTexts(detail, 214, item.Name, kindLine(item), rarityInk(item), item.Description or "")
		status(
			if equipped
				then "✔ Porté par " .. Config.Classes[classId].DisplayName
				elseif owned then "Dans ton Casier"
				else "🔒 " .. sourceText(item),
			equipped
		)
		if equipped then
			done()
		elseif owned then
			smallButton(detail, "Équiper", YELLOW, cta, function()
				request("Equip", classId, "Peinture", item.Id)
			end)
		elseif inShopToday(item.Id) then
			smallButton(detail, "Voir en boutique", YELLOW, cta, function()
				shopPick = item.Id
				currentTab = "Boutique"
				shopSection = "Cosmetiques"
				shopSection = "Cosmetiques"
				Menu.render()
			end)
		else
			local b = smallButton(detail, "Pas encore à toi", Color3.fromRGB(225, 220, 210), cta, function() end)
			b.AutoButtonColor = false
			b.TextColor3 = GREY_TEXT
		end
		return
	end

	if armurerieFocus == "Coloris" then
		detailTexts(
			detail,
			214,
			"D'origine",
			"Coloris · " .. weapon.Name,
			GREY_TEXT,
			"L'arme prend la couleur de ton équipe."
		)
		status(if wornPaint == "" then "✔ Porté par " .. Config.Classes[classId].DisplayName else "", true)
		if wornPaint == "" then
			done()
		else
			smallButton(detail, "Remettre", YELLOW, cta, function()
				request("Equip", classId, "Peinture", nil)
			end)
		end
		return
	end

	local available = WeaponModels.skinAvailable(weaponId, picked, skin)
	detailTexts(detail, 214, skin.Name, "Skin · " .. weapon.Name, GREY_TEXT, skin.Description or "")
	local equipped = picked == worn
	status(
		if equipped
			then "✔ Porté par " .. Config.Classes[classId].DisplayName
			elseif available then "Gratuit pour l'instant"
			else "🔒 Modèle 3D bientôt disponible",
		equipped
	)
	if equipped then
		done()
	elseif available then
		smallButton(detail, "Équiper", YELLOW, cta, function()
			request("EquipSkin", weaponId, picked)
		end)
	else
		local b = smallButton(detail, "Bientôt", Color3.fromRGB(225, 220, 210), cta, function() end)
		b.AutoButtonColor = false
		b.TextColor3 = GREY_TEXT
	end
end

----------------------------------------------------------------------
-- Onglet Boutique : fiche de l'objet choisi, liste du jour, packs
----------------------------------------------------------------------
local function priceRow(parent: Instance, item: any, featured: boolean, props: { [string]: any }, size: Vector2)
	local frameProps, align = withoutAlign(props)
	local row = ui.frame(parent, frameProps)
	row.BackgroundTransparency = 1
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.HorizontalAlignment = align or Enum.HorizontalAlignment.Right
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.Padding = UDim.new(0, 8)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = row
	if profile.owned[item.Id] then
		fixedText(row, {
			Size = UDim2.new(1, 0, 1, 0),
			Text = "✔ Dans ton Casier",
			TextColor3 = GREEN_DARK,
			TextXAlignment = if align == Enum.HorizontalAlignment.Center
				then Enum.TextXAlignment.Center
				else Enum.TextXAlignment.Right,
		}, 15)
		return
	end
	local price = Catalog.price(item, featured)
	local order = 0
	for _, currency in { "Coins", "Sardines" } do
		local value = price[currency]
		if value then
			order += 1
			priceButton(row, value, currency, {
				LayoutOrder = order,
				Size = UDim2.fromOffset(size.X, size.Y),
			}, function()
				request("Buy", item.Id, currency)
			end)
		end
	end
end

-- Fenêtre « Offrir » (par-dessus la boutique) : choisir un joueur du serveur, puis
-- lui offrir l'objet montré (en Sardines d'or) ou un pack de Sardines (en Robux).
local function renderGift(item: any, featured: boolean)
	local box = card(content, {
		Name = "Cadeau",
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.new(1, -6, 1, -6),
		BackgroundColor3 = PAPER,
		Active = true, -- les clics ne passent pas aux boutons de la boutique en dessous
	})
	fixedText(box, {
		Position = UDim2.fromOffset(14, 8),
		Size = UDim2.new(1, -80, 0, 28),
		Text = "🎁 Offrir un cadeau",
		TextXAlignment = Enum.TextXAlignment.Left,
	}, 20)
	smallButton(box, "✕", WHITE, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 8),
		Size = UDim2.fromOffset(36, 30),
	}, function()
		giftOpen = false
		giftTarget = nil
		Menu.render()
	end)

	-- À gauche : les joueurs du serveur.
	fixedText(box, {
		Position = UDim2.fromOffset(14, 44),
		Size = UDim2.new(0, 240, 0, 20),
		Text = "À qui ?",
		TextXAlignment = Enum.TextXAlignment.Left,
	}, 15)
	local people = Instance.new("ScrollingFrame")
	people.Name = "Joueurs"
	people.Position = UDim2.fromOffset(14, 68)
	people.Size = UDim2.new(0, 250, 1, -82)
	people.BackgroundTransparency = 1
	people.BorderSizePixel = 0
	people.ScrollBarThickness = 6
	people.ScrollBarImageColor3 = INK
	people.AutomaticCanvasSize = Enum.AutomaticSize.Y
	people.CanvasSize = UDim2.new()
	people.Parent = box
	local peoplePad = Instance.new("UIPadding")
	peoplePad.PaddingTop = UDim.new(0, 4)
	peoplePad.PaddingBottom = UDim.new(0, 4)
	peoplePad.PaddingLeft = UDim.new(0, 4)
	peoplePad.PaddingRight = UDim.new(0, 4)
	peoplePad.Parent = people
	local peopleList = Instance.new("UIListLayout")
	peopleList.Padding = UDim.new(0, 6)
	peopleList.SortOrder = Enum.SortOrder.LayoutOrder
	peopleList.Parent = people
	local others = {}
	for _, other in Players:GetPlayers() do
		if other ~= player then
			table.insert(others, other)
		end
	end
	table.sort(others, function(a, b)
		return a.DisplayName < b.DisplayName
	end)
	local stillHere = false
	for i, other in others do
		local picked = other.UserId == giftTarget
		stillHere = stillHere or picked
		local b = smallButton(people, other.DisplayName, if picked then YELLOW else WHITE, {
			LayoutOrder = i,
			Size = UDim2.new(1, 0, 0, 34),
		}, function()
			giftTarget = other.UserId
			Menu.render()
		end)
		b.Name = "Joueur_" .. other.UserId
		if picked then
			setRing(b, GOLD, 4)
		end
	end
	if #others == 0 then
		fixedText(people, {
			Size = UDim2.new(1, 0, 0, 60),
			Text = "Personne d'autre sur le serveur pour l'instant",
			TextColor3 = GREY_TEXT,
		}, 13)
	end
	if not stillHere then
		giftTarget = nil
	end

	-- À droite : ce qu'on peut offrir.
	local right = ui.frame(box, {
		Position = UDim2.fromOffset(282, 44),
		Size = UDim2.new(1, -296, 1, -58),
		BackgroundTransparency = 1,
	})
	if not giftTarget then
		fixedText(right, {
			Size = UDim2.new(1, 0, 0, 40),
			Text = "Choisis d'abord un joueur à gauche",
			TextColor3 = GREY_TEXT,
		}, 14)
		return
	end
	local target = Players:GetPlayerByUserId(giftTarget :: number)
	local targetId = giftTarget :: number
	local targetName = if target then target.DisplayName else "?"
	fixedText(right, {
		Size = UDim2.new(1, 0, 0, 20),
		Text = "Pour " .. targetName,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, 15)
	local itemCard = card(right, {
		Position = UDim2.fromOffset(0, 26),
		Size = UDim2.new(1, 0, 0, 60),
		BackgroundColor3 = WHITE,
	})
	local thumb = ui.frame(itemCard, { Position = UDim2.fromOffset(8, 6), Size = UDim2.fromOffset(46, 46) })
	ui.corner(thumb, 8)
	rarityBackdrop(thumb, item)
	ItemPreview.mount(thumb, item, { Size = UDim2.fromScale(1, 1) })
	fixedText(itemCard, {
		Position = UDim2.fromOffset(62, 4),
		Size = UDim2.new(1, -200, 0, 22),
		Text = item.Name,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = false,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, 15)
	local left = profile.giftsLeft or Config.Gifts.MaxPerDay
	fixedText(itemCard, {
		Position = UDim2.fromOffset(62, 28),
		Size = UDim2.new(1, -200, 0, 18),
		Text = string.format("Cadeaux en Sardines restants aujourd'hui : %d", math.max(0, left)),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = GREY_TEXT,
		TextWrapped = false,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, 11)
	local cost = Catalog.price(item, featured).Sardines
	if cost then
		priceButton(itemCard, cost, "Sardines", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.fromOffset(120, 38),
		}, function()
			request("GiftItem", targetId, item.Id)
		end)
	end

	fixedText(right, {
		Position = UDim2.fromOffset(0, 98),
		Size = UDim2.new(1, 0, 0, 20),
		Text = "Ou un pack de Sardines d'or (Robux)",
		TextXAlignment = Enum.TextXAlignment.Left,
	}, 15)
	local order = 0
	for _, product in Config.Products do
		if product.Kind == "Cadeau" then
			order += 1
			local c = card(right, {
				Position = UDim2.fromOffset(0, 122 + (order - 1) * 50),
				Size = UDim2.new(1, 0, 0, 44),
				BackgroundColor3 = Color3.fromRGB(225, 240, 255),
			})
			amount(c, product.Sardines, "Sardines", 17, {
				Position = UDim2.fromOffset(8, 0),
				Size = UDim2.new(0, 80, 1, 0),
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
			})
			fixedText(c, {
				Position = UDim2.fromOffset(94, 0),
				Size = UDim2.new(1, -190, 1, 0),
				Text = product.Name,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextColor3 = GREY_TEXT,
			}, 12)
			local configured = product.ProductId ~= 0
			smallButton(
				c,
				if configured then priceOf(product.ProductId) else "Bientôt",
				if configured then GREEN else GREY,
				{
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -6, 0.5, 0),
					Size = UDim2.fromOffset(82, 30),
				},
				function()
					if not configured then
						showToast("Cette offre arrive bientôt", false)
						return
					end
					-- Le serveur note l'ami d'abord, puis on ouvre la fenêtre d'achat Roblox.
					task.spawn(function()
						local ok, success, message = pcall(function()
							return metaRemote:InvokeServer("GiftIntent", targetId, product.Key)
						end)
						if ok and success then
							MarketplaceService:PromptProductPurchase(player, product.ProductId)
						else
							showToast(
								if ok and message ~= "" then message else "Le serveur ne répond pas, réessaie",
								false
							)
						end
					end)
				end
			)
		end
	end
end

-- Fenêtre d'un coffre : toutes les chances (affichées avant tout achat), Ouvrir, Acheter.
local LOOT_NAMES = {
	coins = "Pièces",
	passXp = "XP de passe",
	plans = "Plan d'arme",
	sardines = "Sardines d'or",
	item = "Cosmétique",
}
local function renderChest(chestId: string)
	local def = Config.Chests.Types[chestId]
	local box = card(content, {
		Name = "FenetreCoffre",
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.new(1, -6, 1, -6),
		BackgroundColor3 = PAPER,
		Active = true,
	})
	local badge = ui.frame(box, {
		Position = UDim2.fromOffset(14, 10),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = def.Color,
	})
	ui.corner(badge, 6)
	ui.stroke(badge, 2)
	fixedText(box, {
		Position = UDim2.fromOffset(50, 8),
		Size = UDim2.new(1, -110, 0, 30),
		Text = def.Name,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, 22)
	smallButton(box, "✕", WHITE, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 8),
		Size = UDim2.fromOffset(36, 30),
	}, function()
		chestOpen = nil
		Menu.render()
	end)
	fixedText(box, {
		Position = UDim2.fromOffset(14, 44),
		Size = UDim2.new(1, -28, 0, 20),
		Text = string.format("Contenu : %d tirages. Chances de chaque tirage :", def.Drops),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = GREY_TEXT,
	}, 14)
	local total = 0
	for _, entry in def.Loot do
		total += entry.Weight
	end
	for i, entry in def.Loot do
		local what = LOOT_NAMES[entry.Kind] or entry.Kind
		if entry.Kind == "coins" then
			what = string.format("%d à %d Pièces", entry.Min, entry.Max)
		elseif entry.Kind == "item" then
			what = "Cosmétique " .. (Catalog.RarityNames[entry.Rarity] or entry.Rarity)
		elseif entry.Amount then
			what = string.format("%d %s", entry.Amount, what)
		end
		local row = card(box, {
			Position = UDim2.fromOffset(14, 68 + (i - 1) * 34),
			Size = UDim2.new(1, -28, 0, 30),
			BackgroundColor3 = WHITE,
		})
		fixedText(row, {
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -100, 1, 0),
			Text = what,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, 14)
		fixedText(row, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -10, 0, 0),
			Size = UDim2.fromOffset(90, 30),
			Text = string.format("%.1f %%", entry.Weight / total * 100),
			TextXAlignment = Enum.TextXAlignment.Right,
		}, 14)
	end
	fixedText(box, {
		Position = UDim2.new(0, 14, 1, -84),
		Size = UDim2.new(1, -28, 0, 18),
		Text = string.format(
			"Gagné à la victoire : %s %% de chances. Un cosmétique déjà à toi devient des Pièces.",
			math.floor(Config.Chests.WinDrop[chestId] * 1000 + 0.5) / 10
		),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = GREY_TEXT,
	}, 12)
	local stock = (profile.chests or {})[chestId] or 0
	local open = smallButton(box, string.format("Ouvrir (%d)", stock), if stock > 0 then GREEN else GREY, {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 14, 1, -12),
		Size = UDim2.fromOffset(160, 44),
	}, function()
		if stock > 0 then
			request("OpenChest", chestId)
		else
			showToast("Gagne ce coffre en remportant des parties", false)
		end
	end)
	open.Name = "Ouvrir"
	if def.Sardines and def.Sardines > 0 and not player:GetAttribute("CoffresPayantsInterdits") then
		local buy = priceButton(box, def.Sardines, "Sardines", {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -14, 1, -12),
			Size = UDim2.fromOffset(160, 44),
		}, function()
			request("BuyChest", chestId)
		end)
		buy.Name = "Acheter"
	end
end

----------------------------------------------------------------------
-- Onglet Inventaire : mes coffres, à ouvrir (animation ChestOpening)
----------------------------------------------------------------------
local function renderInventaire()
	fixedText(content, {
		Position = UDim2.fromOffset(6, 0),
		Size = UDim2.new(1, -12, 0, 26),
		Text = "Mes coffres",
		TextXAlignment = Enum.TextXAlignment.Left,
	}, 20)
	fixedText(content, {
		Position = UDim2.fromOffset(6, 26),
		Size = UDim2.new(1, -12, 0, 18),
		Text = "Gagne des coffres en remportant des parties, ou prends-en en boutique.",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = GREY_TEXT,
	}, 13)
	local grid = ui.frame(content, {
		Name = "Coffres",
		Position = UDim2.fromOffset(0, 52),
		Size = UDim2.new(1, 0, 1, -52),
		BackgroundTransparency = 1,
	})
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 4)
	pad.PaddingLeft = UDim.new(0, 6)
	pad.Parent = grid
	local layout = Instance.new("UIGridLayout")
	layout.CellSize = UDim2.new(0.25, -12, 0, 250)
	layout.CellPadding = UDim2.fromOffset(10, 10)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = grid
	local chests = profile.chests or {}
	for i, chestId in Config.Chests.Order do
		local def = Config.Chests.Types[chestId]
		local stock = chests[chestId] or 0
		local c = card(grid, { LayoutOrder = i, BackgroundColor3 = if stock > 0 then WHITE else PAPER })
		c.Name = chestId
		local stage = ui.frame(c, {
			Position = UDim2.fromOffset(8, 8),
			Size = UDim2.new(1, -16, 0, 130),
			BackgroundColor3 = tint(def.Color, 0.6),
		})
		ui.corner(stage, 8)
		ChestOpening.mountIcon(stage, chestId)
		fixedText(c, {
			Position = UDim2.fromOffset(6, 142),
			Size = UDim2.new(1, -12, 0, 22),
			Text = def.Name,
		}, 16)
		fixedText(c, {
			Position = UDim2.fromOffset(6, 164),
			Size = UDim2.new(1, -12, 0, 18),
			Text = if stock > 0 then string.format("x%d", stock) else "aucun",
			TextColor3 = if stock > 0 then GREEN_DARK else GREY_TEXT,
		}, 15)
		local open = smallButton(c, "Ouvrir", if stock > 0 then GREEN else GREY, {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -10),
			Size = UDim2.new(1, -24, 0, 40),
		}, function()
			if stock > 0 then
				request("OpenChest", chestId)
			else
				showToast("Gagne ce coffre en remportant des parties", false)
			end
		end)
		open.Name = "Ouvrir"
	end
end

local function renderBoutique()
	local shop = profile.shop
	local list = { shop.featured }
	for _, id in shop.offers do
		table.insert(list, id)
	end
	if not shopPick or not table.find(list, shopPick) then
		shopPick = shop.featured
	end
	local item = Catalog.get(shopPick) :: any
	local isFeatured = shopPick == shop.featured
	local myClass = Config.Classes[(player:GetAttribute("Class") :: string?) or Config.DefaultClass]
	local weaponId = if myClass then myClass.Weapon else nil

	-- Fiche (à gauche)
	local detail = detailCard(content, item, {
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.new(0, 290, 1, -6),
	}, 232, weaponId)
	local scene = detail:FindFirstChild("Scene") :: Instance
	if isFeatured then
		local tag = ui.frame(scene, {
			Position = UDim2.fromOffset(10, 10),
			Size = UDim2.fromOffset(176, 24),
			BackgroundColor3 = INK,
		})
		ui.corner(tag, 8)
		local tagText = fixedText(tag, {
			Size = UDim2.fromScale(1, 1),
			TextColor3 = YELLOW,
		}, 13)
		addTimer(tagText, function()
			return "★ Vedette encore " .. Clock.format(Clock.secondsToNextWeek())
		end)
		local badge = ui.frame(scene, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -10, 0, 10),
			Size = UDim2.fromOffset(62, 28),
			BackgroundColor3 = Color3.fromRGB(230, 50, 50),
			Rotation = 6,
		})
		ui.corner(badge, 8)
		ui.stroke(badge, 2)
		fixedText(badge, {
			Size = UDim2.fromScale(1, 1),
			Text = string.format("-%d %%", Config.Economy.FeaturedDiscount * 100),
			TextColor3 = WHITE,
		}, 17)
	end
	if Config.Gifts.Enabled and Catalog.price(item, isFeatured).Sardines then
		local giftButton = smallButton(scene, "🎁 Offrir", WHITE, {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -10, 1, -10),
			Size = UDim2.fromOffset(92, 30),
		}, function()
			giftOpen = true
			Menu.render()
		end)
		giftButton.Name = "Offrir"
	end
	detailTexts(detail, 240, item.Name, kindLine(item), rarityInk(item), item.Description or "")
	priceRow(detail, item, isFeatured, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -10),
		Size = UDim2.new(1, -20, 0, 42),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
	}, Vector2.new(126, 42))

	-- Liste du jour (à droite)
	local right = ui.frame(content, {
		Position = UDim2.fromOffset(306, 0),
		Size = UDim2.new(1, -306, 1, 0),
		BackgroundTransparency = 1,
	})
	fixedText(right, {
		Size = UDim2.new(0.5, 0, 0, 24),
		Text = "Boutique du jour",
		TextXAlignment = Enum.TextXAlignment.Left,
	}, 18)
	local timer = fixedText(right, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0.5, 0, 0, 24),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = GREY_TEXT,
	}, 13)
	addTimer(timer, function()
		return "nouvelle boutique dans " .. Clock.format(Clock.secondsToNextDay())
	end)

	local rows = Instance.new("ScrollingFrame")
	rows.Name = "Offres"
	rows.Position = UDim2.fromOffset(0, 26)
	rows.Size = UDim2.new(1, 0, 0, 282)
	rows.BackgroundTransparency = 1
	rows.BorderSizePixel = 0
	rows.ScrollBarThickness = 6
	rows.ScrollBarImageColor3 = INK
	rows.ScrollingDirection = Enum.ScrollingDirection.Y
	rows.AutomaticCanvasSize = Enum.AutomaticSize.Y
	rows.CanvasSize = UDim2.new()
	rows.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
	rows.Parent = right
	local rowsPad = Instance.new("UIPadding")
	rowsPad.PaddingTop = UDim.new(0, 4)
	rowsPad.PaddingBottom = UDim.new(0, 4)
	rowsPad.PaddingLeft = UDim.new(0, 4)
	rowsPad.PaddingRight = UDim.new(0, 4)
	rowsPad.Parent = rows
	local rowsList = Instance.new("UIListLayout")
	rowsList.Padding = UDim.new(0, 6)
	rowsList.SortOrder = Enum.SortOrder.LayoutOrder
	rowsList.Parent = rows

	for i, id in list do
		local offer = Catalog.get(id) :: any
		if offer then
			local featured = i == 1
			local row = smallButton(rows, "", if featured then Color3.fromRGB(255, 243, 196) else WHITE, {
				LayoutOrder = i,
				Size = UDim2.new(1, 0, 0, 50),
			}, function()
				shopPick = id
				Menu.render()
			end)
			row.Name = id
			if id == shopPick then
				setRing(row, GOLD, 4)
			end
			local strip = ui.frame(row, {
				Position = UDim2.fromOffset(-1, -6),
				Size = UDim2.new(0, 6, 1, 12),
				BackgroundColor3 = Catalog.RarityColors[offer.Rarity],
			})
			ui.corner(strip, 3)
			local thumb = ui.frame(row, { Position = UDim2.fromOffset(12, 0), Size = UDim2.fromOffset(38, 38) })
			ui.corner(thumb, 8)
			rarityBackdrop(thumb, offer)
			ItemPreview.mount(thumb, offer, { Size = UDim2.fromScale(1, 1) })
			fixedText(row, {
				Position = UDim2.fromOffset(58, -1),
				Size = UDim2.new(1, -280, 0, 20),
				Text = if featured then "★ " .. offer.Name else offer.Name,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = false,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, 16)
			fixedText(row, {
				Position = UDim2.fromOffset(58, 20),
				Size = UDim2.new(1, -280, 0, 16),
				Text = if featured
					then string.format("%s · -%d %%", kindLine(offer), Config.Economy.FeaturedDiscount * 100)
					else kindLine(offer),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextColor3 = rarityInk(offer),
				TextWrapped = false,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, 12)
			priceRow(row, offer, featured, {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -8, 0.5, 0),
				Size = UDim2.fromOffset(210, 32),
			}, Vector2.new(98, 32))
		end
	end

	-- Packs de Sardines d'or et offres (Trousse, Café, Carte du Port)
	fixedText(right, {
		Position = UDim2.fromOffset(0, 314),
		Size = UDim2.new(0.5, 0, 0, 20),
		Text = "Sardines d'or et offres",
		TextXAlignment = Enum.TextXAlignment.Left,
	}, 16)
	fixedText(right, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 314),
		Size = UDim2.new(0.5, 0, 0, 20),
		Text = "chances des coffres affichées",
		TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = GREY_TEXT,
	}, 12)
	local packs = Instance.new("ScrollingFrame")
	packs.Name = "Packs"
	packs.Position = UDim2.fromOffset(0, 336)
	packs.Size = UDim2.new(1, 0, 1, -336)
	packs.BackgroundTransparency = 1
	packs.BorderSizePixel = 0
	packs.ScrollBarThickness = 6
	packs.ScrollBarImageColor3 = INK
	packs.ScrollingDirection = Enum.ScrollingDirection.Y
	packs.AutomaticCanvasSize = Enum.AutomaticSize.Y
	packs.CanvasSize = UDim2.new()
	packs.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
	packs.Parent = right
	local packsPad = Instance.new("UIPadding")
	packsPad.PaddingTop = UDim.new(0, 3)
	packsPad.PaddingBottom = UDim.new(0, 3)
	packsPad.PaddingLeft = UDim.new(0, 3)
	packsPad.PaddingRight = UDim.new(0, 3)
	packsPad.Parent = packs
	local packGrid = Instance.new("UIGridLayout")
	packGrid.CellSize = UDim2.new(0.5, -4, 0, 40)
	packGrid.CellPadding = UDim2.fromOffset(8, 8)
	packGrid.SortOrder = Enum.SortOrder.LayoutOrder
	packGrid.Parent = packs

	local BLUE_CARD = Color3.fromRGB(225, 240, 255)
	local OFFER_CARD = Color3.fromRGB(255, 240, 205)
	local function buyButton(c: Instance, text: string, color: Color3, onClick: () -> ())
		smallButton(c, text, color, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -5, 0.5, 0),
			Size = UDim2.fromOffset(82, 30),
		}, onClick)
	end
	local function robuxButton(c: Instance, id: number, key: string, isPass: boolean?)
		local configured = id ~= 0
		buyButton(
			c,
			if configured then priceOf(id, isPass) else "Bientôt",
			if configured then GREEN else GREY,
			function()
				if not configured then
					showToast("Cette offre arrive bientôt", false)
					return
				end
				trackShop("Fenetre", key)
				if isPass then
					MarketplaceService:PromptGamePassPurchase(player, id)
				else
					MarketplaceService:PromptProductPurchase(player, id)
				end
			end
		)
	end
	-- Carte d'offre : titre, ligne grise (ou minuteur), bouton à droite.
	local function offerCard(order: number, title: string, sub: string | () -> string): Frame
		local c = card(packs, { LayoutOrder = order, BackgroundColor3 = OFFER_CARD })
		fixedText(c, {
			Position = UDim2.fromOffset(8, 2),
			Size = UDim2.new(1, -100, 0, 20),
			Text = title,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = false,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, 13)
		local line = fixedText(c, {
			Position = UDim2.fromOffset(8, 20),
			Size = UDim2.new(1, -100, 0, 16),
			Text = "",
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = GREY_TEXT,
			TextWrapped = false,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, 11)
		if typeof(sub) == "function" then
			addTimer(line, sub)
		else
			line.Text = sub
		end
		return c
	end

	local firstPacks = profile.firstPacks or {}
	local bought = profile.bought or {}
	local boosts = profile.boosts or { stock = 0, left = 0 }
	local passes = profile.passes or {}
	local order = 0
	for _, product in Config.Products do
		order += 1
		local kind = product.Kind or "Sardines"
		if kind == "Sardines" then
			local double = Config.Economy.FirstPurchaseBonus and not firstPacks[product.Key]
			local c = card(packs, { LayoutOrder = order, BackgroundColor3 = BLUE_CARD })
			amount(c, if double then product.Sardines * 2 else product.Sardines, "Sardines", 17, {
				Position = UDim2.fromOffset(8, 0),
				Size = UDim2.new(0, 70, 1, 0),
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
			})
			fixedText(c, {
				Position = UDim2.fromOffset(84, 0),
				Size = UDim2.new(1, -176, 1, 0),
				Text = if double then "x2 au 1er achat !" else product.Name,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextColor3 = if double then GREEN_DARK else GREY_TEXT,
			}, 12)
			robuxButton(c, product.ProductId, product.Key)
		elseif kind == "Trousse" and not (product.OncePerAccount and bought[product.Key]) then
			local c = offerCard(
				order - 100, -- l'offre de bienvenue passe en premier
				product.Name,
				string.format("%d Sardines + casquette + %d cafés", product.Sardines or 0, product.Boosts or 0)
			)
			robuxButton(c, product.ProductId, product.Key)
		elseif kind == "Boost" then
			local c = offerCard(
				order,
				product.Name,
				string.format("XP x%d pendant %d min", Config.Boosts.XpMultiplier, Config.Boosts.Minutes)
			)
			robuxButton(c, product.ProductId, product.Key)
		end
	end
	-- Café payé en Sardines d'or, et réserve de cafés.
	order += 1
	local cafe = offerCard(order, "Café en Sardines", "XP x" .. Config.Boosts.XpMultiplier .. " tout de suite")
	buyButton(cafe, "🐟 " .. Config.Boosts.SardinePrice, YELLOW, function()
		request("BuyBoost")
	end)
	order += 1
	local boostEnd = profile.boostEnd or 0
	local reserve = offerCard(order, string.format("Mes cafés : %d", boosts.stock), function()
		local left = boostEnd - os.clock()
		if left > 0 then
			return "En cours : encore " .. Clock.format(left)
		end
		return "Aucun café en cours"
	end)
	if boosts.stock > 0 then
		buyButton(reserve, "Boire", GREEN, function()
			request("UseBoost")
		end)
	end
	for _, pass in Config.GamePasses do
		order += 1
		local owned = passes[pass.Key] == true
		local c = offerCard(
			order,
			pass.Name,
			if owned
				then "Active à vie ✔"
				else "+" .. math.floor(pass.CoinBonus * 100 + 0.5) .. " % de Pièces, à vie"
		)
		if not owned then
			robuxButton(c, pass.GamePassId, pass.Key, true)
		end
	end
	-- Abonnement Club du Port : Sardines chaque jour et bonus d'XP, payé chaque mois en Robux.
	local club = profile.club or {}
	for _, sub in Config.Subscriptions do
		order += 1
		local member = club[sub.Key] == true
		local c = offerCard(
			order - 50, -- juste après l'offre de bienvenue
			sub.Name,
			if member
				then string.format(
					"Membre ✔ %s",
					if profile.clubToday
						then "Sardines du jour reçues"
						else "+" .. sub.DailySardines .. " 🐟 par jour"
				)
				else string.format(
					"+%d 🐟 par jour, +%d %% d'XP",
					sub.DailySardines,
					math.floor((sub.XpBonus or 0) * 100 + 0.5)
				)
		)
		if not member then
			local configured = sub.SubscriptionId ~= ""
			buyButton(
				c,
				if configured then string.format("R$ %d/mois", sub.Robux) else "Bientôt",
				if configured then GREEN else GREY,
				function()
					if not configured then
						showToast("Cette offre arrive bientôt", false)
						return
					end
					trackShop("Fenetre", sub.Key)
					local ok, err = pcall(function()
						(MarketplaceService :: any):PromptSubscriptionPurchase(player, sub.SubscriptionId)
					end)
					if not ok then
						warn("[Pétaradeurs] Abonnement :", err)
						showToast("Achat impossible pour l'instant", false)
					end
				end
			)
		end
	end
	if giftOpen then
		renderGift(item, isFeatured)
	end
end

-- Boutique, section Coffres : une grande carte par coffre (image, rareté, contenu,
-- chances de victoire) et le bouton pour le prendre (gratuit pendant les essais).
local function renderShopChests()
	local grid = ui.frame(content, {
		Name = "Coffres",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	})
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 4)
	pad.PaddingLeft = UDim.new(0, 6)
	pad.Parent = grid
	local layout = Instance.new("UIGridLayout")
	layout.CellSize = UDim2.new(0.25, -12, 1, -12)
	layout.CellPadding = UDim2.fromOffset(10, 10)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = grid
	local chests = profile.chests or {}
	for i, chestId in Config.Chests.Order do
		local def = Config.Chests.Types[chestId]
		local rarityColor = Catalog.RarityColors[def.Rarity] or GREY
		local c = card(grid, { LayoutOrder = i, BackgroundColor3 = WHITE })
		c.Name = chestId
		setRing(c, rarityColor, 3)
		local stage = ui.frame(c, {
			Position = UDim2.fromOffset(8, 8),
			Size = UDim2.new(1, -16, 0, 170),
			BackgroundColor3 = tint(rarityColor, 0.75),
		})
		ui.corner(stage, 8)
		ChestOpening.mountIcon(stage, chestId)
		fixedText(c, {
			Position = UDim2.fromOffset(6, 182),
			Size = UDim2.new(1, -12, 0, 22),
			Text = def.Name,
		}, 17)
		fixedText(c, {
			Position = UDim2.fromOffset(6, 204),
			Size = UDim2.new(1, -12, 0, 16),
			Text = Catalog.RarityNames[def.Rarity] or "",
			TextColor3 = rarityInk({ Rarity = def.Rarity }),
		}, 13)
		local loot = def.Loot[1]
		fixedText(c, {
			Position = UDim2.fromOffset(6, 222),
			Size = UDim2.new(1, -12, 0, 34),
			Text = if #def.Loot == 1
					and loot.Kind == "coins"
					and loot.Min == loot.Max
				then string.format("Contient %d 💰", loot.Min)
				else string.format("%d tirages", def.Drops),
			TextColor3 = GREY_TEXT,
		}, 13)
		local stock = chests[chestId] or 0
		if stock > 0 then
			fixedText(c, {
				Position = UDim2.fromOffset(6, 256),
				Size = UDim2.new(1, -12, 0, 16),
				Text = string.format("Dans ton inventaire : %d", stock),
				TextColor3 = GREEN_DARK,
			}, 12)
		end
		local cta = {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -10),
			Size = UDim2.new(1, -24, 0, 40),
		}
		local price = def.Sardines
		if price == 0 then
			local b = smallButton(c, "Gratuit", GREEN, cta, function()
				request("BuyChest", chestId)
			end)
			b.Name = "Prendre"
		elseif price and not player:GetAttribute("CoffresPayantsInterdits") then
			local b = priceButton(c, price, "Sardines", cta, function()
				chestOpen = chestId -- chances affichées avant tout achat
				Menu.render()
			end)
			b.Name = "Prendre"
		else
			smallButton(c, "En jouant seulement", Color3.fromRGB(225, 220, 210), cta, function()
				showToast("Gagne ce coffre en remportant des parties", false)
			end)
		end
	end
	if chestOpen and Config.Chests.Types[chestOpen] then
		renderChest(chestOpen)
	end
end

-- Onglet Boutique : deux sections, Cosmétiques et Coffres.
local function renderShop()
	local outer = content
	for i, entry in { { "Cosmetiques", "✨ Cosmétiques" }, { "Coffres", "🎁 Coffres" } } do
		local id, text = entry[1], entry[2]
		local b = smallButton(outer, text, if shopSection == id then YELLOW else WHITE, {
			Position = UDim2.fromOffset(3 + (i - 1) * 156, 0),
			Size = UDim2.fromOffset(150, 32),
		}, function()
			shopSection = id
			chestOpen = nil
			giftOpen = false
			Menu.render()
		end)
		b.Name = "Section_" .. id
	end
	local inner = ui.frame(outer, {
		Name = "Section",
		Position = UDim2.fromOffset(0, 38),
		Size = UDim2.new(1, 0, 1, -38),
		BackgroundTransparency = 1,
	})
	content = inner
	local ok, err = pcall(if shopSection == "Coffres" then renderShopChests else renderBoutique)
	content = outer
	if not ok then
		error(err, 0)
	end
end

----------------------------------------------------------------------
-- Onglet Missions
----------------------------------------------------------------------
local function missionRow(parent: Instance, entry: any, order: number, kind: string)
	local def = Missions.get(entry.id)
	if not def then
		return
	end
	local row = card(parent, {
		Size = UDim2.new(1, -10, 0, 50),
		LayoutOrder = order,
		BackgroundColor3 = if entry.done then Color3.fromRGB(215, 245, 205) else WHITE,
	})
	label(row, {
		Position = UDim2.fromOffset(10, 4),
		Size = UDim2.new(0.55, -10, 0, 24),
		Text = (if entry.done then "✔ " else "") .. Missions.text(def),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, 18)
	label(row, {
		Position = UDim2.new(0, 10, 0, 28),
		Size = UDim2.new(0.55, -10, 0, 18),
		Text = Catalog.describe(Missions.rewardFor(kind)),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Color3.fromRGB(110, 90, 40),
	}, 14)
	local bar = ui.frame(row, {
		Position = UDim2.new(0.58, 0, 0.5, -9),
		Size = UDim2.new(0.4, -10, 0, 18),
		BackgroundColor3 = Color3.fromRGB(70, 60, 65),
	})
	ui.corner(bar, 9)
	local fill = ui.frame(bar, {
		Size = UDim2.fromScale(math.clamp(entry.p / def.Target, 0, 1), 1),
		BackgroundColor3 = if entry.done then GREEN else YELLOW,
	})
	ui.corner(fill, 9)
	label(bar, {
		Size = UDim2.fromScale(1, 1),
		Text = string.format("%d / %d", math.floor(entry.p), def.Target),
		TextColor3 = WHITE,
		TextStrokeTransparency = 0.2,
	}, 14)
end

local function section(parent: Instance, text: string, order: number, timerFn: (() -> string)?)
	local t = label(parent, {
		Size = UDim2.new(1, -10, 0, 26),
		LayoutOrder = order,
		Text = text,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, 20)
	if timerFn then
		addTimer(t, function()
			return text .. " · " .. timerFn()
		end)
	end
end

local function renderMissions()
	-- Connexion 7 jours
	local login = ui.frame(content, { Size = UDim2.new(1, 0, 0, 74), BackgroundTransparency = 1 })
	label(login, {
		Size = UDim2.new(1, 0, 0, 22),
		Text = "Connexion · une récompense par jour",
		TextXAlignment = Enum.TextXAlignment.Left,
	}, 18)
	local today = ((math.max(profile.login.count, 1) - 1) % #Missions.LoginRewards) + 1
	for i, reward in Missions.LoginRewards do
		local width = 1 / #Missions.LoginRewards
		local c = card(login, {
			Position = UDim2.new(width * (i - 1), 0, 0, 26),
			Size = UDim2.new(width, -6, 0, 46),
			BackgroundColor3 = if i == today then YELLOW elseif i < today then Color3.fromRGB(215, 245, 205) else WHITE,
		})
		label(c, { Position = UDim2.fromOffset(4, 2), Size = UDim2.new(1, -8, 0, 16), Text = "Jour " .. i }, 14)
		label(
			c,
			{ Position = UDim2.fromOffset(4, 20), Size = UDim2.new(1, -8, 0, 22), Text = Catalog.describe(reward) },
			13
		)
	end

	local scroll = Instance.new("ScrollingFrame")
	scroll.Position = UDim2.fromOffset(0, 82)
	scroll.Size = UDim2.new(1, 0, 1, -82)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 6
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new()
	scroll.Parent = content
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 6)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = scroll

	local m = profile.missions
	local order = 0
	local function nextOrder(): number
		order += 1
		return order
	end
	section(scroll, "Missions du jour", nextOrder(), function()
		return "nouvelles dans " .. Clock.format(Clock.secondsToNextDay())
	end)
	for _, entry in m.daily do
		missionRow(scroll, entry, nextOrder(), "daily")
	end
	section(scroll, "Missions de la semaine", nextOrder(), function()
		return "nouvelles dans " .. Clock.format(Clock.secondsToNextWeek())
	end)
	for _, entry in m.weekly do
		missionRow(scroll, entry, nextOrder(), "weekly")
	end
	section(scroll, "Missions de classe (XP de classe)", nextOrder(), nil)
	for _, id in classOrder() do
		local entry = m.class[id]
		if entry then
			missionRow(scroll, entry, nextOrder(), "class")
		end
	end
	-- Arbres de récompenses : prochaine récompense du compte et de chaque classe.
	local trees = profile.trees
	if trees then
		section(scroll, "Arbres de récompenses", nextOrder(), nil)
		local function treeRow(title: string, info: any)
			local row = card(scroll, { Size = UDim2.new(1, -10, 0, 40), LayoutOrder = nextOrder() })
			row.Name = "Arbre"
			fixedText(row, {
				Position = UDim2.fromOffset(10, 0),
				Size = UDim2.new(0.4, -10, 1, 0),
				Text = string.format("%s · niveau %d", title, info.level),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = false,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, 14)
			fixedText(row, {
				Position = UDim2.new(0.4, 0, 0, 0),
				Size = UDim2.new(0.6, -10, 1, 0),
				Text = if info.next
					then string.format("Niveau %d : %s", info.next.Level, info.next.text)
					else "Arbre terminé ✔",
				TextXAlignment = Enum.TextXAlignment.Right,
				TextColor3 = if info.next then INK else GREEN_DARK,
				TextWrapped = false,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, 13)
		end
		treeRow("Compte", trees.compte)
		for _, id in classOrder() do
			local info = trees.classes[id]
			if info then
				treeRow(Config.Classes[id].DisplayName, info)
			end
		end
	end
end

----------------------------------------------------------------------
-- Onglet Passe
----------------------------------------------------------------------
local function renderPasse()
	local S = Config.Season
	local pass = profile.pass
	local header = ui.frame(content, { Size = UDim2.new(1, 0, 0, 70), BackgroundTransparency = 1 })
	local title = label(header, {
		Size = UDim2.new(0.6, 0, 0, 26),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, 22)
	addTimer(title, function()
		if not profile.seasonActive then
			return S.Name .. " · hors saison"
		end
		return S.Name .. " · fin dans " .. Clock.format(Clock.seasonEnd() - Clock.now())
	end)
	local into = pass.xp - pass.tier * S.TierXp
	local maxed = pass.tier >= S.Tiers
	label(header, {
		Position = UDim2.fromOffset(0, 30),
		Size = UDim2.new(0.25, 0, 0, 30),
		Text = string.format("Palier %d / %d", pass.tier, S.Tiers),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, 22)
	local bar = ui.frame(header, {
		Position = UDim2.new(0.25, 0, 0, 36),
		Size = UDim2.new(0.35, 0, 0, 20),
		BackgroundColor3 = Color3.fromRGB(70, 60, 65),
	})
	ui.corner(bar, 10)
	local fill = ui.frame(bar, {
		Size = UDim2.fromScale(if maxed then 1 else math.clamp(into / S.TierXp, 0, 1), 1),
		BackgroundColor3 = YELLOW,
	})
	ui.corner(fill, 10)
	label(bar, {
		Size = UDim2.fromScale(1, 1),
		Text = if maxed then "Passe terminé !" else string.format("%d / %d XP", into, S.TierXp),
		TextColor3 = WHITE,
		TextStrokeTransparency = 0.2,
	}, 14)
	if pass.premium then
		label(header, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 10),
			Size = UDim2.new(0.36, 0, 0, 50),
			Text = "⭐ Passe premium actif",
			TextColor3 = Color3.fromRGB(180, 120, 0),
		}, 22)
	else
		smallButton(header, string.format("⭐ Passe premium : %d 🐟", S.PremiumSardines), GOLD, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 10),
			Size = UDim2.new(0.36, 0, 0, 50),
		}, function()
			request("BuyPremium")
		end)
	end

	label(content, {
		Position = UDim2.new(0, 0, 0, 98),
		Size = UDim2.new(0, 80, 0, 22),
		Text = "Gratuit",
	}, 16)
	label(content, {
		Position = UDim2.new(0, 0, 0, 98 + 120),
		Size = UDim2.new(0, 80, 0, 22),
		Text = "Premium",
		TextColor3 = Color3.fromRGB(180, 120, 0),
	}, 16)

	local scroll = Instance.new("ScrollingFrame")
	scroll.Position = UDim2.fromOffset(84, 76)
	scroll.Size = UDim2.new(1, -84, 1, -76)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 8
	scroll.ScrollingDirection = Enum.ScrollingDirection.X
	scroll.CanvasSize = UDim2.fromOffset(S.Tiers * 104, 0)
	scroll.Parent = content

	local function cell(tier: number, track: string, y: number)
		local reward = Season.reward(tier, track)
		local reached = pass.tier >= tier
		local locked = track == "premium" and not pass.premium
		local c = card(scroll, {
			Position = UDim2.fromOffset((tier - 1) * 104 + 2, y),
			Size = UDim2.fromOffset(96, 108),
			BackgroundColor3 = if not reward
				then Color3.fromRGB(235, 235, 235)
				elseif reached and not locked then Color3.fromRGB(215, 245, 205)
				elseif track == "premium" then Color3.fromRGB(255, 236, 170)
				else WHITE,
		})
		local item = reward and reward.item and Catalog.get(reward.item)
		if item then
			local thumb = ui.frame(c, { Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 0, 44) })
			ui.corner(thumb, 8)
			rarityBackdrop(thumb, item)
			ItemPreview.mount(thumb, item, { Size = UDim2.fromScale(1, 1) })
		end
		label(c, {
			Position = UDim2.new(0, 4, 0, if item then 54 else 20),
			Size = UDim2.new(1, -8, 0, if item then 40 else 60),
			Text = if reward then Catalog.describe(reward) else "—",
		}, 14)
		if reward and (locked or reached) then
			label(c, {
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, -4, 1, -2),
				Size = UDim2.fromOffset(26, 22),
				Text = if locked then "🔒" else "✔",
				TextColor3 = if locked then INK else Color3.fromRGB(40, 140, 40),
			}, 18)
		end
	end
	for tier = 1, S.Tiers do
		label(scroll, {
			Position = UDim2.fromOffset((tier - 1) * 104, 0),
			Size = UDim2.fromOffset(100, 20),
			Text = tostring(tier),
			TextColor3 = if pass.tier >= tier then Color3.fromRGB(40, 140, 40) else INK,
		}, 16)
		cell(tier, "free", 22)
		cell(tier, "premium", 142)
	end
	-- On ouvre le passe sur le palier en cours.
	scroll.CanvasPosition = Vector2.new(math.max(0, (pass.tier - 2) * 104), 0)
end

----------------------------------------------------------------------
-- Rendu général
----------------------------------------------------------------------
----------------------------------------------------------------------
-- Onglet Groupe : amis du serveur, invitations, parties privées
----------------------------------------------------------------------
local function partyKey(p: Player): string
	local id = p:GetAttribute("PartyId")
	return if typeof(id) == "string" then id else tostring(p.UserId)
end

local function renderGroupe()
	local myKey = partyKey(player)
	local mates, others = {}, {}
	for _, p in Players:GetPlayers() do
		if partyKey(p) == myKey then
			table.insert(mates, p)
		else
			table.insert(others, p)
		end
	end
	local leader = myKey == tostring(player.UserId)
	local full = #mates >= Config.Matchmaking.MaxPartySize

	-- Colonne de gauche : mon groupe et l'invitation en attente
	local left = ui.frame(content, { Size = UDim2.new(0.48, 0, 1, 0), BackgroundTransparency = 1 })
	local y = 0
	local inviteName = player:GetAttribute("InviteName")
	if typeof(inviteName) == "string" then
		local c = card(left, {
			Size = UDim2.new(1, 0, 0, 84),
			BackgroundColor3 = Color3.fromRGB(255, 236, 170),
		})
		label(c, {
			Position = UDim2.fromOffset(10, 6),
			Size = UDim2.new(1, -20, 0, 28),
			Text = inviteName .. " t'invite dans son groupe",
		}, 20)
		smallButton(c, "Accepter", GREEN, {
			Position = UDim2.new(0, 10, 0, 40),
			Size = UDim2.new(0.5, -15, 0, 36),
		}, function()
			request("PartyAccept")
		end)
		smallButton(c, "Refuser", WHITE, {
			Position = UDim2.new(0.5, 5, 0, 40),
			Size = UDim2.new(0.5, -15, 0, 36),
		}, function()
			request("PartyDecline")
		end)
		y += 94
	end
	label(left, {
		Position = UDim2.fromOffset(0, y),
		Size = UDim2.new(1, 0, 0, 26),
		Text = string.format("Mon groupe (%d / %d)", #mates, Config.Matchmaking.MaxPartySize),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, 22)
	y += 30
	for _, mate in mates do
		local isLeader = tostring(mate.UserId) == myKey and #mates > 1
		local c = card(left, { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 40) })
		label(c, {
			Position = UDim2.fromOffset(10, 4),
			Size = UDim2.new(1, -20, 1, -8),
			Text = (if isLeader then "👑 " else "") .. mate.DisplayName .. (if mate == player then " (toi)" else ""),
			TextXAlignment = Enum.TextXAlignment.Left,
		}, 18)
		y += 46
	end
	if #mates > 1 then
		smallButton(left, "Quitter le groupe", Color3.fromRGB(255, 160, 140), {
			Position = UDim2.fromOffset(0, y + 4),
			Size = UDim2.new(1, 0, 0, 40),
		}, function()
			request("PartyLeave")
		end)
		y += 50
	end
	label(left, {
		Position = UDim2.fromOffset(0, y + 6),
		Size = UDim2.new(1, 0, 0, 40),
		Text = "Un groupe joue toujours dans la même équipe. Le chef lance la partie pour tout le monde.",
		TextColor3 = Color3.fromRGB(110, 100, 90),
		TextWrapped = true,
	}, 15)

	-- Colonne de droite : joueurs du serveur, puis parties privées
	local right = ui.frame(content, {
		Position = UDim2.fromScale(0.52, 0),
		Size = UDim2.new(0.48, 0, 1, 0),
		BackgroundTransparency = 1,
	})
	label(right, {
		Size = UDim2.new(1, 0, 0, 26),
		Text = "Joueurs sur ce serveur",
		TextXAlignment = Enum.TextXAlignment.Left,
	}, 22)
	local scroll = Instance.new("ScrollingFrame")
	scroll.Position = UDim2.fromOffset(0, 30)
	scroll.Size = UDim2.new(1, 0, 0.55, -30)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 6
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new()
	scroll.Parent = right
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 6)
	list.Parent = scroll
	if #others == 0 then
		label(scroll, {
			Size = UDim2.new(1, -10, 0, 30),
			Text = "Personne d'autre ici pour l'instant",
			TextColor3 = Color3.fromRGB(110, 100, 90),
		}, 16)
	end
	for _, other in others do
		local c = card(scroll, { Size = UDim2.new(1, -10, 0, 42) })
		if reportingUserId == other.UserId then
			-- Signaler : choix du motif
			for i, reason in Config.Social.ReportReasons do
				smallButton(c, reason, Color3.fromRGB(255, 190, 170), {
					Position = UDim2.new((i - 1) / #Config.Social.ReportReasons, 4, 0, 5),
					Size = UDim2.new(1 / #Config.Social.ReportReasons, -8, 0, 32),
				}, function()
					reportingUserId = nil
					request("Report", other.UserId, i)
					Menu.render()
				end)
			end
			continue
		end
		label(c, {
			Position = UDim2.fromOffset(10, 4),
			Size = UDim2.new(1, -110 - (if leader and not full then 90 else 0), 1, -8),
			Text = other.DisplayName,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, 18)
		if leader and not full then
			smallButton(c, "Inviter", YELLOW, {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -94, 0.5, 0),
				Size = UDim2.fromOffset(84, 32),
			}, function()
				request("PartyInvite", other.UserId)
			end)
		end
		smallButton(c, "⚑", Color3.fromRGB(255, 190, 170), {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -50, 0.5, 0),
			Size = UDim2.fromOffset(40, 32),
		}, function()
			reportingUserId = other.UserId
			showToast("Pourquoi signaler " .. other.DisplayName .. " ?")
			Menu.render()
		end)
		smallButton(c, "🚫", WHITE, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -6, 0.5, 0),
			Size = UDim2.fromOffset(40, 32),
		}, function()
			-- Fenêtre Roblox de blocage (le joueur ne verra plus ses messages)
			pcall(function()
				StarterGui:SetCore("PromptBlockPlayer", other)
			end)
		end)
	end

	local private = card(right, {
		Position = UDim2.new(0, 0, 0.55, 8),
		Size = UDim2.new(1, -10, 0.45, -8),
		BackgroundColor3 = Color3.fromRGB(225, 240, 255),
	})
	label(private, {
		Position = UDim2.fromOffset(10, 6),
		Size = UDim2.new(1, -20, 0, 26),
		Text = "Partie privée (des bots complètent les équipes)",
	}, 18)
	local role = Net.gameState():GetAttribute("Role")
	if role ~= "lobby" then
		label(private, {
			Position = UDim2.fromOffset(10, 40),
			Size = UDim2.new(1, -20, 1, -50),
			Text = "Disponible une fois le jeu publié avec ses deux places (lobby et partie).",
			TextColor3 = Color3.fromRGB(90, 100, 120),
			TextWrapped = true,
		}, 16)
		return
	end
	smallButton(private, "Créer une partie privée", GREEN, {
		Position = UDim2.new(0, 10, 0, 38),
		Size = UDim2.new(1, -20, 0, 38),
	}, function()
		request("PrivateCreate")
	end)
	local box = Instance.new("TextBox")
	box.Position = UDim2.new(0, 10, 0, 86)
	box.Size = UDim2.new(0.55, -15, 0, 38)
	box.BackgroundColor3 = WHITE
	box.PlaceholderText = "CODE"
	box.Text = ""
	box.ClearTextOnFocus = false
	box.Font = Enum.Font.FredokaOne
	box.TextScaled = true
	box.TextColor3 = INK
	box.Parent = private
	ui.corner(box, 8)
	ui.stroke(box, 2)
	smallButton(private, "Rejoindre", YELLOW, {
		Position = UDim2.new(0.55, 5, 0, 86),
		Size = UDim2.new(0.45, -15, 0, 38),
	}, function()
		request("PrivateJoin", (box.Text:gsub("%s", "")))
	end)
end

----------------------------------------------------------------------
-- Réglages
----------------------------------------------------------------------
local function saveSettings(values: any)
	Settings.apply(values, true)
	request("SaveSettings", values)
	Menu.render()
end

local function renderGeneral(body: ScrollingFrame)
	local values = table.clone(Settings.values)
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 10)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = body
	local function row(order: number, title: string, hint: string): Frame
		local r = card(body, { Size = UDim2.new(1, -14, 0, 70), LayoutOrder = order })
		label(r, {
			Position = UDim2.fromOffset(14, 6),
			Size = UDim2.new(0.55, 0, 0, 32),
			Text = title,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, 22)
		label(r, {
			Position = UDim2.fromOffset(14, 38),
			Size = UDim2.new(0.55, 0, 0, 24),
			Text = hint,
			TextColor3 = GREY,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, 16)
		return r
	end
	local function stepper(r: Frame, text: string, onMinus: () -> (), onPlus: () -> ())
		smallButton(r, "−", WHITE, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -190, 0.5, 0),
			Size = UDim2.fromOffset(46, 44),
		}, onMinus)
		label(r, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -66, 0.5, 0),
			Size = UDim2.fromOffset(118, 40),
			Text = text,
		}, 24)
		smallButton(r, "+", WHITE, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -14, 0.5, 0),
			Size = UDim2.fromOffset(46, 44),
		}, onPlus)
	end
	local function toggle(r: Frame, on: boolean, onClick: () -> ())
		smallButton(r, if on then "Activé" else "Désactivé", if on then GREEN else WHITE, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -14, 0.5, 0),
			Size = UDim2.fromOffset(140, 44),
		}, onClick)
	end

	local sens = row(1, "🖱️ Sensibilité de la souris", "Vitesse de la visée à la souris")
	stepper(sens, string.format("%.1f", values.sens), function()
		values.sens = math.max(0.2, math.floor(values.sens * 10 - 1 + 0.5) / 10)
		saveSettings(values)
	end, function()
		values.sens = math.min(3, math.floor(values.sens * 10 + 1 + 0.5) / 10)
		saveSettings(values)
	end)
	local volume = row(2, "🔊 Volume des effets", "Tirs, touches, captures")
	stepper(volume, math.floor(values.volume * 100 + 0.5) .. " %", function()
		values.volume = math.max(0, math.floor(values.volume * 10 - 1 + 0.5) / 10)
		saveSettings(values)
	end, function()
		values.volume = math.min(1, math.floor(values.volume * 10 + 1 + 0.5) / 10)
		saveSettings(values)
	end)
	local low =
		row(3, "🔋 Mode économie", "Moins de confettis, sans ombres ni contours : pour les petits téléphones")
	toggle(low, values.low, function()
		values.low = not values.low
		saveSettings(values)
	end)
	local colorblind = row(4, "🎨 Mode daltonien", "La Fanfare Rouge s'affiche en orange")
	toggle(colorblind, values.colorblind, function()
		values.colorblind = not values.colorblind
		saveSettings(values)
	end)
	local lang = row(5, "🌍 Langue", "Langue des menus et des messages")
	local LANG_NEXT = { auto = "fr", fr = "en", en = "auto" }
	local LANG_LABEL = { auto = "Auto", fr = "Français", en = "English" }
	local current = if values.lang == "fr" or values.lang == "en" then values.lang else "auto"
	smallButton(lang, LANG_LABEL[current], WHITE, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(140, 44),
	}, function()
		values.lang = LANG_NEXT[current]
		saveSettings(values)
	end)
end

-- Copie modifiable des touches actuelles.
local function copyBinds(): Controls.Binds
	local out = {}
	for id, b in Input.binds() do
		out[id] = table.clone(b)
	end
	return out
end

local function renderCommandes(body: ScrollingFrame)
	local values = table.clone(Settings.values)
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 6)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = body
	local order = 0
	local function nextOrder(): number
		order += 1
		return order
	end

	local top =
		ui.frame(body, { Size = UDim2.new(1, -14, 0, 56), LayoutOrder = nextOrder(), BackgroundTransparency = 1 })
	label(top, {
		Size = UDim2.new(1, -200, 1, 0),
		Text = if Hud.isTouch()
			then "Sur téléphone, les commandes sont les boutons à l'écran. Ces touches servent avec un clavier ou une manette."
			else "Clique sur une touche puis appuie sur la nouvelle. Échap : annuler · Retour arrière : effacer.",
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, 17)
	smallButton(top, "↺ Tout réinitialiser", WHITE, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(190, 44),
	}, function()
		values.binds = {}
		saveSettings(values)
		showToast("Touches par défaut remises", true)
	end)

	local COLUMNS = { k1 = "Touche 1", k2 = "Touche 2", g = "Manette" }
	local function slotX(slot: string): number
		return if slot == "g" then -8 elseif slot == "k2" then -156 else -304
	end
	local header =
		ui.frame(body, { Size = UDim2.new(1, -14, 0, 26), LayoutOrder = nextOrder(), BackgroundTransparency = 1 })
	for _, slot in Controls.Slots do
		label(header, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, slotX(slot), 0, 0),
			Size = UDim2.fromOffset(140, 26),
			Text = COLUMNS[slot],
			TextColor3 = GREY,
		}, 16)
	end

	local binds = Input.binds()
	for _, category in Controls.Categories do
		label(body, {
			Size = UDim2.new(1, -14, 0, 30),
			LayoutOrder = nextOrder(),
			Text = category,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, 22)
		for _, action in Controls.Actions do
			if action.Category == category then
				local r = card(body, { Size = UDim2.new(1, -14, 0, 52), LayoutOrder = nextOrder() })
				label(r, {
					Position = UDim2.fromOffset(14, 0),
					Size = UDim2.new(1, -470, 1, 0),
					Text = action.Name,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
				}, 19)
				for _, slot in Controls.Slots do
					local name = (binds[action.Id] :: any)[slot]
					local waiting = waitingKey ~= nil and waitingKey.id == action.Id and waitingKey.slot == slot
					local text = if waiting
						then "Appuie…"
						elseif slot == "g" then Controls.keyName(name)
						else (if name == "" then "—" else Input.keyText(name))
					smallButton(r, text, if waiting then YELLOW else WHITE, {
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, slotX(slot), 0.5, 0),
						Size = UDim2.fromOffset(140, 40),
					}, function()
						local id = action.Id
						waitingKey = { id = id, slot = slot }
						Menu.render()
						Input.capture(Controls.slotKind(slot), function(key: string?)
							waitingKey = nil
							if key == nil then
								Menu.render()
								return
							end
							if not Controls.allowed(slot, key) then
								showToast("Cette touche est réservée", false)
								Menu.render()
								return
							end
							local edited = copyBinds()
							local swapped = Controls.assign(edited, id, slot, key)
							values.binds = Controls.diff(edited)
							saveSettings(values)
							local other = swapped and Controls.get(swapped)
							if other then
								local shown = if slot == "g" then Controls.keyName(key) else Input.keyText(key)
								showToast(string.format("Touche %s retirée de « %s »", shown, other.Name), true)
							end
						end)
					end)
				end
			end
		end
	end
end

local function renderReglages()
	local pages = { { "general", "⚙️ Général" }, { "commandes", "🎮 Commandes" } }
	for i, page in pages do
		smallButton(content, page[2], if reglagesPage == page[1] then YELLOW else WHITE, {
			Position = UDim2.fromOffset((i - 1) * 170, 0),
			Size = UDim2.fromOffset(160, 40),
		}, function()
			reglagesPage = page[1]
			Menu.render()
		end)
	end
	local body = Instance.new("ScrollingFrame")
	body.Name = "Page"
	body.Position = UDim2.fromOffset(0, 50)
	body.Size = UDim2.new(1, 0, 1, -50)
	body.BackgroundTransparency = 1
	body.BorderSizePixel = 0
	body.ScrollBarThickness = 8
	body.ScrollBarImageColor3 = INK
	body.CanvasSize = UDim2.new()
	body.AutomaticCanvasSize = Enum.AutomaticSize.Y
	body.ScrollingDirection = Enum.ScrollingDirection.Y
	body.Parent = content
	if reglagesPage == "commandes" then
		renderCommandes(body)
	else
		renderGeneral(body)
	end
end

----------------------------------------------------------------------
-- Onglets verrouillés pendant les premières parties
----------------------------------------------------------------------
local function unlockAt(tab: string): number
	return Config.Onboarding.TabUnlocks[tab] or 0
end

local function tabLocked(tab: string): boolean
	if not profile then
		return false
	end
	-- Un joueur qui a déjà des Sardines (achat) garde l'accès à tout.
	return (profile.matches or 0) < unlockAt(tab) and (profile.sardines or 0) == 0
end

local function renderLocked()
	local need = unlockAt(currentTab)
	local left = need - (profile.matches or 0)
	label(content, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.45),
		Size = UDim2.new(0.8, 0, 0, 90),
		Text = "🔒 " .. TAB_LABELS[currentTab] .. " s'ouvre après " .. (if left <= 1
			then "ta prochaine partie"
			else left .. " parties de plus") .. ".\nVa d'abord t'amuser un peu !",
		TextWrapped = true,
	}, 28)
end

local RENDERERS = {
	Reglages = renderReglages,
	Casier = renderCasier,
	Armurerie = renderArmurerie,
	Inventaire = renderInventaire,
	Boutique = renderShop,
	Missions = renderMissions,
	Passe = renderPasse,
	Groupe = renderGroupe,
}

function Menu.render()
	if not gui or not gui.Enabled then
		return
	end
	for name, b in tabButtons do
		local locked = tabLocked(name)
		b.BackgroundColor3 = if name == currentTab then YELLOW elseif locked then GREY else WHITE
		b.Text = if locked
			then "🔒" .. TAB_LABELS[name]:sub(#TAB_LABELS[name]:match("^%S+") + 1)
			else TAB_LABELS[name]
	end
	table.clear(timers)
	clear(content)
	if not profile then
		label(content, { Size = UDim2.fromScale(1, 1), Text = "Chargement de ton profil…" }, 26)
		return
	end
	clear(money)
	local moneyList = Instance.new("UIListLayout")
	moneyList.FillDirection = Enum.FillDirection.Horizontal
	moneyList.HorizontalAlignment = Enum.HorizontalAlignment.Right
	moneyList.VerticalAlignment = Enum.VerticalAlignment.Center
	moneyList.Padding = UDim.new(0, 14)
	moneyList.SortOrder = Enum.SortOrder.LayoutOrder
	moneyList.Parent = money
	amount(money, profile.coins, "Coins", 20, {
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 1,
	})
	amount(money, profile.sardines, "Sardines", 20, {
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 2,
	})
	if tabLocked(currentTab) then
		renderLocked()
	else
		if currentTab == "Boutique" and trackedTab ~= "Boutique" then
			trackShop("Boutique")
		end
		trackedTab = currentTab
		RENDERERS[currentTab]()
	end
	if profile.inMemory and not warnedMemory then
		warnedMemory = true
		showToast("Sauvegarde désactivée ici : rien ne sera gardé", false)
	end
end

-- Passe au mode suivant parmi ceux jouables maintenant (bouton du lobby).
function Menu.cycleMode()
	local list = {}
	for _, mode in Modes.ordered() do
		if Modes.available(mode.Id) and not mode.Hidden then
			table.insert(list, mode.Id)
		end
	end
	local current = table.find(list, player:GetAttribute("ModeChoice")) or 0
	local nextMode = list[(current % #list) + 1]
	request("SetMode", nextMode)
end

function Menu.isOpen(): boolean
	return gui ~= nil and gui.Enabled
end

function Menu.setOpen(open: boolean)
	gui.Enabled = open
	Hud.setOverlay(open)
	if not open then
		trackedTab = nil -- prochaine ouverture de la boutique = nouvelle visite
		giftOpen = false
		chestOpen = nil
	end
	if open then
		if not profile then
			request("Refresh")
		end
		Menu.render()
	end
end

function Menu.toggle(tab: string?)
	if tab and tab ~= currentTab then
		currentTab = tab
		Menu.setOpen(true)
		return
	end
	Menu.setOpen(not Menu.isOpen())
end

local function updateScale(scale: UIScale)
	local viewport = workspace.CurrentCamera.ViewportSize
	scale.Scale = math.min(1, (viewport.X - 20) / 880, (viewport.Y - 20) / 560)
end

-- Branché par Main : change la classe jouée (bouton « Changer » du Casier).
Menu.onChooseClass = nil :: ((string) -> ())?

function Menu.init()
	gui = Instance.new("ScreenGui")
	gui.Name = "PetaradeursMenu"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 20
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")

	-- Fond qui libère la souris (Modal) et ferme le menu au clic
	local backdrop = Instance.new("TextButton")
	backdrop.Name = "Fond"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = INK
	backdrop.BackgroundTransparency = 0.45
	backdrop.Text = ""
	backdrop.AutoButtonColor = false
	backdrop.Modal = true
	backdrop.Parent = gui
	backdrop.Activated:Connect(function()
		Menu.setOpen(false)
	end)

	panel = Instance.new("Frame")
	panel.Name = "Panneau"
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Size = UDim2.fromOffset(860, 540)
	panel.BackgroundColor3 = PAPER
	panel.BorderSizePixel = 0
	panel.Active = true -- les clics dans le panneau ne ferment pas le menu
	panel.Parent = gui
	ui.corner(panel, 18)
	ui.stroke(panel, 4)
	local scale = Instance.new("UIScale")
	scale.Parent = panel
	updateScale(scale)
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		updateScale(scale)
	end)

	for i, name in TABS do
		tabButtons[name] = smallButton(panel, TAB_LABELS[name], WHITE, {
			Position = UDim2.fromOffset(16 + (i - 1) * 79, 14),
			Size = UDim2.fromOffset(76, 44),
		}, function()
			currentTab = name
			Menu.render()
		end)
	end
	money = ui.frame(panel, {
		Name = "Solde",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -70, 0, 18),
		Size = UDim2.fromOffset(150, 36),
		BackgroundTransparency = 1,
	})
	smallButton(panel, "✕", Color3.fromRGB(255, 120, 100), {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 14),
		Size = UDim2.fromOffset(46, 44),
	}, function()
		Menu.setOpen(false)
	end)

	-- Quitter la partie en cours (seulement en partie) : deux clics pour confirmer.
	local confirmLeave = 0
	local leave = smallButton(panel, "Quitter la partie", Color3.fromRGB(255, 120, 100), {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 16, 1, -6),
		Size = UDim2.fromOffset(190, 32),
	}, function() end)
	leave.Name = "QuitterPartie"
	local function updateLeave()
		leave.Visible = player:GetAttribute("InMatch") == true
		leave.Text = "Quitter la partie"
		confirmLeave = 0
	end
	leave.Activated:Connect(function()
		if os.clock() - confirmLeave > 3 then
			confirmLeave = os.clock()
			leave.Text = "Sûr ? Clique encore"
			task.delay(3, function()
				if os.clock() - confirmLeave >= 3 then
					updateLeave()
				end
			end)
			return
		end
		request("LeaveMatch")
		Menu.setOpen(false)
		updateLeave()
	end)
	player:GetAttributeChangedSignal("InMatch"):Connect(updateLeave)
	updateLeave()

	content = Instance.new("Frame")
	content.Name = "Contenu"
	content.Position = UDim2.fromOffset(16, 70)
	content.Size = UDim2.new(1, -32, 1, -112)
	content.BackgroundTransparency = 1
	content.Parent = panel

	toast = label(panel, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -8),
		Size = UDim2.new(1, -40, 0, 28),
		Text = "",
		Visible = false,
	}, 20)

	Net.get("Profile").OnClientEvent:Connect(function(newProfile: any)
		local before = profile
		profile = newProfile
		newProfile.boostEnd = os.clock() + (if newProfile.boosts then newProfile.boosts.left else 0)
		if newProfile.settings then
			Settings.apply(newProfile.settings)
		end
		-- Nouvel onglet allumé après une partie : on le dit.
		if before then
			for _, name in TABS do
				local was = (before.matches or 0) < unlockAt(name) and (before.sardines or 0) == 0
				if was and not tabLocked(name) then
					Hud.notify("Nouvel onglet dans le Menu : " .. TAB_LABELS[name] .. " !")
				end
			end
		end
		Menu.render()
	end)

	-- L'onglet Groupe suit les arrivées, départs et changements de groupe.
	local function groupChanged()
		if currentTab == "Groupe" and gui.Enabled then
			Menu.render()
		end
	end
	local function watch(p: Player)
		p:GetAttributeChangedSignal("PartyId"):Connect(groupChanged)
	end
	for _, p in Players:GetPlayers() do
		watch(p)
	end
	Players.PlayerAdded:Connect(function(p)
		watch(p)
		groupChanged()
	end)
	Players.PlayerRemoving:Connect(function()
		task.defer(groupChanged)
	end)
	player:GetAttributeChangedSignal("InviteName"):Connect(groupChanged)

	-- Comptes à rebours (une fois par seconde)
	local accumulator = 0
	RunService.Heartbeat:Connect(function(dt)
		accumulator += dt
		if accumulator < 1 or not gui.Enabled then
			return
		end
		accumulator = 0
		for _, timer in timers do
			if timer.label.Parent then
				timer.label.Text = timer.fn()
			end
		end
	end)

	MarketplaceService.PromptProductPurchaseFinished:Connect(
		function(userId: number, _productId: number, purchased: boolean)
			if userId == player.UserId and purchased then
				showToast("Achat en cours de traitement…", true)
			end
		end
	)
end

return Menu
