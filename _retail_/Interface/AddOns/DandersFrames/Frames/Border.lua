local addonName, DF = ...
























local CreateFrame = CreateFrame
local ipairs = ipairs


local issecretvalue = issecretvalue or function() return false end


local floor = math.floor
local min = math.min

DF.Border = DF.Border or {}
local Border = DF.Border
























function Border:New(parent, opts)
    opts = opts or {}
    local border = CreateFrame("Frame", nil, parent)
    border._solidOnly = opts.solidOnly and true or false
    border._secretRect = opts.secretRect and true or false



    border.anchorTo = opts.anchorTo or parent
    border:SetAllPoints(border.anchorTo)



















    border:SetFrameLevel(parent:GetFrameLevel() + (opts.frameLevelOffset or 2))

    local layer = opts.layer or "BORDER"
    border._layer = layer








    local function edge()
        local t = border:CreateTexture(nil, layer)
        if t.SetTexelSnappingBias then t:SetTexelSnappingBias(0) end
        if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(false) end
        return t
    end
    border.top = edge()
    border.top:SetPoint("TOPLEFT", 0, 0)
    border.top:SetPoint("TOPRIGHT", 0, 0)
    border.bottom = edge()
    border.bottom:SetPoint("BOTTOMLEFT", 0, 0)
    border.bottom:SetPoint("BOTTOMRIGHT", 0, 0)
    border.left = edge()
    border.left:SetPoint("TOPLEFT", 0, 0)
    border.left:SetPoint("BOTTOMLEFT", 0, 0)
    border.right = edge()
    border.right:SetPoint("TOPRIGHT", 0, 0)
    border.right:SetPoint("BOTTOMRIGHT", 0, 0)



    border.SetColor = function(self, r, g, b, a)
        a = a or 1
        if self.activeTexture then
            if self._secretRect and self.texPieces then


                for _, t in pairs(self.texPieces) do t:SetVertexColor(r, g, b, a) end
            elseif self.bd then
                self.bd:SetBackdropBorderColor(r, g, b, a)
            end
        else
            local bm = self._blendMode or "BLEND"
            local edges = { self.top, self.bottom, self.left, self.right }










            if (not self._solidOnly or self._gradientPainted) and CreateColor then







                local clear = (issecretvalue(r) or issecretvalue(g) or issecretvalue(b) or issecretvalue(a))
                    and CreateColor(1, 1, 1, 1) or CreateColor(r, g, b, a)
                for _, e in ipairs(edges) do
                    if e.SetGradient then e:SetGradient("HORIZONTAL", clear, clear) end
                end
                self._gradientPainted = nil
            end
            for _, e in ipairs(edges) do
                e:SetColorTexture(r, g, b, a)
                e:SetBlendMode(bm)
            end
        end
    end

    border.SetBorderColor = border.SetColor

    return border
end







local ANIM_GOLD  = { r = 0.95, g = 0.95, b = 0.32, a = 1 }
local ANIM_WHITE = { r = 1, g = 1, b = 1, a = 1 }




















local ANIM_BLEND_DEFAULT = {
    DF_ORBIT = "ADD",
    DF_PROC  = "ADD",

}
local ANIM_BLEND_VALID = { BLEND = true, ADD = true, MOD = true, DISABLE = true }




local function animBlendMode(anim)
    local want = anim and anim.blendMode
    if want and ANIM_BLEND_VALID[want] then return want end
    return (anim and ANIM_BLEND_DEFAULT[anim.type]) or "BLEND"
end



local function readColor(color)
    if not color then return 0, 0, 0, 1 end
    return color[1] or color.r or 0,
           color[2] or color.g or 0,
           color[3] or color.b or 0,
           color[4] or color.a or 1
end


















local borderKeyMemo = {}









local bsMemo, bsPrefix
local function k(suffix)
    local key = bsMemo[suffix]
    if not key then key = bsPrefix .. suffix; bsMemo[suffix] = key end
    return key
end

function Border:BuildSpec(dbTable, prefix, ctx)
    if not dbTable or not prefix then return {} end
    local memo = borderKeyMemo[prefix]
    if not memo then memo = {}; borderKeyMemo[prefix] = memo end

    local prevMemo, prevPrefix = bsMemo, bsPrefix
    bsMemo, bsPrefix = memo, prefix







    local style = dbTable[k("BorderStyle")] or "SOLID"












    local fallbackColor = dbTable[k("BorderColor")]
    local color = fallbackColor
    local source = dbTable[k("BorderColorSource")]
    if not source then
        if dbTable[k("BorderUseClassColor")]     then source = "CLASS"
        elseif dbTable[k("BorderUseRoleColor")]  then source = "ROLE"
        else                                          source = "STATIC" end
    end
    if ctx and style ~= "GRADIENT" then
        if dbTable[k("BorderColorByType")] and ctx.unit and ctx.auraInstanceID then
            local r, g, b, a = self:ResolveTypeColor(ctx.unit, ctx.auraInstanceID, fallbackColor)
            color = { r = r, g = g, b = b, a = a }
        elseif dbTable[k("BorderColorByTime")] and ctx.timeCurve and ctx.remaining and ctx.totalDuration then
            local r, g, b, a = self:ResolveTimeColor(ctx.timeCurve, ctx.remaining, ctx.totalDuration, ctx.timeMode, fallbackColor)
            color = { r = r, g = g, b = b, a = a }
        elseif source == "CLASS" and (ctx.unit or ctx.frame) then






            local r, g, b, _ = self:ResolveClassColor(ctx.unit, fallbackColor, ctx.frame)
            local a = (fallbackColor and (fallbackColor.a or fallbackColor[4])) or 1
            color = { r = r, g = g, b = b, a = a }
        elseif source == "ROLE" and (ctx.unit or ctx.frame) then




            local rc = ctx.roleColors or (DF.db and DF.db.roleColors)
            if rc then
                local r, g, b, _ = self:ResolveRoleColor(ctx.unit, fallbackColor, rc, ctx.frame)
                local a = (fallbackColor and (fallbackColor.a or fallbackColor[4])) or 1
                color = { r = r, g = g, b = b, a = a }
            end
        end
    end

    local spec = {
        enabled       = dbTable[k("ShowBorder")] ~= false,
        style         = style,
        texture       = dbTable[k("BorderTexture")],
        size          = dbTable[k("BorderSize")] or 1,
        color         = color,
        inset         = dbTable[k("BorderInset")] or 0,
        offsetX       = dbTable[k("BorderOffsetX")] or 0,
        offsetY       = dbTable[k("BorderOffsetY")] or 0,
        blendMode     = dbTable[k("BorderBlendMode")] or "BLEND",
        pixelPerfect  = dbTable.pixelPerfect,
    }




    if style == "GRADIENT" or dbTable[k("BorderGradientEnabled")] then
        spec.style = "GRADIENT"
        spec.gradient = {
            enabled    = true,
            startColor = dbTable[k("BorderGradientStartColor")],
            endColor   = dbTable[k("BorderGradientEndColor")],
            direction  = dbTable[k("BorderGradientDirection")] or "HORIZONTAL",
        }
    end
    if dbTable[k("BorderShadowEnabled")] then
        spec.shadow = {
            enabled  = true,
            color    = dbTable[k("BorderShadowColor")],
            size     = dbTable[k("BorderShadowSize")] or 1,
            offsetX  = dbTable[k("BorderShadowOffsetX")] or 0,
            offsetY  = dbTable[k("BorderShadowOffsetY")] or 0,
        }
    end




    local animType = dbTable[k("BorderAnimationType")]
    if animType and animType ~= "NONE" then
        spec.animation = {
            type         = animType,
            color        = dbTable[k("BorderAnimationColor")],
            frequency    = dbTable[k("BorderAnimationFrequency")],
            particles    = dbTable[k("BorderAnimationParticles")],
            length       = dbTable[k("BorderAnimationLength")],
            thickness    = dbTable[k("BorderAnimationThickness")],
            scale        = dbTable[k("BorderAnimationScale")],
            inset        = dbTable[k("BorderAnimationInset")],
            offsetX      = dbTable[k("BorderAnimationOffsetX")],
            offsetY      = dbTable[k("BorderAnimationOffsetY")],
            mask         = dbTable[k("BorderAnimationMask")],
            sidesAxis    = dbTable[k("BorderAnimationSidesAxis")],
            cornerLength = dbTable[k("BorderAnimationCornerLength")],



            blendMode    = dbTable[k("BorderAnimationBlendMode")],




            procStart    = dbTable[k("BorderAnimationProcStart")],
        }
    end




    if ctx and ctx.iconMode then
        self:IconGeometry(spec, spec.size, spec.inset)
    end
    bsMemo, bsPrefix = prevMemo, prevPrefix
    return spec
end













function Border:IconGeometry(spec, thickness, borderInset)
    spec.size  = thickness
    spec.inset = -(borderInset or 0)
    return spec
end

















function Border:ResolveClassColor(unit, fallback, frame)
    local fr, fg, fb, fa = readColor(fallback)

    local classToken
    if frame and frame.dfIsTestFrame then
        local testData = DF.GetTestUnitData and DF:GetTestUnitData(frame.index, frame.isRaidFrame, frame.isPinnedBossFrame)
        classToken = testData and testData.class
    elseif unit and UnitExists and UnitExists(unit) then
        classToken = select(2, UnitClass(unit))


        if issecretvalue(classToken) then classToken = nil end
    end

    if classToken and DF.GetClassColor then
        local c = DF:GetClassColor(classToken)
        if c then return c.r or fr, c.g or fg, c.b or fb, fa end
    end
    return fr, fg, fb, fa
end







function Border:ResolveRoleColor(unit, fallback, roleColors, frame)
    local fr, fg, fb, fa = readColor(fallback)
    if not roleColors then return fr, fg, fb, fa end

    local role
    if frame and frame.dfIsTestFrame then
        local testData = DF.GetTestUnitData and DF:GetTestUnitData(frame.index, frame.isRaidFrame, frame.isPinnedBossFrame)
        role = testData and testData.role
    else


        role = DF:GetUnitRole(unit)
    end

    local c = role and role ~= "NONE" and (roleColors[role] or roleColors[string.lower(role)])
    if c then return c.r or fr, c.g or fg, c.b or fb, fa end
    return fr, fg, fb, fa
end





function Border:ResolveTimeColor(curve, remaining, totalDuration, mode, fallback)
    local fr, fg, fb, fa = readColor(fallback)
    if not curve or not remaining or not totalDuration or totalDuration <= 0 then
        return fr, fg, fb, fa
    end


    local result
    if mode == "SECONDS" and curve.EvaluateRemainingDuration then
        result = curve:EvaluateRemainingDuration(remaining)
    elseif curve.EvaluateRemainingPercent then
        local pct = remaining / totalDuration
        if pct < 0 then pct = 0 elseif pct > 1 then pct = 1 end
        result = curve:EvaluateRemainingPercent(pct)
    end
    if result and result.GetRGBA then
        local r, g, b, a = result:GetRGBA()
        return r or fr, g or fg, b or fb, a or fa
    end
    return fr, fg, fb, fa
end

















































local DISPEL_STYLE_NEW = {
    Color = "PreserveAsset", Atlas = "Border",
    Icon = "Icon",
}
local DISPEL_STYLE_LITERAL = {
    Color = 3, Atlas = 0,
    Icon = 2,
}
function DF:ResolveDispelTextureStyle(styleName)
    if DISPEL_STYLE_NEW[styleName] == nil then styleName = "Atlas" end
    local newEnum = Enum and Enum.CustomAuraButtonDispelTypeTextureStyle
    local v = newEnum and newEnum[DISPEL_STYLE_NEW[styleName]]
    if v ~= nil then return v end
    local oldEnum = Enum and Enum.CustomAuraButtonBorderStyle
    v = oldEnum and oldEnum[styleName]
    if v ~= nil then return v end
    v = _G.AuraButtonBorderStyle and _G.AuraButtonBorderStyle[styleName]
    if v ~= nil then return v end
    return DISPEL_STYLE_LITERAL[styleName]
end

function DF:GetGameDispelPalette()
    if DF._gameDispelPalette then return DF._gameDispelPalette end
    local D = DF.DispelDefaultColors
    local getC = AuraUtil and AuraUtil.GetAuraBorderColor
    local function resolve(typeName, fb)
        if getC then
            local ok, c = pcall(getC, typeName)
            if ok and c and c.GetRGB then
                local r, g, b = c:GetRGB()
                if r then return { r = r, g = g, b = b } end
            end
        end
        return { r = fb.r, g = fb.g, b = fb.b }
    end
    local pal = {
        Magic   = resolve("Magic",   D.Magic),
        Curse   = resolve("Curse",   D.Curse),
        Disease = resolve("Disease", D.Disease),
        Poison  = resolve("Poison",  D.Poison),
        Bleed   = resolve("Bleed",   D.Bleed),
        Enrage  = resolve("Bleed",   D.Enrage),
        None    = { r = D.None.r, g = D.None.g, b = D.None.b },
    }
    if getC then DF._gameDispelPalette = pal end
    return pal
end






















local DISPEL_TEXT_FALLBACK = {
    Magic = "Ma", Curse = "Cu", Disease = "Di", Poison = "Po", Bleed = "Bl",
}

function DF:GetGameDispelTextMap()
    if DF._gameDispelTextMap then return DF._gameDispelTextMap end
    local map, sawGlobal = {}, false
    for typeName, fb in pairs(DISPEL_TEXT_FALLBACK) do
        local s = _G["DEBUFF_SYMBOL_" .. typeName:upper()]
        if type(s) == "string" and s ~= "" then
            map[typeName], sawGlobal = s, true
        else
            map[typeName] = fb
        end
    end


    if sawGlobal then DF._gameDispelTextMap = map end
    return map
end




























DF.LegacyDispelDefaults = {
    Magic   = { r = 0.2, g = 0.6, b = 1 },
    Curse   = { r = 0.6, g = 0,   b = 1 },
    Disease = { r = 0.6, g = 0.4, b = 0 },
    Poison  = { r = 0,   g = 0.6, b = 0 },
    Bleed   = { r = 1,   g = 0,   b = 0 },
}









local function dispelColorCustomised(c, def)
    if type(c) ~= "table" then return false end
    if type(c.r) ~= "number" or type(c.g) ~= "number" or type(c.b) ~= "number" then
        return false
    end
    return math.abs(c.r - def.r) > 1e-3
        or math.abs(c.g - def.g) > 1e-3
        or math.abs(c.b - def.b) > 1e-3
end










local function pickDispelColor(def, ...)
    for i = 1, select("#", ...) do
        local c = select(i, ...)
        if dispelColorCustomised(c, def) then
            return { r = c.r, g = c.g, b = c.b }
        end
    end
end

function DF:BuildDispelColorsFromLegacy(party, raid)
    party, raid = party or {}, raid or {}
    local game = (DF.GetGameDispelPalette and DF:GetGameDispelPalette()) or DF.DispelDefaultColors
    local out = {}
    for _, t in ipairs({ "Magic", "Curse", "Disease", "Poison", "Bleed" }) do
        local def = DF.LegacyDispelDefaults[t]

        local picked = pickDispelColor(def,
            party["dispel" .. t .. "Color"],
            raid["dispel" .. t .. "Color"],
            party["debuffBorderColor" .. t],
            raid["debuffBorderColor" .. t])
        if not picked then
            local g = (game and game[t]) or def
            picked = { r = g.r, g = g.g, b = g.b }
        end
        out[t] = picked
    end
    return out
end












function DF:ResolveDispelColor(dispelType)
    local key = dispelType == "Enrage" and "Bleed" or dispelType
    if DF.db and type(DF.db.dispelColors) == "table" then
        local c = DF.db.dispelColors[key]
        if c and c.r then return c.r, c.g, c.b end
    end
    local pal = (DF.GetGameDispelPalette and DF:GetGameDispelPalette()) or DF.DispelDefaultColors
    local c = pal and pal[key]
    if c then return c.r, c.g, c.b end
    return 0.5, 0.5, 1.0
end

function DF:GetDispelColorMap()
    if DF.dispelColorMap then return DF.dispelColorMap end
    if not CreateColor then return nil end
    local D = DF:GetGameDispelPalette()
    local colors = (DF.db and DF.db.dispelColors) or D
    local function C(c, fb)
        if type(c) ~= "table" or not c.r then c = fb end
        return CreateColor(c.r or 1, c.g or 1, c.b or 1, 1)
    end
    local map = {
        Magic   = C(colors.Magic,   D.Magic),
        Curse   = C(colors.Curse,   D.Curse),
        Disease = C(colors.Disease, D.Disease),
        Poison  = C(colors.Poison,  D.Poison),
        Bleed   = C(colors.Bleed,   D.Bleed),
        Enrage  = C(colors.Enrage or colors.Bleed, D.Enrage),
        None    = C(colors.None,    D.None),
    }
    map[""] = map.None
    DF.dispelColorMap = map
    return map
end






function DF:FindDispelTypeEnum()
    if DF._dispelTypeEnum ~= nil then
        return DF._dispelTypeEnum or nil
    end
    local found, foundName
    if type(Enum) == "table" then
        for name, t in pairs(Enum) do
            if type(t) == "table" and type(t.Magic) == "number" and type(t.Curse) == "number"
                and type(t.Disease) == "number" and type(t.Poison) == "number"


                and t.Tank == nil and t.Healer == nil then
                if tostring(name):lower():find("dispel") then
                    found, foundName = t, name
                    break
                end
                if not found then found, foundName = t, name end
            end
        end
    end

















    if not found then
        found = { None = 0, Magic = 1, Curse = 2, Disease = 3, Poison = 4, Enrage = 9, Bleed = 11 }
        foundName = "DB2 fallback (SpellDispelType)"
    end
    DF._dispelTypeEnum = found or false
    DF._dispelTypeEnumName = foundName
    return found
end

function DF:GetDispelColorCurve()
    if DF.debuffBorderCurve then return DF.debuffBorderCurve end
    if not (C_CurveUtil and C_CurveUtil.CreateColorCurve) then return nil end
    local E = DF:FindDispelTypeEnum()
    if not E then return nil end
















    local D = DF:GetGameDispelPalette()
    local colors = (DF.db and DF.db.dispelColors) or D
    local function pick(c, fb) return (type(c) == "table" and c.r) and c or fb end
    local candidates = {
        { E.Magic,   pick(colors.Magic,   D.Magic) },
        { E.Curse,   pick(colors.Curse,   D.Curse) },
        { E.Disease, pick(colors.Disease, D.Disease) },
        { E.Poison,  pick(colors.Poison,  D.Poison) },
        { E.Bleed,   pick(colors.Bleed,   D.Bleed) },
        { E.Enrage,  pick(colors.Enrage or colors.Bleed, D.Enrage) },
        { E.None,    pick(colors.None,    D.None) },
    }
    local points = {}
    local haveZero = false
    for _, pair in ipairs(candidates) do
        local x, c = pair[1], pair[2]
        if type(x) == "number" and type(c) == "table" then
            points[#points + 1] = { x, CreateColor(c.r or 0, c.g or 0, c.b or 0, 1) }
            if x == 0 then haveZero = true end
        end
    end






    if not haveZero then
        local n = pick(colors.None, D.None)
        if type(n) == "table" then
            table.insert(points, 1, { 0, CreateColor(n.r or 0, n.g or 0, n.b or 0, 1) })
        end
    end
    if #points == 0 then return nil end
    table.sort(points, function(a, b) return a[1] < b[1] end)




    local curve = C_CurveUtil.CreateColorCurve()
    if not curve then



        if not DF._warnedNoDispelCurve then
            DF._warnedNoDispelCurve = true
            if DF.DebugWarn then DF:DebugWarn("DISPEL", "CreateColorCurve returned nil - dispel tint is falling back to the colour map") end
        end
        return nil
    end
    if curve.SetType and Enum.LuaCurveType then curve:SetType(Enum.LuaCurveType.Linear) end
    for _, p in ipairs(points) do
        curve:AddPoint(p[1], p[2])
    end
    DF.debuffBorderCurve = curve
    return DF.debuffBorderCurve
end

function Border:ResolveTypeColor(unit, auraInstanceID, fallback)
    local fr, fg, fb, fa = readColor(fallback)
    if not unit or not auraInstanceID or not C_UnitAuras or not C_UnitAuras.GetAuraDispelTypeColor then
        return fr, fg, fb, fa
    end
    local curve = DF:GetDispelColorCurve()
    if not curve then return fr, fg, fb, fa end
    local result = C_UnitAuras.GetAuraDispelTypeColor(unit, auraInstanceID, curve)
    if result and result.GetRGBA then
        local r, g, b, a = result:GetRGBA()
        return r or fr, g or fg, b or fb, fa
    end
    return fr, fg, fb, fa
end






















































local animRegistry = {}
local sharedAnimDriver




local unregisterAnimTick

local warnedTickRefused = false
local function ensureSharedAnimDriver()
    if sharedAnimDriver then return sharedAnimDriver end
    sharedAnimDriver = CreateFrame("Frame", nil, UIParent)
    sharedAnimDriver:SetScript("OnUpdate", function(_, dt)



        if DF:MemTestDisabled("enableAnimations") then return end
        for border, e in pairs(animRegistry) do
            if border._secretRect or border:IsShown() then
                e.elapsed = e.elapsed + dt
                if border._secretRect then














                    if not pcall(e.fn, border, e.elapsed, dt) then
                        unregisterAnimTick(border)
                        if not warnedTickRefused then
                            warnedTickRefused = true
                            if DF.DebugWarn then
                                DF:DebugWarn("AURACONTAINER",
                                    "border animation tick refused on a restricted subtree - effect dropped until the next restyle")
                            end
                        end
                    end
                else
                    e.fn(border, e.elapsed, dt)
                end
            end
        end
    end)
    return sharedAnimDriver
end


local function registerAnimTick(border, fn, initialElapsed)
    ensureSharedAnimDriver():Show()
    local e = animRegistry[border]
    if not e then e = {}; animRegistry[border] = e end
    e.fn = fn
    e.elapsed = initialElapsed or 0
end
function unregisterAnimTick(border)
    animRegistry[border] = nil




    if sharedAnimDriver and next(animRegistry) == nil then
        sharedAnimDriver:Hide()
    end
end





local function resetEdgeAlphas(border)
    local edges = { border.top, border.bottom, border.left, border.right }
    for _, e in ipairs(edges) do
        if e then e:SetAlpha(1) end
    end
end




















local ensureAnimRect

local function ensureAnimOverlay(border)
    if border.animOverlay then return border.animOverlay end
    local o = {}
    o.top    = border:CreateTexture(nil, "OVERLAY")
    o.bottom = border:CreateTexture(nil, "OVERLAY")
    o.left   = border:CreateTexture(nil, "OVERLAY")
    o.right  = border:CreateTexture(nil, "OVERLAY")
    border.animOverlay = o
    return o
end

local function setupAnimOverlay(border, anim)
    local o = ensureAnimOverlay(border)
    local th = anim.thickness or 2
    if th < 1 then th = 1 end
    local rect = ensureAnimRect(border, anim.inset, anim.offsetX, anim.offsetY)







    o.top:ClearAllPoints()
    o.top:SetPoint("BOTTOMLEFT",  rect, "TOPLEFT",  -th, 0)
    o.top:SetPoint("BOTTOMRIGHT", rect, "TOPRIGHT",  th, 0)
    o.top:SetHeight(th)

    o.bottom:ClearAllPoints()
    o.bottom:SetPoint("TOPLEFT",  rect, "BOTTOMLEFT",  -th, 0)
    o.bottom:SetPoint("TOPRIGHT", rect, "BOTTOMRIGHT",  th, 0)
    o.bottom:SetHeight(th)

    o.left:ClearAllPoints()
    o.left:SetPoint("TOPRIGHT",    rect, "TOPLEFT",     0,  th)
    o.left:SetPoint("BOTTOMRIGHT", rect, "BOTTOMLEFT",  0, -th)
    o.left:SetWidth(th)

    o.right:ClearAllPoints()
    o.right:SetPoint("TOPLEFT",    rect, "TOPRIGHT",    0,  th)
    o.right:SetPoint("BOTTOMLEFT", rect, "BOTTOMRIGHT", 0, -th)
    o.right:SetWidth(th)

    local r, g, b, a = readColor(anim.color or ANIM_GOLD)
    for _, e in ipairs({ o.top, o.bottom, o.left, o.right }) do
        e:SetColorTexture(r, g, b, a)
        e:SetAlpha(0)
        e:Show()
    end
    return o
end

local function hideAnimOverlay(border)
    if not border.animOverlay then return end
    for _, e in pairs(border.animOverlay) do e:Hide() end
end






local function ensureCornerOverlays(border)
    if border.cornerOverlays then return border.cornerOverlays end
    local co = {}
    local names = { "tlh", "tlv", "trh", "trv", "blh", "blv", "brh", "brv" }
    for _, n in ipairs(names) do
        co[n] = border:CreateTexture(nil, "OVERLAY")
    end
    border.cornerOverlays = co
    return co
end

local function hideCornerOverlays(border)
    if not border.cornerOverlays then return end
    for _, e in pairs(border.cornerOverlays) do e:Hide() end
end

















function ensureAnimRect(border, inset, offsetX, offsetY)
    inset    = inset    or 0
    offsetX  = offsetX  or 0
    offsetY  = offsetY  or 0
    if not border.animRect then
        border.animRect = CreateFrame("Frame", nil, border)
    end
    local f = border.animRect
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT",     border, "TOPLEFT",      inset + offsetX, -inset + offsetY)
    f:SetPoint("BOTTOMRIGHT", border, "BOTTOMRIGHT", -inset + offsetX,  inset + offsetY)
    f:Show()
    return f
end








local ORBIT_SHINE_TEX   = [[Interface\Artifacts\Artifacts]]
local ORBIT_SHINE_COORD = { 0.8115234375, 0.9169921875, 0.8798828125, 0.9853515625 }
local ORBIT_LAYER_SIZES = { 7, 6, 5, 4 }




local ORBIT_BASE_PERIOD = 8









local function stopDeclAnims(border)
    local groups = border._declAnims
    if not groups then return end
    for i = 1, #groups do
        local ag = groups[i]
        if ag then pcall(ag.Stop, ag) end
    end
    border._declAnims = nil
end

local function hideOrbitParticles(border)
    if not border.orbitTex then return end
    for _, t in ipairs(border.orbitTex) do t:Hide() end
end

local function setupOrbitParticles(border, anim)
    local host = ensureAnimRect(border, anim.inset, anim.offsetX, anim.offsetY)
    border._orbitHost = host
    local N = anim.particles
    if not N or N < 1 then N = 4 end
    if N > 16 then N = 16 end
    local total = N * 4
    local scale = anim.scale or 1
    local r, g, b, a = readColor(anim.color or ANIM_GOLD)
    border.orbitTex = border.orbitTex or {}
    local tex = border.orbitTex





    local bm = animBlendMode(anim)
    for i = 1, total do
        local t = tex[i]
        if not t then
            t = host:CreateTexture(nil, "OVERLAY")
            t:SetTexture(ORBIT_SHINE_TEX)
            t:SetTexCoord(ORBIT_SHINE_COORD[1], ORBIT_SHINE_COORD[2], ORBIT_SHINE_COORD[3], ORBIT_SHINE_COORD[4])
            t:SetDesaturated(true)
            tex[i] = t
        end
        t:SetParent(host)
        t:SetBlendMode(bm)
        t:SetVertexColor(r, g, b, a)
        t:Show()
    end

    for k = 1, 4 do
        local sz = ORBIT_LAYER_SIZES[k] * scale
        for i = 1, N do
            local t = tex[i + N * (k - 1)]
            if t then t:SetSize(sz, sz) end
        end
    end

    for i = total + 1, #tex do tex[i]:Hide() end
    border._orbitN = N
    border._orbitTimers = border._orbitTimers or { 0, 0, 0, 0 }



    local freq = (anim.frequency and anim.frequency > 0) and anim.frequency or 1
    border._orbitPeriod = ORBIT_BASE_PERIOD / freq
end




local function orbitTick(border, anim, dt)
    local host = border._orbitHost; if not host then return end
    local tex = border.orbitTex;   if not tex then return end
    local w = border._knownW or host:GetWidth()
    local h = border._knownH or host:GetHeight()




    if border._knownW then w = w - 2 * (anim.inset or 0) end
    if border._knownH then h = h - 2 * (anim.inset or 0) end
    if not w or not h or w <= 0 or h <= 0 then return end
    local perimeter = 2 * (w + h)
    local bottomlim = h * 2 + w
    local rightlim  = h + w
    local N = border._orbitN or 4
    local space = perimeter / N
    local period = border._orbitPeriod or 8
    local timers = border._orbitTimers
    local idx = 0
    for k = 1, 4 do
        timers[k] = (timers[k] + dt / (period * k)) % 1
        local base = perimeter * timers[k]
        for i = 1, N do
            idx = idx + 1
            local t = tex[idx]
            if t then
                local pos = (space * i + base) % perimeter
                t:ClearAllPoints()
                if pos > bottomlim then
                    t:SetPoint("CENTER", host, "BOTTOMRIGHT", -pos + bottomlim, 0)
                elseif pos > rightlim then
                    t:SetPoint("CENTER", host, "TOPRIGHT", 0, -pos + rightlim)
                elseif pos > h then
                    t:SetPoint("CENTER", host, "TOPLEFT", pos - h, 0)
                else
                    t:SetPoint("CENTER", host, "BOTTOMLEFT", 0, pos)
                end
            end
        end
    end
end






























local ORBIT_LEG_DIRS = { { 0, 1 }, { 1, 0 }, { 0, -1 }, { -1, 0 } }
local ORBIT_EPS = 0.0001


local function orbitAnchor(t, host, pos, w, h)
    local rightlim, bottomlim = h + w, h * 2 + w
    t:ClearAllPoints()
    if pos > bottomlim then
        t:SetPoint("CENTER", host, "BOTTOMRIGHT", -pos + bottomlim, 0)
    elseif pos > rightlim then
        t:SetPoint("CENTER", host, "TOPRIGHT", 0, -pos + rightlim)
    elseif pos > h then
        t:SetPoint("CENTER", host, "TOPLEFT", pos - h, 0)
    else
        t:SetPoint("CENTER", host, "BOTTOMLEFT", 0, pos)
    end
end




local function buildOrbitLoop(ag, pos, w, h, period)
    local perimeter = 2 * (w + h)
    local legLen = { h, w, h, w }

    local leg, into = 1, pos % perimeter
    for i = 1, 4 do
        if into < legLen[i] then leg = i; break end
        into = into - legLen[i]
    end
    local remaining, idx, skip, order = perimeter, leg, into, 0
    while remaining > ORBIT_EPS do



        local d = legLen[idx] - skip
        skip = 0
        if d > remaining then d = remaining end
        if d > ORBIT_EPS then
            order = order + 1
            local dir = ORBIT_LEG_DIRS[idx]
            local tr = ag:CreateAnimation("Translation")
            tr:SetOffset(dir[1] * d, dir[2] * d)
            tr:SetDuration(period * d / perimeter)
            tr:SetOrder(order)
            tr:SetSmoothing("NONE")
        end
        remaining = remaining - d
        idx = idx % 4 + 1
    end
    return order
end



local function buildOrbitAnims(border, anim)
    local host, tex = border._orbitHost, border.orbitTex
    if not (host and tex) then return false end
    local w, h = border._knownW, border._knownH
    if not (w and h) then return false end


    w = w - 2 * (anim.inset or 0)
    h = h - 2 * (anim.inset or 0)
    if w <= 0 or h <= 0 then return false end
    local perimeter = 2 * (w + h)
    local N = border._orbitN or 4
    local space = perimeter / N
    local basePeriod = border._orbitPeriod or ORBIT_BASE_PERIOD
    local groups, idx = {}, 0
    for k = 1, 4 do

        local period = basePeriod * k
        for i = 1, N do
            idx = idx + 1
            local t = tex[idx]
            if t then
                local pos = (space * i) % perimeter
                orbitAnchor(t, host, pos, w, h)
                local ag = t:CreateAnimationGroup()
                ag:SetLooping("REPEAT")
                buildOrbitLoop(ag, pos, w, h, period)
                ag:Play()
                groups[#groups + 1] = ag
            end
        end
    end
    if #groups == 0 then return false end
    border._declAnims = groups
    return true
end

















local function ensureMarchEdge(store, key, parent)
    local e = store[key]
    if not e then
        e = { quads = {} }
        e.clip = CreateFrame("Frame", nil, parent)
        e.clip:SetClipsChildren(true)
        e.mover = CreateFrame("Frame", nil, e.clip)
        e.mover:SetAllPoints(e.clip)
        store[key] = e
    end
    e.clip:Show()
    return e
end



local function marchQuad(e, i)
    local q = e.quads[i]
    if not q then
        q = e.mover:CreateTexture(nil, "OVERLAY")
        e.quads[i] = q
    end
    q:Show()
    return q
end


local function playMarch(e, dx, dy, duration, groups)
    local ag = e.mover:CreateAnimationGroup()
    ag:SetLooping("REPEAT")
    local tr = ag:CreateAnimation("Translation")
    tr:SetOffset(dx, dy)
    tr:SetDuration(duration)
    tr:SetSmoothing("NONE")
    ag:Play()
    groups[#groups + 1] = ag
    return ag
end




local function playStrobe(region, from, to, halfPeriod, groups)
    local ag = region:CreateAnimationGroup()
    ag:SetLooping("REPEAT")
    local on = ag:CreateAnimation("Alpha")
    on:SetFromAlpha(from); on:SetToAlpha(from)
    on:SetDuration(halfPeriod); on:SetOrder(1)
    local off = ag:CreateAnimation("Alpha")
    off:SetFromAlpha(to); off:SetToAlpha(to)
    off:SetDuration(halfPeriod); off:SetOrder(2)
    ag:Play()
    groups[#groups + 1] = ag
    return ag
end




local function playFade(region, lo, hi, halfPeriod, groups)
    local ag = region:CreateAnimationGroup()
    ag:SetLooping("REPEAT")
    local down = ag:CreateAnimation("Alpha")
    down:SetFromAlpha(hi); down:SetToAlpha(lo)
    down:SetDuration(halfPeriod); down:SetOrder(1); down:SetSmoothing("IN_OUT")
    local up = ag:CreateAnimation("Alpha")
    up:SetFromAlpha(lo); up:SetToAlpha(hi)
    up:SetDuration(halfPeriod); up:SetOrder(2); up:SetSmoothing("IN_OUT")
    ag:Play()
    groups[#groups + 1] = ag
    return ag
end




local function playAlphaOnce(region, from, to, hold, dur, groups)
    local ag = region:CreateAnimationGroup()
    ag:SetToFinalAlpha(true)
    local order = 1
    if hold and hold > 0 then
        local wait = ag:CreateAnimation("Alpha")
        wait:SetFromAlpha(from); wait:SetToAlpha(from)
        wait:SetDuration(hold); wait:SetOrder(order)
        order = order + 1
    end
    local ramp = ag:CreateAnimation("Alpha")
    ramp:SetFromAlpha(from); ramp:SetToAlpha(to)
    ramp:SetDuration(dur or 0.001); ramp:SetOrder(order)
    ag:Play()
    groups[#groups + 1] = ag
    return ag
end




local function playFlipBook(region, rows, cols, frames, frameW, frameH, duration, groups)
    local ag = region:CreateAnimationGroup()
    ag:SetLooping("REPEAT")
    local fb = ag:CreateAnimation("FlipBook")
    fb:SetDuration(duration)
    fb:SetOrder(1)
    fb:SetFlipBookRows(rows)
    fb:SetFlipBookColumns(cols)
    fb:SetFlipBookFrames(frames)
    fb:SetFlipBookFrameWidth(frameW or 0)
    fb:SetFlipBookFrameHeight(frameH or 0)
    ag:Play()
    groups[#groups + 1] = ag
    return ag
end









local DF_DASH_LEN     = 6
local DF_DASH_GAP     = 6
local DF_DASH_PATTERN = DF_DASH_LEN + DF_DASH_GAP
local DF_DASH_SPEED   = 20

local function ensureDashPool(border)
    if border.dashPool then return border.dashPool end
    local function makeEdge(n)
        local t = {}
        for i = 1, n do
            local d = border:CreateTexture(nil, "OVERLAY")
            d:SetColorTexture(1, 1, 1, 1)
            d:Hide()
            t[i] = d
        end
        return t
    end
    border.dashPool = {
        top = makeEdge(24), bottom = makeEdge(24),
        left = makeEdge(24), right = makeEdge(24),
    }
    return border.dashPool
end

local function hideDashPool(border)


    if border._dashDecl then
        for _, e in pairs(border._dashDecl) do
            if e.clip then e.clip:Hide() end
        end
    end
    if not border.dashPool then return end
    for _, edge in pairs(border.dashPool) do
        for _, d in ipairs(edge) do d:Hide() end
    end
end

local function drawDashEdgeH(border, dashes, isTop, edgeOffset, width, th, inset, r, g, b, a)
    local numDashes = math.ceil(width / DF_DASH_PATTERN) + 2
    for i = numDashes + 1, #dashes do dashes[i]:Hide() end
    local startPos = -(edgeOffset % DF_DASH_PATTERN)
    for i = 1, numDashes do
        local dashStart = startPos + (i - 1) * DF_DASH_PATTERN
        local visStart  = math.max(0, dashStart)
        local visEnd    = math.min(width, dashStart + DF_DASH_LEN)
        local d = dashes[i]
        if d and visEnd > visStart then
            d:ClearAllPoints()
            d:SetSize(visEnd - visStart, th)
            if isTop then
                d:SetPoint("TOPLEFT", border, "TOPLEFT", inset + visStart, -inset)
            else
                d:SetPoint("BOTTOMLEFT", border, "BOTTOMLEFT", inset + visStart, inset)
            end
            d:SetColorTexture(r, g, b, a)
            d:Show()
        elseif d then
            d:Hide()
        end
    end
end

local function drawDashEdgeV(border, dashes, isRight, edgeOffset, height, th, inset, r, g, b, a)
    local numDashes = math.ceil(height / DF_DASH_PATTERN) + 2
    for i = numDashes + 1, #dashes do dashes[i]:Hide() end
    local startPos = -(edgeOffset % DF_DASH_PATTERN)
    for i = 1, numDashes do
        local dashStart = startPos + (i - 1) * DF_DASH_PATTERN
        local visStart  = math.max(0, dashStart)
        local visEnd    = math.min(height, dashStart + DF_DASH_LEN)
        local d = dashes[i]
        if d and visEnd > visStart then
            d:ClearAllPoints()
            d:SetSize(th, visEnd - visStart)
            if isRight then
                d:SetPoint("TOPRIGHT", border, "TOPRIGHT", -inset, -inset - visStart)
            else
                d:SetPoint("TOPLEFT", border, "TOPLEFT", inset, -inset - visStart)
            end
            d:SetColorTexture(r, g, b, a)
            d:Show()
        elseif d then
            d:Hide()
        end
    end
end






local function stampDashBlend(border, pool)
    local bm = border._animBlend or "BLEND"
    if border._dashBlendApplied == bm then return end
    border._dashBlendApplied = bm
    for _, edge in pairs(pool) do
        for _, d in ipairs(edge) do d:SetBlendMode(bm) end
    end
end

local function drawDashes(border, offset, th, inset, r, g, b, a)
    local pool = ensureDashPool(border)
    stampDashBlend(border, pool)
    local fw, fh = border._knownW or border:GetWidth(), border._knownH or border:GetHeight()
    if not fw or not fh or fw <= 0 or fh <= 0 then return end
    local width  = fw - inset * 2
    local height = fh - inset * 2
    if width <= 0 or height <= 0 then return end
    drawDashEdgeH(border, pool.bottom, false, offset,                      width,  th, inset, r, g, b, a)
    drawDashEdgeV(border, pool.left,   false, width + offset,              height, th, inset, r, g, b, a)
    drawDashEdgeH(border, pool.top,    true,  width + height - offset,     width,  th, inset, r, g, b, a)
    drawDashEdgeV(border, pool.right,  true,  2 * width + height - offset, height, th, inset, r, g, b, a)
end












local function buildDashAnims(border, anim, th, inset, r, g, b, a, marchSpeed)
    if not (marchSpeed and marchSpeed > 0) then return false end
    local fw, fh = border._knownW, border._knownH
    if not (fw and fh) then return false end
    local width, height = fw - inset * 2, fh - inset * 2
    if width <= 0 or height <= 0 then return false end
    local P = DF_DASH_PATTERN
    local dur = P / marchSpeed
    border._dashDecl = border._dashDecl or {}
    local store = border._dashDecl
    local groups = border._declAnims or {}

    local edges = {
        { key = "bottom", len = width,  seed = 0,                    dx = -P, dy = 0,
          horiz = true,  point = "BOTTOMLEFT",  ox = inset,  oy = inset },
        { key = "left",   len = height, seed = width,                dx = 0,  dy = P,
          horiz = false, point = "TOPLEFT",     ox = inset,  oy = -inset },
        { key = "top",    len = width,  seed = width + height,       dx = P,  dy = 0,
          horiz = true,  point = "TOPLEFT",     ox = inset,  oy = -inset },
        { key = "right",  len = height, seed = 2 * width + height,   dx = 0,  dy = -P,
          horiz = false, point = "TOPRIGHT",    ox = -inset, oy = -inset },
    }
    for _, ed in ipairs(edges) do
        local e = ensureMarchEdge(store, ed.key, border)
        e.clip:ClearAllPoints()
        e.clip:SetPoint(ed.point, border, ed.point, ed.ox, ed.oy)
        e.clip:SetSize(ed.horiz and ed.len or th, ed.horiz and th or ed.len)
        local startPos = -(ed.seed % P)
        local count = math.ceil(ed.len / P) + 2
        for i = 1, count do
            local dashStart = startPos + (i - 1) * P
            local q = marchQuad(e, i)
            q:SetBlendMode(animBlendMode(anim))
            q:SetColorTexture(r, g, b, a)
            q:ClearAllPoints()
            if ed.horiz then
                q:SetSize(DF_DASH_LEN, th)
                q:SetPoint("BOTTOMLEFT", e.mover, "BOTTOMLEFT", dashStart, 0)
            else
                q:SetSize(th, DF_DASH_LEN)

                q:SetPoint("TOPLEFT", e.mover, "TOPLEFT", 0, -dashStart)
            end
        end
        for i = count + 1, #e.quads do e.quads[i]:Hide() end
        playMarch(e, ed.dx, ed.dy, dur, groups)
    end
    border._declAnims = groups
    return true
end







local PIXEL_TEX = [[Interface\BUTTONS\WHITE8X8]]



local PIXEL_BASE_PERIOD = 4

local function hidePixelParticles(border)

    if border._pixelDecl then
        for _, e in pairs(border._pixelDecl) do
            if e.clip then e.clip:Hide() end
        end
    end
    if not border.pixelTex then return end
    for _, t in ipairs(border.pixelTex) do t:Hide() end
end

local function setupPixelParticles(border, anim)
    local host = ensureAnimRect(border, anim.inset, anim.offsetX, anim.offsetY)
    border._pixelHost = host
    local N = anim.particles
    if not N or N < 1 then N = 8 end
    if N > 16 then N = 16 end
    local th = anim.thickness or 2; if th < 1 then th = 1 end
    local len = anim.length or 6;   if len < 1 then len = 1 end
    local r, g, b, a = readColor(anim.color or ANIM_GOLD)
    border.pixelTex = border.pixelTex or {}
    local tex = border.pixelTex



    local bm = animBlendMode(anim)
    for i = 1, N do
        local t = tex[i]
        if not t then
            t = host:CreateTexture(nil, "OVERLAY")
            t:SetTexture(PIXEL_TEX)
            tex[i] = t
        end
        t:SetParent(host)
        t:SetBlendMode(bm)
        t:SetVertexColor(r, g, b, a)
        t:Show()
    end
    for i = N + 1, #tex do tex[i]:Hide() end
    border._pixelN = N
    border._pixelLen = len
    border._pixelTh = th
    border._pixelTimer = border._pixelTimer or 0


    local freq = (anim.frequency and anim.frequency > 0) and anim.frequency or 1
    border._pixelPeriod = PIXEL_BASE_PERIOD / freq
end

local function pixelTick(border, anim, dt)
    local host = border._pixelHost; if not host then return end
    local tex = border.pixelTex;   if not tex then return end
    local w = border._knownW or host:GetWidth()
    local h = border._knownH or host:GetHeight()




    if border._knownW then w = w - 2 * (anim.inset or 0) end
    if border._knownH then h = h - 2 * (anim.inset or 0) end
    if not w or not h or w <= 0 or h <= 0 then return end
    local perimeter = 2 * (w + h)
    local bottomlim = h * 2 + w
    local rightlim  = h + w
    local N   = border._pixelN or 8
    local len = border._pixelLen or 6
    local th  = border._pixelTh or 2
    local space  = perimeter / N
    local period = border._pixelPeriod or 4
    border._pixelTimer = (border._pixelTimer + dt / period) % 1
    local base = perimeter * border._pixelTimer
    for i = 1, N do
        local t = tex[i]
        if t then
            local pos = (space * i + base) % perimeter
            t:ClearAllPoints()
            if pos > bottomlim then
                t:SetSize(len, th)
                t:SetPoint("CENTER", host, "BOTTOMRIGHT", -pos + bottomlim, 0)
            elseif pos > rightlim then
                t:SetSize(th, len)
                t:SetPoint("CENTER", host, "TOPRIGHT", 0, -pos + rightlim)
            elseif pos > h then
                t:SetSize(len, th)
                t:SetPoint("CENTER", host, "TOPLEFT", pos - h, 0)
            else
                t:SetSize(th, len)
                t:SetPoint("CENTER", host, "BOTTOMLEFT", 0, pos)
            end
        end
    end
end

















local function buildPixelAnims(border, anim)
    local host = border._pixelHost
    if not host then return false end
    local w, h = border._knownW, border._knownH
    if not (w and h) then return false end
    w = w - 2 * (anim.inset or 0)
    h = h - 2 * (anim.inset or 0)
    if w <= 0 or h <= 0 then return false end
    local N      = border._pixelN or 8
    local len    = border._pixelLen or 6
    local th     = border._pixelTh or 2
    local period = border._pixelPeriod or PIXEL_BASE_PERIOD
    local perimeter = 2 * (w + h)
    local space = perimeter / N
    if space <= 0 or period <= 0 then return false end

    local dur = period / N
    border._pixelDecl = border._pixelDecl or {}
    local store = border._pixelDecl
    local groups = border._declAnims or {}
    local r, g, b, a = readColor(anim.color or ANIM_GOLD)


    local edges = {
        { key = "left",   start = 0,         len = h, vert = true,  from = "BOTTOM", dx = 0,      dy = space,  sx = th,  sy = len, cp = "LEFT"   },
        { key = "top",    start = h,         len = w, vert = false, from = "LEFT",   dx = space,  dy = 0,      sx = len, sy = th,  cp = "TOP"    },
        { key = "right",  start = h + w,     len = h, vert = true,  from = "TOP",    dx = 0,      dy = -space, sx = th,  sy = len, cp = "RIGHT"  },
        { key = "bottom", start = 2 * h + w, len = w, vert = false, from = "RIGHT",  dx = -space, dy = 0,      sx = len, sy = th,  cp = "BOTTOM" },
    }
    for _, ed in ipairs(edges) do
        local e = ensureMarchEdge(store, ed.key, host)
        e.clip:ClearAllPoints()


        e.clip:SetSize(ed.vert and th or ed.len, ed.vert and ed.len or th)
        e.clip:SetPoint("CENTER", host, ed.cp, 0, 0)

        local first = ((-ed.start) % space) - space
        local count = math.ceil(ed.len / space) + 2
        for i = 1, count do
            local at = first + (i - 1) * space
            local q = marchQuad(e, i)
            q:SetTexture(PIXEL_TEX)
            q:SetBlendMode(animBlendMode(anim))
            q:SetVertexColor(r, g, b, a)
            q:SetSize(ed.sx, ed.sy)
            q:ClearAllPoints()
            if ed.vert then

                q:SetPoint("CENTER", e.mover, ed.from, 0, (ed.from == "BOTTOM") and at or -at)
            else

                q:SetPoint("CENTER", e.mover, ed.from, (ed.from == "LEFT") and at or -at, 0)
            end
        end
        for i = count + 1, #e.quads do e.quads[i]:Hide() end
        playMarch(e, ed.dx, ed.dy, dur, groups)
    end
    border._declAnims = groups
    return true
end






local PROC_ATLAS          = "UI-HUD-ActionBar-Proc-Loop-Flipbook"
local PROC_START_ATLAS    = "UI-HUD-ActionBar-Proc-Start-Flipbook"
local PROC_ROWS           = 6
local PROC_COLS           = 5
local PROC_FRAMES         = 30
local PROC_START_DURATION = 1.2



local PROC_BURST_SCALE    = 150 / 42


local PROC_LOOP_SPILL     = 0.2




local function stepProcFlipbook(t, info, phase)
    if not info then return end
    local f   = floor(phase * PROC_FRAMES) % PROC_FRAMES
    local col = f % PROC_COLS
    local row = floor(f / PROC_COLS)
    local fw = (info.rightTexCoord - info.leftTexCoord) / PROC_COLS
    local fh = (info.bottomTexCoord - info.topTexCoord) / PROC_ROWS
    local l  = info.leftTexCoord + col * fw
    local tp = info.topTexCoord  + row * fh
    t:SetTexCoord(l, l + fw, tp, tp + fh)
end

local function hideProcGlow(border)
    if border.procTex then border.procTex:Hide() end
    if border.procStartTex then border.procStartTex:Hide() end
end












local procAtlasInfo, procStartAtlasInfo, procAtlasResolved

local function setupProcGlow(border, anim)
    local host = ensureAnimRect(border, anim.inset, anim.offsetX, anim.offsetY)
    border._procHost = host
    if not procAtlasResolved then
        local getInfo = C_Texture and C_Texture.GetAtlasInfo
        if getInfo then
            procAtlasInfo      = getInfo(PROC_ATLAS)
            procStartAtlasInfo = getInfo(PROC_START_ATLAS)









            procAtlasResolved = (procAtlasInfo ~= nil) and (procStartAtlasInfo ~= nil)
        end
    end
    border._procAtlas      = procAtlasInfo
    border._procStartAtlas = procStartAtlasInfo



    local r, g, b, a = readColor(anim.color or ANIM_WHITE)
    local desat = not (r > 0.985 and g > 0.985 and b > 0.985)







    local bm = animBlendMode(anim)
    local t = border.procTex
    if not t then
        t = host:CreateTexture(nil, "OVERLAY")
        border.procTex = t
    end
    t:SetParent(host); t:ClearAllPoints(); t:SetAllPoints(host)
    if border._procAtlas then t:SetTexture(border._procAtlas.file) end
    t:SetBlendMode(bm)
    t:SetDesaturated(desat); t:SetVertexColor(r, g, b, a)
    local s = border.procStartTex
    if not s then
        s = host:CreateTexture(nil, "OVERLAY")
        border.procStartTex = s
    end
    s:SetParent(host); s:ClearAllPoints()
    s:SetPoint("CENTER", host, "CENTER", 0, 0)
    if border._procStartAtlas then s:SetTexture(border._procStartAtlas.file) end
    s:SetBlendMode(bm)
    s:SetDesaturated(desat); s:SetVertexColor(r, g, b, a)

    local showIntro = not anim.procStart
    border._procStartElapsed = showIntro and 0 or PROC_START_DURATION
    border._procGeomW, border._procGeomH = nil, nil
    s:Show(); t:Show()
    s:SetAlpha(showIntro and 1 or 0)
    t:SetAlpha(showIntro and 0 or 1)
    border._procTimer = border._procTimer or 0
    local freq = (anim.frequency and anim.frequency > 0) and anim.frequency or nil
    border._procPeriod = freq and (1 / freq) or 1
end

local function procTick(border, anim, dt)
    local t = border.procTex; if not t then return end
    local s = border.procStartTex
    local host = border._procHost



    local w = border._knownW or (host and host:GetWidth())





    if w and border._knownW then w = w - 2 * (anim.inset or 0) end
    local h = border._knownH or (host and host:GetHeight())
    if h and border._knownH then h = h - 2 * (anim.inset or 0) end
    if host and w and w > 0 and h and h > 0
        and (border._procGeomW ~= w or border._procGeomH ~= h) then
        border._procGeomW, border._procGeomH = w, h







        local sc = anim.scale or 1
        local offX = floor(w * PROC_LOOP_SPILL * sc + 0.5)
        local offY = floor(h * PROC_LOOP_SPILL * sc + 0.5)
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT",     host, "TOPLEFT",     -offX,  offY)
        t:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT",  offX, -offY)


        if s then
            local k = PROC_BURST_SCALE / (1 + 2 * PROC_LOOP_SPILL)
            s:SetSize((w + 2 * offX) * k, (h + 2 * offY) * k)
        end
    end
    local period = border._procPeriod or 1
    border._procTimer = (border._procTimer + dt / period) % 1
    if border._procAtlas then stepProcFlipbook(t, border._procAtlas, border._procTimer) end
    local se = (border._procStartElapsed or PROC_START_DURATION) + dt
    if se < PROC_START_DURATION and s and border._procStartAtlas then
        border._procStartElapsed = se
        stepProcFlipbook(s, border._procStartAtlas, se / PROC_START_DURATION)
        s:SetAlpha(1); t:SetAlpha(0)
        return
    end
    border._procStartElapsed = PROC_START_DURATION
    if s then s:SetAlpha(0) end
    t:SetAlpha(1)
end












local function buildProcAnims(border, anim)
    local t, s, host = border.procTex, border.procStartTex, border._procHost
    if not (t and host) then return false end
    local w, h = border._knownW, border._knownH
    if not (w and h) then return false end
    w = w - 2 * (anim.inset or 0)
    h = h - 2 * (anim.inset or 0)
    if w <= 0 or h <= 0 then return false end
    if not border._procAtlas then return false end



    t:SetAtlas(PROC_ATLAS)

    local sc = anim.scale or 1
    local offX = floor(w * PROC_LOOP_SPILL * sc + 0.5)
    local offY = floor(h * PROC_LOOP_SPILL * sc + 0.5)
    t:ClearAllPoints()
    t:SetPoint("TOPLEFT",     host, "TOPLEFT",     -offX,  offY)
    t:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT",  offX, -offY)
    local groups = border._declAnims or {}
    local showIntro = (not anim.procStart) and s and border._procStartAtlas
    if showIntro then
        s:SetAtlas(PROC_START_ATLAS)
        local k = PROC_BURST_SCALE / (1 + 2 * PROC_LOOP_SPILL)
        s:SetSize((w + 2 * offX) * k, (h + 2 * offY) * k)
        s:SetAlpha(1)
        local ag = s:CreateAnimationGroup()
        ag:SetToFinalAlpha(true)
        local fb = ag:CreateAnimation("FlipBook")
        fb:SetDuration(PROC_START_DURATION); fb:SetOrder(1)
        fb:SetFlipBookRows(PROC_ROWS); fb:SetFlipBookColumns(PROC_COLS)
        fb:SetFlipBookFrames(PROC_FRAMES)
        fb:SetFlipBookFrameWidth(0); fb:SetFlipBookFrameHeight(0)
        local out = ag:CreateAnimation("Alpha")
        out:SetFromAlpha(1); out:SetToAlpha(0)
        out:SetDuration(0.001); out:SetOrder(2)
        ag:Play()
        groups[#groups + 1] = ag
        t:SetAlpha(0)
        playAlphaOnce(t, 0, 1, PROC_START_DURATION, 0.001, groups)
    else
        if s then s:SetAlpha(0) end
        t:SetAlpha(1)
    end
    playFlipBook(t, PROC_ROWS, PROC_COLS, PROC_FRAMES, 0, 0, border._procPeriod or 1, groups)
    border._declAnims = groups
    return true
end










local FLASH_SHEET       = [[Interface\SpellActivationOverlay\IconAlert]]
local FLASH_ANTS_TEX    = [[Interface\SpellActivationOverlay\IconAlertAnts]]
local FLASH_ANTS_FRAMES = 22
local FLASH_ANTS_COLS   = 5
local FLASH_ANTS_FW     = 48 / 256
local FLASH_INTRO_DUR   = 0.8




local FLASH_FRAME_SCALE = 1.4

local FLASH_UV_SPARK    = { 0.00781250, 0.61718750, 0.00390625, 0.26953125 }
local FLASH_UV_GLOW     = { 0.00781250, 0.50781250, 0.27734375, 0.52734375 }
local FLASH_UV_GLOWOVER = { 0.00781250, 0.50781250, 0.53515625, 0.78515625 }

local function hideFlashGlow(border)
    if border.flashSpark     then border.flashSpark:Hide()     end
    if border.flashInner     then border.flashInner:Hide()     end
    if border.flashInnerOver then border.flashInnerOver:Hide() end
    if border.flashOuter     then border.flashOuter:Hide()     end
    if border.flashOuterOver then border.flashOuterOver:Hide() end
    if border.flashAnts      then border.flashAnts:Hide()      end
    if border.flashTex       then border.flashTex:Hide()       end
    if border.flashBurst     then border.flashBurst:Hide()     end
    if border.flashStartTex  then border.flashStartTex:Hide()  end
end



local function flashSheetTexture(border, key, layer, sub, uv)
    local host = border._flashHost
    local t = border[key]
    if not t then
        t = host:CreateTexture(nil, layer, nil, sub)
        border[key] = t
    end
    t:SetParent(host); t:ClearAllPoints()
    t:SetPoint("CENTER", host, "CENTER", 0, 0)
    t:SetTexture(FLASH_SHEET)
    t:SetTexCoord(uv[1], uv[2], uv[3], uv[4])
    return t
end

local function setupFlashGlow(border, anim)
    local host = ensureAnimRect(border, anim.inset, anim.offsetX, anim.offsetY)
    border._flashHost = host


    local r, g, b, a = readColor(anim.color or ANIM_WHITE)
    local desat = not (r > 0.985 and g > 0.985 and b > 0.985)





    local spark     = flashSheetTexture(border, "flashSpark",     "BACKGROUND", 0, FLASH_UV_SPARK)
    local inner     = flashSheetTexture(border, "flashInner",     "ARTWORK",    0, FLASH_UV_GLOW)
    local innerOver = flashSheetTexture(border, "flashInnerOver", "ARTWORK",    1, FLASH_UV_GLOWOVER)
    local outer     = flashSheetTexture(border, "flashOuter",     "ARTWORK",    2, FLASH_UV_GLOW)
    local outerOver = flashSheetTexture(border, "flashOuterOver", "ARTWORK",    3, FLASH_UV_GLOWOVER)


    innerOver:ClearAllPoints(); innerOver:SetAllPoints(inner)
    outerOver:ClearAllPoints(); outerOver:SetAllPoints(outer)
    local ants = border.flashAnts
    if not ants then
        ants = host:CreateTexture(nil, "OVERLAY")
        border.flashAnts = ants
    end
    ants:SetParent(host); ants:ClearAllPoints()
    ants:SetPoint("CENTER", host, "CENTER", 0, 0)
    ants:SetTexture(FLASH_ANTS_TEX)


    local bm = animBlendMode(anim)
    for _, t in next, { spark, inner, innerOver, outer, outerOver, ants } do
        t:SetBlendMode(bm)
        t:SetDesaturated(desat); t:SetVertexColor(r, g, b, 1); t:Show()
    end
    border._flashMaxA = a

    local showIntro = not anim.procStart
    border._flashIntroElapsed = showIntro and 0 or FLASH_INTRO_DUR
    border._flashGeomW, border._flashGeomH = nil, nil
    border._flashSettled = nil
    spark:SetAlpha(0); inner:SetAlpha(0); innerOver:SetAlpha(0)
    outer:SetAlpha(showIntro and 0 or a); outerOver:SetAlpha(0)
    ants:SetAlpha(showIntro and 0 or a)
    border._flashTimer = border._flashTimer or 0
    local freq = (anim.frequency and anim.frequency > 0) and anim.frequency or nil



    border._flashPeriod = freq and (1 / freq) or 0.5
end

local function flashTick(border, anim, dt)
    local outer = border.flashOuter; if not outer then return end
    local host = border._flashHost
    local spark, inner = border.flashSpark, border.flashInner
    local innerOver, outerOver = border.flashInnerOver, border.flashOuterOver
    local ants = border.flashAnts
    local maxA = border._flashMaxA or 1


    local w = border._knownW or (host and host:GetWidth())





    if w and border._knownW then w = w - 2 * (anim.inset or 0) end



    local h = border._knownH or (host and host:GetHeight())
    if h and border._knownH then h = h - 2 * (anim.inset or 0) end
    local Fw, Fh = border._flashFw, border._flashFh
    if host and w and w > 0 and h and h > 0
        and (border._flashGeomW ~= w or border._flashGeomH ~= h) then
        border._flashGeomW, border._flashGeomH = w, h



        local sc = anim.scale or 1
        local k = 1 + (FLASH_FRAME_SCALE - 1) * sc
        Fw, Fh = w * k, h * k
        border._flashFw, border._flashFh = Fw, Fh
        border._flashSettled = nil
        if ants then ants:SetSize(Fw * 0.85, Fh * 0.85) end
    end
    if not (Fw and Fh) then return end

    local period = border._flashPeriod or 0.5
    border._flashTimer = (border._flashTimer + dt / period) % 1
    if ants then
        local f   = floor(border._flashTimer * FLASH_ANTS_FRAMES) % FLASH_ANTS_FRAMES
        local col = f % FLASH_ANTS_COLS
        local row = floor(f / FLASH_ANTS_COLS)
        local l   = col * FLASH_ANTS_FW
        local tp  = row * FLASH_ANTS_FW
        ants:SetTexCoord(l, l + FLASH_ANTS_FW, tp, tp + FLASH_ANTS_FW)
    end
    local ie = (border._flashIntroElapsed or FLASH_INTRO_DUR) + dt
    if ie < FLASH_INTRO_DUR then
        border._flashIntroElapsed = ie
        border._flashSettled = nil



        local k = ie / FLASH_INTRO_DUR



        local kg = min(k / 0.6, 1)

        local outerK = 2 - kg
        outer:SetSize(Fw * outerK, Fh * outerK)
        outer:SetAlpha(maxA)
        if outerOver then outerOver:SetAlpha(maxA * (1 - kg)) end
        if inner then
            local innerK = 0.5 + 0.5 * kg
            inner:SetSize(Fw * innerK, Fh * innerK)

            local ia = k < 0.6 and 1 or (1 - (k - 0.6) / 0.4)
            inner:SetAlpha(maxA * ia)
        end
        if innerOver then innerOver:SetAlpha(maxA * (1 - kg)) end


        if spark then
            local sK, sA
            if k < 0.4 then
                local ks = k / 0.4
                sK, sA = 1 + 0.5 * ks, ks
            elseif k < 0.8 then
                local ks = (k - 0.4) / 0.4
                sK, sA = 1.5 - 0.5 * ks, 1 - ks
            else
                sK, sA = 1, 0
            end
            spark:SetSize(Fw * sK, Fh * sK)
            spark:SetAlpha(maxA * sA)
        end

        if ants then ants:SetAlpha(k < 0.6 and 0 or maxA * ((k - 0.6) / 0.4)) end
        return
    end

    border._flashIntroElapsed = FLASH_INTRO_DUR
    if not border._flashSettled then
        border._flashSettled = true
        outer:SetSize(Fw, Fh)
        outer:SetAlpha(maxA)
        if outerOver then outerOver:SetAlpha(0) end
        if spark then spark:SetAlpha(0) end
        if inner then inner:SetAlpha(0) end
        if innerOver then innerOver:SetAlpha(0) end
        if ants then ants:SetAlpha(maxA) end
    end
end



local FLASH_ANTS_ROWS = 5
local FLASH_ANTS_PX   = 48



local function playAlphaOnceInOut(region, peak, rise, fall, groups)
    local ag = region:CreateAnimationGroup()
    ag:SetToFinalAlpha(true)
    local up = ag:CreateAnimation("Alpha")
    up:SetFromAlpha(0); up:SetToAlpha(peak)
    up:SetDuration(rise); up:SetOrder(1)
    local down = ag:CreateAnimation("Alpha")
    down:SetFromAlpha(peak); down:SetToAlpha(0)
    down:SetDuration(fall); down:SetOrder(2)
    ag:Play()
    groups[#groups + 1] = ag
    return ag
end












local function buildFlashAnims(border, anim)
    local outer, ants, host = border.flashOuter, border.flashAnts, border._flashHost
    if not (outer and ants and host) then return false end
    local w, h = border._knownW, border._knownH
    if not (w and h) then return false end
    w = w - 2 * (anim.inset or 0)
    h = h - 2 * (anim.inset or 0)
    if w <= 0 or h <= 0 then return false end

    local sc = anim.scale or 1
    local k = 1 + (FLASH_FRAME_SCALE - 1) * sc
    local Fw, Fh = w * k, h * k
    border._flashFw, border._flashFh = Fw, Fh
    border._flashGeomW, border._flashGeomH = w, h
    border._flashSettled = true
    local maxA = border._flashMaxA or 1
    local spark, inner = border.flashSpark, border.flashInner
    local innerOver, outerOver = border.flashInnerOver, border.flashOuterOver

    outer:SetSize(Fw, Fh)
    if outerOver then outerOver:ClearAllPoints(); outerOver:SetAllPoints(outer) end
    if inner then inner:SetSize(Fw, Fh) end
    if innerOver then innerOver:ClearAllPoints(); innerOver:SetAllPoints(inner) end
    if spark then spark:SetSize(Fw * 1.5, Fh * 1.5) end
    ants:SetSize(Fw * 0.85, Fh * 0.85)
    local groups = border._declAnims or {}
    playFlipBook(ants, FLASH_ANTS_ROWS, FLASH_ANTS_COLS, FLASH_ANTS_FRAMES,
                 FLASH_ANTS_PX, FLASH_ANTS_PX, border._flashPeriod or 0.5, groups)
    local showIntro = not anim.procStart
    if showIntro then
        local d = FLASH_INTRO_DUR


        outer:SetAlpha(0)
        playAlphaOnce(outer, 0, maxA, 0, d * 0.6, groups)
        if outerOver then outerOver:SetAlpha(0) end
        if inner then
            inner:SetAlpha(0)
            playAlphaOnceInOut(inner, maxA, d * 0.6, d * 0.4, groups)
        end
        if innerOver then innerOver:SetAlpha(0) end
        if spark then
            spark:SetAlpha(0)
            playAlphaOnceInOut(spark, maxA, d * 0.4, d * 0.4, groups)
        end
        ants:SetAlpha(0)
        playAlphaOnce(ants, 0, maxA, d * 0.6, d * 0.4, groups)
    else
        outer:SetAlpha(maxA)
        ants:SetAlpha(maxA)
        if outerOver then outerOver:SetAlpha(0) end
        if inner then inner:SetAlpha(0) end
        if innerOver then innerOver:SetAlpha(0) end
        if spark then spark:SetAlpha(0) end
    end
    border._declAnims = groups
    return true
end






























local MARCH_SPEED = 1.25

local function hideMarchingAnts(border)
    if border.antsFrame then border.antsFrame:Hide() end
end

local warnedAntsBuild = false

local function buildMarchingAnts(border, anim)
    if not MarchingAnts_CreateAsChildOf then return false end
    local host = ensureAnimRect(border, anim.inset, anim.offsetX, anim.offsetY)

    local f = border.antsFrame
    if not f then



        local ok, made = pcall(MarchingAnts_CreateAsChildOf, host, "MarchingAntsTemplate", "dfAnts")
        if not ok or not made then



            if not warnedAntsBuild then
                warnedAntsBuild = true
                if DF.DebugWarn then
                    DF:DebugWarn("AURACONTAINER",
                        "MarchingAnts create failed on a %s host, effect will not render: %s",
                        border._secretRect and "container-button" or "DF-owned",
                        tostring(made))
                end
            end
            return false
        end
        border.antsFrame = made
        f = made
    end
    f:SetParent(host)
    f:ClearAllPoints()
    f:SetAllPoints(host)

    local th = math.max(1, anim.thickness or 2)
    pcall(f.SetLineThickness, f, th, th)




    pcall(f.SetupAssets, f)

    local r, g, b, a = readColor(anim.color or ANIM_GOLD)
    if CreateColor then pcall(f.SetColor, f, CreateColor(r, g, b, a)) end




    local freq = anim.frequency
    if freq == nil then freq = 1 end
    pcall(f.SetSpeed, f, freq * MARCH_SPEED)

    f:Show()



    if f.MarchingAnim then pcall(f.MarchingAnim.Play, f.MarchingAnim) end




    local groups = border._declAnims or {}
    if f.MarchingAnim then groups[#groups + 1] = f.MarchingAnim end
    border._declAnims = groups
    return true
end






local function tickPeriod(anim, default)
    local f = anim.frequency
    if not f or f == 0 then return default end
    return 1 / f
end






local customTicks = {}



customTicks.BLINK = function(border, anim, elapsed)
    local o = border.animOverlay; if not o then return end
    local period = tickPeriod(anim, 1)
    local on = ((elapsed % period) / period) < 0.5 and 1 or 0
    if o.top    then o.top:SetAlpha(on)    end
    if o.right  then o.right:SetAlpha(on)  end
    if o.bottom then o.bottom:SetAlpha(on) end
    if o.left   then o.left:SetAlpha(on)   end
end





local function buildBlinkAnims(border, anim)
    local o = border.animOverlay
    if not o then return false end
    local period = tickPeriod(anim, 1)
    if not period or period <= 0 then return false end
    local groups = border._declAnims or {}
    local half = period * 0.5
    local n = 0
    for _, e in ipairs({ o.top, o.right, o.bottom, o.left }) do
        if e then playStrobe(e, 1, 0, half, groups); n = n + 1 end
    end
    if n == 0 then return false end
    border._declAnims = groups
    return true
end












local function buildPulsateAnims(border, anim)
    local rawFreq = (anim.frequency and anim.frequency > 0) and anim.frequency or 1

    local half = (2 / rawFreq) * 0.5
    local groups = border._declAnims or {}
    local n = 0
    local function add(region)
        if region then playFade(region, 0.05, 1, half, groups); n = n + 1 end
    end
    add(border.top); add(border.bottom); add(border.left); add(border.right)

    if border.texPieces then
        for _, p in pairs(border.texPieces) do add(p) end
    end
    if border.bd then add(border.bd) end
    if n == 0 then return false end
    border._declAnims = groups
    return true
end









local function applyCornersOnly(border, anim)
    local co = ensureCornerOverlays(border)
    local th = anim.thickness or 2
    if th < 1 then th = 1 end
    local length = anim.cornerLength
    if not length or length <= 0 then length = 8 end
    local rect = ensureAnimRect(border, anim.inset, anim.offsetX, anim.offsetY)

    local r, g, b, a = readColor(anim.color or ANIM_GOLD)
    local function paint(e)
        e:SetColorTexture(r, g, b, a)
        e:SetAlpha(1)
        e:Show()
    end



    co.tlh:ClearAllPoints()
    co.tlh:SetPoint("BOTTOMLEFT", rect, "TOPLEFT", -th, 0)
    co.tlh:SetSize(length + th, th)
    paint(co.tlh)
    co.tlv:ClearAllPoints()
    co.tlv:SetPoint("TOPRIGHT",  rect, "TOPLEFT", 0,  th)
    co.tlv:SetSize(th, length + th)
    paint(co.tlv)

    co.trh:ClearAllPoints()
    co.trh:SetPoint("BOTTOMRIGHT", rect, "TOPRIGHT", th, 0)
    co.trh:SetSize(length + th, th)
    paint(co.trh)
    co.trv:ClearAllPoints()
    co.trv:SetPoint("TOPLEFT",  rect, "TOPRIGHT", 0,  th)
    co.trv:SetSize(th, length + th)
    paint(co.trv)

    co.blh:ClearAllPoints()
    co.blh:SetPoint("TOPLEFT", rect, "BOTTOMLEFT", -th, 0)
    co.blh:SetSize(length + th, th)
    paint(co.blh)
    co.blv:ClearAllPoints()
    co.blv:SetPoint("BOTTOMRIGHT",  rect, "BOTTOMLEFT", 0, -th)
    co.blv:SetSize(th, length + th)
    paint(co.blv)

    co.brh:ClearAllPoints()
    co.brh:SetPoint("TOPRIGHT", rect, "BOTTOMRIGHT", th, 0)
    co.brh:SetSize(length + th, th)
    paint(co.brh)
    co.brv:ClearAllPoints()
    co.brv:SetPoint("BOTTOMLEFT",  rect, "BOTTOMRIGHT", 0, -th)
    co.brv:SetSize(th, length + th)
    paint(co.brv)
end




function Border:StopAnimation(border)
    if not border then return end















    if not border._animEver then
        border.activeAnimation = nil
        border._animHash = nil
        return
    end
    unregisterAnimTick(border)


    stopDeclAnims(border)




    hideAnimOverlay(border)
    hideCornerOverlays(border)
    hideOrbitParticles(border)
    hideDashPool(border)
    hidePixelParticles(border)
    hideProcGlow(border)
    hideFlashGlow(border)
    hideMarchingAnts(border)
    if border.cornerExtras then
        for _, e in ipairs(border.cornerExtras) do e:Hide() end
        border.cornerExtras = nil
    end
    border.cornersOnlyActive = nil
    resetEdgeAlphas(border)















    if border.activeAnimation == "DF_PULSATE" and border.SetAlpha then










        if border.dfOORActive and border.dfOORAlpha and border.SetAlphaFromBoolean then
            border:SetAlphaFromBoolean(border.dfOORInRange, 1, border.dfOORAlpha)
        else
            border:SetAlpha(1)
        end
    end
    border.activeAnimation = nil
    border._animHash = nil
end









local function animSpecHash(anim)
    if not anim then return "nil" end
    local c = anim.color
    local cr = (c and (c.r or c[1])) or "_"
    local cg = (c and (c.g or c[2])) or "_"
    local cb = (c and (c.b or c[3])) or "_"
    local ca = (c and (c.a or c[4])) or "_"
    return table.concat({
        tostring(anim.type),
        tostring(anim.frequency), tostring(anim.particles),
        tostring(anim.length),    tostring(anim.thickness),
        tostring(anim.scale),
        tostring(anim.inset),     tostring(anim.offsetX), tostring(anim.offsetY),
        tostring(anim.mask),
        tostring(anim.sidesAxis), tostring(anim.cornerLength),
        tostring(anim.procStart),




        tostring(anim.blendMode),
        tostring(cr), tostring(cg), tostring(cb), tostring(ca),
    }, "|")
end




local DRIVER_ANIMS = { DF_DASH = true, DF_PULSATE = true, BLINK = true, DF_ORBIT = true, DF_PROC = true, DF_FLASH = true, DF_PIXEL = true }

function Border:StartAnimation(border, spec)
    if not border or not spec or not spec.animation then
        self:StopAnimation(border); return
    end
    local anim = spec.animation
    if not anim.type or anim.type == "NONE" then
        self:StopAnimation(border); return
    end






    local newHash = animSpecHash(anim)











    if border._animHash == newHash then
        if not DRIVER_ANIMS[border.activeAnimation] or animRegistry[border] or border._declAnims then
            return
        end
    end






    border._animBlend = animBlendMode(anim)











    if anim.type == "DF_PULSATE" and border.activeAnimation == "DF_PULSATE" then





        if not (border._secretRect and border._declAnims) then
            local rawFreq = (anim.frequency and anim.frequency > 0) and anim.frequency or 1
            border._dfPulsatePeriod = 2 / rawFreq
        end
        border._animHash = newHash
        return
    end





    self:StopAnimation(border)
    border._animHash = newHash


    border._animEver = true



    local tick = customTicks[anim.type]
    if tick then
        setupAnimOverlay(border, anim)

        if border._secretRect and anim.type == "BLINK" and buildBlinkAnims(border, anim) then
            border.activeAnimation = anim.type
            return
        end
        registerAnimTick(border, function(b, el)
            tick(b, anim, el)
        end)
        border.activeAnimation = anim.type
        return
    end









    if anim.type == "MARCHING_ANTS" then
        if buildMarchingAnts(border, anim) then
            border.activeAnimation = anim.type
        end
        return
    end





    if anim.type == "DF_ORBIT" then
        setupOrbitParticles(border, anim)







        if border._secretRect and buildOrbitAnims(border, anim) then
            border.activeAnimation = anim.type
            return
        end
        registerAnimTick(border, function(b, el, dt)
            orbitTick(b, anim, dt)
        end)
        border.activeAnimation = anim.type
        return
    end




    if anim.type == "DF_DASH" then
        local r, g, b, a = readColor(anim.color or ANIM_GOLD)
        border._dfDashTh = math.max(1, anim.thickness or 2)
        border._dfDashInset = anim.inset or 0
        border._dfDashR, border._dfDashG, border._dfDashB, border._dfDashA = r, g, b, a
        local rawFreq = anim.frequency or 0
        local marchSpeed = (rawFreq and rawFreq > 0) and (rawFreq * DF_DASH_SPEED) or 0



        if border._secretRect and marchSpeed > 0
            and buildDashAnims(border, anim, border._dfDashTh, border._dfDashInset,
                               r, g, b, a, marchSpeed) then
            border.activeAnimation = anim.type
            return
        end
        if marchSpeed > 0 then



            registerAnimTick(border, function(border, el)
                border._dfDashElapsed = el
                local offset = (el * marchSpeed) % DF_DASH_PATTERN
                drawDashes(border, offset, border._dfDashTh, border._dfDashInset,
                    border._dfDashR, border._dfDashG, border._dfDashB, border._dfDashA)
            end, border._dfDashElapsed or 0)
        else
            drawDashes(border, 0, border._dfDashTh, border._dfDashInset, r, g, b, a)
        end
        border.activeAnimation = anim.type
        return
    end



    if anim.type == "DF_PIXEL" then
        setupPixelParticles(border, anim)
        if border._secretRect and buildPixelAnims(border, anim) then



            if border.pixelTex then
                for _, t in ipairs(border.pixelTex) do t:Hide() end
            end
            border.activeAnimation = anim.type
            return
        end
        registerAnimTick(border, function(b, el, dt)
            pixelTick(b, anim, dt)
        end)
        border.activeAnimation = anim.type
        return
    end



    if anim.type == "DF_PROC" then
        setupProcGlow(border, anim)
        if border._secretRect and buildProcAnims(border, anim) then
            border.activeAnimation = anim.type
            return
        end
        registerAnimTick(border, function(b, el, dt)
            procTick(b, anim, dt)
        end)
        border.activeAnimation = anim.type
        return
    end



    if anim.type == "DF_FLASH" then
        setupFlashGlow(border, anim)
        if border._secretRect and buildFlashAnims(border, anim) then
            border.activeAnimation = anim.type
            return
        end
        registerAnimTick(border, function(b, el, dt)
            flashTick(b, anim, dt)
        end)
        border.activeAnimation = anim.type
        return
    end








    if anim.type == "DF_PULSATE" then








        local rawFreq = (anim.frequency and anim.frequency > 0) and anim.frequency or 1



        border._dfPulsatePeriod = 2 / rawFreq
        if border._secretRect and buildPulsateAnims(border, anim) then
            border.activeAnimation = anim.type
            return
        end











        registerAnimTick(border, function(border, el, dt)
            local p = border._dfPulsatePeriod or 2
            local ph = ((border._dfPulsatePhase or 0) + dt / p) % 1
            border._dfPulsatePhase = ph
            local wave = (1 - math.cos(ph * 2 * math.pi)) * 0.5








            local pulse = 0.05 + 0.95 * wave
            local oor = border.dfOORAlpha
            if border.dfOORActive and oor and border.SetAlphaFromBoolean then
                border:SetAlphaFromBoolean(border.dfOORInRange, pulse, pulse * oor)
            else
                border:SetAlpha(pulse)
            end
        end)
        border.activeAnimation = anim.type
        return
    end



    if anim.type == "CORNERS_ONLY" then
        applyCornersOnly(border, anim)
        border.activeAnimation = anim.type
    end
end




















local TEX_CS, TEX_CE = 0.0625, 0.9375


local TEX_PIECE_UVS = {
    tl     = { 0.5078125, TEX_CS, 0.5078125, TEX_CE, 0.6171875, TEX_CS, 0.6171875, TEX_CE },
    tr     = { 0.6328125, TEX_CS, 0.6328125, TEX_CE, 0.7421875, TEX_CS, 0.7421875, TEX_CE },
    bl     = { 0.7578125, TEX_CS, 0.7578125, TEX_CE, 0.8671875, TEX_CS, 0.8671875, TEX_CE },
    br     = { 0.8828125, TEX_CS, 0.8828125, TEX_CE, 0.9921875, TEX_CS, 0.9921875, TEX_CE },
    top    = { 0.2578125, TEX_CE, 0.3671875, TEX_CE, 0.2578125, TEX_CS, 0.3671875, TEX_CS },
    bottom = { 0.3828125, TEX_CE, 0.4921875, TEX_CE, 0.3828125, TEX_CS, 0.4921875, TEX_CS },
    left   = { 0.0078125, TEX_CS, 0.0078125, TEX_CE, 0.1171875, TEX_CS, 0.1171875, TEX_CE },
    right  = { 0.1328125, TEX_CS, 0.1328125, TEX_CE, 0.2421875, TEX_CS, 0.2421875, TEX_CE },
}

local function ensureTexPieces(border)
    if border.texPieces then return border.texPieces end
    local p = {}
    for key in pairs(TEX_PIECE_UVS) do
        local t = border:CreateTexture(nil, border._layer or "BORDER")



        if t.SetTexelSnappingBias then t:SetTexelSnappingBias(0) end
        if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(false) end
        p[key] = t
    end
    border.texPieces = p
    return p
end

local function hideTexPieces(border)
    if not border.texPieces then return end
    for _, t in pairs(border.texPieces) do t:Hide() end
end


local function applyTexPieces(border, edgeFile, size, inset, cr, cg, cb, ca)
    local p = ensureTexPieces(border)

    p.tl:ClearAllPoints(); p.tl:SetPoint("TOPLEFT",     border, "TOPLEFT",      inset, -inset); p.tl:SetSize(size, size)
    p.tr:ClearAllPoints(); p.tr:SetPoint("TOPRIGHT",    border, "TOPRIGHT",    -inset, -inset); p.tr:SetSize(size, size)
    p.bl:ClearAllPoints(); p.bl:SetPoint("BOTTOMLEFT",  border, "BOTTOMLEFT",   inset,  inset); p.bl:SetSize(size, size)
    p.br:ClearAllPoints(); p.br:SetPoint("BOTTOMRIGHT", border, "BOTTOMRIGHT", -inset,  inset); p.br:SetSize(size, size)


    p.top:ClearAllPoints();    p.top:SetPoint("TOPLEFT", p.tl, "TOPRIGHT");        p.top:SetPoint("BOTTOMRIGHT", p.tr, "BOTTOMLEFT")
    p.bottom:ClearAllPoints(); p.bottom:SetPoint("BOTTOMLEFT", p.bl, "BOTTOMRIGHT"); p.bottom:SetPoint("TOPRIGHT", p.br, "TOPLEFT")
    p.left:ClearAllPoints();   p.left:SetPoint("TOPLEFT", p.tl, "BOTTOMLEFT");     p.left:SetPoint("BOTTOMRIGHT", p.bl, "TOPRIGHT")
    p.right:ClearAllPoints();  p.right:SetPoint("TOPRIGHT", p.tr, "BOTTOMRIGHT");  p.right:SetPoint("BOTTOMLEFT", p.br, "TOPLEFT")
    for key, t in pairs(p) do
        t:SetTexture(edgeFile)
        local uv = TEX_PIECE_UVS[key]
        t:SetTexCoord(uv[1], uv[2], uv[3], uv[4], uv[5], uv[6], uv[7], uv[8])
        t:SetVertexColor(cr, cg, cb, ca)
        t:Show()
    end
end

























































function Border:SnapThickness(value, pixelPerfect, renderScale)
    if not pixelPerfect or not DF.PixelPerfectThickness then return value end
    local s = tonumber(renderScale) or 1
    if s > 0 and s ~= 1 then
        return DF:PixelPerfectThickness(value * s) / s
    end
    return DF:PixelPerfectThickness(value)
end

function Border:Apply(border, spec)
    if not border then return end
    spec = spec or {}






    border._knownW = spec.knownWidth
    border._knownH = spec.knownHeight
    local edges = { border.top, border.bottom, border.left, border.right }




    local offsetX = spec.offsetX or 0
    local offsetY = spec.offsetY or 0
    if border.anchorTo then
        border:ClearAllPoints()
        border:SetPoint("TOPLEFT",     border.anchorTo, "TOPLEFT",     offsetX, offsetY)
        border:SetPoint("BOTTOMRIGHT", border.anchorTo, "BOTTOMRIGHT", offsetX, offsetY)
    end



    if spec.enabled == false then
        for _, e in ipairs(edges) do if e then e:Hide() end end
        if border.bd then border.bd:Hide() end
        hideTexPieces(border)
        border.activeTexture = nil



        self:StopAnimation(border)








        if border.shadow then border.shadow:Hide() end
        return
    end

    local size = spec.size or 1
    local inset = spec.inset or 0
    if spec.pixelPerfect and DF.PixelPerfect then
        local rs = tonumber(spec.renderScale) or 1
        size = self:SnapThickness(size, true, rs)
        if inset ~= 0 then
            if rs > 0 and rs ~= 1 then
                inset = DF:PixelPerfect(inset * rs) / rs
            else
                inset = DF:PixelPerfect(inset)
            end
        end
    end
    local cr, cg, cb, ca = readColor(spec.color)





    local style = spec.style or "SOLID"
    local texture = spec.texture
    local edgeFile = (style == "TEXTURE" and texture and texture ~= "" and texture ~= "SOLID" and DF.GetBorderTexturePath)
        and DF:GetBorderTexturePath(texture) or nil

    if not edgeFile then


        border.activeTexture = nil
        if border.bd then border.bd:Hide() end
        hideTexPieces(border)






        border.top:ClearAllPoints()
        border.top:SetPoint("TOPLEFT", inset, -inset)
        border.top:SetPoint("TOPRIGHT", -inset, -inset)
        border.top:SetHeight(size)

        border.bottom:ClearAllPoints()
        border.bottom:SetPoint("BOTTOMLEFT", inset, inset)
        border.bottom:SetPoint("BOTTOMRIGHT", -inset, inset)
        border.bottom:SetHeight(size)

        border.left:ClearAllPoints()
        border.left:SetPoint("TOPLEFT", inset, -inset - size)
        border.left:SetPoint("BOTTOMLEFT", inset, inset + size)
        border.left:SetWidth(size)

        border.right:ClearAllPoints()
        border.right:SetPoint("TOPRIGHT", -inset, -inset - size)
        border.right:SetPoint("BOTTOMRIGHT", -inset, inset + size)
        border.right:SetWidth(size)

        local blendMode = spec.blendMode or "BLEND"


        border._blendMode = blendMode
        local gradient = spec.gradient
        if style == "GRADIENT" and gradient and CreateColor then



            local sr, sg, sb, sa = readColor(gradient.startColor)
            local er, eg, eb, ea = readColor(gradient.endColor)
            local startMixin = CreateColor(sr, sg, sb, sa)
            local endMixin   = CreateColor(er, eg, eb, ea)
            local direction  = gradient.direction or "HORIZONTAL"









            local solidStart = CreateColor(sr, sg, sb, sa)
            local solidEnd   = CreateColor(er, eg, eb, ea)

            for _, e in ipairs(edges) do
                e:SetColorTexture(1, 1, 1, 1)
            end








            border._gradientPainted = true

            if direction == "HORIZONTAL" then


                border.top:SetGradient(   "HORIZONTAL", startMixin, endMixin)
                border.bottom:SetGradient("HORIZONTAL", startMixin, endMixin)
                border.left:SetGradient(  "HORIZONTAL", solidStart, solidStart)
                border.right:SetGradient( "HORIZONTAL", solidEnd,   solidEnd)
            else




                border.top:SetGradient(   "VERTICAL",   solidStart, solidStart)
                border.bottom:SetGradient("VERTICAL",   solidEnd,   solidEnd)
                border.left:SetGradient(  "VERTICAL",   endMixin,   startMixin)
                border.right:SetGradient( "VERTICAL",   endMixin,   startMixin)
            end
            for _, e in ipairs(edges) do
                e:SetBlendMode(blendMode)
                e:Show()
            end
        else










            if (not border._solidOnly or border._gradientPainted) and CreateColor then








                local clear = (issecretvalue(cr) or issecretvalue(cg) or issecretvalue(cb) or issecretvalue(ca))
                    and CreateColor(1, 1, 1, 1) or CreateColor(cr, cg, cb, ca)
                for _, e in ipairs(edges) do
                    if e.SetGradient then e:SetGradient("HORIZONTAL", clear, clear) end
                end
                border._gradientPainted = nil
            end
            for _, e in ipairs(edges) do
                e:SetColorTexture(cr, cg, cb, ca)
                e:SetBlendMode(blendMode)
                e:Show()
            end
        end




        if size <= 0 then
            for _, e in ipairs(edges) do if e then e:Hide() end end
        end
    else


















        for _, e in ipairs(edges) do if e then e:Hide() end end



        if size <= 0 then
            if border.bd then border.bd:Hide() end
            hideTexPieces(border)
            border.activeTexture = nil
        elseif border._secretRect then
            if border.bd then border.bd:Hide() end
            applyTexPieces(border, edgeFile, size, inset, cr, cg, cb, ca)
            border.activeTexture = texture
        else
            hideTexPieces(border)
            if not border.bd then
                border.bd = CreateFrame("Frame", nil, border, "BackdropTemplate")
            end
            local bd = border.bd


            bd:ClearAllPoints()
            bd:SetPoint("TOPLEFT", border, "TOPLEFT", inset, -inset)
            bd:SetPoint("BOTTOMRIGHT", border, "BOTTOMRIGHT", -inset, inset)
            bd:SetBackdrop({ edgeFile = edgeFile, edgeSize = size })
            bd:SetBackdropBorderColor(cr, cg, cb, ca)
            bd:Show()
            border.activeTexture = texture
        end
    end













    local shadow = spec.shadow
    if shadow and shadow.enabled then
        local sf = border.shadow
        if not sf then
            sf = CreateFrame("Frame", nil, border:GetParent() or border)
            sf.top    = sf:CreateTexture(nil, "BACKGROUND")
            sf.bottom = sf:CreateTexture(nil, "BACKGROUND")
            sf.left   = sf:CreateTexture(nil, "BACKGROUND")
            sf.right  = sf:CreateTexture(nil, "BACKGROUND")
            border.shadow = sf
        end




        sf:SetFrameLevel(border:GetFrameLevel())

        local shadowSize = shadow.size or 1
        local shadowOX   = shadow.offsetX or 0
        local shadowOY   = shadow.offsetY or 0
        if spec.pixelPerfect then
            shadowSize = self:SnapThickness(shadowSize, true, spec.renderScale)
        end
        local shr, shg, shb, sha = readColor(shadow.color)


        sf:ClearAllPoints()
        sf:SetPoint("TOPLEFT",     border, "TOPLEFT",     shadowOX, shadowOY)
        sf:SetPoint("BOTTOMRIGHT", border, "BOTTOMRIGHT", shadowOX, shadowOY)


        sf.top:ClearAllPoints()
        sf.top:SetPoint("TOPLEFT",  0, 0)
        sf.top:SetPoint("TOPRIGHT", 0, 0)
        sf.top:SetHeight(shadowSize)
        sf.top:SetColorTexture(shr, shg, shb, sha)

        sf.bottom:ClearAllPoints()
        sf.bottom:SetPoint("BOTTOMLEFT",  0, 0)
        sf.bottom:SetPoint("BOTTOMRIGHT", 0, 0)
        sf.bottom:SetHeight(shadowSize)
        sf.bottom:SetColorTexture(shr, shg, shb, sha)

        sf.left:ClearAllPoints()
        sf.left:SetPoint("TOPLEFT",    0, -shadowSize)
        sf.left:SetPoint("BOTTOMLEFT", 0,  shadowSize)
        sf.left:SetWidth(shadowSize)
        sf.left:SetColorTexture(shr, shg, shb, sha)

        sf.right:ClearAllPoints()
        sf.right:SetPoint("TOPRIGHT",    0, -shadowSize)
        sf.right:SetPoint("BOTTOMRIGHT", 0,  shadowSize)
        sf.right:SetWidth(shadowSize)
        sf.right:SetColorTexture(shr, shg, shb, sha)

        sf:Show()
    elseif border.shadow then
        border.shadow:Hide()
    end





    if spec.animation then
        self:StartAnimation(border, spec)
    else
        self:StopAnimation(border)
    end
end
