# Les Pétaradeurs (prototype Roblox)

Shooter par classes loufoque, 4 contre 4 avec bots, en Luau, synchronisé avec Rojo.
Cinq modes, deux cartes, progression sauvegardée, boutique et passe de combat,
groupes et matchmaking entre serveurs.
Ce dépôt contient le prototype décrit dans le design doc, et avance jalon par jalon
vers le jeu complet (voir la feuille de route). Aujourd'hui : une carte (Port-Frites en
greybox), **les six classes**, un mode (Prise de chantier), un tir travaillé, des bots
et un lobby minimal (la Place du Port). Tout est construit en code avec des blocs :
aucun asset externe.

## Les six classes

| Classe | PV | Arme | Capacité | Corps à corps |
|---|---|---|---|---|
| Bagarreur | 150 | Fusil à rivets (auto, chargeur de 30) | Ruade : bond de 8 m | Poêle |
| Pistonneur | 110 | Canon à piston (fusil à lunette : zoom, charge dans la lunette, culasse) | Perchoir : grappin vers un toit | Clé à molette |
| Gros Calibre | 260 | Mitrailleuse à manivelle (montée en cadence) | Bouclier-barrique 6 s | Poêle |
| Docteur Rustine | 125 | Lance-pansements (soigne les alliés, blesse les ennemis, chargeur de 8) | Pique-nique : zone de soin | Baguette |
| Boumboum | 175 | Lance-pétards (rebonds, explosion de 4 m, chargeur de 4) | Saut-fusée qui projette les ennemis | Clé à molette |
| Fouine | 100 | Pistolet à bouchons (rafales de 3, chargeur de 12) | Glissade + invisibilité 2 s | Baguette |

### Raretés des armes

Chaque arme principale existe en 5 raretés, qui sont ses 5 niveaux d'amélioration :
Commune, Peu commune, Rare, Épique, Légendaire (`Config.WeaponRarities`). Chaque
rareté a son modèle 3D (Meshy, retravaillé dans Blender, rangé dans
`ReplicatedStorage.Assets.Armes.<Arme>.<Rareté>`) et son flash au tir ; la
Légendaire a aussi une traçante colorée. Le niveau de chaque arme est sauvegardé
(`weaponLevels`, 1 par défaut) ; l'amélioration elle-même (plans et Pièces) reste à faire.
Les pièces mobiles sont animées par le client (`Animation` de chaque arme) : barillet
du lance-pétards, canons et manivelle de la mitrailleuse, tambour de pansements,
piston, bouchons, chargeur qui tombe au rechargement.

## Lancer le jeu dans Roblox Studio

### Option rapide : ouvrir un fichier de place

1. Installe les outils : `rokit install` (ou installe Rojo 7.7 à la main).
2. Dans ce dossier : `rojo build -o petaradeurs.rbxlx`
3. Ouvre `petaradeurs.rbxlx` dans Roblox Studio et clique sur **Play**.

### Option développement : synchro en direct avec Rojo

1. `rokit install`, puis installe le plugin Rojo dans Studio (`rojo plugin install`).
2. Dans ce dossier : `rojo serve`
3. Dans Studio, crée une place vide (Baseplate), ouvre le plugin Rojo et clique **Connect**.
   Le code se met à jour à chaque sauvegarde de fichier.
4. Clique sur **Play**. La Baseplate et son SpawnLocation sont supprimés au démarrage.

Réglage conseillé dans **Game Settings > Avatar** : type d'avatar **R15**.

Pour tester à plusieurs : onglet **Test > Clients and Servers**, 2 joueurs ou plus.

> **Ajouter une fonctionnalité ?** Suivre le carnet de procédures
> [docs/AJOUTER-UNE-FONCTIONNALITE.md](docs/AJOUTER-UNE-FONCTIONNALITE.md) (touches,
> traduction, schéma pour l'admin, tests, publication).

## Contrôles

Touches par défaut ci-dessous. Chaque joueur peut les changer dans
**Menu > Réglages > Commandes** (deux touches clavier et un bouton de manette par
action, sauvegardés dans son profil). Elles viennent toutes du registre
`src/shared/Controls.luau`. À la manette : RT tirer, LB capacité, RB corps à corps,
A sauter, B glissade, L3 sprint, X JOUER, Y menu, croix haut classes, gauche
messages rapides, droite ping.

| Action | PC | Mobile |
|---|---|---|
| Viser / tirer | Souris, clic gauche | Glisser à droite, bouton TIR |
| Canon à piston | Clic droit maintenu : lunette (la charge monte, le balancement baisse), clic gauche : tir. Sans lunette, la balle part de travers | Bouton Visée (bascule), puis TIR |
| Sprint | Maj | Automatique après 0,5 s de course vers l'avant |
| Saut / double saut | Espace, deux fois | Bouton saut, deux fois |
| Glissade, puis Saut pour un saut glissé (Bagarreur seulement) | C ou Ctrl | Bouton Glisse |
| Capacité | E ou Q | Bouton Capa |
| Corps à corps (poêle, clé à molette) | F ou V | Bouton Coup |
| Tyrolienne | Passer près de la poignée jaune, Saut pour lâcher | Pareil |
| FPS, ping, mémoire | F3 | Bouton FPS |
| Classe | 1 à 6 | Bouton Classe |
| JOUER | Entrée, ou entrer dans le cercle jaune | Bouton JOUER, ou le cercle |
| Choix de classe (libère la souris) | M | Bouton Classe |
| Casier, Armurerie, Boutique, Missions, Passe, Groupe | B, ou bouton 🎒 Menu du bandeau | Bouton 🎒 Menu |
| Messages rapides à l'équipe | T, puis 1 à 6 | Bouton 💬 du bandeau |
| Ping sur la carte (« ! » pour l'équipe) | G | — |

## Déroulé d'une session

1. On apparaît sur la **Place du Port** : stand de tir avec mannequins, plongeoir, trampolines.
2. On entre dans le cercle **JOUER** (ou Entrée) : partie dans 10 s.
3. Les joueurs prêts sont répartis entre la Fanfare Rouge et la Compagnie Bleue,
   les bots complètent à 4 contre 4. Un joueur qui appuie sur JOUER pendant une
   partie la rejoint en cours, à la place d'un bot.
4. **Prise de chantier** : 3 zones (A manège, B grande roue tombée, C chamboule-tout).
   1 point toutes les 2 s par zone tenue, 300 points ou 8 minutes.
5. Fin de manche : podium, titres rigolos, **XP et Pièces gagnées**, puis **Rejouer** (par défaut, nouvelle
   partie 5 s plus tard) ou **Retour au lobby**.

## Progression et sauvegarde

- **Niveau de joueur** (1 à 100, puis prestige) et **niveau de classe** (1 à 20).
  La progression débloque de la variété, jamais de la puissance : PV et dégâts
  ne dépendent pas du niveau.
- Classes de départ : Bagarreur et Pistonneur. Docteur Rustine au niveau 3,
  Boumboum au 5, Fouine au 8, Gros Calibre au 10 (`Config.Classes.*.UnlockLevel`).
- XP : kill, capture, soins (par tranche de 100 PV), titre de fin de manche,
  manche terminée, victoire, première victoire du jour. L'objectif rapporte
  autant que les kills. Pièces : manche terminée, victoire, kills (plafonnés),
  passage de niveau. Toutes les valeurs sont dans `Config.Progression`.
- Bandeau en haut à gauche : niveau, barre d'XP, Pièces et Sardines d'or.
- **Sauvegarde** dans un DataStore (`Config.Data`), avec verrou de session
  (un seul serveur écrit les données d'un joueur), essais multiples,
  sauvegarde automatique toutes les 2 min, à la sortie et à l'arrêt du serveur.

**Pour que la sauvegarde marche dans Studio**, il faut publier le jeu
(File > Publish to Roblox) puis activer Game Settings > Security >
*Enable Studio Access to API Services*. Sans ça, le jeu tourne avec des données
en mémoire et l'affiche au joueur : rien n'est perdu côté code, mais rien n'est gardé.

## Méta et monétisation (jalon M4)

Le menu à onglets s'ouvre avec **B** ou le bouton **🎒 Menu** du bandeau.

- **Casier** : chapeaux, équipés classe par classe (les peintures d'arme se
  choisissent désormais à l'Armurerie, comme coloris). Un chapeau
  remplace le couvre-chef de la classe ; le corps garde sa silhouette pour qu'on
  reconnaisse la classe de loin. 22 chapeaux et 17 peintures (`src/shared/Catalog.luau`).
  Présentoir : en haut le chapeau et la peinture portés, en dessous les tuiles des
  objets (vrai modèle 3D, rareté, cadenas), à droite la fiche de l'objet choisi
  (modèle qui tourne et se fait pivoter au doigt, phrase, provenance, Équiper).
- **Coloris d'arme (Armurerie)** : sous les skins, la grille des peintures ; un clic
  sur un coloris possédé l'équipe aussitôt sur l'arme de la classe. Il habille la
  pièce « Peinture » des blocs (skin Cubique) et, sur un modèle importé, les pièces
  listées dans `Config.WeaponPaints` (AR15 : crosse, poignée, garde-main, boîtier).
  Les modèles Meshy IA gardent leurs couleurs. Le Fusil du Bagarreur a deux skins,
  AR15 (`DefaultSkin`) et Cubique (`NoMeshy`).
- **Armurerie** : pour chaque classe, son arme puis le **skin** de l'arme (allure du
  modèle 3D, aucun effet sur le tir) : **Cubique** (blocs Roblox), **Meshy IA**
  (modèles Meshy par rareté, par défaut) et **AR15** (réservé au fusil à rivets du
  Bagarreur). Skins gratuits pour l'instant, sauvegardés par arme (`weaponSkins`).
  Un skin est une fiche de `Config.WeaponSkins` ; un skin « Modele » se range dans
  `ReplicatedStorage.Assets.Armes.<Arme>.<Model>` et reste « bientôt » tant que ce
  modèle n'est pas importé.
- **Arsenal (Armurerie)** : l'arme de chaque classe monte de Commune à Légendaire
  (5 niveaux). Passer au niveau suivant coûte 3 plans du niveau actuel et des Pièces
  (400, 1 200, 3 000, 7 000). Les plans s'achètent un par un en Sardines d'or (40, 80,
  160, 300 : achat direct, rien d'aléatoire) ou se gagnent (10 % de chance à chaque
  victoire ; plus tard arbres de récompenses et coffres). Chaque niveau change
  l'apparence de l'arme et ajoute des dégâts, plafonnés à +16 % en Légendaire
  (`DamageBonus` de `Config.WeaponRarities`, réglable dans l'Atelier ; `Config.Arsenal`).
- **Arbres de récompenses** (onglet Missions) : un arbre du compte (Pièces tous les 2
  niveaux, un plan tous les 5, Sardines tous les 25 ; repart au prestige) et un arbre
  par classe (niveaux 2 à 20, 7 plans en tout). Les récompenses arrivent toutes seules,
  rattrapage compris (`Config.RewardTrees`, `ArbreService`). Coffres dans les arbres :
  un Coffre tous les 10 niveaux de compte (Coffre aux trésors aux niveaux 50 et 100) ;
  par classe, Coffre aux niveaux 5 et 15, Coffre aux trésors au 10, Trésor royal au 20.
- **Équité** : les équipes sont équilibrées en nombre puis en puissance d'arsenal
  (`MatchPlanner.splitTeams`, `power` = bonus de dégâts des armes). Le mode
  **Armes égales** (`Modes.List.ArmesEgales`, `EqualWeapons`) supprime le bonus d'Arsenal.
- **Coffres** (boutique) : Petit coffre, Coffre, Coffre aux trésors, Trésor royal
  (2 à 5 tirages : Pièces, XP de passe, plans, cosmétiques, Sardines). Une victoire
  rapporte un coffre (50 / 25 / 5 / 0,1 %) ; les trois derniers s'achètent aussi en
  Sardines (100, 250, 600). La fenêtre du coffre affiche toutes les chances avant
  l'achat ; achat refusé aux comptes restreints (`Config.Chests`, `ChestService`).
  **Phase d'essai (18 déc., BRU)** : les 4 coffres sont gratuits dans la section
  **🎁 Coffres** de la boutique (l'autre section : ✨ Cosmétiques) et donnent 1, 10, 100
  et 1 000 Pièces. Ils vont dans l'onglet **📦 Inventaire** du menu, d'où on les ouvre
  avec une animation façon Clash Royale (`ChestOpening.luau` : chute, tremblement,
  couvercle qui saute, rayons et étincelles de la couleur de rareté, bandeau ÉPIQUE /
  LÉGENDAIRE, écran qui tremble, pièce qui sort, carte du gain).
  Modèles : `src/shared/ChestModels.luau` (style de plus en plus riche du Petit coffre au
  Trésor royal). Images 2D rendues depuis ces modèles : `art/coffres/` (refaire avec
  `lune run tools/export_coffres.luau > c.json` puis `python3 tools/coffres_images.py c.json art/coffres`).
  Une fois importées dans Roblox, leur ID va dans `Config.Chests.Types.<Coffre>.Image`
  (sinon la boutique et l'Inventaire montrent l'aperçu 3D).
- **Boutique** : 6 objets du jour (les mêmes pour tous, changent à minuit UTC),
  la **Vedette de la semaine** à -20 % (change le lundi), et les packs de
  **Sardines d'or** (produits développeur, doublés au premier achat de chaque pack).
  Offres en dessous des packs :
  - **Trousse de l'apprenti** (99 R$, une fois par compte) : 400 Sardines, la
    Casquette du contremaître (exclusive) et 3 cafés ;
  - **Café du contremaître** : XP x2 pendant 30 min (49 R$, ou 100 Sardines) ; les
    cafés en réserve se boivent quand on veut, le temps s'additionne (`Config.Boosts`) ;
  - **Carte du Port VIP** (passe de jeu, 399 R$) : +10 % de Pièces en fin de partie,
    à vie (`Config.GamePasses`) ;
  - **Club du Port** (abonnement Roblox, 299 R$ par mois) : 40 Sardines d'or chaque
    jour de connexion et +10 % d'XP en fin de partie tant qu'il est actif
    (`Config.Subscriptions`).
  **Cadeaux** (`Config.Gifts`) : le bouton « 🎁 Offrir » de la fiche ouvre la liste
  des joueurs du serveur ; on leur offre l'objet montré (en Sardines d'or seulement,
  5 cadeaux par jour) ou un pack « cadeau » de Sardines payé en Robux (si l'ami
  part avant la fin de l'achat, le pack revient à l'acheteur).
  **Statistiques** (Creator Dashboard > Analytics) : entonnoir « Boutique »
  (ouverte, fenêtre d'achat, achat) et événements `AchatRobux`, `AchatAnnule`,
  `CadeauObjet`, `AbonnementActif`, `ClubSardinesDuJour`.
  La fiche de gauche montre l'objet choisi en 3D avec ses prix ; la liste du jour
  à droite permet d'acheter directement.
- **Missions** : 3 du jour, 3 de la semaine, une par classe (XP de classe),
  et la récompense de connexion sur 7 jours. Elles se valident toutes seules.
- **Passe** : 50 paliers, piste gratuite et piste premium (800 Sardines d'or).
  L'XP de partie et des missions fait monter le passe. Les récompenses des
  paliers atteints arrivent toutes seules, y compris en rattrapage à l'achat du premium.

Prix, remises, récompenses : `Config.Economy`. Saison : `Config.Season`
(**à caler sur la date de sortie** : la date actuelle est une date de test).

**Mettre en vente les packs de Sardines d'or** : dans le Creator Dashboard,
Monetization > Developer Products, créer les produits, fixer les prix en Robux,
puis copier leurs ID dans `Config.Products` (`ProductId`). Les 4 packs existent ;
la Trousse (99 R$) et le Café (49 R$) sont encore à créer. La Carte du Port se crée
dans Monetization > Passes, son ID va dans `Config.GamePasses` (`GamePassId`).
Les packs « cadeau » (`Cadeau550` 250 R$, `Cadeau1200` 500 R$) sont des produits
développeur à part. Le Club du Port se crée dans Monetization > Subscriptions
(paiement en Robux, 299 R$) ; son ID « EXP-… » va dans `Config.Subscriptions`
(`SubscriptionId`, vide = « Bientôt »).
Tant qu'un ID vaut 0, le bouton affiche « Bientôt ». Le serveur crédite chaque reçu une seule fois et
ne confirme l'achat à Roblox qu'après la sauvegarde.

## Groupes et matchmaking (jalon M5)

- **Groupes** (onglet 👥 Groupe du menu) : le chef invite les joueurs du serveur,
  jusqu'à 4 (6 avec le futur 6 contre 6). Un groupe joue toujours dans la même
  équipe et seul le chef lance la partie.
- **Trois rôles de serveur** (`src/shared/Places.luau`) :
  - `single` : tout sur un serveur, comme le prototype. C'est le cas **dans Studio**
    et tant que `Config.Places` vaut 0 ;
  - `lobby` : la Place du Port. JOUER met le groupe dans une file partagée par tous
    les serveurs (MemoryStoreService) ; un serveur élu forme les parties et les
    joueurs sont téléportés vers un serveur réservé ;
  - `match` : serveur réservé qui enchaîne les parties. **Rejouer** reste sur place,
    **Retour au lobby** téléporte à la Place du Port. Une partie en cours annonce ses
    places libres et la file la remplit en remplaçant des bots.
- **Parties privées** : le chef crée une partie, un code de 6 lettres s'affiche,
  les amis le tapent dans l'onglet Groupe. Les bots complètent les équipes.

**Activer le matchmaking (à faire une fois)** : dans le Creator Dashboard, ouvrir
l'expérience, ajouter une deuxième place « Partie » et y publier le même fichier
(le code reconnaît son rôle tout seul). Copier les deux PlaceId dans `Config.Places`
(`Lobby` = place de départ, `Match` = la nouvelle place), republier les deux places.
Le matchmaking ne se teste qu'en ligne, pas dans Studio.

## Modes et cartes (jalon M6)

Le chef du groupe choisit le mode avec le bouton **🎮 Mode** du lobby (le dernier
choix est gardé). Une file d'attente par mode.

| Mode | Règles |
|---|---|
| Prise de chantier | 3 zones à tenir, 300 points ou 8 min |
| La Bétonnière | 2 manches de 5 min : escorter puis bloquer. Avance avec les attaquants, bloquée par un défenseur, recule seule sans repasser un point de passage. Gagne l'équipe allée le plus loin (ou la plus rapide) |
| Mêlée générale | Chacun pour soi, 8 joueurs, premier à 20 éliminations, 6 min. Le podium compte comme une victoire |
| Mode du week-end | Du vendredi au dimanche (UTC) : Prise de chantier avec une règle absurde qui change chaque semaine (Tout le monde en Boumboum, Gravité de la lune, Une balle un kill) |
| Entraînement | Le groupe contre des bots, XP et Pièces divisées par deux |

Réglages : `Config.Payload`, `src/shared/Modes.luau`.

**Cartes en rotation** (une partie sur chacune) : **Port-Frites** (port de pêche
en fête foraine) et **La Saucisserie** (usine : tapis roulants au nord, salle des
machines au centre avec la grande poêle, passerelles au sud). Même gabarit pour
garder les repères. Ajouter une carte : une fonction dans `MapBuilder.luau` qui
renvoie `Spawns`, `Zones` et `PayloadPath`, puis une ligne dans `MapBuilder.Maps`.

## Accueil des nouveaux joueurs et réglages (jalon M7)

- **Tutoriel du contremaître** (`OnboardingService`, `client/Controllers/Tutorial`) : à la première connexion, le contremaître de la Place du Port fait faire trois gestes (courir et sauter, tirer sur trois mannequins, entrer dans le cercle JOUER), avec une bulle et une flèche. Bouton « Passer » à tout moment.
- **Première partie** : mode caché `Premiere` (4 min, Prise de chantier) contre des bots faciles (`BotService.skill = 0.45`). À la fin : niveau 2 garanti et le *Casque d'apprenti* offert, puis retour au port.
- **Onglets qui s'allument** : Casier et Armurerie après 1 partie, Missions après 2, Boutique après 3, Passe après 4 (`Config.Onboarding.TabUnlocks`). Un joueur qui possède des Sardines d'or a tout de suite accès à tout.
- **Onglet Réglages** : sensibilité de la souris, volume des effets, mode économie (moins de confettis, sans ombres ni contours), mode daltonien (la Fanfare Rouge en orange). Gardés dans la sauvegarde.
- **Statistiques Roblox** (`Analytics`) : entonnoir du tutoriel (Creator Dashboard > Analytics > Onboarding), entrées et sorties de Pièces et de Sardines (Economy), fins de partie (`FinDePartie` : mode, classe, victoire). Rien n'est envoyé depuis Studio.
- **Anti-AFK** : 60 s sans bouger ni tirer en partie (temps mort exclu), avertissement à 45 s, puis retour au port sans récompense et un bot prend la place (`Config.Match.AfkTimeout`).
- **Social** (`SocialService`, `client/Controllers/Social`) : messages rapides prédéfinis dans la discussion Roblox, ping sur la carte, signalement d'un joueur (onglet Groupe, bouton ⚑, gardé dans le DataStore `Reports_v1`), blocage par la fenêtre Roblox (bouton 🚫), +10 % d'XP en fin de partie quand un ami Roblox joue sur le serveur (`Config.Social`).
- **Partie de test entre bots** (Studio, bouton Exécuter / F8) : dans la barre de commande, `workspace:SetAttribute("TestDuration", 75) workspace:SetAttribute("TestBots", "Chantier")` (ou `Melee`, `Betonniere`, `WeekEnd`, `Premiere`). Le résumé s'affiche dans la Sortie.
- **Traduction** : le texte source est en français. Pour les autres langues, activer la traduction automatique dans le Creator Dashboard (Localization) : à faire une fois le jeu publié.

## Organisation du code

```
default.project.json        Projet Rojo (et réglages StarterPlayer, Players, Lighting)
src/shared/                 ReplicatedStorage.Shared
  Config.luau               TOUTES les valeurs de jeu (TTK, vitesses, règles, bots)
  WeaponMath.luau           Dégâts, chute de dégâts, dispersion, règles d'équipe
  Projectile.luau           Physique partagée des projectiles (rebonds, mèche)
  Progression.luau          Courbes de niveau et règles de déblocage
  Catalog.luau              Cosmétiques, prix, boutique du jour et Vedette
  Season.luau, Missions.luau Passe de combat, missions, connexion 7 jours
  Clock.luau                Jours, semaines et saison en temps UTC
  Places.luau               Rôle du serveur (single, lobby, match)
  MatchPlanner.luau         Formation des parties et des équipes (fonction pure)
  Modes.luau                Modes de jeu et règles du week-end
  Net.luau                  RemoteEvents et dossier GameState
  Signal.luau, Sound.luau   Utilitaires
src/server/                 ServerScriptService.Server
  Main.server.luau          Point d'entrée
  Services/Combatants       Registre des combattants, historique de positions, dégâts
  Services/CombatService    Validation serveur des tirs, tirs des bots, capacités
  Services/ProjectileService Pansements et pétards simulés par le serveur, explosions
  Services/AbilityService   Bouclier, pique-nique, saut-fusée, invisibilité
  Services/CharacterService Apparition, silhouettes de classe, ragdolls
  Services/CaptureMode      Zones, capture, score
  Services/PayloadMode      La Bétonnière (chemin, poussée, manches)
  Services/GameService      Lobby, compte à rebours, partie, fin de manche
  Services/BotService       Bots basiques (pathfinding, visée imparfaite)
  Services/MapBuilder       Cartes Port-Frites et La Saucisserie, lobby, construits en blocs
  Services/DataService      Sauvegarde DataStore avec verrou de session
  Services/ProgressionService XP, niveaux, Pièces, récompenses de fin de manche
  Services/Economy          Remise des récompenses et paliers du passe
  Services/MissionService   Missions et connexion 7 jours
  Services/ShopService      Boutique, Casier, passe premium, achats Robux
  Services/MetaService      Profil envoyé au client, demandes du menu
  Services/PartyService     Groupes d'amis
  Services/Matchmaking      File partagée, téléportation, remplissage, parties privées
src/client/                 StarterPlayerScripts.Client
  Main.client.luau          Entrées et branchements
  Controllers/Weapon        Viewmodel, tir, recul, dispersion, traçantes
  Controllers/Movement      Branche la bibliothèque Mouvement : sprint, sauts, glissade, caméra, tyrolienne
  Controllers/Ability       Capacités des six classes (partie client)
  Controllers/Projectiles   Affichage et prédiction des projectiles
  Controllers/Hud           Interface complète (et boutons tactiles)
  Controllers/Menu          Menu à onglets : Casier, Armurerie, Boutique, Missions, Passe, Groupe
  Controllers/ItemPreview   Aperçu 3D des chapeaux et peintures (ViewportFrame)
  Controllers/Effects       Confettis, impacts, chiffres de dégâts (avec pool)
src/character/Health        Désactive la régénération automatique de Roblox
```

**Principe réseau** : le client affiche tout de suite (impact, son, recul,
marqueur), le serveur décide. Il vérifie la cadence (seau de jetons), l'origine
du tir, la portée, la ligne de vue et la position passée de la cible (historique
de 1 s, tolérance de 250 ms), puis retire les PV et confirme au tireur.

## Moments forts et écran de fin

- **À chaque élimination** : « +10 XP » sous le viseur. Annonces et XP en bonus
  (`Config.Highlights`, `Config.Progression.Xp`) : double, triple, quadruple
  élimination (moins de 4 s entre deux), séries de 3, 5, 8 et 12 sans mourir,
  revanche sur celui qui vient de nous éliminer, série stoppée.
- **Écran de fin** : podium 3D avec les personnages de l'équipe gagnante (ou du
  trio de tête en Mêlée générale) et leur équipement, puis les barres de niveau et
  du passe qui se remplissent. « Rejouer » reste choisi par défaut.
- **Attente avant les bots** : 20 s (`Config.Matchmaking.MinWait`).
- **Casier, quatre emplacements par classe** : chapeau, peinture d'arme, effet
  d'élimination (vu par tous quand on élimine quelqu'un : bulles, confettis, étoiles,
  pluie de sardines, frites, feu d'artifice) et traînée (ruban qui suit le personnage).
  Boutique du jour : 6 objets.

## Outils de playtest

- **Profils de test dans Studio** (`Config.Debug.StudioProfile`, ou l'attribut texte
  « ProfilTest » de Workspace qui le remplace sans toucher au code) :
  - `Complet` : niveau max avec tout débloqué : les classes (au niveau de
    classe max), tous les cosmétiques, le passe premium complet, 100 000 Pièces et
    100 000 Sardines d'or (`StudioCoins`, `StudioSardines`), 5 cafés, tutoriel passé et
    onglets ouverts. On part au prestige `StudioPrestige` (1 par défaut), et la première
    partie finie fait passer un prestige de plus. Gardé en mémoire : la sauvegarde en
    ligne n'est ni lue ni modifiée ;
  - `Nouveau` (par défaut) : un vrai nouveau joueur (niveau 1, 0 Pièce, tutoriel, onglets qui
    s'allument), dans une sauvegarde à part (clé `u_<id>_studio_nouveau`) gardée d'une
    session à l'autre : on suit sa progression et son pouvoir d'achat sur plusieurs
    sessions. Il faut l'accès aux API dans Studio (Paramètres du jeu > Sécurité) ;
  - `NouveauZero` : efface cette sauvegarde à part et repart de zéro (remettre ensuite
    `Nouveau`, sinon chaque lancement repart de zéro) ;
  - `Reel` : sa vraie sauvegarde.
  **F5** ouvre un petit menu admin (Studio seulement) pour basculer en jeu entre
  Nouveau joueur et Tout débloqué, ou remettre Nouveau à zéro ; le choix est retenu.
  Sans effet sur les vrais serveurs. Les achats Robux dans Studio sont des achats de test
  (gratuits) : on peut essayer packs et Trousse sans payer.

- **Voir une rareté** : dans Studio, `workspace:SetAttribute("TestRarete", "Legendaire")`
  dans la barre de commande (côté serveur), puis réapparaître : joueurs et bots portent
  cette version. Remettre `nil` pour revenir au niveau sauvegardé.
- **Mesure du TTK** : au stand de tir, abattre un mannequin affiche le temps écoulé
  depuis le premier coup (cible du design doc : 0,6 à 0,9 s avec le Fusil à rivets).
- **F3** (ou bouton FPS sur mobile) : images par seconde, ping et mémoire.
  Le chiffre passe en rouge sous 30 FPS.
- La console serveur signale les vitesses de déplacement impossibles.

## Régler le jeu

Tout se passe dans `src/shared/Config.luau`. Exemples :

- `Weapons.Rivets.Damage` et `FireRate` : TTK du Bagarreur (20 x 10/s = 0,7 s sur 150 PV).
- `Weapons.*.RecoilPitch`, `RecoilReturnTime`, `ViewmodelKick` : sensation de tir.
- `Movement` : vitesses, accélération, friction, sauts tolérants, glissade et saut glissé,
  effets de caméra (physique : `bibliotheques/Mouvement`, réutilisable dans d'autres jeux).
- `Classes.*.Slide` : la classe a-t-elle la glissade (le Bagarreur seulement).
- `Match.TeamSize`, `ScoreToWin`, `Duration` : format de partie.
- `Bots.Accuracy`, `ReactionTime` : difficulté des bots.

Les distances du design doc en mètres sont converties à 3 studs par mètre.

## Qualité du code

```
stylua src        # formatage
selene src        # lint (std minimale roblox_min.yml incluse)
rojo build -o petaradeurs.rbxlx
lune run tests/shared.test.luau    # règles partagées (boutique, passe, missions, horloge)
lune run tests/economy.test.luau   # économie côté serveur avec de faux services Roblox
lune run tests/matchmaking.test.luau  # formation des parties et des équipes
lune run tests/party.test.luau     # groupes
lune run tests/payload.test.luau   # logique de la Bétonnière
lune run tests/maps.test.luau      # construit les cartes et le lobby (sans Studio)
```

Les tests tournent hors de Studio avec [Lune](https://github.com/lune-org/lune)
(`rokit install`). Ils vérifient par exemple qu'un achat Robux n'est jamais crédité
deux fois, même quand la sauvegarde échoue.

## Limites connues du prototype

- Code testé par build Rojo, StyLua, Selene et les tests Lune (logique et économie),
  et relu, mais **pas encore lancé dans Studio** : le premier playtest servira à
  corriger les réglages, l'interface et les bugs.
- Les chapeaux sont en blocs : ils seront remplacés par des modèles à la passe artistique.
- Sons : sons intégrés au client Roblox en attendant les nôtres (`Config.Sounds`).
- Pas encore : contrôle en l'air à 70 %, tir automatique optionnel sur mobile,
  mode strict de Luau. Les bots ne prennent ni la
  tyrolienne ni le corps à corps.
- Les bots n'ont qu'une animation de course et une de repos.

## Traduction FR/EN (M8)

- Le jeu est écrit en français ; `src/shared/Lang.luau` contient la table français → anglais
  (textes exacts et modèles avec trous `{}`, ex. « Faire {} éliminations en {} »).
- Le contrôleur client `Translator` traduit à la volée chaque texte affiché (interface et
  panneaux de la carte) pour les joueurs dont le compte Roblox n'est pas en français.
  Réglages > Langue : Auto, Français ou English (gardé dans la sauvegarde).
- Nouveau texte affiché : ajouter sa ligne dans `Lang.EN`. `tests/lang.test.luau` balaie
  le code et échoue si une phrase affichée n'a pas de traduction.

## Contenu M8

- **3e carte « La Fête Foraine »** (`MapBuilder.buildFoire`) : chapiteau (zone A), autos
  tamponneuses (zone B), train fantôme (zone C), montagnes russes au nord, allée des stands
  au sud. Même gabarit que les deux autres cartes, en rotation avec elles.
- **Objets découpés par matériau** (`server/Services/Props.luau`) : chaque objet est un Model
  (attribut `Objet`, ex. `Caisse`) dont chaque pièce porte l'attribut `Materiau` (`Bois`,
  `Metal`, `Toile`, `Caoutchouc`, `Verre`…). La plateforme admin posera une texture par couple
  (Objet, Materiau) : « Caisse / Metal » habille tous les renforts de toutes les caisses.
- **Mode économie automatique** : si l'appareil tourne sous 35 FPS après l'arrivée en jeu
  (`Config.Performance`), le mode économie s'active et le joueur est prévenu.

## Sol des cartes

Le sol n'est plus une couleur unie : `Services/Sol.luau` habille chaque carte d'après sa
fiche `Config.Sols` (décrite par `Schema.Types.Ground`, donc réglable dans l'admin) :
matière Roblox (sable, béton, herbe), grandes taches de teinte, chemins pavés ou allées
peintes, piste usée de la Bétonnière avec ornières, détails plats (flaques, huile,
plaques d'égout, fissures, confettis, herbes folles, traces de dérapage) et déchets à
thème (barquettes de frites et arêtes au port, saucisses tombées et palettes à l'usine,
pop-corn et tickets à la foire), souvent poussés contre les murs. Rien ne bloque les
joueurs ni les tirs ; chaque élément est un `Objet` découpé par `Materiau`. En mode
économie, les déchets sont retirés sur le client.

## Commandes et données pour l'admin (M8)

- `src/shared/Controls.luau` : registre unique des actions du joueur (touches
  clavier, manette). `src/client/Controllers/Input.luau` les branche
  (ContextActionService au-dessus des contrôles Roblox), et l'onglet
  Réglages > Commandes les affiche et les fait changer (échange automatique si la
  touche est déjà prise, Retour arrière pour effacer, « Tout réinitialiser »).
  Le serveur ne garde que les changements valides (`Controls.sanitize`).
- `src/shared/Schema.luau` : description de chaque champ des fiches d'armes, de
  capacités et de classes (type, limites, unité, groupe) et liste des matériaux
  des objets 3D. La future plateforme admin en tirera ses formulaires ;
  `tests/schema.test.luau` vérifie que chaque champ de `Config` y est déclaré.

## L'Atelier : plateforme admin (A0-A1)

- Lieu privé « Atelier » du même univers, construit par `rojo build atelier.project.json`
  (même code ; le Workspace porte l'attribut `Atelier`, ou `Config.Places.Atelier`).
  Tout compte sans rôle est expulsé à l'arrivée.
- Interface : liste des fiches (armes, capacités, classes), formulaire tiré de
  `Schema.Types` (groupes, unités, limites, valeur du code, ↺ pour y revenir), calcul du
  temps pour abattre, changements en attente. Boutons Publier, Versions (écarts, retour
  arrière), Journal, Rôles.
- Banque de contenu (DataStore `Contenu_v1`) : brouillon commun enregistré champ par champ
  (conflit signalé si deux admins changent le même champ), publication numérotée avec
  message obligatoire et alertes d'équilibrage (+/- 50 %, TTK sous 0,4 s sur 150 PV),
  200 versions gardées, « Revenir à vN » publie une nouvelle version identique.
- Rôles : Propriétaire (créateur de l'expérience et `Config.Atelier.Owners`, en dur),
  Concepteur, Artiste, Modérateur, Testeur. Journal d'audit en ajout seul.
- Parties : `ContentService` applique la version publiée au démarrage, puis la suivante
  entre deux manches (avis MessagingService, relecture toutes les 10 min). Banque
  injoignable ou abîmée : valeurs du code. Les clients reçoivent les mêmes réglages.
- **Structures** (`Config.Structures`, onglet Structures de l'Atelier) : une fiche par objet du
  décor (nom, carte, destructible, PV 100 par défaut, retour après destruction, taille du modèle
  3D, table de butin à venir). `StructureService` : les tirs et les explosions abîment les objets
  destructibles ; à 0 PV ils disparaissent puis reviennent après `RespawnTime` secondes.

## Caméra du lobby

Au lobby, caméra à la 3e personne et pas d'arme, pour voir sa tenue (chapeau,
traînée, peinture). En passant la ligne jaune du **stand de tir** (zone invisible
`ZoneStandTir` posée par `MapBuilder`), la caméra glisse jusqu'à la tête : 1re
personne et arme en main ; elle ressort en glissant à la sortie. En partie :
1re personne bloquée. Réglages : `Config.LobbyCamera`. Les impacts sur un ennemi
sont un petit nuage discret : l'effet d'élimination du Casier reste la vedette.
