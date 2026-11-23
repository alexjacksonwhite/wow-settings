local addonName, NS = ...


if not NS.Lib then return end









































local Pn = { live = {} }
NS.Panel = Pn

local Registry, Sess, Proxy, Solver, UI, L = NS.Registry, NS.Session, NS.Proxy, NS.Solver, NS.UI, NS.L
local CreateFrame, UIParent, IsShiftKeyDown, IsControlKeyDown = CreateFrame, UIParent, IsShiftKeyDown, IsControlKeyDown
local xpcall, geterrorhandler = xpcall, geterrorhandler
local format, tonumber, ipairs, pairs, floor, max, min = string.format, tonumber, ipairs, pairs, math.floor, math.max, math.min
local tremove, wipe = table.remove, wipe





local MEDIA = "Interface\\AddOns\\DandersMover\\Media\\"
local LINK_ICON = MEDIA .. "link"



local GRIP_ICON = MEDIA .. "grip"












local UNDO_ICON     = MEDIA .. "undo"
local REDO_ICON     = MEDIA .. "redo"
local SAVE_ICON     = MEDIA .. "save"
local DISCARD_ICON  = MEDIA .. "discard"
local SETTINGS_ICON = MEDIA .. "settings"
local DEFAULT_ICON = MEDIA .. "DF_Icon"






local POPOUT_KEY = "mover.panel"












local W = 290
local PAD, GAP, TIGHT = UI.Space.section, UI.RowGap, UI.RowGapTight
local CW = W - PAD * 2
local DOCK_GAP = 12
local ADDON_H = 12
local HEADER_BTN_H = 18
local BOX_W = 62
local NUDGE_CELL, NUDGE_ICON = 22, 14
local DOT, DOT_GAP = 16, 4
local BTN_H = 20











local VERB_CELL, VERB_ICON = 22, 16



local VERB_SEP = GAP





local ANCHOR_PAD = 6



local ROW_H = 20

local ANCHOR_ROWS = 5






local HANDLE_W, HANDLE_H = 24, 16
local GRIP, HANDLE_GLYPH = 9, 12


local HOVER_SCALE, HOVER_DUR = 1.15, 0.08




local LABEL_MIN, LABEL_MAX = 34, 96


local MIRROR_BOX, MIRROR_CELL = 14, 44
local ACW = CW - ANCHOR_PAD * 2


local DISABLED_ALPHA = 0.4
local POINTS = { "TOPLEFT", "TOP", "TOPRIGHT", "LEFT", "CENTER", "RIGHT", "BOTTOMLEFT", "BOTTOM", "BOTTOMRIGHT" }



local SPEC_KEYS = { outside = { "edge", "align" }, point = { "point", "relPoint" } }
local SPEC_FALLBACK = { edge = "right", align = "center", point = "CENTER", relPoint = "CENTER" }

local function step() return Solver.NudgeStep(IsShiftKeyDown(), IsControlKeyDown()) end








local function unanchoredCaption()
    return format(L["None — drag %s to link"], "|T" .. LINK_ICON .. ".tga:12:12|t")
end




local function specModeOf(el)
    if not el then return "outside" end
    local a = Registry:GetPos(el).anchor
    return (a and a.mode == "point") and "point" or "outside"
end

















local GRAB_CURSOR = "Interface\\CURSOR\\UI-Cursor-Move"
local cursorProbe

local function setGrabCursor(on)
    local set, reset = _G.SetCursor, _G.ResetCursor
    if type(set) ~= "function" or type(reset) ~= "function" then return end
    if cursorProbe == nil then
        cursorProbe = false
        local ok, probe = pcall(function() return UIParent:CreateTexture(nil, "BACKGROUND") end)
        if ok and probe then
            cursorProbe = probe:SetTexture(GRAB_CURSOR) ~= false
            probe:Hide()
        end
    end
    if not cursorProbe then return end
    if on then pcall(set, GRAB_CURSOR) else pcall(reset) end
end














local VERBS = {
    { key = "btnUndo",     icon = UNDO_ICON,     tip = "Undo",
      onClick = function() Sess:Undo() end },
    { key = "btnRedo",     icon = REDO_ICON,     tip = "Redo",
      onClick = function() Sess:Redo() end },
    { key = "btnSave",     icon = SAVE_ICON,     tip = "Save & Exit", split = true,
      onClick = function() Sess:Finish("save") end },
    { key = "btnDiscard",  icon = DISCARD_ICON,  tip = "Discard",
      onClick = function() Sess:Finish("discard") end },
    { key = "btnSettings", icon = SETTINGS_ICON, tip = "Settings",
      desc = "Snapping, grid and per-addon mover toggles.",
      onClick = function() if NS.Settings then NS.Settings:Toggle() end end },
}







local function setVerbEnabled(btn, enabled)
    btn:SetEnabled(enabled)
    btn:SetAlpha(enabled and 1 or DISABLED_ALPHA)
    btn:SetGlyphHover(enabled)
end





local function refreshVerbs(po)
    local ui = po.ui
    if not ui or not ui.btnUndo then return end
    local undo = Sess.undo
    setVerbEnabled(ui.btnUndo, (undo and undo:CanUndo()) or false)
    setVerbEnabled(ui.btnRedo, (undo and undo:CanRedo()) or false)
end


local function buttonRow(parent, y, height, defs)
    local n = #defs
    local bw = floor((CW - TIGHT * (n - 1)) / n)
    local out = {}
    for i, d in ipairs(defs) do
        local b = UI:CreateButton(parent, {
            text = d.text, width = bw, height = height, onClick = d.onClick,
            style = d.style, tone = d.tone, fitText = false,
        })
        b:SetPoint("TOPLEFT", (i - 1) * (bw + TIGHT), y)
        out[i] = b
    end
    return out
end
















local function setRowEnabled(row, enabled)
    row.picker:SetEnabled(enabled)
    row.label:SetAlpha(enabled and 1 or DISABLED_ALPHA)







    if row.hasHandle then
        row.handle:SetEnabled(enabled)
        row.handle:SetAlpha(enabled and 1 or DISABLED_ALPHA)
    end
end




local function labelColumn(labels, floorW, ceilW)
    local w = 0
    for _, fs in ipairs(labels) do w = max(w, fs:GetStringWidth() or 0) end
    w = min(max(w, floorW), max(floorW, ceilW))
    for _, fs in ipairs(labels) do fs:SetWidth(w) end
    return w
end

local function layoutAnchorBlock(ui)




    labelColumn({ ui.targetRow.label, ui.edgeRow.label, ui.alignRow.label, ui.backupRow.label,
                  ui.mirrorRow.label },
        LABEL_MIN, LABEL_MAX)

    local contentH = ROW_H * ANCHOR_ROWS + TIGHT * (ANCHOR_ROWS - 1)
    ui.anchorBox:SetContentHeight(contentH)
    local h = (ui.anchorBox:GetHeight() or contentH) + GAP
    ui.rest:ClearAllPoints()
    ui.rest:SetPoint("TOPLEFT", 0, -h)
    return h
end




local function layoutXY(ui)
    local lw = max(ui.xLabel:GetStringWidth() or 0, ui.yLabel:GetStringWidth() or 0)
    ui.xLabel:SetWidth(lw); ui.yLabel:SetWidth(lw)
    local pair = lw + TIGHT - 2
    local bw = max(40, floor(min(BOX_W, (CW - GAP) / 2 - pair)))
    ui.xBox:SetWidth(bw); ui.yBox:SetWidth(bw)
    ui.xyRow:SetWidth((pair + bw) * 2 + GAP)
end



local function layoutContent(ui, canConfigure)
    ui.btnConfigure:SetShown(canConfigure)
    local top = ADDON_H + (canConfigure and (TIGHT + HEADER_BTN_H) or 0) + GAP
    ui.body:ClearAllPoints()
    ui.body:SetPoint("TOPLEFT", 0, -top)
    return top
end












local function styleHandle(btn)
    UI:CreateElementBackdrop(btn)


    btn.Icon:ClearAllPoints()
    btn.Icon:SetPoint("RIGHT", -1, 0)
    btn.Grip = btn:CreateTexture(nil, "OVERLAY")
    btn.Grip:SetTexture(GRIP_ICON)
    btn.Grip:SetSize(GRIP, GRIP)
    btn.Grip:SetPoint("LEFT", 1, 0)
    local dim, border = UI.Colors.textDim, UI.Colors.border
    btn.Grip:SetVertexColor(dim.r, dim.g, dim.b)



    local prevEnter, prevLeave = btn:GetScript("OnEnter"), btn:GetScript("OnLeave")



    local grabbed = false
    btn:SetScript("OnEnter", function(self, ...)
        if prevEnter then prevEnter(self, ...) end


        if not self:IsEnabled() then return end
        local accent = UI:GetAccent()
        NS.Fx.ScaleTo(self, HOVER_SCALE, HOVER_DUR)
        self.Grip:SetVertexColor(1, 1, 1)
        self:SetBackdropBorderColor(accent.r, accent.g, accent.b, 1)




        if not Sess.linking then
            grabbed = true
            setGrabCursor(true)
        end
    end)
    btn:SetScript("OnLeave", function(self, ...)
        if prevLeave then prevLeave(self, ...) end
        NS.Fx.ScaleTo(self, 1, HOVER_DUR)
        self.Grip:SetVertexColor(dim.r, dim.g, dim.b)
        self:SetBackdropBorderColor(border.r, border.g, border.b, 0.5)


        if grabbed then
            grabbed = false
            setGrabCursor(false)
        end
    end)
end







local function buildPanel(po, content)
    local ui = {}
    po.ui = ui




    ui.addon = UI:CreateLabel(content, { size = 10, color = UI.Colors.textDim })
    ui.addon:SetWidth(CW)
    ui.addon:SetWordWrap(false)
    ui.addon:SetPoint("TOPLEFT", 0, 0)









    ui.btnConfigure = UI:CreateButton(content, {
        text = L["Configure"], width = CW, height = HEADER_BTN_H, style = "ghost", fitText = false,
        tooltip = { title = L["Configure"], lines = { L["Open this element's own settings."] } },
        onClick = function()
            local el = po.el
            if el and el.openSettings then xpcall(el.openSettings, geterrorhandler()) end
        end,
    })
    ui.btnConfigure:SetPoint("TOPLEFT", 0, -(ADDON_H + TIGHT))
    ui.btnConfigure:Hide()




    local body = CreateFrame("Frame", nil, content)
    body:SetWidth(CW)
    body:SetPoint("TOPLEFT", 0, 0)
    ui.body = body






    ui.anchorBox = UI:CreateGroupBox(body, { title = L["Anchor"], width = CW, padding = ANCHOR_PAD })
    ui.anchorBox:SetPoint("TOPLEFT", 0, 0)
    local ac = ui.anchorBox.content














    local function pickerRow(parent, o)
        local row = CreateFrame("Frame", nil, parent)
        row:SetSize(ACW, ROW_H)
        row.label = UI:CreateLabel(row, { text = o.label, size = 10, color = UI.Colors.textDim })


        row.label:SetWordWrap(false)
        row.label:SetPoint("LEFT", 0, 0)




        row.hasHandle = o.mode ~= nil
        if row.hasHandle then
            row.handle = UI:CreateGlyphButton(row, {
                texture = LINK_ICON, width = HANDLE_W, height = HANDLE_H,
                iconSize = HANDLE_GLYPH, tooltip = o.handleTooltip,
            })
            row.handle:SetPoint("RIGHT", 0, 0)
            styleHandle(row.handle)
            row.handle:RegisterForClicks("AnyUp", "AnyDown")
            row.handle:SetScript("OnMouseDown", function(_, button)
                local el = po.el
                if not el then return end
                if button == "LeftButton" then

                    po:AutoPin()
                    Sess:BeginLink(el, o.mode)
                elseif button == "RightButton" and Sess.linking then Sess:CancelLink() end
            end)
            row.handle:SetScript("OnMouseUp", function(_, button)
                if button == "LeftButton" and Sess.linking then
                    Sess:EndLink(Proxy.LinkHover and Proxy:LinkHover() or nil)
                end
            end)
        end
        row.picker = UI:CreateDropdown(row, o.dropdown)




        row.picker.openerTooltip = o.tooltip






        row.picker.opener.Text:SetWordWrap(false)
        row.picker:SetHeight(ROW_H)










        row.picker:SetPoint("LEFT", row.label, "RIGHT", TIGHT, 0)
        row.picker:SetPoint("RIGHT", row, "RIGHT", -(HANDLE_W + TIGHT), 0)
        return row
    end




    local function rowY(n) return -(ROW_H + TIGHT) * n end






    ui.targetRow = pickerRow(ac, {
        label = L["Target"], mode = "primary",
        tooltip = { title = L["Target"],
                    lines = { L["What this element is anchored to. Picking one does not move it."] } },
        handleTooltip = { title = L["Anchor"], lines = { L["Drag onto another mover to attach"] } },
        dropdown = {
            inline = true, searchable = true,
            optionsFunc = function()
                po:AutoPin()
                local el = po.el
                return el and NS.Picker:Options(el) or { _order = {} }
            end,
            get = function()
                local el = po.el; if not el then return nil end
                local a = Registry:GetPos(el).anchor
                return a and a.target or nil
            end,
            set = function(targetId)
                local el = po.el
                if el then Sess:AnchorInPlace(el, targetId) end
            end,
        },
    })
    ui.targetRow:SetPoint("TOPLEFT", 0, rowY(0))


    ui.targetRow.picker:SetDisplayOverride(unanchoredCaption())




    ui.backupRow = pickerRow(ac, {
        label = L["Backup"], mode = "fallback",
        tooltip = { title = L["Backup"],
                    lines = { L["Where this element goes while the target above is off screen."] } },
        handleTooltip = { title = L["Backup"], lines = { L["Drag onto another mover to set the backup anchor"] } },
        dropdown = {
            inline = true, searchable = true,
            optionsFunc = function()
                po:AutoPin()
                local el = po.el
                return el and NS.Picker:Options(el, "fallback") or { _order = {} }
            end,
            get = function()
                local el = po.el; if not el then return NS.Picker.NONE end
                local a = Registry:GetPos(el).anchor
                return a and a.fallback and a.fallback.target or NS.Picker.NONE
            end,
            set = function(targetId)
                local el = po.el; if not el then return end
                if targetId == NS.Picker.NONE then Sess:ClearFallback(el) else Sess:SetFallback(el, targetId) end
            end,
        },
    })
    ui.backupRow:SetPoint("TOPLEFT", 0, rowY(3))
    ui.backupRow.picker:SetDisplayOverride(L["None"])















    local POINT_OPTS = { _order = POINTS }
    for _, p in ipairs(POINTS) do POINT_OPTS[p] = p end
    ui.specOptions = {
        outside = {
            { _order = { "right", "left", "top", "bottom" },
              right = L["Right"], left = L["Left"], top = L["Top"], bottom = L["Bottom"] },
            { _order = { "start", "center", "end" },
              start = L["Start"], center = L["Center"], ["end"] = L["End"] },
        },
        point = { POINT_OPTS, POINT_OPTS },
    }

    local function specDropdown(slot)
        return {
            inline = true, options = ui.specOptions.outside[slot],


            optionsFunc = function()
                po:AutoPin()
                return ui.specOptions[specModeOf(po.el)][slot]
            end,
            get = function()
                local el = po.el
                local key = SPEC_KEYS[specModeOf(el)][slot]
                if not el then return SPEC_FALLBACK[key] end
                local a = Registry:GetPos(el).anchor
                return (a and a[key]) or SPEC_FALLBACK[key]
            end,
            set = function(v)
                local el = po.el; if not el then return end
                Sess:SetAnchorSpec(el, { [SPEC_KEYS[specModeOf(el)][slot]] = v })
            end,
        }
    end

    ui.edgeRow = pickerRow(ac, { label = L["Edge"], dropdown = specDropdown(1) })
    ui.edgeRow:SetPoint("TOPLEFT", 0, rowY(1))
    ui.alignRow = pickerRow(ac, { label = L["Align"], dropdown = specDropdown(2) })
    ui.alignRow:SetPoint("TOPLEFT", 0, rowY(2))
    ui.specMode = "outside"







    ui.mirrorRow = CreateFrame("Frame", nil, ac)
    ui.mirrorRow:SetSize(ACW, ROW_H)
    ui.mirrorRow:SetPoint("TOPLEFT", 0, rowY(4))
    ui.mirrorRow.label = UI:CreateLabel(ui.mirrorRow, { text = L["Mirror"], size = 10, color = UI.Colors.textDim })
    ui.mirrorRow.label:SetWordWrap(false)
    ui.mirrorRow.label:SetPoint("LEFT", 0, 0)
    local function mirrorToggle(axis, title, line)
        local cb = UI:CreateCheckbox(ui.mirrorRow, {
            label = axis == "X" and L["X"] or L["Y"], size = MIRROR_BOX,
            tooltip = { title = title, lines = { line, L["0 on Mirror Position is the centre of the screen."] } },
            get = function()
                local el = po.el
                local a = el and Registry:GetPos(el).anchor
                return a and a["mirror" .. axis] and true or false
            end,
            set = function(v)
                local el = po.el; if not el then return end
                po:AutoPin()
                Sess:SetMirror(el, axis, v)
            end,
        })
        cb:SetSize(MIRROR_CELL, ROW_H)
        return cb
    end
    ui.mirrorX = mirrorToggle("X", L["Mirror X"],
        L["Moves the opposite way to its target left and right, mirrored across a vertical centre line."])
    ui.mirrorX:SetPoint("LEFT", ui.mirrorRow.label, "RIGHT", TIGHT, 0)
    ui.mirrorY = mirrorToggle("Y", L["Mirror Y"],
        L["Moves the opposite way to its target up and down, mirrored across a horizontal centre line."])
    ui.mirrorY:SetPoint("LEFT", ui.mirrorX, "RIGHT", TIGHT, 0)





    local rest = CreateFrame("Frame", nil, body)
    rest:SetWidth(CW)
    rest:SetPoint("TOPLEFT", 0, 0)
    ui.rest = rest

    local y = 0

    local function row(h, gap) local cur = y; y = y - h - (gap or GAP); return cur end





    local ry = row(20)
    ui.xyRow = CreateFrame("Frame", nil, rest)
    ui.xyRow:SetSize(CW, 20)
    ui.xyRow:SetPoint("TOP", rest, "TOP", 0, ry)
    ui.xLabel = UI:CreateLabel(ui.xyRow, { text = L["X"], size = 11, justify = "RIGHT" })
    ui.xLabel:SetPoint("LEFT", 0, 0)
    ui.xBox = UI:CreateEditBox(ui.xyRow, {
        width = BOX_W, numeric = true,
        get = function()
            local el = po.el; if not el then return 0 end

            local x = Solver.Readout(Registry:GetPos(el))
            return x
        end,
        onCommit = function(v)
            local el = po.el
            if el then Sess:SetXY(el, v, tonumber(ui.yBox:GetText()) or 0) end
        end,
    })
    ui.xBox:SetPoint("LEFT", ui.xLabel, "RIGHT", TIGHT - 2, 0)
    ui.yLabel = UI:CreateLabel(ui.xyRow, { text = L["Y"], size = 11, justify = "RIGHT" })
    ui.yLabel:SetPoint("LEFT", ui.xBox, "RIGHT", GAP, 0)
    ui.yBox = UI:CreateEditBox(ui.xyRow, {
        width = BOX_W, numeric = true,
        get = function()
            local el = po.el; if not el then return 0 end
            local _, y = Solver.Readout(Registry:GetPos(el))
            return y
        end,
        onCommit = function(v)
            local el = po.el
            if el then Sess:SetXY(el, tonumber(ui.xBox:GetText()) or 0, v) end
        end,
    })
    ui.yBox:SetPoint("LEFT", ui.yLabel, "RIGHT", TIGHT - 2, 0)



    for _, box in ipairs({ ui.xBox, ui.yBox }) do
        box:HookScript("OnEditFocusGained", function() po:AutoPin() end)
    end


    local function mirrorTip(box, axis)
        box:HookScript("OnEnter", function(self)
            local el = po.el
            local a = el and Registry:GetPos(el).anchor
            if not (a and a["mirror" .. axis]) then return end
            UI:ShowTooltip(self, { title = L["Mirror Position"], lines = {
                L["Where the centre line sits that this element and its target mirror around."],
                L["0 on Mirror Position is the centre of the screen."] } })
        end)
        box:HookScript("OnLeave", function() UI:HideTooltip() end)
    end
    mirrorTip(ui.xBox, "X")
    mirrorTip(ui.yBox, "Y")




    local clusterH = max(NUDGE_CELL * 3, DOT * 3 + DOT_GAP * 2)
    local ny = row(clusterH)
    local half = CW / 2

    ui.nudge = CreateFrame("Frame", nil, rest)
    ui.nudge:SetSize(NUDGE_CELL * 3, NUDGE_CELL * 3)
    ui.nudge:SetPoint("CENTER", rest, "TOPLEFT", half / 2, ny - clusterH / 2)
    local ARROWS = {
        { "expand_less",   0,  1, 1, 0 },
        { "chevron_left", -1,  0, 0, 1 },
        { "chevron_right", 1,  0, 2, 1 },
        { "expand_more",   0, -1, 1, 2 },
    }
    ui.nudgeButtons = {}
    for i, a in ipairs(ARROWS) do
        local icon, dx, dy, col, rowi = a[1], a[2], a[3], a[4], a[5]
        local b = UI:CreateGlyphButton(ui.nudge, {
            texture = UI.MEDIA .. "Icons\\" .. icon .. ".png", size = NUDGE_CELL, iconSize = NUDGE_ICON,
            onClick = function()
                local el = po.el
                if not el then return end



                po:AutoPin()
                Sess:Nudge(el, dx * step(), dy * step())
            end,
            tooltip = { title = L["Nudge"], lines = { L["Hold Shift for 10 units, Ctrl for 100."] } },
        })
        b:SetPoint("TOPLEFT", col * NUDGE_CELL, -rowi * NUDGE_CELL)
        ui.nudgeButtons[i] = b
    end

    ui.picker = CreateFrame("Frame", nil, rest)
    ui.picker:SetSize(DOT * 3 + DOT_GAP * 2, DOT * 3 + DOT_GAP * 2)
    ui.picker:SetPoint("CENTER", rest, "TOPLEFT", half + half / 2, ny - clusterH / 2)
    ui.points = {}
    for i, point in ipairs(POINTS) do
        local col, rowi = (i - 1) % 3, floor((i - 1) / 3)
        local b = UI:CreateButton(ui.picker, {
            width = DOT, height = DOT,
            onClick = function()
                local el = po.el
                if not el then return end
                po:AutoPin()
                Sess:SetAnchorPoint(el, point)
            end,
            tooltip = point,
        })
        b:SetPoint("TOPLEFT", col * (DOT + DOT_GAP), -rowi * (DOT + DOT_GAP))
        b.point = point
        ui.points[i] = b
    end


    local acts = buttonRow(rest, row(BTN_H), BTN_H, {
        { text = L["Center"], onClick = function() local el = po.el; if el then Sess:Center(el) end end },
        { text = L["Reset"],  onClick = function() local el = po.el; if el then Sess:Reset(el) end end },
        { text = L["Detach"], onClick = function() local el = po.el; if el then Sess:Detach(el) end end },
    })
    ui.btnCenter, ui.btnReset, ui.btnDetach = acts[1], acts[2], acts[3]






    local verbW = VERB_CELL * #VERBS
    for i, v in ipairs(VERBS) do
        if i > 1 then verbW = verbW + (v.split and VERB_SEP or TIGHT) end
    end
    local vy = row(BTN_H)
    ui.verbs = CreateFrame("Frame", nil, rest)
    ui.verbs:SetSize(verbW, BTN_H)
    ui.verbs:SetPoint("TOP", rest, "TOPLEFT", CW / 2, vy)
    ui.verbButtons = {}
    local vx = 0
    for i, v in ipairs(VERBS) do
        if i > 1 then vx = vx + (v.split and VERB_SEP or TIGHT) end
        local b = UI:CreateGlyphButton(ui.verbs, {
            texture = v.icon, width = VERB_CELL, height = BTN_H, iconSize = VERB_ICON,


            tooltip = { title = L[v.tip], lines = v.desc and { L[v.desc] } or nil },


            onClick = v.onClick,
        })
        b:SetPoint("TOPLEFT", vx, 0)
        ui[v.key] = b
        ui.verbButtons[i] = b
        vx = vx + VERB_CELL
    end










    ui.btnCopy = UI:CreateButton(rest, {
        text = "", width = CW, height = BTN_H, fitText = false,
        onClick = function() local el = po.el; if el then Sess:CopyToTwin(el) end end,
    })
    ui.btnCopy:SetPoint("TOPLEFT", 0, row(BTN_H, 0))
    ui.btnCopy:Hide()




    ui.restFullH = -y
    ui.restBaseH = ui.restFullH - BTN_H - GAP
    rest:SetHeight(ui.restBaseH)
end







local function refreshInstance(po)
    if po.closed or not po.ui then return end
    local el = po.elId and Registry:Get(po.elId) or nil
    if not el then return end
    po.el = el
    local ui = po.ui
    local pos = Registry:GetPos(el)

    local addon = Registry:GetAddon(el.addon)
    local icon = addon and addon.icon or DEFAULT_ICON
    po:SetHeader(el.title, icon)


    if po.iconTex and po.iconTex:SetTexture(icon) == false then po.iconTex:SetTexture(DEFAULT_ICON) end
    ui.addon:SetText(addon and addon.title or el.addon)

    local top = layoutContent(ui, el.openSettings ~= nil)

    local a = pos.anchor
    if a then





        local active = Registry:ActiveAnchor(el)
        local blk = active or a
        local target = Registry:GetTarget(blk.target)
        local text = target and target.title or L["(unavailable)"]
        if active ~= nil and active == a.fallback then text = L["(backup)"] .. " " .. text end
        ui.targetRow.picker:SetDisplayOverride(text)

        ui.xLabel:SetText(a.mirrorX and L["Mirror Position"] or L["Offset X"])
        ui.yLabel:SetText(a.mirrorY and L["Mirror Position"] or L["Offset Y"])
        ui.btnDetach:SetEnabled(true)
        for _, b in ipairs(ui.points) do b:Hide() end
    else
        ui.targetRow.picker:SetDisplayOverride(unanchoredCaption())
        ui.xLabel:SetText(L["X"]); ui.yLabel:SetText(L["Y"])
        ui.btnDetach:SetEnabled(false)
        local cur = pos.point or "CENTER"
        for _, b in ipairs(ui.points) do


            b:SetShown(not el.pointLocked)
            b:SetActive(b.point == cur)
        end
    end




    local ftext = L["None"]
    local fb = a and a.fallback
    if fb then
        local ft = Registry:GetTarget(fb.target)
        ftext = ft and ft.title or L["(unavailable)"]
        if ft and not Registry:IsTargetAvailable(ft) then ftext = ftext .. " " .. L["(hidden)"] end
    end
    ui.backupRow.picker:SetDisplayOverride(ftext)




    local mode = specModeOf(el)
    if ui.specMode ~= mode then
        ui.specMode = mode
        ui.edgeRow.label:SetText(mode == "point" and L["Point"] or L["Edge"])
        ui.alignRow.label:SetText(mode == "point" and L["Rel point"] or L["Align"])
        ui.edgeRow.picker:RebuildOptions(ui.specOptions[mode][1])
        ui.alignRow.picker:RebuildOptions(ui.specOptions[mode][2])
    else
        ui.edgeRow.picker:UpdateText(); ui.alignRow.picker:UpdateText()
    end



    local anchored = a ~= nil
    setRowEnabled(ui.backupRow, anchored)
    setRowEnabled(ui.edgeRow, anchored)
    setRowEnabled(ui.alignRow, anchored)

    ui.mirrorRow.label:SetAlpha(anchored and 1 or DISABLED_ALPHA)
    ui.mirrorX:SetEnabled(anchored); ui.mirrorY:SetEnabled(anchored)
    ui.mirrorX:Refresh(); ui.mirrorY:Refresh()




    refreshVerbs(po)

    local blockH = layoutAnchorBlock(ui)

    layoutXY(ui)
    ui.xBox:Refresh(); ui.yBox:Refresh()



    local twin = el.twin and Registry:Get(el.twin) or nil
    local restH
    if twin then
        ui.btnCopy:SetText(format(L["Copy to %s"], twin.title))
        ui.btnCopy:Show()
        restH = ui.restFullH
    else
        ui.btnCopy:Hide()
        restH = ui.restBaseH
    end
    ui.rest:SetHeight(restH)
    ui.body:SetHeight(blockH + restH)
    po.content:SetHeight(top + blockH + restH)
    po:Resize()
end









local function chromeScale()
    return NS.ChromeScale and NS:ChromeScale() or 1
end





local function ratioOf(fr)
    local fe = fr and fr.GetEffectiveScale and fr:GetEffectiveScale()
    local ue = UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()
    if type(fe) == "number" and type(ue) == "number" and ue > 0 then return fe / ue end
    return 1
end

local function rectOf(fr)
    local cx, cy = fr:GetCenter()
    if not cx then return nil end
    local ux, uy = UIParent:GetCenter()
    local k = ratioOf(fr)
    return { x = cx * k - ux, y = cy * k - uy, w = (fr:GetWidth() or 0) * k, h = (fr:GetHeight() or 0) * k }
end

local function autoSide(po, proxy)
    local pr = rectOf(proxy)
    if not pr then return nil end
    local obstacles = {}
    for _, b in pairs(Proxy.proxies) do
        if b ~= proxy and b:IsShown() then
            local r = rectOf(b)
            if r then obstacles[#obstacles + 1] = r end
        end
    end
    if Proxy.legend and Proxy.legend:IsShown() then
        local r = rectOf(Proxy.legend)
        if r then obstacles[#obstacles + 1] = r end
    end


    local k = ratioOf(po.frame)
    return Solver.BestDockSide(pr, W * k, (po.frame:GetHeight() or 0) * k, DOCK_GAP, obstacles,
        UIParent:GetWidth(), UIParent:GetHeight())
end

local function dockSide(po, proxy)
    local side = NS.db.panelSide
    if side == "left" or side == "right" then return side end
    side = autoSide(po, proxy)
    if not side then

        side = ((proxy:GetRight() or 0) + DOCK_GAP + W * ratioOf(po.frame) > (UIParent:GetRight() or 0)) and "left" or "right"
    end
    return side
end







function Pn:OnClose(po, reason)
    for i = #self.live, 1, -1 do
        if self.live[i] == po then tremove(self.live, i) end
    end
    local wasFollowing = (self.following == po)
    if wasFollowing then self.following = nil end



    if reason == "cross" and wasFollowing and Sess.selected then
        Sess:Select(nil)
    end


    Proxy:Highlight(Sess.selected)
end












function Pn:RefreshVerbs()
    for _, po in ipairs(self.live) do
        if not po.closed then refreshVerbs(po) end
    end
end

function Pn:IsElementPinned(id)
    if not id then return false end
    for _, po in ipairs(self.live) do
        if not po.closed and po.elId == id and po:IsPinned() then return true end
    end
    return false
end

function Pn:Create()
    local po = UI:CreatePopout({
        key = POPOUT_KEY,


        family = POPOUT_KEY,
        pinnable = true,
        parent = Proxy:GetUnlockFrame(),
        width = CW,
        build = buildPanel,
        canAutoPin = function() return NS.db.autoPinPanels end,




        recyclePinned = true,


        tetherSource = function(p) return p.elId and Proxy.proxies[p.elId] or nil end,
        onClose = function(p, reason) Pn:OnClose(p, reason) end,
        onPin = function(p)





            if Pn.following == p then Pn.following = nil end



            Proxy:Highlight(Sess.selected)
        end,
    })




    if po.frame and po.frame.SetScale then po.frame:SetScale(chromeScale()) end
    local found = false
    for _, other in ipairs(self.live) do if other == po then found = true end end
    if not found then self.live[#self.live + 1] = po end
    return po
end



function Pn:ApplyChromeScale()
    local s = chromeScale()
    for _, po in ipairs(self.live) do
        if not po.closed and po.frame and po.frame.SetScale then po.frame:SetScale(s) end
    end
    if Sess:IsActive() and not Sess:IsSuspended() then self:Refresh() end
end


local function hideInstance(po)
    if not po then return end
    NS.Fx.Cancel(po.frame)
    po.frame:Hide()


    po:HideChrome()
end




function Pn:Hide()
    for _, po in ipairs(self.live) do hideInstance(po) end
end





function Pn:HideFollowing()
    hideInstance(self.following)
end



function Pn:CloseAll()
    local list = {}
    for i, po in ipairs(self.live) do list[i] = po end
    self.following = nil
    for _, po in ipairs(list) do
        po:Close("api")
        hideInstance(po)
    end
    wipe(self.live)
end



function Pn:Refresh()
    if not Sess:IsActive() then self:CloseAll() return end
    if Sess:IsSuspended() then self:Hide() return end




    for i = #self.live, 1, -1 do
        local po = self.live[i]
        if po.closed then
            tremove(self.live, i)
        elseif po:IsPinned() and not (po.elId and Registry:Get(po.elId) and Proxy.proxies[po.elId]) then
            po:Close("api")
        end
    end

    local el = Sess.selected and Registry:Get(Sess.selected) or nil
    local proxy = el and Proxy.proxies[el.id] or nil

    local fo = self.following


    if fo and (fo.closed or fo:IsPinned()) then fo = nil; self.following = nil end

    local want = (el and proxy and proxy:IsShown()) and true or false






    if want then
        for _, po in ipairs(self.live) do
            if po ~= fo and po.elId == el.id then want = false break end
        end
    end

    if not want then
        if fo then self.following = nil; fo:Close("api") end
        fo = nil
    else
        if not fo then fo = self:Create(); self.following = fo end
        fo.elId, fo.el = el.id, el
    end

    for _, po in ipairs(self.live) do refreshInstance(po) end



    if fo and not fo.closed and self.following == fo then
        fo:Follow(proxy, { side = dockSide(fo, proxy) })
    end


    for _, po in ipairs(self.live) do
        if po ~= self.following and not po.closed and not po.frame:IsShown() then po.frame:Show() end
    end
end





if NS.Lib.RegisterCallback then
    NS.Lib.RegisterCallback(Pn, "Locked", function() Pn:CloseAll() end)
end
