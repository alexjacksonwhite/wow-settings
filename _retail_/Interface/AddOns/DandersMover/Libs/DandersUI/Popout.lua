local addonName, NS = ...
local UI = NS.__DandersUI
if not UI then return end






























local CreateFrame, UIParent, C_Timer = CreateFrame, UIParent, C_Timer
local setmetatable, rawget, rawset, type, error = setmetatable, rawget, rawset, type, error
local ipairs, pairs, xpcall, geterrorhandler = ipairs, pairs, xpcall, geterrorhandler
local tinsert, tremove = table.insert, table.remove
local min, max, abs = math.min, math.max, math.abs

local Fx = UI.Fx

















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




local PAD        = UI.PopoutPad
local TITLE_H    = UI.PopoutTitleHeight
local TITLE      = UI.PopoutTitle
local FOOTER     = UI.PopoutFooter





local TITLE_DY   = -TITLE.topPad / 2





local HDR_EDGE   = 6
local HDR_GAP    = 6
local TITLE_GAP  = 8
local DOCK_GAP   = 12
local ADJ_GAP    = 16
local POP_DUR    = 0.22
local OUT_DUR    = 0.18




local GLIDE_DUR  = 0.18
local PIN_DUR    = 0.12
local BEAM_DUR   = 0.15
local CLOSE_SIZE = 18
local PIN_SIZE   = 14
local ICON_SIZE  = 14











local NOTCH_SIZE = 10


local BEAM_GLOW_W, BEAM_GLOW_A = 5, 0.15
local BEAM_CORE_W, BEAM_CORE_A = 3, 0.55






local BASE_STRATA = "DIALOG"



















local STACK_BASE = 10



































local STACK_STRIDE = 16
local STACK_SLOTS  = 8



local function stackLevel(slot)
    if not slot or slot < 1 then slot = 1 end
    if slot > STACK_SLOTS then slot = STACK_SLOTS end
    return STACK_BASE + (slot - 1) * STACK_STRIDE
end





local STRATA_ORDER = {
    "BACKGROUND", "LOW", "MEDIUM", "HIGH",
    "DIALOG", "FULLSCREEN", "FULLSCREEN_DIALOG", "TOOLTIP",
}
local STRATA_RANK = {}
for i = 1, #STRATA_ORDER do STRATA_RANK[STRATA_ORDER[i]] = i end










local NEVER_LAND = {}






local function strataAbove(s)
    local i = STRATA_RANK[s]
    if not i then return nil end
    for j = i + 1, #STRATA_ORDER do
        if not NEVER_LAND[STRATA_ORDER[j]] then return STRATA_ORDER[j] end
    end
    return STRATA_ORDER[#STRATA_ORDER]
end











local function dockCandidates(src, w, h, gap)
    local top = src.y + src.h / 2
    return {
        { side = "right", x = src.x + src.w / 2 + gap + w / 2, y = top - h / 2 },
        { side = "left",  x = src.x - src.w / 2 - gap - w / 2, y = top - h / 2 },
        { side = "below", x = src.x, y = src.y - src.h / 2 - gap - h / 2 },
        { side = "above", x = src.x, y = src.y + src.h / 2 + gap + h / 2 },
    }
end









function UI.PopoutPickSide(src, w, h, gap, screenW, screenH)
    local halfW, halfH = screenW / 2, screenH / 2
    for _, c in ipairs(dockCandidates(src, w, h, gap or DOCK_GAP)) do
        if c.x - w / 2 >= -halfW and c.x + w / 2 <= halfW
        and c.y - h / 2 >= -halfH and c.y + h / 2 <= halfH then
            return c.side
        end
    end
    return nil
end






function UI.PopoutDockPos(src, side, w, h, gap)
    if not (src and side) then return nil end
    for _, c in ipairs(dockCandidates(src, w, h, gap or DOCK_GAP)) do
        if c.side == side then return c.x, c.y end
    end
    return nil
end




































function UI.PopoutOutsidePos(win, row, w, h, gap, screenW, screenH, forcedSide)
    if not (win and row) then return nil end
    gap = gap or DOCK_GAP
    w, h = w or 0, h or 0


    local side = (forcedSide == "left" or forcedSide == "right") and forcedSide or nil
    local rightX = win.x + win.w / 2 + gap + w / 2
    local leftX  = win.x - win.w / 2 - gap - w / 2
    if not side then




        local halfW = (screenW or 0) / 2
        side = (rightX + w / 2 <= halfW and rightX - w / 2 >= -halfW) and "right" or "left"


    end
    local x = (side == "left") and leftX or rightX




    local y = row.y - h / 6




    local slack = win.h / 2 - h / 2
    if slack >= 0 then
        y = min(max(y, win.y - slack), win.y + slack)
    end
    local halfH = (screenH or 0) / 2
    y = min(max(y, -halfH + h / 2), halfH - h / 2)
    return side, x, y
end




local function rectsOverlap(a, b)
    if not (a and b) then return false end
    return abs(a.x - b.x) < (a.w + b.w) / 2 and abs(a.y - b.y) < (a.h + b.h) / 2
end










function UI.PopoutIsAdjacent(a, b, gap)
    if not a or not b then return false end
    gap = gap or ADJ_GAP
    local dx = max(abs(a.x - b.x) - (a.w + b.w) / 2, 0)
    local dy = max(abs(a.y - b.y) - (a.h + b.h) / 2, 0)
    return dx <= gap and dy <= gap
end



















local function insetOf(region)
    local ins = region and region.popoutInset
    if type(ins) ~= "table" then return 0, 0, 0, 0 end
    return ins[1] or 0, ins[2] or 0, ins[3] or 0, ins[4] or 0
end




























local function scaleRatio(region)
    local us = UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()
    if type(us) ~= "number" or us <= 0 then return 1 end
    local node, hops = region, 0
    while node and hops < 8 do
        local es = node.GetEffectiveScale and node:GetEffectiveScale()
        if type(es) == "number" and es > 0 then return es / us end
        node = node.GetParent and node:GetParent() or nil
        hops = hops + 1
    end
    return 1
end












local function rectInto(region, out)
    if not region or not region.GetCenter then return nil end
    local cx, cy = region:GetCenter()
    if not cx then return nil end
    local ux, uy = UIParent:GetCenter()
    local w, h = region:GetWidth() or 0, region:GetHeight() or 0
    local l, r, t, b = insetOf(region)
    if l ~= 0 or r ~= 0 or t ~= 0 or b ~= 0 then






        cx, cy = cx + (l - r) / 2, cy + (b - t) / 2
        w, h = max(w - l - r, 0), max(h - t - b, 0)
    end


    local k = scaleRatio(region)
    out.x, out.y, out.w, out.h = cx * k - ux, cy * k - uy, w * k, h * k
    return out
end


local function rectOf(region)
    return rectInto(region, {})
end




local function sizeOf(frame)
    if not frame then return 0, 0 end
    local k = scaleRatio(frame)
    return (frame:GetWidth() or 0) * k, (frame:GetHeight() or 0) * k
end




local function placeAt(frame, x, y)
    local k = scaleRatio(frame)
    frame:SetPoint("CENTER", UIParent, "CENTER", x / k, y / k)
end




local NOTCH_SIDE = {
    right = { "LEFT",   -1,  0 },
    left  = { "RIGHT",   1,  0 },
    below = { "TOP",     0,  1 },
    above = { "BOTTOM",  0, -1 },
}


local NOTCH_EDGE_INSET = 14












function UI.PopoutNotchTip(pr, side, size, src)
    local spec = pr and side and NOTCH_SIDE[side]
    if not spec then return nil end
    size = size or NOTCH_SIZE
    local x = pr.x + spec[2] * (pr.w / 2 + size / 2)
    local y = pr.y + spec[3] * (pr.h / 2 + size / 2)
    if src then
        if spec[2] ~= 0 then
            local half = max(pr.h / 2 - NOTCH_EDGE_INSET, 0)
            y = min(max(src.y, pr.y - half), pr.y + half)
        else
            local half = max(pr.w / 2 - NOTCH_EDGE_INSET, 0)
            x = min(max(src.x, pr.x - half), pr.x + half)
        end
    end
    return x, y
end





function UI.PopoutNearestOnRect(r, px, py)
    if not r then return nil end
    return min(max(px, r.x - r.w / 2), r.x + r.w / 2),
           min(max(py, r.y - r.h / 2), r.y + r.h / 2)
end


local function normColor(c)
    if type(c) ~= "table" then return nil end
    local r, g, b = c.r or c[1], c.g or c[2], c.b or c[3]
    if not (r and g and b) then return nil end
    return { r = r, g = g, b = b, a = c.a or c[4] or 1 }
end




local function dockFx(side)
    if side == "right" then return -8, 0, "LEFT"
    elseif side == "left" then return 8, 0, "RIGHT"
    elseif side == "below" then return 0, 8, "TOP"
    elseif side == "above" then return 0, -8, "BOTTOM" end
    return 0, 0, "CENTER"
end




local function after(delay, fn)
    if C_Timer and C_Timer.After then return C_Timer.After(delay, fn) end
    fn()
end

local function safeCall(fn, ...)
    if type(fn) ~= "function" then return end
    local a, b = ...
    xpcall(function() return fn(a, b) end, geterrorhandler())
end






local function safeEval(fn)
    if type(fn) ~= "function" then return nil end
    local ok, a, b = xpcall(fn, geterrorhandler())
    if not ok then return nil end
    return a, b
end








local function storeFor(host)
    local s = rawget(host, "_popouts")
    if not s then





        s = { pooled = {}, live = {}, stack = {}, spare = {} }
        rawset(host, "_popouts", s)
    end



    if not s.stack then s.stack = {} end
    if not s.spare then s.spare = {} end
    return s
end







local function reflowStack(host)
    local st = storeFor(host).stack
    for i = 1, #st do
        local po = st[i]
        po._stackSlot = i
        po:_ApplyStackLevel()
    end
end



local function pushStack(po)
    local st = storeFor(po.host).stack
    for i = #st, 1, -1 do
        if st[i] == po then tremove(st, i) end
    end
    st[#st + 1] = po
    reflowStack(po.host)
end




local function popStack(po)
    local st = storeFor(po.host).stack
    local found = false
    for i = #st, 1, -1 do
        if st[i] == po then tremove(st, i); found = true end
    end
    po._stackSlot = nil
    if found then reflowStack(po.host) end
end




local Popout = {}
local popoutMeta = { __index = Popout }

























function Popout:Follow(region, opts)
    if not region then return end
    local prev = self.source
    self.source = region
    self.forcedSide = opts and opts.side or nil
    self.outsideOf = opts and opts.outsideOf or nil


    self.clipTo = opts and opts.clipTo or nil






    self:_SyncWindowLevel()
    if self.outsideOf then
        self:_SyncWindowScale()
    elseif not self.pinned then



        self:_ClearWindowScale()
    end
    self.free = false


    if self.pinned then
        self:_UpdateBeam()
        return self
    end



    if self.following and prev and prev ~= region and self.frame:IsShown()
       and self:_StartGlide() then
        return self
    end
    self.following = true
    self:_Dock()
    return self
end








function Popout:PlaceFree(x, y)
    self.free = true
    self.following = false
    self.gliding = false
    self.outsideOf = nil
    self.clipTo = nil



    self:_ClearWindowScale()
    self:_SyncWindowLevel()
    local f = self.frame
    f:ClearAllPoints()
    f:SetPoint("CENTER", UIParent, "CENTER", x or 0, y or 0)
    self:_Present("CENTER")
    return self
end




















function Popout:_SyncChromeLevel()
    local f = self.frame
    if not f.GetFrameLevel then return end
    local pl = f:GetFrameLevel() or 2
    local want = pl > 1 and pl - 1 or 1


    local b, o = self.beam, self.srcOutline
    if b and b.SetFrameLevel and (b:GetFrameLevel() or 0) ~= want then b:SetFrameLevel(want) end
    if self.outsideOf and o and o.SetFrameLevel and (o:GetFrameLevel() or 0) ~= want then
        o:SetFrameLevel(want)
    end
end






function Popout:_SetChromeStrata(strata)
    local f = self.frame
    if f.SetFrameStrata then f:SetFrameStrata(strata) end
    if self.beam and self.beam.SetFrameStrata then self.beam:SetFrameStrata(strata) end
    if self.srcOutline and self.srcOutline.SetFrameStrata then
        self.srcOutline:SetFrameStrata(strata)
    end
end
























local BAR_LIFT, HEADER_LIFT = 1, 2




local function liftTo(w, want)
    if w and w.SetFrameLevel and (w:GetFrameLevel() or 0) ~= want then
        w:SetFrameLevel(want)
    end
end

function Popout:_SyncHeaderLevel()
    local f = self.frame
    if not f.GetFrameLevel then return end
    local base = f:GetFrameLevel() or 2
    local bar  = self.titleBar
    if bar and bar.SetFrameLevel and (bar:GetFrameLevel() or 0) ~= base + BAR_LIFT then
        bar:SetFrameLevel(base + BAR_LIFT)
    end









    local want = base + HEADER_LIFT
    liftTo(self.closeBtn, want)
    liftTo(self.pinBtn, want)
    liftTo(self.headerLeft, want)
    liftTo(self.headerRight, want)
end





function Popout:_ApplyStackLevel()
    local f = self.frame
    local want = stackLevel(self._stackSlot)
    if f.SetFrameLevel and (f:GetFrameLevel() or 0) ~= want then
        f:SetFrameLevel(want)
    end
    self:_SyncChromeLevel()
    self:_SyncHeaderLevel()
end





function Popout:_SyncWindowLevel()
    local win, f = self.outsideOf, self.frame
    if not win then
        if self._chromeStrata then
            self._chromeStrata = nil
            self:_SetChromeStrata(BASE_STRATA)
        end






        if self._stackSlot then popStack(self) end
        self:_SyncChromeLevel()
        return
    end


    local ws = win.GetFrameStrata and win:GetFrameStrata()
    if type(ws) == "string" and ws ~= "" then
        local want = strataAbove(ws) or BASE_STRATA
        if self._chromeStrata ~= want then
            self._chromeStrata = want
            self:_SetChromeStrata(want)
        end
    end









    if not self._stackSlot then
        pushStack(self)
    else
        self:_ApplyStackLevel()
    end
end












function Popout:Raise(pop)
    if self.closed then return self end
    if self.outsideOf then pushStack(self) end
    if pop and Fx then Fx.PopIn(self.frame, PIN_DUR, 0, 0, 0.98, "CENTER") end
    return self
end
















function Popout:_SyncWindowScale()
    local win, f = self.outsideOf, self.frame
    if not (win and f.SetScale) then return end
    local we = win.GetEffectiveScale and win:GetEffectiveScale()
    if type(we) ~= "number" or we <= 0 then return end
    local parent = f.GetParent and f:GetParent() or nil
    local pe = parent and parent.GetEffectiveScale and parent:GetEffectiveScale()
    if type(pe) ~= "number" or pe <= 0 then
        pe = UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()
    end
    if type(pe) ~= "number" or pe <= 0 then pe = 1 end
    local want = we / pe
    if self._winScale == want then return end
    self._winScale = want
    f:SetScale(want)
end

function Popout:_ClearWindowScale()
    if not self._winScale then return end
    self._winScale = nil
    if self.frame.SetScale then self.frame:SetScale(1) end
end




function Popout:_PickSide(sr, w, h)
    local side = self.forcedSide
    if not side then
        side = UI.PopoutPickSide(sr, w, h, DOCK_GAP,
                                 UIParent:GetWidth() or 0, UIParent:GetHeight() or 0)


        if not side then side = (sr.x > 0) and "left" or "right" end
    end
    return side
end

function Popout:_Dock()
    local f, src = self.frame, self.source
    local sr = rectOf(src)
    if not sr then return end


    self.gliding = false
    self._gX, self._gY = nil, nil


    self._srcX, self._srcY, self._srcW, self._srcH = sr.x, sr.y, sr.w, sr.h







    local wr = self.outsideOf and rectOf(self.outsideOf) or nil
    if wr then




        self:_SyncWindowScale()
        self:_SyncWindowLevel()
    end
    local fw, fh = sizeOf(f)
    if wr then


        self._winX, self._winY, self._winW, self._winH = wr.x, wr.y, wr.w, wr.h
        local side, x, y = UI.PopoutOutsidePos(wr, sr, fw, fh,
                                               DOCK_GAP, UIParent:GetWidth() or 0,
                                               UIParent:GetHeight() or 0, self.forcedSide)
        f:ClearAllPoints()
        placeAt(f, x, y)
        self.side = side
        self:_Present(side)
        return
    end
    self._winX, self._winY, self._winW, self._winH = nil, nil, nil, nil

    local side = self:_PickSide(sr, fw, fh)
    f:ClearAllPoints()
    if side == "left" then f:SetPoint("TOPRIGHT", src, "TOPLEFT", -DOCK_GAP, 0)
    elseif side == "below" then f:SetPoint("TOP", src, "BOTTOM", 0, -DOCK_GAP)
    elseif side == "above" then f:SetPoint("BOTTOM", src, "TOP", 0, DOCK_GAP)
    else f:SetPoint("TOPLEFT", src, "TOPRIGHT", DOCK_GAP, 0) end
    self.side = side
    self:_Present(side)
end



function Popout:_Present(side)
    local f = self.frame
    self:_Resize()






    local closing = f.fxPopOut and f.fxPopOut.IsPlaying and f.fxPopOut:IsPlaying()
    if not f:IsShown() or closing then
        local ox, oy, origin = dockFx(side)
        if Fx then Fx.PopIn(f, POP_DUR, ox, oy, 0.92, origin) end
        f:Show()
        self._popDur = POP_DUR
    end
    self:_StartTick()
    self:_UpdateNotch()
    self:_UpdateBeam()
    self:_UpdateSourceOutline()
end







function Popout:_Resize()
    local h = self.content:GetHeight() or 0
    self.frame:SetHeight(TITLE_H + PAD + h + PAD + (self._footerOn and FOOTER.height or 0))
    return self
end
Popout.Resize = Popout._Resize
































local function footerButton(po, i)
    local pool = po._footerBtns
    local btn = pool[i]
    if btn then return btn end




    btn = po.host:CreateButtonNative(po._footer, {






        text = "", height = FOOTER.btnHeight, fitText = false,
        onClick = function(self)



            local act = self._dfAct


            if act and not act.hold then safeCall(act.onClick, po) end
        end,
    })







    btn:SetScript("OnMouseDown", function(self)
        if self.dfDisabled then return end
        local act = self._dfAct
        if not (act and act.hold) then return end
        po:_CancelHold("restart")
        po._holdBtn = self
        safeCall(act.onHoldStart, po)
    end)



    btn:SetScript("OnMouseUp", function(self)
        if po._holdBtn == self then po:_CancelHold("mouseup") end
    end)




    btn:SetScript("OnHide", function(self)
        if po._holdBtn == self then po:_CancelHold("hide") end
    end)




    btn:SetScript("OnEnter", function(self)
        local spec = self._dfTooltip
        if spec and po.host.ShowTooltip then po.host:ShowTooltip(self, spec) end
    end)
    btn:SetScript("OnLeave", function()
        if po.host.HideTooltip then po.host:HideTooltip() end
    end)

    pool[i] = btn
    return btn
end



function Popout:_EnsureFooter()
    if self._footer then return self._footer end
    local f = self.frame

    local bar = CreateFrame("Frame", nil, f)
    bar:SetPoint("BOTTOMLEFT", 0, 0)
    bar:SetPoint("BOTTOMRIGHT", 0, 0)
    bar:SetHeight(FOOTER.height)
    self._footer = bar






    local sep = f:CreateTexture(nil, "ARTWORK", nil, 2)
    sep:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
    sep:SetPoint("TOPRIGHT", bar, "TOPRIGHT", 0, 0)
    sep:SetHeight(1)
    local c = UI.Colors and UI.Colors.border
    if c then sep:SetColorTexture(c.r, c.g, c.b, FOOTER.sepAlpha) end
    self._footerSep = sep

    self._footerBtns = {}
    return bar
end



function Popout:_CancelHold(reason)
    local btn = self._holdBtn
    if not btn then return self end
    self._holdBtn = nil
    local act = btn._dfAct
    if act and act.hold then safeCall(act.onHoldEnd, self) end
    return self
end





function Popout:_RefreshFooter()
    local btns = self._footerBtns
    if not (self._footerOn and btns) then return self end
    local gated = self._footerShut and true or false

    for i = 1, #btns do
        local btn = btns[i]
        local act = btn._dfAct
        if act then
            local allowed, reason = true, nil
            local e = act.enabled
            if type(e) == "function" then
                local ok, why = safeEval(e)

                if ok ~= nil then allowed = ok and true or false end
                if not allowed then reason = why end
            elseif e ~= nil then
                allowed = e and true or false
            end


            if gated then allowed = false end

            local lines
            if act.tooltipDesc or reason then
                lines = {}
                if act.tooltipDesc then lines[#lines + 1] = act.tooltipDesc end
                if reason then
                    if #lines > 0 then lines[#lines + 1] = " " end
                    lines[#lines + 1] = { text = reason, hint = true }
                end
            end
            btn._dfTooltip = { title = act.tooltip or act.text, lines = lines }







            if btn.SetDisabled then btn:SetDisabled(not allowed) end


            if not allowed and self._holdBtn == btn then self:_CancelHold("disabled") end
        end
    end
    return self
end

















function Popout:_FooterMatches(list, n)
    local btns = self._footerBtns
    if not (self._footerOn and btns) then return false end
    for i = 1, n do
        local btn, act = btns[i], list[i]
        if not btn or btn._dfAct ~= act then return false end
        if btn._dfText ~= (act.text or "") then return false end
    end


    for i = n + 1, #btns do
        if btns[i]._dfAct ~= nil then return false end
    end
    return true
end




function Popout:_RenderFooter()
    local list = self.actions
    local n = (type(list) == "table") and #list or 0





    if n > 0 and self:_FooterMatches(list, n) then
        return self:_RefreshFooter()
    end

    if n == 0 then



        if self._footer then
            self:_CancelHold("actions")
            for _, btn in ipairs(self._footerBtns) do btn:Hide(); btn._dfAct = nil end
            self._footer:Hide()
            if self._footerSep then self._footerSep:Hide() end
            if self._footerOn then
                self._footerOn = false
                self:_Resize()
            end
        end
        return self
    end



    local t0 = perfStart(self.host)
    local bar = self:_EnsureFooter()




    self:_CancelHold("render")





    local avail = self.width or 0
    local share = (avail - FOOTER.gap * (n - 1)) / n
    if share < 1 then share = 1 end

    local btns = self._footerBtns
    for i = 1, n do
        local act = list[i]
        local btn = footerButton(self, i)
        btn._dfAct = act
        btn:SetWidth(share)
        btn:SetHeight(FOOTER.btnHeight)



        btn._dfText = act.text or ""
        if btn.SetText then btn:SetText(btn._dfText) end
        btn:ClearAllPoints()
        if i == 1 then
            btn:SetPoint("LEFT", bar, "LEFT", PAD, 0)
        else
            btn:SetPoint("LEFT", btns[i - 1], "RIGHT", FOOTER.gap, 0)
        end
        btn:Show()
    end
    for i = n + 1, #btns do
        btns[i]:Hide()
        btns[i]._dfAct = nil
    end

    bar:Show()
    if self._footerSep then self._footerSep:Show() end
    if not self._footerOn then
        self._footerOn = true
        self:_Resize()
    end
    self:_RefreshFooter()
    perfStop(self.host, "popout:footer", t0)
    return self
end





function Popout:SetActions(list)
    self.actions = (type(list) == "table") and list or nil
    self:_RenderFooter()
    return self
end




function Popout:SetFooterGated(shut)
    self._footerShut = (shut and true) or nil
    return self:_RefreshFooter()
end














function Popout:_StartGlide()
    local f = self.frame
    local sr = rectOf(self.source)
    local from = rectOf(f)
    if not (sr and from) then return false end



    if self.outsideOf then
        self:_SyncWindowScale()
        self:_SyncWindowLevel()
    end
    local w, h = sizeOf(f)



    local side, tx, ty
    local wr = self.outsideOf and rectOf(self.outsideOf) or nil
    if wr then
        side, tx, ty = UI.PopoutOutsidePos(wr, sr, w, h, DOCK_GAP,
                                           UIParent:GetWidth() or 0, UIParent:GetHeight() or 0,
                                           self.forcedSide)
        self._winX, self._winY, self._winW, self._winH = wr.x, wr.y, wr.w, wr.h
    else
        side = self:_PickSide(sr, w, h)
        tx, ty = UI.PopoutDockPos(sr, side, w, h, DOCK_GAP)
    end
    if not tx then return false end



    self._srcX, self._srcY, self._srcW, self._srcH = sr.x, sr.y, sr.w, sr.h
    self.side = side
    self.gliding = true
    self._gT = 0
    self._gFromX, self._gFromY = from.x, from.y
    self._gToX, self._gToY = tx, ty
    self._gX, self._gY = from.x, from.y
    f:ClearAllPoints()
    placeAt(f, from.x, from.y)
    self:_StartTick()



    self:_UpdateNotch()
    self:_UpdateBeam()
    self:_UpdateSourceOutline()
    return true
end

function Popout:_AdvanceGlide(elapsed)
    local t = (self._gT or 0) + (elapsed or 0)
    self._gT = t
    local k = min(t / GLIDE_DUR, 1)



    local e = 1 - (1 - k) ^ 3
    local x = self._gFromX + (self._gToX - self._gFromX) * e
    local y = self._gFromY + (self._gToY - self._gFromY) * e
    self._gX, self._gY = x, y
    local f = self.frame
    f:ClearAllPoints()
    placeAt(f, x, y)


    self:_UpdateBeam()
    if k >= 1 then self:_EndGlide() end
end





function Popout:_EndGlide()
    if not self.gliding then return end
    self.gliding = false
    self._gX, self._gY = nil, nil
    if self.following and not self.closed then self:_Dock() end
end








function Popout:GetAccent()
    return self.accent or self.host:GetAccent()
end

















function Popout:SetAccent(c)
    self.accent = normColor(c)
    self:_ApplyAccent()
    self:_UpdateNotch()
    self:_UpdateBeam()
    self:_UpdateSourceOutline()
    return self
end







local CASCADE_DEPTH = 8






























local function cascadeInto(frame, c, depth)
    if type(frame) ~= "table" or depth > CASCADE_DEPTH then return end
    local own = rawget(frame, "dfCascadeInto")
    if type(own) == "function" then return own(c) end
    local list = rawget(frame, "ThemeListeners")
    if type(list) == "table" then
        for _, w in ipairs(list) do
            if type(w) == "table" and type(w.ApplyThemeColor) == "function" then
                w.ApplyThemeColor(c)
            end
        end
    end
    if type(frame.GetChildren) ~= "function" then return end
    local kids = { frame:GetChildren() }
    for i = 1, #kids do cascadeInto(kids[i], c, depth + 1) end
end








function Popout:CascadeInto(frame, c)
    cascadeInto(frame, c or self:GetAccent(), 0)
    return self
end





function Popout:_CascadeAccent()
    local t0 = perfStart(self.host)
    cascadeInto(self.frame, self:GetAccent(), 0)
    perfStop(self.host, "popout:cascade", t0)
end










function Popout:_PaintChrome(c)
    local f, s = self.frame, self.surface
    if not s then
        UI:RemoveRoundedChrome(f)
        UI:RemoveRoundedStrip(f)
        if self.titleFill then self.titleFill:Show() end





        self.host:CreatePanelBackdrop(f, { borderColor = c })
        return
    end


    local panel = UI.Colors and UI.Colors.panel
    UI:ApplyRoundedChrome(f, {
        radius      = s.radius,
        borderWidth = s.borderWidth,
        fill        = panel and { panel.r, panel.g, panel.b, 1 } or nil,
        border      = { c.r, c.g, c.b, c.a or 1 },
    })



    if self.titleFill and self.titleBar then
        self.titleFill:Hide()



        UI:ApplyRoundedStrip(f, self.titleBar, s.radius,
            panel and { panel.r, panel.g, panel.b, TITLE.fill } or nil)
    end
end





















function Popout:_ApplyAccent()
    local c = self:GetAccent()
    local r, g, b, a = c.r, c.g, c.b, c.a or 1
    if self._paintR ~= r or self._paintG ~= g or self._paintB ~= b
       or self._paintA ~= a or self._paintSurface ~= (self.surface or false) then
        self._paintR, self._paintG, self._paintB, self._paintA = r, g, b, a
        self._paintSurface = self.surface or false



        local t0 = perfStart(self.host)
        self:_PaintChrome(c)
        perfStop(self.host, "popout:chrome", t0)





        UI:InsetTitleButton(self.closeBtn, self.surface and self.surface.radius or nil)
        if self.notch then self.notch:SetVertexColor(r, g, b, a) end
        if self.srcOutline then self:_PaintSourceOutline(c) end
    end








    self:_CascadeAccent()
end











function Popout:SetSurface(style)
    self.surface = UI.ResolveSurfaceStyle(self.host, style)
    self._outlineOn, self._outlineRadius = nil, nil
    self:_ApplyAccent()
    self:_UpdateSourceOutline()
    return self
end

function Popout:GetSurface() return self.surface end




















function Popout:_TetherClipped()
    local clip = self.clipTo or self.outsideOf
    if not clip then return false end
    local cr = rectOf(clip)
    if not cr then return false end
    return not rectsOverlap(cr, rectOf(self:_TetherRegion()))
end







function Popout:_UpdateNotch()
    local n = self.notch
    if not n then return end
    local spec = (not self.closed) and self.following and not self.pinned
                 and not self:_TetherClipped()
                 and NOTCH_SIDE[self.side] or nil
    if not spec then n:Hide() return end


    local ox, oy = 0, 0
    local target = self._TetherRegion and self:_TetherRegion()
    local tr = target and rectOf(target) or nil
    local pr = tr and self:_FrameRect() or nil
    if pr then
        local tx, ty = UI.PopoutNotchTip(pr, self.side, NOTCH_SIZE, tr)
        local cx, cy = UI.PopoutNotchTip(pr, self.side, NOTCH_SIZE)
        if tx then ox, oy = tx - cx, ty - cy end
    end
    n:ClearAllPoints()





    local nk = scaleRatio(self.frame)
    n:SetPoint("CENTER", self.frame, spec[1], ox / nk, oy / nk)
    n:Show()
end


















function Popout:_EnsureSourceOutline()
    if self.srcOutline ~= nil then return self.srcOutline end
    local o = CreateFrame("Frame", nil, self.frame:GetParent() or UIParent)




    o:SetFrameStrata(self._chromeStrata or BASE_STRATA)
    o:Hide()
    self.srcOutline = o
    self:_SyncChromeLevel()
    return o
end






function Popout:_OutlineRadius(region)
    if not self.surface or type(region) ~= "table" then return nil end
    local r = rawget(region, "popoutRadius")
    return (type(r) == "number") and r or nil
end


























function Popout:_OutlineDeclined(region)
    return type(region) == "table" and rawget(region, "popoutOutline") == false
end






function Popout:_PaintSourceOutline(c)
    local o = self.srcOutline
    if not o then return end
    c = c or self:GetAccent()
    local radius = self._outlineRadius
    if not radius then
        UI:RemoveRoundedChrome(o)
        self.host:ApplyPixelBorder(o, { c.r, c.g, c.b, c.a or 1 })
        return
    end
    UI:HidePixelBorder(o)







    local s = self.surface
    UI:CreateRoundedSurface(o, {
        radius      = radius,
        borderWidth = (s and (s.rowBorderWidth or s.borderWidth)) or 1,
        fill        = false,
        border      = { c.r, c.g, c.b, c.a or 1 },
    })
end



function Popout:_UpdateSourceOutline()
    local want = self.following and not self.pinned and not self.closed
                 and self.frame:IsShown() and not self:_TetherClipped()
    local region = want and self:_TetherRegion() or nil
    if region and not rectOf(region) then region = nil end



    if region and self:_OutlineDeclined(region) then region = nil end
    if not region then
        self:_HideSourceOutline()
        return
    end
    local o = self:_EnsureSourceOutline()





    if self._outlineOn ~= region then
        self._outlineOn = region
        o:ClearAllPoints()





        local l, r, t, b = insetOf(region)




        local ik = scaleRatio(region) / scaleRatio(o)
        o:SetPoint("TOPLEFT", region, "TOPLEFT", l * ik, -t * ik)
        o:SetPoint("BOTTOMRIGHT", region, "BOTTOMRIGHT", -r * ik, b * ik)




        self._outlineRadius = self:_OutlineRadius(region)
        self:_PaintSourceOutline()
    end
    if o:IsShown() then return end
    if Fx then Fx.FadeIn(o, BEAM_DUR) else o:Show() end
end

function Popout:_HideSourceOutline()



    self._outlineOn = nil
    self._outlineRadius = nil
    local o = self.srcOutline
    if not o or not o:IsShown() then return end
    if Fx then Fx.FadeOut(o, BEAM_DUR, function() o:Hide() end) else o:Hide() end
end





function Popout:HideChrome()
    if self.beam then
        if Fx then Fx.Cancel(self.beam) end
        self.beam:Hide()
    end
    if self.srcOutline then
        if Fx then Fx.Cancel(self.srcOutline) end
        self.srcOutline:Hide()
        self._outlineOn, self._outlineRadius = nil, nil
    end
end













local tickSrcRect, tickWinRect = {}, {}

local function onUpdate(frame, elapsed)
    local po = frame._popout
    if po then po:_Tick(elapsed) end
end

function Popout:_StartTick()
    self.frame:SetScript("OnUpdate", onUpdate)
end

function Popout:_StopTick()
    self.frame:SetScript("OnUpdate", nil)
end

function Popout:_Tick(elapsed)
    if self.closed then return end
    local f = self.frame
    if not f:IsShown() then return end




    if not self.pinnable and self.source and not self:_SourceAlive() then
        self:Close("source")
        return
    end



    if self.gliding then
        self:_AdvanceGlide(elapsed)
        return
    end











    local sr = rectInto(self.source, tickSrcRect)
    local moved = sr and (sr.x ~= self._srcX or sr.y ~= self._srcY
                          or sr.w ~= self._srcW or sr.h ~= self._srcH)
    if moved then self._srcX, self._srcY, self._srcW, self._srcH = sr.x, sr.y, sr.w, sr.h end






    if self.outsideOf then
        local wr = rectInto(self.outsideOf, tickWinRect)
        if wr and (wr.x ~= self._winX or wr.y ~= self._winY
                   or wr.w ~= self._winW or wr.h ~= self._winH) then
            self._winX, self._winY, self._winW, self._winH = wr.x, wr.y, wr.w, wr.h
            moved = true
        end





        self:_SyncWindowLevel()
    end




    if moved and self.following then self:_Dock() end
end

function Popout:_SourceAlive()
    local src = self.source
    if not src then return false end
    if src.IsShown and not src:IsShown() then return false end
    return true
end






function Popout:_TetherRegion()
    local t = self.tetherSource
    if type(t) == "function" then t = t(self) end
    return t or self.source
end


























function Popout:SetTetherOverride(region)
    if region == nil then return self:ClearTetherOverride() end









    if self._tetherHeld == nil then
        local held = self.tetherSource
        if held == nil then held = false end
        self._tetherHeld = held
    end
    self.tetherSource = region
    self:_RetetherChrome()
    return self
end



function Popout:ClearTetherOverride()
    local held = self._tetherHeld
    if held == nil then return self end
    self._tetherHeld = nil
    if held == false then held = nil end
    self.tetherSource = held
    self:_RetetherChrome()
    return self
end




function Popout:_RetetherChrome()
    self:_UpdateNotch()
    self:_UpdateBeam()
    self:_UpdateSourceOutline()
end






function UI:SetPopoutTetherOverride(region)
    local s = rawget(self, "_popouts")
    if not s then return self end




    for _, po in ipairs(s.live) do po:SetTetherOverride(region) end
    return self
end

function UI:ClearPopoutTetherOverride()
    local s = rawget(self, "_popouts")
    if not s then return self end
    for _, po in ipairs(s.live) do po:ClearTetherOverride() end
    return self
end






function Popout:_FrameRect()
    if self.gliding and self._gX then


        local w, h = sizeOf(self.frame)
        return { x = self._gX, y = self._gY, w = w, h = h }
    end
    return rectOf(self.frame)
end

function Popout:_EnsureBeam()
    if self.beam then return self.beam end








    local b = CreateFrame("Frame", nil, self.frame:GetParent() or UIParent)
    b:SetAllPoints(UIParent)







    b:SetFrameStrata(self._chromeStrata or BASE_STRATA)
    b:Hide()



    b.glow = b.CreateLine and b:CreateLine(nil, "ARTWORK", nil, -1) or false
    b.core = b.CreateLine and b:CreateLine(nil, "ARTWORK", nil, 0) or false
    self.beam = b
    self:_SyncChromeLevel()
    return b
end












function Popout:_UpdateBeam()
    local want = self.following and not self.pinned and not self.closed
                 and self.frame:IsShown() and not self:_TetherClipped()
    local target = want and self:_TetherRegion() or nil
    local tr = target and rectOf(target) or nil
    local pr = tr and self:_FrameRect() or nil








    local ax, ay
    if pr then ax, ay = UI.PopoutNotchTip(pr, self.side, 0, tr) end
    if not (tr and pr and ax) then
        self:_HideBeam()
        return
    end
    local bx, by = UI.PopoutNearestOnRect(tr, ax, ay)


    self:_UpdateNotch()

    local b = self:_EnsureBeam()




    self:_SyncChromeLevel()
    local c = self:GetAccent()


    local bk = scaleRatio(b)





    if b.glow then
        b.glow:SetStartPoint("CENTER", UIParent, ax / bk, ay / bk)
        b.glow:SetEndPoint("CENTER", UIParent, bx / bk, by / bk)
        b.glow:SetThickness(BEAM_GLOW_W)
        b.glow:SetColorTexture(c.r, c.g, c.b, BEAM_GLOW_A)
        b.glow:Show()
    end
    if b.core then
        b.core:SetStartPoint("CENTER", UIParent, ax / bk, ay / bk)
        b.core:SetEndPoint("CENTER", UIParent, bx / bk, by / bk)
        b.core:SetThickness(BEAM_CORE_W)
        b.core:SetColorTexture(c.r, c.g, c.b, BEAM_CORE_A)
        b.core:Show()
    end
    if b:IsShown() then return end



    local wait = self._popDur
    self._popDur = nil
    local function reveal()
        if self.closed or not self.following or self.pinned then return end
        if Fx then Fx.FadeIn(b, BEAM_DUR) else b:Show() end
    end
    if wait then after(wait, reveal) else reveal() end
end

function Popout:_HideBeam()
    local b = self.beam
    if not b or not b:IsShown() then return end
    if Fx then Fx.FadeOut(b, BEAM_DUR, function() b:Hide() end) else b:Hide() end
end








function Popout:Pin(silent)
    if self.pinned or not self.pinnable or self.closed then return self end
    self.pinned = true
    self.following = false




    local at = self:_FrameRect()
    self.gliding = false
    self._gX, self._gY = nil, nil



    local store = storeFor(self.host)
    if store.pooled[self.key] == self then store.pooled[self.key] = nil end




    local f = self.frame
    if at then
        f:ClearAllPoints()
        placeAt(f, at.x, at.y)
    end



    f:SetMovable(true)
    local bar = self.titleBar

    self._barMouseBeforePin = bar.IsMouseEnabled and bar:IsMouseEnabled() or false
    bar:EnableMouse(true)
    bar:RegisterForDrag("LeftButton")


    bar:SetScript("OnDragStart", function() f:StartMoving() end)
    bar:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)


    if self.pinBtn then self.pinBtn:Hide() end

    if not silent and Fx then Fx.PopIn(f, PIN_DUR, 0, 0, 0.96, "CENTER") end



    self:_UpdateNotch()
    self:_HideSourceOutline()
    self:_UpdateBeam()
    safeCall(self.onPin, self)
    return self
end




function Popout:AutoPin()
    if self.pinned or not self.pinnable or self.closed then return self end
    local gate = self.canAutoPin
    if type(gate) == "function" then
        if not gate(self) then return self end
    elseif gate ~= nil and not gate then
        return self
    end
    return self:Pin(true)
end

function Popout:IsPinned() return self.pinned == true end




function Popout:_Unpin()
    self.pinned = false
    self.frame:SetMovable(false)
    local bar = self.titleBar
    if bar then
        bar:SetScript("OnDragStart", nil)
        bar:SetScript("OnDragStop", nil)
        bar:RegisterForDrag()
        bar:EnableMouse(self._barMouseBeforePin and true or false)
    end
    self._barMouseBeforePin = nil
    if self.pinBtn then self.pinBtn:Show() end
end



function Popout:SetHeader(title, icon)
    self.headerTitle, self.headerIcon = title, icon
    self.titleFS:SetText(title or "")
    if self.iconTex then
        self.iconTex:SetShown(icon ~= nil)
        if icon then self.iconTex:SetTexture(icon) end
    end
    return self
end

function Popout:GetTitle() return self.headerTitle end








function Popout:Close(reason)
    if self.closed then return self end



    local t0 = perfStart(self.host)
    self.closed = true




    self:_CancelHold("close")
    self.following = false
    self.gliding = false
    self:_StopTick()

    local store = storeFor(self.host)
    for i = #store.live, 1, -1 do
        if store.live[i] == self then tremove(store.live, i) end
    end




    if self._stackSlot then popStack(self) end












    if self.pinned and self.recyclePinned then
        local list = store.spare[self.key]
        if not list then list = {}; store.spare[self.key] = list end
        list[#list + 1] = self
    end

    local f = self.frame
    local ox, oy, origin = dockFx(self.side)
    local function popOut()
        if Fx then
            Fx.PopOut(f, OUT_DUR, ox, oy, 0.92, origin, function() f:Hide() end)
        else
            f:Hide()
        end
    end


    if self.notch then self.notch:Hide() end
    local b, o = self.beam, self.srcOutline
    local hadChrome = (b and b:IsShown()) or (o and o:IsShown())
    self:_HideBeam()
    self:_HideSourceOutline()
    if hadChrome then after(BEAM_DUR, popOut) else popOut() end

    safeCall(self.onClose, self, reason or "api")
    perfStop(self.host, "popout:close", t0)
    return self
end

function Popout:IsShown() return self.frame:IsShown() end







local function adopt(po, opts)
    po.family      = opts.family
    po.accent      = normColor(opts.accent)







    po.surface     = UI.ResolveSurfaceStyle(po.host, opts.surface)
    po._outlineOn, po._outlineRadius = nil, nil
    po.onClose     = opts.onClose
    po.onPin       = opts.onPin
    po.onUnpin     = opts.onUnpin
    po.canAutoPin  = opts.canAutoPin
    po.recyclePinned = opts.recyclePinned and true or nil
    po.tetherSource = opts.tetherSource






    po._tetherHeld = nil


    po.badge       = opts.badge
    po:SetHeader(opts.title, opts.icon)
    po:_ApplyAccent()




    po._footerShut = nil
    po.actions     = (type(opts.actions) == "table") and opts.actions or nil
    po:_RenderFooter()
end




local function sweepFamily(host, po)
    if not po.family then return end
    local store = storeFor(host)
    for i = #store.live, 1, -1 do
        local other = store.live[i]
        if other ~= po and not other.closed and other.family == po.family then
            other:Close("family")
        end
    end
end




























































function UI:CreatePopout(opts)
    local host = self
    if type(opts) ~= "table" or type(opts.key) ~= "string" or opts.key == "" then
        error("DandersUI: CreatePopout needs opts.key", 2)
    end
    local L = host.hooks and host.hooks.L
    local store = storeFor(host)


    local pooled = store.pooled[opts.key]


    if not pooled then
        local spares = store.spare[opts.key]
        local n = spares and #spares or 0
        if n > 0 then
            pooled = spares[n]
            spares[n] = nil
            pooled:_Unpin()
            store.pooled[opts.key] = pooled
        end
    end
    if pooled then
        pooled.closed = false
        local t0 = perfStart(host)
        adopt(pooled, opts)
        perfStop(host, "popout:adopt", t0)
        local found = false
        for _, p in ipairs(store.live) do if p == pooled then found = true end end
        if not found then tinsert(store.live, pooled) end
        sweepFamily(host, pooled)
        return pooled
    end

    local po = setmetatable({
        host = host,
        key = opts.key,
        pinnable = opts.pinnable ~= false,
        width = opts.width or 220,
    }, popoutMeta)

    local f = CreateFrame("Frame", nil, opts.parent or UIParent, "BackdropTemplate")
    f:SetFrameStrata(BASE_STRATA)
    f:SetClampedToScreen(true)
    f:SetWidth(po.width + PAD * 2)
    f:EnableMouse(true)










    f:SetScript("OnMouseDown", function() po:Raise() end)
    f:Hide()
    f._popout = po
    po.frame = f









    if f.HookScript then
        f:HookScript("OnHide", function()
            po:HideChrome()
            po:_CancelHold("hide")
        end)
    end




    local notch = f:CreateTexture(nil, "OVERLAY", nil, 2)
    notch:SetTexture(UI.MEDIA .. "Icons\\notch.png")
    notch:SetSize(NOTCH_SIZE, NOTCH_SIZE)
    notch:Hide()
    po.notch = notch




    local bar = CreateFrame("Frame", nil, f)
    bar:SetPoint("TOPLEFT", 0, 0)
    bar:SetPoint("TOPRIGHT", 0, 0)
    bar:SetHeight(TITLE_H)
    po.titleBar = bar





    bar:SetScript("OnMouseDown", function() po:Raise() end)










    local titleFill = f:CreateTexture(nil, "ARTWORK", nil, 1)
    titleFill:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
    titleFill:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", 0, 0)
    local fillC = UI.Colors and UI.Colors.panel
    if fillC then titleFill:SetColorTexture(fillC.r, fillC.g, fillC.b, TITLE.fill) end
    po.titleFill = titleFill






    local titleSep = f:CreateTexture(nil, "ARTWORK", nil, 2)
    titleSep:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", 0, 0)
    titleSep:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", 0, 0)
    titleSep:SetHeight(1)
    local sepC = UI.Colors and UI.Colors.border
    if sepC then titleSep:SetColorTexture(sepC.r, sepC.g, sepC.b, TITLE.sepAlpha) end
    po.titleSep = titleSep

    local iconTex = f:CreateTexture(nil, "OVERLAY")
    iconTex:SetSize(ICON_SIZE, ICON_SIZE)
    iconTex:SetPoint("LEFT", bar, "LEFT", PAD, TITLE_DY)
    iconTex:Hide()
    po.iconTex = iconTex

    po.closeBtn = host:CreateCloseButton(f, {
        size = CLOSE_SIZE,
        onClick = function() po:Close("cross") end,
    })
    po.closeBtn:SetPoint("RIGHT", bar, "RIGHT", -HDR_EDGE, TITLE_DY)

    if po.pinnable then
        po.pinBtn = host:CreateGlyphButton(f, {
            texture = UI.MEDIA .. "Icons\\pin.png",
            size = PIN_SIZE,
            tooltip = { title = L and L["Pin"] or "Pin" },
            onClick = function() po:Pin() end,
        })
        po.pinBtn:SetPoint("RIGHT", po.closeBtn, "LEFT", -HDR_GAP, 0)
    end








    po.titleFS = host:CreateLabelNative(f, { size = 11, color = UI.Colors and UI.Colors.text })
    po.titleFS:SetPoint("LEFT", iconTex, "RIGHT", TITLE_GAP, 0)
    po.titleFS:SetPoint("RIGHT", po.pinBtn or po.closeBtn, "LEFT", -TITLE_GAP, 0)
    if po.titleFS.SetWordWrap then po.titleFS:SetWordWrap(false) end














    if type(opts.headerControls) == "function" then
        local left, right = opts.headerControls(po, bar)
        po.headerLeft, po.headerRight = left, right
        if left or right then



            po.titleFS:ClearAllPoints()
            if left then
                left:ClearAllPoints()
                left:SetPoint("LEFT", iconTex, "RIGHT", HDR_GAP, 0)
                po.titleFS:SetPoint("LEFT", left, "RIGHT", TITLE_GAP, 0)
            else
                po.titleFS:SetPoint("LEFT", iconTex, "RIGHT", TITLE_GAP, 0)
            end
            if right then
                right:ClearAllPoints()
                right:SetPoint("RIGHT", po.pinBtn or po.closeBtn, "LEFT", -HDR_GAP, 0)
                po.titleFS:SetPoint("RIGHT", right, "LEFT", -TITLE_GAP, 0)
            else
                po.titleFS:SetPoint("RIGHT", po.pinBtn or po.closeBtn, "LEFT", -TITLE_GAP, 0)
            end
        end
    end




    po:_SyncHeaderLevel()






    local content = CreateFrame("Frame", nil, f)
    content:SetPoint("TOPLEFT", PAD, -(TITLE_H + PAD))
    content:SetWidth(po.width)
    content:SetHeight(1)
    po.content = content

    adopt(po, opts)
    store.pooled[opts.key] = po
    tinsert(store.live, po)

    safeCall(opts.build, po, content)





    po:_CascadeAccent()
    po:_Resize()
    sweepFamily(host, po)
    return po
end
