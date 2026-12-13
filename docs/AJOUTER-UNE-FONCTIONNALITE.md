# Carnet de procédures : ajouter une fonctionnalité

Ce carnet dit **tout ce qu'il faut faire** quand on ajoute quelque chose au jeu,
pour que rien ne soit oublié (touches, traduction, admin, tests, publication).
On le suit à chaque ajout, et on le complète dès qu'on découvre une étape oubliée.

## 1. Les trois principes

1. **Le contenu est fait de données.** Une arme, une capacité, une classe, un
   effet est une *fiche* dans `src/shared/Config.luau` (plus tard : modifiée
   depuis l'admin). Le code lit les fiches, il ne contient pas de chiffres en dur.
2. **Chaque fiche est décrite par un schéma** (`src/shared/Schema.luau`) : type
   de chaque champ, limites, unité, groupe. La plateforme admin construira ses
   formulaires à partir de ce schéma. **Un champ déclaré dans le schéma devient
   modifiable dans l'admin sans code de plus.** `tests/schema.test.luau` échoue si
   une fiche contient un champ non déclaré ou hors limites.
3. **Une seule liste par sujet.** Les actions du joueur sont dans le registre
   `src/shared/Controls.luau` ; l'onglet Réglages > Commandes et les libellés du
   HUD le lisent tout seuls. Les textes passent par `src/shared/Lang.luau`.

Et toujours : le **serveur décide** (dégâts, achats, sauvegarde), le client
affiche ; le jeu reste **privé** tant que BRU n'a pas donné son feu vert.

## 2. Checklist commune (« definition of done »)

À cocher pour **chaque** ajout, quel qu'il soit :

- [ ] Les réglages sont des données : fiche dans `Config`, aucun chiffre en dur.
- [ ] Chaque nouveau champ de fiche est déclaré dans `Schema.luau` (type, limites, unité, groupe).
- [ ] Si le joueur fait une nouvelle action : entrée dans `Controls.Actions` (voir 3.1).
- [ ] Tous les textes affichés sont en français dans le code **et** traduits dans `Lang.EN`
      (les textes avec un nombre ou un nom variable : modèle avec `{}`).
- [ ] Mobile : un bouton à l'écran si l'action en a besoin (`Hud.luau`, `buildTouchControls`).
- [ ] Le serveur vérifie tout ce que le client demande (portée, recharge, coût, cadence).
- [ ] Mesures : un événement `Analytics` si c'est utile pour équilibrer ou monétiser.
- [ ] Données sauvegardées : défaut dans `DataService.defaultData()` (les anciennes
      sauvegardes reçoivent les champs manquants via `migrate`) ; nettoyage côté serveur.
- [ ] Tests Lune ajoutés ou mis à jour, et tout passe (section 4).
- [ ] README : section concernée mise à jour (contrôles, contenu, réglages).
- [ ] Le `.rbxlx` de test est reconstruit et les **deux places** sont republiées (section 4),
      plus le lieu Atelier si `Schema` ou `Config` ont changé.
- [ ] Ce carnet est complété si une étape manquait.

## 3. Recettes par type d'ajout

### 3.1 Une nouvelle action du joueur (ex. lancer une grenade)

1. Ajouter une ligne dans `Controls.Actions` (`src/shared/Controls.luau`) :
   `Id`, `Name` (français), `Category` (Combat, Déplacement, Interface), touches
   clavier par défaut `Keys` (1 ou 2), bouton de manette `Gamepad`, `Hold = true`
   si l'action a besoin du relâchement. Choisir des touches libres :
   `tests/controls.test.luau` refuse les doublons et les touches réservées.
2. Brancher l'action dans `Input.init({...})` de `src/client/Main.client.luau`
   (`onPress(fn)` pour un simple appui).
3. Ajouter le `Name` dans `Lang.EN`.
4. Si un texte montre la touche (HUD, tutoriel) : utiliser `Input.label("MonAction")`,
   jamais une lettre écrite en dur (le joueur a pu la changer, ou jouer en AZERTY).
5. Bouton mobile dans `Hud.luau` si besoin.
6. Attention aux actions que Roblox gère déjà (déplacements, saut sur Espace/A) :
   les laisser à Roblox (`Controls.RobloxDefaults`). Roblox réécrit `Humanoid.Jump`
   à chaque image, donc un saut se déclenche avec `Humanoid:ChangeState(Jumping)`.
   Tester dans Studio que l'action marche **et** que sauter et courir marchent encore.

L'onglet **Réglages > Commandes** affiche alors l'action, avec ses touches
modifiables et sauvegardées, sans rien coder de plus.

### 3.2 Une nouvelle arme ou un objet lançable (ex. grenade)

1. Fiche dans `Config.Weapons` (`Kind` existant : `Auto`, `Charge`, `Burst`,
   `Projectile`, `Melee`). Un nouveau `Kind` s'ajoute aussi aux `Options` du schéma.
2. Nouveaux champs (ex. `BurnDuration`) : les déclarer dans `Schema.Types.Weapon`.
3. Logique serveur : `ProjectileService` / `CombatService` (validation, dégâts de zone).
   Trajectoire partagée : `src/shared/Projectile.luau`.
4. Visuels client : `Projectiles.luau`, `Effects.luau` (et le mode économie :
   `Effects.lowQuality` doit réduire les particules).
5. Modèle 3D : `src/shared/WeaponModels.luau` (une pièce par matériau, attribut
   `Objet` = `Arme_<Id>`, `Role` = `Bolt`, `Lens`, `Muzzle`), placement à l'écran
   dans `VIEW` de `Weapon.luau`. Un modèle importé (Meshy retravaillé dans Blender,
   une pièce par matériau) rangé dans `ReplicatedStorage.Assets.Armes.<Id>` remplace
   les pièces Roblox sans toucher au code. `tests/weapons.test.luau` vérifie
   matériaux et budget de pièces (45 max par arme).
   Recette Meshy (le site refuse les armes par texte : BRU génère lui-même sur
   meshy.ai, texture activée, low-poly) : découper le GLB par couleur de texture
   (une pièce par matériau), canon vers -Z, poignée à l'origine, en studs ;
   Studio > Importer (pivot à l'origine de la scène), retourner de 180° autour de
   Y (l'importateur inverse l'avant), attributs `Materiau`, `Muzzle`, `Sight`,
   `PivotOffset` de la pièce principale = poignée ; Sauvegarder dans un fichier
   `.rbxm` → `src/assets/Armes/<Id>.rbxm` (ReplicatedStorage.Assets via Rojo).
6. Équilibrage : vérifier le temps pour abattre au stand de tir (cible 0,6 à 0,9 s sur 150 PV).
7. Action du joueur pour l'utiliser : section 3.1.

### 3.3 Un effet de statut (ex. brûlure)

1. Fiche de données (ex. `Config.StatusEffects.Brulure` : `DamagePerSecond`,
   `Duration`, `TickInterval`, `Stacks`, couleur ou effet visuel).
2. Nouveau type dans `Schema.Types` (ex. `StatusEffect`, `Source = "StatusEffects"`)
   pour qu'il apparaisse dans l'admin ; les armes qui l'appliquent le référencent
   avec un champ `ref` (ex. `OnHitEffect`, `Ref = "StatusEffect"`).
3. Le serveur applique l'effet, le fait durer et inflige les dégâts ; le kill
   feed crédite celui qui l'a posé.
4. Le client affiche l'effet (particules, teinte de l'écran) en respectant le mode économie.
5. Textes (nom de l'effet, message) dans `Lang.EN`.

### 3.4 Une capacité ou une classe

- Capacité : fiche dans `Config.Abilities`, champs dans `Schema.Types.Ability`,
  effet serveur dans `AbilityService`, client dans `Ability.luau`, nom dans `Lang.EN`.
- Classe : fiche dans `Config.Classes` (références `Weapon`, `Melee`, `Ability`
  vérifiées par le schéma), tenue dans `CharacterService`, missions de classe
  (`Missions.luau`), noms et rôle dans `Lang.EN`, icône et miniatures si besoin
  (`art/blender`).

### 3.5 Un objet 3D (décor, arme, accessoire)

1. Le construire dans `src/server/Services/Props.luau` : un `Model` avec l'attribut
   `Objet`, **une pièce par matériau**, nommée comme son attribut `Materiau`
   (ex. caisse = côtés `Bois` + renforts `Metal`).
2. Le matériau doit exister dans `Schema.Materials` (sinon `tests/maps.test.luau` échoue).
3. L'admin posera une texture par couple (`Objet`, `Materiau`) : tous les
   renforts de toutes les caisses changent d'un coup.
4. Les petits détails ne bloquent ni les tirs ni les joueurs (`solid` à faux).
5. Une fiche dans `Config.Structures` au nom de l'attribut `Objet` (nom, carte,
   destructible, PV, retour, taille du modèle) : `tests/maps.test.luau` échoue
   sinon. Elle apparaît dans l'onglet Structures de l'Atelier ; nom traduit dans `Lang.EN`.
   Les dégâts passent par `StructureService` (tirs, explosions).
   Le butin (`LootTable`) est prévu mais pas encore construit.

### 3.6 Une carte

`MapBuilder.Maps` (fonction `build` qui renvoie zones, apparitions, chemin de la
Bétonnière), panneaux et noms dans `Lang.EN`, budget de pièces (`tests/maps.test.luau`),
test des trois modes, perf mobile (mode économie).

### 3.7 Un texte, un menu ou un réglage

- Texte : français dans le code, anglais dans `Lang.EN` ; `tests/lang.test.luau`
  repère les phrases oubliées.
- Réglage du joueur : valeur dans `Settings.values`, application dans
  `Settings.apply`, nettoyage serveur dans `MetaService` (`SaveSettings`), défaut
  dans `DataService`.

### 3.8 Un produit Robux ou un objet de boutique

Produit développeur créé dans le Creator Hub (prix choisi par BRU), ID dans
`Config.Products`, nom traduit dans le Creator Hub (Localisation > Produits) et
dans `Lang.EN`. Jamais de caisse aléatoire payante : la progression donne de la
variété, pas de la puissance.

## 4. Vérifier et publier

```sh
export PATH=$HOME/.cargo/bin:$PATH
stylua src tests && selene src
for t in tests/*.test.luau; do lune run $t; done
rojo build -o petaradeurs.rbxlx
```

Puis dans Studio, sur le fichier de la place en ligne :
1. tester (F8, bots : `workspace:SetAttribute("TestBots", mode)`) ;
2. **Publier** (place de départ), puis **Publier sous > Partie > Écrire par-dessus** ;
3. si l'Atelier a changé (ou `Schema`/`Config`) : republier aussi le lieu Atelier (section 5) ;
4. ne **jamais** rendre le jeu public sans le feu vert de BRU.

## 5. La plateforme admin : l'Atelier

Lieu privé « Atelier » du même univers (cahier des charges : Claude Doc
« Cahier des charges — Plateforme admin des Pétaradeurs »). Pièces :

- `src/shared/Content.luau` : surcharges posées **en place** sur les fiches de
  `Config` (les valeurs du code restent les valeurs par défaut), codage JSON des
  couleurs et vecteurs, nettoyage d'une banque abîmée, différences, TTK.
- `src/server/Services/ContentBank.luau` : banque de contenu (DataStore
  `Config.Atelier.StoreName`) : brouillon commun, versions publiées, retour
  arrière, rôles, journal d'audit en ajout seul.
- `src/server/Services/AtelierApi.luau` : chaque demande de l'interface, vérifiée
  côté serveur (rôle, schéma, 30 écritures par minute).
- `src/server/Services/AtelierService.luau` + `src/client/Atelier.client.luau` :
  serveur et interface du lieu Atelier (formulaires tirés de `Schema.Types`).
- `src/server/Services/ContentService.luau` (+ `client/Controllers/ContentSync.luau`) :
  dans les parties, applique la version publiée au démarrage puis entre deux
  manches (avis MessagingService, relecture de secours).

**Ce que ça change pour un ajout** : un champ déclaré dans `Schema.Types` devient
modifiable dans l'Atelier sans rien coder. Deux règles en plus :

- [ ] Le code relit la fiche au moment de s'en servir (`Config.Weapons[id].Damage`
      dans la fonction), jamais une copie du chiffre gardée au chargement du
      module : sinon le réglage publié ne s'applique pas.
- [ ] Un nouveau type de contenu (ex. `StatusEffect`) : son type dans
      `Schema.Types` suffit pour qu'il apparaisse dans l'Atelier ; l'ajouter à
      `TYPE_ORDER` dans `Atelier.client.luau` pour choisir sa place dans la liste.

L'Atelier est en **français seulement** (outil interne) : ses fichiers sont
exclus du balayage de `tests/lang.test.luau`. `tests/atelier.test.luau` vérifie la
banque, les rôles et le refus des demandes sans droit.

**Publier l'Atelier** : `rojo build atelier.project.json -o atelier.rbxlx` (même
code, avec l'attribut `Atelier` sur le Workspace), ouvrir dans Studio, puis
**Publier sous > Partie > lieu « Atelier »**. Dans Studio, tester avec F5 : la
banque vit en mémoire si les API ne sont pas ouvertes (bandeau orange).
Quand l'ID du lieu est connu, le noter dans `Config.Places.Atelier`.
