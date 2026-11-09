-- Cull: Swing Bars
-- Draws CullSwing inside the resource bars' envelope, so it never changes the size the Edit Mode layout was built
-- around. While the class slot above the power bar is free (no combo points, runes, ...), the wanted hands share it as
-- rows. While it is busy, they become thin strips on the power bar's own edges. Rows are children of the resource bars
-- frame, so its width, drag, Edit Mode unlock and idle hiding apply to them too.
-- Usage: /cull swing hide or show mh, oh or ranged, /cull swing melee, /cull swing status

if not (CullSwing and CullResourceBars and CullResourceBars.Subscribe) then return end

local SLOT_HEIGHT = CullResourceBars.Slots.class
local POWER_HEIGHT = CullResourceBars.Slots.power
local ROW_GAP = 1
local MIN_ROW = 4
local STRIP_HEIGHT = 3
local STRIP_MAX = 2
local WEIGHT = { mh = 1, oh = 1, ranged = 2 }
local STRIP_EDGES = { "bottom", "top" }
local MELEE_COLOR = { 0.72, 0.52, 0.40 }
local COLORS = { mh = MELEE_COLOR, oh = MELEE_COLOR, ranged = { 0.41, 0.75, 0.12 } }
local NAMES = { mh = "main hand", oh = "off hand", ranged = "ranged" }
local BLIZZARD_FRAMES = {
    mh = "SwingTimerMainHandFrame", oh = "SwingTimerOffHandFrame", ranged = "SwingTimerRangedFrame",
}
local FLAT_TEXTURE = [[Interface\Buttons\WHITE8X8]]
local EMPTY_COLOR = { 0.1, 0.05, 0.12, 0.9 }
local STRIP_TRACK = { 0, 0, 0, 0.75 }
local BORDER = 1
local BORDER_SUBLEVEL = -8
local LEVEL_ABOVE_POWER = 3
local PREVIEW_LOOP = 2
local END_FADE = 0.2
local LINE_COLOR = { 1, 1, 1, 0.9 }
local LINE_WIDTH = 1
local WINDUP_LIMIT = 2
local LAG_MAX_MS = 100

local container = CullResourceBars.Container()

-- Rows by slot, each 14 units tall at most, laid out top to bottom in a free slot.
local function Layout(wanted, classBusy)
    local rows = {}
    if classBusy then
        for i = 1, math.min(#wanted, STRIP_MAX) do
            rows[i] = { key = wanted[i], edge = STRIP_EDGES[i], height = STRIP_HEIGHT }
        end
        return { mode = "strip", rows = rows }
    end
    local count = #wanted
    if count == 0 then return { mode = "slot", rows = rows } end
    local extra = SLOT_HEIGHT - count * MIN_ROW - (count - 1) * ROW_GAP
    local total = 0
    for _, key in ipairs(wanted) do total = total + WEIGHT[key] end
    local y = 0
    for i, key in ipairs(wanted) do
        local height = MIN_ROW + math.floor(extra * WEIGHT[key] / total)
        rows[i] = { key = key, y = y, height = height }
        y = y + height + ROW_GAP
    end
    return { mode = "slot", rows = rows }
end


-- The Auto Shot line: from here on the shot is committed, so moving before the fill reaches it holds the shot back.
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
    bar:SetFrameLevel(container:GetFrameLevel() + LEVEL_ABOVE_POWER)
    bar.border = bar:CreateTexture(nil, "BACKGROUND", nil, BORDER_SUBLEVEL)
    bar.border:SetPoint("TOPLEFT", -BORDER, BORDER)
    bar.border:SetPoint("BOTTOMRIGHT", BORDER, -BORDER)
    bar.border:SetTexture(FLAT_TEXTURE)
    bar.border:SetVertexColor(0, 0, 0, 1)
    bar.track = bar:CreateTexture(nil, "BACKGROUND")
    bar.track:SetAllPoints()
    bar.track:SetTexture(FLAT_TEXTURE)
    bar:Hide()
    if key == "ranged" then
        bar.line = bar:CreateTexture(nil, "OVERLAY")
        bar.line:SetTexture(FLAT_TEXTURE)
        bar.line:SetVertexColor(unpack(LINE_COLOR))
        bar.line:SetWidth(LINE_WIDTH)
    end
    return bar
end

local rows = {}
local laidOut = { rows = {} }
local classBusy, unlocked = false, false

local function IsHidden(key)
    return CullSwingDB and CullSwingDB.hidden and CullSwingDB.hidden[key] == true
end

local function Visible()
    local list = {}
    for _, key in ipairs(CullSwing.Wanted()) do
        if not IsHidden(key) then list[#list + 1] = key end
    end
    return list
end

local function Place(bar, row, mode)
    bar:ClearAllPoints()
    bar:SetHeight(row.height)
    if mode == "slot" then
        bar:SetPoint("TOPLEFT", container, "TOPLEFT", 0, -row.y)
        bar:SetPoint("TOPRIGHT", container, "TOPRIGHT", 0, -row.y)
        bar.border:Show()
        bar.track:SetVertexColor(unpack(EMPTY_COLOR))
        return
    end
    local lift = row.edge == "bottom" and 0 or POWER_HEIGHT - row.height
    bar:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", 0, lift)
    bar:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT", 0, lift)
    bar.border:Hide()
    bar.track:SetVertexColor(unpack(STRIP_TRACK))
end

local function Relayout()
    local layout = Layout(Visible(), classBusy)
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

-- A swing that ended with nothing after it fades out full, like the game's castbar, instead of snapping to empty.
-- Once faded the fill stays at alpha 0 until the next swing starts: restoring alpha in the frame the value drops to
-- empty showed one frame of a full bar in game.
local function FadeProgress(key, now)
    local ended = CullSwing.State(key).endedAt
    if not ended or now - ended >= END_FADE then return 0, 0 end
    return 1, 1 - (now - ended) / END_FADE
end

local function Draw()
    if not container:IsShown() then return end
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
        bar:SetValue(progress)
        SetFillAlpha(bar, alpha)
        bar:Show()
        if bar.line then PlaceLine(bar, laidOut.mode == "slot" and CullSwing.WindupShare() or nil) end
    end
end

local function SetBlizzardSwingFrames()
    for key, name in pairs(BLIZZARD_FRAMES) do
        local frame = _G[name]
        if frame and frame.SetAlpha then
            local suppressed = not IsHidden(key)
            frame.cullSuppressed = suppressed
            frame:SetAlpha(suppressed and 0 or 1)
            if not frame.cullHooked then
                frame.cullHooked = true
                hooksecurefunc(frame, "SetAlpha", function(self, alpha)
                    if self.cullSuppressed and alpha ~= 0 then self:SetAlpha(0) end
                end)
            end
        end
    end
end

CullResourceBars.Subscribe(function(state)
    classBusy, unlocked = state.classBusy, state.unlocked
    Relayout()
end)
CullSwing.Subscribe(function(slot)
    if slot == "ranged" and not rows.ranged and not IsHidden("ranged") then Relayout() end
end)

local function Rect(frame)
    if not frame then return nil end
    return { left = frame:GetLeft(), bottom = frame:GetBottom(), width = frame:GetWidth(), height = frame:GetHeight() }
end

-- Written at logout, so a /reload after playing is all a debugging session needs.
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
    pcall(ev.RegisterEvent, ev, event)
end
ev:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGOUT" then return Snapshot() end
    if event == "PLAYER_ENTERING_WORLD" then SetBlizzardSwingFrames() end
    Relayout()
end)
ev:SetScript("OnUpdate", Draw)

local function Print(message)
    CullPrint(message)
end

local function HandleSwing(args, words)
    CullSwingDB = CullSwingDB or {}
    CullSwingDB.hidden = CullSwingDB.hidden or {}
    local action, key = words[2] and words[2]:lower(), words[3] and words[3]:lower()
    if (action == "hide" or action == "show") and NAMES[key] then
        CullSwingDB.hidden[key] = action == "hide" or nil
        SetBlizzardSwingFrames()
        Relayout()
        Print(NAMES[key] .. (action == "hide" and " swing bar hidden" or " swing bar shown"))
    elseif args["melee"] then
        local on = CullSwing.ToggleMeleeReset()
        Print(on and "a melee swing restarts the Auto Shot reload" or "melee swings leave the Auto Shot reload alone")
    elseif args["status"] then
        local names = {}
        for _, row in ipairs(laidOut.rows) do names[#names + 1] = row.key .. " " .. row.height end
        Print((laidOut.mode or "none") .. ": " .. (#names > 0 and table.concat(names, ", ") or "no rows"))
    elseif action == "windup" then
        local value = tonumber(key)
        if key == "reset" then
            CullSwingDB.windup = nil
        elseif value and value > 0 and value < WINDUP_LIMIT then
            CullSwingDB.windup = value
        end
        Print(string.format("Auto Shot windup %.2fs, latency allowance %.2fs, ping %.0f ms",
            select(3, CullSwing.Windup(0)), select(1, CullSwing.Windup(0)) - select(3, CullSwing.Windup(0)),
            CullSwing.Ping() * 1000))
    elseif action == "lag" then
        local value = tonumber(key)
        if value and value >= 0 and value <= LAG_MAX_MS then CullSwingDB.lagMs = value end
        Print(string.format("extra latency allowance %d ms (0 to %d)", CullSwingDB.lagMs or 0, LAG_MAX_MS))
    else
        Print("Usage: /cull swing hide or show mh, oh or ranged, melee, windup, lag, status")
    end
end

CullCommands = CullCommands or {}
CullCommands["swing"] = HandleSwing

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
    description = "Main hand, off hand and Auto Shot timers from the game's own swing event, in the free class resource slot or as strips on the power bar when combo points use it. /cull swing hide mh, oh or ranged",
})
-- GENERATED, edit src/modules/swingbars.lua
