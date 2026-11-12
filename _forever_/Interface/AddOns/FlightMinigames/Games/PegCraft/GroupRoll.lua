local _, ns = ...

-- Peg'gul Group Roll: the whole party or raid plays the same board, each on their own screen, and
-- a live leaderboard sits where a duel's second board would be.
--
-- Only the party or raid leader can call one (the menu's Group button); everyone else in the group
-- with Peg'gul gets a popup to join, open for G.JOIN_TIME seconds. Each player picks Mage or
-- Warrior, no other class (G.PICK seconds, or the menu's is taken if it is one of the two, else
-- Mage), then plays alone by a duel's rules: Game.DUEL_ORBS orbs,
-- Duel.D.CLOCK seconds of aiming in all, Classic's scoring and free orbs, no bucket. Lighting
-- every legendary brings the same board in fresh. Nobody waits for anyone: the leaderboard ranks
-- the finished by score (ties to whoever had more aiming time left) and lists the rest as they
-- play. A player not heard from for G.QUIET seconds while still playing counts as gone.
--
-- Nothing goes to chat by itself. The player who called the roll gets a Share button on their
-- result that posts the standings to the party or raid when clicked.
--
-- Hidden addon messages, on the games' prefix, to the party or raid (never in chat):
--   GI id proto seed board master                        the leader's call (only a leader's is heeded)
--   GU id master score shots orbs clock state tier       a player's standing, after every shot and
--                                                        every few seconds; state: c choosing a class,
--                                                        p playing, o out of orbs, t out of time, q left

local AP = ns.PegCraft
local Game = AP.Game
local Duel = AP.Duel
local Media, Widgets, L, Arcade = ns.Media, ns.Widgets, ns.L, ns.Arcade
local D = Duel.D

local Group = {
    id = "peggroup",
    nameKey = "AP_NAME",
    wide = Duel.wide,
    fieldGrow = Duel.fieldGrow,
    barHeight = 0,
}
AP.Group = Group
Arcade.games[Group.id] = Group

local G = {
    PROTOCOL = 1,
    PICK = 10,             -- seconds to confirm a class before the menu's is taken
    JOIN_TIME = 60,        -- seconds the call to join stays open
    PING_EVERY = 6,        -- seconds between standings sent while playing
    DONE_PING_EVERY = 15,  -- and once finished (so late joiners see you)
    QUIET = 40,            -- seconds without a word from a player still playing: they have gone
    ROWS = 24,             -- lines on the leaderboard
    ROW_H = 17,
    SHARE_TOP = 5,         -- players named in the shared standings
}
Group.G = G

local TAB = "\t"
local ME = "me"
local Full, Same, ShortName, Usable, Say, Short = Duel.Full, Duel.Same, Duel.ShortName, Duel.Usable, Duel.Say, Duel.Short
-- the only classes a roll offers; any other word from another client is read as Mage
Group.CHOICES = { "pyromancer", "warrior" }
local MASTERS = {}
for _, m in ipairs(Group.CHOICES) do MASTERS[m] = true end
local BOARDS = {}
for _, b in ipairs(Game.DUEL_BOARDS) do BOARDS[b.key] = true end
local STATES = { c = true, p = true, o = true, t = true, q = true }
local FINISHED = { o = true, t = true }

local GOLD, RED, WHITE = { 1, 0.82, 0 }, { 1, 0.25, 0.2 }, { 1, 1, 1 }
local ORB_COLOR = {
    warrior = { 0.85, 0.3, 0.25 }, pyromancer = { 1, 0.45, 0.1 }, hunter = { 0.6, 0.95, 0.45 },
    priest = { 1, 0.9, 0.55 }, warlock = { 0.7, 0.4, 1 }, shaman = { 0.55, 0.8, 1 },
}

local function Now() return GetTime() end
local function Clamp(x, a, b) return x < a and a or (x > b and b or x) end
local function EaseOut(t) t = Clamp(t, 0, 1); return 1 - (1 - t) ^ 3 end
local function MyName() return ns.PlayerName() end
-- Whether `name` is you. A message's sender can spell your realm unlike the client's own
-- realm name (spaces, case, a region on the end), so the realm only has to agree once both
-- are squeezed down to letters and digits, and either side having none counts as agreeing.
local function Squeeze(realm) return (realm or ""):gsub("[^%w]", ""):lower() end
local function IsMe(name)
    local me = MyName()
    if not (Usable(name) and Usable(me)) then return false end
    local who, realm = name:match("^([^-]+)-?(.*)$")
    if not who or who:lower() ~= me:lower() then return false end
    local mine = Squeeze(GetNormalizedRealmName and GetNormalizedRealmName() or "")
    realm = Squeeze(realm)
    return realm == "" or mine == "" or realm == mine or realm:sub(1, #mine) == mine or mine:sub(1, #realm) == realm
end
local function NewId() return ("%x%x"):format(math.random(0, 0xfffff), math.floor(GetTime() * 10) % 0xfff) end
local function Muted() return ns.db and ns.db.mute end

-- The board pieces are the duel's own.
for _, k in ipairs({ "BuildPanel", "ReleaseAll", "ShowPegs", "PaintPeg", "Float", "Flash", "Streak", "Banner",
    "OnGameEvent", "CursorField", "RenderPanel", "BuildPick", "RenderPick", "Fire" }) do
    Group[k] = Duel[k]
end

-- The group ------------------------------------------------------------------------

local function Channel()
    if IsInRaid and IsInRaid() then return "RAID" end
    if IsInGroup and IsInGroup() then return "PARTY" end
end

-- The unit a group member's name belongs to.
local function UnitOf(name)
    if IsMe(name) then return "player" end
    local raid = IsInRaid and IsInRaid()
    local n = GetNumGroupMembers and GetNumGroupMembers() or 0
    for i = 1, raid and n or n - 1 do
        local unit = (raid and "raid" or "party") .. i
        local un = GetUnitName and GetUnitName(unit, true)
        if Usable(un) and Same(un, name) then return unit end
    end
end

local function IsLeader(name)
    local unit = UnitOf(name)
    return unit ~= nil and UnitIsGroupLeader ~= nil and UnitIsGroupLeader(unit) and true or false
end

-- In a party or raid and leading it.
function Group.CanLead()
    return Channel() ~= nil and UnitIsGroupLeader ~= nil and UnitIsGroupLeader("player") and true or false
end

function Group:Holds() return self.match ~= nil and not self.match.over end

local function MyTier() return ns.Cosmetics and ns.Cosmetics.On() and ns.Cosmetics.NameTier() or "" end

-- Calling ----------------------------------------------------------------------------

-- The menu's Group button: call a roll for the whole group.
function Group:Start()
    if not Group.CanLead() then Say(L.AP_GROUP_LEADER_ONLY, 1, 0.3, 0.2); return end
    if InCombatLockdown() then Say(L.AP_GROUP_COMBAT, 1, 0.3, 0.2); return end
    if self:Holds() or Duel:Busy() then Say(L.AP_DUEL_IN_DUEL, 1, 0.3, 0.2); return end
    Duel.Init()
    local seed = math.random(1, 2000000000)
    local board = Duel.ShuffledMaps(seed)[1]
    local id = NewId()
    Duel.SendGroup(Channel(), "GI", id, G.PROTOCOL, seed, board, Duel.MyMaster())
    self:Begin({ id = id, leader = Full(MyName()), seed = seed, board = board, organizer = true })
end

function Group:AcceptIncoming()
    local inc = self.incoming
    if not inc then return end
    self.incoming = nil
    if Now() - inc.at > G.JOIN_TIME + 2 then return end
    if InCombatLockdown() then Say(L.AP_GROUP_COMBAT, 1, 0.3, 0.2); return end
    if self:Holds() or Duel:Busy() then Say(L.AP_DUEL_IN_DUEL, 1, 0.3, 0.2); return end
    self:Begin({ id = inc.id, leader = inc.from, seed = inc.seed, board = inc.board, leaderMaster = inc.master })
end

function Group:DeclineIncoming()
    self.incoming = nil
end

StaticPopupDialogs["PEGCRAFT_GROUP_INVITE"] = {
    text = "%s calls a Peg'gul Group Roll!\nEveryone plays the same board. Join in?",
    button1 = ACCEPT,
    button2 = DECLINE or "Decline",
    OnAccept = function() Group:AcceptIncoming() end,
    OnCancel = function() Group:DeclineIncoming() end,
    timeout = G.JOIN_TIME,
    whileDead = true,
    hideOnEscape = true,
    showAlert = true,
    preferredIndex = 3,
}

StaticPopupDialogs["PEGCRAFT_GROUP_LEAVE"] = {
    text = "Leave the Group Roll? Your score won't be ranked.",
    button1 = YES,
    button2 = NO,
    OnAccept = function() Group:Quit() end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

-- Receiving --------------------------------------------------------------------------

local function Row(m, full)
    -- you have one row, however your name was spelled
    if IsMe(full) then full = Full(MyName()) end
    local key = full:lower()
    local row = m.rows[key]
    if not row then
        row = { name = ShortName(full), full = full, master = "pyromancer", score = 0, shots = 0, orbs = Game.DUEL_ORBS,
            clock = D.CLOCK, state = "c", heard = Now() }
        m.rows[key] = row
        m.dirty = true
    end
    return row
end

function Group:OnMessage(text, sender)
    local kind, id, a, b, c, d, e, f, g = strsplit(TAB, text)
    if type(kind) ~= "string" or kind:sub(1, 1) ~= "G" or not id then return end
    if IsMe(sender) then return end            -- our own, come back to us
    if kind == "GI" then
        local proto, seed = tonumber(a), tonumber(b)
        if proto ~= G.PROTOCOL or not BOARDS[c] then return end
        if not seed or seed ~= math.floor(seed) or seed < 1 or seed > 2147483646 then return end
        if not (ns.db and ns.db.enabled) then return end
        if not IsLeader(sender) then return end
        if self:Holds() or Duel:Busy() or (self.match and self.match.id == id) then return end
        if ns.PlayingInCombat() then return end      -- no popup mid-fight: this roll goes without you
        self.incoming = { id = id, from = Full(sender), seed = seed, board = c, master = MASTERS[d] and d or "pyromancer", at = Now() }
        if not Muted() and SOUNDKIT and SOUNDKIT.IG_PLAYER_INVITE then PlaySound(SOUNDKIT.IG_PLAYER_INVITE) end
        if FlashClientIcon then FlashClientIcon() end
        StaticPopup_Show("PEGCRAFT_GROUP_INVITE", ShortName(sender))
        return
    end
    local m = self.match
    if kind ~= "GU" or not (m and id == m.id) then return end
    local score, shots, orbs, clock = tonumber(b), tonumber(c), tonumber(d), tonumber(e)
    if not (score and shots and orbs and clock) or score ~= score or score < 0 or score > Game.SCORE_CAP then return end
    if shots < 0 or shots > 500 or orbs < 0 or orbs > 99 or clock ~= clock then return end
    if not STATES[f] then return end
    local row = Row(m, Full(sender))
    row.master = MASTERS[a] and a or "pyromancer"
    row.score, row.shots, row.orbs = math.floor(score), math.floor(shots), math.floor(orbs)
    row.clock = Clamp(clock, 0, D.CLOCK)
    -- a finished score stands: nothing later changes it
    if not FINISHED[row.state] then row.state = f end
    row.tier = ns.Cosmetics and ns.Cosmetics.On() and ns.Cosmetics.ValidTier(g) or nil
    row.heard = Now()
    m.dirty = true
end

-- The roll ---------------------------------------------------------------------------

function Group:NewGame(side)
    local m = self.match
    side.game = Game.New(Game.Seeded(m.seed), { master = side.master, duel = { maps = m.maps } })
    side.game.onEvent = function(name, data) Group:OnGameEvent(side, name, data) end
end

function Group:Begin(opts)
    Duel.Init()
    StaticPopup_Hide("PEGCRAFT_GROUP_INVITE")
    -- a solo run in hand is put away (a shot in the air plays out first) and shows behind the menu after
    local M = AP.Module
    if M and M.game and M.overlay and ns.Window.activeGame == M then ns.SafeCall("Group", M.ToMenu, M) end
    local master = Duel.MyMaster()
    if not MASTERS[master] then master = "pyromancer" end
    local m = {
        id = opts.id, leader = opts.leader, organizer = opts.organizer, seed = opts.seed, maps = { opts.board },
        board = opts.board, phase = "CLASS", pickAt = Now(), t = 0, turn = ME, rows = {}, dirty = true,
    }
    self.match = m
    m.me = {
        who = ME, name = MyName(), master = master, default = master, pick = master,
        clock = D.CLOCK, shots = 0, acc = 0, busy = false, done = false, aim = 0, aimTarget = 0,
        tier = ns.Cosmetics and ns.Cosmetics.On() and ns.Cosmetics.NameTier() or nil,
    }
    self:NewGame(m.me)
    -- the one who called it is on the board from the start
    if not opts.organizer then Row(m, opts.leader).master = opts.leaderMaster or "pyromancer" end
    self:Report()
    if not self.ticker then
        self.ticker = CreateFrame("Frame")
        self.ticker:SetScript("OnUpdate", function(_, elapsed)
            ns.SafeCall("Group", Group.Tick, Group, math.min(elapsed, 0.25))
        end)
    end
    self.ticker:Show()
    local win = ns.Window
    if win:Ensure() then
        win.frame:Show()
        win:OpenGame(self.id)
        win:ShowButtons(false, false, false)
    end
    self:ResetView()
end

function Group:MyState()
    local me = self.match.me
    if me.why == "quit" then return "q" end
    if me.done then return me.why == "time" and "t" or "o" end
    if not me.confirmed then return "c" end
    return "p"
end

-- Your standing, to the group and onto your own line.
function Group:Report()
    local m = self.match
    local me, g = m.me, m.me.game
    local state = self:MyState()
    local row = Row(m, Full(MyName()))
    row.master, row.score, row.shots, row.orbs = me.confirmed or me.master, math.floor(g.score), me.shots, g.orbs or 0
    row.clock, row.state, row.tier, row.heard, row.me = me.clock, state, me.tier, Now(), true
    m.dirty = true
    m.lastReport = Now()
    Duel.SendGroup(Channel(), "GU", m.id, row.master, row.score, row.shots, row.orbs, ("%.2f"):format(me.clock), state, MyTier())
end

function Group:ConfirmClass(master)
    local m = self.match
    if not m or m.over or m.phase ~= "CLASS" or m.me.confirmed then return end
    local me = m.me
    me.confirmed = MASTERS[master] and master or me.default
    if me.confirmed ~= me.master then
        me.master = me.confirmed
        self:NewGame(me)
    end
    m.phase, m.t = "INTRO", 0
    self:Report()
    self:ResetView()
end

function Group:PickClass(master)
    local m = self.match
    if not m or m.phase ~= "CLASS" or m.me.confirmed or not MASTERS[master] then return end
    m.me.pick = master
    self:PaintPick()
end

function Group:Tick(dt)
    local m = self.match
    if not m then self.ticker:Hide(); return end
    if m.phase ~= "CLASS" then m.t = m.t + dt end
    local now = Now()
    if now - (m.lastReport or 0) > (m.over and G.DONE_PING_EVERY or G.PING_EVERY) then self:Report() end
    -- once a second: anyone still playing who has gone quiet drops to the foot
    if now - (m.quietCheck or 0) > 1 then
        m.quietCheck = now
        for _, row in pairs(m.rows) do
            local gone = not row.me and not FINISHED[row.state] and row.state ~= "q" and now - row.heard > G.QUIET
            if gone ~= (row.quiet or false) then row.quiet = gone; m.dirty = true end
        end
    end
    if m.over then return end
    local me = m.me
    if m.phase == "CLASS" then
        if D.PICK - (now - m.pickAt) <= 0 then self:ConfirmClass(me.default) end
        return
    end
    if m.phase == "INTRO" then
        if m.t < D.INTRO + D.APPEAR + D.COUNT then return end
        m.phase = "PLAY"
        self:Banner(me, L.AP_DUEL_YOUR_SHOT, GOLD)
    end
    if me.busy then
        local g = me.game
        me.acc = me.acc + dt
        local steps = 0
        while me.acc >= Game.STEP and steps < D.MAX_STEPS do
            me.acc = me.acc - Game.STEP
            steps = steps + 1
            g:Update(Game.STEP)
            if g.state == "AIM" or g.state == "OVER" then break end
        end
        if g.state == "AIM" or g.state == "OVER" then
            me.busy, me.acc = false, 0
            self:ShotEnded(me)
        end
    elseif not me.done and me.game.state == "AIM" then
        me.clock = math.max(0, me.clock - dt)
        if me.clock <= 0 then
            me.done, me.why = true, "time"
            self:Banner(me, L.AP_DUEL_OUT_OF_TIME, RED)
            self:Finish()
        end
    end
end

function Group:TryShoot()
    local m = self.match
    if not m or m.over or m.phase ~= "PLAY" then return end
    local me = m.me
    if me.busy or me.done or me.game.state ~= "AIM" then return end
    self:Fire(me, Game.ClampAngle(me.aim or 0))
end

function Group:ShotEnded(side)
    if side.game.state == "OVER" and not side.done then
        side.done, side.why = true, "orbs"
        self:Banner(side, L.AP_DUEL_OUT_OF_ORBS, RED)
        self:Finish()
    else
        self:Report()
    end
end

-- Your play is over (out of orbs or time, or you left); the leaderboard carries on.
function Group:Finish()
    local m = self.match
    if not m or m.over then return end
    m.over = true
    self:Report()
    AP.Records.GroupFinished(m)
    self:ShowResult()
end

function Group:Quit()
    local m = self.match
    if not m or m.over then return end
    m.me.done, m.me.why = true, "quit"
    self:Finish()
end

-- Back to Peg'gul's menu (a roll still being played is left first).
function Group:ToMenu()
    local m = self.match
    if m and not m.over then self:Quit() end
    local win = ns.Window
    if win.frame and win.activeGame == self then
        win:OpenGame("pegcraft")          -- (leaving puts the roll away: see Group:Leave)
        local M = AP.Module
        if M and M.overlay then M.overlay:Show("menu") end
    else
        self:Dispose()
    end
end

function Group:Dispose()
    -- your place, once everyone has finished or gone (Records.lua)
    if self.match then AP.Records.GroupLeft(self.match, self:Standings()) end
    self.match = nil
    if self.ticker then self.ticker:Hide() end
    if self.view then self:ClearView() end
    local M = AP.Module
    if M and M.game and M.MenuBoard then ns.SafeCall("Group", M.MenuBoard, M) else Game.Resize(1) end
end

-- Arcade hooks ---------------------------------------------------------------------

function Group:Enter()
    if not self.match then
        C_Timer.After(0, function() if ns.Window.activeGame == self and not self.match then ns.Window:OpenGame("pegcraft") end end)
        return
    end
    ns.Window:ShowButtons(false, false, false)
end
function Group:Leave()
    if self.match and self.match.over then self:Dispose() end
end
function Group:Pause() end
function Group:RefreshTexts() end

-- The standings ----------------------------------------------------------------------

local function Ahead(a, b)
    if a.score ~= b.score then return a.score > b.score end
    if a.clock ~= b.clock then return a.clock > b.clock end
    return a.name < b.name
end

-- The rows in three runs: the finished, ranked; those still going, by score; those gone.
function Group:Standings()
    local m = self.match
    local done, going, gone = {}, {}, {}
    for _, row in pairs(m.rows) do
        if row.state == "q" or row.quiet then gone[#gone + 1] = row
        elseif FINISHED[row.state] then done[#done + 1] = row
        else going[#going + 1] = row end
    end
    table.sort(done, Ahead)
    table.sort(going, Ahead)
    table.sort(gone, Ahead)
    return done, going, gone
end

-- Your place among the finished (nil until you have finished).
function Group:Place(done)
    for i, row in ipairs(done) do if row.me then return i end end
end

------------------------------------------------------------------------------------
-- The screen
------------------------------------------------------------------------------------

local Place = Media.Place
local Gradient = Media.Gradient
local Ring = AP.K.Ring
local BOARD_X = D.SIDE + Game.DUEL_W + D.GAP       -- the leaderboard, where a duel's second board sits

function Group:BuildLedger(root)
    local W, H = Game.DUEL_W, Game.DUEL_H
    local b = {}
    local f = CreateFrame("Frame", nil, root)
    f:SetSize(W, H)
    f:SetPoint("TOPLEFT", root, "TOPLEFT", BOARD_X, -D.PANEL_Y)
    b.frame = f
    local back = f:CreateTexture(nil, "BACKGROUND", nil, 0)
    back:SetAllPoints()
    local marble = "Interface\\FrameGeneral\\UI-Background-Marble"
    if not GetFileIDFromPath or GetFileIDFromPath(marble) then
        back:SetTexture(marble, "REPEAT", "REPEAT")
        back:SetHorizTile(true); back:SetVertTile(true)
    else
        back:SetColorTexture(0.04, 0.04, 0.045, 1)
    end
    local shade = f:CreateTexture(nil, "BACKGROUND", nil, 1)
    shade:SetAllPoints()
    shade:SetColorTexture(0, 0, 0, 0.45)
    ns.Table.InsideFrame(f, -3, 3, 3, -3)
    b.title = f:CreateFontString(nil, "OVERLAY")
    b.title:SetFontObject(Media.Font(18, "gold"))
    b.title:SetPoint("TOP", f, "TOP", 0, -10)
    b.title:SetText(L.AP_GROUP_NAME)
    b.sub = f:CreateFontString(nil, "OVERLAY")
    b.sub:SetFontObject(Media.Font(10, "gray"))
    b.sub:SetPoint("TOP", b.title, "BOTTOM", 0, -3)
    local SetClassIcon, MASTER_INFO = AP.K.SetClassIcon, AP.K.MASTERS
    b.rows = {}
    for i = 1, G.ROWS do
        local y = -48 - (i - 1) * G.ROW_H
        local r = {}
        r.bar = f:CreateTexture(nil, "ARTWORK", nil, 0)
        r.bar:SetPoint("TOPLEFT", f, "TOPLEFT", 6, y + 1)
        r.bar:SetSize(W - 12, G.ROW_H)
        r.bar:SetColorTexture(1, 0.82, 0.3, 0.14)
        r.rank = f:CreateFontString(nil, "OVERLAY")
        r.rank:SetFontObject(Media.Font(12, "white"))
        r.rank:SetJustifyH("RIGHT")
        r.rank:SetWidth(22)
        r.rank:SetPoint("TOPLEFT", f, "TOPLEFT", 4, y - 2)
        r.icon = f:CreateTexture(nil, "ARTWORK", nil, 1)
        r.icon:SetSize(14, 14)
        r.icon:SetPoint("TOPLEFT", f, "TOPLEFT", 31, y - 1)
        r.name = f:CreateFontString(nil, "OVERLAY")
        r.name:SetFontObject(Media.Font(12, "white"))
        r.name:SetJustifyH("LEFT")
        r.name:SetWordWrap(false)
        r.name:SetWidth(132)
        r.name:SetPoint("TOPLEFT", f, "TOPLEFT", 50, y - 2)
        r.score = f:CreateFontString(nil, "OVERLAY")
        r.score:SetFontObject(Media.Font(12, "gold"))
        r.score:SetJustifyH("RIGHT")
        r.score:SetWidth(66)
        r.score:SetPoint("TOPRIGHT", f, "TOPLEFT", W - 66, y - 2)
        r.hover = Widgets.NumberHover(f, r.score)
        r.status = f:CreateFontString(nil, "OVERLAY")
        r.status:SetFontObject(Media.Font(9, "gray"))
        r.status:SetJustifyH("RIGHT")
        r.status:SetWidth(58)
        r.status:SetPoint("TOPRIGHT", f, "TOPLEFT", W - 8, y - 4)
        -- a run's heading, across the row
        r.head = f:CreateFontString(nil, "OVERLAY")
        r.head:SetFontObject(Media.Font(10, "gray"))
        r.head:SetPoint("TOPLEFT", f, "TOPLEFT", 12, y - 5)
        r.all = { r.bar, r.rank, r.icon, r.name, r.score, r.status, r.head, r.hover }
        for _, t in ipairs(r.all) do t:Hide() end
        b.rows[i] = r
    end
    b.more = f:CreateFontString(nil, "OVERLAY")
    b.more:SetFontObject(Media.Font(10, "gray"))
    b.more:SetPoint("BOTTOM", f, "BOTTOM", 0, 6)
    b.SetIcon = function(r, master) SetClassIcon(r.icon, MASTER_INFO[master] or MASTER_INFO.pyromancer, 0.04) end
    return b
end

local function StatusOf(row)
    if row.quiet then return L.AP_GROUP_QUIET end
    if row.state == "q" then return L.AP_GROUP_LEFT end
    if row.state == "c" then return L.AP_GROUP_CHOOSING end
    if row.state == "t" then return L.AP_DUEL_OUT_OF_TIME end
    if row.state == "o" then return L.AP_GROUP_TIME_LEFT:format(row.clock) end
    return L.AP_GROUP_ORBS_LEFT:format(row.orbs)
end

-- The leaderboard, laid out afresh from the rows (only when a standing has changed).
function Group:PaintLedger()
    local m, b = self.match, self.ledger
    local done, going, gone = self:Standings()
    local lines, n = b.rows, 0
    local total = #done + #going + #gone
    local function Head(text)
        if n >= G.ROWS then return end
        n = n + 1
        local r = lines[n]
        for _, t in ipairs(r.all) do t:Hide() end
        r.head:SetText(text)
        r.head:Show()
    end
    local function Line(row, rank)
        if n >= G.ROWS then return end
        n = n + 1
        local r = lines[n]
        for _, t in ipairs(r.all) do t:Hide() end
        r.rank:SetText(rank or "")
        if rank == 1 then r.rank:SetTextColor(GOLD[1], GOLD[2], GOLD[3]) else r.rank:SetTextColor(1, 1, 1) end
        b.SetIcon(r, row.master)
        r.icon:SetDesaturated(row.state == "c" or row.state == "q" or row.quiet or false)
        r.name:SetText(row.tier and ns.Cosmetics.Colored(row.name, row.tier) or row.name)
        r.name:SetAlpha((row.state == "q" or row.quiet) and 0.5 or 1)
        r.score:SetText(Short(row.score))
        r.hover.Set(row.score, 1e4)
        r.hover:Show()
        r.status:SetText(StatusOf(row))
        r.bar:SetShown(row.me or false)
        r.rank:Show(); r.icon:Show(); r.name:Show(); r.score:Show(); r.status:Show()
    end
    if #done > 0 then Head(L.AP_GROUP_FINISHED) end
    for i, row in ipairs(done) do Line(row, i) end
    if #going > 0 then Head(L.AP_GROUP_GOING) end
    for _, row in ipairs(going) do Line(row) end
    if #gone > 0 then Head(L.AP_GROUP_GONE) end
    for _, row in ipairs(gone) do Line(row) end
    for i = n + 1, G.ROWS do for _, t in ipairs(lines[i].all) do t:Hide() end end
    local shown = n - (#done > 0 and 1 or 0) - (#going > 0 and 1 or 0) - (#gone > 0 and 1 or 0)
    b.more:SetText(total > shown and L.AP_GROUP_MORE:format(total - shown) or "")
    self.foot.count:SetText(L.AP_GROUP_COUNT:format(#done, #going))
    -- your place, over the leaderboard and on your result
    local place = self:Place(done)
    self.top.place:SetText(place and L.AP_GROUP_PLACE:format(place, #done) or "")
    if m.over and self.result.frame:IsShown() then
        local r = self.result
        if m.me.why == "quit" then r.place:SetText("")
        elseif #going > 0 then r.place:SetText(L.AP_GROUP_PLACE_SO_FAR:format(place or 0, #done, #going))
        else r.place:SetText(L.AP_GROUP_PLACE_FINAL:format(place or 0, #done)) end
        r.share:SetShown(m.organizer and #done > 0 and Channel() ~= nil)
    end
    m.dirty = false
end

-- The strip over the boards: your orbs in a medallion, your clock and score; your place on the right.
function Group:BuildTop(root)
    local t = {}
    t.ring = root:CreateTexture(nil, "ARTWORK", nil, 2)
    Ring(t.ring)
    t.ring:SetSize(34, 34)
    t.ring:SetPoint("CENTER", root, "TOPLEFT", 26, -23)
    t.disc = root:CreateTexture(nil, "ARTWORK", nil, 1)
    t.disc:SetTexture(Media.Tex("dot"))
    t.disc:SetVertexColor(0.02, 0.015, 0.03, 1)
    t.disc:SetSize(30, 30)
    t.disc:SetPoint("CENTER", t.ring)
    t.orbs = root:CreateFontString(nil, "OVERLAY")
    t.orbs:SetFontObject(Media.Font(15, "white"))
    t.orbs:SetPoint("CENTER", t.ring, "CENTER", 0, 0)
    t.clock = root:CreateFontString(nil, "OVERLAY")
    t.clock:SetFontObject(Media.Font(16, "white"))
    t.clock:SetPoint("LEFT", t.ring, "RIGHT", 8, 6)
    t.clockLabel = root:CreateFontString(nil, "OVERLAY")
    t.clockLabel:SetFontObject(Media.Font(9, "gray"))
    t.clockLabel:SetPoint("TOPLEFT", t.clock, "BOTTOMLEFT", 0, -1)
    t.score = root:CreateFontString(nil, "OVERLAY")
    t.score:SetFontObject(Media.Font(20, "gold"))
    t.score:SetPoint("RIGHT", root, "TOPLEFT", D.SIDE + Game.DUEL_W, -23)
    t.hover = Widgets.NumberHover(root, t.score)
    t.place = root:CreateFontString(nil, "OVERLAY")
    t.place:SetFontObject(Media.Font(14, "gold"))
    t.place:SetPoint("CENTER", root, "TOPLEFT", BOARD_X + Game.DUEL_W / 2, -23)
    return t
end

-- The strip under the boards: your name and class; the count under the leaderboard, and Leave.
function Group:BuildFoot(root)
    local f = {}
    local y = -(D.FOOT_Y + D.FOOT_H / 2)
    f.name = root:CreateFontString(nil, "OVERLAY")
    f.name:SetFontObject(Media.Font(17, "gold"))
    f.name:SetPoint("CENTER", root, "TOPLEFT", D.SIDE + Game.DUEL_W / 2, y + 6)
    f.master = root:CreateFontString(nil, "OVERLAY")
    f.master:SetFontObject(Media.Font(10, "gray"))
    f.master:SetPoint("TOP", f.name, "BOTTOM", 0, -1)
    f.count = root:CreateFontString(nil, "OVERLAY")
    f.count:SetFontObject(Media.Font(12, "white"))
    f.count:SetPoint("CENTER", root, "TOPLEFT", BOARD_X + Game.DUEL_W / 2 - 30, y)
    f.leave = Widgets.Button(root, 70, 18, "AP_GROUP_LEAVE", function() ns.Popup("PEGCRAFT_GROUP_LEAVE") end, 10)
    f.leave:SetPoint("BOTTOMRIGHT", root, "TOPLEFT", Duel.wide - 4, -(D.FOOT_Y + D.FOOT_H - 2))
    return f
end

-- Your end, over your board: how it ended, your score, your place (kept up to date), the buttons.
function Group:BuildResult(root)
    local r = {}
    local f = CreateFrame("Frame", nil, root)
    f:SetSize(Game.DUEL_W, Game.DUEL_H)
    f:SetPoint("TOPLEFT", root, "TOPLEFT", D.SIDE, -D.PANEL_Y)
    f:SetFrameLevel(root:GetFrameLevel() + 60)
    f:EnableMouse(true)
    f:Hide()
    r.frame = f
    local dim = f:CreateTexture(nil, "BACKGROUND")
    dim:SetAllPoints()
    dim:SetColorTexture(0.01, 0.01, 0.03, 0.7)
    local cx, cy = Game.DUEL_W / 2, Game.DUEL_H * 0.4
    r.glow = f:CreateTexture(nil, "BACKGROUND", nil, 2)
    r.glow:SetTexture(Media.Tex("glow"))
    r.glow:SetBlendMode("ADD")
    r.glow:SetSize(380, 200)
    r.glow:SetPoint("CENTER", f, "TOPLEFT", cx, -cy)
    r.title = f:CreateFontString(nil, "OVERLAY")
    r.title:SetFontObject(Media.Font(30, "gold"))
    r.title:SetPoint("CENTER", f, "TOPLEFT", cx, -(cy - 40))
    r.score = f:CreateFontString(nil, "OVERLAY")
    r.score:SetFontObject(Media.Font(22, "white"))
    r.score:SetPoint("TOP", r.title, "BOTTOM", 0, -10)
    r.hover = Widgets.NumberHover(f, r.score)
    r.place = f:CreateFontString(nil, "OVERLAY")
    r.place:SetFontObject(Media.Font(13, "white"))
    r.place:SetWidth(Game.DUEL_W - 24)
    r.place:SetPoint("TOP", r.score, "BOTTOM", 0, -8)
    r.menu = Widgets.Button(f, 120, 24, "MENU", function() Group:ToMenu() end)
    r.menu:SetPoint("TOP", f, "TOPLEFT", cx, -(cy + 64))
    r.share = Widgets.Button(f, 120, 24, "AP_DUEL_SHARE", function() Group:Share() end)
    r.share:SetPoint("TOP", r.menu, "BOTTOM", 0, -6)
    r.share:Hide()
    return r
end

function Group:BuildCount(root)
    local c = Duel.BuildCount(self, root)
    c.number:ClearAllPoints()
    c.number:SetPoint("CENTER", root, "TOPLEFT", D.SIDE + Game.DUEL_W / 2, -(D.PANEL_Y + Game.DUEL_H * 0.4))
    return c
end

function Group:Build(container)
    local root = CreateFrame("Frame", nil, container)
    root:SetAllPoints()
    self.root = root
    local Table = ns.Table
    local w, total = Duel.wide, D.FOOT_Y + D.FOOT_H
    local function Wood(x, y, ww, hh, side)
        local t = root:CreateTexture(nil, "BACKGROUND", nil, -2)
        t:SetPoint("TOPLEFT", root, "TOPLEFT", x, -y)
        t:SetSize(ww, hh)
        if Table and Table.Desk then Table.Desk(t, ww, hh, side and nil or 0.4, side) else t:SetColorTexture(0.16, 0.11, 0.07, 1) end
    end
    Wood(0, 0, w, D.PANEL_Y)
    Wood(0, D.PANEL_Y + Game.DUEL_H, w, total - D.PANEL_Y - Game.DUEL_H)
    Wood(0, D.PANEL_Y, D.SIDE, Game.DUEL_H, "LEFT")
    Wood(D.SIDE + Game.DUEL_W, D.PANEL_Y, D.GAP, Game.DUEL_H, "LEFT")
    Wood(w - D.SIDE, D.PANEL_Y, D.SIDE, Game.DUEL_H, "RIGHT")
    for _, x in ipairs({ D.SIDE, BOARD_X }) do
        local pit = root:CreateTexture(nil, "BACKGROUND", nil, -1)
        pit:SetColorTexture(0, 0, 0, 0.6)
        pit:SetPoint("TOPLEFT", root, "TOPLEFT", x - 3, -(D.PANEL_Y - 3))
        pit:SetSize(Game.DUEL_W + 6, Game.DUEL_H + 6)
    end
    self.panels = { [ME] = self:BuildPanel(root, ME) }
    self.ledger = self:BuildLedger(root)
    self.top = self:BuildTop(root)
    self.foot = self:BuildFoot(root)
    self.result = self:BuildResult(root)
    self.count = self:BuildCount(root)
    self.picker = self:BuildPick(root)
    self.picker.hint:SetText(L.AP_GROUP_PICK_HINT)
    ns.Window.PassRightClicks(root)
end

function Group:ResetView()
    local m = self.match
    if not (m and self.root) then return end
    self.view = true
    self.result.frame:Hide()
    self.count.shown = nil
    self.count.order:SetText(L.AP_GROUP_SAME_BOARD)
    local p, me = self.panels[ME], m.me
    self:ReleaseAll(p)
    p.version = nil
    p.appearFrom = D.INTRO
    local c = ORB_COLOR[me.master] or ORB_COLOR.pyromancer
    p.loaded:SetVertexColor(c[1], c[2], c[3])
    p.orbColor = c
    self:ShowPegs(p, me)
    self.foot.name:SetText(me.tier and ns.Cosmetics.Colored(me.name, me.tier) or me.name)
    local key = "AP_" .. me.master:upper()
    self.foot.master:SetText(L[key] ~= key and L[key] or "")
    self.foot.leave:Show()
    local bkey = "AP_DUEL_BOARD_" .. (m.board or ""):upper()
    self.ledger.sub:SetText(L.AP_GROUP_CALLED:format(ShortName(m.leader), L[bkey] ~= bkey and L[bkey] or ""))
    self.picker.shown = nil
    self:PaintPick()
    m.dirty = true
    self:Render(0)
end

function Group:ClearView()
    self.view = nil
    if not self.panels then return end
    self:ReleaseAll(self.panels[ME])
    self.result.frame:Hide()
    self.count.frame:Hide()
    self.picker.frame:Hide()
end

-- The class tiles as your pick stands.
function Group:PaintPick()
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
    k.status:SetText(L.AP_GROUP_PICK_LINE)
    k.hint:SetShown(not me.confirmed)
end

-- Your board fades in as it comes out.
function Group:RenderIntro()
    local m = self.match
    local k = m.phase == "CLASS" and 0 or EaseOut(m.t / D.INTRO)
    self.panels[ME].frame:SetAlpha(k)
    self.foot.name:SetAlpha(k); self.foot.master:SetAlpha(k)
end

function Group:RenderCount()
    local m, c = self.match, self.count
    local t = m.t - D.INTRO - D.APPEAR
    if m.over or m.phase ~= "INTRO" or t < 0 or t >= D.COUNT then c.frame:Hide(); return end
    local n = D.COUNT - math.floor(t)
    local f = t % 1
    if c.shown ~= n then
        c.shown = n
        c.number:SetText(n)
        if not Muted() then Media.Play("pegs/sounds/fid_knock" .. (n % 3 + 1)) end
    end
    c.number:SetAlpha(f < 0.1 and f / 0.1 or (f < 0.7 and 1 or math.max(0, 1 - (f - 0.7) / 0.3)))
    c.order:SetAlpha(Clamp(t / 0.2, 0, 1) * (t > D.COUNT - 0.3 and (D.COUNT - t) / 0.3 or 1))
    c.frame:Show()
end

function Group:RenderTop()
    local m, t = self.match, self.top
    local me, g = m.me, m.me.game
    t.orbs:SetText(g.orbs or 0)
    t.clock:SetText(me.done and (me.why == "time" and "0.000" or "-") or ("%.3f"):format(me.clock))
    if me.clock <= 5 and not me.done then t.clock:SetTextColor(1, 0.25, 0.2)
    elseif m.phase == "PLAY" and not m.over then t.clock:SetTextColor(1, 1, 1)
    else t.clock:SetTextColor(0.55, 0.55, 0.55) end
    t.clockLabel:SetText(me.done and (me.why == "time" and L.AP_DUEL_OUT_OF_TIME or L.AP_DUEL_OUT_OF_ORBS) or L.AP_DUEL_CLOCK)
    local score = g.score + ((me.busy and g.state == "FLYING" and g.shotChips) or 0)
    if t.shown ~= score then t.shown = score; t.score:SetText(Short(score)); t.hover.Set(score, 1e4) end
end

function Group:Render(dt)
    local m = self.match
    if not (m and self.view and self.panels) then return end
    local now = GetTime()
    if m.phase == "CLASS" or m.t <= D.INTRO + 0.3 then self:RenderIntro() end
    self:RenderPick()
    self:RenderCount()
    self:RenderPanel(self.panels[ME], m.me, dt, now)
    self:RenderTop()
    if m.dirty then self:PaintLedger() end
    local r = self.result
    if r.frame:IsShown() and r.t then
        r.t = r.t + dt
        r.frame:SetAlpha(EaseOut(r.t / 0.4))
        r.title:SetScale(1 + 0.5 * (1 - EaseOut(r.t / 0.3)))
        r.glow:SetAlpha(0.45 + 0.1 * math.sin(r.t * 2))
    end
end

function Group:OnUpdate(dt)
    ns.SafeCall("Group", Group.Render, Group, dt)
end

function Group:ShowResult()
    local m = self.match
    if not (self.result and self.view) then return end
    local r, me = self.result, m.me
    local title, color = L.AP_GROUP_DONE, GOLD
    if me.why == "time" then title, color = L.AP_DUEL_OUT_OF_TIME, WHITE
    elseif me.why == "quit" then title, color = L.AP_GROUP_YOU_LEFT, RED end
    r.title:SetText(title)
    r.title:SetTextColor(color[1], color[2], color[3])
    r.glow:SetVertexColor(color[1] * 0.6, color[2] * 0.6, color[3] * 0.6)
    r.score:SetText(ns.FormatNumber(math.floor(me.game.score)))
    r.hover.Set(math.floor(me.game.score))
    r.t = 0
    r.frame:SetAlpha(0)
    r.frame:Show()
    if me.why ~= "quit" then ns.EndScreen.Sting(true) end
    self.foot.leave:Hide()
    m.dirty = true
end

-- Sharing (the one who called it, only when they click): the top finishers to the party or raid.
function Group:ShareText()
    local m = self.match
    if not m then return end
    local done, going = self:Standings()
    if #done == 0 then return end
    local bkey = "AP_DUEL_BOARD_" .. (m.board or ""):upper()
    local text = L.AP_GROUP_SHARE:format(L[bkey] ~= bkey and L[bkey] or "")
    for i, row in ipairs(done) do
        if i > G.SHARE_TOP then break end
        local part = ("  %d. %s %s"):format(i, row.name, ns.FormatNumber(row.score))
        if #text + #part > 230 then break end
        text = text .. part
    end
    local count = #going > 0 and L.AP_GROUP_SHARE_COUNT_GOING:format(#done, #going) or L.AP_GROUP_SHARE_COUNT:format(#done)
    if #text + #count <= 255 then text = text .. count end
    return text
end

function Group:Share()
    local m = self.match
    local channel = Channel()
    local text = self:ShareText()
    if not (m and m.organizer and channel and text and SendChatMessage) then return end
    SendChatMessage(text, channel)
end
