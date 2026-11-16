local _, addon_data = ...

local castbar = {}
addon_data.castbar = castbar

-- A plain castbar. AppelSwings' shot tracker is not ported: it relied on
-- COMBAT_LOG_EVENT_UNFILTERED and UnitRangedDamage, neither readable on Forever.

local BAR_W, BAR_H = 240, 20
-- Clear space between the bar track and its text, as on the swing bars.
-- Not rounded to whole pixels: the text looked too sharp and big that way.
local TEXT_PAD = 4
local ICON_GAP = 3

-- state.kind is nil when nothing is being cast.
local state = {
    kind = nil,          -- "cast" | "channel"
    startTime = 0,       -- seconds
    endTime = 0,         -- seconds
    castGUID = nil,      -- identity of the cast on screen
    spellID = nil,
}

-- A failed cast is shown as AppelSwings' castbar does: full, failed colour,
-- "Interrupted"/"Failed", for FAIL_HOLD, then faded out like any cast.
-- failUntil: end of the hold (0 = none), so the STOP that follows cannot
-- hide it early.
local FAIL_HOLD = 0.7
local failUntil = 0
-- What the timer last showed (in tenths or hundredths, shownScale) - reset
-- whenever the text is set elsewhere.
local shownUnits, shownScale

local frame = CreateFrame("Frame", "AppelSwingsForeverCastbar", UIParent)
frame:SetSize(BAR_W, BAR_H)
frame:SetPoint("CENTER", UIParent, "CENTER", 0, -281)
addon_data.swing.MakeDraggable(frame)
frame:Hide()
castbar.frame = frame

frame.bg = frame:CreateTexture(nil, "BACKGROUND")
frame.bg:SetAllPoints()
frame.bg:SetColorTexture(0, 0, 0, 0.6)

-- The spell icon. Icons are 64px art with a soft grey rim baked in, which
-- smears into a blur at bar size: the rim is cropped off (the inner 84%, as
-- unit frame addons do). Beside the bar a crisp 1px black edge is drawn in
-- its place; inside, the bar's own border frames it. Size and gap are whole
-- screen pixels (ApplyStyle), so the art is not resampled off the pixel grid.
local ICON_CROP = 0.08
frame.icon = frame:CreateTexture(nil, "ARTWORK")
frame.icon:SetSize(BAR_H, BAR_H)
frame.icon:SetPoint("RIGHT", frame, "LEFT", -ICON_GAP, 0)
frame.icon:SetTexCoord(ICON_CROP, 1 - ICON_CROP, ICON_CROP, 1 - ICON_CROP)
frame.iconEdge = frame:CreateTexture(nil, "ARTWORK", nil, -1)
frame.iconEdge:SetColorTexture(0, 0, 0, 1)
frame.iconEdge:Hide()

-- "Inside" (the default, as AppelSwings draws it): the icon fills the left
-- end of the track at the track's height, inside the bar's own border, and
-- the fill, name and latency zone start after it. "Beside": a separate square
-- left of the bar with its own 1px edge.
local iconInside = true

-- How far an inside icon pushes the track in; 0 beside, or with no icon.
local function IconInset()
    if iconInside and frame.icon:IsShown() then return frame.icon:GetWidth() end
    return 0
end

-- The fill's track: left offset and width, past an inside icon. Used instead
-- of swing.Track everywhere in this file.
local function Track()
    local ix, w = addon_data.swing.Track(frame)
    local inset = IconInset()
    return ix + inset, w - inset
end

-- The end the latency zone is shown at ("LEFT" on a channel, "RIGHT" on a
-- cast), or nil: the name and timer sit beside the zone, never on it.
local lagSide

-- The name's left edge and the timer's right edge: the track's ends (the left
-- past an inside icon), or beside the latency zone at its end.
local function CustomSpot(c, prefix)
    return c and (c[prefix .. "_pos"] or (c[prefix .. "_x"] or 0) ~= 0 or (c[prefix .. "_y"] or 0) ~= 0)
end
local function AnchorText()
    local ix = frame.track and frame.track[1] or 0
    local c = frame.asfTextCfg
    if CustomSpot(c, "label") then
        local pos = c.label_pos or "LEFT"
        addon_data.swing.PlaceText(frame.name, frame, pos, c.label_x, c.label_y, ix + (pos == "LEFT" and IconInset() or 0) + TEXT_PAD)
    elseif lagSide == "LEFT" then
        frame.name:SetPoint("LEFT", frame.lag, "RIGHT", TEXT_PAD, 0)
    else
        frame.name:SetPoint("LEFT", frame, "LEFT", ix + IconInset() + TEXT_PAD, 0)
    end
    if CustomSpot(c, "timer") then
        local pos = c.timer_pos or "RIGHT"
        addon_data.swing.PlaceText(frame.timer, frame, pos, c.timer_x, c.timer_y, ix + (pos == "LEFT" and IconInset() or 0) + TEXT_PAD,
            (c.timer_size or c.font_size or 11) / 2)
    elseif lagSide == "RIGHT" then
        frame.timer:ClearAllPoints()
        frame.timer:SetPoint("RIGHT", frame.lag, "LEFT", -TEXT_PAD, 0)
    else
        frame.timer:ClearAllPoints()
        frame.timer:SetPoint("RIGHT", frame, "RIGHT", -(ix + TEXT_PAD), 0)
    end
end

-- Re-anchors the fill and the name's left edge when the inset changes (an
-- icon appearing or going, or a restyle).
local laidInset
local function LayoutForIcon()
    local inset = IconInset()
    if inset == laidInset then return end
    laidInset = inset
    local ix = frame.track and frame.track[1] or 0
    local iy = frame.track and frame.track[2] or 0
    frame.fill:ClearAllPoints()
    frame.fill:SetPoint("TOPLEFT", frame, "TOPLEFT", ix + inset, -iy)
    frame.fill:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", ix + inset, iy)
    AnchorText()
end

-- Plain SetTexture only: this client allows no filter finer than LINEAR,
-- and asking for TRILINEAR is an engine assert that crashes the game (not a
-- Lua error, so pcall cannot catch it).
local function ShowIcon(tex)
    if tex then
        frame.icon:SetTexture(tex)
        -- Re-set after the texture, so a client that resets it keeps the crop.
        frame.icon:SetTexCoord(ICON_CROP, 1 - ICON_CROP, ICON_CROP, 1 - ICON_CROP)
    end
    frame.icon:SetShown(tex ~= nil)
    -- Inside, the bar's border frames it; beside, it gets its own edge.
    frame.iconEdge:SetShown(tex ~= nil and not iconInside)
    LayoutForIcon()
end

-- The options' stand-in wears a sample icon when "Show icon" is ticked.
local PREVIEW_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"
local function PreviewIcon(cfg)
    ShowIcon(cfg and cfg.show_icon and PREVIEW_ICON or nil)
end

frame.fill = frame:CreateTexture(nil, "ARTWORK")
frame.fill:SetPoint("TOPLEFT")
frame.fill:SetPoint("BOTTOMLEFT")
frame.fill:SetWidth(1)
addon_data.swing.Unsnap(frame.fill)

frame.name = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
frame.name:SetPoint("LEFT", 4, 0)

-- Tabular digits (SwingArt.lua), so the number never jitters.
frame.timer = addon_data.swing.NewTimerText(frame)
frame.timer:SetPoint("RIGHT", -4, 0)
-- A long spell name stops at the timer instead of running under it.
frame.name:SetPoint("RIGHT", frame.timer, "LEFT", -4, 0)
frame.name:SetJustifyH("LEFT")
frame.name:SetWordWrap(false)
-- The name and timer on a layer of their own, kept above the pip's
-- (ApplyStyle): the pip passes under the text, never over it.
frame.textLayer = CreateFrame("Frame", nil, frame)
frame.textLayer:SetAllPoints(frame)
frame.name:SetParent(frame.textLayer)
frame.timer:SetParent(frame.textLayer)

-- The pip on the fill's moving edge, as the swing bars wear it: shown only
-- while a cast fills or a channel drains, never on an empty or full bar.
local function Pip(on)
    if frame.spark then frame.spark:SetShown(on and true or false) end
end

function castbar.ApplyStyle(cfg)
    if not cfg then return end
    frame:SetSize(cfg.width or 240, cfg.height or 20)
    local core = addon_data.core
    local px = core.PixelSize()
    iconInside = not cfg.icon_beside

    local bg = cfg.bg_color or { 0, 0, 0, 0.6 }
    frame.bg:SetVertexColor(1, 1, 1, 1)
    frame.bg:SetColorTexture(bg[1], bg[2], bg[3], bg[4] or 0.6)

    castbar.texture_path = cfg.texture_path
    castbar.texture_atlas = cfg.texture_atlas

    -- The frame, background, border and pip, as on the swing bars.
    local sw = addon_data.swing
    sw.ApplyBorder(frame, cfg, false)
    sw.UseCastbarPip(frame, cfg.pip_look)
    frame.pip:SetColor(sw.Col(cfg.pip_color))
    local pipLevel = frame.asfPipHost and frame.asfPipHost:GetFrameLevel() or frame:GetFrameLevel()
    frame.textLayer:SetFrameLevel(pipLevel + 1)
    -- Pip style None.
    if cfg.pip_look == "none" then
        frame.pip:Hide()
        frame.spark = nil
    end
    sw.ApplyTrack(frame, frame.fill)
    -- Name and timer follow the track so they never slide under the frame.
    local ix = frame.track and frame.track[1] or 0
    local iy = frame.track and frame.track[2] or 0
    frame.asfTextCfg = cfg
    frame.name:ClearAllPoints()
    AnchorText()
    if not CustomSpot(cfg, "label") and not CustomSpot(cfg, "timer") then
        frame.name:SetPoint("RIGHT", frame.timer, "LEFT", -TEXT_PAD, 0)
    end

    -- The icon, after the track is known: inside, a square the track's height
    -- at its left end; beside, a bar-height square left of the bar.
    frame.icon:ClearAllPoints()
    frame.iconEdge:ClearAllPoints()
    if iconInside then
        local side = math.max(core.QuantizePx((cfg.height or 20) - 2 * iy), px)
        frame.icon:SetSize(side, side)
        frame.icon:SetPoint("TOPLEFT", frame, "TOPLEFT", ix, -iy)
        frame.iconEdge:Hide()
    else
        local side = math.max(core.QuantizePx(cfg.height or 20), px)
        frame.icon:SetSize(side, side)
        frame.icon:SetPoint("RIGHT", frame, "LEFT", -core.QuantizePx(ICON_GAP), 0)
        frame.iconEdge:SetPoint("TOPLEFT", frame.icon, "TOPLEFT", -px, px)
        frame.iconEdge:SetPoint("BOTTOMRIGHT", frame.icon, "BOTTOMRIGHT", px, -px)
        frame.iconEdge:SetShown(frame.icon:IsShown())
    end
    laidInset = nil
    LayoutForIcon()
    -- Ticking "Show icon" with the options open shows it on the stand-in.
    if (castbar.preview or castbar.editPreview) and not state.kind then PreviewIcon(cfg) end

    local fontPath = cfg.font_path or STANDARD_TEXT_FONT
    sw.SetFontSafe(frame.name, fontPath, cfg.font_size or 11, cfg.font_flags, cfg.font_shadow)
    -- The timer's own font, size and outline (Fonts page), else the label's.
    frame.timer:SetFontSpec(cfg.timer_font_path or fontPath, cfg.timer_size or cfg.font_size or 11,
        cfg.timer_flags or cfg.font_flags, cfg.font_shadow)
    -- The timer in a fixed box, so the spell name's end does not shift as
    -- the digits change: sized for dd.d (dd.dd with two decimals) in this
    -- font. No box with the timer off.
    if cfg.show_timer then
        frame.timer:SetWidth(math.ceil(frame.timer:Measure(cfg.timer_2dp and "00.00" or "00.0")) + 1)
    else
        frame.timer:SetWidth(0.1)
    end
    frame.timer:SetText("")
    shownUnits = nil
    local tc = cfg.font_color or { 1, 1, 1, 1 }
    frame.name:SetTextColor(tc[1], tc[2], tc[3], tc[4] or 1)
    frame.timer:SetTextColor(tc[1], tc[2], tc[3], tc[4] or 1)
end

-- The fill drawn w wide: a see-through fill (its colour's opacity below
-- 0.95) cuts the background away under it (swing.TrailBehind). nil w: whole.
local function Trail(w)
    local sw = addon_data.swing
    if not w or (frame.fill.asfColA or 1) >= 0.95 then
        sw.Untrail(frame)
        return
    end
    local ix, trackW = Track()
    sw.TrailBehind(frame, ix, trackW, w, true, 0, false)
end

local function SetFillColor(c)
    addon_data.swing.PaintFill(frame.fill, castbar.texture_atlas, castbar.texture_path, c, nil, true)
    -- The pip's backing follows the fill's colour.
    if frame.pip then frame.pip:SetTint(c) end
end

-- Filled at login (SettingsDefaults.lua's config.DB), before any cast can start.
local function Settings()
    return AppelSwingsForeverDB.castbar
end

-- Latency bar (show_latency; off unless ticked), drawn as Quartz draws it:
-- your latency as a red zone at the end of a cast (behind the fill, which
-- covers it as the cast runs) or at the start end of a channel (over the
-- fill), with its "123ms" under the castbar.
--
-- The latency is the game's own world latency (GetNetStats), the figure in
-- its network display. A cast's own events cannot give it on this client:
-- the castbar starts locally the moment you cast, so SENT and START arrive
-- together (0ms), and Quartz's key-press timing measured whatever event
-- came before (a different size every press).
castbar.LATENCY_COLOR = { 1, 0, 0, 0.6 }

-- Seconds, or nil when the client reports none yet.
local function NetLatency()
    if not GetNetStats then return nil end
    local _, _, home, world = GetNetStats()
    -- A hidden value counts as none: comparing one errors (as swing.Ping).
    local function Ms(v)
        if type(v) ~= "number" or (issecretvalue and issecretvalue(v)) then return nil end
        return v > 0 and v or nil
    end
    local ms = Ms(world) or Ms(home)
    return ms and ms / 1000 or nil
end

frame.lag = frame:CreateTexture(nil, "BACKGROUND", nil, 7)
frame.lag:Hide()
frame.lagText = frame:CreateFontString(nil, "OVERLAY")
frame.lagText:Hide()

local function HideLag()
    frame.lag:Hide()
    frame.lagText:Hide()
    if lagSide then
        lagSide = nil
        AnchorText()
    end
end

-- secs: the latency; span: the cast's length. Either missing hides it.
local function ShowLag(kind, secs, span)
    local s = Settings()
    if not (s.show_latency and secs and secs > 0 and span and span > 0) then
        HideLag()
        return
    end
    local ix, trackW = Track()
    local iy = frame.track and frame.track[2] or 0
    -- Whole screen pixels, as the fill is: its edge and the fill's never
    -- disagree by a sliver.
    local w = addon_data.core.QuantizePx(math.min(secs / span, 1) * trackW)
    if w < 1 then
        HideLag()
        return
    end
    local c = addon_data.swing.Col(s.latency_color, castbar.LATENCY_COLOR)
    frame.lag:SetColorTexture(c[1], c[2], c[3], c[4] or 1)
    local channel = kind == "channel"
    local side = channel and "LEFT" or "RIGHT"
    -- The left end starts past an inside icon; the right end is the track's
    -- own edge, which the icon does not move.
    local x = channel and ix or -(frame.track and frame.track[1] or 0)
    frame.lag:SetDrawLayer(channel and "OVERLAY" or "BACKGROUND", channel and -1 or 7)
    frame.lag:ClearAllPoints()
    frame.lag:SetPoint("TOP" .. side, frame, "TOP" .. side, x, -iy)
    frame.lag:SetPoint("BOTTOM" .. side, frame, "BOTTOM" .. side, x, iy)
    frame.lag:SetWidth(w)
    frame.lag:Show()
    -- The name (channel) or timer (cast) moves to the zone's inner edge.
    lagSide = side
    AnchorText()
    -- The label (s.latency_text): nil under the castbar, "above" over it,
    -- "side" outside the bar's end at the zone, "off" the zone alone. Clear
    -- of the border; under and over, lined up with the zone's outer end so a
    -- narrow zone's label stays within the bar.
    -- Quartz's small grey with a soft shadow, a size up and brighter.
    local where = s.latency_text
    if where == "off" then
        frame.lagText:Hide()
        return
    end
    local clear = iy + (frame.borderOut or 0) + 2
    frame.lagText:ClearAllPoints()
    if where == "above" then
        frame.lagText:SetPoint("BOTTOM" .. side, frame.lag, "TOP" .. side, 0, clear)
    elseif where == "side" then
        local out = (frame.borderOutX or frame.borderOut or 0) + 4
        local away = side == "RIGHT" and "LEFT" or "RIGHT"
        frame.lagText:SetPoint(away, frame, side, side == "RIGHT" and out or -out, 0)
    else
        frame.lagText:SetPoint("TOP" .. side, frame.lag, "BOTTOM" .. side, 0, -clear)
    end
    frame.lagText:SetJustifyH(side)
    -- Its own size and outline (Fonts page), else Quartz's small 9.
    local lagFlags = s.latency_flags or ""
    addon_data.swing.SetFontSafe(frame.lagText, s.font_path or STANDARD_TEXT_FONT, s.latency_size or 9,
        lagFlags, s.font_shadow)
    frame.lagText:SetShadowColor(0, 0, 0, 1)
    -- Its soft shadow, unless the shadow is unticked.
    if s.font_shadow ~= false then frame.lagText:SetShadowOffset(0.8, -0.8) end
    frame.lagText:SetTextColor(0.85, 0.85, 0.85, 1)
    frame.lagText:SetText(string.format("%dms", math.floor(secs * 1000 + 0.5)))
    frame.lagText:Show()
end

-- While the options window is open the bar shows full as a draggable stand-in.
local function ShowPreview()
    -- In edit mode it shows even with Blizzard's castbar in use (dimmed
    -- there), so it can be found, moved and switched back on.
    if not (castbar.preview or castbar.editPreview) or state.kind then return end
    if castbar.use_blizzard and not castbar.editPreview then return end
    SetFillColor(Settings().color_cast)
    local _, trackW = Track()
    addon_data.swing.SetFillWidth(frame.fill, trackW, trackW)
    frame.fill:Show()
    Trail(trackW)
    Pip(false)
    -- A sample zone, so it can be seen and coloured.
    ShowLag("cast", 0.24, 2)
    frame.name:SetText("Castbar")
    shownUnits = nil
    frame.timer:SetText("")
    PreviewIcon(Settings())
    frame:Show()
end

-- Edit mode's stand-in (EditMode.lua): shown whatever the castbar setting.
function castbar.SetEditPreview(on)
    castbar.editPreview = on and true or false
    if castbar.editPreview then
        ShowPreview()
    elseif castbar.use_blizzard or (not castbar.preview and not state.kind) then
        frame:Hide()
    end
end

function castbar.SetPreview(on)
    castbar.preview = on and true or false
    if castbar.preview then
        ShowPreview()
    elseif not state.kind and failUntil == 0 then
        frame:Hide()
    end
end

-- There the moment a cast starts; when it ends the bar fades out over FADE
-- (see Update). Only its alpha changes, never its size, so a cast starting
-- mid-fade (a run of bandages) just brings it back whole. With the options
-- preview open the bar goes straight back to the preview.
local FADE = 0.2  -- the swing bars' BAR_FADE (SwingBars.lua)
local fadeAt = 0   -- when the fade began; 0 = not fading

local function ShowForCast()
    fadeAt = 0
    frame:SetAlpha(1)
    frame:Show()
end

local function HideAfterCast()
    if castbar.preview or not frame:IsShown() then
        fadeAt = 0
        frame:SetAlpha(1)
        frame:Hide()
        ShowPreview()
        return
    end
    fadeAt = GetTime()
end

-- A value the client hides (a secret: in a dungeon or raid on Forever).
-- Comparing or testing one throws, so it is checked for first.
local function Hidden(v) return issecretvalue ~= nil and issecretvalue(v) end

-- Engine mode, for a cast whose times are hidden: the game draws it, as
-- EllesmereUI does. The cast's duration object goes to a status bar, whose
-- fill the engine animates (pushback too), and a duration text binding
-- writes the countdown. Lua never reads the times, so there is no latency
-- zone and no pip. Readable casts keep the drawing above. state.engine: on.
-- eng: { bar, top, text, bind, proxy } once built, false where unsupported.
local eng
local function Engine()
    if eng ~= nil then return eng or nil end
    eng = false
    if not (C_DurationUtil and C_DurationUtil.CreateDurationTextBinding and C_StringUtil
        and C_StringUtil.CreateNumericRuleFormatter and Enum and Enum.StatusBarTimerDirection
        and Enum.NumericRuleFormatRounding and UnitCastingDuration and UnitChannelDuration) then
        return nil
    end
    local bar = CreateFrame("StatusBar", nil, frame)
    if not bar.SetTimerDuration then return nil end
    bar:SetMinMaxValues(0, 1)
    bar:Hide()
    -- The name and countdown above the engine's fill.
    local top = CreateFrame("Frame", nil, frame)
    top:SetAllPoints()
    top:SetFrameLevel(bar:GetFrameLevel() + 1)
    -- A font before any SetText: Forever errors on a FontString without one.
    local text = top:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    local fmt = C_StringUtil.CreateNumericRuleFormatter()
    local bind = C_DurationUtil.CreateDurationTextBinding()
    local ok = pcall(function()
        fmt:SetBreakpoints({ { threshold = 0, format = "%.1f", rounding = Enum.NumericRuleFormatRounding.Nearest } })
        bind:SetFontString(text)
        bind:SetFormatter(fmt)
        bind:SetUpdateInterval(0.05)
        bind:SetExpiredText("")
        bind:SetZeroDurationText("")
        bind:SetEnabled(false)
    end)
    if not ok then return nil end
    frame.name:SetParent(top)
    eng = { bar = bar, top = top, text = text, bind = bind, proxy = { status = bar } }
    return eng
end

local function EngineEnd()
    if not state.engine then return end
    state.engine = nil
    eng.bar:Hide()
    eng.bind:SetEnabled(false)
    eng.text:SetText("")
    frame.fill:Show()
    frame.timer:Show()
end

-- true when the engine took the cast.
local function EngineBegin(kind, name, icon)
    local e = Engine()
    if not e then return false end
    local dur = (kind == "channel" and UnitChannelDuration or UnitCastingDuration)("player")
    if not dur then return false end
    local s = Settings()
    local c = (kind == "channel") and s.color_channel or s.color_cast
    -- The plain fill too, so the bar fades out in the cast's colour after.
    SetFillColor(c)
    HideLag()
    Pip(false)
    ShowIcon(s.show_icon and not Hidden(icon) and icon or nil)
    local ix, trackW = Track()
    local iy = frame.track and frame.track[2] or 0
    e.bar:ClearAllPoints()
    e.bar:SetPoint("TOPLEFT", frame, "TOPLEFT", ix, -iy)
    e.bar:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", ix, iy)
    e.bar:SetWidth(trackW)
    addon_data.swing.PaintStatus(e.proxy, s, c)
    local D = Enum.StatusBarTimerDirection
    if not pcall(e.bar.SetTimerDuration, e.bar, dur, nil, kind == "channel" and D.RemainingTime or D.ElapsedTime) then
        return false
    end
    if e.bar.SetToTargetValue then e.bar:SetToTargetValue() end
    e.bar:Show()
    frame.fill:Hide()
    Trail(nil)  -- the engine's fill is not cut against
    frame.name:SetText(name)
    frame.timer:SetText("")
    frame.timer:Hide()
    if s.show_timer then
        local sw = addon_data.swing
        sw.SetFontSafe(e.text, s.timer_font_path or s.font_path or STANDARD_TEXT_FONT, s.timer_size or s.font_size or 11,
            s.timer_flags or s.font_flags, s.font_shadow)
        local tc = s.font_color or { 1, 1, 1, 1 }
        e.text:SetTextColor(tc[1], tc[2], tc[3], tc[4] or 1)
        e.text:ClearAllPoints()
        e.text:SetPoint("RIGHT", frame, "RIGHT", -((frame.track and frame.track[1] or 0) + TEXT_PAD), 0)
        e.bind:SetDuration(dur)
        e.bind:SetEnabled(true)
        e.bind:UpdateFontString()
    end
    failUntil = 0
    state.kind, state.engine = kind, true
    shownUnits = nil
    ShowForCast()
    return true
end

local function Clear()
    EngineEnd()
    HideLag()
    Pip(false)
    -- A cast that finished fades out full, as Blizzard's does; a channel
    -- ends empty. The timer is done either way.
    if state.kind == "cast" then
        local _, trackW = Track()
        addon_data.swing.SetFillWidth(frame.fill, trackW, trackW)
        Trail(trackW)
    else
        Trail(nil)
    end
    shownUnits = nil
    frame.timer:SetText("")
    state.kind = nil
    state.castGUID = nil
    state.spellID = nil
    state.multiIntAt = nil
    if failUntil == 0 then
        HideAfterCast()
    end
end

-- Some of the game's own casts carry a placeholder in their name: opening
-- chests and quest items is "Opening - No Text". Shown as just "Opening".
-- A hidden name is passed on untouched (it can't be read or changed).
local function CastName(name)
    if type(name) ~= "string" or Hidden(name) then return name end
    return (name:gsub("%s*%-%s*No Text%s*$", ""))
end

-- UNIT_SPELLCAST_* carry no timing, so the cast's window comes from
-- UnitCastingInfo / UnitChannelInfo, which return milliseconds.
local function Begin(kind)
    -- Blizzard's castbar shows the cast. Ours may still be on screen as edit
    -- mode's dimmed stand-in, which must stay a stand-in.
    if castbar.use_blizzard then return end
    local name, _, icon, startMS, endMS
    if kind == "channel" then
        name, _, icon, startMS, endMS = UnitChannelInfo("player")
    else
        name, _, icon, startMS, endMS = UnitCastingInfo("player")
    end
    -- Hidden times: the engine draws it, or nothing can.
    if Hidden(name) or Hidden(startMS) or Hidden(endMS) then
        if not EngineBegin(kind, CastName(name), icon) then Clear() end
        return
    end
    EngineEnd()
    if not name or not startMS or not endMS then
        Clear()
        return
    end

    failUntil = 0
    state.multiIntAt = nil
    state.kind = kind
    shownUnits = nil
    state.startTime = startMS / 1000
    state.endTime = endMS / 1000

    local s = Settings()
    local c = (kind == "channel") and s.color_channel or s.color_cast
    SetFillColor(c)
    ShowLag(kind, NetLatency(), state.endTime - state.startTime)
    frame.name:SetText(CastName(name))

    ShowIcon(s.show_icon and icon or nil)

    if not castbar.use_blizzard then ShowForCast() end
end

-- The red "Failed" / "Interrupted" look, held for FAIL_HOLD.
local function ShowFail(failed)
    state.multiIntAt = nil
    EngineEnd()
    -- Blizzard's castbar shows it instead; a failure state here would never
    -- run out (Update skips the hidden bar).
    if castbar.use_blizzard then
        state.kind = nil
        return
    end
    HideLag()
    Pip(false)
    SetFillColor(Settings().color_failed)
    local _, trackW = Track()
    addon_data.swing.SetFillWidth(frame.fill, trackW, trackW)
    Trail(trackW)
    frame.name:SetText(failed and (FAILED or "Failed") or (INTERRUPTED or "Interrupted"))
    shownUnits = nil
    frame.timer:SetText("")
    state.kind = nil
    failUntil = GetTime() + FAIL_HOLD
    ShowForCast()
end

-- A Multi-Shot press the game refused straight away was never a cast: it
-- goes without a trace, not filled up as if it had gone off.
local function QuietHide()
    state.multiIntAt = nil
    EngineEnd()
    HideLag()
    Pip(false)
    Trail(nil)
    shownUnits = nil
    frame.timer:SetText("")
    state.kind, state.castGUID, state.spellID = nil, nil, nil
    failUntil, fadeAt = 0, 0
    frame:SetAlpha(1)
    frame:Hide()
    ShowPreview()
end
-- A refusal comes in the same frame (cooldown, range) or from the server
-- one ping later.
local MULTI_REFUSED = 0.05
-- An interrupted Multi-Shot often still goes off 0.05-0.1s later; it only
-- shows as interrupted once this passes without it.
local MULTI_WAIT = 0.2

-- Only the cast on screen can fail (FAILED fires for any rejected attempt),
-- as in Blizzard's castbar.
local function Fail(failed, castGUID, spellID)
    if not state.kind then return end
    -- Hidden IDs cannot be compared: the failure is taken as the cast's.
    if not (Hidden(castGUID) or Hidden(state.castGUID)) then
        if state.castGUID and castGUID and castGUID ~= state.castGUID then return end
    end
    if not (Hidden(spellID) or Hidden(state.spellID)) then
        if state.spellID and spellID and spellID ~= state.spellID then return end
    end
    -- Pressing a channel again mid-channel (Eagle Eye) fails the press, with
    -- the same spell, while the channel goes on: only a channel that has
    -- stopped can fail. Hidden: taken as still going.
    if state.kind == "channel" then
        local going = UnitChannelInfo("player")
        if Hidden(going) or going then return end
    end
    -- Multi-Shot is drawn from the press.
    if addon_data.swing.IsMultiShot(state.spellID) then
        local sw = addon_data.swing
        if GetTime() - state.startTime <= sw.Ping() + MULTI_REFUSED then return QuietHide() end
        -- Wait to see if it goes off anyway (Update).
        if not failed then
            state.multiIntAt = state.multiIntAt or GetTime()
            return
        end
    end
    ShowFail(failed)
end

-- Blizzard's casting bar is hidden while ours is in use, and restored on switch
-- back, through its own CastingBarMixin:SetUnit: SetUnit(nil) unregisters its
-- cast events and hides it, SetUnit("player") puts them back. SetUnit is
-- Blizzard's Lua, so called from here it runs as this addon and the fields it
-- writes on the frame are tainted. That frame belongs to Edit Mode, so it is
-- only ever touched out of combat: a change asked for in combat (a /reload
-- mid-fight) waits until the fight ends.
-- Forever has the modern PlayerCastingBarFrame (checked in game).
local blizzHidden, blizzPending = false, false

local function SyncBlizzardBar()
    local bcb = PlayerCastingBarFrame
    if not (bcb and bcb.SetUnit) then return end
    local hide = not castbar.use_blizzard
    if hide == blizzHidden then
        blizzPending = false
        return
    end
    if InCombatLockdown() then
        blizzPending = true
        return
    end
    blizzPending = false
    if hide then
        pcall(bcb.SetUnit, bcb, nil)
    else
        pcall(bcb.SetUnit, bcb, "player", true, false)
    end
    blizzHidden = hide
end
addon_data.core.RegisterEvent("PLAYER_REGEN_ENABLED", function()
    if blizzPending then SyncBlizzardBar() end
end)

function castbar.SetUseBlizzard(useBlizzard)
    castbar.use_blizzard = useBlizzard and true or false
    -- Switching either way drops a failure or fade still showing.
    failUntil, fadeAt = 0, 0
    frame:SetAlpha(1)

    if castbar.use_blizzard then
        if castbar.editPreview then ShowPreview() else frame:Hide() end
    else
        ShowPreview()
    end
    SyncBlizzardBar()
end

local function Update()
    if not frame:IsShown() then return end
    local now = addon_data.core.DrawTime()

    -- Between casts: a failure held until failUntil, then the fade out.
    if not state.kind then
        if failUntil > 0 and now >= failUntil then
            failUntil = 0
            HideAfterCast()
        end
        if fadeAt > 0 then
            local t = (now - fadeAt) / FADE
            if t >= 1 then
                fadeAt = 0
                frame:Hide()
                frame:SetAlpha(1)
                ShowPreview()
            else
                frame:SetAlpha(1 - t)
            end
        end
        return
    end
    -- The engine draws it, and STOP ends it.
    if state.engine then return end

    -- An interrupted Multi-Shot that didn't go off after all.
    if state.multiIntAt and GetTime() - state.multiIntAt >= MULTI_WAIT then
        ShowFail(false)
        return
    end

    local span = state.endTime - state.startTime
    if span <= 0 then
        Clear()
        return
    end

    local remaining = state.endTime - now
    if remaining <= 0 then
        -- Waiting on an interrupted Multi-Shot: it sits full until it's known.
        if not state.multiIntAt then
            Clear()
            return
        end
        remaining = 0
    end

    -- A channel drains right to left; a cast fills left to right.
    local p = (now - state.startTime) / span
    if p < 0 then p = 0 end
    if p > 1 then p = 1 end
    if state.kind == "channel" then p = 1 - p end
    local _, trackW = Track()
    local w = math.min(math.max(1, trackW * p), trackW)
    -- Exact, not whole pixels, as the swing bars: rounded, a
    -- slow fill moved only every second or third frame, which read as an
    -- uneven speed with the pip off. A column pip glides with it (Glow:Place).
    local q = addon_data.swing.SetFillWidth(frame.fill, w, trackW, false, true)
    Trail(q)
    Pip(p > 0 and p < 1)
    -- The pip glides at the true edge, so a long cast (a Hearthstone) does
    -- not step a pixel at a time.
    if frame.spark then frame.spark:Place(frame.fill, "RIGHT", w - q, w, trackW - w) end

    -- Only reformatted when the shown digit changes. One decimal, or two
    -- when right-clicked on ("timer_2dp"); rounded rather than truncated.
    local s = Settings()
    if s.show_timer then
        local scale = s.timer_2dp and 100 or 10
        local units = math.floor(remaining * scale + 0.5)
        if units ~= shownUnits or scale ~= shownScale then
            shownUnits, shownScale = units, scale
            frame.timer:SetText(string.format(scale == 100 and "%.2f" or "%.1f", units / scale))
        end
    elseif shownUnits ~= nil then
        shownUnits = nil
        frame.timer:SetText("")
    end
end

addon_data.core.tickers.castbar = Update

addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_START", function(_, castGUID, spellID)
    -- Left to the ranged bar when Bouk's style shows Aimed Shot there.
    local sw = addon_data.swing
    local r = sw.bars and sw.bars.ranged and sw.bars.ranged.cfg
    if r and r.bouk_style and r.bouk_aimed == true and not r.hidden and sw.IsAimedShot(spellID)
        and sw.AimedReadable() then return end
    state.castGUID, state.spellID = castGUID, spellID
    Begin("cast")
end)
-- No cast start or casting info comes for Multi-Shot, so it's drawn from SENT.
-- Left to the ranged bar when Bouk's style shows it there.
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_SENT", function(_, _, castGUID, spellID)
    local sw = addon_data.swing
    if castbar.use_blizzard or state.kind or not sw.IsMultiShot(spellID) or sw.player.moving then return end
    local s = Settings()
    if s.show_multishot == false then return end
    local rb = sw.bars and sw.bars.ranged
    local r = rb and rb.cfg
    if r and r.bouk_style and r.bouk_multi == true then return end
    local info = C_Spell and C_Spell.GetSpellInfo and C_Spell.GetSpellInfo(spellID)
    EngineEnd()
    failUntil = 0
    state.multiIntAt = nil
    state.castGUID, state.spellID, state.kind = castGUID, spellID, "cast"
    shownUnits = nil
    state.startTime = GetTime()
    state.endTime = state.startTime + sw.MultiCastLen()
    SetFillColor(sw.Col(s.multi_color) or sw.MULTI_COLOR)
    HideLag()
    frame.name:SetText(info and info.name or "Multi-Shot")
    ShowIcon(s.show_icon and info and info.iconID or nil)
    ShowForCast()
end)
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_CHANNEL_START", function(_, castGUID, spellID)
    state.castGUID, state.spellID = castGUID, spellID
    Begin("channel")
end)

-- Pushback moves the cast's real end time.
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_DELAYED", function()
    if state.kind == "cast" then Begin("cast") end
end)
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_CHANNEL_UPDATE", function()
    if state.kind == "channel" then Begin("channel") end
end)
-- Only the cast on screen may end it: Auto Shot fires SUCCEEDED on every shot,
-- and a trinket can be used mid-cast.
local function IsOurCast(castGUID)
    -- Hidden IDs cannot be compared: a STOP is taken as the cast's.
    if Hidden(castGUID) or Hidden(state.castGUID) then return true end
    return not (state.castGUID and castGUID and castGUID ~= state.castGUID)
end

addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_STOP", function(_, castGUID)
    if IsOurCast(castGUID) then Clear() end
end)
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_CHANNEL_STOP", function(_, castGUID)
    if IsOurCast(castGUID) then Clear() end
end)
-- SUCCEEDED can fire at the START of a channel; channels end on CHANNEL_STOP.
-- A hidden ID is left to STOP (every cast sends one): Auto Shot's SUCCEEDED
-- on every shot would end the cast early.
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_SUCCEEDED", function(_, castGUID)
    if state.kind == "cast" and not Hidden(castGUID) and IsOurCast(castGUID) then Clear() end
end)
-- FAILED_QUIET is left out, as Blizzard's castbar leaves it out.
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_INTERRUPTED", function(_, castGUID, spellID)
    Fail(false, castGUID, spellID)
end)
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_FAILED", function(_, castGUID, spellID)
    Fail(true, castGUID, spellID)
end)
