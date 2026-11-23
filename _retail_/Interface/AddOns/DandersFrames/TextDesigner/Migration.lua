local addonName, DF = ...









local ipairs, pairs, type = ipairs, pairs, type



local function copyColor(c)
    if type(c) ~= "table" then return {r = 1, g = 1, b = 1, a = 1} end
    return {r = c.r or 1, g = c.g or 1, b = c.b or 1, a = c.a or 1}
end





local function appearanceOverrides()
    return {
        font          = true,
        fontSize      = true,
        outline       = true,
        color         = true,
        useClassColor = true,
    }
end












local function buildHealthElement(db, nextID)




    local healthFormat = db.healthTextFormat or "CURRENTMAX"
    if healthFormat == "NONE" then

        return nil
    end



    local healthCommon = {
        anchor        = db.healthTextAnchor,
        offsetX       = db.healthTextX,
        offsetY       = db.healthTextY,
        useClassColor = db.healthTextUseClassColor,
        outline       = db.healthTextOutline,
        font          = db.healthFont,
        fontSize      = db.healthFontSize,
    }
    local function newHealthElem(extra)
        local e = {
            id            = nextID(),
            enabled       = true,
            label         = "",
            anchor        = healthCommon.anchor,
            offsetX       = healthCommon.offsetX,
            offsetY       = healthCommon.offsetY,
            color         = copyColor(db.healthTextColor),
            useClassColor = healthCommon.useClassColor,
            outline       = healthCommon.outline,
            font          = healthCommon.font,
            fontSize      = healthCommon.fontSize,
            overrides     = appearanceOverrides(),
        }
        for k, v in pairs(extra) do e[k] = v end
        return e
    end














    local healthGroupLabel = (DF.L and DF.L["Health"]) or "Health"

    if healthFormat == "PERCENT" then
        return newHealthElem({
            contentType = "hp_percent",
            decimals    = 0,
            hidePercent = db.healthTextHidePercent,
        })
    elseif healthFormat == "CURRENT" then
        return newHealthElem({
            contentType  = "hp_current",
            abbreviate   = db.healthTextAbbreviate,
            hideWhenZero = true,
        })
    elseif healthFormat == "DEFICIT" then
        return newHealthElem({
            contentType  = "hp_deficit",
            abbreviate   = db.healthTextAbbreviate,
            hideWhenZero = true,
        })
    elseif healthFormat == "CURRENT_PERCENT" then
        return newHealthElem({
            contentType    = "group",
            label          = healthGroupLabel,
            groupSeparator = " ",
            groupItems     = {
                { contentType = "hp_current", abbreviate = db.healthTextAbbreviate },
                { contentType = "hp_percent", decimals = 0 },
            },
        })
    else

        return newHealthElem({
            contentType    = "group",
            label          = healthGroupLabel,
            groupSeparator = " / ",
            groupItems     = {
                { contentType = "hp_current", abbreviate = db.healthTextAbbreviate, hideWhenZero = false },
                { contentType = "hp_max",     abbreviate = db.healthTextAbbreviate },
            },
        })
    end
end




local function buildElements(db, tdDB)
    tdDB.nextElementID = tdDB.nextElementID or 1
    local function nextID()
        local id = tdDB.nextElementID
        tdDB.nextElementID = id + 1
        return id
    end

    local elements = {}


    elements[#elements + 1] = {
        id            = nextID(),
        contentType   = "name",
        enabled       = true,
        label         = "",
        anchor        = db.nameTextAnchor,
        offsetX       = db.nameTextX,
        offsetY       = db.nameTextY,
        color         = copyColor(db.nameTextColor),
        useClassColor = db.nameTextUseClassColor,
        outline       = db.nameTextOutline,
        font          = db.nameFont,
        fontSize      = db.nameFontSize,
        nameLength    = db.nameTextLength,
        truncateMode  = db.nameTextTruncateMode,
        overrides     = appearanceOverrides(),
    }





    local healthElem = buildHealthElement(db, nextID)
    if healthElem then
        elements[#elements + 1] = healthElem
    end


    if db.statusTextEnabled ~= false then
        elements[#elements + 1] = {
            id            = nextID(),
            contentType   = "status_text",
            enabled       = true,
            label         = "",
            anchor        = db.statusTextAnchor,
            offsetX       = db.statusTextX,
            offsetY       = db.statusTextY,
            color         = copyColor(db.statusTextColor),
            outline       = db.statusTextOutline,
            font          = db.statusTextFont,
            fontSize      = db.statusTextFontSize,
            overrides     = appearanceOverrides(),
        }
    end

    return elements
end










function DF:BuildDefaultTextDesignerConfig(mode)
    local defaults = (mode == "raid") and DF.RaidDefaults or DF.PartyDefaults
    local tdDB = DF.TextDesigner:EnsureDB({})
    if not defaults then

        return tdDB
    end
    tdDB.elements = buildElements(defaults, tdDB)
    tdDB.enabled = true
    tdDB.hideLegacyText = true
    tdDB.migratedFromLegacy = true
    return tdDB
end










function DF:MigrateTextDesignerFromLegacy(force)
    if not DF.db then
        DF:Debug("TD", "Migrate: DF.db not ready, aborting")
        return
    end

    for _, mode in ipairs({ "party", "raid" }) do
        local db = DF:GetDB(mode)
        if not db then
            DF:Debug("TD", "Migrate: no db for mode=%s", mode)
        else





            local tdDB = (DF.GetModeTextDesigner and DF:GetModeTextDesigner(mode))
                or DF.TextDesigner:EnsureDB(db)
            DF.TextDesigner:EnsureDB({ textDesigner = tdDB })

            local already = tdDB.migratedFromLegacy == true
                or (tdDB.elements and #tdDB.elements > 0)

            if not force and already then
                DF:Debug("TD", "Migrate: skipping mode=%s (already migrated or has elements)", mode)
            else
                tdDB.elements = buildElements(db, tdDB)



                tdDB.enabled = true
                tdDB.hideLegacyText = true
                tdDB.migratedFromLegacy = true

                if DF:DebugActive("TD") then
                    DF:Debug("TD", "Migrate: mode=%s built %d element(s) (force=%s)",
                        mode, #tdDB.elements, tostring(force))
                end
            end
        end
    end



    if DF.TextDesigner.Preview and DF.TextDesigner.Preview.RefreshAll then
        DF.TextDesigner.Preview:RefreshAll()
    end
    if DF.UpdateAllFrames then
        DF:UpdateAllFrames()
    end
end




















local function deepEqual(a, b)
    if type(a) ~= type(b) then return false end
    if type(a) ~= "table" then return a == b end
    for k, v in pairs(a) do
        if k ~= "id" and not deepEqual(v, b[k]) then return false end
    end
    for k in pairs(b) do
        if k ~= "id" and a[k] == nil then return false end
    end
    return true
end




local function legacyMigratedHealthElement(db)
    local e = {
        enabled       = true,
        label         = "",
        anchor        = db.healthTextAnchor,
        offsetX       = db.healthTextX,
        offsetY       = db.healthTextY,
        color         = copyColor(db.healthTextColor),
        useClassColor = db.healthTextUseClassColor,
        outline       = db.healthTextOutline,
        font          = db.healthFont,
        fontSize      = db.healthFontSize,
        overrides     = appearanceOverrides(),
    }
    local fmt = db.healthTextFormat or "PERCENT"
    if fmt == "CURRENT" then
        e.contentType, e.abbreviate, e.hideWhenZero = "hp_current", db.healthTextAbbreviate, true
    elseif fmt == "DEFICIT" then
        e.contentType, e.abbreviate, e.hideWhenZero = "hp_deficit", db.healthTextAbbreviate, true
    elseif fmt == "CURRENTMAX" or fmt == "CURRENT_MAX" then
        e.contentType    = "group"
        e.groupSeparator = " / "
        e.groupItems     = {
            { contentType = "hp_current", abbreviate = db.healthTextAbbreviate, hideWhenZero = false },
            { contentType = "hp_max",     abbreviate = db.healthTextAbbreviate },
        }
    elseif fmt == "CURRENT_PERCENT" then
        e.contentType    = "group"
        e.groupSeparator = " "
        e.groupItems     = {
            { contentType = "hp_current", abbreviate = db.healthTextAbbreviate },
            { contentType = "hp_percent", decimals = 0 },
        }
    else
        e.contentType, e.decimals, e.hidePercent = "hp_percent", 0, db.healthTextHidePercent
    end
    return e
end

function DF:CorrectStrayMigratedHealthText()
    if not DF.db then return end
    local total = 0
    local tremove = table.remove
    for _, mode in ipairs({ "party", "raid" }) do
        local db = DF:GetDB(mode)
        local tdDB = db and ((DF.GetModeTextDesigner and DF:GetModeTextDesigner(mode))
            or (DF.TextDesigner and DF.TextDesigner.EnsureDB and DF.TextDesigner:EnsureDB(db)))
        if db and tdDB and not tdDB.healthMigrationCorrected then


            if tdDB.migratedFromLegacy == true and db.healthTextFormat == "NONE"
                and type(tdDB.elements) == "table" then
                local expected = legacyMigratedHealthElement(db)
                for i = #tdDB.elements, 1, -1 do
                    if deepEqual(expected, tdDB.elements[i]) then
                        tremove(tdDB.elements, i)
                        total = total + 1
                    end
                end
            end


            tdDB.healthMigrationCorrected = true
        end
    end
    if total > 0 then
        DF:Debug("TD", "CorrectStrayMigratedHealthText: removed %d stray health element(s)", total)
        if DF.TextDesigner and DF.TextDesigner.Preview and DF.TextDesigner.Preview.RefreshAll then
            DF.TextDesigner.Preview:RefreshAll()
        end
        if DF.UpdateAllFrames then DF:UpdateAllFrames() end
    end




    DF:RestoreMigratedHealthText()
end

















local function isHealthContent(contentType)
    return type(contentType) == "string" and contentType:sub(1, 3) == "hp_"
end

local function hasHealthElement(elements)
    for _, e in ipairs(elements) do
        if isHealthContent(e.contentType) then return true end
        if e.contentType == "group" and type(e.groupItems) == "table" then
            for _, item in ipairs(e.groupItems) do
                if isHealthContent(item.contentType) then return true end
            end
        end
    end
    return false
end

function DF:RestoreMigratedHealthText()
    if not DF.db then return end
    local total = 0
    for _, mode in ipairs({ "party", "raid" }) do
        local db = DF:GetDB(mode)
        local tdDB = db and ((DF.GetModeTextDesigner and DF:GetModeTextDesigner(mode))
            or (DF.TextDesigner and DF.TextDesigner.EnsureDB and DF.TextDesigner:EnsureDB(db)))
        if db and tdDB and not tdDB.healthRestoredV2 then
            if tdDB.migratedFromLegacy == true
                and type(tdDB.elements) == "table"
                and (db.healthTextFormat or "CURRENTMAX") ~= "NONE"
                and not hasHealthElement(tdDB.elements) then
                tdDB.nextElementID = tdDB.nextElementID or 1
                local function nextID()
                    local id = tdDB.nextElementID
                    tdDB.nextElementID = id + 1
                    return id
                end
                local elem = buildHealthElement(db, nextID)
                if elem then
                    tdDB.elements[#tdDB.elements + 1] = elem
                    total = total + 1
                end
            end


            tdDB.healthRestoredV2 = true
        end
    end
    if total > 0 then
        DF:Debug("TD", "RestoreMigratedHealthText: rebuilt %d health element(s) from legacy settings", total)
        if DF.TextDesigner and DF.TextDesigner.Preview and DF.TextDesigner.Preview.RefreshAll then
            DF.TextDesigner.Preview:RefreshAll()
        end
        if DF.UpdateAllFrames then DF:UpdateAllFrames() end
    end
end




