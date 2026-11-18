if not (UnitCastingInfo and UnitChannelInfo and UnitCastingDuration and UnitChannelDuration) then return end
local DIRECTION = Enum and Enum.StatusBarTimerDirection
local INTERPOLATION = Enum and Enum.StatusBarInterpolation
if not (DIRECTION and INTERPOLATION) then return end

local UNITS = { "player", "target", "focus" }
local BLIZZARD_FRAMES = {
    player = "PlayerCastingBarFrame", target = "TargetFrameSpellBar", focus = "FocusFrameSpellBar",
}
local HEIGHT = 14
local Style = CullBarStyle
local FLAT_TEXTURE = Style.FLAT_TEXTURE
local TRACK_COLOR = CullColors.castTrack
local CAST_COLOR = CullColors.cast
local CHANNEL_COLOR = CullColors.castChannel
local SHIELD_COLOR = CullColors.gray
local FAILED_COLOR = CullColors.castFailed
local SHIELD_SUBLEVEL = 1
local TEXT_INSET = 4
local TIME_RESERVE = 34
local GROUP_ALPHA = CullResourceBars and CullResourceBars.Alpha or 1
local END_FADE = Style.END_FADE
local FAIL_HOLD = 0.6
local LATE_INTERRUPT = 0.1
local TEST_SECONDS = 3
local TEST_NAME = "Cull cast bar test"
local PREVIEW_LOOP = Style.PREVIEW_LOOP
local PREVIEW_TEXT = "Cast bar"

local Readable = Style.Readable
local RUNNING = { cast = true, channel = true }

local bars, states = {}, {}
local unlocked = false

local DEFAULT_ENABLED = { player = true, target = false, focus = false }

local function IsEnabled(unit)
    local saved = CullCastDB and CullCastDB.enabled and CullCastDB.enabled[unit]
    if saved ~= nil then return saved end
    return DEFAULT_ENABLED[unit] == true
end

local function Fit(bar)
    local source = bar.source
    local width = source:GetWidth() * source:GetEffectiveScale() / bar:GetEffectiveScale()
    bar:SetWidth(width)
    if bar.label then bar.label:SetWidth(math.max(width - 2 * (TIME_RESERVE + TEXT_INSET), 1)) end
end

local function CreateBar(unit, anchor)
    local bar = CreateFrame("StatusBar", "CullCastBar_" .. unit, UIParent)
    bar:SetStatusBarTexture(FLAT_TEXTURE)
    bar:SetMinMaxValues(0, 1)
    bar:SetHeight(HEIGHT)
    local group = CullResourceBars and CullResourceBars.Container and CullResourceBars.Container()
    if group and unit == "player" then
        bar:SetPoint("TOP", group, "TOP")
    else
        bar:SetPoint("CENTER", anchor, "CENTER")
    end
    bar.docked = group ~= nil and unit == "player"
    bar.source = group or anchor
    Fit(bar)
    if bar.source.HookScript then bar.source:HookScript("OnSizeChanged", function() Fit(bar) end) end
    if bar.docked then
        bar:RegisterForDrag("LeftButton")
        for _, script in ipairs({ "OnDragStart", "OnDragStop" }) do
            bar:SetScript(script, function()
                local forward = group:GetScript(script)
                if forward then forward(group) end
            end)
        end
    end
    bar.border = Style.AddBorder(bar)
    bar.track = Style.AddTrack(bar, TRACK_COLOR)
    bar.shield = bar:CreateTexture(nil, "ARTWORK", nil, SHIELD_SUBLEVEL)
    bar.shield:SetAllPoints(bar:GetStatusBarTexture())
    bar.shield:SetTexture(FLAT_TEXTURE)
    bar.shield:SetVertexColor(unpack(SHIELD_COLOR))
    bar.shield:SetAlpha(0)
    bar.label = Style.CreateText(bar)
    bar.label:SetPoint("CENTER")
    bar.label:SetJustifyH("CENTER")
    bar.time = Style.CreateText(bar)
    bar.time:SetPoint("RIGHT", -TEXT_INSET, 0)
    bar.time:SetJustifyH("RIGHT")
    Fit(bar)
    bar:Hide()
    return bar
end

for _, unit in ipairs(UNITS) do
    states[unit] = {}
    local anchor = _G[BLIZZARD_FRAMES[unit]]
    if anchor then bars[unit] = CreateBar(unit, anchor) end
end
if not next(bars) then return end

local FADE_ANIMATIONS = { "HoldFadeOutAnim", "FadeOutAnim" }

local function SuppressFades(frame)
    for _, key in ipairs(FADE_ANIMATIONS) do
        local group = frame[key]
        if type(group) == "table" and group.Play and group.Stop then
            hooksecurefunc(group, "Play", function(self)
                if not frame.cullSuppressed then return end
                self:Stop()
                frame:Hide()
            end)
        end
    end
end

local function OnDemand()
    local saved = CullCastDB and CullCastDB.onDemand
    return saved == nil or saved
end

local function Dock()
    local player = bars.player
    if not (player and player.docked) then return end
    player:ClearAllPoints()
    player:SetPoint("TOP", player.source, "TOP", 0, -(CullResourceBars.Offset("cast") or 0))
end

local function DockGroup()
    local player = bars.player
    if not (player and player.docked and CullResourceBars.SetCastSlot) then return end
    local active = unlocked or not OnDemand() or (states.player ~= nil and states.player.kind ~= nil)
    CullResourceBars.SetCastSlot(IsEnabled("player") and active and HEIGHT or nil)
    Dock()
end

local function SetBlizzardFrames()
    for unit, name in pairs(BLIZZARD_FRAMES) do
        local frame = bars[unit] and _G[name]
        if frame and frame.SetAlpha then
            if Style.Suppress(frame, IsEnabled(unit)) then SuppressFades(frame) end
        end
    end
    DockGroup()
end

local function SetShield(bar, notInterruptible)
    local shield = bar.shield
    if shield.SetAlphaFromBoolean then
        shield:SetAlphaFromBoolean(notInterruptible)
    elseif not IsSecret(notInterruptible) then
        shield:SetAlpha(notInterruptible and 1 or 0)
    else
        shield:SetAlpha(0)
    end
end

local function Placeholder(unit, now)
    local bar = bars[unit]
    local mode = bar.source:IsShown() and (unlocked and "preview" or (IsEnabled(unit) and not (bar.docked and OnDemand()) and "empty")) or nil
    if not mode then
        bar.mode = nil
        bar:Hide()
        return
    end
    if bar.mode ~= mode then
        bar.mode = mode
        bar:SetMinMaxValues(0, 1)
        Style.ColorBar(bar, unpack(CAST_COLOR))
        bar.label:SetText(mode == "preview" and PREVIEW_TEXT or "")
        bar.time:SetText("")
        SetShield(bar, false)
        bar:SetAlpha(GROUP_ALPHA)
        bar:Show()
    end
    bar:SetValue(mode == "preview" and (now % PREVIEW_LOOP) / PREVIEW_LOOP or 0)
end

local function Clear(unit)
    states[unit] = {}
    local bar = bars[unit]
    bar.mode = nil
    if bar.docked then
        Placeholder(unit, GetTime())
        if unit == "player" then DockGroup() end
    else
        bar:Hide()
    end
end

local function Begin(unit, stale)
    local bar = bars[unit]
    if not bar or unlocked or not IsEnabled(unit) then return false end
    local channel = false
    local name, text, _, _, _, _, castID, notInterruptible = UnitCastingInfo(unit)
    local duration = name and UnitCastingDuration(unit)
    if not name then
        channel = true
        name, text, _, _, _, _, notInterruptible = UnitChannelInfo(unit)
        duration = name and UnitChannelDuration(unit)
    end
    if not (name and duration) then return false end
    if stale and Readable(castID) and castID == stale then return false end
    local state = { kind = channel and "channel" or "cast", duration = duration }
    if Readable(castID) then state.castID = castID end
    if not IsSecret(notInterruptible) then state.notInterruptible = notInterruptible end
    states[unit] = state
    bar.mode = nil
    local color = channel and CHANNEL_COLOR or CAST_COLOR
    Style.ColorBar(bar, unpack(color))
    bar:SetTimerDuration(duration, INTERPOLATION.Immediate, channel and DIRECTION.RemainingTime or DIRECTION.ElapsedTime)
    bar.label:SetText(text or name)
    SetShield(bar, unit ~= "player" and notInterruptible)
    Fit(bar)
    bar:SetAlpha(GROUP_ALPHA)
    bar:Show()
    if unit == "player" then DockGroup() end
    return true
end

local function Refresh(unit)
    if not Begin(unit) then Clear(unit) end
end

local function Finish(unit, kind, hold)
    local state = states[unit]
    state.kind, state.at, state.hold = kind, GetTime(), hold
end

local function End(unit)
    Finish(unit, "ended", 0)
end

local function Fail(unit, text)
    local bar = bars[unit]
    Finish(unit, "failed", FAIL_HOLD)
    bar.mode = nil
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(1)
    bar:SetAlpha(GROUP_ALPHA)
    Style.ColorBar(bar, unpack(FAILED_COLOR))
    SetShield(bar, false)
    bar.label:SetText(text)
    bar.time:SetText("")
end

local function StillCasting(unit)
    return UnitCastingInfo(unit) or UnitChannelInfo(unit)
end

local function SameCast(state, castID)
    if not (state.castID and castID ~= nil and Readable(castID)) then return nil end
    return state.castID == castID
end

local function Conclude(unit)
    local state = states[unit]
    if Begin(unit, state.castID) then return end
    if state.interrupted then Fail(unit, state.interrupted) else End(unit) end
end

local function OnStop(unit, castID)
    local state = states[unit]
    if not RUNNING[state.kind] or SameCast(state, castID) == false then return end
    Conclude(unit)
end

local function OnFailure(text, interrupt)
    return function(unit, castID)
        local state = states[unit]
        local live = RUNNING[state.kind]
        local late = interrupt and state.kind == "ended" and GetTime() - state.at <= LATE_INTERRUPT
        if not (live or late) then return end
        local same = SameCast(state, castID)
        if same == false then return end
        if live and same == nil and StillCasting(unit) then
            if interrupt then state.interrupted = text end
            return
        end
        Fail(unit, text)
    end
end

local UNIT_HANDLERS = {
    UNIT_SPELLCAST_START = Refresh,
    UNIT_SPELLCAST_CHANNEL_START = Refresh,
    UNIT_SPELLCAST_DELAYED = Refresh,
    UNIT_SPELLCAST_CHANNEL_UPDATE = Refresh,
    UNIT_SPELLCAST_INTERRUPTIBLE = Refresh,
    UNIT_SPELLCAST_NOT_INTERRUPTIBLE = Refresh,
    UNIT_SPELLCAST_STOP = OnStop,
    UNIT_SPELLCAST_CHANNEL_STOP = OnStop,
    UNIT_SPELLCAST_FAILED = OnFailure(_G["FAILED"] or "Failed", false),
    UNIT_SPELLCAST_INTERRUPTED = OnFailure(_G["INTERRUPTED"] or "Interrupted", true),
}
local UNIT_CHANGES = { PLAYER_TARGET_CHANGED = "target", PLAYER_FOCUS_CHANGED = "focus" }

local function RefreshAll()
    for unit in pairs(bars) do Refresh(unit) end
end

local function ClearAll()
    for unit in pairs(bars) do Clear(unit) end
end

local function StartTest()
    if unlocked then return false end
    local now = GetTime()
    for unit, bar in pairs(bars) do
        if IsEnabled(unit) then
            states[unit] = { kind = "test", at = now }
            bar.mode = nil
            bar:SetMinMaxValues(0, 1)
            Style.ColorBar(bar, unpack(CAST_COLOR))
            bar.label:SetText(TEST_NAME)
            SetShield(bar, false)
            Fit(bar)
            bar:SetAlpha(GROUP_ALPHA)
            bar:Show()
            if unit == "player" then DockGroup() end
        end
    end
    return true
end

local function SetTime(bar, remaining)
    if remaining == nil or IsSecret(remaining) then
        bar.time:SetText("")
    else
        bar.time:SetFormattedText("%.1f", remaining)
    end
end

local function Draw()
    local now = GetTime()
    for unit, bar in pairs(bars) do
        local state = states[unit]
        local kind = state.kind
        if RUNNING[kind] and not StillCasting(unit) then
            Conclude(unit)
        elseif RUNNING[kind] then
            SetTime(bar, state.duration:GetRemainingDuration())
        elseif kind == "test" then
            local share = (now - state.at) / TEST_SECONDS
            if share >= 1 then
                Clear(unit)
            else
                bar:SetValue(share)
                SetTime(bar, TEST_SECONDS * (1 - share))
            end
        elseif kind then
            local fade = now - state.at - state.hold
            if fade >= END_FADE then
                Clear(unit)
            else
                bar:SetAlpha(GROUP_ALPHA * (fade > 0 and 1 - fade / END_FADE or 1))
            end
        elseif bar.docked then
            Placeholder(unit, now)
        end
    end
end

local function SetUnlocked(on)
    if unlocked == on then return end
    unlocked = on
    for _, bar in pairs(bars) do
        if bar.docked then bar:EnableMouse(on) end
    end
    if on then ClearAll() else RefreshAll() end
end

if CullResourceBars and CullResourceBars.Subscribe then
    CullResourceBars.Subscribe(function(state)
        SetUnlocked(state.unlocked == true)
        Dock()
    end)
end

local ev = CreateFrame("Frame")
local EVENTS = { "PLAYER_ENTERING_WORLD", "PLAYER_TARGET_CHANGED", "PLAYER_FOCUS_CHANGED" }
for event in pairs(UNIT_HANDLERS) do EVENTS[#EVENTS + 1] = event end
for _, event in ipairs(EVENTS) do
    CullRegisterEvent(ev, event)
end
ev:SetScript("OnEvent", function(_, event, unit, castID)
    if event == "PLAYER_ENTERING_WORLD" then
        SetBlizzardFrames()
        RefreshAll()
    elseif UNIT_CHANGES[event] then
        if bars[UNIT_CHANGES[event]] then Refresh(UNIT_CHANGES[event]) end
    elseif bars[unit] then
        UNIT_HANDLERS[event](unit, castID)
    end
end)
ev:SetScript("OnUpdate", Draw)

local function HandleCast(args, words)
    CullCastDB = CullCastDB or {}
    CullCastDB.enabled = CullCastDB.enabled or {}
    local action, unit = words[2] and words[2]:lower(), words[3] and words[3]:lower()
    if (action == "enable" or action == "disable") and bars[unit] then
        CullCastDB.enabled[unit] = action == "enable"
        SetBlizzardFrames()
        if IsEnabled(unit) then Refresh(unit) else Clear(unit) end
        CullPrint(unit .. (action == "enable" and " cast bar enabled" or " cast bar disabled, the game's own shows again"))
    elseif action == "stack" and (unit == "always" or unit == "casting") then
        CullCastDB.onDemand = unit == "casting"
        DockGroup()
        CullPrint(unit == "casting" and "player cast bar takes room in the stack only while casting" or "player cast bar always takes room in the stack")
    elseif args["test"] then
        CullPrint(StartTest() and "test cast on every cast bar for " .. TEST_SECONDS .. " seconds"
            or "close Edit Mode and /cull bars lock first")
    elseif args["status"] then
        local parts = {}
        for _, name in ipairs(UNITS) do
            local state = bars[name] and states[name].kind or (bars[name] and "idle" or "no game bar")
            parts[#parts + 1] = name .. " " .. (IsEnabled(name) and state or "disabled")
        end
        CullPrint(table.concat(parts, ", "))
    else
        CullPrint("Usage: /cull cast " .. CullCommandUsage["cast"])
    end
end

CullCommands = CullCommands or {}
CullCommands["cast"] = HandleCast
CullCommandUsage = CullCommandUsage or {}
CullCommandUsage["cast"] = "enable or disable player, target or focus, stack always or casting, test, status"

CullCastBars = {
    Draw = Draw,
    State = function(unit) return states[unit] end,
    Shown = function(unit) return bars[unit] ~= nil and bars[unit]:IsShown() end,
}

table.insert(CullFeatures, {
    module = "Cast Bars",
    label = "Player, target and focus cast bars",
    description = "Flat cast bars in the resource bars' width, the player's docked under them and dragged with them as one group. Only the player bar is on by default. The game's bar returns when one is disabled. /cull cast enable or disable player, target or focus, /cull cast test",
})
-- GENERATED, edit src/modules/castbars.lua
