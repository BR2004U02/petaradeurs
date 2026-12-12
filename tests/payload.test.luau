-- Tests de la logique de la Bétonnière (avancée, recul, points de passage, gagnant).
local H = require("./harness")
local check = H.check
local Vector3 = require("@lune/roblox").Vector3
H.overrides.Net = {
	gameState = function()
		return { SetAttribute = function() end }
	end,
}
local Config = H.load("shared", "Config")
local Payload = H.load("server/Services", "PayloadMode")
local P = Config.Payload
local total = 300

check(Payload.advance(0, 0, total, 1, 0, 0, 1) == P.Speed, "un pousseur avance à la vitesse de base")
local three = Payload.advance(0, 0, total, 3, 0, 0, 1)
check(math.abs(three - P.Speed * (1 + 2 * P.ExtraPusherBonus)) < 1e-6, "trois pousseurs vont plus vite")
check(Payload.advance(0, 0, total, 6, 0, 0, 1) == three, "bonus plafonné à 3 pousseurs")
check(Payload.advance(50, 0, total, 2, 1, 0, 1) == 50, "un défenseur bloque")
check(Payload.advance(50, 0, total, 0, 0, P.RollbackDelay - 1, 1) == 50, "pas de recul tout de suite")
check(Payload.advance(50, 0, total, 0, 0, P.RollbackDelay, 1) == 50 - P.RollbackSpeed, "recul après le délai")
check(Payload.advance(100.5, 100, total, 0, 0, 60, 1) == 100, "jamais en deçà du point de passage")
check(Payload.advance(299, 0, total, 3, 0, 0, 1) == total, "s'arrête au bout")

check(Payload.checkpointFor(50, total) == 0, "avant le premier point")
check(math.abs(Payload.checkpointFor(150, total) - 100) < 1e-6, "premier point de passage")
check(math.abs(Payload.checkpointFor(250, total) - 200) < 1e-6, "deuxième point de passage")

check(
	Payload.winnerOf({ Rouge = { progress = 0.6, time = 300 }, Bleu = { progress = 0.4, time = 300 } }) == "Rouge",
	"plus loin gagne"
)
check(
	Payload.winnerOf({ Rouge = { progress = 1, time = 200 }, Bleu = { progress = 1, time = 180 } }) == "Bleu",
	"les deux au bout : le plus rapide"
)
check(
	Payload.winnerOf({ Rouge = { progress = 0.5, time = 300 }, Bleu = { progress = 0.5, time = 300 } }) == nil,
	"égalité"
)
check(Payload.winnerOf({ Rouge = { progress = 0.5, time = 300 } }) == nil, "une seule manche jouée")

-- Le chemin de Port-Frites est symétrique et assez long pour une manche
local path = {
	Vector3.new(-122, 0, 0),
	Vector3.new(-108, 0, 0),
	Vector3.new(-95, 0, -15),
	Vector3.new(-80, 0, 0),
	Vector3.new(-50, 0, 0),
	Vector3.new(-28, 0, -12),
	Vector3.new(-15, 0, -15),
	Vector3.new(0, 0, -7),
}
local length = 0
for i = 2, #path do
	length += (path[i] - path[i - 1]).Magnitude
end
length *= 2
local soloTime = length / P.Speed
print(string.format("chemin %.0f studs, %.0f s avec un pousseur", length, soloTime))
check(soloTime < P.RoundDuration and soloTime > P.RoundDuration * 0.35, "durée de poussée cohérente avec la manche")

print(string.format("%d vérifications, %d échecs", H.passes, H.failures))
require("@lune/process").exit(if H.failures == 0 then 0 else 1)
