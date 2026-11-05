local addonName, NS = ...
local UI = NS.__DandersUI
if not UI then return end

local S = UI._state
local P = UI._priv

local math, ipairs, pairs, setmetatable = math, ipairs, pairs, setmetatable
local type, rawget, rawset = type, rawget, rawset
local CreateFrame, UIParent, Mixin = CreateFrame, UIParent, Mixin
local GetCursorPosition, GetPhysicalScreenSize = GetCursorPosition, GetPhysicalScreenSize
local BackdropTemplateMixin = BackdropTemplateMixin





local C_BACKGROUND = {r = 0.08, g = 0.08, b = 0.08, a = 0.95}
local C_PANEL      = {r = 0.12, g = 0.12, b = 0.12, a = 1}
local C_ELEMENT    = {r = 0.18, g = 0.18, b = 0.18, a = 1}
local C_BORDER     = {r = 0.25, g = 0.25, b = 0.25, a = 1}
local C_ACCENT     = {r = 0.45, g = 0.45, b = 0.95, a = 1}
local C_RAID       = {r = 1.0, g = 0.5, b = 0.2, a = 1}
local C_HOVER      = {r = 0.22, g = 0.22, b = 0.22, a = 1}
local C_TEXT       = {r = 0.9, g = 0.9, b = 0.9, a = 1}
local C_TEXT_DIM   = {r = 0.6, g = 0.6, b = 0.6, a = 1}


local C_TEXT_CAPTION = {r = 0.78, g = 0.78, b = 0.78, a = 1}
local C_WARNING    = {r = 0.95, g = 0.35, b = 0.35, a = 1}





local C_NOTICE     = {r = 0.91, g = 0.66, b = 0.25, a = 1}



local C_ANCHOR_ROOT = {r = 0.35, g = 0.78, b = 0.45, a = 1}




local C_ANCHORED   = {r = 0.55, g = 0.40, b = 0.85, a = 1}




local C_DANGER     = {r = 0.8,  g = 0.2,  b = 0.2,  a = 1}





UI.Colors = {
    background = C_BACKGROUND,
    panel      = C_PANEL,
    element    = C_ELEMENT,
    border     = C_BORDER,
    accent     = C_ACCENT,
    raid       = C_RAID,
    hover      = C_HOVER,
    text       = C_TEXT,
    textDim    = C_TEXT_DIM,
    textCaption = C_TEXT_CAPTION,
    warning    = C_WARNING,
    notice     = C_NOTICE,
    anchorRoot = C_ANCHOR_ROOT,
    anchored   = C_ANCHORED,
    danger     = C_DANGER,
}








UI.DialogColors = {




    background = C_BACKGROUND,
    panel      = C_PANEL,
    element    = C_ELEMENT,
    border     = C_BORDER,
    accent     = C_ACCENT,
    hover      = C_HOVER,
    text       = C_TEXT,
    textDim    = C_TEXT_DIM,
    selected   = {r = 0.28, g = 0.28, b = 0.45, a = 1},

    green      = {r = 0.2,  g = 0.9,  b = 0.2},
    red        = {r = 0.9,  g = 0.25, b = 0.25},
    orange     = {r = 0.85, g = 0.55, b = 0.1},
}






































UI.RowGap = 14
















UI.RowGapTight = 8



UI.RowCompact = {
    checkbox    = true,
    colorpicker = true,
}


















UI.Space = {
    section = 10,
    block   = 20,
    footer  = 12,
}

UI.RowHeight = {
    checkbox    = 35,
    slider      = 46,
    dropdown    = 54,
    colorpicker = 38,
    editbox     = 53,

    anchorgrid  = 16 + 38 + UI.RowGap,












    labelPad    = 5 + UI.RowGap,










    sectionHeader = 11.1 + 11.9 + UI.RowGap,




    groupTitle  = 11.9 + UI.RowGap,
}
















UI.Scroll = {



    bar = 10,



    pad = 4,











    overlayIdle  = 4,





    overlayHit   = 12,
    overlayHold  = 0.6,
    overlayAlpha = 0.35,
}


UI.Scroll.gutter = UI.Scroll.bar + UI.Scroll.pad











UI.SettingsBox = {



    group      = 280,




    pad        = 10,


    colMargin  = 5,




    minCol     = 285,

    colGutter  = 20,





    innerGap   = 10,
}













UI.PopoutContentWidth = UI.SettingsBox.group - 2 * UI.SettingsBox.pad




















UI.PopoutTitle = {



    topPad   = 6,



    row      = 28,




    fill     = 0.9,






    sepAlpha = 0.8,
}


UI.PopoutTitleHeight = UI.PopoutTitle.topPad + UI.PopoutTitle.row








UI.PopoutFooter = {




    height    = 32,


    btnHeight = 18,


    gap       = 6,



    sepAlpha  = UI.PopoutTitle.sepAlpha,
}

































UI.SurfaceStyle = {
    style          = "rounded",
    radius         = 8,
    borderWidth    = 2,
    rowBorderWidth = 1,
}







function UI:SetSurfaceStyle(style)
    rawset(self, "_surfaceStyle", (type(style) == "table") and style or nil)
    return self
end

function UI:GetSurfaceStyle()
    return rawget(self, "_surfaceStyle")
end













function UI.ResolveSurfaceStyle(host, opt)
    if opt == false then return nil end
    local s = (type(opt) == "table") and opt
              or (opt == nil and type(host) == "table" and rawget(host, "_surfaceStyle"))
              or nil
    if not s or s.style ~= "rounded" then return nil end
    return s
end


UI.PopoutPad = 10




























UI.PopoutRow = {
    plate     = 44,
    gap       = 10,


    padX      = 10,
    labelGap  = 10,
    colGap    = 6,


    check     = 16,
    checkTick = 9,
    gear      = 14,
    chevron   = 10,






    badgeW    = 22,
    badgeH    = 16,




    modTick   = 5,




    labelSize   = 12,
    summarySize = 11,
    badgeSize   = 10,





    restFill     = 0.55,
    hoverFill    = 0.75,
    restBorder   = 0.8,





    activeFill   = 0.14,
    activeHover  = 0.20,
    activeBorder = 1,
    badgeFill    = 0.55,
    badgeBorder  = 0.45,













































    nameH        = 12,
    controlH     = 24,
    linePad      = 10,
    cellGap      = 10,
    nameSize     = 9,
    minControl   = 98,
    splitCell    = 166,









    footer       = 18,
    footerFill   = 0.85,













    footerHover  = 1.0,
    footerBorder = 0.6,
    footerOn     = 0.22,
    footerOnHover = 0.30,

















    plateStrip   = 30,
    stripArc     = 8,
    modTickGap   = 2,


















    plateCompact = 32,
    gapCompact   = 4,



    padCompact   = 6,












    dropdownH    = 24,
    sliderH      = 50,
    sliderBarMid = 22,
}


UI.PopoutRow.slot = UI.PopoutRow.plate + UI.PopoutRow.gap



UI.PopoutRow.lineH = UI.PopoutRow.nameH + UI.PopoutRow.controlH




local function ResolveRowHeight(widget, height)
    if widget and widget.fixedRowHeight and widget.preferredHeight then
        return widget.preferredHeight
    end
    return height or (widget and widget.preferredHeight) or 55
end
UI.ResolveRowHeight = ResolveRowHeight


S.currentOpenDropdown = nil


local function CloseOpenDropdown()
    if S.currentOpenDropdown and S.currentOpenDropdown:IsShown() then
        S.currentOpenDropdown:Hide()
    end
    S.currentOpenDropdown = nil
end
P.CloseOpenDropdown = CloseOpenDropdown


















function UI:CursorPos(frame)
    local scale = frame and frame.GetEffectiveScale and frame:GetEffectiveScale()
    if not scale or scale == 0 then scale = UIParent:GetEffectiveScale() end
    if not scale or scale == 0 then scale = 1 end
    local x, y = GetCursorPosition()
    return x / scale, y / scale
end





local function PixelsPerUnit(frame)
    local eff = frame and frame.GetEffectiveScale and frame:GetEffectiveScale()
    local _, physH = GetPhysicalScreenSize()
    if not (eff and eff > 0 and physH and physH > 0) then return nil end
    return eff * physH / 768
end
P.PixelsPerUnit = PixelsPerUnit

























local function SnapLen(frame, v)
    if not v then return v end
    local ppu = PixelsPerUnit(frame)
    if not ppu then return v end
    return math.floor(v * ppu + 0.5) / ppu
end
UI.SnapLen = SnapLen





local function SnapLenUp(frame, v)
    if not v then return v end
    local ppu = PixelsPerUnit(frame)
    if not ppu then return v end
    return math.ceil(v * ppu) / ppu
end
UI.SnapLenUp = SnapLenUp












local function SnapHeightEven(frame, v)
    if not v then return v end
    local ppu = PixelsPerUnit(frame)
    if not ppu then return v end
    return math.max(2, math.floor(v * ppu / 2 + 0.5) * 2) / ppu
end
UI.SnapHeightEven = SnapHeightEven



































local pixelBordered = setmetatable({}, { __mode = "k" })
local PX_SIDES = { "top", "bottom", "left", "right" }




























local PX_BORDER_THICKNESS = 2





local PX_BORDER_ALPHA = 0.7




local function LayoutPixelBorder(frame)
    local b = frame._pxBorder
    if not b then return end
    local ppu = PixelsPerUnit(frame)
    if not ppu then return end


















    local devicePx = PX_BORDER_THICKNESS * (frame._pxWeight or 1)
    local px = devicePx / ppu
    frame._pxDevicePx = devicePx
    frame._pxPpu = ppu

    b.top:ClearAllPoints()
    b.top:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    b.top:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
    b.top:SetHeight(px)

    b.bottom:ClearAllPoints()
    b.bottom:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
    b.bottom:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
    b.bottom:SetHeight(px)

    b.left:ClearAllPoints()
    b.left:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    b.left:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
    b.left:SetWidth(px)

    b.right:ClearAllPoints()
    b.right:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
    b.right:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
    b.right:SetWidth(px)
end














local function SetPixelBorderColor(self, r, g, b, a)
    local bd = self._pxBorder
    if not bd then return end
    a = a or 1



    local c = self._pxColor
    if c then c[1], c[2], c[3], c[4] = r, g, b, a
    else      self._pxColor = { r, g, b, a } end


    local drawn = a * PX_BORDER_ALPHA
    for _, side in ipairs(PX_SIDES) do
        bd[side]:SetColorTexture(r, g, b, drawn)
    end
end




local function GetPixelBorderColor(self)
    local c = self._pxColor
    if not c then return end
    return c[1], c[2], c[3], c[4]
end








local function RelayoutPixelBorderOnShow(self)
    if PixelsPerUnit(self) ~= self._pxPpu then LayoutPixelBorder(self) end
end


function UI:ApplyPixelBorder(frame, color, weight)
    frame._pxWeight = weight or frame._pxWeight or 1
    local b = frame._pxBorder
    if not b then
        b = {}
        for _, side in ipairs(PX_SIDES) do










            local tex = frame:CreateTexture(nil, "ARTWORK", nil, 7)








            if tex.SetSnapToPixelGrid then tex:SetSnapToPixelGrid(false) end

            if tex.SetTexelSnappingBias then tex:SetTexelSnappingBias(0) end
            b[side] = tex
        end
        frame._pxBorder = b
        pixelBordered[frame] = true
        if frame.HookScript then
            frame:HookScript("OnShow", RelayoutPixelBorderOnShow)
        end
    end





    frame.SetPixelBorderColor    = SetPixelBorderColor
    frame.SetBackdropBorderColor = SetPixelBorderColor
    frame.GetBackdropBorderColor = GetPixelBorderColor
    local c = color or { 1, 1, 1, 0.08 }
    SetPixelBorderColor(frame, c[1], c[2], c[3], c[4] or 1)


    for _, side in ipairs(PX_SIDES) do b[side]:Show() end
    LayoutPixelBorder(frame)
    return frame
end







local function RevertPixelBorder(frame)
    if not frame or not frame._pxBorder then return end
    UI:HidePixelBorder(frame)
    frame.SetPixelBorderColor    = nil
    frame.SetBackdropBorderColor = BackdropTemplateMixin.SetBackdropBorderColor
    frame.GetBackdropBorderColor = BackdropTemplateMixin.GetBackdropBorderColor
end




function UI:HidePixelBorder(frame)
    local b = frame and frame._pxBorder
    if not b then return end
    for _, side in ipairs(PX_SIDES) do b[side]:Hide() end
end

















local function CreateElementBackdrop(frame, opts)
    opts = opts or {}
    local fill, outline = opts.fill ~= false, opts.outline ~= false

















    local usePixel = outline and not opts.backdropEdge
    if not frame.SetBackdrop then Mixin(frame, BackdropTemplateMixin) end
    local inset = opts.inset
    frame:SetBackdrop({
        bgFile   = fill and "Interface\\Buttons\\WHITE8x8" or nil,
        edgeFile = (outline and not usePixel) and "Interface\\Buttons\\WHITE8x8" or nil,
        edgeSize = (outline and not usePixel) and (opts.edgeSize or 1) or nil,
        insets   = inset and { left = inset, right = inset,
                               top = inset, bottom = inset } or nil,
    })
    if fill then
        local c = opts.bgColor
        if c then frame:SetBackdropColor(c.r or c[1], c.g or c[2], c.b or c[3], c.a or c[4] or 1)
        else      frame:SetBackdropColor(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, C_ELEMENT.a) end
    end
    if outline then
        local c = opts.borderColor
        if usePixel then
            UI:ApplyPixelBorder(frame,
                c and { c.r or c[1], c.g or c[2], c.b or c[3], c.a or c[4] or 1 }
                  or { C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.5 },
                opts.edgeSize)
        else
            RevertPixelBorder(frame)
            if c then
                frame:SetBackdropBorderColor(c.r or c[1], c.g or c[2], c.b or c[3], c.a or c[4] or 1)
            else
                frame:SetBackdropBorderColor(C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.5)
            end
        end
    else





        UI:HidePixelBorder(frame)
    end
    return frame
end









local function CreatePanelBackdrop(frame)
    return CreateElementBackdrop(frame, {
        bgColor     = C_BACKGROUND,
        borderColor = { 0, 0, 0, 1 },
    })
end






P.CreateElementBackdrop = CreateElementBackdrop
P.CreatePanelBackdrop   = CreatePanelBackdrop


















local function ApplyOverlayScrollBar(scrollFrame, sb)


    if sb.dfOverlay then return end

    local ticker = CreateFrame("Frame", nil, sb)
    ticker:Hide()

    local function SetWide(wide)
        if sb.dfOverlayWide == wide then return end
        sb.dfOverlayWide = wide
        local w = wide and UI.Scroll.bar or UI.Scroll.overlayIdle
        sb:SetWidth(w)
        sb:SetAlpha(wide and 1 or UI.Scroll.overlayAlpha)


        local grow = math.max(0, (UI.Scroll.overlayHit - w) / 2)
        if sb.SetHitRectInsets then sb:SetHitRectInsets(-grow, -grow, 0, 0) end
        if sb.Thumb and sb.Thumb.SetHitRectInsets then
            sb.Thumb:SetHitRectInsets(-grow, -grow, 0, 0)
        end
    end




    ticker:SetScript("OnUpdate", function(self, elapsed)
        if sb.dfOverlayHover or sb.dfOverlayHeld then sb.dfOverlayIdle = 0 return end
        sb.dfOverlayIdle = (sb.dfOverlayIdle or 0) + (elapsed or 0)
        if sb.dfOverlayIdle >= UI.Scroll.overlayHold then
            self:Hide()
            SetWide(false)
        end
    end)

    local function Wake()
        sb.dfOverlayIdle = 0
        SetWide(true)
        ticker:Show()
    end


    sb.dfOverlayWake = Wake
    sb.dfOverlayTicker = ticker
    sb.dfOverlay = true

    local function Enter() sb.dfOverlayHover = true; Wake() end
    local function Leave() sb.dfOverlayHover = false; sb.dfOverlayIdle = 0 end
    sb:HookScript("OnEnter", Enter)
    sb:HookScript("OnLeave", Leave)
    if sb.Thumb and sb.Thumb.HookScript then
        sb.Thumb:HookScript("OnEnter", Enter)
        sb.Thumb:HookScript("OnLeave", Leave)
        sb.Thumb:HookScript("OnMouseDown", function() sb.dfOverlayHeld = true; Wake() end)
        sb.Thumb:HookScript("OnMouseUp", function() sb.dfOverlayHeld = false; sb.dfOverlayIdle = 0 end)
    end



    if scrollFrame.HookScript then
        scrollFrame:HookScript("OnVerticalScroll", Wake)
        scrollFrame:HookScript("OnMouseWheel", Wake)
    end

    SetWide(false)
end





local function StyleScrollBar(scrollFrame, opts)
    local sb = scrollFrame.ScrollBar
    if not sb then return end


    if sb.Background then sb.Background:Hide() end
    if sb.Track then
        if sb.Track.Begin then sb.Track.Begin:Hide() end
        if sb.Track.End then sb.Track.End:Hide() end
        if sb.Track.Middle then sb.Track.Middle:Hide() end
    end


    if sb.Thumb then
        if sb.Thumb.Begin then sb.Thumb.Begin:Hide() end
        if sb.Thumb.End then sb.Thumb.End:Hide() end
        if sb.Thumb.Middle then sb.Thumb.Middle:Hide() end
        if not sb.Thumb.customBg then
            local thumb = sb.Thumb:CreateTexture(nil, "ARTWORK")
            thumb:SetAllPoints()
            thumb:SetColorTexture(0.4, 0.4, 0.4, 0.8)
            sb.Thumb.customBg = thumb
        end
    end


    if sb.Back then sb.Back:Hide() sb.Back:SetSize(1, 1) end
    if sb.Forward then sb.Forward:Hide() sb.Forward:SetSize(1, 1) end

    if opts and opts.overlay then


        ApplyOverlayScrollBar(scrollFrame, sb)
        return
    end




    sb:SetWidth(UI.Scroll.bar)
end
UI.StyleScrollBar = StyleScrollBar
















function UI.PinScrollBar(scrollFrame, region, topY, bottomY, pad)
    local sb = scrollFrame and scrollFrame.ScrollBar
    if not (sb and region and sb.ClearAllPoints) then return end
    pad = pad or UI.Scroll.pad
    sb:ClearAllPoints()
    sb:SetPoint("TOPRIGHT", region, "TOPRIGHT", -pad, topY or 0)
    sb:SetPoint("BOTTOMRIGHT", region, "BOTTOMRIGHT", -pad, bottomY or 0)
end







P.LayoutPixelBorder = LayoutPixelBorder
P.pixelBordered = pixelBordered
