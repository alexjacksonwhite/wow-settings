local _, addon_data = ...

local config = {}
addon_data.config = config

-- What the Settings*.lua files share: helpers each file sets (and the
-- state they all read: readyDB, freshLayout), and functions a later file
-- defines that an earlier one calls (HomePos, ParkWaiting, SkinLook,
-- AppelLook).
config.inner = {}

-- Settings and position persistence. Each bar is styled on its own; the font
-- is one choice for everything. Profiles are account-wide.

--------------------------------------------------------------------------
-- Media
--------------------------------------------------------------------------

-- LibSharedMedia when it is loaded, otherwise the textures and fonts shipped
-- in this addon's own folders.
local MEDIA_PATH = "Interface\\AddOns\\AppelSwingsForever\\"

local BUILTIN_TEXTURES = {
    { name = "Flat",        path = "" },
    { name = "Smooth",      path = MEDIA_PATH .. "Images\\Smooth.tga" },
    { name = "Smoother",    path = MEDIA_PATH .. "Images\\Smoother.tga" },
    { name = "Smooth v2",   path = MEDIA_PATH .. "Images\\Smoothv2.tga" },
    { name = "Banto",       path = MEDIA_PATH .. "Images\\BantoBar.tga" },
    { name = "Banto Light", path = MEDIA_PATH .. "Images\\BantoLight.tga" },
    { name = "Charcoal",    path = MEDIA_PATH .. "Images\\Charcoal.tga" },
    { name = "DFUIBar",     path = MEDIA_PATH .. "Images\\DFUIBar.tga" },
    { name = "Glaze",       path = MEDIA_PATH .. "Images\\Glaze.tga" },
    { name = "Otravi",      path = MEDIA_PATH .. "Images\\Otravi.tga" },
    -- The game's own classic status bar. Same name LibSharedMedia gives it.
    { name = "Blizzard",    path = "Interface\\TargetingFrame\\UI-StatusBar" },
    -- The raid frames' health fill. Same name LibSharedMedia gives it.
    { name = "Blizzard Raid Bar", path = "Interface\\RaidFrame\\Raid-Bar-Hp-Fill" },
}

-- What is drawn behind a bar's fill. "Colour" is the Background swatch.
-- The bar textures are added after these (see BehindList).
local BG_MODES = {
    { name = "Default",   mode = "blizzard" },
    { name = "Colour",    mode = "color" },
    { name = "None",      mode = "none" },
    { name = "Castbar stone", mode = "stone" },
    { name = "Darker fill", mode = "shade" },
}

-- Forever's swing timer fill, greyed and tinted (not the hands' untinted
-- art): its readout, power and health bars.
local FOREVER_ART = {
    texture = "Forever", texture_path = "",
    texture_atlas = "ui-swingtimerbar-filling-mainhand",
}

-- Style presets. A Style button writes the preset into every section (see
-- config.ResetLook for what it keeps).
local SKINS = {
    -- Matches the unit frames: the player frame's bar art, tinted with each
    -- bar's own fill colour, in the player frame's silver edge.
    retail = {
        label = "Retail",
        texture = "Retail", texture_path = "",
        texture_atlas = "UI-HUD-UnitFrame-Player-PortraitOn-Bar-Health",
        -- 50% backing. The player frame's edge: 1px silver,
        -- a dark pixel inside, corners bent by 1px. Drawn as lines because the
        -- castbar art blurs when scaled this thin.
        blizzard_frame = false, frame_scale = nil,
        plain_border = true, border_round = true,
        border_color = { 0.57, 0.55, 0.52, 1 },
        border_inner = { 0.03, 0.02, 0.04, 1 },
        bg_mode = "color",
        bg_color = { 0, 0, 0, 0.5 },
        -- Friz Quadrata: what the unit frames' bar text uses. No outline, the
        -- shadow alone, as on every style.
        font = "Friz Quadrata TT", font_path = "Fonts\\FRIZQT__.TTF", font_flags = "",
        -- The bar art is bright, so its default fill colours are toned down
        -- to this brightness (the colour picker's slider).
        dim = 0.62,
        -- Pip style: Highbeam ("lit", SwingArt.lua; Retail grey copies it).
        pip_look = "lit",
    },
    -- Forever's own swing timer art. Each hand shows Blizzard's own fill
    -- untinted until a colour is picked for it.
    castbar = {
        label = "Forever",
        frame_art = "swing",
        -- Everything else (castbar, enemy swing, readout, power, health)
        -- wears Forever's swing timer fill greyed and tinted, so its colours
        -- still carry their meaning (flat was far too strong beside the
        -- swing bars). The swing bars get each
        -- hand's own untinted art (slot_atlas).
        texture = FOREVER_ART.texture, texture_path = FOREVER_ART.texture_path,
        texture_atlas = FOREVER_ART.texture_atlas,
        slot_atlas = {
            mh     = "ui-swingtimerbar-filling-mainhand",
            oh     = "ui-swingtimerbar-filling-offhand",
            ranged = "ui-swingtimerbar-filling-ranged",
        },
        blizzard_frame = false, plain_border = false, bg_mode = "blizzard",
        bg_color = { 0, 0, 0, 0.6 },
        -- What the native bars label themselves in: GameFontHighlightSmall.
        font = "Friz Quadrata TT", font_path = "Fonts\\FRIZQT__.TTF", font_flags = "",
    },
    vanilla = {
        label = "Vanilla",
        -- The 1.12 status bar every unit frame and the castbar wore, framed
        -- as Bouk's Hunter Castbar is (his WeakAura's export): the game
        -- tooltip's thin edge, Friz Quadrata with its shadow. On the classic
        -- tooltip's own navy, see-through, its edge in its own silver: a
        -- 1.12 window rather than a bar on black.
        texture = "Blizzard", texture_path = "Interface\\TargetingFrame\\UI-StatusBar",
        texture_atlas = nil,
        blizzard_frame = false, plain_border = false, bg_mode = "color",
        bg_color = { 0.09, 0.09, 0.19, 0.75 },
        border_style = "tooltip2k",
        font = "Friz Quadrata TT", font_path = "Fonts\\FRIZQT__.TTF", font_flags = "",
        section = {
            -- The castbar in Blizzard's own 1.12 colours: gold cast, green
            -- channel, red failed.
            castbar = { color_cast = { 1, 0.7, 0, 1 }, color_channel = { 0, 1, 0, 1 },
                color_failed = { 1, 0, 0, 1 } },
        },
        -- Swing bars rest full between swings in this style.
        start_full = true,
        -- Pip style: Classic spark (full).
        pip_look = "classicbig",
    },
}
-- Retail over the castbar's own stone: Retail's fill, silver border and font.
-- The stone comes from Behind bar (Castbar stone), so it stays whatever
-- Border style is picked.
do
    local grey = {}
    for k, v in pairs(SKINS.retail) do grey[k] = v end
    grey.label = "Retail grey"
    grey.blizzard_frame = false
    grey.bg_mode = "stone"
    -- The readout keeps the castbar look: its band colour goes on that stone,
    -- so no fill texture. "" rather than nil: section overrides are applied
    -- with pairs.
    grey.section = { bands = {
        blizzard_frame = true, bg_mode = "blizzard",
        texture = "Flat", texture_path = "", texture_atlas = "",
    } }
    SKINS.retail_grey = grey
end
-- Default: Forever's look under its own name, the style every character
-- starts on. Picking another style moves off
-- it, and Defaults then gives that style's settings.
do
    local d = {}
    for k, v in pairs(SKINS.castbar) do d[k] = v end
    d.label = "Default"
    SKINS.default = d
end
-- Äppel's look, for one bar's Bar style. Not in SKIN_ORDER: the Style list's
-- Äppel puts on its whole setup (config.SetAppelLook), which marks every
-- section with this.
SKINS.aeppel = {
    label = "Äppel",
    -- The cooldown manager's bar fill.
    texture = "Cooldown manager", texture_path = "", texture_atlas = "UI-HUD-CoolDownManager-Bar",
    -- Retail's slate edge (the player frame's silver line, a dark pixel
    -- inside) on a warm near-black, a touch see-through, so the fills stand out.
    blizzard_frame = false, plain_border = true, border_round = true, border_style = "slate",
    border_color = { 0.57, 0.55, 0.52, 1 }, border_inner = { 0.03, 0.02, 0.04, 1 },
    bg_mode = "color", bg_color = { 0.07, 0.07, 0.06, 0.92 },
    font = "Prototype", font_path = MEDIA_PATH .. "Fonts\\Prototype.ttf", font_flags = "",
    -- Pip style: Classic spark.
    pip_look = "classic",
}
local SKIN_ORDER = { "default", "retail", "retail_grey", "castbar", "vanilla" }
local SKIN_KEYS = { "texture", "texture_path", "texture_atlas", "atlas_raw", "blizzard_frame",
    "plain_border", "border_color", "border_inner", "border_round", "border_style", "border_tint", "frame_scale", "bg_mode", "bg_color", "bg_tint",
    "frame_art", "pip_look",
    "font", "font_path", "font_flags" }

-- Tables are copied so a later colour edit on one bar cannot reach the preset.
-- slot: "mh"/"oh"/"ranged" for a swing bar, which may get its own untinted art.
-- keepText: leave the font alone (a Style click does; a new character's first
-- setup does not). The font is one choice for the whole addon.
local TEXT_KEYS = { font = true, font_path = true }
local function ApplyPreset(cfg, preset, slot, keepText)
    for _, k in ipairs(SKIN_KEYS) do
        if not (keepText and TEXT_KEYS[k]) then
            local v = preset[k]
            if type(v) == "table" then v = { unpack(v) } end
            cfg[k] = v
        end
    end
    -- Only Äppel draws an image behind the bar; other styles leave a picked one.
    if preset.bg_texture then cfg.bg_texture = preset.bg_texture end
    local own = slot and preset.slot_atlas and preset.slot_atlas[slot]
    if own then
        cfg.texture_atlas = own
        cfg.atlas_raw = true
    end
    -- slot "bands" (or a bar slot) may carry its own overrides.
    local over = slot and preset.section and preset.section[slot]
    if over then
        for k, v in pairs(over) do
            if type(v) == "table" then v = { unpack(v) } end  -- as above
            cfg[k] = v
        end
    end
end

-- The "Blizzard castbar look" box: on gives the castbar background (a style
-- with its own border keeps it); off restores the style's own background.
local function SetCastbarLook(cfg, on, skin)
    cfg.blizzard_frame = on
    if on then
        cfg.bg_mode = "blizzard"
    else
        local preset = SKINS[skin]
        cfg.bg_mode = preset and preset.bg_mode or "blizzard"
    end
    -- The "Behind bar" picker shows bg_mode; bring it up to date.
    if config.RefreshPanel then config.RefreshPanel() end
end

local BUILTIN_FONTS = {
    { name = "Default",   path = STANDARD_TEXT_FONT },
    { name = "Friz Quadrata TT", path = "Fonts\\FRIZQT__.TTF" },
    { name = "Prototype", path = MEDIA_PATH .. "Fonts\\Prototype.ttf" },
    -- SIL Open Font License, see Fonts\BarlowCondensed-OFL.txt.
    { name = "Barlow Condensed", path = MEDIA_PATH .. "Fonts\\BarlowCondensed-SemiBold.ttf" },
}

local function LSM()
    if not LibStub then return nil end
    local ok, lib = pcall(LibStub, "LibSharedMedia-3.0", true)
    if ok then return lib end
    return nil
end

-- With LibSharedMedia the font and texture lists come from it, so the
-- addon's own font and bar textures are registered there. A name already
-- taken (Blizzard's two) keeps its existing entry.
do
    local lib = LSM()
    if lib then
        pcall(lib.Register, lib, "font", "Prototype", MEDIA_PATH .. "Fonts\\Prototype.ttf")
        pcall(lib.Register, lib, "font", "Barlow Condensed", MEDIA_PATH .. "Fonts\\BarlowCondensed-SemiBold.ttf")
        for i = 2, #BUILTIN_TEXTURES do
            local t = BUILTIN_TEXTURES[i]
            pcall(lib.Register, lib, "statusbar", t.name, t.path)
        end
    end
end

-- Blizzard bar art by atlas, listed right after Flat so any bar can pick it.
local ATLAS_TEXTURES = {
    { name = "Retail", path = "", atlas = "UI-HUD-UnitFrame-Player-PortraitOn-Bar-Health" },
    -- The Forever style's swing timer fill, greyed and tinted like Retail's,
    -- so any bar can wear it in its own colour.
    { name = "Forever", path = "", atlas = "ui-swingtimerbar-filling-mainhand" },
    -- Blizzard's castbar fill, the same way. On the range check it takes the
    -- range colour like any picked texture, instead of tinting the stone.
    { name = "Castbar", path = "", atlas = "ui-castingbar-filling-standard" },
    -- The castbar's background stone as a fill, tinted with the bar's (or
    -- the range) colour.
    { name = "Castbar stone", path = "", atlas = "ui-castingbar-background" },
    -- The cooldown manager's bar fill, shaded darker at its ends; the
    -- personal resource display fills its bars with it too. Goes with the
    -- Cooldown manager border.
    { name = "Cooldown manager", path = "", atlas = "UI-HUD-CoolDownManager-Bar" },
}

local TextureList

-- Behind bar: the plain modes, then every bar texture (shown as itself,
-- dimmed, over the Background colour).
local function BehindList()
    local out = {}
    for _, e in ipairs(BG_MODES) do out[#out + 1] = e end
    for _, t in ipairs(TextureList()) do
        if t.path and t.path ~= "" then
            out[#out + 1] = { name = t.name, mode = "texture", path = t.path }
        end
    end
    return out
end

-- EllesmereUI keeps its bar textures to itself (it reads LibSharedMedia but
-- never registers its own), so they are read from its list when it is
-- installed. A name or file already listed keeps the entry it has.
local function EllesmereTextures(out)
    local E = rawget(_G, "EllesmereUI")
    if type(E) ~= "table" then return end
    local files, names = E.BAR_TEXTURE_FILES, E.BAR_TEXTURE_NAMES
    if type(files) ~= "table" or type(E.MEDIA_PATH) ~= "string" then return end
    local seen = {}
    for _, t in ipairs(out) do seen[t.name], seen[t.path or ""] = true, true end
    local order = type(E.BAR_TEXTURE_ORDER) == "table" and E.BAR_TEXTURE_ORDER or {}
    for _, key in ipairs(order) do
        local file = files[key]
        local name = type(names) == "table" and names[key] or key
        local path = type(file) == "string" and E.MEDIA_PATH .. "textures\\" .. file
        if path and type(name) == "string" and not seen[name] and not seen[path] then
            seen[name], seen[path] = true, true
            out[#out + 1] = { name = name, path = path }
        end
    end
end

function TextureList()
    local out = { { name = "Flat", path = "" } }
    for _, e in ipairs(ATLAS_TEXTURES) do out[#out + 1] = e end
    local lib = LSM()
    if lib then
        for _, name in ipairs(lib:List("statusbar")) do
            out[#out + 1] = { name = name, path = lib:Fetch("statusbar", name) }
        end
    else
        for i = 2, #BUILTIN_TEXTURES do out[#out + 1] = BUILTIN_TEXTURES[i] end
    end
    EllesmereTextures(out)
    return out
end

-- Left out of the list: Korean fonts this client lacks, which fell back to
-- the default and looked identical to it. By name: a test load cannot tell,
-- as fonts load in the background and a good one fails until it has.
local HIDDEN_FONTS = { ["2002"] = true, ["2002 Bold"] = true }

local function FontList()
    local lib = LSM()
    if not lib then return BUILTIN_FONTS end
    -- "Default" (the game's own font) always heads the list.
    local out = { BUILTIN_FONTS[1] }
    for _, name in ipairs(lib:List("font")) do
        if name ~= "Default" and not HIDDEN_FONTS[name] then
            out[#out + 1] = { name = name, path = lib:Fetch("font", name) }
        end
    end
    if #out == 1 then return BUILTIN_FONTS end
    return out
end


local inner = config.inner
inner.MEDIA_PATH, inner.BG_MODES, inner.FOREVER_ART, inner.SKINS = MEDIA_PATH, BG_MODES, FOREVER_ART, SKINS
inner.SKIN_ORDER, inner.ApplyPreset, inner.SetCastbarLook, inner.TextureList = SKIN_ORDER, ApplyPreset, SetCastbarLook, TextureList
inner.BehindList, inner.FontList = BehindList, FontList
