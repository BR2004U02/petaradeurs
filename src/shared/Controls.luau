--[[
	Controls : registre unique des actions du joueur et de leurs touches.

	C'est la seule liste à toucher pour ajouter une action (ex. une grenade) :
	le client lit ce registre pour brancher les touches (Controllers/Input) et
	l'onglet Réglages > Commandes l'affiche tout seul, avec ses boutons pour
	changer la touche. Voir docs/AJOUTER-UNE-FONCTIONNALITE.md.

	Chaque action a trois emplacements (« slots ») :
	  k1 : touche principale (clavier ou bouton de souris)
	  k2 : touche secondaire (clavier ou bouton de souris)
	  g  : bouton de manette
	Les touches sont des noms d'Enum.KeyCode (« E », « LeftShift »…) ou
	« MouseButton1/2/3 ». "" veut dire « aucune touche ».

	Le joueur ne sauvegarde que ce qu'il a changé (Controls.diff) ; le serveur
	nettoie ce qu'il reçoit avec Controls.sanitize avant de l'écrire.
]]

local Controls = {}

export type Action = {
	Id: string,
	Name: string, -- affiché dans l'onglet Commandes (traduit par Lang)
	Category: string, -- une de Controls.Categories
	Keys: { string }, -- touches clavier par défaut (k1, k2)
	Gamepad: string?, -- bouton de manette par défaut
	Hold: boolean?, -- true : l'action reçoit aussi le relâchement (tir, sprint)
}

export type Binding = { k1: string, k2: string, g: string }
export type Binds = { [string]: Binding }

Controls.Slots = { "k1", "k2", "g" }
Controls.Categories = { "Combat", "Déplacement", "Interface" }

Controls.Actions = {
	{ Id = "Fire", Name = "Tirer", Category = "Combat", Keys = { "MouseButton1" }, Gamepad = "ButtonR2", Hold = true },
	{
		Id = "Aim",
		Name = "Viser à la lunette",
		Category = "Combat",
		Keys = { "MouseButton2" },
		Gamepad = "ButtonL2",
		Hold = true,
	},
	{ Id = "Reload", Name = "Recharger", Category = "Combat", Keys = { "R" }, Gamepad = "DPadDown" },
	{ Id = "Ability", Name = "Capacité spéciale", Category = "Combat", Keys = { "E", "Q" }, Gamepad = "ButtonL1" },
	{ Id = "Melee", Name = "Corps à corps", Category = "Combat", Keys = { "F", "V" }, Gamepad = "ButtonR1" },
	{
		Id = "Jump",
		Name = "Sauter (deux fois : double saut)",
		Category = "Déplacement",
		Keys = { "Space" },
		Gamepad = "ButtonA",
	},
	{
		Id = "Sprint",
		Name = "Sprinter",
		Category = "Déplacement",
		Keys = { "LeftShift" },
		Gamepad = "ButtonL3",
		Hold = true,
	},
	{ Id = "Slide", Name = "Glissade", Category = "Déplacement", Keys = { "C", "LeftControl" }, Gamepad = "ButtonB" },
	{ Id = "Ready", Name = "JOUER (au lobby)", Category = "Interface", Keys = { "Return" }, Gamepad = "ButtonX" },
	{ Id = "ClassMenu", Name = "Choix de la classe", Category = "Interface", Keys = { "M" }, Gamepad = "DPadUp" },
	{
		Id = "Menu",
		Name = "Menu (Casier, Boutique, Groupe…)",
		Category = "Interface",
		Keys = { "B" },
		Gamepad = "ButtonY",
	},
	{ Id = "QuickChat", Name = "Messages rapides", Category = "Interface", Keys = { "T" }, Gamepad = "DPadLeft" },
	{ Id = "Ping", Name = "Signaler un endroit", Category = "Interface", Keys = { "G" }, Gamepad = "DPadRight" },
	{ Id = "Perf", Name = "Afficher FPS et ping", Category = "Interface", Keys = { "F3" } },
	{ Id = "Admin", Name = "Menu admin (Studio)", Category = "Interface", Keys = { "F5" } },
} :: { Action }

-- Touches que le joueur ne peut pas prendre : déplacements, chiffres des classes
-- et des messages rapides, touches de Roblox (menu, chat, console, classement).
Controls.Reserved = {
	W = true,
	A = true,
	S = true,
	D = true,
	Up = true,
	Down = true,
	Left = true,
	Right = true,
	One = true,
	Two = true,
	Three = true,
	Four = true,
	Five = true,
	Six = true,
	Escape = true,
	Slash = true,
	Tab = true,
	Backquote = true,
	Backspace = true,
	F9 = true,
	F11 = true,
	F12 = true,
	Unknown = true,
}

Controls.GamepadButtons = {
	"ButtonA",
	"ButtonB",
	"ButtonX",
	"ButtonY",
	"ButtonL1",
	"ButtonR1",
	"ButtonL2",
	"ButtonR2",
	"ButtonL3",
	"ButtonR3",
	"DPadUp",
	"DPadDown",
	"DPadLeft",
	"DPadRight",
}

-- Noms affichés des touches qui ne sont pas une simple lettre (traduits par Lang).
Controls.KeyNames = {
	MouseButton1 = "Clic gauche",
	MouseButton2 = "Clic droit",
	MouseButton3 = "Clic molette",
	Space = "Espace",
	Return = "Entrée",
	LeftShift = "Maj gauche",
	RightShift = "Maj droite",
	LeftControl = "Ctrl gauche",
	RightControl = "Ctrl droit",
	LeftAlt = "Alt gauche",
	RightAlt = "Alt droit",
	CapsLock = "Verr. maj",
	Delete = "Suppr",
	Insert = "Inser",
	Home = "Début",
	End = "Fin",
	PageUp = "Page haut",
	PageDown = "Page bas",
	KeypadEnter = "Entrée (pavé)",
	ButtonA = "A",
	ButtonB = "B",
	ButtonX = "X",
	ButtonY = "Y",
	ButtonL1 = "LB",
	ButtonR1 = "RB",
	ButtonL2 = "LT",
	ButtonR2 = "RT",
	ButtonL3 = "L3",
	ButtonR3 = "R3",
	DPadUp = "Croix ↑",
	DPadDown = "Croix ↓",
	DPadLeft = "Croix ←",
	DPadRight = "Croix →",
}

local byId: { [string]: Action } = {}
for _, action in Controls.Actions do
	byId[action.Id] = action
end

local gamepadSet: { [string]: boolean } = {}
for _, name in Controls.GamepadButtons do
	gamepadSet[name] = true
end

-- Touches que les contrôles de Roblox gèrent déjà eux-mêmes : on ne les prend pas
-- (le saut sur Espace et sur A de la manette garde le saut maintenu de Roblox ;
-- Roblox réécrit Humanoid.Jump à chaque image, un saut forcé d'ailleurs serait perdu).
Controls.RobloxDefaults = { Jump = { Space = true, ButtonA = true } }

function Controls.robloxHandles(id: string, name: string): boolean
	local keys = Controls.RobloxDefaults[id]
	return keys ~= nil and keys[name] == true
end

function Controls.get(id: string): Action?
	return byId[id]
end

function Controls.slotKind(slot: string): string
	return if slot == "g" then "gamepad" else "keyboard"
end

local function isKeyCode(name: string): boolean
	local ok, value = pcall(function()
		return (Enum.KeyCode :: any)[name]
	end)
	return ok and value ~= nil
end

-- Vrai si cette touche peut aller dans ce slot.
function Controls.allowed(slot: string, name: any): boolean
	if typeof(name) ~= "string" then
		return false
	end
	if name == "" then
		return true
	end
	if #name > 24 or Controls.Reserved[name] then
		return false
	end
	if slot == "g" then
		return gamepadSet[name] == true
	end
	if slot ~= "k1" and slot ~= "k2" then
		return false
	end
	if name == "MouseButton1" or name == "MouseButton2" or name == "MouseButton3" then
		return true
	end
	return not gamepadSet[name] and not name:find("^Thumbstick") and not name:find("^Button") and isKeyCode(name)
end

function Controls.default(id: string): Binding
	local action = byId[id]
	return {
		k1 = action and action.Keys[1] or "",
		k2 = action and action.Keys[2] or "",
		g = action and action.Gamepad or "",
	}
end

-- Garde uniquement les changements valides, pour les actions connues.
function Controls.sanitize(saved: any): { [string]: { [string]: string } }
	local out = {}
	if typeof(saved) ~= "table" then
		return out
	end
	for id, binding in saved do
		if typeof(id) == "string" and byId[id] and typeof(binding) == "table" then
			local default = Controls.default(id)
			local entry = {}
			local any = false
			for _, slot in Controls.Slots do
				local name = binding[slot]
				if name ~= nil and Controls.allowed(slot, name) and name ~= (default :: any)[slot] then
					entry[slot] = name
					any = true
				end
			end
			if any then
				out[id] = entry
			end
		end
	end
	return out
end

-- Touches de chaque action : défauts + changements du joueur.
function Controls.resolve(saved: any): Binds
	local clean = Controls.sanitize(saved)
	local binds: Binds = {}
	for _, action in Controls.Actions do
		local b = Controls.default(action.Id)
		local change = clean[action.Id]
		if change then
			for slot, name in change do
				(b :: any)[slot] = name
			end
		end
		binds[action.Id] = b
	end
	return binds
end

-- Ce qu'il faut sauvegarder : seulement ce qui diffère des défauts.
function Controls.diff(binds: Binds): { [string]: { [string]: string } }
	return Controls.sanitize(binds)
end

-- Donne une touche à une action. Si une autre action l'avait déjà (même sorte
-- de slot : clavier ou manette), elle récupère l'ancienne touche de celle-ci :
-- on échange, comme dans la plupart des jeux. Renvoie l'action qui a perdu la
-- touche (ou nil).
function Controls.assign(binds: Binds, id: string, slot: string, name: string): string?
	local binding = binds[id]
	if not binding or not Controls.allowed(slot, name) then
		return nil
	end
	local previous = (binding :: any)[slot]
	if previous == name then
		return nil
	end
	local kind = Controls.slotKind(slot)
	local swapped: string? = nil
	if name ~= "" then
		for otherId, other in binds do
			for _, otherSlot in Controls.Slots do
				if Controls.slotKind(otherSlot) == kind and (other :: any)[otherSlot] == name then
					if otherId == id then
						-- L'action avait déjà cette touche dans son autre slot : on la déplace.
						(other :: any)[otherSlot] = previous
					else
						(other :: any)[otherSlot] = previous
						swapped = otherId
					end
				end
			end
		end
	end
	(binding :: any)[slot] = name
	return swapped
end

-- Nom affiché d'une touche (le client remplace les lettres par celles du
-- clavier du joueur, ex. AZERTY).
function Controls.keyName(name: string): string
	if name == "" then
		return "—"
	end
	return Controls.KeyNames[name] or name
end

return Controls
