# Bibliothèque Mouvement

Physique de déplacement d'un personnage, écrite pour être **réutilisée dans d'autres
jeux**. Elle ne dépend de rien dans Les Pétaradeurs : ni `Config`, ni services du jeu.

| Fichier | Rôle | Dépendances |
| --- | --- | --- |
| `Noyau.luau` | Le calcul pur : vitesse, sauts, glissade, effets de caméra | Aucune (Luau seul, testable hors Roblox avec Lune) |
| `Humanoide.luau` | Branche le Noyau sur un `Humanoid` Roblox | `Noyau`, Roblox |

## Ce qu'elle donne

- **Au sol** : accélération et friction réglables (on atteint sa vitesse en ~0,1 s, on s'arrête net).
- **Élan** : au-dessus de sa vitesse normale, la vitesse redescend en douceur (pas de coupure).
- **En l'air** : pas de friction, l'élan est gardé ; on peut l'orienter (contrôle aérien réglable).
- **Sauts tolérants** : appui mémorisé juste avant le sol, saut encore permis juste après un rebord,
  double saut optionnel, court délai sans friction à l'atterrissage (sauts enchaînés).
- **Glissade** (activable par personnage) : coup d'élan, ralentissement progressif, léger virage ;
  un saut pendant la glissade emporte sa vitesse dans les airs (saut glissé).
- **Caméra** : roulis en glissade et en pas chassé, champ de vision élargi par la vitesse,
  hauteur abaissée en glissade (valeurs lissées, à appliquer par le jeu).
- **Plafond** de vitesse horizontale, exposé pour un contrôle anti-triche côté serveur.

## Utilisation dans un jeu Roblox

1. Copier le dossier `Mouvement` dans `ReplicatedStorage` (ou le mapper avec Rojo).
2. Côté client :

```lua
local Mouvement = ReplicatedStorage.Mouvement
local Humanoide = require(Mouvement.Humanoide)

local pilote = Humanoide.nouveau(reglages) -- table Noyau.Reglages (voir Noyau.luau)
pilote:attacher(humanoid, humanoid.RootPart) -- coupe le saut automatique de Roblox

local saut, glisse = false, false
UserInputService.JumpRequest:Connect(function() saut = true end)

RunService.PreSimulation:Connect(function(dt)
	local sortie = pilote:pas(dt, { sprint = sprintTenu, sautAppuye = saut, glissadeAppuyee = glisse }, workspace.CurrentCamera)
	saut, glisse = false, false
	-- sortie.evenements : "Saut", "SautGlisse", "DoubleSaut", "Glissade", "FinGlissade", "Atterrissage"
	-- sortie.inclinaison, sortie.fovBonus, sortie.baisse : pour la caméra
end)
```

3. Côté serveur : vérifier que la vitesse horizontale des joueurs reste sous
   `Noyau.vitesseMaxPossible(reglages)` (avec une marge pour la latence).

## Hors Roblox

`Noyau.luau` n'utilise que des nombres : il se porte tel quel dans tout moteur qui
exécute du Luau, et s'adapte facilement à un autre langage. Le test
`tests/mouvement.test.luau` simule un sol plat et sert d'exemple d'adaptateur minimal.

## Réglages utilisés dans Les Pétaradeurs

Voir `Config.Movement` : marche 18, sprint 26, glissade 34 au départ, saut glissé × 1,15,
plafond 45 studs/s. La glissade n'est active que pour les classes avec `Slide = true`
(le Bagarreur).
