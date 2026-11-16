local _, addon_data = ...
local swing = addon_data.swing
local player, P = swing.player, swing.P
local Unsnap, RunBlock, AnchorWindupLine = P.Unsnap, P.RunBlock, P.AnchorWindupLine
local AUTO_FLICKER, AUTO_RETRY = P.AUTO_FLICKER, P.AUTO_RETRY

-- Bouk's / YaHT style.

-- The same timing in two phases you can tell apart at a glance. The reload
-- (you can move) grows in white from the right; at the Auto Shot line it
-- hands over to the shot (stand still), growing in the Fill colour from the
-- left. Each phase uses the whole bar. ("red" below is the shot phase; it
-- used to be red.) p is the bar's own fill, ls the Auto Shot line's share.
-- Returns the white and shot-phase shares of the track.
-- off: Auto Shot is off. The reload still runs out, but no shot is coming,
-- so it's all white.
-- drain: Bouk's own look ("fill" unticked): the shot fills the bar, then the
-- reload drains it away in white, so the white is the reload still to go.
function swing.BoukParts(p, ls, off, drain)
    if not p or p <= 0 then return 0, 0 end
    if not ls or ls <= 0 or ls >= 1 then
        return drain and 1 - math.min(1, p) or math.min(1, p), 0
    end
    if off then
        local k = math.min(1, p / ls)
        return drain and 1 - k or k, 0
    end
    -- Held at the line (moving, or in melee reach): reload done, shot waiting.
    if p <= ls then return drain and 1 - p / ls or p / ls, 0 end
    return 0, math.min(1, (p - ls) / (1 - ls))
end
do
-- The shot phase uses the Fill colour (this if unset). The reload's white is
-- the default "Moving colour": 84% so it doesn't outshine the other bars.
-- The Default and Forever styles use full white, since anything less is
-- hard to tell from the shot phase on the stone art.
local BOUK_WHITE, BOUK_FILL = { 0.84, 0.84, 0.84, 0.95 }, { 0.20, 0.85, 0.30, 1 }
local BOUK_WHITE_FOREVER = { 1, 1, 1, 0.95 }
-- Äppel's: a warm grey like its borders, still well clear of the dark track.
local BOUK_WHITE_AEPPEL = { 0.68, 0.67, 0.64, 0.95 }
swing.BOUK_WHITE = BOUK_WHITE
swing.MULTI_COLOR = { 0.25, 0.27, 0.75, 1 }
function swing.BoukWhite(cfg)
    local db = addon_data.config and addon_data.config.DB and addon_data.config.DB()
    local skin = cfg and cfg.style or (db and db.skin)
    if skin == "aeppel" then return BOUK_WHITE_AEPPEL end
    return (skin == "default" or skin == "castbar") and BOUK_WHITE_FOREVER or BOUK_WHITE
end
-- Default colour of the "Two bands" centre line.
swing.CENTER_LINE_COLOR = { 0.25, 0.25, 0.25, 1 }
-- Both phases use the bar's own texture, painted like the normal fill.
local function BoukTex(f, key)
    local t = f[key]
    if not t then
        t = Unsnap(f:CreateTexture(nil, "ARTWORK", nil, 0))
        f[key] = t
    end
    return t
end
-- Only repainted when the look or colour changes. Compared field by field
-- rather than building a key string every frame.
-- wl, rl are the left halves for "Two bands" (nil without it).
local function BoukPaint(f, w, r, wl, rl)
    local cfg = f.cfg or {}
    local c = cfg.color or BOUK_FILL
    if f.asfBkMulti then c = swing.Col(cfg.multi_color) or swing.MULTI_COLOR
    elseif f.asfBkAimed then c = swing.Col(cfg.aimed_color) or swing.AIMED_COLOR end
    local m = swing.Col(cfg.bouk_color) or swing.BoukWhite(cfg)
    -- Casts are tinted even on the game's own art, which is otherwise shown untinted.
    local atlas, path, raw = cfg.texture_atlas, cfg.texture_path,
        cfg.atlas_raw and not (f.asfBkMulti or f.asfBkAimed)
    local bands = wl ~= nil
    if f.asfBkAtlas == atlas and f.asfBkPath == path and f.asfBkRaw == raw and f.asfBkC1 == c[1]
        and f.asfBkC2 == c[2] and f.asfBkC3 == c[3] and f.asfBkC4 == c[4] and f.asfBkM1 == m[1]
        and f.asfBkM2 == m[2] and f.asfBkM3 == m[3] and f.asfBkM4 == m[4] and f.asfBkPainted
        and f.asfBkBandsP == bands then
        return
    end
    f.asfBkAtlas, f.asfBkPath, f.asfBkRaw, f.asfBkPainted, f.asfBkBandsP = atlas, path, raw, true, bands
    f.asfBkC1, f.asfBkC2, f.asfBkC3, f.asfBkC4 = c[1], c[2], c[3], c[4]
    f.asfBkM1, f.asfBkM2, f.asfBkM3, f.asfBkM4 = m[1], m[2], m[3], m[4]
    swing.PaintFill(w, atlas, path, m, false, true)
    swing.PaintFill(r, atlas, path, c, raw, true)
    if bands then
        swing.PaintFill(wl, atlas, path, m, false, true)
        swing.PaintFill(rl, atlas, path, c, raw, true)
    end
end
-- A shot-phase half for "Two bands", growing out from the middle and
-- showing the middle of the art, so two full halves look like one bar.
-- Returns the width actually drawn, so the pip can glide by the difference.
local function BoukMid(t, share, trackW, a, left, exact)
    local w = share * trackW
    local on = w >= 1
    local drawW = w
    if on then
        -- The outer end gets the fill's soft edge; with exact == false it
        -- snaps to whole pixels instead.
        local frac = 0
        if exact == false then drawW = addon_data.core.QuantizePx(w)
        elseif w < trackW / 2 then drawW, frac = swing.EdgeSplit(t, w, left) end
        t:SetWidth(drawW)
        local u0, u1 = t.cropU0, t.cropU1
        local ea, eb
        if u0 then
            local k = (u1 - u0) / trackW
            local mid, span = (u0 + u1) / 2, k * drawW
            -- The right half shows the left half's piece flipped, so they match.
            local mirror = not left and t.asfMirror and not t.sliced
            local ua, ub = mid, mid + span
            if left or mirror then ua, ub = mid - span, mid end
            local px = addon_data.core.PixelSize()
            if left or mirror then ea, eb = math.max(u0, ua - px * k), ua else ea, eb = ub, math.min(u1, ub + px * k) end
            if mirror then ua, ub, ea, eb = ub, ua, eb, ea end
            t:SetTexCoord(ua, ub, t.cropV0, t.cropV1)
            if t.boostOn and t.boost then t.boost:SetTexCoord(ua, ub, t.cropV0, t.cropV1) end
            -- Our crop, not SetFillWidth's, so let that redo its own next time.
            t.cropW = nil
        end
        swing.FillEdge(t, frac, left, ea, eb)
        t:SetAlpha(a)
    end
    t:SetShown(on)
    local b = t.boost
    if b then
        b:SetShown(on and t.boostOn or false)
        if on then b:SetAlpha(a) end
    end
    return on and drawW or nil
end
-- Sets width, alpha and visibility (with the brightening copy). fromRight
-- is the reload growing from the right. Returns the whole-pixel width for
-- the pip.
local function BoukBar(t, share, trackW, a, fromRight, exact)
    local on = share * trackW >= 1
    local q
    if on then
        q = swing.SetFillWidth(t, share * trackW, trackW, fromRight, exact)
        t:SetAlpha(a)
    end
    t:SetShown(on)
    local b = t.boost
    if b then
        b:SetShown(on and t.boostOn or false)
        if on then b:SetAlpha(a) end
    end
    return q
end
-- The Auto Shot line is hidden in this style (the move line stays).
local BOUK_HIDES = { "wuParts", "wuParts2" }
local function HideBouk(f, trackW)
    local w, r = f.asfBoukW, f.asfBoukR
    if w then BoukBar(w, 0, trackW, 1) end
    if r then BoukBar(r, 0, trackW, 1) end
    if f.asfBoukWL then BoukBar(f.asfBoukWL, 0, trackW, 1) end
    if f.asfBoukRL then BoukBar(f.asfBoukRL, 0, trackW, 1) end
    local cp = f.wuCenter
    if cp then
        for i = 1, #cp do cp[i].tex:Hide() end
    end
end

-- How much of the bar each phase gets. Also returns the line's share,
-- whether Auto Shot is off, and whether a preview is showing.
local function BoukShares(f, p, trackW, ix, drain)
    local bandW = f.twoBand and trackW / 2 or trackW
    local ls = f.asfLineX and bandW > 0 and (f.asfLineX - ix) / bandW
    if not ls then
        -- Line switched off: work out its share from the reload instead.
        local st = swing.state.ranged
        if st.dur > 0 then
            local _, share = RunBlock(st)
            ls = share and 1 - share or nil
        end
    end
    -- Really off (not a flicker, not switching back on). Unknown counts as
    -- on. Never in the preview, which needs to show both phases.
    local preview = (swing.preview or swing.panelPreview) and not player.inCombat
    local off = not preview and player.autoShotOn == false and not player.pendingOn
        and GetTime() - player.autoOffAt >= AUTO_FLICKER
    -- On the shot's own frame the new reload is at 0, which BoukParts reads
    -- as idle, so the bar blinked empty on every shot. Nudge it for a reload
    -- that has only just begun.
    if drain and p == 0 then
        local st = swing.state.ranged
        local t = addon_data.core.DrawTime() - st.start
        if st.dur > 0 and st.start > 0 and t >= 0 and t < 0.05 then p = 1e-9 end
    end
    local white, red = swing.BoukParts(p, ls, off, drain)
    -- The first shot from idle has no reload, just its windup, so all of it
    -- is the shot phase (and its glide to the end too).
    if f.asfLapSolo or f.asfSoloP then white, red = 0, math.min(1, p or 0) end
    -- Resting ("Start at 100%"): the reload is done and you can move, so it's
    -- all Moving colour. Mapped the same way as the reload so going to rest
    -- mid-way carries on smoothly.
    if f.asfRest and not f.asfLapSolo then
        local q = p or 0
        if not (ls and ls > 0 and ls < 1) then
            white = math.min(1, q)
        elseif not drain then
            white = math.min(1, q / ls)
        elseif q <= ls then
            white = 1 - q / ls
        else
            white = (q - ls) / (1 - ls)
        end
        red = 0
    end
    return white, red, ls, off, preview
end

-- The "Two bands" centre line, where both phases start and end. Built and
-- placed like the Auto Shot line so it sits neatly inside the frame.
local function BoukCenterLine(f, cfg, bands, ix, half, a)
    local cp = f.wuCenter
    if not cp then return end
    -- Hidden while the spam cue's word shows (SwingBars.lua), which sits
    -- right on it. That's set a frame later, which nobody sees.
    local show = bands and cp[1] ~= nil and not f.asfSpamOn
    if show then
        local pct = math.max(10, math.min(100, tonumber(cfg.center_line_height) or 85))
        AnchorWindupLine(f, addon_data.core.QuantizePx(ix + half), 1, cp, pct / 100)
    end
    for i = 1, #cp do
        cp[i].tex:SetShown(show)
        cp[i].tex:SetAlpha(a)
    end
end

-- Multi-Shot has a real cast on Forever, but the game sends no cast start for
-- it: only SENT, then SUCCEEDED or INTERRUPTED. Its length is the same hasted
-- 0.5s as Auto Shot's windup.
local MULTI_SHOT = { [2643] = true, [14288] = true, [14289] = true, [14290] = true, [25294] = true }
function swing.IsMultiShot(id)
    return not (issecretvalue and issecretvalue(id)) and MULTI_SHOT[id] == true
end
function swing.MultiCastLen()
    local st = swing.state.ranged
    if st.dur <= 0 then return 0.5 end
    local _, _, pure = RunBlock(st)
    return pure
end
local multiFrom, multiTo, multiGuid
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_SENT", function(_, _, guid, spellID)
    -- Like Auto Shot, it can't start while you move or jump.
    if not swing.IsMultiShot(spellID) or player.moving then return end
    multiFrom, multiGuid = GetTime(), guid
    multiTo = multiFrom + swing.MultiCastLen()
end)
local function MultiOver(_, guid, spellID)
    if not multiFrom or not swing.IsMultiShot(spellID) then return end
    -- A press that failed mid-cast isn't the cast ending.
    if not (issecretvalue and (issecretvalue(guid) or issecretvalue(multiGuid))) and guid ~= multiGuid then return end
    multiFrom = nil
end
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_SUCCEEDED", MultiOver)
-- Interrupted at the very end, the shot still goes off a moment later.
swing.MULTI_LATE = 0.1
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_INTERRUPTED", function(event, guid, spellID)
    if multiTo and GetTime() > multiTo - swing.MULTI_LATE then return end
    MultiOver(event, guid, spellID)
end)
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_FAILED", MultiOver)
-- How far the cast is, 0 to 1, or nil with none running.
local function MultiShare(now)
    if not multiFrom then return nil end
    if now >= multiTo then multiFrom = nil return nil end
    return (now - multiFrom) / (multiTo - multiFrom)
end

-- The cast's time left, or nil with none running.
function swing.MultiLeft(now)
    return MultiShare(now) and multiTo - now or nil
end

-- Aimed Shot does get a cast start, so its times come from the game. Hidden
-- times (in a dungeon) can't be drawn here, so the castbar keeps it then.
swing.AIMED_COLOR = { 0.85, 0.62, 0.18, 1 }
local AIMED_SHOT = 19434
local aimFrom, aimTo, aimGuid
function swing.IsAimedShot(id)
    return id ~= nil and not (issecretvalue and issecretvalue(id))
        and swing.SpellName(id) == swing.SpellName(AIMED_SHOT)
end
local function AimTimes()
    local _, _, _, s, e = UnitCastingInfo("player")
    if not s or not e or (issecretvalue and (issecretvalue(s) or issecretvalue(e))) then return nil end
    return s / 1000, e / 1000
end
function swing.AimedReadable()
    return AimTimes() ~= nil
end
local function AimStart(_, guid, spellID)
    if not swing.IsAimedShot(spellID) then return end
    aimFrom, aimTo = AimTimes()
    aimGuid = guid
end
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_START", AimStart)
-- Pushback moves the end. Times gone hidden keep the old ones, since the
-- castbar already left the cast to this bar.
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_DELAYED", function(_, _, spellID)
    if not aimFrom or not swing.IsAimedShot(spellID) then return end
    local s, e = AimTimes()
    if s then aimFrom, aimTo = s, e end
end)
local function AimOver(_, guid, spellID)
    if not aimFrom or not swing.IsAimedShot(spellID) then return end
    -- Pressing it again mid-cast fails that press, not the cast.
    if not (issecretvalue and (issecretvalue(guid) or issecretvalue(aimGuid))) and guid ~= aimGuid then return end
    aimFrom = nil
end
for _, e in ipairs({ "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_FAILED",
    "UNIT_SPELLCAST_SUCCEEDED" }) do
    addon_data.core.RegisterPlayerEvent(e, AimOver)
end
local function AimShare(now)
    if not aimFrom then return nil end
    if now >= aimTo then aimFrom = nil return nil end
    return math.max(now - aimFrom, 0) / (aimTo - aimFrom)
end
function swing.AimedLeft(now)
    return AimShare(now) and aimTo - now or nil
end

-- Draws Bouk's style over the track (the caller leaves the normal fill
-- empty) and hides the Auto Shot line. on = false puts everything back.
function swing.DrawBouk(f, on, p, trackW)
    -- Every frame while on, since a style change rebuilds the line's pieces.
    if on or f.asfBoukOn then
        f.asfBoukOn = on
        for k = 1, #BOUK_HIDES do
            local parts = f[BOUK_HIDES[k]]
            if parts then
                for i = 1, #parts do parts[i].tex:SetAlpha(on and 0 or 1) end
            end
        end
    end
    if not on then return HideBouk(f, trackW) end
    local ix = f.track and f.track[1] or 0
    local iy = f.track and f.track[2] or 0
    local cfg = f.cfg or {}
    local drain = not cfg.bouk_fill
    local white, red, ls, off, preview = BoukShares(f, p, trackW, ix, drain)
    local drawNow = addon_data.core.DrawTime()
    local multi = cfg.bouk_multi == true and MultiShare(drawNow)
    local aimed = not multi and cfg.bouk_aimed == true and AimShare(drawNow)
    if multi or aimed then white, red = 0, multi or aimed end
    f.asfBkMulti = multi and true or nil
    f.asfBkAimed = aimed and true or nil
    -- A cast from rest (an Aimed Shot opener) is never faded as idle.
    local a = (multi or aimed) and 1 or f.asfIdleA or 1
    -- "Two bands": two bars facing each other. The shot phase grows out from
    -- the middle; the reload drains back into it (or with "fill", grows in
    -- from both ends).
    local bands = cfg.bouk_bands and true or false
    local half = trackW / 2
    f.asfBkBands = bands
    local w, r = BoukTex(f, "asfBoukW"), BoukTex(f, "asfBoukR")
    -- Filled width at each end, for see-through fills (TrailBar).
    if bands then
        local e = drain and 0 or math.min(white, 1) * half
        f.asfBkL, f.asfBkR, f.asfBkLT, f.asfBkRT = e, e, f.asfBoukWL, w
    elseif drain then
        local lw = white > 0 and white or red
        f.asfBkL, f.asfBkR, f.asfBkLT, f.asfBkRT = math.min(lw, 1) * trackW, 0, white > 0 and w or r, nil
    else
        f.asfBkL, f.asfBkR, f.asfBkLT, f.asfBkRT = math.min(red, 1) * trackW, math.min(white, 1) * trackW, r, w
    end
    local wl, rl
    if bands then
        wl, rl = BoukTex(f, "asfBoukWL"), BoukTex(f, "asfBoukRL")
    else
        if f.asfBoukWL then BoukBar(f.asfBoukWL, 0, trackW, 1) end
        if f.asfBoukRL then BoukBar(f.asfBoukRL, 0, trackW, 1) end
    end
    BoukPaint(f, w, r, wl, rl)
    -- With two bands the right halves show the left's art flipped.
    w.asfMirror, r.asfMirror = bands or nil, bands or nil
    -- Anchored again only when the layout changes: a restyle (asfStyleGen),
    -- the track, Two bands or drain. Nothing else moves these.
    local rx = bands and ix + half or ix
    local layout = (bands and 1 or 0) + (drain and 2 or 0)
    local relayout = f.asfBkLayout ~= layout or f.asfBkLayoutGen ~= f.asfStyleGen
        or f.asfBkLayoutW ~= trackW or f.asfBkLayoutIx ~= ix or f.asfBkLayoutIy ~= iy
    if relayout then
        f.asfBkLayout, f.asfBkLayoutGen, f.asfBkLayoutW = layout, f.asfStyleGen, trackW
        f.asfBkLayoutIx, f.asfBkLayoutIy = ix, iy
        w:ClearAllPoints()
        if drain then
            w:SetPoint("TOPLEFT", f, "TOPLEFT", rx, -iy)
            w:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", rx, iy)
        else
            w:SetPoint("TOPRIGHT", f, "TOPRIGHT", -ix, -iy)
            w:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -ix, iy)
        end
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", f, "TOPLEFT", rx, -iy)
        r:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", rx, iy)
    end
    -- Exact widths for both phases. Each spans the whole bar quickly, and on
    -- whole pixels the steps were uneven, which looked like an uneven speed.
    local qw, qr, qwl, qrl
    local ex = true
    -- A shot phase pulled back to the line while you stand (out of reach, a
    -- red error, Auto Shot switched off) keeps its width and fades out over
    -- PULL_FADE instead of sliding back, as the other styles' fill does.
    -- Moves still drop it at once, and a shot or the idle fade never start
    -- it. One band in fill mode has its own cross-fade (CANCEL_FADE) below.
    local pk
    if drain or bands then
        local PULL_FADE = swing.PULL_FADE
        local now = addon_data.core.DrawTime()
        local at = swing.state.ranged.swungAt
        local shot = at and now - at < 0.05
        local prev = f.asfBkPrevRedD
        if prev and prev > 0.02 and red == 0 and f.asfZoneHeld and not player.moving
            and not shot and not multi and not aimed then
            f.asfBkPullAt, f.asfBkPullRed = now, prev
        end
        f.asfBkPrevRedD = red
        if f.asfBkPullAt then
            local k = (now - f.asfBkPullAt) / PULL_FADE
            if k >= 1 or red > 0 or player.moving or multi or aimed then f.asfBkPullAt = nil else pk = k end
        end
    end
    if bands then
        if relayout then
            wl:ClearAllPoints()
            if drain then
                wl:SetPoint("TOPRIGHT", f, "TOPLEFT", ix + half, -iy)
                wl:SetPoint("BOTTOMRIGHT", f, "BOTTOMLEFT", ix + half, iy)
            else
                wl:SetPoint("TOPLEFT", f, "TOPLEFT", ix, -iy)
                wl:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", ix, iy)
            end
            rl:ClearAllPoints()
            rl:SetPoint("TOPRIGHT", f, "TOPLEFT", ix + half, -iy)
            rl:SetPoint("BOTTOMRIGHT", f, "BOTTOMLEFT", ix + half, iy)
        end
        if drain then
            qw = BoukMid(w, white / 2, trackW, a, false, ex)
            qwl = BoukMid(wl, white / 2, trackW, a, true, ex)
        else
            qw = BoukBar(w, white / 2, trackW, a, true, ex)
            qwl = BoukBar(wl, white / 2, trackW, a, false, ex)
        end
        if pk then
            local fa = a * (1 - pk)
            BoukMid(r, f.asfBkPullRed / 2, trackW, fa, false, ex)
            BoukMid(rl, f.asfBkPullRed / 2, trackW, fa, true, ex)
            -- No pip on a fading bar.
            qr, qrl = nil, nil
        else
            qr = BoukMid(r, red / 2, trackW, a, false, ex)
            qrl = BoukMid(rl, red / 2, trackW, a, true, ex)
        end
    else
        -- Fill mode: a cancelled shot phase (moved, out of range, facing)
        -- turns the bar all white. Cross-fade over CANCEL_FADE instead of
        -- flashing in one frame, and the same in reverse when a shot phase
        -- starts from all white. Not on the shot's own frame, which empties
        -- the bar on purpose.
        local xk, sk
        if not drain then
            -- The same length as every other style's pull-back fade.
            local CANCEL_FADE = swing.PULL_FADE
            local now = addon_data.core.DrawTime()
            local at = swing.state.ranged.swungAt
            local shot = at and now - at < 0.05
            local prev, prevW = f.asfBkPrevRed, f.asfBkPrevWhite
            if prev and prev > 0.02 and red == 0 and white >= 0.99 and not shot then
                f.asfBkXAt, f.asfBkXRed, f.asfBkSAt = now, prev, nil
            elseif prevW and prevW >= 0.99 and white == 0 and red > 0 and not shot then
                f.asfBkSAt, f.asfBkXAt = now, nil
            end
            f.asfBkPrevRed, f.asfBkPrevWhite = red, white
            if f.asfBkXAt then
                local k = (now - f.asfBkXAt) / CANCEL_FADE
                if k >= 1 or red > 0 then f.asfBkXAt = nil else xk = k end
            end
            if f.asfBkSAt then
                local k = (now - f.asfBkSAt) / CANCEL_FADE
                if k >= 1 or white > 0 or red == 0 then f.asfBkSAt = nil else sk = k end
            end
        end
        if pk then
            qw = BoukBar(w, white, trackW, a, not drain, ex)
            BoukBar(r, f.asfBkPullRed, trackW, a * (1 - pk), false, ex)
            -- No pip on a fading bar.
            qr = nil
        elseif sk then
            -- Keep the white whole while it fades out under the shot phase.
            qw = BoukBar(w, 1, trackW, a * (1 - sk), not drain, ex)
            qr = BoukBar(r, red, trackW, a * sk, false, ex)
        else
            qw = BoukBar(w, white, trackW, xk and a * xk or a, not drain, ex)
            qr = BoukBar(r, xk and f.asfBkXRed or red, trackW, xk and a * (1 - xk) or a, false, ex)
        end
    end
    -- The centre line belongs to the frame like the border, so it only fades
    -- with the bar itself, not the fills.
    BoukCenterLine(f, cfg, bands, ix, half, 1)
    -- The pip sits on whichever edge is growing: the reload's, then the
    -- shot's. None on an empty or full bar. UpdateBars leaves it to us while
    -- this style is on.
    local pip = f.showSpark and f.spark
    -- Hidden out of combat unless you're shooting.
    local awake = player.inCombat or f.asfShooting or swing.preview or swing.panelPreview
    if pip and not awake then
        pip:SetShown(false)
        if bands and f.asfBkPip2 then f.asfBkPip2:SetShown(false) end
        f.asfSpark = nil
        pip = nil
    end
    if pip then
        local span = bands and half or trackW
        local ww, rw = math.min(white, 1) * span, math.min(red, 1) * span
        local rFrom = bands and half or 0
        if qw and white < 1 then
            pip:SetShown(true)
            if drain then
                pip:Place(w, "RIGHT", ww - qw, rFrom + ww, trackW - rFrom - ww)
            else
                pip:Place(w, "LEFT", -(ww - qw), trackW - ww, ww)
            end
        elseif qr and red < 1 then
            pip:SetShown(true)
            pip:Place(r, "RIGHT", rw - qr, rFrom + rw, trackW - rFrom - rw)
        else
            pip:SetShown(false)
        end
        -- Mirrored pip on the left half.
        local pip2 = bands and f.asfBkPip2
        if pip2 then
            if qwl and white < 1 then
                pip2:SetShown(true)
                if drain then
                    pip2:Place(wl, "LEFT", -(ww - qwl), half - ww, half + ww)
                else
                    pip2:Place(wl, "RIGHT", ww - qwl, ww, trackW - ww)
                end
            elseif qrl and red < 1 then
                pip2:SetShown(true)
                pip2:Place(rl, "LEFT", -(rw - qrl), half - rw, half + rw)
            else
                pip2:SetShown(false)
            end
            pip2:SetAlpha(a)
        end
        -- Let the normal bar decide again once this style is off.
        f.asfSpark = nil
    end
end

end

