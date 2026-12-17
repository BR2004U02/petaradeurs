--[[
	ContentBank : la banque de contenu de l'Atelier, rangée dans un DataStore.

	Clés :
	- « brouillon »   : { rev, overrides, by, at } — le brouillon commun, modifié champ par champ ;
	- « publie »      : { version, overrides, message, by, at } — ce que jouent les parties ;
	- « version/<n> » : chaque version publiée (les MaxVersions dernières) ;
	- « roles »       : { [UserId] = { role, by, at } } ;
	- « journal/tete » et « journal/<page> » : journal d'audit, en ajout seul.

	Le stockage est passé à ContentBank.new : un vrai DataStore en jeu, ou
	ContentBank.memoryStore() (Studio non publié, tests Lune). Aucune fonction
	ne permet d'effacer une ligne du journal.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Content = require(Shared.Content)

local ContentBank = {}
ContentBank.__index = ContentBank

local JOURNAL_PAGE = 50

-- Stockage en mémoire, même interface qu'un DataStore (GetAsync, SetAsync, UpdateAsync, RemoveAsync).
function ContentBank.memoryStore()
	local data = {}
	local store = {}
	local inTransform = false
	function store.GetAsync(_, key: string)
		-- Comme Roblox : la fonction d'UpdateAsync ne doit jamais attendre.
		assert(not inTransform, "Callbacks cannot yield (GetAsync dans UpdateAsync)")
		return Content.copy(data[key])
	end
	function store.SetAsync(_, key: string, value: any)
		data[key] = Content.copy(value)
	end
	function store.UpdateAsync(_, key: string, fn: (any) -> any)
		inTransform = true
		local ok, result = pcall(fn, Content.copy(data[key]))
		inTransform = false
		if not ok then
			error(result)
		end
		if result ~= nil then
			data[key] = Content.copy(result)
		end
		return Content.copy(result)
	end
	function store.RemoveAsync(_, key: string)
		data[key] = nil
	end
	return store
end

export type Bank = typeof(setmetatable(
	{} :: { store: any, defaults: any, maxVersions: number, now: () -> number },
	ContentBank
))

function ContentBank.new(store: any, defaults: any, options: any?): Bank
	local self = setmetatable({}, ContentBank)
	self.store = store
	self.defaults = defaults
	self.maxVersions = options and options.MaxVersions or 200
	self.now = options and options.now or os.time
	return self
end

----------------------------------------------------------------------
-- Lecture
----------------------------------------------------------------------
function ContentBank.published(self: Bank)
	local p = self.store:GetAsync("publie")
	if type(p) ~= "table" then
		return { version = 0, overrides = {}, message = "", by = 0, at = 0 }
	end
	p.overrides = p.overrides or {}
	return p
end

function ContentBank.draft(self: Bank)
	local d = self.store:GetAsync("brouillon")
	if type(d) ~= "table" then
		-- Pas encore de brouillon : il part de la version publiée.
		local p = self:published()
		return { rev = 0, overrides = p.overrides, by = 0, at = 0 }
	end
	d.overrides = d.overrides or {}
	return d
end

-- Différences entre la version publiée et le brouillon.
function ContentBank.pending(self: Bank, rules: any?)
	return Content.diff(self:published().overrides, self:draft().overrides, self.defaults, rules)
end

----------------------------------------------------------------------
-- Brouillon
----------------------------------------------------------------------
--[[
	Modifie le brouillon. Chaque opération : { Type, Id, Key, Value (codée, nil =
	revenir au défaut), From (valeur du brouillon vue par l'auteur) }.
	Si quelqu'un a changé le champ entre-temps (From différent), l'opération est
	refusée : pas d'écrasement silencieux. Tout ou rien.
	Renvoie ok, erreurs, changements { Type, Id, Key, Before, After }.
]]
function ContentBank.patch(self: Bank, ops: { any }, userId: number)
	local errors = {}
	local applied = {}
	-- Lu avant : la fonction passée à UpdateAsync ne doit jamais attendre (GetAsync).
	local publishedOverrides = self:published().overrides
	local result = self.store:UpdateAsync("brouillon", function(old)
		errors = {}
		applied = {}
		local draft = old
		if type(draft) ~= "table" then
			draft = { rev = 0, overrides = Content.copy(publishedOverrides) }
		end
		draft.overrides = draft.overrides or {}
		local overrides = draft.overrides
		for _, op in ops do
			local current = Content.get(overrides, op.Type, op.Id, op.Key)
			if not Content.same(current, op.From) then
				table.insert(
					errors,
					string.format(
						"%s.%s : modifié entre-temps (maintenant %s)",
						tostring(op.Id),
						tostring(op.Key),
						Content.format(current)
					)
				)
				continue
			end
			local value = op.Value
			-- Une valeur égale au défaut n'est pas gardée comme surcharge.
			if value ~= nil then
				local fiche = self.defaults[op.Type] and self.defaults[op.Type][op.Id]
				if fiche and Content.same(Content.encode(fiche[op.Key]), value) then
					value = nil
				end
			end
			local before = Content.effective(overrides, self.defaults, op.Type, op.Id, op.Key)
			Content.set(overrides, op.Type, op.Id, op.Key, Content.copy(value))
			local after = Content.effective(overrides, self.defaults, op.Type, op.Id, op.Key)
			table.insert(applied, { Type = op.Type, Id = op.Id, Key = op.Key, Before = before, After = after })
		end
		if #errors > 0 then
			return nil -- rien n'est écrit
		end
		draft.rev = (draft.rev or 0) + 1
		draft.by = userId
		draft.at = self.now()
		return draft
	end)
	if #errors > 0 then
		return false, errors, {}
	end
	return true, {}, applied, result
end

-- Remet le brouillon sur la version publiée.
function ContentBank.discard(self: Bank, userId: number)
	local p = self:published()
	return self.store:UpdateAsync("brouillon", function(old)
		return {
			rev = (type(old) == "table" and old.rev or 0) + 1,
			overrides = p.overrides,
			by = userId,
			at = self.now(),
		}
	end)
end

----------------------------------------------------------------------
-- Publication et retour arrière
----------------------------------------------------------------------
-- Publie un jeu de surcharges comme nouvelle version (numéro suivant).
function ContentBank.publishOverrides(self: Bank, overrides: any, message: string, userId: number, extra: any?)
	local entry
	self.store:UpdateAsync("publie", function(old)
		local version = (type(old) == "table" and old.version or 0) + 1
		entry = {
			version = version,
			overrides = overrides,
			message = message,
			by = userId,
			at = self.now(),
			from = extra and extra.from, -- retour arrière : version reprise
		}
		return entry
	end)
	self.store:SetAsync("version/" .. entry.version, entry)
	local old = entry.version - self.maxVersions
	if old >= 1 then
		pcall(function()
			self.store:RemoveAsync("version/" .. old)
		end)
	end
	-- Le brouillon repart de ce qui vient d'être publié.
	self.store:UpdateAsync("brouillon", function(d)
		return {
			rev = (type(d) == "table" and d.rev or 0) + 1,
			overrides = overrides,
			by = userId,
			at = self.now(),
		}
	end)
	return entry
end

-- Publie le brouillon. Les valeurs sont revérifiées : une valeur invalide bloque tout.
function ContentBank.publish(self: Bank, message: string, userId: number)
	local draft = self:draft()
	local clean, errors = Content.sanitize(draft.overrides, self.defaults)
	if #errors > 0 then
		return nil, errors
	end
	local changes = Content.diff(self:published().overrides, clean, self.defaults)
	if #changes == 0 then
		return nil, { "rien à publier" }
	end
	return self:publishOverrides(clean, message, userId), changes
end

function ContentBank.version(self: Bank, n: number)
	local p = self:published()
	if n == p.version then
		return p
	end
	local v = self.store:GetAsync("version/" .. n)
	if type(v) ~= "table" then
		return nil
	end
	v.overrides = v.overrides or {}
	return v
end

-- « Revenir à vN » : publie une nouvelle version identique à vN (l'historique avance toujours).
-- La version 0 est l'état d'origine du code (aucune surcharge).
function ContentBank.rollback(self: Bank, n: number, message: string, userId: number)
	local target
	if n == 0 then
		target = { version = 0, overrides = {} }
	else
		target = self:version(n)
	end
	if not target then
		return nil, { "version introuvable v" .. tostring(n) }
	end
	local clean = Content.sanitize(target.overrides, self.defaults)
	local changes = Content.diff(self:published().overrides, clean, self.defaults)
	return self:publishOverrides(clean, message, userId, { from = n }), changes
end

-- Les `count` dernières versions (sans leurs surcharges), de la plus récente à la plus ancienne.
function ContentBank.versions(self: Bank, count: number)
	local list = {}
	local p = self:published()
	for n = p.version, math.max(1, p.version - count + 1), -1 do
		local v = if n == p.version then p else self.store:GetAsync("version/" .. n)
		if type(v) == "table" then
			local changed = 0
			for _, fiches in v.overrides or {} do
				for _, fields in fiches do
					for _ in fields do
						changed += 1
					end
				end
			end
			table.insert(list, {
				version = v.version,
				message = v.message,
				by = v.by,
				at = v.at,
				from = v.from,
				fields = changed, -- nombre de champs différents du code
			})
		end
	end
	return list
end

----------------------------------------------------------------------
-- Rôles
----------------------------------------------------------------------
function ContentBank.roles(self: Bank): { [string]: any }
	local r = self.store:GetAsync("roles")
	return if type(r) == "table" then r else {}
end

function ContentBank.setRole(self: Bank, targetId: number, role: string?, userId: number)
	return self.store:UpdateAsync("roles", function(old)
		local roles = if type(old) == "table" then old else {}
		if role then
			roles[tostring(targetId)] = { role = role, by = userId, at = self.now() }
		else
			roles[tostring(targetId)] = nil
		end
		return roles
	end)
end

----------------------------------------------------------------------
-- Journal d'audit (ajout seul)
----------------------------------------------------------------------
-- entry : { by, role, action, target, before, after, reason, version }
function ContentBank.log(self: Bank, entry: any)
	entry.at = entry.at or self.now()
	local slot
	self.store:UpdateAsync("journal/tete", function(old)
		local head = if type(old) == "table" then old else { page = 1, count = 0 }
		if head.count >= JOURNAL_PAGE then
			head.page += 1
			head.count = 0
		end
		head.count += 1
		slot = head.page
		return head
	end)
	self.store:UpdateAsync("journal/" .. slot, function(old)
		local page = if type(old) == "table" then old else {}
		table.insert(page, entry)
		return page
	end)
end

-- Les lignes du journal, des plus récentes aux plus anciennes (`pages` pages de 50).
function ContentBank.journal(self: Bank, pages: number?, fromPage: number?)
	local head = self.store:GetAsync("journal/tete")
	if type(head) ~= "table" then
		return {}, 0
	end
	local list = {}
	local first = fromPage or head.page
	for page = first, math.max(1, first - (pages or 1) + 1), -1 do
		local entries = self.store:GetAsync("journal/" .. page)
		if type(entries) == "table" then
			for i = #entries, 1, -1 do
				table.insert(list, entries[i])
			end
		end
	end
	return list, head.page
end

return ContentBank
