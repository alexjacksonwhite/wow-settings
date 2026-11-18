-- Cull: Shiny
-- Keeps the game's quest item shine on; graphics presets switch it off.

if not (C_CVar and C_CVar.GetCVar and C_CVar.SetCVar and C_Timer) then return end

local CVAR = "outlineModeShowLootEffectWhenDisabled"
local WATCHED = { graphicsquality = true, raidgraphicsquality = true, [CVAR:lower()] = true }
local CHANGE_DELAY = 1
local LOGIN_DELAY = 5

local applying, pendingAfterCombat, scheduled = false, false, false

local function IsEnabled()
    return not (CullShinyDB and CullShinyDB.enabled == false)
end

local function Set(value)
    local current = C_CVar.GetCVar(CVAR)
    if current == nil or current == value then return end
    applying = true
    pcall(C_CVar.SetCVar, CVAR, value)
    applying = false
end

local function Apply()
    if not IsEnabled() then return end
    if InCombatLockdown() then
        pendingAfterCombat = true
        return
    end
    Set("1")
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
f:RegisterEvent("PLAYER_REGEN_ENABLED")
CullRegisterEvent(f, "CVAR_UPDATE")
f:SetScript("OnEvent", function(_, event, name)
    if event == "PLAYER_LOGIN" then
        Apply()
        Schedule(LOGIN_DELAY)
    elseif event == "PLAYER_REGEN_ENABLED" then
        if pendingAfterCombat then
            pendingAfterCombat = false
            Apply()
        end
    elseif not applying and type(name) == "string" and WATCHED[name:lower()] then
        Schedule(CHANGE_DELAY)
    end
end)

CullCommands = CullCommands or {}
CullCommandUsage = CullCommandUsage or {}
CullCommandUsage["shiny"] = "on or off"
CullCommands["shiny"] = function(_, words)
    local action = words[2] and words[2]:lower()
    if action ~= "on" and action ~= "off" then
        return CullPrint("Usage: /cull shiny on or off (" .. (IsEnabled() and "on" or "off") .. ")")
    end
    CullShinyDB = CullShinyDB or {}
    CullShinyDB.enabled = action == "on"
    if action == "on" then
        Apply()
        CullPrint("quest item shine kept on")
    else
        pendingAfterCombat = false
        Set("0")
        CullPrint("quest item shine left alone, restart the game to remove them (/reload is not enough)")
    end
end

table.insert(CullFeatures, {
    module = "Shiny",
    label = "Quest item shine",
    description = "Keeps the game's quest item shine on after graphics presets turn it off. /cull shiny on or off",
})
-- GENERATED, edit src/modules/shiny.lua
