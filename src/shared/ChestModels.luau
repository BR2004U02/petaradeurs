--[[
	ChestModels : forme des 4 coffres, en données (une liste de pièces).
	Direction artistique : plus le coffre est rare, plus il est riche.
	- Petit coffre (Commun) : planches de pin clair, coins de fer, couvercle plat.
	- Coffre (Rare) : chêne, bandes d'acier bleuté et rivets, serrure à gemme bleue.
	- Coffre aux trésors (Épique) : noyer, couvercle bombé, bandes et coins dorés,
	  gemme violette, pieds dorés, pièces d'or dedans.
	- Trésor royal (Légendaire) : bois rouge sombre, ferrures noires ourlées d'or,
	  couvercle bombé, grosse gemme verte lumineuse sertie d'or, chaîne, pieds griffus,
	  couronne, pièces et lingots dedans.
	Utilisé par ChestOpening (3D en jeu) et par tools/coffres_images (images 2D).
	Repère : socle posé sur y = 0, avant vers +Z. Groupe « lid » : repère de la
	charnière (arête arrière du haut du socle), qui tourne à l'ouverture.
]]

local ChestModels = {}

export type Piece = {
	name: string,
	shape: string, -- "Block", "Cylinder" (axe X, comme Roblox) ou "Ball"
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: string, -- "Wood", "Metal", "Neon", "SmoothPlastic"
	group: string, -- "base" ou "lid"
}

export type Model = { pieces: { Piece }, hinge: CFrame, width: number, height: number, depth: number }

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local GOLD = rgb(255, 196, 48)
local GOLD_DARK = rgb(205, 140, 25)

-- Styles par coffre.
local STYLES = {
	Petit = {
		w = 3.2,
		h = 1.9,
		d = 2.4,
		lid = "flat",
		lidH = 0.8,
		wood = rgb(222, 176, 112),
		plank = rgb(176, 128, 74),
		metal = rgb(128, 130, 140),
		metalMat = "Metal",
		bands = 0,
		corners = true,
		rivets = false,
		trim = nil,
		gem = nil,
		feet = nil,
		coins = false,
		crown = false,
		chain = false,
	},
	Coffre = {
		w = 3.8,
		h = 2.1,
		d = 2.7,
		lid = "flat",
		lidH = 0.95,
		wood = rgb(156, 98, 56),
		plank = rgb(112, 66, 36),
		metal = rgb(96, 118, 150),
		metalMat = "Metal",
		bands = 2,
		corners = true,
		rivets = true,
		trim = nil,
		gem = rgb(70, 160, 255),
		gemSize = 0.45,
		feet = nil,
		coins = false,
		crown = false,
		chain = false,
	},
	Tresor = {
		w = 4.2,
		h = 2.2,
		d = 2.9,
		lid = "arch",
		wood = rgb(98, 56, 36),
		plank = rgb(70, 38, 24),
		metal = GOLD,
		metalMat = "Metal",
		bands = 2,
		corners = true,
		rivets = true,
		trim = nil,
		gem = rgb(190, 90, 255),
		gemSize = 0.6,
		feet = GOLD_DARK,
		coins = true,
		crown = false,
		chain = false,
	},
	Royal = {
		w = 4.6,
		h = 2.4,
		d = 3.1,
		lid = "arch",
		wood = rgb(136, 26, 32),
		plank = rgb(92, 14, 20),
		metal = rgb(48, 42, 48),
		metalMat = "Metal",
		bands = 3,
		corners = true,
		rivets = true,
		trim = GOLD,
		gem = rgb(60, 255, 150),
		gemSize = 0.9,
		feet = GOLD,
		coins = true,
		crown = true,
		chain = true,
	},
}
ChestModels.Styles = STYLES

function ChestModels.build(chestId: string): Model
	local s = STYLES[chestId] or STYLES.Petit
	local w, h, d = s.w, s.h, s.d
	local pieces: { Piece } = {}
	local function add(
		name: string,
		shape: string,
		size: Vector3,
		cf: CFrame,
		color: Color3,
		material: string,
		group: string
	)
		table.insert(pieces, {
			name = name,
			shape = shape,
			size = size,
			cf = cf,
			color = color,
			material = material,
			group = group,
		})
	end
	local lift = if s.feet then 0.3 else 0 -- les pieds soulèvent le coffre
	local baseTop = lift + h
	local hinge = CFrame.new(0, baseTop, -d / 2)

	-- Socle et lignes des planches
	add("Socle", "Block", Vector3.new(w, h, d), CFrame.new(0, lift + h / 2, 0), s.wood, "Wood", "base")
	for i = 1, 2 do
		local y = lift + h * i / 3
		add("Planche", "Block", Vector3.new(w + 0.04, 0.07, d + 0.04), CFrame.new(0, y, 0), s.plank, "Wood", "base")
	end
	add(
		"Bordure",
		"Block",
		Vector3.new(w + 0.12, 0.22, d + 0.12),
		CFrame.new(0, baseTop - 0.11, 0),
		s.metal,
		s.metalMat,
		"base"
	)
	add(
		"Pied",
		"Block",
		Vector3.new(w + 0.12, 0.22, d + 0.12),
		CFrame.new(0, lift + 0.11, 0),
		s.metal,
		s.metalMat,
		"base"
	)

	-- Bandes verticales du socle (et du couvercle plus bas)
	local bandXs = {}
	if s.bands == 2 then
		bandXs = { -w * 0.3, w * 0.3 }
	elseif s.bands == 3 then
		bandXs = { -w * 0.33, 0, w * 0.33 }
	end
	for _, x in bandXs do
		if x ~= 0 or not s.gem then -- pas de bande derrière la serrure du milieu
			add(
				"Bande",
				"Block",
				Vector3.new(0.3, h + 0.02, d + 0.1),
				CFrame.new(x, lift + h / 2, 0),
				s.metal,
				s.metalMat,
				"base"
			)
			if s.trim then
				for _, dx in { -0.19, 0.19 } do
					add(
						"Filigrane",
						"Block",
						Vector3.new(0.07, h + 0.04, d + 0.14),
						CFrame.new(x + dx, lift + h / 2, 0),
						s.trim,
						"Metal",
						"base"
					)
				end
			end
		end
	end
	-- Coins renforcés
	if s.corners then
		for _, x in { -w / 2, w / 2 } do
			for _, z in { -d / 2, d / 2 } do
				add(
					"Coin",
					"Block",
					Vector3.new(0.34, h + 0.04, 0.34),
					CFrame.new(x, lift + h / 2, z),
					s.metal,
					s.metalMat,
					"base"
				)
				if s.trim then
					add(
						"CoinOr",
						"Block",
						Vector3.new(0.4, 0.4, 0.4),
						CFrame.new(x, lift + 0.35, z),
						s.trim,
						"Metal",
						"base"
					)
				end
			end
		end
	end
	-- Rivets sur la façade
	if s.rivets then
		for _, x in bandXs do
			if x ~= 0 or not s.gem then
				for _, fy in { 0.25, 0.5, 0.75 } do
					add(
						"Rivet",
						"Ball",
						Vector3.new(0.14, 0.14, 0.14),
						CFrame.new(x, lift + h * fy, d / 2 + 0.07),
						if s.trim then s.trim else rgb(215, 220, 230),
						"Metal",
						"base"
					)
				end
			end
		end
	end
	-- Pieds
	if s.feet then
		for _, x in { -w / 2 + 0.3, w / 2 - 0.3 } do
			for _, z in { -d / 2 + 0.3, d / 2 - 0.3 } do
				add("Patte", "Ball", Vector3.new(0.55, 0.55, 0.55), CFrame.new(x, 0.27, z), s.feet, "Metal", "base")
			end
		end
	end
	-- Trésor visible à l'ouverture
	if s.coins then
		add("Tas", "Block", Vector3.new(w - 0.3, 0.3, d - 0.3), CFrame.new(0, baseTop - 0.05, 0), GOLD, "Metal", "base")
		local spots =
			{ { -1.1, 0.2, 0.3 }, { -0.4, 0.3, -0.5 }, { 0.5, 0.25, 0.4 }, { 1.2, 0.2, -0.3 }, { 0.1, 0.35, 0 } }
		for i, p in spots do
			add(
				"Piece",
				"Cylinder",
				Vector3.new(0.1, 0.55, 0.55),
				CFrame.new(p[1] * w / 4.2, baseTop + p[2] - 0.1, p[3]) * CFrame.Angles(0, i, math.rad(80)),
				GOLD_DARK,
				"Metal",
				"base"
			)
		end
		if s.crown then
			add(
				"Lingot",
				"Block",
				Vector3.new(0.8, 0.3, 0.4),
				CFrame.new(-0.6, baseTop + 0.2, 0.2) * CFrame.Angles(0, 0.4, 0),
				GOLD,
				"Metal",
				"base"
			)
			add(
				"Lingot",
				"Block",
				Vector3.new(0.8, 0.3, 0.4),
				CFrame.new(0.8, baseTop + 0.15, -0.3) * CFrame.Angles(0, -0.3, 0),
				GOLD,
				"Metal",
				"base"
			)
		end
	end

	-- Couvercle (repère : charnière)
	if s.lid == "flat" then
		local lh = s.lidH
		add("Couvercle", "Block", Vector3.new(w, lh, d), CFrame.new(0, lh / 2, d / 2), s.wood, "Wood", "lid")
		add(
			"Planche",
			"Block",
			Vector3.new(w + 0.04, 0.07, d + 0.04),
			CFrame.new(0, lh * 0.55, d / 2),
			s.plank,
			"Wood",
			"lid"
		)
		add(
			"Bord",
			"Block",
			Vector3.new(w + 0.12, 0.2, d + 0.12),
			CFrame.new(0, 0.1, d / 2),
			s.metal,
			s.metalMat,
			"lid"
		)
		for _, x in bandXs do
			add(
				"Bande",
				"Block",
				Vector3.new(0.3, lh + 0.06, d + 0.1),
				CFrame.new(x, lh / 2 + 0.03, d / 2),
				s.metal,
				s.metalMat,
				"lid"
			)
		end
		if s.corners then
			for _, x in { -w / 2, w / 2 } do
				for _, z in { 0, d } do
					add(
						"Coin",
						"Block",
						Vector3.new(0.34, lh + 0.04, 0.34),
						CFrame.new(x, lh / 2, z),
						s.metal,
						s.metalMat,
						"lid"
					)
				end
			end
		end
	else
		-- Couvercle bombé : lattes sur un demi-cercle, remplissage en gradins.
		local r = d / 2
		local n = 9
		for i = 0, n - 1 do
			local theta = (i + 0.5) / n * math.pi
			local pos = Vector3.new(0, r * math.sin(theta), r - r * math.cos(theta))
			local cf = CFrame.new(pos) * CFrame.Angles(theta - math.pi / 2, 0, 0)
			local chord = 2 * r * math.sin(math.pi / (2 * n)) + 0.06
			add(
				"Latte",
				"Block",
				Vector3.new(w, 0.22, chord),
				cf,
				if i % 2 == 0 then s.wood else s.plank,
				"Wood",
				"lid"
			)
			for _, x in bandXs do
				add(
					"Bande",
					"Block",
					Vector3.new(0.32, 0.3, chord),
					cf * CFrame.new(x, 0, 0),
					s.metal,
					s.metalMat,
					"lid"
				)
				if s.trim then
					for _, dx in { -0.2, 0.2 } do
						add(
							"Filigrane",
							"Block",
							Vector3.new(0.07, 0.34, chord),
							cf * CFrame.new(x + dx, 0, 0),
							s.trim,
							"Metal",
							"lid"
						)
					end
				end
			end
			-- Joues du couvercle (côtés) : un bord de métal qui suit l'arrondi
			for _, x in { -w / 2, w / 2 } do
				add(
					"Joue",
					"Block",
					Vector3.new(0.16, 0.3, chord),
					cf * CFrame.new(x, 0, 0),
					s.metal,
					s.metalMat,
					"lid"
				)
			end
		end
		local steps = 4
		for k = 0, steps - 1 do
			local y0 = r * k / steps
			local y1 = r * (k + 1) / steps
			local depth = 2 * math.sqrt(math.max(0, r * r - y1 * y1))
				+ (2 * math.sqrt(r * r - y0 * y0) - 2 * math.sqrt(math.max(0, r * r - y1 * y1))) * 0.5
			add(
				"Joue",
				"Block",
				Vector3.new(w - 0.02, y1 - y0 + 0.02, depth),
				CFrame.new(0, (y0 + y1) / 2, r),
				s.wood,
				"Wood",
				"lid"
			)
		end
		add("Bord", "Block", Vector3.new(w + 0.12, 0.2, d + 0.12), CFrame.new(0, 0.1, r), s.metal, s.metalMat, "lid")
	end

	-- Dessous du couvercle en bois (visible quand le coffre est ouvert, au lieu du métal du bord)
	add("Dessous", "Block", Vector3.new(w - 0.1, 0.04, d - 0.1), CFrame.new(0, -0.01, d / 2), s.plank, "Wood", "lid")

	-- Moraillon (sur l'avant du couvercle) et serrure à gemme (sur la façade du socle)
	local lockColor = if s.trim then s.trim elseif s.gem then GOLD else s.metal
	add("Moraillon", "Block", Vector3.new(0.4, 0.6, 0.16), CFrame.new(0, -0.05, d + 0.08), lockColor, "Metal", "lid")
	local lockY = baseTop - 0.6
	add("Serrure", "Block", Vector3.new(0.8, 0.8, 0.2), CFrame.new(0, lockY, d / 2 + 0.08), lockColor, "Metal", "base")
	if s.gem then
		local g = s.gemSize
		add(
			"Cadre",
			"Block",
			Vector3.new(g + 0.35, g + 0.35, 0.2),
			CFrame.new(0, lockY, d / 2 + 0.16),
			GOLD,
			"Metal",
			"base"
		)
		add(
			"Gemme",
			"Block",
			Vector3.new(g, g, g * 0.6),
			CFrame.new(0, lockY, d / 2 + 0.26) * CFrame.Angles(0, 0, math.rad(45)),
			s.gem,
			"Neon",
			"base"
		)
	end
	if s.chain then
		for i = 0, 3 do
			add(
				"Chaine",
				"Block",
				Vector3.new(0.12, 0.32, 0.12),
				CFrame.new(-0.55 - i * 0.05, lockY - 0.45 - i * 0.26, d / 2 + 0.2)
					* CFrame.Angles(0, 0, math.rad(i % 2 == 0 and 15 or -15)),
				GOLD_DARK,
				"Metal",
				"base"
			)
			add(
				"Chaine",
				"Block",
				Vector3.new(0.12, 0.32, 0.12),
				CFrame.new(0.55 + i * 0.05, lockY - 0.45 - i * 0.26, d / 2 + 0.2)
					* CFrame.Angles(0, 0, math.rad(i % 2 == 0 and -15 or 15)),
				GOLD_DARK,
				"Metal",
				"base"
			)
		end
	end
	if s.crown then
		local top = d / 2 + 0.15
		add("Couronne", "Block", Vector3.new(1, 0.3, 0.7), CFrame.new(0, top, d / 2), GOLD, "Metal", "lid")
		for _, x in { -0.4, 0, 0.4 } do
			add(
				"Pointe",
				"Block",
				Vector3.new(0.18, 0.36, 0.18),
				CFrame.new(x, top + 0.3, d / 2) * CFrame.Angles(0, math.rad(45), 0),
				GOLD,
				"Metal",
				"lid"
			)
		end
		add(
			"Rubis",
			"Ball",
			Vector3.new(0.22, 0.22, 0.22),
			CFrame.new(0, top + 0.05, d / 2 + 0.36),
			rgb(255, 60, 80),
			"Neon",
			"lid"
		)
	end

	return { pieces = pieces, hinge = hinge, width = w, height = baseTop + d / 2, depth = d }
end

return ChestModels
