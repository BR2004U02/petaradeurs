-- Découpe le paquet XSF (.rbxmx) en arborescence Rojo : dossiers simples -> répertoires,
-- modules -> .luau, le reste -> .rbxm. Usage : lune run tools/decouper_xsf.luau <paquet.rbxmx> <sortie>
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local process = require("@lune/process")

local source, sortie = process.args[1], process.args[2]
local modele = roblox.deserializeModel(fs.readFile(source))
local racine = modele[1]

local function propre(inst)
	local attrs = inst:GetAttributes()
	if next(attrs) ~= nil then
		return false
	end
	if #inst:GetTags() > 0 then
		return false
	end
	return true
end

local function nomFichier(n)
	return (string.gsub(n, '[<>:"/\\|%?%*]', "_"))
end

local stats = { dossiers = 0, scripts = 0, modeles = 0 }
local function ecrire(inst, chemin)
	local nom = nomFichier(inst.Name)
	local c = inst.ClassName
	local enfants = inst:GetChildren()
	if c == "Folder" and propre(inst) then
		fs.writeDir(chemin .. "/" .. nom)
		stats.dossiers += 1
		local vus = {}
		for _, e in enfants do
			if vus[e.Name] then
				error("doublon " .. chemin .. "/" .. e.Name)
			end
			vus[e.Name] = true
			ecrire(e, chemin .. "/" .. nom)
		end
		return
	end
	local estScript = c == "ModuleScript" or c == "Script" or c == "LocalScript"
	if c == "ModuleScript" and #enfants == 0 and propre(inst) then
		local ext = if c == "ModuleScript" then ".luau" elseif c == "LocalScript" then ".client.luau" else ".server.luau"
		fs.writeFile(chemin .. "/" .. nom .. ext, inst.Source)
		stats.scripts += 1
		return
	end
	fs.writeFile(chemin .. "/" .. nom .. ".rbxm", roblox.serializeModel({ inst }))
	stats.modeles += 1
end

if fs.isDir(sortie) then
	fs.removeDir(sortie)
end
fs.writeDir(sortie)
for _, service in racine:GetChildren() do
	fs.writeDir(sortie .. "/" .. service.Name)
	for _, e in service:GetChildren() do
		ecrire(e, sortie .. "/" .. service.Name)
	end
end
print(stats)
