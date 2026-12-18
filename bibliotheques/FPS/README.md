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

| `ConversionXSF.luau` | Fiche d'arme (notre format) → fiche d'arme XSF | Aucune (testable avec Lune) |
| `ModeleXSF.luau` | Modèle 3D d'arme (repères « Offset ») → modèle d'arme XSF (Handle, Muzzle, AimPart, Nodes) | Roblox |
| `PontXSF.luau` | Démarre XSF après avoir rangé nos modèles ; pont pour les capacités (dégâts, déplacements autorisés, bouclier, soin) | Roblox, XSF (facultatif) |

Tests : `lune run tests/fps.test.luau` et `lune run tests/xsf.test.luau`.

**Refonte XSF (18 déc. 2026)** : le lieu d'essai tourne désormais entièrement sur XSF
(`xsf/README.md`). `Vue`, `ModeleArme`, `Tir` et `Validation` restent utilisés par le jeu
tant que l'étape 2 (le jeu sur XSF) n'est pas faite.

## Règle de travail

Toute modification du combat se fait **d'abord ici et dans le lieu d'essai**, puis on
l'intègre au jeu :

1. Modifier `xsf/ReplicatedStorage/XSF/GameConfig.luau` (réglages d'XSF), les fiches
   `Config.Weapons` / `Config.ArmesXSF` (nos armes) ou cette bibliothèque.
2. Construire le lieu d'essai : `rojo build fps.project.json -o fps_systeme.rbxlx`.
   Sur le PC : `D:\PROJET\ROBLOX shooter\fps_systeme.rbxlx`. Carte d'essai d'XSF,
   touches 1-5, clic gauche, clic droit, R, Maj, C, E, H, F7 (menu admin des armes).
3. Une fois validé dans Studio, construire le jeu (`rojo build`). Le jeu utilise les
   mêmes fichiers (`ReplicatedStorage.XSF`, `ReplicatedStorage.Bibliotheques.FPS`) :
   le code n'est jamais recopié.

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

Le lieu d'essai (`fps/client/Essai.client.luau`, `fps/server/Essai.server.luau`) démarre
XSF avec nos armes (`PontXSF.demarrer(ArmesXSF.modeles())`), le menu admin des armes
(`AdminXSF`, `MenuAdminXSF`, touche F7) et deux capacités d'essai. L'ancien lieu (armes
d'essai, stand, mannequins) est dans la sauvegarde `_anciennes_versions/avant_xsf_2026-12-18/`.
