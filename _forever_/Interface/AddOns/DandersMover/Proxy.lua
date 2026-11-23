local addonName, NS = ...


if not NS.Lib then return end







local P = { proxies = {}, zones = {}, zoneCount = 0, dragZones = {},
            tethers = {}, tetherGlows = {}, tetherCount = 0 }
NS.Proxy = P

local Registry, Solver, UI, L = NS.Registry, NS.Solver, NS.UI, NS.L
local CreateFrame, UIParent, GetCursorPosition, C_Timer, GetTime = CreateFrame, UIParent, GetCursorPosition, C_Timer, GetTime
local IsShiftKeyDown, IsControlKeyDown, IsAltKeyDown = IsShiftKeyDown, IsControlKeyDown, IsAltKeyDown
local pairs, ipairs, format, sqrt, max, abs, tsort = pairs, ipairs, string.format, math.sqrt, math.max, math.abs, table.sort

local MEDIA = "Interface\\AddOns\\DandersMover\\Media\\"
local DEFAULT_ICON = MEDIA .. "DF_Icon"





local LINK_ICON = MEDIA .. "link"
local DOT_ICON = MEDIA .. "dot"
local RING_ICON = MEDIA .. "ring"






local C_FREE = UI:GetAccent() or UI.Colors.accent
local C_ANCHORED = UI.Colors.anchored
local C_ROOT = UI.Colors.anchorRoot
local C_MUTED = UI.Colors.textDim
local C_BODY = UI.Colors.panel
local C_OUTLINE = UI.Colors.border
local PAD, GAP, TIGHT = UI.Space.section, UI.RowGap, UI.RowGapTight
local DOT, DOT_RING = 9, 11

local PROXIMITY = 100
local MIN_PROXY = 24



local EDGE_W = 3
local ICON_SZ, LINK_SZ = 16, 12
local INSET, ITEM = 4, 4


local BODY_ALPHA = 0.95









local OPACITY_MIN, OPACITY_MAX, OPACITY_FALLBACK = 0.1, 1, 0.5
local HOVER_LIFT = 0.15

local function slabFillAlpha(hovered)
    local a = NS.db and NS.db.moverOpacity
    if type(a) ~= "number" then a = OPACITY_FALLBACK end
    if a < OPACITY_MIN then a = OPACITY_MIN elseif a > OPACITY_MAX then a = OPACITY_MAX end
    if hovered then a = a + HOVER_LIFT; if a > 1 then a = 1 end end
    return a
end
local WEIGHT, SEL_WEIGHT = 1, 1





local PIN_ALPHA = 0.4




local NO_COORDS_H, NO_COORDS_W, NO_DOT_W, TITLE_ONLY_W = 28, 120, 80, 60



local C_ZONE = UI.Colors.accent
local C_ZONE_OCCUPIED = UI.Colors.danger
local C_ZONE_HOVER = { r = 1, g = 1, b = 1 }
local ZONE_WEIGHT, ZONE_HOVER_WEIGHT = 1, 2
local TAG_PAD = 3




local FADE_IN, FADE_OUT, STAGGER = 0.45, 0.4, 0.035







local OVERLAY_LEVEL = 100
local ZONE_DASH_W = 3
local DASH_H, DASH_V = MEDIA .. "dash_h", MEDIA .. "dash_v"




function P:GetUnlockFrame()
    if self.unlockFrame then return self.unlockFrame end
    local f = CreateFrame("Frame", "DandersMoverUnlockFrame", UIParent)
    f:SetAllPoints(UIParent)
    f:SetFrameStrata("HIGH")
    f:SetFrameLevel(OVERLAY_LEVEL)













    f:SetScript("OnEvent", function(_, event, key, down)



        if event == "GLOBAL_MOUSE_DOWN" then
            P.altDown = {}
            P:SetPeek(false)
            return
        end
        if key ~= "LALT" and key ~= "RALT" then return end
        P.altDown[key] = (down == 1 or down == true) or nil
        P:SetPeek(next(P.altDown) ~= nil)
    end)
    f:Hide()
    UI:AddFontRoot(f)
    self.unlockFrame = f
    return f
end





local PEEK_ALPHA = 0.1
P.altDown = {}

function P:SetPeek(on)
    on = on and true or false
    if on then
        for _, b in pairs(self.proxies) do if b.dragging then return end end
    end
    if self.peeking == on then return end
    self.peeking = on
    NS.Fx.FadeTo(self:GetUnlockFrame(), on and PEEK_ALPHA or 1, 0.1)
    self:WatchPeek(on)
end










local PEEK_POLL = 0.2

function P:WatchPeek(on)
    if self.peekTicker then
        self.peekTicker:Cancel()
        self.peekTicker = nil
    end
    if not on or not (C_Timer and C_Timer.NewTicker) then return end
    self.peekTicker = C_Timer.NewTicker(PEEK_POLL, function()
        if not IsAltKeyDown() then
            P.altDown = {}
            P:SetPeek(false)
        end
    end)
end

function P:CursorPos()
    local x, y = GetCursorPosition()
    local s = UIParent:GetEffectiveScale()
    local ux, uy = UIParent:GetCenter()
    return x / s - ux, y / s - uy
end




local function onDragStart(self)
    local el = self.element
    local cx, cy = P:CursorPos()
    local pcx, pcy = self:GetCenter()
    local ux, uy = UIParent:GetCenter()
    self.grabX, self.grabY = cx - (pcx - ux), cy - (pcy - uy)
    self.startX, self.startY = pcx - ux, pcy - uy


    self.lastX, self.lastY, self.lastZone = self.startX, self.startY, nil
    self.dragging = true
    UI:HideTooltip()
    NS.Session.selected = el.id
    P:Highlight(el.id)





    if NS.Panel then NS.Panel:HideFollowing() end
    NS.Session:BeginDrag(el)
    P:ShowZones(el)
    self:SetScript("OnUpdate", function(s)
        local mx, my = P:CursorPos()
        local nx, ny = mx - s.grabX, my - s.grabY



        local shift, ctrl = IsShiftKeyDown(), IsControlKeyDown()
        if shift and not ctrl then ny = s.startY elseif ctrl and not shift then nx = s.startX end

        NS.Grid:SetAxisLock(shift and not ctrl, ctrl and not shift)
        local fx, fy, zone = NS.Session:DragTo(el, nx, ny)
        s:ClearAllPoints(); s:SetPoint("CENTER", UIParent, "CENTER", fx, fy)


        local rx, ry = Solver.Readout(Registry:GetPos(el))
        s.coords:SetText(format("%d, %d", rx, ry))
        P:UpdateZones(fx, fy, zone)
        P:UpdateLegendDodge(fx, fy, s:GetWidth() or 0, s:GetHeight() or 0)


        P:UpdateTethers()
        s.lastX, s.lastY, s.lastZone = fx, fy, zone
    end)
end

local function onDragStop(self)
    if not self.dragging then return end
    self.dragging = false
    self:SetScript("OnUpdate", nil)
    P:HideZones()
    P:ClearLegendDodge()
    NS.Grid:HidePreview()
    NS.Grid:HideMeasure()
    NS.Grid:SetAxisLock(false, false)
    NS.Session:EndDrag(self.element, self.lastX, self.lastY, self.lastZone)
end








local function onClick(self)
    P:ClickSelect()
end










local CYCLE_MOVE, CYCLE_TIMEOUT = 10, 2
local cycle = { x = nil, y = nil, at = 0, index = 0 }



local function hitsAt(x, y)
    local out = {}
    local ux, uy = UIParent:GetCenter()
    for _, b in pairs(P.proxies) do
        if b:IsShown() then
            local cx, cy = b:GetCenter()
            if cx then
                cx, cy = cx - ux, cy - uy
                local hw, hh = (b:GetWidth() or 0) / 2, (b:GetHeight() or 0) / 2
                if x >= cx - hw and x <= cx + hw and y >= cy - hh and y <= cy + hh then
                    out[#out + 1] = b
                end
            end
        end
    end
    tsort(out, function(a, b)
        local la, lb = a:GetFrameLevel() or 0, b:GetFrameLevel() or 0
        if la ~= lb then return la > lb end
        return (a.createIndex or 0) > (b.createIndex or 0)
    end)
    return out
end

function P:ClickSelect()
    local x, y = self:CursorPos()
    local hits = hitsAt(x, y)
    if #hits == 0 then return end
    local now = GetTime and GetTime() or 0
    local same = cycle.x ~= nil
        and abs(x - cycle.x) <= CYCLE_MOVE and abs(y - cycle.y) <= CYCLE_MOVE
        and (now - cycle.at) <= CYCLE_TIMEOUT
    if same then cycle.index = cycle.index % #hits + 1 else cycle.index = 1 end
    cycle.x, cycle.y, cycle.at = x, y, now
    NS.Session:Select(hits[cycle.index].element.id)
end





local function layout(b, anchored)
    local w = b:GetWidth() or 0
    local h = b:GetHeight() or 0
    local titleOnly = w < TITLE_ONLY_W
    local showDot = not titleOnly and w >= NO_DOT_W
    local showCoords = not titleOnly and w >= NO_COORDS_W and h >= NO_COORDS_H
    local showLink = anchored and not titleOnly






    if b.layoutTitle ~= b.element.title then b.title:SetText(b.element.title) end
    if not titleOnly then


        local titleW
        if b.title.GetUnboundedStringWidth then titleW = b.title:GetUnboundedStringWidth() end
        titleW = titleW or b.title:GetStringWidth() or 0
        local function avail()
            local left = EDGE_W + INSET + ICON_SZ + ITEM
            if showDot then left = left + DOT + ITEM end
            local right = INSET
            if showCoords then right = right + (b.coords:GetStringWidth() or 0) + ITEM end
            if showLink then right = right + LINK_SZ + ITEM end
            return w - left - right
        end
        if titleW > avail() then showCoords = false end
        if titleW > avail() then showDot = false end
        if titleW > avail() then titleOnly, showDot, showCoords, showLink = true, false, false, false end
    end





    local key = (titleOnly and 1 or 0) + (showDot and 2 or 0)
              + (showCoords and 4 or 0) + (showLink and 8 or 0)
    b.showDot = showDot
    if b.layoutKey == key and b.layoutTitle == b.element.title then return end
    b.layoutKey, b.layoutTitle = key, b.element.title

    b.icon:Show()
    b.dot:SetShown(showDot)
    b.coords:SetShown(showCoords)
    b.link:SetShown(showLink)





    b.icon:ClearAllPoints()
    if showDot then b.icon:SetPoint("LEFT", b.dot, "RIGHT", ITEM, 0)
    else            b.icon:SetPoint("LEFT", b, "LEFT", EDGE_W + INSET, 0) end
    b.root:ClearAllPoints()
    if showDot then
        b.root:SetPoint("CENTER", b.dot, "CENTER")
        b.root:SetSize(DOT_RING, DOT_RING)
    else
        b.root:SetPoint("CENTER", b.icon, "CENTER")
        b.root:SetSize(ICON_SZ + 4, ICON_SZ + 4)
    end
    b.link:ClearAllPoints()
    if showCoords then b.link:SetPoint("RIGHT", b.coords, "LEFT", -ITEM, 0)
    else               b.link:SetPoint("RIGHT", b, "RIGHT", -INSET, 0) end

    b.title:ClearAllPoints()
    b.title:SetPoint("LEFT", b.icon, "RIGHT", ITEM, 0)
    if showLink then        b.title:SetPoint("RIGHT", b.link, "LEFT", -ITEM, 0)
    elseif showCoords then  b.title:SetPoint("RIGHT", b.coords, "LEFT", -ITEM, 0)
    else                    b.title:SetPoint("RIGHT", b, "RIGHT", -INSET, 0) end


    if titleOnly then



        b.title:ClearAllPoints()
        b.title:SetPoint("TOP", b, "BOTTOM", 0, -(TAG_PAD + 2))
        b.tagBg:ClearAllPoints()
        b.tagBg:SetPoint("TOPLEFT", b.title, "TOPLEFT", -TAG_PAD, TAG_PAD)
        b.tagBg:SetPoint("BOTTOMRIGHT", b.title, "BOTTOMRIGHT", TAG_PAD, -TAG_PAD)
        b.titleFloating = true
    else
        b.titleFloating = false
        b.tagShown = nil


        NS.Fx.Cancel(b.title)
        NS.Fx.Cancel(b.tagBg)
        b.tagBg:Hide()
        b.title:Show()
    end
end




local function applyLook(b, selected, hovered)
    local pos = Registry:GetPos(b.element)


    local isRoot = Registry:HasChildren(b.element.id)
    local c = pos.anchor and C_ANCHORED or (isRoot and C_ROOT or C_FREE)
    b.edge:SetColorTexture(c.r, c.g, c.b, 1)
    b.dot:SetVertexColor(c.r, c.g, c.b)
    layout(b, pos.anchor ~= nil)





    local ringOn
    if b.showDot then ringOn = isRoot and pos.anchor ~= nil
    else ringOn = isRoot end
    b.root:SetShown(ringOn and true or false)




    if b.titleFloating then
        local showTag = (selected or hovered or b.dragging) and true or false


        if b.tagShown ~= showTag then
            b.tagShown = showTag
            if showTag then
                NS.Fx.FadeIn(b.title, 0.1)
                NS.Fx.FadeIn(b.tagBg, 0.1)
            else
                NS.Fx.FadeOut(b.title, 0.1, function() b.title:Hide() end)
                NS.Fx.FadeOut(b.tagBg, 0.1, function() b.tagBg:Hide() end)
            end
        end
    end
    b:SetBackdropColor(C_BODY.r, C_BODY.g, C_BODY.b, slabFillAlpha(hovered))







    local weight = selected and SEL_WEIGHT or WEIGHT
    local r, g, bl, a = C_OUTLINE.r, C_OUTLINE.g, C_OUTLINE.b, 1
    if selected then r, g, bl, a = 1, 1, 1, 1
    elseif hovered then r, g, bl, a = 1, 1, 1, 0.6
    elseif NS.Panel and NS.Panel:IsElementPinned(b.element.id) then r, g, bl, a = 1, 1, 1, PIN_ALPHA end


    if b.outlineWeight ~= weight then
        UI:ApplyPixelBorder(b, { r, g, bl, a }, weight)
        b.outlineWeight = weight
    else
        b:SetBackdropBorderColor(r, g, bl, a)
    end
end











local function applySlabTextScale(b)
    local s = NS:ChromeScale()
    if b.textScale == s then return end
    b.textScale = s
    if b.title.SetTextScale then b.title:SetTextScale(s) end
    if b.coords.SetTextScale then b.coords:SetTextScale(s) end
    b.layoutKey = nil
end

local function create(el)
    local b = CreateFrame("Button", nil, P:GetUnlockFrame(), "BackdropTemplate")



    UI:CreateElementBackdrop(b, {
        bgColor     = { C_BODY.r, C_BODY.g, C_BODY.b, slabFillAlpha(false) },
        borderColor = { C_OUTLINE.r, C_OUTLINE.g, C_OUTLINE.b, 1 },
    })
    b.outlineWeight = WEIGHT
    b:RegisterForClicks("LeftButtonUp")
    b:RegisterForDrag("LeftButton")
    b:SetMovable(false)











    b.edge = b:CreateTexture(nil, "ARTWORK", nil, 6)
    b.edge:SetWidth(EDGE_W)
    b.edge:SetPoint("TOPLEFT"); b.edge:SetPoint("BOTTOMLEFT")



    b.root = b:CreateTexture(nil, "OVERLAY", nil, 1)
    b.root:SetTexture(RING_ICON); b.root:SetSize(DOT_RING, DOT_RING)
    b.root:SetVertexColor(C_ROOT.r, C_ROOT.g, C_ROOT.b); b.root:Hide()
    b.dot = b:CreateTexture(nil, "OVERLAY", nil, 2)
    b.dot:SetTexture(DOT_ICON); b.dot:SetSize(DOT, DOT)
    b.dot:SetPoint("LEFT", b, "LEFT", EDGE_W + INSET, 0)
    b.root:SetPoint("CENTER", b.dot, "CENTER")




    b.icon = b:CreateTexture(nil, "OVERLAY", nil, 2)
    b.icon:SetSize(ICON_SZ, ICON_SZ)
    local addon = Registry:GetAddon(el.addon)
    if b.icon:SetTexture(addon and addon.icon or DEFAULT_ICON) == false then b.icon:SetTexture(DEFAULT_ICON) end

    b.title = UI:CreateLabel(b, { text = el.title, font = "DFFontNormal", color = UI.Colors.text })

    b.tagBg = b:CreateTexture(nil, "BACKGROUND")
    b.tagBg:SetColorTexture(C_BODY.r, C_BODY.g, C_BODY.b, 0.92)
    b.tagBg:Hide()
    b.title:SetWordWrap(false)
    b.coords = UI:CreateLabel(b, { size = 9, color = C_MUTED, justify = "RIGHT" })
    b.coords:SetPoint("RIGHT", b, "RIGHT", -INSET, 0)


    b.link = b:CreateTexture(nil, "OVERLAY")
    b.link:SetTexture(LINK_ICON); b.link:SetSize(LINK_SZ, LINK_SZ)
    b.link:SetVertexColor(C_ANCHORED.r, C_ANCHORED.g, C_ANCHORED.b); b.link:Hide()



    b.crossH = b:CreateTexture(nil, "OVERLAY"); b.crossH:SetColorTexture(1, 1, 1, 0.25); b.crossH:SetSize(16, 1); b.crossH:SetPoint("CENTER")
    b.crossV = b:CreateTexture(nil, "OVERLAY"); b.crossV:SetColorTexture(1, 1, 1, 0.25); b.crossV:SetSize(1, 16); b.crossV:SetPoint("CENTER")
    b.textScale = nil
    applySlabTextScale(b)
    b:SetScript("OnDragStart", onDragStart)
    b:SetScript("OnDragStop", onDragStop)
    b:SetScript("OnClick", onClick)
    b:SetScript("OnEnter", function(s)
        s.hovered = true
        applyLook(s, NS.Session and NS.Session.selected == s.element.id, true)
        P:ShowTooltip(s)
    end)
    b:SetScript("OnLeave", function(s)
        s.hovered = false
        P:Highlight(NS.Session and NS.Session.selected)
        UI:HideTooltip()
    end)
    b.element = el


    P.createCounter = (P.createCounter or 0) + 1
    b.createIndex = P.createCounter
    return b
end








local spareSlabs = {}

local function acquire(el)
    local n = #spareSlabs
    if n == 0 then return create(el) end
    local b = spareSlabs[n]
    spareSlabs[n] = nil
    b.element = el
    b.dragging, b.hovered, b.tagShown = false, false, nil

    b.layoutKey, b.layoutTitle = nil, nil

    applySlabTextScale(b)
    local addon = Registry:GetAddon(el.addon)
    if b.icon:SetTexture(addon and addon.icon or DEFAULT_ICON) == false then b.icon:SetTexture(DEFAULT_ICON) end
    return b
end










function P:Build(filter, animate)
    local f = self:GetUnlockFrame()



    if not self.overlayUp then
        self.overlayUp = true
        self.dismissToken = (self.dismissToken or 0) + 1
        NS.Fx.Cancel(f)
        self.peeking = false
        self.altDown = {}
        self:WatchPeek(false)
        if f.RegisterEvent then
            f:RegisterEvent("MODIFIER_STATE_CHANGED")
            f:RegisterEvent("GLOBAL_MOUSE_DOWN")
        end
        if animate then NS.Fx.FadeIn(f, FADE_IN) else f:Show() end
    end
    local n = 0
    for _, el in ipairs(Registry:SortedElements()) do
        if Registry:WantsProxy(filter, el) then
            local frame = Registry:GetFrame(el)
            if NS.db.showHiddenMovers or (frame and frame:IsShown()) then
                local b = self.proxies[el.id] or acquire(el)
                b.element = el
                self.proxies[el.id] = b
                self:Refresh(el.id)
                b:Show()
                if animate and C_Timer then
                    n = n + 1
                    b:SetAlpha(0)
                    local id = el.id
                    C_Timer.After((n - 1) * STAGGER, function()



                        if self.proxies[id] == b and b:IsShown() then
                            NS.Fx.FadeIn(b, FADE_IN)
                        end
                    end)
                else


                    NS.Fx.Cancel(b)
                end
            end
        end
    end
    self:ShowLegend()
end






function P:Rebuild(filter)
    for id in pairs(self.proxies) do self:Remove(id) end
    self:HideZones()
    self:HideTethers()
    self:Build(filter)
end













local function syncGeometry(b)
    if not b or b.dragging then return false end
    local el = b.element
    local rect = Registry:GetRect(el)
    local pos = Registry:GetPos(el)
    local w, h = Registry:GetSize(el)
    w, h = w or MIN_PROXY, h or MIN_PROXY
    local cx, cy
    if rect then cx, cy = rect.x, rect.y; w, h = rect.w, rect.h
    else cx, cy = Solver.PointToCenter(pos.point or "CENTER", pos.x or 0, pos.y or 0, w, h) end
    w, h = math.max(w, MIN_PROXY), math.max(h, MIN_PROXY)

    local sw, sh = UIParent:GetWidth(), UIParent:GetHeight()
    if sw and sh then cx, cy = Solver.KeepOnScreen(cx, cy, w, h, sw, sh) end
    b:SetSize(w, h)
    b:ClearAllPoints(); b:SetPoint("CENTER", UIParent, "CENTER", cx, cy)







    local shown = Registry:IsTargetAvailable(el)





    if shown then
        local rx, ry = Solver.Readout(pos)
        b.coords:SetText(format("%d, %d", rx, ry))
    else
        b.coords:SetText(L["hidden"])
    end
    return true
end



function P:SyncElement(id) return syncGeometry(self.proxies[id]) end





function P:SyncMany(ids)
    local any = false
    for i = 1, #ids do
        if syncGeometry(self.proxies[ids[i]]) then any = true end
    end
    if any then self:Highlight(NS.Session and NS.Session.selected) end
    return any
end

function P:Refresh(id)
    if not syncGeometry(self.proxies[id]) then return end
    self:Highlight(NS.Session and NS.Session.selected)
end




function P:RefreshAll()
    local any = false
    for _, b in pairs(self.proxies) do
        if syncGeometry(b) then any = true end
    end
    if any then self:Highlight(NS.Session and NS.Session.selected) end
end



function P:IsDragging()
    for _, b in pairs(self.proxies) do if b.dragging then return true end end
    return false
end





function P:EndActiveDrag()
    for _, b in pairs(self.proxies) do
        if b.dragging then onDragStop(b) end
    end
end

function P:Highlight(selectedId)
    for id, b in pairs(self.proxies) do
        applyLook(b, id == selectedId, b.hovered)
    end
    self:UpdateTethers()
end


function P:ApplyOpacity()
    self:Highlight(NS.Session and NS.Session.selected)
end

function P:Remove(id)
    local b = self.proxies[id]
    if b then
        b:Hide(); b:SetScript("OnUpdate", nil); self.proxies[id] = nil
        NS.Fx.Cancel(b)
        spareSlabs[#spareSlabs + 1] = b
    end
end

function P:RemoveAddon(addon)
    for id, b in pairs(self.proxies) do if b.element.addon == addon then self:Remove(id) end end
end

function P:DestroyAll()
    for id in pairs(self.proxies) do self:Remove(id) end
    self.overlayUp = false
    self:WatchPeek(false)
    if self.unlockFrame then
        if self.unlockFrame.UnregisterEvent then
            self.unlockFrame:UnregisterEvent("MODIFIER_STATE_CHANGED")
            self.unlockFrame:UnregisterEvent("GLOBAL_MOUSE_DOWN")
        end
        self.peeking = false
        self.altDown = {}
        self.unlockFrame:SetAlpha(1)
        self.unlockFrame:Hide()
    end
    self:HideZones()
    self:HideTethers()
    self:HideLegend()
    if self.toast then NS.Fx.Cancel(self.toast); self.toast:Hide() end
end






function P:DismissAll()
    local f = self.unlockFrame
    if not f or not f:IsShown() then self:DestroyAll() return end
    local token = (self.dismissToken or 0) + 1
    self.dismissToken = token
    self.peeking = false
    self:WatchPeek(false)
    self.overlayUp = false
    NS.Fx.FadeOut(f, FADE_OUT, function()
        if self.dismissToken == token and not (NS.Session and NS.Session:IsActive()) then
            self:DestroyAll()
        end
    end)
end















local C_TETHER = UI.Colors.accent
local C_TETHER_STRAIN = UI.Colors.danger
local TETHER_W, TETHER_STRAIN_W = 3, 1
local TETHER_ALPHA, TETHER_STRAIN_ALPHA = 0.55, 0.8





local TETHER_GLOW_W, TETHER_GLOW_ALPHA = 5, 0.15



local function tetherLine(pool, i, subLevel)
    local t = pool[i]
    if t == nil then
        local f = P:GetUnlockFrame()
        t = f.CreateLine and f:CreateLine(nil, "ARTWORK", nil, subLevel) or false
        pool[i] = t
    end
    return t or nil
end


local function proxyCenter(b)
    local cx, cy = b:GetCenter()
    if not cx then return nil end
    local ux, uy = UIParent:GetCenter()
    return cx - ux, cy - uy
end



local function nearestOnRect(rect, cx, cy)
    local l, r = rect.x - rect.w / 2, rect.x + rect.w / 2
    local b, t = rect.y - rect.h / 2, rect.y + rect.h / 2
    local px = cx < l and l or (cx > r and r or cx)
    local py = cy < b and b or (cy > t and t or cy)
    if px == cx and py == cy then return rect.x, rect.y end
    return px, py
end

local function lerp(a, b, f) return a + (b - a) * f end





local function drawTether(n, el, b, drag)
    local targetId, strain


    local active, onFallback
    if b.dragging then
        if not drag or drag.snapped then return n end
        targetId, strain = drag.target, drag.strain or 0
    else
        local a = Registry:ActiveAnchor(el)
        if not a then return n end
        active = a
        onFallback = a == Registry:GetPos(el).anchor.fallback
        targetId, strain = a.target, 0
    end
    local target = Registry:GetTarget(targetId)
    local rect = target and Registry:GetRect(target)
    if not rect then return n end
    local cx, cy = proxyCenter(b)
    if not cx then return n end



    local tx, ty
    local spec = (b.dragging and drag) and drag.spec or active
    if spec then tx, ty = Solver.AnchorPointOnTarget(spec, rect) end
    if not tx then tx, ty = nearestOnRect(rect, cx, cy) end
    local line = tetherLine(P.tethers, n + 1, 0)
    if not line then return n end
    local cr = lerp(C_TETHER.r, C_TETHER_STRAIN.r, strain)
    local cg = lerp(C_TETHER.g, C_TETHER_STRAIN.g, strain)
    local cb = lerp(C_TETHER.b, C_TETHER_STRAIN.b, strain)


    if onFallback then cr, cg, cb = C_MUTED.r, C_MUTED.g, C_MUTED.b end
    local glow = tetherLine(P.tetherGlows, n + 1, -1)
    if glow then
        glow:SetStartPoint("CENTER", UIParent, cx, cy)
        glow:SetEndPoint("CENTER", UIParent, tx, ty)
        glow:SetThickness(TETHER_GLOW_W)
        glow:SetColorTexture(cr, cg, cb, TETHER_GLOW_ALPHA)
        glow:Show()
    end
    line:SetStartPoint("CENTER", UIParent, cx, cy)
    line:SetEndPoint("CENTER", UIParent, tx, ty)
    line:SetThickness((onFallback or strain > 0) and TETHER_STRAIN_W or TETHER_W)
    line:SetColorTexture(cr, cg, cb, lerp(TETHER_ALPHA, TETHER_STRAIN_ALPHA, strain))
    line:Show()
    return n + 1
end





function P:UpdateTethers()
    local sess = NS.Session
    local drag = sess and sess.tether
    local want = {}
    local selected = sess and sess.selected
    if selected and self.proxies[selected] then want[selected] = true end
    for id, b in pairs(self.proxies) do
        if b:IsShown() then
            if b.hovered then
                want[id] = true
                for _, child in ipairs(Registry:Children(id)) do
                    if self.proxies[child.id] then want[child.id] = true end
                end
            end
            if b.dragging then want[id] = true end
        end
    end
    local n = 0
    for id in pairs(want) do
        local el = Registry:Get(id)
        local b = self.proxies[id]
        if el and b and b:IsShown() then n = drawTether(n, el, b, drag) end
    end
    for i = n + 1, #self.tethers do
        local t = self.tethers[i]
        if t then t:Hide() end
    end
    for i = n + 1, #self.tetherGlows do
        local t = self.tetherGlows[i]
        if t then t:Hide() end
    end
    self.tetherCount = n
end

function P:HideTethers()
    for i = 1, #self.tethers do
        local t = self.tethers[i]
        if t then t:Hide() end
    end
    for i = 1, #self.tetherGlows do
        local t = self.tetherGlows[i]
        if t then t:Hide() end
    end
    self.tetherCount = 0
    if self.tetherFlash then self.tetherFlash:Hide() end
end




function P:SnapTether(el)
    local b = self.proxies[el.id]
    local drag = NS.Session and NS.Session.tether
    if not b or not drag then return end
    local target = Registry:GetTarget(drag.target)
    local rect = target and Registry:GetRect(target)
    local cx, cy = proxyCenter(b)
    if not rect or not cx then return end
    if self.tetherFlash == nil then
        local f = self:GetUnlockFrame()
        self.tetherFlash = f.CreateLine and f:CreateLine(nil, "ARTWORK") or false
    end
    local line = self.tetherFlash
    if not line then return end
    local tx, ty
    if drag.spec then tx, ty = Solver.AnchorPointOnTarget(drag.spec, rect) end
    if not tx then tx, ty = cx, cy end
    NS.Fx.Cancel(line)


    line:SetStartPoint("CENTER", b, 0, 0)
    line:SetEndPoint("CENTER", UIParent, tx, ty)
    line:SetThickness(TETHER_W)
    line:SetColorTexture(C_TETHER_STRAIN.r, C_TETHER_STRAIN.g, C_TETHER_STRAIN.b, 1)
    line:Show()
    NS.Fx.FadeOut(line, 0.25, function() line:Hide() end)
end













local LEGEND_ROW = 18
















function NS:ChromeScale()
    local s = NS.db and NS.db.scale
    if type(s) == "number" and s > 0 then return s end
    return 1
end




local function chromeRatio(f)
    local fe = f and f.GetEffectiveScale and f:GetEffectiveScale()
    local ue = UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()
    if type(fe) == "number" and type(ue) == "number" and ue > 0 then return fe / ue end
    return 1
end




function P:ApplyChromeScale()
    local s = NS:ChromeScale()
    local anySlab = false
    for _, b in pairs(self.proxies) do applySlabTextScale(b); anySlab = true end

    if anySlab then self:Highlight(NS.Session and NS.Session.selected) end
    if self.legend then self.legend:SetScale(s) end
    if self.stripTab then self.stripTab:SetScale(s) end
    if self.toast then self.toast:SetScale(s) end
    if self.legend and self.legend:IsShown() then
        self.legend:Layout()
        self:ResetLegendDodge()
    end
    if NS.Panel and NS.Panel.ApplyChromeScale then NS.Panel:ApplyChromeScale() end
    if NS.Settings and NS.Settings.ApplyChromeScale then NS.Settings:ApplyChromeScale() end
end

local function buildLegend()
    local f = CreateFrame("Frame", "DandersMoverLegend", P:GetUnlockFrame(), "BackdropTemplate")
    f:SetFrameStrata("DIALOG")


    f:EnableMouse(true)
    UI:CreateElementBackdrop(f, {
        bgColor     = { C_BODY.r, C_BODY.g, C_BODY.b, BODY_ALPHA },
        borderColor = { C_OUTLINE.r, C_OUTLINE.g, C_OUTLINE.b, 1 },
    })
    f:SetPoint("TOP", UIParent, "TOP", 0, -PAD)

    local function entry(prev, color, text)
        local swatch = f:CreateTexture(nil, "OVERLAY")
        swatch:SetSize(DOT, DOT)
        swatch:SetTexture(DOT_ICON)
        swatch:SetVertexColor(color.r, color.g, color.b)
        local label = UI:CreateLabel(f, { text = text, size = 11 })
        if prev then swatch:SetPoint("LEFT", prev, "RIGHT", GAP, 0)
        else         swatch:SetPoint("LEFT", f, "TOPLEFT", PAD, -PAD - LEGEND_ROW / 2) end
        label:SetPoint("LEFT", swatch, "RIGHT", TIGHT - 2, 0)
        return label
    end
    f.entries = {}
    f.entries[1] = entry(nil,          C_FREE,     L["Free"])
    f.entries[2] = entry(f.entries[1], C_ANCHORED, L["Anchored"])
    f.entries[3] = entry(f.entries[2], C_ROOT,     L["Anchor root"])












    f.btnUndo = UI:CreateButton(f, { text = L["Undo"], width = 44, height = LEGEND_ROW, style = "ghost",
        onClick = function() NS.Session:Undo() end })
    f.btnRedo = UI:CreateButton(f, { text = L["Redo"], width = 44, height = LEGEND_ROW, style = "ghost",
        onClick = function() NS.Session:Redo() end })
    f.btnSave = UI:CreateButton(f, { text = L["Save & Exit"], width = 76, height = LEGEND_ROW, style = "primary",
        onClick = function() NS.Session:Finish("save") end })
    f.btnDiscard = UI:CreateButton(f, { text = L["Discard"], width = 56, height = LEGEND_ROW, tone = "danger",
        onClick = function() NS.Session:Finish("discard") end })
    f.btnSettings = UI:CreateButton(f, { text = L["Settings"], width = 56, height = LEGEND_ROW, style = "ghost",
        tooltip = { title = L["Settings"], lines = { L["Snapping, grid and per-addon mover toggles."] } },
        onClick = function() if NS.Settings then NS.Settings:Toggle() end end })
    f.btnGrid = UI:CreateButton(f, { text = L["Grid"], width = 40, height = LEGEND_ROW, style = "ghost",
        tooltip = { title = L["Show grid"] },
        onClick = function()
            NS.db.showGrid = not NS.db.showGrid
            NS.Grid:Refresh()
            f.btnGrid:SetActive(NS.db.showGrid)
            if NS.Settings then NS.Settings:Refresh() end
        end })


    f.btnCollapse = UI:CreateGlyphButton(f, {
        texture = UI.MEDIA .. "Icons\\expand_less.png", size = LEGEND_ROW, iconSize = 12,
        tooltip = { title = L["Collapse"], lines = { L["Fold the strip away to a small tab at the top of the screen."] } },
        onClick = function() P:SetStripCollapsed(true) end,
    })
    f.btnCollapse:SetPoint("RIGHT", f, "TOPRIGHT", -PAD, -PAD - LEGEND_ROW / 2)
    f.btnGrid:SetPoint("RIGHT", f.btnCollapse, "LEFT", -TIGHT, 0)
    f.btnSettings:SetPoint("RIGHT", f.btnGrid, "LEFT", -TIGHT, 0)
    f.btnDiscard:SetPoint("RIGHT", f.btnSettings, "LEFT", -TIGHT, 0)
    f.btnSave:SetPoint("RIGHT", f.btnDiscard, "LEFT", -TIGHT, 0)
    f.btnRedo:SetPoint("RIGHT", f.btnSave, "LEFT", -TIGHT, 0)
    f.btnUndo:SetPoint("RIGHT", f.btnRedo, "LEFT", -TIGHT, 0)

    f.hint = UI:CreateLabel(f, { text = L["Shift: horizontal · Ctrl: vertical · Esc: back out"], size = 10, color = C_MUTED })
    f.hint:SetPoint("TOP", f, "TOP", 0, -PAD - LEGEND_ROW - TIGHT)




    f.other = UI:CreateCheckbox(f, {
        label = L["Show other addons' movers"],
        get = function() return NS.db.showOtherAddons end,
        set = function(v) NS.db.showOtherAddons = v and true or false; NS.Session:RebuildProxies() end,
    })
    f.other:SetPoint("TOPLEFT", f, "TOPLEFT", PAD, -PAD - LEGEND_ROW - TIGHT - 12 - TIGHT)




    function f:Layout()
        local row = PAD
        for i, label in ipairs(self.entries) do
            row = row + DOT + TIGHT - 2 + (label:GetStringWidth() or 0) + (i < #self.entries and GAP or 0)
        end


        row = row + GAP * 2
        for _, b in ipairs({ self.btnUndo, self.btnRedo, self.btnSave, self.btnDiscard,
                             self.btnSettings, self.btnGrid, self.btnCollapse }) do
            row = row + (b:GetWidth() or 0) + TIGHT
        end
        row = row - TIGHT + PAD
        self.btnGrid:SetActive(NS.db.showGrid and true or false)
        local hintW = (self.hint:GetStringWidth() or 0) + PAD * 2


        local filter = NS.Session and NS.Session.filter
        local showOther = (filter and filter.addon) and true or false
        self.other:SetShown(showOther)
        self.other:Refresh()
        local h = PAD + LEGEND_ROW + TIGHT + 12 + PAD
        if showOther then
            self.other:SetWidth(max(row, hintW) - PAD * 2)
            h = h + TIGHT + UI.RowHeight.checkbox - GAP
        end
        self:SetSize(max(row, hintW), h)
    end
    return f
end



local function buildStripTab()
    local t = CreateFrame("Button", "DandersMoverLegendTab", P:GetUnlockFrame(), "BackdropTemplate")
    t:SetFrameStrata("DIALOG")
    t:SetSize(44, 14)
    t:SetPoint("TOP", UIParent, "TOP", 0, 0)
    UI:CreateElementBackdrop(t, {
        bgColor     = { C_BODY.r, C_BODY.g, C_BODY.b, BODY_ALPHA },
        borderColor = { C_OUTLINE.r, C_OUTLINE.g, C_OUTLINE.b, 1 },
    })
    t.icon = t:CreateTexture(nil, "OVERLAY")
    t.icon:SetTexture(UI.MEDIA .. "Icons\\expand_more.png")
    t.icon:SetSize(12, 12)
    t.icon:SetPoint("CENTER")
    t.icon:SetVertexColor(C_MUTED.r, C_MUTED.g, C_MUTED.b)
    t:SetScript("OnEnter", function(s) s.icon:SetVertexColor(1, 1, 1) end)
    t:SetScript("OnLeave", function(s) s.icon:SetVertexColor(C_MUTED.r, C_MUTED.g, C_MUTED.b) end)
    t:SetScript("OnClick", function() P:SetStripCollapsed(false) end)
    return t
end










function P:RefreshLegendVerbs()
    if NS.Panel then NS.Panel:RefreshVerbs() end
    local f = self.legend
    if not f or not f.btnUndo then return end
    local undo = NS.Session and NS.Session.undo
    f.btnUndo:SetEnabled(undo and undo:CanUndo() or false)
    f.btnRedo:SetEnabled(undo and undo:CanRedo() or false)
end

function P:SetStripCollapsed(collapsed)
    NS.db.stripCollapsed = collapsed and true or false
    self:ShowLegend()
end

function P:ShowLegend()
    if not self.legend then self.legend = buildLegend() end
    if not self.stripTab then self.stripTab = buildStripTab() end



    self.legend:SetScale(NS:ChromeScale())
    self.stripTab:SetScale(NS:ChromeScale())
    if NS.db.stripCollapsed then
        self.legend:Hide()
        self.stripTab:Show()
        return
    end
    self.stripTab:Hide()
    local f = self.legend
    f:Layout()
    if C_Timer then C_Timer.After(0, function() if f:IsShown() then f:Layout() end end) end
    self:ResetLegendDodge()
    self:RefreshLegendVerbs()
    f:Show()
end

function P:HideLegend()
    if self.legend then self.legend:Hide() end
    if self.stripTab then self.stripTab:Hide() end
end








local DODGE_MARGIN = 60
local DODGE_TIME = 0.15


local function legendApply(f, t)
    local h = f:GetHeight() or 0
    f:ClearAllPoints()
    f:SetPoint("TOP", UIParent, "TOP", 0, -PAD + t * (h + PAD + 4))
end

local function legendSlide(f, up)
    up = up and true or false
    if f.dodgeUp == up then return end
    f.dodgeUp = up
    f:SetScript("OnUpdate", function(s, elapsed)
        local target = s.dodgeUp and 1 or 0
        local t = s.dodgeT or 0
        local step = (elapsed or 0) / DODGE_TIME
        if target > t then t = math.min(target, t + step) else t = math.max(target, t - step) end
        s.dodgeT = t
        legendApply(s, t)
        if t == target then s:SetScript("OnUpdate", nil) end
    end)
end


function P:UpdateLegendDodge(cx, cy, w, h)
    local f = self.legend
    if not f or not f:IsShown() then return end






    local k = chromeRatio(f)
    local lh = (f:GetHeight() or 0) * k
    local home = {
        x = 0,
        y = (UIParent:GetHeight() or 0) / 2 - PAD * k - lh / 2,
        w = (f:GetWidth() or 0) * k + DODGE_MARGIN * 2,
        h = lh + DODGE_MARGIN * 2,
    }
    local mx, my = self:CursorPos()
    local near = Solver.RectOverlapArea(home, { x = cx, y = cy, w = w, h = h }) > 0
        or (mx > home.x - home.w / 2 and mx < home.x + home.w / 2
            and my > home.y - home.h / 2 and my < home.y + home.h / 2)
    legendSlide(f, near)
end

function P:ClearLegendDodge()
    if self.legend then legendSlide(self.legend, false) end
end


function P:ResetLegendDodge()
    local f = self.legend
    if not f then return end
    f:SetScript("OnUpdate", nil)
    f.dodgeUp, f.dodgeT = false, 0
    legendApply(f, 0)
end







local TOAST_HOLD = 1.5

local function buildToast()
    local t = CreateFrame("Frame", "DandersMoverToast", P:GetUnlockFrame(), "BackdropTemplate")
    t:SetFrameStrata("DIALOG")
    t:SetScale(NS:ChromeScale())
    UI:CreateElementBackdrop(t, {
        bgColor     = { C_BODY.r, C_BODY.g, C_BODY.b, BODY_ALPHA },
        borderColor = { C_OUTLINE.r, C_OUTLINE.g, C_OUTLINE.b, 1 },
    })
    t.text = UI:CreateLabel(t, { size = 11, color = UI.Colors.text })
    t.text:SetPoint("CENTER")
    t:Hide()
    return t
end

function P:ShowToast(text)
    if not self.toast then self.toast = buildToast() end
    local t = self.toast
    t.text:SetText(text)
    t:SetSize(max(80, (t.text:GetStringWidth() or 0) + PAD * 2), 22)
    t:ClearAllPoints()

    local anchor = (self.legend and self.legend:IsShown()) and self.legend or self.stripTab
    if anchor and anchor:IsShown() then t:SetPoint("TOP", anchor, "BOTTOM", 0, -TIGHT)
    else t:SetPoint("TOP", UIParent, "TOP", 0, -PAD) end
    NS.Fx.FadeIn(t, 0.1)
    local token = (self.toastToken or 0) + 1
    self.toastToken = token
    if C_Timer then
        C_Timer.After(TOAST_HOLD, function()
            if self.toastToken == token and t:IsShown() then
                NS.Fx.FadeOut(t, 0.2, function() t:Hide() end)
            end
        end)
    end
end











local tipLines = { {}, {}, " ", {}, {}, {}, {} }
local tipSpec = { lines = {} }
local C_TIP_BODY = { r = 0.8, g = 0.8, b = 0.8 }


local function tipLine(n, i, text, color)
    local line = tipLines[i]
    if type(line) == "table" then line.text, line.color = text, color end
    tipSpec.lines[n] = line
    return n + 1
end

function P:ShowTooltip(b)
    if b.dragging then return end
    local el = b.element
    local addon = Registry:GetAddon(el.addon)
    wipe(tipSpec.lines)
    tipSpec.title = el.title
    local n = tipLine(1, 1, addon and addon.title or el.addon, C_MUTED)
    local a = Registry:GetPos(el).anchor
    if a then
        local target = Registry:GetTarget(a.target)
        local name = target and target.title or L["(unavailable)"]
        local how = a.mode == "point" and format("%s → %s", a.point, a.relPoint) or format("%s/%s", a.edge, a.align)
        n = tipLine(n, 2, format(L["Anchored to %s"], format("%s (%s)", name, how)), C_ANCHORED)
    end
    n = tipLine(n, 3)
    n = tipLine(n, 4, L["Drag to move. Shift locks to horizontal, Ctrl to vertical."], C_TIP_BODY)
    n = tipLine(n, 5, L["Click to select, arrow keys to nudge (Shift ×10, Ctrl ×100)."], C_TIP_BODY)
    if a then n = tipLine(n, 6, L["Drop into a zone to re-anchor; pull far away or Detach to free it."], C_TIP_BODY) end
    tipLine(n, 7, L["Press Esc or use the top strip to lock."], C_TIP_BODY)
    tipSpec.anchor, tipSpec.anchorX, tipSpec.anchorY = NS.TooltipAnchor(b, true)
    UI:ShowTooltip(b, tipSpec)
end







local function underSlabs(frame)
    local lvl = P:GetUnlockFrame():GetFrameLevel()
    if lvl then frame:SetFrameLevel(lvl) end
end

local function zoneFrame(i)
    local z = P.zones[i]
    if not z then
        z = CreateFrame("Frame", nil, P:GetUnlockFrame(), "BackdropTemplate")
        underSlabs(z)
        UI:CreateElementBackdrop(z, { bgColor = { 0, 0, 0, 0 }, borderColor = { 0, 0, 0, 0 } })
        z.weight = ZONE_WEIGHT



        z.dashes = {}
        local function edge(p1, p2, horizontal)
            local t = z:CreateTexture(nil, "OVERLAY")
            t:SetTexture(horizontal and DASH_H or DASH_V, "REPEAT", "REPEAT")
            if horizontal then t:SetHeight(ZONE_DASH_W); t:SetHorizTile(true)
            else               t:SetWidth(ZONE_DASH_W);  t:SetVertTile(true) end
            t:SetPoint(p1); t:SetPoint(p2)
            z.dashes[#z.dashes + 1] = t
        end
        edge("TOPLEFT", "TOPRIGHT", true)
        edge("BOTTOMLEFT", "BOTTOMRIGHT", true)
        edge("TOPLEFT", "BOTTOMLEFT", false)
        edge("TOPRIGHT", "BOTTOMRIGHT", false)
        P.zones[i] = z
    end
    return z
end





local function paintZone(z, fill, fillAlpha, line, lineAlpha, weight)


    z:SetBackdropColor(fill.r, fill.g, fill.b, fillAlpha)
    z:SetBackdropBorderColor(0, 0, 0, 0)
    for _, d in ipairs(z.dashes) do d:SetVertexColor(line.r, line.g, line.b, lineAlpha) end
end

local function clearZone(z)
    paintZone(z, C_ZONE, 0, C_ZONE, 0, ZONE_WEIGHT)
end

function P:ShowZones(el)
    wipe(self.dragZones)
    if not NS.db.snapToFrames then self.zoneCount = 0 return end
    local w, h = Registry:GetSize(el)
    if not w then return end
    local descendants = {}
    for _, d in ipairs(Registry:Descendants(el.id)) do descendants[d.id] = true end



    local m = NS.Session and NS.Session.mirror
    if m then
        descendants[m.partner.id] = true
        for _, d in ipairs(Registry:Descendants(m.partner.id)) do descendants[d.id] = true end
    end
    local n = 0
    for _, target in ipairs(Registry:SortedTargets()) do
        local canon = Registry:CanonicalId(target.id)
        local usable = canon ~= el.id and not descendants[canon]
            and target.snappable
            and Registry:IsTargetAvailable(target)
            and Registry:IsEnabled(target.addon, target.key)
            and not Registry:WouldCreateCycle(el.id, target.id)
        if usable then
            local rect = Registry:GetRect(target)
            local zones = Solver.SnapZones(target.id, rect, w, h, Solver.SPACING,
                function(edge, align) return Registry:IsOccupied(target.id, edge, align, el.id) end)
            for _, zone in ipairs(zones) do
                n = n + 1
                self.dragZones[n] = zone
                local zf = zoneFrame(n)
                zf:SetSize(w, h)
                zf:ClearAllPoints(); zf:SetPoint("CENTER", UIParent, "CENTER", zone.x, zone.y)
                zf.zone = zone
                clearZone(zf)
                zf:Show()
            end
        end
    end
    self.zoneCount = n
    for i = n + 1, #self.zones do self.zones[i]:Hide() end
end

function P:UpdateZones(cx, cy, hovered)





    local snapR = (NS.db and NS.db.snapDistance) or PROXIMITY
    local radius = math.max(snapR, (NS.db and NS.db.zoneShowDistance) or snapR)
    local closest, closestD = nil, radius
    for i = 1, self.zoneCount do
        local z = self.zones[i].zone
        local d = sqrt((cx - z.x) ^ 2 + (cy - z.y) ^ 2)
        if d < closestD then closestD = d; closest = z.target end
    end
    for i = 1, self.zoneCount do
        local zf = self.zones[i]
        local z = zf.zone
        if hovered and z == hovered then


            paintZone(zf, C_ZONE, 0.7, C_ZONE_HOVER, 1, ZONE_HOVER_WEIGHT)
        elseif closest and z.target == closest and sqrt((cx - z.x) ^ 2 + (cy - z.y) ^ 2) < radius then
            local d = sqrt((cx - z.x) ^ 2 + (cy - z.y) ^ 2)
            local f = 0.2 + Solver.ProximityFactor(d, radius) * 0.8


            if z.occupied then paintZone(zf, C_ZONE_OCCUPIED, 0.10 * f, C_ZONE_OCCUPIED, 0.6 * f, ZONE_WEIGHT)
            else               paintZone(zf, C_ZONE, 0.38 * f, C_ZONE, 1, ZONE_WEIGHT) end
        else
            clearZone(zf)
        end
    end
end

function P:HideZones()
    for i = 1, #self.zones do self.zones[i]:Hide() end
    self.zoneCount = 0
    wipe(self.dragZones)
end




















function P:LinkTargets(el, mode)
    local out = {}
    local descendants = {}
    for _, d in ipairs(Registry:Descendants(el.id)) do descendants[d.id] = true end
    local anchor = Registry:GetPos(el).anchor
    local primaryId = (mode == "fallback" and anchor) and anchor.target or nil
    for _, target in ipairs(Registry:SortedTargets()) do
        local canon = Registry:CanonicalId(target.id)
        local usable = canon ~= el.id and not descendants[canon]
            and target.id ~= primaryId
            and Registry:IsTargetAvailable(target)
            and Registry:IsEnabled(target.addon, target.key)
            and not Registry:WouldCreateCycle(el.id, target.id)
        if usable then
            local rect = Registry:GetRect(target)
            if rect then out[#out + 1] = { id = target.id, rect = rect } end
        end
    end
    return out
end





local function linkHighlight()
    local hl = P.linkHl
    if not hl then
        hl = CreateFrame("Frame", nil, P:GetUnlockFrame(), "BackdropTemplate")
        underSlabs(hl)
        UI:CreateElementBackdrop(hl, { bgColor = { 0, 0, 0, 0 }, borderColor = { 0, 0, 0, 0 } })
        hl.dashes = {}
        local function edge(p1, p2, horizontal)
            local t = hl:CreateTexture(nil, "OVERLAY")
            t:SetTexture(horizontal and DASH_H or DASH_V, "REPEAT", "REPEAT")
            if horizontal then t:SetHeight(ZONE_DASH_W); t:SetHorizTile(true)
            else               t:SetWidth(ZONE_DASH_W);  t:SetVertTile(true) end
            t:SetPoint(p1); t:SetPoint(p2)
            hl.dashes[#hl.dashes + 1] = t
        end
        edge("TOPLEFT", "TOPRIGHT", true)
        edge("BOTTOMLEFT", "BOTTOMRIGHT", true)
        edge("TOPLEFT", "BOTTOMLEFT", false)
        edge("TOPRIGHT", "BOTTOMRIGHT", false)
        hl:Hide()
        P.linkHl = hl
    end
    return hl
end

function P:BeginLinkVisual(el, mode)
    self.linkMode = mode or "primary"
    self.linkList = self:LinkTargets(el, self.linkMode)
    self.linkId = el.id
    self.linkHover = nil
    local f = self:GetUnlockFrame()

    if self.linkLine == nil then
        self.linkLine = f.CreateLine and f:CreateLine(nil, "ARTWORK", nil, 0) or false
    end
    if self.linkGlow == nil then
        self.linkGlow = f.CreateLine and f:CreateLine(nil, "ARTWORK", nil, -1) or false
    end
    local hl = linkHighlight()
    hl:Hide()
    f:SetScript("OnUpdate", function()
        local cx, cy = P:CursorPos()



        local b = P.proxies[P.linkId]
        local sx, sy
        if b then sx, sy = proxyCenter(b) end
        if not sx then
            local elem = Registry:Get(P.linkId)
            local rect = elem and Registry:GetRect(elem)
            if rect then sx, sy = rect.x, rect.y end
        end
        local line, glow = P.linkLine, P.linkGlow
        if sx and line then
            if glow then
                glow:SetStartPoint("CENTER", UIParent, sx, sy)
                glow:SetEndPoint("CENTER", UIParent, cx, cy)
                glow:SetThickness(TETHER_GLOW_W)
                glow:SetColorTexture(C_TETHER.r, C_TETHER.g, C_TETHER.b, TETHER_GLOW_ALPHA)
                glow:Show()
            end
            line:SetStartPoint("CENTER", UIParent, sx, sy)
            line:SetEndPoint("CENTER", UIParent, cx, cy)
            line:SetThickness(TETHER_W)
            line:SetColorTexture(C_TETHER.r, C_TETHER.g, C_TETHER.b, TETHER_ALPHA)
            line:Show()
        elseif line then
            line:Hide()
            if glow then glow:Hide() end
        end


        local best, bestArea
        for _, t in ipairs(P.linkList or {}) do
            local r = t.rect
            if cx >= r.x - r.w / 2 and cx <= r.x + r.w / 2
               and cy >= r.y - r.h / 2 and cy <= r.y + r.h / 2 then
                local area = r.w * r.h
                if not bestArea or area < bestArea then best, bestArea = t, area end
            end
        end
        P.linkHover = best and best.id or nil
        local plate = P.linkHl
        if plate then
            if best then
                plate:SetSize(best.rect.w, best.rect.h)
                plate:ClearAllPoints()
                plate:SetPoint("CENTER", UIParent, "CENTER", best.rect.x, best.rect.y)
                paintZone(plate, C_ZONE, 0.7, C_ZONE_HOVER, 1, ZONE_HOVER_WEIGHT)
                plate:Show()
            else
                plate:Hide()
            end
        end
    end)
end

function P:EndLinkVisual()
    local f = self:GetUnlockFrame()
    f:SetScript("OnUpdate", nil)
    if self.linkLine then self.linkLine:Hide() end
    if self.linkGlow then self.linkGlow:Hide() end
    if self.linkHl then self.linkHl:Hide() end
    self.linkHover, self.linkId, self.linkMode = nil, nil, nil
    if self.linkList then wipe(self.linkList) end
end


function P:LinkHover() return self.linkHover end
