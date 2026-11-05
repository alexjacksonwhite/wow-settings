local _, ns = ...

-- The end of a run, played out rather than shown: the board darkens, the title drops in on a
-- glow, the score counts up in soft clicks and lands with a coin, the lines under it rise in one
-- by one, a new record rings the level-up ding, and the buttons come last. A won run has gold
-- motes drifting up behind it. A click anywhere hurries it to the end; leaving fades it away.
-- The sounds are the classic client's own files (by FileDataID), its kits where a file is missing.

local Media = ns.Media

local EndScreen = {}
ns.EndScreen = EndScreen

local GOLD = { 1, 0.82, 0.3 }
local COLD = { 0.45, 0.55, 0.85 }

-- Sound ---------------------------------------------------------------------------

-- each: FileDataIDs tried in order, then kits, then one of ours
local SOUNDS = {
    win = { fdid = { 567431 }, kits = { "LEVELUP" } },               -- sound/interface/levelup
    -- a new record: the battleground's victory fanfare, in the player's own faction's voice
    record_alliance = { fdid = { 567408 }, kits = { "LEVELUP" } },   -- sound/interface/pvpvictoryalliancemono
    record_horde = { fdid = { 567495 }, kits = { "LEVELUP" } },      -- sound/interface/pvpvictoryhordemono
    -- a flawless GemWaves win: the flag-captured horn, the same way
    flawless_alliance = { fdid = { 567434 }, kits = { "IG_QUEST_LIST_COMPLETE" } },     -- sound/interface/pvpflagcapturedmono
    flawless_horde = { fdid = { 567423 }, kits = { "IG_QUEST_LIST_COMPLETE" } },        -- sound/interface/pvpflagcapturedhordemono
    lose = { fdid = { 567459 }, kits = { "IG_QUEST_FAILED" }, own = "sounds/gameover" },     -- sound/interface/igquestfailed
    tick = { kits = { "IG_MAINMENU_OPTION_CHECKBOX_ON" } },
    coin = { fdid = { 567428 }, kits = { "LOOT_WINDOW_COIN_SOUND" } },      -- sound/interface/lootcoinsmall
    land = { fdid = { 567413 }, kits = { "LOOT_WINDOW_COIN_SOUND" } },      -- sound/interface/lootcoinlarge
    medal = { fdid = { 567439 }, kits = { "IG_QUEST_LIST_COMPLETE" } },     -- sound/interface/iquestcomplete
    close = { fdid = { 567508 }, kits = { "IG_QUEST_LOG_CLOSE", "IG_MAINMENU_CLOSE" } },     -- sound/interface/iquestlogclosea
}

-- The faction's own version of a sound that has one.
local function Faction(name)
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    if issecretvalue and issecretvalue(faction) then faction = nil end
    return name .. (faction == "Horde" and "_horde" or "_alliance")
end

-- Plays one; true when `name` is one of them.
function EndScreen.Sound(name)
    local s = SOUNDS[name]
    if not s then return end
    if ns.db and ns.db.mute then return true end
    for _, id in ipairs(s.fdid or {}) do
        if PlaySoundFile(id, "SFX") then return true end
    end
    for _, kit in ipairs(s.kits or {}) do
        local id = SOUNDKIT and SOUNDKIT[kit]
        if id then PlaySound(id, "SFX") return true end
    end
    if s.own then Media.Play(s.own) end
    return true
end

-- The sting as the run ends: the level-up ding, or the quest-failed knell.
function EndScreen.Sting(won)
    EndScreen.Sound(won and "win" or "lose")
end

-- Timing ----------------------------------------------------------------------------

local DIM_IN = 0.5          -- the board darkening, when the overlay was not up already
local TITLE_AT, TITLE_FOR, TITLE_DROP = 0.1, 0.45, 22
local SCORE_AT = 0.5
local LINE_GAP, LINE_FOR, LINE_RISE = 0.24, 0.3, 10
local BUTTONS_FOR = 0.3
local TICK_GAP = 0.055      -- the count's clicks, at most this often
local FADE_OUT = 0.175

local function EaseOut(t) t = 1 - t; return 1 - t * t * t end
local function EaseBack(t)      -- out, with a small overshoot that settles
    local c = 1.6
    t = t - 1
    return 1 + (c + 1) * t * t * t + c * t * t
end
local function Clamp(t) return t < 0 and 0 or t > 1 and 1 or t end

-- How long a count of `n` takes: a few points snap, a big score runs on a little.
local function CountFor(n)
    if n <= 0 then return 0 end
    return math.min(1.4, 0.45 + math.log10(n + 1) * 0.16)
end

-- Effects -------------------------------------------------------------------------------

local function Glow(page)
    local t = page:CreateTexture(nil, "BACKGROUND", nil, 2)
    t:SetTexture(Media.Tex("glow"))
    t:SetBlendMode("ADD")
    t:SetAlpha(0)
    return t
end

-- Sparks thrown out from a point, falling a little as they fade; motes rising slowly behind a
-- won run. One pool of spark textures for both.
local function Particles(layer)
    local live, pool = {}, Media.Pool(function()
        local t = layer:CreateTexture(nil, "ARTWORK")
        t:SetTexture(Media.Tex("spark"))
        t:SetBlendMode("ADD")
        return t
    end, function(t) t:Hide() end)
    local P = {}
    function P.Add(x, y, vx, vy, life, size, color, gravity, mote)
        local t = pool.Acquire()
        t:SetSize(size, size)
        t:SetVertexColor(color[1], color[2], color[3])
        t:Show()
        live[#live + 1] = { t = t, x = x, y = y, vx = vx, vy = vy, age = 0, life = life, g = gravity or 0, mote = mote, size = size }
    end
    function P.Burst(x, y, n, color, speed)
        for _ = 1, n do
            local a = math.random() * math.pi * 2
            local v = (0.4 + math.random() * 0.6) * (speed or 140)
            P.Add(x, y, math.cos(a) * v, math.sin(a) * v + 30, 0.5 + math.random() * 0.5, 6 + math.random() * 8, color, -220)
        end
    end
    function P.Count(mote)
        local n = 0
        for _, p in ipairs(live) do if p.mote == mote then n = n + 1 end end
        return n
    end
    function P.Update(dt)
        for i = #live, 1, -1 do
            local p = live[i]
            p.age = p.age + dt
            if p.age >= p.life then
                pool.Release(p.t)
                table.remove(live, i)
            else
                p.vy = p.vy + p.g * dt
                p.x, p.y = p.x + p.vx * dt, p.y + p.vy * dt
                local k = p.age / p.life
                -- a mote breathes in and out; a spark is brightest as it is thrown
                local a = p.mote and math.sin(k * math.pi) * 0.7 or (1 - k)
                p.t:SetAlpha(a)
                p.t:ClearAllPoints()
                p.t:SetPoint("CENTER", layer, "BOTTOMLEFT", p.x, p.y)
            end
        end
    end
    function P.Clear()
        for i = #live, 1, -1 do pool.Release(live[i].t); live[i] = nil end
    end
    return P
end
EndScreen.Particles = Particles

-- Where a region's centre is, from the page's bottom left (nil while it has no place yet).
local function CentreOf(region, page)
    local x, y = region:GetCenter()
    local l, b = page:GetLeft(), page:GetBottom()
    if not (x and y and l and b) then return end
    return x - l, y - b
end
EndScreen.CentreOf = CentreOf
EndScreen.EaseOut, EndScreen.EaseBack, EndScreen.Clamp = EaseOut, EaseBack, Clamp

-- The screen ------------------------------------------------------------------------------

-- One end page's show. parts: title, score (a font string the count runs in, or nil), lines
-- (font strings under it, in order; empty ones are passed over; a line may be any region with
-- a GetText, and a line's `riseSound` plays as it rises), buttons. Call :Play(opts) at
-- the end of the page's refresh, once its texts are set:
--   won, record, medal, flawless (booleans; flawless rings the medal line with the flag horn); score (the number to count to) and format(n) (its text).
function EndScreen.New(overlay, page, parts)
    local self = setmetatable({ overlay = overlay, page = page, parts = parts }, { __index = EndScreen })
    page.fadeIn, page.fadeOut = false, FADE_OUT      -- (it comes in by its own steps)
    page.onLeave = function() EndScreen.Sound("close") end
    -- the effects sit under the page's text
    local layer = CreateFrame("Frame", nil, page)
    layer:SetAllPoints()
    layer:SetFrameLevel(page:GetFrameLevel())
    self.layer = layer
    self.titleGlow = Glow(page)
    self.scoreGlow = Glow(page)
    self.fx = Particles(layer)
    -- each moving text keeps the place it was given, to be moved about from
    self.home = {}
    -- a click hurries the show to its end
    page:EnableMouse(true)
    page:SetScript("OnMouseDown", function() self:Finish() end)
    page:HookScript("OnHide", function() self:Stop() end)
    return self
end

local function Home(self, region)
    local h = self.home[region]
    if not h then
        local point, rel, relPoint, x, y = region:GetPoint(1)
        if not point then return end
        h = { point, rel, relPoint, x, y }
        self.home[region] = h
    end
    return h
end

local function Offset(self, region, dy)
    local h = Home(self, region)
    if not h then return end
    region:ClearAllPoints()
    region:SetPoint(h[1], h[2], h[3], h[4], h[5] + dy)
end

function EndScreen:Play(opts)
    self:Stop()
    self.opts = opts
    local p = self.parts
    local overlay, page = self.overlay, self.page
    -- the steps, each at its time from the start
    local steps, at = {}, 0
    local function Step(time, fn) steps[#steps + 1] = { at = time, fn = fn } end

    -- the board darkens under it, when the overlay comes up fresh
    self.dimming = not overlay.frame:IsShown()

    local color = opts.won and GOLD or COLD
    p.title:SetAlpha(0)
    Offset(self, p.title, TITLE_DROP)
    self.titleGlow:SetVertexColor(color[1], color[2], color[3])

    at = SCORE_AT
    local countFor = 0
    if p.score then
        p.score:SetAlpha(0)
        countFor = CountFor(opts.score or 0)
        if opts.format then p.score:SetText(opts.format(0)) end
        Step(at, function() p.score:SetAlpha(1) end)
        at = at + countFor
        Step(at, function() self:Land() end)
        at = at + 0.2
    end
    self.countAt, self.countFor = SCORE_AT, countFor

    self.rising = {}
    for _, line in ipairs(p.lines or {}) do
        line:SetAlpha(0)
        local text = line:GetText()
        if text and text ~= "" then
            local start = at
            self.rising[#self.rising + 1] = { region = line, at = start }
            Offset(self, line, -LINE_RISE)
            if line == p.record and opts.record then
                Step(start, function() self:Record(line) end)
            elseif line == p.medal and opts.medal then
                Step(start, function() EndScreen.Sound(opts.flawless and Faction("flawless") or "medal") end)
            elseif line.riseSound then
                Step(start, function() EndScreen.Sound(line.riseSound) end)
            end
            at = at + LINE_GAP
        end
    end

    for _, b in ipairs(p.buttons or {}) do
        b:SetAlpha(0)
        b:EnableMouse(false)
    end
    self.buttonsAt = at + 0.1
    self.ends = self.buttonsAt + BUTTONS_FOR

    self.steps, self.t, self.lastTick, self.shown = steps, 0, -1, nil
    self.layer:SetScript("OnUpdate", function(_, dt) self:Update(dt) end)
    self:Update(0)
end

-- the count lands: its glow flares, a coin drops, a won run throws a few sparks
function EndScreen:Land()
    local p, o = self.parts, self.opts
    if o.format and p.score then p.score:SetText(o.format(o.score or 0)) end
    self.landT = self.t
    if (o.score or 0) > 0 then EndScreen.Sound("land") end
    local x, y = CentreOf(p.score, self.page)
    if x and o.won then self.fx.Burst(x, y, 14, GOLD, 120) end
end

function EndScreen:Record(line)
    EndScreen.Sound(Faction("record"))
    local x, y = CentreOf(line, self.page)
    if x then
        self.fx.Burst(x, y, 22, GOLD, 170)
        self.fx.Burst(x, y, 8, { 1, 1, 1 }, 90)
    end
    self.recordLine = line
end

function EndScreen:Update(dt)
    local t = self.t + dt
    self.t = t
    local p, o = self.parts, self.opts
    local overlay = self.overlay

    if self.dimming and not overlay.fading then
        overlay.frame:SetAlpha(Clamp(t / DIM_IN))
        if t >= DIM_IN then self.dimming = nil end
    end

    -- the title drops in and settles, its glow flaring behind it and easing down to a warmth
    local k = Clamp((t - TITLE_AT) / TITLE_FOR)
    p.title:SetAlpha(Clamp(k * 1.6))
    Offset(self, p.title, TITLE_DROP * (1 - (o.won and EaseBack(k) or EaseOut(k))))
    local glow = self.titleGlow
    if k > 0 then
        local w = (p.title:GetStringWidth() or 200) + 160
        glow:SetSize(w, 90)
        glow:ClearAllPoints()
        glow:SetPoint("CENTER", p.title, "CENTER", 0, 0)
        local flare = t - TITLE_AT
        local a = flare < 0.25 and flare / 0.25 or math.max(0.28, 1 - (flare - 0.25) * 1.4)
        if not o.won then a = a * 0.6 end
        glow:SetAlpha(a)
    end

    -- the count
    if p.score and o.format and self.countFor > 0 then
        local c = Clamp((t - self.countAt) / self.countFor)
        if c > 0 and c < 1 then
            local n = math.floor((o.score or 0) * EaseOut(c) + 0.5)
            if n ~= self.shown then
                self.shown = n
                p.score:SetText(o.format(n))
                if t - self.lastTick >= TICK_GAP then
                    self.lastTick = t
                    EndScreen.Sound("tick")
                end
            end
        end
    end
    -- the glow behind the score flares as it lands
    if self.landT and p.score then
        local s = t - self.landT
        local g = self.scoreGlow
        g:SetSize((p.score:GetStringWidth() or 100) + 120, 64)
        g:ClearAllPoints()
        g:SetPoint("CENTER", p.score, "CENTER")
        local color = o.won and GOLD or { 1, 1, 1 }
        g:SetVertexColor(color[1], color[2], color[3])
        g:SetAlpha(s < 0.08 and s / 0.08 * 0.9 or math.max(0, 0.9 - (s - 0.08) * 1.6))
    end

    -- the lines rise in one by one
    for _, r in ipairs(self.rising) do
        local q = Clamp((t - r.at) / LINE_FOR)
        r.region:SetAlpha(q)
        Offset(self, r.region, -LINE_RISE * (1 - EaseOut(q)))
    end
    -- a new record shimmers on
    if self.recordLine and t >= self.ends then
        self.recordLine:SetAlpha(0.8 + 0.2 * math.sin((t - self.ends) * 4))
    end

    -- the buttons come last
    local b = Clamp((t - self.buttonsAt) / BUTTONS_FOR)
    for _, button in ipairs(p.buttons or {}) do
        button:SetAlpha(b)
        if b > 0 and not button:IsMouseEnabled() then button:EnableMouse(true) end
    end

    -- the timed moments
    for i = #self.steps, 1, -1 do
        local s = self.steps[i]
        if t >= s.at then
            table.remove(self.steps, i)
            s.fn()
        end
    end

    -- a won run: motes drifting up from the foot of the page, a dozen or so at a time
    if o.won then
        local W, H = self.page:GetWidth() or 0, self.page:GetHeight() or 0
        self.moteT = (self.moteT or 0) + dt
        while self.moteT > 0.16 and W > 0 do
            self.moteT = self.moteT - 0.16
            if self.fx.Count(true) < 16 then
                self.fx.Add(math.random() * W, H * (0.05 + math.random() * 0.3), (math.random() - 0.5) * 14,
                    18 + math.random() * 22, 3 + math.random() * 2.5, 9 + math.random() * 9, GOLD, 0, true)
            end
        end
    end
    self.fx.Update(dt)
end

-- Hurry the show to its end: the count landed, every line in place, the buttons up. The
-- moments it skips past (the coin, the record's ding) still sound, once.
function EndScreen:Finish()
    if not self.opts or self.t >= self.ends then return end
    self.countFor = 0
    -- every timed part counts from its own start, so moving the clock on finishes them all
    self.t = self.ends
    self:Update(0)
end

function EndScreen:Stop()
    self.layer:SetScript("OnUpdate", nil)
    self.fx.Clear()
    self.titleGlow:SetAlpha(0)
    self.scoreGlow:SetAlpha(0)
    self.recordLine, self.landT, self.moteT = nil, nil, nil
    if self.dimming then self.overlay.frame:SetAlpha(1); self.dimming = nil end
    -- leave every part where and as it belongs
    for region, h in pairs(self.home) do
        region:ClearAllPoints()
        region:SetPoint(h[1], h[2], h[3], h[4], h[5])
        region:SetAlpha(1)
    end
    for _, b in ipairs(self.parts.buttons or {}) do
        b:SetAlpha(1)
        b:EnableMouse(true)
    end
    if self.opts and self.opts.format and self.parts.score then
        self.parts.score:SetText(self.opts.format(self.opts.score or 0))
    end
    if self.parts.score then self.parts.score:SetAlpha(1) end
    self.opts = nil
end
