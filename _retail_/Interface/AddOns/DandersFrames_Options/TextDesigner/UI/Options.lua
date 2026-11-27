





local DF = DandersFrames

local L = DF.L









local C_BACKGROUND = DF.GUI.Colors.background
local C_BORDER     = DF.GUI.Colors.border
local C_TEXT       = DF.GUI.Colors.text
local C_TEXT_DIM   = DF.GUI.Colors.textDim



local C_RIGHT_PANEL_BG     = {r = 0.10, g = 0.10, b = 0.10, a = 1}
local C_RIGHT_PANEL_BORDER = {r = C_BORDER.r, g = C_BORDER.g, b = C_BORDER.b, a = 0.5}


local EDIT_BOX_ROW_H = 56




local TD_SPLIT_GAP, TD_LEFT_FLOOR = 6, 300
local tdPreviewNeed = TD_LEFT_FLOOR
local function TDSplitLeftWidth(total)



    if tdPreviewNeed <= TD_LEFT_FLOOR and DF.GUI.DesignerPreviewWidth then
        tdPreviewNeed = math.max(TD_LEFT_FLOOR, DF.GUI.DesignerPreviewWidth())
    end
    if total - TD_SPLIT_GAP - tdPreviewNeed < tdPreviewNeed then
        return math.floor((total - TD_SPLIT_GAP) / 2)
    end
    return tdPreviewNeed
end
local function TDSplitRightWidth(total) return total - TD_SPLIT_GAP - TDSplitLeftWidth(total) end



local CATEGORY_COLORS = {
    group    = {r = 0.65, g = 0.45, b = 0.95, a = 1},
    identity = {r = 0.55, g = 0.75, b = 0.95, a = 1},
    health   = {r = 0.95, g = 0.35, b = 0.35, a = 1},
    power    = {r = 0.35, g = 0.55, b = 0.95, a = 1},
    shields  = {r = 0.45, g = 0.85, b = 0.85, a = 1},
    status   = {r = 0.65, g = 0.65, b = 0.65, a = 1},
    threat   = {r = 0.95, g = 0.65, b = 0.25, a = 1},
}

local function ApplyBackdrop(frame, bg, border)
    if not frame.SetBackdrop then return end
    DF.GUI:CreateElementBackdrop(frame, {
    })
    if bg then
        frame:SetBackdropColor(bg.r, bg.g, bg.b, bg.a or 1)
    end
    if border then
        frame:SetBackdropBorderColor(border.r, border.g, border.b, border.a or 1)
    end
end





local CreateFrame = CreateFrame
local pairs, ipairs = pairs, ipairs








local CONTENT_CATEGORIES = {
    "group", "identity", "health", "power", "shields", "status", "threat", "shapes",
}


if DF.IS_FOREVER then table.insert(CONTENT_CATEGORIES, #CONTENT_CATEGORIES, "pet") end





local CONTENT_CATEGORY_LABELS = {}
local CONTENT_TYPES = {}

local function RefreshLocaleStrings()
    CONTENT_CATEGORY_LABELS = {
        identity = L["Identity & Roster"],
        health   = L["Health"],
        power    = L["Power"],
        shields  = L["Shields & Heals"],
        status   = L["Status"],
        threat   = L["Threat & Range"],
        group    = L["Group"],
        shapes   = L["Shapes"],
        pet      = L["Pet Happiness"],
    }

    CONTENT_TYPES = {

        { key = "name",              label = L["Name"],                       category = "identity" },
        { key = "class",             label = L["Class"],                      category = "identity" },
        { key = "group_number",      label = L["Group Number"],               category = "identity" },
        { key = "level",             label = L["Level"],                      category = "identity" },
        { key = "level_difficulty",  label = L["Level (Difficulty Color)"],   category = "identity" },
        { key = "classification",    label = L["Classification"],             category = "identity" },
        { key = "target_name",       label = L["Target Name"],                category = "identity" },
        { key = "race",              label = L["Race"],                       category = "identity" },
        { key = "faction",           label = L["Faction"],                    category = "identity" },
        { key = "custom_static",     label = L["Custom Static Text"],         category = "identity" },

        { key = "hp_current",        label = L["Current HP"],                 category = "health"   },
        { key = "hp_max",            label = L["Max HP"],                     category = "health"   },
        { key = "hp_percent",        label = L["HP Percent"],                 category = "health"   },
        { key = "hp_deficit",        label = L["HP Deficit"],                 category = "health"   },
        { key = "hp_max_reduction",  label = L["Max HP Reduction %"],         category = "health"   },

        { key = "power_current",     label = L["Current Power"],              category = "power"    },
        { key = "power_percent",     label = L["Power %"],                    category = "power"    },
        { key = "power_deficit",     label = L["Power Deficit"],              category = "power"    },
        { key = "power_type_string", label = L["Power Type String"],          category = "power"    },

        { key = "absorb_amount",     label = L["Absorb Amount"],              category = "shields"  },

        { key = "heal_absorb_amount",label = L["Heal Absorb Amount"],         category = "shields"  },
        { key = "incoming_heal",     label = L["Incoming Heal"],              category = "shields"  },





        { key = "status_text",       label = L["Dead / Offline / Ghost"],     category = "status"   },
        { key = "status_afk",        label = L["Dead / Offline / Ghost / AFK"], category = "status" },

        { key = "aggro_flag",        label = L["Aggro Flag"],                 category = "threat"   },
        { key = "threat_percent",    label = L["Threat on Current Target"],   category = "threat"   },
        { key = "range_text",        label = L["In-Range / OOR Text"],        category = "threat"   },

        { key = "group",             label = L["Text Group"],                 category = "group"    },


        { key = "backdrop",          label = L["Background"],                 category = "shapes"   },
    }

    if DF.IS_FOREVER then
        local pet = {
            { key = "pet_mood",            label = L["Happiness"] },
            { key = "pet_mood_color",      label = L["Happiness (Color)"] },
            { key = "pet_damage",          label = L["Pet Damage %"] },
            { key = "pet_loyalty_trend",   label = L["Loyalty Trend"] },
            { key = "pet_loyalty",         label = L["Loyalty Level"] },
            { key = "pet_training_points", label = L["Training Points"] },
            { key = "pet_xp",              label = L["Pet XP"] },
            { key = "pet_xp_percent",      label = L["Pet XP %"] },
            { key = "pet_diet",            label = L["Diet"] },
        }
        for _, t in ipairs(pet) do
            t.category = "pet"
            CONTENT_TYPES[#CONTENT_TYPES + 1] = t
        end
    end
end

RefreshLocaleStrings()
DF:RegisterLocaleRefresh(RefreshLocaleStrings)

local function FindContentType(key)
    for _, t in ipairs(CONTENT_TYPES) do
        if t.key == key then return t end
    end
end




DF.TextDesigner = DF.TextDesigner or {}











local P = {}
DF.TextDesigner._priv = P





local function CategoryOffered(cat)
    return cat ~= "pet" or P.offerPetTokens == true
end
P.CategoryOffered = CategoryOffered








local function TabElementCounts(countDB)
    local counts = { texts = 0, groups = 0 }
    local elems = countDB and countDB.elements
    if type(elems) == "table" then
        for _, e in ipairs(elems) do
            if type(e) == "table" and e.enabled ~= false then
                local bucket = (e.contentType == "group") and "groups" or "texts"
                counts[bucket] = counts[bucket] + 1
            end
        end
    end
    return counts
end
function DF.TextDesigner.ElementDisplayName(elem)
    if type(elem) ~= "table" then return nil end
    if type(elem.label) == "string" and elem.label ~= "" then return elem.label end
    if elem.contentType then
        local ct = FindContentType(elem.contentType)
        return (ct and ct.label) or tostring(elem.contentType)
    end
    return nil
end





local function ComputeAutoLabel(tdDB, ct)
    if not ct then return "" end
    local typeLabel = ct.label or ct.key

    local hasAny = false
    for _, e in ipairs(tdDB.elements) do
        if e.contentType == ct.key then
            hasAny = true
            break
        end
    end
    if not hasAny then return "" end

    local maxN = 1
    local escapedLabel = typeLabel:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1")
    local pattern = "^" .. escapedLabel .. " #(%d+)$"
    for _, e in ipairs(tdDB.elements) do
        if e.contentType == ct.key and e.label then
            local n = tonumber(e.label:match(pattern))
            if n and n > maxN then maxN = n end
        end
    end
    return typeLabel .. " #" .. (maxN + 1)
end







local SECTION_LABEL_HEIGHT = 18





local FIELD_ROW_HEIGHT = 44
local SECTION_GAP = 8

local function CreateSectionLabel(GUI, parent, text)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    GUI:SetSettingsFont(fs, 9, "")
    fs:SetText(text:upper())
    fs:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, C_TEXT_DIM.a)
    return fs
end



local BuildPicker


local BuildGroupItemsSection














local function BuildContentSection(GUI, parent, elem, tdDB, state, page, card, yStart, isGroupItem, group)
    local y = yStart













    local function place(w, step, x)
        if group then group:AddWidget(w) return end
        w:SetPoint("TOPLEFT", parent, "TOPLEFT", x or 14, y)
        y = y - (step or FIELD_ROW_HEIGHT)
    end










    if elem then
        elem._skipOverrideIndicators = true
    end
    if not isGroupItem and not group then
        local label = CreateSectionLabel(GUI, parent, L["Content"])
        label:SetPoint("TOPLEFT", parent, "TOPLEFT", 10, yStart)
        y = yStart - SECTION_LABEL_HEIGHT
    end

    local ct = FindContentType(elem.contentType)
    if not ct then return y end


    if not isGroupItem then
    elem.label = elem.label or ""


    local lastLabel = elem.label
    local labelEdit = GUI:CreateEditBox(parent, L["Label (optional)"], elem, "label", function()
        if elem.label == lastLabel then return end
        lastLabel = elem.label
        if card and card.title then
            local activeCT = FindContentType(elem.contentType)
            local displayName = (elem.label and elem.label ~= "" and elem.label)
                or (activeCT and activeCT.label)
                or elem.contentType
            card.title:SetText(displayName)



            local cc = card.titleCatColor
            if card.chrome then
                card.chrome:Paint()
            elseif cc then
                card.title:SetTextColor(cc.r, cc.g, cc.b, cc.a)
            else
                card.title:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b, C_TEXT.a)
            end


            if card.UpdateMeta then card:UpdateMeta() end
        end





        if state and DF.TextDesigner.FullRebuildCards then
            C_Timer.After(0, function()
                DF.TextDesigner.FullRebuildCards(GUI, page, tdDB, state)
            end)
        end
        if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
    end, 200)

    place(labelEdit, EDIT_BOX_ROW_H)
    end



    if ct.key == "backdrop" then
        local function bdCB()
            if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
        end
        elem.width = elem.width or 60
        elem.height = elem.height or 18
        elem.shape = elem.shape or "BOX"
        elem.layer = elem.layer or "FRONT"
        elem.color = elem.color or { r = 0, g = 0, b = 0, a = 0.6 }
        place(GUI:CreateSlider(parent, L["Width"], 4, 300, 1, elem, "width", bdCB, bdCB), FIELD_ROW_HEIGHT)
        place(GUI:CreateSlider(parent, L["Height"], 4, 120, 1, elem, "height", bdCB, bdCB), FIELD_ROW_HEIGHT)
        place(GUI:CreateDropdown(parent, L["Shape"],
            { BOX = L["Rounded Box"], PILL = L["Pill"], _order = { "BOX", "PILL" } }, elem, "shape", bdCB), FIELD_ROW_HEIGHT)
        place(GUI:CreateDropdown(parent, L["Layer"],
            { FRONT = L["In Front of the Bars"], BEHIND = L["Behind the Bars"], _order = { "FRONT", "BEHIND" } },
            elem, "layer", bdCB), FIELD_ROW_HEIGHT)
        place(GUI:CreateColorPicker(parent, L["Color"], elem, "color", true, bdCB), FIELD_ROW_HEIGHT)
        return y - SECTION_GAP
    end


    if ct.key == "hp_current" or ct.key == "hp_max" or ct.key == "hp_deficit"
       or ct.key == "power_current" or ct.key == "power_deficit"
       or ct.key == "absorb_amount"
       or ct.key == "heal_absorb_amount"
       or ct.key == "incoming_heal" or ct.key == "incoming_heal_mine"
       or ct.key == "pet_xp"
    then
        elem.abbreviate = elem.abbreviate
        if elem.abbreviate == nil then elem.abbreviate = true end
        local abbrev = GUI:CreateCheckbox(parent, L["Abbreviate"], elem, "abbreviate", function()
            if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
        end)
        place(abbrev, FIELD_ROW_HEIGHT)




        if ct.key == "hp_current" or ct.key == "hp_max" or ct.key == "power_current"
           or ct.key == "absorb_amount" or ct.key == "heal_absorb_amount"
           or ct.key == "incoming_heal"
           or ct.key == "hp_deficit" or ct.key == "power_deficit" then
            if elem.hideWhenZero == nil then elem.hideWhenZero = true end
            local hideZero = GUI:CreateCheckbox(parent, L["Hide when 0"], elem, "hideWhenZero", function()
                if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
            end)
            place(hideZero, FIELD_ROW_HEIGHT)
        end


    elseif ct.key == "hp_percent" or ct.key == "power_percent"
           or ct.key == "hp_max_reduction" or ct.key == "threat_percent"
           or ct.key == "pet_xp_percent" then
        elem.decimals = elem.decimals or 0
        local function decCB()
            if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
        end
        local dec = GUI:CreateSlider(parent, L["Decimal Places"], 0, 2, 1, elem, "decimals", decCB, decCB)
        place(dec, FIELD_ROW_HEIGHT)


        local hidePct = GUI:CreateCheckbox(parent, L["Hide % Symbol"], elem, "hidePercent", function()
            if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
        end)
        place(hidePct, FIELD_ROW_HEIGHT)


    elseif ct.key == "name" or ct.key == "target_name" then

        if DF.IS_FOREVER and ct.key == "name" then
            elem.nameFormat = elem.nameFormat or "FULL"
            local formatOpts = {
                FIRST = L["First Name"],
                FULL = L["Full Name"],
                FIRST_INITIAL = L["First Name + Last Initial"],
                INITIALS = L["Initials"],
                _order = { "FIRST", "FULL", "FIRST_INITIAL", "INITIALS" },
            }
            local formatDrop = GUI:CreateDropdown(parent, L["Name Format"], formatOpts, elem, "nameFormat", function()
                if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
            end)
            place(formatDrop, FIELD_ROW_HEIGHT)
        end

        elem.nameLength = elem.nameLength or 12
        local function lenCB()
            if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
        end
        local lenSlider = GUI:CreateSlider(parent, L["Max Length (0=off)"], 0, 30, 1, elem, "nameLength", lenCB, lenCB)
        place(lenSlider, FIELD_ROW_HEIGHT)

        elem.truncateMode = elem.truncateMode or "ELLIPSIS"
        local truncOpts = { ELLIPSIS = L["Ellipsis"], CUT = L["Cut"] }
        local truncDrop = GUI:CreateDropdown(parent, L["Truncate Mode"], truncOpts, elem, "truncateMode", function()
            if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
        end)
        place(truncDrop, FIELD_ROW_HEIGHT)


    elseif ct.key == "custom_static" then
        elem.staticText = elem.staticText or ""
        local edit = GUI:CreateEditBox(parent, L["Text"], elem, "staticText", function()
            if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
        end, 240)



        place(edit, EDIT_BOX_ROW_H)


    elseif ct.key == "group_number" then
        elem.groupFormat = elem.groupFormat or "SUFFIX"
        local opts = {
            PREFIX = L["Prefix"],
            SUFFIX = L["Suffix"],
            STANDALONE = L["Standalone"],
        }
        local fmtDrop = GUI:CreateDropdown(parent, L["Format"], opts, elem, "groupFormat", function()
            if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
        end)
        place(fmtDrop, FIELD_ROW_HEIGHT)


    elseif ct.key == "aggro_flag" then
        if elem.aggroText1 == nil then elem.aggroText1 = "+" end
        if elem.aggroText2 == nil then elem.aggroText2 = "++" end
        if elem.aggroText3 == nil then elem.aggroText3 = "AGGRO" end
        local aggroCB = function()
            if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
        end
        local a1 = GUI:CreateEditBox(parent, L["Gaining Aggro Text"], elem, "aggroText1", aggroCB, 120)
        place(a1, EDIT_BOX_ROW_H)
        local a2 = GUI:CreateEditBox(parent, L["Tanking Text"], elem, "aggroText2", aggroCB, 120)
        place(a2, EDIT_BOX_ROW_H)
        local a3 = GUI:CreateEditBox(parent, L["Has Aggro Text"], elem, "aggroText3", aggroCB, 120)
        place(a3, EDIT_BOX_ROW_H)


    elseif ct.key == "range_text" then
        elem.rangeInText = elem.rangeInText or ""
        if elem.rangeOutText == nil then elem.rangeOutText = "OOR" end
        local rangeCB = function()
            if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
        end
        local rin = GUI:CreateEditBox(parent, L["In Range Text"], elem, "rangeInText", rangeCB, 120)
        place(rin, EDIT_BOX_ROW_H)
        local rout = GUI:CreateEditBox(parent, L["Out of Range Text"], elem, "rangeOutText", rangeCB, 120)
        place(rout, EDIT_BOX_ROW_H)


    elseif ct.key == "group" then
        elem.groupItems = elem.groupItems or {}
        elem.groupSeparator = elem.groupSeparator or " / "


        local sepEdit = GUI:CreateEditBox(parent, L["Separator"], elem, "groupSeparator", function()
            if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
        end, 120)
        place(sepEdit, EDIT_BOX_ROW_H)









        if not group then
            y = BuildGroupItemsSection(GUI, parent, elem, tdDB, state, page, card, y)
        end

    end





    return y - SECTION_GAP
end














function BuildGroupItemsSection(GUI, parent, elem, tdDB, state, page, card, yStart, group)
    local y = yStart
    local function place(w, step, x)
        if group then group:AddWidget(w) return end
        w:SetPoint("TOPLEFT", parent, "TOPLEFT", x or 14, y)
        y = y - (step or FIELD_ROW_HEIGHT)
    end


    local function placeWide(w, step, h)
        if group then group:AddWidget(w, h) return end
        w:SetPoint("TOPLEFT", parent, "TOPLEFT", 14, y)
        w:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -14, y)
        if step and step > 0 then y = y - step end
    end
    local mediaPath = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\"







    local function ReRender()
        if state and DF.TextDesigner.FullRebuildCards then
            C_Timer.After(0, function()
                DF.TextDesigner.FullRebuildCards(GUI, page, tdDB, state)
            end)
        end
    end


    if not group then
        local itemsLabel = parent:CreateFontString(nil, "OVERLAY")
        GUI:SetSettingsFont(itemsLabel, 9, "")
        itemsLabel:SetText(L["Items"]:upper())
        itemsLabel:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, C_TEXT_DIM.a)
        place(itemsLabel, 16)
    end




    if #elem.groupItems == 0 then


        if group then
            place(GUI:CreateNote(parent, L["No items yet"], { width = 220 }))
        else
            local emptyLbl = parent:CreateFontString(nil, "OVERLAY")
            GUI:SetSettingsFont(emptyLbl, 10, "")
            emptyLbl:SetText(L["No items yet"])
            emptyLbl:SetTextColor(0.5, 0.5, 0.5)
            place(emptyLbl, 18, 26)
        end
    else
        if state then state.tdExpandedItems = state.tdExpandedItems or {} end
        for itemIdx, rawItem in ipairs(elem.groupItems) do


            local item = DF.TextDesigner.Resolver.NormalizeGroupItem(rawItem)
            elem.groupItems[itemIdx] = item
            local typeKey = item.contentType
            local itemCT = FindContentType(typeKey)
            local capturedIdx = itemIdx
            local capturedItem = item
            local isExpanded = state and state.tdExpandedItems[item]

            local itemRow = CreateFrame("Frame", nil, parent, "BackdropTemplate")
            itemRow:SetHeight(28)
            placeWide(itemRow, 0, 28)
            ApplyBackdrop(itemRow,
                {r = 0.11, g = 0.11, b = 0.11, a = 1},
                {r = C_BORDER.r, g = C_BORDER.g, b = C_BORDER.b, a = 0.3})




            if capturedIdx > 1 then
                local upBtn = DF.GUI:CreateGlyphButton(itemRow, {
                    width = 20, height = 13, iconSize = 12,
                    texture  = mediaPath .. "expand_more.png",
                    rotation = math.pi,
                    onClick  = function()
                        elem.groupItems[capturedIdx], elem.groupItems[capturedIdx - 1] =
                            elem.groupItems[capturedIdx - 1], elem.groupItems[capturedIdx]
                        ReRender()
                    end,
                })
                upBtn:SetPoint("TOPLEFT", 2, -1)
            end
            if capturedIdx < #elem.groupItems then
                local downBtn = DF.GUI:CreateGlyphButton(itemRow, {
                    width = 20, height = 13, iconSize = 12,
                    texture = mediaPath .. "expand_more.png",
                    onClick = function()
                        elem.groupItems[capturedIdx], elem.groupItems[capturedIdx + 1] =
                            elem.groupItems[capturedIdx + 1], elem.groupItems[capturedIdx]
                        ReRender()
                    end,
                })
                downBtn:SetPoint("BOTTOMLEFT", 2, 1)
            end


            local removeBtn = DF.GUI:CreateCloseButton(itemRow, {
                size = 16,
                tone = "danger",
                onClick = function()
                    if state and state.tdExpandedItems then state.tdExpandedItems[capturedItem] = nil end
                    table.remove(elem.groupItems, capturedIdx)
                    ReRender()
                end,
            })
            removeBtn:SetPoint("RIGHT", itemRow, "RIGHT", -6, 0)







            local custBtn = CreateFrame("Button", nil, itemRow, "BackdropTemplate")
            custBtn:SetPoint("RIGHT", removeBtn, "LEFT", -6, 0)
            GUI:StyleButton(custBtn, {
                width = 70, height = 18,
                text = isExpanded and L["Done"] or L["Customise"],
                tinted = true,
            })
            GUI:SetSettingsFont(custBtn.Text, 9, "")
            custBtn:SetScript("OnClick", function()
                if not state then return end
                state.tdExpandedItems[capturedItem] = not state.tdExpandedItems[capturedItem]
                ReRender()
            end)



            local labelText
            if typeKey == "custom_static" then
                local t = capturedItem.staticText
                labelText = (t and t ~= "" and ('"' .. t .. '"')) or L["Custom Static Text"]
            else
                labelText = (itemCT and itemCT.label) or typeKey
            end
            local itemLabel = itemRow:CreateFontString(nil, "OVERLAY")
            GUI:SetSettingsFont(itemLabel, 10, "")
            itemLabel:SetPoint("LEFT", itemRow, "LEFT", 26, 0)
            itemLabel:SetPoint("RIGHT", custBtn, "LEFT", -6, 0)
            itemLabel:SetJustifyH("LEFT")
            itemLabel:SetWordWrap(false)
            itemLabel:SetText(capturedIdx .. ". " .. labelText)
            itemLabel:SetTextColor(0.9, 0.9, 0.9)

            if not group then y = y - 32 end



            if isExpanded then
                local yEnd = BuildContentSection(GUI, parent, capturedItem, tdDB, state, page, card, y, true, group)


                local function placeItem(w)
                    if group then group:AddWidget(w) return end
                    w:SetPoint("TOPLEFT", parent, "TOPLEFT", 14, yEnd)
                    yEnd = yEnd - FIELD_ROW_HEIGHT
                end
                local colorCB = function()
                    if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
                end


                local colorLight = function()
                    if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshThrottled() end
                end





                local colorPick
                local function UpdateItemColorGrey()
                    if not colorPick then return end
                    local active = capturedItem.useColor and not capturedItem.useClassColor
                    if colorPick.SetEnabled then colorPick:SetEnabled(active) end
                    colorPick:SetAlpha(active and 1 or 0.4)
                end

                local useClass = GUI:CreateCheckbox(parent, L["Use Class Color"], capturedItem, "useClassColor", function()
                    UpdateItemColorGrey()
                    colorCB()
                end)
                placeItem(useClass)
                local useColor = GUI:CreateCheckbox(parent, L["Custom Color"], capturedItem, "useColor", function()
                    if capturedItem.useColor and not capturedItem.color then
                        capturedItem.color = {r = 1, g = 1, b = 1, a = 1}
                    end
                    UpdateItemColorGrey()
                    colorCB()
                end)
                placeItem(useColor)
                capturedItem.color = capturedItem.color or {r = 1, g = 1, b = 1, a = 1}
                colorPick = GUI:CreateColorPicker(parent, L["Color"], capturedItem, "color", true, colorCB, colorLight, true)
                placeItem(colorPick)

                UpdateItemColorGrey()
                if not group then y = yEnd - 6 end
            end
        end
    end







    local addItemBtn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    GUI:StyleButton(addItemBtn, { width = 100, height = 22, primary = true, text = L["Add Item"],
        icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\add.png", size = 14 } })
    addItemBtn:SetScript("OnClick", function()
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        if not BuildPicker then return end
        if card and not card._addItemPicker then
            card._addItemPicker = BuildPicker(GUI, parent, tdDB, function(typeKey)


                table.insert(elem.groupItems, { contentType = typeKey })
                ReRender()
            end, "group")
        end
        local picker = card and card._addItemPicker
        if not picker then return end
        if picker:IsShown() then
            picker:Hide()
        else


            picker:Open(addItemBtn, "left")
        end
    end)
    placeWide(addItemBtn, 0, 22)
    y = y - 32
    return y
end







local ANCHOR_GRID = {
    {"TOPLEFT",    "TOP",      "TOPRIGHT"},
    {"LEFT",       "CENTER",   "RIGHT"},
    {"BOTTOMLEFT", "BOTTOM",   "BOTTOMRIGHT"},
}

local function CreateAnchorGrid(GUI, parent, elem, card)
    local grid = CreateFrame("Frame", nil, parent)





    grid:SetSize(60, 74)

    local btns = {}


    local function ApplyButtonState(b, active)
        b:SetActive(active)
    end

    for row = 1, 3 do
        for col = 1, 3 do
            local point = ANCHOR_GRID[row][col]
            local b = CreateFrame("Button", nil, grid, "BackdropTemplate")
            b:SetPoint("TOPLEFT", grid, "TOPLEFT", (col - 1) * 20, -((row - 1) * 20))
            DF.GUI:StyleButton(b, { width = 18, height = 18 })
            b.point = point
            btns[point] = b
            b:SetScript("OnClick", function()
                elem.anchor = point
                for p, bb in pairs(btns) do
                    ApplyButtonState(bb, p == point)
                end
                if card and card.UpdateMeta then card:UpdateMeta() end
                if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
            end)
        end
    end

    local gridLabel = grid:CreateFontString(nil, "OVERLAY")
    GUI:SetSettingsFont(gridLabel, 8, "")
    gridLabel:SetText(L["Anchor"])
    gridLabel:SetPoint("TOP", btns.BOTTOM, "BOTTOM", 0, -2)
    gridLabel:SetTextColor(0.6, 0.6, 0.6)


    elem.anchor = elem.anchor or "CENTER"
    for p, b in pairs(btns) do
        ApplyButtonState(b, p == elem.anchor)
    end

    return grid
end




local function BuildAppearanceSection(GUI, parent, elem, card, yStart, group)
    local y = yStart
    if not group then
        local label = CreateSectionLabel(GUI, parent, L["Appearance"])
        label:SetPoint("TOPLEFT", parent, "TOPLEFT", 10, yStart)
        y = yStart - SECTION_LABEL_HEIGHT
    end


    local function place(w, step, x)
        if group then group:AddWidget(w) return end
        w:SetPoint("TOPLEFT", parent, "TOPLEFT", x or 14, y)
        y = y - (step or FIELD_ROW_HEIGHT)
    end


    elem.font = elem.font or "DF Roboto SemiBold"
    elem.fontSize = elem.fontSize or 10
    elem.outline = elem.outline or "SHADOW"
    elem.color = elem.color or {r = 1, g = 1, b = 1, a = 1}
    if elem.useClassColor == nil then elem.useClassColor = false end




    elem.overrides = elem.overrides or {}



    local fontDrop
    if GUI.CreateFontDropdown then
        fontDrop = GUI:CreateFontDropdown(parent, L["Font"], elem, "font", function()
            elem.overrides.font = true
            if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
        end)
    else
        fontDrop = GUI:CreateDropdown(parent, L["Font"], {[elem.font] = elem.font}, elem, "font", function()
            elem.overrides.font = true
            if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
        end)
    end
    place(fontDrop, FIELD_ROW_HEIGHT)


    local function sizeCB()
        elem.overrides.fontSize = true
        if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
    end
    local sizeSlider = GUI:CreateSlider(parent, L["Size"], 6, 40, 1, elem, "fontSize", sizeCB, sizeCB)
    place(sizeSlider, FIELD_ROW_HEIGHT)



    local outlineDrop = GUI:CreateOutlineDropdown(parent, L["Outline"], elem, "outline", function()
        elem.overrides.outline = true
        if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
    end)
    place(outlineDrop, FIELD_ROW_HEIGHT)

    local shadowCheck = GUI:CreateShadowCheckbox(parent, L["Shadow"], elem, "outline", function()
        elem.overrides.outline = true
        if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
    end)
    place(shadowCheck, FIELD_ROW_HEIGHT)




    local colorPicker = GUI:CreateColorPicker(parent, L["Color"], elem, "color", true, function()
        elem.overrides.color = true
        if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
    end, function()











        elem.overrides.color = true
        if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshThrottled() end
    end, true)
    place(colorPicker, FIELD_ROW_HEIGHT)




    local function UpdateColorGrey()
        local active = not elem.useClassColor
        if colorPicker.SetEnabled then colorPicker:SetEnabled(active) end
        colorPicker:SetAlpha(active and 1 or 0.4)
    end
    local classColorCheck = GUI:CreateCheckbox(parent, L["Use Class Color"], elem, "useClassColor", function()
        elem.overrides.useClassColor = true
        UpdateColorGrey()
        if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
    end)
    place(classColorCheck, FIELD_ROW_HEIGHT)


    UpdateColorGrey()

    return y - SECTION_GAP
end





local function BuildAnchorTargets(tdDB, currentElem)
    local descendants = {}
    local function MarkDescendants(rootID)
        for _, e in ipairs(tdDB.elements) do
            if e.anchorTo and tostring(e.anchorTo) == tostring(rootID) and not descendants[e.id] then
                descendants[e.id] = true
                MarkDescendants(e.id)
            end
        end
    end
    MarkDescendants(currentElem.id)

    local opts = { FRAME = L["Frame"] }


    if P.offerRingAnchors or (currentElem.anchorTo and DF.TextDesigner.Render
            and DF.TextDesigner.Render.SPOTS and DF.TextDesigner.Render.SPOTS[currentElem.anchorTo]) then
        opts.RING_ABOVE = L["Ring: Above"]
        opts.RING_BELOW = L["Ring: Below"]
        opts.RING_CENTER = L["Ring: Center"]
        opts.RING_GAP_LEFT = L["Ring: Left Side"]
        opts.RING_GAP_RIGHT = L["Ring: Right Side"]
    end
    for _, other in ipairs(tdDB.elements) do
        if other.id ~= currentElem.id and not descendants[other.id] then
            local optLabel
            if other.label and other.label ~= "" then
                optLabel = other.label
            else
                local ct = FindContentType(other.contentType)
                optLabel = ct and ct.label or other.contentType
            end
            opts[tostring(other.id)] = optLabel
        end
    end
    return opts
end





local function BuildPositionSection(GUI, parent, elem, tdDB, card, yStart, group)
    local y = yStart
    if not group then
        local label = CreateSectionLabel(GUI, parent, L["Position"])
        label:SetPoint("TOPLEFT", parent, "TOPLEFT", 10, yStart)
        y = yStart - SECTION_LABEL_HEIGHT
    end


    local function place(w, step, x)
        if group then group:AddWidget(w) return end
        w:SetPoint("TOPLEFT", parent, "TOPLEFT", x or 14, y)
        y = y - (step or FIELD_ROW_HEIGHT)
    end


    elem.anchor = elem.anchor or "CENTER"
    elem.offsetX = elem.offsetX or 0
    elem.offsetY = elem.offsetY or 0
    elem.anchorTo = elem.anchorTo or "FRAME"





    local function metaCB()
        if card and card.UpdateMeta then card:UpdateMeta() end
        if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
    end




    local grid = CreateAnchorGrid(GUI, parent, elem, card)
    if group then


        group:AddWidget(grid, 80)
    else
        grid:SetPoint("TOPLEFT", parent, "TOPLEFT", 22, y - 4)

        y = y - 80
    end


    local xSlider = GUI:CreateSlider(parent, L["Offset X"], -200, 200, 1, elem, "offsetX", metaCB, metaCB)
    place(xSlider, FIELD_ROW_HEIGHT)

    local ySlider = GUI:CreateSlider(parent, L["Offset Y"], -200, 200, 1, elem, "offsetY", metaCB, metaCB)
    place(ySlider, FIELD_ROW_HEIGHT)



    local anchorTargets = BuildAnchorTargets(tdDB, elem)
    local anchorToDrop = GUI:CreateDropdown(parent, L["Anchor To"], anchorTargets, elem, "anchorTo", metaCB)
    place(anchorToDrop, FIELD_ROW_HEIGHT)



    local hoverCheck = GUI:CreateCheckbox(parent, L["Show on Hover"], elem, "showOnHover", function()
        if parent.RefreshStates then parent:RefreshStates() end
        metaCB()
    end)
    hoverCheck.tooltip = L["Only show this while the mouse is over the frame, fading in and out."]
    place(hoverCheck, FIELD_ROW_HEIGHT)
    elem.hoverSlide = elem.hoverSlide or 0
    local slide = GUI:CreateSlider(parent, L["Slide In"], -40, 40, 1, elem, "hoverSlide", metaCB, metaCB)
    slide.disableOn = function() return not elem.showOnHover end
    place(slide, FIELD_ROW_HEIGHT)

    return y - SECTION_GAP
end










function BuildPicker(GUI, parent, tdDB, onPick, excludeKey)
    local drop = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")



    if DF.GUI and DF.GUI.RegisterScaledSurface then DF.GUI:RegisterScaledSurface(drop) end
    drop:SetFrameStrata("FULLSCREEN_DIALOG")
    drop:SetClampedToScreen(true)
    drop:SetSize(280, 380)
    GUI:CreatePanelBackdrop(drop, {
        bgColor = C_BACKGROUND, bgAlpha = C_BACKGROUND.a,
        borderColor = C_BORDER,
    })
    drop:Hide()




    local overlay = CreateFrame("Button", nil, UIParent)
    overlay:SetAllPoints(UIParent)
    overlay:SetFrameStrata("FULLSCREEN")
    overlay:EnableMouse(true)
    overlay:Hide()
    overlay:SetScript("OnClick", function()
        drop:Hide()
    end)
    drop._overlay = overlay





    if not InCombatLockdown() then
        drop:EnableKeyboard(true)
        drop:SetPropagateKeyboardInput(true)
    end
    drop:SetScript("OnKeyDown", function(self, key)
        if key == "ESCAPE" then
            if not InCombatLockdown() then self:SetPropagateKeyboardInput(false) end
            drop:Hide()
        else
            if not InCombatLockdown() then self:SetPropagateKeyboardInput(true) end
        end
    end)




    local searchBar = CreateFrame("Frame", nil, drop, "BackdropTemplate")
    searchBar:SetSize(248, 28)
    searchBar:SetPoint("TOPLEFT", drop, "TOPLEFT", 16, -12)
    DF.GUI:CreateElementBackdrop(searchBar, {
        bgColor     = { 0, 0, 0, 0.7 },
        borderColor = { 0.3, 0.3, 0.3, 1 },
    })

    local searchIcon = searchBar:CreateTexture(nil, "OVERLAY")
    searchIcon:SetPoint("LEFT", 6, 0)
    searchIcon:SetSize(12, 12)
    searchIcon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\search.png")
    searchIcon:SetVertexColor(0.6, 0.6, 0.6)

    local searchBox = CreateFrame("EditBox", nil, searchBar)
    searchBox:SetPoint("LEFT", 22, 0)
    searchBox:SetPoint("RIGHT", -24, 0)
    searchBox:SetHeight(20)
    searchBox:SetFontObject(DFFontHighlightSmall)
    searchBox:SetAutoFocus(false)
    searchBox:SetTextInsets(2, 2, 0, 0)
    drop.searchBox = searchBox

    local searchPlaceholder = searchBar:CreateFontString(nil, "OVERLAY", "DFFontDisableSmall")
    searchPlaceholder:SetPoint("LEFT", 24, 0)
    searchPlaceholder:SetText(L["Search..."])
    searchPlaceholder:SetTextColor(0.5, 0.5, 0.5)


    local clearBtn = DF.GUI:CreateGlyphButton(searchBar, {
        size       = 16,
        texture    = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\close.png",
        color      = { 0.5, 0.5, 0.5 },
        hoverColor = { 1, 0.3, 0.3 },
    })
    clearBtn:SetPoint("RIGHT", -4, 0)
    clearBtn:Hide()

    searchBox:SetScript("OnEditFocusGained", function()
        local tc = GUI:GetThemeColor()
        searchBar:SetBackdropBorderColor(tc.r, tc.g, tc.b, 1)
        searchPlaceholder:Hide()
    end)
    searchBox:SetScript("OnEditFocusLost", function()
        searchBar:SetBackdropBorderColor(0.3, 0.3, 0.3, 1)
        if searchBox:GetText() == "" then searchPlaceholder:Show() end
    end)



    local PILL_ROW_PAD = 16
    local pillRow = CreateFrame("Frame", nil, drop)
    pillRow:SetPoint("TOPLEFT", searchBar, "BOTTOMLEFT", 0, -10)
    pillRow:SetPoint("TOPRIGHT", drop, "TOPRIGHT", -PILL_ROW_PAD, 0)
    pillRow:SetHeight(24)
    local pills = {}

    local CHIP_H, CHIP_GAP, CHIP_ROW_GAP = 24, 4, 4



    local activePill = "_all"

    local function MakePill(label, key)
        local p = CreateFrame("Button", nil, pillRow, "BackdropTemplate")
        local fs = p:CreateFontString(nil, "OVERLAY")
        GUI:SetSettingsFont(fs, 10, "")
        fs:SetPoint("CENTER")
        fs:SetText(label)


        DF.GUI:StyleButton(p, { height = CHIP_H })
        p:SetWidth(fs:GetStringWidth() + 18)
        p.key = key
        p.fs = fs
        return p
    end

    pills[#pills+1] = MakePill(L["All"], "_all")
    for _, cat in ipairs(CONTENT_CATEGORIES) do




        if cat ~= excludeKey then
            pills[#pills+1] = MakePill(CONTENT_CATEGORY_LABELS[cat], cat)
        end
    end


    local function LayoutPills()
        local maxW = pillRow:GetWidth()
        if maxW <= 0 then maxW = 260 end
        local cx, cy = 0, 0
        for _, btn in ipairs(pills) do
            local offered = btn.key == "_all" or CategoryOffered(btn.key)
            btn:SetShown(offered)
            if offered then
                local bw = btn:GetWidth()
                if cx > 0 and (cx + bw) > maxW then
                    cx = 0
                    cy = cy - (CHIP_H + CHIP_ROW_GAP)
                end
                btn:ClearAllPoints()
                btn:SetPoint("TOPLEFT", pillRow, "TOPLEFT", cx, cy)
                cx = cx + bw + CHIP_GAP
            end
        end
        pillRow:SetHeight(math.max(-cy + CHIP_H, CHIP_H))
    end
    LayoutPills()
    pillRow:SetScript("OnSizeChanged", LayoutPills)

    local function ApplyPillState()
        for _, p in ipairs(pills) do
            local active = p.key == activePill
            p:SetActive(active)
            if active then
                p.fs:SetTextColor(1, 1, 1)
            else
                p.fs:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
            end
        end
    end
    ApplyPillState()



    local scrollFrame = CreateFrame("ScrollFrame", nil, drop, "ScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", pillRow, "BOTTOMLEFT", 4, -10)
    scrollFrame:SetPoint("BOTTOMRIGHT", drop, "BOTTOMRIGHT", -20, 10)
    DF.GUI.StyleScrollBar(scrollFrame)
    scrollFrame:EnableMouseWheel(true)
    scrollFrame:SetScript("OnMouseWheel", function(self, delta)
        local current = self:GetVerticalScroll()
        self:SetVerticalScroll(math.max(0, math.min(current - delta * 20, self:GetVerticalScrollRange())))
    end)

    local scrollChild = CreateFrame("Frame", nil, scrollFrame)
    scrollChild:SetSize(244, 1)
    scrollFrame:SetScrollChild(scrollChild)
    drop.scrollChild = scrollChild

    local itemPool = {}
    local function AcquireItem()
        for _, it in ipairs(itemPool) do
            if not it:IsShown() then return it end
        end
        local it = CreateFrame("Button", nil, scrollChild, "BackdropTemplate")
        it:SetSize(240, 22)
        DF.GUI:CreateElementBackdrop(it, {
            outline = false,
        })
        do
            local tc = GUI:GetThemeColor()
            it:SetBackdropColor(tc.r, tc.g, tc.b, 0)
        end
        local fs = it:CreateFontString(nil, "OVERLAY")
        GUI:SetSettingsFont(fs, 11, "")
        fs:SetPoint("LEFT", it, "LEFT", 14, 0)
        it.fs = fs
        it:SetScript("OnEnter", function(self)
            local tc = GUI:GetThemeColor()
            self:SetBackdropColor(tc.r, tc.g, tc.b, 0.30)
        end)
        it:SetScript("OnLeave", function(self)
            local tc = GUI:GetThemeColor()
            self:SetBackdropColor(tc.r, tc.g, tc.b, 0)
        end)
        itemPool[#itemPool+1] = it
        return it
    end

    local headerPool = {}
    local function AcquireHeader()
        for _, h in ipairs(headerPool) do
            if not h:IsShown() then return h end
        end
        local h = scrollChild:CreateFontString(nil, "OVERLAY")
        GUI:SetSettingsFont(h, 10, "")
        h:SetJustifyH("LEFT")
        headerPool[#headerPool+1] = h
        return h
    end


    local dividerPool = {}
    local function AcquireDivider()
        for _, d in ipairs(dividerPool) do
            if not d:IsShown() then return d end
        end
        local d = scrollChild:CreateTexture(nil, "ARTWORK")
        d:SetColorTexture(C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.3)
        d:SetHeight(1)
        dividerPool[#dividerPool+1] = d
        return d
    end

    local function HideAll()
        for _, it in ipairs(itemPool) do it:Hide() end
        for _, h in ipairs(headerPool) do h:Hide() end
        for _, d in ipairs(dividerPool) do d:Hide() end
    end

    local function RenderList()
        HideAll()
        local query = (searchBox:GetText() or ""):lower()
        query = query:match("^%s*(.-)%s*$") or ""

        local y = -2
        local renderedSection = false
        for _, cat in ipairs(CONTENT_CATEGORIES) do
            if (activePill == "_all" or activePill == cat) and CategoryOffered(cat) then
                local matches = {}
                for _, t in ipairs(CONTENT_TYPES) do
                    if t.category == cat and t.key ~= excludeKey then
                        if query == "" or t.label:lower():find(query, 1, true) then
                            matches[#matches+1] = t
                        end
                    end
                end
                if #matches > 0 then

                    if renderedSection then
                        local sep = AcquireDivider()
                        sep:ClearAllPoints()
                        sep:SetPoint("LEFT", scrollChild, "LEFT", 8, 0)
                        sep:SetPoint("RIGHT", scrollChild, "RIGHT", -8, 0)
                        sep:SetPoint("TOP", scrollChild, "TOP", 0, y - 2)
                        sep:Show()
                        y = y - 8
                    end
                    local h = AcquireHeader()
                    h:ClearAllPoints()
                    h:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 8, y)
                    h:SetText(CONTENT_CATEGORY_LABELS[cat]:upper())
                    h:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b, 1)
                    h:Show()
                    y = y - 16
                    for _, t in ipairs(matches) do
                        local it = AcquireItem()
                        it:ClearAllPoints()
                        it:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 6, y)
                        it.fs:SetText(t.label)
                        local catColor = CATEGORY_COLORS[t.category]
                        if catColor then
                            it.fs:SetTextColor(catColor.r, catColor.g, catColor.b, catColor.a)
                        else
                            it.fs:SetTextColor(0.95, 0.95, 0.95)
                        end
                        it:SetScript("OnClick", function()
                            drop:Hide()
                            if onPick then onPick(t.key) end
                        end)
                        it:Show()
                        y = y - 24
                    end
                    y = y - 4
                    renderedSection = true
                end
            end
        end
        scrollChild:SetHeight(math.max(1, -y + 4))
    end

    searchBox:SetScript("OnTextChanged", function(self, userInput)
        local text = self:GetText()
        if text and text ~= "" then
            searchPlaceholder:Hide()
            clearBtn:Show()
        else
            if not self:HasFocus() then searchPlaceholder:Show() end
            clearBtn:Hide()
        end
        RenderList()
    end)

    clearBtn:SetScript("OnClick", function()
        searchBox:SetText("")
        searchBox:ClearFocus()
    end)

    for _, p in ipairs(pills) do
        p:SetScript("OnClick", function(self)
            activePill = self.key
            ApplyPillState()
            RenderList()
        end)
    end






    function drop:Open(anchor, side)
        searchBox:SetText("")
        searchPlaceholder:Show()
        clearBtn:Hide()
        activePill = "_all"
        LayoutPills()
        ApplyPillState()
        RenderList()
        drop:ClearAllPoints()
        if side == "left" then
            drop:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -4)
        else
            drop:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", 0, -4)
        end
        drop:Show()
        if overlay then overlay:Show() end
        searchBox:SetFocus()
    end

    drop:SetScript("OnHide", function()
        if overlay then overlay:Hide() end
        searchBox:ClearFocus()
        searchBox:SetText("")
        searchPlaceholder:Show()
        clearBtn:Hide()
    end)

    return drop
end








local function RestackCards(cards, child, gap)
    if not cards or not child then return end
    local y = 0
    for _, card in ipairs(cards) do
        card:ClearAllPoints()
        card:SetPoint("TOPLEFT", child, "TOPLEFT", 0, y)
        card:SetPoint("TOPRIGHT", child, "TOPRIGHT", 0, y)
        y = y - card.cardHeight - gap
    end
    child:SetHeight(math.max(1, -y + 4))
end


























local TD_SECTIONS = {
    { key = "content",    label = function() return L["Content"] end,    kind = "text" },
    { key = "items",      label = function() return L["Items"] end,      kind = "text", groupOnly = true },
    { key = "appearance", label = function() return L["Appearance"] end, kind = "appearance" },
    { key = "position",   label = function() return L["Position"] end,   kind = "position" },
}
local TD_SECTION_INSET = 8

local function BuildElementSectionCards(GUI, body, elem, tdDB, state, page, card, width, onResize)

    if not width or width < 100 then width = 300 end
    local w = width - 2 * TD_SECTION_INSET
    local entries = {}




    local function Relayout()
        local y = -TD_SECTION_INSET
        for _, e in ipairs(entries) do
            e.section:ClearAllPoints()
            e.section:SetPoint("TOPLEFT", body, "TOPLEFT", TD_SECTION_INSET, y)
            e.section:SetPoint("RIGHT", body, "RIGHT", -TD_SECTION_INSET, 0)
            y = y - e.section.layoutHeight
            if e.section.expanded then
                e.body:Show()
                e.body:ClearAllPoints()
                e.body:SetPoint("TOPLEFT", body, "TOPLEFT", TD_SECTION_INSET, y)
                e.body:SetPoint("RIGHT", body, "RIGHT", -TD_SECTION_INSET, 0)
                y = y - (e.body.calculatedHeight or 0)
            else
                e.body:Hide()
            end
        end
        local h = math.max(1, -y + TD_SECTION_INSET - GUI.SectionCard.gap)
        body:SetHeight(h)
        return h
    end


    local defs = {}
    for _, def in ipairs(TD_SECTIONS) do
        if not def.groupOnly or elem.contentType == "group" then defs[#defs + 1] = def end
    end
    for _, def in ipairs(defs) do
        local section = GUI:CreateCollapsibleSection(body, def.label(), true, w, {
            card = true, collapseKey = "tdSection:" .. def.key, kind = def.kind,
        })
        local group = GUI:CreateSettingsGroup(body, w, { chromeless = true })
        section:RegisterChild(group)
        if def.key == "content" then
            BuildContentSection(GUI, body, elem, tdDB, state, page, card, 0, false, group)
        elseif def.key == "items" then
            elem.groupItems = elem.groupItems or {}
            BuildGroupItemsSection(GUI, body, elem, tdDB, state, page, card, 0, group)
        elseif def.key == "appearance" then
            BuildAppearanceSection(GUI, body, elem, card, 0, group)
        else
            BuildPositionSection(GUI, body, elem, tdDB, card, 0, group)
        end
        if GUI.StampFullRows then
            GUI.StampFullRows(group)
            GUI.QuietLabels(group)
            GUI.WireTwoTrack(group)
        end
        group:LayoutChildren()
        section.Toggle = function(self)
            self:SetExpanded(not self.expanded)
            local h = Relayout()
            if onResize then onResize(h) end
        end
        entries[#entries + 1] = { section = section, body = group }
    end




    local lastW
    body:HookScript("OnSizeChanged", function(self, bw)
        if not bw or bw < 50 or (lastW and math.abs(bw - lastW) < 0.5) then return end
        lastW = bw
        for _, e in ipairs(entries) do
            e.body:SetWidth(bw - 2 * TD_SECTION_INSET)
            if e.section.expanded then e.body:LayoutChildren() end
        end
        local h = Relayout()
        if onResize then onResize(h) end
    end)
    return Relayout()
end









local function CreateTextElementCard(GUI, parent, yPos, elem, tdDB, state, page)



    local HEADER_HEIGHT = GUI.SectionCard.header




    local card = CreateFrame("Frame", nil, parent)
    card:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, yPos)
    card:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, yPos)

    card._tdDB = tdDB
    card._state = state
    card._GUI = GUI
    card._page = page
    card._elem = elem


    local cardKey = "td_elem_" .. tostring(elem.id)
    card.collapsed = GUI:GetCollapsedGroups()[cardKey] == true
    card.cardKey = cardKey


    local header = CreateFrame("Button", nil, card)
    header:SetPoint("TOPLEFT", card, "TOPLEFT", 0, 0)
    header:SetPoint("TOPRIGHT", card, "TOPRIGHT", 0, 0)
    local chrome = GUI:CreateCardChrome(card, header, { expanded = not card.collapsed })
    card.header = header
    card.chrome = chrome


    local mediaPath = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\"
    local arrow = chrome.chevron
    card.collapseArrow = arrow


    local ct = FindContentType(elem.contentType)
    local catColor = ct and CATEGORY_COLORS[ct.category]
    local chip = header:CreateTexture(nil, "OVERLAY")
    chip:SetSize(4, 18)
    chip:SetPoint("LEFT", arrow, "RIGHT", GUI.SectionCard.titleGap, 0)
    if catColor then
        chip:SetColorTexture(catColor.r, catColor.g, catColor.b, catColor.a)
    else
        chip:SetColorTexture(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 1)
    end



    local title = chrome.title
    local displayName = (elem.label and elem.label ~= "" and elem.label) or (ct and ct.label) or elem.contentType
    title:SetText(displayName)
    card.title = title


    chrome:LayoutText(chip, 8, 52)
    card.meta = chrome.summary



    local ICON_SIZE = 18
    local ICON_GAP = 4



    local function DeleteThisElement()
        local capturedTdDB = card._tdDB
        local capturedState = card._state
        local capturedGUI = card._GUI
        local capturedPage = card._page
        if not capturedTdDB or not capturedState then return end
        for i, e in ipairs(capturedTdDB.elements) do
            if e.id == elem.id then
                table.remove(capturedTdDB.elements, i)
                break
            end
        end
        if DF.TextDesigner.FullRebuildCards then
            DF.TextDesigner.FullRebuildCards(capturedGUI, capturedPage, capturedTdDB, capturedState)
        end
        if DF:DebugActive("TD") then
            DF:Debug("TD", "Deleted element id=%d (remaining=%d)",
                elem.id, #capturedTdDB.elements)
        end
    end

    local deleteBtn = GUI:CreateCloseButton(header, {
        size = 22,
        onClick = DeleteThisElement,
    })
    deleteBtn:SetPoint("RIGHT", header, "RIGHT", -4, 0)
    card.deleteBtn = deleteBtn


    local eyeBtn = DF.GUI:CreateGlyphButton(header, { size = ICON_SIZE })
    eyeBtn:SetPoint("RIGHT", deleteBtn, "LEFT", -ICON_GAP, 0)



    local function updateEyeIcon()
        if elem.enabled then
            eyeBtn:SetGlyph(mediaPath .. "visibility.png", { 0.95, 0.95, 0.95 })
        else
            eyeBtn:SetGlyph(mediaPath .. "visibility_off.png", { 0.45, 0.45, 0.45 })
        end
        eyeBtn:SetGlyphHover(elem.enabled)

        chrome:SetDimmed(not elem.enabled)
    end
    updateEyeIcon()
    card.eyeBtn = eyeBtn


    for _, btn in ipairs({eyeBtn, deleteBtn}) do
        btn:RegisterForClicks("LeftButtonUp")
        btn:SetFrameLevel(header:GetFrameLevel() + 5)
    end


    eyeBtn:SetScript("OnClick", function()
        elem.enabled = not elem.enabled
        updateEyeIcon()
        if DF:DebugActive("TD") then
            DF:Debug("TD", "Element %d enabled=%s", elem.id, tostring(elem.enabled))
        end
        if state.UpdateTabCounts then state.UpdateTabCounts(tdDB) end
        if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
    end)



    local body = CreateFrame("Frame", nil, card, "BackdropTemplate")
    body:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, 0)
    body:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", 0, 0)
    card.body = body


    local bodyHeight
    local ApplyCollapseState
    bodyHeight = BuildElementSectionCards(GUI, body, elem, tdDB, state, page, card,
        parent:GetWidth(), function(h)
            bodyHeight = h
            ApplyCollapseState()
            RestackCards(state.cardOrder, parent, GUI.SectionCard.gap)
        end)



    function ApplyCollapseState()
        if card.collapsed then
            body:Hide()
            card.cardHeight = HEADER_HEIGHT
        else
            body:Show()
            card.cardHeight = HEADER_HEIGHT + bodyHeight
        end
        card:SetHeight(card.cardHeight)
        chrome:SetExpanded(not card.collapsed, body)
    end
    card.ApplyCollapseState = ApplyCollapseState

    header:RegisterForClicks("LeftButtonUp")
    header:SetScript("OnClick", function()
        card.collapsed = not card.collapsed
        GUI:GetCollapsedGroups()[cardKey] = card.collapsed or nil
        ApplyCollapseState()


        RestackCards(state.cardOrder, parent, GUI.SectionCard.gap)
    end)

    ApplyCollapseState()


    function card:UpdateMeta()
        local anchor = elem.anchor or "CENTER"
        local x = elem.offsetX or 0
        local y = elem.offsetY or 0
        local s = anchor .. " · " .. x .. "," .. y
        if elem.anchorTo and elem.anchorTo ~= "FRAME" then
            local targetID = tonumber(elem.anchorTo)
            if targetID and card._tdDB and card._tdDB.elements then
                for _, e in ipairs(card._tdDB.elements) do
                    if e.id == targetID then
                        local targetName
                        if e.label and e.label ~= "" then
                            targetName = e.label
                        else
                            local tct = FindContentType(e.contentType)
                            targetName = (tct and tct.label or e.contentType) .. " #" .. e.id
                        end
                        s = s .. " · → " .. targetName
                        break
                    end
                end
            end
        end
        chrome:SetSummary(s)
    end
    card:UpdateMeta()


    local totalCardH = card.collapsed and HEADER_HEIGHT or (HEADER_HEIGHT + bodyHeight)
    return card, totalCardH
end













local function RenderCardList(GUI, page, tdDB, state)





    if state.listContainer and state.listChild then
        local cw = state.listContainer:GetWidth()
        if cw and cw > 1 then
            state.listChild:SetWidth(cw)
        end
    end





    if state.cardFrames then
        for _, card in pairs(state.cardFrames) do
            card:Hide()
            card:ClearAllPoints()
            card:SetScript("OnUpdate", nil)
        end
        wipe(state.cardFrames)
    else
        state.cardFrames = {}
    end

    if state.cardOrder then wipe(state.cardOrder) else state.cardOrder = {} end





    local activeFilter = state.activeFilter
    local elementsToShow = {}
    for _, elem in ipairs(tdDB.elements) do
        if elem.contentType ~= "group" then
            local ct = FindContentType(elem.contentType)
            local cat = ct and ct.category
            if activeFilter == nil or activeFilter == "_all" or activeFilter == cat then
                table.insert(elementsToShow, elem)
            end
        end
    end

    if #elementsToShow == 0 then
        if state.emptyMsg then



            local hasAnyNonGroup = false
            for _, e in ipairs(tdDB.elements) do
                if e.contentType ~= "group" then hasAnyNonGroup = true; break end
            end
            if hasAnyNonGroup and activeFilter and activeFilter ~= "_all" then
                state.emptyMsg:SetText(L["No matching text elements. Try a different filter or click '+ Add Text Element'."])
            else
                state.emptyMsg:SetText(L["No text elements yet. Click '+ Add Text Element' to create one."])
            end
            state.emptyMsg:Show()
        end
        if state.listChild then state.listChild:SetHeight(1) end
        return
    end

    if state.emptyMsg then state.emptyMsg:Hide() end





    if not state.listChild then return end

    local y = 0
    local CARD_GAP = GUI.SectionCard.gap
    for _, elem in ipairs(elementsToShow) do
        local card, totalCardH = CreateTextElementCard(GUI, state.listChild, y, elem, tdDB, state, page)
        state.cardFrames[elem.id] = card
        state.cardOrder[#state.cardOrder + 1] = card
        y = y - totalCardH - CARD_GAP
    end
    state.listChild:SetHeight(math.max(1, -y + 4))
end

DF.TextDesigner.RenderCardList = RenderCardList






local function FullRebuildCards(GUI, page, tdDB, state)
    RenderCardList(GUI, page, tdDB, state)
    if state.groupListChild and DF.TextDesigner.RenderGroupCardList then
        DF.TextDesigner.RenderGroupCardList(GUI, page, tdDB, state)
    end
    if state.UpdateTabCounts then
        state.UpdateTabCounts(tdDB)
    end
    if DF.TextDesigner.Preview then
        DF.TextDesigner.Preview:RefreshAll()
    end
end
DF.TextDesigner.FullRebuildCards = FullRebuildCards


local function GetState(page)
    page.dfTD = page.dfTD or {
        cardFrames = {},
        pickerFrame = nil,
    }
    return page.dfTD
end









local function BuildTabStrip(GUI, parent, state, tdDB, page)




    local strip = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    strip:SetHeight(28)

    strip:SetPoint("TOPLEFT", parent, "TOPLEFT", 4, -4)
    strip:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -4, -4)
    state.tabStrip = strip


    local tabBaseline = strip:CreateTexture(nil, "ARTWORK")
    tabBaseline:SetTexture("Interface\\Buttons\\WHITE8x8")
    tabBaseline:SetHeight(1)
    tabBaseline:SetPoint("BOTTOMLEFT", 0, 0)
    tabBaseline:SetPoint("BOTTOMRIGHT", 0, 0)
    tabBaseline:SetColorTexture(C_RIGHT_PANEL_BORDER.r, C_RIGHT_PANEL_BORDER.g, C_RIGHT_PANEL_BORDER.b, 0.5)

    local TAB_GAP = 4
    local tabDefs = {
        { id = "texts",  label = L["Texts"],       accent = nil },
        { id = "groups", label = L["Text Groups"], accent = { r = 0.91, g = 0.66, b = 0.25 } },
        { id = "global", label = L["Global"],      accent = { r = 0.51, g = 0.86, b = 0.51 } },
    }

    local function SelectTab(tabID)
        state.activeTab = tabID
        for _, def in ipairs(tabDefs) do
            local btn = strip[def.id]
            if btn then btn:SetActive(def.id == tabID) end
        end
        for id, contentFrame in pairs(state.tabContents or {}) do
            if id == tabID then contentFrame:Show() else contentFrame:Hide() end
        end
    end
    state.SelectTab = SelectTab





    local tabButtons = {}
    for i, def in ipairs(tabDefs) do
        local btn = CreateFrame("Button", nil, strip, "BackdropTemplate")
        btn:SetHeight(28)
        if i == 1 then
            btn:SetPoint("TOPLEFT", strip, "TOPLEFT", 0, 0)
        else
            btn:SetPoint("TOPLEFT", tabButtons[i-1], "TOPRIGHT", TAB_GAP, 0)
        end


        local provW = parent:GetWidth()
        if provW < 100 and GUI and GUI.contentFrame then provW = GUI.contentFrame:GetWidth() end
        if provW < 100 then provW = 600 end
        btn:SetWidth(math.max(60, math.floor((TDSplitRightWidth(provW) - (#tabDefs - 1) * TAB_GAP) / #tabDefs)))


        GUI:StyleButton(btn, { tab = true, text = def.label, accent = def.accent, font = "DFFontHighlight" })
        btn.text = btn.Text
        btn:SetScript("OnClick", function() SelectTab(def.id) end)
        strip[def.id] = btn
        tabButtons[i] = btn
    end








    local function UpdateTabCounts(countDB)
        local counts = TabElementCounts(countDB or tdDB)
        for _, def in ipairs(tabDefs) do
            local c = counts[def.id]
            local btn = strip[def.id]
            if c and btn and btn.Text then
                btn.Text:SetText(("%s (%d)"):format(def.label, c))
            end
        end
    end
    state.UpdateTabCounts = UpdateTabCounts
    UpdateTabCounts()



    strip:SetScript("OnSizeChanged", function(self, w, h)
        local tabW = (w - (#tabDefs - 1) * TAB_GAP) / #tabDefs
        for _, btn in ipairs(tabButtons) do
            btn:SetWidth(tabW)
        end
    end)

    SelectTab(state.activeTab or "texts")




    C_Timer.After(0, function()
        if strip and strip:IsVisible() and strip:GetWidth() > 10 then
            local tabW = (strip:GetWidth() - (#tabDefs - 1) * TAB_GAP) / #tabDefs
            for _, btn in ipairs(tabButtons) do
                btn:SetWidth(tabW)
            end
        end
    end)

    return strip
end













local CHIP_H, CHIP_GAP, CHIP_ROW_GAP = 24, 4, 4

local function TextFilterChips()
    local out = { { key = "_all", label = L["All"] } }
    for _, cat in ipairs(CONTENT_CATEGORIES) do
        if cat ~= "group" and CategoryOffered(cat) then
            out[#out + 1] = { key = cat, label = CONTENT_CATEGORY_LABELS[cat] }
        end
    end
    return out
end







local function BuildTextFilterChips(GUI, host, state, width, page, tdDB)
    local chips = {}
    local SyncActive
    for _, chip in ipairs(TextFilterChips()) do
        local c = CreateFrame("Button", nil, host, "BackdropTemplate")
        local fs = c:CreateFontString(nil, "OVERLAY")
        GUI:SetSettingsFont(fs, 10, "OUTLINE")
        fs:SetPoint("CENTER")
        fs:SetText(chip.label)


        DF.GUI:StyleButton(c, { height = CHIP_H })
        c:SetWidth(fs:GetStringWidth() + 18)
        c.key = chip.key
        c.fs = fs
        c:SetScript("OnClick", function(self)
            state.activeFilter = self.key
            SyncActive()



            if DF.TextDesigner.RenderCardList then
                DF.TextDesigner.RenderCardList(GUI, page, tdDB, state)
            end
        end)
        chips[#chips + 1] = c
    end

    local function LayoutChips(w)
        local maxW = tonumber(w) or host:GetWidth() or 0
        if maxW <= 0 then maxW = width or 260 end
        local cx, cy = 0, 0
        for _, c in ipairs(chips) do
            local bw = c:GetWidth()
            if cx > 0 and (cx + bw) > maxW then
                cx = 0
                cy = cy - (CHIP_H + CHIP_ROW_GAP)
            end
            c:ClearAllPoints()
            c:SetPoint("TOPLEFT", host, "TOPLEFT", cx, cy)
            cx = cx + bw + CHIP_GAP
        end
        host:SetHeight(math.max(-cy + CHIP_H, CHIP_H))
    end
    LayoutChips(width)








    function SyncActive()
        local active = (state and state.activeFilter) or "_all"
        for k = 1, #chips do
            local c = chips[k]
            if c and c.SetActive then
                local on = c.key == active
                c:SetActive(on)
                c.fs:SetTextColor(on and 1 or 0.75, on and 1 or 0.75, on and 1 or 0.75)
            end
        end
    end
    SyncActive()
    return LayoutChips, SyncActive
end
P.BuildTextFilterChips = BuildTextFilterChips









local function BuildTextsHeadArea(GUI, parent, state, tdDB, page)
    local RIGHT_INSET = 22





    local hostW = parent:GetWidth() or 0
    local COL_W = (hostW > 40) and (hostW - 8 - RIGHT_INSET) or nil



    local addBtn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    addBtn:SetHeight(32)
    addBtn:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, -10)


    addBtn:SetPoint("RIGHT", parent, "RIGHT", -RIGHT_INSET, 0)
    GUI:StyleButton(addBtn, { height = 32, primary = true, icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\add.png", size = 14 }, text = L["Add Text Element"], font = "DFFontHighlight" })
    state.addBtn = addBtn







    local CAPTION_GAP = 10
    local textsCaption = parent:CreateFontString(nil, "OVERLAY")
    GUI:SetSettingsFont(textsCaption, 9, "")
    textsCaption:SetText(L["Text Elements"]:upper())
    textsCaption:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    textsCaption:SetPoint("TOPLEFT", addBtn, "BOTTOMLEFT", 0, -CAPTION_GAP)
    state.textsCaption = textsCaption

    state.activeFilter = state.activeFilter or "_all"


    local chipRow = CreateFrame("Frame", nil, parent)
    chipRow:SetPoint("TOPLEFT", textsCaption, "BOTTOMLEFT", 0, -4)



    chipRow:SetPoint("RIGHT", parent, "RIGHT", -RIGHT_INSET, 0)
    chipRow:SetHeight(CHIP_H)
    state.chipRow = chipRow
    local LayoutChips, SyncActive = BuildTextFilterChips(GUI, chipRow, state, COL_W, page, tdDB)
    state.ApplyChipState = SyncActive





    local function Measure()
        local base = 10 + 32 + CAPTION_GAP + 12
        if not chipRow then return base + 6 end
        return base + 4 + (chipRow:GetHeight() or CHIP_H) + 6
    end
    if chipRow then
        chipRow:SetScript("OnSizeChanged", function()
            if LayoutChips then LayoutChips() end
        end)
    end



    addBtn:SetScript("OnClick", function(self)
        if not BuildPicker then return end
        if not state.addPicker then
            state.addPicker = BuildPicker(GUI, parent, tdDB, function(typeKey)
                local ct = FindContentType(typeKey)
                if not ct then return end
                tdDB.nextElementID = tdDB.nextElementID or 1
                local id = tdDB.nextElementID
                tdDB.nextElementID = id + 1
                local newElem = {
                    id          = id,
                    contentType = typeKey,
                    enabled     = true,
                    label       = ComputeAutoLabel(tdDB, ct),
                }
                table.insert(tdDB.elements, newElem)



                state.activeFilter = "_all"
                if state.ApplyChipState then state.ApplyChipState() end

                DF:Debug("TD", "Added element id=%d type=%s", id, typeKey)

                if DF.TextDesigner.FullRebuildCards then
                    DF.TextDesigner.FullRebuildCards(GUI, page, tdDB, state)
                end
            end, "group")
        end
        local picker = state.addPicker
        if picker:IsShown() then
            picker:Hide()
        else
            picker:Open(self, "right")
        end
    end)
    return Measure()
end



local function BuildTextsTab(GUI, parent, state, tdDB, page)
    BuildTextsHeadArea(GUI, parent, state, tdDB, page)

    local chipRow = state.chipRow


    local listContainer = CreateFrame("ScrollFrame", nil, parent, "ScrollFrameTemplate")
    listContainer:SetPoint("TOPLEFT", chipRow, "BOTTOMLEFT", 0, -6)
    listContainer:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -22, 8)
    if DF.GUI and DF.GUI.StyleScrollBar then DF.GUI.StyleScrollBar(listContainer) end
    listContainer:EnableMouseWheel(true)
    listContainer:SetScript("OnMouseWheel", function(self, delta)
        local current = self:GetVerticalScroll()
        self:SetVerticalScroll(math.max(0, math.min(current - delta * 20, self:GetVerticalScrollRange())))
    end)

    local listChild = CreateFrame("Frame", nil, listContainer)
    listChild:SetSize(listContainer:GetWidth() > 1 and listContainer:GetWidth() or 300, 1)
    listContainer:SetScrollChild(listChild)

    state.listContainer = listContainer
    state.listChild = listChild
    state.cardFrames = state.cardFrames or {}


    local emptyMsg = listChild:CreateFontString(nil, "OVERLAY")
    GUI:SetSettingsFont(emptyMsg, 12, "")
    emptyMsg:SetPoint("CENTER", listContainer, "CENTER", 0, 0)
    emptyMsg:SetText(L["No text elements yet. Click '+ Add Text Element' to create one."])
    emptyMsg:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b, 0.8)
    emptyMsg:SetJustifyH("CENTER")
    emptyMsg:SetWidth((listContainer:GetWidth() > 1 and listContainer:GetWidth() or 300) - 20)
    state.emptyMsg = emptyMsg




    listContainer:HookScript("OnSizeChanged", function(self, w, h)
        if w and w > 1 then
            listChild:SetWidth(w)
            emptyMsg:SetWidth(w - 20)
        end
    end)



    if DF.TextDesigner.RenderCardList then
        DF.TextDesigner.RenderCardList(GUI, page, tdDB, state)
    end
end








local function CreateGroupCard(GUI, parent, yPos, elem, tdDB, state, page)



    local HEADER_HEIGHT = GUI.SectionCard.header



    local card = CreateFrame("Frame", nil, parent)
    card:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, yPos)
    card:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, yPos)

    local groupColor = CATEGORY_COLORS.group




    local cardKey = "td_group_" .. tostring(elem.id)
    card.collapsed = GUI:GetCollapsedGroups()[cardKey] == true
    card.cardKey = cardKey


    local header = CreateFrame("Button", nil, card)
    header:SetPoint("TOPLEFT", card, "TOPLEFT", 0, 0)
    header:SetPoint("TOPRIGHT", card, "TOPRIGHT", 0, 0)
    local chrome = GUI:CreateCardChrome(card, header, { expanded = not card.collapsed })
    card.header = header
    card.chrome = chrome

    local mediaPath = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\"


    local arrow = chrome.chevron
    card.collapseArrow = arrow


    local chip = header:CreateTexture(nil, "OVERLAY")
    chip:SetSize(4, 18)
    chip:SetPoint("LEFT", arrow, "RIGHT", GUI.SectionCard.titleGap, 0)
    chip:SetColorTexture(groupColor.r, groupColor.g, groupColor.b, groupColor.a or 1)


    local title = chrome.title
    local displayName = (elem.label and elem.label ~= "" and elem.label) or L["Text Group"]
    title:SetText(displayName)
    card.title = title



    chrome:LayoutText(chip, 8, 52)
    card.meta = chrome.summary



    local ICON_SIZE = 18
    local ICON_GAP = 4



    local function DeleteThisGroup()
        for i, e in ipairs(tdDB.elements) do
            if e.id == elem.id then
                table.remove(tdDB.elements, i)
                break
            end
        end
        if DF.TextDesigner.FullRebuildCards then
            DF.TextDesigner.FullRebuildCards(GUI, page, tdDB, state)
        end
        DF:Debug("TD", "Deleted group id=%d", elem.id)
    end

    local deleteBtn = GUI:CreateCloseButton(header, {
        size = 22,
        onClick = DeleteThisGroup,
    })
    deleteBtn:SetPoint("RIGHT", header, "RIGHT", -4, 0)
    card.deleteBtn = deleteBtn


    local eyeBtn = DF.GUI:CreateGlyphButton(header, { size = ICON_SIZE })
    eyeBtn:SetPoint("RIGHT", deleteBtn, "LEFT", -ICON_GAP, 0)



    local function updateEyeIcon()
        if elem.enabled then
            eyeBtn:SetGlyph(mediaPath .. "visibility.png", { 0.95, 0.95, 0.95 })
        else
            eyeBtn:SetGlyph(mediaPath .. "visibility_off.png", { 0.45, 0.45, 0.45 })
        end
        eyeBtn:SetGlyphHover(elem.enabled)

        chrome:SetDimmed(not elem.enabled)
    end
    updateEyeIcon()
    eyeBtn:SetScript("OnClick", function()
        elem.enabled = not elem.enabled
        updateEyeIcon()
        if DF:DebugActive("TD") then
            DF:Debug("TD", "Group %d enabled=%s", elem.id, tostring(elem.enabled))
        end
        if state.UpdateTabCounts then state.UpdateTabCounts(tdDB) end
        if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
    end)
    card.eyeBtn = eyeBtn


    for _, btn in ipairs({eyeBtn, deleteBtn}) do
        btn:RegisterForClicks("LeftButtonUp")
        btn:SetFrameLevel(header:GetFrameLevel() + 5)
    end



    local body = CreateFrame("Frame", nil, card, "BackdropTemplate")
    body:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, 0)
    body:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", 0, 0)
    card.body = body


    elem.groupItems = elem.groupItems or {}
    elem.groupSeparator = elem.groupSeparator or " / "








    local bodyHeight
    local ApplyCollapseState
    bodyHeight = BuildElementSectionCards(GUI, body, elem, tdDB, state, page, card,
        parent:GetWidth(), function(h)
            bodyHeight = h
            ApplyCollapseState()
            RestackCards(state.groupCardOrder, parent, GUI.SectionCard.gap)
        end)


    chrome:SetSummary(("(%d %s)"):format(#elem.groupItems, (#elem.groupItems == 1) and L["item"] or L["items"]))



    function ApplyCollapseState()
        if card.collapsed then
            body:Hide()
            card.cardHeight = HEADER_HEIGHT
        else
            body:Show()
            card.cardHeight = HEADER_HEIGHT + bodyHeight
        end
        card:SetHeight(card.cardHeight)
        chrome:SetExpanded(not card.collapsed, body)
    end
    card.ApplyCollapseState = ApplyCollapseState

    header:RegisterForClicks("LeftButtonUp")
    header:SetScript("OnClick", function()
        card.collapsed = not card.collapsed
        GUI:GetCollapsedGroups()[cardKey] = card.collapsed or nil
        ApplyCollapseState()

        RestackCards(state.groupCardOrder, parent, GUI.SectionCard.gap)
    end)

    ApplyCollapseState()

    local totalCardH = card.collapsed and HEADER_HEIGHT or (HEADER_HEIGHT + bodyHeight)
    return card, totalCardH
end








local function RenderGroupCardList(GUI, page, tdDB, state)
    if not state.groupListChild or not state.groupListContainer then return end

    state.groupListChild:SetWidth(state.groupListContainer:GetWidth())

    if state.groupCardFrames then
        for _, card in pairs(state.groupCardFrames) do
            card:Hide()
            card:ClearAllPoints()
            card:SetScript("OnUpdate", nil)
        end
        wipe(state.groupCardFrames)
    else
        state.groupCardFrames = {}
    end

    if state.groupCardOrder then wipe(state.groupCardOrder) else state.groupCardOrder = {} end

    local groupsToShow = {}
    for _, elem in ipairs(tdDB.elements) do
        if elem.contentType == "group" then
            table.insert(groupsToShow, elem)
        end
    end

    if #groupsToShow == 0 then
        if state.groupEmptyMsg then state.groupEmptyMsg:Show() end
        state.groupListChild:SetHeight(1)
        return
    end

    if state.groupEmptyMsg then state.groupEmptyMsg:Hide() end

    local y = 0
    local CARD_GAP = GUI.SectionCard.gap
    for _, elem in ipairs(groupsToShow) do
        local card, totalCardH = CreateGroupCard(GUI, state.groupListChild, y, elem, tdDB, state, page)
        state.groupCardFrames[elem.id] = card
        state.groupCardOrder[#state.groupCardOrder + 1] = card
        y = y - totalCardH - CARD_GAP
    end
    state.groupListChild:SetHeight(math.max(1, -y + 4))
end
DF.TextDesigner.RenderGroupCardList = RenderGroupCardList










local function BuildGroupsHeadArea(GUI, parent, state, tdDB, page)
    local RIGHT_INSET = 22


    local addBtn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    addBtn:SetHeight(32)
    addBtn:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, -10)


    addBtn:SetPoint("RIGHT", parent, "RIGHT", -RIGHT_INSET, 0)
    GUI:StyleButton(addBtn, { height = 32, primary = true, icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\add.png", size = 14 }, text = L["Add Group"], font = "DFFontHighlight" })

    addBtn:SetScript("OnClick", function()

        tdDB.nextElementID = tdDB.nextElementID or 1
        local id = tdDB.nextElementID
        tdDB.nextElementID = id + 1
        local groupCT = FindContentType("group")
        local elem = {
            id = id,
            contentType = "group",
            enabled = true,
            label = ComputeAutoLabel(tdDB, groupCT),
            groupItems = {},
            groupSeparator = " / ",
            abbreviate = true,
        }
        table.insert(tdDB.elements, elem)
        if DF.TextDesigner.FullRebuildCards then
            DF.TextDesigner.FullRebuildCards(GUI, page, tdDB, state)
        end
        DF:Debug("TD", "Added group id=%d", id)
    end)




    local groupsCaption = parent:CreateFontString(nil, "OVERLAY")
    GUI:SetSettingsFont(groupsCaption, 9, "")
    groupsCaption:SetText(L["Text Groups"]:upper())
    groupsCaption:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    groupsCaption:SetPoint("TOPLEFT", addBtn, "BOTTOMLEFT", 0, -10)
    state.groupsCaption = groupsCaption
    state.groupAddBtn = addBtn
    return 10 + 32 + 10 + 12 + 4
end

local function BuildGroupsTab(GUI, parent, state, tdDB, page)
    BuildGroupsHeadArea(GUI, parent, state, tdDB, page)
    local groupsCaption = state.groupsCaption


    local listContainer = CreateFrame("ScrollFrame", nil, parent, "ScrollFrameTemplate")
    listContainer:SetPoint("TOPLEFT", groupsCaption, "BOTTOMLEFT", 0, -4)
    listContainer:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -22, 8)
    if DF.GUI and DF.GUI.StyleScrollBar then DF.GUI.StyleScrollBar(listContainer) end
    listContainer:EnableMouseWheel(true)
    listContainer:SetScript("OnMouseWheel", function(self, delta)
        local current = self:GetVerticalScroll()
        self:SetVerticalScroll(math.max(0, math.min(current - delta * 20, self:GetVerticalScrollRange())))
    end)

    local listChild = CreateFrame("Frame", nil, listContainer)
    listChild:SetSize(listContainer:GetWidth() > 1 and listContainer:GetWidth() or 300, 1)
    listContainer:SetScrollChild(listChild)

    state.groupListContainer = listContainer
    state.groupListChild = listChild
    state.groupCardFrames = state.groupCardFrames or {}


    local emptyMsg = listChild:CreateFontString(nil, "OVERLAY")
    GUI:SetSettingsFont(emptyMsg, 12, "")
    emptyMsg:SetPoint("CENTER", listContainer, "CENTER", 0, 0)
    emptyMsg:SetText(L["No groups yet. Click '+ Add Group' to create one."])
    emptyMsg:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b, 0.8)
    emptyMsg:SetJustifyH("CENTER")
    emptyMsg:SetWidth((listContainer:GetWidth() > 1 and listContainer:GetWidth() or 300) - 20)
    state.groupEmptyMsg = emptyMsg




    listContainer:HookScript("OnSizeChanged", function(self, w, h)
        if w and w > 1 then
            listChild:SetWidth(w)
            emptyMsg:SetWidth(w - 20)
        end
    end)


    if DF.TextDesigner.RenderGroupCardList then
        DF.TextDesigner.RenderGroupCardList(GUI, page, tdDB, state)
    end
end




local function BuildGlobalTab(GUI, parent, state, tdDB, page, group)
    local defaults = tdDB.globalDefaults


    if defaults then defaults._skipOverrideIndicators = true end

    local y = -60


    local function place(w, step)
        if group then group:AddWidget(w) return end
        w:SetPoint("TOPLEFT", parent, "TOPLEFT", 14, y)
        y = y - (step or 44)
    end




    if group then
        place(GUI:CreateNote(parent,
            L["These defaults apply to all text elements that haven't been individually customized."],
            { width = 240 }))
    else
        local label = parent:CreateFontString(nil, "OVERLAY")
        GUI:SetSettingsFont(label, 9, "")
        label:SetText(L["Global Defaults"]:upper())
        label:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        label:SetPoint("TOPLEFT", parent, "TOPLEFT", 14, -14)

        local desc = parent:CreateFontString(nil, "OVERLAY")
        GUI:SetSettingsFont(desc, 10, "")
        desc:SetText(L["These defaults apply to all text elements that haven't been individually customized."])
        desc:SetWidth(parent:GetWidth() - 28)
        desc:SetJustifyH("LEFT")
        desc:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -6)
        desc:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    end




    local function refreshCB()
        if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
    end

    local fontDrop
    if GUI.CreateFontDropdown then
        fontDrop = GUI:CreateFontDropdown(parent, L["Font"], defaults, "font", refreshCB)
    else
        fontDrop = GUI:CreateDropdown(parent, L["Font"], {[defaults.font] = defaults.font}, defaults, "font", refreshCB)
    end
    place(fontDrop, 44)

    local sizeSlider = GUI:CreateSlider(parent, L["Size"], 6, 40, 1, defaults, "fontSize", refreshCB, refreshCB)
    place(sizeSlider, 44)

    local outlineDrop = GUI:CreateOutlineDropdown(parent, L["Outline"], defaults, "outline", refreshCB)
    place(outlineDrop, 44)

    local shadowCheck = GUI:CreateShadowCheckbox(parent, L["Shadow"], defaults, "outline", refreshCB)
    place(shadowCheck, 44)

    local colorPicker = GUI:CreateColorPicker(parent, L["Color"], defaults, "color", true, refreshCB, function()

        if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshThrottled() end
    end, true)
    place(colorPicker, 44)



    local function UpdateColorGrey()
        local active = not defaults.useClassColor
        if colorPicker.SetEnabled then colorPicker:SetEnabled(active) end
        colorPicker:SetAlpha(active and 1 or 0.4)
    end
    local classColorCheck = GUI:CreateCheckbox(parent, L["Use Class Color"], defaults, "useClassColor", function()
        UpdateColorGrey()
        refreshCB()
    end)
    place(classColorCheck, 44)

    UpdateColorGrey()






    if group then
        place(GUI:CreateNote(parent,
            L["Rebuild the element list from your current built-in name, health, and status text. This replaces all existing Text Designer elements for this mode."],
            { width = 240 }))
    else
        local importDesc = parent:CreateFontString(nil, "OVERLAY")
        GUI:SetSettingsFont(importDesc, 10, "")
        importDesc:SetText(L["Rebuild the element list from your current built-in name, health, and status text. This replaces all existing Text Designer elements for this mode."])
        importDesc:SetWidth(parent:GetWidth() - 28)
        importDesc:SetJustifyH("LEFT")
        importDesc:SetPoint("TOPLEFT", parent, "TOPLEFT", 14, y)
        importDesc:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        y = y - 36
    end

    local importBtn = GUI:CreateButton(parent, L["Import Current Text Settings"], 220, 24, function()
        if DF.MigrateTextDesignerFromLegacy then
            DF:MigrateTextDesignerFromLegacy(true)
        end
        if DF.TextDesigner.FullRebuildCards then
            DF.TextDesigner.FullRebuildCards(GUI, page, tdDB, state)
        end
        if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
    end)
    place(importBtn, 30)
end














local function CreateEnableBanner(GUI, parent, tdDB, onToggle)
    local bar = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    bar:SetHeight(44)
    GUI:CreatePanelBackdrop(bar, {
        bgColor = {r = 0.14, g = 0.14, b = 0.14}, bgAlpha = 1,
        borderColor = {r = 0.30, g = 0.30, b = 0.30, a = 0.5},
    })




    local enableCheck = GUI:CreateCheckbox(
        bar,
        L["Enable Text Designer"],
        tdDB,
        "enabled",
        function()
            if DF:DebugActive("TD") then
                DF:Debug("TD", "Enable Text Designer = %s", tostring(tdDB.enabled))
            end
            if onToggle then onToggle() end
            if DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
        end
    )
    enableCheck:SetPoint("LEFT", bar, "LEFT", 10, 7)

    if enableCheck.label then enableCheck.label:SetFontObject(DFFontNormal) end
    local enableSub = bar:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    enableSub:SetPoint("TOPLEFT", enableCheck.label or enableCheck, "BOTTOMLEFT", 0, -1)
    enableSub:SetText(L["Custom name, health and status text"])
    enableSub:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)

    bar.enableCheck = enableCheck
    return bar
end




























local function TDEditTarget(GUI, db, target)
    if target then
        local name = target.getName and target.getName() or nil
        local lib = DF.GetTextDesignerPresets and DF:GetTextDesignerPresets()
        local cfg = lib and ((name and lib[name]) or lib[DF.DEFAULT_PRESET]) or nil
        local size = target.getSizeDB and target.getSizeDB() or nil
        return cfg, name, size or target.sizeDB or db or {}
    end
    local mode = (GUI and GUI.SelectedMode) or "party"
    local cfg = DF.GetModeBaseTextDesigner and DF:GetModeBaseTextDesigner(mode)
    local name = DF.GetModeDesignerPresetName and DF:GetModeDesignerPresetName("text", mode)
    return cfg, name, (DF.GetDB and DF:GetDB(mode)) or {}
end
DF.TextDesigner._EditTarget = TDEditTarget

local function BuildTextDesignerIsland(GUI, page, db, opts)
    local target = opts and opts.target or nil






    local tdDB, _tdTargetName, _tdSizeDB = TDEditTarget(GUI, db, target)
    tdDB = tdDB or (DF.TextDesigner:EnsureDB(db))

    P.offerRingAnchors = (target and target.ringAnchors) and true or false

    P.offerPetTokens = (DF.IS_FOREVER and target and target.petTokens) and true or false
    DF.TextDesigner:EnsureDB({ textDesigner = tdDB })
    local state = GetState(page)







    if GUI.PinChildToViewport then GUI.PinChildToViewport(page) end
    page.RefreshStates = function(self)
        if self.child then
            self.child:SetHeight(self:GetHeight())
            if GUI.contentFrame then


                self.child:SetWidth(GUI.PageChildWidth(GUI.contentFrame:GetWidth()))
            end
        end



        if state.previewPanel and state.previewPanel.RefreshGeometry then
            state.previewPanel.RefreshGeometry()
        end




        local PV = DF.TextDesigner.Preview
        if state.mockFrame and PV and PV.Bind then PV:Bind(state.mockFrame, tdDB) end
    end






    local _tdFDB = _tdSizeDB or {}
    local _tdW, _tdH = _tdFDB.frameWidth or 125, _tdFDB.frameHeight or 64





    local _tdLayout = (not target) and (DF.AutoProfilesUI and (DF.AutoProfilesUI.editingProfile or DF.AutoProfilesUI.activeRuntimeProfile)) or nil






    local _tdEditing = (not target) and (DF.AutoProfilesUI and DF.AutoProfilesUI.IsEditing and DF.AutoProfilesUI:IsEditing()) or false


    local _tdPreset = _tdTargetName
    if state.built and (state.activeDB ~= db or state.builtFrameW ~= _tdW or state.builtFrameH ~= _tdH or state.builtLayout ~= _tdLayout or state.builtPreset ~= _tdPreset or state.builtEditing ~= _tdEditing) then
        if state.cardFrames then
            for _, card in pairs(state.cardFrames) do
                card:Hide()
                card:ClearAllPoints()
                card:SetScript("OnUpdate", nil)
            end
            wipe(state.cardFrames)
        end
        state.cardOrder = nil
        state.groupCardOrder = nil
        if state.presetBar        then state.presetBar:Hide();         state.presetBar:ClearAllPoints()         end
        if state.controlsBar       then state.controlsBar:Hide();       state.controlsBar:ClearAllPoints()       end
        if state.enableCheck       then state.enableCheck:Hide();       state.enableCheck:ClearAllPoints()       end
        if state.previewPanel      then state.previewPanel:Hide();      state.previewPanel:ClearAllPoints()      end
        if state.rightAnchorFrame  then state.rightAnchorFrame:Hide();  state.rightAnchorFrame:ClearAllPoints()  end
        if state.tabStrip          then state.tabStrip:Hide();          state.tabStrip:ClearAllPoints()          end






        if state.addBtn        then state.addBtn:Hide();        state.addBtn:ClearAllPoints()        end
        if state.chipRow       then state.chipRow:Hide();       state.chipRow:ClearAllPoints()       end
        if state.listContainer then state.listContainer:Hide(); state.listContainer:ClearAllPoints() end
        if state.listChild     then state.listChild:Hide();     state.listChild:ClearAllPoints()     end
        if state.emptyMsg      then state.emptyMsg:Hide();      state.emptyMsg:ClearAllPoints()      end
        if state.addPicker     then state.addPicker:Hide();     state.addPicker:ClearAllPoints()     end




        if state.groupCardFrames then
            for _, card in pairs(state.groupCardFrames) do
                card:Hide()
                card:ClearAllPoints()
                card:SetScript("OnUpdate", nil)
            end
            wipe(state.groupCardFrames)
        end
        if state.groupAddBtn        then state.groupAddBtn:Hide();        state.groupAddBtn:ClearAllPoints()        end
        if state.groupListContainer then state.groupListContainer:Hide(); state.groupListContainer:ClearAllPoints() end
        if state.groupListChild     then state.groupListChild:Hide();     state.groupListChild:ClearAllPoints()     end
        if state.groupEmptyMsg      then state.groupEmptyMsg:Hide();      state.groupEmptyMsg:ClearAllPoints()      end
        if state.disabledOverlay    then state.disabledOverlay:Hide();    state.disabledOverlay:ClearAllPoints()    end
        if state.scaleSlider        then state.scaleSlider:Hide();        state.scaleSlider:ClearAllPoints()        end
        if state.hoverToggle        then state.hoverToggle:Hide();        state.hoverToggle:ClearAllPoints()        end
        state.hoverToggle = nil
        if state.tabContents       then
            for _, frame in pairs(state.tabContents) do
                frame:Hide()
                frame:ClearAllPoints()
            end
            wipe(state.tabContents)
        end
        state.presetBar         = nil
        state.controlsBar       = nil
        state.enableCheck       = nil
        state.previewPanel      = nil
        state.rightAnchorFrame  = nil
        state.tabStrip          = nil
        state.SelectTab         = nil
        state.tabContents       = nil





        state.addBtn            = nil
        state.chipRow           = nil
        state.ApplyChipState    = nil
        state.activeFilter      = nil
        state.listContainer     = nil
        state.listChild         = nil
        state.emptyMsg          = nil
        state.addPicker         = nil
        state.groupAddBtn        = nil
        state.groupListContainer = nil
        state.groupListChild     = nil
        state.groupEmptyMsg      = nil
        state.groupCardFrames    = nil
        state.disabledOverlay    = nil
        state.scaleSlider        = nil
        state.mockFrame          = nil
        state.built = false
    end

    if state.built then return end
    state.built = true
    state.activeDB = db
    state.builtFrameW = _tdW
    state.builtFrameH = _tdH
    state.builtLayout = _tdLayout
    state.builtPreset = _tdPreset
    state.builtEditing = _tdEditing



    local _tdTopY = -8
    if _tdEditing then
        _tdTopY = -56
    end


    local presetBar
    if GUI.CreateDesignerPresetBar then
        local barOpts = {
            kind = "text",
            getMode = function() return (GUI and GUI.SelectedMode) or "party" end,
            onChange = function()
                if target and target.onChange then target.onChange() end





                if C_Timer and C_Timer.After then
                    C_Timer.After(0, function()
                        if DF.BuildTextDesignerPage then DF.BuildTextDesignerPage(GUI, page, db, nil, nil, opts) end
                        if DF.TextDesigner and DF.TextDesigner.Preview then DF.TextDesigner.Preview:RefreshAll() end
                        if DF.UpdateAllFrames then DF:UpdateAllFrames() end
                    end)
                end
            end,
        }

        for k, v in pairs(target and target.bar or {}) do barOpts[k] = v end
        presetBar = GUI:CreateDesignerPresetBar(page.child, barOpts)

        state.presetBar = presetBar
    end








    local RefreshDisabledOverlay

    local controlsBar = CreateEnableBanner(GUI, page.child, tdDB, function()
        if RefreshDisabledOverlay then RefreshDisabledOverlay() end
    end)
    controlsBar:SetPoint("TOPLEFT", page.child, "TOPLEFT", 0, _tdTopY)
    controlsBar:SetPoint("TOPRIGHT", page.child, "TOPRIGHT", 0, _tdTopY)
    state.controlsBar = controlsBar
    state.enableCheck = controlsBar.enableCheck




    if presetBar then
        presetBar:SetPoint("TOPLEFT", controlsBar, "BOTTOMLEFT", 0, -8)
        presetBar:SetPoint("TOPRIGHT", controlsBar, "BOTTOMRIGHT", 0, -8)
    end
    local headerBottom = presetBar or controlsBar





    local previewPanel = CreateFrame("Frame", nil, page.child, "BackdropTemplate")




    GUI:CreatePanelBackdrop(previewPanel, {
        bgColor = C_RIGHT_PANEL_BG, bgAlpha = C_RIGHT_PANEL_BG.a,
        borderColor = C_RIGHT_PANEL_BORDER,
    })
    previewPanel:SetPoint("TOPLEFT", headerBottom, "BOTTOMLEFT", 0, -10)


    previewPanel:SetPoint("BOTTOM", page.child, "BOTTOM", 0, 0)

    state.previewPanel = previewPanel


    local previewLabel = previewPanel:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    previewLabel:SetPoint("TOPLEFT", 8, -4)
    previewLabel:SetText(L["FRAME PREVIEW"] or "FRAME PREVIEW")
    previewLabel:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)





    local mockFrame
    local chrome = { textures = {}, backdrop = { {r = 0.07, g = 0.07, b = 0.07, a = 1}, {r = 0.27, g = 0.27, b = 0.27, a = 1} } }
    previewPanel.mockChrome = chrome
    do
        local frameDB = _tdSizeDB or DF.PartyDefaults or {}
        local FRAME_W = frameDB.frameWidth or 125
        local FRAME_H = frameDB.frameHeight or 64
        local POWER_H = frameDB.powerBarHeight or 4
        local showPower = frameDB.showPowerBar

        mockFrame = CreateFrame("Frame", nil, previewPanel, "BackdropTemplate")


        mockFrame.dfTDHoverToggle = (target and target.ringAnchors) and true or nil
        mockFrame:SetSize(FRAME_W, FRAME_H)
        mockFrame:SetPoint("CENTER", previewPanel, "CENTER", 0, -4)
        mockFrame:SetScale((tdDB.previewScale or 1.0) * (GUI.PreviewUnscale and GUI.PreviewUnscale() or 1))
        ApplyBackdrop(mockFrame, {r = 0.07, g = 0.07, b = 0.07, a = 1}, {r = 0.27, g = 0.27, b = 0.27, a = 1})
        previewPanel.mockFrame = mockFrame
        state.mockFrame = mockFrame

        if DF.TextDesigner.Preview then
            DF.TextDesigner.Preview:Init(state.mockFrame, tdDB)
        end

        local healthTexPath = frameDB.healthTexture or DF.STOCK_BAR_TEXTURE


        local healthBg = mockFrame:CreateTexture(nil, "BACKGROUND")
        healthBg:SetPoint("TOPLEFT", 1, -1)
        if showPower then
            healthBg:SetPoint("BOTTOMRIGHT", mockFrame, "BOTTOMRIGHT", -1, POWER_H + 1)
        else
            healthBg:SetPoint("BOTTOMRIGHT", mockFrame, "BOTTOMRIGHT", -1, 1)
        end
        healthBg:SetColorTexture(0, 0, 0, 0.4)
        chrome.textures[#chrome.textures + 1] = healthBg


        local healthFill = mockFrame:CreateTexture(nil, "ARTWORK")
        healthFill:SetPoint("TOPLEFT", 1, -1)
        if showPower then
            healthFill:SetPoint("BOTTOMLEFT", mockFrame, "BOTTOMLEFT", 1, POWER_H + 1)
        else
            healthFill:SetPoint("BOTTOMLEFT", mockFrame, "BOTTOMLEFT", 1, 1)
        end
        healthFill:SetWidth(FRAME_W * 0.72)
        healthFill:SetTexture(healthTexPath)
        healthFill:SetVertexColor(0.18, 0.80, 0.44, 0.85)



        previewPanel.healthFill = healthFill
        chrome.textures[#chrome.textures + 1] = healthFill


        local missingHealth = mockFrame:CreateTexture(nil, "ARTWORK")
        missingHealth:SetPoint("TOPRIGHT", mockFrame, "TOPRIGHT", -1, -1)
        if showPower then
            missingHealth:SetPoint("BOTTOMRIGHT", mockFrame, "BOTTOMRIGHT", -1, POWER_H + 1)
        else
            missingHealth:SetPoint("BOTTOMRIGHT", mockFrame, "BOTTOMRIGHT", -1, 1)
        end
        missingHealth:SetWidth(FRAME_W * 0.28)
        missingHealth:SetColorTexture(0, 0, 0, 0.4)
        previewPanel.missingHealth = missingHealth
        chrome.textures[#chrome.textures + 1] = missingHealth


        if showPower then
            local powerBg = mockFrame:CreateTexture(nil, "ARTWORK")
            powerBg:SetPoint("BOTTOMLEFT", 1, 1)
            powerBg:SetPoint("BOTTOMRIGHT", mockFrame, "BOTTOMRIGHT", -1, 0)
            powerBg:SetHeight(POWER_H)
            powerBg:SetColorTexture(0.07, 0.07, 0.07, 1)

            local powerFill = mockFrame:CreateTexture(nil, "ARTWORK", nil, 1)
            powerFill:SetPoint("BOTTOMLEFT", 1, 1)
            powerFill:SetHeight(POWER_H)
            powerFill:SetWidth(FRAME_W * 0.85)
            powerFill:SetColorTexture(0.27, 0.53, 1, 0.9)

            local powerBorder = mockFrame:CreateTexture(nil, "ARTWORK", nil, 2)
            powerBorder:SetPoint("BOTTOMLEFT", mockFrame, "BOTTOMLEFT", 1, POWER_H)
            powerBorder:SetPoint("BOTTOMRIGHT", mockFrame, "BOTTOMRIGHT", -1, POWER_H)
            powerBorder:SetHeight(1)
            powerBorder:SetColorTexture(0.2, 0.2, 0.2, 1)
            chrome.textures[#chrome.textures + 1] = powerBg
            chrome.textures[#chrome.textures + 1] = powerFill
            chrome.textures[#chrome.textures + 1] = powerBorder
        end


    end











    previewPanel.RefreshGeometry = function()
        local m = state.mockFrame
        if not m then return end
        local _, _, fdb = TDEditTarget(GUI, db, target)
        fdb = fdb or DF.PartyDefaults or {}
        local w = fdb.frameWidth or 125
        local h = fdb.frameHeight or 64
        m:SetSize(w, h)
        if previewPanel.healthFill then previewPanel.healthFill:SetWidth(w * 0.72) end
        if previewPanel.missingHealth then previewPanel.missingHealth:SetWidth(w * 0.28) end
        if target and target.decorateMock then
            target.decorateMock(m, previewPanel.mockChrome)

            local PV = DF.TextDesigner.Preview
            if PV and PV.RefreshPreview then PV:RefreshPreview() end
        end



        local want = (tdDB.previewScale or 1.0) * (GUI.PreviewUnscale and GUI.PreviewUnscale() or 1)


        local cw, ch = previewPanel:GetWidth() or 0, previewPanel:GetHeight() or 0
        if cw < 2 or ch < 2 then
            m:SetScale(want)
            return
        end


        local fit = math.min((cw - 16) / w, (ch - 28) / h)
        m:SetScale(math.max(0.2, math.min(want, fit)))
    end
    previewPanel.RefreshGeometry()
    if GUI.OnWindowScaleChanged then GUI.OnWindowScaleChanged(previewPanel, previewPanel.RefreshGeometry) end






    local scaleSlider = GUI:CreateSlider(previewPanel, L["Preview Scale"], 0.75, 2.5, 0.05, tdDB, "previewScale",
        function()
            if previewPanel.RefreshGeometry then previewPanel.RefreshGeometry() end
        end,
        function()
            if previewPanel.RefreshGeometry then previewPanel.RefreshGeometry() end
        end
    )
    scaleSlider:SetPoint("TOPLEFT", previewLabel, "BOTTOMLEFT", -4, -4)
    scaleSlider:SetSize(220, 30)
    state.scaleSlider = scaleSlider




    if target and target.ringAnchors then
        local hoverState = { on = mockFrame._tdForceHover and true or false }
        local hoverToggle = GUI:CreateCheckbox(previewPanel, L["Show Hover State"], hoverState, "on", function()
            mockFrame._tdForceHover = hoverState.on and true or nil
            if DF.OnFrameHoverChanged then DF:OnFrameHoverChanged(mockFrame, hoverState.on) end
        end)
        hoverToggle:SetPoint("TOPLEFT", scaleSlider, "BOTTOMLEFT", 0, -6)
        state.hoverToggle = hoverToggle
        if DF.TextDesigner.Render and DF.TextDesigner.Render.SpotRegion then
            local markers = mockFrame._tdSpotMarkers or {}
            mockFrame._tdSpotMarkers = markers
            for key in pairs(DF.TextDesigner.Render.SPOTS) do
                local spot = DF.TextDesigner.Render.SpotRegion(mockFrame, key)
                local m = markers[key]
                if not m then
                    m = spot:CreateTexture(nil, "OVERLAY")
                    m:SetSize(4, 4)
                    m:SetPoint("CENTER", spot, "CENTER", 0, 0)
                    m:SetColorTexture(1, 1, 1, 0.35)
                    markers[key] = m
                end
                m:Show()
            end
        end
    end


    local previewNote = previewPanel:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    previewNote:SetPoint("BOTTOM", previewPanel, "BOTTOM", 0, 10)
    previewNote:SetText(L["Preview placeholder (visual mockup)"])
    previewNote:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 0.8)


    tdPreviewNeed = math.max(TD_LEFT_FLOOR,
        GUI.DesignerPreviewWidth and GUI.DesignerPreviewWidth() or 0)
    local function ApplySplit(total)
        if total and total >= 100 then previewPanel:SetWidth(TDSplitLeftWidth(total)) end
    end
    local splitW = page.child:GetWidth()
    if not splitW or splitW < 100 then
        splitW = GUI.PageChildWidth(GUI.contentFrame and GUI.contentFrame:GetWidth() or 600)
    end
    ApplySplit(splitW)
    if not page.child._dfTDSplitHooked then
        page.child._dfTDSplitHooked = true
        page.child:HookScript("OnSizeChanged", function(_, w)
            local pp = GetState(page).previewPanel
            if pp and w and w >= 100 then pp:SetWidth(TDSplitLeftWidth(w)) end
        end)
    end




    local rightAnchorFrame = CreateFrame("Frame", nil, page.child, "BackdropTemplate")
    rightAnchorFrame:SetPoint("TOPLEFT", previewPanel, "TOPRIGHT", 6, 0)
    rightAnchorFrame:SetPoint("BOTTOMRIGHT", page.child, "BOTTOMRIGHT", 0, 0)
    GUI:CreatePanelBackdrop(rightAnchorFrame, {
        bgColor = C_RIGHT_PANEL_BG, bgAlpha = C_RIGHT_PANEL_BG.a,
        borderColor = C_RIGHT_PANEL_BORDER,
    })
    state.rightAnchorFrame = rightAnchorFrame


    local tabStrip = BuildTabStrip(GUI, rightAnchorFrame, state, tdDB, page)


    state.tabContents = {}
    local function CreateTabContentFrame()
        local f = CreateFrame("Frame", nil, rightAnchorFrame)
        f:SetPoint("TOPLEFT", tabStrip, "BOTTOMLEFT", 0, -4)
        f:SetPoint("BOTTOMRIGHT", rightAnchorFrame, "BOTTOMRIGHT", 0, 0)
        f:Hide()
        return f
    end
    state.tabContents.texts  = CreateTabContentFrame()
    state.tabContents.groups = CreateTabContentFrame()
    state.tabContents.global = CreateTabContentFrame()

    state.activeTab = state.activeTab or "texts"

    BuildTextsTab(GUI, state.tabContents.texts, state, tdDB, page)
    BuildGroupsTab(GUI, state.tabContents.groups, state, tdDB, page)
    BuildGlobalTab(GUI, state.tabContents.global, state, tdDB, page)


    state.tabContents[state.activeTab]:Show()





    local disabledOverlay = GUI:CreateDisabledOverlay(page.child, {
        label = L["Text Designer is disabled"],
    })
    disabledOverlay:SetPoint("TOPLEFT", headerBottom, "BOTTOMLEFT", 0, 0)
    disabledOverlay:SetPoint("BOTTOMRIGHT", page.child, "BOTTOMRIGHT", 0, 0)

    state.disabledOverlay = disabledOverlay

    RefreshDisabledOverlay = function()
        if not state.disabledOverlay then return end
        if tdDB.enabled then
            state.disabledOverlay:Hide()
        else
            state.disabledOverlay:Show()
        end
    end
    RefreshDisabledOverlay()
end










function DF.BuildTextDesignerPage(GUI, page, db, Add, AddSpace, opts)
    return BuildTextDesignerIsland(GUI, page, db, opts)
end
