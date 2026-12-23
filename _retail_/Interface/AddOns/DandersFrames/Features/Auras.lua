local addonName, DF = ...







local pairs, ipairs, type, pcall, wipe = pairs, ipairs, type, pcall, wipe
local C_UnitAuras = C_UnitAuras


local UnitExists = UnitExists
local UnitIsDeadOrGhost = UnitIsDeadOrGhost
local UnitIsConnected = UnitIsConnected
local UnitIsPlayer = UnitIsPlayer
local InCombatLockdown = InCombatLockdown
local issecretvalue = issecretvalue
local C_CurveUtil = C_CurveUtil




local BuildDirectDefensiveFilters






























local AuraFilters = setmetatable({}, {
    __index = function(_, key)
        local t = AuraUtil and AuraUtil.AuraFilters
        return t and t[key] or nil
    end,
})




local cachedPartyBuffFilters = nil
local cachedRaidBuffFilters = nil
local cachedDefensiveFilters = nil




















local function UseForeverRaidBuffFallback(db)
    if not (DF.IS_FOREVER and DF.FilterRegistry) or db.directBuffShowAll then return false end
    local res = DF.FilterRegistry:ResolveSelection(db.buffFilterSelection, false)
    return res.kind == "include" and next(res.map) == nil
end

local function BuildDirectBuffFilters(db)
    local f = db.directBuffOnlyMine and "HELPFUL|PLAYER" or "HELPFUL"
    if UseForeverRaidBuffFallback(db) then
        f = f .. "|" .. (AuraFilters.Raid or "RAID")
    end
    if db.buffDeduplicateDefensives and db.defensiveIconEnabled
        and AuraFilters.BigDefensive and DF.FilterRegistry then
        local res = DF.FilterRegistry:ResolveSelection(db.defensiveFilterSelection, false)


        if res.kind ~= "include" and res.kind ~= "exclude" then
            f = f .. "|!" .. AuraFilters.BigDefensive
        end
    end
    return { f }
end





local DISPEL_TYPES = { Magic = true, Curse = true, Disease = true, Poison = true, Bleed = true }





DF.DispelTypeMap = DISPEL_TYPES















































































local DISPEL_SPELLS = {
    DRUID = {
        { id = 88423,  types = { Magic = true, Poison = true, Curse = true } },
        { id = 2782,   types = { Poison = true, Curse = true } },
    },
    EVOKER = {
        { id = 360823, types = { Magic = true, Poison = true } },
        { id = 365585, types = { Poison = true } },
        { id = 374251, types = { Poison = true, Disease = true, Curse = true, Bleed = true } },
        { id = 378438, types = { Magic = true } },
    },
    HUNTER = {



        { id = 459517, types = { Poison = true, Disease = true }, talent = true },
    },
    MAGE = {





        { id = 475,    types = { Curse = true } },




    },
    MONK = {
        { id = 115450, types = { Magic = true, Poison = true, Disease = true } },





        { id = 218164, types = { Poison = true, Disease = true } },

        { id = 388874, types = { Poison = true, Disease = true }, talent = true },
    },
    PALADIN = {
        { id = 4987,   types = { Magic = true, Poison = true, Disease = true } },


        { id = 213644, types = { Poison = true, Disease = true } },
    },
    PRIEST = {
        { id = 527,    types = { Magic = true } },
        { id = 32375,  types = { Magic = true } },
        { id = 213634, types = { Disease = true } },

        { id = 390632, types = { Disease = true }, talent = true },
    },
    SHAMAN = {
        { id = 77130,  types = { Magic = true, Curse = true } },
        { id = 51886,  types = { Curse = true } },

        { id = 383013, types = { Poison = true }, talent = true },
    },
    WARLOCK = {






        { id = 89808,  types = { Magic = true }, pet = true },
    },
}



local RACIAL_DISPEL = {
    Dwarf = { Bleed = true },
}












local function PlayerKnowsSpell(id, isTalent, isPet)
    local sb, en = C_SpellBook, Enum and Enum.SpellBookSpellBank
    if not (sb and en) then return nil end
    local bank = isPet and en.Pet or en.Player
    if not bank then return nil end
    if isTalent then
        if sb.IsSpellKnown then return sb.IsSpellKnown(id, bank) and true or false end



        return nil
    end
    if sb.IsSpellInSpellBook then
        return sb.IsSpellInSpellBook(id, bank, true) and true or false
    end
    if sb.IsSpellKnown then return sb.IsSpellKnown(id, bank) and true or false end
    return nil
end




function DF:GetPlayerDispelCapability()
    local _, class = UnitClass("player")
    local types, via = {}, {}
    for _, entry in ipairs(DISPEL_SPELLS[class] or {}) do
        if PlayerKnowsSpell(entry.id, entry.talent, entry.pet) == true then
            for t in pairs(entry.types) do
                if not types[t] then
                    types[t] = true
                    via[t] = entry.id
                end
            end
        end
    end
    local _, race = UnitRace("player")
    local racial = race and RACIAL_DISPEL[race]
    return types, via, racial
end

































local NO_BASELINE_DISPEL_CLASS = { HUNTER = true, WARLOCK = true, MAGE = true }

function DF:GetDispelTypesToExclude()




    if DF.IS_FOREVER then return nil end
    local _, class = UnitClass("player")
    local entries = DISPEL_SPELLS[class]
    if not entries then return nil end

    local types = DF:GetPlayerDispelCapability()
    if next(types) == nil then

        if not NO_BASELINE_DISPEL_CLASS[class] then return nil end


        local probeRan, idResolves = false, false
        for _, e in ipairs(entries) do
            if PlayerKnowsSpell(e.id, e.talent, e.pet) == false then probeRan = true end
            if C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(e.id) then idResolves = true end
        end
        if not (probeRan and idResolves) then return nil end


    end




    local covered = {}
    for _, e in ipairs(entries) do
        for t in pairs(e.types) do covered[t] = true end
    end

    local exclude
    for t in pairs(covered) do
        if not types[t] then
            exclude = exclude or {}
            exclude[t] = true
        end
    end
    return exclude
end












function DF:DebugDispelCapability()
    local _, class = UnitClass("player")
    local _, race = UnitRace("player")
    local o = DF:Out("Dispel Capability", (class or "?") .. " / " .. (race or "?"))

    local entries = DISPEL_SPELLS[class]
    o:Section("Spells probed")
    if not entries then
        o:Line("No dispel spells are curated for this class — it is treated as dispelling "
            .. "nothing. If that is wrong, the class is missing from DISPEL_SPELLS.", "WARN")
    else
        for _, e in ipairs(entries) do
            local known = PlayerKnowsSpell(e.id, e.talent, e.pet)
            local list = {}
            for t in pairs(e.types) do list[#list + 1] = t end
            table.sort(list)
            local name = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(e.id)
            o:Line(string.format("%-7d %-24s %-8s %-22s%s%s",
                e.id, tostring(name or "(name unavailable)"),
                known == true and "known" or (known == false and "unknown" or "?"),
                table.concat(list, "/"),
                e.talent and " [talent]" or "",
                e.pet and " [pet]" or ""),
                known == true and "GOOD" or nil)
        end
    end

    local types, via, racial = DF:GetPlayerDispelCapability()
    o:Section("Conclusion — what DF thinks you can cleanse")
    local any = false
    for _, t in ipairs({ "Magic", "Curse", "Disease", "Poison", "Bleed" }) do
        local from = via[t]
        local racialFrom = racial and racial[t]
        if types[t] or racialFrom then
            any = true
            o:Line(string.format("%-8s yes   %s", t,
                from and ("via spell " .. from) or (racialFrom and ("via the " .. tostring(race)
                    .. " racial — SELF ONLY") or "")), "GOOD")
        else
            o:Line(string.format("%-8s no", t))
        end
    end
    if not any then
        o:Line("Nothing — 'Only Dispellable by You' should show an empty overlay.", "WARN")
    end





    o:Section("Effect on 'Only Dispellable by You'")
    local exclude = DF.GetDispelTypesToExclude and DF:GetDispelTypesToExclude()
    if not exclude then
        o:Line("Nothing subtracted — the engine's answer stands unchanged.")
        o:Line("Either this class is not in the table, nothing it can cleanse in principle "
            .. "is missing, or no spell probed known at all — that last one leaves the "
            .. "engine alone on purpose.", "NEUTRAL")
    else
        local list = {}
        for t in pairs(exclude) do list[#list + 1] = t end
        table.sort(list)
        o:Line("Subtracting: " .. table.concat(list, ", "), "GOOD")
        o:Line("These are types this class CAN cleanse in principle, that you cannot right "
            .. "now. If any of them is wrong, a dispel you have is being hidden — that is "
            .. "the one failure worth reporting immediately.", "WARN")
    end

    o:Section("Cross-check")
    o:Line("Compare the yes/no column against the character in front of you. A row that "
        .. "disagrees means that entry's spell ID or its talent gating is wrong, not that "
        .. "the feature is broken.", "NEUTRAL")
    o:Line("⚠ The check that matters is the NAME column: if a row resolves to a spell that "
        .. "is not the one the comment claims, that ID is wrong and its types are being "
        .. "attributed to the wrong ability.", "NEUTRAL")
end

local ENGINE_GAP_POISON = { Poison = true }








local ENGINE_GAP_BLEED  = { Bleed = true }
local ENGINE_GAP_BOTH   = { Poison = true, Bleed = true }
local POISON_CLEANSING_TOTEM = 383013
local warnedNoSpellProbe = false
local function KnowsPoisonCleansingTotem()
    local sb = C_SpellBook
    local bank = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player
    if sb and bank then












        if sb.IsSpellKnown then
            return sb.IsSpellKnown(POISON_CLEANSING_TOTEM, bank) and true or false
        end




        if sb.IsSpellInSpellBook then
            return sb.IsSpellInSpellBook(POISON_CLEANSING_TOTEM, bank, true) and true or false
        end
    end

    if IsPlayerSpell then
        return IsPlayerSpell(POISON_CLEANSING_TOTEM) and true or false
    end
    if not warnedNoSpellProbe then
        warnedNoSpellProbe = true
        if DF.DebugError then
            if DF:DebugActive("DISPEL") then
                DF:DebugError("DISPEL", "no spellbook API available - cannot test for "
                    .. "Poison Cleansing Totem; the Shaman dispel-flag repair is inactive")
            end
        end
    end
    return nil
end





function DF:GetEngineDispelFlagGaps(selfOnly)
    local _, class = UnitClass("player")



    local poison = class == "SHAMAN" and KnowsPoisonCleansingTotem() == true
    local bleed = false
    if selfOnly then
        local _, race = UnitRace("player")
        bleed = race == "Dwarf"
    end
    if poison and bleed then return ENGINE_GAP_BOTH end
    if poison then return ENGINE_GAP_POISON end
    if bleed then return ENGINE_GAP_BLEED end
    return nil
end








function DF:MigrateRaidDebuffRow(t, sel)
    local showRaid, hideRaid = sel and "raid" or "debuffFilterRaid", sel and "hideRaid" or "debuffHideRaid"
    local showDisp, hideDisp = sel and "dispellable" or "debuffFilterDispellable", sel and "hideDispellable" or "debuffHideDispellable"
    local modeKey = sel and "dispellableMode" or "directDebuffDispellableMode"
    local cleared = false
    if sel then cleared = nil end
    local showR, hideR = t[showRaid] == true, t[hideRaid] == true
    if not (showR or hideR) then return end


    if not t[showDisp] and not t[hideDisp] then
        if hideR then t[hideDisp] = true else t[showDisp] = true end
        t[modeKey] = "PLAYER"
    end
    if showR then t[showRaid] = cleared end
    if hideR then t[hideRaid] = cleared end
end






local RAID_ROW_KEYS = {
    "debuffFilterRaid", "debuffHideRaid", "debuffFilterDispellable",
    "debuffHideDispellable", "directDebuffDispellableMode",
}
function DF:MigrateRaidDebuffOverrides(baseDb, autoDb)
    if type(baseDb) ~= "table" or type(autoDb) ~= "table" then return end
    local function snapshot(ov)
        local s = {}
        for _, k in ipairs(RAID_ROW_KEYS) do
            local v = baseDb[k]
            if ov and ov[k] ~= nil then v = ov[k] end
            s[k] = v
        end
        return s
    end
    local baseAfter = snapshot(nil)
    DF:MigrateRaidDebuffRow(baseAfter)
    local function migrateLayout(layout)
        local ov = layout and layout.overrides
        if type(ov) ~= "table" then return end
        if ov.debuffFilterRaid == nil and ov.debuffHideRaid == nil
            and baseDb.debuffFilterRaid ~= true and baseDb.debuffHideRaid ~= true then
            return
        end
        local eff = snapshot(ov)
        DF:MigrateRaidDebuffRow(eff)
        for _, k in ipairs(RAID_ROW_KEYS) do
            if eff[k] ~= baseAfter[k] or ov[k] ~= nil then ov[k] = eff[k] end
        end

        ov.debuffFilterRaid, ov.debuffHideRaid = nil, nil
    end
    for _, ctKey in ipairs({ "instanced", "openWorld" }) do
        local ct = autoDb[ctKey]
        if type(ct) == "table" and type(ct.profiles) == "table" then
            for _, layout in pairs(ct.profiles) do migrateLayout(layout) end
        end
    end
    if type(autoDb.mythic) == "table" then migrateLayout(autoDb.mythic.profile) end
end





local racialDispelRace
function DF:IsRacialDispelSelf(unit)
    if racialDispelRace == nil then
        local _, race = UnitRace("player")
        if race == nil then return false end
        racialDispelRace = race == "Dwarf"
    end
    return racialDispelRace and unit ~= nil and DF.UnitIsUnit(unit, "player") and true or false
end






















do
    local _, playerClass = UnitClass("player")
    if DISPEL_SPELLS[playerClass] then







        local function exclusionSig()
            local ex = DF.GetDispelTypesToExclude and DF:GetDispelTypesToExclude()
            if not ex then return "-" end
            local list = {}
            for t in pairs(ex) do list[#list + 1] = t end
            table.sort(list)
            return table.concat(list, ",")
        end




        local lastKnown = exclusionSig()
        local capWatcher = CreateFrame("Frame")
        capWatcher:RegisterEvent("TRAIT_CONFIG_UPDATED")
        capWatcher:RegisterEvent("SPELLS_CHANGED")



        capWatcher:RegisterUnitEvent("UNIT_PET", "player")
        capWatcher:SetScript("OnEvent", function()
            local now = exclusionSig()
            if now == lastKnown then return end
            local before = lastKnown
            lastKnown = now
            if DF:DebugActive("DISPEL") then
                DF:Debug("DISPEL", "dispel exclusion changed: [%s] -> [%s] (re-planning)",
                    tostring(before), now)
            end
            if DF.InvalidateAuraLayout then DF:InvalidateAuraLayout() end
        end)
    end
end






































local PERMANENT_DEBUFF_CAP = 2147483647




local function DebuffMaxDuration(db)
    if not db.debuffMaxDurationEnabled then return nil end
    if db.debuffMaxDurationUnit == "SECONDS" then
        local sec = tonumber(db.debuffMaxDurationSeconds) or 0
        return sec > 0 and sec or nil
    end
    local min = tonumber(db.debuffMaxDurationMinutes) or 0
    return min > 0 and min * 60 or nil
end

local function filterHasToken(filter, token)
    for own in filter:gmatch("[^|]+") do
        if own == token then return true end
    end
    return false
end




local EXTRA_TOKEN_CATEGORIES = {
    { flag = "Important",        claim = "important",        token = "Important",             key = "important" },
    { flag = "RaidInCombat",     claim = "raidInCombat",     token = "RaidInCombat",          key = "raidcombat" },



    { flag = "Mine",             claim = "mine",             token = "Player",                key = "mine" },
}

local DISPEL_TYPE_CATEGORIES = {
    { flag = "Magic",   claim = "magic",   type = "Magic" },
    { flag = "Curse",   claim = "curse",   type = "Curse" },
    { flag = "Poison",  claim = "poison",  type = "Poison" },
    { flag = "Disease", claim = "disease", type = "Disease" },
    { flag = "Bleed",   claim = "bleed",   type = "Bleed" },
}







local function DebuffHideSpec(db, uncleansable, gap)
    local cf, tokens = {}, {}




    local byMeBand
    local function addToken(t)
        if t and not filterHasToken(table.concat(tokens, "|"), t) then tokens[#tokens + 1] = t end
    end


    if db.debuffHideNonPlayer then cf.isFromPlayerOrPlayerPet = true end
    if db.debuffHidePlayer then cf.isFromPlayerOrPlayerPet = false end
    local nothing = (db.debuffHideNonPlayer and db.debuffHidePlayer) and true or false
    if db.debuffHideBoss then cf.isBossAura = false end
    if db.debuffHideRole then cf.isRoleAura = false end
    if db.debuffHidePriority then cf.isPriorityAura = false end
    if db.debuffHideCrowdControl then addToken(AuraFilters.CrowdControl) end

    local mode = db.directDebuffDispellableMode
    local hideAll = db.debuffHideDispellable and (mode == "ALL" or mode == "ANY")
    if hideAll then
        if AuraFilters.Dispellable then
            addToken(AuraFilters.Dispellable)
        else
            cf.excludeDispelTypes = DISPEL_TYPES
        end
    end
    if db.debuffHideRaid or (db.debuffHideDispellable and not hideAll) then
        addToken(AuraFilters.Raid or "RAID")
        if uncleansable and next(uncleansable) then byMeBand = uncleansable end


        if gap then
            local ex = {}
            for k in pairs(cf.excludeDispelTypes or {}) do ex[k] = true end
            for k in pairs(gap) do ex[k] = true end
            cf.excludeDispelTypes = ex
        end
    end
    for _, c in ipairs(EXTRA_TOKEN_CATEGORIES) do
        if db["debuffHide" .. c.flag] then addToken(AuraFilters[c.token]) end
    end
    local types
    for _, c in ipairs(DISPEL_TYPE_CATEGORIES) do
        if db["debuffHide" .. c.flag] then
            types = types or {}
            types[c.type] = true
        end
    end
    if types then
        local ex = {}
        for k in pairs(cf.excludeDispelTypes or {}) do ex[k] = true end
        for k in pairs(types) do ex[k] = true end
        cf.excludeDispelTypes = ex
    end
    if next(cf) == nil and #tokens == 0 and not nothing then return nil end
    return { cf = cf, tokens = tokens, nothing = nothing, byMeBand = byMeBand }
end







local function applyDebuffHides(list, hide)
    if not hide then return list end
    if hide.nothing then return {} end
    local exTypes = hide.cf.excludeDispelTypes
    local out = {}
    for _, rec in ipairs(list) do
        local keep = true
        local narrowTo
        for _, tok in ipairs(hide.tokens) do
            if filterHasToken(rec.filter, tok) then
                if tok == "RAID" and hide.byMeBand then
                    narrowTo = hide.byMeBand
                else
                    keep = false; break
                end
            end
        end
        local cf = rec.candidateFilters
        if keep and narrowTo then
            local inc = {}
            for t in pairs(narrowTo) do
                local okInc = not (cf and cf.includeDispelTypes) or cf.includeDispelTypes[t]
                local okEx = not (cf and cf.excludeDispelTypes and cf.excludeDispelTypes[t])
                if okInc and okEx then inc[t] = true end
            end
            if next(inc) == nil then
                keep = false
            else
                local ncf = {}
                for k, v in pairs(cf or {}) do
                    if k ~= "includeDispelTypes" and k ~= "excludeDispelTypes" then ncf[k] = v end
                end
                ncf.includeDispelTypes = inc
                cf = ncf
                rec.candidateFilters = ncf
            end
        end
        if keep and cf then
            for k, v in pairs(hide.cf) do
                if k ~= "excludeDispelTypes" and cf[k] ~= nil and cf[k] ~= v then keep = false; break end
            end
        end
        local newInc, newEx
        if keep and exTypes then
            if cf and cf.includeDispelTypes then
                newInc = {}
                for t in pairs(cf.includeDispelTypes) do
                    if not exTypes[t] then newInc[t] = true end
                end
                if next(newInc) == nil then keep = false end
            else
                newEx = {}
                for t in pairs(cf and cf.excludeDispelTypes or {}) do newEx[t] = true end
                for t in pairs(exTypes) do newEx[t] = true end
            end
        end
        if keep then
            for _, tok in ipairs(hide.tokens) do
                if not (narrowTo and tok == "RAID") and not filterHasToken(rec.filter, "!" .. tok) then
                    rec.filter = rec.filter .. "|!" .. tok
                end
            end
            if next(hide.cf) then
                cf = cf or {}
                for k, v in pairs(hide.cf) do
                    if k ~= "excludeDispelTypes" then cf[k] = v end
                end
                if newInc then cf.includeDispelTypes = newInc end
                if newEx then cf.excludeDispelTypes = newEx end
                rec.candidateFilters = cf
            end
            out[#out + 1] = rec
        end
    end
    return out
end









local function addUncleansableTwins(list, uncleansable)
    if not uncleansable or next(uncleansable) == nil then return list end
    local out = {}
    for _, rec in ipairs(list) do
        out[#out + 1] = rec
        if filterHasToken(rec.filter, "!RAID") and not filterHasToken(rec.filter, "RAID") then
            local cf = rec.candidateFilters
            local inc = {}
            for t in pairs(uncleansable) do
                local okInc = not (cf and cf.includeDispelTypes) or cf.includeDispelTypes[t]
                local okEx = not (cf and cf.excludeDispelTypes and cf.excludeDispelTypes[t])
                if okInc and okEx then inc[t] = true end
            end
            if next(inc) then
                local twinCF = {}
                for k, v in pairs(cf or {}) do
                    if k ~= "includeDispelTypes" and k ~= "excludeDispelTypes" then twinCF[k] = v end
                end
                twinCF.includeDispelTypes = inc

                local parts = {}
                for own in rec.filter:gmatch("[^|]+") do
                    parts[#parts + 1] = (own == "!RAID") and "RAID" or own
                end
                out[#out + 1] = { filter = table.concat(parts, "|"), key = rec.key .. "+u",
                                  candidateFilters = twinCF, style = rec.style }
            end
        end
    end
    return out
end




local function DebuffExtraClaimSpec(claimed)
    if not claimed then return nil end
    local tokens, types = {}, nil
    for _, c in ipairs(EXTRA_TOKEN_CATEGORIES) do
        local t = claimed[c.claim] and AuraFilters[c.token]
        if t then tokens[#tokens + 1] = t end
    end
    for _, c in ipairs(DISPEL_TYPE_CATEGORIES) do
        if claimed[c.claim] then
            types = types or {}
            types[c.type] = true
        end
    end
    if #tokens == 0 and not types then return nil end
    return { tokens = tokens, cf = { excludeDispelTypes = types }, nothing = false }
end








local function BuildMatchAllDebuffRecords(db, claimed, hide, uncleansable, cantCleanseAll, engineGap)
    local tokens, cf, any, possible = { "HARMFUL" }, {}, false, true
    local function tok(t)
        if t and not filterHasToken(table.concat(tokens, "|"), t) then tokens[#tokens + 1] = t end
    end
    local function flag(k, v)
        if cf[k] ~= nil and cf[k] ~= v then possible = false end
        cf[k] = v
    end
    if db.debuffFilterBoss then any = true; flag("isBossAura", true) end
    if db.debuffFilterRole then any = true; flag("isRoleAura", true) end
    if db.debuffFilterPriority then any = true; flag("isPriorityAura", true) end
    if db.debuffFilterCrowdControl then any = true; tok(AuraFilters.CrowdControl) end
    for _, c in ipairs(EXTRA_TOKEN_CATEGORIES) do
        if db["debuffFilter" .. c.flag] then any = true; tok(AuraFilters[c.token]) end
    end
    if db.debuffFilterMine then flag("isFromPlayerOrPlayerPet", true) end
    if db.debuffFilterNonPlayer then any = true; flag("isFromPlayerOrPlayerPet", false) end
    if db.debuffFilterPlayer then any = true; flag("isFromPlayerOrPlayerPet", true) end
    local showTypes
    for _, c in ipairs(DISPEL_TYPE_CATEGORIES) do
        if db["debuffFilter" .. c.flag] then
            any = true
            showTypes = showTypes or {}
            showTypes[c.type] = true
        end
    end
    if showTypes then cf.includeDispelTypes = showTypes end

    local variants = { {} }

    if db.debuffFilterDispellable or db.debuffFilterRaid then
        any = true
        local mode = db.directDebuffDispellableMode
        if not db.debuffFilterRaid and (mode == "ALL" or mode == "ANY") then
            if AuraFilters.Dispellable then
                variants = { { tok = AuraFilters.Dispellable } }
            else
                variants = { { include = DISPEL_TYPES } }
            end
        else
            variants = { { tok = AuraFilters.Raid or "RAID", exclude = cantCleanseAll } }
            if engineGap then variants[2] = { tok = "!" .. (AuraFilters.Raid or "RAID"), include = engineGap } end
        end
    end
    if not any then return nil end
    if not possible then return {} end

    local maxDur = DebuffMaxDuration(db)
    local important = db.debuffFilterBoss or db.debuffFilterRole or db.debuffFilterPriority
    if maxDur and not (important and db.debuffMaxDurationKeepImportant) then cf.maxDuration = maxDur end
    if db.debuffHidePermanent and not maxDur then cf.maxDuration = PERMANENT_DEBUFF_CAP end

    local base = table.concat(tokens, "|")
    local list = {}
    for i, v in ipairs(variants) do
        local f = base
        local ok = true
        if v.tok then
            local neg = v.tok:sub(1, 1) == "!"
            if neg and filterHasToken(base, v.tok:sub(2)) then ok = false
            elseif not filterHasToken(base, v.tok) then f = f .. "|" .. v.tok end
        end
        local rcf = {}
        for k, val in pairs(cf) do rcf[k] = val end
        if ok and v.include then
            local inc = {}
            for t in pairs(v.include) do
                if not rcf.includeDispelTypes or rcf.includeDispelTypes[t] then inc[t] = true end
            end
            rcf.includeDispelTypes = inc
        end
        if ok and v.exclude then
            if rcf.includeDispelTypes then
                local inc = {}
                for t in pairs(rcf.includeDispelTypes) do
                    if not v.exclude[t] then inc[t] = true end
                end
                rcf.includeDispelTypes = inc
            else
                rcf.excludeDispelTypes = v.exclude
            end
        end
        if rcf.includeDispelTypes and next(rcf.includeDispelTypes) == nil then ok = false end
        if ok then
            list[#list + 1] = { filter = f, key = "matchall" .. i, candidateFilters = next(rcf) and rcf or nil }
        end
    end

    if claimed then
        local claimHide = DebuffHideSpec({
            debuffHideBoss = claimed.boss, debuffHideRole = claimed.role, debuffHidePriority = claimed.priority,
            debuffHideCrowdControl = claimed.crowdControl,
            debuffHideDispellable = claimed.dispellable,
            directDebuffDispellableMode = claimed.dispellableAll and "ALL" or "PLAYER",
            debuffHideImportant = claimed.important, debuffHideRaidInCombat = claimed.raidInCombat,
            debuffHideMagic = claimed.magic, debuffHideCurse = claimed.curse, debuffHidePoison = claimed.poison,
            debuffHideDisease = claimed.disease, debuffHideBleed = claimed.bleed,
        }, cantCleanseAll, engineGap)
        list = applyDebuffHides(list, claimHide)
    end
    return addUncleansableTwins(applyDebuffHides(list, hide), uncleansable)
end



local function BuildDirectDebuffFilters(db, claimed, selfOnly)




    if db.debuffDeduplicateDesigner == false then claimed = nil end






    if claimed and claimed.raid then
        local c = {}
        for k, v in pairs(claimed) do c[k] = v end
        c.raid = nil
        c.dispellable = true
        claimed = c
    end
    local cantCleanseAll = DF.GetDispelTypesToExclude and DF:GetDispelTypesToExclude() or nil
    local engineGap = DF.GetEngineDispelFlagGaps and DF:GetEngineDispelFlagGaps(selfOnly) or nil
    local hide = DebuffHideSpec(db, cantCleanseAll, engineGap)


    local hidePermanent = (db.debuffHidePermanent and not DebuffMaxDuration(db)) and true or false
    local extraClaims = DebuffExtraClaimSpec(claimed)


    local hideAllDispel = db.debuffHideDispellable
        and (db.directDebuffDispellableMode == "ALL" or db.directDebuffDispellableMode == "ANY")
    local uncleansable = not hideAllDispel and cantCleanseAll or nil




    if db.debuffFilterRaid and not db.debuffMatchAll then
        db = setmetatable({
            debuffFilterRaid = false,
            debuffFilterDispellable = true,
            directDebuffDispellableMode = db.debuffFilterDispellable and db.directDebuffDispellableMode or "PLAYER",
        }, { __index = db })
    end
    if db.debuffMatchAll and not db.directDebuffShowAll then
        return BuildMatchAllDebuffRecords(db, claimed, hide, uncleansable, cantCleanseAll, engineGap)
    end













    local importantStyle
    if db.debuffImportantHighlight then
        local sc = tonumber(db.debuffImportantScale) or 1
        importantStyle = {
            scale = (sc > 0) and sc or 1,
            badge = db.debuffImportantBadge ~= false and {
                size = tonumber(db.debuffImportantBadgeSize) or 12,
                point = db.debuffImportantBadgePoint or "TOPRIGHT",
                offsetX = tonumber(db.debuffImportantBadgeX) or 0,
                offsetY = tonumber(db.debuffImportantBadgeY) or 0,
                color = db.debuffImportantBadgeColor,
                markColor = db.debuffImportantMarkColor,
            } or nil,
        }
    end



    local anyShown = db.debuffFilterBoss or db.debuffFilterRole or db.debuffFilterPriority
        or db.debuffFilterCrowdControl or db.debuffFilterRaid or db.debuffFilterDispellable
        or db.debuffFilterNonPlayer or db.debuffFilterPlayer
    for _, c in ipairs(EXTRA_TOKEN_CATEGORIES) do anyShown = anyShown or db["debuffFilter" .. c.flag] end
    for _, c in ipairs(DISPEL_TYPE_CATEGORIES) do anyShown = anyShown or db["debuffFilter" .. c.flag] end







    local coversAll = db.debuffFilterNonPlayer and db.debuffFilterPlayer
        and not (DebuffMaxDuration(db) and db.debuffMaxDurationKeepImportant
            and (db.debuffFilterBoss or db.debuffFilterRole or db.debuffFilterPriority))
    if db.directDebuffShowAll or coversAll or (not anyShown and not db.debuffEmptyShowsNothing) then





        local allMaxDur = DebuffMaxDuration(db) or (hidePermanent and PERMANENT_DEBUFF_CAP) or nil











        local cf, filterStr = nil, "HARMFUL"
        if claimed then
            local function need() cf = cf or {}; return cf end
            if claimed.boss and claimed.role then need().isBossOrRoleAura = false
            elseif claimed.boss then need().isBossAura = false
            elseif claimed.role then need().isRoleAura = false end
            if claimed.priority then need().isPriorityAura = false end
            if claimed.crowdControl and AuraFilters.CrowdControl then
                filterStr = filterStr .. "|!" .. AuraFilters.CrowdControl
            end
            if claimed.dispellable then









                local claimTok = claimed.dispellableAll and AuraFilters.Dispellable
                    or (AuraFilters.Raid or "RAID")
                if claimTok then
                    filterStr = filterStr .. "|!" .. claimTok
                else
                    need().excludeDispelTypes = DISPEL_TYPES
                end


                local gap = not claimed.dispellableAll and engineGap
                if gap then
                    local ex = {}
                    for t in pairs(need().excludeDispelTypes or {}) do ex[t] = true end
                    for t in pairs(gap) do ex[t] = true end
                    need().excludeDispelTypes = ex
                end
            end
        end
        if allMaxDur then cf = cf or {}; cf.maxDuration = allMaxDur end

















        if importantStyle then
            local function withCf(extra)
                local t = {}
                if cf then for k, v in pairs(cf) do t[k] = v end end
                for k, v in pairs(extra) do t[k] = v end
                return t
            end
            local out = {}



            if not (claimed and claimed.boss and claimed.role) then
                out[#out + 1] = { filter = filterStr, key = "allboss", style = importantStyle,
                                  candidateFilters = withCf({ isBossOrRoleAura = true }) }
            end
            if not (claimed and claimed.priority) then
                out[#out + 1] = { filter = filterStr, key = "allprio", style = importantStyle,
                                  candidateFilters = withCf({ isBossOrRoleAura = false, isPriorityAura = true }) }
            end
            out[#out + 1] = { filter = filterStr, key = "all",
                              candidateFilters = withCf({ isBossOrRoleAura = false, isPriorityAura = false }) }
            return addUncleansableTwins(applyDebuffHides(applyDebuffHides(out, extraClaims), hide), uncleansable)
        end



        if cf or filterStr ~= "HARMFUL" or hide or extraClaims or db.debuffEmptyShowsNothing then
            return addUncleansableTwins(applyDebuffHides(applyDebuffHides(
                { { filter = filterStr, key = "all", candidateFilters = cf } }, extraClaims), hide), uncleansable)
        end
        return nil
    end
    local dispelOn = db.debuffFilterDispellable
    local dispelMode = db.directDebuffDispellableMode



















    local dispelTypeToken = dispelOn and (dispelMode == "ALL" or dispelMode == "ANY") and AuraFilters.Dispellable or nil
    local playerMode = dispelOn and dispelMode ~= "ALL" and dispelMode ~= "ANY"






    local dispelGap = dispelOn and playerMode and engineGap or nil

    local ccToken = db.debuffFilterCrowdControl and AuraFilters.CrowdControl or nil







    local dispelToken = AuraFilters.Raid or "RAID"
    local maxDur = DebuffMaxDuration(db)
    local keepImportant = db.debuffMaxDurationKeepImportant








    local function neg(excludeDispel, excludeCC)
        local s = ""
        if excludeDispel then
            if playerMode then
                s = s .. "|!" .. dispelToken
            elseif dispelTypeToken then s = s .. "|!" .. dispelTypeToken end
        end
        if excludeCC and ccToken then s = s .. "|!" .. ccToken end
        return s
    end



    local function cfFor(important, extra)
        local cf = extra or {}


        if dispelOn and not playerMode and not dispelTypeToken then cf.excludeDispelTypes = DISPEL_TYPES end
        if maxDur and not (important and keepImportant) then cf.maxDuration = maxDur end

        if hidePermanent and not cf.maxDuration then cf.maxDuration = PERMANENT_DEBUFF_CAP end
        if next(cf) == nil then return nil end
        return cf
    end























    local claimNegStr, claimNegCF
    if claimed then
        local s = ""
        local function needCF() claimNegCF = claimNegCF or {}; return claimNegCF end
        if claimed.dispellable then



            local t = claimed.dispellableAll and AuraFilters.Dispellable or dispelToken
            if t then s = s .. "|!" .. t end
        end
        if claimed.crowdControl and AuraFilters.CrowdControl then
            s = s .. "|!" .. AuraFilters.CrowdControl
        end




        if claimed.boss and claimed.role then needCF().isBossOrRoleAura = false
        elseif claimed.boss then needCF().isBossAura = false
        elseif claimed.role then needCF().isRoleAura = false end
        if claimed.priority then needCF().isPriorityAura = false end
        if s ~= "" then claimNegStr = s end
    end

    local function filterHasComponent(filter, component)
        for own in filter:gmatch("[^|]+") do
            if own == component then return true end
        end
        return false
    end










    local claimGap = claimed and claimed.dispellable and not claimed.dispellableAll
        and engineGap or nil
    local function applyClaimSubtraction(rec)
        if claimGap then
            local cf = rec.candidateFilters or {}
            rec.candidateFilters = cf
            if cf.includeDispelTypes then
                local inc = {}
                for t in pairs(cf.includeDispelTypes) do
                    if not claimGap[t] then inc[t] = true end
                end
                if next(inc) == nil then rec.dead = true end
                cf.includeDispelTypes = inc
            else
                local ex = {}
                for t in pairs(cf.excludeDispelTypes or {}) do ex[t] = true end
                for t in pairs(claimGap) do ex[t] = true end
                cf.excludeDispelTypes = ex
            end
        end
        if claimNegStr then
            local add = ""
            for component in claimNegStr:gmatch("[^|]+") do




                if not filterHasComponent(rec.filter, component:sub(2))
                    and not filterHasComponent(rec.filter, component) then
                    add = add .. "|" .. component
                end
            end
            if add ~= "" then rec.filter = rec.filter .. add end
        end
        if claimNegCF then
            local cf = rec.candidateFilters
            if not cf then cf = {}; rec.candidateFilters = cf end

            for k, v in pairs(claimNegCF) do
                if cf[k] == nil then cf[k] = v end
            end
        end
    end




    local filters = {}
    local boss, role = db.debuffFilterBoss, db.debuffFilterRole


    local effBoss = boss and not (claimed and claimed.boss)
    local effRole = role and not (claimed and claimed.role)












    local importantFlag
    local priorityDeclared = false
    if effBoss or effRole then
        importantFlag = (effBoss and effRole) and "isBossOrRoleAura" or (effBoss and "isBossAura" or "isRoleAura")
        filters[#filters + 1] = { filter = "HARMFUL", key = "bossrole",
                                  candidateFilters = cfFor(true, { [importantFlag] = true }),
                                  style = importantStyle }
    end
    if db.debuffFilterPriority and not (claimed and claimed.priority) then
        priorityDeclared = true
        local extra = { isPriorityAura = true }


        if importantFlag then extra[importantFlag] = false end
        filters[#filters + 1] = { filter = "HARMFUL", key = "priority",
                                  candidateFilters = cfFor(true, extra),
                                  style = importantStyle }
    end


    local function notImportant(extra)
        extra = extra or {}
        if importantFlag then extra[importantFlag] = false end
        if priorityDeclared then extra.isPriorityAura = false end
        return extra
    end
    if ccToken and not (claimed and claimed.crowdControl) then
        filters[#filters + 1] = { filter = "HARMFUL|" .. ccToken .. neg(true, false),
                                  key = "cc", candidateFilters = cfFor(false, notImportant()) }
    end


















    local dispelClaimed = claimed and claimed.dispellable
    local dispelCovered = dispelClaimed and (playerMode or claimed.dispellableAll)
    if dispelOn and not dispelCovered then
        if playerMode then











            local dispelCF = notImportant()
            local cantCleanse = DF.GetDispelTypesToExclude and DF:GetDispelTypesToExclude()
            if cantCleanse then dispelCF.excludeDispelTypes = cantCleanse end
            filters[#filters + 1] = { filter = "HARMFUL|" .. dispelToken,
                                      key = "dispel", candidateFilters = cfFor(false, dispelCF) }








            if dispelGap then
                filters[#filters + 1] = { filter = "HARMFUL|!" .. dispelToken .. neg(false, true),
                                          key = "dispelgap",
                                          candidateFilters = cfFor(false, notImportant({ includeDispelTypes = dispelGap })) }
            end
        elseif dispelTypeToken then
            filters[#filters + 1] = { filter = "HARMFUL|" .. dispelTypeToken,
                                      key = "dispel", candidateFilters = cfFor(false, notImportant()) }
        else







            local cf = notImportant({ includeDispelTypes = DISPEL_TYPES })
            cf.maxDuration = maxDur or (hidePermanent and PERMANENT_DEBUFF_CAP) or nil
            filters[#filters + 1] = { filter = "HARMFUL", key = "dispel", candidateFilters = cf }
        end
    end

























    if db.debuffFilterNonPlayer then
        local npCf = notImportant({ isFromPlayerOrPlayerPet = false })



        if dispelGap then npCf.excludeDispelTypes = dispelGap end
        filters[#filters + 1] = { filter = "HARMFUL" .. neg(true, true), key = "nonplayer",
                                  candidateFilters = cfFor(false, npCf) }
    end






    local laterNeg = ""
    local function laterCF(extra)
        extra = notImportant(extra)
        if db.debuffFilterNonPlayer then extra.isFromPlayerOrPlayerPet = true end
        if dispelGap then extra.excludeDispelTypes = dispelGap end
        return extra
    end
    for _, c in ipairs(EXTRA_TOKEN_CATEGORIES) do
        local tok = db["debuffFilter" .. c.flag] and AuraFilters[c.token]
        if tok then
            if not (claimed and claimed[c.claim]) then
                filters[#filters + 1] = { filter = "HARMFUL|" .. tok .. neg(true, true) .. laterNeg,
                                          key = c.key, candidateFilters = cfFor(false, laterCF()) }
            end
            laterNeg = laterNeg .. "|!" .. tok
        end
    end
    local showTypes
    for _, c in ipairs(DISPEL_TYPE_CATEGORIES) do
        if db["debuffFilter" .. c.flag] and not (claimed and claimed[c.claim]) then
            showTypes = showTypes or {}
            showTypes[c.type] = true
        end
    end
    if showTypes then
        filters[#filters + 1] = { filter = "HARMFUL" .. neg(true, true) .. laterNeg, key = "types",
                                  candidateFilters = cfFor(false, laterCF({ includeDispelTypes = showTypes })) }
    end



    if db.debuffFilterPlayer then
        local cf = laterCF({ isFromPlayerOrPlayerPet = true })
        if showTypes then
            local ex = {}
            for t in pairs(cf.excludeDispelTypes or {}) do ex[t] = true end
            for t in pairs(showTypes) do ex[t] = true end
            cf.excludeDispelTypes = ex
        end
        filters[#filters + 1] = { filter = "HARMFUL" .. neg(true, true) .. laterNeg, key = "anyplayer",
                                  candidateFilters = cfFor(false, cf) }
    end






    if importantStyle then
        local unshownBR = (importantFlag == nil and "isBossOrRoleAura")
            or (importantFlag == "isBossAura" and "isRoleAura")
            or (importantFlag == "isRoleAura" and "isBossAura") or nil
        local unshownPrio = not priorityDeclared
        if unshownBR or unshownPrio then
            local lead, rest = {}, {}
            for _, rec in ipairs(filters) do
                if rec.key == "bossrole" or rec.key == "priority" then
                    lead[#lead + 1] = rec
                else
                    local function variant(extra, key, style)
                        local vcf = {}
                        for k, v in pairs(rec.candidateFilters or {}) do vcf[k] = v end
                        for k, v in pairs(extra) do
                            if vcf[k] ~= nil and vcf[k] ~= v then return nil end
                            vcf[k] = v
                        end
                        return { filter = rec.filter, key = key, candidateFilters = vcf, style = style }
                    end
                    local brOff = unshownBR and { [unshownBR] = false } or {}
                    local v1 = unshownBR and variant({ [unshownBR] = true }, rec.key .. "+hl", importantStyle)
                    if v1 then lead[#lead + 1] = v1 end
                    if unshownPrio then
                        local p = { isPriorityAura = true }
                        for k, v in pairs(brOff) do p[k] = v end
                        local v2 = variant(p, rec.key .. "+hp", importantStyle)
                        if v2 then lead[#lead + 1] = v2 end
                    end
                    local b = {}
                    for k, v in pairs(brOff) do b[k] = v end
                    if unshownPrio then b.isPriorityAura = false end
                    local v3 = variant(b, rec.key, rec.style)
                    if v3 then rest[#rest + 1] = v3 end
                end
            end
            filters = lead
            for i = 1, #rest do filters[#filters + 1] = rest[i] end
        end
    end





    if claimNegStr or claimNegCF or claimGap then
        local kept = {}
        for i = 1, #filters do
            applyClaimSubtraction(filters[i])
            if not filters[i].dead then kept[#kept + 1] = filters[i] end
        end
        filters = kept
    end

    local selected = boss or role or db.debuffFilterPriority or ccToken or dispelOn
        or db.debuffFilterNonPlayer
    for _, c in ipairs(EXTRA_TOKEN_CATEGORIES) do
        selected = selected or (db["debuffFilter" .. c.flag] and AuraFilters[c.token])
    end
    for _, c in ipairs(DISPEL_TYPE_CATEGORIES) do
        selected = selected or db["debuffFilter" .. c.flag]
    end
    selected = selected or db.debuffFilterPlayer
    if #filters > 0 then
        filters = applyDebuffHides(applyDebuffHides(filters, extraClaims), hide)
        filters = addUncleansableTwins(filters, uncleansable)

        return filters
    end


    if claimed and selected then return filters end

    if db.debuffEmptyShowsNothing then return nil end


    if hide or hidePermanent or maxDur then
        local capAll = maxDur or (hidePermanent and PERMANENT_DEBUFF_CAP) or nil
        return addUncleansableTwins(applyDebuffHides({ { filter = "HARMFUL", key = "all",
            candidateFilters = capAll and { maxDuration = capAll } or nil } }, hide), uncleansable)
    end
    return nil
end
















function DF:BuildDebuffFilterRecords(dbLike, claimed, selfOnly)
    return BuildDirectDebuffFilters(dbLike, claimed, selfOnly)
end





























local GROUP_COUNT_CLAIMS = { false, { dispellable = true } }
function DF:GetDebuffRowGroupCount(dbLike)
    if not dbLike then return 1 end
    local claimSets = GROUP_COUNT_CLAIMS
    if DF.GetClaimedDebuffCategories then
        local frame
        local function pick(f)
            if f and f.unit then frame = f return true end
        end

        local standaloneDB = false


        for f in pairs(DF.StandaloneFrames or {}) do
            if f.dfDB == dbLike then
                standaloneDB = true
                if f.unit and not f.dfPreview then frame = f break end
            end
        end
        if not standaloneDB then
            local isRaid = DF.GetRaidDB and dbLike == DF:GetRaidDB()
            local iterate = isRaid and DF.IterateRaidFrames or DF.IteratePartyFrames
            if iterate then iterate(DF, pick) end
        end
        if frame then
            local okC, claimed = pcall(DF.GetClaimedDebuffCategories, DF, frame, dbLike)
            if okC then claimSets = { claimed or false } end
        end
    end
    local most = 1
    for _, claimed in ipairs(claimSets) do
        for _, selfOnly in ipairs({ false, true }) do
            local ok, recs = pcall(BuildDirectDebuffFilters, dbLike, claimed or nil, selfOnly)
            if ok and type(recs) == "table" and #recs > most then most = #recs end
        end
    end
    return most
end




function BuildDirectDefensiveFilters()
    if cachedDefensiveFilters then return cachedDefensiveFilters end
    local filters = {}
    if AuraFilters.BigDefensive then filters[#filters + 1] = "HELPFUL|" .. AuraFilters.BigDefensive end
    if AuraFilters.ExternalDefensive then filters[#filters + 1] = "HELPFUL|" .. AuraFilters.ExternalDefensive end
    if #filters == 0 then return nil end
    cachedDefensiveFilters = filters
    return cachedDefensiveFilters
end



function DF:RebuildDirectFilterStrings()
    local partyDb = DF:GetDB("party")
    local raidDb = DF:GetDB("raid")
    if partyDb then
        cachedPartyBuffFilters = BuildDirectBuffFilters(partyDb)
    end
    if raidDb then
        cachedRaidBuffFilters = BuildDirectBuffFilters(raidDb)
    end

    cachedDefensiveFilters = nil

end












local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("GROUP_ROSTER_UPDATE")

eventFrame:SetScript("OnEvent", function(self, event, arg1)
    if event == "GROUP_ROSTER_UPDATE" then
        if DF.RosterDebugEvent then DF:RosterDebugEvent("Auras.lua(blizz):GROUP_ROSTER_UPDATE") end
    end
end)











function DF:UseFactoryForBuffs(frame, db)
    return DF.AuraContainer and DF.AuraContainer.IsSupported()
        and not DF:FrameInTestScope(frame, "any")
        and not DF:MemTestDisabled("enableAuras")
end




function DF:FactoryOwnsBuffRow(db)
    return (DF.AuraContainer and DF.AuraContainer.IsSupported()) or false
end






DF.ExpiryAlertGlyphs = {
    { key = "WARNING",      atlas = "services-icon-warning",      name = "Warning Sign" },
    { key = "PING_WARNING", atlas = "Ping_Marker_Icon_Warning",   name = "Warning Ping" },
    { key = "PING_ATTACK",  atlas = "Ping_Marker_Icon_Attack",    name = "Attack Ping" },
    { key = "RED_X",        atlas = "UI-LFG-DeclineMark",         name = "Red X" },
    { key = "EXCLAMATION",  atlas = "QuestNormal",                name = "Exclamation Mark" },
    { key = "CLOCK",        atlas = "auctionhouse-icon-clock",    name = "Clock" },
    { key = "STAR",         atlas = "auctionhouse-icon-favorite", name = "Star" },
}





local EXPIRE_BORDER_TEXSIZE = 64
local EXPIRE_BORDER_TEXTURES = {
    THIN   = "Interface\\AddOns\\DandersFrames\\Media\\DF_ExpireBorder_Thin",
    MEDIUM = "Interface\\AddOns\\DandersFrames\\Media\\DF_ExpireBorder",
    THICK  = "Interface\\AddOns\\DandersFrames\\Media\\DF_ExpireBorder_Thick",



    FILL   = "Interface\\AddOns\\DandersFrames\\Media\\DF_ExpireBorder_Fill",
}
local function borderTexture(thickness) return EXPIRE_BORDER_TEXTURES[thickness] or EXPIRE_BORDER_TEXTURES.MEDIUM end



function DF:GetExpiryAlertGlyph(key)
    local list = DF.ExpiryAlertGlyphs
    for i = 1, #list do
        if list[i].key == key then return list[i] end
    end
    return list[1]
end



function DF:GetExpiryAlertAtlas(key)
    return DF:GetExpiryAlertGlyph(key).atlas
end




function DF:GetExpiryAlertGlyphEscape(key, size)
    local gl = DF:GetExpiryAlertGlyph(key)
    local s = math.floor(tonumber(size) or 16)
    if s < 1 then s = 1 end
    return "|A:" .. tostring(gl.atlas) .. ":" .. s .. ":" .. s .. "|a"
end





local function SanitizeAlertText(text)
    if type(text) ~= "string" then return "" end
    return (text:gsub("%%", "%%%%"):gsub("[%z\1-\31\127]", ""))
end





function DF:GetExpiryAlertFmtKey(mode, threshold, text, glyphKey)
    if mode ~= "TEXT" and mode ~= "GLYPH" and mode ~= "BORDER" and mode ~= "TINT" then return "" end


    local tail = (mode == "GLYPH" and tostring(glyphKey or ""))
        or (mode == "TEXT" and tostring(text or "")) or ""
    return ":X" .. mode .. ":" .. tostring(tonumber(threshold) or 5) .. ":" .. tail
end





function DF:GetExpiryAlertPayload(mode, text, glyphKey, size)
    if mode == "GLYPH" then
        return DF:GetExpiryAlertGlyphEscape(glyphKey, tonumber(size) or 14)
    end
    local txt = SanitizeAlertText(text)
    if txt ~= "" and not txt:find("|c", 1, true) then txt = "|cffff0000" .. txt .. "|r" end
    return txt
end








local function colorToHex(c)
    local function b255(x) return math.max(0, math.min(255, math.floor((tonumber(x) or 1) * 255 + 0.5))) end
    return string.format("%02x%02x%02x", b255(c.r or c[1]), b255(c.g or c[2]), b255(c.b or c[3]))
end








local function borderEscapeHex(width, height, hex, texture)
    local ts = EXPIRE_BORDER_TEXSIZE
    local r = tonumber(hex:sub(1, 2), 16) or 255
    local g = tonumber(hex:sub(3, 4), 16) or 255
    local b = tonumber(hex:sub(5, 6), 16) or 255
    return "|T" .. texture .. ":" .. height .. ":" .. width .. ":0:0:" .. ts .. ":" .. ts
        .. ":0:" .. ts .. ":0:" .. ts .. ":" .. r .. ":" .. g .. ":" .. b .. "|t"
end










local DEFAULT_DURATION_BREAKPOINTS = {
    { threshold = 9, hex = "5fe05f" }, { threshold = 6, hex = "ffd23d" },
    { threshold = 3, hex = "ff9838" }, { threshold = 0, hex = "f75555" },
}

local DEFAULT_PERCENT_BREAKPOINTS = {
    { threshold = 75, hex = "5fe05f" }, { threshold = 50, hex = "ffd23d" },
    { threshold = 25, hex = "ff9838" }, { threshold = 0,  hex = "f75555" },
}












local COLOR_SCALES = {
    TEXT_SECONDS   = { key = "durationColorByTimeBreakpoints",            fallback = DEFAULT_DURATION_BREAKPOINTS },
    TEXT_PERCENT   = { key = "durationColorByPercentBreakpoints",         fallback = DEFAULT_PERCENT_BREAKPOINTS  },
}


function DF:GetDurationRampKey(unit)
    return (unit == "PERCENT") and "TEXT_PERCENT" or "TEXT_SECONDS"
end



function DF:GetDurationTextColorScale()
    local g = DF.GetGlobalDB and DF:GetGlobalDB()
    return (g and g.durationTextColorScale == "SECONDS") and "SECONDS" or "PERCENT"
end
function DF:IsDurationTextColorSmooth()
    local g = DF.GetGlobalDB and DF:GetGlobalDB()
    return not (g and g.durationTextColorSmooth == false)
end























local durationBreakpointsCache = {}
local function GetDurationColorBreakpoints(scale)
    local def = COLOR_SCALES[scale] or COLOR_SCALES.TEXT_SECONDS
    local cached = durationBreakpointsCache[def]
    if cached then return cached end
    local g = DF.GetGlobalDB and DF:GetGlobalDB()
    local raw = g and g[def.key]
    local out = {}
    if type(raw) == "table" then
        for _, bp in ipairs(raw) do
            local t = tonumber(bp and bp.threshold)
            if t and type(bp.color) == "table" then
                out[#out + 1] = { threshold = math.max(0, t), hex = colorToHex(bp.color), color = bp.color }
            end
        end
    end
    if #out == 0 then
        durationBreakpointsCache[def] = def.fallback
        return def.fallback
    end
    table.sort(out, function(a, b) return a.threshold > b.threshold end)
    if out[#out].threshold ~= 0 then out[#out + 1] = { threshold = 0, hex = out[#out].hex, color = out[#out].color } end
    durationBreakpointsCache[def] = out
    return out
end


local function colorHexAt(bps, t)
    for _, bp in ipairs(bps) do if t >= bp.threshold then return bp.hex end end
    return bps[#bps].hex
end


local function breakpointsSig(bps)
    local p = {}
    for _, bp in ipairs(bps) do p[#p + 1] = bp.threshold .. ":" .. bp.hex end
    return table.concat(p, ",")
end


















local PROMOTE_MIN  = 1 + 1.5 * SECONDS_PER_MIN
local PROMOTE_HOUR = 1 + 1.5 * SECONDS_PER_HOUR

local function BuildDurationFormatter(format, hideAboveT, colorByTime, alertMode, alertThreshold, alertText, alertAtlas, alertElem, alertElemSize, alertGlyphKey)
    format = format or "NUMBER"
    local alertT
    if alertMode == "TEXT" or alertMode == "GLYPH" then
        alertT = tonumber(alertThreshold) or 5
        if alertT < 1 then alertT = 1 end
    else
        alertMode = nil
    end
    if alertElem then
        if not alertT then return nil end
        if not (C_StringUtil and C_StringUtil.CreateNumericRuleFormatter and Enum and Enum.NumericRuleFormatRounding) then return nil end



        local payload = DF:GetExpiryAlertPayload(alertMode, alertText, alertGlyphKey, alertElemSize)
        local ok, f = pcall(function()
            local down = Enum.NumericRuleFormatRounding.Down
            local fmt = C_StringUtil.CreateNumericRuleFormatter()



            fmt:AddBreakpoint({ threshold = 0, step = 1, rounding = down, min = 1, format = payload })
            fmt:AddBreakpoint({ threshold = alertT, step = 1, rounding = down, format = "" })
            return fmt
        end)
        return ok and f or nil
    end














    if hideAboveT or colorByTime or alertT then
        if not (C_StringUtil and C_StringUtil.CreateNumericRuleFormatter and Enum and Enum.NumericRuleFormatRounding) then return nil end



        local secFmt = (format == "SHORT" and "%ds") or (format == "FULL" and "%d Seconds")
                        or (format == "TIMER" and "%d") or "%d"
        local minFmt = (format == "FULL") and "%d Minutes" or "%dm"
        local hrFmt  = (format == "FULL") and "%d Hours"   or "%dh"
        local bps = colorByTime and GetDurationColorBreakpoints() or nil



        local blankAt = hideAboveT
        if blankAt and alertT and alertT > blankAt then blankAt = alertT end
        local ok, f = pcall(function()
            local down = Enum.NumericRuleFormatRounding.Down



            local up   = Enum.NumericRuleFormatRounding.Up
            local fmt = C_StringUtil.CreateNumericRuleFormatter()




            local glyphPfx = (alertMode == "GLYPH") and (DF:GetExpiryAlertGlyphEscape(alertGlyphKey, 16) .. " ") or nil
            local cuts = {}
            local bands = {}









            local function add(threshold, fstr, hex, components)
                if colorByTime and hex then fstr = "|cff" .. hex .. fstr .. "|r" end
                if glyphPfx and threshold < alertT then fstr = glyphPfx .. fstr end
                cuts[threshold] = true
                bands[#bands + 1] = { threshold = threshold, step = 1,
                                      rounding = components and down or up,
                                      min = 1, format = fstr, components = components }
            end
            if alertMode == "TEXT" then



                local txt = SanitizeAlertText(alertText)
                if txt ~= "" and not txt:find("|c", 1, true) then txt = "|cffff0000" .. txt .. "|r" end
                cuts[0] = true
                bands[#bands + 1] = { threshold = 0, step = 1, rounding = down, min = 1, format = txt }
            end








            local wanted = { [0] = true }
            if colorByTime then for _, bp in ipairs(bps) do wanted[bp.threshold] = true end end
            if not blankAt then wanted[60] = true; wanted[3600] = true end


            if alertT and alertT < 60 then wanted[alertT] = true end
            local sorted = {}
            for t in pairs(wanted) do
                if not (blankAt and t >= blankAt)
                    and not (alertMode == "TEXT" and t < alertT)
                    and not cuts[t] then
                    sorted[#sorted + 1] = t
                end
            end
            table.sort(sorted)







            local function bandShape(t)
                if format == "TIMER" then
                    if t >= PROMOTE_HOUR then return "%dh", { { div = 3600 } } end
                    if t >= PROMOTE_MIN  then return "%d:%02d", { { div = 60 }, { mod = 60 } } end
                    return secFmt, nil
                end




                if t >= PROMOTE_HOUR then return hrFmt,  { { div = 3600, rounding = up } } end
                if t >= PROMOTE_MIN  then return minFmt, { { div = 60,   rounding = up } } end
                return secFmt, nil
            end
            for _, t in ipairs(sorted) do
                local hex = colorByTime and colorHexAt(bps, t) or nil
                local f, comps = bandShape(t)
                add(t, f, hex, comps)
            end
            if blankAt then
                bands[#bands + 1] = { threshold = blankAt, step = 1, rounding = down, format = "" }
            end
            table.sort(bands, function(a, b) return a.threshold < b.threshold end)
            for i = 1, #bands do fmt:AddBreakpoint(bands[i]) end
            return fmt
        end)
        return ok and f or nil
    end






    if format == "TIMER" then
        if not (C_StringUtil and C_StringUtil.CreateNumericRuleFormatter and Enum and Enum.NumericRuleFormatRounding) then return nil end
        local ok, f = pcall(function()
            local down = Enum.NumericRuleFormatRounding.Down
            local up   = Enum.NumericRuleFormatRounding.Up
            local fmt = C_StringUtil.CreateNumericRuleFormatter()


            fmt:AddBreakpoint({ threshold = 0,    step = 1, rounding = up, min = 1, format = "%d" })
            fmt:AddBreakpoint({ threshold = PROMOTE_MIN, step = 1, rounding = down, format = "%d:%02d",
                                components = { { div = 60 }, { mod = 60 } } })
            fmt:AddBreakpoint({ threshold = PROMOTE_HOUR, step = 1, rounding = down, format = "%dh",
                                components = { { div = 3600 } } })
            return fmt
        end)
        return ok and f or nil
    end





    if format == "NUMBER" then
        if not (C_StringUtil and C_StringUtil.CreateNumericRuleFormatter and Enum and Enum.NumericRuleFormatRounding) then return nil end
        local ok, f = pcall(function()
            local down = Enum.NumericRuleFormatRounding.Down
            local up   = Enum.NumericRuleFormatRounding.Up
            local fmt = C_StringUtil.CreateNumericRuleFormatter()






            fmt:AddBreakpoint({ threshold = 0, step = 1, rounding = up, min = 1, format = "%d" })












            fmt:AddBreakpoint({ threshold = PROMOTE_MIN,  step = 1, rounding = down, min = 1, format = "%dm",
                                components = { { div = 60, rounding = up } } })
            fmt:AddBreakpoint({ threshold = PROMOTE_HOUR, step = 1, rounding = down, min = 1, format = "%dh",
                                components = { { div = 3600, rounding = up } } })
            return fmt
        end)
        return ok and f or nil
    end

    if not (C_StringUtil and C_StringUtil.CreateSecondsFormatter and C_CurveUtil and Enum) then return nil end
    local abbrev = (format == "FULL") and Enum.SecondsFormatterAbbreviation.None
                    or Enum.SecondsFormatterAbbreviation.OneLetter
    local ok, f = pcall(function()
        local fmt = C_StringUtil.CreateSecondsFormatter()
        local mult = 1.5
        local curve = C_CurveUtil.CreateCurve()
        curve:AddPoint(1 + mult * SECONDS_PER_MIN,  Enum.SecondsFormatterInterval.Minutes)
        curve:AddPoint(1 + mult * SECONDS_PER_HOUR, Enum.SecondsFormatterInterval.Hours)
        curve:AddPoint(1 + mult * SECONDS_PER_DAY,  Enum.SecondsFormatterInterval.Days)
        fmt:SetDefaultAbbreviation(abbrev)








        if fmt.SetRounding and Enum.SecondsFormatterRounding then
            fmt:SetRounding(Enum.SecondsFormatterRounding.RoundUp)
        end
        if fmt.SetCanRoundUpLastUnit then fmt:SetCanRoundUpLastUnit(true) end
        fmt:SetMinInterval(Enum.SecondsFormatterInterval.Seconds)
        fmt:SetMaxIntervalCurve(curve)
        fmt:SetDesiredUnitCount(1)



        if format == "SHORT" and fmt.SetStripIntervalWhitespace
            and Enum.SecondsFormatterIntervalWhitespace then
            fmt:SetStripIntervalWhitespace(Enum.SecondsFormatterIntervalWhitespace.Strip)
        end
        return fmt
    end)
    return ok and f or nil
end

local durationFormatterCache = {}
local durationBreakpointsSigCache





function DF:InvalidateDurationFormatters()
    wipe(durationFormatterCache)
    durationBreakpointsSigCache = nil



    wipe(durationBreakpointsCache)


    if DF._wipeDurationCurves then DF:_wipeDurationCurves() end
end
local function GetDurationFormatter(format, hideAboveT, colorByTime, alertMode, alertThreshold, alertText, alertGlyphKey)
    format = format or "NUMBER"
    local key = format .. "|" .. tostring(hideAboveT or "") .. (colorByTime and "|C" or "")
    if colorByTime then key = key .. "|" .. DF:GetDurationBreakpointsSig() end
    local alertAtlas
    if alertMode == "TEXT" or alertMode == "GLYPH" then
        if alertMode == "GLYPH" then alertAtlas = DF:GetExpiryAlertAtlas(alertGlyphKey) end


        key = key .. "|X" .. alertMode .. ":" .. tostring(tonumber(alertThreshold) or 5) .. ":"
                  .. (alertAtlas or tostring(alertText or ""))
    end
    if durationFormatterCache[key] == nil then
        durationFormatterCache[key] = BuildDurationFormatter(format, hideAboveT, colorByTime, alertMode, alertThreshold, alertText, alertAtlas) or false
    end
    return durationFormatterCache[key] or nil
end















local DURATION_FORMAT_EXAMPLES = {
    NUMBER          = "45 · 2m · 62m",
    TIMER           = "45 · 2:32 · 62:05",
    PERCENT         = "75%",
    SECONDS_PERCENT = "45s (75%)",


    SHORT           = "45s · 3m · 63m",
    FULL            = "45 Seconds",
}






local EXAMPLE_SAMPLES = { 45, 152, 3725 }






local EXAMPLE_SAMPLES_VERBOSE = { 45 }

function DF:GetDurationFormatExample(format)
    format = format or "NUMBER"
    if format == "SHORT" or format == "FULL" then
        local f = GetDurationFormatter(format, nil, false)
        if f and f.Format then
            local samples = (format == "FULL") and EXAMPLE_SAMPLES_VERBOSE or EXAMPLE_SAMPLES
            local parts, ok = {}, true
            for i = 1, #samples do
                local got, s = pcall(f.Format, f, samples[i])
                if not (got and type(s) == "string" and s ~= "") then ok = false break end
                parts[i] = s
            end
            if ok then return table.concat(parts, " · ") end
        end
    end
    return DURATION_FORMAT_EXAMPLES[format]
end









function DF:GetDurationBreakpointsSig(scale)
    scale = scale or "TEXT_SECONDS"
    if scale ~= "TEXT_SECONDS" then return breakpointsSig(GetDurationColorBreakpoints(scale)) end
    if not durationBreakpointsSigCache then
        durationBreakpointsSigCache = breakpointsSig(GetDurationColorBreakpoints("TEXT_SECONDS"))
    end
    return durationBreakpointsSigCache
end


























local DURATION_COLOR_MODES = {
    OFF            = { },
    SMOOTH_PERCENT = { scale = "TEXT_PERCENT", interp = "Linear" },
    SMOOTH_SECONDS = { scale = "TEXT_SECONDS", interp = "Linear" },
    STEP_PERCENT   = { scale = "TEXT_PERCENT", interp = "Step"   },
    STEP_SECONDS   = { scale = "TEXT_SECONDS", interp = "Step"   },
}



local function curvesAvailable()
    return (C_CurveUtil and C_CurveUtil.CreateColorCurve and CreateColor
        and Enum and Enum.DurationTextBindingProperty and Enum.LuaCurveType) and true or false
end





function DF:ResolveDurationColorMode(raw)
    if raw == false or raw == nil then return "OFF" end




    if type(raw) == "string" and (raw == "OFF" or not DURATION_COLOR_MODES[raw]) then
        return "OFF"
    end
    local scale = (DF:GetDurationTextColorScale() == "SECONDS") and "SECONDS" or "PERCENT"
    return (DF:IsDurationTextColorSmooth() and "SMOOTH_" or "STEP_") .. scale
end





local durationCurveCache = {}
local function hexToColor(hex)
    return CreateColor((tonumber(hex:sub(1, 2), 16) or 255) / 255,
                       (tonumber(hex:sub(3, 4), 16) or 255) / 255,
                       (tonumber(hex:sub(5, 6), 16) or 255) / 255, 1)
end
function DF:GetDurationColorSpec(rawOrMode)
    local mode = DF:ResolveDurationColorMode(rawOrMode)
    if mode == "OFF" then return nil end
    local cached = durationCurveCache[mode]
    if cached ~= nil then return cached or nil end
    local def = DURATION_COLOR_MODES[mode]

    if not curvesAvailable() then
        durationCurveCache[mode] = { buckets = true }
        return durationCurveCache[mode]
    end
    local ok, spec = pcall(function()
        local curve = C_CurveUtil.CreateColorCurve()
        curve:SetType(Enum.LuaCurveType[def.interp])



        local bps = GetDurationColorBreakpoints(def.scale)
        for i = #bps, 1, -1 do
            curve:AddPoint(bps[i].threshold, hexToColor(bps[i].hex))
        end
        return {
            curve    = curve,




            property = (def.scale == "TEXT_PERCENT") and Enum.DurationTextBindingProperty.RemainingPercent
                                                      or Enum.DurationTextBindingProperty.RemainingDuration,
        }
    end)
    durationCurveCache[mode] = (ok and spec) or { buckets = true }
    return durationCurveCache[mode]
end




function DF:GetDurationColorSig(rawOrMode)
    local mode = DF:ResolveDurationColorMode(rawOrMode)
    if mode == "OFF" then return "" end
    local def = DURATION_COLOR_MODES[mode]
    return ":C" .. mode .. ":" .. DF:GetDurationBreakpointsSig(def.scale)
end




function DF:DurationColorUsesBuckets(rawOrMode)
    local spec = DF:GetDurationColorSpec(rawOrMode)
    return (spec and spec.buckets) and true or false
end



function DF:_wipeDurationCurves()
    wipe(durationCurveCache)
end






function DF:DebugDumpColorByTime(threshold)
    local o = DF:Out("Colour by Time")


    local function say(fmt, ...) o:Line((string.format(fmt, ...):gsub("^  ", ""))) end
    say("  curve APIs reachable: %s", tostring(curvesAvailable()))
    say("    C_CurveUtil.CreateColorCurve=%s CreateColor=%s DurationTextBindingProperty=%s LuaCurveType=%s",
        tostring(C_CurveUtil and C_CurveUtil.CreateColorCurve ~= nil), tostring(CreateColor ~= nil),
        tostring(Enum and Enum.DurationTextBindingProperty ~= nil), tostring(Enum and Enum.LuaCurveType ~= nil))
    local g = DF.GetGlobalDB and DF:GetGlobalDB()
    say("  stored dials: smooth=%s scale=%s", tostring(g and g.durationTextColorSmooth),
        tostring(g and g.durationTextColorScale))
    say("  resolved dials: smooth=%s scale=%s", tostring(DF:IsDurationTextColorSmooth()),
        tostring(DF:GetDurationTextColorScale()))
    local mode = DF:ResolveDurationColorMode(true)
    local spec = DF:GetDurationColorSpec(mode)
    say("  enabled consumer -> mode=%s  curve=%s  buckets=%s", tostring(mode),
        tostring(spec and spec.curve ~= nil), tostring(spec and spec.buckets == true))
    say("  sig=%s", tostring(DF:GetDurationColorSig(mode)))


    for _, s in ipairs({ "TEXT_SECONDS", "TEXT_PERCENT" }) do
        local bps = GetDurationColorBreakpoints(s)
        local parts = {}
        for _, bp in ipairs(bps) do parts[#parts + 1] = bp.threshold .. "=" .. tostring(bp.hex) end
        say("  %s: %s", s, table.concat(parts, " "))
    end




    o:Section("Expiry reveals", "unit, threshold and ramp are PER INDICATOR")
    local Engine = DF.AuraDesigner and DF.AuraDesigner.Engine
    local seen, found = {}, 0
    for _, adMode in ipairs({ "party", "raid" }) do
        local adDB = DF.GetModeAuraDesigner and DF:GetModeAuraDesigner(adMode)
        if adDB and not seen[adDB] then
            seen[adDB] = true
            local spec = Engine and Engine.ResolveSpec and Engine:ResolveSpec(adDB)
            local pools = {}
            if spec and adDB.auras and adDB.auras[spec] then pools[#pools + 1] = adDB.auras[spec] end
            if adDB.otherAuras then pools[#pools + 1] = adDB.otherAuras end
            for _, pool in ipairs(pools) do
                for auraName, auraCfg in pairs(pool) do
                    local inds = type(auraCfg) == "table" and auraCfg.indicators
                    if type(inds) == "table" then
                        for _, ind in ipairs(inds) do
                            if ind.expiryAlertEnabled and DF.Expiration then
                                found = found + 1
                                local unit  = DF.Expiration:Unit(ind)
                                local ipct  = (unit == "PERCENT")
                                local liveT = DF.Expiration:Threshold(ind)
                                say("  [%s] %s %s: %s  below %s%s  ramp=%s  -> a 12s aura reveals at %.1fs",
                                    adMode, tostring(auraName), tostring(ind.type or "?"),
                                    tostring(ind.expiryAlertMode or "BORDER"),
                                    tostring(liveT), ipct and "%" or "s",
                                    DF:GetDurationRampKey(unit),
                                    ipct and (12 * liveT / 100) or math.min(12, liveT))

                                if ind.expiryAlertBorderColorMode == "BYTIME" then
                                    local parts, hidden = {}, {}
                                    for _, bp in ipairs(GetDurationColorBreakpoints(DF:GetDurationRampKey(unit))) do
                                        local at = tonumber(bp.threshold) or 0
                                        local into = (at < liveT) and parts or hidden
                                        into[#into + 1] = ("%s%s=%s"):format(tostring(at), ipct and "%" or "s", tostring(bp.hex))
                                    end
                                    say("      bands: %s", (#parts > 0) and table.concat(parts, "  ") or "none")
                                    if #hidden > 0 then


                                        o:Line(("    above the threshold (never render): %s")
                                            :format(table.concat(hidden, "  ")), "WARN")
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    if found == 0 then say("  no alerted AD indicators found") end
end












local AURA_DURATION_UPDATE_INTERVALS = { SMOOTH = 0.1, PERFORMANCE = 1.0 }
local durationUpdateIntervalCache
function DF:InvalidateAuraDurationUpdateInterval()
    durationUpdateIntervalCache = nil
end
function DF:GetAuraDurationUpdateInterval()
    local c = durationUpdateIntervalCache
    if c == nil then
        local g = DF.GetGlobalDB and DF:GetGlobalDB()
        c = (g and AURA_DURATION_UPDATE_INTERVALS[g.auraDurationUpdateInterval]) or false
        durationUpdateIntervalCache = c
    end
    return c or nil
end








local percentFormatterMemo
local function GetPercentFormatter()
    if percentFormatterMemo ~= nil then return percentFormatterMemo or nil end
    percentFormatterMemo = false
    if C_StringUtil and C_StringUtil.CreateNumericRuleFormatter and Enum and Enum.NumericRuleFormatRounding then
        local ok, f = pcall(function()
            local fmt = C_StringUtil.CreateNumericRuleFormatter()
            fmt:AddBreakpoint({ threshold = 0, step = 1, rounding = Enum.NumericRuleFormatRounding.Down,
                                min = 1, format = "%.0f%%" })
            return fmt
        end)
        if ok and f then percentFormatterMemo = f end
    end
    return percentFormatterMemo or nil
end
















function DF:GetDurationFormatFields(format, hideAboveT, colorByTime)
    if format == "PERCENT" or format == "SECONDS_PERCENT" then
        local pct = GetPercentFormatter()
        local prop = Enum and Enum.DurationTextBindingProperty
        if pct and prop then
            if format == "PERCENT" then
                return nil, { formatString = "{}", components = {
                    { property = prop.RemainingPercent, formatter = pct },
                } }
            end
            local secs = GetDurationFormatter("SHORT", nil, colorByTime)
            if secs then
                return nil, { formatString = "{} ({})", components = {
                    { property = prop.RemainingDuration, formatter = secs },
                    { property = prop.RemainingPercent,  formatter = pct },
                } }
            end
        end
        return GetDurationFormatter("NUMBER", hideAboveT, colorByTime), nil
    end
    return GetDurationFormatter(format, hideAboveT, colorByTime), nil
end



function DF:IsPercentDurationFormat(format)
    return format == "PERCENT" or format == "SECONDS_PERCENT"
end








function DF:GetExpiryAlertElementFormatter(mode, threshold, text, glyphKey, size)
    if mode ~= "TEXT" and mode ~= "GLYPH" then return nil end
    local alertAtlas
    if mode == "GLYPH" then alertAtlas = DF:GetExpiryAlertAtlas(glyphKey) end
    local key = "XEL|" .. mode .. ":" .. tostring(tonumber(threshold) or 5)
        .. ":" .. tostring(math.floor(tonumber(size) or 14))
        .. ":" .. (alertAtlas or tostring(text or ""))
    if durationFormatterCache[key] == nil then
        durationFormatterCache[key] = BuildDurationFormatter(nil, nil, nil,
            mode, threshold, text, alertAtlas, true, size, glyphKey) or false
    end
    return durationFormatterCache[key] or nil
end



















function DF:GetExpiryBorderElementFormatter(threshold, width, height, colorMode, staticColor, thickness, unit)
    if not (C_StringUtil and C_StringUtil.CreateNumericRuleFormatter and Enum and Enum.NumericRuleFormatRounding) then return nil end
    local alertT = tonumber(threshold) or 5
    if alertT < 1 then alertT = 1 end
    local w = math.max(1, math.floor(tonumber(width) or 18))
    local h = math.max(1, math.floor(tonumber(height) or tonumber(width) or 18))
    local tex = borderTexture(thickness)
    local byTime = (colorMode == "BYTIME")
    local scaleKey = DF:GetDurationRampKey(unit)
    local key = "XBEL|" .. tostring(alertT) .. ":" .. tostring(w) .. "x" .. tostring(h) .. ":" .. tostring(thickness or "MEDIUM") .. ":" .. scaleKey .. ":"
        .. (byTime and ("T:" .. DF:GetDurationBreakpointsSig(scaleKey)) or ("S:" .. colorToHex(staticColor or { r = 1, g = 0.2, b = 0.2 })))
    if durationFormatterCache[key] == nil then
        local ok, f = pcall(function()
            local down = Enum.NumericRuleFormatRounding.Down
            local fmt = C_StringUtil.CreateNumericRuleFormatter()
            if byTime then







                for _, bp in ipairs(GetDurationColorBreakpoints(scaleKey)) do
                    if (tonumber(bp.threshold) or 0) < alertT then
                        fmt:AddBreakpoint({ threshold = bp.threshold, step = 1, rounding = down, min = 1,
                            format = borderEscapeHex(w, h, bp.hex, tex) })
                    end
                end
            else
                fmt:AddBreakpoint({ threshold = 0, step = 1, rounding = down, min = 1,
                    format = borderEscapeHex(w, h, colorToHex(staticColor or { r = 1, g = 0.2, b = 0.2 }), tex) })
            end
            fmt:AddBreakpoint({ threshold = alertT, step = 1, rounding = down, format = "" })
            return fmt
        end)
        durationFormatterCache[key] = (ok and f) or false
    end
    return durationFormatterCache[key] or nil
end























local function excludeSig(cf)
    local m = cf and cf.excludeSpellIDs
    if not m then return "" end
    local ids = {}
    for id in pairs(m) do ids[#ids + 1] = id end
    table.sort(ids)
    return table.concat(ids, ",")
end






local function includeSig(cf)
    local m = cf and cf.includeSpellIDs
    if not m then return "" end
    local ids = {}
    for id in pairs(m) do ids[#ids + 1] = id end
    table.sort(ids)
    return "I:" .. table.concat(ids, ",")
end













local SORT_ORDERS_WITHOUT_MINE_FIRST = { DEFAULT = true, APPLIED = true }
function DF:SortOrderSupportsMineFirst(order)
    return not SORT_ORDERS_WITHOUT_MINE_FIRST[order or "DEFAULT"]
end

function DF:BuildAuraSort(order, mineFirst, reverse)
    local method
    if order == "TIME" then
        method = mineFirst and "Expiration" or "ExpirationOnly"
    elseif order == "NAME" then
        method = mineFirst and "Name" or "NameOnly"
    elseif order == "APPLIED" then





        method = "AuraInstanceIDOnly"
    elseif reverse then

        method = "Default"
    end
    if not method then return nil end
    return { method = method, direction = reverse and "Reverse" or nil }
end




























local CURVE_TEXTURES = {
    DF       = "Interface\\AddOns\\DandersFrames\\Media\\DF_Curve_Smooth",
    DFSTOPS  = "Interface\\AddOns\\DandersFrames\\Media\\DF_Curve_Stops",
    CLASSIC  = "Interface\\AddOns\\DandersFrames\\Media\\Classic_Curve",
}







local COLOR_MODE_ORDER = { "STATIC", "DF", "DFSTOPS", "CLASSIC" }
function DF:GetDurationBarColorModes()
    local L = DF.L
    return {
        STATIC  = L["Static"],
        DF      = L["DF Smooth"],
        DFSTOPS = L["DF Stops"],
        CLASSIC = L["Classic"],
        _order  = COLOR_MODE_ORDER,
    }
end




function DF:IsDurationBarCurveMode(mode) return CURVE_TEXTURES[mode] ~= nil end



function DF:GetDurationBarCurveTexture(mode) return CURVE_TEXTURES[mode] end











function DF:BuildDurationBarSpec(store, keyPrefix)
    if not store or store[keyPrefix .. "Enabled"] ~= true then return nil end
    local curve = CURVE_TEXTURES[store[keyPrefix .. "ColorMode"]]
    return {
        show        = true,
        fill        = false,
        position    = (store[keyPrefix .. "Position"] == "TOP") and "TOP" or "BOTTOM",
        height      = tonumber(store[keyPrefix .. "Height"]) or 4,
        gap         = tonumber(store[keyPrefix .. "Gap"]) or 1,


        texture     = curve or store[keyPrefix .. "Texture"],
        curve       = curve and true or nil,
        color       = store[keyPrefix .. "Color"],
        bgColor     = store[keyPrefix .. "BGColor"],
        reverseFill = store[keyPrefix .. "ReverseFill"] and true or false,





        direction   = "RemainingTime",
    }
end














local NATIVE_TOOLTIP_POINTS = {
    TOPLEFT = true, TOP = true, TOPRIGHT = true, LEFT = true, RIGHT = true,
    BOTTOMLEFT = true, BOTTOM = true, BOTTOMRIGHT = true,
}
local function buildTooltipSpec(db, key)
    local mode = db["tooltip" .. key .. "Anchor"]
    local pos  = db["tooltip" .. key .. "AnchorPos"]
    local point, x, y = "ANCHOR_BOTTOMLEFT", 0, 0
    if mode == "CURSOR" then
        if pos == "LEFT" or pos == "TOPLEFT" or pos == "BOTTOMLEFT" then
            point = "ANCHOR_CURSOR_RIGHT"
        elseif pos == "RIGHT" or pos == "TOPRIGHT" or pos == "BOTTOMRIGHT" then
            point = "ANCHOR_CURSOR_LEFT"
        else
            point = "ANCHOR_CURSOR"
        end
    elseif NATIVE_TOOLTIP_POINTS[pos] then
        point = "ANCHOR_" .. pos
        x = db["tooltip" .. key .. "X"] or 0
        y = db["tooltip" .. key .. "Y"] or 0
    end
    return {
        point = point, x = x, y = y,
        hideInCombat = db["tooltip" .. key .. "DisableInCombat"] == true,
    }
end











local function SplitBuffRowForOwnCasts(filter, candidateFilters, mineOnly)
    if not (mineOnly and next(mineOnly)) then return filter, candidateFilters end
    if not (type(filter) == "table" and #filter == 1 and type(filter[1]) == "string") then
        return filter, candidateFilters
    end
    local function withoutMine(cf)
        local out = {}
        if cf then for k, v in pairs(cf) do out[k] = v end end
        if out.includeSpellIDs then
            local inc = {}
            for id in pairs(out.includeSpellIDs) do
                if not mineOnly[id] then inc[id] = true end
            end
            out.includeSpellIDs = inc
        else
            local excl = {}
            if out.excludeSpellIDs then
                for id in pairs(out.excludeSpellIDs) do excl[id] = true end
            end
            for id in pairs(mineOnly) do excl[id] = true end
            out.excludeSpellIDs = excl
        end
        return out
    end
    local f = filter[1]
    for component in f:gmatch("[^|]+") do
        if component == "PLAYER" then

            return filter, withoutMine(candidateFilters)
        end
    end




    local mineCF = withoutMine(candidateFilters)


    if mineCF.includeSpellIDs and next(mineCF.includeSpellIDs) == nil then
        return {
            { filter = f .. "|!PLAYER", key = "others", candidateFilters = candidateFilters, noVisLatch = true },
        }, candidateFilters
    end
    return {
        { filter = f .. "|PLAYER",  key = "mine",   candidateFilters = mineCF, noVisLatch = true },
        { filter = f .. "|!PLAYER", key = "others", candidateFilters = candidateFilters, noVisLatch = true },
    }, candidateFilters
end

























local PURGE_DEAD_CF = { maxDuration = 0 }
local function SplitBuffRowForPurge(filter, hostile, db)
    if type(filter) == "string" then filter = { filter } end
    if type(filter) ~= "table" or #filter == 0 then return filter end
    local token = AuraFilters.RaidPlayerDispellable or "RAID_PLAYER_DISPELLABLE"
    local recs = {}
    for i, e in ipairs(filter) do
        if type(e) == "string" then
            recs[i] = { f = e, key = "row" .. i }
        elseif type(e) == "table" and type(e.filter) == "string" then
            recs[i] = { f = e.filter, key = tostring(e.key or i), cf = e.candidateFilters, noVisLatch = e.noVisLatch }
        else
            return filter
        end
    end


    local style = { highlight = { db = db, prefix = "buffPurgeable" } }
    local out = {}
    for _, r in ipairs(recs) do


        local cf = PURGE_DEAD_CF
        if hostile then cf = r.cf end
        out[#out + 1] = { filter = r.f .. "|" .. token, key = r.key .. "_purge",
                          candidateFilters = cf, noVisLatch = r.noVisLatch, style = style }
    end
    for _, r in ipairs(recs) do
        out[#out + 1] = { filter = hostile and (r.f .. "|!" .. token) or r.f, key = r.key .. "_rest",
                          candidateFilters = r.cf, noVisLatch = r.noVisLatch }
    end
    return out
end
DF.SplitBuffRowForPurge = SplitBuffRowForPurge






function DF:BuildAuraRowConfig(db, prefix, opts)
    opts = opts or {}
    prefix = prefix or "buff"
    local function g(suffix) return db[prefix .. suffix] end
    local filter = opts.filterList
    if filter == nil then filter = (prefix == "debuff") and "HARMFUL" or "HELPFUL" end

    local iconSize = g("Size") or 20

    local rowScale = tonumber(g("Scale")) or 1
    if rowScale <= 0 then rowScale = 1 end
    local dur
    if g("ShowDuration") ~= false then
        local durFormat = g("DurationFormat") or "NUMBER"





        local colorMode = DF:ResolveDurationColorMode(g("DurationColorByTime"))
        local colorSpec = DF:GetDurationColorSpec(colorMode)
        local colorByTime = DF:DurationColorUsesBuckets(colorMode)
        local hideAboveT = (g("DurationHideAboveEnabled") and g("DurationHideAboveThreshold")) or nil



        if DF:IsPercentDurationFormat(durFormat) then hideAboveT = nil end



        dur = DF.TextStyle:BuildSpec(db, prefix .. "Duration", {
            baseSize = 10, defaultAnchor = "CENTER", boxW = iconSize, boxH = iconSize,
        })
        dur.show = true
        dur.stableCenter = true
        dur.formatter, dur.textFormat = DF:GetDurationFormatFields(durFormat, hideAboveT, colorByTime)




        if colorSpec then dur.color = nil end
        dur.colorCurve, dur.colorProperty = (colorSpec and colorSpec.curve), (colorSpec and colorSpec.property)
        dur.formatKey = durFormat .. DF:GetDurationColorSig(colorMode) .. (hideAboveT and (":H" .. tostring(hideAboveT)) or "")





        if g("DurationHideOnPermanent") ~= false then dur.zeroText = "" end



        dur.updateInterval = DF:GetAuraDurationUpdateInterval()
    end




    local candidateFilters
    if prefix == "buff" then










        if db.buffMaxDurationEnabled and (db.buffMaxDurationMinutes or 0) > 0 then
            candidateFilters = candidateFilters or {}
            candidateFilters.maxDuration = (db.buffMaxDurationMinutes or 0) * 60
        elseif db.buffHidePermanent then




            candidateFilters = candidateFilters or {}
            candidateFilters.maxDuration = 2147483647
        end










        if db.missingBuffHideFromBar and db.missingBuffIconEnabled and DF.RaidBuffs then
            candidateFilters = candidateFilters or {}
            local map = candidateFilters.excludeSpellIDs or {}
            candidateFilters.excludeSpellIDs = map
            for i = 1, #DF.RaidBuffs do
                local info = DF.RaidBuffs[i]


                if not info.opt or db[info[2]] then
                    local ids = info[1]
                    if type(ids) == "table" then
                        for j = 1, #ids do map[ids[j]] = true end
                    else
                        map[ids] = true
                    end
                end
            end
        end












        local adMineOnly
        if db.buffDeduplicateDefensives and opts.frame and DF.GetADTrackedSpellIDs then
            local adIDs, mineOnly = DF:GetADTrackedSpellIDs(opts.frame, db)
            adMineOnly = mineOnly
            if adIDs then
                candidateFilters = candidateFilters or {}
                local map = candidateFilters.excludeSpellIDs or {}
                candidateFilters.excludeSpellIDs = map
                for id in pairs(adIDs) do map[id] = true end
            end
        end













        if db.buffDeduplicateDefensives and db.defensiveIconEnabled and DF.FilterRegistry then
            local dres = DF.FilterRegistry:ResolveSelection(db.defensiveFilterSelection, false)
            if dres.kind == "include" and dres.map then
                candidateFilters = candidateFilters or {}
                local map = candidateFilters.excludeSpellIDs or {}
                candidateFilters.excludeSpellIDs = map
                for id in pairs(dres.map) do map[id] = true end
            end
        end






        local res = DF.FilterRegistry:ResolveSelection(db.buffFilterSelection, db.directBuffShowAll)
        if res.kind == "include" and UseForeverRaidBuffFallback(db) then



        elseif res.kind == "include" then
            local inc = {}
            local excl = candidateFilters and candidateFilters.excludeSpellIDs
            for id in pairs(res.map) do
                if not (excl and excl[id]) then inc[id] = true end
            end
            candidateFilters = candidateFilters or {}
            candidateFilters.includeSpellIDs = inc
            candidateFilters.excludeSpellIDs = nil
        elseif res.kind == "exclude" then
            candidateFilters = candidateFilters or {}
            local excl = candidateFilters.excludeSpellIDs or {}
            for id in pairs(res.map) do excl[id] = true end
            candidateFilters.excludeSpellIDs = excl
        end


        if adMineOnly then
            filter, candidateFilters = SplitBuffRowForOwnCasts(filter, candidateFilters, adMineOnly)
        end


        if opts.purge ~= nil then
            filter = SplitBuffRowForPurge(filter, opts.purge, db)
        end
    end











    local sort
    if prefix == "buff" then
        sort = DF:BuildAuraSort(db.directBuffSortOrder, db.directBuffSortMineFirst, db.directBuffSortReverse)
    elseif prefix == "debuff" then
        sort = DF:BuildAuraSort(db.directDebuffSortOrder, db.directDebuffSortMineFirst, db.directDebuffSortReverse)
    end













    local dispel
    if prefix == "debuff" then










        local colorByType = db.debuffBorderColorByType and db.debuffShowBorder ~= false
        local showSymbol = db.debuffDispelSymbolEnabled == true
        if colorByType or showSymbol then
            dispel = { showWhenHarmful = true }
            if colorByType then



                local ringSize = db.debuffBorderSize or 2
                if db.pixelPerfect and DF.PixelPerfect then ringSize = DF:PixelPerfect(ringSize) end
                dispel.nativeBorder = true
                dispel.style = "Color"


                dispel.inset = 0 - (tonumber(db.debuffDispelRingInset) or 0)
                dispel.thickness = ringSize
            end
            if showSymbol then
                dispel.nativeSymbol = true


                dispel.symbol = DF.TextStyle:BuildSpec(db, "debuffDispelSymbol", {
                    baseSize = 10, defaultAnchor = "CENTER", boxW = iconSize, boxH = iconSize,
                })
            end
        end
    end

    return {
        sort     = sort,
        unit     = opts.unit,
        mode     = "row",
        filter   = filter,
        max      = g("Max") or 5,










        frameLevelOffset = 32,


        testMax  = (prefix == "buff" and (db.testBuffCount or 2))
                or (prefix == "debuff" and (db.testDebuffCount or 2))
                or nil,


        testSeed = opts.testSeed,
        enabled  = true,
        candidateFilters = candidateFilters,




        tooltips = db["tooltip" .. (prefix == "debuff" and "Debuff" or "Buff") .. "Enabled"] ~= false,
        layout = {
            size     = g("Size") or 20,
            scale    = g("Scale") or 1,
            spacingX = g("PaddingX") or 2,
            spacingY = g("PaddingY") or 2,
            anchor   = g("Anchor") or "BOTTOMRIGHT",
            growth   = g("Growth") or "LEFT_UP",
            wrap     = g("Wrap") or 3,


            offsetX  = (g("OffsetX") or 0) + (tonumber(opts.extraOffsetX) or 0) / rowScale,
            offsetY  = (g("OffsetY") or 0) + (tonumber(opts.extraOffsetY) or 0) / rowScale,

            rowPoint = opts.rowPoint,
        },
        style = {
            icon   = { show = true, zoom = true, inset = 0 },
            border = g("ShowBorder") and { db = db, prefix = prefix } or nil,
            cooldown = { show = not g("HideSwipe"), reverse = true, edge = false, numbers = false },
            duration = dur,
            dispel   = dispel,


            tooltip  = buildTooltipSpec(db, (prefix == "debuff") and "Debuff" or "Buff"),



            bar      = DF:BuildDurationBarSpec(db, prefix .. "DurationBar"),


















            pandemic = (prefix == "buff") and DF.Pandemic
                and DF.Pandemic:BuildSpec(db, prefix, { unit = opts.unit, iconMode = true })
                or nil,



            stacks = (function()
                local st = DF.TextStyle:BuildSpec(db, prefix .. "Stack", {
                    baseSize = 10, defaultAnchor = "BOTTOMRIGHT",
                    defaultOffsetX = 2, defaultOffsetY = -1,
                    boxW = iconSize, boxH = iconSize,
                })
                st.show = true
                return st
            end)(),







            casterName = (function()
                local ct = DF.TextStyle:BuildSpec(db, prefix .. "Caster", {
                    baseSize = 9, defaultAnchor = "BOTTOM",
                    defaultOffsetX = 0, defaultOffsetY = -12,
                    boxW = iconSize, boxH = iconSize,
                })
                ct.show       = db[prefix .. "CasterName"] and true or false
                ct.showRealm  = db[prefix .. "CasterRealm"] and true or false
                ct.classColor = db[prefix .. "CasterClassColor"] ~= false
                return ct
            end)(),
        },
    }
end




local function cfSig(cf)
    if not cf then return "" end
    local parts = {}
    for k, v in pairs(cf) do
        if type(v) == "boolean" then parts[#parts + 1] = k .. "=" .. tostring(v) end
    end
    table.sort(parts)
    if cf.maxDuration then parts[#parts + 1] = "max=" .. tostring(cf.maxDuration) end
    local function mapKeys(m)
        local keys = {}
        for k in pairs(m) do keys[#keys + 1] = tostring(k) end
        table.sort(keys)
        return table.concat(keys, ",")
    end
    if cf.includeDispelTypes then parts[#parts + 1] = "incDispel=" .. mapKeys(cf.includeDispelTypes) end
    if cf.excludeDispelTypes then parts[#parts + 1] = "excDispel=" .. mapKeys(cf.excludeDispelTypes) end
    if cf.excludeSpellIDs then parts[#parts + 1] = "excSpell=" .. mapKeys(cf.excludeSpellIDs) end
    return table.concat(parts, "&")
end











local function recStyleSig(s)
    if type(s) ~= "table" then return "" end
    local b = s.badge
    return "@" .. tostring(s.scale) .. (s.highlight and ("/hl=" .. tostring(s.highlight.prefix)) or "")
        .. "/" .. (b and (tostring(b.size) .. ","
        .. tostring(b.point) .. "," .. tostring(b.offsetX) .. "," .. tostring(b.offsetY) .. ","
        .. tostring(b.color and b.color.r) .. "," .. tostring(b.color and b.color.g) .. ","
        .. tostring(b.color and b.color.b) .. ","
        .. tostring(b.markColor and b.markColor.r) .. "," .. tostring(b.markColor and b.markColor.g) .. ","
        .. tostring(b.markColor and b.markColor.b)) or "-")
end















local function filterStructSig(f)
    if type(f) ~= "table" then return "" end
    local parts = {}
    for i = 1, #f do
        local entry = f[i]
        if type(entry) == "table" then
            parts[i] = tostring(entry.key) .. recStyleSig(entry.style)
        else
            parts[i] = ""
        end
    end
    return table.concat(parts, ";")
end











local function filterTuningSig(f)
    if type(f) ~= "table" then return "" end
    local parts = {}
    for i = 1, #f do
        local entry = f[i]
        if type(entry) == "table" then
            local cf = entry.candidateFilters
            parts[i] = "F:" .. tostring(entry.filter)
                .. "&" .. cfSig(cf) .. "&" .. includeSig(cf) .. "&" .. excludeSig(cf)
        else
            parts[i] = "F:" .. tostring(entry)
        end
    end
    return table.concat(parts, ";")
end






function DF:DebuffFilterRecordsStructSig(records)
    return filterStructSig(records)
end

function DF:DebuffFilterRecordsTuningSig(records)
    return filterTuningSig(records)
end



















local function rowBorderAnimTok(cfg)
    local b = cfg.adBorderAnim and cfg.style and cfg.style.border
    local d, p = b and b.db, b and b.prefix
    if not d or not p then return "" end
    p = p .. "BorderAnimation"
    local ty = d[p .. "Type"]
    if not ty or ty == "NONE" then return "" end
    local c = d[p .. "Color"]
    return "|an=" .. tostring(ty)
        .. "," .. tostring(d[p .. "Frequency"]) .. "," .. tostring(d[p .. "Particles"])
        .. "," .. tostring(d[p .. "Length"]) .. "," .. tostring(d[p .. "Thickness"])
        .. "," .. tostring(d[p .. "Scale"]) .. "," .. tostring(d[p .. "Inset"])
        .. "," .. tostring(d[p .. "OffsetX"]) .. "," .. tostring(d[p .. "OffsetY"])
        .. "," .. tostring(d[p .. "Mask"]) .. "," .. tostring(d[p .. "SidesAxis"])
        .. "," .. tostring(d[p .. "CornerLength"]) .. "," .. tostring(d[p .. "ProcStart"])
        .. "," .. tostring(d[p .. "BlendMode"])
        .. "," .. (type(c) == "table" and (tostring(c.r) .. "/" .. tostring(c.g) .. "/" .. tostring(c.b) .. "/" .. tostring(c.a)) or "-")
end

local function rowStructSig(cfg)
    local s = cfg.style
    return table.concat({
        filterStructSig(cfg.filter), tostring(cfg.tooltips),








        tostring(s.duration ~= nil),



        tostring(s.border ~= nil), tostring(s.cooldown and s.cooldown.show ~= false),
        tostring(s.dispel ~= nil),



        tostring(s.dispel and s.dispel.nativeBorder), tostring(s.dispel and s.dispel.nativeSymbol),









        tostring(s.bar ~= nil), tostring(s.bar and tostring(s.bar.fill)),




        tostring(s.pandemic and s.pandemic.mode),
        tostring(s.pandemic and s.pandemic.flash),















        tostring(s.casterName and s.casterName.show or false),
    }, "|") .. rowBorderAnimTok(cfg)
end

local function rowTuningSig(cfg)
    local cf = cfg.candidateFilters
    return table.concat({
        tostring(cfg.max),
        tostring(cfg.sort and cfg.sort.method),
        tostring(cfg.sort and cfg.sort.direction),
        includeSig(cf), excludeSig(cf), cfSig(cf),
        filterTuningSig(cfg.filter),
    }, "|")
end



















local function confirmRetarget(h, label, unit)
    if not (h and h.Refresh) then return end








    local c = h.backend and h.backend.container
    if c and c.GetUnit then
        local okU, bound = pcall(c.GetUnit, c)
        if okU and type(bound) == "string" and unit and bound ~= unit then
            if DF:DebugActive("AURAROW") then
                DF:DebugWarn("AURAROW", "%s: retarget MISMATCH - asked for %s, container is"
                    .. " bound to %s; this row is showing %s's auras",
                    label, tostring(unit), tostring(bound), tostring(bound))
            end
        end
    end
    local reparsed = h:Refresh()
    if reparsed then
        if DF:DebugActive("AURAROW") then
            DF:Debug("AURAROW", "%s: retarget re-parsed on %s", label, tostring(unit))
        end
    elseif h.backend then
        if DF:DebugActive("AURAROW") then
            DF:DebugWarn("AURAROW", "%s: retarget re-parse did NOT happen on %s - the row may "
                .. "still be showing the previous occupant", label, tostring(unit))
        end
    else
        if DF:DebugActive("AURAROW") then
            DF:Debug("AURAROW", "%s: retarget re-parse deferred on %s (backend not attached yet)",
                label, tostring(unit))
        end
    end
end












local function rowPlacement(frame, db, prefix)
    local fn = frame and frame.dfAuraRowPlacement
    if type(fn) ~= "function" then return 0, 0, nil end
    local ok, dx, dy, point = pcall(fn, frame, db, prefix,
        db[prefix .. "Anchor"] or "BOTTOMRIGHT", db[prefix .. "Growth"] or "LEFT_UP")
    if not ok then return 0, 0, nil end
    return tonumber(dx) or 0, tonumber(dy) or 0, (type(point) == "string") and point or nil
end







local function rowPurge(frame, db)
    local fn = frame and frame.dfBuffPurgeable
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, frame, db)
    if not ok or v == nil then return nil end
    return v and true or false
end



















local function countRet(ok, _token, ...)
    if not ok then return nil end
    return select("#", ...)
end

function DF:CountAuraSlots(unit, filter, cap)
    local api = C_UnitAuras and C_UnitAuras.GetAuraSlots
    if type(api) ~= "function" or not unit or type(filter) ~= "string" then return nil end
    local n = countRet(pcall(api, unit, filter, cap))
    if type(n) ~= "number" then return nil end
    if cap and n > cap then n = cap end
    return n
end

local warnedPurgeCount = false
function DF:BuffPurgeCaps(records, unit, max, countFn)
    countFn = countFn or function(u, f, c) return DF:CountAuraSlots(u, f, c) end
    max = tonumber(max)
    if type(records) ~= "table" or #records == 0 or not max then return nil end
    local remaining, caps = max, {}
    for i, r in ipairs(records) do
        if type(r) ~= "table" or r.key == nil or type(r.filter) ~= "string" then return nil end
        caps[r.key] = remaining
        if i < #records and remaining > 0 then
            local n = countFn(unit, r.filter, remaining)
            if type(n) ~= "number" then
                if not warnedPurgeCount then
                    warnedPurgeCount = true
                    DF:DebugWarn("AURAROW", "purgeable split: no aura count for %s (%s); the row is uncapped",
                        tostring(unit), tostring(r.filter))
                end
                return nil
            end
            if n > remaining then n = remaining end
            if n < 0 then n = 0 end
            remaining = remaining - n
        end
    end
    return caps
end




function DF:DriveBuffFactory(frame, db)
    local h = frame.buffFactory
    local extraX, extraY, rowPoint = rowPlacement(frame, db, "buff")
    local purge = rowPurge(frame, db)
    if not h then
        h = DF.AuraContainer:Create(frame, DF:BuildAuraRowConfig(db, "buff", {
            unit = frame.unit,
            frame = frame,
            filterList = BuildDirectBuffFilters(db),
            testSeed = frame.dfTestAuraSeed,
            extraOffsetX = extraX, extraOffsetY = extraY, rowPoint = rowPoint,
            purge = purge,
        }))
        frame.buffFactory = h
        frame.dfBuffFactoryVersion = DF.auraLayoutVersion or 0
        frame.dfBuffRowExtraX, frame.dfBuffRowExtraY, frame.dfBuffRowPoint = extraX, extraY, rowPoint
        frame.dfBuffRowPurge = purge
        if h then
            frame.buffFactoryStructSig = rowStructSig(h.config)
            frame.buffFactoryTuningSig = rowTuningSig(h.config)
        end
    end

    if not h then return end






    local rowAlpha = db.buffAlpha or 1
    if frame.dfBuffFactoryAlpha ~= rowAlpha then
        frame.dfBuffFactoryAlpha = rowAlpha
        h:GetFrame():SetAlpha(rowAlpha)
    end


    if h:GetUnit() ~= frame.unit then
        if DF:DebugActive("AURAROW") then
            DF:Debug("AURAROW", "buff: retarget %s -> %s%s",
                tostring(h:GetUnit()), tostring(frame.unit),
                InCombatLockdown() and " (in combat)" or "")
        end
        h:SetUnit(frame.unit)
        confirmRetarget(h, "buff", frame.unit)
    end


    if not frame.dfBuffFactoryShown then
        frame.dfBuffFactoryShown = true
        h:SetIntentShown(true)
    end




    local ver = DF.auraLayoutVersion or 0

    local extraMoved = frame.dfAuraRowPlacement ~= nil
        and (frame.dfBuffRowExtraX ~= extraX or frame.dfBuffRowExtraY ~= extraY
             or frame.dfBuffRowPoint ~= rowPoint)

    local purgeMoved = frame.dfBuffPurgeable ~= nil and frame.dfBuffRowPurge ~= purge
    if frame.dfBuffFactoryVersion ~= ver or extraMoved or purgeMoved then
        frame.dfBuffFactoryVersion = ver
        frame.dfBuffRowExtraX, frame.dfBuffRowExtraY, frame.dfBuffRowPoint = extraX, extraY, rowPoint
        frame.dfBuffRowPurge = purge
        local cfg = DF:BuildAuraRowConfig(db, "buff", {
            unit = frame.unit,
            frame = frame,
            filterList = BuildDirectBuffFilters(db),
            testSeed = frame.dfTestAuraSeed,
            extraOffsetX = extraX, extraOffsetY = extraY, rowPoint = rowPoint,
            purge = purge,
        })


        h:ApplyZOrder(cfg)
        local structSig, tuningSig = rowStructSig(cfg), rowTuningSig(cfg)
        if frame.buffFactoryStructSig ~= structSig then



            if DF:DebugActive("AURAROW") then
                DF:Debug("AURAROW", "buff: REBUILD - struct sig %s -> %s",
                    tostring(frame.buffFactoryStructSig), tostring(structSig))
            end
            local prevStruct, prevTuning = frame.buffFactoryStructSig, frame.buffFactoryTuningSig
            frame.buffFactoryStructSig = structSig
            frame.buffFactoryTuningSig = tuningSig








            local okRB, errRB = pcall(h.Rebuild, h, cfg, structSig)
            if not okRB then
                frame.buffFactoryStructSig, frame.buffFactoryTuningSig = prevStruct, prevTuning
                if DF:DebugActive("AURAROW") then
                    DF:DebugWarn("AURAROW", "buff: rebuild failed (sig restored for retry): %s", tostring(errRB))
                end
            end
        else
            if frame.buffFactoryTuningSig ~= tuningSig then
                if DF:DebugActive("AURAROW") then
                    DF:Debug("AURAROW", "buff: TUNING - tuning sig %s -> %s (struct unchanged)",
                        tostring(frame.buffFactoryTuningSig), tostring(tuningSig))
                end
                frame.buffFactoryTuningSig = tuningSig





                h.config.filter = cfg.filter
                h:ApplyTuning(cfg)
            end
            h:ApplyStyle(cfg.style, cfg.layout)
        end
    end




    if frame.dfBuffPurgeable ~= nil and h.SetGroupMaxOverrides then
        local caps
        if purge == true and not DF:FrameInTestScope(frame, "any") then
            caps = DF:BuffPurgeCaps(h.config and h.config.filter, frame.unit, h.config and h.config.max)
        end
        h:SetGroupMaxOverrides(caps)
    end
end











function DF:UseFactoryForDebuffs(frame, db)
    return DF.AuraContainer and DF.AuraContainer.IsSupported()
        and not DF:FrameInTestScope(frame, "any")
        and not DF:MemTestDisabled("enableAuras")
end


function DF:FactoryOwnsDebuffRow(db)
    return (DF.AuraContainer and DF.AuraContainer.IsSupported()) or false
end
























local function applyDebuffBlacklist(filterList, db)
    local blMap = DF.AuraBlacklist and DF.AuraBlacklist.BuildExcludeMap
        and DF.AuraBlacklist.BuildExcludeMap(db.debuffBlacklist)
    if not blMap then return filterList end
    if filterList == nil then
        return { { filter = "HARMFUL", key = "bl", candidateFilters = { excludeSpellIDs = blMap } } }
    end
    if #filterList == 0 then return filterList end
    for i = 1, #filterList do
        local rec = filterList[i]
        local cf = rec.candidateFilters or {}
        cf.excludeSpellIDs = blMap
        rec.candidateFilters = cf
    end
    return filterList
end

function DF:DriveDebuffFactory(frame, db)
    local ver = DF.auraLayoutVersion or 0




    local racialSelf = DF:IsRacialDispelSelf(frame.unit)
    local selfMoved = (frame.dfDebuffRacialSelf or false) ~= racialSelf
    if frame.dfDebuffFactoryEmptyVer then
        if frame.dfDebuffFactoryEmptyVer == ver and not selfMoved then return end
        frame.dfDebuffFactoryEmptyVer = nil
    end
















    if frame.dfTestShowImportantDebuff == false then
        if frame.dfNoImportantSrcDb ~= db then
            frame.dfNoImportantDb = setmetatable({ debuffImportantHighlight = false },
                                                 { __index = db })
            frame.dfNoImportantSrcDb = db
        end
        db = frame.dfNoImportantDb
    end

    local h = frame.debuffFactory
    local extraX, extraY, rowPoint = rowPlacement(frame, db, "debuff")
    if not h then
        local filterList = BuildDirectDebuffFilters(db,
            DF.GetClaimedDebuffCategories and DF:GetClaimedDebuffCategories(frame, db), racialSelf)
        filterList = applyDebuffBlacklist(filterList, db)
        frame.dfDebuffRacialSelf = racialSelf
        if filterList and #filterList == 0 then
            frame.dfDebuffFactoryEmptyVer = ver
            return
        end
        h = DF.AuraContainer:Create(frame, DF:BuildAuraRowConfig(db, "debuff", {
            unit = frame.unit,
            filterList = filterList,
            testSeed = frame.dfTestAuraSeed,
            extraOffsetX = extraX, extraOffsetY = extraY, rowPoint = rowPoint,
        }))
        frame.dfDebuffRowExtraX, frame.dfDebuffRowExtraY, frame.dfDebuffRowPoint = extraX, extraY, rowPoint
        frame.debuffFactory = h
        frame.dfDebuffFactoryVersion = ver
        if h then
            frame.debuffFactoryStructSig = rowStructSig(h.config)
            frame.debuffFactoryTuningSig = rowTuningSig(h.config)
        end
    end

    if not h then return end

    local rowAlpha = db.debuffAlpha or 1
    if frame.dfDebuffFactoryAlpha ~= rowAlpha then
        frame.dfDebuffFactoryAlpha = rowAlpha
        h:GetFrame():SetAlpha(rowAlpha)
    end

    if h:GetUnit() ~= frame.unit then
        if DF:DebugActive("AURAROW") then
            DF:Debug("AURAROW", "debuff: retarget %s -> %s%s",
                tostring(h:GetUnit()), tostring(frame.unit),
                InCombatLockdown() and " (in combat)" or "")
        end
        h:SetUnit(frame.unit)
        confirmRetarget(h, "debuff", frame.unit)
    end
    if not frame.dfDebuffFactoryShown then
        frame.dfDebuffFactoryShown = true
        h:SetIntentShown(true)
    end


    local extraMoved = frame.dfAuraRowPlacement ~= nil
        and (frame.dfDebuffRowExtraX ~= extraX or frame.dfDebuffRowExtraY ~= extraY
             or frame.dfDebuffRowPoint ~= rowPoint)
    if frame.dfDebuffFactoryVersion ~= ver or selfMoved or extraMoved then
        frame.dfDebuffFactoryVersion = ver
        frame.dfDebuffRowExtraX, frame.dfDebuffRowExtraY, frame.dfDebuffRowPoint = extraX, extraY, rowPoint
        local filterList = BuildDirectDebuffFilters(db,
            DF.GetClaimedDebuffCategories and DF:GetClaimedDebuffCategories(frame, db), racialSelf)
        filterList = applyDebuffBlacklist(filterList, db)
        frame.dfDebuffRacialSelf = racialSelf
        if filterList and #filterList == 0 then


            h:SetIntentShown(false)
            frame.dfDebuffFactoryShown = false
            frame.dfDebuffFactoryEmptyVer = ver
            return
        end
        local cfg = DF:BuildAuraRowConfig(db, "debuff", {
            unit = frame.unit,
            filterList = filterList,
            testSeed = frame.dfTestAuraSeed,
            extraOffsetX = extraX, extraOffsetY = extraY, rowPoint = rowPoint,
        })


        h:ApplyZOrder(cfg)
        local structSig, tuningSig = rowStructSig(cfg), rowTuningSig(cfg)
        if frame.debuffFactoryStructSig ~= structSig then



            if DF:DebugActive("AURAROW") then
                DF:Debug("AURAROW", "debuff: REBUILD - struct sig %s -> %s",
                    tostring(frame.debuffFactoryStructSig), tostring(structSig))
            end
            local prevStruct, prevTuning = frame.debuffFactoryStructSig, frame.debuffFactoryTuningSig
            frame.debuffFactoryStructSig = structSig
            frame.debuffFactoryTuningSig = tuningSig

            local okRB, errRB = pcall(h.Rebuild, h, cfg, structSig)
            if not okRB then
                frame.debuffFactoryStructSig, frame.debuffFactoryTuningSig = prevStruct, prevTuning
                if DF:DebugActive("AURAROW") then
                    DF:DebugWarn("AURAROW", "debuff: rebuild failed (sig restored for retry): %s", tostring(errRB))
                end
            end
        else
            if frame.debuffFactoryTuningSig ~= tuningSig then
                if DF:DebugActive("AURAROW") then
                    DF:Debug("AURAROW", "debuff: TUNING - tuning sig %s -> %s (struct unchanged)",
                        tostring(frame.debuffFactoryTuningSig), tostring(tuningSig))
                end
                frame.debuffFactoryTuningSig = tuningSig



                h.config.filter = cfg.filter
                h:ApplyTuning(cfg)
            end
            h:ApplyStyle(cfg.style, cfg.layout)
        end
    end
end














function DF:SetPlayerDeadState(dead)
    dead = dead and true or false
    if DF.playerIsDead == dead then return end
    DF.playerIsDead = dead
    if DF:DebugActive("AURAROW") then
        DF:Debug("AURAROW", "player dead state -> %s", tostring(dead))
    end
end














function DF:UseFactoryForDefensive(frame, db)
    return DF.AuraContainer and DF.AuraContainer.IsSupported()
        and BuildDirectDefensiveFilters() ~= nil
        and not DF:FrameInTestScope(frame, "any")
        and not DF:MemTestDisabled("enableDefensive")
end



function DF:FactoryOwnsDefensiveRow(db)
    return (DF.AuraContainer and DF.AuraContainer.IsSupported()
        and BuildDirectDefensiveFilters() ~= nil) or false
end





function DF:BuildDefensiveRowConfig(db, unit)
    local iconSize = db.defensiveIconSize or 24
    local dur
    if db.defensiveIconShowDuration ~= false then

        local colorMode = DF:ResolveDurationColorMode(db.defensiveIconDurationColorByTime)
        local colorSpec = DF:GetDurationColorSpec(colorMode)
        local colorByTime = DF:DurationColorUsesBuckets(colorMode)


        dur = DF.TextStyle:BuildSpec(db, "defensiveIconDuration", {
            baseSize = 10, defaultAnchor = "CENTER", boxW = iconSize, boxH = iconSize,
        })
        dur.show = true
        dur.stableCenter = true
        local defFormat = db.defensiveIconDurationFormat or "NUMBER"
        dur.formatter, dur.textFormat = DF:GetDurationFormatFields(defFormat, nil, colorByTime)
        if colorSpec then dur.color = nil end
        dur.colorCurve, dur.colorProperty = (colorSpec and colorSpec.curve), (colorSpec and colorSpec.property)
        dur.formatKey = defFormat .. DF:GetDurationColorSig(colorMode)


        if db.defensiveIconDurationHideOnPermanent ~= false then dur.zeroText = "" end

        dur.updateInterval = DF:GetAuraDurationUpdateInterval()
    end













    local factoryFilter, defensiveCandidates
    local res = DF.FilterRegistry:ResolveSelection(db.defensiveFilterSelection, false)
    if res.kind == "include" then
        factoryFilter = { "HELPFUL" }
        defensiveCandidates = { includeSpellIDs = res.map }
    elseif res.kind == "exclude" then
        factoryFilter = { "HELPFUL" }
        defensiveCandidates = { excludeSpellIDs = res.map }
    else
        if AuraFilters.BigDefensive then factoryFilter = { "HELPFUL|" .. AuraFilters.BigDefensive }
        elseif AuraFilters.ExternalDefensive then factoryFilter = { "HELPFUL|" .. AuraFilters.ExternalDefensive }
        else

















            factoryFilter = { "HELPFUL" }
            local dflt = DF.PartyDefaults and DF.PartyDefaults.defensiveFilterSelection
            local dres = dflt and DF.FilterRegistry:ResolveSelection(dflt, false)
            if dres and dres.kind == "include" and next(dres.map) then
                defensiveCandidates = { includeSpellIDs = dres.map }


                if DF.DebugActive and DF:DebugActive("AURAROW") then
                    local n = 0
                    for _ in pairs(dres.map) do n = n + 1 end
                    DF:DebugWarn("AURAROW", "defensive: no registry selection and no Blizzard tokens -- fell back to the shipped default preset set (%d ids)", n)
                end
            else


                defensiveCandidates = { includeSpellIDs = {} }
                DF:DebugWarn("AURAROW", "defensive: no selection, no tokens, and the default preset set resolved EMPTY -- rendering nothing (check the FilterRegistry spell DB)")
            end
        end
    end

    return {
        unit     = unit,
        mode     = "row",
        adBorderAnim = true,
        filter   = factoryFilter or BuildDirectDefensiveFilters(),
        candidateFilters = defensiveCandidates,
        max      = db.defensiveBarMax or 4,
        enabled  = true,






        sort     = (function()
            local o = db.defensiveSortOrder
            if o == "DEFAULT" then return nil end
            if o == "TIME" then return { method = "ExpirationOnly" } end
            return { method = "BigDefensive" }
        end)(),


        testPool = "defensives",





        testMax = db.testDefensiveCount or 0,
        tooltips = db.tooltipDefensiveEnabled ~= false,








        frameLevelOffset = db.defensiveIconFrameLevel or 65,
        layout = {
            size     = db.defensiveIconSize or 24,
            scale    = db.defensiveIconScale or 1,
            spacingX = db.defensiveBarSpacing or 2,
            spacingY = db.defensiveBarSpacing or 2,
            anchor   = db.defensiveIconAnchor or "CENTER",
            growth   = db.defensiveBarGrowth or "RIGHT_DOWN",
            wrap     = db.defensiveBarWrap or 5,
            offsetX  = db.defensiveIconX or 0,
            offsetY  = db.defensiveIconY or 0,
            preScaledStep = false,
        },
        style = {
            icon   = { show = true, zoom = true, inset = 0 },
            border = (db.defensiveIconShowBorder ~= false) and { db = db, prefix = "defensiveIcon" } or nil,
            cooldown = { show = not db.defensiveIconHideSwipe, reverse = true, edge = false, numbers = false },
            duration = dur,

            tooltip  = buildTooltipSpec(db, "Defensive"),

            bar      = DF:BuildDurationBarSpec(db, "defensiveDurationBar"),









            stacks = (function()
                local st = DF.TextStyle:BuildSpec(db, "defensiveIconStack", {
                    baseSize = 14, defaultAnchor = "BOTTOMRIGHT",
                    defaultOffsetX = 2, defaultOffsetY = -1,
                    boxW = db.defensiveIconSize or 24, boxH = db.defensiveIconSize or 24,
                })
                st.show = true
                return st
            end)(),
        },
    }
end




function DF:DriveDefensiveFactory(frame, db)
    local h = frame.defensiveFactory
    if not h then
        h = DF.AuraContainer:Create(frame, DF:BuildDefensiveRowConfig(db, frame.unit))
        frame.defensiveFactory = h
        frame.dfDefFactoryVersion = DF.auraLayoutVersion or 0
        if h then
            frame.defensiveFactoryStructSig = rowStructSig(h.config)
            frame.defensiveFactoryTuningSig = rowTuningSig(h.config)
        end
    end

    if not h then return end


    if h:GetUnit() ~= frame.unit then
        if DF:DebugActive("AURAROW") then
            DF:Debug("AURAROW", "defensive: retarget %s -> %s%s",
                tostring(h:GetUnit()), tostring(frame.unit),
                InCombatLockdown() and " (in combat)" or "")
        end
        h:SetUnit(frame.unit)
        confirmRetarget(h, "defensive", frame.unit)
    end
    if not frame.dfDefFactoryShown then
        frame.dfDefFactoryShown = true
        h:SetIntentShown(true)
    end



    local ver = DF.auraLayoutVersion or 0
    if frame.dfDefFactoryVersion ~= ver then
        frame.dfDefFactoryVersion = ver
        local cfg = DF:BuildDefensiveRowConfig(db, frame.unit)


        h:ApplyZOrder(cfg)
        local structSig, tuningSig = rowStructSig(cfg), rowTuningSig(cfg)
        if frame.defensiveFactoryStructSig ~= structSig then



            if DF:DebugActive("AURAROW") then
                DF:Debug("AURAROW", "defensive: REBUILD - struct sig %s -> %s",
                    tostring(frame.defensiveFactoryStructSig), tostring(structSig))
            end
            local prevStruct, prevTuning = frame.defensiveFactoryStructSig, frame.defensiveFactoryTuningSig
            frame.defensiveFactoryStructSig = structSig
            frame.defensiveFactoryTuningSig = tuningSig

            local okRB, errRB = pcall(h.Rebuild, h, cfg, structSig)
            if not okRB then
                frame.defensiveFactoryStructSig, frame.defensiveFactoryTuningSig = prevStruct, prevTuning
                if DF:DebugActive("AURAROW") then
                    DF:DebugWarn("AURAROW", "defensive: rebuild failed (sig restored for retry): %s", tostring(errRB))
                end
            end
        else
            if frame.defensiveFactoryTuningSig ~= tuningSig then
                if DF:DebugActive("AURAROW") then
                    DF:Debug("AURAROW", "defensive: TUNING - tuning sig %s -> %s (struct unchanged)",
                        tostring(frame.defensiveFactoryTuningSig), tostring(tuningSig))
                end
                frame.defensiveFactoryTuningSig = tuningSig
                h.config.filter = cfg.filter
                h:ApplyTuning(cfg)
            end
            h:ApplyStyle(cfg.style, cfg.layout)
        end
    end
end












local MISSING_BADGE_SIZE = 24
local MISSING_BADGE_GAP  = 2






function DF:UseFactoryForMissingBuff(frame, db)
    return DF.AuraContainer and DF.AuraContainer.IsSupported()
        and not DF:FrameInTestScope(frame, "any")
        and not DF:MemTestDisabled("enableMissingBuff")
end


function DF:FactoryOwnsMissingBuff(db)
    return (DF.AuraContainer and DF.AuraContainer.IsSupported()) or false
end












local MISSING_NO_MANA = { WARRIOR = true, ROGUE = true }
local BLESSING_ROLE_KEY = {
    TANK = "missingBuffBlessingTank", HEALER = "missingBuffBlessingHealer", DAMAGER = "missingBuffBlessingDPS",
}
local BLESSING_ROLE_DEFAULT = { TANK = "might", HEALER = "wisdom", DAMAGER = "might" }



local missingKnownCache = {}
local function playerKnowsAny(ids)
    local known = missingKnownCache[ids]
    if known == nil then
        known = false
        local isKnown = IsPlayerSpell or IsSpellKnown
        if isKnown then
            for i = 1, #ids do
                if isKnown(ids[i]) then known = true; break end
            end
        end
        missingKnownCache[ids] = known
    end
    return known
end

local function missingUnitRole(unit)
    local role = DF.GetUnitRole and DF:GetUnitRole(unit)
    if role == "TANK" or role == "HEALER" then return role end
    return "DAMAGER"
end

local function missingUnitPasses(info, unit, db)
    if not (info.manaOnly or info.notTank or info.tankOption) or not unit then return true end
    if info.manaOnly then
        local _, cls = UnitClass(unit)
        if cls and MISSING_NO_MANA[cls] then return false end
    end
    if info.notTank and missingUnitRole(unit) == "TANK" then return false end
    if info.tankOption and db[info.tankOption] then

        if missingUnitRole(unit) ~= "TANK" and IsInGroup and IsInGroup() then return false end
    end
    return true
end






local missingBlessingCells = {}
local function missingBlessingCell(info, unit, db)
    local role = missingUnitRole(unit)
    local pick = db[BLESSING_ROLE_KEY[role]]
    if not info.blessings[pick] then pick = BLESSING_ROLE_DEFAULT[role] end
    local isPaladin = select(2, UnitClass("player")) == "PALADIN"
    if isPaladin and not playerKnowsAny(info.blessings[pick]) then
        if not playerKnowsAny(info.blessings.kings) then return nil end
        pick = "kings"
    end
    local sig = info[2] .. ":" .. pick .. (isPaladin and ":own" or "")
    local cell = missingBlessingCells[sig]
    if not cell then
        cell = { info[1], info[2], info[3], info[4],
            icon = info.blessings[pick][1],
            filter = isPaladin and "HELPFUL|PLAYER" or "HELPFUL",
            sig = sig }
        missingBlessingCells[sig] = cell
    end
    return cell
end





local function missingTrackedBuffs(db, unit)
    local list = {}
    local classKeys
    if db.missingBuffClassDetection then
        local v = DF.ClassToRaidBuff and DF.ClassToRaidBuff[select(2, UnitClass("player"))]
        if not v then return list end
        classKeys = {}
        if type(v) == "table" then
            for i = 1, #v do classKeys[v[i]] = true end
        else
            classKeys[v] = true
        end
    end
    for i = 1, #DF.RaidBuffs do
        local info = DF.RaidBuffs[i]
        local want
        if classKeys then
            want = classKeys[info[2]]
                and (not info.opt or (db[info[2]] and playerKnowsAny(info[1])))
        else
            want = db[info[2]]
        end
        if want and missingUnitPasses(info, unit, db) then
            if info.blessings then info = missingBlessingCell(info, unit, db) end
            if info then list[#list + 1] = info end
        end
    end
    return list
end
DF._missingTrackedBuffs = missingTrackedBuffs




if DF.IS_FOREVER then
    local missingRuleEvents = CreateFrame("Frame")
    missingRuleEvents:RegisterEvent("PLAYER_ROLES_ASSIGNED")
    missingRuleEvents:RegisterEvent("SPELLS_CHANGED")
    local pending = false
    missingRuleEvents:SetScript("OnEvent", function(_, event)
        if event == "SPELLS_CHANGED" then wipe(missingKnownCache) end
        if pending then return end
        pending = true
        C_Timer.After(0.2, function()
            pending = false


            DF.lastMissingBuffUpdate = nil
            if DF.UpdateAllMissingBuffIcons then DF:UpdateAllMissingBuffIcons() end
        end)
    end)
end


local function missingFactorySig(tracked)
    local keys = {}
    for i = 1, #tracked do keys[i] = tracked[i].sig or tracked[i][2] end
    return table.concat(keys, ",")
end




local function buildMissingCellConfig(info, unit, size)
    local ids = type(info[1]) == "table" and info[1] or { info[1] }
    local map = {}
    for i = 1, #ids do map[ids[i]] = true end
    return {
        unit = unit,
        mode = "missing",
        filter = info.filter or "HELPFUL",
        candidateFilters = { includeSpellIDs = map },
        badge = { w = size, h = size },









        frameLevelOffset = 0,
        enabled = true,
    }
end










local function missingAnimSpill(db, badgeSize)
    if db.missingBuffIconShowBorder == false then return 0 end
    local t = db.missingBuffIconBorderAnimationType
    if not t or t == "NONE" then return 0 end
    local inset = db.missingBuffIconBorderAnimationInset or 0
    local offX  = math.abs(db.missingBuffIconBorderAnimationOffsetX or 0)
    local offY  = math.abs(db.missingBuffIconBorderAnimationOffsetY or 0)
    local scale = math.max(1, db.missingBuffIconBorderAnimationScale or 1)





    local host = badgeSize - 2 * inset
    local artOut
    if t == "DF_PROC" then
        artOut = (host * (150 / 42) - badgeSize) / 2
    elseif t == "DF_FLASH" then
        artOut = (host * 2 * 1.4 - badgeSize) / 2
    else
        artOut = math.max(0, -inset) + badgeSize * 0.5 * scale
    end
    local out = math.max(0, artOut) + math.max(offX, offY)
    out = math.min(badgeSize * 5, math.max(0, math.ceil(out)))



    if out > 0 and db.pixelPerfect and DF.PixelPerfect then
        local ss = db.missingBuffIconScale or 1.5
        out = DF:PixelPerfect(out * ss) / ss
    end
    return out
end






local function styleMissingBadge(h, db, frame, info)
    local badge = h.GetBadgeFrame and h:GetBadgeFrame()
    if not badge then return end
    local firstID = info.icon or (type(info[1]) == "table" and info[1][1] or info[1])
    if not badge.dfIcon then
        badge.dfIcon = badge:CreateTexture(nil, "ARTWORK")
        badge.dfIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end
    local iconTex
    if C_Spell and C_Spell.GetSpellTexture then iconTex = C_Spell.GetSpellTexture(firstID)
    elseif GetSpellTexture then iconTex = GetSpellTexture(firstID) end
    badge.dfIcon:SetTexture(iconTex)

    local showBorder = db.missingBuffIconShowBorder ~= false



    local borderSize = db.missingBuffIconBorderSize or 2
    if not badge.dfBorder then
        badge.dfBorder = DF.Border:New(badge, { frameLevelOffset = 0, secretRect = true })
    end
    local spec = DF.Border:BuildSpec(db, "missingBuffIcon", { unit = frame.unit, frame = frame, iconMode = true })
    spec.enabled = showBorder
    spec.size = borderSize
    spec.renderScale = db.missingBuffIconScale or 1.5



    spec.knownWidth = db.missingBuffIconSize or MISSING_BADGE_SIZE
    spec.knownHeight = spec.knownWidth




    local safeAnim = DF.AuraContainer and DF.AuraContainer.SAFE_BORDER_ANIM
    if spec.animation and not (safeAnim and safeAnim[spec.animation.type]) then
        spec.animation = nil
    end
    DF.Border:Apply(badge.dfBorder, spec)

    local artInset = showBorder
        and DF.Border:SnapThickness(borderSize, db.pixelPerfect, spec.renderScale) or 0
    badge.dfIcon:ClearAllPoints()
    badge.dfIcon:SetPoint("TOPLEFT", artInset, -artInset)
    badge.dfIcon:SetPoint("BOTTOMRIGHT", -artInset, artInset)
end






local function missingBadgeSizeFor(db)
    local size = db.missingBuffIconSize or MISSING_BADGE_SIZE
    if db.pixelPerfect and DF.PixelPerfect then
        local ss = db.missingBuffIconScale or 1.5
        size = DF:PixelPerfect(size * ss) / ss
    end
    return size
end



local function missingPitchFor(db, size)
    local gap = MISSING_BADGE_GAP
    if db.pixelPerfect and DF.PixelPerfect then
        local ss = db.missingBuffIconScale or 1.5
        gap = DF:PixelPerfect(gap * ss) / ss
    end
    return size + gap
end




local function layoutMissingStrip(frame, db, strip, cellCount)
    local size = missingBadgeSizeFor(db)



    local w = cellCount * size + math.max(0, cellCount - 1) * (missingPitchFor(db, size) - size)
    strip:SetSize(math.max(w, 1), size)
    strip:SetScale(db.missingBuffIconScale or 1.5)
    local anchor = db.missingBuffIconAnchor or "CENTER"
    strip:ClearAllPoints()
    strip:SetPoint(anchor, frame, anchor, db.missingBuffIconX or 0, db.missingBuffIconY or 0)
    DF:SnapPointToPixelGrid(strip, db.pixelPerfect)







    strip:SetFrameLevel(math.max(0, frame:GetFrameLevel() + (db.missingBuffIconFrameLevel or 60)))
end



























local MissingPack = { pending = {}, units = {}, scratch = {}, scheduled = false, DELAY = 0.25 }
DF._MissingPack = MissingPack




function MissingPack.present(unit, info)
    local api = C_UnitAuras and C_UnitAuras.GetUnitAuraBySpellID
    if type(api) ~= "function" then return nil end
    local ids = info[1]
    local list = type(ids) == "table"
    local ownOnly = info.filter ~= nil and info.filter:find("PLAYER", 1, true) ~= nil
    for i = 1, (list and #ids or 1) do
        local ok, aura = pcall(api, unit, list and ids[i] or ids)
        if not ok or (issecretvalue and issecretvalue(aura)) then return nil end
        if aura ~= nil then
            if type(aura) ~= "table" then return nil end
            if not ownOnly then return true end
            local mine = aura.isFromPlayerOrPlayerPet
            if issecretvalue and issecretvalue(mine) then return nil end
            if mine == nil then
                local src = aura.sourceUnit
                if issecretvalue and issecretvalue(src) then return nil end
                mine = src == "player" or src == "pet"
            end
            if mine then return true end
        end
    end
    return false
end




function MissingPack.scan(unit, tracked)
    local answers, missing = MissingPack.scratch, 0
    for i = 1, #tracked do
        local p = MissingPack.present(unit, tracked[i])
        if p == nil then return nil end
        answers[i] = p
        if not p then missing = missing + 1 end
    end
    return missing, answers
end




function MissingPack.slot(i, present, packed, nextMissing, nextPresent)
    if not packed then return i - 1, nextMissing, nextPresent end
    if present then return nextPresent, nextMissing, nextPresent + 1 end
    return nextMissing, nextMissing + 1, nextPresent
end


function MissingPack.place(frame, db, strip, tracked, cells)
    local n = #tracked
    local m = frame.dfMissingPackedCount
    local packed = m ~= nil and m > 0 and m < n
    local size = missingBadgeSizeFor(db)
    local pitch = missingPitchFor(db, size)
    local spill = missingAnimSpill(db, size)
    local nextMissing, nextPresent = 0, packed and m or 0
    for i = 1, n do
        local h = cells[tracked[i][2]]
        if h then
            local slot
            slot, nextMissing, nextPresent = MissingPack.slot(i, h.dfMissingPresent, packed, nextMissing, nextPresent)
            h:ClearAllPoints()


            h:SetPoint("LEFT", strip, "LEFT", slot * pitch - spill, 0)
        end
    end
    layoutMissingStrip(frame, db, strip, packed and m or n)
end



function MissingPack.reset(frame, db, strip, tracked, cells)
    if frame.dfMissingPackedCount == nil then return end
    frame.dfMissingPackedCount = nil
    if cells then
        for _, h in pairs(cells) do h.dfMissingPresent = nil end
        if strip and tracked then MissingPack.place(frame, db, strip, tracked, cells) end
    end
end

function MissingPack.packFrame(frame)
    local cells, tracked, strip = frame.missingFactory, frame.dfMissingTracked, frame.missingBuffStrip
    if not (cells and tracked and strip) or #tracked < 2 then return end
    if InCombatLockdown() then return end
    if frame.dfIsTestFrame or DF.testMode or DF.raidTestMode
        or (DF.AuraContainer and DF.AuraContainer._testMode) then return end
    local unit = frame.unit
    if not unit or not UnitExists(unit) then return end


    if UnitIsVisible then
        local vis = UnitIsVisible(unit)
        if not vis or (issecretvalue and issecretvalue(vis)) then return end
    end
    local db = DF:GetFrameDB(frame)
    if not (db and db.missingBuffIconEnabled) then return end
    local missing, answers = MissingPack.scan(unit, tracked)
    if not missing then
        if DF:DebugActive("AURAROW") then
            DF:Debug("AURAROW", "missing buff: pack skipped on %s (an aura read was secret or failed)", tostring(unit))
        end
        return
    end
    local changed = frame.dfMissingPackedCount ~= missing
    for i = 1, #tracked do
        local h = cells[tracked[i][2]]
        if h and h.dfMissingPresent ~= answers[i] then
            h.dfMissingPresent = answers[i]
            changed = true
        end
    end
    if not changed then return end
    frame.dfMissingPackedCount = missing
    MissingPack.place(frame, db, strip, tracked, cells)
end

local function missingPackUnitFrame(frame)
    if frame.unit and MissingPack.units[frame.unit] then MissingPack.packFrame(frame) end
end

function MissingPack.flush()
    MissingPack.scheduled = false
    if not InCombatLockdown() then
        for frame in pairs(MissingPack.pending) do MissingPack.packFrame(frame) end
        if next(MissingPack.units) then
            if DF.IteratePartyFrames then DF:IteratePartyFrames(missingPackUnitFrame) end
            if DF.IterateRaidFrames then DF:IterateRaidFrames(missingPackUnitFrame) end
            if DF.IteratePinnedFrames then DF.IteratePinnedFrames(missingPackUnitFrame) end
        end
    end
    wipe(MissingPack.pending)
    wipe(MissingPack.units)
end



function MissingPack.request(frame, unit)
    if InCombatLockdown() then return end
    if frame then MissingPack.pending[frame] = true end
    if unit then MissingPack.units[unit] = true end
    if not MissingPack.scheduled then
        MissingPack.scheduled = true
        C_Timer.After(MissingPack.DELAY, MissingPack.flush)
    end
end

function MissingPack:OnUnitAura(_, unit)
    if unit and not InCombatLockdown() then MissingPack.request(nil, unit) end
end
if DF.RegisterRosterUnitEvent then
    DF:RegisterRosterUnitEvent(MissingPack, "UNIT_AURA", "OnUnitAura")
end



































function DF:RefreshMissingBuffVisibility(frame)
    if not frame then return end
    local strip = frame.missingBuffStrip
    if not strip then return end

    local unit = frame.unit
    local visible
    if DF.AuraContainer and DF.AuraContainer._testMode then





        visible = true
    else






        visible = unit and UnitExists(unit)
            and (not frame.isPinnedFrame or UnitIsPlayer(unit))
            and not UnitIsDeadOrGhost(unit) and UnitIsConnected(unit)
            and not frame.isPetFrame and UnitCanAssist("player", unit)
        if visible then
            local inRange = frame.dfInRange
            if issecretvalue and issecretvalue(inRange) then
                visible = false
            elseif inRange == false then
                visible = false
            end
        end
    end
    visible = visible and true or false
    if frame.dfMissingStripShown ~= visible then
        frame.dfMissingStripShown = visible
        strip:SetShown(visible)
    end
end

function DF:DriveMissingBuffFactory(frame, db)

    local strip = frame.missingBuffStrip
    local cells = frame.missingFactory


    if not db.missingBuffIconEnabled then
        if strip and frame.dfMissingStripShown ~= false then
            strip:Hide()
            frame.dfMissingStripShown = false
        end
        return
    end




    local tracked = missingTrackedBuffs(db, frame.unit)
    if #tracked == 0 then


        if cells then
            for _, h in pairs(cells) do h:Destroy() end
            frame.missingFactory = nil
            frame.missingFactorySig = nil
        end
        frame.dfMissingTracked = nil
        frame.dfMissingPackedCount = nil
        if strip and frame.dfMissingStripShown ~= false then
            strip:Hide()
            frame.dfMissingStripShown = false
        end
        return
    end



    local badgeSize = missingBadgeSizeFor(db)
    local sig = missingFactorySig(tracked)
    if not strip then
        strip = CreateFrame("Frame", nil, frame.contentOverlay or frame)
        frame.missingBuffStrip = strip
        frame.dfMissingStripShown = nil
    end
    if not cells or frame.missingFactorySig ~= sig then


        if DF:DebugActive("AURAROW") then
            DF:Debug("AURAROW", "missing buff: REBUILD cells - sig %s -> %s (%s)",
                tostring(frame.missingFactorySig), tostring(sig),
                cells and "replacing existing" or "first build")
        end
        if cells then
            for _, h in pairs(cells) do h:Destroy() end
        end
        cells = {}
        frame.missingFactory = cells
        frame.missingFactorySig = sig
        frame.dfMissingPackedCount = nil
        frame.dfMissingFactoryVersion = DF.auraLayoutVersion or 0
        local spill = missingAnimSpill(db, badgeSize)



        local pitch = missingPitchFor(db, badgeSize)
        for i = 1, #tracked do
            local info = tracked[i]
            local cellCfg = buildMissingCellConfig(info, frame.unit, badgeSize)
            cellCfg.badge.spill = spill
            local h = DF.AuraContainer:Create(strip, cellCfg)
            if h then
                h:ClearAllPoints()


                h:SetPoint("LEFT", strip, "LEFT", (i - 1) * pitch - spill, 0)
                styleMissingBadge(h, db, frame, info)
                cells[info[2]] = h
            end
        end
        layoutMissingStrip(frame, db, strip, #tracked)
    end


    frame.dfMissingTracked = tracked




    DF:RefreshMissingBuffVisibility(frame)

    local unit = frame.unit



    local trackedByKey
    for key, h in pairs(cells) do
        if h:GetUnit() ~= unit then
            h:SetUnit(unit)
            if not trackedByKey then
                trackedByKey = {}
                for i = 1, #tracked do trackedByKey[tracked[i][2]] = tracked[i] end
            end
            if trackedByKey[key] then styleMissingBadge(h, db, frame, trackedByKey[key]) end
        end
    end


    if trackedByKey then MissingPack.reset(frame, db, strip, tracked, cells) end



    local ver = DF.auraLayoutVersion or 0
    if frame.dfMissingFactoryVersion ~= ver then
        frame.dfMissingFactoryVersion = ver
        local spill = missingAnimSpill(db, badgeSize)
        for i = 1, #tracked do
            local info = tracked[i]
            local h = cells[info[2]]
            if h then
                if h.SetBadgeSize then h:SetBadgeSize(badgeSize, badgeSize) end


                if h.SetBadgeSpill then h:SetBadgeSpill(spill) end
                styleMissingBadge(h, db, frame, info)
            end
        end

        MissingPack.place(frame, db, strip, tracked, cells)
    end



    if #tracked > 1 then MissingPack.request(frame) end
end







local function driveFactoryRowsNow(frame)
    if not frame or not frame.unit then return end
    local db = DF:GetFrameDB(frame)
    if not db then return end
    if db.showBuffs and DF:UseFactoryForBuffs(frame, db) then
        DF:DriveBuffFactory(frame, db)
    end
    if db.showDebuffs and DF:UseFactoryForDebuffs(frame, db) then
        DF:DriveDebuffFactory(frame, db)
    end
    if db.defensiveIconEnabled and DF:UseFactoryForDefensive(frame, db) then
        DF:DriveDefensiveFactory(frame, db)
    end
    if db.missingBuffIconEnabled and DF:UseFactoryForMissingBuff(frame, db) then
        DF:DriveMissingBuffFactory(frame, db)
    end


    if DF.UseFactoryForDispelOverlay and DF:UseFactoryForDispelOverlay(frame, db) then
        DF:DriveDispelOverlayFactory(frame, db)
    end











    local ADF = DF.AuraDesigner and DF.AuraDesigner.Factory
    if DF.IsAuraDesignerEnabled and DF:IsAuraDesignerEnabled(frame)
        and ADF
        and DF.UseFactoryForAD and DF:UseFactoryForAD(frame, db)
        and not (frame.dfADSyncVer == DF.auraLayoutVersion and frame.dfADSyncUnit == frame.unit
            and (not ADF.ADGate or frame.dfADSyncMe == ADF.ADGate.frameIsMe(frame))) then
        DF.AuraDesigner.Factory:SyncFrame(frame)
    end
end

DF.DriveFactoryRowsNow = driveFactoryRowsNow






local factoryRefreshQueued = false
function DF:RefreshFactoryRows()
    if factoryRefreshQueued then return end
    if not (DF.AuraContainer and DF.AuraContainer.IsSupported and DF.AuraContainer.IsSupported()) then return end
    factoryRefreshQueued = true
    C_Timer.After(0, function()
        factoryRefreshQueued = false




        if DF.IteratePartyFrames then DF:IteratePartyFrames(driveFactoryRowsNow) end
        if DF.IterateRaidFrames then DF:IterateRaidFrames(driveFactoryRowsNow) end




        if DF.PinnedFrames and DF.PinnedFrames.ForEachActiveFrame then
            DF.PinnedFrames:ForEachActiveFrame(driveFactoryRowsNow)
        end



        if DF.RefreshPetAuras then DF:RefreshPetAuras() end
    end)
end

function DF:UpdateAuras_Enhanced(frame)
    if not frame or not frame.unit then return end











    local db = DF:GetFrameDB(frame)








    local buffFactoryActive = db.showBuffs and DF:UseFactoryForBuffs(frame, db)
    if frame.buffFactory and not buffFactoryActive then
        frame.buffFactory:SetIntentShown(false)
        frame.dfBuffFactoryShown = false
    end
    local debuffFactoryActive = db.showDebuffs and DF:UseFactoryForDebuffs(frame, db)
    if frame.debuffFactory and not debuffFactoryActive then
        frame.debuffFactory:SetIntentShown(false)
        frame.dfDebuffFactoryShown = false
    end


    local missingFactoryActive = db.missingBuffIconEnabled and DF:UseFactoryForMissingBuff(frame, db)
    if frame.missingBuffStrip and not missingFactoryActive and frame.dfMissingStripShown then
        frame.missingBuffStrip:Hide()
        frame.dfMissingStripShown = false
    end


    local adEnabled = DF:IsAuraDesignerEnabled(frame)
    if adEnabled then



        if DF.AuraDesigner and DF.AuraDesigner.Factory and DF:UseFactoryForAD(frame, db) then
            DF.AuraDesigner.Factory:SyncFrame(frame)
        end

    end




    if (not adEnabled or db.showBuffs) and buffFactoryActive then
        DF:DriveBuffFactory(frame, db)
    end


    if debuffFactoryActive then
        DF:DriveDebuffFactory(frame, db)
    end
end





local OriginalUpdateAuras = nil
local enhancedAurasInitialized = false

local function InitializeEnhancedAuras()
    if enhancedAurasInitialized then return end


    if DF.UpdateAuras and not OriginalUpdateAuras then
        OriginalUpdateAuras = DF.UpdateAuras
        DF.UpdateAuras = DF.UpdateAuras_Enhanced
    elseif not DF.UpdateAuras then

        DF.UpdateAuras = DF.UpdateAuras_Enhanced
    end

    enhancedAurasInitialized = true

end







InitializeEnhancedAuras()





local auraInitFrame = CreateFrame("Frame")
auraInitFrame:RegisterEvent("ADDON_LOADED")
auraInitFrame:SetScript("OnEvent", function(self, event, arg1)
    if arg1 == "DandersFrames" then

        if DF.UpdateAuras ~= DF.UpdateAuras_Enhanced then
            if DF.UpdateAuras then
                OriginalUpdateAuras = DF.UpdateAuras
            end
            DF.UpdateAuras = DF.UpdateAuras_Enhanced
        end
        self:UnregisterEvent("ADDON_LOADED")
    end
end)









local blizzardHooksInstalled = false


local strippedFrames = {}


local reparentedFrames = {}





local dfHiddenFrames = {}


local blizzardHiddenParent = CreateFrame("Frame")
blizzardHiddenParent:Hide()










local function StripUnitFrameEvents(frame, fullDisable)
    if not frame then return end
    local unit = frame.unit
    if unit then
        pcall(function()
            frame:UnregisterAllEvents()
            if not fullDisable then

                frame:RegisterUnitEvent("UNIT_AURA", unit)

                frame:RegisterEvent("PLAYER_REGEN_ENABLED")
                frame:RegisterEvent("PLAYER_REGEN_DISABLED")
            end
        end)
        strippedFrames[frame] = true
    end
end


local function ReparentToHidden(frame)
    if not frame then return end
    if InCombatLockdown() then return end
    pcall(function()
        if frame.GetParent then
            reparentedFrames[frame] = frame:GetParent()
        end
        frame:SetParent(blizzardHiddenParent)
        frame:Hide()
    end)
end


local function RestoreParent(frame)
    if not frame then return end
    if InCombatLockdown() then return end
    local originalParent = reparentedFrames[frame]
    if originalParent then
        pcall(function()
            frame:SetParent(originalParent)
        end)
        reparentedFrames[frame] = nil
    end
end









DF.BlizzardHide = DF.BlizzardHide or {}
DF.BlizzardHide.StripEvents = StripUnitFrameEvents
DF.BlizzardHide.Reparent = ReparentToHidden
DF.BlizzardHide.Restore = RestoreParent


local function RestoreUnitFrameEvents(frame)
    if not frame then return end
    if not strippedFrames[frame] then return end


    RestoreParent(frame)

    pcall(function()

        if CompactUnitFrame_UpdateUnitEvents then
            CompactUnitFrame_UpdateUnitEvents(frame)
        end
    end)
    strippedFrames[frame] = nil
end


local function InstallBlizzardHooks()
    if blizzardHooksInstalled then return end
    

    if CompactUnitFrame_UpdateUnitEvents then
        hooksecurefunc("CompactUnitFrame_UpdateUnitEvents", function(frame)

            local raidDb = DF:GetRaidDB()
            local partyDb = DF:GetDB()
            local shouldStrip = false
            
            if frame.unit then
                if frame.unit:match("^raid") and raidDb.hideBlizzardRaidFrames then
                    shouldStrip = true
                elseif frame.unit:match("^party") and partyDb.hideBlizzardPartyFrames then
                    shouldStrip = true
                elseif frame.unit == "player" and partyDb.hideBlizzardPartyFrames then
                    shouldStrip = true
                end
            end
            
            if shouldStrip then

                local isDirectMode = false
                if frame.unit then
                    if frame.unit:match("^raid") then
                        isDirectMode = true
                    else
                        isDirectMode = true
                    end
                end
                StripUnitFrameEvents(frame, isDirectMode)
            end
        end)
    end



    local function ShouldHideSideMenu()

        if not IsInGroup() and not IsInRaid() then return true end
        local raidDb = DF:GetRaidDB()
        local partyDb = DF:GetDB()
        if not raidDb or not partyDb then return false end
        if IsInRaid() then
            return raidDb.hideBlizzardRaidFrames and not raidDb.showBlizzardSideMenu
        else
            return partyDb.hideBlizzardPartyFrames and not partyDb.showBlizzardSideMenu
        end
    end

    local function ForceHideSideMenuFrame(frame)
        if not frame then return end

        dfHiddenFrames[frame] = true
        pcall(function()
            if not InCombatLockdown() then
                frame:Hide()
            else
                frame:SetAlpha(0)
            end
        end)
    end

    if CompactRaidFrameManager then
        hooksecurefunc(CompactRaidFrameManager, "Show", function()
            if ShouldHideSideMenu() then
                ForceHideSideMenuFrame(CompactRaidFrameManager)
            end
        end)
        if CompactRaidFrameManager.displayFrame then
            hooksecurefunc(CompactRaidFrameManager.displayFrame, "Show", function()
                if ShouldHideSideMenu() then
                    ForceHideSideMenuFrame(CompactRaidFrameManager.displayFrame)
                end
            end)
        end
    end

    blizzardHooksInstalled = true
end

function DF:UpdateBlizzardFrameVisibility()
    local partyDb = DF:GetDB()
    local raidDb = DF:GetRaidDB()


    local hidePartyFrames = partyDb.hideBlizzardPartyFrames
    local hideRaidFrames = raidDb.hideBlizzardRaidFrames







    local partyDirectMode = true
    local raidDirectMode = true


    local showSideMenu
    if not IsInGroup() and not IsInRaid() then
        showSideMenu = false
    elseif IsInRaid() then
        showSideMenu = raidDb.showBlizzardSideMenu
    else
        showSideMenu = partyDb.showBlizzardSideMenu
    end
    

    if hidePartyFrames or hideRaidFrames then
        InstallBlizzardHooks()
    end
    


    local function SafeHideFrame(frame, hide)
        if not frame or not frame.SetAlpha then return end
        if hide then
            dfHiddenFrames[frame] = true
            pcall(frame.SetAlpha, frame, 0)
        elseif dfHiddenFrames[frame] then
            dfHiddenFrames[frame] = nil
            pcall(frame.SetAlpha, frame, 1)
        end
    end

    local function SafeScaleContainer(frame, hide)
        if not frame then return end
        if InCombatLockdown() then return end
        if hide then
            dfHiddenFrames[frame] = true
            pcall(function()
                frame:SetAlpha(0)
                frame:SetScale(0.001)
            end)
        elseif dfHiddenFrames[frame] then
            dfHiddenFrames[frame] = nil
            pcall(function()
                frame:SetAlpha(1)


                local restored = frame == PartyFrame and frame.UpdateSystemSettingFrameSize
                    and pcall(frame.UpdateSystemSettingFrameSize, frame)
                if not restored then
                    frame:SetScale(1)
                end
            end)
        end
    end
    
    local function HideSelectionHighlights(frame)
        if not frame then return end
        pcall(function()
            if frame.selectionHighlight and frame.selectionHighlight.SetShown then
                frame.selectionHighlight:SetShown(false)
            end
            if frame.selectionIndicator and frame.selectionIndicator.SetShown then
                frame.selectionIndicator:SetShown(false)
            end
        end)
    end
    

    SafeScaleContainer(CompactRaidFrameContainer, hideRaidFrames)
    

    if CompactPartyFrame then

        SafeHideFrame(CompactPartyFrame, hidePartyFrames)
        SafeHideFrame(CompactPartyFrame.borderFrame, hidePartyFrames)
        if hidePartyFrames then
            HideSelectionHighlights(CompactPartyFrame)
        end
    end
    

    if hidePartyFrames and partyDirectMode then

        ReparentToHidden(PartyFrame)
    else
        RestoreParent(PartyFrame)
        SafeScaleContainer(PartyFrame, hidePartyFrames)
    end


    for i = 1, 4 do
        local frame = _G["PartyMemberFrame" .. i]
        if frame then
            if hidePartyFrames and partyDirectMode then
                ReparentToHidden(frame)
            else
                RestoreParent(frame)
                SafeHideFrame(frame, hidePartyFrames)
                SafeHideFrame(_G["PartyMemberFrame" .. i .. "PetFrame"], hidePartyFrames)
                SafeHideFrame(_G["PartyMemberFrame" .. i .. "BuffFrame"], hidePartyFrames)
                SafeHideFrame(_G["PartyMemberFrame" .. i .. "DebuffFrame"], hidePartyFrames)
            end
        end
    end


    for i = 1, 5 do
        local frame = _G["CompactPartyFrameMember" .. i]
        if frame then
            if hidePartyFrames then
                SafeHideFrame(frame, true)
                HideSelectionHighlights(frame)
                StripUnitFrameEvents(frame, partyDirectMode)
            else

                RestoreUnitFrameEvents(frame)
            end
        end
    end
    

    for i = 1, 40 do
        local frame = _G["CompactRaidFrame" .. i]
        if frame then
            SafeHideFrame(frame, hideRaidFrames)
            if hideRaidFrames then
                HideSelectionHighlights(frame)
                StripUnitFrameEvents(frame, raidDirectMode)
            else

                RestoreUnitFrameEvents(frame)
            end
        end
    end

    for group = 1, 8 do
        for member = 1, 5 do
            local frame = _G["CompactRaidGroup" .. group .. "Member" .. member]
            if frame then
                SafeHideFrame(frame, hideRaidFrames)
                if hideRaidFrames then
                    HideSelectionHighlights(frame)
                    StripUnitFrameEvents(frame, raidDirectMode)
                else

                    RestoreUnitFrameEvents(frame)
                end
            end
        end

        local groupFrame = _G["CompactRaidGroup" .. group]
        SafeHideFrame(groupFrame, hideRaidFrames)
    end
    







    local function ForceHideShow(frame, hide)
        if not frame then return end
        local inCombat = InCombatLockdown()
        if hide then
            dfHiddenFrames[frame] = true
            pcall(function()
                if inCombat then
                    frame:SetAlpha(0)
                else
                    frame:Hide()
                end
            end)
        elseif dfHiddenFrames[frame] then
            pcall(function()
                frame:SetAlpha(1)
                if not inCombat then frame:Show() end
            end)


            if not inCombat then dfHiddenFrames[frame] = nil end
        end
    end


    if CompactRaidFrameManager then
        local sideMenuVisible = showSideMenu or not hideRaidFrames

        SafeHideFrame(CompactRaidFrameManager.container, hideRaidFrames)
        SafeHideFrame(CompactRaidFrameManager.toggleButton, hideRaidFrames)



        ForceHideShow(CompactRaidFrameManager.displayFrame, not sideMenuVisible)


        ForceHideShow(CompactRaidFrameManager, not sideMenuVisible)
    end


    local partySideMenuVisible = showSideMenu or not hidePartyFrames

    if CompactPartyFrame then
        SafeHideFrame(CompactPartyFrame.title, not partySideMenuVisible)
        ForceHideShow(CompactPartyFrame.dropdown, not partySideMenuVisible)
        ForceHideShow(CompactPartyFrame.menuButton, not partySideMenuVisible)
    end

    if PartyFrame then
        ForceHideShow(PartyFrame.DropdownButton, not partySideMenuVisible)
        SafeHideFrame(PartyFrame.PartyMemberFrameDropDown, not partySideMenuVisible)
    end

    if EditModeManagerFrame and EditModeManagerFrame.PartyFramesSidePanel then
        ForceHideShow(EditModeManagerFrame.PartyFramesSidePanel, not partySideMenuVisible)
    end
end















function DF:HardDisableBlizzardFrames()
    if DF.blizzardHardDisabled then return true end
    if InCombatLockdown() then return false end

    local partyDb = DF.GetDB and DF:GetDB()
    local raidDb  = DF.GetRaidDB and DF:GetRaidDB()
    if not (partyDb and raidDb) then return false end

    local hideParty = partyDb.hideBlizzardPartyFrames
    local hideRaid  = raidDb.hideBlizzardRaidFrames


    if not (hideParty or hideRaid)
        or raidDb.showBlizzardSideMenu or partyDb.showBlizzardSideMenu then
        DF.blizzardHardDisabled = true
        return true
    end

    pcall(function()




        if hideParty and hideRaid then
            UIParent:UnregisterEvent("GROUP_ROSTER_UPDATE")
        end

        if hideRaid then





            local keepContainer = partyDb.pingIconEnabled or raidDb.pingIconEnabled
            if CompactRaidFrameContainer and not keepContainer then
                CompactRaidFrameContainer:UnregisterAllEvents()

                DF.blizzardContainerKilled = true
            end
            if CompactRaidFrameManager then
                CompactRaidFrameManager:UnregisterAllEvents()
                CompactRaidFrameManager:SetParent(blizzardHiddenParent)
            end
            if CompactRaidFrameManager_SetSetting then
                CompactRaidFrameManager_SetSetting("IsShown", "0")
            end
        end

        if hideParty and CompactPartyFrame then
            CompactPartyFrame:UnregisterAllEvents()
        end
    end)

    DF.blizzardHardDisabled = true
    return true
end


local blizzFrameEventHandler = CreateFrame("Frame")
blizzFrameEventHandler:RegisterEvent("PLAYER_ENTERING_WORLD")
blizzFrameEventHandler:RegisterEvent("GROUP_ROSTER_UPDATE")
blizzFrameEventHandler:RegisterEvent("PLAYER_REGEN_ENABLED")
blizzFrameEventHandler:RegisterEvent("PLAYER_TARGET_CHANGED")
blizzFrameEventHandler:RegisterEvent("RAID_ROSTER_UPDATE")
blizzFrameEventHandler:RegisterEvent("PARTY_MEMBER_ENABLE")
blizzFrameEventHandler:RegisterEvent("PARTY_MEMBER_DISABLE")



local blizzVisibilityPending = false

blizzFrameEventHandler:SetScript("OnEvent", function(self, event)



    if DF.HardDisableBlizzardFrames then DF:HardDisableBlizzardFrames() end

    if event == "GROUP_ROSTER_UPDATE" then
        if DF.RosterDebugEvent then DF:RosterDebugEvent("Auras.lua(visibility):GROUP_ROSTER_UPDATE") end
    end


    if not blizzVisibilityPending then
        blizzVisibilityPending = true
        C_Timer.After(0.3, function()
            blizzVisibilityPending = false
            if DF.UpdateBlizzardFrameVisibility then
                DF:UpdateBlizzardFrameVisibility()
            end
        end)
    end
    

    if event == "PLAYER_TARGET_CHANGED" then
        local db = DF.GetDB and DF:GetDB()
        local raidDb = DF.GetRaidDB and DF:GetRaidDB()
        local hideParty = db and db.hideBlizzardPartyFrames
        local hideRaid = raidDb and raidDb.hideBlizzardRaidFrames
        
        if hideParty or hideRaid then

            local function HideSelectionHighlight(frame)
                if frame then
                    if frame.selectionHighlight and frame.selectionHighlight.SetShown then
                        frame.selectionHighlight:SetShown(false)
                    end
                    if frame.selectionIndicator and frame.selectionIndicator.SetShown then
                        frame.selectionIndicator:SetShown(false)
                    end
                end
            end
            
            if hideParty then
                for i = 1, 5 do
                    HideSelectionHighlight(_G["CompactPartyFrameMember" .. i])
                end
            end
            if hideRaid then
                for i = 1, 40 do
                    HideSelectionHighlight(_G["CompactRaidFrame" .. i])
                end
                for group = 1, 8 do
                    for member = 1, 5 do
                        HideSelectionHighlight(_G["CompactRaidGroup" .. group .. "Member" .. member])
                    end
                end
            end
        end
    end
end)


if CompactUnitFrame_UpdateSelectionHighlight then
    hooksecurefunc("CompactUnitFrame_UpdateSelectionHighlight", function(frame)
        local db = DF.GetDB and DF:GetDB()
        local raidDb = DF.GetRaidDB and DF:GetRaidDB()
        

        local unit = frame.unit or frame.displayedUnit
        if unit then
            local isParty = unit:match("^party") or unit == "player"
            local isRaid = unit:match("^raid")
            
            local shouldHide = false
            if isParty and db and db.hideBlizzardPartyFrames then
                shouldHide = true
            elseif isRaid and raidDb and raidDb.hideBlizzardRaidFrames then
                shouldHide = true
            end
            
            if shouldHide and frame.selectionHighlight and frame.selectionHighlight.SetShown then
                frame.selectionHighlight:SetShown(false)
            end
        end
    end)
end














local FILTER_CATALOGUE = {
    { key = "Raid",              where = "debuff row (Raid toggle)" },
    { key = "RaidInCombat",      where = "unexposed" },
    { key = "Cancelable",        where = "unexposed" },
    { key = "BigDefensive",      where = "defensive bar + buff dedup" },
    { key = "ExternalDefensive", where = "unexposed" },
    { key = "Important",         where = "unexposed" },
    { key = "CrowdControl",      where = "debuff row (Crowd Control toggle)" },
    { key = "Dispellable",       where = "debuff row (Dispellable, ANY mode)" },
}



local function pr(o, fmt, ...)
    o:Line(select("#", ...) > 0 and format(fmt, ...) or fmt)
end

















local function groupFrameCount(h, key)
    local c = h.backend and h.backend.container
    if not c or not c.GetAuraGroupFrameCount then return nil end
    local ok, n = pcall(c.GetAuraGroupFrameCount, c, key)
    if not ok then return nil end
    if issecretvalue and issecretvalue(n) then return "secret" end
    return n
end

local function dumpRow(o, label, h)
    if not h then
        o:Section(label)
        o:Line("not built", "NEUTRAL")
        return
    end




    if type(h) ~= "table" or type(h.GetUnit) ~= "function" then
        o:Section(label)

        o:Line(format("present but not a container handle (%s)", type(h)), "BAD")
        return
    end
    local cfg = h.config or {}


    local sort = cfg.sort
    o:Section(label)
    o:Line(format("unit=%s shown=%s max=%s sort=%s/%s",
        tostring(h:GetUnit()),
        tostring(h:GetFrame() and h:GetFrame():IsShown()),
        tostring(cfg.max),
        tostring(sort and sort.method or "default"),
        tostring(sort and sort.direction or "Normal")))










    o:Line(format("player: dead=%s  (RAID token and harmful spell-ID filters both move with this)",
        tostring(DF.playerIsDead)))

    local filter = cfg.filter
    if type(filter) == "string" then
        local n = groupFrameCount(h, "df1")
        pr(o, "group 1: %s   pool=%s", filter, tostring(n))
        if type(n) == "number" and n > 10 then
            o:Line(format("    pool %d > 10: this group once held more than 10 auras at"
                .. " once (session high-water mark — survives any heal)", n), "BAD")
        end
        return
    elseif type(filter) ~= "table" then
        pr(o, "filter: %s (unexpected type)", tostring(filter))
        return
    end

    local flooded = 0
    for i, f in ipairs(filter) do
        local str, key, cf
        if type(f) == "string" then str = f
        elseif type(f) == "table" then str, key, cf = f.filter, f.key, f.candidateFilters end





        local pool = groupFrameCount(h, key or ("df" .. i))
        local over = type(pool) == "number" and pool > 10
        if over then flooded = flooded + 1 end
        pr(o, "group %d%s: %s   pool=%s%s", i, key and (" [" .. tostring(key) .. "]") or "",
            tostring(str), tostring(pool), over and "  << GREW PAST THE BATCH" or "")
        if cf then
            for _, ck in ipairs({ "isBossAura", "isRoleAura", "isBossOrRoleAura", "isPriorityAura",
                                  "isStealable", "canApplyAura", "isFromPlayerOrPlayerPet", "maxDuration" }) do
                if cf[ck] ~= nil then pr(o, "    %s = %s", ck, tostring(cf[ck])) end
            end
            for _, mk in ipairs({ "includeSpellIDs", "excludeSpellIDs", "includeDispelTypes", "excludeDispelTypes" }) do
                local m = cf[mk]
                if m then
                    local n = 0
                    for _ in pairs(m) do n = n + 1 end
                    pr(o, "    %s = %d entr%s", mk, n, n == 1 and "y" or "ies")
                end
            end
        end
    end




    if flooded > 0 then
        o:Line(format("%d group%s grew past the 10-frame batch: more than 10 auras sat in"
            .. " one group at once at some point this session (latched even if since healed)",
            flooded, flooded == 1 and "" or "s"), "BAD")
    else
        o:Line(format("pools at batch size across %d group%s — no group has ever exceeded"
            .. " 10 simultaneous auras this session (visible counts are not readable;"
            .. " pool growth is the only engine-side overflow signal)",
            #filter, #filter == 1 and "" or "s"))
    end
end

DF:RegisterDebugSlash("DFAURAS", "Aura pipeline dump — filters, groups, dedup (add a unit token)", false, "/dfauras")















local WATCH_INTERVAL = 1
local WATCH_ROWS = {
    { "debuff",    "debuffFactory"    },
    { "buff",      "buffFactory"      },
    { "defensive", "defensiveFactory" },
}









local poolBaseline = setmetatable({}, { __mode = "k" })



local function checkFrameOverflow(frame)
    if not frame or not frame.unit then return end
    for i = 1, #WATCH_ROWS do
        local label, field = WATCH_ROWS[i][1], WATCH_ROWS[i][2]
        local h = frame[field]
        if type(h) == "table" and type(h.GetUnit) == "function" and h.config then
            local filter = h.config.filter
            if type(filter) == "table" then
                local base = poolBaseline[h]
                if not base then base = {}; poolBaseline[h] = base end
                for gi, f in ipairs(filter) do
                    local key = (type(f) == "table" and f.key) or ("df" .. gi)
                    local n = groupFrameCount(h, key)
                    if type(n) == "number" and n > 0 then
                        if base[key] == nil then

                            base[key] = n
                        elseif n > base[key] then
                            local prev = base[key]
                            base[key] = n













                            local okA, canAssist = pcall(UnitCanAssist, "player", frame.unit)
                            if not okA or (issecretvalue and issecretvalue(canAssist)) then canAssist = "?" end
                            local inRange = frame.dfInRange
                            if issecretvalue and issecretvalue(inRange) then inRange = "secret" end
                            if DF:DebugActive("AURAROW") then
                                DF:DebugWarn("AURAROW",
                                    "POOL GREW %s %s row group %s: %d -> %d — more than %d auras sat in"
                                    .. " this one group at once (latched even if since healed)"
                                    .. " | playerDead=%s combat=%s | unitDead=%s canAssist=%s inRange=%s",
                                    tostring(frame.unit), label, tostring(key), prev, n, prev,
                                    tostring(DF.playerIsDead), tostring(DF.playerInCombat),
                                    tostring(UnitIsDeadOrGhost(frame.unit)), tostring(canAssist),
                                    tostring(inRange))
                            end
                        end
                    end
                end
            end
        end
    end
end


function DF:ScanAuraRowOverflow()
    if DF.IterateAllFrames then DF:IterateAllFrames(checkFrameOverflow) end
    if DF.IteratePinnedFrames then DF.IteratePinnedFrames(checkFrameOverflow) end
end




C_Timer.NewTicker(WATCH_INTERVAL, function()
    if not DF.DebugActive or not DF:DebugActive("AURAROW") then return end




    if DF.AuraContainer and DF.AuraContainer._testMode then return end
    if DF.testMode or DF.raidTestMode then return end
    DF:ScanAuraRowOverflow()
end)

SlashCmdList["DFAURAS"] = function(msg)
    local unit = (msg or ""):lower():trim()
    if unit == "" then unit = "player" end




    local o = DF:Out("Aura Pipeline", "unit " .. unit)



    local AC = DF.AuraContainer
    o:Section("Container")
    o:Line(format("supported=%s spellFilter=%s sort=%s  (toc %s)",
        tostring(AC and AC.IsSupported and AC.IsSupported()),
        tostring(AC and AC.HasSpellFilter and AC.HasSpellFilter()),
        tostring(AC and AC.HasSort and AC.HasSort()),
        tostring(select(4, GetBuildInfo()))))












    local target
    if unit == "last" then
        target = DF._lastHoverFrame
        if not target then
            o:Line("No DF frame has been hovered yet — put the mouse over the frame you "
                .. "want, then run this again.", "WARN")
            o:Siblings("auras")
            return
        end
        unit = target.unit or "?"
        o:Line("Using the last hovered frame — unit " .. tostring(unit), "NEUTRAL")
    end
    if not target and DF.IterateAllFrames then
        DF:IterateAllFrames(function(f)
            if not target and f.unit == unit then target = f end
        end)
        if not target then
            DF:IterateAllFrames(function(f)
                if not target and f.unit then
                    local ok, same = pcall(UnitIsUnit, f.unit, unit)
                    if ok and same then target = f end
                end
            end)
        end
    end
    if not target then



        o:Line("No DF party/raid/arena frame is currently driving that unit.", "WARN")
        o:Line("Try `last` (the frame you most recently hovered), target, player, a raid1..40 token, or a player name.", "NEUTRAL")
        o:Siblings("auras")
        return
    end



    local db = DF:GetFrameDB(target)
    dumpRow(o, "Buff row",      target.buffFactory)
    dumpRow(o, "Debuff row",    target.debuffFactory)
    dumpRow(o, "Defensive bar", target.defensiveFactory)



    local cells = target.missingFactory
    if type(cells) ~= "table" then
        o:Section("Missing buff")
        o:Line("not built", "NEUTRAL")
    else


        local keys = {}
        for k in pairs(cells) do keys[#keys + 1] = k end
        if #keys == 0 then
            o:Section("Missing buff")
            o:Line("built, no cells", "NEUTRAL")
        else
            table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
            o:Section("Missing buff", #keys .. " cell(s)")
            for _, k in ipairs(keys) do
                dumpRow(o, "cell " .. tostring(k), cells[k])
            end
        end
    end



    o:Section("Dedup")
    pr(o, "buff  -> defensive bar: %s", tostring(db and db.buffDeduplicateDefensives))
    pr(o, "debuff -> AD groups:    %s", tostring(db and db.debuffDeduplicateDesigner ~= false))
    if DF.GetClaimedDebuffCategories and db then
        local claimed = DF:GetClaimedDebuffCategories(target, db)
        if claimed and next(claimed) then
            local keys = {}
            for k, v in pairs(claimed) do if v then keys[#keys + 1] = k end end
            table.sort(keys)
            pr(o, "AD claims: %s", table.concat(keys, ", "))
        else
            pr(o, "AD claims: none")
        end
    end
    pr(o, "debuff mode: %s", (db and db.directDebuffShowAll) and "SHOW ALL" or "categories")


    o:Section("Blizzard filter catalogue")
    for _, e in ipairs(FILTER_CATALOGUE) do
        local tok = AuraFilters and AuraFilters[e.key]
        pr(o, "%-18s %s  %s", e.key, tok and "present" or "ABSENT ", e.where)
    end
    pr(o, "(the buff row exposes none of these — its string is only HELPFUL or HELPFUL|PLAYER)")

    o:Siblings("auras")
end

