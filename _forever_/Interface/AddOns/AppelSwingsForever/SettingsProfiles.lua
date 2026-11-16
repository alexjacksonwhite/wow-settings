local _, addon_data = ...
local config = addon_data.config
local inner = config.inner
local SKINS, DEFAULTS, DEFAULTS_VERSION, PARK_STEP = inner.SKINS, inner.DEFAULTS, inner.DEFAULTS_VERSION, inner.PARK_STEP
local DEFAULT_ORDER, DeepCopy, InStack = inner.DEFAULT_ORDER, inner.DeepCopy, inner.InStack

-- Profiles: saving, loading and the styles' fresh layouts.

--------------------------------------------------------------------------
-- Profiles
--------------------------------------------------------------------------

-- Account-wide saved layouts. A profile is a full snapshot (positions
-- included); nothing stays linked after loading.
--
--   AppelSwingsForeverProfiles = {
--       ["Hunter weave"] = { saved_by = "Mossad-Realm", settings = {...} },
--   }

-- Per-character bookkeeping that is not part of a layout.
-- ranged_reload: this character's learned bow reload times (see Swing.lua).
-- mob_speeds: enemy swing times learned on this character, by "Name (level)".
-- mob_delays: how late each such enemy's combat messages came (the last 10).
-- mob_learned: swing times learned for enemies the game never showed one for.
-- mob_seen / mob_order: when each kind was last met, so only recent ones are kept.
-- edit_with_blizzard: no longer used, but older saved settings still carry it.
-- edit_off: the Edit mode box unticked; panel_pos: where the window was dragged.
-- preview_off: the Live preview box unticked; random_off: the Random
-- button's right-click unticks; random_colours_reset: its Colours unticked
-- once for everyone (1.6.3).
local NOT_IN_PROFILE = { last_section = true, ranged_reload = true, mob_speeds = true, mob_delays = true, mob_learned = true, mob_seen = true, mob_dual = true, mob_order = true, edit_with_blizzard = true,
    edit_off = true, panel_pos = true, preview_off = true, random_off = true, random_colours_reset = true,
    -- What this character learned or calibrated (Yards.lua, /asf windup, the
    -- range checks the game blocked): kept through a profile load, an import
    -- and an undo, and never handed to another character in a profile.
    yards_close = true, yards_calib = true, yards_lag = true, yards_offset = true, windup = true,
    range_blocked = true,
    -- /asf trace's recording (SwingBars.lua): a debug capture, this session's only.
    trace = true, watch = true,
    -- This character's learned shot timing (SwingAutoShot.lua) and last ping
    -- (SwingWindup.lua).
    shot_lags = true, last_ping = true }

local function Profiles()
    AppelSwingsForeverProfiles = AppelSwingsForeverProfiles or {}
    return AppelSwingsForeverProfiles
end

-- The Style list's "Äppel": Appel's own profile, set up like a new character
-- (positions, lock) with its looks and sizes. Every bar, the castbar and the
-- range check wear a flat fill and a thick black line over a dark,
-- see-through track (AppelLook). The ranged bar is in Bouk's style, its
-- default look.
local APPEL = {
    bands = {
        bands_off = {
            MARK = true,
        },
        bg_color = { 0.02, 0.02, 0.02, 0.70 },
        bg_mode = "color",
        blizzard_frame = false,
        border_color = { 0.57, 0.55, 0.52, 1 },
        border_inner = { 0.03, 0.02, 0.04, 1 },
        border_round = true,
        border_style = "blackthick",
        colors = {
            DEAD = { 0.320, 0.100, 0.120, 1 },
            MARK = { 0.750, 0.600, 0.200, 1 },
            MAX = { 0.260, 0.480, 0.710, 1 },
            MELEE = { 0.200, 0.510, 0.290, 1 },
            OOR = { 0.320, 0.320, 0.300, 1 },
            Y10 = { 0.640, 0.220, 0.150, 1 },
            Y15 = { 0.700, 0.400, 0.140, 1 },
            Y20 = { 0.720, 0.570, 0.180, 1 },
            Y25 = { 0.510, 0.510, 0.290, 1 },
            Y30 = { 0.200, 0.510, 0.470, 1 },
            Y35 = { 0.260, 0.410, 0.640, 1 },
        },
        enabled = true,
        font = "Prototype",
        font_color = { 0.95, 0.95, 0.92, 1 },
        font_flags = "",
        font_path = "Interface\\AddOns\\AppelSwingsForever\\Fonts\\Prototype.ttf",
        font_shadow = true,
        font_size = 14,
        height = 25,
        labels = {
            DEAD = "Dead zone",
            MARK = "Hunter's Mark",
            MAX = "Max range",
            MELEE = "Melee",
            OOR = "Out of range",
            Y10 = "10 yd",
            Y15 = "15 yd",
            Y20 = "20 yd",
            Y25 = "25 yd",
            Y30 = "30 yd",
            Y35 = "35 yd",
        },
        pip_look = "classic",
        plain_border = true,
        style = "aeppel",
        texture = "Flat",
        texture_path = "",
        width = 100,
    },
    bars = {
        health = {
            bg_color = { 0.02, 0.02, 0.02, 0.70 },
            bg_mode = "color",
            blizzard_frame = false,
            border_color = { 0.57, 0.55, 0.52, 1 },
            border_inner = { 0.03, 0.02, 0.04, 1 },
            border_round = true,
            border_style = "blackthick",
            color = { 0.200, 0.640, 0.240, 1 },
            font = "Prototype",
            font_color = { 0.95, 0.95, 0.92, 1 },
            font_flags = "",
            font_path = "Interface\\AddOns\\AppelSwingsForever\\Fonts\\Prototype.ttf",
            font_shadow = true,
            timer_font = "Prototype",
            timer_font_path = "Interface\\AddOns\\AppelSwingsForever\\Fonts\\Prototype.ttf",
            font_size = 14,
            height = 14,
            hidden = true,
            label = "Health",
            ooc_alpha = 1,
            pct_pos = "RIGHT",
            pip_look = "classic",
            plain_border = true,
            show_label = false,
            show_pct = false,
            show_timer = true,
            start_full = true,
            style = "aeppel",
            texture = "Flat",
            texture_path = "",
            timer_size = 13,
            value_pos = "CENTER",
            width = 240,
        },
        mh = {
            bg_color = { 0.02, 0.02, 0.02, 0.70 },
            bg_mode = "color",
            blizzard_frame = false,
            border_color = { 0.57, 0.55, 0.52, 1 },
            border_inner = { 0.03, 0.02, 0.04, 1 },
            border_round = true,
            border_style = "blackthick",
            -- The Retail style's melee red (its default red at Retail's 0.62
            -- brightness), a bit darker for Äppel. The off hand wears the same.
            color = { 0.660, 0.200, 0.180, 1 },
            font = "Prototype",
            font_color = { 0.95, 0.95, 0.92, 1 },
            font_flags = "",
            font_path = "Interface\\AddOns\\AppelSwingsForever\\Fonts\\Prototype.ttf",
            font_shadow = true,
            timer_font = "Prototype",
            timer_font_path = "Interface\\AddOns\\AppelSwingsForever\\Fonts\\Prototype.ttf",
            font_size = 14,
            height = 10,
            hidden = false,
            label = "M",
            ooc_alpha = 1,
            pip_look = "classic",
            plain_border = true,
            show_label = false,
            show_timer = true,
            start_full = true,
            style = "aeppel",
            texture = "Flat",
            texture_path = "",
            timer_size = 13,
            width = 240,
        },
        mob = {
            bg_color = { 0.02, 0.02, 0.02, 0.70 },
            bg_mode = "color",
            blizzard_frame = false,
            border_color = { 0.57, 0.55, 0.52, 1 },
            border_inner = { 0.03, 0.02, 0.04, 1 },
            border_round = true,
            border_style = "blackthick",
            color = { 0.720, 0.280, 0.210, 1 },
            font = "Prototype",
            font_color = { 0.95, 0.95, 0.92, 1 },
            font_flags = "",
            font_path = "Interface\\AddOns\\AppelSwingsForever\\Fonts\\Prototype.ttf",
            font_shadow = true,
            timer_font = "Prototype",
            timer_font_path = "Interface\\AddOns\\AppelSwingsForever\\Fonts\\Prototype.ttf",
            font_size = 14,
            height = 20,
            hidden = true,
            label = "Enemy swing",
            ooc_alpha = 1,
            pip_look = "classic",
            plain_border = true,
            show_label = true,
            start_full = true,
            style = "aeppel",
            texture = "Flat",
            texture_path = "",
            timer_size = 13,
            width = 240,
        },
        oh = {
            bg_color = { 0.02, 0.02, 0.02, 0.70 },
            bg_mode = "color",
            blizzard_frame = false,
            border_color = { 0.57, 0.55, 0.52, 1 },
            border_inner = { 0.03, 0.02, 0.04, 1 },
            border_round = true,
            border_style = "blackthick",
            color = { 0.660, 0.200, 0.180, 1 },
            font = "Prototype",
            font_color = { 0.95, 0.95, 0.92, 1 },
            font_flags = "",
            font_path = "Interface\\AddOns\\AppelSwingsForever\\Fonts\\Prototype.ttf",
            font_shadow = true,
            timer_font = "Prototype",
            timer_font_path = "Interface\\AddOns\\AppelSwingsForever\\Fonts\\Prototype.ttf",
            font_size = 14,
            height = 10,
            hidden = true,
            label = "OH",
            ooc_alpha = 1,
            pip_look = "classic",
            plain_border = true,
            show_label = true,
            show_timer = true,
            start_full = true,
            style = "aeppel",
            texture = "Flat",
            texture_path = "",
            timer_size = 13,
            width = 240,
        },
        power = {
            bg_color = { 0.02, 0.02, 0.02, 0.70 },
            bg_mode = "color",
            blizzard_frame = false,
            border_color = { 0.57, 0.55, 0.52, 1 },
            border_inner = { 0.03, 0.02, 0.04, 1 },
            border_round = true,
            border_style = "blackthick",
            color = { 0.160, 0.420, 0.740, 1 },
            font = "Prototype",
            font_color = { 0.95, 0.95, 0.92, 1 },
            font_flags = "",
            font_path = "Interface\\AddOns\\AppelSwingsForever\\Fonts\\Prototype.ttf",
            font_shadow = true,
            timer_font = "Prototype",
            timer_font_path = "Interface\\AddOns\\AppelSwingsForever\\Fonts\\Prototype.ttf",
            font_size = 14,
            height = 14,
            hidden = true,
            label = "Power",
            ooc_alpha = 1,
            pct_pos = "RIGHT",
            pip_look = "classic",
            plain_border = true,
            power_colors = {
                ENERGY = { 0.820, 0.680, 0.220, 1 },
                MANA = { 0.250, 0.430, 0.740, 1 },
                RAGE = { 0.690, 0.200, 0.170, 1 },
            },
            show_label = false,
            show_pct = false,
            show_timer = true,
            start_full = true,
            style = "aeppel",
            texture = "Flat",
            texture_path = "",
            timer_size = 13,
            value_center = true,
            value_pos = "CENTER",
            width = 240,
        },
        ranged = {
            bg_color = { 0.02, 0.02, 0.02, 0.70 },
            bg_mode = "color",
            blizzard_frame = false,
            border_color = { 0.57, 0.55, 0.52, 1 },
            border_inner = { 0.03, 0.02, 0.04, 1 },
            border_round = true,
            border_style = "blackthick",
            clip_good = { 0.348, 0.508, 0.203, 1 },
            clip_timer = true,
            -- A rich hunter green: Colour past line x0.45 (a dark olive that
            -- reads on the near-black track), the clip timer's no-clip
            -- halfway between the two (x0.725); the move line and retry ivory.
            color = { 0.480, 0.700, 0.280, 1 },
            font = "Prototype",
            font_color = { 0.95, 0.95, 0.92, 1 },
            font_flags = "",
            font_path = "Interface\\AddOns\\AppelSwingsForever\\Fonts\\Prototype.ttf",
            font_shadow = true,
            timer_font = "Prototype",
            timer_font_path = "Interface\\AddOns\\AppelSwingsForever\\Fonts\\Prototype.ttf",
            font_size = 14,
            height = 16,
            hidden = false,
            label = "R",
            move_tick_color = { 0.95, 0.90, 0.75, 1 },
            ooc_alpha = 1,
            past_color = { 0.216, 0.315, 0.126, 1 },
            past_on = false,
            pip_look = "classic",
            plain_border = true,
            -- Bouk's style in its default look: Two bands and Reload fills
            -- unticked (nil).
            bouk_style = true,
            show_label = false,
            show_timer = true,
            -- Spam cue without the SPAM word: a faint red wash over the
            -- track, there when you look for it but never shouting.
            spam_color = { 0.64, 0.14, 0.12, 0.40 },
            spam_text = false,
            start_full = false,
            style = "aeppel",
            texture = "Flat",
            texture_path = "",
            timer_size = 13,
            width = 240,
            windup_line = false,
        },
    },
    castbar = {
        bg_color = { 0.02, 0.02, 0.02, 0.70 },
        bg_mode = "color",
        blizzard_frame = false,
        border_color = { 0.57, 0.55, 0.52, 1 },
        border_inner = { 0.03, 0.02, 0.04, 1 },
        border_round = true,
        border_style = "blackthick",
        color_cast = { 0.840, 0.640, 0.200, 1 },
        color_channel = { 0.240, 0.620, 0.520, 1 },
        color_failed = { 0.85, 0.25, 0.2, 1 },
        font = "Prototype",
        font_color = { 0.95, 0.95, 0.92, 1 },
        font_flags = "",
        font_path = "Interface\\AddOns\\AppelSwingsForever\\Fonts\\Prototype.ttf",
        font_shadow = true,
        font_size = 14,
        height = 18,
        latency_text = "off",
        pip_look = "classicbig",
        plain_border = true,
        show_icon = true,
        show_latency = true,
        show_timer = true,
        style = "aeppel",
        texture = "Flat",
        texture_path = "",
        timer_font = "Prototype",
        timer_font_path = "Interface\\AddOns\\AppelSwingsForever\\Fonts\\Prototype.ttf",
        timer_size = 13,
        width = 240,
    },
    font = "Prototype",
    font_path = "Interface\\AddOns\\AppelSwingsForever\\Fonts\\Prototype.ttf",
    skin = "retail",
    stack_flush = true,
    use_blizzard_castbar = false,
}

-- Lays t's settings over into: tables of settings key by key, a list (a
-- colour) replaced whole.
local function Overlay(into, t)
    for k, v in pairs(t) do
        if type(v) == "table" and v[1] == nil and type(into[k]) == "table" then
            Overlay(into[k], v)
        else
            into[k] = type(v) == "table" and DeepCopy(v) or v
        end
    end
end

-- Puts a style's whole setup in place of every setting, as a profile loads.
-- The frames in use go to their default spots (no saved spot, so nothing can
-- creep from one switch to the next). The switched-off ones wait in a stack
-- in the middle of the screen: one turned on later shows up there, easy to
-- find and drag, and the bars in use do not move to make room for it.
-- Only this character's bookkeeping (NOT_IN_PROFILE) stays.
-- spots: frames the style places itself (Äppel's castbar).
-- The switched-off frames' waiting stack in the middle (PutFresh, and a new
-- character, config.DB). Not the castbar: switched off (Blizzard's in use)
-- it keeps its own spot under the swing bars, where it goes when turned on
-- (it waited in the middle too).
function inner.ParkWaiting(look)
    look.positions = look.positions or {}
    -- Waiting frames stand apart from the stack: turned on, one stays in the
    -- middle on its own instead of the bars below following it there.
    look.stack_apart = look.stack_apart or {}
    local y = 0
    for _, key in ipairs(DEFAULT_ORDER) do
        if key ~= "castbar" and not InStack(look, key) and not look.positions[key] then
            look.positions[key] = { point = "CENTER", relPoint = "CENTER", x = 0, y = y }
            look.stack_apart[key] = true
            y = y - PARK_STEP
        end
    end
end

local function PutFresh(look, spots)
    look.positions, look.stack_gaps = spots or {}, nil
    inner.ParkWaiting(look)
    inner.freshLayout = true
    config.LoadSnapshot(look)
end

function inner.AppelLook()
    local look = DeepCopy(DEFAULTS)
    Overlay(look, APPEL)
    look.ramp_version, look.locked = DEFAULTS_VERSION, DEFAULTS.locked
    look.stack_apart = {}
    -- The Style list shows "Äppel" until another style or Random is picked.
    look.appel_look = true
    -- The range check in Äppel's own look, as the other bars: its Bar style
    -- put on. Colours, size and text stay.
    inner.ApplyPreset(look.bands, SKINS.aeppel, "bands", true)
    look.bands.style = "aeppel"
    -- No atlas fill left over from the defaults under the flat fill.
    for _, c in ipairs({ look.castbar, look.bands, look.bars.mh, look.bars.oh, look.bars.ranged,
        look.bars.mob, look.bars.power, look.bars.health }) do
        c.texture_atlas, c.atlas_raw = nil, nil
    end
    return look
end

-- A Style pick keeps Pip style None where the player chose it (it was the
-- Show pip box, which a pick kept): from the settings now onto look.
function inner.KeepNoPip(look)
    local db = config.DB()
    -- Not a None Äppel's style put on itself (it had no pip until it got
    -- the Classic spark): only one the player picked.
    local function Keep(from, to)
        if type(from) == "table" and type(to) == "table" and from.pip_look == "none"
            and from.style ~= "aeppel" then
            to.pip_look = "none"
        end
    end
    Keep(db.castbar, look.castbar)
    for slot, bar in pairs(db.bars or {}) do Keep(bar, look.bars and look.bars[slot]) end
end

function config.SetAppelLook()
    local look = inner.AppelLook()
    if not look then return end
    inner.KeepNoPip(look)
    PutFresh(look)
end

function config.ProfileNames()
    local out = {}
    for name in pairs(Profiles()) do out[#out + 1] = name end
    table.sort(out, function(a, b) return a:lower() < b:lower() end)
    return out
end

function config.ProfileInfo(name)
    return Profiles()[name]
end

-- The player's name and realm, as a saved profile records who saved it.
local function WhoAmI()
    local who = UnitName("player") or "?"
    local realm = GetRealmName and GetRealmName()
    return realm and (who .. "-" .. realm) or who
end

-- A copy of the settings a layout is made of; per-character bookkeeping
-- stays out. Also edit mode's undo steps (EditMode.lua).
local function Snapshot(db)
    local snap = {}
    for k, v in pairs(db) do
        if not NOT_IN_PROFILE[k] then snap[k] = DeepCopy(v) end
    end
    return snap
end

function config.SaveProfile(name)
    name = name and name:match("^%s*(.-)%s*$")
    if not name or name == "" then return false end
    Profiles()[name] = { saved_by = WhoAmI(), settings = Snapshot(config.DB()) }
    return true
end

-- Puts a full settings snapshot in place of this character's settings.
local function LoadSnapshot(settings)
    -- Refilled in place, never replaced: the options pages hold this table.
    local db = config.DB()
    local keep = {}
    for k in pairs(NOT_IN_PROFILE) do keep[k] = db[k] end
    for k in pairs(db) do db[k] = nil end
    for k, v in pairs(settings) do db[k] = DeepCopy(v) end
    for k, v in pairs(keep) do db[k] = v end
    -- An older profile runs through the same upgrades and defaults a saved
    -- character does.
    inner.readyDB = nil
    config.DB()
    for i = 1, #config.snapshotHooks do config.snapshotHooks[i]() end
    config.ApplySettings()
    config.RefreshPanel()
end
config.LoadSnapshot = LoadSnapshot

function config.LoadProfile(name)
    local p = config.ProfileInfo(name)
    if not p or type(p.settings) ~= "table" then return false end
    LoadSnapshot(p.settings)
    return true
end

function config.DeleteProfile(name)
    Profiles()[name] = nil
end


inner.NOT_IN_PROFILE, inner.Profiles, inner.PutFresh, inner.WhoAmI = NOT_IN_PROFILE, Profiles, PutFresh, WhoAmI
inner.Snapshot, inner.LoadSnapshot = Snapshot, LoadSnapshot
