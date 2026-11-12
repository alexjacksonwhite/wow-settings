local _, ns = ...

-- Peg'gul duels: two players, a board each, side by side; you always have the left one.
--
-- Challenge someone from Peg'gul's menu (Duel) or with /pduel (your target, or a name). They get
-- a popup like a duel request; on Accept both windows open wide on the duel. First each player
-- picks a class and confirms it; whoever hasn't within D.PICK seconds keeps the one their menu
-- has. Once both are in, the boards come out and count down. The players take
-- turns: each has Game.DUEL_ORBS orbs and D.CLOCK seconds of aiming, counted only while it is
-- their shot (a chess clock). Free orbs come at Classic's marks; there is no bucket. Lighting every
-- legendary brings a fresh board, the orbs held carried over (no Power Infusion). When both are
-- out of orbs or time, the higher score wins.
--
-- Both screens play both boards. A shot travels as its angle alone (rounded to D.ANGLE_DP places
-- on both sides first) and each board's luck comes from a seed both share (Game.Seeded), so a
-- board played out from the same shots ends the same everywhere. The game is stepped in whole
-- Game.STEP steps, never by the frame, so nothing hangs on frame rate. After each shot the shooter
-- sends the score it made; that one counts, should the two ever differ.
--
-- A duel may be played for Cogs (Core/Cosmetics.lua, while the Wardrobe is on): the challenger
-- types a stake, the one challenged matches it (or all they have, if less), both stakes are held
-- out of the wallets until the end, and the winner takes both (a draw gives each theirs back). A
-- duel that breaks off is no contest: each gets their stake back. Playing pays a few Cogs too.
-- Both players' names show in their Wardrobe name colours.
--
-- Hidden addon messages, whispered, on the games' prefix (never in chat):
--   DI id proto seed maps master stake tier title   an invite (stake, tier: the Cogs offered, the name
--                                                 colour; title: the worn statistic, "key=count")
--   DA id master stake tier w title                 accepted (stake: the Cogs matched; w: wagers understood)
--   DD id reason                   declined/busy    DC id            the invite withdrawn
--   DS id n angle clock            shot n           DR id n score    shot n's score
--   DT id n                        out of time      DM id angle      where they are aiming
--   DP id                          still here       DQ id            forfeited
--   DK id master                   the class they confirmed

local AP = ns.PegCraft
local Game = AP.Game
local Media, Widgets, L, Arcade = ns.Media, ns.Widgets, ns.L, ns.Arcade

local Duel = {
    id = "pegduel",
    nameKey = "AP_NAME",
    wide = 672,          -- both boards side by side: the window takes the sidebar's room for them
    fieldGrow = 114,     -- and grows for the score race above them and the names below
    barHeight = 0,
}
AP.Duel = Duel
-- opened by the window like a game, but it has no card on the hub
Arcade.games[Duel.id] = Duel

local D = {
    PROTOCOL = 2,
    PREFIX = "FFGames",
    PICK = 10,             -- seconds to confirm a class before the menu's is taken
    PICK_GRACE = 10,       -- how long past that the other's choice is waited for (then theirs from the invite)
    CLOCK = 15,            -- seconds of aiming each player has
    INVITE_TIME = 30,      -- seconds an invite waits for an answer
    ANGLE_DP = 4,          -- a shot's angle travels rounded to this many places
    PING_EVERY = 5,        -- seconds between "still here"s when nothing else was sent
    SILENT_LIMIT = 25,     -- seconds without a word from the other player: they have left
    AIM_EVERY = 0.7,       -- the least time between two aim updates sent
    RESULT_WAIT = 4,       -- how long the end waits for the last shot's score to arrive
    MAX_STEPS = 480,       -- physics steps a board may take in one frame (catching up)
    SEND_TOKENS = 8,       -- messages that may go at once; one more each second (the server's limit is 10)
    COG_WIN = 10, COG_DRAW = 3, COG_LOSS = 1,    -- Cogs for playing a duel out (on top of any stake)
    COG_SHOTS = 3,         -- shots each side must have taken for those to count
    MAX_STAKE = 25000,     -- the most either side may put up
    -- layout, in the duel's own pixels (the window's field is Duel.wide x FIELD_H + fieldGrow)
    TOP_H = 46, PANEL_Y = 50, SIDE = 8, GAP = 16, FOOT_Y = 526, FOOT_H = 50,
    INTRO = 0.75,          -- the boards sliding out and settling
    APPEAR = 0.7,          -- then the pegs coming in, top to bottom
    COUNT = 3,             -- then 3, 2, 1, a second each, before the first shot
    GUIDE_DOTS = 40, GUIDE_SPACING = 4, GUIDE_DRIFT = 6,
    MAX_FLOATS = 30,
    CANNON = 40, POINTER = 23, GEAR = 50,
}
Duel.D = D

local TAB = "\t"
local ME, THEM = "me", "them"
local MAP_KEYS = {}
for _, b in ipairs(Game.DUEL_BOARDS) do MAP_KEYS[b.key] = true end
local MASTERS = {}
for _, m in ipairs(Game.MASTERS) do MASTERS[m] = true end

local function Tex(name) return Media.Tex("pegs/" .. name) end
local GOLD, RED, WHITE = { 1, 0.82, 0 }, { 1, 0.25, 0.2 }, { 1, 1, 1 }
local ME_COLOR, THEM_COLOR = { 0.58, 0.36, 1 }, { 1, 0.42, 0.1 }
-- the pegs' colours and gems are Peg'gul's own
local COLORS, GEMS, BRIGHT, UNLIT_GLOW = AP.K.COLORS, AP.K.GEMS, AP.K.BRIGHT, AP.K.UNLIT_GLOW
local ORB_COLOR = {
    warrior = { 0.85, 0.3, 0.25 }, pyromancer = { 1, 0.45, 0.1 }, hunter = { 0.6, 0.95, 0.45 },
    priest = { 1, 0.9, 0.55 }, warlock = { 0.7, 0.4, 1 }, shaman = { 0.55, 0.8, 1 },
}

local function Now() return GetTime() end
local function Clamp(x, a, b) return x < a and a or (x > b and b or x) end
local function EaseOut(t) t = Clamp(t, 0, 1); return 1 - (1 - t) ^ 3 end

local Place = Media.Place

local function Say(text, r, g, b)
    if UIErrorsFrame and UIErrorsFrame.AddMessage then
        UIErrorsFrame:AddMessage(text, r or 1, g or 0.82, b or 0, 1)
    else
        ns.Print(text)
    end
end

local function Short(n) return ns.FormatNumber(math.floor(n or 0), 1e4) end

-- Names ----------------------------------------------------------------------------

local function MyName() return ns.PlayerName() end
local function Realm() return (GetNormalizedRealmName and GetNormalizedRealmName()) or "" end
-- "name" or "Name-Realm" as Name-Realm, so two spellings of one player compare alike
local function Full(name)
    if type(name) ~= "string" or name == "" then return nil end
    if not name:find("-", 1, true) then
        local realm = Realm()
        if realm ~= "" then name = name .. "-" .. realm end
    end
    return name
end
local function Same(a, b) return a and b and Full(a):lower() == Full(b):lower() end
-- a player's name as shown: without the realm
local function ShortName(name)
    if not name then return "?" end
    return name:match("^[^-]+") or name
end
local function Usable(v)
    if issecretvalue and issecretvalue(v) then return false end
    return type(v) == "string" and v ~= ""
end

-- Saved duel records: ns.db.pegDuels[lower full name] = { w, l, d }.
function Duel.Record(name)
    ns.db.pegDuels = ns.db.pegDuels or {}
    local key = Full(name) and Full(name):lower() or "?"
    local r = ns.db.pegDuels[key]
    if not r then r = { w = 0, l = 0, d = 0 }; ns.db.pegDuels[key] = r end
    return r
end

function Duel:ClearHistory()
    if ns.db then ns.db.pegDuels = {} end
end

-- Sending ----------------------------------------------------------------------------
-- The server lets a prefix send about ten messages at once and one more a second; a queue keeps
-- under that, a message the server turns away waits and goes again, and only the newest aim waits.

local queue, tokens, lastToken = {}, D.SEND_TOKENS, 0
local pump

-- True once the message is gone (sent, or given up on); false to try it again in a second.
-- Newer clients answer with a result code (0 sent, 3 or 8 throttled), older ones true or false.
local THROTTLED = { [3] = true, [8] = true }
-- a whisper to someone on our own realm goes by their bare name: some clients (the beta) answer
-- "No player named ..." to Name-Realm even for a neighbour
local function WhisperTarget(target)
    local name, realm = target:match("^([^-]+)-(.+)$")
    if name and realm:lower() == Realm():lower() then return name end
    return target
end
local function SendNow(m)
    local ok, result
    if m.channel then
        ok, result = pcall(C_ChatInfo.SendAddonMessage, D.PREFIX, m.text, m.channel)
    else
        ok, result = pcall(C_ChatInfo.SendAddonMessage, D.PREFIX, m.text, "WHISPER", WhisperTarget(m.target))
    end
    if not ok or result == nil or result == true or result == 0 then return true end
    m.tries = (m.tries or 0) + 1
    if m.tries >= 5 then return true end
    return not (result == false or THROTTLED[result])
end

local function Pump()
    local now = Now()
    tokens = math.min(D.SEND_TOKENS, tokens + (now - lastToken))
    lastToken = now
    while queue[1] and tokens >= 1 do
        local m = queue[1]
        if not SendNow(m) then break end
        table.remove(queue, 1)
        tokens = tokens - 1
        Duel.lastSent = now
    end
    if queue[1] and not pump then
        pump = true
        C_Timer.After(1, function() pump = false; Pump() end)
    end
end

local function Send(target, ...)
    if not target then return end
    local text = table.concat({ ... }, TAB)
    queue[#queue + 1] = { text = text, target = target, aim = (select(1, ...)) == "DM" }
    Pump()
end
Duel.Send = Send

-- The same queue to the whole party or raid (Group Roll).
function Duel.SendGroup(channel, ...)
    if not channel then return end
    queue[#queue + 1] = { text = table.concat({ ... }, TAB), channel = channel }
    Pump()
end
Duel.Full, Duel.Same, Duel.ShortName, Duel.Usable, Duel.Say, Duel.Short = Full, Same, ShortName, Usable, Say, Short

-- An aim update goes only with spare room: shots and scores always come first.
local function SendAim(target, id, angle)
    for i = #queue, 1, -1 do if queue[i].aim then table.remove(queue, i) end end
    Pump()
    if tokens < 4 then return end
    Send(target, "DM", id, ("%.3f"):format(angle))
end

-- Inviting --------------------------------------------------------------------------

local function NewId() return ("%x%x"):format(math.random(0, 0xfffff), math.floor(GetTime() * 10) % 0xfff) end

local function ShuffledMaps(seed)
    local random = Game.Seeded(seed + 17)
    local keys = {}
    for i, b in ipairs(Game.DUEL_BOARDS) do keys[i] = b.key end
    for i = #keys, 2, -1 do
        local j = math.floor(random() * i) + 1
        keys[i], keys[j] = keys[j], keys[i]
    end
    return keys
end
Duel.ShuffledMaps = ShuffledMaps

local function MyMaster()
    local s = Arcade.Settings(AP.Module)
    return MASTERS[s.master] and s.master or "pyromancer"
end

Duel.MyMaster = MyMaster

function Duel:Busy()
    if AP.Group and AP.Group:Holds() then return true end
    return self.invite ~= nil or self.incoming ~= nil or (self.match and not self.match.over)
end

local function WagersOn() return ns.Cosmetics and ns.Cosmetics.On() end
local function MyTier() return WagersOn() and ns.Cosmetics.NameTier() or "" end
local function MyTitle() return WagersOn() and ns.Cosmetics.TitleWire() or "" end
local function StakesOn() return ns.Cosmetics and ns.Cosmetics.CanWager() end

-- Challenge `name`: first ask for a stake, when there are Cogs to put up.
function Duel:ChallengeAsk(name)
    if ns.PlayingInCombat() then Say(L.AP_DUEL_COMBAT, 1, 0.3, 0.2); return end
    name = name and strtrim(name)
    if StakesOn() and ns.Cosmetics.Cogs() > 0 and name and name ~= "" then
        ns.Popup("PEGCRAFT_DUEL_STAKE", ShortName(name), ns.FormatNumber(math.min(ns.Cosmetics.Cogs(), D.MAX_STAKE)), { name = name })
    else
        if WagersOn() and ns.Cosmetics.Flagged() and name and name ~= "" then Say(L.AP_DUEL_STAKES_BARRED, 1, 0.3, 0.2) end
        self:Challenge(name, 0)
    end
end

-- Challenge `name` (a player's name, with or without the realm), for `stake` Cogs.
function Duel:Challenge(name, stake)
    name = name and strtrim(name)
    if not name or name == "" then Say(L.AP_DUEL_NO_NAME, 1, 0.3, 0.2); return end
    if name:lower() == (MyName() or ""):lower() or Same(name, MyName()) then Say(L.AP_DUEL_SELF, 1, 0.3, 0.2); return end
    if self.match and not self.match.over then Say(L.AP_DUEL_IN_DUEL, 1, 0.3, 0.2); return end
    if self.invite then self:CancelInvite(true) end
    local seed = math.random(1, 2000000000)
    local invite = {
        id = NewId(), target = Full(name), seed = seed, maps = ShuffledMaps(seed), master = MyMaster(),
        at = Now(),
    }
    invite.stake = StakesOn() and ns.Cosmetics.Hold(invite.id, math.min(tonumber(stake) or 0, D.MAX_STAKE)) or 0
    self.invite = invite
    Send(invite.target, "DI", invite.id, D.PROTOCOL, seed, table.concat(invite.maps, ","), invite.master, invite.stake, MyTier(), MyTitle())
    ns.Popup("PEGCRAFT_DUEL_WAIT", ShortName(invite.target))
    C_Timer.After(D.INVITE_TIME + 1, function()
        if self.invite == invite then self:InviteExpired() end
    end)
end

function Duel:CancelInvite(quiet)
    local invite = self.invite
    if not invite then return end
    self.invite = nil
    if WagersOn() then ns.Cosmetics.Release(invite.id) end
    Send(invite.target, "DC", invite.id)
    StaticPopup_Hide("PEGCRAFT_DUEL_WAIT")
    if not quiet then Say(L.AP_DUEL_CANCELLED) end
end

function Duel:InviteExpired()
    local invite = self.invite
    if not invite then return end
    self.invite = nil
    if WagersOn() then ns.Cosmetics.Release(invite.id) end
    Send(invite.target, "DC", invite.id)
    StaticPopup_Hide("PEGCRAFT_DUEL_WAIT")
    Say(L.AP_DUEL_NO_ANSWER:format(ShortName(invite.target)), 1, 0.3, 0.2)
end

-- An invite has come in (already checked): ask.
-- The stake we would put up against an offer of `stake`: all of it, or all we have.
local function Match(stake) return StakesOn() and math.min(stake or 0, ns.Cosmetics.Cogs(), D.MAX_STAKE) or 0 end

function Duel:Invited(sender, id, seed, maps, master, stake, tier, title)
    self.incoming = { id = id, from = Full(sender), seed = seed, maps = maps, master = master, at = Now(), stake = stake, tier = tier, title = title }
    if not (ns.db and ns.db.mute) and SOUNDKIT and SOUNDKIT.IG_PLAYER_INVITE then PlaySound(SOUNDKIT.IG_PLAYER_INVITE) end
    if FlashClientIcon then FlashClientIcon() end
    local match = Match(stake)
    local wager = ""
    -- what they put up, always, and what the duel will be for
    if match > 0 and match < stake then
        wager = L.AP_DUEL_WAGER_ALL:format(ns.FormatNumber(stake), ns.FormatNumber(match), ns.FormatNumber(match))
    elseif match > 0 then
        wager = L.AP_DUEL_WAGER:format(ns.FormatNumber(match))
    elseif (stake or 0) > 0 and WagersOn() and ns.Cosmetics.Flagged() then
        wager = L.AP_DUEL_WAGER_BARRED:format(ns.FormatNumber(stake))
    elseif (stake or 0) > 0 and WagersOn() then
        wager = L.AP_DUEL_WAGER_NONE:format(ns.FormatNumber(stake))
    end
    -- (mid-fight it is turned down: no popup, and the challenger hears why)
    if ns.PlayingInCombat() then
        self.incoming = nil
        Send(sender, "DD", id, "combat")
        return
    end
    StaticPopup_Show("PEGCRAFT_DUEL_REQUEST", ShortName(sender), wager)
end

function Duel:AcceptIncoming()
    local inc = self.incoming
    if not inc then return end
    self.incoming = nil
    if InCombatLockdown() then
        Send(inc.from, "DD", inc.id, "combat")
        Say(L.AP_DUEL_COMBAT, 1, 0.3, 0.2)
        return
    end
    local mine = MyMaster()
    local stake = WagersOn() and ns.Cosmetics.Hold(inc.id, Match(inc.stake)) or 0
    Send(inc.from, "DA", inc.id, mine, stake, MyTier(), "w", MyTitle())
    self:Start({
        id = inc.id, opponent = inc.from, seed = inc.seed, maps = inc.maps,
        myMaster = mine, theirMaster = inc.master, challenger = false, stake = stake, theirTier = inc.tier, theirTitle = inc.title,
    })
end

function Duel:DeclineIncoming(reason)
    local inc = self.incoming
    if not inc then return end
    self.incoming = nil
    Send(inc.from, "DD", inc.id, reason or "no")
end

-- Receiving --------------------------------------------------------------------------

local lastInviteFrom = {}

function Duel:OnMessage(text, sender)
    local kind, id, a, b, c, d, e, f, g = strsplit(TAB, text)
    if type(kind) ~= "string" or kind:sub(1, 1) ~= "D" or not id then return end
    if kind == "DI" then
        local proto, seed, maps, master = tonumber(a), tonumber(b), c, d
        local key = Full(sender):lower()
        if Now() - (lastInviteFrom[key] or -99) < 3 then return end      -- a burst of invites: the first counts
        lastInviteFrom[key] = Now()
        if proto ~= D.PROTOCOL then Send(Full(sender), "DD", id, "version"); return end
        if not ns.db or not ns.db.enabled then Send(Full(sender), "DD", id, "off"); return end
        if self:Busy() then Send(Full(sender), "DD", id, "busy"); return end
        if not seed or seed ~= math.floor(seed) or seed < 1 or seed > 2147483646 then return end
        local list = {}
        for key2 in tostring(maps or ""):gmatch("[^,]+") do
            if not MAP_KEYS[key2] or #list >= 10 then return end
            list[#list + 1] = key2
        end
        if #list == 0 then return end
        local stake = math.floor(tonumber(e) or 0)
        if stake ~= stake or stake < 0 then stake = 0 end
        stake = math.min(stake, D.MAX_STAKE)
        self:Invited(sender, id, seed, list, MASTERS[master] and master or "pyromancer", stake, ns.Cosmetics.ValidTier(f), ns.Cosmetics.WireText(g))
        return
    end
    -- an invite of ours answered
    local invite = self.invite
    if invite and id == invite.id and Same(sender, invite.target) then
        if kind == "DA" then
            self.invite = nil
            StaticPopup_Hide("PEGCRAFT_DUEL_WAIT")
            -- the stake they matched (none from a player whose addon knows nothing of wagers),
            -- never more than ours; what we put up beyond it comes back
            local stake = d == "w" and math.floor(tonumber(b) or 0) or 0
            if stake ~= stake or stake < 0 then stake = 0 end
            stake = math.min(stake, invite.stake or 0)
            if WagersOn() then stake = ns.Cosmetics.Hold(invite.id, stake) end
            if (invite.stake or 0) > stake then
                local who = ShortName(invite.target)
                if stake > 0 then Say(L.AP_DUEL_STAKE_LESS:format(who, ns.FormatNumber(stake)))
                else Say(L.AP_DUEL_STAKE_NONE:format(who)) end
            end
            self:Start({
                id = invite.id, opponent = invite.target, seed = invite.seed, maps = invite.maps,
                myMaster = invite.master, theirMaster = MASTERS[a] and a or "pyromancer", challenger = true,
                stake = stake, theirTier = ns.Cosmetics.ValidTier(c), theirTitle = ns.Cosmetics.WireText(e),
            })
        elseif kind == "DD" then
            self.invite = nil
            if WagersOn() then ns.Cosmetics.Release(invite.id) end
            StaticPopup_Hide("PEGCRAFT_DUEL_WAIT")
            local why = L["AP_DUEL_DECLINED_" .. tostring(a):upper()]
            if why == "AP_DUEL_DECLINED_" .. tostring(a):upper() then why = L.AP_DUEL_DECLINED end
            Say(why:format(ShortName(invite.target)), 1, 0.3, 0.2)
        end
        return
    end
    -- an invite to us withdrawn
    local inc = self.incoming
    if inc and kind == "DC" and id == inc.id and Same(sender, inc.from) then
        self.incoming = nil
        StaticPopup_Hide("PEGCRAFT_DUEL_REQUEST")
        Say(L.AP_DUEL_WITHDRAWN:format(ShortName(sender)))
        return
    end
    local m = self.match
    if not (m and id == m.id and Same(sender, m.opponent)) or m.over then return end
    m.heard = Now()
    local them = m.them
    if kind == "DS" then
        local n, angle, clock = tonumber(a), tonumber(b), tonumber(c)
        if not (n and angle and clock) or n ~= math.floor(n) or n < 1 or n > 500 then return end
        if angle ~= angle or math.abs(angle) > Game.MAX_ANGLE + 0.01 then return end
        them.queue[n] = { angle = angle, clock = Clamp(clock, 0, D.CLOCK) }
    elseif kind == "DR" then
        local n, score = tonumber(a), tonumber(b)
        if n and score and score == score and score >= 0 and score <= Game.SCORE_CAP then
            them.reported[n] = math.floor(score)
            them.lastReported = math.max(them.lastReported or 0, n)
            if n == them.shots and not them.busy then them.game.score = math.floor(score) end
        end
    elseif kind == "DT" then
        them.timedOut = tonumber(a) or them.shots
    elseif kind == "DM" then
        local angle = tonumber(a)
        if angle and angle == angle then them.aimTarget = Clamp(angle, -Game.MAX_ANGLE, Game.MAX_ANGLE) end
    elseif kind == "DK" then
        if m.phase == "CLASS" and not them.confirmed and MASTERS[a] then
            them.confirmed = a
            self:PaintPick()
        end
    elseif kind == "DQ" then
        self:Finish("forfeit")
    end
end

function Duel.Init()
    if Duel.listener then return end
    C_ChatInfo.RegisterAddonMessagePrefix(D.PREFIX)
    local f = CreateFrame("Frame")
    f:RegisterEvent("CHAT_MSG_ADDON")
    f:SetScript("OnEvent", function(_, _, prefix, text, channel, sender)
        -- other addons' messages are turned away on the prefix alone
        if issecretvalue and issecretvalue(prefix) or prefix ~= D.PREFIX then return end
        if not (Usable(text) and Usable(channel) and Usable(sender)) then return end
        if channel == "WHISPER" then ns.SafeCall("Duel", Duel.OnMessage, Duel, text, sender)
        elseif (channel == "PARTY" or channel == "RAID") and AP.Group then ns.SafeCall("Group", AP.Group.OnMessage, AP.Group, text, sender, channel) end
    end)
    Duel.listener = f
    -- the duel runs on its own clock, window open or not
    Duel.ticker = CreateFrame("Frame")
    Duel.ticker:Hide()
    Duel.ticker:SetScript("OnUpdate", function(_, elapsed)
        ns.SafeCall("Duel", Duel.Tick, Duel, math.min(elapsed, 0.25))
    end)
end

-- Popups --------------------------------------------------------------------------

local function EditBoxOf(dialog)
    return dialog.editBox or dialog.EditBox or (dialog.GetEditBox and dialog:GetEditBox())
end

StaticPopupDialogs["PEGCRAFT_DUEL_NAME"] = {
    text = "Challenge whom to a Peg'gul duel?",
    button1 = ACCEPT,
    button2 = CANCEL,
    hasEditBox = true,
    maxLetters = 64,
    OnShow = function(dialog)
        local box = EditBoxOf(dialog)
        if not box then return end
        local target = UnitIsPlayer and UnitIsPlayer("target") and not UnitIsUnit("target", "player")
            and GetUnitName and GetUnitName("target", true)
        box:SetText(Usable(target) and target or "")
        box:SetFocus()
        box:HighlightText()
    end,
    OnAccept = function(dialog)
        local box = EditBoxOf(dialog)
        if box then
            local name = box:GetText()
            C_Timer.After(0, function() Duel:ChallengeAsk(name) end)
        end
    end,
    EditBoxOnEnterPressed = function(box)
        local name = box:GetText()
        StaticPopup_Hide("PEGCRAFT_DUEL_NAME")
        Duel:ChallengeAsk(name)
    end,
    EditBoxOnEscapePressed = function() StaticPopup_Hide("PEGCRAFT_DUEL_NAME") end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}
-- the stake: any whole number of Cogs up to the wallet (0 for none)
local function StakeOf(dialog)
    local box = EditBoxOf(dialog)
    local n = box and tonumber((box:GetText() or ""):match("%d+")) or 0
    return math.max(0, math.min(n, ns.Cosmetics.Cogs()))
end
StaticPopupDialogs["PEGCRAFT_DUEL_STAKE"] = {
    text = "Wager Cogs on your duel with %s?\nYou can put up %s. Type 0 to play for none.",
    button1 = ACCEPT,
    button2 = CANCEL,
    hasEditBox = true,
    maxLetters = 10,
    OnShow = function(dialog)
        local box = EditBoxOf(dialog)
        if not box then return end
        box:SetText("0")
        box:SetFocus()
        box:HighlightText()
    end,
    OnAccept = function(dialog, data)
        local stake = StakeOf(dialog)
        C_Timer.After(0, function() Duel:Challenge(data and data.name, stake) end)
    end,
    EditBoxOnEnterPressed = function(box)
        local dialog = box:GetParent()
        local data, stake = dialog.data, StakeOf(dialog)
        StaticPopup_Hide("PEGCRAFT_DUEL_STAKE")
        Duel:Challenge(data and data.name, stake)
    end,
    EditBoxOnEscapePressed = function() StaticPopup_Hide("PEGCRAFT_DUEL_STAKE") end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}
StaticPopupDialogs["PEGCRAFT_DUEL_WAIT"] = {
    text = "Challenging %s to a Peg'gul duel...",
    button1 = CANCEL,
    OnAccept = function() Duel:CancelInvite() end,
    OnCancel = function(_, _, reason)
        if reason == "timeout" then Duel:InviteExpired() else Duel:CancelInvite() end
    end,
    timeout = D.INVITE_TIME,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}
StaticPopupDialogs["PEGCRAFT_DUEL_REQUEST"] = {
    text = "%s challenges you to a Peg'gul duel!%s",
    button1 = ACCEPT,
    button2 = DECLINE or "Decline",
    OnAccept = function() Duel:AcceptIncoming() end,
    OnCancel = function(_, _, reason) Duel:DeclineIncoming(reason == "timeout" and "timeout" or "no") end,
    timeout = D.INVITE_TIME,
    whileDead = true,
    hideOnEscape = true,
    showAlert = true,
    preferredIndex = 3,
}

-- The menu's Duel button and /pduel: who to challenge.
function Duel:AskName()
    ns.Popup("PEGCRAFT_DUEL_NAME")
end

SLASH_PEGCRAFTDUEL1 = "/pduel"
SlashCmdList.PEGCRAFTDUEL = function(input)
    local name = strtrim(input or "")
    if name == "" and UnitIsPlayer and UnitIsPlayer("target") and not UnitIsUnit("target", "player") then
        name = GetUnitName("target", true) or ""
    end
    if not Usable(name) then Duel:AskName() return end
    Duel:ChallengeAsk(name)
end

-- The match --------------------------------------------------------------------------

local function NewGame(match, side)
    side.game = Game.New(Game.Seeded(match.seed), { master = side.master, duel = { maps = match.maps } })
    side.game.onEvent = function(name2, data) Duel:OnGameEvent(side, name2, data) end
end

-- `master` is the class from the menu: the one shown while picking, and kept if none is confirmed.
local function NewSide(match, who, name, master)
    local side = {
        who = who, name = name, master = master, default = master, pick = master,
        clock = D.CLOCK, shots = 0, queue = {}, reported = {},
        acc = 0, busy = false, done = false, aim = 0, aimTarget = 0,
    }
    NewGame(match, side)
    return side
end

-- Both sides agreed: set the boards up and open the window on them.
function Duel:Start(opts)
    Duel.Init()
    StaticPopup_Hide("PEGCRAFT_DUEL_NAME")
    -- a solo run in hand is put away (a shot in the air plays out first) and shows behind the menu after
    local M = AP.Module
    if M and M.game and M.overlay and ns.Window.activeGame == M then ns.SafeCall("Duel", M.ToMenu, M) end
    local m = {
        id = opts.id, opponent = opts.opponent, seed = opts.seed, maps = opts.maps,
        challenger = opts.challenger, heard = Now(), started = Now(), phase = "CLASS", pickAt = Now(), t = 0,
        stake = opts.stake or 0,
    }
    self.match = m
    m.me = NewSide(m, ME, MyName(), opts.myMaster)
    m.them = NewSide(m, THEM, ShortName(opts.opponent), opts.theirMaster)
    m.me.tier = WagersOn() and ns.Cosmetics.NameTier() or nil
    m.them.tier = WagersOn() and opts.theirTier or nil
    -- the statistics each wears as a title, under the names
    m.me.title = WagersOn() and ns.Cosmetics.TitleText() or nil
    m.them.title = WagersOn() and opts.theirTitle or nil
    -- the challenger shoots first on an even seed
    local challengerFirst = m.seed % 2 == 0
    m.first = (challengerFirst == m.challenger) and ME or THEM
    m.turn = m.first
    m.record = Duel.Record(opts.opponent)
    Duel.ticker:Show()
    local win = ns.Window
    if win:Ensure() then
        win.frame:Show()
        win:OpenGame(self.id)
        win:ShowButtons(false, false, false)
    end
    self:ResetView()
end

function Duel:SideOf(who) return who == ME and self.match.me or self.match.them end

-- Your class, confirmed (from the pick, or the menu's when the time runs out).
function Duel:ConfirmClass(master)
    local m = self.match
    if not m or m.over or m.phase ~= "CLASS" or m.me.confirmed then return end
    m.me.confirmed = MASTERS[master] and master or m.me.default
    Send(m.opponent, "DK", m.id, m.me.confirmed)
    self:PaintPick()
end

function Duel:PickClass(master)
    local m = self.match
    if not m or m.phase ~= "CLASS" or m.me.confirmed or not MASTERS[master] then return end
    m.me.pick = master
    self:PaintPick()
end

-- The pick's clock: the menu's class taken at D.PICK; both in, the boards come out.
function Duel:TickPick(now)
    local m = self.match
    local left = D.PICK - (now - m.pickAt)
    if not m.me.confirmed and left <= 0 then self:ConfirmClass(m.me.default) end
    -- their word lost on the way: they keep the class their invite or answer named
    if not m.them.confirmed and left <= -D.PICK_GRACE then m.them.confirmed = m.them.default end
    if not (m.me.confirmed and m.them.confirmed) then return end
    for _, side in ipairs({ m.me, m.them }) do
        if side.confirmed ~= side.master then
            side.master = side.confirmed
            NewGame(m, side)
        end
    end
    m.phase, m.t = "INTRO", 0
    self:ResetView()
end

-- Whose shot it is: the shots alternate from the first shooter's, and once one player is done
-- the other shoots on alone. Worked out from the shot counts alone, so both screens agree
-- however late a message comes.
function Duel:WhoseTurn()
    local m = self.match
    local me, them = m.me, m.them
    if me.done and them.done then return nil end
    if me.done then return THEM end
    if them.done then return ME end
    local first, second = self:SideOf(m.first), self:SideOf(m.first == ME and THEM or ME)
    return (first.shots <= second.shots and first or second).who
end

-- Each board steps on in whole physics steps; the other side's shots are played as they come.
function Duel:Tick(dt)
    local m = self.match
    if not m then self.ticker:Hide(); return end
    -- the intro's clock waits for the classes
    if m.phase ~= "CLASS" then m.t = m.t + dt end
    if m.over then return end
    local now = Now()
    -- the other side gone quiet: they have left
    if now - m.heard > D.SILENT_LIMIT then
        self:Finish("left")
        return
    end
    if now - (Duel.lastSent or 0) > D.PING_EVERY then Send(m.opponent, "DP", m.id) end
    if m.phase == "CLASS" then
        self:TickPick(now)
        return
    end
    if m.phase == "INTRO" then
        if m.t < D.INTRO + D.APPEAR + D.COUNT then return end
        m.phase = "PLAY"
    end
    local me, them = m.me, m.them
    -- their shots, in order, as they come
    if not them.busy and them.game.state == "AIM" and not them.done then
        local shot = them.queue[them.shots + 1]
        if shot then
            them.queue[them.shots + 1] = nil
            them.clock = shot.clock
            if not self:Fire(them, shot.angle) then them.shots = them.shots + 1 end
        end
    end
    for _, side in ipairs({ me, them }) do
        if side.busy then
            local g = side.game
            side.acc = side.acc + dt
            local steps = 0
            while side.acc >= Game.STEP and steps < D.MAX_STEPS do
                side.acc = side.acc - Game.STEP
                steps = steps + 1
                g:Update(Game.STEP)
                if g.state == "AIM" or g.state == "OVER" then break end
            end
            if g.state == "AIM" or g.state == "OVER" then
                side.busy, side.acc = false, 0
                self:ShotEnded(side)
            end
        end
    end
    -- out of time on their side, once every shot they took has played here
    if them.timedOut and not them.done and not them.busy and them.shots >= them.timedOut then
        them.done, them.why, them.clock = true, "time", 0
        self:Banner(them, L.AP_DUEL_OUT_OF_TIME, RED)
    end
    local idle = not me.busy and not them.busy
    local turn = self:WhoseTurn()
    if turn and idle then
        local side = self:SideOf(turn)
        local key = turn .. side.shots
        if m.turnKey ~= key then
            m.turnKey = key
            m.turn = turn
            self:BeginTurn()
        end
        -- the clock of whoever is aiming
        if side.game.state == "AIM" and not (side == them and them.queue[them.shots + 1]) then
            side.clock = math.max(0, side.clock - dt)
            if side == me then
                if side.clock <= 0 then
                    side.done, side.why = true, "time"
                    Send(m.opponent, "DT", m.id, side.shots)
                    self:Banner(side, L.AP_DUEL_OUT_OF_TIME, RED)
                elseif side.aim and math.abs(side.aim - (side.sentAim or 99)) > 0.01 and now - (side.aimAt or 0) > D.AIM_EVERY then
                    side.sentAim, side.aimAt = side.aim, now
                    SendAim(m.opponent, m.id, side.aim)
                end
            end
        end
    end
    -- both done: the last score in, then the result
    if me.done and them.done and idle then
        m.endAt = m.endAt or now
        local waiting = them.shots > (them.lastReported or 0) and now - m.endAt < D.RESULT_WAIT
        if not waiting then self:Finish() end
    end
end

-- A shot leaves on `side`'s board.
function Duel:Fire(side, angle)
    if side.game:Shoot(angle) then
        side.shots = side.shots + 1
        side.busy, side.acc = true, 0
        side.aim, side.aimTarget = angle, angle
        return true
    end
end

-- Your click on your own board.
function Duel:TryShoot()
    local m = self.match
    if not m or m.over or m.phase ~= "PLAY" or m.turn ~= ME or self:WhoseTurn() ~= ME then return end
    local me = m.me
    if me.busy or m.them.busy or me.done or me.game.state ~= "AIM" then return end
    local text = ("%." .. D.ANGLE_DP .. "f"):format(Game.ClampAngle(me.aim or 0))
    local n = me.shots + 1
    Send(m.opponent, "DS", m.id, n, text, ("%.2f"):format(me.clock))
    self:Fire(me, tonumber(text))
end

function Duel:ShotEnded(side)
    local m = self.match
    local g = side.game
    if side == m.me then Send(m.opponent, "DR", m.id, side.shots, math.floor(g.score)) end
    if g.state == "OVER" and not side.done then
        side.done, side.why = true, "orbs"
        self:Banner(side, L.AP_DUEL_OUT_OF_ORBS, RED)
    end
    -- the shooter's own count of their score is the one that stands
    if side == m.them and side.reported[side.shots] then g.score = side.reported[side.shots] end
end

function Duel:BeginTurn()
    local m = self.match
    local side = self:SideOf(m.turn)
    if side == m.me then
        self:Banner(side, L.AP_DUEL_YOUR_SHOT, GOLD)
        if not (ns.db and ns.db.mute) and SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON then
            PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        end
    else
        self:Banner(side, L.AP_DUEL_THEIR_SHOT:format(side.name), WHITE)
    end
end

-- The end: `how` nil for both out of orbs or time, "forfeit" (they gave up), "left" (gone quiet),
-- "quit" (you gave up).
function Duel:Finish(how)
    local m = self.match
    if not m or m.over then return end
    m.over, m.how = true, how
    local mine = m.me.game.score
    local theirs = m.them.reported[m.them.shots] or m.them.game.score
    local outcome
    if how == "quit" then outcome = "l"
    elseif how == "forfeit" or how == "left" then outcome = "w"
    elseif mine > theirs then outcome = "w"
    elseif mine < theirs then outcome = "l"
    else outcome = "d" end
    m.outcome, m.final = outcome, { mine, theirs }
    m.record[outcome] = (m.record[outcome] or 0) + 1
    -- each side's best single-duel score against this opponent, and when you last met (Records.lua)
    AP.Records.DuelDone(m.record, m.opponent, mine, theirs)
    if outcome == "w" then ns.Cosmetics.Count("duels") end
    self:PayOut()
    m.endT = m.t
    self:ShowResult()
end

-- The Cogs: the pot to the winner (each stake back on a draw, or when the duel broke off), and
-- a few for playing it out (only when both sides took a few shots, so a quick forfeit pays none).
function Duel:PayOut()
    local m = self.match
    if not WagersOn() then return end
    local stake, outcome = m.stake or 0, m.outcome
    local won
    if m.how == "left" then won = stake
    elseif outcome == "w" then won = stake + ns.Cosmetics.StakeWin(m.opponent, stake)
    elseif outcome == "d" then won = stake
    else won = 0 end
    ns.Cosmetics.Release(m.id, won)
    local played = 0
    if m.how ~= "left" and m.me.shots >= D.COG_SHOTS and m.them.shots >= D.COG_SHOTS then
        played = outcome == "w" and D.COG_WIN or (outcome == "d" and D.COG_DRAW or D.COG_LOSS)
        ns.Cosmetics.Add(played)
    end
    m.cogs = { stake = stake, won = won, played = played }
end

function Duel:Forfeit()
    local m = self.match
    if not m or m.over then return end
    Send(m.opponent, "DQ", m.id)
    self:Finish("quit")
end

-- Back to Peg'gul's menu (a duel still on is forfeited first).
function Duel:ToMenu()
    local m = self.match
    if m and not m.over then return self:Forfeit() end
    local win = ns.Window
    if win.frame and win.activeGame == self then
        win:OpenGame("pegcraft")          -- (leaving puts the duel away: see Duel:Leave)
        local M = AP.Module
        if M and M.overlay then M.overlay:Show("menu") end
    else
        self:Dispose()
    end
end

-- The duel is over and put away: the field goes back to the run's size.
function Duel:Dispose()
    self.match = nil
    if self.ticker then self.ticker:Hide() end
    if self.view then self:ClearView() end
    local M = AP.Module
    if M and M.game and M.MenuBoard then ns.SafeCall("Duel", M.MenuBoard, M) else Game.Resize(1) end
end

-- A duel still on keeps the window (the hub and the other games wait until it is over).
function Duel:Holds() return self.match ~= nil and not self.match.over end

-- Arcade hooks ---------------------------------------------------------------------

function Duel:Enter()
    if not self.match then
        -- nothing to show: Peg'gul's menu instead
        C_Timer.After(0, function() if ns.Window.activeGame == self and not self.match then ns.Window:OpenGame("pegcraft") end end)
        return
    end
    ns.Window:ShowButtons(false, false, false)
end
function Duel:Leave()
    if self.match and self.match.over then self:Dispose() end
end
function Duel:Pause() end               -- a duel never waits
function Duel:RefreshTexts() end

------------------------------------------------------------------------------------
-- The screen
------------------------------------------------------------------------------------

local Gradient = Media.Gradient

local HasAtlas = Media.HasAtlas

local Ring = AP.K.Ring

local function RoundIcon(tex)
    tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    local m = tex:GetParent():CreateMaskTexture()
    m:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    m:SetAllPoints(tex)
    tex:AddMaskTexture(m)
    return tex
end

local function PanelX(who) return who == ME and D.SIDE or D.SIDE + Game.DUEL_W + D.GAP end

-- One board's panel: the marble under a lamp, its pegs, the cannon, the orbs and its effects.
function Duel:BuildPanel(root, who)
    local W, H = Game.DUEL_W, Game.DUEL_H
    local p = { who = who }
    local panel = CreateFrame("Frame", nil, root)
    panel:SetSize(W, H)
    panel:SetPoint("TOPLEFT", root, "TOPLEFT", PanelX(who), -D.PANEL_Y)
    panel:SetClipsChildren(true)
    panel:EnableMouse(true)
    p.frame = panel
    local back = panel:CreateTexture(nil, "BACKGROUND", nil, 0)
    back:SetAllPoints()
    local marble = "Interface\\FrameGeneral\\UI-Background-Marble"
    if not GetFileIDFromPath or GetFileIDFromPath(marble) then
        back:SetTexture(marble, "REPEAT", "REPEAT")
        back:SetHorizTile(true); back:SetVertTile(true)
    else
        back:SetColorTexture(0.04, 0.04, 0.045, 1)
    end
    local lamp = panel:CreateTexture(nil, "BACKGROUND", nil, 1)
    lamp:SetTexture(Media.Tex("glow"))
    lamp:SetBlendMode("ADD")
    lamp:SetVertexColor(0.42, 0.33, 0.22)
    lamp:SetAlpha(0.48)
    lamp:SetPoint("TOPLEFT", panel, "TOPLEFT", W / 2 - W * 0.8, 0)
    lamp:SetPoint("BOTTOMRIGHT", panel, "TOPLEFT", W / 2 + W * 0.8, -H * 1.05)
    local lift = panel:CreateTexture(nil, "BACKGROUND", nil, 1)
    lift:SetAllPoints()
    lift:SetColorTexture(0.05, 0.045, 0.04, 1)
    lift:SetBlendMode("ADD")
    for k, e in ipairs({ { "TOP", "VERTICAL", 0, 1 }, { "BOTTOM", "VERTICAL", 1, 0 }, { "LEFT", "HORIZONTAL", 1, 0 }, { "RIGHT", "HORIZONTAL", 0, 1 } }) do
        local v = panel:CreateTexture(nil, "BACKGROUND", nil, 2)
        Gradient(v, e[2], { 0, 0, 0, 0.5 * e[3] }, { 0, 0, 0, 0.5 * e[4] })
        v:SetPoint(e[1])
        if k <= 2 then v:SetPoint("LEFT"); v:SetPoint("RIGHT"); v:SetHeight(46)
        else v:SetPoint("TOP"); v:SetPoint("BOTTOM"); v:SetWidth(36) end
    end

    local function Layer(level)
        local f = CreateFrame("Frame", nil, panel)
        f:SetAllPoints()
        f:SetFrameLevel(panel:GetFrameLevel() + level)
        return f
    end
    p.pegLayer, p.guideLayer, p.cannonLayer = Layer(1), Layer(2), Layer(3)
    p.ballLayer, p.fxLayer, p.topLayer = Layer(5), Layer(6), Layer(8)

    -- the pegs
    local pegLayer = p.pegLayer
    p.pegPool = Media.Pool(function()
        local v = {}
        v.blob = pegLayer:CreateTexture(nil, "ARTWORK", nil, -2)
        v.blob:SetTexture(Media.Tex("glow")); v.blob:SetVertexColor(0, 0, 0); v.blob:SetAlpha(0.75)
        v.shade = pegLayer:CreateTexture(nil, "ARTWORK", nil, -1)
        v.shade:SetVertexColor(0, 0, 0); v.shade:SetAlpha(0.38)
        v.glow = pegLayer:CreateTexture(nil, "ARTWORK", nil, 0)
        v.glow:SetTexture(Media.Tex("glow")); v.glow:SetBlendMode("ADD")
        v.tex = pegLayer:CreateTexture(nil, "ARTWORK", nil, 1)
        v.gem = RoundIcon(pegLayer:CreateTexture(nil, "ARTWORK", nil, 1))
        v.gem:SetSize(16, 16)
        v.gem:SetDesaturated(true)
        v.socket = pegLayer:CreateTexture(nil, "ARTWORK", nil, 2)
        v.shine = pegLayer:CreateTexture(nil, "ARTWORK", nil, 2)
        v.shine:SetAlpha(0.85)
        v.rim = pegLayer:CreateTexture(nil, "ARTWORK", nil, 3)
        v.rim:SetBlendMode("ADD")
        v.cbKind, v.cbEnch = AP.K.MakeMark(pegLayer, 13, "THICKOUTLINE"), AP.K.MakeMark(pegLayer, 10, "OUTLINE")
        v.all = { v.blob, v.shade, v.glow, v.tex, v.gem, v.socket, v.shine, v.rim, v.cbKind, v.cbEnch }
        for _, t in ipairs(v.all) do t:Hide() end
        return v
    end, function(v)
        for _, t in ipairs(v.all) do t:Hide(); t:SetAlpha(1) end
        v.blob:SetAlpha(0.75); v.shade:SetAlpha(0.38); v.shine:SetAlpha(0.85)
        v.popT, v.peg, v.cbA, v.cbE = nil, nil, nil, nil
    end)
    p.shown = {}

    -- the aim guide (your board only)
    p.guide = {}
    if who == ME then
        for i = 1, D.GUIDE_DOTS do
            local d = p.guideLayer:CreateTexture(nil, "OVERLAY")
            d:SetTexture(Media.Tex("dot"))
            d:SetBlendMode("ADD")
            d:SetVertexColor(0.75, 0.85, 1)
            d:SetSize(5, 5)
            d:Hide()
            p.guide[i] = d
        end
    end

    -- the cannon: the bronze ring on its cog, the quest arrow riding round it
    local cl = p.cannonLayer
    p.gear = AP.K.Cog(cl, "gear", D.GEAR, -2)
    p.disc = cl:CreateTexture(nil, "ARTWORK", nil, 2)
    p.disc:SetTexture(Media.Tex("dot"))
    p.disc:SetVertexColor(0.02, 0.015, 0.03, 1)
    p.disc:SetSize(D.CANNON * 0.86, D.CANNON * 0.86)
    p.mount = cl:CreateTexture(nil, "ARTWORK", nil, 3)
    Ring(p.mount)
    p.mount:SetSize(D.CANNON, D.CANNON)
    p.loaded = cl:CreateTexture(nil, "ARTWORK", nil, 4)
    p.loaded:SetTexture(Tex("ball"))
    p.loaded:SetSize(16, 16)
    p.pointer = cl:CreateTexture(nil, "ARTWORK", nil, 5)
    if HasAtlas("UI-HUD-Minimap-Arrow-QuestTracking") then
        p.pointer:SetAtlas("UI-HUD-Minimap-Arrow-QuestTracking")
    else
        p.pointer:SetTexture("Interface\\Minimap\\MinimapArrow")
    end
    p.pointer:SetSize(D.POINTER, D.POINTER)
    local cx, cy = Game.DUEL_W / 2, Game.LAUNCH_Y
    for _, t in ipairs({ p.disc, p.mount, p.loaded }) do Place(t, cx, cy) end
    AP.K.PlaceCog(p.gear, cx, cy)

    -- the orbs
    p.ballPool = Media.Pool(function()
        local b = {}
        b.glow = p.ballLayer:CreateTexture(nil, "ARTWORK", nil, 2)
        b.glow:SetTexture(Media.Tex("glow")); b.glow:SetBlendMode("ADD"); b.glow:SetSize(30, 30)
        b.icon = p.ballLayer:CreateTexture(nil, "ARTWORK", nil, 3)
        b.icon:SetTexture(Tex("ball"))
        b.icon:SetSize(Game.BALL_R * 2 + 2, Game.BALL_R * 2 + 2)
        b.rim = p.ballLayer:CreateTexture(nil, "ARTWORK", nil, 4)
        b.rim:SetTexture(Media.Tex("ring")); b.rim:SetVertexColor(0.85, 0.62, 0.3)
        b.rim:SetSize(Game.BALL_R * 2 + 5, Game.BALL_R * 2 + 5)
        b.glow:Hide(); b.icon:Hide(); b.rim:Hide()
        return b
    end, function(b) b.glow:Hide(); b.icon:Hide(); b.rim:Hide() end)
    p.balls = {}

    -- effects: glows and motes, and floating text
    p.fxPool = Media.Pool(function()
        local t = p.fxLayer:CreateTexture(nil, "OVERLAY")
        t:SetBlendMode("ADD")
        return t
    end, function(t) t:Hide(); t:SetRotation(0) end)
    p.textPool = Media.Pool(function()
        local fs = p.fxLayer:CreateFontString(nil, "OVERLAY")
        fs:SetFontObject(Media.Font(14, "white"))
        return fs
    end, function(fs) fs:Hide() end)
    p.effects = {}

    -- over the play: the turn's dim, the frame and the active board's glow
    p.dim = p.topLayer:CreateTexture(nil, "BACKGROUND")
    p.dim:SetAllPoints()
    p.dim:SetColorTexture(0, 0, 0, 1)
    p.dim:SetAlpha(0)
    p.glowEdges = {}
    for _, e in ipairs({ { "TOP", "VERTICAL" }, { "BOTTOM", "VERTICAL" }, { "LEFT", "HORIZONTAL" }, { "RIGHT", "HORIZONTAL" } }) do
        local t = p.topLayer:CreateTexture(nil, "ARTWORK")
        t:SetBlendMode("ADD")
        local hot, clear = { 1, 0.75, 0.3, 0.45 }, { 1, 0.75, 0.3, 0 }
        local first = (e[1] == "TOP" or e[1] == "LEFT")
        if e[2] == "VERTICAL" then Gradient(t, "VERTICAL", first and clear or hot, first and hot or clear)
        else Gradient(t, "HORIZONTAL", first and hot or clear, first and clear or hot) end
        t:SetPoint(e[1])
        if e[2] == "VERTICAL" then t:SetPoint("LEFT"); t:SetPoint("RIGHT"); t:SetHeight(18)
        else t:SetPoint("TOP"); t:SetPoint("BOTTOM"); t:SetWidth(18) end
        t:SetAlpha(0)
        p.glowEdges[#p.glowEdges + 1] = t
    end
    ns.Table.InsideFrame(p.topLayer, -3, 3, 3, -3)
    p.banner = p.topLayer:CreateFontString(nil, "OVERLAY")
    p.banner:SetFontObject(Media.Font(20, "gold"))
    p.banner:SetPoint("CENTER", panel, "TOPLEFT", W / 2, -H * 0.3)
    p.banner:SetWidth(W - 24)
    p.banner:SetWordWrap(true)
    p.banner:SetAlpha(0)
    p.sub = p.topLayer:CreateFontString(nil, "OVERLAY")
    p.sub:SetFontObject(Media.Font(13, "white"))
    p.sub:SetPoint("TOP", p.banner, "BOTTOM", 0, -4)
    p.sub:SetAlpha(0)
    -- the countdown beside the cannon, shown while this board is aiming
    p.countdown = p.topLayer:CreateFontString(nil, "OVERLAY")
    p.countdown:SetFontObject(Media.Font(18, "white"))
    p.countdown:SetJustifyH("LEFT")
    p.countdown:SetPoint("LEFT", panel, "TOPLEFT", Game.DUEL_W / 2 + D.GEAR / 2 + 8, -Game.LAUNCH_Y)
    p.countdown:Hide()
    p.boardName = p.topLayer:CreateFontString(nil, "OVERLAY")
    p.boardName:SetFontObject(Media.Font(11, "gray"))
    p.boardName:SetPoint("BOTTOM", panel, "BOTTOM", 0, 6)

    if who == ME then
        local owner = self
        panel:SetScript("OnMouseDown", function(_, button)
            if button == "LeftButton" then ns.SafeCall("Duel", owner.TryShoot, owner) end
        end)
    end
    return p
end

-- The strip over the boards: each side's orbs in a medallion, their clock, and the race bar
-- between, split where the scores stand.
function Duel:BuildTop(root)
    local t = {}
    local w = Duel.wide
    for _, who in ipairs({ ME, THEM }) do
        local x = who == ME and 26 or w - 26
        local s = {}
        s.ring = root:CreateTexture(nil, "ARTWORK", nil, 2)
        Ring(s.ring)
        s.ring:SetSize(34, 34)
        s.ring:SetPoint("CENTER", root, "TOPLEFT", x, -23)
        s.disc = root:CreateTexture(nil, "ARTWORK", nil, 1)
        s.disc:SetTexture(Media.Tex("dot"))
        s.disc:SetVertexColor(0.02, 0.015, 0.03, 1)
        s.disc:SetSize(30, 30)
        s.disc:SetPoint("CENTER", s.ring)
        s.orbs = root:CreateFontString(nil, "OVERLAY")
        s.orbs:SetFontObject(Media.Font(15, "white"))
        s.orbs:SetPoint("CENTER", s.ring, "CENTER", 0, 0)
        s.clock = root:CreateFontString(nil, "OVERLAY")
        s.clock:SetFontObject(Media.Font(16, "white"))
        s.clock:SetPoint(who == ME and "LEFT" or "RIGHT", s.ring, who == ME and "RIGHT" or "LEFT", who == ME and 8 or -8, 6)
        s.clockLabel = root:CreateFontString(nil, "OVERLAY")
        s.clockLabel:SetFontObject(Media.Font(9, "gray"))
        s.clockLabel:SetPoint(who == ME and "TOPLEFT" or "TOPRIGHT", s.clock, who == ME and "BOTTOMLEFT" or "BOTTOMRIGHT", 0, -1)
        s.score = root:CreateFontString(nil, "OVERLAY")
        s.score:SetFontObject(Media.Font(12, "gold"))
        s.hover = Widgets.NumberHover(root, s.score)
        t[who] = s
    end
    -- the bar: a slot, your colour from the left, theirs from the right, a spark where they meet
    local bx, bw, by, bh = 110, w - 220, 12, 12
    t.bx, t.bw = bx, bw
    local slot = root:CreateTexture(nil, "ARTWORK", nil, 0)
    slot:SetColorTexture(0, 0, 0, 0.75)
    slot:SetPoint("TOPLEFT", root, "TOPLEFT", bx - 2, -(by - 2))
    slot:SetSize(bw + 4, bh + 4)
    local fill = "Interface\\TargetingFrame\\UI-StatusBar"
    t.left = root:CreateTexture(nil, "ARTWORK", nil, 1)
    t.left:SetTexture(fill)
    t.left:SetVertexColor(ME_COLOR[1], ME_COLOR[2], ME_COLOR[3])
    t.left:SetPoint("TOPLEFT", root, "TOPLEFT", bx, -by)
    t.left:SetHeight(bh)
    t.right = root:CreateTexture(nil, "ARTWORK", nil, 1)
    t.right:SetTexture(fill)
    t.right:SetVertexColor(THEM_COLOR[1], THEM_COLOR[2], THEM_COLOR[3])
    t.right:SetPoint("TOPRIGHT", root, "TOPLEFT", bx + bw, -by)
    t.right:SetHeight(bh)
    t.shine = root:CreateTexture(nil, "ARTWORK", nil, 2)
    Gradient(t.shine, "VERTICAL", { 1, 1, 1, 0 }, { 1, 1, 1, 0.22 })
    t.shine:SetPoint("TOPLEFT", root, "TOPLEFT", bx, -by)
    t.shine:SetSize(bw, bh / 2)
    t.mid = root:CreateTexture(nil, "ARTWORK", nil, 3)
    t.mid:SetColorTexture(1, 0.9, 0.6, 0.5)
    t.mid:SetSize(1, bh + 6)
    t.mid:SetPoint("TOP", root, "TOPLEFT", bx + bw / 2, -(by - 3))
    t.spark = root:CreateTexture(nil, "ARTWORK", nil, 4)
    t.spark:SetTexture(Media.Tex("glow"))
    t.spark:SetBlendMode("ADD")
    t.spark:SetVertexColor(1, 0.85, 0.55)
    t.spark:SetSize(26, 34)
    t.sparkLine = root:CreateTexture(nil, "ARTWORK", nil, 5)
    t.sparkLine:SetColorTexture(1, 0.95, 0.8, 0.95)
    t.sparkLine:SetSize(2, bh)
    t.by, t.bh = by, bh
    -- the pot (a wagered duel only), under the middle of the bar: a turning cog and both
    -- stakes in gold, on a glow in the colour of whoever is ahead
    local pot = { y = -(by + bh + 12) }
    pot.glow = root:CreateTexture(nil, "ARTWORK", nil, 1)
    pot.glow:SetTexture(Media.Tex("glow"))
    pot.glow:SetBlendMode("ADD")
    pot.glow:SetSize(150, 30)
    pot.glow:SetPoint("CENTER", root, "TOPLEFT", w / 2, pot.y)
    pot.text = root:CreateFontString(nil, "OVERLAY")
    pot.text:SetFontObject(Media.Font(14, "gold"))
    pot.text:SetPoint("CENTER", root, "TOPLEFT", w / 2 + 12, pot.y)
    pot.gear = root:CreateTexture(nil, "ARTWORK", nil, 3)
    pot.gear:SetTexture(Tex("gear"))
    pot.gear:SetSize(18, 18)
    pot.gear:SetPoint("RIGHT", pot.text, "LEFT", -4, 0)
    pot.label = root:CreateFontString(nil, "OVERLAY")
    pot.label:SetFontObject(Media.Font(9, "gray"))
    pot.label:SetPoint("RIGHT", pot.gear, "LEFT", -4, 0)
    pot.label:SetText(L.AP_DUEL_POT)
    pot.color = { GOLD[1], GOLD[2], GOLD[3] }
    t.pot = pot
    t[ME].score:SetPoint("TOPLEFT", root, "TOPLEFT", bx, -(by + bh + 5))
    t[THEM].score:SetPoint("TOPRIGHT", root, "TOPLEFT", bx + bw, -(by + bh + 5))
    t.share = 0.5
    return t
end

-- The strip under the boards: the names (fading in with the boards), each with its master and
-- any statistic worn as a title under it, and between them the lifetime record against this
-- player, the winner's count in gold and the loser's in red.
function Duel:BuildFoot(root)
    local f = {}
    local y = -(D.FOOT_Y + D.FOOT_H / 2)
    for _, who in ipairs({ ME, THEM }) do
        local name = root:CreateFontString(nil, "OVERLAY")
        name:SetFontObject(Media.Font(17, "gold"))
        name:SetPoint("CENTER", root, "TOPLEFT", PanelX(who) + Game.DUEL_W / 2, y + 4)
        local master = root:CreateFontString(nil, "OVERLAY")
        master:SetFontObject(Media.Font(10, "gray"))
        master:SetPoint("TOP", name, "BOTTOM", 0, -1)
        local title = root:CreateFontString(nil, "OVERLAY")
        title:SetFontObject(Media.Font(10, "white"))
        title:SetPoint("TOP", master, "BOTTOM", 0, -1)
        local turn = root:CreateTexture(nil, "ARTWORK")
        turn:SetTexture(Media.Tex("glow"))
        turn:SetBlendMode("ADD")
        turn:SetVertexColor(1, 0.75, 0.3)
        turn:SetSize(200, 40)
        turn:SetPoint("CENTER", name, "CENTER")
        turn:SetAlpha(0)
        f[who] = { name = name, master = master, title = title, turn = turn, x = PanelX(who) + Game.DUEL_W / 2, y = y }
    end
    local cx = Duel.wide / 2
    f.caption = root:CreateFontString(nil, "OVERLAY")
    f.caption:SetFontObject(Media.Font(9, "gray"))
    f.caption:SetPoint("CENTER", root, "TOPLEFT", cx, y + 13)
    f.mine = root:CreateFontString(nil, "OVERLAY")
    f.mine:SetFontObject(Media.Font(20, "white"))
    f.mine:SetPoint("RIGHT", root, "TOPLEFT", cx - 8, y - 4)
    f.dash = root:CreateFontString(nil, "OVERLAY")
    f.dash:SetFontObject(Media.Font(16, "gray"))
    f.dash:SetPoint("CENTER", root, "TOPLEFT", cx, y - 4)
    f.dash:SetText("-")
    f.theirs = root:CreateFontString(nil, "OVERLAY")
    f.theirs:SetFontObject(Media.Font(20, "white"))
    f.theirs:SetPoint("LEFT", root, "TOPLEFT", cx + 8, y - 4)
    f.forfeit = Widgets.Button(root, 70, 18, "AP_DUEL_FORFEIT", function() ns.Popup("PEGCRAFT_DUEL_FORFEIT") end, 10)
    f.forfeit:SetPoint("BOTTOMRIGHT", root, "TOPLEFT", Duel.wide - 4, -(D.FOOT_Y + D.FOOT_H - 2))
    return f
end

StaticPopupDialogs["PEGCRAFT_DUEL_FORFEIT"] = {
    text = "Forfeit the duel? It counts as a loss.",
    button1 = YES,
    button2 = NO,
    OnAccept = function() Duel:Forfeit() end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

-- The end: a winner declared over the middle, rays turning behind, sparks, and the buttons.
function Duel:BuildResult(root)
    local r = {}
    local f = CreateFrame("Frame", nil, root)
    f:SetAllPoints()
    f:SetFrameLevel(root:GetFrameLevel() + 60)
    f:EnableMouse(true)
    f:Hide()
    r.frame = f
    r.dim = f:CreateTexture(nil, "BACKGROUND")
    r.dim:SetAllPoints()
    r.dim:SetColorTexture(0.01, 0.01, 0.03, 0.7)
    local cx, cy = Duel.wide / 2, D.PANEL_Y + Game.DUEL_H * 0.42
    r.rays = f:CreateTexture(nil, "BACKGROUND", nil, 2)
    r.rays:SetTexture(GetFileIDFromPath and GetFileIDFromPath("Interface\\Cooldown\\starburst") and "Interface\\Cooldown\\starburst" or "Interface\\Cooldown\\star4")
    r.rays:SetBlendMode("ADD")
    r.rays:SetSize(420, 420)
    r.rays:SetPoint("CENTER", f, "TOPLEFT", cx, -cy)
    r.glow = f:CreateTexture(nil, "BACKGROUND", nil, 3)
    r.glow:SetTexture(Media.Tex("glow"))
    r.glow:SetBlendMode("ADD")
    r.glow:SetSize(520, 240)
    r.glow:SetPoint("CENTER", r.rays)
    r.plate = f:CreateTexture(nil, "ARTWORK", nil, 0)
    Gradient(r.plate, "HORIZONTAL", { 0, 0, 0, 0 }, { 0, 0, 0, 0.85 })
    r.plate:SetPoint("RIGHT", f, "TOPLEFT", cx, -cy)
    r.plate:SetSize(300, 150)
    r.plate2 = f:CreateTexture(nil, "ARTWORK", nil, 0)
    Gradient(r.plate2, "HORIZONTAL", { 0, 0, 0, 0.85 }, { 0, 0, 0, 0 })
    r.plate2:SetPoint("LEFT", f, "TOPLEFT", cx, -cy)
    r.plate2:SetSize(300, 150)
    r.title = f:CreateFontString(nil, "OVERLAY")
    r.title:SetFontObject(Media.Font(40, "gold"))
    r.title:SetPoint("CENTER", f, "TOPLEFT", cx, -(cy - 34))
    r.line = f:CreateFontString(nil, "OVERLAY")
    r.line:SetFontObject(Media.Font(16, "white"))
    r.line:SetPoint("TOP", r.title, "BOTTOM", 0, -8)
    r.scores = f:CreateFontString(nil, "OVERLAY")
    r.scores:SetFontObject(Media.Font(14, "blue"))
    r.scores:SetPoint("TOP", r.line, "BOTTOM", 0, -6)
    r.scoresHover = Widgets.NumberHover(f, r.scores)
    r.cogs = f:CreateFontString(nil, "OVERLAY")
    r.cogs:SetFontObject(Media.Font(13, "gold"))
    r.cogs:SetPoint("TOP", r.scores, "BOTTOM", 0, -5)
    r.share = Widgets.Button(f, 120, 24, "AP_DUEL_SHARE", function() Duel:ToggleShare() end)
    r.share:SetPoint("TOPRIGHT", f, "TOPLEFT", cx - 6, -(cy + 62))
    r.menu = Widgets.Button(f, 120, 24, "MENU", function() Duel:ToMenu() end)
    r.menu:SetPoint("TOPLEFT", f, "TOPLEFT", cx + 6, -(cy + 62))
    -- where to share it: party, raid, a whisper to your opponent, or /say
    local pick = CreateFrame("Frame", nil, f)
    pick:SetSize(124, 4 * 22 + 8)
    pick:SetPoint("TOP", r.share, "BOTTOM", 0, -4)
    pick:SetFrameLevel(f:GetFrameLevel() + 5)
    local bg = pick:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.03, 0.025, 0.02, 0.95)
    Widgets.Rim(pick, bg)
    pick:Hide()
    r.pick, r.channels = pick, {}
    for i, ch in ipairs({ { "PARTY", "AP_DUEL_TO_PARTY" }, { "RAID", "AP_DUEL_TO_RAID" }, { "WHISPER", "AP_DUEL_TO_WHISPER" }, { "SAY", "AP_DUEL_TO_SAY" } }) do
        local b = Widgets.Button(pick, 116, 20, ch[2], function() Duel:Share(ch[1]) end, 11)
        b:SetPoint("TOP", pick, "TOP", 0, -4 - (i - 1) * 22)
        r.channels[ch[1]] = b
    end
    r.sparks = {}
    for i = 1, 24 do
        local s = f:CreateTexture(nil, "ARTWORK", nil, 1)
        s:SetTexture(Media.Tex(i % 3 == 0 and "spark" or "glow"))
        s:SetBlendMode("ADD")
        s:Hide()
        r.sparks[i] = s
    end
    return r
end

-- The countdown before the first shot, over the middle of the boards, and who goes first under it.
function Duel:BuildCount(root)
    local f = CreateFrame("Frame", nil, root)
    f:SetAllPoints()
    f:SetFrameLevel(root:GetFrameLevel() + 40)
    local c = { frame = f }
    c.number = f:CreateFontString(nil, "OVERLAY")
    c.number:SetFontObject(Media.Font(64, "gold", "THICKOUTLINE"))
    c.number:SetPoint("CENTER", root, "TOPLEFT", Duel.wide / 2, -(D.PANEL_Y + Game.DUEL_H * 0.4))
    c.order = f:CreateFontString(nil, "OVERLAY")
    c.order:SetFontObject(Media.Font(18, "white"))
    c.order:SetPoint("TOP", c.number, "BOTTOM", 0, -6)
    c.wager = f:CreateFontString(nil, "OVERLAY")
    c.wager:SetFontObject(Media.Font(14, "gold"))
    c.wager:SetPoint("TOP", c.order, "BOTTOM", 0, -4)
    f:Hide()
    return c
end

-- Before the boards come out, over where they will be: a class to pick from a row of tiles
-- (self.CHOICES if the game names its own, else every class), Confirm, the seconds left and the
-- other player's word. The foot (and Forfeit) stay clear.
function Duel:BuildPick(root)
    local f = CreateFrame("Frame", nil, root)
    f:SetPoint("TOPLEFT", root, "TOPLEFT", 0, -D.PANEL_Y)
    f:SetSize(Duel.wide, Game.DUEL_H)
    f:SetFrameLevel(root:GetFrameLevel() + 50)
    f:EnableMouse(true)
    f:Hide()
    local k = { frame = f, tiles = {} }
    local owner = self
    local dim = f:CreateTexture(nil, "BACKGROUND")
    dim:SetAllPoints()
    dim:SetColorTexture(0.01, 0.01, 0.03, 0.55)
    local cx = Duel.wide / 2
    k.title = f:CreateFontString(nil, "OVERLAY")
    k.title:SetFontObject(Media.Font(26, "gold"))
    k.title:SetPoint("CENTER", f, "TOPLEFT", cx, -70)
    k.title:SetText(L.AP_CHOOSE_MASTER)
    k.timer = f:CreateFontString(nil, "OVERLAY")
    k.timer:SetFontObject(Media.Font(44, "white", "THICKOUTLINE"))
    k.timer:SetPoint("CENTER", f, "TOPLEFT", cx, -124)
    local MASTER_INFO, SetClassIcon = AP.K.MASTERS, AP.K.SetClassIcon
    local size, step, y = 48, 104, -190
    local choices = self.CHOICES or Game.MASTERS
    for i, key in ipairs(choices) do
        local info = MASTER_INFO[key]
        local tile = Widgets.IconTile(f, size, "", info.name, function() owner:PickClass(key) end, info.power)
        SetClassIcon(tile.icon, info, 0.04)
        tile:SetPoint("TOP", f, "TOP", (i - (#choices + 1) / 2) * step, y)
        tile:SetScript("OnDoubleClick", function() owner:PickClass(key); owner:ConfirmClass(key) end)
        local glow = f:CreateTexture(nil, "ARTWORK")
        glow:SetTexture(Media.Tex("glow"))
        glow:SetBlendMode("ADD")
        glow:SetVertexColor(GOLD[1], GOLD[2], GOLD[3])
        glow:SetSize(size * 2, size * 2)
        glow:SetPoint("CENTER", tile, "CENTER")
        tile.glow = glow
        k.tiles[key] = tile
    end
    k.confirm = Widgets.Button(f, 160, 26, "AP_CONFIRM", function()
        local m = owner.match
        if m then owner:ConfirmClass(m.me.pick) end
    end)
    k.confirm:SetPoint("TOP", f, "TOP", 0, y - size - 46)
    k.status = f:CreateFontString(nil, "OVERLAY")
    k.status:SetFontObject(Media.Font(13, "white"))
    k.status:SetPoint("TOP", k.confirm, "BOTTOM", 0, -14)
    k.hint = f:CreateFontString(nil, "OVERLAY")
    k.hint:SetFontObject(Media.Font(10, "gray"))
    k.hint:SetPoint("TOP", k.status, "BOTTOM", 0, -6)
    k.hint:SetText(L.AP_DUEL_PICK_HINT)
    return k
end

-- The tiles, the button and the line under them, as the picks stand.
function Duel:PaintPick()
    local k, m = self.picker, self.match
    if not (k and m and self.view) then return end
    local me = m.me
    local chosen = me.confirmed or me.pick
    for key, tile in pairs(k.tiles) do
        local on = key == chosen
        tile.glow:SetShown(on)
        tile.icon:SetDesaturated(not on)
        tile:SetEnabled(not me.confirmed)
        tile:SetAlpha((me.confirmed and not on) and 0.4 or 1)
    end
    k.confirm:SetEnabled(not me.confirmed)
    local line
    if m.them.confirmed and me.confirmed then line = ""
    elseif m.them.confirmed then line = L.AP_DUEL_PICK_READY:format(m.them.name)
    elseif me.confirmed then line = L.AP_DUEL_PICK_WAITING:format(m.them.name)
    else line = L.AP_DUEL_PICK_CHOOSING:format(m.them.name) end
    k.status:SetText(line)
    k.hint:SetShown(not me.confirmed)
end

-- The seconds left, red with a knock each for the last three.
function Duel:RenderPick()
    local m, k = self.match, self.picker
    local on = m.phase == "CLASS" and not m.over
    k.frame:SetShown(on)
    if not on then k.shown = nil; return end
    local n = math.max(0, math.ceil(D.PICK - (Now() - m.pickAt)))
    if k.shown ~= n then
        k.shown = n
        k.timer:SetText(n > 0 and not m.me.confirmed and n or "")
        if n <= 3 then k.timer:SetTextColor(1, 0.25, 0.2) else k.timer:SetTextColor(1, 1, 1) end
        if n > 0 and n <= 3 and not m.me.confirmed and not (ns.db and ns.db.mute) then
            Media.Play("pegs/sounds/fid_knock" .. (n % 3 + 1))
        end
    end
end

function Duel:Build(container)
    local root = CreateFrame("Frame", nil, container)
    root:SetAllPoints()
    self.root = root
    -- the table's wood under everything: a band across the top, one along the foot, and the
    -- rails down the sides and between the boards
    local Table = ns.Table
    local w, total = Duel.wide, D.FOOT_Y + D.FOOT_H
    local function Wood(x, y, ww, hh, side)
        local t = root:CreateTexture(nil, "BACKGROUND", nil, -2)
        t:SetPoint("TOPLEFT", root, "TOPLEFT", x, -y)
        t:SetSize(ww, hh)
        local lift
        if Table and Table.Desk then _, lift = Table.Desk(t, ww, hh, side and nil or 0.4, side) else t:SetColorTexture(0.16, 0.11, 0.07, 1) end
        return t, lift
    end
    Wood(0, 0, w, D.PANEL_Y)
    Wood(0, D.PANEL_Y + Game.DUEL_H, w, total - D.PANEL_Y - Game.DUEL_H)
    Wood(0, D.PANEL_Y, D.SIDE, Game.DUEL_H, "LEFT")
    Wood(D.SIDE + Game.DUEL_W, D.PANEL_Y, D.GAP, Game.DUEL_H, "LEFT")
    Wood(w - D.SIDE, D.PANEL_Y, D.SIDE, Game.DUEL_H, "RIGHT")
    -- each board sits sunk in the wood: a shadow round it
    for _, who in ipairs({ ME, THEM }) do
        local x = PanelX(who)
        local pit = root:CreateTexture(nil, "BACKGROUND", nil, -1)
        pit:SetColorTexture(0, 0, 0, 0.6)
        pit:SetPoint("TOPLEFT", root, "TOPLEFT", x - 3, -(D.PANEL_Y - 3))
        pit:SetSize(Game.DUEL_W + 6, Game.DUEL_H + 6)
    end
    self.panels = { [ME] = self:BuildPanel(root, ME), [THEM] = self:BuildPanel(root, THEM) }
    self.top = self:BuildTop(root)
    self.foot = self:BuildFoot(root)
    self.result = self:BuildResult(root)
    self.count = self:BuildCount(root)
    self.picker = self:BuildPick(root)
    ns.Window.PassRightClicks(root)
end

-- A fresh match on screen: names, masters, the record, and the intro's starting places.
function Duel:ResetView()
    local m = self.match
    if not (m and self.root) then return end
    self.view = true
    self.result.frame:Hide()
    self.result.pick:Hide()
    self.count.shown = nil
    self.count.order:SetText(m.first == ME and L.AP_DUEL_YOU_FIRST or L.AP_DUEL_YOU_SECOND)
    local stake = m.stake or 0
    self.count.wager:SetText(stake > 0 and L.AP_DUEL_POT_EACH:format(ns.FormatNumber(stake)) or "")
    local pot = self.top.pot
    pot.text:SetText(ns.FormatNumber(stake * 2))
    pot.lead, pot.bump = nil, 0
    for _, o in ipairs({ pot.glow, pot.gear, pot.text, pot.label }) do o:SetShown(stake > 0) end
    for who, p in pairs(self.panels) do
        local side = self:SideOf(who)
        self:ReleaseAll(p)
        p.version = nil
        p.appearFrom = D.INTRO
        local c = ORB_COLOR[side.master] or ORB_COLOR.pyromancer
        p.loaded:SetVertexColor(c[1], c[2], c[3])
        p.orbColor = c
        self:ShowPegs(p, side)
        local f = self.foot[who]
        f.name:SetText(side.tier and ns.Cosmetics.Colored(side.name, side.tier) or side.name)
        local key = "AP_" .. side.master:upper()
        f.master:SetText(L[key] ~= key and L[key] or "")
        f.title:SetText(side.title or "")
        -- with a title under either name, both names sit a little higher to make room
        f.name:ClearAllPoints()
        f.name:SetPoint("CENTER", self.root, "TOPLEFT", f.x, f.y + ((m.me.title or m.them.title) and 11 or 4))
    end
    self.foot.caption:SetText(L.AP_DUEL_RECORD)
    self:PaintRecord()
    self.foot.forfeit:Show()
    self.top.share = 0.5
    self.picker.shown = nil
    self:PaintPick()
    self:Render(0)
end

function Duel:ClearView()
    self.view = nil
    if not self.panels then return end
    for _, p in pairs(self.panels) do self:ReleaseAll(p) end
    self.result.frame:Hide()
    self.count.frame:Hide()
    self.picker.frame:Hide()
end

function Duel:PaintRecord()
    local r, f = self.match.record, self.foot
    local w, l = r.w or 0, r.l or 0
    f.mine:SetText(w)
    f.theirs:SetText(l)
    local a, b = WHITE, WHITE
    if w > l then a, b = GOLD, RED elseif l > w then a, b = RED, GOLD end
    f.mine:SetTextColor(a[1], a[2], a[3])
    f.theirs:SetTextColor(b[1], b[2], b[3])
end

-- Pegs ------------------------------------------------------------------------------

function Duel:ReleaseAll(p)
    for _, v in ipairs(p.shown) do p.pegPool.Release(v) end
    p.shown = {}
    for _, b in pairs(p.balls) do p.ballPool.Release(b) end
    p.balls = {}
    for _, e in ipairs(p.effects) do
        if e.tex then p.fxPool.Release(e.tex) end
        if e.fs then p.textPool.Release(e.fs) end
    end
    p.effects = {}
    for _, d in ipairs(p.guide) do d:Hide(); d.on = false end
end

local BrickTex = AP.Module.BrickTex
local Face = AP.K.PegFace

-- The board's pegs, laid out afresh (a new board): each comes in from above, top rows first.
function Duel:ShowPegs(p, side)
    for _, v in ipairs(p.shown) do p.pegPool.Release(v) end
    p.shown = {}
    local g = side.game
    for _, peg in ipairs(g.pegs) do
        if not peg.gone then
            local v = p.pegPool.Acquire()
            v.peg = peg
            local brick = peg.angle ~= nil
            local len = brick and (peg.len or Game.BRICK_LEN)
            local size = brick and (len + 2) or (Game.PEG_R * 2 + 3)
            local setting = brick and BrickTex("brick_socket", len) or Tex("socket")
            v.brick, v.size, v.kind = brick, size, nil
            v.halo = brick and len + 16 or 36
            v.tex:SetTexture(BrickTex("brick", len))
            v.socket:SetTexture(setting)
            v.rim:SetTexture(setting)
            v.shade:SetTexture(setting)
            local rot = brick and Face(peg) or 0
            for _, t in ipairs({ v.tex, v.socket, v.rim }) do t:SetSize(size, size); t:SetRotation(rot) end
            v.shade:SetSize(size * 1.02, size * 1.02)
            v.shade:SetRotation(rot)
            v.blob:SetSize(size * 1.9, size * 1.9)
            v.glow:SetSize(v.halo, v.halo)
            if brick then
                v.shine:SetTexture(BrickTex("brick_shine", len))
                v.shine:SetSize(size, size)
                local r = (-((peg.angle + math.pi / 2) % math.pi - math.pi / 2)) % math.pi
                if r > math.pi / 2 then r = r - math.pi end
                v.shine:SetRotation(r)
            end
            -- when it comes in: down the board, over APPEAR seconds
            v.delay = Clamp((peg.y - Game.CEILING) / (Game.DUEL_H - Game.CEILING), 0, 1) * D.APPEAR * 0.7
            self:PaintPeg(v)
            v.coming = true
            for _, t in ipairs(v.all) do t:SetAlpha(0) end
            p.shown[#p.shown + 1] = v
        end
    end
    p.version = g.pegsVersion
    p.boardKey = g.boardKey
    local key = "AP_DUEL_BOARD_" .. (g.boardKey or ""):upper()
    p.boardName:SetText(L[key] ~= key and L[key] or "")
end

local function PlaceV(v, dy)
    local peg = v.peg
    local x, y = peg.x, peg.y + (dy or 0)
    for _, t in ipairs({ v.tex, v.gem, v.socket, v.rim, v.glow }) do Place(t, x, y) end
    if v.brick then Place(v.shine, x - 2.5, y - 2.5) end
    AP.K.PlaceMarks(v, x, y)
    Place(v.shade, x + 1, y + 1.5)
    Place(v.blob, x + 1, y + 4.5)
end

function Duel:PaintPeg(v)
    local peg = v.peg
    AP.K.PaintMarks(v, peg.kind, nil, nil, peg.lit or peg.gone)
    AP.K.PlaceMarks(v, peg.x, peg.y)
    local c = COLORS[peg.kind] or COLORS.blue
    local face = v.brick and v.tex or v.gem
    if not v.brick and v.kind ~= peg.kind then
        v.gem:SetTexture("Interface\\Icons\\" .. (GEMS[peg.kind] or GEMS.blue))
        v.kind = peg.kind
    end
    if peg.lit then
        if v.brick then
            v.tex:SetVertexColor(math.min(1, c[1] * 1.15 + 0.1), math.min(1, c[2] * 1.15 + 0.1), math.min(1, c[3] * 1.15 + 0.1))
        else
            v.gem:SetVertexColor(c[1], c[2], c[3])
        end
        v.socket:SetVertexColor(1, 0.86, 0.45)
        v.rim:SetVertexColor(1, 0.82, 0.35)
        v.rim:Show()
        v.glow:SetVertexColor(c[1], c[2], c[3])
        v.glow:Show()
    else
        local k = BRIGHT[peg.kind] or 1
        face:SetVertexColor(c[1] * k, c[2] * k, c[3] * k)
        v.socket:SetVertexColor(1, 1, 1)
        v.rim:Hide()
        local gl = UNLIT_GLOW[peg.kind]
        if gl then
            v.glow:SetVertexColor(c[1] * gl, c[2] * gl, c[3] * gl)
            v.glow:Show()
        else
            v.glow:Hide()
        end
    end
    local other = v.brick and v.gem or v.tex
    other:Hide()
    face:Show()
    v.socket:Show()
    v.shade:Show()
    v.shine:SetShown(v.brick)
    v.blob:SetShown(not v.brick)
    v.lit = peg.lit
    PlaceV(v)
end

-- Effects ---------------------------------------------------------------------------

function Duel:Float(p, x, y, text, size, color, life, rise)
    if #p.effects >= D.MAX_FLOATS * 2 or not (self.root and self.root:IsVisible()) then return end
    local fs = p.textPool.Acquire()
    fs:SetFontObject(Media.Font(size or 14, "white"))
    fs:SetText(text)
    fs:SetTextColor(color and color[1] or 1, color and color[2] or 1, color and color[3] or 1)
    fs:SetAlpha(1)
    Place(fs, x, y)
    fs:Show()
    p.effects[#p.effects + 1] = { fs = fs, x = x, y = y, t = 0, life = life or 0.9, rise = rise or 24 }
end

function Duel:Flash(p, x, y, color, size, life, art)
    if #p.effects >= D.MAX_FLOATS * 2 or not (self.root and self.root:IsVisible()) then return end
    local t = p.fxPool.Acquire()
    t:SetTexture(Media.Tex(art or "glow"))
    t:SetVertexColor(color[1], color[2], color[3])
    t:SetSize(size, size)
    t:SetAlpha(1)
    Place(t, x, y)
    t:Show()
    p.effects[#p.effects + 1] = { tex = t, x = x, y = y, t = 0, life = life or 0.35, size = size, grow = 0.6 }
end

-- A line of motes from one point to another (missiles, lightning).
function Duel:Streak(p, x0, y0, x1, y1, color)
    for i = 0, 5 do
        local f = i / 5
        self:Flash(p, x0 + (x1 - x0) * f, y0 + (y1 - y0) * f, color, 14, 0.3 + f * 0.15)
    end
end

function Duel:Banner(side, text, color, sub)
    if not self.panels then return end
    local p = self.panels[side.who]
    p.banner:SetText(text)
    p.banner:SetTextColor(color[1], color[2], color[3])
    p.sub:SetText(sub or "")
    p.bannerT = 0
end

local function Sound(name) if AP.Sound then AP.Sound(name) end end

function Duel:OnGameEvent(side, name, data)
    if self.match and side == self.match.me and AP.Module then AP.Module.CountStat(name, data) end
    if not (self.panels and self.match) then return end
    local p = self.panels[side.who]
    local visible = self.root and self.root:IsVisible()
    if name == "hit" then
        local peg = data.peg
        for _, v in ipairs(p.shown) do if v.peg == peg then self:PaintPeg(v); break end end
        if visible then
            if AP.HitSound then AP.HitSound(peg, data.chain) end
            local c = COLORS[peg.kind] or COLORS.blue
            self:Flash(p, peg.x, peg.y, c, 44, 0.3)
            if (data.points or 0) > 0 then self:Float(p, peg.x, peg.y - 12, Short(data.points), 11, c, 0.7, 16) end
        end
    elseif name == "pop" then
        for _, v in ipairs(p.shown) do if v.peg == data.peg then v.popT = 0; break end end
    elseif name == "shoot" then
        if visible then Sound("shoot") end
    elseif name == "tally" then
        if visible and (data.points or 0) > 0 then
            self:Float(p, Game.DUEL_W / 2, Game.DUEL_H * 0.42, "+" .. ns.FormatNumber(data.points), 22, GOLD, 1.4, 30)
        end
    elseif name == "free" then
        if visible then
            Sound("free")
            self:Float(p, Game.DUEL_W / 2, Game.DUEL_H * 0.5, L.AP_FREE_AT, 18, { 0.45, 0.9, 1 }, 1.4, 26)
        end
    elseif name == "nopegs" then
        if visible and data.coin then
            self:Float(p, Game.DUEL_W / 2, Game.DUEL_H * 0.5, data.won and L.AP_DUEL_COIN_WON or L.AP_DUEL_COIN_LOST, 15,
                data.won and { 0.45, 0.9, 1 } or { 0.7, 0.7, 0.7 }, 1.3, 20)
        end
    elseif name == "lost" then
        if visible and not data.arrow then Sound(data.extra and "lost_extra" or "lost") end
    elseif name == "levelClear" then
        if visible then Sound("clear") end
        self:Banner(side, L.AP_CLEARED, GOLD, L.AP_DUEL_FRESH)
    elseif name == "board" then
        -- a fresh board: laid out again, coming in from the top
        p.appearFrom = self.match.t
        self:ShowPegs(p, side)
    elseif name == "power" and visible then
        local peg = data.peg
        local c = ORB_COLOR[side.master] or GOLD
        self:Flash(p, peg.x, peg.y, c, 70, 0.45)
        if data.kind == "chain" then
            for _, link in ipairs(data.links or {}) do self:Streak(p, link.from.x, link.from.y, link.to.x, link.to.y, { 0.55, 0.8, 1 }) end
        end
    elseif (name == "shield" or name == "soulstone") and visible then
        local x = data.peg and data.peg.x or data.x or Game.DUEL_W / 2
        local y = data.peg and data.peg.y or Game.DUEL_H - 20
        self:Flash(p, x, y, ORB_COLOR[side.master] or GOLD, 60, 0.45)
    elseif name == "style" and visible and data.key then
        local key = "AP_STYLE_" .. tostring(data.key):upper()
        if L[key] ~= key then self:Float(p, data.x or Game.DUEL_W / 2, (data.y or Game.DUEL_H / 2) - 18, L[key], 13, { 1, 0.55, 0.12 }, 1.1, 20) end
    end
end

-- Drawing ---------------------------------------------------------------------------

function Duel:CursorField(p)
    local f = p.frame
    if not f:IsMouseOver() then return end
    local left, top = f:GetLeft(), f:GetTop()
    if not (left and top) then return end
    local cx, cy = GetCursorPosition()
    local s = f:GetEffectiveScale()
    return cx / s - left, top - cy / s
end

function Duel:RenderPanel(p, side, dt, now)
    local m = self.match
    local g = side.game
    local myTurn = m.turn == side.who and m.phase == "PLAY" and not m.over
    -- a peg lit or gone outside the events (a stuck orb's peg, the shooter's score put right)
    if p.version ~= g.pegsVersion then
        p.version = g.pegsVersion
        for _, v in ipairs(p.shown) do
            if v.peg.gone and not v.popT then v.popT = 0 end
            if v.lit ~= v.peg.lit then self:PaintPeg(v) end
        end
    end
    -- pegs: coming in, and popping
    local since = m.t - (p.appearFrom or 0)
    local appearing = since < D.APPEAR + 0.3
    local i = 1
    while i <= #p.shown do
        local v = p.shown[i]
        if v.popT then
            v.popT = v.popT + dt
            local k = v.popT / 0.2
            if k >= 1 then
                p.pegPool.Release(v)
                table.remove(p.shown, i)
                i = i - 1
            else
                for _, t in ipairs(v.all) do t:SetAlpha((1 - k) * (t == v.blob and 0.75 or t == v.shade and 0.38 or 1)) end
                v.glow:SetSize(v.halo * (1 + k), v.halo * (1 + k))
            end
        elseif appearing or v.coming then
            local k = EaseOut((since - v.delay) / 0.3)
            v.coming = k < 1
            for _, t in ipairs(v.all) do t:SetAlpha(k * (t == v.blob and 0.75 or t == v.shade and 0.38 or 1)) end
            PlaceV(v, -(1 - k) * 14)
        end
        i = i + 1
    end

    -- the aim: yours follows the mouse on your turn; theirs eases toward what they last sent
    if side == m.me then
        if myTurn and g.state == "AIM" and not side.done then
            local x, y = self:CursorField(p)
            if x then side.aim = Game.AngleTo(x, y) end
        end
    else
        side.aim = side.aim + ((side.aimTarget or 0) - side.aim) * math.min(1, dt * 8)
    end
    local a = side.aim or 0
    local cx, cy = Game.DUEL_W / 2, Game.LAUNCH_Y
    local r = D.CANNON / 2 + D.POINTER * 0.2
    Place(p.pointer, cx + math.sin(a) * r, cy + math.cos(a) * r)
    p.pointer:SetRotation(a + math.pi)
    AP.K.TurnCog(p.gear, a * -0.5)
    -- grey when it is not this board's shot
    local live = myTurn and g.state == "AIM"
    p.pointer:SetShown(g.state == "AIM")
    p.pointer:SetDesaturated(not live)
    if live then p.pointer:SetVertexColor(1, 1, 1) else p.pointer:SetVertexColor(0.55, 0.55, 0.55) end
    p.loaded:SetShown(g.state == "AIM" and (g.orbs or 0) > 0)
    p.loaded:SetDesaturated(not live)

    -- the guide (yours, on your shot)
    if side == m.me then
        local fine = (live and not side.done) and g:Preview(a, nil, 1) or nil
        local n = 0
        local phase = (now * D.GUIDE_DRIFT) % D.GUIDE_SPACING
        if fine then n = math.min(#p.guide, math.max(0, math.floor((#fine - 1 - phase) / D.GUIDE_SPACING) + 1)) end
        for k, dot in ipairs(p.guide) do
            local at = 1 + phase + (k - 1) * D.GUIDE_SPACING
            local j = math.floor(at)
            local s, q = fine and fine[j], fine and fine[j + 1]
            if k <= n and s then
                local f = at - j
                q = q or s
                Place(dot, s[1] + (q[1] - s[1]) * f, s[2] + (q[2] - s[2]) * f)
                local alpha = 0.85 * (1 - (k - 1 + phase / D.GUIDE_SPACING) / (n + 1))
                if k == 1 then alpha = alpha * (phase / D.GUIDE_SPACING) end
                dot:SetAlpha(math.max(0, alpha))
                if not dot.on then dot.on = true; dot:Show() end
            elseif dot.on then
                dot.on = false
                dot:Hide()
            end
        end
    end

    -- the orbs
    local seen = p.seen or {}
    p.seen = seen
    wipe(seen)
    for _, ball in ipairs(g.balls or {}) do
        local b = p.balls[ball]
        if not b then
            b = p.ballPool.Acquire()
            p.balls[ball] = b
            local c = ball.shot and p.orbColor or { 0.8, 0.82, 0.86 }
            b.icon:SetVertexColor(c[1], c[2], c[3])
            b.glow:SetVertexColor(c[1], c[2], c[3])
            b.icon:Show(); b.glow:Show(); b.rim:Show()
            b.trail = 0
        end
        seen[ball] = true
        Place(b.icon, ball.x, ball.y); Place(b.glow, ball.x, ball.y); Place(b.rim, ball.x, ball.y)
        b.trail = b.trail + dt
        if b.trail > 0.045 then
            b.trail = 0
            self:Flash(p, ball.x, ball.y, ball.shot and p.orbColor or { 0.8, 0.82, 0.86 }, 9, 0.3, "dot")
        end
    end
    for ball, b in pairs(p.balls) do
        if not seen[ball] then p.ballPool.Release(b); p.balls[ball] = nil end
    end

    -- effects
    local e = 1
    while e <= #p.effects do
        local fx = p.effects[e]
        fx.t = fx.t + dt
        local k = fx.t / fx.life
        if k >= 1 then
            if fx.tex then p.fxPool.Release(fx.tex) end
            if fx.fs then p.textPool.Release(fx.fs) end
            table.remove(p.effects, e)
        else
            if fx.fs then
                Place(fx.fs, fx.x, fx.y - fx.rise * EaseOut(k))
                fx.fs:SetAlpha(k < 0.7 and 1 or (1 - k) / 0.3)
            else
                local s = fx.size * (1 + fx.grow * k)
                fx.tex:SetSize(s, s)
                fx.tex:SetAlpha(1 - k)
            end
            e = e + 1
        end
    end

    -- the turn: the board whose shot it is glows, the other sits back
    local want = (m.phase == "PLAY" and not m.over and not myTurn) and 0.28 or 0
    p.dimA = (p.dimA or 0) + (want - (p.dimA or 0)) * math.min(1, dt * 6)
    p.dim:SetAlpha(p.dimA)
    local glow = myTurn and (0.55 + 0.25 * math.sin(now * 3)) or 0
    p.glowA = (p.glowA or 0) + (glow - (p.glowA or 0)) * math.min(1, dt * 6)
    for _, t in ipairs(p.glowEdges) do t:SetAlpha(p.glowA) end

    -- the countdown: seconds and milliseconds, red and throbbing for the last five
    if myTurn and g.state == "AIM" and not side.done then
        local secs = side.clock
        p.countdown:SetText(("%.3f"):format(secs))
        if secs <= 5 then
            local beat = secs % 1
            p.countdown:SetTextColor(1, 0.25 + 0.35 * beat, 0.2 + 0.3 * beat)
            p.countdown:SetAlpha(0.65 + 0.35 * beat)
        else
            p.countdown:SetTextColor(1, 1, 1)
            p.countdown:SetAlpha(1)
        end
        p.countdown:Show()
    else
        p.countdown:Hide()
    end

    -- the banner: in, held, out
    if p.bannerT then
        p.bannerT = p.bannerT + dt
        local t = p.bannerT
        local alpha = t < 0.15 and t / 0.15 or (t < 1.3 and 1 or math.max(0, 1 - (t - 1.3) / 0.4))
        p.banner:SetAlpha(alpha)
        p.sub:SetAlpha(alpha)
        if t > 1.7 then p.bannerT = nil end
    end
end

-- The boards slide out from the middle as they fade in, then settle; the names come with them.
function Duel:RenderIntro()
    local m = self.match
    local k = EaseOut(m.t / D.INTRO)
    local settle = m.t < D.INTRO and 0 or math.max(0, 1 - (m.t - D.INTRO) / 0.25)
    for who, p in pairs(self.panels) do
        local home = PanelX(who)
        local mid = (Duel.wide - Game.DUEL_W) / 2
        -- a little overshoot past home, then back
        local over = (who == ME and -1 or 1) * 6 * math.sin(math.min(1, m.t / D.INTRO) * math.pi) * (1 - settle)
        local x = mid + (home - mid) * k + over
        p.frame:ClearAllPoints()
        p.frame:SetPoint("TOPLEFT", self.root, "TOPLEFT", x, -D.PANEL_Y)
        p.frame:SetAlpha(k)
        local f = self.foot[who]
        f.name:SetAlpha(k); f.master:SetAlpha(k); f.title:SetAlpha(k)
    end
    local f = self.foot
    for _, t in ipairs({ f.caption, f.mine, f.dash, f.theirs }) do t:SetAlpha(k) end
end

-- 3, 2, 1: each number pops in and fades over its second; who goes first stays up throughout.
function Duel:RenderCount()
    local m, c = self.match, self.count
    local t = m.t - D.INTRO - D.APPEAR
    if m.over or m.phase ~= "INTRO" or t < 0 or t >= D.COUNT then c.frame:Hide(); return end
    local n = D.COUNT - math.floor(t)
    local f = t % 1
    if c.shown ~= n then
        c.shown = n
        c.number:SetText(n)
        if not (ns.db and ns.db.mute) then Media.Play("pegs/sounds/fid_knock" .. (n % 3 + 1)) end
    end
    c.number:SetAlpha(f < 0.1 and f / 0.1 or (f < 0.7 and 1 or math.max(0, 1 - (f - 0.7) / 0.3)))
    c.order:SetAlpha(Clamp(t / 0.2, 0, 1) * (t > D.COUNT - 0.3 and (D.COUNT - t) / 0.3 or 1))
    c.wager:SetAlpha(c.order:GetAlpha())
    c.frame:Show()
end

function Duel:RenderTop(dt, now)
    local m = self.match
    local t = self.top
    for _, who in ipairs({ ME, THEM }) do
        local side, s = self:SideOf(who), t[who]
        s.orbs:SetText(side.game.orbs or 0)
        local secs = side.clock
        s.clock:SetText(side.done and (side.why == "time" and "0.000" or "-") or ("%.3f"):format(secs))
        local active = m.turn == who and m.phase == "PLAY" and not m.over and not side.done
        if secs <= 5 and not side.done then s.clock:SetTextColor(1, 0.25, 0.2)
        elseif active then s.clock:SetTextColor(1, 1, 1)
        else s.clock:SetTextColor(0.55, 0.55, 0.55) end
        s.clockLabel:SetText(side.done and (side.why == "time" and L.AP_DUEL_OUT_OF_TIME or L.AP_DUEL_OUT_OF_ORBS) or L.AP_DUEL_CLOCK)
        local score = side.game.score + ((side.busy and side.game.state == "FLYING" and side.game.shotChips) or 0)
        if s.shown ~= score then
            s.score:SetText(Short(score))
            s.hover.Set(score, 1e4)
            s.shown = score
        end
    end
    local a, b = t[ME].shown or 0, t[THEM].shown or 0
    local target = (a + b) > 0 and a / (a + b) or 0.5
    t.share = t.share + (target - t.share) * math.min(1, dt * 4)
    local x = t.bw * Clamp(t.share, 0.02, 0.98)
    t.left:SetWidth(math.max(1, x))
    t.right:SetWidth(math.max(1, t.bw - x))
    t.spark:ClearAllPoints()
    t.spark:SetPoint("CENTER", self.root, "TOPLEFT", t.bx + x, -(t.by + t.bh / 2))
    t.spark:SetAlpha(0.7 + 0.3 * math.sin(now * 5))
    t.sparkLine:ClearAllPoints()
    t.sparkLine:SetPoint("CENTER", t.spark, "CENTER")
    if (m.stake or 0) > 0 then
        -- the pot: its glow drifts to the leader's colour, and it jumps when the lead changes hands
        local pot = t.pot
        local lead = a > b and ME or (b > a and THEM or nil)
        if lead ~= pot.lead then
            if lead and pot.lead ~= nil then pot.bump = 1 end
            pot.lead = lead or false
        end
        local want = lead == ME and ME_COLOR or (lead == THEM and THEM_COLOR or GOLD)
        local c, k = pot.color, math.min(1, dt * 4)
        for i = 1, 3 do c[i] = c[i] + (want[i] - c[i]) * k end
        pot.bump = math.max(0, (pot.bump or 0) - dt * 2.5)
        pot.glow:SetVertexColor(c[1], c[2], c[3])
        pot.glow:SetAlpha(0.35 + 0.1 * math.sin(now * 2.2) + 0.5 * pot.bump)
        pot.glow:SetSize(150 + 60 * pot.bump, 30 + 14 * pot.bump)
        pot.gear:SetRotation(-now * (0.7 + 6 * pot.bump))
        pot.text:SetScale(1 + 0.25 * pot.bump)
    end
    for who, f in pairs(self.foot) do
        if f.turn then
            local on = m.turn == who and m.phase == "PLAY" and not m.over
            f.turnA = (f.turnA or 0) + ((on and 0.35 or 0) - (f.turnA or 0)) * math.min(1, dt * 6)
            f.turn:SetAlpha(f.turnA)
        end
    end
end

function Duel:Render(dt)
    local m = self.match
    if not (m and self.view and self.panels) then return end
    local now = GetTime()
    if m.t <= D.INTRO + 0.3 then self:RenderIntro() end
    self:RenderPick()
    self:RenderCount()
    for who, p in pairs(self.panels) do self:RenderPanel(p, self:SideOf(who), dt, now) end
    self:RenderTop(dt, now)
    if m.over then self:RenderResult(dt) end
end

function Duel:OnUpdate(dt)
    ns.SafeCall("Duel", Duel.Render, Duel, dt)
end

-- The result ----------------------------------------------------------------------------

function Duel:ShowResult()
    local m = self.match
    if not (self.result and self.view) then return end
    local r = self.result
    local title, color, line
    if m.outcome == "w" then
        title, color = L.AP_DUEL_VICTORY, GOLD
        line = L.AP_DUEL_WINS:format(m.me.name)
        ns.EndScreen.Sting(true)
    elseif m.outcome == "l" then
        title, color = L.AP_DUEL_DEFEAT, RED
        line = L.AP_DUEL_WINS:format(m.them.name)
        ns.EndScreen.Sting(false)
    else
        title, color, line = L.AP_DUEL_DRAW, WHITE, L.AP_DUEL_DRAW_LINE
        Sound("clear")
    end
    if m.how == "forfeit" then line = L.AP_DUEL_THEY_FORFEIT:format(m.them.name)
    elseif m.how == "left" then line = L.AP_DUEL_THEY_LEFT:format(m.them.name)
    elseif m.how == "quit" then line = L.AP_DUEL_YOU_FORFEIT end
    r.title:SetText(title)
    r.title:SetTextColor(color[1], color[2], color[3])
    r.line:SetText(line)
    r.scores:SetText(("%s  %s  -  %s  %s"):format(m.me.name, ns.FormatNumber(m.final[1]), ns.FormatNumber(m.final[2]), m.them.name))
    local wholeA, wholeB = ns.FullIfShort(m.final[1]), ns.FullIfShort(m.final[2])
    r.scoresHover.SetFull((wholeA or wholeB) and (ns.FullNumber(m.final[1]) .. " - " .. ns.FullNumber(m.final[2])) or nil)
    r.cogs:SetText(self:CogsLine() or "")
    r.rays:SetVertexColor(color[1], color[2], color[3])
    r.glow:SetVertexColor(color[1] * 0.6, color[2] * 0.6, color[3] * 0.6)
    r.t = 0
    r.frame:SetAlpha(0)
    r.frame:Show()
    r.pick:Hide()
    for i, s in ipairs(r.sparks) do
        local ang = (i / #r.sparks) * math.pi * 2 + math.random() * 0.3
        s.vx, s.vy = math.cos(ang) * (120 + math.random() * 160), math.sin(ang) * (90 + math.random() * 120)
        s.x, s.y = Duel.wide / 2, D.PANEL_Y + Game.DUEL_H * 0.42
        s:SetVertexColor(color[1], color[2], color[3])
        s:SetSize(10 + (i % 4) * 4, 10 + (i % 4) * 4)
        s:Show()
    end
    self.foot.forfeit:Hide()
    self:PaintRecord()
end

-- The result's word on the Cogs: the wager's outcome and what playing paid.
function Duel:CogsLine()
    local c = self.match.cogs
    if not c then return end
    local parts = {}
    if c.stake > 0 then
        if self.match.how == "left" then parts[#parts + 1] = L.AP_DUEL_COGS_REFUND:format(ns.FormatNumber(c.stake))
        elseif c.won > c.stake then parts[#parts + 1] = L.AP_DUEL_COGS_WON:format(ns.FormatNumber(c.won - c.stake))
        elseif c.won == c.stake then parts[#parts + 1] = L.AP_DUEL_COGS_BACK:format(ns.FormatNumber(c.stake))
        else parts[#parts + 1] = L.AP_DUEL_COGS_LOST:format(ns.FormatNumber(c.stake)) end
    end
    if c.played > 0 then parts[#parts + 1] = L.AP_DUEL_COGS_PLAYED:format(c.played) end
    if #parts == 0 then return end
    return table.concat(parts, "   ")
end

function Duel:RenderResult(dt)
    local r = self.result
    if not (r.frame:IsShown() and r.t) then return end
    r.t = r.t + dt
    local k = EaseOut(r.t / 0.4)
    r.frame:SetAlpha(k)
    -- the title slams in from large
    local s = 1 + 0.6 * (1 - EaseOut(r.t / 0.3))
    r.title:SetScale(s)
    r.rays:SetRotation(r.t * 0.25)
    r.rays:SetAlpha(0.35 + 0.1 * math.sin(r.t * 2))
    r.glow:SetAlpha(0.5)
    for _, sp in ipairs(r.sparks) do
        if sp:IsShown() then
            sp.x, sp.y = sp.x + sp.vx * dt, sp.y + sp.vy * dt
            sp.vy = sp.vy + 140 * dt
            Place(sp, sp.x, sp.y)
            local a = math.max(0, 1 - r.t / 1.6)
            sp:SetAlpha(a)
            if a <= 0 then sp:Hide() end
        end
    end
end

-- Sharing (only when you click: party, raid, a whisper to your opponent, or /say).
function Duel:ToggleShare()
    local r = self.result
    local shown = not r.pick:IsShown()
    r.pick:SetShown(shown)
    if shown then
        r.channels.PARTY:SetEnabled(IsInGroup() and not IsInRaid())
        r.channels.RAID:SetEnabled(IsInRaid())
        r.channels.WHISPER:SetEnabled(self.match ~= nil)
        r.channels.SAY:SetEnabled(true)
    end
end

function Duel:ShareText()
    local m = self.match
    if not m then return end
    local a, b = ns.FormatNumber(m.final[1]), ns.FormatNumber(m.final[2])
    local rec = ("%d-%d"):format(m.record.w or 0, m.record.l or 0)
    if m.outcome == "w" then return L.AP_DUEL_SHARE_WON:format(m.them.name, a, b, rec) end
    if m.outcome == "l" then return L.AP_DUEL_SHARE_LOST:format(m.them.name, b, a, rec) end
    return L.AP_DUEL_SHARE_DRAW:format(m.them.name, a, rec)
end

function Duel:Share(channel)
    local m = self.match
    local text = self:ShareText()
    self.result.pick:Hide()
    if not (m and text and SendChatMessage) then return end
    if channel == "WHISPER" then
        SendChatMessage(text, "WHISPER", nil, WhisperTarget(m.opponent))
    else
        SendChatMessage(text, channel)
    end
end
