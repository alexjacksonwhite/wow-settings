local addonName, DF = ...


DandersFrames = DF

















DF.MELEE_SPECS = {
    [250] = true, [251] = true, [252] = true,
    [577] = true, [581] = true,
    [103] = true,
    [255] = true,
    [269] = true,
    [70]  = true,
    [259] = true, [260] = true, [261] = true,
    [263] = true,
    [71]  = true, [72]  = true,
}



DF.MELEE_CLASSES = {
    DEATHKNIGHT = true, DEMONHUNTER = true, ROGUE = true, WARRIOR = true, PALADIN = true,
}







local LSM_Cached = nil
local function GetLSM()
    if not LSM_Cached then
        LSM_Cached = LibStub and LibStub("LibSharedMedia-3.0", true)
    end
    return LSM_Cached
end


local function RegisterCustomMedia()
    local LSM = GetLSM()
    if not LSM then return end
    

    local ALL_LOCALES = LSM.LOCALE_BIT_western + LSM.LOCALE_BIT_koKR + LSM.LOCALE_BIT_ruRU + LSM.LOCALE_BIT_zhCN + LSM.LOCALE_BIT_zhTW
    LSM:Register(LSM.MediaType.FONT, "DF Expressway", "Interface\\AddOns\\DandersFrames\\Fonts\\Expressway.ttf", ALL_LOCALES)
    LSM:Register(LSM.MediaType.FONT, "DF Roboto SemiBold", "Interface\\AddOns\\DandersFrames\\Fonts\\Roboto-SemiBold.ttf", ALL_LOCALES)
    LSM:Register(LSM.MediaType.FONT, "DF Roboto Bold", "Interface\\AddOns\\DandersFrames\\Fonts\\Roboto-Bold.ttf", ALL_LOCALES)


    LSM:Register(LSM.MediaType.FONT, "DF Roboto Mono SemiBold", "Interface\\AddOns\\DandersFrames\\Fonts\\RobotoMono-SemiBold.ttf", ALL_LOCALES)
    LSM:Register(LSM.MediaType.FONT, "DF Roboto Mono Bold", "Interface\\AddOns\\DandersFrames\\Fonts\\RobotoMono-Bold.ttf", ALL_LOCALES)
    

    LSM:Register(LSM.MediaType.STATUSBAR, "DF Flat", "Interface\\Buttons\\WHITE8x8")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Gradient H", "Interface\\AddOns\\DandersFrames\\Media\\DF_Gradient_H")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Gradient V", "Interface\\AddOns\\DandersFrames\\Media\\DF_Gradient_V")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Gradient H Rev", "Interface\\AddOns\\DandersFrames\\Media\\DF_Gradient_H_Rev")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Gradient V Rev", "Interface\\AddOns\\DandersFrames\\Media\\DF_Gradient_V_Rev")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Stripes", "Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Stripes Soft", "Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes_Soft")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Stripes Soft Wide", "Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes_Soft_Wide")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Stripes Sparse", "Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes_Sparse")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Stripes Medium", "Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes_Medium")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Stripes Dense", "Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes_Dense")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Stripes Very Dense", "Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes_Very_Dense")








    LSM:Register(LSM.MediaType.STATUSBAR, "DF Absorb V1", "Interface\\AddOns\\DandersFrames\\Media\\DF_Absorb_V1.png")




    LSM:Register(LSM.MediaType.STATUSBAR, "DF Absorb V1 Medium", "Interface\\AddOns\\DandersFrames\\Media\\DF_Absorb_V1_Medium.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Absorb V1 Wide", "Interface\\AddOns\\DandersFrames\\Media\\DF_Absorb_V1_Wide.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Absorb V1 Wider", "Interface\\AddOns\\DandersFrames\\Media\\DF_Absorb_V1_Wider.png")







    LSM:Register(LSM.MediaType.STATUSBAR, "DF Absorb V2 Plus Small", "Interface\\AddOns\\DandersFrames\\Media\\DF_Absorb_V2_Plus_Small.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Absorb V2 Plus Medium", "Interface\\AddOns\\DandersFrames\\Media\\DF_Absorb_V2_Plus_Medium.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Absorb V2 Plus Large", "Interface\\AddOns\\DandersFrames\\Media\\DF_Absorb_V2_Plus_Large.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Absorb V2 Minus Small", "Interface\\AddOns\\DandersFrames\\Media\\DF_Absorb_V2_Minus_Small.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Absorb V2 Minus Medium", "Interface\\AddOns\\DandersFrames\\Media\\DF_Absorb_V2_Minus_Medium.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Absorb V2 Minus Large", "Interface\\AddOns\\DandersFrames\\Media\\DF_Absorb_V2_Minus_Large.png")




    LSM:Register(LSM.MediaType.STATUSBAR, "DF Layer Diagonal", "Interface\\AddOns\\DandersFrames\\Media\\DF_Layer_Diagonal.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Layer Diagonal HD", "Interface\\AddOns\\DandersFrames\\Media\\DF_Layer_Diagonal_HD.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Layer Dots", "Interface\\AddOns\\DandersFrames\\Media\\DF_Layer_Dots.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Layer Grid", "Interface\\AddOns\\DandersFrames\\Media\\DF_Layer_Grid.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Layer Checker", "Interface\\AddOns\\DandersFrames\\Media\\DF_Layer_Checker.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Layer Shade Top", "Interface\\AddOns\\DandersFrames\\Media\\DF_Layer_Shade_Top.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Layer Shade Bottom", "Interface\\AddOns\\DandersFrames\\Media\\DF_Layer_Shade_Bottom.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Layer Shade Bevel", "Interface\\AddOns\\DandersFrames\\Media\\DF_Layer_Shade_Bevel.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Layer Shade Tube", "Interface\\AddOns\\DandersFrames\\Media\\DF_Layer_Shade_Tube.png")


    LSM:Register(LSM.MediaType.STATUSBAR, "DF Pattern Biohazard V1", "Interface\\AddOns\\DandersFrames\\Media\\DF_Pattern_Biohazard_V1.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Pattern Heart V1", "Interface\\AddOns\\DandersFrames\\Media\\DF_Pattern_Heart_V1.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Pattern Heart V2", "Interface\\AddOns\\DandersFrames\\Media\\DF_Pattern_Heart_V2.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Pattern Minus B V1", "Interface\\AddOns\\DandersFrames\\Media\\DF_Pattern_Minus_B_V1.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Pattern Plus B V1", "Interface\\AddOns\\DandersFrames\\Media\\DF_Pattern_Plus_B_V1.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Pattern Plus B V2", "Interface\\AddOns\\DandersFrames\\Media\\DF_Pattern_Plus_B_V2.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Pattern Plus BG V1", "Interface\\AddOns\\DandersFrames\\Media\\DF_Pattern_Plus_BG_V1.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Pattern Radioactive V1", "Interface\\AddOns\\DandersFrames\\Media\\DF_Pattern_Radioactive_V1.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Pattern Shield V1", "Interface\\AddOns\\DandersFrames\\Media\\DF_Pattern_Shield_V1.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Pattern Star V1", "Interface\\AddOns\\DandersFrames\\Media\\DF_Pattern_Star_V1.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Pattern X B V1", "Interface\\AddOns\\DandersFrames\\Media\\DF_Pattern_X_B_V1.png")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Pattern X B V2", "Interface\\AddOns\\DandersFrames\\Media\\DF_Pattern_X_B_V2.png")


    LSM:Register(LSM.MediaType.STATUSBAR, "DF Smooth", "Interface\\AddOns\\DandersFrames\\Media\\DF_Smooth")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Glossy", "Interface\\AddOns\\DandersFrames\\Media\\DF_Glossy")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Matte", "Interface\\AddOns\\DandersFrames\\Media\\DF_Matte")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Glass", "Interface\\AddOns\\DandersFrames\\Media\\DF_Glass")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Soft", "Interface\\AddOns\\DandersFrames\\Media\\DF_Soft")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Beveled", "Interface\\AddOns\\DandersFrames\\Media\\DF_Beveled")
    LSM:Register(LSM.MediaType.STATUSBAR, "DF Minimalist", "Interface\\AddOns\\DandersFrames\\Media\\DF_Minimalist")


    LSM:Register(LSM.MediaType.BORDER, "DF Glow", "Interface\\AddOns\\DandersFrames\\Media\\DF_Glow")
    LSM:Register(LSM.MediaType.BORDER, "DF Bevel", "Interface\\AddOns\\DandersFrames\\Media\\DF_Bevel")
    LSM:Register(LSM.MediaType.BORDER, "DF Inset", "Interface\\AddOns\\DandersFrames\\Media\\DF_Inset")
    LSM:Register(LSM.MediaType.BORDER, "DF Double", "Interface\\AddOns\\DandersFrames\\Media\\DF_Double")


    LSM:RegisterCallback("LibSharedMedia_Registered", function(_, mediaType)
        if mediaType == LSM.MediaType.FONT then
            if DF.ClearFontCache then
                DF:ClearFontCache()
            end
        end
    end)
end


RegisterCustomMedia()


local registrationFrame = CreateFrame("Frame")
registrationFrame:RegisterEvent("ADDON_LOADED")
registrationFrame:SetScript("OnEvent", function(self, event, loadedAddon)

    RegisterCustomMedia()

    local LSM = GetLSM()
    if LSM then
        self:UnregisterAllEvents()
    end
end)


DF.GetLSM = GetLSM






DF.SharedFonts = {
    ["Fonts\\FRIZQT__.TTF"] = "Friz Quadrata TT",
    ["Fonts\\ARIALN.TTF"] = "Arial Narrow",
    ["Fonts\\skurri.ttf"] = "Skurri",
    ["Fonts\\MORPHEUS.TTF"] = "Morpheus",
    ["Interface\\AddOns\\DandersFrames\\Fonts\\Expressway.ttf"] = "DF Expressway",
    ["Interface\\AddOns\\DandersFrames\\Fonts\\Roboto-SemiBold.ttf"] = "DF Roboto SemiBold",
    ["Interface\\AddOns\\DandersFrames\\Fonts\\Roboto-Bold.ttf"] = "DF Roboto Bold",
}
















local SHIPPED_MEDIA_FILES = {
    "Classic_Curve.tga",
    "DF_Absorb_V1.png",
    "DF_Absorb_V1_Medium.png",
    "DF_Absorb_V1_Medium_Mirror.png",
    "DF_Absorb_V1_Medium_Mirror_Vert.png",
    "DF_Absorb_V1_Medium_Vert.png",
    "DF_Absorb_V1_Mirror.png",
    "DF_Absorb_V1_Mirror_Vert.png",
    "DF_Absorb_V1_Vert.png",
    "DF_Absorb_V1_Wide.png",
    "DF_Absorb_V1_Wide_Mirror.png",
    "DF_Absorb_V1_Wide_Mirror_Vert.png",
    "DF_Absorb_V1_Wide_Vert.png",
    "DF_Absorb_V1_Wider.png",
    "DF_Absorb_V1_Wider_Mirror.png",
    "DF_Absorb_V1_Wider_Mirror_Vert.png",
    "DF_Absorb_V1_Wider_Vert.png",
    "DF_Absorb_V2_Minus_Large.png",
    "DF_Absorb_V2_Minus_Medium.png",
    "DF_Absorb_V2_Minus_Small.png",
    "DF_Absorb_V2_Plus_Large.png",
    "DF_Absorb_V2_Plus_Medium.png",
    "DF_Absorb_V2_Plus_Small.png",
    "DF_AlertBadge.tga",
    "DF_AlertMark.tga",
    "DF_Bevel.tga",
    "DF_Beveled.tga",
    "DF_ColorWheel.tga",
    "DF_Curve_Smooth.tga",
    "DF_Curve_Stops.tga",
    "DF_Double.tga",
    "DF_DPS.tga",
    "DF_ExpireBorder.tga",
    "DF_ExpireBorder_Fill.tga",
    "DF_ExpireBorder_Thick.tga",
    "DF_ExpireBorder_Thin.tga",
    "DF_Glass.tga",
    "DF_Glossy.tga",
    "DF_Glow.tga",
    "DF_Gradient_H.tga",
    "DF_Gradient_H_Rev.tga",
    "DF_Gradient_V.tga",
    "DF_Gradient_V_Rev.tga",
    "DF_Healer.tga",
    "DF_Icon.tga",
    "DF_Inset.tga",
    "DF_Layer_Checker.png",
    "DF_Layer_Diagonal.png",
    "DF_Layer_Diagonal_HD.png",
    "DF_Layer_Diagonal_HD_Mirror.png",
    "DF_Layer_Diagonal_HD_Mirror_Vert.png",
    "DF_Layer_Diagonal_HD_Vert.png",
    "DF_Layer_Diagonal_Mirror.png",
    "DF_Layer_Diagonal_Mirror_Vert.png",
    "DF_Layer_Diagonal_Vert.png",
    "DF_Layer_Dots.png",
    "DF_Layer_Grid.png",
    "DF_Layer_Shade_Bevel.png",
    "DF_Layer_Shade_Bevel_Vert.png",
    "DF_Layer_Shade_Bottom.png",
    "DF_Layer_Shade_Bottom_Vert.png",
    "DF_Layer_Shade_Top.png",
    "DF_Layer_Shade_Top_Vert.png",
    "DF_Layer_Shade_Tube.png",
    "DF_Layer_Shade_Tube_Vert.png",
    "DF_Matte.tga",
    "DF_Minimalist.tga",
    "DF_OuterGlow.tga",
    "DF_Pattern_Biohazard_V1.png",
    "DF_Pattern_Heart_V1.png",
    "DF_Pattern_Heart_V2.png",
    "DF_Pattern_Minus_B_V1.png",
    "DF_Pattern_Plus_B_V1.png",
    "DF_Pattern_Plus_B_V2.png",
    "DF_Pattern_Plus_BG_V1.png",
    "DF_Pattern_Radioactive_V1.png",
    "DF_Pattern_Shield_V1.png",
    "DF_Pattern_Star_V1.png",
    "DF_Pattern_X_B_V1.png",
    "DF_Pattern_X_B_V2.png",
    "DF_Ring.tga",
    "DF_Smooth.tga",
    "DF_Soft.tga",
    "DF_SquareBorder.tga",
    "DF_SquareRing.tga",
    "DF_Stripes.tga",
    "DF_Stripes_Dense.tga",
    "DF_Stripes_Medium.tga",
    "DF_Stripes_Soft.tga",
    "DF_Stripes_Soft_Wide.tga",
    "DF_Stripes_Sparse.tga",
    "DF_Stripes_Very_Dense.tga",
    "DF_Tank.tga",
    "Icons\\add.png",
    "Icons\\check.png",
    "Icons\\chevron_right.png",
    "Icons\\close.png",
    "Icons\\content_copy.png",
    "Icons\\delete.png",
    "Icons\\dot.png",
    "Icons\\download.png",
    "Icons\\edit.png",
    "Icons\\edit_square.png",
    "Icons\\expand_more.png",
    "Icons\\filter_alt.png",
    "Icons\\filter_list.png",
    "Icons\\info.png",
    "Icons\\keyboard.png",
    "Icons\\lock.png",
    "Icons\\lock_open.png",
    "Icons\\menu.png",
    "Icons\\mouse.png",
    "Icons\\notes.png",
    "Icons\\preview.png",
    "Icons\\preview_off.png",
    "Icons\\refresh.png",
    "Icons\\remove.png",
    "Icons\\reorder.png",
    "Icons\\save.png",
    "Icons\\search.png",
    "Icons\\settings.png",
    "Icons\\star.png",
    "Icons\\sync.png",
    "Icons\\sync_disabled.png",
    "Icons\\upload.png",
    "Icons\\visibility.png",
    "Icons\\visibility_off.png",
    "Icons\\warning.png",
    "Icons\\widget_small.png",
}







DF.TILED_COMPANION_BASE = {}

DF.SHIPPED_MEDIA = {}




DF.SHIPPED_MEDIA_FILENAME = {}
for _, name in ipairs(SHIPPED_MEDIA_FILES) do
    local lower = name:lower()
    local stem = lower:gsub("%.%w+$", "")
    DF.SHIPPED_MEDIA[lower] = true
    DF.SHIPPED_MEDIA[stem] = true
    DF.SHIPPED_MEDIA_FILENAME[stem] = lower
end


DF.SharedTextures = {
    ["Solid"] = "Solid (No Texture)",
    ["Interface\\TargetingFrame\\UI-StatusBar"] = "Blizzard",
    ["Interface\\Buttons\\WHITE8x8"] = "Flat",
    ["Interface\\RaidFrame\\Raid-Bar-Hp-Fill"] = "Raid",
    ["Interface\\AddOns\\DandersFrames\\Media\\DF_Gradient_H"] = "DF Gradient H",
    ["Interface\\AddOns\\DandersFrames\\Media\\DF_Gradient_V"] = "DF Gradient V",
    ["Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes"] = "DF Stripes",
    ["Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes_Soft"] = "DF Stripes Soft",
    ["Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes_Soft_Wide"] = "DF Stripes Soft Wide",
    ["Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes_Sparse"] = "DF Stripes Sparse",
    ["Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes_Medium"] = "DF Stripes Medium",
    ["Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes_Dense"] = "DF Stripes Dense",
    ["Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes_Very_Dense"] = "DF Stripes Very Dense",

    ["Interface\\AddOns\\DandersFrames\\Media\\DF_Absorb_V1.png"] = "DF Absorb V1",
    ["Interface\\AddOns\\DandersFrames\\Media\\DF_Absorb_V1_Medium.png"] = "DF Absorb V1 Medium",
    ["Interface\\AddOns\\DandersFrames\\Media\\DF_Absorb_V1_Wide.png"] = "DF Absorb V1 Wide",
    ["Interface\\AddOns\\DandersFrames\\Media\\DF_Absorb_V1_Wider.png"] = "DF Absorb V1 Wider",
    ["Interface\\AddOns\\DandersFrames\\Media\\DF_Absorb_V2_Plus_Small.png"] = "DF Absorb V2 Plus Small",
    ["Interface\\AddOns\\DandersFrames\\Media\\DF_Absorb_V2_Plus_Medium.png"] = "DF Absorb V2 Plus Medium",
    ["Interface\\AddOns\\DandersFrames\\Media\\DF_Absorb_V2_Plus_Large.png"] = "DF Absorb V2 Plus Large",
    ["Interface\\AddOns\\DandersFrames\\Media\\DF_Absorb_V2_Minus_Small.png"] = "DF Absorb V2 Minus Small",
    ["Interface\\AddOns\\DandersFrames\\Media\\DF_Absorb_V2_Minus_Medium.png"] = "DF Absorb V2 Minus Medium",
    ["Interface\\AddOns\\DandersFrames\\Media\\DF_Absorb_V2_Minus_Large.png"] = "DF Absorb V2 Minus Large",
}




function DF:GetFontList()



    local list = {}
    local LSM = GetLSM()
    
    if LSM then

        local fonts = LSM:List("font")
        for _, name in ipairs(fonts) do
            list[name] = name
        end
    else

        for path, name in pairs(DF.SharedFonts) do
            list[name] = name
        end
    end
    
    return list
end


function DF:GetFontPath(fontName)
    if not fontName then return "Fonts\\FRIZQT__.TTF" end
    

    if fontName:find("\\") or fontName:find("/") then
        return fontName
    end
    

    local LSM = GetLSM()
    if LSM then
        return LSM:Fetch("font", fontName)
    end
    

    return "Fonts\\FRIZQT__.TTF"
end


function DF:GetFontNameFromPath(fontValue)
    if not fontValue then return nil end
    
    local list = DF:GetFontList()
    

    if list[fontValue] then
        return fontValue
    end
    

    if fontValue:find("\\") or fontValue:find("/") then
        local LSM = GetLSM()
        if LSM then
            local fonts = LSM:List("font")
            for _, name in ipairs(fonts) do
                local registeredPath = LSM:Fetch("font", name)
                if registeredPath then

                    local normRegistered = registeredPath:lower():gsub("/", "\\")
                    local normInput = fontValue:lower():gsub("/", "\\")
                    if normRegistered == normInput then
                        return name
                    end

                    local regFilename = registeredPath:match("([^/\\]+)$")
                    local inputFilename = fontValue:match("([^/\\]+)$")
                    if regFilename and inputFilename and regFilename:lower() == inputFilename:lower() then
                        return name
                    end
                end
            end
        end
        

        local filename = fontValue:match("([^/\\]+)$")
        if filename then
            return filename:gsub("%.[tT][tT][fF]$", ""):gsub("%.[oO][tT][fF]$", "")
        end
    end
    
    return fontValue
end






local fontFamilies = {}


DF.fontFamilyGen = 0




local outlineParseMemo = {}


function DF:ClearFontCache()

    wipe(fontFamilies)
    DF.fontFamilyGen = DF.fontFamilyGen + 1
end


local alphabets = {"roman", "korean", "simplifiedchinese", "traditionalchinese", "russian"}


local locale = GetLocale()
local userAlphabet = "roman"
if locale == "koKR" then
    userAlphabet = "korean"
elseif locale == "zhCN" then
    userAlphabet = "simplifiedchinese"
elseif locale == "zhTW" then
    userAlphabet = "traditionalchinese"
elseif locale == "ruRU" then
    userAlphabet = "russian"
end




local fontAlphabetSupport = {



    ["Fonts\\FRIZQT__.TTF"] = {"roman", "russian"},
    ["Fonts\\ARIALN.TTF"] = {"roman", "russian"},
    ["Fonts\\MORPHEUS.TTF"] = {"roman"},
    ["Fonts\\SKURRI.TTF"] = {"roman"},
    

    ["Interface\\AddOns\\DandersFrames\\Fonts\\Expressway.ttf"] = {"roman"},
    ["Interface\\AddOns\\DandersFrames\\Fonts\\Roboto-SemiBold.ttf"] = {"roman", "russian"},
    ["Interface\\AddOns\\DandersFrames\\Fonts\\Roboto-Bold.ttf"] = {"roman", "russian"},
}



function DF:RegisterFontAlphabetSupport(fontPath, supportedAlphabets)
    if not fontPath or not supportedAlphabets then return end
    local normalizedPath = fontPath:lower():gsub("/", "\\")
    fontAlphabetSupport[normalizedPath] = supportedAlphabets

    wipe(fontFamilies)
    DF.fontFamilyGen = DF.fontFamilyGen + 1
end


local function FontSupportsAlphabet(fontPath, alphabet)
    if not fontPath or not alphabet then return false end
    

    local normalizedPath = fontPath:lower():gsub("/", "\\")
    

    for knownPath, supportedAlphabets in pairs(fontAlphabetSupport) do
        if normalizedPath == knownPath:lower() then
            for _, supported in ipairs(supportedAlphabets) do
                if supported == alphabet then
                    return true
                end
            end
            return false
        end
    end
    


    return alphabet == "roman"
end


local BASE_FONT_SIZE = 12



local fontValidationFrame = CreateFrame("Frame")
fontValidationFrame:Hide()
local fontValidationString = fontValidationFrame:CreateFontString(nil, "OVERLAY")











local preloadedFonts = {}
local function PreloadFont(fontPath)
    if not fontPath or preloadedFonts[fontPath] then return end
    preloadedFonts[fontPath] = true

    pcall(fontValidationString.SetFont, fontValidationString, fontPath, 12, "")
end



local function GetFontFamilyMembers(customFontPath, outline, size)
    local members = {}
    local coreFont = GameFontNormal
    size = size or BASE_FONT_SIZE
    

    if not coreFont or not coreFont.GetFontObjectForAlphabet then
        return nil
    end
    
    for _, alphabet in ipairs(alphabets) do
        local forAlphabet = coreFont:GetFontObjectForAlphabet(alphabet)
        if not forAlphabet then
            return nil
        end
        local blizzFile, _, _ = forAlphabet:GetFont()
        if not blizzFile then
            return nil
        end
        

        if FontSupportsAlphabet(customFontPath, alphabet) then

            table.insert(members, {
                alphabet = alphabet,
                file = customFontPath,
                height = size,
                flags = outline,
            })
        else

            table.insert(members, {
                alphabet = alphabet,
                file = blizzFile,
                height = size,
                flags = outline,
            })
        end
    end
    
    return members
end












local function QuantizeFontSize(size)
    size = tonumber(size) or BASE_FONT_SIZE
    return math.floor(size * 2 + 0.5) / 2
end











local fontKeyMemo = {}
local function FontFamilyKey(fontPath, outline, useShadow, quantizedSize)
    local p = fontPath or "default"
    local byOutline = fontKeyMemo[p]
    if not byOutline then byOutline = {}; fontKeyMemo[p] = byOutline end
    local o = outline or ""
    local bySize = byOutline[o]
    if not bySize then bySize = {}; byOutline[o] = bySize end
    local byShadow = bySize[quantizedSize]
    if not byShadow then byShadow = {}; bySize[quantizedSize] = byShadow end
    local sh = useShadow and true or false
    local key = byShadow[sh]
    if not key then
        key = p:lower() .. "|" .. o .. "|" .. tostring(quantizedSize) .. "|" .. (sh and "shadow" or "noshadow")
        byShadow[sh] = key
    end
    return key
end
local fontFamilyCounter = 0
local function GetOrCreateFontFamily(fontPath, outline, useShadow, size)

    if not CreateFontFamily then
        return nil
    end
    size = QuantizeFontSize(size)

    local key = FontFamilyKey(fontPath, outline, useShadow, size)
    
    if fontFamilies[key] then
        return fontFamilies[key]
    end
    

    local members = GetFontFamilyMembers(fontPath, outline or "", size)
    if not members then
        return nil
    end
    


    for _, member in ipairs(members) do
        if member.file and fontValidationString then
            pcall(function()
                fontValidationString:SetFont(member.file, 12, "")
            end)
        end
    end
    

    fontFamilyCounter = fontFamilyCounter + 1
    local globalName = "DFFont" .. fontFamilyCounter
    

    local success, fontFamily = pcall(CreateFontFamily, globalName, members)
    
    if success and fontFamily then
        fontFamily:SetTextColor(1, 1, 1)
        

        if useShadow then

            local db
            if DF.GetDB then
                db = DF:GetDB()
            elseif DF.db then
                local mode = (DF.GUI and DF.GUI.SelectedMode) or "party"
                db = DF.db[mode]
            end
            local shadowX = db and db.fontShadowOffsetX or 1
            local shadowY = db and db.fontShadowOffsetY or -1
            local shadowColor = db and db.fontShadowColor or {r = 0, g = 0, b = 0, a = 1}
            for _, alphabet in ipairs(alphabets) do
                local fontObj = fontFamily:GetFontObjectForAlphabet(alphabet)
                if fontObj then
                    fontObj:SetShadowOffset(shadowX, shadowY)
                    fontObj:SetShadowColor(shadowColor.r or 0, shadowColor.g or 0, shadowColor.b or 0, shadowColor.a or 1)
                end
            end
        end
        
        fontFamilies[key] = globalName
        return globalName
    end

    return nil
end








function DF:GetSettingsFontFamilyName(fontPath, outline, size)
    return GetOrCreateFontFamily(fontPath, outline or "", false, size)
end





function DF:RefreshFontFamilyShadows()
    if not CreateFontFamily then return end
    local db = (DF.GetDB and DF:GetDB())
        or (DF.db and DF.db[(DF.GUI and DF.GUI.SelectedMode) or "party"])
    local shadowX = (db and db.fontShadowOffsetX) or 1
    local shadowY = (db and db.fontShadowOffsetY) or -1
    local sc = (db and db.fontShadowColor) or {r = 0, g = 0, b = 0, a = 1}
    for key, globalName in pairs(fontFamilies) do

        if key:sub(-7) == "|shadow" then
            local fam = _G[globalName]
            if fam and fam.GetFontObjectForAlphabet then
                for _, alphabet in ipairs(alphabets) do
                    local fontObj = fam:GetFontObjectForAlphabet(alphabet)
                    if fontObj then
                        fontObj:SetShadowOffset(shadowX, shadowY)
                        fontObj:SetShadowColor(sc.r or 0, sc.g or 0, sc.b or 0, sc.a or 1)
                    end
                end
            end
        end
    end
end

function DF:GetTextureList(includeSolid)
    local list = {}
    local LSM = GetLSM()
    

    if includeSolid then
        list["Solid"] = "Solid (No Texture)"
    end
    
    if LSM then

        local textures = LSM:List(LSM.MediaType.STATUSBAR)
        for _, name in ipairs(textures) do
            local path = LSM:Fetch(LSM.MediaType.STATUSBAR, name)
            if path then
                list[path] = name
            end
        end
    else

        for k, v in pairs(DF.SharedTextures) do
            if k ~= "Solid" or includeSolid then
                list[k] = v
            end
        end
    end

    return list
end





function DF:GetBorderList()
    local list = {}
    local LSM = GetLSM()
    if LSM then
        for _, name in ipairs(LSM:List(LSM.MediaType.BORDER)) do
            list[name] = name
        end
    end
    return list
end



function DF:GetBorderTexturePath(key)
    if not key or key == "SOLID" or key == "" then return nil end
    local LSM = GetLSM()
    if LSM then
        return LSM:Fetch(LSM.MediaType.BORDER, key)
    end
    return nil
end


function DF:GetTextureNameFromPath(texturePath)
    if not texturePath then return nil end
    

    if texturePath == "Solid" then
        return "Solid (No Texture)"
    end
    

    local list = DF:GetTextureList()
    if list[texturePath] then
        return list[texturePath]
    end
    

    local normalizedPath = texturePath:gsub("/", "\\")
    if list[normalizedPath] then
        return list[normalizedPath]
    end
    

    normalizedPath = texturePath:gsub("\\", "/")
    if list[normalizedPath] then
        return list[normalizedPath]
    end
    

    local lowerPath = texturePath:lower()
    for path, name in pairs(list) do
        if path:lower() == lowerPath then
            return name
        end
    end
    

    local strippedPath = texturePath:gsub("^[Ii]nterface[/\\]", ""):lower()
    for path, name in pairs(list) do
        local strippedListPath = path:gsub("^[Ii]nterface[/\\]", ""):lower()
        if strippedPath == strippedListPath then
            return name
        end
    end
    

    local LSM = GetLSM()
    if LSM then
        local textures = LSM:List(LSM.MediaType.STATUSBAR)
        for _, name in ipairs(textures) do
            local registeredPath = LSM:Fetch(LSM.MediaType.STATUSBAR, name)
            if registeredPath then
                local normRegistered = registeredPath:lower():gsub("/", "\\")
                local normInput = texturePath:lower():gsub("/", "\\")
                if normRegistered == normInput then
                    return name
                end

                local regFilename = registeredPath:match("([^/\\]+)$")
                local inputFilename = texturePath:match("([^/\\]+)$")
                if regFilename and inputFilename and regFilename:lower() == inputFilename:lower() then
                    return name
                end
            end
        end
    end
    

    local filename = texturePath:match("([^/\\]+)$")
    if filename then
        return filename
    end
    
    return nil
end





function DF:GetSoundList()


    local list = {}
    local LSM = GetLSM()
    if LSM then
        local sounds = LSM:List(LSM.MediaType.SOUND)
        for _, name in ipairs(sounds) do
            if type(LSM:Fetch(LSM.MediaType.SOUND, name)) == "string" then
                list[name] = name
            end
        end
    end
    return list
end

function DF:GetSoundPath(soundName)
    if not soundName then return nil end

    if soundName:find("\\") or soundName:find("/") then
        return soundName
    end
    local LSM = GetLSM()
    if LSM then
        local path = LSM:Fetch(LSM.MediaType.SOUND, soundName)
        if type(path) == "string" and path ~= "" then
            return path
        end
        return nil
    end
    return nil
end



local FALLBACK_FONT = "Fonts\\FRIZQT__.TTF"














function DF:OutlineFlag(stored)
    if type(stored) ~= "string" then return "NONE" end
    local rest = stored:match("^SHADOW;(.*)$")
    if rest then stored = rest end
    if stored == "" or stored == "SHADOW" then return "NONE" end
    return stored
end


function DF:OutlineHasShadow(stored)
    if type(stored) ~= "string" then return stored == true end
    return stored == "SHADOW" or stored:match("^SHADOW;") ~= nil
end


function DF:ComposeOutline(flag, shadow)
    if not flag or flag == "" then flag = "NONE" end
    if shadow then return "SHADOW;" .. flag end
    return flag
end




local function setFontObjectPair(fontString, familyObject)
    fontString:SetFontObject(GameFontNormal)
    fontString:SetFontObject(familyObject)
end



local function rerenderText(fontString)
    local text = fontString:GetText()
    if not (issecretvalue and issecretvalue(text)) and text then
        fontString:SetText("")
        fontString:SetText(text)
    end
end

function DF:SafeSetFont(fontString, fontNameOrPath, fontSize, outline)
    if not fontString then return false end






    if type(fontNameOrPath) ~= "string" then fontNameOrPath = nil end
    fontSize = tonumber(fontSize) or 10
    if fontSize <= 0 then fontSize = 10 end
    if outline == true then
        outline = "SHADOW"
    elseif type(outline) ~= "string" then
        outline = ""
    end












    local parsed = outlineParseMemo[outline]
    if not parsed then
        local shadow, flags = false, outline
        local rest = outline:match("^SHADOW;(.*)$")
        if rest then
            shadow, flags = true, rest
        elseif outline == "SHADOW" then
            shadow, flags = true, ""
        end

        if flags == "NONE" then flags = "" end

        parsed = {
            shadow = shadow,
            flags  = flags,
            slug   = (flags == "") and "SLUG" or (flags .. ", SLUG"),
        }
        outlineParseMemo[outline] = parsed
    end
    local useShadow = parsed.shadow
    outline = parsed.flags

    local actualOutline = outline






    local useSlug = DF.db and DF.db.fontSlug
        and not useShadow
        and (actualOutline == "" or actualOutline == "OUTLINE")
    if useSlug then


        actualOutline = parsed.slug
    end
    local scaleModes = Enum and Enum.FontStringScaleAnimationMode
    if fontString.SetScaleAnimationMode and scaleModes then
        fontString:SetScaleAnimationMode(useSlug and scaleModes.Vertex or scaleModes.FontSize)
    end

    local LSM = GetLSM()
    local fontPath
    

    if fontNameOrPath and (fontNameOrPath:find("\\") or fontNameOrPath:find("/")) then
        fontPath = fontNameOrPath
    elseif LSM and fontNameOrPath then

        fontPath = LSM:Fetch("font", fontNameOrPath)
    end
    

    if not fontPath then
        fontPath = FALLBACK_FONT
    end
    

    PreloadFont(fontPath)
    

    local fontFamilyName = GetOrCreateFontFamily(fontPath, actualOutline, useShadow, fontSize)

    if fontFamilyName and _G[fontFamilyName] then





        local ok = pcall(setFontObjectPair, fontString, _G[fontFamilyName])
        if not ok then




            fontFamilies[FontFamilyKey(fontPath, actualOutline, useShadow, QuantizeFontSize(fontSize))] = nil
            DF.fontFamilyGen = DF.fontFamilyGen + 1
        else




            fontString:SetTextScale(1)

















            pcall(rerenderText, fontString)






            return true
        end
    end
    

    local success = fontString:SetFont(fontPath, fontSize, actualOutline)
    

    if fontString.SetTextScale then
        fontString:SetTextScale(1)
    end
    
    if not success then

        fontString:SetFont(FALLBACK_FONT, fontSize, actualOutline)
    end
    

    if useShadow then

        local db
        if DF.GetDB then
            db = DF:GetDB()
        elseif DF.db then
            local mode = (DF.GUI and DF.GUI.SelectedMode) or "party"
            db = DF.db[mode]
        end
        local shadowX = db and db.fontShadowOffsetX or 1
        local shadowY = db and db.fontShadowOffsetY or -1
        local shadowColor = db and db.fontShadowColor or {r = 0, g = 0, b = 0, a = 1}
        fontString:SetShadowOffset(shadowX, shadowY)
        fontString:SetShadowColor(shadowColor.r or 0, shadowColor.g or 0, shadowColor.b or 0, shadowColor.a or 1)
    else
        fontString:SetShadowOffset(0, 0)
    end
    
    return success
end







DF.GlobalDefaults = {
    notifyOutdated = true,



    pageTips = "show",



    showLoginMessage = true,





    colorPickerOverride = true,
    colorPickerGlobalOverride = false,





    auraDurationUpdateInterval = "NORMAL",






    durationColorByTimeBreakpoints = {






        { threshold = 9, color = { r = 0.373, g = 0.878, b = 0.373 } },
        { threshold = 6, color = { r = 1.0,   g = 0.824, b = 0.239 } },
        { threshold = 3, color = { r = 1.0,   g = 0.596, b = 0.22  } },
        { threshold = 0, color = { r = 0.969, g = 0.333, b = 0.333 } },
    },





    durationColorByPercentBreakpoints = {




        { threshold = 75, color = { r = 0.373, g = 0.878, b = 0.373 } },
        { threshold = 50, color = { r = 1.0,   g = 0.824, b = 0.239 } },
        { threshold = 25, color = { r = 1.0,   g = 0.596, b = 0.22  } },
        { threshold = 0,  color = { r = 0.969, g = 0.333, b = 0.333 } },
    },






    durationTextColorSmooth = true,
    durationTextColorScale  = "PERCENT",









}









DF.DispelDefaultColors = {
    Magic   = { r = 0.2, g = 0.6, b = 1.0 },
    Curse   = { r = 0.6, g = 0.0, b = 1.0 },
    Disease = { r = 0.6, g = 0.4, b = 0.0 },
    Poison  = { r = 0.0, g = 0.6, b = 0.0 },
    Bleed   = { r = 0.8, g = 0.0, b = 0.0 },
    Enrage  = { r = 0.8, g = 0.0, b = 0.0 },
    None    = { r = 0.0, g = 0.0, b = 0.0 },
}

DF.PartyDefaults = {

    fontShadowOffsetX = 1,
    fontShadowOffsetY = -1,
    fontShadowColor = {r = 0, g = 0, b = 0, a = 1},


    absorbBarAnchor = "TOPRIGHT",
    absorbBarAttachedClampMode = 1,
    absorbBarBackgroundColor = {r = 0, g = 0, b = 0, a = 1},
    absorbBarBreakout = 0,
    absorbBarBlendMode = "BLEND",
    absorbBarColor = {r = 0, g = 0.83529418706894, b = 1, a = 0.80208319425583},
    absorbBarFrameLevel = 11,
    absorbBarHeight = 7,
    absorbBarMode = "ATTACHED_OVERFLOW",
    absorbBarOrientation = "HORIZONTAL",
    absorbBarOverlayReverse = false,
    absorbBarOvershieldAlpha = 0.8,
    absorbBarOvershieldColor = nil,
    absorbBarOvershieldReverse = false,
    absorbBarOvershieldStyle = "SPARK",
    absorbBarReverse = false,
    absorbBarShowOvershield = false,





    absorbBarTexture = "Interface\\AddOns\\DandersFrames\\Media\\DF_Absorb_V1.png",
    absorbBarWidth = 46,
    absorbBarX = 0,
    absorbBarY = 0,


    afkIconAlpha = 0.8,
    afkIconAnchor = "CENTER",
    afkIconEnabled = true,
    afkIconFrameLevel = 30,
    afkIconHideInCombat = true,
    afkIconScale = 0.7,
    afkIconShowText = false,
    afkIconShowTimer = true,
    afkIconText = "AFK",
    afkIconTextColor = {r = 1, g = 0.5, b = 0, a = 1},
    afkIconTimerColor = {r = 1, g = 0.5, b = 0, a = 1},




    afkIconTimerFontSize = 16,
    afkIconTimerX = 0,
    afkIconTimerY = 1,
    afkIconX = 0,
    afkIconY = 0,


    aggroColorHighThreat = {r = 1, g = 1, b = 0.47},
    aggroColorHighestThreat = {r = 1, g = 0.6, b = 0},
    aggroColorTanking = {r = 1, g = 0, b = 0},






    aggroHighlightFrameLevel = 75,
    aggroHighlightAlpha = 0.7500000596046448,
    aggroHighlightInset = 0,
    aggroHighlightMode = "GLOW",
    aggroHighlightThickness = 1,
    aggroOnlyTanking = false,
    aggroHideOnTanks = false,
    aggroUseCustomColors = false,







    anchorX = 0,
    anchorY = -325,









    position = { point = "CENTER", x = 0, y = -325 },


    backgroundClassAlpha = 1,
    backgroundColor = {r = 0.5137255191802979, g = 0.5137255191802979, b = 0.5137255191802979, a = 0.7531240582466125},
    backgroundColorMode = "CUSTOM",
    backgroundMode = "BACKGROUND",
    backgroundTexture = "Interface\\AddOns\\DandersFrames\\Media\\DF_Minimalist",
    missingHealthClassAlpha = 0.8,
    missingHealthColor = {r = 0.5, g = 0, b = 0, a = 0.8},
    missingHealthColorHigh = {r = 0.05098039656877518, g = 1, b = 0, a = 1},
    missingHealthColorHighUseClass = false,
    missingHealthColorHighWeight = 1,
    missingHealthColorLow = {r = 1, g = 0, b = 0, a = 1},
    missingHealthColorLowUseClass = false,
    missingHealthColorLowWeight = 2,
    missingHealthColorMedium = {r = 1, g = 1, b = 0, a = 1},
    missingHealthColorMediumUseClass = false,
    missingHealthColorMediumWeight = 2,



    missingHealthColorStops = {
        { threshold = 0,   color = {r = 1, g = 0, b = 0, a = 1}, useClass = false },
        { threshold = 50,  color = {r = 1, g = 1, b = 0, a = 1}, useClass = false },
        { threshold = 100, color = {r = 0.05098039656877518, g = 1, b = 0, a = 1}, useClass = false },
    },
    missingHealthColorMode = "CUSTOM",
    missingHealthGradientAlpha = 0.8,
    missingHealthTexture = "Interface\\AddOns\\DandersFrames\\Media\\DF_Minimalist",









    frameBorderBlendMode = "BLEND",
    frameBorderColor = {r = 0, g = 0, b = 0, a = 1},
    frameBorderGradientDirection = "HORIZONTAL",
    frameBorderGradientEnabled = false,
    frameBorderGradientEndColor = {r = 0.5, g = 0.5, b = 0.5, a = 1},
    frameBorderGradientStartColor = {r = 0, g = 0, b = 0, a = 1},
    frameBorderInset = 0,
    frameBorderOffsetX = 0,
    frameBorderOffsetY = 0,
    frameBorderShadowColor = {r = 0, g = 0, b = 0, a = 0.8},
    frameBorderShadowEnabled = false,
    frameBorderShadowOffsetX = 1,
    frameBorderShadowOffsetY = -1,
    frameBorderShadowSize = 1,
    frameBorderSize = 1,
    frameBorderStyle = "SOLID",
    frameBorderTexture = "SOLID",
    frameBorderUseClassColor = false,
    frameShowBorder = true,




    frameBorderColorSource = "STATIC",










    buffAlpha = 1,
    buffAnchor = "BOTTOMRIGHT",
    buffShowBorder = true,
    buffBorderInset = 0,
    buffBorderSize = 1,


    buffBorderColor = {r = 0, g = 0, b = 0, a = 0.8},
    buffBorderStyle = "SOLID",
    buffBorderTexture = "SOLID",
    buffBorderBlendMode = "BLEND",
    buffBorderOffsetX = 0,
    buffBorderOffsetY = 0,
    buffBorderGradientStartColor = {r = 0, g = 0, b = 0, a = 1},
    buffBorderGradientEndColor = {r = 0.5, g = 0.5, b = 0.5, a = 1},
    buffBorderGradientDirection = "HORIZONTAL",
    buffBorderShadowEnabled = false,
    buffBorderShadowColor = {r = 0, g = 0, b = 0, a = 0.8},
    buffBorderShadowSize = 1,
    buffBorderShadowOffsetX = 1,
    buffBorderShadowOffsetY = -1,
    buffDeduplicateDefensives = true,
    buffDurationAnchor = "CENTER",
    buffDurationColor = {r = 1, g = 1, b = 1},



    buffDurationColorByTime = true,
    buffDurationHideAboveEnabled = false,
    buffDurationHideAboveThreshold = 10,
    buffDurationHideOnPermanent = true,

    buffMaxDurationEnabled = false,
    buffMaxDurationMinutes = 5,

    buffHidePermanent = false,
    buffDurationFont = "DF Roboto SemiBold",
    buffDurationFormat = "NUMBER",
    buffDurationOutline = "SHADOW;OUTLINE",
    buffDurationScale = 1.2000000476837,
    buffDurationX = 0,
    buffDurationY = 2,




    buffDurationBarEnabled = false,
    buffDurationBarPosition = "BOTTOM",
    buffDurationBarHeight = 4,
    buffDurationBarGap = 1,
    buffDurationBarColorMode = "STATIC",
    buffDurationBarTexture = "Interface\\AddOns\\DandersFrames\\Media\\DF_Minimalist",
    buffDurationBarColor = {r = 0.2, g = 0.9, b = 0.3, a = 1},
    buffDurationBarBGColor = {r = 0, g = 0, b = 0, a = 0.8},
    buffDurationBarReverseFill = false,




    buffPandemicEnabled = false,
    buffPandemicMode = "BORDER",


    buffPandemicFlash = false,
    buffPandemicFlashSpeed = 1,

    buffPandemicTintColor = {r = 0.2, g = 1, b = 0.2, a = 1},
    buffPandemicTintAlpha = 0.4,
    buffPandemicTintInset = 0,






    buffPandemicShowBorder = true,
    buffPandemicBorderStyle = "SOLID",
    buffPandemicBorderSize = 2,
    buffPandemicBorderInset = 0,
    buffPandemicBorderOffsetX = 0,
    buffPandemicBorderOffsetY = 0,
    buffPandemicBorderColor = {r = 0.2, g = 1, b = 0.2, a = 1},
    buffPandemicBorderBlendMode = "BLEND",






    buffPandemicBorderTexture = "SOLID",
    buffPandemicBorderGradientStartColor = {r = 0, g = 0, b = 0, a = 1},
    buffPandemicBorderGradientEndColor = {r = 0.5, g = 0.5, b = 0.5, a = 1},
    buffPandemicBorderGradientDirection = "HORIZONTAL",
    buffPandemicBorderShadowEnabled = false,
    buffPandemicBorderShadowColor = {r = 0, g = 0, b = 0, a = 0.8},
    buffPandemicBorderShadowSize = 1,
    buffPandemicBorderShadowOffsetX = 1,
    buffPandemicBorderShadowOffsetY = -1,




    directBuffShowAll = false,
    directBuffOnlyMine = true,
    buffFilterSelection = {




        presets = { healing = true, raidDefensives = true, offensiveCooldowns = true, powerExternals = true },
        customs = {},
        uncategorised = false,
    },
    defensiveFilterSelection = {
        presets = { defensives = true, externalDefensives = true },
        customs = {},
        uncategorised = false,
    },
    directBuffSortOrder = "TIME",
    directBuffSortMineFirst = false,
    directBuffSortReverse = false,


    directDebuffShowAll = true,
    debuffDeduplicateDesigner = true,
    debuffFilterBoss = true,
    debuffFilterRole = true,
    debuffFilterPriority = true,
    debuffFilterCrowdControl = true,
    debuffFilterRaid = false,
    debuffFilterDispellable = true,




    debuffFilterNonPlayer = false,








    debuffImportantHighlight = true,
    debuffImportantScale = 1.25,
    debuffImportantBadge = true,



    debuffImportantBadgeSize = 12,
    debuffImportantBadgePoint = "TOPRIGHT",
    debuffImportantBadgeX = 0,
    debuffImportantBadgeY = 0,
    debuffImportantBadgeColor = {r = 1, g = 0.616, b = 0.18, a = 1},
    debuffImportantMarkColor = {r = 0.08, g = 0.055, b = 0.024, a = 1},










    debuffBlacklist = {
        [57724]  = true,
        [57723]  = true,
        [80354]  = true,
        [160455] = true,
        [95809]  = true,
        [26013]  = true,
        [71041]  = true,
        [427490] = true,
        [447959] = true,
        [447960] = true,
        [206151] = true,
    },
    directDebuffDispellableMode = "PLAYER",
    debuffMaxDurationEnabled = false,
    debuffMaxDurationMinutes = 5,
    debuffMaxDurationKeepImportant = true,
    debuffMaxDurationUnit = "MINUTES",
    debuffMaxDurationSeconds = 5,
    debuffHidePermanent = false,

    debuffHideBoss = false,
    debuffHideRole = false,
    debuffHidePriority = false,
    debuffHideCrowdControl = false,
    debuffHideRaid = false,
    debuffHideDispellable = false,
    debuffHideNonPlayer = false,
    debuffHidePlayer = false,
    debuffFilterPlayer = false,
    debuffFilterMine = false,
    debuffHideMine = false,


    debuffFilterImportant = false,
    debuffFilterRaidInCombat = false,
    debuffFilterMagic = false,
    debuffFilterCurse = false,
    debuffFilterPoison = false,
    debuffFilterDisease = false,
    debuffFilterBleed = false,
    debuffHideImportant = false,
    debuffHideRaidInCombat = false,
    debuffHideMagic = false,
    debuffHideCurse = false,
    debuffHidePoison = false,
    debuffHideDisease = false,
    debuffHideBleed = false,
    directDebuffSortOrder = "TIME",
    directDebuffSortMineFirst = false,
    directDebuffSortReverse = false,

    buffGrowth = "LEFT_UP",
    buffHideSwipe = false,
    buffMax = 4,



    buffOffsetX = -3,
    buffOffsetY = 6,
    buffPaddingX = 2,
    buffPaddingY = 2,
    buffScale = 1,
    buffShowDuration = true,
    buffSize = 20,
    buffStackAnchor = "BOTTOMRIGHT",
    buffStackColor = {r = 1, g = 0.82, b = 0},
    buffStackFont = "DF Roboto SemiBold",
    buffStackOutline = "SHADOW;OUTLINE",
    buffStackScale = 1,
    buffStackX = 3,
    buffStackY = -2,




    buffCasterName = false,
    buffCasterRealm = false,
    buffCasterClassColor = true,
    buffCasterAnchor = "BOTTOM",
    buffCasterColor = {r = 1, g = 1, b = 1},
    buffCasterFont = "DF Roboto SemiBold",
    buffCasterOutline = "SHADOW;OUTLINE",
    buffCasterScale = 1,
    buffCasterX = 0,
    buffCasterY = -12,
    buffWrap = 2,
    showBuffs = true,


    classColorAlpha = 1,






    fadeDeadAuras = 1,
    fadeDeadBackground = 1,
    fadeDeadBackgroundColor = {r = 1, g = 0, b = 0, a = 1},
    fadeDeadFrames = true,
    fadeDeadHealthBar = 1,
    fadeDeadIcons = 1,
    fadeDeadName = 1,
    fadeDeadPowerBar = 0,
    fadeDeadStatusText = 1,
    fadeDeadUseCustomColor = false,


    healthFadeEnabled = false,
    healthFadeAlpha = 0.5,
    healthFadeThreshold = 100,
    healthFadeRevealsFrame = false,
    hfCancelOnDispel = true,


    fadeUnhealableEnabled = false,
    fadeUnhealableAlpha = 0.4,
    fadeUnhealableColor = {r = 0.05, g = 0.05, b = 0.05},


    debuffAlpha = 1,
    debuffAnchor = "BOTTOMLEFT",
    debuffBorderColorBleed = {r = 1, g = 0, b = 0},
    debuffBorderColorByType = true,
    debuffBorderColorCurse = {r = 0.6, g = 0, b = 1},
    debuffBorderColorDisease = {r = 0.6, g = 0.4, b = 0},
    debuffBorderColorMagic = {r = 0.2, g = 0.6, b = 1},
    debuffBorderColorPoison = {r = 0, g = 0.6, b = 0},
    debuffShowBorder = true,
    debuffDispelRingInset = 0,













    debuffDispelSymbolAnchor = "CENTER",
    debuffDispelSymbolColor = {r = 1, g = 1, b = 1},
    debuffDispelSymbolEnabled = false,
    debuffDispelSymbolFont = "DF Roboto SemiBold",
    debuffDispelSymbolOutline = "SHADOW;OUTLINE",
    debuffDispelSymbolScale = 1,
    debuffDispelSymbolX = 0,
    debuffDispelSymbolY = 0,
    debuffDurationFormat = "NUMBER",
    debuffDurationColor = {r = 1, g = 1, b = 1},
    debuffStackColor = {r = 1, g = 0.82, b = 0},
    debuffBorderInset = 0,
    debuffBorderSize = 2,


    debuffBorderColor = {r = 0.8, g = 0, b = 0, a = 0.8},
    debuffBorderStyle = "SOLID",
    debuffBorderTexture = "SOLID",
    debuffBorderBlendMode = "BLEND",
    debuffBorderOffsetX = 0,
    debuffBorderOffsetY = 0,
    debuffBorderGradientStartColor = {r = 0, g = 0, b = 0, a = 1},
    debuffBorderGradientEndColor = {r = 0.5, g = 0.5, b = 0.5, a = 1},
    debuffBorderGradientDirection = "HORIZONTAL",
    debuffBorderShadowEnabled = false,
    debuffBorderShadowColor = {r = 0, g = 0, b = 0, a = 0.8},
    debuffBorderShadowSize = 1,
    debuffBorderShadowOffsetX = 1,
    debuffBorderShadowOffsetY = -1,
    debuffDurationAnchor = "CENTER",
    debuffDurationColorByTime = false,
    debuffDurationHideAboveEnabled = false,
    debuffDurationHideAboveThreshold = 10,
    debuffDurationHideOnPermanent = true,
    debuffDurationFont = "DF Roboto SemiBold",
    debuffDurationOutline = "SHADOW;OUTLINE",
    debuffDurationScale = 1,
    debuffDurationX = 0,
    debuffDurationY = 0,

    debuffDurationBarEnabled = false,
    debuffDurationBarPosition = "BOTTOM",
    debuffDurationBarHeight = 4,
    debuffDurationBarGap = 1,
    debuffDurationBarColorMode = "STATIC",
    debuffDurationBarTexture = "Interface\\AddOns\\DandersFrames\\Media\\DF_Minimalist",
    debuffDurationBarColor = {r = 0.2, g = 0.9, b = 0.3, a = 1},
    debuffDurationBarBGColor = {r = 0, g = 0, b = 0, a = 0.8},
    debuffDurationBarReverseFill = false,
    debuffGrowth = "RIGHT_UP",
    debuffHideSwipe = false,
    debuffMax = 5,



    debuffOffsetX = 3,
    debuffOffsetY = 6,
    debuffPaddingX = 2,
    debuffPaddingY = 2,
    debuffScale = 1,
    debuffShowDuration = false,
    debuffSize = 20,
    debuffStackAnchor = "BOTTOMRIGHT",
    debuffStackFont = "DF Roboto SemiBold",
    debuffStackOutline = "SHADOW;OUTLINE",
    debuffStackScale = 1,
    debuffStackX = 0,
    debuffStackY = 0,


    debuffCasterName = false,
    debuffCasterRealm = false,
    debuffCasterClassColor = true,
    debuffCasterAnchor = "BOTTOM",
    debuffCasterColor = {r = 1, g = 1, b = 1},
    debuffCasterFont = "DF Roboto SemiBold",
    debuffCasterOutline = "SHADOW;OUTLINE",
    debuffCasterScale = 1,
    debuffCasterX = 0,
    debuffCasterY = -12,
    debuffWrap = 3,
    showDebuffs = true,





    defensiveBarGrowth = "CENTER_DOWN",
    defensiveBarMax = 4,
    defensiveBarSpacing = 2,
    defensiveBarWrap = 5,


    defensiveDurationBarEnabled = false,
    defensiveDurationBarPosition = "BOTTOM",
    defensiveDurationBarHeight = 4,
    defensiveDurationBarGap = 1,
    defensiveDurationBarColorMode = "STATIC",
    defensiveDurationBarTexture = "Interface\\AddOns\\DandersFrames\\Media\\DF_Minimalist",
    defensiveDurationBarColor = {r = 0.2, g = 0.9, b = 0.3, a = 1},
    defensiveDurationBarBGColor = {r = 0, g = 0, b = 0, a = 0.8},
    defensiveDurationBarReverseFill = false,


    defensiveIconAnchor = "CENTER",
    defensiveIconBorderAnimationColor = {r = 0.95, g = 0.95, b = 0.32, a = 1},
    defensiveIconBorderAnimationCornerLength = 10,
    defensiveIconBorderAnimationFrequency = 0.25,
    defensiveIconBorderAnimationInset = 0,
    defensiveIconBorderAnimationLength = 8,
    defensiveIconBorderAnimationMask = false,
    defensiveIconBorderAnimationOffsetX = 0,
    defensiveIconBorderAnimationOffsetY = 0,
    defensiveIconBorderAnimationParticles = 8,
    defensiveIconBorderAnimationProcStart = false,
    defensiveIconBorderAnimationScale = 1,
    defensiveIconBorderAnimationSidesAxis = "HORIZONTAL",
    defensiveIconBorderAnimationThickness = 3,
    defensiveIconBorderAnimationType = "NONE",
    defensiveIconBorderBlendMode = "BLEND",
    defensiveIconBorderColor = {r = 0, g = 0.8, b = 0, a = 1},
    defensiveIconBorderColorSource = "STATIC",
    defensiveIconBorderGradientDirection = "HORIZONTAL",
    defensiveIconBorderGradientEnabled = false,
    defensiveIconBorderGradientEndColor = {r = 0, g = 0.4, b = 0.8, a = 1},
    defensiveIconBorderGradientStartColor = {r = 0, g = 0.8, b = 0, a = 1},
    defensiveIconBorderInset = 0,
    defensiveIconBorderOffsetX = 0,
    defensiveIconBorderOffsetY = 0,
    defensiveIconBorderShadowColor = {r = 0, g = 0, b = 0, a = 0.8},
    defensiveIconBorderShadowEnabled = false,
    defensiveIconBorderShadowOffsetX = 1,
    defensiveIconBorderShadowOffsetY = -1,
    defensiveIconBorderShadowSize = 1,
    defensiveIconBorderSize = 2,
    defensiveIconBorderStyle = "SOLID",
    defensiveIconBorderTexture = "SOLID",
    defensiveIconDurationAnchor = "CENTER",
    defensiveIconDurationColor = {r = 1, g = 1, b = 1},
    defensiveIconDurationColorByTime = false,
    defensiveIconDurationFont = "DF Roboto SemiBold",
    defensiveIconDurationHideOnPermanent = true,
    defensiveIconDurationOutline = "SHADOW;OUTLINE",
    defensiveIconDurationScale = 1.4,
    defensiveIconDurationX = 0,
    defensiveIconDurationY = 0,
    defensiveIconEnabled = true,
    defensiveIconDurationFormat = "NUMBER",
    defensiveIconFrameLevel = 65,
    defensiveIconHideSwipe = false,
    defensiveIconScale = 1,
    defensiveIconShowBorder = true,
    defensiveIconShowDuration = true,







    defensiveIconStackAnchor = "BOTTOMRIGHT",




    defensiveIconStackFont = "DF Roboto SemiBold",
    defensiveIconStackOutline = "OUTLINE",
    defensiveIconStackScale = 0.7,
    defensiveIconStackX = 2,
    defensiveIconStackY = -1,


    defensiveIconSize = 26,
    defensiveIconX = 0,
    defensiveIconY = 0,
    defensiveSortOrder = "EXTERNALS",





    dispelAnimate = false,
    dispelBorderAlpha = 1,
    dispelBorderInset = 0,
    dispelBorderSize = 2,
    dispelGradientAlpha = 1,
    dispelGradientBlendMode = "BLEND",
    dispelGradientDarkenAlpha = 0.40000000596046,
    dispelGradientDarkenEnabled = false,






    dispelOverlayFrameLevel = 16,
    dispelGradientOnCurrentHealth = true,
    dispelGradientSize = 0.5,
    dispelGradientStyle = "TOP",
    dispelIconAlpha = 1,
    dispelIconOffsetX = 0,
    dispelIconOffsetY = 0,
    dispelIconPosition = "TOPRIGHT",
    dispelIconSize = 20,
    dispelIconMax = 1,
    dispelShowBorder = true,
    dispelShowGradient = true,
    dispelShowIcon = true,


    dispelOverlayEnabled = true,

    dispelOverlayDispelType = 2,

    dispelOverlayHideMagic = false,
    dispelOverlayHideCurse = false,
    dispelOverlayHidePoison = false,
    dispelOverlayHideDisease = false,
    dispelOverlayHideBleed = false,




    frameHeight = 64,
    framePadding = 0,


    healthInsideFrameBorder = false,
    frameSpacing = 1,
    frameScale = 1.0,
    frameWidth = 125,
    growDirection = "HORIZONTAL",
    growthAnchor = "CENTER",
    locked = true,
    permanentMover = false,
    permanentMoverActionLeft = "OPEN_SETTINGS",
    permanentMoverActionRight = "SWITCH_PROFILE",
    permanentMoverActionShiftLeft = "TOGGLE_TEST",
    permanentMoverActionShiftRight = "SWITCH_CC_PROFILE",
    permanentMoverAnchor = "RIGHT",
    permanentMoverAttachTo = "CONTAINER",
    permanentMoverColor = {r = 0.45, g = 0.45, b = 0.95},
    permanentMoverCombatColor = {r = 0.8, g = 0.15, b = 0.15},
    permanentMoverHeight = 60,
    permanentMoverHideInCombat = false,
    permanentMoverOffsetX = 20,
    permanentMoverOffsetY = 0,
    permanentMoverPullTimerDuration = 10,
    permanentMoverShowOnHover = false,
    permanentMoverWidth = 15,
    pixelPerfect = true,


    groupLabelColor = {r = 1, g = 1, b = 1, a = 1},
    groupLabelEnabled = true,
    groupLabelFont = "DF Roboto SemiBold",
    groupLabelFontSize = 12,
    groupLabelFormat = "SHORT",
    groupLabelOffsetX = 0,
    groupLabelOffsetY = 5,
    groupLabelOutline = "SHADOW",
    groupLabelPosition = "START",








    healAbsorbBarAnchor = "BOTTOM",
    healAbsorbBarBackgroundColor = {r = 0, g = 0, b = 0, a = 0.4570315182209},
    healAbsorbBarBlendMode = "BLEND",
    healAbsorbBarColor = {r = 1, g = 0.25098040699959, b = 0.25098040699959, a = 0.77604186534882},
    healAbsorbBarHeight = 6,
    healAbsorbBarMode = "OVERLAY",
    healAbsorbBarOrientation = "HORIZONTAL",
    healAbsorbBarOverlayReverse = false,
    healAbsorbBarReverse = false,



    healAbsorbBarTexture = "Interface\\AddOns\\DandersFrames\\Media\\DF_Absorb_V1.png",
    healAbsorbBarWidth = 50,
    healAbsorbBarX = 0,
    healAbsorbBarY = -10,


    healPredictionAllColor = {r = 0, g = 0.7, b = 0.4, a = 0.7},
    healPredictionAnchor = "CENTER",
    healPredictionBackgroundColor = {r = 0, g = 0, b = 0, a = 0.5},
    healPredictionBlendMode = "BLEND",
    healPredictionEnabled = true,


    healPredictionBreakout = 0,
    healPredictionFrameLevel = 10,
    healPredictionHeight = 6,
    healPredictionMode = "OVERLAY",
    healPredictionMyColor = {r = 0, g = 0.8, b = 0.2, a = 0.7},
    healPredictionOrientation = "HORIZONTAL",
    healPredictionOthersColor = {r = 0, g = 0.5, b = 0.8, a = 0.7},
    healPredictionReverse = false,
    healPredictionShowMode = "MINE",
    healPredictionShowOverheal = false,

    healPredictionTexture = "Interface\\AddOns\\DandersFrames\\Media\\DF_Minimalist",
    healPredictionWidth = 50,
    healPredictionX = 0,
    healPredictionY = 0,


    healthColor = {r = 0.5607843399047852, g = 0.7490196228027344, b = 0.1843137294054031, a = 1},
    healthColorHigh = {r = 0.05098039656877518, g = 1, b = 0, a = 1},
    healthColorHighUseClass = false,
    healthColorHighWeight = 1,
    healthColorLow = {r = 1, g = 0, b = 0, a = 1},
    healthColorLowUseClass = false,
    healthColorLowWeight = 2,
    healthColorMedium = {r = 1, g = 1, b = 0, a = 1},
    healthColorMediumUseClass = false,
    healthColorMediumWeight = 2,














    healthColorStops = {
        { threshold = 0,   color = {r = 1, g = 0, b = 0, a = 1}, useClass = false },
        { threshold = 50,  color = {r = 1, g = 1, b = 0, a = 1}, useClass = false },
        { threshold = 100, color = {r = 0.05098039656877518, g = 1, b = 0, a = 1}, useClass = false },
    },
    healthColorMode = "CLASS",
    healthFont = "DF Roboto SemiBold",
    healthFontSize = 12,
    healthOrientation = "HORIZONTAL",
    healthTextAbbreviate = true,
    healthTextAnchor = "CENTER",
    healthTextColor = {r = 1, g = 1, b = 1, a = 1},
    healthTextFormat = "CURRENTMAX",
    healthTextHidePercent = false,
    healthTextOutline = "SHADOW",
    healthTextUseClassColor = false,
    healthTextX = 0,
    healthTextY = 6,
    healthTexture = "Interface\\AddOns\\DandersFrames\\Media\\DF_Minimalist",
    showHealthText = false,


    reducedMaxHealthBlendMode = "BLEND",
    reducedMaxHealthClipHealthBar = true,
    reducedMaxHealthColor = {r = 0.502, g = 0.502, b = 0.502, a = 0.8039},
    reducedMaxHealthEnabled = true,



    reducedMaxHealthTexture = "Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes",


    hideBlizzardPartyFrames = true,
    hideBlizzardRaidFrames = true,
    hideDefaultPlayerFrame = false,
    hideDefaultPlayerFrameRaidOnly = false,
    hidePlayerFrame = false,
    showBlizzardSideMenu = true,


    hoverHighlightFrameLevel = 76,
    hoverHighlightAlpha = 0.8,
    hoverHighlightColor = {r = 1, g = 1, b = 1, a = 1},
    hoverHighlightInset = 0,
    hoverHighlightMode = "CORNERS",
    hoverHighlightThickness = 2,


    leaderIconAlpha = 1,
    leaderIconAnchor = "TOPLEFT",
    leaderIconEnabled = true,







    leaderIconFrameLevel = 80,
    leaderIconHideInCombat = true,
    leaderIconScale = 1,
    leaderIconX = 0,
    leaderIconY = 6,


    minimapIcon = {
        hide = false,
        minimapPos = 207.168514387028,
    },
    showMinimapButton = true,


    missingBuffBlessingDPS = "might",
    missingBuffBlessingHealer = "wisdom",
    missingBuffBlessingTank = "might",
    missingBuffCheckAttackPower = true,
    missingBuffCheckBlessing = true,
    missingBuffCheckBronze = true,
    missingBuffCheckIntellect = true,




    missingBuffCheckSalvation = false,
    missingBuffCheckSkyfury = true,
    missingBuffCheckSpirit = true,
    missingBuffCheckStamina = true,
    missingBuffCheckThorns = true,
    missingBuffCheckVersatility = true,
    missingBuffClassDetection = true,
    missingBuffHideFromBar = true,
    missingBuffIconAnchor = "CENTER",
    missingBuffIconBorderAnimationColor = {r = 0.95, g = 0.95, b = 0.32, a = 1},
    missingBuffIconBorderAnimationCornerLength = 10,
    missingBuffIconBorderAnimationFrequency = 0.25,
    missingBuffIconBorderAnimationInset = 0,
    missingBuffIconBorderAnimationLength = 8,
    missingBuffIconBorderAnimationMask = false,
    missingBuffIconBorderAnimationOffsetX = 0,
    missingBuffIconBorderAnimationOffsetY = 0,
    missingBuffIconBorderAnimationParticles = 8,
    missingBuffIconBorderAnimationProcStart = false,
    missingBuffIconBorderAnimationScale = 1,
    missingBuffIconBorderAnimationSidesAxis = "HORIZONTAL",
    missingBuffIconBorderAnimationThickness = 3,
    missingBuffIconBorderAnimationType = "NONE",
    missingBuffIconBorderBlendMode = "BLEND",
    missingBuffIconBorderColor = {r = 1, g = 0, b = 0, a = 1},
    missingBuffIconBorderColorSource = "STATIC",
    missingBuffIconBorderGradientDirection = "HORIZONTAL",
    missingBuffIconBorderGradientEndColor = {r = 0.5, g = 0.5, b = 0.5, a = 1},
    missingBuffIconBorderGradientStartColor = {r = 0, g = 0, b = 0, a = 1},
    missingBuffIconBorderInset = 0,
    missingBuffIconBorderOffsetX = 0,
    missingBuffIconBorderOffsetY = 0,
    missingBuffIconBorderShadowColor = {r = 0, g = 0, b = 0, a = 0.8},
    missingBuffIconBorderShadowEnabled = false,
    missingBuffIconBorderShadowOffsetX = 1,
    missingBuffIconBorderShadowOffsetY = -1,
    missingBuffIconBorderShadowSize = 1,
    missingBuffIconBorderSize = 2,
    missingBuffIconBorderStyle = "SOLID",
    missingBuffIconBorderTexture = "SOLID",
    missingBuffIconEnabled = true,





    missingBuffIconFrameLevel = 60,


    missingBuffIconScale = 1,
    missingBuffIconShowBorder = true,
    missingBuffIconSize = 24,
    missingBuffIconX = 0,
    missingBuffIconY = 0,
    missingBuffThornsTankOnly = true,


    nameColorClass = false,
    nameFont = "DF Roboto SemiBold",
    nameFontSize = 13,
    nameTextAnchor = "TOP",
    nameTextColor = {r = 1, g = 1, b = 1, a = 1},
    nameTextLength = 10,
    nameTextOutline = "SHADOW",
    nameTextTruncateMode = "ELLIPSIS",
    nameTextUseClassColor = false,
    nameTextX = 0,
    nameTextY = -6,


    oorAbsorbBarAlpha = 0.20000000298023,
    oorAurasAlpha = 0.20000000298023,
    oorBackgroundAlpha = 0.10000000149012,
    oorBorderAlpha = 0.20000000298023,
    oorDefensiveIconAlpha = 0.5,
    oorDispelOverlayAlpha = 0.20000000298023,
    oorEnabled = false,
    oorHealthBarAlpha = 0.20000000298023,
    oorIconsAlpha = 0.5,
    oorMissingBuffAlpha = 0.5,
    oorMissingHealthAlpha = 0.20000000298023,



    oorTextAlpha = 0.55,
    oorPowerBarAlpha = 0.20000000298023,
    oorAuraDesignerAlpha = 0.20000000298023,


    personalTargetedSpellAlpha = 1,
    personalTargetedSpellBorderAnimationColor = {r = 0.95, g = 0.95, b = 0.32, a = 1},
    personalTargetedSpellBorderAnimationCornerLength = 10,
    personalTargetedSpellBorderAnimationFrequency = 0.25,
    personalTargetedSpellBorderAnimationInset = 0,
    personalTargetedSpellBorderAnimationLength = 8,
    personalTargetedSpellBorderAnimationMask = false,
    personalTargetedSpellBorderAnimationOffsetX = 0,
    personalTargetedSpellBorderAnimationOffsetY = 0,
    personalTargetedSpellBorderAnimationParticles = 8,
    personalTargetedSpellBorderAnimationProcStart = false,
    personalTargetedSpellBorderAnimationScale = 1,
    personalTargetedSpellBorderAnimationSidesAxis = "HORIZONTAL",
    personalTargetedSpellBorderAnimationThickness = 3,
    personalTargetedSpellBorderAnimationType = "NONE",
    personalTargetedSpellBorderBlendMode = "BLEND",
    personalTargetedSpellBorderColor = {r = 1, g = 0.3, b = 0, a = 1},
    personalTargetedSpellBorderGradientDirection = "HORIZONTAL",
    personalTargetedSpellBorderGradientEndColor = {r = 0.5, g = 0.5, b = 0.5, a = 1},
    personalTargetedSpellBorderGradientStartColor = {r = 0, g = 0, b = 0, a = 1},
    personalTargetedSpellBorderInset = 0,
    personalTargetedSpellBorderShadowColor = {r = 0, g = 0, b = 0, a = 0.8},
    personalTargetedSpellBorderShadowEnabled = false,
    personalTargetedSpellBorderShadowOffsetX = 1,
    personalTargetedSpellBorderShadowOffsetY = -1,
    personalTargetedSpellBorderShadowSize = 1,
    personalTargetedSpellBorderSize = 2,
    personalTargetedSpellBorderStyle = "SOLID",
    personalTargetedSpellBorderTexture = "SOLID",
    personalTargetedSpellDurationColor = {r = 1, g = 1, b = 1},
    personalTargetedSpellDurationFont = "DF Roboto SemiBold",
    personalTargetedSpellDurationOutline = "SHADOW",
    personalTargetedSpellDurationScale = 1.2,
    personalTargetedSpellDurationX = 0,
    personalTargetedSpellDurationY = 0,
    personalTargetedSpellEnabled = false,
    personalTargetedSpellGrowth = "RIGHT",
    personalTargetedSpellHighlightImportant = true,
    personalTargetedSpellImportantBorderAnimationColor = {r = 1, g = 0.8, b = 0, a = 1},
    personalTargetedSpellImportantBorderAnimationCornerLength = 10,
    personalTargetedSpellImportantBorderAnimationFrequency = 1,
    personalTargetedSpellImportantBorderAnimationInset = 2,
    personalTargetedSpellImportantBorderAnimationLength = 8,
    personalTargetedSpellImportantBorderAnimationMask = false,
    personalTargetedSpellImportantBorderAnimationOffsetX = 0,
    personalTargetedSpellImportantBorderAnimationOffsetY = 0,
    personalTargetedSpellImportantBorderAnimationParticles = 8,
    personalTargetedSpellImportantBorderAnimationProcStart = true,
    personalTargetedSpellImportantBorderAnimationScale = 1,
    personalTargetedSpellImportantBorderAnimationSidesAxis = "HORIZONTAL",
    personalTargetedSpellImportantBorderAnimationThickness = 3,
    personalTargetedSpellImportantBorderAnimationType = "DF_PROC",
    personalTargetedSpellImportantBorderBlendMode = "BLEND",
    personalTargetedSpellImportantBorderColor = {r = 1, g = 0.8, b = 0, a = 0.5},
    personalTargetedSpellImportantBorderGradientDirection = "HORIZONTAL",
    personalTargetedSpellImportantBorderGradientEndColor = {r = 0.5, g = 0.5, b = 0.5, a = 1},
    personalTargetedSpellImportantBorderGradientStartColor = {r = 0, g = 0, b = 0, a = 1},
    personalTargetedSpellImportantBorderInset = -2,
    personalTargetedSpellImportantBorderShadowColor = {r = 0, g = 0, b = 0, a = 0.8},
    personalTargetedSpellImportantBorderShadowEnabled = false,
    personalTargetedSpellImportantBorderShadowOffsetX = 1,
    personalTargetedSpellImportantBorderShadowOffsetY = -1,
    personalTargetedSpellImportantBorderShadowSize = 1,
    personalTargetedSpellImportantBorderSize = 2,
    personalTargetedSpellImportantBorderStyle = "SOLID",
    personalTargetedSpellImportantBorderTexture = "SOLID",
    personalTargetedSpellImportantOnly = false,
    personalTargetedSpellInArena = true,
    personalTargetedSpellInBattlegrounds = true,
    personalTargetedSpellInDungeons = true,
    personalTargetedSpellInOpenWorld = true,
    personalTargetedSpellInRaids = true,
    personalTargetedSpellInterruptedDuration = 0.5,
    personalTargetedSpellInterruptedShowX = true,
    personalTargetedSpellInterruptedTintAlpha = 0.5,
    personalTargetedSpellInterruptedTintColor = {r = 1, g = 0, b = 0},
    personalTargetedSpellInterruptedXColor = {r = 1, g = 0, b = 0},
    personalTargetedSpellInterruptedXSize = 20,
    personalTargetedSpellMaxIcons = 5,
    personalTargetedSpellScale = 1,
    personalTargetedSpellShowBorder = true,
    personalTargetedSpellShowDuration = true,
    personalTargetedSpellShowInterrupted = true,
    personalTargetedSpellShowSwipe = true,
    personalTargetedSpellSize = 40,
    personalTargetedSpellSpacing = 6,
    personalTargetedSpellX = 0,
    personalTargetedSpellY = -150,





    personalTargetedPosition = { point = "CENTER", x = 0, y = -150 },


    petAnchor = "BOTTOM",
    petBackgroundColor = {r = 0.9254902601242065, g = 0.9254902601242065, b = 0.9254902601242065, a = 0.800000011920929},
    petBorderBlendMode = "BLEND",
    petBorderColor = {r = 0, g = 0, b = 0, a = 1},
    petBorderGradientDirection = "HORIZONTAL",
    petBorderGradientEndColor = {r = 0.5, g = 0.5, b = 0.5, a = 1},
    petBorderGradientStartColor = {r = 0, g = 0, b = 0, a = 1},
    petBorderInset = 0,
    petBorderShadowColor = {r = 0, g = 0, b = 0, a = 0.8},
    petBorderShadowEnabled = false,
    petBorderShadowOffsetX = 1,
    petBorderShadowOffsetY = -1,
    petBorderShadowSize = 1,
    petBorderSize = 1,
    petBorderStyle = "SOLID",
    petBorderTexture = "SOLID",





    petBuffAnchor = "RIGHT",
    petBuffGrowth = "LEFT_DOWN",
    petBuffMax = 2,
    petBuffOffsetX = -30,
    petBuffOffsetY = 0,
    petBuffSize = 16,
    petDebuffAnchor = "LEFT",
    petDebuffGrowth = "RIGHT_DOWN",
    petDebuffMax = 2,
    petDebuffOffsetX = 2,
    petDebuffOffsetY = 0,
    petDebuffSize = 16,
    petEnabled = false,
    petFrameHeight = 22,
    petFrameWidth = 130,
    petGroupAnchor = "BOTTOM",
    petGroupGrowth = "HORIZONTAL",
    petGroupLabel = "Pets",
    petGroupMode = "ATTACHED",
    petGroupOffsetX = 5,
    petGroupOffsetY = -10,
    petGroupShowLabel = true,
    petGroupSpacing = 2,
    petHealthAnchor = "RIGHT",
    petHealthBgColor = {r = 0.2, g = 0.2, b = 0.2, a = 0.8},
    petHealthColor = {r = 0, g = 0, b = 0, a = 1},
    petHealthColorMode = "HEALTH",
    petHealthFont = "DF Roboto SemiBold",
    petHealthFontOutline = "SHADOW",
    petHealthFontSize = 10,
    petHealthTextColor = {r = 1, g = 1, b = 1},
    petHealthX = -2,
    petHealthY = 0,




    petHappinessColorBorder = false,
    petHappinessColorName = false,
    petHappinessColorOnlyUnhappy = true,
    petHappinessIconAnchor = "OUTSIDE_RIGHT",
    petHappinessIconEnabled = true,
    petHappinessIconHideHappy = false,
    petHappinessIconSize = 14,
    petHappinessIconTooltip = true,
    petHappinessIconTrend = "LOSING",
    petHappinessIconX = 2,
    petHappinessIconY = 0,
    petMatchOwnerHeight = false,
    petMatchOwnerWidth = true,
    petNameAnchor = "CENTER",
    petNameColor = {r = 1, g = 1, b = 1},
    petNameFont = "DF Roboto SemiBold",
    petNameFontOutline = "SHADOW",
    petNameFontSize = 11,
    petNameMaxLength = 8,
    petNameX = 0,
    petNameY = 0,
    petOffsetX = 0,
    petOffsetY = -1,
    petPowerBarHeight = 4,
    petPowerColor = {r = 0.2, g = 0.4, b = 0.9},
    petPowerColorMode = "POWER",
    petShowBorder = true,
    petShowBuffs = false,
    petShowDebuffs = true,
    petShowHealthText = true,
    petShowPowerBar = false,
    petTexture = "Interface\\AddOns\\DandersFrames\\Media\\DF_Minimalist",


    phasedIconAlpha = 1,
    phasedIconAnchor = "CENTER",
    phasedIconEnabled = true,
    phasedIconFrameLevel = 30,
    phasedIconHideInCombat = true,
    phasedIconScale = 1.5,
    phasedIconShowLFGEye = true,
    phasedIconShowText = false,
    phasedIconText = "Phased",
    phasedIconTextColor = {r = 0.5, g = 0.5, b = 1},
    phasedIconX = 0,
    phasedIconY = 0,


    powerBarHeight = 4,
    showPowerBar = false,


    raidAnchorX = -6.666610717773438,
    raidAnchorY = -25,
    raidEnabled = true,
    raidFlatColumnAnchor = "START",
    raidFlatFrameAnchor = "START",




    raidFlatGrowthAnchor = "START",
    raidFlatHorizontalSpacing = 2,





    raidFlatReverseFillOrder = false,
    raidFlatVerticalSpacing = 2,
    raidGroupAnchor = "CENTER",










    raidGroupCenterMode = "ALL",
    raidGroupDisplayOrder = {1, 2, 3, 4, 5, 6, 7, 8},
    raidGroupOrder = "NORMAL",
    raidGroupRowGrowth = "START",
    raidGroupSpacing = -1,
    raidGroupVisible = {true, true, true, true, true, true, true, true},
    raidGroupsPerRow = 8,
    raidLocked = true,
    raidPlayerAnchor = "START",
    raidPlayersPerRow = 5,
    raidRoleIconAlpha = 1,
    raidRoleIconAnchor = "BOTTOMLEFT",
    raidRoleIconEnabled = false,
    raidRoleIconFrameLevel = 30,
    raidRoleIconHideInCombat = true,
    raidRoleIconScale = 1.400000095367432,
    raidRoleIconShowAssist = true,
    raidRoleIconShowTank = true,
    raidRoleIconShowText = false,
    raidRoleIconTextAssist = "MA",
    raidRoleIconTextColor = {r = 1, g = 1, b = 0},
    raidRoleIconTextTank = "MT",
    raidRoleIconX = 5,
    raidRoleIconY = 3,
    raidRowColSpacing = 30,
    raidTargetIconAlpha = 1,
    raidTargetIconAnchor = "TOP",
    raidTargetIconEnabled = true,
    raidTargetIconFrameLevel = 30,
    raidTargetIconHideInCombat = false,


    raidTargetIconScale = 1,
    raidTargetIconX = 36,
    raidTargetIconY = 5,
    raidTestFrameCount = 40,
    raidUseGroups = true,









    frameFadeEnabled = true,
    frameFadeAlpha = 1,
    frameFadeSplitCombat = false,
    frameFadeAlphaOutOfCombat = 1,
    frameFadeAlphaInCombat = 1,
    frameFadeHoverUsesCombat = false,
    frameFadeHoverScope = "ALL",
    frameFadeInstanceUsesCombat = false,
    frameFadeRevealUnhappyPet = false,


    pingIconAlpha = 1,
    pingIconAnchor = "CENTER",
    pingIconEnabled = true,
    pingIconFrameLevel = 30,
    pingIconHideInCombat = false,
    pingIconScale = 1,
    pingIconX = 0,
    pingIconY = 0,


    rangeAlpha = 0.5,
    rangeCheckSpellID = 0,
    rangeFadeAlpha = 0.40000000596046,
    rangeUpdateInterval = 0.5,


    readyCheckIconAlpha = 1,
    readyCheckIconAnchor = "CENTER",
    readyCheckIconEnabled = true,
    readyCheckIconFrameLevel = 30,
    readyCheckIconHideInCombat = false,
    readyCheckIconPersist = 6,
    readyCheckIconScale = 1.6000000238419,
    readyCheckIconX = 0,
    readyCheckIconY = 0,


    resourceBarAnchor = "BOTTOM",
    resourceBarBackgroundColor = {r = 0, g = 0, b = 0, a = 0.80000001192093},
    resourceBarBackgroundEnabled = true,
    resourceBarBorderBlendMode = "BLEND",
    resourceBarBorderColor = {r = 0, g = 0, b = 0, a = 1},
    resourceBarBorderColorSource = "STATIC",
    resourceBarBorderEnabled = false,
    resourceBarBorderGradientDirection = "HORIZONTAL",
    resourceBarBorderGradientEndColor = {r = 0.5, g = 0.5, b = 0.5, a = 1},
    resourceBarBorderGradientStartColor = {r = 0, g = 0, b = 0, a = 1},
    resourceBarBorderInset = 0,
    resourceBarBorderShadowColor = {r = 0, g = 0, b = 0, a = 0.8},
    resourceBarBorderShadowEnabled = false,
    resourceBarBorderShadowOffsetX = 1,
    resourceBarBorderShadowOffsetY = -1,
    resourceBarBorderShadowSize = 1,
    resourceBarBorderSize = 1,
    resourceBarBorderStyle = "SOLID",
    resourceBarBorderTexture = "SOLID",
    resourceBarShowBorder = false,
    resourceBarClassFilter = {
        DEATHKNIGHT = true,
        DEMONHUNTER = true,
        DRUID = true,
        EVOKER = true,
        HUNTER = true,
        MAGE = true,
        MONK = true,
        PALADIN = true,
        PRIEST = true,
        ROGUE = true,
        SHAMAN = true,
        WARLOCK = true,
        WARRIOR = true,
    },
    resourceBarClassColor = false,
    resourceBarColorMode = "POWER_TYPE",
    resourceBarCustomColor = {r = 0, g = 0.5, b = 1, a = 1},
    resourceBarEnabled = true,
    resourceBarFrameLevel = 20,
    resourceBarHeight = 4,
    resourceBarMatchWidth = true,









    resourceBarMatchAdjustFrameBorder = true,




    resourceBarPowerBySpec = {},





    resourceBarManaStripEnabled = false,
    resourceBarManaStripHeight = 2,
    resourceBarManaStripPosition = "ABOVE",



    resourceBarPlacement = "OVER",

    resourceBarStripX = 0,
    resourceBarStripY = 0,


    resourceBarStripFrameLevel = 12,
    resourceBarOrientation = "HORIZONTAL",
    resourceBarReverseFill = false,
    resourceBarShowDPS = false,
    resourceBarShowHealer = true,
    resourceBarShowInSoloMode = true,
    resourceBarShowTank = false,
    resourceBarSmooth = true,
    resourceBarTexture = "Interface\\AddOns\\DandersFrames\\Media\\DF_Minimalist",
    resourceBarWidth = 60,
    resourceBarX = 0,
    resourceBarY = 1,


    restedIndicator = false,
    restedIndicatorGlow = false,
    restedIndicatorIcon = true,
    restedIndicatorOffsetX = -18,
    restedIndicatorOffsetY = -14,
    restedIndicatorSize = 20,


    resurrectionIconAlpha = 1,
    resurrectionIconAnchor = "CENTER",
    resurrectionIconEnabled = true,
    resurrectionIconFrameLevel = 30,
    resurrectionIconScale = 1.600000023841858,
    resurrectionIconShowText = false,
    resurrectionIconTextCasting = "Res...",
    resurrectionIconTextColor = {r = 0.2, g = 1, b = 0.2},
    resurrectionIconX = 0,
    resurrectionIconY = 0,


    roleIconAlpha = 1,
    roleIconAnchor = "TOPLEFT",
    roleIconFrameLevel = 30,
    roleIconExternalDPS = "",
    roleIconExternalHealer = "",
    roleIconExternalTank = "",
    roleIconHideInCombat = false,
    roleIconScale = 1,
    roleIconShowDPS = true,
    roleIconShowHealer = true,
    roleIconShowTank = true,
    roleIconStyle = "CUSTOM",
    roleIconX = 2,
    roleIconY = -2,


    selectionHighlightFrameLevel = 77,
    selectionHighlightAlpha = 1,
    selectionHighlightColor = {r = 1, g = 1, b = 1, a = 1},
    selectionHighlightInset = 0,
    selectionHighlightMode = "SOLID",
    selectionHighlightThickness = 1,


    smoothBars = true,
    soloMode = true,


    sortAlphabetical = false,
    sortByClass = false,
    sortClassOrder = {
        "DEATHKNIGHT",
        "DEMONHUNTER",
        "DRUID",
        "EVOKER",
        "HUNTER",
        "MAGE",
        "MONK",
        "PALADIN",
        "PRIEST",
        "SHAMAN",
        "ROGUE",
        "WARLOCK",
        "WARRIOR",
    },
    sortEnabled = true,
    sortRoleOrder = {"TANK", "HEALER", "MELEE", "RANGED"},
    sortSelfPosition = "SORTED",
    sortSeparateMeleeRanged = false,
    useFrameSort = false,


    statusIconFont = "DF Roboto SemiBold",
    statusIconFontOutline = "SHADOW",
    statusIconFontSize = 11,
    statusTextAnchor = "CENTER",
    statusTextColor = {r = 1, g = 1, b = 1, a = 1},
    statusTextEnabled = true,
    statusTextFont = "DF Roboto SemiBold",



    statusTextFontSize = 12,
    statusTextOutline = "SHADOW",
    statusTextX = 0,
    statusTextY = 6,


    summonIconAlpha = 1,
    summonIconAnchor = "CENTER",
    summonIconEnabled = true,
    summonIconFrameLevel = 30,
    summonIconHideInCombat = false,
    summonIconScale = 1.5,
    summonIconShowText = false,
    summonIconTextAccepted = "Accepted",
    summonIconTextColor = {r = 0.6, g = 0.2, b = 1},
    summonIconTextDeclined = "Declined",
    summonIconTextPending = "Summon",
    summonIconX = 0,
    summonIconY = 0,










    bgCarrierIconAlpha = 1,
    bgCarrierIconAnchor = "TOPRIGHT",



    bgCarrierIconEnabled = false,
    bgCarrierIconFrameLevel = 30,
    bgCarrierIconScale = 1,
    bgCarrierIconShowText = false,
    bgCarrierIconText = "FC",
    bgCarrierIconTextColor = {r = 1, g = 0.82, b = 0},

    bgCarrierIconX = -2,
    bgCarrierIconY = -2,

    combatIconAlpha = 1,
    combatIconAnchor = "TOP",
    combatIconEnabled = false,
    combatIconFrameLevel = 30,
    combatIconScale = 1.2,
    combatIconX = 0,
    combatIconY = 6,











    targetedListBackgroundAlpha = 0.5,
    targetedListBorderBlendMode = "BLEND",
    targetedListBorderColor = {r = 0.18, g = 0.18, b = 0.18, a = 1},
    targetedListBorderGradientDirection = "HORIZONTAL",
    targetedListBorderGradientEndColor = {r = 0.5, g = 0.5, b = 0.5, a = 1},
    targetedListBorderGradientStartColor = {r = 0, g = 0, b = 0, a = 1},
    targetedListBorderInset = 0,
    targetedListBorderShadowColor = {r = 0, g = 0, b = 0, a = 0.8},
    targetedListBorderShadowEnabled = false,
    targetedListBorderShadowOffsetX = 1,
    targetedListBorderShadowOffsetY = -1,
    targetedListBorderShadowSize = 1,
    targetedListBorderSize = 1,
    targetedListBorderStyle = "SOLID",
    targetedListBorderTexture = "SOLID",
    targetedListEnabled = false,
    targetedListFadeOutDuration = 0.25,
    targetedListFont = "DF Roboto SemiBold",
    targetedListFontOutline = "SHADOW",
    targetedListFontSize = 11,
    targetedListSpellNameFontSize = 0,
    targetedListTargetNameFontSize = 0,
    targetedListGrowth = "DOWN",
    targetedListHeight = 22,
    targetedListHideOwnCasts = false,
    targetedListHideOutOfCombat = true,
    targetedListHighlightImportant = true,
    targetedListHighlightColor = {r = 1, g = 0.8, b = 0, a = 1},
    targetedListIconPosition = "LEFT",
    targetedListImportantOnly = false,
    targetedListInArena = true,
    targetedListInBattlegrounds = true,
    targetedListInDungeons = true,
    targetedListInOpenWorld = true,
    targetedListInRaids = false,
    targetedListInterruptedFlashDuration = 2.0,
    targetedListInterruptibleColor = {r = 1, g = 0.494, b = 0.137, a = 1},
    targetedListMaxBars = 6,
    targetedListShowArrowPrefix = true,
    targetedListShowArrowSuffix = false,
    targetedListShowBorder = true,
    targetedListShowUntargeted = true,
    targetedListShowDuration = true,
    targetedListShowIcon = true,
    targetedListShowSpellName = true,
    targetedListShowTargetName = true,
    targetedListSortOrder = "OLDEST",
    targetedListSpacing = 6,
    targetedListStylePreset = "DEFAULT",
    targetedListTargetNameClassColor = true,

    targetedListTexture = "Interface\\AddOns\\DandersFrames\\Media\\DF_Minimalist",
    targetedListUninterruptibleColor = {r = 0.8, g = 0.302, b = 0.302, a = 1},
    targetedListSelfTargetColorEnabled = true,
    targetedListSelfTargetColor = {r = 0.02, g = 0.776, b = 0.4, a = 0.2},
    targetedListWidth = 240,
    targetedListX = 0,
    targetedListY = -10,


    targetedListPosition = { point = "CENTER", x = 0, y = -10 },
    targetedListZoomIcon = true,



    targetedListSpellNameAnchor = "LEFT",
    targetedListSpellNameAlign = "LEFT",
    targetedListSpellNameWidth = 0,
    targetedListSpellNameX = 4,
    targetedListSpellNameY = 0,
    targetedListTargetNameAnchor = "RIGHT",
    targetedListTargetNameAlign = "RIGHT",
    targetedListTargetNameWidth = 0,
    targetedListTargetNameX = -4,
    targetedListTargetNameY = 0,
    targetedListDurationAnchor = "RIGHT",
    targetedListDurationAlign = "RIGHT",
    targetedListDurationFontSize = 17,
    targetedListDurationX = 30,
    targetedListDurationY = 0,
    targetedListInterruptTextAnchor = "CENTER",
    targetedListInterruptTextAlign = "CENTER",
    targetedListInterruptTextFontSize = 12,
    targetedListInterruptTextWidth = 0,
    targetedListInterruptTextX = 0,
    targetedListInterruptTextY = 0,












    testShowTargetedList = true,
    testAnimateTargetedList = true,
    testAnimateHealth = false,
    testBuffCount = 2,
    testDebuffCount = 2,


















    testDefensiveCount = 1,
    testFrameCount = 5,
    testPreset = "DEFAULT",
    testShowAbsorbs = false,
    testShowAggro = false,
    testShowAuras = false,
    testShowDispelGlow = false,



    testShowHealPrediction = false,
    testShowMissingBuff = false,
    testShowOutOfRange = true,
    testShowPets = true,
    testShowReducedMaxHealth = false,
    testShowSelection = false,
    testShowStatusIcons = false,
    testShowPersonalTargeted = true,
    testShowAuraDesigner = false,
    testShowTextDesigner = true,












    testShowLabels = true,

























    tooltipFrameOutOfCombat = "SHOW",




    tooltipFrameCombat = "HIDE",
    tooltipBindingOutOfCombat = "SHOW",
    tooltipBindingCombat = "SHOW",
    tooltipBuffAnchor = "FRAME",
    tooltipBuffAnchorPos = "BOTTOMRIGHT",
    tooltipBuffDisableInCombat = true,
    tooltipBuffEnabled = true,
    tooltipBuffX = 0,
    tooltipBuffY = -10,
    tooltipDebuffAnchor = "FRAME",
    tooltipDebuffAnchorPos = "BOTTOMLEFT",
    tooltipDebuffDisableInCombat = false,
    tooltipDebuffEnabled = true,
    tooltipDebuffX = 0,
    tooltipDebuffY = -10,
    tooltipDefensiveAnchor = "CURSOR",
    tooltipDefensiveAnchorPos = "BOTTOMRIGHT",
    tooltipDefensiveDisableInCombat = false,
    tooltipDefensiveEnabled = true,
    tooltipResurrectionEnabled = false,
    tooltipDefensiveX = 0,
    tooltipDefensiveY = 0,






    tooltipADGroupsEnabled = false,
    tooltipADIndicatorsEnabled = false,
    tooltipADBarsEnabled = false,
    tooltipBindingAnchor = "FRAME",
    tooltipBindingAnchorPos = "TOPRIGHT",



    tooltipBindingEnabled = false,
    tooltipBindingX = 4,
    tooltipBindingY = 0,
    tooltipFrameAnchor = "DEFAULT",
    tooltipFrameAnchorPos = "BOTTOMRIGHT",






    tooltipFrameEnabled = true,
    tooltipFrameX = 0,
    tooltipFrameY = 0,


    useSecureHeaders = true,


    vehicleIconAlpha = 1,
    vehicleIconAnchor = "BOTTOMRIGHT",
    vehicleIconEnabled = true,
    vehicleIconFrameLevel = 30,
    vehicleIconHideInCombat = false,
    vehicleIconScale = 1.5,
    vehicleIconShowText = true,
    vehicleIconText = "Vehicle",
    vehicleIconTextColor = {r = 0.4, g = 0.8, b = 1},
    vehicleIconX = -12,
    vehicleIconY = 1,






    pinnedFrames = {






        disableInPvP = true,






        positionsV2 = true,
        sets = {
            [1] = {
                enabled = false,
                frameType = "player",
                testCount = 3,
                name = "Pinned 1",
                players = {},
                growDirection = "HORIZONTAL",
                unitsPerRow = 5,
                horizontalSpacing = 2,
                verticalSpacing = 2,
                position = { point = "CENTER", x = 0, y = 200 },
                showLabel = false,
                columnAnchor = "START",
                frameAnchor = "START",
                autoAddTanks = false,
                autoAddHealers = false,
                autoAddDPS = false,
                keepOfflinePlayers = false,
                manualPlayers = {},
            },
            [2] = {
                enabled = false,
                frameType = "player",
                testCount = 3,
                name = "Pinned 2",
                players = {},
                growDirection = "HORIZONTAL",
                unitsPerRow = 5,
                horizontalSpacing = 2,
                verticalSpacing = 2,
                position = { point = "CENTER", x = 0, y = -200 },
                showLabel = false,
                columnAnchor = "START",
                frameAnchor = "START",
                autoAddTanks = false,
                autoAddHealers = false,
                autoAddDPS = false,
                keepOfflinePlayers = false,
                manualPlayers = {},
            },
        },
    },


    auraDesigner = {
        enabled = false,
        spec = "auto",
        previewScale = 1.0,
        soundEnabled = true,
        soundChannel = "Master",
        defaults = {
            iconSize = 24,
            iconScale = 1.0,
            showDuration = true,
            showStacks = true,
            durationFont = "DF Roboto SemiBold",
            durationScale = 1.2,
            durationOutline = "SHADOW;OUTLINE",
            durationAnchor = "CENTER",
            durationX = 0,
            durationY = 0,
            stackFont = "DF Roboto SemiBold",
            stackScale = 1.0,
            stackOutline = "SHADOW;OUTLINE",
            stackAnchor = "BOTTOMRIGHT",
            stackX = 2,
            stackY = -2,
            iconBorderEnabled = true,
            iconBorderThickness = 1,
            durationColorByTime = true,
            durationColor = {r = 1, g = 1, b = 1, a = 1},
            stackColor = {r = 1, g = 1, b = 1, a = 1},
            hideIcon = false,









            indicatorFrameLevel = 40,
            indicatorFrameStrata = "INHERIT",
        },
        auras = {},
        layoutGroups = {},
        nextLayoutGroupID = 1,
    },

}








DF.TEXTURE_LAYER_BARS = { "absorbBar", "healAbsorbBar", "healPrediction", "reducedMaxHealth", "health", "resourceBar" }
DF.TEXTURE_LAYER_EXTRA = { 2, 3 }
do
    local MEDIA = "Interface\\AddOns\\DandersFrames\\Media\\"
    local LAYER_DEFAULTS = {
        [2] = { texture = MEDIA .. "DF_Layer_Diagonal.png", color = { r = 1, g = 1, b = 1, a = 0.5 } },
        [3] = { texture = MEDIA .. "DF_Layer_Shade_Top.png", color = { r = 1, g = 1, b = 1, a = 0.35 } },
    }
    for _, prefix in ipairs(DF.TEXTURE_LAYER_BARS) do
        DF.PartyDefaults[prefix .. "TextureLayersEnabled"] = false
        DF.PartyDefaults[prefix .. "TextureLook"] = "CUSTOM"
        DF.PartyDefaults[prefix .. "TileMode"] = "AUTO"
        DF.PartyDefaults[prefix .. "TileSize"] = 0
        DF.PartyDefaults[prefix .. "TileMirror"] = false
        for _, n in ipairs(DF.TEXTURE_LAYER_EXTRA) do
            local p, d = prefix .. "Layer" .. n, LAYER_DEFAULTS[n]
            DF.PartyDefaults[p .. "Enabled"] = false
            DF.PartyDefaults[p .. "Texture"] = d.texture
            DF.PartyDefaults[p .. "Color"] = { r = d.color.r, g = d.color.g, b = d.color.b, a = d.color.a }
            DF.PartyDefaults[p .. "BlendMode"] = "BLEND"
            DF.PartyDefaults[p .. "TileMode"] = "AUTO"
            DF.PartyDefaults[p .. "TileSize"] = 0
            DF.PartyDefaults[p .. "TileMirror"] = false
        end
    end
end










do
    local MEDIA = "Interface\\AddOns\\DandersFrames\\Media\\"
    local function Layer(texture, r, g, b, a)
        return { texture = MEDIA .. texture .. ".png", color = { r = r, g = g, b = b, a = a } }
    end
    DF.TEXTURE_LAYER_LOOKS = {
        DIAGONAL = { [2] = Layer("DF_Layer_Diagonal", 1, 1, 1, 0.45) },
        DOTS     = { [2] = Layer("DF_Layer_Dots", 1, 1, 1, 0.45) },
        GRID     = { [2] = Layer("DF_Layer_Grid", 1, 1, 1, 0.35) },
        GLOSS    = { [3] = Layer("DF_Layer_Shade_Top", 1, 1, 1, 0.35) },
        BEVEL    = { [3] = Layer("DF_Layer_Shade_Bevel", 1, 1, 1, 0.3) },
        TUBE     = { [3] = Layer("DF_Layer_Shade_Tube", 1, 1, 1, 0.3) },
        SHADOW   = { [3] = Layer("DF_Layer_Shade_Bottom", 0, 0, 0, 0.45) },
        DIAGONAL_GLOSS = {
            [2] = Layer("DF_Layer_Diagonal", 1, 1, 1, 0.4),
            [3] = Layer("DF_Layer_Shade_Top", 1, 1, 1, 0.3),
        },
    }


    local FIELDS = { "Enabled", "Texture", "Color", "BlendMode", "TileMode", "TileSize", "TileMirror" }
    local where = {}
    DF.TEXTURE_LOOK_KEYS = {}
    DF.DEFAULT_BASELINES = DF.DEFAULT_BASELINES or {}
    for _, prefix in ipairs(DF.TEXTURE_LAYER_BARS) do
        local keys = {}
        for _, n in ipairs(DF.TEXTURE_LAYER_EXTRA) do
            for _, field in ipairs(FIELDS) do
                local key = prefix .. "Layer" .. n .. field
                keys[#keys + 1] = key
                where[key] = { n = n, field = field }
            end
        end
        DF.TEXTURE_LOOK_KEYS[prefix] = keys
        local lookKey = prefix .. "TextureLook"
        for _, key in ipairs(keys) do
            DF.DEFAULT_BASELINES[key] = function(stored) return DF:TextureLookValue(stored[lookKey], key) end
        end
    end



    function DF:TextureLookValue(id, key)
        local look, w = id and DF.TEXTURE_LAYER_LOOKS[id], where[key]
        if not (look and w) then return nil end
        local l = look[w.n]
        if w.field == "Enabled" then return l ~= nil end
        if not l then return nil end
        if w.field == "Texture" then return l.texture end
        if w.field == "Color" then return l.color end
        if w.field == "BlendMode" then return "BLEND" end
        if w.field == "TileMode" then return "AUTO" end
        if w.field == "TileMirror" then return false end
        return 0
    end
end














local RAID_DEFAULT_OVERRIDES = {
    defensiveBarMax = 3,







    defensiveIconSize = 24,



    position = { point = "CENTER", x = -6.666610717773438, y = -25 },
}

local PARTY_ONLY_PREFIX = "targetedList"
local PARTY_ONLY_KEYS = {
    testAnimateTargetedList = true,
    testShowTargetedList = true,
}

local function CopyDefaultsDeep(src)
    local t = {}
    for k, v in pairs(src) do
        if type(v) == "table" then
            t[k] = CopyDefaultsDeep(v)
        else
            t[k] = v
        end
    end
    return t
end

DF.RaidDefaults = (function()
    local t = CopyDefaultsDeep(DF.PartyDefaults)
    local remove = {}
    for k in pairs(t) do
        if k:sub(1, #PARTY_ONLY_PREFIX) == PARTY_ONLY_PREFIX or PARTY_ONLY_KEYS[k] then
            remove[#remove + 1] = k
        end
    end
    for _, k in ipairs(remove) do t[k] = nil end




    for k, v in pairs(RAID_DEFAULT_OVERRIDES) do
        t[k] = (type(v) == "table") and CopyDefaultsDeep(v) or v
    end
    return t
end)()







DF.RaidAutoProfilesDefaults = {
    enabled = false,
    


    instanced = {
        profiles = {}
    },
    


    openWorld = {
        profiles = {}
    },
    


    mythic = {
        profile = nil
    },
}

function DF:GetGlobalDB()
    DandersFramesDB_v2 = DandersFramesDB_v2 or {}
    DandersFramesDB_v2.global = DandersFramesDB_v2.global or {}
    for k, v in pairs(DF.GlobalDefaults) do
        if DandersFramesDB_v2.global[k] == nil then


            DandersFramesDB_v2.global[k] = (type(v) == "table" and DF.DeepCopy) and DF:DeepCopy(v) or v
        end
    end
    return DandersFramesDB_v2.global
end

