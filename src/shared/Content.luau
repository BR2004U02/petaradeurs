--[[
	Content : les réglages de l'Atelier posés par-dessus les fiches de Config.

	- Config (le code) donne les valeurs par défaut de chaque fiche ;
	- la banque de contenu ne garde que les champs changés dans l'Atelier :
	  des « surcharges » { [Type] = { [id] = { [Champ] = valeur codée } } } ;
	- Content.apply remet chaque fiche à sa valeur par défaut puis pose les
	  surcharges, en place : le code qui lit Config.Weapons[...] voit tout de
	  suite les nouvelles valeurs, sans rien changer d'autre.

	Les valeurs sont « codées » pour passer dans un DataStore (JSON) :
	Color3 -> { __c = { r, g, b } } (0 à 255), Vector3 -> { __v = { x, y, z } },
	un groupe de champs (struct) -> une table de valeurs codées.

	Module pur (aucun service Roblox) : utilisé par le serveur, le client et les tests.
]]

local Schema = require(script.Parent.Schema)

local Content = {}

export type Overrides = { [string]: { [string]: { [string]: any } } }

----------------------------------------------------------------------
-- Codage des valeurs
----------------------------------------------------------------------
function Content.encode(value: any): any
	local t = typeof(value)
	if t == "Color3" then
		return {
			__c = {
				math.floor(value.R * 255 + 0.5),
				math.floor(value.G * 255 + 0.5),
				math.floor(value.B * 255 + 0.5),
			},
		}
	elseif t == "Vector3" then
		return { __v = { value.X, value.Y, value.Z } }
	elseif t == "table" then
		local out = {}
		for k, v in value do
			out[k] = Content.encode(v)
		end
		return out
	end
	return value
end

local function isNumber(v: any): boolean
	return type(v) == "number" and v == v
end

function Content.decode(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local c = value.__c
	if type(c) == "table" and isNumber(c[1]) and isNumber(c[2]) and isNumber(c[3]) then
		return Color3.fromRGB(math.clamp(c[1], 0, 255), math.clamp(c[2], 0, 255), math.clamp(c[3], 0, 255))
	end
	local v = value.__v
	if type(v) == "table" and isNumber(v[1]) and isNumber(v[2]) and isNumber(v[3]) then
		return Vector3.new(v[1], v[2], v[3])
	end
	local out = {}
	for k, x in value do
		out[k] = Content.decode(x)
	end
	return out
end

-- Égalité de deux valeurs codées (tables comparées champ par champ).
function Content.same(a: any, b: any): boolean
	if type(a) ~= "table" or type(b) ~= "table" then
		return a == b
	end
	for k, v in a do
		if not Content.same(v, b[k]) then
			return false
		end
	end
	for k in b do
		if a[k] == nil then
			return false
		end
	end
	return true
end

function Content.copy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local out = {}
	for k, v in value do
		out[k] = Content.copy(v)
	end
	return out
end

-- Texte lisible d'une valeur codée (journal, écran de publication).
function Content.format(value: any): string
	if value == nil then
		return "(défaut)"
	end
	if type(value) == "number" then
		if value % 1 == 0 then
			return tostring(value)
		end
		return (string.format("%.3f", value):gsub("0+$", ""):gsub("%.$", ""))
	end
	if type(value) == "boolean" then
		return if value then "oui" else "non"
	end
	if type(value) == "table" then
		if value.__c then
			return string.format("RVB %d, %d, %d", value.__c[1], value.__c[2], value.__c[3])
		elseif value.__v then
			return string.format(
				"%s, %s, %s",
				Content.format(value.__v[1]),
				Content.format(value.__v[2]),
				Content.format(value.__v[3])
			)
		end
		local keys = {}
		for k in value do
			table.insert(keys, tostring(k))
		end
		table.sort(keys)
		local parts = {}
		for _, k in keys do
			table.insert(parts, k .. " " .. Content.format(value[k]))
		end
		return table.concat(parts, " · ")
	end
	return tostring(value)
end

----------------------------------------------------------------------
-- Valeurs par défaut et application
----------------------------------------------------------------------
-- Copie des fiches livrées avec le jeu (à prendre avant toute surcharge).
function Content.capture(config: any): { [string]: { [string]: any } }
	local defaults = {}
	for typeName, ct in Schema.Types do
		defaults[typeName] = Content.copy(config[ct.Source] or {})
	end
	return defaults
end

-- Remet chaque fiche à sa valeur par défaut puis pose les surcharges (déjà nettoyées).
function Content.apply(config: any, defaults: any, overrides: Overrides?)
	for typeName, ct in Schema.Types do
		local source = config[ct.Source]
		local base = defaults[typeName]
		if source and base then
			for id, def in base do
				local fiche = source[id]
				if type(fiche) ~= "table" then
					fiche = {}
					source[id] = fiche
				end
				for key in fiche do
					if def[key] == nil then
						fiche[key] = nil
					end
				end
				for key, value in def do
					fiche[key] = Content.copy(value)
				end
				local over = overrides and overrides[typeName] and overrides[typeName][id]
				if over then
					for key, value in over do
						local decoded = Content.decode(value)
						if type(decoded) == "table" and type(fiche[key]) == "table" then
							for sk, sv in decoded do
								fiche[key][sk] = sv
							end
						else
							fiche[key] = decoded
						end
					end
				end
			end
		end
	end
end

-- Garde seulement les surcharges valides : type, fiche et champ connus, valeur dans
-- les limites, fiche complète encore valide (références). Le reste est écarté
-- (banque abîmée, ancien champ renommé…) : le jeu ne tombe jamais à cause de l'Atelier.
function Content.sanitize(overrides: any, defaults: any): (Overrides, { string })
	local clean: Overrides = {}
	local errors = {}
	if type(overrides) ~= "table" then
		return clean, if overrides == nil then errors else { "surcharges illisibles" }
	end
	-- Contenu par défaut, pour vérifier les références entre fiches.
	local content = {}
	for typeName, ct in Schema.Types do
		content[ct.Source] = defaults[typeName]
	end
	for typeName, fiches in overrides do
		local base = defaults[typeName]
		if not Schema.Types[typeName] or type(fiches) ~= "table" or not base then
			table.insert(errors, "type inconnu " .. tostring(typeName))
			continue
		end
		for id, fields in fiches do
			if base[id] == nil or type(fields) ~= "table" then
				table.insert(errors, typeName .. " : fiche inconnue " .. tostring(id))
				continue
			end
			for key, value in fields do
				local decoded = Content.decode(value)
				local f = Schema.field(typeName, tostring(key))
				if f and f.Type == "struct" and type(decoded) == "table" then
					local merged = Content.copy(base[id][key] or {})
					for sk, sv in decoded do
						merged[sk] = sv
					end
					decoded = merged
				end
				local errs = Schema.checkField(typeName, tostring(id), tostring(key), decoded, content)
				if #errs > 0 then
					for _, e in errs do
						table.insert(errors, e)
					end
				else
					clean[typeName] = clean[typeName] or {}
					clean[typeName][id] = clean[typeName][id] or {}
					clean[typeName][id][key] = Content.encode(decoded)
				end
			end
		end
	end
	return clean, errors
end

----------------------------------------------------------------------
-- Modifications et différences
----------------------------------------------------------------------
function Content.get(overrides: Overrides?, typeName: string, id: string, key: string): any
	local fiches = overrides and overrides[typeName]
	local fields = fiches and fiches[id]
	return fields and fields[key]
end

-- Pose (ou retire, avec nil) une surcharge ; nettoie les tables vides.
function Content.set(overrides: Overrides, typeName: string, id: string, key: string, value: any)
	if value == nil then
		local fiches = overrides[typeName]
		local fields = fiches and fiches[id]
		if fields then
			fields[key] = nil
			if next(fields) == nil then
				fiches[id] = nil
			end
			if next(fiches) == nil then
				overrides[typeName] = nil
			end
		end
		return
	end
	overrides[typeName] = overrides[typeName] or {}
	overrides[typeName][id] = overrides[typeName][id] or {}
	overrides[typeName][id][key] = value
end

-- Valeur effective (codée) d'un champ : surcharge, sinon valeur par défaut.
function Content.effective(overrides: Overrides?, defaults: any, typeName: string, id: string, key: string): any
	local over = Content.get(overrides, typeName, id, key)
	if over ~= nil then
		return over
	end
	local fiche = defaults[typeName] and defaults[typeName][id]
	return fiche and Content.encode(fiche[key])
end

export type Change = {
	Type: string,
	Id: string,
	Key: string,
	Before: any, -- valeur effective codée avant
	After: any,
	Warning: string?,
}

-- Temps pour abattre (secondes) une cible de `health` PV, tirs au corps, à bout portant.
function Content.ttk(weapon: any, health: number): number?
	if type(weapon) ~= "table" then
		return nil
	end
	if weapon.Kind == "Charge" then
		local dmg = weapon.MaxDamage
		if not dmg or dmg <= 0 then
			return nil
		end
		local shots = math.ceil(health / dmg)
		return (shots - 1) * ((weapon.Cooldown or 0) + (weapon.ChargeTime or 0)) + (weapon.ChargeTime or 0)
	end
	local dmg = weapon.Damage or weapon.DirectDamage
	if not dmg or dmg <= 0 then
		return nil
	end
	local shots = math.ceil(health / dmg)
	if weapon.Kind == "Burst" and weapon.BurstCount and weapon.BurstsPerSecond then
		local bursts = math.ceil(shots / weapon.BurstCount) - 1
		local inBurst = (shots - 1) % weapon.BurstCount
		return bursts / weapon.BurstsPerSecond + inBurst * (weapon.BurstInterval or 0)
	end
	local rate = weapon.FireRate or (weapon.Cooldown and weapon.Cooldown > 0 and 1 / weapon.Cooldown)
	if not rate or rate <= 0 then
		return nil
	end
	return (shots - 1) / rate
end

-- Liste des champs qui changent entre deux jeux de surcharges, avec les alertes
-- d'équilibrage (changement de plus de `rules.ChangeWarn`, TTK trop court).
function Content.diff(before: Overrides?, after: Overrides?, defaults: any, rules: any?): { Change }
	local changes: { Change } = {}
	local seen = {}
	local function visit(set: Overrides?)
		for typeName, fiches in set or {} do
			for id, fields in fiches do
				for key in fields do
					local tag = typeName .. "\0" .. id .. "\0" .. key
					if not seen[tag] then
						seen[tag] = true
						local b = Content.effective(before, defaults, typeName, id, key)
						local a = Content.effective(after, defaults, typeName, id, key)
						if not Content.same(a, b) then
							local change: Change = { Type = typeName, Id = id, Key = key, Before = b, After = a }
							local warn = rules and rules.ChangeWarn
							if warn and type(a) == "number" and type(b) == "number" and b ~= 0 then
								if math.abs(a - b) / math.abs(b) > warn then
									change.Warning = string.format("change de plus de %d %%", math.floor(warn * 100))
								end
							end
							table.insert(changes, change)
						end
					end
				end
			end
		end
	end
	visit(before)
	visit(after)
	-- TTK des armes modifiées
	if rules and rules.MinTtk and defaults.Weapon then
		local config = { Weapons = Content.copy(defaults.Weapon) }
		local restDefaults = { Weapon = defaults.Weapon }
		for typeName in Schema.Types do
			if typeName ~= "Weapon" then
				config[Schema.Types[typeName].Source] = {}
				restDefaults[typeName] = {}
			end
		end
		Content.apply(config, restDefaults, after)
		for _, change in changes do
			if change.Type == "Weapon" then
				local ttk = Content.ttk(config.Weapons[change.Id], rules.TtkHealth or 150)
				if ttk and ttk < rules.MinTtk then
					change.Warning = string.format(
						"%sTTK %.2f s sur %d PV (minimum conseillé %.1f s)",
						if change.Warning then change.Warning .. " · " else "",
						ttk,
						rules.TtkHealth or 150,
						rules.MinTtk
					)
				end
			end
		end
	end
	table.sort(changes, function(x, y)
		if x.Type ~= y.Type then
			return x.Type < y.Type
		elseif x.Id ~= y.Id then
			return x.Id < y.Id
		end
		return x.Key < y.Key
	end)
	return changes
end

return Content
