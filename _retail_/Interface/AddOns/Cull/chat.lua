-- Cull: Chat Enhancements
-- Clickable URLs in chat, short channel names, /chatcopy bulk copy

-- ============
-- URL patterns
-- ============
local URL_PATTERNS = {
    "(https?://[%w%.%-_~:/?#%[%]@!$&'()*+,;=%%]+)",
    "(www%.[%w%.%-]+%.[%a][%a]+[%w%.%-_~:/?#%[%]@!$&'()*+,;=%%]*)",
}

local TRAILING_PUNCT = {
    ["."] = true,
    [","] = true,
    [")"] = true,
    [";"] = true,
    [":"] = true,
}

local function CleanURL(url)
    while #url > 0 and TRAILING_PUNCT[url:sub(-1)] do
        url = url:sub(1, -2)
    end
    return url
end

-- Chat text can arrive as a secret string in 12.1; string ops on one error.
local issecretvalue = issecretvalue or function() return false end

-- ============
-- Text stripping (shared)
-- ============
local function StripFormatting(text)
    if not text or issecretvalue(text) then return "" end
    -- Remove textures and atlas refs first (they don't nest)
    text = text:gsub("|T.-|t", "")
    text = text:gsub("|A.-|a", "")
    -- Replace hyperlinks with their display text (use .- to handle nested color codes)
    text = text:gsub("|H.-|h(.-)|h", "%1")
    -- Remove color codes
    text = text:gsub("|c%x%x%x%x%x%x%x%x", "")
    text = text:gsub("|r", "")
    -- Remaining escapes
    text = text:gsub("|n", "\n")
    return text
end

local function StripNonColorFormatting(text)
    if not text or issecretvalue(text) then return "" end
    text = text:gsub("|T.-|t", "")
    text = text:gsub("|A.-|a", "")
    text = text:gsub("|H.-|h(.-)|h", "%1")
    text = text:gsub("|n", "\n")
    return text
end

-- ============
-- URL wrapping filter
-- ============
local CHAT_EVENTS = {
    "CHAT_MSG_SAY", "CHAT_MSG_YELL",
    "CHAT_MSG_GUILD", "CHAT_MSG_OFFICER",
    "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER",
    "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER",
    "CHAT_MSG_INSTANCE_CHAT", "CHAT_MSG_INSTANCE_CHAT_LEADER",
    "CHAT_MSG_WHISPER", "CHAT_MSG_WHISPER_INFORM",
    "CHAT_MSG_BN_WHISPER", "CHAT_MSG_BN_WHISPER_INFORM",
    "CHAT_MSG_CHANNEL",
}

local function URLFilter(_, _, msg, ...)
    if issecretvalue(msg) then return end
    -- Skip if message already contains hyperlinks wrapping URLs (another addon handled it)
    if msg:find("|Hurl:") or msg:find("|Hcullurl:") then return end

    local changed = false
    for _, pattern in ipairs(URL_PATTERNS) do
        msg = msg:gsub(pattern, function(url)
            url = CleanURL(url)
            if #url < 5 then return url end
            changed = true
            return "|cff00ccff|Hcullurl:" .. url .. "|h[" .. url .. "]|h|r"
        end)
        if changed then break end
    end
    if changed then
        return false, msg, ...
    end
end

-- ============
-- Short channel names
-- ============
-- The numbered-channel prefix is built in code, not a global string, so rewrite it in AddMessage.
-- Group labels are read from the client's own CHAT_*_GET strings, so every client and locale works.
local CHANNEL_LINK = "(|Hchannel:channel:%d+|h)%[(%d+)%. [^%]]*%](|h) ?"
local LABEL_LINK = "(|Hchannel:[^|]*|h)%[([^%]]*)%](|h) ?"
local SHORT_LABELS_BY_CHAT_TYPE = {
    PARTY = "P", PARTY_LEADER = "PL", PARTY_GUIDE = "DG",
    RAID = "R", RAID_LEADER = "RL", RAID_WARNING = "RW",
    INSTANCE_CHAT = "I", INSTANCE_CHAT_LEADER = "IL",
    GUILD = "G", OFFICER = "O",
}
-- "%s says: " style formats lose the verb, since the line color already tells you the type.
local VERB_CHAT_TYPES = { "SAY", "YELL", "WHISPER" }
local PLAYER_LINK = "(|Hplayer:[^|]*|h%[[^%]]*%]|h)"
local linkLabels = {}
local bareLabels = {}
local verbPatterns = {}

local function BuildShortLabels()
    linkLabels, bareLabels, verbPatterns = {}, {}, {}
    for chatType, short in pairs(SHORT_LABELS_BY_CHAT_TYPE) do
        local format = _G["CHAT_" .. chatType .. "_GET"]
        local label = format and format:match("%[(.-)%]")
        if label then
            if format:find("|h%[") then
                linkLabels[label] = short
            else
                bareLabels[#bareLabels + 1] = { pattern = "%[" .. (label:gsub("%p", "%%%0")) .. "%] ?", short = "[" .. short .. "]" }
            end
        end
    end
    for _, chatType in ipairs(VERB_CHAT_TYPES) do
        local format = _G["CHAT_" .. chatType .. "_GET"]
        local verb = format and format:match("^%%s( .+):%s$")
        if verb then
            verbPatterns[#verbPatterns + 1] = PLAYER_LINK .. (verb:gsub("%p", "%%%0")) .. ": "
        end
    end
end

local function ShortenLabel(link, label, close)
    local short = linkLabels[label]
    if short then return link .. "[" .. short .. "]" .. close end
end

local function ShortenChannelNames(text)
    text = text:gsub(CHANNEL_LINK, "%1[%2]%3")
    text = text:gsub(LABEL_LINK, ShortenLabel)
    for _, bare in ipairs(bareLabels) do
        text = text:gsub(bare.pattern, bare.short, 1)
    end
    for _, pattern in ipairs(verbPatterns) do
        text = text:gsub(pattern, "%1: ", 1)
    end
    return text
end

local function WrapAddMessage(chatFrame)
    local original = chatFrame.AddMessage
    if chatFrame.__cullShortChannels or not original then return end
    chatFrame.__cullShortChannels = true
    chatFrame.AddMessage = function(self, text, ...)
        if type(text) == "string" and not issecretvalue(text) then
            text = ShortenChannelNames(text)
        end
        return original(self, text, ...)
    end
end

local function WrapAllChatFrames()
    BuildShortLabels()
    for i = 1, (NUM_CHAT_WINDOWS or 50) do
        local cf = _G["ChatFrame" .. i]
        if cf then WrapAddMessage(cf) end
    end
end

-- ============
-- Copy popup (single value)
-- ============
local copyBox

local function CreateCopyBox()
    local f = CreateFrame("EditBox", "CullChatCopyBox", UIParent, "BackdropTemplate")
    f:SetSize(400, 28)
    f:SetFrameStrata("DIALOG")
    f:SetAutoFocus(true)
    f:SetFontObject(ChatFontNormal)
    f:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 },
    })
    f:SetBackdropColor(0, 0, 0, 0.9)
    f:SetBackdropBorderColor(0.3, 0.3, 0.3, 1)
    f:SetTextInsets(6, 6, 0, 0)
    f:Hide()

    f:SetScript("OnEscapePressed", function(self) self:Hide() end)
    f:SetScript("OnEditFocusLost", function(self) self:Hide() end)
    f:SetScript("OnEnterPressed", function(self) self:Hide() end)

    return f
end

local function ShowCopyBox(text)
    if not copyBox then
        copyBox = CreateCopyBox()
    end

    local x, y = GetCursorPosition()
    local scale = UIParent:GetEffectiveScale()
    x, y = x / scale, y / scale

    copyBox:ClearAllPoints()
    copyBox:SetPoint("BOTTOM", UIParent, "BOTTOMLEFT", x, y + 10)
    copyBox:SetText(text)
    copyBox:Show()
    copyBox:HighlightText()
    copyBox:SetFocus()
end

-- Published so other modules can reuse the copy affordance. chat.lua loads
-- before them, so the table is there by the time they run.
CullChat = CullChat or {}
CullChat.ShowCopyBox = ShowCopyBox

-- ============
-- Bulk copy window (/chatcopy)
-- ============
local copyWindow

local function CreateCopyWindow()
    local f = CreateFrame("Frame", "CullChatCopyWindow", UIParent, "BasicFrameTemplateWithInset")
    f:SetSize(500, 400)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:Hide()
    f:SetScript("OnHide", function(self) self.editBox:SetText("") end)
    tinsert(UISpecialFrames, "CullChatCopyWindow")

    if f.TitleText then
        f.TitleText:SetText("Chat Copy")
    end

    local scroll = CreateFrame("ScrollFrame", "CullChatCopyScroll", f, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", f.InsetBg or f.Inset, "TOPLEFT", 6, -6)
    scroll:SetPoint("BOTTOMRIGHT", f.InsetBg or f.Inset, "BOTTOMRIGHT", -24, 6)

    local editBox = CreateFrame("EditBox", "CullChatCopyEditBox", scroll)
    editBox:SetMultiLine(true)
    editBox:SetAutoFocus(false)
    editBox:SetFontObject(ChatFontNormal)
    editBox:SetWidth(440)
    editBox:SetScript("OnEscapePressed", function() f:Hide() end)

    scroll:SetScrollChild(editBox)
    f.editBox = editBox

    return f
end

local function ShowChatCopy(chatFrame)
    if not copyWindow then
        copyWindow = CreateCopyWindow()
    end

    chatFrame = chatFrame or SELECTED_CHAT_FRAME or DEFAULT_CHAT_FRAME
    if not chatFrame or not chatFrame.GetNumMessages then
        CullPrint("No active chat frame found.", "|cffff6600")
        return
    end

    local lines = {}
    local count = chatFrame:GetNumMessages()
    for i = 1, count do
        local text, r, g, b = chatFrame:GetMessageInfo(i)
        -- Drop the line whole, or the colour maths below runs on secret numbers.
        if text and not issecretvalue(text) and not issecretvalue(r) then
            text = StripNonColorFormatting(text)
            if r and g and b then
                local color = string.format("|cff%02x%02x%02x", r * 255, g * 255, b * 255)
                text = color .. text .. "|r"
            end
            table.insert(lines, text)
        end
    end

    local content = table.concat(lines, "\n")
    copyWindow.editBox:SetText(content)
    copyWindow.editBox:SetWidth(copyWindow:GetWidth() - 56)
    copyWindow:Show()
    copyWindow.editBox:SetCursorPosition(#content)
    copyWindow.editBox:HighlightText()
    copyWindow.editBox:SetFocus()
end

-- ============
-- Copy button on chat frames
-- ============
local function CreateCopyButton(chatFrame)
    local btn = CreateFrame("Button", nil, chatFrame)
    btn:SetSize(20, 20)
    btn:SetPoint("TOPRIGHT", chatFrame, "TOPRIGHT", -2, -2)
    btn:SetNormalFontObject(GameFontNormalSmall)
    btn:SetHighlightFontObject(GameFontHighlightSmall)
    btn:SetText(CullIcons.Markup("note", 16))
    btn:SetScript("OnClick", function() ShowChatCopy(chatFrame) end)
    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        ---@diagnostic disable-next-line: missing-parameter
        GameTooltip:SetText("Copy Chat")
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", GameTooltip_Hide)
    btn:SetFrameStrata("HIGH")
    btn:SetFrameLevel((chatFrame:GetFrameLevel() or 0) + 20)
    chatFrame.__cullCopyBtn = btn
end

local function AttachCopyButtons()
    for i = 1, (NUM_CHAT_WINDOWS or 50) do
        local cf = _G["ChatFrame" .. i]
        if cf and not cf.__cullCopyBtn then
            CreateCopyButton(cf)
        end
    end
end

-- ============
-- Init
-- ============
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_ENTERING_WORLD")

    -- Register URL filter on all chat events
    for _, event in ipairs(CHAT_EVENTS) do
        ChatFrame_AddMessageEventFilter(event, URLFilter)
    end

    -- Register handler for cullurl: hyperlinks (defer to next frame to avoid focus race)
    LinkUtil.RegisterLinkHandler("cullurl", function(link, text, linkData)
        local url = linkData.options
        if url and url ~= "" then
            C_Timer.After(0, function() ShowCopyBox(url) end)
        end
    end)

    -- Attach copy buttons to chat frames
    AttachCopyButtons()
    hooksecurefunc("FCF_OpenTemporaryWindow", AttachCopyButtons)
    hooksecurefunc("FCF_OpenNewWindow", AttachCopyButtons)

    WrapAllChatFrames()
    hooksecurefunc("FCF_OpenTemporaryWindow", WrapAllChatFrames)
    hooksecurefunc("FCF_OpenNewWindow", WrapAllChatFrames)
end)

-- Slash command
SLASH_CHATCOPY1 = "/chatcopy"
SlashCmdList["CHATCOPY"] = ShowChatCopy

-- ============
-- Feature Registry
-- ============
table.insert(CullFeatures, { module = "Chat", label = "Clickable URLs", description = "Wraps URLs in chat as clickable links; click to copy" })
table.insert(CullFeatures, { module = "Chat", label = "Copy Chat", description = "Copy button on chat frames + /chatcopy slash command" })
table.insert(CullFeatures, { module = "Chat", label = "Short Channel Names", description = "Shows numbered chat channels as [1] instead of [1. General - Zone]" })
-- GENERATED, edit src/modules/chat.lua
