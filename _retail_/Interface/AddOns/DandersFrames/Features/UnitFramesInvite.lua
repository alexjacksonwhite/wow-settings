local addonName, DF = ...








local Invite = {}
DF.UnitFramesInvite = Invite

local format, ipairs, type = string.format, ipairs, type

Invite.ADDON = "DandersFrames_UnitFrames"
Invite.KEY = "unitFramesInviteShown"


Invite.RETRY_SECONDS = 2
Invite.MAX_TRIES = 30



Invite.OTHER_ADDONS = {
    { addon = "ElvUI", label = "ElvUI" },
    { addon = "ShadowedUnitFrames", label = "Shadowed Unit Frames" },
    { addon = "PitBull4", label = "PitBull 4" },
    { addon = "UnhaltedUnitFrames", label = "Unhalted Unit Frames" },
    { addon = "MidnightSimpleUnitFrames", label = "Midnight Simple Unit Frames" },
    { addon = "EllesmereUIUnitFrames", label = "EllesmereUI Unit Frames" },
}


local function ElvUIDrawsUnitFrames()
    local E = type(ElvUI) == "table" and ElvUI[1]
    local private = type(E) == "table" and E.private
    local unitframe = type(private) == "table" and private.unitframe
    if type(unitframe) ~= "table" then return true end
    return unitframe.enable ~= false
end


function Invite.OtherUnitFrames()
    local A = C_AddOns
    if not (A and A.IsAddOnLoaded) then return nil end
    for _, other in ipairs(Invite.OTHER_ADDONS) do
        if A.IsAddOnLoaded(other.addon)
            and (other.addon ~= "ElvUI" or ElvUIDrawsUnitFrames()) then
            return other.label
        end
    end
    return nil
end


function Invite.OtherUnitFramesWarning()
    local other = Invite.OtherUnitFrames()
    if not other then return "" end
    return "\n\n" .. format(DF.L["You're using %s. Running both may show two sets of frames, so turn one off."], other)
end

function Invite.Accept()
    local A = C_AddOns
    if A and A.EnableAddOn then A.EnableAddOn(Invite.ADDON) end
    ReloadUI()
end

function Invite.ShouldOffer()
    local db = DandersFramesDB_v2
    if type(db) ~= "table" or db[Invite.KEY] then return false end
    local A = C_AddOns
    if not (A and A.DoesAddOnExist and A.DoesAddOnExist(Invite.ADDON)) then return false end




    if (A.IsAddOnLoaded and A.IsAddOnLoaded(Invite.ADDON))
        or (A.GetAddOnEnableState and (A.GetAddOnEnableState(Invite.ADDON, nil) or 0) > 0) then
        db[Invite.KEY] = true
        return false
    end
    return true
end

function Invite.Show(tries)
    if not Invite.ShouldOffer() or not DF.ShowPopupAlert then return end
    if InCombatLockdown() or (DF.IsPopupShown and DF:IsPopupShown()) then
        if (tries or 0) < Invite.MAX_TRIES then
            C_Timer.After(Invite.RETRY_SECONDS, function() Invite.Show((tries or 0) + 1) end)
        end
        return
    end
    DandersFramesDB_v2[Invite.KEY] = true
    local L = DF.L
    DF:ShowPopupAlert({
        title = L["Unit Frames"],
        message = L["DandersFrames now has Unit Frames: player, target, focus, pet and boss frames.\n\nWould you like to try them? Yes turns them on and reloads your UI. You can turn them on or off any time from the Modules page."]
            .. Invite.OtherUnitFramesWarning(),
        buttons = {
            { label = L["Yes"], onClick = Invite.Accept },
            { label = L["No"] },
        },
    })
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:SetScript("OnEvent", function()
    C_Timer.After(3, function() Invite.Show(0) end)
end)
