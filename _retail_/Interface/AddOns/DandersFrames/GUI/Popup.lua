local addonName, DF = ...









local ipairs, tinsert, tremove, wipe = ipairs, table.insert, table.remove, table.wipe
local CreateFrame = CreateFrame
local UIParent = UIParent







local function ApplyBackdrop(frame, bgColor, borderColor, edgeSize)
    DF.GUI:CreateElementBackdrop(frame, {
        bgColor     = bgColor,
        borderColor = borderColor,
        edgeSize    = edgeSize,
    })
end



local highlightPool = {}
local activeHighlights = {}









local HIGHLIGHT_COLOR = {r = 1.0, g = 0.5, b = 0.1}
local HIGHLIGHT_PULSES = 4
local HIGHLIGHT_PULSE_DUR = 0.4

local function CreateHighlightOverlay()
    local overlay = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    ApplyBackdrop(overlay, HIGHLIGHT_COLOR, HIGHLIGHT_COLOR, 2)
    overlay:SetBackdropColor(HIGHLIGHT_COLOR.r, HIGHLIGHT_COLOR.g, HIGHLIGHT_COLOR.b, 0.15)
    overlay:SetBackdropBorderColor(HIGHLIGHT_COLOR.r, HIGHLIGHT_COLOR.g, HIGHLIGHT_COLOR.b, 0.8)


    local ag = overlay:CreateAnimationGroup()


    for i = 1, HIGHLIGHT_PULSES do
        local fadeUp = ag:CreateAnimation("Alpha")
        fadeUp:SetFromAlpha(0.3)
        fadeUp:SetToAlpha(1)
        fadeUp:SetDuration(HIGHLIGHT_PULSE_DUR)
        fadeUp:SetOrder(i * 2 - 1)

        local fadeDown = ag:CreateAnimation("Alpha")
        fadeDown:SetFromAlpha(1)
        fadeDown:SetToAlpha(0.3)
        fadeDown:SetDuration(HIGHLIGHT_PULSE_DUR)
        fadeDown:SetOrder(i * 2)
    end


    local fadeOut = ag:CreateAnimation("Alpha")
    fadeOut:SetFromAlpha(0.3)
    fadeOut:SetToAlpha(0)
    fadeOut:SetDuration(0.6)
    fadeOut:SetOrder(HIGHLIGHT_PULSES * 2 + 1)

    ag:SetScript("OnFinished", function()
        overlay:SetAlpha(0)
    end)

    overlay.pulseAnim = ag
    overlay:Hide()
    return overlay
end

local function GetHighlightOverlay()
    local overlay = tremove(highlightPool)
    if not overlay then
        overlay = CreateHighlightOverlay()
    end
    return overlay
end

function DF:ClearSettingHighlights()
    for _, overlay in ipairs(activeHighlights) do
        overlay.pulseAnim:Stop()
        overlay:SetAlpha(1)
        overlay:ClearAllPoints()
        overlay:SetParent(UIParent)
        overlay:Hide()
        tinsert(highlightPool, overlay)
    end
    wipe(activeHighlights)
end


local function ApplyHighlightOverlay(widget)
    local overlay = GetHighlightOverlay()




    local c = (DF.GUI and DF.GUI.GetThemeColor and DF.GUI.GetThemeColor()) or HIGHLIGHT_COLOR
    overlay:SetBackdropColor(c.r, c.g, c.b, 0.15)
    overlay:SetBackdropBorderColor(c.r, c.g, c.b, 0.8)
    overlay:SetParent(widget)
    overlay:SetFrameLevel(widget:GetFrameLevel() + 10)
    overlay:ClearAllPoints()
    overlay:SetPoint("TOPLEFT", widget, "TOPLEFT", -3, 3)
    overlay:SetPoint("BOTTOMRIGHT", widget, "BOTTOMRIGHT", 3, -3)
    overlay:SetAlpha(1)
    overlay:Show()
    overlay.pulseAnim:Play()
    tinsert(activeHighlights, overlay)
end





function DF:HighlightWidget(widget)
    DF:ClearSettingHighlights()
    if not widget or not widget.GetFrameLevel then return end
    ApplyHighlightOverlay(widget)
end






function DF:ShowPopupAlert(config) return DF.GUI:ShowPopupAlert(config) end
function DF:ShowPopupInput(config) return DF.GUI:ShowPopupInput(config) end
function DF:IsPopupShown() return DF.GUI:IsPopupShown() end
