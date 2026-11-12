local ADDON, ns = ...

-- The window: a hub of game cards, and for whichever game is open a playfield
-- with a sidebar of scores beside it. The metal border's top edge doubles as
-- the title band, so the menu, pause, scale, fold and close buttons all live
-- up there and there is no footer.

local Media, Widgets, Flight, Scores, L = ns.Media, ns.Widgets, ns.Flight, ns.Scores, ns.L

-- The game registry ----------------------------------------------------------------

local Arcade = { games = {}, order = {} }
ns.Arcade = Arcade

-- Every game draws into a playfield of this size.
Arcade.FIELD_W, Arcade.FIELD_H = 432, 462

function Arcade.RegisterGame(game)
    Arcade.games[game.id] = game
    Arcade.order[#Arcade.order + 1] = game.id
end

-- A game's saved settings, made with its `defaults` the first time they are asked for.
function Arcade.Settings(game)
    local saved = ns.db.games[game.id]
    if not saved then saved = {}; ns.db.games[game.id] = saved end
    for key, value in pairs(game.defaults or {}) do
        if saved[key] == nil then saved[key] = value end
    end
    return saved
end

local Window = {}
ns.Window = Window

-- Layout ---------------------------------------------------------------------------

-- SIDEBAR_SLOT is the room the window keeps for the sidebar; its wood runs a rail past that either
-- side (Table.WOOD_SIDEBAR in all). The sidebar itself reaches out over most of that wood: from
-- just past the divider down the wood's left edge (SIDEBAR_IN_L in) to SIDEBAR_IN_R short of the
-- ground's right, SIDEBAR_W wide (set when it is built, once the table's sizes are known).
local SIDEBAR_SLOT, GUTTER = 210, 10
local DIVIDER_W, SIDEBAR_IN_L, SIDEBAR_IN_R = 11, 7, 6
local SIDEBAR_W = SIDEBAR_SLOT
Window.SIDEBAR_W = SIDEBAR_SLOT
local CONTENT_W, CONTENT_H = Arcade.FIELD_W + GUTTER + SIDEBAR_SLOT, Arcade.FIELD_H
local INSET_TOP, INSET_BOTTOM, INSET_SIDE = 40, 16, 14
local CONTENT_NUDGE = 4
local FRAME_W = CONTENT_W + INSET_SIDE * 2
local FRAME_H = CONTENT_H + INSET_TOP + INSET_BOTTOM

local PERSONAL_ROWS, GUILD_ROWS, ROW_H = 7, 5, 18
local GROUP_ROWS, GROUP_ROW_H, SUB_H = 3, 16, 14   -- a game's guild groups: rows each, their height, subheader's
local PLAQUE_TOP, PLAQUE_H = 6, 80    -- the score's framed plaque at the sidebar's head, as far in as its sides
local STAT_H, STAT_ROWS = 17, 3       -- the run's ledger lines under it
local BANNER_H = 20                   -- a score list's heading band
local BAND_BUTTON_H, BAND_FONT = 24, 11   -- buttons sitting in the title band: the close button's height
local BAND_ICON_W = BAND_BUTTON_H          -- the band's icon buttons are square, as the close button
local BAND_GAP = 2                         -- between the band's buttons
-- the close button fills the band's height and tucks into the corner, as Forever's own windows' do;
-- the fold arrow beside it is the same size (its art has a margin of its own)
-- (the metal's visible top edge is about 9px into the frame, its right edge about 1px)
local CLOSE_SIZE, CLOSE_TOP, CLOSE_IN, FOLD_SIZE = 24, 10, 2, 24
local BUTTON_MID = CLOSE_TOP + CLOSE_SIZE / 2   -- every button in the band centres on the close button's line
-- The border's top edge has a title strip in its art: at scale 0.8 it is about
-- 26px tall and its middle sits 21px down.
local BORDER_SCALE, BAND_MID = 0.8, 21
-- the window's ground, inside the metal border: retail's metal lies lower in the frame than Forever's
-- bronze, its top further in and its foot nearly at the edge, so the ground moves down to meet it
-- (the title band's foot stays where it was)
local GROUND_TOP, GROUND_FOOT = 11, 8
local BAND_CLEAR = 24                      -- the ground under the title band, hidden by its metal
if Media.RETAIL then GROUND_TOP, GROUND_FOOT, BAND_CLEAR = 14, 3, 21 end
-- the shadow the metal throws in over the window: how far in from the ground's sides and
-- bottom the tight one starts, clear of the metal's bevel (the broad one is under the metal)
local SHADE_IN = 2
local BRONZE = { 0.86, 0.66, 0.3 }

-- The client refuses addons these mouse settings in combat: a frame built then gets them when it ends.
local waitingMouse = {}
function Window.FlushMouseSetup()
    local list = waitingMouse
    waitingMouse = {}
    for _, job in ipairs(list) do ns.SafeCall("Window", job[1], job[2]) end
end

-- A frame that shows its tooltip but lets clicks through to what is under it.
function Window.PropagateClicks(frame)
    if InCombatLockdown() then waitingMouse[#waitingMouse + 1] = { Window.PropagateClicks, frame }; return end
    if frame.SetPropagateMouseClicks then frame:SetPropagateMouseClicks(true) end
end

-- Right-clicks go through the window to the world, so you can steer, turn in
-- quests and talk to NPCs with the cursor over it. Only left-clicks play.
function Window.PassRightClicks(frame)
    if not frame then return end
    if InCombatLockdown() then waitingMouse[#waitingMouse + 1] = { Window.PassRightClicks, frame }; return end
    if frame.SetPassThroughButtons and frame.IsMouseEnabled and frame:IsMouseEnabled() then
        pcall(frame.SetPassThroughButtons, frame, "RightButton")
    end
    for _, child in ipairs({ frame:GetChildren() }) do Window.PassRightClicks(child) end
end

-- The window is built the first time it is wanted (a flight, /games, the
-- minimap button), so a session that never opens it never pays for it.
function Window:Ensure()
    if not self.frame then ns.SafeCall("Window", self.Create, self) end
    return self.frame ~= nil
end

-- Building blocks -----------------------------------------------------------------------

-- The shadow a frame's edge throws in over what it holds, drawn as Forever's Collections
-- windows draw theirs: `atlas` (a top left corner) in each corner of `region` turned to fit, and
-- its last texel stretched along each edge between them. `l, t, r, b`: how far in it starts.
local function edgeShadow(owner, layer, sub, atlas, region, l, t, r, b)
    local info = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlas)
    if not info then return end
    local file = info.file or info.filename
    local L, R, T, B = info.leftTexCoord, info.rightTexCoord, info.topTexCoord, info.bottomTexCoord
    local eu, ev = (R - L) * 0.0001, (B - T) * 0.0001
    local w, h = info.width, info.height
    local function piece(u0, u1, v0, v1)
        local tex = owner:CreateTexture(nil, layer, nil, sub)
        tex:SetTexture(file)
        tex:SetTexCoord(u0, u1, v0, v1)
        return tex
    end
    local tl, tr = piece(L, R, T, B), piece(R, L, T, B)
    local bl, br = piece(L, R, B, T), piece(R, L, B, T)
    for _, c in ipairs({ tl, tr, bl, br }) do c:SetSize(w, h) end
    tl:SetPoint("TOPLEFT", region, "TOPLEFT", l, -t)
    tr:SetPoint("TOPRIGHT", region, "TOPRIGHT", -r, -t)
    bl:SetPoint("BOTTOMLEFT", region, "BOTTOMLEFT", l, b)
    br:SetPoint("BOTTOMRIGHT", region, "BOTTOMRIGHT", -r, b)
    local edge = piece(R - eu, R, T, B)
    edge:SetHeight(h); edge:SetPoint("TOPLEFT", tl, "TOPRIGHT"); edge:SetPoint("TOPRIGHT", tr, "TOPLEFT")
    edge = piece(R - eu, R, B, T)
    edge:SetHeight(h); edge:SetPoint("BOTTOMLEFT", bl, "BOTTOMRIGHT"); edge:SetPoint("BOTTOMRIGHT", br, "BOTTOMLEFT")
    edge = piece(L, R, B - ev, B)
    edge:SetWidth(w); edge:SetPoint("TOPLEFT", tl, "BOTTOMLEFT"); edge:SetPoint("BOTTOMLEFT", bl, "TOPLEFT")
    edge = piece(R, L, B - ev, B)
    edge:SetWidth(w); edge:SetPoint("TOPRIGHT", tr, "BOTTOMRIGHT"); edge:SetPoint("BOTTOMRIGHT", br, "TOPRIGHT")
end

function Window:BuildFrame()
    local frame = CreateFrame("Frame", "FlightMinigamesFrame", UIParent)
    frame:SetSize(FRAME_W, FRAME_H)
    frame:SetToplevel(true)
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:Hide()
    tinsert(UISpecialFrames, "FlightMinigamesFrame")      -- Escape closes it
    self.frame = frame

    -- a dark ground inside the bronze metal border
    local chrome = CreateFrame("Frame", nil, frame)
    chrome:SetAllPoints()
    local ground = chrome:CreateTexture(nil, "BACKGROUND")
    ground:SetPoint("TOPLEFT", 11, -GROUND_TOP)
    ground:SetPoint("BOTTOMRIGHT", -3, GROUND_FOOT)
    ground:SetColorTexture(0, 0, 0, 0.9)
    local border = ns.NewBorder(chrome)
    local has = ns.Media.HasAtlas
    if has("UI-Frame-Metal-CornerTopLeft") or not (NineSliceUtil and has("UI-Frame-TopCornerRight")) then
        ns.ApplyBorder(border, chrome, "metal", BORDER_SCALE, 0, nil, 1)
    else
        -- the Classic clients' own panel frame (the quest log's silver), round the ground: its
        -- title strip holds the band's title and its top right pocket the close button. Drawn a
        -- quarter up, its silver line on the ground's edges (the art's soft bevel lies outside the
        -- line: 5px on the left and bottom, 2px on the right), its strip raised to centre the title.
        ns.ApplyBorder(border, chrome, "none", 1, 0)
        local panel = CreateFrame("Frame", nil, border)
        panel:SetScale(1.25)
        panel:SetPoint("TOPLEFT", ground, "TOPLEFT", -5, 2.3)
        panel:SetPoint("BOTTOMRIGHT", ground, "BOTTOMRIGHT", 2, -5)
        NineSliceUtil.ApplyLayoutByName(panel, "ButtonFrameTemplateNoPortrait")
        border:Show()
    end
    self.chrome, self.ground = chrome, ground

    -- the border is a child frame and would draw over anything on `chrome`,
    -- so everything readable sits on a layer above it
    local top = CreateFrame("Frame", nil, chrome)
    top:SetAllPoints()
    top:SetFrameLevel(border:GetFrameLevel() + 5)
    self.top = top

    -- the metal's shadow in over the window, as round Forever's Collections: a broad soft one on
    -- the ground (over the hub's stone and the sidebar's wood), and a tight one along the metal
    -- over all the window holds, games included
    edgeShadow(chrome, "BORDER", 2, "collections-background-shadow-large", ground, 0, BAND_CLEAR, 0, 0)
    local shade = CreateFrame("Frame", nil, top)
    shade:SetAllPoints()
    shade:SetFrameLevel(top:GetFrameLevel() + 400)
    edgeShadow(shade, "OVERLAY", 7, "collections-background-shadow-small", ground,
        SHADE_IN, BAND_CLEAR, SHADE_IN, SHADE_IN)
end

-- The close button's red and bronze, for the band's other buttons. The set has no blank square,
-- but the wide button's two ends have the same face: the left half of its left end and the right
-- half of its right end make one, a strip of its centre between them when `w` is wider than `h`.
-- Forever's bronze where there is one.
local RED_HALF = 64     -- of the art's 128
local function redArt(name)
    local c60 = name .. "-c60"
    if Media.HasAtlas(c60) then return c60 end
    return Media.HasAtlas(name) and name or nil
end

local function paintRed(tex, piece, state, side)
    local name = redArt(piece .. state)
    local info = name and C_Texture.GetAtlasInfo(name)
    if not info then tex:SetColorTexture(0.32, 0.04, 0.03, 1); return end
    local L, R = info.leftTexCoord, info.rightTexCoord
    if side then
        local cut = (R - L) * RED_HALF / info.width
        if side == "left" then R = L + cut else L = R - cut end
    end
    tex:SetTexture(info.file or info.filename)
    tex:SetTexCoord(L, R, info.topTexCoord, info.bottomTexCoord)
end

-- A piece of `name`'s art (x0, y0 to x1, y1 of its 128), turned a quarter left: how a bar or an
-- arrow of the set's own gold is laid on a blank face. False when the client has no such art.
local function redMark(tex, name, x0, y0, x1, y1)
    name = redArt(name)
    local info = name and C_Texture.GetAtlasInfo(name)
    if not info then return false end
    local du, dv = (info.rightTexCoord - info.leftTexCoord) / info.width,
        (info.bottomTexCoord - info.topTexCoord) / info.height
    local L, R = info.leftTexCoord + x0 * du, info.leftTexCoord + x1 * du
    local T, B = info.topTexCoord + y0 * dv, info.topTexCoord + y1 * dv
    tex:SetTexture(info.file or info.filename)
    tex:SetTexCoord(R, T, L, T, R, B, L, B)
    return true
end

-- Takes the same arguments as Widgets.Button. button.glyph holds what is drawn on its face (it
-- moves in with a press; a mark with .grey set stays desaturated); button.SetHeld(on) keeps it pressed in.
local function redButton(parent, w, h, key, onClick, fontSize)
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(w, h)
    local left, right = button:CreateTexture(nil, "BACKGROUND"), button:CreateTexture(nil, "BACKGROUND")
    left:SetPoint("TOPLEFT")
    left:SetPoint("BOTTOMLEFT")
    left:SetWidth(h / 2)
    right:SetPoint("TOPRIGHT")
    right:SetPoint("BOTTOMRIGHT")
    right:SetWidth(h / 2)
    local middle
    if w > h then
        middle = button:CreateTexture(nil, "BACKGROUND")
        middle:SetPoint("TOPLEFT", left, "TOPRIGHT")
        middle:SetPoint("BOTTOMRIGHT", right, "BOTTOMLEFT")
    end
    local lit = w > h and "128-RedButton-Highlight" or "RedButton-Highlight"
    if Media.HasAtlas(lit) then button:SetHighlightAtlas(lit, "ADD") end

    local glyph = CreateFrame("Frame", nil, button)
    glyph:SetSize(w, h)
    glyph:SetPoint("CENTER")
    button.glyph = glyph

    local down, held = false, false
    local function paint()
        local enabled = button:IsEnabled()
        local pressed = enabled and (down or held)
        local state = not enabled and "-disabled" or pressed and "-pressed" or ""
        paintRed(left, "128-redbutton-left", state, "left")
        paintRed(right, "128-redbutton-right", state, "right")
        if middle then paintRed(middle, "_128-redbutton-center", state) end
        glyph:SetPoint("CENTER", 0, pressed and -1 or 0)
        for _, mark in ipairs({ glyph:GetRegions() }) do mark:SetDesaturated(mark.grey or not enabled) end
    end
    button:HookScript("OnMouseDown", function(_, mouse) if mouse == "LeftButton" then down = true; paint() end end)
    button:HookScript("OnMouseUp", function() down = false; paint() end)
    button:HookScript("OnHide", function() down = false; paint() end)
    button:HookScript("OnEnable", paint)
    button:HookScript("OnDisable", paint)
    function button.SetHeld(on) held = on; paint() end
    paint()

    if fontSize then
        button:SetNormalFontObject(Media.Font(fontSize, "gold", ""))
        button:SetHighlightFontObject(Media.Font(fontSize, "white", ""))
        button:SetDisabledFontObject(Media.Font(fontSize, "gray", ""))
        button:SetPushedTextOffset(0, -1)
    end
    if onClick then button:SetScript("OnClick", onClick) end
    button:SetScript("PostClick", function() Widgets.Click("button") end)
    if key then Widgets.OnRefresh(function() button:SetText(L[key]) end) end
    return button
end

function Window:BuildTitleBand()
    local top, frame = self.top, self.frame

    self.title = Widgets.Text(top, 14, "gold")           -- the open game's name; the hub has its own heading
    self.title:SetPoint("CENTER", top, "TOP", 0, -BAND_MID)

    local close = CreateFrame("Button", nil, top, "UIPanelCloseButtonNoScripts")
    close:SetSize(CLOSE_SIZE, CLOSE_SIZE)
    close:SetPoint("TOPRIGHT", top, "TOPRIGHT", -CLOSE_IN, -CLOSE_TOP)
    close:SetScript("OnClick", function() Widgets.Click("close"); frame:Hide() end)
    self.closeButton = close

    -- in a game, an arrow beside the close button folds the sidebar away and back
    local fold = CreateFrame("Button", nil, top)
    fold:SetSize(FOLD_SIZE, FOLD_SIZE)
    fold:SetPoint("RIGHT", top, "TOPRIGHT", -(CLOSE_IN + CLOSE_SIZE + BAND_GAP), -BUTTON_MID)
    fold:SetFrameLevel(top:GetFrameLevel() + 600)
    if Media.HasAtlas("RedButton-Highlight") then fold:SetHighlightAtlas("RedButton-Highlight", "ADD")
    else fold:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD") end
    fold:SetScript("OnClick", function()
        Widgets.Click("select")
        ns.db.sidebarFolded = not ns.db.sidebarFolded
        self:ApplyFold()
        GameTooltip:Hide()
    end)
    fold:SetScript("OnEnter", function(button)
        GameTooltip:SetOwner(button, "ANCHOR_BOTTOM")
        GameTooltip:SetText(ns.db.sidebarFolded and L.SIDEBAR_SHOW or L.SIDEBAR_HIDE)
        GameTooltip:Show()
    end)
    fold:SetScript("OnLeave", GameTooltip_Hide)
    fold:Hide()
    self.foldButton = fold

    -- the band is the window's drag strip
    local strip = CreateFrame("Frame", nil, top)
    strip:SetPoint("TOPLEFT", 4, 0)
    strip:SetPoint("TOPRIGHT", -(CLOSE_IN + CLOSE_SIZE + BAND_GAP + FOLD_SIZE), 0)
    strip:SetHeight(INSET_TOP)
    strip:EnableMouse(true)
    strip:RegisterForDrag("LeftButton")
    strip:SetScript("OnDragStart", function() frame:StartMoving() end)
    strip:SetScript("OnDragStop", function()
        frame:StopMovingOrSizing()
        local point, _, relative, x, y = frame:GetPoint()
        ns.db.position = { point, relative, x, y }
    end)
    self.dragArea = strip
end

function Window:BuildContent()
    local content = CreateFrame("Frame", nil, self.top)
    content:SetSize(CONTENT_W, CONTENT_H)
    -- the border art is heavier on the left than the right, so the visible middle sits a little
    -- right of the frame's: CONTENT_NUDGE evens the margins either side against the metal as drawn
    content:SetPoint("TOPLEFT", INSET_SIDE + CONTENT_NUDGE, -INSET_TOP)
    content:SetFrameLevel(self.top:GetFrameLevel() + 2)
    self.content = content

    local field = CreateFrame("Frame", nil, content)
    field:SetSize(Arcade.FIELD_W, Arcade.FIELD_H)
    field:SetPoint("TOPLEFT")
    field:SetClipsChildren(true)
    self.field = field
end

function Window:Create()
    self:BuildFrame()
    self:BuildTitleBand()
    self:BuildContent()
    self:CreateSidebar()
    self:CreateFooter()
    self:CreateHub()
    ns.OptionsView:Create(self.top, self.ground, BAND_CLEAR)
    self:ApplyScale()
    self:RestorePosition()

    local frame = self.frame
    frame:EnableKeyboard(false)     -- the keyboard stays with the character; every game is played with the mouse
    frame:SetScript("OnUpdate", function(_, elapsed)
        ns.SafeCall("OnUpdate", self.OnUpdate, self, math.min(elapsed, 0.05))
    end)
    frame:SetScript("OnShow", function()
        if not ns.db.mute then PlaySound(SOUNDKIT.IG_CHARACTER_INFO_OPEN) end
        self:RefreshHub()
        -- the first time in a session it opens straight on Peg'gul; after
        -- that it reopens wherever it was left
        if not self.openedOnce then
            self.openedOnce = true
            if not self.activeGame and self.hub:IsShown() then self:OpenGame("pegcraft") end
        end
    end)
    frame:SetScript("OnHide", function()
        if self.activeGame then self.activeGame:Pause({}) end
        if not ns.db.mute then PlaySound(SOUNDKIT.IG_CHARACTER_INFO_CLOSE) end
    end)

    self:OpenHub()
    Window.PassRightClicks(frame)
end

-- Sidebar ------------------------------------------------------------------------------

-- The sidebar is a slab of the same dark marble Peg'gul plays on, under a
-- bronze rail: a framed plaque with the score and a bar chasing your best, a
-- short ledger of the run, then the score lists under bronze banners, ranked
-- with gold, silver and copper coins.

local MARBLE = "Interface\\FrameGeneral\\UI-Background-Marble"
local COINS = { "Interface\\MoneyFrame\\UI-GoldIcon", "Interface\\MoneyFrame\\UI-SilverIcon", "Interface\\MoneyFrame\\UI-CopperIcon" }
local GUILD_ICON = "Interface\\Icons\\INV_Shirt_GuildTabard_01"
local CHASE = { 0.55, 0.4, 0.95 }     -- the bar's arcane fill; gold once the best is passed
local GOLD = { 1, 0.82, 0 }
local WHITE = { 1, 1, 1 }

local PIT_DEPTH, PIT_ALPHA = 10, 0.6     -- the shadow round a sunk board, as the hub's and Peg'gul's
local PLATE_BRONZE = { r = 0.78, g = 0.6, b = 0.32 }   -- Peg'gul's plates' bronze edge
local SLAB_INSET = 4                                   -- the sidebar's marble, in from its frame's outer edge
-- what sits on the marble (bands, rows, the plaque, the ledger) stands IN in from the sidebar's
-- edges, just inside its trim; the words in them TEXT_IN
local IN, TEXT_IN = 5, 10

-- The marble ground of a board (the hub's, the sidebar's), SLAB_INSET in from its frame's edge;
-- a near-black stone where the client lacks the marble file.
local function marbleSlab(board)
    local slab = board:CreateTexture(nil, "BACKGROUND", nil, 0)
    slab:SetPoint("TOPLEFT", SLAB_INSET, -SLAB_INSET)
    slab:SetPoint("BOTTOMRIGHT", -SLAB_INSET, SLAB_INSET)
    if not GetFileIDFromPath or GetFileIDFromPath(MARBLE) then
        slab:SetTexture(MARBLE, "REPEAT", "REPEAT")
        slab:SetHorizTile(true); slab:SetVertTile(true)
    else
        slab:SetColorTexture(0.04, 0.04, 0.045, 1)
    end
    return slab
end

-- The shadow the frame round `board` throws in over it, on all four sides: the board sits sunk.
-- `inset`: how far in from the board's edges it starts (where the frame's art does).
local function pit(board, layer, sub, inset)
    local i = inset or 0
    local dark, clear = { 0, 0, 0, PIT_ALPHA }, { 0, 0, 0, 0 }
    for _, e in ipairs({ "TOP", "BOTTOM" }) do
        local t = board:CreateTexture(nil, layer, nil, sub)
        Media.Gradient(t, "VERTICAL", e == "TOP" and clear or dark, e == "TOP" and dark or clear)
        local y = e == "TOP" and -i or i
        t:SetPoint(e .. "LEFT", i, y); t:SetPoint(e .. "RIGHT", -i, y)
        t:SetHeight(PIT_DEPTH)
    end
    for _, e in ipairs({ "LEFT", "RIGHT" }) do
        local t = board:CreateTexture(nil, layer, nil, sub)
        Media.Gradient(t, "HORIZONTAL", e == "LEFT" and dark or clear, e == "LEFT" and clear or dark)
        local x = e == "LEFT" and i or -i
        t:SetPoint("TOP" .. e, x, -i); t:SetPoint("BOTTOM" .. e, x, i)
        t:SetWidth(PIT_DEPTH)
    end
end

-- A list's heading: a bronze band fading to the right over Peg'gul's bronze trim, the icon set
-- in an action button's frame, and the title.
local function banner(parent, key)
    local band = CreateFrame("Frame", nil, parent)
    band:SetPoint("TOPLEFT", IN, 0)
    band:SetPoint("TOPRIGHT", -IN, 0)
    band:SetHeight(BANNER_H)
    local fill = band:CreateTexture(nil, "BACKGROUND", nil, 2)
    fill:SetAllPoints()
    Media.Gradient(fill, "HORIZONTAL", { BRONZE[1], BRONZE[2], BRONZE[3], 0.24 }, { BRONZE[1], BRONZE[2], BRONZE[3], 0 })
    -- a shade down its lower half, so the band reads as a raised strip lit from above
    local shade = band:CreateTexture(nil, "BACKGROUND", nil, 3)
    shade:SetPoint("BOTTOMLEFT"); shade:SetPoint("BOTTOMRIGHT")
    shade:SetHeight(BANNER_H / 2)
    Media.Gradient(shade, "VERTICAL", { 0, 0, 0, 0.3 }, { 0, 0, 0, 0 })
    -- the trim under it: bright at the icon, fading out to the right, and its shadow under that
    local trim = band:CreateTexture(nil, "BORDER", nil, 1)
    Media.Gradient(trim, "HORIZONTAL", { 0.86, 0.66, 0.3, 0.95 }, { 0.62, 0.47, 0.25, 0 })
    trim:SetPoint("TOPLEFT", band, "BOTTOMLEFT")
    trim:SetPoint("TOPRIGHT", band, "BOTTOMRIGHT")
    trim:SetHeight(2)
    local under = band:CreateTexture(nil, "BORDER")
    Media.Gradient(under, "HORIZONTAL", { 0, 0, 0, 0.7 }, { 0, 0, 0, 0 })
    under:SetPoint("TOPLEFT", trim, "BOTTOMLEFT")
    under:SetPoint("TOPRIGHT", trim, "BOTTOMRIGHT")
    under:SetHeight(1)
    band.icon = band:CreateTexture(nil, "ARTWORK")
    band.icon:SetSize(16, 16)
    band.icon:SetPoint("LEFT", 5, 0)
    local frame = CreateFrame("Frame", nil, band)
    frame:SetAllPoints(band.icon)
    ns.ApplyBorder(ns.NewBorder(frame), band.icon, "iconframe", 0.5, 2)
    band.title = Widgets.Text(band, 11, "gold")
    band.title:SetPoint("LEFT", band.icon, "RIGHT", 7, 0)
    if key then Widgets.OnRefresh(function() band.title:SetText(L[key]) end) end
    return band
end

-- A hover's tooltip: `.full` (the whole number) when it is set and, for a guildmate's
-- row (`.entry`), their class icon and the date of the score when they were sent.
local function showHoverTip(self)
    local entry = self.entry
    local class = entry and entry.class
    local cell = class and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[class]
    local when = entry and entry.date
    if not (self.full or cell or when) then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if cell or when then
        local color = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
        local title = entry.name or ""
        if cell then
            title = ("|TInterface/GLUES/CHARACTERCREATE/UI-CharacterCreate-Classes:16:16:0:0:256:256:%d:%d:%d:%d|t %s"):format(
                cell[1] * 256 + 3, cell[2] * 256 - 3, cell[3] * 256 + 3, cell[4] * 256 - 3,
                LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[class] or class)
        end
        if color then GameTooltip:SetText(title, color.r, color.g, color.b) else GameTooltip:SetText(title) end
        if when then GameTooltip:AddLine(date(L.DATE_FORMAT, when), 0.7, 0.7, 0.7) end
        if self.full then GameTooltip:AddLine(self.full, 1, 0.82, 0) end
    else
        GameTooltip:SetText(self.full, 1, 0.82, 0)
    end
    GameTooltip:Show()
end

-- A hover over `fs` that shows `.full` (the whole number) in a tooltip when it is set. (Elsewhere,
-- Widgets.NumberHover: these also carry a guildmate's details.)
local function fullHover(parent, fs)
    local hover = CreateFrame("Frame", nil, parent)
    hover:SetPoint("TOPRIGHT", fs, "TOPRIGHT", 0, 2)
    hover:SetSize(20, 14)
    hover:EnableMouse(true)
    hover:SetScript("OnEnter", showHoverTip)
    hover:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return hover
end

-- `count` rows of rank, name and score under a banner. The first three ranks
-- are coins; the leader's row has a warm glow, the rest alternate faintly.
-- With `leaderGlow` (the guild's lists) the leader's score has a soft halo behind it.
local function scoreRows(parent, top, count, rowH, leaderGlow)
    local rows = {}
    rowH = rowH or ROW_H
    for i = 1, count do
        local y = top - (i - 1) * rowH
        local row = {
            stripe = parent:CreateTexture(nil, "BACKGROUND", nil, 1),
            rank = Widgets.Text(parent, 10, "gray"),
            label = Widgets.Text(parent, 11, "white"),
            score = Widgets.Text(parent, 11, "white"),
        }
        if i == 1 and leaderGlow then
            row.glow = parent:CreateTexture(nil, "BACKGROUND", nil, 2)
            row.glow:SetTexture(Media.Tex("glow"))
            row.glow:SetBlendMode("ADD")
            row.glow:SetVertexColor(GOLD[1], GOLD[2], GOLD[3], 0.5)
            row.glow:SetPoint("CENTER", row.score, "CENTER", 0, 0)
        end
        row.stripe:SetPoint("TOPLEFT", parent, "TOPLEFT", IN, y + 3)
        row.stripe:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -IN, y + 3)
        row.stripe:SetHeight(rowH)
        if leaderGlow then
            -- a guild row: hover anywhere on it (the score's own hover sits above this one)
            row.tip = CreateFrame("Frame", nil, parent)
            row.tip:SetPoint("TOPLEFT", row.stripe)
            row.tip:SetPoint("BOTTOMRIGHT", row.stripe)
            row.tip:EnableMouse(true)
            row.tip:SetScript("OnEnter", showHoverTip)
            row.tip:SetScript("OnLeave", function() GameTooltip:Hide() end)
        end
        if i == 1 then
            Media.Gradient(row.stripe, "HORIZONTAL", { GOLD[1], GOLD[2], GOLD[3], 0.14 }, { GOLD[1], GOLD[2], GOLD[3], 0 })
            row.stripe:SetBlendMode("ADD")
        else
            row.stripe:SetColorTexture(1, 1, 1, i % 2 == 1 and 0.035 or 0)
        end
        if COINS[i] then
            row.coin = parent:CreateTexture(nil, "ARTWORK")
            row.coin:SetTexture(COINS[i])
            row.coin:SetSize(12, 12)
            row.coin:SetPoint("TOPLEFT", parent, "TOPLEFT", IN + 3, y)
        end
        row.rank:SetPoint("TOPRIGHT", parent, "TOPLEFT", IN + 15, y)
        row.label:SetPoint("TOPLEFT", parent, "TOPLEFT", IN + 21, y)
        row.label:SetWidth(SIDEBAR_W - 2 * IN - 21 - 50)     -- the score keeps its column
        row.label:SetJustifyH("LEFT")
        row.label:SetWordWrap(false)
        row.score:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -TEXT_IN, y)
        row.hover = fullHover(parent, row.score)
        rows[i] = row
    end
    return rows
end

-- Fills `rows` from `entries` (at most `limit` of them); the rest are hidden.
-- `plain` rows are a list, not a ranking: no number or coin, and an entry with
-- `empty` set shows its name and no score.
local function fillRows(rows, entries, labelOf, limit, formatScore, plain)
    for i, row in ipairs(rows) do
        local entry = i <= (limit or #rows) and entries[i] or nil
        if entry then
            -- a plain list has no rank column, so its names start at the left edge
            local left = plain and TEXT_IN - IN or 21
            row.label:ClearAllPoints()
            row.label:SetPoint("TOPLEFT", row.stripe, "TOPLEFT", left, -3)
            row.label:SetWidth(SIDEBAR_W - 2 * IN - left - 70)   -- room for the widest score
            row.rank:SetText((plain or row.coin) and "" or i)
            row.label:SetText(labelOf(entry))
            local text = entry.empty and "" or formatScore and formatScore(entry.score, entry) or ns.FormatNumber(entry.score)
            row.score:SetText(text)
            -- a shortened score reads in gold
            local full = not entry.empty and ns.FullIfShort(entry.score) or nil
            local c = full and GOLD or WHITE
            row.score:SetTextColor(c[1], c[2], c[3])
            if row.glow then row.glow:SetSize(row.score:GetStringWidth() + 28, 22) end
            row.hover.full = full
            row.hover.entry = entry
            if row.tip then row.tip.entry = entry end
            row.hover:SetWidth(math.max(20, row.score:GetStringWidth()))
        end
        for _, part in pairs(row) do part:SetShown(entry ~= nil) end
        if plain and entry and row.coin then row.coin:Hide() end
        -- the leader's glow is for rankings; a plain list's first row takes its
        -- place in the alternation instead
        if i == 1 and entry and row.stripe.plain ~= (plain or false) then
            row.stripe.plain = plain or false
            if plain then
                -- a flat gradient, so the leader's one can't linger in the vertex colours
                Media.Gradient(row.stripe, "HORIZONTAL", { 1, 1, 1, 0.035 }, { 1, 1, 1, 0.035 })
                row.stripe:SetBlendMode("BLEND")
            else
                Media.Gradient(row.stripe, "HORIZONTAL", { GOLD[1], GOLD[2], GOLD[3], 0.14 }, { GOLD[1], GOLD[2], GOLD[3], 0 })
                row.stripe:SetBlendMode("ADD")
            end
        end
    end
end

-- The plaque: the score left-aligned and large, and under it a bar that fills
-- toward your best (or whatever the game counts toward), worded either side. It is one of
-- Peg'gul's plates: the sidebar's marble in a bronze edge, lit along its top, standing off
-- the marble with its shadow cast down and to the right.
function Window:CreatePlaque(bar, side)
    local base = CreateFrame("Frame", nil, bar)
    base:SetPoint("TOPLEFT", IN + 1, -PLAQUE_TOP)
    base:SetPoint("TOPRIGHT", -(IN + 1), -PLAQUE_TOP)
    base:SetHeight(PLAQUE_H)
    base:SetFrameLevel(bar:GetFrameLevel() + 2)
    for i, d in ipairs({ { 1, 2, 0, 0.5 }, { 2, 3, 1, 0.2 } }) do
        local cast = base:CreateTexture(nil, "BACKGROUND", nil, i - 1)
        cast:SetColorTexture(0, 0, 0, d[4])
        cast:SetPoint("TOPLEFT", base, "TOPLEFT", d[1] - d[3], -d[2] + d[3])
        cast:SetPoint("BOTTOMRIGHT", base, "BOTTOMRIGHT", d[1] + d[3], -d[2] - d[3])
    end
    local ground = base:CreateTexture(nil, "BACKGROUND", nil, 3)
    ground:SetAllPoints()
    if not GetFileIDFromPath or GetFileIDFromPath(MARBLE) then
        ground:SetTexture(MARBLE, "REPEAT", "REPEAT")
        ground:SetHorizTile(true); ground:SetVertTile(true)
    else
        ground:SetColorTexture(0, 0, 0, 0.8)
    end
    local sheen = base:CreateTexture(nil, "BACKGROUND", nil, 4)
    sheen:SetPoint("TOPLEFT", 1, -1)
    sheen:SetPoint("TOPRIGHT", -1, -1)
    sheen:SetHeight(PLAQUE_H / 2)
    Media.Gradient(sheen, "VERTICAL", { 1, 0.85, 0.5, 0 }, { 1, 0.85, 0.5, 0.06 })
    ns.ApplyBorder(ns.NewBorder(base), base, "tooltip", 0.8, 2, PLATE_BRONZE)

    -- what reads on it sits on a frame above the edge
    local plaque = CreateFrame("Frame", nil, base)
    plaque:SetAllPoints()
    plaque:SetFrameLevel(base:GetFrameLevel() + 5)

    side.scoreLabel = Widgets.Text(plaque, 10, "gray")
    side.scoreLabel:SetPoint("TOPLEFT", 10, -9)
    side.score = Widgets.Text(plaque, 24, "gold")
    side.score:SetPoint("TOPLEFT", 9, -22)
    side.score:SetWidth(SIDEBAR_W - 2 * (IN + 1) - 18)
    side.score:SetJustifyH("LEFT")
    side.score:SetWordWrap(false)
    -- a shortened score shows its full amount on hover
    side.scoreHover = CreateFrame("Frame", nil, plaque)
    side.scoreHover:SetPoint("TOPLEFT", side.score, "TOPLEFT", 0, 2)
    side.scoreHover:SetSize(120, 28)
    side.scoreHover:EnableMouse(true)
    side.scoreHover:SetScript("OnEnter", function(self)
        if not self.full then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(self.full, 1, 0.82, 0)
        GameTooltip:Show()
    end)
    side.scoreHover:SetScript("OnLeave", function() GameTooltip:Hide() end)

    -- a game with a run clock (RunClock: whole seconds) shows it in the corner, 12:34
    -- (1:02:03 past the hour); it is only rewritten when the second changes
    side.clock = Widgets.Text(plaque, 10, "gray")
    side.clock:SetPoint("TOPRIGHT", -10, -9)
    side.clock:Hide()
    local ticker = CreateFrame("Frame", nil, plaque)
    local waited = 0
    ticker:SetScript("OnUpdate", function(_, elapsed)
        waited = waited + elapsed
        if waited < 0.25 then return end
        waited = 0
        Window:UpdateClock()
    end)

    local track = plaque:CreateTexture(nil, "ARTWORK", nil, 0)
    track:SetPoint("TOPLEFT", 10, -54)
    track:SetPoint("TOPRIGHT", -10, -54)
    track:SetHeight(6)
    track:SetColorTexture(0.02, 0.02, 0.03, 0.9)
    local fill = plaque:CreateTexture(nil, "ARTWORK", nil, 1)
    fill:SetTexture("Interface\\TargetingFrame\\UI-StatusBar")
    fill:SetPoint("TOPLEFT", track)
    fill:SetPoint("BOTTOMLEFT", track)
    local spark = plaque:CreateTexture(nil, "ARTWORK", nil, 2)
    spark:SetTexture(Media.Tex("spark"))
    spark:SetBlendMode("ADD")
    spark:SetSize(10, 16)
    spark:SetPoint("CENTER", fill, "RIGHT")
    side.track, side.fill, side.spark = track, fill, spark

    side.chase = Widgets.Text(plaque, 10, "gray")
    side.chase:SetPoint("TOPLEFT", track, "BOTTOMLEFT", 0, -5)
    side.best = Widgets.Text(plaque, 10, "white")
    side.best:SetPoint("TOPRIGHT", track, "BOTTOMRIGHT", 0, -5)
    side.bestHover = fullHover(plaque, side.best)
end

function Window:UpdateClock()
    local side, game = self.side, self.activeGame
    local seconds = side and game and game.RunClock and game:RunClock()
    if not seconds then
        if side and side.clockShown ~= false then side.clockShown = false; side.clock:Hide() end
        return
    end
    if side.clockShown == seconds then return end
    side.clockShown = seconds
    if seconds >= 3600 then
        side.clock:SetText(("%d:%02d:%02d"):format(math.floor(seconds / 3600), math.floor(seconds / 60) % 60, seconds % 60))
    else
        side.clock:SetText(("%d:%02d"):format(math.floor(seconds / 60), seconds % 60))
    end
    side.clock:Show()
end

-- Sets the chase bar to `share` (0 to 1), gold when `passed`.
function Window:SetChase(share, passed)
    local side = self.side
    local width = side.track:GetWidth() or 0
    if width <= 0 then width = SIDEBAR_W - 2 * (IN + 1) - 20 end
    local w = math.max(0, math.min(1, share or 0)) * width
    local c = passed and GOLD or CHASE
    side.fill:SetVertexColor(c[1], c[2], c[3])
    side.spark:SetVertexColor(c[1], c[2], c[3])
    side.fill:SetWidth(math.max(w, 0.1))
    side.fill:SetShown(w >= 1)
    side.spark:SetShown(w >= 1 and w < width - 1)
end

-- The table goes on under the sidebar: a column of wood on the window's ground, its grain running
-- down, from where the games' plate and tray stop (WOOD_SIDEBAR short of the ground's right edge,
-- at the field's edge) out to the metal border, the full height, the sidebar in its middle. It
-- lies over the field's right rail (5 and its lift 6, over the rails' 2-4), which it replaces.
function Window:BuildSidebarWood(bar)
    local Table = ns.Table
    local ground = self.ground
    local wood = self.chrome:CreateTexture(nil, "BACKGROUND", nil, 5)
    local _, lift = Table.Desk(wood, Table.WOOD_SIDEBAR, CONTENT_H, nil, "RIGHT")
    wood:SetPoint("TOPLEFT", ground, "TOPRIGHT", -Table.WOOD_SIDEBAR, 0)
    wood:SetPoint("BOTTOMRIGHT", ground, "BOTTOMRIGHT")
    -- where it butts against the plate, the rail and the tray: a dark seam
    local seam = self.chrome:CreateTexture(nil, "BACKGROUND", nil, 7)
    seam:SetColorTexture(0, 0, 0, 0.45)
    seam:SetPoint("TOPLEFT", wood, "TOPLEFT")
    seam:SetPoint("BOTTOMLEFT", wood, "BOTTOMLEFT")
    seam:SetWidth(1)
    Table.ShowWith(bar, wood, lift)
    Table.ShowWith(bar, seam)
    self:BuildDivider(bar, wood)
end

-- The character pane's divider: Forever's bronze bar (common-framedivider), drawn as the character
-- window draws it: 11 wide, the whole picture stretched down the pane so its arrowhead ends draw
-- out into long tapers, from just under the title band to the frame's foot, over the metal.
-- It runs down the wood's left edge, between the playfield and the sidebar; elsewhere a plain
-- bronze line.
local DIVIDER_ATLASES = { "common-framedivider-c60", "common-framedivider" }
function Window:BuildDivider(bar, wood)
    -- the wood runs the ground's height, 11 under the frame's top and 8 over its foot: the bar starts
    -- 30 down (just inside the title band's lower edge) and ends at the ground's foot
    local top, bottom = -19, 0
    -- on a frame of its own above everything in the window (the playfield, its menus and the
    -- sidebar), as the character window lifts its own
    local holder = CreateFrame("Frame", nil, self.top)
    holder:SetAllPoints()
    holder:SetFrameLevel(math.min(9000, self.top:GetFrameLevel() + 1000))
    local line = holder:CreateTexture(nil, "OVERLAY", nil, 7)
    -- centred on the wood's left edge, the playfield's right one, so it lies snug along the board
    local x = -math.floor(DIVIDER_W / 2)
    local atlas
    for _, name in ipairs(DIVIDER_ATLASES) do
        if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(name) then atlas = name; break end
    end
    if atlas then
        line:SetAtlas(atlas)
        line:SetPoint("TOPLEFT", wood, "TOPLEFT", x, top)
        line:SetPoint("BOTTOMLEFT", wood, "BOTTOMLEFT", x, bottom)
        line:SetWidth(DIVIDER_W)
    else
        line:SetColorTexture(BRONZE[1], BRONZE[2], BRONZE[3], 0.8)
        line:SetPoint("TOPLEFT", wood, "TOPLEFT", -1, top)
        line:SetPoint("BOTTOMLEFT", wood, "BOTTOMLEFT", -1, bottom)
        line:SetWidth(2)
    end
    ns.Table.ShowWith(bar, holder)
end

function Window:CreateSidebar()
    SIDEBAR_W = ns.Table.WOOD_SIDEBAR - SIDEBAR_IN_L - SIDEBAR_IN_R
    local bar = CreateFrame("Frame", nil, self.content)
    bar:SetSize(SIDEBAR_W, CONTENT_H)
    -- the content stops a rail short of the ground's right edge; the sidebar reaches on past it
    bar:SetPoint("TOPRIGHT", ns.Table.RAIL - SIDEBAR_IN_R, 0)
    self.sidebar = bar

    -- the inside-frame art's outer edge is see-through: the marble starts where its trim does,
    -- so no dark rim shows round the trim against the wood
    marbleSlab(bar)
    -- sunk in Peg'gul's board frame: the trim's shadow in over the marble, the trim over all
    pit(bar, "BACKGROUND", 1, SLAB_INSET)
    local trim = CreateFrame("Frame", nil, bar)
    trim:SetAllPoints()
    trim:SetFrameLevel(bar:GetFrameLevel() + 40)
    if not ns.Table.InsideFrame(trim, 0, 0, 0, 0) then Widgets.Rim(trim, bar) end
    self:BuildSidebarWood(bar)

    -- the game's name is the window's title, so the sidebar opens on the score
    local side = {}
    self.side = side
    self:CreatePlaque(bar, side)

    -- the ledger: what the run stands at, a name on the left and its value on the right
    side.stats = {}
    for i = 1, STAT_ROWS do
        local y = -(PLAQUE_TOP + PLAQUE_H + 8) - (i - 1) * STAT_H
        local stat = {
            stripe = bar:CreateTexture(nil, "BACKGROUND", nil, 2),
            name = Widgets.Text(bar, 10, "gray"),
            value = Widgets.Text(bar, 11, "blue"),
        }
        stat.stripe:SetPoint("TOPLEFT", IN + 1, y)
        stat.stripe:SetPoint("TOPRIGHT", -(IN + 1), y)
        stat.stripe:SetHeight(STAT_H - 2)
        stat.stripe:SetColorTexture(0, 0, 0, 0.35)
        stat.name:SetPoint("LEFT", stat.stripe, "LEFT", 6, 0)
        stat.value:SetPoint("RIGHT", stat.stripe, "RIGHT", -6, 0)
        side.stats[i] = stat
    end
    -- a game without a ledger has a line of its own words instead
    side.info = Widgets.Text(bar, 11, "blue")
    side.info:SetPoint("TOP", 0, -(PLAQUE_TOP + PLAQUE_H + 8))
    side.info:SetWidth(SIDEBAR_W - 2 * TEXT_IN)
    side.info:SetSpacing(2)

    -- the score lists hang from a frame set just below the ledger
    local lower = CreateFrame("Frame", nil, bar)
    lower:SetPoint("TOPLEFT", 0, -(PLAQUE_TOP + PLAQUE_H + 8))
    lower:SetPoint("TOPRIGHT", 0, -(PLAQUE_TOP + PLAQUE_H + 8))
    lower:SetHeight(200)
    side.lower = lower
    side.personalBanner = banner(lower, nil)
    side.panels = {}        -- a game that draws its own personal section gets a panel here
    side.personal = scoreRows(lower, -(BANNER_H + 6), PERSONAL_ROWS)
    side.personalEmpty = Widgets.LocalizedText(lower, 10, "gray", "NO_SCORES")
    side.personalEmpty:SetPoint("TOPLEFT", TEXT_IN, -(BANNER_H + 7))
    side.personalEmpty:SetWidth(SIDEBAR_W - 2 * TEXT_IN)
    side.personalEmpty:SetJustifyH("LEFT")

    -- the guild's records hang under however long the personal list is
    local guild = CreateFrame("Frame", nil, lower)
    guild:SetPoint("TOPLEFT", 0, -160)
    guild:SetPoint("TOPRIGHT", 0, -160)
    guild:SetHeight(BANNER_H + 6 + GUILD_ROWS * ROW_H)
    side.guildSection = guild
    banner(guild, "GUILD_SCORES").icon:SetTexture(GUILD_ICON)
    side.guild = scoreRows(guild, -(BANNER_H + 6), GUILD_ROWS, nil, true)
    side.guildEmpty = Widgets.Text(guild, 10, "gray")
    side.guildEmpty:SetPoint("TOPLEFT", TEXT_IN, -(BANNER_H + 7))
    side.guildEmpty:SetWidth(SIDEBAR_W - 2 * TEXT_IN)
    side.guildEmpty:SetJustifyH("LEFT")

    -- a game with guildGroups gets a subheader and three rows per group in place of the one list
    side.guildGroups = {}
    for i = 1, 2 do
        local headY = -(BANNER_H + 5) - (i - 1) * (SUB_H + GROUP_ROWS * GROUP_ROW_H)
        local group = {
            head = Widgets.Text(guild, 10, "gold"),
            rows = scoreRows(guild, headY - SUB_H, GROUP_ROWS, GROUP_ROW_H, true),
            empty = Widgets.Text(guild, 10, "gray"),
        }
        group.head:SetPoint("TOPLEFT", TEXT_IN, headY)
        group.empty:SetPoint("TOPLEFT", TEXT_IN, headY - SUB_H)
        group.empty:SetJustifyH("LEFT")
        side.guildGroups[i] = group
    end
end

-- Fills the ledger from `stats` ({ name, value } pairs), or shows `text` in
-- its place. Returns how far down the sidebar it reaches.
function Window:FillLedger(stats, text)
    local side = self.side
    local top = PLAQUE_TOP + PLAQUE_H + 8
    for i, stat in ipairs(side.stats) do
        local pair = stats and stats[i]
        if pair then
            stat.name:SetText(pair[1])
            stat.value:SetText(pair[2])
        end
        for _, part in pairs(stat) do part:SetShown(pair ~= nil) end
    end
    if stats then
        side.info:SetText("")
        return top + math.min(#stats, STAT_ROWS) * STAT_H
    end
    side.info:SetText(text or "")
    return top + ((text or "") ~= "" and side.info:GetStringHeight() or 0)
end

-- Sets the score lists below the ledger (which ends `ledgerBottom` down) and
-- the guild's list below the personal one (`personalHeight` tall). Returns how
-- many guild rows still fit.
function Window:PlaceSidebarLists(ledgerBottom, personalHeight)
    local side = self.side
    local listTop = math.ceil(ledgerBottom + 10)
    side.lower:ClearAllPoints()
    side.lower:SetPoint("TOPLEFT", 0, -listTop)
    side.lower:SetPoint("TOPRIGHT", 0, -listTop)
    local guildTop = math.floor(personalHeight + 10)
    side.guildSection:ClearAllPoints()
    side.guildSection:SetPoint("TOPLEFT", 0, -guildTop)
    side.guildSection:SetPoint("TOPRIGHT", 0, -guildTop)
    local room = self.sidebar:GetHeight() - listTop - guildTop - (BANNER_H + 6) - 10
    return math.max(0, math.min(GUILD_ROWS, math.floor(room / ROW_H)))
end

-- The game's own personal section, built once (a game opts in with BuildPersonal).
function Window:PersonalPanel(game)
    if not game.BuildPersonal then return nil end
    local side = self.side
    local panel = side.panels[game.id]
    if not panel then
        panel = CreateFrame("Frame", nil, side.lower)
        panel:SetPoint("TOPLEFT", 0, -BANNER_H)
        panel:SetPoint("TOPRIGHT", 0, -BANNER_H)
        panel:SetHeight(150)
        game:BuildPersonal(panel, SIDEBAR_W)
        side.panels[game.id] = panel
    end
    game:RefreshPersonal(panel)
    return panel
end

function Window:UpdateSidebar()
    local game = self.activeGame
    if not (game and self.side) or game.wide then return end      -- (a wide game has no sidebar)
    local side, info = self.side, game:Sidebar()
    self:UpdateClock()

    -- a game may word its own numbers (waves rather than points)
    side.scoreLabel:SetText((info.scoreLabel or L.SCORE):upper())
    side.score:SetText(info.scoreText or ns.FormatNumber(info.score or 0))
    side.scoreHover.full = not info.scoreText and ns.FullIfShort(info.score or 0) or nil
    side.scoreHover:SetWidth(math.max(20, side.score:GetStringWidth()))
    local best = (game.BestScore and game:BestScore() or Scores.Best(game.id, info.bucket)) or 0
    side.best:SetText(info.bestText or L.BEST:format(ns.FormatNumber(best)))
    side.bestHover.full = ns.FullIfShort(info.bestValue or (not info.bestText and best) or nil)
    side.bestHover:SetWidth(math.max(20, side.best:GetStringWidth()))

    -- the chase: a game's own share (medals won of all), else the score against the best
    local share, passed = info.progress, false
    if not share and best > 0 then
        share = (info.score or 0) / best
        passed = (info.score or 0) > best
    end
    self:SetChase(share or 0, passed or (share or 0) >= 1)
    side.chase:SetText(passed and ("|cff40ff40" .. L.NEW_RECORD .. "|r")
        or (share and ("%d%%"):format(math.floor(math.min(1, share) * 100)) or ""))
    local ledgerBottom = self:FillLedger(info.stats, info.info)

    local formatScore = game.FormatScore and function(score, entry) return game:FormatScore(score, entry, true) end
    local guildScore = formatScore
    local list = game.PersonalList and game:PersonalList() or Scores.List(game.id, info.bucket)

    local panel = self:PersonalPanel(game)
    for _, other in pairs(side.panels) do other:SetShown(other == panel) end
    side.personalBanner.title:SetText(L[game.personalTitleKey or "HIGHSCORES"])
    if SetPortraitTexture then SetPortraitTexture(side.personalBanner.icon, "player") end
    fillRows(side.personal, panel and {} or list, function(entry)
        if game.PersonalLabel then return game:PersonalLabel(entry) end
        return game.ScoreDetail and game:ScoreDetail(entry, true) or ""
    end, nil, formatScore, game.personalPlain)
    side.personalEmpty:SetShown(panel == nil and #list == 0)

    local personalHeight = panel and BANNER_H + (game.personalHeight or 150)
        or BANNER_H + 6 + math.max(1, math.min(PERSONAL_ROWS, #list)) * ROW_H
    local guildRows = self:PlaceSidebarLists(ledgerBottom, personalHeight)

    local sharing = ns.Guild.Sharing and ns.Guild.Sharing()
    local inGuild = IsInGuild()
    local function nameOf(entry)
        -- your own line: in your Wardrobe name colour while it is on, else gold
        if entry.own then return ns.Cosmetics.OwnName(entry.name) or ("|cffffd100" .. entry.name .. "|r") end
        local tier = ns.Guild.NameTier and ns.Guild.NameTier(entry.name)
        return tier and ns.Cosmetics.Colored(entry.name, tier) or entry.name
    end
    local groups = game.guildGroups
    local active = groups and sharing and inGuild
    if active then
        -- each group's top three, under its own subheader
        side.guildSection:SetHeight(BANNER_H + 5 + 2 * (SUB_H + GROUP_ROWS * GROUP_ROW_H))
        for i, view in ipairs(side.guildGroups) do
            local spec = groups[i]
            local records = spec and ns.Guild.Top(game.id, spec.bucket, GROUP_ROWS) or {}
            fillRows(view.rows, records, nameOf, nil, guildScore)
            view.head:SetText(spec and L[spec.titleKey] or "")
            view.head:SetShown(spec ~= nil)
            view.empty:SetText(spec and #records == 0 and L.NO_GUILD_SCORES or "")
        end
        fillRows(side.guild, {}, nameOf, 0, guildScore)
        side.guildEmpty:SetText("")
        return
    end
    side.guildSection:SetHeight(BANNER_H + 6 + GUILD_ROWS * ROW_H)
    for _, view in ipairs(side.guildGroups) do
        fillRows(view.rows, {}, nameOf, 0, guildScore)
        view.head:SetText("")
        view.empty:SetText("")
    end
    local records = (inGuild and sharing) and ns.Guild.Top(game.id, info.bucket, GUILD_ROWS) or {}
    fillRows(side.guild, records, nameOf, guildRows, guildScore)
    side.guildEmpty:SetText(not sharing and L.GUILD_SHARE_OFF or not inGuild and L.NO_GUILD
        or (#records == 0 and L.NO_GUILD_SCORES or ""))
end

-- Title band buttons and the flight plate ----------------------------------------------------

-- The scale option's definition, for the Scale button's menu.
local function scaleDefinition()
    for _, def in ipairs(ns.Settings.Definitions()) do
        if def.tbl == ns.db and def.key == "scale" then return def end
    end
end

function Window:CreateScaleButton()
    -- a magnifying glass (the search box's own) in place of the word
    local button = redButton(self.top, BAND_ICON_W, BAND_BUTTON_H)
    local glass = button.glyph:CreateTexture(nil, "OVERLAY")
    if Media.HasAtlas("communities-icon-searchmagnifyingglass") then
        glass:SetAtlas("communities-icon-searchmagnifyingglass")   -- 76px, where the search box's is 16
        glass.grey = true
        glass:SetDesaturated(true)
    else
        glass:SetTexture("Interface\\Common\\UI-Searchbox-Icon")
    end
    glass:SetSize(16, 16)
    glass:SetPoint("CENTER", 0, 0)
    glass:SetVertexColor(1, 0.82, 0)
    button:SetPoint("RIGHT", self.foldButton, "LEFT", -BAND_GAP, 0)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    local hasMenu = MenuUtil and MenuUtil.CreateContextMenu
    button:SetScript("OnClick", function(b, mouse)
        local def = scaleDefinition()
        if def and hasMenu then
            GameTooltip:Hide()
            MenuUtil.CreateContextMenu(b, function(_, root)
                ns.OptionsView.FillMenu(root, def, function(value)
                    def.tbl[def.key] = value
                    def.onChange(value)
                    if ns.OptionsView.rows then ns.OptionsView:Refresh() end
                end)
            end)
            return
        end
        -- no menu system: click for a step bigger, right-click for a step smaller
        local tenths = math.floor((ns.db.scale or 1.1) * 10 + 0.5) + (mouse == "RightButton" and -1 or 1)
        if tenths > 16 then tenths = 8 elseif tenths < 4 then tenths = 16 end
        ns.db.scale = tenths / 10
        self:ApplyScale()
        if b:IsMouseOver() then b:GetScript("OnEnter")(b) end
    end)
    button:SetScript("OnEnter", function(b)
        GameTooltip:SetOwner(b, "ANCHOR_BOTTOM")
        GameTooltip:SetText(L.SCALE_TIP:format(math.floor((ns.db.scale or 1.1) * 100 - 10 + 0.5)))
        GameTooltip:AddLine(hasMenu and L.SCALE_HINT_MENU or L.SCALE_HINT, 0.8, 0.8, 0.8)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", GameTooltip_Hide)
    -- the glass lights white under the mouse, as the buttons' words do
    button:HookScript("OnEnter", function() glass:SetVertexColor(1, 1, 1) end)
    button:HookScript("OnLeave", function() glass:SetVertexColor(1, 0.82, 0) end)
    button:Hide()
    self.scaleButton = button
    return button
end

function Window:CreateFooter()
    local top = self.top
    self:CreateFlightPlate()

    local scale = self:CreateScaleButton()

    local menu = redButton(top, 90, BAND_BUTTON_H, "MAIN_MENU", function() self:OpenHub() end, BAND_FONT)
    menu:SetPoint("LEFT", top, "TOPLEFT", INSET_SIDE + 2, -BUTTON_MID)
    self.gamesButton = menu

    -- in a game, Pause brings up its menu, and again carries on
    -- in a game, Pause (an icon) takes the menu's place, but for on the game's own menu (RefreshBand)
    local pause = redButton(top, BAND_ICON_W, BAND_BUTTON_H)
    pause:SetScript("OnClick", function()
        local game = self.activeGame
        if not game then return end
        if game.overlay and game.overlay.current == "pause" then
            if game.Resume then game:Resume() end
        elseif game.Pause then
            game:Pause({})
        end
    end)
    pause:SetPoint("LEFT", top, "TOPLEFT", INSET_SIDE + 2, -BUTTON_MID)
    -- the pause sign: two of the set's minus bars, stood on end
    for _, x in ipairs({ -2.5, 2.5 }) do
        local bar = pause.glyph:CreateTexture(nil, "ARTWORK")
        bar:SetSize(4, 10.5)
        bar:SetPoint("CENTER", x, 0)
        if not redMark(bar, "128-redbutton-minus", 36, 54, 92, 75) then bar:SetColorTexture(1, 0.82, 0, 1) end
    end
    pause:HookScript("OnEnter", function(b)
        GameTooltip:SetOwner(b, "ANCHOR_BOTTOM")
        GameTooltip:SetText(L.PAUSE)
        GameTooltip:Show()
    end)
    pause:HookScript("OnLeave", function() GameTooltip:Hide() end)
    pause:Hide()
    self.pauseButton = pause

    local fast = self:CreateFastButton()

    -- the drag strip is under these buttons, or it would take their clicks
    local level = self.dragArea:GetFrameLevel() + 5
    for _, button in ipairs({ menu, pause, scale, fast }) do button:SetFrameLevel(level) end
end

-- Beside Pause, for a game with game:FastState() (shown, can press, on) and game:SetFast(down):
-- a ">>" that hurries the board's moving pieces between shots while held. Kept in step by RefreshFast.
function Window:CreateFastButton()
    local fast = redButton(self.top, BAND_ICON_W, BAND_BUTTON_H, nil, nil, BAND_FONT)
    -- hurries only while held
    local function hold(down)
        local game = self.activeGame
        if game and game.SetFast then game:SetFast(down) end
        self:RefreshFast()
    end
    fast:HookScript("OnMouseDown", function(_, button) if button == "LeftButton" then hold(true) end end)
    fast:HookScript("OnMouseUp", function(_, button) if button == "LeftButton" then hold(false) end end)
    fast:HookScript("OnHide", function() hold(false) end)
    fast:SetPoint("LEFT", self.pauseButton, "RIGHT", BAND_GAP, 0)
    -- two of the set's down arrows, turned to point onward
    local drawn = true
    for _, x in ipairs({ -3.1, 3.1 }) do
        local arrow = fast.glyph:CreateTexture(nil, "ARTWORK")
        arrow:SetSize(6.2, 6.75)
        arrow:SetPoint("CENTER", x, 0)
        drawn = redMark(arrow, "128-redbutton-arrowdown", 40, 45, 88, 89) and drawn
    end
    if not drawn then fast:SetText(">>") end
    fast:SetScript("OnEnter", function(b)
        GameTooltip:SetOwner(b, "ANCHOR_BOTTOM")
        GameTooltip:SetText(L.FAST_FORWARD)
        GameTooltip:AddLine(L.FAST_FORWARD_TIP, 0.8, 0.8, 0.8, true)
        GameTooltip:Show()
    end)
    fast:SetScript("OnLeave", GameTooltip_Hide)
    fast:SetMotionScriptsWhileDisabled(true)
    fast:Hide()
    self.fastButton = fast
    return fast
end

function Window:RefreshFast()
    local fast, game = self.fastButton, self.activeGame
    local shown, can, on = false, false, false
    if game and game.FastState and self.pauseButton:IsShown() then shown, can, on = game:FastState() end
    if fast.shown ~= shown then fast.shown = shown; fast:SetShown(shown) end
    if not shown then return end
    -- while on it stays pressed in
    if fast.on ~= on then
        fast.on = on
        fast.SetHeld(on)
    end
    if fast.can ~= can then fast.can = can; fast:SetEnabled(can) end
end

-- A small plate below the window, shown only during flights.
function Window:CreateFlightPlate()
    local plate = CreateFrame("Frame", nil, self.frame)
    plate:SetHeight(30)
    plate:SetPoint("TOP", self.frame, "BOTTOM", 0, -6)
    local ground = plate:CreateTexture(nil, "BACKGROUND")
    ground:SetPoint("TOPLEFT", 3, -3)
    ground:SetPoint("BOTTOMRIGHT", -3, 3)
    ground:SetColorTexture(0, 0, 0, 0.85)
    ns.ApplyBorder(ns.NewBorder(plate), plate, "tooltip", 1, 0, nil, 1)
    local icon = plate:CreateTexture(nil, "ARTWORK")
    icon:SetTexture("Interface\\TaxiFrame\\UI-Taxi-Icon-Green")
    icon:SetSize(16, 16)
    icon:SetPoint("LEFT", 12, 0)
    self.flightText = Widgets.Text(plate, 12, "blue")
    self.flightText:SetPoint("LEFT", icon, "RIGHT", 6, 0)
    self.flightTime = Widgets.Text(plate, 12, "gold")
    self.flightTime:SetPoint("LEFT", self.flightText, "RIGHT", 12, 0)
    plate:Hide()
    self.flightPlate = plate
end

function Window:UpdateFlightInfo()
    local to, seconds, exact, estimated = Flight:Status()
    if not to or not ns.db.flightTime then
        self.flightPlate:Hide()
        return
    end
    self.flightText:SetText(to ~= "" and L.FLIGHT_TO:format(to) or L.IN_FLIGHT)
    if estimated then
        self.flightTime:SetText(L.FLIGHT_LEFT:format((exact and "" or "~") .. ns.FormatTime(seconds)))
    else
        self.flightTime:SetText(L.FLIGHT_MEASURING)
    end
    self.flightPlate:SetWidth(12 + 16 + 6 + self.flightText:GetStringWidth() + 12 + self.flightTime:GetStringWidth() + 16)
    self.flightPlate:Show()
end

-- The hub -------------------------------------------------------------------------------------

-- The main menu is the size of Peg'gul's window with its sidebar folded away. Its ground is the
-- Appearances window's stone with that window's bronze corner pieces, and in the middle, on a
-- board of the sidebar's marble in the group finder's inner frame, a column of the group
-- finder's category buttons: one per game, then Options. A game's button says what it is in
-- its tooltip, with your record; the taxi flag beside one marks the game flights open.

local HUB_BUTTON_W, HUB_BUTTON_H, HUB_GAP = 372, 52, 12
local BOX_PAD_X, BOX_PAD_Y = 30, 60        -- the board's margin round its buttons
local HUB_LABEL = 17

-- The menu's size: Peg'gul's window with the sidebar folded (its rails either side, its bar under
-- the field), else the plain folded window.
function Window:HubSize()
    local game = Arcade.games.pegcraft
    local pad, extra = game and game.sidePad or 0, game and ((game.barHeight or 0) + (game.fieldGrow or 0)) or 0
    return FRAME_W - GUTTER - SIDEBAR_SLOT + 2 * pad, FRAME_H + extra
end
local CORNER_SCALE = 0.8
local CORNER_IN = 3                        -- the corners' tuck in under the metal's inner edge
local TAXI_ICON = "Interface\\TaxiFrame\\UI-Taxi-Icon-Green"
-- each button's picture: the group finder's categories (Dungeons, Quests & Zones, Battlegrounds)
local HUB_ART = { pegcraft = "dungeons", gemwaves = "questing" }
local HUB_ART_DEFAULT, OPTIONS_ART = "custom-pve", "battlegrounds"

local hasAtlas = Media.HasAtlas

-- The stone: Forever's Appearances ground below its header strip, cut 1:1 from its middle to
-- `w` by `h`; elsewhere the Collections tile, repeated.
local STONE, STONE_HEADER = "collections-background-c60", 48
local function stone(tex, w, h)
    local info = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(STONE)
    if not info then
        if hasAtlas("collections-background-tile") then
            tex:SetAtlas("collections-background-tile")
            tex:SetHorizTile(true); tex:SetVertTile(true)
        else
            tex:SetColorTexture(0.09, 0.08, 0.07, 1)
        end
        return
    end
    local aw, ah = info.width, info.height - STONE_HEADER
    local cw, ch = math.min(w, aw), math.min(h, ah)
    local x0, y0 = (aw - cw) / 2, STONE_HEADER + (ah - ch) / 2
    local L, R, T, B = info.leftTexCoord, info.rightTexCoord, info.topTexCoord, info.bottomTexCoord
    local du, dv = (R - L) / info.width, (B - T) / info.height
    tex:SetTexture(info.file or info.filename)
    tex:SetTexCoord(L + x0 * du, L + (x0 + cw) * du, T + y0 * dv, T + (y0 + ch) * dv)
end
Widgets.Stone = stone

-- One of the Appearances window's bronze corner pieces (drawn for the top left), turned to `corner`.
local function cornerPiece(tex, corner)
    local info = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("collections-background-corner")
    if not info then return false end
    local L, R, T, B = info.leftTexCoord, info.rightTexCoord, info.topTexCoord, info.bottomTexCoord
    if corner:find("RIGHT") then L, R = R, L end
    if corner:find("BOTTOM") then T, B = B, T end
    tex:SetTexture(info.file or info.filename)
    tex:SetTexCoord(L, R, T, B)
    tex:SetSize(info.width * CORNER_SCALE, info.height * CORNER_SCALE)
    return true
end

-- A group finder category button, `art` its picture ("dungeons", ...): Forever's bronze cover
-- over it, lit under the mouse and pressed in on a click; elsewhere the plain cover and highlight.
-- `w`, `h`, `labelSize`: a smaller one than the hub's (a game's menu).
local function categoryButton(parent, art, onClick, w, h, labelSize)
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(w or HUB_BUTTON_W, h or HUB_BUTTON_H)
    button:RegisterForClicks("LeftButtonUp")
    local bronze = hasAtlas("groupfinder-button-cover-c60")
    -- the picture fills the cover's opening: its rim is about 7/418 of the width, 7/67 of the height
    local inX, inY = bronze and 5 or 3, bronze and 5 or 3
    local pic = button:CreateTexture(nil, "BACKGROUND")
    pic:SetPoint("TOPLEFT", inX, -inY)
    pic:SetPoint("BOTTOMRIGHT", -inX, inY)
    if hasAtlas("groupfinder-button-" .. art) then pic:SetAtlas("groupfinder-button-" .. art)
    else pic:SetColorTexture(0.12, 0.1, 0.08, 1) end
    local cover = button:CreateTexture(nil, "BORDER")
    cover:SetAllPoints()
    local up, down = bronze and "groupfinder-button-cover-c60" or "groupfinder-button-cover",
        bronze and "groupfinder-button-cover-down-c60" or "groupfinder-button-cover-down"
    if hasAtlas(up) then cover:SetAtlas(up) end
    -- lit under the mouse: the bright bronze rim the group finder shows, its label staying gold
    if hasAtlas(up) then
        button:SetHighlightAtlas(up, "ADD")
    elseif hasAtlas("groupfinder-button-highlight") then
        button:SetHighlightAtlas("groupfinder-button-highlight", "ADD")
    end
    button:SetScript("OnMouseDown", function() if hasAtlas(down) then cover:SetAtlas(down) end end)
    button:SetScript("OnMouseUp", function() if hasAtlas(up) then cover:SetAtlas(up) end end)
    button.label = Widgets.Text(button, labelSize or HUB_LABEL, "gold")
    button.label:SetPoint("LEFT", 16, 0)
    button:SetScript("OnClick", function()
        Widgets.Click("button")
        onClick()
    end)
    return button
end
Widgets.CategoryButton = categoryButton

-- A game's own menu wears the hub's dress: its board (the sidebar's marble, sunk, in the group
-- finder's inner frame), `w` by `h`, on `parent`. What goes on it stands well in from its edges.
function Widgets.MenuBoard(parent, w, h)
    local board = CreateFrame("Frame", nil, parent)
    board:SetSize(w, h)
    marbleSlab(board)
    pit(board, "BORDER", 0, SLAB_INSET)
    local rim = CreateFrame("Frame", nil, board)
    rim:SetAllPoints()
    rim:SetFrameLevel(board:GetFrameLevel() + 30)
    ns.Table.InsideFrame(rim, 0, 0, 0, 0)
    board.rim = rim
    return board
end

-- The same board laid under a page that keeps its own words and buttons (an end screen, which
-- moves them about as it plays): on the overlay just under `page`, shown with it. Call it straight
-- after AddPage, before anything is made on the page (the page is lifted over the board, and what
-- it holds takes its level from it). board.Fit(top, bottom, w): from `top` to `bottom` below the
-- page's top, `w` wide (368 by default, as the menus).
function Widgets.MenuBack(page)
    local holder = page:GetParent()
    local base = holder:GetFrameLevel()
    local board = Widgets.MenuBoard(holder, 368, 100)
    board:SetFrameLevel(base + 1)
    board.rim:SetFrameLevel(base + 2)
    page:SetFrameLevel(base + 3)
    page.back = board       -- (it fades in with the page)
    ns.Table.ShowWith(page, board)
    function board.Fit(top, bottom, w)
        board:ClearAllPoints()
        board:SetPoint("TOP", page, "TOP", 0, top)
        board:SetSize(w or 368, top - bottom)
    end
    return board
end

function Window:CreateHub()
    local Table = ns.Table
    local hub = CreateFrame("Frame", nil, self.top)
    hub:SetAllPoints(self.ground)
    hub:SetFrameLevel(self.top:GetFrameLevel() + 5)
    hub:Hide()
    self.hub = hub
    local hubW, hubH = self:HubSize()
    local groundW, groundH = hubW - 14, hubH - GROUND_TOP - GROUND_FOOT      -- the ground's size, as BuildFrame sets it

    -- the stone, on the window's ground under the metal, and a bronze piece in each corner below the band
    local slate = self.chrome:CreateTexture(nil, "BACKGROUND", nil, 1)
    slate:SetAllPoints(self.ground)
    stone(slate, groundW, groundH)
    Table.ShowWith(hub, slate)
    for _, corner in ipairs({ "TOPLEFT", "TOPRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT" }) do
        local piece = self.chrome:CreateTexture(nil, "ARTWORK")
        if cornerPiece(piece, corner) then
            local x = corner:find("LEFT") and CORNER_IN or -CORNER_IN
            local y = corner:find("TOP") and -(BAND_CLEAR - 2) or 0
            piece:SetPoint(corner, self.ground, corner, x, y)
            Table.ShowWith(hub, piece)
        else
            piece:Hide()
        end
    end

    -- the board: round its buttons with a wide margin, centred in the window
    local entries = {}
    for _, id in ipairs(Arcade.order) do entries[#entries + 1] = Arcade.games[id] end
    local count = #entries + 1
    local board = CreateFrame("Frame", nil, hub)
    board:SetSize(HUB_BUTTON_W + 2 * BOX_PAD_X, count * HUB_BUTTON_H + (count - 1) * HUB_GAP + 2 * BOX_PAD_Y)
    board:SetPoint("CENTER", hub, "CENTER", 0, 0)
    marbleSlab(board)
    pit(board, "BORDER", 0, SLAB_INSET)
    local rim = CreateFrame("Frame", nil, board)
    rim:SetAllPoints()
    rim:SetFrameLevel(board:GetFrameLevel() + 30)
    Table.InsideFrame(rim, 0, 0, 0, 0)

    local function place(button, i)
        button:SetPoint("TOP", board, "TOP", 0, -BOX_PAD_Y - (i - 1) * (HUB_BUTTON_H + HUB_GAP))
    end
    self.tiles = {}
    for i, game in ipairs(entries) do
        local button = categoryButton(board, HUB_ART[game.id] or HUB_ART_DEFAULT, function() self:OpenGame(game.id) end)
        place(button, i)
        Widgets.OnRefresh(function() button.label:SetText(L[game.nameKey]) end)
        button:HookScript("OnEnter", function(b)
            GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
            GameTooltip:SetText(L[game.nameKey])
            GameTooltip:AddLine(L[game.descKey], 1, 1, 1, true)
            if b.record then GameTooltip:AddLine(" "); GameTooltip:AddLine(b.record) end
            GameTooltip:Show()
        end)
        button:HookScript("OnLeave", GameTooltip_Hide)
        -- a taxi flag beside the game flights open (on its button, so it comes and goes with it)
        local flag = CreateFrame("Frame", nil, button)
        flag:SetSize(14, 14)
        flag:SetPoint("LEFT", button, "RIGHT", 3, 0)
        local taxi = flag:CreateTexture(nil, "OVERLAY")
        taxi:SetTexture(TAXI_ICON)
        taxi:SetAllPoints()
        flag:EnableMouse(true)
        flag:SetScript("OnEnter", function(f)
            GameTooltip:SetOwner(f, "ANCHOR_RIGHT")
            GameTooltip:SetText(L.HUB_FLIGHT_TAG)
            GameTooltip:Show()
        end)
        flag:SetScript("OnLeave", GameTooltip_Hide)
        button.flightFlag = flag
        button.game = game
        self.tiles[#self.tiles + 1] = button
    end
    local options = categoryButton(board, OPTIONS_ART, function() self:OpenOptions() end)
    place(options, count)
    Widgets.OnRefresh(function() options.label:SetText(L.OPTIONS) end)
    -- its buttons rise in one after another as it shows
    Widgets.Liven(board)
    self.hubBoard = board

    local version = C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(ADDON, "Version") or "?"
    self.versionText = Widgets.Text(hub, 10, "gray")
    self.versionText:SetPoint("BOTTOM", hub, "BOTTOM", 0, 12)
    Widgets.OnRefresh(function()
        local newer = ns.Version and ns.Version.available
        self.versionText:SetText(newer and L.VERSION_NEWER:format(version, newer) or L.VERSION:format(version))
    end)
end

-- "Best" on its own: the word without its number.
function ns.BestLabel()
    return (L.BEST:gsub("%s*%%s%s*", ""))
end

function Window:RefreshHub()
    if not self.tiles then return end
    local flights = ns.db and ns.db.flightGame
    for _, button in ipairs(self.tiles) do
        local game, label, value = button.game, nil, nil
        if game.BestParts then
            label, value = game:BestParts()
        else
            local best = game.BestScore and game:BestScore()
            if best and best > 0 then label, value = ns.BestLabel(), ns.FullNumber(best) end
        end
        -- the record, for the tooltip: the label in gold, then the figure
        local text = label and label ~= "" and ("|cffffd100" .. label .. "|r") or ""
        if value and value ~= "" then text = text ~= "" and (text .. "  " .. value) or value end
        button.record = text ~= "" and text or nil
        button.flightFlag:SetShown(flights == game.id)
    end
end

-- Moving between the hub, a game and the options ----------------------------------------------

function Window:LeaveGame()
    local game = self.activeGame
    if not game then return end
    game:Leave()
    game.container:Hide()
    self.activeGame = nil
end

-- Sizes the window for what is showing: the playfield alone with the sidebar
-- folded, the full width otherwise, and a taller one when a game asks for a
-- strip of its own under the playfield. The left edge stays where it is.
-- A game may ask for `fieldGrow` more height on the playfield itself (its container grows with it).
-- A game may also ask for `sidePad` more room either side of the playfield (Peg'gul's wood
-- rails): the window grows by it on both sides, and the gap to the sidebar becomes the same
-- margin the field has on its left (SIDE_RIM, the ground's own, plus the pad).
local SIDE_RIM = 7
function Window:ApplyFold()
    local frame = self.frame
    local game = self.activeGame
    -- `fieldGrow`: a game whose playfield itself is taller (GemWaves's wood plate above its map)
    local grow = game and game.fieldGrow or 0
    local extra = (game and game.barHeight or 0) + grow
    self.field:SetHeight(Arcade.FIELD_H + grow)
    if math.abs(frame:GetHeight() - (FRAME_H + extra)) > 0.5 then frame:SetHeight(FRAME_H + extra) end

    local pad = game and game.sidePad or 0
    local gap = pad > 0 and SIDE_RIM + pad or GUTTER
    -- `sideClear`: with the sidebar open, it (and the divider down its wood's edge) stands this much
    -- further out, so a game's tray running a little past the playfield stays clear of the divider
    if game and not (ns.db.sidebarFolded or game.wide) then gap = gap + (game.sideClear or 0) end
    self.content:SetPoint("TOPLEFT", INSET_SIDE + CONTENT_NUDGE + pad, -INSET_TOP)
    self.content:SetWidth(Arcade.FIELD_W + gap + SIDEBAR_SLOT)
    -- `wide`: a game whose playfield is this wide and takes the sidebar's room too (a Peg'gul
    -- duel's two boards); the sidebar and its fold are put away while it plays
    local wide = game and game.wide
    self.field:SetWidth(wide or Arcade.FIELD_W)

    local folded = game ~= nil and ns.db.sidebarFolded and true or false
    local width = (folded and (FRAME_W - GUTTER - SIDEBAR_SLOT) or (FRAME_W - GUTTER + gap)) + 2 * pad
    -- the main menu and the Options page: the size of Peg'gul's window with its sidebar folded
    if not game then
        local w, h = self:HubSize()
        width = w
        if math.abs(frame:GetHeight() - h) > 0.5 then frame:SetHeight(h) end
    end
    if wide then
        self.content:SetWidth(wide)
        width = wide + 2 * INSET_SIDE + 2 * pad
    end
    if Media.HasAtlas("RedButton-Expand") then
        local art = folded and "RedButton-Expand" or "RedButton-Condense"
        self.foldButton:SetNormalAtlas(art)
        self.foldButton:SetPushedAtlas(art .. "-pressed")
    else
        local arrow = folded and "Next" or "Prev"
        self.foldButton:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-" .. arrow .. "Page-Up")
        self.foldButton:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-" .. arrow .. "Page-Down")
    end
    self.foldButton:SetShown(game ~= nil and not wide)
    self.scaleButton:SetShown(game ~= nil)
    self.sidebar:SetShown(game ~= nil and not folded and not wide)
    self.sidebar:SetHeight(CONTENT_H + extra)
    self.content:SetHeight(CONTENT_H + extra)

    if math.abs((frame:GetWidth() or width) - width) < 0.5 then return end
    local left, topEdge = frame:GetLeft(), frame:GetTop()
    if left and topEdge then
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left, topEdge)
        ns.db.position = { "TOPLEFT", "BOTTOMLEFT", left, topEdge }
    end
    frame:SetWidth(width)
end

-- Which of the title band's buttons show on each screen (the main menu has Options on its board).
function Window:ShowButtons(games, pause)
    self.gamesButton:SetShown(games)
    self.pauseButton:SetShown(pause)
    self.bandAtMenu = nil
end

-- On a game's own menu page there is nothing to pause or hurry: the band shows Main Menu
-- in Pause's place (and >> goes with Pause, RefreshFast); back in play, Pause returns.
function Window:RefreshBand()
    local game = self.activeGame
    if not game then return end
    local overlay = game.overlay
    local atMenu = overlay and overlay.current == "menu" and overlay.frame:IsShown() or false
    if atMenu == self.bandAtMenu then return end
    self.gamesButton:SetShown(atMenu)
    self.pauseButton:SetShown(not atMenu)
    self.bandAtMenu = atMenu
end

-- A Peg'gul duel or Group Roll still being played keeps the window on it until it is over.
local function duelHolds()
    local AP = ns.PegCraft
    local duel, group = AP and AP.Duel, AP and AP.Group
    if group and group:Holds() then return "peggroup" end
    return duel and duel:Holds() and "pegduel"
end

function Window:OpenHub()
    if duelHolds() then return end
    self:LeaveGame()
    ns.OptionsView:Hide()
    local back = not self.hub:IsShown()
    self.hub:Show()
    -- the board settles in, as a game's menu does
    if back then Widgets.FadeIn(self.hubBoard, 0.045, 0, 8) end
    self.sidebar:Hide()
    self:ApplyFold()
    self:ShowButtons(false, false)
    self.title:SetText(L.MENU_TITLE)
    self:RefreshHub()
end

function Window:OpenGame(id)
    local held = duelHolds()
    if held and id ~= held then return end
    local game = Arcade.games[id]
    if not game then return self:OpenHub() end
    if self.activeGame == game then return end
    if self.activeGame then
        self.activeGame:Leave()
        self.activeGame.container:Hide()
    end
    if not game.container then
        local container = CreateFrame("Frame", nil, self.field)
        container:SetAllPoints()
        game.container = container
        if not ns.SafeCall("Build " .. id, game.Build, game, container) then return end
        Window.PassRightClicks(container)
    end
    self.hub:Hide()
    ns.OptionsView:Hide()
    game.container:Show()
    self.activeGame = game
    self:ApplyFold()
    self:ShowButtons(false, true)
    self.title:SetText(L[game.nameKey])
    game:Enter()
    self:UpdateSidebar()
end

function Window:OpenOptions()
    if duelHolds() then return end
    self.frame:Show()
    self:LeaveGame()
    self.hub:Hide()
    self.sidebar:Hide()
    self:ApplyFold()
    local fresh = not ns.OptionsView.view:IsShown()
    ns.OptionsView:Show()
    -- its panel settles in, as the main menu's board does coming back
    if fresh then Widgets.FadeIn(ns.OptionsView.panel, 0.045, 0, 8) end
    self:ShowButtons(true, false)
    self.title:SetText(L.OPTIONS)
end

-- Shows the window on the game chosen for flights.
function Window:OpenForFlight()
    local choice = ns.db.flightGame
    if choice == "off" or not self:Ensure() then return end
    self.frame:Show()
    if Arcade.games[choice] then self:OpenGame(choice) end
end

function Window:OnLanded()
    if self.frame and self.frame:IsShown() and self.activeGame then self.activeGame:Pause({ landed = true }) end
end

function Window:Toggle()
    self.frame:SetShown(not self.frame:IsShown())
end

function Window:ApplyScale()
    if self.frame then self.frame:SetScale(ns.db.scale) end
end

function Window:RestorePosition()
    local frame, saved = self.frame, ns.db.position
    frame:ClearAllPoints()
    if saved then
        frame:SetPoint(saved[1], UIParent, saved[2], saved[3], saved[4])
    else
        frame:SetPoint("CENTER", UIParent, "CENTER", 0, -40)
    end
end

function Window:OnUpdate(dt)
    if self.activeGame then self.activeGame:OnUpdate(dt) end
    self:RefreshBand()
    if self.fastButton then self:RefreshFast() end
    self.infoTimer = (self.infoTimer or 0) - dt
    if self.infoTimer <= 0 then
        self.infoTimer = 0.25
        self:UpdateFlightInfo()
    end
end
