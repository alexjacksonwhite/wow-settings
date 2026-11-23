local addonName, DF = ...













local ANIMATION_SPEED = 20
local DASH_LENGTH = 6
local GAP_LENGTH = 6
local PATTERN_LENGTH = DASH_LENGTH + GAP_LENGTH





local UPDATE_INTERVAL = 1 / 30


local SelectionAnimator = CreateFrame("Frame")
SelectionAnimator.elapsed = 0
SelectionAnimator.accum = 0
SelectionAnimator.frames = {}
SelectionAnimator.hasFrames = false

local function SelectionAnimator_OnUpdate(self, elapsed)
    self.elapsed = self.elapsed + elapsed
    self.accum = self.accum + elapsed
    if self.accum < UPDATE_INTERVAL then return end
    self.accum = 0
    local offset = (self.elapsed * ANIMATION_SPEED) % PATTERN_LENGTH
    for highlightFrame in pairs(self.frames) do
        if highlightFrame:IsShown() then
            DF:UpdateAnimatedBorder(highlightFrame, offset)
        end
    end
end


local function SelectionAnimator_Add(frame)
    SelectionAnimator.frames[frame] = true



    SelectionAnimator.accum = UPDATE_INTERVAL
    if not SelectionAnimator.hasFrames then
        SelectionAnimator.hasFrames = true
        SelectionAnimator:SetScript("OnUpdate", SelectionAnimator_OnUpdate)
    end
end

local function SelectionAnimator_Remove(frame)
    SelectionAnimator.frames[frame] = nil
    if SelectionAnimator.hasFrames and not next(SelectionAnimator.frames) then
        SelectionAnimator.hasFrames = false
        SelectionAnimator:SetScript("OnUpdate", nil)
    end
end






local INITIAL_EDGE_DASHES = 20












local function GrowEdgeDashes(parent, dashes, count)
    for i = #dashes + 1, count do
        local dash = parent:CreateTexture(nil, "OVERLAY")
        dash:SetColorTexture(1, 1, 1, 1)
        dash:Hide()
        dashes[i] = dash
    end
    return dashes
end

local function CreateEdgeDashes(parent, count)
    return GrowEdgeDashes(parent, {}, count)
end




function DF:InitAnimatedBorder(ch)
    if ch.animBorder then return ch.animBorder end
    ch.animBorder = {
        topDashes = CreateEdgeDashes(ch, INITIAL_EDGE_DASHES),
        bottomDashes = CreateEdgeDashes(ch, INITIAL_EDGE_DASHES),
        leftDashes = CreateEdgeDashes(ch, INITIAL_EDGE_DASHES),
        rightDashes = CreateEdgeDashes(ch, INITIAL_EDGE_DASHES),
    }
    return ch.animBorder
end












local function DrawHorizontalEdge(ch, border, dashes, isTop, edgeOffset, width, thick, inset, r, g, b, a)
    local numDashes = math.ceil(width / PATTERN_LENGTH) + 2
    if numDashes > #dashes then GrowEdgeDashes(ch, dashes, numDashes) end

    for i = numDashes + 1, #dashes do dashes[i]:Hide() end
    local startPos = -(edgeOffset % PATTERN_LENGTH)
    for i = 1, numDashes do
        local dashStart = startPos + (i - 1) * PATTERN_LENGTH
        local dashEnd = dashStart + DASH_LENGTH
        local visStart, visEnd = math.max(0, dashStart), math.min(width, dashEnd)
        local dash = dashes[i]
        if visEnd > visStart and dash then
            local dashW = visEnd - visStart
            dash:ClearAllPoints()
            if dash.dfLastW ~= dashW or dash.dfLastH ~= thick then
                dash:SetSize(dashW, thick)
                dash.dfLastW, dash.dfLastH = dashW, thick
            end
            if isTop then
                dash:SetPoint("TOPLEFT", ch, "TOPLEFT", inset + visStart, -inset)
            else
                dash:SetPoint("BOTTOMLEFT", ch, "BOTTOMLEFT", inset + visStart, inset)
            end
            if dash.dfLastR ~= r or dash.dfLastG ~= g or dash.dfLastB ~= b or dash.dfLastA ~= a then
                dash:SetColorTexture(r, g, b, a)
                dash.dfLastR, dash.dfLastG, dash.dfLastB, dash.dfLastA = r, g, b, a
            end
            dash:Show()
        elseif dash then
            dash:Hide()
        end
    end
end

local function DrawVerticalEdge(ch, border, dashes, isRight, edgeOffset, height, thick, inset, r, g, b, a)
    local numDashes = math.ceil(height / PATTERN_LENGTH) + 2
    if numDashes > #dashes then GrowEdgeDashes(ch, dashes, numDashes) end
    for i = numDashes + 1, #dashes do dashes[i]:Hide() end
    local startPos = -(edgeOffset % PATTERN_LENGTH)
    for i = 1, numDashes do
        local dashStart = startPos + (i - 1) * PATTERN_LENGTH
        local dashEnd = dashStart + DASH_LENGTH
        local visStart, visEnd = math.max(0, dashStart), math.min(height, dashEnd)
        local dash = dashes[i]
        if visEnd > visStart and dash then
            local dashH = visEnd - visStart
            dash:ClearAllPoints()
            if dash.dfLastW ~= thick or dash.dfLastH ~= dashH then
                dash:SetSize(thick, dashH)
                dash.dfLastW, dash.dfLastH = thick, dashH
            end
            if isRight then
                dash:SetPoint("TOPRIGHT", ch, "TOPRIGHT", -inset, -inset - visStart)
            else
                dash:SetPoint("TOPLEFT", ch, "TOPLEFT", inset, -inset - visStart)
            end
            if dash.dfLastR ~= r or dash.dfLastG ~= g or dash.dfLastB ~= b or dash.dfLastA ~= a then
                dash:SetColorTexture(r, g, b, a)
                dash.dfLastR, dash.dfLastG, dash.dfLastB, dash.dfLastA = r, g, b, a
            end
            dash:Show()
        elseif dash then
            dash:Hide()
        end
    end
end







local function DrawLoopDashes(ch, border, strips, offset)
    local dashes = border.loopDashes
    if not dashes then
        dashes = {}
        border.loopDashes = dashes
    end
    local r, g, b, a = ch.animR or 1, ch.animG or 1, ch.animB or 1, ch.animA or 1
    local used = 0
    for n = 1, #strips do
        local st = strips[n]
        local x, y, w, h, horizontal, dir, len = st[1], st[2], st[3], st[4], st[5], st[6], st[8]
        local start = ((offset - st[7]) % PATTERN_LENGTH) - PATTERN_LENGTH
        while start < len do
            local va, vb = math.max(0, start), math.min(len, start + DASH_LENGTH)
            if vb > va then
                used = used + 1
                if used > #dashes then GrowEdgeDashes(ch, dashes, used) end
                local dash = dashes[used]
                local dx, dy, dw, dh
                if horizontal then
                    dw, dh, dy = vb - va, h, y
                    dx = (dir > 0) and (x + va) or (x + w - vb)
                else
                    dw, dh, dx = w, vb - va, x
                    dy = (dir > 0) and (y + va) or (y + h - vb)
                end
                dash:ClearAllPoints()
                if dash.dfLastW ~= dw or dash.dfLastH ~= dh then
                    dash:SetSize(dw, dh)
                    dash.dfLastW, dash.dfLastH = dw, dh
                end
                dash:SetPoint("TOPLEFT", ch, "TOPLEFT", dx, -dy)
                if dash.dfLastR ~= r or dash.dfLastG ~= g or dash.dfLastB ~= b or dash.dfLastA ~= a then
                    dash:SetColorTexture(r, g, b, a)
                    dash.dfLastR, dash.dfLastG, dash.dfLastB, dash.dfLastA = r, g, b, a
                end
                dash:Show()
            end
            start = start + PATTERN_LENGTH
        end
    end
    for i = used + 1, #dashes do dashes[i]:Hide() end
end

function DF:UpdateAnimatedBorder(ch, offset)
    local border = ch.animBorder
    if not border then return end

    local strips = ch.dfHlLoopStrips
    if strips then return DrawLoopDashes(ch, border, strips, offset) end
    local thick = ch.animThickness or 2
    local inset = ch.animInset or 0
    local r, g, b, a = ch.animR or 1, ch.animG or 1, ch.animB or 1, ch.animA or 1
    local frameWidth, frameHeight = ch:GetWidth(), ch:GetHeight()
    if frameWidth <= 0 or frameHeight <= 0 then return end
    

    local width = frameWidth - (inset * 2)
    local height = frameHeight - (inset * 2)
    if width <= 0 or height <= 0 then return end



    DrawHorizontalEdge(ch, border, border.bottomDashes, false, offset, width, thick, inset, r, g, b, a)
    DrawVerticalEdge(ch, border, border.leftDashes, false, width + offset, height, thick, inset, r, g, b, a)
    DrawHorizontalEdge(ch, border, border.topDashes, true, width + height - offset, width, thick, inset, r, g, b, a)
    DrawVerticalEdge(ch, border, border.rightDashes, true, (2 * width) + height - offset, height, thick, inset, r, g, b, a)
end

local function HideAnimatedBorder(ch)
    if not ch.animBorder then return end
    for _, dashes in pairs(ch.animBorder) do
        for _, dash in ipairs(dashes) do dash:Hide() end
    end
end






















































local HIGHLIGHT_LEVEL = { Aggro = 75, Hover = 76, Selection = 77 }
local HIGHLIGHT_LEVEL_KEY = {
    Aggro     = "aggroHighlightFrameLevel",
    Hover     = "hoverHighlightFrameLevel",
    Selection = "selectionHighlightFrameLevel",
}




local function ApplyHighlightZOrder(ch, frame, highlightType)
    ch:SetFrameStrata(frame:GetFrameStrata())
    local fallback = HIGHLIGHT_LEVEL[highlightType] or HIGHLIGHT_LEVEL.Aggro
    local key = HIGHLIGHT_LEVEL_KEY[highlightType]
    local db = key and DF.GetFrameDB and DF:GetFrameDB(frame)
    local offset = (db and key and db[key]) or fallback
    ch:SetFrameLevel(frame:GetFrameLevel() + offset)
end

local function GetOrCreateHighlight(frame, highlightType)
    local key = "df" .. highlightType .. "Highlight"
    if frame[key] then

        local ch = frame[key]
        ch:ClearAllPoints()
        ch:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
        ch:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
        ApplyHighlightZOrder(ch, frame, highlightType)
        return ch
    end


    local ch = CreateFrame("Frame", nil, UIParent)
    ch:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    ch:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
    ApplyHighlightZOrder(ch, frame, highlightType)
    ch:Hide()
    

    ch.ownerFrame = frame
    

    if not frame.dfHighlightHooked then
        frame:HookScript("OnHide", function(self)
            if self.dfSelectionHighlight then self.dfSelectionHighlight:Hide() end
            if self.dfHoverHighlight then self.dfHoverHighlight:Hide() end
            if self.dfAggroHighlight then self.dfAggroHighlight:Hide() end
        end)
        frame.dfHighlightHooked = true
    end
    

    ch.topLine = ch:CreateTexture(nil, "OVERLAY")
    ch.bottomLine = ch:CreateTexture(nil, "OVERLAY")
    ch.leftLine = ch:CreateTexture(nil, "OVERLAY")
    ch.rightLine = ch:CreateTexture(nil, "OVERLAY")
    
    frame[key] = ch
    return ch
end

local function HideCornerTextures(ch)
    if ch.topRight then ch.topRight:Hide() end
    if ch.bottomLeft then ch.bottomLeft:Hide() end
    if ch.rightTop then ch.rightTop:Hide() end
    if ch.rightBottom then ch.rightBottom:Hide() end
    if ch.bottomRight then ch.bottomRight:Hide() end
    if ch.leftBottom then ch.leftBottom:Hide() end
end

local function HideGlowLayers(ch)
    if ch.glowLayers then
        for _, layer in ipairs(ch.glowLayers) do
            layer:Hide()
        end
    end
end














function DF:InvalidateHighlightStyle(ch)
    if ch then ch._hlSig = nil end
end


























local function HighlightPixelsPerUnit(scale)
    if not scale or scale <= 0 then return nil end
    local _, physH = GetPhysicalScreenSize()
    if not physH or physH <= 0 then return scale end
    return scale * physH / 768
end




function DF:SnapHighlightThickness(thickness, scale)
    local ppu = HighlightPixelsPerUnit(scale)
    if not ppu then return thickness end
    local px = (thickness or 0) * ppu
    px = math.max(1, math.ceil(px - 0.01))
    return px / ppu
end




function DF:SnapHighlightInset(inset, scale)
    if not inset or inset == 0 then return inset end
    local ppu = HighlightPixelsPerUnit(scale)
    if not ppu then return inset end
    return math.floor(inset * ppu + 0.5) / ppu
end


















local SHAPE_BRIDGE = 6
local SHAPED_MODE = { SOLID = true, ANIMATED = true, DASHED = true, GLOW = true }

local function SnapTo(v, ppu)
    if not ppu then return v end
    return math.floor(v * ppu + 0.5) / ppu
end





local function ReadShape(frame, ch, scale)
    local rects = frame:dfHighlightShape()
    if type(rects) ~= "table" then return nil end
    local fs = frame.GetEffectiveScale and frame:GetEffectiveScale()
    local k = (fs and fs > 0 and scale and scale > 0) and (fs / scale) or 1

    local c = rects.circle
    if type(c) == "table" then
        return "c" .. k .. ":" .. c.x .. "," .. c.y .. "," .. c.d .. ":" .. tostring(rects.hole), rects, k
    end
    if #rects == 0 then return nil end
    local parts = { k }
    for n, r in ipairs(rects) do
        parts[n + 1] = r[1] .. "," .. r[2] .. "," .. r[3] .. "," .. r[4]
    end
    return table.concat(parts, "|"), rects, k
end


local function ShapeBase(rects, k, ppu)
    local cells, xs, ys, nx, ny = DF.OutlineGrid(rects, SHAPE_BRIDGE)
    if not cells then return nil end
    local base = {}
    for i = 1, nx do
        for j = 1, ny do
            if cells[i][j] then
                local l, t = SnapTo(xs[i] * k, ppu), SnapTo(ys[j] * k, ppu)
                local r, b = SnapTo(xs[i + 1] * k, ppu), SnapTo(ys[j + 1] * k, ppu)
                if r > l and b > t then base[#base + 1] = { l, t, r, b } end
            end
        end
    end
    return (#base > 0) and base or nil
end




local function OffsetLoop(lp, d, ppu)
    local n, X, Y, DX, DY = lp.n, lp.x, lp.y, lp.dx, lp.dy
    local nxs, nys = {}, {}
    for c = 1, n do
        local p = (c == 1) and n or c - 1

        local hx, vy
        if DY[c] == 0 then hx, vy = DX[c], DY[p] else hx, vy = DX[p], DY[c] end
        nxs[c] = SnapTo(X[c] - d * vy, ppu)
        nys[c] = SnapTo(Y[c] + d * hx, ppu)
    end
    lp.x, lp.y = nxs, nys
end





local function ShapeLoops(base, d, ppu)
    local rects = base
    if d < 0 then
        rects = {}
        for n, rc in ipairs(base) do
            rects[n] = { SnapTo(rc[1] + d, ppu), SnapTo(rc[2] + d, ppu), SnapTo(rc[3] - d, ppu), SnapTo(rc[4] - d, ppu) }
        end
    end
    local cells, xs, ys, nx, ny = DF.OutlineGrid(rects, 0, true)
    if not cells then return {} end
    local loops = DF.OutlineLoops(cells, xs, ys, nx, ny)
    if d > 0 then
        for _, lp in ipairs(loops) do OffsetLoop(lp, d, ppu) end
    end
    return loops
end










local function LoopStrips(loops, t, overlap, out)
    for _, lp in ipairs(loops) do
        local n, X, Y, DX, DY, CV = lp.n, lp.x, lp.y, lp.dx, lp.dy, lp.convex
        local s = 0
        for c = 1, n do
            local q = (c == n) and 1 or c + 1
            local dx, dy = DX[c], DY[c]
            local px, py = X[c], Y[c]
            local L = (X[q] - px) * dx + (Y[q] - py) * dy
            if L > 0 then
                local u0, u1 = 0, L
                if dy == 0 then
                    if not CV[c] then u0 = -t end
                    if not CV[q] then u1 = L + t end
                elseif not overlap then
                    if CV[c] then u0 = t end
                    if CV[q] then u1 = L - t end
                end
                if u1 > u0 then
                    local x, y, w, h
                    if dy == 0 then
                        x = (dx > 0) and (px + u0) or (px - u1)
                        y = (dx > 0) and py or (py - t)
                        w, h = u1 - u0, t
                    else
                        x = (dy > 0) and (px - t) or px
                        y = (dy > 0) and (py + u0) or (py - u1)
                        w, h = t, u1 - u0
                    end
                    out[#out + 1] = { x, y, w, h, dy == 0, (dy == 0) and dx or dy, s + u0, u1 - u0 }
                end
                s = s + L
            end
        end
    end
    return out
end

local function HideShapePieces(ch)
    local pool = ch.dfShapeTex
    if pool then
        for i = 1, #pool do pool[i]:Hide() end
    end
    if ch.dfShapeCircles and DF.HideCircleBands then DF:HideCircleBands(ch.dfShapeCircles) end
end






local function ApplyCircleStyle(ch, mode, spec, k, thickness, inset, r, g, b, alpha)
    if not DF.PaintCircleBands then return false end
    local c = spec.circle
    local cx, cy, d = c.x * k, c.y * k, c.d * k
    local bands = {}
    if mode == "GLOW" then
        local step = math.min(thickness, 2)
        for i = 1, 4 do
            local outer = d + 2 * ((i - 1) * step + inset)
            bands[i] = { outer, outer - 2 * thickness, r, g, b, math.max(0, alpha * (1.1 - (i * 0.25))) }
        end
    else
        local outer = d - 2 * inset
        bands[1] = { outer, outer - 2 * thickness, r, g, b, alpha }
    end
    ch.dfShapeCircles = ch.dfShapeCircles or {}
    DF:PaintCircleBands(ch, ch.dfShapeCircles, cx, cy, bands, spec.hole)
    return true
end



local function PaintStrips(ch, strips, used, r, g, b, a)
    local pool = ch.dfShapeTex
    if not pool then
        pool = {}
        ch.dfShapeTex = pool
    end
    for n = 1, #strips do
        local st = strips[n]
        used = used + 1
        local tex = pool[used]
        if not tex then
            tex = ch:CreateTexture(nil, "OVERLAY")
            pool[used] = tex
        end
        tex:ClearAllPoints()
        tex:SetPoint("TOPLEFT", ch, "TOPLEFT", st[1], -st[2])
        tex:SetSize(st[3], st[4])
        tex:SetColorTexture(r, g, b, a)
        tex:Show()
    end
    return used
end







local function ShapedOnSizeChanged(self)
    local owner = self.ownerFrame
    if self._hlShape and self:IsShown() and owner and owner.dfHighlightShape then
        DF:UpdateHighlights(owner)
    end
end



local function ApplyShapedStyle(ch, mode, rects, k, thickness, inset, r, g, b, alpha, scale)
    if type(rects.circle) == "table" then
        if not ch.dfShapeSizeHooked then
            ch:SetScript("OnSizeChanged", ShapedOnSizeChanged)
            ch.dfShapeSizeHooked = true
        end
        return ApplyCircleStyle(ch, mode, rects, k, thickness, inset, r, g, b, alpha)
    end
    local ppu = HighlightPixelsPerUnit(scale)
    local base = ShapeBase(rects, k, ppu)
    if not base then return false end
    if not ch.dfShapeSizeHooked then
        ch:SetScript("OnSizeChanged", ShapedOnSizeChanged)
        ch.dfShapeSizeHooked = true
    end
    if mode == "SOLID" then
        PaintStrips(ch, LoopStrips(ShapeLoops(base, inset, ppu), thickness, false, {}), 0, r, g, b, alpha)
    elseif mode == "GLOW" then


        local step = math.min(thickness, 2)
        local used = 0
        for i = 1, 4 do
            local offset = (i - 1) * step + inset
            local strips = LoopStrips(ShapeLoops(base, -offset, ppu), thickness, false, {})
            used = PaintStrips(ch, strips, used, r, g, b, math.max(0, alpha * (1.1 - (i * 0.25))))
        end
    else
        DF:InitAnimatedBorder(ch)
        ch.animThickness, ch.animInset = thickness, inset
        ch.animR, ch.animG, ch.animB, ch.animA = r, g, b, alpha
        ch.dfHlLoopStrips = LoopStrips(ShapeLoops(base, inset, ppu), thickness, true, {})
        if mode == "ANIMATED" then
            SelectionAnimator_Add(ch)
            DF:UpdateAnimatedBorder(ch, (SelectionAnimator.elapsed * ANIMATION_SPEED) % PATTERN_LENGTH)
        else
            DF:UpdateAnimatedBorder(ch, 0)
        end
    end
    return true
end













local function ApplyHighlightStyle(ch, mode, thickness, inset, r, g, b, alpha, db)
    if not ch then return end

    local scale = ch:GetEffectiveScale()
    local w, h = ch:GetWidth(), ch:GetHeight()
    local pp = (db and db.pixelPerfect) and 1 or 0
    local shapeSig, shapeRects, shapeK
    local owner = ch.ownerFrame
    if owner and owner.dfHighlightShape and SHAPED_MODE[mode] and DF.OutlineGrid then
        shapeSig, shapeRects, shapeK = ReadShape(owner, ch, scale)
    end









    ch:Show()


    if ch._hlSig
        and ch._hlMode == mode and ch._hlThick == thickness and ch._hlInset == inset
        and ch._hlR == r and ch._hlG == g and ch._hlB == b and ch._hlA == alpha
        and ch._hlPP == pp and ch._hlScale == scale and ch._hlW == w and ch._hlH == h
        and ch._hlShape == shapeSig then
        return
    end
    ch._hlSig = true
    ch._hlMode, ch._hlThick, ch._hlInset = mode, thickness, inset
    ch._hlR, ch._hlG, ch._hlB, ch._hlA = r, g, b, alpha
    ch._hlPP, ch._hlScale, ch._hlW, ch._hlH = pp, scale, w, h
    ch._hlShape = shapeSig

    local top, bottom, left, right = ch.topLine, ch.bottomLine, ch.leftLine, ch.rightLine


    top:Hide() bottom:Hide() left:Hide() right:Hide()
    HideAnimatedBorder(ch)
    HideCornerTextures(ch)
    HideGlowLayers(ch)
    HideShapePieces(ch)
    ch.dfHlLoopStrips = nil
    SelectionAnimator_Remove(ch)




    thickness = DF:SnapHighlightThickness(thickness, scale)
    inset = DF:SnapHighlightInset(inset, scale)

    if shapeRects and ApplyShapedStyle(ch, mode, shapeRects, shapeK, thickness, inset, r, g, b, alpha, scale) then
        return
    end

    if mode == "NONE" then
        ch:Hide()
        return
    elseif mode == "SOLID" then
        top:SetColorTexture(r, g, b, alpha)
        bottom:SetColorTexture(r, g, b, alpha)
        left:SetColorTexture(r, g, b, alpha)
        right:SetColorTexture(r, g, b, alpha)
        
        local pixelThickness = thickness
        

        top:ClearAllPoints()
        top:SetPoint("TOPLEFT", ch, "TOPLEFT", inset, -inset)
        top:SetPoint("TOPRIGHT", ch, "TOPRIGHT", -inset, -inset)
        top:SetHeight(pixelThickness)
        
        bottom:ClearAllPoints()
        bottom:SetPoint("BOTTOMLEFT", ch, "BOTTOMLEFT", inset, inset)
        bottom:SetPoint("BOTTOMRIGHT", ch, "BOTTOMRIGHT", -inset, inset)
        bottom:SetHeight(pixelThickness)
        

        left:ClearAllPoints()
        left:SetPoint("TOPLEFT", ch, "TOPLEFT", inset, -inset)
        left:SetPoint("BOTTOMLEFT", ch, "BOTTOMLEFT", inset, inset)
        left:SetWidth(pixelThickness)
        
        right:ClearAllPoints()
        right:SetPoint("TOPRIGHT", ch, "TOPRIGHT", -inset, -inset)
        right:SetPoint("BOTTOMRIGHT", ch, "BOTTOMRIGHT", -inset, inset)
        right:SetWidth(pixelThickness)
        
        top:Show() bottom:Show() left:Show() right:Show()
        
    elseif mode == "ANIMATED" or mode == "DASHED" then
        DF:InitAnimatedBorder(ch)


        ch.animThickness = thickness
        ch.animInset = inset
        ch.animR, ch.animG, ch.animB, ch.animA = r, g, b, alpha
        
        if mode == "ANIMATED" then
            SelectionAnimator_Add(ch)



            local offset = (SelectionAnimator.elapsed * ANIMATION_SPEED) % PATTERN_LENGTH
            DF:UpdateAnimatedBorder(ch, offset)
        else
            DF:UpdateAnimatedBorder(ch, 0)
        end
        
    elseif mode == "GLOW" then

        if not ch.glowLayers then
            ch.glowLayers = {}
            for i = 1, 4 do
                local layer = CreateFrame("Frame", nil, ch, "BackdropTemplate")
                layer:SetFrameLevel(ch:GetFrameLevel())
                ch.glowLayers[i] = layer
            end
        end
        






















        local GLOW_MAX_STEP = 2
        local step = math.min(thickness, GLOW_MAX_STEP)
        local baseSize = thickness
        for i, layer in ipairs(ch.glowLayers) do
            local offset = (i - 1) * step + inset
            local layerAlpha = alpha * (1.1 - (i * 0.25))
            
            layer:ClearAllPoints()
            layer:SetPoint("TOPLEFT", ch, "TOPLEFT", -offset, offset)
            layer:SetPoint("BOTTOMRIGHT", ch, "BOTTOMRIGHT", offset, -offset)
            layer:SetBackdrop({
                edgeFile = "Interface\\Buttons\\WHITE8x8",
                edgeSize = baseSize,
            })
            layer:SetBackdropBorderColor(r, g, b, math.max(0, layerAlpha))
            layer:Show()
        end
        
    elseif mode == "CORNERS" then
        local cornerLen = math.min(12, ch:GetWidth() * 0.2, ch:GetHeight() * 0.2)
        

        if db and db.pixelPerfect then
            cornerLen = DF:PixelPerfect(cornerLen)
        end
        
        top:SetColorTexture(r, g, b, alpha)
        left:SetColorTexture(r, g, b, alpha)
        
        top:ClearAllPoints()
        top:SetPoint("TOPLEFT", ch, "TOPLEFT", inset, -inset)
        top:SetSize(cornerLen, thickness)
        
        left:ClearAllPoints()
        left:SetPoint("TOPLEFT", ch, "TOPLEFT", inset, -inset)
        left:SetSize(thickness, cornerLen)
        

        if not ch.topRight then
            ch.topRight = ch:CreateTexture(nil, "OVERLAY")
            ch.bottomLeft = ch:CreateTexture(nil, "OVERLAY")
            ch.rightTop = ch:CreateTexture(nil, "OVERLAY")
            ch.rightBottom = ch:CreateTexture(nil, "OVERLAY")
            ch.bottomRight = ch:CreateTexture(nil, "OVERLAY")
            ch.leftBottom = ch:CreateTexture(nil, "OVERLAY")
        end
        
        for _, tex in pairs({ch.topRight, ch.rightTop, ch.bottomLeft, ch.leftBottom, ch.bottomRight, ch.rightBottom}) do
            tex:ClearAllPoints()
            tex:SetColorTexture(r, g, b, alpha)
        end
        
        ch.topRight:SetPoint("TOPRIGHT", ch, "TOPRIGHT", -inset, -inset)
        ch.topRight:SetSize(cornerLen, thickness)
        ch.topRight:Show()
        
        ch.rightTop:SetPoint("TOPRIGHT", ch, "TOPRIGHT", -inset, -inset)
        ch.rightTop:SetSize(thickness, cornerLen)
        ch.rightTop:Show()
        
        ch.bottomLeft:SetPoint("BOTTOMLEFT", ch, "BOTTOMLEFT", inset, inset)
        ch.bottomLeft:SetSize(cornerLen, thickness)
        ch.bottomLeft:Show()
        
        ch.leftBottom:SetPoint("BOTTOMLEFT", ch, "BOTTOMLEFT", inset, inset)
        ch.leftBottom:SetSize(thickness, cornerLen)
        ch.leftBottom:Show()
        
        ch.bottomRight:SetPoint("BOTTOMRIGHT", ch, "BOTTOMRIGHT", -inset, inset)
        ch.bottomRight:SetSize(cornerLen, thickness)
        ch.bottomRight:Show()
        
        ch.rightBottom:SetPoint("BOTTOMRIGHT", ch, "BOTTOMRIGHT", -inset, inset)
        ch.rightBottom:SetSize(thickness, cornerLen)
        ch.rightBottom:Show()
        
        top:Show()
        left:Show()
    end

end














function DF:UpdateHighlights(frame, forceSelection, forceAggro)
    if not frame then return end
    

    local debugHighlights = false
    if debugHighlights then
        DF:Out("Highlights", "UpdateHighlights")
        print("  frame:", frame:GetName() or "unnamed")
        print("  dfIsTestFrame:", frame.dfIsTestFrame and "true" or "false")
        print("  isRaidFrame:", frame.isRaidFrame and "true" or "false")
        print("  DF.testMode:", DF.testMode and "true" or "false")
        print("  DF.raidTestMode:", DF.raidTestMode and "true" or "false")
    end
    



    if not frame.dfIsTestFrame and not frame.dfStandalone and not frame.isRaidFrame
        and not frame.isArenaFrame and IsInRaid() then

        if frame.dfSelectionHighlight then frame.dfSelectionHighlight:Hide() end
        if frame.dfHoverHighlight then frame.dfHoverHighlight:Hide() end
        if frame.dfAggroHighlight then frame.dfAggroHighlight:Hide() end
        return
    end
    



    local isFrameVisible = frame.dfIsTestFrame and frame:IsShown() or frame:IsVisible()
    if debugHighlights then
        print("  isFrameVisible:", isFrameVisible and "true" or "false")
    end
    if not isFrameVisible then

        if frame.dfSelectionHighlight then frame.dfSelectionHighlight:Hide() end
        if frame.dfHoverHighlight then frame.dfHoverHighlight:Hide() end
        if frame.dfAggroHighlight then frame.dfAggroHighlight:Hide() end
        return
    end
    

    if DF:MemTestDisabled("enableHighlights") then return end
    

    local db = DF:GetFrameDB(frame)
    if not db then return end
    
    local unit = frame.unit
    

    local inTestMode = DF:FrameInTestScope(frame, "any")
    if debugHighlights then
        print("  inTestMode:", inTestMode and "true" or "false")
    end


    local forceThreat
    if inTestMode and forceSelection == nil and forceAggro == nil then

        local frameIndex = nil
        



        if frame.dfIsTestFrame then
            if frame.isRaidFrame then
                frameIndex = (frame.index or 1) - 1
            else
                frameIndex = frame.index
            end
        else


            DF:IteratePartyFrames(function(f, idx, u)
                if f == frame then
                    frameIndex = idx
                    return true
                end
            end)
            

            if frameIndex == nil then
                DF:IterateRaidFrames(function(f, idx, u)
                    if f == frame then
                        frameIndex = idx - 1
                        return true
                    end
                end)
            end
        end
        
        if debugHighlights then
            print("  frameIndex:", frameIndex or "nil")
            print("  db.testShowSelection:", db.testShowSelection and "true" or "false")
            print("  db.testShowAggro:", db.testShowAggro and "true" or "false")
        end
        

        if frameIndex ~= nil then
            if db.testShowSelection then

                if frame.dfTestSelected ~= nil then
                    forceSelection = frame.dfTestSelected and true or false
                else
                    forceSelection = (frameIndex == 0)
                end
            end
            if db.testShowAggro then



















                forceThreat = (frameIndex == 1 and 3)
                    or (frameIndex == 2 and 2)
                    or (frameIndex == 4 and 1)
                    or nil
            end
        end
        
        if debugHighlights then
            print("  forceSelection:", forceSelection == true and "true" or (forceSelection == false and "false" or "nil"))
            print("  forceAggro:", forceAggro == true and "true" or (forceAggro == false and "false" or "nil"))
        end
    end
    

    local isSelected = forceSelection
    if isSelected == nil then
        isSelected = unit and DF.UnitIsUnit(unit, "target")
    end
    

    local isAggro = forceAggro
    local status = 0
    if isAggro == nil then


        status = forceThreat or (unit and UnitThreatSituation(unit)) or 0

        if db.aggroOnlyTanking then
            isAggro = status and status == 3
        else
            isAggro = status and status > 0
        end





        if isAggro and db.aggroHideOnTanks and unit then



            local role = UnitGroupRolesAssigned(unit)
            if not (issecretvalue and issecretvalue(role)) and role == "TANK" then
                isAggro = false
            end
        end
















        local isDeadOrOffline
        if frame.dfIsDead ~= nil then
            isDeadOrOffline = frame.dfIsDead
        else
            isDeadOrOffline = unit and UnitIsDeadOrGhost(unit)
        end
        if isAggro and isDeadOrOffline then
            isAggro = false
        end
    end







    frame.dfThreatStatus = status
    if DF.UpdateTextDesigner then DF:UpdateTextDesigner(frame, "threat") end
    

    local selectionMode = db.selectionHighlightMode or "SOLID"
    local aggroMode = db.aggroHighlightMode or "SOLID"
    
    if debugHighlights then
        print("  selectionMode:", selectionMode)
        print("  aggroMode:", aggroMode)
        print("  isSelected:", isSelected and "true" or "false")
        print("  isAggro:", isAggro and "true" or "false")
    end
    

    local selectionHighlight = GetOrCreateHighlight(frame, "Selection")
    local wantSelection = isSelected and selectionMode ~= "NONE"
    
    if debugHighlights then
        print("  wantSelection:", wantSelection and "true" or "false")
    end
    
    if wantSelection then
        local c = db.selectionHighlightColor or {r = 1, g = 1, b = 1}
        local selThickness = db.selectionHighlightThickness or 2
        local selInset = db.selectionHighlightInset or 0
        















        ApplyHighlightStyle(
            selectionHighlight,
            selectionMode,
            selThickness,
            selInset,
            c.r, c.g, c.b,
            db.selectionHighlightAlpha or 1,
            db
        )
    else
        HideAnimatedBorder(selectionHighlight)
        HideGlowLayers(selectionHighlight)
        selectionHighlight:Hide()
        SelectionAnimator_Remove(selectionHighlight)



        DF:InvalidateHighlightStyle(selectionHighlight)
    end
    

    local hoverHighlight = GetOrCreateHighlight(frame, "Hover")
    local hoverMode = db.hoverHighlightMode or "NONE"
    local isHovered = frame.dfIsHovered
    local wantHover = isHovered and hoverMode ~= "NONE"
    
    if wantHover then
        local c = db.hoverHighlightColor or {r = 1, g = 1, b = 1}
        local hoverThickness = db.hoverHighlightThickness or 2
        local hoverInset = db.hoverHighlightInset or 0
        


        ApplyHighlightStyle(
            hoverHighlight,
            hoverMode,
            hoverThickness,
            hoverInset,
            c.r, c.g, c.b,
            db.hoverHighlightAlpha or 0.8,
            db
        )
    else
        HideAnimatedBorder(hoverHighlight)
        HideGlowLayers(hoverHighlight)
        hoverHighlight:Hide()
        SelectionAnimator_Remove(hoverHighlight)
        DF:InvalidateHighlightStyle(hoverHighlight)
    end
    

    local aggroHighlight = GetOrCreateHighlight(frame, "Aggro")
    local wantAggro = isAggro and aggroMode ~= "NONE"
    

    local aggroR, aggroG, aggroB = 1, 0, 0
    if wantAggro then
        if db.aggroUseCustomColors then

            if status == 1 then
                local c = db.aggroColorHighThreat or {r = 1, g = 1, b = 0.47}
                aggroR, aggroG, aggroB = c.r, c.g, c.b
            elseif status == 2 then
                local c = db.aggroColorHighestThreat or {r = 1, g = 0.6, b = 0}
                aggroR, aggroG, aggroB = c.r, c.g, c.b
            else
                local c = db.aggroColorTanking or {r = 1, g = 0, b = 0}
                aggroR, aggroG, aggroB = c.r, c.g, c.b
            end
        elseif GetThreatStatusColor then




            aggroR, aggroG, aggroB = GetThreatStatusColor(status)

            aggroR = aggroR or 1
            aggroG = aggroG or 0
            aggroB = aggroB or 0
        end
    end
    

    local useHealthColor = aggroMode == "HEALTH_COLOR"
    frame.dfAggroActive = wantAggro and useHealthColor
    if frame.dfAggroActive then
        frame.dfAggroColor = {r = aggroR, g = aggroG, b = aggroB}


        local adOwnsColor = frame.dfAD and frame.dfAD.healthbar
        if frame.healthBar and not adOwnsColor then
            frame.healthBar:SetStatusBarColor(aggroR, aggroG, aggroB)
            local tex = frame.healthBar:GetStatusBarTexture()
            if tex then
                tex:SetVertexColor(aggroR, aggroG, aggroB)
            end
        end
    else
        frame.dfAggroColor = nil

        if frame.dfAggroColorWasActive and not inTestMode then
            if DF.ApplyHealthColors then
                DF:ApplyHealthColors(frame)
            end
        end
    end
    frame.dfAggroColorWasActive = frame.dfAggroActive
    

    local wantAggroBorder = wantAggro and not useHealthColor
    
    if wantAggroBorder then
        local aggroThickness = db.aggroHighlightThickness or 2
        local aggroInset = db.aggroHighlightInset or 0
        


        ApplyHighlightStyle(
            aggroHighlight,
            aggroMode,
            aggroThickness,
            aggroInset,
            aggroR, aggroG, aggroB,
            db.aggroHighlightAlpha or 1,
            db
        )
    else
        HideAnimatedBorder(aggroHighlight)
        HideGlowLayers(aggroHighlight)
        aggroHighlight:Hide()
        SelectionAnimator_Remove(aggroHighlight)
        DF:InvalidateHighlightStyle(aggroHighlight)
    end
end






local function FindFrameByUnit(unit)
    if not unit then return nil end
    

    if DF.unitFrameMap and DF.unitFrameMap[unit] then
        return DF.unitFrameMap[unit]
    end
    
    local foundFrame = nil
    

    if DF.IsInArena and DF:IsInArena() then
        if DF.IterateArenaFrames then
            DF:IterateArenaFrames(function(frame, index, frameUnit)
                if frame and frame.unit == unit then
                    foundFrame = frame
                    return true
                end
            end)
        end
        return foundFrame
    end
    

    if not IsInRaid() then
        DF:IteratePartyFrames(function(frame, index, frameUnit)
            if frame and frame.unit == unit then
                foundFrame = frame
                return true
            end
        end)
        
        if foundFrame then return foundFrame end
    end
    

    DF:IterateRaidFrames(function(frame, index, frameUnit)
        if frame and frame.unit == unit then
            foundFrame = frame
            return true
        end
    end)
    
    return foundFrame
end


local function UpdateAllHighlights()

    if DF.IsInArena and DF:IsInArena() then
        if DF.IterateArenaFrames then
            DF:IterateArenaFrames(function(frame, index, unit)
                if frame and frame:IsShown() then
                    DF:UpdateHighlights(frame)
                end
            end)
        end
    elseif not IsInRaid() then

        DF:IteratePartyFrames(function(frame, index, unit)
            if frame and frame:IsShown() then
                DF:UpdateHighlights(frame)
            end
        end)
    end
    

    if not (DF.IsInArena and DF:IsInArena()) then
        DF:IterateRaidFrames(function(frame, index, unit)
            if frame and frame:IsShown() then
                DF:UpdateHighlights(frame)
            end
        end)
    end
    








    if DF.IteratePinnedFrames then
        DF.IteratePinnedFrames(function(child)
            if child and child:IsShown() and child.unit then
                DF:UpdateHighlights(child)
            end
        end)
    end
end


DF.UpdateAllHighlights = UpdateAllHighlights
















if DF.UpdateAll_Now then
    hooksecurefunc(DF, "UpdateAll_Now", function()

        if not (DF.GroupHeadersReady and DF:GroupHeadersReady()) or DF.testMode or DF.raidTestMode then return end
        UpdateAllHighlights()
    end)
end











local highlightEventFrame = CreateFrame("Frame")
highlightEventFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
highlightEventFrame:RegisterEvent("UNIT_THREAT_SITUATION_UPDATE")
highlightEventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
highlightEventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")

highlightEventFrame:SetScript("OnEvent", function(self, event, ...)

    if not (DF.GroupHeadersReady and DF:GroupHeadersReady()) then return end
    
    if event == "PLAYER_TARGET_CHANGED" then


        UpdateAllHighlights()
        
    elseif event == "UNIT_THREAT_SITUATION_UPDATE" then

        local unit = ...


        if type(unit) == "string" and unit:find("^nameplate") then return end
        local frame = FindFrameByUnit(unit)
        if frame and frame:IsShown() then
            DF:UpdateHighlights(frame)
        end

        if unit and DF.PinnedFrames and DF.PinnedFrames.initialized then
            for setIndex = 1, (DF.PinnedFrames.MAX_SETS or 4) do
                local header = DF.PinnedFrames.headers[setIndex]
                if header and header:IsShown() then
                    local maxChildren = IsInRaid() and 40 or 5
                    for i = 1, maxChildren do

                        local child = header:GetAttribute(DF.CHILD_ATTR[i])
                        if child and child:IsShown() and child.unit == unit then
                            DF:UpdateHighlights(child)
                        end
                    end
                end
            end
        end
        
    elseif event == "PLAYER_REGEN_ENABLED" or event == "PLAYER_ENTERING_WORLD" then


        C_Timer.After(0.1, UpdateAllHighlights)
    end
end)
