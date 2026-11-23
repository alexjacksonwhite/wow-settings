





local DF = DandersFrames



















































local L = DF.L

local type, pairs, ipairs, tostring = type, pairs, ipairs, tostring
local format, floor, abs = string.format, math.floor, math.abs
local tsort, tconcat = table.sort, table.concat

local ChangedSettings = {}
DF.ChangedSettings = ChangedSettings





ChangedSettings.PAGE_ID = "profiles_changed"












ChangedSettings.scope = nil

























ChangedSettings.scopes = {}
ChangedSettings.scopeOrder = {}

function ChangedSettings:RegisterScope(id, spec)
    if type(id) ~= "string" or id == "global" or id == "party" or id == "raid" then return false end
    if type(spec) ~= "table" or type(spec.owns) ~= "function" or type(spec.dbFor) ~= "function" then
        return false
    end
    if not self.scopes[id] then self.scopeOrder[#self.scopeOrder + 1] = id end
    self.scopes[id] = spec
    return true
end


function ChangedSettings:ModuleScope(scope)
    local spec = scope and self.scopes[scope]
    if not spec then return nil end
    if spec.available and not spec.available() then return nil end
    return spec
end




local rootDefaults
local function RootDefaults()
    if rootDefaults == nil then
        rootDefaults = {}
        local fresh = DF.NewProfileTable and DF:NewProfileTable()
        for k, v in pairs(type(fresh) == "table" and fresh or {}) do

            if type(k) == "string" and type(v) ~= "table" and k:sub(1, 1) ~= "_" then
                rootDefaults[k] = v
            end
        end
    end
    return rootDefaults
end






local function GlobalTabStore()
    local g = DF.GetGlobalDB and DF:GetGlobalDB()
    local gdefs = DF.GlobalDefaults
    local root = DF.db
    local party = root and root.party
    local pdefs = DF.PartyDefaults
    local rdefs = RootDefaults()
    local function Where(key)
        if type(g) == "table" and type(gdefs) == "table" and gdefs[key] ~= nil then
            return function() return rawget(g, key) end, gdefs[key]
        end
        if type(root) == "table" and rdefs[key] ~= nil then
            return function() return root[key] end, rdefs[key]
        end
        if type(party) == "table" and type(pdefs) == "table" and pdefs[key] ~= nil then
            return function() return party[key] end, pdefs[key]
        end
    end
    return { __dfDefaultsAdapter = {
        GetStored  = function(key) local read = Where(key); return read and read() end,
        GetDefault = function(key) local _, def = Where(key); return def end,
    } }
end




local function ScopeRegistry(registry, GUI, global)
    local isGlobalPage = GUI and GUI.IsGlobalPage
    if not isGlobalPage then return global and {} or registry end



    local owned = GUI.ModulePageOwner
    local out = {}
    for i = 1, #registry do
        local e = registry[i]
        if not (owned and e.tab and owned[e.tab])
           and (isGlobalPage(e.tab) and true or false) == global then
            out[#out + 1] = e
        end
    end
    return out
end








local function ColorChannels(v)
    if type(v.r) == "number" and type(v.g) == "number" and type(v.b) == "number" then
        return v.r, v.g, v.b
    end
    if type(v[1]) == "number" and type(v[2]) == "number" and type(v[3]) == "number" then
        return v[1], v[2], v[3]
    end
    return nil
end

local function Channel255(c)
    if c < 0 then c = 0 elseif c > 1 then c = 1 end
    return floor(c * 255 + 0.5)
end








local MEDIA_EXT = { tga = true, blp = true, ttf = true, otf = true, ogg = true, mp3 = true }
























local function MediaName(v)
    if not (v:find("\\", 1, true) or v:find("^[Ii]nterface/")) then return nil end

    local name = DF.GetTextureNameFromPath and DF:GetTextureNameFromPath(v) or nil
    if type(name) ~= "string" or name == "" then



        name = v:match("([^/\\]+)$")
    end
    if type(name) ~= "string" or name == "" then return nil end





    local base, ext = name:match("^(.+)%.(%w+)$")
    if base and base ~= "" and MEDIA_EXT[ext:lower()] then name = base end

    return name
end





















function ChangedSettings.FormatValue(v, ascii)
    if v == nil then return "-" end

    local t = type(v)

    if t == "boolean" then
        if ascii then return v and "On" or "Off" end
        return v and L["On"] or L["Off"]
    end

    if t == "number" then
        if v ~= v then return "nan" end
        if v == math.huge then return "inf" end
        if v == -math.huge then return "-inf" end



        if v == floor(v) and abs(v) < 1e15 then return format("%d", v) end
        return format("%.6g", v)
    end





    if t == "string" then return MediaName(v) or v end

    if t == "table" then
        local r, g, b = ColorChannels(v)
        if r then return format("#%02X%02X%02X", Channel255(r), Channel255(g), Channel255(b)) end
        return "..."
    end

    return tostring(v)
end













function ChangedSettings.BoundKeys(registry)
    local keys, seen = {}, {}
    for i = 1, #(registry or {}) do
        local e = registry[i]
        local key = e and e.dbKey
        if type(key) == "string" and not seen[key] then
            seen[key] = true
            keys[#keys + 1] = key
        end
    end
    return keys
end





















function ChangedSettings.Collect(registry, pageOrder, diffMap, opts)
    local diffFor = opts and opts.diffFor
    local rowKey = opts and opts.rowKey
    local rank = {}
    for i = 1, #(pageOrder or {}) do
        local tab = pageOrder[i]
        if rank[tab] == nil then rank[tab] = i end
    end





    local hits = {}
    for i = 1, #(registry or {}) do
        local e = registry[i]
        local key = e and e.dbKey
        local diff
        if type(key) == "string" then
            if diffFor then diff = diffFor(e)
            elseif diffMap then diff = diffMap[key] end
        end
        if diff then
            local tab = e.tab or "?"
            local r = rank[tab] or (1e6 + i)
            local id = rowKey and rowKey(e) or key
            local prev = hits[id]
            if not prev or r < prev.rank then
                hits[id] = {
                    key     = key,
                    rank    = r,
                    seq     = i,
                    tab     = tab,
                    label   = e.label or key,
                    tabLabel = e.tabLabel or tab,
                    section = e.section,
                    current = diff.current,
                    default = diff.default,
                }
            end
        end
    end

    local flat = {}
    for _, hit in pairs(hits) do flat[#flat + 1] = hit end



    tsort(flat, function(a, b)
        if a.rank ~= b.rank then return a.rank < b.rank end
        return a.seq < b.seq
    end)

    local groups, byTab = {}, {}
    for i = 1, #flat do
        local hit = flat[i]
        local g = byTab[hit.tab]
        if not g then
            g = { tab = hit.tab, label = hit.tabLabel, rows = {} }
            byTab[hit.tab] = g
            groups[#groups + 1] = g
        end
        g.rows[#g.rows + 1] = {
            key     = hit.key,
            label   = hit.label,
            section = hit.section,
            current = hit.current,
            default = hit.default,
        }
    end

    return { count = #flat, groups = groups }
end

















function ChangedSettings.BuildText(report, opts)
    opts = opts or {}
    local out = {}

    local title = opts.title or "DandersFrames"


    if opts.version then title = title .. " v" .. tostring(opts.version) end
    if opts.modeLabel then title = title .. " (" .. opts.modeLabel .. ")" end
    out[#out + 1] = title

    if not report or report.count == 0 then
        out[#out + 1] = "0 settings differ from defaults."
        return tconcat(out, "\n")
    end

    out[#out + 1] = format("%d settings differ from defaults.", report.count)
    out[#out + 1] = ""

    for _, group in ipairs(report.groups) do
        for _, row in ipairs(group.rows) do
            out[#out + 1] = format("%s > %s: %s (default: %s)",
                tostring(group.label),
                tostring(row.label),
                ChangedSettings.FormatValue(row.current, true),
                ChangedSettings.FormatValue(row.default, true))
        end
    end

    return tconcat(out, "\n")
end








function ChangedSettings.Signature(report, reason)
    if not report then return "!" .. tostring(reason or "unbuilt") end
    local out = { tostring(report.count) }
    for _, group in ipairs(report.groups or {}) do
        out[#out + 1] = "#" .. tostring(group.tab)
        for _, row in ipairs(group.rows) do
            out[#out + 1] = tostring(row.key) .. "="
                .. ChangedSettings.FormatValue(row.current, true) .. ">"
                .. ChangedSettings.FormatValue(row.default, true)
        end
    end
    return tconcat(out, "\n")
end











function ChangedSettings:PageOrder(GUI)
    local order = {}
    if not GUI or not GUI.Categories then return order end
    for _, catName in ipairs(GUI.CategoryOrder or {}) do
        local cat = GUI.Categories[catName]
        for _, btn in ipairs((cat and cat.children) or {}) do
            if btn.tabName then order[#order + 1] = btn.tabName end
        end
    end
    return order
end













function ChangedSettings:BuildModuleReport(GUI, spec, registry)
    local entries, byTab = {}, {}
    for i = 1, #registry do
        local e = registry[i]
        if e.tab and spec.owns(e.tab) then
            entries[#entries + 1] = e
            local list = byTab[e.tab]
            if not list then list = {}; byTab[e.tab] = list end
            list[#list + 1] = e
        end
    end
    local diffs = {}
    for tab, list in pairs(byTab) do
        local db = spec.dbFor(tab)
        diffs[tab] = db and DF.Defaults:DiffKeys(db, ChangedSettings.BoundKeys(list)) or {}
    end
    local order = (spec.pageOrder and spec.pageOrder()) or self:PageOrder(GUI)
    return ChangedSettings.Collect(entries, order, nil, {
        diffFor = function(e) local d = diffs[e.tab]; return d and d[e.dbKey] end,
        rowKey = spec.rowKey or function(e) return tostring(e.tab) .. "|" .. e.dbKey end,
    })
end

function ChangedSettings:BuildReport(GUI, scope)
    local Search = DF.Search
    local pageId = ChangedSettings.PAGE_ID
    if not Search then return nil, "unbuilt" end

    local module = self:ModuleScope(scope)
    if module and module.prepare then module.prepare() end




    if Search.TryReuseRegistry then Search:TryReuseRegistry() end







    if Search:RegistryIsStale() or Search.RegistryBuilding then






        if InCombatLockdown() then return nil, "combat" end











        Search:EnsureRegistryAsync(function(ok)
            if not ok then return end
            if not (GUI and GUI.CurrentPageName == pageId) then return end
            local page = GUI.Pages and GUI.Pages[pageId]



            if page and page:IsShown() then
                if page.RefreshCached then page:RefreshCached()
                elseif page.Refresh then page:Refresh() end
            end
        end)


        return nil, "building"
    end

    local registry = Search.Registry
    if not registry or #registry == 0 then return nil, "unbuilt" end


    local module = self:ModuleScope(scope)
    if module then return self:BuildModuleReport(GUI, module, registry) end

    registry = ScopeRegistry(registry, GUI, scope == "global")

    local db
    if scope == "global" then
        db = GlobalTabStore()
    else
        local mode = (GUI and GUI.SelectedMode) or "party"
        db = DF.db and DF.db[mode]
    end
    if not db then return nil, "unbuilt" end






    local diffMap = DF.Defaults:DiffKeys(db, ChangedSettings.BoundKeys(registry))
    return ChangedSettings.Collect(registry, self:PageOrder(GUI), diffMap)
end
















































function ChangedSettings:CacheKey(GUI, scope)
    local Search = DF.Search
    if not Search then return "!unbuilt" end
    if Search.RegistryBuilding then return "!building" end
    if Search.TryReuseRegistry then Search:TryReuseRegistry() end
    if Search:RegistryIsStale() then
        return InCombatLockdown() and "!combat" or "!stale"
    end
    return ChangedSettings.Signature(self:BuildReport(GUI, scope))
end





if DF.GUI then
    DF.GUI.PageCacheKeys = DF.GUI.PageCacheKeys or {}


    DF.GUI.PageCacheKeys[ChangedSettings.PAGE_ID] = function()
        local scope = ChangedSettings.scope
        return tostring(scope or DF.GUI.SelectedMode) .. "|" .. ChangedSettings:CacheKey(DF.GUI, scope)
    end
end
