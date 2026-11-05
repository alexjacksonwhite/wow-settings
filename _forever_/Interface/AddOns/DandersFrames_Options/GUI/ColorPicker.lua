


























local DF = DandersFrames
local GUI = DF.GUI
local L = DF.L






local cpDebug = DF:MakeDebugPrinter("COLORPICKER")


local function PickerFrame()
    return GUI:GetColorPickerFrame()
end













local originalSetupColorPickerAndShow = nil
local blizzardPickerHidden = false


local function HideBlizzardPicker()
    if not ColorPickerFrame then return end


    ColorPickerFrame:UnregisterEvent("GLOBAL_MOUSE_DOWN")


    ColorPickerFrame:SetScale(0.001)


    ColorPickerFrame:SetAlpha(0)
    ColorPickerFrame:EnableMouse(false)


    ColorPickerFrame:ClearAllPoints()
    ColorPickerFrame:SetPoint("CENTER", UIParent, "CENTER", 10000, 10000)

    blizzardPickerHidden = true
end



local function SyncColorToBlizzard(r, g, b, a)
    if not ColorPickerFrame:IsShown() then return end

    cpDebug("Syncing to Blizzard:", r, g, b, a)




    if ColorPickerFrame.Content and ColorPickerFrame.Content.ColorPicker then
        ColorPickerFrame.Content.ColorPicker:SetColorRGB(r, g, b)
        if ColorPickerFrame.hasOpacity and a and ColorPickerFrame.Content.ColorPicker.SetColorAlpha then
            ColorPickerFrame.Content.ColorPicker:SetColorAlpha(a)
        end
    end


    if ColorPickerFrame.SetColorRGB then
        ColorPickerFrame:SetColorRGB(r, g, b)
    end
    if ColorPickerFrame.hasOpacity and a and ColorPickerFrame.SetColorAlpha then
        ColorPickerFrame:SetColorAlpha(a)
    end
end



local function ClickBlizzardOKWithColor(r, g, b, a)
    cpDebug("ClickBlizzardOKWithColor called:", r, g, b, a)


    if ColorPickerFrame and ColorPickerFrame.Footer and ColorPickerFrame.Footer.OkayButton then

        blizzardPickerHidden = false


        ColorPickerFrame:RegisterEvent("GLOBAL_MOUSE_DOWN")
        ColorPickerFrame:SetAlpha(1)
        ColorPickerFrame:EnableMouse(true)


        if ColorPickerFrame.Content and ColorPickerFrame.Content.ColorPicker then
            ColorPickerFrame.Content.ColorPicker:SetColorRGB(r, g, b)
            cpDebug("Set Content.ColorPicker RGB:", r, g, b)
            if ColorPickerFrame.hasOpacity and a and ColorPickerFrame.Content.ColorPicker.SetColorAlpha then
                ColorPickerFrame.Content.ColorPicker:SetColorAlpha(a)
                cpDebug("Set Content.ColorPicker Alpha:", a)
            end
        end
        if ColorPickerFrame.SetColorRGB then
            ColorPickerFrame:SetColorRGB(r, g, b)
            cpDebug("Set ColorPickerFrame RGB:", r, g, b)
        end
        if ColorPickerFrame.hasOpacity and a and ColorPickerFrame.SetColorAlpha then
            ColorPickerFrame:SetColorAlpha(a)
            cpDebug("Set ColorPickerFrame Alpha:", a)
        end



        if DF:DebugActive("COLORPICKER") then
            if ColorPickerFrame.GetColorRGB then
                cpDebug("Verify GetColorRGB:", ColorPickerFrame:GetColorRGB())
            end
            if ColorPickerFrame.GetColorAlpha then
                cpDebug("Verify GetColorAlpha:", ColorPickerFrame:GetColorAlpha())
            end
        end


        cpDebug("Clicking OK button")
        ColorPickerFrame.Footer.OkayButton:Click()


        ColorPickerFrame:SetScale(1)
        ColorPickerFrame:ClearAllPoints()
        ColorPickerFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)

        cpDebug("Done")
    else


        DF:DebugWarn("COLORPICKER", "ColorPickerFrame or OkayButton not found")
    end
end


local function ClickBlizzardCancel()
    if ColorPickerFrame and ColorPickerFrame.Footer and ColorPickerFrame.Footer.CancelButton then

        blizzardPickerHidden = false



        ColorPickerFrame:RegisterEvent("GLOBAL_MOUSE_DOWN")
        ColorPickerFrame:SetAlpha(1)
        ColorPickerFrame:EnableMouse(true)



        ColorPickerFrame.Footer.CancelButton:Click()


        ColorPickerFrame:SetScale(1)
        ColorPickerFrame:ClearAllPoints()
        ColorPickerFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end
end











local cleanupInitialized = false
local function EnsurePickerCleanup()
    if cleanupInitialized then return end
    local picker = PickerFrame()
    if not picker then return end
    cleanupInitialized = true
    picker:HookScript("OnHide", function()
        if blizzardPickerHidden then

            if ColorPickerFrame and ColorPickerFrame.Footer and ColorPickerFrame.Footer.CancelButton and ColorPickerFrame:IsShown() then
                ClickBlizzardCancel()
            else

                if ColorPickerFrame then
                    ColorPickerFrame:SetScale(1)
                    ColorPickerFrame:SetAlpha(1)
                    ColorPickerFrame:EnableMouse(true)
                    ColorPickerFrame:RegisterEvent("GLOBAL_MOUSE_DOWN")
                    ColorPickerFrame:ClearAllPoints()
                    ColorPickerFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
                end
                blizzardPickerHidden = false
            end
        end
    end)
end


local function OpenDFColorPickerWithBlizzard(info, useBlizzardAsBackend)
    cpDebug("Opening with Blizzard backend:", useBlizzardAsBackend,
        "r:", info.r, "g:", info.g, "b:", info.b,
        "hasOpacity:", info.hasOpacity, "opacity:", info.opacity)



    local r, g, b = info.r or 1, info.g or 1, info.b or 1
    local a = info.opacity or info.a or 1
    local hasAlpha = info.hasOpacity

    if useBlizzardAsBackend then


        C_Timer.After(0.01, function()
            HideBlizzardPicker()
        end)


        GUI:OpenColorPicker(
            { r = r, g = g, b = b, a = a },
            hasAlpha,

            function(newColor)

                ClickBlizzardOKWithColor(newColor.r, newColor.g, newColor.b, newColor.a)
            end,

            function()
                ClickBlizzardCancel()
            end,

            function(newColor)
                SyncColorToBlizzard(newColor.r, newColor.g, newColor.b, newColor.a)
            end,

            info.dfDefaultColor
        )
    else


        local callbacks = {
            swatchFunc = info.swatchFunc,
            cancelFunc = info.cancelFunc,
            opacityFunc = info.opacityFunc,
            hasOpacity = hasAlpha,
            originalR = r,
            originalG = g,
            originalB = b,
            originalA = a,
        }


        ColorPickerFrame.previousValues = { r = r, g = g, b = b, a = a }























        ColorPickerFrame.swatchFunc  = nil
        ColorPickerFrame.opacityFunc = nil
        ColorPickerFrame.cancelFunc  = nil
        ColorPickerFrame.swatch      = nil


        local function ApplyColor(newColor)

            if ColorPickerFrame.Content and ColorPickerFrame.Content.ColorPicker then
                ColorPickerFrame.Content.ColorPicker:SetColorRGB(newColor.r, newColor.g, newColor.b)
                if callbacks.hasOpacity and ColorPickerFrame.Content.ColorPicker.SetColorAlpha then
                    ColorPickerFrame.Content.ColorPicker:SetColorAlpha(newColor.a)
                end
            end
            if ColorPickerFrame.SetColorRGB then
                ColorPickerFrame:SetColorRGB(newColor.r, newColor.g, newColor.b)
            end
            if callbacks.hasOpacity and ColorPickerFrame.SetColorAlpha then
                ColorPickerFrame:SetColorAlpha(newColor.a)
            end


            if callbacks.swatchFunc then pcall(callbacks.swatchFunc) end
            if callbacks.opacityFunc and callbacks.hasOpacity then pcall(callbacks.opacityFunc) end
        end

        GUI:OpenColorPicker(
            { r = r, g = g, b = b, a = a },
            hasAlpha,

            function(newColor)
                ApplyColor(newColor)
            end,

            function()

                if ColorPickerFrame.Content and ColorPickerFrame.Content.ColorPicker then
                    ColorPickerFrame.Content.ColorPicker:SetColorRGB(callbacks.originalR, callbacks.originalG, callbacks.originalB)
                    if callbacks.hasOpacity and ColorPickerFrame.Content.ColorPicker.SetColorAlpha then
                        ColorPickerFrame.Content.ColorPicker:SetColorAlpha(callbacks.originalA)
                    end
                end
                ColorPickerFrame.previousValues = { r = callbacks.originalR, g = callbacks.originalG, b = callbacks.originalB, a = callbacks.originalA }
                if callbacks.swatchFunc then pcall(callbacks.swatchFunc) end
                if callbacks.opacityFunc and callbacks.hasOpacity then pcall(callbacks.opacityFunc) end
                if callbacks.cancelFunc then pcall(callbacks.cancelFunc) end
            end,

            function(newColor)
                ApplyColor(newColor)
            end,

            info.dfDefaultColor
        )
    end


    EnsurePickerCleanup()
end


local dfColorPickerFlag = false


function GUI:MarkColorPickerCall()
    dfColorPickerFlag = true

    C_Timer.After(0.1, function() dfColorPickerFlag = false end)
end


local function IsFromDandersFrames()
    local result = dfColorPickerFlag
    dfColorPickerFlag = false
    return result
end


local function HookedSetupColorPickerAndShow(self, info)

    if not originalSetupColorPickerAndShow then
        return
    end



    local dfGlobal = DandersFrames
    local db = dfGlobal and dfGlobal.GetGlobalDB and dfGlobal:GetGlobalDB()
    if not db then
        return originalSetupColorPickerAndShow(self, info)
    end

    local isFromDF = IsFromDandersFrames()


    local picker = PickerFrame()
    if picker and picker:IsShown() then
        picker.appliedColor = true
        picker:Hide()
    end

    if isFromDF and db.colorPickerOverride then

        OpenDFColorPickerWithBlizzard(info, false)
    elseif db.colorPickerGlobalOverride then


        if ColorPickerFrame then
            ColorPickerFrame:SetScale(0.001)
        end

        originalSetupColorPickerAndShow(self, info)

        OpenDFColorPickerWithBlizzard(info, true)
    else

        originalSetupColorPickerAndShow(self, info)
    end
end


function GUI:InstallColorPickerHook()
    local installed = false


    if ColorPickerFrame and type(ColorPickerFrame.SetupColorPickerAndShow) == "function" then
        if ColorPickerFrame.SetupColorPickerAndShow ~= HookedSetupColorPickerAndShow then
            originalSetupColorPickerAndShow = ColorPickerFrame.SetupColorPickerAndShow
            ColorPickerFrame.SetupColorPickerAndShow = HookedSetupColorPickerAndShow
            installed = true
        end
    end

    return installed
end

function GUI:UninstallColorPickerHook()

    if ColorPickerFrame and ColorPickerFrame.SetupColorPickerAndShow == HookedSetupColorPickerAndShow and originalSetupColorPickerAndShow then
        ColorPickerFrame.SetupColorPickerAndShow = originalSetupColorPickerAndShow
        originalSetupColorPickerAndShow = nil
    end
end


function GUI:IsColorPickerHookInstalled()
    return ColorPickerFrame and ColorPickerFrame.SetupColorPickerAndShow == HookedSetupColorPickerAndShow or false
end










GUI:InstallColorPickerHook()


DF:RegisterDebugSlash("DFCOLORHOOK", "Color picker hook status / toggle", true, "/dfcolorhook")
SlashCmdList["DFCOLORHOOK"] = function(arg)
    if arg == "on" then
        if GUI:InstallColorPickerHook() then
            DF:Say(L["Color picker hook installed"])
        else
            DF:Err(L["Failed to install hook (already hooked or API not available)"])
        end
    elseif arg == "off" then
        GUI:UninstallColorPickerHook()
        DF:Say(L["Color picker hook removed"])
    elseif arg == "api" then
        local o = DF:Out("Colour Picker", "API surface")


        local function api(label, v)
            o:Field(label, type(v), type(v) == "function" and "good" or "bad")
        end
        o:Section("Globals")
        o:Field("ColorPickerFrame", type(ColorPickerFrame),
            ColorPickerFrame and "good" or "bad")
        if ColorPickerFrame then
            o:Section("ColorPickerFrame")
            api("SetupColorPickerAndShow", ColorPickerFrame.SetupColorPickerAndShow)
            api("Show", ColorPickerFrame.Show)
            api("SetColorRGB", ColorPickerFrame.SetColorRGB)
            api("GetColorRGB", ColorPickerFrame.GetColorRGB)
            api("SetColorAlpha", ColorPickerFrame.SetColorAlpha)
            api("GetColorAlpha", ColorPickerFrame.GetColorAlpha)
            local cp = ColorPickerFrame.Content and ColorPickerFrame.Content.ColorPicker
            if cp then
                o:Section("Content.ColorPicker")
                api("SetColorRGB", cp.SetColorRGB)
                api("GetColorRGB", cp.GetColorRGB)
                api("SetColorAlpha", cp.SetColorAlpha)
                api("GetColorAlpha", cp.GetColorAlpha)
            end
        end
        o:Siblings("colorhook")
    else
        local isInstalled = GUI:IsColorPickerHookInstalled()
        local dfGlobal = DandersFrames


        local db = dfGlobal and dfGlobal.GetGlobalDB and dfGlobal:GetGlobalDB()
        local o = DF:Out("Colour Picker", "hook status")
        o:Field("Hook installed", isInstalled and "yes" or "no", isInstalled and "good" or "neutral")
        o:Field("Midnight API (SetupColorPickerAndShow)",
            ColorPickerFrame and type(ColorPickerFrame.SetupColorPickerAndShow) or "n/a")
        o:Section("Captured originals")

        local capStatus = isInstalled and "bad" or "neutral"
        o:Field("SetupColorPickerAndShow", originalSetupColorPickerAndShow and "captured" or "nil",
            originalSetupColorPickerAndShow and "good" or capStatus)
        o:Section("Settings")
        o:Field("DB available", db and "yes" or "no", db and "good" or "bad")
        if db then
            o:Field("colorPickerOverride", db.colorPickerOverride and "on" or "off",
                db.colorPickerOverride and "good" or "neutral")
            o:Field("colorPickerGlobalOverride", db.colorPickerGlobalOverride and "on" or "off",
                db.colorPickerGlobalOverride and "good" or "neutral")
        end
        o:Hints(L["Tracing is in the debug console - enable the COLORPICKER category."])
        o:Siblings("colorhook")
    end
end
