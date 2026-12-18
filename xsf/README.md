# XSF 3.1.1 (système de combat, fourni par BRU)

XSF est un framework de shooter à la première personne pour Roblox (xsfshooter.com) :
arme et bras à l'écran, visée, tir balistique, recul, rechargements, déplacements
(sprint, glissade, escalade), HUD, dégâts et anti-triche côté serveur, 110 armes
réalistes. Le paquet d'origine (`XSF-3.1.1.rbxmx`, 31 Mo) a été découpé ici pour Rojo :

| Dossier | Devient dans Roblox |
| --- | --- |
| `ReplicatedStorage/XSF/` | `ReplicatedStorage.XSF` (client, partagé, armes, modèles, interface) |
| `ServerScriptService/XSF/` | `ServerScriptService.XSF` (serveur ; `Server.luau` = API serveur) |
| `StarterPlayerScripts/XSF_Boot.rbxm` | lance XSF chez chaque joueur |
| `ServerStorage/XSF_Tools/` | distributeur d'arme et import ACS (rien ne tourne tout seul) |
| `Workspace/XSF_TestMap.rbxm` | carte d'essai (maison, stand de tir, escalade, explosifs) |

Dossiers simples → répertoires, modules → `.luau`, le reste → `.rbxm`
(script de découpe : `tools/decouper_xsf.luau`). Rien n'a été perdu : même nombre
d'objets que le paquet, plus nos 10 armes.

## Ce qu'on peut modifier

- `ReplicatedStorage/XSF/GameConfig.luau` : toutes les options. **Réglé pour Les
  Pétaradeurs** : chaque valeur changée porte « PÉTARADEURS » en commentaire (bras de
  l'avatar, caméra nette, pas de sang, pas de joueur à terre ni couché, touches libres
  en AZERTY, rien envoyé au site XSF sauf la licence…).
- `ReplicatedStorage/XSF/Weapons/<arme>/Config.luau` : les chiffres d'une arme du catalogue.
- **Nos armes** (`Weapons/Rivets`, `Fusil`, `Piston`, `Manivelle`, `Bouchons`,
  `Pansements`, `Petards`, `Poele`, `Cle`, `Baguette`) : ne rien régler ici. Leurs
  chiffres viennent de `Config.Weapons` et `Config.ArmesXSF` (`src/shared/Config.luau`),
  convertis par `src/shared/ArmesXSF.luau` et `bibliotheques/FPS/ConversionXSF.luau`.
  Leur modèle 3D est le nôtre (`WeaponModels`), converti au démarrage par
  `bibliotheques/FPS/ModeleXSF.luau`.
- Le reste du code d'XSF est **protégé** (illisible, obfusqué par l'éditeur) : on ne le
  modifie pas, on passe par ses API (`ServerScriptService.XSF.Server`,
  `ReplicatedStorage.XSF.Client.API`).

**Une seule différence avec le paquet** : le script `ServerScriptService/XSF/Main` est
livré **désactivé**. `bibliotheques/FPS/PontXSF.luau` range d'abord nos modèles
d'armes, puis l'active (sinon XSF démarrerait sans nos armes).

## Licence et réseau (à savoir)

- Gratuit, y compris dans un jeu qui rapporte des Robux. La clé de BRU est déjà dans
  `ReplicatedStorage/XSF/Shared/Key.luau` (posée par le site au téléchargement).
- **Requêtes HTTP obligatoires** (Paramètres du jeu > Sécurité > Autoriser les
  requêtes HTTP ; le projet Rojo du lieu d'essai l'active) : au démarrage puis environ
  toutes les heures, le serveur envoie la clé, l'id du jeu et du lieu au site XSF.
  Sans licence valide, **XSF bloque le combat** (le reste du jeu continue).
  Hors ligne, un serveur déjà autorisé continue ; un nouveau serveur a 3 jours de grâce.
- Rapports de performance, tableau de bord à distance et sauvegarde des réglages sur
  le site : **coupés** dans notre GameConfig.
- Ne pas redistribuer le paquet (règle d'XSF) : le dépôt reste privé.
- Les modèles d'armes XSF viennent de Sketchfab sous licence **CC BY 4.0** (auteur dans
  l'attribut `XSF_ModelCredit` de chaque modèle) : une arme du catalogue introduite dans
  le jeu devra créditer son auteur (écran des crédits).

## Mettre à jour XSF

1. Télécharger la nouvelle version (site ou plugin « XSF Manager »).
2. `lune run tools/decouper_xsf.luau <paquet.rbxmx> /tmp/xsf_neuf`, puis remplacer les
   dossiers d'XSF ici **sans écraser** : `GameConfig.luau` (reporter nos réglages
   « PÉTARADEURS »), nos 10 dossiers d'armes, et redésactiver `Main`
   (`lune run tools/desactiver_main_xsf.luau`).
3. `lune run tests/xsf.test.luau`, construire le lieu d'essai, essayer dans Studio.
