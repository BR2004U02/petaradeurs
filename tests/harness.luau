-- Petit chargeur de modules du jeu pour Lune (tests hors Studio).
-- Simule script.Parent.X, game:GetService et Random ; les services Roblox
-- utilisés par un test sont remplacés par de faux objets (H.services, H.overrides).
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local taskLib = require("@lune/task")
local process = require("@lune/process")

local H = {}
local ROOT = process.cwd .. "/src/" -- lancer depuis la racine du dépôt
local cache = {}
H.overrides = {} -- nom de module -> table de remplacement
H.services = {}
H.workspaceAttributes = {} -- attributs du faux workspace (ex. TestRarete)
H.globals = {} -- globales en plus (workspace réel, Instance…) pour un test

-- Random déterministe (pas le même algorithme que Roblox, mais suffisant pour les tests)
local Random = {}
Random.__index = Random
function Random.new(seed)
	return setmetatable({ s = math.floor(seed or os.clock() * 1e6) % 2147483647 + 1 }, Random)
end
function Random:NextNumber(a, b)
	self.s = (self.s * 48271) % 2147483647
	local x = self.s / 2147483647
	return a and (a + (b - a) * x) or x
end
function Random:NextInteger(a, b)
	return a + math.floor(self:NextNumber() * (b - a + 1))
end

local function moduleRef(dir, name)
	return { __dir = dir, __name = name }
end

local function dirProxy(dir)
	return setmetatable({}, {
		__index = function(_, key)
			if key == "Parent" then
				return dirProxy(dir:match("^(.*)/[^/]+$") or dir)
			end
			return moduleRef(dir, key)
		end,
	})
end

local env
function H.load(dir, name)
	local key = dir .. "/" .. name
	if H.overrides[name] then
		return H.overrides[name]
	end
	if cache[key] ~= nil then
		return cache[key]
	end
	local path = ROOT .. dir .. "/" .. name .. ".luau"
	local source = fs.readFile(path)
	local scriptObj = setmetatable({ Name = name }, {
		__index = function(_, k)
			if k == "Parent" then
				return dirProxy(dir)
			end
			return nil
		end,
	})
	local fnEnv = { script = scriptObj }
	for k, v in env do
		fnEnv[k] = v
	end
	for _, k in
		{
			"Vector3",
			"CFrame",
			"Color3",
			"Enum",
			"UDim2",
			"UDim",
			"Vector2",
			"NumberRange",
			"ColorSequence",
			"NumberSequence",
		}
	do
		fnEnv[k] = roblox[k]
	end
	for k, v in H.globals do
		fnEnv[k] = v
	end
	for _, k in
		{
			"math",
			"string",
			"table",
			"os",
			"pairs",
			"ipairs",
			"select",
			"tostring",
			"tonumber",
			"type",
			"error",
			"pcall",
			"assert",
			"setmetatable",
			"getmetatable",
			"print",
			"next",
			"rawget",
			"rawset",
			"coroutine",
			"unpack",
			"utf8",
			"bit32",
			"buffer",
		}
	do
		fnEnv[k] = (_G :: any)[k] or (getfenv() :: any)[k]
	end
	local chunk = luau.load(source, { debugName = name, environment = fnEnv })
	local result = chunk()
	cache[key] = result
	return result
end

local function fakeRequire(ref)
	if type(ref) == "table" and ref.__name then
		return H.load(ref.__dir, ref.__name)
	end
	error("require inattendu: " .. tostring(ref))
end

local sharedFolder = setmetatable({}, {
	__index = function(_, k)
		return moduleRef("shared", k)
	end,
})

local game = {
	JobId = "test",
	GetService = function(_, name)
		if H.services[name] then
			return H.services[name]
		end
		if name == "ReplicatedStorage" then
			return {
				WaitForChild = function(_, n)
					assert(n == "Shared")
					return sharedFolder
				end,
				FindFirstChild = function()
					return nil -- pas de modèles importés (Assets) hors des tests qui en posent
				end,
			}
		end
		return setmetatable({}, {
			__index = function(_, k)
				if k == "IsServer" then
					return function()
						return H.isServer ~= false
					end
				elseif k == "IsStudio" then
					return function()
						return H.isStudio == true
					end
				end
				return nil
			end,
		})
	end,
	BindToClose = function() end,
}

env = setmetatable({
	game = game,
	workspace = {
		GetServerTimeNow = function()
			return H.now or os.time()
		end,
		GetAttribute = function(_, name)
			return H.workspaceAttributes[name]
		end,
	},
	require = fakeRequire,
	Random = Random,
	task = taskLib,
	warn = function(...)
		if H.verbose then
			print("WARN", ...)
		end
	end,
	typeof = function(v)
		local ok, t = pcall(roblox.typeof or typeof, v)
		return ok and t or type(v)
	end,
}, {
	__index = function(_, k)
		if roblox[k] ~= nil then
			return roblox[k]
		end
		return _G[k]
	end,
})

function H.check(cond, msg)
	if not cond then
		H.failures += 1
		print("ÉCHEC : " .. msg)
	else
		H.passes += 1
	end
end
H.failures = 0
H.passes = 0
H.Random = Random
return H
