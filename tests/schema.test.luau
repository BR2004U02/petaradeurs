-- Schéma des données : chaque champ des fiches de Config est déclaré, dans ses
-- limites, et les références (arme, capacité) existent.
local H = require("./harness")
local check = H.check
local Config = H.load("shared", "Config")
local Schema = H.load("shared", "Schema")

local errors = Schema.validateAll(Config)
for _, e in errors do
	check(false, e)
end
check(#errors == 0, "fiches conformes au schéma")

-- Le validateur attrape bien les erreurs (ce que l'admin enverra).
local bad = Schema.validate("Weapon", "Test", {
	Name = "Grenade",
	Kind = "Lancer",
	Damage = 9999,
	Inconnu = 1,
	Color = "rouge",
}, Config)
check(#bad >= 4, "erreurs détectées : " .. #bad)
local badClass = Schema.validate("Class", "Test", {
	DisplayName = "X",
	Weapon = "Fantome",
	Melee = "Poele",
	Ability = "Ruade",
	Scale = { Height = 1, Queue = 2 },
}, Config)
check(#badClass == 2, "référence inconnue et champ de silhouette non déclaré : " .. #badClass)
check(#Schema.validate("Ability", "Vide", {}, Config) == 1, "nom obligatoire")

-- Chaque champ a un libellé, un groupe, et des limites cohérentes.
for typeName, ct in Schema.Types do
	local seen = {}
	for _, f in ct.Fields do
		check(not seen[f.Key], typeName .. " : champ en double " .. f.Key)
		seen[f.Key] = true
		check(f.Label ~= nil and f.Label ~= "", typeName .. "." .. f.Key .. " : libellé")
		check(f.Group ~= nil, typeName .. "." .. f.Key .. " : groupe")
		if f.Min and f.Max then
			check(f.Min <= f.Max, typeName .. "." .. f.Key .. " : limites")
		end
		if f.Type == "ref" then
			check(Schema.Types[f.Ref] ~= nil, typeName .. "." .. f.Key .. " : type référencé inconnu")
		end
	end
end
local mats = {}
for _, m in Schema.Materials do
	check(not mats[m], "matériau en double " .. m)
	mats[m] = true
end

print(string.format("%d vérifications, %d échecs", H.passes, H.failures))
require("@lune/process").exit(if H.failures == 0 then 0 else 1)
