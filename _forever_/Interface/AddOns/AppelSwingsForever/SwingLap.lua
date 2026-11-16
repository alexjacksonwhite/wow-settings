local _, addon_data = ...
local swing = addon_data.swing
local player = swing.player
local Unsnap, RunBlock = swing.P.Unsnap, swing.P.RunBlock

-- Late shots on the ranged bar: the second lap, its light, the shot glow,
-- the zone glide and Classic look's ghost.

-- The second lap ("Show second lap"): once the bar is full and the shot is
-- late, the full bar lights up from the left and is fully lit right at the
-- shot. The fill itself never moves. A failed try restarts it, and a press
-- that goes through speeds it up.
-- How far along the lap is, 0 to 1, or nil if there isn't one.
function swing.LapProgress(now)
    local st = swing.state.ranged
    if not st.lapEnd then return nil end
    local from, p0 = math.max(st.lapAt, st.start + st.dur), 0
    -- Sped up by a press: carry on from where it was then.
    if st.lapT0 then from, p0 = st.lapT0, st.lapP0 end
    local len = st.lapEnd - from
    if len <= 0 then return 1 end
    return math.max(0, math.min(1, p0 + (1 - p0) * (now - from) / len))
end

-- When the lap changes course, a restart leaves the old light fading out
-- while the new one starts from the left, and a speed change eases in.
-- Only affects drawing; the lap still ends on the shot.
do
-- Both effectively instant.
local LAP_FADE, LAP_EASE = 1e-6, 1e-6
swing.LAP_FADE = LAP_FADE
-- blend: the same light carrying on (a switch-on counting). A small step
-- back is fine there; only a real restart starts it again.
local HANDOVER_BACK = 0.1
function swing.LapDrawn(f, raw, now, blend)
    local st = swing.state.ranged
    if not raw then
        f.asfLapD, f.asfLapKey, f.asfBlendAt, f.asfLapAt, f.asfLitOldAt = nil, nil, nil, now, nil
        return 0
    end
    local key = (st.lapAt or 0) + (st.lapEnd or 0) * 3 + (st.lapT0 or 0) * 7
    local d, prev = raw, f.asfLapD
    local restart = false
    if prev and f.asfLapKey and (key ~= f.asfLapKey or blend) then
        restart = raw < prev - (blend and HANDOVER_BACK or 0.02)
        if restart then
            -- The old light's fade-out takes no time (LAP_FADE), so none is
            -- drawn: one started at now would show the old light whole for a frame.
            f.asfLitOldW, f.asfLitOldAt, f.asfBlendAt = prev, nil, nil
        else
            -- Start from the last drawn frame so there's no one-frame hitch.
            f.asfBlendAt, f.asfBlendFrom, f.asfBlendV = f.asfLapAt or now, prev, f.asfLapV or 0
            f.asfBlendDur = LAP_EASE
        end
    end
    f.asfLapKey = key
    local at = f.asfBlendAt
    if at then
        local k = (now - at) / f.asfBlendDur
        if k >= 1 then
            f.asfBlendAt = nil
        else
            local s = k * k * (3 - 2 * k)
            local old = f.asfBlendFrom + f.asfBlendV * (now - at)
            d = math.max(0, math.min(1, old + (raw - old) * s))
        end
    end
    -- A restart's jump back isn't a speed, or the next blend would run backwards.
    local dt = now - (f.asfLapAt or now)
    if prev and dt > 0 and not restart then f.asfLapV = (d - prev) / dt end
    f.asfLapD, f.asfLapAt = d, now
    return d
end
end

-- The light only runs over the shot's windup, since that's the one part
-- we're sure about, from when it starts until the shot, at one speed.
-- Before that the bar just sits full. Running the light over the whole wait
-- meant it kept restarting and speeding up, which looked jittery.
-- 0 to 1, or nil.
function swing.FireProgress(f, now)
    local FIRE_MIN = 0.1  -- shorter than this is just a blink, so skip it
    local st = swing.state.ranged
    local stop = st.lapEnd
    if not stop then f.asfFireKey = nil return nil end
    -- The cold start: from your press to the shot at one pace, matching what
    -- PendingLap drew before the switch-on counted.
    local _, _, pure = RunBlock(st)
    local cast = st.lapByCast
    if st.lapSolo and (st.waited == "lap: switch-on" or cast) and st.lapAt and stop > st.lapAt then
        -- Moving before the windup begins: that try fails, so draw nothing.
        -- Moving during it drops it at once too, rather than running on until
        -- the game says it was cancelled. Only a move in its last bit (the
        -- move line's edge) still lets the shot fire. A tap that's over before
        -- the game has answered stays dropped, or the bar blinked back.
        -- Waiting out a hidden reload, a move before its windup cancels
        -- nothing, so the fill keeps going rather than blinking out.
        local waiting = st.hiddenEnd and now < st.hiddenEnd - pure
        if (player.moving or st.moveCheck) and not waiting
            and (now < stop - pure or player.moveStartAt < stop - swing.P.TrustWindow()) then
            f.asfFireKey = nil
            return nil
        end
        local d
        if cast then
            -- The client reported its own cast: carry on from where the bar
            -- is to the cast's end, rather than dropping back and refilling.
            -- Keyed on its own end so a cast ending where our guess did still
            -- gets set up.
            if f.asfSoloKey ~= stop then
                f.asfSoloKey = stop
                local t = f.asfShownT
                f.asfSoloAt = (t and now - t < 0.1) and t or now
                f.asfSoloP0 = math.min(f.asfShownP or 0, 1)
            end
            local len = stop - f.asfSoloAt
            d = len > 0 and f.asfSoloP0 + (1 - f.asfSoloP0) * (now - f.asfSoloAt) / len or 1
            d = math.max(0, math.min(1, d))
        else
            d = swing.ColdShare(st.lapAt, stop, now)
        end
        f.asfFireKey, f.asfFireAt, f.asfFireP0, f.asfFireSkip = stop, now, d, false
        return d
    end
    -- A first shot's retry drops at once on a move too, as its first try does.
    if now < math.max(stop - pure, st.start + st.dur) or (player.moving and (not f.asfFireKey
        or (st.lapSolo and player.moveStartAt < stop - swing.P.TrustWindow()))) then
        f.asfFireKey = nil
        return nil
    end
    if f.asfFireKey == nil or (f.asfFireSkip and f.asfFireKey ~= stop) then
        f.asfFireKey, f.asfFireAt, f.asfFireP0 = stop, now, 0
        f.asfFireSkip = stop - now < FIRE_MIN
    elseif f.asfFireKey ~= stop then
        f.asfFireKey, f.asfFireAt, f.asfFireP0 = stop, now, f.asfLapD or 0
    end
    if f.asfFireSkip then return nil end
    local len = stop - f.asfFireAt
    if len <= 0 then return 1 end
    -- A first shot from rest is drawn a little slower, as ColdShare does.
    if st.lapSolo then len = len * swing.COLD_SLOW end
    local p0 = f.asfFireP0
    return math.min(1, p0 + (1 - p0) * (now - f.asfFireAt) / len)
end

-- How far the lap's light is drawn (nil if none), and whether it's drawn on
-- its own with no full bar under it (the first shot from idle, unless
-- "Start at 100%" is on).
function swing.LapFill(f, full, now)
    local cfg = f.cfg
    local raw, solo, pending
    -- With the windup zone off you still get the cold start; only the late
    -- shot's light goes. Bouk's style always has the zone.
    local coldOnly = cfg and cfg.show_lap == false and not cfg.bouk_style
    if coldOnly and (cfg.start_full or not swing.state.ranged.lapSolo) then full = false end
    if full and cfg then
        raw, solo = swing.FireProgress(f, now), swing.state.ranged.lapSolo
    else
        f.asfFireKey = nil
    end
    solo = (solo and not (cfg and cfg.start_full)) or nil
    local handover = f.asfLapPending and not pending and raw ~= nil
    f.asfLapPending = pending
    local d = swing.LapDrawn(f, raw, now, handover)
    if not raw then return nil, full and solo or nil end
    return d, solo
end

-- The light is a copy of the fill's art added on top, so it keeps the
-- art's shading. Each colour channel is lifted by a bit of itself plus more
-- of the headroom above it, so bright and dark fills both come out clearly
-- lighter but keep their colour. Near-white fills have no headroom and get
-- a deeper shade instead.
-- solo picks a paint ("glow", "past", "road"); true means the light
-- drawn on its own in the lit colour.
do
local LIT_OWN, LIT_ROOM, LIT_RAW = 0.25, 0.35, 0.3
local LIT_DEEP, LIT_DEEP_A, LIT_PALE = 0.6, 0.5, 0.85
local function Lift(v) return v * LIT_OWN + (1 - v) * LIT_ROOM end
local function PaintLit(f, t, solo)
    local cfg = f.cfg
    local c = cfg.color or { 0.20, 0.85, 0.30, 1 }
    if solo == "glow" then
        -- Shot glow: its own colour if one is picked, otherwise the lit fill.
        local g = swing.Col(cfg.shot_glow_color)
        if not g then
            solo = true
        else
            t:SetBlendMode("BLEND")
            swing.PaintFill(t, cfg.texture_atlas, cfg.texture_path, g, false, true)
            t.asfLitCol = { g[1], g[2], g[3], g[4] or 1, false }
            if not ((cfg.texture_atlas or "") ~= "" or (cfg.texture_path or "") ~= "") then
                t:SetColorTexture(1, 1, 1, 1)
                t:SetVertexColor(g[1], g[2], g[3], g[4] or 1)
            end
            if t.boost and t.boost.GetVertexColor then
                local _, _, _, ba = t.boost:GetVertexColor()
                t.asfBoostA = ba
            end
            return
        end
    end
    if solo == "ghost" then
        -- The part of the fill a pull-back took away, painted as the fill
        -- itself while it fades out (swing.DrawGhost).
        t:SetBlendMode("BLEND")
        swing.PaintFill(t, cfg.texture_atlas, cfg.texture_path, c, cfg.atlas_raw, true)
        if not ((cfg.texture_atlas or "") ~= "" or (cfg.texture_path or "") ~= "") then
            t:SetColorTexture(1, 1, 1, 1)
            t:SetVertexColor(c[1], c[2], c[3], c[4] or 1)
        end
        t.boostOn = false
        if t.boost then t.boost:Hide() end
        return
    end
    if solo == "past" or solo == "road" then
        -- The empty track past the Auto Shot line (or the spam cue's part
        -- of it), in its chosen colour.
        local o = solo == "past" and swing.PastColour(cfg) or swing.SpamColour(cfg)
        t:SetBlendMode("BLEND")
        swing.PaintFill(t, cfg.texture_atlas, cfg.texture_path, o, false, true)
        t.asfLitCol = { o[1], o[2], o[3], o[4] or 1, false }
        if not ((cfg.texture_atlas or "") ~= "" or (cfg.texture_path or "") ~= "") then
            t:SetColorTexture(1, 1, 1, 1)
            t:SetVertexColor(o[1], o[2], o[3], o[4] or 1)
        end
        t.boostOn = false
        if t.boost then t.boost:Hide() end
        return
    end
    if solo then
        local lit = c
        if not cfg.atlas_raw then
            local pale = 0.3 * c[1] + 0.59 * c[2] + 0.11 * c[3] > LIT_PALE
            lit = {}
            for i = 1, 3 do
                lit[i] = pale and c[i] * (1 - LIT_DEEP_A + LIT_DEEP * LIT_DEEP_A) or math.min(1, c[i] + Lift(c[i]))
            end
        end
        t:SetBlendMode("BLEND")
        swing.PaintFill(t, cfg.texture_atlas, cfg.texture_path, lit, cfg.atlas_raw, true)
        -- Keep the colour for Tint. A flat fill is a white texture, so the
        -- vertex colour is the whole colour.
        local base = cfg.atlas_raw and { 1, 1, 1 } or lit
        t.asfLitCol = { base[1], base[2], base[3], 1, false }
        if not ((cfg.texture_atlas or "") ~= "" or (cfg.texture_path or "") ~= "") then
            t:SetColorTexture(1, 1, 1, 1)
            t:SetVertexColor(base[1], base[2], base[3], 1)
        end
        if t.boost and t.boost.GetVertexColor then
            local _, _, _, ba = t.boost:GetVertexColor()
            t.asfBoostA = ba
        end
        return
    end
    swing.PaintFill(t, cfg.texture_atlas, cfg.texture_path, c, cfg.atlas_raw, true)
    t.boostOn = false
    if t.boost then t.boost:Hide() end
    local r, g, b, a, add
    if cfg.atlas_raw then
        -- Art in its own colours: an even lift.
        r, g, b, a, add = LIT_RAW, LIT_RAW, LIT_RAW, 1, true
    elseif 0.3 * c[1] + 0.59 * c[2] + 0.11 * c[3] > LIT_PALE then
        r, g, b, a = c[1] * LIT_DEEP, c[2] * LIT_DEEP, c[3] * LIT_DEEP, LIT_DEEP_A
    else
        -- Lifted, and Tint caps it against the fill colour. Using the bar's
        -- own hue was far too strong on purple.
        r, g, b, a, add = Lift(c[1]), Lift(c[2]), Lift(c[3]), 1, true
        t.asfLitCol = { r, g, b, a, add, c }
        t:SetBlendMode("ADD")
        t:SetVertexColor(r, g, b, a)
        return
    end
    t:SetBlendMode(add and "ADD" or "BLEND")
    t:SetVertexColor(r, g, b, a)
    t.asfLitCol = { r, g, b, a, add }
end

-- Sets the light to m times its strength. An added light over a known fill
-- colour is capped so fill + light stay under 0.95 brightness; otherwise
-- the bar goes pale and loses its hue.
local function Tint(t, m)
    local l = t.asfLitCol
    if not l then return end
    local r, g, b, a = l[1], l[2], l[3], l[4]
    if l[5] then
        local c = l[6]
        if c then
            -- Weaker on darker bars (down to 30%) so the bar shows through
            -- instead of a bright block sliding over it.
            local v = math.max(0, math.min(1, (math.max(c[1], c[2], c[3]) - 0.35) / 0.5))
            m = m * math.max(0.3, v * v)
            local la = (0.3 * r + 0.59 * g + 0.11 * b) * m
            local room = math.max(0, 0.95 - (0.3 * c[1] + 0.59 * c[2] + 0.11 * c[3]))
            if la > room then m = m * math.max(0.18, room / la) end
        end
        r, g, b = math.min(1, r * m), math.min(1, g * m), math.min(1, b * m)
    else
        a = math.min(1, a * m)
    end
    t:SetVertexColor(r, g, b, a)
    local bo = t.boostOn and t.boost
    if bo then bo:SetVertexColor(r, g, b, t.asfBoostA or 0.7) end
end

-- One light texture on a band's fill, from its left end (or right end for
-- the two-band style's right band).
local function Lit(f, key, fill, right, solo)
    local t = f[key]
    if not t then
        -- "Colour past line" goes under the fill so the fill's soft edge
        -- blends over it; on top it made the fill step a whole pixel at a time.
        t = Unsnap(f:CreateTexture(nil, "ARTWORK", nil, (solo == "past" or solo == "road") and -1 or 2))
        f[key] = t
    end
    -- Repaint after each restyle.
    if t.asfStyled ~= f.asfStyleGen then
        PaintLit(f, t, solo)
        t.asfStyled = f.asfStyleGen
        t:ClearAllPoints()
        local side = right and "RIGHT" or "LEFT"
        t:SetPoint("TOP" .. side, fill, "TOP" .. side)
        t:SetPoint("BOTTOM" .. side, fill, "BOTTOM" .. side)
    end
    t.asfMirror = right and fill.asfMirror or nil
    return t
end

-- Most of these are hidden most of the time, so only hide them once.
local function Hide(f, key)
    local t = f[key]
    if t and t.asfVis ~= false then
        t:Hide()
        if t.boost then t.boost:Hide() end
        t.asfVis = false
    end
end

local function Shown(t, a)
    t.asfVis = true
    t:SetAlpha(a)
    t:Show()
    if t.boost then
        t.boost:SetAlpha(a)
        t.boost:SetShown(t.boostOn or false)
    end
end

-- The light from the band's end, w wide. Returns the width drawn.
local function Put(f, key, fill, right, w, maxW, solo)
    if w < 1 then Hide(f, key) return 0 end
    local t = Lit(f, key, fill, right, solo)
    local qw = swing.SetFillWidth(t, w, maxW, right)
    Shown(t, 1)
    return qw
end

-- A piece of light from x0 to x1. Used for the old light after a restart so
-- the two never overlap (the overlap flashed brighter).
-- Runs every frame for "Colour past line" and the shot glow, which mostly sit
-- still: the anchors, crop and alpha are only set again when they change (or
-- after a restyle, which re-anchors and repaints it in Lit).
local function PutSeg(f, key, fill, right, x0, x1, maxW, a, solo)
    if x1 - x0 < 1 or a <= 0 then return Hide(f, key) end
    local t = Lit(f, key, fill, right, solo)
    local gen = f.asfStyleGen
    if t.asfSegX0 ~= x0 or t.asfSegX1 ~= x1 or t.asfSegMax ~= maxW or t.asfSegFill ~= fill
        or t.asfSegGen ~= gen or t.asfSegMir ~= t.asfMirror then
        t.asfSegX0, t.asfSegX1, t.asfSegMax, t.asfSegFill, t.asfSegGen, t.asfSegMir =
            x0, x1, maxW, fill, gen, t.asfMirror
        local side = right and "RIGHT" or "LEFT"
        local dx = right and -x0 or x0
        t:ClearAllPoints()
        t:SetPoint("TOP" .. side, fill, "TOP" .. side, dx, 0)
        t:SetPoint("BOTTOM" .. side, fill, "BOTTOM" .. side, dx, 0)
        t:SetWidth(x1 - x0)
        local u0, u1 = t.cropU0, t.cropU1
        if u0 then
            local s = (u1 - u0) / maxW
            local a1, b1 = u0 + s * x0, u0 + s * x1
            -- The right band is mirrored.
            if right and t.asfMirror and not t.sliced then a1, b1 = b1, a1
            elseif right then a1, b1 = u1 - s * x1, u1 - s * x0 end
            t:SetTexCoord(a1, b1, t.cropV0, t.cropV1)
            if t.boostOn and t.boost then t.boost:SetTexCoord(a1, b1, t.cropV0, t.cropV1) end
        end
    end
    if t.asfVis ~= true or t.asfSegA ~= a or t.asfSegAGen ~= gen then
        t.asfSegA, t.asfSegAGen = a, gen
        Shown(t, a)
    end
end

local KEYS = { "asfLit", "asfLitOld", "asfLit2", "asfLitOld2" }

-- Create and paint everything up front on a restyle, so showing the first
-- light doesn't cost a frame.
function swing.PrepLap(f)
    if not (f and f.cfg and f.fill) then return end
    local two = f.twoBand and f.fill2
    for _, k in ipairs(KEYS) do
        local right = k:sub(-1) == "2"
        if not right or two then
            Lit(f, k, right and f.fill2 or f.fill, right)
            Hide(f, k)
        end
    end
    Lit(f, "asfGlow", f.fill, false, "glow")
    Hide(f, "asfGlow")
    Lit(f, "asfPast", f.fill, false, "past")
    Hide(f, "asfPast")
    Lit(f, "asfRoad", f.fill, false, "road")
    Hide(f, "asfRoad")
    if two then
        Lit(f, "asfPast2", f.fill2, true, "past")
        Hide(f, "asfPast2")
        Lit(f, "asfRoad2", f.fill2, true, "road")
        Hide(f, "asfRoad2")
    end
end

-- "Colour past line": the empty track from the Auto Shot line to the end, in
-- its own colour whether the line is shown or not. The fill covers it as it
-- passes. Defaults to a darker version of the fill colour.
function swing.PastColour(cfg)
    local p = swing.Col(cfg.past_color)
    if p then return p end
    local c = swing.Col(cfg.color, { 0.20, 0.85, 0.30, 1 })
    return { c[1] * 0.45, c[2] * 0.45, c[3] * 0.45, 1 }
end

function swing.DrawPast(f, on, lineX, fw, trackW, two, lineR, w2)
    local maxW = two and trackW / 2 or trackW
    local a = swing.PastColour(f.cfg)[4] or 1
    if on and lineX then
        PutSeg(f, "asfPast", f.fill, false, math.max(lineX, fw), maxW, maxW, a, "past")
    else
        Hide(f, "asfPast")
    end
    if on and two and lineR and f.fill2 then
        PutSeg(f, "asfPast2", f.fill2, true, math.max(lineR, w2), maxW, maxW, a, "past")
    else
        Hide(f, "asfPast2")
    end
end

-- A pull-back's lost part, from the fill's new end (to) to where it was
-- (from), both 0 to 1 of a band, at alpha a. nil from hides it. With two
-- bands each band gets its own.
function swing.DrawGhost(f, from, to, a, trackW, two)
    if not (from and f.fill) then
        Hide(f, "asfGhost")
        Hide(f, "asfGhost2")
        return
    end
    local maxW = two and trackW / 2 or trackW
    PutSeg(f, "asfGhost", f.fill, f.fromRight and true or false, to * maxW, from * maxW, maxW, a, "ghost")
    if two and f.fill2 then
        PutSeg(f, "asfGhost2", f.fill2, true, to * maxW, from * maxW, maxW, a, "ghost")
    else
        Hide(f, "asfGhost2")
    end
end

-- Spam cue: the empty track ahead of the fill, under it like "Colour past
-- line". Bouk's style draws its own bars on top, so there only the empty
-- part shows.
function swing.SpamColour(cfg)
    return swing.Col(cfg.spam_color) or { 0.50, 0.08, 0.08, 1 }
end
-- The SPAM word's size with none picked: nearly the track's height h.
function swing.SpamAutoSize(h)
    return math.max(8, math.min(40, math.floor((h or 18) * 0.8 + 0.5)))
end
-- two: Two bands, each band its own road; w2 is the right band's fill.
function swing.DrawRoad(f, on, fw, trackW, two, w2)
    local maxW = two and trackW / 2 or trackW
    local a = swing.SpamColour(f.cfg)[4] or 1
    if on then
        PutSeg(f, "asfRoad", f.fill, false, fw, maxW, maxW, a, "road")
    else
        Hide(f, "asfRoad")
    end
    if on and two and f.fill2 then
        PutSeg(f, "asfRoad2", f.fill2, true, w2 or 0, maxW, maxW, a, "road")
    else
        Hide(f, "asfRoad2")
    end
end

-- The light gets stronger towards the shot.
local CHARGE_FROM, CHARGE_TO = 1, 1.85

-- The second lap's light, two-band style only. A single band draws none.
function swing.DrawLap(f, d, trackW, two, now)
    if not two then
        for _, k in ipairs(KEYS) do Hide(f, k) end
        return
    end
    local maxW = trackW / 2
    local old = d and f.asfLitOldAt and (now - f.asfLitOldAt) / swing.LAP_FADE
    if old and old >= 1 then f.asfLitOldAt, old = nil, nil end
    local w = d and d * maxW or 0
    local ow = old and f.asfLitOldW * maxW or 0
    local oa = old and 1 - old or 0
    -- "Light strength" in percent, 80 by default.
    local str = (tonumber(f.cfg and f.cfg.lap_strength) or 80) / 100
    local m = (CHARGE_FROM + (CHARGE_TO - CHARGE_FROM) * (d or 0)) * str
    local q = Put(f, "asfLit", f.fill, false, w, maxW)
    PutSeg(f, "asfLitOld", f.fill, false, q, ow, maxW, oa)
    if f.asfLit then Tint(f.asfLit, m) end
    if f.asfLitOld then Tint(f.asfLitOld, m) end
    if f.asfLit2 then Tint(f.asfLit2, m) end
    if f.asfLitOld2 then Tint(f.asfLitOld2, m) end
    if f.fill2 then
        local q2 = Put(f, "asfLit2", f.fill2, true, w, maxW)
        PutSeg(f, "asfLitOld2", f.fill2, true, q2, ow, maxW, oa)
    else
        Hide(f, "asfLit2")
        Hide(f, "asfLitOld2")
    end
end

-- "Glow on each shot": a lit copy of the full bar that fades out while the
-- next reload fills under it. Off unless ticked, and never with Bouk's
-- style, where the flash looks wrong over its colours.
local GLOW, GLOW_A = 0.4, 0.85
function swing.DrawGlow(f, trackW, now)
    local at = swing.state.ranged.swungAt
    local k = at and (now - at) / GLOW
    if not k or k < 0 or k >= 1 or not (f.cfg and f.fill) or f.cfg.shot_glow ~= true
        or f.cfg.bouk_style then
        return Hide(f, "asfGlow")
    end
    PutSeg(f, "asfGlow", f.fill, false, 0, trackW, trackW, GLOW_A * (1 - k) * (1 - k), "glow")
end

end

-- The zone gliding to a known shot: from fill g at speed v0 (bar share per
-- second) to full in T seconds. The speed changes over the first ease
-- seconds (GLIDE_EASE unless given), then holds steady until the shot.
-- Returns the fill after tau seconds.
local GLIDE_EASE = 0.06
-- A press bringing the shot sooner picks up its pace the same quick way.
swing.PRESS_EASE = 0.06
function swing.ZoneGlide(g, v0, T, tau, ease)
    local left = 1 - g
    if left <= 0 or T <= 0 or tau >= T then return 1 end
    if tau <= 0 then return g end
    local E = math.min(ease or GLIDE_EASE, 0.4 * T)
    -- If it's nearly full and still moving fast, cap the starting speed so a
    -- steady pace is left; otherwise it filled at once and sat waiting.
    v0 = math.min(math.max(0, v0 or 0), left / E)
    local s = (left - v0 * E / 2) / (T - E / 2)
    local x
    if tau < E then
        -- The speed follows an S-curve, so the change has no hard start or end.
        local u = tau / E
        x = g + v0 * tau + (s - v0) * E * u * u * u * (1 - u / 2)
    else
        x = g + (v0 + s) / 2 * E + s * (tau - E)
    end
    return math.min(1, math.max(g, x))
end
