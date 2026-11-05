local _, ns = ...
-- Peg'gul's mascot: each zone's board has a local creature looking out of the cannon's hub, its
-- 3D model framed on its head, round under a glass dome, silent (only the glass sounds, tapped). It stands in its own idle
-- while it waits, flinches when poked, roars when poked too often or the Fever starts, and cheers
-- a board cleared, each in its own animation. Like the other toys it never touches the game; a
-- board without one (the duel boards) has an empty hub. The "your character" option puts the
-- player's own model in the hub instead, on every board.

local AP = ns.PegCraft
local Game, Media = AP.Game, ns.Media
local M, K = AP.Module, AP.K

-- Each zone's creature: its display, and a `zoom` under 1 to pull the camera back from a head that
-- fills the window too tightly.
local ZONES = {
    durotar = { display = 503 },              -- Mottled Boar
    elwynn = { display = 617 },               -- Murloc
    barrens = { display = 6076 },             -- Plainstrider
    westfall = { display = 378, zoom = 0.85 }, -- Harvest Watcher
    stranglethorn = { display = 598 },        -- Young Stranglethorn Tiger
    needles = { display = 10238 },            -- Grimtotem Stomper
    tanaris = { display = 11375 },            -- Gadgetzan Bruiser
    searing = { display = 7929 },             -- Dark Iron Watchman
    ungoro = { display = 5242 },              -- Ravasaur
    felwood = { display = 2000 },             -- Deadwood Warrior
    winterspring = { display = 9958 },        -- Frostsaber Cub
    steppes = { display = 397 },              -- Black Broodling
    silithus = { display = 12151 },           -- Hive'Ashi Worker
    plaguelands = { display = 7891 },         -- Plaguehound
    naxxramas = { display = 9760 },           -- Patchwork Golem
}
AP.ZONE_MASCOTS = ZONES
local PLAYER = {}   -- the def standing in for a zone's when the player's own model is in the hub

local function usePlayer() return ns.db and ns.db.pegPlayerModel and true or false end

local T = {
    -- the model's square view (a share of the cannon's ring: as big as it can be while its corners,
    -- at FACE * 1.41 of the ring's width, stay on the bronze, whose outer edge sits at about 0.77
    -- of the art's box, so a roar swinging the head into a corner stays hidden);
    -- the glass over it, out to the bronze's inner lip at about 0.66 (media/pegs/ring_hole.tga's
    -- hole cut to the same share): past the square's sides the dome's dark edge takes over;
    -- the click that counts as on it (a share of the ring; the cogs' ring round it still spins them)
    FACE = 0.545, GLASS = 0.66, FACE_HIT = 0.4,
    -- the clicks in a row (each within POKE_KEEP s of the last) that lose its temper
    POKE_KEEP = 1.6, POKE_ANGRY = 4,
    -- the longest a reaction plays before it goes back to standing (s), if the model never says
    -- it has finished
    REACT_MAX = 2.5,
    -- how long the window's scale or size must hold still before the model is loaded afresh (s)
    RESCALE_WAIT = 0.2,
}

-- Its reactions, played from its own animations: the first of each list the model has (the game's
-- animation IDs: 9 CombatWound, 8 StandWound, 74 EmoteRoar, 55 BattleRoar, 16 AttackUnarmed,
-- 68 EmoteCheer). Between them it stands, in its own idle.
local STAND = 0
local REACT = {
    flinch = { 9, 8 },
    angry = { 74, 55, 16 },
    roar = { 74, 55, 16 },
    cheer = { 68, 74, 55 },
}

-- Setup -------------------------------------------------------------------------------------

local build = M.Build
function M:Build(container)
    build(self, container)
    local host = self.cannonTop or container
    local d = K.CANNON_SIZE * T.FACE
    -- the creature: its 3D model framed on its head, square, over the ring's dark middle, clipped to
    -- that square (a model draws past its frame, a lunging roar out over the cogs); a second ring
    -- with the window cut out of it covers the square's corners, and the glass dome sits on top
    local clip = CreateFrame("Frame", nil, host)
    clip:SetFrameLevel(host:GetFrameLevel() + 1)
    clip:SetSize(d, d)
    clip:SetClipsChildren(true)
    local model = CreateFrame("PlayerModel", nil, clip)
    model:SetFrameLevel(host:GetFrameLevel() + 2)
    model:SetAllPoints(clip)
    model:Hide()
    local cover = CreateFrame("Frame", nil, host)
    cover:SetAllPoints(host)
    cover:SetFrameLevel(host:GetFrameLevel() + 4)
    local ring = cover:CreateTexture(nil, "ARTWORK", nil, 1)
    K.Ring(ring)
    ring:SetSize(K.CANNON_SIZE * K.RING_FIT, K.CANNON_SIZE * K.RING_FIT)
    local hole = cover:CreateMaskTexture()
    hole:SetTexture(Media.Tex("pegs/ring_hole"), "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    hole:SetAllPoints(ring)
    ring:AddMaskTexture(hole)
    ring:Hide()
    local dome = cover:CreateTexture(nil, "ARTWORK", nil, 3)
    dome:SetTexture(Media.Tex("pegs/dome"))
    dome:SetSize(K.CANNON_SIZE * T.GLASS + 1, K.CANNON_SIZE * T.GLASS + 1)
    dome:Hide()
    if self.mount then
        clip:SetPoint("CENTER", self.mount, "CENTER")
        ring:SetPoint("CENTER", self.mount, "CENTER")
        dome:SetPoint("CENTER", self.mount, "CENTER")
    end
    local ma = { model = model, ring = ring, dome = dome, d = d, poke = 0 }
    self.mascot = ma
    -- the camera and its idle again once the model has loaded (framing needs its bones), and back to
    -- the idle when a reaction has played through
    model:SetScript("OnModelLoaded", function() self:MascotFrame() end)
    model:SetScript("OnAnimFinished", function()
        if ma.anim ~= STAND then self:MascotAnim(STAND) end
    end)
end

function M:MascotShow(on)
    local ma = self.mascot
    if ma.on == on then return end      -- asked every frame; only a change reaches the client
    ma.on = on
    ma.model:SetShown(on); ma.ring:SetShown(on); ma.dome:SetShown(on)
end

-- the camera on its head (`zoom` pulls it back), playing what it's playing
function M:MascotFrame()
    local ma = self.mascot
    if not ma.def then return end
    ma.model:SetPortraitZoom(ma.def.zoom or 1)
    ma.model:SetAnimation(ma.anim or STAND)
end

function M:MascotAnim(id)
    local ma = self.mascot
    ma.anim, ma.animT = id, 0
    ma.model:SetAnimation(id)
end

-- A new board: its creature moves into the hub.
function M:MascotBoard()
    local ma = self.mascot
    if not ma then return end
    local key = self.game and self.game.boardKey
    ma.zone, ma.player = key, usePlayer()
    ma.def = ma.player and PLAYER or ZONES[key]
    ma.poke, ma.anim, ma.animT = 0, STAND, 0
    self:MascotShow(false)
    if not ma.def then return end
    if ma.player then ma.model:SetUnit("player") else ma.model:SetDisplayInfo(ma.def.display) end
    self:MascotFrame()
    self:MascotShow(true)
end

-- a reaction: "flinch", "angry", "roar" or "cheer", the first of its animations the model has
function M:MascotMood(kind)
    local ma = self.mascot
    local model, pick = ma.model, nil
    for _, id in ipairs(REACT[kind]) do
        if not model.HasAnimation or model:HasAnimation(id) then pick = id; break end
    end
    if pick then self:MascotAnim(pick) end
end

function M:PokeMascot()
    local ma = self.mascot
    local def = ma.def
    if not def then return end
    local now = GetTime()
    -- a tap on the glass, a different take from the last
    ma.tapTake = (ma.tapTake or 0) % 3 + 1
    Media.Play("pegs/sounds/fid_glass" .. ma.tapTake)
    ma.poke = (now - (ma.pokeAt or 0) < T.POKE_KEEP) and ma.poke + 1 or 1
    ma.pokeAt = now
    if ma.poke >= T.POKE_ANGRY then
        -- that's enough of that
        ma.poke = 0
        self:MascotMood("angry")
        if self.BoardShake then self:BoardShake(1.5) end
    else
        self:MascotMood("flinch")
    end
end

function M:UpdateMascot(dt)
    local ma = self.mascot
    if not ma.def then return end
    if ma.anim ~= STAND then
        ma.animT = ma.animT + dt
        if ma.animT >= T.REACT_MAX then self:MascotAnim(STAND) end
    end
    self:MascotShow(true)
end

-- Clicks, events, every frame -------------------------------------------------------------------

local fidgetClick = M.FidgetClick
function M:FidgetClick()
    local ma, c = self.mascot, self.container
    if ma and ma.def and not self.overlay.current and c:GetLeft() then
        local x, y = GetCursorPosition()
        local s = c:GetEffectiveScale()
        x, y = x / s - c:GetLeft(), c:GetTop() - y / s
        local r = K.CANNON_SIZE * T.FACE_HIT
        if (x - self:SX(Game.LAUNCH_X)) ^ 2 + (y - self:SY(Game.LAUNCH_Y)) ^ 2 <= r * r then
            self:PokeMascot()
            return true
        end
    end
    return fidgetClick(self)
end

local fidgetEvent = M.FidgetEvent
function M:FidgetEvent(name, data)
    fidgetEvent(self, name, data)
    local ma = self.mascot
    if not (ma and ma.def) then return end
    if name == "fever" then self:MascotMood("roar")
    elseif name == "levelClear" then self:MascotMood("cheer") end
end

local fidgetReset = M.FidgetReset
function M:FidgetReset()
    fidgetReset(self)
    if self.mascot then self:MascotShow(false) end
end

local updateFidgets = M.UpdateFidgets
function M:UpdateFidgets(dt)
    updateFidgets(self, dt)
    local ma = self.mascot
    if not ma then return end
    -- a board other than the one it lives on (a run's next board, Classic's level select), or the
    -- option swapped between the zone's creature and the player's own model
    if (self.game and self.game.boardKey ~= ma.zone) or ma.player ~= usePlayer() then self:MascotBoard() end
    -- a model frame sets its camera up as it loads and never again, so the window scaled or resized
    -- drifts the head out of view: hidden while that goes on, then loaded afresh once it holds still
    local size = ma.model:GetEffectiveScale() * ma.model:GetWidth()
    if ma.size and math.abs(size - ma.size) > 0.01 then ma.rescaleAt = GetTime() end
    ma.size = size
    if ma.rescaleAt then
        if GetTime() - ma.rescaleAt < T.RESCALE_WAIT then self:MascotShow(false) return end
        ma.rescaleAt = nil
        ma.model:ClearModel()
        self:MascotBoard()
    end
    if self.overlay.current then self:MascotShow(false) return end
    self:UpdateMascot(math.min(dt, 0.1))
end
