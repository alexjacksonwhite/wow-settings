local addonName, NS = ...
local UI = NS.__DandersUI
if not UI then return end





































































local rawget, type, ipairs = rawget, type, ipairs
local setmetatable, format = setmetatable, string.format
local abs, floor = math.abs, math.floor



local ROUND_PATH = (UI.MEDIA or "") .. "Round\\"





local RADII  = { 4, 6, 8 }
local WIDTHS = { 1, 2 }

local DEFAULT_RADIUS = 6
local DEFAULT_WIDTH  = 1



local SHAPE_TAG = { all = "", top = "top_" }



UI.Round = {
    radii  = RADII,
    widths = WIDTHS,
    shapes = { "all", "top" },
    defaultRadius = DEFAULT_RADIUS,
    defaultWidth  = DEFAULT_WIDTH,
}






local SLICE_STRETCHED = (Enum and Enum.UITextureSliceMode and Enum.UITextureSliceMode.Stretched) or 0











local function normCorners(c, existing)



    local t = existing or {}
    if type(c) ~= "table" then
        if existing then return existing end
        t.tl, t.tr, t.bl, t.br = true, true, true, true
        return t
    end
    t.tl = c.tl and true or false
    t.tr = c.tr and true or false
    t.bl = c.bl and true or false
    t.br = c.br and true or false
    return t
end


local function shapeOf(c)
    if c.tl and c.tr and c.bl and c.br then return "all" end
    if c.tl and c.tr and not c.bl and not c.br then return "top" end
    return nil
end






local function resolveShape(c)
    local shape = shapeOf(c)
    if shape then return shape end
    UI:Error(format(
        "DandersUI: CreateRoundedSurface has no art for corners tl=%s tr=%s bl=%s br=%s"
        .. " -- v1 bakes ALL FOUR round, or tl+tr only (a title strip)."
        .. " Add the combination to Tools/generate_rounded.py's SHAPES and to"
        .. " Round.lua's SHAPE_TAG, or ask for one of the two. Falling back to all four.",
        tostring(c.tl), tostring(c.tr), tostring(c.bl), tostring(c.br)))
    c.tl, c.tr, c.bl, c.br = true, true, true, true
    return "all"
end






local function unpackColor(c, fallback)
    if type(c) ~= "table" then
        if not fallback then return 1, 1, 1, 1 end
        return fallback.r or fallback[1] or 1, fallback.g or fallback[2] or 1,
               fallback.b or fallback[3] or 1, fallback.a or fallback[4] or 1
    end
    local r = c.r or c[1]
    local g = c.g or c[2]
    local b = c.b or c[3]
    local a = c.a or c[4]
    if fallback then
        r = r or fallback.r or fallback[1]
        g = g or fallback.g or fallback[2]
        b = b or fallback.b or fallback[3]
        a = a or fallback.a or fallback[4]
    end
    return r or 1, g or 1, b or 1, a or 1
end



local function nearest(list, v)
    if type(v) ~= "number" then return list[1] end
    local best, bestD = list[1], abs(v - list[1])
    for i = 2, #list do
        local d = abs(v - list[i])
        if d < bestD then best, bestD = list[i], d end
    end
    return best
end
























local FILL_SUBLEVEL   = -4




local BORDER_OFFSET   = 2

local function newTexture(frame, sublevel)
    local t = frame:CreateTexture(nil, "BACKGROUND", nil, sublevel)
    if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(false) end
    if t.SetTexelSnappingBias then t:SetTexelSnappingBias(0) end
    return t
end




local warnedNoSlice = false

local function canSlice(t)
    return type(t.SetTextureSliceMargins) == "function"
       and type(t.SetTextureSliceMode) == "function"
end





local function layout(s)







    local f = s.anchorTo or s.frame
    s.fill:ClearAllPoints()
    s.fill:SetAllPoints(f)
    s.ring:ClearAllPoints()
    s.ring:SetAllPoints(f)
end








local function updateShown(s)
    local drawn = not s.hidden
    s.fill:SetShown((drawn and s.hasFill) and true or false)
    s.ring:SetShown((drawn and s.hasBorder and s.sliced) and true or false)
end







local function retexture(s)
    local tag = SHAPE_TAG[s.shape]
    s.fillFile = ROUND_PATH .. "rect_" .. tag .. "r" .. s.radius
    s.ringFile = ROUND_PATH .. "ring_" .. tag .. "r" .. s.radius .. "_w" .. s.borderWidth
    if not s.sliced then return end
    local r = s.radius
    s.fill:SetTexture(s.fillFile)
    s.fill:SetTextureSliceMargins(r, r, r, r)
    s.fill:SetTextureSliceMode(SLICE_STRETCHED)
    s.ring:SetTexture(s.ringFile)
    s.ring:SetTextureSliceMargins(r, r, r, r)
    s.ring:SetTextureSliceMode(SLICE_STRETCHED)
end






local function paintFill(s)
    local r, g, b, a = s.fillR, s.fillG, s.fillB, s.fillA
    if s.sliced then
        s.fill:SetVertexColor(r, g, b, a)
    else
        s.fill:SetColorTexture(r, g, b, a)
    end
end

local function paintBorder(s)
    s.ring:SetVertexColor(s.borderR, s.borderG, s.borderB, s.borderA)
end



local Surface = {}
local surfaceMeta = { __index = Surface }




function Surface:SetFillColor(r, g, b, a)
    if type(r) == "table" then r, g, b, a = unpackColor(r) end
    self.fillR, self.fillG, self.fillB, self.fillA = r or 1, g or 1, b or 1, a or 1
    paintFill(self)
    return self
end

function Surface:SetBorderColor(r, g, b, a)
    if type(r) == "table" then r, g, b, a = unpackColor(r) end
    self.borderR, self.borderG, self.borderB, self.borderA = r or 1, g or 1, b or 1, a or 1
    paintBorder(self)
    return self
end

function Surface:GetFillColor() return self.fillR, self.fillG, self.fillB, self.fillA end
function Surface:GetBorderColor() return self.borderR, self.borderG, self.borderB, self.borderA end




function Surface:SetRadius(radius, borderWidth)
    local r = nearest(RADII, radius or self.radius)
    local w = nearest(WIDTHS, borderWidth or self.borderWidth)
    if r == self.radius and w == self.borderWidth then return self end
    self.radius, self.borderWidth = r, w
    retexture(self)
    return self
end

function Surface:GetRadius() return self.radius, self.borderWidth end




function Surface:GetCorners()
    local c = self.corners
    return { tl = c.tl, tr = c.tr, bl = c.bl, br = c.br }
end




function Surface:GetShape() return self.shape end




function Surface:SetCorners(corners)
    normCorners(corners, self.corners)
    self.shape = resolveShape(self.corners)
    retexture(self)
    return self
end







function Surface:Hide()
    self.hidden = true
    updateShown(self)
    return self
end

function Surface:Show()
    self.hidden = false
    updateShown(self)
    return self
end

function Surface:IsShown() return not self.hidden end




function Surface:SetBorderShown(shown)
    self.hasBorder = shown and true or false
    updateShown(self)
    return self
end











function Surface:SetFillShown(shown)
    self.hasFill = shown and true or false
    updateShown(self)
    return self
end

































function UI:CreateRoundedSurface(frame, opts)
    if type(frame) ~= "table" or type(frame.CreateTexture) ~= "function" then
        UI:Error("DandersUI: CreateRoundedSurface needs a frame")
        return nil
    end
    opts = opts or {}
    local fillSub = opts.sublevel or FILL_SUBLEVEL
    local edgeSub = fillSub + BORDER_OFFSET




    local store = rawget(frame, "_dfRoundSurfaces")
    if not store then
        store = {}
        frame._dfRoundSurfaces = store
    end

    local s = store[fillSub]
    if not s then
        s = setmetatable({ frame = frame, sublevel = fillSub }, surfaceMeta)
        s.fill = newTexture(frame, fillSub)
        s.ring = newTexture(frame, edgeSub)



        s.textures = { s.fill, s.ring }
        s.borderTextures = { s.ring }
        s.sliced = canSlice(s.fill)
        if not s.sliced and not warnedNoSlice then
            warnedNoSlice = true
            UI:Error("DandersUI: this client has no SetTextureSliceMargins --"
                     .. " rounded surfaces fall back to plain square fills with no border.")
        end
        store[fillSub] = s
    end

    s.radius      = nearest(RADII, opts.radius or s.radius or DEFAULT_RADIUS)
    s.borderWidth = nearest(WIDTHS, opts.borderWidth or s.borderWidth or DEFAULT_WIDTH)
    s.corners     = normCorners(opts.corners, s.corners)
    s.shape       = resolveShape(s.corners)
    s.anchorTo    = opts.anchorTo or s.anchorTo

    local Colors = UI.Colors or {}
    local hasFill = opts.fill ~= false
    local fr, fg, fb, fa = unpackColor(hasFill and opts.fill or nil, Colors.element)
    s.fillR, s.fillG, s.fillB, s.fillA = fr, fg, fb, fa

    local hasBorder = opts.border ~= false
    local br, bg, bb, ba = unpackColor(hasBorder and opts.border or nil, Colors.border)
    s.borderR, s.borderG, s.borderB, s.borderA = br, bg, bb, ba

    layout(s)
    retexture(s)
    paintFill(s)
    paintBorder(s)
    s.hidden, s.hasFill, s.hasBorder = false, hasFill, hasBorder
    updateShown(s)
    return s
end




function UI:GetRoundedSurface(frame, sublevel)
    local store = type(frame) == "table" and rawget(frame, "_dfRoundSurfaces")
    return store and store[sublevel or FILL_SUBLEVEL] or nil
end





















function UI:ApplyRoundedChrome(frame, opts)
    if type(frame) ~= "table" then return nil end
    if type(frame.SetBackdrop) == "function" then frame:SetBackdrop(nil) end
    UI:HidePixelBorder(frame)
    return UI:CreateRoundedSurface(frame, opts)
end





function UI:RemoveRoundedChrome(frame, sublevel)
    local s = UI:GetRoundedSurface(frame, sublevel)
    if s then s:Hide() end
    return frame
end






















UI.RoundStripSublevel = -3



function UI:ApplyRoundedStrip(frame, bar, radius, fill)
    if type(frame) ~= "table" or type(bar) ~= "table" then return nil end
    return UI:CreateRoundedSurface(frame, {
        radius   = radius,
        corners  = { tl = true, tr = true },
        border   = false,
        fill     = fill,
        sublevel = UI.RoundStripSublevel,
        anchorTo = bar,
    })
end

function UI:RemoveRoundedStrip(frame)
    local s = UI:GetRoundedSurface(frame, UI.RoundStripSublevel)
    if s then s:Hide() end
    return frame
end















function UI.SurfaceEdgeInset(radius)
    if type(radius) ~= "number" then return 0 end
    return floor(radius / 2 + 0.5)
end








function UI:InsetTitleButton(btn, radius)
    if type(btn) ~= "table" or type(btn.GetPoint) ~= "function" then return btn end
    local point, rel, relPoint, x, y = btn:GetPoint(1)





    if not point or type(rel) ~= "table" then return btn end
    if rawget(btn, "_dfSquareX") == nil then btn._dfSquareX = x or 0 end
    btn:ClearAllPoints()


    btn:SetPoint(point, rel, relPoint, btn._dfSquareX - UI.SurfaceEdgeInset(radius), y or 0)
    return btn
end
