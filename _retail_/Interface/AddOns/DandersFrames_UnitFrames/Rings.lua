local addonName, UF = ...


























































local DF = DandersFrames
if not DF then return end

local ipairs, type, tonumber, tostring, floor = ipairs, type, tonumber, tostring, math.floor
local format = string.format

local R = { NAME = "Rings" }
UF.Rings = R

local E = UF.Elements
local K = E and E.Kit
if not (E and K) then return end

R.DISC = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
R.HOLE = "Interface\\AddOns\\DandersFrames_UnitFrames\\Media\\RingInnerMask"

R.BARS = { HEALTH = true, POWER = true, CLASSPOWER = true, SHIELD = true, HEALABSORB = true, INCOMING = true }


R.AMOUNTS = {
    SHIELD = { texture = "absorbBarTexture", background = "absorbBarBackgroundColor", blend = "absorbBarBlendMode",
               testValue = "absorbPercent", testShow = "testShowAbsorbs" },
    HEALABSORB = { texture = "healAbsorbBarTexture", background = "healAbsorbBarBackgroundColor", blend = "healAbsorbBarBlendMode",
                   testValue = "healAbsorbPercent", testShow = "testShowAbsorbs" },
    INCOMING = { texture = "healPredictionTexture", background = "healPredictionBackgroundColor", blend = "healPredictionBlendMode",
                 testValue = "healPredictionPercent", testShow = "testShowHealPrediction" },
}



R.AMOUNT_UNITS = {
    SHIELD = { player = true, target = true, focus = true, pet = true, boss = true },
    HEALABSORB = { player = true, target = true, focus = true },
    INCOMING = { player = true, target = true, focus = true, pet = true },
}

function R.UnitHasAmount(unit, bar)
    local units = R.AMOUNT_UNITS[bar]
    return (units and units[unit]) and true or false
end



R.ON_HEALTH = {
    { bar = "INCOMING", key = "ringShowIncomingOnHealth", farEnd = true },
    { bar = "SHIELD", key = "ringShowShieldOnHealth", farEnd = true },
    { bar = "HEALABSORB", key = "ringShowHealAbsorbOnHealth" },
}
R.COVERAGE = { FULL = 1, HALF = 0.5, QUARTER = 0.25 }

R.POSITIONS = { BOTTOM = 0, BOTTOMLEFT = 0.125, LEFT = 0.25, TOPLEFT = 0.375,
                TOP = 0.5, TOPRIGHT = 0.625, RIGHT = 0.75, BOTTOMRIGHT = 0.875 }

R.DEFAULT_SIZE = 64
R.SIZE_MIN, R.SIZE_MAX = 24, 256
R.THICK_MIN, R.THICK_MAX = 1, 40
R.GAP_MIN, R.GAP_MAX = 0, 20
R.MAX_RINGS, R.MAX_SECTIONS = 8, 4

R.PIP_GAP = 0.012


R.DEFAULT_RINGS = UF.RING_DEFAULTS or {}




local function Clamp(v, lo, hi, default)
    v = tonumber(v)
    if not v then return default end
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

function R.IsRing(db)
    return (db and db.frameStyle == "RING") and true or false
end

function R.Size(db)
    return floor(Clamp(db and db.ringSize, R.SIZE_MIN, R.SIZE_MAX, R.DEFAULT_SIZE) + 0.5)
end


function R.NormalizeSection(s)
    s = type(s) == "table" and s or {}
    local out = {
        bar = R.BARS[s.bar] and s.bar or "HEALTH",
        coverage = R.COVERAGE[s.coverage] and s.coverage or "FULL",
        position = R.POSITIONS[s.position] and s.position or "TOP",
        reverse = s.reverse and true or false,
        feather = Clamp(s.feather, 0, 1, 0),
    }
    if type(s.trackColor) == "table" then out.trackColor = s.trackColor end
    return out
end



function R.List(db)
    local src = db and db.rings
    if type(src) ~= "table" then src = R.DEFAULT_RINGS end
    local out = {}
    for _, ring in ipairs(src) do
        if #out >= R.MAX_RINGS then break end
        if type(ring) == "table" then
            local secs = {}
            for _, s in ipairs(type(ring.sections) == "table" and ring.sections or {}) do
                if #secs >= R.MAX_SECTIONS then break end
                secs[#secs + 1] = R.NormalizeSection(s)
            end
            out[#out + 1] = {
                thickness = floor(Clamp(ring.thickness, R.THICK_MIN, R.THICK_MAX, 6) + 0.5),
                gap = floor(Clamp(ring.gap, R.GAP_MIN, R.GAP_MAX, 2) + 0.5),
                sections = secs,
            }
        end
    end
    return out
end



function R.HasBar(db, bar)
    local src = db and db.rings
    if type(src) ~= "table" then src = R.DEFAULT_RINGS end
    for i, ring in ipairs(src) do
        if i > R.MAX_RINGS then break end
        local secs = type(ring) == "table" and ring.sections
        if type(secs) == "table" then
            for j, s in ipairs(secs) do
                if j > R.MAX_SECTIONS then break end
                if type(s) == "table" and s.bar == bar then return true end
            end
        end
    end
    return false
end








function R.Geometry(db)
    local size = R.Size(db)
    local list = R.List(db)
    local out = { size = size, rings = {} }
    local r = size / 2
    for i = #list, 1, -1 do
        local ring = list[i]
        local outer = r
        local inner = outer - ring.thickness
        if inner < 0 then inner = 0 end
        out.rings[i] = { index = i, outer = outer * 2, inner = inner * 2,
                         thickness = ring.thickness, gap = ring.gap, sections = ring.sections }
        r = inner - ring.gap
        if r < 0 then r = 0 end
    end
    out.hole = r * 2
    return out
end



function R.Arc(sec)
    local len = R.COVERAGE[sec and sec.coverage] or 1
    if len >= 1 then return 0, 1 end
    local mid = R.POSITIONS[sec and sec.position] or 0.5
    return (mid - len / 2) % 1, len
end






function R.Offsets(a, len, reverse)
    if reverse then return (a + len) % 1, 1 - len end
    return a % 1, 1 - len
end



function R.PipArcs(a, len, n, gap)
    gap = gap or R.PIP_GAP
    local out = {}
    if not n or n < 1 then return out end
    local each = len / n
    if each - 2 * gap <= 0 then gap = 0 end
    for i = 1, n do
        out[i] = { start = (a + each * (i - 1) + gap) % 1, len = each - 2 * gap }
    end
    return out
end


function R.ArcsOverlap(a1, l1, a2, l2)
    local EPS = 1e-6
    if l1 >= 1 - EPS or l2 >= 1 - EPS then return true end
    return ((a2 - a1) % 1) < l1 - EPS or ((a1 - a2) % 1) < l2 - EPS
end



function R.RingOverlaps(ring)
    local secs = type(ring) == "table" and ring.sections
    if type(secs) ~= "table" then return false end
    for i = 1, #secs do
        local a1, l1 = R.Arc(R.NormalizeSection(secs[i]))
        for j = i + 1, #secs do
            local a2, l2 = R.Arc(R.NormalizeSection(secs[j]))
            if R.ArcsOverlap(a1, l1, a2, l2) then return true end
        end
    end
    return false
end



function R.ClassPowerArc(db)
    if not R.IsRing(db) then return nil end
    local geo = R.Geometry(db)
    for _, ring in ipairs(geo.rings) do
        for _, s in ipairs(ring.sections) do
            if s.bar == "CLASSPOWER" then return ring, s, geo end
        end
    end
    return nil
end










R.PORTRAIT_3D = { FIT = true, COVER = true, ["2D"] = true }


function R.CoverAllowed(db)
    local first = R.List(db)[1]
    return (first and first.gap == 0) and true or false
end


function R.Portrait3D(db)
    local m = db and db.ringPortrait3D
    if not R.PORTRAIT_3D[m] then m = "FIT" end
    if m == "COVER" and not R.CoverAllowed(db) then m = "FIT" end
    return m
end




R.LEVEL_PORTRAIT, R.LEVEL_RINGS, R.LEVEL_CLASSPOWER = 2, 5, 6














R.MOCK_FILL = { HEALTH = 0.75, POWER = 0.6, SHIELD = 0.35, HEALABSORB = 0.2, INCOMING = 0.3 }
R.MOCK_COLOR = { HEALTH = { 0.18, 0.80, 0.44 }, POWER = { 0.27, 0.53, 1 }, CLASSPOWER = { 1, 0.82, 0 },
                 SHIELD = { 0, 0.84, 1 }, HEALABSORB = { 1, 0.25, 0.25 }, INCOMING = { 0, 0.8, 0.2 } }
R.MOCK_TRACK = { 0, 0, 0, 0.5 }
R.MOCK_PIPS, R.MOCK_PIPS_ON = 5, 3
R.MOCK_PORTRAIT = { 0.22, 0.22, 0.26, 1 }

local function MockArc(c, i)
    local a = c.arcs[i]
    if a then return a end
    a = { track = R.NewArcBar(c), fill = R.NewArcBar(c) }
    c.arcs[i] = a
    return a
end


local function PaintMockArc(c, i, ring, start, len, sec, value, color, db)
    local a = MockArc(c, i)
    R.SetArcTexture(a.track, R.TrackTexture(db, sec))
    R.SetFillTexture(a.fill, db, sec, ring)
    R.ShapeArcBar(a.track, c, ring.outer, ring.inner, start, len, false, 0)
    R.ShapeArcBar(a.fill, c, ring.outer, ring.inner, start, len, sec.reverse, sec.feather)
    a.fill:SetFrameLevel(a.track:GetFrameLevel() + 1)
    a.track:SetMinMaxValues(0, 1)
    a.track:SetValue(1)
    a.track:SetStatusBarColor(R.MOCK_TRACK[1], R.MOCK_TRACK[2], R.MOCK_TRACK[3], R.MOCK_TRACK[4])
    R.LayoutFillLayers(a.fill, c, ring, start, len, sec.reverse, sec.feather, db, sec.bar)
    R.PutValues({ a.fill }, 0, 1, value)
    a.fill:SetStatusBarColor(color[1], color[2], color[3], 1)
    a.track:Show()
    a.fill:Show()
end

function R.DecorateMock(mock, db, chrome)
    if not mock then return end
    local ring = R.IsRing(db)
    for _, t in ipairs(chrome and chrome.textures or {}) do
        if ring then t:Hide() else t:Show() end
    end
    if mock.SetBackdropColor and chrome and chrome.backdrop then
        local bg, border = chrome.backdrop[1], chrome.backdrop[2]
        if ring then
            mock:SetBackdropColor(0, 0, 0, 0)
            if mock.SetBackdropBorderColor then mock:SetBackdropBorderColor(0, 0, 0, 0) end
        else
            mock:SetBackdropColor(bg.r, bg.g, bg.b, bg.a)
            if mock.SetBackdropBorderColor then mock:SetBackdropBorderColor(border.r, border.g, border.b, border.a) end
        end
    end
    local c = mock.dfUFMockRings
    if not ring then
        if c then c:Hide() end
        mock.dfUFRingGeom, mock.dfTDAnchorSpot, mock.dfHoverHook = nil, nil, nil
        return
    end
    if not c then
        c = CreateFrame("Frame", nil, mock)
        c.arcs = {}
        c.portrait = c:CreateTexture(nil, "BACKGROUND")
        c.portrait:SetTexture(K.WHITE)
        c.portraitMask = c:CreateMaskTexture()
        c.portraitMask:SetTexture(R.DISC, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        c.portraitMask:SetAllPoints(c.portrait)
        c.portrait:AddMaskTexture(c.portraitMask)
        mock.dfUFMockRings = c
    end
    local geo = R.Geometry(db)
    c:ClearAllPoints()
    c:SetPoint("CENTER", mock, "CENTER", 0, 0)
    c:SetSize(geo.size, geo.size)

    c:SetFrameLevel(mock:GetFrameLevel() + 1)

    local used = 0
    for _, rg in ipairs(geo.rings) do
        for _, sec in ipairs(rg.sections) do
            local a, len = R.Arc(sec)
            if sec.bar == "CLASSPOWER" then
                local arcs = R.PipArcs(a, len, R.MOCK_PIPS)
                for i = 1, #arcs do
                    local arc = sec.reverse and arcs[#arcs - i + 1] or arcs[i]
                    used = used + 1
                    PaintMockArc(c, used, rg, arc.start, arc.len, sec, (i <= R.MOCK_PIPS_ON) and 1 or 0,
                        R.MOCK_COLOR.CLASSPOWER, db)
                end
            else
                used = used + 1
                PaintMockArc(c, used, rg, a, len, sec, R.MOCK_FILL[sec.bar] or 1,
                    R.MOCK_COLOR[sec.bar] or R.MOCK_COLOR.HEALTH, db)
            end
        end
    end
    for i = used + 1, #c.arcs do
        c.arcs[i].track:Hide()
        c.arcs[i].fill:Hide()
    end


    local PO = UF.Portrait
    local size = PO and PO.RingSize and PO.RingSize(db) or geo.hole
    local pc = R.MOCK_PORTRAIT
    if db.portraitEnabled and size and size > 0 then
        c.portrait:ClearAllPoints()
        c.portrait:SetPoint("CENTER", c, "CENTER", 0, 0)
        c.portrait:SetSize(size, size)
        c.portrait:SetVertexColor(pc[1], pc[2], pc[3], pc[4])
        c.portrait:Show()
    else
        c.portrait:Hide()
    end
    c:Show()

    mock.dfUFRingGeom = geo
    mock.dfTDAnchorSpot = R.AnchorSpot

    mock.dfHoverHook = function(_, on)
        local dim = on and db.portraitDimHover and (PO and PO.DIM) or 1
        c.portrait:SetAlpha(dim)
    end
end







function R.CircleShape(f, db)
    local geo = R.Geometry(db)
    local outer = geo.rings[#geo.rings]
    local d = outer and outer.outer or geo.size
    return { circle = { x = geo.size / 2, y = geo.size / 2, d = d }, hole = R.HOLE }
end












R.SIDE_ANGLE = { RING_GAP_LEFT = 0.25, RING_GAP_RIGHT = 0.75 }



function R.Covers(ring, angle)
    for _, s in ipairs(ring.sections) do
        local a, len = R.Arc(s)
        if len >= 1 then return true end
        local d = (angle - a) % 1
        if d <= len then return true end
    end
    return false
end

function R.AnchorSpot(f, key)
    local geo = rawget(f, "dfUFRingGeom")
    local outer = geo and geo.rings[#geo.rings]
    if not outer then return nil end
    local r = outer.outer / 2
    if key == "RING_ABOVE" then return 0, r end
    if key == "RING_BELOW" then return 0, -r end
    if key == "RING_CENTER" then return 0, 0 end
    local angle = R.SIDE_ANGLE[key]
    if not angle then return nil end
    local sign = (key == "RING_GAP_LEFT") and -1 or 1
    if R.Covers(outer, angle) then return sign * r, 0 end
    return sign * (outer.outer + outer.inner) / 4, 0
end





R.FORCED = {
    resourceBarEnabled = false,
    healPredictionEnabled = false,
    reducedMaxHealthEnabled = false,

    absorbBarMode = "OVERLAY",
    healAbsorbBarMode = "OVERLAY",
    absorbBarShowOvershield = false,

    backgroundMode = "BACKGROUND",
    frameShowBorder = false,
    frameBorderShadowEnabled = false,
    portraitShape = "CIRCLE",
}

function R.FrameValue(db, key)
    if not R.IsRing(db) then return false end
    if key == "frameWidth" or key == "frameHeight" then return true, R.Size(db) end

    if key == "textDesignerPreset" then return true, db[UF.RING_TEXT_KEY] end
    local v = R.FORCED[key]
    if v ~= nil then return true, v end
    if (key == "classPowerEnabled" or key == "classPowerDetached") and R.HasBar(db, "CLASSPOWER") then
        return true, key == "classPowerEnabled"
    end
    return false
end




local function Mask(owner, tex, path, wrap)
    local m = owner:CreateMaskTexture()
    m:SetTexture(path, wrap, wrap)
    tex:AddMaskTexture(m)
    return m
end


function R.NewArcBar(parent)
    local bar = CreateFrame("StatusBar", nil, parent)
    bar:SetStatusBarTexture(K.WHITE)
    bar.dfArcTexture = K.WHITE
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(0)
    local radial = Enum and Enum.StatusBarRenderMode and Enum.StatusBarRenderMode.Radial
    if radial ~= nil and bar.SetRenderMode then bar:SetRenderMode(radial) end
    local tex = bar:GetStatusBarTexture()
    bar.dfOuterMask = Mask(bar, tex, R.DISC, "CLAMPTOBLACKADDITIVE")
    bar.dfInnerMask = Mask(bar, tex, R.HOLE, "CLAMPTOWHITE")
    return bar
end



function R.FillTexture(db, sec)
    if sec.bar == "CLASSPOWER" then return db.classPowerTexture or K.BAR end
    local amount = R.AMOUNTS[sec.bar]
    local path
    if amount then
        path = db[amount.texture] or K.BAR
    elseif sec.bar == "POWER" then
        path = db.resourceBarTexture or K.BAR
    else
        path = db.healthTexture or K.BAR
    end

    local keys = R.LayerKeys(sec.bar)
    if keys and DF.ResolveBarTexture then path = DF:ResolveBarTexture(path, false, db[keys.mirror]) end
    return path
end

function R.TrackTexture(db, sec)
    local bg = db.backgroundTexture
    if sec.bar == "HEALTH" and bg and bg ~= "" and bg ~= "Solid" then return bg end
    return K.WHITE
end




function R.SetArcTexture(bar, path)
    if bar.dfArcTexture == path then return end
    bar.dfArcTexture = path
    bar.dfArcTileKey, bar.dfArcShape = nil, nil
    local old = bar:GetStatusBarTexture()
    if DF.SafeSetStatusBarTexture then
        DF:SafeSetStatusBarTexture(bar, path)
    else
        bar:SetStatusBarTexture(path)
    end
    local tex = bar:GetStatusBarTexture()
    if tex ~= old then
        tex:AddMaskTexture(bar.dfOuterMask)
        tex:AddMaskTexture(bar.dfInnerMask)
    end
end










function R.SetArcTile(bar, override, sizeValue, ring, allowPreset)
    if not (DF.ResolveTileMode and DF.ApplyBarTextureTiling) then return end
    if override == "AUTO" then override = nil end
    local path = bar.dfAppliedTexture or bar.dfArcTexture
    local v = tonumber(sizeValue)
    local asked = v == DF.TILE_SIZE_FIT or (v ~= nil and v > 0)
    local mode = DF:ResolveTileMode(path, override)
    if not mode and asked and override ~= "OFF" then mode = "BOTH" end
    local unit = 0
    if v == DF.TILE_SIZE_FIT then
        unit = ring.thickness
    elseif asked then
        unit = v
    elseif allowPreset and DF.GetBarTextureTileSize then
        unit = DF:GetBarTextureTileSize(path) or 0
    end
    local custom = mode ~= nil and unit > 0
    local key = tostring(override) .. ":" .. tostring(mode) .. ":" .. (custom and unit or 0) .. ":" .. ring.outer
    if bar.dfArcTileKey == key then return end
    bar.dfArcTileKey = key
    bar.dfArcShape = nil
    bar.dfTileOverride = override
    local tex = bar:GetStatusBarTexture()
    if custom then

        tex:SetTexture(path, "REPEAT", "REPEAT")
        tex:SetHorizTile(false)
        tex:SetVertTile(false)
        local repeats = ring.outer / unit
        bar.dfArcCoordU = (mode == "BOTH" or mode == "HORIZ") and repeats or 1
        bar.dfArcCoordV = (mode == "BOTH" or mode == "VERT") and repeats or 1
    else
        bar.dfArcCoordU, bar.dfArcCoordV = nil, nil
        tex.dfWrapPath = nil
        tex:SetTexCoord(0, 1, 0, 1)
        DF:ApplyBarTextureTiling(bar, path)
    end
end


function R.SetFillTexture(bar, db, sec, ring)
    R.SetArcTexture(bar, R.FillTexture(db, sec))
    local keys = R.LayerKeys(sec.bar)
    if keys then R.SetArcTile(bar, db[keys.tileMode], db[keys.tileSize], ring, R.AMOUNTS[sec.bar] ~= nil) end
end




function R.ShapeArcBar(bar, center, outer, inner, start, len, reverse, feather)

    local hole = inner > 0 and inner or 0.01
    local s, e = R.Offsets(start, len, reverse)
    feather = tonumber(feather) or 0
    reverse = reverse and true or false
    local shape = format("%s:%s:%s:%s:%s:%s:%s", tostring(center), outer, hole, s, e, tostring(reverse), feather)
    if bar.dfArcShape ~= shape then
        bar.dfArcShape = shape
        bar:ClearAllPoints()
        bar:SetPoint("CENTER", center, "CENTER", 0, 0)
        bar:SetSize(outer, outer)
        bar.dfOuterMask:ClearAllPoints()
        bar.dfOuterMask:SetPoint("CENTER", bar, "CENTER", 0, 0)
        bar.dfOuterMask:SetSize(outer, outer)
        bar.dfInnerMask:ClearAllPoints()
        bar.dfInnerMask:SetPoint("CENTER", bar, "CENTER", 0, 0)
        bar.dfInnerMask:SetSize(hole, hole)
        local tex = bar:GetStatusBarTexture()
        if tex.SetRadialProgressBarStartOffset then tex:SetRadialProgressBarStartOffset(s) end
        if tex.SetRadialProgressBarEndOffset then tex:SetRadialProgressBarEndOffset(e) end
        if tex.SetRadialProgressBarReverse then tex:SetRadialProgressBarReverse(reverse) end
        if tex.SetRadialProgressBarFeather then tex:SetRadialProgressBarFeather(feather) end
    end
    R.HoldCoords(bar)
end


function R.HoldCoords(bar)
    local u = bar.dfArcCoordU
    if u then bar:GetStatusBarTexture():SetTexCoord(0, u, 0, bar.dfArcCoordV) end
end










R.LAYER_PREFIX = { HEALTH = "health", POWER = "resourceBar", SHIELD = "absorbBar",
                   HEALABSORB = "healAbsorbBar", INCOMING = "healPrediction" }


function R.LayerKeys(barName)
    return DF.TEXTURE_LAYER_KEYS and DF.TEXTURE_LAYER_KEYS[R.LAYER_PREFIX[barName]]
end

local function PaintLayer(layer, db)
    layer:SetStatusBarColor(K.RGBA(db[layer.dfColorKey], 1, 1, 1, 1))
    local tex = layer:GetStatusBarTexture()
    if tex.SetBlendMode then tex:SetBlendMode(db[layer.dfBlendKey] or "BLEND") end
end

function R.LayoutFillLayers(fill, center, ring, start, len, reverse, feather, db, barName)
    local keys = R.LayerKeys(barName)
    local on = keys and db[keys.on]
    local pool, active = fill.dfLayerPool, {}
    for _, n in ipairs(DF.TEXTURE_LAYER_EXTRA or {}) do
        local kn = keys and keys[n]
        local layer = pool and pool[n]
        if on and db[kn.enabled] and db[kn.texture] then
            if not layer then
                pool = pool or {}
                fill.dfLayerPool = pool
                layer = R.NewArcBar(fill)
                pool[n] = layer
            end
            R.SetArcTexture(layer, DF:ResolveBarTexture(db[kn.texture], false, db[kn.mirror]))
            R.SetArcTile(layer, db[kn.tileMode], db[kn.tileSize], ring, true)
            R.ShapeArcBar(layer, center, ring.outer, ring.inner, start, len, reverse, feather)
            layer:SetFrameLevel(fill:GetFrameLevel() + n - 1)
            layer.dfColorKey, layer.dfBlendKey = kn.color, kn.blend
            PaintLayer(layer, db)
            layer:Show()
            active[#active + 1] = layer
        elseif layer then
            layer:Hide()
        end
    end
    fill.dfLayers = active
end


function R.PutValues(list, lo, hi, v)
    if not list then return end
    for i = 1, #list do
        local bar = list[i]
        if not K.IsNil(hi) then bar:SetMinMaxValues(lo, hi) end
        if not K.IsNil(v) then bar:SetValue(v) end
        R.HoldCoords(bar)
        local layers = bar.dfLayers
        if layers then
            for j = 1, #layers do
                if not K.IsNil(hi) then layers[j]:SetMinMaxValues(lo, hi) end
                if not K.IsNil(v) then layers[j]:SetValue(v) end
                R.HoldCoords(layers[j])
            end
        end
    end
end










local function StampAmounts(f)
    f.dfNoShieldBar = not R.UnitHasAmount(f.dfUFUnit, "SHIELD")
    f.dfNoHealAbsorbBar = not R.UnitHasAmount(f.dfUFUnit, "HEALABSORB")
end

function R:Attach(f)
    if not f or f.dfUFRings then return end
    StampAmounts(f)
    local c = CreateFrame("Frame", nil, f)
    c:Hide()
    c.arcs = {}
    c.overlays = {}
    f.dfUFRings = c
    R.HookHealth(f)
    return c
end

local function Each(list, fn)
    if not list then return end
    for i = 1, #list do fn(list[i]) end
end


local function EachLayered(list, fn)
    if not list then return end
    for i = 1, #list do
        local bar = list[i]
        fn(bar)
        local layers = bar.dfLayers
        if layers then
            for j = 1, #layers do fn(layers[j]) end
        end
    end
end

local function SetValueOn(bar, v, interp)
    if interp ~= nil then bar:SetValue(v, interp) else bar:SetValue(v) end
    R.HoldCoords(bar)
end





function R.HookHealth(f)
    local hb = f and f.healthBar
    if not hb or not hooksecurefunc or f.dfUFRingHooked then return end
    f.dfUFRingHooked = true
    hooksecurefunc(hb, "SetMinMaxValues", function(_, lo, hi)
        EachLayered(f.dfUFRingHealth, function(b)
            b:SetMinMaxValues(lo, hi)
            R.HoldCoords(b)
        end)
    end)
    hooksecurefunc(hb, "SetValue", function(_, v, interp)
        EachLayered(f.dfUFRingHealth, function(b) SetValueOn(b, v, interp) end)
    end)
    hooksecurefunc(hb, "SetStatusBarColor", function(_, r, g, b, a)
        Each(f.dfUFRingHealth, function(bar)
            if K.IsNil(a) then bar:SetStatusBarColor(r, g, b) else bar:SetStatusBarColor(r, g, b, a) end
        end)
    end)
    R.HookHealthTexture(f)
end



function R.HookHealthTexture(f)
    local hb = f and f.healthBar
    local tex = hb and hb.GetStatusBarTexture and hb:GetStatusBarTexture()
    if not tex or not hooksecurefunc or f.dfUFRingHookedTex == tex then return end
    f.dfUFRingHookedTex = tex
    hooksecurefunc(tex, "SetVertexColor", function(self, r, g, b, a)
        if f.dfUFRingHookedTex ~= self then return end
        Each(f.dfUFRingHealth, function(bar)
            local t = bar:GetStatusBarTexture()
            if K.IsNil(a) then t:SetVertexColor(r, g, b) else t:SetVertexColor(r, g, b, a) end
        end)
    end)
    hooksecurefunc(tex, "SetAlpha", function(self, a)
        if f.dfUFRingHookedTex ~= self then return end
        EachLayered(f.dfUFRingHealth, function(bar) bar:GetStatusBarTexture():SetAlpha(a) end)
    end)
    if tex.SetAlphaFromBoolean then
        hooksecurefunc(tex, "SetAlphaFromBoolean", function(self, flag, ifTrue, ifFalse)
            if f.dfUFRingHookedTex ~= self then return end
            EachLayered(f.dfUFRingHealth, function(bar)
                local t = bar:GetStatusBarTexture()
                if t.SetAlphaFromBoolean then t:SetAlphaFromBoolean(flag, ifTrue, ifFalse) end
            end)
        end)
    end
end


function R.SyncHealth(f)
    local list, hb = f.dfUFRingHealth, f.healthBar
    if not (list and #list > 0 and hb) then return end
    local lo, hi = hb:GetMinMaxValues()
    local v = hb:GetValue()
    local tex = hb:GetStatusBarTexture()
    local r, g, b
    if tex and tex.GetVertexColor then r, g, b = tex:GetVertexColor() end
    local a = tex and tex.GetAlpha and tex:GetAlpha()
    EachLayered(list, function(bar)
        if not K.IsNil(lo) and not K.IsNil(hi) then bar:SetMinMaxValues(lo, hi) end
        if not K.IsNil(v) then bar:SetValue(v) end
        if not K.IsNil(a) then bar:GetStatusBarTexture():SetAlpha(a) end
    end)
    for _, bar in ipairs(list) do
        if not K.IsNil(r) then bar:GetStatusBarTexture():SetVertexColor(r, g, b) end
    end
end



function R.HideBars(f, on)
    on = on and true or false
    if (f.dfUFRingBarsHidden or false) == on then return end
    f.dfUFRingBarsHidden = on
    if f.healthBar then f.healthBar:SetAlpha(on and 0 or 1) end
    if f.background then
        if on then f.background:Hide() else f.background:Show() end
    end
    if on and f.missingHealthBar then f.missingHealthBar:Hide() end
end


function R.TrackColor(db, sec)
    if type(sec.trackColor) == "table" then return K.RGBA(sec.trackColor, 0, 0, 0, 0.6) end
    local amount = R.AMOUNTS[sec.bar]
    if amount then return K.RGBA(db[amount.background], 0, 0, 0, 0.5) end
    if sec.bar == "POWER" then return K.RGBA(db.resourceBarBackgroundColor, 0, 0, 0, 0.8) end
    if sec.bar == "CLASSPOWER" then return K.RGBA(db.classPowerEmptyColor, 0.15, 0.15, 0.15, 0.6) end
    return K.RGBA(db.backgroundColor, 0.1, 0.1, 0.1, 0.8)
end


local function AcquireOverlay(c, i)
    local bar = c.overlays[i]
    if bar then return bar end
    bar = R.NewArcBar(c)
    c.overlays[i] = bar
    return bar
end

local function AcquireArc(c, i)
    local arc = c.arcs[i]
    if arc then return arc end
    arc = { track = R.NewArcBar(c) }
    arc.track:SetMinMaxValues(0, 1)
    arc.track:SetValue(1)
    arc.fill = R.NewArcBar(c)
    c.arcs[i] = arc
    return arc
end

function R:Layout(f)
    local c = f and f.dfUFRings
    if not c then return end
    local db = K.DB(f)
    local on = R.IsRing(db)
    local unit = f.dfUFUnit
    StampAmounts(f)
    R.HideBars(f, on)
    if not on then
        c:Hide()
        c.used = nil
        f.dfUFRingHealth, f.dfUFRingPower, f.dfUFRingGeom, f.dfUFRingAmounts = nil, nil, nil, nil
        return
    end
    R.HookHealthTexture(f)
    local geo = R.Geometry(db)
    f.dfUFRingGeom = geo
    c:ClearAllPoints()
    c:SetPoint("CENTER", f, "CENTER", 0, 0)
    c:SetSize(geo.size, geo.size)

    c:SetFrameLevel(f:GetFrameLevel() + R.LEVEL_RINGS)

    local used, overlays, health, power = 0, 0, {}, {}
    local amounts = { SHIELD = {}, HEALABSORB = {}, INCOMING = {} }
    for _, ring in ipairs(geo.rings) do
        for _, sec in ipairs(ring.sections) do


            if sec.bar ~= "CLASSPOWER" and (not R.AMOUNTS[sec.bar] or R.UnitHasAmount(unit, sec.bar)) then
                used = used + 1
                local arc = AcquireArc(c, used)
                local a, len = R.Arc(sec)
                R.SetArcTexture(arc.track, R.TrackTexture(db, sec))
                R.SetFillTexture(arc.fill, db, sec, ring)
                R.ShapeArcBar(arc.track, c, ring.outer, ring.inner, a, len, false, 0)
                R.ShapeArcBar(arc.fill, c, ring.outer, ring.inner, a, len, sec.reverse, sec.feather)
                arc.fill:SetFrameLevel(arc.track:GetFrameLevel() + 1)
                R.LayoutFillLayers(arc.fill, c, ring, a, len, sec.reverse, sec.feather, db, sec.bar)
                arc.sec = sec
                arc.track:Show()
                arc.fill:Show()
                local list = amounts[sec.bar]
                if list then
                    list[#list + 1] = arc.fill
                elseif sec.bar == "POWER" then
                    power[#power + 1] = arc.fill
                else
                    health[#health + 1] = arc.fill
                    for n, on in ipairs(R.ON_HEALTH) do
                        if db[on.key] ~= false and R.UnitHasAmount(unit, on.bar) then
                            overlays = overlays + 1
                            local bar = AcquireOverlay(c, overlays)
                            R.SetFillTexture(bar, db, on, ring)
                            local reverse = sec.reverse and true or false
                            if on.farEnd then reverse = not reverse end
                            R.ShapeArcBar(bar, c, ring.outer, ring.inner, a, len, reverse, 0)

                            bar:SetFrameLevel(arc.fill:GetFrameLevel() + n * 3)
                            R.LayoutFillLayers(bar, c, ring, a, len, reverse, 0, db, on.bar)
                            bar:Show()
                            local onList = amounts[on.bar]
                            onList[#onList + 1] = bar
                        end
                    end
                end
            end
        end
    end
    for i = used + 1, #c.arcs do
        c.arcs[i].track:Hide()
        c.arcs[i].fill:Hide()
    end
    for i = overlays + 1, #c.overlays do c.overlays[i]:Hide() end
    f.dfUFRingHealth, f.dfUFRingPower, f.dfUFRingAmounts = health, power, amounts
    c.used, c.overlaysUsed = used, overlays
    R:PaintTracks(f)
    R:PaintAmounts(f)
    c:Show()
    R.SyncHealth(f)
    if not f.dfUFPreview then
        R:FeedPower(f)
        R:FeedAmounts(f)
    end
    R:ApplyRange(f)
    R:HoldCoordsNextFrame(f)
end


function R.EachFill(c, fn)
    local function One(bar)
        fn(bar)
        for _, layer in ipairs(bar.dfLayers or {}) do fn(layer) end
    end
    for i = 1, c.used or 0 do One(c.arcs[i].fill) end
    for i = 1, c.overlaysUsed or 0 do One(c.overlays[i]) end
end


function R:HoldCoordsNextFrame(f)
    local c = f.dfUFRings
    if c.dfHoldQueued or not (C_Timer and C_Timer.After) then return end
    c.dfHoldQueued = true
    C_Timer.After(0, function()
        c.dfHoldQueued = nil
        R.EachFill(c, R.HoldCoords)
    end)
end


function R:PaintTracks(f)
    local c = f and f.dfUFRings
    if not (c and c.arcs and c.used and f.dfUFRingPower) then return end
    local db = K.DB(f)
    for i = 1, c.used do
        local arc = c.arcs[i]
        arc.track:SetStatusBarColor(R.TrackColor(db, arc.sec))
    end
end




function R:ApplyRange(f)
    local c = f and f.dfUFRings
    if not (c and c.arcs and f.dfUFRingPower) then return end
    local db = K.DB(f)
    local trackA = tonumber(db and db.oorBackgroundAlpha) or 0.1
    local powerA = tonumber(db and db.oorPowerBarAlpha) or 0.2
    local amountA = tonumber(db and db.oorAbsorbBarAlpha) or 0.2
    local isPower = {}
    for _, bar in ipairs(f.dfUFRingPower) do isPower[bar] = true end
    for _, arc in ipairs(c.arcs) do
        K.RangeAlpha(f, arc.track, 1, trackA)
        if isPower[arc.fill] then
            K.RangeAlpha(f, arc.fill, 1, powerA)
        elseif arc.sec and R.AMOUNTS[arc.sec.bar] then
            K.RangeAlpha(f, arc.fill, 1, amountA)
        else
            arc.fill:SetAlpha(1)
        end
    end
    for _, bar in ipairs(c.overlays) do K.RangeAlpha(f, bar, 1, amountA) end
end


function R.AmountColor(db, bar)
    if bar == "SHIELD" then return K.RGBA(db.absorbBarColor, 0, 0.84, 1, 0.8) end
    if bar == "HEALABSORB" then return K.RGBA(db.healAbsorbBarColor, 1, 0.25, 0.25, 0.8) end
    local mode = db.healPredictionShowMode
    if mode == "MINE" then return K.RGBA(db.healPredictionMyColor, 0, 0.8, 0.2, 0.7) end
    if mode == "OTHERS" then return K.RGBA(db.healPredictionOthersColor, 0, 0.5, 0.8, 0.7) end
    return K.RGBA(db.healPredictionAllColor, 0, 0.7, 0.4, 0.7)
end

function R:PaintAmounts(f)
    local amounts = f and f.dfUFRingAmounts
    if not amounts then return end
    local db = K.DB(f)
    for bar, list in pairs(amounts) do
        local r, g, b, a = R.AmountColor(db, bar)
        local blend = db[R.AMOUNTS[bar].blend] or "BLEND"
        for _, fill in ipairs(list) do
            fill:SetStatusBarColor(r, g, b, a)
            local tex = fill:GetStatusBarTexture()
            if tex.SetBlendMode then tex:SetBlendMode(blend) end
        end
    end
end




local calculators
local function Calculators()
    if calculators or not CreateUnitHealPredictionCalculator then return calculators end
    local shield = CreateUnitHealPredictionCalculator()
    shield:SetDamageAbsorbClampMode(2)
    shield:SetHealAbsorbMode(0)
    local healAbsorb = CreateUnitHealPredictionCalculator()
    healAbsorb:SetHealAbsorbClampMode(0)
    healAbsorb:SetHealAbsorbMode(1)
    local incoming = CreateUnitHealPredictionCalculator()
    incoming:SetIncomingHealClampMode(0)
    incoming:SetIncomingHealOverflowPercent(1.0)
    incoming:SetHealAbsorbMode(0)
    calculators = { SHIELD = shield, HEALABSORB = healAbsorb, INCOMING = incoming }
    return calculators
end


local function ReadAmount(unit, bar, db)
    local calc = Calculators()[bar]
    if bar ~= "INCOMING" then
        UnitGetDetailedHealPrediction(unit, nil, calc)
        local v
        if bar == "SHIELD" then v = calc:GetDamageAbsorbs() else v = calc:GetHealAbsorbs() end
        return v, calc:GetMaximumHealth()
    end
    UnitGetDetailedHealPrediction(unit, "player", calc)
    local all, mine, others = calc:GetIncomingHeals()
    local mode = db.healPredictionShowMode
    local v = all
    if mode == "MINE" then v = mine elseif mode == "OTHERS" then v = others end
    return v, calc:GetMaximumHealth()
end

function R:FeedAmounts(f)
    local amounts = f and f.dfUFRingAmounts
    if not amounts or f.dfUFPreview or not Calculators() then return end
    local unit = f.unit
    if not (unit and UnitExists and UnitExists(unit)) then return end
    local db = K.DB(f)
    for bar, list in pairs(amounts) do
        if #list > 0 then
            local v, mx = ReadAmount(unit, bar, db)
            R.PutValues(list, 0, mx, v)
        end
    end
end


function R:FeedPower(f)
    local list = f and f.dfUFRingPower
    if not (list and #list > 0) or f.dfUFPreview then return end
    local unit = f.unit
    if not (unit and UnitExists and UnitExists(unit)) then return end
    local db = K.DB(f)

    local pt = DF.GetBarPowerType and DF:GetBarPowerType(unit, db) or nil
    local cur, mx = UnitPower(unit, pt), UnitPowerMax(unit, pt)
    local r, g, b = 0, 0.5, 1
    if DF.GetResourceBarColor then r, g, b = DF:GetResourceBarColor(unit, db) end
    R.PutValues(list, 0, mx, cur)
    for _, bar in ipairs(list) do bar:SetStatusBarColor(r, g, b, 1) end
end

R.POWER_EVENTS = { UNIT_POWER_UPDATE = true, UNIT_MAXPOWER = true, UNIT_DISPLAYPOWER = true }



R.AMOUNT_EVENTS = { UNIT_ABSORB_AMOUNT_CHANGED = true, UNIT_HEAL_ABSORB_AMOUNT_CHANGED = true,
                    UNIT_HEAL_PREDICTION = true, UNIT_HEALTH = true, UNIT_MAXHEALTH = true }

function R:OnUnitEvent(f, event)
    if R.POWER_EVENTS[event] then R:FeedPower(f) end
    if R.AMOUNT_EVENTS[event] then R:FeedAmounts(f) end
end

function R:Refresh(f)
    if f and f.dfUFRingPower then
        R:FeedPower(f)
        R:FeedAmounts(f)
    end
end

function R:OnUnitChanged(f) R:Refresh(f) end



function R:Preview(f)
    if not (f and f.dfUFRings) then return end
    R:Layout(f)
    local list = f.dfUFRingPower
    if not list then return end
    local t = f.dfTestData
    local pct = type(t) == "table" and tonumber(t.powerPercent) or 0.8
    local db = K.DB(f)
    local r, g, b = 0, 0.5, 1
    if DF.GetResourceBarColor then
        if f.dfUFUnit == "player" then
            r, g, b = DF:GetResourceBarColor("player", db)
        else
            r, g, b = DF:GetResourceBarColor(nil, db, type(t) == "table" and t.class or nil, "MANA")
        end
    end
    R.PutValues(list, 0, 1, pct)
    for _, bar in ipairs(list) do bar:SetStatusBarColor(r, g, b, 1) end
    for name, bars in pairs(f.dfUFRingAmounts or {}) do
        local amount = R.AMOUNTS[name]
        local share = (type(t) == "table" and db[amount.testShow] ~= false) and tonumber(t[amount.testValue]) or 0
        R.PutValues(bars, 0, 1, share)
    end
    R.SyncHealth(f)
end

E:Register(R)
