-- XSF Theme
--
-- Colours, fonts and animation speed for every XSF screen: the HUD, hotbar,
-- loadout screen, settings menu, death screen and touch buttons.
--
-- Pick a preset below, or change single colours in Overrides. The screens
-- themselves are ScreenGuis in this folder (XSF.UI): open one, select any
-- element and change it in Properties like any other GUI.
--
-- How the two work together: an element whose colour or font you never
-- touched follows the Theme. Once you change it in Properties, your value
-- stays, whatever the Theme says.
local Theme = {}

-- "Tactical" | "Arcade" | "Military" | "Minimal"
Theme.Preset = "Tactical"

-- single changes on top of the preset, for example
--   Colors = { Amber = Color3.fromRGB(255, 200, 40) },
--   Fonts = { Display = Font.new("rbxasset://fonts/families/Bangers.json") },
Theme.Overrides = {
	Colors = {},
	Fonts = {},
}

-- 1 is normal, 0.5 twice as fast, 0 turns XSF's UI animations off
Theme.AnimationSpeed = 1

local function rgb(r: number, g: number, b: number) return Color3.fromRGB(r, g, b) end
local function font(family: string, weight: Enum.FontWeight?)
	return Font.new("rbxasset://fonts/families/" .. family .. ".json", weight or Enum.FontWeight.Regular)
end

-- What each colour is for:
--   Bone   main text and bright lines       Dim    secondary text
--   Faint  hints, empty bars                Ink    darkest backgrounds
--   Panel  menu and card backgrounds        Line   borders and dividers
--   Amber  warnings, low ammo, highlights   Red    damage, danger, kills
--   Green  good, ready, owned
-- Fonts: Display (titles, weapon names), DisplayBold (big numbers),
-- Mono (small labels and readouts), Body (longer text in menus)
Theme.Presets = {
	-- the XSF look: warm off white on near black, amber accents
	Tactical = {
		Colors = {
			Bone = rgb(233, 229, 219), Dim = rgb(154, 150, 141), Faint = rgb(96, 94, 89),
			Ink = rgb(12, 12, 11), Panel = rgb(20, 20, 18), Line = rgb(62, 61, 57),
			Amber = rgb(232, 168, 58), Red = rgb(212, 64, 50), Green = rgb(120, 196, 120),
		},
		Fonts = {
			Display = font("Oswald", Enum.FontWeight.SemiBold), DisplayBold = font("Oswald", Enum.FontWeight.Bold),
			Mono = font("RobotoMono", Enum.FontWeight.Medium), Body = font("GothamSSm", Enum.FontWeight.Medium),
		},
	},
	-- bright and bold, for casual shooters
	Arcade = {
		Colors = {
			Bone = rgb(255, 255, 255), Dim = rgb(190, 205, 230), Faint = rgb(110, 125, 160),
			Ink = rgb(10, 12, 28), Panel = rgb(22, 26, 56), Line = rgb(70, 82, 140),
			Amber = rgb(255, 214, 10), Red = rgb(255, 64, 96), Green = rgb(60, 230, 140),
		},
		Fonts = {
			Display = font("FredokaOne"), DisplayBold = font("FredokaOne"),
			Mono = font("Montserrat", Enum.FontWeight.Bold), Body = font("Montserrat", Enum.FontWeight.Medium),
		},
	},
	-- olive and khaki, stencil-like headings
	Military = {
		Colors = {
			Bone = rgb(222, 216, 188), Dim = rgb(160, 156, 128), Faint = rgb(104, 104, 82),
			Ink = rgb(16, 18, 12), Panel = rgb(30, 34, 24), Line = rgb(74, 80, 58),
			Amber = rgb(214, 180, 70), Red = rgb(190, 70, 50), Green = rgb(140, 180, 90),
		},
		Fonts = {
			Display = font("Michroma"), DisplayBold = font("Michroma"),
			Mono = font("RobotoMono", Enum.FontWeight.Medium), Body = font("SourceSansPro", Enum.FontWeight.SemiBold),
		},
	},
	-- plain white on black, thin type, nothing loud
	Minimal = {
		Colors = {
			Bone = rgb(245, 245, 245), Dim = rgb(170, 170, 170), Faint = rgb(100, 100, 100),
			Ink = rgb(8, 8, 8), Panel = rgb(18, 18, 18), Line = rgb(52, 52, 52),
			Amber = rgb(240, 240, 240), Red = rgb(230, 80, 80), Green = rgb(200, 200, 200),
		},
		Fonts = {
			Display = font("GothamSSm", Enum.FontWeight.Medium), DisplayBold = font("GothamSSm", Enum.FontWeight.Bold),
			Mono = font("RobotoMono"), Body = font("GothamSSm"),
		},
	},
}

return Theme
