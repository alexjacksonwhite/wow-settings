local _, addon_data = ...
local config = addon_data.config
local SafeAtlas = addon_data.swing.SafeAtlas
local shared = config.shared
local AttachTip, BRONZE_RIM, BoxFrame, DROPDOWN_W = shared.AttachTip, shared.BRONZE_RIM, shared.BoxFrame, shared.DROPDOWN_W
local GOLD_TEXT, HasAtlas, HasTemplate, LIST_BAR_ATLAS = shared.GOLD_TEXT, shared.HasAtlas, shared.HasTemplate, shared.LIST_BAR_ATLAS
local NewCheckbox, NewDropdown, NewNumberBox, NewSwatch = shared.NewCheckbox, shared.NewDropdown, shared.NewNumberBox, shared.NewSwatch
local Sound, widgets = shared.Sound, shared.widgets

-- How a page lays out its blocks of options in two columns.

--------------------------------------------------------------------------
-- Layout
--------------------------------------------------------------------------

-- A page is a set of blocks (rows of options) alternating between two columns,
-- with optional full-width blocks at the bottom. Controls start past the
-- column's longest label; columns and the window size to their content.
-- Wide enough for an icon and "Power & health".
local NAV_W = 141
-- Visible gap between the first column's content and the second column.
-- 36: the window a little wider, in proportion to its taller menu.
local COL_GUTTER = 28
local BLOCK_GAP = 12
local ROW_PITCH = 25
local INSET_PAD = 5
local LABEL_X = 10
-- Everything on a page starts at this one left edge (the title, the cards,
-- the tabs, the headings, the bottom row of buttons) and ends PAGE_END short
-- of the content's right edge (the cards, the dividers, Defaults).
local PAGE_LEFT, PAGE_END = LABEL_X - 2, LABEL_X - 2
local LABEL_GAP = 12
local ROW_RIGHT_PAD = 10
-- Margin between the content and the window's right edge: the same 6 px of
-- parchment past the page as on its left, so the page sits centred.
local PAGE_RIGHT_MARGIN = 12
-- Space above the title; everything on the page hangs off the title.
local PAGE_TOP_PAD = 14
-- The page title with its divider takes the top; the first options start
-- below it.
local CONTENT_TOP = -44 - PAGE_TOP_PAD
-- Text on the page is dark ink, as in the spellbook: no shadow, which only
-- blurs dark text on parchment.
local LABEL_COLOR = { 0.22, 0.13, 0.06 }
-- An ink copy of one of the game's fonts, made once. Returns its name:
-- CreateFontString takes a font's name, not the font itself.
-- size: its own size instead of the template's.
local function InkFont(template, size)
    -- A font this client does not have would take the whole panel down with
    -- it, so an unknown name falls back to one every client has.
    if not _G[template] then template = "GameFontHighlight" end
    local name = "AppelSwingsForeverInk" .. template .. (size or "")
    if not _G[name] then
        local f = CreateFont(name)
        f:SetFontObject(template)
        if size then
            local path, _, flags = f:GetFont()
            if path then pcall(f.SetFont, f, path, size, flags) end
        end
        f:SetTextColor(LABEL_COLOR[1], LABEL_COLOR[2], LABEL_COLOR[3])
        f:SetShadowColor(0, 0, 0, 0)
    end
    return name
end

-- One of the game's fonts on a font string, at a size of its own.
local function SizeFont(fs, template, size)
    fs:SetFontObject(template)
    local path, _, flags = fs:GetFont()
    if path then pcall(fs.SetFont, fs, path, size, flags) end
end

-- Space under a heading before its divider, so descenders clear the line.
local HEAD_GAP = 5
-- The options' text: the spellbook's own face, as the headings wear, at 15;
-- a block's heading a step above it.
local INK_FONT = InkFont("SystemFont_Med3", 15)
local HEAD_FONT = InkFont("SystemFont_Large", 18)

local function TextW(fs)
    return fs.GetUnboundedStringWidth and fs:GetUnboundedStringWidth() or fs:GetStringWidth()
end

-- Exactly one screen pixel, so every edge of a panel comes out equally thin.
local function Hairline(tex, horizontal)
    if PixelUtil and PixelUtil.SetHeight then
        if horizontal then pcall(PixelUtil.SetHeight, tex, 1) else pcall(PixelUtil.SetWidth, tex, 1) end
    elseif horizontal then
        tex:SetHeight(1)
    else
        tex:SetWidth(1)
    end
    if tex.SetSnapToPixelGrid then
        tex:SetSnapToPixelGrid(false)
        tex:SetTexelSnappingBias(0)
    end
end

-- The menu's recess: a faint dark wash inside the ornate line, so the page
-- behind shows through.
local IMPRINT_WASH = { 0, 0, 0, 0.24 }

-- The character panel's ornate stats border (a nine-slice, any size).
local INSIDE_FRAME = "common-insideframe"
-- The imprints are small, so their line is drawn at this scale: the same
-- corners, smaller, so they fit the shorter blocks.
local INSIDE_SCALE = 0.6
-- A gold tint on the line, near the bronze-gold of the window's own border.
local INSIDE_TINT = { 1.0, 0.84, 0.5 }

-- Puts the ornate line around frame, at scale (1 for Blizzard's own size).
-- Falls back to the input box's rim where the art is missing.
local function InsideFrame(frame, scale)
    if not HasAtlas(INSIDE_FRAME) then
        BoxFrame(frame, "BORDER", 0, true)
        return
    end
    local holder = CreateFrame("Frame", nil, frame)
    holder:SetScale(scale or 1)
    holder:SetPoint("TOPLEFT", frame, "TOPLEFT")
    holder:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT")
    holder:SetFrameLevel(frame:GetFrameLevel())
    local line = holder:CreateTexture(nil, "BORDER")
    line:SetAllPoints()
    line:SetAtlas(INSIDE_FRAME)
    line:SetVertexColor(INSIDE_TINT[1], INSIDE_TINT[2], INSIDE_TINT[3])

    return holder
end

local function Imprint(inset)
    if inset.imprinted then return end
    inset.imprinted = true
    local bg = inset:CreateTexture(nil, "BACKGROUND", nil, -2)
    bg:SetPoint("TOPLEFT", 2, -2)
    bg:SetPoint("BOTTOMRIGHT", -2, 2)
    bg:SetColorTexture(IMPRINT_WASH[1], IMPRINT_WASH[2], IMPRINT_WASH[3], IMPRINT_WASH[4])
    InsideFrame(inset, INSIDE_SCALE)
end

-- A "short" block (the checkboxes, and Bar style with Texture under them)
-- ends this far past the dropdowns' right edge, so both are one width.
local SHORT_PAD = 7

local Layout = {}
Layout.__index = Layout

local function NewLayout(page)
    return setmetatable({ page = page, blocks = {} }, Layout)
end

local NewRedBar  -- below

-- Tabs in a row of their own over the blocks, under a page's cards (Ranged:
-- Bar, Features). Blocks made after this go on a tab (opts.tab, the first
-- unless given) and only the open tab's show; each tab's columns start again
-- from the top. A note and "bottom" blocks belong to the first tab.
-- link: { open = i, go = function(i) }: the same row of tabs, but each one
-- leads to another page (Melee's Main hand / Off hand); `open` is this
-- page's own. The blocks are then not split by tab.
local TABS_H, TAB_W, TAB_H = 50, 96, 31
function Layout:Tabs(names, link)
    local page = self.page
    if not link then
        page.asfTab = 1
        self.tabs = #names
    end
    -- The line the tabs stand on, as a heading has under it: it marks them
    -- as what everything below belongs to.
    local shelf = page:CreateTexture(nil, "ARTWORK")
    if SafeAtlas(shelf, "spellbook-divider", true) then self.tabShelf = shelf else shelf:Hide() end
    local btns = {}
    for i, name in ipairs(names) do
        local b = NewRedBar(page, name, TAB_W, TAB_H, true)
        -- Only the open tab is red, so tabs don't read as action buttons.
        b.plainIdle = true
        b:SetLit(false)
        b:SetScript("OnClick", function()
            if i == (link and link.open or page.asfTab) then return end
            Sound(true)
            if link then
                link.go(i)
            else
                page.asfTab = i
                config.RefreshPanel()
            end
        end)
        btns[i] = b
    end
    self.tabBtns = btns
    widgets[#widgets + 1] = { kind = "custom", refresh = function()
        for i, b in ipairs(btns) do b:SetLit(i == (link and link.open or page.asfTab)) end
        if self.note and not link then self.note:SetShown(page.asfTab == 1) end
    end }
end

-- Puts the next control on the row just made, right after that row's own
-- control (a colour beside the art it colours). fn adds it as it would add
-- a row of its own; its label is left out.
function Layout:Join(fn)
    local rows = self.cur.rows
    self.join = rows[#rows]
    fn()
    self.join = nil
end

-- Starts a new block. Rows added after this go into it.
-- title: a heading over the block, in the spellbook's style: a large ink
-- name with the spellbook's curly divider under it.
-- kind: "short" makes the block end just past the dropdowns' right edge
-- (its heading's divider stops there too); "bottom" runs it the full width
-- of the page under both columns.
-- opts (optional): col = 1 or 2 puts the block in that column instead of the
-- next one in turn; group + showIf make variants: blocks of one group share a
-- single slot (as tall as the tallest) and only the one whose showIf is true
-- shows (Ranged's style block).
local BLOCK_HEAD_H = 30
function Layout:Block(title, kind, opts)
    -- The block's holder draws nothing: the options sit straight on the page.
    local b = { inset = CreateFrame("Frame", nil, self.page), n = 0, rows = {}, extents = {},
        bottom = kind == "bottom", imprint = kind, title = title,
        col = opts and opts.col, group = opts and opts.group, showIf = opts and opts.showIf }
    if self.tabs then
        local page, own = self.page, b.showIf
        b.tab = opts and opts.tab or 1
        b.showIf = function() return page.asfTab == b.tab and (not own or own()) end
    end
    if b.showIf then
        widgets[#widgets + 1] = { kind = "custom", refresh = function() b.inset:SetShown(b.showIf() and true or false) end }
    end
    if title then
        local fs = b.inset:CreateFontString(nil, "OVERLAY", HEAD_FONT)
        -- Raised within BLOCK_HEAD_H, so the divider gap costs no height.
        fs:SetPoint("TOPLEFT", b.inset, "TOPLEFT", LABEL_X - 2, 0)
        fs:SetText(title)
        local div = b.inset:CreateTexture(nil, "ARTWORK")
        if SafeAtlas(div, "spellbook-divider", true) then
            div:SetPoint("TOPLEFT", fs, "BOTTOMLEFT", -6, -HEAD_GAP)
            div:SetPoint("RIGHT", b.inset, "RIGHT", -4, 0)
        else
            div:Hide()
        end
        b.extents[#b.extents + 1] = LABEL_X + (fs.GetUnboundedStringWidth and fs:GetUnboundedStringWidth() or fs:GetStringWidth())
    end
    self.blocks[#self.blocks + 1] = b
    self.cur = b
    return b
end

-- A row inside the current block. The row frame takes the mouse over its
-- label, so a tooltip shows there; controls sit above it and get their own.
local JOIN_GAP = 8
-- The parchment is a shade lighter behind a block's options, fading out on
-- every side with no edge, as the spellbook's page is lighter in its middle.
-- It spans the block's first to last line that holds an option (Check,
-- Labelled), not rows a page fills itself.
local SOFT_PANEL = "Interface\\AddOns\\AppelSwingsForever\\Images\\SoftPanel"
local function Band(row)
    local b = row.block
    if not b then return end
    if not b.soft then
        b.soft = b.inset:CreateTexture(nil, "BACKGROUND")
        b.soft:SetTexture(SOFT_PANEL)
        b.soft:SetVertexColor(1, 1, 1, 0.08)
        -- The faded rim keeps its width however big the block is.
        if b.soft.SetTextureSliceMargins then
            pcall(b.soft.SetTextureSliceMargins, b.soft, 24, 24, 24, 24)
        end
        b.soft:SetPoint("TOPLEFT", row, "TOPLEFT", -24, 20)
    end
    -- Out past the lines by most of the faded rim, so the first and last
    -- option sit on the full light, not in the fade.
    b.soft:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", 18, -22)
    b.softRow = row
end
-- For a row a page fills itself that still holds an option (a button).
function Layout:Light(row) Band(row) end
function Layout:Row(tipTitle, tipText)
    local b = self.cur
    local row = CreateFrame("Frame", nil, b.inset)
    -- Joined to the row before (Layout:Join): the same line, no new one.
    if self.join then
        row:SetAllPoints(self.join.row)
        return row
    end
    row:SetPoint("TOPLEFT", b.inset, "TOPLEFT", 0, -INSET_PAD - (b.title and BLOCK_HEAD_H or 0) - b.n * ROW_PITCH)
    row:SetPoint("RIGHT", b.inset, "RIGHT", 0, 0)
    row:SetHeight(ROW_PITCH)
    b.n = b.n + 1
    row.block = b
    -- Kept for its label and control: the row itself takes no mouse, so the
    -- empty space beside an option shows nothing (TipOver, Labelled).
    if tipTitle then row.tipTitle, row.tipText = tipTitle, tipText end
    return row
end

-- The tooltip over a label's own text, hugging it: what the mouse is on is
-- the option it explains. Returns the hover area (Check clicks through it).
local function TipOver(fs, title, text)
    local hit = CreateFrame("Frame", nil, fs:GetParent())
    hit:SetPoint("TOPLEFT", fs, "TOPLEFT", -2, 3)
    hit:SetPoint("BOTTOMRIGHT", fs, "BOTTOMRIGHT", 2, -3)
    hit:EnableMouse(true)
    AttachTip(hit, title, text)
    return hit
end

-- A label plus a control, aligned with the rest of its column later. The
-- row's tooltip shows over the control too (both boxes of a pair), not only
-- over its label. labelOnly: over the label alone (a dropdown: over its
-- button the tooltip covered the open list).
function Layout:Labelled(label, ctrl, row, labelOnly)
    local join = self.join
    if join then
        ctrl:ClearAllPoints()
        ctrl:SetPoint("LEFT", join.ctrl, "RIGHT", JOIN_GAP, 0)
        join.extra = (join.extra or 0) + JOIN_GAP + ctrl:GetWidth()
        return
    end
    Band(row)
    local fs = row:CreateFontString(nil, "OVERLAY", INK_FONT)
    fs:SetPoint("LEFT", row, "LEFT", LABEL_X, 0)
    fs:SetText(label)
    fs:SetTextColor(LABEL_COLOR[1], LABEL_COLOR[2], LABEL_COLOR[3])
    self.cur.rows[#self.cur.rows + 1] = { row = row, label = fs, ctrl = ctrl }
    local hit
    if row.tipTitle then
        hit = TipOver(fs, row.tipTitle, row.tipText)
        if labelOnly then
            return hit
        end
        if ctrl:IsMouseEnabled() then
            AttachTip(ctrl, row.tipTitle, row.tipText)
        else
            for _, child in ipairs({ ctrl:GetChildren() }) do
                if child:IsMouseEnabled() then AttachTip(child, row.tipTitle, row.tipText) end
            end
        end
    end
    return hit
end

function Layout:Check(label, get, set, tipText)
    local row = self:Row(tipText and label, tipText)
    Band(row)
    local cb = NewCheckbox(row)
    cb:SetPoint("LEFT", row, "LEFT", LABEL_X - 3, 0)
    local fs = row:CreateFontString(nil, "OVERLAY", INK_FONT)
    fs:SetPoint("LEFT", cb, "RIGHT", 4, 0)
    fs:SetText(label)
    fs:SetTextColor(LABEL_COLOR[1], LABEL_COLOR[2], LABEL_COLOR[3])
    local ext = self.cur.extents
    ext[#ext + 1] = LABEL_X - 3 + cb:GetWidth() + 4 + TextW(fs)
    cb:SetChecked(get() and true or false)
    cb:SetScript("OnClick", function(box)
        local on = box:GetChecked() and true or false
        Sound(on)
        set(on)
        config.ApplySettings()
    end)
    AttachTip(cb, tipText and label, tipText)
    -- The label's text is part of the box: its tooltip, and a click there
    -- (either button: the right-click choice too, Layout:RightClick) ticks it.
    local hit = TipOver(fs, tipText and label, tipText)
    -- As a click on the box: the box ticks first, then its handler runs
    -- (which undoes the tick for a right-click). Right-click only where the
    -- box takes one.
    hit:SetScript("OnMouseUp", function(_, button)
        if not hit:IsMouseOver() then return end
        if button == "RightButton" and not cb.asfRightClick then return end
        cb:SetChecked(not cb:GetChecked())
        local click = cb:GetScript("OnClick")
        if click then click(cb, button) end
    end)
    widgets[#widgets + 1] = { kind = "check", frame = cb, get = get }
    cb.label = fs
    return cb
end

-- A check box in the column's control spot, right of its label, as a number
-- box or dropdown sits (Labelled): for a box among those.
-- Its label ticks it too, as Check's does.
function Layout:CheckRight(label, get, set, tipText)
    local row = self:Row(label, tipText)
    local cb = NewCheckbox(row)
    local hit = self:Labelled(label, cb, row)
    cb:SetChecked(get() and true or false)
    cb:SetScript("OnClick", function(box)
        local on = box:GetChecked() and true or false
        Sound(on)
        set(on)
        config.ApplySettings()
    end)
    hit:SetScript("OnMouseUp", function(_, button)
        if button ~= "LeftButton" or not hit:IsMouseOver() then return end
        cb:SetChecked(not cb:GetChecked())
        cb:GetScript("OnClick")(cb, button)
    end)
    widgets[#widgets + 1] = { kind = "check", frame = cb, get = get }
    return cb
end

-- Right-click on a check box flips a second, related setting; the tick
-- itself stays as it was. labelFn gives the box's label, which names the
-- second setting's state and is re-read after each flip and panel refresh.
-- widest: the longest label it can show, so the box is sized for it.
-- A check box with a second, related choice of two: a small dropdown right
-- after its label. The labels come as "Name (state)": the name stays on the
-- box, the states are the dropdown's entries. first, second: the label in
-- each state; flip switches between them.
function Layout:RightClick(cb, flip, labelFn, first, second)
    local function Parts(s)
        local base, state = s:match("^(.-)%s*%((.-)%)$")
        return base or s, state or ""
    end
    local function State()
        local _, state = Parts(labelFn())
        return state
    end
    local fs = cb.label
    fs:SetText((Parts(labelFn())))
    local _, a = Parts(first)
    local _, b = Parts(second)
    local list = { { name = a }, { name = b } }
    local dd = NewDropdown(cb:GetParent(), function() return list end, State,
        function(sel) if sel.name ~= State() then flip() end end,
        nil, 32 + 7 * math.max(#a, #b))
    dd:SetPoint("LEFT", fs, "RIGHT", 8, 0)
    -- A colour beside the box goes after it (Layout:SideSwatch).
    cb.stateBtn = dd
    local ext = self.cur.extents
    ext[#ext + 1] = LABEL_X - 3 + cb:GetWidth() + 4 + TextW(fs) + 8 + dd:GetWidth()
    return cb
end

-- The right-click hint, on its own line in the addon's green so it stands
-- out from the gold tooltip text.
local RIGHT_CLICK_DECIMALS =
    "\n\n|cFF33D94DThe menu beside it: one decimal (0.3) or two (0.35).|r"

-- "Show timer (0.0)" or "(0.00)": the right-click decimals, on the label.
local function TimerLabel(s)
    return "Show timer " .. (s.timer_2dp and "(0.00)" or "(0.0)")
end

function Layout:Number(label, minv, maxv, get, set, tipTitle, tipText, fine)
    local row = self:Row(tipTitle, tipText)
    self:Labelled(label, NewNumberBox(row, minv, maxv, get, set, fine), row)
end

-- tint (optional): the colour a texture sample wears in the closed box.
function Layout:Choice(label, listFn, getName, set, preview, tipText, tint)
    local row = self:Row(tipText and label, tipText)
    local ctrl = NewDropdown(row, listFn, getName, set, preview, nil, tint)
    self:Labelled(label, ctrl, row, true)
end

-- A colour as a labelled row, lined up with the numbers above it. Left out
-- for a colour the section does not own.
function Layout:Swatch(label, get, set, reset)
    if type(get()) ~= "table" then return end
    local row = self:Row()
    self:Labelled(label, NewSwatch(row, get, set, reset), row)
end

-- A wrapped note in red ink (a caveat), centred in the free space under
-- the left column: below its last block, above the Copy/Paste buttons, left
-- of the right column. Placed with the columns (FinishLayouts).
local NOTE_COLOR = { 0.55, 0.08, 0.05 }
local NOTE_BOTTOM = 44  -- the Copy/Paste buttons' top, from the page's bottom
function Layout:Note(text)
    local fs = self.page:CreateFontString(nil, "OVERLAY", InkFont("GameFontHighlight"))
    fs:SetJustifyH("LEFT")
    fs:SetJustifyV("TOP")
    fs:SetWordWrap(true)
    fs:SetText(text)
    fs:SetTextColor(NOTE_COLOR[1], NOTE_COLOR[2], NOTE_COLOR[3])
    self.note = fs
    return fs
end

-- Anything else that needs this much width from the block's left edge.
function Layout:Extent(w)
    local ext = self.cur.extents
    ext[#ext + 1] = w
end

-- Two number boxes on one row, as one control (Size: width x height;
-- Position: X, Y). make(holder, i) makes box i on holder. Every pair puts its
-- boxes in the same spots, so they line up row to row. sep: the mark in the
-- gap between them; names: a small name for each instead, the first just
-- left of the first box (in the space before the column), the second in
-- the gap.
local PAIR_GAP = 16
function Layout:Pair(label, tipText, make, sep, names)
    local row = self:Row(label, tipText)
    local holder = CreateFrame("Frame", nil, row)
    local a, b = make(holder, 1), make(holder, 2)
    for _, eb in ipairs({ a, b }) do
        eb.range:SetText("")
        eb.range:Hide()
    end
    -- The boxes' frame art reaches 3px left of them (NewNumberBox's xOffset).
    a:SetPoint("LEFT", holder, "LEFT", 3, 0)
    b:SetPoint("LEFT", a, "RIGHT", PAIR_GAP, 0)
    local function Mark(text, font)
        local s = holder:CreateFontString(nil, "OVERLAY", font)
        s:SetText(text)
        return s
    end
    -- A block of number pairs keeps its boxes near its own labels, not at
    -- the column's shared start (PlaceColumn).
    self.cur.tight = true
    if names then
        local small = InkFont("GameFontHighlightSmall", 12)
        local first = Mark(names[1], small)
        first:SetPoint("RIGHT", a, "LEFT", -6, 0)
        -- Room for that name between the label and the box.
        self.cur.markRoom = math.max(self.cur.markRoom or 0, math.ceil(TextW(first)) + 6)
        Mark(names[2], small):SetPoint("CENTER", a, "RIGHT", PAIR_GAP / 2, 0)
    else
        Mark(sep, INK_FONT):SetPoint("CENTER", a, "RIGHT", PAIR_GAP / 2, 0)
    end
    holder:SetSize(3 + a:GetWidth() + PAIR_GAP + b:GetWidth(), 20)
    self:Labelled(label, holder, row)
end

-- A short line of ink in a row of its own (a remark under a block's options).
function Layout:Text(text)
    local row = self:Row()
    local fs = row:CreateFontString(nil, "OVERLAY", InkFont("GameFontHighlightSmall", 12))
    fs:SetPoint("LEFT", row, "LEFT", LABEL_X, 0)
    fs:SetText(text)
    return fs
end

-- A colour swatch right after a checkbox's label: the colour of the thing the
-- box turns on (the Auto Shot line's), on the same row.
function Layout:SideSwatch(cb, get, set, reset)
    local sw = NewSwatch(cb:GetParent(), get, set, reset)
    local after = cb.stateBtn
    sw:SetPoint("LEFT", after or cb.label, "RIGHT", 8, 0)
    local ext = self.cur.extents
    ext[#ext + 1] = LABEL_X - 3 + cb:GetWidth() + 4 + TextW(cb.label)
        + (after and 8 + after:GetWidth() or 0) + 8 + sw:GetWidth()
    return sw
end

-- A row of cards across the top of the page, one per way the bar can look
-- (Ranged: Default, Bouk's style, Two bands). Each card: a radio, its name
-- and a little drawing of the bar. specs: { name, tip, isOn(), pick(),
-- segs = { { from, to, r, g, b } ...} } in shares of the bar's width (a
-- zero-width seg is a 2px line). The columns start under them.
local CARD_H, CARD_GAP = 48, 10
-- The game's own status bar art, for the drawings' fills.
local CARD_BAR_TEX = "Interface\\TargetingFrame\\UI-StatusBar"
local CARD_HEAD_H = 22
function Layout:Cards(specs)
    local holder = CreateFrame("Frame", nil, self.page)
    holder:SetPoint("TOPLEFT", self.page, "TOPLEFT", PAGE_LEFT, CONTENT_TOP)
    holder:SetSize(1, CARD_HEAD_H + CARD_H)
    self.cards, self.top = holder, -(CARD_HEAD_H + CARD_H + 12)
    local head = holder:CreateFontString(nil, "OVERLAY", HEAD_FONT)
    head:SetPoint("TOPLEFT", 0, 0)
    head:SetText("Choose a style")
    local cards = {}
    local function Paint()
        for _, c in ipairs(cards) do
            local on = c.spec.isOn() and true or false
            c.glow:SetShown(on)
            SizeFont(c.name, on and "GameFontHighlight" or "GameFontNormal", 14)
        end
    end
    for i, spec in ipairs(specs) do
        local c = CreateFrame("Button", nil, holder)
        c.spec = spec
        -- Dressed as the menu entries: the character panel's category bar,
        -- gold text, a gold glow and white text on the chosen one.
        c.box = c:CreateTexture(nil, "BACKGROUND")
        c.box:SetAllPoints()
        local barred = SafeAtlas(c.box, LIST_BAR_ATLAS)
        if barred then
            -- A touch lighter than the menu's bars: a faint added copy, as the
            -- window's own background is lifted.
            local lift = c:CreateTexture(nil, "BACKGROUND", nil, 1)
            lift:SetAllPoints()
            lift:SetAtlas(LIST_BAR_ATLAS)
            lift:SetBlendMode("ADD")
            lift:SetAlpha(0.3)
        else
            c.box:SetColorTexture(0.14, 0.11, 0.08, 1)
        end
        c.glow = c:CreateTexture(nil, "ARTWORK")
        c.glow:SetAllPoints()
        local hl = c:CreateTexture(nil, "HIGHLIGHT")
        hl:SetAllPoints()
        if barred then
            c.glow:SetAtlas(LIST_BAR_ATLAS)
            c.glow:SetBlendMode("ADD")
            c.glow:SetVertexColor(1, 0.75, 0.2)
            c.glow:SetAlpha(0.9)
            hl:SetAtlas(LIST_BAR_ATLAS)
            hl:SetBlendMode("ADD")
            hl:SetAlpha(0.3)
        else
            c.glow:SetColorTexture(1, 0.82, 0, 0.35)
            hl:SetColorTexture(1, 1, 1, 0.1)
        end
        c.name = c:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        c.name:SetPoint("TOPLEFT", 12, -8)
        c.name:SetText(spec.name)
        -- The drawing, as a real bar: a black edge round a dark track, the
        -- fills in the game's status bar art, lines with a dark outline.
        local edge = CreateFrame("Frame", nil, c)
        edge:SetPoint("BOTTOMLEFT", 10, 9)
        edge:SetPoint("BOTTOMRIGHT", -10, 9)
        edge:SetHeight(14)
        local black = edge:CreateTexture(nil, "ARTWORK", nil, 0)
        black:SetAllPoints()
        black:SetColorTexture(0, 0, 0, 1)
        local track = CreateFrame("Frame", nil, edge)
        track:SetPoint("TOPLEFT", 1, -1)
        track:SetPoint("BOTTOMRIGHT", -1, 1)
        local bg = track:CreateTexture(nil, "ARTWORK", nil, 1)
        bg:SetAllPoints()
        bg:SetColorTexture(0.10, 0.08, 0.06, 1)
        local parts = {}
        for _, s in ipairs(spec.segs) do
            local line = s[2] == s[1]
            local t = track:CreateTexture(nil, "ARTWORK", nil, line and 4 or 2)
            if line then
                t:SetColorTexture(s[3], s[4], s[5], 1)
                -- The outline: a dark strip a pixel wider each side, under it.
                t.under = track:CreateTexture(nil, "ARTWORK", nil, 3)
                t.under:SetColorTexture(0, 0, 0, 0.85)
            else
                t:SetTexture(CARD_BAR_TEX)
                t:SetVertexColor(s[3], s[4], s[5], 1)
            end
            parts[#parts + 1] = { t = t, s = s }
        end
        track:SetScript("OnSizeChanged", function(self, w)
            for _, p in ipairs(parts) do
                local from, to = p.s[1], p.s[2]
                local t = p.t
                t:ClearAllPoints()
                t:SetPoint("TOP")
                t:SetPoint("BOTTOM")
                if from == to then
                    local x = math.floor(w * from + 0.5)
                    t:SetPoint("LEFT", self, "LEFT", x - 1, 0)
                    t:SetWidth(2)
                    t.under:ClearAllPoints()
                    t.under:SetPoint("TOP")
                    t.under:SetPoint("BOTTOM")
                    t.under:SetPoint("LEFT", self, "LEFT", x - 2, 0)
                    t.under:SetWidth(4)
                else
                    t:SetPoint("LEFT", self, "LEFT", math.floor(w * from + 0.5), 0)
                    t:SetWidth(math.max(1, math.floor(w * (to - from) + 0.5)))
                end
            end
        end)
        c:SetScript("OnClick", function()
            if spec.isOn() then return end
            Sound(true)
            spec.pick()
            config.ApplySettings()
            config.RefreshPanel()
        end)
        AttachTip(c, spec.name, spec.tip)
        cards[i] = c
    end
    -- Even widths across whatever the page gives the holder.
    holder:SetScript("OnSizeChanged", function(self, w)
        local n = #cards
        local each = (w - CARD_GAP * (n - 1)) / n
        for i, c in ipairs(cards) do
            c:ClearAllPoints()
            c:SetPoint("TOPLEFT", self, "TOPLEFT", (i - 1) * (each + CARD_GAP), -CARD_HEAD_H)
            c:SetSize(each, CARD_H)
        end
    end)
    Paint()
    widgets[#widgets + 1] = { kind = "custom", refresh = Paint }
end

local function BlockHeight(b)
    return INSET_PAD * 2 + (b.title and BLOCK_HEAD_H or 0) + math.max(b.n, 1) * ROW_PITCH
end

-- How far a tight block's heading line runs past its widest option.
local TIGHT_LINE_PAD = 16

-- How wide blocks must be with their controls starting at cx.
local function Need(blocks, cx, minW)
    local need = minW or 0
    for _, b in ipairs(blocks) do
        for _, r in ipairs(b.rows) do
            local off = r.ctrl.xOffset or 0
            local cw = r.ctrl:GetWidth()
            if r.ctrl.range then cw = cw + 7 + TextW(r.ctrl.range) end
            cw = cw + (r.extra or 0)
            need = math.max(need, cx + off + cw + ROW_RIGHT_PAD)
        end
        for _, e in ipairs(b.extents) do need = math.max(need, e + ROW_RIGHT_PAD) end
    end
    return math.ceil(need)
end

-- How far in a column's controls start, and how wide the column must be, for
-- the given blocks: controls start just past the longest label.
local function ColumnMetrics(blocks, minW)
    local widest = 0
    for _, b in ipairs(blocks) do
        for _, r in ipairs(b.rows) do widest = math.max(widest, TextW(r.label)) end
    end
    local cx = LABEL_X + math.ceil(widest) + LABEL_GAP
    return cx, Need(blocks, cx, minW)
end

-- Stacks a column's blocks from the top at x, controls at cx. Each block is
-- as wide as these blocks' own content (w at most), or exactly w with
-- fixed. The light behind a block's options ends with its own options
-- either way.
-- top: how much lower than CONTENT_TOP the column starts (a page's cards).
-- Variants of one group share one slot. Returns the column's bottom and
-- that width.
local function PlaceColumn(page, blocks, x, cx, w, top, fixed)
    local y = CONTENT_TOP + (top or 0)
    local gName, gY, gH
    if not fixed then w = math.min(w, Need(blocks, cx)) end
    local columnCx = cx
    for _, b in ipairs(blocks) do
        local at = y
        if b.group and b.group == gName then
            at = gY
        end
        -- A tight block (Size and place) starts its boxes past its own
        -- longest label and ends its line with its own options.
        cx = columnCx
        if b.tight then
            local widest = 0
            for _, r in ipairs(b.rows) do widest = math.max(widest, TextW(r.label)) end
            cx = math.min(columnCx, LABEL_X + math.ceil(widest) + LABEL_GAP + (b.markRoom or 0))
        end
        for _, r in ipairs(b.rows) do
            r.ctrl:ClearAllPoints()
            r.ctrl:SetPoint("LEFT", r.row, "LEFT", cx + (r.ctrl.xOffset or 0), 0)
        end
        local h = BlockHeight(b)
        local bw = b.tight and math.min(w, Need({ b }, cx) + TIGHT_LINE_PAD) or w
        if b.imprint == "short" then
            -- Just past the dropdowns' right edge, never cutting a label.
            local ext = 0
            for _, e in ipairs(b.extents) do ext = math.max(ext, e + ROW_RIGHT_PAD) end
            bw = math.min(w, math.max(cx + DROPDOWN_W + SHORT_PAD, math.ceil(ext)))
        end
        b.inset:ClearAllPoints()
        b.inset:SetPoint("TOPLEFT", page, "TOPLEFT", x, at)
        b.inset:SetSize(bw, h)
        if b.soft then
            -- Past its widest option by half the faded rim, so that option
            -- is on the full light too, but never past the block's own
            -- column: on the widest one it reached the window's edge.
            b.soft:SetPoint("BOTTOMRIGHT", b.softRow, "BOTTOMLEFT", math.min(Need({ b }, cx) + 20, bw), -22)
        end
        if b.showIf then b.inset:SetShown(b.showIf() and true or false) end
        if b.group then
            if b.group ~= gName then gName, gY, gH = b.group, at, 0 end
            gH = math.max(gH, h)
            y = gY - gH - BLOCK_GAP
        else
            gName = nil
            y = y - h - BLOCK_GAP
        end
    end
    return y + BLOCK_GAP, w
end

-- Two-column pages are placed together once all are built, so every page
-- shares one grid.
local pendingLayouts = {}
-- One-column pages of the window (Fonts, Profiles), centred with the rest
-- once the pages' shared width is known.
local soloLayouts = {}

-- oneColumn keeps every block in a single column in the order built, placed
-- straight away (the Profiles page, a pop-out).
function Layout:Arrange(oneColumn, minW)
    local page = self.page
    if oneColumn then
        local cx, w = ColumnMetrics(self.blocks, minW)
        -- At exactly that width: minW is room a page's own rows count on.
        local bottom = PlaceColumn(page, self.blocks, 0, cx, w, nil, true)
        page.needW, page.needH = w, math.ceil(-bottom)
        if page.asfIsPage then
            self.solo = { cx = cx, w = w }
            soloLayouts[#soloLayouts + 1] = self
        end
        return
    end
    -- Blocks alternate between the columns in the order built: first left,
    -- second right, third left again.
    local cols, bottoms = { {}, {} }, {}
    local n = 0
    for _, b in ipairs(self.blocks) do
        if b.bottom then
            bottoms[#bottoms + 1] = b
        elseif b.col then
            cols[b.col][#cols[b.col] + 1] = b
        else
            n = n + 1
            local c = (n % 2 == 1) and 1 or 2
            cols[c][#cols[c] + 1] = b
        end
    end
    self.cols, self.bottoms = cols, bottoms
    pendingLayouts[#pendingLayouts + 1] = self
end

local function FinishLayouts()
    local all = { {}, {} }
    for _, L in ipairs(pendingLayouts) do
        for c = 1, 2 do
            for _, b in ipairs(L.cols[c]) do all[c][#all[c] + 1] = b end
        end
    end
    -- Where a column's controls start is measured across every page at
    -- once, so they line up between pages.
    local cx1 = ColumnMetrics(all[1])
    local cx2 = ColumnMetrics(all[2])
    -- A tab's blocks, or all of them on a page without tabs.
    local function Only(blocks, tab)
        if not tab then return blocks end
        local out = {}
        for _, b in ipairs(blocks) do
            if b.tab == tab then out[#out + 1] = b end
        end
        return out
    end
    -- One grid for every page and tab: the left column as wide as the
    -- widest left column anywhere, the right one likewise, the pair centred
    -- in the page. So each page's columns start and end in the same places,
    -- and the margins left and right are equal.
    local gap = COL_GUTTER
    local colW1, colW2 = 0, 0
    for _, L in ipairs(pendingLayouts) do
        for t = 1, L.tabs or 1 do
            local tab = L.tabs and t or nil
            local c1, c2 = Only(L.cols[1], tab), Only(L.cols[2], tab)
            colW1 = math.max(colW1, Need(c1, cx1))
            if #c2 > 0 then colW2 = math.max(colW2, Need(c2, cx2)) end
        end
    end
    local span = colW1 + (colW2 > 0 and gap + colW2 or 0)
    local pageW = span + 2 * PAGE_LEFT
    for _, S in ipairs(soloLayouts) do pageW = math.max(pageW, S.solo.w + 2 * PAGE_LEFT) end
    -- A block's options start a little in from its left and end
    -- ROW_RIGHT_PAD short of its right: evened out here.
    local x0 = math.floor((pageW - span) / 2 + (ROW_RIGHT_PAD - LABEL_X + 3) / 2)
    -- The headings' own left edge: the title, the cards and the bottom row
    -- start there too, and end as far in from the right.
    local edge = x0 + LABEL_X - 2
    local function Ends(page)
        if page.asfTitle then
            page.asfTitle:ClearAllPoints()
            page.asfTitle:SetPoint("TOPLEFT", page, "TOPLEFT", edge, 2 - PAGE_TOP_PAD)
        end
        if page.asfTitleDiv then
            page.asfTitleDiv:ClearAllPoints()
            page.asfTitleDiv:SetPoint("TOPLEFT", page.asfTitle, "BOTTOMLEFT", -6, -HEAD_GAP)
            page.asfTitleDiv:SetPoint("RIGHT", page, "LEFT", pageW - edge, 0)
        end
        if page.asfReset then
            page.asfReset:ClearAllPoints()
            page.asfReset:SetPoint("BOTTOMRIGHT", page, "BOTTOMLEFT", pageW - edge, 10)
        end
        if page.asfCopy then
            page.asfCopy:ClearAllPoints()
            page.asfCopy:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", edge, 10)
        end
    end
    -- A one-column page starts where the others' left column does and runs
    -- the same span (wider, if its own rows need it).
    for _, S in ipairs(soloLayouts) do
        local s = S.solo
        PlaceColumn(S.page, S.blocks, x0, s.cx, math.max(s.w, span), nil, true)
        S.page.needW = pageW
        Ends(S.page)
    end
    for _, L in ipairs(pendingLayouts) do
        local page = L.page
        local top = L.top or 0
        -- The tab row sits under the cards, over the left column, on a
        -- line of its own that runs the span; the blocks under it.
        if L.tabBtns then
            for i, b in ipairs(L.tabBtns) do
                b:ClearAllPoints()
                b:SetPoint("TOPLEFT", page, "TOPLEFT", x0 + LABEL_X - 3 + (i - 1) * (TAB_W + 6), CONTENT_TOP + top + 2)
            end
            if L.tabShelf then
                L.tabShelf:ClearAllPoints()
                L.tabShelf:SetPoint("TOPLEFT", page, "TOPLEFT", x0 + 2, CONTENT_TOP + top - TAB_H - 1)
                L.tabShelf:SetPoint("RIGHT", page, "LEFT", x0 + span - 4, 0)
            end
            top = top - TABS_H
        end
        local lowest = 0
        local tabBottom = {}
        local noteUnder, noteX
        for t = 1, L.tabs or 1 do
            local tab = L.tabs and t or nil
            local c1, c2 = Only(L.cols[1], tab), Only(L.cols[2], tab)
            local bottom = PlaceColumn(page, c1, x0, cx1, colW1, top, true)
            if t == 1 then noteUnder, noteX = c1[#c1], x0 end
            if #c2 > 0 then
                bottom = math.min(bottom, (PlaceColumn(page, c2, x0 + colW1 + gap, cx2, colW2, top, true)))
            end
            tabBottom[t] = bottom
        end
        -- The cards span the page, from the headings' edge.
        if L.cards then
            L.cards:ClearAllPoints()
            L.cards:SetPoint("TOPLEFT", page, "TOPLEFT", edge, CONTENT_TOP)
            L.cards:SetWidth(pageW - 2 * edge)
        end
        Ends(page)
        if L.note and noteUnder then
            -- Under the options, as wide as the two columns.
            L.note:ClearAllPoints()
            L.note:SetPoint("TOPLEFT", noteUnder.inset, "BOTTOMLEFT", LABEL_X, -8)
            L.note:SetPoint("BOTTOMRIGHT", page, "BOTTOMLEFT", pageW - noteX - LABEL_X, NOTE_BOTTOM)
        end
        -- Full-width blocks go under both columns of their tab, from the
        -- left column's start to the right column's end.
        for t = 1, L.tabs or 1 do
            local bottom = tabBottom[t]
            for _, b in ipairs(Only(L.bottoms, L.tabs and t or nil)) do
                local h = BlockHeight(b)
                b.inset:ClearAllPoints()
                b.inset:SetPoint("TOPLEFT", page, "TOPLEFT", x0, bottom - BLOCK_GAP)
                b.inset:SetSize(span, h)
                if b.showIf then b.inset:SetShown(b.showIf() and true or false) end
                bottom = bottom - BLOCK_GAP - h
            end
            lowest = math.min(lowest, bottom)
        end
        page.needW, page.needH = pageW, math.ceil(-lowest)
    end
    wipe(pendingLayouts)
    wipe(soloLayouts)
end

-- A red bar button (Skills tab art). SetLit(true) shows the lighter red (the
-- Style in use). Falls back to the classic red button.
local RED_DARK, RED_LIT = 0.42, 0.85
-- How much of the red art's own rim to cut, in its pixels.
local RED_RIM = 2
-- The Style dropdown's height in the menu.
local STYLE_PICK_H = 25

-- goldIdle: its text is gold while not lit and white while lit (the Style
-- bars); otherwise always white.

function NewRedBar(parent, text, w, h, goldIdle)
    local ok, bar = false, nil
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(w, h)
    if HasTemplate("ColoredProgressBarTemplate") then
        ok, bar = pcall(CreateFrame, "Frame", nil, b, "ColoredProgressBarTemplate")
    end
    if not (ok and bar and bar.Fill) then
        b:Hide()
        local fb = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
        fb:SetSize(w, h)
        fb:SetText(text)
        fb.SetLit = function(self, on)
            if on then self:LockHighlight() else self:UnlockHighlight() end
        end
        return fb
    end
    bar:SetAllPoints()
    bar:EnableMouse(false)
    -- The template's own fill is sized to nothing by its setup, so the red is
    -- drawn here instead, across the whole well.
    bar.Fill:Hide()
    -- The template's dark backing showed as a black line above and below
    -- the red; it is hidden and the red fills the whole bar.
    for _, r in ipairs({ bar:GetRegions() }) do
        if r ~= bar.Text and r.GetDrawLayer and r:GetDrawLayer() == "BACKGROUND" then r:Hide() end
    end
    -- The style cards' and menu entries' own frame round the red, a shade
    -- darker. Without that art, one thin bronze line.
    local edge = b:CreateTexture(nil, "BACKGROUND")
    edge:SetAllPoints()
    local i = 1
    if SafeAtlas(edge, LIST_BAR_ATLAS) then
        edge:SetVertexColor(0.6, 0.55, 0.5)
        -- Far enough in that the red leaves the frame's whole rim showing.
        i = 5
    else
        edge:SetColorTexture(BRONZE_RIM[1] * 0.75, BRONZE_RIM[2] * 0.75, BRONZE_RIM[3] * 0.75, 1)
    end
    -- Two overlapping bands inside it, so the red follows its rounded
    -- corners (same cut as the swatches).
    if bar.Mask then bar.Mask:Hide() end
    local wide = bar:CreateTexture(nil, "BORDER", nil, 2)
    local tall = bar:CreateTexture(nil, "BORDER", nil, 1)
    wide:SetPoint("TOPLEFT", bar, "TOPLEFT", i + 1, -i)
    wide:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", -i - 1, i)
    tall:SetPoint("TOPLEFT", bar, "TOPLEFT", i, -i - 1)
    tall:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", -i, i + 1)
    -- The red art has a light rim of its own. Two bands one pixel apart
    -- showed it twice once lit. The wide band, on top, keeps its top and
    -- bottom rim for depth; every other side of the rim is cut off.
    local RED = "common-stat-bar-red"
    local info = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(RED)
    local function PaintRed(t, keepRim)
        if not SafeAtlas(t, RED) then
            t:SetColorTexture(0.6, 0.1, 0.08, 1)
        elseif info and info.width and info.width > 0 and info.height and info.height > 0 then
            local dx = (info.rightTexCoord - info.leftTexCoord) * RED_RIM / info.width
            local dy = keepRim and 0 or (info.bottomTexCoord - info.topTexCoord) * RED_RIM / info.height
            t:SetTexCoord(info.leftTexCoord + dx, info.rightTexCoord - dx,
                info.topTexCoord + dy, info.bottomTexCoord - dy)
        end
    end
    PaintRed(wide, true)
    PaintRed(tall)
    -- A bevel over the red: light on the top half, shade on the bottom,
    -- so it reads as a raised button and not a flat strip.
    local bevel = {}
    if CreateColor then
        for k, spec in ipairs({ { "TOPLEFT", "RIGHT", 1, 1, 1, 0, 0.22 }, { "LEFT", "BOTTOMRIGHT", 0, 0, 0, 0.45, 0 } }) do
            local t = bar:CreateTexture(nil, "BORDER", nil, 3)
            t:SetPoint("TOPLEFT", wide, spec[1])
            t:SetPoint("BOTTOMRIGHT", wide, spec[2])
            t:SetColorTexture(1, 1, 1, 1)
            local c = spec[3]
            -- VERTICAL runs from the bottom colour to the top one.
            t:SetGradient("VERTICAL", CreateColor(c, c, c, spec[6]), CreateColor(c, c, c, spec[7]))
            bevel[k] = t
        end
    end
    b.edge, b.bands, b.bevel = edge, { wide, tall }, bevel
    b.fill = {
        SetVertexColor = function(_, r, g, bl, a)
            wide:SetVertexColor(r, g, bl, a)
            tall:SetVertexColor(r, g, bl, a)
        end,
    }
    -- Hover glow for a plain button, the menu entries' own.
    local glow = b:CreateTexture(nil, "ARTWORK")
    glow:SetAllPoints()
    if SafeAtlas(glow, LIST_BAR_ATLAS) then
        glow:SetBlendMode("ADD")
        glow:SetAlpha(0.3)
    else
        glow:SetColorTexture(1, 1, 1, 0.1)
    end
    glow:Hide()
    b.hoverGlow = glow

    -- The menu entries' text size on a full-height button, a step under
    -- it on the small ones inside a row of options.
    SizeFont(bar.Text, "GameFontNormal", h >= 26 and 14 or 13)
    bar.Text:SetText(text)
    b.bar = bar
    -- Hover brightens the fill itself, so the lit area keeps the diagonal-cut
    -- corners (a separate highlight square would not).
    b.lit = false
    local function Paint(self)
        -- plainIdle: no red until lit, just the menu entries' face (tabs).
        local plain = self.plainIdle and not self.lit
        for _, t in ipairs(self.bands) do t:SetShown(not plain) end
        for _, t in ipairs(self.bevel) do t:SetShown(not plain) end
        self.edge:SetVertexColor(1, 1, 1)
        -- A plain button's face is a shade lighter than the menu's, more on hover.
        self.hoverGlow:SetShown(plain)
        self.hoverGlow:SetAlpha(self.hover and 0.3 or 0.12)
        local v = self.lit and RED_LIT or RED_DARK
        if self.hover then v = math.min(1, v + 0.2) end
        -- litTint: a colour of its own while lit (Edit mode's green).
        local tint = self.lit and self.litTint
        for _, t in ipairs(self.bands) do t:SetDesaturated(tint and true or false) end
        if tint then
            self.fill:SetVertexColor(tint[1] * v, tint[2] * v, tint[3] * v, 1)
        else
            self.fill:SetVertexColor(v, v, v, 1)
        end
        self.bar.Text:SetAlpha((self.lit or self.hover) and 1 or 0.85)
        if goldIdle and not self.lit then
            -- The panel's gold, matching the dropdowns and boxes.
            self.bar.Text:SetTextColor(GOLD_TEXT[1], GOLD_TEXT[2], GOLD_TEXT[3])
        else
            self.bar.Text:SetTextColor(1, 1, 1)
        end
    end
    b:HookScript("OnEnter", function(self) self.hover = true; Paint(self) end)
    b:HookScript("OnLeave", function(self) self.hover = false; Paint(self) end)
    b.SetLit = function(self, on)
        self.lit = on and true or false
        Paint(self)
    end
    b.SetText = function(self, t) self.bar.Text:SetText(t) end
    b:SetLit(false)
    return b
end

-- A red bar's text at the menu entries' size, whatever the bar's height.
local function BigText(b)
    local t = b.bar and b.bar.Text
    if t then SizeFont(t, "GameFontNormal", 14) end
end

-- The Copy / Paste / Share buttons along a bar page's bottom.
local COPY_W, COPY_H = 84, 26

-- The page title as the spellbook titles its pages: a big name in ink with
-- the spellbook's curly divider under it.
local function PageHeader(page, title, resetKey)
    -- Huge1 rather than Huge2: a step down in size, which is what lets the
    -- title sit clear of its divider inside the same header height.
    local head = page:CreateFontString(nil, "OVERLAY", InkFont("SystemFont_Huge1"))
    head:SetPoint("TOPLEFT", PAGE_LEFT, 2 - PAGE_TOP_PAD)
    head:SetText(title)
    -- One of the window's pages (Layout:Arrange centres those).
    page.asfIsPage = true
    local div = page:CreateTexture(nil, "ARTWORK")
    if SafeAtlas(div, "spellbook-divider", true) then
        div:SetPoint("TOPLEFT", head, "BOTTOMLEFT", -6, -HEAD_GAP)
        div:SetPoint("RIGHT", page, "RIGHT", -4, 0)
        -- Shortened to the page's content once that is laid out.
        page.asfTitle, page.asfTitleDiv = head, div
    else
        div:Hide()
    end

    if resetKey then
        -- Gold text, as the Style bars wear it, so the two read as the same
        -- kind of button.
        -- Bottom right, in line with Copy / Paste / Share across from it.
        local reset = NewRedBar(page, "Reset to defaults", 148, 38, true)
        reset:SetPoint("BOTTOMRIGHT", -2, 10)
        page.asfReset = reset
        reset:SetScript("OnClick", function() config.ResetSection(resetKey) end)
        AttachTip(reset, "Defaults", "Puts this page's settings and the frame's position back to default. If that spot is taken by another bar, it snaps beside it."
            .. ((resetKey == "mh" or resetKey == "oh" or resetKey == "ranged")
                and " The style picked at the top of the page stays." or ""))

        -- A bar's page: Copy, Paste and Share for this bar, along the page's
        -- bottom left (BuildPanel leaves room for them). Right-click Paste
        -- for its choices.
        local schema = addon_data.schema
        if schema and schema.NAMES[resetKey] then
            local key = resetKey
            local function Em() return addon_data.editmode end
            local buttons = {
                { "Copy", "Copies this bar's look, to paste on another bar (any character).",
                    function() Em().Copy(key) end },
                { "Paste", "Puts the copied look on this bar."
                    .. "\n\n|cFF33D94DRight-click: choose what to paste, or paste a shared string.|r",
                    function() Em().Paste(key) end, function(b) Em().PasteMenu(b, key) end },
                { "Share", "Shows this bar's look as a string to send to anyone.",
                    function() Em().Share(key) end },
            }
            local anchor
            for i = 1, #buttons do
                local spec = buttons[i]
                local b = NewRedBar(page, spec[1], COPY_W, COPY_H, true)
                BigText(b)
                if anchor then
                    b:SetPoint("LEFT", anchor, "RIGHT", 6, 0)
                else
                    b:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", PAGE_LEFT, 10)
                    -- Moved onto the headings' edge once laid out.
                    page.asfCopy = b
                end
                b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
                b:SetScript("OnClick", function(self, button)
                    if button == "RightButton" then
                        if spec[4] then spec[4](self) end
                    else
                        spec[3](self)
                    end
                end)
                AttachTip(b, spec[1], spec[2])

                anchor = b
            end
        end
    end
    return head
end


shared.CONTENT_TOP, shared.INK_FONT, shared.LABEL_COLOR, shared.LABEL_X = CONTENT_TOP, INK_FONT, LABEL_COLOR, LABEL_X
shared.LABEL_GAP, shared.ROW_PITCH, shared.NAV_W, shared.PAGE_RIGHT_MARGIN = LABEL_GAP, ROW_PITCH, NAV_W, PAGE_RIGHT_MARGIN
shared.STYLE_PICK_H, shared.RIGHT_CLICK_DECIMALS, shared.InkFont, shared.TextW = STYLE_PICK_H, RIGHT_CLICK_DECIMALS, InkFont, TextW
shared.Hairline, shared.Imprint, shared.NewLayout, shared.TipOver = Hairline, Imprint, NewLayout, TipOver
shared.TimerLabel, shared.FinishLayouts, shared.NewRedBar, shared.BigText = TimerLabel, FinishLayouts, NewRedBar, BigText
shared.PageHeader = PageHeader
