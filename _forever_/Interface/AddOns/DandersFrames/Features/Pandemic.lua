local addonName, DF = ...














































local tconcat = table.concat

DF.Pandemic = DF.Pandemic or {}
local Pandemic = DF.Pandemic



local MODES = { BORDER = true, TINT = true }




Pandemic.DEFAULT_MODE = "BORDER"




function Pandemic:Key(prefix, suffix)
    if prefix and prefix ~= "" then return prefix .. "Pandemic" .. suffix end
    return "pandemic" .. suffix
end
local function get(cfg, prefix, suffix)
    if not cfg then return nil end
    return cfg[Pandemic:Key(prefix, suffix)]
end





function Pandemic:BorderPrefix(prefix) return self:Key(prefix, "") end



local function readColor(c, dr, dg, db, da)
    if type(c) ~= "table" then return dr or 1, dg or 1, db or 1, da or 1 end
    return c[1] or c.r or dr or 1, c[2] or c.g or dg or 1,
           c[3] or c.b or db or 1, c[4] or c.a or da or 1
end
local function colorSig(c)
    if type(c) ~= "table" then return "" end
    local r, g, b, a = readColor(c)
    return tconcat({ tostring(r), tostring(g), tostring(b), tostring(a) }, ",")
end




function Pandemic:IsSupported()
    local AC = DF.AuraContainer
    return (AC and AC.HasPandemic and AC.HasPandemic()) and true or false
end




















local function learnedStore(create)
    local db = _G.DandersFramesDB_v2
    if not db then return nil end
    local iface = select(4, GetBuildInfo())
    local store = db.pandemicWindows
    if store and store._iface ~= iface then
        store = nil
        db.pandemicWindows = nil
    end
    if not store and create then
        store = { _iface = iface }
        db.pandemicWindows = store
    end
    return store
end
















function Pandemic:SpellWindowState(id)
    id = tonumber(id)
    if not id then return nil end
    local seeded = DF.PandemicWindows and DF.PandemicWindows[id]
    local store = learnedStore(false)
    local learned = store and store[id]
    if learned == true or seeded == true then return true end
    if learned == false or seeded == false then return false end
    return nil
end
























local function sampleUnit(unit)
    local C = C_UnitAuras
    local okIDs, ids = pcall(C.GetUnitAuraInstanceIDs, unit, "HELPFUL")
    if not okIDs or type(ids) ~= "table" then return 0 end

    local store = learnedStore(true)
    if not store then return 0 end
    local learnedCount = 0

    for i = 1, #ids do
        local instID = ids[i]
        local okD, data = pcall(C.GetAuraDataByAuraInstanceID, unit, instID)



        local dataSecret = issecretvalue and issecretvalue(data) or false
        if okD and not dataSecret and type(data) == "table" then
            local sid = data.spellId
            local sidSecret = issecretvalue and issecretvalue(sid) or false
            if not sidSecret and type(sid) == "number" and store[sid] == nil then
                local okE, ext = pcall(C.GetRefreshExtendedDuration, unit, instID)
                local extSecret = issecretvalue and issecretvalue(ext) or false
                if okE and not extSecret then
                    if ext == nil then



                        local src = data.sourceUnit
                        local srcSecret = issecretvalue and issecretvalue(src) or false
                        if not srcSecret and src == "player" then
                            store[sid] = false
                            learnedCount = learnedCount + 1
                        end
                    elseif C.GetRefreshCarryOverDuration then











                        local okC, carry = pcall(C.GetRefreshCarryOverDuration, unit, instID)
                        local carrySecret = issecretvalue and issecretvalue(carry) or false
                        if okC and not carrySecret and type(carry) == "number" and carry > 0 then
                            store[sid] = true
                            learnedCount = learnedCount + 1
                        end

                    else

                        local okB, base = pcall(C.GetAuraBaseDuration, unit, instID)
                        local baseSecret = issecretvalue and issecretvalue(base) or false
                        if okB and not baseSecret and type(base) == "number"
                            and type(ext) == "number" and (ext - base) > 0 then
                            store[sid] = true
                            learnedCount = learnedCount + 1
                        end

                    end
                end
            end
        end
    end
    return learnedCount
end







function Pandemic:SampleUnits(...)
    if not (C_UnitAuras and C_UnitAuras.GetUnitAuraInstanceIDs
        and C_UnitAuras.GetRefreshExtendedDuration and C_UnitAuras.GetAuraBaseDuration
        and C_UnitAuras.GetAuraDataByAuraInstanceID) then return 0 end
    local total = 0
    for i = 1, select("#", ...) do
        local unit = select(i, ...)
        if type(unit) == "string" and UnitExists(unit) then
            total = total + sampleUnit(unit)
        end
    end
    return total
end










function Pandemic:MayHaveWindow(ids)
    if type(ids) ~= "table" then return true end
    local sawAny = false
    for k, v in pairs(ids) do
        local id = (type(v) == "number") and v or (type(k) == "number" and k or nil)
        if id then
            sawAny = true
            if self:SpellWindowState(id) ~= false then return true end
        end
    end
    return not sawAny
end




function Pandemic:Mode(cfg, prefix)
    if not self:IsSupported() then return nil end
    if not get(cfg, prefix, "Enabled") then return nil end
    local m = get(cfg, prefix, "Mode")
    if m == nil then return self.DEFAULT_MODE end
    if MODES[m] then return m end
    return nil
end






























function Pandemic:Flash(cfg, prefix)
    if not get(cfg, prefix, "Flash") then return nil end



    local s = tonumber(get(cfg, prefix, "FlashSpeed")) or 1
    if s < 0.2 then s = 0.2 elseif s > 3 then s = 3 end
    return s
end











local ANIM_KEYS = {
    "BorderAnimationType", "BorderAnimationColor", "BorderAnimationFrequency",
    "BorderAnimationParticles", "BorderAnimationLength", "BorderAnimationThickness",
    "BorderAnimationScale", "BorderAnimationInset", "BorderAnimationOffsetX",
    "BorderAnimationOffsetY", "BorderAnimationMask", "BorderAnimationSidesAxis",
    "BorderAnimationCornerLength", "BorderAnimationProcStart",
}
local animParts = {}





local function animStructTok(cfg, bp)
    local t = cfg and cfg[bp .. "BorderAnimationType"]
    if not t or t == "NONE" then return "" end
    local parts = animParts
    wipe(parts)
    for i = 1, #ANIM_KEYS do
        local v = cfg[bp .. ANIM_KEYS[i]]
        parts[i] = (type(v) == "table") and colorSig(v) or tostring(v)
    end
    return "|A" .. tconcat(parts, ",")
end

function Pandemic:StructSig(cfg, prefix)
    local mode = self:Mode(cfg, prefix)
    if not mode then return "" end






    local anim = (mode == "BORDER") and animStructTok(cfg, self:BorderPrefix(prefix)) or ""
    return mode .. ":F" .. tostring(self:Flash(cfg, prefix)) .. anim
end




local BORDER_KEYS = {
    "BorderStyle", "BorderTexture", "BorderSize", "BorderInset",
    "BorderOffsetX", "BorderOffsetY", "BorderBlendMode",
    "BorderGradientDirection",
    "BorderShadowEnabled", "BorderShadowSize", "BorderShadowOffsetX", "BorderShadowOffsetY",
    "BorderColorSource",
}
local BORDER_COLOR_KEYS = {
    "BorderColor", "BorderGradientStartColor", "BorderGradientEndColor", "BorderShadowColor",
}



local sigParts = {}





function Pandemic:CoSig(cfg, prefix)
    local mode = self:Mode(cfg, prefix)
    if not mode then return "" end
    local parts = sigParts
    wipe(parts)
    parts[1] = mode
    if mode == "TINT" then
        parts[2] = colorSig(get(cfg, prefix, "TintColor"))
        parts[3] = tostring(tonumber(get(cfg, prefix, "TintAlpha")) or 1)
        parts[4] = tostring(tonumber(get(cfg, prefix, "TintInset")) or 0)
    else
        local bp = self:BorderPrefix(prefix)
        for _, k in ipairs(BORDER_KEYS) do
            parts[#parts + 1] = tostring(cfg and cfg[bp .. k])
        end
        for _, k in ipairs(BORDER_COLOR_KEYS) do
            parts[#parts + 1] = colorSig(cfg and cfg[bp .. k])
        end
    end
    return tconcat(parts, ",")
end















function Pandemic:BuildSpec(cfg, prefix, ctx)
    local mode = self:Mode(cfg, prefix)
    if not mode then return nil end

    local spec = { mode = mode, flash = self:Flash(cfg, prefix) }











    local LEVELS = DF.AuraButtonLevels
    spec.level = (mode == "TINT") and LEVELS.PANDEMIC_TINT or LEVELS.PANDEMIC_BORDER

    if mode == "TINT" then
        local r, g, b = readColor(get(cfg, prefix, "TintColor"), 0.2, 1, 0.2)
        spec.tintColor = { r, g, b }
        spec.tintAlpha = tonumber(get(cfg, prefix, "TintAlpha")) or 0.4


        spec.tintInset = tonumber(get(cfg, prefix, "TintInset")) or 0
    else
        if not (DF.Border and DF.Border.BuildSpec) then return nil end
        spec.border = DF.Border:BuildSpec(cfg, self:BorderPrefix(prefix), ctx)







    end

    return spec
end
