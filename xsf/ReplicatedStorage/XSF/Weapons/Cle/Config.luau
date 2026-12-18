-- Arme des Pétaradeurs adaptée à XSF. Ses chiffres viennent de Config.Weapons.<Id> et
-- de Config.ArmesXSF.<Id> (src/shared/Config.luau), convertis par Shared.ArmesXSF :
-- ne rien régler ici. Ce fichier est le même pour toutes nos armes (le nom du dossier
-- donne l'Id) : pour adapter une nouvelle arme, copier ce dossier et ajouter sa fiche.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ArmesXSF = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ArmesXSF") :: ModuleScript)
return ArmesXSF.config(script.Parent.Name)
