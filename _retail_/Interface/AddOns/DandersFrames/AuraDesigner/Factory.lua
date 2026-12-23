local addonName, DF = ...


























local pairs, ipairs, type = pairs, ipairs, type
local tostring, tconcat, tsort = tostring, table.concat, table.sort
local slower = string.lower
local wipe = wipe

DF.AuraDesigner = DF.AuraDesigner or {}
DF.AuraDesigner.Factory = DF.AuraDesigner.Factory or {}
local Factory = DF.AuraDesigner.Factory

local DBG = "AD"







local OTHER_PREFIX = "other:"







local otherIdentWarned = {}




local function warnOtherUnresolved(auraName, where)
    if not otherIdentWarned[auraName] then
        otherIdentWarned[auraName] = true
        if DF:DebugActive(DBG) then
            DF:DebugWarn(DBG, "%s aura %s has no resolvable spell identity (expected a SpellDB spell name, a #<id> key, or a live filter reference); skipping",
                where or "Other Buffs", tostring(auraName))
        end
    end
end








function DF:UseFactoryForAD(frame, db)
    return DF.AuraContainer and DF.AuraContainer.IsSupported()
        and not DF:FrameInTestScope(frame, "any")
end




function DF:FactoryOwnsAD(db)
    return (DF.AuraContainer and DF.AuraContainer.IsSupported()) or false
end



















local AD_FILTER_PREFIX = "@"
local adFilterRefCache, adFilterRefCacheVer = {}, -1




function DF:ParseADFilterRef(name)
    if type(name) ~= "string" or name:sub(1, 1) ~= AD_FILTER_PREFIX then return nil end
    local presetKey = name:match("^@preset:(.+)$")
    if presetKey then return "preset", presetKey end
    local customID = name:match("^@custom:(.+)$")
    if customID then return "custom", customID end
    return nil
end


function DF:MakeADFilterRef(kind, key)
    if kind ~= "preset" and kind ~= "custom" then return nil end
    if key == nil or key == "" then return nil end
    return AD_FILTER_PREFIX .. kind .. ":" .. tostring(key)
end






function DF:ADFilterRefDisplayName(name)
    local kind, key = DF:ParseADFilterRef(name)
    if not kind then return nil end
    local R = DF.FilterRegistry
    local L = DF.L
    if kind == "preset" then
        if R and R.Categories then
            for _, cat in ipairs(R.Categories) do
                if cat.key == key then return L[cat.name] or cat.name end
            end
        end
        return key
    end
    local cf = R and R.GetCustomFilter and R:GetCustomFilter(key)
    return (cf and cf.name) or L["Deleted Filter"]
end

function DF:ResolveADFilterRef(name)
    local kind, key = DF:ParseADFilterRef(name)
    if not kind then return nil end
    local ver = DF.auraLayoutVersion or 0
    if adFilterRefCacheVer ~= ver then
        adFilterRefCache = {}
        adFilterRefCacheVer = ver
    end
    local hit = adFilterRefCache[name]
    if hit ~= nil then

        if hit == false then return nil end
        return hit
    end
    local R = DF.FilterRegistry
    local res = R and R.ResolveSelection and R:ResolveSelection(
        (kind == "preset") and { presets = { [key] = true }, customs = {} }
                            or { presets = {}, customs = { [key] = true } }, false)



    if res and res.kind == "include" and res.map and next(res.map) then
        local out = { includeSpellIDs = res.map }
        adFilterRefCache[name] = out
        return out
    end
    adFilterRefCache[name] = false
    return nil
end































local function narrowByPlacementMutes(out, indicator)
    local mutes = type(indicator) == "table" and indicator.mutedSpellIDs
    if type(mutes) ~= "table" or not next(mutes) then return out end
    local src = out and out.includeSpellIDs
    if type(src) ~= "table" then return out end
    local kept, n = {}, 0
    for id in pairs(src) do
        if not mutes[id] then kept[id] = true; n = n + 1 end
    end








    if n == 0 then return nil, true end
    return { includeSpellIDs = kept }
end












function DF:ADPlacementTracksNothing(spec, auraName, indicator)
    if type(indicator) ~= "table" or type(indicator.mutedSpellIDs) ~= "table" then return false end
    local _, mutedEmpty = DF:BuildADIdentityFilters(spec, auraName, indicator)
    return mutedEmpty and true or false
end

function DF:BuildADIdentityFilters(spec, auraName, indicator)






    local Adapter = DF.AuraDesigner and DF.AuraDesigner.Adapter
    local ids = Adapter and Adapter.GetAuraSpellIDs and Adapter:GetAuraSpellIDs(spec, auraName)
    local map
    if ids then
        for _, id in ipairs(ids) do
            map = map or {}
            map[id] = true
        end
    end
    if map then return narrowByPlacementMutes({ includeSpellIDs = map }, indicator) end




    local adHocID = type(auraName) == "string" and auraName:match("^#(%d+)$")
    if adHocID then



        return narrowByPlacementMutes({ includeSpellIDs = { [tonumber(adHocID)] = true } }, indicator)
    end





    local fref = DF.ResolveADFilterRef and DF:ResolveADFilterRef(auraName)
    if fref then return narrowByPlacementMutes(fref, indicator) end












    local R = DF.FilterRegistry
    local rec = R and R.GetSpellByName and R:GetSpellByName(auraName)
    if rec then
        map = { [rec.id] = true }
        if rec.alts then
            for _, altID in ipairs(rec.alts) do
                map[altID] = true
            end
        end
        return narrowByPlacementMutes({ includeSpellIDs = map }, indicator)
    end
    return nil
end













































local fgroupResCache = setmetatable({}, { __mode = "k" })


local function resolveFilterGroup(R, group)
    local ver = DF.auraLayoutVersion or 0
    local c = fgroupResCache[group]
    if c and c.version == ver then return c.res, c.sig end
    local res = R:ResolveSelection(group.filterSelection, false)
    local sig = R:SelectionSignature(group.filterSelection, false, res)
    fgroupResCache[group] = { version = ver, res = res, sig = sig }
    return res, sig
end
































local AD_MAX_CONDITION_GROUPS = 5
local AD_MAX_CHAIN_LINKS      = 9


local function groupIdentity(spec, entries)
    if type(entries) ~= "table" then return nil end
    local map
    for _, name in ipairs(entries) do
        local f = DF:BuildADIdentityFilters(spec, name)
        if f and f.includeSpellIDs then
            map = map or {}
            for id in pairs(f.includeSpellIDs) do map[id] = true end
        end
    end
    return map
end













local function distributeTerms(terms, cap)
    local total = 1
    for _, t in ipairs(terms) do
        total = total * #t
        if total > cap then return nil, total end
    end
    local clauses, idx = {}, {}
    for i = 1, #terms do idx[i] = 1 end
    while true do
        local map = {}
        for i = 1, #terms do
            for id in pairs(terms[i][idx[i]]) do map[id] = true end
        end
        clauses[#clauses + 1] = map

        local i = #terms
        while i >= 1 do
            idx[i] = idx[i] + 1
            if idx[i] <= #terms[i] then break end
            idx[i] = 1
            i = i - 1
        end
        if i < 1 then break end
    end
    return clauses, total
end

























local function resolveConditions(spec, typeCfg, isSpecPool)
    if isSpecPool == false then spec = nil end
    local c = typeCfg.conditions
    if type(c) ~= "table" or type(c.groups) ~= "table" then return nil end
    local groups = {}
    for _, g in ipairs(c.groups) do
        if #groups >= AD_MAX_CONDITION_GROUPS then break end





        if type(g) ~= "table" or type(g.triggers) ~= "table" then return nil end
        if #g.triggers > 0 then groups[#groups + 1] = g end
    end















    if #groups < 2 then return nil end

    if c.mode == "ALL" then
        local links = {}
        for _, g in ipairs(groups) do
            local map = groupIdentity(spec, g.triggers)
            if not map or not next(map) then return nil end
            links[#links + 1] = map
        end
        return links, #links
    elseif c.mode == "ANY" then
        local terms = {}
        for _, g in ipairs(groups) do
            local t = {}
            for _, name in ipairs(g.triggers) do
                local f = DF:BuildADIdentityFilters(spec, name)


                if not (f and f.includeSpellIDs and next(f.includeSpellIDs)) then return nil end
                t[#t + 1] = f.includeSpellIDs
            end
            terms[#terms + 1] = t
        end
        return distributeTerms(terms, AD_MAX_CHAIN_LINKS)
    end
    return nil
end





local function unionIdentity(spec, auraName, typeCfg)
    local triggers = typeCfg.triggers
    local map





    local links = resolveConditions(spec, typeCfg)
    if links then
        for _, m in ipairs(links) do
            map = map or {}
            for id in pairs(m) do map[id] = true end
        end
        return map
    end









    local sawMuted
    if triggers and #triggers > 0 then
        for _, name in ipairs(triggers) do
            local f, mutedEmpty = DF:BuildADIdentityFilters(spec, name, typeCfg)
            if f and f.includeSpellIDs then
                map = map or {}
                for id in pairs(f.includeSpellIDs) do map[id] = true end
            end
            sawMuted = sawMuted or mutedEmpty
        end
    else
        local f, mutedEmpty = DF:BuildADIdentityFilters(spec, auraName, typeCfg)
        if f then map = f.includeSpellIDs end
        sawMuted = mutedEmpty
    end
    return map, ((not map) and sawMuted) or nil
end



local function auraHasTrackedIndicator(auraCfg, isMe)
    if type(auraCfg) ~= "table" then return false end
    local shown = Factory.ADGate.shown
    local inds = auraCfg.indicators
    if inds then
        for _, ind in ipairs(inds) do


            if ind.enabled ~= false and not ind.othersOnly and shown(ind, isMe)
                and (ind.type == "bar" or not ind.showWhenMissing) then return true end
        end
    end
    local hb, bg, bd = auraCfg.healthbar, auraCfg.background, auraCfg.border
    if hb and hb.enabled ~= false and not hb.othersOnly and not hb.showWhenMissing and shown(hb, isMe) then return true end
    if bg and bg.enabled ~= false and not bg.othersOnly and not bg.showWhenMissing and shown(bg, isMe) then return true end
    if bd and bd.enabled ~= false and not bd.othersOnly and not bd.showWhenMissing and shown(bd, isMe) then return true end


    local nt, ht = auraCfg.nametext, auraCfg.healthtext
    if nt and nt.enabled ~= false and not nt.othersOnly and nt.color and not nt.showWhenMissing and shown(nt, isMe) then return true end
    if ht and ht.enabled ~= false and not ht.othersOnly and ht.color and not ht.showWhenMissing and shown(ht, isMe) then return true end
    return false
end












local AD_FRAME_EFFECT_KEYS = { "healthbar", "background", "border", "nametext", "healthtext" }

local function unionTrackedIdentity(spec, auraName, auraCfg, out, isMe)
    if type(auraCfg) ~= "table" then return out end
    local shown = Factory.ADGate.shown
    local function add(cfg)
        local map = unionIdentity(spec, auraName, cfg)
        if not map then return end
        out = out or {}
        for id in pairs(map) do out[id] = true end
    end
    local inds = auraCfg.indicators
    if inds then
        for _, ind in ipairs(inds) do


            if ind.enabled ~= false and not ind.othersOnly and shown(ind, isMe)
                and (ind.type == "bar" or not ind.showWhenMissing) then
                add(ind)
            end
        end
    end
    for _, key in ipairs(AD_FRAME_EFFECT_KEYS) do
        local c = auraCfg[key]
        if type(c) == "table" and c.enabled ~= false and not c.othersOnly
            and not c.showWhenMissing and shown(c, isMe) then

            if (key ~= "nametext" and key ~= "healthtext") or c.color then
                add(c)
            end
        end
    end
    return out
end

function DF:GetADTrackedSpellIDs(frame, db)
    if not frame then return nil end


    if not (DF.IsAuraDesignerEnabled and DF:IsAuraDesignerEnabled(frame)) then return nil end
    if not (DF.FactoryOwnsAD and DF:FactoryOwnsAD(db)) then return nil end






    local adDB = DF.ResolveAuraDesigner and DF:ResolveAuraDesigner(frame)
    if not adDB then return nil end


    local Engine = DF.AuraDesigner and DF.AuraDesigner.Engine
    local spec = Engine and Engine.ResolveSpec and Engine:ResolveSpec(adDB)
    if not spec then return nil end

    local specAuras = adDB.auras and adDB.auras[spec]










    local Adapter = DF.AuraDesigner and DF.AuraDesigner.Adapter
    local onOwnFrame = frame.unit and DF.UnitIsUnit(frame.unit, "player")

    local isMe = Factory.ADGate.frameIsMe(frame)
    local union, mineOnly
    if specAuras then
        for auraName, auraCfg in pairs(specAuras) do
            local selfOnly = onOwnFrame and Adapter and Adapter.IsSelfOnlyAura
                and Adapter:IsSelfOnlyAura(spec, auraName)
            if selfOnly then
                union = unionTrackedIdentity(spec, auraName, auraCfg, union, isMe)
            else
                mineOnly = unionTrackedIdentity(spec, auraName, auraCfg, mineOnly, isMe)
            end
        end
    end





    local otherAuras = adDB.otherAuras
    if otherAuras then
        for auraName, auraCfg in pairs(otherAuras) do




            local added = false
            local probe = unionTrackedIdentity(nil, auraName, auraCfg, nil, isMe)
            if probe and next(probe) then
                added = true
                union = union or {}
                for id in pairs(probe) do union[id] = true end
            end


            if not added and auraHasTrackedIndicator(auraCfg, isMe) then
                warnOtherUnresolved(auraName)
            end
        end
    end















    local R = DF.FilterRegistry
    if R then
        local specGroups = adDB.layoutGroups and adDB.layoutGroups[spec]
        for g = 1, 2 do
            local groups = (g == 1) and specGroups or adDB.otherLayoutGroups
            if groups then
                for _, group in ipairs(groups) do
                    if type(group) == "table" and group.kind == "filter" and group.enabled ~= false
                        and not group.othersOnly then
                        local res = resolveFilterGroup(R, group)
                        if res.kind == "include" and res.map then

                            for id in pairs(res.map) do
                                if g == 1 then
                                    mineOnly = mineOnly or {}
                                    mineOnly[id] = true
                                else
                                    union = union or {}
                                    union[id] = true
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    if mineOnly and union then
        for id in pairs(union) do mineOnly[id] = nil end
    end
    if mineOnly and not next(mineOnly) then mineOnly = nil end
    return union, mineOnly
end
















local CLAIMABLE_CATEGORIES = { "boss", "role", "priority", "crowdControl", "raid", "dispellable",
    "important", "raidInCombat", "magic", "curse", "poison", "disease", "bleed" }








local KEEP_IMPORTANT_CATEGORIES = { boss = true, role = true, priority = true }
local GROUP_HIDE_KEYS = {
    "hideBoss", "hideRole", "hidePriority", "hideImportant", "hideRaidInCombat",
    "hideCrowdControl", "hideRaid", "hideDispellable",
    "hideMagic", "hideCurse", "hidePoison", "hideDisease", "hideBleed",
    "hideNonPlayer", "hidePlayer", "hideMine",
}
local MATCH_CATEGORIES = { "boss", "role", "priority", "crowdControl", "raid", "dispellable",
    "important", "raidInCombat", "magic", "curse", "poison", "disease", "bleed",
    "nonPlayer", "fromPlayer", "mine" }
local function groupShowsAllOf(sel, k)
    if sel.hidePermanent then return false end


    if sel.matchAll then
        local n, typed = 0, false
        for i = 1, #MATCH_CATEGORIES do
            local c = MATCH_CATEGORIES[i]
            if sel[c] then
                local isType = c == "magic" or c == "curse" or c == "poison" or c == "disease" or c == "bleed"
                if not (isType and typed) then n = n + 1 end
                if isType then typed = true end
            end
        end
        if n > 1 then return false end
    end
    for i = 1, #GROUP_HIDE_KEYS do
        if sel[GROUP_HIDE_KEYS[i]] then return false end
    end
    if sel.hideLong and not (KEEP_IMPORTANT_CATEGORIES[k] and sel.keepImportant ~= false) then
        return false
    end
    return true
end


local function foldGroupClaims(sel, claimed)
    for i = 1, #CLAIMABLE_CATEGORIES do
        local k = CLAIMABLE_CATEGORIES[i]
        if sel[k] and groupShowsAllOf(sel, k) then
            claimed = claimed or {}
            claimed[k] = true
        end
    end







    if sel.dispellable and (sel.dispellableMode == "ALL" or sel.dispellableMode == "ANY")
        and groupShowsAllOf(sel, "dispellable") then
        claimed = claimed or {}
        claimed.dispellableAll = true
    end
    return claimed
end
function DF:GetClaimedDebuffCategories(frame, db)
    if not frame then return nil end
    if not (DF.IsAuraDesignerEnabled and DF:IsAuraDesignerEnabled(frame)) then return nil end
    if not (DF.FactoryOwnsAD and DF:FactoryOwnsAD(db)) then return nil end






    local adDB = DF.ResolveAuraDesigner and DF:ResolveAuraDesigner(frame)
    if not adDB then return nil end

    local Engine = DF.AuraDesigner and DF.AuraDesigner.Engine
    local spec = Engine and Engine.ResolveSpec and Engine:ResolveSpec(adDB)
    if not spec then return nil end

    local groups = adDB.debuffGroups
    if not groups then return nil end

    local claimed
    for _, group in ipairs(groups) do
        if type(group) == "table" and group.enabled ~= false and type(group.selection) == "table" then
            claimed = foldGroupClaims(group.selection, claimed)
        end
    end
    return claimed
end
























local SELF_ONLY = "selfOnly"

local function poolFilter(cfg, mine)
    if mine == SELF_ONLY then return "HELPFUL" end
    if mine then return "HELPFUL|PLAYER" end
    return (type(cfg) == "table" and cfg.othersOnly) and "HELPFUL|!PLAYER" or "HELPFUL"
end
























local function resolvePoolMode(spec, auraName, frame, mine)
    if not mine then return mine end
    local Adapter = DF.AuraDesigner and DF.AuraDesigner.Adapter
    if not (Adapter and Adapter.IsSelfOnlyAura and Adapter:IsSelfOnlyAura(spec, auraName)) then
        return mine
    end
    local unit = frame and frame.unit
    if unit and DF.UnitIsUnit(unit, "player") then return SELF_ONLY end
    return mine
end



















Factory.ADGate = {}


function Factory.ADGate.shown(cfg, isMe)
    return not (type(cfg) == "table" and cfg.onlyMyFrame) or isMe == true
end








function Factory.ADGate.frameIsMe(frame)
    if not frame then return false end




    if frame.dfIsTestFrame then


        if frame.dfUFPreview then return frame.unit == "player" end
        if frame.dfIsPinnedTestFrame then
            return (not frame.isPinnedBossFrame) and frame.index == 1
        end
        if frame.isRaidFrame then return frame.index == 1 end
        return frame.index == 0
    end
    local unit = frame.unit
    if not unit then return false end
    if unit == "player" then return true end
    local same = DF.UnitIsUnit(unit, "player")
    if same ~= nil then
        frame.dfADIsMe, frame.dfADIsMeUnit = same and true or false, unit
        return same and true or false
    end
    if frame.dfADIsMeUnit == unit then return frame.dfADIsMe and true or false end
    return false
end






local function includeSig(map)
    if not map then return "" end
    local ids = {}
    for id in pairs(map) do ids[#ids + 1] = id end
    tsort(ids)
    return tconcat(ids, ",")
end


local function readADColor(c)
    if type(c) ~= "table" then return 1, 1, 1, 1 end
    return c[1] or c.r or 1, c[2] or c.g or 1, c[3] or c.b or 1, c[4] or c.a or 1
end


local function colSig(c)
    if type(c) ~= "table" then return "" end
    local r, g, b, a = readADColor(c)





    return tostring(r) .. "," .. tostring(g) .. "," .. tostring(b) .. "," .. tostring(a)
end




local function pandemicCapable()
    local AC = DF.AuraContainer
    return (AC and AC.HasPandemic and AC.HasPandemic()) and true or false
end









local function wantsPandemicColor(cfg)
    return (cfg and cfg.pandemicColorEnabled and cfg.pandemicColor and pandemicCapable()) and true or false
end







local function healthbarBlend(mode, blendCfg, a)
    if mode == "replace" then return a end
    return (blendCfg or 0.5) * a
end
























local AD_HEALTHBAR_COVER_OFFSET = -1
local AD_CHAIN_GATE_OFFSET = -3




local AD_TEXT_CHAIN_GATE_OFFSET = 30




























local function gateOwns(sig)
    return (sig and sig ~= "infused") and true or nil
end

local function stampGate(config, src)
    if config and src and gateOwns(src.pihSignal) then config.dfGate = true end
    return config
end


















local function buildOverlayTintConfig(unit, map, r, g, b, blend, levelOffset, filter, opts)
    return {
        unit = unit,
        mode = "overlay",





        filter = filter or "HELPFUL",
        candidateFilters = { includeSpellIDs = map },
        enabled = true,
        frameLevelOffset = levelOffset,
        style = { overlay = { tintColor = { r, g, b, blend },

            tintPandemicColor = opts and opts.pandemicColor or nil,
            sublevel          = opts and opts.sublevel or nil } },
    }
end











local function buildHealthFillConfig(unit, map, r, g, b, alpha, texture, clampTo, filter, opts)
    return {
        unit = unit,
        mode = "overlay",
        filter = filter or "HELPFUL",
        candidateFilters = { includeSpellIDs = map },
        enabled = true,
        frameLevelOffset = (opts and opts.levelOffset) or AD_HEALTHBAR_COVER_OFFSET,
        style = { overlay = { healthFill = {
            texture = texture, color = { r, g, b }, alpha = alpha, clampTo = clampTo,

            pandemicColor = opts and opts.pandemicColor or nil,
        },
            sublevel = opts and opts.sublevel or nil } },
    }
end















local function buildBorderConfig(unit, map, spec, filter, drawAbove, pandemicSpec)
    return {
        unit = unit,
        mode = "overlay",
        filter = filter or "HELPFUL",
        candidateFilters = { includeSpellIDs = map },
        enabled = true,
        frameLevelOffset = (drawAbove ~= false) and 11 or 9,



        adBorderAnim = true,
        style = { border = { spec = spec, pandemicSpec = pandemicSpec } },
    }
end


local TEXT_MIRROR_TYPES = { nametext = "name", healthtext = "health" }







local function buildMirrorHostConfig(unit, map, onHost, filter)
    return {
        unit = unit,
        mode = "overlay",
        filter = filter or "HELPFUL",
        candidateFilters = { includeSpellIDs = map },
        enabled = true,
        frameLevelOffset = 30,
        style = { overlay = { mirrorHost = { onHost = onHost } } },
    }
end








local function buildBorderSpec(frame, borderCfg)
    if not DF.Border then return nil end
    local spec = DF.Border:BuildSpec(borderCfg, "")
    if not spec or spec.enabled == false then return nil end
    if not spec.color then spec.color = { r = 0, g = 0, b = 0, a = 1 } end
    local fdb = DF:GetFrameDB(frame) or {}
    spec.pixelPerfect = fdb.pixelPerfect




    spec.knownWidth  = fdb.frameWidth
    spec.knownHeight = fdb.frameHeight














    return spec
end















local subSigKeys, subSigParts = {}, {}
local function subSig(t, depth)
    depth = depth or 1
    local keys = subSigKeys[depth]
    if not keys then keys = {}; subSigKeys[depth] = keys else wipe(keys) end
    for kk in pairs(t) do keys[#keys + 1] = kk end
    tsort(keys)
    local parts = subSigParts[depth]
    if not parts then parts = {}; subSigParts[depth] = parts else wipe(parts) end
    for _, kk in ipairs(keys) do
        local v = t[kk]
        local tv = type(v)
        if tv == "table" then
            if depth < 4 then
                parts[#parts + 1] = tostring(kk) .. "={" .. subSig(v, depth + 1) .. "}"
            end
        elseif tv ~= "function" and tv ~= "userdata" and tv ~= "thread" then
            parts[#parts + 1] = tostring(kk) .. "=" .. tostring(v)
        end
    end
    return tconcat(parts, ",")
end











local function ppSigToken()
    local ps = DF.GetPixelScale and DF:GetPixelScale()
    return ps and tostring(math.floor(ps * 100000 + 0.5)) or "?"
end

local function borderSpecSig(spec)
    if type(spec) ~= "table" then return "" end
    local keys = {}
    for kk in pairs(spec) do keys[#keys + 1] = kk end
    tsort(keys)
    local parts = { "pps=" .. ppSigToken() }
    for _, kk in ipairs(keys) do
        local v = spec[kk]
        local tv = type(v)
        if tv == "table" then
            parts[#parts + 1] = tostring(kk) .. "={" .. subSig(v) .. "}"
        elseif tv ~= "function" and tv ~= "userdata" and tv ~= "thread" then
            parts[#parts + 1] = tostring(kk) .. "=" .. tostring(v)
        end
    end
    return tconcat(parts, "|")
end











local function borderAnimStructToken(spec)
    local a = spec and spec.animation
    if not a or not a.type or a.type == "NONE" then return "off" end
    return subSig(a)
end



















local function pickWinner(spec, specAuras, otherAuras, typeKey, validate, isMe)
    local bestName, bestCfg, bestMap, bestPrio, bestPool
    local shown = Factory.ADGate.shown
    for pool = 1, 2 do
        local auras = (pool == 1) and specAuras or otherAuras


        local idSpec = (pool == 1) and spec or nil
        if auras then
            for auraName, auraCfg in pairs(auras) do
                local typeCfg = (type(auraCfg) == "table") and auraCfg[typeKey]
                if typeCfg and typeCfg.enabled ~= false and shown(typeCfg, isMe)
                    and (not validate or validate(typeCfg)) then
                    local map, mutedEmpty = unionIdentity(idSpec, auraName, typeCfg)

                    if not map and not mutedEmpty then warnOtherUnresolved(auraName, (pool == 2) and "Other Buffs" or "Spec") end
                    if map then
                        local prio = auraCfg.priority or 5
                        if (not bestName)
                            or prio > bestPrio
                            or (prio == bestPrio and (pool < bestPool
                                or (pool == bestPool and auraName < bestName))) then
                            bestName, bestCfg, bestMap, bestPrio, bestPool = auraName, typeCfg, map, prio, pool
                        end
                    end
                end
            end
        end
    end
    local bestKey = bestName and ((bestPool == 2) and (OTHER_PREFIX .. bestName) or bestName)

    return bestKey, bestCfg, bestMap, bestPrio, bestPool
end



local function destroyEntry(entry)
    if not entry then return end
    local chain = entry.chain
    if chain then
        for i = #chain, 1, -1 do
            if chain[i] then chain[i]:Destroy() end
            chain[i] = nil
        end
        entry.chain = nil
    elseif entry.handle then
        entry.handle:Destroy()
    end
    entry.handle = nil
end



local function teardownExcept(store, keepName)
    for auraName, entry in pairs(store) do
        if auraName ~= keepName then
            destroyEntry(entry)
            store[auraName] = nil
        end
    end
end





















local function chainGateConfig(unit, map, filt, onHost, levelOffset)
    return {
        unit = unit,
        mode = "overlay",
        filter = filt or "HELPFUL",
        candidateFilters = { includeSpellIDs = map },
        enabled = true,








        frameLevelOffset = levelOffset,
        style = { overlay = { mirrorHost = { onHost = onHost } } },
    }
end












local function buildConditionChain(entry, anchor, unit, links, filt, gateOffset)
    entry.chain = {}
    if gateOffset == nil then gateOffset = AD_CHAIN_GATE_OFFSET end
    local function makeLink(i, parent)
        if not parent then return end





        for k = #entry.chain, i, -1 do
            if entry.chain[k] then entry.chain[k]:Destroy() end
            entry.chain[k] = nil
        end
        if entry.chain[#links] == nil then entry.handle = nil end
        if i == #links then
            local cfg = entry.makeVisual(links[i], filt)


            if i > 1 then cfg.parentDrivenVisibility = true end
            local h = DF.AuraContainer:Create(parent, cfg)
            entry.chain[i] = h
            entry.handle = h
            return
        end
        local gcfg = chainGateConfig(unit, links[i], filt,
            function(host)
                if not host or host.dfChainLink then return end
                host.dfChainLink = true
                makeLink(i + 1, host)
            end, gateOffset)
        if i > 1 then gcfg.parentDrivenVisibility = true end
        local h = DF.AuraContainer:Create(parent, gcfg)
        entry.chain[i] = h
    end
    makeLink(1, anchor)
    return entry.chain[1] ~= nil
end















local function dropChainEntry(store, key)
    local e = key and store[key]
    if e and e.chain then destroyEntry(e); store[key] = nil end
end

local function syncConditionChain(store, key, anchor, unit, links, filt, structSig, coSig,
                                  makeVisual, applyStyle, gateOffset)
    if not links then return false end




    local parts = { "chain=" .. #links, structSig, "f=" .. tostring(filt), "u=" .. tostring(unit) }
    for i = 1, #links do parts[#parts + 1] = includeSig(links[i]) end
    local chainSig = tconcat(parts, "|")

    local entry = store[key]
    if not entry then
        entry = { structSig = chainSig, coSig = coSig }
        store[key] = entry
    end








    entry.makeVisual, entry.applyStyle = makeVisual, applyStyle

    if entry.structSig ~= chainSig or not entry.chain then
        destroyEntry(entry)
        entry.structSig, entry.coSig = chainSig, coSig
        buildConditionChain(entry, anchor, unit, links, filt, gateOffset)
    elseif entry.coSig ~= coSig then
        entry.coSig = coSig


        if entry.handle then applyStyle(entry.handle) end
    end
    return true
end



local function teardownExceptSet(store, keepSet)
    for auraName, entry in pairs(store) do
        if not keepSet[auraName] then



            destroyEntry(entry)
            store[auraName] = nil
        end
    end
end





local function releaseBgAnchor(store)
    local a = store.bgAnchor
    if a then
        a:Hide()
        a:ClearAllPoints()
        store.bgAnchor = nil
    end
end




















local function placedKey(keyPrefix, auraName, indicator)
    return keyPrefix .. auraName .. "#" .. tostring(indicator.id)
end

























local function defOf(indicator, key, defs, caller)
    local v = indicator[key]
    if v ~= nil then return v end
    if defs then
        v = defs[key]
        if v ~= nil then return v end
    end
    return caller
end




local function buildPlacedBorderSpec(frame, indicator, hideIcon, knownSize, defs)
    if not DF.Border then return nil end
    local borderEnabled = indicator.ShowBorder
    if borderEnabled == nil then borderEnabled = indicator.borderEnabled end
    if borderEnabled == nil then borderEnabled = indicator.showBorder end
    if borderEnabled == nil then borderEnabled = true end
    if not borderEnabled or hideIcon then return nil end
    local thickness = indicator.BorderSize or indicator.borderThickness or 1
    local inset     = indicator.BorderInset or indicator.borderInset or 0
    local spec = DF.Border:BuildSpec(indicator, "")
    if not spec then return nil end
    spec.enabled = true
    spec.size    = thickness
    spec.inset   = -inset
    if not spec.color then spec.color = { r = 0, g = 0, b = 0, a = 0.8 } end
    local fdb = DF:GetFrameDB(frame) or {}
    spec.pixelPerfect = fdb.pixelPerfect




    spec.renderScale = tonumber(defOf(indicator, "scale", defs, 1)) or 1


    local sz = knownSize or math.max(8, tonumber(defOf(indicator, "size", defs, 24)) or 24)
    spec.knownWidth  = sz
    spec.knownHeight = sz
    return spec
end





local function placedBorderOn(indicator, hideIcon)
    if hideIcon then return false end
    local e = indicator.ShowBorder
    if e == nil then e = indicator.borderEnabled end
    if e == nil then e = indicator.showBorder end
    return e ~= false
end









local PLACED_BORDER_KEYS = {
    "BorderStyle", "BorderTexture", "BorderSize", "borderThickness",
    "BorderInset", "borderInset", "BorderOffsetX", "BorderOffsetY", "BorderBlendMode",
    "BorderGradientEnabled", "BorderGradientDirection",
    "BorderShadowEnabled", "BorderShadowSize", "BorderShadowOffsetX", "BorderShadowOffsetY",


    "BorderAnimationType", "BorderAnimationFrequency", "BorderAnimationParticles",
    "BorderAnimationLength", "BorderAnimationThickness", "BorderAnimationScale",
    "BorderAnimationInset", "BorderAnimationOffsetX", "BorderAnimationOffsetY",
    "BorderAnimationMask", "BorderAnimationSidesAxis", "BorderAnimationCornerLength",
    "BorderAnimationProcStart",



    "BorderAnimationBlendMode",



    "BorderColorSource", "BorderUseClassColor", "BorderUseRoleColor",
}
local PLACED_BORDER_COLOR_KEYS = {
    "BorderColor", "BorderGradientStartColor", "BorderGradientEndColor", "BorderShadowColor",
    "BorderAnimationColor",
}



local placedBorderSigParts = {}
local function placedBorderRawSig(indicator, borderOn)
    if not borderOn then return "" end
    local parts = placedBorderSigParts
    wipe(parts)
    parts[1] = ppSigToken()
    for _, kk in ipairs(PLACED_BORDER_KEYS) do
        parts[#parts + 1] = tostring(indicator[kk])
    end
    for _, kk in ipairs(PLACED_BORDER_COLOR_KEYS) do
        parts[#parts + 1] = colSig(indicator[kk])
    end
    return tconcat(parts, ",")
end











local function rawBorderAnimStructTok(t, borderOn)
    if not borderOn then return "" end
    local ty = t.BorderAnimationType
    if not ty or ty == "NONE" then return "" end
    return "|an=" .. tostring(ty)
        .. "," .. tostring(t.BorderAnimationFrequency)
        .. "," .. tostring(t.BorderAnimationParticles)
        .. "," .. tostring(t.BorderAnimationLength)
        .. "," .. tostring(t.BorderAnimationThickness)
        .. "," .. tostring(t.BorderAnimationScale)
        .. "," .. tostring(t.BorderAnimationInset)
        .. "," .. tostring(t.BorderAnimationOffsetX)
        .. "," .. tostring(t.BorderAnimationOffsetY)
        .. "," .. tostring(t.BorderAnimationMask)
        .. "," .. tostring(t.BorderAnimationSidesAxis)
        .. "," .. tostring(t.BorderAnimationCornerLength)
        .. "," .. tostring(t.BorderAnimationProcStart)
        .. "," .. tostring(t.BorderAnimationBlendMode)
        .. "," .. colSig(t.BorderAnimationColor)
end







local function buildStackSpec(indicator, defOX, defOY, defs)
    local outline = defOf(indicator, "stackOutline", defs, "SHADOW;OUTLINE")
    if outline == "NONE" then outline = "" end
    return {
        show    = true,

        font    = defOf(indicator, "stackFont", defs, "DF Roboto SemiBold"),
        size    = 10 * (tonumber(defOf(indicator, "stackScale", defs, 1)) or 1),
        outline = outline,
        anchor  = defOf(indicator, "stackAnchor", defs, "BOTTOMRIGHT"),
        offsetX = tonumber(defOf(indicator, "stackX", defs, defOX)) or 0,
        offsetY = tonumber(defOf(indicator, "stackY", defs, defOY)) or 0,
        color   = defOf(indicator, "stackColor", defs, nil),
    }
end




local function buildPlacedLayout(indicator, defs)
    return {



        anchor  = (type(indicator.anchor) == "string" and indicator.anchor) or "TOPLEFT",
        offsetX = tonumber(indicator.offsetX) or 0,
        offsetY = tonumber(indicator.offsetY) or 0,
        size    = math.max(8, tonumber(defOf(indicator, "size", defs, 24)) or 24),
        scale   = tonumber(defOf(indicator, "scale", defs, 1)) or 1,
        growth  = "RIGHT_DOWN",
        wrap    = 1,
    }
end
















local function durationHideAboveT(indicator)
    if not indicator.durationHideAboveEnabled then return nil end
    return tonumber(indicator.durationHideAboveThreshold) or 10
end

local function buildDurationTextSpec(indicator, defaultShow, defScale, defColorByTime, defs)
    local showDuration = defOf(indicator, "showDuration", defs, defaultShow)
    if not showDuration then return nil end
    local dOutline = defOf(indicator, "durationOutline", defs, "SHADOW;OUTLINE")
    if dOutline == "NONE" then dOutline = "" end




    local rawCBT = indicator.durationColorByTime
    if rawCBT == nil then rawCBT = defColorByTime end



    local colorMode = DF:ResolveDurationColorMode(rawCBT)
    local colorSpec = DF:GetDurationColorSpec(colorMode)
    local colorByTime = DF:DurationColorUsesBuckets(colorMode)
    local hideAboveT = durationHideAboveT(indicator)








    local fmtValue = indicator.durationFormat or "NUMBER"
    if DF.IsPercentDurationFormat and DF:IsPercentDurationFormat(fmtValue) then hideAboveT = nil end
    local formatter, textFormat
    if DF.GetDurationFormatFields then
        formatter, textFormat = DF:GetDurationFormatFields(fmtValue, hideAboveT, colorByTime)
    end
    return {
        show      = true,
        stableCenter = true,

        font      = defOf(indicator, "durationFont", defs, "DF Roboto SemiBold"),
        size      = 10 * (tonumber(defOf(indicator, "durationScale", defs, defScale)) or 1),
        outline   = dOutline,
        anchor    = defOf(indicator, "durationAnchor", defs, "CENTER"),
        offsetX   = tonumber(defOf(indicator, "durationX", defs, 0)) or 0,
        offsetY   = tonumber(defOf(indicator, "durationY", defs, 0)) or 0,
        formatter = formatter,
        textFormat = textFormat,


        color     = (not colorSpec) and defOf(indicator, "durationColor", defs, nil) or nil,
        colorCurve   = colorSpec and colorSpec.curve or nil,
        colorProperty = colorSpec and colorSpec.property or nil,





        zeroText  = (indicator.durationHideOnPermanent ~= false) and "" or nil,



        updateInterval = (DF.GetAuraDurationUpdateInterval and DF:GetAuraDurationUpdateInterval()) or nil,
    }
end








local function durationFmtKey(indicator, defaultShow, defColorByTime, defs)
    local showDuration = defOf(indicator, "showDuration", defs, defaultShow)
    if not showDuration then return "" end




    local rawCBT = indicator.durationColorByTime
    if rawCBT == nil then rawCBT = defColorByTime end
    local colorMode = DF:ResolveDurationColorMode(rawCBT)
    local hideAboveT = durationHideAboveT(indicator)



    local fmtValue = indicator.durationFormat or "NUMBER"
    if DF.IsPercentDurationFormat and DF:IsPercentDurationFormat(fmtValue) then hideAboveT = nil end



    local updateIv = DF.GetAuraDurationUpdateInterval and DF:GetAuraDurationUpdateInterval()
    return fmtValue


        .. DF:GetDurationColorSig(colorMode)
        .. (hideAboveT and (":H" .. tostring(hideAboveT)) or "")




        .. (indicator.durationHideOnPermanent == false and ":P0" or "")
        .. (updateIv and (":U" .. tostring(updateIv)) or "")
end


























local function alertElemMode(indicator) return DF.Expiration:Mode(indicator) end



local function alertElemStructKey(indicator, geom)
    return DF.Expiration:StructSig(indicator, geom or { baseSize = indicator.size })
end












local PANDEMIC_CTX = { iconMode = true }
local function pandemicSpec(rec)
    return DF.Pandemic and DF.Pandemic:BuildSpec(rec, nil, PANDEMIC_CTX) or nil
end



local function pandemicStructKey(rec)
    return DF.Pandemic and DF.Pandemic:StructSig(rec, nil) or ""
end
local function pandemicCoKey(rec)
    return DF.Pandemic and DF.Pandemic:CoSig(rec, nil) or ""
end










local function resolveDefCBT(adDB)
    local d = adDB and adDB.defaults
    if type(d) == "table" and d.durationColorByTime ~= nil then
        return d.durationColorByTime and true or false
    end



    return true
end











local function borderArtInset(borderSpec)
    if DF.Border and DF.Border.SnapThickness then
        return DF.Border:SnapThickness(borderSpec.size, borderSpec.pixelPerfect, borderSpec.renderScale)
    end
    return borderSpec.size
end





local function buildPlacedStyle(indicator, isSquare, borderSpec, defs)
    local hideIcon = defOf(indicator, "hideIcon", defs, false) and true or false
    local style = {}

    if isSquare then









        local r, g, b = readADColor(indicator.color)
        local inset = borderSpec and borderArtInset(borderSpec) or 0
        style.square = { show = not hideIcon, color = { r, g, b, 1 }, inset = inset }
    else








        local inset = borderSpec and borderArtInset(borderSpec) or 0










        local staticID = tonumber(indicator.staticSpellID)
        style.icon = { show = not hideIcon, inset = inset, staticSpellID = staticID }
    end





    local hideSwipe = defOf(indicator, "hideSwipe", defs, false) and true or false

    style.cooldown = { show = true, swipe = (not hideSwipe) and (not hideIcon), reverse = true, numbers = false }




    style.duration = buildDurationTextSpec(indicator, true, 1.2, defs.cbt, defs)



    local showStacks = defOf(indicator, "showStacks", defs, true)
    if showStacks then style.stacks = buildStackSpec(indicator, 2, -2, defs) end

    if borderSpec then style.border = { spec = borderSpec } end






    style.bar = DF.BuildDurationBarSpec and DF:BuildDurationBarSpec(indicator, "durationBar") or nil




    style.pandemic = pandemicSpec(indicator)



    return style
end







local function testEntryForMap(map)
    local id = map and next(map)
    if not id then return nil end
    local name
    if C_Spell and C_Spell.GetSpellName then
        local ok, nm = pcall(C_Spell.GetSpellName, id)
        if ok then name = nm end
    end
    local icon
    if C_Spell and C_Spell.GetSpellTexture then
        local ok, tex = pcall(C_Spell.GetSpellTexture, id)
        if ok then icon = tex end
    end
    return { { spellID = id, name = name, icon = icon, duration = 12, stacks = 0 } }
end




















local STRATA_VALID = { MEDIUM = true, HIGH = true }




local function resolveStrata(indicator, defStrata)
    local s = indicator and indicator.frameStrata
    if type(s) == "string" then
        return STRATA_VALID[s] and s or nil
    end
    return defStrata
end









local function resolveLevel(indicator, defLevel)
    return tonumber(indicator and indicator.frameLevel) or defLevel or 40
end























local function defStr(v)  return (type(v) == "string" and v ~= "") and v or nil end
local function defBool(v) if v == nil then return nil end return v and true or false end

local function resolveDefs(adDB)
    local d = adDB and adDB.defaults
    if type(d) ~= "table" then d = nil end
    local strata = d and d.indicatorFrameStrata
    local t = {
        cbt    = resolveDefCBT(adDB),
        level  = (d and tonumber(d.indicatorFrameLevel)) or 40,
        strata = (type(strata) == "string" and STRATA_VALID[strata]) and strata or nil,


        size  = (d and tonumber(d.iconSize)) or 24,
        scale = (d and tonumber(d.iconScale)) or 1,








        showDuration = d and defBool(d.showDuration),
        showStacks   = d and defBool(d.showStacks),
        hideSwipe    = d and defBool(d.hideSwipe),
        hideIcon     = d and defBool(d.hideIcon),


        durationFont    = (d and defStr(d.durationFont)) or "DF Roboto SemiBold",
        durationScale   = d and tonumber(d.durationScale) or nil,
        durationOutline = (d and defStr(d.durationOutline)) or "SHADOW;OUTLINE",
        durationAnchor  = (d and defStr(d.durationAnchor)) or "CENTER",
        durationX       = (d and tonumber(d.durationX)) or 0,
        durationY       = (d and tonumber(d.durationY)) or 0,
        durationColor   = d and d.durationColor or nil,



        stackFont    = (d and defStr(d.stackFont)) or "DF Roboto SemiBold",
        stackScale   = (d and tonumber(d.stackScale)) or 1,
        stackOutline = (d and defStr(d.stackOutline)) or "SHADOW;OUTLINE",
        stackAnchor  = (d and defStr(d.stackAnchor)) or "BOTTOMRIGHT",
        stackX       = d and tonumber(d.stackX) or nil,
        stackY       = d and tonumber(d.stackY) or nil,
        stackColor   = d and d.stackColor or nil,
    }








    t.barText = {
        durationFont    = t.durationFont,
        durationScale   = t.durationScale,
        durationOutline = t.durationOutline,
        durationAnchor  = t.durationAnchor,
        durationX       = t.durationX,
        durationY       = t.durationY,
    }
    return t
end
Factory.ResolveDefaults = resolveDefs












local function adTooltipsOn(frame, key)
    if not frame then return false end
    local db = DF.GetFrameDB and DF:GetFrameDB(frame)
    return (db and db[key]) and true or false
end









local function adTooltipSig(frame)
    local db = (DF.GetFrameDB and DF:GetFrameDB(frame)) or {}
    return "|tt=" .. (db.tooltipADGroupsEnabled and "g" or "")
                  .. (db.tooltipADIndicatorsEnabled and "i" or "")
                  .. (db.tooltipADBarsEnabled and "b" or "")
end

local function buildPlacedConfig(frame, unit, map, indicator, isSquare, borderSpec, defs, mine)
    return {



        dfGate = gateOwns(indicator.pihSignal),
        unit = unit,
        mode = "row",
        max = 1,





        singleSlot = true,
        filter = poolFilter(indicator, mine),
        candidateFilters = { includeSpellIDs = map },
        testEntries = testEntryForMap(map),
        enabled = true,
        tooltips = adTooltipsOn(frame, "tooltipADIndicatorsEnabled"),





        adBorderAnim = true,
        frameLevelOffset = resolveLevel(indicator, defs.level),
        frameStrata = resolveStrata(indicator, defs.strata),
        layout = buildPlacedLayout(indicator, defs),
        style = buildPlacedStyle(indicator, isSquare, borderSpec, defs),
    }
end














local function placedStructSig(isSquare, hideIcon, showStacks, showDuration, borderOn, indicator, defs)




    local staticArt = (not isSquare) and tonumber(indicator.staticSpellID) and true or false
    return (isSquare and "sq" or "ic")








        .. "|" .. (staticArt and "sa" or "")
        .. "|" .. (hideIcon and "hi" or "")
        .. "|" .. (showStacks and "st" or "")
        .. "|" .. (showDuration and "du" or "")
        .. "|" .. (borderOn and "bd" or "")
        .. "|fl=" .. tostring(resolveLevel(indicator, defs.level))
        .. "|fs=" .. tostring(resolveStrata(indicator, defs.strata) or "")













        .. "|" .. (indicator.durationBarEnabled == true and "bar" or "")



        .. "|pd=" .. pandemicStructKey(indicator)



        .. rawBorderAnimStructTok(indicator, borderOn)
end











local function placedTuningSig(map, filt)
    return includeSig(map) .. "|f=" .. tostring(filt or "")
end




local function placedCoSig(indicator, isSquare, borderOn, alpha, defs)
    local parts = {















        "df=" .. durationFmtKey(indicator, true, defs and defs.cbt, defs),



        "sz=" .. tostring(math.max(8, tonumber(defOf(indicator, "size", defs, 24)) or 24)),
        "sc=" .. tostring(tonumber(defOf(indicator, "scale", defs, 1)) or 1),
        "an=" .. tostring(indicator.anchor or "TOPLEFT"),
        "ox=" .. tostring(tonumber(indicator.offsetX) or 0),
        "oy=" .. tostring(tonumber(indicator.offsetY) or 0),
        "al=" .. tostring(alpha),
        "sw=" .. tostring(defOf(indicator, "hideSwipe", defs, false) and 1 or 0),
        "du=" .. tconcat({
            tostring(defOf(indicator, "showDuration", defs, true) and 1 or 0),
            tostring(defOf(indicator, "durationFont", defs, nil)),
            tostring(defOf(indicator, "durationScale", defs, nil)),
            tostring(defOf(indicator, "durationOutline", defs, nil)),
            tostring(defOf(indicator, "durationAnchor", defs, nil)),
            tostring(defOf(indicator, "durationX", defs, nil)),
            tostring(defOf(indicator, "durationY", defs, nil)),




            tostring(indicator.durationColorByTime),
            colSig(defOf(indicator, "durationColor", defs, nil)),
        }, ","),
        "stk=" .. tconcat({
            tostring(defOf(indicator, "stackFont", defs, nil)),
            tostring(defOf(indicator, "stackScale", defs, nil)),
            tostring(defOf(indicator, "stackOutline", defs, nil)),
            tostring(defOf(indicator, "stackAnchor", defs, nil)),
            tostring(defOf(indicator, "stackX", defs, nil)),
            tostring(defOf(indicator, "stackY", defs, nil)),
            colSig(defOf(indicator, "stackColor", defs, nil)),
        }, ","),
        "bd=" .. placedBorderRawSig(indicator, borderOn),



        "bar=" .. (indicator.durationBarEnabled == true and tconcat({
            tostring(indicator.durationBarTexture),
            tostring(indicator.durationBarColorMode or "STATIC"),
            colSig(indicator.durationBarColor), colSig(indicator.durationBarBGColor),
            tostring(indicator.durationBarReverseFill and 1 or 0),












            tostring(indicator.durationBarPosition or "BOTTOM"),
            tostring(tonumber(indicator.durationBarHeight) or 4),
            tostring(tonumber(indicator.durationBarGap) or 1),
        }, ",") or ""),



        "pd=" .. pandemicCoKey(indicator),


    }
    if isSquare then
        local r, g, b = readADColor(indicator.color)
        parts[#parts + 1] = "co=" .. tconcat({ tostring(r), tostring(g), tostring(b) }, ",")
    end
    return tconcat(parts, "|")
end











local function applyPlacedAlpha(handle, alpha)
    handle._dfADBaseAlpha = alpha
    local f = handle and handle.GetAlphaHost and handle:GetAlphaHost()
    if f then pcall(function() f:SetAlpha(alpha) end) end
end




















local function isSlotHandle(h) return h ~= nil and h.GetButton ~= nil end



local function placedSlotKey(key, structSig) return key .. "\30" .. structSig end

local function placedAcquire(frame, key, structSig, cfg)
    local h
    if DF.AuraContainer.AcquireSlot then
        h = DF.AuraContainer:AcquireSlot(frame, placedSlotKey(key, structSig), {
            unit             = cfg.unit,
            filter           = cfg.filter,
            candidateFilters = cfg.candidateFilters,
            config           = cfg,
        })
    end
    if h then return h end
    return DF.AuraContainer:Create(frame, cfg)
end



local function placedRestructure(entry, frame, key, structSig, cfg)
    if isSlotHandle(entry.handle) then
        entry.handle:Park()
        local h = placedAcquire(frame, key, structSig, cfg)
        if h then entry.handle = h end
    else
        entry.handle:Rebuild(cfg, structSig)
    end
    return entry.handle
end





local function placedTune(handle, cfg)
    if handle.config then handle.config.testEntries = cfg.testEntries end
    if isSlotHandle(handle) then
        handle:ApplyTuning(cfg.filter, cfg.candidateFilters)
    else
        handle:ApplyTuning(cfg)
    end
end

















local function resolveBarSize(frame, indicator)
    local fdb = DF:GetFrameDB(frame) or {}
    local matchW = indicator.matchFrameWidth; if matchW == nil then matchW = true end
    local matchH = indicator.matchFrameHeight and true or false
    local width  = tonumber(indicator.width)  or 60
    local height = tonumber(indicator.height) or 6
    if matchW or matchH then




        local usePP    = fdb.pixelPerfect and DF.PixelPerfect
        local padding  = tonumber(fdb.framePadding) or 0
        local border   = (fdb.frameShowBorder ~= false) and (tonumber(fdb.frameBorderSize) or 1) or 0
        if usePP then padding = DF:PixelPerfect(padding); border = DF:PixelPerfect(border) end
















        local userInset = tonumber(indicator.matchInset) or 0
        if usePP then userInset = DF:PixelPerfect(userInset) end
        local edgeInset = math.max(padding, border) + userInset
        if matchW then
            local fw = tonumber(fdb.frameWidth) or width
            if usePP then fw = DF:PixelPerfect(fw) end
            width = fw - 2 * edgeInset
        end
        if matchH then
            local fh = tonumber(fdb.frameHeight) or height
            if usePP then fh = DF:PixelPerfect(fh) end
            height = fh - 2 * edgeInset
        end
    end
    return math.max(1, width), math.max(1, height)
end








local function buildBarBorderSpec(frame, indicator)
    if not DF.Border then return nil end
    if not placedBorderOn(indicator, false) then return nil end
    local thickness = indicator.BorderSize or indicator.borderThickness or 1
    local inset     = indicator.BorderInset or indicator.borderInset or 0
    local spec = DF.Border:BuildSpec(indicator, "")
    if not spec then return nil end
    spec.enabled = true
    spec.size    = thickness
    spec.inset   = -(inset + thickness)
    if not spec.color then spec.color = { r = 0, g = 0, b = 0, a = 1 } end
    local fdb = DF:GetFrameDB(frame) or {}
    spec.pixelPerfect = fdb.pixelPerfect
    spec.renderScale = tonumber(indicator.scale) or 1

    local w, h = resolveBarSize(frame, indicator)
    spec.knownWidth  = w
    spec.knownHeight = h
    return spec
end




local function buildBarLayout(frame, indicator)
    local width, height = resolveBarSize(frame, indicator)
    return {
        anchor  = (type(indicator.anchor) == "string" and indicator.anchor) or "BOTTOM",
        offsetX = tonumber(indicator.offsetX) or 0,
        offsetY = tonumber(indicator.offsetY) or 0,
        sizeX   = math.max(1, width),
        sizeY   = math.max(1, height),
        scale   = tonumber(indicator.scale) or 1,
        growth  = "RIGHT_DOWN",
        wrap    = 1,
    }
end





local function alertGeometry(frame, indicator, isBar, defs)



    local font = defOf(indicator, "durationFont", defs, nil)
    if isBar then
        local w, h = resolveBarSize(frame, indicator)
        return { width = w, height = h, font = font }
    end
    return { baseSize = defOf(indicator, "size", defs, nil), font = font }
end






local function buildBarStyle(indicator, borderSpec, defs)
    local fr, fg, fb, fa = readADColor(indicator.fillColor)




    local curveTex = DF.GetDurationBarCurveTexture and DF:GetDurationBarCurveTexture(indicator.barColorMode)
    local style = {
        icon     = { show = false },
        cooldown = { show = false },
        bar = {
            show          = true,
            fill          = true,
            texture       = curveTex or indicator.texture,
            curve         = curveTex and true or nil,
            color         = { fr, fg, fb, fa },
            bgColor       = indicator.bgColor,
            orientation   = (indicator.orientation == "VERTICAL") and "VERTICAL" or "HORIZONTAL",
            reverseFill   = indicator.reverseFill and true or false,
            interpolation = "Immediate",
            direction     = "RemainingTime",
        },
    }




    style.duration = buildDurationTextSpec(indicator, false, 1.2, defs.cbt, defs.barText)



    style.pandemic = pandemicSpec(indicator)
    if borderSpec then style.border = { spec = borderSpec } end


    return style
end



local function buildBarConfig(frame, unit, map, indicator, borderSpec, defs, mine)
    return {
        dfGate = gateOwns(indicator.pihSignal),
        unit = unit,
        mode = "row",
        max = 1,





        singleSlot = true,
        filter = poolFilter(indicator, mine),
        candidateFilters = { includeSpellIDs = map },
        testEntries = testEntryForMap(map),
        enabled = true,
        tooltips = adTooltipsOn(frame, "tooltipADBarsEnabled"),
        adBorderAnim = true,
        frameLevelOffset = resolveLevel(indicator, defs.level),
        frameStrata = resolveStrata(indicator, defs.strata),
        layout = buildBarLayout(frame, indicator),
        style = buildBarStyle(indicator, borderSpec, defs),
    }
end









































Factory.ALERT_ROW_LIFT = 10










Factory.ALERT_TINT_LIFT = 1




function Factory.AlertLift(indicator)
    if DF.Expiration and DF.Expiration:Mode(indicator) == "TINT" then
        return Factory.ALERT_TINT_LIFT
    end
    return Factory.ALERT_ROW_LIFT
end













local function alertSlotStyle(indicator, geom)
    if indicator.showWhenMissing then return nil end
    local dur = DF.Expiration:BuildDurationSpec(indicator,
        geom or { baseSize = indicator.size, font = indicator.durationFont })
    if not dur then return nil end
    return {
        icon     = { show = false },
        cooldown = { show = false },
        duration = dur,
    }
end

local function buildAlertCompanionConfig(unit, map, indicator, layout, mine, geom, defs)
    local style = alertSlotStyle(indicator, geom)
    if not style then return nil end
    return {
        unit = unit,
        mode = "row",
        max = 1,





        singleSlot = true,
        filter = poolFilter(indicator, mine),
        candidateFilters = { includeSpellIDs = map },
        testEntries = testEntryForMap(map),
        enabled = true,
        tooltips = false,




        frameLevelOffset = Factory.AlertLift(indicator) + resolveLevel(indicator, defs.level),



        frameStrata = resolveStrata(indicator, defs.strata),
        layout = layout,
        style = style,
    }
end







function Factory:BuildAlertPreviewConfig(indicator, geom, layout, entries)
    local style = alertSlotStyle(indicator, geom)
    if not style then return nil end
    return {
        mode = "row",
        max = 1,





        singleSlot = true,
        filter = "HELPFUL",
        testEntries = entries,
        tooltips = false,
        layout = layout,
        style = style,
    }
end








local function alertCompanionStructSig(indicator, geom, defs)
    return "xalert"
        .. "|xa=" .. alertElemStructKey(indicator, geom)
        .. "|fl=" .. tostring(resolveLevel(indicator, defs.level))
        .. "|fs=" .. tostring(resolveStrata(indicator, defs.strata) or "")
end

local function alertCompanionCoSig(frame, indicator, isBar, alpha, defs)


    local gdefs = isBar and (defs and defs.barText) or defs
    local sx, sy
    if isBar then
        sx, sy = resolveBarSize(frame, indicator)
    else
        sx = math.max(8, tonumber(defOf(indicator, "size", defs, 24)) or 24); sy = sx
    end
    return (isBar and "b|" or "p|") .. tconcat({
        "an=" .. tostring((type(indicator.anchor) == "string" and indicator.anchor)
            or (isBar and "BOTTOM" or "TOPLEFT")),
        "ox=" .. tostring(tonumber(indicator.offsetX) or 0),
        "oy=" .. tostring(tonumber(indicator.offsetY) or 0),
        "sx=" .. tostring(sx), "sy=" .. tostring(sy),




        "sc=" .. tostring(tonumber(defOf(indicator, "scale", defs, 1)) or 1),
        "fo=" .. tostring(defOf(indicator, "durationFont", gdefs, nil)),
        "al=" .. tostring(alpha),
    }, "|")
end








local function syncAlertCompanion(frame, placed, live, key, map, indicator, isBar, alpha, mine, defs)
    if not alertElemMode(indicator) then return end
    local akey = key .. ":alert"
    local geom = alertGeometry(frame, indicator, isBar, defs)
    local structSig = alertCompanionStructSig(indicator, geom, defs)
    local tuningSig = placedTuningSig(map, poolFilter(indicator, mine))
    local coSig = alertCompanionCoSig(frame, indicator, isBar, alpha, defs)
    local entry = placed[akey]
    if entry and entry.structSig == structSig and entry.tuningSig == tuningSig
       and entry.coSig == coSig then
        live[akey] = true
        return
    end
    local layout = isBar and buildBarLayout(frame, indicator) or buildPlacedLayout(indicator, defs)
    local cfg = buildAlertCompanionConfig(frame.unit, map, indicator, layout, mine, geom, defs)
    if not cfg then return end
    if not entry then
        local handle = placedAcquire(frame, akey, structSig, cfg)
        if handle then
            applyPlacedAlpha(handle, alpha)
            placed[akey] = { handle = handle, structSig = structSig,
                             tuningSig = tuningSig, coSig = coSig }
            live[akey] = true
        end
    elseif entry.structSig ~= structSig then
        do
            entry.structSig, entry.tuningSig, entry.coSig = structSig, tuningSig, coSig




            placedRestructure(entry, frame, akey, structSig, cfg)
            applyPlacedAlpha(entry.handle, alpha)
            live[akey] = true
        end
    else


        if entry.tuningSig ~= tuningSig then
            entry.tuningSig = tuningSig
            placedTune(entry.handle, cfg)
        end
        if entry.coSig ~= coSig then
            entry.coSig = coSig
            entry.handle:ApplyStyle(cfg.style, cfg.layout)
            applyPlacedAlpha(entry.handle, alpha)
        end
        live[akey] = true
    end
end















local function buildAlertPreview(indicator, layout, entries, geom)
    return Factory:BuildAlertPreviewConfig(indicator, geom, layout, entries)
end

function Factory:BuildPreviewConfig(frame, indicator, typeKey, spellID, defs)



    if type(defs) ~= "table" then defs = { cbt = true, level = 0, strata = nil } end
    local entries = spellID and testEntryForMap({ [spellID] = true }) or nil
    if typeKey == "bar" then
        local borderSpec = placedBorderOn(indicator, false)
            and buildPlacedBorderSpec(frame, indicator, false) or nil
        local layout = buildBarLayout(frame, indicator)
        local geom = alertGeometry(frame, indicator, true, defs)
        local cfg = {
            mode = "row", max = 1, singleSlot = true, filter = "HELPFUL",
            adBorderAnim = true,
            layout = layout,
            style = buildBarStyle(indicator, borderSpec, defs),
            testEntries = entries,


            alertPreview = buildAlertPreview(indicator, layout, entries, geom),
        }


        local sig = "bar|" .. tostring(borderSpec ~= nil)
            .. "|" .. tostring(cfg.style.duration ~= nil)
            .. "|" .. durationFmtKey(indicator, false, defs.cbt)
            .. "|xa=" .. (cfg.alertPreview and alertElemStructKey(indicator, geom) or "")







            .. "|pd=" .. pandemicStructKey(indicator)
        return cfg, sig
    end
    local isSquare = (typeKey == "square")



    local hideIcon = defOf(indicator, "hideIcon", defs, false) and true or false
    local borderSpec = placedBorderOn(indicator, hideIcon)
        and buildPlacedBorderSpec(frame, indicator, hideIcon, nil, defs) or nil
    local layout = buildPlacedLayout(indicator, defs)
    local cfg = {
        mode = "row", max = 1, singleSlot = true, filter = "HELPFUL",
        adBorderAnim = true,
        layout = layout,
        style = buildPlacedStyle(indicator, isSquare, borderSpec, defs),
        testEntries = entries,








        alertPreview = buildAlertPreview(indicator, layout, entries,
            alertGeometry(frame, indicator, false, defs)),
    }


    local sig = (isSquare and "square|" or "icon|") .. tostring(hideIcon)
        .. "|" .. tostring(cfg.style.stacks ~= nil)
        .. "|" .. tostring(cfg.style.duration ~= nil)
        .. "|" .. tostring(borderSpec ~= nil)
        .. "|" .. durationFmtKey(indicator, true, defs.cbt, defs)
        .. "|xa=" .. (cfg.alertPreview and alertElemStructKey(indicator,
            alertGeometry(frame, indicator, false, defs)) or "")
        .. "|pd=" .. pandemicStructKey(indicator)
    return cfg, sig
end





local function barStructSig(indicator, borderOn, defs)
    return "bar"







        .. "|" .. (borderOn and "bd" or "")
        .. "|fl=" .. tostring(resolveLevel(indicator, defs.level))
        .. "|fs=" .. tostring(resolveStrata(indicator, defs.strata) or "")
        .. "|pd=" .. pandemicStructKey(indicator)
        .. rawBorderAnimStructTok(indicator, borderOn)
end




local function barCoSig(frame, indicator, borderOn, alpha, defs)
    local fdb = DF:GetFrameDB(frame) or {}
    return tconcat({


        "df=" .. durationFmtKey(indicator, false, defs and defs.cbt),
        "w="  .. tostring(tonumber(indicator.width)  or 60),
        "h="  .. tostring(tonumber(indicator.height) or 6),
        "mw=" .. tostring(indicator.matchFrameWidth ~= false and 1 or 0) .. ":" .. tostring(fdb.frameWidth),
        "mh=" .. tostring(indicator.matchFrameHeight and 1 or 0) .. ":" .. tostring(fdb.frameHeight),




        "mi=" .. tostring(fdb.framePadding) .. ":" .. tostring(fdb.frameShowBorder) .. ":" .. tostring(fdb.frameBorderSize) .. ":" .. tostring(fdb.pixelPerfect)
            .. ":" .. tostring(tonumber(indicator.matchInset) or 0),
        "an=" .. tostring(indicator.anchor or "BOTTOM"),
        "ox=" .. tostring(tonumber(indicator.offsetX) or 0),
        "oy=" .. tostring(tonumber(indicator.offsetY) or 0),
        "sc=" .. tostring(tonumber(indicator.scale) or 1),
        "al=" .. tostring(alpha),
        "tex=" .. tostring(indicator.texture),
        "cm=" .. tostring(indicator.barColorMode or "STATIC"),
        "or=" .. tostring(indicator.orientation or "HORIZONTAL"),
        "rf=" .. tostring(indicator.reverseFill and 1 or 0),
        "fc=" .. colSig(indicator.fillColor),
        "bc=" .. colSig(indicator.bgColor),
        "du=" .. tconcat({



            tostring(indicator.showDuration == true and 1 or 0),
            tostring(defOf(indicator, "durationFont", defs and defs.barText, nil)),
            tostring(defOf(indicator, "durationScale", defs and defs.barText, nil)),
            tostring(defOf(indicator, "durationOutline", defs and defs.barText, nil)),
            tostring(defOf(indicator, "durationAnchor", defs and defs.barText, nil)),
            tostring(defOf(indicator, "durationX", defs and defs.barText, nil)),
            tostring(defOf(indicator, "durationY", defs and defs.barText, nil)),




            tostring(indicator.durationColorByTime),
            colSig(indicator.durationColor),
        }, ","),
        "bd=" .. placedBorderRawSig(indicator, borderOn),
        "pd=" .. pandemicCoKey(indicator),


    }, "|")
end















local LEGACY_GROW = { RIGHT = "RIGHT_DOWN", LEFT = "LEFT_DOWN", UP = "UP_RIGHT", DOWN = "DOWN_RIGHT" }
local function groupGrowth(group)
    local g = group.growDirection
    if type(g) ~= "string" then return "RIGHT_DOWN" end
    if not g:find("_") then return LEGACY_GROW[g] or "RIGHT_DOWN" end
    return g
end



local function filterGroupTestEntries(map)
    local ids = {}
    for id in pairs(map) do ids[#ids + 1] = id end
    tsort(ids)
    local entries
    for i = 1, math.min(3, #ids) do
        entries = entries or {}
        local e = testEntryForMap({ [ids[i]] = true })
        if e then entries[#entries + 1] = e[1] end
    end
    return entries
end



local function buildFilterGroupLayout(group, wrapDefault)
    return {
        size     = math.max(8, tonumber(group.iconSize) or 24),
        spacingX = tonumber(group.spacing) or 2,
        spacingY = tonumber(group.spacing) or 2,
        anchor   = (type(group.anchor) == "string" and group.anchor) or "TOPLEFT",
        growth   = groupGrowth(group),
        wrap     = math.max(1, tonumber(group.iconsPerRow) or wrapDefault or 8),
        offsetX  = tonumber(group.offsetX) or 0,
        offsetY  = tonumber(group.offsetY) or 0,
    }
end







local EMPTY_STYLE = {}
local function groupStyle(group)
    local s = group.style
    return type(s) == "table" and s or EMPTY_STYLE
end





local function buildGroupBorderSpec(frame, group)
    local s = groupStyle(group)
    if s.ShowBorder ~= true then return nil end
    return buildPlacedBorderSpec(frame, s, false, math.max(8, tonumber(group.iconSize) or 24))
end











local function groupIsSquare(group)
    return groupStyle(group).shape == "square"
end

local function buildFilterGroupStyle(group, borderSpec, isDebuff)
    local s = groupStyle(group)
    local artInset = borderSpec and borderArtInset(borderSpec) or 0




    local art
    if groupIsSquare(group) then
        local r, g, b = readADColor(s.color)
        art = { square = { show = true, color = { r, g, b, 1 }, inset = artInset } }
    else
        art = { icon = { show = true, zoom = true, inset = artInset } }
    end
    local style = {

        icon     = art.icon,
        square   = art.square,
        cooldown = { show = true, swipe = not s.hideSwipe, reverse = true, numbers = false },
        duration = buildDurationTextSpec(s, true),
        stacks   = (s.showStacks ~= false) and buildStackSpec(s, 2, -1) or nil,



        bar      = DF.BuildDurationBarSpec and DF:BuildDurationBarSpec(s, "durationBar") or nil,









    }
    if borderSpec then style.border = { spec = borderSpec } end












    if isDebuff and borderSpec and s.ShowBorder == true and s.BorderColorByDispel == true then
        style.dispel = {
            showWhenHarmful = true,
            nativeBorder    = true,
            style           = "Color",
            inset           = 0 - (tonumber(s.BorderDispelRingInset) or 0),
            thickness       = borderArtInset(borderSpec),
        }
    end
    return style
end





local function groupStyleStructSig(group)
    local s = groupStyle(group)





    return "|" .. (groupIsSquare(group) and "sq" or "")
        .. "|" .. ((s.showStacks ~= false) and "st" or "")
        .. "|" .. ((s.showDuration ~= false) and "du" or "")
        .. "|" .. (s.ShowBorder == true and "bd" or "")











        .. "|" .. (s.durationBarEnabled == true and "bar" or "")




        .. rawBorderAnimStructTok(s, s.ShowBorder == true)




        .. ((s.ShowBorder == true and s.BorderColorByDispel == true) and "|dp" or "")
end









function Factory:BuildGroupPreviewConfig(frame, group)
    local borderSpec = buildGroupBorderSpec(frame, group)
    local cfg = {



        mode = "row", max = 1, singleSlot = true, filter = "HELPFUL",
        adBorderAnim = borderSpec and true or nil,
        layout = { size = math.max(8, tonumber(group.iconSize) or 24) },
        style = buildFilterGroupStyle(group, borderSpec),
    }





    local sig = ("gslot" .. groupStyleStructSig(group)):gsub(":H[%d%.]+", ":H")
    return cfg, sig
end







function Factory:BuildGroupLayout(group, wrapDefault)
    return buildFilterGroupLayout(group, wrapDefault)
end













function Factory:MemberSize(ind, defs)
    return math.max(8, tonumber(defOf(ind, "size", defs, 24)) or 24)
end









local memberView
do
    local memberViews = setmetatable({}, { __mode = "k" })
    function memberView(ind, defs)
        local sc = tonumber(defOf(ind, "scale", defs, 1)) or 1
        if sc == 1 then return ind end
        local v = memberViews[ind]
        if not v then
            v = setmetatable({}, { __index = ind })
            memberViews[ind] = v
        end
        v.scale         = 1
        v.size          = math.max(8, tonumber(defOf(ind, "size", defs, 24)) or 24) * sc
        v.durationScale = (tonumber(defOf(ind, "durationScale", defs, 1.2)) or 1.2) * sc
        v.durationX     = (tonumber(defOf(ind, "durationX", defs, 0)) or 0) * sc
        v.durationY     = (tonumber(defOf(ind, "durationY", defs, 0)) or 0) * sc
        v.stackScale    = (tonumber(defOf(ind, "stackScale", defs, 1)) or 1) * sc
        v.stackX        = (tonumber(defOf(ind, "stackX", defs, 2)) or 2) * sc
        v.stackY        = (tonumber(defOf(ind, "stackY", defs, -2)) or -2) * sc
        return v
    end
end



function Factory:MemberView(ind, defs)
    return memberView(ind, defs)
end






function Factory.MemberFlowCell(recs)
    local cell
    for _, r in ipairs(recs) do
        local s = r.size or (r.style and r.style.layout and r.style.layout.size)
        if s and (not cell or s > cell) then cell = s end
    end
    return cell
end










function Factory:MemberRecordStyle(ind, defs, memberIdx)
    return { layout = { size = self:MemberSize(memberView(ind, defs), defs) }, layoutIndex = memberIdx }
end








function Factory:BuildGroupFlowConfig(frame, group, wrapDefault, records)
    local layout = buildFilterGroupLayout(group, wrapDefault)
    local cell = records and Factory.MemberFlowCell(records)
    if cell then layout.size = cell end
    return {
        layout = layout,
        style  = buildFilterGroupStyle(group, buildGroupBorderSpec(frame, group)),
    }
end










local function groupSort(group, defaultOrder)
    return DF.BuildAuraSort and DF:BuildAuraSort(group.sortOrder or defaultOrder,
        group.sortMineFirst, group.sortReverse) or nil
end





local function groupSortSig(group)
    local o, m, r = group.sortOrder, group.sortMineFirst, group.sortReverse
    if o == nil and not m and not r then return "" end
    return "|so=" .. tostring(o) .. (m and ",M" or "") .. (r and ",R" or "")
end





















local function adTestMax(frame, filterStr)
    local db = DF:GetFrameDB(frame) or {}
    if type(filterStr) == "string" and filterStr:find("HARMFUL") then
        return db.testDebuffCount or 2
    end
    return db.testBuffCount or 2
end



local function buildFilterGroupConfig(frame, map, group, mine, defs)
    local borderSpec = buildGroupBorderSpec(frame, group)
    local filt = poolFilter(group, mine)
    return {
        dfGate = gateOwns(group.pihSignal),
        unit = frame.unit,
        mode = "row",
        max = math.max(1, tonumber(group.maxIcons) or 8),
        filter = filt,

        testMax = adTestMax(frame, filt),
        sort = groupSort(group, "DEFAULT"),
        candidateFilters = { includeSpellIDs = map },
        testEntries = filterGroupTestEntries(map),
        enabled = true,
        tooltips = adTooltipsOn(frame, "tooltipADGroupsEnabled"),
        adBorderAnim = borderSpec and true or nil,









        frameLevelOffset = (defs and defs.level) or 40,
        layout = buildFilterGroupLayout(group),
        style = buildFilterGroupStyle(group, borderSpec),
    }
end























local function buildMemberGroupConfig(frame, group, recs, mine, defs)
    local borderSpec = buildGroupBorderSpec(frame, group)

    local filt = poolFilter(group, mine)
    local filters, unionMap = {}, {}
    for i, r in ipairs(recs) do
        for id in pairs(r.map) do unionMap[id] = true end


        local rm = r.mine
        if rm == nil then rm = mine end
        filters[i] = {


            filter = poolFilter(group, rm),











            key = "m:" .. tostring(r.auraName) .. ":" .. tostring(r.indicatorID),
            candidateFilters = { includeSpellIDs = r.map },
            style = {
                button      = buildPlacedStyle(r.indicator, r.isSquare, r.borderSpec, defs),
                layout      = { size = r.size },
                layoutIndex = i,
            },
        }
    end
    local layout = buildFilterGroupLayout(group)
    layout.size = Factory.MemberFlowCell(recs) or layout.size
    return {
        unit = frame.unit,
        mode = "row",
        max = #recs,


        filter = filters,
        testMax = adTestMax(frame, filt),
        sort = groupSort(group, "DEFAULT"),


        candidateFilters = { includeSpellIDs = unionMap },
        testEntries = filterGroupTestEntries(unionMap),
        enabled = true,
        tooltips = adTooltipsOn(frame, "tooltipADIndicatorsEnabled"),
        adBorderAnim = true,
        frameLevelOffset = (defs and defs.level) or 40,
        layout = layout,
        style = buildFilterGroupStyle(group, borderSpec),
    }
end






local fgroupExcludeWarned = setmetatable({}, { __mode = "k" })





local function filterGroupCoSig(group, wrapDefault)
    local s = groupStyle(group)
    return tconcat({



        "df=" .. durationFmtKey(s, true),



        "sc=" .. (groupIsSquare(group) and colSig(s.color) or ""),
        "sz=" .. tostring(math.max(8, tonumber(group.iconSize) or 24)),
        "an=" .. tostring(group.anchor or "TOPLEFT"),
        "ox=" .. tostring(tonumber(group.offsetX) or 0),
        "oy=" .. tostring(tonumber(group.offsetY) or 0),
        "gr=" .. groupGrowth(group),
        "wr=" .. tostring(math.max(1, tonumber(group.iconsPerRow) or wrapDefault or 8)),
        "sp=" .. tostring(tonumber(group.spacing) or 2),
        "sw=" .. tostring(s.hideSwipe and 1 or 0),
        "du=" .. tconcat({
            tostring(s.durationFont), tostring(s.durationScale),
            tostring(s.durationOutline), tostring(s.durationAnchor),
            tostring(s.durationX), tostring(s.durationY),
            colSig(s.durationColor),
        }, ","),
        "stk=" .. tconcat({
            tostring(s.stackFont), tostring(s.stackScale),
            tostring(s.stackOutline), tostring(s.stackAnchor),
            tostring(s.stackX), tostring(s.stackY),
            colSig(s.stackColor),
        }, ","),
        "bd=" .. placedBorderRawSig(s, s.ShowBorder == true),

        "dpi=" .. ((s.ShowBorder == true and s.BorderColorByDispel == true) and tostring(tonumber(s.BorderDispelRingInset) or 0) or ""),




        "dbar=" .. (s.durationBarEnabled == true and tconcat({
            tostring(s.durationBarTexture), colSig(s.durationBarColor),
            colSig(s.durationBarBGColor), tostring(s.durationBarReverseFill and 1 or 0),








            tostring(s.durationBarPosition or "BOTTOM"),
            tostring(tonumber(s.durationBarHeight) or 4),
            tostring(tonumber(s.durationBarGap) or 1),
            tostring(s.durationBarColorMode or "STATIC"),
        }, ",") or ""),

    }, "|")
end



























local dgroupFacade = {}



local DGROUP_FLAG_KEYS = {
    important = "debuffFilterImportant", raidInCombat = "debuffFilterRaidInCombat",
    magic = "debuffFilterMagic", curse = "debuffFilterCurse", poison = "debuffFilterPoison",
    disease = "debuffFilterDisease", bleed = "debuffFilterBleed",




    nonPlayer = "debuffFilterNonPlayer", fromPlayer = "debuffFilterPlayer", mine = "debuffFilterMine",
    hideBoss = "debuffHideBoss", hideRole = "debuffHideRole", hidePriority = "debuffHidePriority",
    hideImportant = "debuffHideImportant", hideRaidInCombat = "debuffHideRaidInCombat",
    hideCrowdControl = "debuffHideCrowdControl", hideRaid = "debuffHideRaid",
    hideDispellable = "debuffHideDispellable",
    hideMagic = "debuffHideMagic", hideCurse = "debuffHideCurse", hidePoison = "debuffHidePoison",
    hideDisease = "debuffHideDisease", hideBleed = "debuffHideBleed",
    hideNonPlayer = "debuffHideNonPlayer", hidePlayer = "debuffHidePlayer", hideMine = "debuffHideMine",
    hidePermanent = "debuffHidePermanent",
}
local function buildDebuffGroupRecords(group, claimed, selfOnly)
    local sel = group.selection
    if type(sel) ~= "table" then return nil end



    if DF.MigrateRaidDebuffRow and (sel.raid or sel.hideRaid) then DF:MigrateRaidDebuffRow(sel, true) end
    wipe(dgroupFacade)
    dgroupFacade.directDebuffShowAll          = false
    dgroupFacade.debuffFilterBoss             = sel.boss and true or false
    dgroupFacade.debuffFilterRole             = sel.role and true or false
    dgroupFacade.debuffFilterPriority         = sel.priority and true or false
    dgroupFacade.debuffFilterCrowdControl     = sel.crowdControl and true or false
    dgroupFacade.debuffFilterRaid             = sel.raid and true or false
    dgroupFacade.debuffFilterDispellable      = sel.dispellable and true or false
    dgroupFacade.directDebuffDispellableMode  = sel.dispellableMode or "PLAYER"
    dgroupFacade.debuffMaxDurationEnabled     = sel.hideLong and true or false


    dgroupFacade.debuffMaxDurationMinutes     = sel.hideLongMinutes or 5
    dgroupFacade.debuffMaxDurationKeepImportant = sel.keepImportant ~= false
    dgroupFacade.debuffMaxDurationUnit        = sel.hideLongUnit or "MINUTES"
    dgroupFacade.debuffMaxDurationSeconds     = sel.hideLongSeconds or 5
    for selKey, rowKey in pairs(DGROUP_FLAG_KEYS) do
        dgroupFacade[rowKey] = sel[selKey] and true or false
    end


    dgroupFacade.debuffEmptyShowsNothing      = true
    dgroupFacade.debuffMatchAll               = sel.matchAll and true or false




    return DF.BuildDebuffFilterRecords and DF:BuildDebuffFilterRecords(dgroupFacade, claimed, selfOnly) or nil
end









local dgroupResCache = setmetatable({}, { __mode = "k" })


local function claimCtx(claimed)
    if not claimed then return "" end
    local s = ""
    for i = 1, #CLAIMABLE_CATEGORIES do
        local k = CLAIMABLE_CATEGORIES[i]
        if claimed[k] then s = s .. k .. "," end
    end




    if claimed.dispellableAll then s = s .. "dispellableAll," end
    return s
end
local function resolveDebuffGroup(group, claimed, selfOnly)
    local ver = DF.auraLayoutVersion or 0








    local ctx = claimCtx(claimed)
    local slot = selfOnly and "self" or "other"
    local byGroup = dgroupResCache[group]
    if not byGroup or byGroup.version ~= ver then
        byGroup = { version = ver }
        dgroupResCache[group] = byGroup
    end
    local c = byGroup[slot]
    if c and c.ctx == ctx then return c.records, c.structSig, c.tuningSig end
    local records = buildDebuffGroupRecords(group, claimed, selfOnly)





    if records and #records == 0 then records = nil end
    local structSig = records and DF.DebuffFilterRecordsStructSig and DF:DebuffFilterRecordsStructSig(records) or ""
    local tuningSig = records and DF.DebuffFilterRecordsTuningSig and DF:DebuffFilterRecordsTuningSig(records) or ""
    byGroup[slot] = { ctx = ctx, records = records, structSig = structSig, tuningSig = tuningSig }
    return records, structSig, tuningSig
end










local function buildDebuffGroupConfig(frame, records, group, defs)
    local borderSpec = buildGroupBorderSpec(frame, group)
    return {
        unit = frame.unit,
        mode = "row",
        max = math.max(1, tonumber(group.maxIcons) or 4),
        filter = records,
        sort = groupSort(group, "TIME"),
        enabled = true,
        tooltips = adTooltipsOn(frame, "tooltipADGroupsEnabled"),
        adBorderAnim = borderSpec and true or nil,
        frameLevelOffset = (defs and defs.level) or 40,
        layout = buildFilterGroupLayout(group, 4),
        style = buildFilterGroupStyle(group, borderSpec, true),
    }
end




















local mgScratch = {}
local mgPass = 0

local function memberGrowthOffset(d, s)
    if d == "LEFT" then return -s, 0 elseif d == "RIGHT" then return s, 0
    elseif d == "UP" then return 0, s elseif d == "DOWN" then return 0, -s end
    return 0, 0
end













function Factory:MemberGridOffset(group, size, scale, memberIdx, totalCount)
    local spacing = tonumber(group.spacing) or 2
    local wrap = tonumber(group.iconsPerRow) or 8
    if wrap <= 0 then wrap = 1 end
    local primary, secondary = strsplit("_", group.growDirection or "RIGHT")
    if not secondary then
        secondary = (primary == "RIGHT" or primary == "LEFT") and "DOWN" or "RIGHT"
    end
    local gox, goy = tonumber(group.offsetX) or 0, tonumber(group.offsetY) or 0
    local step = DF:ResolveAuraLayoutStep(tonumber(size) or 24, tonumber(size) or 24,
        spacing, spacing, tonumber(scale) or 1, nil)
    local total = math.max(1, tonumber(totalCount) or 1)
    local activeIdx = math.max(0, (tonumber(memberIdx) or 1) - 1)
    local col = activeIdx % wrap
    local row = math.floor(activeIdx / wrap)
    local sX, sY = memberGrowthOffset(secondary, step)
    local oX, oY
    if primary == "CENTER" then
        local iconsInRow = wrap
        local lastRow = math.floor((total - 1) / wrap)
        if row == lastRow then
            iconsInRow = ((total - 1) % wrap) + 1
        end
        local centerOff = -((iconsInRow - 1) * step) / 2
        if sX ~= 0 then
            oX = gox + (row * sX)
            oY = goy + centerOff + (col * step)
        else
            oX = gox + centerOff + (col * step)
            oY = goy + (row * sY)
        end
    else
        local pX, pY = memberGrowthOffset(primary, step)
        oX = gox + (col * pX) + (row * sX)
        oY = goy + (col * pY) + (row * sY)
    end
    return (type(group.anchor) == "string" and group.anchor) or "TOPLEFT", oX, oY
end









local function arrangeGroupList(groups, auras, adDB, keyPrefix)
    local any = false
    for _, group in ipairs(groups) do
        local members = type(group) == "table" and group.kind ~= "filter" and group.members
        if members and #members > 0 then
            local totalCount = #members
            for memberIdx, member in ipairs(members) do

                local auraCfg = auras and auras[member.auraName]
                local indCfg
                if type(auraCfg) == "table" and auraCfg.indicators then
                    for _, ind in ipairs(auraCfg.indicators) do
                        if ind.id == member.indicatorID then indCfg = ind; break end
                    end
                end
                if indCfg then
                    local size = tonumber(indCfg.size) or (adDB.defaults and adDB.defaults.iconSize) or 24
                    local scale = tonumber(indCfg.scale) or (adDB.defaults and adDB.defaults.iconScale) or 1.0
                    local gAnchor, oX, oY =
                        Factory:MemberGridOffset(group, size, scale, memberIdx, totalCount)
                    local key = keyPrefix .. member.auraName .. "#" .. tostring(member.indicatorID)
                    local e = mgScratch[key]
                    if not e or e.base ~= indCfg then
                        e = { base = indCfg, wrapper = setmetatable({}, { __index = indCfg }) }
                        mgScratch[key] = e
                    end
                    e.pass = mgPass
                    local w = e.wrapper
                    w.anchor, w.offsetX, w.offsetY = gAnchor, oX, oY
                    any = true
                end
            end
        end
    end
    return any
end








local function arrangeMemberGroups(adDB, spec, specAuras, otherAuras)
    mgPass = mgPass + 1
    local hasMG, hasOtherMG = false, false
    local specGroups = specAuras and adDB.layoutGroups and adDB.layoutGroups[spec]
    if specGroups then
        hasMG = arrangeGroupList(specGroups, specAuras, adDB, "")
    end
    local otherGroups = otherAuras and adDB.otherLayoutGroups
    if otherGroups then
        hasOtherMG = arrangeGroupList(otherGroups, otherAuras, adDB, OTHER_PREFIX)
    end
    return hasMG, hasOtherMG
end





local function memberEffective(hasMG, key, indicator)
    if hasMG then
        local e = mgScratch[key]
        if e and e.pass == mgPass and e.base == indicator then return e.wrapper end
    end
    return indicator
end




























local function primaryADSpellID(spec, auraName)
    local specIDs = DF.AuraDesigner.SpellIDs and DF.AuraDesigner.SpellIDs[spec]
    local p = specIDs and specIDs[auraName]
    if type(p) == "table" then p = p[1] end
    if not p then

        local adHocID = type(auraName) == "string" and auraName:match("^#(%d+)$")
        if adHocID then return tonumber(adHocID) end

        local R = DF.FilterRegistry
        local rec = R and R.GetSpellByName and R:GetSpellByName(auraName)
        p = rec and rec.id
    end
    return p
end




local function missingIconTexture(spec, auraName)
    local tex = DF.AuraDesigner.IconTextures and DF.AuraDesigner.IconTextures[auraName]
    if not tex then
        local pid = primaryADSpellID(spec, auraName)
        if pid and C_Spell and C_Spell.GetSpellTexture then tex = C_Spell.GetSpellTexture(pid) end
    end
    return tex or 136243
end




local function buildPlacedMissingConfig(unit, map, indicator, mine, defs)
    local size = math.max(8, tonumber(defOf(indicator, "size", defs, 24)) or 24)
    return {
        unit = unit,
        mode = "missing",


        filter = poolFilter(indicator, mine),
        candidateFilters = { includeSpellIDs = map },
        badge = { w = size, h = size },
        enabled = true,
        frameLevelOffset = resolveLevel(indicator, defs.level),
        frameStrata = resolveStrata(indicator, defs.strata),
    }
end







local function buildFrameLevelMissingConfig(unit, map, w, h, levelOffset, filter)
    return {
        unit = unit,
        mode = "missing",
        filter = filter or "HELPFUL",
        candidateFilters = { includeSpellIDs = map },
        badge = { w = math.max(1, w), h = math.max(1, h) },
        enabled = true,
        frameLevelOffset = levelOffset,
    }
end




local function stylePlacedMissingBadge(h, frame, spec, auraName, indicator, isSquare, defs)
    local badge = h.GetBadgeFrame and h:GetBadgeFrame()
    if not badge then return end
    local hideIcon = defOf(indicator, "hideIcon", defs, false) and true or false




    local borderSpec = buildPlacedBorderSpec(frame, indicator, hideIcon, nil, defs)
    if borderSpec then borderSpec.animation = nil end
    local artInset = borderSpec and borderArtInset(borderSpec) or 0

    if isSquare then
        if not badge.dfADFill then badge.dfADFill = badge:CreateTexture(nil, "ARTWORK") end
        local fill = badge.dfADFill
        if hideIcon then
            fill:Hide()
        else
            local r, g, b = readADColor(indicator.color)
            fill:SetColorTexture(r, g, b, 1)
            fill:ClearAllPoints()
            fill:SetPoint("TOPLEFT", artInset, -artInset)
            fill:SetPoint("BOTTOMRIGHT", -artInset, artInset)
            fill:Show()
        end
        if badge.dfADIcon then badge.dfADIcon:Hide() end
    else
        if not badge.dfADIcon then
            badge.dfADIcon = badge:CreateTexture(nil, "ARTWORK")
            badge.dfADIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        end
        local icon = badge.dfADIcon
        icon:SetTexture(missingIconTexture(spec, auraName))
        icon:SetDesaturated(indicator.missingDesaturate and true or false)
        icon:SetShown(not hideIcon)
        icon:ClearAllPoints()
        icon:SetPoint("TOPLEFT", artInset, -artInset)
        icon:SetPoint("BOTTOMRIGHT", -artInset, artInset)
        if badge.dfADFill then badge.dfADFill:Hide() end
    end

    if borderSpec then
        if not badge.dfADBorder then
            badge.dfADBorder = DF.Border:New(badge, { secretRect = true, frameLevelOffset = 0 })
        end
        DF.Border:Apply(badge.dfADBorder, borderSpec)
    elseif badge.dfADBorder then
        DF.Border:Apply(badge.dfADBorder, { enabled = false })
    end


    local f = h.GetFrame and h:GetFrame()
    if f then pcall(function() f:SetAlpha(tonumber(indicator.alpha) or 1) end) end
end


















local function styleTintMissingBadge(h, r, g, b, blend, clampTo)
    local badge = h.GetBadgeFrame and h:GetBadgeFrame()
    if not badge then return end
    badge:SetClipsChildren(true)
    if not badge.dfADFill then badge.dfADFill = badge:CreateTexture(nil, "ARTWORK") end
    badge.dfADFill:SetColorTexture(r, g, b, blend)
    badge.dfADFill:ClearAllPoints()
    badge.dfADFill:SetAllPoints(clampTo or badge)
    badge.dfADFill:Show()
end




local function styleBorderMissingBadge(h, borderSpec)
    local badge = h.GetBadgeFrame and h:GetBadgeFrame()
    if not badge or not borderSpec then return end
    borderSpec.animation = nil
    if not badge.dfADBorder then
        badge.dfADBorder = DF.Border:New(badge, { secretRect = true, frameLevelOffset = 0 })
    end
    DF.Border:Apply(badge.dfADBorder, borderSpec)
end














local function syncFrameLevelMissing(store, keyName, map, frame, parent, anchorTo, w, hgt, levelOffset, coSig, apply, filter)
    w = math.max(1, tonumber(w) or 1); hgt = math.max(1, tonumber(hgt) or 1)
    local structSig = includeSig(map) .. "|miss|" .. (filter or "HELPFUL")
    local function place(handle)
        handle:ClearAllPoints()
        handle:SetPoint("TOPLEFT", anchorTo, "TOPLEFT", 0, 0)
    end
    local entry = store[keyName]




    if entry and entry.structSig ~= structSig then
        entry.handle:Destroy(); store[keyName] = nil; entry = nil
    end
    if not entry then
        local handle = DF.AuraContainer:Create(parent, buildFrameLevelMissingConfig(frame.unit, map, w, hgt, levelOffset, filter))
        if handle then
            place(handle)
            apply(handle)
            store[keyName] = { handle = handle, structSig = structSig, coSig = coSig, missing = true }
        end
    elseif entry.coSig ~= coSig then
        entry.coSig = coSig
        if entry.handle.SetBadgeSize then entry.handle:SetBadgeSize(w, hgt) end
        place(entry.handle)
        apply(entry.handle)
    end
end
















local VALID_SOUND_CHANNELS = { Master = true, SFX = true, Music = true, Ambience = true, Dialog = true }

local function resolveSoundChannel(adDB)
    local ch = adDB and adDB.soundChannel
    if not ch or not VALID_SOUND_CHANNELS[ch] then ch = "Master" end
    return ch
end




local function resolveSoundArg(soundCfg)
    local snd = DF:GetSoundPath(soundCfg.soundLSMKey) or soundCfg.soundFile
    if type(snd) == "number" then return "soundFileID", snd end
    if type(snd) == "string" and snd ~= "" then return "soundFileName", snd end
    return nil
end


local TRIGGER_ENUM_NAME = { applied = "Added", dropped = "Removed", stackGained = "ApplicationsIncreased" }

local function soundAPIAvailable()
    return (C_UnitAuras and C_UnitAuras.AddAuraSound) and true or false
end



local function registerAuraSound(event, unit, spellID, argKey, argVal, channel)
    if not (C_UnitAuras and C_UnitAuras.AddAuraSound) then return nil end
    local sound = { unitToken = unit, spellID = spellID, outputChannel = channel }
    sound[argKey] = argVal
    local UAST = Enum and Enum.UnitAuraSoundTrigger
    local trig = UAST and UAST[TRIGGER_ENUM_NAME[event]]
    if trig == nil then return nil end
    local ok, id = pcall(C_UnitAuras.AddAuraSound, trig, sound)
    if ok then return id end
    if DF:DebugActive(DBG) then
        DF:DebugWarn(DBG, "AddAuraSound failed (spell %s, %s): %s", tostring(spellID), tostring(event), tostring(id))
    end
    return nil
end

local function unregisterAuraSound(id)
    if id == nil or not (C_UnitAuras and C_UnitAuras.RemoveAuraSound) then return end
    pcall(C_UnitAuras.RemoveAuraSound, id)
end




local SOUND_EVENTS = {
    { event = "applied",     enabled = function(sc) return sc.appliedEnabled ~= false end,               cfg = function(sc) return sc end },
    { event = "dropped",     enabled = function(sc) return sc.dropped and sc.dropped.enabled end,        cfg = function(sc) return sc.dropped end },
    { event = "stackGained", enabled = function(sc) return sc.stackGained and sc.stackGained.enabled end, cfg = function(sc) return sc.stackGained end },
}







local function collectDesiredSounds(desired, unit, auras, keyPrefix, idSpec, channel, isMe)
    local shown = Factory.ADGate.shown
    for auraName, auraCfg in pairs(auras) do
        local sc = (type(auraCfg) == "table") and auraCfg.sound




        if sc and sc.enabled and shown(sc, isMe) and not DF:ParseADFilterRef(auraName) then


            local ids, mutedEmpty = DF:BuildADIdentityFilters(idSpec, auraName, sc)
            local map = ids and ids.includeSpellIDs
            if not map and not mutedEmpty then warnOtherUnresolved(auraName, (keyPrefix ~= "") and "Other Buffs" or "Spec") end
            if map then
                for _, ev in ipairs(SOUND_EVENTS) do
                    if ev.enabled(sc) then
                        local argKey, argVal = resolveSoundArg(ev.cfg(sc) or {})
                        if argKey then
                            desired = desired or {}
                            desired[keyPrefix .. auraName .. "|" .. ev.event] = {
                                event = ev.event, map = map, argKey = argKey, argVal = argVal, channel = channel,
                                sig = unit .. "|" .. ev.event .. "|" .. includeSig(map) .. "|"
                                    .. argKey .. "=" .. tostring(argVal) .. "|" .. channel,
                            }
                        end
                    end
                end
            end
        end
    end
    return desired
end







local function reconcileSoundNow(frame)
    if not soundAPIAvailable() then return end
    local store = frame.dfADFactory
    if not store then return end

    local desired
    local enabled = DF.IsAuraDesignerEnabled and DF:IsAuraDesignerEnabled(frame)
    local db = DF.GetFrameDB and DF:GetFrameDB(frame)
    local owns = DF.FactoryOwnsAD and DF:FactoryOwnsAD(db)





    if enabled and owns and frame.unit and not frame.dfIsTestFrame and not frame.dfPreview then
        local adDB = DF.ResolveAuraDesigner and DF:ResolveAuraDesigner(frame)








        if adDB and enabled and adDB.soundEnabled ~= false then
            local Engine = DF.AuraDesigner and DF.AuraDesigner.Engine
            local spec = Engine and Engine.ResolveSpec and Engine:ResolveSpec(adDB)

            if spec then
                local channel = resolveSoundChannel(adDB)
                local specAuras = adDB.auras and adDB.auras[spec]
                local isMe = Factory.ADGate.frameIsMe(frame)
                if specAuras then
                    desired = collectDesiredSounds(desired, frame.unit, specAuras, "", spec, channel, isMe)
                end
                if adDB.otherAuras then
                    desired = collectDesiredSounds(desired, frame.unit, adDB.otherAuras, OTHER_PREFIX, nil, channel, isMe)
                end
            end
        end
    end

    local soundStore = store.sound
    if not desired and not soundStore then return end
    soundStore = soundStore or {}; store.sound = soundStore


    for auraName, entry in pairs(soundStore) do
        local d = desired and desired[auraName]
        if not d or d.sig ~= entry.sig then
            for _, id in ipairs(entry.ids) do unregisterAuraSound(id) end
            soundStore[auraName] = nil
        end
    end

    if desired then
        for auraName, d in pairs(desired) do
            if not soundStore[auraName] then
                local ids = {}
                for spellID in pairs(d.map) do
                    local id = registerAuraSound(d.event, frame.unit, spellID, d.argKey, d.argVal, d.channel)
                    if id ~= nil then ids[#ids + 1] = id end
                end
                soundStore[auraName] = { ids = ids, sig = d.sig }
            end
        end
    end
end



































local function helperSoundMapFor(unit, map)
    if not map then return nil end
    local R = DF.FilterRegistry
    local _, classFile = UnitClass(unit)
    local narrow = (Factory._helperSoundNarrow ~= false)
    local out, n = {}, 0
    for spellID in pairs(map) do
        local rec = narrow and R and R.ByID and R.ByID[spellID] or nil


        if (not narrow) or (not classFile) or (not rec)
            or rec.class == nil or rec.class == classFile then
            out[spellID] = true; n = n + 1
        end
    end
    return n > 0 and out or nil
end





function Factory:SetHelperSoundsArmed(frame, armed, map, cfg)
    if not frame or not frame.unit then return 0, "no frame/unit" end
    if not soundAPIAvailable() then return 0, "sound API unavailable" end
    local store = frame.dfADFactory
    if not store then return 0, "frame has no AD store" end




    local live = store.helperSound
    if live then
        for _, id in ipairs(live.ids or {}) do unregisterAuraSound(id) end
        store.helperSound = nil
    end
    if not armed then return 0, "disarmed" end






    if DF.UnitIsUnit(frame.unit, "player") then return 0, "own unit (never registered, by design)" end








    if DF.AuraContainer and DF.AuraContainer.IsHelperUnitExcluded
        and DF.AuraContainer.IsHelperUnitExcluded(frame.unit) then
        return 0, "unit excluded (role or player list)"
    end

    local argKey, argVal = resolveSoundArg(cfg or {})
    if not argKey then return 0, "sound name did not resolve" end

    local narrowed = helperSoundMapFor(frame.unit, map)
    if not narrowed then return 0, "no spells after class narrowing" end

    local adDB = DF.ResolveAuraDesigner and DF:ResolveAuraDesigner(frame)
    local channel = resolveSoundChannel(adDB)
    local ids = {}
    for spellID in pairs(narrowed) do


        local id = registerAuraSound("applied", frame.unit, spellID, argKey, argVal, channel)
        if id ~= nil then ids[#ids + 1] = id end
    end
    store.helperSound = { ids = ids }
    return #ids, (#ids > 0) and "ok" or "AddAuraSound returned nothing"
end



function Factory:ClearHelperSounds(frame)
    local store = frame and frame.dfADFactory
    local live = store and store.helperSound
    if not live then return end
    for _, id in ipairs(live.ids or {}) do unregisterAuraSound(id) end
    store.helperSound = nil
end


Factory._soundPending = Factory._soundPending or setmetatable({}, { __mode = "k" })
local soundRegenFrame
local function ensureSoundRegen()
    if soundRegenFrame then return end
    soundRegenFrame = CreateFrame("Frame")
    soundRegenFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    soundRegenFrame:SetScript("OnEvent", function()
        for f in pairs(Factory._soundPending) do
            Factory._soundPending[f] = nil
            reconcileSoundNow(f)
        end
    end)
end




function Factory:SyncSound(frame)
    if not frame or not frame.unit then return end
    if not soundAPIAvailable() then return end
    if InCombatLockdown() then
        Factory._soundPending[frame] = true
        ensureSoundRegen()
        return
    end
    reconcileSoundNow(frame)
end





local function memberRenderable(ind)
    return ind ~= nil and ind.enabled ~= false
        and ind.type ~= "bar"
        and not ind.showWhenMissing
end




function Factory:MemberRenderable(ind)
    return memberRenderable(ind)
end






local function claimedGroupMembers(groups, auras, keyPrefix, isMe)
    if not groups then return nil end
    local claimed
    local shown = Factory.ADGate.shown
    for _, group in ipairs(groups) do
        if type(group) == "table" and group.kind ~= "filter" and group.enabled ~= false
           and type(group.members) == "table" then
            for _, m in ipairs(group.members) do
                local auraCfg = auras and auras[m.auraName]
                if type(auraCfg) == "table" and auraCfg.indicators then
                    for _, ind in ipairs(auraCfg.indicators) do
                        if ind.id == m.indicatorID and memberRenderable(ind) and shown(ind, isMe) then
                            claimed = claimed or {}
                            claimed[placedKey(keyPrefix, m.auraName, ind)] = true
                        end
                    end
                end
            end
        end
    end
    return claimed
end






















local function syncPlacedPool(frame, placed, live, hasMG, auras, keyPrefix, idSpec, defs, groups)

    local poolMine = keyPrefix == ""




    local isMe = frame.dfADSyncMe
    local shown = Factory.ADGate.shown
    local claimed = claimedGroupMembers(groups, auras, keyPrefix, isMe)
    for auraName, auraCfg in pairs(auras) do





        local mine = resolvePoolMode(idSpec, auraName, frame, poolMine)
        local indicators = (type(auraCfg) == "table") and auraCfg.indicators
        if indicators then
            for _, indicator in ipairs(indicators) do
                local isSquare = indicator.type == "square"
                local isBar = indicator.type == "bar"
                if claimed and claimed[placedKey(keyPrefix, auraName, indicator)] then



                elseif indicator.enabled == false or not shown(indicator, isMe) then




                elseif isBar then


                    local ids, mutedEmpty = DF:BuildADIdentityFilters(idSpec, auraName, indicator)
                    local map = ids and ids.includeSpellIDs
                    if not map and not mutedEmpty then warnOtherUnresolved(auraName, (keyPrefix ~= "") and "Other Buffs" or "Spec") end
                    if map then
                        local key = placedKey(keyPrefix, auraName, indicator)
                        live[key] = true

                        local eff = memberEffective(hasMG, key, indicator)
                        local borderOn = placedBorderOn(indicator, false)
                        local alpha = tonumber(indicator.alpha) or 1
                        local structSig = barStructSig(indicator, borderOn, defs) .. adTooltipSig(frame)
                        local tuningSig = placedTuningSig(map, poolFilter(indicator, mine))
                        local coSig = barCoSig(frame, eff, borderOn, alpha, defs)

                        local entry = placed[key]
                        if not entry then
                            local borderSpec = borderOn and buildBarBorderSpec(frame, indicator) or nil
                            local handle = placedAcquire(frame, key, structSig,
                                buildBarConfig(frame, frame.unit, map, eff, borderSpec, defs, mine))
                            if handle then
                                applyPlacedAlpha(handle, alpha)
                                placed[key] = { handle = handle, structSig = structSig,
                                                tuningSig = tuningSig, coSig = coSig }
                            end
                        elseif entry.structSig ~= structSig then
                            do
                                local borderSpec = borderOn and buildBarBorderSpec(frame, indicator) or nil
                                entry.structSig, entry.tuningSig, entry.coSig = structSig, tuningSig, coSig
                                placedRestructure(entry, frame, key, structSig,
                                    buildBarConfig(frame, frame.unit, map, eff, borderSpec, defs, mine))
                                applyPlacedAlpha(entry.handle, alpha)
                            end
                        else
                            if entry.tuningSig ~= tuningSig then



                                entry.tuningSig = tuningSig
                                local cfg = buildBarConfig(frame, frame.unit, map, eff, nil, defs, mine)
                                placedTune(entry.handle, cfg)
                            end
                            if entry.coSig ~= coSig then
                                local borderSpec = borderOn and buildBarBorderSpec(frame, indicator) or nil
                                entry.coSig = coSig
                                entry.handle:ApplyStyle(
                                    buildBarStyle(indicator, borderSpec, defs),
                                    buildBarLayout(frame, eff))
                                applyPlacedAlpha(entry.handle, alpha)
                            end
                        end



                        syncAlertCompanion(frame, placed, live, key, map, eff, true, alpha, mine, defs)
                    end
                elseif isSquare or indicator.type == "icon" then


                    local ids, mutedEmpty = DF:BuildADIdentityFilters(idSpec, auraName, indicator)
                    local map = ids and ids.includeSpellIDs
                    if not map and not mutedEmpty then warnOtherUnresolved(auraName, (keyPrefix ~= "") and "Other Buffs" or "Spec") end
                    if map then
                        local key = placedKey(keyPrefix, auraName, indicator)
                        live[key] = true

                        local eff = memberEffective(hasMG, key, indicator)
                        local hideIcon = defOf(indicator, "hideIcon", defs, false) and true or false
                        local wantMissingP = indicator.showWhenMissing and true or false
                        local existingP = placed[key]
                        if existingP and (existingP.missing and true or false) ~= wantMissingP then
                            existingP.handle:Destroy(); placed[key] = nil
                        end
                      if wantMissingP then






                        local size = math.max(8, tonumber(defOf(indicator, "size", defs, 24)) or 24)
                        local borderOnM = placedBorderOn(indicator, hideIcon)
                        local anchorM = (type(eff.anchor) == "string" and eff.anchor) or "TOPLEFT"
                        local oxM, oyM = tonumber(eff.offsetX) or 0, tonumber(eff.offsetY) or 0
                        local scaleM = tonumber(defOf(indicator, "scale", defs, 1)) or 1
                        local structSig = includeSig(map) .. "|" .. (isSquare and "sq" or "ic")
                            .. "|miss|fl=" .. tostring(resolveLevel(indicator, defs.level))
                            .. "|fs=" .. tostring(resolveStrata(indicator, defs.strata) or "")
                            .. "|f=" .. poolFilter(indicator, mine)
                        local coSig = tconcat({
                            "sz=" .. tostring(size), "sc=" .. tostring(scaleM),
                            "an=" .. anchorM, "ox=" .. tostring(oxM), "oy=" .. tostring(oyM),
                            "al=" .. tostring(tonumber(indicator.alpha) or 1),
                            "hi=" .. tostring(hideIcon and 1 or 0),
                            "ds=" .. tostring(indicator.missingDesaturate and 1 or 0),
                            "co=" .. (isSquare and colSig(indicator.color) or ""),
                            "bd=" .. placedBorderRawSig(indicator, borderOnM),
                        }, "|")
                        local function placeM(handle)
                            handle:ClearAllPoints()
                            handle:SetPoint(anchorM, frame, anchorM, oxM, oyM)
                            local f = handle.GetFrame and handle:GetFrame()
                            if f then
                                pcall(function() f:SetScale(scaleM) end)



                                local pp = (DF:GetFrameDB(frame) or {}).pixelPerfect
                                DF:SnapPointToPixelGrid(f, pp)
                                if pp and not f:GetLeft() then



                                    local tries = 0
                                    f:SetScript("OnUpdate", function(fr)
                                        tries = tries + 1




                                        local gl = fr:GetLeft()
                                        if issecretvalue and issecretvalue(gl) then gl = nil end
                                        if gl or tries > 600 then
                                            fr:SetScript("OnUpdate", nil)
                                            DF:SnapPointToPixelGrid(fr, true)
                                        end
                                    end)
                                end
                            end
                        end
                        local entry = placed[key]


                        if entry and entry.structSig ~= structSig then
                            entry.handle:Destroy(); placed[key] = nil; entry = nil
                        end
                        if not entry then
                            local handle = DF.AuraContainer:Create(frame,
                                buildPlacedMissingConfig(frame.unit, map, indicator, mine, defs))
                            if handle then
                                placeM(handle)
                                stylePlacedMissingBadge(handle, frame, idSpec, auraName, indicator, isSquare, defs)
                                placed[key] = { handle = handle, structSig = structSig, coSig = coSig, missing = true }
                            end
                        elseif entry.coSig ~= coSig then
                            entry.coSig = coSig
                            if entry.handle.SetBadgeSize then entry.handle:SetBadgeSize(size, size) end
                            placeM(entry.handle)
                            stylePlacedMissingBadge(entry.handle, frame, idSpec, auraName, indicator, isSquare, defs)
                        end
                      else


                        local showStacks = defOf(indicator, "showStacks", defs, true) and true or false
                        local showDuration = defOf(indicator, "showDuration", defs, true) and true or false
                        local borderOn = placedBorderOn(indicator, hideIcon)
                        local alpha = tonumber(indicator.alpha) or 1




                        local structSig = placedStructSig(isSquare, hideIcon, showStacks,
                            showDuration, borderOn, indicator, defs) .. adTooltipSig(frame)
                        local tuningSig = placedTuningSig(map, poolFilter(indicator, mine))
                        local coSig = placedCoSig(eff, isSquare, borderOn, alpha, defs)

                        local entry = placed[key]
                        if not entry then
                            local borderSpec = borderOn and buildPlacedBorderSpec(frame, indicator, hideIcon, nil, defs) or nil


                            local handle = placedAcquire(frame, key, structSig,
                                buildPlacedConfig(frame, frame.unit, map, eff, isSquare, borderSpec, defs, mine))
                            if handle then
                                applyPlacedAlpha(handle, alpha)
                                placed[key] = { handle = handle, structSig = structSig,
                                                tuningSig = tuningSig, coSig = coSig }
                            end
                        elseif entry.structSig ~= structSig then



                            do
                                local borderSpec = borderOn and buildPlacedBorderSpec(frame, indicator, hideIcon, nil, defs) or nil
                                entry.structSig, entry.tuningSig, entry.coSig = structSig, tuningSig, coSig


                                placedRestructure(entry, frame, key, structSig,
                                    buildPlacedConfig(frame, frame.unit, map, eff, isSquare, borderSpec, defs, mine))
                                applyPlacedAlpha(entry.handle, alpha)
                            end
                        else
                            if entry.tuningSig ~= tuningSig then













                                entry.tuningSig = tuningSig
                                local cfg = buildPlacedConfig(frame, frame.unit, map, eff, isSquare, nil, defs, mine)
                                placedTune(entry.handle, cfg)
                            end
                            if entry.coSig ~= coSig then
                                local borderSpec = borderOn and buildPlacedBorderSpec(frame, indicator, hideIcon, nil, defs) or nil
                                entry.coSig = coSig
                                entry.handle:ApplyStyle(
                                    buildPlacedStyle(indicator, isSquare, borderSpec, defs),
                                    buildPlacedLayout(eff, defs))


                                applyPlacedAlpha(entry.handle, alpha)
                            end
                        end



                        syncAlertCompanion(frame, placed, live, key, map, eff, false, alpha, mine, defs)
                      end
                    end
                end
            end
        end
    end
end





















local function collectGroupMembers(frame, group, auras, idSpec, defs, mine)
    local recs
    for _, m in ipairs(group.members) do
        local auraCfg = auras and auras[m.auraName]
        local ind
        if type(auraCfg) == "table" and auraCfg.indicators then
            for _, x in ipairs(auraCfg.indicators) do
                if x.id == m.indicatorID then ind = x; break end
            end
        end
        if memberRenderable(ind) and Factory.ADGate.shown(ind, frame.dfADSyncMe) then


            local ids = DF:BuildADIdentityFilters(idSpec, m.auraName, ind)
            local map = ids and ids.includeSpellIDs
            if map then
                ind = memberView(ind, defs)
                local isSquare = ind.type == "square"
                local borderOn = placedBorderOn(ind, ind.hideIcon)
                recs = recs or {}
                recs[#recs + 1] = {


                    auraName    = m.auraName,
                    indicatorID = m.indicatorID,
                    indicator   = ind,
                    map         = map,






                    mine        = resolvePoolMode(idSpec, m.auraName, frame, mine),
                    isSquare    = isSquare,
                    borderOn    = borderOn,
                    size        = math.max(8, tonumber(defOf(ind, "size", defs, 24)) or 24),
                    borderSpec  = borderOn
                        and buildPlacedBorderSpec(frame, ind, ind.hideIcon, nil, defs) or nil,
                }
            end
        end
    end
    return recs
end










local function syncMemberGroupList(frame, mg, live, groups, auras, keyPrefix, idSpec, defs)
    if not groups then return end
    local mine = keyPrefix == ""
    for _, group in ipairs(groups) do
        if type(group) == "table" and group.kind ~= "filter" and group.enabled ~= false
           and type(group.members) == "table" and #group.members > 0 then
            local recs = collectGroupMembers(frame, group, auras, idSpec, defs, mine)
            if recs then
                local key = "mgroup:" .. keyPrefix .. tostring(group.id)
                live[key] = true

                local parts = {
                    groupStyleStructSig(group),
                    adTooltipSig(frame),
                    "fl=" .. tostring((defs and defs.level) or 40),
                    "f=" .. poolFilter(group, mine),
                    "n=" .. tostring(#recs),


                    "gl=" .. tconcat({
                        tostring(group.anchor), groupGrowth(group),
                        tostring(group.iconsPerRow), tostring(group.spacing),
                        tostring(group.iconSize), tostring(group.offsetX), tostring(group.offsetY),
                    }, ","),
                }
                for i, r in ipairs(recs) do






                    parts[#parts + 1] = "m" .. i .. "=" .. tostring(r.auraName)
                        .. ":" .. tostring(r.indicatorID)
                        .. "|" .. includeSig(r.map)




                        .. "|f=" .. poolFilter(group, r.mine)
                        .. "|" .. tostring(r.size)
                        .. "|" .. placedStructSig(r.isSquare, r.indicator.hideIcon,
                                     r.indicator.showStacks, r.indicator.showDuration,
                                     r.borderOn, r.indicator, defs)
                        .. "|" .. placedCoSig(r.indicator, r.isSquare, r.borderOn,
                                     tonumber(r.indicator.alpha) or 1, defs)
                end
                local structSig = tconcat(parts, "|")

                local entry = mg[key]
                if not entry then
                    local handle = DF.AuraContainer:Create(frame,
                        buildMemberGroupConfig(frame, group, recs, mine, defs))
                    if handle then mg[key] = { handle = handle, structSig = structSig } end
                elseif entry.structSig ~= structSig then
                    entry.structSig = structSig
                    entry.handle:Rebuild(buildMemberGroupConfig(frame, group, recs, mine, defs), structSig)
                end
            end
        end
    end
end

local function syncFilterGroupList(frame, fg, live, R, groups, keyPrefix, defs)

    local mine = keyPrefix == ""
    if not groups then return end
    for _, group in ipairs(groups) do
        if type(group) == "table" and group.kind == "filter" and group.enabled ~= false then


            local res, selSig = resolveFilterGroup(R, group)
            if res.kind == "include" and res.map and next(res.map) then
                local key = "fgroup:" .. keyPrefix .. tostring(group.id)
                live[key] = true








                local structSig = groupStyleStructSig(group)
                    .. "|fl=" .. tostring((defs and defs.level) or 40)
                    .. adTooltipSig(frame)
                local tuningSig = selSig
                    .. "|max=" .. tostring(math.max(1, tonumber(group.maxIcons) or 8))
                    .. groupSortSig(group)


                    .. "|f=" .. poolFilter(group, mine)
                local coSig = filterGroupCoSig(group)

                local entry = fg[key]
                if not entry then
                    local handle = DF.AuraContainer:Create(frame,
                        buildFilterGroupConfig(frame, res.map, group, mine, defs))
                    if handle then
                        fg[key] = { handle = handle, structSig = structSig,
                                    tuningSig = tuningSig, coSig = coSig }
                    end
                elseif entry.structSig ~= structSig then
                    entry.structSig, entry.tuningSig, entry.coSig = structSig, tuningSig, coSig
                    entry.handle:Rebuild(buildFilterGroupConfig(frame, res.map, group, mine, defs), structSig)
                else
                    if entry.tuningSig ~= tuningSig then









                        entry.tuningSig = tuningSig
                        local cfg = buildFilterGroupConfig(frame, res.map, group, mine, defs)
                        entry.handle.config.testEntries = cfg.testEntries
                        entry.handle:ApplyTuning(cfg)
                    end
                    if entry.coSig ~= coSig then
                        entry.coSig = coSig
                        entry.handle:ApplyStyle(
                            buildFilterGroupStyle(group, buildGroupBorderSpec(frame, group)),
                            buildFilterGroupLayout(group))
                    end
                end
            elseif res.kind == "exclude" then




                if not fgroupExcludeWarned[group] then
                    fgroupExcludeWarned[group] = true
                    if DF:DebugActive(DBG) then
                        DF:DebugWarn(DBG, "Filter group %s resolved to an exclude selection; skipping",
                            tostring(group.id))
                    end
                end
            end



        end
    end
end









local function pandemicBorderSpec(spec, cfg)
    if not (spec and wantsPandemicColor(cfg)) then return nil end
    local out = {}
    for k, v in pairs(spec) do out[k] = v end
    local pr, pg, pb, pa = readADColor(cfg.pandemicColor)
    out.color = { r = pr, g = pg, b = pb, a = pa }
    return out
end

local function syncBorderEntry(bd, frame, key, cfg, map, mine)
    local spec = buildBorderSpec(frame, cfg)
    if not spec then return false end

    local filt = poolFilter(cfg, mine)
    local wantMissing = cfg.showWhenMissing and true or false
    local existing = bd[key]
    if existing and (existing.missing and true or false) ~= wantMissing then
        existing.handle:Destroy(); bd[key] = nil
    end

    if wantMissing then







        local fdb = (DF.GetFrameDB and DF:GetFrameDB(frame)) or {}
        local mw, mh = tonumber(fdb.frameWidth) or 100, tonumber(fdb.frameHeight) or 20
        local capturedSpec = spec
        local coSig = "miss|" .. borderSpecSig(spec) .. "|" .. tostring(mw) .. "x" .. tostring(mh)
        syncFrameLevelMissing(bd, key, map, frame, frame, frame, mw, mh, 10, coSig,
            function(handle) styleBorderMissingBadge(handle, capturedSpec) end, filt)
        return true
    end



    local drawAbove = cfg.drawAboveFrameBorder ~= false
    local pdSpec = pandemicBorderSpec(spec, cfg)


    local structSig = "da=" .. tostring(drawAbove) .. (pdSpec and "|pd" or "")
        .. "|an=" .. borderAnimStructToken(spec)
    local tuningSig = placedTuningSig(map, filt)
    local coSig = borderSpecSig(spec) .. (pdSpec and ("|pd=" .. colSig(cfg.pandemicColor)) or "")

    local entry = bd[key]
    if not entry then
        local handle = DF.AuraContainer:Create(frame, stampGate(buildBorderConfig(frame.unit, map, spec, filt, drawAbove, pdSpec), cfg))
        if handle then
            bd[key] = { handle = handle, structSig = structSig,
                        tuningSig = tuningSig, coSig = coSig }
        end
    elseif entry.structSig ~= structSig then
        entry.structSig, entry.tuningSig, entry.coSig = structSig, tuningSig, coSig
        entry.handle:Rebuild(stampGate(buildBorderConfig(frame.unit, map, spec, filt, drawAbove, pdSpec), cfg), structSig)
    else
        if entry.tuningSig ~= tuningSig then
            entry.tuningSig = tuningSig
            entry.handle:ApplyTuning(stampGate(buildBorderConfig(frame.unit, map, spec, filt, drawAbove, pdSpec), cfg))
        end
        if entry.coSig ~= coSig then
            entry.coSig = coSig
            entry.handle:ApplyStyle({ border = { spec = spec, pandemicSpec = pdSpec } })
        end
    end
    return true
end












local function collectStackedBorders(spec, specAuras, otherAuras, isMe)
    local stackedBorders
    local shown = Factory.ADGate.shown
    for pool = 1, 2 do
        local auras = (pool == 1) and specAuras or otherAuras

        local idSpec = (pool == 1) and spec or nil
        if auras then
            for auraName, auraCfg in pairs(auras) do
                local typeCfg = (type(auraCfg) == "table") and auraCfg.border
                if typeCfg and typeCfg.enabled ~= false and typeCfg.ShowBorder ~= false
                   and typeCfg.borderMode == "custom" and shown(typeCfg, isMe) then
                    local map, mutedEmpty = unionIdentity(idSpec, auraName, typeCfg)

                    if not map and not mutedEmpty then warnOtherUnresolved(auraName, (pool == 2) and "Other Buffs" or "Spec") end
                    if map then
                        stackedBorders = stackedBorders or {}
                        stackedBorders[#stackedBorders + 1] = {
                            key  = (pool == 2) and (OTHER_PREFIX .. auraName) or auraName,
                            cfg  = typeCfg,
                            map  = map,
                            prio = auraCfg.priority or 5,
                            mine = (pool == 1),
                        }
                    end
                end
            end
        end
    end
    if not stackedBorders then return nil end


    table.sort(stackedBorders, function(a, b)
        if a.prio ~= b.prio then return a.prio > b.prio end
        if a.mine ~= b.mine then return a.mine end
        return a.key < b.key
    end)
    return stackedBorders
end
































local function collectFrameTints(spec, specAuras, otherAuras, typeKey, isMe)
    local list
    local shown = Factory.ADGate.shown
    for pool = 1, 2 do
        local auras = (pool == 1) and specAuras or otherAuras

        local idSpec = (pool == 1) and spec or nil
        if auras then
            for auraName, auraCfg in pairs(auras) do
                local typeCfg = (type(auraCfg) == "table") and auraCfg[typeKey]
                if typeCfg and typeCfg.enabled ~= false and typeCfg.color and shown(typeCfg, isMe) then
                    local map, mutedEmpty = unionIdentity(idSpec, auraName, typeCfg)

                    if not map and not mutedEmpty then warnOtherUnresolved(auraName, (pool == 2) and "Other Buffs" or "Spec") end
                    if map then
                        list = list or {}
                        list[#list + 1] = {
                            key  = (pool == 2) and (OTHER_PREFIX .. auraName) or auraName,
                            cfg  = typeCfg,
                            map  = map,
                            prio = auraCfg.priority or 5,
                            mine = (pool == 1),
                        }
                    end
                end
            end
        end
    end
    if not list then return nil end
    table.sort(list, function(a, b)
        if a.prio ~= b.prio then return a.prio < b.prio end
        if a.mine ~= b.mine then return b.mine end
        return a.key > b.key
    end)






    for i = 1, #list do list[i].auraKey = list[i].key end
    return list
end


local EMPTY_KEEP = {}






local function syncTintFamily(tints, tstore, store, orderKey, spec, syncOne)
    local parts = {}
    for i = 1, #tints do parts[i] = tints[i].key end
    local orderSig = tconcat(parts, "\1")
    if store[orderKey] ~= orderSig then
        store[orderKey] = orderSig
        teardownExceptSet(tstore, EMPTY_KEEP)
    end

    local missingKey
    for i = #tints, 1, -1 do
        local s = tints[i]


        if s.cfg.showWhenMissing and not resolveConditions(spec, s.cfg, s.mine) then
            missingKey = s.key
            break
        end
    end







    local n = #tints
    local keep, forceFrom = {}, nil
    for i = 1, #tints do
        local s = tints[i]







        s.sublevel = math.max(1, 6 - (n - i))
        s.rank = i
        if forceFrom then


            local e = tstore[s.key]
            if e and not e.chain then destroyEntry(e); tstore[s.key] = nil end
        end
        local kept, created = syncOne(s.key, s.cfg, s.map, s.mine, s.key == missingKey,
                                      s.sublevel, s.rank, s.auraKey or s.key)
        if kept then keep[s.key] = true end
        if created and not forceFrom then forceFrom = i end
    end
    teardownExceptSet(tstore, keep)
end






local function syncHealthbarTint(hb, frame, healthBar, spec, key, cfg, map, mine, asMissing,
                                 sublevel, rank, auraKey)




    local filt = poolFilter(cfg, resolvePoolMode(spec, auraKey or key, frame, mine))




    local pdColor = wantsPandemicColor(cfg) and cfg.pandemicColor or nil
    local colorCfg = cfg.color












    local lvlOffset = AD_HEALTHBAR_COVER_OFFSET + math.min((rank or 1) - 1, 3)





    local tintOpts = { pandemicColor = pdColor, sublevel = sublevel, levelOffset = lvlOffset }



    local chainHB = resolveConditions(spec, cfg, mine)
    if chainHB then
        local r, g, b, a = readADColor(colorCfg)
        local mode = slower(cfg.mode or "replace")
        local wholeBar = (mode == "tint") and (cfg.tintWholeBar and true or false) or false




        if wholeBar then
            local blend = healthbarBlend(mode, cfg.blend, a)
            syncConditionChain(hb, key, healthBar, frame.unit, chainHB, filt, "flat" .. (pdColor and "|pd" or "") .. "|l" .. tostring(lvlOffset),
                tconcat({ "flat", tostring(r), tostring(g), tostring(b), tostring(blend), tostring(sublevel),
                    pdColor and colSig(pdColor) or "-" }, "|"),
                function(m, f) return stampGate(buildOverlayTintConfig(frame.unit, m, r, g, b, blend, lvlOffset, f, tintOpts), cfg) end,
                function(h) h:ApplyStyle({ overlay = { tintColor = { r, g, b, blend },
                    tintPandemicColor = tintOpts.pandemicColor, sublevel = tintOpts.sublevel } }) end,
                AD_CHAIN_GATE_OFFSET)
        else
            local alpha = (mode == "replace") and 1 or healthbarBlend(mode, cfg.blend, a)
            local fdb = DF.GetFrameDB and DF:GetFrameDB(frame)
            local tex = (fdb and fdb.healthTexture) or "Interface\\TargetingFrame\\UI-StatusBar"
            local clampTo = healthBar.GetStatusBarTexture and healthBar:GetStatusBarTexture() or nil
            syncConditionChain(hb, key, healthBar, frame.unit, chainHB, filt, "cover" .. (pdColor and "|pd" or "") .. "|l" .. tostring(lvlOffset),
                tconcat({ "fill", tostring(r), tostring(g), tostring(b), tostring(alpha), tostring(tex), tostring(clampTo), tostring(sublevel),
                    pdColor and colSig(pdColor) or "-" }, "|"),
                function(m, f) return stampGate(buildHealthFillConfig(frame.unit, m, r, g, b, alpha, tex, clampTo, f, tintOpts), cfg) end,
                function(h) h:ApplyStyle({ overlay = { healthFill = { texture = tex, color = { r, g, b }, alpha = alpha, clampTo = clampTo,
                        pandemicColor = tintOpts.pandemicColor },
                    sublevel = tintOpts.sublevel } }) end,
                AD_CHAIN_GATE_OFFSET)
        end
        return true, false
    end
    dropChainEntry(hb, key)
    local existing = hb[key]
    local wantMissing = cfg.showWhenMissing and true or false
    if existing and (existing.missing and true or false) ~= wantMissing then
        destroyEntry(existing); hb[key] = nil
    end
    if wantMissing then


        if not asMissing then return false, false end












        local r, g, b, a = readADColor(colorCfg)
        local mode = slower(cfg.mode or "replace")
        local wholeBar = (mode == "tint") and (cfg.tintWholeBar and true or false) or false
        local blend = (mode == "replace") and a or healthbarBlend(mode, cfg.blend, a)
        local fdb = (DF.GetFrameDB and DF:GetFrameDB(frame)) or {}
        local mw, mh = tonumber(fdb.frameWidth) or 100, tonumber(fdb.frameHeight) or 20
        local clampTo = (not wholeBar) and healthBar.GetStatusBarTexture
            and healthBar:GetStatusBarTexture() or nil


        local coSig = tconcat({ "miss", tostring(r), tostring(g), tostring(b), tostring(blend),
            tostring(mw), tostring(mh), tostring(wholeBar), tostring(clampTo) }, "|")
        local before = hb[key]
        syncFrameLevelMissing(hb, key, map, frame, healthBar, healthBar, mw, mh, 1, coSig,
            function(handle) styleTintMissingBadge(handle, r, g, b, blend, clampTo) end, filt)

        return true, hb[key] ~= before
    end
    local r, g, b, a = readADColor(colorCfg)
    local mode = slower(cfg.mode or "replace")


    local wholeBar = (mode == "tint") and (cfg.tintWholeBar and true or false) or false









    local structSig = (wholeBar and "flat" or "cover") .. (pdColor and "|pd" or "") .. "|l" .. tostring(lvlOffset)
    local tuningSig = placedTuningSig(map, filt)
    local entry = hb[key]
    local created = false

    if wholeBar then

        local blend = healthbarBlend(mode, cfg.blend, a)
        local coSig = tconcat({ "flat", tostring(r), tostring(g), tostring(b), tostring(blend), tostring(sublevel),
                    pdColor and colSig(pdColor) or "-" }, "|")
        if not entry then
            local handle = DF.AuraContainer:Create(healthBar, stampGate(buildOverlayTintConfig(frame.unit, map, r, g, b, blend, lvlOffset, filt, tintOpts), cfg))
            if handle then
                hb[key] = { handle = handle, structSig = structSig,
                            tuningSig = tuningSig, coSig = coSig }
                created = true
            end
        elseif entry.structSig ~= structSig then
            entry.structSig, entry.tuningSig, entry.coSig = structSig, tuningSig, coSig
            entry.handle:Rebuild(stampGate(buildOverlayTintConfig(frame.unit, map, r, g, b, blend, lvlOffset, filt, tintOpts), cfg), structSig)
            created = true
        else
            if entry.tuningSig ~= tuningSig then
                entry.tuningSig = tuningSig
                entry.handle:ApplyTuning(stampGate(buildOverlayTintConfig(frame.unit, map, r, g, b, blend, lvlOffset, filt, tintOpts), cfg))
            end
            if entry.coSig ~= coSig then
                entry.coSig = coSig
                entry.handle:ApplyStyle({ overlay = { tintColor = { r, g, b, blend },
                    tintPandemicColor = tintOpts.pandemicColor, sublevel = tintOpts.sublevel } })
            end
        end
    else

        local alpha = (mode == "replace") and 1 or healthbarBlend(mode, cfg.blend, a)
        local fdb = DF.GetFrameDB and DF:GetFrameDB(frame)
        local tex = (fdb and fdb.healthTexture) or DF.STOCK_BAR_TEXTURE





        local clampTo = healthBar.GetStatusBarTexture and healthBar:GetStatusBarTexture() or nil
        local coSig = tconcat({ "fill", tostring(r), tostring(g), tostring(b), tostring(alpha), tostring(tex), tostring(clampTo), tostring(sublevel),
                    pdColor and colSig(pdColor) or "-" }, "|")
        if not entry then
            local handle = DF.AuraContainer:Create(healthBar, stampGate(buildHealthFillConfig(frame.unit, map, r, g, b, alpha, tex, clampTo, filt, tintOpts), cfg))
            if handle then
                hb[key] = { handle = handle, structSig = structSig,
                            tuningSig = tuningSig, coSig = coSig }
                created = true
            end
        elseif entry.structSig ~= structSig then
            entry.structSig, entry.tuningSig, entry.coSig = structSig, tuningSig, coSig
            entry.handle:Rebuild(stampGate(buildHealthFillConfig(frame.unit, map, r, g, b, alpha, tex, clampTo, filt, tintOpts), cfg), structSig)
            created = true
        else
            if entry.tuningSig ~= tuningSig then


                entry.tuningSig = tuningSig
                entry.handle:ApplyTuning(stampGate(buildHealthFillConfig(frame.unit, map, r, g, b, alpha, tex, clampTo, filt, tintOpts), cfg))
            end
            if entry.coSig ~= coSig then
                entry.coSig = coSig
                entry.handle:ApplyStyle({ overlay = { healthFill = { texture = tex, color = { r, g, b }, alpha = alpha, clampTo = clampTo,
                        pandemicColor = tintOpts.pandemicColor },
                    sublevel = tintOpts.sublevel } })
            end
        end
    end
    return true, created
end




local function syncBackgroundTint(bg, store, frame, spec, key, cfg, map, mine, asMissing, sublevel)
    local filt = poolFilter(cfg, resolvePoolMode(spec, key, frame, mine))


    local pdColor = wantsPandemicColor(cfg) and cfg.pandemicColor or nil
    local tintOpts = { pandemicColor = pdColor, sublevel = sublevel }








    local chainBG = resolveConditions(spec, cfg, mine)
    if chainBG then
        local r, g, b, a = readADColor(cfg.color)
        local mode = slower(cfg.mode or "tint")
        local blend = healthbarBlend(mode, cfg.blend, a)


        local bgHost = store.bgAnchor
        if not bgHost then
            bgHost = CreateFrame("Frame", nil, frame)
            bgHost:SetAllPoints(frame.background)
            store.bgAnchor = bgHost
        end
        local hbLvl = frame.healthBar and frame.healthBar:GetFrameLevel() or 3
        bgHost:SetFrameLevel(math.max(0, hbLvl - 3))


        syncConditionChain(bg, key, bgHost, frame.unit, chainBG, filt, "bgtint" .. (pdColor and "|pd" or ""),
            tconcat({ "bg", tostring(r), tostring(g), tostring(b), tostring(blend), tostring(sublevel),
                pdColor and colSig(pdColor) or "-" }, "|"),
            function(m, f) return stampGate(buildOverlayTintConfig(frame.unit, m, r, g, b, blend, 0, f, tintOpts), cfg) end,
            function(h) h:ApplyStyle({ overlay = { tintColor = { r, g, b, blend },
                    tintPandemicColor = tintOpts.pandemicColor, sublevel = tintOpts.sublevel } }) end,
            AD_CHAIN_GATE_OFFSET)
        return true, false
    end
    dropChainEntry(bg, key)
    local existing = bg[key]
    local wantMissing = cfg.showWhenMissing and true or false
    if existing and (existing.missing and true or false) ~= wantMissing then
        destroyEntry(existing); bg[key] = nil
    end
    if wantMissing then

        if not asMissing then return false, false end



        local r, g, b, a = readADColor(cfg.color)
        local mode = slower(cfg.mode or "tint")
        local blend = healthbarBlend(mode, cfg.blend, a)
        local fdb = (DF.GetFrameDB and DF:GetFrameDB(frame)) or {}
        local mw, mh = tonumber(fdb.frameWidth) or 100, tonumber(fdb.frameHeight) or 20
        local coSig = tconcat({ "miss", tostring(r), tostring(g), tostring(b), tostring(blend), tostring(mw), tostring(mh) }, "|")
        local before = bg[key]
        syncFrameLevelMissing(bg, key, map, frame, frame, frame.background, mw, mh, 0, coSig,
            function(handle) styleTintMissingBadge(handle, r, g, b, blend) end, filt)
        return true, bg[key] ~= before
    end
    local bgAnchor = store.bgAnchor
    if not bgAnchor then
        bgAnchor = CreateFrame("Frame", nil, frame)
        bgAnchor:SetAllPoints(frame.background)
        store.bgAnchor = bgAnchor
    end


    local hbLevel = frame.healthBar and frame.healthBar:GetFrameLevel() or 3
    bgAnchor:SetFrameLevel(math.max(0, hbLevel - 3))

    local r, g, b, a = readADColor(cfg.color)
    local mode = slower(cfg.mode or "tint")
    local blend = healthbarBlend(mode, cfg.blend, a)




    local structSig = "bgtint" .. (pdColor and "|pd" or "")
    local tuningSig = placedTuningSig(map, filt)
    local coSig = tconcat({ tostring(r), tostring(g), tostring(b), tostring(blend), tostring(sublevel),
        pdColor and colSig(pdColor) or "-" }, "|")

    local entry = bg[key]
    local created = false
    if not entry then
        local handle = DF.AuraContainer:Create(bgAnchor, stampGate(buildOverlayTintConfig(frame.unit, map, r, g, b, blend, 0, filt, tintOpts), cfg))
        if handle then
            bg[key] = { handle = handle, structSig = structSig,
                        tuningSig = tuningSig, coSig = coSig }
            created = true
        end
    elseif entry.structSig ~= structSig then
        entry.structSig, entry.tuningSig, entry.coSig = structSig, tuningSig, coSig
        entry.handle:Rebuild(stampGate(buildOverlayTintConfig(frame.unit, map, r, g, b, blend, 0, filt, tintOpts), cfg), structSig)
        created = true
    else
        if entry.tuningSig ~= tuningSig then
            entry.tuningSig = tuningSig
            entry.handle:ApplyTuning(stampGate(buildOverlayTintConfig(frame.unit, map, r, g, b, blend, 0, filt, tintOpts), cfg))
        end
        if entry.coSig ~= coSig then
            entry.coSig = coSig
            entry.handle:ApplyStyle({ overlay = { tintColor = { r, g, b, blend },
                    tintPandemicColor = tintOpts.pandemicColor, sublevel = tintOpts.sublevel } })
        end
    end
    return true, created
end















function Factory:SyncFrame(frame)
    if not frame or not frame.unit then return end
    if not (DF.AuraContainer and DF.AuraContainer.IsSupported()) then return end


    frame.dfADLastSyncAt = GetTime()


    frame.dfADSyncVer, frame.dfADSyncUnit = DF.auraLayoutVersion, frame.unit




    frame.dfADSyncMe = Factory.ADGate.frameIsMe(frame)






    if DF:MemTestDisabled("enableAuraDesigner") then
        if not frame.dfADMemTestCleared then
            frame.dfADMemTestCleared = true
            self:ClearFrame(frame)
        end
        return
    end
    frame.dfADMemTestCleared = nil

    local adDB = DF.ResolveAuraDesigner and DF:ResolveAuraDesigner(frame)
    if not adDB then
















        if not frame.dfADNoCfgCleared then
            frame.dfADNoCfgCleared = true
            self:ClearFrame(frame)
        end
        return
    end
    frame.dfADNoCfgCleared = nil





    if frame.dfAD_activeInstanceIDs then wipe(frame.dfAD_activeInstanceIDs) end

    local Engine = DF.AuraDesigner.Engine
    local spec = Engine and Engine.ResolveSpec and Engine:ResolveSpec(adDB)
    if not spec then
        self:ClearFrame(frame)
        return
    end




    if (not adDB._specScopedV1 or not adDB._specScopedV2) and DF.MigrateAuraDesignerSpecScope then
        DF.MigrateAuraDesignerSpecScope(adDB)
    end
    if DF.MigrateAuraDesignerInstancesLazy then DF.MigrateAuraDesignerInstancesLazy(adDB) end
    if DF.MigrateAuraDesignerBorderKeysLazy then DF.MigrateAuraDesignerBorderKeysLazy(adDB) end
    if DF.MigrateAuraDesignerPrioritiesLazy then DF.MigrateAuraDesignerPrioritiesLazy(adDB) end
    if DF.MigrateAuraDesignerAbsoluteLevelsLazy then DF.MigrateAuraDesignerAbsoluteLevelsLazy(adDB) end
    if DF.MigrateAuraDesignerAbsoluteLevelsV2Lazy then DF.MigrateAuraDesignerAbsoluteLevelsV2Lazy(adDB) end



    if DF.MigrateAuraDesignerDefaultRefreshLazy then DF.MigrateAuraDesignerDefaultRefreshLazy(adDB) end




    if DF.MigrateAuraDesignerOrphanAuraKeysLazy then DF.MigrateAuraDesignerOrphanAuraKeysLazy(adDB) end



    if DF.MigrateAuraDesignerIndicatorStrataLazy then DF.MigrateAuraDesignerIndicatorStrataLazy(adDB) end

    local store = frame.dfADFactory
    if not store then store = {}; frame.dfADFactory = store end





    do
        local u = frame.unit
        for _, storeKey in ipairs({ "healthbar", "background", "border", "placed",
                                    "nametext", "healthtext", "fgroups", "dgroups" }) do
            local t = store[storeKey]
            if t then
                for _, entry in pairs(t) do
                    local h = entry and entry.handle
                    if h and h.GetUnit and h:GetUnit() ~= u and h.SetUnit then
                        h:SetUnit(u)
                    end
                end
            end
        end
    end

    local specAuras = adDB.auras and adDB.auras[spec]





    local otherAuras = adDB.otherAuras











    local defs = resolveDefs(adDB)









    local healthBar = frame.healthBar
    if healthBar then
        local hb = store.healthbar
        if not hb then hb = {}; store.healthbar = hb end

        local tints = collectFrameTints(spec, specAuras, otherAuras, "healthbar", frame.dfADSyncMe)
        if tints then
            syncTintFamily(tints, hb, store, "healthbarOrder", spec,







                function(key, cfg, map, mine, asMissing, sublevel, rank, auraKey)
                    return syncHealthbarTint(hb, frame, healthBar, spec, key, cfg, map, mine,
                                             asMissing, sublevel, rank, auraKey)
                end)
        else

            teardownExcept(hb, nil)
            store.healthbarOrder = nil
        end
    end











    if frame.background then
        local bg = store.background
        if not bg then bg = {}; store.background = bg end

        local tints = collectFrameTints(spec, specAuras, otherAuras, "background", frame.dfADSyncMe)
        if tints then
            syncTintFamily(tints, bg, store, "backgroundOrder", spec,
                function(key, cfg, map, mine, asMissing, sublevel)
                    return syncBackgroundTint(bg, store, frame, spec, key, cfg, map, mine, asMissing, sublevel)
                end)






            if not next(bg) then
                store.backgroundOrder = nil
                releaseBgAnchor(store)
            end
        else

            teardownExcept(bg, nil)
            store.backgroundOrder = nil
            releaseBgAnchor(store)
        end
    end







    do
        local bd = store.border
        if not bd then bd = {}; store.border = bd end






        local bestName, bestCfg, bestMap, _, bestPool = pickWinner(spec, specAuras, otherAuras, "border",
            function(c) return c.ShowBorder ~= false and c.borderMode ~= "custom" end, frame.dfADSyncMe)


        local stacked = collectStackedBorders(spec, specAuras, otherAuras, frame.dfADSyncMe)
















        local function syncPriorityBorder()
            if not bestName then return false end
            local bestSpec = buildBorderSpec(frame, bestCfg)
            if not bestSpec then return false end
            local chainLinks = resolveConditions(spec, bestCfg, bestPool == 1)
            if not chainLinks then
                dropChainEntry(bd, bestName)
                return syncBorderEntry(bd, frame, bestName, bestCfg, bestMap,
                    resolvePoolMode(spec, bestName, frame, bestPool == 1))
            end
            local filt = poolFilter(bestCfg, resolvePoolMode(spec, bestName, frame, bestPool == 1))
            local drawAboveBD = bestCfg.drawAboveFrameBorder ~= false


            local pdChain = pandemicBorderSpec(bestSpec, bestCfg)
            return syncConditionChain(bd, bestName, frame, frame.unit, chainLinks, filt,
                "da=" .. tostring(drawAboveBD) .. (pdChain and "|pd" or "")
                    .. "|an=" .. borderAnimStructToken(bestSpec),
                borderSpecSig(bestSpec) .. (pdChain and ("|pd=" .. colSig(bestCfg.pandemicColor)) or ""),
                function(map, f) return stampGate(buildBorderConfig(frame.unit, map, bestSpec, f, drawAboveBD, pdChain), bestCfg) end,
                function(h) h:ApplyStyle({ border = { spec = bestSpec, pandemicSpec = pdChain } }) end,
                AD_CHAIN_GATE_OFFSET) and true or false
        end

        if not stacked then


            if not syncPriorityBorder() then
                bestName = nil
            end
            teardownExcept(bd, bestName)
        else
            local keep = {}
            if syncPriorityBorder() then
                keep[bestName] = true
            end
            for i = 1, #stacked do
                local s = stacked[i]




                if syncBorderEntry(bd, frame, s.key, s.cfg, s.map,
                    resolvePoolMode(spec, s.key, frame, s.mine)) then
                    keep[s.key] = true
                end
            end
            teardownExceptSet(bd, keep)
        end
    end










    do
        local TDRender = DF.TextDesigner and DF.TextDesigner.Render
        for typeKey, category in pairs(TEXT_MIRROR_TYPES) do
            local st = store[typeKey]
            if not st then st = {}; store[typeKey] = st end

            local bestName, bestCfg, bestMap, _, bestPool = pickWinner(spec, specAuras, otherAuras, typeKey,
                function(c) return c.color and not c.showWhenMissing end, frame.dfADSyncMe)
            if bestName and TDRender then
                local filt = poolFilter(bestCfg, resolvePoolMode(spec, bestName, frame, bestPool == 1))
                local r, g, b, a = readADColor(bestCfg.color)
                local color = { r = r, g = g, b = b, a = a }




                local chainTX = resolveConditions(spec, bestCfg, bestPool == 1)
                if chainTX then
                    local cat = category
                    syncConditionChain(st, bestName, frame, frame.unit, chainTX, filt,
                        "mirrorhost", colSig(bestCfg.color),
                        function(map, f)




                            return stampGate(buildMirrorHostConfig(frame.unit, map, function(host)
                                local e = st[bestName]
                                if e then e.host = host end
                                st._lastHost = host
                                TDRender:EnableMirrors(frame, cat, host, color)
                            end, f), bestCfg)
                        end,


                        function()
                            local e = st[bestName]
                            if e and e.host then TDRender:EnableMirrors(frame, cat, e.host, color) end
                        end,
                        AD_TEXT_CHAIN_GATE_OFFSET)
                else


                local structSig = "mirrorhost"
                local tuningSig = placedTuningSig(bestMap, filt)
                local coSig = colSig(bestCfg.color)



                local function onHost(host)
                    local e = st[bestName]
                    if e then e.host = host end
                    st._lastHost = host
                    TDRender:EnableMirrors(frame, category, host, color)
                end
                dropChainEntry(st, bestName)
                local entry = st[bestName]
                if not entry then
                    local handle = DF.AuraContainer:Create(frame,
                        stampGate(buildMirrorHostConfig(frame.unit, bestMap, onHost, filt), bestCfg))
                    if handle then
                        st[bestName] = { handle = handle, structSig = structSig,
                                         tuningSig = tuningSig, coSig = coSig,
                                         host = st._lastHost }
                    end
                elseif entry.structSig ~= structSig then












                    entry.structSig, entry.tuningSig, entry.coSig = structSig, tuningSig, coSig
                    entry.handle:Rebuild(stampGate(buildMirrorHostConfig(frame.unit, bestMap, onHost, filt), bestCfg))
                elseif entry.tuningSig ~= tuningSig then







                    entry.tuningSig = tuningSig
                    entry.handle:ApplyTuning(stampGate(buildMirrorHostConfig(frame.unit, bestMap, onHost, filt), bestCfg))
                elseif entry.coSig ~= coSig then
                    entry.coSig = coSig
                    entry.handle:ApplyStyle({ overlay = { mirrorHost = { onHost = onHost } } })
                elseif entry.host and not (frame._tdMirrors and frame._tdMirrors[category]) then



                    TDRender:EnableMirrors(frame, category, entry.host, color)
                end
                end
            elseif TDRender then
                TDRender:DisableMirrors(frame, category)
            end

            st._lastHost = nil
            teardownExcept(st, bestName)
        end
    end









    do
        local placed = store.placed
        if not placed then placed = {}; store.placed = placed end
        local live = {}







        local hasMG, hasOtherMG = arrangeMemberGroups(adDB, spec, specAuras, otherAuras)



        if specAuras then
            syncPlacedPool(frame, placed, live, hasMG, specAuras, "", spec, defs,
                adDB.layoutGroups and adDB.layoutGroups[spec])
        end



        if otherAuras then
            syncPlacedPool(frame, placed, live, hasOtherMG, otherAuras, OTHER_PREFIX, nil, defs,
                adDB.otherLayoutGroups)
        end




        for key, entry in pairs(placed) do
            if not live[key] then
                if entry.handle then entry.handle:Destroy() end
                placed[key] = nil
            end
        end
    end















    do
        local fg = store.fgroups
        if not fg then fg = {}; store.fgroups = fg end
        local live = {}

        local R = DF.FilterRegistry
        if R then
            syncFilterGroupList(frame, fg, live, R, adDB.layoutGroups and adDB.layoutGroups[spec], "", defs)
            syncFilterGroupList(frame, fg, live, R, adDB.otherLayoutGroups, OTHER_PREFIX, defs)
        end




        syncMemberGroupList(frame, fg, live, adDB.layoutGroups and adDB.layoutGroups[spec],
            specAuras, "", spec, defs)
        syncMemberGroupList(frame, fg, live, adDB.otherLayoutGroups,
            otherAuras, OTHER_PREFIX, nil, defs)


        for key, entry in pairs(fg) do
            if not live[key] then
                if entry.handle then entry.handle:Destroy() end
                fg[key] = nil
            end
        end
    end

















    do
        local dg = store.dgroups
        if not dg then dg = {}; store.dgroups = dg end
        local live = {}

        local groups = adDB.debuffGroups
        if groups then











            local dedupOn = adDB.debuffGroupDedup ~= false
            local claimedSoFar


            local racialSelf = DF.IsRacialDispelSelf and DF:IsRacialDispelSelf(frame.unit) or false
            for _, group in ipairs(groups) do
                if type(group) == "table" and group.enabled ~= false then


                    local records, recStructSig, recTuningSig =
                        resolveDebuffGroup(group, dedupOn and claimedSoFar or nil, racialSelf)

                    if dedupOn and type(group.selection) == "table" then
                        claimedSoFar = foldGroupClaims(group.selection, claimedSoFar)
                    end
                    if records then
                        local key = "dgroup:" .. tostring(group.id)
                        live[key] = true


                        local structSig = recStructSig
                            .. groupStyleStructSig(group)
                            .. "|fl=" .. tostring((defs and defs.level) or 40)
                            .. adTooltipSig(frame)
                        local tuningSig = recTuningSig
                            .. "|max=" .. tostring(math.max(1, tonumber(group.maxIcons) or 4))
                            .. groupSortSig(group)
                        local coSig = filterGroupCoSig(group, 4)

                        local entry = dg[key]
                        if not entry then
                            local handle = DF.AuraContainer:Create(frame,
                                buildDebuffGroupConfig(frame, records, group, defs))
                            if handle then
                                dg[key] = { handle = handle, structSig = structSig,
                                            tuningSig = tuningSig, coSig = coSig }
                            end
                        elseif entry.structSig ~= structSig then
                            entry.structSig, entry.tuningSig, entry.coSig = structSig, tuningSig, coSig
                            entry.handle:Rebuild(buildDebuffGroupConfig(frame, records, group, defs), structSig)
                        else
                            if entry.tuningSig ~= tuningSig then












                                entry.tuningSig = tuningSig
                                local cfg = buildDebuffGroupConfig(frame, records, group, defs)
                                entry.handle.config.filter = cfg.filter
                                entry.handle:ApplyTuning(cfg)
                            end
                            if entry.coSig ~= coSig then
                                entry.coSig = coSig
                                entry.handle:ApplyStyle(
                                    buildFilterGroupStyle(group, buildGroupBorderSpec(frame, group), true),
                                    buildFilterGroupLayout(group, 4))
                            end
                        end
                    end
                end
            end
        end


        for key, entry in pairs(dg) do
            if not live[key] then
                if entry.handle then entry.handle:Destroy() end
                dg[key] = nil
            end
        end
    end





    if not DF:FrameInTestScope(frame, "any") then
        self:SyncSound(frame)
    end












    if frame.dfIsTestFrame and DF.InvalidateTestLabels then DF:InvalidateTestLabels() end
end





















local function adGateSafe(v)
    local s = tostring(v)
    return (s:gsub("|", "||"):gsub("[%z\1-\31]", "?"))
end

local function adGateShown(f)
    if not f then return "-" end
    local ok, s = pcall(f.IsShown, f)
    if not ok then return "ERR" end
    if issecretvalue and issecretvalue(s) then return "SECRET" end
    return tostring(s)
end



local AD_GATE_FAMILIES = {
    "placed", "fgroups", "dgroups", "border",
    "healthbar", "background", "nametext", "healthtext",
}

function Factory:DebugDumpADGate()
    local o = DF:Out("AD Gate")
    local CAP = 80
    local n, suspects = 0, 0

    local function dumpFrame(frame)
        local store = frame and frame.dfADFactory
        if type(store) ~= "table" then return end
        local unit = frame.unit
        for _, fam in ipairs(AD_GATE_FAMILIES) do
            local tbl = store[fam]
            if type(tbl) == "table" then
                for key, entry in pairs(tbl) do
                    if type(entry) == "table" then
                        n = n + 1
                        if n <= CAP then
                            local h = entry.handle
                            local chain = entry.chain





                            local isSlot = isSlotHandle and isSlotHandle(h) or false
                            local hGate, hShown, bShown, extra
                            local oShown = "-"
                            if isSlot then
                                hGate = (h and (h._deathLatched or h._visLatched)) and true or false




                                local pf = h and h._pushedFilter
                                local cc = h and h.owner and h.owner.container
                                local darkEn
                                if cc and cc.IsAuraSlotEnabled then
                                    local okR, en = pcall(cc.IsAuraSlotEnabled, cc, h.key)
                                    local secretEn = issecretvalue and issecretvalue(en) or false
                                    if okR and not secretEn then darkEn = not en end
                                end
                                hShown = (pf == nil) and "-"
                                    or (darkEn == nil and "?" or (darkEn and "false" or "true"))








                                local btn = (h and h.GetButton) and h:GetButton() or nil
                                bShown = btn and adGateShown(btn) or "-"




                                local oAnchor = h and h.owner and h.owner.anchor
                                oShown = oAnchor and adGateShown(oAnchor) or "-"
                                extra = ("SLOT pushed=[%s] pushOK=%s parked=%s btn=%s owner=%s"):format(
                                    adGateSafe(h and h._pushedFilter),
                                    tostring(h and h._pushOK),
                                    tostring((h and h.parked) or false),
                                    bShown, oShown)
                            else
                                hGate = (h and h._deathLatched) and true or false
                                hShown = adGateShown(h and h.frame)
                                local badge = (h and h.GetBadgeFrame) and h:GetBadgeFrame() or nil
                                bShown = badge and adGateShown(badge) or "-"
                                extra = ("pdv=%s"):format(
                                    tostring((h and h.config and h.config.parentDrivenVisibility) or false))
                            end




                            if hGate and (hShown == "true" or bShown == "true"
                                or oShown == "true") then
                                suspects = suspects + 1
                            end
                            print(("    " .. DF.OUT.SECTION .. "%d|r %s key=%s unit=%s chain=%s death=%s shown=%s badge=%s %s"):format(
                                n, adGateSafe(fam), adGateSafe(key), adGateSafe(unit),
                                chain and tostring(#chain) or "-",
                                tostring(hGate), hShown, bShown, extra))
                            if type(chain) == "table" then
                                for i = 1, #chain do
                                    local L = chain[i]
                                    if L then
                                        print(("        L%d death=%s shown=%s pdv=%s mode=%s"):format(
                                            i,
                                            tostring((L._deathLatched) and true or false),
                                            adGateShown(L.frame),
                                            tostring((L.config and L.config.parentDrivenVisibility) or false),
                                            adGateSafe(L.config and L.config.mode or "?")))
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    if DF.IterateAllFrames then pcall(function() DF:IterateAllFrames(dumpFrame) end) end




    if DF.IteratePinnedFrames then pcall(function() DF.IteratePinnedFrames(dumpFrame) end) end

    o:Section("Summary")
    o:Line(("placements: %d"):format(n), n > 0 and "GOOD" or "NEUTRAL")
    o:Line(("gated but still shown: %d"):format(suspects), suspects > 0 and "BAD" or "GOOD")
    if n > CAP then o:Line(("… capped at %d rows"):format(CAP), "NEUTRAL") end
    if suspects == 0 then
        o:Line("Nothing is rendering against its gate verdict. If an icon is still visible it is drawn outside the handle/chain/badge set this dump covers.", "NEUTRAL")
    end
end





function Factory:ClearFrame(frame)
    local store = frame and frame.dfADFactory
    if not store then return end
    teardownExcept(store.healthbar or {}, nil)
    teardownExcept(store.background or {}, nil)


    store.healthbarOrder, store.backgroundOrder = nil, nil
    teardownExcept(store.border or {}, nil)
    teardownExcept(store.placed or {}, nil)

    teardownExcept(store.fgroups or {}, nil)
    teardownExcept(store.dgroups or {}, nil)
    teardownExcept(store.nametext or {}, nil)


    Factory:ClearHelperSounds(frame)
    teardownExcept(store.healthtext or {}, nil)

    if DF.TextDesigner and DF.TextDesigner.Render then
        DF.TextDesigner.Render:DisableMirrors(frame, "name")
        DF.TextDesigner.Render:DisableMirrors(frame, "health")
    end
    releaseBgAnchor(store)


    self:SyncSound(frame)




    if frame.dfIsTestFrame and DF.InvalidateTestLabels then DF:InvalidateTestLabels() end
end








































do
    local function safeNum(fn, obj)
        local ok, v = pcall(fn, obj)
        if not ok then return "err" end
        if issecretvalue and issecretvalue(v) then return "secret" end
        return tostring(v)
    end
    local function dumpHandle(tag, key, h)
        if not h then print("    " .. tag .. " [" .. key .. "] " .. DF.OUT.BAD .. "handle=nil|r") return end
        local backend = h.backend
        local c = backend and backend.container
        local groups = backend and backend.groupKeys and #backend.groupKeys or 0
        local badge = h.badge
        local win = h.frame
        local badgeAnchorOK = "?"
        if badge and c then
            local ok, _, relTo = pcall(badge.GetPoint, badge, 1)
            if ok then badgeAnchorOK = tostring(relTo == c) end
        end
        print(("    %s [%s] unit=%s groups=%d container=%s children=%s enabled=%s badgeShown=%s badge->container=%s clip=%s winSize=%sx%s"):format(
            tag, key, tostring(h.config and h.config.unit),
            groups, tostring(c ~= nil),
            c and safeNum(c.GetNumChildren, c) or "-",
            c and safeNum(c.IsEnabled, c) or "-",
            badge and safeNum(badge.IsShown, badge) or "-",
            badgeAnchorOK,
            win and safeNum(win.DoesClipChildren, win) or "-",
            win and safeNum(win.GetWidth, win) or "-",
            win and safeNum(win.GetHeight, win) or "-"))
    end





    local markers = {}
    local function markBadge(tag, h)
        local badge = h and h.badge
        if not badge then return end
        local m = markers[badge]
        if not m then
            m = CreateFrame("Frame", nil, UIParent)
            m:SetSize(10, 10)
            m:SetFrameStrata("TOOLTIP")
            local t = m:CreateTexture(nil, "OVERLAY")
            t:SetAllPoints(m)
            t:SetColorTexture(tag == "MB" and 0 or 1, tag == "MB" and 1 or 0, 1, 1)
            markers[badge] = m
        end
        m:ClearAllPoints()
        m:SetPoint("CENTER", badge, "TOPLEFT", 0, 0)
        m:Show()
    end
    function DF:DebugADMissingMark()
        local n = 0
        local function scan(frame)
            local store = frame and frame.dfADFactory
            if store then
                for _, storeKey in ipairs({ "healthbar", "background", "border", "placed" }) do
                    local t = store[storeKey]
                    if t then
                        for _, entry in pairs(t) do
                            if entry and entry.missing and entry.handle then
                                markBadge("AD", entry.handle); n = n + 1
                            end
                        end
                    end
                end
            end
            if frame and frame.missingFactory then
                for _, h in pairs(frame.missingFactory) do markBadge("MB", h); n = n + 1 end
            end
        end
        if DF.IteratePartyFrames then DF:IteratePartyFrames(scan) end
        if DF.IterateRaidFrames then DF:IterateRaidFrames(scan) end
        local o = DF:Out("Aura Designer", "missing markers placed")
        o:Field("markers", n, n > 0 and "GOOD" or "WARN")
        o:Line("magenta = AD, cyan = MB. Watch whether they SLIDE when the aura is applied.", "NEUTRAL")
    end
    function DF:DebugADMissing()
        local o = DF:Out("Aura Designer", "missing-mode probe")
        local function scan(frame)
            if not frame or not frame.unit then return end
            local shown
            local store = frame.dfADFactory
            if store then
                for _, storeKey in ipairs({ "healthbar", "background", "border", "placed" }) do
                    local t = store[storeKey]
                    if t then
                        for key, entry in pairs(t) do
                            if entry and entry.missing then
                                if not shown then shown = true; o:Section("unit " .. tostring(frame.unit)) end
                                dumpHandle("AD:" .. storeKey, tostring(key), entry.handle)
                            end
                        end
                    end
                end
            end

            if frame.missingFactory then
                for key, h in pairs(frame.missingFactory) do
                    if not shown then shown = true; o:Section("unit " .. tostring(frame.unit)) end
                    dumpHandle("MB", tostring(key), h)
                end
            end
        end
        if DF.IteratePartyFrames then DF:IteratePartyFrames(scan) end
        if DF.IterateRaidFrames then DF:IterateRaidFrames(scan) end
        o:Line("Run once with the aura absent and once applied, then compare 'children'.", "NEUTRAL")
        o:Siblings("admissing")
    end
end







