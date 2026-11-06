local _, ns = ...
local Widgets, L = ns.Widgets, ns.L

-- The Options page inside the window: one scrolling list built from the
-- definitions in Settings.lua (the window's own options, then each game's).

local OptionsView = {}
ns.OptionsView = OptionsView

local ROW_HEIGHT = { section = 30, check = 30, choice = 32, range = 32, button = 32 }
local DROPDOWN = "WowStyle1DropdownTemplate"

local function showTip(region, def)
    region:SetScript("OnEnter", function(owner)
        if not def.tip then return end
        GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
        GameTooltip:SetText(L[def.label], 1, 0.82, 0)
        GameTooltip:AddLine(L[def.tip], 1, 1, 1, true)
        GameTooltip:Show()
    end)
    region:SetScript("OnLeave", GameTooltip_Hide)
end

local function hasTemplate(name)
    return C_XMLUtil and C_XMLUtil.GetTemplateInfo and C_XMLUtil.GetTemplateInfo(name) ~= nil
end

-- A range option as a list of its allowed values, rounded to hundredths.
local function stops(def)
    local list = {}
    for i = 0, math.floor((def.max - def.min) / def.step + 0.5) do
        list[#list + 1] = math.floor((def.min + i * def.step) * 100 + 0.5) / 100
    end
    return list
end

local function closest(list, value)
    local at, gap = 1, math.huge
    for i, v in ipairs(list) do
        local d = math.abs(v - (value or 0))
        if d < gap then at, gap = i, d end
    end
    return at
end

-- { value, label } pairs for a choice or range option.
local function choicesOf(def)
    if def.kind == "choice" then return def.choices() end
    local list = {}
    for _, value in ipairs(stops(def)) do list[#list + 1] = { value, def.format(value) } end
    return list
end

local function isCurrent(def, value)
    local now = def.tbl[def.key]
    if type(value) == "number" then return math.abs((now or 0) - value) < 0.001 end
    return now == value
end

local function apply(def, value)
    def.tbl[def.key] = value
    if def.onChange then def.onChange(value) end
end

-- The option's choices as radio entries of a menu (a dropdown's, or the window's
-- Scale button's); set(value) applies the one picked.
function OptionsView.FillMenu(root, def, set)
    for _, choice in ipairs(choicesOf(def)) do
        root:CreateRadio(choice[2], function() return isCurrent(def, choice[1]) end, function() set(choice[1]) end)
    end
end

function OptionsView:Set(def, value)
    apply(def, value)
    self:Refresh()
end

-- One builder per kind of option. Each returns a row remembering the control
-- that shows the option's value.
local builders = {}

function builders.section(_, content, def, y)
    Widgets.LocalizedText(content, 14, "gold", def.label):SetPoint("TOPLEFT", 18, y - 6)
    local rule = content:CreateTexture(nil, "ARTWORK")
    rule:SetColorTexture(0.86, 0.66, 0.3, 0.25)
    rule:SetPoint("TOPLEFT", 18, y - 24)
    rule:SetPoint("TOPRIGHT", -8, y - 24)
    rule:SetHeight(1)
    return {}
end

function builders.check(_, content, def, y)
    local box = CreateFrame("CheckButton", nil, content, "UICheckButtonTemplate")
    box:SetSize(26, 26)
    box:SetPoint("TOPLEFT", 14, y)
    Widgets.LocalizedText(content, 12, "white", def.label):SetPoint("LEFT", box, "RIGHT", 6, 0)
    box:SetScript("OnClick", function(b)
        local on = b:GetChecked() and true or false
        Widgets.Click(on and "on" or "off")
        apply(def, on)
    end)
    showTip(box, def)
    return { check = box }
end

function builders.button(_, content, def, y)
    Widgets.LocalizedText(content, 12, "white", def.label):SetPoint("TOPLEFT", 20, y - 6)
    local button = Widgets.Button(content, 160, 24, def.button, function() def.onClick() end)
    button:SetPoint("TOPRIGHT", -8, y)
    showTip(button, def)
    return {}
end

local function picker(self, content, def, y)
    Widgets.LocalizedText(content, 12, "white", def.label):SetPoint("TOPLEFT", 20, y - 6)
    if hasTemplate(DROPDOWN) then
        local dropdown = CreateFrame("DropdownButton", nil, content, DROPDOWN)
        dropdown:SetWidth(210)
        dropdown:SetPoint("TOPRIGHT", -16, y)
        dropdown:SetupMenu(function(_, root)
            OptionsView.FillMenu(root, def, function(value) self:Set(def, value) end)
        end)
        showTip(dropdown, def)
        return { dropdown = dropdown }
    end
    local arrows = Widgets.Cycler(content, 210, function(dir) self:Step(def, dir) end)
    arrows:SetPoint("TOPRIGHT", -8, y)
    arrows:EnableMouse(true)
    showTip(arrows, def)
    return { cycler = arrows }
end
builders.choice, builders.range = picker, picker

-- The page covers the window's ground (`ground`) below its title band (`bandClear` deep), which
-- already names it, so the window keeps the main menu's size.
local MARGIN = 20

function OptionsView:Create(parent, ground, bandClear)
    local view = CreateFrame("Frame", nil, parent)
    view:SetPoint("TOPLEFT", ground, "TOPLEFT", 0, -bandClear)
    view:SetPoint("BOTTOMRIGHT", ground, "BOTTOMRIGHT")
    view:SetFrameLevel(parent:GetFrameLevel() + 5)
    view:Hide()
    self.view = view

    local panel = CreateFrame("Frame", nil, view)
    panel:SetPoint("TOPLEFT", MARGIN, -MARGIN)
    panel:SetPoint("BOTTOMRIGHT", -MARGIN, MARGIN)
    local shade = panel:CreateTexture(nil, "BACKGROUND")
    shade:SetAllPoints()
    shade:SetColorTexture(0, 0, 0, 0.32)
    Widgets.Rim(panel, panel)

    self.panel = panel
    self:BuildRows(panel)
    return view
end

-- The Esc > Options > AddOns page: the same rows on a canvas of our own, built
-- the first time it opens. Not a vertical layout: the settings search walks
-- those initializers, which taints it, and it then shows Blizzard's Discord
-- button and hits the protected C_Discord.IsUserOAuthed.
function OptionsView:CreatePage()
    local page = setmetatable({}, { __index = self })
    local frame = CreateFrame("Frame")
    -- born hidden, so Blizzard's Show on selecting the page fires OnShow
    frame:Hide()
    local built = false
    frame:SetScript("OnShow", function()
        if not built then
            built = true
            local title = Widgets.Text(frame, 20, "gold")
            title:SetPoint("TOPLEFT", 18, -12)
            title:SetText(L.TITLE)
            local panel = CreateFrame("Frame", nil, frame)
            panel:SetPoint("TOPLEFT", 0, -40)
            panel:SetPoint("BOTTOMRIGHT")
            page:BuildRows(panel)
        end
        page:Refresh()
    end)
    return frame
end

-- One scrolling list of rows inside `panel`.
function OptionsView:BuildRows(panel)
    local scroll = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 0, -6)
    scroll:SetPoint("BOTTOMRIGHT", -26, 6)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetWidth(panel:GetWidth() > 0 and panel:GetWidth() - 26 or 400)
    scroll:SetScrollChild(content)
    scroll:SetScript("OnSizeChanged", function(_, width) content:SetWidth(width) end)

    self.rows = {}
    local y = -4
    for _, def in ipairs(ns.Settings.Definitions()) do
        local row = builders[def.kind](self, content, def, y)
        row.def = def
        self.rows[#self.rows + 1] = row
        y = y - ROW_HEIGHT[def.kind]
    end
    content:SetHeight(-y + 8)
end

-- Without the dropdown template, the arrows step through the values.
function OptionsView:Step(def, dir)
    if def.kind == "choice" then
        local values = {}
        for _, choice in ipairs(def.choices()) do values[#values + 1] = choice[1] end
        apply(def, Widgets.Cycle(values, def.tbl[def.key], dir))
    else
        local list = stops(def)
        apply(def, list[math.max(1, math.min(#list, closest(list, def.tbl[def.key]) + dir))])
    end
    self:Refresh()
end

-- Shows the current value in every row.
function OptionsView:Refresh()
    for _, row in ipairs(self.rows) do
        local def = row.def
        if def.kind == "range" then
            -- a saved value off the grid snaps to the nearest stop
            local list = stops(def)
            local snapped = list[closest(list, def.tbl[def.key])]
            if math.abs(snapped - (def.tbl[def.key] or 0)) > 0.001 then apply(def, snapped) end
        end
        if row.check then
            row.check:SetChecked(def.tbl[def.key] and true or false)
        elseif row.dropdown then
            row.dropdown:GenerateMenu()
        elseif row.cycler then
            local value = def.tbl[def.key]
            local text = def.kind == "range" and def.format(value) or tostring(value)
            if def.kind == "choice" then
                for _, choice in ipairs(def.choices()) do
                    if choice[1] == value then text = choice[2] end
                end
            end
            row.cycler.label:SetText(text)
        end
    end
end

function OptionsView:Show()
    self:Refresh()
    self.view:Show()
end

function OptionsView:Hide()
    self.view:Hide()
end
