


local DF = DandersFrames
local GUI = DF.GUI
local L = DF.L

local ipairs, pairs, type, tostring = ipairs, pairs, type, tostring
local format = string.format
local CreateFrame = CreateFrame

































local GF = {}
GUI.GroupFrames = GF

function GF.PartyOn()
    local db = DF.db
    return not db or db.partyEnabled ~= false
end

function GF.RaidOn()
    local db = DF.db
    return not db or db.raidEnabled ~= false
end

function GF.MasterOn()
    return GF.PartyOn() or GF.RaidOn()
end

local function PromptReload()
    if DF.PromptReloadIfEnableFlagsChanged then
        DF:PromptReloadIfEnableFlagsChanged(
            L["Enabling or disabling a frame mode requires a UI reload to take effect.\n\nReload now?"])
    end
end

function GF.SetMaster(on)
    local db = DF.db
    if not db then return end
    if on then
        if GF.MasterOn() then return end
        local stash = db._groupFramesRestore
        local party, raid = true, true
        if type(stash) == "table" and (stash.party or stash.raid) then
            party, raid = stash.party and true or false, stash.raid and true or false
        end
        db.partyEnabled, db.raidEnabled = party, raid
        db._groupFramesRestore = nil
    else
        if not GF.MasterOn() then return end
        db._groupFramesRestore = { party = GF.PartyOn(), raid = GF.RaidOn() }
        db.partyEnabled, db.raidEnabled = false, false
    end
    PromptReload()
end


function GF.SetMode(mode, on)
    local db = DF.db
    if not db then return end
    db[(mode == "raid") and "raidEnabled" or "partyEnabled"] = on and true or false
    if on then db._groupFramesRestore = nil end
    PromptReload()
end




function GF.Settle()
    local db = DF.db
    if db and GF.MasterOn() then db._groupFramesRestore = nil end
end










local function ClickCastOn()
    local CC = DF.ClickCast
    return CC and CC.db and CC.db.enabled and true or false
end

local SWITCHES = {
    group = function(on, _, onDone)
        GF.SetMaster(on)
        if onDone then onDone() end
    end,


    clicks = function(on, checkbox, onDone)
        local CC = DF.ClickCast
        if CC and CC.RequestEnabled then
            CC:RequestEnabled(on, checkbox, onDone)
        end
    end,
}

local function SwitchFor(def)
    return def.setEnabled or SWITCHES[def.id]
end


















local SUBS = {
    group = function()
        local out = {}
        for _, mode in ipairs({ "party", "raid" }) do
            local m = mode
            out[#out + 1] = {
                key = m,
                label = (m == "raid") and L["Raid Frames"] or L["Party Frames"],
                accent = GUI.GetThemeColorFor and GUI.GetThemeColorFor(m == "raid") or nil,
                isOn = (m == "raid") and GF.RaidOn or GF.PartyOn,
                setOn = function(on) GF.SetMode(m, on) end,
                openModule = "group", openTab = m,
            }
        end
        return out
    end,
}



function GUI:ModuleSubSwitches(def)
    if type(def) == "string" then def = GUI:GetModule(def) end
    local fn = def and (def.subSwitches or SUBS[def.id])
    if type(fn) ~= "function" then return {} end
    local ok, list = pcall(fn)
    return (ok and type(list) == "table") and list or {}
end








local function FoldKey(id) return "modules:" .. tostring(id) end

function GUI:IsModuleListFolded(id)
    local store = GUI.GetCollapsedGroups and GUI:GetCollapsedGroups()
    return (store and store[FoldKey(id)]) and true or false
end

function GUI:SetModuleListFolded(id, folded)
    local store = GUI.GetCollapsedGroups and GUI:GetCollapsedGroups()
    if not store then return end
    store[FoldKey(id)] = folded and true or nil
end




function GUI:ModulesPageModel()
    local on, off, soon = {}, {}, {}
    for _, def in ipairs(GUI:GetModules()) do
        if def.comingSoon then
            soon[#soon + 1] = def
        elseif SwitchFor(def) then
            if GUI:IsModuleOn(def) then on[#on + 1] = def else off[#off + 1] = def end
        end
    end
    return on, off, soon
end









local MAX_W = 900
local ROW_H, SUB_H = 40, 32
local GAP = 9
local ROW_GAP = 4
local ICON_BOX, ICON_GLYPH = 30, 18
local FOLD_W = 22
local BOX_X = FOLD_W + 2
local NAME_X = BOX_X + ICON_BOX + 12
local SUB_INDENT = NAME_X - 12
local SWITCH_W, SWITCH_H = 32, 16
local ICONS = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\"
local C = GUI.Colors

local view
local W = {}
local rows = {}
local headers = {}

local function Tint(fs, c, a)
    fs:SetTextColor(c.r, c.g, c.b, a or 1)
end

local function RGBA(c, a)
    return { c.r, c.g, c.b, a or 1 }
end

local function Label(parent, size, color)
    local fs = parent:CreateFontString(nil, "OVERLAY", "DFFontHighlight")
    GUI:SetSettingsFont(fs, size)
    fs:SetJustifyH("LEFT")
    Tint(fs, color or C.text)
    return fs
end

local function ModAccent(def)
    local a = def and def.accent
    if type(a) == "function" then a = a() end
    return a or GUI:GetAccent()
end


local function Gold()
    local g = GUI.GetToneColor and GUI:GetToneColor("caution") or nil
    if g then return { r = g[1] or g.r, g = g[2] or g.g, b = g[3] or g.b } end
    return C.notice
end

local function RefreshAll()
    if GUI.RefreshModulesView then GUI:RefreshModulesView() end
    if GUI.RefreshModuleShell then GUI:RefreshModuleShell() end
    local CC = DF.ClickCast
    if CC and CC.headerEnableCb and CC.headerEnableCb.Refresh then CC.headerEnableCb:Refresh() end
end










local BULLET = "\226\128\162 "



local function ResetLines(reset, field)
    local fn = reset and reset[field]
    if type(fn) ~= "function" then return {} end
    local ok, lines = pcall(fn)
    return (ok and type(lines) == "table") and lines or {}
end
GUI.ModuleResetLines = ResetLines




function GUI:ModuleResetBlocked()
    if InCombatLockdown() then return L["Cannot use this action in combat."] end
    local APU = DF.AutoProfilesUI
    if APU and APU.IsEditing and APU:IsEditing() then return L["Finish editing the auto layout first."] end
    return nil
end








function GUI:ModuleResetMessage(def)
    local reset = GUI:GetModuleReset(def)
    if not reset then return nil end
    local out = { L["These go back to their defaults:"] }
    for _, line in ipairs(ResetLines(reset, "covers")) do out[#out + 1] = BULLET .. tostring(line) end
    for _, line in ipairs(ResetLines(reset, "keeps")) do
        out[#out + 1] = format(L["Not reset: %s"], tostring(line))
    end
    out[#out + 1] = ""
    local scope
    if type(reset.scope) == "function" then
        local ok, s = pcall(reset.scope)
        if ok and type(s) == "string" and s ~= "" then scope = s end
    end
    out[#out + 1] = scope or format(L["Only the current profile, %s, is reset. Your other profiles are untouched."],
        tostring(DF.GetCurrentProfile and DF:GetCurrentProfile() or ""))
    out[#out + 1] = format(L["To keep a copy, export it first: %s > %s."], L["Profiles"], L["Import/Export"])
    out[#out + 1] = ""
    local last = L["This cannot be undone."]
    if GUI.ToneHex then last = format("|c%s%s|r", GUI:ToneHex("danger"), last) end
    out[#out + 1] = last
    return table.concat(out, "\n")
end





function GUI:RunModuleReset(def)
    if type(def) == "string" then def = GUI:GetModule(def) end
    local reset = GUI:GetModuleReset(def)
    if not reset then return false end
    local blocked = GUI:ModuleResetBlocked()
    if blocked then
        DF:Err(blocked)
        return false
    end
    local function go()

        local again = GUI:ModuleResetBlocked()
        if again then
            DF:Err(again)
            return
        end
        reset.run()
        RefreshAll()
        if GUI.RefreshHomeView then GUI:RefreshHomeView() end
    end
    local B = DF.MoverBridge
    if B and B.IsSessionActive and B:IsSessionActive() and B.EndSessionThen then
        B:EndSessionThen(go)
    else
        go()
    end
    return true
end


function GUI:ConfirmModuleReset(def)
    if type(def) == "string" then def = GUI:GetModule(def) end
    if not GUI:GetModuleReset(def) then return false end
    local blocked = GUI:ModuleResetBlocked()
    if blocked then
        DF:Err(blocked)
        return false
    end
    DF:ShowPopupAlert({
        title = format(L["Reset %s?"], GUI:ModuleLabel(def) or ""),
        tone = "danger",
        message = GUI:ModuleResetMessage(def),
        buttons = {
            { label = L["Reset"], tone = "danger", onClick = function()



                C_Timer.After(0, function() GUI:RunModuleReset(def) end)
            end },
            { label = L["Cancel"] },
        },
    })
    return true
end





local function MakeRow(sub)
    local row = CreateFrame("Frame", nil, view.body)
    row:SetHeight(sub and SUB_H or ROW_H)
    row.plate = GUI:CreateRoundedSurface(row, { radius = 6, fill = RGBA(C.panel, 1), border = RGBA(C.border, 0.7) })

    local x = 12
    if not sub then

        local fold = GUI:CreateGlyphButton(row, {
            texture = ICONS .. "expand_more.png", size = 16, width = FOLD_W, height = ROW_H,
            onClick = function() if row.onFold then row.onFold() end end,
        })
        fold:SetPoint("LEFT", row, "LEFT", 2, 0)
        fold:Hide()
        row.Fold = fold

        local box = CreateFrame("Frame", nil, row)
        box:SetSize(ICON_BOX, ICON_BOX)
        box:SetPoint("LEFT", row, "LEFT", BOX_X, 0)
        box.surface = GUI:CreateRoundedSurface(box, { radius = 6, border = false, fill = RGBA(C.text, 0.05) })
        local icon = box:CreateTexture(nil, "ARTWORK")
        icon:SetSize(ICON_GLYPH, ICON_GLYPH)
        icon:SetPoint("CENTER", box, "CENTER", 0, 0)
        row.Box, row.Icon = box, icon
        x = NAME_X
    else

        row:EnableMouse(true)
        row:SetScript("OnEnter", function(self)
            if self.disabledReason then
                GUI:ShowTooltip(self, { title = self.disabledTitle, lines = { self.disabledReason } })
            end
        end)
        row:SetScript("OnLeave", function() GUI:HideTooltip() end)
    end

    local open = CreateFrame("Button", nil, row, "BackdropTemplate")
    GUI:StyleButton(open, { text = L["Open"], width = 62, height = 24, rounded = true })
    open:SetPoint("RIGHT", row, "RIGHT", -10, 0)
    open:SetScript("OnClick", function(self)

        if self.target and not GUI:IsModulePickLocked(self.target, self.targetTab) then
            GUI:SelectModule(self.target, self.targetTab)
        end
    end)
    row.Open = open



    local switch = GUI:CreateSwitch(row, {
        rounded = true, width = SWITCH_W, height = SWITCH_H,
        accent = function() return row.switchAccent end,
        onToggle = function(want) if row.onSwitch then row.onSwitch(want, row.Switch) end end,
    })
    switch:SetPoint("RIGHT", open, "LEFT", -12, 0)
    row.Switch = switch






    if not sub then
        local reset = CreateFrame("Button", nil, row, "BackdropTemplate")
        GUI:StyleButton(reset, { text = L["Reset"], width = 56, height = 24, rounded = true, tone = "danger" })
        reset:SetPoint("RIGHT", switch, "LEFT", -12, 0)
        reset:SetScript("OnClick", function(self)
            if self.def then GUI:ConfirmModuleReset(self.def) end
        end)

        reset:HookScript("OnEnter", function(self)
            local r = self.def and GUI:GetModuleReset(self.def)
            if r then GUI:ShowTooltip(self, { title = L["Reset to Defaults"], lines = ResetLines(r, "covers") }) end
        end)
        reset:HookScript("OnLeave", function() GUI:HideTooltip() end)
        reset:Hide()
        row.Reset = reset
    end


    local soon = Label(row, 10, Gold())
    soon:SetPoint("RIGHT", open, "LEFT", -12, 0)
    soon:Hide()
    row.Soon = soon

    local status = Label(row, 11, C.textDim)
    status:SetPoint("RIGHT", switch, "LEFT", -12, 0)
    status:SetJustifyH("RIGHT")
    status:SetWordWrap(false)
    row.Status = status

    local name = Label(row, sub and 12 or 13, C.text)
    name:SetWordWrap(false)
    row.Name = name
    if sub then
        name:SetPoint("LEFT", row, "LEFT", x, 0)
        name:SetPoint("RIGHT", status, "LEFT", -10, 0)
    else
        name:SetPoint("BOTTOMLEFT", row, "LEFT", x, 1)
        name:SetPoint("RIGHT", status, "LEFT", -10, 0)
        local desc = Label(row, 11, C.textDim)
        desc:SetPoint("TOPLEFT", row, "LEFT", x, -2)
        desc:SetPoint("RIGHT", status, "LEFT", -10, 0)
        desc:SetWordWrap(false)
        row.Desc = desc
    end
    return row
end

local function GetRow(key, sub)
    local row = rows[key]
    if not row then
        row = MakeRow(sub)
        rows[key] = row
    end
    return row
end


local function GetHeader(key)
    local h = headers[key]
    if not h then
        h = Label(view.body, 11, C.textCaption or C.textDim)
        h.Count = Label(view.body, 11, C.textDim)
        h.Count:SetPoint("BOTTOMLEFT", h, "BOTTOMRIGHT", 6, 0)
        headers[key] = h
    end
    return h
end


local function PaintPlate(row, on)
    row.plate:SetFillShown(on and true or false)
    local b = C.border
    row.plate:SetBorderColor(b.r, b.g, b.b, 0.7)
end


local function PaintModuleRow(row, def, on, soon)
    local a = ModAccent(def)
    PaintPlate(row, on)
    row.Icon:SetTexture(def.icon)
    if on then
        row.Box.surface:SetFillColor(a.r, a.g, a.b, 0.18)
        row.Icon:SetVertexColor(a.r, a.g, a.b)
        row.Icon:SetAlpha(1)
    else
        row.Box.surface:SetFillColor(C.text.r, C.text.g, C.text.b, 0.05)
        row.Icon:SetVertexColor(C.textDim.r, C.textDim.g, C.textDim.b)
        row.Icon:SetAlpha(0.6)
    end
    row.Name:SetText(GUI:ModuleLabel(def) or "")
    row.Name:SetAlpha(on and 1 or 0.7)
    row.Desc:SetText(GUI:ModuleText(def, "description") or "")


    row.Status:SetText((on and not soon) and GUI:ModuleStatus(def) or "")
    local sw = not soon and SwitchFor(def)
    if sw then
        row.Switch:Show()
        row.switchAccent = a
        row.Switch:SetEnabled(true)
        row.Switch:SetChecked(on)
        row.onSwitch = function(want, checkbox) sw(want, checkbox, RefreshAll) end
    else
        row.Switch:Hide()
        row.onSwitch = nil
    end
    row.Soon:SetShown(soon and true or false)
    if soon then row.Soon:SetText(string.upper(L["Coming soon"])) end

    row.Open.target, row.Open.targetTab = def.id, nil
    row.Open:SetShown(on and not soon)
    row.Open:SetEnabled(on and not GUI:IsModulePickLocked(def.id))

    local hasReset = (not soon) and GUI:GetModuleReset(def) ~= nil
    row.Reset.def = hasReset and def or nil
    row.Reset:SetShown(hasReset)


    local APU = DF.AutoProfilesUI
    row.Reset:SetEnabled(not (APU and APU.IsEditing and APU:IsEditing()))
    row.Status:ClearAllPoints()
    row.Status:SetPoint("RIGHT", hasReset and row.Reset or row.Switch, "LEFT", -12, 0)
end



local function PaintFold(row, def, hasSubs)
    if not hasSubs then
        row.Fold:Hide()
        row.onFold = nil
        return
    end
    local folded = GUI:IsModuleListFolded(def.id)
    row.Fold:SetGlyph(ICONS .. (folded and "chevron_right.png" or "expand_more.png"))
    row.Fold:Show()
    row.onFold = function()
        GUI:SetModuleListFolded(def.id, not GUI:IsModuleListFolded(def.id))
        GUI:RefreshModulesView()
    end
end


local function PaintSubRow(row, def, e)
    local on = e.isOn and e.isOn() and true or false
    local off, reason = false, nil
    if e.disabled then off, reason = e.disabled() end
    off = off and true or false
    PaintPlate(row, on and not off)
    row.Name:SetText(e.label or "")
    row.Name:SetAlpha((on and not off) and 1 or 0.7)
    row.Status:SetText((not on and e.offStatus) and (e.offStatus() or "") or "")
    row.Soon:Hide()
    row.Switch:Show()
    row.switchAccent = e.accent or ModAccent(def)
    row.Switch:SetEnabled(not off)
    row.Switch:SetChecked(on)
    row.disabledTitle = off and e.label or nil
    row.disabledReason = off and reason or nil
    row.onSwitch = function(want)
        if e.setOn then e.setOn(want) end
        RefreshAll()
    end
    row.Open.target, row.Open.targetTab = e.openModule, e.openTab
    row.Open:SetShown(on and not off and e.openModule ~= nil)
    row.Open:SetEnabled(on and not off and e.openModule ~= nil
        and not GUI:IsModulePickLocked(e.openModule, e.openTab))
end

function GUI:RefreshModulesView()
    if not (view and view:IsShown()) then return end
    local w = view.scroll:GetWidth() or 0
    if w < 50 then return end
    local body = view.body
    body:SetWidth(w)
    local cw = math.min(w, MAX_W)
    local x0 = math.floor((w - cw) / 2)

    for _, row in pairs(rows) do row:Hide() end
    for _, h in pairs(headers) do h:Hide(); h.Count:Hide() end

    local y = 0
    W.title:ClearAllPoints()
    W.title:SetPoint("TOPLEFT", body, "TOPLEFT", x0, -y)
    y = y + 22 + 3
    W.lead:ClearAllPoints()
    W.lead:SetPoint("TOPLEFT", body, "TOPLEFT", x0, -y)
    W.lead:SetWidth(cw)
    y = y + (W.lead:GetStringHeight() or 14) + GAP + 6

    local on, off, soon = GUI:ModulesPageModel()
    local groups = {
        { key = "on",   label = L["On"],          list = on },
        { key = "off",  label = L["Off"],         list = off },
        { key = "soon", label = L["Coming soon"], list = soon },
    }
    for _, g in ipairs(groups) do
        if #g.list > 0 then
            local h = GetHeader(g.key)
            h:SetText(string.upper(g.label))
            h.Count:SetText(tostring(#g.list))
            h:ClearAllPoints()
            h:SetPoint("TOPLEFT", body, "TOPLEFT", x0, -y)
            h:Show()
            h.Count:Show()
            y = y + 14 + ROW_GAP
            for _, def in ipairs(g.list) do
                local isOn = g.key == "on"
                local row = GetRow(def.id, false)
                PaintModuleRow(row, def, isOn, g.key == "soon")



                local subs = (g.key ~= "soon") and GUI:ModuleSubSwitches(def) or {}
                PaintFold(row, def, #subs > 0)
                row:ClearAllPoints()
                row:SetPoint("TOPLEFT", body, "TOPLEFT", x0, -y)
                row:SetWidth(cw)
                row:Show()
                y = y + ROW_H + ROW_GAP
                if #subs > 0 and not GUI:IsModuleListFolded(def.id) then
                    for _, e in ipairs(subs) do
                        local sr = GetRow(def.id .. ":" .. tostring(e.key), true)
                        PaintSubRow(sr, def, e)
                        sr:ClearAllPoints()
                        sr:SetPoint("TOPLEFT", body, "TOPLEFT", x0 + SUB_INDENT, -y)
                        sr:SetWidth(cw - SUB_INDENT)
                        sr:Show()
                        y = y + SUB_H + ROW_GAP
                    end
                end
            end
            y = y - ROW_GAP + GAP
        end
    end


    local note = W.note
    note:ClearAllPoints()
    note:SetPoint("TOPLEFT", body, "TOPLEFT", x0, -y)
    note:SetWidth(cw)
    note.Text:SetWidth(cw - 12 - 18 - 8 - 12)
    local nh = math.max((note.Text:GetStringHeight() or 14), 18) + 16
    note:SetHeight(nh)
    y = y + nh + 8
    body:SetHeight(y)
end

local function Build()
    view = GUI:CreateModuleView(0)
    if not view then return nil end
    local body = view.body

    local title = Label(body, 17, C.text)
    title:SetText(L["Modules"])
    W.title = title

    local lead = Label(body, 12, C.textDim)
    lead:SetText(L["Turn off what you don't use. A module that is off is not set up, and its icon leaves the rail."])
    W.lead = lead

    local gold = Gold()
    local note = CreateFrame("Frame", nil, body)
    note.surface = GUI:CreateRoundedSurface(note, { radius = 6, fill = RGBA(gold, 0.08), border = RGBA(gold, 0.25) })
    local icon = note:CreateTexture(nil, "ARTWORK")
    icon:SetSize(18, 18)
    icon:SetPoint("LEFT", note, "LEFT", 12, 0)
    icon:SetTexture(ICONS .. "refresh.png")
    icon:SetVertexColor(gold.r, gold.g, gold.b)
    local text = Label(note, 11, C.textCaption or C.textDim)
    text:SetPoint("LEFT", icon, "RIGHT", 8, 0)
    text:SetText(L["Turning a module on or off takes effect after a reload. Its settings are kept either way."])
    note.Text = text
    W.note = note


    view:SetScript("OnSizeChanged", function() GUI:RefreshModulesView() end)
    return view
end

function GUI:ShowModulesView()
    if not view and not Build() then return end

    GF.Settle()
    view:Show()
    GUI:RefreshModulesView()
end

function GUI:HideModulesView()
    if view then view:Hide() end
end
