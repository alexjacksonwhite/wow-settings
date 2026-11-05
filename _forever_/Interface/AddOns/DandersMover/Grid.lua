local addonName, NS = ...


if not NS.Lib then return end







local G = {}
NS.Grid = G

local CreateFrame, UIParent = CreateFrame, UIParent






local C_GRID = NS.UI.Colors.accent
local A_LINE, A_CENTER, A_PREVIEW = 0.10, 0.30, 0.9
local W_PREVIEW = 2
local A_LOCK = 0.8









local THICK_MIN, THICK_MAX = 1, 5

function G:Thickness()
    local n = NS.db and NS.db.gridThickness
    if type(n) ~= "number" then return THICK_MIN end
    n = math.floor(n + 0.5)
    if n < THICK_MIN then return THICK_MIN elseif n > THICK_MAX then return THICK_MAX end
    return n
end



local function pixelsPerUnit(frame)
    local phys = GetPhysicalScreenSize
    if not phys then return nil end
    local eff = frame and frame.GetEffectiveScale and frame:GetEffectiveScale()
    local _, physH = phys()
    if type(eff) ~= "number" or eff <= 0 or type(physH) ~= "number" or physH <= 0 then return nil end
    return eff * physH / 768
end

local function buildLines(grid)
    local pool, used = grid.lines, 0
    local function acquire()
        used = used + 1
        local line = pool[used]
        if not line then line = grid:CreateTexture(nil, "BACKGROUND"); pool[used] = line end
        return line
    end
    local size = NS.db.gridSize or 20
    local w, h = UIParent:GetWidth(), UIParent:GetHeight()
    local ppu = pixelsPerUnit(grid)



    local function width(px) return ppu and px / ppu or px end
    local function start(v, px)
        if not ppu then return v - px / 2 end
        return (math.floor(v * ppu + 0.5) - math.floor(px / 2)) / ppu
    end
    local function vline(x, alpha, px)
        local l = acquire()
        l:SetColorTexture(C_GRID.r, C_GRID.g, C_GRID.b, alpha); l:SetSize(width(px), h)
        l:ClearAllPoints(); l:SetPoint("LEFT", grid, "CENTER", start(x, px), 0); l:Show()
        return l
    end
    local function hline(y, alpha, px)
        local l = acquire()
        l:SetColorTexture(C_GRID.r, C_GRID.g, C_GRID.b, alpha); l:SetSize(w, width(px))
        l:ClearAllPoints(); l:SetPoint("BOTTOM", grid, "CENTER", 0, start(y, px)); l:Show()
        return l
    end
    local W_LINE = G:Thickness()
    local W_CENTER = W_LINE + 1


    grid.centerV = vline(0, A_CENTER, W_CENTER)
    grid.centerH = hline(0, A_CENTER, W_CENTER)
    local x = size
    while x <= w / 2 do vline(x, A_LINE, W_LINE); vline(-x, A_LINE, W_LINE); x = x + size end
    local y = size
    while y <= h / 2 do hline(y, A_LINE, W_LINE); hline(-y, A_LINE, W_LINE); y = y + size end
    for i = used + 1, #pool do pool[i]:Hide() end
end










local DIM_LEVEL, GRID_LEVEL = 1, 2
local DIM_FALLBACK = 0.4

local function dimAlpha()
    local a = NS.db and NS.db.dimAlpha
    if type(a) ~= "number" then a = DIM_FALLBACK end
    if a < 0 then a = 0 elseif a > 1 then a = 1 end
    return a
end

local function ensureDim()
    if G.dim then return G.dim end
    local d = CreateFrame("Frame", "DandersMoverDim", UIParent)
    d:SetAllPoints(UIParent)
    d:SetFrameStrata("BACKGROUND")
    d:SetFrameLevel(DIM_LEVEL)
    d:EnableMouse(false)
    d.tex = d:CreateTexture(nil, "BACKGROUND")
    d.tex:SetAllPoints(d)
    d:Hide()
    G.dim = d
    return d
end

local function ensure()
    if G.frame then return G.frame end
    local grid = CreateFrame("Frame", "DandersMoverGrid", UIParent)
    grid:SetAllPoints(UIParent)
    grid:SetFrameStrata("BACKGROUND")
    grid:SetFrameLevel(GRID_LEVEL)
    grid:EnableMouse(false)
    grid:Hide()
    grid.lines = {}
    grid.previewV = grid:CreateTexture(nil, "OVERLAY")
    grid.previewV:SetColorTexture(C_GRID.r, C_GRID.g, C_GRID.b, A_PREVIEW)
    grid.previewV:SetSize(W_PREVIEW, UIParent:GetHeight()); grid.previewV:Hide()
    grid.previewH = grid:CreateTexture(nil, "OVERLAY")
    grid.previewH:SetColorTexture(C_GRID.r, C_GRID.g, C_GRID.b, A_PREVIEW)
    grid.previewH:SetSize(UIParent:GetWidth(), W_PREVIEW); grid.previewH:Hide()
    grid:SetScript("OnShow", function(self) buildLines(self) end)
    G.frame = grid
    return grid
end

function G:Hide()
    if self.frame then self.frame:Hide() end
    if self.dim then self.dim:Hide() end
end


function G:Refresh()
    local f = ensure()
    local live = NS.Session and NS.Session:IsActive() and not NS.Session:IsSuspended()
    if NS.db.showGrid and live then
        f:Show(); buildLines(f)
    else
        f:Hide()
    end
    if NS.db.dimBackground and live then
        local d = ensureDim()
        d.tex:SetColorTexture(0, 0, 0, dimAlpha())
        d:Show()
    elseif self.dim then
        self.dim:Hide()
    end
end









function G:ShowPreview(lineX, lineY)
    if not NS.db.showSnapPreview then return end
    local f = ensure()
    if not f:IsShown() then f:Show(); if not NS.db.showGrid then for _, l in ipairs(f.lines) do l:Hide() end end end
    if lineX then
        f.previewV:ClearAllPoints(); f.previewV:SetPoint("CENTER", f, "CENTER", lineX, 0); f.previewV:Show()
    else
        f.previewV:Hide()
    end
    if lineY then
        f.previewH:ClearAllPoints(); f.previewH:SetPoint("CENTER", f, "CENTER", 0, lineY); f.previewH:Show()
    else
        f.previewH:Hide()
    end
end

function G:HidePreview()
    if not self.frame then return end
    self.frame.previewV:Hide(); self.frame.previewH:Hide()
    if not NS.db.showGrid then self.frame:Hide() end
end








function G:SetAxisLock(lockH, lockV)
    local f = self.frame
    if not f or not f.centerH then return end
    f.centerH:SetColorTexture(C_GRID.r, C_GRID.g, C_GRID.b, lockH and A_LOCK or A_CENTER)
    f.centerV:SetColorTexture(C_GRID.r, C_GRID.g, C_GRID.b, lockV and A_LOCK or A_CENTER)
end








local A_MEASURE = 0.8

local function ensureMeasure(f)
    if f.measureH then return end
    f.measureH = f:CreateTexture(nil, "OVERLAY")
    f.measureH:SetColorTexture(C_GRID.r, C_GRID.g, C_GRID.b, A_MEASURE)
    f.measureH:SetHeight(1)
    f.measureV = f:CreateTexture(nil, "OVERLAY")
    f.measureV:SetColorTexture(C_GRID.r, C_GRID.g, C_GRID.b, A_MEASURE)
    f.measureV:SetWidth(1)
    f.measureHText = NS.UI:CreateLabel(f, { size = 10, color = C_GRID })
    f.measureVText = NS.UI:CreateLabel(f, { size = 10, color = C_GRID })
end



local function measureAxis(line, label, horizontal, a, b, cross)
    local len = b - a
    if len <= 1 then line:Hide(); label:Hide(); return end
    line:ClearAllPoints()
    label:ClearAllPoints()
    if horizontal then
        line:SetPoint("LEFT", line:GetParent(), "CENTER", a, cross)
        line:SetWidth(len)
        label:SetPoint("BOTTOM", line:GetParent(), "CENTER", (a + b) / 2, cross + 3)
    else
        line:SetPoint("BOTTOM", line:GetParent(), "CENTER", cross, a)
        line:SetHeight(len)
        label:SetPoint("LEFT", line:GetParent(), "CENTER", cross + 4, (a + b) / 2)
    end
    label:SetText(string.format("%d px", len + 0.5))
    line:Show(); label:Show()
end


function G:ShowMeasure(cx, cy, w, h)
    if not NS.db.showMeasures then return end
    local f = ensure()
    ensureMeasure(f)
    if not f:IsShown() then f:Show(); if not NS.db.showGrid then for _, l in ipairs(f.lines) do l:Hide() end end end
    local halfW, halfH = UIParent:GetWidth() / 2, UIParent:GetHeight() / 2

    if cx < 0 then measureAxis(f.measureH, f.measureHText, true, -halfW, cx - w / 2, cy)
    else           measureAxis(f.measureH, f.measureHText, true, cx + w / 2, halfW, cy) end
    if cy < 0 then measureAxis(f.measureV, f.measureVText, false, -halfH, cy - h / 2, cx)
    else           measureAxis(f.measureV, f.measureVText, false, cy + h / 2, halfH, cx) end
end

function G:HideMeasure()
    local f = self.frame
    if not f or not f.measureH then return end
    f.measureH:Hide(); f.measureV:Hide()
    f.measureHText:Hide(); f.measureVText:Hide()

    if not NS.db.showGrid and not f.previewV:IsShown() and not f.previewH:IsShown() then f:Hide() end
end
