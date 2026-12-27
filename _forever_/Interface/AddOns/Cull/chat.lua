-- Cull: Chat Enhancements
-- Clickable URLs in chat, /chatcopy bulk copy, Trade channel join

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

local function Usable(value)
    return type(value) == "string" and not IsSecret(value)
end

local function ChatRestricted()
    if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() then return true end
    return IsInInstance() == true
end

local function CleanURL(url)
    while #url > 0 and TRAILING_PUNCT[url:sub(-1)] do
        url = url:sub(1, -2)
    end
    return url
end

-- ============
-- Text stripping (shared)
-- ============
local function StripNonColorFormatting(text)
    if not text or IsSecret(text) then return "" end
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
    if ChatRestricted() or not Usable(msg) then return end
    -- Skip if message already contains hyperlinks wrapping URLs (another addon handled it)
    if msg:find("|Hurl:") or msg:find("|Hcullurl:") then return end

    local changed = false
    for _, pattern in ipairs(URL_PATTERNS) do
        msg = msg:gsub(pattern, function(url)
            url = CleanURL(url)
            if #url < 5 then return url end
            changed = true
            return ColorCode(CullColors.link) .. "|Hcullurl:" .. url .. "|h[" .. url .. "]|h|r"
        end)
        if changed then break end
    end
    if changed then
        return false, msg, ...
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
    f:SetBackdropColor(unpack(CullColors.editBackdrop))
    f:SetBackdropBorderColor(unpack(CullColors.editBorder))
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
local COPY_MIN_WIDTH = 500
local COPY_MAX_WIDTH = 1100
local COPY_HEIGHT_RATIO = 1.2
local COPY_SCREEN_MARGIN = 40
local COPY_HEIGHT = 400
local COPY_CHROME_WIDTH = 56
local DOUBLE_CLICK_SECONDS = 0.4
local COPY_EVENTS = { "PLAYER_REGEN_DISABLED", "DISPLAY_SIZE_CHANGED", "UI_SCALE_CHANGED" }
local UTF8_CHAR = "^[%z\1-\127\194-\244][\128-\191]*"
local copyWindow
local snapshot
local cursorBeforeKey
local clickCount, lastClickTime, lastClickPos = 0, 0, -1

-- Height based like chatscale.lua so an ultrawide stays sane; the cap keeps lines readable at the fixed chat font.
local function CopyWidth(uiWidth, uiHeight)
    local width = math.min(COPY_MAX_WIDTH, math.max(COPY_MIN_WIDTH, uiHeight * COPY_HEIGHT_RATIO))
    return math.min(width, uiWidth - 2 * COPY_SCREEN_MARGIN)
end

-- Splits text into units of one character each, except color codes, which are one "code" unit.
-- Positions are character indexes, as the EditBox uses, not bytes.
local function Units(text)
    local units, index, pos = {}, 0, 1
    while pos <= #text do
        local code = text:match("^|c%x%x%x%x%x%x%x%x", pos) or text:match("^|r", pos)
        local unit
        if code then
            unit = { first = index + 1, last = index + #code, kind = "code" }
            index, pos = index + #code, pos + #code
        else
            local char = text:match(UTF8_CHAR, pos) or text:sub(pos, pos)
            local kind = "punct"
            if char == "\n" then kind = "newline"
            elseif char:find("^%s") then kind = "space"
            elseif char:find("^[%w_']") or char:byte() >= 128 then kind = "word" end
            unit = { first = index + 1, last = index + 1, kind = kind }
            index, pos = index + 1, pos + #char
        end
        units[#units + 1] = unit
    end
    return units
end

-- Returns start and end (exclusive-start, as HighlightText takes them) for a double click (word) or triple click (line)
-- at caret position `cursor`. Color codes are transparent, so they never end up at the edge of a selection.
local function SelectionRange(text, cursor, clicks)
    local units = Units(text)
    local at
    for i, unit in ipairs(units) do
        if unit.last >= cursor + 1 then at = i break end
    end
    if not at then at = #units end
    while at > 1 and (units[at].kind == "newline" or units[at].kind == "code") do at = at - 1 end
    if at == 0 or units[at].kind == "newline" or units[at].kind == "code" then return end

    local function same(unit)
        if unit.kind == "code" then return true end
        if clicks >= 3 then return unit.kind ~= "newline" end
        return unit.kind == units[at].kind
    end
    local lo, hi = at, at
    while lo > 1 and same(units[lo - 1]) do lo = lo - 1 end
    while hi < #units and same(units[hi + 1]) do hi = hi + 1 end
    while units[lo].kind == "code" do lo = lo + 1 end
    while units[hi].kind == "code" do hi = hi - 1 end
    if lo > hi then return end
    return units[lo].first - 1, units[hi].last
end

CullChat.CopyWidth = CopyWidth
CullChat.SelectionRange = SelectionRange

local userSized = false
local COPY_MIN_HEIGHT = 200
local COPY_GRIP_SIZE = 28
local COPY_GRIP_INSET = 3
local COPY_FOOTER = 14
local GRIP_TEXTURE = "Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-"

local function ApplyCopyBounds(f)
    local maxWidth = UIParent:GetWidth() - 2 * COPY_SCREEN_MARGIN
    local maxHeight = UIParent:GetHeight() - 2 * COPY_SCREEN_MARGIN
    local minWidth, minHeight = math.min(COPY_MIN_WIDTH, maxWidth), math.min(COPY_MIN_HEIGHT, maxHeight)
    if f.SetResizeBounds then
        f:SetResizeBounds(minWidth, minHeight, maxWidth, maxHeight)
    else
        f:SetMinResize(minWidth, minHeight)
        f:SetMaxResize(maxWidth, maxHeight)
    end
    return maxWidth, maxHeight
end

-- A size the player dragged to is kept for the session, only pulled back inside the screen.
local function ApplyCopyWidth(f)
    local maxWidth, maxHeight = ApplyCopyBounds(f)
    local width = userSized and math.min(f:GetWidth(), maxWidth) or CopyWidth(UIParent:GetWidth(), UIParent:GetHeight())
    f:SetWidth(width)
    if userSized then f:SetHeight(math.min(f:GetHeight(), maxHeight)) end
    f.editBox:SetWidth(width - COPY_CHROME_WIDTH)
end

local function CreateResizeGrip(f)
    local grip = CreateFrame("Button", "CullChatCopyGrip", f)
    grip:SetSize(COPY_GRIP_SIZE, COPY_GRIP_SIZE)
    grip:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -COPY_GRIP_INSET, COPY_GRIP_INSET)
    grip:SetFrameLevel(f:GetFrameLevel() + 10)
    grip:SetNormalTexture(GRIP_TEXTURE .. "Up")
    grip:GetNormalTexture():SetVertexColor(unpack(CullColors.gold))
    grip:SetHighlightTexture(GRIP_TEXTURE .. "Highlight")
    grip:SetPushedTexture(GRIP_TEXTURE .. "Down")
    grip:GetPushedTexture():SetVertexColor(unpack(CullColors.gold))
    grip:SetScript("OnMouseDown", function() f:StartSizing("BOTTOMRIGHT") end)
    grip:SetScript("OnMouseUp", function()
        f:StopMovingOrSizing()
        userSized = true
    end)
end

local function OnCopyMouseUp(self, button)
    if button ~= "LeftButton" then return end
    local now, pos = GetTime(), self:GetCursorPosition()
    if pos == lastClickPos and now - lastClickTime <= DOUBLE_CLICK_SECONDS then
        clickCount = math.min(clickCount + 1, 3)
    else
        clickCount = 1
    end
    lastClickTime, lastClickPos = now, pos
    if clickCount < 2 then return end
    local text, clicks = self:GetText(), clickCount
    -- The engine places the caret and starts its own selection around mouse up; select on the next frame so ours wins.
    C_Timer.After(0, function()
        local first, last = SelectionRange(text, pos, clicks)
        if CullLogActive("chatcopy") then CullLog("chatcopy", "click %d at %d -> %s..%s", clicks, pos, tostring(first), tostring(last)) end
        if first then self:HighlightText(first, last) end
    end)
end

local function CreateCopyWindow()
    local f = CreateFrame("Frame", "CullChatCopyWindow", UIParent, "BasicFrameTemplateWithInset")
    f:SetSize(COPY_MIN_WIDTH, COPY_HEIGHT)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:SetResizable(true)
    f:SetScript("OnSizeChanged", function(self, width)
        if self.editBox then self.editBox:SetWidth(width - COPY_CHROME_WIDTH) end
    end)
    f:Hide()

    if f.TitleText then
        f.TitleText:SetText("Chat Copy")
    end

    local scroll = CreateFrame("ScrollFrame", "CullChatCopyScroll", f, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", f.InsetBg or f.Inset, "TOPLEFT", 6, -6)
    scroll:SetPoint("BOTTOMRIGHT", f.InsetBg or f.Inset, "BOTTOMRIGHT", -24, COPY_FOOTER)

    local editBox = CreateFrame("EditBox", "CullChatCopyEditBox", scroll)
    editBox:SetMultiLine(true)
    editBox:SetAutoFocus(false)
    editBox:SetFontObject(ChatFontNormal)
    editBox:SetWidth(COPY_MIN_WIDTH - COPY_CHROME_WIDTH)
    editBox:SetScript("OnEscapePressed", function() f:Hide() end)
    editBox:SetScript("OnKeyDown", function(self) cursorBeforeKey = self:GetCursorPosition() end)
    -- Read-only: any edit the player makes is undone.
    editBox:SetScript("OnTextChanged", function(self, userInput)
        if userInput and snapshot then
            self:SetText(snapshot)
            self:SetCursorPosition(cursorBeforeKey or 0)
        end
    end)
    editBox:SetScript("OnMouseUp", OnCopyMouseUp)

    scroll:SetScrollChild(editBox)
    f.editBox = editBox
    CreateResizeGrip(f)

    f:SetScript("OnShow", function(self)
        for _, event in ipairs(COPY_EVENTS) do CullRegisterEvent(self, event) end
    end)
    f:SetScript("OnHide", function(self)
        for _, event in ipairs(COPY_EVENTS) do self:UnregisterEvent(event) end
        snapshot, cursorBeforeKey = nil, nil
        clickCount, lastClickTime, lastClickPos = 0, 0, -1
        self.editBox:SetText("")
    end)
    f:SetScript("OnEvent", function(self, event)
        if event == "PLAYER_REGEN_DISABLED" then
            self.editBox:ClearFocus()
        else
            -- UIParent may not have resized yet when this fires.
            C_Timer.After(0, function() if self:IsShown() then ApplyCopyWidth(self) end end)
        end
    end)

    return f
end

local function ShowChatCopy(chatFrame)
    if not copyWindow then
        copyWindow = CreateCopyWindow()
    end

    chatFrame = chatFrame or SELECTED_CHAT_FRAME or DEFAULT_CHAT_FRAME
    if not chatFrame or not chatFrame.GetNumMessages then
        CullPrint("No active chat frame found.", CullColors.alert)
        return
    end

    local lines, hidden = {}, 0
    local count = chatFrame:GetNumMessages()
    for i = 1, count do
        local text, r, g, b = chatFrame:GetMessageInfo(i)
        -- Drop the line whole, or the colour maths below runs on secret numbers.
        if text and not IsSecret(text) and not IsSecret(r) then
            text = StripNonColorFormatting(text)
            if r and g and b then
                local color = ColorCode({ r, g, b })
                text = color .. text .. "|r"
            end
            table.insert(lines, text)
        elseif text then
            hidden = hidden + 1
        end
    end

    local content = table.concat(lines, "\n")
    if copyWindow.TitleText then
        copyWindow.TitleText:SetText(hidden > 0 and ("Chat Copy (%d hidden)"):format(hidden) or "Chat Copy")
    end
    ApplyCopyWidth(copyWindow)
    snapshot = content
    copyWindow.editBox:SetText(content)
    copyWindow:Show()
    copyWindow.editBox:SetCursorPosition(#content)
    -- A focused edit box swallows keybinds, so never take focus in combat.
    if not InCombatLockdown() then copyWindow.editBox:SetFocus() end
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
-- Split tabs (Loot, Whispers, Trade)
-- ============
local SPLIT_TABS = {
    { name = "Loot", groups = { "LOOT", "MONEY" } },
    { name = "Whispers", groups = { "WHISPER", "BN_WHISPER" } },
    { name = "Trade", channels = { _G["TRADE"] or "Trade" } },
}
local JOIN_DELAY_SECONDS = 5

local function FindChatWindow(name)
    if not GetChatWindowInfo then return end
    for i = 1, (NUM_CHAT_WINDOWS or 0) do
        if GetChatWindowInfo(i) == name then return _G["ChatFrame" .. i], i end
    end
end
CullChat.SplitTabs = SPLIT_TABS
CullChat.FindChatWindow = FindChatWindow
CullChat.ChatRestricted = ChatRestricted

local function ChannelMatches(tabInfo, name)
    local lowered = name:lower()
    for _, base in ipairs(tabInfo.channels or {}) do
        if lowered:sub(1, #base) == base:lower() then return true end
    end
    return false
end

local function IsChannelJoined(tabInfo)
    local list = { GetChannelList() }
    for i = 2, #list, 3 do
        if ChannelMatches(tabInfo, list[i]) then return true end
    end
    return false
end

-- Trade is only auto-joined in cities, so elsewhere the tab would stay empty; join it once the server's own joins have settled.
local function JoinMissingChannels()
    if not (JoinPermanentChannel and GetChannelList) or ChatRestricted() then return end
    for _, tabInfo in ipairs(SPLIT_TABS) do
        if tabInfo.channels and FindChatWindow(tabInfo.name) and not IsChannelJoined(tabInfo) then
            CullLog("chat", "joining %s, not in channel list", tabInfo.channels[1])
            JoinPermanentChannel(tabInfo.channels[1])
        end
    end
end

-- ============
-- Init
-- ============
local filtersActive = false
local instanceSeen = false

-- Filters taint Blizzard's handling of their event. Once an instance has put secret values in the chat history, tainted handling
-- of any line errors (HistoryKeeper.lua:9), so filters return only after a /reload.
local function SetFilters(active)
    if active == filtersActive then return end
    filtersActive = active
    local change = active and ChatFrame_AddMessageEventFilter or ChatFrame_RemoveMessageEventFilter
    for _, event in ipairs(CHAT_EVENTS) do change(event, URLFilter) end
end

local function Initialize()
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

    if GetChannelList then C_Timer.After(JOIN_DELAY_SECONDS, JoinMissingChannels) end
end

local f = CreateFrame("Frame")
local initialized = false
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:SetScript("OnEvent", function()
    if IsInInstance() then instanceSeen = true end
    SetFilters(not instanceSeen)
    if initialized then return end
    initialized = true
    Initialize()
end)

-- Slash command
SLASH_CHATCOPY1 = "/chatcopy"
SlashCmdList["CHATCOPY"] = function() ShowChatCopy() end

-- ============
-- Feature Registry
-- ============
table.insert(CullFeatures, { module = "Chat", label = "Clickable URLs", description = "Wraps URLs in chat as clickable links; click to copy. Not active inside instances, where chat filters taint Blizzard's chat handling" })
table.insert(CullFeatures, { module = "Chat", label = "Copy Chat", description = "Copy button on chat frames + /chatcopy slash command" })
table.insert(CullFeatures, { module = "Chat", label = "Loot, Whispers and Trade Tabs", description = "Loot, Whispers and Trade chat tabs, created once per character by /cull bulldoze --force. Joins the Trade channel outside instances so the Trade tab has lines" })
-- GENERATED, edit src/modules/chat.lua
