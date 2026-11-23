local addonName, UF = ...































local DF = DandersFrames
if not DF then return end

local ipairs, pairs, pcall, type = ipairs, pairs, pcall, type

local Lib = LibStub and LibStub("DandersMover-1.0", true)

local M = { lib = Lib }
UF.Mover = M

M.ADDON_KEY = "DandersFrames_UnitFrames"



function M:Title(unit)
    local L = DF.L
    if not L then return unit end
    if unit == "player" then return L["Player"] end
    if unit == "target" then return L["Target"] end
    if unit == "targettarget" then return L["Target of Target"] end
    if unit == "focus" then return L["Focus"] end
    if unit == "focustarget" then return L["Focus Target"] end
    if unit == "pet" then return L["Pet"] end
    if unit == "boss" then return L["Boss"] end
    return unit
end



function M:FrameFor(unit)
    local P = UF.Preview
    local pf = P and P:IsActive() and P.frames and P.frames[unit]
    if pf then return pf end
    return UF.frames[unit]
end



function M:RectFor(unit)
    local f = M:FrameFor(unit)
    if not (f and f:IsVisible()) then return nil end
    local cx, cy = f:GetCenter()
    if not cx then return nil end
    local ratio = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local ux, uy = UIParent:GetCenter()
    local w, h = f:GetSize()
    return { x = cx * ratio - ux, y = cy * ratio - uy, w = w * ratio, h = h * ratio }
end


M.EXTRA = {
    targettarget = {
        isRelevant = function() return UnitExists("target") and true or false end,
    },
    focustarget = {
        isRelevant = function() return UnitExists("focus") and true or false end,
    },
}

function M:BuildDef(unit)
    local L = DF.L or {}
    local defaults = UF.UnitDefaults and UF.UnitDefaults[unit]
    local def = {
        title     = M:Title(unit),
        group     = L["Unit Frames"] or "Unit Frames",
        getFrame  = function() return M:FrameFor(unit) end,
        getRect   = function() return M:RectFor(unit) end,
        getPos    = function() return UF:GetPositionRecord(unit) end,
        onChanged = function()
            local f = UF.frames[unit]
            if f then UF:RunOutOfCombat("position:" .. unit, function() UF.Units:ApplyPosition(f) end) end

            if UF.Preview and UF.Preview.ApplyPosition then UF.Preview:ApplyPosition(unit) end
        end,
        default   = defaults and defaults.position and DF:DeepCopy(defaults.position) or nil,
        secure    = true,

        getSize   = function()
            local f = M:FrameFor(unit)
            if not f then return nil end
            local w, h = f:GetSize()
            local ratio = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
            return w * ratio, h * ratio
        end,
    }
    for k, v in pairs(M.EXTRA[unit] or {}) do def[k] = v end
    return def
end













M.OUTER_UNITS = { "target", "focus" }
M.OUTER_KEYS = {}
for i, unit in ipairs(M.OUTER_UNITS) do M.OUTER_KEYS[i] = unit .. ".outer" end

function M:OuterRect(unit)
    local r = M:RectFor(unit)
    if not r then return nil end
    local f = M:FrameFor(unit)
    local PO = UF.Portrait
    local K = UF.Elements and UF.Elements.Kit
    if not (f and PO and PO.OutsideExtent and K) then return r end
    local left, right = PO.OutsideExtent(f, K.DB(f))
    if left == 0 and right == 0 then return r end
    local ratio = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
    return { x = r.x + (right - left) * ratio / 2, y = r.y,
             w = r.w + (left + right) * ratio, h = r.h }
end

function M:OuterDef(unit)
    local L = DF.L or {}
    return {
        title     = string.format("%s \194\183 %s", M:Title(unit), L["Portrait"] or "Portrait"),
        group     = L["Unit Frames"] or "Unit Frames",
        getFrame  = function() return M:FrameFor(unit) end,
        getRect   = function() return M:OuterRect(unit) end,
        partOf    = M.ADDON_KEY .. ":" .. unit,
        snappable = false,
    }
end




function M:RefreshOuter()
    if not (Lib and M.initialised and M.outerRegistered and Lib.RefreshMovedTargets) then return 0 end
    local ok, n = pcall(Lib.RefreshMovedTargets, Lib, M.ADDON_KEY, M.OUTER_KEYS)
    return ok and n or 0
end









M.CHILDREN = {
    castbar = { record = "castbarPosition", detached = "castbarDetached", enabled = "castbarEnabled",
                field = "dfUFCastBar", edge = "bottom" },
    classpower = { record = "classPowerPositionRecord", detached = "classPowerDetached",
                   enabled = "classPowerEnabled", field = "dfUFClassPower", edge = "top" },
}
M.children = M.children or {}

function M.ChildKey(unit, kind) return unit .. "." .. kind end

function M:ChildTitle(unit, kind)
    local L = DF.L or {}
    local what = (kind == "castbar") and (L["Cast Bar"] or "Cast Bar") or (L["Class Power"] or "Class Power")
    return string.format("%s \194\183 %s", M:Title(unit), what)
end


function M:ChildFrame(unit, kind)
    local spec = M.CHILDREN[kind]
    local owner = M:FrameFor(unit)
    return owner and spec and owner[spec.field] or nil
end

function M:ChildRect(unit, kind)
    local el = M:ChildFrame(unit, kind)
    if not (el and el:IsVisible()) then return nil end
    local cx, cy = el:GetCenter()
    if not cx then return nil end
    local ratio = el:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local ux, uy = UIParent:GetCenter()
    local w, h = el:GetSize()
    return { x = cx * ratio - ux, y = cy * ratio - uy, w = w * ratio, h = h * ratio }
end


function M:PlaceChild(unit, kind)
    local spec = M.CHILDREN[kind]
    local record = UF:GetUnitDB(unit)[spec.record]
    local K = UF.Elements and UF.Elements.Kit
    for _, owner in ipairs({ UF.frames[unit], UF.Preview and UF.Preview.frames and UF.Preview.frames[unit] }) do
        local el = owner and owner[spec.field]
        if el and K then K.PlaceDetached(el, owner, record) end
    end
end

function M:BuildChildDef(unit, kind)
    local L = DF.L or {}
    local spec = M.CHILDREN[kind]
    local defaults = UF.UnitDefaults and UF.UnitDefaults[unit]
    return {
        title     = M:ChildTitle(unit, kind),
        group     = L["Unit Frames"] or "Unit Frames",
        getFrame  = function() return M:ChildFrame(unit, kind) end,
        getRect   = function() return M:ChildRect(unit, kind) end,
        getPos    = function() return UF:GetUnitDB(unit)[spec.record] end,
        onChanged = function() M:PlaceChild(unit, kind) end,
        default   = defaults and defaults[spec.record] and DF:DeepCopy(defaults[spec.record]) or nil,
        getSize   = function()
            local el = M:ChildFrame(unit, kind)
            if not el then return nil end
            local w, h = el:GetSize()
            local ratio = el:GetEffectiveScale() / UIParent:GetEffectiveScale()
            return w * ratio, h * ratio
        end,
    }
end



function M:WantsChild(unit, kind)
    local spec = M.CHILDREN[kind]
    if not spec or not (M.registered and M.registered[unit]) then return false end

    if unit == "boss" then return false end

    local db = UF:FrameDB(unit)
    return (db[spec.enabled] and db[spec.detached]) and true or false
end



function M:SyncChild(unit, kind)
    if not Lib or not M.initialised or not M.CHILDREN[kind] then return false end
    local key = M.ChildKey(unit, kind)
    local want = M:WantsChild(unit, kind)
    if want and not M.children[key] then
        Lib:Register(M.ADDON_KEY, key, M:BuildChildDef(unit, kind))
        M.children[key] = true
        pcall(Lib.Apply, Lib, M.ADDON_KEY, key)
        UF.Debug("mover: %s registered", key)
    elseif not want and M.children[key] then
        if Lib.Unregister then pcall(Lib.Unregister, Lib, M.ADDON_KEY, key) end
        M.children[key] = nil
        UF.Debug("mover: %s unregistered", key)
    end
    return want
end

function M:SyncChildren()
    for _, unit in ipairs(UF.SPAWNED_UNITS) do
        for kind in pairs(M.CHILDREN) do M:SyncChild(unit, kind) end
    end
end





function M:IsChildFollowing(unit, kind)
    local spec = M.CHILDREN[kind]
    local rec = spec and UF:GetUnitDB(unit)[spec.record]
    return type(rec) == "table" and type(rec.anchor) == "table"
end

function M:SetChildFollowing(unit, kind, follow)
    local spec = M.CHILDREN[kind]
    if not spec then return false end
    local key = M.ChildKey(unit, kind)
    local anchor = { target = M.ADDON_KEY .. ":" .. unit, edge = spec.edge, align = "center",
                     offsetX = 0, offsetY = 0 }
    if Lib and M.children[key] then
        if follow then return Lib:SetAnchor(M.ADDON_KEY, key, anchor) and true or false end
        return Lib:Detach(M.ADDON_KEY, key) and true or false
    end
    local rec = UF:GetUnitDB(unit)[spec.record]
    if type(rec) ~= "table" then return false end
    rec.anchor = follow and anchor or nil
    M:PlaceChild(unit, kind)
    return true
end


function M:Init()
    if not Lib then return false end
    if M.initialised then return true end
    M.initialised = true
    Lib:RegisterAddon(M.ADDON_KEY, {


        title = "Danders Unit Frames",
        icon  ="Interface\\AddOns\\DandersFrames\\Media\\DF_Icon",
        watch = false,
    })
    for _, unit in ipairs(UF.SPAWNED_UNITS) do
        if unit == "boss" then

            if UF.Boss and UF.Boss:RegisterMover(Lib, M.ADDON_KEY) then
                M.registered = M.registered or {}
                M.registered.boss = true
            end
        elseif UF.frames[unit] then
            Lib:Register(M.ADDON_KEY, unit, M:BuildDef(unit))
            M.registered = M.registered or {}
            M.registered[unit] = true
        end
    end

    if Lib.RegisterAnchorTarget then
        for _, unit in ipairs(M.OUTER_UNITS) do
            if M.registered and M.registered[unit] then
                Lib:RegisterAnchorTarget(M.ADDON_KEY, unit .. ".outer", M:OuterDef(unit))
                M.outerRegistered = true
            end
        end
    end




    if Lib.RegisterCallback then
        Lib.RegisterCallback(M, "Unlocked", function()
            if UF.Preview then UF.Preview:SetOwner("unlock", true) end
        end)
        Lib.RegisterCallback(M, "Locked", function()
            if UF.Preview then UF.Preview:SetOwner("unlock", false) end
        end)
    end
    M:SyncChildren()
    UF.Debug("registered unit frames with DandersMover")
    return true
end



function M:ApplyAll()
    if not Lib or not M.registered then return end
    for _, unit in ipairs(UF.SPAWNED_UNITS) do
        if M.registered[unit] then
            local ok, err = pcall(Lib.Apply, Lib, M.ADDON_KEY, unit)
            if not ok then DF:DebugError("UF", "mover apply %s failed: %s", unit, tostring(err)) end
        end
    end
end
