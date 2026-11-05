local DF = DandersFrames
local GUI = DF.GUI
local L = DF.L


















local BAR = {
    absorbBar        = { texture = "absorbBarTexture", color = "absorbBarColor", blend = "absorbBarBlendMode" },
    healAbsorbBar    = { texture = "healAbsorbBarTexture", color = "healAbsorbBarColor", blend = "healAbsorbBarBlendMode" },
    healPrediction   = { texture = "healPredictionTexture", color = "healPredictionMyColor", blend = "healPredictionBlendMode" },
    reducedMaxHealth = { texture = "reducedMaxHealthTexture", color = "reducedMaxHealthColor", blend = "reducedMaxHealthBlendMode" },
    health           = { texture = "healthTexture", color = "healthColor" },
    resourceBar      = { texture = "resourceBarTexture" },
}

local function TileOptions()
    return {
        AUTO  = L["Auto (texture's own)"],
        OFF   = L["Off (Stretch)"],
        BOTH  = L["Both Directions"],
        HORIZ = L["Horizontal"],
        VERT  = L["Vertical"],
    }
end

local function BlendOptions()
    return {
        BLEND = L["Normal (BLEND)"],
        ADD   = L["Additive (ADD)"],
        MOD   = L["Multiply (MOD)"],
    }
end

local function TileTooltip()
    return L["How the texture repeats. Auto uses the texture's own setting (DandersFrames' patterned textures repeat, everything else stretches); Off stretches it to fit; the others repeat it in those directions."]
end

local function MirrorTooltip()
    return L["Leans the texture's stripes the other way."]
end

local function TileSizeTooltip()
    return L["How big one repeat of the texture is drawn. Auto uses the texture's own preset size; Fit to Bar makes one repeat as thick as the bar; Custom sets it in pixels."]
end










local FIT = DF.TILE_SIZE_FIT or -1
local CUSTOM = 32

local function TileSizeOptions()
    return setmetatable({
        _order = { 0, FIT, CUSTOM },
        [0] = L["Auto (texture's own)"],
        [FIT] = L["Fit to Bar"],
        [CUSTOM] = L["Custom"],
    }, { __index = function(_, k) if type(k) == "number" and k > 0 then return L["Custom"] end end })
end



local function AddTileSize(add, parent, db, key, pathOf, hidden, refresh)
    local function current() return tonumber(db[key]) or 0 end
    local function startSize()
        local path = pathOf and pathOf(db)
        return (path and DF.GetBarTextureTileSize and DF:GetBarTextureTileSize(path)) or CUSTOM
    end
    local choice = add(GUI:CreateDropdown(parent, L["Tile Size"], TileSizeOptions(), db, key,
        function() refresh(true) end,
        current,
        function(id)
            if id == CUSTOM then
                if current() <= 0 then db[key] = startSize() end
            else
                db[key] = id
            end
        end), 55)
    choice.tooltip = TileSizeTooltip()
    choice.hideOn = hidden
    local size = add(GUI:CreateSlider(parent, L["Size"], 4, 128, 1, db, key, function() refresh(false) end), 55)
    size.hideOn = function(d) return hidden(d) or (tonumber(d[key]) or 0) <= 0 end
    return choice, size
end







local function LookOptions()
    local opts = {
        DIAGONAL       = L["Diagonal Pattern"],
        DOTS           = L["Dots Pattern"],
        GRID           = L["Grid Pattern"],
        GLOSS          = L["Gloss"],
        BEVEL          = L["Bevel"],
        TUBE           = L["Tube"],
        SHADOW         = L["Shadow"],
        DIAGONAL_GLOSS = L["Diagonal Pattern + Gloss"],
    }
    local ids = {}
    for id in pairs(opts) do ids[#ids + 1] = id end
    table.sort(ids, function(x, y) return opts[x] < opts[y] end)
    opts[ids[1]] = { text = opts[ids[1]], separatorAbove = true }
    table.insert(ids, 1, "CUSTOM")
    opts.CUSTOM = L["Custom"]
    opts._order = ids
    return opts
end




local function ApplyLook(db, prefix, id, write)
    if id ~= "CUSTOM" and not DF.TEXTURE_LAYER_LOOKS[id] then return end
    write = write or function(key, value) db[key] = value end
    write(prefix .. "TextureLook", id)
    if id == "CUSTOM" then return end
    for _, key in ipairs(DF.TEXTURE_LOOK_KEYS[prefix]) do
        local v = DF:TextureLookValue(id, key)
        if type(v) == "table" then v = { r = v.r, g = v.g, b = v.b, a = v.a } end
        if v ~= nil then write(key, v) end
    end
end










local function ShortList(n)
    local list = {}
    for path, name in pairs(DF:GetTextureList()) do
        local mode = DF.TILED_BAR_TEXTURES and DF.TILED_BAR_TEXTURES[path]
        local keep
        if n == 2 then
            keep = mode == "BOTH"
        else
            keep = mode == "HORIZ" or path == "Interface\\Buttons\\WHITE8x8"
                or (type(path) == "string" and path:find("DF_Gradient_", 1, true) ~= nil)
        end
        if keep then list[path] = name end
    end
    return list
end

local function NewList()
    return setmetatable({}, { __index = function(_, path)
        return DF.GetTextureNameFromPath and DF:GetTextureNameFromPath(path) or nil
    end })
end

local function FillList(list, n, showAll)
    for k in pairs(list) do rawset(list, k, nil) end
    local source = showAll and DF:GetTextureList() or ShortList(n)
    for path, name in pairs(source) do rawset(list, path, name) end
end






local function PreviewColor(db, prefix)
    local spec = BAR[prefix]
    if prefix == "health" and db.healthColorMode == "CLASS" then
        local _, class = UnitClass("player")
        local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
        if c then return { r = c.r, g = c.g, b = c.b, a = 1 } end
    end
    if prefix == "resourceBar" then
        local c = PowerBarColor and PowerBarColor["MANA"]
        if c then return { r = c.r, g = c.g, b = c.b, a = 1 } end
        return { r = 0, g = 0.44, b = 0.87, a = 1 }
    end
    local c = spec and spec.color and db[spec.color]
    if type(c) == "table" then return c end
    return { r = 0.3, g = 0.7, b = 0.3, a = 1 }
end

local LABEL_H, BOTTOM_PAD = 16, 14

local function CreatePreview(parent, db, prefix, baseSize, relayout)
    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(260, 54)
    local label = container:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    label:SetPoint("TOPLEFT", 0, 0)
    label:SetText(L["Preview"])
    local text = GUI.Colors and GUI.Colors.textDim
    if text then label:SetTextColor(text.r, text.g, text.b) end
    local bg = container:CreateTexture(nil, "BACKGROUND")
    bg:SetColorTexture(0.08, 0.08, 0.08, 1)
    local bar = CreateFrame("StatusBar", nil, container)
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(0.6)





    local function FitBar()
        local thick, long = DF:GetBarTextureLayerSpan(db, prefix)
        if not thick then

            thick = prefix == "resourceBar" and (db.resourceBarHeight or 4) or db.frameHeight or 64
            long = db.frameWidth or 125
        end
        local want = GUI.PreviewUnscale and GUI.PreviewUnscale() or 1
        local room = container:GetWidth()
        if not room or room < 2 then room = 260 end
        local scale = math.max(0.2, math.min(want, (room - 2) / long))
        bar:SetScale(scale)
        bar:SetSize(long, thick)
        bar:ClearAllPoints()
        bar:SetPoint("TOPLEFT", container, "TOPLEFT", 1 / scale, -(LABEL_H + 1) / scale)
        bg:ClearAllPoints()
        bg:SetPoint("TOPLEFT", 0, -LABEL_H)
        bg:SetSize(long * scale + 2, thick * scale + 2)

        local height = math.floor(LABEL_H + thick * scale + 2 + BOTTOM_PAD + 0.5)
        if container.layoutHeight ~= height then
            local had = container.layoutHeight
            container.layoutHeight = height
            container:SetHeight(height)
            if had and relayout then relayout() end
        end
    end
    container:SetScript("OnSizeChanged", function() FitBar() end)
    if GUI.OnWindowScaleChanged then GUI.OnWindowScaleChanged(container, function() container:Refresh() end) end

    function container:Refresh()
        FitBar()
        local spec = BAR[prefix] or {}
        local path = (spec.texture and db[spec.texture]) or DF.STOCK_BAR_TEXTURE
        DF:SafeSetStatusBarTexture(bar, path)
        local c = PreviewColor(db, prefix)
        bar:SetStatusBarColor(c.r, c.g, c.b, c.a or 1)
        local blend = spec.blend and db[spec.blend] or "BLEND"
        local fill = bar:GetStatusBarTexture()
        if fill then fill:SetBlendMode(blend) end
        DF:ApplyBarTextureLayers(bar, prefix, db, {
            span = bar, isVertical = false, preview = true,
            baseColor = baseSize and c or nil, baseBlend = blend,
        })
    end
    container.refreshContent = function(self) self:Refresh() end
    container:Refresh()
    return container
end




function GUI:AddTextureLayerControls(addToCard, parent, db, prefix, opts)
    opts = opts or {}
    local switch = prefix .. "TextureLayersEnabled"
    local function closed(d) return not d[switch] end






    local controls = {}
    local function add(widget, height)
        local w = addToCard(widget, height)
        controls[#controls + 1] = w
        return w
    end
    local function refreshValues()
        for _, w in ipairs(controls) do
            if w.refreshValue then w.refreshValue(w) end
            if rawget(w, "UpdateModifiedDot") then w:UpdateModifiedDot() end
        end
    end

    local preview, look
    local function refresh()
        DF:UpdateAllFrames()
        if preview then preview:Refresh() end
    end
    local function refreshAndStates()
        if opts.refreshStates then opts.refreshStates() end
        refresh()
    end


    add(GUI:CreateSeparator(parent), 14)

    local master = add(GUI:CreateCheckbox(parent, L["Texture Layers"], db, switch, refreshAndStates), 25)
    master.tooltip = L["Advanced: stack up to two more textures on this bar. Unticking restores the plain bar and keeps these settings."]

    preview = CreatePreview(parent, db, prefix, opts.baseSize, opts.refreshStates)
    preview = add(preview, preview.layoutHeight)
    preview.hideOn = closed





    local function bracketed(key, value)
        if GUI:Call("interceptWrite", db, key, value) then return end
        db[key] = value
        GUI:Call("onSettingWritten", db, key, value, L["Presets"], refresh)
    end
    look = add(GUI:CreateDropdown(parent, L["Presets"], LookOptions(), nil, nil,
        function() refreshAndStates() refreshValues() end,
        function() return db[prefix .. "TextureLook"] or "CUSTOM" end,
        function(id)
            local SU = DF.SettingsUndo
            if SU then SU:BeginGesture() end
            ApplyLook(db, prefix, id, bracketed)
            if SU then SU:EndGesture() end
        end), 55)
    look.tooltip = L["Fills in the layers below with a ready-made look, which you can then adjust. It does not change the bar's own texture or colour."]
    look.hideOn = closed

    for _, n in ipairs(DF.TEXTURE_LAYER_EXTRA) do
        local p = prefix .. "Layer" .. n
        local function off(d) return closed(d) or not d[p .. "Enabled"] end

        local heading = add(GUI:CreateHeader(parent, (n == 2) and L["Layer 2: Pattern"] or L["Layer 3: Shading"]), 25)
        heading.hideOn = closed

        local layerTick = add(GUI:CreateCheckbox(parent, L["Enable"], db, p .. "Enabled", refreshAndStates), 25)
        layerTick.hideOn = closed


        local showAll = false
        local list = NewList()
        FillList(list, n, showAll)
        local tex = add(GUI:CreateTextureDropdown(parent, L["Texture"], db, p .. "Texture", refreshAndStates, list), 55)
        tex.hideOn = off

        local all = add(GUI:CreateCheckbox(parent, L["Show All Textures"], nil, nil, function()
            FillList(list, n, showAll)
            if tex.refreshValue then tex.refreshValue() end
        end, function() return showAll end, function(v) showAll = v and true or false end), 25)
        all.hideOn = off
        all.tooltip = L["The list starts with only the textures made for this layer. Tick to choose from every bar texture you have, including other addons'."]

        local color = add(GUI:CreateColorPicker(parent, L["Color"], db, p .. "Color", true, refresh), 35)
        color.hideOn = off

        local blend = add(GUI:CreateDropdown(parent, L["Blend Mode"], BlendOptions(), db, p .. "BlendMode", refresh), 55)
        blend.hideOn = off

        local tile = add(GUI:CreateDropdown(parent, L["Tile"], TileOptions(), db, p .. "TileMode", refreshAndStates), 55)
        tile.tooltip = TileTooltip()
        tile.hideOn = off

        local mirror = add(GUI:CreateCheckbox(parent, L["Mirror"], db, p .. "TileMirror", refresh), 25)
        mirror.tooltip = MirrorTooltip()
        mirror.hideOn = function(d) return off(d) or not DF:CanMirrorTexture(d[p .. "Texture"]) end

        AddTileSize(add, parent, db, p .. "TileSize", function(d) return d[p .. "Texture"] end,
            function(d) return off(d) or d[p .. "TileMode"] == "OFF" end,
            function(states) if states then refreshAndStates() else refresh() end end)
    end
end









function GUI:AddBarTileControls(addToCard, parent, db, prefix, opts)
    opts = opts or {}
    local texKey = BAR[prefix] and BAR[prefix].texture
    local function refresh(states)
        if states and opts.refreshStates then opts.refreshStates() end
        DF:UpdateAllFrames()
    end
    local tile = addToCard(GUI:CreateDropdown(parent, L["Tile"], TileOptions(), db, prefix .. "TileMode",
        function() refresh(true) end), 55)
    tile.tooltip = TileTooltip()
    tile.disableOn = opts.disableOn


    local mirror = addToCard(GUI:CreateCheckbox(parent, L["Mirror"], db, prefix .. "TileMirror",
        function() refresh(false) end), 25)
    mirror.tooltip = MirrorTooltip()
    mirror.hideOn = function(d) return not (texKey and DF:CanMirrorTexture(d[texKey])) end
    mirror.disableOn = opts.disableOn
    if opts.baseSize then
        local choice, size = AddTileSize(addToCard, parent, db, prefix .. "TileSize",
            function(d) return texKey and d[texKey] end,
            function(d) return d[prefix .. "TileMode"] == "OFF" end, refresh)
        choice.disableOn, size.disableOn = opts.disableOn, opts.disableOn
    end
end
