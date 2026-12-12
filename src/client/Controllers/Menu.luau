--[[
	Menu : le grand menu à onglets (touche B ou bouton « Menu » du bandeau).
	- Casier : chapeaux et peintures, équipés classe par classe.
	- Boutique : boutique du jour, Vedette de la semaine, packs de Sardines d'or.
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

local Menu = {}

local player = Players.LocalPlayer
local metaRemote = Net.get("Meta")

local INK = Color3.fromRGB(25, 22, 30)
local PAPER = Color3.fromRGB(250, 244, 230)
local WHITE = Color3.new(1, 1, 1)
local YELLOW = Color3.fromRGB(255, 214, 40)
local GREEN = Color3.fromRGB(120, 220, 110)
local GREY = Color3.fromRGB(170, 170, 170)
local GOLD = Color3.fromRGB(255, 190, 60)

local TABS = { "Casier", "Boutique", "Missions", "Passe", "Groupe", "Reglages" }
local TAB_LABELS = {
	Casier = "🎒 Casier",
	Boutique = "🛒 Boutique",
	Missions = "📋 Missions",
	Passe = "🎟️ Passe",
	Groupe = "👥 Groupe",
	Reglages = "⚙️ Réglages",
}
local SOURCE_LABELS = { shop = "Boutique", pass = "Passe de combat", login = "Connexion 7 jours" }

local profile: any = nil
local gui: ScreenGui
local panel: Frame
local content: Frame
local money: TextLabel
local toast: TextLabel
local tabButtons: { [string]: TextButton } = {}
local currentTab = "Casier"
local casierClass: string? = nil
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

local function swatch(parent: Instance, item: any, props: { [string]: any }): Frame
	local f = ui.frame(parent, props)
	f.BackgroundColor3 = item.Color
	ui.corner(f, 8)
	if item.Kind == "Chapeau" then
		label(f, { Size = UDim2.fromScale(1, 1), Text = item.Icon, TextColor3 = WHITE }, 34)
	elseif item.Material then
		label(f, {
			Size = UDim2.fromScale(1, 0.4),
			Position = UDim2.fromScale(0, 0.6),
			Text = item.Material,
			TextColor3 = WHITE,
			TextStrokeTransparency = 0.3,
		}, 12)
	end
	return f
end

local function rarityBar(parent: Instance, item: any)
	local bar = ui.frame(parent, {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 6),
		BackgroundColor3 = Catalog.RarityColors[item.Rarity],
	})
	ui.corner(bar, 3)
end

local function addTimer(target: TextLabel, fn: () -> string)
	target.Text = fn()
	table.insert(timers, { label = target, fn = fn })
end

----------------------------------------------------------------------
-- Onglet Casier
----------------------------------------------------------------------
local function classOrder(): { string }
	local list = {}
	for id, class in Config.Classes do
		list[class.Order] = id
	end
	return list
end

local function renderCasier()
	local classes = classOrder()
	casierClass = casierClass or (player:GetAttribute("Class") :: string?) or Config.DefaultClass
	local left = ui.frame(content, { Size = UDim2.new(0, 170, 1, 0), BackgroundTransparency = 1 })
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = left
	for i, id in classes do
		local b = smallButton(left, Config.Classes[id].DisplayName, if id == casierClass then YELLOW else WHITE, {
			LayoutOrder = i,
			Size = UDim2.new(1, -6, 0, 44),
		}, function()
			casierClass = id
			Menu.render()
		end)
		b.Name = id
	end

	local right = ui.frame(content, {
		Position = UDim2.fromOffset(180, 0),
		Size = UDim2.new(1, -180, 1, 0),
		BackgroundTransparency = 1,
	})
	local loadout = profile.equipped[casierClass :: string] or {}
	for k, kind in Catalog.Kinds do
		local top = (k - 1) * 0.5
		label(right, {
			Position = UDim2.fromScale(0, top),
			Size = UDim2.new(1, 0, 0, 26),
			Text = if kind == "Chapeau" then "Chapeaux" else "Peintures d'arme",
			TextXAlignment = Enum.TextXAlignment.Left,
		}, 22)
		local scroll = Instance.new("ScrollingFrame")
		scroll.Position = UDim2.new(0, 0, top, 30)
		scroll.Size = UDim2.new(1, 0, 0.5, -36)
		scroll.BackgroundTransparency = 1
		scroll.BorderSizePixel = 0
		scroll.ScrollBarThickness = 6
		scroll.ScrollingDirection = Enum.ScrollingDirection.X
		scroll.AutomaticCanvasSize = Enum.AutomaticSize.X
		scroll.CanvasSize = UDim2.new()
		scroll.Parent = right
		local row = Instance.new("UIListLayout")
		row.FillDirection = Enum.FillDirection.Horizontal
		row.Padding = UDim.new(0, 8)
		row.SortOrder = Enum.SortOrder.LayoutOrder
		row.Parent = scroll

		-- Carte « Aucun » : couvre-chef ou couleur d'origine de la classe
		local none = card(scroll, {
			Size = UDim2.new(0, 110, 1, -10),
			LayoutOrder = 0,
			BackgroundColor3 = if loadout[kind] == nil then YELLOW else WHITE,
		})
		label(none, { Position = UDim2.fromOffset(6, 8), Size = UDim2.new(1, -12, 0.5, 0), Text = "D'origine" }, 18)
		smallButton(none, if loadout[kind] == nil then "✔" else "Remettre", WHITE, {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -8),
			Size = UDim2.new(1, -16, 0, 30),
		}, function()
			request("Equip", casierClass, kind, nil)
		end)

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
		for i, item in items do
			local owned = profile.owned[item.Id] == true
			local equipped = loadout[kind] == item.Id
			local c = card(scroll, {
				Size = UDim2.new(0, 110, 1, -10),
				LayoutOrder = i,
				BackgroundColor3 = if equipped then YELLOW elseif owned then WHITE else Color3.fromRGB(215, 215, 215),
			})
			swatch(c, item, { Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0.38, 0) })
			label(c, {
				Position = UDim2.new(0, 4, 0.42, 4),
				Size = UDim2.new(1, -8, 0.22, 0),
				Text = item.Name,
			}, 15)
			if owned then
				smallButton(c, if equipped then "✔ Équipé" else "Équiper", if equipped then GREEN else WHITE, {
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.new(0.5, 0, 1, -12),
					Size = UDim2.new(1, -16, 0, 30),
				}, function()
					request("Equip", casierClass, kind, if equipped then nil else item.Id)
				end)
			else
				label(c, {
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.new(0.5, 0, 1, -12),
					Size = UDim2.new(1, -12, 0, 28),
					Text = "🔒 " .. (SOURCE_LABELS[item.Source] or ""),
					TextColor3 = Color3.fromRGB(90, 90, 90),
				}, 13)
			end
			rarityBar(c, item)
		end
	end
end

----------------------------------------------------------------------
-- Onglet Boutique
----------------------------------------------------------------------
local function offerCard(parent: Instance, itemId: string, featured: boolean, props: { [string]: any })
	local item = Catalog.get(itemId)
	if not item then
		return
	end
	local c = card(parent, props)
	if featured then
		c.BackgroundColor3 = Color3.fromRGB(255, 236, 170)
	end
	swatch(c, item, { Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0.4, 0) })
	if featured then
		local badge = ui.frame(c, {
			Position = UDim2.new(1, -62, 0, 4),
			Size = UDim2.fromOffset(58, 26),
			BackgroundColor3 = Color3.fromRGB(230, 50, 50),
		})
		ui.corner(badge, 8)
		label(badge, {
			Size = UDim2.fromScale(1, 1),
			Text = string.format("-%d %%", Config.Economy.FeaturedDiscount * 100),
			TextColor3 = WHITE,
		}, 16)
	end
	label(c, {
		Position = UDim2.new(0, 6, 0.42, 6),
		Size = UDim2.new(1, -12, 0.12, 0),
		Text = item.Name,
	}, 18)
	label(c, {
		Position = UDim2.new(0, 6, 0.54, 6),
		Size = UDim2.new(1, -12, 0.08, 0),
		Text = Catalog.RarityNames[item.Rarity] .. " · " .. item.Kind,
		TextColor3 = Catalog.RarityColors[item.Rarity],
	}, 14)
	if profile.owned[item.Id] then
		label(c, {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -14),
			Size = UDim2.new(1, -12, 0, 30),
			Text = "✔ Dans ton Casier",
			TextColor3 = Color3.fromRGB(40, 140, 40),
		}, 16)
	else
		local price = Catalog.price(item, featured)
		local options = {}
		if price.Coins then
			table.insert(options, { currency = "Coins", text = price.Coins .. " 🪙", color = YELLOW })
		end
		if price.Sardines then
			table.insert(
				options,
				{ currency = "Sardines", text = price.Sardines .. " 🐟", color = Color3.fromRGB(150, 200, 255) }
			)
		end
		for i, option in options do
			local width = 1 / #options
			smallButton(c, option.text, option.color, {
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(width * (i - 1), 6, 1, -12),
				Size = UDim2.new(width, -12, 0, 34),
			}, function()
				request("Buy", item.Id, option.currency)
			end)
		end
	end
	rarityBar(c, item)
end

local function priceOf(productId: number): string
	local price = productPrices[productId]
	if price then
		return "R$ " .. price
	end
	if productPrices[productId] == nil then
		productPrices[productId] = false :: any
		task.spawn(function()
			local ok, info = pcall(function()
				return MarketplaceService:GetProductInfo(productId, Enum.InfoType.Product)
			end)
			if ok and info and info.PriceInRobux then
				productPrices[productId] = info.PriceInRobux
				Menu.render()
			end
		end)
	end
	return "Acheter"
end

local function renderBoutique()
	local shop = profile.shop
	local header = label(content, {
		Size = UDim2.new(1, 0, 0, 26),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, 20)
	addTimer(header, function()
		return "Boutique du jour · nouvelle boutique dans "
			.. Clock.format(Clock.secondsToNextDay())
			.. " · Vedette encore "
			.. Clock.format(Clock.secondsToNextWeek())
	end)

	local row = ui.frame(content, {
		Position = UDim2.fromOffset(0, 32),
		Size = UDim2.new(1, 0, 0.62, -32),
		BackgroundTransparency = 1,
	})
	offerCard(row, shop.featured, true, { Size = UDim2.new(0.26, -8, 1, 0) })
	local count = #shop.offers
	for i, id in shop.offers do
		local width = 0.74 / count
		offerCard(row, id, false, {
			Position = UDim2.new(0.26 + width * (i - 1), 0, 0, 0),
			Size = UDim2.new(width, -8, 1, 0),
		})
	end

	local packs = ui.frame(content, {
		Position = UDim2.new(0, 0, 0.62, 8),
		Size = UDim2.new(1, 0, 0.38, -8),
		BackgroundTransparency = 1,
	})
	label(packs, {
		Size = UDim2.new(1, 0, 0, 24),
		Text = "🐟 Sardines d'or · aucune caisse aléatoire : tu sais toujours ce que tu achètes",
		TextXAlignment = Enum.TextXAlignment.Left,
	}, 18)
	for i, product in Config.Products do
		local width = 1 / #Config.Products
		local c = card(packs, {
			Position = UDim2.new(width * (i - 1), 0, 0, 30),
			Size = UDim2.new(width, -8, 1, -30),
			BackgroundColor3 = Color3.fromRGB(225, 240, 255),
		})
		label(c, { Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 0.3, 0), Text = product.Name }, 16)
		label(c, {
			Position = UDim2.new(0, 6, 0.3, 4),
			Size = UDim2.new(1, -12, 0.25, 0),
			Text = product.Sardines .. " 🐟",
		}, 22)
		local configured = product.ProductId ~= 0
		smallButton(
			c,
			if configured then priceOf(product.ProductId) else "Bientôt",
			if configured then GREEN else GREY,
			{
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 1, -8),
				Size = UDim2.new(1, -16, 0, 32),
			},
			function()
				if configured then
					MarketplaceService:PromptProductPurchase(player, product.ProductId)
				else
					showToast("Les packs arrivent bientôt", false)
				end
			end
		)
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
			swatch(c, item, { Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 0, 44) })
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
	Boutique = renderBoutique,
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
	money.Text = string.format("🪙 %d   🐟 %d", profile.coins, profile.sardines)
	if tabLocked(currentTab) then
		renderLocked()
	else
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
			Position = UDim2.fromOffset(16 + (i - 1) * 104, 14),
			Size = UDim2.fromOffset(100, 44),
		}, function()
			currentTab = name
			Menu.render()
		end)
	end
	money = label(panel, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -68, 0, 18),
		Size = UDim2.fromOffset(150, 36),
		Text = "",
		TextXAlignment = Enum.TextXAlignment.Right,
	}, 24)
	smallButton(panel, "✕", Color3.fromRGB(255, 120, 100), {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 14),
		Size = UDim2.fromOffset(46, 44),
	}, function()
		Menu.setOpen(false)
	end)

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
