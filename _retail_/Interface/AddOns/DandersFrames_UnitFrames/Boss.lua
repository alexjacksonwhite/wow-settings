local addonName, UF = ...





























local DF = DandersFrames
if not DF then return end

local ipairs, pairs, type, pcall = ipairs, pairs, type, pcall
local floor, max, min = math.floor, math.max, math.min
local InCombatLockdown = InCombatLockdown

UF.BOSS_COUNT = 5

local B = { frames = {}, preview = {} }
UF.Boss = B


B.SETTLE = 0.25

local function IsSecret(v)
    return issecretvalue ~= nil and issecretvalue(v) and true or false
end







B.GROWTH = {
    DOWN  = { corner = "TOPLEFT",    vertical = true,  dir = -1 },
    UP    = { corner = "BOTTOMLEFT", vertical = true,  dir = 1 },
    RIGHT = { corner = "TOPLEFT",    vertical = false, dir = 1 },
    LEFT  = { corner = "TOPRIGHT",   vertical = false, dir = -1 },
}

local function Clamp(v, lo, hi, default)
    v = tonumber(v)
    if not v then return default end
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end


function B:Params(db)

    db = db or UF:FrameDB("boss")
    local growth = B.GROWTH[db.bossGrowth] and db.bossGrowth or "DOWN"
    return {
        growth  = growth,
        g       = B.GROWTH[growth],
        w       = Clamp(db.frameWidth, 1, 2000, 180),
        h       = Clamp(db.frameHeight, 1, 2000, 40),
        spacing = Clamp(db.bossSpacing, -50, 500, 40),
        rowGap  = Clamp(db.bossRowSpacing, -50, 500, 4),
        perRow  = floor(Clamp(db.bossUnitsPerRow, 1, UF.BOSS_COUNT, UF.BOSS_COUNT)),
    }
end



function B:SlotOffset(i, p)
    p = p or B:Params()
    local idx = i - 1
    local along = idx % p.perRow
    local wrap = floor(idx / p.perRow)
    local x, y
    if p.g.vertical then
        x, y = wrap * (p.w + p.rowGap), p.g.dir * along * (p.h + p.spacing)
    else
        x, y = p.g.dir * along * (p.w + p.spacing), -wrap * (p.h + p.rowGap)
    end
    return x + 0, y + 0
end


function B:BoxSize(n, p)
    p = p or B:Params()
    n = max(1, n or UF.BOSS_COUNT)
    local lines = min(n, p.perRow)
    local wraps = floor((n - 1) / p.perRow) + 1
    if p.g.vertical then
        return wraps * p.w + (wraps - 1) * p.rowGap, lines * p.h + (lines - 1) * p.spacing
    end
    return lines * p.w + (lines - 1) * p.spacing, wraps * p.h + (wraps - 1) * p.rowGap
end


local function Sides(point)
    point = point or "CENTER"
    local sx = (point:find("LEFT") and -1) or (point:find("RIGHT") and 1) or 0
    local sy = (point:find("TOP") and 1) or (point:find("BOTTOM") and -1) or 0
    return sx, sy
end



function B:SlotRect(i, p)
    p = p or B:Params()
    local W, H = B:BoxSize(UF.BOSS_COUNT, p)
    local sx, sy = Sides(p.g.corner)
    local cx, cy = sx * W / 2, sy * H / 2
    local x, y = B:SlotOffset(i, p)
    x, y = cx + x, cy + y
    local l, r, b, t
    if sx < 0 then l, r = x, x + p.w else l, r = x - p.w, x end
    if sy > 0 then t, b = y, y - p.h else b, t = y, y + p.h end
    return l, r, b, t
end




local function ContainerName() return (UF.Units.FRAME_NAMES.boss or "DandersUnitFrameBoss") .. "Container" end

function B:Spawn()
    if B.container then return B.container end
    local Units = UF.Units
    if not Units then return nil end
    if InCombatLockdown() then
        DF:DebugWarn("UF", "Boss spawn: in combat, cannot create secure frames")
        return nil
    end
    local holder = Units:GetHolder("boss")

    local c = CreateFrame("Frame", ContainerName(), holder, "SecureFrameTemplate")
    B.container = c
    for i = 1, UF.BOSS_COUNT do
        local f = Units:Build("boss" .. i, "boss", "boss" .. i, Units.FRAME_NAMES.boss .. i, c, i)
        B.frames[i] = f
    end
    B:ApplyLayout()
    B:ApplyPosition()
    for _, f in ipairs(B.frames) do
        Units:ApplyLayout(f)
    end
    Units:ApplyVisibility(B.frames[1])
    UF.Debug("spawned %d boss frames", UF.BOSS_COUNT)
    return c
end


function B:LayoutContainer(c, slots, db)
    if not c then return end
    db = db or UF:FrameDB("boss")
    local p = B:Params(db)
    c:SetScale(tonumber(db.frameScale) or 1)
    c:SetSize(B:BoxSize(UF.BOSS_COUNT, p))
    local corner = p.g.corner
    for i, f in pairs(slots) do
        local x, y = B:SlotOffset(i, p)
        f:ClearAllPoints()
        f:SetPoint(corner, c, corner, x, y)
    end
end

function B:ApplyLayout()
    if not B.container or InCombatLockdown() then return end
    B:LayoutContainer(B.container, B.frames)
end

function B:ApplyPosition()
    if not B.container or InCombatLockdown() then return end
    UF.Units:PlaceAt(B.container, UF:GetPositionRecord("boss"))
end




function B:NoteIdentity(f)
    local guid = UnitGUID and UnitGUID(f.unit)
    f.dfUFLastGUID = (not IsSecret(guid)) and guid or nil
end


function B:CheckIdentity(f)
    if not (f and f:IsVisible()) then return false end
    local guid = UnitGUID and UnitGUID(f.unit)
    local secret = IsSecret(guid)
    if guid == nil or secret or guid ~= f.dfUFLastGUID then
        f.dfUFLastGUID = (not secret) and guid or nil
        UF.Units:FullRefresh(f)
        return true
    end
    return false
end

function B:CheckAll()
    local n = 0
    for _, f in ipairs(B.frames) do
        if B:CheckIdentity(f) then n = n + 1 end
    end
    return n
end



function B:Settle(f)
    local list = f and { f } or B.frames
    for _, s in ipairs(list) do
        if s:IsVisible() then UF.Units:QueueFullRefresh(s) end
    end
    if B.settleQueued then return end
    B.settleQueued = true
    C_Timer.After(B.SETTLE, function()
        B.settleQueued = nil
        B:CheckAll()
    end)
end

function B:OnEvent(event)
    if event == "INSTANCE_ENCOUNTER_ENGAGE_UNIT" then
        B:Settle(nil)
    end
end








function B:PreviewCount(db)
    db = db or UF:GetUnitDB("boss")
    return floor(Clamp(db.bossPreviewNum, 1, UF.BOSS_COUNT, UF.BOSS_COUNT))
end

function B:PreviewWanted()
    local P = UF.Preview
    if not (P and P.shown) then return false end
    if not B.container then return false end
    if P:IsOwnedBy("unlock") then return true end
    return UF:GetUnitDB("boss").bossPreviewCount ~= false
end

function B:PreviewContainer()
    if B.previewContainer then return B.previewContainer end
    local P = UF.Preview
    local c = CreateFrame("Frame", ContainerName() .. "Preview", P:GetParent())
    B.previewContainer = c
    return c
end

function B:AcquirePreview(i)
    local f = B.preview[i]
    if f then return f end
    local P = UF.Preview
    f = P:Build("boss", UF.Units.FRAME_NAMES.boss .. i .. "Preview", B:PreviewContainer(), i)

    f.dfUFPreviewIdle = (i ~= 1)
    B.preview[i] = f
    return f
end

function B:PreviewApplyPosition()
    local c = B.previewContainer
    if c then UF.Units:PlaceAt(c, UF:GetPositionRecord("boss")) end
end

function B:PreviewRefresh()
    local P = UF.Preview
    if not B:PreviewWanted() then
        B:PreviewHide()
        return
    end
    local c = B:PreviewContainer()
    local n = B:PreviewCount()
    for i = 1, UF.BOSS_COUNT do
        if i <= n then B:AcquirePreview(i) end
    end
    B:LayoutContainer(c, B.preview)
    B:PreviewApplyPosition()
    c:Show()
    for i, f in pairs(B.preview) do
        if i <= n then
            if not f:IsShown() then f:Show() end
            P:Paint(f)
        else
            f:Hide()
        end
    end
    B.previewShown = true
end

function B:PreviewHide()
    for _, f in pairs(B.preview) do f:Hide() end
    if B.previewContainer then B.previewContainer:Hide() end
    B.previewShown = false
end












function B:Active()
    if B.previewShown and B.previewContainer then return B.previewContainer, B.preview end
    return B.container, B.frames
end


function B:VisibleSlots()
    local c, slots = B:Active()
    local set, any = {}, false
    if not c then return set, false end
    for i, f in pairs(slots) do
        if f:IsVisible() then set[i] = true; any = true end
    end
    return set, any
end

local function FrameRect(f)
    if not (f and f:IsVisible()) then return nil end
    local cx, cy = f:GetCenter()
    if not cx then return nil end
    local w, h = f:GetSize()
    if not w or w <= 0 or h <= 0 then return nil end
    local ratio = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local ux, uy = UIParent:GetCenter()
    return cx * ratio - ux, cy * ratio - uy, w * ratio, h * ratio
end


function B:Rect()
    local _, slots = B:Active()
    local l, r, b, t
    for _, f in pairs(slots or {}) do
        local cx, cy, w, h = FrameRect(f)
        if cx then
            local cl, cr, cb, ct = cx - w / 2, cx + w / 2, cy - h / 2, cy + h / 2
            if l then
                l, r, b, t = min(l, cl), max(r, cr), min(b, cb), max(t, ct)
            else
                l, r, b, t = cl, cr, cb, ct
            end
        end
    end
    if not l then return nil end
    return { x = (l + r) / 2, y = (b + t) / 2, w = r - l, h = t - b }
end

function B:SlotFrame(i)
    local _, slots = B:Active()
    return slots and slots[i] or nil
end

function B:SlotTargetRect(i)
    local cx, cy, w, h = FrameRect(B:SlotFrame(i))
    if not cx then return nil end
    return { x = cx, y = cy, w = w, h = h }
end


function B:ContainerSize()
    local c = B:Active()
    local p = B:Params()
    local W, H = B:BoxSize(UF.BOSS_COUNT, p)
    local ratio = 1
    if c and UIParent then ratio = c:GetEffectiveScale() / UIParent:GetEffectiveScale() end
    if not ratio or ratio == 0 then ratio = 1 end
    return W * ratio, H * ratio, ratio
end




function B:VisibleOffset(pos, visible)
    if type(pos) ~= "table" then return nil end
    visible = visible or B:VisibleSlots()
    local p = B:Params()
    local W, H, ratio = B:ContainerSize()
    local px, py = Sides(pos.point)

    local ccx, ccy = -px * W / 2, -py * H / 2
    local l, r, b, t
    for i in pairs(visible) do
        local sl, sr, sb, st = B:SlotRect(i, p)
        sl, sr, sb, st = sl * ratio, sr * ratio, sb * ratio, st * ratio
        if l then
            l, r, b, t = min(l, sl), max(r, sr), min(b, sb), max(t, st)
        else
            l, r, b, t = sl, sr, sb, st
        end
    end
    if not l then return nil end
    return ccx + (l + r) / 2, ccy + (b + t) / 2
end

function B:MoverDef()
    local L = DF.L or {}
    local defaults = UF.UnitDefaults and UF.UnitDefaults.boss
    return {
        title     = L["Boss"] or "Boss",
        group     = L["Boss"] or "Boss",
        getFrame  = function() return (B:Active()) end,
        getRect   = function() return B:Rect() end,
        visibleOffset = function(pos) return B:VisibleOffset(pos) end,
        getPos    = function() return UF:GetPositionRecord("boss") end,
        onChanged = function()
            UF:RunOutOfCombat("position:boss", function() B:ApplyPosition() end)

            B:PreviewApplyPosition()
        end,
        default   = defaults and defaults.position and DF:DeepCopy(defaults.position) or nil,
        secure    = true,
        getSize   = function()
            local w, h = B:ContainerSize()
            return w, h
        end,
    }
end

function B:SlotTargetDef(i, elementId)
    local L = DF.L or {}
    return {
        title     = string.format(L["Boss %d"] or "Boss %d", i),
        group     = L["Boss"] or "Boss",
        getFrame  = function() return B:SlotFrame(i) end,
        getRect   = function() return B:SlotTargetRect(i) end,
        partOf    = elementId,
        snappable = false,
    }
end


function B:RegisterMover(Lib, addonKey)
    if not (Lib and B.container) then return false end
    Lib:Register(addonKey, "boss", B:MoverDef())
    if Lib.RegisterAnchorTarget then
        for i = 1, UF.BOSS_COUNT do
            Lib:RegisterAnchorTarget(addonKey, "boss.slot" .. i, B:SlotTargetDef(i, addonKey .. ":boss"))
        end
    end
    return true
end




if CreateFrame then
    local driver = CreateFrame("Frame")
    pcall(driver.RegisterEvent, driver, "INSTANCE_ENCOUNTER_ENGAGE_UNIT")
    driver:SetScript("OnEvent", function(_, event) B:OnEvent(event) end)
    B.driver = driver
end
