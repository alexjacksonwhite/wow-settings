local _, addon_data = ...
local config = addon_data.config
local inner = config.inner
local MEDIA_PATH, FOREVER_ART, SKINS, ApplyPreset = inner.MEDIA_PATH, inner.FOREVER_ART, inner.SKINS, inner.ApplyPreset

-- Defaults, the saved settings (config.DB) and their upgrades.

--------------------------------------------------------------------------
-- Defaults
--------------------------------------------------------------------------

local function BarDefaults(label, r, g, b)
    return {
        width = 240,
        height = 18,
        label = label,
        show_label = true,
        color = { r, g, b, 1 },
        bg_color = { 0, 0, 0, 0.6 },
        texture = "Flat",
        texture_path = "",
        font = "Default",
        font_path = STANDARD_TEXT_FONT,
        font_size = 12,
        font_flags = "",
        font_color = { 1, 1, 1, 1 },
        -- Blizzard's casting bar frame around the bar.
        blizzard_frame = true,
        hidden = false,
        -- Out of combat the bars fade rather than disappearing, so they can
        -- still be found and dragged.
        ooc_alpha = 1,
        -- Rest full while no swing is running, instead of empty.
        start_full = false,
    }
end

local DEFAULTS = {
    locked = false,
    -- New characters start on Default, Forever's look. Existing characters
    -- keep their style.
    skin = "default",
    -- true: leave Blizzard's own casting bar alone and hide ours.
    use_blizzard_castbar = true,
    bars = {
        -- Melee red, ranged green; the same in every style so Reset agrees.
        mh     = BarDefaults("Main hand", 0.90, 0.35, 0.35),
        oh     = BarDefaults("Off hand",  0.90, 0.35, 0.35),
        ranged = BarDefaults("Ranged",    0.41, 0.75, 0.12),
    },
    castbar = {
        width = 240,
        height = 20,
        show_icon = true,
        show_timer = true,
        -- The latency bar: on for new characters (off before,
        -- kept off on existing ones, upgrade 61).
        show_latency = true,
        bg_color = { 0, 0, 0, 0.6 },
        texture = "Flat",
        texture_path = "",
        font = "Default",
        font_path = STANDARD_TEXT_FONT,
        font_size = 12,
        font_flags = "",
        font_color = { 1, 1, 1, 1 },
        color_cast   = { 0.25, 0.60, 0.95, 1 },
        color_channel = { 0.35, 0.80, 0.55, 1 },
        color_failed  = { 0.85, 0.25, 0.20, 1 },
    },
    bands = {
        enabled = true,
        width = 110,
        height = 25,
        font = "Default",
        font_path = STANDARD_TEXT_FONT,
        font_size = 15,
        font_flags = "",
        font_color = { 1, 1, 1, 1 },
        texture = "Flat",
        texture_path = "",
        -- Same border as the swing bars, on by default.
        blizzard_frame = true,
        -- The near-to-far ramp, editable band by band.
        -- Closest to furthest; matches BAND_ROWS and the in-game ladder.
        colors = {
        MELEE = { 0.20, 0.85, 0.30, 1 },
        -- Deep maroon: darker than the 10 yd red, so it stands apart from it.
        DEAD  = { 0.38, 0.03, 0.08, 1 },
        Y10   = { 0.90, 0.20, 0.15, 1 },
        Y15   = { 0.95, 0.45, 0.15, 1 },
        Y20   = { 0.95, 0.75, 0.20, 1 },
        Y25   = { 0.80, 0.85, 0.25, 1 },
        Y30   = { 0.25, 0.75, 0.65, 1 },
        Y35   = { 0.30, 0.60, 0.90, 1 },
        MAX   = { 0.55, 0.40, 0.85, 1 },
        MARK  = { 0.85, 0.45, 0.60, 1 },
        -- Neutral grey: out of range has nothing to tell you.
        OOR   = { 0.45, 0.45, 0.45, 1 },
        },
        labels = {
        MELEE = "Melee",
        DEAD  = "Dead zone",
        Y10   = "10 yd",
        Y15   = "15 yd",
        Y20   = "20 yd",
        Y25   = "25 yd",
        Y30   = "30 yd",
        Y35   = "35 yd",
        MAX   = "Max range",
        MARK  = "Hunter's Mark",
        OOR   = "Out of range",
        },
        -- Bands switched off (true; false = on, as the Range check page
        -- saves it). Hunter's Mark is off unless ticked.
        bands_off = { MARK = true },
    },
    positions = {},
}
-- The swing bars show no label until ticked.
DEFAULTS.bars.mh.show_label = false
DEFAULTS.bars.oh.show_label = false
DEFAULTS.bars.ranged.show_label = false
-- The enemy swing bar (your NPC target's next swing): off until ticked.
-- Violet: the one hue no other bar uses (red melee, green ranged, gold
-- castbar, blue/yellow/red power).
DEFAULTS.bars.mob = BarDefaults("Enemy swing", 0.60, 0.38, 0.88)
DEFAULTS.bars.mob.hidden = true
-- The power bar (rage, energy, mana): off until ticked. Its fill wears the
-- power's own colour; "Power" as its label shows the power's name.
DEFAULTS.bars.power = BarDefaults("Power", 0.0, 0.55, 1.0)
DEFAULTS.bars.power.hidden = true
-- No label; the value shows, in the middle; a % can show too, on the right.
-- (value_center: replaced by value_pos, which can be left too; no longer read.)
DEFAULTS.bars.power.show_label = false
DEFAULTS.bars.power.show_timer = true
DEFAULTS.bars.power.value_center = true
DEFAULTS.bars.power.value_pos = "CENTER"
DEFAULTS.bars.power.show_pct = false
DEFAULTS.bars.power.pct_pos = "RIGHT"
-- The health bar: as the power bar, off until ticked. Blizzard's own health
-- green (the player frame's), as the power bar wears Blizzard's power
-- colours.
DEFAULTS.bars.health = BarDefaults("Health", 0.0, 1.0, 0.0)
DEFAULTS.bars.health.hidden = true
DEFAULTS.bars.health.show_label = false
DEFAULTS.bars.health.show_timer = true
DEFAULTS.bars.health.value_pos = "CENTER"
DEFAULTS.bars.health.show_pct = false
DEFAULTS.bars.health.pct_pos = "RIGHT"

-- A non-table comes back as it is.
local function DeepCopy(t)
    if type(t) ~= "table" then return t end
    local out = {}
    for k, v in pairs(t) do out[k] = DeepCopy(v) end
    return out
end

local function CopyInto(dst, src)
    for k, v in pairs(src) do
        if type(v) == "table" then
            if type(dst[k]) ~= "table" then dst[k] = {} end
            CopyInto(dst[k], v)
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
end

-- A default colour as style skin shows it: on a style with dim, scaled so
-- its brightest channel (the colour picker's brightness) is dim. A copy.
-- onlyDim: never brighter than it was (the range check's darker bands, its
-- maroon and grey, keep theirs).
local CASTBAR_COLOURS = { "color_cast", "color_channel", "color_failed" }
local function StyleColour(c, skin, onlyDim)
    local dim = SKINS[skin] and SKINS[skin].dim
    local top = type(c) == "table" and math.max(c[1], c[2], c[3]) or 0
    if not dim or top <= 0 or (onlyDim and top <= dim) then
        return type(c) == "table" and { unpack(c) } or c
    end
    local k = dim / top
    return { c[1] * k, c[2] * k, c[3] * k, c[4] or 1 }
end

-- The range check's band colours as skin shows them: Retail's dimmed as the
-- bars' are, or they stand out beside them.
local function StyleBandColours(bands, skin)
    bands.colors = type(bands.colors) == "table" and bands.colors or {}
    for key, c in pairs(DEFAULTS.bands.colors) do
        bands.colors[key] = StyleColour(bands.colors[key] or c, skin, true)
    end
end

-- A swatch's default colour c as section t's style shows it (Retail's are
-- dimmed). A copy.
function config.DefaultColour(c, t, onlyDim)
    return StyleColour(c, t.style or config.DB().skin, onlyDim)
end

-- Puts db.skin's preset on every section, as a new character gets it.
-- The style's default colours too (picked ones only change on a Style pick
-- or Defaults, which start from the defaults).
-- undimmed: leave the colours as they were before dim existed. Share strings
-- are read against that, so strings made before it import unchanged.
local function PutOnStyle(db, undimmed)
    local preset = SKINS[db.skin] or SKINS[DEFAULTS.skin]
    local skin = not undimmed and db.skin or nil
    for _, slot in ipairs({ "mh", "oh", "ranged", "mob", "power", "health" }) do
        ApplyPreset(db.bars[slot], preset, slot)
        db.bars[slot].color = StyleColour(db.bars[slot].color, skin)
    end
    -- Default: the swing bars' label and timer on.
    -- Not on share strings' baseline (undimmed, skin nil): strings read
    -- against it import as before.
    if skin == "default" then
        for _, slot in ipairs({ "mh", "oh", "ranged" }) do
            db.bars[slot].show_label, db.bars[slot].show_timer = true, true
        end
    end
    -- "castbar": its overrides (Vanilla's colours) too; copied just below.
    ApplyPreset(db.castbar, preset, "castbar")
    for _, k in ipairs(CASTBAR_COLOURS) do db.castbar[k] = StyleColour(db.castbar[k], skin) end
    ApplyPreset(db.bands, preset, "bands")
    StyleBandColours(db.bands, skin)
end

-- Bump when a saved default must change: CopyInto only fills nil keys, so the
-- migrations below clear just the affected keys, keeping hand-picked values.
-- Only classes that shoot show the ranged bar by default: hunters (Auto
-- Shot) and wand users. The rest only pull with a ranged weapon, or hold a
-- libram, idol or totem there. "Show this bar" still turns it on, and a
-- character that ticked it keeps it (CopyInto fills only missing keys).
do
    local SHOOTS = { HUNTER = true, MAGE = true, PRIEST = true, WARLOCK = true }
    local _, class = UnitClass("player")
    if not SHOOTS[class] then DEFAULTS.bars.ranged.hidden = true end
    -- The range check (melee / dead zone / shooting ranges) is a hunter's
    -- tool: off by default for every other class.
    if class ~= "HUNTER" then DEFAULTS.bands.enabled = false end
end

local DEFAULTS_VERSION = 64

-- How far apart the switched-off frames wait (UIParent units): room for the
-- range check, the tallest.
local PARK_STEP = 30

-- Whether a saved colour is still an old default (r, g, b within 0.01), for
-- the upgrades below: only those move, a colour picked by hand stays.
local function Near(c, r, g, b)
    return type(c) == "table" and math.abs((c[1] or 0) - r) < 0.01
        and math.abs((c[2] or 0) - g) < 0.01 and math.abs((c[3] or 0) - b) < 0.01
end

-- Workaround for a client bug that hands back an empty per-character saved
-- variable: each logout keeps an account-wide copy, and a character that
-- arrives empty restores from it. Keyed by GUID so a remade character with
-- the same name does not inherit the old layout.
local function BackupKey()
    local guid = UnitGUID and UnitGUID("player")
    if guid then return guid end
    local name = UnitName("player")
    local realm = GetRealmName and GetRealmName()
    return name and (name .. "-" .. (realm or "?"))
end

local restoreChecked = false
local function RestoreFromBackup()
    local key = BackupKey()
    if not key then return end
    restoreChecked = true
    -- Settings there: nothing to restore. Not "not empty": data learned at
    -- login can be saved first (see config.DB), and stopped the restore.
    local cur = AppelSwingsForeverDB
    if cur and (cur.bars ~= nil or cur.ramp_version ~= nil) then return end
    local entry = AppelSwingsForeverBackup and AppelSwingsForeverBackup[key]
    if type(entry) ~= "table" or type(entry.settings) ~= "table" then return end
    AppelSwingsForeverDB = DeepCopy(entry.settings)
    -- What was learned meanwhile stays.
    for k, v in pairs(cur or {}) do
        if AppelSwingsForeverDB[k] == nil then AppelSwingsForeverDB[k] = v end
    end
    print("|cFF33D94DAppelSwingsForever|r: this character's settings did not load; restored them from the account backup.")
end

-- inner.readyDB: the table DB() last merged and upgraded. Every apply calls
-- DB() several times, so the full merge runs once per table rather than on
-- every call; a replaced table (saved variables loading, a backup restore)
-- is merged afresh, and LoadProfile clears this to put a refilled table
-- through it again.
-- inner.ParkWaiting (SettingsProfiles.lua): the switched-off frames'
-- waiting stack.

-- Moves settings saved by an older version (ramp_version from) to this
-- one, step by step: each step only touches what its version changed.
local function UpgradeDB(db, from)
    if from < 2 then
        db.bands = db.bands or {}
        db.bands.colors = nil
    end
    if from < 3 then
        -- The retail castbar look became the default; take it for bars
        -- still sitting on the old flat style.
        for _, key in ipairs({ "mh", "oh", "ranged" }) do
            local bar = db.bars and db.bars[key]
            if bar and (bar.texture == nil or bar.texture == "Flat") then
                bar.texture = nil
                bar.texture_path = nil
                bar.texture_atlas = nil
                bar.blizzard_frame = nil
            end
        end
    end

    if from < 4 then
        -- The retail fill atlas is gone; anything left on it goes back to
        -- Flat rather than keeping a style that no longer exists.
        for _, key in ipairs({ "mh", "oh", "ranged" }) do
            local bar = db.bars and db.bars[key]
            if bar and bar.texture_atlas then
                bar.texture_atlas = nil
                bar.texture = nil
                bar.texture_path = nil
            end
        end
        if db.castbar and db.castbar.texture_atlas then
            db.castbar.texture_atlas = nil
            db.castbar.texture = nil
            db.castbar.texture_path = nil
        end
    end

    if from < 5 then
        -- Ranged moves to the Auto Shot colour; only touched if it is
        -- still on the old blue.
        local bar = db.bars and db.bars.ranged
        local c = bar and bar.color
        if c and c[1] == 0.30 and c[2] == 0.60 and c[3] == 0.90 then
            bar.color = nil
        end
    end

    if from < 6 then
        -- Main hand moves to the blue that mirrors the ranged red; only
        -- touched if it is still on the old green.
        local bar = db.bars and db.bars.mh
        local c = bar and bar.color
        if c and c[1] == 0.20 and c[2] == 0.85 and c[3] == 0.30 then
            bar.color = nil
        end
    end

    if from < 7 and db.skin == "retail" then
        -- "Retail" used to be the castbar look; that is now its own style.
        db.skin = "castbar"
    end

    if from < 8 then
        -- Bars now start fully opaque out of combat; only bars still on
        -- the old 35% default are moved.
        for _, key in ipairs({ "mh", "oh", "ranged" }) do
            local bar = db.bars and db.bars[key]
            if bar and bar.ooc_alpha == 0.35 then bar.ooc_alpha = nil end
        end
    end

    if from < 9 then
        -- New default colours: melee red, ranged green. Only bars still on
        -- the previous defaults (melee blue, ranged red) are moved.
        local mh, ranged = db.bars and db.bars.mh, db.bars and db.bars.ranged
        if mh and Near(mh.color, 0.35, 0.35, 0.90) then mh.color = nil end
        if ranged and Near(ranged.color, 0.90, 0.35, 0.35) then ranged.color = nil end
    end

    if from < 11 and db.skin == "castbar" then
        -- Version 10 briefly swapped this style's Blizzard frame for drawn
        -- gold lines; put the frame back, border keys only.
        local cfgs = { db.castbar, db.bands }
        for _, key in ipairs({ "mh", "oh", "ranged" }) do cfgs[#cfgs + 1] = db.bars[key] end
        for _, cfg in ipairs(cfgs) do
            cfg.blizzard_frame = true
            cfg.plain_border = false
            cfg.border_color = nil
            cfg.border_inner = nil
            cfg.spark = nil
        end
    end

    if from < 12 then
        -- Bars and castbar widen to 240; only those still on the old 220.
        for _, key in ipairs({ "mh", "oh", "ranged" }) do
            local bar = db.bars and db.bars[key]
            if bar and bar.width == 220 then bar.width = nil end
        end
        if db.castbar and db.castbar.width == 220 then db.castbar.width = nil end
        -- Vanilla's range readout moves to a flat fill if it still has
        -- the raid bar the style used to give it.
        if db.skin == "vanilla" and db.bands and db.bands.texture == "Blizzard Raid Bar" then
            db.bands.texture = "Flat"
            db.bands.texture_path = ""
        end
    end

    if from < 13 then
        -- The off hand now defaults to the main hand's red; only moved
        -- if it is still on the old yellow.
        local bar = db.bars and db.bars.oh
        if bar and Near(bar.color, 0.95, 0.75, 0.20) then bar.color = nil end
    end

    if from < 15 and db.skin == "castbar" then
        -- This style is now Blizzard's swing timer art alone: rewrite the
        -- preset and clear the old borrowed pieces.
        local preset = SKINS.castbar
        ApplyPreset(db.castbar, preset)
        ApplyPreset(db.bands, preset, "bands")
        for _, slot in ipairs({ "mh", "oh", "ranged" }) do
            if db.bars[slot] then ApplyPreset(db.bars[slot], preset, slot) end
        end
        for _, cfg in ipairs({ db.castbar, db.bands, db.bars.mh, db.bars.oh, db.bars.ranged }) do
            if cfg then
                cfg.side_caps, cfg.side_cap_tint, cfg.bg_tint = nil, nil, nil
            end
        end
    end

    if from < 16 then
        -- New default sizes (bars 18 tall, readout 110x25); only frames
        -- still on the old defaults are moved.
        for _, key in ipairs({ "mh", "oh", "ranged" }) do
            local bar = db.bars and db.bars[key]
            if bar and bar.height == 16 then bar.height = nil end
        end
        if db.bands then
            if db.bands.width == 96 then db.bands.width = nil end
            if db.bands.height == 20 then db.bands.height = nil end
            -- The taller readout carries a bigger label with it.
            if db.bands.font_size == 12 then db.bands.font_size = nil end
        end
    end

    if from < 17 and db.skin == "castbar" and db.bands then
        -- The readout takes the Retail bar here, unless a texture was picked.
        if db.bands.texture == nil or db.bands.texture == "Flat" then
            local over = SKINS.castbar.section.bands
            for k, v in pairs(over) do db.bands[k] = v end
        end
    end

    if from < 20 then
        local cols = db.bands and db.bands.colors
        if cols then
            for _, c in pairs(cols) do
                -- Old 85% readout alpha default -> 100%, like the bars.
                if type(c) == "table" and c[4] == 0.85 then c[4] = 1 end
            end
            -- Out of range back to the neutral grey default.
            local o = cols.OOR
            if Near(o, 0.45, 0.45, 0.50) or Near(o, 0.42, 0.39, 0.36) then
                cols.OOR = nil
            end
        end
    end

    if from < 21 then
        -- Clear keys whose code is gone. Appended rather than listed, so
        -- a missing section cannot put a nil hole in the ipairs list.
        local cfgs = {}
        for _, c in ipairs({ db.castbar, db.bands }) do cfgs[#cfgs + 1] = c end
        for _, key in ipairs({ "mh", "oh", "ranged" }) do
            local bar = db.bars and db.bars[key]
            if bar then cfgs[#cfgs + 1] = bar end
        end
        for _, cfg in ipairs(cfgs) do
            cfg.spark, cfg.side_caps, cfg.side_cap_tint = nil, nil, nil
            cfg.bg_atlas, cfg.frame_silver = nil, nil
        end
        db.show_swing_marker, db.color_swing_marker = nil, nil
        -- Retail grey's readout: band colour on the stone, no fill texture.
        if db.skin == "retail_grey" and db.bands
            and db.bands.texture_atlas == "UI-HUD-UnitFrame-Player-PortraitOn-Bar-Health" then
            db.bands.texture = "Flat"
            db.bands.texture_path = ""
            db.bands.texture_atlas = ""
        end
    end

    if from < 22 then
        -- The Pip option is gone; every style wears the castbar pip.
        for _, key in ipairs({ "mh", "oh", "ranged" }) do
            local bar = db.bars and db.bars[key]
            if bar then bar.pip_style = nil end
        end
        if db.castbar then db.castbar.pip_style = nil end
        if db.bands then db.bands.pip_style = nil end
    end

    if from < 23 then
        -- The ranged green was dimmed; a bar still on the old default
        -- takes the new one, a hand-picked colour stays.
        local bar = db.bars and db.bars.ranged
        local c = bar and bar.color
        if Near(c, 0.45, 0.83, 0.13) then
            bar.color = { 0.41, 0.75, 0.12, c[4] or 1 }
        end
    end

    if from < 44 then
        -- A day of style experiments (versions 24 to 43) was rolled back.
        -- Their keys are cleared, and anything left on a style that no
        -- longer exists returns to Retail with the default colours.
        local STALE = { "border_top", "border_outer", "line_color", "line_shade", "head_glow",
            "soft_frame", "soft_frame_tint", "capsule", "box_frame", "tooltip_border" }
        local GONE_TEXTURE = { Beautycase = true, Jewel = true, ["Äppel"] = true, Gilded = true, Nameplate = true }
        -- Castbar colours those styles set: Jewel's, then Äppel's.
        local OLD_CAST = {
            color_cast = { { 0.26, 0.58, 1.00 }, { 0.96, 0.76, 0.20 } },
            color_channel = { { 0.18, 0.88, 0.50 }, { 0.56, 0.84, 0.20 } },
            color_failed = { { 0.92, 0.22, 0.30 }, { 0.84, 0.14, 0.16 } },
        }
        local lost = not SKINS[db.skin]
        if lost then
            db.skin = "retail"
            -- Its last version had set Friz Quadrata; the font kept from
            -- that day is Barlow Condensed.
            db.font, db.font_path = "Barlow Condensed", MEDIA_PATH .. "Fonts\\BarlowCondensed-SemiBold.ttf"
        end
        local sections = { { db.castbar }, { db.bands, "bands" } }
        for _, key in ipairs({ "mh", "oh", "ranged" }) do
            sections[#sections + 1] = { db.bars and db.bars[key], key }
        end
        for _, s in ipairs(sections) do
            local cfg, slot = s[1], s[2]
            if cfg then
                for _, k in ipairs(STALE) do cfg[k] = nil end
                if lost then cfg.font, cfg.font_path, cfg.font_flags = db.font, db.font_path, "" end
                local relook = lost and not cfg.style
                if cfg.style and not SKINS[cfg.style] then cfg.style, relook = nil, true end
                local preset = SKINS[cfg.style or db.skin]
                if relook then
                    ApplyPreset(cfg, preset, slot, true)
                    local def = DEFAULTS.bars[slot]
                    if def then
                        cfg.color = { unpack(def.color) }
                        cfg.start_full = preset.start_full and true or false
                    end
                elseif GONE_TEXTURE[cfg.texture] then
                    cfg.texture, cfg.texture_path, cfg.texture_atlas = preset.texture, preset.texture_path, preset.texture_atlas
                end
                if type(cfg.bg_texture) == "string" and (cfg.bg_texture:lower():find("beautycase", 1, true)
                    or cfg.bg_texture:find("Jewel", 1, true)) then
                    cfg.bg_mode, cfg.bg_texture = "color", nil
                end
                -- "Texture" behind the bar once meant the style's own art.
                if cfg.bg_mode == "style" then cfg.bg_mode = "color" end
                if cfg.bg_mode ~= "texture" then cfg.bg_texture = nil end
            end
        end
        if db.castbar then
            for key, olds in pairs(OLD_CAST) do
                for _, o in ipairs(olds) do
                    if Near(db.castbar[key], o[1], o[2], o[3]) then db.castbar[key] = { unpack(DEFAULTS.castbar[key]) } end
                end
            end
        end
        db.loaded_profile = nil
    end

    if from < 46 then
        -- The castbar look box is only on the range readout now. A swing
        -- bar or castbar showing the castbar frame its style does not
        -- draw (ticked by hand, or Retail grey before it moved to Behind
        -- bar) keeps its stone through Behind bar instead.
        local cfgs = { db.castbar }
        for _, key in ipairs({ "mh", "oh", "ranged" }) do cfgs[#cfgs + 1] = db.bars and db.bars[key] end
        for _, cfg in pairs(cfgs) do
            local preset = SKINS[(cfg.style and SKINS[cfg.style]) and cfg.style or db.skin]
            if cfg.blizzard_frame and not (preset and preset.blizzard_frame) then
                cfg.blizzard_frame = false
                if (cfg.bg_mode or "blizzard") == "blizzard" then cfg.bg_mode = "stone" end
            end
        end
    end

    if from < 47 then
        -- Mark range's old greyish indigo read as Max range; still on that
        -- default, it takes the new rose. A colour picked by hand stays.
        local m = db.bands and db.bands.colors and db.bands.colors.MARK
        if Near(m, 0.45, 0.40, 0.62) then
            db.bands.colors.MARK = nil
        end
    end

    if from < 48 then
        -- The Mark band is named after the spell; a name typed by hand stays.
        local labels = db.bands and db.bands.labels
        if labels and labels.MARK == "Mark range" then labels.MARK = nil end
    end

    if from < 49 then
        -- Dead zone darkened; still on the old red, it takes the new one.
        -- A colour picked by hand stays.
        local d = db.bands and db.bands.colors and db.bands.colors.DEAD
        if Near(d, 0.55, 0.05, 0.10) then
            db.bands.colors.DEAD = nil
        end
    end

    if from < 50 then
        -- The enemy swing bar became a bar of its own: it arrives looking
        -- like your main-hand bar (its look, size and text), in its own
        -- red, and on if /asf mob had it on.
        local mob, mh = db.bars and db.bars.mob, db.bars and db.bars.mh
        local sc = addon_data.schema
        if mob and mh and sc then
            local groups = { look = true, size = true, text = true }
            sc.Put(sc.Take(mh, "mh", groups), mob, "mob", groups)
            mob.label = DEFAULTS.bars.mob.label
        end
        if mob and db.mob_bar == true then mob.hidden = false end
        db.mob_bar = nil
    end

    if from < 51 then
        -- The new power bar arrives looking like your main-hand bar (its
        -- look and size; its text is its own: the value in the middle).
        local power, mh = db.bars and db.bars.power, db.bars and db.bars.mh
        local sc = addon_data.schema
        if power and mh and sc then
            local groups = { look = true, size = true }
            sc.Put(sc.Take(mh, "mh", groups), power, "power", groups)
        end
    end

    if from < 52 then
        -- The power bar's text defaults changed the day it came: no label,
        -- the value in the middle.
        local power = db.bars and db.bars.power
        if power and from >= 51 then
            power.show_label, power.show_timer, power.value_center = false, true, true
        end
    end

    -- Random leaves the colours alone by default now: unticked once for
    -- everyone; tick it again in Random's right-click menu. The flag (kept
    -- out of profiles) stops an older profile loaded later doing it again.
    if from < 53 and not db.random_colours_reset then
        db.random_off = type(db.random_off) == "table" and db.random_off or {}
        db.random_off.colours = true
    end
    db.random_colours_reset = true

    if from < 54 then
        -- The enemy bar's default went from red (too like the melee bars)
        -- to violet: only on bars still wearing the old default.
        local mob = db.bars and db.bars.mob
        if mob and Near(mob.color, 0.85, 0.25, 0.20) then
            mob.color = { 0.60, 0.38, 0.88, mob.color[4] or 1 }
        end
    end

    if from < 55 then
        -- The new health bar arrives looking like your power bar (its
        -- look, size and text), so the two match as a pair.
        local health, power = db.bars and db.bars.health, db.bars and db.bars.power
        local sc = addon_data.schema
        if health and power and sc then
            local groups = { look = true, size = true, text = true }
            sc.Put(sc.Take(power, "power", groups), health, "health", groups)
        end
        -- A Style pick parked the switched-off frames in the middle, one
        -- PARK_STEP apart (PutFresh): the health bar, off, waits under
        -- them, not stacked under the power bar (on Äppel's castbar).
        local apart, pos = db.stack_apart, db.positions
        if health and health.hidden and type(apart) == "table" and type(pos) == "table" and not pos.health then
            local low
            for key in pairs(apart) do
                local p = pos[key]
                local y = p and p.x == 0 and p.point == "CENTER" and p.y
                if type(y) == "number" and y <= 0 and y % PARK_STEP == 0 then
                    low = math.min(low or 0, y)
                end
            end
            if low then
                pos.health = { point = "CENTER", relPoint = "CENTER", x = 0, y = low - PARK_STEP }
                apart.health = true
            end
        end
    end

    if from < 56 then
        -- "Glow on each shot" is off by default now (on only when ticked):
        -- unticked once for everyone who had it on; ticking it again stays.
        for _, bar in pairs(db.bars or {}) do
            if type(bar) == "table" then bar.shot_glow = nil end
        end
    end

    if from < 57 then
        -- The health bar takes Blizzard's own green: only one still on the
        -- old default moves; a colour picked by hand stays.
        local health = db.bars and db.bars.health
        if health and Near(health.color, 0.0, 0.8, 0.0) then health.color = nil end
    end

    if from < 58 then
        -- "Move line" is off by default now (on only when ticked): new
        -- players did not know what it was. Unticked once for everyone;
        -- ticking it again stays.
        for _, bar in pairs(db.bars or {}) do
            if type(bar) == "table" then bar.move_tick = nil end
        end
    end

    if from < 60 and db.skin == "castbar" and not db.appel_look then
        -- On the Forever style the castbar, enemy swing, power and health
        -- bars take its swing timer fill, tinted (they were flat, far too
        -- strong; 59 had moved power and health only). Only those still on
        -- the style's flat look and following it: a texture or Bar style
        -- picked by hand stays.
        local cfgs = { db.castbar }
        for _, slot in ipairs({ "mob", "power", "health" }) do
            cfgs[#cfgs + 1] = db.bars and db.bars[slot]
        end
        for _, cfg in pairs(cfgs) do
            if type(cfg) == "table" and (cfg.style == nil or cfg.style == "castbar")
                and cfg.texture == "Flat" then
                for k, v in pairs(FOREVER_ART) do cfg[k] = v end
                cfg.atlas_raw = nil
            end
        end
    end

    if from < 61 and db.castbar and db.castbar.show_latency == nil then
        -- The latency bar is on by default now: written off where it was
        -- off by default, so CopyInto below leaves existing setups alone.
        db.castbar.show_latency = false
    end

    if from < 62 and db.bands and type(db.bands.colors) == "table" then
        -- Retail dims the range check's colours as it does the bars':
        -- only bands still on their default move; picked ones stay.
        local skin = db.bands.style or db.skin
        for key, d in pairs(DEFAULTS.bands.colors) do
            local c = db.bands.colors[key]
            if Near(c, d[1], d[2], d[3]) then
                db.bands.colors[key] = StyleColour(c, skin, true)
            end
        end
    end

    if from < 63 then
        -- The Show pip box is gone: unticked, it is Pip style None now.
        local sections = { db.castbar }
        for _, bar in pairs(db.bars or {}) do sections[#sections + 1] = bar end
        for _, cfg in pairs(sections) do
            if type(cfg) == "table" then
                if cfg.show_pip == false then cfg.pip_look = "none" end
                cfg.show_pip = nil
            end
        end
    end

    if from < 64 then
        -- The default text size went from 11 to 12. An 11 can't be told from
        -- one picked by hand, so it moves too; anything else stays.
        local sections = { db.castbar }
        for _, bar in pairs(db.bars or {}) do sections[#sections + 1] = bar end
        for _, cfg in pairs(sections) do
            if type(cfg) == "table" and cfg.font_size == 11 then cfg.font_size = 12 end
        end
    end
end

function config.DB()
    if inner.readyDB and inner.readyDB == AppelSwingsForeverDB then return inner.readyDB end
    if not restoreChecked then RestoreFromBackup() end
    AppelSwingsForeverDB = AppelSwingsForeverDB or {}
    -- New: no settings yet. Not "empty": data learned at login (Yards.lua's
    -- yards_close, the mob tables) can be saved first, and a new character
    -- then got the bare defaults with no style on.
    local fresh = AppelSwingsForeverDB.bars == nil and AppelSwingsForeverDB.ramp_version == nil
    CopyInto(AppelSwingsForeverDB, DEFAULTS)
    local db = AppelSwingsForeverDB
    if fresh then
        -- A new character gets the default style as if its button were
        -- pressed. Not baked into DEFAULTS, or CopyInto would refill keys
        -- other styles deliberately clear.
        PutOnStyle(db)
        -- Laid out as a Style pick lays it out (PutFresh): the frames that
        -- start switched off wait in the middle. It had no waiting stack,
        -- unlike picking Default.
        inner.ParkWaiting(db)
        db.ramp_version = DEFAULTS_VERSION
        -- Random leaves the colours alone unless ticked in its menu.
        db.random_off, db.random_colours_reset = { colours = true }, true
    end
    if db.ramp_version ~= DEFAULTS_VERSION then
        local from = db.ramp_version or 0
        db.ramp_version = DEFAULTS_VERSION
        UpgradeDB(db, from)
        CopyInto(db, DEFAULTS)
    end
    inner.readyDB = db
    return db
end

-- inner.freshLayout: set by a Style pick (PutFresh) for the apply that
-- follows it. A section just reset, sent home (inner.HomePos,
-- SettingsFrames.lua): the next apply moves it off any bar stacked there
-- since (see ApplySettings).
-- inner.SkinLook and inner.AppelLook (SettingsStyles.lua,
-- SettingsProfiles.lua): a style's whole setup as a Style pick makes it, for
-- Defaults to take one section from.

-- Section key as its style sets it up fresh: its own Bar style if it has
-- one, else the character's style (Äppel too). Not a copy. Also returns the
-- section's own Bar style, or nil. Defaults and the Fonts page's Reset.
function config.StyleSection(key)
    local db = config.DB()
    local function Section(t)
        return (key == "castbar" and t.castbar) or (key == "bands" and t.bands) or (t.bars and t.bars[key])
    end
    local old = Section(db) or {}
    local own = SKINS[old.style] and old.style or nil
    local styleKey = own or (db.appel_look and "aeppel") or db.skin
    local look = styleKey == "aeppel" and inner.AppelLook()
    if not look then look = inner.SkinLook(SKINS[styleKey] and styleKey ~= "aeppel" and styleKey or DEFAULTS.skin) end
    return Section(look) or Section(DEFAULTS), own
end

-- Restores one section (only) to its defaults, including its frame position.
-- Its look (texture, border, sizes, text, colours) is its style's, as a
-- Style pick sets that section up: its own Bar style if it has one, else
-- the character's style (Äppel too). What it does (schema group "none": the
-- shot glow, the move line, its OoC alpha, Hide when idle...) is the
-- addon's own default: a style decides looks, and Äppel's setup switched
-- the glow and the move line on. Whether it shows (and which castbar) stays.
function config.ResetSection(key)
    local db = config.DB()
    local function Section(t)
        return (key == "castbar" and t.castbar) or (key == "bands" and t.bands) or (t.bars and t.bars[key])
    end
    local old = Section(db) or {}
    local base, own = config.StyleSection(key)
    local cfg = DeepCopy(base)
    if own then cfg.style = own end
    local schema = addon_data.schema
    for k in pairs(cfg) do
        if schema.GroupOf(k) == "none" then cfg[k] = nil end
    end
    for k, v in pairs(Section(DEFAULTS) or {}) do
        if schema.GroupOf(k) == "none" then cfg[k] = DeepCopy(v) end
    end
    cfg.hidden, cfg.enabled = old.hidden, old.enabled

    if key == "mh" or key == "oh" or key == "ranged" then
        -- The style picked on the page's cards (Bouk's, Two bands, Right to
        -- left) stays: Defaults resets that style's settings, not the choice.
        for _, k in ipairs({ "bouk_style", "two_band", "fill_right" }) do cfg[k] = old[k] end
    end
    if key == "castbar" then
        db.castbar = cfg
    elseif key == "bands" then
        db.bands = cfg
    else
        db.bars[key] = cfg
    end
    -- The font is chosen once for everything, not per section.
    if db.font then cfg.font, cfg.font_path = db.font, db.font_path end
    -- Back in the stack, under the bar above it (no saved spot: DefaultPos),
    -- also when it waited in the middle or stood apart.
    db.positions[key] = nil
    if db.stack_apart then db.stack_apart[key] = nil end

    config.ApplySettings()
    config.RefreshPanel()
end


inner.DEFAULTS, inner.DEFAULTS_VERSION, inner.PARK_STEP, inner.DeepCopy = DEFAULTS, DEFAULTS_VERSION, PARK_STEP, DeepCopy
inner.PutOnStyle, inner.Near, inner.BackupKey = PutOnStyle, Near, BackupKey
