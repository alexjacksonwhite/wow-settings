-- Cull: Chat Scale
-- Sizes the main chat frame and the chat font from the screen height, so the chat box keeps
-- the same share of the screen at any resolution or UI scale. Width scales with height, not
-- width, so an ultrawide does not get an enormous chat box. The box is then shortened so its
-- top sits below the player frame, and only narrowed instead when that would take it under
-- the minimum height. Re-applied whenever the display changes or Edit Mode closes.
-- Needs screen.lua.

local WIDTH_RATIO = 0.558
local HEIGHT_RATIO = 0.33
local FONT_RATIO = 0.0125
local CLEARANCE_RATIO = 0.025
local DEFAULT_MIN_WIDTH = 296
local DEFAULT_MIN_HEIGHT = 120
local RELAYOUT_DELAY = 1
local EVENTS = { "PLAYER_ENTERING_WORLD", "DISPLAY_SIZE_CHANGED", "UI_SCALE_CHANGED" }

local function Round(value)
    return floor(value + 0.5)
end

-- Multiplier from a frame's own units to UIParent units.
local function UIUnits(frame)
    return frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
end

-- Blizzard's own resize limits for a chat frame (Edit Mode enforces the same ones).
local function MinSize()
    return CHAT_FRAME_MIN_WIDTH or DEFAULT_MIN_WIDTH, CHAT_FRAME_NORMAL_MIN_HEIGHT or DEFAULT_MIN_HEIGHT
end

-- Returns the width and height, in chat frame units, that keep the chat frame clear of the
-- obstacle frame, never below the minimum size. Anything we cannot measure yet leaves the size alone.
local function FitAroundFrame(obstacle, width, height, gap)
    if not (obstacle and obstacle:IsShown()) then return width, height end
    local chatLeft, chatBottom = ChatFrame1:GetLeft(), ChatFrame1:GetBottom()
    local left, right, bottom, top = obstacle:GetLeft(), obstacle:GetRight(), obstacle:GetBottom(), obstacle:GetTop()
    if not (chatLeft and chatBottom and left and right and bottom and top) then return width, height end

    local chatUnits, obstacleUnits = UIUnits(ChatFrame1), UIUnits(obstacle)
    chatLeft, chatBottom = chatLeft * chatUnits, chatBottom * chatUnits
    left, right, bottom, top = left * obstacleUnits, right * obstacleUnits, bottom * obstacleUnits, top * obstacleUnits
    local w, h = width * chatUnits, height * chatUnits

    local overlaps = chatLeft < right + gap and chatLeft + w > left - gap
        and chatBottom < top + gap and chatBottom + h > bottom - gap
    if not overlaps then return width, height end

    local minWidth, minHeight = MinSize()
    local fitHeight = bottom - gap - chatBottom
    if fitHeight >= minHeight * chatUnits then
        h = fitHeight
    else
        w = max(left - gap - chatLeft, minWidth * chatUnits)
    end
    return w / chatUnits, h / chatUnits
end

local function Apply()
    if not ChatFrame1 then return end
    local screenHeight = CullScreen.Get().uiHeight
    if not (screenHeight and screenHeight > 0) then return end

    local minWidth, minHeight = MinSize()
    local width = max(WIDTH_RATIO * screenHeight, minWidth)
    local height = max(HEIGHT_RATIO * screenHeight, minHeight)
    -- Full size first, so the chat frame's position is measured for the box we are fitting.
    ChatFrame1:SetSize(Round(width), Round(height))
    local gap = CLEARANCE_RATIO * screenHeight
    width, height = FitAroundFrame(PlayerFrame, width, height, gap)
    width, height = FitAroundFrame(GamepadMainActionBarFrame, width, height, gap)
    ChatFrame1:SetSize(Round(width), Round(height))

    if FCF_SetChatWindowFontSize then
        local fontSize = Round(FONT_RATIO * screenHeight)
        for i = 1, NUM_CHAT_WINDOWS do
            local chatFrame = _G["ChatFrame" .. i]
            if chatFrame then FCF_SetChatWindowFontSize(nil, chatFrame, fontSize) end
        end
    end
end

local f = CreateFrame("Frame")
for _, event in ipairs(EVENTS) do
    -- Not every client knows every event; one it lacks must not stop the others registering.
    pcall(f.RegisterEvent, f, event)
end
f:SetScript("OnEvent", function(_, event)
    Apply()
    -- Blizzard restores the saved chat layout after the world loads, so apply again once it has.
    if event == "PLAYER_ENTERING_WORLD" then C_Timer.After(RELAYOUT_DELAY, Apply) end
end)

-- The player frame may have moved.
-- A post-hook, not an EventRegistry callback: callbacks run inside Blizzard's secure Edit Mode exit and taint it.
if EditModeManagerFrame and EditModeManagerFrame.ExitEditMode then
    hooksecurefunc(EditModeManagerFrame, "ExitEditMode", Apply)
end

CullChatScale = { Apply = Apply }

table.insert(CullFeatures, {
    module = "Chat",
    label = "Chat Scale",
    description = "Sizes the chat box and chat font from the screen height, clear of the player frame, and re-applies it when the resolution, UI scale or layout changes",
})
-- GENERATED, edit src/modules/chatscale.lua
