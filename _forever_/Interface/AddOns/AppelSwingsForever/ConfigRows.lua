local _, addon_data = ...
local config = addon_data.config
local S = addon_data.settings
local BG_MODES, SKINS, SKIN_ORDER, DEFAULTS = S.BG_MODES, S.SKINS, S.SKIN_ORDER, S.DEFAULTS
local DEFAULT_POS, SetCastbarLook, TextureList = S.DEFAULT_POS, S.SetCastbarLook, S.TextureList
local BehindList, FontList, Frames = S.BehindList, S.FontList, S.Frames
local SameColour = S.SameColour
local SafeAtlas = addon_data.swing.SafeAtlas
local shared = config.shared
local AttachTip, CONTENT_TOP, INK_FONT, LABEL_COLOR = shared.AttachTip, shared.CONTENT_TOP, shared.INK_FONT, shared.LABEL_COLOR
local LABEL_X, NewLayout, NewNumberBox, NewRedBar = shared.LABEL_X, shared.NewLayout, shared.NewNumberBox, shared.NewRedBar
local RIGHT_CLICK_DECIMALS, TextW, TimerLabel = shared.RIGHT_CLICK_DECIMALS, shared.TextW, shared.TimerLabel

-- Choices and controls the pages share (ROW: one function per control).

--------------------------------------------------------------------------
-- Shared choices
--------------------------------------------------------------------------

-- Which style a section is drawn in: its own pick, or the global one.
local function EffectiveSkin(cfg)
    if cfg and cfg.style and SKINS[cfg.style] then return cfg.style end
    return config.DB().skin
end

-- For the colour pickers' "Use default".
local function CopyColour(c)
    return type(c) == "table" and { unpack(c) } or nil
end

-- The background the section's current style gives it.
local function StyleBackground(cfg, default)
    local preset = SKINS[EffectiveSkin(cfg)]
    return CopyColour((preset and preset.bg_color) or default)
end

-- The untinted Blizzard fill the current style gives this swing bar, if any.
local function StyleSlotAtlas(cfg, slot)
    local preset = SKINS[EffectiveSkin(cfg)]
    return preset and preset.slot_atlas and preset.slot_atlas[slot]
end

local FOLLOW_GLOBAL = "Follow global"

local function StyleList()
    local out = { { name = FOLLOW_GLOBAL } }
    for _, k in ipairs(SKIN_ORDER) do out[#out + 1] = { name = SKINS[k].label, key = k } end
    out[#out + 1] = { name = SKINS.aeppel.label, key = "aeppel" }
    return out
end

-- Bar style: which look this one section uses. "Follow global" takes the
-- Style buttons on the left. Picking one resets this section's look to it.
local function AddStyleChoice(L, cfgFn, slot)
    L:Choice("Bar style", StyleList,
        function()
            local s = cfgFn().style
            return (s and SKINS[s]) and SKINS[s].label or FOLLOW_GLOBAL
        end,
        function(e)
            config.ResetLook(cfgFn(), slot, e.key)
        end, nil,
        "The look of this bar. Follow global uses the Style buttons on the left. "
            .. "Picking a style resets this bar's look to it.")
end

-- Border style: a border for this section over its style's own (the list
-- and the drawing live in SwingBorders.lua).
local function BorderList()
    local out = {}
    for _, b in ipairs(addon_data.swing.BORDER_STYLES) do out[#out + 1] = { name = b.name, key = b.key } end
    return out
end

local function AddBorderChoice(L, cfgFn)
    L:Choice("Border style", BorderList,
        function()
            local k = cfgFn().border_style or "style"
            for _, b in ipairs(addon_data.swing.BORDER_STYLES) do
                if b.key == k then return b.name end
            end
            return addon_data.swing.BORDER_STYLES[1].name
        end,
        function(e) cfgFn().border_style = (e.key ~= "style") and e.key or nil end, nil,
        "The border around this bar. Style default draws the one its Bar style has; "
            .. "the others replace it. Picking a style puts this back to Style default.")
end

-- Border colour: nil keeps each border's own colours, shown as white. Closing
-- the picker unchanged on that white keeps nil, so nothing gets tinted.
local function AddBorderColour(L, cfgFn)
    L:Swatch("Border colour", function() return cfgFn().border_tint or { 1, 1, 1, 1 } end,
        function(c, opened)
            if cfgFn().border_tint == nil and SameColour(c, opened) then return end
            cfgFn().border_tint = c
        end,
        function() cfgFn().border_tint = nil end)
end

local function AddTextureChoice(L, cfgFn, keepRaw)
    L:Choice("Texture", TextureList,
        function() return cfgFn().texture end,
        function(sel)
            local cfg = cfgFn()
            -- Re-picking the texture already in use changes nothing: the
            -- Forever art stays untinted.
            if sel.name == cfg.texture and sel.path == cfg.texture_path
                and sel.atlas == cfg.texture_atlas then return end
            cfg.texture = sel.name
            cfg.texture_path = sel.path
            cfg.texture_atlas = sel.atlas
            if not keepRaw then cfg.atlas_raw = nil end
        end, "texture", nil, function()
            local cfg = cfgFn()
            if cfg.atlas_raw and cfg.texture_atlas then return "raw" end
            return cfg.color or cfg.color_cast
        end)
end

-- X and Y (Size, under Height): the frame's centre from the
-- screen's centre in UI units. Typing stores a CENTER position; the boxes
-- follow drags.
local POS_MAX = 3000

-- An anchor point's side of its box: -1 left/bottom, 1 right/top, 0 middle.
local function PointSide(point)
    local sx = point:find("LEFT") and -1 or (point:find("RIGHT") and 1 or 0)
    local sy = point:find("BOTTOM") and -1 or (point:find("TOP") and 1 or 0)
    return sx, sy
end

-- Worked out from the saved anchor (a drag keeps whichever point the game
-- picked) and the frame's size, so a hidden frame reads right too.
local function FrameOffset(key)
    local p = config.DB().positions[key] or DEFAULT_POS[key]
    if not p then return 0, 0 end
    local point = p.point or "CENTER"
    local relPoint = p.relPoint or point
    local x, y = p.x or 0, p.y or 0
    if point == "CENTER" and relPoint == "CENTER" then return x, y end
    local f = Frames()[key]
    local w, h = 0, 0
    if f then w, h = f:GetSize() end
    local px, py = PointSide(point)
    local rx, ry = PointSide(relPoint)
    return rx * UIParent:GetWidth() / 2 + x - px * w / 2,
        ry * UIParent:GetHeight() / 2 + y - py * h / 2
end
config.FrameOffset = FrameOffset

local function AddPosition(L, key)
    L:Pair("Position", "X then Y: left and right, then up and down, from the middle of "
            .. "the screen. Negative is left and down. Or drag the bar in Edit mode.",
        function(holder, i)
            local axis = i == 1 and "x" or "y"
            return NewNumberBox(holder, -POS_MAX, POS_MAX,
                function()
                    local x, y = FrameOffset(key)
                    return axis == "x" and x or y
                end,
                function(v)
                    local x, y = FrameOffset(key)
                    if axis == "x" then x = v else y = v end
                    config.PinFollowers(key)
                    config.DB().positions[key] = { point = "CENTER", relPoint = "CENTER", x = x, y = y }
                end, true)
        end, nil, { "X", "Y" })
end

local CASTBAR_LOOK_TIP = "Draws Blizzard's castbar background behind the bar. "
    .. "Only needed for the Retail grey style, which turns it on for you; "
    .. "other styles look right without it."

-- The bands, near to far. Their default names are DEFAULTS.bands.labels.
local BAND_KEYS = { "MELEE", "DEAD", "Y10", "Y15", "Y20", "Y25", "Y30", "Y35", "MAX", "MARK", "OOR" }

--------------------------------------------------------------------------
-- Pages
--------------------------------------------------------------------------

-- Behind bar: what is drawn behind the fill (swing bars and castbar).
local function AddBehindChoice(L, cfg)
    L:Choice("Behind bar", BehindList,
        function()
            local c = cfg()
            local m = c.bg_mode or "blizzard"
            for _, e in ipairs(BehindList()) do
                if e.mode == m and (m ~= "texture" or e.path == c.bg_texture) then return e.name end
            end
            return BG_MODES[1].name
        end,
        function(sel)
            cfg().bg_mode = sel.mode
            cfg().bg_texture = sel.mode == "texture" and sel.path or nil
        end, nil,
        "What is drawn behind the fill. Colour uses the Background swatch; Castbar "
            .. "stone is the castbar's own background; a bar texture shows as itself, "
            .. "dimmed, over the colour; Darker fill is the fill's own texture in a "
            .. "darker shade of its colour.")
end

local SPELLBOOK_PAGE = "spellbook-Page-Right-C60"
-- Without its stacked-page edges: this much of the art's right and bottom.
local PAGE_CUT_RIGHT, PAGE_CUT_BOTTOM = 0.04, 0.04
-- The art's top is a dark band, always cut.
local PAGE_CUT_TOP = 0.12

-- The page art is drawn at its own size, as the spellbook draws it, and only
-- what doesn't fit is cut, from the left (binding) and top (fold). Cropping
-- more and stretching the rest back up blurred the parchment.
-- shade: darken the page to this brightness (1 is the page as it is).
-- keepEdges: keep the art's bottom/right stacked-page edges (options page only).
local function SpellbookBackdrop(window, area, shade, keepEdges)
    local f = CreateFrame("Frame", nil, window)
    f:SetAllPoints(area)
    f:SetFrameLevel(window:GetFrameLevel())
    local page = f:CreateTexture(nil, "BACKGROUND")
    page:SetAllPoints()
    if not SafeAtlas(page, SPELLBOOK_PAGE) then
        page:SetColorTexture(0.1, 0.08, 0.06, 1)
    end
    local info = page:GetAtlas() and C_Texture.GetAtlasInfo(SPELLBOOK_PAGE)
    if info and info.width and info.width > 0 and info.height and info.height > 0 then
        local l, r = info.leftTexCoord, info.rightTexCoord
        local t, b = info.topTexCoord, info.bottomTexCoord
        local artW, artH = info.width, info.height
        t = t + (b - t) * PAGE_CUT_TOP
        artH = artH * (1 - PAGE_CUT_TOP)
        if not keepEdges then
            r = r - (r - l) * PAGE_CUT_RIGHT
            b = b - (b - t) * PAGE_CUT_BOTTOM
            artW, artH = artW * (1 - PAGE_CUT_RIGHT), artH * (1 - PAGE_CUT_BOTTOM)
        end
        local function Fit()
            local w, h = f:GetSize()
            if not (w and h and w > 0 and h > 0) then return end
            -- One scale for both ways, just enough to cover the area.
            local s = math.max(w / artW, h / artH)
            local cutX = math.max(0, 1 - w / s / artW)
            local cutY = math.max(0, 1 - h / s / artH)
            page:SetTexCoord(l + (r - l) * cutX, r, t + (b - t) * cutY, b)
        end
        f:SetScript("OnSizeChanged", Fit)
        Fit()
    end
    if shade then page:SetVertexColor(shade, shade, shade) end
    return f
end

-- A portrait template window with its corner portrait off: the plain border
-- (its ring is part of the border art) and the empty portrait slot hidden.
-- Clients without SetBorder (TBC) get the layout straight from NineSliceUtil,
-- or keep an empty ring in the corner.
local function NoPortrait(frame)
    local ok = frame.SetBorder and pcall(frame.SetBorder, frame, "ButtonFrameTemplateNoPortrait")
    if not ok and frame.NineSlice and NineSliceUtil and NineSliceUtil.ApplyLayoutByName then
        pcall(NineSliceUtil.ApplyLayoutByName, frame.NineSlice, "ButtonFrameTemplateNoPortrait")
    end
    if frame.SetPortraitShown then pcall(frame.SetPortraitShown, frame, false) end
    if frame.PortraitContainer then frame.PortraitContainer:Hide() end
end

-- A template window's title, centred on the dark strip it can be seen on:
-- from leftInset in from the frame's left edge to the close button (its art
-- fills the button). Blizzard centres it from 58 in, the portrait's width,
-- whatever is really there. Set on first show, once positions can be read.
local function CenterTitle(frame, leftInset)
    local title = frame.TitleContainer and frame.TitleContainer.TitleText
    local close = frame.CloseButton
    if not (title and close) then return end
    local placed = false
    frame:HookScript("OnShow", function()
        if placed then return end
        local top, cl, fTop, fRight = title:GetTop(), close:GetLeft(), frame:GetTop(), frame:GetRight()
        if not (top and cl and fTop and fRight) then return end
        placed = true
        title:ClearAllPoints()
        title:SetPoint("TOPLEFT", frame, "TOPLEFT", leftInset, top - fTop)
        title:SetPoint("TOPRIGHT", frame, "TOPRIGHT", cl - fRight, top - fTop)
        title:SetJustifyH("CENTER")
    end)
end

-- A pop-out beside the window with its own settings, opened by a red bar
-- button in a row of L (the clip timer, the line sizes). One pop-out per page
-- is open at a time; it closes with its page. build(P, cfg) fills it with
-- blocks. buttonText opens it. Returns the pop-out.
local openPops = {}
local function AddPopout(L, page, cfg, title, buttonText, tip, build, onShow, onHide, labelText)
    local row = L:Row()
    L:Light(row)
    local open = NewRedBar(row, buttonText, 120, 22, true)
    if labelText then
        -- "Line sizes" with the button on the right of it, like a labelled control.
        local fs = row:CreateFontString(nil, "OVERLAY", INK_FONT)
        fs:SetPoint("LEFT", row, "LEFT", LABEL_X, 0)
        fs:SetText(labelText)
        fs:SetTextColor(LABEL_COLOR[1], LABEL_COLOR[2], LABEL_COLOR[3])
        open:SetPoint("LEFT", fs, "RIGHT", 12, 0)
        L:Extent(LABEL_X + TextW(fs) + 12 + 120)
    else
        -- A little lower: centred, it crowded the checkbox above.
        open:SetPoint("LEFT", row, "LEFT", LABEL_X - 3, -3)
        L:Extent(LABEL_X - 3 + 120)
    end
    AttachTip(open, title, tip)

    local pop
    local ok, f = pcall(CreateFrame, "Frame", nil, page, "PortraitFrameTemplate")
    if ok and f then
        pop = f
        NoPortrait(pop)
        if pop.Bg and SafeAtlas(pop.Bg, "UI-Character-Info-General-BG") then
            pop.Bg:SetHorizTile(false)
            pop.Bg:SetVertTile(false)
        end
        if pop.TitleContainer and pop.TitleContainer.TitleText then
            pop.TitleContainer.TitleText:SetText(title)
            -- The title strip's dark part starts 12 in, past the border.
            CenterTitle(pop, 12)
        elseif pop.SetTitle then
            pcall(pop.SetTitle, pop, title)
        end
    else
        pop = CreateFrame("Frame", nil, page)
        local bg = pop:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 0.9)
        pop.CloseButton = CreateFrame("Button", nil, pop, "UIPanelCloseButton")
        pop.CloseButton:SetPoint("TOPRIGHT", 0, 0)
    end
    -- Hidden directly: the template's own X does nothing in combat.
    if pop.CloseButton then
        pop.CloseButton:SetScript("OnClick", function() pop:Hide() end)
    end
    -- Beside the window, and gone with this page.
    pop:SetPoint("TOPLEFT", page:GetParent(), "TOPRIGHT", 2, 0)
    pop:SetFrameLevel(page:GetFrameLevel() + 10)
    pop:EnableMouse(true)
    pop:Hide()
    page:HookScript("OnHide", function() pop:Hide() end)
    pop:HookScript("OnShow", function()
        -- One at a time: they open in the same spot.
        for other in pairs(openPops) do if other ~= pop then other:Hide() end end
        openPops[pop] = true
        open:SetLit(true)
        if onShow then onShow() end
    end)
    pop:HookScript("OnHide", function()
        openPops[pop] = nil
        open:SetLit(false)
        if onHide then onHide() end
    end)
    open:SetScript("OnClick", function() pop:SetShown(not pop:IsShown()) end)

    -- The same parchment as the pages, so the ink labels read.
    local TOP_BAR = ok and 24 or 4
    local area = CreateFrame("Frame", nil, pop)
    area:SetPoint("TOPLEFT", 6, -TOP_BAR)
    area:SetPoint("BOTTOMRIGHT", -6, 6)
    area:SetFrameLevel(pop:GetFrameLevel() + 1)
    SpellbookBackdrop(pop, area, nil, true)
    -- Layout blocks start CONTENT_TOP down (room for a page title); the
    -- title is in the title bar here, so the body sits that much higher.
    local body = CreateFrame("Frame", nil, pop)
    body:SetPoint("TOPLEFT", area, "TOPLEFT", 8, -8 - CONTENT_TOP)
    body:SetSize(1, 1)
    body:SetFrameLevel(pop:GetFrameLevel() + 3)

    local P = NewLayout(body)
    build(P, cfg)
    P:Arrange(true)
    -- needH counts from the body's top, CONTENT_TOP included.
    pop:SetSize(6 + 8 + body.needW + 8 + 6, TOP_BAR + 8 + body.needH + CONTENT_TOP + 8 + 6)
    return pop
end

-- The Ranged page's clip timer, as a topic of its own. It previews while
-- the topic is open.
local function AddClipTopic(L, cfg, opts)
    local block = L:Block("Clip timer", nil, opts)
    local P = L
    L:Check("Show clip timer",
        function() return cfg().clip_timer == true end,
        function(v) cfg().clip_timer = v end,
        "After every Auto Shot, shows how much later than one reload after "
            .. "the last shot it fired, as +0.00: green, orange from 0.25s, red "
            .. "from 0.50s. Melee hits that restart the reload count. Shown "
            .. "until the next shot, cleared when combat ends."
            .. "\n\nIts font, size and outline are on the Fonts & Position page, under Ranged.")
    P:Check("In the windup",
        function() return cfg().clip_zone == true end,
        function(v) cfg().clip_zone = v or nil end,
        "Centres the clip timer in the bar past the Auto Shot line instead of "
            .. "the bar's middle (needs the line or Colour past line on).")
    -- Offsets from the ranged bar's centre, like AddPosition's boxes.
    for _, axis in ipairs({ "x", "y" }) do
        local label = axis == "x" and "X" or "Y"
        local r = P:Row(label, axis == "x"
            and "Left and right from the ranged bar's centre. Negative is left."
            or "Up and down from the ranged bar's centre. Negative is down.")
        -- X shows the default spot (swing.ClipX) until one is picked.
        local eb = NewNumberBox(r, -500, 500,
            function()
                if axis == "x" then return addon_data.swing.ClipX(cfg()) end
                return cfg().clip_y or 0
            end,
            function(v) cfg()["clip_" .. axis] = v end, true)
        eb.range:SetText("")
        eb.range:Hide()
        P:Labelled(label, eb, r)
    end

    for _, c in ipairs({ { "good", "No clip" }, { "medium", "Medium clip" }, { "bad", "High clip" } }) do
        local k = "clip_" .. c[1]
        P:Swatch(c[2],
            function() return cfg()[k] or CopyColour(addon_data.swing.CLIP_COLORS[c[1]]) end,
            function(v) cfg()[k] = v end,
            function() cfg()[k] = nil end)
    end
    block.inset:HookScript("OnShow", function() addon_data.swing.SetClipPreview(true) end)
    block.inset:HookScript("OnHide", function() addon_data.swing.SetClipPreview(false) end)
end

-- One function per control the bar pages and the edit-mode panel share, so
-- each control (label, limits, tooltip, what it writes) exists once.
-- ROW.x(L, cfg, key): cfg returns the section's settings.
local ROW = {}

function ROW.show_bar(L, cfg, tip)
    L:Check("Show this bar",
        function() return not cfg().hidden end,
        function(v) cfg().hidden = not v end, tip)
end

function ROW.start_full(L, cfg, tip)
    L:Check("Start at 100%",
        function() return cfg().start_full end,
        function(v) cfg().start_full = v end,
        tip or ("The bar rests full while no swing is running. Your next swing resets it "
            .. "to empty and it fills from there."))
end

function ROW.show_label(L, cfg)
    return L:Check("Show label",
        function() return cfg().show_label end,
        function(v) cfg().show_label = v end)
end

-- Swing bars: off unless ticked (nil), so existing bars keep their look.
function ROW.show_timer(L, cfg, tip)
    L:RightClick(L:Check("Show timer",
        function() return cfg().show_timer == true end,
        function(v) cfg().show_timer = v end,
        (tip or "Shows the time until this bar's next swing on its right side.") .. RIGHT_CLICK_DECIMALS),
        function() cfg().timer_2dp = not (cfg().timer_2dp == true) end,
        function() return TimerLabel(cfg()) end, TimerLabel({}), TimerLabel({ timer_2dp = true }))
end


-- nil counts as on.
function ROW.queued(L, cfg)
    L:Check("Show queued attack",
        function() return cfg().queue_tint ~= false end,
        function(v) cfg().queue_tint = v end,
        "The bar turns the Queued attack colour while Heroic Strike or Maul "
            .. "waits for your next swing, and the Queued Cleave colour for Cleave.")
end

-- The hunter's Show queued attack, as the warrior's and druid's (ROW.queued),
-- but off unless ticked (nil): Swing.lua's IsRaptor.
function ROW.queued_raptor(L, cfg)
    L:Check("Show queued attack",
        function() return cfg().queue_raptor == true end,
        function(v) cfg().queue_raptor = v or nil end,
        "The bar turns the Queued attack colour while Raptor Strike waits "
            .. "for your next swing.")
end

-- nil counts as on, so existing characters get it without an upgrade.
function ROW.melee_reset(L, cfg)
    L:Check("Melee resets bar",
        function() return cfg().melee_reset ~= false end,
        function(v) cfg().melee_reset = v end,
        "On Forever every melee hit restarts your Auto Shot reload. With this "
            .. "on, the bar restarts with it, so it always shows when you can "
            .. "really shoot. Off, melee hits leave the bar alone.")
end

-- What the windup zone does with a late shot the game told it about
-- (cfg.late_wait; nil paces, SwingBars.lua's ZoneStanding).
local LATE_TIP = "\n\nA late shot the game tells the bar about (a failed try): "
    .. "with pace, the zone fills slower or faster so it ends right on the shot; "
    .. "with wait, it waits at the Auto Shot line, then fills over one windup."
local function LateLabel(s, name)
    return name .. (s.late_wait and " (late: wait)" or " (late: pace)")
end
local function FlipLate(cfg) cfg().late_wait = not cfg().late_wait or nil end

-- nil counts as on, like Melee resets bar.
function ROW.windup_line(L, cfg)
    return L:RightClick(L:Check("Auto Shot line",
        function() return cfg().windup_line ~= false end,
        function(v) cfg().windup_line = v end,
        "Stand still from the line until the shot."
            .. "\n\nThe line marks Auto Shot's windup (0.5s, faster with haste); "
            .. "the bar fills at one speed and reaches the end when the shot "
            .. "fires. The line moves on your next shot when your haste changes."
            .. "\n\nWhen the shot is late (you moved, or a try failed), the bar "
            .. "stays full and lights up brighter to the shot (Show second lap)."
            .. LATE_TIP
            .. "\n\n|cFF33D94DThe menu beside it: pace late shots, or wait at the line.|r"),
        function() FlipLate(cfg) end,
        function() return LateLabel(cfg(), "Auto Shot line") end,
        "Auto Shot line (late: pace)", "Auto Shot line (late: wait)")
end

-- Bouk's style has no Auto Shot line box, so its own: ticked paces.
function ROW.late_pace(L, cfg)
    L:Check("Pace late shots",
        function() return not cfg().late_wait end,
        function(v) cfg().late_wait = (not v) or nil end,
        "A late shot the game tells the bar about (a failed try): ticked, the "
            .. "shot phase fills slower or faster so it ends right on the shot. "
            .. "Unticked, it waits at the start of the shot phase, then fills over one windup.")
end

-- nil counts as on, as in AppelSwings' experimental setting.
function ROW.latency_comp(L, cfg)
    L:Check("Latency compensation",
        function() return cfg().latency_comp ~= false end,
        function(v) cfg().latency_comp = v end,
        "Experimental. Moves the Auto Shot line earlier by the time your stop takes to "
            .. "reach the server (your ping + 0.11s, plus a tenth of your ping): the line is the last moment "
            .. "to be standing for the shot to come on time."
            .. "\n\nIf your shots still get delayed when you stop right at the "
            .. "line, add milliseconds on top: type /asf lag 0-100 (/asf lag "
            .. "shows the current value).")
end

-- nil = 80 (SwingLap.lua's DrawLap).
function ROW.lap_strength(L, cfg)
    L:Number("Light strength", 20, 150,
        function() return tonumber(cfg().lap_strength) or 80 end,
        function(v) cfg().lap_strength = v end,
        "Late-shot light strength",
        "How bright the light running to a late shot is, in %. 100 is the full "
            .. "comet; lower is softer, higher is stronger.")
end

-- nil counts as on.
function ROW.show_lap(L, cfg)
    return L:Check("Windup zone",
        function() return cfg().show_lap ~= false end,
        function(v) cfg().show_lap = v end,
        "Right of the Auto Shot line is the windup zone: stand still while it "
            .. "fills. It fills only while you stand; moving empties it back to the "
            .. "line, and stopping starts it again. Full, it waits for the shot."
            .. "\n\nOff: the bar just fills and stays full until the shot.")
end

-- Off unless ticked (nil): SwingLap.lua's DrawPast. With its colour beside
-- it: nil is a darker shade of the fill (swing.PastColour); closing the
-- picker on that unchanged keeps nil.
-- Right-click: where the bar rests with Start at 100% (cfg.past_rest, nil
-- counts as at the line; SwingBars.lua's IdleFill).
local function PastLabel(s)
    return "Colour past line " .. (s.past_rest == false and "(rest full)" or "(rest: line)")
end
function ROW.past_line(L, cfg)
    local cb = L:RightClick(L:Check("Colour past line",
        function() return cfg().past_on == true end,
        function(v) cfg().past_on = v or nil end,
        "Colours the bar past the Auto Shot line; the fill covers it as it passes."
            .. "\n\nWith Start at 100%, the bar rests at the Auto Shot line, so it "
            .. "never jumps back there when you start shooting."
            .. "\n\n|cFF33D94DThe menu beside it: rest at the line, or full.|r"),
        -- Not "and nil or": that is always false.
        function() if cfg().past_rest == false then cfg().past_rest = nil else cfg().past_rest = false end end,
        function() return PastLabel(cfg()) end, PastLabel({}), PastLabel({ past_rest = false }))
    L:SideSwatch(cb,
        function() return addon_data.swing.PastColour(cfg()) end,
        function(c, opened)
            if cfg().past_color == nil and SameColour(c, opened) then return end
            cfg().past_color = c
        end,
        function() cfg().past_color = nil end)
end


-- Off unless ticked (nil counts as off): SwingLap.lua's DrawGlow.
-- With its colour beside it: nil is the fill colour lifted lighter (shown as
-- the fill colour); closing the picker on that unchanged keeps nil.
function ROW.shot_glow(L, cfg)
    local cb = L:Check("Glow on each shot",
        function() return cfg().shot_glow == true end,
        function(v) cfg().shot_glow = v end,
        "Each Auto Shot lights the whole bar up for a moment, fading out as the "
            .. "next reload fills. Its colour is the swatch beside it; untouched, "
            .. "the glow is your fill colour, lighter.")
    L:SideSwatch(cb,
        function() return cfg().shot_glow_color or CopyColour(cfg().color) or { 0.20, 0.85, 0.30, 1 } end,
        function(c, opened)
            if cfg().shot_glow_color == nil and SameColour(c, opened) then return end
            cfg().shot_glow_color = c
        end,
        function() cfg().shot_glow_color = nil end)
end

-- Off unless ticked (nil counts as off; unticked once for everyone,
-- SettingsDefaults.lua's upgrade 58: new players did not know what it
-- was). Shown with or without the Auto Shot line.
function ROW.move_tick(L, cfg)
    return L:Check("Move line",
        function() return cfg().move_tick == true end,
        function(v) cfg().move_tick = v or nil end,
        "A second line near the end of the bar: from there you can start "
            .. "moving and the shot still fires."
            .. "\n\nShown only when you have stood still since your last shot. "
            .. "Any move, a stutter step too, hides it until the next shot, as "
            .. "after a stop the shot can come up to half a second later than "
            .. "the bar.")
end


-- Width and height on one row.
function ROW.size(L, cfg, key)
    local wlo, whi, hlo, hhi = 80, 600, 8, 200
    if key == "bands" then wlo, whi, hlo, hhi = 40, 600, 10, 200 end
    L:Pair("Size", "Width x height of the bar in pixels: width " .. wlo .. "-" .. whi
            .. ", height " .. hlo .. "-" .. hhi .. ".",
        function(holder, i)
            if i == 1 then
                return NewNumberBox(holder, wlo, whi, function() return cfg().width end,
                    function(v) cfg().width = v end, true)
            end
            return NewNumberBox(holder, hlo, hhi, function() return cfg().height end,
                function(v) cfg().height = v end, true)
        end, "x")
end

function ROW.position(L, cfg, key)
    AddPosition(L, key)
end

-- Stored 0..1, shown as a percentage; nil = fully visible.
function ROW.ooc_alpha(L, cfg, key)
    local tip = key == "bands"
        and ("How visible the range readout is when you are not in combat. 0 is invisible, "
            .. "100 is fully visible. It stays fully visible while this window is open.")
        or "How visible the bar is when you are not in combat. 0 is invisible, 100 is fully visible."
    L:Number("OoC alpha", 0, 100,
        function() return math.floor((cfg().ooc_alpha or 1) * 100 + 0.5) end,
        function(v) cfg().ooc_alpha = v / 100 end,
        "Out of combat alpha", tip)
end


-- nil = the defaults SwingWindup.lua draws with (3px, 85%).
-- moveOnly: just the move line's (Bouk's style has no Auto Shot line).
function ROW.windup_size(L, cfg, moveOnly)
    if not moveOnly then
        L:Number("Line width", 1, 10,
            function() return cfg().windup_width or 3 end,
            function(v) cfg().windup_width = v end,
            "Auto Shot line width", "Width of the Auto Shot line's bright part in pixels. "
                .. "Its dark edge adds one pixel on each side.")
        L:Number("Line height", 10, 100,
            function() return cfg().windup_height or 85 end,
            function(v) cfg().windup_height = v end,
            "Auto Shot line height", "How much of the bar's height the Auto Shot line "
                .. "covers, in percent, centred.")
    end
    -- nil follows the Auto Shot line, which the sliders then show.
    L:Number("Move line width", 1, 400,
        function() return cfg().move_tick_width or 2 end,
        function(v) cfg().move_tick_width = v end,
        "Move line width", "Width of the move line's bright part in pixels. It starts "
            .. "on the spot and grows to the right, toward the shot; wide enough, it "
            .. "fills the rest of the bar (cut at the bar's end). Its dark edge adds one "
            .. "pixel on each side.")
    L:Number("Move line height", 10, 100,
        function() return cfg().move_tick_height or cfg().windup_height or 85 end,
        function(v) cfg().move_tick_height = v end,
        "Move line height", "How much of the bar's height the move line "
            .. "covers, in percent, centred.")
    -- Last in the pop-out. On unless unticked (nil).
    if not moveOnly then
        L:Check("Black border",
            function() return cfg().windup_rim ~= false end,
            -- Not "(not v) and false or nil": "x and false" is false, so
            -- that always stored nil (on), and unticking did nothing.
            function(v) if v then cfg().windup_rim = nil else cfg().windup_rim = false end end,
            "The dark edge on each side of the Auto Shot line.")
    end
end

-- Bouk's Two bands' centre line (SwingBouk.lua's DrawBouk); nil is 2 px, 85%
-- tall (as the Auto Shot line), no border.
function ROW.center_line_size(L, cfg)
    L:Number("Centre line width", 1, 10,
        function() return cfg().center_line_width or 2 end,
        function(v) cfg().center_line_width = v end,
        "Centre line width", "Width of the centre line in pixels.")
    L:Number("Centre line height", 10, 100,
        function() return cfg().center_line_height or 85 end,
        function(v) cfg().center_line_height = v end,
        "Centre line height", "How much of the bar's height the centre line "
            .. "covers, in percent, centred.")
    -- Off unless ticked (nil).
    L:Check("Black border",
        function() return cfg().center_line_border == true end,
        function(v) cfg().center_line_border = v or nil end,
        "The dark edge on each side of the centre line, as the Auto Shot line has.")
end

function ROW.fill_colour(L, cfg, key)
    L:Swatch("Fill colour", function() return cfg().color end,
        function(c, opened, session)
            local t = cfg()
            -- First call of this picker session sees the look it opened on.
            if session and session.raw == nil then session.raw = t.atlas_raw or false end
            t.color = c
            if SameColour(c, opened) and session then
                -- Closed unchanged (or cancelled): untinted art stays untinted.
                t.atlas_raw = session.raw or nil
            else
                -- Picking a colour means "use it": untinted art would ignore it.
                t.atlas_raw = nil
            end
        end,
        function()
            -- Default colour, and on the Forever style Blizzard's untinted
            -- art again (when the bar still wears that art).
            local t = cfg()
            t.color = config.DefaultColour(DEFAULTS.bars[key].color, t)
            local own = StyleSlotAtlas(t, key)
            t.atlas_raw = (own and t.texture_atlas == own) and true or nil
        end)
end

function ROW.background(L, cfg, key)
    local d = DEFAULTS.bars[key] or DEFAULTS[key]
    L:Swatch("Background", function() return cfg().bg_color end,
        function(c) cfg().bg_color = c end,
        function() cfg().bg_color = StyleBackground(cfg(), d.bg_color) end)
end

function ROW.text_colour(L, cfg, key)
    local d = DEFAULTS.bars[key] or DEFAULTS[key]
    L:Swatch("Text colour", function() return cfg().font_color end,
        function(c) cfg().font_color = c end,
        function() cfg().font_color = CopyColour(d.font_color) end)
end

-- nil is white-hot (the fill colour run toward white), which the swatch
-- shows until a colour is picked. Closing the picker on that colour
-- (unchanged, or cancelled) keeps nil, so it still follows the fill colour.
function ROW.queued_colour(L, cfg)
    local function HotDefault()
        local t = cfg()
        local saved = t.queue_color
        t.queue_color = nil
        local c = addon_data.swing.QueueColor(t)
        t.queue_color = saved
        return c
    end
    L:Swatch("Queued attack",
        function() return addon_data.swing.QueueColor(cfg()) end,
        function(c)
            cfg().queue_color = (not SameColour(c, HotDefault())) and c or nil
        end,
        function() cfg().queue_color = nil end)
end

-- nil is the orange default, which the swatch shows. Closing the picker on it
-- unchanged keeps nil.
function ROW.cleave_colour(L, cfg)
    L:Swatch("Queued Cleave",
        function() return addon_data.swing.CleaveColor(cfg()) end,
        function(c, opened)
            if cfg().queue_cleave_color == nil and SameColour(c, opened) then return end
            cfg().queue_cleave_color = c
        end,
        function() cfg().queue_cleave_color = nil end)
end

-- Bouk's style's reload (the part you may move through): nil is its white,
-- which the swatch shows. Closing the picker on it unchanged keeps nil.
function ROW.bouk_colour(L, cfg)
    L:Swatch("Moving colour", function() return cfg().bouk_color or CopyColour(addon_data.swing.BoukWhite(cfg())) end,
        function(c, opened)
            if cfg().bouk_color == nil and SameColour(c, opened) then return end
            cfg().bouk_color = c
        end,
        function() cfg().bouk_color = nil end)
end

-- nil is SwingBouk.lua's MULTI_COLOR.
function ROW.multi_colour(L, cfg)
    L:Swatch("Multi-Shot", function() return cfg().multi_color or CopyColour(addon_data.swing.MULTI_COLOR) end,
        function(c, opened)
            if cfg().multi_color == nil and SameColour(c, opened) then return end
            cfg().multi_color = c
        end,
        function() cfg().multi_color = nil end)
end

-- nil is SwingBouk.lua's AIMED_COLOR.
function ROW.aimed_colour(L, cfg)
    L:Swatch("Aimed Shot", function() return cfg().aimed_color or CopyColour(addon_data.swing.AIMED_COLOR) end,
        function(c, opened)
            if cfg().aimed_color == nil and SameColour(c, opened) then return end
            cfg().aimed_color = c
        end,
        function() cfg().aimed_color = nil end)
end

-- Bouk's style as two bars facing each other (SwingBouk.lua's DrawBouk). Off
-- unless ticked (nil).
function ROW.bouk_bands(L, cfg)
    L:Check("Two bands",
        function() return cfg().bouk_bands == true end,
        function(v) cfg().bouk_bands = v or nil end,
        "Turns Bouk's style into YaHT's bar: the shot grows out from the middle to both "
            .. "ends, then the reload drains back into the middle (with Reload fills: grows in "
            .. "from both ends). Unticked, it is Bouk's single bar.")
end

-- Bouk's own look drains the reload away after the shot; ticked, it grows
-- in instead, as this addon drew it before (SwingBouk.lua's BoukParts). Off
-- unless ticked (nil).
function ROW.bouk_fill(L, cfg)
    L:Check("Reload fills",
        function() return cfg().bouk_fill == true end,
        function(v) cfg().bouk_fill = v or nil end,
        "Off: once the shot fills the bar, it drains away in white as you "
            .. "reload; empty means stand still. On: the reload grows in white "
            .. "instead, full means stand still.")
end

-- Any swing bar hidden while its fill stands still, as Bouk's WeakAura
-- (SwingBars.lua's SetBarAlpha). Off unless ticked (nil). Its tip names no
-- addon: it is on the melee pages too.
-- right: the box right of the label, lined up with OoC alpha's (the melee
-- pages' Size block, CheckRight); else box first, as the checkboxes around
-- it in Bouk's / YaHT.
function ROW.hide_idle(L, cfg, right)
    L[right and "CheckRight" or "Check"](L, "Hide when idle",
        function() return cfg().hide_idle == true end,
        function(v) cfg().hide_idle = v or nil end,
        "The bar shows only while it is moving, in combat too. When it stops (full and "
            .. "waiting, held while you move, or idle) it hides at once, and it comes back "
            .. "the moment it moves again. Always shown while this window is open."
            -- In red, as the right-click hints are in green: it is easily
            -- taken for the out of combat fade.
            .. "\n\n|cFFFF4040This is NOT the out of combat hide: for that, set OoC alpha to 0.|r")
end

-- Bouk's Two bands' line down the middle. On unless unticked (nil counts as
-- on), with its colour beside it: nil is SwingBouk.lua's CENTER_LINE_COLOR.
function ROW.center_line(L, cfg)
    local cb = L:Check("Centre line",
        function() return cfg().center_line ~= false end,
        function(v) cfg().center_line = v end,
        "With Two bands: a line down the middle of the bar, where the shot "
            .. "starts and the reload ends.")
    local function Default() return CopyColour(addon_data.swing.CENTER_LINE_COLOR) end
    L:SideSwatch(cb,
        function() return cfg().center_line_color or Default() end,
        function(c) cfg().center_line_color = (not SameColour(c, Default())) and c or nil end,
        function() cfg().center_line_color = nil end)
end

-- On unless unticked (nil counts as on), with its colour beside it: nil is
-- SwingLap.lua's SpamColour. Closing the picker on it unchanged keeps nil.
-- Right-click: the SPAM word on or off (cfg.spam_text, nil counts as on).
local function SpamLabel(s)
    return s.spam_text == false and "Spam cue (no text)" or "Spam cue (with text)"
end
function ROW.spam_cue(L, cfg)
    local cb = L:RightClick(L:Check("Spam cue",
        function() return cfg().spam_cue ~= false end,
        function(v) cfg().spam_cue = v end,
        "Once an Auto Shot press or try fails, the game only tries again every "
            .. "half second, and your shot waits for that unless you press. The cue "
            .. "tells you when and where. Keep pressing until it clears."
            .. "\n\nRed means a retry is armed. SPAM means press now: start "
            .. "pressing when it shows."
            .. "\n\nWindup box red: it failed during the reload. SPAM shows in the "
            .. "box once your bar reaches the Auto Shot line, so a press lands as "
            .. "the reload ends."
            .. "\n\nWhole bar red: the reload is over and the shot is waiting. "
            .. "SPAM shows at once."
            .. "\n\nBouk's style has no box, so it always shows the whole bar."
            .. "\n\nShown while you move too: keep pressing and the shot starts "
            .. "the moment you stop. Not shown while the target can't be shot."
            .. "\n\nThe word's font, size and outline are on the Fonts & Position page."
            .. "\n\n|cFF33D94DThe menu beside it: the SPAM text on or off (the red stays).|r"),
        function() if cfg().spam_text == false then cfg().spam_text = nil else cfg().spam_text = false end end,
        function() return SpamLabel(cfg()) end, SpamLabel({}), SpamLabel({ spam_text = false }))
    L:SideSwatch(cb,
        function() return addon_data.swing.SpamColour(cfg()) end,
        function(c, opened)
            if cfg().spam_color == nil and SameColour(c, opened) then return end
            cfg().spam_color = c
        end,
        function() cfg().spam_color = nil end)
end

ROW.border_colour = AddBorderColour

-- The pip's look (SwingArt.lua's PipOf): nil is the castbar pip, "none"
-- no pip at all (it was the Show pip box).
-- A pick restyles this bar alone (key; NewDropdown's light apply).
function ROW.pip_look(L, cfg, key)
    local PIP_LOOKS = {
        { name = "None", key = "none" },
        { name = "Pip" },
        { name = "Beam", key = "glow" },
        { name = "Highbeam", key = "lit" },  -- in Lit edge's place, and key
        { name = "Hot edge", key = "hot" },
        { name = "Classic spark", key = "classic" },
        -- As ClassicCastbars draws it: whole, hanging over the bar.
        { name = "Classic spark (full)", key = "classicbig" },
    }
    L:Choice("Pip style", function() return PIP_LOOKS end,
        function()
            local k = cfg().pip_look
            for _, o in ipairs(PIP_LOOKS) do
                if o.key == k then return o.name end
            end
            return "Pip"
        end,
        function(sel)
            cfg().pip_look = sel.key
            return function()
                if key == "castbar" then
                    addon_data.castbar.ApplyStyle(cfg())
                else
                    addon_data.swing.ApplyStyle(key, cfg())
                end
            end
        end, nil,
        "The pip rides the fill's moving edge, so you see at a glance where the bar is. "
            .. "Pick how it looks, or None for no pip.")
end

-- nil is Blizzard's gold, which the swatch shows. Closing the picker on it
-- unchanged keeps nil, so the pip keeps the art's own colours.
function ROW.pip_colour(L, cfg)
    L:Swatch("Pip", function() return cfg().pip_color or CopyColour(addon_data.swing.PIP_GOLD) end,
        function(c, opened)
            if cfg().pip_color == nil and SameColour(c, opened) then return end
            cfg().pip_color = c
        end,
        function() cfg().pip_color = nil end)
end

-- nil follows the style's own line colour, which the swatch shows until one
-- is picked. Closing the picker on that colour (unchanged, or cancelled)
-- keeps nil, so the line still follows the style.
-- cb (optional): the line's checkbox; the swatch then sits beside it.
function ROW.windup_colour(L, cfg, cb)
    local function StyleLine()
        local sw = addon_data.swing
        return sw and sw.WindupStyleColor and sw.WindupStyleColor(cfg()) or { 1, 1, 1, 0.9 }
    end
    local get = function() return cfg().windup_color or StyleLine() end
    local set = function(c) cfg().windup_color = (not SameColour(c, StyleLine())) and c or nil end
    local reset = function() cfg().windup_color = nil end
    if cb then L:SideSwatch(cb, get, set, reset) else L:Swatch("Auto Shot line", get, set, reset) end
end

-- nil is the default light blue (swing.MOVE_TICK_COLOR), which the swatch
-- shows; picking it unchanged keeps nil. cb: as for the Auto Shot line.
function ROW.move_tick_colour(L, cfg, cb)
    local function Default() return CopyColour(addon_data.swing.MOVE_TICK_COLOR) end
    local get = function() return cfg().move_tick_color or Default() end
    local set = function(c) cfg().move_tick_color = (not SameColour(c, Default())) and c or nil end
    local reset = function() cfg().move_tick_color = nil end
    if cb then L:SideSwatch(cb, get, set, reset) else L:Swatch("Move line", get, set, reset) end
end


function ROW.style(L, cfg, key)
    AddStyleChoice(L, cfg, key ~= "castbar" and key or nil)
end

ROW.border = AddBorderChoice

-- The castbar and readout keep untinted art untinted when re-picked.
function ROW.texture(L, cfg, key)
    AddTextureChoice(L, cfg, (key == "castbar" or key == "bands") or nil)
end

ROW.behind = AddBehindChoice

-- Worded as the other bars' box. Saved the other way round, as
-- use_blizzard_castbar: hidden, the game's own cast bar takes over.
function ROW.use_blizzard(L)
    local db = config.DB()
    L:Check("Show this bar",
        function() return not db.use_blizzard_castbar end,
        function(v) db.use_blizzard_castbar = not v end,
        "Unticked, this castbar is hidden and the game's own cast bar shows instead.")
end

-- Off unless ticked (nil).
function ROW.latency(L, cfg)
    L:Check("Latency bar",
        function() return cfg().show_latency == true end,
        function(v) cfg().show_latency = v end,
        "Shows your latency on each cast, as Quartz does: a red zone at the end "
            .. "of the cast, sized by the game's own world latency (its network "
            .. "display), with its length in ms under the castbar. "
            .. "On channels it sits at the start end.")
    -- latency_text nil = under the bar (the default).
    local LAG_TEXT = {
        { name = "Below bar" },
        { name = "Above bar", key = "above" },
        { name = "Beside bar", key = "side" },
        { name = "Off", key = "off" },
    }
    L:Choice("Latency text", function() return LAG_TEXT end,
        function()
            local k = cfg().latency_text
            for _, o in ipairs(LAG_TEXT) do
                if o.key == k then return o.name end
            end
            return "Below bar"
        end,
        function(sel) cfg().latency_text = sel.key end, nil,
        "Where the latency in ms is written: under or over the red zone, or "
            .. "beside the bar's end. Off shows the red zone alone.")
end

function ROW.cast_colour(L, cfg)
    L:Swatch("Cast", function() return cfg().color_cast end,
        function(c) cfg().color_cast = c end,
        function() cfg().color_cast = config.DefaultColour(DEFAULTS.castbar.color_cast, cfg()) end)
end

function ROW.cast_colours_rest(L, cfg)
    ROW.multi_colour(L, cfg)
    L:Swatch("Channel", function() return cfg().color_channel end,
        function(c) cfg().color_channel = c end,
        function() cfg().color_channel = config.DefaultColour(DEFAULTS.castbar.color_channel, cfg()) end)
    L:Swatch("Failed", function() return cfg().color_failed end,
        function(c) cfg().color_failed = c end,
        function() cfg().color_failed = config.DefaultColour(DEFAULTS.castbar.color_failed, cfg()) end)
    -- nil = the castbar's own red (Castbar.lua).
    L:Swatch("Latency", function()
            return cfg().latency_color or CopyColour(addon_data.castbar.LATENCY_COLOR)
        end,
        function(c) cfg().latency_color = c end,
        function() cfg().latency_color = nil end)
end

-- Where the spell icon goes. icon_beside nil = inside (the default).
function ROW.spell_icon(L, cfg)
    local ICON_PLACES = {
        { name = "Inside bar" },
        { name = "Beside bar", beside = true },
        { name = "Off", off = true },
    }
    L:Choice("Spell icon", function() return ICON_PLACES end,
        function()
            local c = cfg()
            if not c.show_icon then return "Off" end
            return c.icon_beside and "Beside bar" or "Inside bar"
        end,
        function(sel)
            local c = cfg()
            c.show_icon = not sel.off
            c.icon_beside = sel.beside or nil
        end, nil,
        "Inside bar puts the icon in the bar's left end, framed by its border, "
            .. "as AppelSwings draws it. Beside bar is a separate square to the "
            .. "left of the bar.")
end

function ROW.readout(L, cfg)
    L:Check("Show range readout",
        function() return cfg().enabled end,
        function(v) cfg().enabled = v end)
end

function ROW.show_yards(L, cfg)
    L:Check("Show yards instead of bands",
        function() return cfg().show_yards == true end,
        function(v)
            local t = cfg()
            t.show_yards = v
            -- The yards alone, with no box, read best big: ticked, the font
            -- goes up to 24 (not down from a bigger one); unticked, back to
            -- what it was, unless changed since.
            local cur = t.font_size or 15
            if v and cur < 24 then
                t.yards_font_was, t.font_size = cur, 24
            elseif not v and t.yards_font_was then
                if t.font_size == 24 then t.font_size = t.yards_font_was end
                t.yards_font_was = nil
            end
            -- The Font size box shows it at once (ApplySettings repaints no boxes).
            config.RefreshPanel()
        end,
        "Show only the distance in yards (e.g. 23 yd), as text in the band's "
            .. "colour, with no box behind it. Past the last range check it "
            .. "reads e.g. 45+ yd: at least that far.")
end

-- Off unless ticked (true).
-- The menu beside it: everywhere, or only in dungeons and raids
-- (cfg.dz_inst_only; never battlegrounds or arenas then).
local function DzWhere(s) return "Predict melee distance " .. (s.dz_inst_only and "(instances)" or "(anywhere)") end
function ROW.dz_meter(L, cfg)
    L:RightClick(L:Check("Predict melee distance",
        function() return cfg().dz_meter == true end,
        function(v) cfg().dz_meter = v or nil end,
        function()
            local tip = "In the dead zone, a row of boxes fills as you walk in toward "
                .. "melee and empties as you back out. If it can't follow the "
                .. "distance, you see the normal readout. Not used with Show yards "
                .. "instead of bands."
                .. "\n\n|cFF33D94DThe menu beside it: anywhere, or instances (dungeons and raids only).|r"
            -- Widths near the current one where every box is the same size.
            local list = addon_data.bands.MeterWidths(4, 6)
            if #list > 0 then
                local now = math.floor((cfg().width or 0) + 0.5)
                local parts = {}
                for _, e in ipairs(list) do
                    parts[#parts + 1] = string.format("%d (%d)%s", e[1], e[2], e[1] == now and " now" or "")
                end
                tip = tip .. "\n\n|cFFFFFF00Recommended widths, even boxes (box count):\n"
                    .. table.concat(parts, ", ") .. "|r"
            end
            return tip
        end),
        function() cfg().dz_inst_only = not cfg().dz_inst_only or nil end,
        function() return DzWhere(cfg()) end, DzWhere({}), DzWhere({ dz_inst_only = true }))
end

-- The dead-zone boxes' colours and texture.
function ROW.dz_look(L, cfg)
    local COLOURS = { { name = "Dead zone to Melee" }, { name = "Dead zone colour", plain = true } }
    L:Choice("Box colours", function() return COLOURS end,
        function() return cfg().dz_gradient == false and "Dead zone colour" or "Dead zone to Melee" end,
        function(sel)
            if sel.plain then cfg().dz_gradient = false else cfg().dz_gradient = nil end
        end, nil,
        "Fade from your Dead zone colour to your Melee colour, or use the "
            .. "Dead zone colour for every box.")
    -- dz_texture: "flat", "bar" the readout's own texture (Blizzard's art
    -- too), "own" the file in dz_tex_path (named dz_tex_name), or nil: the
    -- style decides, Blizzard on Default and Forever (bands.MeterLook). Own
    -- picks are files only.
    local FOLLOW = "Follow readout"
    local function Looks()
        local c = cfg()
        local follow = { name = FOLLOW, follow = true, path = c.texture_path or "",
            atlas = (c.texture_atlas ~= "" and c.texture_atlas) or nil }
        local out = { follow, { name = "Flat", path = "" } }
        for _, t in ipairs(TextureList()) do
            if not t.atlas and t.path and t.path ~= "" then
                out[#out + 1] = { name = t.name, path = t.path }
            end
        end
        return out
    end
    L:Choice("Box texture", Looks,
        function()
            local c = cfg()
            if c.dz_texture == "own" and c.dz_tex_name then return c.dz_tex_name end
            if c.dz_texture == "bar" then return FOLLOW end
            if addon_data.bands.MeterBlizzard(c) then return addon_data.bands.DZ_BLIZZARD.name end
            return "Flat"
        end,
        function(sel)
            local c = cfg()
            if sel.follow then
                c.dz_texture, c.dz_tex_name, c.dz_tex_path = "bar", nil, nil
            elseif sel.path == "" then
                c.dz_texture, c.dz_tex_name, c.dz_tex_path = "flat", nil, nil
            else
                c.dz_texture, c.dz_tex_name, c.dz_tex_path = "own", sel.name, sel.path
            end
        end, "texture",
        "Follow readout uses the readout's own Texture, Blizzard's art included. "
            .. "Or pick any bar texture for the boxes.",
        function()
            local cols = cfg().colors
            return type(cols) == "table" and cols.DEAD or nil
        end)
end

-- On unless unticked (nil), so existing settings keep the "yd".
function ROW.yards_unit(L, cfg)
    L:Check("Show \"yd\" after the yards",
        function() return not cfg().yards_no_unit end,
        function(v) cfg().yards_no_unit = not v or nil end,
        "With Show yards instead of bands: 23 yd when ticked, just 23 when not.")
end

function ROW.castbar_look(L, cfg)
    L:Check("Blizzard castbar look",
        function() return cfg().blizzard_frame end,
        function(v) SetCastbarLook(cfg(), v, EffectiveSkin(cfg())) end,
        CASTBAR_LOOK_TIP)
end

-- Bars that share one menu entry, as tabs on each other's page.
local MELEE_TABS = { { "mh", "Main hand" }, { "oh", "Off hand" } }
local PAGE_TABS = { mh = MELEE_TABS, oh = MELEE_TABS }

-- The cards' little drawings: the addon's green fill and the Auto Shot
-- line's white, as { from, to, r, g, b } shares of the bar.
local CARD_FILL, CARD_LINE = { 0.20, 0.85, 0.30 }, { 0.95, 0.95, 0.95 }


shared.CopyColour, shared.BAND_KEYS, shared.SpellbookBackdrop, shared.NoPortrait = CopyColour, BAND_KEYS, SpellbookBackdrop, NoPortrait
shared.CenterTitle, shared.AddPopout, shared.AddClipTopic, shared.ROW = CenterTitle, AddPopout, AddClipTopic, ROW
shared.PAGE_TABS, shared.CARD_FILL, shared.CARD_LINE = PAGE_TABS, CARD_FILL, CARD_LINE
