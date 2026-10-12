-- Cull: Delve Healing Tracker
-- Tracks the "Delve Healing" buff (spell id 1249975, stacks up to 4) on player.
-- Displays the buff icon + stack count at the center of the screen while active.

local SPELL_ID = 1249975
local ICON_ID = 538040
local MAX_STACKS = 4
local FRAME_SIZE = 64
local FRAME_STRATA = "HIGH"
local FRAME_LEVEL = 50
local COUNT_FONT_SIZE = 22
local COUNT_OFFSET_X = -2
local COUNT_OFFSET_Y = 2

local frame = CreateFrame("Frame", "CullDelveHealing", UIParent)
frame:SetSize(FRAME_SIZE, FRAME_SIZE)
frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
frame:SetFrameStrata(FRAME_STRATA)
frame:SetFrameLevel(FRAME_LEVEL)
frame:Hide()

local icon = frame:CreateTexture(nil, "ARTWORK")
icon:SetAllPoints()
icon:SetTexture(ICON_ID)

local count = frame:CreateFontString(nil, "OVERLAY", "NumberFontNormalLarge")
count:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", COUNT_OFFSET_X, COUNT_OFFSET_Y)
count:SetFont(count:GetFont(), COUNT_FONT_SIZE, "OUTLINE")
count:SetTextColor(1, 1, 1, 1)

local function Update()
    local aura = C_UnitAuras.GetPlayerAuraBySpellID(SPELL_ID)
    if not aura then
        frame:Hide()
        return
    end
    local stacks = aura.applications or aura.charges or 1
    if stacks > MAX_STACKS then stacks = MAX_STACKS end
    count:SetText(stacks)
    frame:Show()
end

frame:RegisterUnitEvent("UNIT_AURA", "player")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", Update)

table.insert(CullFeatures, {
    module = "Delves",
    label = "Delve Healing Tracker",
    description = "Center-screen icon and stack count for the Delve Healing buff (max 4)",
})
