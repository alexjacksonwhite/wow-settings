-- Cull: /cull debug
-- Saves live frame state into the CullDebug SavedVariable. /reload flushes it to
-- WTF/Account/<name>/SavedVariables/Cull.lua for reading outside the game.
-- Usage: /cull debug tree <path> [depth], set <path> <Method> [args], eval <expression>
-- Paths are dotted from _G, e.g. PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.

local MAX_RUNS = 10
local SNAPSHOT_COMMAND = "all"
local DEFAULT_DEPTH = 2
local MOUSE_ANCESTORS = 4

local DEFAULT_ROOTS = {
    { "PlayerFrame", 5 },
    { "TargetFrame", 3 },
    { "PetFrame", 2 },
    { "ChatFrame1", 1 },
    { "CullXPBar", 1 },
}
local MAX_DEPTH = 6
local MAX_TABLE_ENTRIES = 40
local MAX_SERIALIZE_DEPTH = 3
local SECRET = "secret"
local WARN_COLOR = "|cffff6600"

local issecretvalue = issecretvalue or function() return false end

local function IsObject(value)
    return type(value) == "table" and type(value.GetObjectType) == "function"
end

local function Show(value)
    if issecretvalue(value) then return SECRET end
    local kind = type(value)
    if kind == "number" then
        return value == math.floor(value) and string.format("%d", value) or string.format("%.1f", value)
    end
    if kind == "function" then return "function" end
    return tostring(value)
end

local function Pack(...)
    return { n = select("#", ...), ... }
end

local function Call(object, method, ...)
    local fn = object[method]
    if type(fn) ~= "function" then return end
    local results = Pack(pcall(fn, object, ...))
    if not results[1] then return end
    return unpack(results, 2, results.n)
end

local function List(object, method)
    local fn = object[method]
    if type(fn) ~= "function" then return {} end
    local results = { pcall(fn, object) }
    if not table.remove(results, 1) then return {} end
    return results
end

local function KeyOf(parent, child)
    for key, value in pairs(parent) do
        if value == child and type(key) == "string" then return key end
    end
end

local function Serialize(value, depth)
    if issecretvalue(value) then return SECRET end
    if IsObject(value) then
        return "<" .. Show(Call(value, "GetObjectType")) .. " " .. Show(Call(value, "GetName") or "") .. ">"
    end
    local kind = type(value)
    if kind == "table" then
        if depth <= 0 then return "table" end
        local parts, count = {}, 0
        for key, entry in pairs(value) do
            count = count + 1
            if count > MAX_TABLE_ENTRIES then
                table.insert(parts, "...")
                break
            end
            table.insert(parts, Show(key) .. "=" .. Serialize(entry, depth - 1))
        end
        return "{" .. table.concat(parts, ", ") .. "}"
    end
    if kind == "string" then return string.format("%q", value) end
    return Show(value)
end

local FIELD_GETTERS = {
    { "shown", "IsShown" },
    { "alpha", "GetAlpha" },
    { "scale", "GetScale" },
    { "strata", "GetFrameStrata" },
    { "level", "GetFrameLevel" },
    { "layer", "GetDrawLayer" },
    { "atlas", "GetAtlas" },
    { "texture", "GetTexture" },
    { "text", "GetText" },
    { "value", "GetValue" },
    { "minmax", "GetMinMaxValues" },
    { "barcolor", "GetStatusBarColor" },
    { "vertex", "GetVertexColor" },
    { "desat", "IsDesaturated" },
    { "blend", "GetBlendMode" },
}

local function Fields(object)
    local parts = {}
    local width, height = Call(object, "GetWidth"), Call(object, "GetHeight")
    if width ~= nil then table.insert(parts, "size=" .. Show(width) .. "x" .. Show(height)) end
    for _, getter in ipairs(FIELD_GETTERS) do
        local values = Pack(Call(object, getter[2]))
        if values[1] ~= nil then
            local shown = {}
            for i = 1, values.n do shown[i] = Show(values[i]) end
            table.insert(parts, getter[1] .. "=" .. table.concat(shown, ","))
        end
    end
    local pointCount = Call(object, "GetNumPoints")
    if issecretvalue(pointCount) then
        table.insert(parts, "points=" .. SECRET)
        pointCount = 0
    end
    for i = 1, pointCount or 0 do
        local ok, point, relativeTo, relativePoint, x, y = pcall(object.GetPoint, object, i)
        if ok then
            local relative = relativeTo and (Call(relativeTo, "GetName") or Call(relativeTo, "GetObjectType")) or "none"
            table.insert(parts, string.format("point=%s>%s:%s(%s,%s)", Show(point), Show(relative), Show(relativePoint), Show(x), Show(y)))
        end
    end
    return table.concat(parts, " ")
end

local function Walk(lines, object, label, depth, indent)
    table.insert(lines, indent .. label .. " " .. Show(Call(object, "GetObjectType")) .. " " .. Fields(object))
    if depth <= 0 then return end
    for _, method in ipairs({ "GetChildren", "GetRegions" }) do
        for index, child in ipairs(List(object, method)) do
            local name = KeyOf(object, child) or Call(child, "GetName")
            Walk(lines, child, Show(name or ("#" .. index)), depth - 1, indent .. "  ")
        end
    end
end

local function Resolve(path)
    local node = _G
    for part in path:gmatch("[^.]+") do
        if type(node) ~= "table" then return nil end
        node = node[tonumber(part) or part]
        if node == nil then return nil end
    end
    return node
end

local function Store(command, lines)
    CullDebug = CullDebug or {}
    local run = { time = date("%Y-%m-%d %H:%M:%S"), command = command, lines = lines }
    if command == SNAPSHOT_COMMAND then
        CullDebug.snapshot = run
        CullPrint("Debug: snapshot saved (" .. #lines .. " lines). /reload to write it to disk.")
        return
    end
    CullDebug.runs = CullDebug.runs or {}
    table.insert(CullDebug.runs, run)
    while #CullDebug.runs > MAX_RUNS do table.remove(CullDebug.runs, 1) end
    CullPrint("Debug: run " .. #CullDebug.runs .. " saved (" .. #lines .. " lines). /reload to write it to disk.")
end

local function Fail(message)
    CullPrint("Debug: " .. message, WARN_COLOR)
end

local function DebugTree(words)
    local path = words[3]
    local node = path and Resolve(path)
    if not IsObject(node) then return Fail("no frame at " .. tostring(path)) end
    local depth = math.min(tonumber(words[4]) or DEFAULT_DEPTH, MAX_DEPTH)
    local lines = {}
    Walk(lines, node, path, depth, "")
    Store("tree " .. path .. " " .. depth, lines)
end

local function ParseArg(word)
    if word == "true" then return true end
    if word == "false" then return false end
    return tonumber(word) or word
end

local function DebugSet(words)
    local path, method = words[3], words[4]
    local node = path and Resolve(path)
    if not (IsObject(node) and method and type(node[method]) == "function") then
        return Fail("usage: set <path> <Method> [args]")
    end
    if InCombatLockdown() then return Fail("leave combat first.") end
    local args = {}
    for i = 5, #words do args[i - 4] = ParseArg(words[i]) end
    local ok, err = pcall(node[method], node, unpack(args, 1, #words - 4))
    local lines = { "set " .. path .. ":" .. method .. "(" .. table.concat(words, ", ", 5) .. ") " .. (ok and "ok" or ("error: " .. Show(err))) }
    Walk(lines, node, path, 0, "")
    Store("set " .. path .. " " .. method, lines)
end

local function DebugEval(_, msg)
    local code = msg:match("^%s*%S+%s+%S+%s+(.+)$")
    if not code then return Fail("usage: eval <expression>") end
    local chunk, err = loadstring("return " .. code)
    if not chunk then chunk, err = loadstring(code) end
    if not chunk then return Fail("syntax error: " .. tostring(err)) end
    local results = Pack(pcall(chunk))
    local lines = { "eval " .. code }
    if not results[1] then
        table.insert(lines, "error: " .. Show(results[2]))
    else
        for i = 2, results.n do
            table.insert(lines, "[" .. (i - 1) .. "] " .. Serialize(results[i], MAX_SERIALIZE_DEPTH))
        end
        if results.n == 1 then table.insert(lines, "no results") end
    end
    Store("eval " .. code, lines)
end

local function PathTo(object)
    local labels, node = {}, object
    while node do
        local name = Call(node, "GetName")
        if type(name) == "string" and not issecretvalue(name) and _G[name] == node then
            table.insert(labels, 1, name)
            return table.concat(labels, ".")
        end
        local parent = Call(node, "GetParent")
        if not parent then return nil end
        table.insert(labels, 1, KeyOf(parent, node) or "?")
        node = parent
    end
end

local function FocusFrame()
    if GetMouseFoci then
        local foci = GetMouseFoci()
        return foci and foci[1]
    end
    if GetMouseFocus then return GetMouseFocus() end
end

local function DebugMouse()
    local focus = FocusFrame()
    if not IsObject(focus) then return Fail("no frame under the mouse.") end
    local path = PathTo(focus) or "?"
    local lines = { "mouseover " .. path }
    local ancestor = Call(focus, "GetParent")
    for level = 1, MOUSE_ANCESTORS do
        if not ancestor then break end
        Walk(lines, ancestor, "parent" .. level, 0, "")
        ancestor = Call(ancestor, "GetParent")
    end
    Walk(lines, focus, path, DEFAULT_DEPTH, "")
    Store("mouse " .. path, lines)
end

local function Collect(lines, label, ...)
    local values = Pack(...)
    local shown = {}
    for i = 1, values.n do shown[i] = Show(values[i]) end
    table.insert(lines, label .. " " .. table.concat(shown, " "))
end

local function WalkRoot(lines, path, depth)
    local node = Resolve(path)
    if not IsObject(node) then
        table.insert(lines, path .. " missing")
        return
    end
    Walk(lines, node, path, depth, "")
end

local function Environment(lines)
    if GetBuildInfo then Collect(lines, "build", GetBuildInfo()) end
    Collect(lines, "ui w h scale", Call(UIParent, "GetWidth"), Call(UIParent, "GetHeight"), Call(UIParent, "GetEffectiveScale"))
    if GetPhysicalScreenSize then Collect(lines, "screen", GetPhysicalScreenSize()) end
    Collect(lines, "combat", InCombatLockdown())
end

local function DebugAll()
    local lines = {}
    Environment(lines)
    for _, root in ipairs(DEFAULT_ROOTS) do WalkRoot(lines, root[1], root[2]) end
    for _, root in ipairs(CullDebug and CullDebug.watch or {}) do WalkRoot(lines, root.path, root.depth) end
    Store(SNAPSHOT_COMMAND, lines)
end

local function DebugWatch(words)
    local path = words[3]
    if not (path and IsObject(Resolve(path))) then return Fail("no frame at " .. tostring(path)) end
    local depth = math.min(tonumber(words[4]) or DEFAULT_DEPTH, MAX_DEPTH)
    CullDebug = CullDebug or {}
    CullDebug.watch = CullDebug.watch or {}
    for _, root in ipairs(CullDebug.watch) do
        if root.path == path then
            root.depth = depth
            return CullPrint("Debug: watching " .. path .. " at depth " .. depth)
        end
    end
    table.insert(CullDebug.watch, { path = path, depth = depth })
    CullPrint("Debug: watching " .. path .. " at depth " .. depth .. " (" .. #CullDebug.watch .. " watched)")
end

local function DebugUnwatch(words)
    local path = words[3]
    local watch = CullDebug and CullDebug.watch or {}
    for index, root in ipairs(watch) do
        if root.path == path then
            table.remove(watch, index)
            return CullPrint("Debug: stopped watching " .. path)
        end
    end
    Fail("not watching " .. tostring(path))
end

local COMMANDS = {
    tree = DebugTree,
    set = DebugSet,
    eval = DebugEval,
    mouse = DebugMouse,
    watch = DebugWatch,
    unwatch = DebugUnwatch,
}

CullCommands = CullCommands or {}
CullCommands["debug"] = function(_, words, msg)
    if not (words and words[2]) then return DebugAll() end
    local handler = COMMANDS[words[2]:lower()]
    if not handler then
        CullPrint("Debug: (no args = everything) | tree <path> [depth] | set <path> <Method> [args] | eval <expression> | mouse | watch <path> [depth] | unwatch <path>")
        return
    end
    handler(words, msg or "")
end

table.insert(CullFeatures, {
    module = "Debug",
    label = "/cull debug",
    description = "Saves live frame state to a SavedVariable for diagnosing layout problems",
})
-- GENERATED, edit src/modules/debug.lua
