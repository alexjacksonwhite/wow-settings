local addonName, DF = ...

















function DandersFrames_Export(profileKey)
    if not DF or not DF.ExportProfile then
        return nil
    end
    

    if profileKey and profileKey ~= "" then

        if not DandersFramesDB_v2 or not DandersFramesDB_v2.profiles or not DandersFramesDB_v2.profiles[profileKey] then
            return nil
        end
        








        local originalDB = DF.db

        DF.db = DandersFramesDB_v2.profiles[profileKey]
        local ok, str = pcall(DF.ExportProfile, DF, nil, {party = true, raid = true}, profileKey)


        DF.db = originalDB

        if not ok then
            return nil
        end
        return str
    end
    

    local str = DF:ExportProfile(nil, {party = true, raid = true})
    return str
end






function DandersFrames_Import(str, profileKey)
    if not DF then
        return false, "DandersFrames not loaded"
    end
    
    if not str or str == "" then
        return false, "Empty import string"
    end
    

    if not DF.ValidateImportString then
        return false, "Import function not available"
    end
    
    local importData, errMsg = DF:ValidateImportString(str)
    if not importData then
        return false, errMsg or "Invalid import string"
    end
    

    if DF.ApplyImportedProfile then







        local targetName = (type(profileKey) == "string") and profileKey or nil
        if not targetName or targetName == "" then
            targetName = importData.profileName or "Imported Profile"
        end
        











        local ok, success = pcall(DF.ApplyImportedProfile, DF, importData, nil, nil, targetName, true, true)
        if not ok then
            return false, "Import failed while applying the profile"
        end

        if success then
            

            local actualName = DandersFramesDB_v2 and DandersFramesDB_v2.currentProfile or targetName
            




            if DF.GUIFrame and DF.GUIFrame:IsShown() and DF.GUI then
                if DF.GUI.RefreshCurrentPageAfterFullRefresh then
                    DF.GUI.RefreshCurrentPageAfterFullRefresh()
                elseif DF.GUI.RefreshCurrentPage then
                    DF.GUI:RefreshCurrentPage()
                end
            end
            
            return true, actualName
        else
            return false, "Failed to apply profile"
        end
    end
    

    if importData.party and DF.db then
        DF.db.party = importData.party
    end
    if importData.raid and DF.db then
        DF.db.raid = importData.raid
    end
    






    if DF.UpdateAll_Now then
        DF:UpdateAll_Now()
    end

    return true
end









function DandersFrames_ClickCast_Export(profileKey)
    local CC = DF and DF.ClickCast
    if not CC then
        return nil
    end
    

    if profileKey and profileKey ~= "" then
        local classData = CC:GetClassData()
        if not classData or not classData.profiles or not classData.profiles[profileKey] then
            return nil
        end
        

        local profile = classData.profiles[profileKey]
        local exportData = {





            version = (DF.ClickCast and DF.ClickCast.DB_VERSION) or 1,
            profileName = profileKey,
            profile = CopyTable(profile),
            exportedAt = date("%Y-%m-%d %H:%M"),
            class = select(2, UnitClass("player")),
            sourceFlavor = DF.CLIENT_FLAVOR,
        }
        

        local LibSerialize = LibStub and LibStub("LibSerialize", true)
        local LibDeflate = LibStub and LibStub("LibDeflate", true)
        if not LibSerialize or not LibDeflate then
            return nil
        end
        
        local serialized = LibSerialize:Serialize(exportData)
        local compressed = LibDeflate:CompressDeflate(serialized)
        local encoded = LibDeflate:EncodeForPrint(compressed)
        
        return "!DFC1!" .. encoded
    end
    

    if not CC.ExportProfile then
        return nil
    end
    return CC:ExportProfile()
end







function DandersFrames_ClickCast_Import(str, profileKey, importAll)
    local CC = DF and DF.ClickCast
    if not CC then
        return false, "ClickCasting module not loaded"
    end
    
    if not str or str == "" then
        return false, "Empty import string"
    end
    

    if type(profileKey) == "boolean" then
        importAll = profileKey
        profileKey = nil
    end
    

    local data
    
    if string.sub(str, 1, 6) == "!DFC1!" then
        local payload = string.sub(str, 7)
        if CC.DeserializeString then
            data = CC:DeserializeString(payload)
        end
    elseif string.sub(str, 1, 5) == "DF01:" then
        local payload = string.sub(str, 6)
        if CC.DeserializeStringLegacy then
            data = CC:DeserializeStringLegacy(payload)
        end
    else
        return false, "Invalid format (expected !DFC1! or DF01: header)"
    end
    
    if not data then
        return false, "Failed to decode import data"
    end
    






    if type(data.profile) ~= "table" then
        return false, "Invalid profile data"
    end
    if data.profile.bindings ~= nil and type(data.profile.bindings) ~= "table" then
        return false, "Invalid profile data"
    end
    if data.profileName ~= nil and type(data.profileName) ~= "string" then
        data.profileName = nil
    end


    local refusal = DF.FlavorCorrection and DF.FlavorCorrection.ClickCastImportRefusal(data)
    if refusal then return false, refusal end


    local bindingsToImport = {}

    if data.profile.bindings then
        for _, binding in ipairs(data.profile.bindings) do
            if type(binding) ~= "table" then binding = nil end
            if binding then
            local isValid = true
            

            if not importAll and binding.actionType == "spell" and binding.spellName then
                if CC.GetSpellValidityStatus then
                    local status = CC:GetSpellValidityStatus(binding.spellName)
                    isValid = (status ~= "invalid")
                end
            end
            
            if isValid or importAll then
                table.insert(bindingsToImport, binding)
            end
            end
        end
    end


    local classData = CC:GetClassData()
    if not classData then
        return false, "Failed to get class data"
    end
    

    local targetProfileName
    if profileKey and profileKey ~= "" then

        targetProfileName = profileKey
    else

        targetProfileName = data.profileName or "Imported"
        local baseName = targetProfileName
        local counter = 1
        while classData.profiles[targetProfileName] do
            counter = counter + 1
            targetProfileName = baseName .. " " .. counter
        end
    end
    

    local profile = CopyTable(data.profile)
    profile.bindings = bindingsToImport
    

    classData.profiles[targetProfileName] = profile
    

    if not classData.profiles[targetProfileName].bindings then
        classData.profiles[targetProfileName].bindings = {}
    end
    if not classData.profiles[targetProfileName].customMacros then
        classData.profiles[targetProfileName].customMacros = {}
    end
    if not classData.profiles[targetProfileName].options then

        classData.profiles[targetProfileName].options = {
            enableMouseover = true,
            enableOnUnitFrames = true,
            enableOnRaidFrames = true,
            enableOnPartyFrames = true,
        }
    end
    

    if profileKey and profileKey ~= "" and CC.SwitchProfile then
        CC:SwitchProfile(targetProfileName)
    end
    

    if CC.UpdateProfileDropdown then
        CC.UpdateProfileDropdown()
    end
    if CC.RefreshClickCastingUI then
        CC:RefreshClickCastingUI()
    end
    
    return true, targetProfileName
end







function DandersFrames_GetProfiles()
    local profiles = {}
    if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
        for name, _ in pairs(DandersFramesDB_v2.profiles) do
            table.insert(profiles, name)
        end
    end
    return profiles
end



function DandersFrames_GetCurrentProfile()
    if DandersFramesDB_v2 and DandersFramesDB_v2.currentProfile then
        return DandersFramesDB_v2.currentProfile
    end
    return nil
end







function DandersFrames_ClickCast_GetProfiles()
    local profiles = {}
    local CC = DF and DF.ClickCast
    if CC and CC.GetClassData then
        local classData = CC:GetClassData()
        if classData and classData.profiles then
            for name, _ in pairs(classData.profiles) do
                table.insert(profiles, name)
            end
        end
    end
    return profiles
end



function DandersFrames_ClickCast_GetCurrentProfile()
    local CC = DF and DF.ClickCast
    if CC and CC.GetActiveProfileName then
        return CC:GetActiveProfileName()
    end
    return nil
end


















function DandersFrames_GetPartyConfig()
    if not DF or not DF.db or not DF.db.party then return nil end
    local db = DF.db.party
    return {
        frameWidth    = db.frameWidth,
        frameHeight   = db.frameHeight,
        frameScale    = db.frameScale,
        framePadding  = db.framePadding,
        frameSpacing  = db.frameSpacing,
        growDirection = db.growDirection,
        growthAnchor  = db.growthAnchor,
        pixelPerfect  = db.pixelPerfect,
    }
end





function DandersFrames_GetRaidConfig()
    if not DF or not DF.db or not DF.db.raid then return nil end
    local db = DF.db.raid
    return {
        frameWidth    = db.frameWidth,
        frameHeight   = db.frameHeight,
        frameScale    = db.frameScale,
        framePadding  = db.framePadding,
        frameSpacing  = db.frameSpacing,
        growDirection = db.growDirection,
        growthAnchor  = db.growthAnchor,
        pixelPerfect  = db.pixelPerfect,
        raidUseGroups = db.raidUseGroups,
    }
end







function DandersFrames_GetVersion()
    return DF and DF.VERSION or "Unknown"
end



function DandersFrames_IsReady()
    return DF and DF.db and true or false
end







function DandersFrames_GetPlayerFrame()
    if not DF then return nil end
    return DF.playerFrame
end



function DandersFrames_GetPartyFrame(index)
    if not DF or not DF.GetPartyFrame then return nil end
    return DF:GetPartyFrame(index)
end



function DandersFrames_GetRaidFrame(index)
    if not DF or not DF.GetRaidFrame then return nil end
    return DF:GetRaidFrame(index)
end



function DandersFrames_GetFrameForUnit(unit)
    if not DF or not DF.GetFrameForUnit then return nil end
    return DF:GetFrameForUnit(unit)
end



function DandersFrames_GetAllFrames()
    if not DF or not DF.GetAllFrames then return {} end
    return DF:GetAllFrames()
end






function DandersFrames_IterateFrames(callback)
    if not DF or not DF.IterateCompactFrames then
        if callback then return end
        return function() return nil end
    end
    return DF:IterateCompactFrames(callback)
end










function DandersFrames_GetPartyHeader()
    return DF and DF.partyHeader or nil
end



function DandersFrames_GetPartyContainer()
    return DF and DF.partyContainer or nil
end



function DandersFrames_GetRaidContainer()
    return DF and DF.raidContainer or nil
end




function DandersFrames_GetRaidGroupHeader(group)
    if not DF or not DF.raidSeparatedHeaders then return nil end
    return DF.raidSeparatedHeaders[group]
end




function DandersFrames_GetRaidGroupHeaders()
    if not DF or not DF.raidSeparatedHeaders then return {} end
    local headers = {}
    for i = 1, 8 do
        headers[i] = DF.raidSeparatedHeaders[i]
    end
    return headers
end




function DandersFrames_GetFlatRaidHeader()
    if not DF or not DF.FlatRaidFrames then return nil end
    return DF.FlatRaidFrames.header
end



function DandersFrames_GetArenaHeader()
    return DF and DF.arenaHeader or nil
end



function DandersFrames_IsRaidGrouped()
    if not DF or not DF.GetRaidDB then return nil end
    local db = DF:GetRaidDB()
    return db and db.raidUseGroups or false
end







function DandersFrames_GetPinnedHeader(setIndex)
    if not DF or not DF.PinnedFrames or not DF.PinnedFrames.initialized then return nil end
    return DF.PinnedFrames.headers and DF.PinnedFrames.headers[setIndex] or nil
end



function DandersFrames_GetPinnedContainer(setIndex)
    if not DF or not DF.PinnedFrames or not DF.PinnedFrames.initialized then return nil end
    return DF.PinnedFrames.containers and DF.PinnedFrames.containers[setIndex] or nil
end



function DandersFrames_GetPinnedFrames()
    local frames = {}
    if not DF or not DF.PinnedFrames or not DF.PinnedFrames.initialized or not DF.PinnedFrames.headers then
        return frames
    end
    for setIndex = 1, (DF.PinnedFrames.MAX_SETS or 4) do
        local header = DF.PinnedFrames.headers[setIndex]
        if header and header:IsShown() then
            for i = 1, 40 do
                local child = header:GetAttribute("child" .. i)
                if child and child:IsVisible() then
                    table.insert(frames, child)
                end
            end
        end
    end
    return frames
end





function DandersFrames_GetPinnedFrameForUnit(unit)
    if not DF or not unit or not DF.PinnedFrames or not DF.PinnedFrames.initialized or not DF.PinnedFrames.headers then
        return nil
    end
    for setIndex = 1, (DF.PinnedFrames.MAX_SETS or 4) do
        local header = DF.PinnedFrames.headers[setIndex]
        if header and header:IsShown() then
            for i = 1, 40 do
                local child = header:GetAttribute("child" .. i)
                if child and child:IsVisible() and child.unit == unit then
                    return child
                end
            end
        end
    end
    return nil
end



function DandersFrames_IsPinnedActive()
    if not DF or not DF.PinnedFrames then return false end
    return DF.PinnedFrames.initialized == true
end



function DandersFrames_GetPinnedMode()
    if not DF or not DF.PinnedFrames or not DF.PinnedFrames.initialized then return nil end
    return DF.PinnedFrames.currentMode
end








local externalHighlights = {}

local function GetOrCreateExternalHighlight(frame)
    if frame.dfExternalHighlight then
        return frame.dfExternalHighlight
    end

    local hl = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    hl:SetAllPoints()
    hl:SetFrameLevel(frame:GetFrameLevel() + 20)
    hl:SetBackdrop({
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 2,
    })
    hl:Hide()

    frame.dfExternalHighlight = hl
    return hl
end








function DandersFrames_HighlightUnit(unit, r, g, b, a, duration)
    if not DF or not unit then return false end

    local frame = DF:GetFrameForUnit(unit)
    if not frame then return false end

    r = r or 1
    g = g or 1
    b = b or 0
    a = a or 1

    local hl = GetOrCreateExternalHighlight(frame)
    hl:SetBackdropBorderColor(r, g, b, a)
    hl:Show()
    externalHighlights[unit] = hl

    if duration and duration > 0 then
        C_Timer.After(duration, function()
            if hl:IsShown() and externalHighlights[unit] == hl then
                hl:Hide()
                externalHighlights[unit] = nil
            end
        end)
    end

    return true
end







function DandersFrames_HighlightFrame(frame, r, g, b, a, duration, key)
    if not frame then return false end

    r = r or 1
    g = g or 1
    b = b or 0
    a = a or 1

    local hl = GetOrCreateExternalHighlight(frame)
    hl:SetBackdropBorderColor(r, g, b, a)
    hl:Show()

    local trackKey = key or tostring(frame)
    externalHighlights[trackKey] = hl

    if duration and duration > 0 then
        C_Timer.After(duration, function()
            if hl:IsShown() and externalHighlights[trackKey] == hl then
                hl:Hide()
                externalHighlights[trackKey] = nil
            end
        end)
    end

    return true
end







function DandersFrames_HighlightAll(r, g, b, a, duration)
    if not DF or not DF.GetAllFrames then return 0 end

    local frames = DF:GetAllFrames()
    local count = 0

    for _, frame in ipairs(frames) do
        if frame:IsVisible() then
            local unit = frame.unit or tostring(frame)
            r = r or 1
            g = g or 1
            b = b or 0
            a = a or 1

            local hl = GetOrCreateExternalHighlight(frame)
            hl:SetBackdropBorderColor(r, g, b, a)
            hl:Show()
            externalHighlights[unit] = hl
            count = count + 1

            if duration and duration > 0 then
                C_Timer.After(duration, function()
                    if hl:IsShown() and externalHighlights[unit] == hl then
                        hl:Hide()
                        externalHighlights[unit] = nil
                    end
                end)
            end
        end
    end

    return count
end





function DandersFrames_ClearHighlight(unit)
    if not unit then return false end

    local hl = externalHighlights[unit]
    if hl then
        hl:Hide()
        externalHighlights[unit] = nil
        return true
    end


    if DF and DF.GetFrameForUnit then
        local frame = DF:GetFrameForUnit(unit)
        if frame and frame.dfExternalHighlight then
            frame.dfExternalHighlight:Hide()
            return true
        end
    end

    return false
end



function DandersFrames_ClearAllHighlights()
    local count = 0
    for key, hl in pairs(externalHighlights) do
        if hl and hl.Hide then
            hl:Hide()
            count = count + 1
        end
    end
    wipe(externalHighlights)
    return count
end






































local CallbackHandler = LibStub and LibStub("CallbackHandler-1.0", true)
if CallbackHandler then
    DF.APICallbacks = CallbackHandler:New(DF)
end

function DF:FireAPICallback(event, ...)
    if not self.APICallbacks then
        self:DebugWarn("API", "Fire %s skipped - CallbackHandler-1.0 not loaded", event)
        return
    end
    self:Debug("API", "Fire %s (%s)", event, tostring(...))
    self.APICallbacks:Fire(event, ...)
end





DF:RegisterDebugSlash("DFAPI", "Public API test / event refire", false, "/dfapi")
SlashCmdList["DFAPI"] = function(msg)
    msg = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")

    if msg == "test" then
        DF:FireAPICallback("OnFramesSorted", "party")
        DF:FireAPICallback("OnFramesSorted", "raid")
        DF:FireAPICallback("OnFramesSorted", "arena")
        DF:Say("Fired test OnFramesSorted (party + raid + arena)")

    elseif msg == "fire" then




        if InCombatLockdown() then
            DF:Err("Cannot fire sort in combat (header attributes are protected)")
            return
        end
        if DF.ApplyPartyGroupSorting then
            DF:ApplyPartyGroupSorting()
            DF:Say("Applied party sort - callback fires ~1 frame later")
        else
            DF:Err("ApplyPartyGroupSorting not available")
        end

    elseif msg == "snippet" then



        if DF.SecureSort and DF.SecureSort.handler and DF.SecureSort.initialized then
            if InCombatLockdown() then
                DF:Err("Cannot run snippet test in combat")
                return
            end
            DF.SecureSort.handler:Execute([[
                self:CallMethod("NotifySortComplete", "snippet-test")
            ]])
            DF:Say("Executed bare snippet with CallMethod", "expect an API trace line", "NEUTRAL")
        else
            DF:Err("SecureSort.handler not ready (initialized=" .. tostring(DF.SecureSort and DF.SecureSort.initialized) .. ")")
        end

    elseif msg == "watch" then
        if DF._apiWatchToken then
            DandersFrames.UnregisterCallback(DF._apiWatchToken, "OnFramesSorted")
            DF._apiWatchToken = nil
            DF:Say("API watch OFF")
        else
            DF._apiWatchToken = {}
            DandersFrames.RegisterCallback(DF._apiWatchToken, "OnFramesSorted", function(event, sortType)
                DF:Say(format("%s: %s", event, tostring(sortType)), format("@ %.3f", GetTime()), "NEUTRAL")
            end)
            DF:Say("API watch ON - chat messages on every OnFramesSorted")
        end

    elseif msg == "list" then
        if not DF.APICallbacks or not DF.APICallbacks.events then
            DF:Err("callback registry not initialized")
            return
        end
        DF:Out("API", "registered callbacks")
        local any = false
        for event, subs in pairs(DF.APICallbacks.events) do
            local count = 0
            for _ in pairs(subs) do count = count + 1 end
            print(format("  %s: %d subscriber(s)", event, count))
            any = true
        end
        if not any then
            print("  (no subscribers)")
        end

    else
        local o = DF:Out("API")
        o:Section("Commands")
        o:Item("test", "fire a test callback (bypasses sort)")
        o:Item("fire", "trigger a real sort, with pipeline diagnostics")
        o:Item("snippet", "run a bare secure snippet that only calls CallMethod")
        o:Item("watch", "toggle a chat-printing subscriber")
        o:Item("list", "current subscribers per event")
        o:Siblings("api")
    end
end



























function DandersFrames_GetPositionTargets()
    local out = {}
    if not (DF and DF.ListPositionTargets and DF.ResolvePositionTarget) then return out end
    for _, id in ipairs(DF:ListPositionTargets()) do
        local t = DF:ResolvePositionTarget(id)
        if t then
            out[#out + 1] = {
                id       = t.id,
                label    = t.label,
                kind     = t.kind,
                enabled  = t.enabled,
                setIndex = t.setIndex,
            }
        end
    end
    return out
end






















function DandersFrames_GetPosition(targetID)
    if not (DF and DF.ResolvePositionTarget) then return nil end
    local t = DF:ResolvePositionTarget(targetID)
    if not (t and t.read) then return nil end
    local x, y = t.read()
    return { point = t.point, x = x, y = y, anchor = t.anchor, anchorTo = t.anchorTo }
end















function DandersFrames_SetPosition(targetID, position)
    if not (DF and DF.ResolvePositionTarget) then return false, "BAD_ARGS" end
    if type(position) ~= "table" then return false, "BAD_ARGS" end
    local x, y = tonumber(position.x), tonumber(position.y)


    if not x or not y or x ~= x or y ~= y then return false, "BAD_ARGS" end

    local t = DF:ResolvePositionTarget(targetID)
    if not (t and t.write) then return false, "UNKNOWN_ID" end
    if InCombatLockdown() then return false, "IN_COMBAT" end






    t.write(x, y)

    return true
end
