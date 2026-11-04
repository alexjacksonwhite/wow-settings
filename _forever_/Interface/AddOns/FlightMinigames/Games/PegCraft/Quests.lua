local _, ns = ...
-- Peg'gul's weekly quests: another way to earn Cogs. Each week deals WEEKLY quests from the pool
-- (the same ones for everyone, drawn from the week's reset), which fill in on their own as you play.
-- A quest done is turned in on its page for its Cogs; finishing every quest of the week pays BONUS
-- more. Whatever is done but not turned in when the week turns over is paid in then.
--
-- Saved account-wide beside the wallet, in ns.db.cosmetics.quests:
--   week   the week's key (its reset, in hours)
--   list   { { id, n = progress, paid, master } } in the order shown
--   bonus  true once the week's bonus is paid
-- and ns.db.cosmetics.quested, the lifetime Cogs paid by quests (Cosmetics' allowance counts it).

local AP = ns.PegCraft
local Game, K = AP.Game, AP.K
local Widgets, Media, L = ns.Widgets, ns.Media, ns.L
local Module = AP.Module

local Quests = {}
AP.Quests = Quests

Quests.WEEKLY = 6           -- quests dealt a week
Quests.BONUS = 1000         -- Cogs for turning in every one of them
local ICON = "Interface\\Icons\\"
-- the pool: what counts, how many, and the Cogs it pays
Quests.POOL = {
    { id = "wins",      goal = 4,   cogs = 1000, icon = "INV_Misc_Head_Dragon_01" },
    { id = "class",     goal = 2,   cogs = 1000 },                       -- (the week's class: its icon)
    { id = "boards",    goal = 60,  cogs = 1000, icon = "INV_Misc_Map_01" },
    { id = "legendary", goal = 600, cogs = 750, icon = "INV_Misc_Gem_Topaz_02" },
    { id = "upgrade",   goal = 12,  cogs = 750, icon = "Spell_ChargePositive" },
    { id = "trade",     goal = 24,  cogs = 750, icon = "INV_Misc_Bag_10" },
    { id = "catch",     goal = 50,  cogs = 750, icon = "INV_Misc_Orb_01" },
    { id = "shatter",   goal = 24,  cogs = 750, icon = "INV_Misc_Gem_Diamond_01" },
    { id = "style",     goal = 30,  cogs = 750, icon = "Ability_Marksmanship" },
}
-- one for each enhanced peg (peg.mod) and each enchanted one (peg.enchant): lit so many times.
-- No more than PEG_WEEKLY of these a week, so the week keeps some of the rest.
Quests.PEG_GOAL, Quests.PEG_COGS, Quests.PEG_WEEKLY = 50, 750, 2
local ENCHANT_ICONS = { crusader = "Spell_Holy_HolySmite", fiery = "Spell_Fire_Immolation", mongoose = "Ability_Rogue_Sprint" }
for _, kind in ipairs(Game.ENHANCEMENTS) do
    table.insert(Quests.POOL, { id = "mod_" .. kind, mod = kind, peg = true, goal = Quests.PEG_GOAL, cogs = Quests.PEG_COGS, icon = K.MOD_ICONS[kind] })
end
for _, kind in ipairs(Game.ENCHANTS) do
    table.insert(Quests.POOL, { id = "ench_" .. kind, enchant = kind, peg = true, goal = Quests.PEG_GOAL, cogs = Quests.PEG_COGS, icon = ENCHANT_ICONS[kind] })
end
Quests.BY_ID = {}
for i, q in ipairs(Quests.POOL) do q.order = i; Quests.BY_ID[q.id] = q end

-- The week ---------------------------------------------------------------------------------

local WEEK = 7 * 86400
local ANCHOR = 5 * 86400 + 15 * 3600        -- a Tuesday, 15:00 UTC: the reset when the client can't say

-- When the next weekly reset comes (server time), and how long until it.
function Quests.NextReset()
    local now = GetServerTime and GetServerTime() or time()
    local left = C_DateAndTime and C_DateAndTime.GetSecondsUntilWeeklyReset and C_DateAndTime.GetSecondsUntilWeeklyReset()
    if not left or left <= 0 or left > WEEK then left = WEEK - (now - ANCHOR) % WEEK end
    return now + left, left
end

local function WeekKey() return math.floor(Quests.NextReset() / 3600 + 0.5) end

-- The week's quests, drawn from the pool with the week as the seed (the game's own dice untouched).
local function Deal(key)
    local x = key % 2147483646 + 1
    local function Roll(n) x = x * 16807 % 2147483647; return x % n + 1 end
    local pool = {}
    for i, q in ipairs(Quests.POOL) do pool[i] = q end
    local picked, pegs = {}, 0
    while #picked < Quests.WEEKLY and #pool > 0 do
        local q = table.remove(pool, Roll(#pool))
        if not q.peg or pegs < Quests.PEG_WEEKLY then
            picked[#picked + 1] = q
            if q.peg then pegs = pegs + 1 end
        end
    end
    table.sort(picked, function(a, b) return a.order < b.order end)
    local master = Game.MASTERS[Roll(#Game.MASTERS)]
    local list = {}
    for i, q in ipairs(picked) do list[i] = { id = q.id, n = 0, master = q.id == "class" and master or nil } end
    return list
end

Quests._Deal = Deal      -- (for the tests)

local function Pay(c, n)
    ns.Cosmetics.Add(n)
    c.quested = (tonumber(c.quested) or 0) + n
end

-- This week's quests (dealt fresh when the week has turned, last week's done ones paid in first).
local function Data()
    local c = ns.Cosmetics.Data()
    if not c then return end
    local key = WeekKey()
    local d = c.quests
    if type(d) ~= "table" or type(d.list) ~= "table" then d = nil end
    if d and d.week ~= key then
        local all = #d.list > 0
        for _, e in ipairs(d.list) do
            local q = Quests.BY_ID[e.id]
            if q and not e.paid and (e.n or 0) >= q.goal then e.paid = true; Pay(c, q.cogs) end
            if not e.paid then all = false end
        end
        if all and not d.bonus then Pay(c, Quests.BONUS) end
        d = nil
    end
    if not d then
        d = { week = key, list = Deal(key) }
        c.quests = d
    end
    for i, e in ipairs(d.list) do
        if not Quests.BY_ID[e.id] then
            local held = {}
            for _, o in ipairs(d.list) do held[o.id] = true end
            for _, q in ipairs(Deal(key + i)) do
                if not held[q.id] then d.list[i] = q; break end
            end
            if not Quests.BY_ID[d.list[i].id] then table.remove(d.list, i) end
            break
        end
    end
    return d, c
end
Quests.Data = Data

function Quests.On() return ns.Cosmetics.On() end

function Quests.Done(e)
    local q = Quests.BY_ID[e.id]
    return q ~= nil and (e.n or 0) >= q.goal
end

-- How many quests (and the bonus) are done but not yet turned in.
function Quests.Ready()
    if not Quests.On() then return 0 end
    local d = Data()
    if not d then return 0 end
    local n, all = 0, true
    for _, e in ipairs(d.list) do
        if Quests.Done(e) and not e.paid then n = n + 1 end
        if not e.paid then all = false end
    end
    if all and not d.bonus then n = n + 1 end
    return n
end

-- Turns in quest `i` (or the bonus: "bonus"); the Cogs paid, or nil.
function Quests.TurnIn(i)
    local d, c = Data()
    if not d then return end
    if i == "bonus" then
        for _, e in ipairs(d.list) do if not e.paid then return end end
        if d.bonus then return end
        d.bonus = true
        Pay(c, Quests.BONUS)
        return Quests.BONUS
    end
    local e = d.list[i]
    if not e or e.paid or not Quests.Done(e) then return end
    e.paid = true
    local cogs = Quests.BY_ID[e.id].cogs
    Pay(c, cogs)
    return cogs
end

-- Progress ---------------------------------------------------------------------------------

local function Add(id, n, master)
    if not Quests.On() then return end
    local d = Data()
    if not d then return end
    for _, e in ipairs(d.list) do
        if e.id == id and not e.paid and (not e.master or e.master == master) then
            local q = Quests.BY_ID[id]
            e.n = math.min(q.goal, (e.n or 0) + (n or 1))
        end
    end
end

-- A game's events (Module.CountStat: your own boards, duels included).
function Quests.Event(name, data)
    if name == "levelClear" then Add("boards")
    elseif name == "hit" then
        local peg = data and data.peg
        if not peg then return end
        if peg.kind == "orange" then Add("legendary") end
        if peg.mod then Add("mod_" .. peg.mod) end
        if peg.enchant then Add("ench_" .. peg.enchant) end
    elseif name == "bucket" then Add("catch")
    elseif name == "bag" then
        if data and data.buff == "shop" then Add("trade") end
    elseif name == "buff" then
        if data and data.upgraded then Add("upgrade") end
    elseif name == "shatter" then Add("shatter")
    elseif name == "style" then Add("style")
    elseif name == "sold" then Add("sell") end
end

-- A run won (not a lone board from the level select): the week's class counts it in Roguelike only.
function Quests.RunWon(g)
    if not g or g.single or g.duel then return end
    Add("wins")
    if not g.classic then Add("class", 1, g.master) end
end

-- Pieces ---------------------------------------------------------------------------------

local BOARD_W, BOARD_H = 408, 428
local PAD = 22
local TEXT_W = BOARD_W - 2 * PAD
local TOP = 96                      -- the quests start this far under the board's top
local ROW_H, ROW_GAP = 35, 4
local CACHE_H = 50
local BAR_W, BAR_H = 150, 8
local GOLD, BODY, DIM = K.GOLD, { 0.86, 0.85, 0.82 }, { 0.62, 0.58, 0.5 }
local BRONZE, BRONZE_LIT = { 0.62, 0.47, 0.25 }, { 0.86, 0.66, 0.3 }
local GREEN, PAID = { 0.25, 1, 0.25 }, { 0.55, 0.78, 0.5 }
local ORANGE = { 1, 0.5, 0 }
local READY_ICON = "Interface\\GossipFrame\\ActiveQuestIcon"      -- the yellow ? of a quest to turn in
-- the yellow ?: the client's crisp atlas where it has one, else the old gossip icon
local function ReadyMark(tex)
    if Widgets.HasAtlas("QuestTurnin") then tex:SetAtlas("QuestTurnin") else tex:SetTexture(READY_ICON) end
end
local CHECK = "Interface\\RaidFrame\\ReadyCheck-Ready"
-- the achievement bar: its rim (silver, tinted bronze) round the reputation bar's glossy fill
local BAR_RIM = "Interface\\AchievementFrame\\UI-Achievement-ProgressBar-Border"
local BAR_FILL = "Interface\\PaperDollInfoFrame\\UI-Character-Skills-Bar"
local SPARK = "Interface\\CastingBar\\UI-CastingBar-Spark"
local RIM_OUT = 7                   -- how far the rim stands out of the bar
local FILL_GOLD, FILL_GREEN, RIM_TINT = { 1, 0.68, 0.12 }, { 0.15, 0.75, 0.12 }, { 1, 0.8, 0.52 }
-- the motion: the bars fill as the page shows, row after row; a quest done breathes; a turn-in
-- stamps its check with a flash and a sheen across its card
local FILL_FOR, FILL_STEP, PULSE_RATE, FLASH_FOR, STAMP = 0.6, 0.06, 2.6, 0.7, 2.2

local function Num(n) return ns.FormatNumber(math.floor(n or 0)) end
local function Ease(q) q = 1 - q; return 1 - q * q * q end

-- The client's atlas `name` on `tex` if it has it (true), else nothing (false).
local function Atlas(tex, name)
    if not Widgets.HasAtlas(name) then return false end
    tex:SetAtlas(name)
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

local function Paint(fs, rgb) fs:SetTextColor(rgb[1], rgb[2], rgb[3]) end

-- A 1-pixel line round the inside of `parent`; .Color(rgb, a) recolours it.
local function Edge(parent, layer, sub)
    local lines = {}
    for _, side in ipairs({ { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true }, { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
        local t = parent:CreateTexture(nil, layer, nil, sub)
        t:SetPoint(side[1]); t:SetPoint(side[2])
        if side[3] then t:SetHeight(1) else t:SetWidth(1) end
        lines[#lines + 1] = t
    end
    return { Color = function(rgb, a) for _, t in ipairs(lines) do t:SetColorTexture(rgb[1], rgb[2], rgb[3], a) end end }
end

local function ClassName(master)
    local m = AP.MASTERS[master]
    if not m then return "" end
    local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[m.class]
    local hex = c and ("|cff%02x%02x%02x"):format(c.r * 255, c.g * 255, c.b * 255) or "|cffffffff"
    return hex .. L[m.name] .. "|r"
end

-- "3d 4h", "5h 20m", "12m"
local function Left(secs)
    secs = math.max(0, math.floor(secs))
    local d, h, m = math.floor(secs / 86400), math.floor(secs % 86400 / 3600), math.floor(secs % 3600 / 60)
    if d > 0 then return L.AP_Q_DH:format(d, h) end
    if h > 0 then return L.AP_Q_HM:format(h, m) end
    return L.AP_Q_M:format(math.max(1, m))
end

function Quests.Objective(e)
    local q = Quests.BY_ID[e.id]
    if not q then return "" end
    if e.id == "class" then return L.AP_Q_CLASS:format(Num(q.goal), ClassName(e.master)) end
    if q.mod then return L.AP_Q_MOD:format(Num(q.goal), L["AP_KW_" .. q.mod:upper()]) end
    if q.enchant then return L.AP_Q_ENCH:format(Num(q.goal), L["AP_ENCH_" .. q.enchant:upper()]) end
    return L["AP_Q_" .. e.id:upper()]:format(Num(q.goal))
end

-- What counts toward it, for its tooltip.
function Quests.Tip(e)
    local q = Quests.BY_ID[e.id]
    if q.mod then return L.AP_Q_MOD_TIP end
    if q.enchant then return L.AP_Q_ENCH_TIP end
    return L["AP_Q_" .. e.id:upper() .. "_TIP"]
end

-- The achievement bar, `w` by `h` inside its rim, its count written on it. f.Set(frac, full, text)
-- gives what it shows (gold filling, green once full); f.Draw(q) draws q of that, for the fill-in
-- as the page shows; f.glow lights round it.
local function Bar(parent, w, h)
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(w, h)
    f.glow = f:CreateTexture(nil, "BACKGROUND", nil, 0)
    if Atlas(f.glow, "bonusobjectives-bar-glow") then
        f.glow:SetPoint("TOPLEFT", -13, 11)
        f.glow:SetPoint("BOTTOMRIGHT", 13, -11)
    end
    f.glow:Hide()
    local back = f:CreateTexture(nil, "BACKGROUND", nil, 1)
    back:SetAllPoints()
    back:SetColorTexture(0, 0, 0, 0.7)
    local fill = f:CreateTexture(nil, "ARTWORK", nil, 0)
    fill:SetTexture(BAR_FILL)
    fill:SetPoint("TOPLEFT")
    fill:SetPoint("BOTTOMLEFT")
    local spark = f:CreateTexture(nil, "ARTWORK", nil, 2)
    spark:SetTexture(SPARK)
    spark:SetBlendMode("ADD")
    spark:SetSize(12, h + 12)
    -- the rim in three: its caps kept, its middle stretched (the art is 224 by 24 of 256 by 32)
    local rimH = h + 2 * RIM_OUT
    local cap = rimH * 16 / 24
    for _, piece in ipairs({ { "TOPLEFT", -RIM_OUT, 0, 16 }, { "TOPRIGHT", RIM_OUT, 208, 224 }, { nil, 0, 16, 208 } }) do
        local t = f:CreateTexture(nil, "ARTWORK", nil, 3)
        t:SetTexture(BAR_RIM)
        t:SetTexCoord(piece[3] / 256, piece[4] / 256, 0, 24 / 32)
        t:SetVertexColor(RIM_TINT[1], RIM_TINT[2], RIM_TINT[3])
        t:SetHeight(rimH)
        if piece[1] then
            t:SetPoint(piece[1], piece[2], RIM_OUT)
            t:SetWidth(cap)
        else
            t:SetPoint("TOPLEFT", cap - RIM_OUT, RIM_OUT)
            t:SetPoint("TOPRIGHT", RIM_OUT - cap, RIM_OUT)
        end
    end
    f.count = Words(f, 10, BODY, "CENTER")
    f.count:SetPoint("CENTER", 0, 0)
    f.frac = 0
    function f.Draw(q)
        local frac = f.frac * q
        fill:SetShown(frac > 0)
        fill:SetWidth(math.max(0.01, w * frac))
        fill:SetTexCoord(0, math.max(0.01, frac), 0, 1)
        spark:SetShown(frac > 0 and frac < 1)
        spark:SetPoint("CENTER", f, "LEFT", w * frac, 0)
    end
    function f.Set(frac, full, text)
        f.frac = math.max(0, math.min(1, frac))
        local c = full and FILL_GREEN or FILL_GOLD
        fill:SetVertexColor(c[1], c[2], c[3])
        f.count:SetText(text)
        f.Draw(1)
    end
    return f
end

-- The Cogs a quest pays, as loot: the cog in an item slot of `size`, the sum beside it.
-- .Grey(on) dims it once the quest is turned in.
local function Reward(parent, size, textSize)
    local slot = CreateFrame("Frame", nil, parent)
    slot:SetSize(size, size)
    Widgets.ActionArt(slot, size, true)
    Widgets.ActionFilled(slot, true)
    slot.icon:SetTexture(ICON .. "INV_Misc_Gear_01")
    slot.sum = Words(slot, textSize, GOLD, "RIGHT")
    slot.sum:SetPoint("RIGHT", slot, "LEFT", -6, 0)
    function slot.Grey(on)
        slot.icon:SetDesaturated(on)
        slot.icon:SetAlpha(on and 0.55 or 1)
        Paint(slot.sum, on and DIM or GOLD)
    end
    return slot
end

-- What every card has: its edge (bright, with a warm wash, while it waits to be turned in), the
-- Turn In button with the reward beside it, a layer over its art for the check, and a turn-in's
-- starburst and sheen. `bare` cards (the cache, on its own banner) keep no edge.
local function Dress(r, onTurnIn, rewardSize, textSize, bare)
    local edge = not bare and Edge(r, "BACKGROUND", 4)
    r.warm = r:CreateTexture(nil, "BACKGROUND", nil, 3)
    r.warm:SetAllPoints()
    Media.Gradient(r.warm, "HORIZONTAL", { 1, 0.75, 0.25, 0.26 }, { 1, 0.75, 0.25, 0 })
    r.button = Widgets.Button(r, 66, 22, "AP_Q_TURN_IN", function() onTurnIn(r.index) end, 11)
    r.button:SetPoint("RIGHT", -6, 0)
    r.reward = Reward(r, rewardSize, textSize)
    r.top = CreateFrame("Frame", nil, r)
    r.top:SetAllPoints()
    r.top:SetFrameLevel(r:GetFrameLevel() + 6)
    r.check = r.top:CreateTexture(nil, "OVERLAY", nil, 1)
    if not Atlas(r.check, "worldquest-tracker-checkmark") then r.check:SetTexture(CHECK) end
    r.burst = r.top:CreateTexture(nil, "OVERLAY", nil, 2)
    if not Atlas(r.burst, "bonusobjectives-bar-starburst") then r.burst:SetTexture("Interface\\Cooldown\\star4") end
    r.burst:SetBlendMode("ADD")
    r.burst:SetVertexColor(1, 0.85, 0.45)
    r.burst:Hide()
    local clip = CreateFrame("Frame", nil, r)
    clip:SetAllPoints()
    clip:SetFrameLevel(r:GetFrameLevel() + 5)
    clip:SetClipsChildren(true)
    r.sheen = clip:CreateTexture(nil, "OVERLAY")
    if not Atlas(r.sheen, "bonusobjectives-bar-sheen") then
        r.sheen:SetTexture(Media.Tex("glow"))
        r.sheen:SetVertexColor(1, 0.9, 0.7)
    end
    r.sheen:SetBlendMode("ADD")
    r.sheen:SetSize(70, r:GetHeight())
    r.sheen:Hide()
    r:SetScript("OnEnter", function(self)
        if not self.tip then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        self.tip()
        GameTooltip:Show()
    end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)

    -- ready: done, waiting to be turned in; paid: turned in
    function r.State(ready, paid)
        r.ready = ready
        r.warm:SetShown(ready)
        if edge then edge.Color(ready and BRONZE_LIT or BRONZE, ready and 0.95 or 0.45) end
        r.button:SetShown(ready)
        r.reward:ClearAllPoints()
        if ready then
            r.reward:SetPoint("RIGHT", r.button, "LEFT", -6, 0)
        else
            r.reward:SetPoint("RIGHT", -10, 0)
        end
        r.reward.Grey(paid)
        if not r.flashT then r.check:SetShown(paid) end
    end
    -- a turn-in: the check stamps down in a starburst, a sheen runs across the card
    function r.Flash()
        r.flashT = 0
        r.check:Show()
        r.burst:Show()
        r.sheen:Show()
    end
    -- each frame while the page plays (`t` since it showed, this card's bar filling `delay` after):
    -- whether it still moves
    function r.Tick(t, delay)
        local busy = false
        if r.bar then
            local q = math.max(0, math.min(1, (t - delay) / FILL_FOR))
            r.bar.Draw(Ease(q))
            busy = q < 1
        end
        if r.ready then
            local a = 0.7 + 0.3 * math.sin(t * PULSE_RATE)
            r.warm:SetAlpha(a)
            r.Pulse(a)
            busy = true
        end
        if r.flashT then
            r.flashT = r.flashT + t - (r.lastT or t)
            local q = math.min(1, r.flashT / FLASH_FOR)
            local w, h = r.checkW, r.checkH
            local s = 1 + (STAMP - 1) * (1 - Ease(math.min(1, q * 1.8)))
            r.check:SetSize(w * s, h * s)
            r.check:SetAlpha(math.min(1, q * 4))
            local b = 1.5 + 4.5 * Ease(q)
            r.burst:SetSize(w * b, w * b)
            r.burst:SetAlpha(1 - q * q)
            r.sheen:SetPoint("CENTER", r, "LEFT", -40 + (r:GetWidth() + 80) * Ease(q), 0)
            r.sheen:SetAlpha(1 - q * q)
            if q >= 1 then
                r.flashT = nil
                r.check:SetSize(w, h)
                r.burst:Hide()
                r.sheen:Hide()
            end
            busy = true
        end
        r.lastT = t
        return busy
    end
    -- the check's resting size and spot (the starburst flashes round it)
    function r.PlaceCheck(w, h, ...)
        r.checkW, r.checkH = w, h
        r.check:SetSize(w, h)
        r.check:SetPoint(...)
        r.burst:SetPoint("CENTER", r.check, "CENTER")
    end
end

-- A quest card: its icon, what to do, the bar of how far along, and its reward (with Turn In
-- beside it once done).
local function Card(parent, y, onTurnIn)
    local r = CreateFrame("Frame", nil, parent)
    r:SetPoint("TOPLEFT", 0, -y)
    r:SetSize(TEXT_W, ROW_H)
    local back = r:CreateTexture(nil, "BACKGROUND", nil, 1)
    back:SetAllPoints()
    Media.Gradient(back, "VERTICAL", { 0, 0, 0, 0.28 }, { 0, 0, 0, 0.55 })
    local shine = r:CreateTexture(nil, "BACKGROUND", nil, 5)
    shine:SetPoint("TOPLEFT", 1, -1)
    shine:SetPoint("TOPRIGHT", -1, -1)
    shine:SetHeight(1)
    shine:SetColorTexture(1, 0.86, 0.62, 0.08)
    Dress(r, onTurnIn, 22, 13)
    r.art = CreateFrame("Frame", nil, r)
    r.art:SetSize(30, 30)
    r.art:SetPoint("LEFT", 5, 0)
    Widgets.ActionArt(r.art, 30, true)
    Widgets.ActionFilled(r.art, true)
    r.title = Words(r, 12, GOLD)
    r.title:SetPoint("TOPLEFT", 46, -4)
    r.bar = Bar(r, BAR_W, BAR_H)
    r.bar:SetPoint("BOTTOMLEFT", 48, 5)
    r.done = Words(r, 10, PAID)
    r.done:SetPoint("BOTTOMLEFT", 46, 5)
    r.mark = r.top:CreateTexture(nil, "OVERLAY", nil, 2)
    ReadyMark(r.mark)
    r.mark:SetSize(15, 15)
    r.mark:SetPoint("TOPRIGHT", r.art, "TOPRIGHT", 6, 6)
    r.PlaceCheck(22, 19, "CENTER", r.art, "BOTTOMRIGHT", -4, 5)
    function r.Pulse(a) r.bar.glow:SetAlpha(a) end
    -- `e` one of this week's quests, the `i`th
    function r.Set(e, i)
        r.index = i
        local q = Quests.BY_ID[e.id]
        local done, paid, n = Quests.Done(e), e.paid or false, e.n or 0
        if e.id == "class" and AP.MASTERS[e.master] then
            AP.SetClassIcon(r.art.icon, AP.MASTERS[e.master], 0.04)
        else
            r.art.icon:SetTexture(ICON .. q.icon)
            r.art.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        end
        r.art.icon:SetDesaturated(paid)
        r.art:SetAlpha(paid and 0.6 or 1)
        r.title:SetText(Quests.Objective(e))
        Paint(r.title, paid and DIM or GOLD)
        r.bar:SetShown(not paid)
        r.bar.Set(n / q.goal, done, done and L.AP_Q_COMPLETE or ("%s / %s"):format(Num(n), Num(q.goal)))
        Paint(r.bar.count, done and GREEN or BODY)
        r.bar.glow:SetShown(done and not paid)
        r.done:SetShown(paid)
        r.done:SetText(L.AP_Q_DONE)
        r.mark:SetShown(done and not paid)
        r.State(done and not paid, paid)
        -- (the reward moves in for the Turn In button: the words keep clear of it)
        r.title:SetWidth(TEXT_W - 46 - (r.ready and 146 or 112))
        r.reward.sum:SetText(Num(q.cogs))
        r.tip = function()
            GameTooltip:SetText(Quests.Objective(e), 1, 0.82, 0)
            GameTooltip:AddLine(Quests.Tip(e), 1, 1, 1, true)
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(L.AP_Q_REWARD:format(K.CogIcon(12) .. " " .. Num(q.cogs)), GOLD[1], GOLD[2], GOLD[3])
        end
    end
    return r
end

-- The week's cache: the chest on a banner of its own, a socket for each quest (checked as it is
-- turned in), and the bonus.
local function Cache(parent, y, onTurnIn)
    local r = CreateFrame("Frame", nil, parent)
    r:SetPoint("TOPLEFT", 0, -y)
    r:SetSize(TEXT_W, CACHE_H)
    local back = r:CreateTexture(nil, "BACKGROUND", nil, 1)
    if Atlas(back, "bonusobjectives-title-bg") then
        back:SetPoint("TOPLEFT", -16, 4)
        back:SetPoint("BOTTOMRIGHT", 16, -4)
    else
        back:SetAllPoints()
        Media.Gradient(back, "VERTICAL", { 0, 0, 0, 0.3 }, { 0, 0, 0, 0.6 })
    end
    Dress(r, onTurnIn, 28, 15, true)
    r.aura = r:CreateTexture(nil, "BACKGROUND", nil, 2)
    if not Atlas(r.aura, "BonusChest-OrangeGlow-Wide") then
        r.aura:SetTexture(Media.Tex("glow"))
        r.aura:SetVertexColor(1, 0.6, 0.2)
    end
    r.aura:SetBlendMode("ADD")
    r.aura:SetSize(104, 42)
    r.aura:SetPoint("CENTER", r, "LEFT", 32, -2)
    r.chest = r:CreateTexture(nil, "ARTWORK")
    if Atlas(r.chest, "ChallengeMode-Chest") then
        r.chest:SetSize(56, 42)
    else
        r.chest:SetTexture(ICON .. "INV_Box_02")
        r.chest:SetSize(36, 36)
    end
    r.chest:SetPoint("CENTER", r, "LEFT", 32, 0)
    r.title = Words(r, 13, ORANGE)
    r.title:SetPoint("TOPLEFT", 72, -4)
    r.sub = Words(r, 10, BODY)
    r.sub:SetPoint("TOPLEFT", 72, -19)
    -- the sockets: a dark hole in a gold ring, checked once its quest is turned in
    r.sockets = {}
    local function Spot(tex, k, dx, dy) tex:SetPoint("CENTER", r, "TOPLEFT", 79 + (k - 1) * 18 + (dx or 0), -37 + (dy or 0)) end
    for k = 1, Quests.WEEKLY do
        local hole = r:CreateTexture(nil, "ARTWORK", nil, 1)
        hole:SetTexture(Media.Tex("glow"))
        hole:SetVertexColor(0, 0, 0, 0.95)
        hole:SetSize(16, 16)
        Spot(hole, k)
        local ring = r:CreateTexture(nil, "ARTWORK", nil, 2)
        if Atlas(ring, "AutoQuest-badgeborder") then ring:SetSize(14, 14) end
        Spot(ring, k)
        local lit = r:CreateTexture(nil, "ARTWORK", nil, 3)
        if not Atlas(lit, "worldquest-tracker-checkmark") then lit:SetTexture(CHECK) end
        lit:SetSize(12, 10)
        Spot(lit, k, 1, 1)
        r.sockets[k] = { hole, ring, lit }
    end
    r.count = Words(r, 10, BODY)
    r.PlaceCheck(26, 22, "CENTER", r.chest, "BOTTOMRIGHT", -6, 6)
    function r.Pulse(a) r.aura:SetAlpha(0.35 + 0.65 * a) end
    -- `paid` of `of` quests turned in, the bonus `got` already
    function r.Set(paid, of, got)
        r.index = "bonus"
        got = got or false
        local ready = of > 0 and paid >= of and not got
        r.chest:SetDesaturated(got)
        r.chest:SetAlpha(got and 0.6 or 1)
        r.aura:SetShown(not got)
        r.aura:SetAlpha(0.45)
        r.title:SetText(L.AP_Q_CACHE)
        Paint(r.title, got and DIM or ORANGE)
        r.sub:SetText(L.AP_Q_BONUS)
        for k, s in ipairs(r.sockets) do
            s[1]:SetShown(k <= of)
            s[2]:SetShown(k <= of)
            s[3]:SetShown(k <= paid)
        end
        r.count:ClearAllPoints()
        r.count:SetPoint("LEFT", r, "TOPLEFT", 72 + of * 18 + 4, -37)
        r.count:SetText(got and L.AP_Q_DONE or ("%d / %d"):format(paid, of))
        Paint(r.count, got and PAID or (ready and GREEN or BODY))
        r.State(ready, got)
        r.reward.sum:SetText(Num(Quests.BONUS))
        r.tip = function()
            GameTooltip:SetText(L.AP_Q_CACHE, ORANGE[1], ORANGE[2], ORANGE[3])
            GameTooltip:AddLine(L.AP_Q_BONUS_TIP, 1, 1, 1, true)
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(L.AP_Q_REWARD:format(K.CogIcon(12) .. " " .. Num(Quests.BONUS)), GOLD[1], GOLD[2], GOLD[3])
        end
    end
    return r
end

-- The page ----------------------------------------------------------------------------------

function Quests.Build(module, onBack)
    local overlay = module.overlay
    local page = overlay:AddPage("quests")
    local board = Widgets.MenuBoard(page, BOARD_W, BOARD_H)
    board:SetPoint("CENTER", overlay.dim, "CENTER", 0, 0)
    Widgets.MenuHeading(board, "AP_Q_HEADING", -16)

    -- under the heading, on a banner: when the week turns (how quests work, under the mouse)
    local banner = CreateFrame("Frame", nil, board)
    banner:SetSize(TEXT_W - 40, 40)
    banner:SetPoint("TOP", 0, -53)
    local band = banner:CreateTexture(nil, "BACKGROUND")
    if Atlas(band, "bonusobjectives-title-bg") then band:SetAllPoints() else band:Hide() end
    local soon = Words(banner, 10, DIM, "CENTER")
    soon:SetPoint("TOP", 0, -6)
    local left = Words(banner, 14, GOLD, "CENTER")
    left:SetPoint("TOP", soon, "BOTTOM", 0, -2)
    banner:SetScript("OnEnter", function(f)
        GameTooltip:SetOwner(f, "ANCHOR_BOTTOM")
        GameTooltip:SetText(L.AP_Q_HEADING, 1, 0.82, 0)
        GameTooltip:AddLine(L.AP_Q_HINT, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    banner:SetScript("OnLeave", function() GameTooltip:Hide() end)

    local body = CreateFrame("Frame", nil, board)
    body:SetPoint("TOPLEFT", PAD, -TOP)
    body:SetSize(TEXT_W, BOARD_H - TOP - 44)
    local cards, play = {}, CreateFrame("Frame", nil, board)
    local function TurnIn(i)
        local cogs = Quests.TurnIn(i)
        if not cogs then return end
        AP.Sound("coin")
        page.refresh()
        cards[i == "bonus" and #cards or i].Flash()
        play:Show()
    end
    for i = 1, Quests.WEEKLY do cards[i] = Card(body, (i - 1) * (ROW_H + ROW_GAP), TurnIn) end
    -- the week's cache under the quests, on its banner
    local cache = Cache(body, Quests.WEEKLY * (ROW_H + ROW_GAP) + 4, TurnIn)
    cards[#cards + 1] = cache

    local back = Widgets.Button(board, 140, 24, "BACK", onBack)
    back:SetPoint("BOTTOM", 0, 12)
    local wallet = Words(board, 12, GOLD, "RIGHT")
    wallet:SetPoint("BOTTOMRIGHT", -PAD - 2, 18)
    local walletHover = Widgets.NumberHover(board, wallet)

    -- the motion, running only while something moves: the bars filling in, a quest done
    -- breathing, a turn-in's flash
    local t = 0
    play:SetScript("OnUpdate", function(f, dt)
        t = t + dt
        local busy = false
        for i, card in ipairs(cards) do
            if card:IsShown() and card.Tick(t, (i - 1) * FILL_STEP) then busy = true end
        end
        if not busy then f:Hide() end
    end)
    board:HookScript("OnShow", function()
        t = 0
        for _, card in ipairs(cards) do
            card.lastT = nil
            if card.bar then card.bar.Draw(0) end
        end
        play:Show()
    end)

    page.refresh = function()
        local d = Data()
        if not d then return end
        local _, secs = Quests.NextReset()
        soon:SetText(L.AP_Q_NEXT)
        left:SetText(Left(secs))
        local paid = 0
        for i = 1, Quests.WEEKLY do
            local e = d.list[i]
            cards[i]:SetShown(e ~= nil)
            if e then
                cards[i].Set(e, i)
                if e.paid then paid = paid + 1 end
            end
        end
        cache.Set(paid, #d.list, d.bonus)
        wallet:SetText(K.CogIcon(14) .. " " .. Num(ns.Cosmetics.Cogs()))
        walletHover.Set(ns.Cosmetics.Cogs())
    end
    Widgets.Liven(board, { glint = false })
    return page
end

-- The menu's way in: an icon tile with the yellow ? while something waits to be turned in.
function Quests.Tile(board, onClick)
    local tile = Widgets.IconTile(board, 36, ICON .. "INV_Scroll_03", "AP_QUESTS", onClick)
    local mark = tile:CreateTexture(nil, "OVERLAY", nil, 3)
    ReadyMark(mark)
    mark:SetSize(20, 20)
    -- on the button's frame art, so it lifts and sinks with it under the mouse
    mark:SetPoint("CENTER", tile.frameArt, "TOPRIGHT", -3, -2)
    function tile.refresh() mark:SetShown(Quests.Ready() > 0) end
    return tile
end
