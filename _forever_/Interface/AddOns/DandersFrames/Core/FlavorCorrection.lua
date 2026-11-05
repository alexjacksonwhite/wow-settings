local addonName, DF = ...


























local pairs, ipairs, type, next = pairs, ipairs, type, next

local FC = {}
DF.FlavorCorrection = FC

local MODES = { "party", "raid" }

local function ModeDefaults(mode)
    return mode == "raid" and DF.RaidDefaults or DF.PartyDefaults
end


local function FreshModeAD(mode)
    local d = ModeDefaults(mode)
    local v = d and d.auraDesigner
    if type(v) == "table" then return DF:DeepCopy(v) end
    return v
end




local function ClearLiveAD(profile)
    profile.auraDesignerPresets = nil
    for _, mode in ipairs(MODES) do
        local m = profile[mode]
        if type(m) == "table" then
            m.auraDesigner = FreshModeAD(mode)
            m.auraDesignerPreset = nil
        end
    end
end


function FC.ParkAD(profile, flavor)
    if type(profile) ~= "table" or not flavor then return end
    local slot = { presets = profile.auraDesignerPresets, modes = {} }
    for _, mode in ipairs(MODES) do
        local m = profile[mode]
        if type(m) == "table" then
            slot.modes[mode] = { auraDesigner = m.auraDesigner, auraDesignerPreset = m.auraDesignerPreset }
        end
    end
    ClearLiveAD(profile)
    profile._parkedAD = profile._parkedAD or {}
    profile._parkedAD[flavor] = slot
end


function FC.RestoreAD(profile, flavor)
    local parked = type(profile) == "table" and profile._parkedAD
    local slot = type(parked) == "table" and parked[flavor]
    if type(slot) ~= "table" then return false end
    profile.auraDesignerPresets = slot.presets
    for _, mode in ipairs(MODES) do
        local m = profile[mode]
        local s = type(slot.modes) == "table" and slot.modes[mode]
        if type(m) == "table" and type(s) == "table" then


            m.auraDesigner = s.auraDesigner ~= nil and s.auraDesigner or FreshModeAD(mode)
            m.auraDesignerPreset = s.auraDesignerPreset
        end
    end
    parked[flavor] = nil
    if not next(parked) then profile._parkedAD = nil end
    return true
end



function FC.CrossProfile(profile, current)
    if type(profile) ~= "table" then return false end
    current = current or DF.CLIENT_FLAVOR
    local from = profile._flavor or "retail"
    if from == current then
        profile._flavor = current
        return false
    end
    FC.ParkAD(profile, from)
    FC.RestoreAD(profile, current)
    profile._flavor = current
    return true
end


function FC.RunLoginPass(sv)
    sv = sv or DandersFramesDB_v2
    if type(sv) ~= "table" or type(sv.profiles) ~= "table" then return 0 end
    local crossed = 0
    for _, profile in pairs(sv.profiles) do
        if FC.CrossProfile(profile) then crossed = crossed + 1 end
    end
    FC.pendingCrossed = (FC.pendingCrossed or 0) + crossed
    return crossed
end














function FC.CrossClickCast(db, current)
    if type(db) ~= "table" then return false end
    current = current or DF.CLIENT_FLAVOR
    local from = db._flavor
    db._flavor = current
    if from == nil or from == current then return false end
    local parked = type(db._parked) == "table" and db._parked or {}
    local had = type(db.classes) == "table" and next(db.classes) ~= nil
    parked[from] = db.classes
    local back = parked[current]
    parked[current] = nil
    db.classes = type(back) == "table" and back or {}
    db._parked = next(parked) and parked or nil
    if had then
        FC.pendingClickCast = true
        if FC.ScheduleCrossedNotice then FC.ScheduleCrossedNotice() end
    end
    return true
end






function FC.ClickCastImportRefusal(data)
    local source = type(data) == "table" and data.sourceFlavor
    if type(source) ~= "string" or source == DF.CLIENT_FLAVOR then return nil end
    local L = DF.L
    if DF.IS_FOREVER then
        return L["This click-casting string was made on retail. Spells and ranks differ on WoW Forever, so it can't be imported here."]
    end
    return L["This click-casting string was made on WoW Forever. Spells differ on retail, so it can't be imported here."]
end



function FC.StampUnstamped(sv)
    sv = sv or DandersFramesDB_v2
    if type(sv) ~= "table" or type(sv.profiles) ~= "table" then return end
    for _, profile in pairs(sv.profiles) do
        if type(profile) == "table" and not profile._flavor then
            profile._flavor = DF.CLIENT_FLAVOR
        end
    end
end




function FC.AfterImport(profile, importData, adImported)
    if type(profile) ~= "table" then return false end
    local current = DF.CLIENT_FLAVOR
    local source = type(importData) == "table" and importData.sourceFlavor or "retail"
    profile._flavor = current
    if source == current or not adImported then return false end
    ClearLiveAD(profile)
    return true
end






local function ShowCrossedNotice(tries)
    local profiles = FC.pendingCrossed and FC.pendingCrossed > 0
    local clickCast = FC.pendingClickCast
    if not (profiles or clickCast) then return end
    if not DF.ShowPopupAlert then return end
    if DF.IsPopupShown and DF:IsPopupShown() then
        if (tries or 0) < 30 then
            C_Timer.After(2, function() ShowCrossedNotice((tries or 0) + 1) end)
        end
        return
    end
    FC.pendingCrossed = 0
    FC.pendingClickCast = nil
    local L = DF.L
    local parts = {}
    if profiles then
        parts[#parts + 1] = DF.IS_FOREVER
            and L["Some of your profiles came from retail. Their Aura Designer setup has been put aside because spell IDs differ on WoW Forever, and comes back if you use them on retail again.\n\nWoW Forever has no built-in spell list yet: create a custom filter in the Filter Designer and add spells by ID."]
            or L["Some of your profiles came from WoW Forever. Their Aura Designer setup has been put aside because spell IDs differ on retail, and comes back if you use them on WoW Forever again."]
    end
    if clickCast then
        parts[#parts + 1] = DF.IS_FOREVER
            and L["Your click-casting bindings came from retail. They have been put aside because spells and ranks differ on WoW Forever, and come back if you use them on retail again."]
            or L["Your click-casting bindings came from WoW Forever. They have been put aside because spells differ on retail, and come back if you use them on WoW Forever again."]
    end
    DF:ShowPopupAlert({
        title = L["Profiles From Another Game Version"],
        message = table.concat(parts, "\n\n"),
        buttons = { { label = L["OK"], onClick = nil } },
    })
end




function FC.ScheduleCrossedNotice()
    C_Timer.After(1, function() ShowCrossedNotice(0) end)
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_LOGOUT")
eventFrame:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then
        C_Timer.After(1, function() ShowCrossedNotice(0) end)
    elseif event == "PLAYER_LOGOUT" then
        FC.StampUnstamped()
    end
end)
