local _, ns = ...

-- The Wardrobe: Cogs earned by finishing runs, spent on looks. Nothing bought here changes how
-- a game plays; a first run plays exactly like a fiftieth.
--
-- Saved account-wide in ns.db.cosmetics:
--   cogs      the wallet
--   owned     ["game:slot:id"] = true (the free look of each slot is always owned)
--   equipped  ["game:slot"] = id, and ["name"] = the name colour (shared by every game)
--   firsts    ["key"] = true for each one-off bonus already paid
--   held      [duel id] = Cogs staked on a duel still on (out of the wallet until it ends)
--   stats     [key] = a lifetime count (Cosmetics.STATS), and equipped.stat the one worn as a title
--   won       lifetime Cogs won from other players' stakes
--   quested   lifetime Cogs paid by weekly quests; quests  this week's (Games/PegCraft/Quests.lua)
--   trinketed lifetime Cogs paid by duplicate trinkets; trinkets  the gauge and cabinet (Games/PegCraft/Trinkets.lua)
--   pots      [opponent] = { d = day, n = Cogs won from their stakes that day }
--   v         the wallet's seal (Cosmetics.Verify); flag: set for good when it did not match
--   sv        the version of the check that sealed it
--   on        false switches the whole system off (nil, as on a fresh profile, is on)

local Cosmetics = {}
ns.Cosmetics = Cosmetics

-- Tiers, cheapest first. Each costs several times the one before it.
Cosmetics.TIERS = { "poor", "common", "uncommon", "rare", "epic", "legendary", "shiny" }
Cosmetics.PRICE = {
    poor = 0, common = 1000, uncommon = 2500, rare = 5000, epic = 15000, legendary = 100000, shiny = 250000,
}
-- the item-quality colours (shiny: the gold at the top of the name ladder)
Cosmetics.COLOR = {
    poor = "9d9d9d", common = "ffffff", uncommon = "1eff00", rare = "0070dd",
    epic = "a335ee", legendary = "ff8000", shiny = "fac242",
}
-- the same as 0-1 numbers
Cosmetics.RGB = {}
for tier, hex in pairs(Cosmetics.COLOR) do
    Cosmetics.RGB[tier] = { tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255 }
end

-- The name colours on sale: one per tier, grey to start.
Cosmetics.NAME_TIERS = Cosmetics.TIERS
Cosmetics.NAME_START = "poor"

local function Data()
    local db = ns.db
    if not db then return end
    local c = db.cosmetics
    if type(c) ~= "table" then c = {}; db.cosmetics = c end
    c.cogs = tonumber(c.cogs) or 0
    if type(c.owned) ~= "table" then c.owned = {} end
    if type(c.equipped) ~= "table" then c.equipped = {} end
    if type(c.firsts) ~= "table" then c.firsts = {} end
    if type(c.held) ~= "table" then c.held = {} end
    if type(c.stats) ~= "table" then c.stats = {} end
    if type(c.pots) ~= "table" then c.pots = {} end
    return c
end
Cosmetics.Data = Data

-- Shown (the shop, the payouts, the looks) unless switched off.
function Cosmetics.On()
    local c = Data()
    return c ~= nil and c.on ~= false
end

function Cosmetics.Cogs()
    local c = Data()
    return c and c.cogs or 0
end

function Cosmetics.Add(n)
    local c = Data()
    if not c or not n or n <= 0 then return end
    c.cogs = c.cogs + math.floor(n)
end

local function Key(game, slot, id) return game .. ":" .. slot .. ":" .. id end

-- `free`: the slot's starting look, owned by everyone.
function Cosmetics.Owns(game, slot, id, free)
    if free then return true end
    local c = Data()
    return c ~= nil and c.owned[Key(game, slot, id)] == true
end

-- Spends the price and keeps the item; false when the wallet is short or it is owned already.
function Cosmetics.Buy(game, slot, id, price)
    local c = Data()
    if not c or c.owned[Key(game, slot, id)] then return false end
    if c.cogs < price then return false end
    c.cogs = c.cogs - price
    c.owned[Key(game, slot, id)] = true
    return true
end

-- The look worn in a slot, or nil for the slot's starting look.
function Cosmetics.Equipped(game, slot)
    if not Cosmetics.On() then return end
    return Data().equipped[game .. ":" .. slot]
end

function Cosmetics.Equip(game, slot, id)
    local c = Data()
    if c then c.equipped[game .. ":" .. slot] = id end
end

-- True the first time `key` is asked about (and remembered after): a one-off bonus.
function Cosmetics.First(key)
    local c = Data()
    if not c or c.firsts[key] then return false end
    c.firsts[key] = true
    return true
end

-- The Options view's wipes: the wallet, and the looks owned and worn (resealed so neither reads as tampering).
function Cosmetics.ClearCogs()
    local c = Data()
    if not c then return end
    c.cogs = 0
    c.flag = nil
    wipe(c.held)
    Cosmetics.Reseal()
end

function Cosmetics.ClearUnlocks()
    local c = Data()
    if not c then return end
    wipe(c.owned)
    wipe(c.equipped)
    Cosmetics.Reseal()
end

-- Duel stakes ------------------------------------------------------------------------------
-- A stake leaves the wallet when it is put up and is held until the duel ends; a duel that breaks
-- off (a disconnect, a reload) is no contest, and the next login gives back whatever is held.

-- Holds `n` Cogs on duel `id` (as much as the wallet allows, counting what it holds already);
-- what is held now.
function Cosmetics.Hold(id, n)
    local c = Data()
    if not c then return 0 end
    local had = c.held[id] or 0
    n = math.max(0, math.min(math.floor(tonumber(n) or 0), c.cogs + had))
    c.cogs = c.cogs + had - n
    c.held[id] = n > 0 and n or nil
    return n
end

-- Duel `id` is over: what was held is gone, and `pay` comes in (the held stake back when nil).
function Cosmetics.Release(id, pay)
    local c = Data()
    if not c then return end
    local had = c.held[id] or 0
    c.held[id] = nil
    pay = pay == nil and had or pay
    if pay > 0 then c.cogs = c.cogs + math.floor(pay) end
end

-- At login: stakes still held were on duels that broke off.
function Cosmetics.RefundHeld()
    local c = Data()
    if not c then return end
    for id in pairs(c.held) do Cosmetics.Release(id) end
end

-- The most one opponent's stakes can pay in a day.
Cosmetics.STAKE_DAILY = 25000

local function Today() return (date or os.date)("%Y%m%d") end

-- `gain` Cogs won from `opponent`'s stake: as much of it as today's allowance from them leaves.
function Cosmetics.StakeWin(opponent, gain)
    local c = Data()
    gain = math.max(0, math.floor(tonumber(gain) or 0))
    if not c or gain == 0 then return 0 end
    local key, day = tostring(opponent or ""):lower(), Today()
    local p = c.pots[key]
    if type(p) ~= "table" or p.d ~= day then p = { d = day, n = 0 }; c.pots[key] = p end
    gain = math.min(gain, math.max(0, Cosmetics.STAKE_DAILY - (tonumber(p.n) or 0)))
    p.n = (tonumber(p.n) or 0) + gain
    c.won = (tonumber(c.won) or 0) + gain
    return gain
end

-- The wallet's seal --------------------------------------------------------------------------
-- Sealed when the game logs out and checked at the next login. A wallet that no longer matches its
-- seal is flagged for good: it keeps no more than play could have earned, and puts up no stakes.

local SALT = "cog-wheel/7f3a"

local function Hash(s)
    local a, b = 5381, 52711
    for i = 1, #s do
        local ch = s:byte(i)
        a = (a * 33 + ch) % 2147483647
        b = (b * 48271 + ch * 7 + i) % 2147483629
    end
    return ("%08x%08x"):format(a, b)
end

local function HeldSum(c)
    local n = 0
    for _, v in pairs(c.held) do n = n + (tonumber(v) or 0) end
    return n
end

local function Seal(c)
    local owned = {}
    for key, v in pairs(c.owned) do if v then owned[#owned + 1] = tostring(key) end end
    table.sort(owned)
    return "1" .. Hash(table.concat({
        SALT, tostring(c.cogs), tostring(HeldSum(c)), tostring(c.won or 0), c.flag and "f" or "",
        tostring(c.stats.boards or 0), tostring(c.stats.duels or 0), table.concat(owned, ","),
    }, "|"))
end

-- About the most the profile's play could have paid, generously.
local function Earnable(c)
    local boards, duels = tonumber(c.stats.boards) or 0, tonumber(c.stats.duels) or 0
    return math.floor(boards * 12 + math.ceil(boards / 15) * 100 + duels * 12 + (tonumber(c.won) or 0) + (tonumber(c.quested) or 0) + (tonumber(c.trinketed) or 0) + 5000)
end

-- Wallets sealed before this version were checked on their first seal against counts that play had
-- only just begun to keep, and honest ones were flagged; each such flag is lifted once.
local SEAL_VERSION = 2

-- At login, before anything spends.
function Cosmetics.Verify()
    local c = Data()
    if not c then return end
    if c.v == nil or (tonumber(c.sv) or 1) < SEAL_VERSION then
        -- never sealed, or sealed by the old check: kept to what play could have paid, unflagged
        c.flag = nil
        if c.cogs + HeldSum(c) > Earnable(c) then c.held, c.cogs = {}, Earnable(c) end
        c.sv = SEAL_VERSION
    elseif c.v ~= Seal(c) then
        c.flag = true
    end
    if c.flag and c.cogs + HeldSum(c) > Earnable(c) then
        c.held, c.cogs = {}, Earnable(c)
    end
    local day = Today()
    for key, p in pairs(c.pots) do
        if type(p) ~= "table" or p.d ~= day then c.pots[key] = nil end
    end
    c.v = Seal(c)
end

-- At logout.
function Cosmetics.Reseal()
    local c = Data()
    if c then c.v = Seal(c) end
end

-- Whether Cogs may be staked on a duel.
function Cosmetics.CanWager()
    local c = Data()
    return Cosmetics.On() and not c.flag
end

-- Whether the wallet failed its seal (and so puts up no stakes).
function Cosmetics.Flagged()
    local c = Data()
    return c ~= nil and c.flag == true
end

-- Name colours ------------------------------------------------------------------------------

-- `tier` if it is a real one (from another player, say), else nil.
function Cosmetics.ValidTier(tier)
    return type(tier) == "string" and Cosmetics.COLOR[tier] and tier or nil
end

function Cosmetics.NameTier()
    local tier = Cosmetics.On() and Data().equipped.name
    return Cosmetics.COLOR[tier or ""] and tier or Cosmetics.NAME_START
end

function Cosmetics.OwnsName(tier)
    return tier == Cosmetics.NAME_START or Cosmetics.Owns("all", "name", tier)
end

function Cosmetics.EquipName(tier)
    local c = Data()
    if c then c.equipped.name = tier end
end

-- `name` in a tier's colour, as chat text.
function Cosmetics.Colored(name, tier)
    return "|cff" .. (Cosmetics.COLOR[tier] or Cosmetics.COLOR.poor) .. name .. "|r"
end

-- The player's own name as the Wardrobe has it dressed, or nil while the Wardrobe is off.
function Cosmetics.OwnName(name)
    if not Cosmetics.On() then return end
    return Cosmetics.Colored(name, Cosmetics.NameTier())
end

-- Title statistics --------------------------------------------------------------------------
-- Lifetime counts kept from play (counted whether or not the Wardrobe is on). One may be worn
-- under the name: on the menu, and to both players in a duel. Each shows as STAT_<KEY>'s text
-- with the count in gold.
Cosmetics.STATS = { "boards", "score", "duels", "bought", "shattered", "caught" }
Cosmetics.STAT_BY = {}
for _, key in ipairs(Cosmetics.STATS) do Cosmetics.STAT_BY[key] = true end

function Cosmetics.Count(key, n)
    local c = Data()
    n = tonumber(n) or 1
    if not c or not Cosmetics.STAT_BY[key] or n <= 0 or n ~= n then return end
    c.stats[key] = math.min(1e300, math.floor((tonumber(c.stats[key]) or 0) + n))
end

function Cosmetics.Stat(key)
    local c = Data()
    return c and tonumber(c.stats[key]) or 0
end

-- The stat worn as a title, or nil (none worn, or the Wardrobe off).
function Cosmetics.TitleStat()
    local key = Cosmetics.On() and Data().equipped.stat
    return Cosmetics.STAT_BY[key or ""] and key or nil
end

function Cosmetics.EquipStat(key)
    local c = Data()
    if c then c.equipped.stat = Cosmetics.STAT_BY[key or ""] and key or nil end
end

-- `key` at `value` as a line of text ("1,234 boards cleared"), or "" for none.
function Cosmetics.StatText(key, value)
    if not Cosmetics.STAT_BY[key or ""] then return "" end
    return ns.L["STAT_" .. key:upper()]:format("|cffffd100" .. ns.FormatNumber(math.floor(tonumber(value) or 0)) .. "|r")
end

-- The worn title as text, or "".
function Cosmetics.TitleText()
    local key = Cosmetics.TitleStat()
    return key and Cosmetics.StatText(key, Cosmetics.Stat(key)) or ""
end

-- The worn title as it travels to another player ("key=value"), or "".
function Cosmetics.TitleWire()
    local key = Cosmetics.TitleStat()
    return key and (key .. "=" .. Cosmetics.Stat(key)) or ""
end

-- Another player's "key=value" as text, or nil when it is not one.
function Cosmetics.WireText(wire)
    if type(wire) ~= "string" then return end
    -- (a big count comes as 1.25e+21)
    local key, value = wire:match("^(%a+)=([%d%.e%+]+)$")
    value = tonumber(value)
    if not (key and Cosmetics.STAT_BY[key] and value and value <= 1e300) then return end
    return Cosmetics.StatText(key, value)
end

-- Shining gold, alive (call each frame): the name sits in a warm gold, now and then a pale
-- gleam sweeps across it letter by letter, and a few small stars wink on and off around it.
local SHINE_BASE, SHINE_GLEAM = { 0.98, 0.76, 0.26 }, { 1, 0.97, 0.78 }
local SHINE_EVERY, SHINE_SWEEP = 4, 1.1     -- seconds between gleams, seconds one takes
local SPARKS, SPARK_LIFE = 3, 0.7
local function Spark(fs)
    local parent = fs:GetParent()
    local s = parent:CreateTexture(nil, "OVERLAY", nil, 7)
    s:SetTexture("Interface\\Cooldown\\star4")
    s:SetBlendMode("ADD")
    s:SetVertexColor(1, 0.88, 0.5)
    s.next = 0
    return s
end
function Cosmetics.Shine(fontString, t, name)
    t = t or GetTime()
    name = name or fontString.shineName or fontString:GetText() or ""
    fontString.shineName = name
    fontString:SetTextColor(1, 1, 1)
    local chars = {}
    for ch in name:gmatch("[%z\1-\127\194-\244][\128-\191]*") do chars[#chars + 1] = ch end
    local phase = (t % SHINE_EVERY) / SHINE_SWEEP          -- 0..1 while the gleam crosses
    local out = {}
    for i, ch in ipairs(chars) do
        local at = (i - 0.5) / math.max(1, #chars)
        local d = math.abs(at - (phase * 1.6 - 0.3))       -- the band starts and ends off the name
        local k = phase <= 1 and math.max(0, 1 - d / 0.22) or 0
        k = k * k
        out[#out + 1] = ("|cff%02x%02x%02x%s"):format(
            (SHINE_BASE[1] + (SHINE_GLEAM[1] - SHINE_BASE[1]) * k) * 255,
            (SHINE_BASE[2] + (SHINE_GLEAM[2] - SHINE_BASE[2]) * k) * 255,
            (SHINE_BASE[3] + (SHINE_GLEAM[3] - SHINE_BASE[3]) * k) * 255, ch)
    end
    fontString:SetText(table.concat(out) .. "|r")
    -- the stars: each waits a while, then swells and fades somewhere on the name
    fontString.sparks = fontString.sparks or {}
    local w, h = fontString:GetStringWidth() or 0, fontString:GetStringHeight() or 0
    for i = 1, SPARKS do
        local s = fontString.sparks[i] or Spark(fontString)
        fontString.sparks[i] = s
        if t >= s.next then
            s.born, s.next = t, t + SPARK_LIFE + 0.8 + math.random() * 2.2
            s.x, s.y = (math.random() - 0.5) * w, (math.random() - 0.5) * h * 0.9
            s.size = 7 + math.random() * 4
        end
        local age = (t - (s.born or -99)) / SPARK_LIFE
        if age < 1 then
            local k = math.sin(age * math.pi)
            s:ClearAllPoints()
            s:SetPoint("CENTER", fontString, "CENTER", s.x, s.y)
            s:SetSize(s.size * k + 0.1, s.size * k + 0.1)
            s:SetAlpha(0.85 * k)
            if s.SetRotation then s:SetRotation(age * 1.2) end
            s:Show()
        else
            s:Hide()
        end
    end
end

-- Back to a plain colour: drops the per-letter gold and hides the stars.
function Cosmetics.Unshine(fontString)
    if fontString.shineName then fontString:SetText(fontString.shineName) end
    fontString.shineName = nil
    for _, s in ipairs(fontString.sparks or {}) do s:Hide() end
end
