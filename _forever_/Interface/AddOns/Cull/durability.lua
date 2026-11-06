-- Cull: Durability Frame Position
-- Moves the low-durability indicator to upper-center by writing its anchor into the active Edit Mode
-- layout. DurabilityFrame is an Edit Mode system, so SetPoint on it from here taints Edit Mode.

local OFFSET_RATIO = 0.25
local INITIAL_APPLY_DELAY = 1
local OFFSET_TOLERANCE = 0.5

local function IsUsable()
    return C_EditMode and C_EditMode.GetLayouts and C_EditMode.SaveLayouts and securecall
        and Enum.EditModeSystem and Enum.EditModeSystem.DurabilityFrame ~= nil
        and Enum.EditModeLayoutType ~= nil
end

local function ActiveLayout(layouts)
    local layout = layouts and layouts.layouts and layouts.layouts[layouts.activeLayout]
    if not layout or layout.layoutType == Enum.EditModeLayoutType.Preset then return nil end
    return layout
end

local function DurabilityEntry(layout)
    for _, info in ipairs(layout.systems or {}) do
        if info.system == Enum.EditModeSystem.DurabilityFrame then return info end
    end
end

local function IsAtTarget(anchor, offsetY)
    return anchor and anchor.point == "CENTER" and anchor.relativePoint == "CENTER"
        and anchor.relativeTo == "UIParent" and anchor.offsetX == 0
        and math.abs(anchor.offsetY - offsetY) < OFFSET_TOLERANCE
end

local function ApplyLayout()
    if not IsUsable() or InCombatLockdown() then return end
    if EditModeManagerFrame and EditModeManagerFrame.IsEditModeActive and EditModeManagerFrame:IsEditModeActive() then
        return
    end

    local layouts = C_EditMode.GetLayouts()
    local layout = ActiveLayout(layouts)
    local entry = layout and DurabilityEntry(layout)
    if not entry then return end

    local offsetY = (UIParent:GetHeight() or 0) * OFFSET_RATIO
    if IsAtTarget(entry.anchorInfo, offsetY) then return end

    entry.anchorInfo = {
        point = "CENTER",
        relativeTo = "UIParent",
        relativePoint = "CENTER",
        offsetX = 0,
        offsetY = offsetY,
    }
    entry.isInDefaultPosition = false
    -- securecall keeps the EDIT_MODE_LAYOUTS_UPDATED handlers that fire inside SaveLayouts untainted.
    securecall(C_EditMode.SaveLayouts, layouts)
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:RegisterEvent("DISPLAY_SIZE_CHANGED")
ev:RegisterEvent("UI_SCALE_CHANGED")
ev:RegisterEvent("EDIT_MODE_LAYOUTS_UPDATED")
ev:SetScript("OnEvent", function(_, event)
    if event == "EDIT_MODE_LAYOUTS_UPDATED" then
        C_Timer.After(0, ApplyLayout)
    else
        ApplyLayout()
    end
end)

C_Timer.After(INITIAL_APPLY_DELAY, ApplyLayout)

table.insert(CullFeatures, {
    module = "Core",
    label = "Durability Frame Position",
    description = "Moves default low-durability indicator to upper-center of screen via the Edit Mode layout",
})
-- GENERATED, edit src/modules/durability.lua
