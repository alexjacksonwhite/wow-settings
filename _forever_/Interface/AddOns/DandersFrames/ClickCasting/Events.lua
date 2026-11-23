local addonName, DF = ...


local CC = DF.ClickCast




function CC:RegisterEvents()
    local eventFrame = CreateFrame("Frame")
    self.eventFrame = eventFrame
    
    eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")





    eventFrame:RegisterUnitEvent("PLAYER_SPECIALIZATION_CHANGED", "player")

    eventFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
    eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
    eventFrame:RegisterEvent("PLAYER_LEVEL_UP")
    eventFrame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
    

    eventFrame:RegisterEvent("TRAIT_CONFIG_UPDATED")
    eventFrame:RegisterEvent("TRAIT_CONFIG_CREATED")
    eventFrame:RegisterEvent("ACTIVE_PLAYER_SPECIALIZATION_CHANGED")
    eventFrame:RegisterEvent("ACTIVE_COMBAT_CONFIG_CHANGED")


    eventFrame:RegisterEvent("ARENA_PREP_OPPONENT_SPECIALIZATIONS")



    eventFrame:RegisterEvent("SPELLS_CHANGED")





    pcall(function() eventFrame:RegisterEvent("HOUSE_EDITOR_MODE_CHANGED") end)
    
    eventFrame:SetScript("OnEvent", function(_, event, ...)
        if event == "PLAYER_REGEN_ENABLED" then

            CC:OnCombatEnd()
        elseif event == "PLAYER_REGEN_DISABLED" then

        elseif event == "PLAYER_SPECIALIZATION_CHANGED" or event == "ACTIVE_PLAYER_SPECIALIZATION_CHANGED" then

            CC:OnSpecChanged()


            CC:ResolveColdStartProfile("spec-resolved")
        elseif event == "SPELLS_CHANGED" then

            CC:ResolveColdStartProfile("spells-changed")
        elseif event == "TRAIT_CONFIG_UPDATED" or event == "TRAIT_CONFIG_CREATED" or event == "ACTIVE_COMBAT_CONFIG_CHANGED" then

            if not InCombatLockdown() then

                CC:DeferAfter("loadoutCheck", 0.5, function()
                    CC:CheckLoadoutProfileSwitch()

                    CC:ApplyBindings()

                    CC:DeferAfter("uiRefresh", 0.3, function()
                        CC:RefreshUIIfLoaded()
                    end)
                end)
            else
                CC:Defer("loadoutCheck")
                CC:Defer("bindingRefresh")
            end
        elseif event == "PLAYER_LEVEL_UP" then

            if not InCombatLockdown() then
                CC:ApplyBindings()
                CC:DeferAfter("uiRefresh", 0.2, function()
                    CC:RefreshUIIfLoaded()
                end)
            else
                CC:Defer("bindingRefresh")
            end
        elseif event == "PLAYER_EQUIPMENT_CHANGED" then



            if CC.activeTab == "items" and CC.RefreshSpellGrid then
                CC:RefreshSpellGrid()
            end
        elseif event == "PLAYER_ENTERING_WORLD" then
            CC:ScheduleZoneSettle()
        elseif event == "GROUP_ROSTER_UPDATE" then



            if InCombatLockdown() then
                CC:Defer("bindingRefresh")
            else














                CC:DeferAfter("rosterSettle", 0.5, function()
                    CC:ReconcileClickCastFrames()
                    CC:ApplyBindings()
                end)
            end
        elseif event == "ARENA_PREP_OPPONENT_SPECIALIZATIONS" then

            CC:ResolveColdStartProfile("arena-prep")
        elseif event == "HOUSE_EDITOR_MODE_CHANGED" then


            CC:RequestBindingRepair("housing-mode")
        end
    end)










    self:ScheduleZoneSettle()
end




function CC:ScheduleZoneSettle()
    CC:DeferAfter("zoneSettle", 0.5, function()


                CC:RegisterAllFrames()

                if CC:AnyBindingNeedsBlizzardFrames() then
                    CC:RegisterBlizzardFrames()
                end

                CC:ApplyGlobalBindings()




                CC:RunBindingRepair("zone-in", true)






                CC:ResolveColdStartProfile("zone-in")













                CC:DeferAfter("zoneLoadoutCheck", 1, function()
                    CC:CheckLoadoutProfileSwitch()
                end)
            end)
end



















local DRAIN_ORDER = {


    "headerEnabled",
    "profileSwitch",
    "loadoutCheck",
    "register",
    "unregister",
    "fullRegistration",
    "reassert",
    "bindingRepair",
    "bindingRefresh",
    "blizzardRegister",
    "blizzardUnregister",
    "keyboardRefresh",
}




local function jobRegister(self, frame)
    self:RegisterFrame(frame)
end

local function jobUnregister(self, frame)
    self:UnregisterFrame(frame)
end

local function jobReassert(self, frame)
    if self.registeredFrames and self.registeredFrames[frame] then
        self:ApplyBindingsToFrameUnified(frame)
    end
end














local function forEachFrameSafe(self, frames, label, fn)
    for frame in pairs(frames) do
        local ok, err = pcall(fn, self, frame)
        if not ok then
            if DF:DebugActive("CLICK") then
                DF:DebugError("CLICK", "Deferred '%s' errored on one frame (the rest of the set still ran): %s",
                    label, tostring(err))
            end
        end
    end
end

local DEFERRED_JOBS = {




    headerEnabled = {
        kind = "value", policy = "last",
        run = function(self, state)
            if self.header then
                self.header:SetAttribute("dfClickCastEnabled", state == "on")
            end
        end,
    },
    profileSwitch = {
        kind = "value", policy = "last",
        run = function(self, profileName)
            if self:SetActiveProfile(profileName) then
                self:ApplyBindings()
                return true
            end
        end,
    },
    loadoutCheck = {
        kind = "flag",
        run = function(self)
            self:CheckLoadoutProfileSwitch()
            return true
        end,
    },
    register = {
        kind = "set",
        run = function(self, frames)
            forEachFrameSafe(self, frames, "register", jobRegister)
        end,
    },
    unregister = {
        kind = "set",
        run = function(self, frames)
            forEachFrameSafe(self, frames, "unregister", jobUnregister)
        end,
    },
    reassert = {





        kind = "set",
        run = function(self, frames)
            forEachFrameSafe(self, frames, "reassert", jobReassert)
        end,
    },
    fullRegistration = {
        kind = "flag",
        run = function(self) self:RegisterAllFrames() end,
    },
    bindingRepair = {


        kind = "value", policy = "first",






        run = function(self, reason) self:RunBindingRepair(reason, true) end,
    },
    bindingRefresh = {
        kind = "flag",
        run = function(self)
            self:ApplyBindings()
            return true
        end,
    },
    blizzardRegister = {
        kind = "flag",
        run = function(self) self:RegisterBlizzardFrames() end,
    },
    blizzardUnregister = {
        kind = "flag",
        run = function(self) self:UnregisterBlizzardFrames() end,
    },
    keyboardRefresh = {
        kind = "flag",
        run = function(self) self:RefreshKeyboardBindings() end,
    },
}



















local OPPOSED_JOBS = {
    register          = "unregister",
    unregister        = "register",
    blizzardRegister  = "blizzardUnregister",
    blizzardUnregister = "blizzardRegister",
}

function CC:Defer(job, payload)
    local def = DEFERRED_JOBS[job]
    if not def then
        if DF:DebugActive("CLICK") then
            DF:DebugError("CLICK", "Defer: unknown job '%s' — work dropped", tostring(job))
        end
        return false
    end

    self.deferred = self.deferred or {}



    local opposite = OPPOSED_JOBS[job]
    if opposite and self.deferred[opposite] ~= nil then
        local other = self.deferred[opposite]
        if type(other) == "table" then
            if payload ~= nil and other[payload] then
                other[payload] = nil
                DF:Debug("CLICK", "Defer: '%s' cancels queued '%s' for the same frame", job, opposite)
            end
        else
            self.deferred[opposite] = nil
            DF:Debug("CLICK", "Defer: '%s' cancels queued '%s'", job, opposite)
        end
    end

    if def.kind == "set" then
        local set = self.deferred[job]
        if type(set) ~= "table" then
            set = {}
            self.deferred[job] = set
        end
        if payload ~= nil then set[payload] = true end
    elseif def.kind == "value" then
        if def.policy == "first" and self.deferred[job] ~= nil then
            return true
        end
        self.deferred[job] = payload
    else
        self.deferred[job] = true
    end

    return true
end



function CC:DrainDeferred(onlyJob)
    if InCombatLockdown() then return end

    local queue = self.deferred
    if not queue then return end

    local needsUIRefresh = false
    local ran

    for _, job in ipairs(DRAIN_ORDER) do
        if not onlyJob or onlyJob == job then
            local payload = queue[job]
            if payload ~= nil then



                queue[job] = nil
                ran = ran and (ran .. "," .. job) or job





                local ok, wantsRefresh = pcall(DEFERRED_JOBS[job].run, self, payload)
                if not ok then
                    if DF:DebugActive("CLICK") then
                        DF:DebugError("CLICK", "Deferred job '%s' errored during drain: %s",
                            job, tostring(wantsRefresh))
                    end
                elseif wantsRefresh then
                    needsUIRefresh = true
                end
            end
        end
    end


    if ran then
        DF:Debug("CLICK", "DrainDeferred ran: %s", ran)
    end

    if next(queue) == nil then
        self.deferred = nil
    end


    if needsUIRefresh then
        self:DeferAfter("uiRefresh", 0.2, function()
            CC:RefreshUIIfLoaded()
        end)
    end
end



















function CC:RefreshUIIfLoaded()
    if self.RefreshClickCastingUI then
        self:RefreshClickCastingUI()
    end
end

function CC:DeferAfter(key, delay, fn)
    self.timers = self.timers or {}
    local existing = self.timers[key]
    if existing then existing:Cancel() end
    self.timers[key] = C_Timer.NewTimer(delay, function()
        if CC.timers then CC.timers[key] = nil end
        fn()
    end)
end





function CC:CombatGuard(job, payload)
    if not InCombatLockdown() then return false end




    self:Defer(job, payload)
    return true
end

function CC:OnCombatEnd()
    self:DrainDeferred()
end

function CC:OnSpecChanged()

    if not InCombatLockdown() then
        self:CheckLoadoutProfileSwitch()
        self:ApplyBindings()

        self:DeferAfter("uiRefresh", 0.3, function()
            CC:RefreshUIIfLoaded()
        end)
    else
        self:Defer("loadoutCheck")
        self:Defer("bindingRefresh")
    end
end








local initFrame = CreateFrame("Frame")
initFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
initFrame:SetScript("OnEvent", function(self, event, isInitialLogin, isReloadingUi)

    if isInitialLogin or isReloadingUi then
        CC:Initialize()
        self:UnregisterEvent("PLAYER_ENTERING_WORLD")
    end
end)


