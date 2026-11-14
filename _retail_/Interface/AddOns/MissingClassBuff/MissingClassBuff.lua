--- Missing Class Buff
--- Written by Kaloryth

local ADDON_NAME, MCB = ...
local LEM = LibStub('LibEditMode')
local MSQ = LibStub("Masque", true)
--the old globals only exist while the loadDeprecationFallbacks CVar is on
local IsEncounterInProgress = C_InstanceEncounter.IsEncounterInProgress
local GetSpecialization = C_SpecializationInfo.GetSpecialization
local GetSpecializationInfo = C_SpecializationInfo.GetSpecializationInfo

local MyAddon = LibStub("AceAddon-3.0"):NewAddon(
    ADDON_NAME,
    "AceConsole-3.0",
    "AceEvent-3.0"
)
MCB.MyAddon = MyAddon
MCB.MISSING_FRAME = CreateFrame('Frame', 'MCBFrame', UIParent)
MCB.MISSING_FRAME:Hide()

MCB.SECURE_BUTTON = CreateFrame("Button", "MCBSecureCastButton", UIParent, "SecureActionButtonTemplate")
--hides the clickable button during combat -- leaves it hidden after combat ends
RegisterStateDriver(MCB.SECURE_BUTTON, "visibility", "[combat] hide; nil")
--one time setup of the protected button happens here while the addon loads, which is allowed even after a /reload in
--combat, instead of depending on the first layout callback coming before combat lockdown
MCB.SECURE_BUTTON:EnableMouse(true)
MCB.SECURE_BUTTON:RegisterForClicks("AnyUp", "AnyDown")
MCB.SECURE_BUTTON:SetFrameStrata("MEDIUM")
MCB.SECURE_BUTTON:SetFrameLevel(MCB.MISSING_FRAME:GetFrameLevel() + 20)
--the cast key is only bound while the button is visible, so the rest of the time (no reminder, combat, edit mode,
--clicking off, ui hidden) the key does its usual action. the button is protected, so these snippets also run when the
--state driver hides it at the pull, which is the only way a binding can be removed in combat
local castKeyHeader = CreateFrame("Frame", nil, nil, "SecureHandlerBaseTemplate")
SecureHandlerWrapScript(MCB.SECURE_BUTTON, "OnShow", castKeyHeader, [[
    local key = self:GetAttribute("mcb-castkey")
    if key then
        self:SetBindingClick(false, key, "MCBSecureCastButton", "LeftButton")
    end
]])
SecureHandlerWrapScript(MCB.SECURE_BUTTON, "OnHide", castKeyHeader, "self:ClearBindings()")
--fallback: hiding leaves the last spell on the button, so a press that still reaches a hidden button is cancelled (false = no click)
SecureHandlerWrapScript(MCB.SECURE_BUTTON, "OnClick", castKeyHeader, "if not self:IsShown() then return false end")

--edit mode layouts: preset and account layouts are shared by every character and saved by name in
--MissingClassBuffDB.layouts. a character layout belongs to one character, two alts can each have their own "Raid",
--so it's saved in MissingClassBuffDB.characterLayouts[guid].
--a name doesn't always say which one: edit mode only refuses names the current character can see, so a character
--layout made here and an account layout made on an alt can share one. the active layout is told apart by its place in
--the list instead, the way the game does it, and the name lookups below are only for layouts that aren't active
local characterLayoutNames, accountLayoutNames = {}, {}
local previousCharacterLayoutNames, previousAccountLayoutNames = {}, {}
local activeLayoutName, activeIsCharacterLayout = nil, false

local function isCharacterLayoutType(layout)
    return layout and layout.layoutType == Enum.EditModeLayoutType.Character or false
end

--rebuilt when the layouts change (login, switching, create, rename, delete), not on every read. the sets from before
--are kept so 'create' and 'delete' can tell which layout came or went
function MCB.refreshLayoutTypes()
    local layoutInfo = C_EditMode.GetLayouts()
    if not layoutInfo then
        return nil
    end
    previousCharacterLayoutNames, characterLayoutNames = characterLayoutNames, previousCharacterLayoutNames
    previousAccountLayoutNames, accountLayoutNames = accountLayoutNames, previousAccountLayoutNames
    wipe(characterLayoutNames)
    wipe(accountLayoutNames)
    for _, layout in ipairs(layoutInfo.layouts) do
        if isCharacterLayoutType(layout) then
            characterLayoutNames[layout.layoutName] = true
        else
            accountLayoutNames[layout.layoutName] = true
        end
    end
    --the active index counts the preset layouts (Modern, Classic, and Gamepad on Forever), the saved list starts after
    --them. the same count blizzard's own edit mode uses
    local active = layoutInfo.activeLayout and layoutInfo.layouts[layoutInfo.activeLayout - Enum.EditModePresetLayoutsMeta.NumValues]
    activeLayoutName = active and active.layoutName
    activeIsCharacterLayout = isCharacterLayoutType(active)
    return layoutInfo
end

--a name shared by a character and an account layout counts as the account one unless it's the active layout
local function isCharacterLayout(layoutName)
    if layoutName == activeLayoutName then
        return activeIsCharacterLayout
    end
    return characterLayoutNames[layoutName] and not accountLayoutNames[layoutName]
end

--this character's own table. made the first time it's needed, and that first time it takes over what older versions
--saved by name for its character layouts (they were shared then), so nobody's icon moves on the update
local function getCharacterLayouts()
    local guid = UnitGUID("player")
    if not guid then
        return nil
    end
    MissingClassBuffDB.characterLayouts = MissingClassBuffDB.characterLayouts or {}
    local layouts = MissingClassBuffDB.characterLayouts[guid]
    if not layouts then
        layouts = {}
        MissingClassBuffDB.characterLayouts[guid] = layouts
        local shared = MissingClassBuffDB.layouts or {}
        for layoutName in pairs(characterLayoutNames) do
            if shared[layoutName] then
                layouts[layoutName] = CopyTable(shared[layoutName])
            end
        end
    end
    return layouts
end

--the table a layout's settings are saved in, isCharacter overrides the lookup by name when the caller knows the type
function MCB.getLayoutStore(layoutName, isCharacter)
    MissingClassBuffDB = MissingClassBuffDB or {}
    MissingClassBuffDB.layouts = MissingClassBuffDB.layouts or {}
    if isCharacter == nil then
        isCharacter = isCharacterLayout(layoutName)
    end
    return isCharacter and getCharacterLayouts() or MissingClassBuffDB.layouts
end

--nil for a layout that was never set up
function MCB.getLayoutSettings(layoutName)
    return layoutName and MCB.getLayoutStore(layoutName)[layoutName]
end

--a layout edit mode knows about that has nothing saved yet starts from the defaults
function MCB.ensureLayoutSettings(layoutName)
    local store = MCB.getLayoutStore(layoutName)
    store[layoutName] = store[layoutName] or CopyTable(MCB.DEFAULT_SETTINGS)
    return store[layoutName]
end

--the secure button can only move out of combat, so a placement asked for during combat waits for PLAYER_REGEN_ENABLED
local pendingButtonLayout = nil

--puts the click area on the icon for this layout. the button is icon sized and placed with the frame's own anchor, which
--LibEditMode saves as whichever screen edge is closest (TOP, LEFT, BOTTOMRIGHT...), not always CENTER, so it's shifted by
--where the icon sits inside the frame from that anchor: the icon is centered horizontally at the top of the frame.
--(anchoring the button to the icon instead would lock the icon frame in combat, it's a secure button)
function MCB.placeSecureButton(layoutName)
    if InCombatLockdown() then
        pendingButtonLayout = layoutName
        return
    end
    pendingButtonLayout = nil
    local layoutSettings = MCB.getLayoutSettings(layoutName)
    if not layoutSettings then
        return
    end
    local point = layoutSettings.point
    local xGap = (layoutSettings.frameWidth - layoutSettings.iconWidth) / 2
    local yGap = layoutSettings.frameHeight - layoutSettings.iconHeight
    local xOffset = point:find("LEFT") and xGap or point:find("RIGHT") and -xGap or 0
    local yOffset = point:find("TOP") and 0 or point:find("BOTTOM") and yGap or yGap / 2
    MCB.SECURE_BUTTON:ClearAllPoints()
    MCB.SECURE_BUTTON:SetPoint(point, layoutSettings.x + xOffset, layoutSettings.y + yOffset)
    MCB.SECURE_BUTTON:SetSize(layoutSettings.iconWidth, layoutSettings.iconHeight)
end

--PLAYER_REGEN_ENABLED
function MCB.placePendingSecureButton()
    if pendingButtonLayout then
        MCB.placeSecureButton(pendingButtonLayout)
    end
end

--bindings can't change in combat, a change asked for then (profile swap) waits for PLAYER_REGEN_ENABLED
local castKeybindPending = false

--the cast key is an override binding that clicks the secure button, so it works for keyboards and controllers
--without the game's keybinding list. the OnShow/OnHide snippets bind it from the button's attribute, this stores
--the key there and redoes the binding for the button's current state
function MCB.applyCastKeybind()
    if InCombatLockdown() then
        castKeybindPending = true
        return
    end
    castKeybindPending = false
    --with clicking off the key gets its normal binding back
    local key = MyAddon.db.profile.castKeybind
    if not key or key == "" or not MyAddon.db.profile.makeIconClickable then
        key = nil
    end
    MCB.SECURE_BUTTON:SetAttribute("mcb-castkey", key)
    ClearOverrideBindings(MCB.SECURE_BUTTON)
    if key and MCB.SECURE_BUTTON:IsVisible() then
        SetOverrideBindingClick(MCB.SECURE_BUTTON, false, key, "MCBSecureCastButton", "LeftButton")
    end
end

--PLAYER_REGEN_ENABLED
function MCB.applyPendingCastKeybind()
    if castKeybindPending then
        MCB.applyCastKeybind()
    end
end

MCB.BUFF_IN_FRAME = {}
MCB.ONE_TIME_SETUP = false
MCB.MasqueGroup = nil

MCB.IGNORE_BUFF_CHECKING_IMMEDIATELY_ON_SECRET_ISSUES = false
MCB.FOUND_SECRET_VALUE_ISSUE = false

MCB.AURA_INFO_CACHE = {initialized = {}, hasSecretValueIssues = {}, arrays = {}, scannedHidden = {}}
MCB.EMPTY_TABLE = {}
MCB.UNITS_TABLE = {}
MCB.UNIT_STRINGS = {
    raid = {},
    party = {}
}
--the player and group members (party1-4, raid1-40, there's no party5), a table read instead of pattern matching on every aura event
MCB.GROUP_UNIT_TOKENS = {player = true}
for i = 1, 40 do
    MCB.UNIT_STRINGS.raid[i] = "raid" .. i
    MCB.GROUP_UNIT_TOKENS[MCB.UNIT_STRINGS.raid[i]] = true
    if i <= 4 then
        MCB.UNIT_STRINGS.party[i] = "party" .. i
        MCB.GROUP_UNIT_TOKENS[MCB.UNIT_STRINGS.party[i]] = true
    end
end

--pets (partypet1, raidpet1...), target, focus and nameplates aren't group members
function MCB.isUnitWeCareAbout(unit)
    return MCB.GROUP_UNIT_TOKENS[unit] == true
end

MCB.CHECK_THROTTLE = 0.25

--the last ally we showed as missing a buff, so the name stays put while they're still missing it
MCB.LAST_MISSING_ALLY = {buff = nil, guid = nil}

MCB.ISSECRETVALUE_AVAILABLE = false

--Handling how the frames are setup and displayed to show the missing buffs
function MCB.InitializeFrame()
    MissingClassBuffDB = MissingClassBuffDB or {}
    local function onPositionChanged(frame, layoutName, point, x, y)
        local layoutSettings = MCB.ensureLayoutSettings(layoutName)
        layoutSettings.point = point
        layoutSettings.x = x
        layoutSettings.y = y
    end

    --the layout the frame was last set up for. a layout with nothing saved starts from it, the same way a new edit mode
    --layout starts as a copy of the active one
    --(kept as the table, its name could be shared by a character and an account layout)
    local lastLayoutSettings = nil
    local function handleSettingUpFrame(layoutName)
        local store = MCB.getLayoutStore(layoutName)
        if not store[layoutName] then
            store[layoutName] = CopyTable(lastLayoutSettings or MCB.DEFAULT_SETTINGS)
        else
            local function copyMissingElements(target, source)
                for key, value in pairs(source) do
                    if target[key] == nil then
                        target[key] = value
                    end
                end
            end
            copyMissingElements(store[layoutName], MCB.DEFAULT_SETTINGS)
        end

        local layoutSettings = store[layoutName]
        lastLayoutSettings = layoutSettings
        --the frame is always 20 wider than the icon. older versions saved the icon width here, fix that on load
        layoutSettings.frameWidth = layoutSettings.iconWidth + 20
        MCB.MISSING_FRAME:ClearAllPoints()
        MCB.MISSING_FRAME:SetPoint(layoutSettings.point, layoutSettings.x, layoutSettings.y)
        MCB.MISSING_FRAME:SetSize(layoutSettings.frameWidth, layoutSettings.frameHeight)

        MCB.MISSING_FRAME.iconFrame = MCB.MISSING_FRAME.iconFrame or CreateFrame("Frame", nil, MCB.MISSING_FRAME)
        MCB.MISSING_FRAME.iconFrame:SetSize(layoutSettings.iconWidth, layoutSettings.iconHeight)
        MCB.MISSING_FRAME.iconFrame:SetPoint("TOP", MCB.MISSING_FRAME, "TOP")

        MCB.MISSING_FRAME.icon = MCB.MISSING_FRAME.icon or MCB.MISSING_FRAME.iconFrame:CreateTexture(nil, "ARTWORK")
        MCB.MISSING_FRAME.icon:SetAllPoints(MCB.MISSING_FRAME.iconFrame)
        MCB.MISSING_FRAME.icon:SetAlpha(layoutSettings.alpha)

        MCB.MISSING_FRAME.text = MCB.MISSING_FRAME.text or MCB.MISSING_FRAME:CreateFontString(nil, "OVERLAY")
        MCB.MISSING_FRAME.text:ClearAllPoints()
        
        local fontObject = _G[MCB.DEFAULT_SETTINGS.textFont] or GameFontNormal
        local font = fontObject:GetFont()
        MCB.MISSING_FRAME.text:SetFont(font, layoutSettings.fontSize, "OUTLINE")
        MCB.MISSING_FRAME.text:SetPoint("TOP", MCB.MISSING_FRAME.iconFrame, "BOTTOM", 0, -4)

        if layoutSettings.hideText then
            MCB.MISSING_FRAME.text:Hide()
        else
            MCB.MISSING_FRAME.text:Show()
        end
        if not MCB.ONE_TIME_SETUP then
            MCB.ONE_TIME_SETUP = true
            MCB.MISSING_FRAME:EnableMouse(false)

            if MSQ then
                MCB.MasqueGroup = MSQ:Group(ADDON_NAME, "MCB Icon")
                local buttonData = {
                    Icon = MCB.MISSING_FRAME.icon,
                }
                MCB.MasqueGroup:AddButton(MCB.MISSING_FRAME.iconFrame, buttonData)
            end
        end

        if MSQ and MCB.MasqueGroup then
            MCB.MasqueGroup:ReSkin()
        end

        MCB.placeSecureButton(layoutName)
    end

    LEM:RegisterCallback('layout', function(layoutName)
        MCB.refreshLayoutTypes()
        handleSettingUpFrame(layoutName)
    end)

    --a renamed layout keeps its settings under the new name (LibEditMode re-applies the layout right after this).
    --the index is its place in the saved list, which says its type exactly, and a rename doesn't change the type
    LEM:RegisterCallback('rename', function(oldName, newName, index)
        --this character's table has to exist before the names change, its first creation copies older saves by the old name
        getCharacterLayouts()
        local layoutInfo = MCB.refreshLayoutTypes()
        local layout = layoutInfo and layoutInfo.layouts[index]
        if not layout then
            return
        end
        local store = MCB.getLayoutStore(newName, isCharacterLayoutType(layout))
        if store[oldName] then
            store[newName] = store[oldName]
            store[oldName] = nil
        end
    end)

    --a deleted layout's settings go too, so a new layout given the same name later starts fresh. the name sets from
    --before the save say which type it was
    LEM:RegisterCallback('delete', function(layoutName)
        local wasCharacter = characterLayoutNames[layoutName] or previousCharacterLayoutNames[layoutName]
        local wasAccount = accountLayoutNames[layoutName] or previousAccountLayoutNames[layoutName]
        MCB.refreshLayoutTypes()
        if wasCharacter and not characterLayoutNames[layoutName] then
            MCB.getLayoutStore(layoutName, true)[layoutName] = nil
        elseif wasAccount and not accountLayoutNames[layoutName] then
            MCB.getLayoutStore(layoutName, false)[layoutName] = nil
        end
    end)

    --what a new layout is made from. edit mode's dialog gets the copied layout's info for "Copy Layout" (its type too, a
    --name alone can be both a character and an account layout) and nothing for "New Layout", which copies the active one
    local newLayoutSource = nil
    hooksecurefunc(EditModeManagerFrame, "ShowNewLayoutDialog", function(_, layoutInfo)
        newLayoutSource = layoutInfo
    end)
    --an imported layout doesn't go through that dialog, a copy that was opened and cancelled before mustn't count
    hooksecurefunc(EditModeManagerFrame, "ShowImportLayoutDialog", function()
        newLayoutSource = nil
    end)

    --a preset's name is translated, but its layoutIndex is an Enum.EditModePresetLayouts value whose key is the English
    --name LibEditMode (and so the saved settings) use: Modern, Classic, Gamepad on Forever
    local function getPresetSettings(layoutInfo)
        for presetName, presetIndex in pairs(Enum.EditModePresetLayouts) do
            if presetIndex == layoutInfo.layoutIndex then
                return MCB.getLayoutSettings(presetName)
            end
        end
    end

    --the new layout gets its settings here, the game doesn't always announce the switch to it (the active slot number
    --can stay the same). it's found by comparing the names from before and after: edit mode puts a new account layout
    --ahead of the character layouts, so LibEditMode's name and index (the end of the list) can be an existing layout
    LEM:RegisterCallback('create', function()
        if not MCB.refreshLayoutTypes() then
            return
        end
        local sourceInfo = newLayoutSource
        newLayoutSource = nil
        local source
        if sourceInfo and sourceInfo.layoutType == Enum.EditModeLayoutType.Preset then
            source = getPresetSettings(sourceInfo)
        elseif sourceInfo then
            source = MCB.getLayoutStore(sourceInfo.layoutName, isCharacterLayoutType(sourceInfo))[sourceInfo.layoutName]
        end
        source = source or lastLayoutSettings or MCB.DEFAULT_SETTINGS
        for layoutName in pairs(characterLayoutNames) do
            if not previousCharacterLayoutNames[layoutName] then
                MCB.getLayoutStore(layoutName, true)[layoutName] = CopyTable(source)
            end
        end
        for layoutName in pairs(accountLayoutNames) do
            if not previousAccountLayoutNames[layoutName] then
                MCB.getLayoutStore(layoutName, false)[layoutName] = CopyTable(source)
            end
        end
    end)

    LEM:RegisterCallback('enter', function()
        --nothing should cast while the player is positioning the frame, and the button wouldn't follow a drag anyway.
        --edit mode can't open in combat and nothing shows the button again until the exit check
        if not InCombatLockdown() then
            MCB.SECURE_BUTTON:Hide()
        end
        MCB.ShowEditModePreview()
        MCB.MISSING_FRAME:Show()
    end)

    LEM:RegisterCallback('exit', function(layoutName)
        if not layoutName then
            layoutName = LEM:GetActiveLayoutName() or "Modern"
        end
        handleSettingUpFrame(layoutName)
        --clear the preview first, the check below can be throttled or return early (pet delay) and would leave it on screen
        MCB.hideFrame()
        MCB.CheckForMissings()
    end)

    local defaultPosition = {
        point = MCB.DEFAULT_SETTINGS.point,
        x = MCB.DEFAULT_SETTINGS.x,
        y = MCB.DEFAULT_SETTINGS.y
    }

    LEM:AddFrame(MCB.MISSING_FRAME, onPositionChanged, defaultPosition)
    LEM:AddFrameSettings(MCB.MISSING_FRAME, MCB.EDIT_MODE_SETTINGS)

    --this is to deal with a really stupid bug having to do with talent swapping where Blizzard forcibly changes your layout
    local frame = CreateFrame("Frame")
    frame:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
    frame:SetScript("OnEvent", function(self, event, unit)
        if unit == "player" then
            -- We wait 1 second because Blizzard's forced layout swap 
            -- happens slightly AFTER the spec change event finishes.
            C_Timer.After(1, function()
                local layoutName = LEM:GetActiveLayoutName() or "Modern"
                handleSettingUpFrame(layoutName)
            end)
        end
    end)
end


--Setup for actually doing the buff checking
function MyAddon:OnEnable()
    MCB.LoadPlayerData()
    MCB.CheckAllLearned()
    MCB.cacheCustomItemIds()
    MCB.CHECK_THROTTLE = MyAddon.db.profile.debounceCheckThrottle
    MCB.applyCastKeybind()
    --give the login screen a moment to settle before showing anything
    C_Timer.After(5, MCB.ShowFeatureNoticeIfNeeded)
    self:RegisterEvent("PLAYER_ENTERING_WORLD", function(self, ...)
        --new instance or loading screen, unit tokens and readability can all change
        MCB.resetAuraCache(MCB.AURA_INFO_CACHE)
        MCB.instanceId = nil
        MCB.instanceDifficultyId = nil
        MCB.instanceType = nil
        --WoW can be laggy in getting instance information so we need a delayed backup
        MCB.setInstanceInformation()
        --the pet comes back a moment after the loading screen
        MCB.waitForPetAfterLoading()
        C_Timer.After(.5, function()
            MCB.setInstanceInformation()
            MCB.CheckForMissings()
        end)
        --this is a super backup
        C_Timer.After(5, function()
            MCB.setInstanceInformation()
            MCB.CheckForMissings()
        end)
    end)
    self:RegisterEvent("ZONE_CHANGED_NEW_AREA", function(self, ...)
        MCB.resetAuraCache(MCB.AURA_INFO_CACHE)
        MCB.instanceId = nil
        MCB.instanceDifficultyId = nil
        MCB.instanceType = nil
        --WoW can be laggy in getting instance information so we need a delayed backup
        MCB.setInstanceInformation()
        C_Timer.After(.5, function()
            MCB.setInstanceInformation()
            MCB.CheckForMissings()
        end)
    end)
    self:RegisterEvent("SCENARIO_UPDATE", function(self, ...)
        MCB.instanceId = nil
        MCB.instanceDifficultyId = nil
        MCB.instanceType = nil
        --WoW can be laggy in getting instance information so we need a delayed backup
        MCB.setInstanceInformation()
        C_Timer.After(1, function()
            MCB.setInstanceInformation()
            MCB.CheckForMissings()
        end)
    end)
    --to catch transition from mythic to m+
    self:RegisterEvent("CHALLENGE_MODE_START", function(self, ...)
        MCB.instanceId = nil
        MCB.instanceDifficultyId = nil
        MCB.instanceType = nil
        --WoW can be laggy in getting instance information so we need a delayed backup
        MCB.setInstanceInformation()
        MCB.CheckForMissings()
        C_Timer.After(1, function()
            MCB.setInstanceInformation()
            MCB.CheckForMissings()
        end)
    end)
    --to catch transition from mythic to m+
    self:RegisterEvent("START_TIMER", function(self, ...)
        MCB.instanceId = nil
        MCB.instanceDifficultyId = nil
        MCB.instanceType = nil
        --WoW can be laggy in getting instance information so we need a delayed backup
        MCB.setInstanceInformation()
        MCB.CheckForMissings()
        C_Timer.After(1, function()
            MCB.setInstanceInformation()
            MCB.CheckForMissings()
        end)
    end)
    self:RegisterEvent("UNIT_AURA", function(self, unit, updateInfo, ...)
        MCB.handleEventUnitAura(unit, updateInfo)
    end)
    --roster, connection and resurrect changes only matter when we buff allies
    self:RegisterEvent("GROUP_ROSTER_UPDATE", function(self, ...)
        --raid1 can be a different person now, so no cached buffs can be trusted
        MCB.resetAuraCache(MCB.AURA_INFO_CACHE)
        if MCB.alliesMatter() then
            MCB.CheckForMissings(true)
        end
    end)
    self:RegisterEvent("PLAYER_REGEN_ENABLED", function(self, ...)
        --secret auras may be readable again
        MCB.resetAuraCache(MCB.AURA_INFO_CACHE)
        --a layout change, edit mode exit or resize during combat couldn't move the click area
        MCB.placePendingSecureButton()
        MCB.applyPendingCastKeybind()
        MCB.runTalentsUpdateAfterCombat()
        MCB.CheckForMissings()
    end)
    --fired after a restriction (combat, encounter, M+ key, pvp match, map) is lifted, so secret auras are readable again.
    --checked again a moment later in case the auras aren't readable the instant the event fires. chat restrictions
    --don't touch auras
    local restrictionRecheckPending = false
    self:RegisterEvent("ADDON_RESTRICTION_STATE_CHANGED", function(self, restrictionType, state)
        if state ~= Enum.AddOnRestrictionState.Inactive or restrictionType == Enum.AddOnRestrictionType.Chat then
            return
        end
        MCB.resetAuraCache(MCB.AURA_INFO_CACHE)
        MCB.CheckForMissings()
        if not restrictionRecheckPending then
            restrictionRecheckPending = true
            C_Timer.After(.5, function()
                restrictionRecheckPending = false
                MCB.resetAuraCache(MCB.AURA_INFO_CACHE)
                MCB.CheckForMissings()
            end)
        end
    end)
    --PLAYER_REGEN_ENABLED can come before the encounter is marked over, so recheck once it is
    self:RegisterEvent("ENCOUNTER_END", function(self, ...)
        --secret auras may be readable again once the encounter is over
        MCB.resetAuraCache(MCB.AURA_INFO_CACHE)
        C_Timer.After(.5, function()
            MCB.CheckForMissings()
        end)
    end)
    --inns are subzones, so walking in or out of one doesn't fire a zone change
    self:RegisterEvent("PLAYER_UPDATE_RESTING", function(self, ...)
        if MyAddon.db.profile.ignoreWhileResting then
            MCB.CheckForMissings()
        end
    end)
    self:RegisterEvent("PLAYER_DEAD", function(self, ...)
        MCB.CheckForMissings()
    end)
    self:RegisterEvent("PLAYER_UNGHOST", function(self, ...)
        MCB.CheckForMissings()
    end)
    self:RegisterEvent("PLAYER_ALIVE", function(self, ...)
        MCB.CheckForMissings()
    end)
    self:RegisterEvent("UNIT_CONNECTION", function(self, unit, ...)
        if unit then
            MCB.invalidateUnitAuras(unit)
        end
        if MCB.alliesMatter() then
            MCB.CheckForMissings(true)
        end
    end)
    --a group member's buffs aren't sent while they're out of sight, so one who cancels a buff out there comes back still
    --cached as having it. coming back into range (about 40 yards) reads them again, and once more .5s later in case their
    --buffs arrive just after the event. the in range value can be secret, so any change counts. the unit is marked stale
    --in combat too (in combat checks still read whitelisted and overlay buffs), but the check only runs out of combat
    local rangeRecheckUnits = {}
    local rangeRecheckPending = false
    self:RegisterEvent("UNIT_IN_RANGE_UPDATE", function(self, unit)
        if MCB.ISSECRETVALUE_AVAILABLE and issecretvalue(unit) then
            return
        end
        if unit == "player" or not MCB.isUnitWeCareAbout(unit) then
            return
        end
        --always marked stale (cheap), so whatever later makes allies matter (settings, talents, profile, zone) reads them fresh
        MCB.invalidateUnitAuras(unit)
        if not MCB.alliesMatter() or InCombatLockdown() or IsEncounterInProgress() then
            return
        end
        MCB.CheckForMissings(true)
        rangeRecheckUnits[unit] = true
        if not rangeRecheckPending then
            rangeRecheckPending = true
            C_Timer.After(.5, function()
                rangeRecheckPending = false
                for recheckUnit in pairs(rangeRecheckUnits) do
                    MCB.invalidateUnitAuras(recheckUnit)
                end
                wipe(rangeRecheckUnits)
                MCB.CheckForMissings(true)
            end)
        end
    end)
    --flight paths. these also fire on fears and charms, which can't change anything mid fight
    self:RegisterEvent("PLAYER_CONTROL_LOST", function(self, ...)
        if InCombatLockdown() then
            return
        end
        C_Timer.After(.5, function()
            MCB.CheckForMissings()
        end)
    end)
    self:RegisterEvent("PLAYER_CONTROL_GAINED", function(self, ...)
        if InCombatLockdown() then
            return
        end
        C_Timer.After(.5, function()
            MCB.CheckForMissings()
        end)
    end)
    self:RegisterEvent("PET_BATTLE_OPENING_START", function(self, ...)
        C_Timer.After(.5, function()
            MCB.CheckForMissings()
        end)
    end)
    self:RegisterEvent("PET_BATTLE_CLOSE", function(self, ...)
        C_Timer.After(1, function()
            MCB.CheckForMissings()
        end)
    end)
    self:RegisterEvent("UNIT_ENTERED_VEHICLE", function(self, unit, ...)
        if not (unit == "player") then
            return
        end
        C_Timer.After(1, function()
            MCB.CheckForMissings()
        end)
    end)
    self:RegisterEvent("UNIT_EXITED_VEHICLE", function(self, unit,...)
        if not (unit == "player") then
            return
        end
        C_Timer.After(1, function()
            MCB.CheckForMissings()
        end)
    end)
    self:RegisterEvent("INCOMING_RESURRECT_CHANGED", function(self, unit)
        if not MCB.alliesMatter() then
            return
        end
        local targetUnit = unit
        -- need to wait for accept to happen
        C_Timer.After(2, function()
            if targetUnit and UnitExists(targetUnit) and not UnitIsDeadOrGhost(targetUnit) and not InCombatLockdown() and not IsEncounterInProgress() then
                MCB.CheckForMissings(true)
            end
        end)
    end)
    --fires for group members' gear too, only our own weapons matter
    --the event can come before a refreshed imbue's new time is readable, so look again shortly after
    local inventoryRecheckPending = false
    self:RegisterEvent("UNIT_INVENTORY_CHANGED", function(self, unit)
        if unit == "player" and MCB.BuffsHaveAnEnchant() then
            MCB.CheckForMissings(true)
            if not inventoryRecheckPending then
                inventoryRecheckPending = true
                C_Timer.After(.5, function()
                    inventoryRecheckPending = false
                    MCB.CheckForMissings()
                end)
            end
        end
    end)
    --looting, buying or banking a custom buff's item can make its hidden reminder show
    self:RegisterEvent("BAG_UPDATE_DELAYED", function(self, ...)
        --a flask/food/oil/custom reminder is clickable only while its click item is in the bags
        --a healthstone made, used up or traded away
        if MCB.customBuffsHideWithoutItem() or (MCB.BUFF_IN_FRAME and MCB.BUFF_IN_FRAME.isConsumable) or MCB.CLASS_STATE.watchesBags then
            MCB.CheckForMissings()
        end
    end)
    --a custom click that doesn't change the player's auras (pet dash, a toy) gets no other check, so its cooldown wouldn't
    --hide or disable the reminder. any cast by the player or pet while a custom reminder with a click shows checks once, .5 s
    --later so the cooldown has started. custom reminders never show in combat, so in combat this returns at the first test.
    --an unclickable one already waits on its cooldown's end (reapply timer) or the bags
    local castFrame = CreateFrame("Frame")
    local castCheckPending = false
    castFrame:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player", "pet")
    castFrame:SetScript("OnEvent", function()
        local shown = MCB.BUFF_IN_FRAME
        if castCheckPending or not (shown and shown.isCustom and shown.clickableId) or shown.disableClicking then
            return
        end
        castCheckPending = true
        C_Timer.After(.5, function()
            castCheckPending = false
            MCB.CheckForMissings()
        end)
    end)
    --only druids use it, it fires on every stance, aura and form change for other classes, and repeats without a form change.
    --only going into or out of a travel form checks (a feral's cat/bear shifts mid fight change nothing here), and for balance
    --any real form change while the moonkin check is active (it depends on the form, the aura event can come before the form
    --id updates). the forms are tracked even while the settings are off, so turning one on in a form still gets a check when
    --leaving it. nil = not seen yet, the first event counts as a change
    if MCB.CLASS_STATE.isDruid then
        local wasInMountForm = nil
        local lastFormId = nil
        local function checkFormChange()
            local formId = GetShapeshiftFormID() or 0
            local inMountForm = MCB.isDruidMountFormId(formId)
            local mountChanged = inMountForm ~= wasInMountForm
            local formChanged = formId ~= lastFormId
            wasInMountForm, lastFormId = inMountForm, formId
            if (mountChanged and MyAddon.db.profile.treatTravelFormAsMount)
                or (formChanged and MCB.CLASS_STATE.isBalanceDruidWithMoonkin and MCB.needsShapeshiftFormCheck()) then
                MCB.CheckForMissings()
            end
        end
        self:RegisterEvent("UPDATE_SHAPESHIFT_FORM", function(self, ...)
            C_Timer.After(.25, checkFormChange)
        end)
    end

    self:RegisterEvent("PLAYER_REGEN_DISABLED", "CombatEntered")
    --once per boss pull. boss frame changes (INSTANCE_ENCOUNTER_ENGAGE_UNIT) can come before the pull and repeat all fight
    self:RegisterEvent("ENCOUNTER_START", "CombatEntered")
    self:RegisterEvent("TRAIT_CONFIG_UPDATED", "TalentsUpdated")
    self:RegisterEvent("PLAYER_LEVEL_UP", "TalentsUpdated")
    self:RegisterEvent("SPELLS_CHANGED", "TalentsUpdated")
    --want to register if it's a pet class, can figure out if we need to do logic based on character state at run time
    if MCB.CLASS_STATE.isDeathKnight or MCB.CLASS_STATE.isHunter or MCB.CLASS_STATE.isWarlock or MCB.CLASS_STATE.isMage then
        self:RegisterEvent("UNIT_PET", "PetEventFired")
    end
    --range checkers load in after login (item cache), recheck once they're ready
    local rangeCheck = LibStub("LibRangeCheck-3.0", true)
    if rangeCheck then
        rangeCheck.RegisterCallback(self, rangeCheck.CHECKERS_CHANGED, function()
            MCB.CheckForMissings()
        end)
    end

    MCB.ISSECRETVALUE_AVAILABLE = type(issecretvalue) == "function"

    --asks the server for the season's dungeons, the same as blizzard's M+ screen does before reading them
    if C_MythicPlus and C_MythicPlus.RequestMapInfo then
        C_MythicPlus.RequestMapInfo()
    end
    MCB.populateMPlusDungeons()
end

--the current season's M+ dungeons count as current content for "ignore legacy content". the season info may not be
--there yet at login, so isLegacyContent fills it again while it's incomplete (empty, or a dungeon whose info didn't load).
--entries are only ever added, a dungeon that can't be read yet counts as legacy like before
local mPlusDungeonsComplete = false
function MCB.populateMPlusDungeons()
    if mPlusDungeonsComplete then
        return
    end
    local activeChallengeMapIDs = C_ChallengeMode.GetMapTable()
    if not activeChallengeMapIDs or #activeChallengeMapIDs == 0 then
        return
    end
    local allRead = true
    for _, challengeID in ipairs(activeChallengeMapIDs) do
        local _, _, _, _, _, instanceID = C_ChallengeMode.GetMapUIInfo(challengeID)
        if instanceID then
            MCB.CURRENT_MYTHIC_PLUS_DUNGEONS[instanceID] = true
        else
            allRead = false
        end
    end
    mPlusDungeonsComplete = allRead
end

function MyAddon:OnInitialize()
    MCB.InitializeFrame()
    MCB.InstantiateSettings()
end

function MCB.setInstanceInformation()
    local _, instanceType, difficultyID, _, _, _, _, instanceID = GetInstanceInfo()
    if instanceID then
        if instanceID > 0 then
            MCB.instanceId = instanceID
            MCB.instanceType = instanceType
            MCB.instanceDifficultyId = difficultyID
        else
            if instanceType then
                MCB.instanceType = instanceType
            end
            if difficultyID then
                MCB.instanceDifficultyId = difficultyID
            end
        end
        
    end
end

--one pet delay timer at a time (player auras change constantly in combat, this used to start a timer per event)
--when it fires it checks pets, and if more aura changes came in meanwhile it waits again for the newest one
local petDelayRunning = false
local lastPlayerAuraTime = 0
--how long after the last player aura change pets are checked again. too short and a pet that's slow to come back after a
--landing flashes SUMMON PET until UNIT_PET clears it
local PET_DELAY_SECONDS = .5
--when the current run of pet delays started, the hold in CheckForMissings gives up after a few seconds of back to back delays
local petDelayStartedAt = 0
local PET_DELAY_HOLD_LIMIT = 3
--after a loading screen (login, /reload, zoning) the pet shows up later than after a landing, .5s made SUMMON PET flicker
--at login. pets aren't checked before petWaitUntil, the delay below runs at least that long
local LOADING_SCREEN_PET_WAIT_SECONDS = 1.5
local petWaitUntil = 0

--true while the pet delay runs (a pet check is coming) and a pet reminder looks needed: the pet may just not be back yet
--(dismount, summon), so nothing is drawn until the delay's own check decides. a missing buff drawn now (healthstone,
--soulstone) would flash before SUMMON PET. never past a few seconds, steady aura changes keep restarting the delay
function MCB.shouldHoldForPetDelay()
    return MCB.IGNORE_PETS_IMPORTANT and GetTime() - petDelayStartedAt < PET_DELAY_HOLD_LIMIT
        and MCB.NeedPetMissingNotification() ~= nil
end

local function finishPetDelay()
    --a delay that was already running at the loading screen waits out the loading wait too, before its real pet check.
    --the flag stays on, so the hold keeps the frame empty meanwhile
    local waitLeft = petWaitUntil - GetTime()
    if waitLeft > 0 then
        C_Timer.After(waitLeft, finishPetDelay)
        return
    end
    MCB.IGNORE_PETS_IMPORTANT = false
    MCB.CheckForMissings(false)
    local remaining = lastPlayerAuraTime + PET_DELAY_SECONDS - GetTime()
    if remaining > 0 then
        MCB.IGNORE_PETS_IMPORTANT = true
        C_Timer.After(remaining, finishPetDelay)
    else
        petDelayRunning = false
    end
end

--PLAYER_ENTERING_WORLD: the same pet delay, only longer. the hold keeps the frame empty meanwhile instead of drawing
--the next missing buff, a pet that's really missing shows SUMMON PET once the wait is over
function MCB.waitForPetAfterLoading()
    if not (MCB.ShouldCheckForPet() or MCB.CLASS_STATE.isSacrificeWarlock) then
        return
    end
    local now = GetTime()
    petWaitUntil = now + LOADING_SCREEN_PET_WAIT_SECONDS
    MCB.IGNORE_PETS_IMPORTANT = true
    if not petDelayRunning then
        petDelayRunning = true
        petDelayStartedAt = now
        C_Timer.After(LOADING_SCREEN_PET_WAIT_SECONDS, finishPetDelay)
    end
end

function MCB.handleEventUnitAura(unit, updateInfo)
    --we will ignore except on pet classes or shapeshift form classes in combat -- cannot reliably detect mount/dismounts otherwise -- doesn't matter if buff is private, dismount will still send an aura update
    --we are in combat and (we don't care about pets or it's not the player)
    --then skip it!
    if not MCB.isUnitWeCareAbout(unit) then
        return
    end
    --debuff only changes don't touch the cached buffs and can't change a reminder
    if MCB.shouldSkipUpdate(updateInfo) then
        return
    end
    --only this unit's cached buffs are out of date, everyone else's are reused by the next check.
    --before the returns below, so whatever check runs next (in combat too) doesn't read the old buffs
    MCB.invalidateUnitAuras(unit)
    if ((InCombatLockdown() or IsEncounterInProgress()) and not MCB.showBuffsInCombatCheck()) and (not (MCB.ShouldCheckForPet() or MCB.needsShapeshiftFormCheck() or MCB.doSpellOverlayChecks()) or (not (unit == "player") and not MCB.doSpellOverlayChecks())) then
        return
    end
    --allies only matter to classes that buff them, and not where allies are ignored
    if unit ~= "player" and not MCB.alliesMatter() then
        return
    end

    --delay checks to make mounting/dismounting less annoying. sacrifice warlocks too: their pet decides between SUMMON PET and
    --grimoire of sacrifice, and it comes back a moment after dismounting
    if unit == "player" and (MCB.ShouldCheckForPet() or MCB.CLASS_STATE.isSacrificeWarlock) then
        MCB.IGNORE_PETS_IMPORTANT = true
        lastPlayerAuraTime = GetTime()
        if not petDelayRunning then
            petDelayRunning = true
            petDelayStartedAt = lastPlayerAuraTime
            C_Timer.After(PET_DELAY_SECONDS, finishPetDelay)
        end
        --this is to make sure we display buffs like arcane intellect properly on classes with both pets and buffs
        --true to ignore pets because we don't want that check done until the timer goes off, though something else could trigger it early
        --which is not a huge deal -- if I wanted to make this more "guaranteed" ignore, I should make ignorePets a global and have the timer
        --set it to false when it's okay to look at pets again
        if MCB.BUFFS and #MCB.BUFFS > 0 then
            MCB.CheckForMissings(true)
        end
    else
        MCB.CheckForMissings(false)
    end
end

function MCB.shouldSkipUpdate(updateInfo)
     -- if no updateInfo (old API), do not skip.
    if not updateInfo then
        return false
    end

    -- if isFullUpdate is secret, we can't safely evaluate it -- treat as "don't skip" (full check)
    if MCB.ISSECRETVALUE_AVAILABLE and issecretvalue(updateInfo.isFullUpdate) then
        return false
    end

    if updateInfo.isFullUpdate then
        return false
    end

    -- check added auras -- if any are helpful, do NOT skip
    if updateInfo.addedAuras then
        for _, aura in ipairs(updateInfo.addedAuras) do
            -- if aura information is secret, we'll have to just send a check through, if it's helpful we obviously want to check
            if (MCB.ISSECRETVALUE_AVAILABLE and issecretvalue(aura.isHelpful)) or aura.isHelpful then return false end
        end
    end

    --changing durations -> notifications needed maybe
    if updateInfo.updatedAuraInstanceIDs and #updateInfo.updatedAuraInstanceIDs > 0 then
        return false
    end

    -- any removal is worth checking to see if it was a buff we care about or mount
    if updateInfo.removedAuraInstanceIDs and #updateInfo.removedAuraInstanceIDs > 0 then
        return false
    end

    -- this is a debuff change we don't care about 
    return true
end

function MCB.LoadPlayerData()
    local _, class = UnitClass("player")
    MCB.BUFFS = MCB.CLASS_BUFFS[class] or {}
    if #MCB.BUFFS > 0 then
        MCB.NEEDS_BUFFS_CHECKED = true
    end

    MCB.CURRENT_SPEC_ID = GetSpecializationInfo(GetSpecialization())

    MCB.MISC_DATA.isEarthen = MCB.isUnitEarthen()

    MCB.CLASS_NAME = class
    if class == "DEATHKNIGHT" then
        MCB.CLASS_STATE.isDeathKnight = true
        MCB.setPlayerIsUnholy()
    elseif class == "DEMONHUNTER" then
        MCB.CLASS_STATE.isDemonHunter = true
    elseif class == "DRUID" then
        MCB.CLASS_STATE.isDruid = true
        MCB.setPlayerIsBalanceWithForm()
    elseif class == "EVOKER" then
        MCB.CLASS_STATE.isEvoker = true
        MCB.setPlayerIsAugmentation()
    elseif class == "HUNTER" then
        MCB.CLASS_STATE.isHunter = true
        MCB.setPlayerIsMarksmanWithPet()
    elseif class == "MAGE" then
        MCB.CLASS_STATE.isMage = true
        MCB.setPlayerIsFrostWithPet()
    elseif class == "MONK" then
        MCB.CLASS_STATE.isMonk = true
    elseif class == "PALADIN" then
        MCB.CLASS_STATE.isPaladin = true
    elseif class == "PRIEST" then
        MCB.CLASS_STATE.isPriest = true
        MCB.setPlayerIsShadowWithForm()
    elseif class == "ROGUE" then
        MCB.CLASS_STATE.isRogue = true
        MCB.setRogueWithDragonTempered()
        MCB.setRogueWithImprovedWoundPoison()
    elseif class == "SHAMAN" then
        MCB.CLASS_STATE.isShaman = true
    elseif class == "WARLOCK" then
        MCB.CLASS_STATE.isWarlock = true
        MCB.setWarlockWithSacrifice()
    elseif class == "WARRIOR" then
        MCB.CLASS_STATE.isWarrior = true
    end
end

MCB.IGNORE_PETS_IMPORTANT = false

--REAPPLY only shows when a check runs, and nothing fires an event when a buff crosses its threshold.
--each check notes the soonest time something will need a reapply (only for reminders the player turned on),
--then one timer runs a check right then. out of combat only, PLAYER_REGEN_ENABLED's check schedules the next one
local nextReapplyIn = nil
local reapplyTimer, reapplyTimerAt = nil, nil

--called by the duration helpers when something isn't due yet
function MCB.noteReapplyDue(timeLeft, threshold)
    if timeLeft > threshold then
        local dueIn = timeLeft - threshold
        if not nextReapplyIn or dueIn < nextReapplyIn then
            nextReapplyIn = dueIn
        end
    end
end

--defined once, so scheduling doesn't make a new function each time
local function onReapplyTimer()
    reapplyTimer, reapplyTimerAt = nil, nil
    MCB.CheckForMissings()
end

--one timer at a time. it's only replaced when something is due sooner, so the checks raids run every .25s don't remake it.
--if the soonest time moved later (rebuffed), the old timer fires early, that check finds nothing and schedules the right time
local function scheduleReapplyCheck()
    if not nextReapplyIn or InCombatLockdown() or IsEncounterInProgress() then
        return
    end
    --.1 past the due time so frame timing can't land it a hair early (that check would find nothing due and wait another second),
    --and at least a second, so something sitting right at its threshold can't make it fire over and over
    local dueAt = GetTime() + math.max(nextReapplyIn + .1, 1)
    if reapplyTimerAt and reapplyTimerAt <= dueAt then
        return
    end
    if reapplyTimer then
        reapplyTimer:Cancel()
    end
    reapplyTimer, reapplyTimerAt = C_Timer.NewTimer(dueAt - GetTime(), onReapplyTimer), dueAt
end

--CombatEntered: aura events run checks all fight, PLAYER_REGEN_ENABLED's check schedules the next timer
function MCB.cancelReapplyTimer()
    if reapplyTimer then
        reapplyTimer:Cancel()
    end
    reapplyTimer, reapplyTimerAt = nil, nil
end

--debouncing checkMissing variables
local isTickerRunning = false
local lastCheckTime = 0

--defined once, raids hit the throttle about every .25s and a new function each time is garbage
local function onThrottleTimer()
    isTickerRunning = false
    MCB.CheckForMissings(false)
end

--a dual wielder can be missing a weapon buff on either hand, say which one on a line above the text
local function withHandText(text, inventorySlot)
    if not inventorySlot or not (MCB.hasWeaponInSlot(16) and MCB.hasWeaponInSlot(17)) then
        return text
    end
    return (inventorySlot == 16 and MCB.MAIN_HAND_TEXT or MCB.OFF_HAND_TEXT) .. "\n" .. text
end

--This is the main function that does all the heavy lifting in events
function MCB.CheckForMissings(ignorePets)
    --nothing to show while edit mode has the frame (hideFrame/ShowMissingMessage protect the preview), so skip the work.
    --the exit callback runs a check (LibEditMode clears its flag first)
    if LEM:IsInEditMode() then
        return
    end
--DEBOUNCE/DELAY CODE HERE
    local currentTime = GetTime()
    local timeSinceLast = currentTime - lastCheckTime

    -- if we are within the throttle window, schedule a delayed check for when the window ends and exit
    -- the extra .01 keeps timer rounding from landing just inside the window and waiting another full round
    if timeSinceLast < MCB.CHECK_THROTTLE then
        if not isTickerRunning then
            isTickerRunning = true
            C_Timer.After(MCB.CHECK_THROTTLE - timeSinceLast + .01, onThrottleTimer)
        end
        return
    end

    lastCheckTime = currentTime
    nextReapplyIn = nil
--END DEBOUNCE/DELAY STUFF

    local hasMissingBuff = false;
    local buffToDisplay = nil
    local hadPetNotification = false
    local petNotificationSpellId = nil
    local showingLowDurationBuff = false

    --these must be reset otherwise the code will not work properly
    --if an entry point other than CheckForMissings is ever used, these must be reset there as well
    MCB.FOUND_SECRET_VALUE_ISSUE = false
    MCB.prepareAuraCacheForCheck(MCB.AURA_INFO_CACHE)
    local auraInfoCache = MCB.AURA_INFO_CACHE

    --if we are in a pet battle or dead...
    if UnitIsDeadOrGhost("player") or C_PetBattles.IsInBattle() then
        MCB.hideFrame()
        return
    end

    if MyAddon.db.profile.ignoreBuffsWhileMounted and MCB.isPlayerMounted()  then
        MCB.hideFrame()
        return
    end

    if MyAddon.db.profile.ignoreWhileResting and IsResting and IsResting() then
        MCB.hideFrame()
        return
    end

    --a summon pet is showing and this check skips pets: leave it alone. the buff checks below draw a missing buff (soulstone)
    --straight onto the frame, which would cover the pet reminder (flicker during the pet delay, stuck after roster/range/connection
    --checks, which get no later check). mages are the exception: their buffs are meant to win over the pet
    if not MCB.CLASS_STATE.isMage and (MCB.IGNORE_PETS_IMPORTANT or ignorePets) and MCB.BUFF_IN_FRAME and MCB.BUFF_IN_FRAME.isPet then
        return
    end
    --the same right after dismounting, when no pet reminder is on screen yet but one is about to be
    if not MCB.CLASS_STATE.isMage and MCB.shouldHoldForPetDelay() then
        return
    end

    --paladin auras, warrior stances, evoker attunements, moonkin form, shadow form checks
    if MCB.needsShapeshiftFormCheck() then
        hasMissingBuff, buffToDisplay = MCB.doShapeshiftFormCheck()
    end

    if not hasMissingBuff then
        if MCB.CLASS_STATE.isRogue then
            if (not InCombatLockdown() and not IsEncounterInProgress()) or MCB.showBuffsInCombatCheck() then
                hasMissingBuff, buffToDisplay, showingLowDurationBuff = MCB.HandleRoguePoisons(auraInfoCache)
            end
        elseif MCB.ShouldCheckForPet() and not (ignorePets or MCB.IGNORE_PETS_IMPORTANT) then
            local petMissing, petBuffInfo = MCB.handleMissingPetChecking()
            if petMissing then
                hadPetNotification = true
                petNotificationSpellId = petBuffInfo and petBuffInfo.spellId
                hasMissingBuff = true
                buffToDisplay = petBuffInfo
            end
            if MCB.CLASS_STATE.isMage and ((not InCombatLockdown() and not IsEncounterInProgress()) or MCB.showBuffsInCombatCheck()) then
                local missingBuff, buffFromCheck, showingLowDuration = MCB.CheckForMissingBuff(auraInfoCache)
                if missingBuff then
                    hasMissingBuff = true
                    buffToDisplay = buffFromCheck
                    showingLowDurationBuff = showingLowDuration
                end
            elseif not petMissing and not MCB.CLASS_STATE.isMage and ((not InCombatLockdown() and not IsEncounterInProgress()) or MCB.showBuffsInCombatCheck()) then
                --pet is fine, so warlocks with a pet out still get told about soulstone
                hasMissingBuff, buffToDisplay, showingLowDurationBuff = MCB.CheckForMissingBuff(auraInfoCache)
            end
        else
            local holdForPet
            hasMissingBuff, buffToDisplay, showingLowDurationBuff, holdForPet = MCB.CheckForMissingBuff(auraInfoCache, ignorePets)
            --grimoire of sacrifice is waiting for the pet delay, the check after it decides what shows
            if holdForPet then
                return
            end
        end
    end

    --if we are ignoring pets, that means we have a delayed check coming in -- we only want to handle showing the buff if it's not a pet notification, otherwise it will hide the frame
    --or we are ignoring pets and there isn't a missing buff but there is currently a summon pet showing, we still want to keep that showing otherwise it causes
    -- the summon pet to flicker for the user
    -- the next checkMissing that fires after the delay without ignorePets should take care of hiding/showing anything important
    --(the early return near the top already covers the pet frame case for everyone but mages, so only mages reach that part here)
    if (ignorePets or MCB.IGNORE_PETS_IMPORTANT) and ((hadPetNotification and buffToDisplay and buffToDisplay.spellId == petNotificationSpellId) or
        (not hasMissingBuff and MCB.BUFF_IN_FRAME and MCB.BUFF_IN_FRAME.isPet)) then
        return
    end

    --do consumable checks last only if there isn't another buff to display that needs application
    if not InCombatLockdown() and not IsEncounterInProgress() and (not hasMissingBuff or showingLowDurationBuff) then
        local consumableNeedsNotifying = false
        local consumableBuff = nil
        --the weapon slot when consumableBuff is the oil, for the hand label
        local consumableSlot = nil
        local showedNeededConsumable = false
        if MyAddon.db.profile.trackFlask and MCB.needFlaskCheckInZone() then
            local needsFlask, needsNotifying = MCB.needsConsumableBuff(MCB.FLASK_DATA, auraInfoCache)
            if needsFlask then
                hasMissingBuff = true
                buffToDisplay = MCB.FLASK_DEFAULT_BUFF
                buffToDisplay = MCB.overrideConsumableBuffWithClickToCast(buffToDisplay, MyAddon.db.profile.flaskClickToCastId)
                local textToShow = buffToDisplay.text
                MCB.ShowMissingMessage(buffToDisplay, textToShow)
                showingLowDurationBuff = false
                showedNeededConsumable = true
            elseif needsNotifying then
                consumableNeedsNotifying = true
                local buffToUse = MCB.FLASK_DEFAULT_BUFF
                buffToUse = MCB.overrideConsumableBuffWithClickToCast(buffToUse, MyAddon.db.profile.flaskClickToCastId)
                consumableBuff = consumableBuff or buffToUse
            end
        end
        if not showedNeededConsumable and MyAddon.db.profile.trackFood and MCB.needFoodCheckInZone() then
            local needsFoodBuff, needsNotifying = MCB.needsFoodBuff(auraInfoCache)
            if needsFoodBuff then
                hasMissingBuff = true
                buffToDisplay = MCB.FOOD_DEFAULT_BUFF
                buffToDisplay = MCB.overrideConsumableBuffWithClickToCast(buffToDisplay, MyAddon.db.profile.foodClickToCastId)
                local textToShow = buffToDisplay.text
                MCB.ShowMissingMessage(buffToDisplay, textToShow)
                showingLowDurationBuff = false
                showedNeededConsumable = true
            elseif needsNotifying then
                consumableNeedsNotifying = true
                local buffToUse = MCB.FOOD_DEFAULT_BUFF
                buffToUse = MCB.overrideConsumableBuffWithClickToCast(buffToUse, MyAddon.db.profile.foodClickToCastId)
                consumableBuff = consumableBuff or  buffToUse
            end
        end

        if not showedNeededConsumable and MyAddon.db.profile.trackOil and MCB.needOilCheckInZone() then
            local needsOilBuff, needsNotifying, oilSlot = MCB.needsOilBuff()
            if needsOilBuff then
                hasMissingBuff = true
                buffToDisplay = MCB.OIL_DEFAULT_BUFF
                buffToDisplay = MCB.overrideConsumableBuffWithClickToCast(buffToDisplay, MyAddon.db.profile.oilClickToCastId, oilSlot)
                MCB.ShowMissingMessage(buffToDisplay, withHandText(buffToDisplay.text, oilSlot))
                showingLowDurationBuff = false
                showedNeededConsumable = true
            elseif needsNotifying then
                consumableNeedsNotifying = true
                local buffToUse = MCB.OIL_DEFAULT_BUFF
                buffToUse = MCB.overrideConsumableBuffWithClickToCast(buffToUse, MyAddon.db.profile.oilClickToCastId, oilSlot)
                if not consumableBuff then
                    consumableBuff = buffToUse
                    consumableSlot = oilSlot
                end
            end
        end

        if not showedNeededConsumable and MyAddon.db.profile.showCustomSpellIds and MCB.needCustomSpellIdsInZone() then
            local needsCustomSpellIdBuff, spellId, clickableId, clickableType, clickingUsesTarget, needsNotifying = MCB.needsCustomSpellIdBuff(auraInfoCache)
            if needsCustomSpellIdBuff then
                local disableClicking = not MCB.customClickCanWork(clickableId, clickableType)
                hasMissingBuff = true
                local fakedBuff = {spellId = spellId, clickableId = clickableId, disableClicking = disableClicking, clickableType = clickableType, clickingUsesTarget = clickingUsesTarget, isConsumable = true, isCustom = true, text = MCB.MISSING_TEXT}
                buffToDisplay = fakedBuff
                MCB.ShowMissingMessage(fakedBuff, fakedBuff.text)
                showingLowDurationBuff = false
                showedNeededConsumable = true
            elseif needsNotifying then
                consumableNeedsNotifying = true
                local disableClicking = not MCB.customClickCanWork(clickableId, clickableType)
                local fakedBuff = {spellId = spellId, clickableId = clickableId, disableClicking = disableClicking, clickableType = clickableType, clickingUsesTarget = clickingUsesTarget, isConsumable = true, isCustom = true, text = MCB.REAPPLY_TEXT}
                consumableBuff = consumableBuff or fakedBuff
            end
        end

        if not showedNeededConsumable and not showingLowDurationBuff and consumableNeedsNotifying and consumableBuff then
            hasMissingBuff = true
            buffToDisplay = consumableBuff
            MCB.ShowMissingMessage(consumableBuff, withHandText(MCB.REAPPLY_TEXT, consumableSlot))
            showingLowDurationBuff = true
        end
    end

    MCB.handleShowHideFrame(hasMissingBuff, buffToDisplay)
    scheduleReapplyCheck()
end

--the aura cache lives across checks: UNIT_AURA marks just that unit for a rescan, so a raid check rescans the few people
--whose buffs changed instead of all 40. everything is dropped when unit tokens or readability can change
--(roster changes, combat start/end, encounter end, zoning), see MCB.resetAuraCache callers
--safety net in case UNIT_AURA ever misses a change: nothing cached is older than this. at most one full rescan a minute,
--and only when a check runs anyway
MCB.AURA_CACHE_MAX_AGE = 60
MCB.LAST_AURA_CACHE_RESET = 0

local function clearCachedUnit(cache, unit)
    cache.initialized[unit] = nil
    --kept with the unit's data, a stale secret flag would hide buffs that are readable again
    cache.hasSecretValueIssues[unit] = nil
    cache.scannedHidden[unit] = nil
end

function MCB.invalidateUnitAuras(unit)
    local cache = MCB.AURA_INFO_CACHE
    clearCachedUnit(cache, unit)
    --in a raid the player is also cached under their raidN token (the ally loops go through every raid slot),
    --don't count on UNIT_AURA firing for that token too. in combat too: whitelisted buffs are read on allies there.
    --UnitInRaid("player") is the player's own slot and never secret, comparing the tokens with UnitIsUnit could be
    --secret on an addon-restricted map
    if unit == "player" and IsInRaid() then
        local raidIndex = UnitInRaid("player")
        local alias = raidIndex and MCB.UNIT_STRINGS.raid[raidIndex]
        if alias then
            clearCachedUnit(cache, alias)
        end
    end
end

--units to drop, collected first and dropped after the loop: invalidating "player" in a raid also clears its raidN
--entry, and writing a key that isn't there while pairs walks the table can resize it ("invalid key to 'next'")
local unitsToInvalidate = {}

--start of every check: drop what can't be trusted from the last one
function MCB.prepareAuraCacheForCheck(cache)
    if GetTime() - MCB.LAST_AURA_CACHE_RESET > MCB.AURA_CACHE_MAX_AGE then
        MCB.resetAuraCache(cache)
        return
    end
    local count = 0
    for unit in pairs(cache.initialized) do
        --target/focus/nameplates point at whoever they point at now and get no UNIT_AURA we listen to, and a scan made while
        --the unit was out of sight read nothing, so look again. someone in sight with no buffs stays cached, their next
        --buff fires UNIT_AURA.
        --out of combat and encounters a scan that hit secret values isn't kept either. ADDON_RESTRICTION_STATE_CHANGED
        --normally resets the cache when auras become readable again, this catches it if that ever comes late or not at all.
        --in combat those scans are kept (readable buffs in them are right, and UNIT_AURA still marks changes)
        if not MCB.isUnitWeCareAbout(unit) or cache.scannedHidden[unit]
            or (cache.hasSecretValueIssues[unit] and not InCombatLockdown() and not IsEncounterInProgress()) then
            count = count + 1
            unitsToInvalidate[count] = unit
        end
    end
    for i = 1, count do
        MCB.invalidateUnitAuras(unitsToInvalidate[i])
        unitsToInvalidate[i] = nil
    end
end

function MCB.resetAuraCache(cache)
    MCB.LAST_AURA_CACHE_RESET = GetTime()
    if cache.arrays then
        for _, unitArray in pairs(cache.arrays) do
            wipe(unitArray)
        end
    end

    for key, unitTable in pairs(cache) do
        -- Only wipe if the key isn't one of our management tables
        if key ~= "hasSecretValueIssues" and key ~= "initialized" and key ~= "arrays" and key ~= "scannedHidden" then
            wipe(unitTable)
        end
    end

    if cache.hasSecretValueIssues then wipe(cache.hasSecretValueIssues) end
    if cache.initialized then wipe(cache.initialized) end
    if cache.scannedHidden then wipe(cache.scannedHidden) end

    cache.hasSecretValueIssues = cache.hasSecretValueIssues or {}
    cache.arrays = cache.arrays or {}
    cache.initialized = cache.initialized or {}
    cache.scannedHidden = cache.scannedHidden or {}
end

function MCB.getUnitAurasFromCache(unitName, auraCache)
    if unitName and auraCache then
        if auraCache.initialized and auraCache.initialized[unitName] and auraCache[unitName] then
            return auraCache[unitName]
        else
            MCB.handleCreatingAuraCache(unitName, auraCache)
        end
        return auraCache[unitName]
    end
    return MCB.EMPTY_TABLE
end

function MCB.getUnitAurasArrayFromCache(unitName, auraCache)
    if unitName and auraCache then
        if auraCache.initialized and auraCache.initialized[unitName] and auraCache.arrays[unitName] then
            return auraCache.arrays[unitName]
        else
            MCB.handleCreatingAuraCache(unitName, auraCache)
        end
        return auraCache.arrays[unitName]
    end
    return MCB.EMPTY_TABLE
end

--the unit being scanned, so cacheAura can be one function instead of two new closures for every unit on every check
local scanArray, scanBySpellId, scanFoundSecret = nil, nil, false

--AuraUtil.ForEachAura callback. the aura table is a fresh one from the API that nothing else holds, so it's cached as is
--(copying it into pooled tables made no less garbage, the API table is thrown away either way)
local function cacheAura(auraInfo)
    if not auraInfo or (MCB.ISSECRETVALUE_AVAILABLE and issecretvalue(auraInfo.spellId)) then
        scanFoundSecret = true
        MCB.FOUND_SECRET_VALUE_ISSUE = true
        return MCB.IGNORE_BUFF_CHECKING_IMMEDIATELY_ON_SECRET_ISSUES
    end

    --worked out now while it's right: sourceUnit is a token ("target", "raid5") that can point at someone else
    --by the time a later check reads the cache. a secret source, or a secret comparison (addon-restricted maps), counts as not ours
    local source = auraInfo.sourceUnit
    local fromPlayer = false
    if source ~= nil and not (MCB.ISSECRETVALUE_AVAILABLE and issecretvalue(source)) then
        --"player" and group tokens never ask UnitIsUnit, which can be secret on an addon-restricted map
        fromPlayer = MCB.isPlayerUnit(source)
    end
    auraInfo.mcbFromPlayer = fromPlayer
    scanArray[#scanArray + 1] = auraInfo
    scanBySpellId[auraInfo.spellId] = auraInfo
    if MCB.FOUND_SECRET_VALUE_ISSUE and MCB.IGNORE_BUFF_CHECKING_IMMEDIATELY_ON_SECRET_ISSUES then
        return true
    end
end

function MCB.handleCreatingAuraCache(unitName, auraCache)
    auraCache[unitName] = auraCache[unitName] or {}
    auraCache.arrays = auraCache.arrays or {}
    auraCache.arrays[unitName] = auraCache.arrays[unitName] or {}
    auraCache.initialized = auraCache.initialized or {}
    auraCache.initialized[unitName] = true
    wipe(auraCache[unitName])
    wipe(auraCache.arrays[unitName])

    scanArray, scanBySpellId, scanFoundSecret = auraCache.arrays[unitName], auraCache[unitName], false
    local ok = pcall(AuraUtil.ForEachAura, unitName, "HELPFUL", nil, cacheAura, true)
    local hasSecretValueIssues = scanFoundSecret
    scanArray, scanBySpellId = nil, nil

    if not ok then
        hasSecretValueIssues = true
        MCB.FOUND_SECRET_VALUE_ISSUE = true
    end

    --set both ways, the cache keeps it until the unit is rescanned
    auraCache.hasSecretValueIssues[unitName] = hasSecretValueIssues or nil
    --out of sight (another zone, too far) their auras can't be read, so this scan doesn't count, see MCB.prepareAuraCacheForCheck
    auraCache.scannedHidden[unitName] = not UnitIsVisible(unitName) or nil
end

--a custom buff's item cooldown. while it's on cooldown the entry stays hidden, and no event we listen to fires when
--the cooldown ends, so the reapply timer is pointed at that moment
local function getCustomItemCooldown(itemId)
    local start, duration = C_Item.GetItemCooldown(itemId)
    --nothing back (item data not loaded yet) counts as ready, and so does the GCD (1.5s at most), like the spell check below,
    --or every cast would make the reminder blink unclickable or hidden
    if not duration or duration <= 1.5 then
        return 0
    end
    if start and start > 0 then
        MCB.noteReapplyDue(start + duration - GetTime(), 0)
    end
    return duration
end

--a spell's own cooldown (soulstone after it's used), the same way: no event we listen to fires when it ends.
--the GCD doesn't count (1.5s at most). a secret cooldown (restricted content: keys, pvp matches) counts as ready: it can stay
--secret the whole run, and the never-secret isActive is also true during the GCD, so using it would hide the reminder on every cast
local function isSpellOnCooldown(spellId)
    local info = C_Spell.GetSpellCooldown(spellId)
    if not info then
        return false
    end
    --a held cooldown (stealth while stealthed: it only starts once the effect ends) can't be cast either. isEnabled is never
    --secret. no end time to note, leaving the effect changes the player's auras and that check sees the real cooldown
    if not info.isEnabled then
        return true
    end
    if MCB.ISSECRETVALUE_AVAILABLE and (issecretvalue(info.startTime) or issecretvalue(info.duration)) then
        return false
    end
    if info.startTime <= 0 or info.duration <= 1.5 then
        return false
    end
    MCB.noteReapplyDue(info.startTime + info.duration - GetTime(), 0)
    return true
end

--a buff with a zoneSetting (soulstone) only shows in the zones its checkboxes pick
local function isBuffShownInZone(buff)
    if not buff.zoneSetting then
        return true
    end
    if not MCB.instanceType then
        MCB.setInstanceInformation()
    end
    local shownInZone = MCB.getZoneSettings(MCB.instanceType)[buff.zoneSetting]
    return shownInZone and shownInZone[MCB.CLASS_NAME] or false
end

--sacrifice warlocks don't get the usual pet reminders, but grimoire of sacrifice needs a demon out first. with no living demon:
--the Ignore Pet setting or the zone's pet setting off shows the grimoire reminder as before. otherwise "skip" (move on to the
--next buff) while mounted, like SUMMON PET for other warlocks, and "hold" (draw nothing, keep the frame as is) during the pet
--delay, the next check decides once the delay is over. only the aura event's own check holds (ignorePets): the delay's
--and the throttle's follow ups always draw, or steady aura changes could keep re-arming the delay and freeze the frame.
--"summon" shows the summon pet reminder instead
local function petStepBeforeBuff(buff, ignorePets)
    if not buff.needsPetFirst or (UnitExists("pet") and not UnitIsDead("pet")) then
        return nil
    end
    if MyAddon.db.profile.ignoreWarlockPets or not MCB.getZoneSettings(MCB.instanceType).showPets then
        return nil
    end
    if MCB.isPlayerMounted() then
        return "skip"
    end
    if ignorePets and MCB.IGNORE_PETS_IMPORTANT then
        return "hold"
    end
    return "summon"
end

--a custom entry's two hide settings, read only when it would otherwise show: its click (item, toy or spell) on cooldown,
--and an item click with none in the bags. a click spell's cooldown ignores the GCD, both note when it ends for the reapply timer
local function customEntryCanShow(spellEntry)
    local clickableId, clickableType = spellEntry.clickableId, spellEntry.clickableType
    if not clickableId then
        return true
    end
    local isItemOrToy = clickableType == MCB.CLICK_TO_CAST_SPELL_TYPES.ITEM or clickableType == MCB.CLICK_TO_CAST_SPELL_TYPES.TOY
    if MyAddon.db.profile.hideCustomIfItemOnCD then
        if isItemOrToy then
            if getCustomItemCooldown(clickableId) ~= 0 then
                return false
            end
        elseif isSpellOnCooldown(clickableId) then
            return false
        end
    end
    if MyAddon.db.profile.hideCustomIfItemNotInInventory and clickableType == MCB.CLICK_TO_CAST_SPELL_TYPES.ITEM and C_Item.GetItemCount(clickableId) == 0 then
        return false
    end
    return true
end

--a custom click that can't work right now (no item in the bags, a toy not collected, a spell not known on this spec, any of
--them on cooldown) leaves the reminder unclickable, so the icon and the cast key never do nothing. the cooldown helpers note
--when it ends, the reapply timer's check makes it clickable again
function MCB.customClickCanWork(clickableId, clickableType)
    if not clickableId then
        return false
    end
    if clickableType == MCB.CLICK_TO_CAST_SPELL_TYPES.ITEM then
        return C_Item.GetItemCount(clickableId) > 0 and getCustomItemCooldown(clickableId) == 0
    elseif clickableType == MCB.CLICK_TO_CAST_SPELL_TYPES.TOY then
        return PlayerHasToy(clickableId) and getCustomItemCooldown(clickableId) == 0
    end
    --the spellbook check follows talent overrides, IsSpellKnown adds temporary abilities (zone abilities) and pet spells
    local isKnown = C_SpellBook.IsSpellKnownOrInSpellBook(clickableId) or C_SpellBook.IsSpellKnown(clickableId)
        or C_SpellBook.IsSpellKnown(clickableId, Enum.SpellBookSpellBank.Pet)
    return isKnown and not isSpellOnCooldown(clickableId)
end

-- returns needsBuff, spellId, clickableId, clickableType, clickingUsesTarget, needsNotifying
function MCB.needsCustomSpellIdBuff(auraInfoCache)
    if MCB.IGNORE_BUFF_CHECKING_IMMEDIATELY_ON_SECRET_ISSUES and MCB.FOUND_SECRET_VALUE_ISSUE then
        return false, false
    end 
    if MyAddon.db.profile.customSpellIds and #MyAddon.db.profile.customSpellIds > 0 then
        if not InCombatLockdown() and not IsEncounterInProgress() and UnitExists("player") and not UnitIsDeadOrGhost("player") then
            local haveBuffThatNeedsNotification = false
            local notificationSpellEntry = nil
            local auraInfoList = MCB.getUnitAurasFromCache("player", auraInfoCache)
            local hasSecretValueIssues = true
            if auraInfoCache.hasSecretValueIssues then
                hasSecretValueIssues = auraInfoCache.hasSecretValueIssues["player"]
            end
            for _, spellEntry in ipairs(MyAddon.db.profile.customSpellIds) do
                local aura = auraInfoList[spellEntry.spellId]
                if not aura then
                    if not hasSecretValueIssues and customEntryCanShow(spellEntry) then
                        return true, spellEntry.spellId, spellEntry.clickableId, spellEntry.clickableType, spellEntry.clickingUsesTarget, false
                    end
                elseif not haveBuffThatNeedsNotification and MCB.doesCustomBuffDurationNeedNotifyingSec(aura.expirationTime, aura.duration) and customEntryCanShow(spellEntry) then
                    haveBuffThatNeedsNotification = true
                    notificationSpellEntry = spellEntry
                end
            end
            if haveBuffThatNeedsNotification and notificationSpellEntry then
                return false, notificationSpellEntry.spellId, notificationSpellEntry.clickableId, notificationSpellEntry.clickableType, notificationSpellEntry.clickingUsesTarget, true
            else
                return false, nil, nil, nil, false, false
            end
        end
    end
end

--true when the inventory slot (16 main hand, 17 off hand) holds a weapon that can take an enchant, shields and fishing poles don't count
function MCB.hasWeaponInSlot(inventorySlot)
    local itemId = GetInventoryItemID("player", inventorySlot)
    if not itemId then
        return false
    end
    local _, _, _, _, _, classId, subClassId = C_Item.GetItemInfoInstant(itemId)
    if classId ~= Enum.ItemClass.Weapon then
        return false
    end
    return not (Enum.ItemWeaponSubclass and subClassId == Enum.ItemWeaponSubclass.Fishingpole)
end

--true when the inventory slot holds a shield (Tidecaller's Guard and Thunderstrike Ward go on shields)
function MCB.hasShieldInSlot(inventorySlot)
    local itemId = GetInventoryItemID("player", inventorySlot)
    if not itemId then
        return false
    end
    local _, _, _, _, _, classId, subClassId = C_Item.GetItemInfoInstant(itemId)
    return classId == Enum.ItemClass.Armor and subClassId == Enum.ItemArmorSubclass.Shield
end

--GetWeaponEnchantInfo is a deprecation fallback since 12.1, the new API asks one slot at a time and returns nothing without an enchant
local function getTemporaryEnchant(slot)
    local enchantInfo = C_PaperDollInfo.GetTemporaryEnchantmentInfo(slot)
    if enchantInfo then
        return true, enchantInfo.remainingTimeMs, enchantInfo.enchantID
    end
    return false
end

--returns needsOil, needsNotifying, and the inventory slot (16 main hand, 17 off hand) the click should put it on
function MCB.needsOilBuff()
    local hasMainHandEnchant, mainHandExpiration, mainHandEnchantID = getTemporaryEnchant(16)
    local hasOffHandEnchant, offHandExpiration, offHandEnchantID = getTemporaryEnchant(17)
    --if the values are secret, we're just going to assume the player has the enchants
    if MCB.ISSECRETVALUE_AVAILABLE and (issecretvalue(hasMainHandEnchant) or issecretvalue(mainHandEnchantID)) then
        return false, false
    end
    --only a hand that actually holds a weapon can be missing oil (unarmed, shields and off hand frills don't count)
    if not hasMainHandEnchant and MCB.hasWeaponInSlot(16) then
        return true, false, 16
    end
    if not hasOffHandEnchant and MCB.hasWeaponInSlot(17) then
        return true, false, 17
    end
    if hasMainHandEnchant and not MCB.OIL_MAIN_HAND_IGNORE_LIST[mainHandEnchantID] and MCB.doesConsumableDurationNeedNotifyingMs(mainHandExpiration) then
        return false, true, 16
    end
    if hasOffHandEnchant and not MCB.OIl_OFF_HAND_IGNORE_LIST[offHandEnchantID] and MCB.doesConsumableDurationNeedNotifyingMs(offHandExpiration) then
        return false, true, 17
    end

    return false, false
end

function MCB.needsFoodBuff(auraInfoCache)
    if MCB.IGNORE_BUFF_CHECKING_IMMEDIATELY_ON_SECRET_ISSUES and MCB.FOUND_SECRET_VALUE_ISSUE then
        return false, false
    end
    if not MCB.MISC_DATA.isEarthen and not InCombatLockdown() and not IsEncounterInProgress() and UnitExists("player") and not UnitIsDeadOrGhost("player") then
        local needsFoodBuff = true
        local needsNotifying = false
        local hasSecretValueIssues = true
        local auraInfoList = MCB.getUnitAurasArrayFromCache("player", auraInfoCache)
        if auraInfoCache.hasSecretValueIssues then
            hasSecretValueIssues = auraInfoCache.hasSecretValueIssues["player"]
        end

        for _, auraInfo in ipairs(auraInfoList) do
            -- Check if this aura is the consumable we are looking for
            if auraInfo.name == MCB.WELL_FED_NAME or auraInfo.name == MCB.HEARTY_WELL_FED_NAME then
                if MCB.doesConsumableDurationNeedNotifyingSec(auraInfo.expirationTime) then
                    needsNotifying = true
                end
                needsFoodBuff = false
                break
            end
        end
        if hasSecretValueIssues then
            return false, false
        end
        return needsFoodBuff, needsNotifying
    end
    return false, false
end

function MCB.needsConsumableBuff(consumableList, auraInfoCache)
    if MCB.IGNORE_BUFF_CHECKING_IMMEDIATELY_ON_SECRET_ISSUES and MCB.FOUND_SECRET_VALUE_ISSUE then
        return false, false
    end
    local consumablesToCheck = consumableList
    if not InCombatLockdown() and not IsEncounterInProgress() and UnitExists("player") and not UnitIsDeadOrGhost("player") then
        local needsConsumable = true
        local needsNotifying = false
        local auraInfoList = MCB.getUnitAurasArrayFromCache("player", auraInfoCache)
        local hasSecretValueIssues = true
        if auraInfoCache.hasSecretValueIssues then
            hasSecretValueIssues = auraInfoCache.hasSecretValueIssues["player"]
        end

        for _, auraInfo in ipairs(auraInfoList) do
            if auraInfo and auraInfo.spellId and consumablesToCheck[auraInfo.spellId] then
                if MCB.doesConsumableDurationNeedNotifyingSec(auraInfo.expirationTime) then
                    needsNotifying = true
                end
                needsConsumable = false
                break
            end
        end
        if hasSecretValueIssues then
            return false, false
        end
        return needsConsumable, needsNotifying
    end
    return false, false
end

function MCB.handleMissingPetChecking()
    local hasMissingBuff = false;
    local buffToDisplay = nil
    local petInfo = MCB.NeedPetMissingNotification()
    if petInfo then
        MCB.ShowMissingMessage(petInfo)
        buffToDisplay = petInfo
        hasMissingBuff = true
    end
    return hasMissingBuff, buffToDisplay
end

function MCB.handleShowHideFrame(hasMissingBuff, buff)
    if LEM:IsInEditMode() then return end
    local function combatCheck(buff)
        if (InCombatLockdown() or IsEncounterInProgress()) and not (buff.showInCombat or (buff.whitelist and MCB.showBuffsInCombatCheck())) then
            return false
        else
            return true
        end
    end

    if hasMissingBuff and buff and combatCheck(buff) then
        MCB.MISSING_FRAME:Show()
        MCB.BUFF_IN_FRAME = buff
        local showButtonSetting = MyAddon.db.profile.makeIconClickable
        if not InCombatLockdown() and not IsEncounterInProgress() then
            if showButtonSetting and not buff.disableClicking then
                MCB.SECURE_BUTTON:Show()
            else
                MCB.SECURE_BUTTON:Hide()
            end
        end
    else
        MCB.hideFrame()
    end
end

function MCB.hideFrame()
    if LEM:IsInEditMode() then
        return
    end
    MCB.BUFF_IN_FRAME = MCB.EMPTY_TABLE
    if MCB.MISSING_FRAME:IsShown() then
        MCB.MISSING_FRAME:Hide()
    end
    if not InCombatLockdown() and MCB.SECURE_BUTTON:IsShown() then
        MCB.SECURE_BUTTON:Hide()
    end
end

--this sets the icon to the spellId and adds the text directly below it
--in edit mode only the preview may draw (isPreview), real reminders would replace what the player is positioning.
--missingUnit is the ally the reminder names, if any, clicking with no target casts on them (see setClickableButton)
function MCB.ShowMissingMessage(buff, text, isPreview, missingUnit)
    if not isPreview and LEM:IsInEditMode() then
        return
    end
    text = text or buff.text
    if buff.useClickableItemForIcon then
        local itemIcon = C_Item.GetItemIconByID(buff.clickableId)
        MCB.MISSING_FRAME.icon:SetTexture(itemIcon)
    else
        MCB.MISSING_FRAME.icon:SetTexture(MCB.GetSpellTexture(buff.spellId))
    end
    MCB.MISSING_FRAME.text:SetText(text)
    local activeLayout = LEM:GetActiveLayoutName()
    local left, right, top, bottom = 0, 1, 0, 1
    --a layout that was never set up has no saved zoom, show the full icon
    local layoutSettings = MCB.getLayoutSettings(activeLayout)
    if layoutSettings then
        left = layoutSettings.zoomLeft or left
        right = layoutSettings.zoomRight or right
        top = layoutSettings.zoomTop or top
        bottom = layoutSettings.zoomBottom or bottom
    end
    MCB.MISSING_FRAME.icon:SetTexCoord(left, right, top, bottom)
    MCB.setClickableButton(buff, missingUnit)
end

--edit mode preview uses the player as the example ally so people can see their selected style
function MCB.ShowEditModePreview()
    MCB.ShowMissingMessage(MCB.DEFAULT_BUFF, MCB.FormatMissingText(MCB.DEFAULT_BUFF, "player", true), true)
end

function MCB.getNotificationStyle()
    local profile = MyAddon.db.profile
    if profile.useZoneNotificationStyles then
        return MCB.getZoneSettings(MCB.instanceType or "none").notificationStyle or profile.notificationStyle
    end
    return profile.notificationStyle
end

function MCB.notificationStyleShowsAllyName()
    local style = MCB.getNotificationStyle()
    return style == MCB.NOTIFICATION_STYLES.CLASS_NAME or style == MCB.NOTIFICATION_STYLES.CHARACTER_NAME
end

--localized class name in the unit's gender, colored by class. nil if we can't get the class
function MCB.GetColoredClassName(unit)
    local _, classFile = UnitClass(unit)
    if not classFile or (MCB.ISSECRETVALUE_AVAILABLE and issecretvalue(classFile)) then
        return nil
    end
    local sex = UnitSex(unit)
    local classNames = LOCALIZED_CLASS_NAMES_MALE
    if sex and not (MCB.ISSECRETVALUE_AVAILABLE and issecretvalue(sex)) and sex == 3 then
        classNames = LOCALIZED_CLASS_NAMES_FEMALE
    end
    local className = classNames[classFile] or classFile
    local classColor = C_ClassColor.GetClassColor(classFile)
    if classColor then
        return classColor:WrapTextInColorCode(className)
    end
    return className
end

--character name colored by class, falls back to the class name if the name is secret
function MCB.GetColoredCharacterName(unit)
    local name = UnitName(unit)
    if not name or (MCB.ISSECRETVALUE_AVAILABLE and issecretvalue(name)) then
        return MCB.GetColoredClassName(unit)
    end
    local _, classFile = UnitClass(unit)
    if classFile and not (MCB.ISSECRETVALUE_AVAILABLE and issecretvalue(classFile)) then
        local classColor = C_ClassColor.GetClassColor(classFile)
        if classColor then
            return classColor:WrapTextInColorCode(name)
        end
    end
    return name
end

--builds the class buff notification text based on the selected notification style
--missingUnit is "player", an ally unit token, or nil when we can't tell which ally is missing it (one per group buffs, spell overlay)
--treatAsAlly lets edit mode and the settings demo use the player as the example ally
function MCB.FormatMissingText(buff, missingUnit, treatAsAlly, style)
    local text = buff.text
    if text ~= MCB.MISSING_TEXT and text ~= MCB.BUFF_ALLY_TEXT then
        return text
    end
    if missingUnit == "player" and not treatAsAlly then
        return text
    end
    --one per group buffs while solo can only be missing on the player
    if not missingUnit and GetNumGroupMembers() == 0 then
        return text
    end
    --one per group buffs that can go on the player too (soulstone, beacons) aren't missing on an ally, the player places them
    if not missingUnit and buff.onlyOnePerGroup and not buff.ignoreSelf and not treatAsAlly then
        return text
    end
    style = style or MCB.getNotificationStyle()
    if style == MCB.NOTIFICATION_STYLES.GENERIC then
        return text
    end

    local allyLabel = nil
    if missingUnit then
        if style == MCB.NOTIFICATION_STYLES.CLASS_NAME then
            allyLabel = MCB.GetColoredClassName(missingUnit)
        elseif style == MCB.NOTIFICATION_STYLES.CHARACTER_NAME then
            allyLabel = MCB.GetColoredCharacterName(missingUnit)
        end
    end

    if allyLabel then
        return allyLabel .. "\n" .. text
    end
    --BUFF ALLY already says it's about an ally
    if text == MCB.BUFF_ALLY_TEXT then
        return text
    end
    return MCB.ALLY_MISSING_TEXT
end

function MCB.setClickableButton(buff, missingUnit)
    local showButtonSetting = MyAddon.db.profile.makeIconClickable
    local spellId = buff.spellId
    if buff.clickableNeedsName then
        local spellInfo = C_Spell.GetSpellInfo(buff.clickableNeedsName)
        spellId = spellInfo.name
    elseif buff.clickableId then
        spellId = buff.clickableId
    elseif buff.spellbookId then
        spellId = buff.spellbookId
    end
    if not InCombatLockdown() and not IsEncounterInProgress() then
        --only oils, stones and the paladin rites aim at a weapon slot, everything else has to clear it
        MCB.SECURE_BUTTON:SetAttribute("target-slot", buff.targetSlot)
        --the branches below set the unit they need. a leftover one (a custom item or toy on "target") would make blizzard's
        --secure button skip the click entirely when that unit doesn't exist, even for the target macro
        MCB.SECURE_BUTTON:SetAttribute("unit", nil)
        if showButtonSetting and not buff.disableClicking then
            local spellType = buff.clickableType or "spell"
            MCB.SECURE_BUTTON:SetAttribute("type", spellType)
            if spellType == MCB.CLICK_TO_CAST_SPELL_TYPES.TOY then
                MCB.SECURE_BUTTON:SetAttribute("toy", spellId)
                if buff.clickingUsesTarget then
                    MCB.SECURE_BUTTON:SetAttribute("unit", "target")
                end
            elseif spellType == MCB.CLICK_TO_CAST_SPELL_TYPES.ITEM then
                MCB.SECURE_BUTTON:SetAttribute("item", "item:" .. spellId)
                if buff.clickingUsesTarget then
                    MCB.SECURE_BUTTON:SetAttribute("unit", "target")
                end
            else
                MCB.SECURE_BUTTON:SetAttribute("spell", spellId)
                if buff.clickingUsesTarget then
                    local spellName = C_Spell.GetSpellName(spellId)
                    MCB.SECURE_BUTTON:SetAttribute("type", "macro")
                    --spells that can't go on yourself, or whose reminder is only about allies (earth shield), fall back to
                    --the targeting hand. @none, a plain cast would go on yourself with the game's auto self cast
                    local fallback = (buff.clickingCantTargetSelf or buff.ignoreSelf) and "[@none]" or "[@player]"
                    --the reminder names the ally (source of magic with one healer in the group): no target casts on them.
                    --tokens are only set out of combat and a roster change runs a new check, the conditions cover a stale one
                    if missingUnit and missingUnit ~= "player" then
                        fallback = string.format("[@%s,help,nodead,exists]%s", missingUnit, fallback)
                    end
                    MCB.SECURE_BUTTON:SetAttribute("macrotext", string.format("/cast [@target,help,nodead,exists]%s %s", fallback, spellName))
                end
            end
            if buff.targetSlot then
                --no unit, so the item or spell waits for a weapon and the button's target-slot gets it
                MCB.SECURE_BUTTON:SetAttribute("unit", nil)
            elseif not buff.clickingUsesTarget then
                MCB.SECURE_BUTTON:SetAttribute("unit", "player")
            end
        end
    end
end

function MCB.CheckForMissingBuff(auraInfoCache, ignorePets)
    local hasMissingBuff = false
    local buffToDisplay = nil
    local lowDurationBuff = nil
    local displayingLowDurationBuff = false
    --REAPPLY waits until combat ends, nobody refreshes a buff mid pull. MISSING still shows (an ally who died and got rezzed)
    local inCombat = InCombatLockdown() or IsEncounterInProgress()
    for _, buff in ipairs(MCB.BUFFS) do
        if (not buff.ignoreAsBuff and buff.learned and not MCB.GetSettingsValue("ignoredSettingsIds")[buff.settingsId]) and
            ((not InCombatLockdown() and not IsEncounterInProgress()) or (buff.showInCombat or (buff.whitelist and MCB.showBuffsInCombatCheck()))) and
            isBuffShownInZone(buff) then
            local needsBuff, needsNotifying, missingUnit = MCB.AnyoneMissingBuff(buff, auraInfoCache)
            local buffToShow = buff
            if needsBuff then
                --grimoire of sacrifice needs a demon to sacrifice, with none out the summon comes first
                local petStep = petStepBeforeBuff(buff, ignorePets)
                if petStep == "hold" then
                    --nothing is drawn yet, the lower buffs (soulstone) would flash before SUMMON PET
                    return false, nil, false, true
                elseif petStep == "skip" then
                    needsBuff = false
                elseif petStep == "summon" then
                    local petInfo = MCB.handleWarlockPetNotificationChoice(MCB.WARLOCK_PET)
                    if petInfo and petInfo.learned then
                        buffToShow = petInfo
                    end
                end
                --nothing to cast yet (soulstone after it's used, grimoire of sacrifice after the last sacrifice)
                if buffToShow == buff and buff.hideOnCooldown and isSpellOnCooldown(buff.spellbookId or buff.spellId) then
                    needsBuff = false
                end
            end
            if needsBuff then
                MCB.ShowMissingMessage(buffToShow, MCB.FormatMissingText(buffToShow, missingUnit), nil, missingUnit)
                buffToDisplay = buffToShow
                hasMissingBuff = true
                break
            elseif needsNotifying and not inCombat then
                --want to display the FIRST low duration buff
                lowDurationBuff = lowDurationBuff or buff
            end
        end
    end
    if not hasMissingBuff and lowDurationBuff then
        MCB.ShowMissingMessage(lowDurationBuff, MCB.REAPPLY_TEXT)
        hasMissingBuff = true
        buffToDisplay = lowDurationBuff
        displayingLowDurationBuff = true
    end
    return hasMissingBuff, buffToDisplay, displayingLowDurationBuff
end

function MCB.CheckAllLearned()
    MCB.HAS_SPELL_OVERLAY_COMPATIBLE_BUFF = false
    if MCB.NEEDS_BUFFS_CHECKED then
        MCB.CheckIfLearned(MCB.BUFFS)
    end

    if MCB.CLASS_STATE.isWarrior then
        MCB.CheckIfLearned(MCB.WARRIOR_STANCES)
    elseif MCB.CLASS_STATE.isPaladin then
        MCB.CheckIfLearned(MCB.PALADIN_AURAS)
    elseif MCB.CLASS_STATE.isEvoker then
        MCB.CheckIfLearned(MCB.EVOKER_ATTUNEMENTS)
    elseif MCB.CLASS_STATE.isWarlock then
        MCB.CheckIfLearned(MCB.WARLOCK_ALL_PETS)
        MCB.CheckIfLearned({MCB.WARLOCK_PET})
    elseif MCB.CLASS_STATE.isHunter then
        MCB.CheckIfLearned(MCB.HUNTER_ALL_PETS)
        MCB.CheckIfLearned({MCB.HUNTER_PET_MISSING})
        MCB.CheckIfLearned({MCB.HUNTER_PET_DEAD})
    elseif MCB.CLASS_STATE.isUnholyDk then
        MCB.CheckIfLearned({MCB.UNHOLY_GHOUL_MISSING})
    elseif MCB.CLASS_STATE.isFrostMageWithPet then
        MCB.CheckIfLearned({MCB.FROST_ELEMENTAL_MISSING})
    end

    --quick no for MCB.alliesMatter, which decides per zone and settings. watchesBags: a learned reminder that's about an item
    --in the bags (healthstone) needs a check when the bags change, shown or not
    MCB.CLASS_STATE.hasAllyBuffs = false
    MCB.CLASS_STATE.watchesBags = false
    for _, buff in ipairs(MCB.BUFFS) do
        if buff.learned and not buff.onlySelf then
            MCB.CLASS_STATE.hasAllyBuffs = true
        end
        if buff.learned and buff.itemsInBags then
            MCB.CLASS_STATE.watchesBags = true
        end
    end

    --the whitelist flags in Data.lua are a fallback: the game knows which auras it never makes secret, so ask it and pick up
    --blizzard's changes without an addon update. weapon imbues are read through the enchant api, not auras, so they're skipped
    if C_Secrets and C_Secrets.GetSpellAuraSecrecy and Enum.SecrecyLevel then
        for _, buff in ipairs(MCB.BUFFS) do
            --items in the bags (healthstone) aren't auras either, and must never count as readable in combat
            if buff.spellId and not buff.weaponEnchantSlot and not buff.itemsInBags then
                buff.whitelist = C_Secrets.GetSpellAuraSecrecy(buff.spellId) == Enum.SecrecyLevel.NeverSecret
            end
        end
    end
end

function MCB.CheckIfLearned(BUFFS)
    local hasLearnedBuffs = false
    local hasSpellOverlayCompatible = false
    for _, buff in ipairs(BUFFS) do
        local spellToCheck = buff.spellbookId or buff.spellId
        local known = C_SpellBook.IsSpellKnown(spellToCheck)
        local hasExcludeIfKnown = false
        if buff.excludeIfKnown and #buff.excludeIfKnown > 0 then
            for _, excludeSpellId in ipairs(buff.excludeIfKnown) do
                local excludeKnown = C_SpellBook.IsSpellKnown(excludeSpellId)
                if excludeKnown then
                    hasExcludeIfKnown = true
                    break
                end
            end
        end
        if not hasExcludeIfKnown then
            buff.learned = known
            if known then
                hasLearnedBuffs = true
                if buff.spellOverlayCompatible then
                    hasSpellOverlayCompatible = true
                end
            end
        else
            buff.learned = false
        end
    end
    MCB.HAS_SPELL_OVERLAY_COMPATIBLE_BUFF = MCB.HAS_SPELL_OVERLAY_COMPATIBLE_BUFF or hasSpellOverlayCompatible
    return hasLearnedBuffs
end

--the unit we found missing a buff, nil if a spell overlay check decided it since that can't tell us who
local function missingUnitFromCheck(unit)
    if MCB.ANYONE_MISSING_BUFF_CHECK_UNIT_SPELL_OVERLAY_CHECKED then
        return nil
    end
    return unit
end

--returns the current group unit token for a guid, nil if they're no longer in the group or the guid is secret
local function findGroupUnitByGUID(guid, groupSize)
    local unitStrings = IsInRaid() and MCB.UNIT_STRINGS.raid or MCB.UNIT_STRINGS.party
    local count = IsInRaid() and groupSize or groupSize - 1
    for i = 1, count do
        local unit = unitStrings[i]
        local unitGuid = UnitGUID(unit)
        if unitGuid and not (MCB.ISSECRETVALUE_AVAILABLE and issecretvalue(unitGuid)) and unitGuid == guid then
            return unit
        end
    end
    return nil
end

--remember who we displayed so the name doesn't jump between allies every check
local function rememberMissingAlly(buffWeNeed, unit)
    local guid = unit and UnitGUID(unit)
    if guid and MCB.ISSECRETVALUE_AVAILABLE and issecretvalue(guid) then
        guid = nil
    end
    MCB.LAST_MISSING_ALLY.buff = guid and buffWeNeed or nil
    MCB.LAST_MISSING_ALLY.guid = guid
end

function MCB.hasAnyItemInBags(itemIds)
    for _, itemId in ipairs(itemIds) do
        if C_Item.GetItemCount(itemId) > 0 then
            return true
        end
    end
    return false
end

--this will check units in the group and raid to see if they're missing a specific spellId
--first checks player, then tries to see if it's a raid, then tries group
-- returns whether anyone was missing buff, second parameter is if the buff was low duration on the player
-- third parameter is the unit missing the buff, nil if we can't tell who it is
function MCB.AnyoneMissingBuff(buffWeNeed, auraInfoCache)
    MCB.ANYONE_MISSING_BUFF_CHECK_UNIT_SPELL_OVERLAY_CHECKED = false
    --healthstones: an item in the bags, not an aura, so no aura scan and nothing secret to read. ahead of the secret return
    --below, a secret found in another buff's scan says nothing about the bags
    if buffWeNeed.itemsInBags then
        return not MCB.hasAnyItemInBags(buffWeNeed.itemsInBags), false, "player"
    end
    --immediately skip checking anyone if there's secret issues unless the buff is a weapon enchant which can be tracked out of combat in secret environments
    if MCB.IGNORE_BUFF_CHECKING_IMMEDIATELY_ON_SECRET_ISSUES and MCB.FOUND_SECRET_VALUE_ISSUE and not buffWeNeed.weaponEnchantSlot and not buffWeNeed.spellOverlayCompatible then
        return false, false
    end

    local groupSize = GetNumGroupMembers()

    --if the buff requires a healer in the group and player is not in a group, we're not going to check
    if not (groupSize > 0) and buffWeNeed.requiresHealerInGroup then
        return false, false
    end

    --basically custom code for Timelessness
    if buffWeNeed.onlyOnePerGroup then
        return MCB.handleOnlyOnePerGroupBuff(buffWeNeed, auraInfoCache)
    end
    
    local needsBuff, needsNotifying = MCB.CheckUnit("player", buffWeNeed, auraInfoCache)
    if needsBuff then
        return true, needsNotifying, missingUnitFromCheck("player")
    end
    --nobody else can have it, so don't walk the whole raid just for CheckUnit to turn each of them down
    if buffWeNeed.onlySelf then
        return false, needsNotifying
    end

    --a talented single target ally buff (source of magic) is wanted even where allies are ignored, same as symbiotic
    local ignoreAllies = MCB.ignoreAlliesBasedOnSettings() and not buffWeNeed.overrideIgnoreAllies
    if not ignoreAllies then
        if groupSize > 0 then
            --basically custom code for Source of Magic
            if buffWeNeed.requiresHealerInGroup then
                return MCB.checkIfHealerInGroupInZoneWithoutBuff(buffWeNeed, auraInfoCache)
            end

            --only the name styles care who is missing, so only they need to keep showing the same ally
            local keepSameAlly = MCB.notificationStyleShowsAllyName()
            if keepSameAlly and MCB.LAST_MISSING_ALLY.buff == buffWeNeed and not MCB.ANYONE_MISSING_BUFF_CHECK_UNIT_SPELL_OVERLAY_CHECKED then
                local lastUnit = findGroupUnitByGUID(MCB.LAST_MISSING_ALLY.guid, groupSize)
                if lastUnit and MCB.CheckUnit(lastUnit, buffWeNeed, auraInfoCache) then
                    return true, needsNotifying, missingUnitFromCheck(lastUnit)
                end
            end

            if IsInRaid() then
                for i = 1, groupSize do
                    --we already did this check, but it must have come back false but if we DID check it was a fallback because normal buff checking does not work
                    if not buffWeNeed.whitelist and buffWeNeed.spellOverlayCompatible and MCB.ANYONE_MISSING_BUFF_CHECK_UNIT_SPELL_OVERLAY_CHECKED then
                        return false, false
                    end
                    local unit = MCB.UNIT_STRINGS.raid[i]
                    if MCB.CheckUnit(unit, buffWeNeed, auraInfoCache) then
                        local missingUnit = missingUnitFromCheck(unit)
                        if keepSameAlly then rememberMissingAlly(buffWeNeed, missingUnit) end
                        return true, needsNotifying, missingUnit
                    end
                end
            else
                for i = 1, groupSize - 1 do
                    --we already did this check, but it must have come back false but if we DID check it was a fallback because normal buff checking does not work
                    if not buffWeNeed.whitelist and buffWeNeed.spellOverlayCompatible and MCB.ANYONE_MISSING_BUFF_CHECK_UNIT_SPELL_OVERLAY_CHECKED then
                        return false, false
                    end
                    local unit = MCB.UNIT_STRINGS.party[i]
                    if MCB.CheckUnit(unit, buffWeNeed, auraInfoCache) then
                        local missingUnit = missingUnitFromCheck(unit)
                        if keepSameAlly then rememberMissingAlly(buffWeNeed, missingUnit) end
                        return true, needsNotifying, missingUnit
                    end
                end
            end
        end
    end
    return false, needsNotifying
end

function MCB.handleOnlyOnePerGroupBuff(buffWeNeed, auraInfoCache)
    if MCB.IGNORE_BUFF_CHECKING_IMMEDIATELY_ON_SECRET_ISSUES and MCB.FOUND_SECRET_VALUE_ISSUE and not buffWeNeed.spellOverlayCompatible then
        return false, false
    end
    local needsNotifying = false
    local secretValueIssuesOccurred = false

    --if we are in combat, depending on settings we don't want to check, so immediately return false
    local shouldShowInCombat = buffWeNeed.showInCombat or MCB.showBuffsInCombatCheck()
    local canDetectInCombat = buffWeNeed.spellOverlayCompatible
     if (InCombatLockdown() or IsEncounterInProgress()) and not (shouldShowInCombat and canDetectInCombat) then
        return false, false
    end


    --don't do any further checking if we already know there's secret issues
    if MCB.IGNORE_BUFF_CHECKING_IMMEDIATELY_ON_SECRET_ISSUES and auraInfoCache.hasSecretValueIssues and auraInfoCache.hasSecretValueIssues["player"] and not buffWeNeed.spellOverlayCompatible  then
        return false, false
    end

    -- we are ignoring this buff, so we don't want to show a message
    if MCB.GetSettingsValue("ignoredSettingsIds")[buffWeNeed.settingsId] then
        return false, false
    end
    --if there is a specId field, we want to make sure we're on the right spec to check this buff
    if(buffWeNeed.specIds and #buffWeNeed.specIds > 0) and not MCB.contains(buffWeNeed.specIds, MCB.CURRENT_SPEC_ID) then
        return false, false
    end

    local ignoreRange = MCB.ignoreRangeCheckBasedOnSettings() or buffWeNeed.ignoreRangeCheck
    local ignoreAllies = MCB.ignoreAlliesBasedOnSettings() or buffWeNeed.ignoreAllies

    local numMembers = GetNumGroupMembers()
    wipe(MCB.UNITS_TABLE)
    local units = MCB.UNITS_TABLE
    local foundValidTarget = false
    --the first ally in sight who could take it but is out of range, they may walk into a short range without an event
    local outOfRangeUnit = nil
    local canHaveCompanion = false
    if not buffWeNeed.ignoreSelf then
        table.insert(units, "player")
    else
        -- if we are ignoring self and there are no group members or we're ignoring allies -- then we don't need to message
        if not (numMembers > 0) or (ignoreAllies and not buffWeNeed.overrideIgnoreAllies) then
            return false, false
        end
    end

    --normally we would check for ignore allies, but we're checking that the buff exists in the group so we don't want to miss if it's on someone
    --I changed this because of Earth shield, but I gave overrideIgnoreAllies to Source of Magic, Symbiotic Relationship and the Beacons
    if not (ignoreAllies and not buffWeNeed.overrideIgnoreAllies) then
        if IsInRaid() then
            for i = 1, numMembers do table.insert(units, MCB.UNIT_STRINGS.raid[i]) end
        elseif numMembers > 0 then
            for i = 1, numMembers - 1 do table.insert(units, MCB.UNIT_STRINGS.party[i]) end
        end
    end
    -- this is to deal with Brann and Valeera being valid party members
    if MCB.instanceType then
        if MCB.instanceType == "scenario" then
            canHaveCompanion = true
        end
    else
        MCB.setInstanceInformation()
    end

    --now that all other validity checking is done, we want to do a spell overlay check if it's what we should be doing:
    if buffWeNeed.spellOverlayCompatible and ((MCB.IGNORE_BUFF_CHECKING_IMMEDIATELY_ON_SECRET_ISSUES and MCB.FOUND_SECRET_VALUE_ISSUE) or ((InCombatLockdown() or IsEncounterInProgress()))) then
        return MCB.checkSpellOverlay(buffWeNeed)
    end

    for _, unit in ipairs(units) do
        --in a raid the player is also one of the raid slots, which must not count as an ally for a buff that can't go on them
        if not (buffWeNeed.ignoreSelf and MCB.isPlayerUnit(unit)) and MCB.isUnitAValidTarget(unit, buffWeNeed, canHaveCompanion) then
            local hasSomeoneElsesBuff = false
            local hasMutuallyExclusiveBuff = false
            local foundBuff = false
            local auraInfoArray = MCB.getUnitAurasArrayFromCache(unit, auraInfoCache)
            local hasSecretValueIssues = true
            if auraInfoCache.hasSecretValueIssues then
                hasSecretValueIssues = auraInfoCache.hasSecretValueIssues[unit]
            end
            if MCB.IGNORE_BUFF_CHECKING_IMMEDIATELY_ON_SECRET_ISSUES and hasSecretValueIssues then
                if buffWeNeed.spellOverlayCompatible then
                    return MCB.checkSpellOverlay(buffWeNeed)
                else
                    return false, false
                end
            end
            secretValueIssuesOccurred = secretValueIssuesOccurred or hasSecretValueIssues
            if auraInfoArray then
                for _, auraInfo in ipairs(auraInfoArray) do
                    if MCB.ISSECRETVALUE_AVAILABLE and (not issecretvalue(auraInfo.spellId)) and (not issecretvalue(auraInfo.sourceUnit)) then
                        if auraInfo.spellId == buffWeNeed.spellId or (buffWeNeed.extraBuffSpellIds and MCB.contains(buffWeNeed.extraBuffSpellIds, auraInfo.spellId)) then
                            --found the buff on someone, but it needs to be ours
                            if auraInfo.mcbFromPlayer then
                                --also check if duration is low for notification
                                if not buffWeNeed.ignoreDuration and (not issecretvalue(auraInfo.expirationTime)) and MCB.doesDurationNeedNotifyingSec(auraInfo.expirationTime) then
                                    needsNotifying = true
                                end
                                --the player never gets here for ignoreSelf buffs, the loop skips them
                                foundBuff = true
                            else
                                if not buffWeNeed.playerCanHaveMultiples then
                                    hasSomeoneElsesBuff = true
                                end
                            end
                        else
                            --check if aura is a mutually exclusive one we own
                            if MCB.auraSpellInExtraSpellIds(auraInfo.spellId, buffWeNeed.mutuallyExclusiveWith) and auraInfo.mcbFromPlayer then
                                hasMutuallyExclusiveBuff = true
                            end
                        end
                    end
                end
            end
            if foundBuff then
                return false, needsNotifying
            end
            if not hasSomeoneElsesBuff and not hasMutuallyExclusiveBuff then
                if ignoreRange or MCB.passesRangeCheck(unit, buffWeNeed) then
                    foundValidTarget = true
                elseif not outOfRangeUnit and UnitIsVisible(unit) and MCB.isOutsideShortSpellRange(unit, buffWeNeed) then
                    outOfRangeUnit = unit
                end
            end
        elseif UnitIsDeadOrGhost(unit) and not (buffWeNeed.ignoreSelf and MCB.isPlayerUnit(unit)) then
            --a dead ally keeps the buff until they release (a soulstone waiting to be used), so ours on them still counts as placed.
            --never a target, and an unreadable scan is skipped instead of blocking the whole check
            local auraInfoArray = MCB.getUnitAurasArrayFromCache(unit, auraInfoCache)
            local hasSecretValueIssues = auraInfoCache.hasSecretValueIssues and auraInfoCache.hasSecretValueIssues[unit]
            if auraInfoArray and not hasSecretValueIssues then
                for _, auraInfo in ipairs(auraInfoArray) do
                    if auraInfo.mcbFromPlayer and (auraInfo.spellId == buffWeNeed.spellId or
                        (buffWeNeed.extraBuffSpellIds and MCB.contains(buffWeNeed.extraBuffSpellIds, auraInfo.spellId))) then
                        return false, false
                    end
                end
            end
        end
    end
    if secretValueIssuesOccurred then
        if buffWeNeed.spellOverlayCompatible then
            return MCB.checkSpellOverlay(buffWeNeed)
        else
            return false, false
        end
    end
    if not foundValidTarget and outOfRangeUnit then
        MCB.noteShortRangeRecheck()
    end
    return foundValidTarget, false
end

--only works with spells that have a spell overlay glow when missing
function MCB.checkSpellOverlay(buff)
    MCB.ANYONE_MISSING_BUFF_CHECK_UNIT_SPELL_OVERLAY_CHECKED = true
    if MCB.doSpellOverlayChecks() and C_SpellActivationOverlay.IsSpellOverlayed(buff.spellId) then
        if buff.spellOverlayNeedsParty and GetNumGroupMembers() < 2 then
            return false, false
        end
        if (not InCombatLockdown() and not IsEncounterInProgress()) or MCB.checkSpellOverlayInCombat(buff) then
            return true, false
        end
    end
    return false, false
end

--returns true if missing buff, returns false if buff is there or we don't want to show message
function MCB.CheckUnit(unit, buffWeNeed, auraInfoCache)
    if MCB.IGNORE_BUFF_CHECKING_IMMEDIATELY_ON_SECRET_ISSUES and MCB.FOUND_SECRET_VALUE_ISSUE and not buffWeNeed.weaponEnchantSlot and not buffWeNeed.spellOverlayCompatible then
        return false, false
    end
    local needsNotifying = false
     

    --if we are ignoring self, then obviously don't check self
    if buffWeNeed.ignoreSelf and MCB.isPlayerUnit(unit) then
        return false, false
    end

    --if we are in combat, we may not want to do an aura check depending on settings, so immediately return false
    local shouldShowInCombat = buffWeNeed.showInCombat or MCB.showBuffsInCombatCheck()
    local canDetectInCombat = buffWeNeed.spellOverlayCompatible or buffWeNeed.whitelist
     if (InCombatLockdown() or IsEncounterInProgress()) and not (shouldShowInCombat and canDetectInCombat) then
        return false, false
    end


    -- we are ignoring this buff, so we don't want to show a message
    if MCB.GetSettingsValue("ignoredSettingsIds")[buffWeNeed.settingsId] then
        return false, false
    end

    --if there is a specId field, we want to make sure we're on the right spec to check this buff
    if(buffWeNeed.specIds and #buffWeNeed.specIds > 0) and not MCB.contains(buffWeNeed.specIds, MCB.CURRENT_SPEC_ID) then
        return false, false
    end

    --now that all other validity checking is done, we want to do a spell overlay check if it's what we should be doing:
    if buffWeNeed.spellOverlayCompatible and ((MCB.IGNORE_BUFF_CHECKING_IMMEDIATELY_ON_SECRET_ISSUES and MCB.FOUND_SECRET_VALUE_ISSUE) or (InCombatLockdown() or IsEncounterInProgress())) then
        return MCB.checkSpellOverlay(buffWeNeed)
    end

    if MCB.isUnitAValidTarget(unit, buffWeNeed) then
        if MCB.passesRangeCheck(unit, buffWeNeed) then
            local hasBuff = false
            if buffWeNeed.weaponEnchantSlot then
                --weapon enchants need to be checked differently
                local enchantNeedsNotifying
                hasBuff, enchantNeedsNotifying = MCB.HasWeaponEnchant(buffWeNeed)
                needsNotifying = enchantNeedsNotifying or needsNotifying
            else
                local auraInfoList = MCB.getUnitAurasFromCache(unit, auraInfoCache)
                local hasSecretValueIssues = true
                if auraInfoCache.hasSecretValueIssues then
                    hasSecretValueIssues = auraInfoCache.hasSecretValueIssues[unit]
                end
                if MCB.IGNORE_BUFF_CHECKING_IMMEDIATELY_ON_SECRET_ISSUES and hasSecretValueIssues then
                    if buffWeNeed.spellOverlayCompatible then
                        return MCB.checkSpellOverlay(buffWeNeed)
                    else
                        return false, false
                    end
                end
                if auraInfoList then
                    local auraInfo = auraInfoList[buffWeNeed.spellId]
                    if not auraInfo then
                        auraInfo = MCB.auraCacheHasAnExtraSpellId(auraInfoList, buffWeNeed.extraBuffSpellIds)
                    end
                    if auraInfo then
                        hasBuff = true
                        if unit == "player" and not buffWeNeed.ignoreDuration and MCB.doesDurationNeedNotifyingSec(auraInfo.expirationTime) then
                            needsNotifying = true
                        end
                    end
                end
                if not (hasBuff or needsNotifying) and hasSecretValueIssues then
                    if buffWeNeed.spellOverlayCompatible then
                        return MCB.checkSpellOverlay(buffWeNeed)
                    elseif unit == "player" and buffWeNeed.whitelist then
                        local playerAura = C_UnitAuras.GetPlayerAuraBySpellID(buffWeNeed.spellId)
                        if playerAura then
                            hasBuff = true
                            if not buffWeNeed.ignoreDuration and MCB.doesDurationNeedNotifyingSec(playerAura.expirationTime) then
                                needsNotifying = true
                            end
                        end
                    else
                        return false, false
                    end
                end
            end

            if not hasBuff then
                return true, false
            end
        end
    end
    return false, needsNotifying
end

function MCB.passesRangeCheck(unit, buffWeNeed)
    if unit == "player" then
        return true
    else
        local inSameZone, mapApiWorked = MCB.IsInSameZone(unit)
        if not inSameZone and mapApiWorked then
            return false
        elseif buffWeNeed.ignoreRangeCheck then
            return true
        elseif MCB.ignoreRangeCheckBasedOnSettings() then
            return true
        elseif buffWeNeed.rangeCheckYards then
            return MCB.passesRangeCheckYards(unit, buffWeNeed.rangeCheckYards)
        else
            local spellIdToCheck = buffWeNeed.spellbookId or buffWeNeed.spellId
            local inRange = C_Spell.IsSpellInRange(spellIdToCheck, unit)
            return inRange
        end
    end
end

--group members are read again when they cross about 40 yards (UNIT_IN_RANGE_UPDATE), nothing fires when one walks into a
--shorter spell range (source of magic is 25 yards). when no reminder showed because an ally in sight was outside that
--range, the reapply timer looks again in a few seconds. only when the game says out of range (false): nil means it can't
--tell (vehicle and such) and would recheck forever. callers ask for each ally in sight that failed the range check, so one
--the game can't tell about doesn't hide another that's really out of range. out of combat only, like the timer
local RANGE_RECHECK_SECONDS = 3
--spell id -> true when its range is under 40 yards, read once (a raid can ask for every ally in sight on every check)
local isShortRangeSpell = {}
function MCB.isOutsideShortSpellRange(unit, buffWeNeed)
    if buffWeNeed.rangeCheckYards then
        return false
    end
    local spellId = buffWeNeed.spellbookId or buffWeNeed.spellId
    if isShortRangeSpell[spellId] == nil then
        local spellInfo = C_Spell.GetSpellInfo(spellId)
        if not spellInfo then
            return false
        end
        isShortRangeSpell[spellId] = spellInfo.maxRange and spellInfo.maxRange > 0 and spellInfo.maxRange < 40 or false
    end
    return isShortRangeSpell[spellId] and C_Spell.IsSpellInRange(spellId, unit) == false
end

function MCB.noteShortRangeRecheck()
    MCB.noteReapplyDue(RANGE_RECHECK_SECONDS, 0)
end

-- for untargeted group buffs (Battle Shout, Blessing of the Bronze) where C_Spell.IsSpellInRange doesn't work
function MCB.passesRangeCheckYards(unit, maxYards)
    if not UnitIsVisible(unit) then
        return false
    end
    local rangeCheck = LibStub("LibRangeCheck-3.0", true)
    if not rangeCheck then
        return true
    end
    -- no maxRange means either no checkers loaded yet or the unit is past the farthest checker, treat both as out of range
    local minRange, maxRange = rangeCheck:GetRange(unit)
    return maxRange ~= nil and minRange < maxYards
end

function MCB.isUnitAValidTarget(unit, buffWeNeed, canHaveCompanion)
    return UnitExists(unit) and not UnitIsDeadOrGhost(unit) and UnitIsConnected(unit) and (UnitIsPlayer(unit) or canHaveCompanion) and (unit == "player" or not buffWeNeed.onlySelf) and UnitCanAssist("player", unit) and not MCB.isUnitPhased(unit)
end

-- phased players (war mode, sharding, chromie time) can't receive buffs
function MCB.isUnitPhased(unit)
    local phaseReason = UnitPhaseReason(unit)
    if MCB.ISSECRETVALUE_AVAILABLE and issecretvalue(phaseReason) then
        return false
    end
    return phaseReason ~= nil
end

--UnitIsUnit can be secret on an addon-restricted map. group tokens are matched by the player's own raid slot instead
--(UnitInRaid("player") is never secret, party tokens are never the player), only other tokens like target ask UnitIsUnit
function MCB.isPlayerUnit(unit)
    if unit == "player" then
        return true
    end
    if MCB.GROUP_UNIT_TOKENS[unit] then
        local raidIndex = IsInRaid() and UnitInRaid("player")
        return raidIndex and MCB.UNIT_STRINGS.raid[raidIndex] == unit or false
    end
    local isPlayer = UnitIsUnit(unit, "player")
    if MCB.ISSECRETVALUE_AVAILABLE and issecretvalue(isPlayer) then
        return false
    end
    return isPlayer
end

function MCB.auraSpellInExtraSpellIds(spellId, extraSpellIds)
    local extraSpells = extraSpellIds or {}
    return MCB.contains(extraSpells, spellId)
end

function MCB.auraCacheHasAnExtraSpellId(auraInfoList, extraSpellIds)
    local extraSpells = extraSpellIds or {}
    for _, extraSpellId in ipairs(extraSpells) do
       if auraInfoList[extraSpellId] then
            return auraInfoList[extraSpellId]
       end
    end
    return false
end

function MCB.HasWeaponEnchant(enchant)
    local hasMainHandEnchant, mainHandExpiration, mainHandEnchantID = getTemporaryEnchant(16)
    local hasOffHandEnchant, offHandExpiration = getTemporaryEnchant(17)
    local hasRangedEnchant, rangedExpiration = getTemporaryEnchant(18)
    --if the values are secret, we're just going to assume the player has the enchants
    if MCB.ISSECRETVALUE_AVAILABLE and (issecretvalue(hasMainHandEnchant) or issecretvalue(mainHandEnchantID)) then
        return true
    end
    --an imbue can't be missing from a hand that can't take it (unarmed, a frill or two-hander where a shield imbue goes)
    local slot = (enchant.weaponEnchantSlot == "main" and 16) or (enchant.weaponEnchantSlot == "off" and 17) or nil
    if slot then
        local canTakeImbue
        if enchant.needsShield then
            canTakeImbue = MCB.hasShieldInSlot(slot)
        else
            canTakeImbue = MCB.hasWeaponInSlot(slot)
        end
        if not canTakeImbue then
            return true, false
        end
    end
    if (hasMainHandEnchant and enchant.weaponEnchantSlot == "main") then
        return true, MCB.doesDurationNeedNotifyingMs(mainHandExpiration)
    elseif (hasOffHandEnchant and enchant.weaponEnchantSlot == "off") then
        return true, MCB.doesDurationNeedNotifyingMs(offHandExpiration)
    elseif (hasRangedEnchant and enchant.weaponEnchantSlot == "ranged") then
        return true, MCB.doesDurationNeedNotifyingMs(rangedExpiration)
    else
        return false, false
    end
end

--each helper notes when its reminder will be due (MCB.noteReapplyDue) so the reapply timer can check right then,
--but only when the player has that reminder turned on
function MCB.doesDurationNeedNotifyingMs(durationLeftInMs)
    if not MyAddon.db.profile.notifyWhenDurationLow then
        return false
    end
    local timeLeft = durationLeftInMs / 1000
    local threshold = MyAddon.db.profile.durationLeft * 60
    MCB.noteReapplyDue(timeLeft, threshold)
    return timeLeft <= threshold
end

function MCB.doesConsumableDurationNeedNotifyingMs(durationLeftInMs)
    if not MyAddon.db.profile.notifyForConsumables or not durationLeftInMs or durationLeftInMs <= 0 then
        return false
    end
    local timeLeft = durationLeftInMs / 1000
    local threshold = MyAddon.db.profile.durationForConsumables * 60
    MCB.noteReapplyDue(timeLeft, threshold)
    return timeLeft <= threshold
end

function MCB.doesDurationNeedNotifyingSec(expirationTimeInSeconds)
    if not MyAddon.db.profile.notifyWhenDurationLow
        or (MCB.ISSECRETVALUE_AVAILABLE and issecretvalue(expirationTimeInSeconds))
        or not expirationTimeInSeconds or expirationTimeInSeconds <= 0 then
        return false
    end
    local timeLeft = expirationTimeInSeconds - GetTime()
    local threshold = MyAddon.db.profile.durationLeft * 60
    MCB.noteReapplyDue(timeLeft, threshold)
    return timeLeft <= threshold
end

function MCB.doesConsumableDurationNeedNotifyingSec(expirationTimeInSeconds)
    if not MyAddon.db.profile.notifyForConsumables
        or (MCB.ISSECRETVALUE_AVAILABLE and issecretvalue(expirationTimeInSeconds))
        or not expirationTimeInSeconds or expirationTimeInSeconds <= 0 then
        return false
    end
    local timeLeft = expirationTimeInSeconds - GetTime()
    local threshold = MyAddon.db.profile.durationForConsumables * 60
    MCB.noteReapplyDue(timeLeft, threshold)
    return timeLeft <= threshold
end

function MCB.doesCustomBuffDurationNeedNotifyingSec(expirationTimeInSeconds, fullDurationInSeconds)
    if not MyAddon.db.profile.notifyForCustom
        or (MCB.ISSECRETVALUE_AVAILABLE and issecretvalue(expirationTimeInSeconds))
        or not expirationTimeInSeconds or expirationTimeInSeconds <= 0 then
        return false
    end
    local threshold = MyAddon.db.profile.durationForCustom * 60
    --a buff that never lasts longer than the threshold (barkskin) would say REAPPLY the moment it's cast, nothing to act on.
    --0 = no duration, a secret duration falls through to the time left as before
    if fullDurationInSeconds and not (MCB.ISSECRETVALUE_AVAILABLE and issecretvalue(fullDurationInSeconds))
        and fullDurationInSeconds > 0 and fullDurationInSeconds <= threshold then
        return false
    end
    local timeLeft = expirationTimeInSeconds - GetTime()
    MCB.noteReapplyDue(timeLeft, threshold)
    return timeLeft <= threshold
end

function MCB.GetSpellTexture(spellId)
    local iconTexture = C_Spell.GetSpellTexture(spellId)
    return iconTexture
end

--may the gods help us all, this needs a rework, it does work though...
--the locals have gotten a little out of hand...
function MCB.HandleRoguePoisons(auraInfoCache)
    local isDragonTempered = MCB.CLASS_STATE.isDragonTemperedRogue
    local isImprovedWoundPoison = MCB.CLASS_STATE.isImprovedWoundPoisonRogue
    local hasMissingBuff = false
    local hasLethal = false
    local hasNonLethal = false
    local hasDragonTemperedLethal = false
    local hasDragonTemperedNonLethal = false
    local defaultLethal = nil
    local defaultNonLethal = nil
    local dragonTemperedLethal = nil
    local dragonTemperedNonLethal = nil
    local hasDefaultLethalOverride = false
    local hasDefaultNonLethalOverride = false
    local buff = nil;
    local hasLearnedLethal = false
    local hasLearnedNonLethal = false
    local lethalLowDuration = false
    local nonLethalLowDuration = false
    local currentLethal = nil
    local currentNonLethal = nil
    local showingLowDurationBuff = false

    for _, buff in ipairs(MCB.BUFFS) do
        local needsBuff, needsNotifying = MCB.CheckUnit("player", buff, auraInfoCache)
        if not needsBuff then
            if buff.poisonType == "nonlethal" then
                -- we already had a nonlethal, that means this is a dragon tempered buff
                if hasNonLethal then
                    hasDragonTemperedNonLethal = true
                    nonLethalLowDuration = nonLethalLowDuration or needsNotifying or false
                    if not currentNonLethal or needsNotifying then
                        currentNonLethal = buff
                    end
                else
                    hasNonLethal = true
                    nonLethalLowDuration = needsNotifying or false
                    if not currentNonLethal or needsNotifying then
                        currentNonLethal = buff
                    end
                end
            else
                -- we already had a lethal, that means this is a dragon tempered buff
                if hasLethal then
                    hasDragonTemperedLethal = true
                    lethalLowDuration = lethalLowDuration or needsNotifying or false
                    if not currentLethal or needsNotifying then
                        currentLethal = buff
                    end
                else
                    hasLethal = true
                    lethalLowDuration = needsNotifying or false
                    if not currentLethal or needsNotifying then
                        currentLethal = buff
                    end
                end
               
            end
        end

        --THE ORDER OF THE ROGUE BUFFS MATTERS BECAUSE OF THIS -> we put the defaults LAST(ish) so that defaultLethal and defaultNonLethal are ONLY populated at the last 
        --look of these buffs by the default tag, otherwise the dragon tempered code will not pick up the right poison to use as dragon tempered
        --default is crippling poison so if we're ignoring crippling poison we don't want it as the default
        if buff.poisonType == "nonlethal" and buff.default and not hasDefaultNonLethalOverride and not MyAddon.db.profile.ignoreCripplingPoison then
            defaultNonLethal = buff
        elseif buff.poisonType == "lethal" and buff.default and not hasDefaultLethalOverride then
            defaultLethal = buff
        end

        --these override values can be "true" if user did not select a spell and only selected the checkbox to override
        --still works as expected because "true" will not match any spellIds
        if buff.poisonType == "nonlethal" and MyAddon.db.profile.overrideDefaultNonLethalPoison and MyAddon.db.profile.overrideNonLethalWithTalent then
            if (buff.spellId == 381637 or buff.spellId == 5761) and buff.learned then
                defaultNonLethal = buff
                hasDefaultNonLethalOverride = true
            end
        elseif buff.poisonType == "nonlethal" and MyAddon.db.profile.overrideDefaultNonLethalPoison and MyAddon.db.profile.overrideDefaultNonLethalPoison == buff.spellId and buff.learned and (not MyAddon.db.profile.ignoreCripplingPoison or buff.spellId ~= 3408) then
            defaultNonLethal = buff
            hasDefaultNonLethalOverride = true
        elseif buff.poisonType == "lethal" and isImprovedWoundPoison and MyAddon.db.profile.overrideLethalWoundWithTalent and buff.spellId == 8679 and buff.learned then
            --if the player has improved wound poison talented and they selected to override if that's the case, we want that as the default override
            defaultLethal = buff
            hasDefaultLethalOverride = true
        elseif buff.poisonType == "lethal" and not (isImprovedWoundPoison and MyAddon.db.profile.overrideLethalWoundWithTalent) and MyAddon.db.profile.overrideDefaultLethalPoison and MyAddon.db.profile.overrideDefaultLethalPoison == buff.spellId and buff.learned then
            defaultLethal = buff
            hasDefaultLethalOverride = true
        end

        if buff.poisonType == "nonlethal" and buff.learned and (not MyAddon.db.profile.ignoreCripplingPoison or buff.spellId ~= 3408) then
            hasLearnedNonLethal = true
            --look for a valid dragon tempered buff, aka a learned poison that isn't the default
            if not dragonTemperedNonLethal and (not defaultNonLethal or defaultNonLethal.spellId ~= buff.spellId) then
                -- if there isn't a default or the default doesn't match this buff, then this is a valid target for dragon tempered
                dragonTemperedNonLethal = buff
            end
        elseif buff.poisonType == "lethal" and buff.learned then
            hasLearnedLethal = true
            --look for a valid dragon tempered buff, aka a learned poison that isn't the default
            if not dragonTemperedLethal and (not defaultLethal or defaultLethal.spellId ~= buff.spellId) then
                -- if there isn't a default or the default doesn't match this buff, then this is a valid target for dragon tempered
                dragonTemperedLethal = buff
            end
        end
    end

    --with crippling ignored and no override picking a talent poison, nothing set a default. the first learned non-lethal
    --that isn't the ignored crippling is the dragon tempered candidate (it had no default to skip)
    if not defaultNonLethal then
        defaultNonLethal = dragonTemperedNonLethal
    end

    if isDragonTempered then
        --if the player is using dragon tempered, we need to fudge the variables to display the correct missing buffs
        if not hasDragonTemperedNonLethal and hasNonLethal then
            -- figure out between the default and the extra poison we pulled for dragon tempered what the user is missing
            if currentNonLethal and defaultNonLethal and currentNonLethal.spellId == defaultNonLethal.spellId then
                --if the current non lethal matches the default, we want to display the dragon tempered
                if dragonTemperedNonLethal and dragonTemperedNonLethal.spellId ~= currentNonLethal.spellId then
                    defaultNonLethal = dragonTemperedNonLethal
                end
            end
            --need to set this to make sure the missing message gets shown
            if defaultNonLethal and (not currentNonLethal or currentNonLethal.spellId ~= defaultNonLethal.spellId) then
                hasNonLethal = false
            end
        end

        if not hasDragonTemperedLethal and hasLethal then
            if currentLethal and defaultLethal and currentLethal.spellId == defaultLethal.spellId then
                if dragonTemperedLethal and dragonTemperedLethal.spellId ~= currentLethal.spellId then
                    defaultLethal = dragonTemperedLethal
                end
            end
            --need to set this to make sure the missing message gets shown
            if defaultLethal and (not currentLethal or currentLethal.spellId ~= defaultLethal.spellId) then
                hasLethal = false
            end
        end
    end

    --REAPPLY waits until combat ends, same as buffs
    local inCombat = InCombatLockdown() or IsEncounterInProgress()
    if hasLearnedNonLethal and not MyAddon.db.profile.ignoreNonLethalPoisons then
        if not hasNonLethal then
            if defaultNonLethal then
                MCB.ShowMissingMessage(defaultNonLethal)
                showingLowDurationBuff = false
                hasMissingBuff = true
                buff = defaultNonLethal
            end
        elseif nonLethalLowDuration and not inCombat then
            MCB.ShowMissingMessage(currentNonLethal, MCB.REAPPLY_TEXT)
            showingLowDurationBuff = true
            buff = currentNonLethal
            hasMissingBuff = true
        end
    end
    if hasLearnedLethal and not MyAddon.db.profile.ignoreLethalPoisons then
        if not hasLethal then
            if defaultLethal then
                MCB.ShowMissingMessage(defaultLethal)
                showingLowDurationBuff = false
                hasMissingBuff = true
                buff = defaultLethal
            end
        elseif lethalLowDuration and not hasMissingBuff and not inCombat then
            MCB.ShowMissingMessage(currentLethal, MCB.REAPPLY_TEXT)
            showingLowDurationBuff = true
            buff = currentLethal
            hasMissingBuff = true
        end
    end

    return hasMissingBuff, buff, showingLowDurationBuff
end

--true when an ally buff could show here: learned, not ignored in the settings, shown in this zone (soulstone's zone setting) and,
--where allies are ignored, one that looks at allies anyway (overrideIgnoreAllies, spell overlay glows). asked on every ally event,
--a loop over a few buffs, so settings and zone changes need no refresh
function MCB.alliesMatter()
    if not MCB.CLASS_STATE.hasAllyBuffs then
        return false
    end
    local alliesIgnored = MCB.ignoreAlliesBasedOnSettings()
    local ignoredSettingsIds = MCB.GetSettingsValue("ignoredSettingsIds")
    for _, buff in ipairs(MCB.BUFFS) do
        if buff.learned and not buff.onlySelf and not buff.ignoreAsBuff and not ignoredSettingsIds[buff.settingsId]
            and (not alliesIgnored or buff.overrideIgnoreAllies or buff.spellOverlayCompatible) and isBuffShownInZone(buff) then
            return true
        end
    end
    return false
end

function MCB.ignoreAlliesBasedOnSettings()
    if MCB.instanceType then
        if MCB.getZoneSettings(MCB.instanceType).ignoreAlliesGlobally or 
            (MCB.getZoneSettings(MCB.instanceType).ignoreAllies and MCB.getZoneSettings(MCB.instanceType).ignoreAllies[MCB.CLASS_NAME]) then
            return true
        end
    else
        MCB.setInstanceInformation()
    end
    return false
end

function MCB.ignoreRangeCheckBasedOnSettings()
    if MCB.instanceType then
        if  MCB.getZoneSettings(MCB.instanceType).ignoreRangeGlobally or
            (MCB.getZoneSettings(MCB.instanceType).ignoreRange and MCB.getZoneSettings(MCB.instanceType).ignoreRange[MCB.CLASS_NAME]) then
            return true
        end
    else
        MCB.setInstanceInformation()
    end
    return false
end

function MCB.needFoodCheckInZone()
    if MCB.instanceType then
        if MCB.getZoneSettings(MCB.instanceType).trackFood then
            if MCB.instanceType == "party" or MCB.instanceType == "raid" then
                if MyAddon.db.profile.ignoreLegacyContentForFood and MCB.isLegacyContent() then
                    return false
                else
                    return MCB.checkDifficultySettingsAndCurrentZone("showFood")
                end
            end
            return true
        end
    else
        MCB.setInstanceInformation()
    end
    return false
end

function MCB.needFlaskCheckInZone()
    if MCB.instanceType then
        if MCB.getZoneSettings(MCB.instanceType).trackFlask then
            if MCB.instanceType == "party" or MCB.instanceType == "raid" then
                if MyAddon.db.profile.ignoreLegacyContentForFlask and MCB.isLegacyContent() then
                    return false
                else
                    return MCB.checkDifficultySettingsAndCurrentZone("showFlask")
                end
            end
            return true
        end
    else
        MCB.setInstanceInformation()
    end
    return false
end

function MCB.needOilCheckInZone()
    if MCB.instanceType then
        if MCB.getZoneSettings(MCB.instanceType).trackOil then
            if MCB.instanceType == "party" or MCB.instanceType == "raid" then
                if MyAddon.db.profile.ignoreLegacyContentForOil and MCB.isLegacyContent() then
                    return false
                else
                    return MCB.checkDifficultySettingsAndCurrentZone("showOil")
                end
            end
            return true
        end
    else
        MCB.setInstanceInformation()
    end
    return false
end

function MCB.needCustomSpellIdsInZone()
    if MCB.instanceType then
        if MCB.getZoneSettings(MCB.instanceType).showCustomSpellIds then
            if MCB.instanceType == "party" or MCB.instanceType == "raid" then
                if MyAddon.db.profile.ignoreLegacyContentForCustom and MCB.isLegacyContent() then
                    return false
                else
                    return MCB.checkDifficultySettingsAndCurrentZone("showCustom")
                end
            end
            return true
        end
    else
        MCB.setInstanceInformation()
    end
    return false
end

function MCB.isMythicDungeon(ignoreMythicPlus)
    if MCB.instanceDifficultyId then
        return not MCB.isLegacyContent() and ((MCB.instanceDifficultyId  == 8 and not ignoreMythicPlus)  or MCB.instanceDifficultyId  == 23)
    else
        MCB.setInstanceInformation()
    end
    return false
end

function MCB.isNotLFRRaid()
    if MCB.instanceDifficultyId then
        return not MCB.isLegacyContent() and (MCB.instanceDifficultyId == 14 or MCB.instanceDifficultyId == 15 or MCB.instanceDifficultyId == 16)
    else
        MCB.setInstanceInformation()
    end
    return false
end

function MCB.checkDifficultySettingsAndCurrentZone(buffSettingName)
    if MCB.instanceDifficultyId and MCB.instanceDifficultyId then
        local diffKey
        local category = ""

        if MCB.instanceType == "raid" then
            category = "raid"
            diffKey = MCB.RAID_DIFFICULTIES[MCB.instanceDifficultyId]
        elseif MCB.instanceType == "party" then
            category = "party"
            diffKey = MCB.DUNGEON_DIFFICULTIES[MCB.instanceDifficultyId]
        else
            return false
        end

        if not diffKey then
            diffKey = "other"
        end

        local settings = MyAddon.db.profile.difficultySettings[category]

        if settings and settings[diffKey] then
            return settings[diffKey][buffSettingName] == true
        end
        return false
    else
        MCB.setInstanceInformation()
    end
    return false
end


local talentsUpdatePending = false
local talentsUpdateAfterCombat = false
function MyAddon:TalentsUpdated()
    --SPELLS_CHANGED fires a lot (and several of these events fire together), so only rebuild once per burst
    if talentsUpdatePending then
        return
    end
    --nothing can be learned or talented mid fight (SPELLS_CHANGED there is spell overrides), so the rebuild waits for PLAYER_REGEN_ENABLED
    if InCombatLockdown() then
        talentsUpdateAfterCombat = true
        return
    end
    talentsUpdatePending = true
    --delay to let talents settle first
    C_Timer.After(.25, function()
        talentsUpdatePending = false
        MCB.CURRENT_SPEC_ID = GetSpecializationInfo(GetSpecialization())
        if MCB.CLASS_STATE.isHunter then
            MCB.setPlayerIsMarksmanWithPet()
        elseif MCB.CLASS_STATE.isDeathKnight then
            MCB.setPlayerIsUnholy()
        elseif MCB.CLASS_STATE.isRogue then
            MCB.setRogueWithDragonTempered()
            MCB.setRogueWithImprovedWoundPoison()
        elseif MCB.CLASS_STATE.isMage then
            MCB.setPlayerIsFrostWithPet()
        elseif MCB.CLASS_STATE.isEvoker then
            MCB.setPlayerIsAugmentation()
        elseif MCB.CLASS_STATE.isWarlock then
            MCB.setWarlockWithSacrifice()
        elseif MCB.CLASS_STATE.isDruid then
            MCB.setPlayerIsBalanceWithForm()
        elseif MCB.CLASS_STATE.isPriest then
            MCB.setPlayerIsShadowWithForm()
        end
        MCB.CheckAllLearned()
        MCB.CheckForMissings()
    end)
end

--a talent or spellbook change that came in during combat
function MCB.runTalentsUpdateAfterCombat()
    if talentsUpdateAfterCombat then
        talentsUpdateAfterCombat = false
        MyAddon:TalentsUpdated()
    end
end

local function onPetEventCheck()
    MCB.CheckForMissings()
end

--one follow-up for a burst of pet events, in case the pet state still wasn't ready at .1s
local petRecheckPending = false
local function onPetEventRecheck()
    petRecheckPending = false
    MCB.CheckForMissings()
end

function MyAddon:PetEventFired(event, unit)
    --UNIT_PET fires for every group member's pet, only ours matters.
    --sacrifice warlocks skip pet reminders, but their pet decides between SUMMON PET and Grimoire of Sacrifice
    if unit == "player" and (MCB.ShouldCheckForPet() or MCB.CLASS_STATE.isSacrificeWarlock) then
        --giving the engine time to set the pet state data correctly
        C_Timer.After(.1, onPetEventCheck)
        if not petRecheckPending then
            petRecheckPending = true
            C_Timer.After(.5, onPetEventRecheck)
        end
    end
end

--a boss pull fires both PLAYER_REGEN_DISABLED and ENCOUNTER_START, one check covers both
local combatCheckPending = false
function MyAddon:CombatEntered()
    if not (MCB.BUFF_IN_FRAME and (MCB.BUFF_IN_FRAME.showInCombat or (MCB.BUFF_IN_FRAME.whitelist and MCB.showBuffsInCombatCheck()))) then
        MCB.hideFrame()
    end
    MCB.cancelReapplyTimer()
    --buffs read before the pull can turn secret now
    MCB.resetAuraCache(MCB.AURA_INFO_CACHE)
    if combatCheckPending then
        return
    end
    combatCheckPending = true
    -- InCombatLockdown() does not get set properly immediately after event is fired
    C_Timer.After(.1, function()
        combatCheckPending = false
        --a buff left up at the pull may be showing REAPPLY, which waits until combat ends
        if MCB.ShouldCheckForPet() or MCB.needsShapeshiftFormCheck() or MCB.doSpellOverlayChecks() or MCB.MISSING_FRAME:IsShown() then
            MCB.CheckForMissings()
        end
    end)
end

function MCB.getZoneSettings(instanceType)
    local settings = MyAddon.db.profile.zoneSettings[instanceType]
    if not settings then
        return MyAddon.db.profile.zoneSettings["none"]
    end
    return settings
end

-- first variable returns whether we can conclude the unit is in the same zone as the player
-- second variable returns whether the map checking worked
function MCB.IsInSameZone(unit)
    local playerMap = C_Map.GetBestMapForUnit("player")
    local unitMap = C_Map.GetBestMapForUnit(unit)
    local isInSameZone = playerMap and unitMap and playerMap == unitMap
    if playerMap == nil and unitMap == nil then
        if UnitIsVisible(unit) then
            return true, true
        end
    end
    return isInSameZone, (playerMap ~= nil or unitMap ~= nil)
end

--true when "hide if item not in inventory" is on and a custom buff clicks an item, so bag changes can matter
function MCB.customBuffsHideWithoutItem()
    if not MyAddon.db.profile.hideCustomIfItemNotInInventory then
        return false
    end
    for _, spellEntry in ipairs(MyAddon.db.profile.customSpellIds or MCB.EMPTY_TABLE) do
        if spellEntry.clickableType == MCB.CLICK_TO_CAST_SPELL_TYPES.ITEM then
            return true
        end
    end
    return false
end

function MCB.BuffsHaveAnEnchant()
    if MyAddon.db.profile.trackOil then return true end
    local buffs = MCB.BUFFS or {}
    for _, buff in ipairs(buffs) do
        if buff.weaponEnchantSlot then
            return true
        end
    end
    return false
end

function MCB.checkIfHealerInGroupInZoneWithoutBuff(cantHaveBuff, auraInfoCache)
    if MCB.IGNORE_BUFF_CHECKING_IMMEDIATELY_ON_SECRET_ISSUES and MCB.FOUND_SECRET_VALUE_ISSUE then
        return false, false
    end
    local shouldShowInCombat = cantHaveBuff.showInCombat or MCB.showBuffsInCombatCheck()
    local canDetectInCombat = cantHaveBuff.spellOverlayCompatible
     if (InCombatLockdown() or IsEncounterInProgress()) and not (shouldShowInCombat and canDetectInCombat) then
        return false, false
    end

    local ignoreRange = MCB.ignoreRangeCheckBasedOnSettings() or cantHaveBuff.ignoreRangeCheck
    local ignoreAllies = (MCB.ignoreAlliesBasedOnSettings() and not cantHaveBuff.overrideIgnoreAllies) or cantHaveBuff.ignoreAllies
    if ignoreAllies then
        -- if we're ignoring allies, this buff won't work so just skip it
        return false, false
    end

    local healerExistsWithoutBuffInMyZone = false
    --we only name the healer when there's one, with multiple healers any of them could get the buff
    local healerCount = 0
    local healerWithoutBuff = nil
    --a healer in sight missing it but out of range, they may walk into its 25 yards without an event
    local outOfRangeHealer = nil
    wipe(MCB.UNITS_TABLE)
    local units = MCB.UNITS_TABLE
    local numMembers = GetNumGroupMembers()
    if IsInRaid() then
        for i = 1, numMembers do table.insert(units, MCB.UNIT_STRINGS.raid[i]) end
    elseif numMembers > 0 then
        for i = 1, numMembers - 1 do table.insert(units, MCB.UNIT_STRINGS.party[i]) end
    end

    local secretValueIssuesOccurred = false
    for _, unit in ipairs(units) do
        --don't do any further checking if we already know there's secret issues
        if MCB.IGNORE_BUFF_CHECKING_IMMEDIATELY_ON_SECRET_ISSUES and auraInfoCache.hasSecretValueIssues and auraInfoCache.hasSecretValueIssues[unit] then
            return false, false
        end
        --we're passing in false to canHaveCompanion since we don't want them to be valid targets even though
        --healer spec companions can actually be buffed
        if not MCB.isPlayerUnit(unit) and MCB.isUnitAValidTarget(unit, cantHaveBuff, false)  then
            if UnitGroupRolesAssigned(unit) == "HEALER" then
                healerCount = healerCount + 1
                local hasOtherPlayersBuff = false
                local foundBuff = false
                local needsNotifying = false
                local auraInfoArray = MCB.getUnitAurasArrayFromCache(unit, auraInfoCache)
                local hasSecretValueIssues = true
                if auraInfoCache.hasSecretValueIssues then
                    hasSecretValueIssues = auraInfoCache.hasSecretValueIssues[unit]
                end
                secretValueIssuesOccurred = secretValueIssuesOccurred or hasSecretValueIssues
                if MCB.IGNORE_BUFF_CHECKING_IMMEDIATELY_ON_SECRET_ISSUES and hasSecretValueIssues then
                    return false, false
                end
                if auraInfoArray then
                    for _, auraInfo in ipairs(auraInfoArray) do
                        if MCB.ISSECRETVALUE_AVAILABLE and not issecretvalue(auraInfo.spellId) and not issecretvalue(auraInfo.sourceUnit) and (auraInfo.spellId == cantHaveBuff.spellId or
                            (cantHaveBuff.extraBuffSpellIds and MCB.auraSpellInExtraSpellIds(auraInfo.spellId, cantHaveBuff.extraBuffSpellIds))) then
                            --found my buff on someone, we're good
                            if auraInfo.mcbFromPlayer then
                                if not cantHaveBuff.ignoreDuration and MCB.doesDurationNeedNotifyingSec(auraInfo.expirationTime) then
                                    needsNotifying = true
                                end
                                foundBuff = true
                                break
                            else
                                -- this is someone else's buff
                                hasOtherPlayersBuff = true
                                break
                            end
                        end
                    end
                end
                if foundBuff then
                    return false, needsNotifying
                end

                -- we found a healer that doesn't have MY buff AND isn't buffed by others that's in range
                if not hasOtherPlayersBuff then
                    if ignoreRange or MCB.passesRangeCheck(unit, cantHaveBuff) then
                        healerExistsWithoutBuffInMyZone = true
                        healerWithoutBuff = healerWithoutBuff or unit
                    elseif not outOfRangeHealer and UnitIsVisible(unit) and MCB.isOutsideShortSpellRange(unit, cantHaveBuff) then
                        outOfRangeHealer = unit
                    end
                end
            end
        end
    end
    if secretValueIssuesOccurred then
        return false, false
    end
    if healerCount ~= 1 then
        healerWithoutBuff = nil
    end
    if not healerExistsWithoutBuffInMyZone and outOfRangeHealer then
        MCB.noteShortRangeRecheck()
    end
    return healerExistsWithoutBuffInMyZone, false, healerWithoutBuff
end

--targetSlot is for oils and stones: the item waits for a weapon, and the secure button puts it on that inventory slot.
--with none of the item in the bags the plain reminder shows instead, a click (or the cast key) would do nothing.
--only called when the reminder would show, BAG_UPDATE_DELAYED rechecks while one is up
function MCB.overrideConsumableBuffWithClickToCast(originalBuff, clicktoCastItemId, targetSlot)
    if clicktoCastItemId and C_Item.GetItemCount(clicktoCastItemId) > 0 then
        local newBuff = CopyTable(originalBuff)
        newBuff.clickableId = clicktoCastItemId
        newBuff.disableClicking = false
        newBuff.clickableType = "item"
        newBuff.useClickableItemForIcon = true
        newBuff.targetSlot = targetSlot
        return newBuff
    end
    return originalBuff
end