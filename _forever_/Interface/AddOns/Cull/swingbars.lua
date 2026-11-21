if not (CullSwing and CullResourceBars and CullResourceBars.Subscribe) then return end

local SLOT_HEIGHT = math.floor(CullResourceBars.Slots.class / 4)
local POWER_HEIGHT = CullResourceBars.Slots.power
local ROW_GAP = 1
local MIN_ROW = 2
local STRIP_HEIGHT = 3
local STRIP_MAX = 2
local STRIP_EDGES = { "bottom", "top" }
local MELEE_COLOR = CullColors.swingMelee
local COLORS = { mh = MELEE_COLOR, oh = MELEE_COLOR, ranged = CullColors.swingRanged }
local NAMES = { mh = "main hand", oh = "off hand", ranged = "ranged" }
local BLIZZARD_FRAMES = {
    mh = "SwingTimerMainHandFrame", oh = "SwingTimerOffHandFrame", ranged = "SwingTimerRangedFrame",
}
local Style = CullBarStyle
local FLAT_TEXTURE = Style.FLAT_TEXTURE
local SLOT_TRACK = CullColors.swingSlotTrack
local STRIP_TRACK = CullColors.shadow
local PREVIEW_LOOP = Style.PREVIEW_LOOP
local END_FADE = Style.END_FADE
local LINE_COLOR = CullColors.barLine
local LINE_WIDTH = 1
local WINDUP_LIMIT = CullSwing.WINDUP_LIMIT
local LAG_MAX_MS = 100
local PARRY_FLASH, PARRY_FLASH_ALPHA, PARRY_FLASH_SUBLEVEL = 0.35, 0.9, 7

local container = CullResourceBars.Container()

local function Layout(wanted, classBusy)
    local rows = {}
    if classBusy then
        for i = 1, math.min(#wanted, STRIP_MAX) do
            rows[i] = { key = wanted[i], edge = STRIP_EDGES[i], height = STRIP_HEIGHT }
        end
        return { mode = "strip", rows = rows }
    end
    local count = #wanted
    if count == 0 then return { mode = "slot", rows = rows, height = 0 } end
    local needed = count * MIN_ROW + (count - 1) * ROW_GAP
    local height = math.max(SLOT_HEIGHT, needed)
    local each = MIN_ROW + math.floor((height - needed) / count)
    for i, key in ipairs(wanted) do
        rows[i] = { key = key, y = (i - 1) * (each + ROW_GAP), height = each }
    end
    return { mode = "slot", rows = rows, height = height }
end


local function PlaceLine(bar, share)
    local line = bar.line
    if not share then
        line:Hide()
        return
    end
    local x = floor(bar:GetWidth() * (1 - share) + 0.5)
    if x ~= line.x then
        line.x = x
        line:ClearAllPoints()
        line:SetPoint("TOPLEFT", bar, "TOPLEFT", x, 0)
        line:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", x, 0)
    end
    line:Show()
end

local function CreateRow(key)
    local bar = CreateFrame("StatusBar", "CullSwingBar_" .. key, container)
    bar.key = key
    bar:SetStatusBarTexture(FLAT_TEXTURE)
    local color = COLORS[key]
    bar:SetStatusBarColor(color[1], color[2], color[3])
    bar:SetMinMaxValues(0, 1)
    bar:SetFrameLevel(container:GetFrameLevel() + Style.LEVEL_ABOVE_POWER)
    bar.border = Style.AddBorder(bar)
    bar.track = Style.AddTrack(bar)
    bar:Hide()
    if key == "ranged" then
        bar.line = bar:CreateTexture(nil, "OVERLAY")
        bar.line:SetTexture(FLAT_TEXTURE)
        bar.line:SetVertexColor(unpack(LINE_COLOR))
        bar.line:SetWidth(LINE_WIDTH)
    end
    if key == "mh" then
        bar.flash = bar:CreateTexture(nil, "OVERLAY", nil, PARRY_FLASH_SUBLEVEL)
        bar.flash:SetAllPoints(bar)
        bar.flash:SetTexture(FLAT_TEXTURE)
        bar.flash:SetVertexColor(unpack(CullColors.white))
        bar.flash:SetAlpha(0)
    end
    return bar
end

local rows = {}
local laidOut = { rows = {} }
local classBusy, unlocked = false, false

local function IsHidden(key)
    return CullSwingDB and CullSwingDB.hidden and CullSwingDB.hidden[key] == true
end

local function IsEnabled()
    return not (CullSwingDB and CullSwingDB.enabled and CullSwingDB.enabled.swing == false)
end

local function Visible()
    local list = {}
    if not IsEnabled() then return list end
    for _, key in ipairs(CullSwing.Wanted(unlocked)) do
        if not IsHidden(key) then list[#list + 1] = key end
    end
    return list
end

local function Place(bar, row, mode)
    bar:ClearAllPoints()
    bar:SetHeight(row.height)
    if mode == "slot" then
        local y = (CullResourceBars.Offset("slot") or 0) + row.y
        bar:SetPoint("TOPLEFT", container, "TOPLEFT", 0, -y)
        bar:SetPoint("TOPRIGHT", container, "TOPRIGHT", 0, -y)
        bar.border:Show()
        bar.track:SetVertexColor(unpack(SLOT_TRACK))
        return
    end
    local power = CullResourceBars.PrimaryBar()
    local lift = row.edge == "bottom" and 0 or POWER_HEIGHT - row.height
    bar:SetPoint("BOTTOMLEFT", power, "BOTTOMLEFT", 0, lift)
    bar:SetPoint("BOTTOMRIGHT", power, "BOTTOMRIGHT", 0, lift)
    bar.border:Hide()
    bar.track:SetVertexColor(unpack(STRIP_TRACK))
end

local meleeShown, gated = true, false

local function Relayout()
    gated = CullSwing.MeleeGated()
    meleeShown = CullSwing.MeleeActive()
    local layout = Layout(Visible(), classBusy)
    CullResourceBars.SetSlotHeight(layout.mode == "slot" and layout.height or nil)
    laidOut = { mode = layout.mode, rows = layout.rows }
    local used = {}
    for _, row in ipairs(layout.rows) do
        rows[row.key] = rows[row.key] or CreateRow(row.key)
        Place(rows[row.key], row, layout.mode)
        used[row.key] = true
    end
    for key, bar in pairs(rows) do
        if not used[key] then bar:Hide() end
    end
end

local function SetFillAlpha(bar, alpha)
    if bar.fillAlpha == alpha then return end
    bar.fillAlpha = alpha
    local color = COLORS[bar.key]
    bar:SetStatusBarColor(color[1], color[2], color[3], alpha)
end

local function FadeProgress(key, now)
    local ended = CullSwing.State(key).endedAt
    if not ended or now - ended >= END_FADE then return 0, 0 end
    return 1, 1 - (now - ended) / END_FADE
end

local function DrawFlash(bar, now)
    local parried = CullSwing.State(bar.key).parriedAt
    local age = parried and now - parried or PARRY_FLASH
    local alpha = age < PARRY_FLASH and PARRY_FLASH_ALPHA * (1 - age / PARRY_FLASH) or 0
    if bar.flash.alpha == alpha then return end
    bar.flash.alpha = alpha
    bar.flash:SetAlpha(alpha)
end

local function Draw()
    if not container:IsShown() then return end
    if gated and (CullSwing.MeleeActive() or unlocked) ~= (meleeShown or unlocked) then Relayout() end
    local now = GetTime()
    for _, row in ipairs(laidOut.rows) do
        local bar = rows[row.key]
        local progress = CullSwing.Progress(row.key, now)
        local alpha = 1
        if unlocked then
            progress = (now % PREVIEW_LOOP) / PREVIEW_LOOP
        elseif not progress then
            progress, alpha = FadeProgress(row.key, now)
        end
        if bar.drawn ~= progress then
            bar.drawn = progress
            bar:SetValue(progress)
        end
        SetFillAlpha(bar, alpha)
        bar:Show()
        if bar.line then PlaceLine(bar, laidOut.mode == "slot" and CullSwing.WindupShare() or nil) end
        if bar.flash then DrawFlash(bar, now) end
    end
end

local function SetBlizzardSwingFrames()
    for key, name in pairs(BLIZZARD_FRAMES) do
        local frame = _G[name]
        if frame and frame.SetAlpha then
            Style.Suppress(frame, IsEnabled() and not IsHidden(key))
        end
    end
end

CullResourceBars.Subscribe(function(state)
    classBusy, unlocked = state.classBusy, state.unlocked
    Relayout()
end)

local function Rect(frame)
    if not frame then return nil end
    return { left = frame:GetLeft(), bottom = frame:GetBottom(), width = frame:GetWidth(), height = frame:GetHeight() }
end

local function Snapshot()
    CullSwingDB = CullSwingDB or {}
    local snap = { mode = laidOut.mode, container = Rect(container), apis = {}, blizzard = {}, rows = {}, state = {} }
    snap.apis.C_SwingTimer = C_SwingTimer ~= nil
    snap.apis.PlayerSwingType = Enum ~= nil and Enum.PlayerSwingType ~= nil
    snap.apis.IsSpellKnown = IsSpellKnown ~= nil
    snap.wanted = CullSwing.Wanted()
    snap.apis.UnitRangedDamage = UnitRangedDamage ~= nil
    snap.apis.GetNetStats = GetNetStats ~= nil
    snap.apis.TooltipInfo = C_TooltipInfo ~= nil
    snap.windup = { block = (CullSwing.Windup(CullSwing.State("ranged").dur)), share = CullSwing.WindupShare(),
        ping = CullSwing.Ping() }
    for _, row in ipairs(laidOut.rows) do
        local bar = rows[row.key]
        snap.rows[row.key] = { height = row.height, y = row.y, edge = row.edge, rect = Rect(bar), shown = bar:IsShown() }
    end
    for key, name in pairs(BLIZZARD_FRAMES) do
        local frame = _G[name]
        snap.blizzard[key] = frame and { alpha = frame:GetAlpha(), shown = frame:IsShown() } or false
    end
    for _, key in ipairs({ "mh", "oh", "ranged" }) do
        local st = CullSwing.State(key)
        snap.state[key] = { start = st.start, dur = st.dur, active = st.active }
    end
    CullSwingDB.snapshot = snap
    CullSwingDB.swings = CullSwing.Log()
end

local ev = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_EQUIPMENT_CHANGED", "SPELLS_CHANGED", "PLAYER_LOGOUT" }) do
    CullRegisterEvent(ev, event)
end
ev:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGOUT" then return Snapshot() end
    if event == "PLAYER_ENTERING_WORLD" then SetBlizzardSwingFrames() end
    Relayout()
end)
ev:SetScript("OnUpdate", Draw)

local function HandleSwing(args, words)
    CullSwingDB = CullSwingDB or {}
    CullSwingDB.hidden = CullSwingDB.hidden or {}
    local action, key = words[2] and words[2]:lower(), words[3] and words[3]:lower()
    if action == "enable" or action == "disable" then
        CullSwingDB.enabled = CullSwingDB.enabled or {}
        CullSwingDB.enabled.swing = action == "enable"
        SetBlizzardSwingFrames()
        Relayout()
        CullPrint(action == "enable" and "swing bars enabled" or "swing bars disabled, the game's own show again")
    elseif (action == "hide" or action == "show") and NAMES[key] then
        CullSwingDB.hidden[key] = action == "hide" or nil
        SetBlizzardSwingFrames()
        Relayout()
        CullPrint(NAMES[key] .. (action == "hide" and " swing bar hidden" or " swing bar shown"))
    elseif args["melee"] then
        local on = CullSwing.ToggleMeleeReset()
        CullPrint(on and "a melee swing restarts the Auto Shot reload" or "melee swings leave the Auto Shot reload alone")
    elseif args["combat"] then
        local on = CullSwing.ToggleCombatPrint()
        CullPrint(on and "parry, dodge, miss, block and resist against you print to chat" or "combat chat print off")
    elseif args["status"] then
        local names = {}
        for _, row in ipairs(laidOut.rows) do names[#names + 1] = row.key .. " " .. row.height end
        CullPrint((IsEnabled() and "" or "disabled, ") .. (laidOut.mode or "none") .. ": "
            .. (#names > 0 and table.concat(names, ", ") or "no rows"))
    elseif action == "windup" then
        local value = tonumber(key)
        if key == "reset" then
            CullSwingDB.windup = nil
        elseif value and value > 0 and value < WINDUP_LIMIT then
            CullSwingDB.windup = value
        end
        CullPrint(string.format("Auto Shot windup %.2fs, latency allowance %.2fs, ping %.0f ms",
            select(3, CullSwing.Windup(0)), select(1, CullSwing.Windup(0)) - select(3, CullSwing.Windup(0)),
            CullSwing.Ping() * 1000))
    elseif action == "lag" then
        local value = tonumber(key)
        if value and value >= 0 and value <= LAG_MAX_MS then CullSwingDB.lagMs = value end
        CullPrint(string.format("extra latency allowance %d ms (0 to %d)", CullSwingDB.lagMs or 0, LAG_MAX_MS))
    else
        CullPrint("Usage: /cull swing " .. CullCommandUsage["swing"])
    end
end

CullCommands = CullCommands or {}
CullCommands["swing"] = HandleSwing
CullCommandUsage = CullCommandUsage or {}
CullCommandUsage["swing"] = "enable, disable, hide or show mh, oh or ranged, melee, combat, windup, lag, status"

CullSwingBars = {
    Layout = Layout,
    Relayout = Relayout,
    Draw = Draw,
    Rows = function() return laidOut.rows end,
    Mode = function() return laidOut.mode end,
    RowShown = function(key) return rows[key] ~= nil and rows[key]:IsShown() end,
}

table.insert(CullFeatures, {
    module = "Swing Timers",
    label = "Swing bars in the resource bars",
    description = "Main hand, off hand and Auto Shot timers from the game's own swing event, in the free class resource slot or as strips on the power bar when combo points use it. /cull swing enable or disable, /cull swing hide mh, oh or ranged",
})
-- GENERATED, edit src/modules/swingbars.lua
