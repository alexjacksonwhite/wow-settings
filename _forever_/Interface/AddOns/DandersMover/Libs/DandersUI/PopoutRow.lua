local addonName, NS = ...
local UI = NS.__DandersUI
if not UI then return end





































local CreateFrame, UIParent = CreateFrame, UIParent
local rawget, rawset, type, pairs, ipairs = rawget, rawset, type, pairs, ipairs
local xpcall, geterrorhandler, tostring = xpcall, geterrorhandler, tostring
local format = string.format
local tremove = table.remove
local max, min, ceil, floor = math.max, math.min, math.ceil, math.floor






local debugprofilestop = debugprofilestop or function() return 0 end

local function perfStart(host)
    if type(host) ~= "table" or not rawget(host, "_perfActive") then return nil end
    return debugprofilestop()
end

local function perfStop(host, name, t0)
    if not t0 then return end
    local p = rawget(host, "perf")
    if not p then return end
    p.counts[name] = (p.counts[name] or 0) + 1
    p.ms[name] = (p.ms[name] or 0) + (debugprofilestop() - t0)
end

local C_TEXT, C_TEXT_DIM = UI.Colors.text, UI.Colors.textDim
local C_ELEMENT, C_BORDER = UI.Colors.element, UI.Colors.border
local C_HOVER, C_BACKGROUND = UI.Colors.hover, UI.Colors.background



local C_NOTICE = UI.Colors.notice
local ICON_PATH = UI.MEDIA .. "Icons\\"






local M = UI.PopoutRow




local ROW_H   = M.slot
local PLATE_H = M.plate













local LINE_H, NAME_H      = M.lineH, M.nameH
local CONTROL_H, LINE_PAD = M.controlH, M.linePad
local CELL_GAP            = M.cellGap
local FOOTER_H            = M.footer
local MIN_CONTROL, SPLIT_CELL = M.minControl, M.splitCell








local DOT_W, DOT_GAP = 6, 4








local DIM_ALPHA = 0.4



local OFF_ALPHA = 0.5




local CAP_FRAC = 0.6



local DEFAULT_KEY = "DandersUI-popoutRow"



local function normColor(c)
    if type(c) ~= "table" then return nil end
    local r, g, b = c.r or c[1], c.g or c[2], c.b or c[3]
    if not (r and g and b) then return nil end
    return { r = r, g = g, b = b, a = c.a or c[4] or 1 }
end

local function safeCall(fn, ...)
    if type(fn) ~= "function" then return end
    local a, b = ...
    return xpcall(function() return fn(a, b) end, geterrorhandler())
end





local function resolveDB(v)
    if type(v) == "function" then return v() end
    return v
end









local function storeFor(host)
    local s = rawget(host, "_popoutRows")
    if not s then
        s = { shared = {}, pinned = {} }
        rawset(host, "_popoutRows", s)
    end
    return s
end


















local function syncRowPaneHeight(po)
    local rec = po._rowActive
    if not rec or rec.scroll then return po end
    rec.h = max(rec.pane:GetHeight() or 0, 1)
    po.content:SetHeight(rec.h)
    po:Resize()
    return po
end






























local function cascadeActivePane(po, c)
    local rec = po._rowActive
    if not rec then return end
    c = c or po:GetAccent()
    local a = c.a or 1
    if rec.tR == c.r and rec.tG == c.g and rec.tB == c.b and rec.tA == a then return end
    po:CascadeInto(rec.pane, c)
    rec.tR, rec.tG, rec.tB, rec.tA = c.r, c.g, c.b, a
end















































local function parkPane(po, rec)
    if not rec or rec.parked then return end
    local dock = po._rowDock
    if not dock or not rec.mounted then return end
    for _, f in ipairs(rec.mounted) do f:SetParent(dock) end
    rec.parked = true
end




local function adoptPane(po, rec)
    if not rec or not rec.parked then return end
    local mount = po._rowMount
    if not mount or not rec.mounted then return end
    for _, f in ipairs(rec.mounted) do
        f:SetParent(mount)
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", mount, "TOPLEFT", 0, 0)
    end
    rec.parked = nil
end




local function mountBare(po, content)
    local mount = CreateFrame("Frame", nil, content)
    mount:SetPoint("TOPLEFT", 0, 0)
    mount:SetWidth(po.width or UI.PopoutContentWidth)
    mount:SetHeight(1)
    po._rowMount = mount


    local dock = CreateFrame("Frame")
    dock:Hide()
    po._rowDock = dock
    po._rowPanes = {}
    po._rowActive = nil



    mount.dfCascadeInto = function(c) cascadeActivePane(po, c) end


    po.SyncRowPaneHeight = syncRowPaneHeight
end

local function capHeight()
    return (UIParent:GetHeight() or 0) * CAP_FRAC
end
































local function armGate(w)
    if w._dfGateApply then return end
    local native = w.SetEnabled
    if type(native) ~= "function" then return end








    local wanted = true
    if type(w.enabled) == "boolean" then
        wanted = w.enabled
    elseif type(w.IsEnabled) == "function" then
        local ok, v = xpcall(function() return w:IsEnabled() end, geterrorhandler())
        if ok and type(v) == "boolean" then wanted = v end
    end
    w._dfGateWanted = wanted
    w._dfGateApply = function(enabled) return native(w, enabled) end
    w.SetEnabled = function(self, enabled)
        enabled = enabled and true or false
        self._dfGateWanted = enabled
        if self._dfGateShut then return self end
        return native(self, enabled)
    end
    return true
end





local function mouseOn(w)
    if type(w.IsMouseEnabled) ~= "function" then return nil end
    local ok, v = xpcall(function() return w:IsMouseEnabled() end, geterrorhandler())
    if ok and type(v) == "boolean" then return v end
    return nil
end







local function rewire(po, rec)
    local pane = rec.pane






    for _, g in ipairs(rec.groups) do safeCall(g.RefreshChildStates, g) end
    if type(pane.RefreshChildStates) == "function" then
        return safeCall(pane.RefreshChildStates, pane)
    end
    local db = po.host and po.host:Call("getSettingsDB")
    for _, w in ipairs(rec.kids) do
        if type(w.RefreshChildStates) == "function" then
            safeCall(w.RefreshChildStates, w)
        elseif type(w.refreshContent) == "function" then
            safeCall(w.refreshContent, w, db)
        end
    end
end




local function gatePane(po, rec, shut)
    shut = shut and true or false
    if rec.gateShut == shut then return end
    rec.gateShut = shut
    for _, w in ipairs(rec.kids) do
        if w._dfGateApply then
            w._dfGateShut = shut or nil



            if shut then w._dfGateApply(false) else w._dfGateApply(w._dfGateWanted) end
        else



            if shut then
                if w._dfGateAlpha == nil and type(w.GetAlpha) == "function" then
                    w._dfGateAlpha = w:GetAlpha() or 1
                end
                if type(w.SetAlpha) == "function" then w:SetAlpha(DIM_ALPHA) end
                if mouseOn(w) then
                    w._dfGateMouse = true
                    w:EnableMouse(false)
                end
            else
                if type(w.SetAlpha) == "function" then w:SetAlpha(w._dfGateAlpha or 1) end
                w._dfGateAlpha = nil
                if w._dfGateMouse then
                    w._dfGateMouse = nil
                    w:EnableMouse(true)
                end
            end
        end
    end
    if not shut then rewire(po, rec) end
end



local function syncGate(po, row, rec)
    rec = rec or (po._rowPanes and po._rowPanes[row])
    if not rec then return end
    local shut = not row._Read()
















    if not shut and rawget(row, "_gateWhenDisabled")
                and rawget(row, "_enabled") == false then
        shut = true
    end
    gatePane(po, rec, shut)









    if po.SetFooterGated then po:SetFooterGated(shut) end
end










local function paneFor(po, row)
    local panes = po._rowPanes
    if not panes then panes = {}; po._rowPanes = panes end
    local rec = panes[row]
    if rec then return rec, false end




    local t0 = perfStart(po.host)

    local width = po.width or UI.PopoutContentWidth
    local pane = CreateFrame("Frame", nil, po._rowMount)
    pane:SetPoint("TOPLEFT", 0, 0)
    pane:SetWidth(width)
    pane:SetHeight(1)


    safeCall(row._build, po, pane)
    local h = max(pane:GetHeight() or 0, 1)































    local kids, groups = {}, {}
    local controls = 0
    local function take(w)
        kids[#kids + 1] = w
        armGate(w)
        if w._dfGateApply then controls = controls + 1 end
    end
    if type(pane.GetChildren) == "function" then
        for _, w in ipairs({ pane:GetChildren() }) do
            if type(w) == "table" then
                local entries = rawget(w, "isSettingsGroup") and rawget(w, "groupChildren")
                if type(entries) == "table" then
                    groups[#groups + 1] = w
                    for _, entry in ipairs(entries) do
                        local cw = entry and entry.widget
                        if type(cw) == "table" then take(cw) end
                    end
                else
                    take(w)
                end
            end
        end
    end




    rec = { pane = pane, host = pane, h = h, kids = kids, groups = groups, gateShut = false }

    local cap = capHeight()
    if cap > 0 and h > cap then
        local sf = CreateFrame("ScrollFrame", nil, po._rowMount, "ScrollFrameTemplate")
        sf:SetPoint("TOPLEFT", 0, 0)
        sf:SetWidth(width)
        sf:SetHeight(cap)



        if sf.SetScrollChild then sf:SetScrollChild(pane) end
        if UI.StyleScrollBar then UI.StyleScrollBar(sf) end
        pane:ClearAllPoints()
        pane:SetPoint("TOPLEFT", 0, 0)
        rec.host, rec.h, rec.scroll = sf, cap, sf
    end





    local mounted = { rec.host }
    if rec.pane ~= rec.host and type(rec.pane.GetParent) == "function"
       and rec.pane:GetParent() == po._rowMount then
        mounted[#mounted + 1] = rec.pane
    end
    rec.mounted = mounted

    rec.host:Hide()
    panes[row] = rec


    syncGate(po, row, rec)











    if row._count then
        local n = controls
        if n ~= row._count then
            local dbg = po.host:Call("debug", "popoutrow")
            if dbg then
                dbg(format("%s: declared %s controls, mounted %s",
                           tostring(row._label), tostring(row._count), tostring(n)))
            end
        end
    end
    perfStop(po.host, "popoutrow:paneBuild", t0)
    return rec, true
end




local function syncHeader(row, po)
    local cb = po._hdrToggle
    if cb then
        cb:SetShown(row._hasToggle)
        cb:SetChecked(row._Read())
    end
    local badge = po._hdrBadge
    if badge then badge:SetText(row._count and tostring(row._count) or "") end
end








local function bindRow(po, row)
    local prev = po._boundRow
    if prev and prev ~= row and prev._bound then prev._bound[po] = nil end
    po._boundRow = row
    row._bound[po] = true
    po:SetHeader(row._title)
    po:SetAccent(row._accent)




    if po.SetActions then po:SetActions(row._actions) end
    syncHeader(row, po)
    if prev and prev ~= row then safeCall(prev._SyncActive) end
    safeCall(row._SyncActive)
end


local function swapTo(po, row)
    local t0 = perfStart(po.host)
    local prev = po._rowActive
    local rec = paneFor(po, row)



    syncGate(po, row, rec)



    if prev and prev ~= rec then
        prev.host:Hide()
        parkPane(po, prev)
    end


    adoptPane(po, rec)
    rec.pane:Show()
    rec.host:Show()
    po._rowActive = rec





    if not rec.scroll then rec.h = max(rec.pane:GetHeight() or 0, 1) end
    po.content:SetHeight(rec.h)
    po:Resize()





    bindRow(po, row)
    perfStop(po.host, "popoutrow:swap", t0)
    return rec
end






local HDR_CHECK, HDR_TICK = 14, 8
local function buildHeaderControls(host, po, bar)
    local cb = CreateFrame("CheckButton", nil, bar, "BackdropTemplate")
    host:StyleCheckButton(cb, { size = HDR_CHECK, checkSize = HDR_TICK, themeRoot = bar })
    cb:SetScript("OnClick", function(self)


        local row = po._boundRow
        if row then row._Write(self:GetChecked() and true or false) end
    end)
    po._hdrToggle = cb




    local badge = host:CreateLabelNative(bar, { size = M.badgeSize, color = C_TEXT_DIM })
    badge:SetWidth(M.badgeW)
    if badge.SetJustifyH then badge:SetJustifyH("RIGHT") end
    po._hdrBadge = badge
    return cb, badge
end



















local function livePanel(row)
    local pinned, loose
    for po in pairs(row._bound) do
        if po and not po.closed and po._boundRow == row then
            if po.pinned then pinned = pinned or po else loose = loose or po end
        end
    end
    return pinned or loose
end












local function closeLoosePanels(row, reason)
    local doomed
    for po in pairs(row._bound) do
        if po and not po.closed and not po.pinned and po._boundRow == row then
            doomed = doomed or {}
            doomed[#doomed + 1] = po
        end
    end
    if not doomed then return end
    for _, po in ipairs(doomed) do
        if not po.closed then po:Close(reason or "source") end
    end
end

local function forgetInstance(host, po, reason)
    local s = storeFor(host)
    if s.shared[po.key] == po then s.shared[po.key] = nil end
    for i = #s.pinned, 1, -1 do
        if s.pinned[i] == po then tremove(s.pinned, i) end
    end
    local row = po._boundRow
    if row then
        if row._bound then row._bound[po] = nil end
        if row.popout == po then row.popout = nil end
    end
    po._boundRow = nil


    if row then safeCall(row._SyncActive) end






    if row and row._onClose then safeCall(row._onClose, row, reason) end
end

















































































































function UI:CreatePopoutRow(parent, opts)
    local host = self
    opts = opts or {}
    local L = host.hooks and host.hooks.L





    local row = CreateFrame("Button", nil, parent)




    local START_H = (opts.compact and (M.plateCompact + M.gapCompact)) or ROW_H
    row:SetSize(260, START_H)
    row.preferredHeight = START_H
    row.fixedRowHeight = true

















    row.popoutInset = { 0, 0, 0, opts.compact and M.gapCompact or M.gap }

    row._label   = opts.label or ""
    row._title   = opts.title or row._label
    row._count   = opts.count


    row._gateWhenDisabled = opts.gateWhenDisabled and true or nil
    row._modified = (type(opts.modified) == "function") and opts.modified or nil
    row._actions = (type(opts.actions) == "table") and opts.actions or nil
    row._build   = opts.build
    row._window  = opts.window
    row._clipTo  = opts.clipTo


    row._tetherTo = opts.tetherTo
    row._key     = opts.popoutKey or DEFAULT_KEY
    row._accent  = normColor(opts.accent)
    row._onClose = (type(opts.onClose) == "function") and opts.onClose or nil
    row._recyclePinned = opts.recyclePinned and true or nil
    row._hasToggle = opts.toggle ~= nil
    row._bound   = {}
    local offText = opts.offText or (L and L["Off"]) or "Off"

























    row._compact = opts.compact and true or false
    row._strip = (not row._compact) and (opts.footerStrip and true or false) or false





    local HEAD_H = row._compact and M.plateCompact
                   or (row._strip and M.plateStrip or PLATE_H)














    local plate = CreateFrame("Frame", nil, row, "BackdropTemplate")
    plate:SetPoint("TOPLEFT", 0, 0)
    plate:SetPoint("TOPRIGHT", 0, 0)
    plate:SetHeight(HEAD_H)
    row.plate = plate















    local plateSurface

    local function applyPlateShape()
        local s = row._surface
        if not s then
            plateSurface = nil
            UI:RemoveRoundedChrome(plate)



            host:CreateElementBackdrop(plate, {
                bgColor     = { C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, M.restFill },
                borderColor = { C_BORDER.r, C_BORDER.g, C_BORDER.b, M.restBorder },
            })



            row.popoutRadius = nil
            return
        end
        plateSurface = UI:ApplyRoundedChrome(plate, {
            radius      = s.radius,


            borderWidth = s.rowBorderWidth or s.borderWidth,
            fill        = { C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, M.restFill },
            border      = { C_BORDER.r, C_BORDER.g, C_BORDER.b, M.restBorder },
        })
        row.popoutRadius = s.radius
    end

    local function paintPlate(fr, fg, fb, fa, br, bg, bb, ba)
        if plateSurface then
            plateSurface:SetFillColor(fr, fg, fb, fa)
            plateSurface:SetBorderColor(br, bg, bb, ba)
        else
            plate:SetBackdropColor(fr, fg, fb, fa)
            plate:SetBackdropBorderColor(br, bg, bb, ba)
        end
    end

    row._surface = UI.ResolveSurfaceStyle(host, opts.surface)
    applyPlateShape()

















    local PAD_X = row._compact and M.padCompact or M.padX
    local ROW_LABEL_X = PAD_X + (row._hasToggle and (M.check + M.labelGap) or 0)
    row._padX, row._labelX = PAD_X, ROW_LABEL_X

    local cb
    if row._hasToggle then
        cb = CreateFrame("CheckButton", nil, plate, "BackdropTemplate")
        cb:SetPoint("LEFT", plate, "LEFT", PAD_X, 0)
        host:StyleCheckButton(cb, { size = M.check, checkSize = M.checkTick,
                                    accent = row._accent, themeRoot = parent })
        row.checkButton = cb
    end







    local chevron = plate:CreateTexture(nil, "OVERLAY")
    chevron:SetSize(M.chevron, M.chevron)
    chevron:SetPoint("RIGHT", plate, "RIGHT", -PAD_X, 0)
    chevron:SetTexture(ICON_PATH .. "chevron_right.png")
    chevron:SetVertexColor(1, 1, 1, 0.5)
    row.chevron = chevron










    local badgePill = CreateFrame("Frame", nil, plate, "BackdropTemplate")
    badgePill:SetSize(M.badgeW, M.badgeH)
    badgePill:SetPoint("RIGHT", chevron, "LEFT", -M.colGap, 0)
    host:CreateElementBackdrop(badgePill, {
        bgColor     = { C_BACKGROUND.r, C_BACKGROUND.g, C_BACKGROUND.b, M.badgeFill },
        borderColor = { C_BORDER.r, C_BORDER.g, C_BORDER.b, M.badgeBorder },
    })
    row.badgePill = badgePill

    local badge = host:CreateLabelNative(badgePill, { size = M.badgeSize, color = C_TEXT_DIM })
    badge:SetPoint("LEFT", badgePill, "LEFT", 0, 0)
    badge:SetPoint("RIGHT", badgePill, "RIGHT", 0, 0)
    if badge.SetJustifyH then badge:SetJustifyH("CENTER") end
    badge:SetText(row._count and tostring(row._count) or "")
    row.badge = badge












    local modTick = badgePill:CreateTexture(nil, "OVERLAY")
    modTick:SetSize(M.modTick, M.modTick)
    modTick:SetTexture(ICON_PATH .. "dot.png")
    modTick:SetVertexColor(C_NOTICE.r, C_NOTICE.g, C_NOTICE.b)
    modTick:SetPoint("CENTER", badgePill, "TOPRIGHT", 0, 0)
    modTick:Hide()
    row.modifiedTick = modTick





    badgePill:SetShown(row._count ~= nil)

    local gear = plate:CreateTexture(nil, "OVERLAY")
    gear:SetSize(M.gear, M.gear)
    gear:SetPoint("RIGHT", badgePill, "LEFT", -M.colGap, 0)
    gear:SetTexture(ICON_PATH .. "settings.png")
    gear:SetVertexColor(1, 1, 1, 0.6)
    row.gear = gear

    local label = host:CreateLabelNative(plate, { size = M.labelSize, color = C_TEXT })
    label:SetText(row._label)



    label:SetPoint("LEFT", plate, "LEFT", ROW_LABEL_X, 0)
    label:SetJustifyH("LEFT")
    if label.SetWordWrap then label:SetWordWrap(false) end
    row.label = label







    local summary = host:CreateLabelNative(plate, { size = M.summarySize, color = C_TEXT_DIM })
    summary:SetPoint("LEFT", label, "RIGHT", M.colGap, 0)
    summary:SetPoint("RIGHT", gear, "LEFT", -M.colGap, 0)
    summary:SetJustifyH("RIGHT")
    if summary.SetWordWrap then summary:SetWordWrap(false) end
    row.summary = summary






































    local strip
    local stripFill, stripLine
    local stripClip, stripShape
    local stripSurface
    local stripCount

    if row._strip then
        strip = CreateFrame("Button", nil, plate)
        strip:SetPoint("BOTTOMLEFT", plate, "BOTTOMLEFT", 0, 0)
        strip:SetPoint("BOTTOMRIGHT", plate, "BOTTOMRIGHT", 0, 0)
        strip:SetHeight(FOOTER_H)





        strip:EnableMouse(true)
        row.footerStrip = strip













        strip.popoutOutline = false


























        stripFill = strip:CreateTexture(nil, "BACKGROUND")
        stripFill:SetPoint("TOPLEFT", strip, "TOPLEFT", 0, -1)
        stripFill:SetPoint("BOTTOMRIGHT", strip, "BOTTOMRIGHT", 0, 0)

        stripClip = CreateFrame("Frame", nil, strip)
        stripClip:SetPoint("TOPLEFT", strip, "TOPLEFT", 0, -1)
        stripClip:SetPoint("BOTTOMRIGHT", strip, "BOTTOMRIGHT", 0, 0)
        stripClip:SetHeight(FOOTER_H - 1)
        stripClip:EnableMouse(false)
        if stripClip.SetClipsChildren then stripClip:SetClipsChildren(true) end


















        strip:SetFrameLevel(plate:GetFrameLevel() + 1)
        stripClip:SetFrameLevel(plate:GetFrameLevel())
        row._stripClip = stripClip

        stripShape = CreateFrame("Frame", nil, stripClip)
        stripShape:SetHeight(FOOTER_H - 1 + M.stripArc)
        stripShape:EnableMouse(false)
        row._stripShape = stripShape

        row._ApplyStripShape = function()
            local s = row._surface






            stripFill:SetShown(s == nil)
            stripClip:SetShown(s ~= nil)
            strip:SetFrameLevel(plate:GetFrameLevel() + 1)
            stripClip:SetFrameLevel(plate:GetFrameLevel())
            if not s then

                if stripSurface then stripSurface:Hide() end
                return
            end





            local bw = s.rowBorderWidth or s.borderWidth or 0
            stripShape:ClearAllPoints()
            stripShape:SetPoint("BOTTOMLEFT", stripClip, "BOTTOMLEFT", bw, bw)
            stripShape:SetPoint("BOTTOMRIGHT", stripClip, "BOTTOMRIGHT", -bw, bw)
            stripShape:SetHeight(FOOTER_H - 1 + M.stripArc - bw)
            stripSurface = UI:CreateRoundedSurface(stripShape, {
                radius = s.radius,


                border = false,
                fill   = { C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, M.footerFill },
            })
            stripSurface:Show()
        end
        row._ApplyStripShape()



        stripLine = strip:CreateTexture(nil, "BORDER")
        stripLine:SetPoint("TOPLEFT", strip, "TOPLEFT", 0, 0)
        stripLine:SetPoint("TOPRIGHT", strip, "TOPRIGHT", 0, 0)
        stripLine:SetHeight(1)


        row._stripFill, row._stripLine = stripFill, stripLine




        row._PaintStrip = function(r, g, b, a)
            if row._surface and stripSurface then stripSurface:SetFillColor(r, g, b, a)
            else stripFill:SetColorTexture(r, g, b, a) end
        end






        stripCount = host:CreateLabelNative(strip, { size = M.badgeSize, color = C_TEXT_DIM })
        if stripCount.SetJustifyH then stripCount:SetJustifyH("RIGHT") end
        if stripCount.SetWordWrap then stripCount:SetWordWrap(false) end
        row.stripCount = stripCount

        stripCount:SetPoint("RIGHT", chevron, "LEFT", -M.colGap, 0)
    end












    local function anchorClusterToStrip()
        chevron:ClearAllPoints()
        chevron:SetPoint("RIGHT", strip, "RIGHT", -M.padX, 0)
        gear:ClearAllPoints()
        gear:SetPoint("RIGHT", stripCount, "LEFT", -M.colGap, 0)













        badgePill:Hide()
        modTick:SetParent(strip)
        modTick:ClearAllPoints()
        modTick:SetPoint("LEFT", chevron, "RIGHT", M.modTickGap, 0)
    end



















    local function anchorClusterToPlate(reparent)
        badgePill:Hide()
        gear:ClearAllPoints()
        gear:SetPoint("RIGHT", chevron, "LEFT", -M.colGap, 0)



        if reparent then modTick:SetParent(plate) end
        modTick:ClearAllPoints()
        modTick:SetPoint("LEFT", chevron, "RIGHT", M.modTickGap, 0)
    end

    if row._strip then anchorClusterToStrip() end
    if row._compact then anchorClusterToPlate(false) end





    local stripLive = row._strip







    local hoists = nil
    local hoistCells = nil
    local shownHoists = 0
















    local inlineFrame = nil
    local inlineMeasure = nil
    local inlineShown = false























    local function paintStripCount()
        if not stripCount then return end



        local provider = rawget(row, "_countProvider")
        if provider then







            local left = inlineShown and 0 or max(provider() or 0, 0)
            if left == 0 and (shownHoists > 0 or inlineShown) then
                stripCount:SetText((L and L["Pin settings in popout"])
                                   or "Pin settings in popout")
            else
                stripCount:SetText(format((L and L["%d more settings"]) or "%d", left))
            end
            return
        end
        if not row._count then stripCount:SetText("") return end
        local left = max(row._count - shownHoists, 0)
        local fmt = L and L["%d more settings"]
        stripCount:SetText(format(fmt or "%d", left))
    end







    local function paneIsEmpty()




        if inlineShown then return true end
        local provider = rawget(row, "_countProvider")
        if not provider then return false end
        if shownHoists <= 0 then return false end
        return (provider() or 0) <= 0
    end


















    local function buttonCountText()
        local provider = rawget(row, "_countProvider")
        local n
        if provider then n = max(provider() or 0, 0) else n = row._count end
        if type(n) ~= "number" or n <= 0 then return "" end
        return format((L and L["%d settings"]) or "%d settings", n)
    end

    local function paintSummary()
        if row._toggledOn == nil then return end
        local text
        if row._toggledOn then





























            if stripLive then
                text = ""
            elseif row._buttonRow then
                text = buttonCountText()
            else
                text = opts.summary and opts.summary(resolveDB(opts.db)) or ""
            end
        else
            text = offText
        end
        summary:SetText(text or "")
    end




    local function hoistVisible(h, db)
        if type(h.visible) ~= "function" then return true end
        local ok = h.visible(db)
        return ok and true or false
    end






























    local shapeSet = false
    local function applyShape()
        if not strip then return false end
        local button = not inlineFrame and not (hoists and #hoists > 0)
        if shapeSet and button == row._buttonRow then return false end
        shapeSet = true
        row._buttonRow = button
        stripLive = not button
        strip:SetShown(not button)
        HEAD_H = button and M.plateCompact or M.plateStrip
        if button then anchorClusterToPlate(true) else anchorClusterToStrip() end



        local on = row._toggledOn ~= false
        if stripLive then
            local acc = row._accent or host:GetAccent()
            gear:SetVertexColor(acc.r, acc.g, acc.b, on and 1 or OFF_ALPHA)
            chevron:SetVertexColor(acc.r, acc.g, acc.b, on and 1 or OFF_ALPHA)
        else
            gear:SetVertexColor(1, 1, 1, on and 0.6 or OFF_ALPHA * 0.6)
            chevron:SetVertexColor(1, 1, 1, on and 0.5 or OFF_ALPHA * 0.5)
        end
        return true
    end









    local function plateLayout()
        if not (strip or hoists or inlineFrame) then return end



        local shapeMoved = applyShape()

        local db = resolveDB(opts.db)






        local plateW = plate:GetWidth() or 0
        if not plateW or plateW <= 0 then plateW = row:GetWidth() or 0 end
        if not plateW or plateW <= 0 then plateW = UI.PopoutContentWidth or 260 end
        local padX = row._padX or M.padX
        local lineW = plateW - 2 * padX










        local perLine = 0
        if lineW >= 2 * SPLIT_CELL + CELL_GAP then perLine = 2
        elseif lineW >= MIN_CONTROL then perLine = 1 end


        local live = {}
        for i, h in ipairs(hoists or {}) do
            if hoistCells[i] and hoistVisible(h, db) then live[#live + 1] = i end
        end



        if perLine == 0 then live = {} end

        shownHoists = #live






        local keys = row._shownKeys
        if not keys then keys = {}; row._shownKeys = keys end
        for k in pairs(keys) do keys[k] = nil end







        local shownSig = ""
        for _, idx in ipairs(live) do
            local key = hoists[idx] and hoists[idx].key
            if type(key) == "string" then
                keys[key] = true
                shownSig = shownSig .. key .. ","
            end
        end







        if shownSig ~= (row._shownSig or "") then
            row._shownSig = shownSig



            local announce = rawget(row, "_onShownKeys")
            if announce then announce(row, keys) end
        end

        local lines = (perLine > 0) and ceil(shownHoists / perLine) or 0
        local cellW = (perLine == 2) and floor((lineW - CELL_GAP) / 2) or lineW







        local sig = cellW .. "|" .. perLine .. "|" .. table.concat(live, ",")
        if sig ~= row._hoistSig then
            row._hoistSig = sig
            for i = 1, #(hoists or {}) do
                local cell = hoistCells[i]
                if cell then cell:Hide() end
            end
            for n, idx in ipairs(live) do
                local cell = hoistCells[idx]
                local lineN = ceil(n / perLine)
                local col   = (n - 1) % perLine
                cell:SetSize(cellW, LINE_H)
                cell:ClearAllPoints()
                cell:SetPoint("TOPLEFT", plate, "TOPLEFT",
                              padX + col * (cellW + CELL_GAP),
                              -(HEAD_H + (lineN - 1) * LINE_H))



                local h = hoists[idx]
                if h.control then
                    h.control:SetSize(max(cellW, 1),
                                      (h.kind == "slider") and M.sliderH or M.dropdownH)
                end














                local hit = h.control and rawget(h.control, "dfTooltipHit")
                if hit and h.nameBox and h.nameText then
                    local w = h.nameText.GetStringWidth and h.nameText:GetStringWidth() or 0
                    hit:ClearAllPoints()
                    hit:SetPoint("TOPLEFT", h.nameBox, "TOPLEFT", 0, 0)
                    hit:SetPoint("BOTTOMLEFT", h.nameBox, "BOTTOMLEFT", 0, 0)
                    hit:SetWidth(max(min(w, cellW), 1))
                    hit:SetFrameLevel((h.nameBox:GetFrameLevel() or 0) + 1)
                end














                local ctrl = h.control
                if ctrl then
                    ctrl.modifiedDotMaxX = max(cellW - DOT_W - DOT_GAP, 0)



                    local dotUpdate = rawget(ctrl, "UpdateModifiedDot")
                    if type(dotUpdate) == "function" then dotUpdate(ctrl) end
                end
                cell:Show()
            end
        end



















        local inlineH, inlineTop = 0, 0
        inlineShown = false
        if inlineFrame then
            if row._toggledOn ~= false and lineW > 0 then
                inlineTop = HEAD_H + lines * LINE_H + LINE_PAD





                local t0 = perfStart(host)
                inlineH = max(inlineMeasure and inlineMeasure(lineW) or 0, 0)
                perfStop(host, "popoutrow:inline", t0)
                inlineShown = inlineH > 0
            end
            if inlineShown then






                inlineFrame:ClearAllPoints()
                inlineFrame:SetPoint("TOPLEFT", plate, "TOPLEFT", padX, -inlineTop)
                inlineFrame:SetSize(lineW, inlineH)
                inlineFrame:Show()
            else
                inlineFrame:Hide()
            end
        end









        local bodyH = lines * LINE_H
        if inlineShown then bodyH = (inlineTop - HEAD_H) + inlineH end
        local plateH = HEAD_H + bodyH
                     + ((bodyH > 0) and LINE_PAD or 0)
                     + (stripLive and FOOTER_H or 0)
        local headDY = (plateH - HEAD_H) / 2
        if plate:GetHeight() ~= plateH then plate:SetHeight(plateH) end










        if shapeMoved or headDY ~= (row._headDY or 0) then
            row._headDY = headDY
            if cb then
                cb:ClearAllPoints()
                cb:SetPoint("LEFT", plate, "LEFT", padX, headDY)
            end
            label:ClearAllPoints()
            label:SetPoint("LEFT", plate, "LEFT", row._labelX, headDY)
            summary:ClearAllPoints()
            summary:SetPoint("LEFT", label, "RIGHT", M.colGap, 0)
            if stripLive then


                summary:SetPoint("RIGHT", plate, "RIGHT", -padX, headDY)
            else
                summary:SetPoint("RIGHT", gear, "LEFT", -M.colGap, 0)
                chevron:ClearAllPoints()
                chevron:SetPoint("RIGHT", plate, "RIGHT", -padX, headDY)
            end
        end

        local slotH = plateH + (row._compact and M.gapCompact or M.gap)






        if row:GetHeight() ~= slotH then row:SetHeight(slotH) end
        if row.preferredHeight ~= slotH then
            row.preferredHeight = slotH





            row.layoutHeight = slotH
            if host.RelayoutHost then host:RelayoutHost(row, slotH) end
        end

        paintStripCount()

        paintSummary()
    end
    row._LayoutPlate = plateLayout














    local function onRowSizeChanged(self, w)
        w = w or self:GetWidth()
        if w == row._laidOutAt then return end
        row._laidOutAt = w
        plateLayout()
    end















    local function paintState()
        local on = row._Read()
        local active = row._active
        local accent = row._accent or host:GetAccent()








        local plateHover = row._hovered and not stripLive
        if active then
            paintPlate(accent.r, accent.g, accent.b,
                       plateHover and M.activeHover or M.activeFill,
                       accent.r, accent.g, accent.b, M.activeBorder)
        else
            local f = plateHover and C_HOVER or C_ELEMENT
            paintPlate(f.r, f.g, f.b,
                       plateHover and M.hoverFill or M.restFill,
                       C_BORDER.r, C_BORDER.g, C_BORDER.b, M.restBorder)
        end



        local c = (not on) and C_TEXT_DIM or (active and accent or C_TEXT)
        label:SetTextColor(c.r, c.g, c.b, 1)






        if stripFill then







            local hovered = row._stripHovered
            if active then
                row._PaintStrip(accent.r, accent.g, accent.b,
                                hovered and M.footerOnHover or M.footerOn)
                stripLine:SetColorTexture(accent.r, accent.g, accent.b, M.activeBorder)
            else




                local f = hovered and C_HOVER or C_ELEMENT
                row._PaintStrip(f.r, f.g, f.b, hovered and M.footerHover or M.footerFill)
                stripLine:SetColorTexture(C_BORDER.r, C_BORDER.g, C_BORDER.b, M.footerBorder)
            end
            stripCount:SetTextColor(accent.r, accent.g, accent.b, on and 1 or OFF_ALPHA)
        end
    end






    function row._SyncActive()
        local active = false
        for po in pairs(row._bound) do
            if po and not po.closed and po._boundRow == row then
                active = true
                break
            end
        end
        if row._active == active then return end
        row._active = active
        paintState()
    end





    function row._Read()
        local t = opts.toggle
        if not t then return true end
        if t.get then return t.get() and true or false end
        local tdb = resolveDB(t.db or opts.db)
        if tdb and t.key then return tdb[t.key] and true or false end
        return false
    end

















    function row._Write(v)
        v = v and true or false
        local t = opts.toggle
        if t then
            if t.set then safeCall(t.set, v)
            else
                local tdb = resolveDB(t.db or opts.db)
                if tdb and t.key then
                    if host:Call("interceptWrite", tdb, t.key, v) then







                        row.Refresh()
                        return
                    end
                    tdb[t.key] = v







                    host:Call("onSettingWritten", tdb, t.key, v, row._title, opts.onToggle)
                end
            end
        end
        safeCall(opts.onToggle, v)
        row.Refresh()
    end

    local function isEnabled(db)
        if row._enabledOverride ~= nil then return row._enabledOverride end
        local e = opts.enabled
        if e == nil then return true end
        if type(e) == "function" then return e(db) and true or false end
        return e and true or false
    end





    function row.Refresh()
        local db = resolveDB(opts.db)
        local on = row._Read()
        local enabled = isEnabled(db)
        row._toggledOn, row._enabled = on, enabled

        if cb then
            cb:SetChecked(on)
            cb:SetEnabled(enabled)
        end





        paintSummary()










        if row._modified then modTick:SetShown(row._modified(db) and true or false) end












        for _, h in ipairs(hoists or {}) do
            local w = h.control
            if w then
                if type(w.refreshValue) == "function" then safeCall(w.refreshValue, w)
                elseif type(w.RefreshValue) == "function" then safeCall(w.RefreshValue, w)
                elseif type(w.Refresh) == "function" then safeCall(w.Refresh, w) end
            end
        end



        plateLayout()




        row:SetAlpha(enabled and 1 or DIM_ALPHA)

        paintState()
        summary:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, on and 1 or 0.7)
        if stripLive then





            local acc = row._accent or host:GetAccent()
            gear:SetVertexColor(acc.r, acc.g, acc.b, on and 1 or OFF_ALPHA)
            chevron:SetVertexColor(acc.r, acc.g, acc.b, on and 1 or OFF_ALPHA)
            paintStripCount()
        else
            gear:SetVertexColor(1, 1, 1, on and 0.6 or OFF_ALPHA * 0.6)
            chevron:SetVertexColor(1, 1, 1, on and 0.5 or OFF_ALPHA * 0.5)
        end

        for po in pairs(row._bound) do
            if po and not po.closed and po._boundRow == row then
                syncHeader(row, po)




                syncGate(po, row)
            end
        end
    end
    row.refreshContent = row.Refresh




    function row:SetEnabled(enabled)
        row._enabledOverride = enabled and true or false
        row.Refresh()
        return row
    end






    function row:SetModifiedCheck(fn)
        row._modified = (type(fn) == "function") and fn or nil
        if not row._modified then modTick:Hide() end
        row.Refresh()
        return row
    end








    function row:SetActions(list)
        row._actions = (type(list) == "table") and list or nil
        for po in pairs(row._bound) do
            if po and not po.closed and po._boundRow == row and po.SetActions then
                po:SetActions(row._actions)
            end
        end
        return row
    end
































    function row:SetHoistedControls(list)
        if type(list) ~= "table" then return row end
        hoists, hoistCells = {}, {}


        row._hoistSig = nil



        row._hoists, row._hoistCells = hoists, hoistCells
        for _, h in ipairs(list) do
            if type(h) == "table" and type(h.name) == "string" then
                local n = #hoists + 1
                hoists[n] = h






                local cell = CreateFrame("Frame", nil, plate)
                cell:SetSize(SPLIT_CELL, LINE_H)
                hoistCells[n] = cell
















                local nameBox = CreateFrame("Frame", nil, cell)
                nameBox:SetPoint("TOPLEFT", cell, "TOPLEFT", 0, 0)
                nameBox:SetPoint("TOPRIGHT", cell, "TOPRIGHT", 0, 0)
                nameBox:SetHeight(NAME_H)
                nameBox:EnableMouse(false)
                h.nameBox = nameBox

                local nameFS = host:CreateLabelNative(nameBox, { size = M.nameSize, color = C_TEXT_DIM })
                nameFS:SetText((h.name:upper()))
                nameFS:SetPoint("LEFT", nameBox, "LEFT", 0, 0)
                nameFS:SetPoint("RIGHT", nameBox, "RIGHT", 0, 0)


                if nameFS.SetJustifyH then nameFS:SetJustifyH("LEFT") end
                if nameFS.SetWordWrap then nameFS:SetWordWrap(false) end
                h.nameText = nameFS





                local dbRef = (type(h.db) == "table" and type(h.key) == "string")
                              and { db = h.db, key = h.key } or nil























                local nameH = nameBox:GetHeight() or 0
                local hitBox = (h.tooltip ~= nil and nameH > 0) and nameBox or nil

                local c
                if h.kind == "dropdown" then




                    c = host:CreateDropdownNative(cell, {
                        label       = h.name,
                        inline      = true,
                        options     = h.options,
                        optionsFunc = h.optionsFunc,
                        get         = (not dbRef) and h.get or nil,
                        set         = (not dbRef) and h.set or nil,
                        dbRef       = dbRef,
                        onChanged   = h.onChanged,
                        accent      = row._accent,
                        tooltip     = h.tooltip,
                        tooltipHit   = hitBox,
                        noTooltipHit = (hitBox == nil),
                    })

                    c:ClearAllPoints()
                    c:SetPoint("TOPRIGHT", cell, "TOPRIGHT", 0,
                               -(NAME_H + (CONTROL_H - M.dropdownH) / 2))
                elseif h.kind == "slider" then
                    c = host:CreateSliderNative(cell, {
                        label       = h.name,
                        min         = h.min, max = h.max, step = h.step,
                        get         = (not dbRef) and h.get or nil,
                        set         = (not dbRef) and h.set or nil,
                        dbRef       = dbRef,
                        onChanged   = h.onChanged,
                        lightweight = h.lightweight,
                        accent      = row._accent,
                        tooltip     = h.tooltip,
                        tooltipHit   = hitBox,
                        noTooltipHit = (hitBox == nil),
                    })


                    if c.label then c.label:Hide() end








                    c:ClearAllPoints()
                    c:SetPoint("TOPRIGHT", cell, "TOPRIGHT", 0,
                               -(NAME_H + CONTROL_H / 2) + M.sliderBarMid)
                else
                    local dbg = host:Call("debug", "popoutrow")
                    if dbg then
                        dbg(format("%s: unknown hoisted control kind %s",
                                   tostring(h.name), tostring(h.kind)))
                    end
                end







                if c then c.modifiedDotLabel = nameFS end
                h.control = c
            end
        end


        plateLayout()
        row.Refresh()
        return row
    end




    function row:GetShownHoistCount() return shownHoists end












    function row:SetCountProvider(fn)
        row._countProvider = (type(fn) == "function") and fn or nil
        paintStripCount()

        paintSummary()
        return row
    end










    function row:SetInlineContent(frame, measure)
        inlineFrame = frame or nil
        inlineMeasure = (type(measure) == "function") and measure or nil
        if inlineFrame then
            inlineFrame:SetParent(plate)





            inlineFrame:EnableMouse(false)




            inlineFrame:SetFrameLevel(plate:GetFrameLevel() + 1)



            row:SetScript("OnSizeChanged", onRowSizeChanged)
        end
        plateLayout()
        return row
    end




    function row:IsShowingInlineContent() return inlineShown end














    function row:SetOnShownKeysChanged(fn)
        row._onShownKeys = (type(fn) == "function") and fn or nil
        if row._onShownKeys and shownHoists > 0 and row._shownKeys then
            row._onShownKeys(row, row._shownKeys)
        end
        return row
    end














    function row:SetOnPanelPinned(fn)
        row._onPanelPinned = (type(fn) == "function") and fn or nil
        return row
    end






















    function row:TogglePopout()
        local up
        for po in pairs(row._bound) do
            if po and not po.closed and po._boundRow == row then
                up = up or {}
                up[#up + 1] = po
            end
        end
        if up then
            for _, po in ipairs(up) do
                if not po.closed then po:Close("toggle") end
            end
            return row
        end
        return row:OpenPopout()
    end















    local function tetherRegion()
        local t = row._tetherTo
        if type(t) == "function" then t = t(row) end
        return t or (stripLive and strip) or row
    end

    function row:OpenPopout()



        if not row._window then return row end





        local t0 = perfStart(host)









        local up = livePanel(row)
        if up then
            swapTo(up, row)





            if paneIsEmpty() then up:Pin(true) end
            up:Raise(true)
            row.popout = up
            perfStop(host, "popoutrow:open", t0)
            return row
        end
        local po = host:CreatePopout({
            key     = row._key,
            title   = row._title,
            width   = UI.PopoutContentWidth,
            accent  = row._accent,












            surface = row._surface or false,




            actions = row._actions,









            tetherSource = tetherRegion(),


            recyclePinned = rawget(row, "_recyclePinned"),
            build   = mountBare,
            headerControls = function(p, bar) return buildHeaderControls(host, p, bar) end,
            onClose = function(p, reason) forgetInstance(host, p, reason) end,
            onPin   = function(p)
                local s = storeFor(host)
                if s.shared[p.key] == p then s.shared[p.key] = nil end
                s.pinned[#s.pinned + 1] = p








                local told = rawget(row, "_onPanelPinned")
                if told then told(row, p) end
            end,
        })



        swapTo(po, row)
        po:Follow(tetherRegion(), { outsideOf = row._window, clipTo = row._clipTo })











        if paneIsEmpty() then po:Pin(true) end
        row.popout = po
        if not po.pinned then storeFor(host).shared[row._key] = po end
        perfStop(host, "popoutrow:open", t0)
        return row
    end

    function row:ClosePopout(reason)
        local po = row.popout
        if po and not po.closed then po:Close(reason or "api") end
        row.popout = nil
        return row
    end


















    row._OnLayoutHidden = function()
        for po in pairs(row._bound) do
            if po and not po.closed and not po.pinned and po._boundRow == row
               and po.HideChrome then
                po:HideChrome()
            end
        end
        closeLoosePanels(row, "source")
    end












    function row:SetAccent(c)
        row._accent = normColor(c)
        local col = row._accent or host:GetAccent()
        if cb and cb.ApplyThemeColor then cb.ApplyThemeColor(col) end
        badge:SetTextColor(col.r, col.g, col.b, 1)



        paintState()
        for po in pairs(row._bound) do
            if po and not po.closed and po.SetAccent then po:SetAccent(row._accent) end
        end
        return row
    end














    function row:SetSurface(style)
        row._surface = UI.ResolveSurfaceStyle(host, style)
        applyPlateShape()


        if row._ApplyStripShape then row._ApplyStripShape() end
        row.Refresh()
        for po in pairs(row._bound) do
            if po and not po.closed and po.SetSurface then


                po:SetSurface(row._surface or false)
            end
        end
        return row
    end

    function row:GetSurface() return row._surface end




    if opts.footerStrip then
        row:SetScript("OnSizeChanged", onRowSizeChanged)
    end

    row:SetScript("OnEnter", function() row._hovered = true;  paintState() end)
    row:SetScript("OnLeave", function() row._hovered = false; paintState() end)








    row:SetScript("OnClick", function()
        if stripLive then return end
        row:OpenPopout()
    end)








    if strip then



        strip:SetScript("OnClick", function() row:TogglePopout() end)
        strip:SetScript("OnEnter", function() row._stripHovered = true;  paintState() end)
        strip:SetScript("OnLeave", function() row._stripHovered = false; paintState() end)
    end

    if cb then
        cb:SetScript("OnClick", function(self)
            row._Write(self:GetChecked() and true or false)
            PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        end)
    end

    row:SetAccent(opts.accent)
    row.Refresh()
    return row
end









function UI:CloseUnpinnedPopoutRows(reason)
    local s = rawget(self, "_popoutRows")
    if not s then return self end


    local doomed = {}
    for _, po in pairs(s.shared) do doomed[#doomed + 1] = po end
    for _, po in ipairs(doomed) do
        if not po.closed and not po.pinned then po:Close(reason or "api") end
    end
    return self
end


function UI:CloseAllPopoutRows(reason)
    self:CloseUnpinnedPopoutRows(reason)
    local s = rawget(self, "_popoutRows")
    if not s then return self end
    local doomed = {}
    for _, po in ipairs(s.pinned) do doomed[#doomed + 1] = po end
    for _, po in ipairs(doomed) do
        if not po.closed then po:Close(reason or "api") end
    end
    return self
end
