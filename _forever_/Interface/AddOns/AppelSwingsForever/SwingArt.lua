local _, addon_data = ...
local swing = addon_data.swing

-- Bar frames and their art: pips, borders, fills, backgrounds.

-- Turn off pixel snapping so fills and pips glide smoothly instead of
-- stepping a pixel or two at a time.
local function Unsnap(tex)
    if tex and tex.SetSnapToPixelGrid then
        pcall(tex.SetSnapToPixelGrid, tex, false)
        if tex.SetTexelSnappingBias then pcall(tex.SetTexelSnappingBias, tex, 0) end
    end
    return tex
end
swing.Unsnap = Unsnap

-- A lot of bar art has a transparent or light column at each end (atlas
-- padding) that shows up as a see-through line. Trim a little off both ends.
-- Only call this on fresh texcoords, or the cut adds up.
local END_CUT = 0.01
local function CutEnds(tex)
    -- Sliced art needs its ends; that's the point of slicing.
    if tex.sliced then return end
    local ulx, uly, _, lly, urx = tex:GetTexCoord()
    local d = (urx - ulx) * END_CUT
    tex:SetTexCoord(ulx + d, urx - d, uly, lly)
end

-- Blizzard art that should be drawn as nine slices (left, top, right,
-- bottom margins in the art's own pixels), so the dark ends keep their
-- thickness on any bar size. Taken from Blizzard's own bars.
local ATLAS_SLICES = {
    ["UI-HUD-CoolDownManager-Bar-BG"] = { 242, 14, 20, 22 },
    ["UI-HUD-CoolDownManager-Bar"]    = { 8, 10, 8, 8 },
}

-- Slices the texture for a listed atlas, or undoes earlier slicing (nil
-- atlas means it's getting a plain file or colour).
local function SliceAtlas(tex, atlas)
    local m = atlas and ATLAS_SLICES[atlas]
    if m then
        local ok = pcall(tex.SetTextureSliceMargins, tex, m[1], m[2], m[3], m[4])
        if ok and Enum and Enum.UITextureSliceMode then
            pcall(tex.SetTextureSliceMode, tex, Enum.UITextureSliceMode.Stretched)
        end
        tex.sliced = ok or nil
    elseif tex.sliced then
        if tex.ClearTextureSlice then
            pcall(tex.ClearTextureSlice, tex)
        else
            pcall(tex.SetTextureSliceMargins, tex, 0, 0, 0, 0)
        end
        tex.sliced = nil
    end
end

-- Gap between the bar track and its label.
local TEXT_PAD = 4

local BAR_W, BAR_H = 240, 18
-- Same as DEFAULT_POS in SettingsFrames.lua.
local DEFAULT_Y = { mob = -140, ranged = -210, mh = -232, oh = -254, power = -305, health = -327 }

swing.bars = {}

-- Left-drag to move. If a frame gets hidden mid-drag it would stay stuck to
-- the cursor, so OnHide finishes the drag (Config wraps OnDragStop to save
-- the position).
-- Whether frames are locked ("Lock frames"). Read from the saved table
-- directly, so asking never creates settings.
local function Locked()
    local db = AppelSwingsForeverDB
    return type(db) == "table" and db.locked == true
end

-- One rule for every frame's mouse: it takes clicks only while it can be
-- seen and frames are not locked. A locked or invisible frame lets clicks
-- through to the world (targeting the mob behind it).
function swing.SetClickable(f, visible)
    f:EnableMouse((visible and not Locked()) and true or false)
end

function swing.MakeDraggable(f)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self)
        -- Locked: no drag. Flagged, so the drop that follows saves nothing
        -- (HookDragSaving). Edit mode moves frames itself and is unaffected.
        if Locked() then
            self.asfDragBlocked = true
            return
        end
        self.asfDragging = true
        self:StartMoving()
    end)
    f:SetScript("OnDragStop", function(self)
        self.asfDragging = false
        self:StopMovingOrSizing()
    end)
    f:HookScript("OnHide", function(self)
        if not self.asfDragging then return end
        local stop = self:GetScript("OnDragStop")
        if stop then stop(self) end
    end)
end

-- Timer text with fixed-width digits so the number doesn't jiggle as it
-- counts down. Each digit gets a slot as wide as the font's typical digit
-- and is centred in it; the decimal point keeps its own width. Game fonts
-- draw most digits about the same width except "1", so spacing stays tight.
-- It's a Frame with SetText / SetTextColor / SetFontSpec / Measure standing
-- in for a font string's.
function swing.NewTimerText(parent)
    local o = CreateFrame("Frame", nil, parent)
    o:SetSize(1, 1)
    local chars, color, spec = {}, { 1, 1, 1, 1 }, { STANDARD_TEXT_FONT, 11, "" }
    local digitW, dotW = 6, 3
    -- false while the widths are only guesses (font not loaded yet).
    local measured = false
    local laid
    local probe = o:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    probe:Hide()

    local function Width(fs)
        return (fs.GetUnboundedStringWidth or fs.GetStringWidth)(fs) or 0
    end

    local function Char(i)
        local c = chars[i]
        if not c then
            c = o:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            c:SetWordWrap(false)
            swing.SetFontSafe(c, spec[1], spec[2], spec[3], spec[4])
            c:SetTextColor(color[1], color[2], color[3], color[4] or 1)
            chars[i] = c
        end
        return c
    end

    function o:SetFontSpec(path, size, flags, shadow)
        spec[1], spec[2], spec[3], spec[4] = path, size, flags, shadow
        swing.SetFontSafe(probe, path, size, flags, shadow)
        -- Measure "dd" minus "d" so outline padding isn't counted per character.
        local function W(t)
            probe:SetText(t)
            return Width(probe)
        end
        local ws = {}
        for d = 0, 9 do
            ws[#ws + 1] = W(d .. d) - W(tostring(d))
        end
        table.sort(ws)
        local dw = W("0.0") - W("00")
        -- An unloaded font measures 0: guess for now and measure again later.
        local median = (ws[5] + ws[6]) / 2
        measured = median > 0 and dw > 0
        digitW = median > 0 and median or size * 0.5
        dotW = dw > 0 and dw or size * 0.25
        for _, c in ipairs(chars) do swing.SetFontSafe(c, path, size, flags, shadow) end
        laid = nil
    end

    function o:SetTextColor(r, g, b, a)
        color[1], color[2], color[3], color[4] = r, g, b, a
        for _, c in ipairs(chars) do c:SetTextColor(r, g, b, a or 1) end
    end

    -- Width a string will take up, for sizing the box.
    function o:Measure(text)
        local w = 0
        for i = 1, #text do w = w + (text:sub(i, i) == "." and dotW or digitW) end
        return w
    end

    function o:SetText(text)
        text = text or ""
        if not measured and text ~= "" then o:SetFontSpec(spec[1], spec[2], spec[3], spec[4]) end
        local n = #text
        -- Only re-anchor when the shape changes ("0.0" vs "00.0").
        local shape = text:gsub("%d", "0")
        local relayout = shape ~= laid
        laid = shape
        local x = 0
        for i = n, 1, -1 do
            local ch = text:sub(i, i)
            local c = Char(n - i + 1)
            local w = ch == "." and dotW or digitW
            if relayout then
                c:ClearAllPoints()
                c:SetPoint("CENTER", o, "RIGHT", -(x + w / 2), 0)
            end
            c:SetText(ch)
            c:Show()
            x = x + w
        end
        for i = n + 1, #chars do chars[i]:Hide() end
    end

    return o
end

local function CreateBar(slot, label)
    local f = CreateFrame("Frame", "AppelSwingsForever" .. slot .. "Bar", UIParent)
    f:SetSize(BAR_W, BAR_H)
    f:SetPoint("CENTER", UIParent, "CENTER", 0, DEFAULT_Y[slot])
    swing.MakeDraggable(f)
    -- The per-frame update caches the track width, so drop it on resize.
    f:SetScript("OnSizeChanged", function(self) self.asfTrackW = nil end)

    f.bg = f:CreateTexture(nil, "BACKGROUND")
    f.bg:SetAllPoints()
    f.bg:SetColorTexture(0, 0, 0, 0.6)

    f.fill = f:CreateTexture(nil, "ARTWORK")
    f.fill:SetPoint("TOPLEFT")
    f.fill:SetPoint("BOTTOMLEFT")
    f.fill:SetWidth(1)
    f.fill:SetColorTexture(0.20, 0.85, 0.30, 1)
    Unsnap(f.fill)

    f.text = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    f.text:SetPoint("LEFT", 4, 0)
    f.text:SetText(label)
    f.timer = swing.NewTimerText(f)
    f.timer:SetPoint("RIGHT", -4, 0)
    f.timer:Hide()

    -- Frames show by default; without this, empty boxes flash on load.
    f:Hide()

    swing.bars[slot] = f
    return f
end

CreateBar("mh", "Main hand")
CreateBar("oh", "Off hand")
CreateBar("ranged", "Ranged")
CreateBar("mob", "Enemy swing")
CreateBar("power", "Power")
CreateBar("health", "Health")

-- Blizzard's retail castbar art (CastingBarFrame.xml):
--   background ui-castingbar-background        TOPLEFT -1,1  BOTTOMRIGHT 1,-1
--   border     ui-castingbar-frame             TOPLEFT -2,2  BOTTOMRIGHT 2,-2
--   spark      ui-castingbar-pip               8x20
-- Their bar is 185x16; the offsets are a fixed 1-2px.
local CB_ATLAS_BG     = "ui-castingbar-background"
local CB_ATLAS_BORDER = "ui-castingbar-frame"
local CB_ATLAS_SPARK  = "ui-castingbar-pip"
local CB_REF_H = 16

-- Forever replaces some retail atlases with its own art, but still ships the
-- retail texture sheets. For those names we draw from the retail sheet
-- directly (file + texcoords) so all the cropping code treats it like an
-- atlas. Plain, unsliced art only.
-- swing.RetailSheet(name) returns { file, l, r, t, b, w, h }, or nil.
do
    local CB  = { 4505182, "Interface\\CastingBar\\UICastingBar", 512, 256 }
    local CB2 = { 4505194, "Interface\\CastingBar\\UICastingBar2x", 1024, 512 }
    -- 1x sheet with left, right, top, bottom; then the 2x sheet and its box.
    local ROWS = {
        ["ui-castingbar-background"] = { CB, 57, 266, 85, 96, CB2, 1, 423, 188, 214 },
        ["ui-castingbar-frame"]      = { CB, 1, 215, 31, 47, CB2, 422, 848, 1, 31 },
    }
    local resolved = {}
    local function Present(s)
        if s[5] == nil then
            s[5] = GetFileIDFromPath ~= nil and GetFileIDFromPath(s[2]) == s[1]
        end
        return s[5]
    end
    local function Box(s, l, r, t, b, w, h)
        return { file = s[1], l = l / s[3], r = r / s[3], t = t / s[4], b = b / s[4], w = w, h = h }
    end
    -- Whether the client is using the 2x retail art.
    local function HiRes()
        local i = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("UI-HUD-ActionBar-IconFrame-Down")
        return i and i.file == 4615764
    end
    function swing.RetailSheet(name)
        if type(name) ~= "string" then return nil end
        local key = name:lower()
        local e = resolved[key]
        if e == nil then
            e = false
            local row = ROWS[key]
            if row then
                local s1, s2 = row[1], row[6]
                local native = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(name)
                local nf = native and native.file
                -- Still pointing at the retail art: just use SetAtlas.
                if nf ~= s1[1] and nf ~= s2[1] then
                    local w, h = row[3] - row[2], row[5] - row[4]
                    local x1 = Present(s1) and Box(s1, row[2], row[3], row[4], row[5], w, h)
                    local x2 = Present(s2) and Box(s2, row[7], row[8], row[9], row[10], w, h)
                    if x1 or x2 then e = { x1, x2 } end
                end
            end
            resolved[key] = e
        end
        if not e then return nil end
        if HiRes() then return e[2] or e[1] end
        return e[1] or e[2]
    end
end

-- Clients handle a missing atlas differently (some throw, some return false
-- and leave the texture blank, TBC returns nothing), so treat all of those as
-- failure. All atlas art goes through here.
local function SafeAtlas(tex, atlas, useAtlasSize)
    local sheet = swing.RetailSheet(atlas)
    if sheet then
        if not pcall(tex.SetTexture, tex, sheet.file) then return false end
        tex:SetTexCoord(sheet.l, sheet.r, sheet.t, sheet.b)
        if useAtlasSize then tex:SetSize(sheet.w, sheet.h) end
        return true
    end
    if C_Texture and C_Texture.GetAtlasInfo and not C_Texture.GetAtlasInfo(atlas) then return false end
    local ok, res = pcall(tex.SetAtlas, tex, atlas, useAtlasSize)
    return ok and res ~= false
end
swing.SafeAtlas = SafeAtlas

-- The pip on the fill's moving edge uses Blizzard's castbar pip. Its top and
-- bottom fade out (Blizzard lets them hang over the frame), so those are cut
-- off and the bright part runs the bar's full height.
local PIP_FADE_CUT = 0.15
-- Fixed width in UI units. Tying it to bar height made it a sliver on thin bars.
local PIP_W = 6
-- Slightly darker than the art; full brightness was a bit much. Darkened
-- rather than made see-through so it stays solid gold.
local PIP_SHADE = 0.85
-- Pixels trimmed off the top and bottom; the outermost rows showed as a
-- faint line tinted by the fill.
local PIP_CLIP_PX = 1

local Pip = {}
Pip.__index = Pip

-- Pips go on their own frame just above the bar so they pass over the Auto
-- Shot line and move line instead of blinking through them.
function Pip.Host(f)
    if not f.asfPipHost then
        f.asfPipHost = CreateFrame("Frame", nil, f)
        f.asfPipHost:SetAllPoints(f)
    end
    -- Above the bars stacked next to this one: the big spark hangs over
    -- them, and the bar below hid its lower half, so it looked off centre.
    local lvl = f:GetFrameLevel() + 10
    if f.asfPipHost:GetFrameLevel() ~= lvl then f.asfPipHost:SetFrameLevel(lvl) end
    return f.asfPipHost
end

local function NewPip(f)
    local t = Unsnap(Pip.Host(f):CreateTexture(nil, "OVERLAY", nil, 5))
    SafeAtlas(t, CB_ATLAS_SPARK)
    -- Where the art sits in its atlas; all cropping happens inside that.
    local ulx, uly, _, lly, urx = t:GetTexCoord()
    t:SetVertexColor(PIP_SHADE, PIP_SHADE, PIP_SHADE, 1)
    t:Hide()
    -- A backing in the fill colour. The pip sits half on the fill and half on
    -- the empty track, and without this the half over the track looked darker.
    local b = Unsnap(Pip.Host(f):CreateTexture(nil, "OVERLAY", nil, 4))
    SafeAtlas(b, CB_ATLAS_SPARK)
    b:Hide()
    return setmetatable({ t = t, b = b, layers = { b, t }, w = 1, px = 1, on = false,
        crop = { ulx, urx, uly, lly } }, Pip)
end

-- The fill's colour, for the backing.
function Pip:SetTint(c)
    self.b:SetVertexColor(c[1], c[2], c[3], 1)
end

-- A picked pip colour desaturates and tints the art so its shading stays.
-- nil is Blizzard's gold, toned down.
function Pip:SetColor(c)
    local t = self.t
    t:SetDesaturated(c and true or false)
    if c then
        t:SetVertexColor(c[1], c[2], c[3], 1)
    else
        t:SetVertexColor(PIP_SHADE, PIP_SHADE, PIP_SHADE, 1)
    end
end
-- Shown on the swatch when no colour is picked: roughly the gold as drawn.
swing.PIP_GOLD = { 0.85, 0.70, 0.28, 1 }

-- Fits the pip to f's height and the pixel grid, staying inside a border's
-- dark inner line. Has to run after the border is applied.
function Pip:Fit(f)
    local core = addon_data.core
    self.px = core.PixelSize()
    self.w = core.QuantizePx(PIP_W)
    -- Inside whichever is further in: the fill's own inset or the border's
    -- inner line.
    local edge = (f.innerEdges and f.innerEdges[1]:IsShown()) and self.px or 0
    self.inset, self.hinset = math.max(edge, f.track and f.track[2] or 0), edge
    -- Trim the clipped rows off both the height and the art, so what's left
    -- draws the same.
    local full = math.max(core.QuantizePx(f:GetHeight() - 2 * self.inset), self.px)
    local clip = math.min(PIP_CLIP_PX * self.px, (full - self.px) / 2)
    self.vcut = PIP_FADE_CUT + (1 - 2 * PIP_FADE_CUT) * clip / full
    for _, t in ipairs(self.layers) do t:SetHeight(full - 2 * clip) end
    self.atFill = nil
end

function Pip:SetShown(on)
    self.on = on and true or false
    if not self.on then
        for _, t in ipairs(self.layers) do t:Hide() end
        self.atFill = nil
    end
end

function Pip:Hide() self:SetShown(false) end

function Pip:SetAlpha(a)
    for _, t in ipairs(self.layers) do t:SetAlpha(a) end
end

-- Centres the pip on the fill's edge at point ("RIGHT", or "LEFT" for the
-- right band of two). x is how far past the fill's pixel edge it sits, so it
-- can glide while the fill steps. back/ahead is how much bar there is behind
-- and ahead of the edge; anything past the bar is cut off. Skips the work
-- if nothing changed.
function Pip:Place(fill, point, x, back, ahead)
    if not self.on then return end
    local half, inset = self.w / 2, self.hinset
    local vl, vr = math.max(-half, inset - back), math.min(half, ahead - inset)
    if self.atFill == fill and self.atX == x and self.atL == vl and self.atR == vr then return end
    self.atFill, self.atX, self.atL, self.atR = fill, x, vl, vr
    local show = vr - vl >= self.px / 2
    -- The visible slice across, and the art minus its faded ends down.
    local c = self.crop
    local uw, cut = c[2] - c[1], (c[4] - c[3]) * self.vcut
    local u0, u1 = c[1] + uw * (vl + half) / self.w, c[1] + uw * (vr + half) / self.w
    for _, t in ipairs(self.layers) do
        if show then
            t:SetTexCoord(u0, u1, c[3] + cut, c[4] - cut)
            t:SetWidth(vr - vl)
            t:SetPoint("LEFT", fill, point, x + vl, 0)
        end
        t:SetShown(show)
    end
end

-- "Pip style": the pip above (nil), or one of these. Lit and hot edges use
-- the fill's own colour brightened, so each bar's edge matches its fill:
--   glow     Beam: a warm-white line that fades to top and bottom
--   lit      Highbeam: a gold glow, like the old AppelSwings spark
--   hot      Hot edge: the fill brightening to a near-white tip, with a soft
--            dark line ahead
--   classic  the old castbar spark
-- A saved style that's no longer listed falls back to the pip.
local PipOf
do
-- Beam, Highbeam and Hot edge are small images (Images/Pip*.tga), one texel
-- per screen pixel, drawn 1:1 with filtering so they glide on their own.
-- n: texels used of the 32 across; at: the screen pixel of texel 0, where 0
-- is the first pixel ahead of the fill's edge.
-- c: colour when no pip colour is picked. tint: the colour is the lift (the
-- picked colour, or white) minus the fill's colour, so on a flat fill it
-- comes out as if laid on top. addA: strength of the default colour.
-- picked: a separate file blended on top once a colour is picked, so the
-- colour shows as picked on any fill (added, red on green came out yellow).
-- dark: black laid over by its alpha (Hot edge's line), so it fades with
-- the bar.
local IMG = "Interface\\AddOns\\AppelSwingsForever\\Images\\"
local IMG_W = 32
local IMG_SHAPES = {
    -- vfade: drawn as two halves, each fading from the middle row to the edge.
    glow = { c = { 0.75, 0.62, 0.38, 1 }, vfade = true,
        { file = "PipBeam", n = 7, at = -5 } },
    lit = { c = { 1, 0.82, 0.45, 1 }, addA = 0.55,
        { file = "PipHighbeam", n = 11, at = -3, picked = "PipHighbeamPicked" } },
    hot = { tint = true,
        { file = "PipHotEdge", n = 20, at = -19 },
        { file = "PipHotEdgeLine", n = 3, at = -1, dark = true } },
}

local GLOW_SHAPES = {
    -- The classic castbar spark scaled down to the bar's height (1/2.39 on
    -- every side). Pieces are { from, to, alpha } measured from the edge.
    classic = { c = { 1, 1, 1, 1 }, blend = "ADD", ui = true, hmul = 1, nocut = true,
        { -16 / 2.39, 16 / 2.39, 1, art = "Interface\\CastingBar\\UI-CastingBar-Spark" } },
    -- The same art the way ClassicCastbars draws it: full size, 32 wide and
    -- 2.39 times the bar's height, hanging over the bar.
    classicbig = { c = { 1, 1, 1, 1 }, blend = "ADD", ui = true, hmul = 2.39, nocut = true,
        { -16, 16, 1, art = "Interface\\CastingBar\\UI-CastingBar-Spark" } },
}

-- Whether piece t needs redoing: fresh, or its position or width changed.
local function Moved(t, fresh, l, w)
    if fresh or t.asfL ~= l or t.asfW ~= w then
        t.asfL, t.asfW = l, w
        return true
    end
    return false
end

-- Like Pip:Fit but the fill's full height, with no rows trimmed (that's only
-- for the pip's faded art).
local function FitHeight(p, f)
    local core = addon_data.core
    p.px = core.PixelSize()
    local edge = (f.innerEdges and f.innerEdges[1]:IsShown()) and p.px or 0
    p.inset, p.hinset = math.max(edge, f.track and f.track[2] or 0), edge
    p.atFill = nil
    return math.max(core.QuantizePx(f:GetHeight() - 2 * p.inset), p.px)
end

local Img = {}
Img.__index = Img

local function SetImg(t, file)
    -- A client that hasn't restarted since the file was added won't have it.
    t.asfArt = t:SetTexture(IMG .. file, "CLAMP", "CLAMP", "LINEAR") ~= false
end

local function NewImg(f, look)
    local shape = IMG_SHAPES[look]
    local layers = {}
    for _, s in ipairs(shape) do
        for h = 1, shape.vfade and 2 or 1 do
            local t = Unsnap(Pip.Host(f):CreateTexture(nil, "OVERLAY", nil, 5))
            SetImg(t, s.file)
            t:SetBlendMode(s.dark and "BLEND" or "ADD")
            t:Hide()
            t.asfS, t.asfHalf = s, shape.vfade and h or nil
            layers[#layers + 1] = t
        end
    end
    local p = setmetatable({ shape = shape, layers = layers, c = shape.c, h = 1, px = 1, on = false, fade = 1 }, Img)
    p:Paint()
    return p
end

function Img:SetTint() end
function Img:SetColor(c)
    self.picked, self.c, self.atFill = c, c or self.shape.c, nil
    for _, t in ipairs(self.layers) do
        local s = t.asfS
        if s.picked then
            SetImg(t, c and s.picked or s.file)
            t:SetBlendMode(c and "BLEND" or "ADD")
        end
    end
    self:Paint()
end
Img.SetShown, Img.Hide = Pip.SetShown, Pip.Hide

local WHITE = { 1, 1, 1 }

-- Sets colour and strength, only when the colour or fade changes. Added
-- light carries its strength in the colour with alpha 1 (the game draws an
-- added texture's alpha as full). Blended layers use alpha.
function Img:Paint()
    local shape, c, fade = self.shape, self.c, self.fade
    local r, g, b
    if shape.tint then
        local fc, to = self.tc, self.picked or WHITE
        if not fc then return end  -- painted on its first Place
        -- A lift darker than the fill adds nothing, since ADD can't darken.
        r, g, b = math.max(to[1] - fc[1], 0), math.max(to[2] - fc[2], 0), math.max(to[3] - fc[3], 0)
    else
        r, g, b = c[1], c[2], c[3]
    end
    local k = fade * (shape.addA or 1)
    for _, t in ipairs(self.layers) do
        local s = t.asfS
        if s.dark then
            t:SetAlpha(fade)
        elseif s.picked and self.picked then
            t:SetVertexColor(r, g, b, 1)
            t:SetAlpha(fade * (c[4] or 1))
        else
            t:SetVertexColor(r * k, g * k, b * k, 1)
            t:SetAlpha(1)
        end
    end
end

function Img:SetAlpha(a)
    if self.fade ~= a then
        self.fade = a
        self:Paint()
    end
end

function Img:Fit(f)
    local h = FitHeight(self, f)
    -- Split the two halves on a whole pixel, top gets the smaller part.
    local top = math.floor(h / self.px / 2) * self.px
    self.h = h
    for _, t in ipairs(self.layers) do
        local half = t.asfHalf
        t:SetHeight(half == 1 and math.max(top, self.px) or half == 2 and h - top or h)
    end
end

-- Like Pip:Place. With point "LEFT" the fill is to the right of the edge, so
-- the image is mirrored. Gliding only re-anchors it; the crop is only redone
-- when it actually gets cut.
function Img:Place(fill, point, x, back, ahead)
    if not self.on then return end
    -- Tint shapes use the fill's colour as actually drawn, which isn't always
    -- the Fill colour setting (Bouk's style paints its own).
    if self.shape.tint then
        local tc = self.tc or {}
        self.tc = tc
        local r, g, b = fill:GetVertexColor()
        r, g, b = r or 1, g or 1, b or 1
        if tc[1] ~= r or tc[2] ~= g or tc[3] ~= b then
            tc[1], tc[2], tc[3] = r, g, b
            self:Paint()
        end
    end
    local fresh = self.atFill ~= fill or self.atPoint ~= point
    if not fresh and self.atX == x and self.atB == back and self.atA == ahead then return end
    self.atFill, self.atPoint, self.atX, self.atB, self.atA = fill, point, x, back, ahead
    local px, mirror = self.px, point == "LEFT"
    local lo, hi = self.hinset - back, ahead - self.hinset
    for _, t in ipairs(self.layers) do
        local s, half = t.asfS, t.asfHalf
        -- On a fresh place, forget every piece's last crop, hidden ones too.
        if fresh then t.asfL = nil end
        local a, b = s.at * px, (s.at + s.n) * px
        if mirror then a, b = -b, -a end
        local l, r = math.max(a, lo), math.min(b, hi)
        local show = t.asfArt and r - l >= px / 2
        if show then
            if Moved(t, fresh, l, r - l) then
                local u = s.n / IMG_W / (b - a)
                local ul, ur
                if mirror then ul, ur = u * (b - l), u * (b - r) else ul, ur = u * (l - a), u * (r - a) end
                -- From the centre of the first row to the second's, so the
                -- filtering draws a straight fade.
                if half == 2 then t:SetTexCoord(ul, ur, 0.75, 0.25) else t:SetTexCoord(ul, ur, 0.25, 0.75) end
                t:SetWidth(r - l)
                t:ClearAllPoints()
            end
            if half == 1 then
                t:SetPoint("TOPLEFT", fill, point, x + l, self.h / 2)
            elseif half == 2 then
                t:SetPoint("BOTTOMLEFT", fill, point, x + l, -self.h / 2)
            else
                t:SetPoint("LEFT", fill, point, x + l, 0)
            end
        end
        if t:IsShown() ~= show then t:SetShown(show) end
    end
end

local Glow = {}
Glow.__index = Glow

local function NewGlow(f, look)
    local shape = GLOW_SHAPES[look]
    local layers, pieces = {}, {}
    for i, s in ipairs(shape) do
        local t = Unsnap(Pip.Host(f):CreateTexture(nil, "OVERLAY", nil, 5))
        -- If the art is missing it's left out rather than drawn as a block.
        t.asfArt = t:SetTexture(s.art) ~= false
        t:SetBlendMode(shape.blend or "BLEND")
        t:Hide()
        layers[i], pieces[i] = t, s
    end
    return setmetatable({ shape = shape, layers = layers, pieces = pieces,
        c = shape.c, w = 1, h = 1, px = 1, on = false, fade = 1 }, Glow)
end

-- No backing to tint here.
function Glow:SetTint() end
function Glow:SetColor(c)
    self.c, self.atFill = c or self.shape.c, nil
end
Glow.SetShown, Glow.Hide = Pip.SetShown, Pip.Hide

function Glow:SetAlpha(a)
    self.fade = a
    for _, t in ipairs(self.layers) do
        if t.asfAV ~= a then
            t.asfAV = a
            t:SetAlpha(a)
        end
    end
end

function Glow:Fit(f)
    local s = self.shape
    local h = FitHeight(self, f)
    self.w = (s[1][2] - s[1][1]) * (s.ui and 1 or self.px)
    -- classicbig hangs over the bar: a multiple of its whole height.
    if s.hmul then h = addon_data.core.QuantizePx(f:GetHeight() * s.hmul) end
    self.h = h
    for _, t in ipairs(self.layers) do t:SetHeight(h) end
end

-- Like Pip:Place. Re-anchored every frame since it glides with the real
-- edge; crop and colour only change when it's cut or fresh.
function Glow:Place(fill, point, x, back, ahead)
    if not self.on then return end
    local fresh = self.atFill ~= fill or self.atPoint ~= point
    self.atFill, self.atPoint = fill, point
    local c, px = self.c, self.px
    local lo, hi = self.hinset - back, ahead - self.hinset
    if self.shape.nocut then lo, hi = -math.huge, math.huge end
    -- Pieces are in UI units (ui) or screen pixels.
    local k = self.shape.ui and 1 or px
    for i, t in ipairs(self.layers) do
        local s = self.pieces[i]
        if fresh then t.asfL = nil end
        local a, b = s[1] * k, s[2] * k
        if point == "LEFT" then a, b = -b, -a end
        local l, r = math.max(a, lo), math.min(b, hi)
        local show = t.asfArt and r - l >= px / 2
        if show then
            if Moved(t, fresh, l, r - l) then
                -- The part of the art that's left after the bar's ends cut it.
                local u, v = s.ucrop or { 0, 1 }, s.vcrop or { 0, 1 }
                local uw = u[2] - u[1]
                t:SetTexCoord(u[1] + uw * (l - a) / (b - a), u[1] + uw * (r - a) / (b - a), v[1], v[2])
                t:SetWidth(r - l)
                t:SetVertexColor(c[1], c[2], c[3], s[3] or 1)
            end
            t:ClearAllPoints()
            t:SetPoint("LEFT", fill, point, x + l, 0)
        end
        if t:IsShown() ~= show then t:SetShown(show) end
    end
end

-- f[key] ("pip" or "pip2") in the chosen look. Each look is made once and
-- kept so switching back reuses it; the others are hidden.
function PipOf(f, key, look)
    local want = (IMG_SHAPES[look] or GLOW_SHAPES[look]) and look or "pip"
    local kept = f[key .. "Looks"] or {}
    f[key .. "Looks"] = kept
    local p = kept[want]
    if not p then
        p = want == "pip" and NewPip(f) or IMG_SHAPES[want] and NewImg(f, want) or NewGlow(f, want)
    end
    kept[want] = p
    for _, o in pairs(kept) do
        if o ~= p then o:Hide() end
    end
    f[key] = p
    return p
end
end

local P = swing.P
P.Unsnap, P.TEXT_PAD, P.PipOf = Unsnap, TEXT_PAD, PipOf
P.SafeAtlas, P.CutEnds, P.SliceAtlas = SafeAtlas, CutEnds, SliceAtlas
P.CB_ATLAS_BG, P.CB_ATLAS_BORDER, P.CB_REF_H = CB_ATLAS_BG, CB_ATLAS_BORDER, CB_REF_H

