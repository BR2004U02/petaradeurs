-- Désactive le script Main d'XSF dans le dépôt (PontXSF l'active au bon moment).
-- Usage, depuis la racine du dépôt : lune run tools/desactiver_main_xsf.luau
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")

local chemin = "xsf/ServerScriptService/XSF/Main.rbxm"
local modele = roblox.deserializeModel(fs.readFile(chemin))
modele[1].Disabled = true
fs.writeFile(chemin, roblox.serializeModel(modele))
print("Main d'XSF désactivé : " .. chemin)
