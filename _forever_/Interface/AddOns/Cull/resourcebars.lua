local Style = CullBarStyle
local BAR_WIDTH = 223
local PRIMARY_HEIGHT = 15
local SECONDARY_HEIGHT = 14
local BAR_GAP = 4
local SWING_GAP = 0
local GROUP_ALPHA = 0.75
local TICK_THICKNESS = 1
local TICK_COLOR = CullColors.black
local OVERLAY_LEVEL_OFFSET = 2
local MANA_ID, MANA_TOKEN = 0, "MANA"
local MANA_COLOR = CullColors.mana
local EMPTY_COLOR = CullColors.resourceEmpty
local TICK_INTERVAL = 0.1
local MAX_SEGMENTS = 10
local DEFAULT_POINT, DEFAULT_X, DEFAULT_Y = "CENTER", 0, -180
local VIEWER_FRAME = "EssentialCooldownViewer"
local GAMEPAD_BAR_FRAME = "GamepadMainActionBarFrame"
local GAMEPAD_GAP = 48
local MANAGED_VIEWERS = { "BuffIconCooldownViewer", "EssentialCooldownViewer", "UtilityCooldownViewer" }
local RELAYOUT_DELAY = 1
local MIN_SYNC_WIDTH = 1
local SHRINK_GRACE = 1
local SAVED_POINT = "BOTTOMLEFT"
local FLAT_TEXTURE = Style.FLAT_TEXTURE
local UNLOCK_ALPHA = 0.35
local FALLBACK_COLOR = CullColors.white
local UNIT = "player"
local ABBREVIATE_ABOVE = 100000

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

local COLORS = CullColors.resource

local RUNE_COLORS = CullColors.rune

local function Power(id, color) return { kind = "power", id = id, segmented = true, color = color } end
local function Aura(spells, max, color, segmented)
    return { kind = "aura", spells = spells, max = max, color = color, segmented = segmented }
end

local MANA = { kind = "power", id = POWER.Mana }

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

local hasSpecialization = GetSpecialization ~= nil

local SMOOTH = Enum and Enum.StatusBarInterpolation and Enum.StatusBarInterpolation.ExponentialEaseOut
local snapPrimary, snapSecondary = true, true

local playerClass
local primaryID, primaryToken
local secondary, laidOutResource, laidOutMax, segmentCount
local inCombat, unlocked = false, false
local elapsedSinceTick = 0

local function CachePlayerClass()
    if playerClass then return end
    local _, class = UnitClass(UNIT)
    if class and not IsSecret(class) then playerClass = class end
end

local function GetSpecID()
    if not hasSpecialization then return nil end
    local spec = GetSpecialization()
    return spec and (GetSpecializationInfo(spec)) or nil
end

local function FormatValue(value)
    if IsSecret(value) then return value end
    if AbbreviateNumbers and value >= ABBREVIATE_ABOVE then return AbbreviateNumbers(value) end
    return floor(value + 0.5)
end

local function PowerColor(id, token)
    if id == MANA_ID or token == MANA_TOKEN then return MANA_COLOR[1], MANA_COLOR[2], MANA_COLOR[3] end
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
local narrowSince

local function ViewerWidth()
    local viewer = _G[VIEWER_FRAME]
    if not (viewer and viewer:IsShown()) then return nil end
    local width = viewer:GetWidth()
    if not width or IsSecret(width) or width <= MIN_SYNC_WIDTH then return nil end
    return width
end

local container = CreateFrame("Frame", "CullResourceBarsFrame", UIParent)
container:SetSize(BAR_WIDTH, PRIMARY_HEIGHT + BAR_GAP + SECONDARY_HEIGHT)
container:SetPoint(DEFAULT_POINT, UIParent, DEFAULT_POINT, DEFAULT_X, DEFAULT_Y)
container:SetAlpha(GROUP_ALPHA)
container:SetMovable(true)
container:SetClampedToScreen(true)
container:RegisterForDrag("LeftButton")
container:Hide()

local handle = container:CreateTexture(nil, "OVERLAY")
handle:SetAllPoints()
handle:SetTexture(FLAT_TEXTURE)
handle:SetVertexColor(unpack(CullColorAlpha(CullColors.unlockHandle, UNLOCK_ALPHA)))
handle:Hide()

local function CreateBar(parent, width, height)
    local bar = CreateFrame("StatusBar", nil, parent)
    bar:SetSize(width, height)
    bar:SetStatusBarTexture(FLAT_TEXTURE)
    Style.AddTrack(bar, EMPTY_COLOR)
    return bar
end

local primary = CreateBar(container, BAR_WIDTH, PRIMARY_HEIGHT)
Style.AddBorder(primary)
primary:Hide()
local primaryOverlay = CreateFrame("Frame", nil, primary)
primaryOverlay:SetAllPoints()
primaryOverlay:SetFrameLevel(primary:GetFrameLevel() + Style.LEVEL_ABOVE_POWER + 1)
local primaryText = Style.CreateText(primaryOverlay, "CENTER")

local secondaryFrame = CreateFrame("Frame", nil, container)
secondaryFrame:SetSize(BAR_WIDTH, SECONDARY_HEIGHT)
Style.AddBorder(secondaryFrame)
secondaryFrame:Hide()

local secondaryOverlay = CreateFrame("Frame", nil, secondaryFrame)
secondaryOverlay:SetAllPoints()
secondaryOverlay:SetFrameLevel(secondaryFrame:GetFrameLevel() + OVERLAY_LEVEL_OFFSET)
local secondaryText = Style.CreateText(secondaryOverlay, "CENTER")

local segments = {}

local function EnsureSegment(index)
    if not segments[index] then
        segments[index] = CreateBar(secondaryFrame, barWidth, SECONDARY_HEIGHT)
    end
    return segments[index]
end

local ticks = {}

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
        Style.ColorBar(segment, r, g, b, (i - 1) / count, i / count)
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
    local width = max(ViewerWidth() or 0, BAR_WIDTH)
    if width >= barWidth then
        narrowSince = nil
    else
        narrowSince = narrowSince or GetTime()
        if GetTime() - narrowSince < SHRINK_GRACE then return end
        narrowSince = nil
    end
    if width == barWidth then return end
    barWidth = width
    container:SetWidth(width)
    primary:SetWidth(width)
    secondaryFrame:SetWidth(width)
    laidOutResource = nil
end

local DEFAULT_ORDER = { "cast", "slot", "power" }
local ORDER_ALIASES = {
    cast = "cast", power = "power", mana = "power", primary = "power",
    swing = "slot", slot = "slot", class = "slot", secondary = "slot",
}
local ORDER_LABELS = { slot = "swing", power = "power", cast = "cast" }

local function IsOrder(list)
    if type(list) ~= "table" or #list ~= #DEFAULT_ORDER then return false end
    local seen = {}
    for _, item in ipairs(list) do
        if not ORDER_LABELS[item] or seen[item] then return false end
        seen[item] = true
    end
    return true
end

local function SavedOrder()
    local saved = CullResourceBarsDB and CullResourceBarsDB.order
    return IsOrder(saved) and saved or DEFAULT_ORDER
end

local castHeight, slotHeight, offsets, layoutRevision = nil, nil, {}, 0

local function GapBetween(above, below)
    local swingAndPower = (above == "slot" and below == "power") or (above == "power" and below == "slot")
    return slotHeight and swingAndPower and SWING_GAP or BAR_GAP
end

local function Stack()
    local heights = { slot = slotHeight or SECONDARY_HEIGHT, power = PRIMARY_HEIGHT, cast = castHeight }
    local y, previous = 0, nil
    offsets = {}
    for _, item in ipairs(SavedOrder()) do
        local height = heights[item]
        if height and height > 0 then
            if previous then y = y + GapBetween(previous, item) end
            offsets[item] = y
            y = y + height
            previous = item
        end
    end
    container:SetHeight(y)
    primary:ClearAllPoints()
    primary:SetPoint("TOP", container, "TOP", 0, -offsets.power)
    secondaryFrame:ClearAllPoints()
    secondaryFrame:SetPoint("TOP", container, "TOP", 0, -(offsets.slot or 0))
    layoutRevision = layoutRevision + 1
end

Stack()

local subscribers, lastNotified = {}, nil

local function State()
    return {
        classBusy = secondaryFrame:IsShown(),
        powerShown = primary:IsShown(),
        unlocked = unlocked,
        inCombat = inCombat,
        layout = layoutRevision,
    }
end

local function Notify()
    local state, last = State(), lastNotified
    if last and last.classBusy == state.classBusy and last.powerShown == state.powerShown
        and last.unlocked == state.unlocked and last.inCombat == state.inCombat and last.layout == state.layout then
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

local function IsEnabled()
    return not (CullResourceBarsDB and CullResourceBarsDB.enabled == false)
end

local function ApplyVisibility()
    local db = CullResourceBarsDB
    local visible = IsEnabled() and (unlocked or not (db and db.hideIdle) or inCombat or UnitExists("target"))
    if visible then container:Show() else container:Hide() end
    if unlocked and IsEnabled() then handle:Show() else handle:Hide() end
end

local function Refresh()
    CachePlayerClass()
    primaryID, primaryToken = UnitPowerType(UNIT)
    snapPrimary = true
    secondary = Resolve(playerClass, GetSpecID(), primaryID)
    laidOutResource = nil
    Style.ColorBar(primary, PowerColor(primaryID, primaryToken))
    ApplyVisibility()
    Tick()
end

local function SavePosition()
    CullResourceBarsDB = CullResourceBarsDB or {}
    CullResourceBarsDB.point, CullResourceBarsDB.relPoint = SAVED_POINT, SAVED_POINT
    CullResourceBarsDB.x, CullResourceBarsDB.y = container:GetLeft(), container:GetBottom()
end

local function GamepadBar()
    local gamepad = _G[GAMEPAD_BAR_FRAME]
    return gamepad and gamepad:IsShown() and gamepad or nil
end

local function ManagedFrames()
    local managed = GetBottomManagedFrameContainer and GetBottomManagedFrameContainer()
    return managed and GamepadBar() and managed or nil
end

local dragging = false

local function IsSaved()
    return CullResourceBarsDB and CullResourceBarsDB.point
end

local function ViewerActive(viewer)
    if not (viewer and viewer:IsShown()) then return false end
    for _, child in ipairs({ viewer:GetChildren() }) do
        if child ~= viewer.Selection and child:IsShown() then return true end
    end
    return false
end

local function TopViewer()
    for _, name in ipairs(MANAGED_VIEWERS) do
        if ViewerActive(_G[name]) then return _G[name] end
    end
end

local function DefaultAnchor()
    if GamepadBar() then
        local viewer = ManagedFrames() and TopViewer()
        if viewer then return viewer, BAR_GAP end
        return GamepadBar(), GAMEPAD_GAP
    end
    return _G[VIEWER_FRAME], BAR_GAP
end

local function DockManagedFrames()
    local managed = ManagedFrames()
    if not managed then return end
    managed:ClearAllPoints()
    if IsSaved() or dragging then
        managed:SetPoint("TOP", container, "BOTTOM", 0, -BAR_GAP)
    else
        managed:SetPoint("BOTTOM", GamepadBar(), "TOP", 0, BAR_GAP)
    end
end

local lastAnchor

local function RestorePosition()
    local db = CullResourceBarsDB
    local anchor, gap = DefaultAnchor()
    lastAnchor = anchor
    container:ClearAllPoints()
    if IsSaved() then
        container:SetPoint(db.point, UIParent, db.relPoint, db.x, db.y)
    elseif anchor then
        container:SetPoint("BOTTOM", anchor, "TOP", 0, gap)
    else
        container:SetPoint(DEFAULT_POINT, UIParent, DEFAULT_POINT, DEFAULT_X, DEFAULT_Y)
    end
    DockManagedFrames()
end

local managedHooked = false
local function HookManagedFrames()
    if managedHooked or not ManageFramePositions then return end
    managedHooked = true
    hooksecurefunc("ManageFramePositions", DockManagedFrames)
end

local function SetCastSlot(height)
    if castHeight == height then return end
    castHeight = height
    Stack()
    Notify()
end

local function SetSlotHeight(height)
    if slotHeight == height then return end
    slotHeight = height
    Stack()
    Notify()
end

local function OrderLabels()
    local labels = {}
    for i, item in ipairs(SavedOrder()) do labels[i] = ORDER_LABELS[item] end
    return table.concat(labels, ", ")
end

local function SetUnlocked(on)
    unlocked = on
    container:EnableMouse(on)
    ApplyVisibility()
    Notify()
end

container:SetScript("OnDragStart", function(self)
    dragging = true
    DockManagedFrames()
    self:StartMoving()
end)
container:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    dragging = false
    SavePosition()
    DockManagedFrames()
end)
container:SetScript("OnUpdate", function(_, elapsed)
    elapsedSinceTick = elapsedSinceTick + elapsed
    if elapsedSinceTick < TICK_INTERVAL then return end
    elapsedSinceTick = 0
    Tick()
    if GamepadBar() and not (IsSaved() or dragging) and DefaultAnchor() ~= lastAnchor then RestorePosition() end
end)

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
    CullRegisterEvent(ev, event)
end
ev:SetScript("OnEvent", function(_, event, unit)
    if UNIT_EVENTS[event] and unit ~= UNIT then return end
    if event == "PLAYER_ENTERING_WORLD" then
        Stack()
        HookManagedFrames()
        RestorePosition()
        C_Timer.After(RELAYOUT_DELAY, RestorePosition)
    end
    if event == "PLAYER_REGEN_DISABLED" then inCombat = true end
    if event == "PLAYER_REGEN_ENABLED" then inCombat = false end
    Refresh()
end)

local function HandleOrder(words)
    if words[3] == "reset" then
        CullResourceBarsDB.order = nil
    elseif words[3] then
        local order = {}
        for i = 1, #DEFAULT_ORDER do order[i] = words[i + 2] and ORDER_ALIASES[words[i + 2]:lower()] end
        if #order ~= #DEFAULT_ORDER or not IsOrder(order) or words[#DEFAULT_ORDER + 3] then
            return CullPrint("Usage: /cull bars order cast power swing (top to bottom, any order), or order reset")
        end
        CullResourceBarsDB.order = order
    end
    Stack()
    Notify()
    CullPrint("order, top to bottom: " .. OrderLabels())
end

local function HandleBars(args, words)
    CullResourceBarsDB = CullResourceBarsDB or {}
    if args["order"] then
        HandleOrder(words)
    elseif args["unlock"] then
        SetUnlocked(true)
        CullPrint("resource bars unlocked, drag to move, /cull bars lock when done")
    elseif args["lock"] then
        SetUnlocked(false)
        CullPrint("resource bars locked")
    elseif args["enable"] or args["disable"] then
        CullResourceBarsDB.enabled = args["enable"] == true
        ApplyVisibility()
        Notify()
        CullPrint(CullResourceBarsDB.enabled and "resource bars enabled" or "resource bars disabled")
    elseif args["idle"] then
        CullResourceBarsDB.hideIdle = not CullResourceBarsDB.hideIdle
        ApplyVisibility()
        CullPrint(CullResourceBarsDB.hideIdle and "resource bars hidden out of combat with no target"
            or "resource bars always shown")
    elseif args["reset"] then
        CullResourceBarsDB.point, CullResourceBarsDB.relPoint = nil, nil
        CullResourceBarsDB.x, CullResourceBarsDB.y = nil, nil
        RestorePosition()
        CullPrint("resource bar position reset")
    else
        CullPrint("Usage: /cull bars enable, disable, unlock, lock, idle, reset, order cast power swing")
    end
end

CullCommands = CullCommands or {}
CullCommands["bars"] = HandleBars
CullCommandUsage = CullCommandUsage or {}
CullCommandUsage["bars"] = "unlock, lock, idle, reset, order cast power swing, order reset"

CullResourceBars = {
    VIEWER_FRAME = VIEWER_FRAME,
    MIN_SYNC_WIDTH = MIN_SYNC_WIDTH,
    Resolve = Resolve,
    Refresh = Refresh,
    Tick = Tick,
    Current = function() return primaryID, secondary end,
    Width = function()
        ApplyWidth()
        return barWidth
    end,
    Container = function() return container end,
    Slots = { class = SECONDARY_HEIGHT, power = PRIMARY_HEIGHT },
    SetSlotHeight = SetSlotHeight,
    SetCastSlot = SetCastSlot,
    Offset = function(item) return offsets[item] end,
    Order = function() return { unpack(SavedOrder()) } end,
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
    IsEnabled = IsEnabled,
    Alpha = GROUP_ALPHA,
}

table.insert(CullFeatures, {
    module = "Resource Bars",
    label = "Primary and class resource bars",
    description = "Power bar plus segmented combo points, holy power, runes and other class resources, as wide as the Essential cooldown viewer. Drag them in Edit Mode, or /cull bars unlock. /cull bars enable or disable, /cull bars order cast power swing sets the stack order",
})
-- GENERATED, edit src/modules/resourcebars.lua
