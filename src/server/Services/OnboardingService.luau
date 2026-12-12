--[[
	OnboardingService : les 5 premières minutes d'un nouveau joueur (design doc).
	Le contremaître lui fait faire trois gestes sur la Place du Port :
	  1. courir et sauter, 2. tirer sur trois mannequins, 3. entrer dans le cercle JOUER.
	Puis une première partie courte contre des bots faciles. À la fin : niveau 2
	garanti, un chapeau offert, et le Casier s'allume. Les autres onglets du menu
	s'allument un par un sur les parties suivantes (voir Onboarding.unlockedTabs).
	Attribut joueur TutorialStep : 1 à 3 (gestes), 4 (première partie), absent sinon.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Progression = require(Shared.Progression)
local Places = require(Shared.Places)
local DataService = require(script.Parent.DataService)
local ProgressionService = require(script.Parent.ProgressionService)
local Economy = require(script.Parent.Economy)
local Analytics = require(script.Parent.Analytics)

local OnboardingService = {}

local notifyRemote = Net.get("Notify")
local dummyHits: { [Player]: { [Model]: boolean } } = {}

local STEP_NAMES =
	{ "Courir et sauter", "Tirer sur trois mannequins", "Entrer dans le cercle JOUER", "Première partie" }

local function setStep(player: Player, step: number?)
	player:SetAttribute("TutorialStep", step)
	player:SetAttribute("TutorialHits", nil)
	if step and step <= #STEP_NAMES then
		Analytics.onboarding(player, step + 1, STEP_NAMES[step])
	end
end

function OnboardingService.step(player: Player): number?
	local step = player:GetAttribute("TutorialStep")
	return if typeof(step) == "number" then step else nil
end

-- Passe à l'étape suivante si le joueur est bien à l'étape `from`.
function OnboardingService.advance(player: Player, from: number): boolean
	if OnboardingService.step(player) ~= from then
		return false
	end
	setStep(player, from + 1)
	if from + 1 == 4 then
		-- Première partie : bots faciles, partie courte
		player:SetAttribute("ModeChoice", "Premiere")
	end
	return true
end

-- Geste 1, signalé par le client (sans enjeu : seulement l'avancement du tutoriel).
function OnboardingService.moved(player: Player): (boolean, string)
	OnboardingService.advance(player, 1)
	return true, ""
end

-- Geste 2 : appelé par GameService quand un joueur touche un mannequin.
function OnboardingService.dummyHit(player: Player, dummy: Model)
	if OnboardingService.step(player) ~= 2 then
		return
	end
	local hits = dummyHits[player] or {}
	dummyHits[player] = hits
	hits[dummy] = true
	local count = 0
	for _ in hits do
		count += 1
	end
	player:SetAttribute("TutorialHits", math.min(count, 3))
	if count >= 3 then
		dummyHits[player] = nil
		OnboardingService.advance(player, 2)
	end
end

-- Geste 3 : appelé quand le joueur se met prêt (cercle JOUER ou bouton).
-- S'il y entre avant d'avoir fini les gestes, on ne le retient pas : il part jouer.
function OnboardingService.ready(player: Player)
	local step = OnboardingService.step(player)
	if step and step < 3 then
		dummyHits[player] = nil
		player:SetAttribute("TutorialStep", 3)
	end
	OnboardingService.advance(player, 3)
end

function OnboardingService.skip(player: Player): (boolean, string)
	if OnboardingService.step(player) == nil then
		return false, ""
	end
	OnboardingService.finish(player, false)
	return true, "Tutoriel passé. Bonne partie !"
end

-- Fin du tutoriel (après la première partie, ou si le joueur le passe).
function OnboardingService.finish(player: Player, rewarded: boolean)
	local data = DataService.get(player)
	setStep(player, nil)
	if player:GetAttribute("ModeChoice") == "Premiere" then
		player:SetAttribute("ModeChoice", "Chantier")
	end
	if not data or data.tutorialDone then
		return
	end
	DataService.update(player, function(d)
		d.tutorialDone = true
		-- Niveau 2 garanti après la première partie
		if rewarded then
			local need = Progression.xpToNext(1)
			if d.xp < need then
				d.xp = need
			end
		end
	end)
	if rewarded then
		Economy.grant(player, { item = "CasqueApprenti" }, "Bravo, apprenti", "Onboarding")
		notifyRemote:FireClient(player, "Ouvre ton Casier (touche B ou 🎒 Menu) pour mettre ton casque !")
		Analytics.onboarding(player, 6, "Tutoriel terminé")
	end
	ProgressionService.publish(player)
	DataService.saveNow(player)
end

-- Fin de partie (GameService) : la première partie terminée clôt le tutoriel.
function OnboardingService.matchEnded(player: Player, counted: boolean)
	local data = DataService.get(player)
	if data and not data.tutorialDone and counted then
		OnboardingService.finish(player, true)
	end
end

-- Onglets du menu allumés selon le nombre de parties jouées (les autres restent visibles mais verrouillés).
OnboardingService.TabUnlocks = Config.Onboarding.TabUnlocks

function OnboardingService.init()
	DataService.Loaded:Connect(function(player: Player, data: any)
		Analytics.onboarding(player, 1, "Arrivée")
		if not data.tutorialDone and data.stats.matches == 0 then
			if Places.role() == "match" then
				-- Sur un serveur de partie, il arrive pour sa première partie (étape déjà comptée au lobby).
				player:SetAttribute("TutorialStep", 4)
			else
				setStep(player, 1)
			end
		elseif not data.tutorialDone then
			-- Ancien joueur sans tutoriel enregistré : on ne le lui impose pas
			DataService.update(player, function(d)
				d.tutorialDone = true
			end)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		dummyHits[player] = nil
	end)
end

return OnboardingService
