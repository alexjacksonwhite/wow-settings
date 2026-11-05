local _, ns = ...
-- Peg'gul's Trinkets: a tall gauge every Roguelike run pours into, won or lost, and a cabinet of
-- charms it pays out into. One can be worn, dangling from the board (Charm.lua) as a toy to flick.
-- They buy nothing and change nothing in play.
--
-- A run pours by its score's size, so each tenfold adds the same, and one huge run can't stand for
-- hundreds of ordinary ones. A full gauge rolls a rarity and gives a trinket of it not yet found; a
-- rarity already complete pays Cogs instead, and never three of those in a row.
--
-- Saved account-wide beside the wallet, in ns.db.cosmetics.trinkets:
--   fill   the gauge, 0 to below FULL
--   miss   full gauges in a row that found nothing new
--   found  [id] = { t = when, m = class, s = the run's score }
--   worn   the id you wear; false once taken off; nil until you first have one (see Worn)
-- and ns.db.cosmetics.trinketed, the lifetime Cogs paid by duplicates (Cosmetics' allowance counts it).

local AP = ns.PegCraft
local K = AP.K
local Widgets, Media, L = ns.Widgets, ns.Media, ns.L

local Trinkets = {}
AP.Trinkets = Trinkets

Trinkets.FULL = 100
Trinkets.POUR_FLOOR, Trinkets.POUR_CAP, Trinkets.POUR_WIN = 5, 150, 25
Trinkets.POUR_PER_TENFOLD, Trinkets.POUR_FROM = 10, 1000     -- a run of POUR_FROM points pours nothing of its own
Trinkets.MISSES = 3                                          -- the third miss in a row finds something new instead

-- { id, its art (media/pegs/charms/<key>.tga), its metal }, rarest shelf last, in the order of
-- makecharm.py's CHARMS and its thumbnails. The ids are what saves hold: they began as item ids, and
-- now only name the charm (AP_T_<id>). Commons are plain shapes in plain metal; the rarer they are the
-- finer the work, up to the epics and legendaries, which keep the names of the great raid trinkets.
Trinkets.SHELVES = {
    { rarity = "common", odds = 45, cogs = 100, items = {
        { 23716, "copper_disc", "copper" },
        { 23714, "copper_square", "copper" },
        { 4396, "copper_diamond", "copper" },
        { 4397, "copper_ring", "copper" },
        { 10577, "tin_disc", "tin" },
        { 10716, "tin_square", "tin" },
        { 10720, "tin_diamond", "tin" },
        { 10585, "tin_ring", "tin" },
        { 10723, "bronze_disc", "bronze" },
        { 10587, "bronze_square", "bronze" },
        { 10725, "bronze_diamond", "bronze" },
        { 10576, "bronze_ring", "bronze" },
    } },
    { rarity = "uncommon", odds = 30, cogs = 250, items = {
        { 7506, "malachite_hexagon", "silver" },
        { 4381, "malachite_shield", "silver" },
        { 1404, "malachite_drop", "silver" },
        { 744, "malachite_crescent", "silver" },
        { 18706, "malachite_star", "silver" },
        { 12805, "malachite_cross", "silver" },
        { 2820, "tigerseye_hexagon", "iron" },
        { 4130, "tigerseye_shield", "iron" },
        { 11122, "tigerseye_drop", "iron" },
        { 18951, "tigerseye_crescent", "iron" },
        { 19141, "tigerseye_star", "iron" },
        { 18986, "tigerseye_cross", "iron" },
        { 18637, "shadowgem_hexagon", "gold" },
        { 18984, "shadowgem_shield", "gold" },
        { 11905, "shadowgem_drop", "gold" },
        { 10455, "shadowgem_crescent", "gold" },
        { 15867, "shadowgem_star", "gold" },
        { 13171, "shadowgem_cross", "gold" },
    } },
    { rarity = "rare", odds = 15, cogs = 500, items = {
        { 7734, "mithril_kite", "mithril" },
        { 17744, "truesilver_kite", "truesilver" },
        { 11810, "mithril_lozenge", "mithril" },
        { 1973, "truesilver_lozenge", "truesilver" },
        { 13379, "mithril_sun", "mithril" },
        { 15873, "truesilver_sun", "truesilver" },
        { 14022, "mithril_gear", "mithril" },
        { 18465, "truesilver_gear", "truesilver" },
        { 13966, "mithril_key", "mithril" },
        { 19979, "truesilver_key", "truesilver" },
        { 19930, "mithril_compass", "mithril" },
        { 19947, "truesilver_compass", "truesilver" },
        { 21473, "mithril_hourglass", "mithril" },
        { 19024, "truesilver_hourglass", "truesilver" },
    } },
    { rarity = "epic", odds = 8, cogs = 1000, items = {
        { 14557, "scarab_brooch", "gold" },
        { 18820, "drake_fang", "gold" },
        { 21180, "onyxia_blood", "thorium" },
        { 13503, "pure_flame", "gold" },
        { 19406, "ephemeral_power", "arcanite" },
        { 19337, "alchemists_stone", "thorium" },
        { 21670, "metamorphosis", "dark" },
        { 23570, "eye_of_moam", "thorium" },
        { 18815, "marlis_eye", "dark" },
        { 18406, "heart_of_noxxion", "thorium" },
        { 21625, "earthstrike", "thorium" },
        { 19340, "swarmguard", "gold" },
    } },
    { rarity = "legendary", odds = 2, cogs = 2500, items = {
        { 19379, "neltharions_tear", "gold" },
        { 21579, "eye_of_cthun", "dark" },
        { 22954, "kiss_of_the_spider", "dark" },
        { 23046, "sapphirons_essence", "mithril" },
    } },
}
-- the last piece: given as the cabinet's every other trinket is found
Trinkets.FINAL = { 23206, "mark_of_the_champion", "gold" }

Trinkets.TILE_ICON = 134500
Trinkets.TOTAL = 0
Trinkets.BY_ID = {}
local function Entry(item, rarity, index)
    -- common and uncommon sheets are 8 pictures, the rest 16
    local plain = rarity == "common" or rarity == "uncommon"
    return { key = item[2], metal = item[3], rarity = rarity, id = item[1], index = index, frames = plain and 8 or 16 }
end
for _, shelf in ipairs(Trinkets.SHELVES) do
    for i, item in ipairs(shelf.items) do Trinkets.BY_ID[item[1]] = Entry(item, shelf.rarity, Trinkets.TOTAL + i) end
    Trinkets.TOTAL = Trinkets.TOTAL + #shelf.items
end
Trinkets.BY_ID[Trinkets.FINAL[1]] = Entry(Trinkets.FINAL, "legendary", Trinkets.TOTAL + 1)
Trinkets.BY_ID[Trinkets.FINAL[1]].final = true

-- The gauge and what it holds ---------------------------------------------------------------

local function Data()
    local c = ns.Cosmetics.Data()
    if not c then return end
    local t = c.trinkets
    if type(t) ~= "table" then t = {}; c.trinkets = t end
    t.fill, t.miss = tonumber(t.fill) or 0, tonumber(t.miss) or 0
    if type(t.found) ~= "table" then t.found = {} end
    return t, c
end
Trinkets.Data = Data

-- The trinket you wear, or nil: only one you have found, and none with the Wardrobe off. Until you
-- choose, the rarest you have is on (so your first hangs as soon as it's found); false is taken off.
function Trinkets.Worn()
    local t = Data()
    if not t or not ns.Cosmetics.On() then return end
    if t.worn == nil then
        local best
        for _, shelf in ipairs(Trinkets.SHELVES) do
            for _, item in ipairs(shelf.items) do
                if t.found[item[1]] then best = item[1] end
            end
        end
        if not best then return end
        t.worn = best
    end
    if t.worn and t.found[t.worn] and Trinkets.BY_ID[t.worn] then return t.worn end
end

function Trinkets.WornItem()
    return Trinkets.BY_ID[Trinkets.Worn() or 0]
end

-- Put on `id`, or take it off with false.
function Trinkets.Wear(id)
    local t = Data()
    if t then t.worn = id end
end

-- How much a run of `score` pours in.
function Trinkets.Pour(score, won)
    score = tonumber(score) or 0
    local n = Trinkets.POUR_FLOOR
    if score > Trinkets.POUR_FROM then
        n = math.max(n, Trinkets.POUR_PER_TENFOLD * math.log10(score / Trinkets.POUR_FROM))
    end
    if won then n = n + Trinkets.POUR_WIN end
    if n ~= n then n = Trinkets.POUR_FLOOR end
    return math.floor(math.min(Trinkets.POUR_CAP, n) + 0.5)
end

-- How many of the cabinet's shelved trinkets are found.
function Trinkets.Count()
    local t = Data()
    if not t then return 0 end
    local n = 0
    for id in pairs(t.found) do
        local item = Trinkets.BY_ID[id]
        if item and not item.final then n = n + 1 end
    end
    return n
end

-- Those of `items` not yet found, as a list.
local function Missing(found, items, into)
    for _, item in ipairs(items) do
        if not found[item[1]] then into[#into + 1] = item[1] end
    end
    return into
end

local function RollShelf()
    local total = 0
    for _, shelf in ipairs(Trinkets.SHELVES) do total = total + shelf.odds end
    local roll = math.random(total)
    for _, shelf in ipairs(Trinkets.SHELVES) do
        roll = roll - shelf.odds
        if roll <= 0 then return shelf end
    end
end

-- A full gauge's prize: { id = a trinket found, rarity } or { rarity, cogs } for a duplicate.
-- `stamp` goes on what is found.
function Trinkets.Draw(stamp)
    local t, c = Data()
    if not t then return end
    local shelf = RollShelf()
    local open = Missing(t.found, shelf.items, {})
    if #open == 0 and t.miss + 1 >= Trinkets.MISSES then
        -- out of luck long enough: anything still missing, from any shelf
        for _, other in ipairs(Trinkets.SHELVES) do Missing(t.found, other.items, open) end
    end
    if #open == 0 then
        t.miss = t.miss + 1
        ns.Cosmetics.Add(shelf.cogs)
        c.trinketed = (tonumber(c.trinketed) or 0) + shelf.cogs
        return { rarity = shelf.rarity, cogs = shelf.cogs }
    end
    t.miss = 0
    local id = open[math.random(#open)]
    t.found[id] = stamp
    return { id = id, rarity = Trinkets.BY_ID[id].rarity }
end

-- A run's end: pours it in and draws for each time the gauge fills. Returns what the end page plays
-- ({ from, pour, to, drops }), or nil for a run that doesn't count (only Roguelike runs do).
function Trinkets.RunEnd(g, score, won)
    if not g or g.single or g.duel or g.classic or not ns.Cosmetics.On() then return end
    local t = Data()
    if not t then return end
    local stamp = { t = time(), m = g.master, s = tonumber(score) or 0 }
    local from, pour = t.fill, Trinkets.Pour(score, won)
    local fill, drops = from + pour, {}
    while fill >= Trinkets.FULL do
        fill = fill - Trinkets.FULL
        drops[#drops + 1] = Trinkets.Draw(stamp)
        if not t.found[Trinkets.FINAL[1]] and Trinkets.Count() >= Trinkets.TOTAL then
            t.found[Trinkets.FINAL[1]] = stamp
            drops[#drops + 1] = { id = Trinkets.FINAL[1], rarity = "legendary", final = true }
        end
    end
    t.fill = fill
    return { from = from, pour = pour, to = fill, drops = drops }
end

-- Pieces ---------------------------------------------------------------------------------

-- the gauge's art: the client's vertical power bar (all FileDataIDs). Its 64 by 128 frame has a clear
-- window, WINDOW_X across and WINDOW_Y down from each end; its top and bottom CAP pixels keep their
-- shape and the rails between them stretch, so it stands at any height.
local FRAME, FILL, SPARK = 457593, 457578, 457580
local FRAME_W, FRAME_H, CAP = 64, 128, 31
local WINDOW_X, WINDOW_Y = 21, 25
local FILL_L, FILL_R, FILL_T, FILL_B = 0.34375, 0.671875, 0.1953125, 0.8046875
local LIQUID, GLOW = { 1, 0.74, 0.2 }, { 0.4, 0.28, 0.06 }
local GOLD, BODY, DIM = K.GOLD, { 0.86, 0.85, 0.82 }, { 0.62, 0.58, 0.5 }
-- the pour's pace, the ratchet's clicks and how long a full gauge holds the stage before its prize
local POUR_MIN, POUR_MAX, POUR_EACH = 0.6, 1.8, 0.012
local CLICK_EVERY, HOLD_FULL, PRIZE_AFTER = 4, 0.8, 0.3
-- the prize's beats, in seconds from its start: the toast pops, the item slams into it, a sheen
-- crosses it, then it holds, and the toast fades as the item flies off to the gauge's socket
local POP_FOR, POP_FROM = 0.36, 0.5
local SLAM_AT, SLAM_FOR, SLAM_FROM = 0.14, 0.2, 2.6
local WORDS_AT, WORDS_FOR = 0.3, 0.25
local SHEEN_AT, SHEEN_FOR = 0.45, 0.8
local FLASH_FOR, PUNCH_FOR, PUNCH = 0.45, 0.25, 0.07
local CARD_FOR, CARD_FOR_LEGENDARY, CARD_FADE = 3, 4.5, 0.3
local FLY_FOR, FLY_ARC, TRAIL_EVERY, RING_FOR = 0.5, 46, 0.03, 0.4
-- the sparks thrown as it lands, and how hard, by rarity
local SPARKS = { common = { 10, 110 }, uncommon = { 14, 130 }, rare = { 20, 150 }, epic = { 30, 180 }, legendary = { 46, 220 } }
local WHITE, SCRIM = { 1, 1, 1 }, 0.72
-- the client's loot toasts: the art, its size, where its item sits (from the top left), the size of
-- that item, the box the words go in (left, right, top of the heading, the name's middle)
local TOASTS = {
    trinket = { atlas = "loottoast-moreawesome", w = 276, h = 96, x = 47, y = -48, icon = 48, left = 84, right = 258, head = -18, name = -56 },
    legendary = { atlas = "legendarytoast-background", w = 302, h = 119, x = 75, y = -58, icon = 50, left = 110, right = 280, head = -27, name = -65 },
    dupe = { atlas = "loottoast-lessawesome", w = 276, h = 80, x = 40, y = -40, icon = 40, left = 72, right = 262, head = -13, name = -47 },
}
local BORDERS = { common = "loottoast-itemborder-gold", uncommon = "loottoast-itemborder-green", rare = "loottoast-itemborder-blue",
    epic = "loottoast-itemborder-purple", legendary = "loottoast-itemborder-orange" }
-- the legendary toast's gold dust, rising past it: atlas, x from its middle, how far it rises, its cycle
local DUST = { { "legendarytoast-particles1", -70, 26, 3.1 }, { "legendarytoast-particles2", 30, 34, 2.3 }, { "legendarytoast-particles3", 96, 20, 3.7 } }
local EndScreen = ns.EndScreen
local CentreOf, EaseOut, EaseBack, Clamp = EndScreen.CentreOf, EndScreen.EaseOut, EndScreen.EaseBack, EndScreen.Clamp

-- `tex` as a client atlas, in `blend`; false on a client without it.
local function Art(tex, atlas, blend)
    if not Media.HasAtlas(atlas) then return false end
    tex:SetAtlas(atlas)
    if blend then tex:SetBlendMode(blend) end
    return true
end

local function Words(parent, size, rgb, justify)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFontObject(Media.Font(size, "white"))
    fs:SetTextColor(rgb[1], rgb[2], rgb[3])
    fs:SetJustifyH(justify or "LEFT")
    fs:SetWordWrap(false)
    return fs
end

local function Num(n) return ns.FormatNumber(math.floor(n or 0)) end

local function Rgb(rarity) return ns.Cosmetics.RGB[rarity] or ns.Cosmetics.RGB.common end

local function RarityWord(rarity) return L["AP_T_R_" .. rarity:upper()] end

-- The gauge, `w` by `h`: the client's brass meter, its window filling with gold.
-- f.SetHeightTo(h) resizes it; f.Draw(v) shows it holding v of FULL.
local function Gauge(parent, w, h)
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(w, h)
    local s = w / FRAME_W
    f.windowY = WINDOW_Y * s
    local well = f:CreateTexture(nil, "BACKGROUND", nil, 1)
    well:SetColorTexture(0, 0, 0, 0.9)
    well:SetPoint("TOPLEFT", WINDOW_X * s, -f.windowY)
    well:SetPoint("BOTTOMRIGHT", -WINDOW_X * s, f.windowY)
    local liquid = f:CreateTexture(nil, "ARTWORK", nil, 0)
    liquid:SetTexture(FILL)
    liquid:SetVertexColor(LIQUID[1], LIQUID[2], LIQUID[3])
    liquid:SetPoint("BOTTOMLEFT", well)
    liquid:SetPoint("BOTTOMRIGHT", well)
    -- the same art added over itself, so the gold outshines the brass round it
    local glow = f:CreateTexture(nil, "ARTWORK", nil, 1)
    glow:SetTexture(FILL)
    glow:SetBlendMode("ADD")
    glow:SetVertexColor(GLOW[1], GLOW[2], GLOW[3])
    glow:SetAllPoints(liquid)
    local spark = f:CreateTexture(nil, "ARTWORK", nil, 2)
    spark:SetTexture(SPARK)
    spark:SetBlendMode("ADD")
    spark:SetTexCoord(WINDOW_X / FRAME_W, 1 - WINDOW_X / FRAME_W, 0, 1)
    spark:SetSize(w - 2 * WINDOW_X * s, 8 * s)
    -- the frame in three: its caps kept, its rails stretched
    local top = f:CreateTexture(nil, "ARTWORK", nil, 4)
    top:SetTexture(FRAME)
    top:SetTexCoord(0, 1, 0, CAP / FRAME_H)
    top:SetPoint("TOPLEFT")
    top:SetPoint("TOPRIGHT")
    top:SetHeight(CAP * s)
    local foot = f:CreateTexture(nil, "ARTWORK", nil, 4)
    foot:SetTexture(FRAME)
    foot:SetTexCoord(0, 1, 1 - CAP / FRAME_H, 1)
    foot:SetPoint("BOTTOMLEFT")
    foot:SetPoint("BOTTOMRIGHT")
    foot:SetHeight(CAP * s)
    local rails = f:CreateTexture(nil, "ARTWORK", nil, 4)
    rails:SetTexture(FRAME)
    rails:SetTexCoord(0, 1, CAP / FRAME_H, 1 - CAP / FRAME_H)
    rails:SetPoint("TOPLEFT", top, "BOTTOMLEFT")
    rails:SetPoint("BOTTOMRIGHT", foot, "TOPRIGHT")
    function f.SetHeightTo(tall)
        f.tubeH = tall
        f:SetHeight(tall)
    end
    function f.Draw(v)
        local q = math.max(0, math.min(1, v / Trinkets.FULL))
        liquid:SetShown(q > 0)
        glow:SetShown(q > 0)
        spark:SetShown(q > 0 and q < 1)
        local level = (f.tubeH - 2 * f.windowY) * q
        liquid:SetHeight(math.max(0.01, level))
        liquid:SetTexCoord(FILL_L, FILL_R, FILL_B - (FILL_B - FILL_T) * q, FILL_B)
        glow:SetTexCoord(FILL_L, FILL_R, FILL_B - (FILL_B - FILL_T) * q, FILL_B)
        spark:ClearAllPoints()
        spark:SetPoint("CENTER", f, "BOTTOM", 0, f.windowY + level)
    end
    f.SetHeightTo(h)
    return f
end

-- A trinket's picture, out of the one sheet of them all.
local THUMB, THUMB_ROW, THUMB_SHEET = 48, 10, 512
local function TrinketIcon(tex, id)
    local i = Trinkets.BY_ID[id].index - 1
    local l, t = (i % THUMB_ROW) * THUMB / THUMB_SHEET, math.floor(i / THUMB_ROW) * THUMB / THUMB_SHEET
    tex:SetTexture(Media.Tex("pegs/charm_thumbs"))
    tex:SetTexCoord(l, l + THUMB / THUMB_SHEET, t, t + THUMB / THUMB_SHEET)
end

-- What a trinket's tooltip says: its name in its colour, then when and how it was found.
local function TrinketTip(owner, id, stamp)
    local item = Trinkets.BY_ID[id]
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    if not stamp then
        GameTooltip:SetText(L.AP_T_NOT_FOUND, DIM[1], DIM[2], DIM[3])
    else
        local c = Rgb(item.rarity)
        GameTooltip:SetText(L["AP_T_" .. id], c[1], c[2], c[3])
        GameTooltip:AddLine(item.final and L.AP_T_FINAL or L.AP_T_KIND:format(RarityWord(item.rarity)), 1, 1, 1)
        local m = AP.MASTERS[stamp.m]
        GameTooltip:AddLine(L.AP_T_STAMP:format((date or os.date)("%d %b %Y", stamp.t or 0), m and L[m.name] or "", Num(stamp.s)), DIM[1], DIM[2], DIM[3])
    end
    GameTooltip:Show()
end

-- The end page ---------------------------------------------------------------------------------

-- The gauge on the end page, at the board's top right, and the card a prize comes up on.
local function BuildEnd(over)
    local e = { }
    e.tube = Gauge(over, 36, 78)
    e.tube:SetFrameLevel(over:GetFrameLevel() + 21)      -- (lit above the page's dimming)
    -- the socket beside the meter: the last trinket found sits there
    e.hatch = CreateFrame("Frame", nil, e.tube)
    e.hatch:SetSize(20, 20)
    e.hatch:SetPoint("TOPRIGHT", e.tube, "TOPLEFT", 2, -6)
    e.hatch:SetFrameLevel(e.tube:GetFrameLevel() + 3)
    Widgets.ActionArt(e.hatch, 20, true)
    Widgets.ActionFilled(e.hatch, true)
    e.hatch:EnableMouse(true)
    e.hatch:SetScript("OnEnter", function(f)
        if e.shownId then TrinketTip(f, e.shownId, (Data() or {}).found[e.shownId]) end
    end)
    e.hatch:SetScript("OnLeave", function() GameTooltip:Hide() end)
    e.hatch:Hide()
    -- the ring that opens as a trinket lands in the socket
    e.ring = e.hatch:CreateTexture(nil, "OVERLAY", nil, 2)
    Art(e.ring, "loottoast-itemborder-glow", "ADD")
    e.ring:SetPoint("CENTER")
    e.ring:Hide()
    e.value = Words(e.tube, 10, BODY, "CENTER")
    e.value:SetPoint("TOP", e.tube, "BOTTOM", 0, -3)
    e.plus = Words(e.tube, 13, GOLD, "RIGHT")
    e.plus:SetPoint("RIGHT", e.tube, "LEFT", 2, -14)
    -- the gauge flares as it fills
    e.flare = e.tube:CreateTexture(nil, "OVERLAY")
    e.flare:SetTexture(Media.Tex("glow"))
    e.flare:SetBlendMode("ADD")
    e.flare:SetVertexColor(GLOW[1] * 2.5, GLOW[2] * 2.5, GLOW[3] * 2.5)
    e.flare:SetPoint("CENTER")
    e.flare:SetSize(120, 170)
    e.flare:Hide()

    -- the page dims behind the prize
    local scrim = CreateFrame("Frame", nil, over)
    scrim:SetAllPoints()
    scrim:SetFrameLevel(over:GetFrameLevel() + 19)
    local shade = scrim:CreateTexture(nil, "BACKGROUND")
    shade:SetAllPoints()
    shade:SetColorTexture(0, 0, 0, 1)
    scrim:Hide()
    e.scrim = scrim
    -- the prize: over the page for a few seconds, not in the way of a click. It grows from its middle.
    e.spot = CreateFrame("Frame", nil, over)
    e.spot:SetSize(1, 1)
    local card = CreateFrame("Frame", nil, over)
    card:SetPoint("CENTER", e.spot)
    card:SetFrameLevel(over:GetFrameLevel() + 20)
    card.glow = card:CreateTexture(nil, "BACKGROUND", nil, 0)
    Art(card.glow, "loottoast-glow", "ADD")
    card.back = card:CreateTexture(nil, "BACKGROUND", nil, 1)
    card.back:SetAllPoints()
    card.seat = CreateFrame("Frame", nil, card)
    card.seat:SetSize(1, 1)
    -- behind the item: slow turning rays, and the legendary toast's star
    card.rays = card:CreateTexture(nil, "ARTWORK", nil, -1)
    Art(card.rays, "OBJFX_StarBurst", "ADD")
    card.rays:SetPoint("CENTER", card.seat)
    card.rays:SetSize(230, 230)
    card.star = card:CreateTexture(nil, "ARTWORK", nil, 0)
    Art(card.star, "legendarytoast-orangestarglow", "ADD")
    card.star:SetPoint("CENTER", card.seat)
    card.star:SetSize(190, 192)
    card.dust = {}
    for i, d in ipairs(DUST) do
        local t = card:CreateTexture(nil, "ARTWORK", nil, 1)
        Art(t, d[1], "ADD")
        t:SetSize(84, 160)
        t:Hide()
        card.dust[i] = t
    end
    card.sheen = card:CreateTexture(nil, "OVERLAY", nil, 0)
    Art(card.sheen, "loottoast-sheen", "ADD")
    -- the item, scaled from its middle as it slams down
    local slot = CreateFrame("Frame", nil, card)
    slot:SetPoint("CENTER", card.seat)
    slot:SetFrameLevel(card:GetFrameLevel() + 2)
    slot.icon = slot:CreateTexture(nil, "ARTWORK")
    slot.icon:SetAllPoints()
    slot.border = slot:CreateTexture(nil, "ARTWORK", nil, 1)
    slot.border:SetPoint("CENTER")
    slot.flash = slot:CreateTexture(nil, "OVERLAY")
    Art(slot.flash, "loottoast-itemborder-glow", "ADD")
    slot.flash:SetPoint("CENTER")
    card.slot = slot
    -- the words, over everything
    local face = CreateFrame("Frame", nil, card)
    face:SetAllPoints()
    face:SetFrameLevel(card:GetFrameLevel() + 3)
    card.face = face
    card.head = Words(face, 12, GOLD, "CENTER")
    card.name = Words(face, 14, BODY, "CENTER")
    card.name:SetWordWrap(true)
    card:Hide()
    e.card = card

    -- the item on its way to the socket
    local flyer = CreateFrame("Frame", nil, over)
    flyer:SetFrameLevel(over:GetFrameLevel() + 24)
    flyer.icon = flyer:CreateTexture(nil, "ARTWORK")
    flyer.icon:SetAllPoints()
    flyer.halo = flyer:CreateTexture(nil, "OVERLAY")
    Art(flyer.halo, "loottoast-itemborder-glow", "ADD")
    flyer.halo:SetPoint("CENTER")
    flyer.halo:SetAlpha(0.6)
    flyer:Hide()
    e.flyer = flyer

    -- the sparks, over the toast
    local sparks = CreateFrame("Frame", nil, over)
    sparks:SetAllPoints()
    sparks:SetFrameLevel(over:GetFrameLevel() + 26)
    e.sparkLayer = sparks
    e.fx = EndScreen.Particles(sparks)

    local play = CreateFrame("Frame", nil, over)
    play:Hide()
    e.play = play
    return e
end

-- `id` in the socket beside the gauge, where it stays after the toast has gone.
local function Socket(e, id)
    e.shownId = id
    TrinketIcon(e.hatch.icon, id)
    e.hatch:Show()
end

-- The flight's end: the trinket takes its socket with a ring and a knock.
local function Arrive(e)
    local fly = e.flyer
    fly:Hide()
    Socket(e, fly.id)
    e.ringAge = 0
    e.ring:SetAlpha(1)
    e.ring:Show()
    e.ring:SetVertexColor(fly.rgb[1], fly.rgb[2], fly.rgb[3])
    e.fx.Burst(fly.toX, fly.toY, 10, fly.rgb, 70)
    AP.Sound("buff_common")
end

-- The item leaves the toast for the socket.
local function Launch(e)
    local card, fly = e.card, e.flyer
    if fly:IsShown() then Arrive(e) end
    card:SetScale(1)
    local x, y = CentreOf(card.seat, e.sparkLayer)
    local tx, ty = CentreOf(e.tube, e.sparkLayer)
    fly.id, fly.rgb = card.drop.id, Rgb(card.drop.rarity)
    if not (x and tx) then
        Socket(e, fly.id)
        return
    end
    -- (the socket is still hidden, so its place is worked out from the gauge's)
    fly.fromX, fly.fromY = x, y
    fly.toX, fly.toY = tx - e.tube:GetWidth() / 2 - 8, ty + e.tube:GetHeight() / 2 - 16
    fly.fromSize = card.iconSize
    fly.age, fly.trail = 0, 0
    TrinketIcon(fly.icon, fly.id)
    fly.halo:SetVertexColor(fly.rgb[1], fly.rgb[2], fly.rgb[3])
    fly:Show()
end

-- The item lands on the toast: it knocks down, the toast jolts, sparks fly.
local function Slam(e)
    local card = e.card
    local drop = card.drop
    local c = Rgb(drop.rarity)
    card.slamT = card.age
    if drop.id then
        AP.Sound("buff_" .. drop.rarity)
        if drop.rarity == "legendary" then EndScreen.Sound("medal") end
    else
        AP.Sound("coin")
    end
    local x, y = CentreOf(card.seat, e.sparkLayer)
    if x then
        local s = SPARKS[drop.rarity] or SPARKS.common
        e.fx.Burst(x, y, s[1], c, s[2])
        e.fx.Burst(x, y, math.floor(s[1] / 3), WHITE, s[2] * 0.6)
    end
end

-- One frame of the toast's beats.
local function PlayCard(e, dt)
    local card = e.card
    local t = card.age + dt
    card.age = t
    local leaving = t >= card.hold
    if leaving and not card.left then
        card.left = true
        if card.drop.id then
            Launch(e)
            card.slot:SetAlpha(0)
        end
    end
    if leaving and t >= card.hold + CARD_FADE then
        card:Hide()
        e.scrim:Hide()
        return
    end
    -- the toast pops up past its size and settles, and jolts as the item lands
    local out = leaving and (t - card.hold) / CARD_FADE or 0
    local scale = POP_FROM + (1 - POP_FROM) * EaseBack(Clamp(t / POP_FOR))
    if card.slamT then scale = scale + PUNCH * (1 - Clamp((t - card.slamT) / PUNCH_FOR)) end
    card:SetScale(scale * (1 - 0.06 * out))
    card:SetAlpha(Clamp(t / 0.1) * (1 - out))
    e.scrim:SetAlpha(Clamp(t / POP_FOR) * SCRIM * (1 - out))
    -- the item slams down out of the air
    if not card.left then
        local q = Clamp((t - SLAM_AT) / SLAM_FOR)
        card.slot:SetAlpha(Clamp(q * 3))
        card.slot:SetScale(SLAM_FROM + (1 - SLAM_FROM) * q * q)
        if q >= 1 and not card.slamT then Slam(e) end
    end
    local since = card.slamT and t - card.slamT
    -- its flash, and the glow round the toast flaring then breathing
    card.slot.flash:SetAlpha(since and 1 - Clamp(since / FLASH_FOR) or 0)
    card.glow:SetAlpha(since and math.max(0.3 + 0.1 * math.sin(t * 3), 1 - since * 1.4) or Clamp(t / POP_FOR) * 0.5)
    -- the rays turn, brighter the rarer
    if card.raysOn then
        card.rays:SetRotation(t * 0.45)
        card.rays:SetAlpha(since and card.raysAt * (0.8 + 0.2 * math.sin(t * 2.2)) * Clamp(since * 4) or 0)
    end
    if card.starOn then
        card.star:SetRotation(-t * 0.25)
        card.star:SetAlpha(since and math.max(0.55 + 0.15 * math.sin(t * 2.6), 1 - since) or 0)
        for i, d in ipairs(DUST) do
            local q = (t / d[4] + i / 3) % 1
            local dust = card.dust[i]
            dust:ClearAllPoints()
            dust:SetPoint("CENTER", card, "CENTER", d[2], q * d[3])
            dust:SetAlpha(since and math.sin(q * math.pi) * Clamp(since * 3) or 0)
        end
    end
    -- the sheen crosses once
    local k = (t - SHEEN_AT) / SHEEN_FOR
    if k > 0 and k < 1 then
        card.sheen:Show()
        card.sheen:ClearAllPoints()
        card.sheen:SetPoint("CENTER", card, "LEFT", card:GetWidth() * (0.1 + 0.8 * k), 0)
        card.sheen:SetAlpha(math.sin(k * math.pi) * 0.75)
    else
        card.sheen:Hide()
    end
    card.face:SetAlpha(Clamp((t - WORDS_AT) / WORDS_FOR))
end

-- One frame of the item's flight: it shrinks along an arc, trailing sparks.
local function PlayFlight(e, dt)
    local fly = e.flyer
    fly.age = fly.age + dt
    local k = Clamp(fly.age / FLY_FOR)
    if k >= 1 then
        Arrive(e)
        return
    end
    local q = k * k * (3 - 2 * k)
    local x = fly.fromX + (fly.toX - fly.fromX) * q
    local y = fly.fromY + (fly.toY - fly.fromY) * q + math.sin(k * math.pi) * FLY_ARC
    local size = fly.fromSize + (20 - fly.fromSize) * q
    fly:SetSize(size, size)
    fly.halo:SetSize(size * 1.45, size * 1.45)
    fly:ClearAllPoints()
    fly:SetPoint("CENTER", e.sparkLayer, "BOTTOMLEFT", x, y)
    fly.trail = fly.trail + dt
    if fly.trail >= TRAIL_EVERY then
        fly.trail = 0
        e.fx.Add(x, y, (math.random() - 0.5) * 30, (math.random() - 0.5) * 30, 0.35, 5 + math.random() * 5, fly.rgb, -60)
    end
end

-- The socket's ring opening and fading.
local function PlayRing(e, dt)
    e.ringAge = e.ringAge + dt
    local k = e.ringAge / RING_FOR
    if k >= 1 then
        e.ringAge = nil
        e.ring:Hide()
        return
    end
    local size = 24 + 18 * EaseOut(k)
    e.ring:SetSize(size, size)
    e.ring:SetAlpha(1 - k)
end

-- The gauge's flare fading.
local function PlayFlare(e, dt)
    e.flareAge = e.flareAge + dt
    local k = e.flareAge / HOLD_FULL
    if k >= 1 then
        e.flareAge = nil
        e.flare:Hide()
        return
    end
    e.flare:SetAlpha(k < 0.12 and k / 0.12 or 1 - (k - 0.12) / 0.88)
end

-- The gauge fills: it flares and throws gold upward.
local function Overflow(e)
    e.flareAge = 0
    e.flare:SetAlpha(0)
    e.flare:Show()
    local x, y = CentreOf(e.tube, e.sparkLayer)
    if x then e.fx.Burst(x, y + 20, 16, GOLD, 120) end
    EndScreen.Sound("land")
end

-- A prize comes up on its toast.
local function ShowCard(e, drop)
    local card = e.card
    local c = Rgb(drop.rarity)
    local shape = not drop.id and TOASTS.dupe or drop.rarity == "legendary" and TOASTS.legendary or TOASTS.trinket
    card:SetSize(shape.w, shape.h)
    if not Art(card.back, shape.atlas) then
        Media.Gradient(card.back, "VERTICAL", { 0.05, 0.04, 0.03, 0.97 }, { 0.12, 0.09, 0.05, 0.97 })
    end
    card.glow:SetVertexColor(c[1], c[2], c[3])
    card.glow:SetSize(shape.w * 286 / 276, shape.h * 109 / 96)
    card.glow:ClearAllPoints()
    card.glow:SetPoint("CENTER")
    card.seat:ClearAllPoints()
    card.seat:SetPoint("CENTER", card, "TOPLEFT", shape.x, shape.y)

    local slot, size = card.slot, shape.icon
    card.iconSize = size
    slot:SetSize(size, size)
    slot:SetScale(SLAM_FROM)
    slot:SetAlpha(0)
    -- the plain toast has no socket of its own, so the item brings its rarity's border
    local bordered = shape == TOASTS.trinket and Art(slot.border, BORDERS[drop.rarity] or BORDERS.common)
    slot.border:SetShown(bordered and true or false)
    if bordered then slot.border:SetSize(size * 58 / 48, size * 58 / 48) end
    slot.flash:SetSize(size * 68 / 48, size * 68 / 48)
    slot.flash:SetVertexColor(c[1], c[2], c[3])
    slot.flash:SetAlpha(0)

    card.head:ClearAllPoints()
    card.head:SetPoint("TOP", card, "TOPLEFT", (shape.left + shape.right) / 2, shape.head)
    card.name:ClearAllPoints()
    card.name:SetPoint("CENTER", card, "TOPLEFT", (shape.left + shape.right) / 2, shape.name)
    card.name:SetWidth(shape.right - shape.left - 10)
    card.name:SetTextColor(c[1], c[2], c[3])
    if drop.id then
        TrinketIcon(slot.icon, drop.id)
        card.head:SetText(drop.final and L.AP_T_FINAL or L.AP_T_KIND:format(RarityWord(drop.rarity)))
        card.name:SetText(L["AP_T_" .. drop.id])
    else
        slot.icon:SetTexture("Interface\\Icons\\INV_Misc_Gear_01")
        slot.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        card.head:SetText(L.AP_T_DUPE)
        card.name:SetText(K.CogIcon(14) .. " " .. Num(drop.cogs))
    end

    -- the rarer it is, the brighter behind it
    card.raysOn = drop.id and drop.rarity ~= "legendary"
    card.raysAt = drop.rarity == "epic" and 0.9 or drop.rarity == "rare" and 0.7 or 0.45
    card.rays:SetShown(card.raysOn and true or false)
    if card.raysOn then
        card.rays:SetVertexColor(c[1], c[2], c[3])
        card.rays:SetAlpha(0)
    end
    card.starOn = shape == TOASTS.legendary
    card.star:SetShown(card.starOn)
    card.star:SetAlpha(0)
    for _, t in ipairs(card.dust) do t:SetShown(card.starOn) end

    card.drop, card.age, card.slamT, card.left = drop, 0, nil, nil
    card.hold = shape == TOASTS.legendary and CARD_FOR_LEGENDARY or CARD_FOR
    card.face:SetAlpha(0)
    card.sheen:Hide()
    card:SetScale(POP_FROM)
    card:SetAlpha(0)
    card:Show()
    e.scrim:SetAlpha(0)
    e.scrim:Show()
end

-- Plays `g` (from RunEnd) on the end page, starting in `delay` seconds; nil hides the gauge.
-- A click on the page starts it now, a second finishes it, and a third sends the prize on its way.
function Trinkets.PlayEnd(over, board, g, delay)
    local e = over.trinketGauge
    if not g then
        if e then
            e.tube:Hide(); e.value:Hide(); e.plus:Hide(); e.card:Hide(); e.play:Hide()
            e.flyer:Hide(); e.scrim:Hide(); e.fx.Clear()
        end
        return
    end
    if not e then
        e = BuildEnd(over)
        over.trinketGauge = e
        over:HookScript("OnMouseDown", function()
            if e.Hurry then e.Hurry()
            elseif e.card:IsShown() and e.card.age < e.card.hold then e.card.age = e.card.hold end
        end)
        over:HookScript("OnHide", function()
            if e.Hurry then e.Land(true) end
            if e.card:IsShown() and e.card.drop.id and not e.card.left then Socket(e, e.card.drop.id) end
            if e.flyer:IsShown() then Socket(e, e.flyer.id) end
            e.card:Hide()
            e.scrim:Hide()
            e.flyer:Hide()
            e.ring:Hide()
            e.flare:Hide()
            e.ringAge, e.flareAge = nil, nil
            e.fx.Clear()
        end)
    end
    e.tube:ClearAllPoints()
    e.tube:SetPoint("TOP", over, "TOP", board:GetWidth() / 2 - 30, -40)
    e.tube:Show(); e.value:Show()
    e.plus:SetText("")
    e.plus:Show()
    e.shownId = nil
    e.hatch:Hide()
    e.card:Hide()
    e.scrim:Hide()
    e.flyer:Hide()
    e.ring:Hide()
    e.flare:Hide()
    e.ringAge, e.flareAge = nil, nil
    e.fx.Clear()
    e.spot:ClearAllPoints()
    e.spot:SetPoint("CENTER", board, "CENTER", 0, -8)

    local v, left, nextDrop, hold = g.from, g.pour, 1, 0
    local cards, lastClick, wait, cardWait = {}, 0, delay or 0, 0
    local rate = g.pour / math.max(POUR_MIN, math.min(POUR_MAX, POUR_MIN + g.pour * POUR_EACH))
    e.tube.Draw(v)
    e.value:SetText(("%d / %d"):format(v, Trinkets.FULL))

    -- the gauge full: what it paid comes up, and a final trinket after the piece that earned it
    local function Fill()
        local d = g.drops[nextDrop]
        nextDrop = nextDrop + 1
        if d then cards[#cards + 1] = d end
        local after = g.drops[nextDrop]
        if after and after.final then
            cards[#cards + 1] = after
            nextDrop = nextDrop + 1
        end
    end
    -- to the end at once: every prize already paid, the last of them on its toast (unless the page
    -- is going, `quiet`, when they all just take their places)
    function e.Land(quiet)
        while nextDrop <= #g.drops do Fill() end
        if #cards > 0 then
            local last = cards[#cards]
            for _, d in ipairs(cards) do
                if d.id and (quiet or d ~= last) then Socket(e, d.id) end
            end
            wipe(cards)
            if not quiet then
                if e.flyer:IsShown() then Arrive(e) end
                ShowCard(e, last)
            end
        end
        v, left, hold, cardWait = g.to, 0, 0, 0
        e.tube.Draw(v)
        e.value:SetText(("%d / %d"):format(v, Trinkets.FULL))
        e.plus:SetText("+" .. g.pour)
        e.Hurry = nil
    end
    function e.Hurry()
        if wait > 0 then wait = 0 else e.Land() end
    end
    e.play:SetScript("OnUpdate", function(f, dt)
        if wait > 0 then
            wait = wait - dt
            return
        end
        -- one prize at a time, each after the last has gone
        if cardWait > 0 then
            cardWait = cardWait - dt
        elseif #cards > 0 and not e.card:IsShown() then
            ShowCard(e, table.remove(cards, 1))
        end
        if e.card:IsShown() then PlayCard(e, dt) end
        if e.flyer:IsShown() then PlayFlight(e, dt) end
        if e.ringAge then PlayRing(e, dt) end
        if e.flareAge then PlayFlare(e, dt) end
        e.fx.Update(dt)
        if e.Hurry then
            e.plus:SetText("+" .. g.pour)
            if hold > 0 then
                hold = hold - dt
                if hold <= 0 then v = 0 end
            elseif left > 0 then
                local step = math.min(left, rate * dt)
                v, left = v + step, left - step
                if v >= Trinkets.FULL then
                    v, hold, cardWait = Trinkets.FULL, HOLD_FULL, PRIZE_AFTER
                    Overflow(e)
                    Fill()
                end
                lastClick = lastClick + step
                if lastClick >= CLICK_EVERY then
                    lastClick = 0
                    EndScreen.Sound("tick")
                end
            else
                e.Land()
            end
            e.tube.Draw(v)
            e.value:SetText(("%d / %d"):format(math.floor(v), Trinkets.FULL))
        elseif #cards == 0 and not (e.card:IsShown() or e.flyer:IsShown() or e.ringAge or e.flareAge or e.fx.Count(nil) > 0) then
            f:Hide()
        end
    end)
    e.play:Show()
end

-- The menu's tile, opening the cabinet.
function Trinkets.Tile(board, onClick)
    return Widgets.IconTile(board, 36, Trinkets.TILE_ICON, "AP_TRINKETS", onClick)
end

-- The cabinet --------------------------------------------------------------------------------

-- One painted picture of the window's inside under its title band: the
-- cabinet in the middle, its shelves rarest first, a wing either side. The page takes the sidebar's
-- room while it shows. The left wing is the viewer, the charm on its chain behind the cannon's glass,
-- and the plate saying what it is; the right wing is the boiler, the gauge piped into the cabinet.
local CAB_FIELD = 672
local CAB_IX, CAB_IY, CAB_IW = 148, 46, 410
local CAB_LIP, CAB_ROW, CAB_PEG, CAB_SIGN = 16, 50, 9, 7
local CAB_ROWS = { legendary = { 5 }, epic = { 12 }, rare = { 7, 7 }, uncommon = { 9, 9 }, common = { 12 } }
local CHARM_SIZE, CHARM_BAIL, SLOT_TALL = 40, 4, 44
local SHADOW_X, SHADOW_Y, SHADOW = 2, -3, 0.45
local BLACK = 0.93
local TAG_SIZE = 13
local PORT_X, PORT_Y, PORT_R, PORT_CROP, PORT_SCALE = 69, 72, 52, 128, 1.6
local CHARM_DROP = 34      -- (Charm.lua: from its hanging point to the charm's middle, at scale 1)
local PLATE_Y, PLATE_W, PLATE_H, PLATE_PAD = 146, 122, 150, 8
local TALLY_Y, BACK_Y = 320, 26
local METER_X, METER_Y, METER_W, METER_H = 640, 56, 56, 340
local DRUM_Y, DRUM_CELLS, CAPTION_Y = 426, { 612, 640, 668 }, 452
local INK = { 0.12, 0.08, 0.04 }
local VIEW_BRUSH = 0.25
-- a charm on its peg: its spring and damping, the widest it swings, how far its middle hangs below the
-- peg; a hand brushing past, the door going by, the door landing (speeds); the clink's least gap
local PEG_W, PEG_Z, PEG_MAX, PEG_HANG = 6.2, 0.14, 0.7, 16
local KICK_BRUSH, KICK_DOOR, KICK_LAND, KICK_BACK = 1, 1.1, 0.5, 1.6
local CLINK_GAP = 0.12
-- the roll door: its slats, and the drum in the foot they curl round; a beat before it lets go, how
-- hard it falls, what a landing throws back, the landing too slow to bounce; how often it clacks (in
-- slats, with a least gap); the speed it rattles at; the pull's height and how much of it stays out at
-- the slot, the grip, how hard a tug throws it up, how far a press must move to be a drag
local DOOR_H, DOOR_SLATS, DOOR_PITCH, DOOR_ROLL = 438, 35, 13, 12
local DOOR_WAIT, DOOR_G, DOOR_BOUNCE, DOOR_STOP = 0.1, 1900, 0.2, 70
local CLACK_EVERY, CLACK_GAP, RATTLE_AT, RATTLE = 3, 0.07, 300, 0.6
local PULL_H, PULL_OUT, GRIP_W, GRIP_H, TUG, DRAG_FROM = 13, 7, 130, 20, 430, 4
-- the dust it shakes out: as it falls (seconds between motes) and at the slot as it lands
local DUST_EVERY, DUST_LAND, DUST = 0.045, 22, { 0.5, 0.45, 0.36 }
local QUARTER = math.pi / 2
-- the game's cannon cogs, as they are: the pipe's valve. { its art, its size, x, y, how fast it turns };
-- the door's run turns them (per pixel), a charm picked by a tooth's worth, eased
local COGS = { { "gear", 32, 602, 28, 1 } }
local COG_TURN, COG_PICK, COG_EASE = 0.012, math.pi / 3, 9
local DOME_ALPHA = 0.8
local Place = Media.Place

-- Draws a charm at its swing, hanging from its peg.
local function DrawCharm(s)
    local a = s.a
    local x, y = s.cx + math.sin(a) * PEG_HANG, CHARM_BAIL + math.cos(a) * PEG_HANG
    Place(s.icon, x, y)
    Place(s.shadow, x + SHADOW_X, y - SHADOW_Y)
    s.icon:SetRotation(a)
    s.shadow:SetRotation(a)
end

-- A charm's place on the shelves: its picture on its peg, its shadow, the ring round a peg whose charm
-- is in the viewer, the tag on the one you wear. (x, y): the peg, from the cabinet's top left.
local function Slot(parent, x, y, wide, onClick, onBrush)
    local s = CreateFrame("Frame", nil, parent)
    s:SetSize(wide, SLOT_TALL)
    s.cx, s.a, s.v = wide / 2, 0, 0
    s:SetPoint("TOP", parent, "TOPLEFT", x, CHARM_BAIL - y)
    s.lit = s:CreateTexture(nil, "BORDER")
    s.lit:SetTexture(Media.Tex("glow"))
    s.lit:SetBlendMode("ADD")
    s.lit:SetVertexColor(LIQUID[1], LIQUID[2], LIQUID[3], 0.5)
    s.lit:SetPoint("CENTER", s, "TOP", 0, -CHARM_SIZE / 2)
    s.lit:SetSize(CHARM_SIZE * 1.1, CHARM_SIZE * 1.1)
    s.lit:Hide()
    s.shadow = s:CreateTexture(nil, "ARTWORK", nil, 0)
    s.shadow:SetSize(CHARM_SIZE, CHARM_SIZE)
    s.shadow:SetVertexColor(0, 0, 0)
    s.shadow:SetAlpha(SHADOW)
    s.icon = s:CreateTexture(nil, "ARTWORK", nil, 1)
    s.icon:SetSize(CHARM_SIZE, CHARM_SIZE)
    s.tag = s:CreateTexture(nil, "ARTWORK", nil, 2)
    s.tag:SetTexture(Media.Tex("pegs/cabinet_tag"))
    s.tag:SetSize(TAG_SIZE, TAG_SIZE)
    s.tag:SetPoint("LEFT", s, "TOP", 2, -CHARM_BAIL)
    s.tag:Hide()
    s:EnableMouse(true)
    s:SetScript("OnEnter", function(f)
        TrinketTip(f, f.id, f.stamp)
        if f.stamp then f.lit:Show() end
        onBrush(f)
    end)
    s:SetScript("OnLeave", function(f)
        GameTooltip:Hide()
        f.lit:SetShown(f.picked and true or false)
    end)
    s:SetScript("OnMouseDown", function(f, button)
        if button == "LeftButton" then onClick(f) end
    end)
    DrawCharm(s)
    return s
end

-- The roll door over the shelves, in `cab`. It falls under its own weight, its slats curling round the
-- drum in the foot, lands and bounces, and leaves its pull at the slot, to tug or drag back up.
-- onPass(top) as it moves (top: its edge, from the cabinet's top); onLand() when it first comes down;
-- onMove() whenever it needs drawing. d is how far it has run, 0 shut to `run` down.
local function RollDoor(cab, onPass, onLand, onMove)
    local d = { d = 0, v = 0, slats = {} }
    local f = CreateFrame("Frame", nil, cab)
    f:SetSize(CAB_IW, DOOR_H)
    f:SetPoint("TOPLEFT", CAB_IX, -CAB_IY)
    f:SetFrameLevel(cab:GetFrameLevel() + 10)
    f:SetClipsChildren(true)
    d.frame = f
    local art = Media.Blp("pegs/cabinet_door")
    for i = 1, DOOR_SLATS do
        local t = f:CreateTexture(nil, "ARTWORK", nil, 0)
        t:SetTexture(art)
        t:SetTexCoord(0, 1, (i - 1) / DOOR_SLATS, i / DOOR_SLATS)
        t:SetSize(CAB_IW + 4, DOOR_PITCH)
        t:Hide()
        d.slats[i] = t
    end
    local pull = f:CreateTexture(nil, "ARTWORK", nil, 1)
    pull:SetTexture(Media.Blp("pegs/cabinet_pull"))
    pull:SetSize(CAB_IW, PULL_H)

    -- `u`: the door's length still out of the slot, measured along it; the last of it runs round the drum
    local curl = DOOR_ROLL * QUARTER
    local function Rise(u)
        if u >= curl then return DOOR_ROLL + u - curl end
        return DOOR_ROLL * math.sin(math.max(u, 0) / DOOR_ROLL)
    end
    local whole = DOOR_H - DOOR_ROLL + curl
    d.run = whole - DOOR_ROLL * math.asin(PULL_OUT / DOOR_ROLL)

    local grip = CreateFrame("Frame", nil, cab)
    grip:SetSize(GRIP_W, GRIP_H)
    grip:SetFrameLevel(f:GetFrameLevel() + 2)
    grip:EnableMouse(true)
    d.grip = grip

    function d.Draw(t)
        local out = whole - d.d
        local top = DOOR_H - Rise(out)
        Place(pull, CAB_IW / 2, top + PULL_H / 2)
        Place(grip, CAB_IX + CAB_IW / 2, CAB_IY + top + PULL_H / 2)
        local fast = t and math.abs(d.v) > RATTLE_AT
        for i, slat in ipairs(d.slats) do
            local u = out - DOOR_PITCH * (i + 0.5)
            if u <= 0 then
                if slat.on then slat.on = nil; slat:Hide() end
            else
                local x = CAB_IW / 2
                if fast then x = x + math.sin(i * 2.4 + t * 40) * RATTLE end
                -- (a slat round the drum is seen edge on, and in its shadow)
                local shade = u < curl and math.sin(u / DOOR_ROLL) or 1
                Place(slat, x, DOOR_H - Rise(u))
                if shade ~= slat.shade then
                    slat.shade = shade
                    slat:SetHeight(math.max(0.5, DOOR_PITCH * math.max(shade, 0.15)) + 0.5)
                    local v = 0.35 + 0.65 * shade
                    slat:SetVertexColor(v, v, v)
                end
                if not slat.on then slat.on = true; slat:Show() end
            end
        end
        onPass(CAB_IY + top)
    end

    local wait, age, clacks, lastClack, lastDust, opening = 0, 0, 0, 0, 0, false
    local function Clack()
        local now = GetTime()
        if now - lastClack < CLACK_GAP then return end
        lastClack = now
        Media.Play("pegs/sounds/fid_clack")
    end
    -- it comes down at last: all the way, or with a bounce left in it
    local function Landed(heavy)
        d.d = d.run
        if heavy then
            Media.Play("pegs/sounds/fid_thud")
            Media.Play("pegs/sounds/fid_box")
            onLand()
        else
            Clack()
        end
        if opening then
            opening = false
            f:EnableMouse(false)
        end
    end
    function d.Step(dt)
        if d.mode == "wait" then
            wait = wait - dt
            if wait <= 0 then d.mode = "fall" end
            return true
        elseif d.mode == "fall" then
            age = age + dt
            d.v = d.v + DOOR_G * dt
            d.d = d.d + d.v * dt
            local slat = math.floor(d.d / (DOOR_PITCH * CLACK_EVERY))
            if slat ~= clacks then
                clacks = slat
                Clack()
            end
            -- the dust shaken from it as it runs
            lastDust = lastDust + dt
            if lastDust >= DUST_EVERY and d.d < d.run and d.v > 0 then
                lastDust = 0
                onMove(DOOR_H - Rise(whole - d.d))
            end
            if d.d >= d.run then
                local hit = d.v
                Landed(hit > DOOR_STOP * 4)
                if hit > DOOR_STOP then
                    d.v = -hit * DOOR_BOUNCE
                else
                    d.v = 0
                    d.mode = nil
                end
            elseif d.d < 0 then
                d.d, d.v = 0, 0
            end
            d.Draw(age)
            return true
        elseif d.mode == "drag" then
            local top = cab:GetTop()
            if top then
                local _, y = GetCursorPosition()
                local Y = DOOR_H - (top - y / cab:GetEffectiveScale() - CAB_IY - d.grabAt)
                local u = Y >= DOOR_ROLL and Y - DOOR_ROLL + curl or DOOR_ROLL * math.asin(math.max(Y, 0) / DOOR_ROLL)
                local to = math.max(0, math.min(d.run, whole - u))
                if math.abs(to - d.pressed) >= DRAG_FROM then d.dragged = true end
                if d.dragged then d.d = to end
                d.Draw()
            end
            return true
        end
    end

    grip:SetScript("OnMouseDown", function(g, button)
        if button ~= "LeftButton" or opening then return end
        local top = cab:GetTop()
        if not top then return end
        local _, y = GetCursorPosition()
        d.grabAt = top - y / g:GetEffectiveScale() - CAB_IY - (DOOR_H - Rise(whole - d.d))
        d.pressed, d.dragged, d.v, d.mode = d.d, false, 0, "drag"
        d.onWake()
    end)
    grip:SetScript("OnMouseUp", function()
        if d.mode ~= "drag" then return end
        -- let go: it falls; a press that didn't drag is a tug, and throws it up
        if not d.dragged then d.v = -TUG end
        d.mode = "fall"
        d.onWake()
    end)

    -- Shut again, and let go in a moment.
    function d.Play()
        d.d, d.v, wait, age, clacks, lastDust = 0, 0, DOOR_WAIT, 0, 0, 0
        d.mode, opening = "wait", true
        f:EnableMouse(true)
        d.Draw()
    end
    -- Down at once (a click while it falls).
    function d.Skip()
        if not opening then return end
        d.v, d.mode = 0, nil
        Landed(true)
        d.Draw()
    end
    -- Put away with the page: down, and nothing more to come.
    function d.Stop()
        d.d, d.v, d.mode, opening = d.run, 0, nil, false
        f:EnableMouse(false)
        d.Draw()
    end
    f:SetScript("OnMouseDown", function() d.Skip() end)
    return d
end

-- What moves in the cabinet: the door, the dust and the charms on the swing. Only what is moving is
-- touched, and its driver sleeps once all of it has settled. m.rows: the charms by row, top first,
-- each with its y (a charm's middle, from the cabinet's top); m.slots: all of them.
local function Motion(cab)
    local m = { rows = {}, slots = {} }
    local swinging, lastClink, passed = {}, 0, 0
    local door
    local cogs, doorAt, pickAt, pickTo = {}, 0, 0, 0
    local function TurnCogs()
        local a = doorAt * COG_TURN + pickAt
        for i, c in ipairs(cogs) do K.TurnCog(c, a * COGS[i][5]) end
    end
    -- The cogs, on a frame of the cabinet's size.
    function m.MakeCogs(frame)
        for i, g in ipairs(COGS) do
            cogs[i] = K.Cog(frame, g[1], g[2], 1)
            K.PlaceCog(cogs[i], g[3], g[4])
        end
        TurnCogs()
    end
    local drive = CreateFrame("Frame", nil, cab)
    drive:Hide()
    local layer = CreateFrame("Frame", nil, cab)
    layer:SetAllPoints()
    layer:SetFrameLevel(cab:GetFrameLevel() + 14)
    local dust = ns.EndScreen.Particles(layer)

    function m.Kick(s, v)
        if not s.stamp or s.picked then return end
        s.v = s.v + v
        if not s.swing then
            s.swing = true
            swinging[#swinging + 1] = s
        end
        drive:Show()
    end
    -- A hand brushing past pushes it the way the hand is going.
    function m.Brush(s)
        if not s.stamp or s.picked then return end
        local x = GetCursorPosition()
        local mid = s:GetCenter()
        m.Kick(s, (mid and x / s:GetEffectiveScale() < mid) and KICK_BRUSH or -KICK_BRUSH)
        local now = GetTime()
        if now - lastClink >= CLINK_GAP then
            lastClink = now
            Media.Play("pegs/sounds/fid_peg")
        end
    end
    drive:SetScript("OnUpdate", function(f, dt)
        dt = math.min(dt, 0.05)
        local moving = door.Step(dt)
        dust.Update(dt)
        if pickAt ~= pickTo then
            pickAt = pickAt + (pickTo - pickAt) * math.min(1, dt * COG_EASE)
            if math.abs(pickTo - pickAt) < 0.004 then pickAt = pickTo end
            TurnCogs()
            moving = true
        end
        for i = #swinging, 1, -1 do
            local s = swinging[i]
            s.v = s.v + (-PEG_W * PEG_W * s.a - 2 * PEG_Z * PEG_W * s.v) * dt
            s.a = s.a + s.v * dt
            if math.abs(s.a) > PEG_MAX then
                s.a = s.a > 0 and PEG_MAX or -PEG_MAX
                s.v = 0
            end
            if math.abs(s.a) + math.abs(s.v) < 0.012 then
                s.a, s.v, s.swing = 0, 0, nil
                swinging[i] = swinging[#swinging]
                swinging[#swinging] = nil
            end
            DrawCharm(s)
        end
        if not moving and #swinging == 0 and dust.Count(true) == 0 then f:Hide() end
    end)

    -- A mote of dust `y` below the door's top, somewhere along its width.
    local function Mote(y, spread, up)
        dust.Add(CAB_IX + math.random() * CAB_IW, layer:GetHeight() - CAB_IY - y + (math.random() - 0.5) * spread,
            (math.random() - 0.5) * 22, (0.3 + 0.7 * math.random()) * up, 0.7 + 0.7 * math.random(), 5 + math.random() * 7, DUST, 0, true)
    end
    -- The door going by sets each row rocking; going back up, they wait for its next pass.
    local function Pass(top)
        doorAt = top
        TurnCogs()
        local rows = m.rows
        while rows[passed + 1] and rows[passed + 1].y < top do
            passed = passed + 1
            for k, s in ipairs(rows[passed]) do m.Kick(s, k % 2 == 0 and KICK_DOOR or -KICK_DOOR) end
        end
        while passed > 0 and rows[passed].y >= top do passed = passed - 1 end
    end
    -- Its landing shakes the whole cabinet.
    local function Land()
        for _, s in ipairs(m.slots) do m.Kick(s, math.random() < 0.5 and KICK_LAND or -KICK_LAND) end
        for _ = 1, DUST_LAND do Mote(DOOR_H - 6, 8, 34) end
    end
    door = RollDoor(cab, Pass, Land, function(y) Mote(y, 4, -26) end)
    door.onWake = function() drive:Show() end
    m.door = door

    -- A charm picked: the cogs move on a tooth.
    function m.Tick()
        pickTo = pickTo + COG_PICK
        drive:Show()
    end
    -- The door shut again, about to let go.
    function m.Play()
        passed = 0
        door.Play()
        drive:Show()
    end
    -- Back at rest and quiet, as the page goes.
    function m.Rest()
        door.Stop()
        dust.Clear()
        for i = #swinging, 1, -1 do
            local s = swinging[i]
            s.a, s.v, s.swing = 0, 0, nil
            DrawCharm(s)
            swinging[i] = nil
        end
        drive:Hide()
    end
    return m
end

function Trinkets.Build(module, onBack)
    local overlay = module.overlay
    local page = overlay:AddPage("trinkets")
    local win = ns.Window
    -- the window takes the sidebar's room, and the picture runs past the field out to the border
    local function Width(wide, clips)
        module.wide = wide
        win.field:SetClipsChildren(clips)
        win:ApplyFold()
    end
    local motion
    page:SetScript("OnShow", function()
        Width(CAB_FIELD, false)
        if motion then motion.Play() end
    end)
    page:SetScript("OnHide", function()
        Width(nil, true)
        if motion then motion.Rest() end
    end)

    local cab = CreateFrame("Frame", nil, page)
    cab:SetPoint("TOPLEFT", win.field, "TOPLEFT", -ns.Table.RAIL, 0)
    cab:SetPoint("BOTTOMRIGHT", win.ground, "BOTTOMRIGHT")
    cab:EnableMouse(true)
    cab:SetScript("OnMouseDown", function() if motion then motion.door.Skip() end end)
    local back = cab:CreateTexture(nil, "BACKGROUND")
    back:SetAllPoints()

    local title = Words(cab, 18, GOLD, "CENTER")
    title:SetPoint("CENTER", cab, "TOP", 0, -23)
    Widgets.OnRefresh(function() title:SetText(L.AP_TRINKETS) end)
    local hint = Widgets.LocalizedText(cab, 9, "gray", "AP_T_NO_IMPACT")
    hint:SetPoint("CENTER", cab, "BOTTOM", 0, 17)

    -- the viewer: the charm's window, then the glass and the ring's paint laid over whatever swings
    local niche = CreateFrame("Frame", nil, cab)
    niche:SetSize(2 * PORT_R, 2 * PORT_R)
    niche:SetPoint("TOPLEFT", PORT_X - PORT_R, PORT_R - PORT_Y)
    if niche.SetClipsChildren then niche:SetClipsChildren(true) end
    local rig = AP.Charm.New(niche, PORT_R, PORT_R - CHARM_DROP * PORT_SCALE, PORT_SCALE)
    page.rig = rig
    local glass = CreateFrame("Frame", nil, cab)
    glass:SetSize(PORT_CROP, PORT_CROP)
    glass:SetPoint("CENTER", niche)
    glass:SetFrameLevel(niche:GetFrameLevel() + 2)
    local dome = glass:CreateTexture(nil, "ARTWORK", nil, 0)
    dome:SetPoint("CENTER")
    dome:SetSize(2.04 * PORT_R, 2.04 * PORT_R)
    dome:SetAlpha(DOME_ALPHA)
    -- the cogs turn over the paint
    local cogLayer = CreateFrame("Frame", nil, cab)
    cogLayer:SetAllPoints()
    cogLayer:SetFrameLevel(glass:GetFrameLevel() + 1)
    local port = glass:CreateTexture(nil, "ARTWORK", nil, 1)
    port:SetAllPoints()
    local function InNiche()
        local l, t = niche:GetLeft(), niche:GetTop()
        if not (l and t) then return end
        local x, y = GetCursorPosition()
        local sc = niche:GetEffectiveScale()
        return x / sc - l, t - y / sc
    end
    niche:EnableMouse(true)
    niche:SetScript("OnMouseDown", function(_, button)
        if button ~= "LeftButton" then return end
        local x, y = InNiche()
        if rig:Over(x, y) then
            rig:Flick(x - rig.x)
            Media.Play("pegs/sounds/fid_coin")
        end
    end)
    niche:SetScript("OnUpdate", function(_, dt)
        local x, y = InNiche()
        if x then rig:Hover(x, y, VIEW_BRUSH) end
        rig:Update(math.min(dt, 0.1))
    end)

    -- the nameplate under it
    local textW = PLATE_W - 2 * PLATE_PAD
    local name = Words(cab, 13, GOLD, "CENTER")
    name:SetPoint("TOP", cab, "TOPLEFT", PORT_X, -(PLATE_Y + PLATE_PAD))
    name:SetWidth(textW)
    name:SetWordWrap(true)
    local kind = Words(cab, 10, BODY, "CENTER")
    kind:SetPoint("TOP", name, "BOTTOM", 0, -4)
    kind:SetWidth(textW)
    kind:SetWordWrap(true)
    local stamp = Words(cab, 9, DIM, "CENTER")
    stamp:SetPoint("TOP", kind, "BOTTOM", 0, -4)
    stamp:SetWidth(textW)
    stamp:SetWordWrap(true)
    local total = Words(cab, 13, GOLD, "CENTER")
    total:SetPoint("CENTER", cab, "TOPLEFT", PORT_X, -TALLY_Y)
    local leave = Widgets.Button(cab, 104, 24, "BACK", onBack)
    leave:SetPoint("BOTTOM", cab, "BOTTOMLEFT", PORT_X, BACK_Y)

    -- the boiler: the gauge and the drum counting what it holds
    local tube = Gauge(cab, METER_W, METER_H)
    tube:SetPoint("TOP", cab, "TOPLEFT", METER_X, -METER_Y)
    tube:EnableMouse(true)
    tube:SetScript("OnEnter", function(f)
        GameTooltip:SetOwner(f, "ANCHOR_RIGHT")
        GameTooltip:SetText(L.AP_T_FILL_TIP, 1, 1, 1)
        GameTooltip:Show()
    end)
    tube:SetScript("OnLeave", function() GameTooltip:Hide() end)
    page.gauge = tube
    local drum = {}
    for i, x in ipairs(DRUM_CELLS) do
        local d = cab:CreateFontString(nil, "OVERLAY")
        d:SetFontObject(Media.Font(15, "white", ""))
        d:SetTextColor(INK[1], INK[2], INK[3])
        d:SetPoint("CENTER", cab, "TOPLEFT", x, -DRUM_Y)
        drum[i] = d
    end
    local caption = Widgets.LocalizedText(cab, 9, "gray", "AP_T_FILL_TIP")
    caption:SetPoint("CENTER", cab, "TOPLEFT", METER_X - 5, -CAPTION_Y)

    local selected, slots, heads
    local wear
    local Refresh

    local function Show(id)
        selected = id
        local t = Data()
        local item = id and Trinkets.BY_ID[id]
        rig:Set(item)
        if item then
            local c = Rgb(item.rarity)
            name:SetText(L["AP_T_" .. id])
            name:SetTextColor(c[1], c[2], c[3])
            kind:SetText(item.final and L.AP_T_FINAL or L.AP_T_KIND:format(RarityWord(item.rarity)))
            local st = t and t.found[id]
            local m = st and AP.MASTERS[st.m]
            stamp:SetText(st and L.AP_T_STAMP:format((date or os.date)("%d %b %Y", st.t or 0), m and L[m.name] or "", Num(st.s)) or "")
        else
            name:SetText(L.AP_T_EMPTY)
            name:SetTextColor(DIM[1], DIM[2], DIM[3])
            kind:SetText("")
            stamp:SetText("")
        end
        wear:SetShown(item ~= nil)
        wear:SetText(id and id == Trinkets.Worn() and L.AP_T_TAKE_OFF or L.AP_T_WEAR)
    end

    wear = Widgets.Button(cab, 104, 24, nil, function()
        if not selected then return end
        Trinkets.Wear(selected ~= Trinkets.Worn() and selected or false)
        Media.Play("pegs/sounds/fid_coin")
        rig:Nudge(1, 0.5)
        Refresh()
    end)
    wear:SetPoint("BOTTOM", cab, "TOPLEFT", PORT_X, -(PLATE_Y + PLATE_H - PLATE_PAD))

    -- (the art and the slots come the first time the cabinet opens)
    local function Pick(s)
        if not s.stamp then return end
        local before = selected
        Show(s.id)
        rig:Nudge(1, 0.6)
        Refresh()
        -- the one it replaces goes back on its peg, still swinging
        if before ~= s.id then
            motion.Tick()
            for _, o in ipairs(slots) do
                if o.id == before then motion.Kick(o, KICK_BACK) end
            end
        end
    end
    local function Make()
        back:SetTexture(Media.Blp("pegs/cabinet_back"))
        dome:SetTexture(Media.Tex("pegs/dome"))
        port:SetTexture(Media.Blp("pegs/cabinet_port"))
        motion = Motion(cab)
        motion.MakeCogs(cogLayer)
        page.door = motion.door
        slots, heads = motion.slots, {}
        local y = CAB_IY
        for s = #Trinkets.SHELVES, 1, -1 do
            local shelf = Trinkets.SHELVES[s]
            local head = Words(cab, 10, Rgb(shelf.rarity), "CENTER")
            head:SetPoint("CENTER", cab, "TOPLEFT", CAB_IX + CAB_IW / 2, -(y + CAB_SIGN + 1))
            heads[#heads + 1] = { head = head, shelf = shelf }
            y = y + CAB_LIP
            -- what hangs here, in order: the rarest shelf has the last piece at its middle
            local ids = {}
            for _, item in ipairs(shelf.items) do ids[#ids + 1] = item[1] end
            if s == #Trinkets.SHELVES then table.insert(ids, math.ceil(#ids / 2) + 1, Trinkets.FINAL[1]) end
            local at = 0
            for r, n in ipairs(CAB_ROWS[shelf.rarity]) do
                local step = n >= 12 and 34 or (CAB_IW - 30) / n
                local x0 = CAB_IX + (CAB_IW - step * (n - 1)) / 2
                local row = { y = y + (r - 1) * CAB_ROW + CAB_PEG + PEG_HANG }
                motion.rows[#motion.rows + 1] = row
                for k = 1, n do
                    local slot = Slot(cab, x0 + (k - 1) * step, y + (r - 1) * CAB_ROW + CAB_PEG, math.min(step, CHARM_SIZE), Pick, motion.Brush)
                    row[k] = slot
                    slot.id = ids[at + k]
                    TrinketIcon(slot.icon, slot.id)
                    TrinketIcon(slot.shadow, slot.id)
                    slots[#slots + 1] = slot
                end
                at = at + n
            end
            y = y + #CAB_ROWS[shelf.rarity] * CAB_ROW
        end
    end

    Refresh = function()
        local t = Data()
        if not t then return end
        local worn = Trinkets.Worn()
        wear:SetText(selected and selected == worn and L.AP_T_TAKE_OFF or L.AP_T_WEAR)
        for _, s in ipairs(slots) do
            local st = t.found[s.id]
            s.stamp = st
            s.picked = st and s.id == selected
            if st then
                s.icon:SetVertexColor(1, 1, 1)
                s.icon:SetAlpha(1)
            else
                -- only its black shape on the board, to wonder at
                s.icon:SetVertexColor(0, 0, 0)
                s.icon:SetAlpha(BLACK)
            end
            -- the charm in the viewer has left its peg
            s.icon:SetShown(not s.picked)
            s.shadow:SetShown(st and not s.picked and true or false)
            s.lit:SetShown(s.picked and true or false)
            s.tag:SetShown(st and s.id == worn and true or false)
        end
        for _, h in ipairs(heads) do
            local got = 0
            for _, item in ipairs(h.shelf.items) do if t.found[item[1]] then got = got + 1 end end
            h.head:SetText(("%s  %d / %d"):format(RarityWord(h.shelf.rarity), got, #h.shelf.items))
            -- a shelf complete: its sign turns gold
            local c = got >= #h.shelf.items and GOLD or Rgb(h.shelf.rarity)
            h.head:SetTextColor(c[1], c[2], c[3])
        end
    end

    page.refresh = function()
        local first = not slots
        if first then Make() end
        local t = Data()
        if not t then return end
        tube.Draw(t.fill)
        local count = ("%03d"):format(math.floor(t.fill))
        for i, d in ipairs(drum) do d:SetText(count:sub(i, i)) end
        total:SetText(("%d / %d"):format(Trinkets.Count(), Trinkets.TOTAL))
        -- what you wear is in the viewer; failing that the last you looked at
        local on = Trinkets.Worn() or (selected and t.found[selected] and selected)
        if not on then
            for _, shelf in ipairs(Trinkets.SHELVES) do
                for _, item in ipairs(shelf.items) do
                    if t.found[item[1]] then on = item[1] end
                end
            end
        end
        Show(on)
        rig:Rest()
        Refresh()
        -- (it won't get its OnShow in time, the first time)
        if first then motion.Play() end
    end
    page.slots = function() return slots end
    page.wear = wear
    page.selected = function() return selected end
    return page
end
