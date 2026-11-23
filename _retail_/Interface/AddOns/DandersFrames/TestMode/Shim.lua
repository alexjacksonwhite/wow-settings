local addonName, DF = ...


































local function noop() end




if not DF.GetTestUnitData        then DF.GetTestUnitData        = function() return nil end end

if not DF.ShowTestFrames         then DF.ShowTestFrames         = noop end
if not DF.ShowRaidTestFrames     then DF.ShowRaidTestFrames     = noop end
if not DF.HideTestFrames         then DF.HideTestFrames         = noop end
if not DF.RefreshTestFrames      then DF.RefreshTestFrames      = noop end
if not DF.UpdateTestFrame        then DF.UpdateTestFrame        = noop end
if not DF.UpdateTestStatusIcons  then DF.UpdateTestStatusIcons  = noop end
if not DF.UpdateRaidTestFrames   then DF.UpdateRaidTestFrames   = noop end
if not DF.HideRaidTestFrames     then DF.HideRaidTestFrames     = noop end
if not DF.StopTestAnimation      then DF.StopTestAnimation      = noop end
if not DF.TeardownTestModeEngines then DF.TeardownTestModeEngines = noop end



if not DF.TeardownTestFrameVisuals then DF.TeardownTestFrameVisuals = noop end



























DF._testOwners = DF._testOwners or { party = {}, raid = {} }

local function testScope(scope)
    return (scope == "raid") and "raid" or "party"
end


function DF:IsTestModeActive(scope)
    if testScope(scope) == "raid" then return DF.raidTestMode and true or false end
    return DF.testMode and true or false
end


function DF:IsTestModeWanted(scope)
    for _, wanted in pairs(DF._testOwners[testScope(scope)]) do
        if wanted then return true end
    end
    return false
end






function DF:IsTestModeOwnedBy(scope, owner)
    return DF._testOwners[testScope(scope)][owner] and true or false
end





function DF:SetTestModeOwner(scope, owner, wanted, silent)
    scope = testScope(scope)
    local had = DF._testOwners[scope][owner]
    DF._testOwners[scope][owner] = wanted and true or nil
    DF:ReconcileTestMode(scope, silent)







    if owner == "user" and had and not wanted and not silent
       and DF:IsTestModeActive(scope) and DF.Say and DF.L then
        DF:Say(DF.L["Test frames stay visible while frames are unlocked - they will hide when you lock."])
    end
end



function DF:ReconcileTestMode(scope, silent)
    scope = testScope(scope)
    local wanted, active = DF:IsTestModeWanted(scope), DF:IsTestModeActive(scope)
    if wanted == active then return end


    local t0 = DF.DebugActive and DF:DebugActive("PERF") and debugprofilestop() or nil
    local what
    if scope == "raid" then
        if wanted then what = "ShowRaidTestFrames"; DF:ShowRaidTestFrames(silent)
        else what = "HideRaidTestFrames"; DF:HideRaidTestFrames(silent) end
    else
        if wanted then what = "ShowTestFrames"; DF:ShowTestFrames(silent)
        else what = "HideTestFrames"; DF:HideTestFrames(silent) end
    end
    if t0 then DF:Debug("PERF", "ReconcileTestMode: %s %.1fms", what, debugprofilestop() - t0) end


    if DF.GUI and DF.GUI.UpdateTestButtonState then DF.GUI.UpdateTestButtonState() end
    DF:NotifyTestModeChanged(scope)
end






DF._testAnnounced = DF._testAnnounced or { party = false, raid = false }
function DF:NotifyTestModeChanged(scope)
    scope = testScope(scope)
    local active = DF:IsTestModeActive(scope)
    if DF._testAnnounced[scope] == active then return end
    DF._testAnnounced[scope] = active
    if DF.FireAPICallback then DF:FireAPICallback("OnTestModeChanged", scope, active) end
end



function DF:ClearTestModeOwners(scope)
    wipe(DF._testOwners[testScope(scope)])
end
