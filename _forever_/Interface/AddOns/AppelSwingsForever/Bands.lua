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

local function UpdateBands(elapsed)
    acc = acc + elapsed
    if acc < ((sw.player.inCombat or bands.showYards) and POLL or POLL_IDLE) then return end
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
        return
    end
    bands.dirty = false
    lastBand = cur
    if not cur then
        -- Target gone: fades out as the bars do, then hides.
        bands.fadingAway = true
        sw.FadeAway(strip)
        return
    end
    local c = BAND_COLOR[cur] or BAND_COLOR.OOR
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
end)

addon_data.core.tickers.bands = UpdateBands
