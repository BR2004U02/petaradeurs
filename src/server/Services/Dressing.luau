--[[
	Dressing : habille la carte en blocs (greybox) avec les modèles 3D importés.

	La carte est d'abord construite en pièces simples (MapBuilder) : ce sont elles qui
	donnent la collision et le gameplay. Ensuite, pour chaque structure de la liste
	ci-dessous dont le modèle existe dans ReplicatedStorage.Assets.Structures, on :
	- pose le modèle à la place du bloc principal et des blocs voisins qui en font
	  partie (`Hide`), mis à l'échelle de leur boîte englobante commune ;
	- rend ces blocs invisibles (ils gardent leur collision : le jeu ne change pas).
	Sans modèle importé, rien ne change : la greybox reste visible.

	Le modèle regarde vers le centre de la carte (`center`), sur l'axe le plus court
	du bloc (la façade d'une maison donne sur la rue).
]]

local Props = require(script.Parent.Props)

local Dressing = {}

export type Entry = {
	Objet: string, -- fiche de structure (attribut « Objet »)
	Template: string?, -- modèle importé, si son nom diffère de Objet
	Hide: { string }?, -- blocs voisins qui font partie de la structure
	Tile: boolean?, -- longue structure : le modèle est répété sur la longueur
	Fit: string?, -- "height" : seule la hauteur compte (le modèle déborde un peu)
	Reach: number?, -- distance (studs) jusqu'où chercher les blocs voisins `Hide`
	Hauteur: number?, -- hauteur visible minimale (studs), à l'échelle du personnage (~5,5)
	Mer: boolean?, -- la façade regarde la mer (Z négatif) au lieu du centre de la carte
}

-- Nom du bloc principal dans MapBuilder → structure.
Dressing.Entries = {
	-- Port-Frites
	-- Les entrepôts du quai ouvrent leurs portes de dock vers la mer.
	Entrepot = { Objet = "Entrepot", Mer = true },
	HalleCentrale = { Objet = "Entrepot", Mer = true },
	Maison = { Objet = "Maison" },
	MaisonCentrale = { Objet = "Maison" },
	Immeuble = { Objet = "Immeuble" },
	ImmeubleCentral = { Objet = "Immeuble" },
	Cabane = { Objet = "Cabane" },
	-- Échoppe : le comptoir (bloc) sert de couverture, l'auvent passe au-dessus des têtes.
	Etal = { Objet = "Etal", Hide = { "Auvent" }, Hauteur = 12 },
	Bateau = { Objet = "Bateau", Hide = { "Cabine" } },
	BateauCentral = { Objet = "Bateau", Hide = { "CabineCentrale" } },
	CoqueBateau = { Objet = "Bateau", Hide = { "Echafaudage" } },
	Bitte = { Objet = "Bitte" },
	ToilettesPortables = { Objet = "ToilettesPortables" },
	CuveSardines = { Objet = "CuveSardines" },
	PiedGrue = { Objet = "Grue", Hide = { "BrasGrue", "Cable", "CaisseSuspendue" }, Reach = 28 },
	PlateauManege = {
		Objet = "Manege",
		Hide = { "MatManege", "ToitManege", "Pointe", "ChevalDeBois", "BarreCheval" },
	},
	FondStand = { Objet = "ChambouleTout", Hide = { "AuventStand", "Boite", "Comptoir" } },
	Nacelle = { Objet = "Nacelle" },
	SocleSardine = { Objet = "SocleMascotte", Hide = { "Sardine", "StatueSardine" }, Fit = "height" },
	Passerelle = { Objet = "PasserelleUsine", Tile = true },
	-- La Saucisserie
	TapisRoulant = { Objet = "TapisRoulant", Hide = { "BandeTapis" } },
	Bac = { Objet = "Bac" },
	Machine = { Objet = "MachineSaucisses", Hide = { "Cheminee" } },
	Armoire = { Objet = "Armoire", Tile = true }, -- rangée de casiers
	Stock = { Objet = "Stock" },
	Hachoir = { Objet = "Hachoir", Hide = { "Entonnoir", "Manivelle" } },
	ToitFumoir = { Objet = "Fumoir", Hide = { "MurFumoir" } },
	GrandePoele = { Objet = "GrandePoele", Hide = { "ManchePoele" } },
	Saucisse = { Objet = "SaucisseGeante", Hide = { "BoutSaucisse" } },
	Bureau = { Objet = "Entrepot" },
	Vestiaire = { Objet = "Entrepot" },
	SocleMascotte = { Objet = "SocleMascotte", Hide = { "Mascotte", "StatueSardine" }, Fit = "height" },
	Ketchup = { Objet = "Ketchup" },
	Moutarde = { Objet = "Moutarde" },
	-- La Fête Foraine
	ToitChapiteau = {
		Objet = "Chapiteau",
		Hide = { "ToileChapiteau", "PoteauToit", "Fanion", "Drapeau", "PisteCirque" },
	},
	ToitTrainFantome = {
		Objet = "TrainFantome",
		Hide = { "MurTrainFantome", "PoteauToit", "Fanion", "Drapeau", "Fantome" },
	},
	SolPiste = { Objet = "PisteAutos", Hide = { "ToitPiste", "PoteauPiste", "MuretPiste" } },
	Guichet = { Objet = "Guichet" },
	Roulotte = { Objet = "Roulotte" },
	Boutique = { Objet = "StandJeu" },
	Buvette = { Objet = "Kiosque", Fit = "height" },
	VoieMontagnesRusses = { Objet = "MontagnesRusses", Hide = { "PilierVoie", "RambardeVoie" }, Tile = true },
	MoyeuRoue = { Objet = "GrandeRoue", Hide = { "GrandeRoue", "NacelleRoue", "PiedRoue" } },
	TourToboggan = { Objet = "TourToboggan", Hide = { "ToitToboggan" } },
	Palissade = { Objet = "Palissade", Tile = true },
	-- Place du Port (lobby)
	GrandPanneau = { Objet = "GrandPanneau", Hide = { "PiedPanneau" } },
	FondStandTir = { Objet = "StandTir" },
	Gilet = {
		Objet = "Contremaitre",
		Hide = { "Jambes", "Bande", "BrasG", "BrasD", "Tete", "Moustache", "Casque", "Visiere" },
	},
	PiedTrampoline = { Objet = "Trampoline", Hide = { "Trampoline" } },
} :: { [string]: Entry }

-- Boîte englobante (dans le monde, alignée sur les axes) d'une pièce.
local function worldBox(p: BasePart): (Vector3, Vector3)
	local cf, s = p.CFrame, p.Size / 2
	local half = Vector3.new(
		math.abs(cf.RightVector.X) * s.X + math.abs(cf.UpVector.X) * s.Y + math.abs(cf.LookVector.X) * s.Z,
		math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z,
		math.abs(cf.RightVector.Z) * s.X + math.abs(cf.UpVector.Z) * s.Y + math.abs(cf.LookVector.Z) * s.Z
	)
	return cf.Position - half, cf.Position + half
end

local function hideVisual(p: BasePart)
	p.Transparency = 1
	p.CastShadow = false
	for _, d in p:GetDescendants() do
		if d:IsA("Decal") or d:IsA("Texture") then
			d.Transparency = 1
		end
	end
end

--[[
	Pose les modèles importés sur la carte `root`. `center` : point vers lequel les
	façades se tournent. Renvoie le nombre de structures habillées.
]]
function Dressing.apply(root: Instance, center: Vector3): number
	if not Props.hasTemplates() then
		return 0
	end
	local byName: { [string]: { BasePart } } = {}
	for _, d in root:GetDescendants() do
		-- Les objets déjà en plusieurs pièces (Props, attribut « Objet ») ont leur propre modèle.
		if d:IsA("BasePart") and not (d.Parent and d.Parent:GetAttribute("Objet")) then
			local list = byName[d.Name]
			if not list then
				list = {}
				byName[d.Name] = list
			end
			table.insert(list, d)
		end
	end
	local used: { [BasePart]: boolean } = {}
	local count = 0
	for mainName, entry in Dressing.Entries do
		local templateName = entry.Template or entry.Objet
		if not Props.template(templateName) then
			continue
		end
		for _, main in byName[mainName] or {} do
			if used[main] then
				continue
			end
			local mn, mx = worldBox(main)
			local group = { main }
			-- Blocs voisins de la même structure : à moins de la taille du bloc principal.
			local reach = entry.Reach or math.max(mx.X - mn.X, mx.Z - mn.Z) * 0.75 + 6
			local mid = (mn + mx) / 2
			for _, hideName in entry.Hide or {} do
				for _, p in byName[hideName] or {} do
					local pos = p.CFrame.Position
					if not used[p] and math.abs(pos.X - mid.X) <= reach and math.abs(pos.Z - mid.Z) <= reach then
						table.insert(group, p)
					end
				end
			end
			for _, p in group do
				local a, b = worldBox(p)
				mn = mn:Min(a)
				mx = mx:Max(b)
			end
			local size = mx - mn
			local bottom = Vector3.new((mn.X + mx.X) / 2, mn.Y, (mn.Z + mx.Z) / 2)
			-- Le long côté du bloc suit le long côté (X) du modèle ; la face avant
			-- regarde le centre de la carte.
			local alongX = size.X >= size.Z
			local toCenter = center - bottom
			local yaw: number
			if entry.Mer then
				yaw = if alongX then math.pi else -math.pi / 2
			elseif alongX then
				yaw = if toCenter.Z >= 0 then 0 else math.pi
			else
				yaw = if toCenter.X >= 0 then math.pi / 2 else -math.pi / 2
			end
			local height = math.max(size.Y, entry.Hauteur or 0)
			local local_size = if alongX
				then Vector3.new(size.X, height, size.Z)
				else Vector3.new(size.Z, height, size.X)
			local placed = Props.placeTemplate(
				templateName,
				entry.Objet,
				main.Parent or root,
				CFrame.new(bottom) * CFrame.Angles(0, yaw, 0),
				local_size,
				{ tile = entry.Tile, fit = entry.Fit }
			)
			if placed then
				count += 1
				for _, p in group do
					used[p] = true
					hideVisual(p)
				end
			end
		end
	end
	return count
end

return Dressing
