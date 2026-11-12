local _, addon_data = ...
local config = addon_data.config
local S = addon_data.settings
local SKINS, SKIN_ORDER = S.SKINS, S.SKIN_ORDER
local HookDragSaving = S.HookDragSaving
local SafeAtlas = addon_data.swing.SafeAtlas
local shared = config.shared
local ui = config.ui
local ApplySoon, AttachTip, BRONZE_RIM, BarFace = shared.ApplySoon, shared.AttachTip, shared.BRONZE_RIM, shared.BarFace
local BigText, BuildBandsPage, BuildCastbarPage, BuildFontsPage = shared.BigText, shared.BuildBandsPage, shared.BuildCastbarPage, shared.BuildFontsPage
local BuildProfilesPage, BuildSwingPage, CenterTitle, DropdownText = shared.BuildProfilesPage, shared.BuildSwingPage, shared.CenterTitle, shared.DropdownText
local FinishLayouts, Hairline, HasAtlas, Imprint = shared.FinishLayouts, shared.Hairline, shared.HasAtlas, shared.Imprint
local InkFont, LIST_BAR_ATLAS, NAV_W, NewCheckbox = shared.InkFont, shared.LIST_BAR_ATLAS, shared.NAV_W, shared.NewCheckbox
local NewRedBar, PAGE_RIGHT_MARGIN, STYLE_PICK_H = shared.NewRedBar, shared.PAGE_RIGHT_MARGIN, shared.STYLE_PICK_H
local Sound, SpellbookBackdrop, StyleInUse, widgets = shared.Sound, shared.SpellbookBackdrop, shared.StyleInUse, shared.widgets

-- The window itself, its menu and style picker, and the AddOns list entry.

--------------------------------------------------------------------------
-- Panel
--------------------------------------------------------------------------

-- The spellbook page art, stretched under everything in area.
-- The window itself: Blizzard's portrait frame template, its
-- title and the class portrait.
-- The class icon in the template's own portrait, so it wears Blizzard's
-- ring (part of the corner border art), as the spellbook does. The
-- template masks it round.
local function ClassPortrait()
    local p = ui.panel.PortraitContainer and ui.panel.PortraitContainer.portrait
    if not p then return end
    local _, class = UnitClass("player")
    local coords = CLASS_ICON_TCOORDS and class and CLASS_ICON_TCOORDS[class]
    if coords then
        p:SetTexture("Interface\\TargetingFrame\\UI-Classes-Circles")
        p:SetTexCoord(coords[1], coords[2], coords[3], coords[4])
    else
        p:SetTexture("Interface\\Icons\\Ability_Hunter_RunningShot")
    end
end

local function CreateWindow()
    local gname = "AppelSwingsForeverConfig"
    ui.panel = CreateFrame("Frame", gname, UIParent, "PortraitFrameTemplate")
    ui.panel:SetSize(700, 470)
    ui.panel:SetPoint("CENTER")
    ui.panel:SetMovable(true)
    ui.panel:EnableMouse(true)
    ui.panel:RegisterForDrag("LeftButton")
    ui.panel:SetScript("OnDragStart", ui.panel.StartMoving)
    ui.panel:SetScript("OnDragStop", ui.panel.StopMovingOrSizing)
    ui.panel:SetFrameStrata("DIALOG")
    ui.panel:SetFrameLevel(100)
    ui.panel:SetToplevel(true)
    ui.panel:Hide()
    tinsert(UISpecialFrames, gname)
    -- The template's X goes through the game's window manager, which is
    -- locked in combat, so the click did nothing then. Hide it directly.
    if ui.panel.CloseButton then
        ui.panel.CloseButton:SetScript("OnClick", function() ui.panel:Hide() end)
    end

    do
        -- Character panel brown in place of the grey stone, if the art exists.
        if ui.panel.Bg and SafeAtlas(ui.panel.Bg, "UI-Character-Info-General-BG") then
            ui.panel.Bg:SetHorizTile(false)
            ui.panel.Bg:SetVertTile(false)
            -- A touch lighter: a faint additive copy of the same art.
            local lift = ui.panel:CreateTexture(nil, "BACKGROUND", nil, -5)
            lift:SetAllPoints(ui.panel.Bg)
            lift:SetAtlas("UI-Character-Info-General-BG")
            lift:SetBlendMode("ADD")
            lift:SetAlpha(0.35)
        end
        if ui.panel.TitleContainer and ui.panel.TitleContainer.TitleText then
            ui.panel.TitleContainer.TitleText:SetText("AppelSwingsForever")
            -- From where the portrait ends, 70 in.
            CenterTitle(ui.panel, 70)
            -- The outer metal border a shade darker than Blizzard's own.
            if ui.panel.NineSlice then
                for _, r in ipairs({ ui.panel.NineSlice:GetRegions() }) do
                    if r.SetVertexColor then r:SetVertexColor(0.8, 0.8, 0.8) end
                end
            end
        end
        ClassPortrait()
    end
end

-- The top of the menu, under the portrait: the Style picker (Blizzard's
-- dropdown, showing the style in use, or "Custom" after Random; a pick resets
-- every setting to that style's defaults, after a warning) with the Random
-- dice beside it.
local DICE_W = 26
local function AddStylePicker(db, top, NAV_LEVEL)
    local styleCtrl = CreateFrame("DropdownButton", nil, ui.panel, "WowStyle1DropdownTemplate")
    styleCtrl:SetWidth(NAV_W - 6 - DICE_W - 4)
    BarFace(styleCtrl)
    DropdownText(styleCtrl)
    if styleCtrl.SetDefaultText then styleCtrl:SetDefaultText("Custom") end
    styleCtrl:SetupMenu(function(_, root)
        for _, key in ipairs(SKIN_ORDER) do
            root:CreateRadio(SKINS[key].label,
                function() return not db.appel_look and StyleInUse() == key end,
                function()
                    StaticPopup_Show("APPELSWINGSFOREVER_SET_STYLE", SKINS[key].label, nil, key)
                end)
        end
        root:CreateRadio("Äppel", function() return db.appel_look == true end,
            function() StaticPopup_Show("APPELSWINGSFOREVER_SET_STYLE", SKINS.aeppel.label, nil, "aeppel") end)
    end)
    widgets[#widgets + 1] = { kind = "dropdown", frame = styleCtrl }
    styleCtrl:SetFrameLevel(NAV_LEVEL)
    styleCtrl:SetPoint("TOPLEFT", 13, top)
    AttachTip(styleCtrl, "Style", "Resets everything to one style's default settings: "
        .. "looks, sizes, text, which bars are shown and where they sit. Click to choose; "
        .. "you are warned first. For one bar's look only, use its Bar style.")
    -- Random: a die beside the picker; rolls again on every click, no
    -- confirmation (a saved profile is the undo).
    local randomBtn = NewRedBar(ui.panel, "", DICE_W, STYLE_PICK_H, true)
    randomBtn:SetPoint("LEFT", styleCtrl, "RIGHT", 4, 0)
    do
        local host = randomBtn.bar or randomBtn
        local die = host:CreateTexture(nil, "OVERLAY", nil, 7)
        die:SetTexture("Interface\\Buttons\\UI-GroupLoot-Dice-Up")
        die:SetSize(18, 18)
        die:SetPoint("CENTER", randomBtn, "CENTER", 0, 0)
    end
    randomBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    -- Right-click: which parts a roll changes, all on by default.
    randomBtn:SetScript("OnClick", function(self, button)
        if button ~= "RightButton" then config.RandomLook() return end
        if not (MenuUtil and MenuUtil.CreateContextMenu) then return end
        MenuUtil.CreateContextMenu(self, function(_, root)
            root:CreateTitle("Randomize")
            for _, p in ipairs(config.RANDOM_PARTS) do
                root:CreateCheckbox(p.name,
                    function() return not (db.random_off and db.random_off[p.key]) end,
                    function()
                        db.random_off = db.random_off or {}
                        db.random_off[p.key] = (not db.random_off[p.key]) or nil
                        if next(db.random_off) == nil then db.random_off = nil end
                    end)
            end
        end)
    end)
    randomBtn:SetFrameLevel(NAV_LEVEL)
    AttachTip(randomBtn, "Random look",
        "Gives every bar, the castbar and the range check one random look, the "
            .. "same on all: Bar style, Border style, Behind bar, texture, border "
            .. "colour and font, and how dark and see-through the background is. "
            .. "Fill colours too, when ticked in the right-click menu. "
            .. "Click again to roll again."
            .. "\n\n|cFF33D94DRight-click: choose what a roll changes.|r")
end

-- The foot of the menu, bottom up: Edit mode, the Profiles entry (made with
-- the others, placed here), Lock frames and Live preview.
-- Edit mode's bottom, from the window's: level with the Copy / Paste /
-- Share row (the page's bottom, 12 up, and their 10 inside it).
-- The menu's text: the game's gold (white on the open entry), at a size
-- that sits with the options' text on the page.
local NAV_FONT_SIZE = 14
local function NavFont(fs, open)
    fs:SetFontObject(open and "GameFontHighlight" or "GameFontNormal")
    local path, _, flags = fs:GetFont()
    if path then pcall(fs.SetFont, fs, path, NAV_FONT_SIZE, flags) end
end

local FOOT_EDIT_H, FOOT_Y = 32, 12 + 10
-- A menu entry's height (Profiles, in the foot, is one too).
local NAV_ENTRY_H = 35
local FOOT_H = FOOT_Y + FOOT_EDIT_H + 6 + NAV_ENTRY_H + 8 + 19 + 4 + 19 + 12
local function AddMenuFoot(db, NAV_LEVEL, profilesBtn)
    -- Edit mode: one bar as wide as the menu entries, lit while on.
    -- Left-click turns it on or off; right-click offers Undo and Revert all.
    local edit = NewRedBar(ui.panel, "Edit mode", NAV_W - 6, FOOT_EDIT_H, true)
    BigText(edit)
    -- Green while on: red read like an error.
    edit.litTint = { 0.35, 0.9, 0.4 }
    edit:SetPoint("BOTTOMLEFT", 13, FOOT_Y)
    edit:SetFrameLevel(NAV_LEVEL)
    edit:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    edit:SetScript("OnClick", function(self, button)
        local em = addon_data.editmode
        if button == "RightButton" then
            if em then em.EditMenu(self) end
            return
        end
        local on = db.edit_off == true
        Sound(on)
        config.SetEditMode(on)
    end)
    AttachTip(edit, "Edit mode", "While this window is open: click a bar on screen to open "
        .. "its page, drag it to move it, arrow keys nudge it (Shift: 10). Grid and "
        .. "snapping follow Blizzard's Edit Mode."
        .. "\n\n|cFF33D94DRight-click: Undo, Revert all.|r")
    if addon_data.editmode then addon_data.editmode.SetMenu(edit) end

    if profilesBtn then
        profilesBtn:ClearAllPoints()
        profilesBtn:SetPoint("BOTTOMLEFT", edit, "TOPLEFT", 0, 6)
    end

    -- Lock frames, one toggle for every frame at once.
    local lock = NewCheckbox(ui.panel)
    lock:SetFrameLevel(NAV_LEVEL)
    -- In from the menu's left edge, clear of the ornate line's corner.
    lock:SetPoint("BOTTOMLEFT", 18, FOOT_Y + FOOT_EDIT_H + 6 + NAV_ENTRY_H + 8)
    lock.text = lock:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    lock.text:SetPoint("LEFT", lock, "RIGHT", 4, 0)
    NavFont(lock.text)
    lock.text:SetText("Lock frames")
    lock:SetChecked(db.locked and true or false)
    lock:SetScript("OnClick", function(self)
        local on = self:GetChecked() and true or false
        Sound(on)
        db.locked = on
        config.ApplySettings()
    end)
    AttachTip(lock, "Lock frames", "Stops every bar from being dragged.")
    widgets[#widgets + 1] = { kind = "check", frame = lock, get = function() return db.locked end }

    -- Live preview, over Lock frames: idle swing bars fill over and over
    -- while this window is open (edit mode's loop too). Saved as
    -- preview_off, so nil is on.
    local live = NewCheckbox(ui.panel)
    live:SetFrameLevel(NAV_LEVEL)
    live:SetPoint("BOTTOMLEFT", lock, "TOPLEFT", 0, 4)
    live.text = live:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    live.text:SetPoint("LEFT", live, "RIGHT", 4, 0)
    NavFont(live.text)
    live.text:SetText("Live preview")
    live:SetChecked(not db.preview_off)
    live:SetScript("OnClick", function(self)
        local on = self:GetChecked() and true or false
        Sound(on)
        db.preview_off = (not on) or nil
        addon_data.swing.loopOff = not on
    end)
    -- A faint light behind the two boxes, as behind the page's options;
    -- dimmer, the menu being darker.
    local glow = lock:CreateTexture(nil, "BACKGROUND")
    glow:SetTexture("Interface\\AddOns\\AppelSwingsForever\\Images\\SoftPanel")
    glow:SetVertexColor(1, 1, 1, 0.07)
    if glow.SetTextureSliceMargins then pcall(glow.SetTextureSliceMargins, glow, 24, 24, 24, 24) end
    glow:SetPoint("TOPLEFT", live, "TOPLEFT", -16, 14)
    glow:SetPoint("BOTTOMRIGHT", lock, "BOTTOMLEFT", NAV_W - 10, -14)
    AttachTip(live, "Live preview", "While this window is open, idle swing bars fill "
        .. "over and over so their look can be seen moving. Untick to keep them still.")
    widgets[#widgets + 1] = { kind = "check", frame = live, get = function() return not db.preview_off end }
end

    -- The client loads texture files in the background as they come on
    -- screen, which would flash the window black before its art. So it opens
    -- invisible and is revealed once every visible texture reports loaded,
    -- capped so it can never hang. Without IsObjectLoaded it waits one frame.
local function RevealWhenLoaded()
    local art = {}
    local function Collect(f)
        for _, r in ipairs({ f:GetRegions() }) do
            if r.IsObjectType and r:IsObjectType("Texture") then art[#art + 1] = r end
        end
        for _, c in ipairs({ f:GetChildren() }) do Collect(c) end
    end
    Collect(ui.panel)
    local REVEAL_CAP = 0.25
    local waited = 0
    local function ArtReady()
        for i = 1, #art do
            local t = art[i]
            if t.IsObjectLoaded and t:IsVisible() and not t:IsObjectLoaded() then
                return false
            end
        end
        return true
    end
    local function Reveal(self, elapsed)
        waited = waited + elapsed
        if waited >= REVEAL_CAP or ArtReady() then
            self:SetScript("OnUpdate", nil)
            self:SetAlpha(1)
        end
    end
    ui.panel:HookScript("OnShow", function(self)
        waited = 0
        self:SetAlpha(0)
        self:SetScript("OnUpdate", Reveal)
    end)
end

local function BuildPanel()
    local db = config.DB()
    wipe(widgets)

    CreateWindow()

    -- The menu column on the left, the options page on the right. Under the
    -- portrait: the Style heading and picker, then the entries under their
    -- headings.
    local NAV_TOP = -74
    local STYLE_TOP = NAV_TOP
    local TOP = STYLE_TOP - STYLE_PICK_H - 6
    -- The pages start just under the title bar, on the parchment.
    local PAGE_TOP = -32

    -- The menu: a darker page inside the ornate line.
    local navBox = CreateFrame("Frame", nil, ui.panel)
    -- Up to just under the title bar, so the portrait sits on it too.
    navBox:SetPoint("TOPLEFT", 8, -24)
    navBox:SetPoint("BOTTOMLEFT", 8, 8)
    navBox:SetWidth(NAV_W + 4)
    navBox:SetFrameLevel(ui.panel:GetFrameLevel() + 1)
    -- The menu stands apart from the page: the same parchment, shaded
    -- darker, inside the ornate line.
    SpellbookBackdrop(ui.panel, navBox, 0.7)
    Imprint(navBox)
    -- Everything in the menu is drawn above the imprint.
    local NAV_LEVEL = navBox:GetFrameLevel() + 2
    -- The portrait over the menu, and the border with its ring over that.
    local pc, ns = ui.panel.PortraitContainer, ui.panel.NineSlice
    if pc then
        pc:SetFrameLevel(math.max(pc:GetFrameLevel(), NAV_LEVEL + 10))
        if ns and ns:GetFrameLevel() <= pc:GetFrameLevel() then ns:SetFrameLevel(pc:GetFrameLevel() + 1) end
        -- The title and close button stay above the border.
        local top = ns and ns:GetFrameLevel() or pc:GetFrameLevel()
        for _, f in ipairs({ ui.panel.TitleContainer, ui.panel.CloseButton }) do
            if f and f:GetFrameLevel() <= top then f:SetFrameLevel(top + 1) end
        end
    end

    -- The space between the menu's entries (more before a new group).
    local NAV_SPACE, NAV_GROUP_GAP = 3, 8

    -- gap: a new group starts here. foot: placed at the menu's foot
    -- (AddMenuFoot) instead of in the list. icon: beside the name.
    local sections = {
        { key = "ranged",   label = "Ranged", icon = "INV_Weapon_Bow_07" },
        { key = "mh",       label = "Melee", also = "oh", icon = "INV_Sword_04" },
        { key = "castbar",  label = "Castbar", icon = "Spell_Nature_Lightning" },
        { key = "bands",    label = "Range check", gap = true, icon = "INV_Misc_Spyglass_02" },
        { key = "mob",      label = "Enemy swing", icon = "Ability_Warrior_Challange" },
        { key = "power",    label = "Power bar", icon = "Spell_Holy_MagicalSentry" },
        { key = "health",   label = "Health bar", icon = "Spell_Holy_Heal" },
        { key = "fonts",    label = "Fonts &\nPosition", gap = true, height = 46, icon = "INV_Misc_Note_01" },
        { key = "profiles", label = "Profiles", foot = true, icon = "INV_Misc_Book_09" },
    }
    -- Whether each entry's bar is shown (a hidden bar's entry is dimmed).
    local function BarDot(a, b)
        return {
            get = function() return not db.bars[a].hidden or (b ~= nil and not db.bars[b].hidden) end,
            set = function(on)
                db.bars[a].hidden = not on
                if b then db.bars[b].hidden = not on end
            end,
        }
    end
    local dots = {
        ranged = BarDot("ranged"), mh = BarDot("mh", "oh"), mob = BarDot("mob"),
        power = BarDot("power"), health = BarDot("health"),
        castbar = { get = function() return not db.use_blizzard_castbar end,
            set = function(on) db.use_blizzard_castbar = not on end },
        bands = { get = function() return db.bands.enabled and true or false end,
            set = function(on) db.bands.enabled = on end },
    }
    -- Repainted on every change of a setting, so ticking a bar on or off on
    -- its page shows in the menu at once.
    local navPaints = {}
    config.applyHooks[#config.applyHooks + 1] = function()
        for _, paint in ipairs(navPaints) do paint() end
    end
    -- The next entry's top, going down the list.
    local navY = TOP - 4

    ui.panel.pages = {}
    ui.panel.navButtons = {}

    local function Select(key)
        for k, pg in pairs(ui.panel.pages) do
            pg:SetShown(k == key)
        end
        for k, btn in pairs(ui.panel.navButtons) do
            -- The open section's bar glows and its text turns white.
            local open = k == key or btn.also == key
            btn.sel:SetShown(open)
            NavFont(btn.text, open)
            btn.text:SetJustifyH("LEFT")
            -- A new font puts the text back to full strength.
            if btn.dim then btn.dim() end
            if open then btn.tab = key end
        end
        local d = config.DB()
        d.last_section = key
        -- A page that changed things only refreshed itself (the Fonts page):
        -- the others catch up once, here.
        if config.panelStale then config.RefreshPanel() end
        -- In edit mode the open page's bar lights up on screen.
        if addon_data.editmode then addon_data.editmode.Highlight(key) end
    end
    config.SelectSection = Select

    -- Behind the whole options area: the spellbook's page.
    local optionsArea = CreateFrame("Frame", nil, ui.panel)
    -- Up to just under the window's title bar, so the page title sits on
    -- the parchment.
    optionsArea:SetPoint("TOPLEFT", 10 + NAV_W + 4, -24)
    optionsArea:SetPoint("BOTTOMRIGHT", -6, 6)
    optionsArea:SetFrameLevel(ui.panel:GetFrameLevel() + 1)
    SpellbookBackdrop(ui.panel, optionsArea, nil, true)

    for i = 1, #sections do
        local sec = sections[i]

        -- A menu entry with tabs (Melee) has one page per tab.
        for _, key in ipairs({ sec.key, sec.also }) do
            local page = CreateFrame("Frame", nil, ui.panel)
            -- Above the background.
            page:SetFrameLevel(ui.panel:GetFrameLevel() + 3)
            page:SetPoint("TOPLEFT", 10 + NAV_W + 10, PAGE_TOP)
            page:SetPoint("BOTTOMRIGHT", -PAGE_RIGHT_MARGIN, 12)
            page:Hide()
            ui.panel.pages[key] = page

            if key == "bands" then
                BuildBandsPage(page)
            elseif key == "profiles" then
                BuildProfilesPage(page)
            elseif key == "castbar" then
                BuildCastbarPage(page)
            elseif key == "fonts" then
                BuildFontsPage(page)
            else
                BuildSwingPage(page, key, sec.label)
            end
        end

        local btn = CreateFrame("Button", nil, ui.panel)
        btn:SetSize(NAV_W - 6, sec.height or NAV_ENTRY_H)
        if not sec.foot then
            if sec.gap then navY = navY - NAV_GROUP_GAP end
            btn:SetPoint("TOPLEFT", 13, navY)
            navY = navY - btn:GetHeight() - NAV_SPACE
        end
        btn:SetFrameLevel(NAV_LEVEL)

        -- The character panel's category bar. Hover adds a faint glow; the
        -- open page keeps a stronger one.
        local LIST_BAR = LIST_BAR_ATLAS
        btn.box = btn:CreateTexture(nil, "BACKGROUND")
        btn.box:SetAllPoints()
        local barred = SafeAtlas(btn.box, LIST_BAR)
        if not barred then btn.box:SetColorTexture(0.08, 0.06, 0.04, 1) end

        -- The open section's bar glows gold: a gold copy of the bar added on
        -- top, and its text turns white (the others stay gold).
        btn.sel = btn:CreateTexture(nil, "ARTWORK")
        btn.sel:SetAllPoints()
        if barred then
            btn.sel:SetAtlas(LIST_BAR)
            btn.sel:SetBlendMode("ADD")
            btn.sel:SetVertexColor(1, 0.75, 0.2)
            btn.sel:SetAlpha(0.9)
        else
            btn.sel:SetColorTexture(1, 0.82, 0, 0.35)
        end
        btn.sel:Hide()

        btn.hl = btn:CreateTexture(nil, "HIGHLIGHT")
        btn.hl:SetAllPoints()
        if barred then
            btn.hl:SetAtlas(LIST_BAR)
            btn.hl:SetBlendMode("ADD")
            btn.hl:SetAlpha(0.3)
        else
            btn.hl:SetColorTexture(1, 1, 1, 0.1)
        end

        -- A small game icon in a dark edge, then the name.
        local edge = btn:CreateTexture(nil, "OVERLAY", nil, 0)
        edge:SetSize(18, 18)
        edge:SetPoint("LEFT", 6, 0)
        edge:SetColorTexture(0, 0, 0, 0.8)
        local icon = btn:CreateTexture(nil, "OVERLAY", nil, 1)
        icon:SetPoint("TOPLEFT", edge, "TOPLEFT", 1, -1)
        icon:SetPoint("BOTTOMRIGHT", edge, "BOTTOMRIGHT", -1, 1)
        icon:SetTexture("Interface\\Icons\\" .. sec.icon)
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        btn.text = btn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        NavFont(btn.text)
        btn.text:SetPoint("LEFT", edge, "RIGHT", 6, 0)
        btn.text:SetJustifyH("LEFT")
        btn.text:SetText(sec.label)

        -- A hidden bar's entry is faded, its icon too but keeping its colour.
        local dot = dots[sec.key]
        if dot then
            local function Paint()
                local on = dot.get()
                btn.text:SetAlpha(on and 1 or 0.55)
                btn.box:SetAlpha(on and 1 or 0.7)
                icon:SetAlpha(on and 1 or 0.55)
            end
            widgets[#widgets + 1] = { kind = "custom", refresh = Paint }
            navPaints[#navPaints + 1] = Paint
            btn.dim = Paint
            Paint()
        end

        -- Melee reopens the tab used last.
        btn.also = sec.also
        btn:SetScript("OnClick", function() Select(btn.tab or sec.key) end)
        ui.panel.navButtons[sec.key] = btn
    end

    FinishLayouts()

    -- One size for every page: as wide as the widest and as tall as the
    -- tallest (with room under it for the Copy / Paste / Share row), never
    -- shorter than the menu (the list, some air, then its foot).
    do
        local w, h = 0, 0
        for _, pg in pairs(ui.panel.pages) do
            w = math.max(w, pg.needW or 0)
            h = math.max(h, pg.needH or 0)
        end
        ui.panel:SetSize(10 + NAV_W + 10 + w + PAGE_RIGHT_MARGIN,
            math.max(-PAGE_TOP + h + 8 + 48, -navY + 10 + FOOT_H))
    end

    AddStylePicker(db, STYLE_TOP, NAV_LEVEL)
    AddMenuFoot(db, NAV_LEVEL, ui.panel.navButtons.profiles)

    -- While open, the readout and castbar show draggable stand-ins. An open
    -- dropdown closes with the window.
    local function Previews(on)
        if addon_data.bands and addon_data.bands.SetPreview then addon_data.bands.SetPreview(on) end
        if addon_data.castbar and addon_data.castbar.SetPreview then addon_data.castbar.SetPreview(on) end
        -- Idle swing bars fill over and over, so a look can be seen moving.
        -- Its own flag: leaving edit mode turns swing.preview off.
        if addon_data.swing then
            addon_data.swing.panelPreview = on
            addon_data.swing.loopOff = config.DB().preview_off and true or false
        end
    end
    -- Where the window opens: where it was last dragged; otherwise, in edit
    -- mode, near the top of the screen so it does not cover the bars.
    local POINTS = { TOPLEFT = true, TOP = true, TOPRIGHT = true, LEFT = true, CENTER = true,
        RIGHT = true, BOTTOMLEFT = true, BOTTOM = true, BOTTOMRIGHT = true }
    ui.panel:HookScript("OnShow", function(self)
        local p = config.DB().panel_pos
        -- A position edited by hand in the saved file may be anything.
        if p ~= nil and not (type(p) == "table" and POINTS[p.point] and POINTS[p.relPoint or p.point]
            and type(p.x or 0) == "number" and type(p.y or 0) == "number") then
            p = nil
            config.DB().panel_pos = nil
        end
        self:ClearAllPoints()
        if p then
            self:SetPoint(p.point or "CENTER", UIParent, p.relPoint or "CENTER", p.x or 0, p.y or 0)
        elseif not config.DB().edit_off then
            self:SetPoint("TOP", UIParent, "TOP", 0, -60)
        else
            self:SetPoint("CENTER")
        end
    end)
    ui.panel:HookScript("OnDragStop", function(self)
        local point, _, relPoint, x, y = self:GetPoint()
        if point then config.DB().panel_pos = { point = point, relPoint = relPoint, x = x, y = y } end
    end)
    ui.panel:HookScript("OnShow", function() Previews(true) end)
    -- Edit mode comes and goes with the window.
    ui.panel:HookScript("OnShow", function()
        if not config.DB().edit_off and addon_data.editmode then addon_data.editmode.Enter() end
    end)
    ui.panel:HookScript("OnHide", function()
        if addon_data.editmode then addon_data.editmode.Exit(true) end
        Previews(false)
        if Menu and Menu.GetManager then
            local mgr = Menu.GetManager()
            if mgr and mgr.CloseMenus then pcall(mgr.CloseMenus, mgr) end
        end
    end)

    RevealWhenLoaded()

    -- A saved section that no longer exists would leave every page hidden.
    local last = db.last_section
    -- First time: a hunter lands on Ranged, where the styles are.
    local _, class = UnitClass("player")
    Select(ui.panel.pages[last] and last or (class == "HUNTER" and "ranged" or "mh"))
    config.RefreshPanel()
end

function config.HidePanel()
    if ui.panel then ui.panel:Hide() end
end

function config.ShowPanel()
    if not ui.panel then BuildPanel() end
    ui.panel:Show()
end

function config.PanelShown()
    return ui.panel ~= nil and ui.panel:IsShown()
end

-- The Edit mode box in the menu: saved per character, and takes effect at
-- once while the window is open.
function config.SetEditMode(on)
    config.DB().edit_off = (not on) or nil
    local em = addon_data.editmode
    if em and config.PanelShown() then
        if on then em.Enter() else em.Exit(true) end
    end
    if em then em.UpdateButton() end
    config.RefreshPanel()
end

function config.Toggle()
    if not ui.panel then BuildPanel() end
    if ui.panel:IsShown() then ui.panel:Hide() else ui.panel:Show() end
end

--------------------------------------------------------------------------
-- AddOns list entry
--------------------------------------------------------------------------

-- A stub entry in the game's AddOns settings list that opens this addon's own
-- window (its pages do not fit Blizzard's canvas).
local function RegisterAddOnsListEntry()
    local stub = CreateFrame("Frame", "AppelSwingsForeverOptionsStub", UIParent)
    stub.name = "AppelSwingsForever"

    local title = stub:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("AppelSwingsForever")

    local desc = stub:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    desc:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    desc:SetPoint("RIGHT", stub, "RIGHT", -32, 0)
    desc:SetJustifyH("LEFT")
    desc:SetNonSpaceWrap(true)
    desc:SetText("Melee and ranged swing timers, a range check and a castbar "
        .. "for WoW Forever.\n\nOpen the options with |cFFFFD100/asf|r or the "
        .. "button below.")

    local open = CreateFrame("Button", nil, stub, "UIPanelButtonTemplate")
    open:SetSize(160, 24)
    open:SetPoint("TOPLEFT", desc, "BOTTOMLEFT", 0, -16)
    open:SetText("Open AppelSwingsForever")
    open:SetScript("OnClick", function()
        -- Close the settings window first; leaving it open puts the game's
        -- panel on top of the one we just opened.
        if SettingsPanel:IsShown() then HideUIPanel(SettingsPanel) end
        config.Toggle()
    end)

    local cat = Settings.RegisterCanvasLayoutCategory(stub, stub.name)
    cat.ID = stub.name
    Settings.RegisterAddOnCategory(cat)
end

addon_data.core.RegisterEvent("PLAYER_LOGIN", function()
    config.DB()
    HookDragSaving()
    config.ApplySettings()
    pcall(RegisterAddOnsListEntry)
    -- The window is built the first time it opens (/asf, the AddOns list,
    -- /asf edit), not at login: most sessions never open it, and its pages
    -- are hundreds of frames kept in memory for nothing.
end)

-- Re-snap every frame when the pixel grid moves (after login only).
local loggedIn = false
addon_data.core.RegisterEvent("PLAYER_LOGIN", function() loggedIn = true end)
-- Coalesced: resizing the window fires DISPLAY_SIZE_CHANGED in a stream.
local function Resnap()
    if loggedIn then ApplySoon() end
end
addon_data.core.RegisterEvent("UI_SCALE_CHANGED", Resnap)
addon_data.core.RegisterEvent("DISPLAY_SIZE_CHANGED", Resnap)
addon_data.core.OnPixelGridChanged = Resnap

-- Media a media addon registers after login (LibSharedMedia): a texture or
-- font a bar is set to may only exist now, so the bars are styled again,
-- once per burst (ApplySoon). Before login every bar is styled anyway.
do
    local ok, lsm = pcall(LibStub, "LibSharedMedia-3.0", true)
    if ok and lsm and lsm.RegisterCallback then
        pcall(lsm.RegisterCallback, config, "LibSharedMedia_Registered", function() Resnap() end)
    end
end
