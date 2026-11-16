local _, addon_data = ...
local config = addon_data.config
local inner = config.inner
local BG_MODES, SKINS, SKIN_ORDER, ApplyPreset = inner.BG_MODES, inner.SKINS, inner.SKIN_ORDER, inner.ApplyPreset
local SetCastbarLook, TextureList, BehindList, FontList = inner.SetCastbarLook, inner.TextureList, inner.BehindList, inner.FontList
local DEFAULTS, DEFAULTS_VERSION, DeepCopy, PutOnStyle = inner.DEFAULTS, inner.DEFAULTS_VERSION, inner.DeepCopy, inner.PutOnStyle
local BackupKey, DEFAULT_POS, Frames, DefaultPos = inner.BackupKey, inner.DEFAULT_POS, inner.Frames, inner.DefaultPos
local Followers, HookDragSaving, NOT_IN_PROFILE, PutFresh = inner.Followers, inner.HookDragSaving, inner.NOT_IN_PROFILE, inner.PutFresh
local Snapshot = inner.Snapshot

-- Styles: a style pick, a section's look, Random look, and what the options window uses.

local function SameColour(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then return false end
    for i = 1, 4 do
        if math.abs((a[i] or 1) - (b[i] or 1)) > 0.5 / 255 then return false end
    end
    return true
end

-- A background still at some style's own value (or the default) was never
-- picked by the player, so it follows the new style; anything else is theirs.
local function PickedBackground(c, default)
    if SameColour(c, default) then return false end
    for _, preset in pairs(SKINS) do
        if SameColour(c, preset.bg_color) then return false end
    end
    return type(c) == "table"
end

-- Picking one power's own colour: the one pick for every power from before
-- 1.6.4 (power_color) moves to each power first, so the others keep it.
local POWER_TOKENS = { "MANA", "RAGE", "ENERGY", "FOCUS" }
function config.SplitPowerColour(cfg)
    cfg.power_colors = type(cfg.power_colors) == "table" and cfg.power_colors or {}
    if type(cfg.power_color) == "table" then
        for _, t in ipairs(POWER_TOKENS) do
            cfg.power_colors[t] = cfg.power_colors[t] or { unpack(cfg.power_color) }
        end
    end
    cfg.power_color = nil
end

-- Puts one section's look back to a style's own (texture, border, background).
-- Size, font, behaviour and the colours the player picked are kept; the
-- Defaults button (ResetSection) is what resets those.
-- slot: "mh"/"oh"/"ranged", "bands", or nil for the castbar.
-- style: a skin key for this section alone, or nil to follow the global one.
function config.ResetLook(cfg, slot, style)
    local db = config.DB()
    cfg.style = style
    local defaults = (slot == nil and DEFAULTS.castbar) or DEFAULTS.bars[slot] or DEFAULTS[slot]
    local keepBg = PickedBackground(cfg.bg_color, defaults and defaults.bg_color) and cfg.bg_color
    local noPip = cfg.pip_look == "none"
    local preset = SKINS[style or db.skin]
    ApplyPreset(cfg, preset, slot, true)
    if keepBg then cfg.bg_color = keepBg end
    -- Pip style None is the player's (it was the Show pip box): it stays.
    if noPip then cfg.pip_look = "none" end
    -- A fill colour the player picked stays in use: untinted art would hide it.
    local def = DEFAULTS.bars[slot]
    if def and cfg.atlas_raw and cfg.color and not SameColour(cfg.color, def.color) then
        cfg.atlas_raw = nil
    end
    -- (Start at 100% is a general option, the player's: a style leaves it;
    -- Vanilla's rest-full goes only to a new character.)
end

-- A Style pick (after its warning) sets everything up exactly as a new
-- character on that style gets it, positions included, so nothing of an
-- earlier style lingers. One bar's look alone is its Bar style.
-- The style's setup as a new character on it gets it (SetSkin, ResetSection).
function inner.SkinLook(skin)
    local look = DeepCopy(DEFAULTS)
    look.skin = skin
    PutOnStyle(look)
    -- Vanilla's swing bars and enemy bar rest full (as its Bar style does).
    for _, slot in ipairs({ "mh", "oh", "ranged", "mob" }) do
        look.bars[slot].start_full = SKINS[skin].start_full and true or false
    end
    -- No style stacks flush now: Vanilla did, but in Bouk's tooltip edge its
    -- bars sit apart, each a window of its own as his.
    look.stack_flush = nil
    look.ramp_version = DEFAULTS_VERSION
    return look
end

function config.SetSkin(skin)
    if not SKINS[skin] then return end
    local look = inner.SkinLook(skin)
    -- The swing bars' general options (their page's first block) are the
    -- player's, not the style's: a Style pick keeps them; the Defaults button
    -- is what resets them.
    -- (Which bars show stays the style's: positions stack from it.)
    local GENERAL = { "start_full", "show_label", "show_timer", "timer_2dp",
        "label_pos", "label_x", "label_y", "timer_pos", "timer_x", "timer_y", "spam_pos", "spam_x", "spam_y",
        "queue_tint", "queue_raptor", "melee_reset", "windup_line", "late_wait", "windup_moving", "latency_comp", "latency_offset_ms",
        "show_lap", "shot_glow", "past_on", "past_rest", "move_tick", "two_band", "fill_right", "bouk_style",
        "bouk_bands", "bouk_fill", "bouk_multi", "bouk_aimed", "hide_idle", "retry_pulse", "spam_cue", "spam_text", "center_line" }
    -- Default keeps nothing: picking it puts everything back as a new
    -- character has it. Nor does a pick from Äppel's setup: its options
    -- are Appel's own (Colour past line on, the Auto Shot line off...), not
    -- the player's, so the new style starts from its defaults.
    local cur = skin ~= "default" and not config.DB().appel_look and config.DB().bars or nil
    for _, slot in ipairs({ "mh", "oh", "ranged" }) do
        local from, to = cur and cur[slot], look.bars[slot]
        if from and to then
            for _, k in ipairs(GENERAL) do to[k] = DeepCopy(from[k]) end
            -- The Auto Shot clip timer's settings go with them.
            for k, v in pairs(from) do
                if type(k) == "string" and k:match("^clip_") then to[k] = DeepCopy(v) end
            end
        end
    end
    if cur then inner.KeepNoPip(look) end
    PutFresh(look)
end

-- A colour from hue (0-360), saturation and value.
local function HSV(h, s, v, a)
    h = (h % 360) / 60
    local i = math.floor(h)
    local f = h - i
    local p, q, t = v * (1 - s), v * (1 - f * s), v * (1 - (1 - f) * s)
    local r, g, b
    if i == 0 then r, g, b = v, t, p elseif i == 1 then r, g, b = q, v, p
    elseif i == 2 then r, g, b = p, v, t elseif i == 3 then r, g, b = p, q, v
    elseif i == 4 then r, g, b = t, p, v else r, g, b = v, p, q end
    return { r, g, b, a or 1 }
end

-- Random colours: a palette. One random hue, any on the wheel; the bars
-- step from it around the wheel, all at one strength and brightness in a
-- muted, readable range, each nudged a little. (Every bar its own hue,
-- strength and brightness, fully random, clashed: neon next to mud.)
-- Within a bar the background and border go with the fill. The castbar
-- never gets red, the failed cast's colour; text, the Auto Shot line and
-- the failed red are never changed.
local APART = 40  -- the castbar's colours stay this many degrees off red
local RED = 0
-- The palette's hues are STEP apart (either way round the wheel); its
-- strength and brightness are picked once, in these ranges.
local STEP_MIN, STEP_MAX = 25, 40
local SAT_MIN, SAT_MAX = 0.35, 0.75
local VAL_MIN, VAL_MAX = 0.6, 0.9
local NUDGE = 0.06  -- each fill's own wobble on the palette's strength and brightness
local function Palette()
    local dir = math.random(2) == 1 and 1 or -1
    return { h = math.random() * 360, step = dir * (STEP_MIN + math.random() * (STEP_MAX - STEP_MIN)),
        s = SAT_MIN + math.random() * (SAT_MAX - SAT_MIN), v = VAL_MIN + math.random() * (VAL_MAX - VAL_MIN) }
end
local function Clamp01(x) return math.max(0, math.min(1, x)) end
-- The palette's colour at step i.
local function Fill(p, i)
    local function Nudge(x) return Clamp01(x + (math.random() * 2 - 1) * NUDGE) end
    return HSV(p.h + i * p.step, Nudge(p.s), Nudge(p.v))
end
local function NearRed(h) return math.abs((h - RED + 180) % 360 - 180) < APART end
-- Border colours: one roll for every border (never one coloured among plain
-- ones). Black (BLACK); its own colours (UNTINTED); else, now and then, each
-- bar's border its own fill's colour, the same, darker or lighter (one pick
-- and one amount for every bar), so it reads as a frame round that fill.
-- (A third of rolls coloured was too many.)
local BLACK, UNTINTED = 0.6, 0.25
local function ShadeRoll()
    local pick = math.random(3)
    if pick == 1 then return function(c) return { c[1], c[2], c[3], 1 } end end
    if pick == 2 then
        local k = 0.45 + math.random() * 0.25  -- darker: 45-70% as bright
        return function(c) return { c[1] * k, c[2] * k, c[3] * k, 1 } end
    end
    -- Lighter: 15-30% of the way to white (30-55% made every hue a pastel).
    local m = 0.15 + math.random() * 0.15
    return function(c) return { c[1] + (1 - c[1]) * m, c[2] + (1 - c[2]) * m, c[3] + (1 - c[3]) * m, 1 } end
end
-- The colour a section's fill is drawn in (the castbar's cast colour, the
-- power bar's power), or nil: the range check has none of its own.
local function ShownFill(key, cfg)
    if key == "castbar" then return cfg.color_cast end
    if key == "power" then return addon_data.swing.PowerFill(cfg) end
    if key == "bands" then return nil end
    return cfg.color or (DEFAULTS.bars[key] and DEFAULTS.bars[key].color)
end
local function RandomBorders(sections)
    for _, cfg in pairs(sections) do cfg.border_tint = nil end
    local r = math.random()
    if r >= BLACK and r < BLACK + UNTINTED then return end
    local Shade = r >= BLACK and ShadeRoll()
    -- The range check goes with the bars; with no fill of its own (its
    -- colours carry the range), black where they take their fill's.
    for key, cfg in pairs(sections) do
        local fill = Shade and ShownFill(key, cfg)
        cfg.border_tint = Shade and (fill and Shade(fill)) or { 0, 0, 0, 1 }
    end
    for _, cfg in pairs(sections) do
        if cfg.border_style == "none" then cfg.border_tint = nil end
        if cfg.border_tint then cfg.border_tint = { unpack(cfg.border_tint) } end
    end
end
-- colours: the fills; tint: the border colour; backing: the backgrounds.
-- The range check gets a border colour only: its band colours carry the range.
local function RandomColours(sections, colours, tint, backing)
    local p = Palette()
    for i, key in ipairs({ "mh", "oh", "ranged", "mob" }) do
        local cfg = sections[key]
        if colours then
            cfg.color = Fill(p, i - 1)
            -- Untinted art would hide the colour.
            cfg.atlas_raw = nil
        end
    end
    -- Cast and channel: the palette's next two steps that are not red,
    -- going on round the wheel past the bars, else back the other way. Red
    -- (80 degrees wide) covers at most the 3 on one side, so 2 are left.
    local cb = sections.castbar
    if colours then
        local picks = {}
        for _, i in ipairs({ 4, 5, -1, -2, 6, -3 }) do
            if #picks < 2 and not NearRed(p.h + i * p.step) then picks[#picks + 1] = i end
        end
        cb.color_cast, cb.color_channel = Fill(p, picks[1]), Fill(p, picks[2])
    end
    -- After the fills: the borders may go with them. None has nothing to tint.
    if tint then RandomBorders(sections) end
    -- Backgrounds: their own part, a shade only (the colour is Behind bar's
    -- to give): from black to a dark grey, the darkest the most often
    -- (squared roll), and solid (see-through, and greys up to 0.3, looked
    -- washed out behind the fill). One roll, the same on every bar, as the
    -- rest of Random.
    if backing then
        local r = math.random()
        local g = 0.03 + r * r * 0.15
        local bg = { g, g, g, 0.92 + math.random() * 0.08 }
        for _, key in ipairs({ "mh", "oh", "ranged", "mob", "power", "health", "castbar" }) do
            if sections[key] then sections[key].bg_color = { unpack(bg) } end
        end
    end
end


-- keepRaw: leave untinted art alone, as the Texture choice does.
local function PutTexture(cfg, t, keepRaw)
    cfg.texture, cfg.texture_path, cfg.texture_atlas = t.name, t.path, t.atlas
    if not keepRaw then cfg.atlas_raw = nil end
end

-- Textures Random never picks as a fill, by file: other addons'
-- art that's (nearly) invisible as a bar ("seen" = alpha x brightness over
-- the whole image):
--   EllesmereUI thin-line-top / -bottom: a 1-2px line, 7% seen
--   Details bar4_vidro (Details Vidro): glass, 6% seen
--   Details gradient_white_10percent_left: 8% seen, gone after the left edge
--   Details bar_skyline_compact: top two-thirds empty
--   WORLDSTATEFINALSCORE-HIGHLIGHT (Details: WorldState Score, AlwaysWork):
--     the scoreboard's highlight glow, not a bar (game file, not measured)
-- A file's case, slashes and extension do not matter. Still on the Texture
-- list to pick by hand.
local RANDOM_SKIP_FILES = {}
for _, f in ipairs({
    "interface\\addons\\ellesmereui\\media\\textures\\thin-line-top",
    "interface\\addons\\ellesmereui\\media\\textures\\thin-line-bottom",
    "interface\\addons\\details\\images\\bar4_vidro",
    "interface\\addons\\details\\images\\bar_textures\\gradient_white_10percent_left",
    "interface\\addons\\details\\images\\bar_textures\\bar_skyline_compact",
    "interface\\worldstateframe\\worldstatefinalscore-highlight",
}) do RANDOM_SKIP_FILES[f] = true end
-- Icons some SharedMedia packs register as bar textures.
local RANDOM_SKIP_NAMES = { play_icon = true, stop_icon = true, user_icon = true, users_icon = true }
local function RandomCanPick(t)
    if RANDOM_SKIP_NAMES[t.name] then return false end
    local f = type(t.path) == "string" and t.path:lower():gsub("/", "\\"):gsub("%.%w+$", "")
    return not (f and RANDOM_SKIP_FILES[f])
end
local function RandomTextures(list)
    local out = {}
    for _, t in ipairs(list) do
        if RandomCanPick(t) then out[#out + 1] = t end
    end
    return out
end

-- What a roll changes, in the Random button's right-click menu. Each is on
-- unless db.random_off[key]; one switched off keeps its settings (keep),
-- even through a new Bar style.
config.RANDOM_PARTS = {
    { key = "style",   name = "Bar style (frame art)" },
    { key = "border",  name = "Border style",  keep = { "border_style" } },
    { key = "behind",  name = "Behind bar",    keep = { "bg_mode", "bg_texture" } },
    { key = "texture", name = "Texture",       keep = { "texture", "texture_path", "texture_atlas", "atlas_raw" } },
    { key = "colours", name = "Colours",       keep = { "color", "color_cast", "color_channel" } },
    { key = "background", name = "Background shade", keep = { "bg_color" } },
    { key = "tint",    name = "Border colour", keep = { "border_tint" } },
    { key = "font",    name = "Font",          keep = { "font", "font_path" } },
    { key = "pip",     name = "Pip style",     keep = { "pip_look", "pip_color" } },
}

-- Pip style keys, as its choice lists them (ConfigRows.lua's PIP_LOOKS);
-- false is the plain Pip (nil). None comes up as often as each look.
local PIP_KEYS = { "none", false, "glow", "lit", "hot", "classic", "classicbig" }

-- The pip: one random Pip style on every bar; a third of the time its
-- colour from each bar's own fill, lighter or darker (one way for all),
-- else the style's own. Hot edge nearly always in the fill's own colour.
local function RandomPips(sections)
    local look = PIP_KEYS[math.random(#PIP_KEYS)] or nil
    local shade = look ~= "none" and math.random(3) == 1 and (math.random(2) == 1 and "light" or "dark")
    if look == "hot" and math.random(10) > 1 then shade = "same" end
    -- The plain Pip nearly always in its own gold.
    if look == false and math.random(10) > 1 then shade = nil end
    for _, key in ipairs({ "mh", "oh", "ranged", "mob", "castbar" }) do
        local cfg = sections[key]
        if cfg then
            cfg.pip_look = look
            local c = shade and (cfg.color or cfg.color_cast)
            if c and shade == "same" then
                cfg.pip_color = { c[1], c[2], c[3], 1 }
            elseif c and shade == "light" then
                cfg.pip_color = { c[1] + (1 - c[1]) * 0.45, c[2] + (1 - c[2]) * 0.45, c[3] + (1 - c[3]) * 0.45, 1 }
            elseif c then
                cfg.pip_color = { c[1] * 0.6, c[2] * 0.6, c[3] * 0.6, 1 }
            else
                cfg.pip_color = nil
            end
        end
    end
end

-- Fonts a roll may pick: the timer must read at a glance, and many
-- SharedMedia fonts are decorative. Those installed of these, else Default.
local READABLE_FONTS = { ["Default"] = true, ["Friz Quadrata TT"] = true, ["Prototype"] = true,
    ["Barlow Condensed"] = true, ["Arial Narrow"] = true, ["Expressway"] = true,
    ["PT Sans Narrow"] = true, ["Roboto"] = true, ["Roboto Condensed"] = true }
local function ReadableFonts()
    local out = {}
    for _, e in ipairs(FontList()) do
        if READABLE_FONTS[e.name] then out[#out + 1] = e end
    end
    if #out == 0 then out[1] = FontList()[1] end
    return out
end

-- The Random button: one random Bar style, Border style, Behind bar, fill
-- texture and font, worn by every frame alike (each frame rolling its own
-- looked like several addons at once); only the colours differ per bar. The
-- range check gets no texture or colours. Its right-click switches parts off
-- (RANDOM_PARTS).
function config.RandomLook()
    local db = config.DB()
    db.appel_look = nil
    local off = db.random_off or {}
    local function On(part) return not off[part] end
    local function Pick(list) return list[math.random(#list)] end
    local borders = addon_data.swing.BORDER_STYLES
    local sections = { mh = db.bars.mh, oh = db.bars.oh, ranged = db.bars.ranged,
        mob = db.bars.mob, power = db.bars.power, health = db.bars.health, castbar = db.castbar, bands = db.bands }
    local font = On("font") and Pick(ReadableFonts())
    if font then db.font, db.font_path = font.name, font.path end
    -- The roll, once for all.
    local skin = Pick(SKIN_ORDER)
    -- Black (thin or thick) a quarter of the time on top of its usual share:
    -- it suits any style.
    local border = math.random(4) == 1 and (math.random(2) == 1 and "black" or "blackthick")
        or Pick(borders).key
    border = (border ~= "style") and border or nil
    -- From every texture the player has (ours, SharedMedia, EllesmereUI),
    -- but the ones that do not show as a bar (RANDOM_SKIP_FILES).
    local texture = Pick(RandomTextures(TextureList()))
    -- Behind bar: mostly the plain Colour (the Background shade), else the
    -- style's own Default or the Darker fill. Never None (see-through,
    -- washed out), a bar texture or the castbar stone: behind the fill those
    -- read as a second fill, and the bar never looked empty.
    local BEHIND_ROLL = { color = 0.7, blizzard = 0.2, shade = 0.1 }
    local roll, bg = math.random(), nil
    for _, e in ipairs(BehindList()) do
        local w = BEHIND_ROLL[e.mode]
        if w and not bg then
            roll = roll - w
            if roll < 0 then bg = e end
        end
    end
    bg = bg or BG_MODES[2]
    for key, cfg in pairs(sections) do
        if On("style") then
            -- Parts switched off come through the new style unchanged.
            local kept = {}
            for _, p in ipairs(config.RANDOM_PARTS) do
                if p.keep and not On(p.key) then
                    for _, k in ipairs(p.keep) do
                        local v = cfg[k]
                        kept[#kept + 1] = { k, DeepCopy(v) }
                    end
                end
            end
            config.ResetLook(cfg, key ~= "castbar" and key or nil, skin)
            for _, kv in ipairs(kept) do cfg[kv[1]] = kv[2] end
        end
        -- The style's own (Style default, its background, its texture) is
        -- one of the choices, with no extra weight.
        if On("border") then cfg.border_style = border end
        if font then cfg.font, cfg.font_path = font.name, font.path end
        -- Behind bar: not on the range check.
        if key ~= "bands" and On("behind") then
            cfg.bg_mode = bg.mode
            cfg.bg_texture = bg.mode == "texture" and bg.path or nil
        end
        -- See-through kept from before (Behind bar switched off) still needs
        -- a drawn border.
        if key ~= "bands" and On("border") and not On("behind") and cfg.bg_mode == "none"
            and (not cfg.border_style or cfg.border_style == "none") then
            local drawn = {}
            for _, e in ipairs(borders) do
                if e.key ~= "none" and e.key ~= "style" then drawn[#drawn + 1] = e.key end
            end
            cfg.border_style = Pick(drawn)
        end
        -- The castbar and range check keep untinted art, as their Texture
        -- choice does.
        if On("texture") then PutTexture(cfg, texture, key == "castbar" or key == "bands") end
    end
    RandomColours(sections, On("colours"), On("tint"), On("background"))
    -- After the fills: a pip colour may come from them.
    if On("pip") then RandomPips(sections) end
    config.ApplySettings()
    config.RefreshPanel()
end

-- Fires on /reload as well as logout. The learned tables stay out of the
-- copy: they are this character's to learn again, and copied for every
-- character they made the account-wide file large. A character not logged in
-- for BACKUP_DAYS (deleted, most likely) loses its copy.
local BACKUP_SKIP = { mob_speeds = true, mob_delays = true, mob_learned = true, mob_seen = true,
    mob_dual = true, mob_order = true, yards_calib = true, yards_close = true, trace = true, watch = true, shot_lags = true, last_ping = true }
local BACKUP_DAYS = 180
addon_data.core.RegisterEvent("PLAYER_LOGOUT", function()
    local key = BackupKey()
    local db = AppelSwingsForeverDB
    if not key or type(db) ~= "table" or next(db) == nil then return end
    AppelSwingsForeverBackup = type(AppelSwingsForeverBackup) == "table" and AppelSwingsForeverBackup or {}
    local copy = {}
    for k, v in pairs(db) do
        if not BACKUP_SKIP[k] then copy[k] = DeepCopy(v) end
    end
    local now = time()
    AppelSwingsForeverBackup[key] = { settings = copy, saved = now }
    for k, e in pairs(AppelSwingsForeverBackup) do
        if type(e) ~= "table" or (tonumber(e.saved) or 0) < now - BACKUP_DAYS * 86400 then
            AppelSwingsForeverBackup[k] = nil
        end
    end
end)

-- What the options window (the Config*.lua files) uses from the Settings
-- files.
addon_data.settings = {
    BG_MODES = BG_MODES, SKINS = SKINS, SKIN_ORDER = SKIN_ORDER, DEFAULTS = DEFAULTS,
    DEFAULT_POS = DEFAULT_POS, DefaultPos = DefaultPos, SetCastbarLook = SetCastbarLook, TextureList = TextureList,
    BehindList = BehindList, FontList = FontList, Frames = Frames, Followers = Followers,
    HookDragSaving = HookDragSaving, SameColour = SameColour,
    DeepCopy = DeepCopy, NOT_IN_PROFILE = NOT_IN_PROFILE, Snapshot = Snapshot,
}
