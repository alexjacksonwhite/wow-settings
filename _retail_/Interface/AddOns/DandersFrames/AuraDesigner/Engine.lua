local addonName, DF = ...










local wipe = table.wipe



local C_Spell = C_Spell
local C_Timer = C_Timer
local issecretvalue = issecretvalue



DF.AuraDesigner = DF.AuraDesigner or {}

local Engine = {}
DF.AuraDesigner.Engine = Engine

local Adapter
local SoundEngine





function Engine:ResolveSpec(adDB)
    if adDB.spec == "auto" then
        if not Adapter then
            Adapter = DF.AuraDesigner.Adapter
        end
        if not Adapter then return nil end
        return Adapter:GetPlayerSpec()
    end
    return adDB.spec
end






function Engine:ClearFrame(frame)

    if DF.AuraDesigner.Factory then
        DF.AuraDesigner.Factory:ClearFrame(frame)
    end

    if not SoundEngine then
        SoundEngine = DF.AuraDesigner.SoundEngine
    end
    if SoundEngine then
        SoundEngine:StopAll()
    end

    if frame.dfAD_activeInstanceIDs then
        wipe(frame.dfAD_activeInstanceIDs)
    end
end







function Engine:ForceRefreshAllFrames()
    local Factory = DF.AuraDesigner and DF.AuraDesigner.Factory
    local function TryUpdate(frame)
        if not frame then return end
        if DF:IsAuraDesignerEnabled(frame) then





            if DF._profileSweepPending == GetTime() and frame.unit then return end
            if frame:IsVisible() and Factory and DF.UseFactoryForAD
                and DF:UseFactoryForAD(frame, DF:GetFrameDB(frame)) then
                Factory:SyncFrame(frame)
            end
        else



            Engine:ClearFrame(frame)
        end
    end

    if DF.IteratePartyFrames then
        DF:IteratePartyFrames(TryUpdate)
    end
    if DF.IterateRaidFrames then
        DF:IterateRaidFrames(TryUpdate)
    end



    if DF.IteratePinnedFrames then
        DF.IteratePinnedFrames(TryUpdate)
    end





    for f in pairs(DF.StandaloneFrames or {}) do
        if not f.dfPreview and (f.dfADFactory or DF:IsAuraDesignerEnabled(f)) then TryUpdate(f) end
    end




    if DF.InvalidateAuraLayout then
        DF:InvalidateAuraLayout()
    end


    if (DF.testMode or DF.raidTestMode) and DF.UpdateAllTestAuraDesigner then
        DF:UpdateAllTestAuraDesigner()







    end
end


















local PI_SPELL_ID = 10060

local pihGateOpen = true





local pihManual = nil




local pihCombatOnly = false
local pihShouldShow




local pihGateEnabled = true




local pihSoundCfg = nil












local PIH_MODES = { "party", "raid" }











local function pihHasHelper(adDB)
    if type(adDB) ~= "table" then return false end
    for _, auraCfg in pairs(adDB.otherAuras or {}) do
        if type(auraCfg) == "table" then
            for _, v in pairs(auraCfg) do
                if type(v) == "table" and v.pihSignal then return true end
            end
            for _, inst in ipairs(auraCfg.indicators or {}) do
                if type(inst) == "table" and inst.pihSignal then return true end
            end
        end
    end
    for _, g in ipairs(adDB.otherLayoutGroups or {}) do
        if type(g) == "table" and g.pihSignal then return true end
    end
    return false
end
































local function pihHasStrayMarks(adDB)
    if type(adDB) ~= "table" or type(adDB.layoutGroups) ~= "table" then return false end
    for _, specGroups in pairs(adDB.layoutGroups) do
        if type(specGroups) == "table" then
            for _, g in pairs(specGroups) do
                if type(g) == "table" and g.pihSignal then return true end
            end
        end
    end
    return false
end

local pihStrayChecked = false
local function pihRepairStrayMarks()
    if pihStrayChecked then return end
    pihStrayChecked = true
    if not DF.GetModeAuraDesigner then return end
    local found = false
    for _, mode in ipairs(PIH_MODES) do
        if pihHasStrayMarks(DF:GetModeAuraDesigner(mode)) then found = true break end
    end
    if not found then return end
    DF:DebugWarn("AURADESIGNER",
        "PIH: stray marked layout group(s) in the spec store -- loading the options addon to sweep")
    if not (DF.EnsureOptionsLoaded and DF:EnsureOptionsLoaded()) then return end
    local sweep = DF.AuraDesigner and DF.AuraDesigner._priv and DF.AuraDesigner._priv.PIH_Sweep
    if type(sweep) == "function" then pcall(sweep) end
end

local function pihSettings()
    if not DF.GetModeAuraDesigner then return nil end
    for _, mode in ipairs(PIH_MODES) do
        local adDB = DF:GetModeAuraDesigner(mode)
        local s = adDB and adDB.pihelper
        if s and pihHasHelper(adDB) then return s end
    end
    return nil
end













local function pihResolvedMap()
    local R = DF.FilterRegistry
    if not (R and R.ResolveSelection) then return nil end
    local s = pihSettings()
    local id = s and s.cooldownFilterID
    if not (id and R.GetCustomFilter and R:GetCustomFilter(id)) then return nil end
    local res = R:ResolveSelection({ customs = { [id] = true } })
    return (res and res.kind == "include") and res.map or nil
end









local pihLastArmCount, pihLastArmFrames, pihLastArmAt = 0, 0, nil

local function pihSoundsArmed(armed)
    local Factory = DF.AuraDesigner and DF.AuraDesigner.Factory
    if not (Factory and Factory.SetHelperSoundsArmed) then return 0 end
    if armed and not pihSoundCfg then armed = false end
    local map = armed and pihResolvedMap() or nil
    local n, frames = 0, 0
    local function visit(frame)
        if frame and DF:IsAuraDesignerEnabled(frame) then
            frames = frames + 1
            local got = Factory:SetHelperSoundsArmed(frame, armed, map, pihSoundCfg)
            n = n + (got or 0)
        end
    end
    if DF.IteratePartyFrames  then DF:IteratePartyFrames(visit)  end
    if DF.IterateRaidFrames   then DF:IterateRaidFrames(visit)   end
    if DF.IteratePinnedFrames then DF.IteratePinnedFrames(visit) end
    pihLastArmCount, pihLastArmFrames = n, frames
    pihLastArmAt = date and date("%H:%M:%S") or "?"
    return n
end




































local function pihReadCharges(spellID)
    if not (C_Spell and C_Spell.GetSpellCharges) then return nil end
    local c = C_Spell.GetSpellCharges(spellID)
    if not c then return nil end
    local cur = c.currentCharges

    if issecretvalue and issecretvalue(cur) then return nil end
    if type(cur) ~= "number" then return nil end
    return cur
end

local function pihReadReady()
    local info = C_Spell and C_Spell.GetSpellCooldown and C_Spell.GetSpellCooldown(PI_SPELL_ID)
    if not info then return true end
    if info.isActive ~= true then return true end

    local gcd = info.isOnGCD
    local sealed = issecretvalue and issecretvalue(gcd)





    if not sealed and gcd ~= nil then

        return gcd == true
    end


    local charges = pihReadCharges(PI_SPELL_ID)
    if charges ~= nil then return charges >= 1 end



    return false
end

local pihReadyTicker

local function pihStopTicker()
    if pihReadyTicker then pihReadyTicker:Cancel(); pihReadyTicker = nil end
end













local pihEnabled = true

local function pihSet(dark)
    pihGateOpen = not dark
    local n, deferred, hSkip = 0, 0, 0
    if DF.AuraContainer and DF.AuraContainer.SetHelperGate then
        n, deferred, hSkip = DF.AuraContainer.SetHelperGate(dark)
        deferred, hSkip = deferred or 0, hSkip or 0
    end













    if DF.DebugActive and DF:DebugActive("AURADESIGNER") then
        local AC = DF.AuraContainer
        local tot, dk, pend, parked = 0, 0, 0, 0
        if AC and AC.GetHelperSlotStatus then tot, dk, pend, parked = AC.GetHelperSlotStatus() end
        local hTot, hLive, hDark = 0, 0, 0
        if AC and AC.GetHelperHandleStatus then hTot, hLive, hDark = AC.GetHelperHandleStatus() end
        local allow = AC and AC.GetHelperAllowedPlayers and AC.GetHelperAllowedPlayers()
        local nAllow = 0
        if allow then for _ in pairs(allow) do nAllow = nAllow + 1 end end
        DF:Debug("AURADESIGNER",
            "PIH gate -> %s | pushed=%d deferred=%d handlesSkipped=%d"
            .. " | groups %d tot/%d live/%d dark | slots %d tot/%d dark/%d pending/%d parked"
            .. " | enabled=%s gateEnabled=%s combatOnly=%s inCombat=%s manual=%s | players=%s",
            dark and "DARK" or "OPEN", n, deferred, hSkip,
            hTot, hLive, hDark, tot, dk, pend, parked,
            tostring(pihEnabled), tostring(pihGateEnabled), tostring(pihCombatOnly),
            tostring(DF.playerInCombat), tostring(pihManual),
            allow and tostring(nAllow) or "everyone")
    end


    pihSoundsArmed(not dark)

    if dark then






        if not pihReadyTicker and pihManual == nil and pihEnabled
            and C_Timer and C_Timer.NewTicker then
            pihReadyTicker = C_Timer.NewTicker(0.5, function()

                if pihManual ~= nil then return end

                if not pihEnabled then return end


                if pihShouldShow() then
                    pihStopTicker()
                    if not pihGateOpen then pihSet(false) end
                end
            end)
        end
    else
        pihStopTicker()
    end
    return n
end










pihGateEnabled = true


















function pihShouldShow(inCombat)
    if inCombat == nil then inCombat = DF.playerInCombat and true or false end
    if pihCombatOnly and not inCombat then return false end
    if not pihGateEnabled then return true end
    return pihReadReady()
end


function Engine:PIH_SetCombatOnly(on)
    pihCombatOnly = on and true or false
    if not pihEnabled then return pihCombatOnly end
    pihManual = nil
    pihSet(not pihShouldShow())
    return pihCombatOnly
end






function Engine:PIH_SetEnabled(on)
    pihEnabled = on and true or false


    pihManual = nil
    if not pihEnabled then
        pihSet(true)
    elseif not pihGateEnabled then
        pihSet(false)
    else
        pihSet(not pihShouldShow())
    end
    return pihEnabled
end

function Engine:PIH_SetGateEnabled(on)
    pihGateEnabled = on and true or false



    if not pihEnabled then return pihGateEnabled end


    if not pihGateEnabled then
        pihManual = nil
        pihSet(not pihShouldShow())
    else



        pihManual = nil
        pihSet(not pihShouldShow())
    end
    return pihGateEnabled
end








function Engine:PIH_SetSound(lsmKey)
    pihSoundCfg = (type(lsmKey) == "string" and lsmKey ~= "") and { soundLSMKey = lsmKey } or nil



    return pihSoundsArmed(pihGateOpen and pihSoundCfg ~= nil)
end













local pihSyncWatcher

























local function pihIsPriest()
    local _, class = UnitClass("player")
    return class == "PRIEST"
end
Engine.PIH_IsPriest = pihIsPriest

function Engine:PIH_ApplySaved()
    if not pihIsPriest() then
        if DF.AuraContainer then
            if DF.AuraContainer.SetHelperExcludedRoles then
                DF.AuraContainer.SetHelperExcludedRoles(nil)
            end
            if DF.AuraContainer.SetHelperAllowedPlayers then
                DF.AuraContainer.SetHelperAllowedPlayers(nil)
            end
        end


        Engine:PIH_SetSound(nil)
        Engine:PIH_SetEnabled(false)
        if pihSyncWatcher then pihSyncWatcher() end
        return false
    end
    local s = pihSettings()
    if not s then
        if DF.AuraContainer and DF.AuraContainer.SetHelperExcludedRoles then
            DF.AuraContainer.SetHelperExcludedRoles(nil)
        end





        if DF.AuraContainer and DF.AuraContainer.SetHelperAllowedPlayers then
            DF.AuraContainer.SetHelperAllowedPlayers(nil)
        end
        pihManual = nil
        pihGateEnabled = true
        pihCombatOnly = false
        pihEnabled = true
        Engine:PIH_SetSound(nil)
        pihSet(false)
        if pihSyncWatcher then pihSyncWatcher() end
        return false
    end

    if DF.AuraContainer and DF.AuraContainer.SetHelperExcludedRoles then
        local any = false
        for _ in pairs(s.roles or {}) do any = true break end
        DF.AuraContainer.SetHelperExcludedRoles(any and s.roles or nil)
    end












    if DF.AuraContainer and DF.AuraContainer.SetHelperAllowedPlayers then
        local map
        if s.playersOn ~= false then
            for _, fullName in ipairs(s.players or {}) do
                if type(fullName) == "string" and fullName ~= "" then
                    map = map or {}
                    map[fullName] = true
                end
            end
        end
        DF.AuraContainer.SetHelperAllowedPlayers(map)
    end



    pihCombatOnly = s.combatOnly == true
    Engine:PIH_SetGateEnabled(s.gateEnabled ~= false)





    Engine:PIH_SetEnabled(s.enabled ~= false)


    Engine:PIH_SetSound(s.soundOn and s.soundLSMKey or nil)
    if pihSyncWatcher then pihSyncWatcher() end
    return true
end



function Engine:PIH_SyncWatcher() if pihSyncWatcher then pihSyncWatcher() end end












local pihWatcher = CreateFrame("Frame")
pihWatcher:RegisterEvent("PLAYER_ENTERING_WORLD")
























local PIH_WATCH_EVENTS = { "SPELL_UPDATE_COOLDOWN", "SPELL_UPDATE_CHARGES",
                           "UNIT_SPELLCAST_SUCCEEDED", "GROUP_ROSTER_UPDATE",
                           "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED" }
local pihWatching = false
pihSyncWatcher = function()




    local want = pihIsPriest() and pihSettings() ~= nil



    if DF.AuraContainer and DF.AuraContainer.SetHelperGateActive then
        DF.AuraContainer.SetHelperGateActive(want)
    end
    if want == pihWatching then return end
    pihWatching = want
    for _, ev in ipairs(PIH_WATCH_EVENTS) do
        if not want then
            pihWatcher:UnregisterEvent(ev)
        elseif ev == "UNIT_SPELLCAST_SUCCEEDED" and pihWatcher.RegisterUnitEvent then
            pihWatcher:RegisterUnitEvent(ev, "player")
        else
            pihWatcher:RegisterEvent(ev)
        end
    end
end

local pihRosterPending = false
pihWatcher:SetScript("OnEvent", function(_, event, unit, _, spellID)
    if event == "GROUP_ROSTER_UPDATE" then



        if pihSoundCfg and not pihRosterPending and C_Timer and C_Timer.After then
            pihRosterPending = true
            C_Timer.After(0.5, function()
                pihRosterPending = false
                pihSoundsArmed(pihGateOpen)
            end)
        end
        return
    end







    if event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_REGEN_ENABLED" then
        if not pihCombatOnly then return end
        if not pihEnabled or pihManual ~= nil then return end
        local want = pihShouldShow(event == "PLAYER_REGEN_DISABLED")
        if want ~= pihGateOpen then
            local n = pihSet(not want)
            DF:Debug("AURADESIGNER", "PIH gate -> %s on combat %s (%d container%s)",
                want and "OPEN" or "DARK",
                event == "PLAYER_REGEN_DISABLED" and "start" or "end",
                n, n == 1 and "" or "s")
        end
        return
    end

    if event ~= "PLAYER_ENTERING_WORLD" then
        if not pihEnabled then return end
        if not pihGateEnabled then return end
        if pihManual ~= nil then return end
    end

    if event == "UNIT_SPELLCAST_SUCCEEDED" then

        if unit ~= "player" or spellID ~= PI_SPELL_ID then return end
        if not pihGateOpen then return end
        local n = pihSet(true)
        DF:Debug("AURADESIGNER", "PIH gate -> DARK on cast (%d container%s)", n, n == 1 and "" or "s")
        return
    end

    if event == "PLAYER_ENTERING_WORLD" then


        pihRepairStrayMarks()
        Engine:PIH_ApplySaved()






        if not pihEnabled or pihManual ~= nil then return end




        local want = pihShouldShow()
        if want ~= pihGateOpen then pihSet(not want) end
        return
    end










    if pihGateOpen then return end


    if not pihShouldShow() then return end
    local n = pihSet(false)
    DF:Debug("AURADESIGNER", "PIH gate -> OPEN, cooldown cleared (%d container%s)",
        n, n == 1 and "" or "s")
end)
















DF:RegisterDebugSlash("DFPI", "Power Infusion Helper: force the gate open or dark, or show its state", false, "/dfpi")
SlashCmdList["DFPI"] = function(msg)
    msg = (msg or ""):gsub("^%s+", ""):gsub("%s+$", ""):lower()

    if msg == "off" or msg == "dark" then
        pihManual = false
        DF:Out("PI Helper", "gate DARK (held by hand)")
            :Field("containers re-pushed", pihSet(true))
            :Line("watcher suspended -- \"/df debug pi auto\" hands it back", "neutral")
        return
    end

    if msg == "on" or msg == "open" then
        pihManual = true
        DF:Out("PI Helper", "gate OPEN (held by hand)")
            :Field("containers re-pushed", pihSet(false))
            :Line("watcher suspended -- \"/df debug pi auto\" hands it back", "neutral")
        return
    end

    if msg == "auto" then
        pihManual = nil
        local ready = pihReadReady()
        DF:Out("PI Helper", "watcher resumed")
            :Field("gate", ready and "OPEN" or "DARK")
            :Field("containers re-pushed", pihSet(not ready))
        return
    end






    local dark = false
    if DF.AuraContainer and DF.AuraContainer.GetHelperGate then
        dark = DF.AuraContainer.GetHelperGate()
    end
    local out = DF:Out("PI Helper", "status")
    out:Field("gate intends", pihGateOpen and "OPEN" or "DARK")
        :Field("chokepoint says", dark and "DARK" or "OPEN",
               dark == (not pihGateOpen) and "good" or "bad")
        :Field("gate enabled", tostring(pihGateEnabled))
        :Field("gate spell", ("%d (%s)"):format(PI_SPELL_ID,
               tostring((C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(PI_SPELL_ID)) or "?")))
        :Field("gate spell ready", tostring(pihReadReady()))
        :Field("driven by", pihManual ~= nil and "HAND (watcher suspended)" or "watcher")
        :Field("sound", pihSoundCfg and (pihSoundCfg.soundLSMKey or "custom") or "silent (none chosen)")






        :Field("sound resolves to", (function()
            if not pihSoundCfg then return "n/a" end
            local p = DF.GetSoundPath and DF:GetSoundPath(pihSoundCfg.soundLSMKey)
            return tostring(p or pihSoundCfg.soundFile or "NOTHING -- will not play")
        end)(), (function()
            if not pihSoundCfg then return "neutral" end
            local p = DF.GetSoundPath and DF:GetSoundPath(pihSoundCfg.soundLSMKey)
            return (p or pihSoundCfg.soundFile) and "good" or "bad"
        end)())
        :Field("roles excluded", (function()
            local r = DF.AuraContainer and DF.AuraContainer.GetHelperExcludedRoles
                and DF.AuraContainer.GetHelperExcludedRoles()
            if not r then return "nobody" end
            local t = {}; for k in pairs(r) do t[#t + 1] = k end; table.sort(t)
            return table.concat(t, ", ")
        end)())



        :Field("players watched", (function()
            local AC = DF.AuraContainer
            local m = AC and AC.GetHelperAllowedPlayers and AC.GetHelperAllowedPlayers()
            if not m then return "everyone (no list)" end
            local t = {}; for k in pairs(m) do t[#t + 1] = k end; table.sort(t)
            return ("%d: %s"):format(#t, table.concat(t, ", "))
        end)())
        :Field("watching events", pihWatching and "yes" or "no (no helper installed)")



        :Field("sound registrations", ("%d over %d frame%s%s"):format(
            pihLastArmCount, pihLastArmFrames, pihLastArmFrames == 1 and "" or "s",
            pihLastArmAt and (" (last armed " .. pihLastArmAt .. ")") or ""),



            (pihSoundCfg and pihGateOpen and pihLastArmCount == 0
             and GetNumGroupMembers and GetNumGroupMembers() > 1) and "bad" or "neutral")












        :Field("helper slots", (function()
            local AC = DF.AuraContainer
            if not (AC and AC.GetHelperSlotStatus) then return "n/a" end
            local total, dark, pending, parked = AC.GetHelperSlotStatus()
            if total == 0 then return "none (no placed helper effect)" end
            return ("%d total, %d would go dark, %d push deferred, %d parked")
                :format(total, dark, pending, parked)
        end)(), (function()
            local AC = DF.AuraContainer
            if not (AC and AC.GetHelperSlotStatus) then return "neutral" end
            local _, _, pending = AC.GetHelperSlotStatus()


            return (pending > 0 and pihGateOpen) and "bad" or "neutral"
        end)())
        :Field("gated containers live", (function()
            local AC = DF.AuraContainer
            local n = 0
            for h in pairs((AC and AC._handles) or {}) do
                if h.config and h.config.dfGate then n = n + 1 end
            end
            for h in pairs((AC and AC._slotHandles) or {}) do
                if h.config and h.config.dfGate then n = n + 1 end
            end
            return n
        end)())




    local out2 = out
    if DF.testMode or DF.raidTestMode then


        out2 = out2:Line("test mode is ON: gate changes do not redraw test previews", "neutral")
    end
    out2:Hints("/df debug pi off", "/df debug pi on", "/df debug pi auto")
end
