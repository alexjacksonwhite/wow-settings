





local DF = DandersFrames







local pairs, ipairs, type = pairs, ipairs, type
local tinsert = table.insert
local tremove = table.remove
local max, min = math.max, math.min
local L = DF.L

















local P = {}
local S = {}
DF.AuraDesigner = DF.AuraDesigner or {}
DF.AuraDesigner._uiState = S
DF.AuraDesigner._priv    = P






local GUI = DF.GUI
local Adapter = DF.AuraDesigner.Adapter



S.selectedSpec = nil





local C_ELEMENT    = DF.GUI.Colors.element
local C_TEXT_DIM   = DF.GUI.Colors.textDim









local OPTS = {}
P.OPTS = OPTS

local function RefreshLocaleStrings()
    OPTS.INDICATOR_TYPES = {
        { key = "icon",       label = L["Icon"],             placed = true  },
        { key = "square",     label = L["Square"],           placed = true  },
        { key = "bar",        label = L["Bar"],              placed = true  },
        { key = "border",     label = L["Border"],           placed = false },
        { key = "healthbar",  label = L["Health Bar Color"], placed = false },
        { key = "background", label = L["Background Color"],  placed = false },
        { key = "nametext",   label = L["Name Text Color"],  placed = false },
        { key = "healthtext", label = L["Health Text Color"], placed = false },



        { key = "sound",      label = L["Sound Alert"],      placed = false },
    }

    OPTS.ANCHOR_OPTIONS = {
        CENTER = L["Center"], TOP = L["Top"], BOTTOM = L["Bottom"], LEFT = L["Left"], RIGHT = L["Right"],
        TOPLEFT = L["Top Left"], TOPRIGHT = L["Top Right"], BOTTOMLEFT = L["Bottom Left"], BOTTOMRIGHT = L["Bottom Right"],
        _order = {"TOPLEFT", "TOP", "TOPRIGHT", "LEFT", "CENTER", "RIGHT", "BOTTOMLEFT", "BOTTOM", "BOTTOMRIGHT"},
    }

    OPTS.GROWTH_OPTIONS = {
        RIGHT = L["Right"], LEFT = L["Left"], UP = L["Up"], DOWN = L["Down"],
        _order = {"RIGHT", "LEFT", "UP", "DOWN"},
    }

    OPTS.BORDER_STYLE_OPTIONS = {
        SOLID = L["Solid Border"], ANIMATED = L["Animated Border"], DASHED = L["Dashed Border"],
        GLOW = L["Glow"], CORNERS = L["Corners Only"],
        _order = {"SOLID", "ANIMATED", "DASHED", "GLOW", "CORNERS"},
    }

    OPTS.HEALTHBAR_MODE_OPTIONS = {
        Replace = L["Replace"], Tint = L["Tint"],
        _order = {"Replace", "Tint"},
    }

    OPTS.BAR_ORIENT_OPTIONS = {
        HORIZONTAL = L["Horizontal"], VERTICAL = L["Vertical"],
        _order = {"HORIZONTAL", "VERTICAL"},
    }


    OPTS.SORT_OPTIONS = {
        DEFAULT = L["Default (Slot Order)"], TIME = L["Time Remaining"], NAME = L["Alphabetical"],
        APPLIED = L["Order Applied"],
        _order = {"DEFAULT", "TIME", "NAME", "APPLIED"},
    }
end

RefreshLocaleStrings()
DF:RegisterLocaleRefresh(RefreshLocaleStrings)





















function P.ResolveEditTarget(target, mode)
    if target then
        return { name = target.getName and target.getName() or nil, db = target.db or {}, target = target }
    end
    mode = mode or "party"
    return {
        mode = mode,
        name = DF.GetModeDesignerPresetName and DF:GetModeDesignerPresetName("aura", mode) or nil,
        db = (DF.GetDB and DF:GetDB(mode)) or DF.PartyDefaults or {},
    }
end

function P.EditTarget()
    return P.ResolveEditTarget(S.editTarget, (GUI and GUI.SelectedMode) or "party")
end



function P.EditTargetEnabled(t)
    t = t or P.EditTarget()
    if t.mode then
        return (DF.IsAuraDesignerEnabledForMode and DF:IsAuraDesignerEnabledForMode(t.mode)) and true or false
    end
    return (DF.IsAuraDesignerEnabledForDB and DF:IsAuraDesignerEnabledForDB(t.db)) and true or false
end

function P.SetEditTargetEnabled(t, on)
    t = t or P.EditTarget()
    if t.mode then
        if DF.SetAuraDesignerEnabledForMode then DF:SetAuraDesignerEnabledForMode(t.mode, on) end
    elseif t.db then
        t.db.auraDesignerEnabled = on and true or false
    end
    if t.target and t.target.onChange then t.target.onChange() end
end

local function GetAuraDesignerDB()






    local adDB
    if S.editTarget then
        local lib = DF.GetAuraDesignerPresets and DF:GetAuraDesignerPresets()
        local name = S.editTarget.getName and S.editTarget.getName()
        adDB = lib and ((name and lib[name]) or lib[DF.DEFAULT_PRESET]) or nil
    elseif DF.GetModeBaseAuraDesigner then
        adDB = DF:GetModeBaseAuraDesigner(P.EditTarget().mode)
    end

    if not S.editTarget then adDB = adDB or (S.db and S.db.auraDesigner) end



    if adDB and (not adDB._specScopedV1 or not adDB._specScopedV2) then
        DF.MigrateAuraDesignerSpecScope(adDB)
    end
    DF.MigrateAuraDesignerInstancesLazy(adDB)
    DF.MigrateAuraDesignerBorderKeysLazy(adDB)
    DF.MigrateAuraDesignerPrioritiesLazy(adDB)




    DF.MigrateAuraDesignerAbsoluteLevelsLazy(adDB)
    DF.MigrateAuraDesignerAbsoluteLevelsV2Lazy(adDB)
    DF.MigrateAuraDesignerDefaultRefreshLazy(adDB)
    DF.MigrateAuraDesignerOrphanAuraKeysLazy(adDB)
    DF.MigrateAuraDesignerIndicatorStrataLazy(adDB)
    return adDB
end
P.GetAuraDesignerDB = GetAuraDesignerDB

local function GetThemeColor()
    return GUI.GetThemeColor()
end
P.GetThemeColor = GetThemeColor

local function ApplyBackdrop(frame, bgColor, borderColor)



    if not frame.dfAD_backdropApplied then
        DF.GUI:CreateElementBackdrop(frame)
        frame.dfAD_backdropApplied = true
    end

    if bgColor then
        local r, g, b = bgColor.r, bgColor.g, bgColor.b
        local a = bgColor.a or 1
        if frame.dfAD_bgR ~= r or frame.dfAD_bgG ~= g or frame.dfAD_bgB ~= b or frame.dfAD_bgA ~= a then
            frame:SetBackdropColor(r, g, b, a)
            frame.dfAD_bgR, frame.dfAD_bgG, frame.dfAD_bgB, frame.dfAD_bgA = r, g, b, a
        end
    end

    if borderColor then
        local r, g, b = borderColor.r, borderColor.g, borderColor.b
        local a = borderColor.a or 1
        if frame.dfAD_borderR ~= r or frame.dfAD_borderG ~= g or frame.dfAD_borderB ~= b or frame.dfAD_borderA ~= a then
            frame:SetBackdropBorderColor(r, g, b, a)
            frame.dfAD_borderR, frame.dfAD_borderG, frame.dfAD_borderB, frame.dfAD_borderA = r, g, b, a
        end
    end
end
P.ApplyBackdrop = ApplyBackdrop
















function DF.IsPIHelperAvailable()
    local _, class = UnitClass("player")
    return class == "PRIEST"
end



















local function CreateCardShell(parent, opts)
    local card = CreateFrame("Frame", nil, parent)
    card:SetPoint("TOPLEFT", 8, opts.yPos)
    card:SetPoint("RIGHT", parent, "RIGHT", -8, 0)

    local header = CreateFrame("Button", nil, card)
    header:SetPoint("TOPLEFT", 0, 0)
    header:SetPoint("TOPRIGHT", 0, 0)

    local chrome = GUI:CreateCardChrome(card, header, { expanded = opts.expanded })
    card.dfChrome = chrome
    return card, header, chrome.chevron, chrome
end
P.CreateCardShell = CreateCardShell



P.CardHeaderHeight = function() return GUI.SectionCard.header end
P.CardGap = function() return GUI.SectionCard.gap end





local function CreateCardBody(card, header)
    local inset = GUI.SectionCard.pad - 8
    local body = CreateFrame("Frame", nil, card, "BackdropTemplate")
    body:SetPoint("TOPLEFT", header, "BOTTOMLEFT", inset, 0)
    body:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", -inset, 0)
    if card.dfChrome then card.dfChrome:SetExpanded(true, body) end
    return body
end
P.CreateCardBody = CreateCardBody



















local function CreateCardStack(parent, topY)
    local stack = { cards = {} }

    function stack:Add(card)
        tinsert(self.cards, card)
    end

    function stack:Reflow()
        local y = topY
        for _, card in ipairs(self.cards) do
            card:ClearAllPoints()
            card:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, y)
            card:SetPoint("RIGHT", parent, "RIGHT", -8, 0)
            y = y - card:GetHeight() - P.CardGap()
        end
        parent:SetHeight(max(-y + 20, 200))


        if S.tabScrollFrame then
            local sf = S.tabScrollFrame
            sf:SetVerticalScroll(min(sf:GetVerticalScroll(), sf:GetVerticalScrollRange()))
        end
    end

    return stack
end
P.CreateCardStack = CreateCardStack









local function ShowBuffCoexistPopup(onConfirm, onCancel)
    if not S.buffCoexistPopup then
        local f = CreateFrame("Frame", "DFADBuffPopup", UIParent, "BackdropTemplate")

        if GUI.RegisterScaledSurface then GUI:RegisterScaledSurface(f) end
        f:SetSize(420, 130)
        f:SetPoint("CENTER")
        f:SetFrameStrata("FULLSCREEN_DIALOG")
        f:SetFrameLevel(250)
        f:EnableMouse(true)
        local tc = GetThemeColor()
        ApplyBackdrop(f, {r = 0.10, g = 0.10, b = 0.10, a = 0.98}, {r = tc.r, g = tc.g, b = tc.b, a = 1})


        local stripe = f:CreateTexture(nil, "OVERLAY")
        stripe:SetColorTexture(tc.r, tc.g, tc.b, 0.8)
        stripe:SetHeight(2)
        stripe:SetPoint("TOPLEFT", 1, -1)
        stripe:SetPoint("TOPRIGHT", -1, -1)
        f._stripe = stripe

        local title = f:CreateFontString(nil, "OVERLAY", "DFFontNormal")
        title:SetPoint("TOP", 0, -12)
        title:SetText(L["Aura Designer"])
        title:SetTextColor(tc.r, tc.g, tc.b)
        f._title = title

        local desc = f:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        desc:SetPoint("TOP", title, "BOTTOM", 0, -6)
        desc:SetWidth(390)
        desc:SetText(L["Would you like to keep standard buff icons alongside\nAura Designer, or let it fully replace them?"])
        desc:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        desc:SetJustifyH("CENTER")

        local function MakeButton(parent, text, xOff)
            local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
            btn:SetPoint("BOTTOM", parent, "BOTTOM", xOff, 14)
            DF.GUI:StyleButton(btn, { width = 170, height = 28, text = text })
            btn.text = btn.Text
            return btn
        end

        f.keepBtn = MakeButton(f, L["Keep Buffs"], -95)
        f.replaceBtn = MakeButton(f, L["Replace Buffs"], 95)




        f:SetScript("OnKeyDown", function(self, key)
            if key == "ESCAPE" then
                if not InCombatLockdown() then self:SetPropagateKeyboardInput(false) end
                self:Hide()
                if self._onCancel then self._onCancel() end
            else
                if not InCombatLockdown() then self:SetPropagateKeyboardInput(true) end
            end
        end)

        S.buffCoexistPopup = f
    end

    local f = S.buffCoexistPopup
    f._onCancel = onCancel











    local tc = GetThemeColor()
    ApplyBackdrop(f, nil, {r = tc.r, g = tc.g, b = tc.b, a = 1})
    if f._stripe then f._stripe:SetColorTexture(tc.r, tc.g, tc.b, 0.8) end
    if f._title then f._title:SetTextColor(tc.r, tc.g, tc.b) end

    f.keepBtn:SetScript("OnClick", function()
        f:Hide()
        if onConfirm then onConfirm(true) end
    end)
    f.replaceBtn:SetScript("OnClick", function()
        f:Hide()
        if onConfirm then onConfirm(false) end
    end)

    f:Show()
end
P.ShowBuffCoexistPopup = ShowBuffCoexistPopup


local function ResolveSpec()
    local adDB = GetAuraDesignerDB()
    if adDB.spec == "auto" then
        return Adapter:GetPlayerSpec()
    end
    return adDB.spec
end
P.ResolveSpec = ResolveSpec


local sanitizedSpecAuras = {}



local function GetSpecAuras(spec)
    local adDB = GetAuraDesignerDB()
    if not adDB then return {} end
    if not adDB.auras then adDB.auras = {} end
    spec = spec or ResolveSpec()
    if not spec then return {} end
    if not adDB.auras[spec] then adDB.auras[spec] = {} end
    local specAuras = adDB.auras[spec]

    if not sanitizedSpecAuras[specAuras] then
        local toRemove
        for k, v in pairs(specAuras) do
            if type(v) ~= "table" then
                if not toRemove then toRemove = {} end
                toRemove[#toRemove + 1] = k
            end
        end
        if toRemove then
            for _, k in ipairs(toRemove) do
                specAuras[k] = nil
            end
            if DF:DebugActive("AD") then
                DF:DebugWarn("AD", "Cleaned %d corrupted entries from spec auras table", #toRemove)
            end
        end
        sanitizedSpecAuras[specAuras] = true
    end
    return specAuras
end
P.GetSpecAuras = GetSpecAuras











local function GetOtherAuras()
    local adDB = GetAuraDesignerDB()
    if not adDB then return {} end
    if not adDB.otherAuras then adDB.otherAuras = {} end
    local otherAuras = adDB.otherAuras


    if not sanitizedSpecAuras[otherAuras] then
        local toRemove
        for k, v in pairs(otherAuras) do
            if type(v) ~= "table" then
                if not toRemove then toRemove = {} end
                toRemove[#toRemove + 1] = k
            end
        end
        if toRemove then
            for _, k in ipairs(toRemove) do
                otherAuras[k] = nil
            end
            if DF:DebugActive("AD") then
                DF:DebugWarn("AD", "Cleaned %d corrupted entries from other auras table", #toRemove)
            end
        end
        sanitizedSpecAuras[otherAuras] = true
    end
    return otherAuras
end
P.GetOtherAuras = GetOtherAuras











local function GetDebuffGroups()
    local adDB = GetAuraDesignerDB()
    if not adDB then return {} end
    if not adDB.debuffGroups then adDB.debuffGroups = {} end
    local groups = adDB.debuffGroups


    if not sanitizedSpecAuras[groups] then
        for i = #groups, 1, -1 do
            if type(groups[i]) ~= "table" then
                tremove(groups, i)
                DF:DebugWarn("AD", "Removed corrupted debuff group entry at index %d", i)
            end
        end
        sanitizedSpecAuras[groups] = true
    end
    return groups
end



















local function NextGroupName(groups, prefix)
    local highest = 0
    for _, g in ipairs(groups or {}) do
        local n = tonumber(tostring((g and g.name) or ""):match("^" .. prefix .. " (%d+)$"))
        if n and n > highest then highest = n end
    end
    return prefix .. " " .. (highest + 1)
end
P.NextGroupName = NextGroupName





local function CreateDebuffGroup(name)
    local adDB = GetAuraDesignerDB()
    if not adDB then return nil end
    local groups = GetDebuffGroups()
    if not adDB.nextDebuffGroupID then adDB.nextDebuffGroupID = 1 end
    local id = adDB.nextDebuffGroupID
    adDB.nextDebuffGroupID = id + 1
    local group = {
        id = id,
        name = name or NextGroupName(groups, "Debuff Group"),
        anchor = "TOPLEFT",
        offsetX = 0,
        offsetY = 0,
        growDirection = "RIGHT_DOWN",
        iconsPerRow = 4,
        spacing = 2,
        iconSize = 24,
        maxIcons = 4,
        selection = {
            boss = true, role = true, priority = false, crowdControl = false,
            raid = false, dispellable = false, dispellableMode = "PLAYER",
            hideLong = false, hideLongMinutes = 5, keepImportant = true,
        },
    }
    tinsert(groups, group)
    return group
end
P.CreateDebuffGroup = CreateDebuffGroup


local function GetSpecLayoutGroups(spec)
    local adDB = GetAuraDesignerDB()
    if not adDB then return {} end
    if not adDB.layoutGroups then adDB.layoutGroups = {} end
    spec = spec or ResolveSpec()
    if not spec then return {} end
    if not adDB.layoutGroups[spec] then adDB.layoutGroups[spec] = {} end
    return adDB.layoutGroups[spec]
end
P.GetSpecLayoutGroups = GetSpecLayoutGroups










S.activeBuffTab = "my"










local function IsPIHelperTab()
    return S.activeBuffTab == "pihelper"
end
P.IsPIHelperTab = IsPIHelperTab







local function IsOtherTab()
    return S.activeBuffTab == "other" or S.activeBuffTab == "pihelper"
end
P.IsOtherTab = IsOtherTab









local function ShowsOthersOnly()
    return IsOtherTab() and not IsPIHelperTab()
end
P.ShowsOthersOnly = ShowsOthersOnly




local function IsDebuffTab()
    return S.activeBuffTab == "debuffs"
end
P.IsDebuffTab = IsDebuffTab




local EMPTY_POOL = {}
P.EMPTY_POOL = EMPTY_POOL



local function CurrentAuraPool(spec)








    if S.activeBuffTab == "pihelper" then
        return (S.PIH_PreviewPool and S.PIH_PreviewPool()) or EMPTY_POOL
    end
    if S.activeBuffTab == "other" then
        local adDB = GetAuraDesignerDB()
        if adDB and adDB.otherAuras then return GetOtherAuras() end
        return EMPTY_POOL
    end



    if S.activeBuffTab == "debuffs" then return EMPTY_POOL end
    return GetSpecAuras(spec)
end
P.CurrentAuraPool = CurrentAuraPool










P.RefuseNoSpecWrite = function(quiet)
    if IsOtherTab() then return false end
    if ResolveSpec() then return false end
    if not quiet then
        local now = GetTime and GetTime() or 0
        if P.noSpecSaidAt ~= now then
            P.noSpecSaidAt = now
            DF:Say(L["No trackable spells found for this spec.\n\nYou can select a different spec using the dropdown above."])
        end
    end
    DF:DebugWarn("AD", "Refused a My Buffs write: no spec resolved")
    return true
end



local function CurrentAuraPoolWrite()




    if S.activeBuffTab == "other" or S.activeBuffTab == "pihelper" then return GetOtherAuras() end



    if P.RefuseNoSpecWrite() then return {} end
    return GetSpecAuras()
end









local function PoolKeyPrefix()
    return IsOtherTab() and "other:" or ""
end
P.PoolKeyPrefix = PoolKeyPrefix





local function DebuffGroupsRead()
    local adDB = GetAuraDesignerDB()
    if adDB and adDB.debuffGroups then return GetDebuffGroups() end
    return EMPTY_POOL
end
P.DebuffGroupsRead = DebuffGroupsRead














local function GetOtherLayoutGroups(create)
    local adDB = GetAuraDesignerDB()
    if not adDB then return EMPTY_POOL end
    if not adDB.otherLayoutGroups then
        if not create then return EMPTY_POOL end
        adDB.otherLayoutGroups = {}
    end
    local groups = adDB.otherLayoutGroups

    if not sanitizedSpecAuras[groups] then
        for i = #groups, 1, -1 do
            if type(groups[i]) ~= "table" then
                tremove(groups, i)
                DF:DebugWarn("AD", "Removed corrupted other layout group entry at index %d", i)
            end
        end
        sanitizedSpecAuras[groups] = true
    end
    return groups
end
P.GetOtherLayoutGroups = GetOtherLayoutGroups





local function CurrentLayoutGroups()





    if IsOtherTab() then return GetOtherLayoutGroups(false) end
    return GetSpecLayoutGroups()
end
P.CurrentLayoutGroups = CurrentLayoutGroups














local function VisibleLayoutGroups()
    local want = IsPIHelperTab()
    local out = {}
    for _, g in ipairs(CurrentLayoutGroups()) do
        local mine = (type(g) == "table" and g.pihSignal) and true or false
        if mine == want then out[#out + 1] = g end
    end
    return out
end
P.VisibleLayoutGroups = VisibleLayoutGroups



local function OtherPoolDisplayName(auraName)
    local id = type(auraName) == "string" and auraName:match("^#(%d+)$")
    if id then
        local live = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(tonumber(id))
        return live or auraName
    end
    local R = DF.FilterRegistry
    local rec = R and R.GetSpellByName and R:GetSpellByName(auraName)
    if rec then
        local display = R:GetSpellDisplay(rec)
        if display then return display end
    end
    return auraName
end
P.OtherPoolDisplayName = OtherPoolDisplayName














local FRAME_LEVEL_TYPE_KEYS = { "border", "healthbar", "background", "nametext", "healthtext", "sound" }
P.FRAME_LEVEL_TYPE_KEYS = FRAME_LEVEL_TYPE_KEYS

local function AuraHoldsNoEffects(auraCfg)
    if type(auraCfg) ~= "table" then return true end
    if auraCfg.indicators and #auraCfg.indicators > 0 then return false end
    for _, typeKey in ipairs(FRAME_LEVEL_TYPE_KEYS) do
        if auraCfg[typeKey] ~= nil then return false end
    end
    return true
end
P.AuraHoldsNoEffects = AuraHoldsNoEffects

local function PoolTrackedIDs(adDB, which)
    local out = {}
    if type(adDB) ~= "table" then return out end
    local function addIDs(spec, auraName)



        local f = DF:BuildADIdentityFilters(spec, auraName)
        local map = f and f.includeSpellIDs
        if map then
            for id in pairs(map) do out[id] = true end
        end
    end








    if which == "my" then
        if type(adDB.auras) == "table" then
            for specKey, specAuras in pairs(adDB.auras) do
                if type(specAuras) == "table" then
                    for auraName, cfg in pairs(specAuras) do
                        if not AuraHoldsNoEffects(cfg) then addIDs(specKey, auraName) end
                    end
                end
            end
        end
    else
        if type(adDB.otherAuras) == "table" then
            for auraName, cfg in pairs(adDB.otherAuras) do
                if not AuraHoldsNoEffects(cfg) then addIDs(nil, auraName) end
            end
        end
    end
    return out
end



local function CrossPoolTrackedIDs()
    return PoolTrackedIDs(GetAuraDesignerDB(), IsOtherTab() and "my" or "other")
end
P.CrossPoolTrackedIDs = CrossPoolTrackedIDs




local function EnsureAuraConfig(auraName, pool)
    local auras = pool or CurrentAuraPoolWrite()
    if not auras[auraName] then
        auras[auraName] = {
            priority = 5,
        }
    end
    return auras[auraName]
end
P.EnsureAuraConfig = EnsureAuraConfig


local function EnsureTypeConfig(auraName, typeKey, pool)
    local auraCfg = EnsureAuraConfig(auraName, pool)
    if not auraCfg[typeKey] then

        local adDB = GetAuraDesignerDB()
        local gd = adDB and adDB.defaults or {}


        if typeKey == "icon" then
            auraCfg[typeKey] = {

                anchor = "TOPLEFT", offsetX = 0, offsetY = 0,

                size = gd.iconSize or 24, scale = gd.iconScale or 1.0, alpha = 1.0,










                ShowBorder = (gd.iconBorderEnabled ~= false), BorderSize = gd.iconBorderThickness or 1, BorderInset = 0,
                hideSwipe = false,

                showDuration = gd.showDuration ~= false,
                durationFont = gd.durationFont or "DF Roboto SemiBold",
                durationScale = gd.durationScale or 1.0,
                durationOutline = gd.durationOutline or "SHADOW;OUTLINE",
                durationAnchor = "CENTER", durationX = 0, durationY = 0,
                durationColorByTime = true,

                showStacks = gd.showStacks ~= false,
                stackFont = gd.stackFont or "DF Roboto SemiBold",
                stackScale = gd.stackScale or 1.0,
                stackOutline = gd.stackOutline or "SHADOW;OUTLINE",
                stackAnchor = "BOTTOMRIGHT",
                stackX = 2, stackY = -2,
                }
        elseif typeKey == "square" then
            auraCfg[typeKey] = {

                anchor = "TOPLEFT", offsetX = 0, offsetY = 0,

                size = gd.iconSize or 24, scale = gd.iconScale or 1.0, alpha = 1.0,
                color = {r = 1, g = 1, b = 1, a = 1},

                ShowBorder = true, BorderSize = 1, BorderInset = 0,
                hideSwipe = false,

                showDuration = gd.showDuration ~= false,
                durationFont = gd.durationFont or "DF Roboto SemiBold",
                durationScale = gd.durationScale or 1.0,
                durationOutline = gd.durationOutline or "SHADOW;OUTLINE",
                durationAnchor = "CENTER", durationX = 0, durationY = 0,
                durationColorByTime = true,

                showStacks = gd.showStacks ~= false,
                stackFont = gd.stackFont or "DF Roboto SemiBold",
                stackScale = gd.stackScale or 1.0,
                stackOutline = gd.stackOutline or "SHADOW;OUTLINE",
                stackAnchor = "BOTTOMRIGHT",
                stackX = 2, stackY = -2,
                }
        elseif typeKey == "bar" then
            auraCfg[typeKey] = {

                anchor = "BOTTOM", offsetX = 0, offsetY = 0,

                orientation = "HORIZONTAL", width = 60, height = 6,
                matchFrameWidth = true, matchFrameHeight = false,
                matchInset = 0,




                texture = "Interface\\AddOns\\DandersFrames\\Media\\DF_Minimalist",
                fillColor = {r = 1, g = 1, b = 1, a = 1},
                bgColor = {r = 0, g = 0, b = 0, a = 0.5},

                ShowBorder = true, BorderSize = 1, BorderInset = 0,
                BorderColor = {r = 0, g = 0, b = 0, a = 1},

                alpha = 1.0,

                barColorByTime = false,

                showDuration = true,
                durationFont = gd.durationFont or "DF Roboto SemiBold",
                durationScale = gd.durationScale or 1.0,
                durationOutline = gd.durationOutline or "SHADOW;OUTLINE",
                durationAnchor = "CENTER", durationX = 0, durationY = 0,
                durationColorByTime = true,
            }
        elseif typeKey == "border" then
            auraCfg[typeKey] = {


                ShowBorder = true, BorderStyle = "SOLID", BorderSize = 2, BorderInset = 0,
                BorderColor = {r = 1, g = 1, b = 1, a = 1},
                drawAboveFrameBorder = true,
                showWhenMissing = false,
                pandemicColorEnabled = false,
                pandemicColor = {r = 1, g = 0.5, b = 0, a = 1},
            }
        elseif typeKey == "healthbar" then
            auraCfg[typeKey] = {
                mode = "Replace", color = {r = 1, g = 1, b = 1, a = 1}, blend = 0.5,
                tintWholeBar = false,
                showWhenMissing = false,


                pandemicColorEnabled = false,
                pandemicColor = {r = 1, g = 0.5, b = 0, a = 1},
            }
        elseif typeKey == "background" then
            auraCfg[typeKey] = {
                mode = "Tint", color = {r = 1, g = 1, b = 1, a = 1}, blend = 0.5,
                showWhenMissing = false,
                pandemicColorEnabled = false,
                pandemicColor = {r = 1, g = 0.5, b = 0, a = 1},
            }
        elseif typeKey == "nametext" then
            auraCfg[typeKey] = {
                color = {r = 1, g = 1, b = 1, a = 1},
                showWhenMissing = false,
            }
        elseif typeKey == "healthtext" then
            auraCfg[typeKey] = {
                color = {r = 1, g = 1, b = 1, a = 1},
                showWhenMissing = false,
            }
        elseif typeKey == "sound" then
            auraCfg[typeKey] = {
                enabled = false,
                soundFile = nil,
                soundLSMKey = nil,
                volume = 0.8,





                appliedEnabled = true,
                dropped     = { enabled = false, soundLSMKey = nil, soundFile = nil },
                stackGained = { enabled = false, soundLSMKey = nil, soundFile = nil },
            }
        end
    end
    return auraCfg[typeKey]
end
P.EnsureTypeConfig = EnsureTypeConfig


local TYPE_DEFAULTS = {
    icon = {
        anchor = "TOPLEFT", offsetX = 0, offsetY = 0,
        size = 24, scale = 1.0, alpha = 1.0,







        ShowBorder = true, BorderSize = 1, BorderInset = 0,
        BorderColor             = {r = 0, g = 0, b = 0, a = 0.8},
        BorderStyle             = "SOLID",
        BorderBlendMode         = "BLEND",
        BorderOffsetX           = 0,
        BorderOffsetY           = 0,
        BorderGradientStartColor = {r = 0,    g = 0,    b = 0,    a = 1},
        BorderGradientEndColor   = {r = 0.5,  g = 0.5,  b = 0.5,  a = 1},
        BorderGradientDirection  = "HORIZONTAL",
        BorderShadowEnabled      = false,
        BorderShadowColor        = {r = 0, g = 0, b = 0, a = 0.8},
        BorderShadowSize         = 1,
        BorderShadowOffsetX      = 1,
        BorderShadowOffsetY      = -1,






        BorderAnimationType         = "NONE",
        BorderAnimationColor        = {r = 0.95, g = 0.95, b = 0.32, a = 1},





        BorderAnimationFrequency    = 1,
        BorderAnimationParticles    = 8,
        BorderAnimationLength       = 8,
        BorderAnimationThickness    = 3,
        BorderAnimationScale        = 1,
        BorderAnimationInset        = 0,
        BorderAnimationOffsetX      = 0,
        BorderAnimationOffsetY      = 0,
        BorderAnimationMask         = false,
        BorderAnimationSidesAxis    = "HORIZONTAL",
        BorderAnimationCornerLength = 10,
        hideSwipe = false, hideIcon = false,
        showDuration = true, durationFormat = "NUMBER", durationFont = "DF Roboto SemiBold",
        durationScale = 1.2, durationOutline = "SHADOW;OUTLINE",
        durationAnchor = "CENTER", durationX = 0, durationY = 0,
        durationColorByTime = true,
        durationColor = {r = 1, g = 1, b = 1, a = 1},
        durationHideAboveEnabled = false, durationHideAboveThreshold = 10,
        durationHideOnPermanent = true,
        expiryAlertEnabled = false, expiryAlertMode = "BORDER", expiryAlertThreshold = 5, expiryAlertThresholdPercent = 30, expiryAlertThresholdUnit = "SECONDS",
        expiryAlertText = "", expiryAlertGlyph = "WARNING",
        expiryAlertAnchor = "TOP", expiryAlertOffsetX = 0, expiryAlertOffsetY = 0,
        expiryAlertSize = 14,

        expiryAlertBorderMatchIcon = true, expiryAlertBorderInset = 0,
        expiryAlertBorderColorMode = "STATIC", expiryAlertBorderThickness = "MEDIUM",
        expiryAlertBorderAlpha = 1,
        expiryAlertBorderColor = {r = 1, g = 0.2, b = 0.2, a = 1},



        pandemicEnabled = false, pandemicMode = "BORDER",
        pandemicFlash = false, pandemicFlashSpeed = 1,
        pandemicTintColor = {r = 0.2, g = 1, b = 0.2, a = 1},
        pandemicTintAlpha = 0.4, pandemicTintInset = 0,


        pandemicShowBorder = true, pandemicBorderStyle = "SOLID",
        pandemicBorderSize = 2, pandemicBorderInset = 0,
        pandemicBorderOffsetX = 0, pandemicBorderOffsetY = 0,
        pandemicBorderColor = {r = 0.2, g = 1, b = 0.2, a = 1},
        pandemicBorderBlendMode = "BLEND",
        pandemicBorderTexture = "Interface\\AddOns\\DandersFrames\\Media\\DF_Minimalist",
        pandemicBorderGradientStartColor = {r = 0, g = 0, b = 0, a = 1},
        pandemicBorderGradientEndColor = {r = 0.5, g = 0.5, b = 0.5, a = 1},
        pandemicBorderGradientDirection = "HORIZONTAL",
        pandemicBorderShadowEnabled = false,
        pandemicBorderShadowColor = {r = 0, g = 0, b = 0, a = 0.8},
        pandemicBorderShadowSize = 1,
        pandemicBorderShadowOffsetX = 1,
        pandemicBorderShadowOffsetY = -1,
        showStacks = true,
        stackFont = "DF Roboto SemiBold", stackScale = 1.0,
        stackOutline = "SHADOW;OUTLINE", stackAnchor = "BOTTOMRIGHT",
        stackX = 2, stackY = -2,
        stackColor = {r = 1, g = 1, b = 1, a = 1},















        durationBarEnabled = false, durationBarPosition = "BOTTOM",
        durationBarHeight = 4, durationBarGap = 1, durationBarColorMode = "STATIC",
        durationBarTexture = "Interface\\AddOns\\DandersFrames\\Media\\DF_Minimalist",
        durationBarColor = {r = 0.2, g = 0.9, b = 0.3, a = 1},
        durationBarBGColor = {r = 0, g = 0, b = 0, a = 0.8},
        durationBarReverseFill = false,
        frameLevel = 40, frameStrata = "INHERIT",
        showWhenMissing = false, missingDesaturate = false,
    },
    square = {
        anchor = "TOPLEFT", offsetX = 0, offsetY = 0,
        size = 24, scale = 1.0, alpha = 1.0,
        color = {r = 1, g = 1, b = 1, a = 1},





        ShowBorder = true, BorderSize = 1, BorderInset = 0,
        BorderColor             = {r = 0, g = 0, b = 0, a = 1},
        BorderStyle             = "SOLID",
        BorderBlendMode         = "BLEND",
        BorderOffsetX           = 0,
        BorderOffsetY           = 0,
        BorderGradientStartColor = {r = 0,    g = 0,    b = 0,    a = 1},
        BorderGradientEndColor   = {r = 0.5,  g = 0.5,  b = 0.5,  a = 1},
        BorderGradientDirection  = "HORIZONTAL",
        BorderShadowEnabled      = false,
        BorderShadowColor        = {r = 0, g = 0, b = 0, a = 0.8},
        BorderShadowSize         = 1,
        BorderShadowOffsetX      = 1,
        BorderShadowOffsetY      = -1,
        BorderAnimationType         = "NONE",
        BorderAnimationColor        = {r = 0.95, g = 0.95, b = 0.32, a = 1},
        BorderAnimationFrequency    = 1,
        BorderAnimationParticles    = 8,
        BorderAnimationLength       = 8,
        BorderAnimationThickness    = 3,
        BorderAnimationScale        = 1,
        BorderAnimationInset        = 0,
        BorderAnimationOffsetX      = 0,
        BorderAnimationOffsetY      = 0,
        BorderAnimationMask         = false,
        BorderAnimationSidesAxis    = "HORIZONTAL",
        BorderAnimationCornerLength = 10,
        hideSwipe = false, hideIcon = false,
        showDuration = true, durationFormat = "NUMBER", durationFont = "DF Roboto SemiBold",
        durationScale = 1.2, durationOutline = "SHADOW;OUTLINE",
        durationAnchor = "CENTER", durationX = 0, durationY = 0,
        durationColorByTime = true,
        durationColor = {r = 1, g = 1, b = 1, a = 1},
        durationHideAboveEnabled = false, durationHideAboveThreshold = 10,
        durationHideOnPermanent = true,
        expiryAlertEnabled = false, expiryAlertMode = "BORDER", expiryAlertThreshold = 5, expiryAlertThresholdPercent = 30, expiryAlertThresholdUnit = "SECONDS",
        expiryAlertText = "", expiryAlertGlyph = "WARNING",
        expiryAlertAnchor = "TOP", expiryAlertOffsetX = 0, expiryAlertOffsetY = 0,
        expiryAlertSize = 14,

        expiryAlertBorderMatchIcon = true, expiryAlertBorderInset = 0,
        expiryAlertBorderColorMode = "STATIC", expiryAlertBorderThickness = "MEDIUM",
        expiryAlertBorderAlpha = 1,
        expiryAlertBorderColor = {r = 1, g = 0.2, b = 0.2, a = 1},



        pandemicEnabled = false, pandemicMode = "BORDER",
        pandemicFlash = false, pandemicFlashSpeed = 1,
        pandemicTintColor = {r = 0.2, g = 1, b = 0.2, a = 1},
        pandemicTintAlpha = 0.4, pandemicTintInset = 0,


        pandemicShowBorder = true, pandemicBorderStyle = "SOLID",
        pandemicBorderSize = 2, pandemicBorderInset = 0,
        pandemicBorderOffsetX = 0, pandemicBorderOffsetY = 0,
        pandemicBorderColor = {r = 0.2, g = 1, b = 0.2, a = 1},
        pandemicBorderBlendMode = "BLEND",
        pandemicBorderTexture = "Interface\\AddOns\\DandersFrames\\Media\\DF_Minimalist",
        pandemicBorderGradientStartColor = {r = 0, g = 0, b = 0, a = 1},
        pandemicBorderGradientEndColor = {r = 0.5, g = 0.5, b = 0.5, a = 1},
        pandemicBorderGradientDirection = "HORIZONTAL",
        pandemicBorderShadowEnabled = false,
        pandemicBorderShadowColor = {r = 0, g = 0, b = 0, a = 0.8},
        pandemicBorderShadowSize = 1,
        pandemicBorderShadowOffsetX = 1,
        pandemicBorderShadowOffsetY = -1,
        showStacks = true,
        stackFont = "DF Roboto SemiBold", stackScale = 1.0,
        stackOutline = "SHADOW;OUTLINE", stackAnchor = "BOTTOMRIGHT",
        stackX = 2, stackY = -2,
        stackColor = {r = 1, g = 1, b = 1, a = 1},



        durationBarEnabled = false, durationBarPosition = "BOTTOM",
        durationBarHeight = 4, durationBarGap = 1, durationBarColorMode = "STATIC",
        durationBarTexture = "Interface\\AddOns\\DandersFrames\\Media\\DF_Minimalist",
        durationBarColor = {r = 0.2, g = 0.9, b = 0.3, a = 1},
        durationBarBGColor = {r = 0, g = 0, b = 0, a = 0.8},
        durationBarReverseFill = false,
        frameLevel = 40, frameStrata = "INHERIT",
        showWhenMissing = false,
    },
    bar = {
        anchor = "BOTTOM", offsetX = 0, offsetY = 0,
        orientation = "HORIZONTAL", width = 60, height = 6,
        matchFrameWidth = true, matchFrameHeight = false,
        matchInset = 0,
        barColorMode = "STATIC",

        texture = "Interface\\AddOns\\DandersFrames\\Media\\DF_Minimalist",
        fillColor = {r = 1, g = 1, b = 1, a = 1},
        bgColor = {r = 0, g = 0, b = 0, a = 0.5},




        ShowBorder = true, BorderSize = 1, BorderInset = 0,
        BorderColor             = {r = 0, g = 0, b = 0, a = 1},
        BorderStyle             = "SOLID",
        BorderBlendMode         = "BLEND",
        BorderGradientStartColor = {r = 0,    g = 0,    b = 0,    a = 1},
        BorderGradientEndColor   = {r = 0.5,  g = 0.5,  b = 0.5,  a = 1},
        BorderGradientDirection  = "HORIZONTAL",
        BorderShadowEnabled      = false,
        BorderShadowColor        = {r = 0, g = 0, b = 0, a = 0.8},
        BorderShadowSize         = 1,
        BorderShadowOffsetX      = 1,
        BorderShadowOffsetY      = -1,
        BorderAnimationType         = "NONE",
        BorderAnimationColor        = {r = 0.95, g = 0.95, b = 0.32, a = 1},
        BorderAnimationFrequency    = 1,
        BorderAnimationParticles    = 8,
        BorderAnimationLength       = 8,
        BorderAnimationThickness    = 3,
        BorderAnimationScale        = 1,
        BorderAnimationInset        = 0,
        BorderAnimationOffsetX      = 0,
        BorderAnimationOffsetY      = 0,
        BorderAnimationMask         = false,
        BorderAnimationSidesAxis    = "HORIZONTAL",
        BorderAnimationCornerLength = 10,
        alpha = 1.0,
        barColorByTime = false,








        showDuration = false, durationFormat = "NUMBER", durationFont = "DF Roboto SemiBold",
        durationScale = 1.2, durationOutline = "SHADOW;OUTLINE",
        durationAnchor = "CENTER", durationX = 0, durationY = 0,
        durationColorByTime = true,
        durationHideAboveEnabled = false, durationHideAboveThreshold = 10,
        durationHideOnPermanent = true,


        expiryAlertEnabled = false, expiryAlertMode = "GLYPH", expiryAlertThreshold = 5, expiryAlertThresholdPercent = 30, expiryAlertThresholdUnit = "SECONDS",
        expiryAlertText = "", expiryAlertGlyph = "WARNING",
        expiryAlertAnchor = "TOP", expiryAlertOffsetX = 0, expiryAlertOffsetY = 0,
        expiryAlertSize = 14,



        pandemicEnabled = false, pandemicMode = "BORDER",
        pandemicFlash = false, pandemicFlashSpeed = 1,
        pandemicTintColor = {r = 0.2, g = 1, b = 0.2, a = 1},
        pandemicTintAlpha = 0.4, pandemicTintInset = 0,


        pandemicShowBorder = true, pandemicBorderStyle = "SOLID",
        pandemicBorderSize = 2, pandemicBorderInset = 0,
        pandemicBorderOffsetX = 0, pandemicBorderOffsetY = 0,
        pandemicBorderColor = {r = 0.2, g = 1, b = 0.2, a = 1},
        pandemicBorderBlendMode = "BLEND",
        pandemicBorderTexture = "Interface\\AddOns\\DandersFrames\\Media\\DF_Minimalist",
        pandemicBorderGradientStartColor = {r = 0, g = 0, b = 0, a = 1},
        pandemicBorderGradientEndColor = {r = 0.5, g = 0.5, b = 0.5, a = 1},
        pandemicBorderGradientDirection = "HORIZONTAL",
        pandemicBorderShadowEnabled = false,
        pandemicBorderShadowColor = {r = 0, g = 0, b = 0, a = 0.8},
        pandemicBorderShadowSize = 1,
        pandemicBorderShadowOffsetX = 1,
        pandemicBorderShadowOffsetY = -1,
        frameLevel = 40, frameStrata = "INHERIT",
    },






    border = {
        ShowBorder = true, BorderSize = 2, BorderInset = 0,
        BorderColor             = {r = 1, g = 1, b = 1, a = 1},
        BorderStyle             = "SOLID",
        BorderBlendMode         = "BLEND",
        BorderOffsetX           = 0,
        BorderOffsetY           = 0,
        BorderGradientStartColor = {r = 0,    g = 0,    b = 0,    a = 1},
        BorderGradientEndColor   = {r = 0.5,  g = 0.5,  b = 0.5,  a = 1},
        BorderGradientDirection  = "HORIZONTAL",
        BorderShadowEnabled      = false,
        BorderShadowColor        = {r = 0, g = 0, b = 0, a = 0.8},
        BorderShadowSize         = 1,
        BorderShadowOffsetX      = 1,
        BorderShadowOffsetY      = -1,
        BorderAnimationType         = "NONE",
        BorderAnimationColor        = {r = 0.95, g = 0.95, b = 0.32, a = 1},
        BorderAnimationFrequency    = 1,
        BorderAnimationParticles    = 8,
        BorderAnimationLength       = 8,
        BorderAnimationThickness    = 3,
        BorderAnimationScale        = 1,
        BorderAnimationInset        = 0,
        BorderAnimationOffsetX      = 0,
        BorderAnimationOffsetY      = 0,
        BorderAnimationMask         = false,
        BorderAnimationSidesAxis    = "HORIZONTAL",
        BorderAnimationCornerLength = 10,

        drawAboveFrameBorder = true,
        showWhenMissing = false,
        pandemicColorEnabled = false,
        pandemicColor = {r = 1, g = 0.5, b = 0, a = 1},
    },
    healthbar = {
        mode = "Replace", color = {r = 1, g = 1, b = 1, a = 1}, blend = 0.5,
        tintWholeBar = false,
        showWhenMissing = false,
        pandemicColorEnabled = false,
        pandemicColor = {r = 1, g = 0.5, b = 0, a = 1},
    },
    background = {
        mode = "Tint", color = {r = 1, g = 1, b = 1, a = 1}, blend = 0.5,
        showWhenMissing = false,
        pandemicColorEnabled = false,
        pandemicColor = {r = 1, g = 0.5, b = 0, a = 1},
    },
    nametext = {
        color = {r = 1, g = 1, b = 1, a = 1},
        showWhenMissing = false,
    },
    healthtext = {
        color = {r = 1, g = 1, b = 1, a = 1},
        showWhenMissing = false,
    },
}





P.TYPE_DEFAULTS = TYPE_DEFAULTS
