local addonName, DF = ...



















































































local type, pairs, rawget = type, pairs, rawget
local abs = math.abs


local EPSILON = 1e-6

DF.Defaults = DF.Defaults or {}
local Defaults = DF.Defaults

























local registered = setmetatable({}, { __mode = "k" })

function Defaults:RegisterAdapter(tbl, spec)
    if type(tbl) ~= "table" then return false end
    if spec == nil then
        registered[tbl] = nil
        return true
    end
    if type(spec) ~= "table" or type(spec.getDefault) ~= "function" then return false end
    registered[tbl] = spec
    return true
end


function Defaults:GetAdapter(tbl)
    if type(tbl) ~= "table" then return nil end
    return registered[tbl]
end


function Defaults:ResetOverride(tbl, key)
    local spec = self:GetAdapter(tbl)
    if not (spec and spec.resetOverride and key ~= nil) then return false end
    spec.resetOverride(key)
    return true
end














local function ValuesEqual(a, b)
    if a == b then return true end

    local ta, tb = type(a), type(b)
    if ta ~= tb then return false end

    if ta == "number" then
        if a ~= a or b ~= b then
            return (a ~= a) and (b ~= b)
        end
        return abs(a - b) <= EPSILON
    end

    if ta ~= "table" then return false end

    for k, v in pairs(a) do
        if not ValuesEqual(v, b[k]) then return false end
    end
    for k in pairs(b) do
        if a[k] == nil then return false end
    end
    return true
end


















local function Resolve(db)
    if type(db) ~= "table" then return nil end



    local reg = registered[db]
    if reg then return db, nil, reg end

    local adapter = rawget(db, "__dfDefaultsAdapter")
    if type(adapter) == "table" then return nil, nil, adapter end

    local root = DF.db
    local real = DF._realRaidDB

    if real ~= nil and root ~= nil and db == root.raid then
        return real, DF.RaidDefaults
    end
    if root ~= nil then
        if db == root.party then return db, DF.PartyDefaults end
        if db == root.raid  then return db, DF.RaidDefaults  end
    end
    if real ~= nil and db == real then
        return db, DF.RaidDefaults
    end

    return nil
end





local function KeyValues(stored, defaults, adapter, key)
    if adapter and adapter.getDefault then

        local def = adapter.getDefault(key)
        local cur
        if adapter.getStored then
            cur = adapter.getStored(key)
        elseif stored ~= nil and (not adapter.isOverride or adapter.isOverride(key)) then
            cur = stored[key]
        end
        return cur, def
    end
    if adapter then
        local getStored, getDefault = adapter.GetStored, adapter.GetDefault
        local cur = getStored and getStored(key)
        local def = getDefault and getDefault(key)
        return cur, def
    end
    local baseline = DF.DEFAULT_BASELINES and DF.DEFAULT_BASELINES[key]
    if baseline then return stored[key], baseline(stored) end
    return stored[key], defaults[key]
end



local function IsKeyModified(stored, defaults, adapter, key)
    local cur, def = KeyValues(stored, defaults, adapter, key)
    if def == nil then return false end
    if cur == nil then return false end
    return not ValuesEqual(cur, def)
end














function Defaults:GetDefault(mode, key)
    local t = (mode == "raid") and DF.RaidDefaults or DF.PartyDefaults
    if not t then return nil end
    return t[key]
end









function Defaults:GetDefaultFor(db, key)
    local stored, defaults, adapter = Resolve(db)
    if not adapter and (not stored or not defaults) then return nil end
    local _, def = KeyValues(stored, defaults, adapter, key)
    return def
end




function Defaults:IsModified(db, key)
    local stored, defaults, adapter = Resolve(db)
    if not adapter and (not stored or not defaults) then return false end
    return IsKeyModified(stored, defaults, adapter, key)
end




function Defaults:DiffKeys(db, keys)
    local out = {}
    local stored, defaults, adapter = Resolve(db)
    if not adapter and (not stored or not defaults) then return out end
    if type(keys) ~= "table" then return out end

    for i = 1, #keys do
        local key = keys[i]
        if IsKeyModified(stored, defaults, adapter, key) then
            local cur, def = KeyValues(stored, defaults, adapter, key)
            out[key] = { current = cur, default = def }
        end
    end
    return out
end




function Defaults:Count(db, keys)
    local stored, defaults, adapter = Resolve(db)
    if not adapter and (not stored or not defaults) then return 0 end
    if type(keys) ~= "table" then return 0 end

    local n = 0
    for i = 1, #keys do
        if IsKeyModified(stored, defaults, adapter, keys[i]) then n = n + 1 end
    end
    return n
end
