local _, ns = ...
-- Peg'gul's high scores, on the menus' marble: four tabs.
--   Personal    your bests at a glance, each class's best, and the ranked runs (Roguelike, Classic)
--   Guild       guildmates' bests as they arrive (Core/Guild.lua): runs, Classic, and each class
--   Duel        your record against each opponent, with both sides' best single-duel score
--   Group Roll  your rolls (score, place, how many played), and the guild's best rolls
-- Besides the ranked lists, Peg'gul shares three more kinds of best with the guild, as buckets of
-- their own: "m:<class>" (that class's best run), "duel" (best single-duel score) and "group" (best
-- Group Roll score).

local AP = ns.PegCraft
local Game, K = AP.Game, AP.K
local Widgets, Media, Scores, L = ns.Widgets, ns.Media, ns.Scores, ns.L
local Module = AP.Module

local Records = {}
AP.Records = Records

local BOARD_W, BOARD_H = 408, 428
local PAD = 22
local TEXT_W = BOARD_W - 2 * PAD
local TOP = 92                  -- the tab's contents start this far down the board
local ROWS = 10                 -- lines in a list
local ROW_H = 14
local GROUP_KEEP = 10           -- Group Rolls kept, best first
local ICON = "Interface\\Icons\\"
local GOLD, BODY, DIM = K.GOLD, { 0.86, 0.85, 0.82 }, { 0.62, 0.58, 0.5 }
local BRONZE, BRONZE_LIT = { 0.62, 0.47, 0.25 }, { 0.86, 0.66, 0.3 }
local TABS = {
    { key = "personal", label = "AP_HS_PERSONAL", icon = ICON .. "INV_Misc_Coin_01" },
    { key = "guild", label = "AP_HS_GUILD", icon = ICON .. "INV_Shirt_GuildTabard_01" },
    { key = "duel", label = "AP_DUEL", icon = ICON .. "Ability_Dualwield" },
    { key = "group", label = "AP_HS_GROUP", icon = ns.Media.GameFile({ ICON .. "INV_Misc_Dice_01", ICON .. "INV_Misc_Ticket_Tarot_Maelstrom_01" }) },
}
Records.TABS = TABS

local function Num(n) return ns.FormatNumber(math.floor(n or 0)) end
local function S() return Module:Loadout() end
-- A row's score, and hovered, the whole of it.
local function ScoreOn(r, n)
    r.score:SetText(Num(n))
    r.full = ns.FullIfShort(n)
end

-- "now", "5m", "3h", "2d", else the date
local function Age(t)
    if not t then return "" end
    local d = math.max(0, time() - t)
    if d < 60 then return L.AP_HS_NOW end
    if d < 3600 then return L.AP_HS_MIN:format(math.floor(d / 60)) end
    if d < 86400 then return L.AP_HS_HOUR:format(math.floor(d / 3600)) end
    if d < 7 * 86400 then return L.AP_HS_DAY:format(math.floor(d / 86400)) end
    return date(L.DATE_FORMAT, t)
end

local function Ordinal(n)
    local tail = (n % 100 >= 11 and n % 100 <= 13) and "th" or ({ "st", "nd", "rd" })[n % 10] or "th"
    return n .. tail
end

local function ClassName(master)
    local m = AP.MASTERS[master]
    if not m then return "" end
    local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[m.class]
    local hex = c and ("|cff%02x%02x%02x"):format(c.r * 255, c.g * 255, c.b * 255) or "|cffffffff"
    return hex .. L[m.name] .. "|r"
end

local function GuildName(name, own)
    if own then return ns.Cosmetics.OwnName(name) or ("|cffffd100" .. name .. "|r") end
    local tier = ns.Guild.NameTier and ns.Guild.NameTier(name)
    return tier and ns.Cosmetics.Colored(name, tier) or name
end

-- Saved results ------------------------------------------------------------------------

-- A duel played out: each side's best against this opponent, and your best of all (to the guild).
function Records.DuelDone(record, opponent, mine, theirs)
    mine, theirs = math.floor(mine or 0), math.floor(theirs or 0)
    record.best = math.max(record.best or 0, mine)
    record.theirBest = math.max(record.theirBest or 0, theirs)
    record.last = time()
    record.name = AP.Duel.ShortName and AP.Duel.ShortName(opponent) or opponent
    local s = S()
    if mine > (s.duelBest or 0) then
        s.duelBest = mine
        if ns.Guild then ns.Guild.Submit(Module.id, "duel", mine, { time = record.last }) end
    end
end

-- Your play in a Group Roll is over: its score is kept (your place follows when you leave).
function Records.GroupFinished(m)
    local me = m.me
    if not me or me.why == "quit" then return end
    local score = math.floor(me.game and me.game.score or 0)
    if score <= 0 then return end
    local s = S()
    local players = 0
    for _ in pairs(m.rows) do players = players + 1 end
    m.recordEntry = { score = score, master = me.confirmed or me.master, players = players, time = time() }
    local list = s.groupRolls or {}
    s.groupRolls = list
    local at = #list + 1
    for i, e in ipairs(list) do if e.score < score then at = i; break end end
    table.insert(list, at, m.recordEntry)
    for i = #list, GROUP_KEEP + 1, -1 do list[i] = nil end
    local st = s.groupStats or {}
    s.groupStats = st
    st.played = (st.played or 0) + 1
    st.biggest = math.max(st.biggest or 0, players)
    if score > (st.best or 0) then
        st.best = score
        if ns.Guild then ns.Guild.Submit(Module.id, "group", score, m.recordEntry) end
    end
end

-- A ranked run's buffs, kept on its score entry for the run's page (only the few runs the
-- ranking keeps carry them). Each buff's points are its share of the score as the run counted
-- it: every shot split fairly among the buffs in it, the board keeping what none of them added.
--   bh  the buffs held at the end, in tray order: "key,key"
--   bf  every buff that did anything, held or sold: "key:points:without it:orbs:pegs:procs,..."
--   bo  the board's own points
function Records.Keep(entry, g)
    local held = g:Order()
    entry.bh = table.concat(held, ",")
    local seen, parts = {}, {}
    local function R(t, key) return math.floor(Game.Finite((t or {})[key] or 0) + 0.5) end
    local function add(key)
        if seen[key] or not Game.BUFF_BY_KEY[key] then return end
        seen[key] = true
        parts[#parts + 1] = ("%s:%.0f:%.0f:%.0f:%.0f:%.0f"):format(key, R(g.credit, key), R(g.soldCredit, key),
            R(g.orbCredit, key), R(g.pegCredit, key), R(g.procCredit, key))
    end
    for _, key in ipairs(held) do add(key) end
    for _, t in ipairs({ g.credit, g.orbCredit, g.pegCredit, g.procCredit }) do
        for key, v in pairs(t or {}) do if v ~= 0 then add(key) end end
    end
    entry.bf = table.concat(parts, ",")
    entry.bo = math.floor((g.boardCredit or 0) + 0.5)
end

-- A kept run read back for its page, or nil for a run that kept none. It stands in for the
-- game in the buff tooltip: its tallies, its score, and the buffs held (so Rank answers).
-- `list` is every buff that did anything, best first.
local RUN_MT = { __index = Game }
function Records.Unpack(entry)
    if not (entry and entry.bf) then return nil end
    local run = setmetatable({ score = entry.score or 0, held = {}, buffs = {}, sold = {}, list = {},
        credit = {}, soldCredit = {}, orbCredit = {}, pegCredit = {}, procCredit = {}, boardCredit = entry.bo or 0 }, RUN_MT)
    for key in (entry.bh or ""):gmatch("[^,]+") do
        if Game.BUFF_BY_KEY[key] then run.held[#run.held + 1] = key; run.buffs[key] = 1 end
    end
    for key, a, b, c, d, e in entry.bf:gmatch("([^:,]+):(%-?%d+):(%-?%d+):(%-?%d+):(%-?%d+):(%-?%d+)") do
        if Game.BUFF_BY_KEY[key] then
            local it = { key = key, score = tonumber(a), orbs = tonumber(c), pegs = tonumber(d), procs = tonumber(e), sold = not run.buffs[key] }
            run.credit[key], run.soldCredit[key] = it.score, tonumber(b)
            run.orbCredit[key], run.pegCredit[key], run.procCredit[key] = it.orbs, it.pegs, it.procs
            run.sold[key] = it.sold or nil
            run.list[#run.list + 1] = it
        end
    end
    table.sort(run.list, function(x, y)
        if x.score ~= y.score then return x.score > y.score end
        if x.orbs ~= y.orbs then return x.orbs > y.orbs end
        if x.procs ~= y.procs then return x.procs > y.procs end
        return x.key < y.key
    end)
    return run
end

-- Leaving a Group Roll: your place, if everyone still in it has finished (else it is left open).
function Records.GroupLeft(m, done, going)
    local e = m.recordEntry
    if not e or e.place or (going and #going > 0) then return end
    for i, row in ipairs(done or {}) do
        if row.me then
            e.place, e.players = i, math.max(e.players or 0, #done)
            local st = S().groupStats or {}
            if i == 1 then st.wins = (st.wins or 0) + 1 end
            if i <= 3 then st.top3 = (st.top3 or 0) + 1 end
            st.bestPlace = math.min(st.bestPlace or i, i)
            return
        end
    end
end

-- Guild sharing: Peg'gul's own buckets (Core/Guild.lua) -----------------------------------

local GUILD_BUCKETS = { duel = true, group = true }
for _, m in ipairs(Game.MASTERS) do GUILD_BUCKETS["m:" .. m] = true end

function Module:GuildBucket(bucket) return GUILD_BUCKETS[bucket] == true end

function Module:OwnGuildBest(bucket)
    if bucket == "duel" then return S().duelBest or 0 end
    if bucket == "group" then return (S().groupStats or {}).best or 0 end
    local master = bucket:match("^m:(.+)")
    if master then
        local b = self:MasterBests()[master]
        return b and b.score or 0
    end
end

-- The class a guild best is shown with: its entry's master, or the master its bucket is for.
function Module:GuildClass(bucket, entry)
    local master = entry and entry.master or bucket:match("^m:(.+)")
    local m = master and AP.MASTERS[master]
    return m and m.class or nil
end

-- The record behind one of GuildBests' scores (for its date).
function Module:GuildEntry(bucket)
    local master = bucket:match("^m:(.+)")
    if master then return self:MasterBests()[master] end
end

function Module:GuildBests()
    local out = {}
    for key, b in pairs(self:MasterBests()) do
        if b.score and b.score > 0 then out["m:" .. key] = b.score end
    end
    local s = S()
    if (s.duelBest or 0) > 0 then out.duel = s.duelBest end
    if s.groupStats and (s.groupStats.best or 0) > 0 then out.group = s.groupStats.best end
    return out
end

-- Pieces ---------------------------------------------------------------------------------

local function Words(parent, size, rgb, justify)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFontObject(Media.Font(size, "white"))
    fs:SetTextColor(rgb[1], rgb[2], rgb[3])
    fs:SetJustifyH(justify or "LEFT")
    fs:SetWordWrap(false)
    return fs
end

-- A tab: a dark plate, lit bronze with a bright trim under it while open.
local function Tab(parent, w, h, label, icon, onClick, small)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(w, h)
    local plate = b:CreateTexture(nil, "BACKGROUND", nil, 1)
    plate:SetAllPoints()
    plate:SetColorTexture(0, 0, 0, small and 0 or 0.35)
    b.fill = b:CreateTexture(nil, "BACKGROUND", nil, 2)
    b.fill:SetAllPoints()
    Media.Gradient(b.fill, "VERTICAL", { BRONZE[1], BRONZE[2], BRONZE[3], 0.45 }, { BRONZE[1], BRONZE[2], BRONZE[3], 0.05 })
    b.trim = b:CreateTexture(nil, "BORDER", nil, 1)
    b.trim:SetColorTexture(BRONZE_LIT[1], BRONZE_LIT[2], BRONZE_LIT[3], 1)
    b.trim:SetPoint("BOTTOMLEFT")
    b.trim:SetPoint("BOTTOMRIGHT")
    b.trim:SetHeight(small and 1 or 2)
    local hover = b:CreateTexture(nil, "HIGHLIGHT")
    hover:SetAllPoints()
    hover:SetColorTexture(1, 0.85, 0.5, 0.07)
    b.label = Words(b, small and 10 or 11, GOLD, "CENTER")
    b.label:SetText(label)
    if icon then
        b.icon = b:CreateTexture(nil, "ARTWORK")
        b.icon:SetTexture(icon)
        b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        b.icon:SetSize(h - 10, h - 10)
        local lw = b.label:GetStringWidth()
        b.icon:SetPoint("CENTER", -(lw / 2 + 2), 0)
        b.label:SetPoint("LEFT", b.icon, "RIGHT", 5, 0)
    else
        b.label:SetPoint("CENTER", 0, 0)
    end
    b:SetScript("OnClick", function()
        Widgets.Click("select")
        onClick()
    end)
    function b.SetOpen(open)
        b.fill:SetShown(open)
        b.trim:SetAlpha(open and 1 or (small and 0 or 0.25))
        b.label:SetTextColor(open and 1 or GOLD[1], open and 1 or GOLD[2], open and 1 or GOLD[3])
        if b.icon then b.icon:SetDesaturated(not open); b.icon:SetAlpha(open and 1 or 0.65) end
    end
    return b
end

-- A row of small tabs (a list's views), left to right from `x`.
local function Views(parent, y, list, onPick)
    local holder = { buttons = {} }
    local x = 0
    for i, key in ipairs(list) do
        local fs = Words(parent, 10, GOLD)
        fs:SetText(L[key])
        local w = math.ceil(fs:GetStringWidth()) + 14
        fs:Hide()
        local b = Tab(parent, w, 18, L[key], nil, function() onPick(i) end, true)
        b:SetPoint("TOPLEFT", x, -y)
        x = x + w + 4
        holder.buttons[i] = b
    end
    function holder.Open(i) for j, b in ipairs(holder.buttons) do b.SetOpen(j == i) end end
    return holder
end

-- A stat: a small label over a gold figure; `tip` (a function filling GameTooltip) on hover.
local function Tile(parent, x, y, w)
    local f = CreateFrame("Frame", nil, parent)
    f:SetPoint("TOPLEFT", x, -y)
    f:SetSize(w - 6, 28)
    local back = f:CreateTexture(nil, "BACKGROUND", nil, 1)
    back:SetAllPoints()
    Media.Gradient(back, "VERTICAL", { 0, 0, 0, 0.45 }, { 0, 0, 0, 0.2 })
    local edge = f:CreateTexture(nil, "BACKGROUND", nil, 2)
    edge:SetColorTexture(BRONZE[1], BRONZE[2], BRONZE[3], 0.5)
    edge:SetPoint("TOPLEFT"); edge:SetPoint("TOPRIGHT"); edge:SetHeight(1)
    f.label = Words(f, 9, DIM)
    f.label:SetPoint("TOPLEFT", 6, -3)
    f.value = Words(f, 13, GOLD)
    f.value:SetPoint("BOTTOMLEFT", 6, 3)
    f.sub = Words(f, 9, BODY, "RIGHT")
    f.sub:SetPoint("BOTTOMRIGHT", -5, 4)
    f:SetScript("OnEnter", function(self)
        if not (self.tip or self.full) then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        if self.tip then self.tip() end
        if self.full then GameTooltip:AddLine(self.full, 1, 0.82, 0) end
        GameTooltip:Show()
    end)
    f:SetScript("OnLeave", function() GameTooltip:Hide() end)
    -- `n`: the number `value` shows, for its whole figure on hover when it reads shortened
    function f.Set(label, value, sub, tip, n)
        f.label:SetText(label:upper())
        f.value:SetText(value)
        f.sub:SetText(sub or "")
        f.tip = tip
        f.full = ns.FullIfShort(n)
        f:EnableMouse(tip ~= nil or f.full ~= nil)
    end
    return f
end

-- A grid of six tiles, three to a row.
local function Tiles(parent, y)
    local list, w = {}, (TEXT_W + 6) / 3
    for i = 1, 6 do list[i] = Tile(parent, ((i - 1) % 3) * w, y + math.floor((i - 1) / 3) * 32, w) end
    return list
end

-- A list: a header line, then ROWS striped lines in columns: rank, icon, name, mid, score, tail.
local COL = { rank = 16, icon = 22, name = 40, nameW = 130, mid = 232, score = 300, tail = TEXT_W }
local function List(parent, y)
    local list = { rows = {} }
    local head = {}
    for _, c in ipairs({ { "name", "LEFT", COL.name }, { "mid", "RIGHT", COL.mid }, { "score", "RIGHT", COL.score }, { "tail", "RIGHT", COL.tail } }) do
        local fs = Words(parent, 9, DIM, c[2])
        fs:SetPoint("TOP" .. c[2], parent, "TOPLEFT", c[3], -y)
        head[c[1]] = fs
    end
    list.head = head
    local top = y + 14
    for i = 1, ROWS do
        local r = CreateFrame("Frame", nil, parent)
        r:SetPoint("TOPLEFT", 0, -(top + (i - 1) * ROW_H))
        r:SetSize(TEXT_W, ROW_H)
        r.stripe = r:CreateTexture(nil, "BACKGROUND", nil, 1)
        r.stripe:SetAllPoints()
        r.stripe:SetColorTexture(0, 0, 0, i % 2 == 1 and 0.3 or 0.12)
        r.glow = r:CreateTexture(nil, "BACKGROUND", nil, 2)
        r.glow:SetAllPoints()
        Media.Gradient(r.glow, "HORIZONTAL", { 1, 0.75, 0.25, 0.22 }, { 1, 0.75, 0.25, 0 })
        r.rank = Words(r, 10, DIM, "RIGHT")
        r.rank:SetPoint("RIGHT", r, "LEFT", COL.rank, 0)
        r.icon = r:CreateTexture(nil, "ARTWORK")
        r.icon:SetSize(12, 12)
        r.icon:SetPoint("LEFT", COL.icon, 0)
        r.name = Words(r, 11, BODY)
        r.name:SetPoint("LEFT", COL.name, 0)
        r.name:SetWidth(COL.nameW)
        r.mid = Words(r, 10, BODY, "RIGHT")
        r.mid:SetPoint("RIGHT", r, "LEFT", COL.mid, 0)
        r.score = Words(r, 11, GOLD, "RIGHT")
        r.score:SetPoint("RIGHT", r, "LEFT", COL.score, 0)
        r.tail = Words(r, 10, DIM, "RIGHT")
        r.tail:SetPoint("RIGHT", r, "LEFT", COL.tail, 0)
        -- hovered: its tip and its score in full, or (a buff's row, `key` set) the buff's own tooltip;
        -- `click` on a left click
        r:SetScript("OnEnter", function(self)
            if self.key then Module:BuffTip(self) return end
            if not (self.tip or self.full) then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            if self.tip then self.tip() end
            if self.full then GameTooltip:AddLine(self.full, 1, 0.82, 0) end
            GameTooltip:Show()
        end)
        r:SetScript("OnLeave", function()
            GameTooltip:Hide()
            if Module.buffTip then Module.buffTip:Hide() end
        end)
        r:SetScript("OnMouseUp", function(self, button)
            if button == "LeftButton" and self.click then
                Widgets.Click("select")
                self.click()
            end
        end)
        list.rows[i] = r
    end
    list.empty = Words(parent, 11, DIM, "CENTER")
    list.empty:SetWordWrap(true)
    list.empty:SetWidth(TEXT_W - 40)
    list.empty:SetPoint("TOP", parent, "TOPLEFT", TEXT_W / 2, -(top + 2 * ROW_H))
    -- fill(heads, items, each(item, row, i)): heads = { name, mid, score, tail }
    function list.Fill(heads, items, each, emptyText)
        for _, k in ipairs({ "name", "mid", "score", "tail" }) do head[k]:SetText(heads[k] and heads[k]:upper() or "") end
        for i, r in ipairs(list.rows) do
            local item = items[i]
            r:SetShown(item ~= nil)
            if item then
                r.rank:SetText(i .. ".")
                r.icon:Hide(); r.glow:Hide()
                r.name:SetText(""); r.mid:SetText(""); r.score:SetText(""); r.tail:SetText("")
                r.tip, r.click, r.key, r.run, r.full = nil, nil, nil, nil, nil
                each(item, r, i)
                r:EnableMouse(r.tip ~= nil or r.click ~= nil or r.key ~= nil or r.full ~= nil)
            end
        end
        list.empty:SetText(#items == 0 and (emptyText or L.NO_SCORES) or "")
    end
    return list
end

local function ClassIcon(r, master)
    local m = AP.MASTERS[master]
    if not m then return end
    AP.SetClassIcon(r.icon, m, 0.04)
    r.icon:Show()
end

-- The tabs ----------------------------------------------------------------------------------

local function PersonalTab(f, page)
    local tiles = Tiles(f, 0)
    -- each class's best: its icon, the score under it
    local head = Words(f, 9, DIM)
    head:SetPoint("TOPLEFT", 0, -68)
    head:SetText(L.AP_HS_BY_CLASS:upper())
    local cells, cw = {}, TEXT_W / #Game.MASTERS
    for i, key in ipairs(Game.MASTERS) do
        local c = CreateFrame("Frame", nil, f)
        c:SetSize(cw, 34)
        c:SetPoint("TOPLEFT", (i - 1) * cw, -80)
        c.icon = c:CreateTexture(nil, "ARTWORK")
        c.icon:SetSize(18, 18)
        c.icon:SetPoint("TOP", 0, 0)
        AP.SetClassIcon(c.icon, AP.MASTERS[key], 0.04)
        c.score = Words(c, 10, GOLD, "CENTER")
        c.score:SetPoint("TOP", c.icon, "BOTTOM", 0, -3)
        c.key = key
        c:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(ClassName(self.key))
            local b = Module:MasterBests()[self.key]
            if b and b.score > 0 then
                GameTooltip:AddLine(L.AP_HS_BEST_RUN:format(ns.FullNumber(b.score)), 1, 1, 1)
                GameTooltip:AddLine(b.won and L.AP_HS_VICTORY or L.AP_BOARD:format(b.level or 1), 0.8, 0.8, 0.8)
                if b.time then GameTooltip:AddLine(date(L.DATE_FORMAT, b.time), 0.6, 0.6, 0.6) end
            else
                GameTooltip:AddLine(L.AP_HS_NOT_PLAYED, 0.6, 0.6, 0.6)
            end
            GameTooltip:Show()
        end)
        c:SetScript("OnLeave", function() GameTooltip:Hide() end)
        cells[i] = c
    end
    local mode = 1
    local views
    local list = List(f, 140)
    local function Refresh()
        local s = S()
        local runs = Scores.List(Module.id, "default")
        local top = runs[1]
        tiles[1].Set(L.AP_HS_BEST, top and Num(top.score) or "-", top and ClassName(top.master) or "", nil, top and top.score)
        local classicTop = Scores.List(Module.id, "classic")[1]
        tiles[2].Set(L.AP_HS_BEST_CLASSIC, classicTop and Num(classicTop.score) or "-", nil, nil, classicTop and classicTop.score)
        tiles[3].Set(L.AP_HS_LIFETIME, Num(ns.Cosmetics.Stat("score")), nil, nil, ns.Cosmetics.Stat("score"))
        tiles[4].Set(L.AP_HS_RUNS, Num(s.games or 0), nil, nil, s.games)
        local boards = math.max(s.boards or 0, ns.Cosmetics.Stat("boards"))
        tiles[5].Set(L.AP_HS_BOARDS, Num(boards), nil, nil, boards)
        tiles[6].Set(L.AP_HS_CAUGHT, Num(ns.Cosmetics.Stat("caught")), nil, function()
            GameTooltip:SetText(L.AP_HS_MORE)
            for _, key in ipairs({ "bought", "shattered", "duels" }) do
                GameTooltip:AddLine(ns.Cosmetics.StatText(key, ns.Cosmetics.Stat(key)), 1, 1, 1)
            end
        end, ns.Cosmetics.Stat("caught"))
        local bests = Module:MasterBests()
        for _, c in ipairs(cells) do
            local b = bests[c.key]
            c.score:SetText(b and b.score > 0 and Num(b.score) or "|cff6a6458-|r")
            c.icon:SetDesaturated(not (b and b.score > 0))
        end
        views.Open(mode)
        local items = Scores.List(Module.id, mode == 1 and "default" or "classic")
        list.Fill({ name = L.AP_HS_RUN, mid = L.AP_HS_REACHED, score = L.AP_H_SCORE, tail = L.AP_H_DATE }, items, function(e, r, i)
            ClassIcon(r, e.master)
            r.name:SetText(e.classic and L.AP_CLASSIC or (AP.MASTERS[e.master] and ClassName(e.master) or L.AP_CLASSIC))
            r.mid:SetText(e.won and ("|cff40ff40" .. L.AP_HS_VICTORY .. "|r") or (e.level and L.AP_BOARD:format(e.level) or ""))
            ScoreOn(r, e.score)
            r.tail:SetText(Age(e.time))
            r.glow:SetShown(i == 1)
            -- a Roguelike run opens on its own page: the buffs it ended with
            if mode == 1 then
                r.click = function() page.ShowRun(e) end
                r.tip = function()
                    GameTooltip:SetText(ClassName(e.master))
                    GameTooltip:AddLine(L.AP_HS_RUN_CLICK, 1, 1, 1)
                end
            end
        end)
    end
    views = Views(f, 120, { "AP_ROGUELIKE", "AP_CLASSIC" }, function(i) mode = i; Refresh() end)
    return Refresh
end

local function GuildTab(f)
    local note = Words(f, 11, BODY)
    note:SetPoint("TOPLEFT", 0, -2)
    note:SetWidth(TEXT_W)
    local mode = 1
    local views
    local list = List(f, 46)
    local BUCKETS = { "default", "classic" }
    local function Refresh()
        views.Open(mode)
        local sharing = ns.Guild.Sharing and ns.Guild.Sharing()
        local inGuild = IsInGuild()
        if not sharing or not inGuild then
            note:SetText("")
            list.Fill({}, {}, nil, not sharing and L.GUILD_SHARE_OFF or L.NO_GUILD)
            return
        end
        local guildName = GetGuildInfo and GetGuildInfo("player")
        note:SetText(L.AP_HS_SHARERS:format("|cffffd100" .. (guildName or L.AP_HS_GUILD) .. "|r", ns.Guild.Sharers(Module.id)))
        if mode == 3 then
            -- each class: whoever in the guild holds its best run
            local items = {}
            for _, key in ipairs(Game.MASTERS) do
                local top = ns.Guild.Top(Module.id, "m:" .. key, 1)
                items[#items + 1] = { master = key, top = top }
            end
            list.Fill({ name = L.AP_HS_CLASS, mid = L.AP_HS_HOLDER, score = L.AP_H_SCORE }, items, function(e, r)
                ClassIcon(r, e.master)
                r.rank:SetText("")
                r.name:SetText(ClassName(e.master))
                local a = e.top[1]
                r.mid:SetText(a and GuildName(a.name, a.own) or "|cff6a6458-|r")
                if a then ScoreOn(r, a.score) end
                r.tail:SetText("")
                r.glow:SetShown(a and a.own or false)
            end, L.NO_GUILD_SCORES)
            return
        end
        local items = ns.Guild.Top(Module.id, BUCKETS[mode], ROWS)
        list.Fill({ name = L.AP_HS_PLAYER, score = L.AP_H_SCORE, tail = L.AP_HS_HEARD }, items, function(e, r)
            r.name:SetText(GuildName(e.name, e.own))
            ScoreOn(r, e.score)
            r.tail:SetText(e.own and L.AP_HS_YOU or Age(e.time))
            r.glow:SetShown(e.own or false)
        end, L.NO_GUILD_SCORES)
    end
    views = Views(f, 24, { "AP_ROGUELIKE", "AP_CLASSIC", "AP_HS_BY_CLASS" }, function(i) mode = i; Refresh() end)
    return Refresh
end

local function DuelTab(f)
    local tiles = Tiles(f, 0)
    local mode = 1
    local views
    local list = List(f, 90)
    local function Refresh()
        local w, l, d, faced, theirTop = 0, 0, 0, 0, 0
        local opponents = {}
        for key, r in pairs(ns.db.pegDuels or {}) do
            local n = (r.w or 0) + (r.l or 0) + (r.d or 0)
            if n > 0 then
                w, l, d, faced = w + (r.w or 0), l + (r.l or 0), d + (r.d or 0), faced + 1
                theirTop = math.max(theirTop, r.theirBest or 0)
                opponents[#opponents + 1] = { key = key, r = r, n = n }
            end
        end
        local played = w + l + d
        tiles[1].Set(L.AP_HS_RECORD, ("|cff40ff40%d|r-|cffff5040%d|r-%d"):format(w, l, d))
        tiles[2].Set(L.AP_HS_WIN_RATE, played > 0 and ("%d%%"):format(math.floor(w / played * 100 + 0.5)) or "-")
        tiles[3].Set(L.AP_HS_BEST_DUEL, (S().duelBest or 0) > 0 and Num(S().duelBest) or "-", nil, nil, S().duelBest)
        tiles[4].Set(L.AP_HS_PLAYED, Num(played))
        tiles[5].Set(L.AP_HS_OPPONENTS, Num(faced))
        tiles[6].Set(L.AP_HS_THEIR_TOP, theirTop > 0 and Num(theirTop) or "-", nil, nil, theirTop)
        views.Open(mode)
        if mode == 2 then
            local sharing, inGuild = ns.Guild.Sharing and ns.Guild.Sharing(), IsInGuild()
            local items = (sharing and inGuild) and ns.Guild.Top(Module.id, "duel", ROWS) or {}
            list.Fill({ name = L.AP_HS_PLAYER, score = L.AP_HS_BEST_DUEL, tail = L.AP_HS_HEARD }, items, function(e, r)
                r.name:SetText(GuildName(e.name, e.own))
                ScoreOn(r, e.score)
                r.tail:SetText(e.own and L.AP_HS_YOU or Age(e.time))
                r.glow:SetShown(e.own or false)
            end, not sharing and L.GUILD_SHARE_OFF or not inGuild and L.NO_GUILD or L.NO_GUILD_SCORES)
            return
        end
        -- the most recently met first; records from before bests were kept go last
        table.sort(opponents, function(a, b)
            if (a.r.last or 0) ~= (b.r.last or 0) then return (a.r.last or 0) > (b.r.last or 0) end
            return a.n > b.n
        end)
        list.Fill({ name = L.AP_HS_OPPONENT, mid = L.AP_HS_RECORD, score = L.AP_HS_YOURS, tail = L.AP_HS_THEIRS }, opponents, function(e, r)
            local rec = e.r
            r.rank:SetText("")
            r.name:SetText(rec.name or ((e.key:match("^[^%-]+") or e.key):gsub("^%l", string.upper)))
            r.mid:SetText(("|cff40ff40%d|r-|cffff5040%d|r-%d"):format(rec.w or 0, rec.l or 0, rec.d or 0))
            r.score:SetText((rec.best or 0) > 0 and Num(rec.best) or "-")
            r.tail:SetText((rec.theirBest or 0) > 0 and Num(rec.theirBest) or "-")
            r.glow:SetShown((rec.w or 0) > (rec.l or 0))
            r.tip = function()
                GameTooltip:SetText(rec.name or e.key)
                GameTooltip:AddLine(L.AP_HS_DUELS_WITH:format(e.n), 1, 1, 1)
                if rec.last then GameTooltip:AddLine(L.AP_HS_LAST_MET:format(date(L.DATE_FORMAT, rec.last)), 0.7, 0.7, 0.7) end
                local mine, theirs = ns.FullIfShort(rec.best), ns.FullIfShort(rec.theirBest)
                if mine then GameTooltip:AddDoubleLine(L.AP_HS_YOURS, mine, 0.8, 0.8, 0.8, 1, 0.82, 0) end
                if theirs then GameTooltip:AddDoubleLine(L.AP_HS_THEIRS, theirs, 0.8, 0.8, 0.8, 1, 0.82, 0) end
            end
        end, L.AP_HS_NO_DUELS)
    end
    views = Views(f, 68, { "AP_HS_OPPONENTS", "AP_HS_GUILD" }, function(i) mode = i; Refresh() end)
    return Refresh
end

local function GroupTab(f)
    local tiles = Tiles(f, 0)
    local mode = 1
    local views
    local list = List(f, 90)
    local function Refresh()
        local s = S()
        local st = s.groupStats or {}
        tiles[1].Set(L.AP_HS_ROLLS, Num(st.played or 0))
        tiles[2].Set(L.AP_HS_WINS, Num(st.wins or 0))
        tiles[3].Set(L.AP_HS_BEST_ROLL, (st.best or 0) > 0 and Num(st.best) or "-", nil, nil, st.best)
        tiles[4].Set(L.AP_HS_BEST_PLACE, st.bestPlace and Ordinal(st.bestPlace) or "-")
        tiles[5].Set(L.AP_HS_TOP3, Num(st.top3 or 0))
        tiles[6].Set(L.AP_HS_BIGGEST, (st.biggest or 0) > 0 and L.AP_HS_PLAYERS:format(st.biggest) or "-")
        views.Open(mode)
        if mode == 2 then
            local sharing, inGuild = ns.Guild.Sharing and ns.Guild.Sharing(), IsInGuild()
            local items = (sharing and inGuild) and ns.Guild.Top(Module.id, "group", ROWS) or {}
            list.Fill({ name = L.AP_HS_PLAYER, score = L.AP_HS_BEST_ROLL, tail = L.AP_HS_HEARD }, items, function(e, r)
                r.name:SetText(GuildName(e.name, e.own))
                ScoreOn(r, e.score)
                r.tail:SetText(e.own and L.AP_HS_YOU or Age(e.time))
                r.glow:SetShown(e.own or false)
            end, not sharing and L.GUILD_SHARE_OFF or not inGuild and L.NO_GUILD or L.NO_GUILD_SCORES)
            return
        end
        list.Fill({ name = L.AP_HS_CLASS, mid = L.AP_HS_PLACE, score = L.AP_H_SCORE, tail = L.AP_H_DATE }, s.groupRolls or {}, function(e, r, i)
            ClassIcon(r, e.master)
            r.name:SetText(ClassName(e.master))
            r.mid:SetText(e.place and L.AP_HS_PLACE_OF:format(Ordinal(e.place), e.players or e.place) or L.AP_HS_PLAYERS:format(e.players or 1))
            ScoreOn(r, e.score)
            r.tail:SetText(Age(e.time))
            r.glow:SetShown(e.place == 1)
        end, L.AP_HS_NO_ROLLS)
    end
    views = Views(f, 68, { "AP_HS_MINE", "AP_HS_GUILD" }, function(i) mode = i; Refresh() end)
    return Refresh
end

-- One run's page, from the Roguelike list: its score, how far it got and when; the buffs it
-- held at the end in play's action slots; then every buff that did anything, by points, with
-- the board's own share last. A buff hovered shows its tooltip with the run's figures.
local SLOT, SLOT_GAP = 30, 6
local function RunSlot(parent)
    local s = CreateFrame("Button", nil, parent)
    s:SetSize(SLOT, SLOT)
    Widgets.ActionArt(s, SLOT, true)
    s.slotArt:ClearAllPoints()
    s.slotArt:SetPoint("CENTER")
    s.slotArt:SetSize(SLOT, SLOT)
    Widgets.ActionFilled(s, true)
    s.frameArt:SetDesaturated(true)
    if Widgets.HasAtlas("UI-HUD-ActionBar-IconFrame-Border") then
        s.quality = s:CreateTexture(nil, "OVERLAY", nil, 0)
        s.quality:SetAtlas("UI-HUD-ActionBar-IconFrame-Border")
        s.quality:SetPoint("TOPLEFT")
        s.quality:SetSize(SLOT * 46 / 45, SLOT)
        s.quality:SetBlendMode("ADD")
    end
    s.kind = s:CreateFontString(nil, "OVERLAY")
    s.kind:SetFont("Fonts\\FRIZQT__.TTF", 11, "THICKOUTLINE")
    s.kind:SetPoint("TOPRIGHT", -2, -1)
    s:SetScript("OnEnter", function(b) if b.key then Module:BuffTip(b) end end)
    s:SetScript("OnLeave", function() if Module.buffTip then Module.buffTip:Hide() end end)
    return s
end

local function RunPane(f)
    local tiles, tw = {}, (TEXT_W + 6) / 3
    for i = 1, 3 do tiles[i] = Tile(f, (i - 1) * tw, 0, tw) end
    local head = Words(f, 9, DIM)
    head:SetPoint("TOPLEFT", 0, -38)
    local slots = {}
    local list = List(f, 92)
    -- names are long here and shares short: the share column stands closer to the score
    for _, r in ipairs(list.rows) do
        r.name:SetWidth(174)
        r.mid:SetPoint("RIGHT", r, "LEFT", COL.mid + 12, 0)
    end
    list.head.mid:SetPoint("TOPRIGHT", f, "TOPLEFT", COL.mid + 12, -92)
    -- the corner letter in play's colours: Base blue, Mult and x red
    local KIND_HEX = { ["+"] = "|cffff6b61", F = "|cff4db8ff", x = "|cffff6b61" }
    return function(entry)
        tiles[1].Set(L.AP_H_SCORE, Num(entry.score), ClassName(entry.master), nil, entry.score)
        tiles[2].Set(L.AP_HS_REACHED, entry.won and ("|cff40ff40" .. L.AP_HS_VICTORY .. "|r") or L.AP_BOARD:format(entry.level or 1))
        tiles[3].Set(L.AP_HS_PLAYED_ON, Age(entry.time), entry.time and date(L.DATE_FORMAT, entry.time) or "")
        local run = Records.Unpack(entry)
        local held = run and run.held or {}
        head:SetText(#held > 0 and L.AP_HS_HELD:upper() or "")
        local left = (TEXT_W - (#held * SLOT + (#held - 1) * SLOT_GAP)) / 2
        for i = 1, math.max(#held, #slots) do
            local key = held[i]
            local s = slots[i]
            if key and not s then s = RunSlot(f); slots[i] = s end
            if s then
                s.key, s.run = key, run
                s:SetShown(key ~= nil)
                if key then
                    s:ClearAllPoints()
                    s:SetPoint("TOPLEFT", left + (i - 1) * (SLOT + SLOT_GAP), -52)
                    local col = K.RARITY_COLORS[Game.BUFF_BY_KEY[key].rarity] or GOLD
                    s.icon:SetTexture(AP.BuffTex(key))
                    s.frameArt:SetVertexColor(col[1], col[2], col[3])
                    if s.quality then s.quality:SetVertexColor(col[1], col[2], col[3], 1) end
                    local kind = Game.SCORE_KIND[key]
                    s.kind:SetText((KIND_HEX[kind] or "") .. (kind == "x" and "\195\151" or kind == "F" and "+" or kind or ""))
                end
            end
        end
        -- the ledger: the buffs by points, then the board's own
        local items = {}
        if run then
            for i = 1, math.min(#run.list, ROWS - 1) do items[i] = run.list[i] end
            if run.boardCredit > 0 then items[#items + 1] = { board = true, score = run.boardCredit } end
        end
        local per = (entry.score or 0) > 0 and 100 / entry.score or 0
        local heads = run and { name = L.AP_HS_BUFF, mid = L.AP_HS_SHARE, score = L.AP_H_SCORE, tail = L.AP_HS_ALSO } or {}
        list.Fill(heads, items, function(it, r, i)
            r.mid:SetText(it.score > 0 and L.AP_END_SHARE:format(math.min(999, math.floor(it.score * per + 0.5))) or "")
            if it.score > 0 then ScoreOn(r, it.score) end
            if it.board then
                r.rank:SetText("")
                r.name:SetText("|cff9e9480" .. L.AP_HS_BOARD_OWN .. "|r")
                return
            end
            local def = Game.BUFF_BY_KEY[it.key]
            local col = def.rarity == "common" and BODY or (K.RARITY_COLORS[def.rarity] or GOLD)
            r.icon:SetTexture(AP.BuffTex(it.key))
            r.icon:SetDesaturated(it.sold)
            r.icon:Show()
            local name = ("|cff%02x%02x%02x%s|r"):format(col[1] * 255, col[2] * 255, col[3] * 255, L["AP_B_" .. it.key:upper()] or it.key)
            r.name:SetText(it.sold and (name .. " |cff8a8272(" .. L.AP_HS_SOLD .. ")|r") or name)
            r.tail:SetText(it.orbs > 0 and L.AP_END_ORBS:format(Num(it.orbs))
                or it.pegs > 0 and L.AP_END_PEGS:format(Num(it.pegs))
                or it.score <= 0 and it.procs > 0 and L.AP_END_PROCS:format(Num(it.procs)) or "")
            r.glow:SetShown(i == 1 and it.score > 0)
            r.key, r.run = it.key, run
        end, L.AP_HS_NO_DETAIL)
    end
end

local BUILD = { personal = PersonalTab, guild = GuildTab, duel = DuelTab, group = GroupTab }

-- The page ----------------------------------------------------------------------------------

function Records.Build(module, onBack)
    local overlay = module.overlay
    local page = overlay:AddPage("scores")
    local board = Widgets.MenuBoard(page, BOARD_W, BOARD_H)
    board:SetPoint("CENTER", overlay.dim, "CENTER", 0, 0)
    Widgets.MenuHeading(board, "HIGHSCORES", -16)

    local open = "personal"
    local tabs, panes, refresh = {}, {}, {}
    local tw = TEXT_W / #TABS
    for i, spec in ipairs(TABS) do
        local t = Tab(board, tw - 4, 24, L[spec.label], spec.icon, function()
            open, page.run = spec.key, nil
            page.refresh()
        end)
        t:SetPoint("TOPLEFT", PAD + (i - 1) * tw + 2, -58)
        tabs[spec.key] = t
    end
    -- each tab's contents, built on first look
    local function Pane(key)
        if panes[key] then return panes[key] end
        local f = CreateFrame("Frame", nil, board)
        f:SetPoint("TOPLEFT", PAD, -TOP)
        f:SetSize(TEXT_W, BOARD_H - TOP - 44)
        refresh[key] = BUILD[key](f, page)
        panes[key] = f
        return f
    end
    -- a run's page (page.run, the score entry), in the Personal tab's place; Back goes back to the list
    local runPane, fillRun
    local back = Widgets.Button(board, 140, 24, "BACK", function()
        if page.run then
            page.run = nil
            page.refresh()
        else
            onBack()
        end
    end)
    back:SetPoint("BOTTOM", 0, 12)
    page:HookScript("OnHide", function() page.run = nil end)

    page.Open = function(key) open, page.run = key, nil; page.refresh() end      -- (for the tests)
    page.ShowRun = function(entry) open, page.run = "personal", entry; page.refresh() end
    page.refresh = function(data)
        if data and data.tab and BUILD[data.tab] then open, page.run = data.tab, nil end
        for key, t in pairs(tabs) do t.SetOpen(key == open) end
        for _, f in pairs(panes) do f:Hide() end
        local shown
        if page.run then
            if not runPane then
                runPane = CreateFrame("Frame", nil, board)
                runPane:SetPoint("TOPLEFT", PAD, -TOP)
                runPane:SetSize(TEXT_W, BOARD_H - TOP - 44)
                fillRun = RunPane(runPane)
            end
            runPane:Show()
            fillRun(page.run)
            shown = runPane
        else
            if runPane then runPane:Hide() end
            shown = Pane(open)
            shown:Show()
            refresh[open]()
        end
        back:SetText(page.run and L.AP_HS_BACK_RUNS or L.BACK)
        -- another tab or a run: its contents fade in
        local view = page.run or open
        if page.shownTab ~= view and page:IsVisible() then Widgets.FadeIn(shown, 0.07, 0) end
        page.shownTab = view
    end
    Widgets.Liven(board, { glint = false })
    return page
end
