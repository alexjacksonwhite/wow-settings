-- Cull: Screen
-- Reads the physical resolution, UI scale and aspect ratio on demand, so other modules
-- have one place to ask. Nothing is cached: UIParent is not sized until the world loads
-- and the player can change resolution or UI scale at any time.
-- Usage: CullScreen.Get()

local function Get()
    local screen = {
        uiWidth = UIParent:GetWidth(),
        uiHeight = UIParent:GetHeight(),
        uiScale = UIParent:GetEffectiveScale(),
    }
    if GetPhysicalScreenSize then
        screen.physicalWidth, screen.physicalHeight = GetPhysicalScreenSize()
    end
    if screen.uiHeight > 0 then
        screen.aspect = screen.uiWidth / screen.uiHeight
    end
    if screen.physicalHeight and screen.physicalHeight > 0 then
        screen.pixel = screen.uiHeight / screen.physicalHeight
    end
    return screen
end

CullScreen = { Get = Get }
-- GENERATED, edit src/modules/screen.lua
