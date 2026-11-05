
























local DF = DandersFrames
local GUI = DF.GUI
local L = DF.L
local C_TEXT_DIM = GUI.Colors.textDim

function GUI:CreateLabel(parent, text, width, color)
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(width or 380, 40)



    local lbl = GUI.CreateLabelNative(self, frame, { text = text, color = color or C_TEXT_DIM })





    lbl:SetPoint("TOPLEFT", 0, -5)
    lbl:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, -5)
    lbl:SetWordWrap(true)







    local function Remeasure()
        local h = lbl:GetStringHeight()
        if not h or h <= 0 then return false end
        local newH = math.ceil(h) + (GUI.RowHeight.labelPad or 10)
        if frame.preferredHeight == newH then return false end
        frame.preferredHeight = newH
        frame:SetHeight(newH)
        return true
    end









    local function Reflow()
        local t = lbl:GetText()
        if t and t ~= "" then
            lbl:SetText("")
            lbl:SetText(t)
        end
    end













    local function Measure()
        Remeasure()
        if C_Timer and C_Timer.After then
            C_Timer.After(0, function()
                if not frame:IsShown() then return end




                Reflow()
                if frame.settingsGroup and not frame._slotHeightExplicit and Remeasure() then
                    GUI:RelayoutHost(frame, frame.preferredHeight)
                end
            end)
        end
    end
    Measure()






    frame:SetScript("OnShow", function()
        if C_Timer and C_Timer.After then C_Timer.After(0, Reflow) end
    end)










    frame.fontString = lbl

    frame.SetText = function(self, newText) lbl:SetText(newText); Measure() end
    return frame
end











function GUI:CreateNote(parent, text, opts)
    opts = opts or {}
    local str
    if opts.tone and opts.prefix then


        local prefix = (L and L[opts.prefix]) or opts.prefix
        str = "|c" .. self:ToneHex(opts.tone) .. prefix .. ":|r " .. text
    elseif opts.tone then
        str = "|c" .. self:ToneHex(opts.tone) .. text .. "|r"
    else
        str = text
    end
    return self:CreateLabel(parent, str, opts.width)
end
