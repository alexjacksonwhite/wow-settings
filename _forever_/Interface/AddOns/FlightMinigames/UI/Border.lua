local _, ns = ...

-- Border art from the game's own atlases: a nine-slice frame drawn around a
-- region. If a client lacks an atlas, the border falls back to a plain line.
local function nine(prefix)
    return {
        TL = prefix .. "CornerTopLeft", TR = prefix .. "CornerTopRight",
        BL = prefix .. "CornerBottomLeft", BR = prefix .. "CornerBottomRight",
        T = "_" .. prefix .. "EdgeTop", B = "_" .. prefix .. "EdgeBottom",
        L = "!" .. prefix .. "EdgeLeft", R = "!" .. prefix .. "EdgeRight",
    }
end
local NINE = {
    dialog     = nine("UI-Frame-DiamondMetal-"),   -- dialog / popup border (diamond corners)
    tooltip    = nine("Tooltip-NineSlice-"),
    metal      = nine("UI-Frame-Metal-"),          -- options window
    chatbubble = nine("ChatBubble-NineSlice-"),
}
-- each sliced style: the first of its atlases the client has (Forever's art first, then retail's nearest)
local SLICED = {
    heavybronze = { "heavybronze-frame-basic", "housing-item-wood-frame_64" },
    iconframe = { "UI-HUD-ActionBar-IconFrame" },
}
-- styles whose art is Forever bronze but retail silver: tinted bronze on retail (ns.Media.BRONZE)
local SILVER_ON_RETAIL = { tooltip = true, iconframe = true }
local hasAtlas = ns.Media.HasAtlas
local function slicedAtlas(style)
    for _, atlas in ipairs(SLICED[style]) do
        if hasAtlas(atlas) then return atlas end
    end
end
-- A border frame drawn around `anchor`. Call ns.ApplyBorder to (re)style it.
function ns.NewBorder(parent)
    local b = CreateFrame("Frame", nil, parent)
    b.inner = CreateFrame("Frame", nil, b)
    b.nine = {}
    for _, k in ipairs({ "TL", "TR", "BL", "BR", "T", "B", "L", "R" }) do
        b.nine[k] = b.inner:CreateTexture(nil, "BORDER", nil, (#k == 2) and 2 or 1)
    end
    b.lines = {}
    for i = 1, 4 do b.lines[i] = b:CreateTexture(nil, "BORDER") end
    return b
end

local function sliced(b, atlas, frac)
    local info = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlas)
    if not info then return end
    local file = info.file or info.filename
    local L, R, T, B = info.leftTexCoord, info.rightTexCoord, info.topTexCoord, info.bottomTexCoord
    local du, dv = (R - L) * frac, (B - T) * frac
    local cw, ch = info.width * frac, info.height * frac
    local n, inner = b.nine, b.inner
    local function piece(key, l, r, t, bt)
        local tx = n[key]
        tx:SetTexture(file); tx:SetHorizTile(false); tx:SetVertTile(false)
        tx:SetTexCoord(l, r, t, bt); tx:Show()
        return tx
    end
    piece("TL", L, L + du, T, T + dv):SetSize(cw, ch)
    piece("TR", R - du, R, T, T + dv):SetSize(cw, ch)
    piece("BL", L, L + du, B - dv, B):SetSize(cw, ch)
    piece("BR", R - du, R, B - dv, B):SetSize(cw, ch)
    n.TL:SetPoint("TOPLEFT", inner); n.TR:SetPoint("TOPRIGHT", inner)
    n.BL:SetPoint("BOTTOMLEFT", inner); n.BR:SetPoint("BOTTOMRIGHT", inner)
    local t = piece("T", L + du, R - du, T, T + dv); t:SetPoint("TOPLEFT", n.TL, "TOPRIGHT"); t:SetPoint("BOTTOMRIGHT", n.TR, "BOTTOMLEFT")
    t = piece("B", L + du, R - du, B - dv, B); t:SetPoint("TOPLEFT", n.BL, "TOPRIGHT"); t:SetPoint("BOTTOMRIGHT", n.BR, "BOTTOMLEFT")
    t = piece("L", L, L + du, T + dv, B - dv); t:SetPoint("TOPLEFT", n.TL, "BOTTOMLEFT"); t:SetPoint("BOTTOMRIGHT", n.BL, "TOPRIGHT")
    t = piece("R", R - du, R, T + dv, B - dv); t:SetPoint("TOPLEFT", n.TR, "BOTTOMLEFT"); t:SetPoint("BOTTOMRIGHT", n.BR, "TOPRIGHT")
end

local function nineSlice(b, atlases)
    local n, inner = b.nine, b.inner
    local function tex(key)
        local t, name = n[key], atlases[key]
        t:SetTexCoord(0, 1, 0, 1)
        t:SetHorizTile(false); t:SetVertTile(false)
        t:SetAtlas(name, true)
        if name:sub(1, 1) == "_" then t:SetHorizTile(true) end
        if name:sub(1, 1) == "!" then t:SetVertTile(true) end
        t:Show()
        return t
    end
    tex("TL"):SetPoint("TOPLEFT", inner); tex("TR"):SetPoint("TOPRIGHT", inner)
    tex("BL"):SetPoint("BOTTOMLEFT", inner); tex("BR"):SetPoint("BOTTOMRIGHT", inner)
    local t = tex("T"); t:SetPoint("TOPLEFT", n.TL, "TOPRIGHT"); t:SetPoint("TOPRIGHT", n.TR, "TOPLEFT")
    t = tex("B"); t:SetPoint("BOTTOMLEFT", n.BL, "BOTTOMRIGHT"); t:SetPoint("BOTTOMRIGHT", n.BR, "BOTTOMLEFT")
    t = tex("L"); t:SetPoint("TOPLEFT", n.TL, "BOTTOMLEFT"); t:SetPoint("BOTTOMLEFT", n.BL, "TOPLEFT")
    t = tex("R"); t:SetPoint("TOPRIGHT", n.TR, "BOTTOMRIGHT"); t:SetPoint("BOTTOMRIGHT", n.BR, "TOPRIGHT")
end

-- style: key of NINE / SLICED, "line" or "none". scale: edge size (1 = native art).
-- pad: how far the border sits outside `anchor`. color: {r,g,b} tint (white = original art).
function ns.ApplyBorder(b, anchor, style, scale, pad, color, alpha)
    for _, t in pairs(b.nine) do t:Hide(); t:ClearAllPoints() end
    for _, t in ipairs(b.lines) do t:Hide(); t:ClearAllPoints() end
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", anchor, "TOPLEFT", -pad, pad)
    b:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT", pad, -pad)
    scale = math.max(0.05, scale or 1)
    local inner = b.inner
    inner:SetScale(scale)
    inner:ClearAllPoints()
    inner:SetPoint("TOPLEFT", anchor, "TOPLEFT", -pad / scale, pad / scale)
    inner:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT", pad / scale, -pad / scale)
    local r, g, bl = 1, 1, 1
    if color then r, g, bl = color.r, color.g, color.b end
    -- a client without the art gets a plain line instead of an empty frame
    local atlas = SLICED[style] and slicedAtlas(style)
    if (NINE[style] and not hasAtlas(NINE[style].TL)) or (SLICED[style] and not atlas) then style = "line" end
    if SILVER_ON_RETAIL[style] then
        local c = ns.Media.BRONZE
        r, g, bl = r * c[1], g * c[2], bl * c[3]
    end
    if NINE[style] then
        nineSlice(b, NINE[style])
    elseif SLICED[style] then
        sliced(b, atlas, 0.25)
    elseif style == "line" then
        local px = math.max(1, scale * 2)
        local l = b.lines
        l[1]:SetPoint("TOPLEFT"); l[1]:SetPoint("TOPRIGHT"); l[1]:SetHeight(px)
        l[2]:SetPoint("BOTTOMLEFT"); l[2]:SetPoint("BOTTOMRIGHT"); l[2]:SetHeight(px)
        l[3]:SetPoint("TOPLEFT"); l[3]:SetPoint("BOTTOMLEFT"); l[3]:SetWidth(px)
        l[4]:SetPoint("TOPRIGHT"); l[4]:SetPoint("BOTTOMRIGHT"); l[4]:SetWidth(px)
        if not color or (r == 1 and g == 1 and bl == 1) then r, g, bl = 0.62, 0.47, 0.25 end
        for _, t in ipairs(l) do t:SetColorTexture(r, g, bl, 1); t:Show() end
    end
    for _, t in pairs(b.nine) do t:SetVertexColor(r, g, bl) end
    b:SetAlpha(alpha or 1)
    b:SetShown(style ~= "none")
end

