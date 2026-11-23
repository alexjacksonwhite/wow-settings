local addonName, NS = ...




















local MAJOR, MINOR = "DandersMover-1.0", 9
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
    settingsSection = "general",
    addons = {},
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
                       offsetX = src.anchor.offsetX, offsetY = src.anchor.offsetY,


                       mirrorX = src.anchor.mirrorX or nil, mirrorY = src.anchor.mirrorY or nil,
                       mirrorPosX = src.anchor.mirrorPosX, mirrorPosY = src.anchor.mirrorPosY }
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
    if InCombatLockdown() and Registry:IsSecure(el) then
        NS.pending[el.id] = reason
        return false
    end
    local pos = Registry:GetPos(el)

    if el.recordBroken then return false end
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







function NS.RecenterRecord(el, pos)
    local point = pos.point or "CENTER"
    if point ~= "CENTER" then
        local w, h = Registry:GetSize(el)
        if not w then return end
        pos.x, pos.y = Solver.PointToCenter(point, pos.x or 0, pos.y or 0, w, h)
    end
    pos.point = "CENTER"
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



    if a.mirrorX or a.mirrorY then
        local ox, oy = Solver.OffsetsFor(a, w, h, rect, Solver.SPACING, cx, cy)
        if a.mirrorX then a.offsetX = ox end
        if a.mirrorY then a.offsetY = oy end
    end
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








local function namesSecret(err)
    return type(err) == "string" and err:find("secret", 1, true) ~= nil
end


local function reportOnce(obj, err)
    if namesSecret(err) or obj.watchReported then return end
    obj.watchReported = true
    _G.geterrorhandler()(err)
end



local function failWatch(obj, err)
    if namesSecret(err) then return end
    reportOnce(obj, err)
    obj.watchFailed = true
    local partner = obj.element
    if not partner then
        local t = Registry:GetTarget(obj.id)
        if t and t.element == obj then partner = t end
    end
    if partner then partner.watchFailed, partner.watchReported = true, true end
end



local function resolveForPass(el)
    if el.watchFailed then return false end
    if not Registry:IsWatched(el) then return NS:ResolveElement(el) end
    local ok, res = pcall(NS.ResolveElement, NS, el)
    if ok then return res end
    reportOnce(el, res)
    return false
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
        if el and resolveForPass(el) then NS:Notify(el, reason or "parent") end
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



local SKIP_RECT = {}


local function sweepIds(ids, measure)
    local n = 0
    for _, id in ipairs(ids) do
        local target = Registry:GetTarget(id)
        if target then
            local r = measure(target)
            if r ~= SKIP_RECT and movedSince(target.id, r) then
                n = n + 1
                movedIds[n] = target.id
            end
        end
    end
    for i = n + 1, #movedIds do movedIds[i] = nil end
    if n == 0 then return 0 end
















    for i = 1, n do
        local el = Registry:Get(movedIds[i])
        if el and resolveForPass(el) then
            NS:Notify(el, "reapply")
        end
    end
    NS:ReapplyDescendantsMany(movedIds, "parent")














    if NS.Proxy then NS.Proxy:SyncMany(movedIds) end
    refreshSessionPanel()














    for _, id in ipairs(ids) do
        local target = Registry:GetTarget(id)
        if target then
            local r = measure(target)
            if r ~= SKIP_RECT then stampRect(target.id, r) end
        end
    end
    return n
end


local keyIds = {}

local function sweepMoved(addon, keys)
    local n = 0
    for _, key in ipairs(keys) do
        n = n + 1
        keyIds[n] = Registry.Id(addon, key)
    end
    for i = n + 1, #keyIds do keyIds[i] = nil end
    return sweepIds(keyIds, targetRect)
end













local function registryChanged(addon, key)
    Lib.callbacks:Fire("RegistryChanged", addon, key)
end


local Watcher = {}
NS.Watcher = Watcher











local function newRecord(default)
    if default then return NS.CopyPos(default) end
    return { point = "CENTER", x = 0, y = 0 }
end

local function expandDef(def)
    if type(def) ~= "table" then return def end
    local usesDb = def.db ~= nil or def.dbKey ~= nil
    if not usesDb and def.onChanged ~= nil then return def end

    local copy = {}
    for k, v in pairs(def) do copy[k] = v end
    if usesDb then
        local db, dbKey, default = def.db, def.dbKey, def.default
        if db == nil or dbKey == nil then error("DandersMover: db and dbKey must be given together", 3) end
        if type(db) ~= "table" then error("DandersMover: db must be a table", 3) end
        if type(dbKey) ~= "string" and type(dbKey) ~= "number" then
            error("DandersMover: dbKey must be a string or a number", 3)
        end
        if def.getPos ~= nil then error("DandersMover: give either getPos or db + dbKey, not both", 3) end
        if default ~= nil and type(default) ~= "table" then error("DandersMover: default must be a table", 3) end
        copy.db, copy.dbKey = nil, nil
        copy.getPos = function()
            local record = db[dbKey]
            if record == nil then
                record = newRecord(default)
                db[dbKey] = record
            end
            return record
        end
    end
    if def.onChanged == nil then
        copy.onChanged = function(pos)
            local frame = Registry:GetFrame(copy)
            if frame then Lib.ApplyPosition(frame, pos) end
        end
    end
    return copy
end

function Lib:RegisterAddon(name, info)
    Registry:RegisterAddon(name, info)
    registryChanged(name)
    Watcher:Evaluate()
end
function Lib:Register(addon, key, def)
    local expanded = expandDef(def)
    local el = Registry:Register(addon, key, expanded)

    if expanded ~= def and def.db ~= nil then expanded.getPos() end
    registryChanged(addon, key)
    Watcher:Registered(el, true)
    return el
end
function Lib:RegisterAnchorTarget(addon, key, def)
    local target = Registry:RegisterAnchorTarget(addon, key, def)
    registryChanged(addon, key)
    Watcher:Registered(target, false)
    return target
end
function Lib:Unregister(addon, key)
    local id = Registry.Id(addon, key)
    Registry:Unregister(addon, key)
    NS.lastRect[id] = nil
    if NS.Proxy then NS.Proxy:Remove(id) end
    registryChanged(addon, key)
    if Watcher.ticker then Watcher:Evaluate() end
end
function Lib:UnregisterAddon(addon)
    Registry:UnregisterAddon(addon)
    local prefix = addon .. ":"
    for id in pairs(NS.lastRect) do
        if id:sub(1, #prefix) == prefix then NS.lastRect[id] = nil end
    end
    if NS.Proxy then NS.Proxy:RemoveAddon(addon) end
    registryChanged(addon)
    if Watcher.ticker then Watcher:Evaluate() end
end




function Lib:RenameKey(addon, old, new)
    if Lib:IsUnlocked() then
        if NS.db and NS.db.debug then NS:Debug("RenameKey ignored while unlocked: " .. tostring(old)) end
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























local function liveSessionFor(el)
    local sess = NS.Session
    if sess and sess:IsActive() and not sess:IsSuspended()
        and Registry:IsInSession(sess.filter, el) then
        return sess
    end
    return nil
end

local function applyScripted(el, reason)
    NS:Notify(el, reason)
    NS:ReapplyDescendants(el.id, "parent")
    if NS.Proxy then NS.Proxy:Refresh(el.id) end
end

function Lib:Detach(addon, key)
    local el = Registry:Get(Registry.Id(addon, key))
    if not el then return false end
    local sess = liveSessionFor(el)
    if sess then
        sess:Detach(el)
        return true
    end
    local pos = Registry:GetPos(el)
    if not pos.anchor then return true end

    pos.anchor = nil
    applyScripted(el, "detach")
    return true
end

function Lib:SetAnchor(addon, key, spec)
    if spec == nil then return Lib:Detach(addon, key) end
    local el = Registry:Get(Registry.Id(addon, key))
    if not el then return false end
    if type(spec) ~= "table" or type(spec.target) ~= "string" then return false end
    if Registry:WouldCreateCycle(el.id, spec.target) then return false end
    local fb = spec.fallback
    if fb and (type(fb.target) ~= "string" or Registry:WouldCreateCycle(el.id, fb.target)) then
        return false
    end
    local anchor = NS.CopyPos({ anchor = spec }).anchor
    anchor.offsetX, anchor.offsetY = anchor.offsetX or 0, anchor.offsetY or 0
    if anchor.fallback then
        anchor.fallback.offsetX = anchor.fallback.offsetX or 0
        anchor.fallback.offsetY = anchor.fallback.offsetY or 0
    end
    local sess = liveSessionFor(el)
    if sess then return sess:SetAnchor(el, anchor) end
    local pos = Registry:GetPos(el)
    pos.anchor = anchor
    NS.RecenterRecord(el, pos)
    NS:ResolveElement(el)
    applyScripted(el, "anchor")
    return true
end



function Lib.ApplyPosition(frame, pos)
    local ratio = frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
    frame:ClearAllPoints()
    frame:SetPoint(pos.point or "CENTER", UIParent, "CENTER", (pos.x or 0) / ratio, (pos.y or 0) / ratio)
end




















local TICK_SECONDS = 0.2
local RATIO_EPSILON = 0.001

Watcher.ticker = nil
Watcher.loggedIn = (IsLoggedIn and IsLoggedIn()) and true or false
Watcher.flushScheduled = false
Watcher.stats = { measured = 0, ticks = 0, lastMs = 0, maxMs = 0 }

local function isSecret(v) return issecretvalue and issecretvalue(v) end



local function checkedRect(target)
    if issecretvalue and not target.getRect then
        local f = Registry:GetFrame(target)
        if f then
            local cx, cy = f:GetCenter()
            local w, h = f:GetSize()
            if isSecret(cx) or isSecret(cy) or isSecret(w) or isSecret(h)
                or isSecret(f:GetEffectiveScale()) then
                return SKIP_RECT
            end
        end
    end
    local r = targetRect(target)
    if not r then return nil end
    if type(r) ~= "table" then error("DandersMover: getRect for " .. target.id .. " must return a table", 0) end
    if isSecret(r.x) or isSecret(r.y) or isSecret(r.w) or isSecret(r.h) then return SKIP_RECT end
    if type(r.x) ~= "number" or type(r.y) ~= "number" or type(r.w) ~= "number" or type(r.h) ~= "number" then
        error("DandersMover: rect for " .. target.id .. " needs numeric x, y, w and h", 0)
    end
    return r
end

local function watchMeasure(target)
    if target.watchFailed then return SKIP_RECT end
    local ok, r = pcall(checkedRect, target)
    if ok then return r end
    failWatch(target, r)
    return SKIP_RECT
end




local frameState = setmetatable({}, { __mode = "k" })

local function readFrame(el)
    local f = Registry:GetFrame(el)
    if not f then return nil end
    local scale, uiScale = f:GetEffectiveScale(), UIParent:GetEffectiveScale()
    if isSecret(scale) or isSecret(uiScale) then return SKIP_RECT end
    return f, scale / uiScale
end




local function frameChanged(el)
    local ok, f, ratio = pcall(readFrame, el)
    if not ok then failWatch(el, f) return false end
    if f == SKIP_RECT then return false end
    local state = frameState[el]
    if not state then
        frameState[el] = { frame = f, ratio = ratio }
        return false
    end
    local changed = false
    if f ~= state.frame then
        changed = f ~= nil
    elseif f and abs(ratio - state.ratio) > RATIO_EPSILON then
        changed = true
    end
    state.frame, state.ratio = f, ratio
    return changed
end


local needs, measureIds, applyList = {}, {}, {}

local function collectMeasured()
    wipe(needs)


    for _, el in pairs(Registry.elements) do
        local pos = Registry:GetPos(el)
        local a = pos.anchor
        if not el.recordBroken and type(a) == "table" then
            if a.target ~= nil then needs[a.target] = true end
            local fb = a.fallback
            if type(fb) == "table" and fb.target ~= nil then needs[fb.target] = true end

            if Registry:IsWatched(el) then needs[el.id] = true end
        end
    end


    if Lib:IsUnlocked() then
        for id, target in pairs(Registry.targets) do
            if Registry:IsWatched(target) then needs[id] = true end
        end
    end
    local n = 0
    for id in pairs(needs) do
        local target = Registry:GetTarget(id)
        if target and not target.watchFailed and Registry:IsWatched(target) then
            n = n + 1
            measureIds[n] = id
        end
    end
    for i = n + 1, #measureIds do measureIds[i] = nil end
    return n
end

local function tickBody()
    if NS.Proxy and NS.Proxy:IsDragging() then return false end



    local nApply = 0
    for _, el in pairs(Registry.elements) do
        if not el.watchFailed and Registry:IsWatched(el) and frameChanged(el) then
            nApply = nApply + 1
            applyList[nApply] = el
        end
    end
    for i = nApply + 1, #applyList do applyList[i] = nil end
    for i = 1, nApply do
        local el = applyList[i]
        if Registry:Get(el.id) == el then
            local ok, err = pcall(Lib.Apply, Lib, el.addon, el.key)
            if not ok then reportOnce(el, err) end
        end
    end

    local n = collectMeasured()
    Watcher.stats.measured = n
    if n > 0 then
        sweeping = true
        local ok, err = pcall(sweepIds, measureIds, watchMeasure)
        sweeping = false
        if not ok then error(err, 0) end
    end
    return true
end


local reportedTickErrors = {}

local function reportTickError(err)
    local msg = tostring(err)
    if namesSecret(msg) or reportedTickErrors[msg] then return end
    reportedTickErrors[msg] = true
    _G.geterrorhandler()(err)
end

local function anyWatched()
    for _, el in pairs(Registry.elements) do
        if not el.watchFailed and Registry:IsWatched(el) then return true end
    end
    for _, target in pairs(Registry.targets) do
        if not target.watchFailed and Registry:IsWatched(target) then return true end
    end
    return false
end



local function applyPass(els)
    if #els == 0 then return end
    local ids = {}
    for i, el in ipairs(els) do ids[i] = el.id end
    local function parentOf(id)
        local ok, parent = pcall(NS.ParentOf, NS, id)
        return ok and parent or nil
    end

    Registry:BeginCanonMemo()
    local ok, order = pcall(Solver.ResolutionOrder, ids, parentOf)
    Registry:EndCanonMemo()
    if not ok then error(order, 0) end
    for _, id in ipairs(order) do
        local el = Registry:Get(id)
        if el and not el.watchFailed then


            frameChanged(el)
            resolveForPass(el)
            NS:Notify(el, "reapply")
        end
    end
    NS:ReapplyDescendantsMany(order, "parent")
    if NS.Proxy then NS.Proxy:SyncMany(order) end
end

local function guardedApplyPass(els)
    local ok, err = pcall(applyPass, els)
    if not ok then reportTickError(err) end
end

function Watcher:Start()
    if self.ticker or not self.loggedIn then return end
    local timer = C_Timer
    if not (timer and timer.NewTicker) then return end
    self.ticker = timer.NewTicker(TICK_SECONDS, function() Watcher:Tick() end)
end

function Watcher:Stop()
    if self.ticker then self.ticker:Cancel() end
    self.ticker = nil
end

function Watcher:Evaluate()
    if not self.loggedIn then return end
    if anyWatched() then self:Start() else self:Stop() end
end



local pendingApply = {}

local function requestFlush()
    if Watcher.flushScheduled then return end
    local timer = C_Timer
    if not (timer and timer.After) then return end
    Watcher.flushScheduled = true
    timer.After(0, function() Watcher:Flush() end)
end

function Watcher:Flush()
    self.flushScheduled = false
    local els = {}
    for el in pairs(pendingApply) do
        pendingApply[el] = nil
        if Registry:Get(el.id) == el and not el.watchFailed and Registry:IsWatched(el) then
            tinsert(els, el)
        end
    end
    guardedApplyPass(els)
end



function Watcher:Registered(obj, isElement)
    if not self.loggedIn or not obj or not Registry:IsWatched(obj) then return end
    if isElement then
        pendingApply[obj] = true
        requestFlush()
    end
    self:Start()
end

function Watcher:OnLogin()
    self.loggedIn = true
    local els = {}
    for _, el in pairs(Registry.elements) do
        if not el.watchFailed and Registry:IsWatched(el) then tinsert(els, el) end
    end
    guardedApplyPass(els)
    self:Evaluate()
end



function Watcher:OnRegistryFlushed()
    if not self.loggedIn then return end
    for _, el in pairs(Registry.elements) do
        if not el.watchFailed and Registry:IsWatched(el) then pendingApply[el] = true end
    end
    requestFlush()
    self:Evaluate()
end

function Watcher:Tick()
    if sweeping then return end
    local clock = debugprofilestop
    local started = clock and clock()
    local ok, ran = pcall(tickBody)
    if not ok then reportTickError(ran) end
    if ok and not ran then return end
    local stats = self.stats
    stats.ticks = stats.ticks + 1
    if started then
        stats.lastMs = clock() - started
        if stats.lastMs > stats.maxMs then stats.maxMs = stats.lastMs end
    end
    if self.ticker and not anyWatched() then self:Stop() end
end





function Lib:GetWatcherStats()
    local watched = 0
    for _, el in pairs(Registry.elements) do
        if Registry:IsWatched(el) then watched = watched + 1 end
    end
    for id, target in pairs(Registry.targets) do
        if not Registry:Get(id) and Registry:IsWatched(target) then watched = watched + 1 end
    end
    local stats = Watcher.stats
    return { running = Watcher.ticker ~= nil, watched = watched, measured = stats.measured,
             ticks = stats.ticks, lastMs = stats.lastMs, maxMs = stats.maxMs }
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
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 ~= addonName then return end
        DandersMoverDB = DandersMoverDB or {}
        applyDefaults(DandersMoverDB, NS.DEFAULTS)
        NS.db = DandersMoverDB
        Registry:Flush()

        registryChanged()
        Watcher:OnRegistryFlushed()
        events:UnregisterEvent("ADDON_LOADED")
    elseif event == "PLAYER_LOGIN" then
        Watcher:OnLogin()
        events:UnregisterEvent("PLAYER_LOGIN")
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
    elseif cmd == "debug" then NS.db.debug = not NS.db.debug; NS:Print("debug " .. tostring(NS.db.debug))
    else
        NS:Print(L["Usage: /mover [unlock|lock|config|reset]"])
    end
end


_G.DandersMover = NS
