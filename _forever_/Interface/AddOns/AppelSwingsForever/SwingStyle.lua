local _, addon_data = ...
local swing = addon_data.swing
local P = swing.P
local Unsnap, TEXT_PAD, ApplyTrack, PipOf, UseCastbarPip = P.Unsnap, P.TEXT_PAD, P.ApplyTrack, P.PipOf, P.UseCastbarPip

-- Where a text can sit: its own point, the bar's, then which way pad pushes.
local TEXT_SPOTS = {
    LEFT = { "LEFT", "LEFT", 1, 0 }, CENTER = { "CENTER", "CENTER", 0, 0 }, RIGHT = { "RIGHT", "RIGHT", -1, 0 },
    OUTSIDE_LEFT = { "RIGHT", "LEFT", -1, 0 }, OUTSIDE_RIGHT = { "LEFT", "RIGHT", 1, 0 },
    ABOVE = { "BOTTOM", "TOP", 0, 1 }, BELOW = { "TOP", "BOTTOM", 0, -1 },
}
-- pad: the gap from the bar's end when on the bar. halfH: for the timer,
-- a 1 px tall frame whose digits hang past it on both sides.
function swing.PlaceText(t, bar, pos, x, y, pad, halfH)
    local s = TEXT_SPOTS[pos] or TEXT_SPOTS.CENTER
    local gap = (pos == "OUTSIDE_LEFT" or pos == "OUTSIDE_RIGHT") and TEXT_PAD or pad
    t:ClearAllPoints()
    t:SetPoint(s[1], bar, s[2], s[3] * gap + (x or 0), s[4] * (2 + (halfH or 0)) + (y or 0))
end
local StyleWindupLine = P.StyleWindupLine

-- Styling a bar from its settings (ApplyStyle).


-- The main-hand fill in the queued colour while an attack is queued; tinted
-- even on untinted art, or the colour would not show. Off with
-- "Show queued attack" unticked (nil counts as on).
local function PaintMainFill(f, cfg, c)
    -- Both bands with "Two bands".
    local fill2 = f.twoBand and f.fill2
    if swing.queuedID and cfg.queue_tint ~= false then
        c = swing.QueuedColor(cfg)
        swing.PaintFill(f.fill, cfg.texture_atlas, cfg.texture_path, c, nil, true)
        if fill2 then swing.PaintFill(fill2, cfg.texture_atlas, cfg.texture_path, c, nil, true) end
    else
        swing.PaintFill(f.fill, cfg.texture_atlas, cfg.texture_path, c, cfg.atlas_raw, true)
        if fill2 then swing.PaintFill(fill2, cfg.texture_atlas, cfg.texture_path, c, cfg.atlas_raw, true) end
    end
    -- The pip's backing follows the fill's colour.
    if f.pip then f.pip:SetTint(c) end
    if f.pip2 then f.pip2:SetTint(c) end
end

function swing.RepaintQueued()
    local f = swing.bars and swing.bars.mh
    if not (f and f.cfg) then return end
    PaintMainFill(f, f.cfg, f.cfg.color or { 0.20, 0.85, 0.30, 1 })
    -- PaintFill set the boost's visibility itself; the ticker re-reads it.
    f.asfBoost = nil
end

-- Applied from the config panel; each bar is styled independently.
function swing.ApplyStyle(slot, cfg)
    local f = swing.bars[slot]
    if not f or not cfg then return end

    -- Held on the frame so the ticker can read it without a lookup.
    f.cfg = cfg
    f.asfStyleGen = (f.asfStyleGen or 0) + 1

    -- The Auto Shot line's spot, kept through a restyle at the same width
    -- (placed again in place, PlaceWindupLine): lost, the bar's first frame
    -- after each apply had no line, so a held fill flashed full and back on
    -- every step of a picker drag (a vibration).
    local same = f:GetWidth() == (cfg.width or 240)
    local keepX, keepX2 = same and f.asfLineX or nil, same and f.asfLineX2 or nil

    f:SetSize(cfg.width or 240, cfg.height or 18)

    local c = cfg.color or { 0.20, 0.85, 0.30, 1 }
    -- The power bar wears its power's colour, as Blizzard's bars do, unless a
    -- Fill colour was picked (power_color).
    if slot == "power" then c = swing.PowerFill(cfg) end
    if slot == "mh" then
        PaintMainFill(f, cfg, c)
    else
        swing.PaintFill(f.fill, cfg.texture_atlas, cfg.texture_path, c, cfg.atlas_raw, true)
    end

    local bg = cfg.bg_color or { 0, 0, 0, 0.6 }
    f.bg:SetVertexColor(1, 1, 1, 1)
    f.bg:SetColorTexture(bg[1], bg[2], bg[3], bg[4] or 0.6)

    -- The frame, background and border (Border style over the style's).
    swing.ApplyBorder(f, cfg, false)
    UseCastbarPip(f, cfg.pip_look)
    f.pip:SetColor(swing.Col(cfg.pip_color))
    -- Pip style None: no pip on this bar, so the Auto Shot line never steps
    -- aside for one (UpdateBars).
    -- The power and health bars have none: their fill's edge is the game's to draw.
    if cfg.pip_look == "none" or slot == "power" or slot == "health" then
        f.showSpark = false
        f.pip:Hide()
    end
    if slot == "mh" then PaintMainFill(f, cfg, c) else f.pip:SetTint(c) end

    -- After the art, which decides whether the fill runs inside the frame.
    ApplyTrack(f, f.fill)

    -- Two-band style: a second fill grows from the right end, meeting the
    -- first in the middle as the shot fires. Each band wears a pip on its
    -- inner edge.
    -- Ranged, and the melee bars too.
    -- Not under Bouk's style, which draws its own look over the whole bar
    -- (a save with both ticked from before they excluded each other).
    f.twoBand = (slot == "ranged" or slot == "mh" or slot == "oh") and cfg.two_band == true
        and not (slot == "ranged" and cfg.bouk_style)

    -- "Fill right to left" (cfg.fill_right, melee pages): the
    -- fill grows from the right toward the left, as Bouk's reload does, in
    -- the bar's own colour. Anchored and cropped as the two-band right band
    -- (UpdateBars). Two bands wins: it fills from both ends already.
    f.fromRight = (slot == "mh" or slot == "oh") and cfg.fill_right == true and not f.twoBand or nil
    if f.fromRight then
        local ix = f.track and f.track[1] or 0
        local iy = f.track and f.track[2] or 0
        f.fill:ClearAllPoints()
        f.fill:SetPoint("TOPRIGHT", f, "TOPRIGHT", -ix, -iy)
        f.fill:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -ix, iy)
    end
    if f.twoBand then
        if not f.fill2 then f.fill2 = Unsnap(f:CreateTexture(nil, "ARTWORK")) end
        f.fill2.asfMirror = true  -- the left band's art, flipped (SetFillWidth)
        swing.PaintFill(f.fill2, cfg.texture_atlas, cfg.texture_path, c, cfg.atlas_raw, true)
        local ix = f.track and f.track[1] or 0
        local iy = f.track and f.track[2] or 0
        f.fill2:ClearAllPoints()
        f.fill2:SetPoint("TOPRIGHT", f, "TOPRIGHT", -ix, -iy)
        f.fill2:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -ix, iy)
        if f.showSpark then
            PipOf(f, "pip2", cfg.pip_look)
            f.pip2:Fit(f)
            f.pip2:SetTint(c)
            f.pip2:SetColor(swing.Col(cfg.pip_color))
        end
        f.spark2 = f.showSpark and f.pip2 or nil
        if f.pip2 and not f.spark2 then f.pip2:Hide() end
    else
        f.spark2 = nil
        if f.pip2 then f.pip2:Hide() end
        if f.fill2 then
            f.fill2:Hide()
            if f.fill2.boost then f.fill2.boost:Hide() end
        end
        -- Bouk's style's "Two bands": a pip on each half (DrawBouk places
        -- this second one, on the left half).
        if slot == "ranged" and cfg.bouk_style and cfg.bouk_bands and f.showSpark then
            PipOf(f, "pip2", cfg.pip_look)
            f.pip2:Fit(f)
            f.pip2:SetTint(c)
            f.pip2:SetColor(swing.Col(cfg.pip_color))
            f.asfBkPip2 = f.pip2
        else
            f.asfBkPip2 = nil
        end
    end
    -- The label follows the track so it never sits under the frame's edge.
    local tx = (f.track and f.track[1] or 0) + TEXT_PAD
    local showTimer = cfg.show_timer == true
    local labelPos, timerPos = cfg.label_pos or "LEFT", cfg.timer_pos or "RIGHT"
    swing.PlaceText(f.text, f, labelPos, cfg.label_x, cfg.label_y, tx)
    -- With the timer on, a long label stops short of it; left-justified, as
    -- two anchored edges would centre it.
    f.text:SetJustifyH("LEFT")
    if showTimer and labelPos == "LEFT" and timerPos == "RIGHT" then
        f.text:SetPoint("RIGHT", f.timer, "LEFT", -TEXT_PAD, (cfg.label_y or 0) - (cfg.timer_y or 0))
    end

    local timerSize = cfg.timer_size or cfg.font_size or 11
    local fontPath = cfg.font_path or STANDARD_TEXT_FONT
    if fontPath then
        swing.SetFontSafe(f.text, fontPath, cfg.font_size or 11, cfg.font_flags, cfg.font_shadow)
        -- The timer's own font, size and outline (Fonts page), else the label's.
        f.timer:SetFontSpec(cfg.timer_font_path or fontPath, timerSize,
            cfg.timer_flags or cfg.font_flags, cfg.font_shadow)
    end
    swing.PlaceText(f.timer, f, timerPos, cfg.timer_x, cfg.timer_y, tx, timerSize / 2)
    -- The box: d.d, or d.dd with two decimals (right-click on Show timer), in
    -- this font.
    local two = cfg.timer_2dp == true
    f.asfTimerScale = two and 100 or 10
    f.asfTimerFmt = two and "%.2f" or "%.1f"
    f.timer:SetWidth(math.ceil(f.timer:Measure(two and "0.00" or "0.0")) + 1)
    local tc = cfg.font_color or { 1, 1, 1, 1 }
    f.text:SetTextColor(tc[1], tc[2], tc[3], tc[4] or 1)
    f.timer:SetTextColor(tc[1], tc[2], tc[3], tc[4] or 1)
    f.text:SetText(cfg.label or f.text:GetText())
    f.text:SetShown(cfg.show_label ~= false)
    f.timer:SetShown(showTimer)
    f.timer:SetText("")
    f.asfTimerUnits = nil

    if slot == "ranged" then
        StyleWindupLine(f, cfg)
        swing.StyleClip(cfg)
        swing.PrepLap(f)
    end
    if slot == "power" or slot == "health" then swing.StylePower(f, cfg, c) end

    -- The per-frame update remembers what it last set; everything above may
    -- have changed the real state, so it re-reads and re-sets all of it.
    f.asfShown, f.asfFill, f.asfBoost, f.asfSpark, f.asfTrackW = nil, nil, nil, nil, nil
    f.asfMobStatus = false  -- the enemy bar's text: set afresh (nil is a status)
    f.asfLineX, f.asfLineX2, f.asfBoost2 = keepX, keepX2, nil
    f.asfLineRedo = true
    f.asfLineHid = nil  -- the line's parts come back opaque (ClearParts)
end

