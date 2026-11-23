local addonName, NS = ...


if not NS.Lib then return end






local Sess = { active = false, suspended = false, snapshots = {}, dirty = false, selected = nil }
NS.Session = Sess

local Registry, Solver, Proxy, Grid, L = NS.Registry, NS.Solver, NS.Proxy, NS.Grid, NS.L
local Undo = LibStub("DandersUndo-1.0")
local Lib = NS.Lib
local pairs, ipairs, format, wipe, sqrt = pairs, ipairs, string.format, wipe, math.sqrt
local InCombatLockdown, UIParent, IsShiftKeyDown, IsControlKeyDown = InCombatLockdown, UIParent, IsShiftKeyDown, IsControlKeyDown
local C_Timer, debugprofilestop = C_Timer, debugprofilestop

local SCREEN_SNAP = 8

local SNAP_DISTANCE = 25

local function panel(method) if NS.Panel then NS.Panel[method](NS.Panel) end end





local function perfStart()
    return NS.db and NS.db.debug and debugprofilestop and debugprofilestop() or nil
end
local function perfLog(t0, label)
    if t0 then NS:Debug(format("PERF %s %.1fms", label, debugprofilestop() - t0)) end
end

function Sess:IsActive() return self.active end
function Sess:IsSuspended() return self.suspended end





local function apply(el, reason)
    NS:Notify(el, reason)
    NS:ReapplyDescendants(el.id, "parent")
    Proxy:RefreshAll()
    panel("Refresh")
end

local function restore(el, snap, reason)
    NS.CopyPos(snap, Registry:GetPos(el))


    NS:ResolveElement(el)
    apply(el, reason)
end

local function commit(el, before, label)
    local after = NS.CopyPos(Registry:GetPos(el))
    Sess.dirty = true
    Sess.undo:Push({
        label = format(label, el.title),
        undo = function() restore(el, before, "undo") end,
        redo = function() restore(el, after, "redo") end,
    })
end




function Sess:Unlock(filter)
    if self.active then return end
    if InCombatLockdown() then NS:Print(L["Movers cannot be unlocked in combat."]) return end
    filter = Registry:NormalizeFilter(filter)
    self.filter = filter



    wipe(NS.forcedRelevant)
    if filter and filter.keySet then
        for key in pairs(filter.keySet) do NS.forcedRelevant[Registry.Id(filter.addon, key)] = true end
    end


    wipe(self.snapshots)
    for _, el in ipairs(Registry:SortedElements()) do
        if Registry:IsInSession(filter, el) then
            self.snapshots[el.id] = NS.CopyPos(Registry:GetPos(el))
        end
    end
    self.undo = Undo:New({ limit = 100 })


    self.undo.RegisterCallback(self, "Changed", function()
        panel("Refresh")
        Proxy:RefreshLegendVerbs()
    end)
    self.dirty = false
    self.selected = nil
    self.active = true
    self.suspended = false




    local tTotal = perfStart()
    Lib.callbacks:Fire("Unlocked")
    perfLog(tTotal, "Unlocked callbacks")
    local tBuild = perfStart()
    Proxy:Build(filter, true)
    perfLog(tBuild, "Proxy:Build")
    Grid:Refresh()
    self:EnableKeyboard(true)
    perfLog(tTotal, "Unlock total (callbacks+build+grid)")


    C_Timer.After(0, function()
        if Sess.active and not Sess.suspended then
            Proxy:RefreshAll()
            Grid:Refresh()
            if NS.Panel then NS.Panel:Refresh() end
        end
    end)
end




function Sess:Lock(onDone)
    if not self.active then
        if onDone then onDone(true) end
        return
    end


    local prev = self.lockDone
    if prev and onDone then
        self.lockDone = function(ended) prev(ended); onDone(ended) end
    else
        self.lockDone = onDone or prev
    end
    if not self.dirty then self:Finish("save") return end


    self.promptOpen = true
    NS.UI:ShowPopupAlert({
        title   = L["Unsaved changes"],
        message = L["You have unsaved mover changes."],
        buttons = {
            { label = L["Save"],    onClick = function() Sess.promptOpen = nil; Sess:Finish("save") end },
            { label = L["Cancel"],  onClick = function() Sess.promptOpen = nil; Sess:CancelLock() end },
            { label = L["Discard"], onClick = function() Sess.promptOpen = nil; Sess:Finish("discard") end },
        },
    })
end



function Sess:CancelLock()
    local cb = self.lockDone
    self.lockDone = nil
    if cb then cb(false) end
end

function Sess:Finish(mode)
    if not self.active then return end


    if self.promptOpen then
        self.promptOpen = nil
        NS.UI:DismissPopup()
    end
    local tTotal = perfStart()
    if mode == "discard" then
        for id, snap in pairs(self.snapshots) do
            local el = Registry:Get(id)
            if el then NS.CopyPos(snap, Registry:GetPos(el)) end
        end
        for id in pairs(self.snapshots) do
            local el = Registry:Get(id)
            if el then NS:Notify(el, "discard") end
        end
    end


    if self.linking then
        self.linking = nil
        Proxy:EndLinkVisual()
    end
    self:EnableKeyboard(false)
    Proxy:DismissAll()
    Grid:Hide()
    panel("Hide")
    wipe(self.snapshots)
    wipe(NS.forcedRelevant)
    self.filter = nil
    self.active, self.suspended, self.dirty, self.selected = false, false, false, nil


    if self.undo then self.undo:Clear() end
    local tLocked = perfStart()
    Lib.callbacks:Fire("Locked")
    perfLog(tLocked, "Locked callbacks")
    Lib.callbacks:Fire(mode == "discard" and "Discarded" or "Saved")
    perfLog(tTotal, "Finish total")
    local cb = self.lockDone
    self.lockDone = nil
    if cb then cb(true) end
end

function Sess:Toggle() if self.active then self:Lock() else self:Unlock() end end




function Sess:RebuildProxies()
    if not self.active or self.suspended then return end



    if self.selected and not Registry:Get(self.selected) then self.selected = nil end


    Proxy:Rebuild(self.filter)
    Grid:Refresh()
    panel("Refresh")
end






local rebuildPending = false
Lib.RegisterCallback(Sess, "RegistryChanged", function()
    if rebuildPending or not Sess.active or Sess.suspended then return end
    rebuildPending = true
    C_Timer.After(0, function()
        rebuildPending = false
        Sess:RebuildProxies()
    end)
end)

function Sess:Suspend()
    if not self.active or self.suspended then return end



    if self.linking then self:CancelLink() end
    if Proxy.EndActiveDrag then Proxy:EndActiveDrag() end
    self.suspended = true
    Proxy:GetUnlockFrame():Hide()
    Grid:Hide()
    panel("Hide")
    NS:Print(L["Movers suspended for combat."])
end

function Sess:Resume()
    if not self.active or not self.suspended then return end
    self.suspended = false
    Proxy:GetUnlockFrame():Show()
    Proxy:RefreshAll()
    Grid:Refresh()
    panel("Refresh")
end

function Sess:Select(id)
    self.selected = id
    Proxy:Highlight(id)
    panel("Refresh")
end




local function sizeOf(el)
    local w, h = Registry:GetSize(el)
    return w or 24, h or 24
end



local function visualCenter(el, pos)
    local rect = Registry:GetRect(el)
    if rect then return rect.x, rect.y end
    local w, h = sizeOf(el)
    return Solver.PointToCenter(pos.point or "CENTER", pos.x or 0, pos.y or 0, w, h)
end









local function screenHalves() return UIParent:GetWidth() / 2, UIParent:GetHeight() / 2 end




local function activeMirror(el)
    local a = Registry:GetPos(el).anchor
    if not a or not (a.mirrorX or a.mirrorY) then return nil end
    if Registry:ActiveAnchor(el) ~= a then return nil end
    return a
end



local function mirroredKids(el)
    local out
    for _, kid in ipairs(Registry:Children(el.id)) do
        local a = activeMirror(kid)
        if a and Registry:CanonicalId(a.target) == el.id then
            local w, h = Registry:GetSize(kid)
            if w then
                out = out or {}
                out[#out + 1] = { x = a.mirrorX, y = a.mirrorY, lineX = a.mirrorPosX or 0,
                                  lineY = a.mirrorPosY or 0, hw = w / 2, hh = h / 2 }
            end
        end
    end
    return out
end





local function clampForKids(kids, cx, cy, w, h)
    if not kids then return cx, cy end
    local sx, sy = screenHalves()
    for _, k in ipairs(kids) do
        if k.x then cx = Solver.MirrorClampAxis(cx, w / 2, k.hw, k.lineX, sx) end
        if k.y then cy = Solver.MirrorClampAxis(cy, h / 2, k.hh, k.lineY, sy) end
    end
    return cx, cy
end











function Sess:MirrorPartner(el)
    local a = activeMirror(el)
    if not a then return nil end
    local target = Registry:GetTarget(a.target)
    local rect = target and Registry:GetRect(target)
    if not rect then return nil end
    local partner = Registry:Get(Registry:CanonicalId(a.target))
    if not partner or partner == el then return nil end
    local ppos = Registry:GetPos(partner)
    if ppos.anchor or not Registry:IsInSession(self.filter, partner) then return nil end
    return {
        partner = partner, freeX = a.mirrorX and true or false, freeY = a.mirrorY and true or false,
        lineX = a.mirrorPosX or 0, lineY = a.mirrorPosY or 0,
        before = NS.CopyPos(ppos), startTx = rect.x, startTy = rect.y, tw = rect.w, th = rect.h,
    }
end



local function mirrorPlace(m, cx, cy, w, h)
    local sx, sy = screenHalves()
    local tx, ty = m.startTx, m.startTy
    if m.freeX then
        cx = Solver.MirrorClampAxis(cx, w / 2, m.tw / 2, m.lineX, sx)
        tx = Solver.Reflect(cx, m.lineX)
    end
    if m.freeY then
        cy = Solver.MirrorClampAxis(cy, h / 2, m.th / 2, m.lineY, sy)
        ty = Solver.Reflect(cy, m.lineY)
    end
    return cx, cy, tx, ty
end



local function placePartner(m, tx, ty, reason)
    local ppos = Registry:GetPos(m.partner)
    local nx, ny = (m.before.x or 0) + (tx - m.startTx), (m.before.y or 0) + (ty - m.startTy)
    if ppos.x == nx and ppos.y == ny then return end
    ppos.x, ppos.y = nx, ny
    NS:Notify(m.partner, reason)
    NS:ReapplyDescendants(m.partner.id, "parent")
end

local function partnerMoved(m)
    local ppos = Registry:GetPos(m.partner)
    return ppos.x ~= m.before.x or ppos.y ~= m.before.y
end




local function clampFree(el, pos)
    local rect = Registry:GetRect(el)
    if not rect then return end
    local cx, cy = Solver.ClampToScreen(rect.x, rect.y, rect.w, rect.h, UIParent:GetWidth(), UIParent:GetHeight())
    cx, cy = clampForKids(mirroredKids(el), cx, cy, rect.w, rect.h)
    pos.x, pos.y = (pos.x or 0) + (cx - rect.x), (pos.y or 0) + (cy - rect.y)
end



local function commitPair(el, before, m, label)
    local after = NS.CopyPos(Registry:GetPos(el))
    local partner, pBefore = m.partner, m.before
    local pAfter = NS.CopyPos(Registry:GetPos(partner))
    Sess.dirty = true
    Sess.undo:Push({
        label = format(label, el.title),
        undo = function() restore(partner, pBefore, "undo"); restore(el, before, "undo") end,
        redo = function() restore(partner, pAfter, "redo"); restore(el, after, "redo") end,
    })
end




local function nudgeMirrored(el, pos, before, dx, dy)
    local a = pos.anchor
    local changed = false
    if not a.mirrorX and dx ~= 0 then a.offsetX = (a.offsetX or 0) + dx; changed = true end
    if not a.mirrorY and dy ~= 0 then a.offsetY = (a.offsetY or 0) + dy; changed = true end
    local m = Sess:MirrorPartner(el)
    if m and ((m.freeX and dx ~= 0) or (m.freeY and dy ~= 0)) then
        local w, h = sizeOf(el)
        local cx = Solver.Reflect(m.startTx, m.lineX) + (m.freeX and dx or 0)
        local cy = Solver.Reflect(m.startTy, m.lineY) + (m.freeY and dy or 0)
        local _, _, tx, ty = mirrorPlace(m, cx, cy, w, h)
        placePartner(m, tx, ty, "nudge")
    end
    local pair = m and partnerMoved(m)
    if not (changed or pair) then return end
    NS:ResolveElement(el)
    if pair then apply(m.partner, "nudge") end
    apply(el, "nudge")
    if pair then commitPair(el, before, m, L["Nudge %s"]) else commit(el, before, L["Nudge %s"]) end
end

function Sess:Nudge(el, dx, dy)


    local pos = Registry:GetPos(el)
    local before = NS.CopyPos(pos)
    if activeMirror(el) then return nudgeMirrored(el, pos, before, dx, dy) end
    if pos.anchor then
        pos.anchor.offsetX = (pos.anchor.offsetX or 0) + dx
        pos.anchor.offsetY = (pos.anchor.offsetY or 0) + dy
        NS:ResolveElement(el)
    else
        pos.x, pos.y = (pos.x or 0) + dx, (pos.y or 0) + dy
        NS:Notify(el, "nudge"); clampFree(el, pos)
    end
    apply(el, "nudge")
    commit(el, before, L["Nudge %s"])
end





function Sess:SetXY(el, x, y)
    local pos = Registry:GetPos(el)
    local before = NS.CopyPos(pos)
    if pos.anchor then
        local a = pos.anchor
        local rx, ry = Solver.Readout(pos)
        if a.mirrorX then
            if x ~= rx then a.mirrorPosX = x end
        else
            a.offsetX = x
        end
        if a.mirrorY then
            if y ~= ry then a.mirrorPosY = y end
        else
            a.offsetY = y
        end
        NS:ResolveElement(el)
    else
        pos.x, pos.y = x, y
        NS:Notify(el, "nudge"); clampFree(el, pos)
    end
    apply(el, "nudge")
    commit(el, before, L["Move %s"])
end

function Sess:SetAnchorPoint(el, point)
    if el.pointLocked then return end
    local pos = Registry:GetPos(el)
    if pos.anchor or pos.point == point then return end
    local before = NS.CopyPos(pos)





    local ox, oy
    if NS.VisibleOffset then ox, oy = NS.VisibleOffset(el, pos) end
    local nx, ny
    if ox then
        local vx, vy = (pos.x or 0) + ox, (pos.y or 0) + oy
        pos.point = point
        nx, ny = NS.VisibleOffset(el, pos)
        if nx then pos.x, pos.y = vx - nx, vy - ny end
    end
    if not nx then
        pos.point = before.point
        local w, h = sizeOf(el)
        local cx, cy = Solver.PointToCenter(pos.point or "CENTER", pos.x or 0, pos.y or 0, w, h)
        pos.point = point
        pos.x, pos.y = Solver.CenterToPoint(point, cx, cy, w, h)
    end
    apply(el, "nudge")
    commit(el, before, L["Anchor point %s"])
end





local function carryFallback(pos, before, targetId)
    local fb = before.anchor and before.anchor.fallback
    if not fb or fb.target == targetId then return end
    pos.anchor.fallback = { target = fb.target, mode = fb.mode, edge = fb.edge, align = fb.align,
                            point = fb.point, relPoint = fb.relPoint,
                            offsetX = fb.offsetX, offsetY = fb.offsetY }
end

function Sess:Anchor(el, targetId, edge, align)
    if Registry:WouldCreateCycle(el.id, targetId) then
        NS:Print(L["Anchoring would create a loop."])
        return false
    end
    local pos = Registry:GetPos(el)
    local before = NS.CopyPos(pos)
    pos.anchor = { target = targetId, edge = edge, align = align, offsetX = 0, offsetY = 0 }
    carryFallback(pos, before, targetId)
    NS.RecenterRecord(el, pos)
    NS:ResolveElement(el)
    apply(el, "anchor")
    commit(el, before, L["Anchor %s"])
    return true
end




function Sess:AnchorInPlace(el, targetId)
    if Registry:WouldCreateCycle(el.id, targetId) then
        NS:Print(L["Anchoring would create a loop."])
        return
    end
    local pos = Registry:GetPos(el)
    local before = NS.CopyPos(pos)
    local childRect = Registry:GetRect(el)
    if not childRect then
        local cx, cy = visualCenter(el, pos)
        local w, h = sizeOf(el)
        childRect = { x = cx, y = cy, w = w, h = h }
    end
    local target = Registry:GetTarget(targetId)
    local targetRect = target and Registry:GetRect(target) or nil
    if not targetRect then





        pos.anchor = { target = targetId, mode = "point", point = "CENTER", relPoint = "CENTER",
                       offsetX = 0, offsetY = 0 }
    else
        local spec = Solver.AnchorInPlace(childRect, targetRect, Solver.SPACING)
        pos.anchor = { target = targetId, mode = spec.mode, edge = spec.edge, align = spec.align,
                       point = spec.point, relPoint = spec.relPoint,
                       offsetX = spec.offsetX, offsetY = spec.offsetY }
    end
    carryFallback(pos, before, targetId)
    NS.RecenterRecord(el, pos)
    NS:ResolveElement(el)
    apply(el, "anchor")
    commit(el, before, L["Anchor %s"])
end





local SPEC_FIELDS = {
    outside = { edge = true, align = true },
    point   = { point = true, relPoint = true },
}

function Sess:SetAnchorSpec(el, changes)
    local pos = Registry:GetPos(el)
    if not pos.anchor then return end
    local allowed = SPEC_FIELDS[pos.anchor.mode == "point" and "point" or "outside"]
    local any = false
    for k in pairs(changes) do
        if allowed[k] then any = true else changes[k] = nil end
    end
    if not any then return end
    local before = NS.CopyPos(pos)
    for k, v in pairs(changes) do pos.anchor[k] = v end
    NS:ResolveElement(el)
    apply(el, "anchor")
    commit(el, before, L["Anchor %s"])
end










function Sess:SetMirror(el, axis, on)
    local pos = Registry:GetPos(el)
    local a = pos.anchor
    if not a or (axis ~= "X" and axis ~= "Y") then return end
    local flag, lineKey, offKey = "mirror" .. axis, "mirrorPos" .. axis, "offset" .. axis
    on = on and true or nil
    if (a[flag] and true or nil) == on then return end
    local before = NS.CopyPos(pos)
    local target = Registry:GetTarget(a.target)
    local rect = Registry:ActiveAnchor(el) == a and target and Registry:GetRect(target) or nil
    local cx, cy = visualCenter(el, pos)
    if on then
        local line = 0
        if rect then
            line = axis == "X" and Solver.MirrorLine(cx, rect.x) or Solver.MirrorLine(cy, rect.y)
        end
        a[flag], a[lineKey] = true, line
    else
        if rect then
            local w, h = sizeOf(el)
            local ox, oy = Solver.OffsetsFor(a, w, h, rect, Solver.SPACING, cx, cy)
            a[offKey] = axis == "X" and ox or oy
        end
        a[flag], a[lineKey] = nil, nil
    end
    NS:ResolveElement(el)
    apply(el, "anchor")
    commit(el, before, L["Mirror %s"])
end














function Sess:BeginLink(el, mode)
    if not self.active or self.suspended or self.linking then return end



    if mode == "fallback" and not Registry:GetPos(el).anchor then return end
    self.linking = { id = el.id, mode = mode or "primary" }
    Proxy:BeginLinkVisual(el, self.linking.mode)
end

function Sess:EndLink(targetId)
    if not self.linking then return end


    local el = Registry:Get(self.linking.id)
    local mode = self.linking.mode
    self.linking = nil
    Proxy:EndLinkVisual()
    if not (el and targetId) then return end
    if mode == "fallback" then self:SetFallback(el, targetId)
    else self:AnchorInPlace(el, targetId) end
end

function Sess:CancelLink()
    if not self.linking then return end
    self.linking = nil
    Proxy:EndLinkVisual()
end



function Sess:SetAnchor(el, anchor)
    local pos = Registry:GetPos(el)
    local before = NS.CopyPos(pos)
    pos.anchor = anchor
    NS.RecenterRecord(el, pos)
    NS:ResolveElement(el)
    apply(el, "anchor")
    commit(el, before, L["Anchor %s"])
    return true
end

function Sess:Detach(el)
    local pos = Registry:GetPos(el)
    if not pos.anchor then return end
    local before = NS.CopyPos(pos)
    pos.anchor = nil
    apply(el, "detach")
    commit(el, before, L["Detach %s"])
end





function Sess:SetFallback(el, targetId)
    local pos = Registry:GetPos(el)
    if not pos.anchor then return end

    if targetId == pos.anchor.target then return end
    if Registry:WouldCreateCycle(el.id, targetId) then
        NS:Print(L["Anchoring would create a loop."])
        return
    end
    local before = NS.CopyPos(pos)
    local a = pos.anchor
    a.fallback = { target = targetId, mode = a.mode, edge = a.edge, align = a.align,
                   point = a.point, relPoint = a.relPoint,
                   offsetX = a.offsetX, offsetY = a.offsetY }


    NS:ResolveElement(el)
    apply(el, "fallback")
    commit(el, before, L["Backup anchor %s"])
end

function Sess:ClearFallback(el)
    local pos = Registry:GetPos(el)
    if not pos.anchor or not pos.anchor.fallback then return end
    local before = NS.CopyPos(pos)
    pos.anchor.fallback = nil
    apply(el, "fallback")
    commit(el, before, L["Clear backup %s"])
end

function Sess:Center(el)
    local pos = Registry:GetPos(el)
    local before = NS.CopyPos(pos)

    local cx, cy = visualCenter(el, pos)
    pos.anchor = nil
    pos.x, pos.y = (pos.x or 0) - cx, (pos.y or 0) - cy
    apply(el, "center")
    commit(el, before, L["Center %s"])
end

function Sess:Reset(el)
    if not el.default then return self:Center(el) end
    local pos = Registry:GetPos(el)
    local before = NS.CopyPos(pos)
    NS.CopyPos(el.default, pos)
    if pos.anchor then NS:ResolveElement(el) end
    apply(el, "reset")
    commit(el, before, L["Reset %s"])
end






function Sess:CopyToTwin(el)
    local twin = el.twin and Registry:Get(el.twin)
    if not twin then return end
    local dst = Registry:GetPos(twin)
    local before = NS.CopyPos(dst)
    NS.CopyPos(Registry:GetPos(el), dst)
    if dst.anchor and Registry:WouldCreateCycle(twin.id, dst.anchor.target) then dst.anchor = nil end

    if dst.anchor and dst.anchor.fallback and Registry:WouldCreateCycle(twin.id, dst.anchor.fallback.target) then
        dst.anchor.fallback = nil
    end
    if dst.anchor then NS:ResolveElement(twin) end
    apply(twin, "copy")
    commit(twin, before, L["Copy to %s"])
end



function Sess:Undo()
    if not self.undo then return end
    local label = self.undo:Peek()
    if self.undo:Undo() and label then
        Proxy:ShowToast(format(L["Undid: %s"], label))
    end
end

function Sess:Redo()
    if not self.undo then return end
    local label = self.undo:PeekRedo()
    if self.undo:Redo() and label then
        Proxy:ShowToast(format(L["Redid: %s"], label))
    end
end




function Sess:BeginDrag(el)
    local pos = Registry:GetPos(el)
    self.dragBefore = NS.CopyPos(pos)
    self.dragStartPos = NS.CopyPos(pos)
    self.dragStartCx, self.dragStartCy = visualCenter(el, pos)







    self.mirror = pos.anchor and self:MirrorPartner(el) or nil
    local m = self.mirror
    if pos.anchor then
        local a = pos.anchor
        self.tether = { target = a.target,
                        spec = { mode = a.mode, edge = a.edge, align = a.align,
                                 point = a.point, relPoint = a.relPoint },
                        homeX = self.dragStartCx, homeY = self.dragStartCy,
                        freeX = m and m.freeX or false, freeY = m and m.freeY or false,
                        state = "held", strain = 0, snapped = false }
    else
        self.tether = nil
    end


    self.mirrorKids = mirroredKids(el)
end

function Sess:DragTo(el, cx, cy)
    local db = NS.db
    local w, h = sizeOf(el)



    local zone
    if db.snapToFrames and #Proxy.dragZones > 0 then
        zone = Solver.NearestZone(cx, cy, w, h, Proxy.dragZones, db.snapDistance or SNAP_DISTANCE)
    end
    if zone then
        cx, cy = zone.x, zone.y
        Grid:HidePreview()
    else



        local lineX, lineY
        if db.snapToGrid then cx, cy, lineX, lineY = Solver.SnapRectToGrid(cx, cy, w, h, db.gridSize) end
        if db.snapToScreen then
            local sx, sy, lx, ly
            cx, cy, sx, sy, lx, ly = Solver.SnapToScreen({ x = cx, y = cy, w = w, h = h }, UIParent:GetWidth(), UIParent:GetHeight(), SCREEN_SNAP)
            if sx then lineX = lx end
            if sy then lineY = ly end
        end
        if lineX or lineY then Grid:ShowPreview(lineX, lineY) else Grid:HidePreview() end
    end





    if zone then
        cx, cy = NS.KeepOnScreen(cx, cy, w, h)
    else
        cx, cy = Solver.ClampToScreen(cx, cy, w, h, UIParent:GetWidth(), UIParent:GetHeight())

        cx, cy = clampForKids(self.mirrorKids, cx, cy, w, h)
        local m = self.mirror
        if m and not (self.tether and self.tether.snapped) then
            cx, cy = mirrorPlace(m, cx, cy, w, h)
        end
    end
    Grid:ShowMeasure(cx, cy, w, h)




    local t = self.tether
    if t and not t.snapped then
        local ddx = t.freeX and 0 or (cx - t.homeX)
        local ddy = t.freeY and 0 or (cy - t.homeY)
        local dist = sqrt(ddx ^ 2 + ddy ^ 2)
        local snapR = db.snapDistance or SNAP_DISTANCE
        t.state = Solver.TetherState(dist, snapR)
        t.strain = Solver.TetherStrain(dist, snapR)
        if t.state == "snapped" then
            t.snapped = true
            Proxy:SnapTether(el)
        end
    end
    local pos = Registry:GetPos(el)
    pos.anchor = nil
    pos.x, pos.y = Solver.DragDelta(self.dragStartPos, self.dragStartCx, self.dragStartCy, cx, cy)




    local m = self.mirror
    if m then
        if zone or (t and t.snapped) then
            placePartner(m, m.startTx, m.startTy, "drag")
        else
            placePartner(m, m.freeX and Solver.Reflect(cx, m.lineX) or m.startTx,
                            m.freeY and Solver.Reflect(cy, m.lineY) or m.startTy, "drag")
        end
    end
    NS:Notify(el, "drag")
    NS:ReapplyDescendants(el.id, "parent")
    Proxy:RefreshAll()
    return cx, cy, zone
end

function Sess:EndDrag(el, cx, cy, zone)
    local before = self.dragBefore or NS.CopyPos(Registry:GetPos(el))
    local tether = self.tether
    local m = self.mirror
    self.dragBefore, self.dragStartPos, self.dragStartCx, self.dragStartCy = nil, nil, nil, nil
    self.tether, self.mirror, self.mirrorKids = nil, nil, nil
    local pos = Registry:GetPos(el)
    if zone and Registry:WouldCreateCycle(el.id, zone.target) then zone = nil end






    if zone and not Registry:IsTargetAvailable(Registry:GetTarget(zone.target)) then zone = nil end


    local keepPartner = m and not zone and before.anchor and not (tether and tether.snapped)
    if m and not keepPartner and partnerMoved(m) then
        NS.CopyPos(m.before, Registry:GetPos(m.partner))
        apply(m.partner, "reapply")
    end
    if zone then
        pos.anchor = { target = zone.target, edge = zone.edge, align = zone.align, offsetX = 0, offsetY = 0 }
        carryFallback(pos, before, zone.target)
        pos.point = "CENTER"
        NS:ResolveElement(el)
    elseif before.anchor and not (tether and tether.snapped) then




        NS.CopyPos(before, pos)
        NS:ResolveElement(el)


        if keepPartner and partnerMoved(m) then
            apply(m.partner, "drag")
            apply(el, "drag")
            commitPair(el, before, m, L["Move %s"])
            self:Select(el.id)
            return
        end
        apply(el, "reapply")
        self:Select(el.id)
        return
    end
    apply(el, zone and "anchor" or "drag")
    local label = zone and L["Anchor %s"] or (before.anchor and L["Detach %s"] or L["Move %s"])



    if not zone and before.anchor and before.anchor.fallback then
        Proxy:ShowToast(L["Detached — backup anchor cleared"])
    end
    commit(el, before, label)
    self:Select(el.id)
end











local ARROWS = { UP = { 0, 1 }, DOWN = { 0, -1 }, LEFT = { -1, 0 }, RIGHT = { 1, 0 } }

function Sess:EnableKeyboard(on)
    local f = Proxy:GetUnlockFrame()
    f:EnableKeyboard(on)
    if not on then f:SetScript("OnKeyDown", nil) return end
    f:SetScript("OnKeyDown", function(frame, key)
        local handled = false
        if key == "ESCAPE" then





            if NS.UI:DismissPopup() then
                if Sess.promptOpen then Sess:CancelLock() end
                Sess.promptOpen = nil
            elseif Sess.linking then Sess:CancelLink()
            elseif Sess.selected then Sess:Select(nil)
            else Sess:Lock() end
            handled = true
        elseif ARROWS[key] and NS.db.keyboardNudge and Sess.selected then
            local el = Registry:Get(Sess.selected)
            if el then
                local step = Solver.NudgeStep(IsShiftKeyDown(), IsControlKeyDown())
                Sess:Nudge(el, ARROWS[key][1] * step, ARROWS[key][2] * step)
                handled = true
            end
        elseif IsControlKeyDown() and key == "Z" then Sess:Undo(); handled = true
        elseif IsControlKeyDown() and key == "Y" then Sess:Redo(); handled = true
        end
        frame:SetPropagateKeyboardInput(not handled)
    end)
end
