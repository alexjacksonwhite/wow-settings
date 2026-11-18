local VIEWER_FRAME = CullResourceBars.VIEWER_FRAME
local UNIT_FRAMES = { "PlayerFrame", "TargetFrame" }
local POLL_INTERVAL = 0.1
local MIN_SYNC_WIDTH = CullResourceBars.MIN_SYNC_WIDTH

local anchor = CreateFrame("Frame", "CullUnitFrameAnchor", UIParent)
local anchorViewer
local bases = {}
local elapsedSinceTick = 0

local function EditModeActive()
    return EditModeManagerFrame and EditModeManagerFrame.IsEditModeActive and EditModeManagerFrame:IsEditModeActive()
end

local function Width(viewer)
    local viewerWidth = viewer:GetWidth()
    if not viewerWidth or IsSecret(viewerWidth) or viewerWidth <= MIN_SYNC_WIDTH then return nil end
    if CullResourceBars and CullResourceBars.IsEnabled() then return CullResourceBars.Width() end
    return viewerWidth
end

local function PlaceAnchor(viewer)
    local width = Width(viewer)
    if not width then return false end
    if anchorViewer ~= viewer then
        anchor:ClearAllPoints()
        anchor:SetPoint("TOP", viewer, "TOP")
        anchor:SetPoint("BOTTOM", viewer, "BOTTOM")
        anchorViewer = viewer
    end
    anchor:SetWidth(width)
    return true
end

local function Rehome(name, viewer)
    local frame = _G[name]
    if not frame then return end
    local point, relativeTo, relPoint, x, y = frame:GetPoint(1)
    if relativeTo == viewer then
        bases[name] = { point, relPoint, x, y }
    elseif relativeTo ~= anchor then
        bases[name] = nil
    end
    local base = bases[name]
    if base and relativeTo ~= anchor then frame:SetPoint(base[1], anchor, base[2], base[3], base[4]) end
end

local function Tick()
    if InCombatLockdown() or EditModeActive() then return end
    local viewer = _G[VIEWER_FRAME]
    if not (viewer and PlaceAnchor(viewer)) then return end
    for _, name in ipairs(UNIT_FRAMES) do Rehome(name, viewer) end
end

local ticker = CreateFrame("Frame")
ticker:SetScript("OnUpdate", function(_, elapsed)
    elapsedSinceTick = elapsedSinceTick + elapsed
    if elapsedSinceTick < POLL_INTERVAL then return end
    elapsedSinceTick = 0
    Tick()
end)

CullUnitFrameGap = { Tick = Tick, Anchor = anchor }

table.insert(CullFeatures, {
    module = "Unit Frame Gap",
    label = "Keep the player and target frames clear of the resource bars",
    description = "The player and target frames hang off the Essential cooldown viewer's sides. With fewer abilities than the resource bars are wide, they slid in under the bars. They now stay at the bars' edges instead",
})
-- GENERATED, edit src/modules/unitframegap.lua
