local history = {}
local historyIndex = 0
local savedText = ""
local MAX_HISTORY = 32
local MAX_CHAT_WINDOWS = 10

local function AddToHistory(text)
    if text == "" then return end
    if history[#history] == text then return end
    table.insert(history, text)
    if #history > MAX_HISTORY then
        table.remove(history, 1)
    end
end

local function OnKeyDown(editBox, key)
    if key ~= "UP" and key ~= "DOWN" then return end
    if AutoCompleteBox and AutoCompleteBox:IsShown() then return end
    if #history == 0 then return end

    if key == "UP" then
        if historyIndex == 0 then
            savedText = editBox:GetText()
        end
        if historyIndex < #history then
            historyIndex = historyIndex + 1
            editBox:SetText(history[#history - historyIndex + 1])
        end
    elseif key == "DOWN" then
        if historyIndex > 0 then
            historyIndex = historyIndex - 1
            if historyIndex == 0 then
                editBox:SetText(savedText)
            else
                editBox:SetText(history[#history - historyIndex + 1])
            end
        end
    end
end

local function HookEditBox(editBox)
    if editBox.__cullHistoryHooked then return end
    editBox.__cullHistoryHooked = true

    editBox:SetAltArrowKeyMode(false)
    editBox:HookScript("OnKeyDown", OnKeyDown)

    hooksecurefunc(editBox, "AddHistoryLine", function(_, text)
        AddToHistory(text)
        historyIndex = 0
    end)
end

local function HookAllEditBoxes()
    for i = 1, MAX_CHAT_WINDOWS do
        local editBox = _G["ChatFrame" .. i .. "EditBox"]
        if editBox then
            HookEditBox(editBox)
        end
    end
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_ENTERING_WORLD")
    HookAllEditBoxes()
    hooksecurefunc("FCF_OpenTemporaryWindow", HookAllEditBoxes)
end)


table.insert(CullFeatures, { module = "Chat", label = "Chat History", description = "Up/down arrow navigation for chat input (32 message buffer)" })
