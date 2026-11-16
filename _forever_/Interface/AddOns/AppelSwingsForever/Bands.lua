local addon_name, addon_data = ...

local bands = {}
addon_data.bands = bands

-- Every ID verified on Forever 1.60.1.69913 (answers true/false, never nil).
-- Vanilla-era only, from LibRangeCheck-3.0's isEra tables: TBC/WotLK IDs
-- cannot resolve here and would silently drop a rung.
local LADDER = {
    -- Single item on purpose: see MELEE_CHECK_ITEM.
    { band = "MELEE", items = { 16114 } },
    { band = "Y10",   items = { 17626, 10699, 17689 } },
    { band = "Y15",   items = { 4559 } },
    { band = "Y20",   items = { 10645, 1191, 4388 } },
    { band = "Y25",   items = { 13289 } },
    { band = "Y30",   items = { 7734, 17202, 835, 2091 } },
    { band = "Y35",   items = { 18904, 1399, 1402 } },
}

local LABEL_DEFAULT = {
    MELEE = "Melee", Y10 = "10 yd", Y15 = "15 yd", Y20 = "20 yd",
    Y25 = "25 yd", Y30 = "30 yd", Y35 = "35 yd", OOR = "Out of range",
    DEAD = "Dead zone", MAX = "Max range", MARK = "Hunter's Mark",
    PREVIEW = "Range check",
}
bands.LABEL = {}
for k, v in pairs(LABEL_DEFAULT) do bands.LABEL[k] = v end

-- Resolved once: indexing a missing C_Item inside pcall's arguments would throw.
local ItemRangeAPI = C_Item and C_Item.IsItemInRange

-- The range APIs answer true/false or 1/0; anything else is "unknown" (nil).
local function NormalizeRange(r)
    -- Forever can hide the answer (a secret value cannot be compared).
    if issecretvalue and issecretvalue(r) then return nil end
    if r == true or r == 1 then return true end
    if r == false or r == 0 then return false end
    return nil
end

-- The modern client protects item range checks on enemies in combat (other
-- range addons skip them there); Forever's docs do not say. If the game ever
-- blocks one, the items count as unknown in combat from then on, and the
-- spells decide. pcall cannot catch a block: the game's event names it.
-- CheckInteractDistance the same (Yards.lua asks it too).
-- A block is remembered in the saved settings for this client build
-- (range_blocked), so it happens once, not again after every /reload; a new
-- build asks again, in case the rules changed.
local blocked = {}
local BUILD = GetBuildInfo and select(2, GetBuildInfo()) or "?"
local function NoteBlocked(who, fn)
    if who ~= addon_name or type(fn) ~= "string" then return end
    local kind = (fn:find("IsItemInRange", 1, true) and "items")
        or (fn:find("CheckInteractDistance", 1, true) and "interact") or nil
    if not kind then return end
    blocked[kind] = true
    local db = AppelSwingsForeverDB
    if type(db) == "table" then
        db.range_blocked = type(db.range_blocked) == "table" and db.range_blocked or {}
        db.range_blocked[kind] = BUILD
    end
end
addon_data.core.RegisterEvent("ADDON_ACTION_BLOCKED", NoteBlocked)
addon_data.core.RegisterEvent("ADDON_ACTION_FORBIDDEN", NoteBlocked)
-- kind: "items" or "interact". True while that check must not be asked.
function bands.Blocked(kind)
    if not InCombatLockdown() then return false end
    if blocked[kind] then return true end
    local db = AppelSwingsForeverDB
    local saved = type(db) == "table" and db.range_blocked
    return type(saved) == "table" and saved[kind] == BUILD
end

-- One answer per check per frame for the target. The range strip, the yards
-- readout and the ranged bar's windup zone ask the same checks, often in the
-- same frame, and within a frame the game's answer cannot change. NONE marks
-- a kept "no answer". Forgotten on a target change.
local NONE = {}
local itemMemo, spellMemo, memoFrame = {}, {}, -1
local function MemoFor(unit, memo)
    -- Only inside the per-frame update: an event between frames asks afresh.
    if unit ~= "target" or not addon_data.core.inUpdate then return nil end
    local f = addon_data.core.frameNo
    if f ~= memoFrame then
        memoFrame = f
        wipe(itemMemo)
        wipe(spellMemo)
    end
    return memo
end

local function ItemInRange(id, unit)
    if not ItemRangeAPI then return nil end
    if bands.Blocked("items") then return nil end
    local memo = MemoFor(unit, itemMemo)
    if memo then
        local kept = memo[id]
        if kept == NONE then return nil end
        if kept ~= nil then return kept end
    end
    local ok, r = pcall(ItemRangeAPI, id, unit)
    local v
    if ok then v = NormalizeRange(r) end
    if memo then memo[id] = v == nil and NONE or v end
    return v
end

-- true wins; a false is only conclusive when nothing answered true; all-nil
-- stays nil so a dead rung does not masquerade as "out of range".
local function AnyInRange(items, unit)
    local sawFalse = false
    for i = 1, #items do
        local v = ItemInRange(items[i], unit)
        if v == true then return true end
        if v == false then sawFalse = true end
    end
    if sawFalse then return false end
    return nil
end

-- Melee = the class melee ability reaches AND Auto Shot does not (it has a
-- minimum range). Reach-correct with no hitbox table; from a classic-hunter
-- WeakAura. Spell NAMES are passed, which is what works on these clients.
local SPELL_AUTO_SHOT = 75
-- Hunter's Mark (~100 yd). Castable well past shooting range, so a hunter
-- gets a Hunter's Mark band between Max range and Out of range.
local SPELL_HUNTERS_MARK = 1130
local IS_HUNTER = select(2, UnitClass("player")) == "HUNTER"

-- Max range for casters: beyond the 35 yd item ladder, any of the class's
-- long-range spells still reaching. One per talent tree, so whichever range
-- talent the player has (Flame Throwing, Arctic Reach, Destructive Reach,
-- Nature's Reach...) shows up; IsSpellInRange reports the real, talented
-- range. Without such a talent nothing reaches past 35 and Max range stays
-- hidden. Hunters use Auto Shot instead (below); melee classes have none.
-- All 30 yd untalented, Fireball 35.
local MAX_SPELLS = ({
    MAGE    = { 133, 116 },         -- Fireball, Frostbolt
    WARLOCK = { 686, 172 },         -- Shadow Bolt, Corruption
    PRIEST  = { 585, 8092, 589 },   -- Smite, Mind Blast, Shadow Word: Pain
    SHAMAN  = { 403 },              -- Lightning Bolt
    DRUID   = { 5176, 8921 },       -- Wrath, Moonfire
})[select(2, UnitClass("player"))]

-- The first of these that answers decides melee. Druids: Claw for cat form,
-- Maul for bear. Shamans only with Stormstrike (talent). Paladins: Forever's
-- Holy Strike (level 1; 457848 or 17284 per the player, unconfirmed, its
-- name as a backup) and
-- Hammer of the Righteous (Protection; by name, ID not known: English
-- clients only), and Crusader Strike in case it turns up.
local MELEE_SPELLS = ({
    HUNTER  = { 2974 },          -- Wing Clip
    WARRIOR = { 1715 },          -- Hamstring
    ROGUE   = { 1752 },          -- Sinister Strike
    DRUID   = { 1082, 6807 },    -- Claw, Maul
    SHAMAN  = { 17364 },         -- Stormstrike
    PALADIN = { 457848, 17284, "Holy Strike", "Hammer of the Righteous", 35395 },
})[select(2, UnitClass("player"))] or {}

local function LookupSpellName(id)
    if C_Spell and C_Spell.GetSpellInfo then
        local ok, info = pcall(C_Spell.GetSpellInfo, id)
        if ok and type(info) == "table" and info.name then return info.name end
        if ok and type(info) == "string" then return info end
    end
    if GetSpellInfo then
        local ok, name = pcall(GetSpellInfo, id)
        if ok and name then return name end
    end
    return nil
end

-- Cached: C_Spell.GetSpellInfo builds a new table per call, and this runs at
-- 20Hz. Only found names are kept, so a lookup that fails early is retried.
local spellNames = {}
local function SpellName(id)
    if not id then return nil end
    local name = spellNames[id]
    if name then return name end
    name = LookupSpellName(id)
    spellNames[id] = name
    return name
end
addon_data.core.RegisterEvent("SPELLS_CHANGED", function() wipe(spellNames) end)

local SpellInRangeNow  -- below
local function SpellInRange(id, unit)
    local memo = id ~= nil and MemoFor(unit, spellMemo) or nil
    if memo then
        local kept = memo[id]
        if kept == NONE then return nil end
        if kept ~= nil then return kept end
    end
    local v = SpellInRangeNow(id, unit)
    if memo then memo[id] = v == nil and NONE or v end
    return v
end
function SpellInRangeNow(id, unit)
    local name = SpellName(id)
    if name and IsSpellInRange then
        local ok, r = pcall(IsSpellInRange, name, unit)
        if ok then
            local v = NormalizeRange(r)
            if v ~= nil then return v end
        end
    end
    if C_Spell and C_Spell.IsSpellInRange then
        local ok, r = pcall(C_Spell.IsSpellInRange, id, unit)
        if ok then
            local v = NormalizeRange(r)
            if v ~= nil then return v end
        end
    end
    return nil
end

-- Fallback for a character without its melee ability (Wing Clip is level 12):
-- AppelSwings' ~5 yd item check, which ignores combat reach.
-- ONE item deliberately: with LibRangeCheck's other 5 yd items, any one with a
-- longer real range here reported melee from across a clearing.
local MELEE_CHECK_ITEM = 16114

local function MeleeFallback(unit)
    local v = ItemInRange(MELEE_CHECK_ITEM, unit)
    if v ~= nil then return v end
    -- Last resort: the closest interact distance.
    if CheckInteractDistance and not bands.Blocked("interact") then
        -- 3 (duel) is the shortest interact distance; 2 (trade) reaches farther.
        local ok, r = pcall(CheckInteractDistance, unit, 3)
        if ok and not (issecretvalue and issecretvalue(r)) then return (r == 1 or r == true) end
    end
    return nil
end

-- A druid's Claw and Maul only count in their own form. In caster form one
-- of them said "in range" from 40 yd away, so the readout stuck on Melee.
local IS_DRUID = select(2, UnitClass("player")) == "DRUID"
local DRUID_FORM_SPELL = { [1] = { 1082 }, [5] = { 6807 }, [8] = { 6807 } }
local NO_SPELLS = {}

-- Your melee ability's answer: true, false, or nil when there's none to ask.
local function MeleeSpellAnswer(unit)
    local list = MELEE_SPELLS
    if IS_DRUID then
        local ok, form = pcall(GetShapeshiftFormID)
        list = ok and form and not (issecretvalue and issecretvalue(form))
            and DRUID_FORM_SPELL[form] or NO_SPELLS
    end
    -- Any in range wins.
    local melee
    for i = 1, #list do
        local v = SpellInRange(list[i], unit)
        if v == true then melee = true break end
        if v == false then melee = false end
    end
    -- A spell the current stance or form can't use (Hamstring in Defensive
    -- Stance, Stormstrike in Ghost Wolf) may say "in range" from anywhere.
    -- Past the 20 yd items nothing is in melee, so then it's no answer.
    -- Hunters keep Wing Clip as it is.
    if melee and not IS_HUNTER and AnyInRange(LADDER[4].items, unit) == false then
        return nil
    end
    return melee
end

-- Second return: the Auto Shot answer when it was asked (nil otherwise), so
-- Current() does not ask it twice.
local function MeleeCheck(unit)
    local melee = MeleeSpellAnswer(unit)
    if melee == nil then
        -- No melee ability to ask: fall back to the item check.
        return MeleeFallback(unit)
    end
    -- All say out of range: they may all be unusable here (a caster-form
    -- druid), so the ~5 yd item gets a say (not the interact distance, which
    -- reaches past melee).
    if melee == false and ItemInRange(MELEE_CHECK_ITEM, unit) ~= true then return false end
    local auto = SpellInRange(SPELL_AUTO_SHOT, unit)
    -- No Auto Shot (not a hunter): the melee ability is the whole answer.
    if auto == nil then return true end
    -- Auto Shot reaching means we are beyond its minimum range, so not melee.
    return auto == false, auto
end

-- Only a living, attackable target gets a readout.
local function ValidTarget(unit)
    if not UnitExists(unit) then return false end
    if UnitIsDeadOrGhost(unit) then return false end
    if not UnitCanAttack("player", unit) then return false end
    return true
end

-- Shared with Yards.lua, which asks every rung itself.
bands.LADDER, bands.AnyInRange, bands.SpellInRange, bands.ValidTarget =
    LADDER, AnyInRange, SpellInRange, ValidTarget

-- A band switched off in the options is skipped, so the readout falls through
-- to the next band farther out.
local function Off(key) return bands.hidden and bands.hidden[key] end

-- Your target is in melee reach (true), out of it (false), or unknown (nil).
-- For /asf yards: your melee ability's own answer and Auto Shot's, apart
-- (InMelee says melee only when the first reaches and the second does not).
function bands.MeleeParts(unit)
    return MeleeSpellAnswer(unit), SpellInRange(SPELL_AUTO_SHOT, unit)
end

function bands.InMelee()
    if not ValidTarget("target") then return false end
    return (MeleeCheck("target"))
end

-- How long after a target switch "out of range" answers are not trusted (s).
-- A stale answer only ever says "out of range", so the first item check
-- saying "in range" ends it at once (bands.fresh; Yards.lua asks up to 100
-- yd). Only a target past every item check waits all of it.
local SETTLE = 0.3
function bands.Settling()
    return not bands.fresh and GetTime() - (bands.targetAt or 0) < SETTLE
end

-- The band key; nil: no valid target; false: not known yet (just switched).
function bands.Current()
    if not ValidTarget("target") then return nil end

    local melee, auto = MeleeCheck("target")
    if melee == true and not Off("MELEE") then return "MELEE" end

    -- Auto Shot answers what the items cannot: inside its minimum range (dead
    -- zone), or still shootable past 35 yd (Hawk Eye). nil without Auto Shot.
    if auto == nil then auto = SpellInRange(SPELL_AUTO_SHOT, "target") end

    for i = 2, #LADDER do
        if AnyInRange(LADDER[i].items, "target") == true then
            bands.fresh = true
            -- Inside 20 yd with Auto Shot refusing: the dead zone. Not when the
            -- melee ability reaches (Melee switched off falls to 10 yd, not to
            -- a dead zone the player is not in).
            if auto == false and melee ~= true and i <= 4 and not Off("DEAD") then
                return "DEAD"
            end
            if not Off(LADDER[i].band) then return LADDER[i].band end
        end
    end
    -- Just after a target switch the checks still answer "out of range" for
    -- a moment: it fell through to Max range, then Out of range, a flash on
    -- every switch. A near band needs an "in range", which a
    -- stale answer never gives, so only these far ones wait. false: not
    -- known yet, look again next poll.
    if bands.Settling() then return false end
    -- Max range: the furthest this character can act on the target. Hunters
    -- use Auto Shot (Hawk Eye already widens it to the spec's true max);
    -- casters any of their long-range spells. Melee classes have neither and
    -- fall through to Out of range.
    if not Off("MAX") then
        if auto == true then return "MAX" end
        if MAX_SPELLS then
            for i = 1, #MAX_SPELLS do
                if SpellInRange(MAX_SPELLS[i], "target") == true then return "MAX" end
            end
        end
    end
    -- Past shooting range but a hunter can still tag the target with Hunter's
    -- Mark: its own band, between Max range and Out of range. Other classes
    -- never reach it (the Mark check answers nil for a spell they do not know).
    if IS_HUNTER and not Off("MARK")
        and SpellInRange(SPELL_HUNTERS_MARK, "target") == true then
        return "MARK"
    end
    if Off("OOR") then return nil end
    return "OOR"
end

-- An uncached item answers nil, so load every rung at login.
addon_data.core.RegisterEvent("PLAYER_LOGIN", function()
    if not (C_Item and C_Item.RequestLoadItemDataByID) then return end
    for i = 1, #LADDER do
        for j = 1, #LADDER[i].items do
            pcall(C_Item.RequestLoadItemDataByID, LADDER[i].items[j])
        end
    end
end)

-- One readout showing only the current band; the colour carries the distance.
local STRIP_W, STRIP_H = 110, 25

-- Built around where a hunter WANTS to be: melee green (weave lands), 10 yd
-- red (dead zone), then orange/amber out to teal and blue, grey for nothing.
local BAND_COLOR = {
    MELEE = { 0.20, 0.85, 0.30, 1 },
    Y10   = { 0.90, 0.20, 0.15, 1 },
    Y15   = { 0.95, 0.45, 0.15, 1 },
    Y20   = { 0.95, 0.75, 0.20, 1 },
    Y25   = { 0.80, 0.85, 0.25, 1 },
    Y30   = { 0.25, 0.75, 0.65, 1 },
    Y35   = { 0.30, 0.60, 0.90, 1 },
    MAX   = { 0.55, 0.40, 0.85, 1 },
    -- Rose: can't shoot, can Mark. Clear of Max range's violet and of the
    -- reds near you.
    MARK  = { 0.85, 0.45, 0.60, 1 },
    DEAD  = { 0.38, 0.03, 0.08, 1 },
    -- Neutral grey: out of range has nothing to tell you.
    OOR   = { 0.45, 0.45, 0.45, 1 },
}

-- Under the castbar look the band colour tints Blizzard's stone BACKGROUND art
-- instead of covering it with a fill. A tint alone is too dark (the stone is
-- ~1/3 brightness), so it is lifted mostly multiplicatively - an added copy of
-- the art, which keeps the stone's texture contrast - plus a small flat offset:
--     result = c x (2 x s + STONE_ADD_ALPHA)     (~0.89 x colour at the mean)
-- A flat lift alone bright enough to match the bars flattens the texture away.
local STONE_ADD_ALPHA = 0.25

-- The added copy of the background art: made on first use, and matched to the
-- stone on every use (it runs only on a band change), so a new style or size
-- never leaves it on the old art or crop.
local function StoneBoost()
    local strip = bands.strip
    local atlas = strip.cbBG and strip.cbBG.GetAtlas and strip.cbBG:GetAtlas()
    local b = strip.stoneBoost
    if not atlas then
        if b then b:Hide() end
        return nil
    end
    if not b then
        b = strip:CreateTexture(nil, "BACKGROUND", nil, 0)
        b:SetBlendMode("ADD")
        strip.stoneBoost = b
    end
    if not addon_data.swing.SafeAtlas(b, atlas) then
        b:Hide()
        return nil
    end
    b:ClearAllPoints()
    b:SetAllPoints(strip.cbBG)
    -- The same (end-cut) crop as the stone it brightens, so they line up.
    b:SetTexCoord(strip.cbBG:GetTexCoord())
    return b
end

local strip = CreateFrame("Frame", "AppelSwingsForeverBandStrip", UIParent)
strip:SetSize(STRIP_W, STRIP_H)
strip:SetPoint("CENTER", UIParent, "CENTER", 0, -175)
addon_data.swing.MakeDraggable(strip)
bands.strip = strip

-- Narrow frame: ask for the three-piece frame art so the sides stay even.
strip.cbThreeSlice = true

strip.bg = strip:CreateTexture(nil, "BACKGROUND")
strip.bg:SetAllPoints()
strip.bg:SetColorTexture(0, 0, 0, 0.6)

-- The band colour is a full-width fill over the background.
strip.fill = strip:CreateTexture(nil, "ARTWORK")
strip.fill:SetAllPoints()

strip.text = strip:CreateFontString(nil, "OVERLAY", "GameFontNormal")
strip.text:SetPoint("CENTER")
strip.text:SetTextColor(1, 1, 1, 1)
strip.text:SetText("")

-- Frames show by default; hidden until the first target.
strip:Hide()

function bands.SetPreview(on)
    bands.preview = on and true or false
    bands.dirty = true
end

-- The band the options' stand-in shows: the one selected on the ribbon.
function bands.SetPreviewBand(key)
    bands.previewKey = key
    bands.dirty = true
end

function bands.ApplyStyle(cfg)
    if not cfg then return end
    bands.enabled = cfg.enabled ~= false
    bands.ooc_alpha = cfg.ooc_alpha or 1
    bands.showYards = cfg.show_yards == true
    bands.noUnit = cfg.yards_no_unit == true

    strip:SetSize(cfg.width or 110, cfg.height or 25)
    bands.texture_path = cfg.texture_path
    bands.texture_atlas = cfg.texture_atlas

    local bg = cfg.bg_color or { 0, 0, 0, 0.6 }
    strip.bg:SetVertexColor(1, 1, 1, 1)
    strip.bg:SetColorTexture(bg[1], bg[2], bg[3], bg[4] or 0.6)

    -- The frame, background and border, as on the swing bars (no pip); the
    -- readout's castbar frame is on unless turned off. True when the border
    -- is the swing timer frame.
    local sw = addon_data.swing
    local swingArt = sw.ApplyBorder(strip, cfg, true)
    if swingArt then
        -- Colour goes in the fill: this style's background art is nearly
        -- black, so tinting it would leave the readout grey.
        strip.stBG:SetDesaturated(false)
        strip.stBG:SetVertexColor(1, 1, 1, 1)
        -- Not a progress bar: the fill runs the whole track.
        local ix = strip.track and strip.track[1] or 0
        local iy = strip.track and strip.track[2] or 0
        strip.fill:ClearAllPoints()
        strip.fill:SetPoint("TOPLEFT", strip, "TOPLEFT", ix, -iy)
        strip.fill:SetPoint("BOTTOMRIGHT", strip, "BOTTOMRIGHT", -ix, iy)
        bands.tintFrameBG = false
    else
        strip.fill:ClearAllPoints()
        strip.fill:SetAllPoints()

        -- With the castbar look's stone visible (Retail grey), the band
        -- colour tints the stone instead of a fill. A texture the user
        -- picked wins and goes back to an ordinary fill.
        local ownTexture = (cfg.texture_atlas and cfg.texture_atlas ~= "")
            or (cfg.texture_path and cfg.texture_path ~= "")
        bands.tintFrameBG = (strip.blizzFrame and strip.cbBG and strip.cbBG:IsShown()
            and (cfg.bg_mode or "blizzard") == "blizzard"
            and not cfg.bg_tint and not ownTexture) and true or false
    end

    -- The dead-zone meter, inside whatever frame the readout wears now.
    bands.meter = cfg.dz_meter == true
    bands.meterInstOnly = cfg.dz_inst_only == true
    -- Band sounds (BandSounds.lua): band -> sound name; the sound channel.
    bands.sounds = type(cfg.sounds) == "table" and cfg.sounds or nil
    bands.soundChannel = cfg.sound_channel or "Master"
    -- The blocks' look: the row running Dead zone to Melee colour (on unless
    -- unticked) or the Dead zone colour all along; their texture
    -- (bands.MeterLook).
    bands.meterGrad = cfg.dz_gradient ~= false
    local kind, value = bands.MeterLook(cfg)
    bands.meterTex = kind ~= "flat" and value or nil
    bands.meterAtlas = kind == "atlas"
    bands.LayoutMeter()

    sw.SetFontSafe(strip.text, cfg.font_path or STANDARD_TEXT_FONT, cfg.font_size or 15, cfg.font_flags, cfg.font_shadow)
    sw.PlaceText(strip.text, strip, cfg.label_pos or "CENTER", cfg.label_x, cfg.label_y, 4)
    local tc = cfg.font_color or { 1, 1, 1, 1 }
    bands.fontColor = tc
    strip.text:SetTextColor(tc[1], tc[2], tc[3], tc[4] or 1)

    if cfg.colors then
        -- Copied in place: no allocations per apply.
        for key, c in pairs(cfg.colors) do
            local dst = BAND_COLOR[key]
            if dst and type(c) == "table" then
                dst[1], dst[2], dst[3], dst[4] = c[1], c[2], c[3], c[4]
            end
        end
    end
    if cfg.labels then
        for key, def in pairs(LABEL_DEFAULT) do
            if key ~= "PREVIEW" then
                local s = cfg.labels[key]
                -- An empty name is kept: the strip shows no text.
                bands.LABEL[key] = type(s) == "string" and s or def
            end
        end
    else
        for key, def in pairs(LABEL_DEFAULT) do
            if key ~= "PREVIEW" then bands.LABEL[key] = def end
        end
    end

    -- Bands the user switched off, skipped in Current (a disabled band falls
    -- through to the next one out). Rebuilt each apply.
    bands.hidden = {}
    if type(cfg.bands_off) == "table" then
        for key, v in pairs(cfg.bands_off) do if v then bands.hidden[key] = true end end
    end

    -- Colour is repainted only on a band change, so force one.
    bands.dirty = true
    if not bands.enabled and not bands.editPreview then strip:Hide() end
end

-- Polled at 20Hz: there is no event for "the target moved". Out of combat
-- 10Hz is plenty for a band, unless the yards (a moving number) show.
local POLL, POLL_IDLE = 0.05, 0.1
-- Sentinel, not nil: nil is a legitimate Current() result (no valid target).
local acc, lastBand = 0, "unset"
-- The strip shows at once and fades down with the swing bars.
local sw = addon_data.swing
-- Combat starting or ending polls on the next frame, so the strip shows or
-- fades with the swing bars instead of up to a poll later.
local function PollNow() acc = math.huge end
addon_data.core.RegisterEvent("PLAYER_REGEN_ENABLED", PollNow)
addon_data.core.RegisterEvent("PLAYER_REGEN_DISABLED", PollNow)

-- The band's name, or with "Show yards" ticked only the yards: nothing until
-- Yards.lua knows them (the band's name meanwhile read as a flash before the
-- number). The options stand-in keeps its name.
local function Label(cur)
    if bands.showYards and cur ~= "PREVIEW" then
        local y = addon_data.yards and addon_data.yards.Text()
        if y and bands.noUnit then y = y:gsub(" yd$", "") end
        return y or ""
    end
    return bands.LABEL[cur] or cur
end

-- "Show yards" mode is text only: every piece of the box (background, fill,
-- border, frame art) goes see-through and the text wears the band's colour.
-- Alpha, not Hide, so the box's own show/hide logic is left alone; the
-- frame keeps its size, so it can still be dragged.
-- The readout's text, only set when it changes (this runs 10-20 times a
-- second and the yards mostly stand still).
local function SetLabel(text)
    strip.asfWant = text
    -- Around the dead-zone blocks the words change only while the text is
    -- faded out (the dzmeter ticker): a crossing can take a fraction of a
    -- second (you and a mob running at each other), and names swapping
    -- mid-fade looked wrong.
    if strip.dzShown then return end
    if text == strip.asfText then return end
    strip.asfText = text
    strip.text:SetText(text)
end

local function SetBoxShown(on)
    local a = on and 1 or 0
    for _, r in ipairs({ strip:GetRegions() }) do
        if r ~= strip.text then r:SetAlpha(a) end
    end
    for _, child in ipairs({ strip:GetChildren() }) do child:SetAlpha(a) end
end

-- The dead-zone meter ("Predict melee distance", cfg.dz_meter, off unless
-- ticked): in the dead zone
-- the readout's text and fill give way to a row of blocks on its dark
-- background, filling as you close in. Empty the moment Auto Shot stops
-- reaching; melee is the normal readout again (the game's own checks).
-- Between them it follows your own steps (MeterTarget), the front block
-- part-way. Blocks just behind the front are a little brighter, easing back
-- over DZ_SPAN blocks by distance alone, so no block ever changes in a step
-- and the bright end shows which way it is going.
-- The number of blocks follows the readout's width: about DZ_BOX_W each.
local DZ_BOX_W, DZ_FEWEST, DZ_MOST = 9, 4, 40
-- An unlit block: a dark neutral grey, see-through, so the coloured lit side
-- stands out from it on every texture and background.
local DZ_UNLIT = { 0.27, 0.27, 0.27, 0.55 }
local DZ_LIT_K, DZ_LIT_B = 1.8, 0.07    -- the row's red end: the Dead zone colour x 1.8 + 0.07
local DZ_HOT_K, DZ_HOT_B = 1.1, 0.08    -- right at the front: a block's colour x 1.1 + 0.08
local DZ_SPAN = 3               -- blocks the front's brightness eases back over
local DZ_INSET = 0.1            -- of the height, above and below the blocks
local DZ_EASE = 0.03            -- s: how quickly the fill follows
local DZ_NEAR = 0.97            -- the most it fills short of melee
local DZ_MAXV = 6               -- the most it moves per second (a crossing is ~1.4)
-- How far you walk across the dead zone, learned from your own crossings
-- (yards.LearnEdge "dz_depth"); this until three are in. Saved watches: a
-- crossing at run speed takes ~0.7 s.
local DZ_DEPTH, DZ_DEPTH_MIN, DZ_DEPTH_MAX = 4.5, 1.5, 8
local DZ_PASS_MAX = 2.5         -- s: a slower crossing (a stop, the mob moving) teaches nothing
local DZ_HEADING = 1            -- yd/s you must be moving at a flip to follow your steps
local DZ_MIN, DZ_REACH = 8, 3.2 -- the yards' ends when your steps can't be followed, until learned

-- Makes blocks up to n (kept once made; extras stay hidden). Flat white,
-- coloured by vertex colour every draw.
local function DzParts(n)
    if not strip.dzBox then
        strip.dzBox, strip.dzLit, strip.dzGeom = {}, {}, {}
        strip.dzN = 0
    end
    for i = #strip.dzBox + 1, n or 0 do
        local b = strip:CreateTexture(nil, "ARTWORK", nil, 1)
        b:SetColorTexture(1, 1, 1, 1)
        b:Hide()
        strip.dzBox[i] = b
        local l = strip:CreateTexture(nil, "ARTWORK", nil, 2)
        l:SetColorTexture(1, 1, 1, 1)
        l:Hide()
        strip.dzLit[i] = l
    end
    return strip.dzBox, strip.dzLit
end

local function MeterPx()
    return addon_data.core.PixelSize and addon_data.core.PixelSize() or 1
end
local function MeterInsetX(px)
    return math.max(strip.track and strip.track[1] or 0, 2 * px)
end

-- The blocks across a readout this wide: how many, and each one's left edge
-- and width, on whole pixels. The layout and the recommended width share it.
local function MeterRow(width, ix, px, out)
    local q = addon_data.core.QuantizePx
    local gap = 2 * px
    local w = width - 2 * ix
    local n = math.max(DZ_FEWEST, math.min(DZ_MOST, math.floor((w + gap) / (DZ_BOX_W + gap) + 0.5)))
    local each = (w - (n - 1) * gap) / n
    out = out or {}
    for i = 1, n do
        local x0 = q(ix + (i - 1) * (each + gap))
        local x1 = math.max(x0 + px, q(ix + i * each + (i - 1) * gap))
        out[i] = out[i] or {}
        out[i].x0, out[i].w = x0, x1 - x0
    end
    return n, out
end

-- The whole widths nearest the current one where every box comes out the
-- same width: up to below of them at or under it and above over it,
-- smallest first: { { width, boxes }, ... }.
function bands.MeterWidths(below, above)
    local cfg = addon_data.config and addon_data.config.DB and addon_data.config.DB().bands
    local cur = math.floor((cfg and cfg.width or strip:GetWidth()) + 0.5)
    local px = MeterPx()
    local ix = MeterInsetX(px)
    local scratch, out = {}, {}
    local function Even(width)
        local n, row = MeterRow(width, ix, px, scratch)
        for i = 2, n do
            if math.abs(row[i].w - row[1].w) > px * 0.01 then return nil end
        end
        return n
    end
    local nBelow, nAbove = 0, 0
    for k = 0, 560 do
        if nBelow < below and cur - k >= 40 then
            local n = Even(cur - k)
            if n then out[#out + 1], nBelow = { cur - k, n }, nBelow + 1 end
        end
        if k > 0 and nAbove < above and cur + k <= 600 then
            local n = Even(cur + k)
            if n then out[#out + 1], nAbove = { cur + k, n }, nAbove + 1 end
        end
        if nBelow >= below and nAbove >= above then break end
    end
    table.sort(out, function(a, b) return a[1] < b[1] end)
    return out
end

-- The boxes' texture from the Range check's settings: "flat", "file" (a
-- path) or "atlas" (Blizzard's art), and the path or atlas.
-- cfg.dz_texture: "flat", "bar" (follow the readout), "own" (dz_tex_path),
-- or nil: the style decides, the Blizzard bar texture on the Default and
-- Forever styles, flat on the rest.
local BLIZZARD_STYLES = { default = true, castbar = true }
bands.DZ_BLIZZARD = { name = "Blizzard", path = "Interface\\TargetingFrame\\UI-StatusBar" }
-- The Blizzard bar texture, when nothing is picked on those styles.
function bands.MeterBlizzard(cfg)
    if cfg.dz_texture ~= nil then return false end
    local style = cfg.style
    if not style then
        local db = addon_data.config and addon_data.config.DB and addon_data.config.DB()
        style = db and db.skin
    end
    return BLIZZARD_STYLES[style or "default"] == true
end
function bands.MeterLook(cfg)
    if cfg.dz_texture == "own" then
        local p = cfg.dz_tex_path
        if type(p) == "string" and p ~= "" then return "file", p end
        return "flat"
    end
    if bands.MeterBlizzard(cfg) then return "file", bands.DZ_BLIZZARD.path end
    if cfg.dz_texture ~= "bar" then return "flat" end
    local a, p = cfg.texture_atlas, cfg.texture_path
    if type(a) == "string" and a ~= "" then return "atlas", a end
    if type(p) == "string" and p ~= "" then return "file", p end
    return "flat"
end

-- Blizzard's art for the boxes: its file and its own crop, read once from a
-- fresh texture (an atlas set again keeps the last crop). Drawn as a plain
-- file, so no slicing or crop is left behind on the boxes.
local atlasArt = {}
local artProbe = CreateFrame("Frame")
artProbe:Hide()
local function AtlasArt(atlas)
    local a = atlasArt[atlas]
    if a ~= nil then return a or nil end
    local t = artProbe:CreateTexture()
    local ok = pcall(t.SetAtlas, t, atlas)
    local file = ok and t:GetTexture()
    local l, top, _, bottom, r = t:GetTexCoord()
    if file and l and r and top and bottom and r > l and bottom > top then
        a = { file = file, l = l, r = r, t = top, b = bottom }
    end
    atlasArt[atlas] = a or false
    return a
end

-- Laid out on every apply (size, border), on whole pixels.
function bands.LayoutMeter()
    local q = addon_data.core.QuantizePx
    local px = MeterPx()
    local ix = MeterInsetX(px)
    local iy = math.max(strip.track and strip.track[2] or 0, 2 * px)
    iy = q(iy + (strip:GetHeight() - 2 * iy) * DZ_INSET)
    local h = math.max(px, strip:GetHeight() - 2 * iy)
    local g = strip.dzGeom or {}
    local n = MeterRow(strip:GetWidth(), ix, px, g)
    local boxes, lits = DzParts(n)
    strip.dzGeom = g
    -- A count that shrank: the blocks past it go.
    for i = n + 1, #boxes do boxes[i]:Hide(); lits[i]:Hide() end
    strip.dzN = n
    -- New blocks (or a new texture) get their texture on the next show.
    strip.dzTexSet = nil
    g.h = h
    for i = 1, n do
        local x0, x1 = g[i].x0, g[i].x0 + g[i].w
        local b = boxes[i]
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", strip, "TOPLEFT", x0, -iy)
        b:SetSize(x1 - x0, h)
        local l = lits[i]
        l:ClearAllPoints()
        l:SetPoint("TOPLEFT", strip, "TOPLEFT", x0, -iy)
        l:SetHeight(h)
    end
    strip.dzDrawn = -1
    -- Showing now with a new count: shown again on the new layout, just as
    -- it was (fill, fade, leaving), so changing a setting doesn't restart it.
    if strip.dzShown and strip.dzColor then
        local p, x, leaving = strip.dzP, strip.dzX, strip.dzLeaving
        strip.dzShown = false
        bands.PaintMeter(true, strip.dzColor)
        strip.dzP, strip.dzX, strip.dzLeaving = p, x, leaving
        strip.dzDrawn = -1
        bands.ApplyMeterFade()
    end
end

-- "Only in dungeons and raids" (cfg.dz_inst_only): whether you're in one
-- now, not a battleground or arena. Asked when you change zone.
local inPvE = false
local function CheckInstance()
    local was = inPvE
    inPvE = false
    if IsInInstance then
        local ok, inside, kind = pcall(IsInInstance)
        -- A hidden answer counts as not in one (comparing one would error).
        local hidden = issecretvalue and (issecretvalue(inside) or issecretvalue(kind))
        inPvE = ok and not hidden and inside == true and (kind == "party" or kind == "raid") or false
    end
    if inPvE ~= was then bands.dirty = true end
end
addon_data.core.RegisterEvent("PLAYER_ENTERING_WORLD", CheckInstance)
addon_data.core.RegisterEvent("ZONE_CHANGED_NEW_AREA", CheckInstance)
-- The meter wanted here and now: on, a box to draw in, and the right place.
function bands.MeterWanted()
    return bands.meter and not bands.showYards and (not bands.meterInstOnly or inPvE) or false
end

-- Whether the meter stands in for the band's fill.
local function MeterOn(cur, standIn)
    return bands.MeterWanted() and not standIn and cur == "DEAD" or false
end

-- Your own position, read every frame (it changes only every few), carried
-- on along your velocity between readings. Plain numbers only.
local me = {}
local function Readable(v) return type(v) == "number" and not (issecretvalue and issecretvalue(v)) end
-- Moving: the addon's own flag (it counts a start only after 0.04 s), or
-- the game saying so outright (a hidden answer counts as no).
local function Moving()
    if sw.player.moving then return true end
    if not IsPlayerMoving then return false end
    local ok, v = pcall(IsPlayerMoving)
    return ok and not (issecretvalue and issecretvalue(v)) and v == true
end
local function TrackMe(now)
    local x, y
    if UnitPosition then
        local ok, a, b = pcall(UnitPosition, "player")
        if ok and Readable(a) and Readable(b) then x, y = a, b end
    end
    if not x then me.x = nil return end
    if not me.x then
        me.x, me.y, me.t, me.vx, me.vy = x, y, now, 0, 0
        me.hist = { { t = now, x = x, y = y } }
    elseif x ~= me.x or y ~= me.y then
        -- Each new reading and when it came, the last half second, so a
        -- flip's spot can be looked up once the readings have caught up.
        local h = me.hist
        h[#h + 1] = { t = now, x = x, y = y }
        while #h > 2 and now - h[1].t > 0.6 do table.remove(h, 1) end
        local dt = now - me.t
        if dt > 0 and dt < 0.5 then
            local k = math.min(1, dt / 0.1)
            me.vx = me.vx + ((x - me.x) / dt - me.vx) * k
            me.vy = me.vy + ((y - me.y) / dt - me.vy) * k
        else
            me.vx, me.vy = 0, 0
        end
        me.x, me.y, me.t = x, y, now
    elseif now - me.t > 0.12 then
        -- Unchanged that long: you stopped.
        me.vx, me.vy = 0, 0
    end
end
local function PosLag()
    local lag = tonumber(AppelSwingsForeverDB and AppelSwingsForeverDB.yards_lag) or 0.05
    return math.max(0, math.min(lag, 0.25))
end
-- The moment you stop, where the carried estimate had you: held until the
-- readings (which lag) have caught up, so the fill neither steps back nor
-- creeps on at a stop.
local function NoteStop(now)
    local mv = Moving()
    if me.wasMoving and not mv and me.x then
        local k = math.min(math.max(0, now - me.t), 0.15) + PosLag()
        me.stopAt, me.holdX, me.holdY = now, me.x + me.vx * k, me.y + me.vy * k
    elseif mv then
        me.stopAt = nil
    end
    me.wasMoving = mv
end
-- Where you really were at time t, from the readings that came in by now: a
-- reading shows where you were PosLag() before it came. nil until the
-- reading after that moment is in.
local function MeWas(t)
    local h = me.hist
    if not h then return nil end
    local at = t + PosLag()
    for i = 1, #h - 1 do
        local a, b = h[i], h[i + 1]
        if a.t <= at and at < b.t then
            local k = (at - a.t) / (b.t - a.t)
            return a.x + (b.x - a.x) * k, a.y + (b.y - a.y) * k
        end
    end
    -- Standing since: the last reading is where you were.
    local last = h[#h]
    if last and last.t <= at and not Moving() then return last.x, last.y end
end
-- Carried on past the last reading, and by how far the position lags the
-- range checks (Yards.lua learns it), so the fill keeps up with the flips.
local function MeAt(now)
    if not me.x then return nil end
    -- Stopped (the game says so): where you stopped, not carried on along
    -- the way you were going (that put a back-out's start a yard off);
    -- right after the stop, the spot it had you at then.
    if not Moving() then
        if me.stopAt and me.holdX and now - me.stopAt < PosLag() + 0.1 then return me.holdX, me.holdY end
        return me.x, me.y
    end
    local k = math.min(math.max(0, now - me.t), 0.15) + PosLag()
    return me.x + me.vx * k, me.y + me.vy * k
end

-- One crossing of the dead zone: where it began and the way you were going.
-- "in" fills from empty, "out" (backing out of melee) empties from full.
-- Without a heading at the flip (you stood still; the mob came to you), your
-- steps say nothing about the distance and the yards number is used.
local dzVisit = {}
local Depth, TargetNpc, LearnPace
local DZ_RUN = 7       -- yd/s: run speed, where yours is hidden
local function StartVisit(dir, now)
    dzVisit = { dir = dir, t0 = now }
    dzVisit.npc, dzVisit.guid = TargetNpc()
    dzVisit.depth, dzVisit.src = Depth(dzVisit.npc)
    local x, y = MeAt(now)
    if not x then
        -- No position (dungeons, raids): moving at the flip, the fill is
        -- paced by your moving time and keys (PaceNoPos).
        dzVisit.spd = Moving() and (bands.RunSpeed and bands.RunSpeed(now) or DZ_RUN) or 0
        dzVisit.self = Moving()
        return
    end
    dzVisit.x0, dzVisit.y0 = x, y
    -- Only while the game says you move: right after a stop the velocity
    -- still points the way you came (it read a back-out as walking in).
    local s = math.sqrt(me.vx * me.vx + me.vy * me.vy)
    dzVisit.spd = Moving() and s or 0
    if Moving() and s >= DZ_HEADING then dzVisit.hx, dzVisit.hy = me.vx / s, me.vy / s end
end
-- A visit the meter can't follow shows the plain readout instead: the mob
-- left melee while you stood (your steps say nothing), or the gap closed
-- much faster than you move (the mob ran at you too). Lost once, it stays
-- lost for the visit. Untrusted visits teach nothing.
local DZ_FAST = 1.25   -- closing this many times your own speed: the mob runs at you too
local function Distrust(why)
    if dzVisit.trust == false then return end
    dzVisit.trust, dzVisit.why = false, why
end
-- Yards walked since the visit's flip. Walking in: along the way you were
-- going (back the other way counts down; sideways not at all). Backing out:
-- straight-line distance from the flip, as any way out of melee is away.
local function Walked(now)
    local x, y = MeAt(now)
    if not (x and dzVisit.x0) then return nil end
    local dx, dy = x - dzVisit.x0, y - dzVisit.y0
    if dzVisit.dir == "out" then return math.sqrt(dx * dx + dy * dy) end
    -- A visit that followed the yards (you stood while the mob came) stays
    -- with them: switching to your steps from the flip point stepped back.
    if not dzVisit.hx and dzVisit.usedYards then return nil end
    if not dzVisit.hx then
        -- Started walking right at the edge (no speed measured yet at the
        -- flip): your first steps give the way, while you're moving. Walking
        -- away from there you'd be out again at once.
        local s = math.sqrt(dx * dx + dy * dy)
        if dzVisit.dir ~= "in" or not Moving() or s < 0.25 then return nil end
        dzVisit.hx, dzVisit.hy = dx / s, dy / s
    end
    return dx * dzVisit.hx + dy * dzVisit.hy
end
-- How far you walk across the dead zone, learned from walking in (those
-- crossings are nearly identical on one mob; backing out reads all over).
-- It depends on the mob's size (4.76 to 5.64 yd across six kinds in the
-- watches), so each kind of mob keeps its own, by creature id, from its
-- first crossing on; until then the general one. The same depth serves both
-- ways.
local function GeneralDepth()
    local y = addon_data.yards
    local function Ok(d) return d and d >= DZ_DEPTH_MIN and d <= DZ_DEPTH_MAX and d or nil end
    return y and y.Edge and (Ok(y.Edge("dz_depth_in")) or Ok(y.Edge("dz_depth"))) or DZ_DEPTH
end
-- The target's creature id and GUID (nil: a player, or hidden).
function TargetNpc()
    if not UnitGUID then return nil end
    local ok, g = pcall(UnitGUID, "target")
    if not ok or (issecretvalue and issecretvalue(g)) or type(g) ~= "string" then return nil end
    local kind = g:match("^(%a+)%-")
    if kind ~= "Creature" and kind ~= "Vehicle" then return nil end
    return tonumber(g:match("^%a+%-%d+%-%d+%-%d+%-%d+%-(%d+)%-")), g
end
local DZ_MOB_KEEP = 5      -- crossings kept per kind of mob
local DZ_MOB_ODD = 1       -- a lone first crossing this far off the general depth waits for a second
local DZ_MOB_AGREE = 0.3   -- two crossings that agree this closely are trusted
local function MobList(id, create)
    AppelSwingsForeverDB = AppelSwingsForeverDB or {}
    local db = AppelSwingsForeverDB
    db.yards_close = type(db.yards_close) == "table" and db.yards_close or {}
    local t = db.yards_close
    if create and type(t.dz_mob) ~= "table" then t.dz_mob = {} end
    local m = type(t.dz_mob) == "table" and t.dz_mob or nil
    if not (m and id) then return nil end
    if create and type(m[id]) ~= "table" then m[id] = {} end
    return m[id]
end
-- This kind of mob's own depth, or nil to use the general one. One crossing
-- counts unless it's far off the general depth (a mob closing in on you
-- shortens it); then it waits for a second that agrees; from three on, the
-- middle one.
local function MobDepth(id)
    local l = MobList(id)
    if not l or #l == 0 then return nil end
    if #l >= 3 then
        local s = {}
        for i = 1, #l do s[i] = l[i] end
        table.sort(s)
        return s[math.ceil(#s / 2)]
    end
    if #l == 2 then
        if math.abs(l[1] - l[2]) <= DZ_MOB_AGREE then return (l[1] + l[2]) / 2 end
        local g = GeneralDepth()
        local a, b = math.abs(l[1] - g), math.abs(l[2] - g)
        local near = a <= b and l[1] or l[2]
        return math.abs(near - g) <= DZ_MOB_ODD and near or nil
    end
    return math.abs(l[1] - GeneralDepth()) <= DZ_MOB_ODD and l[1] or nil
end
local function LearnMob(id, d)
    local l = MobList(id, true)
    if not l then return end
    l[#l + 1] = math.floor(d * 100 + 0.5) / 100
    while #l > DZ_MOB_KEEP do table.remove(l, 1) end
end
function Depth(npc)
    local d = npc and MobDepth(npc)
    if d then return d, "mob" end
    return GeneralDepth(), "general"
end

-- One row per visit for /asf watch (swing.NoteRange): how it ended, how
-- long it took, how far you walked against the depth used, the fill when it
-- ended, time sat near full or on the floor, the biggest one-frame step,
-- what drove the fill, and the yards number at both ends.
local function Num2(v) return v and string.format("%.2f", v) or "?" end
local function EndVisit(reason, now)
    local v = dzVisit
    dzVisit = {}
    if not v.t0 then return end
    local note = addon_data.swing and addon_data.swing.NoteRange
    local y = addon_data.yards
    if note then
        -- dist: straight line from the flip; path: every step summed.
        local x, yy = MeAt(now)
        local dist = x and v.x0 and math.sqrt((x - v.x0) ^ 2 + (yy - v.y0) ^ 2) or nil
        note(string.format("dir=%s end=%s t=%.2f walked=%s dist=%s path=%s depth=%.2f src=%s npc=%s trust=%s rate=%s spd=%s fill=%.2f full=%.2f floor=%.2f step=%.3f by=%s mov=%s yd=%s>%s",
            v.dir or "none", reason, now - v.t0, Num2(v.walked), Num2(dist), Num2(v.path), v.depth or Depth(v.npc),
            v.src or "general", tostring(v.npc or "-"), v.trust == false and (v.why or "no") or "yes",
            Num2(v.rate), Num2(v.spd),
            strip.dzP or 0, v.fullT or 0, v.floorT or 0, v.maxStep or 0, (v.by or "none") .. (v.byRate and "+rate" or ""),
            sw.player.moving and "yes" or "no", Num2(v.yd0), Num2(y and y.Current and y.Current())))
    end
end

-- A band flip at the dead zone's edges: a crossing starts or ends, and a
-- whole one teaches how deep the dead zone is.
local OUTER = { Y10 = true, Y15 = true, Y20 = true }
local function MeterFlip(prev, cur, now)
    -- A repaint (a setting changed) is no flip.
    if prev == cur then return end
    local y = addon_data.yards
    local function Finish(dir)
        if dzVisit.dir ~= dir then return end
        local w = Walked(now)
        dzVisit.walked = w
        local took = now - (dzVisit.t0 or now)
        if y and y.logging then
            print(string.format("|cFF33D94DASF yards|r %.2f  dead zone crossed %s: %s yd walked in %.2f s (depth %.2f)",
                now, dir, w and string.format("%.2f", w) or "?", took, dzVisit.depth or Depth(dzVisit.npc)))
        end
        -- Only a whole walk-in, on your steps all the way, on the same target
        -- it started on, teaches the depth: the general one and this kind of
        -- mob's own (see Depth).
        local _, guid = TargetNpc()
        if dir == "in" and w and took <= DZ_PASS_MAX and w >= DZ_DEPTH_MIN and w <= DZ_DEPTH_MAX
            and not dzVisit.usedYards and dzVisit.trust ~= false and guid == dzVisit.guid then
            if y and y.LearnEdge then y.LearnEdge("dz_depth_in", w) end
            if dzVisit.npc then LearnMob(dzVisit.npc, w) end
        end
    end
    local function Start(dir)
        StartVisit(dir, now)
        dzVisit.yd0 = y and y.Current and y.Current()
        -- The yards number where the dead zone starts, walking in.
        local at = dir == "in" and prev == "Y10" and y and y.Placed and y.Placed()
        if at and y.LearnEdge then y.LearnEdge("dead", at) end
    end
    if cur == "DEAD" and OUTER[prev] then
        Start("in")
    elseif prev == "MELEE" and cur == "DEAD" then
        Start("out")
        strip.dzStartFull = true
        -- Out of melee while you stood: the mob moved, which your steps
        -- can't see.
        if not Moving() then Distrust("mob-left") end
    elseif prev == "DEAD" and cur == "MELEE" then
        -- The yards number where melee comes on: the yards fallback's end.
        local at = y and y.Placed and y.Placed()
        if at and y.LearnEdge then y.LearnEdge("dz_melee_yd", at) end
        if dzVisit.dir == "in" then LearnPace("in") end
        Finish("in")
        if not dzVisit.walked then dzVisit.walked = Walked(now) end
        EndVisit(dzVisit.dir == "in" and "melee" or "turned", now)
    elseif prev == "DEAD" and OUTER[cur] then
        if dzVisit.dir == "out" then LearnPace("out") end
        Finish("out")
        if not dzVisit.walked then dzVisit.walked = Walked(now) end
        EndVisit(dzVisit.dir == "out" and "out" or "turned", now)
    elseif prev == "DEAD" then
        EndVisit("lost", now)
    elseif cur ~= "DEAD" then
        dzVisit = {}
    end
end

-- Where the fill is heading, 0..1; nil: keep where it is. In the dead zone
-- never below half a block (DzFloor), as never full short of melee: an
-- empty row must not say you're out while you're still in.
local function DzFloor() return 0.5 / math.max(1, strip.dzN or 10) end

-- With no position (dungeons and raids hide it, and your speed is secret in
-- combat): the fill moves only while you move, toward melee or away by your
-- movement keys against the ones you crossed on, at your speed over the
-- crossing's length in yards. Your speed: your run speed as last read out of
-- combat (Zanza, boots, racials in it), x1.5 for 15 s after a Swiftness
-- Potion you drink, Cheetah or Pack while on; backpedalling is always 4.5
-- yd/s. The length: learned from your own crossings. Full / empty with no
-- flip for DZ_OVERDUE,
-- or going on the same way after a stop in which you turned: it can't tell
-- where you are, so the plain readout instead.
local DZ_OVERDUE = 0.35   -- s full (or empty) while moving on with no flip
local DZ_YD_MIN, DZ_YD_MAX = 2, 10
-- A crossing near the length moves it halfway; one well off it (a new mob's
-- size, or a one-off: the mob stepping in) moves it halfway too and waits;
-- a second that agrees sets it.
local DZ_PACE_K = 0.5
local DZ_PACE_NEAR = 0.12   -- within this share of the length: an ordinary crossing
local DZ_PACE_AGREE = 0.15  -- two off crossings this close in ratio agree
local paceOff               -- the ratio still to go after an off crossing
local DZ_RUN_BASE, DZ_BACKPEDAL = 7, 4.5
local function PaceStore()
    AppelSwingsForeverDB = AppelSwingsForeverDB or {}
    local db = AppelSwingsForeverDB
    db.yards_close = type(db.yards_close) == "table" and db.yards_close or {}
    return db.yards_close
end
local function YdOk(v) return type(v) == "number" and v >= DZ_YD_MIN and v <= DZ_YD_MAX and v or nil end
-- The crossing's length: learned here, else the one your steps taught
-- where position shows. Which mob it is can't be told (hidden even before
-- the pull), so one length for all.
local function CrossYd()
    return YdOk(PaceStore().dz_yd) or GeneralDepth()
end

-- Your run speed: read whenever the game shows it (out of combat), but not
-- under a travel aspect (swapped off before the pull), a slow, or a potion.
-- Swiftness Potion, and its effect from a trinket that gives one of several
-- (only the effect counts: the trinket's own use is the same every time).
local DZ_POTION = { [1309728] = true, [2379] = true }
-- Speed-ups add to your run speed as shares of base run speed (the
-- character sheet: 102% with the racial, 138% with Cheetah on top).
local DZ_POTION_B, DZ_POTION_T = 0.5, 15
-- Aspects replace each other: Cheetah or Pack speeds you up (by their own
-- share, Pathfinding in it, read out of combat while one is up), any other
-- ends it. Cast in combat, the cast says so; out of combat, the aura. They
-- don't stack with the potion: the larger counts.
local DZ_TRAVEL = { [5118] = true, [13159] = true }   -- Aspect of the Cheetah, of the Pack
local DZ_ASPECT = { [13163] = true, [13161] = true, [20043] = true, [20190] = true,
    [13165] = true, [14318] = true, [14319] = true, [14320] = true, [14321] = true,
    [14322] = true, [25296] = true }   -- Monkey, Beast, Wild, Hawk (every rank)
local DZ_TRAVEL_B = 0.3
local runSpeed, runReadAt, potionUntil = nil, 0, 0
local travelOn = false
local function HasAura(id)
    local A = C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID
    if not A then return false end
    local ok, a = pcall(A, id)
    if not ok or (issecretvalue and issecretvalue(a)) then return false end
    return type(a) == "table"
end
local function TravelB()
    local s = PaceStore()
    local b = s.dz_travel_b
    if type(b) == "number" and b >= 0.1 and b <= 0.6 then return b end
    -- Kept as a factor of your run speed before.
    local x, run = s.dz_travel_x, s.dz_run
    if type(x) == "number" and type(run) == "number" and x >= 1.1 and x <= 1.6 then
        return (x - 1) * run / DZ_RUN_BASE
    end
    return DZ_TRAVEL_B
end
local function ReadRunSpeed(now)
    if now - runReadAt < 0.5 then return end
    runReadAt = now
    if now < potionUntil or not GetUnitSpeed then return end
    local ok, _, run = pcall(GetUnitSpeed, "player")
    if not (ok and type(run) == "number" and not (issecretvalue and issecretvalue(run))) then return end
    -- Below base run speed: a slow (a plain 7 may read 6.9999, any race).
    if run < DZ_RUN_BASE * 0.98 or run > DZ_RUN_BASE * 3 then return end
    -- Readable: so are your auras. A travel aspect up: its factor, against
    -- the run speed read without it.
    local travel = false
    for id in pairs(DZ_TRAVEL) do if HasAura(id) then travel = true break end end
    travelOn = travel
    if travel then
        if runSpeed then
            local b = (run - runSpeed) / DZ_RUN_BASE
            if b >= 0.1 and b <= 0.6 then PaceStore().dz_travel_b = math.floor(b * 1000 + 0.5) / 1000 end
        end
        return
    end
    runSpeed = run
    -- Kept for next time (a /reload in combat reads nothing until it ends).
    PaceStore().dz_run = math.floor(run * 1000 + 0.5) / 1000
end
local function BaseRun()
    if not runSpeed then
        local saved = PaceStore().dz_run
        if type(saved) == "number" and saved >= DZ_RUN_BASE * 0.98 and saved <= DZ_RUN_BASE * 3 then runSpeed = saved end
    end
    return runSpeed or DZ_RUN_BASE
end
-- The speed-up on now, as the factor it puts on your run speed, and where
-- it comes from ("travel", "potion" or nil).
local function Boost(now)
    local b, src = 0, nil
    if travelOn then b, src = TravelB(), "travel" end
    if now < potionUntil and DZ_POTION_B >= b then b, src = DZ_POTION_B, "potion" end
    local run = BaseRun()
    return (run + DZ_RUN_BASE * b) / run, src
end
local function RunSpeed(now)
    return BaseRun() * (Boost(now))
end
-- A boost gone with no cast to say so (clicked off, ended early): a whole
-- crossing slower by just its factor. Dropped; the length is left alone.
local function DropBoost(src)
    if src == "potion" then potionUntil = 0 elseif src == "travel" then travelOn = false end
end
-- Asked once per spell: Auto Shot alone succeeds every shot.
local aspectName = {}
local function NameIsAspect(id)
    if aspectName[id] ~= nil then return aspectName[id] end
    local name
    if C_Spell and C_Spell.GetSpellName then
        local ok, n = pcall(C_Spell.GetSpellName, id)
        if ok then name = n end
    elseif GetSpellInfo then
        local ok, n = pcall(GetSpellInfo, id)
        if ok then name = n end
    end
    local is = type(name) == "string" and not (issecretvalue and issecretvalue(name))
        and name:find("^Aspect of") ~= nil
    -- Only a plain answer is kept (a client not ready yet asks again).
    if type(name) == "string" and not (issecretvalue and issecretvalue(name)) then aspectName[id] = is end
    return is
end
if addon_data.core and addon_data.core.RegisterPlayerEvent then
    addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_SUCCEEDED", function(_, _, id)
        if issecretvalue and issecretvalue(id) then return end
        if type(id) ~= "number" then return end
        if DZ_TRAVEL[id] or DZ_ASPECT[id] or (not DZ_POTION[id] and NameIsAspect(id)) then
            local was = travelOn
            travelOn = DZ_TRAVEL[id] == true
            local y = addon_data.yards
            if y and y.logging and was ~= travelOn then
                print(string.format("|cFF33D94DASF yards|r travel aspect %s: +%d%% run speed", travelOn and "on" or "off",
                    travelOn and math.floor(TravelB() * 100 + 0.5) or 0))
            end
            return
        end
        if not DZ_POTION[id] then return end
        local now = GetTime()
        -- Said once, should two come in the same frame.
        local again = potionUntil - DZ_POTION_T >= now - 0.05
        potionUntil = now + DZ_POTION_T
        local y = addon_data.yards
        if y and y.logging and not again then
            print(string.format("|cFF33D94DASF yards|r Swiftness Potion: +%d%% run speed for %d s",
                math.floor(DZ_POTION_B * 100 + 0.5), DZ_POTION_T))
        end
    end)
end
bands.ReadRunSpeed, bands.RunSpeed = ReadRunSpeed, RunSpeed

-- A turn while you stood: turn keys, the right mouse button moving the
-- mouse, or an addon turning you (Nock's camera flip starts mouselook).
local turnAt = 0
if hooksecurefunc and MouselookStart then
    pcall(hooksecurefunc, "MouselookStart", function() turnAt = GetTime() end)
end
-- The movement keys, bound, read by name each frame (IsKeyDown answers in
-- combat). nil: the game won't say.
local KEY_ACTIONS = { fwd = "MOVEFORWARD", back = "MOVEBACKWARD", left = "STRAFELEFT",
    right = "STRAFERIGHT", steer = "MOVEANDSTEER", turnL = "TURNLEFT", turnR = "TURNRIGHT" }
local boundKeys
local function BoundKeys()
    if boundKeys then return boundKeys end
    boundKeys = {}
    for k, action in pairs(KEY_ACTIONS) do
        local list = {}
        if GetBindingKey then
            local ok, a, b = pcall(GetBindingKey, action)
            for _, key in ipairs(ok and { a, b } or {}) do
                if type(key) == "string" and not (issecretvalue and issecretvalue(key)) then
                    list[#list + 1] = key:match("([^%-]+)$") or key
                end
            end
        end
        boundKeys[k] = list
    end
    return boundKeys
end
if addon_data.core and addon_data.core.RegisterEvent then
    addon_data.core.RegisterEvent("UPDATE_BINDINGS", function() boundKeys = nil end)
end
local function KeyDown(key)
    if not IsKeyDown then return false end
    local ok, v = pcall(IsKeyDown, key)
    return ok and not (issecretvalue and issecretvalue(v)) and (v == true or v == 1)
end
local function AnyDown(list)
    for i = 1, #list do if KeyDown(list[i]) then return true end end
    return false
end
-- Which way the keys move you, in your own frame: forward (x) and right
-- (y), each -1..1, a diagonal 0.707 each; strafe keys, or turn keys under
-- the right mouse button, go sideways. Moving with no key down is autorun
-- or click-to-move: forward. nil while standing.
local DIAG = 0.7071
local function Intent()
    if not Moving() then return nil end
    local k = BoundKeys()
    local rmb = KeyDown("RightButton")
    local fwd = AnyDown(k.fwd) or AnyDown(k.steer) or (rmb and KeyDown("LeftButton"))
    local x = (fwd and 1 or 0) - (AnyDown(k.back) and 1 or 0)
    local y = (AnyDown(k.right) and 1 or 0) - (AnyDown(k.left) and 1 or 0)
    if rmb then y = y + (AnyDown(k.turnR) and 1 or 0) - (AnyDown(k.turnL) and 1 or 0) end
    y = math.max(-1, math.min(1, y))
    if x == 0 and y == 0 then
        -- Keys that cancel out (forward and back together) stand you still.
        if fwd then return 0, 0 end
        return 1, 0
    end
    if x ~= 0 and y ~= 0 then return x * DIAG, y * DIAG end
    return x, y
end
local function PaceNoPos(now)
    local v = dzVisit
    if not v.self then return nil end
    if not v.np then v.np, v.npLast = v.dir == "out" and 1 or 0, v.t0 end
    local dt = math.max(0, math.min(0.1, now - (v.npLast or now)))
    v.npLast = now
    local x, y = Intent()
    local own = v.dir == "out" and -1 or 1
    -- Which way is "toward": the keys you crossed on (forward, back, a
    -- strafe, a diagonal), pointing the visit's way. Now: how much of what
    -- the keys say lies along it (the other key is away, a key across it
    -- nothing).
    if not v.npUx and x and (x ~= 0 or y ~= 0) then v.npUx, v.npUy = own * x, own * y end
    local toward = 0
    if x and v.npUx then
        toward = x * v.npUx + y * v.npUy
        if math.abs(toward) < 0.3 then toward = 0 end
    end
    local way = toward > 0 and 1 or toward < 0 and -1 or 0
    if not v.npD then v.npD = CrossYd() end
    if Moving() then
        if v.npStopped and way ~= 0 then
            -- Going again after a stop (a stutter step): the other key is a
            -- known turn back; the same one goes on, unless you turned while
            -- you stood, which says nothing about which way you face now.
            if way == v.npLastWay and v.npTurnSeen then Distrust("turned") return nil end
            v.npStopped, v.npTurnSeen = nil, nil
        end
        if way ~= 0 then
            v.npLastWay = way
            if way ~= own then v.npTurned = true end
            -- Backward keys at backpedal speed, the rest at your run speed.
            local speed = x < 0 and DZ_BACKPEDAL or RunSpeed(now)
            -- The boost the crossing ran on, if one and the same all along.
            if x >= 0 and way == own then
                local bx, bs = Boost(now)
                if v.npBx == nil then v.npBx, v.npBs = bx, bs
                elseif v.npBx ~= bx then v.npBx = false end
            end
            local yd = dt * toward * speed
            if way == own then v.npYd = (v.npYd or 0) + yd * own end
            v.np = v.np + yd / v.npD
        end
    elseif v.npLastWay then
        if not v.npStopped then v.npStopped, v.npStopAt = true, now end
        local k = BoundKeys()
        -- Nock's flip lands on the key release itself, a frame before this.
        local turned = AnyDown(k.turnL) or AnyDown(k.turnR) or turnAt >= v.npStopAt - 0.15
        if not turned and KeyDown("RightButton") then
            -- The mouse moving under the right button turns you.
            local ok, dx = false, nil
            if GetCursorDelta then ok, dx = pcall(GetCursorDelta) end
            local plain = ok and not (issecretvalue and issecretvalue(dx)) and type(dx) == "number"
            if not plain or math.abs(dx) > 2 then turned = true end
        end
        if turned then v.npTurnSeen = true end
    end
    -- Full walking in (or empty walking out) and still no flip.
    local over = Moving() and ((way > 0 and v.np >= DZ_NEAR) or (way < 0 and v.np <= 0))
    v.npOver = over and (v.npOver or 0) + dt or nil
    if v.npOver and v.npOver > DZ_OVERDUE then Distrust("overdue") return nil end
    v.np = math.max(0, math.min(1, v.np))
    return v.np
end
-- A whole crossing one way, no turn on the way: the yards you moved in it
-- are the crossing's length.
function LearnPace(dir)
    local v = dzVisit
    if not (v.self and v.np and v.npYd and v.npD) or v.npTurned or v.trust == false then return end
    local s = v.npYd
    local y = addon_data.yards
    if v.npBx and v.npBx > 1.1 and math.abs(s / v.npD / v.npBx - 1) <= 0.1 then
        DropBoost(v.npBs)
        if y and y.logging then
            print(string.format("|cFF33D94DASF yards|r dead zone: %s speed-up seems gone (crossing x%.2f slow)",
                v.npBs or "?", s / v.npD))
        end
        return
    end
    if s < DZ_YD_MIN or s > DZ_YD_MAX then return end
    local store = PaceStore()
    local cur = v.npD
    local r = s / cur
    local new, how
    if math.abs(r - 1) <= DZ_PACE_NEAR then
        new, paceOff, how = cur + (s - cur) * DZ_PACE_K, nil, "near"
    elseif paceOff and math.abs(r / paceOff - 1) <= DZ_PACE_AGREE then
        new, paceOff, how = s, nil, "confirmed"
    else
        new = cur + (s - cur) * DZ_PACE_K
        paceOff, how = s / new, "off, halfway"
    end
    new = math.floor(new * 100 + 0.5) / 100
    store.dz_yd = new
    if y and y.logging then
        print(string.format("|cFF33D94DASF yards|r dead zone %s: %.2f yd this time (%s), now %.2f yd",
            dir, s, how, new))
    end
end

local function MeterTarget(cur, now)
    if cur == "MELEE" then return 1 end
    if bands.dzStandIn then return 0.5 end
    -- A visit it can't follow: the plain readout.
    if dzVisit.trust == false then return nil end
    local floor = cur == "DEAD" and DzFloor() or 0
    local w = Walked(now)
    if w then
        dzVisit.by = "steps"
        local f = w / (dzVisit.depth or Depth(dzVisit.npc))
        if dzVisit.dir == "out" then f = 1 - f end
        return math.max(floor, math.min(DZ_NEAR, f))
    end
    if not me.x and dzVisit.self then
        local f = PaceNoPos(now)
        if dzVisit.trust == false then return nil end
        if f then
            dzVisit.by = "pace"
            return math.max(floor, math.min(DZ_NEAR, f))
        end
    end
    -- Not following your steps: the yards number between where it reads at
    -- the dead zone's start and where melee comes on (both learned at the
    -- flips on a placed target; the watches: ~8.0 and ~3.1 on that number),
    -- this visit's own start first.
    local y = addon_data.yards
    local d = y and y.Current()
    if not d then return nil end
    -- Standing while the mob comes to you: its speed is hidden in combat, so
    -- the yards wait at each check and then jump to it (a third of the row at
    -- a time). Carried on at the closing speed measured between the last two
    -- checks instead, never past the next check before it says so.
    -- Only walking in, the gap closing, and from the last check being the
    -- outer edge of the bracket the mob is in now (a speed from an approach
    -- long over does not count).
    -- Once a visit is carried this way it stays carried, moving or not
    -- (dropping back to the waiting number stepped the row back).
    if (not Moving() or dzVisit.byRate) and y.Closing and dzVisit.dir == "in" then
        local at, t0, rate, blo, bhi = y.Closing()
        if at and rate < -0.5 and bhi and math.abs(at - bhi) < 0.01 then
            local e = at + rate * (now - t0)
            d = math.max(blo or 0, math.min(bhi or e, e))
            if dzVisit.t0 then dzVisit.byRate = true end
        end
    end
    if dzVisit.t0 then
        dzVisit.usedYards = true
        if dzVisit.by ~= "steps" then dzVisit.by = "yards" end
        -- Walked into while you stood (the mob came) with no closing speed
        -- to carry it on: the yards only jump from check to check, so the
        -- plain readout instead.
        if dzVisit.dir == "in" and dzVisit.spd == 0 and not dzVisit.byRate then
            Distrust("no-rate")
            return nil
        end
    end
    local lo = (dzVisit.dir == "in" and dzVisit.yd0) or (y.Edge and y.Edge("dead")) or DZ_MIN
    local reach = (y.Edge and y.Edge("dz_melee_yd")) or DZ_REACH
    if lo - reach < 1.5 then lo, reach = DZ_MIN, DZ_REACH end
    return math.max(floor, math.min(DZ_NEAR, (lo - d) / (lo - reach)))
end

-- Lit part of each block for a fill of p, and its brightness: by how far
-- the block's lit middle is behind the front.
local function DrawMeter(p)
    if math.abs(p - (strip.dzDrawn or -1)) < 0.001 then return end
    local c = strip.dzColor
    if not c then return end
    local m = BAND_COLOR.MELEE
    strip.dzDrawn = p
    local _, lits = DzParts()
    local g, n = strip.dzGeom, strip.dzN or 0
    local amount = p * n
    for i = 1, n do
        local frac = math.max(0, math.min(1, amount - (i - 1)))
        local l = lits[i]
        if frac > 0 and g[i] then
            l:SetWidth(math.max(0.01, g[i].w * frac))
            -- A textured block shows only its filled part of the texture.
            local cr = strip.dzCrop
            if cr then l:SetTexCoord(cr.l, cr.l + (cr.r - cr.l) * frac, cr.t, cr.b) end
            -- Each block has its own colour along the row: the Dead zone
            -- colour (lit) at the left turning to the Melee colour at the
            -- right, both as the player set them; a little brighter near the
            -- front, by distance alone.
            -- Without the gradient, the Dead zone colour all along.
            local f = (bands.meterGrad and n > 1) and (i - 1) / (n - 1) or (bands.meterGrad and 1 or 0)
            local near = math.max(0, 1 - (amount - (i - 1 + frac / 2)) / DZ_SPAN)
            local e = near * near * (3 - 2 * near)
            local k = 1 + (DZ_HOT_K - 1) * e
            local b = DZ_HOT_B * e
            local r1, g1, b1 = math.min(1, c[1] * DZ_LIT_K + DZ_LIT_B), math.min(1, c[2] * DZ_LIT_K + DZ_LIT_B),
                math.min(1, c[3] * DZ_LIT_K + DZ_LIT_B)
            local r2, g2, b2 = m[1], m[2], m[3]
            local cr, cg, cb = r1 + (r2 - r1) * f, g1 + (g2 - g1) * f, b1 + (b2 - b1) * f
            l:SetVertexColor(math.min(1, cr * k + b), math.min(1, cg * k + b), math.min(1, cb * k + b), 1)
            l:Show()
        else
            l:Hide()
        end
    end
end

-- The readout and the blocks cross-fade over DZ_FADE at both edges, never
-- swap in one frame: the melee check flips back within 0.3 s on about one
-- melee entry in six (saved watches). x: 0 the readout (fill and text), 1
-- the blocks.
local DZ_FADE = 0.15
local function ApplyFade(x)
    local a = 1 - x
    strip.fill:SetAlpha(a)
    if strip.fill.boost then strip.fill.boost:SetAlpha(a) end
    -- The text has its own fade (TextFade).
    strip.text:SetAlpha(strip.dzTA or 1)
    local boxes, lits = DzParts()
    for i = 1, strip.dzN or 0 do
        boxes[i]:SetAlpha(x)
        lits[i]:SetAlpha(x)
    end
end
bands.ApplyMeterFade = function() if strip.dzShown then ApplyFade(strip.dzX or 0) end end

-- On (with the band's colour) or off. A fresh start begins empty, or full
-- backing out of melee (MeterFlip). Off fades out first (the ticker hides it).
function bands.PaintMeter(on, c)
    if not on then
        if strip.dzShown then strip.dzLeaving = true end
        return
    end
    local boxes = DzParts()
    if not strip.dzShown then
        strip.dzP, strip.dzX = strip.dzStartFull and 1 or 0, 0
        -- Shown without a crossing (a new target already inside): a visit
        -- all the same, for its /asf watch row.
        if not dzVisit.t0 then
            dzVisit = { t0 = GetTime() }
            local y = addon_data.yards
            dzVisit.yd0 = y and y.Current and y.Current()
        end
    end
    strip.dzStartFull, strip.dzLeaving = nil, nil
    strip.dzShown, strip.dzColor = true, c
    -- The blocks' texture: flat, a file, or Blizzard's art (greyed, so the
    -- colours along the row still show), set here only (each frame then
    -- changes just the crop, width and colour).
    local tex, isAtlas = bands.meterTex, bands.meterAtlas == true
    if tex ~= strip.dzTex or isAtlas ~= strip.dzIsAtlas or not strip.dzTexSet then
        strip.dzTex, strip.dzIsAtlas, strip.dzTexSet = tex, isAtlas, true
        local _, lits = DzParts()
        local file, crop
        if tex and isAtlas then
            local art = AtlasArt(tex)
            if art then file, crop = art.file, art end
        elseif tex then
            file = addon_data.swing.TexturePath and addon_data.swing.TexturePath(tex) or tex
            crop = { l = 0, r = 1, t = 0, b = 1 }
        end
        strip.dzCrop = file and crop or nil
        for i = 1, #boxes do
            for _, t in ipairs({ boxes[i], lits[i] }) do
                if file then
                    t:SetTexture(file)
                    t:SetTexCoord(crop.l, crop.r, crop.t, crop.b)
                else
                    t:SetColorTexture(1, 1, 1, 1)
                    t:SetTexCoord(0, 1, 0, 1)
                end
                if t.SetDesaturated then t:SetDesaturated(file ~= nil and isAtlas) end
            end
        end
    end
    for i = 1, strip.dzN or 0 do
        boxes[i]:SetVertexColor(DZ_UNLIT[1], DZ_UNLIT[2], DZ_UNLIT[3], DZ_UNLIT[4])
        boxes[i]:Show()
    end
    strip.dzDrawn = -1
    DrawMeter(strip.dzP or 0)
    ApplyFade(strip.dzX or 0)
end
local PaintMeter = bands.PaintMeter

local function HideMeter()
    local boxes, lits = DzParts()
    for i = 1, #boxes do boxes[i]:Hide(); lits[i]:Hide() end
    strip.dzShown, strip.dzLeaving, strip.dzX = false, nil, 0
    ApplyFade(0)
end

-- The text's own fade: out while the blocks have the readout (hold) or
-- while its words are about to change; the new words go in only once it is
-- fully out, then it fades back in.
local function TextFade(dt, hold)
    local want = strip.asfWant
    local stale = want ~= nil and want ~= strip.asfText
    local goal = (hold or stale) and 0 or 1
    local a = strip.dzTA or 1
    if a ~= goal then
        local most = dt / DZ_FADE
        a = a + math.max(-most, math.min(most, goal - a))
        strip.dzTA = a
    end
    if a <= 0 and stale then
        strip.asfText = want
        strip.text:SetText(want)
    end
    strip.text:SetAlpha(a)
end

-- Every frame: your position (for the next flip's heading), and while the
-- meter shows, the fill easing toward where your steps put it and the
-- cross-fade toward the blocks (a reading to show) or the readout.
addon_data.core.tickers.dzmeter = function(elapsed)
    if not bands.MeterWanted() or not strip:IsShown() then
        me.x = nil
        if strip.dzShown then HideMeter() end
        -- The text whole, with its latest words.
        if (strip.dzTA or 1) < 1 or (strip.asfWant and strip.asfWant ~= strip.asfText) then
            strip.dzTA = 1
            if strip.asfWant then strip.asfText = strip.asfWant; strip.text:SetText(strip.asfWant) end
            strip.text:SetAlpha(1)
        end
        return
    end
    local now = GetTime()
    local dt = elapsed or 0
    TrackMe(now)
    NoteStop(now)
    -- The flip's spot was a guess carried along your velocity (it lags when
    -- you'd only just started moving); once the readings have caught up,
    -- where you really were then (tried each frame for 0.3 s). The fill
    -- glides to it.
    local fv = dzVisit
    -- Too fast to follow: walking in, the gap closed at the dead zone's edge
    -- more than DZ_FAST times as fast as you were moving (the mob ran at you
    -- too). The closing speed is the one measured into that edge.
    -- Only where your position is read: with it hidden (dungeons) the checks'
    -- closing speed is too coarse, and a fast walk-in read as a charge.
    if fv.dir == "in" and fv.x0 and fv.trust ~= false and (fv.spd or 0) >= 1 and now - fv.t0 < 0.4 then
        local y = addon_data.yards
        local t0, rate
        if y and y.Closing then
            local _
            _, t0, rate = y.Closing()
        end
        if rate and t0 and math.abs(t0 - fv.t0) < 0.3 then
            fv.rate = rate
            if -rate > fv.spd * DZ_FAST then Distrust("fast") end
        end
    end
    if fv.t0 and fv.x0 and not fv.x0Fixed and now >= fv.t0 + PosLag() + 0.05 then
        local x, yy = MeWas(fv.t0)
        if x then fv.x0, fv.y0 = x, yy end
        if x or now > fv.t0 + 0.3 then fv.x0Fixed = true end
    end
    if not strip.dzShown then
        if (strip.dzTA or 1) < 1 or (strip.asfWant and strip.asfWant ~= strip.asfText) then TextFade(dt, false) end
        return
    end
    local target = MeterTarget(strip.dzBand, now)
    -- No reading (yet): the readout keeps its label.
    local want = (not strip.dzLeaving and target ~= nil) and 1 or 0
    TextFade(dt, want == 1)
    local x = strip.dzX or 0
    if x ~= want then
        local most = dt / DZ_FADE
        x = x + math.max(-most, math.min(most, want - x))
        strip.dzX = x
        ApplyFade(x)
    end
    if strip.dzLeaving and x <= 0 then
        HideMeter()
        return
    end
    local p = strip.dzP or 0
    if target then
        local step = (target - p) * (1 - math.exp(-dt / DZ_EASE))
        -- A correction (a flip earlier than your steps said) glides in.
        local most = DZ_MAXV * dt
        p = p + math.max(-most, math.min(most, step))
        if math.abs(target - p) < 0.002 then p = target end
    end
    -- For the visit's /asf watch row (EndVisit).
    local v = dzVisit
    -- Every step summed, for the row's path=.
    if v.x0 then
        local x, yy = MeAt(now)
        if x then
            if v.lx then v.path = (v.path or 0) + math.sqrt((x - v.lx) ^ 2 + (yy - v.ly) ^ 2) end
            v.lx, v.ly = x, yy
        end
    end
    if v.t0 and strip.dzBand == "DEAD" and not strip.dzLeaving then
        v.maxStep = math.max(v.maxStep or 0, math.abs(p - (strip.dzP or p)))
        if v.dir ~= "out" and p >= 0.9 then v.fullT = (v.fullT or 0) + dt end
        if v.dir == "out" and p <= DzFloor() + 0.002 then v.floorT = (v.floorT or 0) + dt end
    end
    strip.dzP = p
    DrawMeter(p)
end

local function UpdateBands(elapsed)
    acc = acc + elapsed
    -- Your run speed, for the dead-zone boxes where position is hidden.
    if bands.meter then ReadRunSpeed(GetTime()) end
    -- Near the dead zone with its boxes on: every frame, so the row starts
    -- and fills at the flip itself, not up to a poll later.
    local near = bands.MeterWanted()
        and (lastBand == "Y10" or lastBand == "DEAD" or lastBand == "MELEE")
    if not near and acc < ((sw.player.inCombat or bands.showYards) and POLL or POLL_IDLE) then return end
    acc = 0
    -- Switched off: gone, except in edit mode, where it stays as a stand-in
    -- (edit mode dims it) so it can still be found, picked and switched on.
    local off = bands.enabled == false
    if off and not bands.editPreview then
        strip:Hide()
        return
    end
    local cur
    if not off then cur = bands.Current() end
    -- Not known yet (a target switch): what is shown stays, until the next poll.
    if cur == false then return end
    -- Options open and nothing targeted: a draggable stand-in showing the
    -- band selected on the ribbon.
    local standIn = not cur and (bands.preview or bands.editPreview)
    if standIn then cur = bands.previewKey or "PREVIEW" end
    -- The band sounds (BandSounds.lua) hear every poll.
    if bands.SoundTick then bands.SoundTick(cur, standIn, GetTime()) end
    -- Out of combat it fades to OoC alpha, like the swing bars; the options
    -- stand-in stays whole so it can still be found and dragged.
    local a = (standIn or UnitAffectingCombat("player")) and 1 or bands.ooc_alpha or 1
    -- The options open: at least 0.4, as the swing bars.
    if bands.preview then a = math.max(a, 0.4) end
    if a ~= bands.shownAlpha then
        local was = bands.shownAlpha
        bands.shownAlpha = a
        -- Invisible (OoC alpha 0): not clickable, so it cannot be dragged away
        -- unseen; nor while frames are locked.
        sw.SetClickable(strip, a > 0)
        -- Down (combat ending): fades as the swing bars do; up: at once.
        if not (was and a < was and sw.FadeBarDown(strip, was, a)) then
            sw.StopFade(strip)
            strip:SetAlpha(a)
            -- A fade away (target gone) cut short: gone at once.
            if bands.fadingAway then
                bands.fadingAway = nil
                strip:Hide()
            end
        end
    end
    if cur == lastBand and not bands.dirty then
        -- The yards move within a band, so the text is refreshed every poll.
        if cur then SetLabel(Label(cur)) end
        bands.dzStandIn, bands.dzSkipFlip = standIn, nil
        return
    end
    bands.dirty = false
    if bands.MeterWanted() and not standIn and not bands.dzSkipFlip then MeterFlip(lastBand, cur, GetTime()) end
    bands.dzSkipFlip = nil
    lastBand = cur
    -- The band shown, for /asf watch (SwingBars.lua WorldNow).
    bands.shownBand = cur
    if not cur then
        -- Target gone: fades out as the bars do, then hides.
        bands.fadingAway = true
        sw.FadeAway(strip)
        return
    end
    local c = BAND_COLOR[cur] or BAND_COLOR.OOR
    -- The dead-zone meter: painted as usual underneath, it fades the fill and
    -- text out as its blocks fade in (ApplyFade).
    local lit = MeterOn(cur, standIn)
    bands.dzStandIn, strip.dzBand = standIn, cur
    PaintMeter(lit, c)
    if bands.tintFrameBG and strip.cbBG then
        -- Nothing repaints the fill on this path, so hide its boost by hand.
        if strip.fill.boost then strip.fill.boost:Hide() end
        local boost = StoneBoost()

        if cur == "OOR" or cur == "PREVIEW" then
            -- Out of range (and the options stand-in) leave the stone untouched,
            -- so it looks exactly like an idle bar beside it.
            strip.cbBG:SetDesaturated(false)
            strip.cbBG:SetVertexColor(1, 1, 1, 1)
            if boost then boost:Hide() end
            strip.fill:Hide()
        else
            -- Tinted stone, doubled by its added copy, plus a small flat lift.
            strip.cbBG:SetDesaturated(true)
            strip.cbBG:SetVertexColor(c[1], c[2], c[3], 1)
            if boost then
                boost:SetDesaturated(true)
                boost:SetVertexColor(c[1], c[2], c[3], 1)
                boost:Show()
            end
            strip.fill:SetColorTexture(c[1], c[2], c[3], STONE_ADD_ALPHA)
            strip.fill:SetBlendMode("ADD")
            strip.fill:Show()
        end
    else
        if strip.stoneBoost then strip.stoneBoost:Hide() end
        -- A normal fill; undo the ADD blend the branch above uses.
        strip.fill:SetBlendMode("BLEND")
        strip.fill:Show()
        -- c passed as-is: PaintFill already reads a missing alpha as 1.
        addon_data.swing.PaintFill(strip.fill, bands.texture_atlas, bands.texture_path, c)
    end
    SetLabel(Label(cur))
    -- After the painting above, which may make new art (StoneBoost).
    SetBoxShown(not bands.showYards)
    -- That set every piece back to whole: the meter's fade again.
    bands.ApplyMeterFade()
    local tc = bands.showYards and c or bands.fontColor or c
    strip.text:SetTextColor(tc[1], tc[2], tc[3], tc[4] or 1)
    -- A new target during or after a fade away: back whole at once.
    if bands.fadingAway then
        bands.fadingAway = nil
        sw.StopFade(strip)
        strip:SetAlpha(bands.shownAlpha or 1)
    end
    strip:Show()
end

-- A new target is read at once instead of at the next poll.
addon_data.core.RegisterEvent("PLAYER_TARGET_CHANGED", function()
    acc = math.huge
    bands.targetAt, bands.fresh = GetTime(), false
    -- Answers kept this frame were the old target's.
    memoFrame = -1
    -- The meter starts over: the old target's fill and ends are not this one's,
    -- and its first band is no flip.
    if dzVisit.t0 then EndVisit("target", GetTime()) end
    dzVisit, strip.dzP, bands.dzSkipFlip = {}, 0, true
end)

addon_data.core.tickers.bands = UpdateBands
