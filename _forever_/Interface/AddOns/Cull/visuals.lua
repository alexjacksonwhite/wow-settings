-- Cull: Visuals
-- Keeps hidden graphics CVars past the menu caps (grass, zoom, sharpening) applied after login and presets.
-- /cull visuals on, off, status, restart, reset or <group> on|off. Values and sources: docs/visuals.md

if not (C_CVar and C_CVar.GetCVar and C_CVar.SetCVar and C_Timer and ConsoleExec) then return end

local CHANGE_DELAY = 1
local LOGIN_DELAY = 5
local GROUPS = { "grass", "camera", "sharpen", "weather", "fps" }
local DEFAULT_GROUPS = { grass = true, camera = true, sharpen = true, weather = false, fps = false }
local CVARS = {
    { "groundEffectDensity", "256", "grass" },
    { "groundEffectDist", "500", "grass" },
    { "groundEffectFade", "370", "grass" },
    { "cameraDistanceMaxZoomFactor", "4", "camera" },
    { "ResampleAlwaysSharpen", "1", "sharpen" },
    { "weatherDensity", "0", "weather" },
    { "useTargetFPS", "0", "fps" },
    { "useMaxFPS", "1", "fps" },
    { "maxFPS", "120", "fps" },
}

local WATCHED = { graphicsquality = true, raidgraphicsquality = true }
for _, entry in ipairs(CVARS) do WATCHED[entry[1]:lower()] = true end

local applying, pendingAfterCombat, scheduled = false, false, false

local function DB()
    CullVisualsDB = CullVisualsDB or {}
    local db = CullVisualsDB
    if db.enabled == nil then db.enabled = true end
    db.groups = db.groups or {}
    for group, on in pairs(DEFAULT_GROUPS) do
        if db.groups[group] == nil then db.groups[group] = on end
    end
    db.saved, db.applied = db.saved or {}, db.applied or {}
    return db
end

local function Same(a, b)
    return a == b or (tonumber(a) ~= nil and tonumber(a) == tonumber(b))
end

local function PutBack(db, cvar)
    local old, mine = db.saved[cvar], db.applied[cvar]
    if old ~= nil and mine ~= nil and Same(C_CVar.GetCVar(cvar), mine) then
        pcall(C_CVar.SetCVar, cvar, old)
    end
    db.saved[cvar], db.applied[cvar] = nil, nil
end

local function Apply()
    if InCombatLockdown() then
        pendingAfterCombat = true
        return
    end
    pendingAfterCombat = false
    local db = DB()
    applying = true
    for _, entry in ipairs(CVARS) do
        local cvar, value, group = entry[1], entry[2], entry[3]
        local current = C_CVar.GetCVar(cvar)
        if not (db.enabled and db.groups[group]) then
            PutBack(db, cvar)
        elseif current ~= nil and not Same(current, value) then
            local ok = pcall(C_CVar.SetCVar, cvar, value)
            if ok and Same(C_CVar.GetCVar(cvar), value) then
                if db.saved[cvar] == nil then db.saved[cvar] = current end
                db.applied[cvar] = value
                CullLog("visuals", "%s %s -> %s", cvar, current, value)
            else
                CullLog("visuals", "%s refused %s", cvar, value)
            end
        end
    end
    applying = false
end

local function Schedule(delay)
    if scheduled then return end
    scheduled = true
    C_Timer.After(delay, function()
        scheduled = false
        Apply()
    end)
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_LOGOUT")
f:RegisterEvent("PLAYER_REGEN_ENABLED")
CullRegisterEvent(f, "CVAR_UPDATE")
f:SetScript("OnEvent", function(_, event, name)
    if event == "PLAYER_LOGIN" then
        Apply()
        Schedule(LOGIN_DELAY)
    elseif event == "PLAYER_LOGOUT" then
        if not InCombatLockdown() then
            local db = DB()
            for _, entry in ipairs(CVARS) do PutBack(db, entry[1]) end
        end
    elseif event == "PLAYER_REGEN_ENABLED" then
        if pendingAfterCombat then Apply() end
    elseif not applying and type(name) == "string" and WATCHED[name:lower()] then
        Schedule(CHANGE_DELAY)
    end
end)

local function Status(db)
    CullPrint("visuals " .. (db.enabled and "on" or "off"))
    for _, group in ipairs(GROUPS) do
        CullPrint(string.format("  %s %s", group, db.groups[group] and "on" or "off"))
    end
    for _, entry in ipairs(CVARS) do
        local current = C_CVar.GetCVar(entry[1])
        CullPrint(string.format("  %s %s (wanted %s)", entry[1], current or "missing", entry[2]))
    end
end

CullCommands = CullCommands or {}
CullCommandUsage = CullCommandUsage or {}
CullCommandUsage["visuals"] = "on, off, status, restart, reset, <grass|camera|sharpen|weather|fps> on|off"
CullCommands["visuals"] = function(_, words)
    local db, action, state = DB(), words[2] and words[2]:lower(), words[3] and words[3]:lower()
    if action == "on" or action == "off" then
        db.enabled = action == "on"
    elseif action == "reset" then
        db.enabled, db.groups = true, nil
        db = DB()
    elseif action and DEFAULT_GROUPS[action] ~= nil and (state == "on" or state == "off") then
        db.groups[action] = state == "on"
    elseif action == "restart" then
        if InCombatLockdown() then return CullPrint("visuals: restart after combat") end
        return ConsoleExec("gxRestart")
    elseif action ~= "status" then
        return CullPrint("Usage: /cull visuals " .. CullCommandUsage["visuals"])
    end
    Apply()
    Status(db)
    CullPrint("grass and sharpening redraw after /cull visuals restart")
end

table.insert(CullFeatures, {
    module = "Visuals",
    label = "Graphics CVars past the menu",
    description = "Keeps grass density and distance, camera zoom and sharpening above the menu caps. /cull visuals",
})
-- GENERATED, edit src/modules/visuals.lua
