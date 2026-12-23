local addonName, DF = ...


local CC = DF.ClickCast
local L = DF.L


local GetCombatCondition = function(b) return CC.GetCombatCondition(b) end
local BuildModifierPrefix = function(m) return CC.BuildModifierPrefix(m) end
local GetButtonNumber = function(b) return CC.GetButtonNumber(b) end














local function AddCombatConditional(frame, typeAttr, realType, combatCond)
    local macro = "[" .. combatCond .. "] " .. realType .. ";"
    RegisterAttributeDriver(frame, typeAttr, macro)
    frame.dfAttrDriverList = frame.dfAttrDriverList or {}
    table.insert(frame.dfAttrDriverList, typeAttr)
end

















local proxyCount = 0
function CC:EnsureClickProxy(frame)


    DF:InstallUnitMenuClassifierFix()
    if frame.dfClickProxy then return frame.dfClickProxy end


    if InCombatLockdown() then return nil end


    proxyCount = proxyCount + 1
    local proxy = CreateFrame("Button", "DFClickProxy" .. proxyCount, frame, "SecureActionButtonTemplate")
    proxy:EnableMouse(false)
    proxy:RegisterForClicks("AnyUp")
    proxy:SetAttribute("useparent-unit", true)
    proxy:SetAttribute("useOnKeyDown", false)
    frame.dfClickProxy = proxy
    return proxy
end













local CLICK_DELEGATE_BROKEN = DF.IS_MODERN_ENGINE

local CLICK_BUTTON_NAME = { ["1"] = "LeftButton", ["2"] = "RightButton",
                            ["3"] = "MiddleButton", ["4"] = "Button4", ["5"] = "Button5" }


local function ProxyClickButtonFor(typeAttr)
    local suffix = typeAttr:match("type(.+)$")
    if not suffix then return "LeftButton" end
    local virtual = suffix:match("^%-(.+)$")
    if virtual then return virtual end
    return CLICK_BUTTON_NAME[suffix] or "LeftButton"
end







function CC:RouteProxyAction(frame, typeAttr, clickbuttonAttr, realAction, combatCond)
    local proxy = self:EnsureClickProxy(frame)
    if not proxy then






        frame:SetAttribute(typeAttr, realAction)
        frame.dfWrittenAttrs = frame.dfWrittenAttrs or {}
        frame.dfWrittenAttrs[typeAttr] = "type"
        if combatCond then AddCombatConditional(frame, typeAttr, realAction, combatCond) end
        return
    end
    local macrotextAttr
    if CLICK_DELEGATE_BROKEN then




        macrotextAttr = typeAttr:gsub("type", "macrotext", 1)
        frame:SetAttribute(typeAttr, "macro")
        frame:SetAttribute(macrotextAttr, "/click " .. proxy:GetName() .. " " .. ProxyClickButtonFor(typeAttr))
    else
        frame:SetAttribute(typeAttr, "click")
        frame:SetAttribute(clickbuttonAttr, proxy)
    end
    if combatCond then


        AddCombatConditional(proxy, typeAttr, realAction, combatCond)
    else
        proxy:SetAttribute(typeAttr, realAction)
    end
    frame.dfProxyRoutes = frame.dfProxyRoutes or {}
    frame.dfProxyRoutes[#frame.dfProxyRoutes + 1] = { typeAttr = typeAttr, clickbuttonAttr = clickbuttonAttr, macrotextAttr = macrotextAttr }
end



function CC:ClearClickProxyRoutes(frame)
    if frame.dfProxyRoutes then
        for _, r in ipairs(frame.dfProxyRoutes) do
            frame:SetAttribute(r.typeAttr, "")
            frame:SetAttribute(r.clickbuttonAttr, nil)
            if r.macrotextAttr then frame:SetAttribute(r.macrotextAttr, nil) end
            if frame.dfClickProxy then
                frame.dfClickProxy:SetAttribute(r.typeAttr, "")
            end
        end
        frame.dfProxyRoutes = nil
    end
    if frame.dfClickProxy and frame.dfClickProxy.dfAttrDriverList then
        for _, attr in ipairs(frame.dfClickProxy.dfAttrDriverList) do
            UnregisterAttributeDriver(frame.dfClickProxy, attr)
        end
        frame.dfClickProxy.dfAttrDriverList = nil
    end
end





local function IsSpellKnownByName(spellName, spellId)
    if not spellName then return false end

    local bookType = Enum.SpellBookSpellBank.Player




    if spellId and C_Spell.GetOverrideSpell then
        local overrideId = C_Spell.GetOverrideSpell(spellId)
        if overrideId then
            if C_SpellBook and C_SpellBook.IsSpellInSpellBook then
                if C_SpellBook.IsSpellInSpellBook(overrideId, bookType, true) then
                    return true
                end
            end
        end
    end


    local spellInfo = C_Spell.GetSpellInfo(spellName)
    if not spellInfo then return false end

    local resolvedId = spellInfo.spellID
    if not resolvedId then return false end



    if C_SpellBook and C_SpellBook.IsSpellInSpellBook then
        return C_SpellBook.IsSpellInSpellBook(resolvedId, bookType, true)
    end


    if C_SpellBook and C_SpellBook.IsSpellKnownOrInSpellBook then
        return C_SpellBook.IsSpellKnownOrInSpellBook(resolvedId, bookType, true)
    end

    return false
end




local function GetSpellDisplayInfo(baseSpellId, baseSpellName)
    local displayName = baseSpellName
    local displayIcon = nil
    local displaySpellId = baseSpellId
    

    if baseSpellId and C_Spell.GetOverrideSpell then
        local overrideId = C_Spell.GetOverrideSpell(baseSpellId)
        if overrideId and overrideId ~= baseSpellId then
            displaySpellId = overrideId
            local overrideInfo = C_Spell.GetSpellInfo(overrideId)
            if overrideInfo then
                displayName = overrideInfo.name or displayName
                displayIcon = overrideInfo.iconID
            end
        end
    end
    

    if not displayIcon then
        if baseSpellId then
            local spellInfo = C_Spell.GetSpellInfo(baseSpellId)
            if spellInfo then
                displayIcon = spellInfo.iconID
                if not displayName then
                    displayName = spellInfo.name
                end
            end
        elseif baseSpellName then
            displayIcon = C_Spell.GetSpellTexture(baseSpellName)
        end
    end
    
    return displayName, displayIcon, displaySpellId
end


CC.GetSpellDisplayInfo = GetSpellDisplayInfo





function CC:GetBindingDisplayIcon(binding)
    local QM = "Interface\\Icons\\INV_Misc_QuestionMark"
    if binding.actionType == "target" then
        return "Interface\\CURSOR\\Crosshairs"
    elseif binding.actionType == "menu" then
        return "Interface\\Buttons\\UI-GuildButton-OfficerNote-Up"
    elseif binding.actionType == "focus" then
        return "Interface\\Icons\\Ability_Hunter_MasterMarksman"
    elseif binding.actionType == "assist" then
        return "Interface\\Icons\\Ability_Hunter_SniperShot"
    elseif binding.actionType == CC.ACTION_TYPES.ITEM then
        if binding.itemType == "slot" and binding.itemSlot then
            local itemInfo = CC:GetSlotItemInfo(binding.itemSlot)
            if itemInfo and itemInfo.icon then
                return itemInfo.icon
            end
            for _, slotData in ipairs(CC.EQUIPMENT_SLOTS) do
                if slotData.slot == binding.itemSlot then
                    return slotData.icon
                end
            end
            return QM
        elseif binding.itemId then
            local itemInfo = CC:GetItemInfoById(binding.itemId)
            return (itemInfo and itemInfo.icon) or QM
        end
        return QM
    elseif binding.actionType == "macro" and binding.macroId then
        local macro = CC:GetMacroById(binding.macroId)
        if macro then

            local autoIcon = CC:GetIconFromMacroBody(macro.body)
            if autoIcon then
                return autoIcon
            elseif macro.icon and type(macro.icon) == "number" and macro.icon > 0 then
                return macro.icon
            end
        end
        return QM
    elseif binding.spellId or binding.spellName then


        local _, displayIcon = GetSpellDisplayInfo(binding.spellId, binding.spellName)
        return displayIcon or QM
    end
    return QM
end


function CC:ShouldBindingLoad(binding)











    return binding.enabled ~= false
end




local MODIFIER_COMBOS = {
    "alt-", "ctrl-", "shift-", "meta-",
    "alt-ctrl-", "alt-shift-", "alt-meta-", "ctrl-shift-", "ctrl-meta-", "shift-meta-",
    "alt-ctrl-shift-", "alt-ctrl-meta-", "alt-shift-meta-", "ctrl-shift-meta-",
    "alt-ctrl-shift-meta-",
}













function CC:ClearBindingsFromFrame(frame, preserveSnippet, quiet)
    if not frame then return end


    if InCombatLockdown() then return end


    local isCurrentlyHovered = (self.currentHoveredFrame == frame) or (frame.IsMouseOver and frame:IsMouseOver())


    local frameName = frame:GetName() or "unnamed"
    if isCurrentlyHovered then
        DF:DebugWarn("CLICK", "ClearBindings on HOVERED frame %s (preserving snippet/overrides)", frameName)
    elseif not quiet then
        DF:Debug("CLICK", "ClearBindings %s", frameName)
    end



    if not isCurrentlyHovered and not preserveSnippet then
        frame:SetAttribute("dfBindingSnippet", "")
    end
    


    if frame.ClearBindings and not isCurrentlyHovered then
        pcall(function() frame:ClearBindings() end)
    end
    







    if frame.dfWrittenAttrs then
        for attr, kind in pairs(frame.dfWrittenAttrs) do
            if kind == "type" then
                frame:SetAttribute(attr, "")
            else
                frame:SetAttribute(attr, nil)
            end
        end
        frame.dfWrittenAttrs = nil
    end


    if frame.dfAttrDriverList then
        for _, attr in ipairs(frame.dfAttrDriverList) do
            UnregisterAttributeDriver(frame, attr)
        end
        frame.dfAttrDriverList = nil
    end


    self:ClearClickProxyRoutes(frame)


    if not isCurrentlyHovered then
        pcall(function() ClearOverrideBindings(frame) end)
    end
end








function CC:ScrubAllClickAttributes(frame)
    if not frame or InCombatLockdown() then return end
    local combos = { "" }
    for _, m in ipairs(MODIFIER_COMBOS) do combos[#combos + 1] = m end
    for _, mod in ipairs(combos) do
        for btn = 1, 5 do
            frame:SetAttribute(mod .. "type" .. btn, nil)
            frame:SetAttribute(mod .. "spell" .. btn, nil)
            frame:SetAttribute(mod .. "macro" .. btn, nil)
            frame:SetAttribute(mod .. "macrotext" .. btn, nil)
            frame:SetAttribute(mod .. "unit" .. btn, nil)
            frame:SetAttribute(mod .. "clickbutton" .. btn, nil)
        end
    end







    if frame.dfWrittenAttrs then
        for attr in pairs(frame.dfWrittenAttrs) do
            frame:SetAttribute(attr, nil)
        end
    end
    frame.dfWrittenAttrs = nil


    frame:SetAttribute("dfBindingSnippet", "")
    if frame.dfAttrDriverList then
        for _, attr in ipairs(frame.dfAttrDriverList) do
            UnregisterAttributeDriver(frame, attr)
        end
        frame.dfAttrDriverList = nil
    end
    self:ClearClickProxyRoutes(frame)
    pcall(ClearOverrideBindings, frame)
end


function CC:RestoreBlizzardDefaults(frame)
    if not frame then return end


    if InCombatLockdown() then return end
    

    self:ClearClickProxyRoutes(frame)




    if frame.dfWrittenAttrs then



        for attr in pairs(frame.dfWrittenAttrs) do
            frame:SetAttribute(attr, nil)
        end
        frame.dfWrittenAttrs = nil
    end





    if frame.dfAttrDriverList then
        for _, attr in ipairs(frame.dfAttrDriverList) do
            UnregisterAttributeDriver(frame, attr)
        end
        frame.dfAttrDriverList = nil
    end


    ClearOverrideBindings(frame)









    if frame.IsMouseOver and frame:IsMouseOver() and CC.header then
        pcall(ClearOverrideBindings, CC.header)
        if CC.header.Execute then
            pcall(function()
                CC.header:Execute([[ mouseoverbutton = nil mouseovername = nil ]])
            end)
        end
        frame:SetAttribute("dfBindingsActive", nil)
        frame:SetAttribute("dfIsSecureMouseover", nil)
    end

    frame:SetAttribute("dfBindingSnippet", "")
    









    for _, mod in ipairs(CC.BLIZZARD_SUPPRESSED_MODIFIERS) do
        frame:SetAttribute(mod .. "type1", nil)
        frame:SetAttribute(mod .. "type2", nil)
    end









    local orig = frame.dfOriginalClickBindings
    if type(orig) == "table" then
        frame:SetAttribute("type1", orig.type1)
        frame:SetAttribute("type2", orig.type2)
        frame:SetAttribute("*type1", orig.starType1)
        frame:SetAttribute("*type2", orig.starType2)


        frame:SetAttribute("unit1", orig.unit1)
        frame:SetAttribute("unit2", orig.unit2)
    else

        frame:SetAttribute("type1", "target")
        frame:SetAttribute("type2", "togglemenu")
    end




    if frame.EnableMouseWheel and frame.dfOriginalMouseWheel ~= nil then
        frame:EnableMouseWheel(frame.dfOriginalMouseWheel)
    end


    if frame.RegisterForClicks then
        frame:RegisterForClicks("AnyUp")
    end
end



function CC:ShouldBindingApplyToFrame(binding, frame)
    if not binding or not frame then return false end
    return self:BindingScopeOn(binding, self:GetFrameScope(frame))
end















function CC:BindingScopeOn(binding, scope)
    local frames = binding and binding.frames
    if type(frames) ~= "table" then return true end
    if scope == "other" then return frames.otherFrames == true end
    local scopes = frames.scopes
    if type(scopes) == "table" then
        local v = scopes[scope]
        if type(v) == "boolean" then return v end
    end
    return frames.dandersFrames == true
end



function CC:BindingOnAnyFrame(binding)
    if self:BindingScopeOn(binding, "other") then return true end
    for _, scope in ipairs(self.FRAME_SCOPES) do
        if self:BindingScopeOn(binding, scope) then return true end
    end
    return false
end




function CC:NormalizeBindingScopes(binding)
    if type(binding) ~= "table" then return end
    local resolved = {}
    local any = false
    for _, scope in ipairs(self.FRAME_SCOPES) do
        local on = self:BindingScopeOn(binding, scope)
        resolved[scope] = on
        any = any or on
    end
    local other = self:BindingScopeOn(binding, "other")
    binding.frames = { dandersFrames = any, otherFrames = other, scopes = resolved }
end










function CC:GetFrameScope(frame)
    if not frame or frame.dfIsDandersFrame ~= true then return "other" end
    local ufUnit = frame.dfUFUnit
    if type(ufUnit) == "string" then return ufUnit end
    return frame.isRaidFrame and "raid" or "party"
end





function CC:GetMacroMapForScope(scope)
    if not self.unifiedMacroMap then
        self.unifiedMacroMap = self:BuildUnifiedMacroMap()
    end
    if self.scopeMapsFor ~= self.unifiedMacroMap then
        self.scopeMacroMaps = {}
        self.scopeMapsFor = self.unifiedMacroMap
    end
    local map = self.scopeMacroMaps[scope]
    if not map then
        map = self:BuildUnifiedMacroMap(scope)
        self.scopeMacroMaps[scope] = map
    end
    return map
end

function CC:GetMacroMapForFrame(frame)
    return self:GetMacroMapForScope(self:GetFrameScope(frame))
end



function CC:RefreshFrameScope(frame)
    if not (frame and self.registeredFrames and self.registeredFrames[frame]) then return end
    if not (self.db and self.db.enabled) then return end
    if InCombatLockdown() then
        self:Defer("bindingRefresh")
        return
    end
    self:ApplyBindingsToFrameUnified(frame)
    self:UpdateFrameBindingAttributes(frame)
end






function CC:ApplyBindings()




    if DF:MemTestDisabled("enableClickCastApplyBindings") then return end
    if InCombatLockdown() then
        self:Defer("bindingRefresh")
        return
    end


    if self.batchBindingTimer then
        self.batchBindingTimer:Cancel()
        self.batchBindingTimer = nil
    end







    if self.header then
        self.header:SetAttribute("dfClickCastEnabled", (self.db and self.db.enabled) and true or false)
    end







    if self.header then
        pcall(ClearOverrideBindings, self.header)
    end
    

    if self.db and self.db.bindings then
        for _, binding in ipairs(self.db.bindings) do
            if binding.actionType == "macro" or binding.macroId then








                local fb = binding.fallback
                if type(fb) ~= "table" then
                    fb = {}
                    binding.fallback = fb
                end
                fb.mouseover = false
                fb.target = false
                fb.selfCast = false
            end
        end
    end
    

    self.unifiedMacroMap = self:BuildUnifiedMacroMap()



    if self.db.enabled then
        self:RefreshBlizzardClickCastClearing()
    end







    self:ReconcileClickCastFrames()





    do
        local allFrames = {}
        if self.registeredFrames then
            for frame in pairs(self.registeredFrames) do
                allFrames[#allFrames + 1] = frame
            end
        end














        local hovered = self.currentHoveredFrame
        if hovered and hovered.IsMouseOver and hovered:IsMouseOver() then
            for i = 2, #allFrames do
                if allFrames[i] == hovered then
                    allFrames[i], allFrames[1] = allFrames[1], allFrames[i]
                    break
                end
            end
        else
            hovered = nil
        end

        if #allFrames > 0 then
            local BATCH_SIZE = 10
            local batchIndex = 0
            local sweepStart = GetTime()
            local applied = 0

            local function ProcessNextBatch()
                if InCombatLockdown() then

                    CC:Defer("bindingRefresh")
                    CC.batchBindingTimer = nil
                    if DF:DebugActive("CLICK") then
                        DF:Debug("CLICK", "ApplyBindings sweep INTERRUPTED by combat: %d/%d frames in %dms",
                            applied, #allFrames, (GetTime() - sweepStart) * 1000)
                    end
                    return
                end

                local startIdx = batchIndex * BATCH_SIZE + 1
                local endIdx = math.min(startIdx + BATCH_SIZE - 1, #allFrames)

                for i = startIdx, endIdx do
















                    local ok, err = pcall(CC.ApplyBindingsToFrameUnified, CC, allFrames[i], false, true)
                    if ok then
                        applied = applied + 1
                    elseif DF and DF.Debug then
                        if DF:DebugActive("CLICK") then
                            DF:Debug("CLICK", "ApplyBindings: frame %d threw: %s", i, tostring(err))
                        end
                    end
                end












                if hovered and startIdx == 1 then
                    local target = hovered
                    hovered = nil
                    CC:UpdateFrameBindingAttributes(target)
                    CC:ReassertHoverBinds(target)
                end

                batchIndex = batchIndex + 1

                if endIdx < #allFrames then

                    CC.batchBindingTimer = C_Timer.NewTimer(0, ProcessNextBatch)
                else

                    CC.batchBindingTimer = nil











                    if DF and DF.IterateAllFrames then
                        DF:IterateAllFrames(function(f)
                            if f and f.dfKeyboardHandlersSetup
                                and not (CC.registeredFrames and CC.registeredFrames[f]) then
                                CC:UpdateFrameBindingAttributes(f)
                            end
                        end)
                    end


                    CC:ReassertHoverBinds()







                    if DF:DebugActive("CLICK") then
                        DF:Debug("CLICK", "ApplyBindings sweep: %d frames in %dms",
                            applied, (GetTime() - sweepStart) * 1000)
                    end
                end
            end


            ProcessNextBatch()
        else






            self:RefreshKeyboardBindings()
            self:ReassertHoverBinds()
        end
    end


    self:ApplyGlobalBindings()
end












function CC:CreateHovercastButton()
    if self.hovercastButton then return end
    



    if InCombatLockdown() then
        CC:DeferAfter("createHovercastButton", 1, function()
            CC:CreateHovercastButton()
        end)
        return
    end
    



    local success = pcall(function()
        self.hovercastButton = CreateFrame("Button", "DFHovercastButton", UIParent, "SecureActionButtonTemplate, SecureHandlerBaseTemplate")
    end)
    
    if not success or not self.hovercastButton then

        success = pcall(function()
            self.hovercastButton = CreateFrame("Button", "DFHovercastButton", UIParent, "SecureActionButtonTemplate")
        end)
    end
    
    if not success or not self.hovercastButton then






        self.hovercastCreateTries = (self.hovercastCreateTries or 0) + 1
        if self.hovercastCreateTries <= 5 then
            DF:DebugWarn("CLICK", "Hovercast button creation failed (attempt %d/5) -- retrying",
                self.hovercastCreateTries)
            CC:DeferAfter("createHovercastButton", 2, function()
                CC:CreateHovercastButton()
            end)
        else
            DF:Say("Warning: Could not create hovercast button", nil, "WARN")
        end
        return
    end
    self.hovercastCreateTries = nil
    
    self.hovercastButton:SetSize(1, 1)
    self.hovercastButton:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -100, -100)
    self.hovercastButton:Show()
    self.hovercastButton:EnableMouse(false)
    


    self.hovercastButton:RegisterForClicks("AnyDown", "AnyUp")
    



    self.hovercastButton:HookScript("PreClick", function(btn, mouseButton, isDown)
        if not DF:DebugActive("CLICK") then return end
        DF:Debug("CLICK", "Hovercast PreClick: button=%s isDown=%s type-%s=%s macrotext-%s=%s",
            tostring(mouseButton), tostring(isDown),
            tostring(mouseButton), tostring(btn:GetAttribute("type-" .. (mouseButton or ""))),
            tostring(mouseButton), tostring((btn:GetAttribute("macrotext-" .. (mouseButton or "")) or ""):sub(1, 50)))
    end)

    self.hovercastButton:HookScript("PostClick", function(btn, mouseButton, isDown)
        if DF:DebugActive("CLICK") then
            DF:Debug("CLICK", "Hovercast PostClick: button=%s isDown=%s", tostring(mouseButton), tostring(isDown))
        end
    end)
end



function CC:GetHovercastSuffix(binding)
    local keyString = self:GetBindingKeyString(binding)
    if not keyString then return nil end
    

    local mods, key
    

    if keyString == "-" then
        key = "-"
        mods = ""
    elseif keyString:sub(-2) == "--" then

        key = "-"
        mods = keyString:sub(1, -3)
    else

        mods, key = keyString:match("^(.-)([^%-]+)$")
        if mods and mods:sub(-1, -1) == "-" then
            mods = mods:sub(1, -2)
        end
    end
    

    if not key then return nil end
    

    local modKey = (mods or ""):lower():gsub("[%-]", "")
    

    local buttonNum = key:match("^BUTTON(%d+)$")
    if buttonNum then

        return "dfmouse" .. modKey .. buttonNum
    else




        return "dfbutton" .. modKey .. self:EncodeKeyToken(key)
    end
end



function CC:BuildHovercastSetupScript()
    local lines = {
        "local button = self",
    }
    local clearLines = {
        "local button = self",
    }
    

    if not self.unifiedMacroMap then
        self.unifiedMacroMap = self:BuildUnifiedMacroMap()

        self:RefreshKeyboardBindings()
    end
    

    local uniqueKeys = {}
    
    for keyString, data in pairs(self.unifiedMacroMap) do
        local binding = data.templateBinding

        local macroText = data.globalMacroText or data.macroText
        
        if binding.enabled ~= false and macroText then

            local scope = binding.scope or "unitframes"
            local needsGlobal = (scope == "onhover" or scope == "global")
            



            local fallback = binding.fallback or {}


            local hasFallbackThatNeedsGlobal = fallback.mouseover or fallback.target or fallback.selfCast or fallback.alwaysCast
            

            local hasGlobalBindFlag = binding.useGlobalBind == true
            



            
            if needsGlobal or hasFallbackThatNeedsGlobal or hasGlobalBindFlag then
                if self:ShouldBindingLoad(binding) then
                    local suffix = self:GetHovercastSuffix(binding)
                    
                    if keyString and suffix and keyString ~= "" then

                        if keyString ~= "BUTTON1" and keyString ~= "BUTTON2" then
                            if not uniqueKeys[keyString] then
                                uniqueKeys[keyString] = true
                                

                                table.insert(lines, string.format(
                                    [[button:SetAttribute("type-%s", "macro")]],
                                    suffix
                                ))
                                table.insert(lines, string.format(
                                    [[button:SetAttribute("macrotext-%s", %q)]],
                                    suffix, macroText
                                ))
                                

                                table.insert(clearLines, string.format([[button:SetAttribute("type-%s", nil)]], suffix))
                                table.insert(clearLines, string.format([[button:SetAttribute("macrotext-%s", nil)]], suffix))
                                


                                table.insert(lines, string.format(
                                    [[self:SetBindingClick(true, %q, button:GetName(), %q)]],
                                    keyString, suffix
                                ))
                                

                                table.insert(clearLines, string.format(
                                    [[self:ClearBinding(%q)]],
                                    keyString
                                ))
                            end
                        end
                    end
                end
            end
        end
    end
    
    return table.concat(lines, "\n"), table.concat(clearLines, "\n")
end



function CC:ApplyGlobalBindings()


    if self:CombatGuard("bindingRefresh") then return end
    
    if not self.db or not self.db.enabled then 
        self:ClearGlobalBindings()
        return 
    end
    

    self:CreateHovercastButton()
    
    if not self.hovercastButton then
        DF:Err("Failed to create on hover button")
        return
    end
    

    self:ClearGlobalBindings()
    

    local setupScript, clearScript = self:BuildHovercastSetupScript()
    

    self.hovercastButton.clearScript = clearScript
    self.hovercastButton.setupScript = setupScript
    


    if setupScript and setupScript ~= "" and setupScript ~= "local button = self" then

        if not self.hovercastButton.Execute then
            DF:Debug("CLICK", "OnHover: hovercast button missing Execute method")
        else

            local execSuccess = pcall(function()
                self.hovercastButton:Execute(setupScript)
            end)
            
            if not execSuccess then
                DF:Say("Warning: Could not execute hovercast setup script", nil, "WARN")
            end
            
            if execSuccess and DF:DebugActive("CLICK") then
                local count = 0
                for line in setupScript:gmatch("[^\n]+") do
                    if line:find("SetBindingClick") then
                        count = count + 1
                    end
                end
                DF:Debug("CLICK", "OnHover: executed setup script, set %d bindings via Execute()\n%s",
                    count, setupScript)
            end
        end
    else
        DF:Debug("CLICK", "OnHover: no onhover bindings to set")
    end
end


function CC:ClearGlobalBindings()

    if InCombatLockdown() then return end
    

    if self.hovercastButton and self.hovercastButton.Execute and self.hovercastButton.clearScript and self.hovercastButton.clearScript ~= "" then
        pcall(function()
            self.hovercastButton:Execute(self.hovercastButton.clearScript)
        end)
    end
    
end
















function CC:EncodeKeyToken(key)
    return (tostring(key or ""):gsub(".", function(c)
        local b = c:byte()
        if (b >= 97 and b <= 122) or (b >= 48 and b <= 57) then
            return c
        elseif b >= 65 and b <= 90 then
            return string.char(b + 32)
        end
        return string.format("_%03d", b)
    end))
end


function CC:GetBindingKeyString(binding)
    local key = ""
    

    if binding.modifiers then
        local mods = binding.modifiers:upper()
        if mods:find("ALT") then key = key .. "ALT-" end
        if mods:find("CTRL") then key = key .. "CTRL-" end
        if mods:find("SHIFT") then key = key .. "SHIFT-" end
        if mods:find("META") then key = key .. "META-" end
    end
    

    if binding.bindType == "mouse" then
        if not binding.button then return nil end

        local buttonMap = {
            ["LeftButton"] = "BUTTON1",
            ["RightButton"] = "BUTTON2",
            ["MiddleButton"] = "BUTTON3",
            ["Button4"] = "BUTTON4",
            ["Button5"] = "BUTTON5",
        }

        local mapped = buttonMap[binding.button]
        if not mapped then
            local num = binding.button:match("Button(%d+)")
            if num then
                mapped = "BUTTON" .. num
            else
                mapped = binding.button:upper()
            end
        end
        key = key .. mapped
    elseif binding.bindType == "scroll" then

        if binding.key == "SCROLLUP" then
            key = key .. "MOUSEWHEELUP"
        elseif binding.key == "SCROLLDOWN" then
            key = key .. "MOUSEWHEELDOWN"
        else
            return nil
        end
    else

        if not binding.key then return nil end
        key = key .. binding.key
    end
    
    return key
end










function CC:BindingScopesOverlap(a, b)
    if not (self:BindingOnAnyFrame(a) and self:BindingOnAnyFrame(b)) then return true end
    if self:BindingScopeOn(a, "other") and self:BindingScopeOn(b, "other") then return true end
    for _, scope in ipairs(self.FRAME_SCOPES) do
        if self:BindingScopeOn(a, scope) and self:BindingScopeOn(b, scope) then return true end
    end
    return false
end



function CC:FindDuplicateBinding(newBinding, excludeIndex)
    if not self.db or not self.db.bindings then return nil end
    
    for i, existing in ipairs(self.db.bindings) do

        if i ~= excludeIndex then

            local sameKey = false
            if newBinding.bindType == "mouse" and existing.bindType == "mouse" then
                sameKey = (newBinding.button == existing.button)
            elseif (newBinding.bindType == "key" or newBinding.bindType == "scroll") and 
                   (existing.bindType == "key" or existing.bindType == "scroll") then
                sameKey = (newBinding.key == existing.key)
            end
            

            local sameMods = (newBinding.modifiers or "") == (existing.modifiers or "")
            

            local sameAction = false
            if newBinding.actionType == existing.actionType then
                if newBinding.actionType == CC.ACTION_TYPES.SPELL then

                    if DF.IS_FOREVER and (newBinding.lowRank or existing.lowRank) then

                        sameAction = (newBinding.lowRank and existing.lowRank and newBinding.spellId == existing.spellId) or false
                    else
                        sameAction = (newBinding.spellName and newBinding.spellName == existing.spellName) or
                                     (newBinding.spellId and newBinding.spellId == existing.spellId)
                    end
                elseif newBinding.actionType == CC.ACTION_TYPES.MACRO then

                    sameAction = (newBinding.macroId and newBinding.macroId == existing.macroId) or
                                 (newBinding.macroName and newBinding.macroName == existing.macroName)
                elseif newBinding.actionType == CC.ACTION_TYPES.ITEM then

                    if newBinding.itemType == "slot" and existing.itemType == "slot" then
                        sameAction = (newBinding.itemSlot == existing.itemSlot)
                    else
                        sameAction = (newBinding.itemId and newBinding.itemId == existing.itemId)
                    end
                else

                    sameAction = true
                end
            end
            
            if sameKey and sameMods and sameAction and self:BindingScopesOverlap(newBinding, existing) then
                return i
            end
        end
    end
    
    return nil
end



function CC:FindKeyConflicts(newBinding, excludeIndex)
    if not self.db or not self.db.bindings then return {} end
    
    local conflicts = {}
    
    for i, existing in ipairs(self.db.bindings) do

        if i ~= excludeIndex then

            local sameKey = false
            if newBinding.bindType == "mouse" and existing.bindType == "mouse" then
                sameKey = (newBinding.button == existing.button)
            elseif (newBinding.bindType == "key" or newBinding.bindType == "scroll") and 
                   (existing.bindType == "key" or existing.bindType == "scroll") then
                sameKey = (newBinding.key == existing.key)
            end
            

            local sameMods = (newBinding.modifiers or "") == (existing.modifiers or "")
            
            if sameKey and sameMods and self:BindingScopesOverlap(newBinding, existing) then
                table.insert(conflicts, {
                    index = i,
                    binding = existing
                })
            end
        end
    end
    
    return conflicts
end


function CC:SetEnabled(enabled)



    local wasEnabled = self.profile and self.profile.options and self.profile.options.enabled

    self.db.enabled = enabled
    if self.profile and self.profile.options then
        self.profile.options.enabled = enabled
    end







    if self.header then
        if not InCombatLockdown() then


            self.header:SetAttribute("dfClickCastEnabled", enabled and true or false)
        else
            self:Defer("headerEnabled", enabled and "on" or "off")
        end
    end




    if enabled ~= wasEnabled then
        DF:ShowPopupAlert({
            title   = L["Reload Required"],
            message = L["Click-casting changes require a UI reload to take effect.\n\nReload now?"],
            buttons = {
                { label = L["Reload"], onClick = function() ReloadUI() end },
                { label = L["Later"] },
            },
        })
    end
end


function CC:IsEnabled()
    return self.db.enabled
end







function CC:GetBindingKeyText(binding, includeCombatState)
    if not binding then return "Unknown" end
    
    local parts = {}
    

    if binding.modifiers and binding.modifiers ~= "" then
        for mod in binding.modifiers:gmatch("(%w+)%-?") do
            table.insert(parts, mod:sub(1,1):upper() .. mod:sub(2))
        end
    end
    

    local bindType = binding.bindType or "mouse"
    local keyName
    
    if bindType == "key" then

        local key = binding.key or "?"
        keyName = CC.KEY_DISPLAY_NAMES[key] or key
    elseif bindType == "scroll" then

        local key = binding.key or "?"
        keyName = CC.SCROLL_DISPLAY_NAMES[key] or key
    else

        keyName = CC.BUTTON_DISPLAY_NAMES[binding.button] or binding.button
    end
    
    table.insert(parts, keyName)
    

    local result = table.concat(parts, "+ ")
    

    if includeCombatState then

        local combatSetting = binding.combat
            or (binding.loadCombat == "combat" and "incombat")
            or (binding.loadCombat == "nocombat" and "outofcombat")
            or "always"
        if combatSetting == "incombat" then
            result = result .. " [C]"
        elseif combatSetting == "outofcombat" then
            result = result .. " [OoC]"
        end
    end
    
    return result
end


function CC:GetBindingActionText(binding)
    if not binding then return "Unknown" end
    
    local actionType = binding.actionType
    
    if actionType == self.ACTION_TYPES.SPELL then
        return binding.spellName or "Unknown Spell"
    elseif actionType == self.ACTION_TYPES.MACRO then
        return binding.macroName or "Unknown Macro"
    elseif actionType == self.ACTION_TYPES.ITEM then
        return binding.itemName or "Unknown Item"
    elseif actionType == self.ACTION_TYPES.TARGET then
        return "Target Unit"
    elseif actionType == self.ACTION_TYPES.MENU then
        return "Open Menu"
    elseif actionType == self.ACTION_TYPES.FOCUS then
        return "Focus Unit"
    elseif actionType == self.ACTION_TYPES.ASSIST then
        return "Assist Unit"
    else
        return actionType or "Unknown"
    end
end


function CC:GetBindingDisplayString(binding)
    if not binding then return "Unknown" end
    
    local parts = {}
    

    if binding.modifiers and binding.modifiers ~= "" then
        for mod in binding.modifiers:gmatch("(%w+)%-?") do
            table.insert(parts, mod:sub(1,1):upper() .. mod:sub(2))
        end
    end
    

    local bindType = binding.bindType or "mouse"
    local keyName
    
    if bindType == "key" then
        local key = binding.key or "?"
        keyName = CC.KEY_DISPLAY_NAMES[key] or key
    elseif bindType == "scroll" then
        local key = binding.key or "?"
        keyName = CC.SCROLL_DISPLAY_NAMES[key] or key
    else
        keyName = CC.BUTTON_DISPLAY_NAMES[binding.button] or binding.button
    end
    
    table.insert(parts, keyName)
    
    return table.concat(parts, " + ")
end


function CC:GetActionDisplayString(binding)
    if not binding then return "Unknown" end
    
    if binding.actionType == CC.ACTION_TYPES.SPELL then

        local displayName = GetSpellDisplayInfo(binding.spellId, binding.spellName)
        displayName = displayName or binding.spellName
        if displayName and binding.lowRank then
            displayName = CC:FormatSpellRankLabel(displayName, binding.spellRank)
        end
        return displayName or "No Spell"
    elseif binding.actionType == CC.ACTION_TYPES.MACRO then

        if binding.macroId then
            local macro = CC:GetMacroById(binding.macroId)
            if macro then
                return macro.name
            end
        end
        return binding.macroName or "Macro"
    elseif binding.actionType == CC.ACTION_TYPES.ITEM then

        if binding.itemType == "slot" then
            return binding.itemName or "Slot " .. (binding.itemSlot or "?")
        else
            return binding.itemName or "Item"
        end
    elseif binding.actionType == CC.ACTION_TYPES.TARGET or binding.actionType == "target" then
        return "Target Unit"
    elseif binding.actionType == CC.ACTION_TYPES.MENU or binding.actionType == "menu" then
        return "Unit Menu"
    elseif binding.actionType == CC.ACTION_TYPES.FOCUS or binding.actionType == "focus" then
        return "Set Focus"
    elseif binding.actionType == CC.ACTION_TYPES.ASSIST or binding.actionType == "assist" then
        return "Assist"
    end
    
    return "Unknown"
end


function CC:GetBindingDisplayText(binding)
    return self:GetBindingDisplayString(binding)
end


function CC:GetSpellIcon(spellIdOrName)
    if not spellIdOrName then return nil end
    
    local spellInfo = C_Spell.GetSpellInfo(spellIdOrName)
    if spellInfo then
        return spellInfo.iconID
    end
    
    return nil
end


function CC:GetIconFromMacroBody(macroBody)
    if not macroBody or macroBody == "" then return nil end
    





    
    local patterns = {
        "#showtooltip%s+([%w%s:']+)",
        "/cast%s+%[?[^%]]*%]?%s*([%w%s:']+)",
        "/use%s+%[?[^%]]*%]?%s*([%w%s:']+)",
    }
    
    for _, pattern in ipairs(patterns) do
        local spellName = macroBody:match(pattern)
        if spellName then

            spellName = spellName:trim()

            spellName = spellName:gsub(";.*$", ""):trim()
            spellName = spellName:gsub("%[.*$", ""):trim()
            
            if spellName ~= "" then
                local icon = self:GetSpellIcon(spellName)
                if icon then
                    return icon
                end
            end
        end
    end
    
    return nil
end


function CC:CloseAllMacroDialogs()
    if _G["DFMacroEditorDialog"] then _G["DFMacroEditorDialog"]:Hide() end
    if _G["DFImportMacroDialog"] then _G["DFImportMacroDialog"]:Hide() end
    if _G["DFQuickMacroDialog"] then _G["DFQuickMacroDialog"]:Hide() end
    if _G["DFIconPickerDialog"] then _G["DFIconPickerDialog"]:Hide() end
end


function CC:GetAllPlayerSpells()
    local results = {}
    



    local spellsByDisplayId = {}
    

    local bookType = Enum.SpellBookSpellBank.Player
    

    local numTabs = C_SpellBook.GetNumSpellBookSkillLines()
    


    local currentSpecIndex = C_SpecializationInfo.GetSpecialization()
    local currentSpecID = currentSpecIndex and C_SpecializationInfo.GetSpecializationInfo(currentSpecIndex) or nil

    for tabIndex = 1, numTabs do
        local skillLineInfo = C_SpellBook.GetSpellBookSkillLineInfo(tabIndex)

        if skillLineInfo and not skillLineInfo.shouldHide then
            local offset = skillLineInfo.itemIndexOffset
            local numSlots = skillLineInfo.numSpellBookItems

            local tabName = skillLineInfo.name or ""









            local categoryPriority = 4
            local category = "other"

            if skillLineInfo.specID and currentSpecID
                and skillLineInfo.specID == currentSpecID then
                categoryPriority = 1
                category = "spec"
            elseif skillLineInfo.isGuildPerkTab then
                categoryPriority = 5
                category = "guild"
            elseif not skillLineInfo.specID then
                if tabIndex == 2 then
                    categoryPriority = 2
                    category = "class"
                elseif tabIndex == 1 then
                    categoryPriority = 4
                    category = "general"
                end
            end
            

            for i = 1, numSlots do
                local slotIndex = offset + i
                

                local spellBookItemInfo = C_SpellBook.GetSpellBookItemInfo(slotIndex, bookType)
                
                if spellBookItemInfo then
                    local itemType = spellBookItemInfo.itemType
                    local baseSpellId = spellBookItemInfo.spellID
                    


                    if itemType == Enum.SpellBookItemType.Spell and baseSpellId then
                        local isPassive = C_SpellBook.IsSpellBookItemPassive(slotIndex, bookType)
                        


                        local isKnown = C_SpellBook.IsSpellInSpellBook and 
                            C_SpellBook.IsSpellInSpellBook(baseSpellId, bookType, true)
                        
                        if not isPassive and isKnown then

                            local displayName, displayIcon, displaySpellId = GetSpellDisplayInfo(baseSpellId, nil)
                            
                            if displayName then



                                local trueRootId = baseSpellId


                                if C_Spell.GetBaseSpell and not DF.IS_FOREVER then
                                    local baseId = C_Spell.GetBaseSpell(baseSpellId)
                                    if baseId and baseId ~= baseSpellId then
                                        trueRootId = baseId
                                    end
                                end
                                

                                local rootInfo = C_Spell.GetSpellInfo(trueRootId)
                                local baseName = rootInfo and rootInfo.name or displayName
                                



                                local isRoot = (baseSpellId ~= displaySpellId) or (trueRootId ~= baseSpellId)
                                
                                local existing = spellsByDisplayId[displaySpellId]
                                


                                if not existing or (isRoot and not existing.isRoot) then

                                    local useCategory = category
                                    local useCategoryPriority = categoryPriority
                                    local useTabName = tabName
                                    
                                    if existing and isRoot and not existing.isRoot then


                                        if existing.spell.categoryPriority < categoryPriority then
                                            useCategory = existing.spell.category
                                            useCategoryPriority = existing.spell.categoryPriority
                                            useTabName = existing.spell.tabName
                                        end
                                    end
                                    


                                    local rank, lowRank
                                    if DF.IS_FOREVER then
                                        local subName = spellBookItemInfo.subName
                                        rank = (subName and subName ~= "") and subName or nil
                                        lowRank = C_SpellBook.IsSpellBookItemLowRank
                                            and C_SpellBook.IsSpellBookItemLowRank(slotIndex, bookType) or nil
                                    end

                                    spellsByDisplayId[displaySpellId] = {
                                        spell = {
                                            name = baseName,
                                            displayName = displayName,
                                            icon = displayIcon,
                                            spellId = trueRootId,
                                            category = useCategory,
                                            categoryPriority = useCategoryPriority,
                                            tabName = useTabName,
                                            rank = rank,
                                            lowRank = lowRank,
                                        },
                                        isRoot = isRoot,
                                    }
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    

    for displaySpellId, data in pairs(spellsByDisplayId) do
        table.insert(results, data.spell)
    end
    

    table.sort(results, function(a, b)
        if a.categoryPriority ~= b.categoryPriority then
            return a.categoryPriority < b.categoryPriority
        end
        if a.name == b.name then

            local ra = tonumber(a.rank and a.rank:match("%d+")) or 0
            local rb = tonumber(b.rank and b.rank:match("%d+")) or 0
            if ra ~= rb then return ra > rb end
            return (a.spellId or 0) > (b.spellId or 0)
        end
        return a.name < b.name
    end)

    return results
end






function CC:GenerateMacroId()
    return "df_macro_" .. time() .. "_" .. math.random(1000, 9999)
end


function CC:GetAllMacros(includeAutoGenerated)
    if not self.db or not self.db.customMacros then return {} end
    

    if includeAutoGenerated then
        return self.db.customMacros
    end
    
    local visible = {}
    for _, macro in ipairs(self.db.customMacros) do
        if not macro.autoGenerated then
            table.insert(visible, macro)
        end
    end
    return visible
end


function CC:GetMacrosBySource(source, includeAutoGenerated)
    local macros = self:GetAllMacros(includeAutoGenerated)
    if source == "all" then return macros end
    
    local filtered = {}
    for _, macro in ipairs(macros) do
        if macro.source == source then
            table.insert(filtered, macro)
        end
    end
    return filtered
end


function CC:GetMacroById(macroId)
    if not macroId then return nil end

    for _, macro in ipairs(self:GetAllMacros(true)) do
        if macro.id == macroId then
            return macro
        end
    end
    return nil
end


function CC:SaveMacro(macroData)
    if not self.db.customMacros then self.db.customMacros = {} end
    

    if macroData.id then
        for i, macro in ipairs(self.db.customMacros) do
            if macro.id == macroData.id then
                self.db.customMacros[i] = macroData
                return macroData
            end
        end
    end
    

    if not macroData.id then
        macroData.id = self:GenerateMacroId()
    end
    table.insert(self.db.customMacros, macroData)
    return macroData
end


function CC:DeleteMacro(macroId)
    if not self.db.customMacros then return false end
    
    for i, macro in ipairs(self.db.customMacros) do
        if macro.id == macroId then

            self:ClearBindingsForMacro(macroId)
            table.remove(self.db.customMacros, i)
            return true
        end
    end
    return false
end


function CC:GetBindingsForMacro(macroId)
    local bindings = {}
    if not self.db or not self.db.bindings then return bindings end
    
    for _, binding in ipairs(self.db.bindings) do
        if binding.actionType == CC.ACTION_TYPES.MACRO and binding.macroId == macroId then
            table.insert(bindings, binding)
        end
    end
    return bindings
end


function CC:ClearBindingsForMacro(macroId)
    if not self.db or not self.db.bindings then return end
    
    for i = #self.db.bindings, 1, -1 do
        if self.db.bindings[i].actionType == CC.ACTION_TYPES.MACRO and self.db.bindings[i].macroId == macroId then
            table.remove(self.db.bindings, i)
        end
    end
    self:ApplyBindings()
end










local function GetLocalizedSpellName(spellId)
    if not spellId then return nil end
    if C_Spell and C_Spell.GetSpellInfo then
        local info = C_Spell.GetSpellInfo(spellId)
        return info and info.name
    end
    return nil
end











function CC:ApplySpellRank(binding, spellData)
    if not (DF.IS_FOREVER and binding and spellData) then return end
    if spellData.lowRank then
        binding.lowRank = true
        binding.spellRank = spellData.rank
    else
        binding.lowRank = nil
        binding.spellRank = nil
    end
end


local function GetBindingRankText(binding)
    if not (DF.IS_FOREVER and binding and binding.lowRank) then return nil end
    local rank = binding.spellId and C_Spell.GetSpellSubtext and C_Spell.GetSpellSubtext(binding.spellId)
    if not rank or rank == "" then rank = binding.spellRank end
    if not rank or rank == "" then return nil end
    return rank
end


local function GetCastSpellName(binding, name)
    if not name then return nil end
    local rank = GetBindingRankText(binding)
    return rank and (name .. "(" .. rank .. ")") or name
end


function CC:FormatSpellRankLabel(name, rank)
    if DF.IS_FOREVER and name and rank and rank ~= "" then
        return name .. " (" .. rank .. ")"
    end
    return name
end




function CC:BindingMatchesRankedSpell(binding, spellData)
    if binding.lowRank then
        return binding.spellId == spellData.spellId
    end
    return binding.spellName == spellData.name and not spellData.lowRank
end


function CC:GetPlayerResurrectionSpells()
    local _, playerClass = UnitClass("player")
    local classSpells = self.RESURRECTION_SPELLS[playerClass]
    if not classSpells then return nil end

    local available = {}


    local function IsSpellAvailable(spellData)
        if not spellData then return false end
        local spellId = spellData.id
        if not spellId then return false end



        if spellData.ids then
            if C_SpellBook and C_SpellBook.IsSpellInSpellBook then
                for _, rankId in ipairs(spellData.ids) do
                    if C_SpellBook.IsSpellInSpellBook(rankId, Enum.SpellBookSpellBank.Player, true) then
                        return true
                    end
                end
            end
            local name = GetLocalizedSpellName(spellId) or spellData.name
            return IsSpellKnownByName(name) and true or false
        end


        if C_SpellBook and C_SpellBook.IsSpellInSpellBook then
            return C_SpellBook.IsSpellInSpellBook(spellId, Enum.SpellBookSpellBank.Player, true)
        end
        return false
    end


    if classSpells.normal and IsSpellAvailable(classSpells.normal) then
        available.normal = GetLocalizedSpellName(classSpells.normal.id) or classSpells.normal.name
    end


    if classSpells.mass and IsSpellAvailable(classSpells.mass) then
        available.mass = GetLocalizedSpellName(classSpells.mass.id) or classSpells.mass.name
    end


    if classSpells.combat and IsSpellAvailable(classSpells.combat) then
        available.combat = GetLocalizedSpellName(classSpells.combat.id) or classSpells.combat.name
    end

    return available
end




local resSpellNameCache
function CC:GetResurrectionSpellNames()
    if resSpellNameCache then return resSpellNameCache end
    local names, complete = {}, true
    for _, classData in pairs(self.RESURRECTION_SPELLS) do
        for _, spellData in pairs(classData) do
            if type(spellData) == "table" and spellData.id then
                local name = GetLocalizedSpellName(spellData.id)
                if not name and spellData.ids then
                    for _, rankId in ipairs(spellData.ids) do
                        name = GetLocalizedSpellName(rankId)
                        if name then break end
                    end
                end
                if name then
                    names[name] = true
                else
                    complete = false
                end
            end
        end
    end
    if complete then resSpellNameCache = names end
    return names
end


function CC:IsResurrectionSpell(spellName, spellId)
    if spellId and self.RESURRECTION_SPELL_IDS[spellId] then
        return true
    end

    if spellName and C_Spell and C_Spell.GetSpellInfo then
        local info = C_Spell.GetSpellInfo(spellName)
        if info and info.spellID and self.RESURRECTION_SPELL_IDS[info.spellID] then
            return true
        end
    end


    if DF.IS_FOREVER and spellName and self:GetResurrectionSpellNames()[spellName] then
        return true
    end
    return false
end


SlashCmdList["DFCCRES"] = function(msg)

    if not CC or not CC.RESURRECTION_SPELLS or not CC.GetResurrectionSpellNames then
        DF:Err("ClickCasting module not fully loaded.")
        return
    end

    local spellName = msg and msg ~= "" and msg or nil
    DF:Out("Click-Casting", "resurrection spells")
    
    if spellName then
        local isRes = CC:IsResurrectionSpell(spellName)
        print("Testing spell: |cffffffff" .. spellName .. "|r")
        print("IsResurrectionSpell: " .. (isRes and "|cff00ff00YES|r" or "|cffff0000NO|r"))
        print("Expected condition: " .. (isRes and ",dead" or ",nodead"))
    else
        print("Known resurrection spells:")
        for name, _ in pairs(CC:GetResurrectionSpellNames()) do
            print("  - " .. name)
        end
        print("")
        print("Usage: /dfccres <spell name>")
        print("Example: /dfccres Resurrection")
    end
    

    if CC.db and CC.db.bindings then
        print("")
        print("Your res spell bindings:")
        local found = false
        for i, binding in ipairs(CC.db.bindings) do
            if binding.spellName and CC:IsResurrectionSpell(binding.spellName, binding.spellId) then
                found = true
                print("  " .. (binding.spellName or "?") .. " -> detected as res spell")
            end
        end
        if not found then
            print("  (none found)")
        end
    end
end




function CC:GetSmartResurrectionParts(spellName, targetType, mountedStr)
    local mode = self.profile and self.profile.options and self.profile.options.smartResurrection or "disabled"
    mountedStr = mountedStr or ""
    
    if mode == "disabled" then return nil end
    

    if self:IsResurrectionSpell(spellName) then return nil end
    

    if targetType == "hostile" then return nil end
    
    local resSpells = self:GetPlayerResurrectionSpells()
    if not resSpells then 
        return nil 
    end
    
    
    local parts = {}
    

    if mode == "normal+combat" and resSpells.combat then
        table.insert(parts, "[@mouseover,help,exists,dead,combat" .. mountedStr .. "] " .. resSpells.combat)
    end
    

    if resSpells.mass then
        table.insert(parts, "[@mouseover,help,exists,dead,nocombat" .. mountedStr .. "] " .. resSpells.mass)
    elseif resSpells.normal then
        table.insert(parts, "[@mouseover,help,exists,dead,nocombat" .. mountedStr .. "] " .. resSpells.normal)
    end
    
    if #parts == 0 then return nil end
    
    return parts
end






function CC:GetSlotItemInfo(slotId)
    local itemId = GetInventoryItemID("player", slotId)
    if itemId then
        local itemName, _, _, _, _, _, _, _, _, itemIcon = C_Item.GetItemInfo(itemId)
        local spellName = C_Item.GetItemSpell(itemId)
        return {
            itemId = itemId,
            name = itemName,
            icon = itemIcon,
            hasOnUse = spellName ~= nil,
            onUseSpell = spellName,
        }
    end
    return nil
end


function CC:GetItemInfoById(itemId)
    if not itemId then return nil end
    local itemName, _, _, _, _, _, _, _, _, itemIcon = C_Item.GetItemInfo(itemId)
    if itemName then
        local spellName = C_Item.GetItemSpell(itemId)
        return {
            itemId = itemId,
            name = itemName,
            icon = itemIcon,
            hasOnUse = spellName ~= nil,
            onUseSpell = spellName,
        }
    end
    return nil
end


function CC:GetItemCount(itemId)
    if not itemId then return 0 end
    return C_Item.GetItemCount(itemId) or 0
end




function CC:GetEffectiveTargetOnCast(binding)
    if binding and binding.targetOnCast ~= nil then
        return binding.targetOnCast == true
    end
    return (self.db and self.db.global and self.db.global.targetOnCast) == true
end




function CC:AppendTargetOnCast(macroText, enabled)
    if not macroText or not enabled then return macroText end
    if macroText:find("/target %[@mouseover", 1) then return macroText end
    return macroText .. "\n/target [@mouseover,exists] mouseover"
end

function CC:BuildMacroTextForBinding(binding, forGlobalBinding)
    if not binding then return nil end

    local actionType = binding.actionType or self.ACTION_TYPES.SPELL
    local targetType = binding.targetType or "all"
    local fallback = binding.fallback or {}
    local combatCond = GetCombatCondition(binding)
    


    local mountedStr = ""
    if self.db and self.db.global and self.db.global.disableWhileMounted then
        mountedStr = ",nomounted,noflying"
    elseif self.db and self.db.global and self.db.global.disableWhileFlying then
        mountedStr = ",noflying"
    end
    

    local combatStr = ""
    if combatCond == "combat" then
        combatStr = ",combat"
    elseif combatCond == "nocombat" then
        combatStr = ",nocombat"
    end
    

    local targetStr = ""
    if targetType == "friendly" then
        targetStr = ",help"
    elseif targetType == "hostile" then
        targetStr = ",harm"
    end
    

    if actionType == self.ACTION_TYPES.SPELL then









        local spellName = binding.spellName
        if binding.spellId then
            local localizedName = GetLocalizedSpellName(binding.spellId)
            if localizedName then
                spellName = localizedName
            end
        end
        if not spellName then return nil end
        
        local parts = {}
        

        local isResSpell = self:IsResurrectionSpell(spellName, binding.spellId)
        local lifeCondition = isResSpell and ",dead" or ",nodead"
        



        if not isResSpell then
            local smartResParts = self:GetSmartResurrectionParts(spellName, targetType, mountedStr)
            if smartResParts then
                for _, part in ipairs(smartResParts) do
                    table.insert(parts, part)
                end
            end
        end
        


        spellName = GetCastSpellName(binding, spellName)





        local appliesToFrames = CC:BindingOnAnyFrame(binding)
        local hasMouseover
        if forGlobalBinding then

            hasMouseover = fallback.mouseover == true
        else

            hasMouseover = appliesToFrames or fallback.mouseover == true
        end
        local hasTarget = fallback.target
        local hasSelf = fallback.selfCast and targetType ~= "hostile"
        


        if hasMouseover then
            table.insert(parts, "[@mouseover" .. targetStr .. ",exists" .. lifeCondition .. combatStr .. mountedStr .. "] " .. spellName)
        end
        

        if hasTarget then
            table.insert(parts, "[@target" .. targetStr .. ",exists" .. lifeCondition .. combatStr .. mountedStr .. "] " .. spellName)
        end
        

        if hasSelf then
            table.insert(parts, "[@player" .. combatStr .. mountedStr .. "] " .. spellName)
        end







        if fallback.alwaysCast then
            local conds = (combatStr .. mountedStr):sub(2)
            table.insert(parts, (conds ~= "" and ("[" .. conds .. "] ") or "") .. spellName)
        end


        if #parts == 0 then
            table.insert(parts, spellName)
        end

        local macroText = "/cast " .. table.concat(parts, "; ")
        local fallbackTbl = binding.fallback or {}
        if fallbackTbl.stopSpellTarget then
            macroText = macroText .. "\n/stopspelltarget"
        end
        macroText = self:AppendTargetOnCast(macroText, self:GetEffectiveTargetOnCast(binding))
        return macroText

    elseif actionType == self.ACTION_TYPES.MACRO then

        local macro = self:GetMacroById(binding.macroId)
        if macro and macro.body then
            return macro.body
        end
        return nil
        
    elseif actionType == "target" then



        return nil
        
    elseif actionType == "focus" then
        local parts = {}
        local appliesToFrames = CC:BindingOnAnyFrame(binding)
        local hasMouseover
        if forGlobalBinding then
            hasMouseover = fallback.mouseover == true
        else
            hasMouseover = appliesToFrames or fallback.mouseover == true
        end
        if hasMouseover then
            table.insert(parts, "[@mouseover" .. targetStr .. ",exists" .. combatStr .. "]")
        end
        if fallback.target then
            table.insert(parts, "[@target" .. targetStr .. ",exists" .. combatStr .. "]")
        end

        if #parts == 0 then
            table.insert(parts, "[@mouseover" .. targetStr .. ",exists" .. combatStr .. "]")
        end
        return "/focus " .. table.concat(parts, "; ")
        
    elseif actionType == "assist" then
        local parts = {}
        local appliesToFrames = CC:BindingOnAnyFrame(binding)
        local hasMouseover
        if forGlobalBinding then
            hasMouseover = fallback.mouseover == true
        else
            hasMouseover = appliesToFrames or fallback.mouseover == true
        end
        if hasMouseover then
            table.insert(parts, "[@mouseover" .. targetStr .. ",exists" .. combatStr .. "]")
        end
        if fallback.target then
            table.insert(parts, "[@target" .. targetStr .. ",exists" .. combatStr .. "]")
        end

        if #parts == 0 then
            table.insert(parts, "[@mouseover" .. targetStr .. ",exists" .. combatStr .. "]")
        end
        return "/assist " .. table.concat(parts, "; ")
        
    elseif actionType == self.ACTION_TYPES.ITEM then


        local itemRef
        if binding.itemType == "slot" then
            if not binding.itemSlot then return nil end
            itemRef = binding.itemSlot
        else
            itemRef = binding.itemName or binding.itemId
            if not itemRef then return nil end
        end




        local appliesToFrames = CC:BindingOnAnyFrame(binding)
        local hasMouseover
        if forGlobalBinding then
            hasMouseover = fallback.mouseover == true
        else
            hasMouseover = appliesToFrames or fallback.mouseover == true
        end
        local hasTarget = fallback.target
        local hasSelf = fallback.selfCast and targetType ~= "hostile"

        local parts = {}

        if hasMouseover then
            table.insert(parts, "[@mouseover" .. targetStr .. ",exists,nodead" .. combatStr .. mountedStr .. "] " .. itemRef)
        end

        if hasTarget then
            table.insert(parts, "[@target" .. targetStr .. ",exists,nodead" .. combatStr .. mountedStr .. "] " .. itemRef)
        end

        if hasSelf then
            table.insert(parts, "[@player" .. combatStr .. mountedStr .. "] " .. itemRef)
        end

        if #parts == 0 then
            table.insert(parts, tostring(itemRef))
        end

        return self:AppendTargetOnCast("/use " .. table.concat(parts, "; "), self:GetEffectiveTargetOnCast(binding))

    elseif actionType == "menu" then

        return nil
    end
    
    return nil
end



function CC:BuildCombinedMacroForBindings(bindings, forGlobalBinding)
    if not bindings or #bindings == 0 then return nil end
    

    local friendly = {}
    local hostile = {}
    local any = {}
    
    for _, item in ipairs(bindings) do
        local b = item.binding or item
        if self:ShouldBindingLoad(b) then
            local targetType = b.targetType or "all"
            if targetType == "friendly" then
                table.insert(friendly, b)
            elseif targetType == "hostile" then
                table.insert(hostile, b)
            else
                table.insert(any, b)
            end
        end
    end
    

    local function sortByPriority(a, b)
        return (a.priority or 5) > (b.priority or 5)
    end
    table.sort(friendly, sortByPriority)
    table.sort(hostile, sortByPriority)
    table.sort(any, sortByPriority)
    

    local function findBestSpell(list)
        for _, b in ipairs(list) do
            if b.actionType == self.ACTION_TYPES.SPELL and b.spellName then
                if IsSpellKnownByName and IsSpellKnownByName(b.spellName, b.spellId) then
                    return b
                end
            end
        end

        for _, b in ipairs(list) do
            if b.actionType == self.ACTION_TYPES.SPELL and b.spellName then
                return b
            end
        end

        for _, b in ipairs(list) do
            if b.actionType == self.ACTION_TYPES.MACRO then
                return b
            end
        end
        return nil
    end
    
    local friendlyBinding = findBestSpell(friendly)
    local hostileBinding = findBestSpell(hostile)
    local anyBinding = findBestSpell(any)
    

    if not friendlyBinding and not hostileBinding and anyBinding then
        return self:BuildMacroTextForBinding(anyBinding, forGlobalBinding), anyBinding
    end
    

    if friendlyBinding and not hostileBinding and not anyBinding then
        return self:BuildMacroTextForBinding(friendlyBinding, forGlobalBinding), friendlyBinding
    end
    if hostileBinding and not friendlyBinding and not anyBinding then
        return self:BuildMacroTextForBinding(hostileBinding, forGlobalBinding), hostileBinding
    end
    

    local parts = {}
    


    local smartResSpell = nil
    local smartResTargetType = nil
    if friendlyBinding and friendlyBinding.spellName then
        smartResSpell = friendlyBinding.spellName
        smartResTargetType = "friendly"
    elseif anyBinding and anyBinding.spellName then
        smartResSpell = anyBinding.spellName
        smartResTargetType = "all"
    end
    
    if smartResSpell then
        local smartResParts = self:GetSmartResurrectionParts(smartResSpell, smartResTargetType)
        if smartResParts then
            for _, part in ipairs(smartResParts) do
                table.insert(parts, part)
            end
        end
    end
    

    if friendlyBinding and friendlyBinding.spellName then
        local spell = GetLocalizedSpellName(friendlyBinding.spellId) or friendlyBinding.spellName
        local fb = friendlyBinding.fallback or {}
        local combatCond = GetCombatCondition(friendlyBinding)
        local combatStr = combatCond == "combat" and ",combat" or (combatCond == "nocombat" and ",nocombat" or "")
        

        local isResSpell = CC:IsResurrectionSpell(spell)
        local lifeCondition = isResSpell and ",dead" or ",nodead"

        spell = GetCastSpellName(friendlyBinding, spell)
        

        local appliesToFrames = CC:BindingOnAnyFrame(friendlyBinding)
        

        local hasMouseover = forGlobalBinding and fb.mouseover == true or (not forGlobalBinding and (appliesToFrames or fb.mouseover == true))
        if hasMouseover then
            table.insert(parts, "[@mouseover,help,exists" .. lifeCondition .. combatStr .. "] " .. spell)
        end

        if fb.target then
            table.insert(parts, "[@target,help,exists" .. lifeCondition .. combatStr .. "] " .. spell)
        end
    end
    

    if hostileBinding and hostileBinding.spellName then
        local spell = GetLocalizedSpellName(hostileBinding.spellId) or hostileBinding.spellName
        local fb = hostileBinding.fallback or {}
        local combatCond = GetCombatCondition(hostileBinding)
        local combatStr = combatCond == "combat" and ",combat" or (combatCond == "nocombat" and ",nocombat" or "")


        local isResSpell = CC:IsResurrectionSpell(spell)
        local lifeCondition = isResSpell and ",dead" or ",nodead"

        spell = GetCastSpellName(hostileBinding, spell)
        

        local appliesToFrames = CC:BindingOnAnyFrame(hostileBinding)
        

        local hasMouseover = forGlobalBinding and fb.mouseover == true or (not forGlobalBinding and (appliesToFrames or fb.mouseover == true))
        if hasMouseover then
            table.insert(parts, "[@mouseover,harm,exists" .. lifeCondition .. combatStr .. "] " .. spell)
        end

        if fb.target ~= false then
            table.insert(parts, "[@target,harm,exists" .. lifeCondition .. combatStr .. "] " .. spell)
        end
    end
    

    if anyBinding and anyBinding.spellName then
        local anySpell = GetLocalizedSpellName(anyBinding.spellId) or anyBinding.spellName
        local fb = anyBinding.fallback or {}


        local isResSpell = CC:IsResurrectionSpell(anySpell)
        local lifeCondition = isResSpell and ",dead" or ",nodead"

        anySpell = GetCastSpellName(anyBinding, anySpell)
        

        local appliesToFrames = CC:BindingOnAnyFrame(anyBinding)
        

        local hasMouseover = forGlobalBinding and fb.mouseover == true or (not forGlobalBinding and (appliesToFrames or fb.mouseover == true))
        if hasMouseover then
            table.insert(parts, "[@mouseover,exists" .. lifeCondition .. "] " .. anySpell)
        end
        if fb.target then
            table.insert(parts, "[@target,exists" .. lifeCondition .. "] " .. anySpell)
        end

        if forGlobalBinding then
            if not fb.mouseover and not fb.target then
                table.insert(parts, "[] " .. anySpell)
            end
        else
            if not appliesToFrames and not fb.mouseover and not fb.target then
                table.insert(parts, "[] " .. anySpell)
            end
        end
    end
    

    if friendlyBinding and friendlyBinding.spellName then
        local fb = friendlyBinding.fallback or {}
        if fb.selfCast then
            local friendlySpell = GetCastSpellName(friendlyBinding, GetLocalizedSpellName(friendlyBinding.spellId) or friendlyBinding.spellName)
            local combatCond = GetCombatCondition(friendlyBinding)
            local combatStr = combatCond == "combat" and ",combat" or (combatCond == "nocombat" and ",nocombat" or "")
            table.insert(parts, "[@player" .. combatStr .. "] " .. friendlySpell)
        end
    end




    for _, b in ipairs({friendlyBinding, hostileBinding, anyBinding}) do
        if b and b.fallback and b.fallback.alwaysCast and b.spellName then
            local spell = GetCastSpellName(b, GetLocalizedSpellName(b.spellId) or b.spellName)
            local combatCond = GetCombatCondition(b)
            local combatStr = combatCond == "combat" and ",combat" or (combatCond == "nocombat" and ",nocombat" or "")
            table.insert(parts, (combatStr ~= "" and ("[" .. combatStr:sub(2) .. "] ") or "") .. spell)
            break
        end
    end








    local mountedStr = ""
    if self.db and self.db.global and self.db.global.disableWhileMounted then
        mountedStr = ",nomounted,noflying"
    elseif self.db and self.db.global and self.db.global.disableWhileFlying then
        mountedStr = ",noflying"
    end
    if mountedStr ~= "" then
        local bare = mountedStr:sub(2)
        for i, part in ipairs(parts) do
            local cond, rest = part:match("^%[(.-)%]%s*(.*)$")
            if cond == nil then

                parts[i] = "[" .. bare .. "] " .. part
            elseif cond == "" then
                parts[i] = "[" .. bare .. "] " .. rest
            else
                parts[i] = "[" .. cond .. mountedStr .. "] " .. rest
            end
        end
    end












    if #parts == 0 then
        local fallbackBinding = anyBinding or friendlyBinding or hostileBinding
        if fallbackBinding then
            DF:Debug("CLICK", "Combined macro produced no clauses (macro-type binding); using single-binding build")
            return self:BuildMacroTextForBinding(fallbackBinding, forGlobalBinding), fallbackBinding
        end
        return nil
    end


    local useStopSpellTarget = false
    for _, b in ipairs({friendlyBinding, hostileBinding, anyBinding}) do
        if b and b.fallback and b.fallback.stopSpellTarget then
            useStopSpellTarget = true
            break
        end
    end

    local macroText = "/cast " .. table.concat(parts, "; ")
    if useStopSpellTarget then
        macroText = macroText .. "\n/stopspelltarget"
    end



    local targetOnCast = false
    for _, b in ipairs({friendlyBinding, hostileBinding, anyBinding}) do
        if b and self:GetEffectiveTargetOnCast(b) then
            targetOnCast = true
            break
        end
    end
    macroText = self:AppendTargetOnCast(macroText, targetOnCast)

    return macroText, friendlyBinding or hostileBinding or anyBinding
end














function CC:ResolveColdStartProfile(reason)
    if not self.loadoutCheckUnresolved then return end
    if not (self.db and self.db.enabled) then return end
    if self.provisionalResolveTimer then self.provisionalResolveTimer:Cancel() end
    self.provisionalResolveTimer = C_Timer.NewTimer(0.5, function()
        CC.provisionalResolveTimer = nil
        if CC.loadoutCheckUnresolved then
            if DF:DebugActive("CLICK") then
                DF:Debug("CLICK", "Re-running deferred loadout profile check (%s)", tostring(reason))
            end
            CC:CheckLoadoutProfileSwitch()
        end
    end)
end





function CC:BuildUnifiedMacroMap(scope)
    local macroMap = {}


    local keyGroups = {}
    for i, binding in ipairs(self.db.bindings) do
        if binding.enabled ~= false and (scope == nil or self:BindingScopeOn(binding, scope)) then
            local keyString = self:GetBindingKeyString(binding)
            if keyString then
                if not keyGroups[keyString] then
                    keyGroups[keyString] = {}
                end
                table.insert(keyGroups[keyString], {binding = binding, index = i})
            end
        end
    end


    for keyString, group in pairs(keyGroups) do

        local specialBinding = nil
        local itemBinding = nil
        for _, item in ipairs(group) do
            local actionType = item.binding.actionType
            if actionType == "target" or actionType == "menu" or 
               actionType == "focus" or actionType == "assist" or
               actionType == self.ACTION_TYPES.MENU or
               actionType == self.ACTION_TYPES.FOCUS or
               actionType == self.ACTION_TYPES.ASSIST then
                specialBinding = item.binding
                break
            elseif actionType == self.ACTION_TYPES.ITEM then
                itemBinding = item.binding
                break
            end
        end
        
        if specialBinding then


















            local specialType = specialBinding.actionType
            local hasMacroForm = (specialType == "focus" or specialType == "assist"
                or specialType == self.ACTION_TYPES.FOCUS
                or specialType == self.ACTION_TYPES.ASSIST)

            macroMap[keyString] = {
                macroText = nil,
                globalMacroText = hasMacroForm
                    and self:BuildMacroTextForBinding(specialBinding, true) or nil,
                templateBinding = specialBinding,
                keyString = keyString,
                isSpecialAction = true,
            }
            
            if DF:DebugActive("CLICK") then
                DF:Debug("CLICK", "Special: %s -> %s", tostring(keyString), tostring(specialBinding.actionType or "?"))
            end
        elseif itemBinding then

            local macroText = self:BuildMacroTextForBinding(itemBinding)
            local globalMacroText = self:BuildMacroTextForBinding(itemBinding, true)
            if macroText then
                macroMap[keyString] = {
                    macroText = macroText,
                    globalMacroText = globalMacroText,
                    templateBinding = itemBinding,
                    keyString = keyString,
                }
                
                if DF:DebugActive("CLICK") then
                    DF:Debug("CLICK", "Item: %s\n%s", tostring(keyString), tostring(macroText))
                end
            else


                if DF:DebugActive("CLICK") then
                    DF:DebugWarn("CLICK", "Item %s dropped: BuildMacroTextForBinding returned nothing",
                        tostring(keyString))
                end
            end
        else

            local macroText, templateBinding = self:BuildCombinedMacroForBindings(group)
            local globalMacroText = self:BuildCombinedMacroForBindings(group, true)
            if macroText and templateBinding then
                macroMap[keyString] = {
                    macroText = macroText,
                    globalMacroText = globalMacroText,
                    templateBinding = templateBinding,
                    keyString = keyString,
                }
                
                if DF:DebugActive("CLICK") then
                    DF:Debug("CLICK", "Macro: %s\n%s", tostring(keyString), tostring(macroText))
                end
            else



                if DF:DebugActive("CLICK") then
                    DF:DebugWarn("CLICK", "Macro %s dropped: macroText=%s templateBinding=%s",
                        tostring(keyString), tostring(macroText ~= nil), tostring(templateBinding ~= nil))
                end
            end
        end
    end
    
    return macroMap
end


















local function WriteAttr(frame, attr, value)
    frame:SetAttribute(attr, value)
    frame.dfWrittenAttrs = frame.dfWrittenAttrs or {}

    if frame.dfWrittenAttrs[attr] == nil then
        frame.dfWrittenAttrs[attr] = true
    end
end

local function WriteTypeAttr(frame, attr, value)
    frame:SetAttribute(attr, value)
    frame.dfWrittenAttrs = frame.dfWrittenAttrs or {}
    frame.dfWrittenAttrs[attr] = "type"
end



















local slotScratch = {}
local ctxScratch = {}



local BASE_BUTTON_DEFAULTS = { [1] = "target", [2] = "togglemenu" }

local function MouseSlot(modPrefix, buttonNum)
    local s = slotScratch
    s.typeAttr  = modPrefix .. "type" .. buttonNum
    s.macroAttr = modPrefix .. "macrotext" .. buttonNum
    s.unitAttr  = modPrefix .. "unit" .. buttonNum
    s.clickAttr = modPrefix .. "clickbutton" .. buttonNum
    s.isVirtual = nil
    return s
end

local function VirtualSlot(virtualBtn)
    local s = slotScratch
    s.typeAttr  = "type-" .. virtualBtn
    s.macroAttr = "macrotext-" .. virtualBtn
    s.unitAttr  = "unit-" .. virtualBtn
    s.clickAttr = "clickbutton-" .. virtualBtn
    s.isVirtual = true
    return s
end














function CC:ApplyActionToSlot(frame, slot, ctx)
    local actionType = ctx.actionType
    if not ctx.isSpecialAction then
        WriteTypeAttr(frame, slot.typeAttr, "macro")
        WriteAttr(frame, slot.macroAttr, ctx.macroText)
        return
    end

    if actionType == "menu" or actionType == self.ACTION_TYPES.MENU then
        if ctx.useProxy then
            self:RouteProxyAction(frame, slot.typeAttr, slot.clickAttr, "togglemenu", ctx.combatCond)
        else
            WriteTypeAttr(frame, slot.typeAttr, "togglemenu")
            if ctx.combatCond then
                AddCombatConditional(frame, slot.typeAttr, "togglemenu", ctx.combatCond)
            end
        end
    elseif actionType == "target" then
        if ctx.useProxy and not (ctx.plainLeftClick and not slot.isVirtual) then
            self:RouteProxyAction(frame, slot.typeAttr, slot.clickAttr, "target", ctx.combatCond)
        else
            WriteTypeAttr(frame, slot.typeAttr, "target")
            if slot.isVirtual then
                WriteAttr(frame, slot.unitAttr, "mouseover")
            end
            if ctx.combatCond then
                AddCombatConditional(frame, slot.typeAttr, "target", ctx.combatCond)
            end
        end
    elseif actionType == "focus" or actionType == self.ACTION_TYPES.FOCUS then
        WriteTypeAttr(frame, slot.typeAttr, "focus")
    elseif actionType == "assist" or actionType == self.ACTION_TYPES.ASSIST then
        WriteTypeAttr(frame, slot.typeAttr, "assist")
    end
end






function CC:ApplyBindingsToFrameUnified(frame, skipKeyboardUpdate, quiet)
    if not frame then return end
    if self:CombatGuard("bindingRefresh") then return end
    

    if not self.db.enabled then
        self:RestoreBlizzardDefaults(frame)
        return
    end
    
    local frameName = frame:GetName()
    if not frameName then return end


    local isHovered = (self.currentHoveredFrame == frame) or (frame.IsMouseOver and frame:IsMouseOver())
    if not quiet then
        if DF:DebugActive("CLICK") then
            DF:Debug("CLICK", "ApplyBindings %s hovered=%s", frameName, tostring(isHovered))
        end
    end
    if isHovered then
        if DF:DebugActive("CLICK") then
            DF:DebugWarn("CLICK", "ApplyBindings on HOVERED frame %s — bindings may flicker! caller: %s",
                frameName, debugstack(2, 1, 0) or "unknown")
        end
    end


    if not self.unifiedMacroMap then
        self.unifiedMacroMap = self:BuildUnifiedMacroMap()

        self:RefreshKeyboardBindings()
    end



    local hasAnyBindings = false
    local isDandersFrame = frame.dfIsDandersFrame == true
    local isBlizzardFrame = frame.dfIsBlizzardFrame == true







    local tpUnit = (not isDandersFrame) and (not isBlizzardFrame)
        and frame.GetAttribute and frame:GetAttribute("unit")
    local thirdPartyHasUnit = type(tpUnit) == "string" and tpUnit ~= ""
    local useProxy = isDandersFrame or isBlizzardFrame or thirdPartyHasUnit





    local frameMap = self:GetMacroMapForFrame(frame)

    for keyString, data in pairs(frameMap) do
        local binding = data.templateBinding
        if self:ShouldBindingApplyToFrame(binding, frame) then
            hasAnyBindings = true
            break
        end
    end


    if not hasAnyBindings then
        self:ClearBindingsFromFrame(frame)
        if isDandersFrame then








            self:RestoreBlizzardDefaults(frame)
            local castOnDown = self.profile and self.profile.options and self.profile.options.castOnDown
            if frame.RegisterForClicks and castOnDown then
                frame:RegisterForClicks("AnyDown")
            end
        else



            self:RestoreBlizzardDefaults(frame)
        end
        return
    end











    self:ClearBindingsFromFrame(frame, skipKeyboardUpdate, quiet)


    if frame.RegisterForClicks then
        local castOnDown = self.profile and self.profile.options and self.profile.options.castOnDown
        if castOnDown then
            frame:RegisterForClicks("AnyDown")
        else
            frame:RegisterForClicks("AnyUp")
        end
    end


    if frame.EnableMouseWheel then
        frame:EnableMouseWheel(true)
    end
    


    local coveredBaseButtons = {}


    local isThirdPartyFrame = not frame.dfIsDandersFrame and not frame.dfIsBlizzardFrame
    for keyString, data in pairs(frameMap) do
        local binding = data.templateBinding


        if self:ShouldBindingApplyToFrame(binding, frame) then
            local bindType = binding.bindType or "mouse"
            local actionType = binding.actionType or self.ACTION_TYPES.SPELL



            local isSpecialAction = data.isSpecialAction
            if isSpecialAction == nil then

                isSpecialAction = (actionType == "menu" or actionType == "target" or
                                   actionType == "focus" or actionType == "assist" or
                                   actionType == self.ACTION_TYPES.MENU or
                                   actionType == self.ACTION_TYPES.FOCUS or
                                   actionType == self.ACTION_TYPES.ASSIST)
            end




            local ctx = ctxScratch
            ctx.actionType = actionType
            ctx.isSpecialAction = isSpecialAction
            ctx.macroText = data.macroText
            ctx.combatCond = GetCombatCondition(binding)
            ctx.useProxy = useProxy
            ctx.plainLeftClick = nil

            if bindType == "mouse" then
                local buttonNum = GetButtonNumber(binding.button)
                local modPrefix = BuildModifierPrefix(binding.modifiers)








                if not buttonNum then
                    if DF:DebugActive("CLICK") then
                        DF:DebugWarn("CLICK", "Skipping binding with unrecognised button '%s' on %s",
                            tostring(binding.button), frameName)
                    end

                else

                    if modPrefix == "" then
                        coveredBaseButtons[buttonNum] = true
                    end
                    ctx.plainLeftClick = (buttonNum == 1 and modPrefix == "")

                    self:ApplyActionToSlot(frame, MouseSlot(modPrefix, buttonNum), ctx)







                    local hasMetaMod = binding.modifiers and binding.modifiers:lower():find("meta")
                    local specialViaProxy = isSpecialAction and useProxy and
                        (actionType == "target" or actionType == "menu" or actionType == self.ACTION_TYPES.MENU)
                    local wantVirtual = hasMetaMod or (not specialViaProxy and isThirdPartyFrame)
                    if wantVirtual then
                        self:ApplyActionToSlot(frame, VirtualSlot(self:GetVirtualButtonName(binding)), ctx)
                    end
                end

            elseif bindType == "key" or bindType == "scroll" then

                self:ApplyActionToSlot(frame, VirtualSlot(self:GetVirtualButtonName(binding)), ctx)
            end
        end
    end






    if not isDandersFrame then
        for btn, defaultType in pairs(BASE_BUTTON_DEFAULTS) do
            if not coveredBaseButtons[btn] then
                local currentType = frame:GetAttribute("type" .. btn)
                if not currentType or currentType == "" then
                    frame:SetAttribute("type" .. btn, defaultType)
                end
            end
        end
    end


    if not quiet then
        local finalType1 = frame:GetAttribute("type1")
        local finalMacro1 = frame:GetAttribute("macrotext1")
        if DF:DebugActive("CLICK") then
            DF:Debug("CLICK", "ApplyBindings DONE %s type1=%s macro1=%s",
                frameName, tostring(finalType1), finalMacro1 and finalMacro1:sub(1, 50) or "nil")
        end
    end



    if not skipKeyboardUpdate then
        self:UpdateFrameBindingAttributes(frame)
    end
end








function CC:GetWoWGlobalMacros()
    local macros = {}
    local numGlobal, numPerChar = GetNumMacros()
    
    for i = 1, numGlobal do
        local name, icon, body = GetMacroInfo(i)
        if name then
            table.insert(macros, {
                wowIndex = i,
                name = name,
                icon = icon,
                body = body,
                macroType = "global",
            })
        end
    end
    return macros
end


function CC:GetWoWCharacterMacros()
    local macros = {}
    local numGlobal, numPerChar = GetNumMacros()








    local MC = _G.Constants and _G.Constants.MacroConsts
    local accountMax = (MC and tonumber(MC.MAX_ACCOUNT_MACROS)) or 120
    local startIndex = accountMax + 1
    for i = startIndex, startIndex + numPerChar - 1 do
        local name, icon, body = GetMacroInfo(i)
        if name then
            table.insert(macros, {
                wowIndex = i,
                name = name,
                icon = icon,
                body = body,
                macroType = "character",
            })
        end
    end
    return macros
end


function CC:ImportWoWMacro(wowMacro)
    local source = wowMacro.macroType == "global" and "global_import" or "char_import"
    

    for _, existing in ipairs(self:GetAllMacros()) do
        if existing.originalName == wowMacro.name and existing.source == source then

            existing.body = wowMacro.body
            existing.icon = wowMacro.icon
            existing.lastSynced = time()
            return existing, "updated"
        end
    end
    

    local newMacro = {
        id = self:GenerateMacroId(),
        name = wowMacro.name,
        icon = wowMacro.icon,
        body = wowMacro.body,
        source = source,
        originalName = wowMacro.name,
        lastSynced = time(),
    }
    
    return self:SaveMacro(newMacro), "imported"
end


function CC:SyncImportedMacro(macroId)
    local macro = self:GetMacroById(macroId)
    if not macro or not macro.originalName then return false, "Not an imported macro" end
    
    local wowMacros
    if macro.source == "global_import" then
        wowMacros = self:GetWoWGlobalMacros()
    else
        wowMacros = self:GetWoWCharacterMacros()
    end
    
    for _, wowMacro in ipairs(wowMacros) do
        if wowMacro.name == macro.originalName then
            macro.body = wowMacro.body
            macro.icon = wowMacro.icon
            macro.lastSynced = time()
            return true, "Synced successfully"
        end
    end
    
    return false, "Original macro not found"
end


function CC:IsMacroOutOfSync(macroId)
    local macro = self:GetMacroById(macroId)
    if not macro or not macro.originalName then return false end
    
    local wowMacros
    if macro.source == "global_import" then
        wowMacros = self:GetWoWGlobalMacros()
    else
        wowMacros = self:GetWoWCharacterMacros()
    end
    
    for _, wowMacro in ipairs(wowMacros) do
        if wowMacro.name == macro.originalName then
            return wowMacro.body ~= macro.body
        end
    end
    

    return true
end


function CC:ConvertToCustomMacro(macroId)
    local macro = self:GetMacroById(macroId)
    if not macro then return false end
    
    macro.source = "custom"
    macro.originalName = nil
    macro.lastSynced = nil
    return true
end


function CC:BuildQuickMacro(spellName, pattern, options)
    options = options or {}
    local lines = {}
    
    if options.showTooltip ~= false then
        table.insert(lines, "#showtooltip")
    end
    
    if options.stopCasting then
        table.insert(lines, "/stopcasting")
    end
    

    local isResSpell = self:IsResurrectionSpell(spellName)
    local lifeCondition = isResSpell and "dead" or "nodead"
    
    local conditions = ""
    if pattern == "mouseover_target_self" then
        conditions = "[@mouseover,help," .. lifeCondition .. "][@target,help," .. lifeCondition .. "][@player]"
    elseif pattern == "mouseover_only" then
        conditions = "[@mouseover,help," .. lifeCondition .. "]"
    elseif pattern == "focus_mouseover_target" then
        conditions = "[@focus,help," .. lifeCondition .. "][@mouseover,help," .. lifeCondition .. "][@target,help," .. lifeCondition .. "]"
    elseif pattern == "mouseover_target" then
        conditions = "[@mouseover,help," .. lifeCondition .. "][@target,help," .. lifeCondition .. "]"
    elseif pattern == "harm_mouseover_target" then
        conditions = "[@mouseover,harm," .. lifeCondition .. "][@target,harm," .. lifeCondition .. "]"
    elseif pattern == "custom" and options.customConditions then
        conditions = options.customConditions
    end
    
    table.insert(lines, "/cast " .. conditions .. " " .. spellName)
    
    return table.concat(lines, "\n")
end


CC.COMMON_MACRO_ICONS = {

    134400,

    135915,
    135913,
    136041,
    135907,

    135812,
    135846,
    136197,
    136048,

    135894,
    136071,
    135996,
    135886,

    135932,
    135987,
    135933,
    136085,

    132355,
    132337,
    132351,
    132336,

    136243,
    136175,
    135736,
    135940,
    132320,
    134414,
    133784,
    136235,
}









DF:RegisterDebugSlash("DFSPELLDUMP", "Raw spell dump", false, "/dfspelldump")
SlashCmdList["DFSPELLDUMP"] = function(msg)
    local searchTerm = msg and msg:lower() or ""
    local o = DF:Out("Click-Casting", "spellbook dump")
    if searchTerm ~= "" then
        o:Field("Filtering for", searchTerm)
    end
    
    local bookType = Enum.SpellBookSpellBank.Player
    local numTabs = C_SpellBook.GetNumSpellBookSkillLines()
    o:Field("Total tabs", numTabs)
    
    local totalSpells = 0
    local matchedSpells = 0
    
    for tabIndex = 1, numTabs do
        local skillLineInfo = C_SpellBook.GetSpellBookSkillLineInfo(tabIndex)
        if skillLineInfo then
            local offset = skillLineInfo.itemIndexOffset
            local numSlots = skillLineInfo.numSpellBookItems
            local tabName = skillLineInfo.name or "Unknown"
            local shouldHide = skillLineInfo.shouldHide
            
            print("  " .. DF.OUT.SECTION .. "Tab " .. tabIndex .. ": " .. tabName .. " (slots: " .. numSlots .. ", hide: " .. tostring(shouldHide) .. ")|r")
            
            for i = 1, numSlots do
                local slotIndex = offset + i
                local spellBookItemInfo = C_SpellBook.GetSpellBookItemInfo(slotIndex, bookType)
                
                if spellBookItemInfo then
                    local baseSpellId = spellBookItemInfo.spellID
                    local itemType = spellBookItemInfo.itemType
                    local itemTypeName = "Unknown"
                    
                    if itemType == Enum.SpellBookItemType.Spell then
                        itemTypeName = "Spell"
                    elseif itemType == Enum.SpellBookItemType.FutureSpell then
                        itemTypeName = "FutureSpell"
                    elseif itemType == Enum.SpellBookItemType.Flyout then
                        itemTypeName = "Flyout"
                    elseif itemType == Enum.SpellBookItemType.PetAction then
                        itemTypeName = "PetAction"
                    end
                    
                    local spellInfo = baseSpellId and C_Spell.GetSpellInfo(baseSpellId)
                    local spellName = spellInfo and spellInfo.name or "nil"
                    

                    local overrideId = baseSpellId and C_Spell.GetOverrideSpell and C_Spell.GetOverrideSpell(baseSpellId)
                    local overrideName = nil
                    if overrideId and overrideId ~= baseSpellId then
                        local overrideInfo = C_Spell.GetSpellInfo(overrideId)
                        overrideName = overrideInfo and overrideInfo.name
                    end
                    
                    local isPassive = C_SpellBook.IsSpellBookItemPassive(slotIndex, bookType)
                    local isKnown = baseSpellId and C_SpellBook.IsSpellInSpellBook and 
                        C_SpellBook.IsSpellInSpellBook(baseSpellId, bookType, true)
                    

                    local matchesSearch = searchTerm == "" or 
                        (spellName and spellName:lower():find(searchTerm, 1, true)) or
                        (overrideName and overrideName:lower():find(searchTerm, 1, true))
                    
                    totalSpells = totalSpells + 1
                    
                    if matchesSearch then
                        matchedSpells = matchedSpells + 1
                        local color = isKnown and "|cff00ff00" or "|cffff0000"
                        local passiveStr = isPassive and " [PASSIVE]" or ""
                        local overrideStr = overrideName and (" -> |cffff00ff" .. overrideName .. "|r") or ""
                        print(color .. spellName .. "|r (ID: " .. tostring(baseSpellId) .. ", Type: " .. itemTypeName .. ", Known: " .. tostring(isKnown) .. passiveStr .. ")" .. overrideStr)
                    end
                end
            end
        end
    end

    o:Siblings("spelldump")
end






SlashCmdList["DFCCMOUSEOVER"] = function()
    DF:Out("Click-Casting", "mouseover resolution")
    

    local moUnit = UnitExists("mouseover") and "mouseover" or nil
    local moName = moUnit and UnitName("mouseover") or "none"
    local moGUID = moUnit and UnitGUID("mouseover") or "none"
    print("WoW mouseover unit: " .. (moUnit or "nil") .. " (" .. moName .. ")")
    print("WoW mouseover GUID: " .. moGUID)
    

    local focus = GetMouseFocus and GetMouseFocus()
    if not focus and GetMouseFoci then
        local foci = GetMouseFoci()
        focus = foci and foci[1]
    end
    
    if focus then
        local frameName = focus:GetName() or "unnamed"
        local frameUnit = (focus.GetAttribute and focus:GetAttribute("unit")) or focus.unit or "none"
        local frameType = focus:GetObjectType()
        print("Frame under mouse: " .. frameName .. " (" .. frameType .. ")")
        print("Frame unit attr: " .. tostring(frameUnit))
        

        local isRegistered = CC.registeredFrames and CC.registeredFrames[focus]
        print("Is registered: " .. tostring(isRegistered))
        

        if focus.GetAttribute then
            local secureRan = focus:GetAttribute("dfSecureOnEnterRan")
            local secureBindingsSet = focus:GetAttribute("dfSecureBindingsSet")
            print("|cffff9900dfSecureOnEnterRan:|r " .. tostring(secureRan))
            print("|cffff9900dfSecureBindingsSet:|r " .. tostring(secureBindingsSet))
            if not secureRan then
                print("|cffff0000WARNING: Secure OnEnter snippet has NOT run on this frame!|r")
            elseif secureRan == "disabled" then
                print("|cffff0000WARNING: Snippet ran but dfClickCastEnabled was false!|r")
            end
            

            local bindingSnippet = focus:GetAttribute("dfBindingSnippet")
            if bindingSnippet and bindingSnippet ~= "" then
                print("  " .. DF.OUT.SECTION .. "Frame Binding Snippet|r")
                local bindCount = 0
                for _ in bindingSnippet:gmatch("SetBindingClick") do
                    bindCount = bindCount + 1
                end
                print("|cff00ff00SetBindingClick calls: " .. bindCount .. "|r")
                print(bindingSnippet)
                print("  " .. DF.OUT.SECTION .. "End Snippet|r")
            else
                print("|cffff6666No dfBindingSnippet set on frame|r")
            end
            

            local onenter = focus:GetAttribute("_onenter")
            if onenter then
                print("|cff00ff00_onenter attribute IS set|r")
            else
                print("|cffff6666_onenter attribute NOT set - frame may not support SecureHandlerEnterLeaveTemplate|r")
            end
        end
        

        if CC.header then
            local headerSnippet = CC.header:GetAttribute("df_setup_onenter")
            local dfEnabled = CC.header:GetAttribute("dfClickCastEnabled")
            print("|cff00ff00dfClickCastEnabled on header:|r " .. tostring(dfEnabled))
            
            if headerSnippet and headerSnippet ~= "" then
                print("  " .. DF.OUT.SECTION .. "Header OnEnter Snippet|r")

                local bindCount = 0
                for _ in headerSnippet:gmatch("SetBindingClick") do
                    bindCount = bindCount + 1
                end
                print("|cff00ff00SetBindingClick calls in snippet: " .. bindCount .. "|r")
                

                if #headerSnippet > 1500 then
                    print(headerSnippet:sub(1, 700))
                    print("|cffff6666... (" .. (#headerSnippet - 1400) .. " chars omitted) ...|r")
                    print(headerSnippet:sub(-700))
                else
                    print(headerSnippet)
                end
                print("  " .. DF.OUT.SECTION .. "End Snippet|r")
            else
                print("|cffff6666No df_setup_onenter set on header|r")
            end
        else
            print("|cffff6666CC.header is nil!|r")
        end
        

        if focus.GetAttribute then
            local snippet = focus:GetAttribute("dfBindingSnippet")
            if snippet and snippet ~= "" then
                print("  " .. DF.OUT.SECTION .. "Old Frame Binding Snippet (deprecated)|r")
                print(snippet)
                print("  " .. DF.OUT.SECTION .. "End Old Snippet|r")
            end
        end
        

        if focus.GetAttribute then
            print("  " .. DF.OUT.SECTION .. "Frame Attributes|r")
            for i = 1, 5 do
                local typeAttr = focus:GetAttribute("type" .. i)
                local spellAttr = focus:GetAttribute("spell" .. i)
                local macroAttr = focus:GetAttribute("macrotext" .. i)
                if typeAttr then
                    print("  type" .. i .. " = " .. tostring(typeAttr))
                    if spellAttr then print("  spell" .. i .. " = " .. tostring(spellAttr)) end
                    if macroAttr then print("  macrotext" .. i .. " = " .. tostring(macroAttr:sub(1, 80))) end
                end
            end

            local shiftType1 = focus:GetAttribute("shift-type1")
            if shiftType1 then
                print("  shift-type1 = " .. tostring(shiftType1))
                local shiftMacro = focus:GetAttribute("shift-macrotext1")
                if shiftMacro then print("  shift-macrotext1 = " .. tostring(shiftMacro:sub(1, 80))) end
            end
            

            print("  " .. DF.OUT.SECTION .. "Virtual Button Attributes (for keyboard bindings)|r")

            local virtButtons = {"Q", "F", "E", "R", "T", "G", "1", "2", "3", "4", "5",
                                 "shiftQ", "shiftF", "ctrlQ", "ctrlF", "altQ", "altF"}
            for _, vb in ipairs(virtButtons) do
                local vbType = focus:GetAttribute("type-" .. vb)
                if vbType then
                    local vbMacro = focus:GetAttribute("macrotext-" .. vb)
                    print("  type-" .. vb .. " = " .. tostring(vbType))
                    if vbMacro then print("  macrotext-" .. vb .. " = " .. tostring(vbMacro:sub(1, 60))) end
                end
            end
        end
    else
        print("No frame under mouse")
    end
end





SlashCmdList["DFCCKEYBINDS"] = function()
    DF:Out("Click-Casting", "override binding check")
    

    local keysToCheck = {"Q", "F", "E", "R", "T", "G", "1", "2", "3", "4", "5", 
                         "SHIFT-Q", "SHIFT-F", "CTRL-Q", "CTRL-F"}
    
    for _, key in ipairs(keysToCheck) do
        local action, owner = GetBindingAction(key, true)
        if action and action ~= "" then
            local ownerName = owner and owner:GetName() or "unknown"
            print(key .. " -> " .. action .. " (owner: " .. ownerName .. ")")
        end
    end
    

    local focus = GetMouseFocus and GetMouseFocus()
    if not focus and GetMouseFoci then
        local foci = GetMouseFoci()
        focus = foci and foci[1]
    end
    
    if focus and focus.dfActiveKeyboardBindings then
        print("  " .. DF.OUT.SECTION .. "Frame's tracked keyboard bindings|r")
        for _, bindKey in ipairs(focus.dfActiveKeyboardBindings) do
            print("  " .. bindKey)
        end
    end
end





SlashCmdList["DFCCDEBUGCLICKS"] = function()
    if CC.dfClickHooksArmed then
        DF:Say("Click hooks are already armed", "reload to remove them", "WARN")
        return
    end

    local hooked = 0
    if CC.registeredFrames then
        for frame in pairs(CC.registeredFrames) do
            if not frame.dfDebugClickHooked then
                frame:HookScript("PreClick", function(self, button, down)
                    if not DF:DebugActive("CLICK") then return end
                    local typeAttr = self:GetAttribute(button == "RightButton" and "type2" or "type1")
                    local macroAttr = self:GetAttribute(button == "RightButton" and "macrotext2" or "macrotext1")
                    DF:Debug("CLICK", "PreClick %s btn=%s down=%s unit=%s mouseover=%s\n  type=%s macro=%s",
                        tostring(self:GetName() or "unnamed"), tostring(button), tostring(down),
                        tostring(self:GetAttribute("unit") or self.unit or "none"),
                        tostring(UnitExists("mouseover") and UnitName("mouseover") or "none"),
                        tostring(typeAttr), tostring(macroAttr and macroAttr:sub(1, 60)))
                end)
                frame:HookScript("PostClick", function(self, button, down)
                    if DF:DebugActive("CLICK") then
                        DF:Debug("CLICK", "PostClick mouseover=%s",
                            tostring(UnitExists("mouseover") and UnitName("mouseover") or "none"))
                    end
                end)
                frame.dfDebugClickHooked = true
                hooked = hooked + 1
            end
        end
    end

    CC.dfClickHooksArmed = true
    DF:Say("Click tracing armed on " .. hooked .. " frame(s)", "enable the CLICK console category to see them")
end


SlashCmdList["DFCCBINDINGS"] = function()
    DF:Out("Click-Casting", "bindings")
    
    if not CC.db or not CC.db.bindings then
        print("No bindings found")
        return
    end
    
    for i, binding in ipairs(CC.db.bindings) do
        if binding.enabled ~= false then
            local keyStr = CC:GetBindingKeyString(binding)
            local actionType = binding.actionType or "spell"
            local spellName = binding.spellName or binding.macroId or "?"
            local fallback = binding.fallback or {}
            local fallbackStr = ""
            if fallback.mouseover then fallbackStr = fallbackStr .. "MO " end
            if fallback.target then fallbackStr = fallbackStr .. "TGT " end
            if fallback.selfCast then fallbackStr = fallbackStr .. "SELF " end
            if fallbackStr == "" then fallbackStr = "none" end
            
            print("|cff00ff00" .. (keyStr or "?") .. "|r -> " .. actionType .. ": " .. spellName .. " [fallback: " .. fallbackStr .. "]")
            

            if CC.unifiedMacroMap and CC.unifiedMacroMap[keyStr] then
                local macro = CC.unifiedMacroMap[keyStr].macroText
                if macro then
                    print("  |cff888888" .. macro:gsub("\n", " / ") .. "|r")
                end
            end
        end
    end
end



SlashCmdList["DFCCBINDCHECK"] = function()
    DF:Say("Checking override bindings for keys 1-9:")
    
    for i = 1, 9 do
        local key = tostring(i)
        local action = GetBindingAction(key, true)
        print(string.format("  Key %s: action=%s", key, tostring(action)))
    end
    
    print("  " .. DF.OUT.SECTION .. "Checking hovered frame's bindings|r")
    local frame = CC.currentHoveredFrame
    if frame then
        local frameName = frame:GetName()
        print("Frame: " .. frameName)
    else
        print("No hovered frame")
    end
end




SlashCmdList["DFCCFRAMEATTRS"] = function()
    local frame = CC.currentHoveredFrame
    if not frame then
        DF:Say("No frame currently hovered")
        return
    end
    
    local frameName = frame:GetName() or "unnamed"
    DF:Out("Click-Casting", "frame attributes — " .. frameName)
    

    print("  " .. DF.OUT.SECTION .. "Secure Event Counters|r")
    print("  _onenter fired: " .. tostring(frame:GetAttribute("dfOnEnterAttrCount") or 0))
    print("  _onenter ran snippet: " .. tostring(frame:GetAttribute("dfOnEnterRanSnippet") or "n/a"))
    print("  _onleave fired: " .. tostring(frame:GetAttribute("dfOnLeaveAttrCount") or 0))
    print("  WrapScript OnEnter: " .. tostring(frame:GetAttribute("dfWrapEnterCount") or 0))
    

    local snippet = frame:GetAttribute("dfBindingSnippet") or ""
    local lineCount = 0
    for _ in snippet:gmatch("[^\n]+") do lineCount = lineCount + 1 end
    print("  " .. DF.OUT.SECTION .. "Binding Snippet (" .. lineCount .. " lines)|r")
    if snippet ~= "" then
        for line in snippet:gmatch("[^\n]+") do
            print("  " .. line)
        end
    else
        print("  (empty)")
    end
    

    print("  " .. DF.OUT.SECTION .. "Actual Bindings (GetBindingAction)|r")
    if snippet ~= "" then
        for line in snippet:gmatch("[^\n]+") do
            local key = line:match('SetBindingClick%(true,%s*"([^"]+)"')
            if key then
                local action = GetBindingAction(key, true)
                if action and action ~= "" then
                    print(string.format("  %s -> %s", key, action))
                else
                    print(string.format("  %s -> (none/actionbar)", key))
                end
            end
        end
    else
        print("  (no snippet)")
    end
    
    print("  " .. DF.OUT.SECTION .. "Frame State|r")
    print("  registered=" .. tostring(frame.dfClickCastRegistered) .. 
          ", isDandersFrame=" .. tostring(frame.dfIsDandersFrame) ..
          ", scope=" .. tostring(CC:GetFrameScope(frame)) ..
          ", handlersSetup=" .. tostring(frame.dfKeyboardHandlersSetup))
end



SlashCmdList["DFCCLOADOUT"] = function()
    DF:Out("Click-Casting", "loadout")
    

    local specIndex = CC.GetCurrentSpec and CC.GetCurrentSpec() or C_SpecializationInfo.GetSpecialization() or 0
    local loadoutID = CC.GetCurrentLoadoutConfigID and CC.GetCurrentLoadoutConfigID() or 0
    local loadoutName = CC.GetLoadoutName and CC.GetLoadoutName(loadoutID) or "Unknown"
    local currentProfile = CC:GetActiveProfileName()
    local assignedProfile, isSpecific = CC:GetProfileForLoadout(specIndex, loadoutID)
    
    print("  Current Spec Index: " .. tostring(specIndex))
    print("  Current Loadout ID: " .. tostring(loadoutID))
    print("  Current Loadout Name: " .. tostring(loadoutName))
    print("  Current Active Profile: " .. tostring(currentProfile))
    print("  Assigned Profile for Loadout: " .. tostring(assignedProfile or "none"))
    print("  Is Specific Assignment: " .. tostring(isSpecific))
    

    local classData = CC:GetClassData()
    if classData and classData.loadoutAssignments and classData.loadoutAssignments[specIndex] then
        print("  All assignments for spec " .. specIndex .. ":")
        for lid, profile in pairs(classData.loadoutAssignments[specIndex]) do
            local lname = CC.GetLoadoutName and CC.GetLoadoutName(lid) or tostring(lid)
            print("    Loadout " .. tostring(lid) .. " (" .. lname .. ") -> " .. profile)
        end
    else
        print("  No loadout assignments found for this spec")
    end
    

    print("  Triggering CheckLoadoutProfileSwitch...")
    CC:CheckLoadoutProfileSwitch()
end


SlashCmdList["DFCCKBFALLBACK"] = function()
    DF:Out("Click-Casting", "keyboard fallback")
    

    print("  " .. DF.OUT.SECTION .. "1. Click-Casting Status:|r")
    print("  Enabled: " .. tostring(CC.db and CC.db.enabled))
    

    print("  " .. DF.OUT.SECTION .. "2. Hovercast Button:|r")
    local hcButton = CC.hovercastButton
    if hcButton then
        print("  Button exists: yes")
        print("  Button name: " .. tostring(hcButton:GetName()))
        print("  Parent: " .. tostring(hcButton:GetParent() and hcButton:GetParent():GetName()))
        print("  Has Execute method: " .. tostring(hcButton.Execute ~= nil))
        

        if hcButton.setupScript then
            local lineCount = 0
            local bindingCount = 0
            for line in hcButton.setupScript:gmatch("[^\n]+") do 
                lineCount = lineCount + 1
                if line:find("SetBindingClick") then
                    bindingCount = bindingCount + 1
                end
            end
            print("  setupScript: " .. lineCount .. " lines, " .. bindingCount .. " SetBindingClick calls")
        else
            print("  setupScript: nil")
        end
        


        if hcButton.setupScript then
            print("  Checking attributes from setupScript...")
            local foundAttrs = 0
            for suffix in hcButton.setupScript:gmatch('type%-([^"]+)') do
                local typeAttr = hcButton:GetAttribute("type-" .. suffix)
                local macroAttr = hcButton:GetAttribute("macrotext-" .. suffix)
                if typeAttr then
                    foundAttrs = foundAttrs + 1
                    print("    " .. suffix .. ": type=" .. tostring(typeAttr) .. ", macro=" .. (macroAttr and macroAttr:sub(1, 40) or "nil") .. "...")
                else
                    print("    " .. suffix .. ": MISSING (script has it but attribute not set!)")
                end
            end
            if foundAttrs == 0 then
                print("    NO ATTRIBUTES FOUND - Execute() likely failed!")
            end
        end
    else
        print("  Button exists: NO - this is a problem!")
    end
    

    print("  " .. DF.OUT.SECTION .. "3. Bindings with Fallbacks:|r")
    if CC.db and CC.db.bindings then
        local fallbackCount = 0
        for i, binding in ipairs(CC.db.bindings) do
            if binding.enabled ~= false then
                local fb = binding.fallback or {}
                if fb.mouseover or fb.target or fb.selfCast then
                    fallbackCount = fallbackCount + 1
                    local keyStr = CC:GetBindingKeyString(binding)
                    local fbStr = ""
                    if fb.mouseover then fbStr = fbStr .. "MO " end
                    if fb.target then fbStr = fbStr .. "TGT " end
                    if fb.selfCast then fbStr = fbStr .. "SELF " end
                    print("  " .. (keyStr or "?") .. " -> " .. (binding.spellName or "?") .. " [" .. fbStr .. "]")
                    

                    if CC.unifiedMacroMap and CC.unifiedMacroMap[keyStr] then
                        local data = CC.unifiedMacroMap[keyStr]
                        print("    macroText: " .. (data.macroText and data.macroText:sub(1, 60) or "nil"))
                        print("    globalMacroText: " .. (data.globalMacroText and data.globalMacroText:sub(1, 60) or "nil"))
                    else
                        print("    NOT in unifiedMacroMap!")
                    end
                end
            end
        end
        if fallbackCount == 0 then
            print("  No bindings with fallbacks found")
        end
    end
    

    print("  " .. DF.OUT.SECTION .. "4. Override Bindings (GetBindingAction):|r")
    local keysToCheck = {"Q", "E", "R", "T", "F", "G", "1", "2", "3", "4", "5",
                         "SHIFT-Q", "SHIFT-E", "CTRL-Q", "CTRL-E"}
    local foundOurs = false
    for _, key in ipairs(keysToCheck) do
        local action = GetBindingAction(key, true)
        if action and action ~= "" then
            local isOurs = action:find("DFHovercastButton") or action:find("dfbutton")
            if isOurs then
                foundOurs = true
                print("  " .. key .. " -> " .. action .. " (OURS)")
            else
                print("  " .. key .. " -> " .. action)
            end
        end
    end
    if not foundOurs then
        print("  WARNING: No keys bound to DFHovercastButton!")
        print("  This means Execute() failed or script wasn't run")
    end
    

    print("  " .. DF.OUT.SECTION .. "5. Current Unit State:|r")
    local moExists = UnitExists("mouseover")
    local tgtExists = UnitExists("target")
    print("  mouseover: " .. (moExists and UnitName("mouseover") or "none"))
    print("  target: " .. (tgtExists and UnitName("target") or "none"))
    

    print("  " .. DF.OUT.SECTION .. "6. Currently Hovered Frame:|r")
    local hoveredFrame = CC.currentHoveredFrame
    if hoveredFrame then
        print("  Frame: " .. tostring(hoveredFrame:GetName()))
    else
        print("  None (fallbacks should be active if set)")
    end
    

    print("  " .. DF.OUT.SECTION .. "7. Manual Execute Test:|r")
    if hcButton and hcButton.Execute and hcButton.setupScript then
        local success, err = pcall(function()
            hcButton:Execute(hcButton.setupScript)
        end)
        if success then
            print("  Execute() succeeded")

            local foundAfter = false
            for suffix in hcButton.setupScript:gmatch('type%-([^"]+)') do
                local typeAttr = hcButton:GetAttribute("type-" .. suffix)
                if typeAttr then
                    foundAfter = true
                    print("  After Execute: " .. suffix .. " = " .. tostring(typeAttr))
                end
            end
            if not foundAfter then
                print("  Execute returned success but attributes STILL not set!")
                print("  This suggests SecureHandlerBaseTemplate isn't working")
            end
        else
            print("  Execute() FAILED: " .. tostring(err))
        end
    else
        print("  Cannot test - missing button, Execute, or setupScript")
    end
    
    print("|cff888888Tip: If fallbacks aren't working, check that:|r")
    print("|cff888888  1. Section [7] shows attributes are set after Execute|r")
    print("|cff888888  2. Section [4] shows keys bound to DFHovercastButton|r")
end










SlashCmdList["DFCCREGISTRATION"] = function()
    local o = DF:Out("Click-Casting", "frame registration")
    if not ClickCastFrames then
        o:Line("ClickCastFrames does not exist — no click-casting addon has claimed it.", "WARN")
        return
    end
    local rows, count, idx = {}, 0, 0
    if DF.IteratePartyFrames then
        DF:IteratePartyFrames(function(frame)
            idx = idx + 1
            local status = ClickCastFrames[frame]
            local label = status == true and "registered"
                or (status == false and "explicitly excluded" or "not registered")
            local tone = status == true and DF.OUT.GOOD
                or (status == false and DF.OUT.WARN or DF.OUT.NEUTRAL)
            rows[#rows + 1] = ("party%d  %s%s|r"):format(idx, tone, label)
            if status then count = count + 1 end
        end)
    end
    o:Section("Party frames", count .. " of " .. idx .. " registered")
    o:More(rows, 10)
end


SlashCmdList["DFCCRESETCONFLICT"] = function()
    if not DandersFramesClickCastingDB then
        DF:Err("Click-casting database not loaded")
        return
    end
    DandersFramesClickCastingDB.ignoreConflictWarning = nil
    DF:Say("Conflict warning re-enabled", "it will show on next reload if conflicts are found")
end

local CC_SUBCOMMANDS = {

    { "bindings",   "DFCCBINDINGS",    false, "every binding and its macro text" },
    { "keybinds",   "DFCCKEYBINDS",    false, "keyboard binding state" },
    { "bindcheck",  "DFCCBINDCHECK",   false, "override key binding check" },
    { "frames",     "DFCCFRAMEATTRS",  false, "secure frame attributes" },
    { "loadout",    "DFCCLOADOUT",     false, "loadout internals" },
    { "spells",     "DFCCSPELLS",      false, "spellbook detection" },
    { "registration", "DFCCREGISTRATION", false, "which addon owns each frame's click-casting" },
    { "resetconflict", "DFCCRESETCONFLICT", false, "re-enable the conflict warning" },
    { "res",        "DFCCRES",         true,  "resurrection spell detection" },
    { "mouseover",  "DFCCMOUSEOVER",   true,  "mouseover resolution" },
    { "fallback",   "DFCCKBFALLBACK",  true,  "keyboard fallback diagnosis" },
    { "global",     "DFCCGLOBAL",      true,  "global bindings (apply|mouseover)" },
    { "clicks",     "DFCCDEBUGCLICKS", true,  "arm per-click tracing (until reload)" },
}

DF:RegisterDebugSlash("DFCC", "Click-casting diagnostics - run bare for the list", false, "/dfcc")
SlashCmdList["DFCC"] = function(msg)
    local word, rest = (msg or ""):match("^%s*(%S*)%s*(.-)%s*$")
    word = (word or ""):lower()

    local dev = DF:IsDevBuild()

    if word ~= "" then
        for _, e in ipairs(CC_SUBCOMMANDS) do




            if e[1] == word and (not e[3] or dev) then


                local handler = SlashCmdList[e[2]]
                if not handler and DF.EnsureOptionsLoaded and DF:EnsureOptionsLoaded() then
                    handler = SlashCmdList[e[2]]
                end
                if handler then
                    handler(rest or "")
                else
                    DF:Err("click-casting UI unavailable")
                end
                return
            end
        end
        DF:Say("unknown click-casting command '" .. word .. "'")
    end

    local o = DF:Out("Click-Casting")
    for _, e in ipairs(CC_SUBCOMMANDS) do
        if not e[3] or dev then


            o:Item("/df debug cc " .. e[1], e[4] .. (e[3] and " (dev)" or ""))
        end
    end
end
