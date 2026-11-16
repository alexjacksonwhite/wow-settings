local _, addon_data = ...
local config = addon_data.config
local S = addon_data.settings
local SKINS = S.SKINS
local SafeAtlas = addon_data.swing.SafeAtlas

-- The options window's controls: boxes, swatches, dropdowns.

--------------------------------------------------------------------------
-- Widgets
--------------------------------------------------------------------------

-- Built from Blizzard's Retail controls and art where present; each is probed
-- and falls back to a plain control if missing.

-- The window, once built (ConfigPanel.lua's BuildPanel), for every
-- Config*.lua file: ui.panel.
config.ui = {}
local ui = config.ui
local widgets = {}

local function HasAtlas(name)
    return C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(name) ~= nil
end

-- Bronze tint shared by every rim in the options window.
local BRONZE_RIM = { 0.95, 0.66, 0.38 }

-- The panel's gold: the game's (1, 0.82, 0) hue, a little darker.
local GOLD_TEXT = { 0.90, 0.74, 0 }

-- Everything in the options window is lettered in gold.
local function Gilded(region)
    if region and region.SetTextColor then
        region:SetTextColor(GOLD_TEXT[1], GOLD_TEXT[2], GOLD_TEXT[3])
    end
end

-- Dropdowns reset their text colour on every SetText, so gold is re-applied
-- after each one (hooked once per region).
local function KeepGold(region)
    if not region or region.__asfGold then return end
    region.__asfGold = true
    Gilded(region)
    if hooksecurefunc then
        pcall(hooksecurefunc, region, "SetText", Gilded)
        pcall(hooksecurefunc, region, "SetFormattedText", Gilded)
    end
end

-- Tints textures bronze; desaturated first so the art keeps its shading.
local function TintBronze(textures)
    if not textures then return end
    for _, t in ipairs(textures) do
        if t and t.SetVertexColor then
            if t.SetDesaturated then pcall(t.SetDesaturated, t, true) end
            t:SetVertexColor(BRONZE_RIM[1], BRONZE_RIM[2], BRONZE_RIM[3])
        end
    end
end

-- The input box's rounded rim, cut into nine pieces so it fits any height
-- without stretching its corners. Shared by dropdowns, checkboxes, imprints.
local BOX_ATLAS = { "common-search-border-left", "common-search-border-middle", "common-search-border-right" }
local BOX_CAP_W, BOX_CAP_H, BOX_ART_H = 8, 6, 20

-- rimOnly: leave out the centre piece, so only the rim is drawn over whatever
-- is underneath.
local function BoxFrame(frame, layer, sublevel, rimOnly)
    if not (HasAtlas(BOX_ATLAS[1]) and HasAtlas(BOX_ATLAS[2]) and HasAtlas(BOX_ATLAS[3])) then
        return nil
    end
    local pieces = {}
    local cut = BOX_CAP_H / BOX_ART_H
    for col = 1, 3 do
        for row = 1, 3 do
            local t = frame:CreateTexture(nil, layer or "BACKGROUND", nil, sublevel or 0)
            if rimOnly and col == 2 and row == 2 then t:Hide() end
            t:SetAtlas(BOX_ATLAS[col])
            local ulx, uly, _, lly, urx = t:GetTexCoord()
            local span = lly - uly
            local v0 = (row == 1) and uly or (row == 2) and (uly + span * cut) or (lly - span * cut)
            local v1 = (row == 1) and (uly + span * cut) or (row == 2) and (lly - span * cut) or lly
            t:SetTexCoord(ulx, urx, v0, v1)
            -- columns: left cap, stretched middle, right cap
            local xl = (col == 1) and 0 or (col == 2) and BOX_CAP_W or nil
            local xr = (col == 3) and 0 or (col == 2) and -BOX_CAP_W or nil
            -- rows: top cap, stretched middle, bottom cap
            local yt = (row == 1) and 0 or (row == 2) and -BOX_CAP_H or nil
            local yb = (row == 3) and 0 or (row == 2) and BOX_CAP_H or nil
            if col == 1 then
                if row == 1 then t:SetPoint("TOPLEFT")
                elseif row == 2 then t:SetPoint("TOPLEFT", 0, yt); t:SetPoint("BOTTOMLEFT", 0, yb)
                else t:SetPoint("BOTTOMLEFT") end
                t:SetWidth(BOX_CAP_W)
            elseif col == 3 then
                if row == 1 then t:SetPoint("TOPRIGHT")
                elseif row == 2 then t:SetPoint("TOPRIGHT", 0, yt); t:SetPoint("BOTTOMRIGHT", 0, yb)
                else t:SetPoint("BOTTOMRIGHT") end
                t:SetWidth(BOX_CAP_W)
            else
                if row == 1 then t:SetPoint("TOPLEFT", xl, 0); t:SetPoint("TOPRIGHT", xr, 0)
                elseif row == 2 then t:SetPoint("TOPLEFT", xl, yt); t:SetPoint("BOTTOMRIGHT", xr, yb)
                else t:SetPoint("BOTTOMLEFT", xl, 0); t:SetPoint("BOTTOMRIGHT", xr, 0) end
            end
            if row ~= 2 then t:SetHeight(BOX_CAP_H) end
            pieces[#pieces + 1] = t
        end
    end
    -- Tinted here rather than at each call site, so no rim built from this
    -- art can be left on the cool grey it ships as.
    TintBronze(pieces)
    return pieces
end

-- Tints the input box's Left/Middle/Right frame textures bronze.
local function TintInputBox(eb)
    local parts = {}
    for _, key in ipairs({ "Left", "Middle", "Right" }) do
        if eb[key] then parts[#parts + 1] = eb[key] end
    end
    -- Nothing to tint on the plain stand-in box, which has no frame art.
    TintBronze(parts)
end

-- C_XMLUtil answers without creating anything. Where it is missing, the
-- CreateFrame call's own pcall decides.
local function HasTemplate(name)
    if C_XMLUtil and C_XMLUtil.GetTemplateInfo then
        return C_XMLUtil.GetTemplateInfo(name) ~= nil
    end
    return true
end

local function Sound(on)
    if PlaySound and SOUNDKIT then
        pcall(PlaySound, on and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON
            or SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF)
    end
end

-- A hover explanation in the game's own tooltip. Hooked rather than set, so a
-- template's own enter/leave behaviour (highlight art) keeps working.
-- Just above the thing hovered, from its left edge: to its right it covered
-- a checkbox's own label, and a row's (a whole block wide) landed on the
-- other column or past the window's edge.
-- The window's own tooltip, a step larger than the game's so it reads as
-- easily as the options do. Its own frame: scaling the game's tooltip would
-- carry over to every other tooltip.
local TIP_SCALE = 1.15
local tip
local function Tip()
    if not tip then
        tip = CreateFrame("GameTooltip", "AppelSwingsForeverTip", UIParent, "GameTooltipTemplate")
        tip:SetScale(TIP_SCALE)
    end
    return tip
end
local function AttachTip(frame, title, text)
    if not title then return end
    frame:HookScript("OnEnter", function(self)
        local t = Tip()
        t:SetOwner(self, "ANCHOR_NONE")
        t:ClearAllPoints()
        t:SetPoint("BOTTOMLEFT", self, "TOPLEFT", 0, 4)
        t:SetText(title, 1, 1, 1)
        -- A function: built as it shows (text that follows a setting).
        local body = text
        if type(body) == "function" then body = body() end
        if body then t:AddLine(body, nil, nil, nil, true) end
        t:Show()
    end)
    frame:HookScript("OnLeave", function() if tip then tip:Hide() end end)
end

-- first, last: only those widgets (a page refreshing just its own controls:
-- every dropdown rebuilding its menu made each click stutter); nil, all.
function config.RefreshPanel(first, last)
    -- The edit-mode panel's controls are in widgets too.
    if #widgets == 0 then return end
    if not first then config.panelStale = nil end
    for i = first or 1, math.min(last or #widgets, #widgets) do
        local w = widgets[i]
        if w.kind == "check" then
            w.frame:SetChecked(w.get() and true or false)
        elseif w.kind == "number" or w.kind == "text" then
            -- Not while typing: that would wipe the half-entered number.
            if not w.frame:HasFocus() then w.show() end
        elseif w.kind == "dropdown" then
            -- Re-reads every choice's "is selected", which updates the text.
            pcall(w.frame.GenerateMenu, w.frame)
            if w.frame.asfSample then w.frame.asfSample() end
        elseif w.kind == "label" then
            w.frame:SetText(tostring(w.get()))
        elseif w.kind == "swatch" then
            local c = w.get()
            if type(c) == "table" then
                w.frame.tex:SetColorTexture(c[1], c[2], c[3], c[4] or 1)
            end
        elseif w.kind == "custom" then
            -- A control that repaints itself (the range ribbon).
            w.refresh()
        end
    end
end

-- The Style in use, or nil: in use only while some section follows it;
-- after Random every section has its own pick, and none is.
local function StyleInUse()
    local db = config.DB()
    for _, c in ipairs({ db.bars.mh, db.bars.oh, db.bars.ranged, db.bars.mob, db.bars.power, db.bars.health, db.castbar, db.bands }) do
        if not (c.style and SKINS[c.style]) or c.style == db.skin then return db.skin end
    end
    return nil
end

-- A checkbox in the input box's rounded bronze frame, with the Settings
-- window's gold tick. The classic checkbox stands in when the art is missing.
local function NewCheckbox(parent)
    if HasAtlas("checkmark-minimal") and HasAtlas(BOX_ATLAS[1]) then
        local cb = CreateFrame("CheckButton", nil, parent)
        cb:SetSize(19, 19)
        BoxFrame(cb, "BACKGROUND")
        local c = cb:CreateTexture(nil, "OVERLAY")
        c:SetAtlas("checkmark-minimal")
        cb:SetCheckedTexture(c)
        -- The tick keeps its own proportions, sized to the box and centred.
        local ci = C_Texture.GetAtlasInfo("checkmark-minimal")
        c:ClearAllPoints()
        c:SetPoint("CENTER", cb, "CENTER", 0, 0)
        if ci and ci.width and ci.height and ci.height > 0 then
            local k = 15 / math.max(ci.width, ci.height)
            c:SetSize(ci.width * k, ci.height * k)
        else
            c:SetSize(15, 15)
        end
        local hl = cb:CreateTexture(nil, "HIGHLIGHT")
        hl:SetPoint("TOPLEFT", 2, -2)
        hl:SetPoint("BOTTOMRIGHT", -2, 2)
        hl:SetColorTexture(1, 1, 1, 0.08)
        return cb
    end
    local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    cb:SetSize(24, 24)
    return cb
end

-- One text size for everything you click or type in: boxes, dropdowns and
-- their small marks. A step under the option labels.
local CONTROL_FONT = 12
local function ControlSize(fs)
    local path, _, flags = fs:GetFont()
    if path then pcall(fs.SetFont, fs, path, CONTROL_FONT, flags) end
end

local boxFont

-- The game's input box, tinted to the page, or a plain one where the template
-- is missing.
local function NewInputBox(parent)
    local ok, eb = pcall(CreateFrame, "EditBox", nil, parent, "InputBoxTemplate")
    if not ok or not eb then
        eb = CreateFrame("EditBox", nil, parent)
        eb:SetFontObject("ChatFontNormal")
        local bg = eb:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 0.5)
    end
    -- The same bronze as every other rim on the page; Blizzard's own input
    -- box art is the silver one, and its text the white one.
    TintInputBox(eb)
    -- An edit box ignores SetFont after its template, so it gets a font
    -- object of its own at the controls' size. It takes only the font file,
    -- never inherits: an edit box's font object inheriting back into
    -- itself crashes the client.
    local fo = boxFont
    if fo == nil then
        fo = false
        -- The dropdowns' face, so box and dropdown text match. The box's own
        -- chat font is a narrow one that looks a size smaller.
        local path, flags
        if GameFontHighlight then path, _, flags = GameFontHighlight:GetFont() end
        if not path then path, _, flags = eb:GetFont() end
        if path and CreateFont then
            local f = CreateFont("AppelSwingsForeverBoxFont")
            if pcall(f.SetFont, f, path, CONTROL_FONT, flags or "") then
                -- The dropdowns' shadow too, or the box text looks thinner.
                f:SetShadowOffset(1, -1)
                f:SetShadowColor(0, 0, 0, 1)
                fo = f
            end
        end
        boxFont = fo
    end
    if fo then eb:SetFontObject(fo) end
    Gilded(eb)
    eb:SetAutoFocus(false)
    return eb
end

-- InputBoxTemplate's frame is lopsided (5px left, 0 right); even it out.
local function EvenFrame(eb)
    if eb.Left and eb.Right then
        eb.Left:ClearAllPoints()
        eb.Left:SetPoint("LEFT", eb, "LEFT", -3, 0)
        eb.Right:ClearAllPoints()
        eb.Right:SetPoint("RIGHT", eb, "RIGHT", 3, 0)
    end
end

-- A three-digit number box. Applied on Enter or focus loss; out-of-range input
-- is clamped, non-numbers restore the current value.
-- fine: keep the value to a tenth (Width/Height) while showing it rounded.
local function NewNumberBox(parent, minv, maxv, get, set, fine)
    local eb = NewInputBox(parent)
    -- Room for "-210" in the dropdowns' wider face.
    eb:SetSize(34, 20)
    eb:SetMaxLetters(fine and 5 or 3)
    eb:SetJustifyH("CENTER")
    eb:SetTextInsets(0, 0, 0, 0)
    EvenFrame(eb)

    eb.range = eb:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    ControlSize(eb.range)
    eb.range:SetPoint("LEFT", eb, "RIGHT", 7, 0)
    eb.range:SetText(minv .. "-" .. maxv)

    -- Always whole numbers on show, whatever is stored behind it.
    local shown
    local function Show()
        shown = tostring(math.floor(get() + 0.5))
        eb:SetText(shown)
    end
    local function Commit()
        -- Leaving the box untouched keeps the stored value as it is, even
        -- one the rounded display does not show exactly.
        if eb:GetText() == shown then return end
        local v = tonumber(eb:GetText())
        if v then
            if fine then
                v = math.floor(v * 10 + 0.5) / 10
            else
                v = math.floor(v + 0.5)
            end
            if v < minv then v = minv end
            if v > maxv then v = maxv end
            set(v)
            config.ApplySettings()
        end
        Show()
    end
    eb:SetScript("OnEnterPressed", function(self) Commit(); self:ClearFocus() end)
    eb:SetScript("OnEditFocusLost", Commit)
    eb:SetScript("OnEscapePressed", function(self) Show(); self:ClearFocus() end)
    Show()

    widgets[#widgets + 1] = { kind = "number", frame = eb, get = get, show = Show }
    -- The frame art reaches 3px left of the box.
    eb.xOffset = 3
    return eb
end

-- A short name, same input box as the numbers. Empty stays empty (no text).
local function NewTextBox(parent, get, set, width, fallback)
    local eb = NewInputBox(parent)
    eb:SetSize(width or 90, 20)
    eb:SetMaxLetters(24)
    eb:SetJustifyH("LEFT")
    eb:SetTextInsets(4, 4, 0, 0)
    EvenFrame(eb)
    local function Show()
        local s = get()
        if type(s) ~= "string" then s = fallback or "" end
        eb:SetText(s)
    end
    local function Commit()
        local s = eb:GetText() or ""
        s = s:gsub("^%s+", ""):gsub("%s+$", "")
        set(s)
        config.ApplySettings()
        Show()
    end
    eb:SetScript("OnEnterPressed", function(self) Commit(); self:ClearFocus() end)
    eb:SetScript("OnEditFocusLost", Commit)
    eb:SetScript("OnEscapePressed", function(self) Show(); self:ClearFocus() end)
    Show()
    widgets[#widgets + 1] = { kind = "text", frame = eb, get = get, show = Show }
    eb.xOffset = 3
    return eb
end

-- At most one apply per frame, for controls that fire in a stream.
local applyPending = false
local function ApplySoon()
    if applyPending then return end
    if not (C_Timer and C_Timer.After) then
        config.ApplySettings()
        return
    end
    applyPending = true
    C_Timer.After(0, function()
        applyPending = false
        config.ApplySettings()
    end)
end

-- "Use default" on Blizzard's colour picker, shown only while one of our
-- swatches with a default opened it. One button, made on first use; hidden
-- with the picker, so another addon's picker never shows it. It sits in the
-- empty space above the hex box, as wide as it; below the picker only when
-- that box is missing (it hung over the options panel there).
local defaultButton

local function ShowDefaultButton(onDefault)
    if not onDefault then
        if defaultButton then defaultButton:Hide() end
        return
    end
    if not defaultButton then
        local ok, btn = pcall(CreateFrame, "Button", nil, ColorPickerFrame, "UIPanelButtonTemplate")
        if not ok or not btn then return end
        btn:SetText("Use default")
        local fs = btn:GetFontString()
        if fs then fs:SetFontObject("GameFontNormalSmall") end
        local hex = ColorPickerFrame.Content and ColorPickerFrame.Content.HexBox
        if hex then
            btn:SetSize(math.max(hex:GetWidth(), 80), 20)
            btn:SetPoint("BOTTOM", hex, "TOP", 0, 6)
        else
            btn:SetSize(100, 20)
            btn:SetPoint("TOP", ColorPickerFrame, "BOTTOM", 0, -2)
        end
        btn:SetScript("OnClick", function(self)
            local f = self.onDefault
            self.onDefault = nil
            if f then f() end
            ColorPickerFrame:Hide()
        end)
        ColorPickerFrame:HookScript("OnHide", function() btn:Hide() end)
        defaultButton = btn
    end
    defaultButton.onDefault = onDefault
    defaultButton:Show()
end

local function OpenColorPicker(c, onChange, onDefault)
    local function apply()
        local r, g, b = ColorPickerFrame:GetColorRGB()
        onChange({ r, g, b, ColorPickerFrame:GetColorAlpha() })
    end
    ColorPickerFrame:SetupColorPickerAndShow({
        r = c[1], g = c[2], b = c[3], opacity = c[4] or 1, hasOpacity = true,
        swatchFunc = apply, opacityFunc = apply,
        cancelFunc = function() onChange(c) end,
    })
    ShowDefaultButton(onDefault)
end

-- reset (optional): puts the colour back to what it is untouched; offered as
-- "Use default" on the colour picker.
local function NewSwatch(parent, get, set, reset)
    local b = CreateFrame("Button", nil, parent)
    -- The same box as the checkboxes (the input box's rounded bronze rim),
    -- with the colour filling its inside.
    b:SetSize(19, 19)
    if not BoxFrame(b, "BACKGROUND") then
        local edge = b:CreateTexture(nil, "BACKGROUND")
        edge:SetAllPoints()
        edge:SetColorTexture(0, 0, 0, 1)
    end
    -- Two overlapping bands so the colour's corners follow the rounded rim.
    local wide = b:CreateTexture(nil, "ARTWORK")
    wide:SetPoint("TOPLEFT", 4, -3)
    wide:SetPoint("BOTTOMRIGHT", -4, 3)
    local tall = b:CreateTexture(nil, "ARTWORK")
    tall:SetPoint("TOPLEFT", 3, -4)
    tall:SetPoint("BOTTOMRIGHT", -3, 4)
    b.tex = {
        SetColorTexture = function(_, r, g, bl, a)
            wide:SetColorTexture(r, g, bl, a)
            tall:SetColorTexture(r, g, bl, a)
        end,
    }
    local c = get()
    b.tex:SetColorTexture(c[1], c[2], c[3], c[4] or 1)
    b:SetScript("OnClick", function(self)
        local cur = get()
        if type(cur) ~= "table" then return end
        -- The colour it opened on and a table for this session, so a setter
        -- can tell "closed unchanged" from a real pick and put things back.
        local opened, session = { unpack(cur) }, {}
        OpenColorPicker(cur, function(nc)
            -- After "Use default" the picker's own close must not undo it.
            if session.done then return end
            set(nc, opened, session)
            self.tex:SetColorTexture(nc[1], nc[2], nc[3], nc[4] or 1)
            -- One picker session is one undo step in edit mode.
            config.editToken = session
            -- Coalesced: the picker fires continuously while dragging.
            ApplySoon()
        end, reset and function()
            session.done = true
            reset()
            local now = get()
            if type(now) == "table" then self.tex:SetColorTexture(now[1], now[2], now[3], now[4] or 1) end
            config.editToken = session
            ApplySoon()
        end)
    end)
    widgets[#widgets + 1] = { kind = "swatch", frame = b, get = get }
    return b
end

-- A texture list entry painted as a sample in the addon's own green (its name
-- colour, 33D94D): an atlas desaturated and tinted, a file tinted, or plain for Flat.
local SAMPLE_TINT = { 0.20, 0.85, 0.30, 1 }
local function PaintSample(t, entry)
    t:SetDesaturated(false)
    local okAtlas = false
    if entry.atlas then
        okAtlas = SafeAtlas(t, entry.atlas)
    end
    if okAtlas then
        t:SetDesaturated(true)
        t:SetVertexColor(SAMPLE_TINT[1], SAMPLE_TINT[2], SAMPLE_TINT[3], 1)
    elseif entry.path and entry.path ~= "" then
        t:SetTexCoord(0, 1, 0, 1)
        t:SetTexture(entry.path)
        t:SetVertexColor(SAMPLE_TINT[1], SAMPLE_TINT[2], SAMPLE_TINT[3], 1)
    else
        -- The row may last have shown a tinted texture: no tint on top.
        t:SetVertexColor(1, 1, 1, 1)
        t:SetColorTexture(SAMPLE_TINT[1], SAMPLE_TINT[2], SAMPLE_TINT[3], 1)
    end
end

-- The Settings window's dropdown: Blizzard's dropdown button and menu.
local MENU_ROW_H = 20
local MENU_MAX_ROWS = 14
local DROPDOWN_W = 108
-- Shorter than the row, so stacked dropdowns have air between them.
local DROPDOWN_H = 21

-- A tinted strip of the texture at the right end of its menu row, as a preview.
local PREVIEW_W, PREVIEW_H = 70, 12
local function PreviewTexture(button, entry)
    local t = button:AttachTexture()
    t:SetDrawLayer("ARTWORK")
    t:SetSize(PREVIEW_W, PREVIEW_H)
    t:SetPoint("RIGHT", button, "RIGHT", -6, 0)
    PaintSample(t, entry)
end

-- One font object per font file, made once. The menu's text refuses SetFont
-- from an addon but takes a font object, so the preview goes through these.
local previewFonts, previewCount = {}, 0
local function PreviewFont(path)
    if previewFonts[path] ~= nil then return previewFonts[path] or nil end
    previewCount = previewCount + 1
    local fo = CreateFont and CreateFont("AppelSwingsForeverFontPreview" .. previewCount)
    if not (fo and pcall(fo.SetFont, fo, path, 13, "")) then fo = false end
    if fo then fo:SetTextColor(1, 1, 1) end
    previewFonts[path] = fo
    return fo or nil
end

-- A dropdown wearing the menu entries' face. The grey face is made invisible
-- rather than removed, since the button re-sets it itself.
local LIST_BAR_ATLAS = "common-button-list-collapseExpand"
local function BarFace(dd)
    local face = dd:CreateTexture(nil, "BACKGROUND", nil, 1)
    if not SafeAtlas(face, LIST_BAR_ATLAS) then return end
    face:SetAllPoints(dd)
    if dd.Background then dd.Background:SetAlpha(0) end
end

-- A dropdown in the number boxes' frame. The grey face is made invisible
-- rather than removed, since the button re-sets it itself.
local function PageFace(dd)
    if not BoxFrame(dd, "BACKGROUND", 1) then return end
    if dd.Background then dd.Background:SetAlpha(0) end
end

-- Where the dropdown's own text sits inside it: clear of the bronze rim on
-- the left, clear of the arrow on the right.
local DROPDOWN_TEXT_X, DROPDOWN_ARROW_ROOM = 8, 20

-- Re-anchor the text LEFT/RIGHT so it centres vertically at any height.
local function DropdownText(dd, template)
    if not dd.Text then return end
    -- The size of the text in the number and name boxes beside them.
    dd.Text:SetFontObject(template or "GameFontHighlight")
    if not template then ControlSize(dd.Text) end
    KeepGold(dd.Text)
    -- Blizzard's dropdown repaints its text on every hover and press
    -- (OnButtonStateChanged: white on WowStyle1), which the SetText hook
    -- never sees, so the gold is re-applied after each one.
    if hooksecurefunc and dd.OnButtonStateChanged and not dd.__asfGoldState then
        dd.__asfGoldState = true
        hooksecurefunc(dd, "OnButtonStateChanged", function(self)
            if self:IsEnabled() then Gilded(self.Text) end
            if not template then ControlSize(self.Text) end
        end)
    end
    dd.Text:ClearAllPoints()
    dd.Text:SetPoint("LEFT", dd, "LEFT", DROPDOWN_TEXT_X, 0)
    dd.Text:SetPoint("RIGHT", dd, "RIGHT", -DROPDOWN_ARROW_ROOM, 0)
    dd.Text:SetJustifyH("LEFT")
    dd.Text:SetWordWrap(false)
    dd.Text:SetMaxLines(1)
end

-- Reopening a long menu goes back to where it was scrolled to, not the top.
-- The menu is Blizzard's and pooled, so its scroll box is looked up each time
-- it opens, and its position read while it stays open.
local function FindScrollBox(frame, depth)
    -- GetScrollTarget: the box itself, not its scroll bar.
    if frame.GetScrollTarget and frame.SetScrollPercentage and frame.GetScrollPercentage then
        return frame
    end
    if depth <= 0 or not frame.GetChildren then return nil end
    local kids = { frame:GetChildren() }
    for i = 1, #kids do
        local sb = FindScrollBox(kids[i], depth - 1)
        if sb then return sb end
    end
    return nil
end

local function OpenMenuOf(dd)
    if dd.IsMenuOpen and not dd:IsMenuOpen() then return nil end
    if dd.menu then return dd.menu end
    local mgr = Menu and Menu.GetManager and Menu.GetManager()
    return mgr and mgr.GetOpenMenu and mgr:GetOpenMenu() or nil
end

-- For the first moments after opening the menu may still lay itself out
-- (and scroll back to the top); the old spot is held until then.
local SCROLL_SETTLE = 0.15
local scrollWatch

local function RememberScroll(dd)
    local function Start()
        local menu = OpenMenuOf(dd)
        local sb = menu and FindScrollBox(menu, 5)
        if not sb then return end
        local openedAt = GetTime()
        local saved = dd.asfScroll
        if saved then pcall(sb.SetScrollPercentage, sb, saved) end
        scrollWatch = scrollWatch or CreateFrame("Frame")
        scrollWatch:SetScript("OnUpdate", function(self)
            if not (sb:IsVisible() and OpenMenuOf(dd)) then
                self:SetScript("OnUpdate", nil)
                return
            end
            if saved and GetTime() - openedAt < SCROLL_SETTLE then
                local ok, p = pcall(sb.GetScrollPercentage, sb)
                if ok and p ~= saved then pcall(sb.SetScrollPercentage, sb, saved) end
                return
            end
            local ok, p = pcall(sb.GetScrollPercentage, sb)
            if ok and type(p) == "number" then dd.asfScroll = p end
        end)
    end
    dd:HookScript("OnMouseDown", function()
        if C_Timer and C_Timer.After then C_Timer.After(0, Start) end
    end)
end

-- A closed texture dropdown shows its pick filling the box, under the name,
-- in the bar's own colour (tint()) when it has one. Returns the repaint, or nil.
local function ClosedSample(dd, listFn, getName, preview, tint)
    if preview ~= "texture" then return nil end
    -- The texture is drawn under the name, so the name moves to a frame above it.
    local top = CreateFrame("Frame", nil, dd)
    top:SetAllPoints()
    top:SetFrameLevel(dd:GetFrameLevel() + 6)
    dd.Text:SetParent(top)
    local t = dd:CreateTexture(nil, "BACKGROUND", nil, 2)
    t:SetPoint("TOPLEFT", 3, -3)
    t:SetPoint("BOTTOMRIGHT", -DROPDOWN_ARROW_ROOM, 3)
    local function Paint()
        local n, e = getName(), nil
        for _, x in ipairs(listFn()) do
            if x.name == n then e = x break end
        end
        t:SetShown(e and true or false)
        if not e then return end
        PaintSample(t, e)
        local c = tint and tint()
        if c == "raw" then
            -- Art shown in its own colours, as the bar shows it.
            t:SetDesaturated(false)
            t:SetVertexColor(1, 1, 1, 1)
        elseif type(c) == "table" then
            if e.atlas or (e.path and e.path ~= "") then
                t:SetVertexColor(c[1], c[2], c[3], 1)
            else
                t:SetColorTexture(c[1], c[2], c[3], 1)
            end
        end
        t:SetAlpha(0.75)
    end
    -- A new fill colour comes through ApplySettings, not a panel refresh.
    if tint then
        config.applyHooks[#config.applyHooks + 1] = function()
            if dd:IsVisible() then Paint() end
        end
    end
    return Paint
end

local function NewDropdown(parent, listFn, getName, set, preview, width, tint)
    width = width or DROPDOWN_W
    local holder = CreateFrame("Frame", nil, parent)
    local dd = CreateFrame("DropdownButton", nil, holder, "WowStyle1DropdownTemplate")
    dd:SetWidth(width)
    -- Blizzard's standard dropdown button, the same one the Font picker uses,
    -- with its smaller text so a name like "Friz Quadrata TT" fits.
    DropdownText(dd)
    PageFace(dd)
    dd.asfSample = ClosedSample(dd, listFn, getName, preview, tint)
    if dd.asfSample then dd.asfSample() end

    dd:SetPoint("LEFT", holder, "LEFT", 0, 0)
    dd:SetHeight(DROPDOWN_H)
    holder:SetSize(width, DROPDOWN_H)

    dd:SetupMenu(function(_, root)
        local list = listFn()
        if #list > MENU_MAX_ROWS and root.SetScrollMode then
            root:SetScrollMode(MENU_MAX_ROWS * MENU_ROW_H)
        end
        if preview == "texture" and root.SetMinimumWidth then
            pcall(root.SetMinimumWidth, root, 150 + PREVIEW_W)
        end
        for _, entry in ipairs(list) do
            local radio = root:CreateRadio(entry.name,
                function(e) return e.name == getName() end,
                function(e)
                    -- set may hand back a light apply of its own (one bar's
                    -- restyle): then only that, and only this dropdown
                    -- redrawn. Applying everything and rebuilding every
                    -- menu froze the game for a moment (Pip style).
                    local light = set(e)
                    if type(light) == "function" then
                        light()
                    else
                        config.ApplySettings()
                    end
                    local refresh = type(light) == "function"
                        and function()
                            pcall(dd.GenerateMenu, dd)
                            if dd.asfSample then dd.asfSample() end
                        end or config.RefreshPanel
                    -- After the menu has finished its own pick: rebuilding
                    -- every dropdown's menu from inside one is not safe.
                    if C_Timer and C_Timer.After then
                        C_Timer.After(0, refresh)
                    else
                        refresh()
                    end
                end,
                entry)
            if preview == "texture" then
                radio:AddInitializer(function(button) pcall(PreviewTexture, button, entry) end)
            elseif preview == "font" and entry.path then
                -- Runs after Blizzard's own row setup, which made the text;
                -- the text is re-fitted so the row is as wide as the new font.
                local fo = PreviewFont(entry.path)
                radio:AddInitializer(function(button)
                    local fs = button.fontString
                    if fs and fo and pcall(fs.SetFontObject, fs, fo) and fs.SetTextToFit then
                        pcall(fs.SetTextToFit, fs, entry.name)
                    end
                end)
            end
        end
    end)

    RememberScroll(dd)

    widgets[#widgets + 1] = { kind = "dropdown", frame = dd }
    return holder
end


local shared = config.shared
shared.AttachTip, shared.BRONZE_RIM, shared.BoxFrame, shared.DROPDOWN_W = AttachTip, BRONZE_RIM, BoxFrame, DROPDOWN_W
shared.GOLD_TEXT, shared.HasAtlas, shared.HasTemplate, shared.LIST_BAR_ATLAS = GOLD_TEXT, HasAtlas, HasTemplate, LIST_BAR_ATLAS
shared.NewCheckbox, shared.NewDropdown, shared.NewNumberBox, shared.NewSwatch = NewCheckbox, NewDropdown, NewNumberBox, NewSwatch
shared.Sound, shared.widgets, shared.NewInputBox, shared.NewTextBox = Sound, widgets, NewInputBox, NewTextBox
shared.ApplySoon, shared.BarFace, shared.DropdownText, shared.StyleInUse = ApplySoon, BarFace, DropdownText, StyleInUse
