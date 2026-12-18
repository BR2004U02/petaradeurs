--[[
	Analytics : petite couche au-dessus d'AnalyticsService (tableaux de bord du
	Creator Dashboard). Tout est protégé : une statistique ne doit jamais casser le jeu.
	- onboarding : étapes du tutoriel (où les nouveaux joueurs décrochent) ;
	- economy : entrées et sorties de Pièces et de Sardines d'or ;
	- funnel : entonnoir d'achat « Boutique » (ouverte -> fenêtre d'achat -> achat) ;
	- custom : fins de partie (mode, classe, victoire), achats Robux (AchatRobux,
	  AchatAnnule), cadeaux, abonnement, etc.
]]

local AnalyticsService = game:GetService("AnalyticsService")
local RunService = game:GetService("RunService")

local Analytics = {}

local function safe(fn: () -> ())
	if RunService:IsStudio() then
		return -- pas de bruit dans les statistiques pendant les tests
	end
	local ok, err = pcall(fn)
	if not ok then
		warn("[Pétaradeurs] Analytics :", err)
	end
end

function Analytics.onboarding(player: Player, step: number, name: string)
	safe(function()
		AnalyticsService:LogOnboardingFunnelStepEvent(player, step, name)
	end)
end

-- flow : "Source" (gagné) ou "Sink" (dépensé) ; transaction : "Gameplay", "Shop", "IAP", "TimedReward", "Onboarding"
function Analytics.economy(
	player: Player,
	flow: string,
	currency: string,
	amount: number,
	balance: number,
	transaction: string,
	sku: string?
)
	if amount <= 0 then
		return
	end
	safe(function()
		AnalyticsService:LogEconomyEvent(
			player,
			(Enum.AnalyticsEconomyFlowType :: any)[flow],
			currency,
			amount,
			balance,
			transaction,
			sku
		)
	end)
end

function Analytics.custom(player: Player, name: string, value: number?, fields: { [string]: any }?)
	safe(function()
		AnalyticsService:LogCustomEvent(player, name, value or 1, fields)
	end)
end

-- Entonnoir d'achat : chaque ouverture de la boutique commence une nouvelle visite.
local FUNNEL_STEPS = { Boutique = 1, Fenetre = 2, Achat = 3 }
local FUNNEL_NAMES = { "Boutique ouverte", "Fenêtre d'achat", "Achat" }
local visits: { [number]: number } = {}

function Analytics.funnel(player: Player, step: string, offer: string?)
	local index = FUNNEL_STEPS[step]
	if not index then
		return
	end
	if index == 1 or not visits[player.UserId] then
		visits[player.UserId] = (visits[player.UserId] or 0) + 1
	end
	local session = player.UserId .. "-" .. visits[player.UserId]
	safe(function()
		AnalyticsService:LogFunnelStepEvent(player, "Boutique", session, index, FUNNEL_NAMES[index], {
			[Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = offer or "",
		})
	end)
end

return Analytics
