# Bibliothèque Bras

Les **vrais bras de l'avatar** à la première personne, posés par cinématique inverse.
Réutilisable dans d'autres jeux Roblox (avatars R15), sans dépendance aux Pétaradeurs.

| Fichier | Rôle |
| --- | --- |
| `IK.luau` | Cinématique inverse à deux os (épaule → coude → main), calcul pur, testé avec Lune |
| `BrasVue.luau` | Copie les pièces d'un bras du personnage (haut du bras, avant-bras, main : maillage, couleur, articulations R15) et les pose à chaque image |

## Principe

- L'épaule est un point fixe sous la caméra, hors de l'écran.
- La main est posée sur un point de l'arme (poignée, garde-main, chargeur…).
- Le coude plie tout seul, du côté du « pôle » (vers le bas et l'extérieur).
- L'arme bouge (recul, balancement, rechargement) : les bras suivent et les coudes travaillent.

## Utilisation

```lua
local BrasVue = require(ReplicatedStorage.Bras.BrasVue)
local droit = BrasVue.construire(personnage, "Right", modeleVue, 0.75)
RunService:BindToRenderStep("Bras", Enum.RenderPriority.Camera.Value + 1, function()
	local cam = workspace.CurrentCamera.CFrame
	BrasVue.poser(droit, cam * Vector3.new(0.9, -1.4, 0.3), arme.Poignee.Position, cam.RightVector * 0.6 - cam.UpVector)
end)
```

Dans Les Pétaradeurs : réglages dans `Config.Viewmodel`, points des mains par arme dans
`Config.WeaponHolds`, branchement dans `src/client/Controllers/Weapon.luau`.
