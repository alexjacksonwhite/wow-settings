local addonName, NS = ...
local UI = NS.__DandersUI
if not UI then return end









local ipairs, pairs, tinsert, tremove, wipe = ipairs, pairs, table.insert, table.remove, table.wipe
local max, min = math.max, math.min
local CreateFrame, UIParent = CreateFrame, UIParent
local PlaySound, SOUNDKIT = PlaySound, SOUNDKIT
local BackdropTemplateMixin, Mixin = BackdropTemplateMixin, Mixin
local UISpecialFrames = UISpecialFrames

local C = UI.DialogColors









local function CreatePopupButton(host, parent, text, width, height, tone)
    local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    host:StyleButton(btn, { width = width or 120, height = height or 28, tone = tone })

    btn.Text = btn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")


    btn.Text:SetPoint("LEFT", 6, 0)
    btn.Text:SetPoint("RIGHT", -6, 0)
    btn.Text:SetJustifyH("CENTER")
    btn.Text:SetJustifyV("MIDDLE")
    btn.Text:SetWordWrap(true)
    btn.Text:SetText(text)
    local tl = tone and UI.ButtonToneLabel and UI.ButtonToneLabel[tone]
    if tl then
        btn.Text:SetTextColor(tl[1], tl[2], tl[3])
    else
        btn.Text:SetTextColor(C.text.r, C.text.g, C.text.b)
    end

    btn:SetScript("OnClick", function(self)
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        if self.onClick then self.onClick(self) end
    end)

    return btn
end





local PopupFrame = nil
local FRAME_WIDTH = 440
local CONTENT_PADDING = 20


local popupMode = nil

local function HideInputWidgets(f)
    if f.InputBox then f.InputBox:Hide() end
    if f.InputAreaBox then f.InputAreaBox:Hide() end
end

local function CreatePopupFrame(host)
    if PopupFrame then return PopupFrame end

    local f = CreateFrame("Frame", "DFPopupFrame", UIParent, "BackdropTemplate")





    f:SetScale(host:Call("getScale") or 1)

    f:SetSize(FRAME_WIDTH, 300)
    f:SetPoint("CENTER")
    f:SetFrameStrata("FULLSCREEN_DIALOG")
    f:SetFrameLevel(250)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:SetClampedToScreen(true)
    f:Hide()
    host:CreateElementBackdrop(f, { bgColor = C.background, borderColor = { 0, 0, 0, 1 }, edgeSize = 2 })





    local titleBar = CreateFrame("Frame", nil, f, "BackdropTemplate")
    titleBar:SetPoint("TOPLEFT", 2, -2)
    titleBar:SetPoint("TOPRIGHT", -2, -2)
    titleBar:SetHeight(32)
    if not titleBar.SetBackdrop then Mixin(titleBar, BackdropTemplateMixin) end
    host:CreateElementBackdrop(titleBar, {
        outline = false,
        bgColor     = { C.panel.r, C.panel.g, C.panel.b, 1 },
    })
    titleBar:RegisterForDrag("LeftButton")
    titleBar:SetScript("OnDragStart", function() f:StartMoving() end)
    titleBar:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)
    titleBar:EnableMouse(true)


    local stripe = f:CreateTexture(nil, "OVERLAY")
    stripe:SetPoint("TOPLEFT", 2, -2)
    stripe:SetPoint("TOPRIGHT", -2, -2)
    stripe:SetHeight(2)
    local ac = host:GetAccent()
    stripe:SetColorTexture(ac.r, ac.g, ac.b, 1)
    f.AccentStripe = stripe


    local titleText = titleBar:CreateFontString(nil, "OVERLAY", "DFFontNormalLarge")
    titleText:SetPoint("CENTER")
    titleText:SetTextColor(C.text.r, C.text.g, C.text.b)
    f.TitleText = titleText


    local closeBtn = host:CreateCloseButton(titleBar, { onClick = function()
        host:Call("onPopupOpen")
        f:Hide()
    end })
    closeBtn:SetPoint("RIGHT", -6, 0)





    local content = CreateFrame("Frame", nil, f)
    content:SetPoint("TOPLEFT", titleBar, "BOTTOMLEFT", CONTENT_PADDING, -CONTENT_PADDING)
    content:SetPoint("TOPRIGHT", titleBar, "BOTTOMRIGHT", -CONTENT_PADDING, -CONTENT_PADDING)

    f.Content = content



    local messageText = content:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    messageText:SetPoint("TOPLEFT")
    messageText:SetPoint("TOPRIGHT")
    messageText:SetJustifyH("LEFT")
    messageText:SetSpacing(3)
    messageText:SetTextColor(C.text.r, C.text.g, C.text.b)
    f.MessageText = messageText


    local alertIcon = content:CreateTexture(nil, "OVERLAY")
    alertIcon:SetSize(32, 32)
    alertIcon:SetPoint("TOPLEFT")
    alertIcon:Hide()
    f.AlertIcon = alertIcon








    local buttonBar = CreateFrame("Frame", nil, f)
    buttonBar:SetPoint("BOTTOMLEFT", 2, 2)
    buttonBar:SetPoint("BOTTOMRIGHT", -2, 2)
    buttonBar:SetHeight(36)
    if not buttonBar.SetBackdrop then Mixin(buttonBar, BackdropTemplateMixin) end
    host:CreateElementBackdrop(buttonBar, {
        outline = false,
        bgColor     = { C.panel.r, C.panel.g, C.panel.b, 1 },
    })
    f.ButtonBar = buttonBar


    content:SetPoint("BOTTOMLEFT", buttonBar, "TOPLEFT", CONTENT_PADDING, CONTENT_PADDING)
    content:SetPoint("BOTTOMRIGHT", buttonBar, "TOPRIGHT", -CONTENT_PADDING, CONTENT_PADDING)



    f.alertButtonFrames = {}






    tinsert(UISpecialFrames, "DFPopupFrame")

    PopupFrame = f
    host:AddFontRoot(f)
    return f
end















local inputConfig, inputResolved
local function ResolveOutgoingInput()
    if popupMode == "input" and not inputResolved and inputConfig then
        inputResolved = true
        local prev = inputConfig
        if prev.onCancel then prev.onCancel() end
    end
end

local function ConfigureForAlert(host, config)
    local L = host.hooks.L
    ResolveOutgoingInput()
    local f = CreatePopupFrame(host)



    if f.AccentStripe then
        local ac = host:GetAccent()
        f.AccentStripe:SetColorTexture(ac.r, ac.g, ac.b, 1)
    end


    host:Call("onPopupOpen")
    popupMode = "alert"


    f.TitleText:SetText(config.title or L["Notice"])



    if config.tone and host.GetToneColor then
        local c = host:GetToneColor(config.tone)
        f.TitleText:SetTextColor(c[1], c[2], c[3])
    else
        f.TitleText:SetTextColor(C.text.r, C.text.g, C.text.b)
    end


    local width = config.width or FRAME_WIDTH
    f:SetWidth(width)




    HideInputWidgets(f)


    f.MessageText:ClearAllPoints()
    if config.icon then
        f.AlertIcon:SetTexture(config.icon)
        f.AlertIcon:Show()
        f.MessageText:SetPoint("TOPLEFT", f.AlertIcon, "TOPRIGHT", 10, 0)
        f.MessageText:SetPoint("TOPRIGHT", f.Content, "TOPRIGHT")
    else
        f.AlertIcon:Hide()
        f.MessageText:SetPoint("TOPLEFT", f.Content, "TOPLEFT")
        f.MessageText:SetPoint("TOPRIGHT", f.Content, "TOPRIGHT")
    end


    f.MessageText:SetText(config.message or "")
    f.MessageText:Show()


    local buttons = config.buttons or {}
    local numButtons = #buttons
    local btnWidth = config.buttonWidth or 100
    local btnHeight = config.buttonHeight or 26
    local btnSpacing = 8
    local totalBtnWidth = numButtons * btnWidth + (numButtons - 1) * btnSpacing
    local startX = -totalBtnWidth / 2 + btnWidth / 2


    local desiredBarHeight = math.max(36, btnHeight + 10)
    f.ButtonBar:SetHeight(desiredBarHeight)



    for _, btn in pairs(f.alertButtonFrames) do
        btn:Hide()
    end





    for i, btnConfig in ipairs(buttons) do
        local tone = btnConfig.tone
        local key = tone and (tone .. ":" .. i) or i
        local btn = f.alertButtonFrames[key]
        if not btn then
            btn = CreatePopupButton(host, f.ButtonBar, "", btnWidth, btnHeight, tone)
            f.alertButtonFrames[key] = btn
        end

        btn.Text:SetText(btnConfig.label or L["OK"])
        btn:SetSize(btnWidth, btnHeight)
        btn:ClearAllPoints()
        btn:SetPoint("CENTER", f.ButtonBar, "CENTER", startX + (i - 1) * (btnWidth + btnSpacing), 0)
        btn.onClick = function()
            if btnConfig.onClick then
                btnConfig.onClick()
            end
            f:Hide()
        end
        btn:Show()
    end


    if numButtons == 0 then
        local btn = f.alertButtonFrames[1]
        if not btn then
            btn = CreatePopupButton(host, f.ButtonBar, L["OK"], btnWidth, 26)
            f.alertButtonFrames[1] = btn
        end
        btn.Text:SetText(L["OK"])
        btn:ClearAllPoints()
        btn:SetPoint("CENTER", f.ButtonBar, "CENTER", 0, 0)
        btn.onClick = function() f:Hide() end
        btn:Show()
    end


    local messageHeight = f.MessageText:GetStringHeight() or 18
    local iconHeight = config.icon and 32 or 0


    local contentHeight = max(messageHeight, iconHeight) + (config.extraContentHeight or 0)

    local barHeight = (f.ButtonBar and f.ButtonBar:GetHeight()) or 36
    local totalHeight = 34 + CONTENT_PADDING + contentHeight + CONTENT_PADDING + (barHeight + 2)
    totalHeight = max(totalHeight, 140)
    totalHeight = min(totalHeight, 500)
    f:SetHeight(totalHeight)

    f:ClearAllPoints()
    f:SetPoint("CENTER")
    f:Show()
end





function UI:ShowPopupAlert(config)
    if not config then
        self:Error("ShowPopupAlert: config is required")
        return
    end
    ConfigureForAlert(self, config)
end




function UI:DismissPopup()
    if not (PopupFrame and PopupFrame:IsShown()) then return false end
    self:Call("onPopupOpen")
    PopupFrame:Hide()
    return true
end










local INPUT_WIDTH      = 380
local INPUT_WIDTH_WIDE = 500
local INPUT_FIELD_H    = 24
local INPUT_AREA_H     = 96




inputResolved = false

local function EnsureInputWidgets(host, f)
    if f.InputBox then return end


    local eb = CreateFrame("EditBox", nil, f.Content)
    eb:SetHeight(INPUT_FIELD_H)
    eb:SetAutoFocus(false)
    host:StyleEditBox(eb)
    eb:Hide()
    f.InputBox = eb




    local box = host:CreateTextArea(f.Content)
    box:Hide()
    f.InputArea, f.InputAreaBox = box.EditBox, box




    f:HookScript("OnHide", function()
        if popupMode == "input" and not inputResolved then
            inputResolved = true
            if inputConfig and inputConfig.onCancel then inputConfig.onCancel() end
        end
    end)
end










function UI:ShowPopupInput(config)
    if not config then
        self:Error("ShowPopupInput: config is required")
        return
    end
    local host, L = self, self.hooks.L
    ResolveOutgoingInput()
    local f = CreatePopupFrame(host)
    EnsureInputWidgets(host, f)

    local multiline = config.multiline and true or false
    local width = config.width or (multiline and INPUT_WIDTH_WIDE or INPUT_WIDTH)
    local fieldH = multiline and INPUT_AREA_H or INPUT_FIELD_H
    local eb = multiline and f.InputArea or f.InputBox
    local widget = multiline and f.InputAreaBox or f.InputBox

    inputConfig, inputResolved = config, false

    local function Accept()
        inputResolved = true
        if config.onAccept then config.onAccept(eb:GetText()) end
    end
    local function Cancel()
        inputResolved = true
        if config.onCancel then config.onCancel() end
    end

    local buttons = {}
    if not config.readOnly then
        buttons[#buttons + 1] = { label = config.acceptLabel or L["OK"], onClick = Accept }
    end
    buttons[#buttons + 1] = {
        label = config.cancelLabel or (config.readOnly and L["Close"] or L["Cancel"]),
        onClick = Cancel,
    }

    ConfigureForAlert(host, {
        title              = config.title,
        message            = config.message,
        width              = width,
        buttons            = buttons,
        extraContentHeight = fieldH + 10,
    })
    popupMode = "input"


    ;(multiline and f.InputBox or f.InputAreaBox):Hide()
    widget:ClearAllPoints()
    widget:SetPoint("TOPLEFT", f.MessageText, "BOTTOMLEFT", 0, -10)
    widget:SetPoint("TOPRIGHT", f.MessageText, "BOTTOMRIGHT", 0, -10)
    widget:SetHeight(fieldH)
    widget:Show()



    if not multiline then
        f.InputBox:SetMaxLetters(config.maxLetters or 0)
        f.InputBox:SetScript("OnEnterPressed", function()
            if not config.readOnly then Accept() end
            f:Hide()
        end)
        f.InputBox:SetScript("OnEscapePressed", function() f:Hide() end)
    end

    local initial = config.text or ""
    eb:SetText(initial)


    eb:SetScript("OnTextChanged", config.readOnly and function(s, user)
        if user and s:GetText() ~= initial then
            s:SetText(initial)
            s:HighlightText()
        end
    end or nil)
    eb:HighlightText()
    eb:SetFocus()
end




function UI:IsPopupShown()
    return (PopupFrame and PopupFrame:IsShown()) and true or false
end
