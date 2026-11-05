local addonName, DF = ...
local GUI = DF.GUI
local type = type
local select = select

































local DOT_TL_X, DOT_TL_Y, DOT_TL_HIT = -4, -1, 8

GUI.ModifiedDotTopLeft = { x = DOT_TL_X, y = DOT_TL_Y, hit = DOT_TL_HIT, size = 6 }





function GUI:ShowLayoutOverrideMarker(marker, show)
    if show then
        local c = GUI.GetThemeColorFor and GUI.GetThemeColorFor(true)
        if c and marker.icon then marker.icon:SetVertexColor(c.r, c.g, c.b) end
    end
    marker:SetShown(show and true or false)
end



local function CardOf(control)
    local card = rawget(control, "dfCardSection")
    local g = rawget(control, "settingsGroup")
    while not card and g do
        card = rawget(g, "parentSection")
        g = rawget(g, "settingsGroup")
    end
    return card
end

function GUI:PinModifiedDotTopLeft(container, label)
    local kitUpdateDot = rawget(container, "UpdateModifiedDot")
    if not kitUpdateDot then return container end
    local ownLabel = label
    container.UpdateModifiedDot = function(self)
        local on, kind = kitUpdateDot(self)
        local dot, hit = rawget(self, "modifiedDot"), rawget(self, "modifiedDotHit")
        if on and dot then


            local named = rawget(self, "modifiedDotLabel")
            if not ownLabel and not named then ownLabel = select(2, dot:GetPoint(1)) end
            local target = rawget(self, "dfDotTopLeftOf") or named or ownLabel
            if target then
                dot:ClearAllPoints()
                dot:SetPoint("CENTER", target, "TOPLEFT", DOT_TL_X, DOT_TL_Y)
                if hit then
                    hit:SetSize(DOT_TL_HIT, DOT_TL_HIT)
                    hit:ClearAllPoints()
                    hit:SetPoint("CENTER", target, "TOPLEFT", DOT_TL_X, DOT_TL_Y)
                end
            end
        end

        local card = CardOf(self)
        if card and card.QueueModifiedMark then card:QueueModifiedMark() end
        return on, kind
    end



    local dot = rawget(container, "modifiedDot")
    if dot and dot:IsShown() then container:UpdateModifiedDot() end
    return container
end



function GUI:CreateSlider(parent, label, minVal, maxVal, step, dbTable, dbKey, callback,
                          lightweightUpdate, usePreviewMode, customGet, customSet, accentColor)
    local get = customGet
    local set = customSet
    if not get and dbTable then get = function() return dbTable[dbKey] end end
    if not set and dbTable then set = function(v) dbTable[dbKey] = v end end
    return GUI:PinModifiedDotTopLeft(GUI.CreateSliderNative(self, parent, {
        label       = label,
        min         = minVal,
        max         = maxVal,
        step        = step,
        get         = get,
        set         = set,
        onChanged   = callback,
        lightweight = lightweightUpdate,
        previewMode = usePreviewMode,
        accent      = accentColor,



        dbRef       = (dbTable and type(dbKey) == "string") and { db = dbTable, key = dbKey } or nil,
    }))
end


function GUI:CreateDropdown(parent, label, options, dbTable, dbKey, callback, customGet, customSet, opts)
    opts = opts or {}
    local get = customGet
    local set = customSet
    if not get and dbTable then get = function() return dbTable[dbKey] end end
    if not set and dbTable then set = function(v) dbTable[dbKey] = v end end
    return GUI:PinModifiedDotTopLeft(GUI.CreateDropdownNative(self, parent, {
        label          = label,
        options        = options,
        get            = get,
        set            = set,
        onChanged      = callback,
        dbRef          = (dbTable and type(dbKey) == "string") and { db = dbTable, key = dbKey } or nil,

        accent         = opts.accent,
        inline         = opts.inline,
        optionsFunc    = opts.optionsFunc,
        searchable     = opts.searchable,
        menuAlign      = opts.menuAlign,
        onRuntimeWrite = opts.onRuntimeWrite,
    }))
end


function GUI:CreateAnchorGrid(parent, label, dbTable, keyH, keyV, callback, opts)
    opts = opts or {}
    return GUI.CreateAnchorGridNative(self, parent, {
        label           = label,
        onChanged       = callback,
        dbRef           = { db = dbTable, keyH = keyH, keyV = keyV },
        transposedFn    = opts.transposedFn,
        verticalInertFn = opts.verticalInertFn,
        wrapMirroredFn  = opts.wrapMirroredFn,
    })
end
