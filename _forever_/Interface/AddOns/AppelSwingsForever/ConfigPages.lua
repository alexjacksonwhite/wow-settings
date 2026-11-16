local _, addon_data = ...
local config = addon_data.config
local S = addon_data.settings
local DEFAULTS = S.DEFAULTS
local FontList = S.FontList
local SameColour = S.SameColour
local SafeAtlas = addon_data.swing.SafeAtlas
local shared = config.shared
local AddClipTopic, AddPopout, AttachTip, BAND_KEYS = shared.AddClipTopic, shared.AddPopout, shared.AttachTip, shared.BAND_KEYS
local BRONZE_RIM, BoxFrame, CARD_FILL, CARD_LINE = shared.BRONZE_RIM, shared.BoxFrame, shared.CARD_FILL, shared.CARD_LINE
local CopyColour, DROPDOWN_W, INK_FONT, InkFont = shared.CopyColour, shared.DROPDOWN_W, shared.INK_FONT, shared.InkFont
local LABEL_COLOR, LABEL_GAP, LABEL_X, LIST_BAR_ATLAS = shared.LABEL_COLOR, shared.LABEL_GAP, shared.LABEL_X, shared.LIST_BAR_ATLAS
local NewCheckbox, NewDropdown, NewInputBox, NewLayout = shared.NewCheckbox, shared.NewDropdown, shared.NewInputBox, shared.NewLayout
local NewNumberBox, NewRedBar, NewSwatch, NewTextBox = shared.NewNumberBox, shared.NewRedBar, shared.NewSwatch, shared.NewTextBox
local PAGE_TABS, PageHeader, ROW, ROW_PITCH = shared.PAGE_TABS, shared.PageHeader, shared.ROW, shared.ROW_PITCH
local Sound, TipOver, widgets = shared.Sound, shared.TipOver, shared.widgets
local BigText = shared.BigText

-- The pages: swing bars, castbar, range check, fonts, profiles.

local function Seg(from, to, c)
    c = c or CARD_FILL
    return { from, to, c[1], c[2], c[3] }
end

-- Melee: which way the bar fills. Two bands and Right to left exclude each
-- other (Two bands won before, with both ticked).
local function MeleeCards(cfg)
    return {
        { name = "Normal", tip = "The bar fills from the left toward the right.",
          isOn = function() local c = cfg() return not c.two_band and not c.fill_right end,
          pick = function() local c = cfg() c.two_band, c.fill_right = nil, nil end,
          segs = { Seg(0, 0.6) } },
        { name = "Right to left", tip = "The bar starts at its right end and grows toward the left.",
          isOn = function() local c = cfg() return c.fill_right and not c.two_band end,
          pick = function() local c = cfg() c.two_band, c.fill_right = nil, true end,
          segs = { Seg(0.4, 1) } },
        { name = "Two bands", tip = "Two bands grow from the bar's ends and meet in the middle when "
            .. "the swing lands, like AppelSwings.",
          isOn = function() return cfg().two_band == true end,
          pick = function() local c = cfg() c.two_band, c.fill_right = true, nil end,
          segs = { Seg(0, 0.3), Seg(0.7, 1) } },
    }
end

-- Ranged: the three looks, each with its own block of settings on the right.
local function RangedCards(cfg)
    return {
        { name = "Default", tip = "Fills left to right. The Auto Shot line marks where to stand "
            .. "still for the shot.",
          isOn = function() local c = cfg() return not c.bouk_style and not c.two_band end,
          -- As Two bands: its Auto Shot line and Windup zone back on.
          pick = function() local c = cfg() c.bouk_style, c.two_band = nil, nil
              c.windup_line, c.show_lap = nil, nil end,
          segs = { Seg(0, 0.6), Seg(0.82, 0.82, CARD_LINE) } },
        -- Named after YaHT too: with Two bands it is YaHT's bar, so players
        -- know it.
        { name = "Bouk's / YaHT", tip = "Bouk's style: the reload and the shot as two phases. Your "
            .. "Fill colour grows from the left while you must stand still, then the full bar "
            .. "drains away in white while you may move. No Auto Shot line.\n\n"
            .. "Tick Two bands for YaHT's bar: the same two phases, growing out from the middle.\n\n"
            .. "Works best with Start at 100% off (General).",
          isOn = function() return cfg().bouk_style == true end,
          -- Picking it leaves the Pip style as it is.
          pick = function() local c = cfg() c.bouk_style, c.two_band = true, nil end,
          -- Mid-reload: the white draining back toward the left end.
          segs = { Seg(0, 0.55, CARD_LINE) } },
        { name = "Two bands", tip = "Two bands grow from the bar's ends and meet when Auto Shot "
            .. "fires. The Auto Shot line shows on both.",
          isOn = function() local c = cfg() return c.two_band == true and not c.bouk_style end,
          -- Picking it brings back its Auto Shot line and Windup zone (nil
          -- counts as on): unticked under another style, they carried over
          -- unseen. The move line stays as it is.
          pick = function() local c = cfg() c.two_band, c.bouk_style = true, nil
              c.windup_line, c.show_lap = nil, nil end,
          segs = { Seg(0, 0.3), Seg(0.7, 1), Seg(0.41, 0.41, CARD_LINE), Seg(0.59, 0.59, CARD_LINE) } },
    }
end

local function BuildSwingPage(page, key, title)
    local db = config.DB()
    local function cfg() return db.bars[key] end
    -- Heroic Strike / Cleave / Maul, and a hunter's Raptor Strike: only the
    -- classes that have them get the queued-attack box and colour on the
    -- main-hand page.
    local _, class = UnitClass("player")
    local queueOpts = key == "mh" and (class == "WARRIOR" or class == "DRUID" or class == "HUNTER")
    PageHeader(page, title, key)
    local L = NewLayout(page)
    -- Left: what the bar does, then its size and place. Right: its look.
    -- Ranged has a second tab, under its style cards, for the shot's own
    -- options: the chosen style's on the left, the clip timer on the right.
    local ranged = key == "ranged"
    if ranged then L:Tabs({ "Bar", "Features" }) end
    -- Two bars that share a menu entry (Melee's hands): each page carries
    -- both in the same tab row, its own one lit; the other leads to its page.
    local hands = PAGE_TABS[key]
    if hands then
        local names, open = {}, 1
        for i, tab in ipairs(hands) do
            names[i] = tab[2]
            if tab[1] == key then open = i end
        end
        L:Tabs(names, { open = open, go = function(i) config.SelectSection(hands[i][1]) end })
    end

    -- How the bar fills (melee) or which ranged style it wears, as cards
    -- over the topics.
    if key == "mh" or key == "oh" then
        L:Cards(MeleeCards(cfg))
    elseif ranged then
        L:Cards(RangedCards(cfg))
    end

    L:Block("Basics", nil, { col = 1 })
    if key == "mob" then
        ROW.show_bar(L, cfg, "Fills toward your target's next swing, timed from when its hits "
            .. "really land. Shows while you target an enemy NPC: it works on NPCs only, not "
            .. "players. Dimmed and marked \"learning\" until it has the mob's rhythm; "
            .. "\"not on you\" while your target attacks someone else.")
        ROW.start_full(L, cfg, "The bar rests full while it has no swing to time. The mob's "
            .. "next swing resets it to empty and it fills from there.")
    elseif key == "power" then
        ROW.show_bar(L, cfg, "Your rage, energy or mana, in its own colour, drawn by the game "
            .. "itself as Blizzard's personal resource bar is.")
    elseif key == "health" then
        ROW.show_bar(L, cfg, "Your health, drawn by the game itself as the power bar is.")
    elseif key == "ranged" then
        ROW.show_bar(L, cfg)
        -- The recommendation for Bouk's / YaHT (the page has no room for a
        -- note under its left column).
        ROW.start_full(L, cfg, "The bar rests full while no shot is running. Your next shot "
            .. "resets it to empty and it fills from there.\n\nWith Bouk's / YaHT, off works best: "
            .. "the bar then rests empty, and your first shot from rest grows as its own shot "
            .. "phase instead of starting from a full white bar.")
    else
        ROW.show_bar(L, cfg)
        ROW.start_full(L, cfg)
    end
    do
        -- Cleared, the bar goes back to its own name.
        local labelCheck = ROW.show_label(L, cfg)
        local nameBox = NewInputBox(labelCheck:GetParent())
        nameBox:SetSize(40, 20)
        nameBox:SetPoint("LEFT", labelCheck.label, "RIGHT", 12, 0)
        nameBox:SetMaxLetters(32)
        -- Only as wide as its text.
        local nameProbe = nameBox:CreateFontString(nil, "OVERLAY", "ChatFontNormal")
        nameProbe:Hide()
        nameBox:HookScript("OnTextChanged", function(self)
            local path, size, flags = self:GetFont()
            if path then nameProbe:SetFont(path, size, flags) end
            nameProbe:SetText(self:GetText())
            self:SetWidth(math.max(30, math.min(140, math.ceil(nameProbe:GetStringWidth()) + 12)))
            -- The box was narrower when the text went in and stays scrolled.
            if not self:HasFocus() then self:SetCursorPosition(0) end
        end)
        -- Left at "Power", the power bar names your current power on its own.
        local function AutoName()
            if key ~= "power" or cfg().label ~= "Power" then return nil end
            local token = addon_data.swing.PowerToken()
            local name = type(token) == "string" and _G[token]
            return type(name) == "string" and name or nil
        end
        local function Show() nameBox:SetText(AutoName() or cfg().label or "") end
        local function Commit()
            local text = strtrim(nameBox:GetText() or "")
            if text == AutoName() then return Show() end
            local own = (DEFAULTS.bars[key] or {}).label
            cfg().label = text ~= "" and text or own
            config.ApplySettings()
            Show()
        end
        nameBox:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
        nameBox:SetScript("OnEscapePressed", function(self) Show() self:ClearFocus() end)
        nameBox:SetScript("OnEditFocusLost", Commit)
        Show()
        widgets[#widgets + 1] = { kind = "custom", refresh = Show }
    end
    if key == "power" or key == "health" then
        -- Its "timer" is the value (stored as show_timer, so Copy/Paste carry
        -- it), and a %. A dropdown beside each picks where on the bar it
        -- sits; in the same spot as the other, both show together.
        local POS_NAME = { LEFT = "Left", CENTER = "Centre", RIGHT = "Right" }
        local POS_LIST = { { name = "Left", key = "LEFT" }, { name = "Centre", key = "CENTER" },
            { name = "Right", key = "RIGHT" } }
        local POS_W = 72
        local function PosButton(cb, posKey, def)
            local dd = NewDropdown(cb:GetParent(), function() return POS_LIST end,
                function() return POS_NAME[cfg()[posKey] or def] end,
                function(sel) cfg()[posKey] = sel.key end, nil, POS_W)
            dd:SetPoint("LEFT", cb.label, "RIGHT", 10, 0)
            L:Extent(LABEL_X + 20 + cb.label:GetStringWidth() + 10 + POS_W)
        end
        PosButton(L:Check("Show value",
            function() return cfg().show_timer == true end,
            function(v) cfg().show_timer = v end,
            "Shows how much you have."), "value_pos", "CENTER")
        PosButton(L:Check("Show %",
            function() return cfg().show_pct == true end,
            function(v) cfg().show_pct = v end,
            "Shows how full the bar is, in percent."), "pct_pos", "RIGHT")
    end
    if key == "power" then
        -- Both on unless unticked (nil counts as on).
        L:Check("Spend flash",
            function() return cfg().power_flash ~= false end,
            function(v) cfg().power_flash = v end,
            "The part of the bar you just spent on a spell lights up and fades, as on "
                .. "Blizzard's own bar.")
        L:Check("Full glow",
            function() return cfg().power_glow ~= false end,
            function(v) cfg().power_glow = v end,
            "The bar glows once when it fills up.\n\nWorks for rage, and for mana out of "
                .. "combat. The game hides energy, and mana in combat, from addons, "
                .. "so the bar cannot tell when those are full.")
    elseif key ~= "health" then
        ROW.show_timer(L, cfg)
    end
    if queueOpts and class == "HUNTER" then
        ROW.queued_raptor(L, cfg)
    elseif queueOpts then
        ROW.queued(L, cfg)
    end
    if key == "ranged" then
        ROW.melee_reset(L, cfg)
        ROW.latency_comp(L, cfg)
        AddClipTopic(L, cfg, { col = 2, tab = 2 })

        -- The chosen style's own block, in one slot: the Default and Two
        -- bands styles draw the Auto Shot and move lines; Bouk's does not.
        local function Mode() local c = cfg() return c.bouk_style and "bouk" or (c.two_band and "two" or "default") end
        local function LineBlock(name, mode)
            L:Block(name, nil, { col = 1, tab = 2, group = "rstyle", showIf = function() return Mode() == mode end })
            -- The plain ones first, then the three with a menu beside them.
            ROW.show_lap(L, cfg)
            ROW.move_tick_colour(L, cfg, ROW.move_tick(L, cfg))
            ROW.shot_glow(L, cfg)
            -- Shortest line to longest.
            ROW.spam_cue(L, cfg)
            ROW.windup_colour(L, cfg, ROW.windup_line(L, cfg))
            ROW.past_line(L, cfg)
            AddPopout(L, page, cfg, "Line sizes", "Line sizes  >",
                "Width and height of the Auto Shot line and the move line.",
                function(P) P:Block("Lines") ROW.windup_size(P, cfg) end)
        end
        LineBlock("Default style", "default")
        -- No Auto Shot line and no Glow on each shot here: neither shows over
        -- Bouk's style (SwingBouk.lua's DrawBouk, SwingLap.lua's DrawGlow). The move line sits
        -- on its shot phase.
        L:Block("Bouk's / YaHT", nil, { col = 1, tab = 2, group = "rstyle", showIf = function() return Mode() == "bouk" end })
        ROW.move_tick_colour(L, cfg, ROW.move_tick(L, cfg))
        ROW.bouk_bands(L, cfg)
        ROW.bouk_fill(L, cfg)
        L:Check("Show Multi-Shot",
            function() return cfg().bouk_multi == true end,
            function(v) cfg().bouk_multi = v or nil end,
            "Multi-Shot's cast fills this bar as a shot phase. While on, the castbar leaves it to this bar.")
        L:Check("Show Aimed Shot",
            function() return cfg().bouk_aimed == true end,
            function(v) cfg().bouk_aimed = v or nil end,
            "Aimed Shot's cast fills this bar as a shot phase. While on, the castbar leaves it to this bar.")
        ROW.hide_idle(L, cfg)
        ROW.late_pace(L, cfg)
        ROW.spam_cue(L, cfg)
        -- Centre line's checkbox sits in the popout: a sixth row here made the
        -- shared style slot a row taller than Default's, an empty gap there.
        AddPopout(L, page, cfg, "Line sizes", "Line sizes  >",
            "Width and height of the move line, and the centre line.",
            function(P)
                P:Block("Move line") ROW.windup_size(P, cfg, true)
                P:Block("Centre line") ROW.center_line(P, cfg) ROW.center_line_size(P, cfg)
            end)
        LineBlock("Two bands style", "two")
    end

    L:Block("Size and place", nil, { col = 1 })
    ROW.size(L, cfg, key)
    ROW.position(L, cfg, key)
    ROW.ooc_alpha(L, cfg, key)
    -- Ranged: in the Bouk's / YaHT block, the one ranged style without a
    -- windup zone or Auto Shot line.
    if key == "mh" or key == "oh" then ROW.hide_idle(L, cfg, true) end

    -- Look: one line per part of the bar, its art with its colour right
    -- beside it. Then the colours that stand alone.
    L:Block("Look", nil, { col = 2 })
    ROW.style(L, cfg, key)
    ROW.texture(L, cfg, key)
    if key ~= "power" then L:Join(function() ROW.fill_colour(L, cfg, key) end) end
    ROW.border(L, cfg)
    L:Join(function() ROW.border_colour(L, cfg) end)
    ROW.behind(L, cfg)
    L:Join(function() ROW.background(L, cfg, key) end)
    if key ~= "power" and key ~= "health" then
        ROW.pip_look(L, cfg, key)
        L:Join(function() ROW.pip_colour(L, cfg) end)
    end
    ROW.text_colour(L, cfg, key)
    -- The power bar's fill wears its power's colour unless one is picked: a
    -- swatch for each power the class uses, so a druid sets mana, rage and
    -- energy in any form ("Mana colour" alone on a caster).
    if key == "power" then
        local sw = addon_data.swing
        local CLASS_POWERS = { DRUID = { "MANA", "RAGE", "ENERGY" }, WARRIOR = { "RAGE" }, ROGUE = { "ENERGY" } }
        local _, class = UnitClass("player")
        local tokens = CLASS_POWERS[class] or { "MANA" }
        -- A power the list does not know (a form or class change) still gets one.
        local now = sw.PowerToken()
        local listed = false
        for _, t in ipairs(tokens) do listed = listed or t == now end
        if now and not listed then tokens = { now, unpack(tokens) } end
        for _, token in ipairs(tokens) do
            local name = _G[token]
            if type(name) ~= "string" then name = token:sub(1, 1) .. token:sub(2):lower() end
            local function Current(p)
                return (p.power_colors and p.power_colors[token]) or p.power_color or sw.PowerColour(token)
            end
            L:Swatch(name .. " colour", function() return Current(cfg()) end,
                function(c, opened)
                    local p = cfg()
                    local own = (p.power_colors and p.power_colors[token]) or p.power_color
                    -- Opened on the power's own colour and left as it was: stays its own.
                    if own == nil and SameColour(c, opened) then return end
                    config.SplitPowerColour(p)
                    p.power_colors[token] = c
                end,
                function()
                    local p = cfg()
                    config.SplitPowerColour(p)
                    p.power_colors[token] = nil
                end)
        end
    end
    if queueOpts then ROW.queued_colour(L, cfg) end
    if queueOpts and class == "WARRIOR" then ROW.cleave_colour(L, cfg) end
    -- Bouk's style's reload colour (only Bouk's style uses it).
    if key == "ranged" then
        ROW.bouk_colour(L, cfg)
        ROW.multi_colour(L, cfg)
        ROW.aimed_colour(L, cfg)
    end
    if key == "mob" then
        L:Note("Made only for one mob hitting you at a time. Shows when the NPC you're targeting will hit you next, timed from the hits you take.\n\n"
            .. "If your target is attacking someone else, the bar is empty. If it's a player, the bar is hidden.\n\n"
            .. "With several enemies on you, it dims and keeps the last timing it had. Spotting this needs enemy nameplates on.\n\n"
            .. "A mob it hasn't seen before stays dimmed at first. Target it before the pull so it learns the mob sooner.")
    end

    L:Arrange()
end

local function BuildCastbarPage(page)
    local db = config.DB()
    local function cfg() return db.castbar end
    PageHeader(page, "Castbar", "castbar")
    local L = NewLayout(page)
    L:Block("Basics", nil, { col = 1 })
    ROW.use_blizzard(L)
    ROW.show_timer(L, cfg, "Shows the time left on the cast.")
    L:Check("Show Multi-Shot",
        function() return cfg().show_multishot ~= false end,
        function(v) cfg().show_multishot = v end,
        "Shows Multi-Shot's cast on this bar.")
    ROW.latency(L, cfg)

    L:Block("Size and place", nil, { col = 1 })
    ROW.size(L, cfg, "castbar")
    ROW.position(L, cfg, "castbar")

    -- Each part's art with its colour right beside it.
    L:Block("Look", nil, { col = 2 })
    ROW.style(L, cfg, "castbar")
    ROW.texture(L, cfg, "castbar")
    L:Join(function() ROW.cast_colour(L, cfg) end)
    ROW.border(L, cfg)
    L:Join(function() ROW.border_colour(L, cfg) end)
    ROW.behind(L, cfg)
    L:Join(function() ROW.background(L, cfg, "castbar") end)
    ROW.pip_look(L, cfg, "castbar")
    L:Join(function() ROW.pip_colour(L, cfg) end)
    ROW.spell_icon(L, cfg)
    ROW.text_colour(L, cfg, "castbar")
    ROW.cast_colours_rest(L, cfg)

    L:Arrange()
end

-- Short names for the ribbon segments; the full names stay editable below.
local BAND_SHORT = {
    MELEE = "Melee", DEAD = "Dead", Y10 = "10", Y15 = "15", Y20 = "20",
    Y25 = "25", Y30 = "30", Y35 = "35", MAX = "Max", MARK = "Mark", OOR = "OOR",
}

-- The range bands as a horizontal ribbon in a full-width bottom block: one
-- segment per band, closest (left) to furthest (right), each in its colour.
-- Clicking a segment selects it; the row below edits its colour, name and
-- on/off. The ribbon fills the page width (segments reflow on resize) and the
-- block adds no extents, so it never widens the page.
local function AddRangeRibbon(L, cfg)
    local function colorOf(key) return cfg().colors[key] or DEFAULTS.bands.colors[key] end
    local function nameFallback(key) return DEFAULTS.bands.labels[key] or key end
    local function nameOf(key)
        local s = cfg().labels and cfg().labels[key]
        if type(s) == "string" then return s end
        return nameFallback(key)
    end
    local function isOff(key) return cfg().bands_off and cfg().bands_off[key] end

    L:Block("Range bands", "bottom")
    local rrow = L:Row()   -- the ribbon spans these reserved rows
    L:Row()
    L:Row()
    local erow = L:Row()   -- the editor for the selected band

    local ribbon = CreateFrame("Frame", nil, rrow)
    -- Sat a little lower, with the bronze search-box rim so it matches the
    -- other controls' borders.
    ribbon:SetPoint("TOPLEFT", rrow, "TOPLEFT", LABEL_X - 6, -12)
    ribbon:SetPoint("TOPRIGHT", rrow, "TOPRIGHT", -7, -12)
    ribbon:SetHeight(34)
    local selKey = BAND_KEYS[1]
    local segs = {}
    local function Selected() return selKey end
    -- The readout's options stand-in shows the selected band.
    local function PreviewSelected()
        local b = addon_data.bands
        if b and b.SetPreviewBand then b.SetPreviewBand(selKey) end
    end
    PreviewSelected()

    -- The selected segment wears the game's "checked" glow (as an active
    -- action button does) and a gold rim; the rest stay plain bronze.
    local RIM_SELECTED = { 1.0, 0.9, 0.45 }
    local function PositionSel()
        for key, s in pairs(segs) do
            local on = key == selKey
            local c = on and RIM_SELECTED or BRONZE_RIM
            if s.rim then
                for _, t in ipairs(s.rim) do t:SetVertexColor(c[1], c[2], c[3]) end
            end
            s.sel:SetShown(on)
        end
    end

    -- Each segment is its own bronze-rimmed cell, like the colour swatches, so
    -- the gaps let the rims breathe.
    local SEG_SIDE, SEG_VPAD, SEG_GAP = 3, 2, 3
    local function LayoutSegs()
        local w = ribbon:GetWidth()
        if not w or w <= 1 then return end
        local n = #BAND_KEYS
        local each = (w - 2 * SEG_SIDE - SEG_GAP * (n - 1)) / n
        if each < 1 then each = 1 end
        for i, key in ipairs(BAND_KEYS) do
            local s = segs[key]
            local x = SEG_SIDE + (i - 1) * (each + SEG_GAP)
            s.btn:ClearAllPoints()
            s.btn:SetPoint("TOPLEFT", ribbon, "TOPLEFT", x, -SEG_VPAD)
            s.btn:SetPoint("BOTTOMLEFT", ribbon, "BOTTOMLEFT", x, SEG_VPAD)
            s.btn:SetWidth(each)
        end
        PositionSel()
    end

    local function RefreshRibbon()
        for _, key in ipairs(BAND_KEYS) do
            local s = segs[key]
            local c = colorOf(key)
            s.wide:SetColorTexture(c[1], c[2], c[3], 1)
            s.tall:SetColorTexture(c[1], c[2], c[3], 1)
            s.btn:SetAlpha(isOff(key) and 0.3 or 1)
            s.fs:SetText(BAND_SHORT[key] or key)
        end
        PositionSel()
    end

    -- Editor widgets, pointed at whichever band is selected.
    local swatch = NewSwatch(erow,
        function() return colorOf(Selected()) end,
        function(c) cfg().colors[Selected()] = c; RefreshRibbon() end,
        function()
            -- The style's own (Retail's dimmed, as the bars' are).
            cfg().colors[Selected()] = config.DefaultColour(DEFAULTS.bands.colors[Selected()], cfg(), true)
            RefreshRibbon()
        end)
    -- Raised a little toward the ribbon; the rest of the row hangs off it.
    swatch:SetPoint("LEFT", erow, "LEFT", LABEL_X - 1, 6)
    local nameBox = NewTextBox(erow,
        function() return nameOf(Selected()) end,
        function(s) cfg().labels = cfg().labels or {}; cfg().labels[Selected()] = s end,
        150, nil)
    nameBox:SetPoint("LEFT", swatch, "RIGHT", 8, 0)
    local showCb = NewCheckbox(erow)
    showCb:SetPoint("LEFT", nameBox, "RIGHT", 14, 0)
    local showFs = erow:CreateFontString(nil, "OVERLAY", INK_FONT)
    showFs:SetPoint("LEFT", showCb, "RIGHT", 4, 0)
    showFs:SetText("Shown")
    showFs:SetTextColor(LABEL_COLOR[1], LABEL_COLOR[2], LABEL_COLOR[3])
    showCb:SetScript("OnClick", function(box)
        local on = box:GetChecked() and true or false
        Sound(on)
        cfg().bands_off = cfg().bands_off or {}
        -- false = on, true = off.
        cfg().bands_off[Selected()] = not on
        config.ApplySettings()
        RefreshRibbon()
    end)
    AttachTip(showCb, "Shown", "Show the selected band on the readout.")

    -- The band's sound (BandSounds.lua): played when you come into this band.
    local function soundOf(key)
        local s = cfg().sounds
        return s and s[key] or "None"
    end
    local B = addon_data.bands
    local sndFs = erow:CreateFontString(nil, "OVERLAY", INK_FONT)
    sndFs:SetPoint("LEFT", showFs, "RIGHT", 18, 0)
    sndFs:SetText("Sound")
    sndFs:SetTextColor(LABEL_COLOR[1], LABEL_COLOR[2], LABEL_COLOR[3])
    local sndDd = NewDropdown(erow,
        function() return B and B.SoundList and B.SoundList() or { { name = "None" } } end,
        function()
            local n = soundOf(Selected())
            -- One from an addon that's gone: still named, marked missing.
            if B and B.SoundKnown and not B.SoundKnown(n) then return n .. " (missing)" end
            return n
        end,
        function(sel)
            local c = cfg()
            c.sounds = c.sounds or {}
            c.sounds[Selected()] = sel.name ~= "None" and sel.name or nil
            if B and B.PlaySound then B.PlaySound(sel.name) end
        end, nil, 170)
    sndDd:SetPoint("LEFT", sndFs, "RIGHT", 6, 0)
    AttachTip(sndDd, "Sound", "Played when you come into the selected band. It has to hold "
        .. "a moment first, so a flicker on an edge stays quiet, and two sounds are "
        .. "never less than a second apart. Sounds other addons share show up here too.")
    local test = CreateFrame("Button", nil, erow, "UIPanelButtonTemplate")
    test:SetSize(52, 22)
    test:SetText("Test")
    test:SetPoint("LEFT", sndDd, "RIGHT", 6, 0)
    test:SetScript("OnClick", function()
        local n = soundOf(Selected())
        if n == "None" then return end
        if not (B and B.PlaySound and B.PlaySound(n)) then
            print("|cFF33D94DAppelSwingsForever:|r couldn't play \"" .. n .. "\".")
        end
    end)
    AttachTip(test, "Test", "Plays the selected band's sound.")
    local sndInner = select(1, sndDd:GetChildren())

    local function RefreshEditor()
        local key = Selected()
        local c = colorOf(key)
        if swatch.tex then swatch.tex:SetColorTexture(c[1], c[2], c[3], c[4] or 1) end
        -- Not while typing: that would wipe a half-entered name.
        if not nameBox:HasFocus() then nameBox:SetText(nameOf(key)) end
        showCb:SetChecked(not isOff(key))
        -- The sound picker shows the newly selected band's sound.
        if sndInner and sndInner.GenerateMenu then pcall(sndInner.GenerateMenu, sndInner) end
        -- A band that's switched off is never shown, so its sound can't play.
        local on = not isOff(key)
        sndDd:SetAlpha(on and 1 or 0.4)
        test:SetEnabled(on)
    end

    for _, key in ipairs(BAND_KEYS) do
        local btn = CreateFrame("Button", nil, ribbon)
        -- Rim behind the colour, as on a swatch: only the bronze edge shows,
        -- and the rim's inner shadow does not tint the colour. Two overlapping
        -- fills, also as on a swatch, so the corners follow the rounded rim.
        local rim = BoxFrame(btn, "BACKGROUND", 0, true)
        local wide = btn:CreateTexture(nil, "ARTWORK")
        wide:SetPoint("TOPLEFT", 4, -3)
        wide:SetPoint("BOTTOMRIGHT", -4, 3)
        local tall = btn:CreateTexture(nil, "ARTWORK")
        tall:SetPoint("TOPLEFT", 3, -4)
        tall:SetPoint("BOTTOMRIGHT", -3, 4)
        local fs = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        fs:SetPoint("CENTER")
        -- Uniform white with an outline, so it reads on light and dark fills.
        local fn, fsz = fs:GetFont()
        if fn then fs:SetFont(fn, fsz, "OUTLINE") end
        fs:SetTextColor(1, 1, 1)
        -- Hover: the standard button highlight. Selected: the checked glow,
        -- under the label so the text stays crisp.
        btn:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
        local sel = btn:CreateTexture(nil, "OVERLAY", nil, -1)
        sel:SetTexture("Interface\\Buttons\\CheckButtonHilight")
        sel:SetBlendMode("ADD")
        sel:SetAllPoints(btn)
        sel:Hide()
        segs[key] = { btn = btn, wide = wide, tall = tall, fs = fs, rim = rim, sel = sel }
        btn:SetScript("OnClick", function()
            -- Save a name being typed to the band it was typed for first
            -- (losing focus commits it), then switch.
            if nameBox:HasFocus() then nameBox:ClearFocus() end
            selKey = key
            PreviewSelected()
            RefreshRibbon()
            RefreshEditor()
        end)
        AttachTip(btn, nameFallback(key), "Click to edit this band below.")
    end

    ribbon:SetScript("OnSizeChanged", LayoutSegs)
    LayoutSegs()
    RefreshRibbon()
    RefreshEditor()
    -- Repainted with the rest of the panel (Defaults, profile load).
    widgets[#widgets + 1] = { kind = "custom", refresh = function()
        RefreshRibbon()
        RefreshEditor()
    end }
end

local function BuildBandsPage(page)
    local db = config.DB()
    local function cfg() return db.bands end
    PageHeader(page, "Range check", "bands")
    local L = NewLayout(page)
    L:Block("Basics", nil, { col = 1 })
    ROW.readout(L, cfg)
    ROW.show_yards(L, cfg)
    ROW.yards_unit(L, cfg)
    ROW.dz_meter(L, cfg)
    ROW.castbar_look(L, cfg)

    L:Block("Size and place", nil, { col = 1 })
    ROW.size(L, cfg, "bands")
    ROW.position(L, cfg, "bands")
    ROW.ooc_alpha(L, cfg, "bands")

    L:Block("Look", nil, { col = 2 })
    ROW.style(L, cfg, "bands")
    ROW.texture(L, cfg, "bands")
    ROW.border(L, cfg)
    L:Join(function() ROW.border_colour(L, cfg) end)
    -- The dead-zone boxes' colours and texture.
    ROW.dz_look(L, cfg)
    ROW.text_colour(L, cfg, "bands")

    -- The bands as a "ribbon": one bar across the page, segments in order
    -- (closest left to furthest right), each a band in its colour, doubling as
    -- a preview of the readout. Click a segment to edit it below. A full-width
    -- bottom block, so the ribbon fits the page width and never widens it.
    AddRangeRibbon(L, cfg)

    L:Arrange()
end

-- The Fonts page: pick a bar (or All bars, which writes every bar as you
-- change it), then edit just that one: its label's font, size and outline,
-- its second text's size and outline (the timer, or the power and health
-- bars' value), its colour and shadow, and a Reset; the castbar's latency
-- text last. One short block: the window takes the tallest page's height
-- (a table of every bar doubled it). The clip timer keeps its own in its
-- pop-out.
local FONT_BARS = { { "mh", "Main hand" }, { "oh", "Off hand" }, { "ranged", "Ranged" },
    { "castbar", "Castbar" }, { "mob", "Enemy swing" }, { "bands", "Range check" },
    { "power", "Power" }, { "health", "Health" } }
-- Each bar's second text, by its name here; the range check has none.
local SECOND_TEXT = { mh = "Timer", oh = "Timer", ranged = "Timer", castbar = "Timer",
    mob = "Timer", power = "Value", health = "Value" }
-- Monochrome draws a font without smoothing: crisp for pixel fonts.
local OUTLINES = { { name = "None", flags = "" }, { name = "Outline", flags = "OUTLINE" },
    { name = "Thick outline", flags = "THICKOUTLINE" }, { name = "Monochrome", flags = "MONOCHROME" },
    { name = "Outline, mono", flags = "OUTLINE, MONOCHROME" },
    { name = "Thick, mono", flags = "THICKOUTLINE, MONOCHROME" } }
local function OutlineName(flags)
    for _, o in ipairs(OUTLINES) do
        if o.flags == (flags or "") then return o.name end
    end
    return OUTLINES[1].name
end
local FONT_SIZE_MAX = 64
-- Where each column starts, from the row's left; the font list is wider
-- than the other dropdowns so a name like "Friz Quadrata TT" fits.
-- The bar list on the left; the editor's lines right of it share these
-- columns, so they read as one grid. As wide as the old table page.
local FONTS_NAV_W, FONTS_NAV_GAP, FONTS_NAV_H = 112, 14, 23
local EDIT_X = LABEL_X + FONTS_NAV_W + FONTS_NAV_GAP
local FONT_COL_X, FONT_DD_W = EDIT_X + 66, 140
local SIZE_COL_X = FONT_COL_X + FONT_DD_W + 14
local OUTLINE_COL_X = SIZE_COL_X + 30 + 18
local FONTS_RIGHT = OUTLINE_COL_X + DROPDOWN_W
local RESET_W = 60

local function BuildFontsPage(page)
    local db = config.DB()
    local schema = addon_data.schema
    PageHeader(page, "Fonts")
    local L = NewLayout(page)

    -- This page's own controls, from here to the end of BuildFontsPage:
    -- refreshed alone (Refresh), the rest of the window once you leave the
    -- page (panelStale, Select).
    local firstWidget = #widgets + 1
    local lastWidget
    local function Refresh()
        config.RefreshPanel(firstWidget, lastWidget)
        config.panelStale = true
    end

    -- tip: over the name itself (the row starts under the bar list).
    local function Label(row, text, tipTitle, tipText)
        local fs = row:CreateFontString(nil, "OVERLAY", INK_FONT)
        fs:SetPoint("LEFT", row, "LEFT", EDIT_X, 0)
        fs:SetText(text)
        if tipTitle then TipOver(fs, tipTitle, tipText) end
        return fs
    end
    local function Size(row, get, set)
        local b = NewNumberBox(row, 6, FONT_SIZE_MAX, get, set)
        b.range:SetText("")
        b.range:Hide()
        b:SetPoint("LEFT", row, "LEFT", SIZE_COL_X + 3, 0)
        return b
    end
    local function Outline(row, get, set)
        local d = NewDropdown(row, function() return OUTLINES end,
            function() return OutlineName(get()) end, function(e) set(e.flags) end)
        d:SetPoint("LEFT", row, "LEFT", OUTLINE_COL_X, 0)
        L:Extent(FONTS_RIGHT)
        return d
    end

    -- A bar's text back to its style's, as Defaults sets it (the
    -- base defaults before, which dropped Retail's outline): the addon's
    -- font, its size, outline, shadow and colour, timer and latency text.
    local function ResetText(key)
        local c = schema.Cfg(db, key)
        local d = config.StyleSection(key) or {}
        c.font, c.font_path = db.font or d.font, db.font_path or d.font_path
        c.font_size, c.font_flags = d.font_size, d.font_flags
        c.timer_size, c.timer_flags, c.font_shadow = d.timer_size, d.timer_flags, d.font_shadow
        c.timer_font, c.timer_font_path = d.timer_font, d.timer_font_path
        c.latency_size, c.latency_flags = d.latency_size, d.latency_flags
        c.spam_font, c.spam_font_path, c.spam_size, c.spam_flags = d.spam_font, d.spam_font_path, d.spam_size, d.spam_flags
        c.label_pos, c.label_x, c.label_y = nil, nil, nil
        c.timer_pos, c.timer_x, c.timer_y = nil, nil, nil
        c.spam_pos, c.spam_x, c.spam_y = nil, nil, nil
        c.font_color = CopyColour(d.font_color or { 1, 1, 1, 1 })
    end

    -- The bar being edited: a key of FONT_BARS, or "all". Kept for the session.
    local ALL = "all"
    config.fontsBar = config.fontsBar or "mh"
    local function Sel() return config.fontsBar end
    -- The bar All bars shows (its sample, its values, what Copy takes).
    local ALL_SHOWS = "ranged"
    -- The bar the lines show: ALL_SHOWS for All bars.
    local function cfg() return schema.Cfg(db, Sel() == ALL and ALL_SHOWS or Sel()) end
    local function Def()
        local key = Sel() == ALL and ALL_SHOWS or Sel()
        return DEFAULTS.bars[key] or DEFAULTS[key] or {}
    end
    -- A change goes to the bar picked, or to every bar (only those with a
    -- second text for the timer's settings).
    -- A change repaints only the preview (Preview, below); the other pages
    -- catch up when you go to them (panelStale).
    local Preview
    local function Write(fn, secondOnly)
        if Sel() ~= ALL then
            fn(cfg(), Sel())
        else
            for _, b in ipairs(FONT_BARS) do
                if not secondOnly or SECOND_TEXT[b[1]] then fn(schema.Cfg(db, b[1]), b[1]) end
            end
        end
        config.panelStale = true
        if Preview then Preview() end
    end

    local BAR_LIST = { { name = "All bars", key = ALL } }
    for _, b in ipairs(FONT_BARS) do BAR_LIST[#BAR_LIST + 1] = { name = b[2], key = b[1] } end

    L:Block("Text", nil, { col = 1 })
    local Update  -- below: shows the lines this bar has

    -- The preview: two rows, a sample of the bar picked in its own texture,
    -- colour, height (up to the two rows), font, sizes, outline and shadow.
    local row = L:Row()
    L:Row()
    local sw = addon_data.swing
    -- Starts at the Font column, so it lines up with the controls under it.
    local pv = CreateFrame("Frame", nil, row)
    pv:SetPoint("TOPLEFT", row, "TOPLEFT", FONT_COL_X, -4)
    pv:SetSize(FONTS_RIGHT - FONT_COL_X, 2 * ROW_PITCH - 8)
    local pvBar = CreateFrame("Frame", nil, pv)
    pvBar:SetPoint("LEFT")
    local pvBg = pvBar:CreateTexture(nil, "BACKGROUND")
    pvBg:SetAllPoints()
    local pvFill = pvBar:CreateTexture(nil, "ARTWORK")
    pvFill:SetPoint("TOPLEFT")
    pvFill:SetPoint("BOTTOMLEFT")
    local pvEdge = pvBar:CreateTexture(nil, "BORDER")
    pvEdge:SetPoint("TOPLEFT", -1, 1)
    pvEdge:SetPoint("BOTTOMRIGHT", 1, -1)
    pvEdge:SetColorTexture(0, 0, 0, 1)
    local pvLabel = pvBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    pvLabel:SetPoint("LEFT", 4, 0)
    local pvTimer = pvBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    pvTimer:SetPoint("RIGHT", -4, 0)
    local pvSpam = pvBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    -- What each bar's sample says.
    local SAMPLE = { castbar = "Aimed Shot", bands = "Melee", power = "Mana", health = "Health" }
    local NAMES = {}
    for _, b in ipairs(FONT_BARS) do NAMES[b[1]] = b[2] end
    function Preview()
        local key = Sel() == ALL and ALL_SHOWS or Sel()
        local c, d = cfg(), Def()
        -- The bar's own size, as far as the room allows.
        local maxH, maxW = pv:GetHeight(), pv:GetWidth()
        local barW = math.max(40, math.min(tonumber(c.width) or 240, maxW))
        pvBar:SetSize(barW, math.max(8, math.min(tonumber(c.height) or 18, maxH)))
        local bg = c.bg_color or { 0, 0, 0, 0.6 }
        pvBg:SetColorTexture(bg[1], bg[2], bg[3], bg[4] or 0.6)
        -- The range check as its readout shows a band: filled end to end in
        -- the band's colour (Melee here), its name centred. The others part
        -- filled, the label left and the timer right.
        local band = key == "bands"
        local fc = c.color or c.color_cast or { 0.2, 0.85, 0.3, 1 }
        if band then
            fc = (c.colors and c.colors.MELEE) or (d.colors and d.colors.MELEE) or fc
        end
        sw.PaintFill(pvFill, c.texture_atlas, c.texture_path, fc, c.atlas_raw, true)
        pvFill:SetWidth(band and barW or barW * 0.62)
        sw.PlaceText(pvLabel, pvBar, c.label_pos or (band and "CENTER" or "LEFT"), c.label_x, c.label_y, 4)
        sw.PlaceText(pvTimer, pvBar, c.timer_pos or "RIGHT", c.timer_x, c.timer_y, 4)
        local path = c.font_path or STANDARD_TEXT_FONT
        local tc = c.font_color or { 1, 1, 1, 1 }
        sw.SetFontSafe(pvLabel, path, c.font_size or d.font_size or 11, c.font_flags, c.font_shadow)
        pvLabel:SetTextColor(tc[1], tc[2], tc[3], tc[4] or 1)
        pvLabel:SetText(Sel() == ALL and "Every bar" or SAMPLE[key] or c.label or NAMES[key])
        local second = Sel() == ALL or SECOND_TEXT[key]
        pvTimer:SetShown(second and true or false)
        if second then
            sw.SetFontSafe(pvTimer, c.timer_font_path or path, c.timer_size or c.font_size or d.font_size or 11,
                c.timer_flags or c.font_flags, c.font_shadow)
            pvTimer:SetTextColor(tc[1], tc[2], tc[3], tc[4] or 1)
            pvTimer:SetText((key == "power" or key == "health") and "100%" or "1.4")
        end
        local spam = Sel() == "ranged" and c.spam_cue ~= false and c.spam_text ~= false
        pvSpam:SetShown(spam)
        if spam then
            local size = c.spam_size or sw.SpamAutoSize(pvBar:GetHeight())
            sw.SetFontSafe(pvSpam, c.spam_font_path or path, size, c.spam_flags or "THICKOUTLINE", false)
            pvSpam:SetTextColor(1, 0.78, 0.78, 1)
            pvSpam:SetText("SPAM")
            -- Automatic sits in the windup box, unless a timer on the bar is there.
            local inBox = not c.spam_pos and not c.bouk_style and not c.two_band
                and not (c.show_timer and (c.timer_pos or "RIGHT") == "RIGHT")
            if inBox then
                pvSpam:ClearAllPoints()
                pvSpam:SetPoint("CENTER", pvBar, "LEFT", barW * 0.887 + (c.spam_x or 0), c.spam_y or 0)
            else
                sw.PlaceText(pvSpam, pvBar, c.spam_pos or "CENTER", c.spam_x, c.spam_y, 4)
            end
        end
    end
    widgets[#widgets + 1] = { kind = "custom", refresh = Preview }

    -- The bar list: the main menu's bars, smaller, beside the editor. The
    -- one being edited glows gold, as the open page does in the menu.
    local nav = CreateFrame("Frame", nil, row)
    nav:SetPoint("TOPLEFT", row, "TOPLEFT", LABEL_X, 0)
    nav:SetSize(FONTS_NAV_W, #BAR_LIST * FONTS_NAV_H)
    local navButtons = {}
    local function NavPaint()
        for _, b in ipairs(navButtons) do
            local on = b.key == Sel()
            b.sel:SetShown(on)
            if on then b.text:SetTextColor(1, 1, 1) else b.text:SetTextColor(1, 0.82, 0) end
        end
    end
    for i, e in ipairs(BAR_LIST) do
        local b = CreateFrame("Button", nil, nav)
        b:SetSize(FONTS_NAV_W, FONTS_NAV_H - 1)
        b:SetPoint("TOPLEFT", 0, -(i - 1) * FONTS_NAV_H)
        b.key = e.key
        local box = b:CreateTexture(nil, "BACKGROUND")
        box:SetAllPoints()
        local barred = SafeAtlas(box, LIST_BAR_ATLAS)
        if not barred then box:SetColorTexture(0.08, 0.06, 0.04, 1) end
        b.sel = b:CreateTexture(nil, "ARTWORK")
        b.sel:SetAllPoints()
        local hl = b:CreateTexture(nil, "HIGHLIGHT")
        hl:SetAllPoints()
        if barred then
            b.sel:SetAtlas(LIST_BAR_ATLAS)
            b.sel:SetBlendMode("ADD")
            b.sel:SetVertexColor(1, 0.75, 0.2)
            b.sel:SetAlpha(0.9)
            hl:SetAtlas(LIST_BAR_ATLAS)
            hl:SetBlendMode("ADD")
            hl:SetAlpha(0.3)
        else
            b.sel:SetColorTexture(1, 0.82, 0, 0.35)
            hl:SetColorTexture(1, 1, 1, 0.1)
        end
        b.text = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        b.text:SetPoint("LEFT", 8, 0)
        b.text:SetText(e.name)
        b:SetScript("OnClick", function()
            Sound(true)
            config.fontsBar = e.key
            Update()
            config.RefreshPanel(firstWidget, lastWidget)
        end)
        if e.key == ALL then
            AttachTip(b, "All bars", "Every change here goes to every bar at once, as you make it.")
        end
        navButtons[#navButtons + 1] = b
    end

    -- Column heads, small, over the columns every line shares.
    row = L:Row()
    for _, h in ipairs({ { "Font", FONT_COL_X }, { "Size", SIZE_COL_X }, { "Outline", OUTLINE_COL_X } }) do
        local fs = row:CreateFontString(nil, "OVERLAY", InkFont("GameFontHighlightSmall", 12))
        fs:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", h[2] + 2, 2)
        fs:SetText(h[1])
    end

    row = L:Row()
    Label(row, "Label", "Label", "The bar's name: its font, size and outline.")
    local font = NewDropdown(row, FontList, function() return cfg().font or db.font end, function(e)
        if Sel() == ALL then db.font, db.font_path = e.name, e.path end
        Write(function(c) c.font, c.font_path = e.name, e.path end)
    end, "font", FONT_DD_W)
    font:SetPoint("LEFT", row, "LEFT", FONT_COL_X, 0)
    Size(row, function() return cfg().font_size or Def().font_size or 11 end,
        function(v) Write(function(c) c.font_size = v end) end)
    Outline(row, function() return cfg().font_flags end,
        function(f) Write(function(c) c.font_flags = f end) end)

    -- The second text: its own size and outline, else the label's. The range
    -- check has none: the line says so, so the block keeps its shape.
    row = L:Row()
    local secondLabel = Label(row, "Timer", "Timer", "The countdown (the value and % on the power and health "
        .. "bars): its own font, size and outline. Same as label follows the label's font.")
    -- Its own font, or "Same as label" (nil: follows the label's).
    local SAME = "Same as label"
    local function TimerFonts()
        local list = { { name = SAME, same = true } }
        for _, e in ipairs(FontList()) do list[#list + 1] = e end
        return list
    end
    local secondFont = NewDropdown(row, TimerFonts, function() return cfg().timer_font or SAME end,
        function(e)
            Write(function(c)
                if e.same then c.timer_font, c.timer_font_path = nil, nil
                else c.timer_font, c.timer_font_path = e.name, e.path end
            end, true)
        end, "font", FONT_DD_W)
    secondFont:SetPoint("LEFT", row, "LEFT", FONT_COL_X, 0)
    local secondSize = Size(row, function() return cfg().timer_size or cfg().font_size or Def().font_size or 11 end,
        function(v) Write(function(c) c.timer_size = v end, true) end)
    local secondOutline = Outline(row, function() return cfg().timer_flags or cfg().font_flags end,
        function(f) Write(function(c) c.timer_flags = f end, true) end)
    local noSecond = row:CreateFontString(nil, "OVERLAY", InkFont("GameFontHighlightSmall", 12))
    noSecond:SetPoint("LEFT", row, "LEFT", FONT_COL_X + 2, 0)
    noSecond:SetText("The range check has no timer.")
    noSecond:SetTextColor(LABEL_COLOR[1], LABEL_COLOR[2], LABEL_COLOR[3])

    -- The castbar's Latency and the ranged bar's Spam share the row under
    -- the timer; no bar has both, and the others say so to keep the shape.
    local latency = L:Row()
    -- The ranged bar's clip timer has the line under that (empty for the
    -- other bars, so the block keeps its shape).
    local clipRow = L:Row()
    local noExtra = latency:CreateFontString(nil, "OVERLAY", InkFont("GameFontHighlightSmall", 12))
    noExtra:SetPoint("LEFT", latency, "LEFT", FONT_COL_X + 2, 0)
    noExtra:SetText("This bar has no extra text.")
    noExtra:SetTextColor(LABEL_COLOR[1], LABEL_COLOR[2], LABEL_COLOR[3])

    -- Colour and shadow on one line; Reset goes with Copy and Paste below.
    row = L:Row()
    Label(row, "Colour", "Colour", "The colour of all of this bar's text. The same as Text colour on the bar's own page.")
    local swatch = NewSwatch(row, function() return cfg().font_color or { 1, 1, 1, 1 } end,
        function(nc) Write(function(c) c.font_color = CopyColour(nc) end) end,
        function() Write(function(c, key)
            local d = DEFAULTS.bars[key] or DEFAULTS[key] or {}
            c.font_color = CopyColour(d.font_color or { 1, 1, 1, 1 })
        end) end)
    swatch:SetPoint("LEFT", row, "LEFT", FONT_COL_X, 0)
    -- Ticked: a drop shadow under the text. Untouched (nil) it is on.
    local function Shadowed()
        return cfg().font_shadow ~= false
    end
    local cb = NewCheckbox(row)
    cb:SetPoint("LEFT", row, "LEFT", SIZE_COL_X, 0)
    local cbText = row:CreateFontString(nil, "OVERLAY", INK_FONT)
    cbText:SetPoint("LEFT", cb, "RIGHT", 4, 0)
    cbText:SetText("Shadow")
    cbText:SetTextColor(LABEL_COLOR[1], LABEL_COLOR[2], LABEL_COLOR[3])
    cb:SetChecked(Shadowed())
    cb:SetScript("OnClick", function(box)
        local on = box:GetChecked() and true or false
        Sound(on)
        Write(function(c) c.font_shadow = on end)
        config.ApplySettings()
    end)
    AttachTip(cb, "Shadow", "A drop shadow under the text. On unless unticked.")
    widgets[#widgets + 1] = { kind = "check", frame = cb, get = Shadowed }
    local reset = NewRedBar(row, "Reset", RESET_W, 20, true)
    reset:SetPoint("LEFT", row, "LEFT", FONTS_RIGHT - RESET_W, 0)
    AttachTip(reset, "Reset", "Puts this bar's text back to its style's (every bar's, with All bars): the addon's font, and the style's size, outline, shadow and colour.")
    reset:SetScript("OnClick", function()
        Sound(true)
        Write(function(_, key) ResetText(key) end)
        config.ApplySettings()
        Refresh()
    end)

    -- Copy one bar's whole text setup, Paste it onto the bar picked (every
    -- bar with All bars): set one up, hand it to the others. For this
    -- session; the timer's settings skip the range check, the latency's
    -- every bar but the castbar.
    local CLIP_KEYS = { "font", "font_path", "font_size", "font_flags", "font_shadow", "font_color",
        "timer_font", "timer_font_path", "timer_size", "timer_flags", "latency_size", "latency_flags",
        "spam_font", "spam_font_path", "spam_size", "spam_flags",
        "label_pos", "label_x", "label_y", "timer_pos", "timer_x", "timer_y", "spam_pos", "spam_x", "spam_y" }
    local TIMER_KEYS = { timer_font = true, timer_font_path = true, timer_size = true, timer_flags = true,
        timer_pos = true, timer_x = true, timer_y = true }
    local LATENCY_KEYS = { latency_size = true, latency_flags = true }
    local SPAM_KEYS = { spam_font = true, spam_font_path = true, spam_size = true, spam_flags = true,
        spam_pos = true, spam_x = true, spam_y = true }
    row = L:Row()
    local copied = row:CreateFontString(nil, "OVERLAY", InkFont("GameFontHighlightSmall", 12))
    copied:SetPoint("LEFT", row, "LEFT", EDIT_X, 0)
    copied:SetTextColor(LABEL_COLOR[1], LABEL_COLOR[2], LABEL_COLOR[3])
    local function ShowCopied()
        local clip = config.fontsClip
        copied:SetText(clip and ("Copied: " .. clip.name) or "Nothing copied")
    end
    local copy = NewRedBar(row, "Copy", RESET_W, 20, true)
    copy:SetPoint("LEFT", row, "LEFT", FONTS_RIGHT - 2 * RESET_W - 6, 0)
    reset:SetParent(row)
    reset:ClearAllPoints()
    reset:SetPoint("RIGHT", copy, "LEFT", -6, 0)
    AttachTip(copy, "Copy", "Copies this bar's whole text setup: the label's font, size, outline, colour and shadow, the timer's, and the castbar's latency text.")
    copy:SetScript("OnClick", function()
        Sound(true)
        local c, values = cfg(), {}
        for _, k in ipairs(CLIP_KEYS) do
            local v = c[k]
            values[k] = type(v) == "table" and CopyColour(v) or v
        end
        -- All bars shows ALL_SHOWS's, so that is what it copies.
        config.fontsClip = { name = NAMES[Sel() == ALL and ALL_SHOWS or Sel()], values = values }
        ShowCopied()
    end)
    local paste = NewRedBar(row, "Paste", RESET_W, 20, true)
    paste:SetPoint("LEFT", row, "LEFT", FONTS_RIGHT - RESET_W, 0)
    AttachTip(paste, "Paste", "Gives this bar (every bar, with All bars) the text setup copied last.")
    paste:SetScript("OnClick", function()
        local clip = config.fontsClip
        if not clip then
            Sound(false)
            return
        end
        Sound(true)
        Write(function(c, key)
            for _, k in ipairs(CLIP_KEYS) do
                local skip = (TIMER_KEYS[k] and not SECOND_TEXT[key]) or (LATENCY_KEYS[k] and key ~= "castbar")
                    or (SPAM_KEYS[k] and key ~= "ranged")
                if not skip then
                    local v = clip.values[k]
                    c[k] = type(v) == "table" and CopyColour(v) or v
                end
            end
        end)
        config.ApplySettings()
        Refresh()
    end)
    ShowCopied()

    local latLabel = Label(latency, "Latency", "Latency", "The castbar's latency text (its ms, by the red zone): its size and outline.")
    local latSize = Size(latency, function() return cfg().latency_size or 9 end,
        function(v) Write(function(c) c.latency_size = v end) end)
    local latOutline = Outline(latency, function() return cfg().latency_flags or "" end,
        function(f) Write(function(c) c.latency_flags = f end) end)
    -- The spam cue's SPAM word (Ranged page). Unset, it takes the label's
    -- font, nearly the bar's height and a thick outline.
    local spamLabel = Label(latency, "Spam", "Spam", "The spam cue's SPAM word on the ranged bar: its own "
        .. "font, size and outline. Until you pick a size it fits the bar's height.")
    local spamFont = NewDropdown(latency, TimerFonts, function() return cfg().spam_font or SAME end,
        function(e)
            Write(function(c, key)
                if key ~= "ranged" then return end
                if e.same then c.spam_font, c.spam_font_path = nil, nil
                else c.spam_font, c.spam_font_path = e.name, e.path end
            end)
        end, "font", FONT_DD_W)
    spamFont:SetPoint("LEFT", latency, "LEFT", FONT_COL_X, 0)
    local spamSize = Size(latency,
        function() return cfg().spam_size or sw.SpamAutoSize(tonumber(cfg().height) or Def().height or 18) end,
        function(v) Write(function(c, key) if key == "ranged" then c.spam_size = v end end) end)
    local spamOutline = Outline(latency, function() return cfg().spam_flags or "THICKOUTLINE" end,
        function(f) Write(function(c, key) if key == "ranged" then c.spam_flags = f end end) end)
    -- The clip timer's +0.00 (Ranged page, Features). Unset, it takes the
    -- bar's font, size 10 and a plain outline (thick, if that was ticked
    -- when it was still a box on the Ranged page).
    local clipLabel = Label(clipRow, "Clip", "Clip timer", "The clip timer's text on the ranged bar: its own "
        .. "font, size and outline. Same as label follows the bar's font.")
    local clipFont = NewDropdown(clipRow, TimerFonts, function() return cfg().clip_font or SAME end,
        function(e)
            Write(function(c, key)
                if key ~= "ranged" then return end
                if e.same then c.clip_font, c.clip_font_path = nil, nil
                else c.clip_font, c.clip_font_path = e.name, e.path end
            end)
        end, "font", FONT_DD_W)
    clipFont:SetPoint("LEFT", clipRow, "LEFT", FONT_COL_X, 0)
    local clipSize = Size(clipRow, function() return cfg().clip_size or 10 end,
        function(v) Write(function(c, key) if key == "ranged" then c.clip_size = v end end) end)
    local clipOutline = Outline(clipRow,
        function()
            local c = cfg()
            return c.clip_flags or (c.clip_thick and "THICKOUTLINE" or "OUTLINE")
        end,
        function(f) Write(function(c, key) if key == "ranged" then c.clip_flags = f end end) end)

    -- Where each text sits on its bar, and a nudge in pixels from there.
    L:Block("Position", nil, { col = 1 })
    row = L:Row()
    for _, h in ipairs({ { "Where", FONT_COL_X }, { "X", SIZE_COL_X }, { "Y", OUTLINE_COL_X } }) do
        local fs = row:CreateFontString(nil, "OVERLAY", InkFont("GameFontHighlightSmall", 12))
        fs:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", h[2] + 2, 2)
        fs:SetText(h[1])
    end
    local SPOTS = { { name = "Left", pos = "LEFT" }, { name = "Center", pos = "CENTER" }, { name = "Right", pos = "RIGHT" },
        { name = "Outside left", pos = "OUTSIDE_LEFT" }, { name = "Outside right", pos = "OUTSIDE_RIGHT" },
        { name = "Above", pos = "ABOVE" }, { name = "Below", pos = "BELOW" } }
    local SPOT_NAME = {}
    for _, e in ipairs(SPOTS) do SPOT_NAME[e.pos] = e.name end
    local AUTO = "Automatic"
    local SPAM_SPOTS = { { name = AUTO } }
    for _, e in ipairs(SPOTS) do SPAM_SPOTS[#SPAM_SPOTS + 1] = e end
    -- def: the spot nil stands for (nil for Automatic). Picking it saves nil,
    -- which keeps the castbar's own spot beside its latency zone.
    local function PositionRow(name, tip, prefix, def, secondOnly, ranged)
        local r = L:Row()
        local tag = Label(r, name, name, tip)
        local posKey, xKey, yKey = prefix .. "_pos", prefix .. "_x", prefix .. "_y"
        local function W(fn)
            Write(function(c, key)
                -- All bars leaves the range check's centred text alone.
                if Sel() == ALL and key == "bands" then return end
                if not ranged or key == "ranged" then fn(c, key) end
            end, secondOnly)
        end
        local function DefFor(key)
            if type(def) == "function" then return def(key) end
            return def
        end
        local function Default()
            if ranged then return AUTO end
            return SPOT_NAME[DefFor(Sel())]
        end
        local dd = NewDropdown(r, function() return ranged and SPAM_SPOTS or SPOTS end,
            function() return SPOT_NAME[cfg()[posKey]] or Default() end,
            function(e)
                W(function(c, key) c[posKey] = e.pos ~= DefFor(key) and e.pos or nil end)
            end, nil, FONT_DD_W)
        dd:SetPoint("LEFT", r, "LEFT", FONT_COL_X, 0)
        local function Offset(key, x)
            local b = NewNumberBox(r, -99, 99, function() return cfg()[key] or 0 end,
                function(v) W(function(c) c[key] = v ~= 0 and v or nil end) end)
            b.range:SetText("")
            b.range:Hide()
            b:SetPoint("LEFT", r, "LEFT", x + 3, 0)
            return b
        end
        return r, tag, dd, Offset(xKey, SIZE_COL_X), Offset(yKey, OUTLINE_COL_X)
    end
    PositionRow("Label", "Where the bar's name sits.", "label", function(key)
        return key == "bands" and "CENTER" or "LEFT"
    end)
    local posTimerRow = PositionRow("Timer", "Where the countdown sits.", "timer", "RIGHT", true)
    local posSpamRow = PositionRow("Spam", "Where the SPAM word sits. Automatic puts it in the windup box, or mid-bar when "
        .. "the timer is in the way.", "spam", nil, false, true)

    -- The lines this bar has: Value on the power and health bars, no second
    -- text on the range check, Latency on the castbar only, Spam on the
    -- ranged bar only.
    function Update()
        local key = Sel()
        local second = key == ALL and "Timer" or SECOND_TEXT[key]
        -- All bars says "Timer" too: the column is sized to it, so a longer
        -- name runs into the dropdown (the tip covers the value text).
        secondLabel:SetText(second or "Timer")
        secondFont:SetShown(second ~= nil)
        secondSize:SetShown(second ~= nil)
        secondOutline:SetShown(second ~= nil)
        noSecond:SetShown(second == nil)
        local lat, spam = key == "castbar", key == "ranged"
        noExtra:SetShown(not lat and not spam)
        for _, w in ipairs({ latLabel, latSize, latOutline }) do w:SetShown(lat) end
        for _, w in ipairs({ spamLabel, spamFont, spamSize, spamOutline }) do w:SetShown(spam) end
        for _, w in ipairs({ clipLabel, clipFont, clipSize, clipOutline }) do w:SetShown(spam) end
        -- The power and health value has its own spot (right-click on its page).
        posTimerRow:SetShown(key ~= "bands" and key ~= "power" and key ~= "health")
        posSpamRow:SetShown(key == "ranged")
        NavPaint()
        Preview()
    end
    Update()
    lastWidget = #widgets

    L:Arrange(true)
end

-- The Profiles page: a name box to save this character's layout, Export and
-- Import, and the account's saved profiles, each with Export, Load and Delete.
local PROFILE_ROWS = 8

-- How wide a profile's name may grow before it is cut short.
local PROFILE_NAME_W = 140

local function BuildProfilesPage(page)
    PageHeader(page, "Profiles")
    local L = NewLayout(page)

    L:Block("Save")
    local srow = L:Row()
    local label = srow:CreateFontString(nil, "OVERLAY", INK_FONT)
    label:SetPoint("LEFT", srow, "LEFT", LABEL_X, 0)
    label:SetText("Save as")
    label:SetTextColor(LABEL_COLOR[1], LABEL_COLOR[2], LABEL_COLOR[3])

    local save = NewRedBar(srow, "Save", 80, 24, true)
    save:SetPoint("RIGHT", srow, "RIGHT", -10, 0)

    local eb = NewInputBox(srow)
    eb:SetHeight(20)
    eb:SetPoint("LEFT", label, "RIGHT", LABEL_GAP + 5, 0)
    eb:SetPoint("RIGHT", save, "LEFT", -10, 0)
    -- No cap here: a pasted settings string must arrive whole (names are cut
    -- to 32 when saved).
    eb:SetMaxLetters(0)
    eb:SetScript("OnEscapePressed", eb.ClearFocus)

    -- Share: this character's settings as a string to send, or someone
    -- else's pasted in.
    L:Block("Share")
    -- Two rows' height for one row of buttons taller than a row, so they
    -- clear the heading's line above and the next block below.
    local share = L:Row()
    L:Row()
    local copy = NewRedBar(share, "Export", 90, 30, true)
    BigText(copy)
    copy:SetPoint("TOPLEFT", share, "TOPLEFT", LABEL_X - 2, -8)
    copy:SetScript("OnClick", function() StaticPopup_Show("APPELSWINGSFOREVER_EXPORT") end)
    local paste = NewRedBar(share, "Import", 90, 30, true)
    BigText(paste)
    paste:SetPoint("LEFT", copy, "RIGHT", 6, 0)
    paste:SetScript("OnClick", function() StaticPopup_Show("APPELSWINGSFOREVER_IMPORT") end)

    local listBlock = L:Block("Saved profiles")
    local rows = {}
    local Refresh
    -- The first profile shown, for scrolling a list longer than the rows.
    local offset = 0
    for i = 1, PROFILE_ROWS do
        local r = L:Row()
        -- Each saved profile: its name and who saved it on the left, its
        -- buttons on the right.
        r.box = CreateFrame("Frame", nil, r)
        r.box:SetPoint("TOPLEFT", 4, -1)
        r.box:SetPoint("BOTTOMRIGHT", -4, 1)
        r.name = r.box:CreateFontString(nil, "OVERLAY", INK_FONT)
        r.name:SetPoint("LEFT", r.box, "LEFT", LABEL_X - 2, 0)
        r.who = r.box:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        r.who:SetPoint("LEFT", r.name, "RIGHT", 8, 0)
        r.who:SetJustifyH("LEFT")
        r.who:SetWordWrap(false)
        r.name:SetJustifyH("LEFT")
        r.name:SetWordWrap(false)

        r.del = NewRedBar(r, "Delete", 70, 22, true)
        r.del:SetPoint("RIGHT", r, "RIGHT", -8, 0)
        r.del:SetFrameLevel(r.box:GetFrameLevel() + 1)
        r.load = NewRedBar(r, "Load", 70, 22, true)
        r.load:SetFrameLevel(r.box:GetFrameLevel() + 1)
        r.load:SetPoint("RIGHT", r.del, "LEFT", -4, 0)
        -- This profile as a string, under its own name.
        r.export = NewRedBar(r, "Export", 70, 22, true)
        r.export:SetFrameLevel(r.box:GetFrameLevel() + 1)
        r.export:SetPoint("RIGHT", r.load, "LEFT", -4, 0)
        -- The "saved by" text ends before the buttons, cut short if needed.
        r.who:SetPoint("RIGHT", r.export, "LEFT", -6, 0)
        r.export:SetScript("OnClick", function()
            local info = config.ProfileInfo(r.profile)
            if not (info and type(info.settings) == "table") then return end
            StaticPopup_Show("APPELSWINGSFOREVER_EXPORT", nil, nil,
                { string = config.ExportString(info.settings, r.profile, info.saved_by) })
        end)

        r.load:SetScript("OnClick", function()
            if config.LoadProfile(r.profile) then
                print("|cFF33D94DAppelSwingsForever|r: loaded profile '" .. r.profile .. "'.")
            end
        end)
        -- Delete asks twice: the first click only arms it.
        r.del:SetScript("OnClick", function()
            if r.armed then
                config.DeleteProfile(r.profile)
                Refresh()
            else
                r.armed = true
                r.del:SetText("Sure?")
                if C_Timer and C_Timer.After then
                    C_Timer.After(3, function()
                        if r.armed then
                            r.armed = false
                            r.del:SetText("Delete")
                        end
                    end)
                end
            end
        end)
        rows[i] = r
    end
    -- Save first, then the list, at a width that fits a name and both buttons.
    L:Arrange(true, 420)

    -- "8-14 of 20 (scroll)" on the heading's line, once the list scrolls.
    local more = listBlock.inset:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    more:SetPoint("TOPRIGHT", listBlock.inset, "TOPRIGHT", -10, -6)

    Refresh = function()
        local names = config.ProfileNames()
        offset = math.max(0, math.min(offset, #names - PROFILE_ROWS))
        more:SetShown(#names > PROFILE_ROWS)
        more:SetText(string.format("%d-%d of %d (scroll)", offset + 1,
            math.min(#names, offset + PROFILE_ROWS), #names))
        for i = 1, PROFILE_ROWS do
            local r, name = rows[i], names[i + offset]
            r.armed = false
            r.del:SetText("Delete")
            local show = name ~= nil
            r.box:SetShown(show)
            r.name:SetShown(show)
            r.who:SetShown(show)
            r.load:SetShown(show)
            r.export:SetShown(show)
            r.del:SetShown(show)
            if show then
                local info = config.ProfileInfo(name)
                r.profile = name
                r.name:SetWidth(0)
                r.name:SetText(name)
                r.name:SetWidth(math.min(r.name:GetStringWidth() + 1, PROFILE_NAME_W))
                r.who:SetText("saved by " .. tostring(info and info.saved_by or "?"))
            end
        end
    end

    local function DoSave()
        local name = eb:GetText()
        -- A settings string pasted here is an import, not a name: it goes
        -- through the same check and confirm as the Import button.
        if name:match("^%s*ASF%d:") then
            eb:SetText("")
            eb:ClearFocus()
            local parsed, err = config.ParseShare(name)
            if not parsed then
                print("|cFF33D94DAppelSwingsForever|r: " .. (err or "that settings string could not be read."))
            else
                StaticPopup_Show("APPELSWINGSFOREVER_CONFIRM_IMPORT", nil, nil, { string = name })
            end
            return
        end
        name = name:sub(1, 32)
        if config.SaveProfile(name) then
            print("|cFF33D94DAppelSwingsForever|r: saved profile '" .. name:match("^%s*(.-)%s*$") .. "'.")
            eb:SetText("")
            eb:ClearFocus()
            Refresh()
        end
    end
    save:SetScript("OnClick", DoSave)
    eb:SetScript("OnEnterPressed", DoSave)

    page:SetScript("OnShow", Refresh)
    page:EnableMouseWheel(true)
    page:SetScript("OnMouseWheel", function(_, delta)
        offset = offset - delta
        Refresh()
    end)
    -- An import adds a profile; the list shows it straight away.
    config.RefreshProfiles = Refresh
    Refresh()
end


shared.BuildSwingPage, shared.BuildCastbarPage, shared.BuildBandsPage, shared.BuildFontsPage = BuildSwingPage, BuildCastbarPage, BuildBandsPage, BuildFontsPage
shared.BuildProfilesPage = BuildProfilesPage
