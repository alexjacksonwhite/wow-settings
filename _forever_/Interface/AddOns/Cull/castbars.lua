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
local MARKER_COLOR = CullColors.white
local MARKER_WIDTH = 1
local LAG_MAX_MS = 200
local CASTBAR_DEFAULT_MARGIN_MS = 15
local LOG_MAX = 30
local LOG_SHOW = 8
local LOG_STALE = 5
local MS = 1000
local CASTBAR_SHOW_TIME = false
local CASTBAR_FLASH_COLOR = CullColors.castFlash
local CASTBAR_FLASH_STYLE = "hold"
local CASTBAR_FLASH_TARGET = "bar"
local CASTBAR_FLASH_BAR_ALPHA = 0.8
local FLASH_LEVEL_OFFSET = 2
local CASTBAR_FLASH_FULLSCREEN = false
local CASTBAR_FLASH_FULLSCREEN_ALPHA = 0.25
local CASTBAR_FLASH_PULSES = 3
local CASTBAR_FLASH_BLIZZARD_IN = 0.05
local CASTBAR_FLASH_BLIZZARD_OUT = 0.15
local CASTBAR_FLASH_SIZE = 40
local CASTBAR_FLASH_SECONDS = 0.4
local CASTBAR_REACTION_SECONDS = 0.01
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
    bar.label:SetWordWrap(false)
    bar.label:SetMaxLines(1)
    bar.time = Style.CreateText(bar)
    bar.time:SetPoint("RIGHT", -TEXT_INSET, 0)
    bar.time:SetJustifyH("RIGHT")
    Fit(bar)
    if unit == "player" then
        bar.marker = bar:CreateTexture(nil, "OVERLAY")
        bar.marker:SetTexture(FLAT_TEXTURE)
        bar.marker:SetVertexColor(unpack(MARKER_COLOR))
        bar.marker:SetWidth(MARKER_WIDTH)
        bar.marker:SetPoint("TOPLEFT", bar, "TOPLEFT")
        bar.marker:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT")
        bar.marker:Hide()
    end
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

local sentAt, changedAt, startDelta, entry

local function LagSeconds()
    local lag = startDelta or (CullSwing and CullSwing.Ping and CullSwing.Ping())
    if not lag then return nil end
    local extra = CullCastDB and tonumber(CullCastDB.lagMs) or CASTBAR_DEFAULT_MARGIN_MS
    return math.max(0, lag - extra / MS)
end

local function HideMarker(bar)
    if bar.marker then bar.marker:Hide() end
end

local function ShowMarker(bar, state)
    HideMarker(bar)
    local _, _, _, first, last = UnitCastingInfo("player")
    local lag = LagSeconds()
    if not (lag and type(first) == "number" and type(last) == "number") or IsSecret(first) or IsSecret(last) then return end
    local length = (last - first) / MS
    if length <= 0 then return end
    state.endAt = last / MS
    state.lag = lag
    state.share = math.max(0, math.min(1, 1 - (lag + CASTBAR_REACTION_SECONDS) / length))
    if entry then entry.lag, entry.length = lag, length end
    bar.marker:Show()
end

local flashFrame

local function FlashFrame()
    if flashFrame then return flashFrame end
    local bar = CASTBAR_FLASH_TARGET == "bar" and bars.player
    local frame = CreateFrame("Frame", nil, bar or UIParent)
    local alpha = 1
    if bar then
        frame:SetAllPoints(bar)
        frame:SetFrameLevel(bar:GetFrameLevel() + FLASH_LEVEL_OFFSET)
        alpha = CASTBAR_FLASH_BAR_ALPHA
    else
        frame:SetFrameStrata("FULLSCREEN_DIALOG")
        if CASTBAR_FLASH_FULLSCREEN then
            frame:SetAllPoints(UIParent)
            alpha = CASTBAR_FLASH_FULLSCREEN_ALPHA
        else
            frame:SetSize(CASTBAR_FLASH_SIZE, CASTBAR_FLASH_SIZE)
            frame:SetPoint("CENTER", UIParent, "CENTER")
        end
    end
    local texture = frame:CreateTexture(nil, "OVERLAY")
    texture:SetAllPoints(frame)
    texture:SetTexture(FLAT_TEXTURE)
    texture:SetVertexColor(unpack(CASTBAR_FLASH_COLOR))
    texture:SetAlpha(alpha)
    frame:Hide()
    flashFrame = frame
    return frame
end

local CASTBAR_FLASH_ALPHA = {
    solid = function() return 1 end,
    fade = function(age) return 1 - age / CASTBAR_FLASH_SECONDS end,
    pulse = function(age) return math.abs(math.sin(age / CASTBAR_FLASH_SECONDS * CASTBAR_FLASH_PULSES * math.pi)) end,
}

local function HideFlash()
    if not flashFrame or not (flashFrame.started or flashFrame:IsShown()) then return end
    if UIFrameFlashStop then UIFrameFlashStop(flashFrame) end
    flashFrame.started = false
    flashFrame:Hide()
end

local function ShowFlash(age)
    if not CullFlags.CastFlash then return end
    if not age or age >= CASTBAR_FLASH_SECONDS then return HideFlash() end
    local frame = FlashFrame()
    if CASTBAR_FLASH_STYLE == "blizzard" then
        if UIFrameFlash and not frame.started then
            frame.started = true
            UIFrameFlash(frame, CASTBAR_FLASH_BLIZZARD_IN, CASTBAR_FLASH_BLIZZARD_OUT, CASTBAR_FLASH_SECONDS, false, 0, 0)
        end
        return
    end
    frame:SetAlpha((CASTBAR_FLASH_ALPHA[CASTBAR_FLASH_STYLE] or CASTBAR_FLASH_ALPHA.solid)(age))
    frame:Show()
end

local function PlaceMarker(bar, state)
    if not (bar.marker and state.share) then return end
    local x = state.share * bar:GetWidth()
    bar.marker:ClearAllPoints()
    bar.marker:SetPoint("TOPLEFT", bar, "TOPLEFT", x, 0)
    bar.marker:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", x, 0)
    local now = GetTime()
    if not state.flashAt and now >= state.endAt - state.lag - CASTBAR_REACTION_SECONDS then state.flashAt = now end
    if CASTBAR_FLASH_STYLE == "hold" then
        if state.flashAt and not state.held then
            state.held = true
            Style.ColorBar(bar, unpack(CASTBAR_FLASH_COLOR))
        end
        return
    end
    ShowFlash(state.flashAt and now - state.flashAt)
end

local function NoteStart()
    local now = GetTime()
    startDelta = sentAt and now - sentAt <= LOG_STALE and now - sentAt or nil
    sentAt = nil
    local ping = CullSwing and CullSwing.Ping and CullSwing.Ping()
    entry = { spell = (UnitCastingInfo("player")), delta = startDelta, ping = ping }
end

local function NoteMove()
    local state = states.player
    if entry and state.kind == "cast" and state.endAt and not entry.move then
        entry.move = GetTime() - state.endAt
    end
end

local function NoteOutcome(outcome)
    if not entry then return end
    if entry.outcome then
        entry.late = outcome
        return
    end
    entry.outcome = outcome
    CullCastDB = CullCastDB or {}
    local log = CullCastDB.log or {}
    CullCastDB.log = log
    log[#log + 1] = entry
    if #log > LOG_MAX then table.remove(log, 1) end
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
    local state = { kind = channel and "channel" or "cast", duration = duration, name = text or name }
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
    if unit == "player" then
        DockGroup()
        if channel then HideMarker(bar) else ShowMarker(bar, state) end
    end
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

local function Rescue(unit, castID)
    local state, bar = states[unit], bars[unit]
    if state.kind ~= "failed" or GetTime() - state.at > FAIL_HOLD or SameCast(state, castID) == false then return end
    Style.ColorBar(bar, unpack(CAST_COLOR))
    bar.label:SetText(state.name or "")
    End(unit)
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
    if remaining == nil or IsSecret(remaining) or not CASTBAR_SHOW_TIME then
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
        if unit == "player" and not RUNNING[kind] then
            HideMarker(bar)
            HideFlash()
        end
        if RUNNING[kind] and not StillCasting(unit) then
            Conclude(unit)
        elseif RUNNING[kind] then
            SetTime(bar, state.duration:GetRemainingDuration())
            if unit == "player" then PlaceMarker(bar, state) end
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
local EVENTS = {
    "PLAYER_ENTERING_WORLD", "PLAYER_TARGET_CHANGED", "PLAYER_FOCUS_CHANGED",
    "CURRENT_SPELL_CAST_CHANGED", "UNIT_SPELLCAST_SENT", "UNIT_SPELLCAST_SUCCEEDED", "PLAYER_STARTED_MOVING",
}
for event in pairs(UNIT_HANDLERS) do EVENTS[#EVENTS + 1] = event end
for _, event in ipairs(EVENTS) do
    CullRegisterEvent(ev, event)
end
local OUTCOMES = {
    UNIT_SPELLCAST_SUCCEEDED = "succeeded", UNIT_SPELLCAST_FAILED = "failed", UNIT_SPELLCAST_INTERRUPTED = "interrupted",
}
ev:SetScript("OnEvent", function(_, event, unit, castID)
    if event == "PLAYER_ENTERING_WORLD" then
        SetBlizzardFrames()
        RefreshAll()
    elseif UNIT_CHANGES[event] then
        if bars[UNIT_CHANGES[event]] then Refresh(UNIT_CHANGES[event]) end
    elseif event == "CURRENT_SPELL_CAST_CHANGED" then
        changedAt = GetTime()
    elseif event == "PLAYER_STARTED_MOVING" then
        NoteMove()
    elseif event == "UNIT_SPELLCAST_SENT" then
        if unit == "player" then sentAt, changedAt = changedAt or GetTime(), nil end
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        if unit == "player" then
            sentAt = nil
            NoteOutcome(OUTCOMES[event])
            Rescue(unit, castID)
        end
    elseif bars[unit] then
        if unit == "player" then
            if event == "UNIT_SPELLCAST_START" then NoteStart() end
            if OUTCOMES[event] then NoteOutcome(OUTCOMES[event]) end
        end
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
    elseif action == "lag" then
        local value = tonumber(unit)
        if value and value >= 0 and value <= LAG_MAX_MS then CullCastDB.lagMs = value end
        CullPrint(string.format("move marker safety margin %d ms (0 to %d), taken off the send to start delay (or ping when there is none) so the marker lands later", CullCastDB.lagMs or CASTBAR_DEFAULT_MARGIN_MS, LAG_MAX_MS))
    elseif action == "log" then
        local log = CullCastDB.log or {}
        for index = math.max(1, #log - LOG_SHOW + 1), #log do
            local row = log[index]
            CullPrint(string.format("%s len %.2f delta %s ping %s lag %s move %s -> %s%s", tostring(row.spell), row.length or 0,
                row.delta and string.format("%.0fms", row.delta * MS) or "?", row.ping and string.format("%.0fms", row.ping * MS) or "?",
                row.lag and string.format("%.0fms", row.lag * MS) or "?", row.move and string.format("%+.0fms", row.move * MS) or "none",
                tostring(row.outcome), row.late and (" then " .. row.late) or ""))
        end
        if #log == 0 then CullPrint("no casts logged yet") end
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
CullCommandUsage["cast"] = "enable or disable player, target or focus, stack always or casting, lag <ms>, log, test, status"

CullCastBars = {
    Draw = Draw,
    State = function(unit) return states[unit] end,
    Shown = function(unit) return bars[unit] ~= nil and bars[unit]:IsShown() end,
}

table.insert(CullFeatures, {
    module = "Cast Bars",
    label = "Player, target and focus cast bars",
    description = "Flat cast bars in the resource bars' width, the player's docked under them and dragged with them as one group. Only the player bar is on by default. The game's bar returns when one is disabled. /cull cast enable or disable player, target or focus, /cull cast test. The player bar marks when to start moving so a cast still goes off (/cull cast lag, /cull cast log)",
})
-- GENERATED, edit src/modules/castbars.lua
