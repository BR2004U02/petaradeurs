--[[
	AtelierApi : toutes les demandes de l'interface de l'Atelier, vérifiées côté serveur.

	L'interface ne fait que demander : chaque demande vérifie le rôle de l'auteur,
	la limite d'écritures par minute, et valide les valeurs contre le schéma
	(une valeur hors limites est refusée, jamais corrigée en silence).
	Chaque écriture laisse une ligne dans le journal d'audit.

	Sans service Roblox (testé avec Lune) : AtelierService branche ce module
	sur la RemoteFunction et les joueurs.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Schema = require(Shared.Schema)
local Content = require(Shared.Content)

local AtelierApi = {}
AtelierApi.__index = AtelierApi

-- Rôles, du plus puissant au plus simple, et ce que chacun peut faire.
AtelierApi.Roles = { "Proprietaire", "Concepteur", "Artiste", "Moderateur", "Testeur" }
AtelierApi.RoleNames = {
	Proprietaire = "Propriétaire",
	Concepteur = "Concepteur",
	Artiste = "Artiste",
	Moderateur = "Modérateur",
	Testeur = "Testeur",
}
local PERMISSIONS = {
	Proprietaire = { voir = true, modifier = true, publier = true, roles = true, journal = true },
	Concepteur = { voir = true, modifier = true, journal = true },
	Artiste = { voir = true }, -- textures et modèles : jalon A3
	Moderateur = { voir = true, journal = true }, -- fiches joueurs et sanctions : jalon A4
	Testeur = { voir = true },
}

function AtelierApi.can(role: string?, permission: string): boolean
	local perms = role and PERMISSIONS[role]
	return perms ~= nil and perms[permission] == true
end

-- Le Propriétaire est écrit en dur : même si la liste des rôles est abîmée, il garde la main.
function AtelierApi.isOwner(userId: number, creator: { type: string, id: number, groupRank: number? }?): boolean
	for _, id in Config.Atelier.Owners do
		if id == userId then
			return true
		end
	end
	if creator then
		if creator.type == "User" and creator.id == userId then
			return true
		end
		if creator.type == "Group" and creator.groupRank == 255 then
			return true
		end
	end
	return false
end

export type Api = typeof(setmetatable(
	{} :: {
		bank: any,
		ownerCheck: (number) -> boolean,
		now: () -> number,
		writes: { [number]: { number } },
		onPublished: ((any) -> ())?,
	},
	AtelierApi
))

-- bank : ContentBank ; ownerCheck(userId) : Propriétaire en dur ? ; options.now, options.onPublished(entry)
function AtelierApi.new(bank: any, ownerCheck: (number) -> boolean, options: any?): Api
	local self = setmetatable({}, AtelierApi)
	self.bank = bank
	self.ownerCheck = ownerCheck
	self.now = options and options.now or os.clock
	self.onPublished = options and options.onPublished
	self.writes = {}
	return self
end

function AtelierApi.roleOf(self: Api, userId: number): string?
	if self.ownerCheck(userId) then
		return "Proprietaire"
	end
	local entry = self.bank:roles()[tostring(userId)]
	local role = type(entry) == "table" and entry.role
	if role and PERMISSIONS[role] then
		return role
	end
	return nil
end

-- Limite de débit : WritesPerMinute écritures par minute et par admin.
function AtelierApi.allowWrite(self: Api, userId: number): boolean
	local now = self.now()
	local list = self.writes[userId] or {}
	local kept = {}
	for _, t in list do
		if now - t < 60 then
			table.insert(kept, t)
		end
	end
	if #kept >= Config.Atelier.WritesPerMinute then
		self.writes[userId] = kept
		return false
	end
	table.insert(kept, now)
	self.writes[userId] = kept
	return true
end

local function contentFromDefaults(defaults: any)
	local content = {}
	for typeName, ct in Schema.Types do
		content[ct.Source] = defaults[typeName]
	end
	return content
end

local function rules()
	return {
		ChangeWarn = Config.Atelier.ChangeWarn,
		MinTtk = Config.Atelier.MinTtk,
		TtkHealth = Config.Atelier.TtkHealth,
	}
end

----------------------------------------------------------------------
-- Demandes
----------------------------------------------------------------------
local handlers = {}

-- État complet pour l'interface.
function handlers.etat(self: Api, _userId: number, role: string)
	local published = self.bank:published()
	local draft = self.bank:draft()
	return {
		ok = true,
		role = role,
		roleName = AtelierApi.RoleNames[role],
		permissions = PERMISSIONS[role],
		published = { version = published.version, overrides = published.overrides, at = published.at },
		draft = { rev = draft.rev, overrides = draft.overrides, by = draft.by, at = draft.at },
		pending = Content.diff(published.overrides, draft.overrides, self.bank.defaults, rules()),
	}
end

-- Modifier des champs du brouillon : { ops = { { Type, Id, Key, Value, From } } }
function handlers.modifier(self: Api, userId: number, role: string, request: any)
	if not AtelierApi.can(role, "modifier") then
		return { ok = false, errors = { "ton rôle ne permet pas de modifier les fiches" } }
	end
	local ops = request.ops
	if type(ops) ~= "table" or #ops == 0 or #ops > 20 then
		return { ok = false, errors = { "demande invalide" } }
	end
	local defaults = self.bank.defaults
	local content = contentFromDefaults(defaults)
	local clean = {}
	local errors = {}
	for _, op in ops do
		if type(op) ~= "table" or type(op.Type) ~= "string" or type(op.Id) ~= "string" or type(op.Key) ~= "string" then
			table.insert(errors, "opération invalide")
			continue
		end
		local base = defaults[op.Type] and defaults[op.Type][op.Id]
		local field = Schema.field(op.Type, op.Key)
		if not base then
			table.insert(errors, "fiche inconnue " .. op.Type .. "." .. op.Id)
			continue
		end
		if not field then
			table.insert(errors, op.Type .. "." .. op.Key .. " : champ non déclaré dans Schema")
			continue
		end
		if op.Value ~= nil then
			local decoded = Content.decode(op.Value)
			if field.Type == "struct" and type(decoded) == "table" then
				local merged = Content.copy(base[op.Key] or {})
				for sk, sv in decoded do
					merged[sk] = sv
				end
				decoded = merged
			end
			local errs = Schema.checkField(op.Type, op.Id, op.Key, decoded, content)
			if #errs > 0 then
				for _, e in errs do
					table.insert(errors, e)
				end
				continue
			end
			table.insert(
				clean,
				{ Type = op.Type, Id = op.Id, Key = op.Key, Value = Content.encode(decoded), From = op.From }
			)
		else
			table.insert(clean, { Type = op.Type, Id = op.Id, Key = op.Key, Value = nil, From = op.From })
		end
	end
	if #errors > 0 then
		return { ok = false, errors = errors }
	end
	if not self:allowWrite(userId) then
		return { ok = false, errors = { "trop de modifications d'un coup, attends une minute" } }
	end
	local ok, patchErrors, applied = self.bank:patch(clean, userId)
	if not ok then
		return { ok = false, errors = patchErrors, conflict = true }
	end
	for _, change in applied do
		if not Content.same(change.Before, change.After) then
			self.bank:log({
				by = userId,
				role = role,
				action = "brouillon",
				target = change.Type .. "." .. change.Id .. "." .. change.Key,
				before = Content.format(change.Before),
				after = Content.format(change.After),
			})
		end
	end
	return { ok = true, changes = applied }
end

-- Remettre le brouillon sur la version publiée.
function handlers.annulerBrouillon(self: Api, userId: number, role: string)
	if not AtelierApi.can(role, "modifier") then
		return { ok = false, errors = { "ton rôle ne permet pas de modifier les fiches" } }
	end
	if not self:allowWrite(userId) then
		return { ok = false, errors = { "trop de modifications d'un coup, attends une minute" } }
	end
	local pending = self.bank:pending()
	self.bank:discard(userId)
	self.bank:log({
		by = userId,
		role = role,
		action = "brouillon annulé",
		target = string.format("%d champ(s)", #pending),
	})
	return { ok = true }
end

local function checkMessage(message: any): string?
	if type(message) ~= "string" then
		return nil
	end
	message = message:gsub("^%s+", ""):gsub("%s+$", "")
	if utf8.len(message) == nil or (utf8.len(message) :: number) < 3 or (utf8.len(message) :: number) > 200 then
		return nil
	end
	return message
end

-- Publier le brouillon : { message }
function handlers.publier(self: Api, userId: number, role: string, request: any)
	if not AtelierApi.can(role, "publier") then
		return { ok = false, errors = { "seul le Propriétaire publie" } }
	end
	local message = checkMessage(request.message)
	if not message then
		return { ok = false, errors = { "message de publication obligatoire (3 à 200 caractères)" } }
	end
	if not self:allowWrite(userId) then
		return { ok = false, errors = { "trop de modifications d'un coup, attends une minute" } }
	end
	local entry, changes = self.bank:publish(message, userId)
	if not entry then
		return { ok = false, errors = changes }
	end
	for _, change in changes do
		self.bank:log({
			by = userId,
			role = role,
			action = "publication",
			target = change.Type .. "." .. change.Id .. "." .. change.Key,
			before = Content.format(change.Before),
			after = Content.format(change.After),
			reason = message,
			version = entry.version,
		})
	end
	if self.onPublished then
		self.onPublished(entry)
	end
	return { ok = true, version = entry.version, changes = #changes }
end

-- Revenir à une version : { version, message }
function handlers.revenir(self: Api, userId: number, role: string, request: any)
	if not AtelierApi.can(role, "publier") then
		return { ok = false, errors = { "seul le Propriétaire publie" } }
	end
	local n = request.version
	if type(n) ~= "number" or n % 1 ~= 0 or n < 0 then
		return { ok = false, errors = { "version invalide" } }
	end
	local message = checkMessage(request.message) or ("Retour à v" .. n)
	if not self:allowWrite(userId) then
		return { ok = false, errors = { "trop de modifications d'un coup, attends une minute" } }
	end
	local entry, changes = self.bank:rollback(n, message, userId)
	if not entry then
		return { ok = false, errors = changes }
	end
	self.bank:log({
		by = userId,
		role = role,
		action = "retour arrière",
		target = "v" .. n,
		before = string.format("%d champ(s) changent", #changes),
		after = "v" .. entry.version,
		reason = message,
		version = entry.version,
	})
	if self.onPublished then
		self.onPublished(entry)
	end
	return { ok = true, version = entry.version, changes = #changes }
end

function handlers.versions(self: Api)
	return { ok = true, versions = self.bank:versions(30) }
end

-- Différences entre la version publiée et une version : { version }
function handlers.comparer(self: Api, _userId: number, _role: string, request: any)
	local n = request.version
	if type(n) ~= "number" then
		return { ok = false, errors = { "version invalide" } }
	end
	local target = if n == 0 then { overrides = {} } else self.bank:version(n)
	if not target then
		return { ok = false, errors = { "version introuvable" } }
	end
	return {
		ok = true,
		changes = Content.diff(self.bank:published().overrides, target.overrides, self.bank.defaults),
	}
end

function handlers.journal(self: Api, _userId: number, role: string, request: any)
	if not AtelierApi.can(role, "journal") then
		return { ok = false, errors = { "ton rôle ne permet pas de lire le journal" } }
	end
	local page = if type(request.page) == "number" then request.page else nil
	local entries, head = self.bank:journal(2, page)
	return { ok = true, entries = entries, head = head }
end

function handlers.roles(self: Api, _userId: number, role: string)
	if not AtelierApi.can(role, "roles") then
		return { ok = false, errors = { "seul le Propriétaire gère les rôles" } }
	end
	return { ok = true, roles = self.bank:roles(), list = AtelierApi.Roles }
end

-- Donner ou retirer un rôle : { userId, role (nil = retirer), reason }
function handlers.role(self: Api, userId: number, role: string, request: any)
	if not AtelierApi.can(role, "roles") then
		return { ok = false, errors = { "seul le Propriétaire gère les rôles" } }
	end
	local target = request.userId
	if type(target) ~= "number" or target % 1 ~= 0 or target <= 0 then
		return { ok = false, errors = { "identifiant de joueur invalide" } }
	end
	local newRole = request.role
	if newRole ~= nil and (newRole == "Proprietaire" or not PERMISSIONS[newRole]) then
		return { ok = false, errors = { "rôle invalide" } }
	end
	if self.ownerCheck(target) then
		return { ok = false, errors = { "le Propriétaire ne change pas de rôle" } }
	end
	if not self:allowWrite(userId) then
		return { ok = false, errors = { "trop de modifications d'un coup, attends une minute" } }
	end
	local before = self.bank:roles()[tostring(target)]
	self.bank:setRole(target, newRole, userId)
	self.bank:log({
		by = userId,
		role = role,
		action = "rôle",
		target = "joueur " .. target,
		before = type(before) == "table" and AtelierApi.RoleNames[before.role] or "aucun",
		after = newRole and AtelierApi.RoleNames[newRole] or "aucun",
		reason = type(request.reason) == "string" and request.reason:sub(1, 200) or nil,
	})
	return { ok = true }
end

-- Point d'entrée : renvoie toujours une table { ok, errors? , ... }.
function AtelierApi.handle(self: Api, userId: number, request: any)
	if type(request) ~= "table" or type(request.action) ~= "string" then
		return { ok = false, errors = { "demande invalide" } }
	end
	local role = self:roleOf(userId)
	if not AtelierApi.can(role, "voir") then
		return { ok = false, errors = { "accès refusé" } }
	end
	local handler = handlers[request.action]
	if not handler then
		return { ok = false, errors = { "action inconnue" } }
	end
	local ok, result = pcall(handler, self, userId, role :: string, request)
	if not ok then
		warn("[Atelier] erreur :", result)
		return { ok = false, errors = { "la banque de contenu ne répond pas, réessaie" } }
	end
	return result
end

return AtelierApi
