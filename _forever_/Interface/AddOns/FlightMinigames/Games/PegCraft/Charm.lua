local _, ns = ...
-- A dangling charm: a sheet of pictures of it turning (FrugalDev's makecharm.py), hung on a short chain
-- and pushed about. Only the swing is the client's; it spins by flipping between the pictures. Its back
-- is its front, so a sheet is a half turn. One hangs off the board's plate (Fidget.lua) and one in the
-- cabinet (Trinkets.lua), so only the charm being looked at is ever loaded.
--
-- It sleeps once it has settled: nothing is moved until something pushes it. An epic or a legendary
-- keeps its glow breathing and its motes coming, nothing else.
--
-- It never touches the game, and draws on its own dice (see Fidget.lua's).

local AP = ns.PegCraft
local Media = ns.Media

local Charm = {}
AP.Charm = Charm

local Place = Media.Place
local seed = (time and time() or 1) % 2147483647 + 1
local function Random()
    seed = (seed * 16807) % 2147483647
    return seed / 2147483647
end

-- at scale 1: the chain (links, a link's picture and its drop), the charm's picture and how far its
-- middle hangs below the chain, a click's reach; its swing and its twist on the chain (spring, damping,
-- a flick's push), the widest swing; the shadow's offset and darkness, the flash as a gem comes round
local LINKS, LINK_SIZE, LINK_DROP, SIZE, HANG, GRAB = 3, 9, 6, 40, 16, 15
local SWING_W, SWING_Z, SWING_KICK, SWING_MAX = 6.2, 0.075, 2.6, 1.15
local TWIST_W, TWIST_Z, TWIST_KICK, TWIST_OFF = 2.2, 0.25, 12, 14
local SHADOW_X, SHADOW_Y, SHADOW = 3, 4, 0.34
local FLASH_SIZE, FLASH_TIME, FLASH_SPEED = 20, 0.28, 2
local MAX_MOTES = 14
local STAR = "Interface\\Cooldown\\star4"
Charm.GRAB = GRAB

-- the chain's tint, by the charm's metal
Charm.CHAIN = {
    copper = { 0.92, 0.62, 0.42 }, tin = { 0.76, 0.77, 0.75 }, bronze = { 0.86, 0.68, 0.4 }, silver = { 0.88, 0.9, 0.94 },
    iron = { 0.55, 0.56, 0.6 }, gold = { 1, 0.8, 0.42 }, mithril = { 0.8, 0.86, 0.95 }, truesilver = { 0.96, 0.94, 0.86 },
    thorium = { 0.6, 0.72, 0.7 }, arcanite = { 0.62, 0.6, 0.95 }, dark = { 0.38, 0.36, 0.44 },
}

-- What a charm does besides hang there.
--   halo   { r, g, b, size, alpha, pulse speed, flicker }   a glow behind it, at scale 1
--   motes  { r, g, b, every, speed (up is -), life, size, spread }
--   rays   { r, g, b, size, alpha }                         a slow star turning behind it
Charm.FX = {
    scarab_brooch = { halo = { 0.3, 0.45, 1, 44, 0.35, 1.2 } },
    drake_fang = { halo = { 1, 0.2, 0.15, 36, 0.3, 1.6 } },
    onyxia_blood = { halo = { 0.9, 0.08, 0.08, 46, 0.45, 1.8 }, motes = { 0.9, 0.1, 0.1, 1.4, 22, 1.3, 4, 3 } },
    pure_flame = { halo = { 1, 0.5, 0.1, 54, 0.6, 3, 0.25 }, motes = { 1, 0.6, 0.15, 0.3, -24, 1, 4, 7 } },
    ephemeral_power = { halo = { 0.55, 0.25, 1, 54, 0.6, 1.5 }, motes = { 0.75, 0.5, 1, 0.5, -14, 1.3, 4, 12 } },
    alchemists_stone = { halo = { 1, 0.15, 0.2, 44, 0.4, 1.1 } },
    metamorphosis = { halo = { 0.55, 0.2, 1, 48, 0.55, 0.9 }, motes = { 0.75, 0.45, 1, 0.8, -12, 1.5, 3, 10 } },
    eye_of_moam = { halo = { 0.2, 0.6, 1, 46, 0.5, 0.8 } },
    marlis_eye = { halo = { 0.4, 1, 0.2, 46, 0.45, 0.8 } },
    heart_of_noxxion = { halo = { 0.3, 0.9, 0.25, 46, 0.45, 2.2 }, motes = { 0.5, 1, 0.3, 0.9, -10, 1.4, 3, 12 } },
    earthstrike = { halo = { 0.2, 0.9, 0.5, 40, 0.3, 1.3 }, motes = { 0.5, 1, 0.65, 1.1, 18, 0.9, 3, 12 } },
    swarmguard = { halo = { 1, 0.65, 0.15, 44, 0.4, 1.4 } },
    neltharions_tear = { halo = { 0.5, 0.15, 0.9, 60, 0.7, 0.9 }, motes = { 0.6, 0.3, 1, 0.3, -18, 1.5, 5, 10 } },
    eye_of_cthun = { halo = { 0.9, 0.15, 0.3, 62, 0.7, 1.7, 0.1 }, motes = { 0.75, 0.2, 0.9, 0.35, -14, 1.4, 4, 14 } },
    kiss_of_the_spider = { halo = { 0.35, 0.9, 0.1, 56, 0.55, 1.1 }, motes = { 0.55, 1, 0.15, 0.4, 26, 1.2, 4, 8 } },
    sapphirons_essence = { halo = { 0.3, 0.6, 1, 62, 0.7, 1 }, motes = { 0.7, 0.9, 1, 0.22, 16, 1.7, 4, 16 } },
    mark_of_the_champion = { halo = { 1, 0.8, 0.35, 62, 0.65, 1 }, motes = { 1, 0.9, 0.5, 0.3, -16, 1.5, 4, 16 }, rays = { 1, 0.85, 0.45, 84, 0.5 } },
}

local Rig = {}
Rig.__index = Rig

-- A charm hanging from (x, y) on `parent`, measured from its top left, `scale` times its board size.
function Charm.New(parent, x, y, scale)
    local r = setmetatable({ parent = parent, ax = x, ay = y, k = scale or 1, links = {}, turn = 0, age = 0, motes = {}, free = {},
        swing = { x = 0, v = 0 }, twist = { x = 0, v = 0 } }, Rig)
    local k = r.k
    local function Piece(sub, size, art)
        local t = parent:CreateTexture(nil, "ARTWORK", nil, sub)
        if art then t:SetTexture(art, nil, nil, "TRILINEAR") end
        t:SetSize(size * k, size * k)
        t:Hide()
        return t
    end
    r.rays = Piece(-1, 10, STAR)
    r.rays:SetBlendMode("ADD")
    r.halo = Piece(0, 10, Media.Tex("glow"))
    r.halo:SetBlendMode("ADD")
    r.shadow = Piece(1, SIZE)
    r.shadow:SetVertexColor(0, 0, 0)
    r.shadow:SetAlpha(SHADOW)
    for i = 1, LINKS do
        local link = Piece(2, LINK_SIZE, Media.Tex("pegs/charm_link"))
        -- every other link is edge on, as a real chain's are
        if i % 2 == 1 then link:SetTexCoord(0, 0.5, 0, 1) else link:SetTexCoord(0.5, 1, 0, 1) end
        r.links[i] = link
    end
    r.tex = Piece(3, SIZE)
    r.flash = Piece(4, FLASH_SIZE, STAR)
    r.flash:SetBlendMode("ADD")
    r:Draw()
    return r
end

-- Hang a charm (an entry of Trinkets.BY_ID), or none. Its art is only asked for now.
function Rig:Set(item)
    if item == self.item then return end
    self.item = item
    local on = item ~= nil
    self.tex:SetShown(on)
    self.shadow:SetShown(on)
    for _, link in ipairs(self.links) do link:SetShown(on) end
    self.halo:Hide()
    self.rays:Hide()
    self.fx = nil
    if not on then
        self:Rest()
        return
    end
    local art = Media.Tex("pegs/charms/" .. item.key)
    self.tex:SetTexture(art, nil, nil, "TRILINEAR")
    self.shadow:SetTexture(art, nil, nil, "TRILINEAR")
    self.frames = item.frames
    self.rows = item.frames / 4
    self.frame = nil
    local tint = Charm.CHAIN[item.metal] or Charm.CHAIN.silver
    for _, link in ipairs(self.links) do link:SetVertexColor(tint[1], tint[2], tint[3]) end
    local fx = Charm.FX[item.key]
    self.fx = fx
    self.nextMote = 0
    if fx and fx.halo then
        local h = fx.halo
        self.halo:SetVertexColor(h[1], h[2], h[3])
        self.halo:SetSize(h[4] * self.k, h[4] * self.k)
        self.halo:Show()
    end
    if fx and fx.rays then
        local h = fx.rays
        self.rays:SetVertexColor(h[1], h[2], h[3])
        self.rays:SetSize(h[4] * self.k, h[4] * self.k)
        self.rays:SetAlpha(h[5])
        self.rays:Show()
    end
    self:Rest()
end

function Rig:Draw()
    local a, k = self.swing.x, self.k
    local x, y = self.ax, self.ay
    -- the chain leans less near its top, so it bends a little as the charm swings
    for i = 1, LINKS do
        local lean = a * (0.6 + 0.4 * i / LINKS)
        local sx, sy = math.sin(lean) * LINK_DROP * k / 2, math.cos(lean) * LINK_DROP * k / 2
        x, y = x + sx, y + sy
        Place(self.links[i], x, y)
        self.links[i]:SetRotation(lean)
        x, y = x + sx, y + sy
    end
    x, y = x + math.sin(a) * HANG * k, y + math.cos(a) * HANG * k
    self.x, self.y = x, y
    if not self.item then return end
    local frames = self.frames
    local frame = math.floor(self.twist.x / math.pi * frames + 0.5) % frames
    if frame ~= self.frame then
        self.frame = frame
        local e, f = 1 / 4, 1 / self.rows
        local l, t = (frame % 4) * e, math.floor(frame / 4) * f
        self.tex:SetTexCoord(l, l + e, t, t + f)
        self.shadow:SetTexCoord(l, l + e, t, t + f)
    end
    Place(self.tex, x, y)
    Place(self.shadow, x + SHADOW_X * k, y + SHADOW_Y * k)
    self.tex:SetRotation(a)
    self.shadow:SetRotation(a)
    if self.flashAt then Place(self.flash, x, y) end
    if self.fx then
        if self.fx.halo then Place(self.halo, x, y) end
        if self.fx.rays then Place(self.rays, x, y) end
    end
end

-- Over it, at a point measured as its hanging point is?
function Rig:Over(cx, cy)
    if not (self.item and cx) then return false end
    local reach = GRAB * self.k
    return (cx - self.x) ^ 2 + (cy - self.y) ^ 2 <= reach * reach
end

-- `dir` the way it swings (a sign), `power` a share of a flick
function Rig:Nudge(dir, power)
    if not self.item then return end
    self.swing.v = self.swing.v + dir * power * SWING_KICK
    self.twist.v = self.twist.v + dir * power * TWIST_KICK
    self.awake = true
end

function Rig:Flash()
    -- a plain metal charm has no stone to catch the light
    if not self.item or self.item.rarity == "common" then return end
    self.flashAt = 0
    self.flash:SetSize(1, 1)
    self.flash:SetAlpha(0)
    Place(self.flash, self.x, self.y)
    self.flash:Show()
end

-- A flick `off` pixels from its middle: away from the finger, spinning harder the further out
function Rig:Flick(off)
    if not self.item then return end
    local dir = off > 0 and -1 or 1
    self:Nudge(dir, 1)
    self.twist.v = self.twist.v + dir * math.abs(off) / (GRAB * self.k) * TWIST_OFF
    self:Flash()
end

-- Straight back to hanging still, its motes gone.
function Rig:Rest()
    self.swing.x, self.swing.v, self.twist.x, self.twist.v, self.turn = 0, 0, 0, 0, 0
    self.awake, self.flashAt, self.over = nil, nil, nil
    self.flash:Hide()
    for i = #self.motes, 1, -1 do
        self.motes[i].tex:Hide()
        self.free[#self.free + 1] = self.motes[i].tex
        self.motes[i] = nil
    end
    self:Draw()
end

-- A hand at (cx, cy) brushing past pushes it along, once as it arrives.
function Rig:Hover(cx, cy, power)
    local over = self:Over(cx, cy)
    if over and not self.over then self:Nudge(cx < self.x and 1 or -1, power) end
    self.over = over
end

function Rig:UpdateMotes(dt, m)
    self.nextMote = self.nextMote - dt
    if self.nextMote <= 0 and #self.motes < MAX_MOTES then
        self.nextMote = m[4] * (0.6 + 0.8 * Random())
        local t = table.remove(self.free)
        if not t then
            t = self.parent:CreateTexture(nil, "ARTWORK", nil, 5)
            t:SetTexture(Media.Tex("glow"))
            t:SetBlendMode("ADD")
        end
        t:SetVertexColor(m[1], m[2], m[3])
        local size = m[7] * self.k * (0.7 + 0.6 * Random())
        t:SetSize(size, size)
        t:SetAlpha(0)
        t:Show()
        self.motes[#self.motes + 1] = { tex = t, age = 0, life = m[6] * (0.7 + 0.6 * Random()),
            x = self.x + (Random() - 0.5) * 2 * m[8] * self.k, y = self.y + (Random() - 0.5) * 2 * m[8] * self.k,
            vx = (Random() - 0.5) * 8 * self.k, vy = m[5] * self.k }
    end
    local i = 1
    while i <= #self.motes do
        local p = self.motes[i]
        p.age = p.age + dt
        local q = p.age / p.life
        if q >= 1 then
            p.tex:Hide()
            self.free[#self.free + 1] = p.tex
            self.motes[i] = self.motes[#self.motes]
            self.motes[#self.motes] = nil
        else
            p.x, p.y = p.x + p.vx * dt, p.y + p.vy * dt
            Place(p.tex, p.x, p.y)
            p.tex:SetAlpha(math.sin(q * math.pi))
            i = i + 1
        end
    end
end

function Rig:Update(dt)
    if not self.item then return end
    local fx = self.fx
    if fx then
        self.age = self.age + dt
        if fx.halo then
            local h = fx.halo
            local a = h[5] * (0.78 + 0.22 * math.sin(self.age * h[6]))
            if h[7] then a = a * (1 - h[7] * Random()) end
            self.halo:SetAlpha(a)
        end
        if fx.rays then self.rays:SetRotation(self.age * 0.3) end
        if fx.motes then self:UpdateMotes(dt, fx.motes) end
    end
    if not self.awake then return end
    local s, w = self.swing, self.twist
    local h = math.min(dt, 0.05)
    s.v = s.v + (-SWING_W * SWING_W * s.x - 2 * SWING_Z * SWING_W * s.v) * h
    s.x = s.x + s.v * h
    w.v = w.v + (-TWIST_W * TWIST_W * w.x - 2 * TWIST_Z * TWIST_W * w.v) * h
    w.x = w.x + w.v * h
    if math.abs(s.x) > SWING_MAX then
        s.x = s.x > 0 and SWING_MAX or -SWING_MAX
        s.v = 0
    end
    -- the gem catches the light each time it comes round to face you
    local turn = math.floor(w.x / math.pi + 0.5)
    if turn ~= self.turn then
        self.turn = turn
        if math.abs(w.v) > FLASH_SPEED then self:Flash() end
    end
    if self.flashAt then
        self.flashAt = self.flashAt + dt
        local q = self.flashAt / FLASH_TIME
        if q >= 1 then
            self.flashAt = nil
            self.flash:Hide()
        else
            local size = FLASH_SIZE * self.k * math.sin(q * math.pi)
            self.flash:SetSize(size + 0.5, size + 0.5)
            self.flash:SetAlpha(math.sin(q * math.pi))
            self.flash:SetRotation(q * 1.4)
        end
    end
    if not self.flashAt and math.abs(s.x) + math.abs(s.v) < 0.01 and math.abs(w.x) + math.abs(w.v) < 0.06 then
        s.x, s.v, w.x, w.v, self.turn = 0, 0, 0, 0, 0
        self.awake = nil
    end
    self:Draw()
end
