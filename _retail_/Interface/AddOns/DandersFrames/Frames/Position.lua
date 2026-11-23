local addonName, DF = ...
local L = DF.L
local format = string.format


local headerDebug = DF:MakeDebugPrinter("HEADERS")

















local Mover = LibStub and LibStub("DandersMover-1.0", true)

local function ShortCaller(level)


    local info = debugstack(level or 2, 1, 0)
    if not info then return "?" end

    local file, line = info:match("([^\\/]+):(%d+):")
    if file then return file .. ":" .. line end
    return "?"
end



function DF:LogRaidAnchorWrite(reason, newX, newY)



    if not DF:DebugActive("RAIDPOS") then return end
    local db = DF:GetRaidDB()
    local oldX, oldY = db and db.raidAnchorX or 0, db and db.raidAnchorY or 0
    DF:Debug("RAIDPOS", "raidAnchor WRITE [%s] @ %s : (%.1f,%.1f) -> (%.1f,%.1f)",
        tostring(reason), ShortCaller(3), oldX, oldY, newX or 0, newY or 0)
end






local InCombatLockdown = InCombatLockdown





local PERM_MOVER_ACTIONS = {}

local function RefreshPermMoverActions()
    PERM_MOVER_ACTIONS = {
    NONE              = { label = L["None"],                       combatSafe = true },
    OPEN_SETTINGS     = { label = L["Open Settings"],              combatSafe = true,  fn = function() DF:ToggleGUI() end },
    UNLOCK_FRAMES     = { label = L["Unlock Frames"],              combatSafe = false, fn = function(mode)
        if mode == "raid" then DF:UnlockRaidFrames() else DF:UnlockFrames() end
    end },
    TOGGLE_TEST       = { label = L["Toggle Test Mode"],           combatSafe = false, fn = function()


        if DF.EnsureOptionsLoaded and not DF:EnsureOptionsLoaded() then return end
        if DF.ToggleTestMode then DF:ToggleTestMode() end
    end },
    SWITCH_PROFILE    = { label = L["Quick Switch Profile"],       combatSafe = false, fn = function(mode, handle) DF:ShowPermanentMoverProfilePopup(handle) end },
    SWITCH_CC_PROFILE = { label = L["Quick Switch CC Profile"],    combatSafe = false, fn = function(mode, handle) DF:ShowPermanentMoverCCProfilePopup(handle) end },
    CYCLE_PROFILE     = { label = L["Cycle Next Profile"],         combatSafe = false, fn = function() DF:CycleNextProfile() end },
    CYCLE_CC_PROFILE  = { label = L["Cycle Next CC Profile"],      combatSafe = false, fn = function() DF:CycleNextCCProfile() end },
    TOGGLE_SOLO       = { label = L["Toggle Solo Mode"],           combatSafe = false, fn = function()
        local db = DF:GetDB()
        db.soloMode = not db.soloMode
        DF:UpdateAllFrames()
        if DF.UpdateDefaultPlayerFrame then DF:UpdateDefaultPlayerFrame() end
        DF:Say(format(L["Solo mode %s"], db.soloMode and L["enabled"] or L["disabled"]))
    end },
    RELOAD_UI         = { label = L["Reload UI"],                  combatSafe = true,  fn = function() ReloadUI() end },
    READY_CHECK       = { label = L["Ready Check"],                combatSafe = true,  fn = function()



        if C_PartyInfo and C_PartyInfo.DoReadyCheck then
            C_PartyInfo.DoReadyCheck()
        else
            DoReadyCheck()
        end
    end },
    PULL_TIMER        = { label = L["Pull Timer"],                 combatSafe = true,  fn = function()
        local db = DF:GetDB()
        C_PartyInfo.DoCountdown(db.permanentMoverPullTimerDuration or 10)
    end },
    }
    DF.PERM_MOVER_ACTIONS = PERM_MOVER_ACTIONS
end

RefreshPermMoverActions()
DF:RegisterLocaleRefresh(RefreshPermMoverActions)


function DF:CycleNextProfile()
    local profiles = DF:GetProfiles()
    if not profiles or #profiles < 2 then return end
    local current = DF:GetCurrentProfile()
    for i, name in ipairs(profiles) do
        if name == current then
            DF:SetProfile(profiles[(i % #profiles) + 1])
            return
        end
    end
end

function DF:CycleNextCCProfile()
    local CC = DF.ClickCast
    if not CC then return end
    local profiles = CC:GetProfileList()
    if not profiles or #profiles < 2 then return end
    local current = CC:GetActiveProfileName()
    for i, name in ipairs(profiles) do
        if name == current then
            local nextName = profiles[(i % #profiles) + 1]
            CC:SetActiveProfile(nextName)
            CC:ApplyBindings()
            DF:Say(format(L["Click-cast profile: %s"], nextName))
            return
        end
    end
end


function DF:CreatePermanentMoverPopup()
    if DF.permanentMoverPopup then return DF.permanentMoverPopup end




    local GUIColors = DF.GUI.Colors
    local C_ELEM  = GUIColors.element
    local C_HOVER = GUIColors.hover
    local C_BORDER = GUIColors.border

    local popup = CreateFrame("Frame", "DandersFramesPermanentMoverPopup", UIParent, "BackdropTemplate")
    popup:SetFrameStrata("FULLSCREEN_DIALOG")
    popup:SetFrameLevel(200)
    DF.GUI:CreatePanelBackdrop(popup, { bgAlpha = 0.95, borderColor = { 0, 0, 0, 1 } })
    popup:EnableMouse(true)
    popup:Hide()

    popup.title = popup:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    popup.title:SetPoint("TOPLEFT", 10, -8)

    popup.buttons = {}


    popup.closer = CreateFrame("Button", nil, UIParent)
    popup.closer:SetAllPoints(UIParent)
    popup.closer:SetFrameStrata("FULLSCREEN")
    popup.closer:SetFrameLevel(199)
    popup.closer:Hide()
    popup.closer:SetScript("OnClick", function() popup:Hide() end)

    popup:SetScript("OnShow", function() popup.closer:Show() end)
    popup:SetScript("OnHide", function() popup.closer:Hide() end)


    popup:SetScript("OnShow", function(self)
        self:SetScale(DF:GetWindowState().scale or 1.0)
        self.closer:Show()
    end)

    function popup:Populate(titleText, items, currentItem, onSelect, accentR, accentG, accentB)
        self.title:SetText(titleText)
        self.title:SetTextColor(accentR or 0.45, accentG or 0.45, accentB or 0.95)


        for _, btn in ipairs(self.buttons) do btn:Hide() end

        local btnHeight = 22
        local btnWidth = 180
        local yOff = -28

        for idx, name in ipairs(items) do
            local btn = self.buttons[idx]
            if not btn then
                btn = CreateFrame("Button", nil, self, "BackdropTemplate")
                btn:SetSize(btnWidth, btnHeight)

                DF.GUI:CreateElementBackdrop(btn)
                btn.text = btn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
                btn.text:SetPoint("LEFT", 8, 0)
                btn.check = btn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
                btn.check:SetPoint("RIGHT", -8, 0)
                btn.check:SetText(">")
                self.buttons[idx] = btn
            end

            btn:SetPoint("TOPLEFT", 5, yOff)
            btn.text:SetText(name)
            btn:Show()

            local isCurrent = (name == currentItem)
            if isCurrent then
                btn:SetBackdropColor(accentR or 0.45, accentG or 0.45, accentB or 0.95, 0.3)
                btn:SetBackdropBorderColor(accentR or 0.45, accentG or 0.45, accentB or 0.95, 0.5)
                btn.text:SetTextColor(1, 1, 1)
                btn.check:SetTextColor(accentR or 0.45, accentG or 0.45, accentB or 0.95)
                btn.check:Show()
            else
                btn:SetBackdropColor(C_ELEM.r, C_ELEM.g, C_ELEM.b, C_ELEM.a)
                btn:SetBackdropBorderColor(C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.3)
                btn.text:SetTextColor(0.8, 0.8, 0.8)
                btn.check:Hide()
            end

            btn:SetScript("OnEnter", function(b)
                if not isCurrent then
                    b:SetBackdropColor(C_HOVER.r, C_HOVER.g, C_HOVER.b, 1)
                end
            end)
            btn:SetScript("OnLeave", function(b)
                if isCurrent then
                    b:SetBackdropColor(accentR or 0.45, accentG or 0.45, accentB or 0.95, 0.3)
                else
                    b:SetBackdropColor(C_ELEM.r, C_ELEM.g, C_ELEM.b, C_ELEM.a)
                end
            end)
            btn:SetScript("OnClick", function()
                onSelect(name)
                self:Hide()
            end)

            yOff = yOff - btnHeight - 2
        end

        self:SetSize(btnWidth + 10, -yOff + 5)
    end

    DF.permanentMoverPopup = popup
    return popup
end

function DF:ShowPermanentMoverProfilePopup(anchorFrame)
    local popup = DF:CreatePermanentMoverPopup()
    local profiles = DF:GetProfiles()
    if not profiles or #profiles == 0 then return end
    local current = DF:GetCurrentProfile()
    local isRaid = anchorFrame and anchorFrame.isRaid
    local acc = DF.GUI.Colors.accent
    local ar, ag, ab = acc.r, acc.g, acc.b
    if isRaid then ar, ag, ab = 1.0, 0.5, 0.2 end

    popup:Populate(L["Profiles"], profiles, current, function(name)
        DF:SetProfile(name)
    end, ar, ag, ab)

    popup:ClearAllPoints()
    popup:SetPoint("BOTTOMLEFT", anchorFrame, "TOPLEFT", 0, 4)
    popup:Show()
end

function DF:ShowPermanentMoverCCProfilePopup(anchorFrame)
    local CC = DF.ClickCast
    if not CC then return end
    local popup = DF:CreatePermanentMoverPopup()
    local profiles = CC:GetProfileList()
    if not profiles or #profiles == 0 then return end
    local current = CC:GetActiveProfileName()
    local isRaid = anchorFrame and anchorFrame.isRaid
    local acc = DF.GUI.Colors.accent
    local ar, ag, ab = acc.r, acc.g, acc.b
    if isRaid then ar, ag, ab = 1.0, 0.5, 0.2 end

    popup:Populate(L["Click-Cast Profiles"], profiles, current, function(name)
        CC:SetActiveProfile(name)
        CC:ApplyBindings()
        DF:Say(format(L["Click-cast profile: %s"], name))
    end, ar, ag, ab)

    popup:ClearAllPoints()
    popup:SetPoint("BOTTOMLEFT", anchorFrame, "TOPLEFT", 0, 4)
    popup:Show()
end

function DF:CreatePermanentMover(container, mode)
    if not container then return end

    local isRaid = (mode == "raid")
    local handleName = isRaid and "DandersFramesRaidPermanentMover" or "DandersFramesPartyPermanentMover"


    if isRaid and DF.permanentRaidMover then return end
    if not isRaid and DF.permanentPartyMover then return end

    local db = isRaid and DF:GetRaidDB() or DF:GetDB()

    local handle = CreateFrame("Button", handleName, UIParent, "BackdropTemplate")
    handle:SetSize(db.permanentMoverWidth or 20, db.permanentMoverHeight or 20)
    handle:SetFrameStrata("MEDIUM")
    handle:SetFrameLevel(100)



    DF.GUI:CreateElementBackdrop(handle, { edgeSize = 1 })


    local color = db.permanentMoverColor or {r = 0.45, g = 0.45, b = 0.95}
    handle.accentR, handle.accentG, handle.accentB = color.r, color.g, color.b
    handle.isRaid = isRaid
    handle.mode = mode

    local function GetHandleColors()
        if InCombatLockdown() then
            local cDb = isRaid and DF:GetRaidDB() or DF:GetDB()
            local cc = cDb.permanentMoverCombatColor or {r = 0.8, g = 0.15, b = 0.15}
            return cc.r, cc.g, cc.b
        end
        return handle.accentR, handle.accentG, handle.accentB
    end

    local function ApplyHandleColors(hover)
        local r, g, b = GetHandleColors()
        local inCombat = InCombatLockdown()

        local bgAlpha = (hover or inCombat) and 0.7 or 0.4
        local borderAlpha = (hover or inCombat) and 1.0 or 0.7
        handle:SetBackdropColor(r, g, b, bgAlpha)
        handle:SetBackdropBorderColor(r, g, b, borderAlpha)

        local dotR, dotG, dotB = 1, 1, 1
        if inCombat then dotR, dotG, dotB = 1, 0.6, 0.6 end
        if handle.dots then
            for _, dot in ipairs(handle.dots) do
                dot:SetColorTexture(dotR, dotG, dotB, 0.6)
            end
        end
    end

    ApplyHandleColors(false)
    handle.ApplyHandleColors = ApplyHandleColors


    handle.dots = {}
    DF:UpdatePermanentMoverDots(handle)

    handle:EnableMouse(true)
    handle:SetMovable(true)
    handle:RegisterForDrag("LeftButton")
    handle:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    handle:Hide()


    handle.fadeIn = handle:CreateAnimationGroup()
    local alphaIn = handle.fadeIn:CreateAnimation("Alpha")
    alphaIn:SetFromAlpha(0)
    alphaIn:SetToAlpha(1)
    alphaIn:SetDuration(0.2)
    handle.fadeIn:SetScript("OnPlay", function() handle:Show() end)
    handle.fadeIn:SetScript("OnFinished", function() handle:SetAlpha(1) end)

    handle.fadeOut = handle:CreateAnimationGroup()
    local alphaOut = handle.fadeOut:CreateAnimation("Alpha")
    alphaOut:SetFromAlpha(1)
    alphaOut:SetToAlpha(0)
    alphaOut:SetDuration(0.2)
    handle.fadeOut:SetScript("OnFinished", function() handle:SetAlpha(0) end)


    handle.isDragging = false

    handle:SetScript("OnEnter", function(self)
        local hoverDb = isRaid and DF:GetRaidDB() or DF:GetDB()
        if hoverDb.permanentMoverShowOnHover then
            self.fadeOut:Stop()
            self.fadeIn:Play()
        end
        ApplyHandleColors(true)

        if Mover and DF.GUI and DF:GetPositionRecord(isRaid and "raid" or "party").anchor then
            DF.GUI:ShowTooltip(self, {
                title = L["Permanent Mover"],
                tone = "caution",
                lines = { L["These frames are anchored to another frame, so dragging opens DandersMover instead."] },
            })
            self.shownAnchorTip = true
        end
    end)
    handle:SetScript("OnLeave", function(self)
        if self.shownAnchorTip then
            self.shownAnchorTip = nil
            DF.GUI:HideTooltip()
        end
        if self.isDragging then return end
        local hoverDb = isRaid and DF:GetRaidDB() or DF:GetDB()
        if hoverDb.permanentMoverShowOnHover then
            self.fadeIn:Stop()
            self.fadeOut:Play()
        end
        ApplyHandleColors(false)
    end)




    handle:SetScript("OnDragStart", function(self)




        local rec = DF:GetPositionRecord(isRaid and "raid" or "party")
        if Mover and rec.anchor then
            if isRaid then DF:UnlockRaidFrames() else DF:UnlockFrames() end
            return
        end
        if InCombatLockdown() then return end
        self.isDragging = true

        self.fadeOut:Stop()
        self.fadeIn:Stop()
        self:SetAlpha(1)


        local dragDb = isRaid and DF:GetRaidDB() or DF:GetDB()
        local pScale = UIParent:GetEffectiveScale()
        local startCursorX, startCursorY = GetCursorPosition()
        startCursorX = startCursorX / pScale
        startCursorY = startCursorY / pScale
        local sw, sh = GetScreenWidth(), GetScreenHeight()
        local anchorX = isRaid and (dragDb.raidAnchorX or 0) or (dragDb.anchorX or 0)
        local anchorY = isRaid and (dragDb.raidAnchorY or 0) or (dragDb.anchorY or 0)



        local offX, offY = 0, 0
        if isRaid then offX, offY = DF:GetRaidContainerOffset() end
        handle._offX, handle._offY = offX, offY
        local frameCX = sw / 2 + anchorX + offX
        local frameCY = sh / 2 + anchorY + offY



        if (rec.point or "CENTER") ~= "CENTER" then
            local cx, cy = container:GetCenter()
            if cx and cy then
                local ratio = container:GetEffectiveScale() / pScale
                frameCX, frameCY = cx * ratio, cy * ratio
            end
        end
        handle._cursorOffX = frameCX - startCursorX
        handle._cursorOffY = frameCY - startCursorY


        self:SetScript("OnUpdate", function()
            local cursorX, cursorY = GetCursorPosition()
            local ps = UIParent:GetEffectiveScale()
            cursorX = cursorX / ps
            cursorY = cursorY / ps

            local sww, shh = GetScreenWidth(), GetScreenHeight()
            local ox = (cursorX + handle._cursorOffX) - sww / 2
            local oy = (cursorY + handle._cursorOffY) - shh / 2

            local s = container:GetScale() or 1
            container:ClearAllPoints()
            container:SetPoint("CENTER", UIParent, "CENTER", ox / s, oy / s)

            if isRaid then
                if DF.testRaidContainer then
                    DF.testRaidContainer:ClearAllPoints()
                    DF.testRaidContainer:SetPoint("CENTER", UIParent, "CENTER", ox / s, oy / s)
                end
            else
                if DF.testPartyContainer then
                    DF.testPartyContainer:ClearAllPoints()
                    DF.testPartyContainer:SetPoint("CENTER", UIParent, "CENTER", ox / s, oy / s)
                end
            end
        end)
    end)

    handle:SetScript("OnDragStop", function(self)
        self.isDragging = false
        self:SetScript("OnUpdate", nil)


        local hoverDb = isRaid and DF:GetRaidDB() or DF:GetDB()
        if hoverDb.permanentMoverShowOnHover and not self:IsMouseOver() then
            self.fadeOut:Play()
        end
        if not self:IsMouseOver() then
            ApplyHandleColors(false)
        end

        if InCombatLockdown() then return end



        local ps = UIParent:GetEffectiveScale()
        local finalCursorX, finalCursorY = GetCursorPosition()
        finalCursorX = finalCursorX / ps
        finalCursorY = finalCursorY / ps
        local screenWidth, screenHeight = GetScreenWidth(), GetScreenHeight()
        local x = (finalCursorX + self._cursorOffX) - screenWidth / 2 - (self._offX or 0)
        local y = (finalCursorY + self._cursorOffY) - screenHeight / 2 - (self._offY or 0)

        if isRaid then




            DF:SetPositionRecord("raid", { point = "CENTER", x = x, y = y }, "DragMover:OnDragStop")
            DF:UpdateRaidContainerPosition()
        else
            DF:SetPositionRecord("party", { point = "CENTER", x = x, y = y })
            DF:UpdateContainerPosition()
        end
    end)


    handle:SetScript("OnMouseDown", function(self, button)
        self.clickButton = button
        self.isClick = true
    end)

    handle:SetScript("OnMouseUp", function(self, button)
        if self.isDragging then
            self.isClick = false
            return
        end
        if not self.isClick then return end
        self.isClick = false

        local actionDb = isRaid and DF:GetRaidDB() or DF:GetDB()
        local actionKey
        local isShift = IsShiftKeyDown()

        if button == "LeftButton" and isShift then
            actionKey = actionDb.permanentMoverActionShiftLeft
        elseif button == "LeftButton" then
            actionKey = actionDb.permanentMoverActionLeft
        elseif button == "RightButton" and isShift then
            actionKey = actionDb.permanentMoverActionShiftRight
        elseif button == "RightButton" then
            actionKey = actionDb.permanentMoverActionRight
        end

        local action = actionKey and DF.PERM_MOVER_ACTIONS[actionKey]
        if action and action.fn then
            if InCombatLockdown() and not action.combatSafe then
                DF:Say(L["Cannot use this action in combat."])
                return
            end
            action.fn(mode, self)
        end
    end)

    if isRaid then
        DF.permanentRaidMover = handle
    else
        DF.permanentPartyMover = handle
    end



    if not DF.permanentMoverEventFrame then
        DF.permanentMoverEventFrame = CreateFrame("Frame")
        DF.permanentMoverEventFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
        DF.permanentMoverEventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
        DF.permanentMoverEventFrame:SetScript("OnEvent", function(_, event)
            DF:Debug("POSITION", "Mover event: %s — scheduling anchor update in 0.2s", event)
            C_Timer.After(0.2, function()
                DF:UpdatePermanentMoverAnchor("party")
                DF:UpdatePermanentMoverAnchor("raid")
            end)
        end)
    end


    DF:UpdatePermanentMoverAnchor(mode)
    DF:UpdatePermanentMoverVisibility()
end

function DF:UpdatePermanentMoverDots(handle)
    if not handle then return end
    local w, h = handle:GetSize()


    for _, dot in ipairs(handle.dots) do
        dot:Hide()
    end


    local padding = 4
    local spacing = 6
    local cols = math.max(1, math.floor((w - padding * 2) / spacing) + 1)
    local rows = math.max(1, math.floor((h - padding * 2) / spacing) + 1)
    local totalNeeded = cols * rows


    while #handle.dots < totalNeeded do
        local dot = handle:CreateTexture(nil, "OVERLAY")
        dot:SetSize(2, 2)
        dot:SetColorTexture(1, 1, 1, 0.6)
        handle.dots[#handle.dots + 1] = dot
    end


    local gridW = (cols - 1) * spacing
    local gridH = (rows - 1) * spacing
    local startX = -gridW / 2
    local startY = -gridH / 2
    local idx = 0
    for row = 0, rows - 1 do
        for col = 0, cols - 1 do
            idx = idx + 1
            local dot = handle.dots[idx]
            dot:ClearAllPoints()
            dot:SetPoint("CENTER", handle, "CENTER", startX + col * spacing, startY + row * spacing)
            dot:Show()
        end
    end
end

function DF:UpdatePermanentMoverSize(mode)
    local isRaid = (mode == "raid")
    local handle = isRaid and DF.permanentRaidMover or DF.permanentPartyMover
    if not handle then return end

    local db = isRaid and DF:GetRaidDB() or DF:GetDB()
    handle:SetSize(db.permanentMoverWidth or 20, db.permanentMoverHeight or 20)
    DF:UpdatePermanentMoverDots(handle)
end

function DF:UpdatePermanentMoverColor(mode)
    local isRaid = (mode == "raid")
    local handle = isRaid and DF.permanentRaidMover or DF.permanentPartyMover
    if not handle then return end

    local db = isRaid and DF:GetRaidDB() or DF:GetDB()
    local color = db.permanentMoverColor or {r = 0.45, g = 0.45, b = 0.95}
    handle.accentR, handle.accentG, handle.accentB = color.r, color.g, color.b
    handle.ApplyHandleColors(false)
end

function DF:GetPermanentMoverAttachFrame(mode)
    local isRaid = (mode == "raid")
    local db = isRaid and DF:GetRaidDB() or DF:GetDB()
    local attachTo = db.permanentMoverAttachTo or "CONTAINER"
    local inTestMode = isRaid and DF.raidTestMode or DF.testMode

    if attachTo == "CONTAINER" then
        if inTestMode then
            return isRaid and DF.testRaidContainer or DF.testPartyContainer
                or isRaid and DF.raidContainer or DF.container
        end
        return isRaid and DF.raidContainer or DF.container
    end


    local targetFrame
    if inTestMode then

        local frames = isRaid and DF.testRaidFrames or DF.testPartyFrames
        if frames then
            for i = 1, #frames do
                local frame = frames[i]
                if frame and frame:IsShown() then
                    if attachTo == "FIRST" and not targetFrame then
                        targetFrame = frame
                    end
                    if attachTo == "LAST" then
                        targetFrame = frame
                    end
                end
            end
        end
    else


        local candidates = {}
        local iterateFunc = function(frame)
            if frame and frame:IsShown() and frame:GetLeft() then
                candidates[#candidates + 1] = frame
            end
        end

        if isRaid then
            DF:IterateRaidFrames(iterateFunc)
        else
            local playerFrame = DF:GetPlayerFrame()
            if playerFrame then iterateFunc(playerFrame) end
            for i = 1, 4 do
                local frame = DF:GetPartyFrame(i)
                if frame then iterateFunc(frame) end
            end
        end

        if #candidates > 0 then




            local horizontal = (db.growDirection == "HORIZONTAL")
            table.sort(candidates, function(a, b)
                local aLeft, aTop = a:GetLeft(), a:GetTop()
                local bLeft, bTop = b:GetLeft(), b:GetTop()
                if horizontal then
                    if math.abs(aLeft - bLeft) > 1 then return aLeft < bLeft end
                    return aTop > bTop
                else
                    if math.abs(aTop - bTop) > 1 then return aTop > bTop end
                    return aLeft < bLeft
                end
            end)

            if attachTo == "FIRST" then
                targetFrame = candidates[1]
            else
                targetFrame = candidates[#candidates]
            end
        end
    end


    local fallback
    if inTestMode then
        fallback = isRaid and (DF.testRaidContainer or DF.raidContainer) or (DF.testPartyContainer or DF.container)
    else
        fallback = isRaid and DF.raidContainer or DF.container
    end
    return targetFrame or fallback
end

function DF:UpdatePermanentMoverAnchor(mode)
    local isRaid = (mode == "raid")
    local handle = isRaid and DF.permanentRaidMover or DF.permanentPartyMover
    if not handle then return end

    local db = isRaid and DF:GetRaidDB() or DF:GetDB()
    local anchor = db.permanentMoverAnchor or "TOPLEFT"
    local offsetX = db.permanentMoverOffsetX or 0
    local offsetY = db.permanentMoverOffsetY or 0
    local attachFrame = DF:GetPermanentMoverAttachFrame(mode)

    if DF:DebugActive("POSITION") then
        DF:Debug("POSITION", "UpdatePermanentMoverAnchor(%s): anchor=%s offset=%.0f,%.0f attachFrame=%s",
            mode, anchor, offsetX, offsetY, attachFrame and attachFrame:GetName() or "nil")
    end

    handle:ClearAllPoints()
    handle:SetPoint(anchor, attachFrame, anchor, offsetX, offsetY)
end

function DF:UpdatePermanentMoverCombatState()
    local handles = {}
    if DF.permanentPartyMover then handles[#handles + 1] = { handle = DF.permanentPartyMover, db = DF:GetDB() } end
    if DF.permanentRaidMover then handles[#handles + 1] = { handle = DF.permanentRaidMover, db = DF:GetRaidDB() } end

    local inCombat = InCombatLockdown()

    for _, info in ipairs(handles) do
        local h, db = info.handle, info.db
        if not db.permanentMover then

        elseif db.permanentMoverHideInCombat then
            if inCombat then
                h.fadeIn:Stop()
                h.fadeOut:Stop()
                h:Hide()
            else
                h:Show()
                if db.permanentMoverShowOnHover then
                    h:SetAlpha(0)
                else
                    h:SetAlpha(1)
                end
                h.ApplyHandleColors(false)
            end
        else

            local wasShown = h:IsShown()
            if wasShown then h:Hide() end

            if inCombat and db.permanentMoverShowOnHover then
                h.fadeOut:Stop()
                h.fadeIn:Stop()
            end

            if inCombat then
                local cc = db.permanentMoverCombatColor or {r = 0.8, g = 0.15, b = 0.15}
                h:SetBackdropColor(cc.r, cc.g, cc.b, 0.7)
                h:SetBackdropBorderColor(cc.r, cc.g, cc.b, 1.0)
                if h.dots then
                    for _, dot in ipairs(h.dots) do
                        dot:SetColorTexture(1, 0.6, 0.6, 0.6)
                    end
                end
            else
                local r, g, b = h.accentR or 0.45, h.accentG or 0.45, h.accentB or 0.95
                local isHover = h:IsMouseOver()
                h:SetBackdropColor(r, g, b, isHover and 0.7 or 0.4)
                h:SetBackdropBorderColor(r, g, b, isHover and 1.0 or 0.7)
                if h.dots then
                    for _, dot in ipairs(h.dots) do
                        dot:SetColorTexture(1, 1, 1, 0.6)
                    end
                end
            end

            if wasShown then
                h:Show()
                if inCombat or not db.permanentMoverShowOnHover then
                    h:SetAlpha(1)
                elseif not h:IsMouseOver() then
                    h:SetAlpha(0)
                end
            end
        end
    end
end

function DF:UpdatePermanentMoverVisibility()
    local inCombat = InCombatLockdown()
    if DF:DebugActive("POSITION") then
        DF:Debug("POSITION", "UpdatePermanentMoverVisibility: combat=%s", tostring(inCombat))
    end


    if DF.permanentPartyMover then
        local db = DF:GetDB()

        local show = db.permanentMover and db.locked and not DF.raidTestMode and not IsInRaid()
        if DF:DebugActive("POSITION") then
            DF:Debug("POSITION", "  Party mover: enabled=%s locked=%s show=%s",
                tostring(db.permanentMover), tostring(db.locked), tostring(show))
        end
        if show then
            if inCombat and db.permanentMoverHideInCombat then
                DF.permanentPartyMover:Hide()
            else
                DF.permanentPartyMover:Show()
                if db.permanentMoverShowOnHover and not DF.permanentPartyMover:IsMouseOver() then
                    DF.permanentPartyMover:SetAlpha(0)
                else
                    DF.permanentPartyMover:SetAlpha(1)
                end
                DF.permanentPartyMover.ApplyHandleColors(false)
            end
            DF.container:SetMovable(true)
        else
            DF.permanentPartyMover:Hide()
            if db.locked and not db.permanentMover then
                DF.container:SetMovable(false)
            end
        end
    end


    if DF.permanentRaidMover and DF.raidContainer then
        local db = DF:GetRaidDB()
        local raidEnabled = db.permanentMover
        if DF:DebugActive("POSITION") then
            DF:Debug("POSITION", "  Raid mover: enabled=%s locked=%s inRaid=%s testMode=%s",
                tostring(raidEnabled), tostring(db.raidLocked), tostring(IsInRaid()), tostring(DF.raidTestMode))
        end

        if DF.raidTestMode and not raidEnabled then
            raidEnabled = DF:GetDB().permanentMover
        end

        local inRaid = IsInRaid() or DF.raidTestMode
        local show = raidEnabled and db.raidLocked and inRaid

        if DF.testMode then show = false end
        if show then
            if inCombat and db.permanentMoverHideInCombat then
                DF.permanentRaidMover:Hide()
            else
                DF.permanentRaidMover:Show()
                if db.permanentMoverShowOnHover and not DF.permanentRaidMover:IsMouseOver() then
                    DF.permanentRaidMover:SetAlpha(0)
                else
                    DF.permanentRaidMover:SetAlpha(1)
                end
                DF.permanentRaidMover.ApplyHandleColors(false)
            end











            if not inCombat then
                DF.raidContainer:SetMovable(true)
            end
        else
            DF.permanentRaidMover:Hide()
            if db.raidLocked and not db.permanentMover and not inCombat then
                DF.raidContainer:SetMovable(false)
            end
        end
    end
end




function DF:CenterFrames(mode)
    if mode == "raid" then
        DF:SetPositionRecord("raid", { point = "CENTER", x = 0, y = 0 }, "CenterFrames")

        if DF.AutoProfilesUI and DF.AutoProfilesUI:IsEditing() then
            DF.AutoProfilesUI:SetProfileSetting("raidAnchorX", 0)
            DF.AutoProfilesUI:SetProfileSetting("raidAnchorY", 0)
            if DF.GUI and DF.GUI.UpdatePositionOverrideIndicator then
                DF.GUI.UpdatePositionOverrideIndicator()
            end
        end
        DF:UpdateRaidContainerPosition()
        DF:Say(L["Raid frames centered."])
    else


        DF:SetPositionRecord("party", { point = "CENTER", x = 0, y = 0 })
        DF:UpdateContainerPosition()
        DF:UpdateAllFrames()
        DF:Say(L["Frames centered on screen."])
    end
end


























local RECORD_SPECS = {
    party = { key = "position", xKey = "anchorX", yKey = "anchorY", x = 0, y = -325,
              db = function() return DF:GetDB() end },
    raid  = { key = "position", xKey = "raidAnchorX", yKey = "raidAnchorY", x = -6.666610717773438, y = -25,
              db = function() return DF:GetRaidDB() end, fold = true, route = true },


    personal = { key = "personalTargetedPosition", xKey = "personalTargetedSpellX", yKey = "personalTargetedSpellY",
                 x = 0, y = -150, fold = true, route = true,
                 db = function() return DF.GetPersonalTargetedDB and DF:GetPersonalTargetedDB() or DF:GetDB() end },
    targetedList = { key = "targetedListPosition", xKey = "targetedListX", yKey = "targetedListY", x = 0, y = -10,
                     fold = true, db = function() return DF:GetDB("party") end },
}

local function recordSpec(mode)
    return RECORD_SPECS[mode] or RECORD_SPECS.party
end














local lastNoted = setmetatable({}, { __mode = "k" })

local function noteRecord(rec, x, y)
    local m = lastNoted[rec]
    if not m then
        m = {}
        lastNoted[rec] = m
    end
    m.x, m.y = x, y
end




local function recordUnchanged(rec)
    local m = lastNoted[rec]
    return (not m) or (m.x == rec.x and m.y == rec.y)
end

local function copyAnchor(a)
    if type(a) ~= "table" then return nil end
    local c = {
        target = a.target, mode = a.mode, edge = a.edge, align = a.align,
        point = a.point, relPoint = a.relPoint,
        offsetX = a.offsetX, offsetY = a.offsetY,

        mirrorX = a.mirrorX, mirrorY = a.mirrorY, mirrorPosX = a.mirrorPosX, mirrorPosY = a.mirrorPosY,
    }
    if type(a.fallback) == "table" then
        local fb = a.fallback
        c.fallback = {
            target = fb.target, mode = fb.mode, edge = fb.edge, align = fb.align,
            point = fb.point, relPoint = fb.relPoint,
            offsetX = fb.offsetX, offsetY = fb.offsetY,
        }
    end
    return c
end



















local followsProfile = setmetatable({}, { __mode = "k" })



local function layoutRaidRecord(spec, db)
    if not spec.route or db ~= DF:GetRaidDB() then return nil end
    local ov = DF.raidOverrides
    if type(ov) ~= "table" then return nil end
    local rec = ov[spec.key]
    if type(rec) == "table" then
        if followsProfile[rec] and recordUnchanged(rec) then
            local base = DF._realRaidDB and DF._realRaidDB[spec.key]
            if type(base) == "table" then
                rec.point = base.point or "CENTER"
                rec.anchor = copyAnchor(base.anchor)
            end
        end
        return rec
    end
    if ov[spec.xKey] ~= nil or ov[spec.yKey] ~= nil then
        rec = {
            point = "CENTER",
            x = tonumber(db[spec.xKey]) or spec.x,
            y = tonumber(db[spec.yKey]) or spec.y,
        }
    else
        local base = db[spec.key]
        if type(base) == "table" then
            rec = {
                point = base.point or "CENTER",
                x = tonumber(base.x) or tonumber(db[spec.xKey]) or spec.x,
                y = tonumber(base.y) or tonumber(db[spec.yKey]) or spec.y,
                anchor = copyAnchor(base.anchor),
            }
            followsProfile[rec] = true
        else
            rec = {
                point = "CENTER",
                x = tonumber(db[spec.xKey]) or spec.x,
                y = tonumber(db[spec.yKey]) or spec.y,
            }
        end
    end
    ov[spec.key] = rec
    return rec
end



local function writeRecord(rec, pos, x, y)
    if rec == pos then

        rec.point = rec.point or "CENTER"
        rec.x, rec.y = x, y
        return
    end



    local prev = rec.anchor
    rec.point = pos.point or "CENTER"
    rec.x, rec.y = x, y
    rec.anchor = nil
    if type(pos.anchor) == "table" then

        rec.anchor = copyAnchor(pos.anchor)
    else
        rec.anchor = prev
    end
end




function DF:GetPositionRecord(mode)
    local spec = recordSpec(mode)
    local db = spec.db()


    if not db or db == DF.PartyDefaults or db == DF.RaidDefaults then
        return { point = "CENTER", x = spec.x, y = spec.y }
    end

    local rec = layoutRaidRecord(spec, db) or db[spec.key]
    if type(rec) ~= "table" then
        rec = {
            point = "CENTER",
            x = tonumber(db[spec.xKey]) or spec.x,
            y = tonumber(db[spec.yKey]) or spec.y,
        }
        db[spec.key] = rec
    end
    rec.point = rec.point or "CENTER"

    if spec.fold then










        local sx, sy = tonumber(db[spec.xKey]), tonumber(db[spec.yKey])
        if sx and sy then
            if (sx ~= rec.x or sy ~= rec.y) and recordUnchanged(rec) then
                rec.x, rec.y = sx, sy
            end
            if sx == rec.x and sy == rec.y then
                noteRecord(rec, sx, sy)
            end
        end
        rec.x = tonumber(rec.x) or spec.x
        rec.y = tonumber(rec.y) or spec.y
    else
        rec.x = tonumber(rec.x) or spec.x
        rec.y = tonumber(rec.y) or spec.y
    end
    return rec
end




local LIB_REASONS = { reapply = true, parent = true, discard = true }


local function layoutOwnsPosition(spec)
    local ov = DF.raidOverrides
    if type(ov) ~= "table" then return false end
    if ov[spec.xKey] ~= nil or ov[spec.yKey] ~= nil then return true end
    local rec = ov[spec.key]
    return type(rec) == "table" and not followsProfile[rec]
end







function DF:SetPositionRecord(mode, pos, reason, libReason)
    if type(pos) ~= "table" then return end
    local spec = recordSpec(mode)
    local db = spec.db()
    if not db or db == DF.PartyDefaults or db == DF.RaidDefaults then return end

    local x = tonumber(pos.x) or 0
    local y = tonumber(pos.y) or 0



    if spec.route and db == DF:GetRaidDB() then
        if spec == RECORD_SPECS.raid and DF.LogRaidAnchorWrite then
            DF:LogRaidAnchorWrite(reason or libReason or "SetPositionRecord", x, y)
        end






        if LIB_REASONS[libReason] and DF.raidOverrides and not layoutOwnsPosition(spec) then
            local real = DF._realRaidDB
            local base = real and real[spec.key]
            if type(base) == "table" then
                base.x, base.y = x, y
                noteRecord(base, x, y)
            end
            if real then real[spec.xKey], real[spec.yKey] = x, y end
            local live = layoutRaidRecord(spec, db)
            if live then
                live.x, live.y = x, y
                noteRecord(live, x, y)
            end
            return
        else






            local apu = DF.AutoProfilesUI
            local routed = false
            if apu then
                if spec == RECORD_SPECS.raid then

                    routed = apu.SetActiveLayoutRaidPosition and apu:SetActiveLayoutRaidPosition(x, y)
                else

                    routed = apu.SetActiveLayoutRaidPair and apu:SetActiveLayoutRaidPair(spec.xKey, spec.yKey, x, y)
                end
            end
            if routed then




                local live = layoutRaidRecord(spec, db)
                if live then
                    writeRecord(live, pos, x, y)
                    followsProfile[live] = nil
                    noteRecord(live, x, y)
                    if apu.SetActiveLayoutRaidRecord then
                        apu:SetActiveLayoutRaidRecord(live, spec.key, spec.xKey, spec.yKey)
                    end
                end
                return
            end
        end
    end

    local rec = db[spec.key]
    if type(rec) ~= "table" then
        rec = {}
        db[spec.key] = rec
    end

    writeRecord(rec, pos, x, y)


    db[spec.xKey], db[spec.yKey] = x, y
    noteRecord(rec, x, y)
end

function DF:UpdateContainerPosition()
    local db = DF:GetDB()
    local rec = DF:GetPositionRecord("party")
    local point = rec.point or "CENTER"
    local x, y = rec.x or 0, rec.y or 0
    local scale = db.frameScale or 1.0




    DF.container:SetScale(scale)
    DF.container:ClearAllPoints()
    DF.container:SetPoint(point, UIParent, "CENTER", x / scale, y / scale)


    if DF.testPartyContainer then
        DF.testPartyContainer:SetScale(scale)
        DF.testPartyContainer:ClearAllPoints()
        DF.testPartyContainer:SetPoint(point, UIParent, "CENTER", x / scale, y / scale)
    end
end






local abs, GetTime = math.abs, GetTime
local PING_EPS, PING_WINDOW, PING_BOUNCES, PING_QUIET = 0.5, 3, 3, 30
local ping = { trail = {} }

function DF:NoteRaidContainerMove(cx, cy, rec)
    if ping.x1 and abs(cx - ping.x1) <= PING_EPS and abs(cy - ping.y1) <= PING_EPS then return end
    local now = GetTime()
    local trail = ping.trail
    if DF:DebugActive("RAIDPOS") then
        trail[#trail + 1] = string.format("(%.1f,%.1f)@%s", cx, cy, ShortCaller(4))
        if #trail > 6 then table.remove(trail, 1) end
    end
    if ping.x2 and abs(cx - ping.x2) <= PING_EPS and abs(cy - ping.y2) <= PING_EPS then
        if not ping.t0 or now - ping.t0 > PING_WINDOW then ping.t0, ping.n = now, 0 end
        ping.n = ping.n + 1
        if ping.n >= PING_BOUNCES and now - (ping.warned or -PING_QUIET) >= PING_QUIET then
            ping.warned = now
            local apu = DF.AutoProfilesUI
            local layout = apu and apu.activeRuntimeProfile
            if DF:DebugActive("RAIDPOS") then
                DF:DebugWarn("RAIDPOS",
                    "raid container bounced %d times in %.1fs between (%.1f,%.1f) and (%.1f,%.1f) -- layout=%s editing=%s anchored=%s moverSession=%s trail=%s",
                    ping.n, now - ping.t0, cx, cy, ping.x1, ping.y1,
                    tostring(layout and layout.name or "none"),
                    tostring(apu and apu.IsEditing and apu:IsEditing() or false),
                    tostring(rec and rec.anchor and rec.anchor.target or false),
                    tostring(Mover and Mover:IsUnlocked() or false),
                    #trail > 0 and table.concat(trail, " ") or "(turn on RAIDPOS for callers)")
            end
        end
    end
    ping.x2, ping.y2 = ping.x1, ping.y1
    ping.x1, ping.y1 = cx, cy
end







function DF:GetRaidContainerOffset()
    local dx, dy = 0, 0
    if DF.ComputeRaidContainerCompensation then
        dx, dy = DF:ComputeRaidContainerCompensation()
    end
    if DF.ComputeRaidMainGroupAnchorOffset then
        local ax, ay = DF:ComputeRaidMainGroupAnchorOffset()
        dx, dy = dx + ax, dy + ay
    end
    return dx, dy
end

function DF:UpdateRaidContainerPosition()
    if not DF.raidContainer then return end
    if InCombatLockdown() then return end

    local db = DF:GetRaidDB()


    local rec = DF:GetPositionRecord("raid")
    local point = rec.point or "CENTER"
    local x, y = rec.x or 0, rec.y or 0
    local scale = db.frameScale or 1.0







    local dx, dy = DF:GetRaidContainerOffset()
    local cx, cy = x + dx, y + dy



    if DF:DebugActive("RAIDPOS") then
        if dx ~= 0 or dy ~= 0 then
            DF:Debug("RAIDPOS", "UpdateRaidContainerPosition @ %s : applying (%.1f,%.1f) +comp(%.1f,%.1f) -> (%.1f,%.1f) scale=%.3f combat=%s",
                ShortCaller(3), x, y, dx, dy, cx, cy, scale, tostring(InCombatLockdown()))
        else
            DF:Debug("RAIDPOS", "UpdateRaidContainerPosition @ %s : applying (%.1f,%.1f) scale=%.3f combat=%s",
                ShortCaller(3), x, y, scale, tostring(InCombatLockdown()))
        end
    end

    if DF.NoteRaidContainerMove then DF:NoteRaidContainerMove(cx, cy, rec) end

    DF.raidContainer:SetScale(scale)
    DF.raidContainer:ClearAllPoints()
    DF.raidContainer:SetPoint(point, UIParent, "CENTER", cx / scale, cy / scale)




    if DF.testRaidContainer then
        DF.testRaidContainer:SetScale(scale)
        DF.testRaidContainer:ClearAllPoints()
        DF.testRaidContainer:SetPoint(point, UIParent, "CENTER", cx / scale, cy / scale)
    end
end

function DF:UnlockFrames()
    if InCombatLockdown() then
        DF:Err(L["Cannot unlock frames during combat."])
        return
    end



    if not Mover then
        DF:Say(L["DandersMover is disabled. Re-enable it in the AddOns list, or turn on Enable Permanent Mover under Frame options for a basic drag handle."])
        DF.unlockWithoutMover = true
        return
    end





    if DF.EnsureOptionsLoaded and not DF:EnsureOptionsLoaded() then
        return
    end





    local filter = DF.MoverBridge and DF.MoverBridge:SessionFilter("party") or "DandersFrames"
    if type(filter) == "table" and #filter.keys == 0 then
        DF:Say(format(L["All %s movers are turned off under DandersFrames in /mover config."], L["Party Frames"]))
        return
    end
    if DF.MoverBridge then DF.MoverBridge:RequestScope("party") end
    Mover:Unlock(filter)
end

function DF:LockFrames()



    if Mover and Mover:IsUnlocked() then
        Mover:Lock()
        return
    end

    local db = DF:GetDB()
    db.locked = true


    DF:UpdatePermanentMoverVisibility()


    if DF.displayLockButton and DF.displayLockButton.Text then
        DF.displayLockButton.Text:SetText(L["Unlock Frames"])
    end


    if DF.GUI then
        if DF.GUI.UpdateLockButtonState then DF.GUI.UpdateLockButtonState() end
        if DF.GUI.UpdateTestButtonState then DF.GUI.UpdateTestButtonState() end
    end

    DF:Say(L["Frames locked."])
end
















local function standDownForEditMode()
    if InCombatLockdown() then return end





    if Mover and Mover:IsUnlocked() then
        Mover:Lock()
    end

    local partyDb = DF.GetDB and DF:GetDB()
    if partyDb and not partyDb.locked then
        partyDb.locked = true
        if DF.LockFrames then DF:LockFrames() end
    end

    local raidDb = DF.GetRaidDB and DF:GetRaidDB()
    if raidDb and not raidDb.raidLocked then
        raidDb.raidLocked = true
        if DF.LockRaidFrames then DF:LockRaidFrames() end
    end






    if DF.SetTestModeOwner then
        DF:SetTestModeOwner("party", "user", false, true)
        DF:SetTestModeOwner("raid", "user", false, true)
    end
end

if EventRegistry and EventRegistry.RegisterCallback then
    EventRegistry:RegisterCallback("EditMode.Enter", standDownForEditMode, DF)
end































local API_PINNED_PREFIX = "pinned"




function DF:ResolvePositionTarget(id)
    if type(id) ~= "string" then return nil end

    if id == "party" or id == "raid" then
        local db = (id == "raid") and DF:GetRaidDB() or DF:GetDB()
        if not db then return nil end
        local rec = DF:GetPositionRecord(id)
        return {
            id      = id,
            kind    = id,
            label   = (id == "raid") and "Raid Frames" or "Party Frames",
            enabled = true,
            point   = rec.point or "CENTER",




            anchor  = rec.anchor and {
                target = rec.anchor.target, mode = rec.anchor.mode,
                edge = rec.anchor.edge, align = rec.anchor.align,
                point = rec.anchor.point, relPoint = rec.anchor.relPoint,
                offsetX = rec.anchor.offsetX, offsetY = rec.anchor.offsetY,
            } or nil,
            read    = function()
                local r = DF:GetPositionRecord(id)
                return tonumber(r.x) or 0, tonumber(r.y) or 0
            end,







            write   = function(x, y)
                local r = DF:GetPositionRecord(id)
                DF:SetPositionRecord(id, { point = r.point or "CENTER", x = x, y = y,
                                           anchor = r.anchor }, "API:SetPosition")
                if id == "raid" then
                    if DF.UpdateRaidContainerPosition then DF:UpdateRaidContainerPosition() end
                else
                    if DF.UpdateContainerPosition then DF:UpdateContainerPosition() end
                end
            end,
        }
    end

    local setIndex = id:match("^" .. API_PINNED_PREFIX .. "(%d+)$")
    if setIndex then
        setIndex = tonumber(setIndex)
        local pf = DF.PinnedFrames
        if not (pf and pf.GetSetForPosition) then return nil end
        if not setIndex or setIndex < 1 or setIndex > (pf.MAX_SETS or 0) then return nil end
        local set = pf:GetSetForPosition(setIndex)
        if not set then return nil end




        local raid = pf.IsPositionTargetRaid and pf:IsPositionTargetRaid() or false
        local pos = pf.GetPositionRecord and pf:GetPositionRecord(setIndex, raid) or set.position
        if not pos then return nil end
        local label = pf.GetPositionPanelLabel and pf:GetPositionPanelLabel(setIndex)
        local a = pos.anchor
        return {
            id       = id,
            kind     = "pinned",
            setIndex = setIndex,
            label    = label or ("Pinned " .. setIndex),
            enabled  = set.enabled and true or false,
            point    = pos.point or "CENTER",
            anchorTo = pos.anchorTo,
            anchor   = a and {
                target = a.target, mode = a.mode, edge = a.edge, align = a.align,
                point = a.point, relPoint = a.relPoint, offsetX = a.offsetX, offsetY = a.offsetY,
            } or nil,
            read     = function()
                return pf.ReadXY(pos)
            end,
            write    = function(x, y)
                if pf.CommitSetPosition then
                    pf:CommitSetPosition(setIndex, raid, { point = pos.point, x = x, y = y })
                else
                    pf.WriteXY(set, pos.point, x, y)
                    if pf.ApplySetPosition then pf:ApplySetPosition(setIndex) end
                end
            end,
        }
    end

    return nil
end





function DF:ListPositionTargets()
    local out = { "party", "raid" }
    local pf = DF.PinnedFrames
    if pf and pf.GetSetForPosition then
        for i = 1, (pf.MAX_SETS or 0) do
            if pf:GetSetForPosition(i) then
                out[#out + 1] = API_PINNED_PREFIX .. i
            end
        end
    end
    return out
end
