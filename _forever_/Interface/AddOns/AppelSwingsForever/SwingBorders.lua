local _, addon_data = ...
local swing = addon_data.swing
local P = swing.P
local SafeAtlas, CutEnds, SliceAtlas = P.SafeAtlas, P.CutEnds, P.SliceAtlas
local CB_ATLAS_BG, CB_ATLAS_BORDER, CB_REF_H = P.CB_ATLAS_BG, P.CB_ATLAS_BORDER, P.CB_REF_H

-- Frame art (Blizzard's castbar and swing timer frames), the fill's track,
-- and borders.

local function EnsureBlizzArt(f)
    if f.cbBorder then return f.cbOK end

    f.cbBG = f:CreateTexture(nil, "BACKGROUND", nil, -1)
    -- The frame art goes on its own child frame so it can be scaled; that's
    -- the only way to get a thinner nine-slice edge.
    f.cbHolder = CreateFrame("Frame", nil, f)
    f.cbHolder:SetFrameLevel(f:GetFrameLevel())
    f.cbBorder = f.cbHolder:CreateTexture(nil, "ARTWORK", nil, 4)
    f.cbBorder:SetAllPoints()

    f.cbOK = SafeAtlas(f.cbBG, CB_ATLAS_BG)
        and SafeAtlas(f.cbBorder, CB_ATLAS_BORDER)
    -- Only set once, so only cut once.
    if f.cbOK then CutEnds(f.cbBG) end
    return f.cbOK
end

-- The castbar frame in three pieces (left cap, stretched middle, right cap)
-- so a short frame keeps even side edges. Cap width in the atlas's units.
local CB_CAP = 12

-- Cuts frame art into three pieces on parent. Returns false if the art is
-- too narrow to cut or won't load.
local function CutThree(parent, atlas, cap, artW)
    if not artW or artW <= cap * 2 then return false end
    local pieces = {}
    for i = 1, 3 do
        pieces[i] = parent:CreateTexture(nil, "ARTWORK", nil, 4)
        if not SafeAtlas(pieces[i], atlas) then return false end
    end
    local ulx, uly, _, lly, urx = pieces[1]:GetTexCoord()
    local cut = (urx - ulx) * cap / artW
    local l, m, r = pieces[1], pieces[2], pieces[3]
    l:SetTexCoord(ulx, ulx + cut, uly, lly)
    m:SetTexCoord(ulx + cut, urx - cut, uly, lly)
    r:SetTexCoord(urx - cut, urx, uly, lly)
    l:SetPoint("TOPLEFT")
    l:SetPoint("BOTTOMLEFT")
    l:SetWidth(cap)
    r:SetPoint("TOPRIGHT")
    r:SetPoint("BOTTOMRIGHT")
    r:SetWidth(cap)
    m:SetPoint("TOPLEFT", l, "TOPRIGHT")
    m:SetPoint("BOTTOMRIGHT", r, "BOTTOMLEFT")
    return pieces
end

local function ThreeSliceBorder(f)
    if f.cbPieces ~= nil then return f.cbPieces end
    local sheet = swing.RetailSheet(CB_ATLAS_BORDER)
    local info = sheet and { width = sheet.w, height = sheet.h } or C_Texture.GetAtlasInfo(CB_ATLAS_BORDER)
    f.cbAtlasH = info and info.height and info.height > 0 and info.height or nil
    f.cbPieces = CutThree(f.cbHolder, CB_ATLAS_BORDER, CB_CAP, info and info.width)
    return f.cbPieces
end

local function ShowPieces(f, on)
    if not f.cbPieces then return end
    for i = 1, 3 do f.cbPieces[i]:SetShown(on) end
end

-- edgeScale below 1 draws the frame art smaller, for a thinner edge.
local function ApplyBlizzFrame(f, on, edgeScale)
    if not on then
        if f.cbBorder then
            f.cbBorder:Hide()
            f.cbBG:Hide()
        end
        ShowPieces(f, false)
        f.blizzFrame = false
        f.bg:Show()
        return
    end

    if not EnsureBlizzArt(f) then
        -- Art isn't available on this client; keep the plain look.
        f.blizzFrame = false
        f.bg:Show()
        return
    end
    f.blizzFrame = true

    f.cbBG:ClearAllPoints()
    f.cbBG:SetPoint("TOPLEFT", -1, 1)
    f.cbBG:SetPoint("BOTTOMRIGHT", 1, -1)
    f.cbBG:Show()

    -- The art reaches 2px past the bar. The holder is scaled to the bar's
    -- height (the art is made for a 16px bar) and sized in its own units so
    -- it still covers the bar plus that padding.
    local s = edgeScale or math.max(f:GetHeight() / CB_REF_H, 0.01)
    local h = f.cbHolder
    h:SetScale(s)
    h:ClearAllPoints()
    h:SetPoint("CENTER", f, "CENTER", 0, 0)
    h:SetSize(f:GetWidth() / s + 4, f:GetHeight() / s + 4)
    h:Show()
    -- Nine-slice keeps the end caps their own size on a narrow frame. The
    -- slice API is newer, so check for it.
    if f.cbBorder.SetTextureSliceMargins then
        pcall(f.cbBorder.SetTextureSliceMargins, f.cbBorder, 12, 12, 12, 12)
        if f.cbBorder.SetTextureSliceMode and Enum and Enum.UITextureSliceMode then
            pcall(f.cbBorder.SetTextureSliceMode, f.cbBorder, Enum.UITextureSliceMode.Stretched)
        end
    end
    -- Frames that ask for it (the range readout) get the three-piece version.
    if f.cbThreeSlice and ThreeSliceBorder(f) then
        f.cbBorder:Hide()
        -- Scale the caps like the art so the side edges match top and bottom.
        local capW = CB_CAP
        if f.cbAtlasH then capW = CB_CAP * h:GetHeight() / f.cbAtlasH end
        f.cbPieces[1]:SetWidth(capW)
        f.cbPieces[3]:SetWidth(capW)
        ShowPieces(f, true)
    else
        ShowPieces(f, false)
        f.cbBorder:Show()
    end

    f.bg:Hide()
end

-- Forever's swing timer art (Blizzard_SwingTimer.xml):
--   background  ui-swingtimerbar-background   setAllPoints
--   frame       ui-swingtimerbar-frame        setAllPoints
--   fill        TOPLEFT 5,-4   BOTTOMRIGHT -5,4
-- Blizzard stretches this art rather than nine-slicing it.
local ST_ATLAS_BG     = "ui-swingtimerbar-background"
local ST_ATLAS_BORDER = "ui-swingtimerbar-frame"
-- Blizzard's inset at the art's own size. The art stretches per axis, so the
-- inset scales by width and height separately.
local ST_INSET_X, ST_INSET_Y = 5, 4

-- Blizzard's inset leaves a thin strip of background between fill and frame
-- that becomes a visible band on tall bars. Using half of it tucks the fill
-- just under the frame's inner edge. Raise towards 1 to bring the strip back.
local ST_TUCK = 0.5

-- Keep the frame's edges from meeting in the middle of a small bar.
local function InsetFor(f)
    local w, h = f:GetWidth(), f:GetHeight()
    local ix = f.stArtW and (ST_INSET_X * ST_TUCK * w / f.stArtW) or ST_INSET_X
    local iy = f.stArtH and (ST_INSET_Y * ST_TUCK * h / f.stArtH) or ST_INSET_Y
    -- The three-piece frame doesn't stretch its ends; they follow the height.
    if f.cbThreeSlice and f.stArtH then ix = ST_INSET_X * ST_TUCK * h / f.stArtH end
    if ix > w / 2 - 1 then ix = math.max(0, w / 2 - 1) end
    if iy > h / 2 - 1 then iy = math.max(0, h / 2 - 1) end
    return ix, iy
end
-- How much of the frame art each end piece takes, in the atlas's pixels.
local ST_CAP = 10

local function EnsureSwingArt(f)
    if f.stBorder then return f.stOK end

    f.stBG = f:CreateTexture(nil, "BACKGROUND", nil, -1)
    f.stBG:SetAllPoints()
    f.stBorder = f:CreateTexture(nil, "ARTWORK", nil, 4)
    f.stBorder:SetAllPoints()

    f.stOK = SafeAtlas(f.stBG, ST_ATLAS_BG)
        and SafeAtlas(f.stBorder, ST_ATLAS_BORDER)
    if f.stOK then CutEnds(f.stBG) end

    local atlas = C_Texture and C_Texture.GetAtlasInfo
    local info = atlas and C_Texture.GetAtlasInfo(ST_ATLAS_BORDER)
    f.stArtW = (info and info.width and info.width > 0) and info.width or nil
    f.stArtH = (info and info.height and info.height > 0) and info.height or nil
    return f.stOK
end

-- Three-piece swing timer frame, for short frames (the range readout).
local function SwingThreeSlice(f)
    if f.stPieces == nil then f.stPieces = CutThree(f, ST_ATLAS_BORDER, ST_CAP, f.stArtW) end
    return f.stPieces
end

local OnePixel = addon_data.core.PixelSize

-- Hangs a texture around f instead of inside it.
local function OutsetArt(f, tex, ix, iy)
    tex:ClearAllPoints()
    tex:SetPoint("TOPLEFT", f, "TOPLEFT", -ix, iy)
    tex:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", ix, -iy)
end

local ZERO_TRACK = { 0, 0 }

-- keepBackground: leave the art's own background off and f.bg on (when
-- "Behind bar" picks something else). Returns whether the art went on.
local function ApplySwingArt(f, on, keepBackground)
    if not (on and EnsureSwingArt(f)) then
        if f.stBorder then
            f.stBorder:Hide()
            f.stBG:Hide()
        end
        if f.stPieces then for i = 1, 3 do f.stPieces[i]:Hide() end end
        f.swingArt, f.track = false, nil
        return false
    end
    f.swingArt = true
    if f.bgArt then f.bgArt:Hide() end
    local ix, iy = InsetFor(f)
    f.stInsetX, f.stInsetY = ix, iy

    -- The art hangs outside the bar, so the fill keeps its full height like
    -- every other style instead of losing the frame's thickness.
    OutsetArt(f, f.stBG, ix, iy)
    OutsetArt(f, f.stBorder, ix, iy)
    f.track = ZERO_TRACK

    if f.cbThreeSlice and SwingThreeSlice(f) then
        f.stBorder:Hide()
        local capW = ST_CAP
        if f.stArtH then capW = ST_CAP * f:GetHeight() / f.stArtH end
        local l, r = f.stPieces[1], f.stPieces[3]
        l:ClearAllPoints()
        l:SetPoint("TOPLEFT", f, "TOPLEFT", -ix, iy)
        l:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", -ix, -iy)
        r:ClearAllPoints()
        r:SetPoint("TOPRIGHT", f, "TOPRIGHT", ix, iy)
        r:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", ix, -iy)
        l:SetWidth(capW)
        r:SetWidth(capW)
        for i = 1, 3 do f.stPieces[i]:Show() end
    else
        if f.stPieces then for i = 1, 3 do f.stPieces[i]:Hide() end end
        f.stBorder:Show()
    end

    f.stBG:SetShown(not keepBackground)
    f.bg:SetShown(keepBackground and true or false)
    return true
end

-- Lays the fill out inside f.track if the style sets one, edge to edge
-- otherwise. Returns the track's width.
local function ApplyTrack(f, fill)
    local ix, iy = 0, 0
    if f.track then ix, iy = f.track[1], f.track[2] end
    fill:ClearAllPoints()
    fill:SetPoint("TOPLEFT", f, "TOPLEFT", ix, -iy)
    fill:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", ix, iy)
    return f:GetWidth() - ix * 2
end

swing.ApplyTrack = ApplyTrack

-- The track's left offset and width.
function swing.Track(f)
    local ix = f.track and f.track[1] or 0
    return ix, f:GetWidth() - ix * 2
end

-- Four 1px strips around f.
local function EdgeSet(f, sublevel)
    local set = {}
    for i = 1, 4 do set[i] = f:CreateTexture(nil, "OVERLAY", nil, sublevel) end
    return set
end

-- offset 0 is just outside the frame, 1 is on its outermost pixels.
-- round: the long strips stop at the corners so the box looks rounded.
local function PlaceEdges(f, set, offset, round)
    local top, bottom, left, right = unpack(set)
    local p = OnePixel(f)
    local ext = round and 0 or p
    for i = 1, 4 do set[i]:ClearAllPoints() end
    if offset == 0 then
        top:SetPoint("BOTTOMLEFT", f, "TOPLEFT", -ext, 0)
        top:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", ext, 0)
        bottom:SetPoint("TOPLEFT", f, "BOTTOMLEFT", -ext, 0)
        bottom:SetPoint("TOPRIGHT", f, "BOTTOMRIGHT", ext, 0)
        left:SetPoint("TOPRIGHT", f, "TOPLEFT", 0, 0)
        left:SetPoint("BOTTOMRIGHT", f, "BOTTOMLEFT", 0, 0)
        right:SetPoint("TOPLEFT", f, "TOPRIGHT", 0, 0)
        right:SetPoint("BOTTOMLEFT", f, "BOTTOMRIGHT", 0, 0)
    else
        top:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
        top:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
        bottom:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, 0)
        bottom:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0)
        left:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -p)
        left:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, p)
        right:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -p)
        right:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, p)
    end
    top:SetHeight(p)
    bottom:SetHeight(p)
    left:SetWidth(p)
    right:SetWidth(p)
end

-- Rounded corners like the player frame: one pixel set diagonally inside
-- the skipped corner.
local CORNERS = { "TOPLEFT", "TOPRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT" }

-- The skipped corner pixel itself gets a half-strength dot, so the corner
-- still looks rounded but there's no hole. (With an outer ring, its own dot
-- fills it instead.)
local BEND_OFFSETS = { { -1, 1 }, { 1, 1 }, { -1, -1 }, { 1, -1 } }

local function PlaceCorners(f, c, fillBend)
    f.cornerDots = f.cornerDots or EdgeSet(f, 4)
    f.bendDots = f.bendDots or EdgeSet(f, 3)
    local p = OnePixel(f)
    for i = 1, 4 do
        local d = f.cornerDots[i]
        d:ClearAllPoints()
        d:SetPoint(CORNERS[i], f, CORNERS[i], 0, 0)
        d:SetSize(p, p)
        d:SetColorTexture(c[1], c[2], c[3], c[4] or 1)
        d:Show()
        local b, o = f.bendDots[i], BEND_OFFSETS[i]
        if fillBend then
            b:ClearAllPoints()
            b:SetPoint(CORNERS[i], f, CORNERS[i], o[1] * p, o[2] * p)
            b:SetSize(p, p)
            b:SetColorTexture(c[1], c[2], c[3], (c[4] or 1) * 0.5)
            b:Show()
        else
            b:Hide()
        end
    end
end

-- A dark 1px ring outside the border line, like the player frame has. With
-- round corners the strips stop at the corners and a dot fills the gap, so
-- the shadow bends with the border.
local OUTER_CORNERS = { { -1, 1 }, { 1, 1 }, { -1, -1 }, { 1, -1 } }

local function PlaceOuter(f, c, round)
    f.outerEdges = f.outerEdges or EdgeSet(f, 1)
    f.outerDots = f.outerDots or EdgeSet(f, 1)
    local top, bottom, left, right = unpack(f.outerEdges)
    local p = OnePixel(f)
    local ext = round and 0 or 2 * p
    -- With square corners the sides also cover the border's own row, or the
    -- ring comes up a pixel short at each corner.
    local side = round and 0 or p
    for i = 1, 4 do f.outerEdges[i]:ClearAllPoints() end
    top:SetPoint("BOTTOMLEFT", f, "TOPLEFT", -ext, p)
    top:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", ext, p)
    bottom:SetPoint("TOPLEFT", f, "BOTTOMLEFT", -ext, -p)
    bottom:SetPoint("TOPRIGHT", f, "BOTTOMRIGHT", ext, -p)
    left:SetPoint("TOPRIGHT", f, "TOPLEFT", -p, side)
    left:SetPoint("BOTTOMRIGHT", f, "BOTTOMLEFT", -p, -side)
    right:SetPoint("TOPLEFT", f, "TOPRIGHT", p, side)
    right:SetPoint("BOTTOMLEFT", f, "BOTTOMRIGHT", p, -side)
    top:SetHeight(p)
    bottom:SetHeight(p)
    left:SetWidth(p)
    right:SetWidth(p)
    for i = 1, 4 do
        f.outerEdges[i]:SetColorTexture(c[1], c[2], c[3], c[4] or 1)
        f.outerEdges[i]:Show()
    end
    if round then
        for i = 1, 4 do
            local d, o = f.outerDots[i], OUTER_CORNERS[i]
            d:ClearAllPoints()
            d:SetPoint(CORNERS[i], f, CORNERS[i], o[1] * p, o[2] * p)
            d:SetSize(p, p)
            d:SetColorTexture(c[1], c[2], c[3], c[4] or 1)
            d:Show()
        end
    end
end

-- A 1px border just outside the frame. inner adds a second line just inside
-- the edge; round softens the corners; top gives the top line its own
-- colour; outer adds a dark ring outside.
local function ApplyPlainBorder(f, on, color, inner, round, top, outer)
    if f.plainEdges then for i = 1, 4 do f.plainEdges[i]:Hide() end end
    if f.innerEdges then for i = 1, 4 do f.innerEdges[i]:Hide() end end
    if f.cornerDots then for i = 1, 4 do f.cornerDots[i]:Hide() end end
    if f.bendDots then for i = 1, 4 do f.bendDots[i]:Hide() end end
    if f.outerEdges then for i = 1, 4 do f.outerEdges[i]:Hide() end end
    if f.outerDots then for i = 1, 4 do f.outerDots[i]:Hide() end end
    if not on then return end

    -- A style's own border wins over the castbar frame; only the castbar's
    -- background stays.
    if f.blizzFrame then
        if f.cbBorder then f.cbBorder:Hide() end
        if f.cbPieces then for i = 1, 3 do f.cbPieces[i]:Hide() end end
    end

    f.plainEdges = f.plainEdges or EdgeSet(f, 3)
    PlaceEdges(f, f.plainEdges, 0, round)
    local c = color or { 0, 0, 0, 1 }
    for i = 1, 4 do
        f.plainEdges[i]:SetColorTexture(c[1], c[2], c[3], c[4] or 1)
        f.plainEdges[i]:Show()
    end
    if top then f.plainEdges[1]:SetColorTexture(top[1], top[2], top[3], top[4] or 1) end    if outer then PlaceOuter(f, outer, round) end

    if inner then
        f.innerEdges = f.innerEdges or EdgeSet(f, 2)
        PlaceEdges(f, f.innerEdges, 1, false)
        for i = 1, 4 do
            f.innerEdges[i]:SetColorTexture(inner[1], inner[2], inner[3], inner[4] or 1)
            f.innerEdges[i]:Show()
        end
    end
    if round then PlaceCorners(f, c, not outer) end
end

-- A bevelled ridge like Forever's player frame: 1px rings outside the bar,
-- outermost first, then a dark line on the bar's own edge. Shades scale
-- the colour, 0 is the dark. Two bars BEVEL_GAP pixels apart share one
-- ridge, as the frame's name and health bars do.
local BEVEL_SHADES = { 0, 0.58, 1, 0.58 }
local BEVEL_GAP = #BEVEL_SHADES - 1

local function ApplyBevelBorder(f, color, dark)
    for _, set in ipairs(f.bevelRings or {}) do
        for i = 1, 4 do set[i]:Hide() end
    end
    if not color then return end
    f.bevelRings = f.bevelRings or {}
    local p = OnePixel(f)
    local n = #BEVEL_SHADES
    for i = 1, n + 1 do
        local set = f.bevelRings[i] or EdgeSet(f, 3)
        f.bevelRings[i] = set
        local shade = BEVEL_SHADES[i] or 0
        local c = shade > 0 and { color[1] * shade, color[2] * shade, color[3] * shade, color[4] or 1 } or dark
        -- Ring i sits o pixels out; the last one is on the bar itself.
        local o = (n - i + 1) * p
        local d = math.max(o - p, 0)
        -- The outermost ring stops short of the corners, softening them.
        local cut = i == 1 and p or 0
        local top, bottom, left, right = unpack(set)
        for k = 1, 4 do set[k]:ClearAllPoints() end
        top:SetPoint("TOPLEFT", f, "TOPLEFT", -o + cut, o)
        top:SetPoint("TOPRIGHT", f, "TOPRIGHT", o - cut, o)
        bottom:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", -o + cut, -o)
        bottom:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", o - cut, -o)
        local side = i == n + 1 and -p or d
        left:SetPoint("TOPLEFT", f, "TOPLEFT", -o, side)
        left:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", -o, -side)
        right:SetPoint("TOPRIGHT", f, "TOPRIGHT", o, side)
        right:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", o, -side)
        top:SetHeight(p)
        bottom:SetHeight(p)
        left:SetWidth(p)
        right:SetWidth(p)
        for k = 1, 4 do
            set[k]:SetColorTexture(c[1], c[2], c[3], c[4] or 1)
            set[k]:Show()
        end
    end
end

-- Blizzard backdrop edges (tooltips, toasts), drawn by the game's backdrop
-- on a holder one level below the bar and just outside it. spec: edge
-- file, edge size, outset (how far past the bar), color.

local function ApplyBackdropBorder(f, spec)
    if not spec then
        if f.tipHolder then f.tipHolder:Hide() end
        return false
    end
    if not f.tipHolder then
        local ok, holder = pcall(CreateFrame, "Frame", nil, f, "BackdropTemplate")
        if not ok or not holder then holder = CreateFrame("Frame", nil, f) end
        f.tipHolder = holder
    end
    local holder = f.tipHolder
    if not holder.SetBackdrop then return false end
    if holder.bdSpec ~= spec then
        -- Edge only. A tooltip's dark fill stacked under the bar's background
        -- and turned it black.
        holder:SetBackdrop({ edgeFile = spec.edge, edgeSize = spec.size })
        local c = spec.color or { 1, 1, 1, 1 }
        holder:SetBackdropBorderColor(c[1], c[2], c[3], c[4] or 1)
        holder.bdSpec = spec
    end
    holder:SetFrameLevel(math.max(0, f:GetFrameLevel() - 1))
    holder:ClearAllPoints()
    holder:SetPoint("TOPLEFT", f, "TOPLEFT", -spec.outset, spec.outset)
    holder:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", spec.outset, -spec.outset)
    holder:Show()
    return true
end

-- A Blizzard atlas hung around a bar the way the game does it, but only the
-- part outside the bar: the art is a solid dark backing and would darken a
-- see-through bar background. spec gives the atlas, how far it reaches past
-- each side (l, t, r, b), and the scale Blizzard draws it at. It's drawn on
-- a holder at that scale so sliced ends come out the right size.
-- Since a texture can't have a hole, the art is drawn four times, each in a
-- frame that clips it to one strip around the bar (top and bottom full
-- width, left and right between them). The strips reach spec.inset into the
-- bar, because the art's rim straddles the edge.
local STRIPS = {
    -- { from point, x side, y side, to point, x side, y side }. Sides say
    -- which reach (and sign) a corner uses; 0 is the bar's edge moved inset
    -- into the bar.
    { "TOPLEFT", "TOPLEFT", -1, 1, "BOTTOMRIGHT", "TOPRIGHT", 1, 0 },        -- top
    { "TOPLEFT", "BOTTOMLEFT", -1, 0, "BOTTOMRIGHT", "BOTTOMRIGHT", 1, -1 }, -- bottom
    { "TOPLEFT", "TOPLEFT", -1, 0, "BOTTOMRIGHT", "BOTTOMLEFT", 0, 0 },      -- left
    { "TOPLEFT", "TOPRIGHT", 0, 0, "BOTTOMRIGHT", "BOTTOMRIGHT", 1, 0 },     -- right
}
-- Which way "into the bar" is for each strip's 0 sides (x then y, for the
-- from corner then the to corner).
local STRIP_IN = {
    { 0, 0, 0, -1 },   -- top: lower edge moves down
    { 0, 1, 0, 0 },    -- bottom: upper edge moves up
    { 0, -1, 1, 1 },   -- left: right edge moves right, ends inside top/bottom
    { -1, -1, 0, 1 },  -- right: left edge moves left, ends inside top/bottom
}

local function ApplyAtlasBorder(f, spec)
    if not spec then
        if f.atlasHolder then f.atlasHolder:Hide() end
        return false
    end
    local h = f.atlasHolder
    if not h then
        h = CreateFrame("Frame", nil, f)
        f.atlasHolder = h
        f.atlasPieces = {}
        h.clips = {}
        for i = 1, #STRIPS do
            local clip = CreateFrame("Frame", nil, h)
            clip:SetClipsChildren(true)
            -- The art frame covers the whole border; the clip shows one strip.
            local art = CreateFrame("Frame", nil, clip)
            art:SetAllPoints(h)
            clip.art = art
            h.clips[i] = clip
            f.atlasPieces[i] = art:CreateTexture(nil, "BACKGROUND")
        end
    end
    -- One level below the bar, under anything the bar draws past its edges.
    local level = math.max(0, f:GetFrameLevel() - 1)
    h:SetFrameLevel(level)
    h:SetScale(spec.scale or 1)
    h:ClearAllPoints()
    h:SetAllPoints(f)
    -- Snap the reaches to whole screen pixels so the rim's 1px line lands on
    -- one row instead of smearing over two.
    local px = addon_data.core.PixelSize() * UIParent:GetEffectiveScale() / h:GetEffectiveScale()
    local function Snap(v) return math.max(1, math.floor(v / px + 0.5)) * px end
    for _, t in ipairs(f.atlasPieces) do
        if not SafeAtlas(t, spec.atlas) then
            h:Hide()
            return false
        end
        SliceAtlas(t, spec.atlas)
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT", h, "TOPLEFT", -Snap(spec.l), Snap(spec.t))
        t:SetPoint("BOTTOMRIGHT", h, "BOTTOMRIGHT", Snap(spec.r), -Snap(spec.b))
    end
    local inset = spec.inset or 0
    -- The outer edges reach well past the art so rounding can't clip its
    -- brightest outer row.
    local PAD = 4
    for i, s in ipairs(STRIPS) do
        local clip, n = h.clips[i], STRIP_IN[i]
        clip:SetFrameLevel(level)
        clip.art:SetFrameLevel(level)
        clip:ClearAllPoints()
        clip:SetPoint(s[1], h, s[2],
            s[3] * ((s[3] < 0 and spec.l or spec.r) + PAD) + n[1] * inset,
            s[4] * ((s[4] > 0 and spec.t or spec.b) + PAD) + n[2] * inset)
        clip:SetPoint(s[5], h, s[6],
            s[7] * ((s[7] < 0 and spec.l or spec.r) + PAD) + n[3] * inset,
            s[8] * ((s[8] > 0 and spec.t or spec.b) + PAD) + n[4] * inset)
    end
    h:Show()
    return true
end

-- Border styles, in the order the dropdown shows them. "style" (or nil)
-- keeps the style's own border.
swing.BORDER_STYLES = {
    { key = "style",   name = "Style default" },
    { key = "none",    name = "None" },
    { key = "black",   name = "Black",
      plain = { color = { 0, 0, 0, 1 } } },
    -- Two pixels: the black line plus a second one outside it.
    { key = "blackthick", name = "Black (thick)",
      plain = { color = { 0, 0, 0, 1 }, outer = { 0, 0, 0, 1 } } },
    -- Retail's plain silver: the line, a dark line inside, rounded corners.
    { key = "silverretail", name = "Silver (Retail)",
      plain = { color = { 0.57, 0.55, 0.52, 1 }, inner = { 0.03, 0.02, 0.04, 1 }, round = true } },
    -- The player frame's edge: the same silver, brighter along the top, with
    -- a dark line outside as well.
    { key = "silver",  name = "Silver",
      plain = { color = { 0.57, 0.55, 0.52, 1 }, top = { 0.83, 0.82, 0.78, 1 },
                inner = { 0.03, 0.02, 0.04, 1 }, outer = { 0.11, 0.11, 0.11, 1 }, round = true } },
    -- Gold, brighter along the top, black inside, soft shadow outside.
    { key = "gilded",  name = "Gilded",
      plain = { color = { 0.72, 0.56, 0.26, 1 }, top = { 1.00, 0.84, 0.46, 1 },
                inner = { 0.02, 0.01, 0.00, 1 }, outer = { 0, 0, 0, 0.55 }, round = true } },
    -- Matches the options window's bronze rim.
    { key = "bronze",  name = "Bronze",
      plain = { color = { 0.58, 0.40, 0.23, 1 }, top = { 0.95, 0.66, 0.38, 1 },
                inner = { 0.03, 0.02, 0.01, 1 }, outer = { 0, 0, 0, 0.55 }, round = true } },
    -- Like the game's settings dropdowns: a slate-grey line with near-black
    -- on each side, so it shows up over any background.
    { key = "slate",   name = "Slate",
      plain = { color = { 0.263, 0.290, 0.306, 1 }, inner = { 0.03, 0.04, 0.05, 1 },
                outer = { 0.03, 0.04, 0.05, 1 } } },
    -- Just the slate line, lightened, since on its own the dropdown colour
    -- disappeared against the world.
    { key = "slatethin", name = "Slate (thin)",
      plain = { color = { 0.55, 0.59, 0.62, 1 } } },
    { key = "castbar", name = "Castbar frame", castbar = true },
    -- Blizzard's swing timer frame, the Forever style's default.
    { key = "swing",   name = "Swing timer frame", swing = true },
    -- The cooldown manager's bar backing (the personal resource display uses
    -- it too). It reaches 2 left, 3 up, 6 right and 7 down, the extra being
    -- shadow. Snapped bars sit gapX/gapY apart so the visible rims meet.
    -- Drawn at 0.8 scale like the display.
    { key = "cdm",     name = "Cooldown manager",
      atlas = { atlas = "UI-HUD-CoolDownManager-Bar-BG", l = 2, t = 3, r = 6, b = 7,
                gapX = 4, gapY = 6, scale = 0.8, inset = 1 } },
    -- The player frame's bevelled bronze ridge.
    { key = "bronzeforever", name = "Forever bronze",
      bevel = { color = { 0.67, 0.54, 0.38, 1 }, dark = { 0.05, 0.04, 0.02, 1 } } },
    -- A polished steel line, bright on top with rounded corners. Nearly
    -- colourless, so Border colour recolours it well.
    { key = "chrome",  name = "Chrome",
      backdrop = { edge = "Interface\\AddOns\\AppelSwingsForever\\Images\\Chrome", size = 14, outset = 3 } },
    -- The classic tooltip edge every addon window used to have (Omen,
    -- Recount, KTM). Keyed "tooltip2k" because "tooltip" was an older border
    -- that became Chrome, and saves with it still need to land there.
    -- Size not fine-tuned in game yet.
    { key = "tooltip2k", name = "Tooltip",
      backdrop = { edge = "Interface\\Tooltips\\UI-Tooltip-Border", size = 12, outset = 3 } },
    { key = "toast",   name = "Toast",
      backdrop = { edge = "Interface\\FriendsFrame\\UI-Toast-Border", size = 12, outset = 4 } },
    -- Our own art: a bevelled iron band lit from above with a bronze rivet in
    -- each corner. 14 texels drawn at 14, so it's 1:1.
    { key = "riveted", name = "Riveted",
      backdrop = { edge = "Interface\\AddOns\\AppelSwingsForever\\Images\\Riveted", size = 14, outset = 5 } },
    -- Glossy black glass with a glint along the top.
    { key = "obsidian", name = "Obsidian",
      backdrop = { edge = "Interface\\AddOns\\AppelSwingsForever\\Images\\Obsidian", size = 14, outset = 5 } },
    -- A bright green line with a soft glow, rounded corners.
    { key = "aura",     name = "Aura",
      backdrop = { edge = "Interface\\AddOns\\AppelSwingsForever\\Images\\Aura", size = 14, outset = 6 } },
}
local BORDER_BY_KEY = {}
for _, b in ipairs(swing.BORDER_STYLES) do BORDER_BY_KEY[b.key] = b end

-- Border colour: art is desaturated then tinted so its shading stays. nil
-- undoes both.
local BACKDROP_PIECES = { "TopLeftCorner", "TopRightCorner", "BottomLeftCorner", "BottomRightCorner",
    "TopEdge", "BottomEdge", "LeftEdge", "RightEdge" }
local function TintArt(tex, c)
    if not tex then return end
    tex:SetDesaturated(c and true or false)
    if c then tex:SetVertexColor(c[1], c[2], c[3], c[4] or 1) else tex:SetVertexColor(1, 1, 1, 1) end
end

local function TintBorder(f, c, backdrop)
    TintArt(f.cbBorder, c)
    TintArt(f.stBorder, c)
    for _, t in ipairs(f.atlasPieces or {}) do TintArt(t, c) end
    for i = 1, 3 do
        TintArt(f.cbPieces and f.cbPieces[i], c)
        TintArt(f.stPieces and f.stPieces[i], c)
    end
    local h = f.tipHolder
    if backdrop and h and h.SetBackdropBorderColor then
        for _, k in ipairs(BACKDROP_PIECES) do
            if h[k] then h[k]:SetDesaturated(c and true or false) end
        end
        local bc = c or backdrop.color or { 1, 1, 1, 1 }
        h:SetBackdropBorderColor(bc[1], bc[2], bc[3], bc[4] or 1)
    end
end

-- A lighter version of the picked colour, for a plain border's lit top.
local function Lighter(c)
    return { c[1] + (1 - c[1]) * 0.35, c[2] + (1 - c[2]) * 0.35, c[3] + (1 - c[3]) * 0.35, c[4] or 1 }
end

-- Removed borders: Tooltip became Chrome, Class colour became Black (thick).
-- Anything else that's gone falls back to Style default. The setting is
-- rewritten so the dropdown matches.
local BORDER_RENAMED = { tooltip = "chrome", class = "blackthick" }

-- Draws a section's border and background. castbarDefault says whether the
-- castbar frame is on when the style doesn't say (on for the range readout).
-- Returns true when the swing timer frame is the border, so the caller can
-- lay out the fill for it.
--
-- What it leaves on f for other files that use it (Bands, Castbar):
--   f.track       { x, y }: the fill's inset inside the border, or nil
--   f.blizzFrame  whether the castbar frame art is on; f.cbBG its background
--   f.stBG        the swing timer frame's background
--   f.borderOut   how far the border reaches past f above and below
-- Use swing.BorderReach for the rest of the border's reach.
function swing.ApplyBorder(f, cfg, castbarDefault)
    swing.Untrail(f)
    local tint = cfg.border_tint
    local k = cfg.border_style
    if k and not BORDER_BY_KEY[k] then cfg.border_style = BORDER_RENAMED[k] end
    local pick = BORDER_BY_KEY[cfg.border_style or "style"] or BORDER_BY_KEY.style
    -- The swing timer frame, either Forever's default or picked on any style.
    -- "Behind bar: Default" uses its own background; anything else replaces it.
    local swingFrame = pick.swing or (pick.key == "style" and cfg.frame_art == "swing")
    local ownBG = (cfg.bg_mode or "blizzard") == "blizzard"
    if swingFrame and ApplySwingArt(f, true, not ownBG) then
        ApplyBlizzFrame(f, false)
        ApplyPlainBorder(f, false)
        ApplyBevelBorder(f, nil)
        ApplyBackdropBorder(f, nil)
        ApplyAtlasBorder(f, nil)
        if ownBG then f.bg:Hide() else swing.ApplyBackground(f, cfg) end
        TintBorder(f, tint)
        -- How far the art reaches past the bar, for things hung outside it
        -- and for sharing a seam with a neighbour.
        f.borderOut, f.borderOutX = f.stInsetY, f.stInsetX
        f.borderGapX, f.borderGapY = nil, nil
        f.seamPx, f.seamGapPx = nil, nil
        return true
    end
    ApplySwingArt(f, false)

    local castbar, plain, backdrop
    local atlas = pick.atlas
    if pick.key == "style" then
        if castbarDefault then castbar = cfg.blizzard_frame ~= false else castbar = cfg.blizzard_frame end
        if cfg.plain_border then
            plain = { color = cfg.border_color, inner = cfg.border_inner, round = cfg.border_round }
        end
    else
        castbar, plain, backdrop = pick.castbar, pick.plain, pick.backdrop
    end
    ApplyBlizzFrame(f, castbar and true or false, cfg.frame_scale)
    swing.ApplyBackground(f, cfg)
    if plain then
        -- A picked colour replaces the line's; the dark inner and outer lines
        -- stay, and a lit top stays lit.
        local top = plain.top
        if tint and top then top = Lighter(tint) end
        ApplyPlainBorder(f, true, tint or plain.color, plain.inner, plain.round, top, plain.outer)
    else
        ApplyPlainBorder(f, false)
    end
    local bevel = pick.bevel
    -- A picked colour takes the bright ring; the darker ones follow it.
    ApplyBevelBorder(f, bevel and (tint or bevel.color), bevel and bevel.dark)
    ApplyBackdropBorder(f, backdrop)
    atlas = ApplyAtlasBorder(f, atlas) and atlas or nil
    TintBorder(f, tint, backdrop)
    f.borderOut = (backdrop and backdrop.outset) or (castbar and 2)
        or (plain and (plain.outer and 2 or 1)) or (bevel and #BEVEL_SHADES)
        or (atlas and atlas.b * (atlas.scale or 1)) or 0
    -- The atlas numbers are in the holder's units; these are the bar's.
    local as = atlas and (atlas.scale or 1)
    f.borderOutX = atlas and atlas.r * as or nil
    -- Gap between snapped bars: the art's own gap if it has one, otherwise
    -- the sum of its reaches so they never overlap.
    f.borderGapX = atlas and (atlas.gapX or atlas.l + atlas.r) * as or nil
    f.borderGapY = atlas and (atlas.gapY or atlas.t + atlas.b) * as or nil
    -- Plain lines are whole screen pixels, not UI units, so borderOut
    -- overstates them on a scaled UI. Keep their real reach in pixels (it's
    -- converted when used, so a pixel size not known yet at login can't stick).
    local isPlain = plain and not backdrop and not castbar
    f.seamPx = isPlain and (plain.outer and 2 or 1) or (bevel and #BEVEL_SHADES) or nil
    -- And how many pixels apart two bars need to be for their lines to
    -- overlap into one seam: usually 1, but 2 for an outer line with no inner
    -- line (Black thick), which would otherwise cover a row of fill.
    f.seamGapPx = isPlain and ((plain.outer and not plain.inner) and 2 or 1) or (bevel and BEVEL_GAP) or nil
    return false
end

-- How far f's border reaches past it in UI units (sides, then above/below),
-- then the gap at which it sits on a neighbour's border. Plain line widths
-- are converted from pixels here, at the time of asking. Gaps are whole
-- screen pixels, since frames sit on whole pixels and a fractional gap could
-- never be matched exactly.
function swing.BorderReach(f)
    local core = addon_data.core
    local px = core.PixelSize()
    local ry = f.seamPx and f.seamPx * px or f.borderOut or 0
    local rx = f.seamPx and f.seamPx * px or f.borderOutX or f.borderOut or 0
    local gap = f.seamGapPx and f.seamGapPx * px
    return rx, ry, core.QuantizePx(gap or f.borderGapX or rx), core.QuantizePx(gap or f.borderGapY or ry)
end

P.OnePixel, P.ApplyTrack = OnePixel, ApplyTrack

