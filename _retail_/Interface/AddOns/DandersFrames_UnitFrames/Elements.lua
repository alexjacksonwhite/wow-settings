local addonName, UF = ...






















local DF = DandersFrames
if not DF then return end

local ipairs, pairs, type, pcall = ipairs, pairs, type, pcall

local E = { list = {} }
UF.Elements = E

function E:Register(mod)
    for _, m in ipairs(E.list) do
        if m == mod then return end
    end
    E.list[#E.list + 1] = mod
end



function E:Call(method, f, ...)
    for _, m in ipairs(E.list) do
        local fn = m[method]
        if fn then
            local ok, err = pcall(fn, m, f, ...)
            if not ok then
                DF:DebugError("UF", "%s.%s failed: %s", tostring(m.NAME), method, tostring(err))
            end
        end
    end
end




local K = {}
E.Kit = K

K.BAR = "Interface\\AddOns\\DandersFrames\\Media\\DF_Minimalist"
K.WHITE = "Interface\\Buttons\\WHITE8x8"

local function IsSecret(v)
    return issecretvalue ~= nil and issecretvalue(v) and true or false
end
K.IsSecret = IsSecret




function K.IsNil(v)
    if IsSecret(v) then return false end
    return v == nil
end




function K.Pick(flag, ifTrue, ifFalse)
    if IsSecret(flag) then
        local CU = C_CurveUtil
        if CU and CU.EvaluateColorValueFromBoolean then
            return CU.EvaluateColorValueFromBoolean(flag, ifTrue, ifFalse)
        end
        return ifFalse
    end
    if flag then return ifTrue end
    return ifFalse
end



function K.AlphaFrom(frame, flag, ifTrue, ifFalse)
    if not frame then return end
    if IsSecret(flag) then
        if frame.SetAlphaFromBoolean then
            frame:SetAlphaFromBoolean(flag, ifTrue, ifFalse)
        else
            frame:SetAlpha(ifFalse)
        end
        return
    end
    if flag then frame:SetAlpha(ifTrue) else frame:SetAlpha(ifFalse) end
end


function K.RGBA(c, dr, dg, db, da)
    if type(c) ~= "table" then return dr or 1, dg or 1, db or 1, da or 1 end
    return c.r or dr or 1, c.g or dg or 1, c.b or db or 1, c.a or da or 1
end


function K.Border(owner, show, size, color)
    local b = owner.dfUFBorder
    if not b then
        b = {}
        for _, side in ipairs({ "top", "bottom", "left", "right" }) do
            local t = owner:CreateTexture(nil, "OVERLAY", nil, 7)
            t:SetTexture(K.WHITE)
            b[side] = t
        end
        owner.dfUFBorder = b
    end
    size = tonumber(size) or 1
    if size < 1 then size = 1 end
    local r, g, bl, a = K.RGBA(color, 0, 0, 0, 1)
    b.top:ClearAllPoints()
    b.top:SetPoint("TOPLEFT", owner, "TOPLEFT", -size, size)
    b.top:SetPoint("TOPRIGHT", owner, "TOPRIGHT", size, size)
    b.top:SetHeight(size)
    b.bottom:ClearAllPoints()
    b.bottom:SetPoint("BOTTOMLEFT", owner, "BOTTOMLEFT", -size, -size)
    b.bottom:SetPoint("BOTTOMRIGHT", owner, "BOTTOMRIGHT", size, -size)
    b.bottom:SetHeight(size)
    b.left:ClearAllPoints()
    b.left:SetPoint("TOPLEFT", owner, "TOPLEFT", -size, 0)
    b.left:SetPoint("BOTTOMLEFT", owner, "BOTTOMLEFT", -size, 0)
    b.left:SetWidth(size)
    b.right:ClearAllPoints()
    b.right:SetPoint("TOPRIGHT", owner, "TOPRIGHT", size, 0)
    b.right:SetPoint("BOTTOMRIGHT", owner, "BOTTOMRIGHT", size, 0)
    b.right:SetWidth(size)
    for _, t in pairs(b) do
        t:SetVertexColor(r, g, bl, a)
        if show then t:Show() else t:Hide() end
    end
end

function K.Font(fs, font, size, outline, color)
    if not fs then return end
    if DF.SafeSetFont then
        DF:SafeSetFont(fs, font, size, outline)
    end
    local r, g, b = K.RGBA(color)
    fs:SetTextColor(r, g, b, 1)
end


K.POINTS = { TOPLEFT = true, TOP = true, TOPRIGHT = true, LEFT = true, CENTER = true,
             RIGHT = true, BOTTOMLEFT = true, BOTTOM = true, BOTTOMRIGHT = true }
function K.Point(v, default)
    if type(v) == "string" then
        local up = v:upper():gsub(" ", "")
        if K.POINTS[up] then return up end
    end
    return default or "CENTER"
end


function K.DB(f)
    if f and f.dfDB then return f.dfDB end
    return f and f.dfUFUnit and UF:GetUnitDB(f.dfUFUnit) or nil
end





function K.RangeAlpha(f, element, inAlpha, oorAlpha)
    if not element then return end
    local db = K.DB(f)
    if not (db and db.oorEnabled) then
        element:SetAlpha(inAlpha)
        return
    end
    local inRange = f.dfInRange
    if issecretvalue and issecretvalue(inRange) then
        if element.SetAlphaFromBoolean then
            element:SetAlphaFromBoolean(inRange, inAlpha, oorAlpha)
        else
            element:SetAlpha(inAlpha)
        end
    elseif inRange == false then
        element:SetAlpha(oorAlpha)
    else
        element:SetAlpha(inAlpha)
    end
end


function UF.OnElementAppearance(f)
    E:Call("ApplyRange", f)
end



function K.FrameWidth(f, db)
    db = db or K.DB(f)
    local w = db and tonumber(db.frameWidth)
    if w and w > 0 then return w end
    return (f and f.GetWidth and f:GetWidth()) or 100
end

function K.FrameHeight(f, db)
    db = db or K.DB(f)
    local h = db and tonumber(db.frameHeight)
    if h and h > 0 then return h end
    return (f and f.GetHeight and f:GetHeight()) or 30
end



function K.DetachedParent(f)
    if f.dfUFPreview then
        return (UF.Preview and UF.Preview.GetParent and UF.Preview:GetParent()) or f:GetParent()
    end
    local holders = UF.Units and UF.Units.holders
    return (holders and holders[f.dfUFUnit]) or f:GetParent()
end



function K.PlaceDetached(el, f, record)
    if type(record) ~= "table" then return end
    if UF.Units and UF.Units.PlaceAt then UF.Units:PlaceAt(el, record) end
end






function K.PowerBarBelow(f, db)
    db = db or K.DB(f)
    if not (db and db.resourceBarEnabled and db.resourceBarDetached) then return 0 end
    local point = db.resourceBarDetachedAnchor or "BOTTOM"
    if type(point) ~= "string" or not point:find("BOTTOM", 1, true) then return 0 end
    local r = (tonumber(db.resourceBarDetachedHeight) or 8) - (tonumber(db.resourceBarDetachedY) or 0)
    if r < 0 then r = 0 end
    return r
end






function UF.OnHover(f, on)
    local PO = UF.Portrait
    if PO and PO.SetHover then PO:SetHover(f, on) end
end

















function K.RowPoint(anchor, growth)
    if type(anchor) ~= "string" or type(growth) ~= "string" then return nil end
    local p, s = growth:match("^(%a+)_?(%a*)$")
    if not p or p == "CENTER" then return nil end
    local v = ((p == "UP" or p == "DOWN") and p) or ((s == "UP" or s == "DOWN") and s) or nil
    local h = ((p == "LEFT" or p == "RIGHT") and p) or ((s == "LEFT" or s == "RIGHT") and s) or nil
    local av = (anchor:find("TOP", 1, true) and "TOP") or (anchor:find("BOTTOM", 1, true) and "BOTTOM") or nil
    local ah = (anchor:find("LEFT", 1, true) and "LEFT") or (anchor:find("RIGHT", 1, true) and "RIGHT") or nil


    if not (av and ah) then return nil end
    if av == "BOTTOM" and v == "DOWN" then av = "TOP"
    elseif av == "TOP" and v == "UP" then av = "BOTTOM" end
    if ah == "LEFT" and h == "LEFT" then ah = "RIGHT"
    elseif ah == "RIGHT" and h == "RIGHT" then ah = "LEFT" end
    local point = av .. ah
    if point == anchor then return nil end
    return point
end












UF.PURGE_UNITS = { target = true, focus = true, boss = true }

function UF.BuffPurgeable(f, db)
    if not (f and db and db.buffPurgeableEnabled) then return nil end
    if not UF.PURGE_UNITS[f.dfUFUnit] then return nil end
    if f.dfPreview then
        local t = f.dfTestData
        local reaction = type(t) == "table" and tonumber(t.reaction) or 2
        if reaction > 4 then return nil end
        return true
    end
    local unit = f.unit
    if not (unit and UnitExists and UnitCanAttack) then return false end
    local exists = UnitExists(unit)
    if IsSecret(exists) or not exists then return false end
    local can = UnitCanAttack("player", unit)
    if IsSecret(can) then return false end
    return can and true or false
end

function UF.AuraRowPlacement(f, db, prefix, anchor, growth)
    local dy = 0
    if type(anchor) == "string" and anchor:find("BOTTOM", 1, true) then
        local CB = UF.CastBar
        local r = CB and CB.BottomReserve and CB.BottomReserve(f, db) or 0

        local p = K.PowerBarBelow(f, db)
        if p > r then r = p end
        if r > 0 then dy = -r end
    end
    return 0, dy, K.RowPoint(anchor, growth)
end
