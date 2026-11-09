local _, addon_data = ...
local swing = addon_data.swing
local P = swing.P
local SafeAtlas, CutEnds, SliceAtlas, PipOf = P.SafeAtlas, P.CutEnds, P.SliceAtlas, P.PipOf
local Unsnap, OnePixel = P.Unsnap, P.OnePixel

-- Painting a fill: its texture and colour, its width and soft edge, the background behind it, fonts.

-- How strongly the additive copy brightens a tinted atlas fill: 0 is the plain
-- tint, 1 doubles it.
local BOOST_ALPHA = 0.7
-- Dark art that needs more: the castbar's stone is ~1/3 brightness.
local BOOST_BY_ATLAS = { ["ui-castingbar-background"] = 1 }

-- A fill's additive brightening layer, made on first use. tex.boostOn says
-- whether it should show alongside the fill.
local function Boost(tex)
    if not tex.boost then
        local b = tex:GetParent():CreateTexture(nil, "ARTWORK", nil, 1)
        b:SetAllPoints(tex)
        b:SetBlendMode("ADD")
        Unsnap(b)
        b:Hide()
        tex.boost = b
    end
    return tex.boost
end

-- Textures whose right end is shaded darker, and how much of their width to use.
local END_TRIM = {
    ["Interface\\RaidFrame\\Raid-Bar-Hp-Fill"] = 0.95,
}
-- Atlases shaded darker at both ends (the art's end pieces, its slice
-- margins in its own pixels): cut as a fill, those are dropped, or a full
-- bar ended in a dark cap (Bouk's Two bands' right end). Sliced, they stay.
local ATLAS_END_CAP = {
    ["UI-HUD-CoolDownManager-Bar"] = 8,
}

-- Re-setting an atlas keeps the texture's last (cut) crop, so each atlas's
-- own crop is read once from a never-cut texture and re-applied on every
-- paint. (Clearing the texture first, or GetAtlasInfo's crop, did not work.)
local atlasCrop = {}
local cropProbe = CreateFrame("Frame")
cropProbe:Hide()

-- Atlases with a see-through strip at the top and bottom, and how much of
-- their height each strip takes. The Retail fill (the player frame's health
-- bar) has one in the game's art, wider than it looks: less than this and the
-- background shows through along the border, top and bottom.
local ATLAS_TRIM_V = {
    ["UI-HUD-UnitFrame-Player-PortraitOn-Bar-Health"] = 0.15,
}

local function AtlasCrop(atlas)
    local c = atlasCrop[atlas]
    if c then return c end
    local t = cropProbe:CreateTexture()
    if not SafeAtlas(t, atlas) then return nil end
    local ulx, uly, _, lly, urx = t:GetTexCoord()
    if not (ulx and urx and uly and lly) then return nil end
    local trim = ATLAS_TRIM_V[atlas]
    if trim then
        local h = lly - uly
        uly, lly = uly + h * trim, lly - h * trim
    end
    c = { ulx, urx, uly, lly }
    atlasCrop[atlas] = c
    return c
end

local function SetAtlasFresh(tex, atlas, noSlice)
    -- An earlier slicing (two-band style) is undone before the art goes on:
    -- undone after, it left the fill darker once two bands were turned off.
    SliceAtlas(tex, nil)
    if not SafeAtlas(tex, atlas) then return false end
    local c = AtlasCrop(atlas)
    if c then tex:SetTexCoord(c[1], c[2], c[3], c[4]) end
    if not noSlice then SliceAtlas(tex, atlas) end
    return true
end

-- A client without the atlas (TBC, for testing before Forever is out) wears
-- the addon's own art in its place instead of a flat colour. color: for the
-- untinted (raw) hand fills, roughly the art's own colour.
-- Colours are guesses, not sampled from Forever's art.
swing.ATLAS_FALLBACK = {
    ["ui-swingtimerbar-filling-mainhand"] = { path = "Interface\\AddOns\\AppelSwingsForever\\Images\\Glaze", color = { 0.95, 0.76, 0.24 } },
    ["ui-swingtimerbar-filling-offhand"]  = { path = "Interface\\AddOns\\AppelSwingsForever\\Images\\Glaze", color = { 0.62, 0.78, 0.95 } },
    ["ui-swingtimerbar-filling-ranged"]   = { path = "Interface\\AddOns\\AppelSwingsForever\\Images\\Glaze", color = { 0.45, 0.82, 0.36 } },
    ["UI-HUD-UnitFrame-Player-PortraitOn-Bar-Health"] = { path = "Interface\\AddOns\\AppelSwingsForever\\Images\\Smoothv2" },
    ["ui-castingbar-filling-standard"]    = { path = "Interface\\AddOns\\AppelSwingsForever\\Images\\BantoBar" },
    ["ui-castingbar-background"]          = { path = "Interface\\AddOns\\AppelSwingsForever\\Images\\Charcoal" },
    ["UI-HUD-CoolDownManager-Bar"]        = { path = "Interface\\AddOns\\AppelSwingsForever\\Images\\Smooth" },
}

-- A texture file another addon ships (a shared profile's ToxiUI from DSM)
-- draws nothing where that addon is not loaded. In its place: a texture of
-- the same name another loaded addon offers, else this addon's Smoother.
-- Only the drawing: the setting stays, so the texture is back once the
-- addon is installed. Found ones are kept; a missing one is looked up again
-- each time (on a restyle), as media addons can register late.
do
    local ADDON_DIR = "^[Ii]nterface[\\/][Aa]dd[Oo]ns[\\/]([^\\/]+)[\\/]"
    local FALLBACK = "Interface\\AddOns\\AppelSwingsForever\\Images\\Smoother.tga"
    local IsLoaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
    local found = {}
    -- "Interface\\AddOns\\DSM\\Media\\ToxiUI-clean.tga" -> "toxiui-clean"
    local function Stem(path)
        local file = path:match("([^\\/]+)$") or path
        return (file:gsub("%.%w+$", "")):lower()
    end
    local function Available(path)
        local owner = path:match(ADDON_DIR)
        return not owner or not IsLoaded or IsLoaded(owner) == true
    end
    function swing.TexturePath(path)
        if not path or path == "" then return path end
        if found[path] then return found[path] end
        if Available(path) then
            found[path] = path
            return path
        end
        local stem = Stem(path)
        local list = addon_data.settings and addon_data.settings.TextureList
        for _, t in ipairs(list and list() or {}) do
            local p = t.path
            if p and p ~= "" and p ~= path and Available(p)
                and (Stem(p) == stem or (type(t.name) == "string" and t.name:lower() == stem)) then
                return p
            end
        end
        return FALLBACK
    end
end

-- Paints a fill in colour c from an atlas (desaturated and tinted), a texture
-- file (tinted), or a flat colour, in that order.
-- raw: show the atlas in its own colours, untinted.
-- noSlice: cut sliced art like any other instead of narrowing it whole, so
-- its rounded end does not travel with the fill's edge (and pull the pip).
function swing.PaintFill(tex, atlas, path, c, raw, noSlice)
    -- Kept for the fill's edge pixel (FillEdge), painted alike.
    tex.asfPaint = { atlas, path, c, raw, noSlice }
    -- Counted, so a bar left as drawn (UpdateBars' settled) redraws after it.
    tex.asfPaintGen = (tex.asfPaintGen or 0) + 1
    local a = c[4] or 1
    tex.asfColA = a  -- see-through below 1 (TrailBehind)
    local okAtlas = false
    if atlas and atlas ~= "" then
        okAtlas = SetAtlasFresh(tex, atlas, noSlice)
        local fb = not okAtlas and not (path and path ~= "") and swing.ATLAS_FALLBACK[atlas]
        if fb then
            path = fb.path
            if raw and fb.color then c = fb.color end
        end
    end
    tex.boostOn = false
    if tex.boost then tex.boost:Hide() end
    if okAtlas then
        if raw then
            tex:SetDesaturated(false)
            tex:SetVertexColor(1, 1, 1, a)
        else
            tex:SetDesaturated(true)
            tex:SetVertexColor(c[1], c[2], c[3], a)
            -- A tinted grey always comes out darker than the colour and
            -- vertex colour cannot exceed 1; an added copy restores vibrance.
            local boost = Boost(tex)
            if SetAtlasFresh(boost, atlas, noSlice) then
                boost:SetDesaturated(true)
                boost:SetVertexColor(c[1], c[2], c[3], a * (BOOST_BY_ATLAS[atlas] or BOOST_ALPHA))
                tex.boostOn = true
                boost:SetShown(tex:IsShown())
            end
        end
    elseif path and path ~= "" then
        -- SetAtlas leaves its crop (and any slicing) behind; reset them.
        SliceAtlas(tex, nil)
        -- And its tiling: a tiling atlas before (a Random roll) left the file
        -- repeating, its first stretch brighter, until a reload.
        if tex.SetHorizTile then tex:SetHorizTile(false) end
        if tex.SetVertTile then tex:SetVertTile(false) end
        -- The file first, then the crop: set while the atlas was still on,
        -- the atlas's own crop stayed, and the file showed only that strip
        -- of itself until a reload.
        tex:SetTexture(swing.TexturePath(path))
        tex:SetTexCoord(0, 1, 0, 1)
        tex:SetDesaturated(false)
        tex:SetVertexColor(c[1], c[2], c[3], a)
    else
        SliceAtlas(tex, nil)
        tex:SetDesaturated(false)
        tex:SetVertexColor(1, 1, 1, 1)
        tex:SetColorTexture(c[1], c[2], c[3], a)
    end
    -- Remember the art's own crop so SetFillWidth can show just the filled part.
    tex.cropU0, tex.cropU1, tex.cropV0, tex.cropV1 = nil, nil, nil, nil
    tex.cropW = nil
    -- Sliced art is not cut: it narrows whole, its ends travelling with the
    -- fill's edge, as Blizzard's own bars of it do.
    if (okAtlas or (path and path ~= "")) and not tex.sliced then
        CutEnds(tex)
        local ulx, uly, _, lly, urx = tex:GetTexCoord()
        local keep = not okAtlas and path and END_TRIM[path]
        if keep then urx = ulx + (urx - ulx) * keep end
        local cap = okAtlas and ATLAS_END_CAP[atlas]
        local info = cap and C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlas)
        local artW = info and info.width
        if artW and artW > 4 * cap then
            local d = (urx - ulx) * cap / artW
            ulx, urx, keep = ulx + d, urx - d, true
        end
        tex.cropU0, tex.cropU1, tex.cropV0, tex.cropV1 = ulx, urx, uly, lly
        if keep then tex:SetTexCoord(ulx, urx, uly, lly) end
        -- The brightening copy takes the same cut, for fills never narrowed
        -- by SetFillWidth (the range readout).
        if tex.boostOn and tex.boost then tex.boost:SetTexCoord(ulx, urx, uly, lly) end
    end
    -- Its edge pixel wears the same paint; SetFillWidth places and crops it.
    local e = tex.asfEdge
    if e then
        local p = tex.asfPaint
        swing.PaintFill(e, p[1], p[2], p[3], p[4], p[5])
        -- Repainted: its shown state and alpha are set afresh too (EdgeShown).
        e.asfAt, tex.cropW, e.asfSOn = nil, nil, nil
        swing.EdgeShown(tex)
    end
end

-- Sets a fill's width and crops its art to match, so the texture is revealed
-- rather than squeezed. Returns the QUANTIZED width: anything on the fill's
-- edge (the pip) must position from this value.
-- fromRight: the two-band style's right band, showing the art's right end
-- (not flipped), so two full bands look exactly like one full bar.
-- exact: not rounded to whole pixels. The cold start's fill (it crosses the
-- bar in ~0.6s, 6-7 px a frame) steps unevenly when rounded, 6 then 7 then
-- 6; its edge goes a touch soft instead.
-- An exact width has a smooth leading edge: the fill ends on a whole pixel
-- and the pixel its true edge falls in is drawn at the share of it the fill
-- covers (swing.FillEdge), so the edge glides between pixels; a fill's
-- edge alone lit whole pixels, hard and a pixel at a time. Returns the width drawn, as above: the pip's offset from it
-- puts it on the true edge.
function swing.SetFillWidth(tex, w, maxW, fromRight, exact)
    if maxW < 1 then maxW = 1 end
    if w > maxW then w = maxW end
    local qw = exact and w or addon_data.core.QuantizePx(w)
    if qw < 0.001 then qw = 0.001 end
    if qw > maxW then qw = maxW end
    local drawW, frac = qw, 0
    if exact and qw < maxW then drawW, frac = swing.EdgeSplit(tex, qw, fromRight) end
    -- A two-band right band (tex.asfMirror): its left twin's crop, flipped,
    -- so both bands wear the same end of the art. Cut as one bar, art lit
    -- toward one end left one band brighter.
    local mirror = fromRight and tex.asfMirror and not tex.sliced or false
    local ea, eb
    if frac > 0 and tex.cropU0 then
        local k, px = (tex.cropU1 - tex.cropU0) / maxW, addon_data.core.PixelSize()
        if fromRight and not mirror then
            eb = tex.cropU1 - drawW * k
            ea = math.max(tex.cropU0, eb - px * k)
        else
            ea = tex.cropU0 + drawW * k
            eb = math.min(tex.cropU1, ea + px * k)
            if mirror then ea, eb = eb, ea end
        end
    end
    swing.FillEdge(tex, frac, fromRight, ea, eb)
    tex:SetWidth(drawW)
    local u0 = tex.cropU0
    if not u0 or (tex.cropW == drawW and tex.cropMax == maxW and tex.cropMir == mirror) then return drawW end
    tex.cropW, tex.cropMax, tex.cropMir = drawW, maxW, mirror
    local span = (tex.cropU1 - u0) * (drawW / maxW)
    local a, b = u0, u0 + span
    if mirror then a, b = b, a
    elseif fromRight then a, b = tex.cropU1 - span, tex.cropU1 end
    tex:SetTexCoord(a, b, tex.cropV0, tex.cropV1)
    if tex.boostOn and tex.boost then
        tex.boost:SetTexCoord(a, b, tex.cropV0, tex.cropV1)
    end
    return drawW
end

-- Where a fill w wide, held at its left side (its right, fromRight), ends
-- on the screen's pixels: the width to draw so it ends on a whole pixel,
-- and how much of the next pixel its true edge covers (0: none, or no
-- place known yet). From the edge's place on screen, so a fill held on a
-- half pixel (Bouk's two bands, from the bar's middle) works alike.
function swing.EdgeSplit(tex, w, fromRight)
    local px = addon_data.core.PixelSize()
    local pos
    if fromRight then pos = tex:GetRight() else pos = tex:GetLeft() end
    if not pos or px <= 0 then return w, 0 end
    local e = (fromRight and pos - w or pos + w) / px
    local whole = fromRight and math.ceil(e - 1e-4) or math.floor(e + 1e-4)
    local frac = math.abs(e - whole)
    if frac < 0.001 then return w, 0 end
    return math.max(math.abs(whole * px - pos), 0.001), frac
end

-- The fill's edge pixel: one pixel of the same art (painted as the fill is,
-- PaintFill, brightening copy and all) just past the fill's whole-pixel
-- end, at frac of its opacity; ua..ub: its slice of the art. It follows
-- the fill's shown state and alpha.
function swing.FillEdge(tex, frac, fromRight, ua, ub)
    local e = tex.asfEdge
    if frac <= 0.001 then
        if e and e.asfOn then
            e.asfOn = false
            swing.EdgeShown(tex)
        end
        return
    end
    if not e then
        local layer, sub = tex:GetDrawLayer()
        e = Unsnap(tex:GetParent():CreateTexture(nil, layer, nil, sub))
        tex.asfEdge = e
        local p = tex.asfPaint
        if p then swing.PaintFill(e, p[1], p[2], p[3], p[4], p[5]) end
        local function Follow() swing.EdgeShown(tex) end
        hooksecurefunc(tex, "Show", Follow)
        hooksecurefunc(tex, "Hide", Follow)
        hooksecurefunc(tex, "SetShown", Follow)
        hooksecurefunc(tex, "SetAlpha", Follow)
    end
    local px = addon_data.core.PixelSize()
    -- Re-anchored when its side changes (or after a repaint cleared asfAt).
    local side = fromRight and "right" or "left"
    if e.asfAt ~= side then
        e.asfAt = side
        e:ClearAllPoints()
        if fromRight then
            e:SetPoint("TOPRIGHT", tex, "TOPLEFT")
            e:SetPoint("BOTTOMRIGHT", tex, "BOTTOMLEFT")
        else
            e:SetPoint("TOPLEFT", tex, "TOPRIGHT")
            e:SetPoint("BOTTOMLEFT", tex, "BOTTOMRIGHT")
        end
    end
    if e.asfW ~= px then
        e.asfW = px
        e:SetWidth(px)
    end
    if ua then
        e:SetTexCoord(ua, ub, tex.cropV0, tex.cropV1)
        if e.boost then e.boost:SetTexCoord(ua, ub, tex.cropV0, tex.cropV1) end
    end
    e.asfOn, e.asfFrac = true, frac
    swing.EdgeShown(tex)
end

function swing.EdgeShown(tex)
    local e = tex.asfEdge
    if not e then return end
    local on = e.asfOn and tex:IsShown() or false
    local a = tex:GetAlpha() * (e.asfFrac or 0)
    -- Every frame the edge moves: set only what changed.
    if e.asfSOn == on and e.asfSA == a and e.asfSBoost == e.boostOn then return end
    e.asfSOn, e.asfSA, e.asfSBoost = on, a, e.boostOn
    e:SetShown(on)
    e:SetAlpha(a)
    if e.boost then
        e.boost:SetShown(on and e.boostOn or false)
        e.boost:SetAlpha(a)
    end
end

-- What sits behind the fill (cfg.bg_mode):
--   "blizzard"  Blizzard's background art with the castbar look, else bg colour
--   "color"     the Background colour, flat
--   "none"      nothing; see-through
--   "stone"     the castbar's own stone, on any style
--   "texture"   a bar texture (cfg.bg_texture) as itself, dimmed, over the colour
--   "shade"     the fill's own texture in a darker shade of its colour
local STONE_ATLAS = "ui-castingbar-background"
-- "texture": the art's brightness and cover over the Background colour.
local BG_ART_DIM, BG_ART_ALPHA = 0.45, 0.85
-- "shade": how bright the darker copy of the fill is.
local SHADE_K = 0.32

-- A see-through fill (its colour's opacity under 100%) shows the world
-- through the filled part, in the colour picked: what is behind the bar is
-- cut away under the fill instead of darkening it. No
-- setting: an opaque fill looks the same either way. Every behind texture is
-- cut to the gap the fills leave (lw from the left end, rw from the right,
-- each only when that fill is see-through): its anchors move in and its
-- texcoords crop to match, so art keeps its look. Sliced art stays whole (a
-- crop would break its slices).
do
    local KEYS = { "bg", "bgArt", "cbBG", "stBG" }

    -- The texture's own place (relative to f) and crop, read once while whole.
    local function Capture(f, t)
        local s = t.asfTrail
        if s then return s end
        local fl, ft, fb = f:GetLeft(), f:GetTop(), f:GetBottom()
        local l, r, top, bot = t:GetLeft(), t:GetRight(), t:GetTop(), t:GetBottom()
        if not (fl and ft and fb and l and r and top and bot) or r - l <= 0 then return nil end
        local u0, v0, _, v1, u1 = t:GetTexCoord()
        s = { pts = {}, l = l - fl, r = r - fl, t = top - ft, b = bot - fb, u0 = u0, u1 = u1, v0 = v0, v1 = v1 }
        for i = 1, t:GetNumPoints() do s.pts[i] = { t:GetPoint(i) } end
        -- Unsnapped while cut, as the fill is: snapped, its cut edge sat up to
        -- a pixel off the fill's and flickered as it moved.
        if t.IsSnappingToPixelGrid then s.snap = t:IsSnappingToPixelGrid() end
        if t.GetTexelSnappingBias then s.bias = t:GetTexelSnappingBias() end
        swing.Unsnap(t)
        t.asfTrail = s
        return s
    end

    local function Restore(t)
        local s = t and t.asfTrail
        if not s then return end
        t.asfTrail = nil
        t:ClearAllPoints()
        for i = 1, #s.pts do t:SetPoint(unpack(s.pts[i])) end
        t:SetTexCoord(s.u0, s.u1, s.v0, s.v1)
        if s.snap ~= nil then pcall(t.SetSnapToPixelGrid, t, s.snap) end
        if s.bias ~= nil then pcall(t.SetTexelSnappingBias, t, s.bias) end
    end

    -- Back to whole, before anything re-anchors them (a restyle).
    function swing.Untrail(f)
        if not f.asfTrailOn then return end
        f.asfTrailOn = nil
        for i = 1, #KEYS do Restore(f[KEYS[i]]) end
    end

    -- ix, trackW: the fills' track; lw, rw: how far each end is filled.
    function swing.TrailBehind(f, ix, trackW, lw, lSee, rw, rSee)
        lSee = lSee and lw >= 1
        rSee = rSee and rw >= 1
        if not (lSee or rSee) then
            swing.Untrail(f)
            return
        end
        f.asfTrailOn = true
        for i = 1, #KEYS do
            local t = f[KEYS[i]]
            local s = t and not t.sliced and t:IsShown() and Capture(f, t)
            if s then
                local w = s.r - s.l
                local a = lSee and math.max(ix + lw, s.l) or s.l
                local b = rSee and math.min(ix + trackW - rw, s.r) or s.r
                -- Nothing left uncovered: a sliver, cropped to nothing.
                if b - a < 0.01 then b = a + 0.01 end
                t:ClearAllPoints()
                t:SetPoint("TOPLEFT", f, "TOPLEFT", a, s.t)
                t:SetPoint("BOTTOMRIGHT", f, "BOTTOMLEFT", b, s.b)
                local du = s.u1 - s.u0
                t:SetTexCoord(s.u0 + du * (a - s.l) / w, s.u0 + du * (b - s.l) / w, s.v0, s.v1)
            end
        end
    end

    -- Below 0.95: Bouk's default white (0.95, nearly opaque) keeps its
    -- background, as every other default (opaque) does.
    local function See(t) return t and t:IsShown() and (t.asfColA or 1) < 0.95 or false end

    -- A swing bar, from what UpdateBars just drew: the plain fill(s), or
    -- Bouk's two (asfBkL, the shot phase from the left; asfBkR, the reload
    -- from the right; DrawBouk).
    function swing.TrailBar(f, ix, trackW, two, fw, w2)
        if f.asfBoukOn then
            -- Which of its fills sits at each end, DrawBouk says.
            swing.TrailBehind(f, ix, trackW, f.asfBkL or 0, See(f.asfBkLT), f.asfBkR or 0, See(f.asfBkRT))
        elseif two then
            swing.TrailBehind(f, ix, trackW, fw, See(f.fill), w2, See(f.fill2))
        elseif f.fromRight then
            swing.TrailBehind(f, ix, trackW, 0, false, fw, See(f.fill))
        else
            swing.TrailBehind(f, ix, trackW, fw, See(f.fill), 0, false)
        end
    end
end

local function ApplyBackground(f, cfg)
    swing.Untrail(f)
    local mode = cfg.bg_mode or "blizzard"

    if f.cbBG then
        local t = cfg.bg_tint
        if t then
            f.cbBG:SetDesaturated(true)
            f.cbBG:SetVertexColor(t[1], t[2], t[3], 1)
        else
            f.cbBG:SetDesaturated(false)
            f.cbBG:SetVertexColor(1, 1, 1, 1)
        end
    end

    f.bg:ClearAllPoints()
    f.bg:SetAllPoints()
    if f.bgArt then f.bgArt:Hide() end
    if mode == "blizzard" then return end

    if mode == "color" then
        if f.cbBG then f.cbBG:Hide() end
        f.bg:Show()
        return
    end
    if f.cbBG then f.cbBG:Hide() end
    -- f.bg arrives as a flat Background colour; these paint art instead of
    -- or over it.
    if mode == "stone" and SafeAtlas(f.bg, STONE_ATLAS) then
        f.bg:SetVertexColor(1, 1, 1, 1)
        -- Hung 1px past the bar on every side, as Blizzard hangs it under its
        -- castbar frame: the art's own edge has light specks at its corners,
        -- which then sit under the border instead of inside the bar.
        local p = OnePixel(f)
        f.bg:ClearAllPoints()
        f.bg:SetPoint("TOPLEFT", f, "TOPLEFT", -p, p)
        f.bg:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", p, -p)
        f.bg:Show()
        return
    end
    if mode == "texture" and cfg.bg_texture and cfg.bg_texture ~= "" then
        f.bgArt = f.bgArt or f:CreateTexture(nil, "BACKGROUND", nil, 1)
        SliceAtlas(f.bgArt, nil)
        if pcall(f.bgArt.SetTexture, f.bgArt, cfg.bg_texture) then
            f.bgArt:SetTexCoord(0, 1, 0, 1)
            CutEnds(f.bgArt)
            f.bgArt:SetDesaturated(false)
            f.bgArt:SetAllPoints()
            f.bgArt:SetVertexColor(BG_ART_DIM, BG_ART_DIM, BG_ART_DIM, BG_ART_ALPHA)
            f.bgArt:Show()
            f.bg:Show()
            return
        end
    end
    if mode == "shade" then
        f.bgArt = f.bgArt or f:CreateTexture(nil, "BACKGROUND", nil, 1)
        local art = f.bgArt
        local atlas = cfg.texture_atlas and cfg.texture_atlas ~= "" and cfg.texture_atlas
        local ok
        if atlas then
            ok = SetAtlasFresh(art, atlas)
            if ok then CutEnds(art) end
        elseif cfg.texture_path and cfg.texture_path ~= "" then
            SliceAtlas(art, nil)
            ok = pcall(art.SetTexture, art, cfg.texture_path)
            if ok then
                art:SetTexCoord(0, 1, 0, 1)
                CutEnds(art)
            end
        else
            SliceAtlas(art, nil)
            ok = pcall(art.SetColorTexture, art, 1, 1, 1, 1)
        end
        if ok then
            -- The castbar has no single colour; its cast colour stands in.
            local c = cfg.color or cfg.color_cast or { 0.5, 0.5, 0.5, 1 }
            art:SetAllPoints()
            art:SetDesaturated(atlas and true or false)
            art:SetVertexColor(c[1] * SHADE_K, c[2] * SHADE_K, c[3] * SHADE_K, 1)
            art:Show()
            f.bg:Hide()
            return
        end
    end
    if mode == "none" then
        f.bg:Hide()
        return
    end
    f.bg:Show()
end
swing.ApplyBackground = ApplyBackground

-- SetFont returns false (no error) on a font it cannot load, leaving the text
-- blank. Fall back to the game font, then to plain flags.
-- shadow: false as unticked on the Fonts page (cfg.font_shadow); nil counts
-- as on, outline or not (it followed the outline).
function swing.SetFontSafe(fs, path, size, flags, shadow)
    local function try(p, fl)
        local ok, res = pcall(fs.SetFont, fs, p, size, fl)
        return ok and res ~= false
    end
    if fs.SetShadowOffset then
        local on = shadow ~= false
        fs:SetShadowOffset(on and 1 or 0, on and -1 or 0)
    end
    if path and try(path, flags or "") then return end
    if try(STANDARD_TEXT_FONT, flags or "") then return end
    try(STANDARD_TEXT_FONT, "")
end

-- Every style wears the pip (above), fitted to the bar; it is placed every
-- frame as it glides (UpdateBars, Castbar.lua).
-- look: cfg.pip_look ("Pip style"; nil is the pip).
local function UseCastbarPip(f, look)
    PipOf(f, "pip", look):Fit(f)
    f.spark, f.showSpark = f.pip, true
end
swing.UseCastbarPip = UseCastbarPip

P.UseCastbarPip = UseCastbarPip

