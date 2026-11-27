local addonName, DF = ...
































local pairs, ipairs, type, select, tonumber, tostring, next = pairs, ipairs, type, select, tonumber, tostring, next
local format = string.format
local floor, max = math.floor, math.max
local tconcat = table.concat

local PH = {}
DF.PetHappiness = PH



PH.ATLAS = { [1] = "UI-PetMad", [2] = "UI-PetNeutral", [3] = "UI-PetHappiness" }
PH.FILE = "Interface\\PetPaperDollFrame\\UI-PetHappiness"
PH.COORDS = {
    [3] = { 0, 0.1875, 0, 0.359375 },
    [2] = { 0.1875, 0.375, 0, 0.359375 },
    [1] = { 0.375, 0.5625, 0, 0.359375 },
}

PH.TITLE_COLORS = {
    [3] = { 0.35, 0.85, 0.35 },
    [2] = { 1, 0.75, 0.2 },
    [1] = { 0.95, 0.3, 0.3 },
}



PH.MOCK = { mood = 1, damage = 75, rate = -1, loyaltyLevel = 6, diet = { "Meat", "Fish" },
            trainingPoints = 120, xp = 1200, nextXP = 4800 }

local function IsSecret(v)
    return issecretvalue ~= nil and issecretvalue(v) and true or false
end




function PH:IsSupported()
    return (DF.IS_FOREVER and C_PetInfo and C_PetInfo.GetPetHappiness) and true or false
end

function PH:IsHunter()
    if PH.isHunter == nil then
        local class = UnitClass and select(2, UnitClass("player"))
        if class == nil then return false end
        PH.isHunter = (class == "HUNTER")
    end
    return PH.isHunter
end


function PH:HasHunterPet()
    if not PH:IsSupported() then return false end
    if HasPetUI then
        local hasUI, isHunterPet = HasPetUI()
        if IsSecret(hasUI) or IsSecret(isHunterPet) or not (hasUI and isHunterPet) then return false end
    end
    return true
end


function PH:Read()
    if not PH:HasHunterPet() then return nil end
    local mood, damage, rate = C_PetInfo.GetPetHappiness()
    if IsSecret(mood) or type(mood) ~= "number" then return nil end
    if mood < 1 or mood > 3 then return nil end
    if IsSecret(damage) or type(damage) ~= "number" then damage = nil end
    if IsSecret(rate) or type(rate) ~= "number" then rate = nil end
    return mood, damage, rate
end




function PH:SetArt(tex, mood)
    if not (tex and PH.COORDS[mood]) then return false end
    local atlas = PH.ATLAS[mood]
    local info = C_Texture and C_Texture.GetAtlasInfo
    if atlas and info and tex.SetAtlas and info(atlas) then
        tex:SetTexCoord(0, 1, 0, 1)
        tex:SetAtlas(atlas)
        return true
    end
    local c = PH.COORDS[mood]
    tex:SetTexture(PH.FILE)
    tex:SetTexCoord(c[1], c[2], c[3], c[4])
    return true
end







local function G(name, fallback)
    local v = _G[name]
    if type(v) == "string" and v ~= "" then return v end
    return DF.L[fallback]
end



local function Fmt(template, ...)
    if template:find("%", 1, true) then
        local ok, s = pcall(format, template, ...)
        if ok then return s end
    end
    local parts = { template }
    for i = 1, select("#", ...) do parts[#parts + 1] = tostring((select(i, ...))) end
    return tconcat(parts, " ")
end

local function Plain(v)
    if v == nil or IsSecret(v) then return nil end
    return v
end






function PH:Loyalty(mock)
    if mock then return format(DF.L["Loyalty Level %d"], PH.MOCK.loyaltyLevel) end
    if not (PH:HasHunterPet() and C_PetInfo.GetPetLoyalty) then return nil end
    local s = Plain(C_PetInfo.GetPetLoyalty())
    if type(s) == "string" and s ~= "" then return s end
    return nil
end


function PH:Diet(mock)
    if mock then return { DF.L["Meat"], DF.L["Fish"] } end
    if not (PH:HasHunterPet() and C_PetInfo.GetPetFoodTypes) then return nil end
    local foods = Plain(C_PetInfo.GetPetFoodTypes())
    if type(foods) == "table" and next(foods) then return foods end
    return nil
end


function PH.DietText(foods)
    if type(foods) ~= "table" then return nil end
    local delim = _G.PET_FOOD_DELIMIT
    if type(delim) ~= "string" or delim == "" then delim = ", " end
    local out
    for i = 1, #foods do
        local f = foods[i]
        if type(f) == "string" and not IsSecret(f) then out = out and (out .. delim .. f) or f end
    end
    return out
end


function PH:TrainingPoints(mock)
    if mock then return PH.MOCK.trainingPoints end
    if not (PH:HasHunterPet() and C_PetInfo.GetPetTrainingPoints) then return nil end
    local total, used = C_PetInfo.GetPetTrainingPoints()
    total, used = tonumber(Plain(total)), tonumber(Plain(used)) or 0
    if not total then return nil end
    return total - used
end



function PH:Experience(mock)
    if mock then return PH.MOCK.xp, PH.MOCK.nextXP end
    if not (PH:HasHunterPet() and GetPetExperience) then return nil end
    local cur, nxt = GetPetExperience()
    cur, nxt = tonumber(Plain(cur)), tonumber(Plain(nxt))
    if cur and nxt and nxt > 0 then return cur, nxt end
    return nil
end


function PH.MoodText(mood)
    if not PH.COLOR_KEYS[mood] then return nil end
    return G("PET_HAPPINESS" .. mood, PH.MOOD_FALLBACK[mood])
end


function PH:TooltipData(mock)
    local d = {}
    if mock then
        local m = PH.MOCK
        d.mood, d.damage, d.rate = m.mood, m.damage, m.rate
    else
        d.mood, d.damage, d.rate = PH:Read()
        if not d.mood then return nil end
    end
    d.loyalty = PH:Loyalty(mock)
    d.diet = PH:Diet(mock)
    d.trainingPoints = PH:TrainingPoints(mock)
    d.xp, d.nextXP = PH:Experience(mock)
    return d
end


function PH:TooltipLines(mock)
    local d = PH:TooltipData(mock)
    if not d then return {} end
    local lines = {}
    local function add(text, r, g, b)
        lines[#lines + 1] = { text = text, r = r or 1, g = g or 1, b = b or 1 }
    end
    local c = PH.TITLE_COLORS[d.mood]
    add(PH.MoodText(d.mood), c[1], c[2], c[3])
    if d.damage then
        add(Fmt(G("PET_DAMAGE_PERCENTAGE", "Pet is doing %d%% damage"), d.damage))
    end
    if d.rate and d.rate < 0 then
        add(G("LOSING_LOYALTY", "Losing loyalty"), 0.95, 0.3, 0.3)
    elseif d.rate and d.rate > 0 then
        add(G("GAINING_LOYALTY", "Gaining loyalty"))
    end
    if d.loyalty then add(d.loyalty) end
    local diet = PH.DietText(d.diet)
    if diet then add(Fmt(G("PET_DIET_TEMPLATE", "Diet: %s"), diet)) end
    if d.trainingPoints then
        add(Fmt(G("TRAINING_POINTS", "Training Points: %d"), d.trainingPoints))
    end
    if d.xp then


        add(format(DF.L["XP: %s / %s"], PH.Number(d.xp), PH.Number(d.nextXP)))
    end
    return lines
end


PH.MOOD_FALLBACK = { [1] = "Unhappy", [2] = "Content", [3] = "Happy" }


function PH.Number(n)
    if BreakUpLargeNumbers then return BreakUpLargeNumbers(n) end
    return tostring(n)
end

function PH:ShowTooltip(owner, mock)
    if not (owner and GameTooltip) then return end
    local lines = PH:TooltipLines(mock)
    if #lines == 0 then return end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:ClearLines()
    for _, l in ipairs(lines) do GameTooltip:AddLine(l.text, l.r, l.g, l.b) end
    GameTooltip:Show()
end

function PH:HideTooltip()
    if GameTooltip then GameTooltip:Hide() end
end








PH.consumers = {}



PH.dataConsumers = {}
PH.EVENTS = { "UNIT_HAPPINESS", "UNIT_PET", "PLAYER_ENTERING_WORLD" }

PH.DATA_EVENTS = { "UNIT_PET_EXPERIENCE", "UNIT_PET_TRAINING_POINTS" }

local function Sign(rate)
    if not rate then return 0 end
    return (rate > 0 and 1) or (rate < 0 and -1) or 0
end

function PH:StateKey()
    local mood, damage, rate = PH:Read()
    if not mood then return "none" end
    return mood .. ":" .. tostring(damage) .. ":" .. Sign(rate)
end

function PH:Notify(force)
    local key = PH:StateKey()
    if not force and key == PH.lastKey then return end
    PH.lastKey = key
    for _, fn in pairs(PH.consumers) do fn() end
end

function PH:NotifyData()
    for _, fn in pairs(PH.dataConsumers) do fn() end
end

function PH:Wanted()
    return PH:IsSupported() and PH:IsHunter() and (next(PH.consumers) ~= nil or next(PH.dataConsumers) ~= nil)
end


local function SetDataEvents(f, on)
    if on then



        if f.RegisterUnitEvent then
            pcall(f.RegisterUnitEvent, f, "UNIT_PET_EXPERIENCE", "player")
        else
            pcall(f.RegisterEvent, f, "UNIT_PET_EXPERIENCE")
        end
        pcall(f.RegisterEvent, f, "UNIT_PET_TRAINING_POINTS")
    elseif f.UnregisterEvent then
        for _, ev in ipairs(PH.DATA_EVENTS) do pcall(f.UnregisterEvent, f, ev) end
    end
end

function PH:UpdateRegistration()
    local want = PH:Wanted()
    local f = PH.driver
    if not want then
        if f and PH.registered then
            f:UnregisterAllEvents()
            PH.registered = false
            PH.dataRegistered = false
            PH.lastKey = nil
            DF:Debug("PET", "Pet Happiness: events off")
        end
        return
    end
    if not PH.registered then
        if not f then
            if not CreateFrame then return end
            f = CreateFrame("Frame")
            f:SetScript("OnEvent", function(_, event) PH:OnEvent(event) end)
            PH.driver = f
        end

        if f.RegisterUnitEvent then
            pcall(f.RegisterUnitEvent, f, "UNIT_HAPPINESS", "pet")
            pcall(f.RegisterUnitEvent, f, "UNIT_PET", "player")
        else
            pcall(f.RegisterEvent, f, "UNIT_HAPPINESS")
            pcall(f.RegisterEvent, f, "UNIT_PET")
        end
        pcall(f.RegisterEvent, f, "PLAYER_ENTERING_WORLD")
        PH.registered = true
        PH.dataRegistered = false
        DF:Debug("PET", "Pet Happiness: events on")
    end
    local wantData = next(PH.dataConsumers) ~= nil
    if wantData ~= PH.dataRegistered then
        SetDataEvents(f, wantData)
        PH.dataRegistered = wantData
        DF:Debug("PET", "Pet Happiness: XP / training point events %s", wantData and "on" or "off")
    end
end

function PH:OnEvent(event)
    if event == "PLAYER_ENTERING_WORLD" then

        if C_Timer and C_Timer.After then
            C_Timer.After(0.5, function() PH:Notify(true); PH:NotifyData() end)
        else
            PH:Notify(true)
            PH:NotifyData()
        end
    elseif event == "UNIT_PET" then
        PH:Notify(true)
        PH:NotifyData()
    elseif event == "UNIT_HAPPINESS" then
        PH:Notify(false)

        PH:NotifyData()
    else
        PH:NotifyData()
    end
end




function PH:SetConsumer(key, on, fn, data)
    local list = data and PH.dataConsumers or PH.consumers
    if on and type(fn) == "function" then
        list[key] = fn
    else
        list[key] = nil
    end
    PH:UpdateRegistration()
end







PH.tokenFrames = {}
local TOKEN_KEY = "td_tokens"

local function TokensChanged()
    for f in pairs(PH.tokenFrames) do
        if f.IsVisible and f:IsVisible() and DF.UpdateTextDesigner then DF:UpdateTextDesigner(f, "pet") end
    end
end

function PH:WatchTokens(frame, on)
    if not frame then return end
    on = (on and DF.IS_FOREVER) and true or nil
    if PH.tokenFrames[frame] == on and not (on and not PH.registered) then return end
    PH.tokenFrames[frame] = on
    PH:SetConsumer(TOKEN_KEY, next(PH.tokenFrames) ~= nil, TokensChanged, true)
end






PH.OUTSIDE = {
    OUTSIDE_RIGHT = { "LEFT", "RIGHT" },
    OUTSIDE_LEFT = { "RIGHT", "LEFT" },
    OUTSIDE_TOP = { "BOTTOM", "TOP" },
    OUTSIDE_BOTTOM = { "TOP", "BOTTOM" },
}
PH.INSIDE = { TOPLEFT = true, TOP = true, TOPRIGHT = true, LEFT = true, CENTER = true, RIGHT = true,
              BOTTOMLEFT = true, BOTTOM = true, BOTTOMRIGHT = true }

function PH:Place(icon, rel, anchor, x, y)
    x, y = tonumber(x) or 0, tonumber(y) or 0
    local out = PH.OUTSIDE[anchor]
    if out then
        icon:SetPoint(out[1], rel, out[2], x, y)
    else
        local point = PH.INSIDE[anchor] and anchor or "RIGHT"
        icon:SetPoint(point, rel, point, x, y)
    end
end



function PH.SetMouse(icon, on)
    on = on and true or false
    if icon.dfMouseOn == on then return end
    if InCombatLockdown and InCombatLockdown() then return end
    icon.dfMouseOn = on
    if icon.EnableMouseMotion then
        icon:EnableMouseMotion(on)
    elseif icon.SetMouseMotionEnabled then
        icon:SetMouseMotionEnabled(on)
    end
    if icon.SetMouseClickEnabled then icon:SetMouseClickEnabled(false) end
end












PH.TREND_MODES = { "LOSING", "BOTH", "OFF" }
PH.TREND_DEFAULT = "LOSING"
PH.BADGE_SCALE = 0.45
PH.BADGE_ART = {
    [-1] = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\expand_more.png",
    [1] = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\expand_less.png",
}
PH.BADGE_FALLBACK = { [-1] = "Interface\\Buttons\\Arrow-Down-Up", [1] = "Interface\\Buttons\\Arrow-Up-Up" }


function PH.TrendOptions()
    local L = DF.L
    return { LOSING = L["Losing Only"], BOTH = L["Both"], OFF = L["Off"], _order = { "LOSING", "BOTH", "OFF" } }
end



function PH.TrendArrow(rate, mode)
    if mode == "OFF" or type(rate) ~= "number" then return nil end
    if rate < 0 then return -1 end
    if rate > 0 and mode == "BOTH" then return 1 end
    return nil
end




function PH.Resolve(mood, rate, hideHappy, mode, preview)
    if not mood then return nil, nil end
    if hideHappy and mood == 3 and not preview then return nil, nil end
    return mood, PH.TrendArrow(rate, mode)
end

local function SetBadgeFile(tex, dir)
    local ok = tex:SetTexture(PH.BADGE_ART[dir])
    if ok == false then ok = tex:SetTexture(PH.BADGE_FALLBACK[dir]) end
    return ok ~= false
end

function PH.NewBadge(icon)
    if icon.dfTrend then return icon.dfTrend end
    local shadow = icon:CreateTexture(nil, "OVERLAY", nil, 6)
    local b = icon:CreateTexture(nil, "OVERLAY", nil, 7)
    b.shadow = shadow
    shadow:Hide()
    b:Hide()
    icon.dfTrend = b
    return b
end



function PH.LayoutBadge(b, icon, size)
    size = tonumber(size) or 16
    if b.dfSize == size then return end
    b.dfSize = size
    local s = max(6, floor(size * PH.BADGE_SCALE + 0.5))
    local inset = floor(s / 4 + 0.5)
    b:SetSize(s, s)
    b:ClearAllPoints()
    b:SetPoint("CENTER", icon, "BOTTOMRIGHT", -inset, inset)
    b.shadow:SetSize(s, s)
    b.shadow:ClearAllPoints()
    b.shadow:SetPoint("CENTER", b, "CENTER", 1, -1)
end


function PH.PaintBadge(icon, dir, size)
    local b = icon.dfTrend
    if not dir then
        if b then
            b.dfDir = nil
            b:Hide()
            b.shadow:Hide()
        end
        return
    end
    b = b or PH.NewBadge(icon)
    PH.LayoutBadge(b, icon, size)
    if b.dfDir ~= dir then
        if not (SetBadgeFile(b, dir) and SetBadgeFile(b.shadow, dir)) then
            b.dfDir = nil
            b:Hide()
            b.shadow:Hide()
            return
        end
        local c = PH.TITLE_COLORS[dir < 0 and 1 or 3]
        b:SetVertexColor(c[1], c[2], c[3], 1)
        b.shadow:SetVertexColor(0, 0, 0, 0.9)
        b.dfDir = dir
    end
    b.shadow:Show()
    b:Show()
end















PH.COLOR_KEYS = { [1] = "unhappy", [2] = "content", [3] = "happy" }
PH.COLOR_DEFAULTS = {
    happy   = { r = 0.35, g = 0.85, b = 0.35 },
    content = { r = 1,    g = 0.75, b = 0.2 },
    unhappy = { r = 0.95, g = 0.3,  b = 0.3 },
}

PH.COLOR_ORDER = { "happy", "content", "unhappy" }

if DF.IS_FOREVER and DF.RegisterProfileRootTable then
    DF:RegisterProfileRootTable("petHappinessColors", {
        defaults = PH.COLOR_DEFAULTS,
        exportCategory = "colors",
    })
end


function PH.Color(mood)
    local key = PH.COLOR_KEYS[mood]
    if not key then return nil end
    local t = DF.db and DF.db.petHappinessColors
    local c = type(t) == "table" and t[key]
    if type(c) ~= "table" or type(c.r) ~= "number" or type(c.g) ~= "number" or type(c.b) ~= "number" then
        c = PH.COLOR_DEFAULTS[key]
    end
    return c
end



function PH.Tint(mood, onlyUnhappy)
    if not PH.COLOR_KEYS[mood] then return nil end
    if mood == 3 and onlyUnhappy ~= false then return nil end
    return PH.Color(mood)
end


PH.tinted = setmetatable({}, { __mode = "k" })


function PH.HasTints(frame)
    return frame.dfHappinessHealth ~= nil or frame.dfHappinessBorder ~= nil or frame.dfHappinessName ~= nil
end









function PH.SetTints(frame, side, health, border, name)
    if not (health or border or name or PH.HasTints(frame)) then return end
    PH.tinted[frame] = true
    frame.dfHappinessSide = side
    if frame.dfHappinessHealth ~= health then
        frame.dfHappinessHealth = health
        side.health(frame)
    end
    if frame.dfHappinessBorder ~= border then
        frame.dfHappinessBorder = border
        side.border(frame, border)
    end
    if frame.dfHappinessName ~= name then
        frame.dfHappinessName = name
        side.name(frame, name)
    end
end




function PH.PaintBorder(border, c, base)
    if not (border and border.SetColor and c) then return end
    local a = type(base) == "table" and tonumber(base.a or base[4]) or 1
    border:SetColor(c.r, c.g, c.b, a)
end


function PH.WantsTints(border, name, healthMode)
    return (border or name or healthMode == "HAPPINESS") and true or false
end





function PH:ColorsChanged()
    for frame in pairs(PH.tinted) do
        local side = frame.dfHappinessSide
        if side and PH.HasTints(frame) then
            if frame.dfHappinessHealth ~= nil then frame.dfHappinessHealth = false end
            if frame.dfHappinessBorder ~= nil then frame.dfHappinessBorder = false end
            if frame.dfHappinessName ~= nil then frame.dfHappinessName = false end
            side.refresh(frame)
        end
    end
end












local GROUP_KEY = "group_pet"


function PH.IsOwnPetFrame(frame)
    local unit = frame and frame.unit
    if type(unit) ~= "string" then return false end
    if frame.dfIsTestFrame then
        return unit == "pet" or (frame.isRaidFrame and unit == "raidpet1") or false
    end
    if unit == "pet" then return true end
    if not unit:find("^raidpet%d+$") then return false end
    local same = DF.UnitIsUnit and DF.UnitIsUnit(unit, "pet")
    if same == nil and not DF.UnitIsUnit and UnitIsUnit then
        same = UnitIsUnit(unit, "pet")
        if IsSecret(same) then same = nil end
    end
    return same == true
end

local function GroupIconOnEnter(self)
    local frame = self.dfPetFrame
    local db = frame and DF:GetFrameDB(frame)
    if not db or db.petHappinessIconTooltip == false then return end
    PH:ShowTooltip(self, frame.dfIsTestFrame and true or false)
end

local function GroupIconOnLeave()
    PH:HideTooltip()
end

function PH.NewGroupIcon(frame)
    local icon = CreateFrame("Frame", nil, frame)
    icon.dfPetFrame = frame
    icon.tex = icon:CreateTexture(nil, "OVERLAY")
    icon.tex:SetAllPoints()
    icon:SetScript("OnEnter", GroupIconOnEnter)
    icon:SetScript("OnLeave", GroupIconOnLeave)
    icon:Hide()
    frame.dfHappinessIcon = icon
    return icon
end


function PH.PaintGroupIcon(icon, mood)
    if not mood then
        icon.dfMood = nil
        icon:Hide()
        return
    end
    if icon.dfMood ~= mood then
        if not PH:SetArt(icon.tex, mood) then icon.dfMood = nil; icon:Hide(); return end
        icon.dfMood = mood
    end
    icon:Show()
end

function PH.LayoutGroupIcon(icon, frame, db)
    local size = tonumber(db.petHappinessIconSize) or 14
    icon:SetSize(size, size)

    if frame.GetFrameLevel and icon.SetFrameLevel then
        icon:SetFrameLevel((frame:GetFrameLevel() or 0) + 16)
    end
    icon:ClearAllPoints()
    PH:Place(icon, frame, db.petHappinessIconAnchor or "OUTSIDE_RIGHT", db.petHappinessIconX, db.petHappinessIconY)
    PH.SetMouse(icon, db.petHappinessIconTooltip ~= false)
end







local WHITE = { r = 1, g = 1, b = 1 }

local function GroupOwnerUnit(unit)
    local owner = unit:gsub("pet", "")
    if owner == "" then owner = "player" end
    return owner
end

local GROUP_SIDE = {}

function GROUP_SIDE.health(frame)
    if not (DF.ApplyPetHealthColor and frame.healthBar and type(frame.unit) == "string") then return end
    local db = DF:GetFrameDB(frame)
    if not db then return end
    if frame.dfIsTestFrame then

        local pct = frame.healthBar.GetValue and frame.healthBar:GetValue()
        local data = frame.ownerFrame and DF.GetTestDataForFrame and DF:GetTestDataForFrame(frame.ownerFrame)
        DF:ApplyPetHealthColor(frame, db, nil, frame.unit,
            { pct = type(pct) == "number" and pct or 1, class = data and data.class })
    else
        DF:ApplyPetHealthColor(frame, db, GroupOwnerUnit(frame.unit), frame.unit)
    end
end

function GROUP_SIDE.border(frame, c)
    if not frame.border then return end
    local db = DF:GetFrameDB(frame)
    if c then
        PH.PaintBorder(frame.border, c, db and db.petBorderColor)
    elseif db and DF.Border then
        DF.Border:Apply(frame.border, DF.Border:BuildSpec(db, "pet"))
    end
end

function GROUP_SIDE.name(frame, c)
    local fs = frame.nameText
    if not fs then return end
    if not c then
        local db = DF:GetFrameDB(frame)
        c = (db and type(db.petNameColor) == "table" and db.petNameColor) or WHITE
    end
    fs:SetTextColor(c.r, c.g, c.b)
end

function GROUP_SIDE.refresh(frame)
    PH:UpdateGroupFrame(frame)
end

PH.GROUP_SIDE = GROUP_SIDE


function PH.GroupTints(frame, db, mood)
    local tint = db and PH.Tint(mood, db.petHappinessColorOnlyUnhappy)
    local health = (tint and db.petHealthColorMode == "HAPPINESS") and tint or nil
    local border = (tint and db.petHappinessColorBorder) and tint or nil
    local name = (tint and db.petHappinessColorName) and tint or nil
    PH.SetTints(frame, GROUP_SIDE, health, border, name)
end



function PH:UpdateGroupFrame(frame)
    if not (DF.IS_FOREVER and frame) then return end
    local db = DF:GetFrameDB(frame)
    local test = frame.dfIsTestFrame
    local icon = frame.dfHappinessIcon
    if not test then
        PH:WatchGroup()
        PH:WatchFrameFade()
    end
    local own = db and PH.IsOwnPetFrame(frame)
    local showIcon = own and db.petHappinessIconEnabled
    local tints = own and PH.WantsTints(db.petHappinessColorBorder, db.petHappinessColorName, db.petHealthColorMode)
    local mood, rate
    if showIcon or tints then
        if test then
            local data = frame.ownerFrame and DF.GetTestDataForFrame and DF:GetTestDataForFrame(frame.ownerFrame)
            mood = (data and data.petHappiness) or PH.MOCK.mood
            rate = (data and data.petLoyaltyRate) or PH.MOCK.rate
        else
            local _
            mood, _, rate = PH:Read()
        end
    end
    if showIcon then
        icon = icon or PH.NewGroupIcon(frame)
        PH.LayoutGroupIcon(icon, frame, db)
        local face, dir = PH.Resolve(mood, rate, db.petHappinessIconHideHappy, db.petHappinessIconTrend, test)
        PH.PaintGroupIcon(icon, face)
        PH.PaintBadge(icon, face and dir or nil, db.petHappinessIconSize or 14)
    elseif icon then
        PH.PaintGroupIcon(icon, nil)
    end
    PH.GroupTints(frame, db, tints and mood or nil)
end



local function GroupFramesChanged()
    if DF.petFrames and DF.petFrames.player then PH:UpdateGroupFrame(DF.petFrames.player) end
    for n = 1, 2 do
        local set = (n == 1) and DF.raidPetFrames or DF.arenaPetFrames
        if set then
            for i = 1, 40 do
                local f = set[i]

                if f and (f.dfHappinessIcon or PH.HasTints(f) or PH.IsOwnPetFrame(f)) then PH:UpdateGroupFrame(f) end
            end
        end
    end
end
PH.GroupFramesChanged = GroupFramesChanged

local GROUP_DB_GETTERS = { "GetDB", "GetRaidDB" }



function PH:WantsGroup()
    if not DF.IS_FOREVER then return false end
    for _, get in ipairs(GROUP_DB_GETTERS) do
        local db = DF[get] and DF[get](DF)
        if db and db.petEnabled and (db.petHappinessIconEnabled
            or PH.WantsTints(db.petHappinessColorBorder, db.petHappinessColorName, db.petHealthColorMode)) then
            return true
        end
    end
    return false
end

function PH:WatchGroup()
    local on = PH:WantsGroup()

    if on == PH.groupOn and not (on and not PH.registered) then return end
    PH.groupOn = on
    PH:SetConsumer(GROUP_KEY, on, GroupFramesChanged)
end









local FADE_KEY = "frame_fade"
PH.fadeMood = nil

function PH:WantsFrameFade()
    if not PH:IsSupported() then return false end
    for _, get in ipairs(GROUP_DB_GETTERS) do
        local db = DF[get] and DF[get](DF)
        if db and db.frameFadeRevealUnhappyPet then return true end
    end
    local UF = DF.UnitFrames
    local udb = UF and UF.GetUnitDB and UF:GetUnitDB("pet")
    return (udb and udb.frameFadeRevealUnhappyPet) and true or false
end




local function RefreshOwnPetFrameFade()
    local function group(f)
        if not (f and f.unit and PH.IsOwnPetFrame(f)) then return end
        if DF.ClearRangeCacheForUnit then DF:ClearRangeCacheForUnit(f.unit) end
        if DF.UpdatePetRange then DF:UpdatePetRange(f) end
        if DF.UpdatePetHealthFade then DF:UpdatePetHealthFade(f) end
    end
    if DF.petFrames then group(DF.petFrames.player) end
    for _, set in ipairs({ DF.raidPetFrames or false, DF.arenaPetFrames or false }) do
        if set then
            for i = 1, 40 do group(set[i]) end
        end
    end
    local UF = DF.UnitFrames
    local uf = UF and UF.frames and UF.frames.pet
    if uf and uf.IsVisible and uf:IsVisible() then
        if DF.RefreshFrameFadeOn then DF.RefreshFrameFadeOn(uf) end
        if DF.UpdateHealthFade then DF:UpdateHealthFade(uf) end
    end
end

local function FadeMoodChanged()
    local mood = PH:Read()
    if mood == PH.fadeMood then return end
    PH.fadeMood = mood
    RefreshOwnPetFrameFade()
end



function PH:WatchFrameFade()
    local on = PH:WantsFrameFade()
    if on == PH.fadeOn and not (on and not PH.registered) then return end
    PH.fadeOn = on
    PH:SetConsumer(FADE_KEY, on, FadeMoodChanged)
    if on then
        FadeMoodChanged()
    elseif PH.fadeMood ~= nil then
        PH.fadeMood = nil
        RefreshOwnPetFrameFade()
    end
end

if CreateFrame and DF.IS_FOREVER then
    local pew = CreateFrame("Frame")
    pew:RegisterEvent("PLAYER_ENTERING_WORLD")
    pew:SetScript("OnEvent", function() PH:WatchFrameFade() end)
end
