local addonName, DF = ...


























local BASE_TEXTURE_KEY = {
    absorbBar = "absorbBarTexture", healAbsorbBar = "healAbsorbBarTexture",
    healPrediction = "healPredictionTexture", reducedMaxHealth = "reducedMaxHealthTexture",
    health = "healthTexture", resourceBar = "resourceBarTexture",
}

local KEYS = {}
for _, prefix in ipairs(DF.TEXTURE_LAYER_BARS) do
    local k = { on = prefix .. "TextureLayersEnabled", tex = BASE_TEXTURE_KEY[prefix],
                tileMode = prefix .. "TileMode", tileSize = prefix .. "TileSize",
                mirror = prefix .. "TileMirror" }
    for _, n in ipairs(DF.TEXTURE_LAYER_EXTRA) do
        local p = prefix .. "Layer" .. n
        k[n] = {
            enabled = p .. "Enabled", texture = p .. "Texture", color = p .. "Color",
            blend = p .. "BlendMode", tileMode = p .. "TileMode", tileSize = p .. "TileSize",
            mirror = p .. "TileMirror",
        }
    end
    KEYS[prefix] = k
end
DF.TEXTURE_LAYER_KEYS = KEYS


local SUBLEVEL = { base = 1, [2] = 3, [3] = 5 }

local issecretvalue = issecretvalue or function() return false end

local function Override(v)
    if v == nil or v == "AUTO" then return nil end
    return v
end




local FIT_TO_BAR = -1
DF.TILE_SIZE_FIT = FIT_TO_BAR

local function TileSize(v, path)
    v = tonumber(v)
    if v == FIT_TO_BAR then return "FIT" end
    if v and v > 0 then return v end
    return (path and DF.GetBarTextureTileSize and DF:GetBarTextureTileSize(path)) or 0
end

local function Sized(size) return size == "FIT" or size > 0 end


local function AskedSize(v)
    v = tonumber(v)
    return v == FIT_TO_BAR or (v ~= nil and v > 0)
end



function DF:BarTextureLayersActive(db, prefix)
    local k = KEYS[prefix]
    if not (db and k) then return false end
    if Override(db[k.tileMode]) or db[k.mirror] or Sized(TileSize(db[k.tileSize], k.tex and db[k.tex])) then
        return true
    end
    if not db[k.on] then return false end
    for _, n in ipairs(DF.TEXTURE_LAYER_EXTRA) do
        if db[k[n].enabled] then return true end
    end
    return false
end




local liveSpans = setmetatable({}, { __mode = "k" })
local liveVertical = setmetatable({}, { __mode = "k" })

local function RecordSpan(db, prefix, span, isVertical, exact)
    local t = liveSpans[db]
    if not t then
        t = setmetatable({}, { __mode = "v" })
        liveSpans[db] = t
    end
    if exact or not t[prefix] then
        t[prefix] = span
        if isVertical ~= nil then liveVertical[span] = isVertical end
    end
end



function DF:GetBarTextureLayerSpan(db, prefix)
    local t = db and liveSpans[db]
    local span = t and t[prefix]
    if not span then return nil end
    local w, h = span:GetWidth(), span:GetHeight()
    if issecretvalue(w) or issecretvalue(h) or not w or not h or w <= 0 or h <= 0 then return nil end
    local vertical = liveVertical[span]
    if vertical == nil then vertical = h > w end
    if vertical then return w, h end
    return h, w
end




function DF:BarTextureLayersWanted(bar, db, prefix)
    if not bar then return false end

    if db then RecordSpan(db, prefix, bar) end
    local state = bar.dfTextureLayers
    return (state ~= nil and state.active) or bar.dfTileOverride ~= nil or bar.dfTileMirror ~= nil
        or DF:BarTextureLayersActive(db, prefix)
end




local function ColorParts(c)
    if type(c) ~= "table" then return nil, nil, nil, nil end
    return c.r, c.g, c.b, c.a
end

function DF:BarTextureLayersChanged(cache, db, prefix)
    local k = KEYS[prefix]
    if not (cache and k) then return true end
    if cache.tileMode ~= db[k.tileMode] or cache.tileSize ~= db[k.tileSize]
       or cache.mirror ~= db[k.mirror] then
        return true
    end
    local on = db[k.on] and true or false
    if cache.on ~= on then return true end
    if not on then return false end
    for _, n in ipairs(DF.TEXTURE_LAYER_EXTRA) do
        local kn, c = k[n], cache[n]
        if c.enabled ~= db[kn.enabled] or c.texture ~= db[kn.texture] or c.blend ~= db[kn.blend]
           or c.tileMode ~= db[kn.tileMode] or c.tileSize ~= db[kn.tileSize] or c.mirror ~= db[kn.mirror] then
            return true
        end
        local r, g, b, a = ColorParts(db[kn.color])
        if c.r ~= r or c.g ~= g or c.b ~= b or c.a ~= a then return true end
    end
    return false
end

function DF:CacheBarTextureLayers(cache, db, prefix)
    local k = KEYS[prefix]
    if not (cache and k) then return end
    cache.on = db[k.on] and true or false
    cache.tileMode, cache.tileSize, cache.mirror = db[k.tileMode], db[k.tileSize], db[k.mirror]
    for _, n in ipairs(DF.TEXTURE_LAYER_EXTRA) do
        local kn = k[n]
        local c = cache[n] or {}
        cache[n] = c
        c.enabled, c.texture, c.blend = db[kn.enabled], db[kn.texture], db[kn.blend]
        c.tileMode, c.tileSize, c.mirror = db[kn.tileMode], db[kn.tileSize], db[kn.mirror]
        c.r, c.g, c.b, c.a = ColorParts(db[kn.color])
    end
end


local function UpdateTexCoords(state)
    local span = state.span
    if not span then return end
    local w, h = span:GetWidth(), span:GetHeight()
    if issecretvalue(w) or issecretvalue(h) or not w or not h or w <= 0 or h <= 0 then return end
    for _, tex in pairs(state.textures) do
        local size = tex.dfCustomSize
        if size and tex:IsShown() then

            if size == "FIT" then size = state.isVertical and w or h end
            local unit = (DF.PixelPerfect and DF:PixelPerfect(size)) or size
            if unit <= 0 then unit = size end
            local mode = tex.dfTileModeApplied
            local u = (mode == "BOTH" or mode == "HORIZ") and (w / unit) or 1
            local v = (mode == "BOTH" or mode == "VERT") and (h / unit) or 1
            tex:SetTexCoord(0, u, 0, v)
        end
    end
end


local spanUsers = setmetatable({}, { __mode = "k" })
local function WatchSpan(state, span)
    if state.span == span then return end
    if state.span and spanUsers[state.span] then spanUsers[state.span][state] = nil end
    state.span = span
    if not span then return end
    local users = spanUsers[span]
    if not users then
        users = setmetatable({}, { __mode = "k" })
        spanUsers[span] = users
        span:HookScript("OnSizeChanged", function(f)
            for s in pairs(spanUsers[f]) do UpdateTexCoords(s) end
        end)
    end
    users[state] = true
end

local function EnsureState(bar, fill)
    local state = bar.dfTextureLayers
    if not state then
        local clip = CreateFrame("Frame", nil, bar)
        clip:SetClipsChildren(true)
        local canvas = CreateFrame("Frame", nil, clip)
        canvas:SetAllPoints(clip)
        state = { bar = bar, clip = clip, canvas = canvas, textures = {} }
        bar.dfTextureLayers = state
    end
    if state.fill ~= fill then
        state.clip:ClearAllPoints()
        state.clip:SetAllPoints(fill)
        state.fill = fill

        state.baseHidden = nil
    end
    local level = bar:GetFrameLevel()
    state.clip:SetFrameLevel(level + 1)
    state.canvas:SetFrameLevel(level + 1)
    return state
end

local function GetTexture(state, slot)
    local tex = state.textures[slot]
    if not tex then
        tex = state.canvas:CreateTexture(nil, "ARTWORK", nil, SUBLEVEL[slot])
        state.textures[slot] = tex

        if state.bar.dfHealthMask then DF.SetTextureMask(tex, state.bar.dfHealthMask) end

        if state.bar.dfHoleMask then DF.SetTextureHole(tex, state.bar.dfHoleMask) end
    end
    return tex
end


local function PaintLayer(state, slot, path, tileOverride, tileSize, asked, color, blend, desaturate)
    local tex = GetTexture(state, slot)
    local mode = DF:ResolveTileMode(path, tileOverride)


    if not mode and asked and tileOverride ~= "OFF" then mode = "BOTH" end
    local custom = (mode ~= nil and Sized(tileSize)) and tileSize or nil
    local span = custom and state.span or nil
    if tex.dfPath ~= path or tex.dfTileModeApplied ~= mode or tex.dfCustomSize ~= custom
       or tex.dfSpan ~= span then
        tex:ClearAllPoints()
        if custom then

            tex:SetTexture(path, "REPEAT", "REPEAT")
            tex:SetHorizTile(false)
            tex:SetVertTile(false)
            tex:SetPoint("TOPLEFT", state.span, "TOPLEFT")
            tex:SetPoint("BOTTOMRIGHT", state.span, "BOTTOMRIGHT")
        else
            tex:SetAllPoints(state.clip)
            if mode then
                tex:SetTexture(path, DF.TileWrapArgs(mode))
            else
                tex:SetTexture(path)
            end
            tex:SetHorizTile(mode == "BOTH" or mode == "HORIZ")
            tex:SetVertTile(mode == "BOTH" or mode == "VERT")
            if not mode then tex:SetTexCoord(0, 1, 0, 1) end
        end
        tex.dfPath, tex.dfTileModeApplied, tex.dfCustomSize, tex.dfSpan = path, mode, custom, span
    end
    local c = color or {}
    tex:SetVertexColor(c.r or 1, c.g or 1, c.b or 1, c.a or 1)
    tex:SetBlendMode(blend or "BLEND")
    tex:SetDesaturated(desaturate and true or false)
    tex:Show()
end

local function Teardown(bar, state)
    state.active = false
    state.clip:Hide()
    for _, tex in pairs(state.textures) do tex:Hide() end
    if state.baseHidden and state.fill then
        state.fill:SetAlpha(1)
        state.baseHidden = nil
    end
end





local scratchOpts = {}
function DF:BarLayerOpts(span, isVertical, baseColor, baseBlend, baseDesaturated)
    local o = scratchOpts
    o.span, o.isVertical = span, isVertical
    o.baseColor, o.baseBlend, o.baseDesaturated = baseColor, baseBlend, baseDesaturated
    return o
end












function DF:ApplyBarTextureLayers(bar, prefix, db, opts)
    local k = KEYS[prefix]
    if not (bar and k and db and bar.GetStatusBarTexture) then return end
    opts = opts or {}
    if not opts.preview then RecordSpan(db, prefix, opts.span or bar, opts.isVertical, true) end



    local on = db[k.on] and true or false
    local override = Override(db[k.tileMode])


    local mirror = db[k.mirror] and true or nil
    if bar.dfTileOverride ~= override or bar.dfTileMirror ~= mirror then
        bar.dfTileOverride = override
        bar.dfTileMirror = mirror
        if bar.dfAppliedTexture then
            DF:ApplyBarTextureTiling(bar, bar.dfAppliedTexture)
        end
        if opts.isVertical ~= nil then
            DF:ApplyBarFillOrientation(bar, opts.isVertical)
        end
    end

    local basePath = bar.dfAppliedTexture
    local baseSize = (opts.baseColor and override ~= "OFF")
        and TileSize(db[k.tileSize], bar.dfBaseTexture or basePath) or 0
    local any = Sized(baseSize)
    if on and not any then
        for _, n in ipairs(DF.TEXTURE_LAYER_EXTRA) do
            if db[k[n].enabled] then any = true break end
        end
    end
    local state = bar.dfTextureLayers
    if not any then
        if state then Teardown(bar, state) end
        return
    end

    local fill = bar:GetStatusBarTexture()
    if not fill then return end
    state = EnsureState(bar, fill)
    WatchSpan(state, opts.span or bar)
    state.isVertical = opts.isVertical and true or false
    state.active = true
    state.clip:Show()



    if Sized(baseSize) and basePath then
        PaintLayer(state, "base", basePath, override, baseSize, AskedSize(db[k.tileSize]),
            opts.baseColor, opts.baseBlend, opts.baseDesaturated)
        if not state.baseHidden then
            fill:SetAlpha(0)
            state.baseHidden = true
        end
    else
        if state.textures.base then state.textures.base:Hide() end
        if state.baseHidden then
            fill:SetAlpha(1)
            state.baseHidden = nil
        end
    end

    for _, n in ipairs(DF.TEXTURE_LAYER_EXTRA) do
        local kn = k[n]
        if on and db[kn.enabled] and db[kn.texture] then
            local path = DF:ResolveBarTexture(db[kn.texture], opts.isVertical, db[kn.mirror])
            PaintLayer(state, n, path, Override(db[kn.tileMode]), TileSize(db[kn.tileSize], path),
                AskedSize(db[kn.tileSize]), db[kn.color], db[kn.blend])
        elseif state.textures[n] then
            state.textures[n]:Hide()
        end
    end

    UpdateTexCoords(state)
end
