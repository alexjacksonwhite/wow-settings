-- Cull/colors.lua
-- The one place a color is defined. Modules read CullColors.<name>; add a name here before using a new color.
-- Colors are { r, g, b } or { r, g, b, a } tables of 0 to 1 values, so unpack(color) feeds any Set*Color call.

local HEX_BASE = 16
local BYTE_MAX = 255

-- "#RRGGBB" to a { r, g, b } table.
local function HexColor(hex)
  local r, g, b = hex:match("^#(%x%x)(%x%x)(%x%x)$")
  return { tonumber(r, HEX_BASE) / BYTE_MAX, tonumber(g, HEX_BASE) / BYTE_MAX, tonumber(b, HEX_BASE) / BYTE_MAX }
end

function CullColorAlpha(color, alpha)
  return { color[1], color[2], color[3], alpha }
end

CullColors = {
  -- Palette
  red = HexColor("#FF0000"),
  green = HexColor("#64BE28"),
  plum = HexColor("#94008C"),
  azure = HexColor("#0063E0"),
  sky = HexColor("#1A85FF"),
  ice = HexColor("#4DC9FF"),
  bronze = HexColor("#664A2B"),
  gold = HexColor("#FFD100"),
  silver = HexColor("#CCCCCC"),
  white = HexColor("#FFFFFF"),
  black = HexColor("#000000"),
  gray = { 0.6, 0.6, 0.6 },

  -- Chat lines and inline text
  prefix = HexColor("#33FF99"),
  warn = HexColor("#FFCC00"),
  alert = HexColor("#FF6600"),
  error = HexColor("#FF6060"),
  highlight = HexColor("#FF8C40"),
  link = HexColor("#00CCFF"),
  dim = HexColor("#808080"),

  -- Cheatsheet text
  sheetLink = { 0.6, 0.8, 1 },
  sheetAbility = { 0.62, 0.62, 0.68 },
  sheetBody = { 0.88, 0.88, 0.88 },
  sheetImportant = { 1, 0.55, 0.25 },

  -- Combat and rested notices
  combatEnter = { 0.9, 0.3, 0.3 },
  combatLeave = { 1, 0.85, 0.55 },
  restedEnter = { 0.6, 0.75, 1 },

  -- Old XP bar under the portrait
  xpBar = { 0.62, 0.2, 0.86 },
  xpBarRested = { 0.2, 0.55, 0.95 },

  -- Translucent blacks
  shadow = { 0, 0, 0, 0.75 },
  editBackdrop = { 0, 0, 0, 0.9 },
  xpBarBg = { 0, 0, 0, 0.6 },

  -- Chat edit box border
  editBorder = { 0.3, 0.3, 0.3 },

  -- Bars: lines and ticks drawn over a fill, unlock handle
  barLine = { 1, 1, 1, 0.9 },
  unlockHandle = { 0.2, 1, 0.6 },

  -- Cast bars
  cast = { 1, 0.7, 0 },
  castChannel = { 0.35, 0.85, 0.4 },
  castFlash = { 0.1, 1, 0.2 },
  castFailed = { 0.8, 0.2, 0.2 },
  castTrack = { 0.24, 0.17, 0.02, 0.9 },

  -- Swing bars
  swingMelee = { 0.72, 0.52, 0.40 },
  swingRanged = { 0.41, 0.75, 0.12 },
  swingSlotTrack = { 0.2, 0.11, 0.06, 0.9 },

  -- Resource bars
  mana = { 0.2, 0.5, 0.9 },
  manaCost = { 0.75, 0.88, 1, 0.65 },
  powerShortfall = { 1, 0.75, 0.25, 0.6 },
  resourceEmpty = { 0.1, 0.05, 0.12, 0.9 },
  resource = {
    combo = { 0.878, 0.176, 0.180 },
    chi = { 0.024, 0.741, 0.784 },
    runes = { 0.55, 0.75, 0.95 },
    stagger = { 0.52, 1.0, 0.52 },
    vengeance = { 0.341, 0.063, 0.459 },
    devourer = { 0.50, 0.25, 0.80 },
    maelstromWeapon = { 0.0, 0.5, 1.0 },
    tipOfTheSpear = { 0.6, 0.8, 0.2 },
    icicles = { 0.020, 0.714, 0.910 },
  },

  -- Death knight rune colors, by specialization ID
  rune = {
    [250] = { 1, 0.2, 0.3 },
    [251] = { 0, 0.6, 1 },
    [252] = { 0.1, 1, 0.1 },
  },

  -- Cursor ring, by specialization ID
  spec = {
    -- Death Knight
    [250]  = {0.77, 0.12, 0.23}, -- Blood        (dark red)
    [251]  = {0.50, 0.85, 1.00}, -- Frost        (ice blue)
    [252]  = {0.33, 0.70, 0.36}, -- Unholy       (sickly green)
    -- Demon Hunter
    [577]  = {0.64, 0.19, 0.79}, -- Havoc        (fel purple)
    [581]  = {0.40, 0.20, 0.50}, -- Vengeance    (dark purple)
    -- Druid
    [102]  = {0.50, 0.30, 0.80}, -- Balance      (moon purple)
    [103]  = {1.00, 0.49, 0.04}, -- Feral        (cat orange)
    [104]  = {0.55, 0.35, 0.17}, -- Guardian     (bear brown)
    [105]  = {0.30, 0.85, 0.45}, -- Restoration  (leaf green)
    -- Evoker
    [1467] = {0.80, 0.30, 0.20}, -- Devastation  (red bronze)
    [1468] = {0.20, 0.70, 0.45}, -- Preservation (emerald)
    [1473] = {0.95, 0.75, 0.30}, -- Augmentation (bronze)
    -- Hunter
    [253]  = {0.67, 0.50, 0.30}, -- Beast Mastery (pelt brown)
    [254]  = {0.67, 0.83, 0.45}, -- Marksmanship  (sage)
    [255]  = {0.85, 0.55, 0.20}, -- Survival      (amber)
    -- Mage
    [62]   = {0.40, 0.30, 0.85}, -- Arcane       (arcane purple)
    [63]   = {1.00, 0.40, 0.10}, -- Fire         (flame orange)
    [64]   = {0.45, 0.85, 1.00}, -- Frost        (ice blue)
    -- Monk
    [268]  = {0.30, 0.55, 0.30}, -- Brewmaster   (jade)
    [269]  = {0.00, 1.00, 0.60}, -- Windwalker   (chi green)
    [270]  = {0.30, 0.80, 0.65}, -- Mistweaver   (mist teal)
    -- Paladin
    [65]   = {1.00, 0.85, 0.30}, -- Holy         (gold)
    [66]   = {0.75, 0.75, 0.78}, -- Protection   (silver)
    [70]   = {0.95, 0.20, 0.10}, -- Retribution  (crusader red)
    -- Priest
    [256]  = {0.95, 0.95, 0.85}, -- Discipline   (pale gold)
    [257]  = {1.00, 1.00, 1.00}, -- Holy         (white)
    [258]  = {0.45, 0.20, 0.65}, -- Shadow       (void purple)
    -- Rogue
    [259]  = {0.20, 0.55, 0.30}, -- Assassination (poison green)
    [260]  = {0.95, 0.75, 0.30}, -- Outlaw        (doubloon gold)
    [261]  = {0.40, 0.20, 0.55}, -- Subtlety      (shadow purple)
    -- Shaman
    [262]  = {0.95, 0.50, 0.10}, -- Elemental    (lava orange)
    [263]  = {0.20, 0.45, 0.95}, -- Enhancement  (lightning blue)
    [264]  = {0.20, 0.70, 0.85}, -- Restoration  (water teal)
    -- Warlock
    [265]  = {0.40, 0.80, 0.30}, -- Affliction   (corruption green)
    [266]  = {0.80, 0.20, 0.20}, -- Demonology   (felblood red)
    [267]  = {1.00, 0.50, 0.10}, -- Destruction  (fire orange)
    -- Warrior
    [71]   = {0.78, 0.10, 0.10}, -- Arms         (blood red)
    [72]   = {1.00, 0.85, 0.20}, -- Fury         (rage yellow)
    [73]   = {0.70, 0.50, 0.25}, -- Protection   (shield bronze)
  },
}

-- "|cffRRGGBB" escape that starts colored chat text.
function ColorCode(color)
  return string.format("|cff%02x%02x%02x",
    math.floor(color[1] * BYTE_MAX + 0.5), math.floor(color[2] * BYTE_MAX + 0.5), math.floor(color[3] * BYTE_MAX + 0.5))
end
-- GENERATED, edit src/modules/colors.lua
