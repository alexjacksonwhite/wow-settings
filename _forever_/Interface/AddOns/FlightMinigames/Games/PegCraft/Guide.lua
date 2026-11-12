local _, ns = ...
-- Peg'gul's guide: a short book in the menus' dress. A marble board with a row of chapter tabs
-- along its top; each chapter a few pages, each page a heading over bronze trim, a lead paragraph,
-- then rows (a peg, an icon or a class beside a few lines), pictures drawn from the game's own art,
-- and a tip set in a dark band. The pager along the foot names the pages either side. Every number
-- in it comes from the game's own tables.

local AP = ns.PegCraft
local Game, K = AP.Game, AP.K
local Widgets, Media, L = ns.Widgets, ns.Media, ns.L

local Guide = {}
AP.Guide = Guide

local BOARD_W, BOARD_H = 408, 428
local PAD = 24                    -- the words stand this far in from the board's edges
local TEXT_W = BOARD_W - 2 * PAD
local TOP = 90                    -- a page's blocks start this far down the board
local FOOT = 58                   -- ...and end this far above its foot (the pager and Back)
local TAB, TAB_STEP = 26, 40      -- the chapter tabs: their size, and how far apart
local ART = 28                    -- a row's picture
local ART_GAP = 10                -- ...and the gap between it and the row's words
local ICON = "Interface\\Icons\\"
local PORTRAIT_MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local BASE_RGB, MULT_RGB = { 0.3, 0.72, 1 }, { 1, 0.42, 0.38 }
local BODY_RGB, LEAD_RGB = { 0.86, 0.85, 0.82 }, { 0.96, 0.93, 0.86 }
local BRONZE, BRONZE_LIT = { 0.62, 0.47, 0.25 }, { 0.86, 0.66, 0.3 }
local RARITY_HEX = {
    common = "|cffffffff", uncommon = "|cff1eff00", rare = "|cff0070dd", epic = "|cffa335ee",
    legendary = "|cffff8000",
}
local RARITIES = { "common", "uncommon", "rare", "epic", "legendary" }

-- Text ------------------------------------------------------------------------------

-- a number as the buffs write it: whole numbers grouped, others to two places (1.5, not 1)
local function Num(x)
    x = math.floor(x * 100 + 0.5) / 100
    if x % 1 == 0 then return ns.FormatNumber(x) end
    return (("%.2f"):format(x):gsub("0$", ""))
end

-- `text` with its %s filled, its numbers tinted (Base blue, Mult red) and its keywords green.
local function Fill(text, ...)
    if select("#", ...) > 0 then
        local ok, out = pcall(string.format, text, ...)
        if ok then text = out end
    end
    return AP.KeywordText(AP.Tint(text))
end
local function T(key, ...) return Fill(L[key], ...) end

local function Words(parent, size, rgb, width)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFontObject(Media.Font(size, "white"))
    fs:SetTextColor(rgb[1], rgb[2], rgb[3])
    fs:SetJustifyH("LEFT")
    fs:SetJustifyV("TOP")
    if width then fs:SetWidth(width) end
    return fs
end

local function Height(fs) return math.ceil(fs:GetStringHeight()) end

-- Pictures beside a row ---------------------------------------------------------------

-- A peg as the board shows it: its gem cut round in its socket (an enhancement's own metal),
-- a soft glow of its colour behind, an enchantment's ring round it.
local function Peg(f, size, kind, mod, enchant)
    local c = K.COLORS[kind] or K.COLORS.blue
    local glow = f:CreateTexture(nil, "BACKGROUND", nil, 2)
    glow:SetTexture(Media.Tex("glow"))
    glow:SetBlendMode("ADD")
    glow:SetVertexColor(c[1], c[2], c[3])
    glow:SetAlpha(kind == "blue" and 0.35 or 0.6)
    glow:SetSize(size * 1.7, size * 1.7)
    glow:SetPoint("CENTER")
    local gem = f:CreateTexture(nil, "ARTWORK")
    local face = K.MOD_GEM[mod] or K.MOD_FACE[mod] and K.MOD_ICONS[mod] or K.GEMS[kind]
    gem:SetTexture(ICON .. face)
    if K.MOD_GEM[mod] then
        -- a tinted gem face: its own colours go, the enhancement's take their place
        local t = K.MOD_GLOW[mod]
        gem:SetDesaturated(true)
        gem:SetVertexColor(t[1], t[2], t[3])
    end
    gem:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    gem:SetSize(size * 0.76, size * 0.76)
    gem:SetPoint("CENTER")
    local mask = f:CreateMaskTexture()
    mask:SetTexture(PORTRAIT_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(gem)
    gem:AddMaskTexture(mask)
    if mod == "glass" then gem:SetAlpha(K.GLASS_ALPHA) end
    local socket = f:CreateTexture(nil, "OVERLAY")
    socket:SetTexture(Media.Tex("pegs/" .. ((mod and (K.MOD_SET[mod] or not K.MOD_FACE[mod])) and "socket_" .. mod or "socket")))
    socket:SetSize(size, size)
    socket:SetPoint("CENTER")
    if enchant then
        local e = K.ENCHANT_COLORS[enchant]
        local ring = f:CreateTexture(nil, "OVERLAY", nil, 2)
        ring:SetTexture(Media.Tex("ring"))
        ring:SetBlendMode("ADD")
        ring:SetVertexColor(e[1], e[2], e[3])
        ring:SetSize(size * 1.25, size * 1.25)
        ring:SetPoint("CENTER")
    end
    -- the Colorblind option's letters
    local letter, tag = K.CB_KIND[kind], enchant and K.CB_ENCH[enchant]
    local on = ns.db.pegColorblind and true or false
    if letter then
        local fs = K.MakeMark(f, math.max(10, math.floor(size * 0.6)), "THICKOUTLINE")
        fs:SetText(letter); fs:SetPoint("CENTER"); fs:SetShown(on)
        K.GuideMarks[#K.GuideMarks + 1] = fs
    end
    if tag then
        local fs = K.MakeMark(f, math.max(9, math.floor(size * 0.45)), "OUTLINE")
        fs:SetText(tag); fs:SetPoint("CENTER", size * 0.42, size * 0.34); fs:SetShown(on)
        K.GuideMarks[#K.GuideMarks + 1] = fs
    end
end

-- An icon in an action button's bronze frame.
local function Icon(f, size, path)
    local holder = CreateFrame("Frame", nil, f)
    holder:SetSize(size, size)
    holder:SetPoint("CENTER")
    Widgets.ActionArt(holder, size, true)
    holder.icon:SetTexture(path)
    Widgets.ActionFilled(holder, true)
    return holder
end

-- A dark medallion with a gold rim and `text` (a number, a sign) in `rgb`.
local function Badge(f, size, text, rgb, textSize)
    local back = f:CreateTexture(nil, "BACKGROUND", nil, 1)
    back:SetTexture(PORTRAIT_MASK)
    back:SetVertexColor(0.03, 0.025, 0.02, 0.95)
    back:SetSize(size, size)
    back:SetPoint("CENTER")
    local rim = f:CreateTexture(nil, "ARTWORK")
    rim:SetTexture(Media.Tex("ring"))
    rim:SetVertexColor(BRONZE_LIT[1], BRONZE_LIT[2], BRONZE_LIT[3])
    rim:SetSize(size + 4, size + 4)
    rim:SetPoint("CENTER")
    local label = f:CreateFontString(nil, "OVERLAY")
    label:SetFontObject(Media.Font(textSize or 14, "white"))
    label:SetTextColor(rgb[1], rgb[2], rgb[3])
    label:SetPoint("CENTER", 0, 0)
    label:SetText(text)
end

-- A row's picture, from its spec: { peg, mod, enchant }, { icon }, { tex }, { buff }, { class },
-- { num }, { glyph, rgb } or { value } (a number set in a dark plate, the art column widened).
local function Art(f, spec)
    if spec.peg then Peg(f, ART - 2, spec.peg, spec.mod, spec.enchant)
    elseif spec.icon then Icon(f, ART - 4, spec.icon)
    elseif spec.buff then Icon(f, ART - 4, AP.BuffTex(spec.buff))
    elseif spec.tex then
        local t = f:CreateTexture(nil, "ARTWORK")
        t:SetTexture(spec.tex)
        t:SetSize(ART - 8, ART - 8)
        t:SetPoint("CENTER")
    elseif spec.class then
        local holder = Icon(f, ART - 4, "")
        AP.SetClassIcon(holder.icon, AP.MASTERS[spec.class], 0.04)
    elseif spec.num then Badge(f, ART - 6, spec.num, K.GOLD, 13)
    elseif spec.glyph then Badge(f, ART - 6, spec.glyph, spec.rgb, 15)
    elseif spec.value then
        local plate = f:CreateTexture(nil, "BACKGROUND", nil, 1)
        plate:SetColorTexture(0, 0, 0, 0.45)
        plate:SetAllPoints()
        local v = f:CreateFontString(nil, "OVERLAY")
        v:SetFontObject(Media.Font(13, "white"))
        v:SetTextColor(BASE_RGB[1], BASE_RGB[2], BASE_RGB[3])
        v:SetPoint("CENTER")
        v:SetText(spec.value)
    end
end

-- Blocks ---------------------------------------------------------------------------------
-- Each draws onto page `f` from `y` (down from its top) and says where the next one starts.

local Block = {}

function Block.lead(f, y, b)
    local fs = Words(f, 12, LEAD_RGB, TEXT_W)
    fs:SetSpacing(3)
    fs:SetPoint("TOPLEFT", 0, -y)
    fs:SetText(b.text)
    return y + Height(fs) + 12
end

function Block.text(f, y, b)
    local fs = Words(f, 11, BODY_RGB, TEXT_W)
    fs:SetSpacing(2)
    fs:SetPoint("TOPLEFT", 0, -y)
    fs:SetText(b.text)
    return y + Height(fs) + 10
end

-- a small heading: gold words, a bronze line running on from them to the page's right edge
function Block.head(f, y, b)
    local fs = Words(f, 13, K.GOLD)
    fs:SetPoint("TOPLEFT", 0, -y)
    fs:SetText(b.text)
    local line = f:CreateTexture(nil, "ARTWORK")
    Media.Gradient(line, "HORIZONTAL", { BRONZE_LIT[1], BRONZE_LIT[2], BRONZE_LIT[3], 0.8 }, { BRONZE[1], BRONZE[2], BRONZE[3], 0 })
    line:SetHeight(1)
    line:SetPoint("LEFT", fs, "RIGHT", 8, 0)
    line:SetPoint("RIGHT", f, "LEFT", TEXT_W, 0)
    return y + Height(fs) + 8
end

-- rows: a picture, a title (gold unless coloured) and a line or two under it
function Block.rows(f, y, b)
    local artW = b.wide and 46 or ART
    local left = artW + ART_GAP
    for _, r in ipairs(b.rows) do
        local holder = CreateFrame("Frame", nil, f)
        holder:SetSize(artW, ART)
        holder:SetPoint("TOPLEFT", 0, -y)
        if r.art then Art(holder, r.art) end
        local title = Words(f, 12, K.GOLD, TEXT_W - left)
        title:SetText(r.title or "")
        local text = Words(f, 11, BODY_RGB, TEXT_W - left)
        text:SetSpacing(2)
        text:SetText(r.text or "")
        local h = Height(title) + (r.text and (3 + Height(text)) or 0)
        -- a short row sits level with its picture's middle
        local top = y + math.max(0, (ART - h) / 2)
        title:SetPoint("TOPLEFT", left, -top)
        text:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -3)
        y = y + math.max(ART, h) + (b.gap or 8)
    end
    return y + 2
end

-- a two-column table: names in gold, what they mean beside them
function Block.table(f, y, b)
    local nameW = b.nameW or 98
    for _, r in ipairs(b.rows) do
        local name = Words(f, 11, K.GOLD, nameW)
        name:SetPoint("TOPLEFT", 0, -y)
        name:SetText(r[1])
        local text = Words(f, 11, BODY_RGB, TEXT_W - nameW)
        text:SetPoint("TOPLEFT", nameW, -y)
        text:SetText(r[2])
        y = y + math.max(Height(name), Height(text)) + 4
    end
    return y + 6
end

-- a tip: its words in a dark band, a bronze bar down its left edge
function Block.note(f, y, b)
    local fs = Words(f, 11, BODY_RGB, TEXT_W - 22)
    fs:SetSpacing(2)
    fs:SetPoint("TOPLEFT", 14, -(y + 8))
    fs:SetText("|cffffd100" .. L[b.label or "AP_G_TIP"] .. ":|r  " .. b.text)
    local h = Height(fs) + 16
    local band = f:CreateTexture(nil, "BACKGROUND", nil, 1)
    Media.Gradient(band, "HORIZONTAL", { 0, 0, 0, 0.5 }, { 0, 0, 0, 0.15 })
    band:SetPoint("TOPLEFT", 0, -y)
    band:SetSize(TEXT_W, h)
    local bar = f:CreateTexture(nil, "BACKGROUND", nil, 2)
    Media.Gradient(bar, "VERTICAL", { BRONZE[1], BRONZE[2], BRONZE[3], 0.6 }, { BRONZE_LIT[1], BRONZE_LIT[2], BRONZE_LIT[3], 1 })
    bar:SetPoint("TOPLEFT", 0, -y)
    bar:SetSize(2, h)
    return y + h + 10
end

-- a picture of the game: `draw(holder, width)`, `h` tall
function Block.figure(f, y, b)
    local holder = CreateFrame("Frame", nil, f)
    holder:SetPoint("TOPLEFT", 0, -y)
    holder:SetSize(TEXT_W, b.h)
    b.draw(holder, TEXT_W)
    return y + b.h + 12
end

-- Figures --------------------------------------------------------------------------------

-- A sunk dark panel the figure sits in.
local function Panel(f, x, y, w, h)
    local p = f:CreateTexture(nil, "BACKGROUND", nil, 0)
    p:SetColorTexture(0.015, 0.012, 0.02, 0.7)
    p:SetPoint("TOPLEFT", x, -y)
    p:SetSize(w, h)
    for _, e in ipairs({ { "TOPLEFT", "TOPRIGHT", 0.55 }, { "BOTTOMLEFT", "BOTTOMRIGHT", 0.25 } }) do
        local edge = f:CreateTexture(nil, "BACKGROUND", nil, 1)
        edge:SetColorTexture(BRONZE[1], BRONZE[2], BRONZE[3], e[3])
        edge:SetPoint(e[1], p, e[1])
        edge:SetPoint(e[2], p, e[2])
        edge:SetHeight(1)
    end
    return p
end

local function Label(f, size, rgb, text, point, x, y, rel)
    local fs = f:CreateFontString(nil, "OVERLAY")
    fs:SetFontObject(Media.Font(size, "white"))
    fs:SetTextColor(rgb[1], rgb[2], rgb[3])
    fs:SetPoint(point, rel or f, rel and point or "TOPLEFT", x, y)
    fs:SetText(text)
    return fs
end

-- A peg on a figure, centred at x, y (down from the top).
local function PegAt(f, x, y, size, kind, mod, enchant)
    local holder = CreateFrame("Frame", nil, f)
    holder:SetSize(size, size)
    holder:SetPoint("CENTER", f, "TOPLEFT", x, -y)
    Peg(holder, size, kind, mod, enchant)
    return holder
end

-- A slice of a board: the cannon's orb above, its dotted flight curving down onto a legendary
-- in an arc of pegs, the struck one lit.
local function DrawBoard(f, w)
    Panel(f, 0, 0, w, 60)
    local pegs = { "blue", "blue", "orange", "blue", "green", "blue", "orange", "blue", "purple", "blue", "orange", "blue", "blue" }
    local n = #pegs
    local hitAt = 7
    local hitX, hitY
    for i, kind in ipairs(pegs) do
        local t = (i - 1) / (n - 1)
        local x = 22 + t * (w - 44)
        local y = 45 - math.sin(t * math.pi) * 13
        PegAt(f, x, y, 18, kind)
        if i == hitAt then hitX, hitY = x, y end
    end
    -- the lit legendary: a bright flash over it
    local flash = f:CreateTexture(nil, "OVERLAY", nil, 3)
    flash:SetTexture(Media.Tex("glow"))
    flash:SetBlendMode("ADD")
    flash:SetVertexColor(1, 0.75, 0.3)
    flash:SetSize(46, 46)
    flash:SetPoint("CENTER", f, "TOPLEFT", hitX, -hitY)
    -- the orb, and its dotted path from the cannon's mouth down to the peg
    local ox, oy = w / 2 - 70, 6
    for k = 1, 9 do
        local t = k / 10
        local x = ox + (hitX - ox) * t
        local y = oy + (hitY - 10 - oy) * t * t
        local dot = f:CreateTexture(nil, "OVERLAY")
        dot:SetColorTexture(1, 1, 1, 0.85 * (1 - t * 0.6))
        dot:SetSize(2, 2)
        dot:SetPoint("CENTER", f, "TOPLEFT", x, -y)
    end
    local orb = f:CreateTexture(nil, "OVERLAY", nil, 4)
    orb:SetTexture(Media.Tex("pegs/ball"))
    orb:SetSize(14, 14)
    orb:SetPoint("CENTER", f, "TOPLEFT", hitX - 3, -(hitY - 13))
end

-- The score bar along the top of the board: part filled, its four marks, the first two pale (within
-- reach), the last two gold (aspirational), an orb over each.
local function DrawScoreBar(f, w)
    local barW, barH, y = w - 24, 8, 22
    local groove = f:CreateTexture(nil, "BORDER", nil, 0)
    groove:SetColorTexture(0.05, 0.03, 0.07, 1)
    groove:SetPoint("TOPLEFT", 12, -y)
    groove:SetSize(barW, barH)
    local fill = f:CreateTexture(nil, "BORDER", nil, 2)
    fill:SetTexture("Interface\\TargetingFrame\\UI-StatusBar")
    fill:SetVertexColor(0.58, 0.0, 0.55)
    fill:SetPoint("TOPLEFT", groove, "TOPLEFT")
    fill:SetSize(math.floor(barW * 0.42), barH)
    local pale = { 0.9, 0.93, 1 }
    for i, at in ipairs({ 0.13, 0.28, 0.62, 1 }) do
        local c = i <= 2 and pale or K.GOLD
        local x = 12 + math.floor(barW * at) - (i == 4 and 2 or 0)
        local tick = f:CreateTexture(nil, "BORDER", nil, 5)
        tick:SetColorTexture(c[1], c[2], c[3], 1)
        tick:SetSize(2, barH + 4)
        tick:SetPoint("CENTER", f, "TOPLEFT", x, -(y + barH / 2))
        local glow = f:CreateTexture(nil, "BORDER", nil, 4)
        glow:SetTexture(Media.Tex("glow"))
        glow:SetBlendMode("ADD")
        glow:SetVertexColor(c[1], c[2], c[3])
        glow:SetAlpha(0.6)
        glow:SetSize(20, 20)
        glow:SetPoint("CENTER", tick, "CENTER")
        local orb = f:CreateTexture(nil, "ARTWORK")
        orb:SetTexture(Media.Tex("pegs/ball"))
        orb:SetSize(11, 11)
        orb:SetPoint("BOTTOM", tick, "TOP", 0, 3)
    end
    Label(f, 10, pale, L.AP_G_BAR_SURVIVE, "TOP", 12 + barW * 0.205, -(y + barH + 6))
    Label(f, 10, K.GOLD, L.AP_G_BAR_ASPIRE, "TOP", 12 + barW * 0.81, -(y + barH + 6))
end

-- A boxed number: dark, edged in `rgb`, its word above it.
local function NumberBox(f, x, w, rgb, word, value)
    local box = f:CreateTexture(nil, "BORDER")
    Media.Gradient(box, "VERTICAL", { rgb[1] * 0.12, rgb[2] * 0.12, rgb[3] * 0.12, 0.95 }, { rgb[1] * 0.3, rgb[2] * 0.3, rgb[3] * 0.3, 0.95 })
    box:SetPoint("TOPLEFT", x, -16)
    box:SetSize(w, 30)
    for _, e in ipairs({ "TOP", "BOTTOM" }) do
        local line = f:CreateTexture(nil, "ARTWORK")
        line:SetColorTexture(rgb[1], rgb[2], rgb[3], e == "TOP" and 0.9 or 0.5)
        line:SetPoint(e .. "LEFT", box, e .. "LEFT")
        line:SetPoint(e .. "RIGHT", box, e .. "RIGHT")
        line:SetHeight(1)
    end
    Label(f, 10, rgb, word, "BOTTOM", 0, 2, box):SetPoint("BOTTOM", box, "TOP", 0, 2)
    local v = Label(f, 16, { 1, 1, 1 }, value, "CENTER", 0, 0, box)
    v:SetTextColor(rgb[1] * 0.4 + 0.6, rgb[2] * 0.4 + 0.6, rgb[3] * 0.4 + 0.6)
end

-- Base x Mult = score, as the counter on the top plate shows it.
local function DrawEquation(f, w)
    local boxW = 92
    local x0 = (w - (boxW * 2 + 26 * 2 + 92)) / 2
    NumberBox(f, x0, boxW, BASE_RGB, L.AP_G_BASE, "120")
    Label(f, 18, MULT_RGB, "x", "CENTER", x0 + boxW + 13, -31)
    NumberBox(f, x0 + boxW + 26, boxW, MULT_RGB, L.AP_G_MULT, "6")
    Label(f, 18, BODY_RGB, "=", "CENTER", x0 + boxW * 2 + 39, -31)
    Label(f, 20, K.GOLD, "720", "LEFT", x0 + boxW * 2 + 54, -31)
end

-- The board multiplier: a track from x1, a step at each share of the legendaries lit.
local function DrawMultiplier(f, w)
    local steps = {}
    for _, m in ipairs(Game.MULTIPLIERS) do steps[#steps + 1] = m end
    table.sort(steps, function(a, b) return a[1] < b[1] end)
    local trackW, y = w - 40, 22
    local track = f:CreateTexture(nil, "BORDER")
    Media.Gradient(track, "HORIZONTAL", { 0.35, 0.18, 0.02, 1 }, { 1, 0.5, 0, 1 })
    track:SetPoint("TOPLEFT", 20, -y)
    track:SetSize(trackW, 4)
    Label(f, 12, BODY_RGB, "x1", "RIGHT", 16, -(y + 2))
    for _, m in ipairs(steps) do
        local x = 20 + trackW * m[1]
        local gem = CreateFrame("Frame", nil, f)
        gem:SetSize(16, 16)
        gem:SetPoint("CENTER", f, "TOPLEFT", x, -(y + 2))
        Peg(gem, 16, "orange")
        Label(f, 13, MULT_RGB, "x" .. m[2], "BOTTOM", x, -(y - 9))
        Label(f, 9, BODY_RGB, L.AP_G_LEG_STEP:format(math.floor(m[1] * 100 + 0.5)), "TOP", x, -(y + 13))
    end
end

-- The bonus buckets Power Infusion opens: their Base, the middle the best.
local function DrawFeverBuckets(f, w)
    local list = Game.FEVER_BUCKETS
    local best = 0
    for _, v in ipairs(list) do best = math.max(best, v) end
    local slot = (w - 20) / #list
    for i, v in ipairs(list) do
        local h = 10 + 22 * v / best
        local x = 10 + (i - 1) * slot + 4
        local cup = f:CreateTexture(nil, "BORDER")
        Media.Gradient(cup, "VERTICAL", { 0.12, 0.08, 0.03, 1 }, { 0.5, 0.36, 0.16, 1 })
        cup:SetPoint("BOTTOMLEFT", f, "TOPLEFT", x, -44)
        cup:SetSize(slot - 8, h)
        local rim = f:CreateTexture(nil, "ARTWORK")
        rim:SetColorTexture(BRONZE_LIT[1], BRONZE_LIT[2], BRONZE_LIT[3], 1)
        rim:SetPoint("BOTTOMLEFT", cup, "TOPLEFT")
        rim:SetPoint("BOTTOMRIGHT", cup, "TOPRIGHT")
        rim:SetHeight(2)
        Label(f, 12, BASE_RGB, "+" .. v, "BOTTOM", 0, 3, cup):SetPoint("BOTTOM", rim, "TOP", 0, 3)
    end
end

-- A buff's card as the offer shows it: icon, name in its rarity's colour, school, its three lines.
local function DrawCard(key)
    return function(f, w)
        local b = Game.BUFF_BY_KEY[key]
        Panel(f, 0, 0, w, 78)
        local holder = CreateFrame("Frame", nil, f)
        holder:SetSize(32, 32)
        holder:SetPoint("TOPLEFT", 10, -10)
        Icon(holder, 32, AP.BuffTex(key))
        local name = Words(f, 12, { 1, 1, 1 })
        name:SetPoint("TOPLEFT", 52, -9)
        name:SetText((RARITY_HEX[b.rarity] or "") .. (L["AP_B_" .. key:upper()] or key) .. "|r")
        local school = Words(f, 10, { 0.62, 0.62, 0.62 })
        school:SetPoint("LEFT", name, "RIGHT", 8, 0)
        local s = Game.SCHOOL[key]
        school:SetText(s and L["AP_SCHOOL_" .. s:upper()] or "")
        local desc = Words(f, 11, { 1, 1, 1 }, w - 62)
        desc:SetSpacing(2)
        desc:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, -4)
        desc:SetText((AP.BuffDesc(key):gsub("\n\n", "\n")))
    end
end

-- The rarities in a row, each in its colour.
local function DrawRarities(f, w)
    local words = {}
    for _, r in ipairs(RARITIES) do words[#words + 1] = RARITY_HEX[r] .. L["AP_RARITY_" .. r:upper()] .. "|r" end
    local fs = Words(f, 12, { 1, 1, 1 })
    fs:SetPoint("TOP", f, "TOP", 0, -2)
    fs:SetJustifyH("CENTER")
    fs:SetText(table.concat(words, "  |cff6a5a40›|r  "))
end

-- What each rarity sells for, in orbs.
local function DrawPrices(f, w)
    local slot = w / #RARITIES
    for i, r in ipairs(RARITIES) do
        local x = (i - 0.5) * slot
        Label(f, 10, { 1, 1, 1 }, RARITY_HEX[r] .. L["AP_RARITY_" .. r:upper()] .. "|r", "TOP", x, -2)
        local orb = f:CreateTexture(nil, "ARTWORK")
        orb:SetTexture(Media.Tex("pegs/ball"))
        orb:SetSize(12, 12)
        orb:SetPoint("TOPRIGHT", f, "TOPLEFT", x - 1, -18)
        Label(f, 13, { 1, 1, 1 }, Num(Game.SELL[r]), "TOPLEFT", x + 3, -17)
    end
end

-- A school's ladder, one rung a rarity: each rung's icon framed in its colour, its name under it,
-- arrows climbing between them.
local function DrawLadder(keys)
    return function(f, w)
        Panel(f, 0, 0, w, 80)
        local slot = w / #keys
        for i, key in ipairs(keys) do
            local b = Game.BUFF_BY_KEY[key]
            local x = (i - 0.5) * slot
            local holder = CreateFrame("Frame", nil, f)
            holder:SetSize(30, 30)
            holder:SetPoint("CENTER", f, "TOPLEFT", x, -24)
            Icon(holder, 30, AP.BuffTex(key))
            local name = Words(f, 9, { 1, 1, 1 }, slot - 4)
            name:SetJustifyH("CENTER")
            name:SetPoint("TOP", f, "TOPLEFT", x, -44)
            name:SetText((RARITY_HEX[b.rarity] or "") .. (L["AP_B_" .. key:upper()] or key) .. "|r")
            if i < #keys then
                Label(f, 14, BRONZE_LIT, "›", "CENTER", x + slot / 2, -24)
            end
        end
    end
end

-- The chapters --------------------------------------------------------------------------------
-- Each chapter: its title key, its tab's icon, and its pages, each { title key, blocks }.

local SCHOOL_ORDER = { "weapon", "armour", "spell", "enchanting", "tradegoods", "marksmanship", "extraattacks",
    "strike", "explode", "goblin", "forms", "growth", "holy", "worldbuffs", "consumables", "active" }

local function Rows(list, opts)
    local b = { "rows", rows = list }
    for k, v in pairs(opts or {}) do b[k] = v end
    return b
end

local function Chapters()
    local cr, fi, mo = Game:EnchantValues()
    local enhanceRows = function(kinds)
        local rows = {}
        for _, k in ipairs(kinds) do
            rows[#rows + 1] = { art = { peg = K.MOD_FACE[k] and "blue" or "green", mod = k }, title = L["AP_KW_" .. k:upper()], text = AP.RuneTip(k) }
        end
        return rows
    end
    local classRows = function(keys)
        local rows = {}
        for _, key in ipairs(keys) do
            local m = AP.MASTERS[key]
            local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[m.class]
            local hex = c and ("|cff%02x%02x%02x"):format(c.r * 255, c.g * 255, c.b * 255) or "|cffffffff"
            rows[#rows + 1] = { art = { class = key }, title = hex .. L[m.name] .. "|r   |cffffd100" .. L[m.power] .. "|r", text = Fill(L[m.desc]) }
        end
        return rows
    end
    local kw = function(k, n) return "|cff1eff00" .. L["AP_KW_" .. k:upper()] .. (n or "") .. "|r" end
    local schools = {}
    for _, s in ipairs(SCHOOL_ORDER) do schools[#schools + 1] = { L["AP_SCHOOL_" .. s:upper()], T("AP_G_SCHOOL_" .. s:upper()) } end
    local bridges = {}
    for _, key in ipairs({ "echoblast", "runeecho", "strikeforms", "strikeblast", "echogrowth", "sealrune" }) do
        local pair, b = Game.BRIDGES[key], Game.BUFF_BY_KEY[key]
        if pair and b then
            bridges[#bridges + 1] = { art = { buff = key }, title = RARITY_HEX[b.rarity] .. L["AP_B_" .. key:upper()] .. "|r",
                text = L["AP_SCHOOL_" .. pair[1]:upper()] .. "  |cffd8a84c+|r  " .. L["AP_SCHOOL_" .. pair[2]:upper()] }
        end
    end
    local S = Game.STYLE
    return {
        { "AP_G_CH_BASICS", ICON .. "INV_Misc_Book_09", {
            { "AP_G_FIRST", {
                { "lead", text = T("AP_G_FIRST_LEAD") },
                { "figure", h = 60, draw = DrawBoard },
                Rows({
                    { art = { num = "1" }, title = L.AP_G_AIM, text = T("AP_G_AIM_TEXT") },
                    { art = { num = "2" }, title = L.AP_G_FIRE, text = T("AP_G_FIRE_TEXT") },
                    { art = { num = "3" }, title = L.AP_G_CLEAR, text = T("AP_G_CLEAR_TEXT") },
                }, { gap = 2 }),
                { "note", text = T("AP_G_FIRST_NOTE") },
            } },
            { "AP_G_RUN", {
                { "lead", text = T("AP_G_RUN_LEAD", Game.MAX_BOARDS) },
                Rows({
                    { art = { icon = ICON .. "INV_Misc_Map_01" }, title = L.AP_G_BOARDS:format(Game.MAX_BOARDS), text = T("AP_G_BOARDS_TEXT") },
                    { art = { tex = Media.Tex("pegs/ball") }, title = L.AP_G_LIVES, text = T("AP_G_LIVES_TEXT", Game.BALLS) },
                    { art = { buff = "bloodfury" }, title = L.AP_G_PICK, text = T("AP_G_PICK_TEXT") },
                    { art = { icon = ICON .. "INV_Misc_Coin_01" }, title = L.AP_G_RECORD, text = T("AP_G_RECORD_TEXT", Num(Game.RUN_ORB_BONUS)) },
                }),
                { "note", text = T("AP_G_RUN_NOTE") },
            } },
            { "AP_G_ORBS", {
                { "lead", text = T("AP_G_ORBS_LEAD") },
                Rows({
                    { art = { tex = Media.Tex("pegs/ball") }, title = L.AP_G_FRESH, text = T("AP_G_FRESH_TEXT", Game.REFILL[1][2], Game.MAX_ORBS) },
                    { art = { icon = ICON .. "INV_Misc_Bag_08" }, title = L.AP_G_CATCH, text = T("AP_G_CATCH_TEXT") },
                    { art = { icon = ICON .. "INV_Misc_Coin_02" }, title = L.AP_G_BAR, text = T("AP_G_BAR_TEXT") },
                }),
                { "figure", h = 48, draw = DrawScoreBar },
                { "note", text = T("AP_G_ORBS_NOTE") },
            } },
        } },
        { "AP_G_CH_SCORING", ICON .. "INV_Misc_Coin_02", {
            { "AP_G_SCORE", {
                { "lead", text = T("AP_G_SCORE_LEAD") },
                { "figure", h = 50, draw = DrawEquation },
                Rows({
                    { art = { glyph = "+", rgb = BASE_RGB }, title = "|cff4db8ff" .. L.AP_G_BASE .. "|r", text = T("AP_G_BASE_TEXT") },
                    { art = { glyph = "+", rgb = MULT_RGB }, title = "|cffff6b61" .. L.AP_G_MULT .. "|r", text = T("AP_G_MULT_TEXT") },
                    { art = { glyph = "x", rgb = MULT_RGB }, title = "|cffff6b61" .. L.AP_G_X .. "|r", text = T("AP_G_X_TEXT") },
                }, { gap = 6 }),
            } },
            { "AP_G_LEG", {
                { "lead", text = T("AP_G_LEG_LEAD") },
                { "figure", h = 46, draw = DrawMultiplier },
                { "text", text = T("AP_G_LEG_TEXT") },
                { "head", text = L.AP_G_FEVER },
                { "text", text = T("AP_G_FEVER_TEXT", Game.FEVER) },
                { "figure", h = 46, draw = DrawFeverBuckets },
            } },
            { "AP_G_TRICKS", {
                { "lead", text = T("AP_G_TRICKS_LEAD") },
                Rows({
                    { art = { value = "+" .. S.long }, title = L.AP_STYLE_LONG:gsub("!", ""), text = T("AP_G_LONG_TEXT") },
                    { art = { value = "+" .. S.doublelong }, title = L.AP_STYLE_DOUBLELONG:gsub("!", ""), text = T("AP_G_DOUBLELONG_TEXT") },
                    { art = { value = "+" .. S.superlong }, title = L.AP_STYLE_SUPERLONG:gsub("!", ""), text = T("AP_G_SUPERLONG_TEXT") },
                    { art = { value = "+" .. S.wall }, title = L.AP_STYLE_WALL:gsub("!", ""), text = T("AP_G_WALL_TEXT") },
                }, { wide = true, gap = 6 }),
            } },
            { "AP_G_TRICKS2", {
                { "lead", text = T("AP_G_TRICKS2_LEAD") },
                Rows({
                    { art = { value = "+" .. S.attack }, title = L.AP_STYLE_ATTACK:gsub("!", ""), text = T("AP_G_ATTACK_TEXT", Game.ATTACK_MIN, Game.ATTACK_SHARE * 100) },
                    { art = { value = "+" .. S.kick }, title = L.AP_STYLE_KICK:gsub("!", ""), text = T("AP_G_KICK_TEXT") },
                    { art = { value = "+" .. S.double }, title = L.AP_STYLE_DOUBLE:gsub("!", ""), text = T("AP_G_DOUBLE_TEXT") },
                    { art = { value = "+" .. S.triple }, title = L.AP_STYLE_TRIPLE:gsub("!", ""), text = T("AP_G_TRIPLE_TEXT") },
                    { art = { value = "+" .. S.lucky }, title = L.AP_STYLE_LUCKY:gsub("!", ""), text = T("AP_G_LUCKY_TEXT") },
                }, { wide = true, gap = 6 }),
            } },
            { "AP_G_SHAPES", {
                { "lead", text = T("AP_G_SHAPES_LEAD") },
                Rows({
                    { art = { peg = "orange" }, title = L.AP_KW_LEGENDARYSHOT, text = T("AP_G_SHAPE_LEGENDARY") },
                    { art = { icon = ICON .. "Ability_Warrior_ShieldWall" }, title = L.AP_KW_WALLSHOT, text = T("AP_G_SHAPE_WALL") },
                    { art = { icon = ICON .. "Spell_Fire_SelfDestruct" }, title = L.AP_KW_BIGSHOT, text = T("AP_G_SHAPE_BIG", Game.BIG_SHOT) },
                    { art = { peg = "purple" }, title = L.AP_KW_EPICSHOT, text = T("AP_G_SHAPE_EPIC") },
                    { art = { icon = ICON .. "INV_Misc_Bag_08" }, title = L.AP_KW_CATCH, text = T("AP_G_SHAPE_CATCH") },
                }, { gap = 6 }),
            } },
        } },
        { "AP_G_CH_PEGS", ICON .. K.GEMS.orange, {
            { "AP_G_KINDS", {
                { "lead", text = T("AP_G_KINDS_LEAD") },
                Rows({
                    { art = { peg = "orange" }, title = RARITY_HEX.legendary .. L.AP_RARITY_LEGENDARY .. "|r", text = T("AP_G_KIND_ORANGE", Game.POINTS.orange) },
                    { art = { peg = "purple" }, title = RARITY_HEX.epic .. L.AP_RARITY_EPIC .. "|r", text = T("AP_G_KIND_PURPLE", Game.POINTS.purple) },
                    { art = { peg = "green" }, title = RARITY_HEX.rare .. L.AP_RARITY_RARE .. "|r", text = T("AP_G_KIND_GREEN", Game.POINTS.green) },
                    { art = { peg = "blue" }, title = RARITY_HEX.uncommon .. L.AP_RARITY_UNCOMMON .. "|r", text = T("AP_G_KIND_BLUE", Game.POINTS.blue) },
                }, { gap = 6 }),
                { "note", text = T("AP_G_KINDS_NOTE") },
            } },
            { "AP_G_ENCHANT", {
                { "lead", text = T("AP_G_ENCHANT_LEAD") },
                Rows({
                    { art = { peg = "blue", enchant = "crusader" }, title = L.AP_ENCH_CRUSADER, text = T("AP_G_CRUSADER_TEXT", Num(cr)) },
                    { art = { peg = "blue", enchant = "fiery" }, title = L.AP_ENCH_FIERY, text = T("AP_G_FIERY_TEXT", Num(fi)) },
                    { art = { peg = "blue", enchant = "mongoose" }, title = L.AP_ENCH_MONGOOSE, text = T("AP_G_MONGOOSE_TEXT", Num(mo)) },
                }),
                { "note", text = T("AP_G_ENCHANT_NOTE"), label = "AP_G_NOTE" },
            } },
            { "AP_G_ENHANCE", {
                { "lead", text = T("AP_G_ENHANCE_LEAD") },
                Rows(enhanceRows({ "neutral", "sharpened", "weighted", "glass" }), { gap = 6 }),
            } },
            { "AP_G_ENHANCE_MORE", {
                Rows(enhanceRows({ "steel", "lucky", "bomb" }), { gap = 6 }),
                { "note", text = T("AP_G_ENHANCE_NOTE", Game.BAG_MAX) },
            } },
        } },
        { "AP_G_CH_CLASSES", ICON .. "Ability_Warrior_BattleShout", {
            { "AP_G_CLASSES", {
                { "lead", text = T("AP_G_CLASSES_LEAD") },
                Rows(classRows({ "warrior", "pyromancer", "hunter" })),
            } },
            { "AP_G_CLASSES_MORE", {
                Rows(classRows({ "priest", "warlock", "shaman" })),
                { "note", text = T("AP_G_CLASSES_NOTE"), label = "AP_G_NOTE" },
            } },
        } },
        { "AP_G_CH_BUFFS", ICON .. "Spell_Holy_WordFortitude", {
            { "AP_G_OFFER", {
                { "lead", text = T("AP_G_OFFER_LEAD") },
                { "figure", h = 20, draw = DrawRarities },
                { "head", text = L.AP_G_READ },
                { "figure", h = 78, draw = DrawCard("hamstring") },
                { "table", nameW = 96, rows = {
                    { L.AP_G_READ_TRIGGER, T("AP_G_READ_TRIGGER_TEXT") },
                    { L.AP_G_READ_EFFECT, T("AP_G_READ_EFFECT_TEXT") },
                    { L.AP_G_READ_LIMIT, T("AP_G_READ_LIMIT_TEXT") },
                } },
            } },
            { "AP_G_SLOTS", {
                { "lead", text = T("AP_G_SLOTS_LEAD", Game.BUFF_SLOTS) },
                Rows({
                    { art = { icon = ICON .. "INV_Misc_Bag_10" }, title = L.AP_G_MORE_SLOTS, text = T("AP_G_MORE_SLOTS_TEXT", table.concat(Game.SLOT_COSTS, ", ")) },
                    { art = { icon = ICON .. "Ability_Rogue_Sprint" }, title = L.AP_G_REPLACE, text = T("AP_G_REPLACE_TEXT") },
                    { art = { icon = ICON .. "INV_Misc_Coin_01" }, title = L.AP_G_SELLING, text = T("AP_G_SELLING_TEXT") },
                }),
                { "figure", h = 34, draw = DrawPrices },
                { "note", text = T("AP_G_SLOTS_NOTE") },
            } },
            { "AP_G_REROLL", {
                { "lead", text = T("AP_G_REROLL_LEAD") },
                Rows({
                    { art = { icon = ns.Media.GameFile({ ICON .. "INV_Misc_Dice_01", ICON .. "INV_Misc_Ticket_Tarot_Maelstrom_01" }) }, title = L.AP_REROLL, text = T("AP_G_REROLL_TEXT", table.concat(Game.REROLL_COSTS, ", ")) },
                    { art = { peg = "green", mod = "steel" }, title = L.AP_SHOP, text = T("AP_G_SHOP_TEXT", Game.SHOP_SLOTS) },
                    { art = { icon = ICON .. "Spell_ChargeNegative" }, title = L.AP_SKIP, text = T("AP_G_SKIP_TEXT") },
                }),
                { "note", text = T("AP_G_REROLL_NOTE") },
            } },
        } },
        { "AP_G_CH_SCHOOLS", ICON .. "INV_Misc_Book_11", {
            { "AP_G_SCHOOLS", {
                { "lead", text = T("AP_G_SCHOOLS_LEAD") },
                { "table", rows = schools },
            } },
            { "AP_G_LADDERS", {
                { "lead", text = T("AP_G_LADDERS_LEAD") },
                { "figure", h = 80, draw = DrawLadder({ "heroicstrike", "overpower", "bloodthirst", "recklessness", "perdition" }) },
                Rows({
                    { art = { icon = ICON .. "Spell_ChargePositive" }, title = L.AP_G_UPGRADE, text = T("AP_G_UPGRADE_TEXT") },
                    { art = { icon = ICON .. "Spell_Holy_WordFortitude" }, title = L.AP_G_AGAIN, text = T("AP_G_AGAIN_TEXT") },
                    { art = { icon = ICON .. "INV_Misc_Book_11" }, title = L.AP_G_CLIMB, text = T("AP_G_CLIMB_TEXT") },
                }, { gap = 4 }),
            } },
            { "AP_G_BRIDGES", {
                { "lead", text = T("AP_G_BRIDGES_LEAD") },
                Rows(bridges, { gap = 2 }),
                { "note", text = T("AP_G_BRIDGES_NOTE"), label = "AP_G_NOTE" },
            } },
        } },
        { "AP_G_CH_KEYWORDS", ICON .. "INV_Misc_Rune_01", {
            { "AP_G_KEYWORDS", {
                { "lead", text = T("AP_G_KEYWORDS_LEAD") },
                Rows({
                    { art = { buff = "hamstring" }, title = kw("strike", "(N)"), text = T("AP_G_KW_STRIKE") },
                    { art = { buff = "fireblast" }, title = kw("explode", "(N)"), text = T("AP_G_KW_EXPLODE") },
                    { art = { buff = "justice" }, title = kw("echo", "(N)"), text = T("AP_G_KW_ECHO") },
                    { art = { buff = "rumsey" }, title = kw("proc", "(%)"), text = T("AP_G_KW_PROC") },
                }, { gap = 6 }),
                { "note", text = T("AP_G_KEYWORDS_NOTE") },
            } },
            { "AP_G_KEYWORDS_MORE", {
                Rows({
                    { art = { peg = "blue", enchant = "fiery" }, title = kw("enchanted"), text = T("AP_G_KW_ENCHANTED", Num(cr), Num(fi), Num(mo)) },
                    { art = { peg = "green", mod = "steel" }, title = kw("enhanced"), text = T("AP_G_KW_ENHANCED") },
                    { art = { icon = ICON .. "Spell_Holy_PowerInfusion" }, title = kw("fever"), text = T("AP_G_KW_FEVER", Game.FEVER) },
                    { art = { buff = "squid" }, title = kw("fading"), text = T("AP_G_KW_FADING") },
                    { art = { buff = "blink" }, title = kw("active"), text = T("AP_G_KW_ACTIVE") },
                }, { gap = 6 }),
            } },
            { "AP_G_KEYWORDS_SCORING", {
                Rows({
                    { art = { buff = "brotherhood" }, title = kw("final"), text = T("AP_G_KW_FINAL") },
                    { art = { buff = "arcaneshot" }, title = kw("shape"), text = T("AP_G_KW_SHAPE") },
                    { art = { buff = "orders" }, title = kw("wanted"), text = T("AP_G_KW_WANTED") },
                    { art = { buff = "mark" }, title = kw("marked"), text = T("AP_G_KW_MARKED") },
                    { art = { buff = "defensivestance" }, title = kw("forms"), text = T("AP_G_KW_FORMS") },
                    { art = { buff = "sealright" }, title = kw("seals"), text = T("AP_G_KW_SEALS") },
                }, { gap = 6 }),
            } },
        } },
        { "AP_G_CH_MODES", ICON .. "Ability_Parry", {
            { "AP_G_CLASSIC", {
                { "lead", text = T("AP_G_CLASSIC_LEAD") },
                { "table", nameW = 84, rows = {
                    { L.AP_ORBS:gsub(":.*", ""), T("AP_G_CLASSIC_ORBS", Game.CLASSIC_ORBS[1][2], Game.CLASSIC_ORBS[2][2]) },
                    { L.AP_H_SCORE, T("AP_G_CLASSIC_SCORE", Num(Game.CLASSIC_FEVER_POINTS.blue)) },
                    { L.AP_G_FREE, T("AP_G_CLASSIC_FREE", table.concat((function()
                        local t = {}
                        for i, v in ipairs(Game.CLASSIC_FREE_AT) do t[i] = Num(v) end
                        return t
                    end)(), ", ")) },
                    { L.AP_G_CLEARING, T("AP_G_CLASSIC_CLEAR", Num(Game.CLASSIC_FEVER_BUCKETS[3]), Num(Game.CLASSIC_ORB_BONUS)) },
                } },
                { "note", text = T("AP_G_CLASSIC_NOTE"), label = "AP_G_NOTE" },
            } },
            { "AP_G_DUELS", {
                { "lead", text = T("AP_G_DUELS_LEAD") },
                Rows({
                    { art = { icon = ICON .. "Ability_Parry" }, title = L.AP_G_DUEL_START, text = T("AP_G_DUEL_START_TEXT") },
                    { art = { tex = Media.Tex("pegs/ball") }, title = L.AP_G_DUEL_TURNS, text = T("AP_G_DUEL_TURNS_TEXT", Game.DUEL_ORBS) },
                    { art = { icon = ICON .. "INV_Misc_Book_09" }, title = L.AP_G_DUEL_RULES, text = T("AP_G_DUEL_RULES_TEXT") },
                }),
                { "note", text = T("AP_G_DUEL_NOTE") },
            } },
            { "AP_G_GROUP", {
                { "lead", text = T("AP_G_GROUP_LEAD") },
                Rows({
                    { art = { icon = ICON .. "Ability_Warrior_BattleShout" }, title = L.AP_G_DUEL_START, text = T("AP_G_GROUP_START_TEXT") },
                    { art = { icon = ICON .. "INV_Misc_Coin_01" }, title = L.AP_G_GROUP_RANK, text = T("AP_G_GROUP_RANK_TEXT", Game.DUEL_ORBS) },
                }),
                { "note", text = T("AP_G_GROUP_NOTE") },
            } },
        } },
    }
end

-- The page ------------------------------------------------------------------------------

-- The chapters the book shows, given all of them.
function Guide.Contents(chapters) return chapters end

-- The guide's page on `module`'s overlay; `onBack` leaves it.
function Guide.Build(module, onBack)
    local overlay = module.overlay
    local page = overlay:AddPage("guide")
    local board = Widgets.MenuBoard(page, BOARD_W, BOARD_H)
    board:SetPoint("CENTER", overlay.dim, "CENTER", 0, 0)
    board:EnableMouseWheel(true)

    local chapters, flat, at = nil, {}, 1
    local tabs, built = {}, {}

    -- the chapter tabs along the top, the one open lit
    local tabRow = CreateFrame("Frame", nil, board)
    tabRow:SetSize(BOARD_W, TAB)
    tabRow:SetPoint("TOP", 0, -18)

    local title = Widgets.Text(board, 20, "gold")
    title:SetPoint("TOP", 0, -52)
    local under = CreateFrame("Frame", nil, board)
    under:SetSize(BOARD_W - 120, 1)
    under:SetPoint("TOP", title, "BOTTOM", 0, -6)
    ns.Table.Trim(board, under, "ARTWORK", 0, 0)
    board.headingTrim = under

    -- the foot: the chapter and page over Back, the pages either side named by their arrows
    local back = Widgets.Button(board, 110, 24, "BACK", onBack)
    back:SetPoint("BOTTOM", 0, 14)
    local count = Words(board, 10, { 0.62, 0.58, 0.5 })
    count:SetPoint("BOTTOM", back, "TOP", 0, 6)
    local function Arrow(side, dir)
        local b = CreateFrame("Button", nil, board)
        b:SetSize(24, 24)
        b:SetPoint("BOTTOM" .. side, side == "LEFT" and PAD - 8 or -(PAD - 8), 14)
        local art = side == "LEFT" and "Prev" or "Next"
        b:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-" .. art .. "Page-Up")
        b:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-" .. art .. "Page-Down")
        b:SetDisabledTexture("Interface\\Buttons\\UI-SpellbookIcon-" .. art .. "Page-Disabled")
        b:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
        b.label = Words(board, 10, { 0.86, 0.8, 0.66 }, 104)
        b.label:SetJustifyH(side == "LEFT" and "LEFT" or "RIGHT")
        b.label:SetJustifyV("MIDDLE")
        b.label:SetMaxLines(2)
        if side == "LEFT" then b.label:SetPoint("LEFT", b, "RIGHT", 2, 0)
        else b.label:SetPoint("RIGHT", b, "LEFT", -2, 0) end
        b:SetScript("OnClick", function()
            Widgets.Click("select")
            page.Goto(at + dir)
        end)
        return b
    end
    local prev, next = Arrow("LEFT", -1), Arrow("RIGHT", 1)

    local function Gather()
        chapters = Guide.Contents(Chapters())
        flat = {}
        for c, ch in ipairs(chapters) do
            for p, pg in ipairs(ch[3]) do flat[#flat + 1] = { chapter = c, index = p, of = #ch[3], key = pg[1], blocks = pg[2] } end
        end
        for c, ch in ipairs(chapters) do
            local tab = tabs[c]
            if not tab then
                tab = CreateFrame("Button", nil, tabRow)
                tab:SetSize(TAB, TAB)
                Widgets.ActionArt(tab, TAB, true)
                Widgets.ActionFilled(tab, true)
                -- under the open tab, a short gold bar
                tab.mark = tab:CreateTexture(nil, "OVERLAY", nil, 3)
                tab.mark:SetColorTexture(K.GOLD[1], K.GOLD[2], K.GOLD[3], 1)
                tab.mark:SetSize(TAB - 6, 2)
                tab.mark:SetPoint("TOP", tab, "BOTTOM", 0, -4)
                tab.glow = tab:CreateTexture(nil, "BACKGROUND", nil, -2)
                tab.glow:SetTexture(Media.Tex("glow"))
                tab.glow:SetBlendMode("ADD")
                tab.glow:SetVertexColor(1, 0.75, 0.3)
                tab.glow:SetSize(TAB * 2.2, TAB * 2.2)
                tab.glow:SetPoint("CENTER")
                tab:SetScript("OnClick", function(f)
                    Widgets.Click("select")
                    for i, e in ipairs(flat) do if e.chapter == f.chapter then page.Goto(i) return end end
                end)
                tab:SetScript("OnEnter", function(f)
                    GameTooltip:SetOwner(f, "ANCHOR_TOP")
                    GameTooltip:SetText(L[chapters[f.chapter][1]])
                    GameTooltip:Show()
                end)
                tab:SetScript("OnLeave", function() GameTooltip:Hide() end)
                tabs[c] = tab
            end
            tab.chapter = c
            tab.icon:SetTexture(ch[2])
            tab:SetPoint("CENTER", tabRow, "CENTER", (c - (#chapters + 1) / 2) * TAB_STEP, 0)
        end
    end

    -- a page's blocks, laid out once on first look
    local function Build(i)
        if built[i] then return built[i] end
        local f = CreateFrame("Frame", nil, board)
        f:SetPoint("TOPLEFT", PAD, -TOP)
        f:SetSize(TEXT_W, BOARD_H - TOP - FOOT)
        local y = 0
        for _, b in ipairs(flat[i].blocks) do y = Block[b[1]](f, y, b) end
        f.used, f.room = y - 10, BOARD_H - TOP - FOOT      -- (the last block's gap under it is spare)
        -- a page that runs long (the font wraps wider than planned) shrinks to fit above the foot
        if f.used > f.room then
            local k = f.room / f.used
            f:SetScale(k)
            f:ClearAllPoints()
            f:SetPoint("TOPLEFT", board, "TOPLEFT", PAD / k, -TOP / k)     -- (offsets are in the page's own scale)
        end
        built[i] = f
        return f
    end

    local function PageName(i)
        local e = flat[i]
        return e and L[e.key] or ""
    end

    page.Build, page.Count = Build, function() return #flat end   -- (for the tests)

    function page.Goto(i)
        if i < 1 or i > #flat then return end
        at = i
        page.refresh()
    end

    board:SetScript("OnMouseWheel", function(_, delta) page.Goto(at - delta) end)

    page.refresh = function()
        if not chapters then Gather() end
        if at > #flat then at = 1 end
        local e = flat[at]
        for _, f in pairs(built) do f:Hide() end
        Build(at):Show()
        -- a page turned: it slides in from the side it was turned toward
        if page.shownAt and page.shownAt ~= at and page:IsVisible() then
            Widgets.FadeIn(Build(at), 0.08, at > page.shownAt and 12 or -12)
        end
        page.shownAt = at
        for c, tab in ipairs(tabs) do
            local open = c == e.chapter
            tab.icon:SetDesaturated(not open)
            tab.icon:SetAlpha(open and 1 or 0.6)
            tab.mark:SetShown(open)
            tab.glow:SetShown(open)
            tab.glow:SetAlpha(0.35)
        end
        title:SetText(L[e.key])
        count:SetText(L.AP_G_FOOT:format(L[chapters[e.chapter][1]]:upper(), at, #flat))
        prev:SetEnabled(at > 1)
        next:SetEnabled(at < #flat)
        prev.label:SetText(at > 1 and PageName(at - 1) or "")
        next.label:SetText(at < #flat and PageName(at + 1) or "")
    end
    Widgets.Liven(board)
    return page
end
