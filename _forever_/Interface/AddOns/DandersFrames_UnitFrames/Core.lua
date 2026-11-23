local addonName, UF = ...











local DF = DandersFrames
if not DF then return end

local pairs, ipairs, type, setmetatable = pairs, ipairs, type, setmetatable
local InCombatLockdown = InCombatLockdown

DF.UnitFrames = UF
UF.DF = DF
UF.ADDON = addonName



UF.UNITS = { "player", "target", "targettarget", "focus", "focustarget", "pet", "boss" }


UF.SPAWNED_UNITS = { "player", "target", "targettarget", "focus", "focustarget", "pet", "boss" }


UF.TEXT_PRESET = "Unit Frames"
UF.TEXT_PRESET_SMALL = "Unit Frames (Small)"

UF.RING_TEXT_PRESET = "Unit Frames Ring"
UF.RING_TEXT_PRESETS = { default = UF.RING_TEXT_PRESET, plate = "Ring: Side Plate",
                         tag = "Ring: Name and Tag", hover = "Ring: Centre on Hover" }



UF.frames = UF.frames or {}

local function Debug(fmt, ...) DF:Debug("UF", fmt, ...) end
UF.Debug = Debug


















local effCache = {}

local function Root()
    local db = DF.db
    local t = db and db.unitframes
    return type(t) == "table" and t or nil
end



function UF:GetStoredUnit(unit)
    local root = Root()
    if not root then return nil end
    if type(root.units) ~= "table" then root.units = {} end
    local t = root.units[unit]
    if type(t) ~= "table" then
        t = {}
        root.units[unit] = t
    end
    return t
end












local function RegisterUnitAdapter(eff, unit, stored)
    local D = DF.Defaults
    if not (D and D.RegisterAdapter) then return end
    D:RegisterAdapter(eff, {
        getDefault = function(key) return UF:GetUnitDefault(unit, key) end,
        isOverride = function(key) return rawget(stored, key) ~= nil end,
        getStored = function(key) return rawget(stored, key) end,
        resetOverride = function(key) stored[key] = nil end,
    })
end



local function LiveGlobal()
    local root = Root()
    return root and type(root.global) == "table" and root.global or nil
end
local GLOBAL_ADAPTER = {
    getDefault = function(key) return UF.GlobalDefaults and UF.GlobalDefaults[key] end,
    isOverride = function(key) local g = LiveGlobal(); return g ~= nil and rawget(g, key) ~= nil end,
    getStored = function(key) local g = LiveGlobal(); return g and rawget(g, key) end,
    resetOverride = function(key) local g = LiveGlobal(); if g then g[key] = nil end end,
}

local function RegisterGlobalAdapter(g)
    local D = DF.Defaults
    if not (D and D.RegisterAdapter) or D:GetAdapter(g) then return end
    D:RegisterAdapter(g, GLOBAL_ADAPTER)
end


function UF:GetGlobalDB()
    local root = Root()
    if not root then return nil end
    if type(root.global) ~= "table" then root.global = {} end
    RegisterGlobalAdapter(root.global)
    return root.global
end






function UF:GetTestDB()
    local g = UF:GetGlobalDB()
    if not g then return nil end
    local t = g.testMode
    if type(t) ~= "table" then
        t = {}
        g.testMode = t
    end
    for k, v in pairs(UF.TestDefaults or {}) do
        if t[k] == nil then t[k] = (type(v) == "table" and DF.DeepCopy) and DF:DeepCopy(v) or v end
    end
    return t
end


function UF:GetUnitDefault(unit, key)
    local ud = UF.UnitDefaults and UF.UnitDefaults[unit]
    local v = ud and ud[key]
    if v == nil and DF.PartyDefaults then v = DF.PartyDefaults[key] end
    return v
end

local function BuildEffective(unit, stored)
    local unitDefaults = (UF.UnitDefaults and UF.UnitDefaults[unit]) or {}
    return setmetatable({}, {
        __realTable = stored,
        __index = function(_, key)
            local v = stored[key]
            if v ~= nil then return v end
            v = unitDefaults[key]
            if v == nil then
                local pd = DF.PartyDefaults
                v = pd and pd[key]
            end
            if type(v) == "table" then
                v = DF:DeepCopy(v)
                stored[key] = v
            end
            return v
        end,
        __newindex = function(_, key, value)
            stored[key] = value
        end,
    })
end

function UF:GetUnitDB(unit)
    local eff = effCache[unit]
    local stored = UF:GetStoredUnit(unit)




    if eff then
        local mt = getmetatable(eff)
        if stored == nil or (mt and mt.__realTable == stored) then return eff end
        effCache[unit] = nil
    end
    if not stored then

        return BuildEffective(unit, {})
    end
    eff = BuildEffective(unit, stored)
    effCache[unit] = eff
    RegisterUnitAdapter(eff, unit, stored)
    return eff
end









local viewCache = {}

function UF:FrameDB(unit)
    local eff = UF:GetUnitDB(unit)
    local R = UF.Rings
    if not (R and R.IsRing(eff)) then return eff end
    local cached = viewCache[unit]
    if cached and cached.src == eff then return cached.view end
    local stored = getmetatable(eff) and getmetatable(eff).__realTable
    local view = setmetatable({}, {
        __realTable = stored,
        __index = function(_, key)
            local handled, v = R.FrameValue(eff, key)
            if handled then return v end
            return eff[key]
        end,
        __newindex = function(_, key, value) eff[key] = value end,
    })
    viewCache[unit] = { src = eff, view = view }
    return view
end



function UF:GetPositionRecord(unit)
    return UF:GetUnitDB(unit).position
end


function UF:RebuildUnitDBs()
    for k in pairs(effCache) do effCache[k] = nil end
    for k in pairs(viewCache) do viewCache[k] = nil end
    for _, f in pairs(UF.frames) do
        f.dfDB = UF:FrameDB(f.dfUFUnit)
    end
end






local combatQueue, combatOrder = {}, {}

function UF:RunOutOfCombat(key, fn)
    if not InCombatLockdown() then
        fn()
        return true
    end
    if combatQueue[key] == nil then combatOrder[#combatOrder + 1] = key end
    combatQueue[key] = fn
    Debug("queued for combat end: %s", tostring(key))
    return false
end

function UF:FlushCombatQueue()
    if InCombatLockdown() then return end
    local order = combatOrder
    combatOrder = {}
    for _, key in ipairs(order) do
        local fn = combatQueue[key]
        combatQueue[key] = nil
        if fn then
            local ok, err = pcall(fn)
            if not ok then DF:DebugError("UF", "combat-queue %s failed: %s", tostring(key), tostring(err)) end
        end
    end
end

function UF:IsQueued(key) return combatQueue[key] ~= nil end










function UF.BuildTextPreset(name)
    if not DF.NewTextDesignerConfig then return nil end
    if name == UF.TEXT_PRESET then
        local cfg = DF:NewTextDesignerConfig()
        for _, e in ipairs(cfg.elements or {}) do
            if e.contentType == "name" then
                e.anchor, e.offsetX, e.offsetY = "LEFT", 6, 0
            elseif e.contentType == "status_text" then
                e.anchor, e.offsetX, e.offsetY = "CENTER", 0, 0
            else
                e.anchor, e.offsetX, e.offsetY = "RIGHT", -6, 0
            end
        end
        return cfg
    end
    if name == UF.TEXT_PRESET_SMALL then
        local cfg = DF:NewTextDesignerConfig()
        local keep = {}
        for _, e in ipairs(cfg.elements or {}) do
            if e.contentType == "name" then
                e.anchor, e.offsetX, e.offsetY = "CENTER", 0, 0
                e.fontSize = 10
                keep[#keep + 1] = e
            end
        end
        cfg.elements = keep
        return cfg
    end
    for key, ringName in pairs(UF.RING_TEXT_PRESETS) do
        if ringName == name then return UF.BuildRingTextPreset(key) end
    end
    return nil
end

function UF:EnsureTextPresets()
    local lib = DF.GetTextDesignerPresets and DF:GetTextDesignerPresets()
    if not lib or not DF.NewTextDesignerConfig then return false end
    local names = { UF.TEXT_PRESET, UF.TEXT_PRESET_SMALL }
    for _, name in pairs(UF.RING_TEXT_PRESETS) do names[#names + 1] = name end
    for _, name in ipairs(names) do
        if not lib[name] then
            local cfg = UF.BuildTextPreset(name)
            if cfg then
                lib[name] = cfg
                Debug("created Text Designer preset %s", name)
            end
        end
    end
    return true
end












UF.GLOBAL_FONT_KEYS = {
    { "nameFont", "nameTextOutline" },
    { "healthFont", "healthTextOutline" },
    { "statusTextFont", "statusTextOutline" },
    { "buffStackFont", "buffStackOutline" },
    { "buffDurationFont", "buffDurationOutline" },
    { "debuffStackFont", "debuffStackOutline" },
    { "debuffDurationFont", "debuffDurationOutline" },
    { "defensiveIconDurationFont", "defensiveIconDurationOutline" },
    { "statusIconFont", "statusIconFontOutline" },
    { "castbarSpellFont", "castbarSpellOutline" },
    { "castbarTimerFont", "castbarTimerOutline" },
}


function UF:TextTemplatesInUse()
    local names = {}
    for _, unit in ipairs(UF.UNITS) do
        local db = UF:GetUnitDB(unit)
        local bars, ring = db[UF.DESIGNER_KINDS.text], db[UF.RING_TEXT_KEY]
        if type(bars) == "string" then names[bars] = true end
        if type(ring) == "string" then names[ring] = true end
    end
    names[UF.TEXT_PRESET] = true
    names[UF.TEXT_PRESET_SMALL] = true
    for _, name in pairs(UF.RING_TEXT_PRESETS) do names[name] = true end
    return names
end

function UF:ApplyGlobalFont(font, outline)
    if not (font and outline) then return false end
    for _, unit in ipairs(UF.UNITS) do
        local db = UF:GetUnitDB(unit)
        for _, pair in ipairs(UF.GLOBAL_FONT_KEYS) do
            db[pair[1]] = font
            db[pair[2]] = outline
        end


        db.afkIconTimerFont = nil
        db.afkIconTimerOutline = nil
    end
    local lib = DF.GetTextDesignerPresets and DF:GetTextDesignerPresets()
    if lib then
        for name in pairs(UF:TextTemplatesInUse()) do
            local cfg = lib[name]
            if type(cfg) == "table" then
                if type(cfg.elements) == "table" then
                    for _, el in ipairs(cfg.elements) do
                        if type(el) == "table" then el.font = font; el.outline = outline end
                    end
                end
                if type(cfg.globalDefaults) ~= "table" then cfg.globalDefaults = {} end
                cfg.globalDefaults.font = font
                cfg.globalDefaults.outline = outline
            end
        end
    end
    UF:RefreshAll()
    return true
end





















local function SameContent(a, b)
    if a == b then return true end
    if type(a) ~= "table" or type(b) ~= "table" then return false end
    for k, v in pairs(a) do
        if not (type(k) == "string" and k:sub(1, 1) == "_") and not SameContent(v, b[k]) then return false end
    end
    for k in pairs(b) do
        if a[k] == nil and not (type(k) == "string" and k:sub(1, 1) == "_") then return false end
    end
    return true
end
UF.SameTextContent = SameContent


function UF:TextTemplateHasOtherUsers(unit, key, name)
    for _, u in ipairs(UF.UNITS) do
        local db = UF:GetUnitDB(u)
        for _, k in ipairs({ UF.DESIGNER_KINDS.text, UF.RING_TEXT_KEY }) do
            if not (u == unit and k == key) and db[k] == name then return true end
        end
    end


    local users = DF.ListDesignerPresetUsers and DF:ListDesignerPresetUsers("text", name) or {}
    local mine = {}
    for _, u in ipairs(UF.UNITS) do
        local label = UF:CarrierLabel(u)
        if label then mine[label] = true end
    end
    for _, label in ipairs(users) do
        if not mine[label] then return true end
    end
    return false
end

function UF:ResetTextTemplates(unit, dryRun)
    local lib = DF.GetTextDesignerPresets and DF:GetTextDesignerPresets()
    local db = UF:GetUnitDB(unit)
    if not (lib and db) then return 0, false end
    local Lk, root = UF.Links, UF.Links and UF.Links.LiveRoot()
    local linkLayout, linkLook = "own", "own"
    if Lk and root then linkLayout, linkLook = Lk:Aspects(root, unit, "text") end
    local shared = (linkLook == "same")
    local changed, detach = 0, false
    local base = UF.UNIT_TEMPLATE_NAMES[unit] or tostring(unit)
    for _, key in ipairs({ UF.DESIGNER_KINDS.text, UF.RING_TEXT_KEY }) do
        local cur = db[key]
        local def = UF:GetUnitDefault(unit, key)
        local fresh = def and UF.BuildTextPreset(def)
        if fresh then
            local curCfg = cur and lib[cur]
            if cur == def and SameContent(curCfg, fresh) then

                local stored = UF:GetStoredUnit(unit)
                if stored and rawget(stored, key) ~= nil then
                    changed = changed + 1
                    if not dryRun then stored[key] = nil end
                end
            elseif type(curCfg) == "table" and not UF:TextTemplateHasOtherUsers(unit, key, cur) then
                changed = changed + 1
                if not dryRun then
                    for k in pairs(curCfg) do curCfg[k] = nil end
                    for k, v in pairs(fresh) do curCfg[k] = v end
                end
            else

                changed = changed + 1
                if shared then detach = true end
                if not dryRun then
                    if shared and not (Lk.SetElement and Lk:SetElement(root, unit, "text", linkLayout, "own")) then
                        return 0, false
                    end
                    shared = false
                    local target
                    if cur ~= def and SameContent(lib[def], fresh) then
                        target = def
                    else
                        local want = (key == UF.RING_TEXT_KEY) and (base .. " Ring") or base
                        target = DF.CreateDesignerPreset and DF:CreateDesignerPreset("text", want)
                        if target then lib[target] = fresh end
                    end
                    if target then db[key] = (target ~= def) and target or nil end
                end
            end
        end
    end
    if not dryRun and changed > 0 then UF:RefreshAll() end
    return changed, detach
end






















local function NewRingConfig()
    local TDm = DF.TextDesigner
    local cfg = (TDm and TDm.EnsureDB and TDm:EnsureDB({})) or { elements = {}, nextElementID = 1, globalDefaults = {} }
    cfg.enabled = true
    cfg.hideLegacyText = true
    cfg.elements = {}
    cfg.nextElementID = 1
    return cfg
end


local function Element(cfg, t)
    local e = { id = cfg.nextElementID, enabled = true, label = "", anchor = "CENTER",
                offsetX = 0, offsetY = 0, anchorTo = "FRAME", overrides = {} }
    for k, v in pairs(t) do e[k] = v end
    if t.fontSize then e.overrides.fontSize = true end
    cfg.nextElementID = cfg.nextElementID + 1
    cfg.elements[#cfg.elements + 1] = e
    return e
end


local function BuildDefaultRingText(cfg)
    local FONT = "DF Roboto SemiBold"
    local function Text(t)
        t.enabled, t.anchorTo, t.offsetX = true, "FRAME", 0
        t.offsetY = t.offsetY or 0
        t.font, t.outline, t.useClassColor, t.hoverSlide = FONT, "SHADOW", false, t.hoverSlide or 0
        t.label = t.label or ""
        t.color = t.color or { r = 1, g = 1, b = 1, a = 1 }
        t.overrides = t.overrides or { outline = true, font = true, useClassColor = true, fontSize = true, color = true }
        return t
    end
    cfg.elements = {
        Text({ id = 1, contentType = "name", anchor = "TOP", offsetY = 12, fontSize = 13,
               nameLength = 10, truncateMode = "ELLIPSIS" }),
        Text({ id = 2, contentType = "group", label = "Health", anchor = "BOTTOM", offsetY = -4, fontSize = 12,
               groupSeparator = " || ",
               groupItems = { { contentType = "hp_current", abbreviate = true, hideWhenZero = false },
                              { contentType = "hp_max", abbreviate = true } } }),
        Text({ id = 3, contentType = "status_text", anchor = "CENTER", fontSize = 12 }),
        Text({ id = 6, contentType = "backdrop", anchor = "BOTTOM", offsetY = -8, width = 84, height = 21,
               shape = "BOX", layer = "FRONT", color = { r = 0, g = 0, b = 0, a = 0.6 }, fontSize = 16,
               hoverSlide = -3, overrides = { fontSize = true } }),
    }
    cfg.nextElementID = 7
    cfg.previewScale = 1
    cfg.globalDefaults = { font = FONT, fontSize = 10, color = { r = 1, g = 1, b = 1, a = 1 },
                           outline = "SHADOW;NONE", useClassColor = false }
    return cfg
end

function UF.BuildRingTextPreset(key)
    local cfg = NewRingConfig()
    if key == "default" then
        BuildDefaultRingText(cfg)
    elseif key == "plate" then


        local plate = Element(cfg, { contentType = "backdrop", anchorTo = "RING_GAP_RIGHT", anchor = "LEFT",
            offsetX = -14, width = 112, height = 46, shape = "BOX", layer = "BEHIND",
            color = { r = 0.05, g = 0.05, b = 0.05, a = 0.75 } })
        local pid = tostring(plate.id)
        Element(cfg, { contentType = "name", anchorTo = pid, anchor = "TOPLEFT", offsetX = 18, offsetY = -4,
            nameLength = 12, fontSize = 11 })
        Element(cfg, { contentType = "group", anchorTo = pid, anchor = "LEFT", offsetX = 18, offsetY = 0,
            groupSeparator = " · ", fontSize = 10,
            groupItems = { { contentType = "hp_current", abbreviate = true }, { contentType = "hp_percent", decimals = 0 } } })
        Element(cfg, { contentType = "power_current", anchorTo = pid, anchor = "BOTTOMLEFT", offsetX = 18, offsetY = 4,
            abbreviate = true, fontSize = 9 })
    elseif key == "tag" then
        Element(cfg, { contentType = "name", anchorTo = "RING_ABOVE", anchor = "BOTTOM", offsetY = 2,
            nameLength = 14, fontSize = 11 })
        local pill = Element(cfg, { contentType = "backdrop", anchorTo = "RING_BELOW", anchor = "TOP", offsetY = -2,
            width = 78, height = 16, shape = "PILL", layer = "FRONT",
            color = { r = 0, g = 0, b = 0, a = 0.7 } })
        Element(cfg, { contentType = "group", anchorTo = tostring(pill.id), anchor = "CENTER",
            groupSeparator = " | ", fontSize = 10,
            groupItems = { { contentType = "hp_percent", decimals = 0 }, { contentType = "power_current", abbreviate = true } } })
    elseif key == "hover" then
        cfg.dimPortraitOnHover = true
        Element(cfg, { contentType = "hp_percent", anchorTo = "RING_CENTER", anchor = "CENTER", offsetY = 3,
            decimals = 0, fontSize = 16, showOnHover = true })
        Element(cfg, { contentType = "hp_current", anchorTo = "RING_CENTER", anchor = "TOP", offsetY = -6,
            abbreviate = true, fontSize = 9, showOnHover = true })
        Element(cfg, { contentType = "name", anchorTo = "RING_ABOVE", anchor = "BOTTOM", offsetY = 2,
            nameLength = 14, fontSize = 11, showOnHover = true, hoverSlide = 0 })
    else
        return nil
    end
    return cfg
end







function UF:RefreshAll()
    if not UF.Units then return end
    for _, f in pairs(UF.frames) do

        f.dfDB = UF:FrameDB(f.dfUFUnit)
        UF:StampDesigners(f)

        f.dfMirrorText = UF.IsTextMirrored and UF:IsTextMirrored(f.dfUFUnit) or false
        UF:RunOutOfCombat("layout:" .. tostring(f.dfUFKey or f.dfUFUnit), function() UF.Units:ApplyLayout(f) end)


        if UF.Elements then UF.Elements:Call("Layout", f) end
        if UF.Units.ApplyVisibility then UF.Units:ApplyVisibility(f) end

        if f:IsVisible() then UF.Units:FullRefresh(f) end
    end

    if UF.Boss and UF.Boss.container then
        UF:RunOutOfCombat("layout:bosscontainer", function() UF.Boss:ApplyLayout() end)
    end
    if UF.Preview and UF.Preview.Refresh then UF.Preview:Refresh() end


    if UF.Mover and UF.Mover.RefreshOuter then UF.Mover:RefreshOuter() end
end

local refreshQueued = false
function UF:RequestRefresh()
    if refreshQueued then return end
    refreshQueued = true
    local function run()
        refreshQueued = false
        UF:RefreshAll()
    end
    if C_Timer and C_Timer.After then C_Timer.After(0, run) else run() end
end






















UF.LIVE_ELEMENTS = {
    castbar = { "CastBar" },


    classpower = { "ClassPower", "Indicators" },
    portrait = { "Portrait", "Indicators" }, unitIcons = { "Indicators" },

    rings = { "Rings", "Portrait", "ClassPower" },
}


UF.LIVE_KEYS = { combatIconBorderSize = { "Indicators" }, combatIconBorderColor = { "Indicators" } }
UF.LIVE_AURAS = { buffs = true, debuffs = true, defensive = true, dispel = true }


local function FrameSettings(f)
    return rawget(f, "dfDB") or UF:FrameDB(f.dfUFUnit)
end

local function InCombat()
    local f = _G.InCombatLockdown
    return f and f() and true or false
end


function UF:EachFrameOf(unit, fn)
    for _, f in pairs(UF.frames) do
        if f.dfUFUnit == unit then fn(f, false) end
    end
    local P = UF.Preview
    if not (P and P.shown) then return end
    local pf = P.frames and P.frames[unit]
    if pf and pf:IsShown() then fn(pf, true) end
    local B = UF.Boss
    if unit == "boss" and B and B.preview then
        for _, bf in pairs(B.preview) do
            if bf:IsShown() then fn(bf, true) end
        end
    end
end



function UF:LiveApply(unit, key, kind)
    if not (unit and UF.Units) then return end
    UF:LiveApplyUnit(unit, key, kind)
    local Links = UF.Links
    local root = key and Links and Links.PushKey and Links.LiveRoot()
    local partner = root and Links:PushKey(root, unit, key)
    if partner then UF:LiveApplyUnit(partner, key, kind) end
end


local function LivePreview(f, mods)
    if mods then
        for _, name in ipairs(mods) do
            local m = UF[name]
            if m and m.Layout then m:Layout(f) end
            if m and m.Preview then m:Preview(f) end
        end
    elseif UF.Preview.Paint then
        UF.Preview:Paint(f)
    end
end


UF.LIVE_BOSS_CONTAINER = { frameWidth = true, frameHeight = true, frameScale = true, ringSize = true }

function UF:LiveApplyUnit(unit, key, kind)
    local Links = UF.Links
    local elem = (key and Links and Links.OwnerOf and Links.OwnerOf(key)) or kind
    if elem == "tooltips" then return end

    if key == "ringSize" then elem = "frame" end

    local LP = UF.LivePaint
    local painter, shared
    if LP then painter, shared = LP.For(key, kind) end
    if painter then
        local mods = elem and UF.LIVE_ELEMENTS[elem]
        local function paint(f, preview)
            if preview then
                LivePreview(f, mods)
            else
                painter(f, FrameSettings(f))
            end
        end
        if shared then
            for _, u in ipairs(UF.UNITS or {}) do UF:EachFrameOf(u, paint) end
        else
            UF:EachFrameOf(unit, paint)
        end
        return
    end

    if key and unit == "boss" and UF.LIVE_BOSS_CONTAINER[key] and not InCombat() then
        local B = UF.Boss
        if B and B.container and B.LayoutContainer then B:LayoutContainer(B.container, B.frames) end
    end

    if elem == "bosslayout" then
        local B = UF.Boss
        if not B then return end
        if B.container and not InCombat() then B:LayoutContainer(B.container, B.frames) end
        if B.previewShown and B.PreviewRefresh then B:PreviewRefresh() end
        return
    end

    local mods = (key and UF.LIVE_KEYS[key]) or (elem and UF.LIVE_ELEMENTS[elem])
    if mods then
        UF:EachFrameOf(unit, function(f, preview)
            if preview then
                LivePreview(f, mods)
                return
            end
            for _, name in ipairs(mods) do
                local m = UF[name]

                if m and m.LiveLayout then m:LiveLayout(f) elseif m and m.Layout then m:Layout(f) end
            end
        end)
        return
    end

    if UF.LIVE_AURAS[elem] then
        if DF.InvalidateAuraLayout then DF:InvalidateAuraLayout() end
    end
    local combat = InCombat()
    UF:EachFrameOf(unit, function(f, preview)
        if preview then
            LivePreview(f)
            return
        end
        if elem == "highlights" then
            if DF.UpdateHighlights then DF:UpdateHighlights(f) end
            return
        elseif elem == "fading" then
            if DF.UpdateRange then DF:UpdateRange(f) end
            if DF.UpdateHealthFade then DF:UpdateHealthFade(f) end
            return
        elseif UF.LIVE_AURAS[elem] then
            if DF.DriveFactoryRowsNow then DF.DriveFactoryRowsNow(f) end
            return
        elseif combat then
            return
        elseif elem == "frame" then
            UF.Units:ApplyLayout(f)
        elseif DF.ApplyFrameLayout then
            DF:ApplyFrameLayout(f)
        end

        if f:IsVisible() and UF.Units.RepaintValues then UF.Units:RepaintValues(f) end
    end)
end


function UF:OnProfileChanged()
    if UF.Links then UF.Links:Ensure(Root()) end
    UF:RebuildUnitDBs()
    UF:EnsureTextPresets()
    for _, f in pairs(UF.frames) do
        local unit = f.dfUFUnit
        UF:RunOutOfCombat("position:" .. tostring(unit), function() UF.Units:ApplyPosition(f) end)
    end
    if UF.Mover and UF.Mover.ApplyAll then UF.Mover:ApplyAll() end
    UF:RefreshAll()
    Debug("profile changed: unit frames rebuilt")
end

















local function DrawState()
    local out = {}
    for _, unit in ipairs(UF.SPAWNED_UNITS) do
        local db = UF:GetUnitDB(unit)
        out[#out + 1] = unit .. "=" .. tostring(db and db.source)
    end
    local BH = UF.BlizzardHide
    if BH and BH.ShouldHideCastBar then
        out[#out + 1] = "castbar=" .. tostring(BH:ShouldHideCastBar() and true or false)
    end
    return table.concat(out, ";")
end

function UF:ResetProfile()
    local L = DF.L
    if InCombatLockdown() then
        DF:Err(L["Cannot use this action in combat."])
        return false
    end
    local name = DF.GetCurrentProfile and DF:GetCurrentProfile()
    local profiles = DandersFramesDB_v2 and DandersFramesDB_v2.profiles

    local p = name and type(profiles) == "table" and profiles[name]
    if type(p) ~= "table" then return false end
    local before = DrawState()



    p.unitframes = nil
    if DF.ApplyProfileRootTable then DF:ApplyProfileRootTable(p, "unitframes") end
    if type(p.unitframes) ~= "table" then p.unitframes = DF:DeepCopy(UF.ProfileDefaults or {}) end
    if UF.MigrateProfileTable then UF.MigrateProfileTable(p.unitframes) end

    local lib = DF.GetTextDesignerPresets and DF:GetTextDesignerPresets()
    if lib then
        lib[UF.TEXT_PRESET], lib[UF.TEXT_PRESET_SMALL] = nil, nil
        for _, name in pairs(UF.RING_TEXT_PRESETS) do lib[name] = nil end
    end

    UF:OnProfileChanged()

    if UF.Mover and UF.Mover.SyncChildren then UF.Mover:SyncChildren() end

    DF:Say(string.format(L["%s reset to defaults in profile %s."], L["Unit Frames"], name))
    return true, DrawState() ~= before
end

















UF.DESIGNER_KINDS = { text = "textDesignerPreset", aura = "auraDesignerPreset" }
UF.RING_TEXT_KEY = "ringTextDesignerPreset"


function UF.TextTemplateKey(db)
    if db and db.frameStyle == "RING" then return UF.RING_TEXT_KEY end
    return UF.DESIGNER_KINDS.text
end


UF.UNIT_TEMPLATE_NAMES = {
    player = "Player", target = "Target", targettarget = "Target of Target",
    focus = "Focus", focustarget = "Focus Target", pet = "Pet", boss = "Boss",
}


function UF:CarrierLabel(unit)
    local L = DF.L
    if not L then return nil end
    return string.format(L["%s (%s)"], L[UF.UNIT_TEMPLATE_NAMES[unit] or unit], L["Unit Frames"])
end


function UF:AuraTemplateFor(db)
    local name = db and db.auraDesignerPreset
    if name then return name end
    if DF.GetModeDesignerPresetName then return DF:GetModeDesignerPresetName("aura", "party") end
    return nil
end


function UF:UnitTemplate(unit, kind)
    local db = UF:GetUnitDB(unit)
    if kind == "aura" then return UF:AuraTemplateFor(db) end
    return db and db[UF.TextTemplateKey(db)]
end


function UF:StampDesigners(f, db)
    db = db or f.dfDB
    f.dfTextPresetOverride = db and db.textDesignerPreset or nil
    f.dfAuraPresetOverride = UF:AuraTemplateFor(db)
end



function UF:MakeOwnTemplate(unit, kind)
    local key = UF.DESIGNER_KINDS[kind]
    if not (key and DF.DuplicateDesignerPreset and DF.CreateDesignerPreset) then return nil end
    if kind == "text" then key = UF.TextTemplateKey(UF:GetUnitDB(unit)) end
    local from = UF:UnitTemplate(unit, kind)
    local base = UF.UNIT_TEMPLATE_NAMES[unit] or tostring(unit)
    local name = from and DF:DuplicateDesignerPreset(kind, from, base) or nil
    if not name then name = DF:CreateDesignerPreset(kind, base) end
    if not name then return nil end

    local partner = UF:DetachTemplateLook(unit, kind, key, name)
    UF:GetUnitDB(unit)[key] = name
    return name, partner
end










UF.DESIGNER_ELEMENTS = { text = "text", aura = "auradesigner" }
function UF:DetachTemplateLook(unit, kind, key, value)
    local Lk = UF.Links
    local elemId = UF.DESIGNER_ELEMENTS[kind]
    local root = Lk and Lk.LiveRoot and Lk.LiveRoot()
    if not (root and elemId and key and Lk.Aspects) then return nil end
    local layout, look = Lk:Aspects(root, unit, elemId)
    if look ~= "same" then return nil end
    local partner = Lk:Partner(root, unit)
    if not partner then return nil end

    local want = value
    if want == nil then want = UF:GetUnitDefault(unit, key) end
    local pdb = UF:GetUnitDB(partner)
    if pdb and pdb[key] == want then return nil end
    Lk:SetElement(root, unit, elemId, layout, "own")
    return partner
end












local function RingTextCarrier(tbl)
    local textKey = UF.DESIGNER_KINDS.text
    return setmetatable({}, {
        __index = function(_, k) if k == textKey then return tbl[UF.RING_TEXT_KEY] end end,
        __newindex = function(_, k, v) if k == textKey then tbl[UF.RING_TEXT_KEY] = v end end,
    })
end

function UF.DesignerRefWalker(profile, fn)
    local root = type(profile) == "table" and profile.unitframes
    if type(root) ~= "table" or type(root.units) ~= "table" then return end
    local live = (root == Root())
    local L = DF.L
    for _, unit in ipairs(UF.UNITS) do
        local stored = root.units[unit]
        if type(stored) == "table" then
            local label = L and UF:CarrierLabel(unit) or nil
            if live then
                local eff = UF:GetUnitDB(unit)

                local function uses(refKey)
                    if refKey == UF.DESIGNER_KINDS.aura then return UF:AuraTemplateFor(eff) end
                    if refKey == UF.DESIGNER_KINDS.text then return eff[UF.TextTemplateKey(eff)] end
                    return eff[refKey]
                end
                fn(eff, "unit", label, uses)
                fn(RingTextCarrier(eff), "unit")
            else
                fn(stored, "unit", label)
                fn(RingTextCarrier(stored), "unit")
            end
        end
    end
end
if DF.RegisterDesignerRefCarrier then DF:RegisterDesignerRefCarrier(UF.DesignerRefWalker) end







function UF:Init()
    if UF.initialised then return true end
    if not DF.db then return false end
    UF.initialised = true


    if UF.Links then UF.Links:Ensure(Root()) end
    UF:EnsureTextPresets()
    UF:RunOutOfCombat("init", function()
        if UF.Units then UF.Units:SpawnAll() end
        if UF.BlizzardHide then UF.BlizzardHide:ApplyAll() end
        if UF.Mover then UF.Mover:Init() end
    end)
    if UF.Preview and UF.Preview.Init then UF.Preview:Init() end

    if DF.Apply and DF.Apply.AddPostDrain then
        DF.Apply:AddPostDrain(function() UF:RefreshAll() end)
    end
    if DF.RegisterCallback then
        DF.RegisterCallback(UF, "OnProfileChanged", function() UF:OnProfileChanged() end)
    end
    Debug("initialised")
    return true
end

function UF:OnEvent(event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 == addonName then UF:Init() end
    elseif event == "PLAYER_LOGIN" then
        UF:Init()
        if UF.Mover and UF.Mover.ApplyAll then UF.Mover:ApplyAll() end
    elseif event == "PLAYER_ENTERING_WORLD" then
        UF:RefreshAll()
    elseif event == "PLAYER_REGEN_ENABLED" then
        UF:FlushCombatQueue()
    end
end

if CreateFrame then
    local loader = CreateFrame("Frame")
    loader:RegisterEvent("ADDON_LOADED")
    loader:RegisterEvent("PLAYER_LOGIN")
    loader:RegisterEvent("PLAYER_ENTERING_WORLD")
    loader:RegisterEvent("PLAYER_REGEN_ENABLED")
    loader:SetScript("OnEvent", function(_, event, arg1) UF:OnEvent(event, arg1) end)
    UF.loader = loader
end
