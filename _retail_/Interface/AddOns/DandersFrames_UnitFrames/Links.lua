local addonName, UF = ...
































local DF = DandersFrames
if not DF then return end

local pairs, ipairs, type, tostring = pairs, ipairs, type, tostring
local tsort = table.sort

local Links = {}
UF.Links = Links




Links.NEVER = { source = true, position = true,
                castbarPosition = true, classPowerPositionRecord = true }













Links.ON_OFF = {
    castbarEnabled = "castbar", classPowerEnabled = "classpower", portraitEnabled = "portrait",
    resourceBarEnabled = "resource", healPredictionEnabled = "healpred",

    resourceBarManaStripEnabled = "resource",
    showBuffs = "buffs", showDebuffs = "debuffs",
    defensiveIconEnabled = "defensive", dispelOverlayEnabled = "dispel",
    auraDesignerEnabled = "auradesigner",
    frameShowBorder = "border",

    frameFadeEnabled = "fading",
    oorEnabled = "fading", healthFadeEnabled = "fading", fadeDeadFrames = "fading",
    rangeFadeEnabled = "fading",

    tooltipFrameEnabled = "tooltips", tooltipBuffEnabled = "tooltips",
    tooltipDebuffEnabled = "tooltips", tooltipDefensiveEnabled = "tooltips",
    tooltipBindingEnabled = "tooltips", tooltipResurrectionEnabled = "tooltips",
    tooltipADBarsEnabled = "tooltips", tooltipADGroupsEnabled = "tooltips",
    tooltipADIndicatorsEnabled = "tooltips",

    afkIconEnabled = "icons", bgCarrierIconEnabled = "icons", combatIconEnabled = "icons",
    leaderIconEnabled = "icons", phasedIconEnabled = "icons", raidRoleIconEnabled = "icons",
    raidTargetIconEnabled = "icons", readyCheckIconEnabled = "icons",
    resurrectionIconEnabled = "icons", summonIconEnabled = "icons", vehicleIconEnabled = "icons",

    restingIconEnabled = "unitIcons", pvpIconEnabled = "unitIcons",
    classificationEnabled = "unitIcons", classDragonEnabled = "unitIcons",
    classBorderEnabled = "unitIcons",
}
for k in pairs(Links.ON_OFF) do Links.NEVER[k] = true end


function Links.HasOnOff(elemId)
    for _, id in pairs(Links.ON_OFF) do
        if id == elemId then return true end
    end
    return false
end








Links.KIND_SOURCE = {
    frame = "general_frame", tooltips = "display_tooltips", fading = "display_fading",
    health = "bars_health", resource = "bars_resource", absorbs = "bars_absorb",
    healpred = "bars_healpred", buffs = "auras_buffs", debuffs = "auras_debuffs",
    defensive = "auras_defensiveicon", dispel = "auras_dispel",
    icons = "indicators_icons", highlights = "indicators_highlights",
}

Links.KIND_PREFIXES = {
    text = { "textDesignerPreset", "ringTextDesignerPreset" }, auradesigner = { "auraDesignerEnabled", "auraDesignerPreset" },
    visibility = { "vis" }, castbar = { "castbar" }, classpower = { "classPower" },
    portrait = { "portrait" },
    rings = { "frameStyle", "ringSize", "rings", "ringPortrait3D", "ringShow" },
    unitIcons = { "restingIcon", "pvpIcon", "classification", "classDragon", "classBorder" },
    bosslayout = { "boss" },
}

function Links.PagePrefixes(kind)
    local src = Links.KIND_SOURCE[kind]
    if src then
        return (DF.SECTION_PREFIXES and DF.SECTION_PREFIXES[src])
            or (DF.SectionRegistry and DF.SectionRegistry[src]) or {}
    end
    return Links.KIND_PREFIXES[kind] or {}
end













local BORDER_PREFIXES = { "frameBorder", "frameShowBorder" }

local FRAME_WITHOUT = { "frameBorder", "frameShowBorder", "frameStyle" }

Links.ELEMENTS = {
    { id = "frame",        kind = "frame",        title = "Frame",           layout = false, without = FRAME_WITHOUT },
    { id = "border",       kind = "frame",        title = "Border",          layout = false, only = BORDER_PREFIXES },


    { id = "rings",        kind = "rings",        title = "Frame Style",     layout = true },
    { id = "visibility",   kind = "visibility",   title = "Visibility",      layout = false },
    { id = "tooltips",     kind = "tooltips",     title = "Tooltips",        layout = true, mirror = false },
    { id = "fading",       kind = "fading",       title = "Fading",          layout = false },
    { id = "portrait",     kind = "portrait",     title = "Portrait",        layout = true },
    { id = "health",       kind = "health",       title = "Health Bar",      layout = true },
    { id = "resource",     kind = "resource",     title = "Resource Bar",    layout = true },
    { id = "absorbs",      kind = "absorbs",      title = "Absorbs",         layout = true, mirror = false },
    { id = "healpred",     kind = "healpred",     title = "Heal Prediction", layout = true, mirror = false },
    { id = "castbar",      kind = "castbar",      title = "Cast Bar",        layout = true },
    { id = "classpower",   kind = "classpower",   title = "Class Power",     layout = true },



    { id = "text",         kind = "text",         title = "Text",            layout = true, layoutByFlag = true },
    { id = "buffs",        kind = "buffs",        title = "Buff Bar",        layout = true },
    { id = "debuffs",      kind = "debuffs",      title = "Debuff Bar",      layout = true },
    { id = "defensive",    kind = "defensive",    title = "Defensive Icon",  layout = true },
    { id = "dispel",       kind = "dispel",       title = "Dispel Overlay",  layout = true },
    { id = "auradesigner", kind = "auradesigner", title = "Aura Designer",   layout = false },
    { id = "icons",        kind = "icons",        title = "Icons",           layout = true },
    { id = "unitIcons",    kind = "unitIcons",    title = "Unit Icons",      layout = true },
    { id = "highlights",   kind = "highlights",   title = "Highlights",      layout = false },
    { id = "bosslayout",   kind = "bosslayout",   title = "Boss Layout",     layout = true },
}
Links.BY_ID = {}
Links.BY_KIND = {}
for _, e in ipairs(Links.ELEMENTS) do
    Links.BY_ID[e.id] = e
    Links.BY_KIND[e.kind] = Links.BY_KIND[e.kind] or {}
    local list = Links.BY_KIND[e.kind]
    list[#list + 1] = e
end


function Links.ElementsForKind(kind) return Links.BY_KIND[kind] or {} end

local function StartsWithAny(key, prefixes)
    for _, p in ipairs(prefixes) do
        if key:sub(1, #p) == p then return true end
    end
    return false
end



local function PageOwns(kind, key)
    local prefixes = Links.PagePrefixes(kind)
    if #prefixes == 0 or not StartsWithAny(key, prefixes) then return false end
    if DF.SectionOwnsKey then return DF:SectionOwnsKey(prefixes, key) end
    return true
end



function Links.ElementOwns(elem, key)
    if type(key) ~= "string" or Links.NEVER[key] then return false end
    if not PageOwns(elem.kind, key) then return false end
    if elem.only and not StartsWithAny(key, elem.only) then return false end
    if elem.without and StartsWithAny(key, elem.without) then return false end
    return true
end



local ownerCache, keyCache = {}, {}
function Links.ResetCaches()
    ownerCache, keyCache = {}, {}
end

function Links.OwnerOf(key)
    local hit = ownerCache[key]
    if hit ~= nil then return hit or nil end
    for _, e in ipairs(Links.ELEMENTS) do
        if Links.ElementOwns(e, key) then
            ownerCache[key] = e.id
            return e.id
        end
    end
    ownerCache[key] = false
    return nil
end



function Links.StaticKeys(elemId)
    local list = keyCache[elemId]
    if list then return list end
    list = {}
    local seen = {}
    local function take(t)
        if type(t) ~= "table" then return end
        for k in pairs(t) do
            if not seen[k] and Links.OwnerOf(k) == elemId then
                seen[k] = true
                list[#list + 1] = k
            end
        end
    end
    take(DF.PartyDefaults)
    for _, t in pairs(UF.UnitDefaults or {}) do take(t) end
    tsort(list)
    keyCache[elemId] = list
    return list
end







local LAYOUT_SUFFIXES = {
    "Anchor", "AnchorPos", "Point", "Position", "Side", "Growth", "Orientation",
    "Justify", "JustifyH", "Detached", "AttachTo", "OffsetX", "OffsetY",
}


Links.LOOK_EXCEPTIONS = {
    "ShadowOffsetX", "ShadowOffsetY",
    "BorderOffsetX", "BorderOffsetY",
    "BorderAnimationOffsetX", "BorderAnimationOffsetY",
    "PaddingX", "PaddingY",
}

local function EndsWith(key, suffix)
    return #key >= #suffix and key:sub(-#suffix) == suffix
end


Links.LAYOUT_KEYS = { rings = true }

local function Classify(key)
    if Links.LAYOUT_KEYS[key] then return "layout" end
    for _, s in ipairs(Links.LOOK_EXCEPTIONS) do
        if EndsWith(key, s) then return "look" end
    end
    for _, s in ipairs(LAYOUT_SUFFIXES) do
        if EndsWith(key, s) then return "layout" end
    end


    if key:find("[%l%d][XY]$") then return "layout" end
    return "look"
end


local aspectCache = {}
function Links.Aspect(key)
    if type(key) ~= "string" then return "look" end
    local a = aspectCache[key]
    if not a then
        a = Classify(key)
        aspectCache[key] = a
    end
    return a
end












Links.MIRROR_KEEP = { "Stack", "Duration", "Caster", "DispelSymbol", "ImportantBadge", "IconTimer" }

Links.NEVER_FLIP = { "ShadowOffset", "GradientDirection", "BorderAnimation" }

local function Contains(key, parts)
    for _, p in ipairs(parts) do
        if key:find(p, 1, true) then return true end
    end
    return false
end



local SWAP_MARK = string.char(1)
local function SwapLR(s)
    if not (s:find("LEFT", 1, true) or s:find("RIGHT", 1, true)) then return s end
    return (s:gsub("LEFT", SWAP_MARK):gsub("RIGHT", "LEFT"):gsub(SWAP_MARK, "RIGHT"))
end



function Links.MirrorFlips(key)
    if type(key) ~= "string" or Links.Aspect(key) ~= "layout" then return false end
    if EndsWith(key, "Y") then return false end
    if Contains(key, Links.NEVER_FLIP) or Contains(key, Links.MIRROR_KEEP) then return false end
    return true
end



function Links.MirrorRings(list)
    local out = {}
    for i, ring in ipairs(list) do
        local r = {}
        for k, v in pairs(ring) do r[k] = v end
        r.sections = {}
        for j, sec in ipairs(type(ring.sections) == "table" and ring.sections or {}) do
            local s = {}
            for k, v in pairs(sec) do s[k] = v end
            if type(s.position) == "string" then s.position = SwapLR(s.position) end
            s.reverse = (not s.reverse) or nil
            r.sections[j] = s
        end
        out[i] = r
    end
    return out
end

function Links.Mirror(key, v)
    if not Links.MirrorFlips(key) then return v end
    if key == "rings" and type(v) == "table" then return Links.MirrorRings(v) end
    if type(v) == "string" then return SwapLR(v) end
    if type(v) == "number" and EndsWith(key, "X") then
        if v == 0 then return 0 end
        return -v
    end
    return v
end








Links.CLASSPOWER_UNIT = "player"

local function HasClassPower(ring)
    for _, s in ipairs(type(ring) == "table" and type(ring.sections) == "table" and ring.sections or {}) do
        if type(s) == "table" and s.bar == "CLASSPOWER" then return true end
    end
    return false
end

function Links.RingsFor(list, to, own)
    if type(list) ~= "table" then return list end
    local out, any = {}, false
    if to == Links.CLASSPOWER_UNIT then
        for i, ring in ipairs(list) do
            out[i] = ring
            any = any or HasClassPower(ring)
        end
        if not any and type(own) == "table" then
            for _, ring in ipairs(own) do
                if HasClassPower(ring) then out[#out + 1] = ring end
            end
        end
        return out
    end
    for _, ring in ipairs(list) do
        if HasClassPower(ring) then
            local r, secs = {}, {}
            for k, v in pairs(ring) do r[k] = v end
            for _, s in ipairs(ring.sections) do
                if s.bar ~= "CLASSPOWER" then secs[#secs + 1] = s end
            end
            r.sections = secs
            if #secs > 0 then out[#out + 1] = r end
        else
            out[#out + 1] = ring
        end
    end
    return out
end




local function DeepEqual(a, b)
    if a == b then return true end
    if type(a) ~= "table" or type(b) ~= "table" then return false end
    for k, v in pairs(a) do if not DeepEqual(v, b[k]) then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
end
Links.DeepEqual = DeepEqual

local function Copy(v)
    if type(v) == "table" and DF.DeepCopy then return DF:DeepCopy(v) end
    return v
end

function Links.IsUnit(u)
    for _, x in ipairs(UF.UNITS or {}) do if x == u then return true end end
    return false
end

local function UnitRank(u)
    for i, x in ipairs(UF.UNITS or {}) do if x == u then return i end end
    return 999
end

local function Global(root)
    if type(root.global) ~= "table" then root.global = {} end
    return root.global
end

local function Stored(root, unit)
    if type(root.units) ~= "table" then root.units = {} end
    local t = root.units[unit]
    if type(t) ~= "table" then
        t = {}
        root.units[unit] = t
    end
    return t
end

local function Default(unit, key) return UF:GetUnitDefault(unit, key) end


local function Effective(root, unit, key)
    local v = rawget(Stored(root, unit), key)
    if v == nil then v = Default(unit, key) end
    return v
end


function Links.LiveRoot()
    local db = DF.db
    local t = db and db.unitframes
    return type(t) == "table" and t or nil
end




local function LinkTable(root, create)
    local g = Global(root)
    if type(g.unitLinks) ~= "table" then
        if not create then return nil end
        g.unitLinks = {}
    end
    return g.unitLinks
end


function Links:LinkOf(root, unit)
    local t = root and LinkTable(root, false)
    if not (t and unit) then return nil end
    local own = t[unit]
    if type(own) == "table" and Links.IsUnit(own.to) and own.to ~= unit then
        return own, unit, own.to
    end
    for follower, link in pairs(t) do
        if type(link) == "table" and link.to == unit and Links.IsUnit(follower) and follower ~= unit then
            return link, follower, unit
        end
    end
    return nil
end

function Links:Partner(root, unit)
    local link, follower, leader = self:LinkOf(root, unit)
    if not link then return nil end
    return (follower == unit) and leader or follower
end




function Links.Normalise(elemId, aspects)
    local e = Links.BY_ID[elemId]
    local layout, look = "own", "own"
    if e and type(aspects) == "table" then
        if e.layout and (aspects.layout == "same" or aspects.layout == "mirror") then layout = aspects.layout end
        if layout == "mirror" and e.mirror == false then layout = "same" end
        if aspects.look == "same" then look = "same" end
    end
    return layout, look
end


function Links.CanMirror(elemId)
    local e = Links.BY_ID[elemId]
    return (e and e.layout and e.mirror ~= false) and true or false
end


function Links.IsDefaultElement(elemId)
    return Links.DEFAULT.elements[elemId] ~= nil
end

function Links:Aspects(root, unit, elemId)
    local link = self:LinkOf(root, unit)
    if not link or type(link.elements) ~= "table" then return "own", "own" end
    return Links.Normalise(elemId, link.elements[elemId])
end


function Links:ElementLinked(root, unit, elemId)
    local layout, look = self:Aspects(root, unit, elemId)
    return layout ~= "own" or look ~= "own"
end












function Links.WriteKey(root, from, to, dst, key, mode)
    local v = Effective(root, from, key)
    if mode == "mirror" then v = Links.Mirror(key, v) end
    if key == "rings" then v = Links.RingsFor(v, to, Effective(root, to, key)) end
    local cur = rawget(dst, key)
    if v == nil or DeepEqual(v, Default(to, key)) then
        if cur ~= nil then
            dst[key] = nil
            return true
        end
        return false
    end
    if DeepEqual(v, cur) then return false end
    dst[key] = Copy(v)
    return true
end

function Links:ApplyFrom(root, from)
    if type(root) ~= "table" then return 0 end
    local link, follower, leader = self:LinkOf(root, from)
    if not link then return 0 end
    local to = (follower == from) and leader or follower
    local elements = type(link.elements) == "table" and link.elements or {}
    local except = type(link.except) == "table" and link.except or nil


    local modes, any = {}, false
    for id in pairs(elements) do
        local layout, look = Links.Normalise(id, elements[id])
        if layout ~= "own" or look ~= "own" then
            modes[id] = { layout = layout, look = look }
            any = true
        end
    end
    if not any then return 0, to end

    local src, dst = Stored(root, from), Stored(root, to)
    local keys = {}
    for id in pairs(modes) do
        for _, k in ipairs(Links.StaticKeys(id)) do keys[k] = id end
    end
    for _, t in ipairs({ src, dst }) do
        for k in pairs(t) do
            local id = type(k) == "string" and Links.OwnerOf(k)
            if id and modes[id] then keys[k] = id end
        end
    end

    local changed = 0
    for key, id in pairs(keys) do
        if not (Links.NEVER[key] or (except and except[key])) then
            local m = modes[id]
            local mode = (Links.Aspect(key) == "layout") and m.layout or m.look
            if mode ~= "own" and Links.WriteKey(root, from, to, dst, key, mode) then
                changed = changed + 1
            end
        end
    end
    return changed, to
end



function Links:PushKey(root, from, key)
    if type(root) ~= "table" or Links.NEVER[key] then return nil end
    local link, follower, leader = self:LinkOf(root, from)
    if not link then return nil end
    if type(link.except) == "table" and link.except[key] then return nil end
    local id = Links.OwnerOf(key)
    if not (id and type(link.elements) == "table") then return nil end
    local layout, look = Links.Normalise(id, link.elements[id])
    local mode = (Links.Aspect(key) == "layout") and layout or look
    if mode == "own" then return nil end
    local to = (follower == from) and leader or follower
    if Links.WriteKey(root, from, to, Stored(root, to), key, mode) then return to end
    return nil
end




local function CleanElements(elements)
    local out = {}
    for id, aspects in pairs(type(elements) == "table" and elements or {}) do
        if Links.BY_ID[id] then
            local layout, look = Links.Normalise(id, aspects)
            if layout ~= "own" or look ~= "own" then out[id] = { layout = layout, look = look } end
        end
    end
    return out
end


function Links:Unlink(root, unit)
    local t = root and LinkTable(root, false)
    if not t then return false end
    local link, follower = self:LinkOf(root, unit)
    if not link then return false end
    t[follower] = nil
    return true
end



function Links:SetLink(root, follower, leader, elements, except)
    if follower == leader or not (Links.IsUnit(follower) and Links.IsUnit(leader)) then return nil end
    local t = LinkTable(root, true)
    self:Unlink(root, follower)
    self:Unlink(root, leader)
    t[follower] = { to = leader, elements = CleanElements(elements) }
    if type(except) == "table" and next(except) then t[follower].except = except end
    return (self:ApplyFrom(root, leader))
end




function Links:SetAll(root, unit, ids, layout, look)
    local link, _, leader = self:LinkOf(root, unit)
    if not link then return nil end
    if type(link.elements) ~= "table" then link.elements = {} end
    for _, id in ipairs(ids or {}) do
        if Links.BY_ID[id] then
            local l, k = Links.Normalise(id, { layout = layout, look = look })
            link.elements[id] = (l ~= "own" or k ~= "own") and { layout = l, look = k } or nil
        end
    end
    return (self:ApplyFrom(root, leader))
end



function Links:SetElement(root, unit, elemId, layout, look)
    local link, _, leader = self:LinkOf(root, unit)
    if not (link and Links.BY_ID[elemId]) then return nil end
    if type(link.elements) ~= "table" then link.elements = {} end
    local l, k = Links.Normalise(elemId, { layout = layout, look = look })
    if l == "own" and k == "own" then
        link.elements[elemId] = nil
    else
        link.elements[elemId] = { layout = l, look = k }
    end
    return (self:ApplyFrom(root, leader))
end







function Links:IsTextMirrored(root, unit)
    local link, follower = self:LinkOf(root, unit)
    if not link or follower ~= unit then return false end
    local layout = Links.Normalise("text", type(link.elements) == "table" and link.elements.text or nil)
    return layout == "mirror"
end













Links.DEFAULT = {
    follower = "target", leader = "player",
    elements = {
        health   = { layout = "mirror", look = "same" },
        resource = { layout = "mirror", look = "same" },
        rings    = { layout = "mirror", look = "own" },
        portrait = { layout = "mirror", look = "same" },
        buffs    = { layout = "mirror", look = "same" },
        debuffs  = { layout = "mirror", look = "same" },
        castbar  = { layout = "mirror", look = "same" },
        text     = { layout = "mirror", look = "same" },
        border   = { layout = "own",    look = "same" },
    },
}





function Links.DeliberateDifferences(follower, leader, elements)
    local out = {}
    for id, aspects in pairs(elements) do
        local layout, look = Links.Normalise(id, aspects)
        for _, key in ipairs(Links.StaticKeys(id)) do
            local mode = (Links.Aspect(key) == "layout") and layout or look
            if mode ~= "own" then
                local want = Default(leader, key)
                if mode == "mirror" then want = Links.Mirror(key, want) end
                if key == "rings" then want = Links.RingsFor(want, follower, Default(follower, key)) end
                if not DeepEqual(want, Default(follower, key)) then out[key] = true end
            end
        end
    end
    return out
end






function Links.StartingElements(follower, leader)
    local d = Links.DEFAULT
    local pair = (follower == d.follower and leader == d.leader) or (follower == d.leader and leader == d.follower)
    if pair then
        return d.elements, Links.DeliberateDifferences(follower, leader, d.elements)
    end
    local els = {}
    for id, aspects in pairs(d.elements) do
        local e = Links.BY_ID[id]
        els[id] = { layout = (e and e.layout and aspects.layout ~= "own") and "same" or "own", look = aspects.look }
    end
    return els, nil
end

function Links:CreateDefault(root)
    local d = Links.DEFAULT
    if self:LinkOf(root, d.follower) or self:LinkOf(root, d.leader) then return false end
    local except = Links.DeliberateDifferences(d.follower, d.leader, d.elements)
    self:SetLink(root, d.follower, d.leader, d.elements, except)
    return true
end





function Links.MirrorDefaults(leaderDefaults, followerDefaults, explicit, elements)
    local n = 0
    for id, aspects in pairs(elements) do
        local layout = Links.Normalise(id, aspects)
        if layout == "mirror" then
            for _, key in ipairs(Links.StaticKeys(id)) do


                if Links.Aspect(key) == "layout" and not Links.LAYOUT_KEYS[key]
                    and not (explicit and explicit[key] ~= nil) then
                    local v = leaderDefaults[key]
                    if v == nil and DF.PartyDefaults then v = DF.PartyDefaults[key] end
                    local m = Links.Mirror(key, v)
                    if v ~= nil and not DeepEqual(m, v) then
                        followerDefaults[key] = m
                        n = n + 1
                    end
                end
            end
        end
    end
    return n
end







function Links:Migrate(root)
    local g = Global(root)
    local sp = g.syncedPages
    if sp == nil then return 0 end
    g.syncedPages = nil
    if type(sp) ~= "table" then return 0 end
    local byPair, order = {}, {}
    for kind, map in pairs(sp) do
        if type(map) == "table" then
            for u, p in pairs(map) do
                if Links.IsUnit(u) and Links.IsUnit(p) and u ~= p and map[p] == u then
                    local a, b = u, p
                    if UnitRank(b) < UnitRank(a) then a, b = b, a end
                    local key = a .. "|" .. b
                    local rec = byPair[key]
                    if not rec then
                        rec = { leader = a, follower = b, kinds = {}, n = 0, key = key }
                        byPair[key] = rec
                        order[#order + 1] = rec
                    end
                    if not rec.kinds[kind] then rec.kinds[kind] = true; rec.n = rec.n + 1 end
                end
            end
        end
    end
    tsort(order, function(x, y)
        if x.n ~= y.n then return x.n > y.n end
        return x.key < y.key
    end)
    local t = LinkTable(root, true)
    local made = 0
    for _, rec in ipairs(order) do
        if not (self:LinkOf(root, rec.leader) or self:LinkOf(root, rec.follower)) then
            local elements = {}
            for kind in pairs(rec.kinds) do
                for _, e in ipairs(Links.ElementsForKind(kind)) do
                    elements[e.id] = { layout = e.layout and "same" or "own", look = "same" }
                end
            end

            t[rec.follower] = { to = rec.leader, elements = CleanElements(elements) }
            made = made + 1
        end
    end
    return made
end













Links.VERSION = 5
function Links:RepairOrientation(root)
    local g = Global(root)
    if (tonumber(g.unitLinksVersion) or 1) >= 2 then return false end
    g.unitLinksVersion = 2
    local t = g.unitLinks
    local d = Links.DEFAULT
    local link = type(t) == "table" and t[d.leader]
    if type(link) == "table" and link.to == d.follower and t[d.follower] == nil then
        t[d.follower] = { to = d.leader, elements = link.elements, except = link.except }
        t[d.leader] = nil
        return true
    end
    return false
end











Links.RETIRED_KEPT_V4 = { "buffOffsetY", "debuffOffsetY" }
function Links:DropRetiredKept(root)
    local g = Global(root)
    if (tonumber(g.unitLinksVersion) or 1) >= 4 then return 0 end
    g.unitLinksVersion = 4
    local d = Links.DEFAULT
    local link, follower, leader = self:LinkOf(root, d.follower)
    local pair = link and ((follower == d.follower and leader == d.leader)
        or (follower == d.leader and leader == d.follower))
    if not pair or type(link.except) ~= "table" then return 0 end
    local differ = type(link.elements) == "table"
        and Links.DeliberateDifferences(follower, leader, link.elements) or {}
    local dropped = 0
    for _, key in ipairs(Links.RETIRED_KEPT_V4) do
        if link.except[key] and not differ[key] then
            link.except[key] = nil
            dropped = dropped + 1
        end
    end

    if next(link.except) == nil then link.except = nil end
    return dropped
end






function Links:AddRingsToDefault(root)
    local g = Global(root)
    if (tonumber(g.unitLinksVersion) or 1) >= 5 then return false end
    g.unitLinksVersion = 5
    local d = Links.DEFAULT
    local link, follower, leader = self:LinkOf(root, d.follower)
    local pair = link and ((follower == d.follower and leader == d.leader)
        or (follower == d.leader and leader == d.follower))
    if not pair then return false end
    if type(link.elements) ~= "table" then link.elements = {} end
    local cur = link.elements.rings
    link.elements.rings = { layout = "mirror", look = (type(cur) == "table" and cur.look == "same") and "same" or "own" }
    local v = Links.RingsFor(Links.Mirror("rings", Effective(root, leader, "rings")), follower,
        Effective(root, follower, "rings"))
    local dst = Stored(root, follower)
    if DeepEqual(v, Default(follower, "rings")) then dst.rings = nil else dst.rings = Copy(v) end
    return true
end





function Links:Ensure(root)
    if type(root) ~= "table" then return end
    local g = Global(root)
    local first = (g.unitLinks == nil)
    if type(g.unitLinks) ~= "table" then g.unitLinks = {} end
    self:Migrate(root)
    self:RepairOrientation(root)
    self:DropRetiredKept(root)
    self:AddRingsToDefault(root)
    if first then self:CreateDefault(root) end
end




function UF:IsTextMirrored(unit)
    local root = Links.LiveRoot()
    return root and Links:IsTextMirrored(root, unit) or false
end
