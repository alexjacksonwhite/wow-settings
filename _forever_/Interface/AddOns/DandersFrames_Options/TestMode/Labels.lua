




































local DF = DandersFrames
local L = DF.L
local TL = {}
DF.TestLabels = TL








local C_BARS   = { 0.45, 0.80, 0.74 }
local C_ICONS  = { 0.93, 0.85, 0.45 }
local C_TEXT   = { 0.86, 0.86, 0.92 }
local C_DISPEL = { 0.98, 0.62, 0.80 }
local C_FRAME  = { 0.60, 0.60, 0.66 }




local function sbFill(bar)
    if type(bar) ~= "table" then return nil end
    if bar.GetStatusBarTexture then
        local ok, tex = pcall(bar.GetStatusBarTexture, bar)
        if ok and tex then return tex end
    end
    return bar
end



local function crumb(cat, page) return function() return L[cat] .. " > " .. L[page] end end
local function text(key) return function() return L[key] end end



local function iconTarget(key, field, title)
    return {
        key = key, color = C_ICONS, page = "indicators_icons",
        label = text(title), section = text(title), crumb = crumb("Indicators", "Icons"),
        find = function(frame, add) add(frame[field]) end,
    }
end








local TARGETS = {
    { key = "buff",      color = { 0.37, 0.76, 0.48 }, page = "auras_buffs" },
    { key = "debuff",    color = { 0.88, 0.37, 0.42 }, page = "auras_debuffs" },
    { key = "defensive", color = { 0.34, 0.65, 0.85 }, page = "auras_defensiveicon" },
    { key = "missing",   color = { 0.77, 0.44, 0.79 }, page = "auras_missingbuffs" },
    { key = "ad",        color = { 0.88, 0.66, 0.29 }, page = "auras_auradesigner" },

    iconTarget("role",         "roleIcon",         "Role Icon"),
    iconTarget("leader",       "leaderIcon",       "Leader Icon"),
    iconTarget("raidTarget",   "raidTargetIcon",   "Target Marker Icon"),
    iconTarget("readyCheck",   "readyCheckIcon",   "Ready Check Icon"),
    iconTarget("ping",         "pingIcon",         "Ping Icon"),
    iconTarget("summon",       "summonIcon",       "Summon Icon"),
    iconTarget("resurrection", "resurrectionIcon", "Resurrection Icon"),
    iconTarget("phased",       "phasedIcon",       "Phased Icon"),
    iconTarget("afk",          "afkIcon",          "AFK Icon"),
    iconTarget("vehicle",      "vehicleIcon",      "Vehicle Icon"),
    iconTarget("raidRole",     "raidRoleIcon",     "Raid Role Icon (MT/MA)"),
    iconTarget("bgCarrier",    "bgCarrierIcon",    "BG Carrier Icon"),
    iconTarget("combat",       "combatIcon",       "Combat Icon"),
    {

        key = "rested", color = C_ICONS, page = "display_visibility",
        label = text("Rested Indicator"), section = text("Solo Mode"),
        crumb = crumb("Display", "Visibility"),
        find = function(frame, add) add(frame.restedIndicator) end,
    },
    {


        key = "text", color = C_TEXT, page = "text_designer",
        label = text("Text Designer"), crumb = crumb("Text", "Text Designer"),
        find = function(frame, add)
            add(frame.nameText); add(frame.healthText); add(frame.statusText)
            local td = frame._tdFontStrings
            if type(td) == "table" then for _, fs in pairs(td) do add(fs) end end
        end,
    },
    {
        key = "absorb", color = C_BARS, page = "bars_absorb",
        label = text("Absorb Shield"), section = text("Absorb Shield"), crumb = crumb("Bars", "Absorbs"),
        find = function(frame, add)
            add(sbFill(frame.dfAbsorbBar)); add(sbFill(frame.absorbOverflowBar))
            add(frame.absorbOvershieldGlow)
        end,
    },
    {
        key = "healabsorb", color = C_BARS, page = "bars_absorb",
        label = text("Heal Absorb"), section = text("Heal Absorb"), crumb = crumb("Bars", "Absorbs"),
        find = function(frame, add) add(sbFill(frame.dfHealAbsorbBar)) end,
    },
    {
        key = "healpred", color = C_BARS, page = "bars_healpred",
        label = text("Heal Prediction"), crumb = crumb("Bars", "Heal Prediction"),
        find = function(frame, add)
            add(sbFill(frame.dfHealPredictionBar)); add(sbFill(frame.dfHealPredictionBar2))
        end,
    },
    {
        key = "missinghealth", color = C_BARS, page = "bars_health",
        label = text("Missing Health"), section = text("Missing Health"), crumb = crumb("Bars", "Health Bar"),
        find = function(frame, add) add(sbFill(frame.missingHealthBar)) end,
    },
    {
        key = "power", color = C_BARS, page = "bars_resource",
        label = text("Resource Bar"), crumb = crumb("Bars", "Resource Bar"),
        find = function(frame, add) add(frame.dfPowerBar) end,
    },
    {


        key = "health", color = C_BARS, page = "bars_health",
        label = text("Health Bar"), crumb = crumb("Bars", "Health Bar"),
        find = function(frame, add) add(frame.healthBar) end,
    },
    {
        key = "dispel", color = C_DISPEL, page = "auras_dispel",
        label = text("Dispel Overlay"), crumb = crumb("Auras", "Dispel Overlay"),
        find = function(frame, add)
            local o = frame.dfDispelOverlay
            if type(o) ~= "table" then return end
            add(o)
            if type(o.icons) == "table" then
                for _, ic in pairs(o.icons) do add(ic, L["Dispel Symbol"]) end
            end
        end,
    },
    {


        key = "frame", color = C_FRAME, page = "general_frame",
        label = text("Frame"), crumb = crumb("General", "Frame"),
        find = function(frame, add) add(frame) end,
    },
}
local targetByKey = {}
for _, t in ipairs(TARGETS) do targetByKey[t.key] = t end

local function resolve(v)
    if type(v) == "function" then return v() end
    return v
end









local frameSource
local function baseLabel(key)



    local auras = L["Auras"] .. " > "
    if key == "buff"      then return L["Buff Bar"],       auras .. L["Buff Bar"] end
    if key == "debuff"    then return L["Debuff Bar"],     auras .. L["Debuff Bar"] end
    if key == "defensive" then return L["Defensive Icon"], auras .. L["Defensive Icon"] end
    if key == "missing"   then return L["Missing Buffs"],  auras .. L["Missing Buffs"] end
    if key == "ad"        then return L["Aura Designer"],  auras .. L["Aura Designer"] end
    local t = targetByKey[key]
    if t and t.label then return resolve(t.label) or key, resolve(t.crumb) or "" end
    return key, ""
end




local function labelFor(key, frame)
    local name, page = baseLabel(key)
    local src = frame and frameSource and frameSource[frame]
    if src and src.crumb then
        local ok, c = pcall(src.crumb, frame, targetByKey[key] or { key = key })
        if ok and type(c) == "string" then page = c end
    end
    return name, page
end









local function poolWants(isRaid)
    if isRaid then
        if not (DF.raidTestMode and DF.testRaidFrames) then return false end
        local db = DF.GetRaidDB and DF:GetRaidDB()
        return (db and db.testShowLabels) and true or false
    end
    if not (DF.testMode and DF.testPartyFrames) then return false end
    local db = DF.GetDB and DF:GetDB()
    return (db and db.testShowLabels) and true or false
end

local SOURCES = {
    {
        id = "party", mode = "party",
        wants = function() return poolWants(false) end,
        each = function(fn)
            for i = 0, 4 do
                local f = DF.testPartyFrames and DF.testPartyFrames[i]
                if f then fn(f) end
            end
        end,
    },
    {
        id = "raid", mode = "raid",
        wants = function() return poolWants(true) end,
        each = function(fn)
            for i = 1, 40 do
                local f = DF.testRaidFrames and DF.testRaidFrames[i]
                if f then fn(f) end
            end
        end,
    },
}


frameSource = setmetatable({}, { __mode = "k" })

local function anySourceWants()
    for _, src in ipairs(SOURCES) do
        if src.wants() then return true end
    end
    return false
end



























local function ensureProbe(frame, key, count)
    frame.dfTestLabelProbes = frame.dfTestLabelProbes or {}
    local p = frame.dfTestLabelProbes[key]
    if not p then
        local box = CreateFrame("Frame", nil, frame)
        box:SetSize(1, 1)
        p = { box = box, slots = {} }
        frame.dfTestLabelProbes[key] = p
    end
    for i = 1, count do
        local s = p.slots[i]
        if not s then
            s = CreateFrame("Frame", nil, p.box)


            s:EnableMouse(false)
            p.slots[i] = s
        end
        s:Show()
    end
    for i = count + 1, #p.slots do p.slots[i]:Hide() end
    return p
end


local function flowedRect(frame, key, h)
    local cfg = h and h.config
    if type(cfg) ~= "table" then return nil end
    local FS = DF.AuraContainer and DF.AuraContainer.FlowSlots
    if not FS then return nil end




    local okCount, count = pcall(function() return h:_slotCount() end)
    if not okCount then count = nil end
    count = tonumber(count) or tonumber(cfg.max) or 0
    if count < 1 then return nil end

    local p = ensureProbe(frame, key, count)
    p.box:Show()


    local L = cfg.layout or {}
    local sx = tonumber(L.sizeX) or tonumber(L.size) or 16
    local sy = tonumber(L.sizeY) or sx












    local styles, allStyled, stylesDiffer = {}, true, false
    for _, rec in ipairs(type(cfg.filter) == "table" and cfg.filter or {}) do
        if type(rec) == "table" and rec.style then
            styles[#styles + 1] = rec.style
            if styles[1] ~= rec.style then stylesDiffer = true end
        else
            allStyled = false
        end
    end
    local perSlot = (allStyled and stylesDiffer and #styles > 1) and styles or nil
    local single  = (not perSlot) and styles[1] or nil

    for i = 1, count do
        local s = p.slots[i]
        local style = (perSlot and perSlot[i]) or (single and i == 1 and single) or nil


        s.dfImpRecStyle = style



        local ex, ey = sx, sy
        if style then
            local sz = style.layout and style.layout.size
            if sz then ex, ey = sz, sz end
            local sc = tonumber(style.scale) or 1
            if sc ~= 1 then ex, ey = ex * sc, ey * sc end
        end
        s:SetSize(ex, ey)
    end

    local anchor = (h.GetFrame and h:GetFrame()) or h.frame
    if not anchor then return nil end
    local ok = FS(p.box, anchor, p.slots, count, cfg, h._pp)
    if not ok then return nil end

    local l, r, t, b
    for i = 1, count do
        local s = p.slots[i]
        local sl, sr, st, sb = s:GetLeft(), s:GetRight(), s:GetTop(), s:GetBottom()
        if sl and sr and st and sb then
            l = (l and math.min(l, sl)) or sl
            r = (r and math.max(r, sr)) or sr
            t = (t and math.max(t, st)) or st
            b = (b and math.min(b, sb)) or sb
        end
    end
    if not l or (r - l) < 1 or (t - b) < 1 then return nil end
    return l, r, t, b, anchor
end




local function windowRect(h)
    local f
    if type(h) == "table" and h.GetLeft then
        f = h
    else
        f = (h and h.GetFrame and h:GetFrame()) or (h and h.frame)
    end
    if type(f) ~= "table" or not f.GetLeft then return nil end
    local ok, l, r, t, b = pcall(function()
        if not f:IsShown() then return nil end
        return f:GetLeft(), f:GetRight(), f:GetTop(), f:GetBottom()
    end)
    if not ok or not l or not r or not t or not b then return nil end
    if (r - l) < 1 or (t - b) < 1 then return nil end
    return l, r, t, b, f
end

local function handleRect(frame, key, h)
    if not h then return nil end
    if (h.config and h.config.mode) == "missing" then return windowRect(h) end
    local l, r, t, b, anchor = flowedRect(frame, key, h)
    if l then return l, r, t, b, anchor end
    return windowRect(h)
end












local AD_FAMILIES = { "placed", "fgroups", "dgroups" }











local function adRegions(frame, out)
    local store = frame.dfADFactory
    if type(store) ~= "table" then return end
    local i = 0
    for _, family in ipairs(AD_FAMILIES) do
        local bucket = store[family]
        if type(bucket) == "table" then
            for _, entry in pairs(bucket) do
                i = i + 1



                local l, r, t, b, anchor = handleRect(frame, "ad" .. i, entry and entry.handle)
                if l and anchor then
                    out[#out + 1] = { l = l, r = r, t = t, b = b, host = anchor, hosts = { anchor } }
                end
            end
        end
    end
end


































local function elementShown(frame, key)
    if key == "ad" then




        local store = frame.dfADFactory
        if type(store) ~= "table" then return false end
        for _, family in ipairs(AD_FAMILIES) do
            local bucket = store[family]
            if type(bucket) == "table" and next(bucket) ~= nil then return true end
        end
        return false
    end
    if key == "missing" then
        local s = frame.missingBuffStrip
        return (s and s.IsShown and s:IsShown()) and true or false
    end
    local h = (key == "buff" and frame.buffFactory)
           or (key == "debuff" and frame.debuffFactory)
           or (key == "defensive" and frame.defensiveFactory)
    if not (h and h.GetFrame) then return false end




    if h.config and h.config.parentDrivenVisibility then return true end
    local f = h:GetFrame()
    if not (f and f.IsShown) then return false end
    local ok, shown = pcall(f.IsShown, f)
    if not ok then return true end
    if issecretvalue and issecretvalue(shown) then return true end
    return shown and true or false
end






local function targetOf(frame, key)
    if not elementShown(frame, key) then return nil end






    if key == "missing" then
        local l, r, t, b, anchor = windowRect(frame.missingBuffStrip)
        if not l then return nil end
        return l, r, t, b, anchor, { anchor }
    end
    local h = (key == "buff" and frame.buffFactory)
           or (key == "debuff" and frame.debuffFactory)
           or (key == "defensive" and frame.defensiveFactory)
    local l, r, t, b, anchor = handleRect(frame, key, h)
    if not l then return nil end
    return l, r, t, b, anchor, { anchor }
end






local function ensureWidgets(frame, key)
    frame.dfTestLabels = frame.dfTestLabels or {}
    local w = frame.dfTestLabels[key]
    if w then return w end

    local host = CreateFrame("Frame", nil, frame)




    local order = { BACKGROUND = 1, LOW = 2, MEDIUM = 3, HIGH = 4, DIALOG = 5,
                    FULLSCREEN = 6, FULLSCREEN_DIALOG = 7, TOOLTIP = 8 }
    local names = { "BACKGROUND", "LOW", "MEDIUM", "HIGH", "DIALOG",
                    "FULLSCREEN", "FULLSCREEN_DIALOG", "TOOLTIP" }
    local at = order[frame:GetFrameStrata() or "MEDIUM"] or 3


    host:SetFrameStrata(names[math.min(at + 1, 7)])
    host:SetFrameLevel(20)











    local under = CreateFrame("Frame", nil, frame)
    local fill = under:CreateTexture(nil, "BACKGROUND")
    fill:SetAllPoints()



    local wash = host:CreateTexture(nil, "BACKGROUND")
    wash:SetAllPoints()









    local edges = {}
    for i = 1, 8 do edges[i] = host:CreateTexture(nil, "OVERLAY") end

    local tagBG = host:CreateTexture(nil, "OVERLAY", nil, 6)
    tagBG:SetColorTexture(0.05, 0.04, 0.07, 0.88)
    local tag = host:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")

    w = { host = host, under = under, fill = fill, wash = wash,
          edges = edges, tag = tag, tagBG = tagBG }
    frame.dfTestLabels[key] = w
    return w
end



local function setMarkAlpha(w, a)
    if not w then return end
    w.host:SetAlpha(a)
    if w.under then w.under:SetAlpha(a) end
end

local function hideMark(w)
    if not w then return end
    w.host:Hide()
    if w.under then w.under:Hide() end
end

local function hideWidgets(frame)
    local set = frame.dfTestLabels
    if set then
        for _, w in pairs(set) do hideMark(w) end
    end


    local probes = frame.dfTestLabelProbes
    if probes then
        for _, p in pairs(probes) do
            for _, s in ipairs(p.slots) do s:Hide() end
            p.box:Hide()
        end
    end
end
















local regionOf = setmetatable({}, { __mode = "k" })
local regionFrameOf = setmetatable({}, { __mode = "k" })





local function regionForOwner(owner)
    local node, depth = owner, 0
    while node and depth < 10 do
        local key = regionOf[node]
        if key then return key, regionFrameOf[node] end
        local ok, parent = pcall(node.GetParent, node)
        if not ok then return nil end
        node = parent
        depth = depth + 1
    end
    return nil
end




local function labelsWanted()
    return anySourceWants()
end



local function addClickHint(tt)
    if InCombatLockdown and InCombatLockdown() then return end
    tt:AddLine(L["Click to open settings"], 0.45, 0.80, 0.45)
end

local hooked = false
local function ensureTooltipHook()
    if hooked then return end
    hooked = true
    GameTooltip:HookScript("OnShow", function(tt)
        if not labelsWanted() then return end
        local ok, owner = pcall(tt.GetOwner, tt)
        if not ok or not owner then return end
        local key, testFrame = regionForOwner(owner)
        if not key then return end
        local name, page = labelFor(key, testFrame)


        tt:AddLine(" ")
        tt:AddLine(name, 0.58, 0.51, 0.79)
        if page ~= "" then tt:AddLine(page, 0.62, 0.6, 0.66) end
        if targetByKey[key] and targetByKey[key].page then addClickHint(tt) end
        tt:Show()
    end)
end









local TAG_H, PAD, GAP = 12, 2, 3



local PUSH = 3




local function lOf(f) return (f and f.GetLeft and f:GetLeft()) or 0 end
local function bOf(f) return (f and f.GetBottom and f:GetBottom()) or 0 end

local function overlapArea(a, b)
    local dx = math.min(a.r, b.r) - math.max(a.l, b.l)
    local dy = math.min(a.t, b.t) - math.max(a.b, b.b)
    if dx <= 0 or dy <= 0 then return 0 end
    return dx * dy
end




local function candidates(l, r, t, b, tw, above, left)
    local outT, outB = t + GAP, b - GAP - TAG_H
    local inL, inR = l, r - tw
    local c = {}
    local function add(x, y) c[#c + 1] = { l = x, r = x + tw, b = y, t = y + TAG_H } end
    if above then
        if left then add(inL, outT); add(inR, outT); add(inL, outB); add(inR, outB)
        else       add(inR, outT); add(inL, outT); add(inR, outB); add(inL, outB) end
    else
        if left then add(inL, outB); add(inR, outB); add(inL, outT); add(inR, outT)
        else       add(inR, outB); add(inL, outB); add(inR, outT); add(inL, outT) end
    end

    add(l - tw - GAP, b + (t - b - TAG_H) / 2)
    add(r + GAP,      b + (t - b - TAG_H) / 2)





    local farT, farB = outT + TAG_H + GAP, outB - TAG_H - GAP
    add(inL, farT); add(inR, farT); add(inL, farB); add(inR, farB)
    return c
end

local function place(frame, key, color, l, r, t, b, target, taken)
    local w = ensureWidgets(frame, key)
    local name = labelFor(key)
    w.tag:SetText(name)
    local tw = (w.tag:GetStringWidth() or 20) + PAD * 2




    local fl, fr = frame:GetLeft(), frame:GetRight()
    local ft, fb = frame:GetTop(), frame:GetBottom()
    if not (fl and fr and ft and fb) then return end
    local above = ((t + b) / 2) >= ((ft + fb) / 2)
    local left  = ((l + r) / 2) <  ((fl + fr) / 2)

    local best, bestCost
    for _, cand in ipairs(candidates(l, r, t, b, tw, above, left)) do
        local cost = 0
        for _, used in ipairs(taken) do cost = cost + overlapArea(cand, used) end


        if cand.l < 0 or cand.r > UIParent:GetWidth() then cost = cost + 1e6 end
        if cost == 0 then best, bestCost = cand, 0; break end
        if not bestCost or cost < bestCost then best, bestCost = cand, cost end
    end
    if not best then return end
    taken[#taken + 1] = best






    local host = w.host
    local bw, bh = math.max(1, r - l) + PUSH * 2, math.max(1, t - b) + PUSH * 2
    local ox, oy = (l - lOf(target)) - PUSH, (b - bOf(target)) - PUSH
    host:ClearAllPoints()
    host:SetPoint("BOTTOMLEFT", target, "BOTTOMLEFT", ox, oy)
    host:SetSize(bw, bh)





    local under = w.under
    if under then
        under:ClearAllPoints()
        under:SetPoint("BOTTOMLEFT", target, "BOTTOMLEFT", ox, oy)
        under:SetSize(bw, bh)
        local okS, tStrata = pcall(target.GetFrameStrata, target)
        local okL, tLevel = pcall(target.GetFrameLevel, target)
        if okS and tStrata then under:SetFrameStrata(tStrata) end
        if okL and tLevel then under:SetFrameLevel(math.max(0, tLevel - 1)) end
        under:Show()
    end

    local cr, cg, cb = color[1], color[2], color[3]





    w.fill:SetColorTexture(cr, cg, cb, 0.80)
    w.wash:SetColorTexture(cr, cg, cb, 0.12)



    local bw, bh = math.max(1, r - l) + PUSH * 2, math.max(1, t - b) + PUSH * 2
    local arm = math.max(3, math.min(9, math.min(bw, bh) / 3))
    local e = w.edges
    for i = 1, 8 do e[i]:SetColorTexture(cr, cg, cb, 1); e[i]:ClearAllPoints() end

    local function bracket(hArm, vArm, point)
        hArm:SetPoint(point); hArm:SetSize(arm, 2)
        vArm:SetPoint(point); vArm:SetSize(2, arm)
    end
    bracket(e[1], e[2], "TOPLEFT")
    bracket(e[3], e[4], "TOPRIGHT")
    bracket(e[5], e[6], "BOTTOMLEFT")
    bracket(e[7], e[8], "BOTTOMRIGHT")






    local tx, ty = best.l - lOf(target), best.b - bOf(target)
    w.tag:ClearAllPoints()
    w.tag:SetPoint("BOTTOMLEFT", target, "BOTTOMLEFT", tx + PAD, ty + 1)
    w.tag:SetTextColor(cr, cg, cb)
    w.tagBG:ClearAllPoints()
    w.tagBG:SetPoint("BOTTOMLEFT", target, "BOTTOMLEFT", tx, ty)
    w.tagBG:SetSize(tw, TAG_H)
    w.tag:Show(); w.tagBG:Show()
    host:Show()
end



















local hoverRegions = {}








local function addRegion(frame, target, reg)
    for _, hf in ipairs(reg.hosts or {}) do
        if hf ~= frame then regionOf[hf] = target.key; regionFrameOf[hf] = frame end
    end
    local okScale, scale = pcall(reg.host.GetEffectiveScale, reg.host)
    hoverRegions[#hoverRegions + 1] = {
        frame = frame, key = target.key, color = target.color,
        l = reg.l, r = reg.r, t = reg.t, b = reg.b, host = reg.host,
        scale = (okScale and scale) or 1,



        obj = reg.obj, section = reg.section,
    }
end






local function objVisible(obj)
    if type(obj) ~= "table" or not obj.IsVisible then return false end
    local ok, v = pcall(obj.IsVisible, obj)
    if not ok then return true end
    if issecretvalue and issecretvalue(v) then return true end
    return v and true or false
end


local function scaleOf(obj)
    local probe = obj
    if not probe.GetEffectiveScale and probe.GetParent then
        local ok, p = pcall(probe.GetParent, probe)
        probe = ok and p or nil
    end
    if not (probe and probe.GetEffectiveScale) then return nil end
    local ok, s = pcall(probe.GetEffectiveScale, probe)
    if ok and type(s) == "number" and s > 0 then return s end
    return nil
end









local function objRect(obj, frameScale)
    local ok, l, r, t, b = pcall(function()
        return obj:GetLeft(), obj:GetRight(), obj:GetTop(), obj:GetBottom()
    end)
    if not ok then return nil, "unmeasured" end
    if not (l and r and t and b) then return nil, "unmeasured" end
    if issecretvalue and (issecretvalue(l) or issecretvalue(r) or issecretvalue(t) or issecretvalue(b)) then
        return nil
    end
    local s = scaleOf(obj)
    local k = (s and frameScale and frameScale > 0) and (s / frameScale) or 1
    l, r, t, b = l * k, r * k, t * k, b * k
    if (r - l) < 1 or (t - b) < 1 then return nil end
    return l, r, t, b
end





local function findRegions(frame, target)
    local regs, pending = {}, false
    local okFs, fs = pcall(frame.GetEffectiveScale, frame)
    fs = (okFs and fs) or 1
    local seen = {}
    local function add(obj, section)
        if type(obj) ~= "table" or seen[obj] then return end
        seen[obj] = true
        if not objVisible(obj) then return end
        local l, r, t, b = objRect(obj, fs)
        if not l then
            if r == "unmeasured" then pending = true end
            return
        end
        regs[#regs + 1] = { l = l, r = r, t = t, b = b, host = frame, hosts = {},
                            obj = obj, section = section }
    end
    local ok, err = pcall(target.find, frame, add)
    if not ok and DF.DebugWarn then
        DF:DebugWarn("TEST", "Indicator Info: target %s failed: %s", tostring(target.key), tostring(err))
    end
    return regs, pending
end



local function regionAlive(reg)
    if reg.obj then return objVisible(reg.obj) end
    return elementShown(reg.frame, reg.key)
end




local function scanFrame(frame, src)
    if not frame or not frame.GetLeft or not frame:GetLeft() or not frame:IsShown() then
        return false
    end
    local pending = false
    for _, target in ipairs(TARGETS) do
        local wanted = true
        if src and src.accepts then
            local ok, yes = pcall(src.accepts, frame, target)
            wanted = (ok and yes) and true or false
        end
        if wanted then
            local before = #hoverRegions
            if target.find then
                local regs, unmeasured = findRegions(frame, target)
                for _, reg in ipairs(regs) do addRegion(frame, target, reg) end
                if unmeasured then pending = true end
            elseif target.key == "ad" then



                if elementShown(frame, target.key) then
                    local regs = {}
                    adRegions(frame, regs)
                    for _, reg in ipairs(regs) do addRegion(frame, target, reg) end
                end
            else
                local l, r, t, b, host, hosts = targetOf(frame, target.key)
                if l and host then
                    addRegion(frame, target, { l = l, r = r, t = t, b = b, host = host, hosts = hosts })
                end
            end




            if not target.find and #hoverRegions == before and elementShown(frame, target.key) then
                pending = true
            end
        end
    end
    return pending
end



local function regionUnderCursor()
    local cx, cy = GetCursorPosition()
    local best, bestArea
    for _, reg in ipairs(hoverRegions) do
        local s = reg.scale





        if s and s > 0 and regionAlive(reg) then
            local x, y = cx / s, cy / s
            if x >= reg.l and x <= reg.r and y >= reg.b and y <= reg.t then
                local area = (reg.r - reg.l) * (reg.t - reg.b)
                if not bestArea or area < bestArea then best, bestArea = reg, area end
            end
        end
    end
    return best
end






local ownTip
local function ensureOwnTip()
    if ownTip then return ownTip end
    ownTip = CreateFrame("GameTooltip", "DFTestLabelTooltip", UIParent, "GameTooltipTemplate")



    ownTip:EnableMouse(false)
    return ownTip
end




local function showOwnTip(reg)
    local tt = ensureOwnTip()
    if GameTooltip:IsShown() then
        local ok, owner = pcall(GameTooltip.GetOwner, GameTooltip)
        if ok and owner and regionForOwner(owner) then tt:Hide(); return end
    end
    local name, page = labelFor(reg.key, reg.frame)
    tt:SetOwner(reg.host, "ANCHOR_RIGHT")
    tt:ClearLines()
    tt:AddLine(name, 1, 1, 1)
    if page ~= "" then tt:AddLine(page, 0.58, 0.51, 0.79) end
    if targetByKey[reg.key] and targetByKey[reg.key].page then addClickHint(tt) end
    tt:Show()
end









local function tipObstacle(tt, scale)
    if not (tt and tt.IsShown and tt:IsShown()) then return nil end
    local ok, l, r, t, b, ts = pcall(function()
        return tt:GetLeft(), tt:GetRight(), tt:GetTop(), tt:GetBottom(), tt:GetEffectiveScale()
    end)
    if not ok or not l or not r or not t or not b then return nil end
    local k = (ts or 1) / ((scale and scale > 0) and scale or 1)
    return { l = l * k, r = r * k, t = t * k, b = b * k }
end

local hoverDriver, hoverShown
local clearFades



local function dropHover()
    if ownTip then ownTip:Hide() end
    if clearFades then clearFades() end
    if hoverShown then
        local set = hoverShown.frame and hoverShown.frame.dfTestLabels
        local w = set and set[hoverShown.key]
        if w then setMarkAlpha(w, 1); hideMark(w) end
        hoverShown = nil
    end
end

local function stopHover()
    if hoverDriver then hoverDriver:Hide() end
    dropHover()
end











local moverLib
local function moverSessionOpen()
    if not moverLib then
        moverLib = LibStub and LibStub("DandersMover-1.0", true)
        if not moverLib then return false end
    end
    return moverLib.IsUnlocked and moverLib:IsUnlocked() and true or false
end













local FADE_IN, FADE_OUT, LINGER = 0.12, 0.28, 0.6



local fadingOut = {}

local function widgetFor(reg)
    local set = reg and reg.frame and reg.frame.dfTestLabels
    return set and set[reg.key]
end

local function beginFadeOut(reg, linger)
    local w = widgetFor(reg)
    if not w then return end




    for _, f in ipairs(fadingOut) do
        if widgetFor(f.reg) == w then f.wait = linger; f.state = "wait"; return end
    end
    fadingOut[#fadingOut + 1] = {
        reg = reg, alpha = w.host:GetAlpha() or 1, wait = linger, state = "wait",
    }
end

local function advanceFades(dt)
    for i = #fadingOut, 1, -1 do
        local f = fadingOut[i]
        local w = widgetFor(f.reg)
        if not w then
            table.remove(fadingOut, i)
        else
            if f.state == "wait" then
                f.wait = f.wait - dt
                if f.wait <= 0 then f.state = "out" end
            else
                f.alpha = f.alpha - dt / FADE_OUT
                if f.alpha <= 0 then
                    setMarkAlpha(w, 1)
                    hideMark(w)
                    table.remove(fadingOut, i)
                else
                    setMarkAlpha(w, f.alpha)
                end
            end
        end
    end
end





function clearFades()
    for i = #fadingOut, 1, -1 do
        local w = widgetFor(fadingOut[i].reg)
        if w then setMarkAlpha(w, 1); hideMark(w) end
        fadingOut[i] = nil
    end
end

local function ensureHoverDriver()
    if hoverDriver then return hoverDriver end
    hoverDriver = CreateFrame("Frame")
    local elapsed, inAlpha = 0, 0
    hoverDriver:SetScript("OnUpdate", function(_, dt)

        if moverSessionOpen() then
            if hoverShown or fadingOut[1] or (ownTip and ownTip:IsShown()) then dropHover() end
            return
        end


        advanceFades(dt)

        elapsed = elapsed + dt
        if elapsed >= 0.05 then
            elapsed = 0



            local reg = regionUnderCursor()
            if reg ~= hoverShown then
                local w = reg and widgetFor(reg)





                if hoverShown and widgetFor(hoverShown) ~= w then


                    beginFadeOut(hoverShown, reg and 0 or LINGER)
                end
                if reg then


                    inAlpha = (w and w.host:IsShown() and w.host:GetAlpha()) or 0
                    for i = #fadingOut, 1, -1 do
                        if widgetFor(fadingOut[i].reg) == w then table.remove(fadingOut, i) end
                    end
                end
                hoverShown = reg
                if not reg and ownTip then ownTip:Hide() end
            end
        end

        local reg = hoverShown
        if not reg then return end





        showOwnTip(reg)


        local taken = {}
        local o1 = tipObstacle(GameTooltip, reg.scale)
        if o1 then taken[#taken + 1] = o1 end
        local o2 = tipObstacle(ownTip, reg.scale)
        if o2 then taken[#taken + 1] = o2 end
        place(reg.frame, reg.key, reg.color, reg.l, reg.r, reg.t, reg.b, reg.host, taken)

        if inAlpha < 1 then
            inAlpha = math.min(1, inAlpha + dt / FADE_IN)
        end
        local w = widgetFor(reg)
        if w then setMarkAlpha(w, inAlpha) end
    end)
    return hoverDriver
end



local function eachTestFrame(fn)
    for _, src in ipairs(SOURCES) do src.each(fn) end
end

















local SETTLE_GAP, SETTLE_TRIES = 0.15, 10
local settleGen, settleLeft = 0, 0


















local grownFrames = {}

local function canGrow(frame)
    if not (frame and frame.dfIsTestFrame and frame.SetHitRectInsets and frame.GetHitRectInsets) then
        return false
    end
    if frame.IsProtected then
        local ok, prot = pcall(frame.IsProtected, frame)
        if not ok or prot then return false end
    end
    return true
end

local function restoreClickArea(frame)
    local was = grownFrames[frame]
    if not was then return end
    grownFrames[frame] = nil
    pcall(frame.SetHitRectInsets, frame, was[1], was[2], was[3], was[4])
end

local function restoreAllClickAreas()
    for frame in pairs(grownFrames) do restoreClickArea(frame) end
end


local function growClickArea(frame)
    if not canGrow(frame) or moverSessionOpen() then return end
    local fl, fr, ft, fb = frame:GetLeft(), frame:GetRight(), frame:GetTop(), frame:GetBottom()
    if not (fl and fr and ft and fb) then return end
    local l, r, t, b = 0, 0, 0, 0
    for _, reg in ipairs(hoverRegions) do
        if reg.frame == frame and reg.obj and reg.host == frame then
            if fl - reg.l > l then l = fl - reg.l end
            if reg.r - fr > r then r = reg.r - fr end
            if reg.t - ft > t then t = reg.t - ft end
            if fb - reg.b > b then b = fb - reg.b end
        end
    end
    if l == 0 and r == 0 and t == 0 and b == 0 then return end
    if not grownFrames[frame] then
        local ok, il, ir, it, ib = pcall(frame.GetHitRectInsets, frame)
        if not ok then return end
        grownFrames[frame] = { il or 0, ir or 0, it or 0, ib or 0 }
    end
    local was = grownFrames[frame]

    pcall(frame.SetHitRectInsets, frame, math.min(was[1], -l), math.min(was[2], -r),
          math.min(was[3], -t), math.min(was[4], -b))
end

local function scheduleSettle()
    local gen = settleGen
    C_Timer.After(SETTLE_GAP, function()

        if gen ~= settleGen then return end
        if not anySourceWants() then return end
        TL:Update(true)
    end)
end



function TL:Update(settling)
    ensureTooltipHook()
    if not settling then
        settleGen = settleGen + 1
        settleLeft = SETTLE_TRIES
    end


    eachTestFrame(hideWidgets)


    stopHover()
    for i = #hoverRegions, 1, -1 do hoverRegions[i] = nil end
    for k in pairs(regionOf) do regionOf[k] = nil end
    for k in pairs(regionFrameOf) do regionFrameOf[k] = nil end

    for k in pairs(frameSource) do frameSource[k] = nil end

    local pending = false
    for _, src in ipairs(SOURCES) do
        if src.wants() then
            src.each(function(f)
                frameSource[f] = src
                if scanFrame(f, src) then pending = true end
            end)
        end
    end



    restoreAllClickAreas()
    for f in pairs(frameSource) do growClickArea(f) end



    if #hoverRegions > 0 then ensureHoverDriver():Show() end














    if (pending or #hoverRegions == 0)
        and settleLeft > 0 and anySourceWants() then
        settleLeft = settleLeft - 1
        scheduleSettle()
    else
        settleLeft = 0
    end
end





function TL:Clear()


    settleGen = settleGen + 1
    settleLeft = 0
    stopHover()
    for i = #hoverRegions, 1, -1 do hoverRegions[i] = nil end
    eachTestFrame(hideWidgets)
    restoreAllClickAreas()
    for k in pairs(regionOf) do regionOf[k] = nil end
    for k in pairs(regionFrameOf) do regionFrameOf[k] = nil end
    for k in pairs(frameSource) do frameSource[k] = nil end
end























local invalidatePending = false
function TL:Invalidate()
    if invalidatePending then return end
    if not labelsWanted() then return end
    invalidatePending = true
    C_Timer.After(0, function()
        invalidatePending = false


        if labelsWanted() then TL:Update() end
    end)
end


















local function openGroupPage(mode, pageId, section)
    local GUI = DF.GUI
    if not GUI then return end
    if not (DF.GUIFrame and DF.GUIFrame:IsShown()) then
        if DF.ToggleGUI then DF:ToggleGUI() end
    end
    if not (DF.GUIFrame and DF.GUIFrame:IsShown()) then return end



    if mode and GUI.SelectedMode ~= mode and GUI.SelectModule then
        GUI:SelectModule("group", (mode == "raid") and "raid" or "party")
    end
    if GUI.LinkToSetting then
        GUI:LinkToSetting({
            page = pageId,
            section = section,

            flash = section and { fill = false, border = true } or false,
        })
    elseif GUI.SelectTab then
        GUI.SelectTab(pageId)
    end
end


function TL:HandleClick(frame, button)
    if button and button ~= "LeftButton" then return false end
    if InCombatLockdown and InCombatLockdown() then return false end
    if moverSessionOpen() then return false end
    local src = frameSource[frame]
    if not (src and src.wants()) then return false end
    local reg = regionUnderCursor()
    if not reg then return false end
    local target = targetByKey[reg.key]
    if not (target and target.page) then return false end
    local section = reg.section or resolve(target.section)


    local owner = frameSource[reg.frame] or src
    if owner.open then
        owner.open(reg.frame, target, section)
    else
        openGroupPage(owner.mode, target.page, section)
    end
    if ownTip then ownTip:Hide() end
    return true
end



































function TL:RegisterTarget(def)
    if type(def) ~= "table" or type(def.key) ~= "string" or targetByKey[def.key]
        or type(def.find) ~= "function" or type(def.page) ~= "string" then
        return false
    end
    def.color = def.color or C_FRAME

    table.insert(TARGETS, #TARGETS, def)
    targetByKey[def.key] = def
    return true
end

function TL:RegisterFrameSource(def)
    if type(def) ~= "table" or type(def.id) ~= "string"
        or type(def.each) ~= "function" or type(def.wants) ~= "function" then
        return false
    end
    for _, src in ipairs(SOURCES) do
        if src.id == def.id then return false end
    end
    SOURCES[#SOURCES + 1] = def
    return true
end



function TL:DescribeTargets()
    local out = {}
    for _, t in ipairs(TARGETS) do
        local label, crumbText = labelFor(t.key)
        out[#out + 1] = { key = t.key, page = t.page, section = resolve(t.section),
                          label = label, crumb = crumbText }
    end
    return out
end

function DF:UpdateTestLabels() TL:Update() end
function DF:ClearTestLabels()  TL:Clear()  end
function DF:InvalidateTestLabels() TL:Invalidate() end
