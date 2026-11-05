local _, ns = ...

-- Guarded calls: an error inside one is printed once and kept (the last twenty,
-- in the saved variables) instead of breaking the window around it.

local KEEP = 20
local reported = {}

local function report(label, err)
    local message = label .. ": " .. tostring(err)
    if reported[message] then return end
    reported[message] = true
    print("|cffff4040Frugal's Flight Minigames error|r " .. message)
    local db = ns.db
    if not db then return end
    db.errors = db.errors or {}
    table.insert(db.errors, 1, {
        message = message,
        stack = debugstack and debugstack(3, 12, 0) or nil,
        time = date and date("%Y-%m-%d %H:%M:%S") or nil,
    })
    for i = #db.errors, KEEP + 1, -1 do db.errors[i] = nil end
end

-- The label of the call in progress, read by the one shared error handler
-- (the window guards its per-frame update, so a closure per call would be garbage).
local activeLabel
local function onError(err)
    report(activeLabel, err)
    return err
end

-- Runs fn(...). Returns true and its first result, or false after reporting.
function ns.SafeCall(label, fn, ...)
    local outer = activeLabel
    activeLabel = label
    local ok, result = xpcall(fn, onError, ...)
    activeLabel = outer
    return ok, result
end
