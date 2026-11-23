local addonName, DF = ...

































































local type, pairs, ipairs, tostring = type, pairs, ipairs, tostring
local sort = table.sort

DF._testModes = DF._testModes or {}
DF._testModeListeners = DF._testModeListeners or {}

local function Notify()
    for _, fn in ipairs(DF._testModeListeners) do
        local ok, err = pcall(fn)
        if not ok and geterrorhandler then geterrorhandler()(err) end
    end
end



function DF:RegisterTestMode(id, def)
    if type(id) ~= "string" or id == "" then return nil, "id must be a non-empty string" end
    if type(def) ~= "table" then return nil, "def must be a table" end
    if def.label == nil then return nil, "def.label is required" end
    if type(def.sections) ~= "table" then return nil, "def.sections must be a table" end
    for i, sec in ipairs(def.sections) do
        if type(sec) ~= "table" or type(sec.id) ~= "string" or type(sec.build) ~= "function" then
            return nil, "section " .. i .. " needs an id and a build function"
        end
    end
    def.id = id
    DF._testModes[id] = def
    Notify()
    return def
end

function DF:UnregisterTestMode(id)
    if DF._testModes[id] == nil then return false end
    DF._testModes[id] = nil
    Notify()
    return true
end

function DF:GetTestMode(id) return DF._testModes[id] end


function DF:GetTestModeList()
    local out = {}
    for _, def in pairs(DF._testModes) do out[#out + 1] = def end
    sort(out, function(a, b)
        local oa, ob = a.order or 100, b.order or 100
        if oa ~= ob then return oa < ob end
        return tostring(a.id) < tostring(b.id)
    end)
    return out
end


function DF:IsTestModeAvailable(id)
    local def = DF._testModes[id]
    if not def then return false end
    if not def.isAvailable then return true end
    local ok, avail, why, lines = pcall(def.isAvailable)
    if not ok then
        if geterrorhandler then geterrorhandler()(avail) end
        return false
    end
    if avail == false or avail == nil then return false, why, lines end
    return true
end



function DF:GetTestModeSections(id)
    local def = DF._testModes[id]
    local out = {}
    if not def then return out end
    for i, sec in ipairs(def.sections) do
        local show = true
        if sec.isAvailable then
            local ok, avail = pcall(sec.isAvailable)
            if not ok then
                if geterrorhandler then geterrorhandler()(avail) end
                show = false
            else
                show = avail and true or false
            end
        end
        if show then out[#out + 1] = { sec = sec, index = i } end
    end
    sort(out, function(a, b)
        local oa, ob = a.sec.order or a.index, b.sec.order or b.index
        if oa ~= ob then return oa < ob end
        return a.index < b.index
    end)
    for i, e in ipairs(out) do out[i] = e.sec end
    return out
end


function DF:OnTestModesChanged(fn)
    if type(fn) == "function" then
        DF._testModeListeners[#DF._testModeListeners + 1] = fn
    end
end
