-- Cull: Resource Bars
-- A primary power bar and a segmented class resource bar (combo points, holy power, runes, ...)
-- under one draggable anchor. Adapted from SenseiClassResourceBar, minus Edit Mode, libraries,
-- health bar, import/export and styling. Values and the width are polled every TICK_INTERVAL, so no
-- per-resource event wiring differs between clients; events only re-resolve what to show. The width follows
-- the Essential cooldown viewer while it is shown, and falls back to BAR_WIDTH.
-- Non-secure frames only, safe in combat. Specs are used when the client has them, otherwise
-- the class and current power type decide, so a client without specs still gets its bars.
-- Usage: /cull bars unlock | lock | idle | reset. Edit Mode also unlocks them while it is open.

local BAR_WIDTH = 270
local PRIMARY_HEIGHT = 15
local SECONDARY_HEIGHT = 14
local BAR_GAP = 4
local TICK_THICKNESS = 1
local TICK_COLOR = { 0, 0, 0, 1 }
local BORDER = 1
local BORDER_SUBLEVEL = -8
local OVERLAY_LEVEL_OFFSET = 2
local TEXT_SIZE = 14
local GRADIENT_DARK = 0.6
local EMPTY_COLOR = { 0.1, 0.05, 0.12, 0.9 }
local TICK_INTERVAL = 0.1
local MAX_SEGMENTS = 10
local DEFAULT_POINT, DEFAULT_X, DEFAULT_Y = "CENTER", 0, -180
local VIEWER_FRAME = "EssentialCooldownViewer"
local MIN_SYNC_WIDTH = 1
local SAVED_POINT = "BOTTOMLEFT"
local FLAT_TEXTURE = [[Interface\Buttons\WHITE8X8]]
local UNLOCK_ALPHA = 0.35
local TEXT_FONT = "GameFontHighlightSmall"
local FALLBACK_COLOR = { 1, 1, 1 }
local UNIT = "player"
local ABBREVIATE_ABOVE = 100000

-- Power type ids are stable across clients; Enum.PowerType is absent on some of them.
local POWER = {
    Mana = 0, Rage = 1, Energy = 3, ComboPoints = 4, Runes = 5, SoulShards = 7,
    LunarPower = 8, HolyPower = 9, Chi = 12, ArcaneCharges = 16, Essence = 19,
}

local SPELL = {
    SoulCleave = 228477,
    SoulFragments = 1225789,
    CollapsingStar = 1227702,
    SoulGlutton = 1247534,
    MaelstromWeapon = 344179,
    TipOfTheSpear = 260286,
    Icicles = 205473,
}

local DEVOURER_MAX = 50
local DEVOURER_MAX_SOUL_GLUTTON = 35
local VENGEANCE_FRAGMENTS_MAX = 6
local MAELSTROM_WEAPON_MAX = 10
local TIP_OF_THE_SPEAR_MAX = 3
local ICICLES_MAX = 5
local COMBO_POINTS_MAX = 5

local COLORS = {
    combo = { 0.878, 0.176, 0.180 },
    chi = { 0.024, 0.741, 0.784 },
    runes = { 0.55, 0.75, 0.95 },
    stagger = { 0.52, 1.0, 0.52 },
    vengeance = { 0.341, 0.063, 0.459 },
    devourer = { 0.50, 0.25, 0.80 },
    maelstromWeapon = { 0.0, 0.5, 1.0 },
    tipOfTheSpear = { 0.6, 0.8, 0.2 },
    icicles = { 0.020, 0.714, 0.910 },
}

local SPEC_BLOOD, SPEC_FROST, SPEC_UNHOLY = 250, 251, 252
local RUNE_COLORS = {
    [SPEC_BLOOD] = { 1, 0.2, 0.3 },
    [SPEC_FROST] = { 0, 0.6, 1 },
    [SPEC_UNHOLY] = { 0.1, 1, 0.1 },
}

local function Power(id, color) return { kind = "power", id = id, segmented = true, color = color } end
local function Aura(spells, max, color, segmented)
    return { kind = "aura", spells = spells, max = max, color = color, segmented = segmented }
end

local MANA = { kind = "power", id = POWER.Mana }

-- Value is a resource, a table of specID to resource, or { byPrimary = { [powerID] = resource } }.
local SECONDARY = {
    DEATHKNIGHT = { kind = "runes", segmented = true, color = COLORS.runes },
    DEMONHUNTER = {
        [581] = { kind = "castcount", spell = SPELL.SoulCleave, max = VENGEANCE_FRAGMENTS_MAX, color = COLORS.vengeance, segmented = true },
        [1480] = Aura(
            { SPELL.SoulFragments, SPELL.CollapsingStar },
            function() return C_SpellBook and C_SpellBook.IsSpellKnown(SPELL.SoulGlutton) and DEVOURER_MAX_SOUL_GLUTTON or DEVOURER_MAX end,
            COLORS.devourer
        ),
    },
    DRUID = { byPrimary = { [POWER.Energy] = Power(POWER.ComboPoints, COLORS.combo), [POWER.LunarPower] = MANA } },
    EVOKER = Power(POWER.Essence),
    HUNTER = { [255] = Aura({ SPELL.TipOfTheSpear }, TIP_OF_THE_SPEAR_MAX, COLORS.tipOfTheSpear, true) },
    MAGE = {
        [62] = Power(POWER.ArcaneCharges),
        [64] = Aura({ SPELL.Icicles }, ICICLES_MAX, COLORS.icicles, true),
    },
    MONK = { [268] = { kind = "stagger", color = COLORS.stagger }, [269] = Power(POWER.Chi, COLORS.chi) },
    PALADIN = Power(POWER.HolyPower),
    PRIEST = { [258] = MANA },
    ROGUE = Power(POWER.ComboPoints, COLORS.combo),
    SHAMAN = { [262] = MANA, [263] = Aura({ SPELL.MaelstromWeapon }, MAELSTROM_WEAPON_MAX, COLORS.maelstromWeapon, true) },
    WARLOCK = Power(POWER.SoulShards),
}

local function Resolve(class, specID, primary)
    local entry = class and SECONDARY[class]
    if not entry then return nil end
    if entry.kind then return entry end
    if specID and entry[specID] then return entry[specID] end
    return entry.byPrimary and entry.byPrimary[primary]
end

-- UnitClass is identity-restricted in 12.1, so it can return a secret string.
local issecretvalue = issecretvalue or function() return false end
local hasSpecialization = GetSpecialization ~= nil

local SMOOTH = Enum and Enum.StatusBarInterpolation and Enum.StatusBarInterpolation.ExponentialEaseOut
local snapPrimary, snapSecondary = true, true

local playerClass
local primaryID, primaryToken
local secondary, laidOutResource, laidOutMax, segmentCount
local inCombat, unlocked = false, false
local elapsedSinceTick = 0

local function Print(message)
    CullPrint(message)
end

local function CachePlayerClass()
    if playerClass then return end
    local _, class = UnitClass(UNIT)
    if class and not issecretvalue(class) then playerClass = class end
end

local function GetSpecID()
    if not hasSpecialization then return nil end
    local spec = GetSpecialization()
    return spec and (GetSpecializationInfo(spec)) or nil
end

local function FormatValue(value)
    if issecretvalue(value) then return value end
    if AbbreviateNumbers and value >= ABBREVIATE_ABOVE then return AbbreviateNumbers(value) end
    return floor(value + 0.5)
end

local function PowerColor(id, token)
    local color = PowerBarColor and ((token and PowerBarColor[token]) or PowerBarColor[id])
    if color then return color.r, color.g, color.b end
    return FALLBACK_COLOR[1], FALLBACK_COLOR[2], FALLBACK_COLOR[3]
end

local function ResourceColor(resource)
    local color = resource.kind == "runes" and RUNE_COLORS[GetSpecID()] or resource.color
    if color then return color[1], color[2], color[3] end
    return PowerColor(resource.id)
end

local barWidth = BAR_WIDTH

local function ViewerWidth()
    local viewer = _G[VIEWER_FRAME]
    if not (viewer and viewer:IsShown()) then return nil end
    local width = viewer:GetWidth()
    if not width or issecretvalue(width) or width <= MIN_SYNC_WIDTH then return nil end
    return width
end

local container = CreateFrame("Frame", "CullResourceBarsFrame", UIParent)
container:SetSize(BAR_WIDTH, PRIMARY_HEIGHT + BAR_GAP + SECONDARY_HEIGHT)
container:SetPoint(DEFAULT_POINT, UIParent, DEFAULT_POINT, DEFAULT_X, DEFAULT_Y)
container:SetMovable(true)
container:SetClampedToScreen(true)
container:RegisterForDrag("LeftButton")
container:Hide()

local handle = container:CreateTexture(nil, "OVERLAY")
handle:SetAllPoints()
handle:SetTexture(FLAT_TEXTURE)
handle:SetVertexColor(0.2, 1, 0.6, UNLOCK_ALPHA)
handle:Hide()

local function AddBorder(frame)
    local border = frame:CreateTexture(nil, "BACKGROUND", nil, BORDER_SUBLEVEL)
    border:SetPoint("TOPLEFT", frame, "TOPLEFT", -BORDER, BORDER)
    border:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", BORDER, -BORDER)
    border:SetTexture(FLAT_TEXTURE)
    border:SetVertexColor(0, 0, 0, 1)
end

local function CreateBar(parent, width, height)
    local bar = CreateFrame("StatusBar", nil, parent)
    bar:SetSize(width, height)
    bar:SetStatusBarTexture(FLAT_TEXTURE)
    local background = bar:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints()
    background:SetTexture(FLAT_TEXTURE)
    background:SetVertexColor(unpack(EMPTY_COLOR))
    return bar
end

local function Shade(position)
    return GRADIENT_DARK + (1 - GRADIENT_DARK) * position
end

-- from and to are where this bar starts and ends along the whole display, so segments continue one sweep.
local function ColorBar(bar, r, g, b, from, to)
    bar:SetStatusBarColor(r, g, b)
    local texture = bar:GetStatusBarTexture()
    if CreateColor and texture and texture.SetGradient then
        local dark, light = Shade(from or 0), Shade(to or 1)
        texture:SetGradient("HORIZONTAL", CreateColor(r * dark, g * dark, b * dark, 1), CreateColor(r * light, g * light, b * light, 1))
    end
end

local function CreateText(parent)
    local text = parent:CreateFontString(nil, "OVERLAY", TEXT_FONT)
    if STANDARD_TEXT_FONT then text:SetFont(STANDARD_TEXT_FONT, TEXT_SIZE, "OUTLINE") end
    text:SetPoint("CENTER")
    return text
end

local primary = CreateBar(container, BAR_WIDTH, PRIMARY_HEIGHT)
primary:SetPoint("BOTTOM", container, "BOTTOM")
AddBorder(primary)
primary:Hide()
local primaryText = CreateText(primary)

local secondaryFrame = CreateFrame("Frame", nil, container)
secondaryFrame:SetSize(BAR_WIDTH, SECONDARY_HEIGHT)
secondaryFrame:SetPoint("TOP", container, "TOP")
AddBorder(secondaryFrame)
secondaryFrame:Hide()

local secondaryOverlay = CreateFrame("Frame", nil, secondaryFrame)
secondaryOverlay:SetAllPoints()
secondaryOverlay:SetFrameLevel(secondaryFrame:GetFrameLevel() + OVERLAY_LEVEL_OFFSET)
local secondaryText = CreateText(secondaryOverlay)

local segments = {}

local function EnsureSegment(index)
    if not segments[index] then
        segments[index] = CreateBar(secondaryFrame, barWidth, SECONDARY_HEIGHT)
    end
    return segments[index]
end

local ticks = {}

-- Lines over the fill at each segment boundary, as one continuous bar with dividers rather than gapped pieces.
local function LayoutTicks(count)
    for i = 1, count - 1 do
        local tick = ticks[i]
        if not tick then
            tick = secondaryOverlay:CreateTexture(nil, "OVERLAY")
            tick:SetColorTexture(unpack(TICK_COLOR))
            ticks[i] = tick
        end
        tick:ClearAllPoints()
        tick:SetSize(TICK_THICKNESS, SECONDARY_HEIGHT)
        tick:SetPoint("LEFT", secondaryFrame, "LEFT", i / count * barWidth, 0)
        tick:Show()
    end
    for i = count, #ticks do ticks[i]:Hide() end
end

local function Layout(resource, max)
    laidOutResource, laidOutMax = resource, max
    snapSecondary = true
    local discrete = resource.segmented and max <= MAX_SEGMENTS
    local count = discrete and max or 1
    segmentCount = count
    local width = barWidth / count
    local r, g, b = ResourceColor(resource)
    for i = 1, count do
        local segment = EnsureSegment(i)
        segment:ClearAllPoints()
        segment:SetPoint("LEFT", secondaryFrame, "LEFT", (i - 1) * width, 0)
        segment:SetSize(width, SECONDARY_HEIGHT)
        ColorBar(segment, r, g, b, (i - 1) / count, i / count)
        if resource.kind == "runes" then
            segment:SetMinMaxValues(0, 1)
        elseif discrete then
            segment:SetMinMaxValues(i - 1, i)
        else
            segment:SetMinMaxValues(0, max)
        end
        segment:Show()
    end
    for i = count + 1, #segments do segments[i]:Hide() end
    LayoutTicks(count)
end

local function ReadPower(id)
    local max, current = UnitPowerMax(UNIT, id), UnitPower(UNIT, id)
    if max and max > 0 then return max, current end
    if id == POWER.ComboPoints and GetComboPoints then
        return COMBO_POINTS_MAX, GetComboPoints(UNIT, "target")
    end
    return nil
end

local function ReadAura(spells)
    for _, spell in ipairs(spells) do
        local aura = C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID and C_UnitAuras.GetPlayerAuraBySpellID(spell)
        if aura then return aura.applications end
    end
    return 0
end

local function ReadSecondary(resource)
    local kind = resource.kind
    if kind == "power" then return ReadPower(resource.id) end
    if kind == "aura" then
        if not (C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID) then return nil end
        local max = resource.max
        if type(max) == "function" then max = max() end
        return max, ReadAura(resource.spells)
    end
    if kind == "castcount" then
        if not (C_Spell and C_Spell.GetSpellCastCount) then return nil end
        return resource.max, C_Spell.GetSpellCastCount(resource.spell) or 0
    end
    if kind == "stagger" then
        if not UnitStagger then return nil end
        return UnitHealthMax(UNIT), UnitStagger(UNIT) or 0
    end
    if kind == "runes" then
        local max = UnitPowerMax(UNIT, POWER.Runes)
        if not (GetRuneCooldown and max and max > 0) then return nil end
        local ready = 0
        for i = 1, max do
            local _, _, runeReady = GetRuneCooldown(i)
            if runeReady then ready = ready + 1 end
        end
        return max, ready
    end
    return nil
end

local function UpdateRuneSegments(max, interpolation)
    local now = GetTime()
    for i = 1, max do
        local start, duration, ready = GetRuneCooldown(i)
        local fill = 1
        if not ready and start and duration and duration > 0 then
            fill = math.min(1, math.max(0, (now - start) / duration))
        end
        segments[i]:SetValue(fill, interpolation)
    end
end

local function UpdatePrimary()
    local max, current
    if primaryID then
        max, current = UnitPowerMax(UNIT, primaryID), UnitPower(UNIT, primaryID)
    end
    if not (max and max > 0) then
        primary:Hide()
        snapPrimary = true
        return
    end
    primary:Show()
    local interpolation = not snapPrimary and SMOOTH or nil
    snapPrimary = false
    primary:SetMinMaxValues(0, max, interpolation)
    primary:SetValue(current, interpolation)
    primaryText:SetFormattedText("%s", FormatValue(current))
end

local function UpdateSecondary()
    local max, current
    if secondary then max, current = ReadSecondary(secondary) end
    if not (max and max > 0) then
        secondaryFrame:Hide()
        snapSecondary = true
        return
    end
    secondaryFrame:Show()
    if secondary ~= laidOutResource or max ~= laidOutMax then Layout(secondary, max) end
    secondaryText:SetFormattedText("%s", FormatValue(current))
    local interpolation = not snapSecondary and SMOOTH or nil
    snapSecondary = false
    if secondary.kind == "runes" then
        UpdateRuneSegments(segmentCount, interpolation)
        return
    end
    for i = 1, segmentCount do segments[i]:SetValue(current, interpolation) end
end

local function ApplyWidth()
    local width = ViewerWidth() or BAR_WIDTH
    if width == barWidth then return end
    barWidth = width
    container:SetWidth(width)
    primary:SetWidth(width)
    secondaryFrame:SetWidth(width)
    laidOutResource = nil
end

local subscribers, lastNotified = {}, nil

local function State()
    return {
        classBusy = secondaryFrame:IsShown(),
        powerShown = primary:IsShown(),
        unlocked = unlocked,
        inCombat = inCombat,
    }
end

-- Fires only when what a subscriber lays out against has changed.
local function Notify()
    local state, last = State(), lastNotified
    if last and last.classBusy == state.classBusy and last.powerShown == state.powerShown
        and last.unlocked == state.unlocked and last.inCombat == state.inCombat then
        return
    end
    lastNotified = state
    for _, fn in ipairs(subscribers) do fn(state) end
end

local function Subscribe(fn)
    subscribers[#subscribers + 1] = fn
    fn(State())
end

local function Tick()
    ApplyWidth()
    UpdatePrimary()
    UpdateSecondary()
    Notify()
end

local function ApplyVisibility()
    local db = CullResourceBarsDB
    local visible = unlocked or not (db and db.hideIdle) or inCombat or UnitExists("target")
    if visible then container:Show() else container:Hide() end
    if unlocked then handle:Show() else handle:Hide() end
end

local function Refresh()
    CachePlayerClass()
    primaryID, primaryToken = UnitPowerType(UNIT)
    snapPrimary = true
    secondary = Resolve(playerClass, GetSpecID(), primaryID)
    laidOutResource = nil
    ColorBar(primary, PowerColor(primaryID, primaryToken))
    ApplyVisibility()
    Tick()
end

local function SavePosition()
    CullResourceBarsDB = CullResourceBarsDB or {}
    CullResourceBarsDB.point, CullResourceBarsDB.relPoint = SAVED_POINT, SAVED_POINT
    CullResourceBarsDB.x, CullResourceBarsDB.y = container:GetLeft(), container:GetBottom()
end

local function RestorePosition()
    local db = CullResourceBarsDB
    local anchor = _G[VIEWER_FRAME]
    container:ClearAllPoints()
    if db and db.point then
        container:SetPoint(db.point, UIParent, db.relPoint, db.x, db.y)
    elseif anchor then
        container:SetPoint("BOTTOM", anchor, "TOP", 0, BAR_GAP)
    else
        container:SetPoint(DEFAULT_POINT, UIParent, DEFAULT_POINT, DEFAULT_X, DEFAULT_Y)
    end
end

local function SetUnlocked(on)
    unlocked = on
    container:EnableMouse(on)
    ApplyVisibility()
    Notify()
end

container:SetScript("OnDragStart", function(self) self:StartMoving() end)
container:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    SavePosition()
end)
container:SetScript("OnUpdate", function(_, elapsed)
    elapsedSinceTick = elapsedSinceTick + elapsed
    if elapsedSinceTick < TICK_INTERVAL then return end
    elapsedSinceTick = 0
    Tick()
end)

-- Post-hooks, not EventRegistry callbacks: callbacks run inside Blizzard's secure Edit Mode enter and exit and taint them.
if EditModeManagerFrame and EditModeManagerFrame.EnterEditMode and EditModeManagerFrame.ExitEditMode then
    hooksecurefunc(EditModeManagerFrame, "EnterEditMode", function() SetUnlocked(true) end)
    hooksecurefunc(EditModeManagerFrame, "ExitEditMode", function() SetUnlocked(false) end)
end

local REFRESH_EVENTS = {
    "PLAYER_ENTERING_WORLD", "PLAYER_SPECIALIZATION_CHANGED", "PLAYER_TALENT_UPDATE",
    "UPDATE_SHAPESHIFT_FORM", "UNIT_DISPLAYPOWER", "UNIT_MAXPOWER",
    "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "PLAYER_TARGET_CHANGED",
}
local UNIT_EVENTS = { UNIT_DISPLAYPOWER = true, UNIT_MAXPOWER = true }

local ev = CreateFrame("Frame")
for _, event in ipairs(REFRESH_EVENTS) do
    -- Not every client knows every event; one it lacks must not stop the others registering.
    pcall(ev.RegisterEvent, ev, event)
end
ev:SetScript("OnEvent", function(_, event, unit)
    if UNIT_EVENTS[event] and unit ~= UNIT then return end
    if event == "PLAYER_ENTERING_WORLD" then RestorePosition() end
    if event == "PLAYER_REGEN_DISABLED" then inCombat = true end
    if event == "PLAYER_REGEN_ENABLED" then inCombat = false end
    Refresh()
end)

local function HandleBars(args)
    CullResourceBarsDB = CullResourceBarsDB or {}
    if args["unlock"] then
        SetUnlocked(true)
        Print("resource bars unlocked, drag to move, /cull bars lock when done")
    elseif args["lock"] then
        SetUnlocked(false)
        Print("resource bars locked")
    elseif args["idle"] then
        CullResourceBarsDB.hideIdle = not CullResourceBarsDB.hideIdle
        ApplyVisibility()
        Print(CullResourceBarsDB.hideIdle and "resource bars hidden out of combat with no target"
            or "resource bars always shown")
    elseif args["reset"] then
        CullResourceBarsDB.point, CullResourceBarsDB.relPoint = nil, nil
        CullResourceBarsDB.x, CullResourceBarsDB.y = nil, nil
        RestorePosition()
        Print("resource bar position reset")
    else
        Print("Usage: /cull bars unlock, lock, idle, reset")
    end
end

CullCommands = CullCommands or {}
CullCommands["bars"] = HandleBars

CullResourceBars = {
    Resolve = Resolve,
    Refresh = Refresh,
    Tick = Tick,
    Current = function() return primaryID, secondary end,
    Width = function() return barWidth end,
    Container = function() return container end,
    Slots = { class = SECONDARY_HEIGHT, gap = BAR_GAP, power = PRIMARY_HEIGHT },
    State = State,
    PrimaryBar = function() return primary end,
    Subscribe = Subscribe,
    Ticks = function()
        local shown = 0
        for _, tick in ipairs(ticks) do
            if tick:IsShown() then shown = shown + 1 end
        end
        return shown
    end,
    ResourceColor = ResourceColor,
    ReadSecondary = function()
        if secondary then return ReadSecondary(secondary) end
    end,
    IsShown = function() return container:IsShown() end,
}

table.insert(CullFeatures, {
    module = "Resource Bars",
    label = "Primary and class resource bars",
    description = "Power bar plus segmented combo points, holy power, runes and other class resources, as wide as the Essential cooldown viewer. Drag them in Edit Mode, or /cull bars unlock",
})
-- GENERATED, edit src/modules/resourcebars.lua
