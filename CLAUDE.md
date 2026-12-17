# Les Pétaradeurs : consignes pour travailler sur ce dépôt

- Langue : le code, les commentaires et les textes du jeu sont en français ; chaque
  texte affiché a sa traduction anglaise dans `src/shared/Lang.luau`.
- **Avant et après chaque ajout de fonctionnalité, suivre
  [docs/AJOUTER-UNE-FONCTIONNALITE.md](docs/AJOUTER-UNE-FONCTIONNALITE.md)** (actions
  du joueur dans `Controls`, champs déclarés dans `Schema`, traduction, tests,
  republication des deux places). Le compléter si une étape manque.
- Contenu piloté par les données : valeurs dans `src/shared/Config.luau`, décrites
  par `src/shared/Schema.luau` (lu par la future plateforme admin).
- Le serveur fait autorité ; le client affiche.
- **Combat** : toute modification se fait d'abord dans le système FPS
  (`bibliotheques/FPS` et son lieu d'essai `fps.project.json` → `fps_systeme.rbxlx`), puis
  elle est intégrée au jeu. Voir `bibliotheques/FPS/README.md`.
- Le jeu reste **privé** : ne jamais le rendre public sans le feu vert explicite de BRU.
- Vérifications : `stylua src tests bibliotheques && selene src bibliotheques`, puis
  `for t in tests/*.test.luau; do lune run $t; done`, puis `rojo build` et `rojo build fps.project.json -o fps_systeme.rbxlx`.
