-- Bibliothèque Bras (bibliotheques/Bras/IK) : cinématique inverse à deux os.
-- Le coude est à la bonne distance, plie du côté du pôle, et le bras ne s'étire jamais.
local H = require("./harness")
local check = H.check
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local env = setmetatable({ Vector3 = roblox.Vector3, CFrame = roblox.CFrame }, { __index = _G })
local IK = luau.load(fs.readFile("bibliotheques/Bras/IK.luau"), { environment = env })()
local V = roblox.Vector3.new

local function near(a, b, eps)
	return math.abs(a - b) <= (eps or 1e-3)
end

local epaule, l1, l2 = V(0, 0, 0), 1, 1.2
local pole = V(0, -1, 0)

-- Cible atteignable : coude à l1 de l'épaule et l2 de la cible, plié vers le bas.
local cible = V(0.3, 0.2, -1.6)
local coude, bout = IK.deuxOs(epaule, cible, l1, l2, pole)
check(near((coude - epaule).Magnitude, l1), "os 1 de la bonne longueur")
check(near((bout - coude).Magnitude, l2), "os 2 de la bonne longueur")
check(near((bout - cible).Magnitude, 0), "cible atteinte")
local milieu = (epaule + cible) / 2
check(coude.Y < milieu.Y, "le coude plie du côté du pôle")

-- Cible trop loin : bras tendu dans sa direction, sans étirement.
coude, bout = IK.deuxOs(epaule, V(0, 0, -10), l1, l2, pole)
check(near((bout - epaule).Magnitude, l1 + l2, 1e-2), "bras tendu au plus loin")
check(near((coude - epaule).Magnitude, l1) and near((bout - coude).Magnitude, l2), "pas d'étirement")
check(bout.Z < -2, "le bras vise la cible")

-- Cible trop près : le bras ne se retourne pas à travers l'épaule.
coude, bout = IK.deuxOs(epaule, V(0, 0, -0.05), l1, l2, pole)
check(near((coude - epaule).Magnitude, l1) and near((bout - coude).Magnitude, l2), "bras replié sans casser")

-- Pôle aligné avec le bras : un coude valide quand même.
coude = IK.deuxOs(epaule, V(0, -1.5, 0), l1, l2, V(0, -1, 0))
check(coude.X == coude.X and near((coude - epaule).Magnitude, l1), "pôle dans l'axe géré")

-- Repère d'un os : Y va du bas vers le haut, orthonormé.
local r = IK.repereOs(V(0, 1, 0), V(0, 0, -1), V(1, 0, 0))
local y = r.UpVector
check(near(y:Dot(V(0, 1, 1).Unit), 1), "axe Y de l'os vers le haut de l'os")
check(near(r.RightVector:Dot(y), 0), "repère orthogonal")

print(string.format("%d vérifications, %d échecs", H.passes, H.failures))
require("@lune/process").exit(if H.failures == 0 then 0 else 1)
