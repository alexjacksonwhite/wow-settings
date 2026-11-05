local addonName, NS = ...











local MAJOR, MINOR = "DandersMover-1.0", 5
local Lib = LibStub:NewLibrary(MAJOR, MINOR)
if not Lib then return end
NS.Lib = Lib
Lib.callbacks = Lib.callbacks or LibStub("CallbackHandler-1.0"):New(Lib)
NS.VERSION = (C_AddOns and C_AddOns.GetAddOnMetadata(addonName, "Version")) or "dev"

local L = NS.L



NS.UI = LibStub("DandersUI-1.0"):NewHost("DandersMover", {
    L     = L,
    print = function(msg) NS:Print(msg) end,




    getScale = function() return NS.ChromeScale and NS:ChromeScale() or 1 end,

    tooltipAnchor = function(owner) return NS.TooltipAnchor(owner) end,
})
NS.UI:SetAccent(0.18, 0.612, 0.792)















local TIP_GAP = 4

function NS.TooltipAnchor(owner, beside)
    if not (owner and owner.GetCenter) then return nil end
    local _, cy = owner:GetCenter()
    local sh = UIParent:GetHeight()
    if type(cy) ~= "number" or type(sh) ~= "number" then return nil end

    local oe = owner.GetEffectiveScale and owner:GetEffectiveScale()
    local ue = UIParent:GetEffectiveScale()
    if type(oe) == "number" and type(ue) == "number" and ue > 0 then cy = cy * oe / ue end
    if cy > sh / 2 then return "ANCHOR_BOTTOM", 0, -TIP_GAP end
    if beside then return "ANCHOR_TOP", 0, TIP_GAP end
    return nil
end

local Registry, Solver = NS.Registry, NS.Solver
local pairs, ipairs, type, pcall, xpcall, geterrorhandler = pairs, ipairs, type, pcall, xpcall, geterrorhandler
local InCombatLockdown, CreateFrame, UIParent = InCombatLockdown, CreateFrame, UIParent
local tinsert, wipe, strsplit, strlower = table.insert, wipe, strsplit, string.lower
local format, tconcat, tsort, abs = string.format, table.concat, table.sort, math.abs

function NS:Print(msg) print("|cff2e9cc9DandersMover:|r " .. tostring(msg)) end
function NS:Debug(msg) if NS.db and NS.db.debug then print("|cff888888DandersMover:|r " .. tostring(msg)) end end






NS.DEFAULTS = {
    gridSize = 20, snapToGrid = true, snapToFrames = true, snapToScreen = true, showGrid = true,




    gridThickness = 1, dimBackground = true, dimAlpha = 0.4,



    snapDistance = 25, zoneShowDistance = 50,




    showMeasures = false, showSnapPreview = false,
    keyboardNudge = true, panelSide = "auto", showHiddenMovers = true, showOtherAddons = false, debug = false,



    moverOpacity = 0.5,

    autoPinPanels = true,



    scale = 1,
    stripCollapsed = false,
    addons = {}, demo = {},
}

local function applyDefaults(db, defaults)
    for k, v in pairs(defaults) do
        if db[k] == nil then
            if type(v) == "table" then db[k] = {} ; applyDefaults(db[k], v) else db[k] = v end
        end
    end
end




function NS.CopyPos(src, dst)
    dst = dst or {}
    wipe(dst)
    dst.point, dst.x, dst.y = src.point, src.x, src.y
    if src.anchor then
        dst.anchor = { target = src.anchor.target, mode = src.anchor.mode,
                       edge = src.anchor.edge, align = src.anchor.align,
                       point = src.anchor.point, relPoint = src.anchor.relPoint,
                       offsetX = src.anchor.offsetX, offsetY = src.anchor.offsetY }
        local fb = src.anchor.fallback
        if fb then
            dst.anchor.fallback = { target = fb.target, mode = fb.mode,
                                    edge = fb.edge, align = fb.align,
                                    point = fb.point, relPoint = fb.relPoint,
                                    offsetX = fb.offsetX, offsetY = fb.offsetY }
        end
    end
    return dst
end




NS.pending = {}

function NS:Notify(el, reason)
    if el.secure and InCombatLockdown() then
        NS.pending[el.id] = reason
        return false
    end
    local pos = Registry:GetPos(el)
    xpcall(el.onChanged, geterrorhandler(), pos, reason)
    Lib.callbacks:Fire("PositionChanged", el.addon, el.key, pos, reason)
    return true
end

function NS:FlushPending()
    if InCombatLockdown() then return end
    local ids = {}
    for id in pairs(NS.pending) do tinsert(ids, id) end
    wipe(NS.pending)
    for _, id in ipairs(ids) do
        local el = Registry:Get(id)
        if el then
            NS:ResolveElement(el)
            NS:Notify(el, "reapply")
            NS:ReapplyDescendants(el.id, "parent")
        end
    end
end




function NS:ParentOf(id) return Registry:ParentId(id) end













function NS.KeepOnScreen(cx, cy, w, h)
    local sw, sh = UIParent:GetWidth(), UIParent:GetHeight()
    if not (sw and sh and w and h) then return cx, cy end
    return Solver.KeepOnScreen(cx, cy, w, h, sw, sh)
end



















local OFFSET_EPSILON = 0.01


function NS.VisibleOffset(el, pos)
    local fn = el.visibleOffset
    if not fn then return nil end
    local ok, dx, dy = pcall(fn, pos)
    if not ok then geterrorhandler()(dx) return nil end
    if type(dx) ~= "number" or type(dy) ~= "number" then return nil end
    return dx, dy
end



function NS:ResolveElement(el)
    local pos = Registry:GetPos(el)
    if not pos.anchor then return false end



    local a = Registry:ActiveAnchor(el)
    if not a then return false end
    local target = Registry:GetTarget(a.target)
    if not target then return false end



    if target.partOf == el.id then return false end
    local rect = Registry:GetRect(target)
    local w, h = Registry:GetSize(el)
    if not rect or not w then return false end
    local cx, cy = Solver.Resolve(a, w, h, rect, Solver.SPACING)
    if not cx then return false end
    cx, cy = NS.KeepOnScreen(cx, cy, w, h)

    local offX, offY = NS.VisibleOffset(el, pos)
    if offX then
        local nx, ny = cx - offX, cy - offY



        if abs(nx - (pos.x or 0)) < OFFSET_EPSILON and abs(ny - (pos.y or 0)) < OFFSET_EPSILON then
            return false
        end
        pos.x, pos.y = nx, ny
        return true
    end
    local changed = pos.point ~= "CENTER" or pos.x ~= cx or pos.y ~= cy
    pos.point, pos.x, pos.y = "CENTER", cx, cy
    return changed
end



local function reapplyMany(targetIds, reason)
    local ids, seen = {}, {}
    for _, targetId in ipairs(targetIds) do
        for _, el in ipairs(Registry:Descendants(targetId)) do
            if not seen[el.id] then
                seen[el.id] = true
                tinsert(ids, el.id)
            end
        end
    end
    if #ids == 0 then return end
    local order = Solver.ResolutionOrder(ids, function(id) return NS:ParentOf(id) end)
    for _, id in ipairs(order) do
        local el = Registry:Get(id)
        if el and NS:ResolveElement(el) then NS:Notify(el, reason or "parent") end
    end






    if NS.Proxy then NS.Proxy:SyncMany(order) end
end




function NS:ReapplyDescendantsMany(targetIds, reason)



    Registry:BeginCanonMemo()
    local ok, err = pcall(reapplyMany, targetIds, reason)
    Registry:EndCanonMemo()
    if not ok then geterrorhandler()(err) end
end

function NS:ReapplyDescendants(targetId, reason)
    NS:ReapplyDescendantsMany({ targetId }, reason)
end























local RECT_EPSILON = 0.5




NS.lastRect = {}






local function targetRect(target)
    if not Registry:IsRelevant(target) then return nil end
    if target.getRect then return target.getRect() end
    if not Registry.IsFrameVisible(Registry:GetFrame(target)) then return nil end
    return Registry:GetRect(target)
end

local function movedSince(id, r)
    local prev = NS.lastRect[id]
    if r == nil then return prev ~= nil end
    if prev == nil then return true end
    return abs(prev.x - r.x) > RECT_EPSILON or abs(prev.y - r.y) > RECT_EPSILON
        or abs(prev.w - r.w) > RECT_EPSILON or abs(prev.h - r.h) > RECT_EPSILON
end

local function stampRect(id, r)
    if r == nil then NS.lastRect[id] = nil return end
    local prev = NS.lastRect[id]
    if prev then prev.x, prev.y, prev.w, prev.h = r.x, r.y, r.w, r.h
    else NS.lastRect[id] = { x = r.x, y = r.y, w = r.w, h = r.h } end
end




local movedIds = {}







local function refreshSessionPanel()
    if not (NS.Panel and NS.Session) then return end
    if not NS.Session:IsActive() or NS.Session:IsSuspended() then return end
    if NS.Proxy and NS.Proxy:IsDragging() then return end
    NS.Panel:Refresh()
end

local function sweepMoved(addon, keys)
    local n = 0
    for _, key in ipairs(keys) do
        local target = Registry:GetTarget(Registry.Id(addon, key))
        if target and movedSince(target.id, targetRect(target)) then
            n = n + 1
            movedIds[n] = target.id
        end
    end
    for i = n + 1, #movedIds do movedIds[i] = nil end
    if n == 0 then return 0 end
















    for i = 1, n do
        local el = Registry:Get(movedIds[i])
        if el and NS:ResolveElement(el) then
            NS:Notify(el, "reapply")
        end
    end
    NS:ReapplyDescendantsMany(movedIds, "parent")














    if NS.Proxy then NS.Proxy:SyncMany(movedIds) end
    refreshSessionPanel()














    for _, key in ipairs(keys) do
        local target = Registry:GetTarget(Registry.Id(addon, key))
        if target then stampRect(target.id, targetRect(target)) end
    end
    return n
end













local function registryChanged(addon, key)
    Lib.callbacks:Fire("RegistryChanged", addon, key)
end

function Lib:RegisterAddon(name, info)
    Registry:RegisterAddon(name, info)
    registryChanged(name)
end
function Lib:Register(addon, key, def)
    local el = Registry:Register(addon, key, def)
    registryChanged(addon, key)
    return el
end
function Lib:RegisterAnchorTarget(addon, key, def)
    local target = Registry:RegisterAnchorTarget(addon, key, def)
    registryChanged(addon, key)
    return target
end
function Lib:Unregister(addon, key)
    local id = Registry.Id(addon, key)
    Registry:Unregister(addon, key)
    NS.lastRect[id] = nil
    if NS.Proxy then NS.Proxy:Remove(id) end
    registryChanged(addon, key)
end
function Lib:UnregisterAddon(addon)
    Registry:UnregisterAddon(addon)
    local prefix = addon .. ":"
    for id in pairs(NS.lastRect) do
        if id:sub(1, #prefix) == prefix then NS.lastRect[id] = nil end
    end
    if NS.Proxy then NS.Proxy:RemoveAddon(addon) end
    registryChanged(addon)
end




function Lib:RenameKey(addon, old, new)
    if Lib:IsUnlocked() then
        NS:Debug("RenameKey ignored while unlocked: " .. tostring(old))
        return false
    end
    local ok = Registry:RenameKey(addon, old, new)
    if ok then registryChanged(addon) end
    return ok
end

function Lib:RefreshAnchorTarget(addon, key)
    NS:ReapplyDescendants(Registry.Id(addon, key), "parent")
end


function Lib:RefreshAnchorTargets(addon, keys)
    local ids = {}
    for _, key in ipairs(keys) do tinsert(ids, Registry.Id(addon, key)) end
    NS:ReapplyDescendantsMany(ids, "parent")
end














local sweeping = false

function Lib:RefreshMovedTargets(addon, keys)
    if sweeping then return 0 end
    sweeping = true
    local ok, res = pcall(sweepMoved, addon, keys)
    sweeping = false
    if not ok then geterrorhandler()(res) return 0 end
    return res
end

function Lib:Apply(addon, key)
    local el = Registry:Get(Registry.Id(addon, key))
    if not el then return end
    NS:ResolveElement(el)
    NS:Notify(el, "reapply")
    NS:ReapplyDescendants(el.id, "parent")
    if NS.Proxy then NS.Proxy:Refresh(el.id) end
end





function Lib:Unlock(filter) if NS.Session then NS.Session:Unlock(filter) end end
function Lib:Lock(onDone) if NS.Session then NS.Session:Lock(onDone) end end
function Lib:Toggle() if NS.Session then NS.Session:Toggle() end end
function Lib:IsUnlocked() return NS.Session and NS.Session:IsActive() or false end
function Lib:IsEnabled(addon, key) return Registry:IsEnabled(addon, key) end



function Lib.ApplyPosition(frame, pos)
    local ratio = frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
    frame:ClearAllPoints()
    frame:SetPoint(pos.point or "CENTER", UIParent, "CENTER", (pos.x or 0) / ratio, (pos.y or 0) / ratio)
end












function NS:ResetPositions(addon)
    local sess = NS.Session
    local live = sess and sess:IsActive() and not sess:IsSuspended()
    local n = 0
    for _, el in ipairs(Registry:SortedElements()) do
        if not addon or el.addon == addon then
            n = n + 1
            if live and Registry:IsInSession(sess.filter, el) then
                sess:Reset(el)
            else
                local pos = Registry:GetPos(el)
                if el.default then
                    NS.CopyPos(el.default, pos)
                else
                    wipe(pos)
                    pos.point, pos.x, pos.y = "CENTER", 0, 0
                end
                if pos.anchor then NS:ResolveElement(el) end
                NS:Notify(el, "reset")
                NS:ReapplyDescendants(el.id, "parent")
                if NS.Proxy then NS.Proxy:Refresh(el.id) end
            end
        end
    end
    return n
end





function NS:ResetCommand(rest)
    rest = (rest or ""):match("^%s*(.-)%s*$")
    local names = {}
    for name in pairs(Registry.addons) do tinsert(names, name) end
    tsort(names)
    local target
    if rest == "all" then
        target = false
    else
        for _, name in ipairs(names) do
            if strlower(name) == rest then target = name end
        end
    end
    if target == nil then
        if rest ~= "" then NS:Print(format(L["No addon named %s has registered movers."], rest)) end
        NS:Print(format(L["Usage: /mover reset all | <addon> — registered: %s"],
            #names > 0 and tconcat(names, ", ") or L["None"]))
        return
    end
    NS:Print(format(L["%d mover positions reset."], NS:ResetPositions(target or nil)))
end




local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 ~= addonName then return end
        DandersMoverDB = DandersMoverDB or {}
        applyDefaults(DandersMoverDB, NS.DEFAULTS)
        NS.db = DandersMoverDB
        Registry:Flush()

        registryChanged()
        events:UnregisterEvent("ADDON_LOADED")
    elseif event == "PLAYER_REGEN_DISABLED" then
        if NS.Session and NS.Session:IsActive() then NS.Session:Suspend() end
    elseif event == "PLAYER_REGEN_ENABLED" then
        NS:FlushPending()
        if NS.Session and NS.Session:IsSuspended() then NS.Session:Resume() end
    end
end)




SLASH_DANDERSMOVER1 = "/mover"
SlashCmdList.DANDERSMOVER = function(msg)
    local cmd, rest = strsplit(" ", strlower(msg or ""), 2)
    if cmd == "" then
        Lib:Toggle()
    elseif cmd == "unlock" then Lib:Unlock()
    elseif cmd == "lock" then Lib:Lock()
    elseif cmd == "config" then if NS.Settings then NS.Settings:Toggle() end
    elseif cmd == "reset" then NS:ResetCommand(rest)
    elseif cmd == "demo" then if NS.Demo then NS.Demo:Command(rest) end
    elseif cmd == "debug" then NS.db.debug = not NS.db.debug; NS:Print("debug " .. tostring(NS.db.debug))
    else
        NS:Print(L["Usage: /mover [unlock|lock|config|reset]"])
    end
end


_G.DandersMover = NS
