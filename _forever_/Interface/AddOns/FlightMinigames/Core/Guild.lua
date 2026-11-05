local _, ns = ...

-- Guild records. Each player's best per game and bucket travels to guildmates
-- who run the addon as hidden addon messages, never in chat:
--   "S<TAB>game<TAB>bucket<TAB>score"   a best score; after the sender's name (which every message
--                                        ends with) may come the class file name and the date of the score
--                                        ("...<TAB>name<TAB>MAGE<TAB>1760000000"), each of them optional
--   "R"                                  asks everyone to send theirs again
--   "N<TAB>tier"                         the sender's name colour (the Wardrobe's), while it is on

local Guild = {}
ns.Guild = Guild

local PREFIX = "FFGames"
local TAB = "\t"
local REPLY_EVERY = 60       -- seconds between answers to "R"
local GAP = 0.3              -- seconds between messages sent

local lastReply = 0
local queue, draining = {}, false

local function sharing() return ns.db and ns.db.guildShare ~= false end
Guild.Sharing = sharing

-- Your name, as last read in the open: in combat the client may hand over a hidden value,
-- which cannot be compared or sent.
local lastName
function ns.PlayerName()
    local name = UnitName("player")
    if issecretvalue and issecretvalue(name) then return lastName end
    lastName = name
    return name
end
local myName = ns.PlayerName

-- Guild names are plain; in combat or an instance the client can hand over a
-- hidden value or a stand-in such as "Trusted Individual", which has a space.
local function usable(name)
    if issecretvalue and issecretvalue(name) then return false end
    return type(name) == "string" and name ~= "" and not name:find(" ", 1, true)
end

local function drain()
    local message = table.remove(queue, 1)
    if not message then draining = false; return end
    if IsInGuild() then pcall(C_ChatInfo.SendAddonMessage, PREFIX, message, "GUILD") end
    C_Timer.After(GAP, drain)
end

-- The sender's name rides at the end of every message: the client may hand
-- the receiver a stand-in ("Trusted Individual") instead of the real sender.
local function send(message, extra)
    if not sharing() then return end
    local me = myName()
    if not me then return end
    queue[#queue + 1] = message .. TAB .. me .. (extra or "")
    if not draining then draining = true; drain() end
end

-- Keeps a guildmate's score if it beats the one held. True if it changed.
local function remember(gameId, bucket, name, score, class, when)
    local byGame = ns.db.guild[gameId]
    if not byGame then byGame = {}; ns.db.guild[gameId] = byGame end
    local byBucket = byGame[bucket]
    if not byBucket then byBucket = {}; byGame[bucket] = byBucket end
    local held = byBucket[name]
    if held and held.score >= score then
        -- the same score again may bring the class and date an older message left out
        if held.score == score then
            held.class = held.class or class
            held.date = held.date or when
        end
        return false
    end
    byBucket[name] = { score = score, time = time(), class = class, date = when }
    return true
end

-- A game's class and date for a best: `entry` is the ranked entry (or the game's own record) behind it.
local function details(game, bucket, entry)
    local class = game and game.GuildClass and game:GuildClass(bucket, entry)
    local when = entry and tonumber(entry.time)
    return class, when and when > 0 and math.floor(when) or nil
end

function Guild.Submit(gameId, bucket, score, entry)
    if not (IsInGuild() and score > 0) then return end
    local class, when = details(ns.Arcade.games[gameId], bucket, entry)
    local extra = (class or when) and (TAB .. (class or "") .. (when and (TAB .. when) or "")) or nil
    send(table.concat({ "S", gameId, bucket, score }, TAB), extra)
end

-- Our name colour, for guildmates' boards (only while the Wardrobe is on).
function Guild.SendName()
    if IsInGuild() and ns.Cosmetics and ns.Cosmetics.On() then send("N" .. TAB .. ns.Cosmetics.NameTier()) end
end

-- A guildmate's name colour, if they have sent one (and ours is shown at all).
function Guild.NameTier(name)
    if not (ns.Cosmetics and ns.Cosmetics.On()) then return end
    return ns.db.guildNames and ns.Cosmetics.ValidTier(ns.db.guildNames[name])
end

function Guild.BroadcastBests()
    Guild.SendName()
    for gameId, buckets in pairs(ns.db.scores) do
        for bucket, list in pairs(buckets) do
            if list[1] then Guild.Submit(gameId, bucket, list[1].score, list[1]) end
        end
    end
    -- and a game's own bests kept outside its ranked lists (GuildBests: { [bucket] = score })
    for gameId, game in pairs(ns.Arcade.games) do
        if game.GuildBests then
            for bucket, score in pairs(game:GuildBests()) do
                Guild.Submit(gameId, bucket, score, game.GuildEntry and game:GuildEntry(bucket))
            end
        end
    end
end

-- Your own best for a game and bucket: a game's own (OwnGuildBest) or its ranked list's.
local function ownBest(gameId, bucket)
    local game = ns.Arcade.games[gameId]
    local own = game and game.OwnGuildBest and game:OwnGuildBest(bucket)
    return own or ns.Scores.Best(gameId, bucket)
end

-- How many guildmates have sent a record for a game, in any bucket.
function Guild.Sharers(gameId)
    local seen, n = {}, 0
    for _, held in pairs(ns.db.guild[gameId] or {}) do
        for name in pairs(held) do
            if not seen[name] and usable(name) and name ~= myName() then seen[name] = true; n = n + 1 end
        end
    end
    return n
end

-- The best `count` records for a game and bucket, your own included (count nil: all of them).
function Guild.Top(gameId, bucket, count)
    local byGame = ns.db.guild[gameId]
    local held = byGame and byGame[bucket] or {}
    local me = myName()
    local rows = {}
    for name, entry in pairs(held) do
        local s = type(entry) == "table" and entry.score
        if usable(name) and name ~= me and type(s) == "number" and s == s then
            rows[#rows + 1] = { name = name, score = entry.score, time = entry.time, class = entry.class, date = entry.date }
        else
            held[name] = nil       -- a stand-in, our own score echoed back, or a bad entry
        end
    end
    local own = ownBest(gameId, bucket)
    if own > 0 and me then
        local game = ns.Arcade.games[gameId]
        local entry = game and game.GuildEntry and game:GuildEntry(bucket) or ns.Scores.List(gameId, bucket)[1]
        local class, when = details(game, bucket, entry)
        rows[#rows + 1] = { name = me, score = own, own = true, class = class, date = when }
    end
    table.sort(rows, function(a, b) return a.score > b.score end)
    for i = #rows, (count or #rows) + 1, -1 do rows[i] = nil end
    return rows
end

-- Messages come from other players, so only a whole, sane score for a real
-- game's own bucket is kept (a NaN would break the sort, a made-up bucket
-- would sit in everyone's saved variables).
local MAX_SCORE = 1e300
local function validBucket(game, bucket)
    for _, group in ipairs(game.guildGroups or {}) do
        if bucket == group.bucket then return true end
    end
    if game.GuildBucket and game:GuildBucket(bucket) then return true end
    return bucket == (game.Bucket and game:Bucket() or "default")
end
-- A class file name ("MAGE") and a date, when a message has them: anything else is left out.
local function validClass(class)
    return type(class) == "string" and #class <= 16 and class:match("^%u+$") and class or nil
end
local function validDate(when)
    when = tonumber(when)
    if not when or when ~= when or when < 1e9 or when > 4e9 then return nil end
    return math.floor(when)
end
local function validScore(score)
    score = tonumber(score)
    if not score or score ~= score or score < 1 or score > MAX_SCORE then return nil end
    return math.floor(score)
end

local function onMessage(text, sender)
    if not sharing() then return end
    local fields = { strsplit(TAB, text) }
    local kind = fields[1]
    -- the name carried in the message (last field) wins over the sender
    local width = kind == "S" and 5 or kind == "N" and 3 or 2
    local name = fields[width] or (usable(sender) and Ambiguate(sender, "short"))
    if not usable(name) or name == myName() then return end
    local gameId, bucket, score = fields[2], fields[3], fields[4]
    if kind == "N" then
        local tier = ns.Cosmetics.ValidTier(gameId)
        ns.db.guildNames = ns.db.guildNames or {}
        if tier and ns.db.guildNames[name] ~= tier then
            ns.db.guildNames[name] = tier
            ns.Window:UpdateSidebar()
        end
    elseif kind == "S" then
        local game = gameId and ns.Arcade.games[gameId]
        score = validScore(score)
        if game and score and validBucket(game, bucket)
            and remember(gameId, bucket, name, score, validClass(fields[6]), validDate(fields[7])) then
            ns.Window:UpdateSidebar()
        end
    elseif kind == "R" and GetTime() - lastReply > REPLY_EVERY then
        lastReply = GetTime()
        C_Timer.After(1 + math.random() * 4, Guild.BroadcastBests)
    end
end

local started = false
local function announce()
    if IsInGuild() then send("R"); Guild.BroadcastBests() end
end

function Guild.Init()
    ns.db.guild = ns.db.guild or {}
    if not sharing() then return end
    if started then return announce() end      -- sharing was switched back on
    started = true
    C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)
    local listener = CreateFrame("Frame")
    listener:RegisterEvent("CHAT_MSG_ADDON")
    listener:SetScript("OnEvent", function(_, _, prefix, text, channel, sender)
        -- any of these can be a hidden value, which cannot even be compared; other
        -- addons' messages are turned away on the prefix alone
        if issecretvalue and issecretvalue(prefix) or prefix ~= PREFIX then return end
        if issecretvalue and (issecretvalue(text) or issecretvalue(channel) or issecretvalue(sender)) then return end
        if channel == "GUILD" then ns.SafeCall("Guild", onMessage, text, sender) end
    end)
    C_Timer.After(15, announce)      -- once the guild roster is known
end
