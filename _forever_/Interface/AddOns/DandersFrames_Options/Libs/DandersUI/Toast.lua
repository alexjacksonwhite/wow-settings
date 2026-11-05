local addonName, NS = ...
local UI = NS.__DandersUI
if not UI then return end
























local CreateFrame, UIParent = CreateFrame, UIParent
local C_Timer = C_Timer
local max, type = math.max, type

local HOLD = 2
local FADE_IN = 0.1
local FADE_OUT = 0.2
local PAD = 12
local HEIGHT = 24
local BOTTOM_GAP = 14
local MIN_WIDTH = 80
local LEVEL_LIFT = 20







local function GetToast(host)
    local t = rawget(host, "_dfToast")
    if t then return t end

    t = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    t:EnableMouse(false)
    t:Hide()

    local text = t:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    text:SetPoint("CENTER")
    text:SetJustifyH("CENTER")
    t.Text = text

    rawset(host, "_dfToast", t)
    return t
end









local function Paint(host, t)
    local C = UI.Colors
    local s = UI.ResolveSurfaceStyle and UI.ResolveSurfaceStyle(host, nil) or nil
    if s then
        UI:ApplyRoundedChrome(t, {
            radius      = s.radius,
            borderWidth = s.borderWidth,
            fill        = { C.panel.r, C.panel.g, C.panel.b, 1 },
            border      = { C.border.r, C.border.g, C.border.b, 1 },
        })
    else
        if UI.RemoveRoundedChrome then UI:RemoveRoundedChrome(t) end
        host:CreateElementBackdrop(t, {
            bgColor     = { C.panel.r, C.panel.g, C.panel.b, 1 },
            borderColor = { C.border.r, C.border.g, C.border.b, 1 },
        })
    end
    t.Text:SetTextColor(C.text.r, C.text.g, C.text.b)
end











function UI:ShowToast(opts)
    if type(opts) ~= "table" then return nil end
    local parent, text = opts.parent, opts.text
    if not parent or type(text) ~= "string" or text == "" then return nil end

    local t = GetToast(self)



    t:SetParent(parent)
    t:ClearAllPoints()
    t:SetPoint("BOTTOM", parent, "BOTTOM", 0, BOTTOM_GAP)
    if parent.GetFrameLevel then
        t:SetFrameLevel((parent:GetFrameLevel() or 1) + LEVEL_LIFT)
    end

    t.Text:SetText(text)
    self:SetSettingsFont(t.Text, 11)
    Paint(self, t)
    t:SetSize(max(MIN_WIDTH, (t.Text:GetStringWidth() or 0) + PAD * 2), HEIGHT)





    UI.Fx.FadeIn(t, FADE_IN)

    local token = (rawget(self, "_dfToastToken") or 0) + 1
    rawset(self, "_dfToastToken", token)
    local hold = (type(opts.duration) == "number" and opts.duration >= 0) and opts.duration or HOLD
    if C_Timer and C_Timer.After then
        C_Timer.After(hold, function()
            if rawget(self, "_dfToastToken") ~= token then return end





            if not t:IsVisible() then t:Hide() return end
            UI.Fx.FadeOut(t, FADE_OUT, function() t:Hide() end)
        end)
    end
    return t
end
