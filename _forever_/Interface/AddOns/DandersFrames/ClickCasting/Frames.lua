local addonName, DF = ...


local CC = DF.ClickCast



local issecretvalue = issecretvalue or function(val) return false end


local DB_VERSION = CC.DB_VERSION
local PROFILE_TEMPLATE = CC.PROFILE_TEMPLATE
local GLOBAL_SETTINGS_TEMPLATE = CC.GLOBAL_SETTINGS_TEMPLATE
local DEFAULT_BINDING_COMBAT = CC.DEFAULT_BINDING_COMBAT
local BLIZZARD_FRAMES = CC.BLIZZARD_FRAMES
local BLIZZARD_BOSS_FRAMES = CC.BLIZZARD_BOSS_FRAMES
local BLIZZARD_ARENA_FRAMES = CC.BLIZZARD_ARENA_FRAMES


local GetPlayerClass = function() return CC.GetPlayerClass() end
local GetDefaultProfileName = function() return CC.GetDefaultProfileName() end




function CC:Initialize()

    if InCombatLockdown() then
        DF:Say("Click-casting loaded during combat", "it will initialise when combat ends", "WARN")

        self:InitializeSavedVariables()

        local retryFrame = CreateFrame("Frame")
        retryFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        retryFrame:SetScript("OnEvent", function(f)
            f:UnregisterAllEvents()

            C_Timer.After(0.5, function()
                if not self.secureFramesInitialized then
                    DF:Say("Combat ended - initializing click casting...")
                    self:InitializeSecureFrames()
                end
            end)
        end)
        return
    end
    
    self:InitializeSavedVariables()
    self:InitializeSecureFrames()
end


function CC:InitializeSavedVariables()
    if self.savedVariablesInitialized then return end
    

    if not DandersFramesClickCastingDB then
        DandersFramesClickCastingDB = {
            dbVersion = DB_VERSION,
            global = CopyTable(GLOBAL_SETTINGS_TEMPLATE),
            classes = {},
        }
    end
    
    self.db = DandersFramesClickCastingDB
    

    if not self.db.global then
        self.db.global = CopyTable(GLOBAL_SETTINGS_TEMPLATE)
    end
    

    if self.db.global.disableWhileMounted == nil then
        self.db.global.disableWhileMounted = false
    end
    if self.db.global.disableWhileFlying == nil then
        self.db.global.disableWhileFlying = false
    end




    self.db.clearBlizzardOnEnable = nil



    if DF.FlavorCorrection then DF.FlavorCorrection.CrossClickCast(self.db) end


    if not self.db.classes then
        self.db.classes = {}
    end
    



    if not self.db.dbVersion or self.db.dbVersion < DB_VERSION then

        if self.db.bindings or self.db.customMacros or self.db.options then
            DF:Say("Migrating to new profile system...")
            

            local class = GetPlayerClass()
            local defaultName = GetDefaultProfileName()
            if not self.db.classes[class] then
                self.db.classes[class] = {
                    profiles = {},
                    loadoutAssignments = {},
                    activeProfile = defaultName,
                }
            end
            

            local defaultProfile = CopyTable(PROFILE_TEMPLATE)
            

            if self.db.bindings then
                defaultProfile.bindings = CopyTable(self.db.bindings)



                defaultProfile._priorityHigherWinsV1 = nil
            end
            

            if self.db.customMacros then
                defaultProfile.customMacros = CopyTable(self.db.customMacros)
            end
            

            if self.db.options then
                for k, v in pairs(self.db.options) do
                    if PROFILE_TEMPLATE.options[k] ~= nil or k == "enabled" or k == "castOnDown" or 
                       k == "viewLayout" or k == "viewSort" or k == "quickBindEnabled" or k == "smartResurrection" then
                        defaultProfile.options[k] = v
                    end
                end
            end
            

            if self.db.enabled ~= nil then
                defaultProfile.options.enabled = self.db.enabled
            end
            

            self.db.classes[class].profiles[defaultName] = defaultProfile
            

            self.db.bindings = nil
            self.db.customMacros = nil
            self.db.options = nil
            self.db.enabled = nil
            
            DF:Say("Migration complete. Your bindings are now in the '" .. defaultName .. "' profile.")
        end
        
        self.db.dbVersion = DB_VERSION
    end
    



    local classData = self:GetClassData()
    local defaultName = GetDefaultProfileName()
    

    if classData.profiles["Default"] and not classData.profiles[defaultName] then

        classData.profiles[defaultName] = classData.profiles["Default"]
        classData.profiles["Default"] = nil
        

        if classData.activeProfile == "Default" then
            classData.activeProfile = defaultName
        end
        

        if classData.loadoutAssignments then
            for specIndex, loadouts in pairs(classData.loadoutAssignments) do
                for loadoutID, assignedProfile in pairs(loadouts) do
                    if assignedProfile == "Default" then
                        loadouts[loadoutID] = defaultName
                    end
                end
            end
        end
        
        DF:Say("Renamed 'Default' profile to '" .. defaultName .. "'")
    end
    



    

    if not classData.profiles[defaultName] then
        classData.profiles[defaultName] = self:CreateEmptyProfile()
    end
    

    if not classData.profiles[classData.activeProfile] then
        classData.activeProfile = defaultName
    end
    

    self.profile = classData.profiles[classData.activeProfile]


    if self.MigratePrioritiesLazy then self:MigratePrioritiesLazy(self.profile) end


    self.db.bindings = self.profile.bindings
    self.db.customMacros = self.profile.customMacros
    self.db.options = self.profile.options
    

    if self.profile.options.enabled == nil then self.profile.options.enabled = false end
    if self.profile.options.castOnDown == nil then self.profile.options.castOnDown = true end
    if self.profile.options.quickBindEnabled == nil then self.profile.options.quickBindEnabled = true end
    if not self.profile.options.smartResurrection then self.profile.options.smartResurrection = "disabled" end
    if not self.profile.options.viewLayout then self.profile.options.viewLayout = "grid" end
    if not self.profile.options.viewSort then self.profile.options.viewSort = "sectioned" end
    

    self.db.enabled = self.profile.options.enabled
    

    if not self.profile.consumables then
        self.profile.consumables = {}
    end
    



    for _, binding in ipairs(self.profile.bindings) do

        if binding.scope and not binding.frames then
            local oldScope = binding.scope
            
            if oldScope == "hovercast" then oldScope = "onhover" end
            if oldScope == "global" then oldScope = "targetcast" end
            
            if oldScope == "unitframes" then
                binding.frames = { dandersFrames = true, otherFrames = false }
                binding.fallback = { mouseover = false, target = false, selfCast = false }
            elseif oldScope == "blizzard" then
                binding.frames = { dandersFrames = true, otherFrames = true }
                binding.fallback = { mouseover = false, target = false, selfCast = false }
            elseif oldScope == "onhover" then
                binding.frames = { dandersFrames = true, otherFrames = true }
                binding.fallback = { mouseover = true, target = false, selfCast = false }
            elseif oldScope == "targetcast" then
                binding.frames = { dandersFrames = false, otherFrames = false }
                binding.fallback = { mouseover = false, target = true, selfCast = false }
            else
                binding.frames = { dandersFrames = true, otherFrames = true }
                binding.fallback = { mouseover = false, target = false, selfCast = false }
            end
            binding.scope = nil
        end
        

        if not binding.frames then
            binding.frames = { dandersFrames = true, otherFrames = true }
        end
        if not binding.fallback then
            binding.fallback = { mouseover = false, target = false, selfCast = false }
        end
        

        if binding.loadCombat and not binding.combat then
            if binding.loadCombat == "combat" then
                binding.combat = "incombat"
            elseif binding.loadCombat == "nocombat" then
                binding.combat = "outofcombat"
            else
                binding.combat = "always"
            end
            binding.loadCombat = nil
        end
        
        if not binding.combat then
            binding.combat = DEFAULT_BINDING_COMBAT
        end
    end
    

    if #self.profile.bindings == 0 then
        table.insert(self.profile.bindings, {
            enabled = true,
            bindType = "mouse",
            button = "LeftButton",
            modifiers = "",
            actionType = "target",
            combat = "always",
            frames = { dandersFrames = true, otherFrames = true },
            fallback = { mouseover = true, target = false, selfCast = false },
        })
        table.insert(self.profile.bindings, {
            enabled = true,
            bindType = "mouse",
            button = "RightButton",
            modifiers = "",
            actionType = "menu",
            combat = "always",
            frames = { dandersFrames = true, otherFrames = true },
            fallback = { mouseover = true, target = false, selfCast = false },
        })
    end
    
    self.savedVariablesInitialized = true
end


function CC:InitializeSecureFrames()
    if self.secureFramesInitialized then return end
    
    if InCombatLockdown() then

        local retryFrame = CreateFrame("Frame")
        retryFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        retryFrame:SetScript("OnEvent", function(f)
            f:UnregisterAllEvents()
            C_Timer.After(0.5, function()
                if not self.secureFramesInitialized then
                    self:InitializeSecureFrames()
                end
            end)
        end)
        return
    end
    

    self:CreateClickCastHeader()
    

    self:CreateHovercastButton()
    

    if self.header and self.header.SetFrameRef and self.hovercastButton then
        self.header:SetFrameRef("hovercastButton", self.hovercastButton)
    end
    

    self:SetupClickCastFramesGlobal()
    

    self:CheckForConflictingAddons()
    

    if self.db.enabled and self.hasConflictingAddons and self.conflictingAddons then

        C_Timer.After(1.5, function()
            if CC.db.enabled and CC.hasConflictingAddons then







                if CC.db.ignoreConflictWarning then return end


                if not CC.ShowClickCastConflictPopup then
                    if not (DF.EnsureOptionsLoaded and DF:EnsureOptionsLoaded()) then return end
                end
                CC:ShowClickCastConflictPopup(CC.conflictingAddons, CC.enableCb)
            end
        end)
    end
    

    self:DisableBlizzardClickCasting()
    

    self:RegisterEvents()
    




















    if not self.reassertHookInstalled then
        self.reassertHookInstalled = true
        hooksecurefunc("SecureUnitButton_OnLoad", function(frame)
            if not CC.registeredFrames or not CC.registeredFrames[frame] then return end
            if not (CC.db and CC.db.enabled) then return end
            CC:Defer("reassert", frame)





            if DF:DebugActive("CLICK") then
                DF:Debug("CLICK", "Reassert queued for %s (SecureUnitButton_OnLoad, combat=%s)",
                    frame:GetName() or "unnamed", tostring(InCombatLockdown()))
            end
            if not InCombatLockdown() then
                CC:DeferAfter("reassertDrain", 0.2, function()
                    CC:DrainDeferred("reassert")
                end)
            end
        end)
    end


    self.secureFramesInitialized = true
    


    self:DrainDeferred("register")
    

    self:ApplyBindings()
    

    C_Timer.After(0.5, function()
        if self:AnyBindingNeedsBlizzardFrames() then
            self:RegisterBlizzardFrames()
        end
        


        C_Timer.After(0.5, function()
            self:CheckLoadoutProfileSwitch()
        end)
    end)
end






function CC:CreateClickCastHeader()


    




    if self.header then
        if self.header.WrapScript then return end
        if DF:DebugActive("CLICK") then
            DF:DebugError("CLICK", "CC.header held a non-secure frame (%s) — rebuilding the secure header",
                tostring((self.header.GetName and self.header:GetName()) or "unnamed"))
        end
        self.header = nil
    end


    if InCombatLockdown() then


        CC:DeferAfter("createClickCastHeader", 1, function()
            CC:CreateClickCastHeader()
        end)
        return
    end
    

    local header
    

    local success = pcall(function()
        header = CreateFrame("Frame", "DandersFramesClickCastHeader", UIParent, "SecureHandlerStateTemplate")
    end)
    
    if not success or not header then

        success = pcall(function()
            header = CreateFrame("Frame", "DandersFramesClickCastHeader", UIParent, "SecureHandlerBaseTemplate")
        end)
    end
    
    if not success or not header then

        DF:Say("Warning: Could not create secure header, keyboard bindings limited", nil, "WARN")
        header = CreateFrame("Frame", "DandersFramesClickCastHeader", UIParent)
    end
    
    self.header = header
    self.header:SetSize(1, 1)
    self.header:Hide()
    




    self.header:SetAttribute("dfClickCastEnabled", (self.db and self.db.enabled) and true or false)
    









    if self.header.Execute then
        pcall(function()
            self.header:Execute([[
                owner = self
                mouseoverbutton = nil
                mouseovername = nil
            ]])
        end)
    end
    

















    self.header:SetAttribute("_onstate-mouseoverstate", [[
        if newstate == "false" and mouseoverbutton then
            local l, b, w, h = mouseoverbutton:GetRect()
            local rectKnown = l and w and h and w > 0 and h > 0
            local underMouse = mouseoverbutton:IsUnderMouse()
            local x, y = mouseoverbutton:GetMousePosition()
            local inBounds = x and y and x >= 0 and x <= 1 and y >= 0 and y <= 1

            -- Store diagnostics from all checks
            mouseoverbutton:SetAttribute("dfStateDriverCount", (mouseoverbutton:GetAttribute("dfStateDriverCount") or 0) + 1)
            mouseoverbutton:SetAttribute("dfStateDriverUnderMouse", tostring(underMouse))
            mouseoverbutton:SetAttribute("dfStateDriverRectKnown", tostring(rectKnown))
            mouseoverbutton:SetAttribute("dfSDMouseX", x)
            mouseoverbutton:SetAttribute("dfSDMouseY", y)

            -- Only clear bindings if BOTH cursor checks agree the cursor is
            -- off the frame (pre-4.7.4 semantics). Binds are owner-owned, so
            -- the header wipe (self here) is the release that matters; the
            -- frame-handle clear stays as defense-in-depth against any
            -- frame-owned stray. This snippet already method-calls
            -- mouseoverbutton for the geometry checks above, so that call
            -- adds no new stale-handle risk class (an abort here is
            -- self-limiting — it cannot poison OnEnter).
            if not underMouse and not inBounds then
                mouseoverbutton:SetAttribute("dfClearedBy", "statedriver")
                mouseoverbutton:ClearBindings()
                self:ClearBindings()
                mouseoverbutton:SetAttribute("dfBindingsActive", nil)
                mouseoverbutton:SetAttribute("dfIsSecureMouseover", nil)
                mouseoverbutton = nil
                mouseovername = nil
            end
        end
    ]])
    RegisterStateDriver(self.header, "mouseoverstate", "[@mouseover, exists] true; false")
    




    self.registeredFrames = self.registeredFrames or {}
    

    self.header.module = self
end






function CC:CheckForConflictingAddons()
    local conflicts = {}
    
    if C_AddOns and C_AddOns.IsAddOnLoaded then
        if C_AddOns.IsAddOnLoaded("Clique") then
            table.insert(conflicts, "Clique")
        end
        if C_AddOns.IsAddOnLoaded("Clicked") then
            table.insert(conflicts, "Clicked")
        end
    elseif IsAddOnLoaded then
        if IsAddOnLoaded("Clique") then
            table.insert(conflicts, "Clique")
        end
        if IsAddOnLoaded("Clicked") then
            table.insert(conflicts, "Clicked")
        end
    end
    
    if #conflicts > 0 then

        self.hasConflictingAddons = true
        self.conflictingAddons = conflicts
        return true
    end
    
    self.hasConflictingAddons = false
    self.conflictingAddons = nil
    return false
end






function CC:DisableBlizzardClickCasting()
    if not self.db.enabled then return end
    



    

    if not self.blizzardClickCastDisabled then







        if SetUnitFrameClickCastConfig then

            hooksecurefunc("SetUnitFrameClickCastConfig", function(frame, ...)
                if CC.db and CC.db.enabled and frame then

                    if CC.registeredFrames and CC.registeredFrames[frame] then
                        if CC:ShouldClearBlizzardFromFrame(frame) then

                            CC:ClearBlizzardClickCastFromFrame(frame)
                            CC:ApplyBindingsToFrameUnified(frame)

                            C_Timer.After(0, function()

                                if not InCombatLockdown() then
                                    CC:ClearBlizzardClickCastFromFrame(frame)
                                end
                                CC:ApplyBindingsToFrameUnified(frame)
                            end)
                        end
                    end
                end
            end)
        end
        

        if UnitFrame_OnEnter then
            hooksecurefunc("UnitFrame_OnEnter", function(frame)
                if CC.db and CC.db.enabled and frame then
                    if CC.registeredFrames and CC.registeredFrames[frame] then
                        if CC:ShouldClearBlizzardFromFrame(frame) then
                            CC:ClearBlizzardClickCastFromFrame(frame)
                            CC:ApplyBindingsToFrameUnified(frame)
                        end
                    end
                end
            end)
        end
        

        if ClickBindingFrame and ClickBindingFrame.RegisterForClicks then

            hooksecurefunc(ClickBindingFrame, "Show", function(self)
                if CC.db and CC.db.enabled then





                    local mouseoverFrame
                    if GetMouseFoci then
                        mouseoverFrame = GetMouseFoci()[1]
                    elseif GetMouseFocus then
                        mouseoverFrame = GetMouseFocus()
                    end
                    if mouseoverFrame and CC.registeredFrames and CC.registeredFrames[mouseoverFrame] then
                        if CC:ShouldClearBlizzardFromFrame(mouseoverFrame) then
                            self:Hide()
                        end
                    end
                end
            end)
        end
        
        self.blizzardClickCastDisabled = true
    end
    

    if self.registeredFrames then
        for frame in pairs(self.registeredFrames) do
            if self:ShouldClearBlizzardFromFrame(frame) then
                self:ClearBlizzardClickCastFromFrame(frame)
            end
        end
    end
    

    if self.secureFramesInitialized then
        C_Timer.After(0.1, function()


            CC:ApplyBindings()
        end)
    end
end




















function CC:CaptureOriginalClickBindings(frame)
    if not frame or frame.dfOriginalClickBindings ~= nil then return end
    if not frame.GetAttribute then return end

    local t1, t2 = frame:GetAttribute("type1"), frame:GetAttribute("type2")
    local s1, s2 = frame:GetAttribute("*type1"), frame:GetAttribute("*type2")



    local u1, u2 = frame:GetAttribute("unit1"), frame:GetAttribute("unit2")
    if issecretvalue(t1) or issecretvalue(t2) or issecretvalue(s1) or issecretvalue(s2)
        or issecretvalue(u1) or issecretvalue(u2) then
        frame.dfOriginalClickBindings = false
    else
        frame.dfOriginalClickBindings = {
            type1 = t1, type2 = t2, starType1 = s1, starType2 = s2,
            unit1 = u1, unit2 = u2,
        }
    end






    if frame.IsMouseWheelEnabled then
        frame.dfOriginalMouseWheel = frame:IsMouseWheelEnabled() and true or false
    end
end

function CC:ClearBlizzardClickCastFromFrame(frame)
    if not frame then return end
    if InCombatLockdown() then return end
    
    self:CaptureOriginalClickBindings(frame)




    frame:SetAttribute("type1", "")
    frame:SetAttribute("type2", "")
    frame:SetAttribute("unit1", nil)
    frame:SetAttribute("unit2", nil)
    



    for _, mod in ipairs(CC.BLIZZARD_SUPPRESSED_MODIFIERS) do
        frame:SetAttribute(mod .. "type1", "")
        frame:SetAttribute(mod .. "type2", "")
    end
    


    local function DisableOverlayPermanently(overlay)
        if not overlay then return end
        
        overlay:Hide()
        overlay:EnableMouse(false)
        overlay:SetAlpha(0)
        

        if not overlay.dfShowHooked then
            overlay.dfShowHooked = true
            hooksecurefunc(overlay, "Show", function(self)
                if CC.db and CC.db.enabled then
                    self:Hide()
                end
            end)
        end
        

        if not overlay.dfEnableMouseHooked then
            overlay.dfEnableMouseHooked = true
            hooksecurefunc(overlay, "EnableMouse", function(self, enable)
                if CC.db and CC.db.enabled and enable then
                    self:EnableMouse(false)
                end
            end)
        end
    end
    

    if frame.clickCastFrame then
        DisableOverlayPermanently(frame.clickCastFrame)
    end
    

    if frame.ClickCastOverlay then
        DisableOverlayPermanently(frame.ClickCastOverlay)
    end
    

    local children = {frame:GetChildren()}
    for _, child in ipairs(children) do
        local name = child:GetName()
        if name and (name:find("ClickCast") or name:find("clickcast")) then
            DisableOverlayPermanently(child)
        end
    end
end



function CC:RefreshBlizzardClickCastClearing()
    if not self.db.enabled then return end
    if InCombatLockdown() then return end
    

    if self.registeredFrames then
        for frame in pairs(self.registeredFrames) do
            if self:ShouldClearBlizzardFromFrame(frame) then
                self:ClearBlizzardClickCastFromFrame(frame)
            end
        end
    end
end














local function clickCastFrameEligible(frame)
    if type(frame) ~= "table" or not frame.GetObjectType or not frame.GetAttribute then
        return false
    end
    local objType = frame:GetObjectType()
    if objType ~= "Button" and objType ~= "Frame" then return false end





























    if frame.dfIsTestFrame then return false end

    if frame.dfIsDandersFrame == true then return true end




    local unit = frame:GetAttribute("unit")
    if issecretvalue(unit) then return false end
    return unit ~= nil
end












function CC:EnsureRegistered(frame)
    if not frame then return false end
    if self.registeredFrames and self.registeredFrames[frame] then return true end
    if not (self.db and self.db.enabled) then return false end



    if ClickCastFrames and ClickCastFrames[frame] == false then return false end

    if clickCastFrameEligible(frame) then
        if self.pendingRegistration then self.pendingRegistration[frame] = nil end
        self:RegisterFrame(frame)
        return true
    end


    self.pendingRegistration = self.pendingRegistration or {}
    self.pendingRegistration[frame] = true
    return false
end

























function CC:ReconcileClickCastFrames()
    if not ClickCastFrames then return end
    if not (self.db and self.db.enabled) then return end
    if InCombatLockdown() then return end


    if self.pendingRegistration then
        local nowReady = {}
        for frame in pairs(self.pendingRegistration) do
            if ClickCastFrames[frame] ~= false and clickCastFrameEligible(frame) then
                nowReady[#nowReady + 1] = frame
            end
        end
        for _, frame in ipairs(nowReady) do
            self.pendingRegistration[frame] = nil
            self:RegisterFrame(frame)
        end
        if #nowReady > 0 then
            if DF:DebugActive("CLICK") then
                DF:Debug("CLICK", "Reconcile: registered %d frame(s) that became eligible", #nowReady)
            end
        end
    end


    if self.registeredFrames then
        local revoked = {}
        for frame in pairs(self.registeredFrames) do
            if ClickCastFrames[frame] == false then
                revoked[#revoked + 1] = frame
            end
        end
        for _, frame in ipairs(revoked) do
            self:UnregisterFrame(frame)
        end
        if #revoked > 0 then
            if DF:DebugActive("CLICK") then
                DF:DebugWarn("CLICK", "Reconcile: released %d frame(s) opted out via ClickCastFrames", #revoked)
            end
        end
    end
end

function CC:SetupClickCastFramesGlobal()


    if not self.db or not self.db.enabled then

        if not ClickCastFrames then
            ClickCastFrames = {}
        end

        return
    end
    

    local existingFrames = {}
    if ClickCastFrames then
        for frame, enabled in pairs(ClickCastFrames) do
            if enabled and type(frame) == "table" then
                existingFrames[frame] = true
            end
        end
    end
    


    ClickCastFrames = setmetatable({}, {
        __newindex = function(t, frame, enabled)

            rawset(t, frame, enabled)
            




            if CC.db and CC.db.enabled then
                if enabled == nil or enabled == false then
                    CC:UnregisterFrame(frame)
                else
                    CC:EnsureRegistered(frame)
                end
            end
        end
    })
    






    for frame, enabled in pairs(existingFrames) do
        if enabled then
            rawset(ClickCastFrames, frame, true)
            CC:EnsureRegistered(frame)
        end
    end
    

    ClickCastHeader = self.header
    




    CC:DeferAfter("thirdPartyScanEarly", 1, function()
        CC:ScanForThirdPartyFrames()
    end)
    CC:DeferAfter("thirdPartyScanLate", 3, function()
        CC:ScanForThirdPartyFrames()
    end)
end


function CC:ScanForThirdPartyFrames()
    if InCombatLockdown() then

        CC:DeferAfter("thirdPartyScanRetry", 1, function()
            CC:ScanForThirdPartyFrames()
        end)
        return
    end
    

    local knownFramePatterns = {

        "UUF_Player", "UUF_Target", "UUF_TargetTarget", "UUF_Pet", "UUF_Focus",
        "UUF_Boss1", "UUF_Boss2", "UUF_Boss3", "UUF_Boss4", "UUF_Boss5",
        

        "NephUI_Player", "NephUI_Target", "NephilemUI_Player", "NephilemUI_Target",
        

        "SUFUnitplayer", "SUFUnittarget", "SUFUnitfocus", "SUFUnitpet",
        "SUFUnittargettarget",
        

        "PitBull4_Frames_Player", "PitBull4_Frames_Target",
        

        "XPerl_Player", "XPerl_Target", "XPerl_Focus",
        

        "ElvUF_Player", "ElvUF_Target", "ElvUF_Focus", "ElvUF_Pet",
        "ElvUF_TargetTarget",
        

        "oUF_Player", "oUF_Target", "oUF_Focus", "oUF_Pet",
    }
    
    local registered = 0
    for _, frameName in ipairs(knownFramePatterns) do
        local frame = _G[frameName]
        if frame and type(frame) == "table" and frame.GetAttribute then







            local unit = frame:GetAttribute("unit")
            if issecretvalue(unit) then unit = nil end
            if unit and not self.registeredFrames[frame] then

                local isProtected = frame.IsProtected and frame:IsProtected()

                if issecretvalue(isProtected) then

                elseif isProtected and ClickCastFrames[frame] ~= false then





                    self:RegisterFrame(frame)
                    rawset(ClickCastFrames, frame, true)
                    registered = registered + 1
                end
            end
        end
    end
    

    if ClickCastFrames then
        for frame, enabled in pairs(ClickCastFrames) do
            if enabled and not self.registeredFrames[frame] and clickCastFrameEligible(frame) then
                self:RegisterFrame(frame)
                registered = registered + 1
            end
        end
    end
    
    if registered > 0 then
        DF:Debug("CLICK", "Registered %d third-party frames", registered)
    end
end







function CC:AnyBindingNeedsBlizzardFrames()
    for _, binding in ipairs(self.db.bindings) do







        if self:ShouldBindingLoad(binding) then

            if self:BindingScopeOn(binding, "other") then
                return true
            end
            

            local fallback = binding.fallback or {}
            if fallback.mouseover or fallback.target or fallback.selfCast then
                return true
            end
        end
    end
    return false
end


function CC:AnyBindingNeedsOtherFrames()
    for _, binding in ipairs(self.db.bindings) do


        if self:ShouldBindingLoad(binding) then
            if self:BindingScopeOn(binding, "other") then
                return true
            end
        end
    end
    return false
end





function CC:ShouldClearBlizzardFromFrame(frame)
    if not frame then return false end
    if not self.db or not self.db.enabled then return false end
    
    local isDandersFrame = frame.dfIsDandersFrame == true
    
    if isDandersFrame then





        return false
    else

        return self:AnyBindingNeedsOtherFrames()
    end
end









function CC:FindHealthManaBars(obj)
    local checked = {}
    local health = nil
    local mana = nil
    
    local function traverse(current)
        if type(current) ~= "table" then return end







        if issecretvalue(current) then return end
        if checked[current] then return end

        checked[current] = true
        if not pcall(next, current) then return end
        for key, value in pairs(current) do
            if key == "HealthBar" or key == "healthBar" then
                health = value
            elseif key == "ManaBar" or key == "manaBar" or key == "PowerBar" or key == "powerBar" then
                mana = value
            elseif type(value) == "table" and key ~= "__index" then
                traverse(value)
            end
        end
    end
    
    traverse(obj)
    return health, mana
end


function CC:FixBlizzardFrameStatusBars(frame)
    if not frame then return end



    if InCombatLockdown() then return end

    local health, mana = self:FindHealthManaBars(frame)

    if health then
        if health.SetPropagateMouseMotion then health:SetPropagateMouseMotion(true) end
        if health.SetPropagateMouseClicks then health:SetPropagateMouseClicks(true) end
    end
    if mana then
        if mana.SetPropagateMouseMotion then mana:SetPropagateMouseMotion(true) end
        if mana.SetPropagateMouseClicks then mana:SetPropagateMouseClicks(true) end
    end
    


    self:PropagateMouseOnChildren(frame)
end







function CC:PropagateMouseOnChildren(frame)
    if not frame or not frame.GetChildren then return end
















    local ok, children = pcall(function() return { frame:GetChildren() } end)
    if not ok or type(children) ~= "table" then return end

    for _, child in ipairs(children) do














        local readable, forbidden = pcall(function()
            return child.IsForbidden and child:IsForbidden()
        end)
        if not readable or issecretvalue(forbidden) or forbidden then

        else
            if child.SetPropagateMouseMotion then
                pcall(child.SetPropagateMouseMotion, child, true)
            end
            if child.SetPropagateMouseClicks then
                pcall(child.SetPropagateMouseClicks, child, true)
            end


            self:PropagateMouseOnChildren(child)
        end
    end
end

function CC:RegisterBlizzardFrames()
    if InCombatLockdown() then
        self:Defer("blizzardRegister")
        return
    end
    




    local skippedSecret = 0


    local function registerBlizzardFrame(frameName)
        local frame = _G[frameName]
        if not frame then return end
        

        local forbidden = frame.IsForbidden and frame:IsForbidden()
        if forbidden then return end
        

        local buttonish = frame.RegisterForClicks ~= nil
        local protected = frame.IsProtected and frame:IsProtected()
        local name = frame.GetName and frame:GetName()
        local anchorRestricted = frame.IsAnchoringRestricted and frame:IsAnchoringRestricted()
        

        if issecretvalue(protected) or issecretvalue(name) or issecretvalue(anchorRestricted) then
            skippedSecret = skippedSecret + 1
            if DF:DebugActive("CLICK") then
                DF:DebugWarn("CLICK", "Blizzard frame %s skipped — client returned secret values for the suitability checks",
                    tostring(frameName))
            end
            return
        end
        
        local nameplateish = name and type(name) == "string" and name:match("^NamePlate")
        

        local valid = buttonish and protected and (not nameplateish) and (not anchorRestricted)
        
        if not valid then
            return
        end
        
        frame.dfIsBlizzardFrame = true

        CC:FixBlizzardFrameStatusBars(frame)
        self:RegisterFrame(frame)
    end
    

    for _, frameName in ipairs(BLIZZARD_FRAMES) do
        registerBlizzardFrame(frameName)
    end
    

    for _, frameName in ipairs(BLIZZARD_BOSS_FRAMES) do
        registerBlizzardFrame(frameName)
    end
    

    for _, frameName in ipairs(BLIZZARD_ARENA_FRAMES) do
        registerBlizzardFrame(frameName)
    end
    












    self.blizzardFramesRegistered = true
    if skippedSecret > 0 then
        self.blizzardRegistrationPartial = true
        DF:DebugWarn("CLICK", "Blizzard frame registration incomplete (%d skipped on secret values) — will retry",
            skippedSecret)
    else
        self.blizzardRegistrationPartial = nil
    end
end

function CC:UnregisterBlizzardFrames()
    if InCombatLockdown() then
        self:Defer("blizzardUnregister")
        return
    end
    

    for _, frameName in ipairs(BLIZZARD_FRAMES) do
        local frame = _G[frameName]
        if frame then
            self:UnregisterFrame(frame)
        end
    end
    

    for _, frameName in ipairs(BLIZZARD_BOSS_FRAMES) do
        local frame = _G[frameName]
        if frame then
            self:UnregisterFrame(frame)
        end
    end
    

    for _, frameName in ipairs(BLIZZARD_ARENA_FRAMES) do
        local frame = _G[frameName]
        if frame then
            self:UnregisterFrame(frame)
        end
    end
    
    self.blizzardFramesRegistered = false

    self.blizzardRegistrationPartial = nil
end


function CC:UpdateBlizzardFrameRegistration()
    local needsBlizzard = self:AnyBindingNeedsBlizzardFrames()
    



    if needsBlizzard and (not self.blizzardFramesRegistered or self.blizzardRegistrationPartial) then
        if not InCombatLockdown() then
            self:RegisterBlizzardFrames()
        else
            self:Defer("blizzardRegister")
        end
    elseif not needsBlizzard and self.blizzardFramesRegistered then
        if not InCombatLockdown() then
            self:UnregisterBlizzardFrames()
        else
            self:Defer("blizzardUnregister")
        end
    end
    




end


function CC:GetVirtualButtonName(binding)
    local parts = {}
    

    if binding.modifiers and binding.modifiers ~= "" then
        local mods = binding.modifiers:lower()
        if mods:find("alt") then table.insert(parts, "alt") end
        if mods:find("ctrl") then table.insert(parts, "ctrl") end
        if mods:find("shift") then table.insert(parts, "shift") end
        if mods:find("meta") then table.insert(parts, "meta") end
    end
    

    local key = ""
    if binding.bindType == "mouse" and binding.button then

        local buttonNum
        if binding.button == "LeftButton" then
            buttonNum = "1"
        elseif binding.button == "RightButton" then
            buttonNum = "2"
        elseif binding.button == "MiddleButton" then
            buttonNum = "3"
        else
            buttonNum = binding.button:match("Button(%d+)") or binding.button:match("button(%d+)")
        end
        
        if buttonNum then
            key = "mouse" .. buttonNum
        else
            key = CC:EncodeKeyToken(binding.button)
        end
    elseif binding.bindType == "scroll" then
        key = binding.key == "SCROLLUP" and "scrollup" or "scrolldown"
    else






        key = "key" .. CC:EncodeKeyToken(binding.key)
    end
    table.insert(parts, key)
    
    return table.concat(parts, "")
end







function CC:RegisterFrame(frame)
    if not frame then return end



    if not self.db or not self.db.enabled then
        return
    end


    if not self.registeredFrames then
        self.registeredFrames = {}
    end

    if self.registeredFrames[frame] then return end









    if ClickCastFrames and ClickCastFrames[frame] == false then return end










    if frame.GetName and not frame:GetName() then
        DF:DebugWarn("CLICK", "Refusing to register an unnamed frame — SetBindingClick requires a name")
        return
    end



    if InCombatLockdown() or not self.secureFramesInitialized then
        self:Defer("register", frame)
        return
    end
    





    self:CaptureOriginalClickBindings(frame)


    self.registeredFrames[frame] = true
    frame.dfClickCastRegistered = true
    

    if not frame.dfClickBindingHooked then
        frame.dfClickBindingHooked = true
        frame:HookScript("OnEnter", function(self)
            if CC.db and CC.db.enabled then

                if ClickBindingFrame and ClickBindingFrame:IsShown() then
                    ClickBindingFrame:Hide()
                end

                if ClickBindingFrame then
                    ClickBindingFrame:EnableMouse(false)
                end
            end
        end)
        frame:HookScript("OnLeave", function(self)

            if ClickBindingFrame then
                ClickBindingFrame:EnableMouse(true)
            end
        end)
    end
    

    if self:ShouldClearBlizzardFromFrame(frame) then
        self:ClearBlizzardClickCastFromFrame(frame)
    end
    

    if not self.unifiedMacroMap then
        self.unifiedMacroMap = self:BuildUnifiedMacroMap()
    end
    


    self:SetupSecureHandlers(frame)
    

    self:ApplyBindingsToFrameUnified(frame)
    


    self:UpdateFrameBindingAttributes(frame)
end














local DIAG_INTERVAL = 0.2

function CC:StartDiagnosticTicker(frame)
    self:StopDiagnosticTicker()

    local frameName = frame:GetName() or "unnamed"
    self.diagTickerFrame = frame
    self.diagLastBindState = frame:GetAttribute("dfBindingsActive") and true or false
    self.diagTickCount = 0

    self.diagTicker = C_Timer.NewTicker(DIAG_INTERVAL, function()

        if CC.currentHoveredFrame ~= frame then
            CC:StopDiagnosticTicker()
            return
        end

        CC.diagTickCount = (CC.diagTickCount or 0) + 1
        local bindingsActive = frame:GetAttribute("dfBindingsActive") and true or false
        local wrapEnterCount = frame:GetAttribute("dfWrapEnterCount") or 0
        local wrapLeaveCount = frame:GetAttribute("dfWrapLeaveCount") or 0



        local isSecureMouseover = frame:GetAttribute("dfIsSecureMouseover") and true or false







        local stillOurs = (CC.currentHoveredFrame == frame) and frame:IsMouseOver()
        if CC.diagLastBindState and not bindingsActive and stillOurs then
            if DF:DebugActive("CLICK") then
                DF:DebugError("CLICK", "BINDINGS VANISHED on %s at tick %d! wrapEnter=%d wrapLeave=%d isSecureMO=%s visible=%s mouseOver=%s combat=%s",
                    frameName, CC.diagTickCount, wrapEnterCount, wrapLeaveCount, tostring(isSecureMouseover),
                    tostring(frame:IsVisible()), tostring(frame:IsMouseOver()), tostring(InCombatLockdown()))
            end
            CC:RequestBindingRepair("bindings-vanished")
        end




        if not isSecureMouseover then










            if not CC.diagDesyncReported then
                CC.diagDesyncReported = true
                if DF:DebugActive("CLICK") then
                    DF:DebugError("CLICK", "MOUSEOVERBUTTON DESYNC on %s at tick %d! dfIsSecureMouseover=nil wrapEnter=%d wrapLeave=%d kbActive=%s",
                        frameName, CC.diagTickCount, wrapEnterCount, wrapLeaveCount, tostring(bindingsActive))
                end
            end
        else
            CC.diagDesyncReported = nil
        end

        CC.diagLastBindState = bindingsActive
    end)
end

function CC:StopDiagnosticTicker()
    if self.diagTicker then
        self.diagTicker:Cancel()
        self.diagTicker = nil
    end
    self.diagTickerFrame = nil
    self.diagTickCount = nil
    self.diagLastBindState = nil
    self.diagDesyncReported = nil
end












local WRAP_RETRY_LIMIT = 5
local WRAP_RETRY_DELAY = 2

function CC:ScheduleWrapRetry(frame, frameName, reason)
    frame.dfWrapRetries = (frame.dfWrapRetries or 0) + 1

    if frame.dfWrapRetries > WRAP_RETRY_LIMIT then
        if not frame.dfWrapRetryGaveUp then
            frame.dfWrapRetryGaveUp = true
            if DF:DebugActive("CLICK") then
                DF:DebugError("CLICK", "Hover-bind setup for %s failed %d times (%s) — giving up; no more retries will be logged for this frame",
                    frameName, WRAP_RETRY_LIMIT, tostring(reason))
            end
        end
        return false
    end

    if DF:DebugActive("CLICK") then
        DF:DebugWarn("CLICK", "Hover-bind setup for %s failed (%s) — retry %d/%d in %ds",
            frameName, tostring(reason), frame.dfWrapRetries, WRAP_RETRY_LIMIT, WRAP_RETRY_DELAY)
    end
    self:DeferAfter("wrapRetry:" .. frameName, WRAP_RETRY_DELAY, function()
        CC:SetupSecureHandlers(frame)
    end)
    return true
end



function CC:SetupSecureHandlers(frame)
    if not frame then return end
    if InCombatLockdown() then return end
    

    if frame.dfKeyboardHandlersSetup then return end
    
    local frameName = frame:GetName()
    if not frameName then return end
    




    






    if not (self.header and self.header.WrapScript) then
        if not self:ScheduleWrapRetry(frame, frameName, "no secure header") then return end
        self:CreateClickCastHeader()
        return
    end

    if self.header and self.header.WrapScript then

















        local onEnterSnippet = [[
            -- Phase -1: the master switch. `dfClickCastEnabled` lives on the HEADER
            -- (owner), written by CC:SetEnabled and by the headerEnabled deferred job
            -- for the in-combat case. Until this line existed the attribute had three
            -- writers and NO readers outside two debug prints -- so turning click
            -- casting off left every hover bind live and still eating keypresses,
            -- while the UI said off and the Clique/Clicked coexistence comment claimed
            -- otherwise. Bail BEFORE Phase 3's owner:ClearBindings() so a disabled
            -- addon also stops wiping bindings another addon may own.
            if owner:GetAttribute("dfClickCastEnabled") ~= true then return end

            -- Phase 0: Reset tracking for this enter cycle
            -- dfBindingsActive is cleared FIRST so a stale true from the previous
            -- enter can't fool us. It only gets set back to true at the very end.
            self:SetAttribute("dfBindingsActive", nil)
            self:SetAttribute("dfClearedBy", nil)
            self:SetAttribute("dfStateDriverCount", nil)
            self:SetAttribute("dfStateDriverUnderMouse", nil)
            self:SetAttribute("dfStateDriverRectKnown", nil)
            self:SetAttribute("dfSDMouseX", nil)
            self:SetAttribute("dfSDMouseY", nil)
            self:SetAttribute("dfEnterPhase", 0)

            -- Phase 1: increment WrapScript enter counter
            local wrapCount = (self:GetAttribute("dfWrapEnterCount") or 0) + 1
            self:SetAttribute("dfWrapEnterCount", wrapCount)
            self:SetAttribute("dfEnterPhase", 1)

            -- Phase 2: store what was hovered before us (string mirror, so no
            -- method call on the possibly-stale previous handle)
            self:SetAttribute("dfSecurePrevMouseover", mouseovername or "nil")
            self:SetAttribute("dfEnterPhase", 2)

            -- Phase 3: Wipe ALL hover binds owner-side. Binds are owner-owned
            -- (set via control:RunFor in Phase 6), so this single wipe covers
            -- the previous frame's binds too — including a stale frame whose
            -- OnLeave never fired — without any cross-frame handle call.
            owner:ClearBindings()
            self:SetAttribute("dfEnterPhase", 3)

            -- Phase 4: Set mouseoverbutton
            mouseoverbutton = self
            mouseovername = self:GetName() or "unnamed"
            self:SetAttribute("dfIsSecureMouseover", true)
            self:SetAttribute("dfEnterPhase", 4)

            -- Phase 5: Clear any legacy frame-owned bindings (self is always
            -- a fresh handle here, so this cannot dangle)
            self:ClearBindings()
            self:SetAttribute("dfEnterPhase", 5)

            -- Phase 6: Run the binding snippet — via control:RunFor, NOT
            -- self:Run. RunFor executes in the header's environment (where
            -- `owner` is the header handle) with self = this frame; Run
            -- executes in the FRAME's environment, which is how 4.7.4's
            -- ownership silently broke. Binds become owner-owned, targeting
            -- self.
            local snippet = self:GetAttribute("dfBindingSnippet")
            if snippet and snippet ~= "" then
                control:RunFor(self, snippet)
                self:SetAttribute("dfBindingsActive", true)
                self:SetAttribute("dfEnterPhase", 6)
            else
                self:SetAttribute("dfBindingsActive", false)
            end

            -- Phase 7: Post-completion verification
            -- Check that mouseoverbutton still points to self after everything ran
            if mouseoverbutton == self then
                self:SetAttribute("dfPostCheck", "ok")
            elseif mouseoverbutton then
                -- mouseoverbutton changed to a DIFFERENT frame during OnEnter
                self:SetAttribute("dfPostCheck", mouseovername or "other")
            else
                -- mouseoverbutton is nil — something wiped it during OnEnter
                self:SetAttribute("dfPostCheck", "nil")
            end
            self:SetAttribute("dfEnterPhase", 7)
        ]]




        local onLeaveSnippet = [[
            -- Debug: increment WrapScript leave counter
            local leaveCount = (self:GetAttribute("dfWrapLeaveCount") or 0) + 1
            self:SetAttribute("dfWrapLeaveCount", leaveCount)

            -- Debug: store who mouseoverbutton points to when leave fires
            -- (string mirror — never a method call on the shared handle)
            self:SetAttribute("dfMouseoverOnLeave", mouseovername or "nil")
            -- Store whether the mouseoverbutton==self check will pass
            self:SetAttribute("dfLeaveCheckPassed", mouseoverbutton == self)

            if mouseoverbutton == self then
                self:SetAttribute("dfClearedBy", "onleave")
                -- Binds are owner-owned; owner:ClearBindings() is the release
                -- that matters. self:ClearBindings() stays as defense-in-depth
                -- against any frame-owned stray (self is always fresh here) —
                -- an ownership mismatch must never strand keys again.
                self:ClearBindings()
                owner:ClearBindings()
                self:SetAttribute("dfBindingsActive", nil)
                self:SetAttribute("dfIsSecureMouseover", nil)
                mouseoverbutton = nil
                mouseovername = nil
            end
        ]]
        











        local onHideSnippet = [[
            self:SetAttribute("dfHideFired", (self:GetAttribute("dfHideFired") or 0) + 1)
            if mouseoverbutton == self then
                self:SetAttribute("dfClearedBy", "onhide")
                self:ClearBindings()
                owner:ClearBindings()
                self:SetAttribute("dfBindingsActive", nil)
                self:SetAttribute("dfIsSecureMouseover", nil)
                mouseoverbutton = nil
                mouseovername = nil
            end
        ]]






















        local onShowSnippet = [[
            if owner:GetAttribute("dfClickCastEnabled") ~= true then return end
            if self:IsUnderMouse() and mouseoverbutton ~= self then
                local snippet = self:GetAttribute("dfBindingSnippet")
                if snippet and snippet ~= "" then
                    owner:ClearBindings()
                    mouseoverbutton = self
                    mouseovername = self:GetName() or "unnamed"
                    self:SetAttribute("dfIsSecureMouseover", true)
                    self:SetAttribute("dfClearedBy", nil)
                    self:ClearBindings()
                    control:RunFor(self, snippet)
                    self:SetAttribute("dfBindingsActive", true)
                    self:SetAttribute("dfShowClaimed", (self:GetAttribute("dfShowClaimed") or 0) + 1)
                end
            end
        ]]





        self.wrapSnippets = {
            enter = onEnterSnippet,
            leave = onLeaveSnippet,
            hide  = onHideSnippet,
            show  = onShowSnippet,
        }

        local wrapSuccess = pcall(function()


            self.header:WrapScript(frame, "OnEnter", onEnterSnippet)
            self.header:WrapScript(frame, "OnLeave", onLeaveSnippet)
            self.header:WrapScript(frame, "OnHide", onHideSnippet)
            self.header:WrapScript(frame, "OnShow", onShowSnippet)
        end)

        if not wrapSuccess then





            self:ScheduleWrapRetry(frame, frameName, "WrapScript failed")
            return
        end
        frame.dfWrapApplied = true






        frame.dfWrapRetries = nil
        frame.dfWrapRetryGaveUp = nil
    end
    







    frame:HookScript("OnHide", function(self)
        self.dfVisFlips = (self.dfVisFlips or 0) + 1
        local wasHovered = (CC.currentHoveredFrame == self)
        if wasHovered then
            local clearedBy = self:GetAttribute("dfClearedBy") or "?"
            if DF:DebugActive("CLICK") then
                DF:DebugWarn("CLICK", "OnHide %s while HOVERED — clearedBy=%s combat=%s visFlips=%d",
                    self:GetName() or "unnamed", clearedBy, tostring(InCombatLockdown()), self.dfVisFlips)
            end
            CC.currentHoveredFrame = nil
        end
    end)
    frame:HookScript("OnShow", function(self)
        self.dfVisFlips = (self.dfVisFlips or 0) + 1
    end)
    

    frame:SetAttribute("dfIsDandersFrame", frame.dfIsDandersFrame == true)
    frame:SetAttribute("dfIsBlizzardFrame", frame.dfIsBlizzardFrame == true)
    frame:SetAttribute("dfFrameName", frame:GetName() or "unnamed")
    

    frame:HookScript("OnEnter", function(self)
        CC.currentHoveredFrame = self






        DF._lastHoverFrame = self


        local bindingsActive = self:GetAttribute("dfBindingsActive")
        local snippet = self:GetAttribute("dfBindingSnippet") or ""
        local hasKeyboardBindings = snippet ~= ""
        local frameName = self:GetName() or "unnamed"
        local unit = self:GetAttribute("unit") or self.unit or "?"
        local type1 = self:GetAttribute("type1")
        local wrapEnterCount = self:GetAttribute("dfWrapEnterCount") or 0
        local wrapLeaveCount = self:GetAttribute("dfWrapLeaveCount") or 0


        local prevWrapEnterCount = self.dfLastWrapEnterCount or 0
        local prevWrapLeaveCount = self.dfLastWrapLeaveCount or 0
        self.dfLastWrapEnterCount = wrapEnterCount
        self.dfLastWrapLeaveCount = wrapLeaveCount

        local wrapEnterFired = wrapEnterCount > prevWrapEnterCount




        local prevShowClaimed = self.dfLastShowClaimed or 0

        local enterPhase = self:GetAttribute("dfEnterPhase") or -99
        local prevMouseover = self:GetAttribute("dfSecurePrevMouseover") or "?"
        local postCheck = self:GetAttribute("dfPostCheck") or "?"







        local showClaimed = self:GetAttribute("dfShowClaimed") or 0
        local reasserted = self:GetAttribute("dfReasserted") or 0
        self.dfLastShowClaimed = showClaimed









        local sdFired = self:GetAttribute("dfStateDriverCount") or 0
        local hideFired = self:GetAttribute("dfHideFired") or 0
        if DF:DebugActive("CLICK") then
            DF:Debug("CLICK", "OnEnter %s unit=%s kbActive=%s hasKB=%s type1=%s wrapEnter=%s(%d) wrapLeave=%d phase=%d prev=%s postCheck=%s showClaimed=%d reasserted=%d sdFired=%d hideFired=%d",
                frameName, tostring(unit), tostring(bindingsActive),
                tostring(hasKeyboardBindings), tostring(type1),
                tostring(wrapEnterFired), wrapEnterCount, wrapLeaveCount,
                enterPhase, prevMouseover, postCheck, showClaimed, reasserted,
                sdFired, hideFired)
        end







        local showClaimedNow = showClaimed > prevShowClaimed
        if showClaimedNow and hasKeyboardBindings then
            local via = "OnShow"
            if not wrapEnterFired and bindingsActive then
                DF:DebugWarn("CLICK", "CLAIM WAS LOAD-BEARING on %s — binds came from the %s, secure OnEnter did NOT fire",
                    frameName, via)
            elseif wrapEnterFired then
                DF:Debug("CLICK", "Claim redundant on %s — the %s ran but secure OnEnter fired too",
                    frameName, via)
            end
        end


        if wrapEnterFired and postCheck ~= "ok" then
            DF:DebugError("CLICK", "POST-CHECK FAILED on %s! mouseoverbutton=%s after phase 7 — self reference lost during OnEnter",
                frameName, postCheck)
            CC:RequestBindingRepair("post-check-" .. postCheck)
        end


        if wrapEnterFired and enterPhase < 7 and hasKeyboardBindings then
            DF:DebugError("CLICK", "WRAPSCRIPT INCOMPLETE on %s! phase=%d (expected 7) prev=%s",
                frameName, enterPhase, prevMouseover)
            CC:RequestBindingRepair("wrap-incomplete-phase" .. enterPhase)
        end


        if hasKeyboardBindings and not bindingsActive then
            DF:DebugWarn("CLICK", "HOVER BUT NO KB BINDINGS on %s! Key presses will go to action bar (phase=%d)", frameName, enterPhase)
            if not wrapEnterFired then





                DF:DebugWarn("CLICK", "  WrapScript OnEnter DID NOT FIRE (enterCount=%d leaveCount=%d)", wrapEnterCount, wrapLeaveCount)
                if DF:DebugActive("CLICK") then
                    DF:DebugWarn("CLICK", "  frame visible=%s shown=%s mouseOver=%s combat=%s",
                        tostring(self:IsVisible()), tostring(self:IsShown()),
                        tostring(self:IsMouseOver()), tostring(InCombatLockdown()))
                end






                local parent = self:GetParent()




                if DF:DebugActive("CLICK") then
                    DF:DebugWarn("CLICK", "  parent=%s pinnedBoss=%s pinned=%s visFlips=%d wrapApplied=%s showClaimed=%d",
                        parent and parent:GetName() or "nil",
                        tostring(self.isPinnedBossFrame), tostring(self.isPinnedFrame),
                        self.dfVisFlips or 0, tostring(self.dfWrapApplied),
                        self:GetAttribute("dfShowClaimed") or 0)
                end
            else
                if DF:DebugActive("CLICK") then
                    DF:DebugWarn("CLICK", "  WrapScript fired (enterCount=%d phase=%d) but dfBindingsActive=%s snippet=%d chars",
                        wrapEnterCount, enterPhase, tostring(bindingsActive), #snippet)
                end
                if DF:DebugActive("CLICK") then
                    DF:DebugWarn("CLICK", "  snippet preview: %s", snippet:sub(1, 200))
                end
            end
            if DF:DebugActive("CLICK") then
                DF:DebugWarn("CLICK", "  handlersSetup=%s registered=%s",
                    tostring(self.dfKeyboardHandlersSetup), tostring(self.dfClickCastRegistered))
            end
        end





        if not hasKeyboardBindings and self.dfIsDandersFrame
            and not self.dfSnippetRepairTried and CC:ProfileHasKeyboardBindings(self) then
            self.dfSnippetRepairTried = true
            DF:DebugWarn("CLICK", "EMPTY SNIPPET on %s but profile has keyboard binds", frameName)
            CC:RequestBindingRepair("empty-snippet")
        end


        if not type1 or type1 == "" then
            DF:DebugWarn("CLICK", "NO TYPE1 on %s - left-click won't cast!", frameName)
        end


        if hasKeyboardBindings then
            CC:StartDiagnosticTicker(self)
        end
    end)

    frame:HookScript("OnLeave", function(self)
        local wasTracked = (CC.currentHoveredFrame == self)
        CC.currentHoveredFrame = nil


        CC:StopDiagnosticTicker()

        local frameName = self:GetName() or "unnamed"
        local wrapLeaveCount = self:GetAttribute("dfWrapLeaveCount") or 0
        local prevWrapLeaveCount = self.dfLastWrapLeaveCount or 0
        local wrapLeaveFired = wrapLeaveCount > prevWrapLeaveCount
        self.dfLastWrapLeaveCount = wrapLeaveCount

        local bindingsActive = self:GetAttribute("dfBindingsActive")

        if DF:DebugActive("CLICK") then
            DF:Debug("CLICK", "OnLeave %s wrapLeave=%s(%d) kbStillActive=%s",
                frameName, tostring(wrapLeaveFired), wrapLeaveCount, tostring(bindingsActive))
        end

        if not wasTracked then
            DF:DebugWarn("CLICK", "OnLeave %s but wasn't tracked as hovered — possible orphan leave", frameName)
        end


        if not wrapLeaveFired and wasTracked then
            if DF:DebugActive("CLICK") then
                DF:DebugWarn("CLICK", "WrapScript OnLeave DID NOT FIRE for %s! leaveCount=%d kbActive=%s",
                    frameName, wrapLeaveCount, tostring(bindingsActive))
            end
        end


        if bindingsActive then

            local mouseoverOnLeave = self:GetAttribute("dfMouseoverOnLeave") or "?"
            local leaveCheckPassed = self:GetAttribute("dfLeaveCheckPassed")
            local isSecureMouseover = self:GetAttribute("dfIsSecureMouseover")
            local postCheck = self:GetAttribute("dfPostCheck") or "?"
            local clearedBy = self:GetAttribute("dfClearedBy") or "nobody"
            local stateDriverCount = self:GetAttribute("dfStateDriverCount") or 0
            local stateDriverUnderMouse = self:GetAttribute("dfStateDriverUnderMouse")
            local stateDriverRectKnown = self:GetAttribute("dfStateDriverRectKnown")
            local sdMouseX = self:GetAttribute("dfSDMouseX")
            local sdMouseY = self:GetAttribute("dfSDMouseY")













            local showClaimed = self:GetAttribute("dfShowClaimed") or 0
            if DF:DebugActive("CLICK") then
                DF:DebugError("CLICK", "BINDINGS STILL ACTIVE after OnLeave %s! wrapLeave=%s mouseoverbutton=%s checkPassed=%s isSecureMO=%s postCheck=%s",
                    frameName, tostring(wrapLeaveFired), mouseoverOnLeave, tostring(leaveCheckPassed), tostring(isSecureMouseover), postCheck)
            end
            if DF:DebugActive("CLICK") then
                DF:DebugError("CLICK", "  clearedBy=%s showClaimed=%d stateDriverFired=%d underMouse=%s rectKnown=%s mousePos=%s,%s",
                    clearedBy, showClaimed, stateDriverCount, tostring(stateDriverUnderMouse), tostring(stateDriverRectKnown), tostring(sdMouseX), tostring(sdMouseY))
            end

















            local overRegisteredFrame = false
            local foci = GetMouseFoci and GetMouseFoci()
            if foci then
                for _, focus in ipairs(foci) do
                    if CC.registeredFrames and CC.registeredFrames[focus] then
                        overRegisteredFrame = true
                        break
                    end
                end
            end















            local stillHovered = (self.IsMouseOver and self:IsMouseOver()) and isSecureMouseover

            if stillHovered then
                DF:Debug("CLICK", "OnLeave %s ignored — cursor is still on the frame and the secure mouseover is intact; the insecure leave was spurious",
                    frameName)
            elseif not overRegisteredFrame then
                if InCombatLockdown() then
                    CC:RequestBindingRepair("stuck-binds-onleave")
                else


                    pcall(ClearOverrideBindings, self)
                    pcall(ClearOverrideBindings, CC.header)
                    if CC.header and CC.header.Execute then
                        pcall(function()
                            CC.header:Execute([[ mouseoverbutton = nil mouseovername = nil ]])
                        end)
                    end
                    self:SetAttribute("dfBindingsActive", nil)
                    self:SetAttribute("dfIsSecureMouseover", nil)
                    DF:DebugWarn("CLICK", "Stuck hover binds cleared for %s (secure OnLeave was skipped)", frameName)
                end
            end
        end
    end)


    frame:HookScript("PreClick", function(self, button, down)
        local frameName = self:GetName() or "unnamed"
        local unit = self:GetAttribute("unit") or self.unit or "?"
        local hovered = self.dfIsHovered


        local typeAttr, macroAttr
        if button == "LeftButton" then
            typeAttr = self:GetAttribute("type1")
            macroAttr = self:GetAttribute("macrotext1")
        elseif button == "RightButton" then
            typeAttr = self:GetAttribute("type2")
            macroAttr = self:GetAttribute("macrotext2")
        elseif button == "MiddleButton" then
            typeAttr = self:GetAttribute("type3")
            macroAttr = self:GetAttribute("macrotext3")
        else

            typeAttr = self:GetAttribute("type-" .. button)
            macroAttr = self:GetAttribute("macrotext-" .. button)
        end

        if DF:DebugActive("CLICK") then
            DF:Debug("CLICK", "PreClick %s btn=%s unit=%s hovered=%s type=%s macro=%s",
                frameName, button, tostring(unit), tostring(hovered), tostring(typeAttr),
                macroAttr and macroAttr:sub(1, 50) or "nil")
        end


        if not typeAttr or typeAttr == "" then
            local bindingsActive = self:GetAttribute("dfBindingsActive")
            local snippet = self:GetAttribute("dfBindingSnippet") or ""
            local wrapEnterCount = self:GetAttribute("dfWrapEnterCount") or 0
            local wrapLeaveCount = self:GetAttribute("dfWrapLeaveCount") or 0
            local isHovered = (CC.currentHoveredFrame == self)

            DF:DebugWarn("CLICK", "MISSING TYPE for btn=%s on %s - click won't cast!", button, frameName)
            if DF:DebugActive("CLICK") then
                DF:DebugWarn("CLICK", "  kbActive=%s snippet=%d chars combat=%s isHovered=%s",
                    tostring(bindingsActive), #snippet, tostring(InCombatLockdown()), tostring(isHovered))
            end
            if DF:DebugActive("CLICK") then
                DF:DebugWarn("CLICK", "  wrapEnter=%d wrapLeave=%d visible=%s mouseOver=%s",
                    wrapEnterCount, wrapLeaveCount, tostring(self:IsVisible()), tostring(self:IsMouseOver()))
            end
        end
    end)

    frame.dfKeyboardHandlersSetup = true
end





function CC:UpdateFrameBindingAttributes(frame)
    if not frame or InCombatLockdown() then return end
    
    local frameName = frame:GetName()
    if not frameName then return end
    

    local snippetLines = {}
    
    if self.unifiedMacroMap then


        for keyString, data in pairs(self:GetMacroMapForFrame(frame)) do
            local binding = data.templateBinding
            local bindType = binding.bindType or "mouse"
            


            local isMetaMouseBinding = (bindType == "mouse") and 
                binding.modifiers and binding.modifiers:lower():find("meta")
            


            if bindType == "key" or bindType == "scroll" or isMetaMouseBinding then

                if self:ShouldBindingApplyToFrame(binding, frame) then
                    local bindKey
                    local virtualBtn = self:GetVirtualButtonName(binding)
                    
                    if isMetaMouseBinding then

                        local buttonNum
                        if binding.button == "LeftButton" then
                            buttonNum = "BUTTON1"
                        elseif binding.button == "RightButton" then
                            buttonNum = "BUTTON2"
                        elseif binding.button == "MiddleButton" then
                            buttonNum = "BUTTON3"
                        else
                            local num = binding.button:match("Button(%d+)")
                            buttonNum = num and ("BUTTON" .. num) or binding.button:upper()
                        end
                        bindKey = self:BuildBindingKey(binding.modifiers, buttonNum)
                    else

                        bindKey = self:BuildBindingKey(binding.modifiers, 
                            bindType == "scroll" and (binding.key == "SCROLLUP" and "MOUSEWHEELUP" or "MOUSEWHEELDOWN") or binding.key)
                    end
                    

















                    table.insert(snippetLines, string.format(
                        [[owner:SetBindingClick(true, %q, self, %q)]],
                        bindKey, virtualBtn
                    ))
                end
            end
        end
    end
    

    local snippet = table.concat(snippetLines, "\n")
    frame:SetAttribute("dfBindingSnippet", snippet)



    if snippet ~= "" then
        frame.dfSnippetRepairTried = nil
    end
end











function CC:ProfileHasKeyboardBindings(frame)
    if not self.unifiedMacroMap then return false end
    local map = frame and self:GetMacroMapForFrame(frame) or self.unifiedMacroMap
    self.kbCheckCache = self.kbCheckCache or setmetatable({}, { __mode = "k" })
    local cached = self.kbCheckCache[map]
    if cached ~= nil then return cached end

    local result = false
    for _, data in pairs(map) do
        local binding = data.templateBinding
        local bindType = binding.bindType or "mouse"
        local isMetaMouse = (bindType == "mouse") and binding.modifiers
            and binding.modifiers:lower():find("meta")
        if bindType == "key" or bindType == "scroll" or isMetaMouse then
            result = true
            break
        end
    end

    self.kbCheckCache[map] = result
    return result
end



function CC:RefreshKeyboardBindings()
    if InCombatLockdown() then 
        self:Defer("keyboardRefresh")
        return 
    end
    

    if self.registeredFrames then
        for frame in pairs(self.registeredFrames) do
            if frame.dfKeyboardHandlersSetup then
                self:UpdateFrameBindingAttributes(frame)
            end
        end
    end
    






    if DF and DF.IterateAllFrames then
        DF:IterateAllFrames(function(frame)
            if frame and frame.dfKeyboardHandlersSetup then
                self:UpdateFrameBindingAttributes(frame)
            end
        end)
    end
end













local REPAIR_COOLDOWN = 5





local REPAIR_HOVER_WAIT = 1
local REPAIR_HOVER_BUDGET = 10









function CC:RewrapSecureHandlers(frame)
    if not frame or InCombatLockdown() then return false end



    if not (self.header and self.header.WrapScript) then
        if DF:DebugActive("CLICK") then
            DF:DebugError("CLICK", "RewrapSecureHandlers: no secure header — cannot re-wrap %s",
                tostring(frame.GetName and frame:GetName() or "unnamed"))
        end
        self:CreateClickCastHeader()
        return false
    end
    local snippets = self.wrapSnippets
    if not snippets then return false end

    pcall(function() self.header:UnwrapScript(frame, "OnEnter") end)
    pcall(function() self.header:UnwrapScript(frame, "OnLeave") end)
    pcall(function() self.header:UnwrapScript(frame, "OnHide") end)
    pcall(function() self.header:UnwrapScript(frame, "OnShow") end)

    local ok = pcall(function()
        self.header:WrapScript(frame, "OnEnter", snippets.enter)
        self.header:WrapScript(frame, "OnLeave", snippets.leave)
        self.header:WrapScript(frame, "OnHide", snippets.hide)
        self.header:WrapScript(frame, "OnShow", snippets.show)
    end)
    frame.dfWrapApplied = ok or nil
    if ok then



        frame.dfWrapRetries = nil
        frame.dfWrapRetryGaveUp = nil
    end
    return ok
end














function CC:ReassertHoverBinds(frame)
    frame = frame or self.currentHoveredFrame
    if not frame or InCombatLockdown() then return end
    if not (self.header and self.header.Execute and self.header.SetFrameRef) then return end
    if not (frame.IsMouseOver and frame:IsMouseOver()) then return end

    local snippet = frame:GetAttribute("dfBindingSnippet")
    if not snippet or snippet == "" then return end





    local ok = pcall(function()
        self.header:SetFrameRef("dfReassert", frame)
        self.header:Execute([[
            local f = self:GetFrameRef("dfReassert")
            if f then
                owner = self
                self:ClearBindings()
                mouseoverbutton = f
                mouseovername = f:GetName() or "unnamed"
                f:SetAttribute("dfIsSecureMouseover", true)
                f:SetAttribute("dfClearedBy", nil)
                f:ClearBindings()
                self:RunFor(f, f:GetAttribute("dfBindingSnippet"))
                f:SetAttribute("dfBindingsActive", true)
                f:SetAttribute("dfReasserted", (f:GetAttribute("dfReasserted") or 0) + 1)
            end
        ]])
    end)

    if ok then
        if DF:DebugActive("CLICK") then
            DF:Debug("CLICK", "Re-asserted hover binds on %s (a rebuild happened while it was hovered)",
                frame:GetName() or "unnamed")
        end
    else
        if DF:DebugActive("CLICK") then
            DF:DebugWarn("CLICK", "Hover re-assert failed for %s — binds return on the next hover",
                frame:GetName() or "unnamed")
        end
    end
end

function CC:RequestBindingRepair(reason)
    if InCombatLockdown() then
        if not (self.deferred and self.deferred.bindingRepair) then
            if DF:DebugActive("CLICK") then
                DF:DebugWarn("CLICK", "Binding repair queued for combat end (%s)", tostring(reason))
            end
        end
        self:Defer("bindingRepair", reason)
        return
    end
    self:RunBindingRepair(reason)
end

function CC:RunBindingRepair(reason, force)
    if self:CombatGuard("bindingRepair", reason) then return end
    if not self.db or not self.db.enabled then return end

    if not force then
        if self.lastBindingRepair and (GetTime() - self.lastBindingRepair) < REPAIR_COOLDOWN then



            if DF:DebugActive("CLICK") then
                DF:Debug("CLICK", "Binding repair (%s) skipped — %0.1fs into the %ds cooldown",
                    tostring(reason), GetTime() - self.lastBindingRepair, REPAIR_COOLDOWN)
            end
            return
        end
    end

























    local hovered = self.currentHoveredFrame
    if hovered and hovered.IsMouseOver and hovered:IsMouseOver() then
        self.repairHoverSince = self.repairHoverSince or GetTime()
        local waited = GetTime() - self.repairHoverSince
        if waited < REPAIR_HOVER_BUDGET then
            if DF:DebugActive("CLICK") then
                DF:Debug("CLICK", "Binding repair (%s) postponed — cursor is on %s (%.1fs of %ds)",
                    tostring(reason), hovered:GetName() or "unnamed", waited, REPAIR_HOVER_BUDGET)
            end
            self:DeferAfter("repairHoverWait", REPAIR_HOVER_WAIT, function()
                CC:RunBindingRepair(reason, force)
            end)
            return
        end
        if DF:DebugActive("CLICK") then
            DF:DebugWarn("CLICK", "Binding repair (%s) proceeding with %s still hovered after %.1fs — its hover binds will need a re-hover",
                tostring(reason), hovered:GetName() or "unnamed", waited)
        end
    end
    self.repairHoverSince = nil

    self.lastBindingRepair = GetTime()

    if DF:DebugActive("CLICK") then
        DF:DebugWarn("CLICK", "Running binding repair (%s)", tostring(reason))
    end




    if self.header and self.header.Execute then
        pcall(function()
            self.header:Execute([[ mouseoverbutton = nil mouseovername = nil ]])
        end)
    end









    pcall(ClearOverrideBindings, self.header)
    local function scrub(frame)
        if frame.GetAttribute then
            pcall(ClearOverrideBindings, frame)
            frame:SetAttribute("dfBindingsActive", nil)
            frame:SetAttribute("dfIsSecureMouseover", nil)
        end
    end
    if self.registeredFrames then
        for frame in pairs(self.registeredFrames) do
            scrub(frame)
        end
    end


    if DF.IterateAllFrames then
        DF:IterateAllFrames(function(frame)
            if frame then scrub(frame) end
        end)
    end







    local rewrapped = 0
    local rewrapSeen = {}
    local function rewrap(frame)
        if rewrapSeen[frame] then return end
        rewrapSeen[frame] = true
        if frame.dfKeyboardHandlersSetup and self:RewrapSecureHandlers(frame) then
            rewrapped = rewrapped + 1
        end
    end
    if self.registeredFrames then
        for frame in pairs(self.registeredFrames) do
            rewrap(frame)
        end
    end
    if rewrapped > 0 then
        DF:Debug("CLICK", "Repair re-wrapped secure handlers on %d frame(s)", rewrapped)
    end




    self.unifiedMacroMap = self:BuildUnifiedMacroMap()
    self:RefreshKeyboardBindings()
end


function CC:BuildBindingKey(modifiers, key)
    if not modifiers or modifiers == "" then
        return key:upper()
    end
    

    local hasShift = modifiers:lower():find("shift") ~= nil
    local hasCtrl = modifiers:lower():find("ctrl") ~= nil
    local hasAlt = modifiers:lower():find("alt") ~= nil
    local hasMeta = modifiers:lower():find("meta") ~= nil
    
    local parts = {}
    if hasAlt then table.insert(parts, "ALT") end
    if hasCtrl then table.insert(parts, "CTRL") end
    if hasShift then table.insert(parts, "SHIFT") end
    if hasMeta then table.insert(parts, "META") end
    table.insert(parts, key:upper())
    
    return table.concat(parts, "-")
end


function CC:UnregisterFrame(frame)
    if not frame then return end






    if self.pendingRegistration then self.pendingRegistration[frame] = nil end
    if self.deferred and type(self.deferred.register) == "table" then
        self.deferred.register[frame] = nil
    end
    if not self.registeredFrames then return end
    if not self.registeredFrames[frame] then return end
    

    if self:CombatGuard("unregister", frame) then return end
    

    self:RestoreBlizzardDefaults(frame)
    

    self.registeredFrames[frame] = nil
    frame.dfClickCastRegistered = nil
end


function CC:RegisterAllFrames()
    if InCombatLockdown() then
        self:Defer("fullRegistration")
        return
    end
    

    if DF.partyHeader then
        for i = 1, 5 do
            local child = DF.partyHeader:GetAttribute("child" .. i)
            if child then
                self:RegisterFrame(child)
            end
        end
    end
    

    if DF.raidSeparatedHeaders then
        for g = 1, 8 do
            local header = DF.raidSeparatedHeaders[g]
            if header then
                for i = 1, 5 do
                    local child = header:GetAttribute("child" .. i)
                    if child then
                        self:RegisterFrame(child)
                    end
                end
            end
        end
    end
    

    if DF.FlatRaidFrames and DF.FlatRaidFrames.header then
        for i = 1, 40 do
            local child = DF.FlatRaidFrames.header:GetAttribute("child" .. i)
            if child then
                self:RegisterFrame(child)
            end
        end
    end
    

    for _, petTable in ipairs({ DF.petFrames, DF.partyPetFrames, DF.raidPetFrames, DF.arenaPetFrames }) do
        for _, frame in pairs(petTable or {}) do
            self:RegisterFrame(frame)
        end
    end
    





    if ClickCastFrames then
        for frame, enabled in pairs(ClickCastFrames) do
            if enabled and clickCastFrameEligible(frame) then
                self:RegisterFrame(frame)
            end
        end
    end
end


