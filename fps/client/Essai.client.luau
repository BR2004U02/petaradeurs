--[[
	Lieu d'essai du système FPS, côté joueur. Tout le combat passe par la
	bibliothèque FPS : Vue (gabarit animé, bras de l'avatar), ModeleArme et Tir.
	Ce script ne fait que brancher les touches, la caméra et l'affichage.

	Touches : 1 fusil · 2 pistolet · clic gauche tirer · clic droit viser · R recharger
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")

local FPS = ReplicatedStorage:WaitForChild("Bibliotheques"):WaitForChild("FPS")
local Vue = require(FPS:WaitForChild("Vue"))
local ModeleArme = require(FPS:WaitForChild("ModeleArme"))
local Tir = require(FPS:WaitForChild("Tir"))
local Donnees = require(ReplicatedStorage:WaitForChild("Essai"):WaitForChild("Armes"))
local Assets = ReplicatedStorage:WaitForChild("Assets")
local reseau = ReplicatedStorage:WaitForChild("EssaiReseau")
local tirRemote = reseau:WaitForChild("Tir") :: RemoteEvent
local changerRemote = reseau:WaitForChild("Changer") :: RemoteEvent
local impactRemote = reseau:WaitForChild("Impact") :: RemoteEvent

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local FOV = 70

----------------------------------------------------------------------
-- Sons
----------------------------------------------------------------------
local function jouer(nom: string)
	local def = Donnees.Sons[nom]
	if not def then
		return
	end
	local s = Instance.new("Sound")
	s.SoundId = def.Id
	s.Volume = def.Volume
	s.PlaybackSpeed = def.Pitch * (1 + (math.random() - 0.5) * 0.06)
	s.Parent = SoundService
	s:Play()
	s.Ended:Once(function()
		s:Destroy()
	end)
end

Vue.configurer({ gabarits = Assets:WaitForChild("Rigs"), jouerSon = jouer })

----------------------------------------------------------------------
-- Affichage : viseur, munitions, marque de touche, aide
----------------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "EssaiFPS"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false

local function texte(nom: string, pos: UDim2, ancre: Vector2, taille: number): TextLabel
	local l = Instance.new("TextLabel")
	l.Name = nom
	l.BackgroundTransparency = 1
	l.Position = pos
	l.AnchorPoint = ancre
	l.Size = UDim2.fromOffset(600, taille + 6)
	l.Font = Enum.Font.FredokaOne
	l.TextSize = taille
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextStrokeTransparency = 0.4
	l.Parent = gui
	return l
end

local viseur = texte("Viseur", UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5), 22)
viseur.Text = "+"
local marque = texte("Marque", UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5), 30)
marque.Text = "×"
marque.TextTransparency = 1
local munitions = texte("Munitions", UDim2.new(1, -20, 1, -20), Vector2.new(1, 1), 34)
munitions.TextXAlignment = Enum.TextXAlignment.Right
local nomArme = texte("Arme", UDim2.new(1, -20, 1, -62), Vector2.new(1, 1), 20)
nomArme.TextXAlignment = Enum.TextXAlignment.Right
local aide = texte("Aide", UDim2.new(0, 20, 0, 70), Vector2.zero, 18)
aide.TextXAlignment = Enum.TextXAlignment.Left
aide.Text = "Système FPS · 1 : fusil · 2 : pistolet · clic gauche : tirer · clic droit : viser · R : recharger"
gui.Parent = player:WaitForChild("PlayerGui")

local marqueJusqua = 0
impactRemote.OnClientEvent:Connect(function(_cible: Model, _degats: number, tete: boolean, tue: boolean)
	marqueJusqua = os.clock() + 0.15
	marque.TextColor3 = if tue
		then Color3.fromRGB(255, 70, 70)
		elseif tete then Color3.fromRGB(255, 220, 60)
		else Color3.new(1, 1, 1)
	jouer(if tete then "Tete" else "Touche")
end)

----------------------------------------------------------------------
-- Arme en main
----------------------------------------------------------------------
local actuelle = Donnees.Ordre[1]
local etats: { [string]: Tir.Etat } = {}
for nom, arme in Donnees.Armes do
	etats[nom] = Tir.nouveau(arme)
end

local rig: Vue.Rig? = nil
local muzzle: Attachment? = nil
local ancrage = CFrame.new()
local detente, viser = false, false
local appuiEnAttente = false -- clic très court (appui et relâche entre deux images)
local visee = 0 -- 0 à 1
local reculPitch, reculYaw, appliquePitch, appliqueYaw = 0, 0, 0, 0
local pas = 0

local function construire()
	if rig then
		Vue.destroy(rig)
		rig = nil
	end
	local personnage = player.Character
	if not personnage then
		return
	end
	local arme = Donnees.Armes[actuelle]
	local source = Assets.Armes:FindFirstChild(arme.Modele)
	source = source and (source:FindFirstChild("Commun") or source)
	if not (source and source:IsA("Model")) then
		warn("[FPS] modèle introuvable : " .. arme.Modele)
		return
	end
	local modele = ModeleArme.preparer(source, arme.Echelle)
	local m = modele.PrimaryPart and modele.PrimaryPart:FindFirstChild("Muzzle")
	muzzle = if m and m:IsA("Attachment") then m else nil
	local r = arme.Rotation or Vector3.zero
	ancrage = CFrame.new(arme.Ancrage) * CFrame.Angles(math.rad(r.X), math.rad(r.Y), math.rad(r.Z))
	rig = Vue.build(arme.Gabarit, modele, CFrame.new(arme.DecalageGabarit), personnage, workspace)
	nomArme.Text = arme.Nom
end

local function changer(nom: string)
	if nom == actuelle or not Donnees.Armes[nom] then
		return
	end
	actuelle = nom
	etats[nom] = Tir.nouveau(Donnees.Armes[nom]) -- le serveur repart aussi d'un chargeur plein
	changerRemote:FireServer(nom)
	construire()
end

player.CharacterAdded:Connect(function(personnage)
	personnage:WaitForChild("RightHand")
	personnage:WaitForChild("LeftHand")
	construire()
end)
if player.Character then
	task.defer(construire)
end

----------------------------------------------------------------------
-- Tir : rayon depuis la caméra, traçante depuis le canon
----------------------------------------------------------------------
local function tracante(de: Vector3, a: Vector3)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.Neon
	p.Color = Color3.fromRGB(255, 220, 120)
	local longueur = (a - de).Magnitude
	p.Size = Vector3.new(0.06, 0.06, longueur)
	p.CFrame = CFrame.lookAt(de, a) * CFrame.new(0, 0, -longueur / 2)
	p.Parent = workspace
	task.delay(0.05, function()
		p:Destroy()
	end)
end

local function dispersee(direction: Vector3, degres: number): Vector3
	if degres <= 0 then
		return direction
	end
	local angle = math.rad(degres) * math.sqrt(math.random())
	local tour = math.random() * math.pi * 2
	local cf = CFrame.lookAt(Vector3.zero, direction)
	return (cf * CFrame.Angles(0, 0, tour) * CFrame.Angles(angle, 0, 0)).LookVector
end

local function tirer(coup: Tir.Coup)
	local arme = Donnees.Armes[actuelle]
	local personnage = player.Character
	local origine = camera.CFrame.Position
	local direction =
		dispersee(camera.CFrame.LookVector, coup.dispersion * (if visee > 0.5 then arme.DispersionVisee or 1 else 1))
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { personnage, if rig then rig.model else nil } :: { Instance }
	local resultat = workspace:Raycast(origine, direction * arme.Portee, params)
	local arrivee = if resultat then resultat.Position else origine + direction * arme.Portee
	local cible: Model? = nil
	local tete = false
	if resultat then
		local modele = resultat.Instance:FindFirstAncestorWhichIsA("Model")
		if modele and modele:GetAttribute("Mannequin") then
			cible = modele
			tete = resultat.Instance.Name == "Head"
		end
	end
	tirRemote:FireServer(origine, direction, cible, tete)
	if rig then
		Vue.shoot(rig)
	end
	jouer(arme.Son)
	tracante(if muzzle then muzzle.WorldPosition else origine, arrivee)
	local k = if visee > 0.5 then arme.ReculVisee or 1 else 1
	reculPitch += coup.reculVertical * k
	reculYaw += coup.reculHorizontal * k
end

----------------------------------------------------------------------
-- Touches
----------------------------------------------------------------------
UserInputService.InputBegan:Connect(function(input, gp)
	if gp then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		detente = true
		appuiEnAttente = true
	elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
		viser = true
	elseif input.KeyCode == Enum.KeyCode.R then
		Tir.recharger(etats[actuelle], os.clock())
	elseif input.KeyCode == Enum.KeyCode.One then
		changer(Donnees.Ordre[1])
	elseif input.KeyCode == Enum.KeyCode.Two then
		changer(Donnees.Ordre[2])
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		detente = false
	elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
		viser = false
	end
end)

----------------------------------------------------------------------
-- Chaque image, après la caméra de Roblox
----------------------------------------------------------------------
RunService:BindToRenderStep("EssaiFPS", Enum.RenderPriority.Camera.Value + 1, function(dt)
	local arme = Donnees.Armes[actuelle]
	local etat = etats[actuelle]
	local t = os.clock()

	-- Tir
	local coup = Tir.detente(etat, t, detente or appuiEnAttente)
	if appuiEnAttente and not detente then
		Tir.detente(etat, t, false) -- le clic est fini : la détente est relâchée
	end
	appuiEnAttente = false
	if coup then
		tirer(coup)
	end

	-- Recul de caméra, appliqué par différence (la caméra Roblox repart du regard).
	local retour = math.exp(-dt / 0.05)
	reculPitch *= retour
	reculYaw *= retour
	local dP, dY = reculPitch - appliquePitch, reculYaw - appliqueYaw
	appliquePitch, appliqueYaw = reculPitch, reculYaw
	camera.CFrame *= CFrame.Angles(math.rad(dP), math.rad(dY), 0)

	-- Visée par la mire
	local cibleVisee = if viser and arme.Visee and not Tir.enRechargement(etat) then 1 else 0
	local vitesseVisee = dt / math.max(arme.DureeVisee or 0.16, 0.01)
	visee = if cibleVisee > visee then math.min(1, visee + vitesseVisee) else math.max(0, visee - vitesseVisee)
	local lisse = visee * visee * (3 - 2 * visee)
	camera.FieldOfView = FOV + ((arme.FovVisee or FOV) - FOV) * lisse
	UserInputService.MouseDeltaSensitivity = 1 - 0.3 * lisse
	viseur.TextTransparency = lisse

	-- Arme : devant la caméra, balancement des pas, œil derrière la mire en visant.
	if rig then
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		local vitesse = if humanoid then humanoid.MoveDirection.Magnitude else 0
		pas += dt * 9 * vitesse
		local amplitude = 0.05 * vitesse * (1 - 0.8 * lisse)
		local balance = CFrame.new(math.sin(pas) * amplitude, math.abs(math.cos(pas)) * amplitude, 0)
		local place = ancrage
		if arme.Mire and lisse > 0 then
			local mire = Vue.restWeapon(rig) * (arme.Mire * arme.Echelle)
			place = ancrage:Lerp(CFrame.new(-mire + Vector3.new(0, 0, -(arme.DistanceMire or 0.4))), lisse)
		end
		Vue.pose(rig, camera.CFrame * place * balance)
		local avance = Tir.avancementRechargement(etat, t)
		Vue.setReloading(rig, avance ~= nil, (arme.Rechargement or 1.5) * (1 - (avance or 0)))
	end

	-- Affichage
	munitions.Text = if Tir.enRechargement(etat)
		then "Rechargement…"
		else string.format("%d / %d", etat.balles or 0, arme.Chargeur or 0)
	marque.TextTransparency = if t < marqueJusqua then 0 else 1
end)
