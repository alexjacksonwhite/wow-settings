local addonName, NS = ...
local UI = NS.__DandersUI
if not UI then return end
















local CreateFont = CreateFont
local _G = _G
local type, pcall, ipairs = type, pcall, ipairs

local DEFAULT_FONT_SIZE = 10
local DEFAULT_FONT_PATH = "Fonts\\FRIZQT__.TTF"



local TEMPLATES = {
    "GameFontHighlightSmall",
    "GameFontHighlight",
    "GameFontNormal",
    "GameFontNormalSmall",
    "GameFontNormalLarge",
    "GameFontNormalHuge",
    "GameFontHighlightSmallOutline",
    "GameFontDisableSmall",
    "GameFontDisable",
}










local function SafeSet(host, obj, fontName, size, flags)
    local viaHook = host:Hook("safeSetFont")
    if viaHook then
        local ok, handled = pcall(viaHook, obj, fontName, size, flags)
        if ok and handled ~= false then return true end
    end
    local resolve = host:Hook("resolveFontPath")
    local path = (resolve and resolve(fontName)) or fontName
    if type(path) ~= "string" or path == "" then path = DEFAULT_FONT_PATH end
    return (pcall(obj.SetFont, obj, path, size, flags)) and true or false
end


UI.FontObjects = UI.FontObjects or {}




local function CreateFontObjects()
    for _, templateName in ipairs(TEMPLATES) do
        local suffix = templateName:gsub("^Game", "")
        local objName = "DF" .. suffix

        if not _G[objName] then
            local blizzFont = _G[templateName]
            if blizzFont then
                local font = CreateFont(objName)
                font:CopyFontObject(blizzFont)
                UI.FontObjects[objName] = font
            end
        else
            UI.FontObjects[objName] = _G[objName]
        end
    end
end

CreateFontObjects()






















function UI:ApplySettingsFont()
    local getSetting = self:Hook("getFontSetting")
    local fontName, outline
    if getSetting then fontName, outline = getSetting() end
    outline = outline or ""
    if outline == "NONE" then outline = "" end

    local resolve = self:Hook("resolveFontPath")
    local fontPath = fontName and resolve and resolve(fontName) or nil


    if type(fontPath) ~= "string" or fontPath == "" then fontPath = DEFAULT_FONT_PATH end

    for _, templateName in ipairs(TEMPLATES) do
        local suffix = templateName:gsub("^Game", "")
        local objName = "DF" .. suffix
        local font = UI.FontObjects[objName]
        if font then


            local _, size = font:GetFont()
            size = size or DEFAULT_FONT_SIZE




            local r, g, b, a = font:GetTextColor()
            local applied = false




            local familyHook = self:Hook("fontFamily")
            local family = familyHook and familyHook(fontPath, outline, size)
            if type(family) == "string" then family = _G[family] end
            if family then
                applied = pcall(font.SetFontObject, font, family)
                if applied then
                    pcall(font.SetTextColor, font, r or 1, g or 1, b or 1, a or 1)
                end
            end
            if not applied then
                pcall(font.SetFont, font, fontPath, size, outline)
            end
        end
    end
end





















UI._settingsFontStrings = UI._settingsFontStrings or setmetatable({}, { __mode = "k" })









function UI:SetSettingsFont(fontString, size, outline)
    if not fontString then return end

    size = size or DEFAULT_FONT_SIZE
    local explicitOutline = outline

    local getSetting = self:Hook("getFontSetting")
    local fontName, userOutline
    if getSetting then
        fontName, userOutline = getSetting()
    else





        local shared = UI.FontObjects.DFFontHighlightSmall
        if shared then
            local path, _, flags = shared:GetFont()
            fontName, userOutline = path, flags
        end
    end
    userOutline = userOutline or ""
    if userOutline == "NONE" then userOutline = "" end

    local flagsToUse = explicitOutline or userOutline






    local isFontString = fontString.GetObjectType and fontString:GetObjectType() == "FontString"
    if isFontString then
        SafeSet(self, fontString, fontName, size, flagsToUse)
    else
        local resolve = self:Hook("resolveFontPath")

        local fontPath = (fontName and resolve and resolve(fontName))
            or (not resolve and fontName) or DEFAULT_FONT_PATH
        pcall(fontString.SetFont, fontString, fontPath, size, flagsToUse)
    end



    self._settingsFontStrings[fontString] = { size = size, outline = explicitOutline }
end













UI._fontRoots = UI._fontRoots or setmetatable({}, { __mode = "k" })
function UI:AddFontRoot(frame)
    if frame then UI._fontRoots[frame] = true end
end









local function OwnFontObjects()
    local set = {}
    for _, obj in pairs(UI.FontObjects) do set[obj] = true end
    return set
end

local function Reapply(fs, own)
    local fo = fs.GetFontObject and fs:GetFontObject()
    if not (fo and own[fo]) then return end
    local r, g, b, a = fs:GetTextColor()
    local jh, jv = fs:GetJustifyH(), fs:GetJustifyV()
    local sr, sg, sb, sa = fs:GetShadowColor()
    local sx, sy = fs:GetShadowOffset()
    local spacing = fs:GetSpacing()
    fs:SetFontObject(fo)
    fs:SetTextColor(r, g, b, a)
    fs:SetJustifyH(jh)
    fs:SetJustifyV(jv)
    fs:SetShadowColor(sr, sg, sb, sa)
    fs:SetShadowOffset(sx, sy)
    fs:SetSpacing(spacing)
end

local function Nudge(frame, own, seen)
    if not frame or seen[frame] then return end
    seen[frame] = true
    local objType = frame.GetObjectType and frame:GetObjectType()
    if objType == "FontString" then
        Reapply(frame, own)

        local t = frame:GetText()
        if t and t ~= "" then
            frame:SetText("")
            frame:SetText(t)
        end
        return
    end

    if frame.GetChildren then
        for _, child in ipairs({ frame:GetChildren() }) do Nudge(child, own, seen) end
    end
    if frame.GetRegions then
        for _, region in ipairs({ frame:GetRegions() }) do Nudge(region, own, seen) end
    end
end

function UI:RefreshSettingsFont()
    self:ApplySettingsFont()


    local registry = self._settingsFontStrings
    if registry then



        for fs, entry in pairs(registry) do
            if fs.GetObjectType then

                self:SetSettingsFont(fs, entry.size, entry.outline)
            end
        end
    end

    local own, seen = OwnFontObjects(), {}
    for root in pairs(UI._fontRoots) do Nudge(root, own, seen) end
    if self.Pages then
        for _, page in pairs(self.Pages) do
            if page.child then Nudge(page.child, own, seen) end
        end
    end
end
