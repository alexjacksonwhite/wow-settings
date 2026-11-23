local addonName, DF = ...
local L = DF.L

local type, ipairs, pcall, tostring = type, ipairs, pcall, tostring
local format = string.format
local UnitGUID = UnitGUID
local issecretvalue = issecretvalue
local hooksecurefunc = hooksecurefunc
local GetCVarBool, SetCVar = GetCVarBool, SetCVar
local CreateFrame = CreateFrame



























local PING_CVAR = "showPingsOnRaidFrames"


local SAFETY_EXPIRE = 20

local activePings  = {}
local expireTokens = {}
local hookedIcons  = 0





function DF:IsPingIconEnabledAnywhere()
    local p = DF.GetDB and DF:GetDB("party")
    local r = DF.GetRaidDB and DF:GetRaidDB()
    return (p and p.pingIconEnabled) or (r and r.pingIconEnabled) or false
end

local function SafeGUID(unit)
    if not unit then return nil end
    local guid = UnitGUID(unit)
    if guid == nil or (issecretvalue and issecretvalue(guid)) then return nil end
    return guid
end

local function ForEachFrame(fn)
    if DF.IterateAllFrames then DF:IterateAllFrames(fn) end

    if DF.IteratePinnedFrames then DF.IteratePinnedFrames(fn) end
end

local function RefreshFramesForGUID(guid)
    ForEachFrame(function(frame)
        if frame and frame.pingIcon and frame.unit and SafeGUID(frame.unit) == guid then
            DF:UpdatePingIcon(frame)
        end
    end)
end





local function OnBlizzardShowPing(icon, kit)
    if not DF:IsPingIconEnabledAnywhere() then return end
    if type(kit) ~= "string" then return end
    local owner = icon:GetParent()
    local unit = owner and owner.unit
    local guid = SafeGUID(unit)
    if not guid then
        if DF:DebugActive("PING") then
            DF:Debug("PING", "ShowPing on %s with no readable unit/guid (unit=%s)",
                owner and owner:GetName() or "?", tostring(unit))
        end
        return
    end
    icon.dfPingGUID = guid
    activePings[guid] = kit
    local token = (expireTokens[guid] or 0) + 1
    expireTokens[guid] = token
    C_Timer.After(SAFETY_EXPIRE, function()
        if expireTokens[guid] == token and activePings[guid] == kit then
            activePings[guid] = nil
            RefreshFramesForGUID(guid)
            if DF:DebugActive("PING") then
                DF:Debug("PING", "Safety expiry cleared ping on %s", tostring(unit))
            end
        end
    end)
    if DF:DebugActive("PING") then
        DF:Debug("PING", "Ping %s on %s (%s)", kit, tostring(unit), owner and owner:GetName() or "?")
    end
    RefreshFramesForGUID(guid)
end

local function OnBlizzardClearPing(icon)
    local guid = icon.dfPingGUID
    icon.dfPingGUID = nil
    if not guid or activePings[guid] == nil then return end
    activePings[guid] = nil
    if DF:DebugActive("PING") then
        DF:Debug("PING", "Ping cleared (%s)", tostring(icon:GetParent() and icon:GetParent().unit))
    end
    RefreshFramesForGUID(guid)
end

local function HookIcon(icon)
    if not icon or icon.dfPingHooked then return end
    local ok, forbidden = pcall(icon.IsForbidden, icon)
    if not ok or forbidden then
        DF:DebugWarn("PING", "Blizzard ping icon is forbidden on this build; mirror cannot hook it")
        return
    end
    icon.dfPingHooked = true
    hooksecurefunc(icon, "ShowPing", OnBlizzardShowPing)
    hooksecurefunc(icon, "ClearPing", OnBlizzardClearPing)
    hookedIcons = hookedIcons + 1
end

local function HookOwner(frame)
    if frame and frame.pingIconFrame then HookIcon(frame.pingIconFrame) end
end




local function SweepBlizzardFrames()
    for i = 1, 40 do HookOwner(_G["CompactRaidFrame" .. i]) end
    for g = 1, 8 do
        for i = 1, 5 do HookOwner(_G["CompactRaidGroup" .. g .. "Member" .. i]) end
    end
    for i = 1, 5 do HookOwner(_G["CompactPartyFrameMember" .. i]) end
end

local setupHooked = false
local function InstallSetupHooks()
    if setupHooked then return end
    setupHooked = true


    if type(DefaultCompactUnitFrameSetup) == "function" then
        hooksecurefunc("DefaultCompactUnitFrameSetup", HookOwner)
    end
    if type(DefaultCompactMiniFrameSetup) == "function" then
        hooksecurefunc("DefaultCompactMiniFrameSetup", HookOwner)
    end
end

function DF:EnsurePingCVar()
    if not DF:IsPingIconEnabledAnywhere() then return end
    if not GetCVarBool(PING_CVAR) then
        SetCVar(PING_CVAR, "1")
        DF:Debug("PING", "Turned on CVar %s (Blizzard drops raid-frame pings without it)", PING_CVAR)
    end
end





function DF:CreatePingIcon(frame)
    if not frame or frame.pingIcon or not frame.contentOverlay then return end
    local icon = CreateFrame("Frame", nil, frame.contentOverlay)
    icon:SetSize(30, 30)
    icon:SetPoint("CENTER", frame, "CENTER", 0, 0)
    icon:SetFrameLevel(frame.contentOverlay:GetFrameLevel() + 5)


    icon:SetIgnoreParentAlpha(true)
    icon:Hide()



    icon.bg = icon:CreateTexture(nil, "OVERLAY", nil, 6)
    icon.bg:SetPoint("CENTER")
    icon.texture = icon:CreateTexture(nil, "OVERLAY", nil, 7)
    icon.texture:SetPoint("CENTER")

    frame.pingIcon = icon
end


function DF:UpdatePingIcon(frame)
    if not frame or not frame.pingIcon then return end

    if DF:FrameInTestScope(frame, "any") then return end

    local db = DF:GetFrameDB(frame)
    if not db or not db.pingIconEnabled then
        frame.pingIcon:Hide()
        return
    end
    if db.pingIconHideInCombat and DF.playerInCombat then
        frame.pingIcon:Hide()
        return
    end

    local guid = SafeGUID(frame.unit)
    local kit = guid and activePings[guid]
    if not kit then
        frame.pingIcon:Hide()
        return
    end

    DF:SetPingIconKit(frame.pingIcon, kit)
    DF:ApplyStatusIconSettings(frame.pingIcon, db, "pingIcon")
    frame.pingIcon:Show()
end


function DF:SetPingIconKit(icon, kit)
    if not icon then return end
    icon.bg:SetAtlas("Ping_Frame_BG_" .. kit, true)
    icon.texture:SetAtlas("Ping_Frame_" .. kit, true)
end

function DF:UpdateAllPingIcons()
    ForEachFrame(function(frame)
        if frame and frame.pingIcon then DF:UpdatePingIcon(frame) end
    end)
end




function DF:OnPingIconToggled()
    DF:EnsurePingCVar()
    SweepBlizzardFrames()
    DF:UpdateAllPingIcons()
    if DF:IsPingIconEnabledAnywhere() and DF.blizzardContainerKilled and DF.ShowPopupAlert then
        DF:ShowPopupAlert({
            title = L["Reload Required"],
            message = L["Ping icons in raids need the hidden Blizzard raid frames running in the background. Reload to apply this.\n\nReload now?"],
            width = 560,
            buttonWidth = 170,
            buttonHeight = 44,
            buttons = {
                { label = L["Reload"], onClick = function() ReloadUI() end },
                { label = L["Reload Later"] },
            },
        })
    end
end





local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
eventFrame:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then
        InstallSetupHooks()
        SweepBlizzardFrames()
        DF:EnsurePingCVar()
        if DF:DebugActive("PING") then
            DF:Debug("PING", "Ping mirror ready: %d Blizzard icon(s) hooked, enabled=%s",
                hookedIcons, tostring(DF:IsPingIconEnabledAnywhere()))
        end
    elseif event == "GROUP_ROSTER_UPDATE" then
        SweepBlizzardFrames()
    end
end)
