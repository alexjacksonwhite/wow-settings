local addonName, DF = ...








DF.TextDesigner = DF.TextDesigner or {}
local Preview = {}
DF.TextDesigner.Preview = Preview

local activeMockFrame = nil
local activeTdDB = nil





function Preview:Init(mockFrame, tdDB)
    if activeMockFrame and activeMockFrame ~= mockFrame then
        if DF.TextDesigner.Render then
            DF.TextDesigner.Render:Teardown(activeMockFrame)
        end
    end
    activeMockFrame = mockFrame
    activeTdDB = tdDB
    self:RefreshAll()
end



function Preview:Bind(mockFrame, tdDB)
    if activeMockFrame == mockFrame and activeTdDB == tdDB then return end
    self:Init(mockFrame, tdDB)
end









function Preview:RefreshPreview()
    if not activeMockFrame or not activeTdDB then return end
    local Render = DF.TextDesigner.Render
    local DataSource = DF.TextDesigner.DataSource
    if not Render or not DataSource then return end



    if not activeMockFrame.dfTDHoverToggle then activeMockFrame._tdHoverT = 1 end
    Render:UpdateFrame(activeMockFrame, activeTdDB, DataSource.Mock(), "all", true)
end



function Preview:RefreshLiveFrames()
    if DF.UpdateTextDesigner and DF.unitFrameMap then
        for _, frame in pairs(DF.unitFrameMap) do
            DF:UpdateTextDesigner(frame, "all")
        end
    end





    if DF.UpdateTextDesigner and (DF.testMode or DF.raidTestMode) then
        if DF.testMode and DF.testPartyFrames then
            for _, f in pairs(DF.testPartyFrames) do
                if f and f:IsShown() then DF:UpdateTextDesigner(f, "all") end
            end
        end
        if DF.raidTestMode and DF.testRaidFrames then
            for _, f in pairs(DF.testRaidFrames) do
                if f and f:IsShown() then DF:UpdateTextDesigner(f, "all") end
            end
        end
    end




    if DF.PinnedFrames and DF.PinnedFrames.RefreshTextDesigner then
        DF.PinnedFrames:RefreshTextDesigner()
    end


    if DF.UpdateTextDesigner and DF.StandaloneFrames then
        for f in pairs(DF.StandaloneFrames) do
            if f.IsVisible and f:IsVisible() then DF:UpdateTextDesigner(f, "all") end
        end
    end
end

function Preview:RefreshAll()
    if DF:DebugActive("TD") then
        DF:Debug("TD", "Preview:RefreshAll called, mockFrame=%s tdDB=%s",
            tostring(activeMockFrame), tostring(activeTdDB))
    end
    self:RefreshPreview()
    self:RefreshLiveFrames()
end





local lastThrottledLive = 0
function Preview:RefreshThrottled()
    self:RefreshPreview()
    local now = GetTime and GetTime() or 0
    if now > 0 and (now - lastThrottledLive) < 0.03 then return end
    lastThrottledLive = now
    self:RefreshLiveFrames()
end
