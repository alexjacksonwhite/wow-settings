local _, addon_data = ...

-- Which settings travel together. Copy, paste and bar strings move
-- a bar's settings by group, so a look goes as one piece; what a bar does
-- (Show this bar, Melee resets bar...) and where it sits never travel.
local schema = {}
addon_data.schema = schema

local S = addon_data.settings
local config = addon_data.config

schema.SECTIONS = { "mh", "oh", "ranged", "castbar", "bands", "mob", "power", "health" }
schema.NAMES = { mh = "Main hand", oh = "Off hand", ranged = "Ranged",
    castbar = "Castbar", bands = "Range check", mob = "Enemy swing", power = "Power bar", health = "Health bar" }
schema.GROUPS = { "look", "size", "text", "colours" }
schema.GROUP_NAMES = { look = "Look", size = "Size", text = "Text", colours = "Colours" }
schema.GROUP_HINTS = { look = "style, texture, border, background, pip", size = "width, height",
    text = "label, timer, font size", colours = "fill, text and other colours" }
-- What Paste copies until the player ticks otherwise.
schema.DEFAULT_GROUPS = { look = true, size = true, text = true, colours = false }
schema.ALL_GROUPS = { look = true, size = true, text = true, colours = true }

-- power: a bar like these (settings under db.bars); its "timer" shows the value.
local SWING = { mh = true, oh = true, ranged = true, mob = true, power = true, health = true }
local TIMED = { mh = true, oh = true, ranged = true, castbar = true, mob = true, power = true, health = true }
local RANGED = { ranged = true }
-- The bars with a value and a % instead of a timer.
local VALUE = { power = true, health = true }
local CAST = { castbar = true }

-- key = { group, the sections that have it (nil: all five) }. "none" never
-- travels: behaviour, a bar's name, and the font (one choice for everything).
local KEYS = {
    style = { "look" }, texture = { "look" }, texture_path = { "look" },
    texture_atlas = { "look" }, atlas_raw = { "look" }, blizzard_frame = { "look" },
    plain_border = { "look" }, border_color = { "look" }, border_inner = { "look" },
    border_round = { "look" }, border_style = { "look" }, border_tint = { "look" },
    frame_scale = { "look" }, frame_art = { "look" }, bg_mode = { "look" },
    bg_texture = { "look" }, bg_color = { "look" }, bg_tint = { "look" },
    start_full = { "look", SWING }, two_band = { "look", { ranged = true, mh = true, oh = true } },
    fill_right = { "look", { mh = true, oh = true } },
    windup_width = { "look", RANGED }, windup_height = { "look", RANGED },
    move_tick_width = { "look", RANGED }, move_tick_height = { "look", RANGED },
    center_line_width = { "look", RANGED }, center_line_height = { "look", RANGED },
    center_line_border = { "look", RANGED }, windup_rim = { "look", RANGED },
    show_icon = { "look", CAST }, icon_beside = { "look", CAST },
    -- The pip's colour goes with the look, not the colours: Paste brings the
    -- look by default, and one pip colour on every bar is the usual wish.
    pip_color = { "look", TIMED }, pip_look = { "look", TIMED },    power_flash = { "look", { power = true } }, power_glow = { "look", { power = true } },

    width = { "size" }, height = { "size" },

    show_label = { "text", SWING }, show_timer = { "text", TIMED },
    timer_2dp = { "text", TIMED }, font_size = { "text" }, font_flags = { "text" },
    label_pos = { "text" }, label_x = { "text" }, label_y = { "text" },
    timer_pos = { "text", TIMED }, timer_x = { "text", TIMED }, timer_y = { "text", TIMED },
    spam_pos = { "text", RANGED }, spam_x = { "text", RANGED }, spam_y = { "text", RANGED },
    font_shadow = { "text" }, timer_size = { "text", TIMED }, timer_flags = { "text", TIMED },
    timer_font = { "text", TIMED }, timer_font_path = { "text", TIMED },
    latency_size = { "text", CAST }, latency_flags = { "text", CAST },
    spam_font = { "text", RANGED }, spam_font_path = { "text", RANGED },
    spam_size = { "text", RANGED }, spam_flags = { "text", RANGED },

    value_center = { "text", { power = true } },
    value_pos = { "text", VALUE }, show_pct = { "text", VALUE },
    pct_pos = { "text", VALUE },

    color = { "colours", SWING }, font_color = { "colours" },
    power_color = { "colours", { power = true } }, power_colors = { "colours", { power = true } },
    queue_color = { "colours", { mh = true } }, queue_cleave_color = { "colours", { mh = true } },
    bouk_color = { "colours", RANGED }, retry_color = { "colours", RANGED },
    windup_color = { "colours", RANGED },
    move_tick_color = { "colours", RANGED }, center_line_color = { "colours", RANGED }, shot_glow_color = { "colours", RANGED },
    past_color = { "colours", RANGED }, spam_color = { "colours", RANGED },
    multi_color = { "colours", { ranged = true, castbar = true } }, aimed_color = { "colours", RANGED },
    color_cast = { "colours", CAST }, color_channel = { "colours", CAST },
    color_failed = { "colours", CAST }, latency_color = { "colours", CAST },
    latency_text = { "text", CAST },
    colors = { "colours", { bands = true } },

    hidden = { "none" }, ooc_alpha = { "none" }, label = { "none" }, labels = { "none" },
    font = { "none" }, font_path = { "none" }, enabled = { "none" },
    melee_reset = { "none" }, windup_line = { "none" }, windup_moving = { "none" }, late_wait = { "none" },
    move_tick = { "none" }, latency_comp = { "none" }, latency_offset_ms = { "none" },
    bouk_style = { "none" }, show_lap = { "none" }, lap_strength = { "none" },
    shot_glow = { "none" }, past_on = { "none" }, past_rest = { "none" }, bouk_bands = { "none" }, bouk_fill = { "none" }, hide_idle = { "none" }, retry_pulse = { "none" }, spam_cue = { "none" }, spam_text = { "none" },
    center_line = { "none" }, show_multishot = { "none" }, bouk_multi = { "none" }, bouk_aimed = { "none" },
    -- No longer read (its checkbox went in 1.7.2; always on), still in saves.
    zone_speedup = { "none" },
    -- No longer read (Classic look, its code removed), still in saves.
    classic_look = { "none" },
    -- No longer read (dropped before 1.7.1 shipped), but still in some
    -- saved settings: the test builds' own options and the /asf lapbox test.
    move_landing = { "none" }, wst_style = { "none" }, lap_box = { "none" }, lap_color = { "none" },
    queue_tint = { "none" }, queue_raptor = { "none" }, show_latency = { "none" }, bands_off = { "none" },
    show_yards = { "none" }, yards_no_unit = { "none" }, yards_font_was = { "none" }, dz_meter = { "none" }, dz_inst_only = { "none" }, dz_gradient = { "none" }, dz_texture = { "none" }, dz_tex_name = { "none" }, dz_tex_path = { "none" },
    sounds = { "none" }, sound_channel = { "none" },
    -- No longer read (the dead-zone meter's Colour look, removed), still in saves.
    dz_look = { "none" },
}

-- The group a setting belongs to, "none" for one that never travels, nil
-- for one this file does not know (the tests catch those).
function schema.GroupOf(key)
    local e = KEYS[key]
    if e then return e[1] end
    -- The Auto Shot clip timer's settings: behaviour, kept with the bar.
    if type(key) == "string" and key:match("^clip_") then return "none" end
end

function schema.Has(section, key)
    local e = KEYS[key]
    return e ~= nil and e[1] ~= "none" and (e[2] == nil or e[2][section] == true)
end

-- A section's own settings table.
function schema.Cfg(db, section)
    if SWING[section] then return db.bars[section] end
    return db[section]
end

-- The keys of the ticked groups that section has, sorted.
function schema.Keys(section, groups)
    local out = {}
    for k, e in pairs(KEYS) do
        if groups[e[1]] and schema.Has(section, k) then out[#out + 1] = k end
    end
    table.sort(out)
    return out
end

local Copy = S.DeepCopy

-- A section's settings in the ticked groups, copied.
function schema.Take(cfg, section, groups)
    local values = {}
    for _, k in ipairs(schema.Keys(section, groups)) do values[k] = Copy(cfg[k]) end
    return { section = section, values = values }
end

-- Writes what Take took onto a section: every key of the ticked groups that
-- both sections have. A value the source did not have (nil) clears the
-- target's, so a look arrives exactly as it was; but a setting that always
-- has a value (width, font size...) keeps its own when the source lacks it
-- (a bar string cut short or edited by hand).
function schema.Put(taken, cfg, section, groups)
    local defaults = S.DEFAULTS.bars[section] or S.DEFAULTS[section] or {}
    for _, k in ipairs(schema.Keys(section, groups)) do
        if schema.Has(taken.section, k) then
            local v = taken.values[k]
            if v ~= nil or defaults[k] == nil then cfg[k] = Copy(v) end
        end
    end
end

--------------------------------------------------------------------------
-- One bar's look as a string
--------------------------------------------------------------------------

-- "ASF2B:" .. base64(payload) .. ":" .. checksum, payload lines path=Tvalue
-- like profile strings (SettingsShare.lua). Only set values are written: a
-- missing one arrives as nil, which is what it was.
local BAR_PREFIX = "ASF2B:"
local BAD = "That string isn't a bar look."
local MAX_DEPTH = 3

local function Lines(lines, path, v, depth)
    local codec = config.ShareCodec
    local t = type(v)
    if t == "table" then
        if depth >= MAX_DEPTH then return end
        local keys = {}
        for k in pairs(v) do keys[#keys + 1] = k end
        table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
        for _, k in ipairs(keys) do Lines(lines, path .. "." .. tostring(k), v[k], depth + 1) end
    elseif t == "number" then
        lines[#lines + 1] = path .. "=n" .. codec.NumberToText(v)
    elseif t == "boolean" then
        lines[#lines + 1] = path .. "=b" .. (v and "1" or "0")
    elseif t == "string" then
        lines[#lines + 1] = path .. "=s" .. codec.Escape(v)
    end
end

-- Every group goes in; the paster's ticks decide what lands.
function schema.BarString(taken)
    local codec = config.ShareCodec
    local lines = { "@section=s" .. taken.section }
    for _, k in ipairs(schema.Keys(taken.section, schema.ALL_GROUPS)) do
        Lines(lines, k, taken.values[k], 1)
    end
    local payload = table.concat(lines, "\n")
    return BAR_PREFIX .. codec.Encode64(payload) .. ":" .. codec.Checksum(payload)
end

-- A colour is three or more numbers; the readout's colours are a table of
-- colours. Anything else would break drawing.
local function GoodTable(v)
    if type(v) ~= "table" then return true end
    if v[1] ~= nil then
        return type(v[1]) == "number" and type(v[2]) == "number" and type(v[3]) == "number"
    end
    for _, x in pairs(v) do
        if type(x) ~= "table" or not GoodTable(x) then return false end
    end
    return true
end

local function PathPart(p)
    if type(p) == "number" then return p >= 1 and p == math.floor(p) end
    return p:match("^[%a_][%w_]*$") ~= nil
end

-- Reads a bar string; nothing is written here. A string from another player
-- is untrusted: never run, only keys the named section has, only plain
-- values, numbers inside tables, and a value whose type differs from the
-- setting's default is dropped.
function schema.ParseBarString(str)
    local codec = config.ShareCodec
    if type(str) ~= "string" then return nil, BAD end
    str = str:gsub("%s", "")
    if str:sub(1, #BAR_PREFIX) ~= BAR_PREFIX then
        -- A whole profile (SettingsShare.lua's ASF1:/ASF2: strings) pasted here.
        if str:match("^ASF[12]:") then
            return nil, "That is a full profile, not one bar's look. Import it on the Profiles page."
        end
        return nil, BAD
    end
    local body, sum = str:sub(#BAR_PREFIX + 1):match("^([^:]*):(%x+)$")
    local payload = body and codec.Decode64(body)
    if not payload or codec.Checksum(payload) ~= sum then return nil, BAD end
    local section = payload:match("^@section=s(%a+)")
    if not section or not schema.NAMES[section] then return nil, BAD end
    local defaults = S.DEFAULTS.bars[section] or S.DEFAULTS[section]
    local values = {}
    for line in payload:gmatch("[^\n]+") do
        local path, tag, raw = line:match("^([%w_%.]+)=([nbs])(.*)$")
        local v
        if tag == "n" then v = tonumber(raw)
        elseif tag == "b" then v = raw == "1"
        elseif tag == "s" then v = codec.Unescape(raw) end
        local parts = {}
        if path and v ~= nil then
            for p in path:gmatch("[^%.]+") do parts[#parts + 1] = tonumber(p) or p end
        end
        local top = parts[1]
        local ok = #parts >= 1 and #parts <= MAX_DEPTH and type(top) == "string" and schema.Has(section, top)
        for i = 2, #parts do ok = ok and PathPart(parts[i]) end
        -- Within what the options allow (SettingsShare.lua's CleanNumber).
        if ok and type(v) == "number" then
            v = codec.CleanNumber(parts[#parts], v)
            ok = v ~= nil
        end
        if ok and #parts > 1 and type(v) ~= "number" then ok = false end
        -- A colour is never a plain value (SettingsShare.lua's COLOUR_KEYS).
        if ok and codec.ScalarWhereColourGoes(parts) then ok = false end
        if ok and type(v) == "string" then v = codec.CleanString(parts, v) end
        local d = ok and defaults and defaults[top]
        if ok and d ~= nil and type(d) ~= (#parts > 1 and "table" or type(v)) then ok = false end
        if ok then
            local t = values
            for i = 1, #parts - 1 do
                local p = parts[i]
                if t[p] == nil then t[p] = {} end
                if type(t[p]) ~= "table" then t = nil break end
                t = t[p]
            end
            if t and type(t[parts[#parts]]) ~= "table" then t[parts[#parts]] = v end
        end
    end
    local count = 0
    for k, v in pairs(values) do
        if GoodTable(v) then count = count + 1 else values[k] = nil end
    end
    if count == 0 then return nil, BAD end
    return { section = section, values = values }
end

