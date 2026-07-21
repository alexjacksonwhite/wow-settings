-- MythicPlusCount - Keystone Timer Frame: header, timer, boss rows, forces bar.
local ADDON_NAME, NS = ...
local MPC = NS.MPC
local L = NS.L

local KeystoneFrame = {}
MPC.KeystoneFrame = KeystoneFrame

local mainFrame, titleBar, timerSection, timerBar, forcesSection
local headerText, levelText, timerText, breakpointText, plus3Text, plus2Text, plus1Text
local plus3Marker, plus2Marker, deathCounter
local bestTimeText, prevTimeText
local forcesLabel, forcesBar, forcesBarText
local forcesMilestoneOverlay
local forcesMilestoneLines  = {}
local forcesMilestoneLabels = {}
local forcesMilestoneDrawn  = 0
local bossRows = {}

local inEditMode = false
local allFontStrings = {}

local PADDING = 6
local BOSS_ROW_HEIGHT = 24
local FORCES_MILESTONE_POOL_SIZE = 10

local DEFAULT_FONT = "Fonts\\FRIZQT__.TTF"
local DEFAULT_BAR_TEXTURE = "Interface\\TargetingFrame\\UI-StatusBar"
local DEFAULT_BORDER_TEXTURE = "Interface\\Buttons\\WHITE8X8"

local LSM
local function GetLSM()
    if LSM == nil then
        LSM = LibStub and LibStub("LibSharedMedia-3.0", true) or false
    end
    return LSM
end

local function FetchMedia(category, name, fallback)
    if not name or name == "" then return fallback end
    local lsm = GetLSM()
    if lsm then
        local p = lsm:Fetch(category, name)
        if p then return p end
    end
    if category == "font" and (name:find("\\") or name:find("/")) then return name end
    return fallback
end

local function FetchFont(name)         return FetchMedia("font",      name, DEFAULT_FONT) end
local function FetchBarTexture(name)   return FetchMedia("statusbar", name, DEFAULT_BAR_TEXTURE) end
local function FetchBorderTexture(name) return FetchMedia("border",   name, DEFAULT_BORDER_TEXTURE) end

local function SetFontSafe(fs, path, size, flags)
    if not pcall(fs.SetFont, fs, path, size, flags or "") then
        fs:SetFont(DEFAULT_FONT, size, flags or "")
    end
end

local function DB()
    return MPC.db and MPC.db.keystoneTimer or nil
end

local function GetColor(key)
    local db = DB()
    if db and db.colors and db.colors[key] then
        local c = db.colors[key]
        return c.r or 1, c.g or 1, c.b or 1, c.a or 1
    end
    if key == "green"      then return 0.30, 0.85, 0.40, 1
    elseif key == "yellow" then return 1.00, 0.82, 0.00, 1
    elseif key == "red"    then return 0.90, 0.35, 0.35, 1
    elseif key == "accent" then return 0.30, 0.70, 1.00, 1
    elseif key == "bright" then return 1.00, 1.00, 1.00, 1
    elseif key == "dim"    then return 0.55, 0.55, 0.60, 1
    elseif key == "bg"     then return 0.08, 0.08, 0.10, 0.95
    elseif key == "border" then return 0.25, 0.25, 0.30, 1
    end
    return 1, 1, 1, 1
end

local function GetFontPath()
    local db = DB()
    return FetchFont(db and db.font or "Friz Quadrata TT")
end

local function GetFontSize(kind)
    local db = DB()
    if not db then return 12 end
    if kind == "timer"  then return db.timerFontSize or 24 end
    if kind == "header" then return db.headerFontSize or 11 end
    if kind == "small"  then return (db.fontSize or 12) - 3 end
    return (db.fontSize or 12) - 2
end

local function GetFrameWidth()      local db = DB(); return (db and db.frameWidth) or 220 end
local function GetForcesBarHeight() local db = DB(); return (db and db.forcesBar and db.forcesBar.height) or 14 end
local function GetTimerBarHeight()  local db = DB(); return (db and db.timerBar  and db.timerBar.height)  or 6 end

local function RegisterFS(fs, sizeKey)
    allFontStrings[#allFontStrings + 1] = { fs = fs, sizeKey = sizeKey }
end

local function FmtTime(seconds, isMain)
    local db = DB() or {}
    local mode = db.showMS
    if mode == true then mode = "all" end
    local K = MPC.KeystoneTimer
    if mode == "all" or (mode == "main" and isMain) then
        return K.FormatTime(seconds)
    end
    return K.FormatTimeMSOnly(seconds)
end

local function FmtPlaceholder(isMain)
    local db = DB() or {}
    local mode = db.showMS
    if mode == true then mode = "all" end
    if mode == "all" or (mode == "main" and isMain) then return "--:--.--" end
    return "--:--"
end

local function AbbreviateBossName(name)
    if not name then return "" end
    local commaStripped = name:match("^([^,]+)")
    if commaStripped and #commaStripped < #name then
        return strtrim(commaStripped)
    end
    if #name > 20 then return name:sub(1, 18) .. ".." end
    return name
end

local function StyleBackdrop(frame)
    local db = DB() or {}
    frame:SetBackdrop({
        bgFile   = "Interface\\Buttons\\WHITE8X8",
        edgeFile = FetchBorderTexture(db.borderTexture),
        edgeSize = 1,
        insets   = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    frame:SetBackdropColor(GetColor("bg"))
    frame:SetBackdropBorderColor(GetColor("border"))
end

local function CreateLSMBar(parent, height)
    local bar = CreateFrame("StatusBar", nil, parent)
    bar:SetHeight(height)
    bar:SetMinMaxValues(0, 100)
    bar:SetValue(0)
    local db = DB() or {}
    bar:SetStatusBarTexture(FetchBarTexture(db.timerBar and db.timerBar.texture))
    return bar
end

local function CreateBossRow(parent, index)
    local row = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    row:SetHeight(BOSS_ROW_HEIGHT)
    row:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8" })
    local ar, ag, ab = GetColor("accent")
    row:SetBackdropColor(ar * 0.15, ag * 0.15, ab * 0.15, 0.6)

    local fontPath = GetFontPath()
    local fontSize = GetFontSize("normal")

    local numBg = row:CreateTexture(nil, "ARTWORK")
    numBg:SetSize(20, 20)
    numBg:SetPoint("LEFT", 3, 0)
    numBg:SetColorTexture(ar, ag, ab, 0.20)
    row.numBg = numBg

    local numText = row:CreateFontString(nil, "OVERLAY")
    SetFontSafe(numText, fontPath, fontSize - 1, "OUTLINE")
    numText:SetPoint("CENTER", numBg, "CENTER", 0, 0)
    numText:SetTextColor(GetColor("accent"))
    numText:SetText(tostring(index))
    RegisterFS(numText, "normal")
    row.numText = numText

    local name = row:CreateFontString(nil, "OVERLAY")
    SetFontSafe(name, fontPath, fontSize - 1, "")
    name:SetPoint("LEFT", numBg, "RIGHT", 6, 0)
    name:SetPoint("RIGHT", row, "RIGHT", -70, 0)
    name:SetJustifyH("LEFT")
    name:SetWordWrap(false)
    name:SetTextColor(GetColor("bright"))
    RegisterFS(name, "normal")
    row.name = name

    local killTime = row:CreateFontString(nil, "OVERLAY")
    SetFontSafe(killTime, fontPath, fontSize - 1, "")
    killTime:SetPoint("RIGHT", row, "RIGHT", -6, 0)
    killTime:SetJustifyH("RIGHT")
    killTime:SetTextColor(GetColor("dim"))
    killTime:SetText("--:--")
    RegisterFS(killTime, "normal")
    row.killTime = killTime

    local delta = row:CreateFontString(nil, "OVERLAY")
    SetFontSafe(delta, fontPath, GetFontSize("small"), "")
    delta:SetPoint("RIGHT", killTime, "LEFT", -4, 0)
    delta:SetJustifyH("RIGHT")
    delta:SetTextColor(GetColor("dim"))
    RegisterFS(delta, "small")
    row.delta = delta

    local check = row:CreateFontString(nil, "OVERLAY")
    SetFontSafe(check, fontPath, fontSize, "OUTLINE")
    check:SetPoint("CENTER", numBg, "CENTER", 0, 0)
    check:SetTextColor(GetColor("green"))
    check:SetText("|TInterface\\RaidFrame\\ReadyCheck-Ready:12:12|t")
    check:Hide()
    RegisterFS(check, "normal")
    row.check = check

    row.killed = false
    return row
end

function KeystoneFrame:Init()
    if mainFrame then return end

    wipe(allFontStrings)

    mainFrame = CreateFrame("Frame", "MythicPlusCountKeystoneTimer", UIParent, "BackdropTemplate")
    mainFrame:SetSize(GetFrameWidth(), 200)
    StyleBackdrop(mainFrame)
    mainFrame:SetFrameStrata("MEDIUM")
    mainFrame:SetClampedToScreen(true)

    mainFrame:EnableMouse(true)
    mainFrame:SetMovable(true)
    mainFrame:RegisterForDrag("LeftButton")
    mainFrame:SetScript("OnDragStart", function(f)
        local db = DB()
        if db and not db.locked then f:StartMoving() end
    end)
    mainFrame:SetScript("OnDragStop", function(f)
        f:StopMovingOrSizing()
        local point, _, relPoint, x, y = f:GetPoint()
        if DB() then DB().position = { point, relPoint, x, y } end
    end)

    local db = DB()
    mainFrame:ClearAllPoints()
    if db and db.position then
        mainFrame:SetPoint(db.position[1], UIParent, db.position[2], db.position[3], db.position[4])
    else
        mainFrame:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -300, -20)
    end

    local fontPath = GetFontPath()

    -- Title bar
    titleBar = CreateFrame("Frame", nil, mainFrame)
    titleBar:SetHeight(22)
    titleBar:SetPoint("TOPLEFT", 0, 0)
    titleBar:SetPoint("TOPRIGHT", 0, 0)

    local sep = titleBar:CreateTexture(nil, "ARTWORK")
    sep:SetHeight(1)
    sep:SetPoint("BOTTOMLEFT", 0, 0)
    sep:SetPoint("BOTTOMRIGHT", 0, 0)
    sep:SetColorTexture(GetColor("border"))

    headerText = titleBar:CreateFontString(nil, "OVERLAY")
    SetFontSafe(headerText, fontPath, GetFontSize("header"), "")
    headerText:SetPoint("LEFT", 8, 0)
    headerText:SetTextColor(GetColor("accent"))
    headerText:SetText("Mythic+")
    RegisterFS(headerText, "header")

    levelText = titleBar:CreateFontString(nil, "OVERLAY")
    SetFontSafe(levelText, fontPath, GetFontSize("header"), "OUTLINE")
    levelText:SetPoint("RIGHT", titleBar, "RIGHT", -8, 0)
    levelText:SetTextColor(GetColor("yellow"))
    levelText:SetText("")
    RegisterFS(levelText, "header")

    -- Timer section
    timerSection = CreateFrame("Frame", nil, mainFrame)
    timerSection:SetHeight(56)
    timerSection:SetPoint("TOPLEFT", titleBar, "BOTTOMLEFT", 0, 0)
    timerSection:SetPoint("TOPRIGHT", titleBar, "BOTTOMRIGHT", 0, 0)

    timerText = timerSection:CreateFontString(nil, "OVERLAY")
    SetFontSafe(timerText, fontPath, GetFontSize("timer"), "OUTLINE")
    timerText:SetPoint("CENTER", timerSection, "CENTER", 0, 8)
    timerText:SetTextColor(GetColor("bright"))
    timerText:SetText(FmtPlaceholder(true):gsub("%-", "0"))
    RegisterFS(timerText, "timer")

    breakpointText = timerSection:CreateFontString(nil, "OVERLAY")
    SetFontSafe(breakpointText, fontPath, GetFontSize("small"), "OUTLINE")
    breakpointText:SetPoint("LEFT", timerText, "RIGHT", 4, -1)
    breakpointText:SetTextColor(GetColor("green"))
    breakpointText:SetText("")
    RegisterFS(breakpointText, "small")

    local ph = FmtPlaceholder()

    plus3Text = timerSection:CreateFontString(nil, "OVERLAY")
    SetFontSafe(plus3Text, fontPath, GetFontSize("small"), "")
    plus3Text:SetPoint("BOTTOMLEFT", timerSection, "BOTTOMLEFT", PADDING, 2)
    plus3Text:SetJustifyH("LEFT")
    plus3Text:SetTextColor(GetColor("green"))
    plus3Text:SetText("+3 " .. ph)
    RegisterFS(plus3Text, "small")

    plus2Text = timerSection:CreateFontString(nil, "OVERLAY")
    SetFontSafe(plus2Text, fontPath, GetFontSize("small"), "")
    plus2Text:SetPoint("BOTTOM", timerSection, "BOTTOM", 0, 2)
    plus2Text:SetJustifyH("CENTER")
    plus2Text:SetTextColor(GetColor("yellow"))
    plus2Text:SetText("+2 " .. ph)
    RegisterFS(plus2Text, "small")

    plus1Text = timerSection:CreateFontString(nil, "OVERLAY")
    SetFontSafe(plus1Text, fontPath, GetFontSize("small"), "")
    plus1Text:SetPoint("BOTTOMRIGHT", timerSection, "BOTTOMRIGHT", -PADDING, 2)
    plus1Text:SetJustifyH("RIGHT")
    plus1Text:SetTextColor(GetColor("dim"))
    plus1Text:SetText("+1 " .. ph)
    RegisterFS(plus1Text, "small")

    deathCounter = timerSection:CreateFontString(nil, "OVERLAY")
    SetFontSafe(deathCounter, fontPath, GetFontSize("small"), "")
    deathCounter:SetPoint("BOTTOM", timerSection, "BOTTOM", 0, 14)
    deathCounter:SetTextColor(GetColor("red"))
    deathCounter:SetText("")
    RegisterFS(deathCounter, "small")

    -- Timer bar with +3/+2 markers
    timerBar = CreateLSMBar(mainFrame, GetTimerBarHeight())
    timerBar:SetPoint("TOP", timerSection, "BOTTOM", 0, -2)
    timerBar:SetPoint("LEFT", mainFrame, "LEFT", PADDING, 0)
    timerBar:SetPoint("RIGHT", mainFrame, "RIGHT", -PADDING, 0)
    timerBar:SetStatusBarColor(GetColor("accent"))

    plus3Marker = timerBar:CreateTexture(nil, "OVERLAY")
    plus3Marker:SetSize(2, GetTimerBarHeight() + 4)
    plus3Marker:SetColorTexture(GetColor("green"))
    plus3Marker:Hide()

    plus2Marker = timerBar:CreateTexture(nil, "OVERLAY")
    plus2Marker:SetSize(2, GetTimerBarHeight() + 4)
    plus2Marker:SetColorTexture(GetColor("yellow"))
    plus2Marker:Hide()

    -- Forces bar (positioned in BuildRunLayout)
    forcesLabel = mainFrame:CreateFontString(nil, "OVERLAY")
    SetFontSafe(forcesLabel, fontPath, GetFontSize("small"), "")
    forcesLabel:SetTextColor(GetColor("dim"))
    forcesLabel:SetText((L and L["Enemy Forces"]) or "Enemy Forces")
    forcesLabel:Hide()
    RegisterFS(forcesLabel, "small")

    forcesBar = CreateFrame("StatusBar", nil, mainFrame)
    forcesBar:SetMinMaxValues(0, 100)
    forcesBar:SetValue(0)
    forcesBar:SetStatusBarTexture(FetchBarTexture(DB() and DB().forcesBar and DB().forcesBar.texture))
    forcesBar:SetStatusBarColor(GetColor("accent"))
    forcesBar:Hide()

    forcesMilestoneOverlay = CreateFrame("Frame", nil, forcesBar)
    forcesMilestoneOverlay:SetAllPoints(forcesBar)
    forcesMilestoneOverlay:SetFrameLevel(forcesBar:GetFrameLevel() + 1)

    for i = 1, FORCES_MILESTONE_POOL_SIZE do
        local line = forcesMilestoneOverlay:CreateTexture(nil, "OVERLAY")
        line:Hide()
        forcesMilestoneLines[i] = line
        local lbl = forcesMilestoneOverlay:CreateFontString(nil, "OVERLAY")
        SetFontSafe(lbl, fontPath, 7, "OUTLINE")
        lbl:Hide()
        forcesMilestoneLabels[i] = lbl
    end

    forcesBarText = forcesBar:CreateFontString(nil, "OVERLAY")
    SetFontSafe(forcesBarText, fontPath, GetFontSize("small"), "OUTLINE")
    forcesBarText:SetPoint("CENTER", forcesBar, "CENTER", 0, 0)
    forcesBarText:SetTextColor(GetColor("bright"))
    RegisterFS(forcesBarText, "small")

    -- Footer
    bestTimeText = mainFrame:CreateFontString(nil, "OVERLAY")
    SetFontSafe(bestTimeText, fontPath, GetFontSize("small"), "")
    bestTimeText:SetTextColor(GetColor("dim"))
    bestTimeText:SetJustifyH("LEFT")
    bestTimeText:Hide()
    RegisterFS(bestTimeText, "small")

    prevTimeText = mainFrame:CreateFontString(nil, "OVERLAY")
    SetFontSafe(prevTimeText, fontPath, GetFontSize("small"), "")
    prevTimeText:SetTextColor(GetColor("dim"))
    prevTimeText:SetJustifyH("RIGHT")
    prevTimeText:Hide()
    RegisterFS(prevTimeText, "small")

    mainFrame:SetScale(((db and db.frameScale) or 100) / 100)
    mainFrame:Hide()
    self._frame = mainFrame
    self._timerSection = timerSection

    self:RegisterWithEditMode()
end

function KeystoneFrame:RegisterWithEditMode()
    local LEM = LibStub and LibStub("LibEditMode", true)
    if not LEM or not LEM.AddFrame or not mainFrame then return end

    LEM:AddFrame(mainFrame, function(frame)
        local point, _, relPoint, x, y = frame:GetPoint()
        if DB() then DB().position = { point, relPoint, x, y } end
    end, { point = "TOPRIGHT", x = -300, y = -20 }, "MPC Keystone Timer")

    LEM:RegisterCallback("enter", function()
        inEditMode = true
        local db = DB()
        if mainFrame and db and db.enabled then mainFrame:Show() end
    end)
    LEM:RegisterCallback("exit", function()
        inEditMode = false
        local run = MPC.KeystoneTimer and MPC.KeystoneTimer:GetActiveRun()
        if mainFrame and not run then mainFrame:Hide() end
    end)
end

function KeystoneFrame:ApplyStyle()
    if not mainFrame then return end
    StyleBackdrop(mainFrame)

    local db = DB() or {}
    if timerBar then
        timerBar:SetStatusBarTexture(FetchBarTexture(db.timerBar and db.timerBar.texture))
        timerBar:SetHeight(GetTimerBarHeight())
    end
    if plus3Marker then
        plus3Marker:SetSize(2, GetTimerBarHeight() + 4)
        plus3Marker:SetColorTexture(GetColor("green"))
    end
    if plus2Marker then
        plus2Marker:SetSize(2, GetTimerBarHeight() + 4)
        plus2Marker:SetColorTexture(GetColor("yellow"))
    end

    if forcesBar then
        forcesBar:SetStatusBarTexture(FetchBarTexture(db.forcesBar and db.forcesBar.texture))
        forcesBar:SetHeight(GetForcesBarHeight())
        forcesBar:SetStatusBarColor(GetColor("accent"))
    end

    if headerText then headerText:SetTextColor(GetColor("accent")) end
    if levelText  then levelText:SetTextColor(GetColor("yellow")) end

    local run = MPC.KeystoneTimer and MPC.KeystoneTimer:GetActiveRun()
    if run then self:BuildRunLayout(run) end
end

function KeystoneFrame:UpdateFonts()
    local fontPath = GetFontPath()
    local sizeTimer  = GetFontSize("timer")
    local sizeHeader = GetFontSize("header")
    local sizeNormal = GetFontSize("normal")
    local sizeSmall  = GetFontSize("small")

    for _, entry in ipairs(allFontStrings) do
        local fs = entry.fs
        if fs and fs.GetFont then
            local _, _, flags = fs:GetFont()
            local size
            if     entry.sizeKey == "timer"  then size = sizeTimer
            elseif entry.sizeKey == "header" then size = sizeHeader
            elseif entry.sizeKey == "small"  then size = sizeSmall
            else size = sizeNormal end
            SetFontSafe(fs, fontPath, size, flags)
        end
    end
end

function KeystoneFrame:SetScale(pct)
    pct = math.max(60, math.min(200, pct or 100))
    local db = DB()
    if db then db.frameScale = pct end
    if mainFrame then mainFrame:SetScale(pct / 100) end
end

function KeystoneFrame:SetFrameWidth(w)
    w = math.max(150, math.min(500, w or 220))
    local db = DB()
    if db then db.frameWidth = w end
    if not mainFrame then return end
    mainFrame:SetWidth(w)
    local run = MPC.KeystoneTimer and MPC.KeystoneTimer:GetActiveRun()
    if run then self:BuildRunLayout(run) end
end

function KeystoneFrame:Show()    if mainFrame then mainFrame:Show() end end
function KeystoneFrame:Hide()    if mainFrame then mainFrame:Hide() end end
function KeystoneFrame:IsShown() return mainFrame and mainFrame:IsShown() or false end
function KeystoneFrame:Toggle()
    if not mainFrame then return end
    if mainFrame:IsShown() then mainFrame:Hide() else mainFrame:Show() end
end

local function HasLiveRun()
    local run = MPC.KeystoneTimer and MPC.KeystoneTimer:GetActiveRun()
    return run ~= nil
end

local function SavePositionFromFrame()
    if not mainFrame then return end
    local point, _, relPoint, x, y = mainFrame:GetPoint()
    if point and DB() then
        DB().position = { point, relPoint, x, y }
    end
end

function KeystoneFrame:SetLocked(locked)
    local db = DB()
    if not db then return end
    db.locked = locked and true or false
    if not mainFrame then return end

    if db.locked then
        SavePositionFromFrame()
        if not HasLiveRun() and not inEditMode then mainFrame:Hide() end
    else
        if not HasLiveRun() then self:ShowPreview() else mainFrame:Show() end
    end
end

function KeystoneFrame:IsLocked()
    local db = DB()
    if not db then return true end
    return db.locked ~= false
end

function KeystoneFrame:ShowPreview()
    local mockRun = {
        mapID        = 0,
        mapName      = "Preview Dungeon",
        level        = 15,
        timeLimit    = 30 * 60,
        plus3Time    = 30 * 60 * 0.6,
        plus2Time    = 30 * 60 * 0.8,
        startTime    = GetTime(),
        elapsed      = 12 * 60 + 34,
        trashPercent = 68.5,
        bosses       = {
            { name = "Boss One",    criteriaIndex = 1, killed = true,  killTime = 3 * 60 + 42 },
            { name = "Boss Two",    criteriaIndex = 2, killed = true,  killTime = 7 * 60 + 15 },
            { name = "Boss Three",  criteriaIndex = 3, killed = false },
            { name = "Final Boss",  criteriaIndex = 4, killed = false },
        },
    }
    self:OnRunStart(mockRun)
    self:OnTimerTick(mockRun)
    self:OnUpdate(mockRun)
end

-- Collects merged (defaults + user) milestone entries for a map, sorted ascending.
local function CollectMilestoneEntries(mapID)
    local ms = MPC.db and MPC.db.progressBar and MPC.db.progressBar.milestones
    if not ms or not ms.enabled or not mapID then return nil, nil end

    local entries, seenPct = {}, {}
    if ms.showDefaults and MPC.Data and MPC.Data.DEFAULT_MILESTONES then
        local defaults = MPC.Data.DEFAULT_MILESTONES[mapID]
        if defaults then
            for _, d in ipairs(defaults) do
                entries[#entries + 1] = d
                seenPct[d.pct] = true
            end
        end
    end
    local userEntries = ms.dungeons and ms.dungeons[mapID]
    if userEntries then
        for _, u in ipairs(userEntries) do
            if not seenPct[u.pct] then
                entries[#entries + 1] = u
                seenPct[u.pct] = true
            end
        end
    end
    if #entries == 0 then return nil, ms end
    table.sort(entries, function(a, b) return a.pct < b.pct end)
    return entries, ms
end

-- Returns r,g,b,a for the highest crossed milestone (or nil if none crossed/found).
local function GetCrossedMilestoneBarColor(completedPct, mapID)
    local entries, ms = CollectMilestoneEntries(mapID)
    if not entries then return nil end
    local fallback = ms.color or { r = 1, g = 1, b = 1, a = 0.9 }
    local crossed
    for i = 1, #entries do
        local e = entries[i]
        if e.pct and completedPct >= e.pct and e.pct < 100 then
            crossed = e
        else
            break
        end
    end
    if not crossed then return nil end
    local c = crossed.barColor or fallback
    return c.r, c.g, c.b, c.a or 0.9
end

-- Forces-bar milestone overlay. Reuses db.progressBar.milestones so both bars stay in sync.
local function RenderForcesMilestones(completedPct, mapID)
    if not forcesBar or not forcesMilestoneOverlay then return end

    for i = 1, forcesMilestoneDrawn do
        forcesMilestoneLines[i]:Hide()
        forcesMilestoneLabels[i]:Hide()
    end
    forcesMilestoneDrawn = 0

    if not forcesBar:IsShown() then return end
    local entries, ms = CollectMilestoneEntries(mapID)
    if not entries then return end

    local baseColor  = ms.color           or { r = 1, g = 1, b = 1, a = 0.8 }
    local doneColor  = ms.completionColor or { r = 0.3, g = 0.85, b = 0.4, a = 0.8 }
    local labelColor = ms.labelColor      or baseColor

    local barWidth  = forcesBar:GetWidth()
    local barHeight = forcesBar:GetHeight()
    local fontPath  = GetFontPath()

    for i = 1, math.min(#entries, FORCES_MILESTONE_POOL_SIZE) do
        local entry = entries[i]
        local pct = entry.pct
        if pct and pct > 0 and pct < 100 then
            local color = (completedPct and completedPct >= pct) and doneColor or baseColor

            local xPos = (pct / 100) * barWidth
            local line = forcesMilestoneLines[i]
            line:ClearAllPoints()
            line:SetPoint("TOPLEFT", forcesBar, "TOPLEFT", xPos - 0.5, 0)
            line:SetSize(1.5, barHeight)
            line:SetColorTexture(color.r, color.g, color.b, color.a or 0.8)
            line:Show()

            if ms.showLabels then
                local lbl = forcesMilestoneLabels[i]
                local lblSize = ms.labelFontSize or 7
                local lblFont = ms.labelFont and FetchFont(ms.labelFont) or fontPath
                SetFontSafe(lbl, lblFont, lblSize, "OUTLINE")
                lbl:ClearAllPoints()
                lbl:SetPoint("BOTTOM", line, "TOP", 0, 1)

                local hasLabel = entry.label and entry.label ~= ""
                local text
                if hasLabel and ms.showPercent then
                    text = string.format("%g%% %s", pct, entry.label)
                elseif hasLabel then
                    text = entry.label
                else
                    text = string.format("%g%%", pct)
                end
                lbl:SetText(text)
                lbl:SetTextColor(labelColor.r, labelColor.g, labelColor.b, labelColor.a or 0.9)
                lbl:Show()
            end
            forcesMilestoneDrawn = i
        end
    end
end

function KeystoneFrame:BuildRunLayout(run)
    if not mainFrame then return end

    local db = DB() or {}
    local innerW = GetFrameWidth() - PADDING * 2

    for _, row in ipairs(bossRows) do
        row:Hide()
        row:SetParent(nil)
    end
    wipe(bossRows)

    local titleH     = 22
    local timerSectH = 56
    local timerBarH  = GetTimerBarHeight()
    local forcesBarH = GetForcesBarHeight()

    local yOffset = -(titleH + timerSectH + timerBarH + 6)

    for i, boss in ipairs(run.bosses) do
        local row = CreateBossRow(mainFrame, i)
        row:SetWidth(innerW)
        row:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", PADDING, yOffset)
        row.name:SetText(AbbreviateBossName(boss.name))
        if boss.killed then
            local K = MPC.KeystoneTimer
            row.killTime:SetText(K.FormatTimeMSOnly(boss.killTime or 0))
            row.killTime:SetTextColor(GetColor("green"))
            row.check:Show()
            row.numText:Hide()
            local r, g, b = GetColor("green")
            row.numBg:SetColorTexture(r, g, b, 0.15)
            row.killed = true
        end
        bossRows[i] = row
        yOffset = yOffset - BOSS_ROW_HEIGHT - 2
    end

    yOffset = yOffset - 4
    if db.showForcesBar ~= false then
        forcesLabel:ClearAllPoints()
        forcesLabel:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", PADDING, yOffset)
        forcesLabel:Show()
        yOffset = yOffset - 12

        forcesBar:ClearAllPoints()
        forcesBar:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", PADDING, yOffset)
        forcesBar:SetWidth(innerW)
        forcesBar:SetHeight(forcesBarH)
        forcesBar:SetStatusBarTexture(FetchBarTexture(db.forcesBar and db.forcesBar.texture))
        forcesBar:Show()
        yOffset = yOffset - forcesBarH - 4
        RenderForcesMilestones(run.trashPercent or 0, run.mapID)
    else
        forcesLabel:Hide()
        forcesBar:Hide()
    end

    local saved = MPC.KeystoneTimer and MPC.KeystoneTimer:GetSavedRun(run.mapID, run.level)
    if saved and (db.showBestPrev ~= false) then
        local K = MPC.KeystoneTimer
        if saved.best then
            bestTimeText:ClearAllPoints()
            bestTimeText:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", PADDING, yOffset)
            bestTimeText:SetText(((L and L["Best:"]) or "Best:") .. " " .. K.FormatTimeMSOnly(saved.best.totalTime))
            bestTimeText:Show()
        else
            bestTimeText:Hide()
        end
        if saved.previous then
            prevTimeText:ClearAllPoints()
            prevTimeText:SetPoint("TOPRIGHT", mainFrame, "TOPRIGHT", -PADDING, yOffset)
            prevTimeText:SetText(((L and L["Prev:"]) or "Prev:") .. " " .. K.FormatTimeMSOnly(saved.previous.totalTime))
            prevTimeText:Show()
        else
            prevTimeText:Hide()
        end
        yOffset = yOffset - 14
    else
        bestTimeText:Hide()
        prevTimeText:Hide()
    end

    yOffset = yOffset - 4
    mainFrame:SetHeight(math.abs(yOffset))

    if run.timeLimit and run.timeLimit > 0 and (db.showBreakpointMarkers ~= false) then
        local tbw = timerBar:GetWidth()
        if run.plus3Time and run.plus3Time > 0 then
            plus3Marker:ClearAllPoints()
            plus3Marker:SetPoint("LEFT", timerBar, "LEFT", (run.plus3Time / run.timeLimit) * tbw - 1, 0)
            plus3Marker:Show()
            plus3Text:SetText("+3 " .. FmtTime(run.plus3Time))
        end
        if run.plus2Time and run.plus2Time > 0 then
            plus2Marker:ClearAllPoints()
            plus2Marker:SetPoint("LEFT", timerBar, "LEFT", (run.plus2Time / run.timeLimit) * tbw - 1, 0)
            plus2Marker:Show()
            plus2Text:SetText("+2 " .. FmtTime(run.plus2Time))
        end
        plus1Text:SetText("+1 " .. FmtTime(run.timeLimit))
    else
        plus3Marker:Hide()
        plus2Marker:Hide()
    end

    deathCounter:SetShown(db.showDeathCounter ~= false)
end

local function UpdateBossDeltas(run)
    local saved = MPC.KeystoneTimer and MPC.KeystoneTimer:GetSavedRun(run.mapID, run.level)
    if not saved then return end
    local ref = saved.best or saved.previous
    if not ref or not ref.bossTimes then return end

    for i, row in ipairs(bossRows) do
        if row.killed and run.bosses[i] and run.bosses[i].killTime and ref.bossTimes[i] then
            local diff = run.bosses[i].killTime - ref.bossTimes[i]
            if diff < 0 then
                row.delta:SetText(string.format("-%.0fs", math.abs(diff)))
                row.delta:SetTextColor(GetColor("green"))
            elseif diff > 0 then
                row.delta:SetText(string.format("+%.0fs", diff))
                row.delta:SetTextColor(GetColor("red"))
            else
                row.delta:SetText("+-0s")
                row.delta:SetTextColor(GetColor("dim"))
            end
        end
    end
end

function KeystoneFrame:OnRunStart(run)
    if not mainFrame then return end

    headerText:SetText(run.mapName or "Mythic+")
    levelText:SetText("+" .. (run.level or 0))

    local db = DB() or {}
    if db.countDown and run.timeLimit > 0 then
        timerText:SetText(FmtTime(run.timeLimit, true))
    else
        timerText:SetText(FmtPlaceholder(true):gsub("%-", "0"))
    end
    timerText:SetTextColor(GetColor("bright"))
    if breakpointText then breakpointText:SetText(""); breakpointText:Hide() end
    deathCounter:SetText("")
    plus1Text:SetText("+1 " .. FmtPlaceholder())
    plus1Text:SetTextColor(GetColor("dim"))
    timerBar:SetValue(0)
    timerBar:SetStatusBarColor(GetColor("accent"))

    self:BuildRunLayout(run)
    mainFrame:Show()
end

function KeystoneFrame:OnRunEnd(run)
    if not mainFrame then return end
    local db = DB() or {}
    local K = MPC.KeystoneTimer

    if db.countDown and run.timeLimit > 0 then
        local remaining = run.timeLimit - run.elapsed
        if remaining >= 0 then
            timerText:SetText(FmtTime(remaining, true))
        else
            timerText:SetText("-" .. FmtTime(math.abs(remaining), true))
        end
    else
        timerText:SetText(FmtTime(run.elapsed, true))
    end

    if run.completed then
        if run.timeLimit > 0 and run.elapsed <= (run.plus3Time or 0) then
            timerText:SetTextColor(GetColor("green"))
        elseif run.timeLimit > 0 and run.elapsed <= (run.plus2Time or 0) then
            timerText:SetTextColor(GetColor("yellow"))
        elseif run.timeLimit > 0 and run.elapsed <= run.timeLimit then
            timerText:SetTextColor(GetColor("bright"))
        else
            timerText:SetTextColor(GetColor("red"))
        end
        timerBar:SetValue(100)
    else
        timerText:SetTextColor(GetColor("red"))
    end

    if breakpointText then breakpointText:SetText(""); breakpointText:Hide() end
end

function KeystoneFrame:OnRunReset()
    if not mainFrame then return end
    mainFrame:Hide()
    for _, row in ipairs(bossRows) do row:Hide() end
    wipe(bossRows)
end

function KeystoneFrame:OnTimerTick(run)
    if not mainFrame or (not mainFrame:IsShown() and not inEditMode) then return end
    local db = DB() or {}
    local rawElapsed = run.elapsed or 0

    -- Pull deaths once so we can both display the counter and (optionally) fold the penalty
    -- into pace calculations.
    local deaths, timeLost = 0, 0
    if C_ChallengeMode and C_ChallengeMode.GetDeathCount then
        deaths, timeLost = C_ChallengeMode.GetDeathCount()
    end
    deaths   = deaths   or 0
    timeLost = timeLost or 0

    -- IMPORTANT: Blizzard's GetWorldElapsedTime already advances by the death penalty
    -- whenever someone dies (the in-game timer visibly jumps). So `rawElapsed` is
    -- already the *effective* time with deaths counted -- adding timeLost on top would
    -- double-count.
    --
    -- Toggle semantics:
    --   includeDeathsInTimer == true  (default): use rawElapsed as-is, matches the
    --                                            in-game tracker exactly.
    --   includeDeathsInTimer == false:           subtract timeLost so the user can see
    --                                            wall-clock pace ignoring deaths.
    local elapsed = rawElapsed
    if db.includeDeathsInTimer == false then
        elapsed = rawElapsed - timeLost
        if elapsed < 0 then elapsed = 0 end
    end

    if db.countDown and run.timeLimit and run.timeLimit > 0 then
        local remaining = run.timeLimit - elapsed
        if remaining >= 0 then
            timerText:SetText(FmtTime(remaining, true))
        else
            timerText:SetText("-" .. FmtTime(math.abs(remaining), true))
        end
    else
        timerText:SetText(FmtTime(elapsed, true))
    end

    -- Breakpoint countdown: small "(M:SS)" beside the main timer showing time to next +N cutoff.
    local showBP = breakpointText and (db.showBreakpointCountdown ~= false)
    if showBP and run.timeLimit and run.timeLimit > 0 then
        local target, colorKey
        if elapsed < (run.plus3Time or 0) then
            target, colorKey = run.plus3Time, "green"
        elseif elapsed < (run.plus2Time or 0) then
            target, colorKey = run.plus2Time, "yellow"
        elseif elapsed < run.timeLimit then
            target, colorKey = run.timeLimit, "red"
        end
        if target then
            breakpointText:SetText(string.format("(%s)", FmtTime(target - elapsed)))
            breakpointText:SetTextColor(GetColor(colorKey))
            breakpointText:Show()
        else
            breakpointText:SetText("")
            breakpointText:Hide()
        end
    elseif breakpointText then
        breakpointText:SetText("")
        breakpointText:Hide()
    end

    if run.timeLimit and run.timeLimit > 0 then
        timerBar:SetValue(math.min(elapsed / run.timeLimit, 1) * 100)

        local remaining3 = (run.plus3Time or 0) - elapsed
        local remaining2 = (run.plus2Time or 0) - elapsed
        local remainingDeplete = run.timeLimit - elapsed
        local ph = FmtPlaceholder()

        if elapsed > run.timeLimit then
            timerText:SetTextColor(GetColor("red"))
            timerBar:SetStatusBarColor(GetColor("red"))
            plus3Text:SetText("+3 " .. ph); plus3Text:SetTextColor(GetColor("dim"))
            plus2Text:SetText("+2 " .. ph); plus2Text:SetTextColor(GetColor("dim"))
            plus1Text:SetText("+1 " .. ph); plus1Text:SetTextColor(GetColor("dim"))
        elseif elapsed > (run.plus2Time or 0) then
            timerText:SetTextColor(GetColor("bright"))
            local r, g, b = GetColor("dim"); timerBar:SetStatusBarColor(r, g, b, 0.9)
            plus3Text:SetText("+3 " .. ph); plus3Text:SetTextColor(GetColor("dim"))
            plus2Text:SetText("+2 " .. ph); plus2Text:SetTextColor(GetColor("dim"))
            plus1Text:SetText("+1 " .. FmtTime(remainingDeplete)); plus1Text:SetTextColor(GetColor("red"))
        elseif elapsed > (run.plus3Time or 0) then
            timerText:SetTextColor(GetColor("yellow"))
            timerBar:SetStatusBarColor(GetColor("yellow"))
            plus3Text:SetText("+3 " .. ph); plus3Text:SetTextColor(GetColor("dim"))
            plus2Text:SetText("+2 " .. FmtTime(remaining2)); plus2Text:SetTextColor(GetColor("yellow"))
            plus1Text:SetText("+1 " .. FmtTime(remainingDeplete)); plus1Text:SetTextColor(GetColor("red"))
        else
            timerText:SetTextColor(GetColor("green"))
            timerBar:SetStatusBarColor(GetColor("green"))
            plus3Text:SetText("+3 " .. FmtTime(remaining3)); plus3Text:SetTextColor(GetColor("green"))
            plus2Text:SetText("+2 " .. FmtTime(remaining2)); plus2Text:SetTextColor(GetColor("yellow"))
            plus1Text:SetText("+1 " .. FmtTime(remainingDeplete)); plus1Text:SetTextColor(GetColor("dim"))
        end
    end

    if forcesBar and forcesBar:IsShown() then
        local rawPct = run.trashPercent or 0
        local pct = math.min(rawPct, 100)
        forcesBar:SetValue(pct)

        local fb = db.forcesBar or {}
        if rawPct >= 100 then
            local cc = fb.completeColor or { r = 0.30, g = 0.85, b = 0.40, a = 1 }
            forcesBar:SetStatusBarColor(cc.r, cc.g, cc.b, cc.a or 1)
        elseif fb.colorByMilestone then
            local r, g, b, a = GetCrossedMilestoneBarColor(rawPct, run.mapID)
            if r then
                forcesBar:SetStatusBarColor(r, g, b, a)
            else
                forcesBar:SetStatusBarColor(GetColor("accent"))
            end
        else
            forcesBar:SetStatusBarColor(GetColor("accent"))
        end

        if forcesBarText then
            forcesBarText:SetText(string.format("%.1f%%", rawPct))
        end
        RenderForcesMilestones(rawPct, run.mapID)
    end

    if db.showDeathCounter ~= false then
        local K = MPC.KeystoneTimer
        if deaths > 0 then
            deathCounter:SetText(((L and L["Deaths:"]) or "Deaths:") .. " " .. deaths
                .. "  (-" .. K.FormatTimeMSOnly(timeLost) .. ")")
        else
            deathCounter:SetText("")
        end
    end
end

function KeystoneFrame:OnUpdate(run)
    if not mainFrame or (not mainFrame:IsShown() and not inEditMode) then return end

    for i, boss in ipairs(run.bosses) do
        local row = bossRows[i]
        if row and boss.killed and not row.killed then
            local K = MPC.KeystoneTimer
            row.killed = true
            row.killTime:SetText(K.FormatTimeMSOnly(boss.killTime or 0))
            row.killTime:SetTextColor(GetColor("green"))
            row.check:Show()
            row.numText:Hide()
            local r, g, b = GetColor("green")
            row.numBg:SetColorTexture(r, g, b, 0.15)
        end
    end

    if forcesBar and forcesBar:IsShown() then
        local pct = math.min(run.trashPercent or 0, 100)
        forcesBar:SetValue(pct)
        if (run.trashPercent or 0) >= 100 then
            forcesBar:SetStatusBarColor(GetColor("green"))
        else
            forcesBar:SetStatusBarColor(GetColor("accent"))
        end
        if forcesBarText then
            forcesBarText:SetText(string.format("%.1f%%", run.trashPercent or 0))
        end
        RenderForcesMilestones(run.trashPercent or 0, run.mapID)
    end

    UpdateBossDeltas(run)
end
