local addonName, NS = ...





























local EXPECTED_MINOR = 37



local UI = NS.__DandersUI or (LibStub and LibStub("DandersUI-1.0", true))



if not UI then
    print("|cffff4040DandersUI_Options:|r base DandersUI library not found -- options UI disabled. Reinstall the addon.")
    return
end









if UI.MINOR ~= EXPECTED_MINOR then
    print(("|cffff4040DandersUI_Options:|r version mismatch -- base DandersUI is minor %s but this options module expects minor %s. Update all addons that embed DandersUI.")
        :format(tostring(UI.MINOR), tostring(EXPECTED_MINOR)))
    NS.__DandersUI = nil
    return
end

NS.__DandersUI = UI
