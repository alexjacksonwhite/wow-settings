local addonName, DF = ...








DF.TextDesigner = DF.TextDesigner or {}
local Render = {}
DF.TextDesigner.Render = Render

local function getResolver() return DF.TextDesigner.Resolver end
local function getMS() return DF.TextDesigner.MidnightSafe end

local wipe, pcall = wipe, pcall



local enabledScratch = {}




local liveIdScratch = {}





local CONTENT_HINTS = {

    name              = "name",
    class             = "name",
    level             = "name",
    level_difficulty  = "name",
    classification    = "name",
    target_name       = "name",
    race              = "name",
    faction           = "name",
    race_level_faction= "name",
    group_number      = "name",
    custom_static     = "name",

    hp_current        = "health",
    hp_max            = "health",
    hp_percent        = "health",
    hp_deficit        = "health",
    hp_max_reduction  = "health",
    status_text       = "health",
    status_afk        = "health",

    power_current     = "power",
    power_percent     = "power",
    power_deficit     = "power",
    power_type_string = "power",

    absorb_amount     = "absorb",
    heal_absorb_amount= "absorb",
    incoming_heal     = "heal",
    incoming_heal_mine= "heal",

    aggro_flag        = "threat",
    threat_percent    = "threat",
    range_text        = "range",


    pet_mood          = "pet",
    pet_mood_color    = "pet",
    pet_damage        = "pet",
    pet_loyalty_trend = "pet",
    pet_loyalty       = "pet",
    pet_training_points = "pet",
    pet_xp            = "pet",
    pet_xp_percent    = "pet",
    pet_diet          = "pet",

    group             = "all",

    backdrop          = "name",
}









local EMPTY_APPEARANCE = {}
local DEFAULT_TEXT_COLOR = { r = 1, g = 1, b = 1, a = 1 }























local appearanceScratch = {}

local function resolveAppearance(elem, globalDefaults)
    globalDefaults = globalDefaults or EMPTY_APPEARANCE
    local overrides = elem.overrides or EMPTY_APPEARANCE



    local useClassColor
    if overrides.useClassColor then
        useClassColor = elem.useClassColor or false
    else
        useClassColor = globalDefaults.useClassColor or false
    end
    local app = appearanceScratch
    app.font          = (overrides.font          and elem.font)          or globalDefaults.font          or "DF Roboto SemiBold"
    app.fontSize      = (overrides.fontSize      and elem.fontSize)      or globalDefaults.fontSize      or 10
    app.color         = (overrides.color         and elem.color)         or globalDefaults.color         or DEFAULT_TEXT_COLOR
    app.outline       = (overrides.outline       and elem.outline)       or globalDefaults.outline       or "SHADOW;NONE"
    app.useClassColor = useClassColor
    return app
end





local LSM_FALLBACK = "Fonts\\FRIZQT__.TTF"
local function fontPath(name)
    if not name then return LSM_FALLBACK end
    if name:sub(1, 1) == "\\" or name:find("^Fonts\\") then return name end
    local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
    if LSM then
        local path = LSM:Fetch("font", name, true)
        if path then return path end
    end
    return LSM_FALLBACK
end






















local SPOT_FALLBACK = { RING_ABOVE = "TOP", RING_BELOW = "BOTTOM", RING_CENTER = "CENTER",
                        RING_GAP_LEFT = "LEFT", RING_GAP_RIGHT = "RIGHT" }
Render.SPOTS = SPOT_FALLBACK
local SPOT_MIRROR = { RING_GAP_LEFT = "RING_GAP_RIGHT", RING_GAP_RIGHT = "RING_GAP_LEFT" }

local function spotRegion(frame, key)
    if frame.dfMirrorText == true and SPOT_MIRROR[key] then key = SPOT_MIRROR[key] end
    local spots = frame._tdSpots
    if not spots then
        spots = {}
        frame._tdSpots = spots
    end
    local spot = spots[key]
    if not spot then
        spot = CreateFrame("Frame", nil, frame)
        spot:SetSize(1, 1)
        spots[key] = spot
    end
    local fn = rawget(frame, "dfTDAnchorSpot")
    local x, y
    if fn then x, y = fn(frame, key) end
    local rel
    if x then rel = "CENTER" else rel, x, y = SPOT_FALLBACK[key], 0, 0 end

    if spot._tdRel ~= rel or spot._tdX ~= x or spot._tdY ~= y then
        spot:ClearAllPoints()
        spot:SetPoint("CENTER", frame, rel, x, y)
        spot._tdRel, spot._tdX, spot._tdY = rel, x, y
    end
    return spot
end
Render.SpotRegion = spotRegion

local function resolveAnchorTarget(elem, frame, fontStringsById, enabledById)
    local target = elem.anchorTo or "FRAME"
    if target == "FRAME" then return frame end
    if SPOT_FALLBACK[target] then return spotRegion(frame, target) end
    local targetId = tonumber(target)
    if targetId and (not enabledById or enabledById[targetId]) then
        if fontStringsById and fontStringsById[targetId] then return fontStringsById[targetId] end

        local bd = frame._tdBackdrops and frame._tdBackdrops[targetId]
        if bd then return bd end
    end
    return frame
end











local function ensureTdOverlay(frame)
    if frame._tdOverlay then return frame._tdOverlay end
    local overlay = CreateFrame("Frame", nil, frame)
    overlay:SetAllPoints(frame)


    overlay:SetFrameLevel((frame.contentOverlay and frame.contentOverlay:GetFrameLevel())
        or (frame:GetFrameLevel() + 25))
    frame._tdOverlay = overlay
    return overlay
end


local function acquireFontString(frame, elem)
    frame._tdFontStrings = frame._tdFontStrings or {}
    local fs = frame._tdFontStrings[elem.id]
    if fs then return fs end
    local overlay = ensureTdOverlay(frame)
    fs = overlay:CreateFontString(nil, "OVERLAY")
    frame._tdFontStrings[elem.id] = fs
    return fs
end


local function applyAppearance(fs, frame, elem, globalDefaults)
    local app = resolveAppearance(elem, globalDefaults)




    local slug = DF.db and DF.db.fontSlug and true or false
    local gen = DF.fontFamilyGen
    if fs._tdFont ~= app.font or fs._tdFontSize ~= app.fontSize or fs._tdFontOutline ~= app.outline
        or fs._tdFontSlug ~= slug or fs._tdFontGen ~= gen then
        if DF:SafeSetFont(fs, fontPath(app.font), app.fontSize, app.outline) then
            fs._tdFont, fs._tdFontSize, fs._tdFontOutline = app.font, app.fontSize, app.outline
            fs._tdFontSlug, fs._tdFontGen = slug, gen
        else
            fs._tdFont = nil
        end
    end

    if app.useClassColor then



        fs._useClassColor = true

        fs:SetTextColor(app.color.r, app.color.g, app.color.b, app.color.a or 1)
    else
        fs._useClassColor = false
        fs:SetTextColor(app.color.r, app.color.g, app.color.b, app.color.a or 1)
    end
    return app
end












local function mirrorPoint(point)
    if type(point) ~= "string" then return point end
    if point:find("LEFT", 1, true) then return (point:gsub("LEFT", "RIGHT")) end
    if point:find("RIGHT", 1, true) then return (point:gsub("RIGHT", "LEFT")) end
    return point
end



local function placement(frame, elem)
    local point, x, y = elem.anchor or "CENTER", elem.offsetX or 0, elem.offsetY or 0


    local slide = elem.showOnHover and tonumber(elem.hoverSlide)
    if slide and slide ~= 0 and frame then
        x = x + slide * (1 - (frame._tdHoverT or 0))
    end
    if frame and frame.dfMirrorText == true then
        point = mirrorPoint(point)
        if x ~= 0 then x = -x end
    end
    return point, x, y
end
Render.Placement = placement
Render.MirrorPoint = mirrorPoint



local function applyPosition(fs, frame, elem, fontStringsById, enabledById)
    local target = resolveAnchorTarget(elem, frame, fontStringsById, enabledById)
    local point, x, y = placement(frame, elem)



    if fs._tdPosTarget == target and fs._tdPosPoint == point
        and fs._tdPosX == x and fs._tdPosY == y then
        return
    end
    fs:ClearAllPoints()
    fs:SetPoint(point, target, point, x, y)
    fs._tdPosTarget, fs._tdPosPoint, fs._tdPosX, fs._tdPosY = target, point, x, y
end
























local function mirrorCategoryMatches(elem, category)
    if CONTENT_HINTS[elem.contentType] == category then return true end
    if elem.contentType == "group" and type(elem.groupItems) == "table" then
        for _, raw in ipairs(elem.groupItems) do
            local ct = type(raw) == "table" and (raw.contentType or raw.type) or raw
            if CONTENT_HINTS[ct] == category then return true end
        end
    end
    return false
end










local function watchPetTokens(frame, tdDB, isPreview)
    if not DF.IS_FOREVER or isPreview or frame.dfUFUnit ~= "pet" then return end
    local PH = DF.PetHappiness
    if not (PH and PH.WatchTokens) then return end
    local uses = false
    if tdDB.enabled then
        for _, elem in ipairs(tdDB.elements or {}) do
            if elem.enabled and mirrorCategoryMatches(elem, "pet") then
                uses = true
                break
            end
        end
    end
    PH:WatchTokens(frame, uses)
end









































local function registerMirrorRegen(frame)
    local drain = Render._mirrorRegen
    if not drain then
        drain = CreateFrame("Frame")
        drain._frames = setmetatable({}, { __mode = "k" })
        drain:RegisterEvent("PLAYER_REGEN_ENABLED")
        drain:RegisterEvent("ADDON_RESTRICTION_STATE_CHANGED")
        drain:SetScript("OnEvent", function(self)

            local AC = DF.AuraContainer
            if AC and AC.AurasRestricted and AC.AurasRestricted() then return end



            for fr in pairs(self._frames) do
                self._frames[fr] = nil
                local regs = fr._tdMirrors
                if regs then
                    for category, reg in pairs(regs) do
                        if reg.suspended then
                            reg.suspended = nil



                            if DF.UpdateTextDesigner then
                                DF:UpdateTextDesigner(fr, category)
                            end
                        end
                    end
                end
            end
        end)
        Render._mirrorRegen = drain
    end
    drain._frames[frame] = true
end





local function suspendMirrors(frame, reg, why)
    if reg.suspended then return end
    reg.suspended = true
    registerMirrorRegen(frame)
    if not Render._mirrorSuspendWarned then
        Render._mirrorSuspendWarned = true
        DF:DebugWarn("TD", "mirror write denied — AD text colour covers frozen until combat ends")
    end
    if DF:DebugActive("TD") then
        DF:Debug("TD", "mirror write denied (%s) — '%s' covers suspended until combat ends (unit=%s)",
            tostring(why), tostring(reg.category), tostring(frame.unit))
    end
end





local function mirrorWrite(frame, reg, m, fn, ...)
    if reg.suspended then return false end
    if m.IsForbidden and m:IsForbidden() then
        suspendMirrors(frame, reg, "IsForbidden")
        return false
    end
    local ok, err = pcall(fn, ...)
    if not ok then
        suspendMirrors(frame, reg, err)
        return false
    end
    return true
end





local function retireMirror(m)
    if m.IsForbidden and m:IsForbidden() then return end
    pcall(m.Hide, m)
    pcall(m.ClearAllPoints, m)
end









local function mirrorElement(frame, elem, fs, app, safeText)
    for _, reg in pairs(frame._tdMirrors) do
        if reg.suspended then

        elseif mirrorCategoryMatches(elem, reg.category) then
            local m = reg.byId[elem.id]
            if not m then









                local parent = reg.parent
                if parent.IsForbidden and parent:IsForbidden() then
                    suspendMirrors(frame, reg, "parent forbidden")
                else
                    local ok, created = pcall(parent.CreateFontString, parent, nil, "OVERLAY")
                    if not ok then
                        suspendMirrors(frame, reg, created)
                    else
                        local c = reg.color

                        if mirrorWrite(frame, reg, created, created.SetAllPoints, created, fs)
                            and mirrorWrite(frame, reg, created, created.SetTextColor, created,
                                c.r, c.g, c.b, c.a or 1) then
                            reg.byId[elem.id] = created
                            m = created
                        end
                    end
                end
            end
            if m then

                mirrorWrite(frame, reg, m, DF.SafeSetFont, DF, m, fontPath(app.font), app.fontSize, app.outline)




                if mirrorWrite(frame, reg, m, m.SetText, m, safeText) then
                    mirrorWrite(frame, reg, m, m.SetShown, m, fs:IsShown())
                end
            end
        else
            local m = reg.byId[elem.id]
            if m then mirrorWrite(frame, reg, m, m.Hide, m) end
        end
    end
end






local function syncMirrors(frame)
    local regs = frame._tdMirrors
    if not regs then return end
    local fss = frame._tdFontStrings
    for _, reg in pairs(regs) do
        if not reg.suspended then
            for id, m in pairs(reg.byId) do
                local fs = fss and fss[id]
                if fs then
                    mirrorWrite(frame, reg, m, m.SetShown, m, fs:IsShown())
                else
                    mirrorWrite(frame, reg, m, m.Hide, m)
                end
                if reg.suspended then break end
            end
        end
    end
end



















local function ensureUnderlay(frame)
    local u = frame._tdUnderlay
    if u then return u end
    u = CreateFrame("Frame", nil, frame)
    u:SetAllPoints(frame)
    u:SetFrameLevel(frame:GetFrameLevel() + 1)
    frame._tdUnderlay = u
    return u
end

local BACKDROP_SLOTS = 14
local function acquireBackdrop(frame, elem)
    frame._tdBackdrops = frame._tdBackdrops or {}
    local bd = frame._tdBackdrops[elem.id]
    if bd then return bd end
    bd = CreateFrame("Frame", nil, ensureTdOverlay(frame))
    frame._tdBackdropSlot = (frame._tdBackdropSlot or 0) + 1
    bd._tdSlot = -8 + ((frame._tdBackdropSlot - 1) % BACKDROP_SLOTS)
    frame._tdBackdrops[elem.id] = bd
    return bd
end

local function backdropTextures(bd)
    local s = bd._tdSurface
    if s then return s.textures or {} end
    return bd._tdPlain and { bd._tdPlain } or {}
end

local function hideBackdrop(bd)
    if bd._tdSurface and bd._tdSurface.Hide then bd._tdSurface:Hide() end
    if bd._tdPlain then bd._tdPlain:Hide() end
    bd:Hide()
end

local function paintBackdrop(frame, elem, bd, fontStringsById, enabledById)
    local w = tonumber(elem.width) or 60
    local h = tonumber(elem.height) or 18
    bd:SetSize(w > 1 and w or 1, h > 1 and h or 1)
    applyPosition(bd, frame, elem, fontStringsById, enabledById)
    local host = (elem.layer == "BEHIND") and ensureUnderlay(frame) or ensureTdOverlay(frame)

    if bd._tdHost ~= host then
        if bd._tdSurface and bd._tdSurface.Hide then bd._tdSurface:Hide() end
        if bd._tdPlain then bd._tdPlain:Hide() end
        bd._tdSurface, bd._tdPlain, bd._tdHost = nil, nil, host
    end
    local c = elem.color or {}
    local r, g, b, a = c.r or 0, c.g or 0, c.b or 0, c.a or 0.6
    local border = type(elem.borderColor) == "table" and elem.borderColor or false
    local radius = (elem.shape == "PILL") and 8 or 4
    local UI = DF.GUI
    if UI and UI.CreateRoundedSurface then
        bd._tdSurface = UI:CreateRoundedSurface(host, {
            radius = radius, fill = { r, g, b, a }, border = border, borderWidth = 1,
            sublevel = bd._tdSlot, anchorTo = bd,
        })
        if bd._tdSurface and bd._tdSurface.Show then bd._tdSurface:Show() end
    else

        local t = bd._tdPlain
        if not t then
            t = host:CreateTexture(nil, "BACKGROUND", nil, bd._tdSlot)
            bd._tdPlain = t
        end
        t:SetAllPoints(bd)
        t:SetColorTexture(r, g, b, a)
        t:Show()
    end
    bd:Show()
end














Render.HOVER_FADE = 0.15

local function hoverRegion(frame, id)
    return (frame._tdFontStrings and frame._tdFontStrings[id]) or (frame._tdBackdrops and frame._tdBackdrops[id])
end

local function setRegionAlpha(region, a)
    if not region then return end
    if region._tdSlot then
        for _, t in ipairs(backdropTextures(region)) do t:SetAlpha(a) end
    else
        region:SetAlpha(a)
    end
end



local function applyHover(frame, elem, region)
    local els = frame._tdHoverEls
    if elem.showOnHover then
        if not els then
            els = {}
            frame._tdHoverEls = els
        end
        els[elem.id] = elem
        setRegionAlpha(region, frame._tdHoverT or 0)
    else
        if els and els[elem.id] then els[elem.id] = nil end
        if region._tdHoverA ~= 1 then
            setRegionAlpha(region, 1)
        end
    end
    region._tdHoverA = elem.showOnHover and (frame._tdHoverT or 0) or 1
end

local function hoverStep(frame)
    local t = frame._tdHoverT or 0
    local els = frame._tdHoverEls
    if not els then return end
    for id, elem in pairs(els) do
        local region = hoverRegion(frame, id)
        if region then
            setRegionAlpha(region, t)
            region._tdHoverA = t
            if elem.hoverSlide and elem.hoverSlide ~= 0 then
                applyPosition(region, frame, elem, frame._tdFontStrings, nil)
            end
        end
    end
end



function Render:SetHover(frame, on)
    if not frame then return end
    on = (on or frame._tdForceHover) and true or false
    frame._tdHoverOn = on
    local goal = on and 1 or 0
    local els = frame._tdHoverEls
    if not (els and next(els)) or not frame._tdOverlay then
        frame._tdHoverT = goal
        return
    end
    if (frame._tdHoverT or 0) == goal then
        hoverStep(frame)
        return
    end
    local ov = frame._tdOverlay
    ov:SetScript("OnUpdate", function(self, elapsed)
        local t = frame._tdHoverT or 0
        local step = (elapsed or 0) / Render.HOVER_FADE
        if frame._tdHoverOn then t = t + step else t = t - step end
        if t >= 1 then t = 1 elseif t <= 0 then t = 0 end
        frame._tdHoverT = t
        hoverStep(frame)
        if t == (frame._tdHoverOn and 1 or 0) then self:SetScript("OnUpdate", nil) end
    end)
end





function DF:OnFrameHoverChanged(frame, on)
    if not frame then return end
    Render:SetHover(frame, on)
    local hook = rawget(frame, "dfHoverHook")
    if hook then hook(frame, on and true or false) end
end







local function updateOne(frame, elem, source, globalDefaults, enabledById)













    if not elem.enabled then
        local existing = frame._tdFontStrings and frame._tdFontStrings[elem.id]
        if existing then existing:Hide() end
        local bd = frame._tdBackdrops and frame._tdBackdrops[elem.id]
        if bd then hideBackdrop(bd) end
        if frame._tdHoverEls then frame._tdHoverEls[elem.id] = nil end
        return
    end
    if elem.contentType == "backdrop" then
        local bd = acquireBackdrop(frame, elem)
        paintBackdrop(frame, elem, bd, frame._tdFontStrings, enabledById)
        applyHover(frame, elem, bd)
        return
    end
    local fs = acquireFontString(frame, elem)
    local app = applyAppearance(fs, frame, elem, globalDefaults)
    applyPosition(fs, frame, elem, frame._tdFontStrings, enabledById)

    if fs._useClassColor then
        local token = source:GetClassToken()
        local color = token and RAID_CLASS_COLORS and RAID_CLASS_COLORS[token]
        if color then



            fs:SetTextColor(color.r, color.g, color.b, (app.color and app.color.a) or 1)
        end
    end




    local cat = CONTENT_HINTS[elem.contentType]
    fs._tdCategory = cat
    local ov = cat and frame._tdAuraColor and frame._tdAuraColor[cat]
    if ov then
        fs:SetTextColor(ov.r, ov.g, ov.b, ov.a or 1)
    elseif elem.contentType == "name" and frame.dfHappinessName then




        local hn = frame.dfHappinessName
        fs:SetTextColor(hn.r, hn.g, hn.b, (app.color and app.color.a) or 1)
    end
    local text = getResolver():Resolve(elem, source)
    local safeText = getMS().SafeText(text)
    fs:SetText(safeText)
    fs:Show()
    applyHover(frame, elem, fs)

    if frame._tdMirrors then
        mirrorElement(frame, elem, fs, app, safeText)
    end
end












function Render:UpdateFrame(frame, tdDB, source, hint, isPreview)
    if not frame or not tdDB then
        if DF:DebugActive("TD") then
            DF:Debug("TD", "Render:UpdateFrame: nil frame or tdDB (isPreview=%s)", tostring(isPreview))
        end
        return
    end




    if DF:DebugActive("TD") then
        DF:Debug("TD", "Render:UpdateFrame: unit=%s hint=%s isPreview=%s enabled=%s elements=%d",
            tostring(frame.unit), tostring(hint), tostring(isPreview),
            tostring(tdDB.enabled), #(tdDB.elements or {}))
    end
    hint = hint or "all"
    if hint == "all" or not tdDB.enabled then watchPetTokens(frame, tdDB, isPreview) end
    if not isPreview and not tdDB.enabled then
        DF:Debug("TD", "Render:UpdateFrame: master toggle OFF, hiding all fontstrings")

        if frame._tdFontStrings then
            for _, fs in pairs(frame._tdFontStrings) do fs:Hide() end
        end
        for _, bd in pairs(frame._tdBackdrops or {}) do hideBackdrop(bd) end
        syncMirrors(frame)
        return
    end
    local globalDefaults = tdDB.globalDefaults




    wipe(enabledScratch)
    for _, elem in ipairs(tdDB.elements or {}) do
        if elem.enabled then
            enabledScratch[elem.id] = true
            if elem.contentType == "backdrop" then
                acquireBackdrop(frame, elem)
            else
                acquireFontString(frame, elem)
            end
        end
    end




    local hintIsSet = type(hint) == "table"
    for _, elem in ipairs(tdDB.elements or {}) do
        local elemHint = CONTENT_HINTS[elem.contentType]
        if hint == "all" or elemHint == "all" or elemHint == hint
            or (hintIsSet and hint[elemHint]) then
            updateOne(frame, elem, source, globalDefaults, enabledScratch)
        end
    end




    if frame._tdFontStrings then
        wipe(liveIdScratch)
        for _, elem in ipairs(tdDB.elements or {}) do
            liveIdScratch[elem.id] = true
        end
        for id, fs in pairs(frame._tdFontStrings) do
            if not liveIdScratch[id] then
                fs:Hide()
            end
        end
        for id, bd in pairs(frame._tdBackdrops or {}) do
            if not liveIdScratch[id] then hideBackdrop(bd) end
        end
        if frame._tdHoverEls then
            for id in pairs(frame._tdHoverEls) do
                if not liveIdScratch[id] then frame._tdHoverEls[id] = nil end
            end
        end
    end










    if (not isPreview or frame.dfIsTestFrame) and frame.unit and frame._tdOverlay then
        local fdb = DF:GetFrameDB(frame)
        local ov = frame._tdOverlay
        if fdb and fdb.oorEnabled then
            local inRange = frame.dfInRange
            if not (issecretvalue and issecretvalue(inRange)) and inRange == nil then
                inRange = true
            end
            local oorAlpha = fdb.oorTextAlpha or 0.55
            if ov.SetAlphaFromBoolean then
                ov:SetAlphaFromBoolean(inRange, 1, oorAlpha)
            else
                ov:SetAlpha(inRange and 1 or oorAlpha)
            end
        else
            ov:SetAlpha(1)
        end
    end



    syncMirrors(frame)
end










function Render:EnableMirrors(frame, category, parent, color)
    if not (frame and category and parent and color) then return end
    frame._tdMirrors = frame._tdMirrors or {}
    local reg = frame._tdMirrors[category]
    if reg and reg.parent ~= parent then


        for _, m in pairs(reg.byId) do retireMirror(m) end
        reg = nil
    end
    if not reg then
        reg = { category = category, parent = parent, color = color, byId = {} }
        frame._tdMirrors[category] = reg
    else
        reg.color = color
        for _, m in pairs(reg.byId) do
            mirrorWrite(frame, reg, m, m.SetTextColor, m, color.r, color.g, color.b, color.a or 1)
            if reg.suspended then break end
        end
    end
    syncMirrors(frame)






    if next(reg.byId) == nil and DF.UpdateTextDesigner then
        DF:UpdateTextDesigner(frame, category)
    end
end

function Render:DisableMirrors(frame, category)
    local regs = frame and frame._tdMirrors
    local reg = regs and regs[category]
    if not reg then return end
    for _, m in pairs(reg.byId) do retireMirror(m) end
    regs[category] = nil
end


function Render:Teardown(frame)
    if frame._tdFontStrings then
        for _, fs in pairs(frame._tdFontStrings) do
            fs:Hide()
            fs:ClearAllPoints()


        end
        wipe(frame._tdFontStrings)
    end
    if frame._tdMirrors then
        for _, reg in pairs(frame._tdMirrors) do
            for _, m in pairs(reg.byId) do retireMirror(m) end
        end
        frame._tdMirrors = nil
    end
    if frame._tdBackdrops then
        for _, bd in pairs(frame._tdBackdrops) do
            hideBackdrop(bd)
            bd:ClearAllPoints()
        end
        frame._tdBackdrops = nil
    end
    frame._tdHoverEls = nil
    if frame._tdOverlay then
        frame._tdOverlay:SetScript("OnUpdate", nil)
        frame._tdOverlay:Hide()
        frame._tdOverlay:ClearAllPoints()
        frame._tdOverlay = nil
    end
end







function DF:RenderTextDesignerNow(frame, hint)
    if not frame then
        DF:Debug("TD", "UpdateTextDesigner: no frame")
        return
    end
    if not frame.unit then
        DF:Debug("TD", "UpdateTextDesigner: frame has no .unit")
        return
    end




    if frame.isPetFrame then
        if DF:DebugActive("TD") then
            DF:Debug("TD", "UpdateTextDesigner: skipping pet frame %s", tostring(frame.unit))
        end
        return
    end




    if DF:MemTestDisabled("enableTextDesigner") then
        if not frame.dfTDMemTestCleared then
            frame.dfTDMemTestCleared = true
            if DF.TextDesigner and DF.TextDesigner.Render then
                DF.TextDesigner.Render:Teardown(frame)
            end
        end
        return
    end
    frame.dfTDMemTestCleared = nil
    local db = DF:GetFrameDB(frame)
    if not db then
        if DF:DebugActive("TD") then
            DF:Debug("TD", "UpdateTextDesigner: no db for frame.unit=%s", tostring(frame.unit))
        end
        return
    end
    local tdDB = DF:ResolveTextDesigner(frame)
    if not tdDB then
        if DF:DebugActive("TD") then
            DF:Debug("TD", "UpdateTextDesigner: no resolved textDesigner preset for unit=%s", tostring(frame.unit))
        end
        return
    end



    if DF:DebugActive("TD") then
        DF:Debug("TD", "UpdateTextDesigner: unit=%s hint=%s enabled=%s elements=%d",
            tostring(frame.unit), tostring(hint),
            tostring(tdDB.enabled),
            tdDB.elements and #tdDB.elements or -1)
    end






    if frame.dfIsTestFrame then
        if db.testShowTextDesigner == false or not tdDB.enabled then
            if frame._tdFontStrings then
                for _, fs in pairs(frame._tdFontStrings) do fs:Hide() end
            end
            syncMirrors(frame)
            return
        end
        local source = DF.TextDesigner.DataSource.Test(frame)
        Render:UpdateFrame(frame, tdDB, source, hint, true)
        return
    end

    local source = DF.TextDesigner.DataSource.Live(frame)
    Render:UpdateFrame(frame, tdDB, source, hint)
end













local tdBufA, tdBufB = {}, {}
local tdPending = tdBufA
local tdSetPool = {}
local tdDriver

local function tdFlush()




    local batch = tdPending
    tdPending = (batch == tdBufA) and tdBufB or tdBufA
    for frame, hint in pairs(batch) do
        DF:RenderTextDesignerNow(frame, hint)
        if type(hint) == "table" then
            wipe(hint)
            tdSetPool[#tdSetPool + 1] = hint
        end
    end
    wipe(batch)
end

local function ensureTDDriver()
    if not tdDriver then
        tdDriver = CreateFrame("Frame")
        tdDriver:Hide()


        tdDriver:SetScript("OnUpdate", function(self)
            self:Hide()
            tdFlush()
        end)
    end
    tdDriver:Show()
end



function DF:UpdateTextDesigner(frame, hint)
    if not frame then




        DF:Debug("TD", "UpdateTextDesigner (coalescing entry): no frame")
        return
    end
    hint = hint or "all"
    local cur = tdPending[frame]
    if cur == "all" then return end
    if hint == "all" then
        if type(cur) == "table" then
            wipe(cur)
            tdSetPool[#tdSetPool + 1] = cur
        end
        tdPending[frame] = "all"
    else
        if cur == nil then
            local n = #tdSetPool
            if n > 0 then
                cur, tdSetPool[n] = tdSetPool[n], nil
            else
                cur = {}
            end
            tdPending[frame] = cur
        end
        cur[hint] = true
    end
    ensureTDDriver()
end






















function DF:DebugTDMirror()
    local target
    local function findPlayer(frame)
        if not target and frame and frame.unit == "player" then target = frame end
    end
    if DF.IteratePartyFrames then DF:IteratePartyFrames(findPlayer) end
    if not target and DF.IterateRaidFrames then DF:IterateRaidFrames(findPlayer) end
    if not target then
        DF:Say("no player unit frame found")
        return
    end
    if target._tdMirrorProbeOn then
        target._tdMirrorProbeOn = nil
        Render:DisableMirrors(target, "name")
        Render:DisableMirrors(target, "health")
        if target._tdMirrorProbeHolder then target._tdMirrorProbeHolder:Hide() end
        DF:Say("probe OFF")
        return
    end
    local holder = target._tdMirrorProbeHolder
    if not holder then
        holder = CreateFrame("Frame", nil, target._tdOverlay or target)
        holder:SetAllPoints(target)
        holder:SetFrameLevel(((target._tdOverlay and target._tdOverlay:GetFrameLevel())
            or (target:GetFrameLevel() + 25)) + 5)
        target._tdMirrorProbeHolder = holder
    end
    holder:Show()
    target._tdMirrorProbeOn = true
    Render:EnableMirrors(target, "name",   holder, { r = 1, g = 0, b = 1, a = 1 })
    Render:EnableMirrors(target, "health", holder, { r = 0, g = 1, b = 1, a = 1 })
    if DF.UpdateTextDesigner then DF:UpdateTextDesigner(target, "all") end
    local o = DF:Out("Text Designer", "mirror probe on")
    o:Line("Name should read MAGENTA, health CYAN, glyph-perfect over the real text,", "NEUTRAL")
    o:Line("and health should still tick in combat.", "NEUTRAL")
    o:Line("Needs Text Designer enabled with name and health elements.", "NEUTRAL")


    o:Line("Run /df debug tdmirror again to turn this off.", "NEUTRAL")
end
