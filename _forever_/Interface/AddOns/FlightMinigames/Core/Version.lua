local ADDON, ns = ...

-- Newer-version notice. The game cannot reach the internet, so an addon learns
-- of an update from other players: everyone running it tells their guild and
-- group which version they have, as a hidden addon message (never in chat):
--   "V<TAB>2.0.1"   the sender's version
-- Seeing a higher one prints a single line in your own chat window and marks
-- the version under the hub. Older copies ignore the "V" message.

local Version = {}
ns.Version = Version

local PREFIX = "FFGames"
local TAB = "\t"
local SEND_EVERY = 60        -- seconds between our own messages on one channel
local CHANNELS = { GUILD = true, PARTY = true, RAID = true, INSTANCE_CHAT = true }

local mine = C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(ADDON, "Version") or "0"
local lastSent = {}
local told = false

-- "2.0.1" -> { 2, 0, 1 }; nil for anything that is not a plain version.
local function parse(text)
    if type(text) ~= "string" or #text > 20 or not text:match("^%d+[%.%d]*$") then return nil end
    local parts = {}
    for n in text:gmatch("%d+") do
        n = tonumber(n)
        if n > 999 or #parts >= 4 then return nil end
        parts[#parts + 1] = n
    end
    return parts
end

-- True when version a is higher than version b.
local function newer(a, b)
    for i = 1, math.max(#a, #b) do
        local x, y = a[i] or 0, b[i] or 0
        if x ~= y then return x > y end
    end
    return false
end
Version.Newer = function(a, b) return newer(parse(a), parse(b)) end

local mineParts = parse(mine)

local function send(channel)
    if not mineParts or GetTime() - (lastSent[channel] or -SEND_EVERY) < SEND_EVERY then return end
    lastSent[channel] = GetTime()
    pcall(C_ChatInfo.SendAddonMessage, PREFIX, "V" .. TAB .. mine, channel)
end

local function groupChannel()
    if IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then return "INSTANCE_CHAT" end
    if IsInRaid() then return "RAID" end
    if IsInGroup() then return "PARTY" end
end

local function onMessage(text, channel)
    local kind, version = strsplit(TAB, text)
    if kind ~= "V" then return end
    local theirs = parse(version)
    if not theirs or not mineParts then return end
    if newer(theirs, mineParts) then
        if not Version.available or newer(theirs, parse(Version.available)) then
            Version.available = version
            if ns.Widgets then ns.Widgets.RefreshAll() end
        end
        if not told then
            told = true
            ns.Print(("version %s is out (you have %s). Update it through CurseForge."):format(version, mine))
        end
    elseif newer(mineParts, theirs) then
        send(channel)        -- they have an older copy: let them know
    end
end

local started = false
function Version.Init()
    if started or not mineParts then return end
    started = true
    C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)
    local listener = CreateFrame("Frame")
    listener:RegisterEvent("CHAT_MSG_ADDON")
    listener:RegisterEvent("GROUP_JOINED")
    listener:SetScript("OnEvent", function(_, event, prefix, text, channel, sender)
        if event == "GROUP_JOINED" then
            C_Timer.After(3, function() local c = groupChannel(); if c then send(c) end end)
            return
        end
        -- any of these can be a hidden value, which cannot even be compared; other
        -- addons' messages are turned away on the prefix alone
        if issecretvalue and issecretvalue(prefix) or prefix ~= PREFIX then return end
        if issecretvalue and (issecretvalue(text) or issecretvalue(channel) or issecretvalue(sender)) then return end
        if CHANNELS[channel] and sender ~= UnitName("player")
            and Ambiguate(sender, "short") ~= UnitName("player") then
            ns.SafeCall("Version", onMessage, text, channel)
        end
    end)
    C_Timer.After(20, function()
        if IsInGuild() then send("GUILD") end
        local c = groupChannel(); if c then send(c) end
    end)
end
