local addonName, DF = ...

















local OPTIONS_ADDON = "DandersFrames_Options"

local LoadAddOn = (C_AddOns and C_AddOns.LoadAddOn) or LoadAddOn
local GetAddOnEnableState = C_AddOns and C_AddOns.GetAddOnEnableState
local DoesAddOnExist = C_AddOns and C_AddOns.DoesAddOnExist






local function CharacterKey()
    local guid = UnitGUID and UnitGUID("player")
    if guid then return guid end
    return (UnitNameUnmodified and UnitNameUnmodified("player")) or (UnitName and UnitName("player"))
end


local function UnavailableReason()
    if DoesAddOnExist and not DoesAddOnExist(OPTIONS_ADDON) then
        return "not installed"
    end
    if GetAddOnEnableState and (GetAddOnEnableState(OPTIONS_ADDON, CharacterKey()) or 0) == 0 then
        return "disabled for this character in the AddOns list"
    end
    return nil
end



function DF:EnsureOptionsLoaded()
    if DF._optionsAddonLoaded then return true end

    local why = UnavailableReason()
    if why then
        DF:Err(("Settings are unavailable: %s is %s."):format(OPTIONS_ADDON, why))
        return false
    end

    local loaded, reason = LoadAddOn(OPTIONS_ADDON)
    if not loaded then


        local text = reason and _G["ADDON_" .. tostring(reason)]
        DF:Err(("Could not load %s (%s)."):format(OPTIONS_ADDON, tostring(type(text) == "string" and text or reason)))
        return false
    end

    DF._optionsAddonLoaded = true
    return true
end








local toggleStub
toggleStub = function()
    if not DF:EnsureOptionsLoaded() then return end
    if DF.ToggleGUI == toggleStub then
        DF:Err(("%s loaded but did not provide the settings panel -- its .toc may be incomplete."):format(OPTIONS_ADDON))
        return
    end
    return DF:ToggleGUI()
end
DF.ToggleGUI = toggleStub











local pickerBoot = CreateFrame("Frame")
pickerBoot:RegisterEvent("PLAYER_ENTERING_WORLD")
pickerBoot:SetScript("OnEvent", function(self, _, isInitialLogin, isReloadingUi)
    if not (isInitialLogin or isReloadingUi) then return end
    self:UnregisterEvent("PLAYER_ENTERING_WORLD")



    local g = DF.GetGlobalDB and DF:GetGlobalDB()
    if g and g.colorPickerGlobalOverride then
        DF:EnsureOptionsLoaded()
    end
end)
