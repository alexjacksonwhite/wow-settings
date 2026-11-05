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

    group             = "all",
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









local function resolveAnchorTarget(elem, frame, fontStringsById, enabledById)
    local target = elem.anchorTo or "FRAME"
    if target == "FRAME" then return frame end
    local targetId = tonumber(target)
    if targetId and fontStringsById and fontStringsById[targetId]
        and (not enabledById or enabledById[targetId]) then
        return fontStringsById[targetId]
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



local function applyPosition(fs, frame, elem, fontStringsById, enabledById)
    local target = resolveAnchorTarget(elem, frame, fontStringsById, enabledById)
    local point, x, y = elem.anchor or "CENTER", elem.offsetX or 0, elem.offsetY or 0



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
    DF:Debug("TD", "mirror write denied (%s) — '%s' covers suspended until combat ends (unit=%s)",
        tostring(why), tostring(reg.category), tostring(frame.unit))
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







local function updateOne(frame, elem, source, globalDefaults, enabledById)













    if not elem.enabled then
        local existing = frame._tdFontStrings and frame._tdFontStrings[elem.id]
        if existing then existing:Hide() end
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
    end
    local text = getResolver():Resolve(elem, source)
    local safeText = getMS().SafeText(text)
    fs:SetText(safeText)
    fs:Show()

    if frame._tdMirrors then
        mirrorElement(frame, elem, fs, app, safeText)
    end
end












function Render:UpdateFrame(frame, tdDB, source, hint, isPreview)
    if not frame or not tdDB then
        DF:Debug("TD", "Render:UpdateFrame: nil frame or tdDB (isPreview=%s)", tostring(isPreview))
        return
    end




    if DF:DebugActive("TD") then
        DF:Debug("TD", "Render:UpdateFrame: unit=%s hint=%s isPreview=%s enabled=%s elements=%d",
            tostring(frame.unit), tostring(hint), tostring(isPreview),
            tostring(tdDB.enabled), #(tdDB.elements or {}))
    end
    if not isPreview and not tdDB.enabled then
        DF:Debug("TD", "Render:UpdateFrame: master toggle OFF, hiding all fontstrings")

        if frame._tdFontStrings then
            for _, fs in pairs(frame._tdFontStrings) do fs:Hide() end
        end
        syncMirrors(frame)
        return
    end
    hint = hint or "all"
    local globalDefaults = tdDB.globalDefaults




    wipe(enabledScratch)
    for _, elem in ipairs(tdDB.elements or {}) do
        if elem.enabled then
            enabledScratch[elem.id] = true
            acquireFontString(frame, elem)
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
    if frame._tdOverlay then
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
        DF:Debug("TD", "UpdateTextDesigner: skipping pet frame %s", tostring(frame.unit))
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
        DF:Debug("TD", "UpdateTextDesigner: no db for frame.unit=%s", tostring(frame.unit))
        return
    end
    local tdDB = DF:ResolveTextDesigner(frame)
    if not tdDB then
        DF:Debug("TD", "UpdateTextDesigner: no resolved textDesigner preset for unit=%s", tostring(frame.unit))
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
