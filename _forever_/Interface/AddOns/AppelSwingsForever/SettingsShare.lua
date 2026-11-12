local _, addon_data = ...
local config = addon_data.config
local inner = config.inner
local SKINS, DEFAULTS, DEFAULTS_VERSION, DeepCopy = inner.SKINS, inner.DEFAULTS, inner.DEFAULTS_VERSION, inner.DeepCopy
local PutOnStyle, Profiles, WhoAmI, LoadSnapshot = inner.PutOnStyle, inner.Profiles, inner.WhoAmI, inner.LoadSnapshot

-- Sharing: settings as a text string (ported from AppelSwings).

--------------------------------------------------------------------------
-- Sharing: settings as a text string (ported from AppelSwings)
--------------------------------------------------------------------------

-- A profile travels as a string the player copies out and pastes in, so it
-- is untrusted input from another player:
--   * It is never run. The payload is parsed one line at a time by hand, and
--     a malformed line is skipped.
--   * Only the top-level settings listed in SHARED can be written, only
--     numbers, booleans and strings, and a value whose type differs from what
--     that setting holds by default is dropped.
--   * It loads like a saved profile: the same upgrades and defaults run over
--     it, and this character's own bookkeeping (NOT_IN_PROFILE) stays.
--
-- Format: "ASF2:" .. base64(payload) .. ":" .. checksum
-- Payload lines: path=Tvalue, T being n(umber) b(oolean) s(tring), or path=x
-- for a value cleared; path parts joined by dots. Strings are percent-escaped
-- so no value contains a separator. Only what differs from a new character on
-- the string's style is written; "ASF1:" strings carry everything.

do
    local SHARE_PREFIX = "ASF2:"
    -- Full strings, from before exports were cut to what differs; still read.
    local SHARE_PREFIX_FULL = "ASF1:"
    -- Everything a layout is made of, so an import looks exactly as it did
    -- where it was exported (the stack's flush/apart/gaps and the Style
    -- list's Äppel mark included).
    local SHARED = {
        bars = true, castbar = true, bands = true, positions = true, skin = true,
        font = true, font_path = true, locked = true, use_blizzard_castbar = true,
        ramp_version = true,
        stack_flush = true, stack_apart = true, stack_gaps = true, appel_look = true,
    }
    local SHARE_MAX_DEPTH = 6

    local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local B64_INV = {}
    for i = 1, #B64 do B64_INV[B64:sub(i, i)] = i - 1 end

    local function Encode64(data)
        local out = {}
        for i = 1, #data, 3 do
            local a, b, c = data:byte(i, i + 2)
            local v = a * 65536 + (b or 0) * 256 + (c or 0)
            out[#out + 1] = B64:sub(math.floor(v / 262144) + 1, math.floor(v / 262144) + 1)
                .. B64:sub(math.floor(v / 4096) % 64 + 1, math.floor(v / 4096) % 64 + 1)
                .. (b and B64:sub(math.floor(v / 64) % 64 + 1, math.floor(v / 64) % 64 + 1) or "=")
                .. (c and B64:sub(v % 64 + 1, v % 64 + 1) or "=")
        end
        return table.concat(out)
    end

    local function Decode64(data)
        data = data:gsub("[^%w%+/=]", "")
        local out = {}
        for i = 1, #data, 4 do
            local v1, v2 = B64_INV[data:sub(i, i)], B64_INV[data:sub(i + 1, i + 1)]
            if not v1 or not v2 then return nil end
            local v3, v4 = B64_INV[data:sub(i + 2, i + 2)], B64_INV[data:sub(i + 3, i + 3)]
            local v = v1 * 262144 + v2 * 4096 + (v3 or 0) * 64 + (v4 or 0)
            out[#out + 1] = string.char(math.floor(v / 65536))
                .. (v3 and string.char(math.floor(v / 256) % 256) or "")
                .. (v4 and string.char(v % 256) or "")
        end
        return table.concat(out)
    end

    -- A transcription guard, not a security measure: catches a string cut short
    -- by a chat window or a paste that lost its tail.
    local function Checksum(s)
        local h = 5381
        for i = 1, #s do h = (h * 33 + s:byte(i)) % 4294967296 end
        return string.format("%08x", h)
    end

    local function EscapeValue(s)
        return (s:gsub("[^%w%-%.%_ ]", function(c) return string.format("%%%02X", c:byte()) end))
    end

    local function UnescapeValue(s)
        return (s:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end))
    end

    local function NumberToText(v)
        if v == math.floor(v) and math.abs(v) < 1e14 then return string.format("%d", v) end
        return string.format("%.10g", v)
    end

    -- A pasted string is untrusted: its numbers stay within what the options
    -- let you pick (a width of 1e999 or -50 broke the bars), a colour's within
    -- 0..1, and anything else finite. key: the setting's last path part (a
    -- number for a colour's channel). nil: drop it.
    local RANGES = {
        -- Text sizes to 64, the Fonts page's limit (bars go to 200 tall).
        width = { 40, 600 }, height = { 8, 200 }, font_size = { 6, 64 }, clip_size = { 6, 40 },
        timer_size = { 6, 64 }, latency_size = { 6, 64 }, spam_size = { 6, 64 },
        ooc_alpha = { 0, 1 }, windup_width = { 1, 10 }, windup_height = { 10, 100 },
        move_tick_width = { 1, 400 }, move_tick_height = { 10, 100 },
        center_line_width = { 1, 10 }, center_line_height = { 10, 100 },        latency_offset_ms = { 0, 100 },
        -- As their boxes allow: Light strength, the clip timer's offsets.
        lap_strength = { 20, 150 }, clip_x = { -500, 500 }, clip_y = { -500, 500 },
        label_x = { -99, 99 }, label_y = { -99, 99 }, timer_x = { -99, 99 }, timer_y = { -99, 99 },
        spam_x = { -99, 99 }, spam_y = { -99, 99 },
    }
    local function CleanNumber(key, v)
        if v ~= v or v == math.huge or v == -math.huge then return nil end
        local r = type(key) == "number" and { 0, 1 } or RANGES[key]
        if r then return math.max(r[1], math.min(r[2], v)) end
        return v
    end

    -- A colour missing a channel (one cleared by hand) cannot be drawn: it
    -- goes, and the bar takes its default.
    local function DropBrokenColours(t, depth)
        if type(t) ~= "table" or depth > SHARE_MAX_DEPTH then return end
        for k, v in pairs(t) do
            if type(v) == "table" then
                local colour = v[1] ~= nil or v[2] ~= nil or v[3] ~= nil
                if colour and not (type(v[1]) == "number" and type(v[2]) == "number" and type(v[3]) == "number") then
                    t[k] = nil
                elseif not colour then
                    DropBrokenColours(v, depth + 1)
                end
            end
        end
    end

    -- Every setting that holds a colour, including the ones with no default
    -- (whose type DEFAULTS cannot vouch for), and the tables whose every
    -- entry is a colour. A plain value where a colour goes would be indexed
    -- as a table when drawn, every frame and every login.
    local COLOUR_KEYS = {
        color = true, font_color = true, bg_color = true, bg_tint = true,
        border_color = true, border_inner = true, pip_color = true,
        queue_color = true, queue_cleave_color = true, past_color = true,
        shot_glow_color = true, move_tick_color = true, center_line_color = true,
        windup_color = true, bouk_color = true, retry_color = true, spam_color = true, power_color = true,
        clip_good = true, clip_medium = true, clip_bad = true,
        multi_color = true, aimed_color = true, color_cast = true, color_channel = true, color_failed = true, latency_color = true,
    }
    local COLOUR_MAPS = { colors = true, power_colors = true }
    local function ScalarWhereColourGoes(parts)
        return COLOUR_KEYS[parts[#parts]] or COLOUR_MAPS[parts[#parts - 1]] or false
    end

    -- Text from another player: no control characters, and kept to a sane
    -- length. A bar's name is shown on screen, so it also loses UI escape
    -- codes (|T textures, |H links, colours).
    local function CleanString(parts, v)
        v = v:gsub("%c", "")
        local last, parent = parts[#parts], parts[#parts - 1]
        if last == "label" or parent == "labels" then
            return (v:gsub("|", ""):sub(1, 100))
        end
        return v:sub(1, 512)
    end

    local function ShareKey(k)
        if type(k) == "number" then return k == math.floor(k) and k >= 1 end
        return type(k) == "string" and k:match("^[%a_][%w_]*$") ~= nil
    end

    local function Emit(lines, p, v)
        local t = type(v)
        if t == "number" then
            lines[#lines + 1] = p .. "=n" .. NumberToText(v)
        elseif t == "boolean" then
            lines[#lines + 1] = p .. "=b" .. (v and "1" or "0")
        elseif t == "string" then
            lines[#lines + 1] = p .. "=s" .. EscapeValue(v)
        end
    end

    local function SameValue(a, b)
        if a == b then return true end
        return type(a) == "number" and type(b) == "number" and math.abs(a - b) < 1e-9
    end

    -- What a new character on this style has: the defaults with its preset on.
    -- A short string is read against this, so it only carries what differs.
    -- Undimmed: a string from before Retail's dim keeps its colours.
    local function Baseline(skin)
        local b = DeepCopy(DEFAULTS)
        b.skin = SKINS[skin] and skin or DEFAULTS.skin
        PutOnStyle(b, true)
        b.ramp_version = DEFAULTS_VERSION
        return b
    end

    -- Every value in tbl that differs from base.
    local function WalkDiff(tbl, base, path, depth, lines)
        if depth > SHARE_MAX_DEPTH then return end
        for k, v in pairs(tbl) do
            if ShareKey(k) and (path or SHARED[k]) then
                local p = path and (path .. "." .. tostring(k)) or tostring(k)
                -- Not "and ... or nil": that would turn a stored false into nil.
                local bv
                if type(base) == "table" then bv = base[k] end
                if type(v) == "table" then
                    WalkDiff(v, bv, p, depth + 1, lines)
                elseif not SameValue(v, bv) then
                    Emit(lines, p, v)
                end
            end
        end
    end

    -- Every value base has that tbl has cleared: "path=x", so the import clears
    -- it too rather than leaving the style's own.
    local function WalkCleared(base, tbl, path, depth, lines)
        if depth > SHARE_MAX_DEPTH then return end
        for k, bv in pairs(base) do
            if ShareKey(k) and (path or SHARED[k]) then
                local p = path and (path .. "." .. tostring(k)) or tostring(k)
                local v
                if type(tbl) == "table" then v = tbl[k] end
                if v == nil then
                    lines[#lines + 1] = p .. "=x"
                elseif type(bv) == "table" and type(v) == "table" then
                    WalkCleared(bv, v, p, depth + 1, lines)
                end
            end
        end
    end

    -- A layout (this character's settings, or a saved profile's) as a string of
    -- what differs from a new character on its style, sorted so the same
    -- settings always give the same string. The style and version always go in.
    -- name and by travel with it ("@" lines), so the import can save it as the
    -- profile it was.
    -- The string pieces, for one bar's look as a string (Schema.lua).
    config.ShareCodec = {
        Encode64 = Encode64, Decode64 = Decode64, Checksum = Checksum,
        Escape = EscapeValue, Unescape = UnescapeValue, NumberToText = NumberToText,
        CleanNumber = CleanNumber, ScalarWhereColourGoes = ScalarWhereColourGoes,
        CleanString = CleanString,
    }

    function config.ExportString(settings, name, by)
        local db = settings or config.DB()
        if not name then
            name = (UnitName("player") or "Imported") .. "'s settings"
            by = WhoAmI()
        end
        local lines = { "@name=s" .. EscapeValue(name), "@by=s" .. EscapeValue(by or "?") }
        Emit(lines, "skin", db.skin or DEFAULTS.skin)
        Emit(lines, "ramp_version", db.ramp_version or DEFAULTS_VERSION)
        local base = Baseline(db.skin)
        base.skin, base.ramp_version = nil, nil
        WalkDiff(db, base, nil, 1, lines)
        WalkCleared(base, db, nil, 1, lines)
        -- Which bars are shown always goes in: a new character's own choice
        -- depends on its class (ranged, the range check), so a hunter's
        -- string read by a warrior would otherwise show other bars.
        for slot, b in pairs(db.bars or {}) do
            if type(b) == "table" and type(b.hidden) == "boolean" then
                Emit(lines, "bars." .. slot .. ".hidden", b.hidden)
            end
        end
        if db.bands and type(db.bands.enabled) == "boolean" then
            Emit(lines, "bands.enabled", db.bands.enabled)
        end
        -- skin and ramp_version were written above; drop the walk's copies.
        local seen, out = {}, {}
        for _, l in ipairs(lines) do
            if not seen[l] then seen[l] = true; out[#out + 1] = l end
        end
        table.sort(out)
        local payload = table.concat(out, "\n")
        return SHARE_PREFIX .. Encode64(payload) .. ":" .. Checksum(payload)
    end

    -- The type a setting holds by default, if DEFAULTS knows it.
    local function DefaultType(parts)
        local t = DEFAULTS
        for i = 1, #parts do
            if type(t) ~= "table" then return nil end
            t = t[parts[i]]
        end
        return t ~= nil and type(t) or nil
    end

    -- Parses a string into a settings table. Nothing is written here. Returns the
    -- table, how many values it set, and its name and who saved it; or nil and a
    -- reason. A short string (SHARE_PREFIX) starts from a new character on its
    -- style; a full one (SHARE_PREFIX_FULL, older exports) from nothing.
    function config.ParseShare(str)
        if type(str) ~= "string" then return nil, "That is not a settings string." end
        str = str:gsub("%s", "")
        local short = str:sub(1, #SHARE_PREFIX) == SHARE_PREFIX
        local prefix = short and SHARE_PREFIX or SHARE_PREFIX_FULL
        if str:sub(1, #prefix) ~= prefix then
            -- One bar's look (a bar page's Share), pasted here by mistake: say
            -- which bar it is and where it goes.
            local sc = addon_data.schema
            local taken = sc and sc.ParseBarString(str)
            if taken then
                return nil, "That is the " .. sc.NAMES[taken.section] .. " bar's look, not a full "
                    .. "profile. To use it, go to a bar's page, right-click Paste at the bottom "
                    .. "and pick \"Paste a shared string...\"."
            end
            -- A bar page's Copy keeps the look inside the addon only, so
            -- after it Ctrl+V pastes whatever was copied before.
            local clip = AppelSwingsForeverClipboard
            if type(clip) == "table" and type(clip.string) == "string" then
                return nil, "That does not look like an AppelSwingsForever settings string. "
                    .. "Note: a bar's Copy button keeps its look inside the addon for Paste, "
                    .. "not for Ctrl+V. For a string you can paste anywhere, use Share."
            end
            return nil, "That does not look like an AppelSwingsForever settings string."
        end
        local body, sum = str:sub(#prefix + 1):match("^([^:]*):(%x+)$")
        if not body then return nil, "The settings string is incomplete." end
        local payload = Decode64(body)
        if not payload then return nil, "The settings string is damaged." end
        if Checksum(payload) ~= sum then
            return nil, "The settings string is damaged or was cut short."
        end

        local lines = {}
        for line in payload:gmatch("[^\n]+") do lines[#lines + 1] = line end
        local out, count, meta = {}, 0, {}
        if short then
            local skin
            for _, line in ipairs(lines) do
                skin = skin or line:match("^skin=s([%w_]+)$")
            end
            out = Baseline(skin)
        end
        for _, line in ipairs(lines) do
            -- The profile's name and who saved it: text only, kept short and
            -- stripped of anything that is not printable.
            local mk, mv = line:match("^@(%a+)=s(.*)$")
            if mk == "name" or mk == "by" then
                meta[mk] = UnescapeValue(mv):gsub("[%c|]", ""):sub(1, 32)
            end
            local path, tag, raw = line:match("^([%w_%.]+)=(%a)(.*)$")
            local v
            if tag == "n" then v = tonumber(raw)
            elseif tag == "b" then v = (raw == "1")
            elseif tag == "s" then v = UnescapeValue(raw) end
            local clear = short and tag == "x"
            local parts = {}
            if path and (v ~= nil or clear) then
                for part in path:gmatch("[^%.]+") do parts[#parts + 1] = tonumber(part) or part end
            end
            local ok = #parts >= 1 and #parts <= SHARE_MAX_DEPTH + 1 and SHARED[parts[1]]
            for i = 1, #parts do ok = ok and ShareKey(parts[i]) end
            if ok and type(v) == "number" then
                v = CleanNumber(parts[#parts], v)
                ok = v ~= nil
            end
            if ok and not clear and ScalarWhereColourGoes(parts) then ok = false end
            if ok and type(v) == "string" then v = CleanString(parts, v) end
            local want = ok and not clear and DefaultType(parts)
            if ok and (clear or not want or want == type(v)) then
                -- Walk to the parent; a step that is already a value blocks it.
                local t = out
                for i = 1, #parts - 1 do
                    local k = parts[i]
                    if t[k] == nil then
                        if clear then t = nil break end
                        t[k] = {}
                    end
                    if type(t[k]) ~= "table" then t = nil break end
                    t = t[k]
                end
                local last = parts[#parts]
                if t and clear then
                    t[last] = nil
                    count = count + 1
                elseif t and type(t[last]) ~= "table" then
                    t[last] = v
                    count = count + 1
                end
            end
        end
        if count == 0 then return nil, "The settings string carried nothing to apply." end
        DropBrokenColours(out, 1)
        return out, count, meta
    end

    -- Saves the string as a profile under the name it came with (" (2)" and on
    -- when that name is taken), then puts it in place of this character's
    -- settings. Parse first, so a bad paste never touches anything. Returns
    -- ok, the profile's name (or a reason), and how many values it held.
    function config.ImportString(str)
        local settings, count, meta = config.ParseShare(str)
        if not settings then return false, count end
        -- Without its version every upgrade since the first would run over it.
        settings.ramp_version = settings.ramp_version or DEFAULTS_VERSION
        local base = (meta.name and meta.name:match("%S") and meta.name) or "Imported"
        local name, n = base, 1
        while Profiles()[name] do
            n = n + 1
            name = base .. " (" .. n .. ")"
        end
        Profiles()[name] = { saved_by = meta.by or "?", settings = DeepCopy(settings) }
        LoadSnapshot(settings)
        if config.RefreshProfiles then config.RefreshProfiles() end
        return true, name, count
    end
end

