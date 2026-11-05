local addonName, DF = ...






















































local type, pairs, ipairs, tostring, pcall = type, pairs, ipairs, tostring, pcall
local setmetatable, wipe = setmetatable, wipe
local upper, gsub, sub = string.upper, string.gsub, string.sub

DF.SettingsUndo = DF.SettingsUndo or {}
local SettingsUndo = DF.SettingsUndo

local STACK_LIMIT = 100





local stack





local pending = setmetatable({}, { __mode = "k" })




local gestureDepth = 0
local gestureOrder = {}
local gestureByDB  = setmetatable({}, { __mode = "k" })

local suspendDepth = 0









local function DeepCopy(v)
    if type(v) ~= "table" then return v end
    if DF.DeepCopy then return DF:DeepCopy(v) end
    local t = {}
    for k, x in pairs(v) do t[k] = DeepCopy(x) end
    return t
end




local function DeepEqual(a, b)
    if a == b then return true end
    if type(a) ~= "table" or type(b) ~= "table" then return false end
    for k, v in pairs(a) do if not DeepEqual(v, b[k]) then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
end





local function PrettifyKey(key)
    if type(key) ~= "string" or key == "" then return tostring(key) end
    local s = gsub(key, "(%l)(%u)", "%1 %2")
    return upper(sub(s, 1, 1)) .. sub(s, 2)
end





local function ResolveMode(db)
    local root = DF.db
    if not root then return nil end
    if db == root.raid or (DF._realRaidDB and db == DF._realRaidDB) then return "raid" end
    if db == root.party then return "party" end
    return nil
end




local function GetStack()
    if stack then return stack end
    if not (LibStub and LibStub.GetLibrary) then return nil end



    local lib = LibStub:GetLibrary("DandersUndo-1.0", true)
    if not lib then return nil end
    stack = lib:New({ limit = STACK_LIMIT })
    SettingsUndo.stack = stack
    return stack
end
































local function RunApply(applyFn)
    if type(applyFn) ~= "function" then return end
    SettingsUndo:Suspend()
    pcall(applyFn)
    SettingsUndo:Resume()
end

local function Apply(db, key, value, mode, applyFn)
    if type(db) ~= "table" or key == nil then return end

    SettingsUndo:Suspend()
    local host = DF.GUI
    local copy = DeepCopy(value)
    if host and host.Call and host:Call("interceptWrite", db, key, copy) then


    else
        db[key] = copy
        if host and host.Call then host:Call("onSettingWritten", db, key, copy) end
    end

    if applyFn then pcall(applyFn) end
    SettingsUndo:Resume()






    if DF.UpdateAll then DF:UpdateAll() end




    local GUI = DF.GUI
    local refreshed = false
    if GUI and GUI.RefreshCurrentPage and DF.GUIFrame and DF.GUIFrame:IsShown() then
        if mode == nil or mode == GUI.SelectedMode then
            GUI:RefreshCurrentPage()
            refreshed = true
        end
    end




    if not refreshed and (mode == "party" or mode == "raid")
       and GUI and GUI.InvalidateAllPages then
        GUI:InvalidateAllPages(mode)
    end
end




local function PushEntry(data)
    local s = GetStack()
    if not s then return end
    local db, key, old, new, mode = data.db, data.key, data.old, data.new, data.mode
    local applyFn = data.apply
    data.undo = function() Apply(db, key, old, mode, applyFn) end
    data.redo = function() Apply(db, key, new, mode, applyFn) end
    s:Push(data)
end





local function FlushGesture()
    for _, data in ipairs(gestureOrder) do
        if not DeepEqual(data.old, data.new) then PushEntry(data) end
    end
    wipe(gestureOrder)
    wipe(gestureByDB)
end









function SettingsUndo:OnInterceptWrite(db, key, value)
    if suspendDepth > 0 then return end
    if type(db) ~= "table" or key == nil then return end
    local t = pending[db]
    if not t then t = {}; pending[db] = t end
    t[key] = { old = DeepCopy(db[key]) }
end







function SettingsUndo:OnSettingWritten(db, key, value, label, applyFn)
    if suspendDepth > 0 then return end
    if type(db) ~= "table" or key == nil then return end

    local t = pending[db]
    local capture = t and t[key]
    if not capture then return end
    t[key] = nil



    if not DeepEqual(db[key], value) then return end
    local old = capture.old
    if DeepEqual(old, value) then return end

    local data = {
        db    = db,
        key   = key,
        old   = old,
        new   = DeepCopy(value),
        label = label or PrettifyKey(key),
        mode  = ResolveMode(db),
        apply = type(applyFn) == "function" and applyFn or nil,
    }

    if gestureDepth > 0 then
        local g = gestureByDB[db]
        if not g then g = {}; gestureByDB[db] = g end
        local open = g[key]
        if open then


            open.new = data.new




            if data.apply then open.apply = data.apply end
        else
            g[key] = data
            gestureOrder[#gestureOrder + 1] = data
        end
        return
    end

    PushEntry(data)
end








function SettingsUndo:OnDragStart()
    gestureDepth = gestureDepth + 1
end

function SettingsUndo:OnDragStop()
    if gestureDepth == 0 then return end
    gestureDepth = gestureDepth - 1
    if gestureDepth == 0 then FlushGesture() end
end




SettingsUndo.BeginGesture = SettingsUndo.OnDragStart
SettingsUndo.EndGesture   = SettingsUndo.OnDragStop








function SettingsUndo:Suspend()
    suspendDepth = suspendDepth + 1



    wipe(pending)
end

function SettingsUndo:Resume()
    if suspendDepth > 0 then suspendDepth = suspendDepth - 1 end
end

function SettingsUndo:IsSuspended() return suspendDepth > 0 end








function SettingsUndo:Undo()
    local s = GetStack()
    if not s or not s:CanUndo() then return false end
    local entry = s.PeekEntry and s:PeekEntry() or nil
    s:Undo()
    return true, entry
end

function SettingsUndo:Redo()
    local s = GetStack()
    if not s or not s:CanRedo() then return false end
    local entry = s.PeekRedoEntry and s:PeekRedoEntry() or nil
    s:Redo()
    return true, entry
end

function SettingsUndo:CanUndo() return (stack and stack:CanUndo()) and true or false end
function SettingsUndo:CanRedo() return (stack and stack:CanRedo()) and true or false end










function SettingsUndo:Clear()
    wipe(pending)
    gestureDepth = 0
    wipe(gestureOrder)
    wipe(gestureByDB)
    if stack then stack:Clear() end
end





function SettingsUndo:GetStack() return GetStack() end
