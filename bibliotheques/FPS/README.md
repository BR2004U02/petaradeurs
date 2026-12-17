# Bibliothèque FPS (système FPS)

Le combat à la première personne, écrit pour être **réglé à part, dans son propre lieu
d'essai, puis intégré au jeu**. Elle ne dépend de rien dans Les Pétaradeurs (ni `Config`,
ni services du jeu) : elle peut servir à un autre jeu.

| Fichier | Rôle | Dépendances |
| --- | --- | --- |
| `Vue.luau` | Arme à la première personne sur un gabarit animé (bras, articulations et animations repris du modèle « FPS System » de Roblox), avec l'avant-bras et la main de l'avatar du joueur | Roblox, gabarits (`src/assets/Rigs.rbxm`) |
| `ModeleArme.luau` | Prépare le modèle 3D d'une arme pour `Vue` (échelle, repères, bout du canon) | Roblox |
| `Tir.luau` | État d'une arme côté client : cadence, chargeur, rechargement, dispersion, recul | Aucune (testable avec Lune) |
| `Validation.luau` | Contrôles du serveur : cadence, chargeur, historique des positions, distance rayon/cible | `Vector3` seulement (testable avec Lune) |

Tests : `lune run tests/fps.test.luau`.

## Règle de travail

Toute modification du combat se fait **d'abord ici et dans le lieu d'essai**, puis on
l'intègre au jeu :

1. Modifier la bibliothèque (ou les réglages des armes d'essai dans `fps/shared/Armes.luau`).
2. Construire le lieu d'essai : `rojo build fps.project.json -o fps_systeme.rbxlx`.
   Sur le PC : `D:\PROJET\ROBLOX shooter\fps_systeme.rbxlx`. Stand de tir, mannequins fixes
   et mobiles (pour la compensation du ping), touches 1/2, clic gauche, clic droit, R.
3. Une fois validé dans Studio, reporter les réglages dans `Config.Weapons` /
   `Config.WeaponHolds` et construire le jeu (`rojo build`). Le jeu utilise la même
   bibliothèque (`ReplicatedStorage.Bibliotheques.FPS`) : le code n'est jamais recopié.

## Utilisation dans un jeu Roblox

```lua
local FPS = ReplicatedStorage.Bibliotheques.FPS
local Vue = require(FPS.Vue)
Vue.configurer({ gabarits = ReplicatedStorage.Assets.Rigs, jouerSon = function(nom) ... end })

local modele = require(FPS.ModeleArme).preparer(ReplicatedStorage.Assets.Armes.Fusil.Commun, 1)
local rig = Vue.build("Fusil", modele, CFrame.new(0, 0.06, 0.36), player.Character, workspace)

-- chaque image, après la caméra :
Vue.pose(rig, camera.CFrame * CFrame.new(0.9, -1.3, -1.3))
```

Le lieu d'essai (`fps/client/Essai.client.luau`, `fps/server/Essai.server.luau`) est un
exemple complet : tir, visée par la mire, rechargement, validation serveur.
