














local FDJ = _G.ForeverDungeonJournal_NS
if not FDJ then return end

local function Plain(v)
    if type(issecretvalue) == "function" and issecretvalue(v) then return nil end
    return v
end




















function FDJ.RouteDropArea(spot, itemID)
    if type(spot) ~= "table" or not spot.mapID then return false end
    if type(FDJ.ROUTE_DROP_KILL) == "table"
        and FDJ.ROUTE_DROP_KILL[string.format("%d|%.4f|%.4f", tonumber(spot.mapID) or 0, tonumber(spot.x) or 0, tonumber(spot.y) or 0)] ~= nil then return true end
    if spot.pickUp or spot.exact then return false end
    return FDJ.RouteDropMobs(itemID) ~= nil
end






function FDJ.RouteDropWanted(questID, firstItem)
    local q = tonumber(questID)
    local out, seen = {}, {}
    if not q then return out end
    local function Try(id)
        id = tonumber(id)
        if not id or seen[id] then return end
        seen[id] = true
        local d = type(FDJ.ROUTE_DROP_ITEMS) == "table" and FDJ.ROUTE_DROP_ITEMS[id]
        if type(d) ~= "table" or #d < 2 then return end
        local have = 0
        if C_Item and type(C_Item.GetItemCount) == "function" then
            local ok, n = pcall(C_Item.GetItemCount, id)
            have = ok and tonumber(Plain(n)) or 0
        end
        if FDJ.RouteItemWanted and FDJ.RouteItemWanted(q, { id, d[1] }, have) then out[#out + 1] = id end
    end
    Try(firstItem)
    local list = type(FDJ.ROUTE_QUEST_ITEMS) == "table" and FDJ.ROUTE_QUEST_ITEMS[q]
    for _, id in ipairs(type(list) == "table" and list or {}) do Try(id) end
    return out
end

function FDJ.RouteDropMobs(itemID)
    local d = tonumber(itemID) and type(FDJ.ROUTE_DROP_ITEMS) == "table" and FDJ.ROUTE_DROP_ITEMS[tonumber(itemID)]
    if type(d) ~= "table" or #d < 2 then return nil end
    local set = {}
    for i = 2, #d do if tonumber(d[i]) then set[tonumber(d[i])] = true end end
    return next(set) and set or nil
end
function FDJ.RouteItemWanted(questID, item, have)
    local itemID = type(item) == "table" and tonumber(item[1]) or nil
    if not itemID then return false end
    if C_QuestLog and type(C_QuestLog.GetQuestObjectives) == "function" and tonumber(questID) then
        local ok, list = pcall(C_QuestLog.GetQuestObjectives, tonumber(questID))
        if ok and type(list) == "table" and #list > 0 then
            local names = {}
            local function Add(n)
                n = Plain(n)
                if type(n) == "string" and n ~= "" then names[#names + 1] = string.lower(n) end
            end
            if C_Item and type(C_Item.GetItemNameByID) == "function" then
                local okN, n = pcall(C_Item.GetItemNameByID, itemID)
                if okN then Add(n) end
            end
            if type(GetItemInfo) == "function" then
                local okN, n = pcall(GetItemInfo, itemID)
                if okN then Add(n) end
            end
            Add(item[2])
            for _, o in ipairs(list) do
                local text = type(o) == "table" and o.type == "item" and Plain(o.text) or nil
                if type(text) == "string" then
                    text = string.lower(text)
                    for _, n in ipairs(names) do
                        if string.find(text, n, 1, true) then
                            if o.finished ~= nil then return not Plain(o.finished) end
                            local need = tonumber(Plain(o.numRequired))
                            if need then return (tonumber(Plain(o.numFulfilled)) or tonumber(have) or 0) < need end
                        end
                    end
                end
            end
        end
    end
    return (tonumber(have) or 0) < (tonumber(item.count) or 1)
end



local FRESH = 5
local function ArrowFlight()





    local arrow = _G.ForeverDungeonJournalArrow
    if not (arrow and arrow.IsShown and arrow:IsShown()) or arrow.fdjHidden then return nil end
    if not (FDJ.WaypointArrowTarget and FDJ.WaypointArrowTarget()) then return nil end
    local fly = FDJ.arrowFly
    local at = tonumber(FDJ.arrowFlyAt) or 0
    local now = (GetTime and GetTime()) or 0
    if type(fly) ~= "table" or now - at > FRESH then return nil end
    return fly
end
local function Same(a, b)
    return type(a) == "string" and type(b) == "string" and a:lower() == b:lower()
end
local function TakeArrowFlight()
    local fly = ArrowFlight()
    if not fly then return end
    if type(NumTaxiNodes) ~= "function" or type(TaxiNodeName) ~= "function" or type(TakeTaxiNode) ~= "function" then return end
    local okN, count = pcall(NumTaxiNodes)
    local pick
    for i = 1, (okN and tonumber(count)) or 0 do
        local okName, name = pcall(TaxiNodeName, i)
        name = okName and Plain(name) or nil
        local reachable = true
        if type(TaxiNodeGetType) == "function" then
            local okT, kind = pcall(TaxiNodeGetType, i)
            reachable = okT and kind == "REACHABLE"
        end
        if reachable and type(name) == "string" then


            if Same(name, fly.node) then pick = i break end
            if not pick and type(fly.name) == "string" and fly.name ~= ""
                and name:lower():sub(1, #fly.name) == fly.name:lower() then pick = i end
        end
    end
    if not pick then return end
    FDJ.TakeRouteFlight(pick)
end







local lastFlight
function FDJ.TakeRouteFlight(index)
    if type(index) ~= "number" or type(TakeTaxiNode) ~= "function" then return end
    if type(GetNumRoutes) == "function" then pcall(GetNumRoutes, index) end
    lastFlight = { index = index, at = (GetTime and GetTime()) or 0, tries = ((lastFlight and lastFlight.index == index and lastFlight.tries) or 0) + 1 }
    pcall(TakeTaxiNode, index)
end
local function NoPath(message)
    local f = lastFlight
    if not f or f.tries >= 2 then return end
    local text = type(ERR_TAXINOSUCHPATH) == "string" and ERR_TAXINOSUCHPATH or "There is no direct path to that destination!"
    if message ~= text then return end
    if ((GetTime and GetTime()) or 0) - f.at > 2 then return end
    local retry = function()
        local okN, count = pcall(NumTaxiNodes)
        if okN and (tonumber(count) or 0) >= f.index then FDJ.TakeRouteFlight(f.index) end
    end
    if C_Timer and C_Timer.After then C_Timer.After(0.2, retry) else retry() end
end




local function RouteQuests()
    local take, turn = {}, {}
    if type(FDJ.ChainAutoQuests) == "function" then
        local ok, chainTake, chainTurn = pcall(FDJ.ChainAutoQuests)
        if ok then
            for id in pairs(type(chainTake) == "table" and chainTake or {}) do take[id] = true end
            for id in pairs(type(chainTurn) == "table" and chainTurn or {}) do turn[id] = true end
        end
    end
    if type(FDJ.IsRouteOn) ~= "function" or type(FDJ.RouteTasks) ~= "function" then return take, turn end
    for _, name in ipairs(FDJ.ORDER or {}) do
        local okOn, on = pcall(FDJ.IsRouteOn, name)
        if okOn and on then
            local ok, tasks = pcall(FDJ.RouteTasks, name)
            for _, task in ipairs((ok and type(tasks) == "table") and tasks or {}) do
                local kind, id = tostring(task.id):match("^(%a+):(%d+)$")
                id = tonumber(id)
                if id then
                    if kind == "take" then take[id] = true else turn[id] = true end
                end
            end
        end
    end
    return take, turn
end
local function AnyRoute()
    if type(FDJ.ChainAutoQuests) == "function" then
        local ok, chainTake, chainTurn = pcall(FDJ.ChainAutoQuests)
        if ok and ((type(chainTake) == "table" and next(chainTake)) or (type(chainTurn) == "table" and next(chainTurn))) then return true end
    end
    if type(FDJ.IsRouteOn) ~= "function" then return false end
    for _, name in ipairs(FDJ.ORDER or {}) do
        local ok, on = pcall(FDJ.IsRouteOn, name)
        if ok and on then return true end
    end
    return false
end
local function CurrentQuest()
    if type(GetQuestID) ~= "function" then return nil end
    local ok, id = pcall(GetQuestID)
    return ok and tonumber(Plain(id)) or nil
end



local function Gossip()
    if not AnyRoute() then return end
    local take, turn = RouteQuests()
    local G = C_GossipInfo
    if type(G) ~= "table" then return end
    if type(G.GetActiveQuests) == "function" and type(G.SelectActiveQuest) == "function" then
        local ok, list = pcall(G.GetActiveQuests)
        for _, q in ipairs((ok and type(list) == "table") and list or {}) do
            local id = tonumber(Plain(q.questID))
            if id and turn[id] and q.isComplete then pcall(G.SelectActiveQuest, id) return end
        end
    end
    if type(G.GetAvailableQuests) == "function" and type(G.SelectAvailableQuest) == "function" then
        local ok, list = pcall(G.GetAvailableQuests)
        for _, q in ipairs((ok and type(list) == "table") and list or {}) do
            local id = tonumber(Plain(q.questID))
            if id and take[id] then pcall(G.SelectAvailableQuest, id) return end
        end
    end
end


local function Greeting()
    if not AnyRoute() then return end
    local take, turn = RouteQuests()
    if type(GetNumActiveQuests) == "function" and type(SelectActiveQuest) == "function" and type(GetActiveQuestID) == "function" then
        local ok, n = pcall(GetNumActiveQuests)
        for i = 1, (ok and tonumber(n)) or 0 do
            local okID, id = pcall(GetActiveQuestID, i)
            id = okID and tonumber(Plain(id)) or nil
            local complete = true
            if type(GetActiveTitle) == "function" then
                local okT, _, isComplete = pcall(GetActiveTitle, i)
                if okT and isComplete == false then complete = false end
            end
            if id and turn[id] and complete then pcall(SelectActiveQuest, i) return end
        end
    end
    if type(GetNumAvailableQuests) == "function" and type(SelectAvailableQuest) == "function" and type(GetAvailableQuestInfo) == "function" then
        local ok, n = pcall(GetNumAvailableQuests)
        for i = 1, (ok and tonumber(n)) or 0 do
            local okInfo, _, _, _, _, id = pcall(GetAvailableQuestInfo, i)
            id = okInfo and tonumber(Plain(id)) or nil
            if id and take[id] then pcall(SelectAvailableQuest, i) return end
        end
    end
end






local ESCORTS = {
    [155] = true,
    [2904] = true,
    [1144] = true,
    [3525] = true,
    [4322] = true,
    [4121] = true,
}
local function InGroup()
    if type(IsInGroup) == "function" then
        local ok, yes = pcall(IsInGroup)
        if ok then return yes and true or false end
    end
    if type(GetNumGroupMembers) == "function" then
        local ok, n = pcall(GetNumGroupMembers)
        if ok then return (tonumber(n) or 0) > 0 end
    end
    if type(GetNumPartyMembers) == "function" then
        local ok, n = pcall(GetNumPartyMembers)
        if ok and (tonumber(n) or 0) > 0 then return true end
    end
    if type(GetNumRaidMembers) == "function" then
        local ok, n = pcall(GetNumRaidMembers)
        if ok and (tonumber(n) or 0) > 0 then return true end
    end
    return false
end

local function Detail()
    local id = CurrentQuest()
    if not id then return end
    local take = RouteQuests()
    if ESCORTS[id] and InGroup() then return end
    if take[id] and type(AcceptQuest) == "function" then pcall(AcceptQuest) end
end

local function Progress()
    local id = CurrentQuest()
    if not id then return end
    local _, turn = RouteQuests()
    if not turn[id] then return end
    local ok, ready = pcall(IsQuestCompletable)
    if ok and ready and type(CompleteQuest) == "function" then pcall(CompleteQuest) end
end








local choiceIDs
local function JournalChoice(id)
    local f = type(FDJ.PREREQ_REWARD_ITEMS_FALLBACK) == "table" and FDJ.PREREQ_REWARD_ITEMS_FALLBACK[id]
    if type(f) == "table" and f.choice == true and type(f.items) == "table" and #f.items > 1 then return true end
    if not choiceIDs then
        choiceIDs = {}
        for _, dungeon in pairs(type(FDJ.DB) == "table" and FDJ.DB or {}) do
            for _, q in ipairs(type(dungeon) == "table" and type(dungeon.quests) == "table" and dungeon.quests or {}) do
                if type(q) == "table" and tonumber(q.id) and q.rewardChoice and type(q.rewardItems) == "table" and #q.rewardItems > 1 then
                    choiceIDs[tonumber(q.id)] = true
                end
            end
        end
    end
    return choiceIDs[id] == true
end

local function Complete()
    local id = CurrentQuest()
    if not id then return end
    local _, turn = RouteQuests()
    if not turn[id] or type(GetQuestReward) ~= "function" then return end
    if JournalChoice(id) then return end
    local ok, choices = pcall(GetNumQuestChoices)
    choices = (ok and tonumber(choices)) or 0
    if choices > 1 then return end
    pcall(GetQuestReward, choices)
end


local function Wants(key)
    return type(ForeverDungeonJournalDB) == "table" and ForeverDungeonJournalDB[key] == true
end
local watch = CreateFrame("Frame")
for _, event in ipairs({ "TAXIMAP_OPENED", "GOSSIP_SHOW", "QUEST_GREETING", "QUEST_DETAIL", "QUEST_PROGRESS", "QUEST_COMPLETE", "UI_ERROR_MESSAGE", "TAXIMAP_CLOSED" }) do
    pcall(watch.RegisterEvent, watch, event)
end
watch:SetScript("OnEvent", function(_, event, a1, a2)
    if event == "TAXIMAP_OPENED" then
        lastFlight = nil
        if Wants("autoRouteFlights") then pcall(TakeArrowFlight) end
    elseif event == "UI_ERROR_MESSAGE" then pcall(NoPath, type(a2) == "string" and a2 or a1)
    elseif event == "TAXIMAP_CLOSED" then lastFlight = nil
    elseif not Wants("autoRouteQuests") then return
    elseif event == "GOSSIP_SHOW" then pcall(Gossip)
    elseif event == "QUEST_GREETING" then pcall(Greeting)
    elseif event == "QUEST_DETAIL" then pcall(Detail)
    elseif event == "QUEST_PROGRESS" then pcall(Progress)
    elseif event == "QUEST_COMPLETE" then pcall(Complete)
    end
end)
FDJ.RouteAutoQuests = RouteQuests
FDJ.RouteAutoEscorts = ESCORTS
