local addonName, DF = ...









local pairs, ipairs, type, next = pairs, ipairs, type, next
local format = string.format
local tsort = table.sort

DF.FilterRegistry = DF.FilterRegistry or {}
local R = DF.FilterRegistry






R.MAX_SPELL_ID = 2147483647




function R:FormatSpellID(id)
    id = tonumber(id)
    if not id then return "?" end
    if id % 1 == 0 and id >= -2147483648 and id <= R.MAX_SPELL_ID then
        return format("%d", id)
    end
    return format("%.0f", id)
end








local function StoreKey()
    return DF.IS_FOREVER and "auraFiltersForever" or "auraFilters"
end



function R:GetStore()
    local g = DF:GetGlobalDB()
    local key = StoreKey()
    if not g[key] then
        g[key] = { nextFilterID = 1, customFilters = {} }
    end
    g[key].customFilters = g[key].customFilters or {}
    g[key].nextFilterID = g[key].nextFilterID or 1
    return g[key]
end




local EMPTY_STORE = { nextFilterID = 1, customFilters = {} }
function R:ReadStore()
    local g = DF.GetGlobalDB and DF:GetGlobalDB()
    local s = g and g[StoreKey()]
    if not s or type(s.customFilters) ~= "table" then return EMPTY_STORE end
    return s
end




function R:GetCustomFilter(id)
    local f = self:ReadStore().customFilters[id]
    if f then




        f.spells = f.spells or {}
        f.rawIDs = f.rawIDs or {}













        if R.ByID and next(R.ByID) then
            local promoted
            for rid in pairs(f.rawIDs) do
                local rec = R.ByID[rid]
                if rec then
                    promoted = promoted or {}
                    promoted[rid] = rec.id
                end
            end
            if promoted then
                for rid, canonical in pairs(promoted) do
                    f.rawIDs[rid] = nil
                    f.spells[canonical] = true
                end
            end
        end
    end
    return f
end

function R:CreateCustomFilter(name)
    local store = self:GetStore()
    local id = "cf" .. store.nextFilterID
    store.nextFilterID = store.nextFilterID + 1
    store.customFilters[id] = { name = name, spells = {}, rawIDs = {} }
    return id
end

function R:DeleteCustomFilter(id)
    self:GetStore().customFilters[id] = nil
end

function R:RenameCustomFilter(id, name)
    local f = self:GetCustomFilter(id)
    if f then f.name = name end
end









function R:ResolveFilterContent(ref)
    local spells, rawIDs = {}, {}
    local src = self:GetCustomFilter(ref)
    if src then
        for sid in pairs(src.spells) do spells[sid] = true end
        for rid in pairs(src.rawIDs) do rawIDs[rid] = true end
        return spells, rawIDs
    end
    if R.ByCategory[ref] then
        for _, rec in ipairs(R.ByCategory[ref]) do
            if self:IsSpellEnabled(ref, rec) then spells[rec.id] = true end
        end
        return spells, rawIDs
    end
    return nil
end


function R:DuplicateFilter(srcRef, name)
    local id = self:CreateCustomFilter(name)
    local dst = self:GetCustomFilter(id)
    local spells, rawIDs = self:ResolveFilterContent(srcRef)
    if spells then
        dst.spells, dst.rawIDs = spells, rawIDs
    end
    return id
end





















function R:IsCustomSpellEnabled(cfId, spellID)
    local f = self:GetCustomFilter(cfId)
    return not (f and f.disabled and f.disabled[spellID])
end

function R:SetCustomSpellEnabled(cfId, spellID, enabled)
    local f = self:GetCustomFilter(cfId)
    if not f then return end
    if enabled then
        if f.disabled then
            f.disabled[spellID] = nil
            if not next(f.disabled) then f.disabled = nil end
        end
    else
        f.disabled = f.disabled or {}
        f.disabled[spellID] = true
    end
end







function R:CustomFilterCounts(cfId)
    local f = self:GetCustomFilter(cfId)
    if not f then return 0, 0 end
    local on, total = 0, 0
    for sid in pairs(f.spells) do
        total = total + 1
        if self:IsCustomSpellEnabled(cfId, sid) then on = on + 1 end
    end
    for rid in pairs(f.rawIDs) do
        total = total + 1
        if self:IsCustomSpellEnabled(cfId, rid) then on = on + 1 end
    end
    return on, total
end



function R:IsCuratedFilterModified(cfId)
    local f = self:GetCustomFilter(cfId)
    return (f and f.disabled and next(f.disabled)) and true or false
end


function R:IsCuratedFilter(cfId)
    local f = self:GetCustomFilter(cfId)
    return (f and type(f.dfDefaults) == "table") and true or false
end



function R:SetCuratedDefaults(cfId, spellIDs)
    local f = self:GetCustomFilter(cfId)
    if not f then return end
    local d = {}
    for _, sid in ipairs(spellIDs or {}) do
        sid = tonumber(sid)
        if sid then d[sid] = true end
    end
    f.dfDefaults = next(d) and d or nil
end





function R:ResetCuratedFilter(cfId)
    local f = self:GetCustomFilter(cfId)
    if not (f and type(f.dfDefaults) == "table") then return false end
    f.disabled = nil
    for sid in pairs(f.dfDefaults) do


        self:AddSpellToCustom(cfId, sid)
    end
    return true
end


function R:AddSpellToCustom(id, spellID)
    local f = self:GetCustomFilter(id)
    if not f then return end
    spellID = tonumber(spellID)
    if not spellID then return end
    local rec = R.ByID[spellID]
    if rec then
        if f.spells[rec.id] then return "exists" end
        f.spells[rec.id] = true
        return "spell"
    end
    if f.rawIDs[spellID] then return "exists" end
    f.rawIDs[spellID] = true
    return "raw"
end

function R:RemoveSpellFromCustom(id, spellID)
    local f = self:GetCustomFilter(id)
    if not f then return end
    f.spells[spellID] = nil
    f.rawIDs[spellID] = nil
end












local function setsEqual(x, y)
    for k in pairs(x) do if not y[k] then return false end end
    for k in pairs(y) do if not x[k] then return false end end
    return true
end

local function sameContent(a, b)
    return setsEqual(a.spells or {}, b.spells or {})
        and setsEqual(a.rawIDs or {}, b.rawIDs or {})
end





local function cfIdLess(a, b)
    local na = tonumber(tostring(a):match("^cf(%d+)$"))
    local nb = tonumber(tostring(b):match("^cf(%d+)$"))
    if na and nb then return na < nb end
    if na ~= nil or nb ~= nil then return na ~= nil end
    return tostring(a) < tostring(b)
end








local function contentMatches(other, def, hasContent)
    if not other then return false end
    if not sameContent(other, def) then return false end
    if hasContent then return true end
    return (other.name or "") == (def.name or "")
end




local sanitizeName






local function defHasContent(def)
    if type(def) ~= "table" then return false end
    return next(def.spells or {}) ~= nil or next(def.rawIDs or {}) ~= nil
end




function R:FindContentMatch(def)
    local store = self:GetStore()
    local hasContent = defHasContent(def)
    local ids = {}
    for cfId in pairs(store.customFilters) do ids[#ids + 1] = cfId end
    table.sort(ids, cfIdLess)
    for _, otherId in ipairs(ids) do
        if contentMatches(store.customFilters[otherId], def, hasContent) then
            return otherId
        end
    end
    return nil
end

function R:ImportCustomFilters(imported)
    local store = self:GetStore()
    local remap = {}
    local importIds, storeIds = {}, {}
    for cfId in pairs(imported) do importIds[#importIds + 1] = cfId end
    for otherId in pairs(store.customFilters) do storeIds[#storeIds + 1] = otherId end
    table.sort(importIds, cfIdLess)
    table.sort(storeIds, cfIdLess)

    for _, cfId in ipairs(importIds) do
        local def = imported[cfId]



        if type(def) ~= "table" then
            if DF:DebugActive("FILTER") then
                DF:DebugWarn("FILTER", "ImportCustomFilters: skipping non-table entry '%s'", tostring(cfId))
            end
        else


        self._lastImportPruned = (self._lastImportPruned or 0) + self:PruneForeignIDs(def)
        local hasContent = defHasContent(def)
        if contentMatches(store.customFilters[cfId], def, hasContent) then
            remap[cfId] = cfId
        else
            local reuse
            for _, otherId in ipairs(storeIds) do
                if contentMatches(store.customFilters[otherId], def, hasContent) then
                    reuse = otherId
                    break
                end
            end
            if reuse then
                remap[cfId] = reuse
            else





                local newId = self:CreateCustomFilter(sanitizeName(def.name or cfId))
                local dst = store.customFilters[newId]
                for sid in pairs(def.spells or {}) do dst.spells[sid] = true end
                for rid in pairs(def.rawIDs or {}) do dst.rawIDs[rid] = true end
                remap[cfId] = newId


                storeIds[#storeIds + 1] = newId
            end
        end
        end
    end
    return remap
end









local FILTER_PREFIX  = "!DFF1!"
local FILTER_VERSION = 1
local MAX_IMPORT_IDS = 2000
local MAX_NAME_LEN   = 40




local FOREIGN_PREFIXES = {
    ["!DFP1!"] = "profile",
    ["!DF1!"]  = "profile",
    ["!DF2!"]  = "profile",
    ["!DF3!"]  = "profile",
    ["!DFC1!"] = "clickcasting",
    ["!DFW1!"] = "wizard",
}

local function trim(s)
    return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end






function sanitizeName(name)
    name = tostring(name or "")
    name = name:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("||", ""):gsub("|", "")
    name = name:gsub("%c", "")
    name = trim(name)
    if #name > MAX_NAME_LEN then name = name:sub(1, MAX_NAME_LEN) end
    return name
end

local function getLibs()
    local LibSerialize = LibStub and LibStub("LibSerialize", true)
    local LibDeflate = LibStub and LibStub("LibDeflate", true)
    if not LibSerialize or not LibDeflate then return nil end
    return LibSerialize, LibDeflate
end










function R:BucketIDs(ids)
    local spells, rawIDs = {}, {}
    for id in pairs(ids) do
        local rec = R.ByID[id]
        if rec then spells[rec.id] = true else rawIDs[id] = true end
    end
    return spells, rawIDs
end



function R:BuildFilterPayload(ref, name)
    local spells, rawIDs = self:ResolveFilterContent(ref)
    if not spells then return nil end
    return { v = FILTER_VERSION, name = sanitizeName(name), spells = spells, rawIDs = rawIDs }
end


function R:ExportFilter(ref, name)
    local payload = self:BuildFilterPayload(ref, name)
    if not payload then return nil, "noSelection" end
    local LibSerialize, LibDeflate = getLibs()
    if not LibSerialize then return nil, "libs" end
    local ok, serialized = pcall(LibSerialize.Serialize, LibSerialize, payload)
    if not ok or not serialized then return nil, "encode" end
    local compressed = LibDeflate:CompressDeflate(serialized)
    if not compressed then return nil, "encode" end
    local encoded = LibDeflate:EncodeForPrint(compressed)
    if not encoded then return nil, "encode" end
    return FILTER_PREFIX .. encoded
end




function R:DecodeFilterString(str)
    if type(str) ~= "string" then return nil, "notFilter" end
    str = trim(str)
    if str == "" then return nil, "notFilter" end

    if str:sub(1, #FILTER_PREFIX) ~= FILTER_PREFIX then
        for prefix, kind in pairs(FOREIGN_PREFIXES) do
            if str:sub(1, #prefix) == prefix then return nil, kind end
        end
        return nil, "notFilter"
    end

    local LibSerialize, LibDeflate = getLibs()
    if not LibSerialize then return nil, "libs" end

    local compressed = LibDeflate:DecodeForPrint(str:sub(#FILTER_PREFIX + 1))
    if not compressed then return nil, "corrupt" end
    local serialized = LibDeflate:DecompressDeflate(compressed)
    if not serialized then return nil, "corrupt" end
    local ok, payload = LibSerialize:Deserialize(serialized)
    if not ok or type(payload) ~= "table" then return nil, "corrupt" end



    local v = tonumber(payload.v) or 1
    if v > FILTER_VERSION then return nil, "newer" end

    if payload.spells ~= nil and type(payload.spells) ~= "table" then return nil, "corrupt" end
    if payload.rawIDs ~= nil and type(payload.rawIDs) ~= "table" then return nil, "corrupt" end




    local ids, count = {}, 0
    local function collect(t)
        if type(t) ~= "table" then return true end
        for k in pairs(t) do
            local n = tonumber(k)
            if n and not ids[n] then
                count = count + 1
                if count > MAX_IMPORT_IDS then return false end
                ids[n] = true
            end
        end
        return true
    end
    if not collect(payload.spells) then return nil, "tooLarge" end
    if not collect(payload.rawIDs) then return nil, "tooLarge" end

    local name = sanitizeName(payload.name)
    if name == "" then return nil, "corrupt" end

    local spells, rawIDs = self:BucketIDs(ids)
    return { name = name, spells = spells, rawIDs = rawIDs }
end














function R:IsCustomFilterNameTaken(name, exceptID)
    if not name or name == "" then return false end
    for id, f in pairs(self:ReadStore().customFilters or {}) do
        if id ~= exceptID and f.name == name then return true end
    end
    return false
end




function R:SuggestUniqueFilterName(name)
    if not self:IsCustomFilterNameTaken(name) then return name end
    local base = name .. " copy"
    if not self:IsCustomFilterNameTaken(base) then return base end
    for n = 2, 99 do
        local candidate = base .. " " .. n
        if not self:IsCustomFilterNameTaken(candidate) then return candidate end
    end
    return base
end




function R:ImportFilterPayload(def)
    local pruned = self:PruneForeignIDs(def)
    if pruned > 0 and DF.Say then
        DF:Say(string.format(DF.L["%d spell IDs that don't exist on WoW Forever were left out of the import."], pruned))
    end
    local id = self:CreateCustomFilter(def.name)
    local dst = self:GetCustomFilter(id)
    for sid in pairs(def.spells or {}) do dst.spells[sid] = true end
    for rid in pairs(def.rawIDs or {}) do dst.rawIDs[rid] = true end
    return id
end















function R:PruneForeignIDs(def)
    if not DF.IS_FOREVER or type(def) ~= "table" then return 0 end
    local exists = C_Spell and C_Spell.DoesSpellExist
    if not exists or not exists(6603) then return 0 end
    local n = 0
    for _, key in ipairs({ "spells", "rawIDs" }) do
        local set = def[key]
        if type(set) == "table" then
            for sid in pairs(set) do
                if type(sid) ~= "number" or not exists(sid) then
                    set[sid] = nil
                    n = n + 1
                end
            end
        end
    end
    return n
end














function R:GetOverrides()
    if not DF.db then return {} end
    DF.db.filterPresetOverrides = DF.db.filterPresetOverrides or {}
    return DF.db.filterPresetOverrides
end



local EMPTY_OVERRIDES = {}
function R:ReadOverrides()
    return (DF.db and DF.db.filterPresetOverrides) or EMPTY_OVERRIDES
end



function R:IsSpellEnabled(presetKey, rec)
    local o = self:ReadOverrides()[presetKey]
    if o and o[rec.id] ~= nil then return o[rec.id] end
    return not rec.off
end

function R:SetSpellEnabled(presetKey, rec, enabled)
    local overrides = self:GetOverrides()
    local o = overrides[presetKey]
    local default = not rec.off
    if enabled == default then
        if o then
            o[rec.id] = nil
            if not next(o) then overrides[presetKey] = nil end
        end
    else
        if not o then o = {}; overrides[presetKey] = o end
        o[rec.id] = enabled
    end
end

function R:ResetPreset(presetKey)
    self:GetOverrides()[presetKey] = nil
end





























function R:GetMutedIDs()
    if not DF.db then return {} end
    DF.db.filterMutedSpellIDs = DF.db.filterMutedSpellIDs or {}
    return DF.db.filterMutedSpellIDs
end





local EMPTY_MUTED = {}
function R:ReadMutedIDs()
    return (DF.db and DF.db.filterMutedSpellIDs) or EMPTY_MUTED
end

function R:IsSpellIDMuted(spellID)
    return self:ReadMutedIDs()[spellID] == true
end




function R:LiveRecordIDs(rec)
    if not rec then return {} end
    local muted, out = self:ReadMutedIDs(), {}
    if not muted[rec.id] then out[#out + 1] = rec.id end
    if rec.alts then
        for _, alt in ipairs(rec.alts) do
            if not muted[alt] then out[#out + 1] = alt end
        end
    end
    return out
end


function R:RecordIDCount(rec)
    if not rec then return 0 end
    return 1 + (rec.alts and #rec.alts or 0)
end








function R:SetSpellIDMuted(rec, spellID, muted)
    if not rec then return false end
    if muted and #self:LiveRecordIDs(rec) <= 1 and not self:IsSpellIDMuted(spellID) then
        return false
    end
    local store = self:GetMutedIDs()
    store[spellID] = muted and true or nil
    return true
end


function R:IsRecordNarrowed(rec)
    return #self:LiveRecordIDs(rec) < self:RecordIDCount(rec)
end


function R:IsPresetModified(presetKey)
    local o = self:ReadOverrides()[presetKey]
    return o ~= nil and next(o) ~= nil
end

function R:PresetCounts(presetKey)
    local recs = R.ByCategory[presetKey]
    if not recs then return 0, 0 end
    local enabled = 0
    for _, rec in ipairs(recs) do
        if self:IsSpellEnabled(presetKey, rec) then enabled = enabled + 1 end
    end
    return enabled, #recs
end




local FALLBACK_ICON = 134400
function R:GetSpellDisplay(rec)
    local name = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(rec.id)
    local icon = C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(rec.id)
    if type(name) ~= "string" or name == "" then name = rec.n end
    if type(icon) ~= "number" then icon = FALLBACK_ICON end
    return name, icon
end







function R:GetSpellRank(id)
    return R.ForeverRanks and R.ForeverRanks[id] or nil
end


function R:FormatRankedName(id, name)
    local n = self:GetSpellRank(id)
    if not n or not name then return name end
    local text = C_Spell and C_Spell.GetSpellSubtext and C_Spell.GetSpellSubtext(id)
    if type(text) ~= "string" or text == "" then
        text = format(DF.L["Rank %d"], n)
    end
    return name .. " (" .. text .. ")"
end


function R:FormatRankSpan(rec, name)
    if not (R.ForeverRanks and rec and name) then return name end
    local lo, hi = R.ForeverRanks[rec.id], R.ForeverRanks[rec.id]
    for _, alt in ipairs(rec.alts or {}) do
        local n = R.ForeverRanks[alt]
        if n then
            lo = (not lo or n < lo) and n or lo
            hi = (not hi or n > hi) and n or hi
        end
    end
    if not lo or lo == hi then return name end
    return format(DF.L["%s (Ranks %d-%d)"], name, lo, hi)
end










local byName
function R:GetSpellByName(name)
    if type(name) ~= "string" or name == "" then return nil end
    if not byName then
        byName = {}
        for _, rec in ipairs(R.Spells) do
            if byName[rec.n] == nil then byName[rec.n] = rec end
            local loc = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(rec.id)
            if type(loc) == "string" and loc ~= "" and byName[loc] == nil then
                byName[loc] = rec
            end
        end
    end
    return byName[name]
end



















function R:ListFilters(isLinked)
    local out = {}
    for _, cat in ipairs(R.Categories) do
        if not (isLinked and isLinked("preset", cat.key)) then
            local enabled, total = self:PresetCounts(cat.key)
            out[#out + 1] = { kind = "preset", key = cat.key, name = cat.name,
                              enabled = enabled, total = total }
        end
    end
    local customs = {}
    for cfId in pairs(self:ReadStore().customFilters) do
        if not (isLinked and isLinked("custom", cfId)) then customs[#customs + 1] = cfId end
    end
    tsort(customs, function(a, b)
        local fa, fb = self:GetCustomFilter(a), self:GetCustomFilter(b)
        local na, nb = (fa and fa.name or ""), (fb and fb.name or "")
        if na ~= nb then return na < nb end
        return a < b
    end)
    for _, cfId in ipairs(customs) do
        local cf = self:GetCustomFilter(cfId)



        local on, total = self:CustomFilterCounts(cfId)
        out[#out + 1] = { kind = "custom", key = cfId, custom = true,
                          name = (cf and cf.name) or cfId, enabled = on, total = total }
    end
    return out
end




















function R:FilterSpellList(ref)
    local out = {}
    local custom = self:GetCustomFilter(ref)
    if custom then
        for sid in pairs(custom.spells) do
            local rec = R.ByID[sid]
            if rec then
                local name, icon = self:GetSpellDisplay(rec)
                out[#out + 1] = { id = sid, name = name, icon = icon,
                                  class = rec.class, enabled = true }
            else


                out[#out + 1] = { id = sid, name = "#" .. self:FormatSpellID(sid),
                                  enabled = true, raw = true }
            end
        end
        for rid in pairs(custom.rawIDs) do
            out[#out + 1] = { id = rid, name = "#" .. self:FormatSpellID(rid),
                              enabled = true, raw = true }
        end
    elseif R.ByCategory[ref] then
        for _, rec in ipairs(R.ByCategory[ref]) do
            local name, icon = self:GetSpellDisplay(rec)
            out[#out + 1] = { id = rec.id, name = name, icon = icon,
                              class = rec.class,
                              enabled = self:IsSpellEnabled(ref, rec) }
        end
    else
        return nil
    end










    local rank = {}
    local order = R.PickerClassOrder
    if order then
        for i = 1, #order do rank[order[i]] = i end
    end
    local function ClassRank(c)
        if not c or c == "ALL" then return 999 end
        return rank[c] or 998
    end
    tsort(out, function(a, b)
        if (a.raw or false) ~= (b.raw or false) then return not a.raw end
        local ra, rb = ClassRank(a.class), ClassRank(b.class)
        if ra ~= rb then return ra < rb end
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)
    return out
end
















function R:AuditSpellData()
    local ids = {}
    for _, rec in ipairs(R.Spells) do
        ids[#ids + 1] = { id = rec.id, rec = rec }
        if rec.alts then
            for _, alt in ipairs(rec.alts) do
                ids[#ids + 1] = { id = alt, rec = rec, isAlt = true }
            end
        end
    end

    for _, e in ipairs(ids) do


        pcall(C_Spell.RequestLoadSpellData, e.id)
    end

    DF:Say(format("Spell data audit — %d ids (%d spells + alts), results in ~1.5s...",
        #ids, #R.Spells))

    C_Timer.After(1.5, function()
        local function cats(rec)
            local keys = {}
            for k in pairs(rec.cats or {}) do keys[#keys + 1] = k end
            table.sort(keys)
            return table.concat(keys, ", ")
        end
        local function describe(e)
            local suffix = e.isAlt and format(" (alt of %d)", e.rec.id) or ""
            return format("  %d %s%s [%s]", e.id, e.rec.n or "?", suffix, cats(e.rec))
        end

        local invalid, nodesc = {}, {}
        for _, e in ipairs(ids) do
            local ok, info = pcall(C_Spell.GetSpellInfo, e.id)
            if not ok or not info then
                invalid[#invalid + 1] = e
            else
                local ok2, desc = pcall(C_Spell.GetSpellDescription, e.id)
                if not ok2 or type(desc) ~= "string" or desc == "" then
                    nodesc[#nodesc + 1] = e
                end
            end
        end

        local o = DF:Out("Spell Audit", format("%d ids checked", #ids))


        o:Field("invalid", #invalid, #invalid > 0 and "BAD" or "GOOD")
        o:Field("no description", #nodesc, #nodesc > 0 and "WARN" or "GOOD")
        if #invalid > 0 then
            o:Section("Invalid - no client data, stale or wrong id", #invalid)
            for _, e in ipairs(invalid) do o:Line(describe(e), "BAD") end
        end
        if #nodesc > 0 then
            o:Section("No description - server-side aura or suspect", #nodesc)
            for _, e in ipairs(nodesc) do o:Line(describe(e), "WARN") end
        end
        if #invalid == 0 and #nodesc == 0 then
            o:Line("All spell DB ids have client data and descriptions.", "GOOD")
        end
    end)
end

















local function addRecordIDs(map, rec)
    map[rec.id] = true
    if rec.alts then
        for _, alt in ipairs(rec.alts) do map[alt] = true end
    end
end


local function addLiveRecordIDs(self, map, rec)
    local muted = self:ReadMutedIDs()
    if not muted[rec.id] then map[rec.id] = true end
    if rec.alts then
        for _, alt in ipairs(rec.alts) do
            if not muted[alt] then map[alt] = true end
        end
    end
end




local function addMutedRecordIDs(self, map, rec)
    local muted = self:ReadMutedIDs()
    if next(muted) == nil then return end
    if muted[rec.id] then map[rec.id] = true end
    if rec.alts then
        for _, alt in ipairs(rec.alts) do
            if muted[alt] then map[alt] = true end
        end
    end
end


local function recordSelected(self, rec, selection)
    if selection.presets then
        for catKey in pairs(rec.cats) do
            if selection.presets[catKey] and self:IsSpellEnabled(catKey, rec) then
                return true
            end
        end
    end
    if selection.customs then
        for cfId in pairs(selection.customs) do
            local f = self:GetCustomFilter(cfId)
            if f and f.spells[rec.id] then return true end
        end
    end
    return false
end


local failOpenLogged = setmetatable({}, { __mode = "k" })

























local function foldIncludes(self, selection)
    if selection and selection.noIncludes then return selection end
    if not (selection and selection.customs) then return selection end
    local addP, addC
    for cfId in pairs(selection.customs) do
        local f = self:GetCustomFilter(cfId)
        local inc = f and f.includes
        if type(inc) == "table" then
            for k in pairs(inc.presets or {}) do
                if not (selection.presets and selection.presets[k]) then
                    addP = addP or {}; addP[k] = true
                end
            end
            for k in pairs(inc.customs or {}) do


                if not selection.customs[k] then addC = addC or {}; addC[k] = true end
            end
        end
    end
    if not (addP or addC) then return selection end




    local out = { uncategorised = selection.uncategorised, presets = {}, customs = {} }
    for k, v in pairs(selection.presets or {}) do out.presets[k] = v end
    for k, v in pairs(selection.customs or {}) do out.customs[k] = v end
    for k in pairs(addP or {}) do out.presets[k] = true end
    for k in pairs(addC or {}) do out.customs[k] = true end
    return out
end

function R:ResolveSelection(selection, showAll)
    if showAll or not selection then return { kind = "all" } end







    selection = foldIncludes(self, selection)
    local anySel = (selection.presets and next(selection.presets))
        or (selection.customs and next(selection.customs))
    if not anySel and not selection.uncategorised then














        if not failOpenLogged[selection] then
            failOpenLogged[selection] = true
            DF:DebugWarn("FILTER", "ResolveSelection: nothing selected - falling back to SHOW ALL")
        end
        return { kind = "all" }
    end

    if selection.uncategorised then
        local map = {}
        for _, rec in ipairs(R.Spells) do
            if not recordSelected(self, rec, selection) then
                addRecordIDs(map, rec)
            else


                addMutedRecordIDs(self, map, rec)
            end
        end







        for cfId in pairs(self:ReadStore().customFilters) do
            if not (selection.customs and selection.customs[cfId]) then
                local f = self:GetCustomFilter(cfId)
                if f then
                    for rid in pairs(f.rawIDs) do map[rid] = true end
                end
            end
        end

        if selection.customs then
            for cfId in pairs(selection.customs) do
                local f = self:GetCustomFilter(cfId)





                if f then
                    for rid in pairs(f.rawIDs) do
                        if not self:IsSpellIDMuted(rid) then map[rid] = nil end
                    end
                end
            end
        end
        return { kind = "exclude", map = map }
    end

    local map = {}
    if selection.presets then
        for catKey in pairs(selection.presets) do
            local recs = R.ByCategory[catKey]
            if recs then
                for _, rec in ipairs(recs) do
                    if self:IsSpellEnabled(catKey, rec) then addLiveRecordIDs(self, map, rec) end
                end
            end
        end
    end
    if selection.customs then
        for cfId in pairs(selection.customs) do
            local f = self:GetCustomFilter(cfId)
            if f then




                for sid in pairs(f.spells) do
                    if self:IsCustomSpellEnabled(cfId, sid) then
                        local rec = R.ByID[sid]
                        if rec then addLiveRecordIDs(self, map, rec) else map[sid] = true end
                    end
                end





                for rid in pairs(f.rawIDs) do
                    if self:IsCustomSpellEnabled(cfId, rid) and not self:IsSpellIDMuted(rid) then
                        map[rid] = true
                    end
                end
            end
        end
    end
    return { kind = "include", map = map }
end
















function R:CountSelection(selection)
    if not selection or selection.uncategorised then return nil end
    local anySel = (selection.presets and next(selection.presets))
        or (selection.customs and next(selection.customs))
    if not anySel then return nil end

    local seen, n = {}, 0
    local function take(k)
        if k ~= nil and not seen[k] then
            seen[k] = true
            n = n + 1
        end
    end

    if selection.presets then
        for catKey in pairs(selection.presets) do
            local recs = R.ByCategory[catKey]
            if recs then
                for _, rec in ipairs(recs) do
                    if self:IsSpellEnabled(catKey, rec) then take(rec) end
                end
            end
        end
    end
    if selection.customs then
        for cfId in pairs(selection.customs) do
            local f = self:GetCustomFilter(cfId)
            if f then
                for sid in pairs(f.spells or {}) do take(R.ByID[sid] or sid) end
                for rid in pairs(f.rawIDs or {}) do take(R.ByID[rid] or rid) end
            end
        end
    end
    return n
end





local sigIDs = {}
function R:SelectionSignature(selection, showAll, resolved)
    local res = resolved or self:ResolveSelection(selection, showAll)
    if res.kind == "all" then return "all" end
    local n = 0
    for id in pairs(res.map) do n = n + 1; sigIDs[n] = id end
    for i = #sigIDs, n + 1, -1 do sigIDs[i] = nil end
    table.sort(sigIDs)
    return res.kind .. ":" .. table.concat(sigIDs, ",")
end
