local addonName, DF = ...















local pairs, ipairs, type = pairs, ipairs, type
local tinsert, tremove = table.insert, table.remove
local strfind, strsub, strlower, gsub = string.find, string.sub, string.lower, string.gsub
local strmatch = string.match
local wipe = wipe
local UnitName = UnitName
local UnitGUID = UnitGUID
local UNKNOWNOBJECT = UNKNOWNOBJECT



local issecretvalue = issecretvalue or function() return false end

DF.Nicknames = DF.Nicknames or {}
local NK = DF.Nicknames

NK.initialized = false












local DIACRITICS = {
    ["à"]="a",["á"]="a",["â"]="a",["ã"]="a",["ä"]="a",["å"]="a",["æ"]="ae",
    ["ç"]="c",
    ["è"]="e",["é"]="e",["ê"]="e",["ë"]="e",
    ["ì"]="i",["í"]="i",["î"]="i",["ï"]="i",
    ["ñ"]="n",
    ["ò"]="o",["ó"]="o",["ô"]="o",["õ"]="o",["ö"]="o",["ø"]="o",["œ"]="oe",
    ["ù"]="u",["ú"]="u",["û"]="u",["ü"]="u",
    ["ý"]="y",["ÿ"]="y",
    ["ß"]="ss",


    ["À"]="a",["Á"]="a",["Â"]="a",["Ã"]="a",["Ä"]="a",["Å"]="a",["Æ"]="ae",
    ["Ç"]="c",
    ["È"]="e",["É"]="e",["Ê"]="e",["Ë"]="e",
    ["Ì"]="i",["Í"]="i",["Î"]="i",["Ï"]="i",
    ["Ñ"]="n",
    ["Ò"]="o",["Ó"]="o",["Ô"]="o",["Õ"]="o",["Ö"]="o",["Ø"]="o",["Œ"]="oe",
    ["Ù"]="u",["Ú"]="u",["Û"]="u",["Ü"]="u",
    ["Ý"]="y",
}


function NK:Normalize(str)
    if not str or str == "" then return "" end
    str = strlower(str)


    if not strfind(str, "[\128-\255]") then return str end

    for accented, base in pairs(DIACRITICS) do
        str = gsub(str, accented, base)
    end
    return str
end












function NK:GetDB()
    if not DandersFramesDB_v2 then return nil end
    DandersFramesDB_v2.global = DandersFramesDB_v2.global or {}
    local g = DandersFramesDB_v2.global
    if not g.nicknames then
        g.nicknames = { enabled = true, entries = {} }
    end

    local nk = g.nicknames
    if nk.selfNick   == nil then nk.selfNick   = "" end
    if nk.shareVia   == nil then nk.shareVia   = "off" end
    if nk.acceptFrom == nil then nk.acceptFrom = "off" end
    if nk.autoSync   == nil then nk.autoSync   = true end
    if nk.bracket    == nil then nk.bracket    = "off" end
    if nk.markStyle  == nil then nk.markStyle  = "brackets" end
    if nk.markEnabled == nil then nk.markEnabled = (nk.bracket ~= "off") end
    if nk.markScope  == nil then nk.markScope = (nk.bracket == "received") and "received" or "all" end
    if nk.rejected   == nil then nk.rejected   = {} end


    if nk.favorites  == nil then nk.favorites  = { chars = {}, bnet = {} } end
    nk.favorites.chars = nk.favorites.chars or {}
    nk.favorites.bnet  = nk.favorites.bnet or {}
    return nk
end







local NK_MARK_STYLES = {
    brackets = { "[", "]" },
    parens   = { "(", ")" },
    angle    = { "<", ">" },
    asterisk = { "",  "*" },
    pipe     = { "",  "||" },
}
local function decorateNick(nick, style)
    local s = NK_MARK_STYLES[style] or NK_MARK_STYLES.brackets
    return s[1] .. nick .. s[2]
end








local function startsWith(hay, needle)
    return strsub(hay, 1, #needle) == needle
end


local function endsWith(hay, needle)
    return needle == "" or strsub(hay, -#needle) == needle
end


function NK:EntryMatches(entry, normName, normRealm, normFull)


    if entry.kind == "bnet" then
        local map = NK.bnetNameMap
        if not map then return false end
        local tag = (normFull and map[normFull]) or map[normName]
        return tag ~= nil and tag == entry.battleTag
    end


    if entry.matchRealm and entry.matchRealm ~= "" then
        if normRealm ~= entry.matchRealm then return false end
    end

    local core = entry.matchName or ""
    if entry.kind == "wildcard" then
        if entry.wild == "prefix" then
            return startsWith(normName, core)
        elseif entry.wild == "suffix" then
            return endsWith(normName, core)
        else
            return strfind(normName, core, 1, true) ~= nil
        end
    else
        return normName == core
    end
end



function NK:Resolve(unit)
    local data = NK:GetDB()
    if not data or not data.enabled then return nil end

    local hasCurated = data.entries and #data.entries > 0
    local hasReceived = NK.received and next(NK.received) ~= nil
    if not hasCurated and not hasReceived then return nil end






    local cache = NK._resolveCache
    if not cache then cache = {}; NK._resolveCache = cache end
    local guid = UnitGUID(unit)
    local cacheKey = (guid and not issecretvalue(guid)) and guid or nil
    if cacheKey then
        local hit = cache[cacheKey]
        if hit ~= nil then return hit or nil end
    end

    local name, realm = UnitName(unit)



    if name and issecretvalue(name) then return nil end
    if not name or name == "" then return nil end



    if name == UNKNOWNOBJECT then return nil end




    if not realm or issecretvalue(realm) or realm == "" then
        realm = (GetNormalizedRealmName and GetNormalizedRealmName()) or ""
    end

    local normName = NK:Normalize(name)
    local normRealm = NK:Normalize(realm)
    local normFull = (realm ~= "") and NK:Normalize(name .. "-" .. realm) or normName

    local marking = data.markEnabled
    local scope = data.markScope or "all"

    local result = nil

    if hasCurated then
        for _, entry in ipairs(data.entries) do
            if NK:EntryMatches(entry, normName, normRealm, normFull) then
                local nick = entry.nickname
                if marking and (scope == "all" or scope == "mine") then
                    result = decorateNick(nick, data.markStyle)
                else
                    result = nick
                end
                break
            end
        end
    end

    if not result and hasReceived then
        local rec = NK:GetReceived(normFull, normName)
        if rec then
            if marking and (scope == "all" or scope == "received") then
                result = decorateNick(rec, data.markStyle)
            else
                result = rec
            end
        end
    end

    if cacheKey then cache[cacheKey] = result or false end
    return result
end










local function effKind(e)
    if e.kind == "wildcard" then return e.wild end
    return "exact"
end


local function realmCompatible(a, b)
    if a.matchRealm and a.matchRealm ~= "" and b.matchRealm and b.matchRealm ~= "" then
        return a.matchRealm == b.matchRealm
    end
    return true
end


local function covers(b, a)

    if a.kind == "bnet" or b.kind == "bnet" then return false end


    if b.matchRealm and b.matchRealm ~= "" then
        if a.matchRealm ~= b.matchRealm then return false end
    end
    local bk, bc = effKind(b), b.matchName or ""
    local ak, ac = effKind(a), a.matchName or ""

    if bk == "exact" then
        return ak == "exact" and ac == bc
    elseif bk == "prefix" then
        if ak == "exact" or ak == "prefix" then return startsWith(ac, bc) end
        return false
    elseif bk == "suffix" then
        if ak == "exact" or ak == "suffix" then return endsWith(ac, bc) end
        return false
    else
        return strfind(ac, bc, 1, true) ~= nil
    end
end


local function intersects(a, b)
    if a.kind == "bnet" or b.kind == "bnet" then return false end
    if not realmCompatible(a, b) then return false end
    local ak, ac = effKind(a), a.matchName or ""
    local bk, bc = effKind(b), b.matchName or ""

    local function matchOne(kind, core, s)
        if kind == "exact" then return s == core
        elseif kind == "prefix" then return startsWith(s, core)
        elseif kind == "suffix" then return endsWith(s, core)
        else return strfind(s, core, 1, true) ~= nil end
    end


    if ak == "exact" then return matchOne(bk, bc, ac) end
    if bk == "exact" then return matchOne(ak, ac, bc) end

    if ak == "prefix" and bk == "prefix" then
        return startsWith(ac, bc) or startsWith(bc, ac)
    elseif ak == "suffix" and bk == "suffix" then
        return endsWith(ac, bc) or endsWith(bc, ac)
    end




    return strfind(ac, bc, 1, true) ~= nil or strfind(bc, ac, 1, true) ~= nil
end






function NK:AnalyzeConflicts()
    local data = NK:GetDB()
    local entries = (data and data.entries) or {}
    local n = #entries
    local out = {}
    for i = 1, n do out[i] = { overlaps = {} } end

    for i = 1, n do
        local a = entries[i]
        for j = 1, i - 1 do
            if covers(entries[j], a) then
                out[i].shadowedBy = j
                break
            end
        end
    end

    for i = 1, n do
        for j = i + 1, n do
            local a, b = entries[i], entries[j]
            if a.nickname ~= b.nickname and intersects(a, b) then
                tinsert(out[i].overlaps, j)
                tinsert(out[j].overlaps, i)
            end
        end
    end
    return out
end









function NK:InstallHook()
    if NK._hookInstalled then return end
    NK._hookInstalled = true

    local previous = DF.GetUnitName
    DF.GetUnitName = function(selfDF, unit)
        local nick = NK:Resolve(unit)
        if nick then return nick end
        if previous then return previous(selfDF, unit) end
        return UnitName(unit) or unit
    end
end







function NK:RefreshAllFrames()



    if NK._resolveCache then wipe(NK._resolveCache) end
    if DF.IterateCompactFrames then
        DF:IterateCompactFrames(function(frame)
            if DF.UpdateName then DF:UpdateName(frame) end
            if DF.UpdateTextDesigner then DF:UpdateTextDesigner(frame) end
        end)
    end


    if NK.onChange then NK.onChange() end
end



function NK:ScheduleRefresh()
    NK._refreshToken = (NK._refreshToken or 0) + 1
    local token = NK._refreshToken
    C_Timer.After(0.2, function()

        if NK._refreshToken == token then
            NK:RefreshAllFrames()
        end
    end)
end







local function buildExact(nameInput, nickname, source)
    local namePart, realmPart = strmatch(nameInput, "^([^%-]+)%-(.+)$")
    namePart = namePart or nameInput
    return {
        kind = "exact",
        pattern = nameInput,
        matchName = NK:Normalize(namePart),
        realm = realmPart,
        matchRealm = realmPart and NK:Normalize(realmPart) or nil,
        nickname = nickname,
        source = source or "Manual",
    }
end




function NK:BuildTyped(matchType, text, nickname, source)
    if not text or text == "" or not nickname or nickname == "" then return nil end
    if matchType == "exact" or not matchType then
        return buildExact(text, nickname, source)
    end
    local core = gsub(text, "%*", "")
    if core == "" then return nil end
    return {
        kind = "wildcard",
        wild = matchType,
        pattern = core,
        matchName = NK:Normalize(core),
        nickname = nickname,
        source = source or "Wildcard",
    }
end

function NK:AddTyped(matchType, text, nickname, source)
    local data = NK:GetDB()
    if not data then return nil end
    local entry = NK:BuildTyped(matchType, text, nickname, source)
    if not entry then return nil end
    tinsert(data.entries, entry)
    NK:RefreshAllFrames()
    return entry
end

function NK:SetEntryTyped(index, matchType, text, nickname, source)
    local data = NK:GetDB()
    if not data or not data.entries[index] then return false end
    local entry = NK:BuildTyped(matchType, text, nickname, source or data.entries[index].source)
    if not entry then return false end
    data.entries[index] = entry
    NK:RefreshAllFrames()
    return true
end

function NK:RemoveAt(index)
    local data = NK:GetDB()
    if not data or not data.entries[index] then return false end
    tremove(data.entries, index)
    NK:RefreshAllFrames()
    return true
end



function NK:MoveEntry(from, to)
    local data = NK:GetDB()
    if not data then return false end
    local n = #data.entries
    if not from or from < 1 or from > n then return false end
    to = math.max(1, math.min(to or n, n))
    if to == from then return false end
    local e = tremove(data.entries, from)
    tinsert(data.entries, to, e)
    NK:RefreshAllFrames()
    return true
end

function NK:Clear()
    local data = NK:GetDB()
    if not data then return end
    wipe(data.entries)
    NK:RefreshAllFrames()
end










local function pushCandidate(out, name, realm, class, online)
    if not name or name == "" then return end
    if not realm or realm == "" then
        realm = (GetNormalizedRealmName and GetNormalizedRealmName()) or ""
    end
    local full = (realm ~= "") and (name .. "-" .. realm) or name
    tinsert(out, { name = name, realm = realm, fullName = full, class = class, online = online })
end


function NK:GetGroupCandidates()
    local out = {}
    local n = GetNumGroupMembers() or 0
    if n == 0 then
        local name, realm = UnitName("player")
        local _, class = UnitClass("player")
        pushCandidate(out, name, realm, class, true)
        return out
    end
    local isRaid = IsInRaid()
    for i = 1, n do
        local unit = isRaid and ("raid" .. i) or (i == 1 and "player" or "party" .. (i - 1))
        local name, realm = UnitName(unit)
        local _, class = UnitClass(unit)
        pushCandidate(out, name, realm, class, UnitIsConnected(unit))
    end
    return out
end


function NK:GetGuildCandidates()
    local out = {}
    if not IsInGuild() then return out end

    if C_GuildInfo and C_GuildInfo.GuildRoster then
        C_GuildInfo.GuildRoster()
    elseif GuildRoster then
        GuildRoster()
    end
    local n = GetNumGuildMembers() or 0
    for i = 1, n do
        local fullName, _, _, _, _, _, _, _, online, _, classToken = GetGuildRosterInfo(i)
        if fullName then
            local name, realm = strsplit("-", fullName)
            pushCandidate(out, name, realm, classToken, online)
        end
    end
    return out
end


function NK:GetFriendCandidates()
    local out = {}
    if not (C_FriendList and C_FriendList.GetNumFriends) then return out end
    if C_FriendList.ShowFriends then C_FriendList.ShowFriends() end
    local n = C_FriendList.GetNumFriends() or 0
    for i = 1, n do
        local info = C_FriendList.GetFriendInfoByIndex(i)
        if info and info.name then
            local name, realm = strsplit("-", info.name)


            pushCandidate(out, name, realm, nil, info.connected)
        end
    end
    return out
end



function NK:HasRuleFor(name, realm)
    local data = NK:GetDB()
    if not data then return false end
    local nN = NK:Normalize(name)
    local nR = realm and NK:Normalize(realm) or nil
    for _, e in ipairs(data.entries) do
        if e.kind == "exact" and e.matchName == nN then
            if not e.matchRealm or not nR or e.matchRealm == nR then
                return true
            end
        end
    end
    return false
end




function NK:GetBnetCandidates()
    local out = {}
    if not (BNGetNumFriends and C_BattleNet and C_BattleNet.GetFriendAccountInfo) then
        return out
    end
    local total = BNGetNumFriends() or 0
    for i = 1, total do
        local acc = C_BattleNet.GetFriendAccountInfo(i)
        if acc and acc.bnetAccountID then




            local label = (acc.battleTag and acc.battleTag:match("^([^#]+)"))
                or acc.battleTag or ("BNet " .. i)
            local currentChar, online
            local ng = (C_BattleNet.GetFriendNumGameAccounts and C_BattleNet.GetFriendNumGameAccounts(i)) or 0
            for g = 1, ng do
                local ga = C_BattleNet.GetFriendGameAccountInfo(i, g)
                if ga and ga.clientProgram == "WoW" and ga.characterName then
                    currentChar = ga.characterName .. (ga.realmName and ("-" .. ga.realmName) or "")
                    online = true
                    break
                end
            end
            tinsert(out, {
                bnetID = acc.bnetAccountID,
                label = label,
                battleTag = acc.battleTag,
                currentChar = currentChar,
                online = online,
            })
        end
    end
    return out
end











function NK:FavoriteKey(c, isBnet)
    local data = NK:GetDB()
    if not data or not c then return nil end
    if isBnet then
        if c.battleTag and c.battleTag ~= "" then return data.favorites.bnet, c.battleTag end
        return nil
    end
    local full = c.fullName
    if not full or full == "" then return nil end
    if not strfind(full, "-", 1, true) then
        local realm = (GetNormalizedRealmName and GetNormalizedRealmName()) or ""
        if realm ~= "" then full = full .. "-" .. realm end
    end
    return data.favorites.chars, NK:Normalize(full)
end


function NK:ToggleFavorite(c, isBnet)
    local bucket, key = NK:FavoriteKey(c, isBnet)
    if not bucket or not key then return false end
    if bucket[key] then bucket[key] = nil else bucket[key] = true end
    return true
end










NK.bnetNameMap = NK.bnetNameMap or {}

function NK:HasBnetRule(battleTag)
    local data = NK:GetDB()
    if not data or not battleTag then return false end
    for _, e in ipairs(data.entries) do
        if e.kind == "bnet" and e.battleTag == battleTag then return true end
    end
    return false
end


function NK:AddBnet(battleTag, label, nickname)
    local data = NK:GetDB()
    if not data or not battleTag or battleTag == "" or not nickname or nickname == "" then return nil end
    local entry = {
        kind = "bnet",
        battleTag = battleTag,


        pattern = strmatch(battleTag, "^([^#]+)") or battleTag,
        nickname = nickname,
        source = "B.net",
    }
    tinsert(data.entries, entry)
    NK:RebuildBnetMap()
    NK:RefreshAllFrames()
    return entry
end



function NK:SetNickname(index, nickname)
    local data = NK:GetDB()
    local e = data and data.entries[index]
    if not e or not nickname or nickname == "" then return false end
    e.nickname = nickname
    NK:RebuildBnetMap()
    NK:RefreshAllFrames()
    return true
end




function NK:RepairBnetLabels()
    local data = NK:GetDB()
    if not data then return end
    for _, e in ipairs(data.entries) do
        if e.kind == "bnet" and e.battleTag then
            if not e.pattern or e.pattern == "" or strfind(e.pattern, "|K", 1, true) then
                e.pattern = strmatch(e.battleTag, "^([^#]+)") or e.battleTag
            end
        end
    end
end








function NK:MigrateBnetEntries(data, total)
    local byId, byName, byTag = {}, {}, {}
    for i = 1, total do
        local acc = C_BattleNet.GetFriendAccountInfo(i)
        if acc and acc.battleTag then
            if acc.bnetAccountID then byId[acc.bnetAccountID] = acc.battleTag end
            byTag[acc.battleTag] = acc.battleTag
            if acc.accountName and acc.accountName ~= "" then

                if byName[acc.accountName] == nil then
                    byName[acc.accountName] = acc.battleTag
                else
                    byName[acc.accountName] = false
                end
            end
        end
    end

    for _, e in ipairs(data.entries) do
        if e.kind == "bnet" and not e.battleTag then
            local tag
            if e.bnetID and byId[e.bnetID] then
                tag = byId[e.bnetID]
            elseif e.pattern and not strfind(e.pattern, "|K", 1, true) then


                if byTag[e.pattern] then
                    tag = e.pattern
                elseif byName[e.pattern] then
                    tag = byName[e.pattern]
                end
            end
            if tag then
                e.battleTag = tag
                e.bnetID = nil
                e.needsRelink = nil



                e.pattern = strmatch(tag, "^([^#]+)") or tag
            else
                e.needsRelink = true
            end
        end
    end
end



function NK:RebuildBnetMap()
    NK.bnetNameMap = NK.bnetNameMap or {}
    wipe(NK.bnetNameMap)
    local data = NK:GetDB()
    if not data then return end

    local anyBnet = false
    for _, e in ipairs(data.entries) do
        if e.kind == "bnet" then anyBnet = true break end
    end
    if not anyBnet then return end
    if not (BNGetNumFriends and C_BattleNet and C_BattleNet.GetFriendAccountInfo) then return end

    local total = BNGetNumFriends() or 0


    if total > 0 then
        for _, e in ipairs(data.entries) do
            if e.kind == "bnet" and not e.battleTag then
                NK:MigrateBnetEntries(data, total)
                break
            end
        end
    end

    local wanted, any = {}, false
    for _, e in ipairs(data.entries) do
        if e.kind == "bnet" and e.battleTag then wanted[e.battleTag] = true; any = true end
    end
    if not any then return end

    for i = 1, total do
        local acc = C_BattleNet.GetFriendAccountInfo(i)
        if acc and acc.battleTag and wanted[acc.battleTag] then
            local ng = (C_BattleNet.GetFriendNumGameAccounts and C_BattleNet.GetFriendNumGameAccounts(i)) or 0
            for g = 1, ng do
                local ga = C_BattleNet.GetFriendGameAccountInfo(i, g)
                if ga and ga.clientProgram == "WoW" and ga.characterName then
                    if ga.realmName and ga.realmName ~= "" then
                        NK.bnetNameMap[NK:Normalize(ga.characterName .. "-" .. ga.realmName)] = acc.battleTag
                    end
                    NK.bnetNameMap[NK:Normalize(ga.characterName)] = acc.battleTag
                end
            end
        end
    end
end


function NK:ScheduleBnetRebuild()
    if NK._bnetRebuildPending then return end
    NK._bnetRebuildPending = true
    C_Timer.After(1, function()
        NK._bnetRebuildPending = false
        local data = NK:GetDB()
        local hasBnet = false
        if data then
            for _, e in ipairs(data.entries) do
                if e.kind == "bnet" then hasBnet = true break end
            end
        end
        if not hasBnet then return end
        NK:RebuildBnetMap()
        NK:RefreshAllFrames()
    end)
end








NK.received = NK.received or {}






local NK_MAX_NICK_LEN = 32
local NK_BADWORDS = {

    "fuck", "shit", "cunt", "bitch", "nigger", "faggot", "retard",
}


function NK:FilterIncoming(nick)
    if type(nick) ~= "string" then return nil, "empty" end
    nick = nick:gsub("^%s+", ""):gsub("%s+$", "")
    if nick == "" then return nil, "empty" end
    if strfind(nick, "|", 1, true) then return nil, "escape" end
    if strfind(nick, "[%z\1-\31]") then return nil, "escape" end
    local len = (DF.UTF8Len and DF:UTF8Len(nick)) or #nick
    if len > NK_MAX_NICK_LEN then return nil, "toolong" end




    local folded = NK:Normalize(nick)
    for token in folded:gmatch("%a+") do
        for _, w in ipairs(NK_BADWORDS) do
            if token == w then return nil, "profanity" end
        end
    end
    return nick
end




local function displaySafe(s)
    s = (type(s) == "string" and s or "?"):gsub("|", "||"):gsub("[%z\1-\31]", "?")
    if #s > 40 then s = s:sub(1, 40) .. "..." end
    return s
end





function NK:AddReceived(fullName, nick, sender)
    if not fullName or fullName == "" then return end
    sender = sender or fullName

    local clean, reason = NK:FilterIncoming(nick)
    local entry
    if clean then
        local data = NK:GetDB()
        local userBlocked = data and data.rejected and data.rejected[NK:Normalize(sender)] or false
        entry = { nick = clean, sender = sender,
                  blocked = userBlocked and true or false,
                  reason = userBlocked and "user" or nil }
    else
        entry = { nick = displaySafe(nick), sender = sender, blocked = true, reason = reason }
    end

    NK.received = NK.received or {}
    local name = strsplit("-", fullName)



    NK.received[NK:Normalize(fullName)] = entry
    if name and name ~= "" then
        local shortKey = NK:Normalize(name)
        local existing = NK.received[shortKey]
        if not existing or existing.sender == entry.sender then
            NK.received[shortKey] = entry
        end
    end

    NK:ScheduleRefresh()
end



function NK:BlockSender(sender)
    local data = NK:GetDB()
    if not data or not sender then return end
    data.rejected = data.rejected or {}
    local key = NK:Normalize(sender)
    data.rejected[key] = true
    for _, e in pairs(NK.received or {}) do
        if e.sender and NK:Normalize(e.sender) == key then
            e.blocked = true
            if not e.reason then e.reason = "user" end
        end
    end
    NK:RefreshAllFrames()
end

function NK:UnblockSender(sender)
    local data = NK:GetDB()
    if not data or not sender then return end
    local key = NK:Normalize(sender)
    if data.rejected then data.rejected[key] = nil end
    for _, e in pairs(NK.received or {}) do
        if e.sender and NK:Normalize(e.sender) == key and e.reason == "user" then
            e.blocked = false
            e.reason = nil
        end
    end
    NK:RefreshAllFrames()
end


function NK:GetReceived(normFull, normName)
    local r = NK.received
    if not r then return nil end
    local e = (normFull and r[normFull]) or r[normName]
    if e and not e.blocked then return e.nick end
    return nil
end




function NK:GetReceivedList()
    local out, seen = {}, {}
    for _, e in pairs(NK.received or {}) do
        if e and not seen[e] then
            seen[e] = true
            tinsert(out, { sender = e.sender, nick = e.nick, blocked = e.blocked, reason = e.reason })
        end
    end
    return out
end


function NK:RemoveReceived(sender)
    if not NK.received or not sender then return end
    for k, e in pairs(NK.received) do
        if e.sender == sender then NK.received[k] = nil end
    end
    NK:RefreshAllFrames()
end
















function NK:NSRTManagingNames()
    return (C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded("NorthernSkyRaidTools"))
        and NSRT and NSRT.Settings
        and NSRT.Settings["GlobalNickNames"]
        and NSRT.Settings["DandersFrames"]
        and true or false
end



function NK:HasPrecedence()
    local data = NK:GetDB()
    if data and data.framePrecedence == "nsrt" and NK:NSRTManagingNames() then
        return false
    end
    return true
end





function NK:GetDisplayName(unit)
    if NK:HasPrecedence() then
        local nick = NK:Resolve(unit)
        if nick then return nick end
        return DF:GetUnitName(unit)
    end
    local raw = UnitName(unit)
    if NSAPI and NSAPI.GetName and raw then
        return NSAPI:GetName(raw, "DandersFrames") or raw
    end
    return raw or unit
end


function NK:ShowConflictPopup()
    if NK._conflictPopup then NK._conflictPopup:Show(); return end

    local L = DF.L
    local theme = (DF.GUI and DF.GUI.GetThemeColor and DF.GUI.GetThemeColor())
        or { r = 0.9, g = 0.55, b = 0.15 }

    local popup = CreateFrame("Frame", "DFNicknameConflictPopup", UIParent, "BackdropTemplate")
    popup:SetSize(490, 250)
    popup:SetPoint("CENTER")
    popup:SetFrameStrata("FULLSCREEN_DIALOG")
    popup:SetFrameLevel(200)
    DF.GUI:CreatePanelBackdrop(popup, { bgAlpha = 0.98, borderColor = { theme.r, theme.g, theme.b, 1 } })
    popup:EnableMouse(true)
    popup:SetMovable(true)
    popup:RegisterForDrag("LeftButton")
    popup:SetScript("OnDragStart", popup.StartMoving)
    popup:SetScript("OnDragStop", popup.StopMovingOrSizing)
    tinsert(UISpecialFrames, "DFNicknameConflictPopup")

    local title = popup:CreateFontString(nil, "OVERLAY", "DFFontNormalLarge")
    title:SetPoint("TOP", 0, -16)
    title:SetText(L["Addon nicknames conflict"])
    title:SetTextColor(1, 0.3, 0.3)

    local warnTex = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\warning.png"
    local lw = popup:CreateTexture(nil, "OVERLAY"); lw:SetSize(18, 18)
    lw:SetPoint("RIGHT", title, "LEFT", -8, 0); lw:SetTexture(warnTex); lw:SetVertexColor(1, 0.3, 0.3)
    local rw = popup:CreateTexture(nil, "OVERLAY"); rw:SetSize(18, 18)
    rw:SetPoint("LEFT", title, "RIGHT", 8, 0); rw:SetTexture(warnTex); rw:SetVertexColor(1, 0.3, 0.3)

    local msg = popup:CreateFontString(nil, "OVERLAY", "DFFontHighlight")
    msg:SetPoint("TOP", title, "BOTTOM", 0, -16)
    msg:SetPoint("LEFT", 28, 0); msg:SetPoint("RIGHT", -28, 0); msg:SetJustifyH("CENTER")
    msg:SetText(L["Both %s and %s are set to show nicknames on your frames.\n\nWhich one should decide the names shown here?"]
        :format("|cffe68c26DandersFrames|r", "|cff6fb1e0Northern Sky Raid Tools|r"))

    local sub = popup:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    sub:SetPoint("TOP", msg, "BOTTOM", 0, -12)
    sub:SetPoint("LEFT", 28, 0); sub:SetPoint("RIGHT", -28, 0); sub:SetJustifyH("CENTER")
    sub:SetText(L["This only changes who controls names on DandersFrames frames - you can change it later in Nicknames settings."])
    sub:SetTextColor(0.7, 0.7, 0.7)

    local function choose(pref)
        local d = NK:GetDB(); if d then d.framePrecedence = pref end
        popup:Hide()
        NK:RefreshAllFrames()
    end

    local function makeButton(text, primary, onClick)
        local b = CreateFrame("Button", nil, popup, "BackdropTemplate")

        if primary then
            DF.GUI:StyleButton(b, { width = 225, height = 42, primary = true })
        else
            DF.GUI:StyleButton(b, { width = 225, height = 42 })
        end
        local t = b:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        t:SetPoint("LEFT", 6, 0); t:SetPoint("RIGHT", -6, 0); t:SetJustifyH("CENTER")
        t:SetWordWrap(true); t:SetText(text); t:SetTextColor(1, 1, 1)
        b:SetScript("OnClick", onClick)
        return b
    end

    local dfBtn = makeButton(L["Use %s nicknames"]:format("DandersFrames"), true, function() choose("self") end)
    dfBtn:SetPoint("BOTTOM", -118, 16)
    local nsBtn = makeButton(L["Use %s nicknames"]:format("Northern Sky Raid Tools"), false, function() choose("nsrt") end)
    nsBtn:SetPoint("BOTTOM", 118, 16)

    NK._conflictPopup = popup
    popup:Show()
end


function NK:CheckConflictPrompt()
    local data = NK:GetDB()
    if not data or not data.enabled then return end
    if data.framePrecedence ~= nil then return end




    local hasAny = (data.entries and #data.entries > 0)
        or (NK.received and next(NK.received) ~= nil)
        or (data.selfNick and data.selfNick ~= "")
    if not hasAny then return end
    if not NK:NSRTManagingNames() then return end
    if InCombatLockdown and InCombatLockdown() then
        if not NK._conflictCombatWatch then
            local f = CreateFrame("Frame")
            f:RegisterEvent("PLAYER_REGEN_ENABLED")
            f:SetScript("OnEvent", function(self)
                self:UnregisterEvent("PLAYER_REGEN_ENABLED")
                NK._conflictCombatWatch = nil
                NK:CheckConflictPrompt()
            end)
            NK._conflictCombatWatch = f
        end
        return
    end
    NK:ShowConflictPopup()
end

function NK:Init()
    if self.initialized then return end
    self.initialized = true

    NK:InstallHook()




    NK:RepairBnetLabels()
    NK:RebuildBnetMap()
    local bf = CreateFrame("Frame")
    bf:RegisterEvent("BN_FRIEND_INFO_CHANGED")
    bf:RegisterEvent("BN_FRIEND_ACCOUNT_ONLINE")
    bf:RegisterEvent("BN_FRIEND_ACCOUNT_OFFLINE")
    bf:RegisterEvent("GROUP_ROSTER_UPDATE")
    bf:SetScript("OnEvent", function() NK:ScheduleBnetRebuild() end)
    NK._bnetEventFrame = bf


    if DF.NicknamesComm then DF.NicknamesComm:Init() end


    NK:RefreshAllFrames()



    if C_Timer then C_Timer.After(3, function() NK:CheckConflictPrompt() end) end
end
