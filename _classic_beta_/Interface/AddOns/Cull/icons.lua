-- Cull icons: every icon the addon draws, named once.
--
-- The journal flag set is Blizzard's own vocabulary. Blizzard_EncounterJournal.lua maps each
-- Enum.JournalEncounterIconFlags value to an "icons_16x16_*" atlas, and its comment there
-- warns that some of those atlases are speculative and may not exist yet, so
-- EncounterJournal_SetFlagIcon checks GetAtlasExists and otherwise indexes the UI-EJ-ICONS
-- sprite sheet. We do the same, which is why nothing here is a constant string: every icon
-- resolves through Markup or SetTexture, and degrades instead of rendering broken art.
--
-- Journal names are lower case and match what the guides call them, so a dispel school read
-- off a guide ("magic", "poison", "enrage") is already a valid key.

CullIcons = CullIcons or {}

local ICON_SIZE = 14

-- The pre-atlas journal sprite sheet, still the fallback for any flag whose atlas is missing.
local SHEET = "Interface\\EncounterJournal\\UI-EJ-ICONS"
local SHEET_WIDTH, SHEET_HEIGHT = 256, 64
local CELL_SIZE = 32
local SHEET_COLUMNS = SHEET_WIDTH / CELL_SIZE

-- atlas: preferred art. cell: journal sheet index, used when the atlas is missing.
-- texture: a plain texture path. fallback: text to render when there is no art at all.
--
-- Cell numbers are Blizzard's flag order: it walks the enum from its minimum and doubles,
-- so the Nth flag is the Nth cell. This is that walk, written out.
local ICONS = {
  tank = { atlas = "icons_16x16_tank", cell = 0 },
  dps = { atlas = "icons_16x16_damage", cell = 1 },
  healer = { atlas = "icons_16x16_heal", cell = 2 },
  heroic = { atlas = "icons_16x16_heroic", cell = 3 },
  deadly = { atlas = "icons_16x16_deadly", cell = 4 },
  important = { atlas = "icons_16x16_important", cell = 5 },
  interrupt = { atlas = "icons_16x16_interrupt", cell = 6 },
  magic = { atlas = "icons_16x16_magic", cell = 7 },
  curse = { atlas = "icons_16x16_curse", cell = 8 },
  poison = { atlas = "icons_16x16_poison", cell = 9 },
  disease = { atlas = "icons_16x16_disease", cell = 10 },
  enrage = { atlas = "icons_16x16_enrage", cell = 11 },
  mythic = { atlas = "icons_16x16_mythic", cell = 12 },
  bleed = { atlas = "icons_16x16_bleed", cell = 13 },

  -- Section headers are raid target markers, the one vocabulary every group already reads
  -- without being taught: 8 is "kill this", 7 is "the pack", 1 marks the aside. Keeping the
  -- markers out of row interiors is what stops two icon families sharing a line.
  boss = { texture = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_8" },
  trash = { texture = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_7" },
  ["section-note"] = { texture = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_1" },

  lock = { atlas = "groupfinder-icon-lock", fallback = "L" },
  -- Chat's note button, unrelated to "section-note" above and deliberately not merged: this
  -- one is a button face, that one is a header marker.
  note = { texture = "Interface\\Buttons\\UI-GuildButton-PublicNote-Up" },
}

-- Aura data reports dispelName in this form; the icon keys are lower case.
local DISPEL_NAMES = {
  Magic = "magic",
  Curse = "curse",
  Disease = "disease",
  Poison = "poison",
  Bleed = "bleed",
}

-- The client defines these as ColorMixin globals. Read them lazily rather than at load, so
-- a renamed global degrades to an uncoloured icon instead of erroring on the way in.
local COLOR_GLOBALS = {
  magic = "DEBUFF_TYPE_MAGIC_COLOR",
  curse = "DEBUFF_TYPE_CURSE_COLOR",
  disease = "DEBUFF_TYPE_DISEASE_COLOR",
  poison = "DEBUFF_TYPE_POISON_COLOR",
  bleed = "DEBUFF_TYPE_BLEED_COLOR",
}

-- The journal flags, in the order a reader wants them, for anything that lists them all.
CullIcons.FLAGS = {
  "tank", "healer", "dps", "interrupt", "magic", "curse", "poison", "disease",
  "enrage", "bleed", "deadly", "important", "heroic", "mythic",
}

-- Rows draw the journal role flags, the same family as the interrupt and dispel icons beside
-- them. An identity map rather than a bare lookup, because it is also what rejects a role
-- string the vocabulary does not know.
CullIcons.ROLES = { tank = "tank", healer = "healer", dps = "dps" }

local markupCache = {}

local function CellBounds(cell)
  local left = (cell % SHEET_COLUMNS) * CELL_SIZE
  local top = math.floor(cell / SHEET_COLUMNS) * CELL_SIZE
  return left, left + CELL_SIZE, top, top + CELL_SIZE
end

local function HasAtlas(icon)
  return icon.atlas and C_Texture.GetAtlasInfo(icon.atlas) and icon.atlas
end

-- Inline markup for an icon, safe to concatenate into any string the UI renders. Returns
-- nil only when the name is unknown, so callers can tell "no such icon" from "no art".
function CullIcons.Markup(name, size)
  local icon = name and ICONS[name]
  if not icon then return nil end
  size = size or ICON_SIZE

  local key = name .. ":" .. size
  local cached = markupCache[key]
  if cached == nil then
    local atlas = HasAtlas(icon)
    if atlas then
      cached = CreateAtlasMarkup(atlas, size, size)
    elseif icon.cell then
      cached = string.format(
        "|T%s:%d:%d:0:0:%d:%d:%d:%d:%d:%d|t",
        SHEET, size, size, SHEET_WIDTH, SHEET_HEIGHT, CellBounds(icon.cell)
      )
    elseif icon.texture then
      cached = string.format("|T%s:%d:%d|t", icon.texture, size, size)
    else
      cached = icon.fallback or false
    end
    markupCache[key] = cached
  end
  return cached or nil
end

-- Point a real Texture at the icon, for widgets rather than strings.
function CullIcons.SetTexture(texture, name)
  local icon = name and ICONS[name]
  if not icon then return false end

  local atlas = HasAtlas(icon)
  if atlas then
    -- No SetTexCoord here. SetAtlas sets the UVs to the atlas region, and setting them
    -- again afterwards points the texture at the whole sheet, which renders every icon
    -- as the same blob. SetAtlas also clears coords left over by the branches below.
    texture:SetAtlas(atlas)
    return true
  end

  if icon.cell then
    local left, right, top, bottom = CellBounds(icon.cell)
    texture:SetTexture(SHEET)
    texture:SetTexCoord(left / SHEET_WIDTH, right / SHEET_WIDTH, top / SHEET_HEIGHT, bottom / SHEET_HEIGHT)
    return true
  end

  if icon.texture then
    texture:SetTexture(icon.texture)
    texture:SetTexCoord(0, 1, 0, 1)
    return true
  end

  return false
end

-- The client's own colour for a debuff school. Only the dispellable schools have one.
function CullIcons.Color(name)
  local global = COLOR_GLOBALS[name]
  local color = global and _G[global]
  return (type(color) == "table" and color.GetRGBA) and color or nil
end

function CullIcons.Wrap(name, text)
  local color = CullIcons.Color(name)
  return color and color:WrapTextInColorCode(text) or text
end

-- "magic" from a scraped guide, "Magic" from aura data, both land on the same icon.
function CullIcons.ForDispelType(dispelType)
  if not dispelType then return nil end
  return DISPEL_NAMES[dispelType] or (ICONS[dispelType] and dispelType) or nil
end

-- Icon plus coloured label, the standard way to render a school in Cull.
function CullIcons.Label(name, text, size)
  local icon = CullIcons.Markup(name, size)
  local label = CullIcons.Wrap(name, text or name)
  return icon and (icon .. " " .. label) or label
end
-- GENERATED, edit src/modules/icons.lua
