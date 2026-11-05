local addonName, NS = ...




















local MAJOR, MINOR = "DandersUI-1.0", 37
local UI = LibStub:NewLibrary(MAJOR, MINOR)
if not UI then return end



NS.__DandersUI = UI

local setmetatable, rawget, type, error, ipairs, print = setmetatable, rawget, type, error, ipairs, print
local tinsert, tremove, xpcall, geterrorhandler, tostring =
      table.insert, table.remove, xpcall, geterrorhandler, tostring
local pairs, format, sort, concat = pairs, string.format, table.sort, table.concat



local debugprofilestop = debugprofilestop or function() return 0 end



UI.MEDIA = "Interface\\AddOns\\" .. addonName .. "\\Libs\\DandersUI\\Media\\"


UI.MAJOR, UI.MINOR = MAJOR, MINOR
UI.VERSION = MINOR














UI._state = UI._state or {}
UI._priv  = UI._priv or {}




UI.hosts = UI.hosts or {}

local hostMeta = { __index = UI }

local DEFAULT_ACCENT = { r = 0.45, g = 0.45, b = 0.95, a = 1 }





















































function UI:NewHost(name, hooks)
    if type(name) ~= "string" or name == "" then
        error("DandersUI: NewHost needs a consumer name", 2)
    end
    local existing = UI.hosts[name]
    if existing then return existing end
    if type(hooks) ~= "table" then
        error("DandersUI: NewHost(" .. name .. ") needs a hooks table", 2)
    end
    if type(hooks.L) ~= "table" then
        error("DandersUI: NewHost(" .. name .. ") requires hooks.L -- locale is mandatory", 2)
    end

    local host = setmetatable({}, hostMeta)
    host.name = name
    host.hooks = hooks
    host.accent = { r = DEFAULT_ACCENT.r, g = DEFAULT_ACCENT.g, b = DEFAULT_ACCENT.b, a = 1 }
    host.accentListeners = {}
    host._priv = setmetatable({}, { __index = UI._priv })
    UI.hosts[name] = host
    return host
end

function UI:GetHost(name) return UI.hosts[name] end



























local listenerOwners = setmetatable({}, { __mode = "v" })

function UI:SetAccent(r, g, b)
    local a = rawget(self, "accent")
    if not a then error("DandersUI: SetAccent must be called on a host, not on the library", 2) end
    if type(r) == "table" then r, g, b = r.r or r[1], r.g or r[2], r.b or r[3] end
    if not (r and g and b) then return end
    if a.r == r and a.g == g and a.b == b then return end
    a.r, a.g, a.b = r, g, b

    local list = rawget(self, "accentListeners")
    if not list then return end



    local count, n = #list, 0
    for i = 1, count do
        local e = list[i]
        if (not e.hasOwner) or listenerOwners[e] ~= nil then
            n = n + 1
            list[n] = e
        end
    end
    for i = count, n + 1, -1 do list[i] = nil end
    for i = 1, n do
        xpcall(list[i].fn, geterrorhandler(), a)
    end
end

function UI:GetAccent()
    return rawget(self, "accent") or DEFAULT_ACCENT
end






function UI:RegisterAccentListener(fn, owner)
    if type(fn) ~= "function" then return end
    local list = rawget(self, "accentListeners")
    if not list then error("DandersUI: RegisterAccentListener must be called on a host", 2) end
    local entry = { fn = fn }
    if owner ~= nil then
        entry.hasOwner = true
        listenerOwners[entry] = owner
    end
    tinsert(list, entry)
    return entry
end




function UI:UnregisterAccentListener(what)
    if what == nil then return self end
    local list = rawget(self, "accentListeners")
    if not list then return self end
    for i = #list, 1, -1 do
        local e = list[i]
        if e == what or e.fn == what or listenerOwners[e] == what then
            listenerOwners[e] = nil
            tremove(list, i)
        end
    end
    return self
end







function UI:Hook(name)
    local h = rawget(self, "hooks")
    return h and h[name] or nil
end




















local function PerfCall(host, name, fn, ...)
    local p = host.perf





    if name == "onDragStart" then p.drags = {} end
    p.counts[name] = (p.counts[name] or 0) + 1
    local d = p.drags
    if d then d[name] = (d[name] or 0) + 1 end

    local t0 = debugprofilestop()



    local r1, r2, r3, r4, r5 = fn(...)
    p.ms[name] = (p.ms[name] or 0) + (debugprofilestop() - t0)

    if name == "onDragStop" then
        p.lastDrag = d
        p.drags = nil
        p.dragCount = p.dragCount + 1
    end
    return r1, r2, r3, r4, r5
end



function UI:PerfStart()
    local mk = self:Hook("debug")
    local p = { counts = {}, ms = {}, dragCount = 0 }

    p.printer = mk and mk("PERF") or nil
    self.perf = p
    self._perfActive = true
    return p
end



function UI:PerfStop()
    self._perfActive = nil
    return rawget(self, "perf")
end

function UI:PerfReport()
    local p = rawget(self, "perf")
    local printer = p and p.printer
    local emit = printer or function(line) self:Print(line) end
    if not p then
        emit("DandersUI perf: nothing recorded -- call PerfStart first.")
        return
    end

    local rows, totalCalls, totalMs = {}, 0, 0
    for name, n in pairs(p.counts) do
        local ms = p.ms[name] or 0
        rows[#rows + 1] = { name = name, calls = n, ms = ms }
        totalCalls = totalCalls + n
        totalMs = totalMs + ms
    end
    sort(rows, function(a, b) return a.ms > b.ms end)

    emit(format("DandersUI perf (%s)%s -- %d hook calls, %.1fms, %d drag(s)",
        tostring(rawget(self, "name") or "?"),
        rawget(self, "_perfActive") and " [recording]" or " [stopped]",
        totalCalls, totalMs, p.dragCount))
    for _, r in ipairs(rows) do
        emit(format("  %-20s %6d calls  %8.1fms  %7.3fms avg",
            r.name, r.calls, r.ms, r.calls > 0 and (r.ms / r.calls) or 0))
    end



    local last = p.lastDrag
    if last then
        local parts = {}
        for name, n in pairs(last) do parts[#parts + 1] = format("%s x%d", name, n) end
        sort(parts)
        emit("  last drag: " .. (parts[1] and concat(parts, ", ") or "(no hooks fired)"))
    else
        emit("  last drag: none recorded")
    end
end

function UI:Call(name, ...)
    local fn = self:Hook(name)
    if not fn then return nil end



    if rawget(self, "_perfActive") then return PerfCall(self, name, fn, ...) end
    return fn(...)
end

function UI:Print(msg)
    local fn = self:Hook("print")
    if fn then return fn(msg) end
    print(tostring(msg))
end

function UI:Error(msg)
    local fn = self:Hook("error")
    if fn then return fn(msg) end
    geterrorhandler()(tostring(msg))
end
