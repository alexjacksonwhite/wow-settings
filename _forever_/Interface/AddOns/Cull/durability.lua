-- Cull: Default DurabilityFrame Repositioning
-- Moves the default WoW low-durability indicator to upper-center of the screen
-- (between screen middle and top). Combat-safe: DurabilityFrame is non-secure
-- and not combat-protected, so SetPoint/ClearAllPoints work at any time.

local OFFSET_RATIO = 0.25
local INITIAL_APPLY_DELAY = 1

local function ApplyAnchor()
    if not DurabilityFrame then return end
    local h = UIParent:GetHeight() or 0
    local offsetY = h * OFFSET_RATIO
    DurabilityFrame:ClearAllPoints()
    DurabilityFrame:SetPoint("CENTER", UIParent, "CENTER", 0, offsetY)
end

if DurabilityFrame then
    DurabilityFrame:HookScript("OnShow", ApplyAnchor)
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("UPDATE_INVENTORY_DURABILITY")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:RegisterEvent("DISPLAY_SIZE_CHANGED")
ev:RegisterEvent("UI_SCALE_CHANGED")
ev:SetScript("OnEvent", ApplyAnchor)

C_Timer.After(INITIAL_APPLY_DELAY, ApplyAnchor)

table.insert(CullFeatures, {
    module = "Core",
    label = "Durability Frame Position",
    description = "Moves default low-durability indicator to upper-center of screen",
})
-- GENERATED, edit src/modules/durability.lua
