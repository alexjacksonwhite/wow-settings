local _, ns = ...

-- The small kit of controls the window and both games are made from: text,
-- buttons, an action-bar button, a page-flipping overlay, the high score page
-- and the how-to-play guide.

local Media, L = ns.Media, ns.L

local Widgets = {}
ns.Widgets = Widgets

-- Texts that follow the language register a function that sets them; running
-- them all again refreshes every string at once.
local textSetters = {}

function Widgets.OnRefresh(setter)
    textSetters[#textSetters + 1] = setter
    setter()
end

function Widgets.RefreshAll()
    for _, setter in ipairs(textSetters) do setter() end
end

-- Text ---------------------------------------------------------------------

-- A hover over the font string `fs` that gives a shortened number in full, and takes the mouse only
-- while its number reads shortened. hover.Set(n, shortFrom) names the number (nil for none), or
-- `source()` returns the two when asked: for a number that moves, read only as it's hovered.
function Widgets.NumberHover(parent, fs, source)
    local hover = CreateFrame("Frame", nil, parent)
    hover:SetAllPoints(fs)
    hover:EnableMouse(source ~= nil)
    function hover.Set(n, shortFrom)
        hover.n, hover.shortFrom = n, shortFrom
        hover.text = nil
        local on = type(n) == "number" and math.abs(n) >= (shortFrom or 1e6)
        if hover.on ~= on then hover.on = on; hover:EnableMouse(on) end
    end
    -- or words of its own: "Thrall 1.23t - 4.5b Jaina" in full
    function hover.SetFull(text)
        hover.text = text
        hover.on = text ~= nil
        hover:EnableMouse(hover.on)
    end
    hover:SetScript("OnEnter", function(self)
        local n, from = self.n, self.shortFrom
        if source then n, from = source() end
        local whole = self.text or ns.FullIfShort(n, from)
        if not whole then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(whole, 1, 0.82, 0)
        GameTooltip:Show()
    end)
    hover:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return hover
end

function Widgets.Text(parent, size, color)
    local text = parent:CreateFontString(nil, "OVERLAY")
    text:SetFontObject(Media.Font(size, color))
    return text
end

function Widgets.LocalizedText(parent, size, color, key)
    local text = Widgets.Text(parent, size, color)
    Widgets.OnRefresh(function() text:SetText(L[key]) end)
    return text
end

function Widgets.PageTitle(page, key, y)
    local title = Widgets.Text(page, 28, "gold")
    title:SetPoint("TOP", 0, y or -60)
    if key then Widgets.OnRefresh(function() title:SetText(L[key]) end) end
    return title
end

-- A dark outline with a thin bronze line inside it, hugging `region`.
function Widgets.Rim(parent, region)
    local function outline(r, g, b, a, gap)
        -- each side runs between two corners of `region`, pushed out by `gap`
        local function side(c1, x1, y1, c2, x2, y2, horizontal)
            local line = parent:CreateTexture(nil, "OVERLAY")
            line:SetColorTexture(r, g, b, a)
            line:SetPoint(c1, region, c1, x1 * gap, y1 * gap)
            line:SetPoint(c2, region, c2, x2 * gap, y2 * gap)
            if horizontal then line:SetHeight(1) else line:SetWidth(1) end
        end
        side("TOPLEFT", -1, 1, "TOPRIGHT", 1, 1, true)
        side("BOTTOMLEFT", -1, -1, "BOTTOMRIGHT", 1, -1, true)
        side("TOPLEFT", -1, 1, "BOTTOMLEFT", -1, -1, false)
        side("TOPRIGHT", 1, 1, "BOTTOMRIGHT", 1, -1, false)
    end
    outline(0, 0, 0, 0.85, 2)
    outline(0.62, 0.47, 0.25, 0.75, 1)
end

-- Buttons and clicks -----------------------------------------------------------

-- The client's own menu sounds, so every press in every game sounds alike.
local CLICK_SOUNDS = {
    button = "IG_MAINMENU_OPTION",
    select = "U_CHAT_SCROLL_BUTTON",
    on = "IG_MAINMENU_OPTION_CHECKBOX_ON",
    off = "IG_MAINMENU_OPTION_CHECKBOX_OFF",
    close = "IG_MAINMENU_CLOSE",
}

function Widgets.Click(kind)
    if ns.db and ns.db.mute then return end
    local id = SOUNDKIT and SOUNDKIT[CLICK_SOUNDS[kind or "button"]]
    if id then PlaySound(id) end
end

-- The Game Menu's own gold-rimmed red button where the client has it, the
-- plain panel button elsewhere.
local BUTTON_TEMPLATE = "UIPanelButtonTemplate"
if C_XMLUtil and C_XMLUtil.GetTemplateInfo and C_XMLUtil.GetTemplateInfo("MainMenuFrameButtonTemplate") then
    BUTTON_TEMPLATE = "MainMenuFrameButtonTemplate"
end

function Widgets.Button(parent, width, height, key, onClick, fontSize)
    local button = CreateFrame("Button", nil, parent, BUTTON_TEMPLATE)
    button:SetSize(width or 200, height or 26)
    fontSize = fontSize or 12
    button:SetNormalFontObject(Media.Font(fontSize, "gold", ""))
    button:SetHighlightFontObject(Media.Font(fontSize, "white", ""))
    button:SetDisabledFontObject(Media.Font(fontSize, "gray", ""))
    if onClick then button:SetScript("OnClick", onClick) end
    button:SetScript("PostClick", function() Widgets.Click("button") end)
    if key then Widgets.OnRefresh(function() button:SetText(L[key]) end) end
    return button
end

-- Lays `buttons` out in a column, centred under `top` pixels from the parent's top.
function Widgets.Stack(parent, buttons, top, spacing)
    for i, button in ipairs(buttons) do
        button:ClearAllPoints()
        button:SetPoint("TOP", parent, "TOP", 0, top - (i - 1) * (spacing or 32))
    end
end

-- "Tip: ..." along the bottom of a game's menu: one of the strings `prefix`1, `prefix`2, ...
-- (as many as the locale has), a different one each
-- day; a left click shows the next one, wrapping round. opts.format(text) may colour it;
-- opts.hasTooltip(key) says whether a tip can be hovered, and opts.tooltip(key) then
-- fills GameTooltip for it.
-- Call .refresh() when the page shows.
function Widgets.DailyTip(parent, prefix, opts)
    local keys = {}
    while L[prefix .. (#keys + 1)] ~= prefix .. (#keys + 1) do keys[#keys + 1] = prefix .. (#keys + 1) end
    opts = opts or {}
    local skipped = 0
    local hit = CreateFrame("Frame", nil, parent)
    hit:EnableMouse(true)
    hit:SetScript("OnMouseUp", function(f, button)
        if button ~= "LeftButton" or #keys < 2 then return end
        skipped = skipped + 1
        Widgets.Click("select")
        f.refresh()
        if GameTooltip:GetOwner() == f then
            GameTooltip:Hide()
            if f:IsMouseOver() then f:GetScript("OnEnter")(f) end
        end
    end)
    hit:SetPoint("BOTTOM", parent, "BOTTOM", 0, 8)
    local text = Widgets.Text(hit, 12, "gray")
    text:SetPoint("CENTER")
    hit:SetScript("OnEnter", function(f)
        if not (opts.tooltip and opts.hasTooltip and opts.hasTooltip(f.key)) then return end
        GameTooltip:SetOwner(f, "ANCHOR_TOP")
        opts.tooltip(f.key)
        GameTooltip:Show()
    end)
    hit:SetScript("OnLeave", function() GameTooltip:Hide() end)
    hit.refresh = function()
        hit:SetShown(#keys > 0)
        if #keys == 0 then return end
        local day = math.floor((time or os.time)() / 86400)
        hit.key = keys[(day + skipped) % #keys + 1]
        local tip = L[hit.key] or ""
        if opts.format then tip = opts.format(tip) end
        local maxW = math.max(100, (parent:GetWidth() or 0) - 40)
        text:SetWidth(maxW)
        text:SetText(L.TIP_LINE:format(tip))
        hit:SetSize(math.min(text:GetStringWidth(), maxW) + 8, text:GetStringHeight() + 6)
    end
    return hit
end

-- A "< label >" picker made of the client's pager arrows. onStep(-1 or 1).
function Widgets.Cycler(parent, width, onStep)
    local picker = CreateFrame("Frame", nil, parent)
    picker:SetSize(width, 26)
    for _, side in ipairs({ { "LEFT", -1, "Prev" }, { "RIGHT", 1, "Next" } }) do
        local arrow = CreateFrame("Button", nil, picker)
        arrow:SetSize(26, 26)
        arrow:SetPoint(side[1])
        arrow:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-" .. side[3] .. "Page-Up")
        arrow:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-" .. side[3] .. "Page-Down")
        arrow:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
        arrow:SetScript("OnClick", function()
            Widgets.Click("select")
            onStep(side[2])
        end)
    end
    picker.label = Widgets.Text(picker, 13, "white")
    picker.label:SetPoint("CENTER")
    return picker
end

-- The entry `dir` places after `current` in `list`, wrapping round.
function Widgets.Cycle(list, current, dir)
    local at = 1
    for i, value in ipairs(list) do
        if value == current then at = i end
    end
    return list[(at - 1 + dir) % #list + 1]
end

-- Action-bar buttons ---------------------------------------------------------------
-- The client's action button art: an empty slot, the icon cut to the frame's
-- rounded square, the bronze frame, and hover and press lights. Older clients
-- get the classic quickslot art instead.

local ACTION = "UI-HUD-ActionBar-IconFrame"

Widgets.HasAtlas = Media.HasAtlas

-- Dresses `button` (an icon square of `size`); with `icon`, it also gets button.icon.
-- Widgets.ActionFilled(button, filled) then switches between the slot and the icon.
function Widgets.ActionArt(button, size, icon)
    local modern = Widgets.HasAtlas(ACTION)
    local wide = size * 46 / 45

    button.slotArt = button:CreateTexture(nil, "BACKGROUND", nil, -1)
    if modern then
        button.slotArt:SetAtlas(ACTION .. "-Slot")
        button.slotArt:SetSize(size * 64 / 45, size * 62 / 45)
        button.slotArt:SetPoint("CENTER")
    else
        button.slotArt:SetTexture("Interface\\Buttons\\UI-Quickslot")
        button.slotArt:SetSize(size * 1.83, size * 1.83)
        button.slotArt:SetPoint("CENTER", 0, -1)
    end

    if icon then
        button.icon = button:CreateTexture(nil, "ARTWORK")
        button.icon:SetAllPoints()
        button.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        if modern and button.CreateMaskTexture then
            local mask = button:CreateMaskTexture()
            -- the mask's shape fills only 45 of its 64 pixels, so it is drawn larger than the icon
            mask:SetAtlas(ACTION .. "-Mask")
            mask:SetSize(size * 64 / 45, size * 64 / 45)
            mask:SetPoint("CENTER", button.icon)
            button.icon:AddMaskTexture(mask)
        end
    end

    button.frameArt = button:CreateTexture(nil, "OVERLAY", nil, -1)
    if modern then
        button.frameArt:SetAtlas(ACTION)
        ns.Media.Bronze(button.frameArt)     -- retail's frame is silver
        button.frameArt:SetPoint("TOPLEFT")
        button.frameArt:SetSize(wide, size)
    else
        button.frameArt:SetTexture("Interface\\Buttons\\UI-Quickslot2")
        button.frameArt:SetSize(size * 1.83, size * 1.83)
        button.frameArt:SetPoint("CENTER", 0, -1)
    end

    if button.SetHighlightTexture then
        local light = button:CreateTexture(nil, "HIGHLIGHT")
        if modern then
            light:SetAtlas(ACTION .. "-Mouseover")
            light:SetPoint("TOPLEFT")
            light:SetSize(wide, size)
        else
            light:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
            light:SetBlendMode("ADD")
            light:SetAllPoints()
        end
        button.highlightArt = light
    end
    if modern and button.SetPushedTexture then
        local pressed = button:CreateTexture(nil, "OVERLAY", nil, 1)
        pressed:SetAtlas(ACTION .. "-Down")
        pressed:SetPoint("TOPLEFT")
        pressed:SetSize(wide, size)
        button:SetPushedTexture(pressed)
    end
    return button
end

function Widgets.ActionFilled(button, filled)
    button.slotArt:SetShown(not filled)
    button.frameArt:SetShown(filled)
    if button.icon then button.icon:SetShown(filled) end
    if button.highlightArt then button.highlightArt:SetAlpha(filled and 1 or 0) end
end

-- A game menu's small way to a page: an action button of `size` with `icon`, the word `key` under
-- it (gold, white under the mouse), the tooltip `tipKey` if given.
function Widgets.IconTile(parent, size, icon, key, onClick, tipKey)
    local tile = CreateFrame("Button", nil, parent)
    tile:SetSize(size, size)
    Widgets.ActionArt(tile, size, icon)
    tile.icon:SetTexture(icon)
    Widgets.ActionFilled(tile, true)
    local label = Widgets.Text(tile, 11, "gold")
    label:SetPoint("TOP", tile, "BOTTOM", 0, -5)
    Widgets.OnRefresh(function() label:SetText(L[key]) end)
    tile.label = label
    tile:SetScript("OnClick", function()
        Widgets.Click("button")
        onClick()
    end)
    tile:SetScript("OnEnter", function(f)
        label:SetFontObject(Media.Font(11, "white"))
        if not tipKey then return end
        GameTooltip:SetOwner(f, "ANCHOR_RIGHT")
        GameTooltip:SetText(L[key])
        GameTooltip:AddLine(L[tipKey], 1, 1, 1, true)
        GameTooltip:Show()
    end)
    tile:SetScript("OnLeave", function()
        label:SetFontObject(Media.Font(11, "gold"))
        GameTooltip:Hide()
    end)
    return tile
end

-- Lays `tiles` out in a row centred on `parent`, their middles `step` apart, `y` from its top.
function Widgets.TileRow(parent, tiles, y, step)
    for i, tile in ipairs(tiles) do
        tile:ClearAllPoints()
        tile:SetPoint("TOP", parent, "TOP", (i - (#tiles + 1) / 2) * step, y)
    end
end

-- A menu board's heading: the game's name in gold, over Peg'gul's bronze trim.
function Widgets.MenuHeading(board, key, y)
    local title = Widgets.Text(board, 26, "gold")
    title:SetPoint("TOP", board, "TOP", 0, y or -22)
    Widgets.OnRefresh(function() title:SetText(L[key]) end)
    local under = CreateFrame("Frame", nil, board)
    under:SetSize(board:GetWidth() - 100, 1)
    under:SetPoint("TOP", title, "BOTTOM", 0, -6)
    ns.Table.Trim(board, under, "ARTWORK", 0, 0)
    board.headingTrim = under
    return title, under
end

-- Life for a menu board (opt-in, per board: any frame of buttons). As it shows, its buttons and
-- tiles rise into place one after another (opts.cascade = false leaves them still), and with
-- opts.glint a glint runs once along its heading's trim; under the mouse an icon tile's art lifts
-- a touch and sinks when pressed. opts.sheen (one big button on the board) catches a slow sheen
-- now and then: once every sheenMin to sheenMax seconds at random while the board shows.
Widgets.LIVE = { delay = 0.03, step = 0.0175, span = 0.2, rise = 6, dur = 0.11, lift = 2, liftRate = 18,
    sheenMin = 20, sheenMax = 45, sheenFor = 0.9, sheenAlpha = 0.22, glintFor = 0.35 }

local function SavePoints(region)
    local pts = {}
    for i = 1, region:GetNumPoints() do pts[i] = { region:GetPoint(i) } end
    return pts
end
local function Shift(region, pts, dy, dx)
    region:ClearAllPoints()
    for _, p in ipairs(pts) do region:SetPoint(p[1], p[2], p[3], p[4] + (dx or 0), p[5] + dy) end
end
local function Ease(q) q = 1 - q; return 1 - q * q * q end

-- `frame` (a tab's or a page's contents, just shown) fades in over `secs`, sliding in from `dx`
-- pixels to the side (and rising `dy` pixels into place).
function Widgets.FadeIn(frame, secs, dx, dy)
    local drive = frame.fadeDriver
    if not drive then
        drive = CreateFrame("Frame", nil, frame)
        frame.fadeDriver = drive
        -- hidden partway: back in place and at full light
        frame:HookScript("OnHide", function()
            if drive.pts then Shift(frame, drive.pts, 0, 0); drive.pts = nil end
            drive:SetScript("OnUpdate", nil)
            frame:SetAlpha(1)
        end)
    end
    if drive.pts then Shift(frame, drive.pts, 0, 0) end
    local pts, t = SavePoints(frame), 0
    drive.pts = pts
    frame:SetAlpha(0)
    drive:SetScript("OnUpdate", function(f, dt)
        t = t + dt
        local q = math.min(1, t / secs)
        frame:SetAlpha(q)
        Shift(frame, pts, -(dy or 0) * (1 - Ease(q)), (dx or 0) * (1 - Ease(q)))
        if q >= 1 then f.pts = nil; f:SetScript("OnUpdate", nil) end
    end)
end

function Widgets.Liven(board, opts)
    opts = opts or {}
    local C = Widgets.LIVE
    local live = CreateFrame("Frame", nil, board)
    live:SetAllPoints()
    live:SetFrameLevel(board:GetFrameLevel() + 25)
    local tiles, sheens = {}, {}
    for _, child in ipairs({ board:GetChildren() }) do
        if child.icon and child.frameArt and child.label then
            -- an icon tile: its art (not its label) lifts under the mouse
            local t = { tile = child, lift = 0, want = 0, arts = {} }
            for _, art in ipairs({ child.slotArt, child.icon, child.frameArt, child.highlightArt, child.GetPushedTexture and child:GetPushedTexture() or nil }) do
                if art then t.arts[#t.arts + 1] = { art, SavePoints(art) } end
            end
            child:HookScript("OnEnter", function() t.want = C.lift end)
            child:HookScript("OnLeave", function() t.want = 0 end)
            child:HookScript("OnMouseDown", function() t.want = -1 end)
            child:HookScript("OnMouseUp", function() t.want = child:IsMouseOver() and C.lift or 0 end)
            tiles[#tiles + 1] = t
        elseif child == opts.sheen then
            -- a big button: a soft band of light crosses its picture, cut to its opening
            local clip = CreateFrame("Frame", nil, child)
            clip:SetPoint("TOPLEFT", 5, -5)
            clip:SetPoint("BOTTOMRIGHT", -5, 5)
            clip:SetClipsChildren(true)
            local band = clip:CreateTexture(nil, "OVERLAY")
            band:SetTexture(Media.Tex("glow"))
            band:SetBlendMode("ADD")
            band:SetVertexColor(1, 0.9, 0.7)
            band:SetRotation(0.35)
            band:Hide()
            sheens[#sheens + 1] = { button = child, clip = clip, band = band }
        end
    end
    -- the next sheen: a while off, at random
    local function NextSheen(sh) sh.t = -(C.sheenMin + math.random() * (C.sheenMax - C.sheenMin)) end
    for _, sh in ipairs(sheens) do NextSheen(sh) end
    local glint
    if board.headingTrim and opts.glint then
        glint = live:CreateTexture(nil, "OVERLAY")
        glint:SetTexture("Interface\\Cooldown\\star4")
        glint:SetBlendMode("ADD")
        glint:SetVertexColor(1, 0.85, 0.5)
        glint:Hide()
    end

    local entering, items, hidden
    board:HookScript("OnShow", function()
        live.t = 0
        if glint then glint:Hide() end
        for _, sh in ipairs(sheens) do NextSheen(sh); sh.band:Hide() end
        if opts.cascade == false then return end
        -- (dark from the first frame; who shows and where is known only after the page's refresh)
        hidden = {}
        for _, child in ipairs({ board:GetChildren() }) do
            if child ~= live and child:IsObjectType("Button") then
                child:SetAlpha(0)
                hidden[#hidden + 1] = child
            end
        end
        entering, items = true, nil
    end)
    local function EndEntrance()
        for _, it in ipairs(items or {}) do Shift(it.region, it.pts, 0) end
        for _, child in ipairs(hidden or {}) do child:SetAlpha(1) end
        entering, items, hidden = nil, nil, nil
    end
    board:HookScript("OnHide", function() if entering then EndEntrance() end end)

    live:SetScript("OnUpdate", function(_, dt)
        local t = (live.t or 0) + dt
        live.t = t
        if entering then
            if not items then
                items = {}
                for _, child in ipairs(hidden) do
                    if child:IsShown() and child:GetNumPoints() > 0 then
                        items[#items + 1] = { region = child, pts = SavePoints(child), top = child:GetTop() or 0, left = child:GetLeft() or 0 }
                    end
                end
                table.sort(items, function(a, b)
                    if math.abs(a.top - b.top) > 2 then return a.top > b.top end
                    return a.left < b.left
                end)
                local step = math.min(C.step, C.span / math.max(1, #items))
                for i, it in ipairs(items) do it.at = C.delay + (i - 1) * step end
            end
            local done = true
            for _, it in ipairs(items) do
                local q = math.max(0, math.min(1, (t - it.at) / C.dur))
                if q < 1 then done = false end
                it.region:SetAlpha(q)
                Shift(it.region, it.pts, -C.rise * (1 - Ease(q)))
            end
            if done then EndEntrance() end
        end
        -- the heading's glint, once, left to right along the trim
        if glint then
            local q = (t - 0.075) / C.glintFor
            if q > 0 and q < 1 then
                local trim = board.headingTrim
                local w = trim:GetWidth() or 0
                glint:ClearAllPoints()
                glint:SetPoint("CENTER", trim, "LEFT", w * Ease(q), 0)
                local a = math.sin(q * math.pi)
                glint:SetSize(6 + 10 * a, 6 + 10 * a)
                glint:SetRotation(q * 2)
                glint:SetAlpha(a * 0.9)
                if not glint:IsShown() then glint:Show() end
            elseif q >= 1 and glint:IsShown() then
                glint:Hide()
            end
        end
        for _, tl in ipairs(tiles) do
            if tl.lift ~= tl.want then
                local d = tl.want - tl.lift
                tl.lift = math.abs(d) < 0.05 and tl.want or tl.lift + d * math.min(1, dt * C.liftRate)
                for _, a in ipairs(tl.arts) do Shift(a[1], a[2], tl.lift) end
            end
        end
        for _, sh in ipairs(sheens) do
            sh.t = sh.t + dt
            local q = sh.t / C.sheenFor
            if q >= 1 then NextSheen(sh); sh.band:Hide()
            elseif q > 0 and sh.button:IsEnabled() then
                local w, h = sh.clip:GetWidth() or 0, sh.clip:GetHeight() or 0
                sh.band:SetSize(h * 1.4, h * 3)
                sh.band:ClearAllPoints()
                sh.band:SetPoint("CENTER", sh.clip, "LEFT", -h + (w + 2 * h) * q, 0)
                sh.band:SetAlpha(C.sheenAlpha * math.sin(q * math.pi))
                if not sh.band:IsShown() then sh.band:Show() end
            end
        end
    end)
    return live
end

-- The dark plate behind a bar of buttons, with a bronze line fading in along its top.
function Widgets.BarPlate(frame, plain)
    local plate = frame:CreateTexture(nil, "BACKGROUND", nil, -8)
    plate:SetAllPoints()
    plate:SetColorTexture(0.02, 0.02, 0.025, 0.92)
    if plain then return plate end

    -- a one-pixel strip along the top edge between two of its anchor points
    local function strip(fromPoint, toPoint)
        local t = frame:CreateTexture(nil, "BORDER")
        t:SetHeight(1)
        t:SetColorTexture(1, 1, 1, 1)
        t:SetPoint("TOPLEFT", frame, fromPoint)
        t:SetPoint("TOPRIGHT", frame, toPoint)
        return t
    end
    if CreateColor then
        local dim, bright = CreateColor(0.62, 0.47, 0.25, 0.15), CreateColor(0.86, 0.66, 0.3, 0.9)
        local first, second = strip("TOPLEFT", "TOP"), strip("TOP", "TOPRIGHT")
        local okFirst = pcall(first.SetGradient, first, "HORIZONTAL", dim, bright)
        local okSecond = pcall(second.SetGradient, second, "HORIZONTAL", bright, dim)
        if okFirst and okSecond then return plate end
        first:Hide(); second:Hide()
    end
    strip("TOPLEFT", "TOPRIGHT"):SetColorTexture(0.62, 0.47, 0.25, 0.8)
    return plate
end

-- Overlay ----------------------------------------------------------------------
-- A dimmed layer over a game's playfield that shows one named page at a time.
-- A game may ask for gentler changes on its overlay (each in seconds, all off by default):
--   swap: a page shown fades in (rising `rise` pixels into place) unless it says otherwise;
--   dimIn: the dim comes up over the play instead of snapping on;
--   release: a page let go fades away (as page.fadeOut) unless it says otherwise.

local Overlay = {}
Overlay.__index = Overlay

function Widgets.NewOverlay(parent)
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetAllPoints()
    frame:SetFrameLevel(parent:GetFrameLevel() + 300)      -- above however many layers a game stacks
    frame:EnableMouse(true)
    local dim = frame:CreateTexture(nil, "BACKGROUND")
    dim:SetAllPoints()
    dim:SetColorTexture(0.01, 0.01, 0.03, 0.88)
    -- runs the fade-out of a page let go gently (page.fadeOut)
    local fader = CreateFrame("Frame", nil, frame)
    return setmetatable({ frame = frame, pages = {}, dim = dim, fader = fader }, Overlay)
end

-- A page that asks to be let go gently (page.fadeOut = seconds; page.onLeave() as it goes):
-- hidden, the whole overlay fades away while the game goes on under it; for another page,
-- that page fades in. Its buttons take no clicks while it goes.
local function FadeOut(self, page) return page.fadeOut or (page.fadeOut == nil and self.release) or nil end

local function Leaving(self, name)
    local page = self.current and self.pages[self.current]
    if not (page and FadeOut(self, page) and self.current ~= name and self.frame:IsShown()) then return end
    if page.onLeave then page.onLeave() end
    return page
end

local function StopFade(self)
    if self.dimming then
        self.dimming = nil
        self.fader:SetScript("OnUpdate", nil)
        self.frame:SetAlpha(1)
    end
    if not self.fading then return end
    self.fader:SetScript("OnUpdate", nil)
    for _, child in ipairs(self.fading) do child:EnableMouse(true) end
    self.fading = nil
    self.frame:SetAlpha(1)
    self.frame:EnableMouse(true)
end

function Overlay:AddPage(name)
    local page = CreateFrame("Frame", nil, self.frame)
    page:SetAllPoints()
    page:Hide()
    self.pages[name] = page
    return page
end

function Overlay:Show(name, data)
    local left = Leaving(self, name)
    local fresh = not self.frame:IsShown() or self.fading
    StopFade(self)
    for pageName, page in pairs(self.pages) do page:SetShown(pageName == name) end
    self.current, self.data = name, data
    local page = self.pages[name]
    -- a page that fails to fill still comes up, and Show's hooks still run (a game puts its own
    -- pieces away under the menus there): the error is reported, not left to stop Show halfway
    if page.refresh then
        local ok, err = pcall(page.refresh, data)
        if not ok then geterrorhandler()(err) end
    end
    self.frame:Show()
    -- a page may ask for a quick fade-in (page.fadeIn = seconds); one after a page let go
    -- gently fades in as long as that one took to go
    local fadeIn = page.fadeIn
    if fadeIn == nil and left then fadeIn = FadeOut(self, left) end
    if fadeIn == nil then fadeIn = self.swap end
    -- the dim comes up over the play (a page that plays its own entrance sets fadeIn = false)
    if fresh and self.dimIn and page.fadeIn ~= false then
        local frame, seconds, t = self.frame, self.dimIn, 0
        self.dimming = true
        frame:SetAlpha(0)
        self.fader:SetScript("OnUpdate", function(_, dt)
            t = t + dt
            if t < seconds then frame:SetAlpha(t / seconds) return end
            StopFade(self)
        end)
    end
    if fadeIn then
        local t, rise = 0, self.rise or 0
        page:SetAlpha(0)
        if page.back then page.back:SetAlpha(0) end
        page:SetScript("OnUpdate", function(f, dt)
            t = t + dt
            local q = math.min(1, t / fadeIn)
            f:SetAlpha(q)
            if f.back then f.back:SetAlpha(q) end
            if rise > 0 then
                local dy = rise * (1 - q) * (1 - q)
                f:ClearAllPoints()
                f:SetPoint("TOPLEFT", 0, -dy)
                f:SetPoint("BOTTOMRIGHT", 0, -dy)
            end
            if q >= 1 then f:SetScript("OnUpdate", nil) end
        end)
    elseif self.swap then
        -- (in place and at full light, however a fade it was hidden in left it)
        page:SetScript("OnUpdate", nil)
        page:SetAlpha(1)
        if page.back then page.back:SetAlpha(1) end
        page:ClearAllPoints()
        page:SetAllPoints()
    end
end

function Overlay:Refresh()
    local page = self.current and self.pages[self.current]
    if page and page.refresh then page.refresh(self.data) end
end

function Overlay:Hide()
    local left = Leaving(self)
    StopFade(self)
    self.current = nil
    if not left then self.frame:Hide() return end
    local frame, seconds, t = self.frame, FadeOut(self, left), 0
    self.fading = {}
    frame:EnableMouse(false)
    for _, child in ipairs({ left, left:GetChildren() }) do
        if child:IsMouseEnabled() then
            child:EnableMouse(false)
            self.fading[#self.fading + 1] = child
        end
    end
    self.fader:SetScript("OnUpdate", function(_, dt)
        t = t + dt
        if t < seconds then frame:SetAlpha(1 - t / seconds) return end
        StopFade(self)
        frame:Hide()
    end)
end

-- High scores page ---------------------------------------------------------------
-- opts: gameId; buckets (a list, or nil for one list); bucketName(bucket);
-- detail(entry); formatScore(score, entry); headers { score, detail, date };
-- onBack.

local COLUMN_WIDTH = 330

function Widgets.ScoresPage(overlay, width, opts)
    local page = overlay:AddPage("scores")
    local title = Widgets.PageTitle(page, "HIGHSCORES", -30)
    page.bucket = opts.buckets and opts.buckets[1] or "default"

    local top, picker = -80, nil
    if opts.buckets then
        picker = Widgets.Cycler(page, 200, function(dir)
            page.bucket = Widgets.Cycle(opts.buckets, page.bucket, dir)
            page.refresh()
        end)
        picker:SetPoint("TOP", title, "BOTTOM", 0, -8)
        top = -112
    end

    -- the four columns, as offsets from the page's left edge
    local left = (width - COLUMN_WIDTH) / 2
    local RANK, SCORE, DETAIL, WHEN = left + 26, left + 140, left + 160, left + 262
    local function place(text, anchor, x, y)
        text:SetPoint(anchor, page, "TOPLEFT", x, y)
        return text
    end

    if opts.headers then
        for i, spec in ipairs({ { "TOPRIGHT", SCORE }, { "TOPLEFT", DETAIL }, { "TOPLEFT", WHEN } }) do
            place(Widgets.Text(page, 11, "gray"), spec[1], spec[2], top):SetText(opts.headers[i])
        end
        top = top - 20
    end

    local rows = {}
    for i = 1, ns.Scores.MAX do
        local y = top - (i - 1) * 20
        rows[i] = {
            rank = place(Widgets.Text(page, 12, "gray"), "TOPRIGHT", RANK, y),
            score = place(Widgets.Text(page, 13, "gold"), "TOPRIGHT", SCORE, y),
            detail = place(Widgets.Text(page, 12, "white"), "TOPLEFT", DETAIL, y),
            date = place(Widgets.Text(page, 11, "gray"), "TOPLEFT", WHEN, y),
        }
    end
    local empty = Widgets.Text(page, 12, "gray")
    empty:SetPoint("TOP", 0, top - 40)
    empty:SetWidth(width - 60)

    local back = Widgets.Button(page, 200, 26, "BACK", opts.onBack)
    back:SetPoint("TOP", 0, top - ns.Scores.MAX * 20 - 28)

    page.refresh = function(data)
        if data and data.bucket then page.bucket = data.bucket end
        if picker then picker.label:SetText(opts.bucketName(page.bucket)) end
        local list = ns.Scores.List(opts.gameId, page.bucket)
        for i, row in ipairs(rows) do
            local entry = list[i]
            if entry then
                row.rank:SetText(i .. ".")
                row.score:SetText(opts.formatScore and opts.formatScore(entry.score, entry) or ns.FormatNumber(entry.score))
                row.detail:SetText(opts.detail and opts.detail(entry) or "")
                row.date:SetText(date(L.DATE_FORMAT, entry.time))
            end
            for _, text in pairs(row) do text:SetShown(entry ~= nil) end
        end
        empty:SetText(#list == 0 and L.NO_SCORES or "")
    end
    return page
end

-- Guide ----------------------------------------------------------------------------

local RULES_PAGE_BYTES = 900      -- about how much text a rules page holds

-- The guide's first pages: the game's rules, grouped by paragraph so each page
-- fits, then its controls one to a line. Built on each look.
function Widgets.HowToPlay(rulesKey, controlsKey)
    return function()
        local pages, current = {}, nil
        for paragraph in (L[rulesKey] .. "\n\n"):gmatch("(.-)\n\n") do
            if current and #current + #paragraph <= RULES_PAGE_BYTES then
                current = current .. "\n\n" .. paragraph
            else
                if current then pages[#pages + 1] = { L.HOW_TO_PLAY, current } end
                current = paragraph
            end
        end
        if current then pages[#pages + 1] = { L.HOW_TO_PLAY, current } end
        if controlsKey then pages[#pages + 1] = { L.CONTROLS, (L[controlsKey]:gsub("%s+·%s+", "\n")) } end
        return pages
    end
end

-- A paged guide. `sources` are locale keys (each with a matching KEY_TITLE) or
-- functions returning a list of { title, text } pages (Widgets.HowToPlay). A page
-- with a `draw` (holder, width) gets a frame under its text, built on first look.
function Widgets.GuidePage(overlay, width, titleKey, sources, onBack)
    local page = overlay:AddPage("guide")
    local title = Widgets.PageTitle(page, titleKey, -22)
    local at, entries, holders = 1, {}, {}

    local function gather()
        local list = {}
        for _, source in ipairs(sources) do
            if type(source) == "function" then
                for _, entry in ipairs(source()) do list[#list + 1] = entry end
            else
                list[#list + 1] = { L[source .. "_TITLE"], L[source] }
            end
        end
        return list
    end

    local pager = Widgets.Cycler(page, 260, function(dir)
        at = (at - 1 + dir) % #entries + 1
        page.refresh()
    end)
    pager:SetPoint("TOP", title, "BOTTOM", 0, -6)

    local head = Widgets.Text(page, 22, "gold")
    head:SetPoint("TOPLEFT", 26, -92)
    head:SetWidth(width - 52)
    head:SetJustifyH("LEFT")

    local body = Widgets.Text(page, 11, "white")
    body:SetPoint("TOPLEFT", 26, -92)
    body:SetWidth(width - 52)
    body:SetJustifyH("LEFT")
    body:SetJustifyV("TOP")
    body:SetSpacing(2)

    Widgets.Button(page, 200, 26, "BACK", onBack):SetPoint("BOTTOM", 0, 18)

    page.refresh = function()
        entries = gather()
        if at > #entries then at = 1 end
        local entry = entries[at]
        pager.label:SetText(("%s  (%d/%d)"):format(entry[1], at, #entries))
        -- an entry with a `head` shows it large above its text
        head:SetText(entry.head or "")
        body:SetPoint("TOPLEFT", 26, entry.head and -126 or -92)
        body:SetText(entry[2] or "")
        for _, h in pairs(holders) do h:Hide() end
        if entry.draw then
            local h = holders[entry.draw]
            if not h then
                h = CreateFrame("Frame", nil, page)
                h:SetPoint("TOPLEFT", body, "BOTTOMLEFT", 0, -10)
                h:SetSize(width - 52, 1)
                entry.draw(h, width - 52)
                holders[entry.draw] = h
            end
            h:Show()
        end
    end
    return page
end
