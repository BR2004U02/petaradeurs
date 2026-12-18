--[[
	Lang : traduction français → anglais de tout le texte affiché.

	Le jeu est écrit en français. Plutôt que de remplacer chaque texte dans le code,
	le client traduit à la volée tout texte qui s'affiche (contrôleur Translator) :
	- correspondance exacte d'abord ;
	- puis modèles avec trous « {} » (ex. « Faire {} éliminations en {} ») : chaque
	  morceau capturé est traduit à son tour (noms de classes, d'équipes, d'armes) ;
	- puis découpage par lignes, par « · » et par « , » ;
	- puis on retire les emojis, chiffres et ponctuation autour du texte.
	Les noms des joueurs et les nombres ne sont jamais touchés.

	Langue : celle du compte Roblox (LocaleId commençant par « fr » → français,
	sinon anglais), ou le choix du joueur dans Réglages.
	Pour ajouter un texte : une ligne dans EN ci-dessous ; tests/lang.test.luau vérifie
	qu'aucun texte affiché ne reste en français.
]]

local Lang = {}

-- Valeurs en anglais ; dans les modèles, {1}, {2}… renvoient aux trous dans l'ordre.
Lang.EN = {
	----------------------------------------------------------------------
	-- Structures du décor (Config.Structures)
	----------------------------------------------------------------------
	["Barrière"] = "Fence",
	["Tache de teinte du sol"] = "Ground tint patch",
	["Chemin"] = "Path",
	["Piste de la Bétonnière"] = "Mixer track",
	["Flaque"] = "Puddle",
	["Tache d'huile"] = "Oil stain",
	["Éclaboussure"] = "Splatter",
	["Plaque d'égout"] = "Manhole cover",
	["Fissure"] = "Crack",
	["Pavés"] = "Cobblestones",
	["Terre"] = "Dirt patch",
	["Marquage au sol"] = "Road marking",
	["Confettis"] = "Confetti",
	["Touffe d'herbe"] = "Grass tuft",
	["Traces de pneus"] = "Tire tracks",
	["Papier froissé"] = "Crumpled paper",
	["Canette"] = "Can",
	["Barquette de frites"] = "Fries tray",
	["Arête de poisson"] = "Fish bone",
	["Corde"] = "Rope",
	["Pneu"] = "Tire",
	["Bouteille"] = "Bottle",
	["Planche"] = "Plank",
	["Carton"] = "Cardboard box",
	["Palette"] = "Pallet",
	["Saucisse tombée"] = "Dropped sausage",
	["Gobelet"] = "Paper cup",
	["Ticket"] = "Ticket",
	["Pop-corn"] = "Popcorn",
	["Bâton de barbe à papa"] = "Cotton candy stick",
	["Réverbère"] = "Street lamp",
	["Toilettes portables"] = "Portable toilet",
	["Entrepôt"] = "Warehouse",
	["Étal du marché"] = "Market stall",
	["Cuve à sardines"] = "Sardine tank",
	["Grue de port"] = "Harbor crane",
	["Manège"] = "Carousel",
	["Grande roue tombée"] = "Fallen Ferris wheel",
	["Hachoir géant"] = "Giant grinder",
	["Grande poêle"] = "Giant frying pan",
	["Saucisse géante"] = "Giant sausage",
	["Tapis roulant"] = "Conveyor belt",
	["Machine à saucisses"] = "Sausage machine",
	["Bac à viande"] = "Meat tub",
	["Armoire électrique"] = "Electrical cabinet",
	["Bouteille de ketchup"] = "Ketchup bottle",
	["Bouteille de moutarde"] = "Mustard bottle",
	["Train fantôme"] = "Ghost train",
	["Piste d'autos tamponneuses"] = "Bumper car rink",
	["Auto tamponneuse"] = "Bumper car",
	["Montagnes russes"] = "Roller coaster",
	["Barbe à papa"] = "Cotton candy",
	["Tour toboggan"] = "Slide tower",
	["Grande roue debout"] = "Ferris wheel",
	["Stand de tir"] = "Shooting gallery",
	["Contremaître"] = "Foreman",
	["Socle de mascotte"] = "Mascot plinth",
	["Stand de chamboule-tout"] = "Can toss stall",
	["Stand de confiserie"] = "Candy stall",
	["Stand de fléchettes"] = "Darts stall",
	["Pêche aux canards"] = "Duck fishing",
	["Caisse"] = "Crate",
	["Tonneau"] = "Barrel",
	["Échelle"] = "Ladder",
	["Trampoline"] = "Trampoline",
	["Maison"] = "House",
	["Immeuble"] = "Building",
	["Cabane"] = "Shack",
	["Kiosque"] = "Kiosk",
	["Bateau"] = "Boat",
	["Chamboule-tout"] = "Can toss",
	["Nacelle"] = "Gondola",
	["Bitte d'amarrage"] = "Mooring bollard",
	["Fumoir"] = "Smokehouse",
	["Stock"] = "Storeroom",
	["Passerelle d'usine"] = "Factory catwalk",
	["Chapiteau"] = "Big top",
	["Guichet"] = "Ticket booth",
	["Wagonnet"] = "Coaster car",
	["Roulotte"] = "Caravan",
	["Palissade"] = "Fence wall",
	["Grand Panneau JOUER"] = "Big PLAY Board",
	["Mannequin d'entraînement"] = "Training dummy",
	["Plongeoir"] = "Diving board",
	----------------------------------------------------------------------
	-- Noms du jeu : équipes, classes, armes, capacités, modes, cartes
	----------------------------------------------------------------------
	["Fanfare Rouge"] = "Red Brass Band",
	["Compagnie Bleue"] = "Blue Company",
	["Rouge"] = "Red",
	["Bleu"] = "Blue",
	["Bagarreur"] = "Brawler",
	["Pistonneur"] = "Pistoneer",
	["Gros Calibre"] = "Big Gun",
	["Docteur Rustine"] = "Doc Patch",
	["Boumboum"] = "Boomboom",
	["Fouine"] = "Weasel",
	["Assaut polyvalent"] = "All-round assault",
	["Tireur d'élite"] = "Sharpshooter",
	["Soldat lourd, tient une zone"] = "Heavy, holds a zone",
	["Soigneur"] = "Healer",
	["Démolisseur, dégâts de zone"] = "Demolisher, splash damage",
	["Flanqueur rapide"] = "Fast flanker",
	["Fusil à rivets"] = "Rivet Rifle",
	["Fusil d'assaut"] = "Assault Rifle",
	["Canon à piston"] = "Piston Cannon",
	["Mitrailleuse à manivelle"] = "Crank Gun",
	["Pistolet à bouchons double"] = "Double Cork Pistol",
	["Lance-pansements"] = "Bandage Launcher",
	["Lance-pétards"] = "Firecracker Launcher",
	["Poêle"] = "Frying Pan",
	["Clé à molette"] = "Wrench",
	["Baguette de pain"] = "Baguette",
	["Ruade"] = "Kickback",
	["Perchoir"] = "Perch",
	["Bouclier-barrique"] = "Barrel Shield",
	["Pique-nique"] = "Picnic",
	["Saut-fusée"] = "Rocket Jump",
	["Glissade invisible"] = "Invisible Slide",
	["Prise de chantier"] = "Site Capture",
	["Tenez les 3 zones"] = "Hold the 3 zones",
	["Mode du week-end"] = "Weekend Mode",
	["Prise de chantier avec une règle absurde"] = "Site Capture with an absurd rule",
	["Armes égales"] = "Equal Weapons",
	["Prise de chantier sans bonus d'arme"] = "Site Capture without weapon bonus",
	["vendredi au dimanche"] = "Friday to Sunday",
	["La Bétonnière"] = "The Cement Mixer",
	["Escortez ou bloquez la bétonnière"] = "Escort or block the cement mixer",
	["2 manches de 5 min"] = "2 rounds of 5 min",
	["Mêlée générale"] = "Free-for-All Brawl",
	["Chacun pour soi"] = "Every player for themselves",
	["premier à 20 éliminations"] = "first to 20 eliminations",
	["Première partie"] = "First match",
	["Contre des bots faciles"] = "Against easy bots",
	["Entraînement"] = "Training",
	["Seul ou en groupe contre des bots"] = "Solo or in a party against bots",
	["XP réduite"] = "reduced XP",
	["Tout le monde en Boumboum"] = "Everyone plays Boomboom",
	["Gravité de la lune"] = "Moon gravity",
	["Une balle, un kill"] = "One shot, one kill",
	["Port-Frites"] = "Fry Harbor",
	["La Saucisserie"] = "The Sausage Works",
	["La Fête Foraine"] = "The Funfair",
	["La Place du Port"] = "Harbor Square",
	["LA PLACE DU PORT"] = "HARBOR SQUARE",
	["Saison 1 : Marée haute"] = "Season 1: High Tide",
	["Terreur du port"] = "Harbor Terror",
	["Roi du chantier"] = "King of the Site",
	["Chasseur de casques"] = "Helmet Hunter",
	["Aimant à rivets"] = "Rivet Magnet",

	----------------------------------------------------------------------
	-- Décor (panneaux de la carte et du lobby)
	----------------------------------------------------------------------
	["Tyrolienne"] = "Zip line",
	["Chantier {}"] = "Site {1}",
	["Notre fondatrice"] = "Our founder",
	["LANCER DE POISSON"] = "FISH TOSS",
	["LE HACHOIR"] = "THE MINCER",
	["SAUCISSE DU MOIS"] = "SAUSAGE OF THE MONTH",
	["ZÉRO ACCIDENT DEPUIS 2 JOURS"] = "ZERO ACCIDENTS IN 2 DAYS",
	["JOUER"] = "PLAY",
	["Entre dans le cercle"] = "Step into the circle",
	["STAND DE TIR"] = "SHOOTING RANGE",
	["Le contremaître"] = "The foreman",
	["Mannequin {}"] = "Dummy {1}",
	["CONSERVERIE"] = "CANNERY",
	["CHANTIER NAVAL"] = "SHIPYARD",
	["SAUCISSES ROUGES"] = "RED SAUSAGES",
	["SAUCISSES BLEUES"] = "BLUE SAUSAGES",
	["ROULOTTES ROUGES"] = "RED CARAVANS",
	["ROULOTTES BLEUES"] = "BLUE CARAVANS",
	["TRAIN FANTÔME"] = "GHOST TRAIN",
	["GRAND CHAPITEAU"] = "BIG TOP",
	["TICKETS"] = "TICKETS",
	["AUTOS TAMPONNEUSES"] = "BUMPER CARS",
	["zzz"] = "zzz",

	----------------------------------------------------------------------
	-- Casier, boutique, objets
	----------------------------------------------------------------------
	["Commun"] = "Common",
	["Peu commun"] = "Uncommon",
	["Commune"] = "Common",
	["Peu commune"] = "Uncommon",
	["Rare"] = "Rare",
	["Épique"] = "Epic",
	["Epique"] = "Epic",
	["Légendaire"] = "Legendary",
	["Chapeau"] = "Hat",
	["Peinture"] = "Paint",
	["Mate"] = "Matte",
	["Bois"] = "Wood",
	["Marbre"] = "Marble",
	["Tôle striée"] = "Diamond plate",
	["Lave"] = "Lava",
	["Glace"] = "Ice",
	["Métal brillant"] = "Shiny metal",
	["Néon"] = "Neon",
	["Rouille"] = "Rust",
	["Mousse"] = "Moss",
	["Verre"] = "Glass",
	["D'origine"] = "Default",
	["Équiper"] = "Equip",
	["Retirer"] = "Remove",
	["Porté"] = "Worn",
	["Porté par {}"] = "Worn by {1}",
	["Voir en boutique"] = "See in shop",
	-- Armurerie (skins des armes)
	["Armurerie"] = "Armory",
	["Arme"] = "Weapon",
	["Skin"] = "Skin",
	["Skin · {}"] = "Skin · {1}",
	["Coloris"] = "Color",
	["Coloris · {}"] = "Color · {1}",
	["Coloris (ce skin garde ses couleurs)"] = "Color (this skin keeps its own colors)",
	["Cubique"] = "Blocky",
	["Meshy IA"] = "Meshy AI",
	["AR15"] = "AR15",
	["D'autres armes arriveront bientôt."] = "More weapons are coming soon.",
	["Gratuit pour l'instant"] = "Free for now",
	["Modèle 3D bientôt disponible"] = "3D model coming soon",
	["Skin équipé"] = "Skin equipped",
	["Skin indisponible"] = "Skin unavailable",
	["Arme inconnue"] = "Unknown weapon",
	["Le modèle de base en blocs, simple et lisible de loin."] = "The basic block model, simple and easy to read from afar.",
	["Le modèle détaillé généré par IA, qui change avec la rareté de l'arme."] = "The detailed AI-generated model, which changes with the weapon's rarity.",
	["Fusil d'assaut en pièces séparées : culasse qui recule, chargeur amovible."] = "Assault rifle in separate parts: sliding bolt, removable magazine.",
	["Pas encore à toi"] = "Not yours yet",
	["aucune caisse aléatoire"] = "no random crates",
	["chances des coffres affichées"] = "chest odds shown",
	["glisse pour tourner"] = "drag to rotate",
	["Couvre-chef de la classe"] = "Class headwear",
	["Couleur de ton équipe"] = "Your team's color",
	["Le couvre-chef de base de la classe, reconnaissable de loin."] = "The class's basic headwear, easy to spot from afar.",
	["L'arme prend la couleur de ton équipe."] = "Your weapon takes your team's color.",
	["En boutique aujourd'hui"] = "In the shop today",
	["Revient parfois dans la boutique du jour"] = "Sometimes returns to today's shop",
	["palier {} (premium)"] = "tier {1} (premium)",
	["palier {}"] = "tier {1}",
	["Offert au premier pas"] = "Given on your first steps",
	["Le couvre-chef officiel des dockers qui se donnent un genre."] = "The official headwear of dockers trying to look fancy.",
	["Garde les oreilles au chaud et le pompon en l'air."] = "Keeps your ears warm and the bobble up high.",
	["Pour se battre comme en vacances."] = "For fighting like you're on holiday.",
	["Il sent encore un peu le sable mouillé."] = "It still smells a bit of wet sand.",
	["Captent très bien les radios de la foire."] = "They pick up the fair's radio really well.",
	["Cuisson parfaite, deux fois dans l'huile."] = "Perfectly cooked, fried twice.",
	["Les cornes ne servent à rien, mais elles en jettent."] = "The horns are useless, but they look great.",
	["Attention, travaux sur ta tête."] = "Caution: roadworks on your head.",
	["Ne fait pas voler. On a vérifié."] = "It doesn't make you fly. We checked.",
	["Roi ou reine de la galette, pour toujours."] = "King or queen of the cake, forever.",
	["Assez d'ombre pour toute l'équipe."] = "Enough shade for the whole team.",
	["Fraîche du matin. Enfin, presque."] = "Fresh this morning. Well, almost.",
	["Croustillant, doré, et franchement trop grand."] = "Crispy, golden, and frankly too big.",
	["Le chic absolu sur un champ de bataille."] = "Pure class on a battlefield.",
	["Des étincelles au-dessus de la tête, sans brûler les cheveux."] = "Sparks above your head, without burning your hair.",
	["Coin coin. On ne sait jamais, avec la mer."] = "Quack quack. You never know with the sea.",
	["Pour celles et ceux qui ont le pied marin."] = "For those with sea legs.",
	["Le port obéit à qui porte ce chapeau."] = "The harbor obeys whoever wears this hat.",
	["Étanche, lourd, et très élégant."] = "Watertight, heavy, and very elegant.",
	["Remontée du fond du port, perle par perle."] = "Brought up from the harbor floor, pearl by pearl.",
	["Le premier casque de toute carrière qui pétarade."] = "The first helmet of every noisy career.",
	["Porte-bonheur pour la pêche aux sardines."] = "A lucky charm for sardine fishing.",
	["Le rouge qui va plus vite."] = "The red that goes faster.",
	["Acidulé à souhait."] = "Nice and tangy.",
	["Comme une journée sans nuages."] = "Like a cloudless day.",
	["Doux à l'œil, terrible au tir."] = "Sweet to look at, terrible to face.",
	["Discret, sobre, efficace."] = "Discreet, sober, efficient.",
	["Vernie à la main par un vieil ébéniste."] = "Hand-varnished by an old cabinetmaker.",
	["Taillée dans les marches de la mairie."] = "Carved from the town hall steps.",
	["Antidérapante, au cas où."] = "Non-slip, just in case.",
	["Ne pas toucher sans gants."] = "Do not touch without gloves.",
	["Garde ton arme au frais."] = "Keeps your weapon chilled.",
	["Ça brille, donc c'est mieux."] = "It shines, so it's better.",
	["Se voit de l'autre bout de la carte."] = "Visible from across the map.",
	["Une arme qui vibre d'énergie."] = "A weapon humming with energy.",
	["Elle a vécu, et elle tire encore."] = "It's been around, and it still shoots.",
	["Remontée des profondeurs, encore humide."] = "Pulled up from the depths, still damp.",
	["L'intérieur d'un coquillage, en plus solide."] = "The inside of a shell, only sturdier.",
	["La couleur tout au fond de la mer."] = "The color at the very bottom of the sea.",
	["Béret du port"] = "Harbor beret",
	["Bonnet à pompon"] = "Bobble hat",
	["Chapeau de paille"] = "Straw hat",
	["Seau de plage"] = "Beach bucket",
	["Antennes de martien"] = "Alien antennae",
	["Toque de friterie"] = "Fry-shop chef hat",
	["Casque de viking"] = "Viking helmet",
	["Cône de chantier"] = "Traffic cone",
	["Casquette à hélice"] = "Propeller cap",
	["Couronne en carton"] = "Cardboard crown",
	["Sombrero géant"] = "Giant sombrero",
	["Sardine sur la tête"] = "Sardine on the head",
	["Cornet de frites"] = "Cone of fries",
	["Haut-de-forme en or"] = "Golden top hat",
	["Auréole d'artificier"] = "Fireworker's halo",
	["Bouée canard"] = "Duck float",
	["Casquette de matelot"] = "Sailor cap",
	["Bicorne de capitaine"] = "Captain's bicorne",
	["Casque de scaphandrier"] = "Diving helmet",
	["Couronne de corail"] = "Coral crown",
	["Casque d'apprenti"] = "Apprentice helmet",
	["Bob de pêcheur"] = "Fisherman's bucket hat",
	["Rouge pompier"] = "Fire-engine red",
	["Vert pomme"] = "Apple green",
	["Bleu lagon"] = "Lagoon blue",
	["Rose bonbon"] = "Candy pink",
	["Noir mat"] = "Matte black",
	["Bois verni"] = "Varnished wood",
	["Marbre de mairie"] = "Town-hall marble",
	["Tôle de chantier"] = "Site sheet metal",
	["Coulée de lave"] = "Lava flow",
	["Glaçon"] = "Ice cube",
	["Or massif"] = "Solid gold",
	["Néon menthe"] = "Mint neon",
	["Champ de force"] = "Force field",
	["Vieille rouille"] = "Old rust",
	["Algues"] = "Seaweed",
	["Nacre"] = "Mother-of-pearl",
	["Abysses"] = "Abyss",
	["XP de passe"] = "pass XP",
	["XP de classe"] = "class XP",
	["Boîte de sardines"] = "Tin of sardines",
	["Caisse de sardines"] = "Crate of sardines",
	["Chalutier de sardines"] = "Trawler of sardines",
	["Banc de sardines"] = "School of sardines",
	["Sardines d'or"] = "Golden Sardines",
	["Pièces"] = "Coins",

	----------------------------------------------------------------------
	-- Messages rapides et signalement
	----------------------------------------------------------------------
	["Besoin de soin !"] = "Need healing!",
	["Suivez-moi !"] = "Follow me!",
	["Zone A !"] = "Zone A!",
	["Zone B !"] = "Zone B!",
	["Zone C !"] = "Zone C!",
	["Bien joué !"] = "Nice one!",
	["Triche"] = "Cheating",
	["Insultes"] = "Insults",
	["Antijeu"] = "Griefing",
	["Autre"] = "Other",

	----------------------------------------------------------------------
	-- Missions
	----------------------------------------------------------------------
	["Faire {} éliminations"] = "Get {1} eliminations",
	["Toucher {} fois la tête pour achever"] = "Finish {1} times with a headshot",
	["Faire {} éliminations au corps à corps"] = "Get {1} melee eliminations",
	["Prendre {} chantiers"] = "Capture {1} sites",
	["Soigner {} PV d'alliés"] = "Heal {1} HP on allies",
	["Terminer {} parties"] = "Finish {1} matches",
	["Gagner {} parties"] = "Win {1} matches",
	["Achever {} adversaires d'un tir à la tête"] = "Finish {1} opponents with a headshot",
	["Faire {} éliminations en {}"] = "Get {1} eliminations as {2}",
	["Prendre {} chantiers en {}"] = "Capture {1} sites as {2}",
	["Achever {} adversaires à la tête en {}"] = "Finish {1} opponents with a headshot as {2}",
	["Soigner {} PV en {}"] = "Heal {1} HP as {2}",
	["Faire {} éliminations au corps à corps en {}"] = "Get {1} melee eliminations as {2}",
	["Mission accomplie ({}) : {}"] = "Mission complete ({1}): {2}",
	["Connexion, jour {} : {}"] = "Login, day {1}: {2}",

	----------------------------------------------------------------------
	-- Messages du serveur
	----------------------------------------------------------------------
	["Carte : {}"] = "Map: {1}",
	["Mêlée générale ! Premier à {} éliminations."] = "Free-for-All Brawl! First to {1} eliminations.",
	["Manche {} : la {} escorte la bétonnière, la {} la bloque !"] = "Round {1}: the {2} escorts the cement mixer, the {3} blocks it!",
	["Mode du week-end : {} !"] = "Weekend Mode: {1}!",
	["Ta première partie ! Entre dans les cercles A, B et C pour les prendre."] = "Your first match! Step into circles A, B and C to capture them.",
	["Entraînement contre les bots : tenez les zones A, B et C."] = "Training against bots: hold zones A, B and C.",
	["Prise de chantier ! Tenez les zones A, B et C."] = "Site Capture! Hold zones A, B and C.",
	["Mannequin abattu en {} s ({})"] = "Dummy down in {1} s ({2})",
	["Double élimination !"] = "Double kill!",
	["Triple élimination !"] = "Triple kill!",
	["Quadruple élimination !"] = "Quad kill!",
	["Pétarade générale !"] = "Total mayhem!",
	["Série de {} !"] = "{1} kill streak!",
	["Série stoppée !"] = "Streak ended!",
	["Revanche !"] = "Revenge!",
	["Classe jouée"] = "Class in play",
	["Quitter la partie"] = "Leave match",
	["Sûr ? Clique encore"] = "Sure? Click again",
	["Tu n'es pas en partie"] = "You're not in a match",
	["Retour au port"] = "Back to the harbour",
	["Menu admin (Studio)"] = "Admin menu (Studio)",
	["Seulement dans Studio"] = "Studio only",
	["Profil inconnu"] = "Unknown profile",
	["Profil nouveau joueur remis à zéro"] = "New player profile reset",
	["Profil tout débloqué"] = "Everything unlocked profile",
	["Profil nouveau joueur"] = "New player profile",
	["Nouveau joueur"] = "New player",
	["Tout débloqué"] = "Everything unlocked",
	["Nouveau joueur à zéro"] = "Reset new player",
	["Profil : {}"] = "Profile: {1}",
	["(non sauvegardé)"] = "(not saved)",
	["Admin (Studio)"] = "Admin (Studio)",
	["Studio : profil nouveau joueur, sauvegardé à part d'une session à l'autre"] = "Studio: new player profile, saved separately between sessions",
	["Changer"] = "Switch",
	["Tu joues maintenant {}"] = "You now play {1}",
	-- Boutique : offres (étape 2 du rapport)
	["Casquette du contremaître"] = "Foreman's cap",
	["La casquette des apprentis qui ont tout compris dès le premier jour."] = "The cap of apprentices who got it right from day one.",
	["Carte du Port VIP"] = "VIP Harbour Card",
	["Trousse de l'apprenti"] = "Apprentice kit",
	["Café du contremaître"] = "Foreman's coffee",
	["Bienvenue sur le chantier ! Ta Trousse de l'apprenti est dans ton Casier"] = "Welcome to the site! Your Apprentice kit is in your Locker",
	["Merci ! Le café est servi"] = "Thanks! Coffee is served",
	["Plus de café en réserve"] = "No coffee left",
	["Café bu : XP x{} pendant {} min !"] = "Coffee time: XP x{1} for {2} min!",
	["Café du contremaître : XP x{}"] = "Foreman's coffee: XP x{1}",
	["{} : +{} % de Pièces"] = "{1}: +{2}% Coins",
	["Merci ! {} activée"] = "Thanks! {1} activated",
	["Sardines d'or et offres"] = "Golden Sardines and offers",
	["Cette offre arrive bientôt"] = "This offer is coming soon",
	["x2 au 1er achat !"] = "x2 on first purchase!",
	["{} Sardines + casquette + {} cafés"] = "{1} Sardines + cap + {2} coffees",
	["XP x{} pendant {} min"] = "XP x{1} for {2} min",
	["XP x{} tout de suite"] = "XP x{1} right now",
	["Café en Sardines"] = "Coffee for Sardines",
	["Mes cafés : {}"] = "My coffees: {1}",
	["Boire"] = "Drink",
	["En cours : encore {}"] = "Active: {1} left",
	["Aucun café en cours"] = "No coffee active",
	-- Boutique : abonnement Club du Port et cadeaux (fin de l'étape 2)
	["Club du Port"] = "Harbour Club",
	["Membre ✔ {}"] = "Member ✔ {1}",
	["Sardines du jour reçues"] = "Today's Sardines received",
	["+{} 🐟 par jour"] = "+{1} 🐟 per day",
	["+{} 🐟 par jour, +{} % d'XP"] = "+{1} 🐟 per day, +{2}% XP",
	["R$ {}/mois"] = "R$ {1}/month",
	["Achat impossible pour l'instant"] = "Purchase unavailable right now",
	["{} : cadeau du jour"] = "{1}: daily gift",
	["{} : +{} % d'XP"] = "{1}: +{2}% XP",
	["Bienvenue au {} !"] = "Welcome to the {1}!",
	["Caisse de sardines (cadeau)"] = "Crate of sardines (gift)",
	["Chalutier de sardines (cadeau)"] = "Trawler of sardines (gift)",
	["🎁 Offrir"] = "🎁 Gift",
	["🎁 Offrir un cadeau"] = "🎁 Send a gift",
	["À qui ?"] = "To whom?",
	["Pour {}"] = "For {1}",
	["Personne d'autre sur le serveur pour l'instant"] = "Nobody else on the server yet",
	["Choisis d'abord un joueur à gauche"] = "First pick a player on the left",
	["Cadeaux en Sardines restants aujourd'hui : {}"] = "Sardine gifts left today: {1}",
	["Ou un pack de Sardines d'or (Robux)"] = "Or a Golden Sardines pack (Robux)",
	["Les cadeaux sont fermés pour l'instant"] = "Gifts are closed for now",
	["Ce joueur n'est plus sur le serveur"] = "This player is no longer on the server",
	["Tu ne peux pas t'offrir un cadeau"] = "You can't send yourself a gift",
	["{} a déjà cet objet"] = "{1} already has this item",
	["Assez de cadeaux pour aujourd'hui !"] = "That's enough gifts for today!",
	["Cet objet ne s'offre pas"] = "This item can't be gifted",
	["Offre inconnue"] = "Unknown offer",
	["🎁 {} t'offre {} ! Il est dans ton Casier"] = "🎁 {1} gives you {2}! It's in your Locker",
	["{} offert à {} !"] = "{1} gifted to {2}!",
	["🎁 {} t'offre {} 🐟 Sardines d'or !"] = "🎁 {1} gives you {2} 🐟 Golden Sardines!",
	["Cadeau envoyé à {} : {} 🐟"] = "Gift sent to {1}: {2} 🐟",
	["Ton ami est parti : les {} 🐟 Sardines d'or sont pour toi"] = "Your friend left: the {1} 🐟 Golden Sardines are yours",
	-- Arsenal : armes à améliorer avec des plans (étape 3)
	["{} · niveau max"] = "{1} · max level",
	["niveau max"] = "max level",
	["{} · plans {}/{} · +{} % dégâts"] = "{1} · blueprints {2}/{3} · +{4}% damage",
	["plans {}/{}"] = "blueprints {1}/{2}",
	["+{} % dégâts"] = "+{1}% damage",
	["Améliorer"] = "Upgrade",
	["+1 plan"] = "+1 blueprint",
	["Il te faut {} plans"] = "You need {1} blueprints",
	["Arme déjà Légendaire"] = "Weapon already Legendary",
	["Plan indisponible"] = "Blueprint unavailable",
	["Plan ajouté"] = "Blueprint added",
	["Plan trouvé sur le chantier : {}"] = "Blueprint found on site: {1}",
	["+{} plan d'arme"] = "+{1} weapon blueprint",
	["+{} plans d'arme"] = "+{1} weapon blueprints",
	["Arbres de récompenses"] = "Reward trees",
	["{} · niveau {}"] = "{1} · level {2}",
	["Niveau {} : {}"] = "Level {1}: {2}",
	["Arbre terminé ✔"] = "Tree complete ✔",
	["Compte"] = "Account",
	["Arbre du compte, niveau {}"] = "Account tree, level {1}",
	["Arbre {}, niveau {}"] = "{1} tree, level {2}",
	-- Coffres
	["Petit coffre"] = "Small chest",
	["Coffre"] = "Chest",
	["Coffre aux trésors"] = "Treasure chest",
	["Trésor royal"] = "Royal treasure",
	["Coffre inconnu"] = "Unknown chest",
	["Tu n'as pas ce coffre"] = "You don't have this chest",
	["Les coffres payants ne sont pas disponibles sur ton compte"] = "Paid chests aren't available on your account",
	["Cosmétique"] = "Cosmetic",
	["Cosmétique {}"] = "{1} cosmetic",
	["Plan d'arme"] = "Weapon blueprint",
	["Contenu : {} tirages. Chances de chaque tirage :"] = "Contents: {1} draws. Odds of each draw:",
	["{} à {} Pièces"] = "{1} to {2} Coins",
	["Gagné à la victoire : {} % de chances. Un cosmétique déjà à toi devient des Pièces."] = "Won on victory: {1}% chance. A cosmetic you already own becomes Coins.",
	["Gagne ce coffre en remportant des parties"] = "Win matches to earn this chest",
	["{} · {} en réserve"] = "{1} · {2} in stock",
	["{} tirages · {} % par victoire"] = "{1} draws · {2}% per win",
	["{} tirages"] = "{1} draws",
	["{} % par victoire"] = "{1}% per win",
	["Ouvrir ({})"] = "Open ({1})",
	["Ouvrir"] = "Open",
	["Voir"] = "View",
	["Inventaire plein pour ce coffre : ouvre-en d'abord"] = "Inventory full for this chest: open some first",
	["Mes coffres"] = "My chests",
	["ÉPIQUE !"] = "EPIC!",
	["LÉGENDAIRE !"] = "LEGENDARY!",
	["Dans ton inventaire : {}"] = "In your inventory: {1}",
	["En jouant seulement"] = "By playing only",
	["✨ Cosmétiques"] = "✨ Cosmetics",
	["🎁 Coffres"] = "🎁 Chests",
	["Contient {} 💰"] = "Contains {1} 💰",
	["Gagne des coffres en remportant des parties, ou prends-en en boutique."] = "Earn chests by winning matches, or grab some in the shop.",
	["📦 Inventaire"] = "📦 Inventory",
	["Inventaire"] = "Inventory",
	["{} ajouté à ton inventaire"] = "{1} added to your inventory",
	["Super !"] = "Great!",
	["aucun"] = "none",
	["Victoire : {} gagné !"] = "Victory: {1} won!",
	["Active à vie ✔"] = "Active for life ✔",
	["+{} % de Pièces, à vie"] = "+{1}% Coins, for life",
	["Effet d'élimination"] = "Elimination effect",
	["Traînée"] = "Trail",
	["Bulles de savon"] = "Soap bubbles",
	["Confettis de fanfare"] = "Brass band confetti",
	["Étoiles filantes"] = "Shooting stars",
	["Pluie de sardines"] = "Sardine rain",
	["Frites volantes"] = "Flying fries",
	["Bulles des abysses"] = "Abyss bubbles",
	["Feu d'artifice"] = "Fireworks",
	["Traînée de bulles"] = "Bubble trail",
	["Fumée de friture"] = "Fry smoke",
	["Ketchup-moutarde"] = "Ketchup and mustard",
	["Marée haute"] = "High tide",
	["Étincelles"] = "Sparks",
	["Arc-en-ciel"] = "Rainbow",
	["Confettis d'origine"] = "Default confetti",
	["Un nuage de confettis à chaque élimination."] = "A cloud of confetti on every elimination.",
	["Aucune traînée"] = "No trail",
	["Rien ne te suit quand tu bouges."] = "Nothing follows you when you move.",
	["Des bulles qui s'envolent en douceur."] = "Bubbles that gently float away.",
	["Toute la fanfare fête ton élimination."] = "The whole brass band celebrates your elimination.",
	["Ta victime voit trente-six chandelles."] = "Your victim sees stars.",
	["Il pleut des sardines sur ta victime."] = "It rains sardines on your victim.",
	["Une barquette de frites qui explose."] = "A tray of fries goes boom.",
	["Des bulles remontées du fond du port."] = "Bubbles rising from the bottom of the harbor.",
	["Une fusée, puis le bouquet final."] = "A rocket, then the grand finale.",
	["Un sillage de bulles derrière toi."] = "A wake of bubbles behind you.",
	["Ça sent la friterie quand tu passes."] = "Smells like a fry shop when you pass by.",
	["Rouge et jaune, comme un bon hot-dog."] = "Red and yellow, like a good hot dog.",
	["La vague te suit partout."] = "The wave follows you everywhere.",
	["Tu fais des étincelles, au sens propre."] = "You literally make sparks.",
	["Tous les regards sont sur toi."] = "All eyes on you.",
	["Studio : profil de test, tout est débloqué (classes, cosmétiques, passe, monnaies). Rien n'est sauvegardé."] = "Studio: test profile, everything unlocked (classes, cosmetics, pass, currencies). Nothing is saved.",
	["Sauvegarde désactivée ici (Studio sans accès aux API ou jeu non publié)"] = "Saving is off here (Studio without API access, or game not published)",
	["{} se débloque au niveau {}"] = "{1} unlocks at level {2}",
	["Ce week-end, tout le monde joue {} !"] = "This weekend, everyone plays {1}!",
	["{} au prochain respawn"] = "{1} on next respawn",
	["Seul le chef du groupe lance la partie"] = "Only the party leader can start the match",
	["Retour au lobby après le podium"] = "Back to the lobby after the podium",
	["Tu étais inactif : retour au port. Un bot a pris ta place."] = "You were idle: back to the harbor. A bot took your place.",
	["Tu ne bouges plus : retour au port dans 15 s si tu restes inactif."] = "You stopped moving: back to the harbor in 15 s if you stay idle.",
	["Tu rejoins la {} en cours de manche !"] = "You join the {1} mid-round!",
	["Tu rejoins la Mêlée générale en cours !"] = "You join the Free-for-All Brawl in progress!",
	["Ce mode n'est pas disponible en ce moment"] = "This mode isn't available right now",
	["Annule la recherche pour changer de mode"] = "Cancel the search to change mode",
	["{} prend le chantier {} !"] = "{1} captures site {2}!",
	["La téléportation a échoué, réessaie"] = "Teleport failed, try again",
	["Impossible de lancer l'entraînement, réessaie"] = "Couldn't start training, try again",
	["Entraînement : téléportation…"] = "Training: teleporting…",
	["Partie trouvée ! Téléportation…"] = "Match found! Teleporting…",
	["Parties privées disponibles une fois le jeu publié avec ses deux places"] = "Private matches are available once the game is published with both places",
	["Seul le chef du groupe crée une partie privée"] = "Only the party leader can create a private match",
	["Impossible de créer la partie, réessaie"] = "Couldn't create the match, try again",
	["Partie privée {} : donne ce code à tes amis"] = "Private match {1}: give this code to your friends",
	["Code invalide"] = "Invalid code",
	["Aucune partie avec ce code"] = "No match with this code",
	["Téléportation vers la partie {}"] = "Teleporting to match {1}",
	["Doucement !"] = "Easy there!",
	["Action inconnue"] = "Unknown action",
	["Données en cours de chargement"] = "Data still loading",
	["Erreur, réessaie"] = "Error, try again",
	["Nouvelle journée : nouvelles missions et nouvelle boutique !"] = "New day: new missions and a new shop!",
	["Courir et sauter"] = "Run and jump",
	["Tirer sur trois mannequins"] = "Shoot three dummies",
	["Entrer dans le cercle JOUER"] = "Step into the PLAY circle",
	["Tutoriel passé. Bonne partie !"] = "Tutorial skipped. Have a good match!",
	["Bravo, apprenti"] = "Well done, apprentice",
	["Ouvre ton Casier (touche B ou 🎒 Menu) pour mettre ton casque !"] = "Open your Locker (B key or 🎒 Menu) to put on your helmet!",
	["Tutoriel terminé"] = "Tutorial complete",
	["Joueur inconnu"] = "Unknown player",
	["Ce joueur n'est pas sur ce serveur"] = "This player isn't on this server",
	["Seul le chef du groupe peut inviter"] = "Only the party leader can invite",
	["Groupe complet"] = "Party full",
	["{} est déjà dans un groupe"] = "{1} is already in a party",
	["{} t'invite dans son groupe (menu 🎒 > Groupe)"] = "{1} invites you to their party (🎒 menu > Party)",
	["Invitation envoyée à {}"] = "Invite sent to {1}",
	["Invitation expirée"] = "Invite expired",
	["Ce groupe n'existe plus"] = "This party no longer exists",
	["Attends la fin de la partie"] = "Wait for the match to end",
	["{} rejoint le groupe"] = "{1} joined the party",
	["Tu rejoins le groupe de {}"] = "You joined {1}'s party",
	["Le chef a quitté : groupe dissous"] = "The leader left: party disbanded",
	["{} a quitté le groupe"] = "{1} left the party",
	["Tu as quitté le groupe"] = "You left the party",
	["{} d'XP"] = "{1} XP",
	["Première victoire du jour"] = "First win of the day",
	["Prestige {} !"] = "Prestige {1}!",
	["Objet introuvable"] = "Item not found",
	["Déjà dans ton Casier"] = "Already in your Locker",
	["Cet objet n'est plus en boutique"] = "This item is no longer in the shop",
	["Prix indisponible dans cette monnaie"] = "Price not available in this currency",
	["Pas assez de Pièces"] = "Not enough Coins",
	["Pas assez de Sardines d'or"] = "Not enough Golden Sardines",
	["{} ajouté au Casier !"] = "{1} added to your Locker!",
	["Données pas encore chargées"] = "Data not loaded yet",
	["Aucune saison en cours"] = "No season in progress",
	["Tu as déjà le passe premium"] = "You already have the premium pass",
	["Passe premium débloqué !"] = "Premium pass unlocked!",
	["Classe inconnue"] = "Unknown class",
	["Emplacement inconnu"] = "Unknown slot",
	["Objet non possédé"] = "Item not owned",
	["Équipé"] = "Equipped",
	["Merci ! +{} 🐟 Sardines d'or"] = "Thanks! +{1} 🐟 Golden Sardines",
	["{} déjà possédé : +{} 💰"] = "{1} already owned: +{2} 💰",
	["Passe : {}"] = "Pass: {1}",
	["Palier {} du passe atteint !"] = "Pass tier {1} reached!",
	["Signalement impossible"] = "Couldn't send the report",
	["Un signalement par minute, pas plus"] = "One report per minute, no more",
	["Merci, {} est signalé. Tu peux aussi le bloquer, ou le signaler à Roblox (menu Échap)."] = "Thanks, {1} has been reported. You can also block them, or report them to Roblox (Esc menu).",
	["Partie entre amis +{} %"] = "Playing with friends +{1} %",

	----------------------------------------------------------------------
	-- Interface de jeu (HUD)
	----------------------------------------------------------------------
	["Rien à agripper par là"] = "Nothing to grab over there",
	["Trop haut pour le grappin"] = "Too high for the grapple",
	["Le Perchoir sert à monter !"] = "The Perch is for climbing up!",
	["Invisible ! (tirer te fait repérer)"] = "Invisible! (shooting gives you away)",
	["Recharge…"] = "Reloading…",
	["Ruade [E]"] = "Kickback [E]",
	["{} [{}]"] = "{1} [{2}]", -- capacité et sa touche
	["Entre dans le cercle jaune ou appuie sur JOUER"] = "Step into the yellow circle or press PLAY",
	["Cercle jaune ou {} : JOUER"] = "Yellow circle or {1}: PLAY",
	["Cercle jaune : JOUER"] = "Yellow circle: PLAY",
	["1 à 6 : classe"] = "1 to 6: class",
	["{} : classes"] = "{1}: classes",
	["{} : menu et groupe"] = "{1}: menu and party",
	["Jouer"] = "Play",
	["Classes"] = "Classes",
	["Choisis ta classe"] = "Choose your class",
	["Rejouer"] = "Play again",
	["Retour au lobby"] = "Back to lobby",
	["Menu"] = "Menu",
	["Niv. {}"] = "Lvl {1}",
	["Tir"] = "Fire",
	["Capa"] = "Skill",
	["Coup"] = "Hit",
	["Glisse"] = "Slide",
	["Visée"] = "Aim",
	["Classe"] = "Class",
	["Niveau de classe {}"] = "Class level {1}",
	["Niveau {}"] = "Level {1}",
	["PV"] = "HP",
	["{} PV"] = "{1} HP",
	["a bu la tasse"] = "fell in the drink",
	["a glissé sur une frite"] = "slipped on a fry",
	["{} gagne le chantier !"] = "{1} wins the site!",
	["Match nul, tout le monde au bistrot"] = "It's a draw, everyone to the café",
	["{} gagne la Mêlée générale !"] = "{1} wins the Free-for-All Brawl!",
	["Tu finis {}e sur {}"] = "You finished #{1} of {2}",
	["Tu finis {}er sur {}"] = "You finished #{1} of {2}",
	["Classement"] = "Leaderboard",
	["{} K / {} M / {} zones"] = "{1} K / {2} D / {3} zones",
	["{} K / {} M"] = "{1} K / {2} D",
	["Mo"] = "MB",
	["« {} » : {}"] = "“{1}”: {2}",
	["Débloqué : {}"] = "Unlocked: {1}",
	["Niveau {} → {}"] = "Level {1} → {2}",
	["Manche {}"] = "Round {1}",
	["Poussez la bétonnière !"] = "Push the cement mixer!",
	["Bloquez la bétonnière !"] = "Block the cement mixer!",
	["Toi {}"] = "You {1}",
	["1er {}"] = "1st {1}",
	["PRÊT !"] = "READY!",
	["PRÊT ! ✔"] = "READY! ✔",
	["Recherche d'une partie… {}"] = "Looking for a match… {1}",
	["JOUER pour annuler"] = "PLAY to cancel",
	["Tu rejoins la partie en cours…"] = "Joining the match in progress…",
	["Partie en cours : JOUER pour la rejoindre"] = "Match in progress: PLAY to join",
	["La partie commence dans {} s"] = "Match starts in {1} s",
	["Prêt ! En attente…"] = "Ready! Waiting…",
	["Partie privée"] = "Private match",
	["code {}"] = "code {1}",
	["Réapparition dans {} s"] = "Respawning in {1} s",
	["Changement appliqué à la réapparition"] = "Change applied on respawn",
	["Change tout de suite dans le lobby"] = "Changes right away in the lobby",
	["Salut l'apprenti ! Je suis le contremaître. Cours jusqu'au stand de tir avec le joystick, et saute un coup !"] = "Hi apprentice! I'm the foreman. Run to the shooting range with the joystick, and do a jump!",
	["Salut l'apprenti ! Je suis le contremaître. Cours jusqu'au stand de tir ({} pour sprinter) et saute un coup ({}) !"] = "Hi apprentice! I'm the foreman. Run to the shooting range ({1} to sprint) and do a jump ({2})!",
	["Bien ! Maintenant, tire sur trois mannequins différents avec le gros bouton de tir."] = "Good! Now shoot three different dummies with the big fire button.",
	["Bien ! Maintenant, tire sur trois mannequins différents ({})."] = "Good! Now shoot three different dummies ({1}).",
	["Parfait, t'es prêt. Entre dans le cercle JOUER pour ta première partie !"] = "Perfect, you're ready. Step into the PLAY circle for your first match!",
	["Prends les cercles A, B et C. Les bots sont gentils aujourd'hui, profites-en !"] = "Take circles A, B and C. The bots are gentle today, enjoy it!",
	["Passer"] = "Skip",
	["{}  ({}/3)"] = "{1}  ({2}/3)",
	["Messages rapides"] = "Quick messages",

	----------------------------------------------------------------------
	-- Menu (Casier, Boutique, Missions, Passe, Groupe, Réglages)
	----------------------------------------------------------------------
	["Casier"] = "Locker",
	["Boutique"] = "Shop",
	["Missions"] = "Missions",
	["Passe"] = "Pass",
	["Groupe"] = "Party",
	["Réglages"] = "Settings",
	["Passe de combat"] = "Battle pass",
	["Connexion 7 jours"] = "7-day login",
	["Le serveur ne répond pas, réessaie"] = "The server isn't responding, try again",
	["Chapeaux"] = "Hats",
	["Peintures d'arme"] = "Weapon paints",
	["Remettre"] = "Reset",
	["Dans ton Casier"] = "In your Locker",
	["Acheter"] = "Buy",
	["Boutique du jour"] = "Today's shop",
	["nouvelle boutique dans {}"] = "new shop in {1}",
	["Vedette encore {}"] = "Featured for {1}",
	["aucune caisse aléatoire : tu sais toujours ce que tu achètes"] = "no random crates: you always know what you're buying",
	["Bientôt"] = "Soon",
	["Les packs arrivent bientôt"] = "Packs are coming soon",
	["Connexion"] = "Login",
	["une récompense par jour"] = "one reward per day",
	["Jour {}"] = "Day {1}",
	["Missions du jour"] = "Daily missions",
	["nouvelles dans {}"] = "new ones in {1}",
	["Missions de la semaine"] = "Weekly missions",
	["Missions de classe (XP de classe)"] = "Class missions (class XP)",
	["hors saison"] = "off-season",
	["fin dans {}"] = "ends in {1}",
	["Palier {} / {}"] = "Tier {1} / {2}",
	["Passe terminé !"] = "Pass complete!",
	["Passe premium actif"] = "Premium pass active",
	["Passe premium : {}"] = "Premium pass: {1}",
	["Gratuit"] = "Free",
	["Premium"] = "Premium",
	["{} t'invite dans son groupe"] = "{1} invites you to their party",
	["Accepter"] = "Accept",
	["Refuser"] = "Decline",
	["Mon groupe ({} / {})"] = "My party ({1} / {2})",
	["{} (toi)"] = "{1} (you)",
	["Quitter le groupe"] = "Leave party",
	["Un groupe joue toujours dans la même équipe. Le chef lance la partie pour tout le monde."] = "A party always plays on the same team. The leader starts the match for everyone.",
	["Joueurs sur ce serveur"] = "Players on this server",
	["Personne d'autre ici pour l'instant"] = "Nobody else here yet",
	["Inviter"] = "Invite",
	["Pourquoi signaler {} ?"] = "Why report {1}?",
	["Partie privée (des bots complètent les équipes)"] = "Private match (bots fill the teams)",
	["Disponible une fois le jeu publié avec ses deux places (lobby et partie)."] = "Available once the game is published with both places (lobby and match).",
	["Créer une partie privée"] = "Create a private match",
	["Rejoindre"] = "Join",
	["Activé"] = "On",
	["Désactivé"] = "Off",
	["Sensibilité de la souris"] = "Mouse sensitivity",
	["Vitesse de la visée à la souris"] = "Mouse aiming speed",
	["Volume des effets"] = "Effects volume",
	["Tirs, touches, captures"] = "Shots, hits, captures",
	["Mode économie"] = "Battery saver",
	["Mode économie activé : ton appareil rame un peu (Réglages pour le couper)"] = "Battery saver on: your device is struggling a bit (Settings to turn it off)",
	["Moins de confettis, sans ombres ni contours : pour les petits téléphones"] = "Less confetti, no shadows or outlines: for small phones",
	["Mode daltonien"] = "Colorblind mode",
	["La Fanfare Rouge s'affiche en orange"] = "The Red Brass Band shows in orange",
	["Langue"] = "Language",
	["Langue des menus et des messages"] = "Language of menus and messages",
	["Auto"] = "Auto",
	["Français"] = "Français",
	["English"] = "English",
	["{} s'ouvre après ta prochaine partie."] = "{1} opens after your next match.",
	["{} s'ouvre après {} parties de plus."] = "{1} opens after {2} more matches.",
	["Va d'abord t'amuser un peu !"] = "Go have some fun first!",
	["Chargement de ton profil…"] = "Loading your profile…",
	["Sauvegarde désactivée ici : rien ne sera gardé"] = "Saving is off here: nothing will be kept",
	["Nouvel onglet dans le Menu : {} !"] = "New tab in the Menu: {1}!",
	["Achat en cours de traitement…"] = "Purchase processing…",

	----------------------------------------------------------------------
	-- Réglages > Commandes (registre Shared.Controls)
	----------------------------------------------------------------------
	["Général"] = "General",
	["Commandes"] = "Controls",
	["Combat"] = "Combat",
	["Déplacement"] = "Movement",
	["Interface"] = "Interface",
	["Tirer"] = "Fire",
	["Capacité spéciale"] = "Special ability",
	["Viser à la lunette"] = "Aim down the scope",
	["Recharger"] = "Reload",
	["Corps à corps"] = "Melee",
	["Sauter (deux fois : double saut)"] = "Jump (twice: double jump)",
	["Sprinter"] = "Sprint",
	["Glissade"] = "Slide",
	["JOUER (au lobby)"] = "PLAY (in the lobby)",
	["Choix de la classe"] = "Class selection",
	["Menu (Casier, Boutique, Groupe…)"] = "Menu (Locker, Shop, Party…)",
	["Signaler un endroit"] = "Ping a spot",
	["Afficher FPS et ping"] = "Show FPS and ping",
	["Touche 1"] = "Key 1",
	["Touche 2"] = "Key 2",
	["Manette"] = "Gamepad",
	["Appuie…"] = "Press…",
	["Tout réinitialiser"] = "Reset all",
	["Touches par défaut remises"] = "Default keys restored",
	["Cette touche est réservée"] = "This key is reserved",
	["Touche {} retirée de « {} »"] = "Key {1} removed from “{2}”",
	["Clique sur une touche puis appuie sur la nouvelle. Échap : annuler · Retour arrière : effacer."] = "Click a key, then press the new one. Esc: cancel · Backspace: clear.",
	["Clique sur une touche puis appuie sur la nouvelle. Échap : annuler"] = "Click a key, then press the new one. Esc: cancel",
	["Retour arrière : effacer."] = "Backspace: clear.",
	["Sur téléphone, les commandes sont les boutons à l'écran. Ces touches servent avec un clavier ou une manette."] = "On phones, the controls are the on-screen buttons. These keys are for a keyboard or a gamepad.",
	["Clic gauche"] = "Left click",
	["Clic droit"] = "Right click",
	["Clic molette"] = "Middle click",
	["Espace"] = "Space",
	["Entrée"] = "Enter",
	["Maj gauche"] = "Left Shift",
	["Maj droite"] = "Right Shift",
	["Ctrl gauche"] = "Left Ctrl",
	["Ctrl droit"] = "Right Ctrl",
	["Alt gauche"] = "Left Alt",
	["Alt droit"] = "Right Alt",
	["Verr. maj"] = "Caps Lock",
	["Suppr"] = "Delete",
	["Inser"] = "Insert",
	["Début"] = "Home",
	["Fin"] = "End",
	["Page haut"] = "Page Up",
	["Page bas"] = "Page Down",
	["Entrée (pavé)"] = "Keypad Enter",
	["Croix ↑"] = "D-pad ↑",
	["Croix ↓"] = "D-pad ↓",
	["Croix ←"] = "D-pad ←",
	["Croix →"] = "D-pad →",
}

----------------------------------------------------------------------
-- Moteur de traduction
----------------------------------------------------------------------
local exact: { [string]: string } = {}
type Template = { pattern: string, value: string, literal: number }
local templates: { Template } = {}

local function escape(s: string): string
	return (s:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0"))
end

for fr, en in Lang.EN do
	if fr:find("{}", 1, true) then
		local pieces = string.split(fr, "{}")
		local escaped = {}
		local literal = 0
		for _, piece in pieces do
			table.insert(escaped, escape(piece))
			literal += #piece
		end
		table.insert(templates, {
			pattern = "^" .. table.concat(escaped, "(.-)") .. "$",
			value = en,
			literal = literal,
		})
	else
		exact[fr] = en
	end
end
-- Les modèles les plus précis (plus de texte fixe) passent en premier.
table.sort(templates, function(a, b)
	if a.literal ~= b.literal then
		return a.literal > b.literal
	end
	return a.pattern < b.pattern
end)
Lang.templateCount = #templates

local function hasLetter(s: string): boolean
	return s:find("%a") ~= nil or s:find("[\195-\201]") ~= nil
end

local function isLetter(cp: number): boolean
	return (cp >= 65 and cp <= 90)
		or (cp >= 97 and cp <= 122)
		or (cp >= 0xC0 and cp <= 0x24F and cp ~= 0xD7 and cp ~= 0xF7)
end

-- Sépare « 🎒 Casier ! » en « 🎒 », « Casier », « ! » (préfixe et suffixe sans lettres).
local function core(s: string): (string, string, string)
	local first, last
	for pos, cp in utf8.codes(s) do
		if isLetter(cp) then
			first = first or pos
			last = pos
		end
	end
	if not first then
		return s, "", ""
	end
	local lastEnd = utf8.offset(s, 2, last) or (#s + 1)
	return s:sub(1, first - 1), s:sub(first, lastEnd - 1), s:sub(lastEnd)
end

local cache: { [string]: string } = {}
local cacheSize = 0

local translate: (string) -> string

local function fromTemplates(s: string): string?
	for _, t in templates do
		local caps = { s:match(t.pattern) }
		if #caps > 0 then
			return (
				t.value:gsub("{(%d)}", function(i)
					local cap = caps[tonumber(i) :: number]
					return if cap then translate(cap) else ""
				end)
			)
		end
	end
	return nil
end

local function bySeparator(s: string, sep: string): string?
	if not s:find(sep, 1, true) then
		return nil
	end
	local parts = string.split(s, sep)
	local changed = false
	for i, part in parts do
		local tr = translate(part)
		if tr ~= part then
			changed = true
			parts[i] = tr
		end
	end
	return if changed then table.concat(parts, sep) else nil
end

local function compute(s: string): string
	local direct = exact[s] or fromTemplates(s)
	if direct then
		return direct
	end
	local split = bySeparator(s, "\n") or bySeparator(s, " · ") or bySeparator(s, ", ")
	if split then
		return split
	end
	-- Sans l'emoji de tête, puis sans la fin, puis sans les deux.
	local pre, mid, post = core(s)
	if mid ~= s and mid ~= "" then
		if pre ~= "" then
			local tr = exact[mid .. post] or fromTemplates(mid .. post)
			if tr then
				return pre .. tr
			end
		end
		if post ~= "" then
			local tr = exact[pre .. mid] or fromTemplates(pre .. mid)
			if tr then
				return tr .. post
			end
		end
		local tr = exact[mid] or fromTemplates(mid)
		if tr then
			return pre .. tr .. post
		end
	end
	return s
end

-- Texte français → anglais (le texte reste tel quel s'il n'est pas connu).
translate = function(s: string): string
	if s == "" or not hasLetter(s) then
		return s
	end
	local hit = cache[s]
	if hit then
		return hit
	end
	local result = compute(s)
	if cacheSize > 4000 then
		table.clear(cache)
		cacheSize = 0
	end
	cache[s] = result
	cacheSize += 1
	return result
end

-- Texte riche : on ne traduit que ce qui est hors des balises.
function Lang.translate(s: string): string
	if not s:find("<[^>]*>") then
		return translate(s)
	end
	local out = {}
	local i = 1
	while true do
		local a, b = s:find("<[^>]*>", i)
		if not a then
			table.insert(out, translate(s:sub(i)))
			break
		end
		table.insert(out, translate(s:sub(i, a - 1)))
		table.insert(out, s:sub(a, b))
		i = b + 1
	end
	return table.concat(out)
end

-- Vrai si ce texte a une traduction connue (ou s'écrit pareil dans les deux langues).
function Lang.known(s: string): boolean
	return exact[s] ~= nil or Lang.translate(s) ~= s
end

----------------------------------------------------------------------
-- Langue courante (côté client)
----------------------------------------------------------------------
Lang.choice = "auto" -- "auto", "fr" ou "en" (Réglages)
Lang.localeId = "fr-fr"

function Lang.current(): string
	if Lang.choice == "fr" or Lang.choice == "en" then
		return Lang.choice
	end
	return if string.sub(string.lower(Lang.localeId), 1, 2) == "fr" then "fr" else "en"
end

-- Texte à afficher dans la langue courante.
function Lang.t(s: string): string
	return if Lang.current() == "en" then Lang.translate(s) else s
end

return Lang
