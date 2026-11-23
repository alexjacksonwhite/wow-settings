local addonName, DF = ...








local ipairs, type = ipairs, type
local tonumber, tostring = tonumber, tostring
local format, match, gsub = string.format, string.match, string.gsub
local GetTime = GetTime

DF.VersionCheck = DF.VersionCheck or {}
local VC = DF.VersionCheck


VC.seenUsers = {}
VC.hasNagged = false
VC.initialized = false


VC.PREFIX = "DF_VerCheck"
VC.STALE_SECONDS = 600









function VC:ParseVersion(str)
    if type(str) ~= "string" then return nil end
    local s = str:gsub("^v", "")
    local major, minor, patch, suffix = match(s, "^(%d+)%.(%d+)%.(%d+)(.*)$")
    if not major then return nil end
    major, minor, patch = tonumber(major), tonumber(minor), tonumber(patch)

    local pre, preNum
    if suffix and suffix ~= "" then
        local tag, num = match(suffix, "^%-(%a+)%.(%d+)$")
        if not tag then
            tag = match(suffix, "^%-(%a+)$")
            num = 0
        end
        if tag then
            pre = tag:lower()
            preNum = tonumber(num) or 0
        end
    end
    return major, minor, patch, pre, preNum
end


function VC:IsPreRelease(str)
    local _, _, _, pre = self:ParseVersion(str)
    return pre == "alpha" or pre == "beta"
end




function VC:CompareVersions(a, b)
    local aM, am, ap, aPre, aPreN = self:ParseVersion(a)
    local bM, bm, bp, bPre, bPreN = self:ParseVersion(b)
    if not aM or not bM then return nil end

    if aM ~= bM then return aM < bM and -1 or 1 end
    if am ~= bm then return am < bm and -1 or 1 end
    if ap ~= bp then return ap < bp and -1 or 1 end


    if not aPre and not bPre then return 0 end
    if not aPre and bPre then return 1 end
    if aPre and not bPre then return -1 end

    if aPre ~= bPre then return aPre < bPre and -1 or 1 end
    if aPreN ~= bPreN then return aPreN < bPreN and -1 or 1 end
    return 0
end






VC.playerFullName = nil

local function getPlayerFullName()
    local name = UnitName("player")









    local realm = (GetNormalizedRealmName and GetNormalizedRealmName())
        or (GetRealmName() or ""):gsub("%s", "")
    return name .. "-" .. realm
end


VC.handlers = {}

function VC:Dispatch(messageType, sender, payload, channel)
    if sender == self.playerFullName then return end
    local handler = self.handlers[messageType]
    if handler then
        handler(self, sender, payload, channel)
    end
end


function VC:OnAddonMessage(prefix, message, channel, sender)
    if prefix ~= self.PREFIX then return end
    local msgType, payload = match(message, "^([^\t]+)\t?(.*)$")
    if not msgType then return end
    self:Dispatch(msgType, sender, payload, channel)
end


function VC:Init()
    if self.initialized then return end
    self.initialized = true
    self.playerFullName = getPlayerFullName()

    C_ChatInfo.RegisterAddonMessagePrefix(self.PREFIX)

    local frame = CreateFrame("Frame")
    frame:RegisterEvent("CHAT_MSG_ADDON")
    frame:RegisterEvent("GROUP_ROSTER_UPDATE")
    frame:RegisterEvent("GUILD_ROSTER_UPDATE")
    frame:SetScript("OnEvent", function(_, event, prefix, message, channel, sender)
        if event == "CHAT_MSG_ADDON" then
            VC:OnAddonMessage(prefix, message, channel, sender)
        elseif event == "GROUP_ROSTER_UPDATE" then
            local key = VC:GroupCompositionKey()
            if key ~= VC.lastGroupKey then
                VC.lastGroupKey = key
                VC:ScheduleRebroadcast(3)
            end
        elseif event == "GUILD_ROSTER_UPDATE" then
            VC:ScheduleRebroadcast(5)
        end
    end)
    self.eventFrame = frame

    self.lastGroupKey = self:GroupCompositionKey()

    C_Timer.After(3, function()
        VC:BroadcastHello()
    end)
end











function VC:HasPlayerGroupMembers()
    if not IsInGroup(LE_PARTY_CATEGORY_HOME) then return false end
    if IsInRaid(LE_PARTY_CATEGORY_HOME) then
        local n = GetNumGroupMembers()
        for i = 1, n do
            local token = "raid" .. i
            if UnitExists(token) and UnitIsPlayer(token) and not DF.UnitIsUnit(token, "player") then
                return true
            end
        end
        return false
    end
    for i = 1, 4 do
        local token = "party" .. i
        if UnitExists(token) and UnitIsPlayer(token) then
            return true
        end
    end
    return false
end












function VC:IsChannelValid(channel)
    if channel == "INSTANCE_CHAT" then
        return IsInGroup(LE_PARTY_CATEGORY_INSTANCE) and IsInInstance()
    elseif channel == "RAID" then
        return IsInRaid(LE_PARTY_CATEGORY_HOME) and self:HasPlayerGroupMembers()
    elseif channel == "PARTY" then
        return IsInGroup(LE_PARTY_CATEGORY_HOME)
            and not IsInRaid(LE_PARTY_CATEGORY_HOME)
            and self:HasPlayerGroupMembers()
    elseif channel == "GUILD" then
        return IsInGuild()
    end
    return false
end





function VC:GetAvailableChannels()
    local out = {}
    if self:IsChannelValid("GUILD") then out[#out+1] = "GUILD" end
    if self:IsChannelValid("INSTANCE_CHAT") then
        out[#out+1] = "INSTANCE_CHAT"
    elseif self:IsChannelValid("RAID") then
        out[#out+1] = "RAID"
    elseif self:IsChannelValid("PARTY") then
        out[#out+1] = "PARTY"
    end
    return out
end

function VC:SendMessage(msgType, payload, channel)






    if not self:IsChannelValid(channel) then return end
    local body = payload and (msgType .. "\t" .. payload) or msgType
    C_ChatInfo.SendAddonMessage(self.PREFIX, body, channel)
end


function VC:BroadcastHello()
    for _, ch in ipairs(self:GetAvailableChannels()) do
        self:SendMessage("H", nil, ch)
    end
end


function VC:SendVersion(channel)
    if self:IsPreRelease(DF.VERSION) then return end
    self:SendMessage("V", tostring(DF.VERSION), channel)
end





function VC:ShouldNag(incomingVersion)

    if self:IsPreRelease(incomingVersion) then return false end
    local cmp = self:CompareVersions(incomingVersion, DF.VERSION)
    return cmp == 1
end

function VC:ShowNag(newVersion)
    local db = DF:GetGlobalDB()
    if not db.notifyOutdated then return end
    if self.hasNagged then return end
    self.hasNagged = true
    local L = DF.L
    DF:Say(format(L["A newer version is available (%s). Get it on CurseForge."], tostring(newVersion)))
end











VC.handlers["H"] = function(self, sender, _, channel)
    self.pendingHelloReply = self.pendingHelloReply or {}
    if self.pendingHelloReply[channel] then return end
    self.pendingHelloReply[channel] = true
    local delay = 1 + math.random() * 2
    C_Timer.After(delay, function()
        self.pendingHelloReply[channel] = nil
        self:SendVersion(channel)
    end)
end


VC.handlers["V"] = function(self, sender, payload, channel)
    if not payload or payload == "" then return end
    self.seenUsers[sender] = { version = payload, lastSeen = GetTime() }
    if self:ShouldNag(payload) then


        local newest = self.newestSeen
        if not newest or self:CompareVersions(payload, newest.version) == 1 then
            self.newestSeen = { version = payload, from = sender }
        end
        self:ShowNag(payload)
    end
end





VC.pendingRebroadcast = false
VC.lastGroupKey = nil



function VC:GroupCompositionKey()
    if not IsInGroup() then return "solo" end
    local parts = {}
    local n = GetNumGroupMembers()
    local unit = IsInRaid() and "raid" or "party"
    for i = 1, n do
        local token = (unit == "party" and i == n) and "player" or (unit .. i)
        local fullName = GetUnitName(token, true)
        if fullName then parts[#parts+1] = fullName end
    end
    table.sort(parts)
    return table.concat(parts, ",")
end

function VC:ScheduleRebroadcast(delay)
    if self.pendingRebroadcast then return end
    self.pendingRebroadcast = true
    C_Timer.After(delay, function()
        self.pendingRebroadcast = false
        self:BroadcastHello()
    end)
end






function VC:CollectGroupMembers()
    local out = {}
    if not IsInGroup() then return out end
    local n = GetNumGroupMembers()
    local inRaid = IsInRaid()
    local now = GetTime()
    for i = 1, n do
        local token
        if inRaid then
            token = "raid" .. i
        else
            token = (i == n) and "player" or ("party" .. i)
        end
        local name, realm = UnitName(token)
        if name then





            if not realm or realm == "" then
                realm = (GetNormalizedRealmName and GetNormalizedRealmName())
                    or (GetRealmName() or ""):gsub("%s", "")
            end
            local fullName = name .. "-" .. realm
            local entry = { name = name, realm = realm, fullName = fullName }

            if fullName == self.playerFullName then
                entry.version = DF.VERSION
                entry.detected = true
            else
                local seen = self.seenUsers[fullName]
                if seen and (now - seen.lastSeen) <= self.STALE_SECONDS then
                    entry.version = seen.version
                    entry.detected = true
                else
                    entry.detected = false
                end
            end
            out[#out+1] = entry
        end
    end
    return out
end

function VC:PrintUsers()
    if not IsInGroup() then
        DF:Say("Not in a group.")
        return
    end
    local members = self:CollectGroupMembers()
    local detected = 0
    for _, m in ipairs(members) do
        if m.detected then
            detected = detected + 1
            print(format("|cff00ff00v|r %s - %s", m.name, tostring(m.version)))
        else
            print(format("|cff888888x|r %s - not detected", m.name))
        end
    end
    DF:Say(format("%d / %d members running DandersFrames.",
        detected, #members))
end
