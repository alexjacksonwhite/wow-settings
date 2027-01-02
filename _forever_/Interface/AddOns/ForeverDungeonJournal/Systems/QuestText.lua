






local FDJ = _G.ForeverDungeonJournal_NS
if not FDJ then return end

local NAME_TOKEN = "\001N"

local function Secret(v) return type(issecretvalue) == "function" and issecretvalue(v) end
local function Str(v) return type(v) == "string" and not Secret(v) and v ~= "" and v or nil end






function FDJ.ObjectiveLineOverride(questID, text, finished)
    local o = questID and FDJ.OBJECTIVE_LINE_OVERRIDES and FDJ.OBJECTIVE_LINE_OVERRIDES[questID]
    if type(o) ~= "table" or type(text) ~= "string" then return text, finished end
    if not string.lower(text):find(o.match, 1, true) then return text, finished end
    local done = finished == true or (FDJ.IsQuestFinished and FDJ.IsQuestFinished(questID)) or false
    return (done and "1/1 " or "0/1 ") .. o.text, done
end

function FDJ.ObjectiveLineMissing(questID)
    local o = questID and FDJ.OBJECTIVE_LINE_OVERRIDES and FDJ.OBJECTIVE_LINE_OVERRIDES[questID]
    if type(o) ~= "table" then return nil end
    return FDJ.ObjectiveLineOverride(questID, o.match, false)
end

local function Locale() return (GetLocale and GetLocale()) or "enUS" end

local function Store()
    ForeverDungeonJournalDB = ForeverDungeonJournalDB or {}
    local all = ForeverDungeonJournalDB.questText
    if type(all) ~= "table" then all = {}; ForeverDungeonJournalDB.questText = all end
    local loc = Locale()
    all[loc] = all[loc] or {}
    return all[loc]
end

local function PlayerName()
    local ok, name = pcall(UnitName, "player")
    return ok and Str(name) or nil
end

local function Tokenize(text)
    local name = PlayerName()
    if not text or not name then return text end
    return (text:gsub(name:gsub("(%W)", "%%%1"), NAME_TOKEN))
end

local function Detokenize(text)
    if not text then return nil end
    local name = PlayerName() or ""
    return (text:gsub(NAME_TOKEN, (name:gsub("%%", "%%%%"))))
end

local function Save(questID, objective, description)
    questID = tonumber(questID)
    if not questID or questID <= 0 then return end
    objective, description = Str(objective), Str(description)
    if not objective and not description then return end
    local entry = Store()[questID] or {}
    if objective then entry.o = Tokenize(objective) end
    if description then entry.d = Tokenize(description) end
    Store()[questID] = entry
end


local function ScanLog()
    if not (C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo) then return end
    if type(GetQuestLogQuestText) ~= "function" then return end
    local okN, n = pcall(C_QuestLog.GetNumQuestLogEntries)
    if not okN or type(n) ~= "number" then return end
    for i = 1, n do
        local ok, info = pcall(C_QuestLog.GetInfo, i)
        if ok and type(info) == "table" and not info.isHeader and type(info.questID) == "number" and info.questID > 0 then
            local ok2, desc, obj = pcall(GetQuestLogQuestText, i)
            if ok2 then Save(info.questID, obj, desc) end
            if FDJ.LearnQuestID then pcall(FDJ.LearnQuestID, info.questID, info.title) end
        end
    end
end

local pending = false
local function ScanSoon()
    if pending then return end
    pending = true
    local function run() pending = false; pcall(ScanLog) end
    if C_Timer and C_Timer.After then C_Timer.After(1, run) else run() end
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("QUEST_DETAIL")
events:RegisterEvent("QUEST_ACCEPTED")
events:RegisterEvent("QUEST_LOG_UPDATE")
events:SetScript("OnEvent", function(_, event)
    if event == "QUEST_DETAIL" then
        pcall(function()
            local id = GetQuestID and GetQuestID()
            Save(id, GetObjectiveText and GetObjectiveText(), GetQuestText and GetQuestText())
            if FDJ.LearnQuestID then FDJ.LearnQuestID(id, GetTitleText and GetTitleText()) end
        end)
    else
        ScanSoon()
    end
end)


local function Learned(questID)
    if not questID then return nil end


    if FDJ.CanUseClientLocalizedText and not FDJ.CanUseClientLocalizedText() then return nil end
    local entry = Store()[tonumber(questID)]
    if not entry then return nil end
    return Detokenize(entry.o), Detokenize(entry.d)
end
FDJ.LearnedQuestText = Learned







function FDJ.ObjectiveDone(questID, i, objective)
    if type(objective) == "table" and objective.finished == true then return true end
    if not (questID and i and C_QuestLog and C_QuestLog.GetLogIndexForQuestID) then return false end
    if type(GetQuestLogLeaderBoard) ~= "function" then return false end
    local okI, index = pcall(C_QuestLog.GetLogIndexForQuestID, questID)
    if not okI or type(index) ~= "number" or index <= 0 then return false end
    local ok, _, _, finished = pcall(GetQuestLogLeaderBoard, i, index)
    return ok and (finished == true or finished == 1)
end
function FDJ.ObjectiveDoneText(text, done)
    if not done or type(text) ~= "string" or text:find("%d+%s*/%s*%d+") then return text end
    local word = type(COMPLETE) == "string" and COMPLETE or "Complete"
    if text:find(word, 1, true) then return text end
    return text .. " (" .. word .. ")"
end

local function ProgressLines(questID)
    if not (questID and C_QuestLog and C_QuestLog.GetLogIndexForQuestID and C_QuestLog.GetQuestObjectives) then return nil end
    local okI, index = pcall(C_QuestLog.GetLogIndexForQuestID, questID)
    if not okI or type(index) ~= "number" or index <= 0 then return nil end
    local ok, objectives = pcall(C_QuestLog.GetQuestObjectives, questID)
    if ok and type(objectives) == "table" and #objectives == 0 then

        local text, done = FDJ.ObjectiveLineMissing(questID)
        if text then return done and ("|cff6e5c40" .. text .. "|r") or text end
    end
    if not ok or type(objectives) ~= "table" or #objectives == 0 then return nil end

    local own = FDJ.LocalizeObjectives and FDJ.LocalizeObjectives(questID, objectives, nil, true)
    if own then
        local translated = {}
        for _, line in ipairs(own) do
            translated[#translated + 1] = line[2] and ("|cff6e5c40" .. line[1] .. "|r") or line[1]
        end
        return #translated > 0 and table.concat(translated, "\n") or nil
    end
    local lines = {}
    for i, o in ipairs(objectives) do
        local text = type(o) == "table" and Str(o.text)
        if text then
            local finished = FDJ.ObjectiveDone(questID, i, o)
            text, finished = FDJ.ObjectiveLineOverride(questID, text, finished)
            text = FDJ.ObjectiveDoneText(text, finished)

            lines[#lines + 1] = finished and ("|cff6e5c40" .. text .. "|r") or text
        end
    end
    return #lines > 0 and table.concat(lines, "\n") or nil
end



function FDJ.QuestPageText(questID, fallbackObjective)
    local obj, desc = Learned(questID)
    local text = obj or fallbackObjective or ""
    local progress = ProgressLines(questID)
    if progress then text = (text ~= "" and (text .. "\n\n") or "") .. progress end
    return text, desc
end


function FDJ.PlaceQuestDescription(frame, desc, y, placeHeader)
    local header, body = frame.questDescHeader, frame.questDescText
    if not header or not body then return y end


    if true or not desc or desc == "" then
        header:Hide(); body:Hide()
        return y
    end
    y = placeHeader(header, y)
    body:ClearAllPoints()
    body:SetPoint("TOPLEFT", frame.questDetailContent, "TOPLEFT", 0, -y)
    body:SetWidth(frame.questDetailText:GetWidth() or 360)
    body:SetText(desc)
    body:SetTextColor(0.10, 0.065, 0.025)
    body:Show()
    return y + (body:GetStringHeight() or 30) + 13
end

function FDJ.HideQuestDescription(frame)
    if frame and frame.questDescHeader then frame.questDescHeader:Hide() end
    if frame and frame.questDescText then frame.questDescText:Hide() end
end









do
    local column = {}
    for i, loc in ipairs(FDJ.OBJECTIVE_NAME_LOCALES or {}) do column[loc] = i end


    local SLAIN = { enUS = "%s slain", deDE = "%s getötet", koKR = "%s 처치", ruRU = "%s – убито", zhCN = "消灭%s", zhTW = "殺死%s" }



    local patterns = {}
    local function Pattern(key)
        if patterns[key] ~= nil then return patterns[key] or nil end
        local fmt = _G[key]
        if type(fmt) ~= "string" or Secret(fmt) then patterns[key] = false return nil end
        fmt = fmt:gsub("|4[^;]*;", "\001")
        local out, order, auto, i = { "^" }, {}, 0, 1
        while i <= #fmt do
            local c = fmt:sub(i, i)
            if c == "%" then
                local pos, kind, len = fmt:match("^%%(%d)%$([sd])()", i)
                if not pos then
                    kind = fmt:match("^%%([sd])", i)
                    if kind then auto, pos, len = auto + 1, auto + 1, i + 2 end
                else
                    pos = tonumber(pos)
                end
                if kind then
                    out[#out + 1] = kind == "s" and "(.-)" or "(%d+)"
                    order[#order + 1] = pos
                    i = len
                else
                    out[#out + 1] = "%%"
                    i = i + 1
                end
            elseif c == "\001" then
                out[#out + 1] = ".-"
                i = i + 1
            else
                out[#out + 1] = c:find("[%^%$%(%)%%%.%[%]%*%+%-%?]") and ("%" .. c) or c
                i = i + 1
            end
        end
        out[#out + 1] = "$"
        local p = { table.concat(out), order }
        patterns[key] = p
        return p
    end
    local KEYS = { monster = "QUEST_MONSTERS_KILLED", item = "QUEST_ITEMS_NEEDED", object = "QUEST_OBJECTS_FOUND" }

    local function Split(text, kind)
        local order = { KEYS[kind], "QUEST_MONSTERS_KILLED", "QUEST_ITEMS_NEEDED", "QUEST_OBJECTS_FOUND" }
        for _, key in ipairs(order) do
            local p = key and Pattern(key)
            if p then
                local got = { text:match(p[1]) }
                if #got == #p[2] and #got > 0 then
                    local args = {}
                    for n, pos in ipairs(p[2]) do args[pos] = got[n] end
                    if args[1] and tonumber(args[2]) and tonumber(args[3]) then
                        return args[1], tonumber(args[2]), tonumber(args[3]), key == "QUEST_MONSTERS_KILLED"
                    end
                end
            end
        end
        local done, needed, name = text:match("^(%d+)%s*/%s*(%d+)%s+(.+)$")
        if name then return name, tonumber(done), tonumber(needed), false end
        name, done, needed = text:match("^(.-)%s*[:：]%s*(%d+)%s*/%s*(%d+)$")
        if name and name ~= "" then return name, tonumber(done), tonumber(needed), false end
        return nil
    end


    local reverse = {}
    local function English(name, client)
        if client == "enUS" then return FDJ.OBJECTIVE_NAMES and FDJ.OBJECTIVE_NAMES[name] and name or nil end
        local col = column[client]
        if not col or not FDJ.OBJECTIVE_NAMES then return nil end
        local index = reverse[client]
        if not index then
            index = {}
            for english, row in pairs(FDJ.OBJECTIVE_NAMES) do
                if row[col] then index[row[col]] = english end
            end
            reverse[client] = index
        end

        return index[name] or (FDJ.OBJECTIVE_NAMES[name] and name) or nil
    end


    local function Unslain(name, client)
        local before, after = (SLAIN[client] or ""):match("^(.-)%%s(.*)$")
        if not before then return nil end
        local function Esc(s) return (s:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")) end
        local bare = name:match("^" .. Esc(before) .. "%s*(.-)%s*" .. Esc(after) .. "$")
        return bare and bare ~= "" and bare ~= name and bare or nil
    end
    local function Localized(english, target)
        if target == "enUS" then return english end
        local row = FDJ.OBJECTIVE_NAMES and FDJ.OBJECTIVE_NAMES[english]
        local col = column[target]
        if not row or not col then return nil end

        return row[col] or english
    end






    function FDJ.LocalizeObjectives(questID, objectives, goal, onPage)
        if not FDJ.CanUseClientLocalizedText or FDJ.CanUseClientLocalizedText() then return nil end
        if type(objectives) ~= "table" then return nil end
        local target = (FDJ.GetLanguage and FDJ.GetLanguage()) or "enUS"
        local client = (FDJ.GetClientLanguage and FDJ.GetClientLanguage()) or "enUS"
        local out, worded, wordedDone = {}, false, true
        for _, o in ipairs(objectives) do
            local text = type(o) == "table" and Str(o.text) or nil
            if text then
                local finished = o.finished == true
                local name, done, needed, slain = Split(text, o.type)
                if name then
                    local english = English(name, client)
                    if not english then
                        local bare = Unslain(name, client)
                        english = bare and English(bare, client)
                        slain = slain or english ~= nil
                    end
                    local localized = english and Localized(english, target)
                    if localized then
                        done = (type(o.numFulfilled) == "number" and not Secret(o.numFulfilled)) and o.numFulfilled or done
                        needed = (type(o.numRequired) == "number" and not Secret(o.numRequired)) and o.numRequired or needed
                        if o.type == "monster" or slain then localized = (SLAIN[target] or "%s"):format(localized) end
                        text = done .. "/" .. needed .. " " .. localized
                    end
                    out[#out + 1] = { text, finished }
                else
                    worded = true
                    wordedDone = wordedDone and finished
                    out[#out + 1] = { text, finished, worded = true }
                end
            end
        end
        if not worded then return out end
        local translated
        if target == "enUS" then
            translated = goal
        elseif FDJ.LocalizeQuestField then
            translated = FDJ.LocalizeQuestField(questID, "objective", nil)
        end
        if type(translated) ~= "string" or translated == "" then return out end
        local kept, placed = {}, false
        for _, line in ipairs(out) do
            if not line.worded then
                kept[#kept + 1] = line
            elseif not placed and not onPage then
                placed = true
                kept[#kept + 1] = { translated, wordedDone }
            end
        end
        return kept
    end
end










do
    local PAGE = FDJ.SLEEPING_BAG_PAGE
    local ITEM = FDJ.SLEEPING_BAG_ITEM or 211527
    local QUEST = 79976
    local ICON = "Interface\\Icons\\INV_Misc_Bag_BigBagofEnchantments"
    local MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
    local GLOW = "Interface\\AddOns\\ForeverDungeonJournal\\Media\\TickGlow"
    if PAGE and FDJ.DB and FDJ.DB[PAGE] then
        local strings = {
            enUS = { SLEEPING_BAG = "Sleeping Bag", SLEEPING_BAG_TITLE = "Cozy Sleeping Bag",
                SLEEPING_BAG_HOW = "How to get Sleeping Bag", SLEEPING_BAG_HIDE_TIP = "Right-click to hide", SLEEPING_BAG_HIDE = "Hide" },
            deDE = { SLEEPING_BAG = "Schlafsack", SLEEPING_BAG_TITLE = "Gemütlicher Schlafsack",
                SLEEPING_BAG_HOW = "So bekommst du den Schlafsack", SLEEPING_BAG_HIDE_TIP = "Rechtsklick zum Ausblenden", SLEEPING_BAG_HIDE = "Ausblenden" },
            frFR = { SLEEPING_BAG = "Sac de couchage", SLEEPING_BAG_TITLE = "Sac de couchage douillet",
                SLEEPING_BAG_HOW = "Comment obtenir le sac de couchage", SLEEPING_BAG_HIDE_TIP = "Clic droit pour masquer", SLEEPING_BAG_HIDE = "Masquer" },
            esES = { SLEEPING_BAG = "Saco de dormir", SLEEPING_BAG_TITLE = "Saco de dormir acogedor",
                SLEEPING_BAG_HOW = "Cómo conseguir el saco de dormir", SLEEPING_BAG_HIDE_TIP = "Clic derecho para ocultar", SLEEPING_BAG_HIDE = "Ocultar" },
            itIT = { SLEEPING_BAG = "Sacco a pelo", SLEEPING_BAG_TITLE = "Sacco a pelo accogliente",
                SLEEPING_BAG_HOW = "Come ottenere il sacco a pelo", SLEEPING_BAG_HIDE_TIP = "Clic destro per nascondere", SLEEPING_BAG_HIDE = "Nascondi" },
            ptBR = { SLEEPING_BAG = "Saco de dormir", SLEEPING_BAG_TITLE = "Saco de dormir aconchegante",
                SLEEPING_BAG_HOW = "Como conseguir o saco de dormir", SLEEPING_BAG_HIDE_TIP = "Clique com o botão direito para ocultar", SLEEPING_BAG_HIDE = "Ocultar" },
            ruRU = { SLEEPING_BAG = "Спальный мешок", SLEEPING_BAG_TITLE = "Уютный спальный мешок",
                SLEEPING_BAG_HOW = "Как получить спальный мешок", SLEEPING_BAG_HIDE_TIP = "Правый клик — скрыть", SLEEPING_BAG_HIDE = "Скрыть" },
            koKR = { SLEEPING_BAG = "침낭", SLEEPING_BAG_TITLE = "아늑한 침낭",
                SLEEPING_BAG_HOW = "침낭 얻는 방법", SLEEPING_BAG_HIDE_TIP = "우클릭하여 숨기기", SLEEPING_BAG_HIDE = "숨기기" },
            zhCN = { SLEEPING_BAG = "睡袋", SLEEPING_BAG_TITLE = "舒适的睡袋",
                SLEEPING_BAG_HOW = "如何获得睡袋", SLEEPING_BAG_HIDE_TIP = "右键点击隐藏", SLEEPING_BAG_HIDE = "隐藏" },
            zhTW = { SLEEPING_BAG = "睡袋", SLEEPING_BAG_TITLE = "舒適的睡袋",
                SLEEPING_BAG_HOW = "如何獲得睡袋", SLEEPING_BAG_HIDE_TIP = "右鍵點擊隱藏", SLEEPING_BAG_HIDE = "隱藏" },
        }
        for locale, entries in pairs(strings) do
            local t = FDJ.Locales and FDJ.Locales[locale]
            if t then
                for key, value in pairs(entries) do
                    if t[key] == nil then t[key] = value end
                end
            end
        end

        local function L(key)
            return FDJ.L and FDJ.L(key) or key
        end
        local function Plain(v)
            if type(issecretvalue) == "function" and issecretvalue(v) then return nil end
            return v
        end



        local function Title()
            if FDJ.CanUseClientLocalizedText and FDJ.CanUseClientLocalizedText() then
                local get = (C_Item and C_Item.GetItemNameByID) or GetItemInfo
                if type(get) == "function" then
                    local ok, name = pcall(get, ITEM)
                    name = ok and Plain(name) or nil
                    if type(name) == "string" and name ~= "" then return name end
                end
            end
            return L("SLEEPING_BAG_TITLE")
        end
        local baseName = FDJ.LocalizeDungeonName
        FDJ.LocalizeDungeonName = function(name, ...)
            if name == PAGE then return Title() end
            if baseName then return baseName(name, ...) end
            return name
        end


        local function Resolve()
            if not FDJ.SetSleepingBagFaction or type(UnitFactionGroup) ~= "function" then return end
            local ok, faction = pcall(UnitFactionGroup, "player")
            faction = ok and Plain(faction) or nil
            if faction == "Horde" or faction == "Alliance" then FDJ.SetSleepingBagFaction(faction) end
        end
        Resolve()
        local events = CreateFrame("Frame")
        events:RegisterEvent("PLAYER_LOGIN")
        events:SetScript("OnEvent", function()
            Resolve()
            if C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, ITEM) end
        end)



        function FDJ.OpenSleepingBagChain()
            if not FDJ.OpenQuestChain then return end
            local stepID
            for _, step in ipairs((FDJ.QUEST_PREREQ_CHAINS and FDJ.QUEST_PREREQ_CHAINS[QUEST]) or {}) do
                if type(step) == "table" and type(step.id) == "number"
                    and not (FDJ.QuestTurnedIn and FDJ.QuestTurnedIn(step.id)) then
                    stepID = step.id
                    break
                end
            end
            FDJ.OpenQuestChain(PAGE, QUEST, stepID)
        end



        local function HasBag()
            if FDJ.QuestTurnedIn and FDJ.QuestTurnedIn(QUEST) then return true end
            local count
            if C_Item and C_Item.GetItemCount then
                local ok, n = pcall(C_Item.GetItemCount, ITEM, true)
                if ok then count = Plain(n) end
            end
            if count == nil and GetItemCount then
                local ok, n = pcall(GetItemCount, ITEM, true)
                if ok then count = Plain(n) end
            end
            return type(count) == "number" and count > 0
        end
        FDJ.HasSleepingBag = HasBag








        function FDJ.IsSleepingBagHidden()
            local v = ForeverDungeonJournalDB and ForeverDungeonJournalDB.hideSleepingBag
            if v == true then return true end
            if v == false then return false end
            return HasBag() and true or false
        end

        local function Wanted(b)
            return b and b.fdjPlaced == true and not FDJ.IsSleepingBagHidden()
        end

        local menu
        local lastHidden

        local function RefreshOptions()
            lastHidden = FDJ.IsSleepingBagHidden()
            local settings = _G.ForeverDungeonJournalSettings
            if settings and settings:IsShown() then
                local onShow = settings:GetScript("OnShow")
                if onShow then pcall(onShow, settings) end
            end
        end
        function FDJ.SetSleepingBagHidden(hidden)
            ForeverDungeonJournalDB = ForeverDungeonJournalDB or {}

            if hidden then
                ForeverDungeonJournalDB.hideSleepingBag = true
            elseif HasBag() then
                ForeverDungeonJournalDB.hideSleepingBag = false
            else
                ForeverDungeonJournalDB.hideSleepingBag = nil
            end
            local frame = _G.ForeverDungeonJournalFrame
            local b = frame and frame.sleepingBagButton
            if b then b:SetShown(Wanted(b)) end
            if menu then menu:Hide() end
            RefreshOptions()
        end



        local function Same(a, spot)
            return type(a) == "table" and a.mapID == spot.mapID
                and math.abs((tonumber(a.x) or -1) - spot.x) < 0.0005
                and math.abs((tonumber(a.y) or -1) - spot.y) < 0.0005
        end
        local function OnPage(loc, spot)
            return Same(loc.map, spot) or Same(loc.startMap, spot) or Same(loc.turninMap, spot)
        end
        function FDJ.IsSleepingBagSpot(spot)
            if type(spot) ~= "table" or not spot.mapID then return false end
            local x, y = tonumber(spot.x), tonumber(spot.y)
            if not x or not y then return false end
            spot = { mapID = spot.mapID, x = x, y = y }
            for _, quest in ipairs((FDJ.DB[PAGE] and FDJ.DB[PAGE].quests) or {}) do
                if type(quest) == "table" and OnPage(quest, spot) then return true end
            end
            local details = FDJ.QUEST_PREREQ_DETAILS or {}
            local ids = { 79007, 79008 }
            for _, step in ipairs((FDJ.QUEST_PREREQ_CHAINS and FDJ.QUEST_PREREQ_CHAINS[QUEST]) or {}) do
                if type(step) == "table" then ids[#ids + 1] = step.id end
            end
            for _, id in ipairs(ids) do
                if type(details[id]) == "table" and OnPage(details[id], spot) then return true end
            end
            return false
        end


        local function ShowMenu(anchor)
            if not menu then
                menu = CreateFrame("Frame", "ForeverDungeonJournalSleepingBagMenu", UIParent, "BackdropTemplate")
                menu:SetFrameStrata("FULLSCREEN_DIALOG")
                menu:EnableMouse(true)
                menu:SetBackdrop({
                    bgFile = "Interface\\Buttons\\WHITE8X8",
                    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
                    edgeSize = 12,
                    insets = { left = 3, right = 3, top = 3, bottom = 3 },
                })
                menu:SetBackdropColor(0.055, 0.05, 0.043, 0.98)
                menu:SetBackdropBorderColor(0.57, 0.43, 0.20, 1)
                local item = CreateFrame("Button", nil, menu)
                item:SetPoint("TOPLEFT", 5, -5)
                item:SetPoint("RIGHT", -5, 0)
                item:SetHeight(20)
                item:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
                item.text = item:CreateFontString(nil, "OVERLAY", "ForeverDJ_GameFontHighlight")
                item.text:SetPoint("LEFT", 6, 0)
                item:SetScript("OnClick", function()
                    menu:Hide()


                    if FDJ.OpenSettingsAt then FDJ.OpenSettingsAt("OPT_SHOW_SLEEPING_BAG") else FDJ.SetSleepingBagHidden(true) end
                end)
                menu.hide = item

                menu:SetScript("OnUpdate", function(self, elapsed)
                    if self:IsMouseOver() or (self.fdjAnchor and self.fdjAnchor:IsMouseOver()) then
                        self.fdjAway = 0
                    else
                        self.fdjAway = (self.fdjAway or 0) + elapsed
                        if self.fdjAway > 0.6 then self:Hide() end
                    end
                end)
            end
            menu.hide.text:SetText(L("SLEEPING_BAG_HIDE"))
            menu:SetSize(math.max(110, (menu.hide.text:GetStringWidth() or 0) + 24), 30)
            menu.fdjAnchor = anchor
            menu.fdjAway = 0
            menu:ClearAllPoints()
            menu:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 4, -2)
            menu:Show()
            if GameTooltip then GameTooltip:Hide() end
        end


        local function BagIcon()
            local icon
            if C_Item and C_Item.GetItemIconByID then
                local ok, v = pcall(C_Item.GetItemIconByID, ITEM)
                if ok then icon = Plain(v) end
            end
            if not icon and GetItemIcon then
                local ok, v = pcall(GetItemIcon, ITEM)
                if ok then icon = Plain(v) end
            end
            return icon or ICON
        end

        local function Build(frame)
            local home = frame.homePanel
            local b = CreateFrame("Button", nil, home)
            frame.sleepingBagButton = b
            b:SetSize(40, 40)
            b:SetFrameLevel(home:GetFrameLevel() + 5)
            b:RegisterForClicks("LeftButtonUp", "RightButtonUp")


            b.halo = b:CreateTexture(nil, "BACKGROUND", nil, -1)
            b.halo:SetTexture(GLOW)
            b.halo:SetBlendMode("ADD")
            b.halo:SetVertexColor(1, 0.82, 0.35)
            b.halo:SetAlpha(0.75)
            b.halo:SetPoint("CENTER")
            b.icon = b:CreateTexture(nil, "ARTWORK")
            b.icon:SetPoint("CENTER")
            b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            if b.CreateMaskTexture then
                local mask = b:CreateMaskTexture()
                mask:SetTexture(MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
                mask:SetAllPoints(b.icon)
                b.icon:AddMaskTexture(mask)
                b.mask = mask
            end
            b.hl = b:CreateTexture(nil, "HIGHLIGHT")
            b.hl:SetTexture(MASK)
            b.hl:SetBlendMode("ADD")
            b.hl:SetAlpha(0.25)
            b.hl:SetPoint("CENTER")
            b:SetScript("OnMouseDown", function(self, button)
                if button ~= "LeftButton" then return end
                self.icon:ClearAllPoints()
                self.icon:SetPoint("CENTER", 1, -1)
            end)
            b:SetScript("OnMouseUp", function(self)
                self.icon:ClearAllPoints()
                self.icon:SetPoint("CENTER")
            end)
            b:SetScript("OnClick", function(self, button)
                if button == "RightButton" then
                    ShowMenu(self)
                    return
                end
                if GameTooltip then GameTooltip:Hide() end
                if PlaySound then pcall(PlaySound, (SOUNDKIT and SOUNDKIT.IG_ABILITY_PAGE_TURN) or 836) end
                FDJ.OpenSleepingBagChain()
            end)
            b:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(L("SLEEPING_BAG_HOW"), 1, 0.82, 0)
                GameTooltip:AddLine(L("SLEEPING_BAG_HIDE_TIP"), 0.6, 0.6, 0.6)
                GameTooltip:Show()
            end)
            b:SetScript("OnLeave", function() GameTooltip:Hide() end)
            return b
        end

        function FDJ.PlaceSleepingBagButton(frame, anchor, size)
            if not frame or not frame.homePanel or not anchor then return end
            local b = frame.sleepingBagButton or Build(frame)
            size = size or 40

            local inner = math.floor(size * 0.9 + 0.5)
            b:SetSize(inner, inner)
            b.icon:SetTexture(BagIcon())
            b.icon:SetSize(inner, inner)
            b.hl:SetSize(inner, inner)
            local glow = math.floor(inner * 1.92 + 0.5)
            b.halo:SetSize(glow, glow)
            b:ClearAllPoints()
            b:SetPoint("LEFT", anchor, "RIGHT", size >= 40 and 12 or (size >= 30 and 10 or 8), 0)
            b.fdjPlaced = true
            b:SetShown(Wanted(b))
        end


        local watch = CreateFrame("Frame")
        watch:RegisterEvent("BAG_UPDATE_DELAYED")
        watch:RegisterEvent("QUEST_TURNED_IN")
        watch:SetScript("OnEvent", function()
            local frame = _G.ForeverDungeonJournalFrame
            local b = frame and frame.sleepingBagButton
            if b then b:SetShown(Wanted(b)) end
            if FDJ.IsSleepingBagHidden() ~= lastHidden then RefreshOptions() end
        end)
    end
end




















do
    local WIDTH = 250
    local TITLE_H = 22
    local SIDE = 12
    local ROWS_TOP = 31
    local BOTTOM_PAD = 14
    local COLLAPSED_H = 34
    local FOLDED_H = 24
    local ROW_GAP = 7
    local ICON_SIZE = 20
    local ICON_X = 8
    local TEXT_X = 23



    local DOOR_SIZE = 26
    local DOOR_X = 23
    local DOOR_TEXT_X = 34


    local ITEM_SIZE = 22



    local CHAIN_SIZE = 16
    local ICON_STEP = 18
    local STEP_ICON = 14
    local STEP_TEXT_X = 17
    local WINDOW_GAP = 6
    local MIN_SCALE, MAX_SCALE = 0.6, 1.6
    local WHITE = "Interface\\Buttons\\WHITE8X8"
    local BOOK = "Interface\\Icons\\INV_Misc_Book_09"
    local CHAIN = "Interface\\AddOns\\ForeverDungeonJournal\\Media\\QuestChain"
    local GLOW = "Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight"
    local ICON_TODO = "Interface\\GossipFrame\\AvailableQuestIcon"
    local ICON_LOG = "Interface\\GossipFrame\\ActiveQuestIcon"
    local ICON_DONE = "Interface\\RaidFrame\\ReadyCheck-Ready"




    local POI_SIZE = 30
    local POI_RING = "UI-QuestPoi-QuestNumber"
    local POI_RING_DOWN = "UI-QuestPoi-QuestNumber-Pressed"
    local POI_LIT = "UI-QuestPoi-InnerGlow"
    local POI_TURN_IN = "UI-QuestIcon-TurnIn-Normal"


    local TURN_IN_ART = "Interface\\AddOns\\ForeverDungeonJournal\\Media\\TurnInMark"

    local GOLD = { 1.00, 0.82, 0.00 }
    local GREEN = { 0.30, 1.00, 0.36 }
    local DONE = { 0.45, 0.78, 0.47 }
    local TODO = { 0.86, 0.82, 0.72 }
    local GREY = { 0.55, 0.55, 0.55 }

    local windows = {}
    local dragEndedAt = 0

    local function T(key, ...)
        if FDJ.L then return FDJ.L(key, ...) end
        return key
    end

    local function Plain(v)
        if type(issecretvalue) == "function" and issecretvalue(v) then return nil end
        return v
    end



    local hasQuestButton
    local function HasQuestButton()
        if hasQuestButton == nil then
            local get = C_Texture and C_Texture.GetAtlasInfo
            hasQuestButton = type(get) == "function"
            for _, atlas in ipairs({ POI_RING, POI_RING_DOWN, POI_LIT, POI_TURN_IN }) do
                if hasQuestButton then
                    local ok, info = pcall(get, atlas)
                    hasQuestButton = ok and info ~= nil
                end
            end
        end
        return hasQuestButton
    end

    local function Hex(c)
        return string.format("|cff%02x%02x%02x", math.floor(c[1] * 255 + 0.5),
            math.floor(c[2] * 255 + 0.5), math.floor(c[3] * 255 + 0.5))
    end

    local function CharDB()
        if type(ForeverDungeonJournalCharacterDB) ~= "table" then ForeverDungeonJournalCharacterDB = {} end
        return ForeverDungeonJournalCharacterDB
    end



    local function Saved()
        if type(ForeverDungeonJournalDB) ~= "table" then ForeverDungeonJournalDB = {} end
        local saved = ForeverDungeonJournalDB.questTracker
        if type(saved) ~= "table" then
            saved = {}
            ForeverDungeonJournalDB.questTracker = saved
        end
        if type(saved.slots) ~= "table" then
            saved.slots = {}

            if type(saved.left) == "number" and type(saved.top) == "number" then
                saved.slots[1] = { left = saved.left, top = saved.top, scale = saved.scale }
            end
            saved.left, saved.top, saved.scale, saved.collapsed = nil, nil, nil, nil
        end
        return saved
    end

    local function Slot(index)
        local slots = Saved().slots
        if type(slots[index]) ~= "table" then slots[index] = {} end
        return slots[index]
    end


    local function TrackedList()
        local db = CharDB()
        local list = db.trackedDungeons
        if type(list) ~= "table" then
            list = {}
            db.trackedDungeons = list
        end

        if type(db.trackedDungeon) == "string" then
            local old = db.trackedDungeon
            db.trackedDungeon = nil
            local have = false
            for _, name in ipairs(list) do if name == old then have = true end end
            if not have then table.insert(list, old) end
        end
        for i = #list, 1, -1 do
            if type(list[i]) ~= "string" or not (FDJ.DB and FDJ.DB[list[i]]) then table.remove(list, i) end
        end
        return list
    end






    local function Trackable(name)
        local d = name and FDJ.DB and FDJ.DB[name]
        if not d then return false end
        return true
    end

    local function IsTracked(name)
        if not Trackable(name) then return false end
        for _, tracked in ipairs(TrackedList()) do
            if tracked == name then return true end
        end
        return false
    end


    local function ShownTracked()
        local list = {}
        for _, name in ipairs(TrackedList()) do
            if Trackable(name) then list[#list + 1] = name end
        end
        return list
    end


    local function Folded()
        local db = CharDB()
        if type(db.trackerFolded) ~= "table" then db.trackerFolded = {} end
        return db.trackerFolded
    end







    function FDJ.TrackerUntracked(name)
        local db = CharDB()
        if type(db.trackerUntracked) ~= "table" then db.trackerUntracked = {} end
        local list = db.trackerUntracked[name]
        if type(list) ~= "table" then
            list = {}
            db.trackerUntracked[name] = list
        end
        return list
    end
    function FDJ.TrackerUntrackedOpen()
        local db = CharDB()
        if type(db.trackerUntrackedOpen) ~= "table" then db.trackerUntrackedOpen = {} end
        return db.trackerUntrackedOpen
    end


    local function WindowSlots()
        local db = CharDB()
        if type(db.trackerSlots) ~= "table" then db.trackerSlots = {} end
        return db.trackerSlots
    end










    FDJ.TRACK_WINGS = {}
    do
        local dm = { "Dire Maul: East", "Dire Maul: West", "Dire Maul: North" }
        for _, wing in ipairs(dm) do FDJ.TRACK_WINGS[wing] = dm end
    end

    function FDJ.TrackerWingOpen()
        local db = CharDB()
        if type(db.trackerWingOpen) ~= "table" then db.trackerWingOpen = {} end
        return db.trackerWingOpen
    end

    function FDJ.TrackerAddWings(name)
        local list = TrackedList()
        for _, wing in ipairs(FDJ.TRACK_WINGS[name] or {}) do
            if not IsTracked(wing) and Trackable(wing) then list[#list + 1] = wing end
        end
    end

    function FDJ.TrackerTopWing(name)
        local wings = FDJ.TRACK_WINGS[name]
        if not wings then return nil end
        for _, tracked in ipairs(TrackedList()) do
            if FDJ.TRACK_WINGS[tracked] == wings then return tracked end
        end
        return nil
    end

    local function Faction()
        local ok, faction = pcall(UnitFactionGroup, "player")
        faction = ok and Plain(faction) or nil
        if faction == "Alliance" or faction == "Horde" then return faction end
        local saved = ForeverDungeonJournalDB and ForeverDungeonJournalDB.questFaction
        return saved == "Horde" and "Horde" or "Alliance"
    end

    local function Matches(quest, faction)
        if FDJ.QuestMatchesFaction then return FDJ.QuestMatchesFaction(quest, faction) end
        return quest.faction == "Both" or quest.faction == "Neutral" or quest.faction == faction
    end



    local function QuestsOf(name)
        local list = {}
        local dungeon = name and FDJ.DB and FDJ.DB[name]
        if type(dungeon) ~= "table" or dungeon.previewOnly then return list end
        local faction = Faction()
        for _, quest in ipairs(dungeon.quests or {}) do
            if type(quest) == "table" and type(quest.id) == "number" and quest.name
                and not quest.repeatable and not quest.hideFromMainList and Matches(quest, faction)
                and (not FDJ.QuestCountsForCharacter or FDJ.QuestCountsForCharacter(quest))
                and not (FDJ.IsQuestUnavailable and FDJ.IsQuestUnavailable(quest))
                and not (FDJ.RPGQuestHidden and FDJ.RPGQuestHidden(name, quest)) then
                list[#list + 1] = quest
            end
        end
        return list
    end

    local function Locked(name)
        if not FDJ.IsDungeonLocked then return false end
        local ok, locked = pcall(FDJ.IsDungeonLocked, name)
        return ok and locked == true
    end

    local function Field(id, field, fallback)
        if FDJ.LocalizeQuestField then
            local value = FDJ.LocalizeQuestField(id, field, fallback)
            if type(value) == "string" and value ~= "" then return value end
        end
        return fallback
    end


    local function TurnedIn(id)
        if FDJ.QuestTurnedIn then return FDJ.QuestTurnedIn(id) == true end
        local check = (C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted) or IsQuestFlaggedCompleted
        if type(check) ~= "function" then return false end
        local ok, value = pcall(check, id)
        return ok and value == true
    end

    local function LogIndex(id)
        if C_QuestLog and type(C_QuestLog.GetLogIndexForQuestID) == "function" then
            local ok, index = pcall(C_QuestLog.GetLogIndexForQuestID, id)
            if ok and type(index) == "number" and index > 0 then return index end
        end
        if type(GetQuestLogIndexByID) == "function" then
            local ok, index = pcall(GetQuestLogIndexByID, id)
            if ok and type(index) == "number" and index > 0 then return index end
        end
        return nil
    end

    local function InLog(id)
        if FDJ.IsQuestInLog then return FDJ.IsQuestInLog(id) == true end
        return LogIndex(id) ~= nil
    end



    local function State(id)
        if TurnedIn(id) then return "done" end
        if InLog(id) then
            if FDJ.IsQuestFinished and FDJ.IsQuestFinished(id) then return "ready" end
            return "log"
        end
        return "todo"
    end


    local function CountFirst(text)
        local what, count = text:match("^(.-)%s*:%s*(%d+%s*/%s*%d+)%s*$")
        if what and what ~= "" then return count .. " " .. what end
        return text
    end

    local function Objectives(id, goal)
        local lines = {}
        if C_QuestLog and type(C_QuestLog.GetQuestObjectives) == "function" then
            local ok, list = pcall(C_QuestLog.GetQuestObjectives, id)
            if ok and type(list) == "table" then

                local own = FDJ.LocalizeObjectives and FDJ.LocalizeObjectives(id, list, goal)
                if own then

                    local kinds = #own == #list
                    for i, line in ipairs(own) do lines[#lines + 1] = { CountFirst(line[1]), line[2], kinds and type(list[i]) == "table" and list[i].type or nil } end
                    return lines
                end
                for i, objective in ipairs(list) do
                    local text = type(objective) == "table" and Plain(objective.text) or nil
                    if type(text) == "string" and text ~= "" then
                        local named, done = FDJ.ObjectiveLineOverride(id, text, FDJ.ObjectiveDone(id, i, objective))
                        lines[#lines + 1] = { FDJ.ObjectiveDoneText(named ~= text and named or CountFirst(text), done), done, objective.type }
                    end
                end
                if #lines == 0 and #list == 0 and LogIndex(id) then
                    local named, done = FDJ.ObjectiveLineMissing(id)
                    if named then lines[1] = { named, done } end
                end
                return lines
            end
        end
        local index = LogIndex(id)
        if index and type(GetNumQuestLeaderBoards) == "function" and type(GetQuestLogLeaderBoard) == "function" then
            local okCount, count = pcall(GetNumQuestLeaderBoards, index)
            for i = 1, (okCount and type(count) == "number") and count or 0 do
                local ok, text, _, finished = pcall(GetQuestLogLeaderBoard, i, index)
                text = ok and Plain(text) or nil
                if type(text) == "string" and text ~= "" then
                    local named, done = FDJ.ObjectiveLineOverride(id, text, finished == true or finished == 1)
                    lines[#lines + 1] = { named ~= text and named or CountFirst(text), done }
                end
            end
        end
        return lines
    end












    FDJ.LOOT_LINE_ICON = "|TInterface\\AddOns\\ForeverDungeonJournal\\Media\\TrashDropsIcon:14|t "
    local function ObjectiveText(id, indent, goal, lootIcon)
        local parts = {}
        local twin = FDJ.QUEST_TWINS and FDJ.QUEST_TWINS[id]
        if twin and FDJ.IsQuestInLog and FDJ.IsQuestInLog(twin) then id = twin end
        for _, line in ipairs(Objectives(id, goal)) do
            local text, finished = line[1], line[2]
            local color = "|cffe8e8e8"
            if finished then
                color = text:find("%d+%s*/%s*%d+") and Hex(GREY) or "|cffffffff"
            end
            parts[#parts + 1] = (indent or "") .. color .. ((lootIcon and line[3] == "item") and FDJ.LOOT_LINE_ICON or "") .. text .. "|r"
        end
        return parts
    end




    local function StartsInDungeon(quest, dungeonName)
        if quest.startsInDungeon then return true end


        local fromChain = FDJ.ChainStartsInside and FDJ.ChainStartsInside(quest, dungeonName, true)
        if fromChain ~= nil then return fromChain == true end
        if FDJ.StartsInsideDungeon ~= nil and FDJ.StartsInsideDungeon(quest.pickup) == true then return true end

        return FDJ.StartItemDropsIn ~= nil and FDJ.StartItemDropsIn(quest, dungeonName) == true
    end


    local function ChainsOpen()
        local db = CharDB()
        if type(db.trackerChains) ~= "table" then db.trackerChains = {} end










        if type(db.trackerChainsAll) ~= "table" then db.trackerChainsAll = {} end
        return db.trackerChains, db.trackerChainsAll
    end
    do
        local strings = {
            enUS = { "Next steps (%d)", "Hide the next steps" },
            deDE = { "Nächste Schritte (%d)", "Nächste Schritte ausblenden" },
            frFR = { "Étapes suivantes (%d)", "Masquer les étapes suivantes" },
            esES = { "Siguientes pasos (%d)", "Ocultar los siguientes pasos" },
            itIT = { "Passi successivi (%d)", "Nascondi i passi successivi" },
            ptBR = { "Próximas etapas (%d)", "Ocultar as próximas etapas" },
            ruRU = { "Следующие шаги (%d)", "Скрыть следующие шаги" },
            koKR = { "다음 단계 (%d)", "다음 단계 숨기기" },
            zhCN = { "后续步骤（%d）", "隐藏后续步骤" },
            zhTW = { "後續步驟（%d）", "隱藏後續步驟" },
        }
        strings.esMX = strings.esES
        for locale, list in pairs(strings) do
            local t = FDJ.Locales and FDJ.Locales[locale]
            if t then
                if t.TRACK_STEPS_MORE == nil then t.TRACK_STEPS_MORE = list[1] end
                if t.TRACK_STEPS_HIDE == nil then t.TRACK_STEPS_HIDE = list[2] end
            end
        end
    end
    do
        local strings = {
            enUS = { "Completed quests", "Remove this quest from the tracker", "Put this quest back in the tracker" },
            deDE = { "Abgeschlossene Quests", "Diese Quest aus dem Tracker entfernen", "Diese Quest wieder im Tracker anzeigen" },
            frFR = { "Quêtes terminées", "Retirer cette quête du suivi", "Remettre cette quête dans le suivi" },
            esES = { "Misiones completadas", "Quitar esta misión del seguimiento", "Volver a mostrar esta misión en el seguimiento" },
            itIT = { "Missioni completate", "Togli questa missione dal tracker", "Rimetti questa missione nel tracker" },
            ptBR = { "Missões concluídas", "Remover esta missão do rastreador", "Colocar esta missão de volta no rastreador" },
            ruRU = { "Выполненные задания", "Убрать это задание из списка отслеживания", "Вернуть это задание в список отслеживания" },
            koKR = { "완료한 퀘스트", "이 퀘스트를 추적 목록에서 제거", "이 퀘스트를 다시 추적 목록에 표시" },
            zhCN = { "已完成的任务", "将此任务从追踪中移除", "将此任务放回追踪中" },
            zhTW = { "已完成的任務", "將此任務從追蹤中移除", "將此任務放回追蹤中" },
        }
        strings.esMX = strings.esES
        local keys = { "TRACK_COMPLETED", "TRACK_X_HIDE", "TRACK_X_BACK" }
        for locale, list in pairs(strings) do
            local t = FDJ.Locales and FDJ.Locales[locale]
            if t then
                for i, key in ipairs(keys) do if t[key] == nil then t[key] = list[i] end end
            end
        end
    end



    local canUseItems
    local function CanUseItems()
        if canUseItems == nil then
            local ok, b = pcall(CreateFrame, "Button", nil, nil, "InsecureActionButtonTemplate")
            canUseItems = ok and b ~= nil
            if ok and b then b:Hide() end
        end
        return canUseItems
    end


    local function StartItemInBags(quest)
        if not CanUseItems() then return nil end
        local item = quest.startItem
        local id = type(item) == "table" and tonumber(item[1]) or nil
        if not id or id <= 0 then return nil end
        local count = (C_Item and C_Item.GetItemCount) or GetItemCount
        if type(count) ~= "function" then return nil end
        local ok, n = pcall(count, id)
        n = ok and Plain(n) or nil
        if type(n) == "number" and n > 0 then return id end
        local alt = tonumber(quest.startItemAlt)
        if alt and alt > 0 then
            ok, n = pcall(count, alt)
            n = ok and Plain(n) or nil
            if type(n) == "number" and n > 0 then return alt end
        end
        return nil
    end


    local function ChainStep(quest)
        local chain = FDJ.QUEST_PREREQ_CHAINS and FDJ.QUEST_PREREQ_CHAINS[quest.id]
        if type(chain) ~= "table" then return nil end
        for _, step in ipairs(chain) do
            if type(step) == "table" and type(step.id) == "number" and InLog(step.id) and not TurnedIn(step.id) then
                return step
            end
        end
        return nil
    end





    local npcSpots, dungeonNpcs
    local function NpcOf(loc)
        if type(loc) ~= "table" or not loc.mapID then return nil end
        local name = loc.targetName
        if type(name) ~= "string" or name == "" then
            local label = loc.label
            if type(label) ~= "string" then return nil end
            name = label:match("^(.-)%s+\226\128\148") or label:match("^([^,]+)") or label
        end
        name = name:gsub("^%s+", ""):gsub("%s+$", "")
        return name ~= "" and name:lower() or nil
    end

    local function NpcName(text)
        if type(text) ~= "string" then return nil end
        local name = text:match("^([^,(]+)")
        name = name and name:gsub("^%s+", ""):gsub("%s+$", ""):lower()
        if not name or name == "" then return nil end
        return name
    end
    local function NpcSpot(name)
        if not npcSpots then
            npcSpots = {}
            local function Add(loc)
                local npc = NpcOf(loc)
                if npc and not npcSpots[npc] then npcSpots[npc] = loc end
            end
            for _, loc in ipairs(FDJ.TURNIN_SPOTS or {}) do Add(loc) end
            for _, loc in pairs(FDJ.QUEST_START_MAPS or {}) do Add(loc) end
            for _, details in pairs(FDJ.QUEST_PREREQ_DETAILS or {}) do
                if type(details) == "table" then Add(details.map); Add(details.turninMap) end
            end
        end
        if npcSpots[name] or type(name) ~= "string" then return npcSpots[name] end



        npcSpots.titled = npcSpots.titled or {}
        local known = npcSpots.titled[name]
        if known ~= nil then return known or nil end
        local hit, count = nil, 0
        for key, loc in pairs(npcSpots) do
            if key ~= "titled" and ((#key > #name and key:sub(-(#name + 1)) == " " .. name)
                or (#name > #key and name:sub(-(#key + 1)) == " " .. key)) then
                hit, count = loc, count + 1
            end
        end
        hit = count == 1 and hit or nil
        npcSpots.titled[name] = hit or false
        return hit
    end


    local function DungeonNpc(name)
        if not dungeonNpcs then
            dungeonNpcs = {}
            for dungeon, data in pairs(FDJ.DUNGEON_MAPS or {}) do
                for _, spot in ipairs(type(data) == "table" and data.turnins or {}) do
                    if type(spot) == "table" and type(spot.npc) == "string" then
                        dungeonNpcs[spot.npc:lower()] = { dungeon = dungeon, spot = spot }
                    end
                end
            end


            for dungeon, data in pairs(FDJ.DUNGEON_MAPS or {}) do
                for _, boss in ipairs(type(data) == "table" and data.bosses or {}) do
                    local key = type(boss) == "table" and type(boss.name) == "string" and boss.name:lower()
                    if key and boss.x and boss.y and not dungeonNpcs[key] then
                        dungeonNpcs[key] = { dungeon = dungeon, spot = { floor = boss.floor or 1, x = boss.x, y = boss.y, npc = boss.name } }
                    end
                end
            end
        end
        return dungeonNpcs[name]
    end

    local questDungeons
    local function QuestDungeon(id)
        if not questDungeons then
            questDungeons = {}
            for dungeon, data in pairs(FDJ.DB or {}) do
                for _, listed in ipairs(type(data) == "table" and data.quests or {}) do
                    if type(listed) == "table" and listed.id and not questDungeons[listed.id] then questDungeons[listed.id] = dungeon end
                end
            end
            for mainID, chain in pairs(FDJ.QUEST_PREREQ_CHAINS or {}) do
                local dungeon = questDungeons[mainID]
                for _, step in ipairs((dungeon and type(chain) == "table") and chain or {}) do
                    if type(step) == "table" and step.id and not questDungeons[step.id] then questDungeons[step.id] = dungeon end
                end
            end
        end
        return id and questDungeons[id] or nil
    end




    local dungeonNames
    local function NamedDungeon(quest)
        local where = type(quest) == "table" and quest.turnin
        if type(where) ~= "string" then return nil end
        local last = where:gsub("%b()", ""):match("([^,]*)$") or ""
        last = last:lower():gsub("^%s+", ""):gsub("%s+$", "")
        last = last:gsub("^just ", ""):gsub("^inside ", "")
        if last == "" then return nil end
        if not dungeonNames then
            dungeonNames = {}
            local function Add(key, dungeon)
                dungeonNames[key] = dungeonNames[key] or {}
                table.insert(dungeonNames[key], dungeon)
            end
            for dungeon in pairs(FDJ.DB or {}) do
                local full = dungeon:lower()
                Add(full, dungeon)
                local base = full:match("^(.-):")
                if base and base ~= "" then Add(base, dungeon) end
            end
            for _, list in pairs(dungeonNames) do table.sort(list) end
        end
        local list = dungeonNames[last]
        if not list then return nil end
        local own = QuestDungeon(quest.id)
        for _, dungeon in ipairs(list) do
            if dungeon == own then return dungeon end
        end
        for _, dungeon in ipairs(list) do
            if FDJ.DUNGEON_MAPS and FDJ.DUNGEON_MAPS[dungeon] then return dungeon end
        end
        return list[1]
    end


    local function InsideDungeon(quest)
        local maps = FDJ.DUNGEON_MAPS or {}
        local named = NamedDungeon(quest)
        if named then return maps[named] and named or nil end
        local where = type(quest) == "table" and quest.turnin
        if type(where) ~= "string" or not where:lower():find("inside", 1, true) then return nil end
        local dungeon = QuestDungeon(quest.id)
        return dungeon and maps[dungeon] and dungeon or nil
    end



    local questPins
    local function QuestPin(quest)
        local id = type(quest) == "table" and quest.id
        if not id then return nil end
        if not questPins then
            questPins = {}
            for dungeon, pins in pairs(FDJ.MAP_QUEST_PINS or {}) do
                for _, pin in ipairs(type(pins) == "table" and pins or {}) do
                    for _, spot in ipairs(type(pin) == "table" and pin.spots or {}) do
                        for _, q in ipairs(type(spot) == "table" and spot.quests or {}) do
                            local ends = false
                            for _, act in ipairs(type(q) == "table" and q.acts or {}) do
                                if act == "end" then ends = true end
                            end
                            if ends and q.id and pin.x and pin.y then
                                local list = questPins[q.id] or {}
                                questPins[q.id] = list
                                list[#list + 1] = { dungeon = dungeon, spot = { floor = pin.floor or 1, x = pin.x, y = pin.y, npc = spot.name } }
                            end
                        end
                    end
                end
            end
        end
        local list = questPins[id]
        if not list then return nil end
        local name = NpcName(quest.turnin)
        for _, hit in ipairs(list) do
            if name and type(hit.spot.npc) == "string" and hit.spot.npc:lower() == name then return hit end
        end
        return list[1]
    end


    local function DungeonTurnIn(quest)
        local pinned = QuestPin(quest)
        if pinned then return pinned end
        local name = NpcName(quest.turnin)
        local known = name and DungeonNpc(name)
        if known then return known end
        local dungeon = InsideDungeon(quest)
        return dungeon and { dungeon = dungeon, spot = {} } or nil
    end


    local function EntranceSpot(quest)
        local dungeon = NamedDungeon(quest)
        if not dungeon and type(quest.turnin) == "string" and quest.turnin:lower():find("inside", 1, true) then
            dungeon = QuestDungeon(quest.id)
        end
        local data = dungeon and FDJ.DB and FDJ.DB[dungeon]
        local entrance = type(data) == "table" and data.entrance
        if type(entrance) ~= "table" or not entrance.mapID or not entrance.x or not entrance.y then return nil end
        return { mapID = entrance.mapID, x = entrance.x, y = entrance.y, label = entrance.label, detail = entrance.detail }
    end
    local function TurnInSpot(quest)


        local given = quest.turninMap
        if type(given) == "table" and given.mapID then return given end



        if QuestPin(quest) then return nil end
        local name = NpcName(quest.turnin)
        if not name then return nil end
        local own = FDJ.QUEST_START_MAPS and FDJ.QUEST_START_MAPS[quest.id]
        if own and NpcOf(own) == name then return own end






        local start = quest.startMap
        if type(start) == "table" and start.mapID and NpcOf(start) == name then return start end
        local spot = NpcSpot(name)
        if spot then return spot end
        if DungeonTurnIn(quest) then return nil end
        return EntranceSpot(quest)
    end


    local function StartSpot(quest)
        if quest.startItem then return nil end
        local loc = quest.startMap or (FDJ.QUEST_START_MAPS and FDJ.QUEST_START_MAPS[quest.id])
        if type(loc) == "table" and loc.mapID then return loc end
        local name = NpcName(quest.pickup)
        return name and NpcSpot(name) or nil
    end

    local function DungeonStart(quest)
        if quest.startItem then return nil end
        local name = NpcName(quest.pickup)
        return name and DungeonNpc(name) or nil
    end

    local function PlayerLevel()
        if type(UnitLevel) ~= "function" then return nil end
        local ok, level = pcall(UnitLevel, "player")
        level = ok and Plain(level) or nil
        return type(level) == "number" and level or nil
    end



    local function RowInfo(quest, level)
        local id = quest.id
        local info = { quest = quest, state = State(id), name = Field(id, "name", quest.name) }
        if info.state == "done" then
            info.icon, info.grey, info.color = ICON_DONE, false, DONE
        elseif info.state == "ready" then
            info.icon, info.grey, info.color = ICON_LOG, false, GOLD
            info.sub = Hex(GREEN) .. T("TRACK_READY") .. "|r"
            info.turnin = TurnInSpot(quest)
            if not info.turnin then info.dungeonTurnin = DungeonTurnIn(quest) end
        elseif info.state == "log" then
            info.icon, info.grey, info.color = ICON_LOG, true, GOLD




            local goTo = quest.objectiveMap
            if type(goTo) == "table" and goTo.mapID then
                info.turnin, info.goTo = goTo, true
            else
                info.turnin = TurnInSpot(quest)
            end
            if not info.turnin then info.dungeonTurnin = DungeonTurnIn(quest) end
            local parts = ObjectiveText(id, nil, quest.objective)
            if #parts == 0 then

                local goal = Field(id, "objective", quest.objective)
                if type(goal) == "string" and goal ~= "" then
                    parts[1] = "|cffcfcfcf" .. goal .. "|r"
                    info.short = true
                end
            end
            info.sub = #parts > 0 and table.concat(parts, "\n") or nil




            if quest.logNoteKey then
                local dungeon = quest.logNoteDungeon and FDJ.LocalizeDungeonName and FDJ.LocalizeDungeonName(quest.logNoteDungeon) or quest.logNoteDungeon or ""
                local note = "|cffff8040" .. T(quest.logNoteKey, dungeon) .. "|r"
                info.sub = info.sub and (info.sub .. "\n" .. note) or note
            end
        else
            info.low = type(quest.requires) == "number" and level ~= nil and level < quest.requires
            info.icon, info.grey, info.color = ICON_TODO, info.low, info.low and GREY or TODO


            info.start = StartSpot(quest)
            local chain = FDJ.QUEST_PREREQ_CHAINS and FDJ.QUEST_PREREQ_CHAINS[quest.id]
            if type(chain) == "table" and not ChainStep(quest) then
                for _, s in ipairs(chain) do
                    if type(s) == "table" and type(s.id) == "number" and not s.itemStep and not TurnedIn(s.id) then
                        local d = (FDJ.QUEST_PREREQ_DETAILS and FDJ.QUEST_PREREQ_DETAILS[s.id]) or {}
                        info.start = StartSpot({ id = s.id, pickup = d.pickup, startMap = d.map, startItem = d.startItem }) or info.start
                        break
                    end
                end
            end
            if not info.start then info.dungeonStart = DungeonStart(quest) end
            local step = ChainStep(quest)
            if step then
                info.step = step
                info.stepName = Field(step.id, "name", step.name or "")


                local stepIndex
                for i, s in ipairs(FDJ.QUEST_PREREQ_CHAINS[quest.id] or {}) do
                    if s == step then stepIndex = i break end
                end

                if stepIndex and FDJ.ChainStepNumber then stepIndex = FDJ.ChainStepNumber(FDJ.QUEST_PREREQ_CHAINS[quest.id], stepIndex) end
                info.stepLabel = stepIndex and (stepIndex .. ". " .. info.stepName) or info.stepName

                local parts = { Hex(GOLD) .. info.stepLabel .. "|r" }
                local stepDetails = FDJ.QUEST_PREREQ_DETAILS and FDJ.QUEST_PREREQ_DETAILS[step.id]
                for _, line in ipairs(ObjectiveText(step.id, "   ", stepDetails and stepDetails.objective)) do parts[#parts + 1] = line end
                info.stepText = table.concat(parts, "\n")

                if FDJ.IsQuestFinished and FDJ.IsQuestFinished(step.id) then
                    info.stepTurnIn = { id = step.id, turnin = stepDetails and stepDetails.turnin, turninMap = stepDetails and stepDetails.turninMap }
                end
            end
            local chain = FDJ.QUEST_PREREQ_CHAINS and FDJ.QUEST_PREREQ_CHAINS[quest.id]
            if type(chain) == "table" and #chain > 0 then
                info.chain = chain
                info.chainOpen = ChainsOpen()[quest.id] == true
            end
        end
        return info
    end



    local function ChainSteps(info)
        local out, current = {}, false
        local chain = info.chain or {}
        local index = 1
        while index <= #chain do
            local step = chain[index]




            local last, combined = index, nil
            if type(step) == "table" and step.choice ~= nil and FDJ.ChainChoiceEnd then
                last = FDJ.ChainChoiceEnd(chain, index)
                if last > index then
                    local pick
                    for k = index, last do
                        local s = chain[k]
                        if type(s) == "table" and type(s.id) == "number" and InLog(s.id) and not TurnedIn(s.id) then pick = s break end
                    end
                    if pick then
                        step = pick
                    else
                        local names = {}
                        for k = index, last do
                            local s = chain[k]
                            if type(s) == "table" then names[#names + 1] = Field(s.id, "name", s.name or "") end
                        end
                        combined = names
                    end
                end
            end
            if type(step) == "table" then
                local id = step.id
                local details = (id and FDJ.QUEST_PREREQ_DETAILS and FDJ.QUEST_PREREQ_DETAILS[id]) or {}




                if type(step.details) == "table" then
                    if not step.fdjDetails or step.fdjDetailsOf ~= details then
                        local merged = {}
                        for k, v in pairs(details) do merged[k] = v end
                        for k, v in pairs(step.details) do merged[k] = v end
                        step.fdjDetails, step.fdjDetailsOf = merged, details
                    end
                    details = step.fdjDetails
                end
                local entry = { step = step, index = index, details = details, name = combined and T((FDJ.CHAIN_CHOICE_GIVEN and type(chain[index]) == "table" and FDJ.CHAIN_CHOICE_GIVEN[chain[index].choice]) and "CHAIN_GIVEN_ONE" or "CHAIN_PICK_ONE") or Field(id, "name", step.name or ""), combined = combined ~= nil }
                if combined then entry.arrowName = combined[1] end
                entry.label = ((FDJ.ChainStepNumber and FDJ.ChainStepNumber(chain, index)) or index) .. ". "
                if step.itemStep or type(id) ~= "number" then
                    entry.state = "item"
                elseif TurnedIn(id) then
                    entry.state = "done"
                elseif InLog(id) then
                    current = true
                    entry.parts = ObjectiveText(id, "   ", details.objective)
                    entry.turnin = TurnInSpot({ id = id, turnin = details.turnin, turninMap = details.turninMap })
                    if FDJ.IsQuestFinished and FDJ.IsQuestFinished(id) then
                        entry.state = "ready"
                    else
                        entry.state = "log"





                        local goTo = details.objectiveMap
                        if type(goTo) == "table" and goTo.mapID then entry.turnin, entry.goTo = goTo, true end
                    end



                    if not entry.turnin and type(details.arrowAt) == "table" and details.arrowAt.mapID then
                        entry.turnin, entry.goTo = details.arrowAt, true
                    end
                elseif not current then
                    current = true
                    entry.state = "next"
                    entry.start = StartSpot({ id = id, pickup = details.pickup, startMap = details.map, startItem = details.startItem })


                    if not entry.start and type(details.arrowAt) == "table" and details.arrowAt.mapID then
                        entry.start, entry.goTo = details.arrowAt, true
                    end
                else
                    entry.state = "later"
                end

                if combined and entry.state ~= "done" then
                    entry.parts = {}
                    for _, name in ipairs(combined) do entry.parts[#entry.parts + 1] = "   " .. Hex(entry.state == "next" and TODO or GREY) .. "- " .. name .. "|r" end
                end
                out[#out + 1] = entry
            end
            index = last + 1
        end
        return out
    end













    FDJ.ROUTE_DUNGEONS = FDJ.ROUTE_DUNGEONS or { ["City of Dalaran"] = { Alliance = true, Horde = true },
        ["Razorfen Kraul"] = { Alliance = true, Horde = true },
        ["Scarlet Monastery: Library"] = { Alliance = true, Horde = true },



        ["Scarlet Monastery: Graveyard"] = { Horde = true, Alliance = true },
        ["Scarlet Monastery: Armory"] = { Horde = true, Alliance = true },
        ["Scarlet Monastery: Cathedral"] = { Horde = true, Alliance = true },

        ["The Drowned City"] = { Alliance = true, Horde = true },

        ["Excavation Site: Wetlands"] = { Horde = true, Alliance = true },

        ["Gnomeregan"] = { Horde = true, Alliance = true },

        ["Razorfen Downs"] = { Alliance = true, Horde = true },

        ["Krol'dok Stronghold"] = { Alliance = true, Horde = true },



        ["Zul'Farrak"] = { Alliance = true, Horde = true },
        ["Uldaman"] = { Alliance = true, Horde = true },




        ["Maraudon"] = { Alliance = true, Horde = true },




        ["Alcaz Prison"] = { Alliance = true, Horde = true },




        ["Sunken Temple"] = { Alliance = true, Horde = true },




        ["Blackrock Depths"] = { Alliance = true, Horde = true },




        ["Lower Blackrock Spire"] = { Alliance = true, Horde = true },







        ["Blackmaw Hold"] = { Alliance = true, Horde = true },




        ["Dire Maul: East"] = { Alliance = true, Horde = true },
        ["Dire Maul: West"] = { Alliance = true, Horde = true },
        ["Dire Maul: North"] = { Alliance = true, Horde = true },






        ["Hall of Thanes"] = { Alliance = true },
        ["Wailing Caverns"] = { Alliance = true, Horde = true },



        ["Ruins of Lordaeron"] = { Horde = true },
        ["Ragefire Chasm"] = { Horde = true },
        ["Blackfathom Deeps"] = { Alliance = true, Horde = true },
        ["Shadowfang Keep"] = { Alliance = true, Horde = true },
        ["The Deadmines"] = { Alliance = true, Horde = true },
        ["The Stockade"] = { Alliance = true },

        ["Shaper's Terrace"] = { Horde = true },
        ["Scholomance"] = { Alliance = true, Horde = true },
        ["Stratholme: Living"] = { Alliance = true, Horde = true },



        ["Upper Blackrock Spire"] = { Alliance = true, Horde = true } }







    do
        local wings = { "Dire Maul: East", "Dire Maul: West", "Dire Maul: North", noClass = true, popupKey = "ROUTE_WINGS_DIREMAUL" }
        FDJ.ROUTE_WINGS = FDJ.ROUTE_WINGS or {}
        for _, wing in ipairs(wings) do
            if FDJ.ROUTE_WINGS[wing] == nil then FDJ.ROUTE_WINGS[wing] = wings end
        end
    end






    FDJ.ROUTE_ENTRANCES = FDJ.ROUTE_ENTRANCES or {
        ["Gnomeregan"] = { Horde = { quest = 2843, teleporter = true, landed = { mapID = 1415, x0 = 0.415, y0 = 0.520, x1 = 0.445, y1 = 0.550,
            spot = { markerType = "dungeon", mapID = 1415, x = 0.42822, y = 0.53819, label = "Gnomeregan Entrance", detail = "The instance's portal, down from the Transpolyporter" } },
            spot = { markerType = "dungeon", mapID = 1434, x = 0.276, y = 0.776,
            label = "Transpolyporter — Booty Bay", detail = "Step onto the Transpolyporter beside Scooty with the Goblin Transponder: it sends you into Gnomeregan" } } },
    }








    do
        local portal = { markerType = "dungeon", mapID = 1440, x = 0.1648, y = 0.1099,
            label = "Blackfathom Deeps Entrance", detail = "Dungeon entrance on the Zoram Strand" }
        FDJ.ROUTE_ENTRANCES["Blackfathom Deeps"] = FDJ.ROUTE_ENTRANCES["Blackfathom Deeps"]
            or { Horde = { always = true, spot = portal }, Alliance = { always = true, spot = portal } }
    end
    do
        local strings = {
            enUS = { ROUTE = "Route", ROUTE_ON = "Routing", ROUTE_STOP = "Stop the route",
                ROUTE_TIP = "Follow the arrow to pick up all the quests before the dungeon",
                ROUTE_NEXT = "Your route:", ROUTE_NONE = "Nothing left on the route.",
                ROUTE_BOX_ON = "On the route. Untick to leave this quest out.", ROUTE_BOX_OFF = "Left out of the route. Tick to add it." },
            deDE = { ROUTE = "Route", ROUTE_ON = "Route aktiv", ROUTE_STOP = "Route beenden",
                ROUTE_TIP = "Folge dem Pfeil, um vor dem Dungeon alle Quests anzunehmen",
                ROUTE_NEXT = "Deine Route:", ROUTE_NONE = "Nichts mehr auf der Route.",
                ROUTE_BOX_ON = "Auf der Route. Haken entfernen, um diese Quest auszulassen.", ROUTE_BOX_OFF = "Nicht auf der Route. Haken setzen, um sie aufzunehmen." },
            frFR = { ROUTE = "Itinéraire", ROUTE_ON = "Itinéraire actif", ROUTE_STOP = "Arrêter l'itinéraire",
                ROUTE_TIP = "Suivez la flèche pour prendre toutes les quêtes avant le donjon",
                ROUTE_NEXT = "Votre itinéraire :", ROUTE_NONE = "Plus rien sur l'itinéraire.",
                ROUTE_BOX_ON = "Sur l'itinéraire. Décochez pour exclure cette quête.", ROUTE_BOX_OFF = "Exclue de l'itinéraire. Cochez pour l'ajouter." },
            esES = { ROUTE = "Ruta", ROUTE_ON = "Ruta activa", ROUTE_STOP = "Detener la ruta",
                ROUTE_TIP = "Sigue la flecha para recoger todas las misiones antes de la mazmorra",
                ROUTE_NEXT = "Tu ruta:", ROUTE_NONE = "No queda nada en la ruta.",
                ROUTE_BOX_ON = "En la ruta. Desmarca para dejar fuera esta misión.", ROUTE_BOX_OFF = "Fuera de la ruta. Marca para añadirla." },
            itIT = { ROUTE = "Percorso", ROUTE_ON = "Percorso attivo", ROUTE_STOP = "Ferma il percorso",
                ROUTE_TIP = "Segui la freccia per prendere tutte le missioni prima della spedizione",
                ROUTE_NEXT = "Il tuo percorso:", ROUTE_NONE = "Niente più sul percorso.",
                ROUTE_BOX_ON = "Nel percorso. Togli la spunta per escludere questa missione.", ROUTE_BOX_OFF = "Esclusa dal percorso. Spunta per aggiungerla." },
            ptBR = { ROUTE = "Rota", ROUTE_ON = "Rota ativa", ROUTE_STOP = "Parar a rota",
                ROUTE_TIP = "Siga a seta para pegar todas as missões antes da masmorra",
                ROUTE_NEXT = "Sua rota:", ROUTE_NONE = "Nada mais na rota.",
                ROUTE_BOX_ON = "Na rota. Desmarque para deixar esta missão de fora.", ROUTE_BOX_OFF = "Fora da rota. Marque para adicioná-la." },
            ruRU = { ROUTE = "Маршрут", ROUTE_ON = "Маршрут", ROUTE_STOP = "Остановить маршрут",
                ROUTE_TIP = "Следуйте за стрелкой, чтобы взять все задания перед подземельем",
                ROUTE_NEXT = "Ваш маршрут:", ROUTE_NONE = "На маршруте ничего не осталось.",
                ROUTE_BOX_ON = "В маршруте. Снимите галочку, чтобы пропустить это задание.", ROUTE_BOX_OFF = "Не в маршруте. Поставьте галочку, чтобы добавить." },
            koKR = { ROUTE = "경로", ROUTE_ON = "경로 안내 중", ROUTE_STOP = "경로 안내 중지",
                ROUTE_TIP = "화살표를 따라가 던전 전에 모든 퀘스트를 받으세요",
                ROUTE_NEXT = "내 경로:", ROUTE_NONE = "경로에 남은 것이 없습니다.",
                ROUTE_BOX_ON = "경로에 포함됨. 체크를 해제하면 제외됩니다.", ROUTE_BOX_OFF = "경로에서 제외됨. 체크하면 추가됩니다." },
            zhCN = { ROUTE = "路线", ROUTE_ON = "路线中", ROUTE_STOP = "停止路线",
                ROUTE_TIP = "跟随箭头，在进入地下城前接取所有任务",
                ROUTE_NEXT = "你的路线：", ROUTE_NONE = "路线上已无内容。",
                ROUTE_BOX_ON = "在路线中。取消勾选可排除此任务。", ROUTE_BOX_OFF = "已从路线中排除。勾选可加入。" },
            zhTW = { ROUTE = "路線", ROUTE_ON = "路線中", ROUTE_STOP = "停止路線",
                ROUTE_TIP = "跟隨箭頭，在進入地城前接取所有任務",
                ROUTE_NEXT = "你的路線：", ROUTE_NONE = "路線上已無內容。",
                ROUTE_BOX_ON = "在路線中。取消勾選可排除此任務。", ROUTE_BOX_OFF = "已從路線中排除。勾選可加入。" },
        }
        strings.esMX = strings.esES
        for locale, entries in pairs(strings) do
            local t = FDJ.Locales and FDJ.Locales[locale]
            if t then
                for key, value in pairs(entries) do
                    if t[key] == nil then t[key] = value end
                end
            end
        end
    end
















    FDJ.ROUTE_AUCTION = FDJ.ROUTE_AUCTION or {



        Horde = { mapID = 1454, x = 0.5585, y = 0.6482, label = "Auction House — Orgrimmar", targetName = "Auctioneer Wabang", noDistrict = true },

        Alliance = { mapID = 1453, x = 0.6086, y = 0.7154, label = "Auction House — Stormwind", targetName = "Auctioneer Chilton", noDistrict = true },
    }





    FDJ.ROUTE_AUCTION_MORE = FDJ.ROUTE_AUCTION_MORE or {
        Alliance = { { mapID = 1455, x = 0.2377, y = 0.7179, label = "Auction House — Ironforge", targetName = "Auctioneer Buckler", noDistrict = true } },


        Horde = { { mapID = 1458, x = 0.6756, y = 0.5240, label = "Auction House — Undercity", targetName = "Auctioneer Leeka", noDistrict = true } },
    }
    do
        local AH = { deDE = "Auktionshaus", frFR = "Hôtel des ventes", esES = "Casa de subastas", itIT = "Casa d'aste", ptBR = "Casa de Leilões",
            ruRU = "Аукцион", koKR = "경매장", zhCN = "拍卖行", zhTW = "拍賣場" }
        AH.esMX = AH.esES
        FDJ.ContentLocales = FDJ.ContentLocales or {}
        for lang, text in pairs(AH) do
            local content = FDJ.ContentLocales[lang] or {}
            FDJ.ContentLocales[lang] = content
            content.places = content.places or {}
            if content.places["Auction House"] == nil then content.places["Auction House"] = text end
        end
    end
    do
        local strings = {
            enUS = { ROUTE_BUY_TITLE = "Get to the Auction House", ROUTE_BUY_LINE = "Buy %d/%d %s" },
            deDE = { ROUTE_BUY_TITLE = "Zum Auktionshaus", ROUTE_BUY_LINE = "Kaufe %d/%d %s" },
            frFR = { ROUTE_BUY_TITLE = "Allez à l'hôtel des ventes", ROUTE_BUY_LINE = "Acheter %d/%d %s" },
            esES = { ROUTE_BUY_TITLE = "Ve a la casa de subastas", ROUTE_BUY_LINE = "Comprar %d/%d %s" },
            itIT = { ROUTE_BUY_TITLE = "Vai alla casa d'aste", ROUTE_BUY_LINE = "Compra %d/%d %s" },
            ptBR = { ROUTE_BUY_TITLE = "Vá à casa de leilões", ROUTE_BUY_LINE = "Comprar %d/%d %s" },
            ruRU = { ROUTE_BUY_TITLE = "Идите на аукцион", ROUTE_BUY_LINE = "Купить %d/%d %s" },
            koKR = { ROUTE_BUY_TITLE = "경매장으로 가세요", ROUTE_BUY_LINE = "구입 %d/%d %s" },
            zhCN = { ROUTE_BUY_TITLE = "前往拍卖行", ROUTE_BUY_LINE = "购买 %d/%d %s" },
            zhTW = { ROUTE_BUY_TITLE = "前往拍賣場", ROUTE_BUY_LINE = "購買 %d/%d %s" },
        }
        strings.esMX = strings.esES
        for locale, entries in pairs(strings) do
            local t = FDJ.Locales and FDJ.Locales[locale]
            if t then
                for key, value in pairs(entries) do
                    if t[key] == nil then t[key] = value end
                end
            end
        end
    end


    function FDJ.ArrowBuyLines(f, spot, inside)
        if inside or type(spot) ~= "table" or type(spot.buyLines) ~= "table" or #spot.buyLines == 0 or not (f and f.distance) then return end
        local lines = table.concat(spot.buyLines, "\n")
        local text = f.distance:GetText() or ""
        if text:find(lines, 1, true) then return end
        f.distance:SetText(lines .. (text ~= "" and ("\n" .. text) or ""))
    end
    local ROUTE_FAR = 60000
    local ROUTE_KEEP = 0.85
    local function RouteAllowed(name)
        local sides = name and FDJ.ROUTE_DUNGEONS[name]
        return type(sides) == "table" and sides[Faction()] == true
    end
    local function Routes()
        local db = CharDB()
        if type(db.routeDungeons) ~= "table" then db.routeDungeons = {} end
        return db.routeDungeons
    end
    local function RouteSkips(name)
        local db = CharDB()
        if type(db.routeSkip) ~= "table" then db.routeSkip = {} end
        if type(db.routeSkip[name]) ~= "table" then db.routeSkip[name] = {} end




        local wings = FDJ.ROUTE_WINGS and FDJ.ROUTE_WINGS[name]
        if wings and wings.noClass and getmetatable(db.routeSkip[name]) == nil then
            local off = {}
            for _, quest in ipairs((FDJ.DB and FDJ.DB[name] and FDJ.DB[name].quests) or {}) do
                if type(quest) == "table" and quest.classOnly and quest.id then off[quest.id] = true end
            end
            setmetatable(db.routeSkip[name], { __index = off })
        end
        return db.routeSkip[name]
    end






    local function OptedOut(quest, skip)
        return type(quest) == "table" and quest.routeOptIn == true and type(skip) == "table"
            and skip[quest.id] == nil and State(quest.id) == "todo"
    end
    local function RouteOn(name)
        return name ~= nil and Routes()[name] == true and RouteAllowed(name) and IsTracked(name)
    end
    FDJ.IsRouteOn = RouteOn











    function FDJ.ChainAutoQuests()
        local take, turn = {}, {}
        local name = FDJ.ONYXIA_PAGE
        local dungeon = name and FDJ.DB and FDJ.DB[name]
        if type(dungeon) ~= "table" or not dungeon.questChainPage or not IsTracked(name) or Locked(name) then return take, turn end
        if dungeon.noArrow == true or (type(dungeon.noArrow) == "table" and dungeon.noArrow[Faction()] == true) then return take, turn end
        local level = PlayerLevel()
        for _, quest in ipairs(QuestsOf(name)) do
            local info = RowInfo(quest, level)
            if info.state == "ready" or info.state == "log" then
                turn[quest.id] = true
            elseif info.state == "todo" then
                for _, entry in ipairs(ChainSteps(info)) do
                    local id = type(entry.step) == "table" and entry.step.id
                    if type(id) == "number" and not entry.combined then
                        local twin = FDJ.QUEST_TWINS and FDJ.QUEST_TWINS[id]
                        if entry.state == "next" or entry.state == "later" then take[id] = true; if twin then take[twin] = true end
                        elseif entry.state == "log" or entry.state == "ready" then turn[id] = true; if twin then turn[twin] = true end end
                    end
                end
                take[quest.id] = true
            end
        end
        return take, turn
    end

    local function RouteKey(spot)
        return string.format("%s|%.4f|%.4f", tostring(spot.mapID), tonumber(spot.x) or 0, tonumber(spot.y) or 0)
    end








    local function RouteTasks(name)








        local C_Item, GetItemCount, C_QuestLog = C_Item, GetItemCount, C_QuestLog
        if FDJ.routeTestBags then
            local function None() return 0 end
            C_Item = setmetatable({ GetItemCount = None }, { __index = C_Item or {} })
            GetItemCount = None
            C_QuestLog = setmetatable({ GetQuestObjectives = function() return {} end }, { __index = C_QuestLog or {} })
        end



        do
            local db = CharDB()
            local mine = type(db.routeShareSkip) == "table" and db.routeShareSkip[name] or nil
            if type(mine) == "table" then
                for step, questID in pairs(mine) do
                    local has = (FDJ.IsQuestInLog and FDJ.IsQuestInLog(step)) or (FDJ.QuestTurnedIn and FDJ.QuestTurnedIn(step))
                    if has then
                        mine[step] = nil
                        RouteSkips(name)[questID] = nil
                    end
                end
            end
        end
        local level, skip = PlayerLevel(), RouteSkips(name)
        local tasks, byID, before = {}, {}, {}
        local needDungeon = false
        local needBy = {}




        local gates = {}
        local function Gate(quest, task)
            if task and quest.routeGate then
                gates[#gates + 1] = task
                before[#before + 1] = task
            end
        end
        local function Task(id, spot, title, turnIn)
            local task = byID[id]
            if not task then
                if type(spot) ~= "table" or not spot.mapID then return nil end
                task = { id = id, spot = spot, title = title, turnIn = turnIn, key = RouteKey(spot), after = {} }
                byID[id] = task
                tasks[#tasks + 1] = task
            end
            return task
        end
        local function After(task, prev)
            if task and prev and task ~= prev then task.after[prev.id] = true end
        end
        local afterDungeon = {}
        local acceptFirst = {}
        local tripAfter = {}

        local function Have(itemID)
            local count = 0
            if C_Item and type(C_Item.GetItemCount) == "function" then
                local okC, n = pcall(C_Item.GetItemCount, itemID)
                count = okC and tonumber(n) or 0
            elseif type(GetItemCount) == "function" then
                local okC, n = pcall(GetItemCount, itemID)
                count = okC and tonumber(n) or 0
            end
            return count or 0
        end


















        local function Pickups(quest, prev)
            local withRun = {}
            local stopOf = {}
            for _, item in ipairs(type(quest.routePickups) == "table" and quest.routePickups or {}) do
                if type(item) == "table" and type(item.map) == "table" and item.map.mapID
                    and Have(item[1]) < (tonumber(item[3]) or 1) then
                    local getInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
                    local okN, itemName = pcall(getInfo, item[1])
                    itemName = (okN and type(itemName) == "string" and itemName ~= "") and itemName or tostring(item[2])




                    local at = item.map
                    if type(quest.routePickupsLine) == "string" then
                        at = {}
                        for k, v in pairs(item.map) do at[k] = v end
                        at.pickUpQuiet = true
                        at.buyLines = { "|cff59ff59" .. T(quest.routePickupsLine) .. "|r" }
                        for _, other in ipairs(quest.routePickups) do
                            if type(other) == "table" then
                                local need = tonumber(other[3]) or 1
                                local okO, otherName = pcall(getInfo, other[1])
                                otherName = (okO and type(otherName) == "string" and otherName ~= "") and otherName or tostring(other[2])
                                at.buyLines[#at.buyLines + 1] = "|cffffffff" .. (FDJ.LOOT_LINE_ICON or "") .. math.min(Have(other[1]), need) .. "/" .. need .. " " .. otherName .. "|r"
                            end
                        end
                    end
                    local go = Task("goto:" .. quest.id .. ":" .. tostring(item[1]), at, itemName, true)
                    After(go, prev)
                    if go then stopOf[item[1]] = go end
                    if go and item.afterItem then After(go, stopOf[item.afterItem]) end
                    if go then
                        go.exact = not (FDJ.RouteDropArea and FDJ.RouteDropArea(item.map, item[1]))
                        if item.withRun then
                            afterDungeon[#afterDungeon + 1] = go
                            withRun[#withRun + 1] = go
                        else
                            before[#before + 1] = go
                        end
                    end
                end
            end
            return withRun
        end


        local function Buy(quest)
            local spot = FDJ.ROUTE_AUCTION and FDJ.ROUTE_AUCTION[Faction()]
            if type(quest.routeBuy) ~= "table" or type(spot) ~= "table" then return nil end

            local more = FDJ.ROUTE_AUCTION_MORE and FDJ.ROUTE_AUCTION_MORE[Faction()]
            if type(more) == "table" and #more > 0 and FDJ.WayCost then
                local okC, best = pcall(FDJ.WayCost, nil, spot)
                best = okC and tonumber(best) or nil
                for _, other in ipairs(more) do
                    local okO, cost = pcall(FDJ.WayCost, nil, other)
                    cost = okO and tonumber(cost) or nil
                    if cost and (not best or cost < best) then spot, best = other, cost end
                end
            end
            local missing, lines = false, {}
            for _, item in ipairs(quest.routeBuy) do
                local need, count = tonumber(item[3]) or 1, 0
                if C_Item and type(C_Item.GetItemCount) == "function" then
                    local okC, n = pcall(C_Item.GetItemCount, item[1])
                    count = okC and tonumber(n) or 0
                elseif type(GetItemCount) == "function" then
                    local okC, n = pcall(GetItemCount, item[1])
                    count = okC and tonumber(n) or 0
                end
                local getInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
                local okN, itemName = pcall(getInfo, item[1])
                itemName = (okN and type(itemName) == "string" and itemName ~= "") and itemName or tostring(item[2])
                if count < need then missing = true end

                lines[#lines + 1] = (count < need and "|cffe8e8e8" or "|cff9d9d9d") .. T("ROUTE_BUY_LINE", math.min(count, need), need, itemName) .. "|r"
            end
            if not missing then return nil end
            local at = {}
            for k, v in pairs(spot) do at[k] = v end
            at.buyLines = lines
            local task = Task("buy:" .. quest.id, at, T("ROUTE_BUY_TITLE"), false)
            if task then task.buy = lines end
            return task
        end



        local function WingDone(quest)
            local mine = type(quest.routeWings) == "table" and quest.routeWings[name]
            if type(mine) ~= "table" then return false end
            if not (C_QuestLog and type(C_QuestLog.GetQuestObjectives) == "function") then return false end
            local ok, list = pcall(C_QuestLog.GetQuestObjectives, quest.id)
            if not ok or type(list) ~= "table" then return false end
            for _, n in ipairs(mine) do
                local objective = list[n]
                if type(objective) ~= "table" or objective.finished ~= true then return false end
            end
            return true
        end





        local function PartMissing(quest, other)

            local parts = type(quest.routeParts) == "table" and quest.routeParts or quest.requiredItems
            for _, item in ipairs(type(parts) == "table" and parts or {}) do
                if type(item) == "table" and type(item[1]) == "number" and type(item.dungeon) == "string"
                    and (item.dungeon ~= name) == other then
                    local have = 0
                    if C_Item and type(C_Item.GetItemCount) == "function" then
                        local okC, n = pcall(C_Item.GetItemCount, item[1])
                        have = okC and tonumber(n) or 0
                    elseif type(GetItemCount) == "function" then
                        local okC, n = pcall(GetItemCount, item[1])
                        have = okC and tonumber(n) or 0
                    end
                    if (have or 0) < (tonumber(item.count) or tonumber(item[3]) or 1) then return true end
                end
            end
            return false
        end








        local tripNow
        do
            local have, waiting = false, false
            for _, quest in ipairs(QuestsOf(name)) do
                if not skip[quest.id] and not OptedOut(quest, skip) then
                    local info = RowInfo(quest, level)
                    if info.state == "todo" then
                        for _, entry in ipairs(ChainSteps(info)) do
                            local need = entry.details and entry.details.requires
                            if type(need) == "number" and level and level < need and entry.state ~= "done" then break end
                            if entry.details and entry.details.routeGoBack then
                                if entry.state == "log" or entry.state == "ready" then
                                    have = true
                                elseif entry.state == "next" or entry.state == "later" then
                                    waiting = true
                                end
                            end
                        end
                    end
                end
            end
            tripNow = have and not waiting
        end
        for _, quest in ipairs(QuestsOf(name)) do
            if not skip[quest.id] and not OptedOut(quest, skip) then
                local info = RowInfo(quest, level)
                local id = quest.id
                if info.state == "log" and quest.routeBuy then


                    local hand = Task("turn:" .. id, TurnInSpot(quest), info.name, true)
                    After(hand, Buy(quest))
                elseif info.state == "ready" then
                    local ready = Task("turn:" .. id, info.turnin, info.name, true)






                    if ready then before[#before + 1] = ready; ready.readyOut = true end
                    if not ready and info.dungeonTurnin then needDungeon = true; needBy[quest.id] = needBy[quest.id] or "handin" end
                    Gate(quest, ready)
                elseif quest.routeDrop and (info.state == "log" or info.state == "todo") then




                    if info.state == "log" then
                        Task("turn:" .. id, TurnInSpot(quest), info.name, true)
                    elseif not info.low then
                        needDungeon = true; needBy[quest.id] = true
                    end
                elseif info.state == "log" and type(quest.routeRunInArea) == "table" and type(quest.routeRunInArea[Faction()]) == "table"
                    and type(quest.routeRunInArea[Faction()].spot) == "table" then











                    local area = quest.routeRunInArea[Faction()]
                    local spot = {}
                    for k, v in pairs(area.spot) do spot[k] = v end

                    if not area.noGroup then spot.hintKey, spot.hintAlways, spot.runIn = "ROUTE_GROUP_RUNIN", true, true end
                    spot.goalLineKey, spot.goalNoteKey = area.lineKey, area.noteKey
                    local go = Task("goto:" .. id, spot, info.name, true)
                    before[#before + 1] = go

                    for _, other in ipairs(tasks) do
                        if go and other ~= go and other.key == go.key and other.spot.runIn then
                            if spot.goalLineKey and not other.spot.goalLineKey then After(other, go)
                            elseif other.spot.goalLineKey and not spot.goalLineKey then After(go, other) end
                        end
                    end
                elseif info.state == "log" then
                    if info.goTo then







                        local spot = info.turnin
                        if quest.routeRunIn and type(spot) == "table" then
                            local copy = {}
                            for k, v in pairs(spot) do copy[k] = v end
                            copy.hintKey, copy.hintAlways, copy.runIn = "ROUTE_GROUP_RUNIN", true, true
                            spot = copy
                        end
                        before[#before + 1] = Task("goto:" .. id, spot, info.name, true)
                    elseif quest.routeNoRun then

                        Gate(quest, Task("turn:" .. id, TurnInSpot(quest), info.name, true))
                    elseif type(quest.routeRunItem) == "table" and Have(quest.routeRunItem[1]) >= (tonumber(quest.routeRunItem[3]) or 1) then







                        local useAt = type(quest.routeRunItem.map) == "table" and quest.routeRunItem.map or TurnInSpot(quest)
                        local go = Task("goto:" .. id, useAt, info.name, true)
                        if go then go.exact = true end

                        After(Task("turn:" .. id, TurnInSpot(quest), info.name, true), go)
                    elseif WingDone(quest) then


                    elseif PartMissing(quest, true) then


                        if PartMissing(quest, false) then needDungeon = true; needBy[quest.id] = true end
                    else
                        needDungeon = true; needBy[quest.id] = true
                        local hand = Task("turn:" .. id, TurnInSpot(quest), info.name, true)
                        afterDungeon[#afterDungeon + 1] = hand
                        for _, go in ipairs(Pickups(quest, nil)) do After(hand, go) end






                        for _, goal in ipairs(type(quest.routeGoals) == "table" and quest.routeGoals or {}) do
                            if type(goal) == "table" and type(goal.spot) == "table" and goal.spot.mapID
                                and Have(goal[1]) < (tonumber(goal[2]) or 1) then
                                local go = Task("goto:" .. id .. ":" .. tostring(goal[1]), goal.spot, info.name, true)
                                if go then
                                    if goal.spot.exact then go.exact = true end
                                    before[#before + 1] = go
                                    After(hand, go)
                                end
                            end
                        end
                        if type(quest.routeRunBuy) == "table" then
                            local buy = Buy({ id = id, routeBuy = quest.routeRunBuy })
                            if buy then
                                before[#before + 1] = buy
                                After(hand, buy)
                            end
                        end

                    end
                elseif info.state == "todo" then









                    local steps, tooLow = {}, false
                    local cut = info.low and true or false










                    local choice = type(quest.routeChoice) == "table" and quest.routeChoice or nil
                    local shortWay = choice and FDJ.RouteShortWay and FDJ.RouteShortWay(name, quest) or false
                    local chainEntries = ChainSteps(info)
                    local pastOptional = shortWay
                    if choice and not pastOptional then
                        for _, entry in ipairs(chainEntries) do
                            if not entry.step.optional and entry.state ~= "next" and entry.state ~= "later" and entry.state ~= "item" then
                                pastOptional = true
                                break
                            end
                        end
                    end
                    local function ViaEntry(entry)
                        local id = choice.via
                        if TurnedIn(id) then return nil end
                        local d = (FDJ.QUEST_PREREQ_DETAILS and FDJ.QUEST_PREREQ_DETAILS[id]) or {}
                        local via = { step = { id = id, name = entry.step.name }, index = entry.index, details = d,
                            name = entry.name, label = entry.label }
                        if InLog(id) then
                            via.state = (FDJ.IsQuestFinished and FDJ.IsQuestFinished(id)) and "ready" or "log"
                            via.turnin = TurnInSpot({ id = id, turnin = d.turnin, turninMap = d.turninMap })
                        else
                            via.state = "next"
                            via.start = StartSpot({ id = id, pickup = d.pickup, startMap = d.map })
                        end
                        return via
                    end
                    for _, entry in ipairs(chainEntries) do
                        if entry.state == "next" or entry.state == "later" or entry.state == "log" or entry.state == "ready" then
                            if pastOptional and entry.step.optional then

                            else
                                if shortWay and entry.step.id == choice.replaces then entry = ViaEntry(entry) end
                                if entry then
                                    local needs = entry.details and entry.details.requires
                                    if type(needs) == "number" and level and level < needs then cut = true break end
                                    steps[#steps + 1] = entry
                                end
                            end
                        end
                    end
                    if not tooLow then
                        local last, pairBase
                        local buy, buyFrom = Buy(quest), nil
                        for _, entry in ipairs(steps) do
                            local sid, d = entry.step.id, entry.details or {}




                            local looted = nil
                            if (entry.state == "next" or entry.state == "later") and type(d.lootItem) == "table" then
                                local count = 0
                                if C_Item and type(C_Item.GetItemCount) == "function" then
                                    local okC, n = pcall(C_Item.GetItemCount, d.lootItem[1])
                                    count = okC and tonumber(n) or 0
                                elseif type(GetItemCount) == "function" then
                                    local okC, n = pcall(GetItemCount, d.lootItem[1])
                                    count = okC and tonumber(n) or 0
                                end
                                if count and count > 0 then looted = d.lootItem end
                            end





                            local fromDungeon = entry.step.startsInDungeon and (entry.state == "next" or entry.state == "later")
                            if fromDungeon and type(d.startItem) == "table" then
                                local count = 0
                                if C_Item and type(C_Item.GetItemCount) == "function" then
                                    local okC, n = pcall(C_Item.GetItemCount, d.startItem[1])
                                    count = okC and tonumber(n) or 0
                                elseif type(GetItemCount) == "function" then
                                    local okC, n = pcall(GetItemCount, d.startItem[1])
                                    count = okC and tonumber(n) or 0
                                end
                                if count and count > 0 then looted, fromDungeon = d.startItem, false end
                            end










                            if (entry.state == "next" or entry.state == "later") and not entry.step.startsInDungeon
                                and type(d.startItem) == "table" and type(d.dropMap) == "table" and d.dropMap.mapID then
                                if Have(d.startItem[1]) > 0 then
                                    looted = d.startItem







                                    local spot = {}
                                    for k, v in pairs(d.dropMap) do spot[k] = v end
                                    spot.detail = "Accept the quest"
                                    spot.clickItem = { d.startItem[1], d.startItem[2] }
                                    spot.goalNear = 100000
                                    local accept = Task("goto:" .. sid .. ":accept", spot, (entry.arrowName or entry.name), true)
                                    After(accept, last)
                                    if accept then
                                        before[#before + 1] = accept
                                        acceptFirst[#acceptFirst + 1] = accept
                                    end
                                    last = accept or last
                                else
                                    local farm = Task("goto:" .. sid .. ":drop", FDJ.RouteNoted(d.dropMap, d), (entry.arrowName or entry.name), true)
                                    After(farm, last)
                                    if farm then before[#before + 1] = farm end
                                    last = farm or last
                                end
                            end




                            local pair = entry.step.together and last or nil
                            if pair then last = pairBase end





                            if entry.step.alongside and not pair then last = pairBase end
                            pairBase = last
                            if (entry.state == "next" or entry.state == "later") and not looted then
                                local take = Task("take:" .. sid, FDJ.RouteNoted(StartSpot({ id = sid, pickup = d.pickup, startMap = d.map, startItem = d.startItem }), d), (entry.arrowName or entry.name), false)
                                After(take, last)
                                for _, need in ipairs(type(entry.step.alsoAfter) == "table" and entry.step.alsoAfter or {}) do After(take, byID["turn:" .. tostring(need)]) end
                                if take and not entry.step.startsInDungeon then before[#before + 1] = take end
                                if take then take.goalsOf = d end
                                last = take or last
                            end







                            if entry.state == "log" and type(d.objectiveMap) == "table" and d.objectiveMap.mapID
                                and type(d.objectiveSpots) ~= "table" then
                                local go = Task("goto:" .. sid, FDJ.RouteNoted(d.objectiveMap, d), (entry.arrowName or entry.name), true)
                                After(go, last)
                                if go and not entry.step.startsInDungeon then before[#before + 1] = go end
                                last = go or last
                            end







                            local goals
                            if entry.state == "log" then
                                local buyList = type(d.routeBuy) == "table" and d.routeBuy or nil
                                for _, goal in ipairs(type(d.routeGoals) == "table" and d.routeGoals or {}) do
                                    if type(goal) == "table" and type(goal.spot) == "table" and goal.spot.mapID
                                        and Have(goal[1]) < (tonumber(goal[2]) or 1) then





                                        if type(goal.rep) == "table" and FDJ.RepNeedLines and FDJ.RepNeedLines(goal.rep) then
                                            local merged = {}
                                            for _, b in ipairs(buyList or {}) do merged[#merged + 1] = b end
                                            merged[#merged + 1] = { goal[1], goal.name or ("item:" .. tostring(goal[1])), tonumber(goal[2]) or 1 }
                                            buyList = merged
                                        else
                                            local go = Task("goto:" .. sid .. ":" .. tostring(goal[1]), goal.spot, (entry.arrowName or entry.name), true)
                                            After(go, last)
                                            if go then
                                                goals = goals or {}
                                                goals[#goals + 1] = go
                                            end
                                        end
                                    end
                                end
                                local stepBuy = type(buyList) == "table" and Buy({ id = sid, routeBuy = buyList }) or nil
                                if stepBuy then
                                    After(stepBuy, last)
                                    goals = goals or {}
                                    goals[#goals + 1] = stepBuy
                                end
                            end








                            local finds
                            if entry.state == "log" and type(d.objectiveSpots) == "table"
                                and C_QuestLog and type(C_QuestLog.GetQuestObjectives) == "function" then
                                local okO, list = pcall(C_QuestLog.GetQuestObjectives, sid)
                                for i, spot in pairs(d.objectiveSpots) do
                                    local objective = okO and type(list) == "table" and list[i] or nil
                                    local known = true


                                    if type(i) == "string" then
                                        known = false
                                        for n, o in ipairs(okO and type(list) == "table" and list or {}) do
                                            if type(o) == "table" and type(o.text) == "string" and o.text:lower():find(i:lower(), 1, true) then
                                                objective, known = o, true
                                                if FDJ.ObjectiveDone(sid, n, o) then known = false end
                                                break
                                            end
                                        end
                                    end
                                    if known and type(spot) == "table" and spot.mapID and (type(i) == "string" or not FDJ.ObjectiveDone(sid, i, objective)) then
                                        local go = Task("goto:" .. sid .. ":o" .. tostring(i), spot, (entry.arrowName or entry.name), true)
                                        After(go, last)
                                        if go then









                                            local killing = type(objective) == "table" and objective.type == "monster"
                                                and not (type(spot) == "table" and spot.exact)
                                            go.exact = not killing
                                            if not entry.step.startsInDungeon then before[#before + 1] = go end
                                            finds = finds or {}
                                            finds[#finds + 1] = go
                                        end
                                    end
                                end
                            end





                            local stops
                            local ownRun = false
                            if entry.state == "log" and type(d.requiredItems) == "table" then
                                for _, item in ipairs(d.requiredItems) do
                                    if type(item) == "table" and item.dungeon == name and type(item[1]) == "number"
                                        and Have(item[1]) < (tonumber(item.count) or 1) then
                                        ownRun = true
                                    end

                                    if type(item) == "table" and type(item.map) == "table" and item.map.mapID and not item.noRouteStop
                                        and item.dungeon ~= name then
                                        local count = 0
                                        if C_Item and type(C_Item.GetItemCount) == "function" then
                                            local okC, n = pcall(C_Item.GetItemCount, item[1])
                                            count = okC and tonumber(n) or 0
                                        elseif type(GetItemCount) == "function" then
                                            local okC, n = pcall(GetItemCount, item[1])
                                            count = okC and tonumber(n) or 0
                                        end




                                        if FDJ.RouteItemWanted and FDJ.RouteItemWanted(sid, item, count) then
                                            local go = Task("goto:" .. sid .. ":" .. tostring(item[1]), item.map, tostring(item[2] or (entry.arrowName or entry.name)), true)
                                            After(go, last)
                                            if go then






                                                go.exact = not (FDJ.RouteDropArea and FDJ.RouteDropArea(item.map, item[1]))
                                                if not entry.step.startsInDungeon then before[#before + 1] = go end
                                                stops = stops or {}
                                                stops[#stops + 1] = go
                                            end
                                        end
                                    end
                                end
                            end

                            for _, find in ipairs(finds or {}) do
                                for _, stop in ipairs(stops or {}) do After(find, stop) end
                            end


                            if not entry.step.acceptOnly then
                                local handSpot = TurnInSpot({ id = sid, turnin = d.turnin, turninMap = d.turninMap })
                                if looted and type(handSpot) == "table" then
                                    local copy = {}
                                    for k, v in pairs(handSpot) do copy[k] = v end
                                    copy.useItem = looted
                                    handSpot = copy
                                end
                                local hand = Task("turn:" .. sid, handSpot, (entry.arrowName or entry.name), true)








                                if hand and entry.state == "log" and not goals and not finds and not stops
                                    and not (type(d.objectiveMap) == "table" and d.objectiveMap.mapID)
                                    and FDJ.RouteOpenItemsOnly and FDJ.RouteOpenItemsOnly(sid) then
                                    hand.wait = true
                                end
                                After(hand, last)
                                for _, need in ipairs(type(entry.step.alsoAfter) == "table" and entry.step.alsoAfter or {}) do After(hand, byID["turn:" .. tostring(need)]) end
                                buyFrom = last
                                for _, go in ipairs(stops or {}) do After(hand, go) end
                                for _, go in ipairs(finds or {}) do After(hand, go) end
                                for _, go in ipairs(goals or {}) do After(hand, go) end
                                After(hand, pair)


                                if hand and not entry.step.startsInDungeon and not entry.step.needsDungeon and not ownRun then before[#before + 1] = hand end
                                if hand and ownRun then
                                    needDungeon = true; needBy[quest.id] = true
                                    afterDungeon[#afterDungeon + 1] = hand
                                end






                                if hand and (entry.step.needsDungeon or fromDungeon) and entry.state ~= "ready" then
                                    needDungeon = true; needBy[quest.id] = true
                                    afterDungeon[#afterDungeon + 1] = hand
                                end














                                local with = type(d.routeReadyWith) == "table" and d.routeReadyWith or nil
                                local trip = nil
                                if hand and d.routeReadyBefore and entry.state == "ready" and with and not TurnedIn(with[1]) then
                                    if InLog(with[1]) and tripNow then
                                        trip = "now"
                                    elseif not skip[with[2]] and State(with[2]) ~= "done" then
                                        trip = "ahead"
                                    end
                                end
                                if trip == "now" then
                                    before[#before + 1] = hand
                                    tripAfter[#tripAfter + 1] = { hand, "turn:" .. tostring(with[1]) }
                                elseif trip == "ahead" then
                                    needDungeon = true; needBy[quest.id] = true
                                    afterDungeon[#afterDungeon + 1] = hand
                                elseif hand and d.routeReadyBefore and entry.state == "ready" and type(hand.spot) == "table" then
                                    if skip["late:" .. sid] then
                                        needDungeon = true; needBy[quest.id] = true
                                        afterDungeon[#afterDungeon + 1] = hand
                                        cut = true
                                    else
                                        before[#before + 1] = hand
                                        local copy = {}
                                        for k, v in pairs(hand.spot) do copy[k] = v end
                                        copy.noteKey = "ROUTE_TURNIN_NOW"
                                        hand.spot, hand.skipQuest = copy, "late:" .. sid
                                    end
                                end










                                if hand and d.routeGoBack and (entry.state == "ready" or entry.state == "log") and type(hand.spot) == "table" then
                                    if tripNow then
                                        before[#before + 1] = hand
                                        local copy = {}
                                        for k, v in pairs(hand.spot) do copy[k] = v end
                                        copy.noteKey, copy.noteArg, copy.showInside = d.routeGoBack, (entry.arrowName or entry.name), true
                                        hand.spot = copy
                                        for _, after in ipairs(type(d.routeTripAfter) == "table" and d.routeTripAfter or {}) do
                                            tripAfter[#tripAfter + 1] = { hand, after }
                                        end
                                    else
                                        needDungeon = true; needBy[quest.id] = true
                                        afterDungeon[#afterDungeon + 1] = hand
                                    end
                                end
                                last = hand or last
                            end
                        end
                        if not cut then





                        if buy and quest.routeBuyFirst then













                            before[#before + 1] = buy
                        elseif buy then
                            if last and tostring(last.id):find("^turn:") then
                                After(buy, buyFrom)
                                for _, task in ipairs(afterDungeon) do
                                    if task == last then afterDungeon[#afterDungeon + 1] = buy break end
                                end
                                After(last, buy)
                            else
                                After(buy, last)
                                last = buy
                            end
                        end





                        local startSpot = StartSpot(quest)




                        if (quest.routeGroupFirst or quest.routeGroupNow) and type(startSpot) == "table" then
                            local copy = {}
                            for k, v in pairs(startSpot) do copy[k] = v end
                            copy.hint = T(quest.routeGroupNow and "ROUTE_GROUP_NOW" or "ROUTE_GROUP_FIRST", (FDJ.LocalizeDungeonName and FDJ.LocalizeDungeonName(name)) or name)
                            copy.hintAlways = true
                            copy.groupNow = quest.routeGroupNow and true or nil
                            startSpot = copy
                        end
                        local take = Task("take:" .. id, startSpot, info.name, false)
                        After(take, last)
                        if not quest.routeBuyFirst then After(take, buy) end
                        if take and not quest.routeNoRun then before[#before + 1] = take end
                        local withRun = take and Pickups(quest, take) or {}



                        local inside = type(quest.pickup) == "string" and quest.pickup:lower():find("inside", 1, true) ~= nil
                        local endsInside = type(quest.turnin) == "string" and quest.turnin:lower():find("inside", 1, true) ~= nil




                        if quest.startsInDungeon == true then
                            inside = true
                            if FDJ.TurnInInsideDungeon and FDJ.TurnInInsideDungeon(quest.turnin, name) == true then endsInside = true end
                        end
                        if quest.routeNoRun then


                            local hand = Task("turn:" .. id, TurnInSpot(quest), info.name, true)
                            After(hand, take or last)
                            if quest.routeGate and take then before[#before + 1] = take end
                            Gate(quest, hand)
                        elseif take or info.dungeonStart or inside or last then
                            needDungeon = true; needBy[quest.id] = true
                            if not endsInside then
                                local hand = Task("turn:" .. id, TurnInSpot(quest), info.name, true)
                                After(hand, take or last)
                                if quest.routeBuyFirst then After(hand, buy) end
                                for _, go in ipairs(withRun) do After(hand, go) end
                                afterDungeon[#afterDungeon + 1] = hand
                            end
                        end
                        end
                    end
                end
            end
        end
















        do
            local ROUTE_CRUMB_NEAR = 100
            local passed = type(CharDB().routeCrumbPassed) == "table" and CharDB().routeCrumbPassed or {}
            local function Mark(spot, id)
                local copy = {}
                for k, v in pairs(spot) do copy[k] = v end
                copy.crumbQuest = id
                return copy
            end
            local all = {}
            for _, q in ipairs((FDJ.DB[name] and FDJ.DB[name].quests) or {}) do
                if type(q) == "table" and q.id then all[q.id] = q end
            end
            local function Near(spot, list)
                if type(spot) ~= "table" or not spot.mapID or not FDJ.WayCost then return false end
                for _, task in ipairs(list) do
                    if type(task.spot) == "table" and task.spot.mapID == spot.mapID then
                        local ok, cost = pcall(FDJ.WayCost, task.spot, spot)
                        if ok and type(cost) == "number" and cost <= ROUTE_CRUMB_NEAR then return true end
                    end
                end
                return false
            end
            for _, quest in ipairs(QuestsOf(name)) do
                local link = type(quest.noteQuestLink) == "table" and quest.noteQuestLink or nil
                local crumb = link and all[link.id] or nil
                if crumb and crumb.hideFromMainList and not skip[quest.id] and not skip[crumb.id] and not passed[crumb.id]
                    and Matches(crumb, Faction()) and RowInfo(quest, level).state ~= "done" then


                    local gone = FDJ.RouteCrumbGone(quest, crumb.id)
                    local info = RowInfo(crumb, level)
                    local inside = FDJ.TurnInInsideDungeon and FDJ.TurnInInsideDungeon(crumb.turnin, name) or false
                    local hand = (not inside) and TurnInSpot(crumb) or nil
                    local title = Field(crumb.id, "name", crumb.name)
                    if info.state == "todo" and not info.low and not gone then
                        local start = StartSpot(crumb)
                        if start and Near(start, before) and (inside or (hand and Near(hand, tasks))) then
                            local take = Task("take:" .. crumb.id, Mark(start, crumb.id), title, false)
                            if take then
                                before[#before + 1] = take
                                if inside then needDungeon = true; needBy[quest.id] = true end
                                if hand then After(Task("turn:" .. crumb.id, Mark(hand, crumb.id), title, true), take) end
                            end
                        end
                    elseif (info.state == "log" or info.state == "ready") and hand and Near(hand, tasks) then
                        Task("turn:" .. crumb.id, Mark(hand, crumb.id), title, true)
                    end
                end
            end
        end
        local entrance = FDJ.DB[name] and FDJ.DB[name].entrance
        for _, w in ipairs(tripAfter) do After(w[1], byID[w[2]]) end
        do
            local own = FDJ.ROUTE_ENTRANCES and FDJ.ROUTE_ENTRANCES[name] and FDJ.ROUTE_ENTRANCES[name][Faction()]







            local landed = false
            if type(own) == "table" and type(own.landed) == "table" and C_Map and type(C_Map.GetPlayerMapPosition) == "function" then
                local l = own.landed
                local ok, pos = pcall(C_Map.GetPlayerMapPosition, l.mapID, "player")
                local ux, uy
                if ok and pos and type(pos.GetXY) == "function" then ux, uy = pos:GetXY() elseif ok and type(pos) == "table" then ux, uy = pos.x, pos.y end
                if type(ux) == "number" and type(uy) == "number" and not (type(issecretvalue) == "function" and (issecretvalue(ux) or issecretvalue(uy))) then
                    landed = ux >= l.x0 and ux <= l.x1 and uy >= l.y0 and uy <= l.y1
                end
            end
            if type(own) == "table" and landed and type(own.landed.spot) == "table" then
                entrance = own.landed.spot
            elseif type(own) == "table" and type(own.spot) == "table"
                and (own.always or byID["turn:" .. tostring(own.quest)] or (FDJ.QuestTurnedIn and FDJ.QuestTurnedIn(own.quest))) then
                entrance = own.spot
            end
        end
        if needDungeon and type(entrance) == "table" and entrance.mapID then
            local title = (FDJ.LocalizeDungeonName and FDJ.LocalizeDungeonName(name)) or name
            local door = { id = "entrance", spot = entrance, title = title, entrance = true, key = RouteKey(entrance), after = {} }




            local doorNote = FDJ.DB[name] and FDJ.DB[name].routeDoorNote

            if type(doorNote) == "table" and doorNote.quest and doorNote.key and type(door.spot) == "table"
                and (doorNote.faction == nil or doorNote.faction == Faction())
                and not skip[doorNote.quest] and not TurnedIn(doorNote.quest) and not InLog(doorNote.quest) then
                local copy = {}
                for k, v in pairs(door.spot) do copy[k] = v end
                copy.noteKey = doorNote.key
                door.spot = copy
            end
            for _, task in ipairs(afterDungeon) do
                if task then task.after.entrance = true end
            end















            if FDJ.RouteHereAtDoor and FDJ.RouteHereAtDoor(name, entrance) then
                tasks.hereAtDoor = true
                local quests, need, list = {}, {}, {}
                for id in pairs(needBy) do quests[id] = true end
                for _, quest in ipairs(QuestsOf(name)) do
                    if quest.routeDoorLast then quests[quest.id] = true end
                end
                local function Need(task)
                    if task and not need[task.id] then need[task.id] = true; list[#list + 1] = task end
                end
                for _, task in ipairs(gates) do Need(task) end



                for _, task in ipairs(tasks) do
                    local n = tonumber(tostring(task.id):match("^%a+:(%d+)"))
                    if (n and quests[n]) or (type(task.spot) == "table" and task.spot.runIn) then Need(task) end
                end
                local i = 1
                while list[i] do
                    for id in pairs(list[i].after) do Need(byID[id]) end
                    i = i + 1
                end








                local PASSED_NEAR = 100


                local function AfterRun(task, seen)
                    if task.after.entrance then return true end
                    seen = seen or {}
                    seen[task.id] = true
                    for id in pairs(task.after) do
                        local other = byID[id]
                        if other and not seen[id] and AfterRun(other, seen) then return true end
                    end
                    return false
                end
                local function PassedBy(task)
                    local spot = task.spot
                    if type(spot) ~= "table" or not spot.mapID or not FDJ.WayCost then return false end
                    for _, other in ipairs(list) do
                        local at = other.spot
                        if other ~= task and other.id ~= "entrance" and type(at) == "table" and at.mapID == spot.mapID
                            and not AfterRun(other) then
                            local ok, cost = pcall(FDJ.WayCost, at, spot)
                            if ok and type(cost) == "number" and cost <= PASSED_NEAR then return true end
                        end
                    end
                    return false
                end







                local okIn, inRun = pcall(IsInInstance)
                inRun = okIn and inRun and true or false
                tasks.inRun = inRun
                for _, task in ipairs(before) do
                    if inRun and task.readyOut and not need[task.id] and not task.after.entrance and not FDJ.RouteByTheDoor(name, task.spot, entrance)
                        and not PassedBy(task) then
                        task.after.entrance = true
                    end
                end
            end



            local function WaitsForDoor(task, seen)
                if task.after.entrance then return true end
                seen[task.id] = true
                for id in pairs(task.after) do
                    local other = byID[id]
                    if other and not seen[id] and WaitsForDoor(other, seen) then return true end
                end
                return false
            end
            for _, task in ipairs(before) do
                if not WaitsForDoor(task, {}) then door.after[task.id] = true end
            end







            local handInOnly = next(needBy) ~= nil
            for _, why in pairs(needBy) do
                if why ~= "handin" then handInOnly = false break end
            end
            if handInOnly then
                for _, task in ipairs(tasks) do
                    if task ~= door and not WaitsForDoor(task, {}) then door.after[task.id] = true end
                end
            end


            local function WaitsFor(task, id, seen)
                if task.after[id] then return true end
                seen[task.id] = true
                for other in pairs(task.after) do
                    local t = byID[other]
                    if t and not seen[other] and WaitsFor(t, id, seen) then return true end
                end
                return false
            end
            for _, gate in ipairs(gates) do
                for _, task in ipairs(before) do
                    if task ~= gate and not WaitsForDoor(task, {}) and not WaitsFor(task, gate.id, {}) then
                        gate.after[task.id] = true
                    end
                end
            end












            for _, quest in ipairs(QuestsOf(name)) do
                if quest.routeDoorLast then
                    local mine = { [quest.id] = true }
                    for _, step in ipairs((FDJ.QUEST_PREREQ_CHAINS and FDJ.QUEST_PREREQ_CHAINS[quest.id]) or {}) do
                        if type(step) == "table" and step.id then mine[step.id] = true end
                    end
                    for _, task in ipairs(before) do
                        local n = type(task.id) == "string" and tonumber(task.id:match("^%a+:(%d+)"))
                        if n and mine[n] then task.doorLast = true end
                    end
                end
            end


















            for _, quest in ipairs(QuestsOf(name)) do
                if quest.routeAwayFromDoor then
                    for _, task in ipairs(before) do
                        if task.id == "take:" .. tostring(quest.id) then task.awayFromDoor = true end
                    end
                end
            end
            local site = FDJ.ROUTE_ON_WAY and FDJ.ROUTE_ON_WAY[name] and FDJ.ROUTE_ON_WAY[name].at
            local function InSite(spot)
                local x, y = type(site) == "table" and type(spot) == "table" and tonumber(spot.x), type(spot) == "table" and tonumber(spot.y)
                return (x and y and tonumber(spot.mapID) == tonumber(site.mapID)
                    and x >= site.x0 and x <= site.x1 and y >= site.y0 and y <= site.y1) and true or false
            end




            local atDoor, nearDoor = {}, {}
            local AtDoorNow
            local function AtDoor(task)
                local v = atDoor[task]
                if v == nil then
                    v = AtDoorNow(task)
                    atDoor[task] = v
                end
                return v
            end
            AtDoorNow = function(task)
                if task.awayFromDoor then return false end
                if task.doorLast then return true end
                if type(task.spot) ~= "table" or not FDJ.WayCost then return false end
                if InSite(task.spot) then return true end
                if not (task.id:find("^take:") or task.id:find("^goto:") or task.spot.runIn) then return false end
                local ok, cost = pcall(FDJ.RouteSpotCost, task.spot, entrance)
                return ok and type(cost) == "number" and cost <= 400
            end





            local function NearDoorNow(task)
                if task.awayFromDoor then return false end
                if task.doorLast then return true end
                if type(task.spot) ~= "table" or not FDJ.WayCost then return false end
                if InSite(task.spot) then return true end
                local ok, cost = pcall(FDJ.RouteSpotCost, task.spot, entrance)
                return ok and type(cost) == "number" and cost <= 400
            end
            local function NearDoor(task)
                local v = nearDoor[task]
                if v == nil then
                    v = NearDoorNow(task)
                    nearDoor[task] = v
                end
                return v
            end
            local function NeededOutside(task)
                for _, other in ipairs(before) do
                    if other ~= task and not NearDoor(other) and not WaitsForDoor(other, {}) and WaitsFor(other, task.id, {}) then return true end
                end
                return false
            end
            for _, task in ipairs(before) do
                if AtDoor(task) and not WaitsForDoor(task, {}) and not NeededOutside(task) then
                    for _, other in ipairs(before) do
                        if other ~= task and not AtDoor(other) and not WaitsForDoor(other, {}) and not WaitsFor(other, task.id, {}) then
                            task.after[other.id] = true
                        end
                    end
                end
            end
            byID.entrance = door
            tasks[#tasks + 1] = door



            local only
            for id in pairs(needBy) do
                if only == nil then only = id elseif only ~= id then only = false end
            end
            if only then
                for _, quest in ipairs(QuestsOf(name)) do
                    local info = (quest.id == only and quest.routeLowDrop) and RowInfo(quest, level) or nil
                    if info and info.state ~= "ready" then
                        local copy = {}
                        for k, v in pairs(entrance) do copy[k] = v end
                        copy.noteKey = "ARROW_LOW_DROP"




                        copy.questNamed = true
                        door.spot, door.skipQuest, door.title = copy, only, info.name
                    end
                end
            end
        end








        if #tasks > 0 and FDJ.FlightPathsNear then
            local spots = {}
            for _, task in ipairs(tasks) do spots[#spots + 1] = task.spot end
            local okF, near = pcall(FDJ.FlightPathsNear, spots)





            local byWay = {}
            if FDJ.FlightPathsByPlayer then
                if not (okF and type(near) == "table") then okF, near = true, {} end
                local have = {}
                for _, fp in ipairs(near) do have[fp.key] = true end
                local okP, close = pcall(FDJ.FlightPathsByPlayer, 500)
                for _, fp in ipairs((okP and type(close) == "table") and close or {}) do
                    byWay[fp.key] = true
                    if not have[fp.key] then near[#near + 1] = fp end
                end
            end
            local skipped = type(CharDB().routeFlightSkip) == "table" and CharDB().routeFlightSkip or {}
            for _, fp in ipairs((okF and type(near) == "table") and near or {}) do
                local id = "fp:" .. fp.key






                local okY, yards = false, nil
                if FDJ.YardsToSpot then okY, yards = pcall(FDJ.YardsToSpot, fp.spot) end








                local hereNow, hereLater = false, false
                local hereTasks = {}
                for _, other in ipairs(tasks) do
                    if type(other.id) == "string" and not other.id:find("^fp:") and type(other.spot) == "table" and FDJ.WayCost then
                        local okW, cost = pcall(FDJ.RouteSpotCost, other.spot, fp.spot)
                        if okW and type(cost) == "number" and cost <= 300 then
                            if next(other.after) == nil then hereNow = true hereTasks[#hereTasks + 1] = other else hereLater = true end
                        end
                    end
                end









                local hereDB = CharDB()
                if type(hereDB.routeFlightHere) ~= "table" then hereDB.routeFlightHere = {} end
                if not (okY and type(yards) == "number" and yards <= 250) then
                    hereDB.routeFlightHere[fp.key] = nil
                elseif hereNow then
                    hereDB.routeFlightHere[fp.key] = true
                end
                local hereVisit = hereDB.routeFlightHere[fp.key] == true









                local passing = byWay[fp.key] and okY and type(yards) == "number" and yards <= 500 and not hereLater
                if passing and not (yards <= 250 and hereNow) and FDJ.WayFliesFrom then
                    for _, other in ipairs(tasks) do
                        if not passing then break end
                        if type(other.id) == "string" and not other.id:find("^fp:") and type(other.spot) == "table" then
                            if next(other.after) == nil then
                                local okW, flies = pcall(FDJ.WayFliesFrom, nil, other.spot, fp)
                                if okW and flies then passing = false end
                            end
                            local okC, near = false, nil
                            if passing and FDJ.WayCost then okC, near = pcall(FDJ.WayCost, other.spot, fp.spot) end
                            if passing and okC and type(near) == "number" and near <= 1500 then
                                for _, onward in ipairs(tasks) do
                                    if onward ~= other and type(onward.id) == "string" and not onward.id:find("^fp:") and type(onward.spot) == "table" then
                                        local okW, flies = pcall(FDJ.WayFliesFrom, other.spot, onward.spot, fp)
                                        if okW and flies then passing = false break end
                                    end
                                end
                            end
                        end
                    end
                end
                if not skipped[id] and okY and type(yards) == "number"
                    and ((yards <= 250 and (hereNow or not hereLater or hereVisit)) or passing) then
                    local task = Task(id, fp.spot, T("ROUTE_FLIGHT_PATH", fp.name), false)
                    if task then
                        task.exact = true
                        task.skipQuest = id
                        for _, other in ipairs(hereTasks) do task.after[other.id] = true end







                        acceptFirst[#acceptFirst + 1] = task
                    end
                end
            end
        end







        for _, quest in ipairs(QuestsOf(name)) do
            local step = quest.routeSkipNow and type(quest.routeAsk) == "table" and quest.routeAsk[2] or nil
            if step and not skip[quest.id] then
                for _, task in ipairs(tasks) do
                    local id = type(task.id) == "string" and task.id or ""
                    if id == "take:" .. step or id == "goto:" .. step or id:find("^goto:" .. step .. ":") then task.skipQuest = quest.id end
                end
            end
        end









        for _, quest in ipairs(QuestsOf(name)) do
            local f = type(quest.routeFollow) == "table" and quest.routeFollow[Faction()] or nil










            if type(f) == "table" and type(f.steps) == "table" and not skip[quest.id] then
                local prevHand = byID["turn:" .. quest.id]
                local prevDone = FDJ.QuestTurnedIn and FDJ.QuestTurnedIn(quest.id) or false
                for _, s in ipairs(f.steps) do
                    if type(s) ~= "table" or not s.id or type(s.turnin) ~= "table" then break end
                    if FDJ.QuestTurnedIn and FDJ.QuestTurnedIn(s.id) then
                        prevHand, prevDone = nil, true
                    else
                        local title = Field(s.id, "name", s.name)
                        local inLog = FDJ.IsQuestInLog and FDJ.IsQuestInLog(s.id) or false
                        local take
                        if not inLog then
                            if not (prevHand or prevDone) then break end
                            take = Task("take:" .. s.id, s.from, title, false)
                            After(take, prevHand)
                            if not take then break end
                        end
                        local waits = {}
                        if inLog and not (FDJ.IsQuestFinished and FDJ.IsQuestFinished(s.id)) then
                            for _, goal in ipairs(type(s.goals) == "table" and s.goals or {}) do
                                if type(goal) == "table" and type(goal.spot) == "table" and Have(goal[1]) < (tonumber(goal[2]) or 1) then








                                    local at = goal.spot
                                    if at.buyStop then
                                        at = {}
                                        for k, v in pairs(goal.spot) do at[k] = v end
                                        local name
                                        if C_Item and type(C_Item.GetItemNameByID) == "function" then
                                            local okN, n = pcall(C_Item.GetItemNameByID, goal[1])
                                            if okN and type(n) == "string" and n ~= "" then name = n end
                                        end
                                        name = name or at.goalItemName or ""
                                        local need = tonumber(goal[2]) or 1
                                        local detail = type(at.detail) == "string" and ((FDJ.LocalizeFreeText and FDJ.LocalizeFreeText(at.detail)) or at.detail) or nil
                                        at.buyLines = {}
                                        if detail and detail ~= "" then at.buyLines[#at.buyLines + 1] = "|cff59ff59" .. detail .. "|r" end
                                        at.buyLines[#at.buyLines + 1] = "|cffffffff" .. (FDJ.LOOT_LINE_ICON or "") .. math.min(Have(goal[1]), need) .. "/" .. need .. " " .. name .. "|r"
                                    end
                                    waits[#waits + 1] = Task("goto:" .. s.id .. ":" .. tostring(goal[1]), at, title, true)
                                end
                            end
                            if type(s.use) == "table" then waits[#waits + 1] = Task("goto:" .. s.id, s.use, title, true) end
                        end
                        local hand = Task("turn:" .. s.id, s.turnin, title, true)
                        After(hand, take)
                        for _, w in ipairs(waits) do After(hand, w) end
                        prevHand, prevDone = hand, false
                    end
                end
            end
            if type(f) == "table" and f.id and type(f.turnin) == "table" and not skip[quest.id]
                and not (FDJ.QuestTurnedIn and FDJ.QuestTurnedIn(f.id)) then
                local title = Field(f.id, "name", f.name)
                local given
                if FDJ.IsQuestInLog and FDJ.IsQuestInLog(f.id) then
                    given = Task("turn:" .. f.id, f.turnin, title, true)
                elseif byID["turn:" .. quest.id] then
                    local hand = byID["turn:" .. quest.id]
                    local take = Task("take:" .. f.id, hand.spot, title, false)
                    After(take, hand)
                    given = Task("turn:" .. f.id, f.turnin, title, true)
                    After(given, take)
                elseif needBy[quest.id] and byID.entrance and FDJ.TurnInInsideDungeon
                    and FDJ.TurnInInsideDungeon(quest.turnin, name) == true then




                    given = Task("turn:" .. f.id, f.turnin, title, true)
                    if given then given.after.entrance = true end
                end






                local n = type(f.next) == "table" and f.next or nil
                if given and n and n.id and not (FDJ.IsQuestInLog and FDJ.IsQuestInLog(n.id))
                    and not (FDJ.QuestTurnedIn and FDJ.QuestTurnedIn(n.id)) then
                    local take = Task("take:" .. n.id, given.spot, Field(n.id, "name", n.name), false)
                    After(take, given)




                    if take and type(n.turnin) == "table" then
                        After(Task("turn:" .. n.id, n.turnin, Field(n.id, "name", n.name), true), take)
                    end
                end
            end

            local n = type(f) == "table" and type(f.next) == "table" and f.next or nil
            if n and n.id and type(n.turnin) == "table" and not skip[quest.id]
                and FDJ.IsQuestInLog and FDJ.IsQuestInLog(n.id) and not (FDJ.QuestTurnedIn and FDJ.QuestTurnedIn(n.id)) then
                Task("turn:" .. n.id, n.turnin, Field(n.id, "name", n.name), true)
            end
        end






        for _, quest in ipairs(QuestsOf(name)) do
            if quest.routeLowDrop and not skip[quest.id] and RowInfo(quest, level).state ~= "ready" then
                local mine = tostring(quest.id)
                for _, task in ipairs(tasks) do
                    local id = type(task.id) == "string" and task.id or ""
                    if id == "take:" .. mine or id == "turn:" .. mine or id == "goto:" .. mine or id:find("^goto:" .. mine .. ":") then
                        local copy = {}
                        for k, v in pairs(task.spot) do copy[k] = v end
                        copy.noteKey = "ARROW_LOW_DROP"
                        task.spot, task.skipQuest = copy, quest.id
                    end
                end
            end
        end











        do
            local SHARE_FAR = 1500
            local door = byID.entrance
            local function Far(spot)
                if not (door and type(door.spot) == "table" and type(spot) == "table") then return false end
                if FDJ.SpotContinent then
                    local okA, a = pcall(FDJ.SpotContinent, spot)
                    local okB, b = pcall(FDJ.SpotContinent, door.spot)
                    if okA and okB and a ~= nil and b ~= nil and a ~= b then return true end
                end
                if not FDJ.WayCost then return false end
                local ok, cost = pcall(FDJ.WayCost, spot, door.spot)
                return ok and type(cost) == "number" and cost > SHARE_FAR
            end










            local owner, outside = {}, {}
            for _, quest in ipairs(QuestsOf(name)) do
                if type(quest) == "table" and quest.id and not skip[quest.id] then owner[quest.id] = quest.id end
            end
            for _, quest in ipairs(QuestsOf(name)) do
                if type(quest) == "table" and quest.id and not skip[quest.id] then
                    for _, step in ipairs((FDJ.QUEST_PREREQ_CHAINS and FDJ.QUEST_PREREQ_CHAINS[quest.id]) or {}) do
                        if type(step) == "table" and step.id and not owner[step.id] then
                            owner[step.id] = quest.id
                            if not (step.needsDungeon or step.startsInDungeon) then outside[step.id] = true end
                        end
                    end
                end
            end
            for _, task in ipairs(tasks) do
                local step = type(task.id) == "string" and tonumber(task.id:match("^take:(%d+)$"))
                local questID = step and owner[step]
                if questID and not outside[step] and not task.skipQuest and type(task.spot) == "table" and not task.spot.noteKey
                    and FDJ.IsQuestShareable and FDJ.IsQuestShareable(step) and Far(task.spot) then
                    local copy = {}
                    for k, v in pairs(task.spot) do copy[k] = v end
                    copy.noteKey = "ARROW_SHAREABLE"
                    copy.shareSkip = { dungeon = name, quest = questID, step = step }
                    task.spot = copy
                end
            end
        end








        for _, quest in ipairs(QuestsOf(name)) do
            local far = type(quest.routeFarTurnIn) == "table" and quest.routeFarTurnIn or nil
            local hand = far and not skip[quest.id] and byID["turn:" .. quest.id] or nil
            if hand and type(hand.spot) == "table" then
                local zone = far[FDJ.GetLanguage and FDJ.GetLanguage() or "enUS"] or far.name
                if far.mapID and FDJ.CanUseClientLocalizedText and FDJ.CanUseClientLocalizedText()
                    and C_Map and type(C_Map.GetMapInfo) == "function" then
                    local okM, mapInfo = pcall(C_Map.GetMapInfo, far.mapID)
                    local found = okM and type(mapInfo) == "table" and mapInfo.name or nil
                    if type(found) == "string" and found ~= "" and not (type(issecretvalue) == "function" and issecretvalue(found)) then zone = found end
                end
                local copy = {}
                for k, v in pairs(hand.spot) do copy[k] = v end
                copy.noteKey, copy.noteArg = "ARROW_TURNIN_ZONE", tostring(zone or "")
                hand.spot, hand.skipQuest = copy, quest.id
            end
        end







        for _, quest in ipairs(QuestsOf(name)) do
            local ask = type(quest.routeAskChain) == "table" and quest.routeAskChain or nil
            if ask and ask.dungeon == name and not skip[quest.id] then
                local steps = {}
                for _, step in ipairs((FDJ.QUEST_PREREQ_CHAINS and FDJ.QUEST_PREREQ_CHAINS[quest.id]) or {}) do
                    if type(step) == "table" and tonumber(step.id) then steps[tonumber(step.id)] = true end
                end
                for _, task in ipairs(tasks) do
                    local id = type(task.id) == "string" and task.id or ""
                    local kind, sid = id:match("^(%a+):(%d+)")
                    sid = tonumber(sid)
                    if sid and ((steps[sid] and (kind == "take" or kind == "goto" or kind == "turn"))
                        or (sid == quest.id and (kind == "take" or kind == "goto"))) then
                        if task.skipQuest == nil then task.skipQuest = quest.id end
                    end
                end
            end
        end










        for _, quest in ipairs(QuestsOf(name)) do
            if type(quest.routeSkipStops) == "table" and not skip[quest.id] then
                for _, id in ipairs(quest.routeSkipStops) do
                    local task = byID[id]
                    if task and task.skipQuest == nil then task.skipQuest = quest.id end
                end
                local door = byID.entrance
                if quest.routeSkipDoor and door and door.skipQuest == nil then
                    local only
                    for id in pairs(needBy) do
                        if only == nil then only = id elseif only ~= id then only = false end
                    end
                    if only == quest.id then door.skipQuest = quest.id end
                end
            end
            local hand = quest.routeOutReady and not skip[quest.id] and byID["turn:" .. quest.id] or nil
            if hand and type(hand.spot) == "table" and RowInfo(quest, level).state == "ready" then
                local copy = {}
                for k, v in pairs(hand.spot) do copy[k] = v end
                copy.showInside = true
                hand.spot = copy
            end
        end

        for _, accept in ipairs(acceptFirst) do
            local above = {}
            local function Up(task)
                for id in pairs(task.after) do
                    if not above[id] then
                        above[id] = true
                        if byID[id] then Up(byID[id]) end
                    end
                end
            end
            Up(accept)
            for _, task in ipairs(tasks) do
                if task ~= accept and not above[task.id] then task.after[accept.id] = true end
            end
        end



        do
            local function Waits(fromID, targetID)
                local seen, stack = {}, { fromID }
                while #stack > 0 do
                    local id = table.remove(stack)
                    if id == targetID then return true end
                    if not seen[id] then
                        seen[id] = true
                        local t = byID[id]
                        for prev in pairs(t and t.after or {}) do stack[#stack + 1] = prev end
                    end
                end
                return false
            end
            for _, q in ipairs((FDJ.DB and FDJ.DB[name] and FDJ.DB[name].quests) or {}) do
                local take = type(q) == "table" and type(q.routeAfter) == "table" and byID["take:" .. tostring(q.id)]
                if take then
                    for _, id in ipairs(q.routeAfter) do
                        if byID[id] and not Waits(id, take.id) then take.after[id] = true end
                    end
                end
            end



            for id, list in pairs(FDJ.ROUTE_TASK_AFTER and FDJ.ROUTE_TASK_AFTER[name] or {}) do
                local task = byID[id]
                if task and type(list) == "table" then
                    for _, need in ipairs(list) do
                        if byID[need] and need ~= id and not Waits(need, id) then task.after[need] = true end
                    end
                end
            end








            local function PickupTask(q, item)
                return type(item) == "table" and byID["goto:" .. tostring(q.id) .. ":" .. tostring(item[1])] or nil
            end
            for _, q in ipairs((FDJ.DB and FDJ.DB[name] and FDJ.DB[name].quests) or {}) do
                for _, item in ipairs(type(q) == "table" and type(q.routePickups) == "table" and q.routePickups or {}) do
                    local go = type(item.after) == "table" and PickupTask(q, item)
                    if go then
                        for _, id in ipairs(item.after) do
                            if byID[id] and not Waits(id, go.id) then go.after[id] = true end
                        end
                    end
                end
            end






            local lined = false
            for _, q in ipairs((FDJ.DB and FDJ.DB[name] and FDJ.DB[name].quests) or {}) do
                local items = type(q) == "table" and type(q.routePickups) == "table" and q.routePickups or {}
                local grouped = false
                for _, item in ipairs(items) do
                    if type(item) == "table" and item.groupFirst then grouped = true end
                    local go = item.groupFirst and PickupTask(q, item)
                    if go and type(go.spot) == "table" then
                        local copy = {}
                        for k, v in pairs(go.spot) do copy[k] = v end
                        copy.hint = T("ROUTE_FIND_GROUP", (FDJ.LocalizeDungeonName and FDJ.LocalizeDungeonName(name)) or name)
                        copy.hintAlways = true
                        go.spot = copy
                    end
                end
                if grouped then
                    for _, item in ipairs(items) do
                        if PickupTask(q, item) then lined = true end
                    end
                end
            end
            if lined then
                for _, task in ipairs(tasks) do
                    if type(task.spot) == "table" and task.spot.groupNow then
                        local copy = {}
                        for k, v in pairs(task.spot) do copy[k] = v end
                        copy.hint, copy.hintAlways, copy.groupNow = nil, nil, nil
                        task.spot = copy
                    end
                end
            end

















            local dd = FDJ.DB and FDJ.DB[name]
            local ordered = dd and not (dd.routeOutFaction and dd.routeOutFaction ~= Faction())
            if ordered and type(dd.routeOutOrder) == "table" then
                local door, before = byID.entrance, {}
                for _, group in ipairs(dd.routeOutOrder) do
                    local here = {}
                    for _, id in ipairs(group) do
                        local t = byID[id]
                        if t then
                            if door and door ~= t and not Waits(door.id, t.id) then t.after[door.id] = true end
                            for _, prev in ipairs(before) do
                                if not Waits(prev, t.id) then t.after[prev] = true end
                            end
                            here[#here + 1] = id
                        end
                    end
                    for _, id in ipairs(here) do before[#before + 1] = id end
                end
            end
            for _, id in ipairs((ordered and type(dd.routeOutLast) == "table") and dd.routeOutLast or {}) do
                local t = byID[id]
                if t then
                    for _, other in ipairs(tasks) do
                        if other ~= t and not Waits(other.id, t.id) then t.after[other.id] = true end
                    end
                end
            end






            local leaveNow = true
            if dd and dd.routeLeaveAfterBoss and FDJ.RunLog and type(FDJ.RunLog.Current) == "function" then
                local okR, run = pcall(FDJ.RunLog.Current)
                if okR and type(run) == "table" and run.dungeon == name then
                    leaveNow = run.completed == true
                        or (FDJ.RunLogKilledThisVisit and FDJ.RunLogKilledThisVisit(run, dd.routeLeaveAfterBoss)) == true
                end
            end
            if dd and dd.routeLeaveGroup and not byID.entrance and leaveNow then
                for _, task in ipairs(tasks) do
                    if type(task.spot) == "table" then
                        local copy = {}
                        for k, v in pairs(task.spot) do copy[k] = v end
                        copy.showInside, copy.insideNoteKey = true, dd.routeLeaveGroup
                        task.spot = copy
                    end
                end
            end
        end


        do
            local needs = {}
            for _, q in ipairs((FDJ.DB and FDJ.DB[name] and FDJ.DB[name].quests) or {}) do
                if type(q) == "table" and q.id and type(q.repNeeds) == "table" then needs[q.id] = q.repNeeds end
            end
            for _, task in ipairs(tasks) do
                local qid = type(task.id) == "string" and tonumber(task.id:match("^take:(%d+)$"))
                local d = qid and FDJ.QUEST_PREREQ_DETAILS and FDJ.QUEST_PREREQ_DETAILS[qid]
                local need = qid and (needs[qid] or (type(d) == "table" and type(d.repNeeds) == "table" and d.repNeeds or nil))
                if need and type(task.spot) == "table" and task.spot.repNeeds ~= need then
                    local copy = {}
                    for k, v in pairs(task.spot) do copy[k] = v end
                    copy.repNeeds = need
                    task.spot = copy
                end







                if need and FDJ.RepNeedLines and FDJ.RepNeedLines(need) then
                    task.repLate = true
                    local below, grew = { [task.id] = true }, true
                    while grew do
                        grew = false
                        for _, other in ipairs(tasks) do
                            if not below[other.id] then
                                for id in pairs(other.after) do
                                    if below[id] then below[other.id] = true grew = true break end
                                end
                            end
                        end
                    end
                    for _, other in ipairs(tasks) do
                        if not below[other.id] then task.after[other.id] = true end
                    end
                end
            end
        end


        for _, quest in ipairs(QuestsOf(name)) do
            local hand, bought = quest.routeBuyFirst and byID["turn:" .. tostring(quest.id)], byID["buy:" .. tostring(quest.id)]
            if hand and bought then After(hand, bought) end
        end
        return tasks
    end



    function FDJ.RouteSkipNow(name, questID)
        if not (name and questID) then return end
        if type(questID) == "string" and questID:find("^fp:") then

            local db = CharDB()
            if type(db.routeFlightSkip) ~= "table" then db.routeFlightSkip = {} end
            db.routeFlightSkip[questID] = true
        else
            RouteSkips(name)[questID] = true
        end
        if PlaySound and SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF then pcall(PlaySound, SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF) end
        if FDJ.RefreshQuestTracker then FDJ.RefreshQuestTracker() end
    end




    function FDJ.RouteShareSkip(name, step, questID)
        if not (name and step and questID) then return end
        local db = CharDB()
        if type(db.routeShareSkip) ~= "table" then db.routeShareSkip = {} end
        if type(db.routeShareSkip[name]) ~= "table" then db.routeShareSkip[name] = {} end
        db.routeShareSkip[name][step] = questID
        RouteSkips(name)[questID] = true
        if PlaySound and SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF then pcall(PlaySound, SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF) end
        if FDJ.RefreshQuestTracker then FDJ.RefreshQuestTracker() end
    end



    function FDJ.RouteCrumbPassed(questID)
        if not questID then return end
        local db = CharDB()
        if type(db.routeCrumbPassed) ~= "table" then db.routeCrumbPassed = {} end
        if db.routeCrumbPassed[questID] then return end
        db.routeCrumbPassed[questID] = true
        if FDJ.FollowRoutes then pcall(FDJ.FollowRoutes) end
    end





    local ROUTE_EXACT = 12
    local routeCosts, routeCostsAt = {}, 0






    FDJ.routeStamp = { STALE = 600 }



    function FDJ.RouteSpotCost(a, b)
        if not FDJ.WayCost then return nil end
        if type(a) ~= "table" or type(b) ~= "table" or not a.mapID or not b.mapID then return FDJ.WayCost(a, b) end
        local rs = FDJ.routeStamp
        local now = (GetTime and GetTime()) or 0
        local stamp = FDJ.RouteStamp(now)
        if not rs.spots or rs.spotStamp ~= stamp or now - rs.spotsAt > rs.STALE then
            rs.spots, rs.spotStamp, rs.spotsAt = {}, stamp, now
        end
        local from = tostring(a.mapID) .. "|" .. tostring(a.x) .. "|" .. tostring(a.y)
        local to = tostring(b.mapID) .. "|" .. tostring(b.x) .. "|" .. tostring(b.y)
        local row = rs.spots[to]
        if not row then
            row = {}
            rs.spots[to] = row
        end
        local cost = row[from]
        if cost == nil then
            cost = FDJ.WayCost(a, b) or false
            row[from] = cost
        end
        return cost or nil
    end
    function FDJ.RouteStamp(now)
        local rs = FDJ.routeStamp
        if rs.at ~= now then
            rs.at = now
            rs.now = FDJ.WayStamp and FDJ.WayStamp() or 0
        end
        return rs.now
    end
    local function RouteCost(a, b)
        local now = (GetTime and GetTime()) or 0
        local stamp = FDJ.RouteStamp(now)
        if stamp ~= FDJ.routeStamp.costs or now - routeCostsAt > FDJ.routeStamp.STALE then
            routeCosts, routeCostsAt = {}, now
            FDJ.routeStamp.costs = stamp
        end
        if not a then


            local here = FDJ.routeHere
            if here and here.at == now then
                local cost = here[b.key]
                if cost == nil then
                    cost = (FDJ.WayCost and FDJ.WayCost(nil, b.spot)) or ROUTE_FAR
                    here[b.key] = cost
                end
                return cost
            end
            return (FDJ.WayCost and FDJ.WayCost(nil, b.spot)) or ROUTE_FAR
        end
        if a.key == b.key then return 0 end


        local row = routeCosts[a.key]
        if not row then
            row = {}
            routeCosts[a.key] = row
        end
        local cost = row[b.key]
        if cost == nil then
            cost = (FDJ.WayCost and FDJ.WayCost(a.spot, b.spot)) or ROUTE_FAR
            row[b.key] = cost
        end
        return cost
    end










    function FDJ.RouteHearthLater(order)
        local first = order[1]
        if not first or #order < 2 or not (FDJ.WayHearthCost and FDJ.WayCost) then return order end
        local hearth = FDJ.WayHearthCost(first.spot)
        local toFirst = RouteCost(nil, first)
        if not hearth or not toFirst or toFirst < hearth - 1 then return order end
        local at = {}
        for i, task in ipairs(order) do at[task.id] = i end
        local best, bestFrom, bestTo
        local k = 2
        while k <= #order do
            local j = k
            while j < #order and order[j + 1].key == order[k].key do j = j + 1 end
            local free = order[k].key ~= first.key
            for m = k, j do
                for id in pairs(order[m].after) do
                    local p = at[id]
                    if p and (p < k or p > j) then free = false end
                end
            end
            if free then
                local there = FDJ.WayCost(nil, order[k].spot, nil, true)
                if there then
                    local prev, nxt = order[k - 1], order[j + 1]
                    local now = RouteCost(prev, order[k]) + (nxt and RouteCost(order[j], nxt) or 0)
                    local then_ = there + (nxt and RouteCost(prev, nxt) or 0)
                    local save = now - then_
                    if save > 300 and (not best or save > best) then best, bestFrom, bestTo = save, k, j end
                end
            end
            k = j + 1
        end
        if not best then return order end
        local out = {}
        for m = bestFrom, bestTo do out[#out + 1] = order[m] end
        for m = 1, #order do
            if m < bestFrom or m > bestTo then out[#out + 1] = order[m] end
        end
        return out
    end



















    function FDJ.RouteOpenItemsOnly(questID)
        if not (C_QuestLog and type(C_QuestLog.GetQuestObjectives) == "function") then return false end
        if FDJ.IsQuestFinished and FDJ.IsQuestFinished(questID) then return false end
        local ok, list = pcall(C_QuestLog.GetQuestObjectives, questID)
        if not ok or type(list) ~= "table" then return false end
        local open = 0
        for _, o in ipairs(list) do
            if type(o) == "table" and not o.finished then
                if o.type ~= "item" and o.type ~= "monster" and o.type ~= "object" then return false end
                open = open + 1
            end
        end
        return open > 0
    end


    function FDJ.RouteWaitLast(order)
        if type(order) ~= "table" or #order < 2 then return order end
        local late, any = {}, false
        for _, task in ipairs(order) do
            if task.wait then late[task.id], any = true, true end
        end
        if not any then return order end
        local grew = true
        while grew do
            grew = false
            for _, task in ipairs(order) do
                if not late[task.id] then
                    for id in pairs(task.after or {}) do
                        if late[id] then late[task.id], grew = true, true break end
                    end
                end
            end
        end
        local out = {}
        for _, task in ipairs(order) do if not late[task.id] then out[#out + 1] = task end end
        if #out == 0 then return order end
        for _, task in ipairs(order) do if late[task.id] then out[#out + 1] = task end end
        return out
    end





    function FDJ.RouteCityFirst(order)
        if type(order) ~= "table" or #order < 2 or not (FDJ.UCDownHere and FDJ.UCDownHere()) then return order end
        local late, any, city = {}, false, false
        for _, task in ipairs(order) do
            if type(task.spot) == "table" and tonumber(task.spot.mapID) == 1458 then city = true else late[task.id], any = true, true end
        end
        if not (any and city) then return order end
        local grew = true
        while grew do
            grew = false
            for _, task in ipairs(order) do
                if not late[task.id] then
                    for id in pairs(task.after or {}) do
                        if late[id] then late[task.id], grew = true, true break end
                    end
                end
            end
        end
        local out = {}
        for _, task in ipairs(order) do if not late[task.id] then out[#out + 1] = task end end
        if #out == 0 then return order end
        for _, task in ipairs(order) do if late[task.id] then out[#out + 1] = task end end
        return out
    end
    function FDJ.RouteLogFirst(order)
        if type(order) ~= "table" or #order < 2 or not FDJ.SpotContinent or not FDJ.IsQuestInLog then return order end
        local okHere, here = pcall(FDJ.SpotContinent, nil)
        if not okHere or here == nil then return order end
        local function On(task)
            local ok, c = pcall(FDJ.SpotContinent, task.spot)
            return ok and c or nil
        end
        local leave
        for i, task in ipairs(order) do
            if On(task) ~= here then leave = i break end
        end
        local first = order[1]
        local byHearth = false
        if leave ~= 1 then
            local hearth = FDJ.WayHearthCost and FDJ.WayHearthCost(first.spot)
            local toFirst = RouteCost(nil, first)
            if hearth and toFirst and toFirst >= hearth - 1 then leave, byHearth = 1, true end
        end
        if not leave or leave == #order then return order end












        local crossHearth = false
        if On(first) ~= nil and On(first) ~= here then
            local hearth = FDJ.WayHearthCost and FDJ.WayHearthCost(first.spot)
            local toFirst = RouteCost(nil, first)
            crossHearth = (hearth and toFirst and toFirst >= hearth - 1) and true or false
        end
        local function Mine(task)
            local kind, quest = tostring(task.id):match("^(%a+):(%d+)")
            if crossHearth and (kind == "take" or kind == "goto" or kind == "turn" or kind == "buy") then
                return On(task) == here
            end
            if kind ~= "goto" and kind ~= "turn" and kind ~= "buy" then return false end
            local ok, has = pcall(FDJ.IsQuestInLog, tonumber(quest))
            if not (ok and has == true) or On(task) ~= here then return false end
            if not byHearth then return true end
            local near = FDJ.WayCost and FDJ.WayCost(nil, task.spot, nil, true)
            local far = RouteCost(first, task)
            return near ~= nil and far ~= nil and near < far
        end
        local present, placed = {}, {}
        for i, task in ipairs(order) do
            present[task.id] = true
            if i < leave then placed[task.id] = true end
        end
        local SAME_VISIT = 100
        local moved, movedKeys, visits = {}, {}, {}
        local function Ready(task)
            for id in pairs(task.after or {}) do
                if present[id] and not placed[id] and not moved[id] then return false end
            end
            return true
        end
        local function SameVisit(task)
            if task.key == nil then return false end
            if movedKeys[task.key] then return true end
            if On(task) ~= here then return false end
            for _, at in ipairs(visits) do
                local c = RouteCost(at, task)
                if type(c) == "number" and c <= SAME_VISIT then return true end
            end
            return false
        end
        local changed = true
        while changed do
            changed = false
            for i = leave + 1, #order do
                local task = order[i]
                if not moved[task.id] and Ready(task) and (Mine(task) or SameVisit(task)) then
                    moved[task.id] = true
                    if task.key ~= nil and not movedKeys[task.key] then
                        movedKeys[task.key] = true
                        visits[#visits + 1] = task
                    end
                    changed = true
                end
            end
        end
        if not next(moved) then return order end
        local out = {}
        for i = 1, leave - 1 do out[#out + 1] = order[i] end
        if crossHearth then

            local list, taken = {}, {}
            for i = leave, #order do
                if moved[order[i].id] then list[#list + 1] = order[i] end
            end
            local prev
            for _ = 1, #list do
                local best, bestCost
                for _, task in ipairs(list) do
                    if not taken[task.id] then
                        local free = true
                        for id in pairs(task.after or {}) do
                            if moved[id] and not taken[id] then free = false break end
                        end
                        if free then
                            local cost
                            if prev then cost = RouteCost(prev, task)
                            elseif FDJ.WayCost then cost = FDJ.WayCost(nil, task.spot, nil, true) end
                            cost = tonumber(cost) or math.huge
                            if not best or cost < bestCost then best, bestCost = task, cost end
                        end
                    end
                end
                if not best then break end
                taken[best.id] = true
                out[#out + 1] = best
                prev = best
            end
            for _, task in ipairs(list) do
                if not taken[task.id] then out[#out + 1] = task end
            end
        else
            for i = leave, #order do
                if moved[order[i].id] then out[#out + 1] = order[i] end
            end
        end
        for i = leave, #order do
            if not moved[order[i].id] then out[#out + 1] = order[i] end
        end
        return out
    end











    function FDJ.RoutePolish(order, keepFirst)
        local n = #order
        if n < 3 then return order end
        local here = {}
        local function Leg(a, b)
            if not a then
                local c = here[b.key]
                if c == nil then c = RouteCost(nil, b); here[b.key] = c end
                return c
            end
            return RouteCost(a, b)
        end
        local first = order[1]
        if not keepFirst then
            local c = Leg(nil, first)
            if c <= 250 or (tostring(first.id):find("^turn:") and c <= 2000) then keepFirst = true end
        end
        local function Total(list)
            local c = Leg(nil, list[1])
            for i = 2, #list do c = c + Leg(list[i - 1], list[i]) end
            return c
        end
        local anchors = type(order.groundAfter) == "table" and order.groundAfter or {}
        local function Valid(list)
            local seen, present = {}, {}
            for _, task in ipairs(list) do present[task.id] = true end
            for k, task in ipairs(list) do
                for id in pairs(task.after) do
                    if present[id] and not seen[id] then return false end
                end


                if anchors[task.id] == true and k ~= 1 then return false end
                seen[task.id] = true
            end
            return true
        end
        if not Valid(order) then return order end
        local now = Total(order)









        local keyOf, keys, legs = {}, 0, {}
        local function KeyNumber(task)
            local k = keyOf[task.key]
            if not k then
                keys = keys + 1
                k = keys
                keyOf[task.key] = k
                legs[k] = {}
            end
            return k
        end
        for _ = 1, 12 do
            local blocks, i = {}, 1
            local blockOf = {}
            while i <= n do
                local j = i
                while j < n and order[j + 1].key == order[i].key do j = j + 1 end
                blocks[#blocks + 1] = { i, j, KeyNumber(order[i]) }
                for m = i, j do blockOf[order[m].id] = #blocks end
                i = j + 1
            end
            local count = #blocks


            local up, down = {}, {}
            for b = 1, count do up[b], down[b] = 0, count end
            for m = 1, n do
                local b = blockOf[order[m].id]
                for id in pairs(order[m].after) do
                    local w = blockOf[id]
                    if w and w ~= b then
                        if w > up[b] then up[b] = w end
                        if b - 1 < down[w] then down[w] = b - 1 end
                    end
                end
            end

            local pinned = anchors[order[1].id] == true
            local function Way(x, y)
                if x == 0 then return Leg(nil, order[blocks[y][1]]) end
                local kx, ky = blocks[x][3], blocks[y][3]
                if kx == ky then return 0 end
                local c = legs[kx][ky]
                if c == nil then
                    c = RouteCost(order[blocks[x][2]], order[blocks[y][1]])
                    legs[kx][ky] = c
                end
                return c
            end
            local best, bestList
            for b = (keepFirst and 2 or 1), count do
                local lo, hi = up[b], down[b]
                if keepFirst and lo < 1 then lo = 1 end
                if pinned then
                    if b == 1 then hi = 0 elseif lo < 1 then lo = 1 end
                end
                local without
                for g = lo, hi do
                    if g ~= b and g ~= b - 1 then
                        if not without then
                            without = now - Way(b - 1, b)
                            if b < count then without = without - Way(b, b + 1) + Way(b - 1, b + 1) end
                        end
                        local about = without + Way(g, b)
                        if g < count then about = about + Way(b, g + 1) - Way(g, g + 1) end
                        if about < now - 199 and (not best or about < best + 1) then
                            local list = {}
                            local function Put(k) for m = blocks[k][1], blocks[k][2] do list[#list + 1] = order[m] end end
                            for k = 1, g do if k ~= b then Put(k) end end
                            Put(b)
                            for k = g + 1, count do if k ~= b then Put(k) end end
                            if Valid(list) then
                                local c = Total(list)
                                if c < now - 200 and (not best or c < best) then best, bestList = c, list end
                            end
                        end
                    end
                end
            end
            if not bestList then break end
            order, now = bestList, best
        end
        return order
    end
    local function RouteSolve(tasks)
        local n = #tasks
        local index = {}
        for i, task in ipairs(tasks) do index[task.id] = i end
        local needs = {}
        for i, task in ipairs(tasks) do
            needs[i] = {}
            for id in pairs(task.after) do
                if index[id] then needs[i][#needs[i] + 1] = index[id] end
            end
        end
        local bitOf = {}
        for i = 1, n do bitOf[i] = 2 ^ (i - 1) end
        local function Has(mask, i)
            if type(mask) == "table" then return mask[i] == true end
            return math.floor(mask / bitOf[i]) % 2 == 1
        end
        local function Free(mask, i)
            if Has(mask, i) then return false end
            for _, j in ipairs(needs[i]) do
                if not Has(mask, j) then return false end
            end
            return true
        end
        local solver = { tasks = tasks, n = n, Free = Free, bitOf = bitOf }
        if n <= ROUTE_EXACT then
            local full = 2 ^ n - 1
            local memo, nextOf = {}, {}

            local function Rest(mask, last)
                if mask == full then return 0 end
                local key = mask * 16 + last
                local hit = memo[key]
                if hit then return hit end
                local best, pick
                for i = 1, n do
                    if Free(mask, i) then
                        local c = RouteCost(tasks[last], tasks[i]) + Rest(mask + bitOf[i], i)
                        if not best or c < best then best, pick = c, i end
                    end
                end
                best = best or 0
                memo[key], nextOf[key] = best, pick
                return best
            end
            solver.Rest = Rest
            solver.Next = function(mask, last)
                Rest(mask, last)
                return nextOf[mask * 16 + last]
            end
        end
        return solver
    end


    local function RouteFrom(solver, heading, force)
        local tasks, n = solver.tasks, solver.n
        local order = {}
        if n == 0 then return order end


        local function Ground(a, b)
            if not FDJ.GroundYards then return nil end
            local now = (GetTime and GetTime()) or 0
            local cache = FDJ.routeGround
            if not cache or now - (FDJ.routeGroundAt or 0) > 60 then cache = {} FDJ.routeGround, FDJ.routeGroundAt = cache, now end
            local key = (a and a.key or "here") .. ">" .. tostring(b.key)
            if not a then key = key .. ">" .. math.floor(now / 5) end
            local hit = cache[key]
            if hit == nil then
                local ok, y = pcall(FDJ.GroundYards, a and a.spot or nil, b.spot)
                hit = (ok and type(y) == "number") and y or false
                cache[key] = hit
            end
            return hit or nil
        end


        order.groundAfter = {}









        local function Continent(spot)
            if not FDJ.SpotContinent then return nil end
            local ok, c = pcall(FDJ.SpotContinent, spot)
            return ok and c or nil
        end





        local function Nearest(mask, last)
            local done = {}
            for i = 1, n do
                if mask > 0 and i <= 50 and math.floor(mask / solver.bitOf[i]) % 2 == 1 then done[i] = true end
            end
            for _ = 1, n do
                local pick, pickCost
                local here = Continent(last and last.spot or nil)
                local anyHere = false
                if here then
                    for i = 1, n do
                        if solver.Free(done, i) and Continent(tasks[i].spot) == here then anyHere = true break end
                    end
                end



                if not (force and heading and not last) then
                    for i = 1, n do
                        if solver.Free(done, i) then
                            local g = Ground(last, tasks[i])
                            if g and g <= 2000 then
                                if heading and not last and tasks[i].id == heading then g = g * ROUTE_KEEP end
                                if not pickCost or g < pickCost then pick, pickCost = i, g end
                            end
                        end
                    end
                    if pick and not last and tostring(tasks[pick].id):find("^turn:") then order.groundAfter[tasks[pick].id] = true end
                end
                for i = 1, (pick and 0 or n) do
                    if solver.Free(done, i) and (not anyHere or Continent(tasks[i].spot) == here
                        or (heading and not last and tasks[i].id == heading)) then
                        local c = RouteCost(last, tasks[i])
                        if heading and not last and tasks[i].id == heading then c = force and 0 or c * ROUTE_KEEP end
                        if not pickCost or c < pickCost then pick, pickCost = i, c end
                    end
                end
                if not pick then break end
                order[#order + 1] = tasks[pick]
                done[pick], last = true, tasks[pick]
            end
        end






        local function OnlyTurnIns(mask)
            for i = 1, n do
                local done = math.floor(mask / solver.bitOf[i]) % 2 == 1
                if not done and not tostring(tasks[i].id):find("^turn:") then return false end
            end
            return true
        end







        local function NearHand(mask, last)
            local ROUTE_HAND_NEAR = 2000
            local pick, pickCost


            if last then
                for i = 1, n do
                    if solver.Free(mask, i) and tasks[i].key ~= nil and tasks[i].key == last.key then return i end
                end
            end



            for i = 1, n do
                if solver.Free(mask, i) then
                    local c = RouteCost(last, tasks[i])
                    if type(c) == "number" and c <= 40 and (not pickCost or c < pickCost) then pick, pickCost = i, c end
                end
            end
            if pick then return pick end









            for i = 1, n do
                if solver.Free(mask, i) and tostring(tasks[i].id):find("^turn:") then
                    local g = Ground(last, tasks[i])
                    if g and g <= ROUTE_HAND_NEAR and (not pickCost or g < pickCost) then pick, pickCost = i, g end
                end
            end
            if pick then return pick, true end
            for i = 1, n do
                if solver.Free(mask, i) and tostring(tasks[i].id):find("^turn:") then
                    local c = RouteCost(last, tasks[i])
                    if type(c) == "number" and c <= ROUTE_HAND_NEAR and (not pickCost or c < pickCost) then pick, pickCost = i, c end
                end
            end
            return pick
        end
        if solver.Rest and not OnlyTurnIns(0) then
            local pick, ground = nil, nil
            if not force then pick, ground = NearHand(0, nil) end
            if pick and ground then order.groundAfter[tasks[pick].id] = true end
            if not pick then
                local best, kept, keptCost
                for i = 1, n do
                    if solver.Free(0, i) then
                        local c = RouteCost(nil, tasks[i]) + solver.Rest(solver.bitOf[i], i)
                        if not best or c < best then best, pick = c, i end
                        if heading and tasks[i].id == heading then kept, keptCost = i, c end
                    end
                end
                if kept and kept ~= pick and (force or best > keptCost * ROUTE_KEEP) then pick = kept end
            end
            local mask = 0
            while pick do
                order[#order + 1] = tasks[pick]
                mask = mask + solver.bitOf[pick]
                if OnlyTurnIns(mask) then
                    Nearest(mask, tasks[pick])
                    break
                end
                local was = tasks[pick]
                local near, onGround = NearHand(mask, was)
                if near and onGround then order.groundAfter[tasks[near].id] = was.id end
                pick = near or solver.Next(mask, pick)
            end
        else
            Nearest(0, nil)
        end
        return order
    end









    function FDJ.RouteStartedHead(tasks)
        local GOAL_KEEP = 1000
        local started = CharDB().routeGoalStarted
        if type(started) ~= "table" or type(tasks) ~= "table" then return nil end
        local now = (type(time) == "function" and time()) or 0
        local ids = {}
        for _, task in ipairs(tasks) do ids[task.id] = true end
        local best, bestYards
        for _, task in ipairs(tasks) do
            local at = task.key and tonumber(started[task.key])
            if at and now - at <= 7200 and type(task.id) == "string" and task.id:find("^goto:") then
                local free = true
                for id in pairs(task.after or {}) do
                    if ids[id] then free = false break end
                end
                local yards = free and FDJ.YardsToSpot and FDJ.YardsToSpot(task.spot) or nil
                if yards and yards <= GOAL_KEEP and (not bestYards or yards < bestYards) then best, bestYards = task, yards end
            end
        end
        return best and best.id or nil
    end
    FDJ.RouteCommit = { SLACK = 400, GONE = 100, HERE = 250 }
    function FDJ.RouteCommit.Cost(task)
        local okH, c = pcall(FDJ.WayCost, nil, task.spot, true)
        return (okH and type(c) == "number" and c) or RouteCost(nil, task)
    end
    function FDJ.RouteCommit.Store()
        local db = CharDB()
        if type(db.routeHead) ~= "table" then db.routeHead = {} end
        return db.routeHead
    end

    function FDJ.RouteCommit.Held(name, tasks, signature)
        local C = FDJ.RouteCommit
        local head = C.Store()[name]
        if type(head) ~= "table" or not head.near or head.sig ~= signature then return nil end
        local mine, ids = nil, {}
        for _, task in ipairs(tasks) do
            ids[task.id] = true
            if task.id == head.id then mine = task end
        end
        if not mine then return nil end
        for id in pairs(mine.after or {}) do
            if ids[id] then return nil end
        end
        local cost = C.Cost(mine)
        if type(cost) ~= "number" then return nil end
        local best = tonumber(head.best) or cost
        if cost > best + C.SLACK then return nil end
        if cost < best then head.best = cost end

        for _, task in ipairs(tasks) do
            if task ~= mine then
                local free = true
                for id in pairs(task.after or {}) do
                    if ids[id] then free = false break end
                end
                if free and RouteCost(nil, task) <= C.HERE then return nil end
            end
        end
        return head.id
    end
    function FDJ.RouteCommit.Note(name, first, signature)
        local C = FDJ.RouteCommit
        local store = C.Store()
        if not first then store[name] = nil return end
        local cost = C.Cost(first)
        local head = store[name]
        if type(head) ~= "table" or head.id ~= first.id or head.sig ~= signature or type(head.from) ~= "number" then
            store[name] = { id = first.id, from = cost, best = cost, near = false, sig = signature }
            return
        end
        if type(cost) == "number" then
            if cost < (tonumber(head.best) or cost) then head.best = cost end
            if cost <= head.from - C.GONE then head.near = true end
        end
    end


    local routeState = {}
    local routeHeading = {}
    local function RoutePlan(name)
        local tasks = RouteTasks(name)
        if #tasks == 0 then
            routeHeading[name], routeState[name] = nil, nil
            return tasks
        end
        local ids = {}
        for i, task in ipairs(tasks) do
            ids[i] = task.id .. ((type(task.spot) == "table" and task.spot.useItem) and "+use" or "")
                .. (task.buy and ("+" .. table.concat(task.buy, "|")) or "")
                .. ((type(task.spot) == "table" and task.spot.noteKey) and ("+" .. tostring(task.spot.noteKey)) or "")
                .. (task.repLate and "+late" or "")
                .. (task.wait and "+wait" or "")
        end
        local signature = table.concat(ids, ",") .. (tasks.hereAtDoor and ",here" or "") .. (tasks.inRun and ",in" or "")
        local state = routeState[name]
        local now = (GetTime and GetTime()) or 0
        if not state or state.signature ~= signature or state.stamp ~= FDJ.RouteStamp(now) or now - state.at > FDJ.routeStamp.STALE then
            state = { signature = signature, at = now, stamp = FDJ.RouteStamp(now), solver = RouteSolve(tasks) }
            routeState[name] = state
        end

        local keep = FDJ.RouteStartedHead(tasks)
        local toFirst = state.order and state.order[1] and RouteCost(nil, state.order[1]) or nil
        if state.order and state.toFirst and toFirst and math.abs(toFirst - state.toFirst) < 150
            and not (keep and state.order[1].id ~= keep) then return state.order end











        local commit = (not keep) and FDJ.RouteCommit.Held(name, tasks, signature) or nil
        local force = (keep or commit) and true or nil
        FDJ.routeHere = { at = now }
        local order = FDJ.RouteWaitLast(FDJ.RouteLogFirst(FDJ.RouteHearthLater(FDJ.RoutePolish(RouteFrom(state.solver, keep or commit or routeHeading[name], force), force))))
        FDJ.routeHere = nil
        state.order = order
        state.toFirst = order[1] and RouteCost(nil, order[1]) or nil
        routeHeading[name] = order[1] and order[1].id or nil
        FDJ.RouteCommit.Note(name, order[1], signature)
        return order
    end
    FDJ.RoutePlan = RoutePlan
    FDJ.RouteTasks = RouteTasks





    function FDJ.RouteDebugInfo(only)
        local out = {}
        local level = UnitLevel and UnitLevel("player") or nil
        for name in pairs(FDJ.ROUTE_DUNGEONS or {}) do
            if RouteOn(name) or name == only then
                local skip = RouteSkips(name)
                out[#out + 1] = string.format("|cffffd100%s|r (level %s, %s)", name, tostring(level), tostring(Faction()))
                for _, quest in ipairs(QuestsOf(name)) do
                    local ok, info = pcall(RowInfo, quest, level)
                    local steps = {}
                    if ok then
                        local okS, list = pcall(ChainSteps, info)
                        for _, entry in ipairs(okS and list or {}) do
                            steps[#steps + 1] = tostring(entry.step and entry.step.id) .. "=" .. tostring(entry.state)
                        end
                    end
                    out[#out + 1] = string.format("  %s %s: %s%s%s%s%s", tostring(quest.id), tostring(quest.name), ok and tostring(info.state) or ("error " .. tostring(info)),
                        ok and info.low and " LOW" or "", skip[quest.id] ~= nil and (" skip=" .. tostring(skip[quest.id])) or "",
                        OptedOut(quest, skip) and " OPTEDOUT" or "", #steps > 0 and (" | chain " .. table.concat(steps, " ")) or "")
                end
                local okT, tasks = pcall(RouteTasks, name)
                local ids = {}
                for _, t in ipairs(okT and tasks or {}) do ids[#ids + 1] = tostring(t.id) end
                out[#out + 1] = "  stops made: " .. (okT and table.concat(ids, " ") or ("error " .. tostring(tasks)))
                local okP, plan = pcall(RoutePlan, name)
                ids = {}
                for _, t in ipairs(okP and plan or {}) do ids[#ids + 1] = tostring(t.id) end
                out[#out + 1] = "  plan: " .. (okP and table.concat(ids, " ") or ("error " .. tostring(plan)))
            end
        end
        if #out == 0 then out[1] = "no Route switched on" end
        return out
    end


    do
        local strings = {
            enUS = "Pick up the flight path: %s",
            deDE = "Flugpunkt entdecken: %s",
            frFR = "Découvrez le trajet aérien : %s",
            esES = "Descubre la ruta de vuelo: %s",
            itIT = "Scopri il percorso di volo: %s",
            ptBR = "Descubra a rota de voo: %s",
            ruRU = "Откройте маршрут полёта: %s",
            koKR = "비행 경로 발견하기: %s",
            zhCN = "发现飞行路线：%s",
            zhTW = "發現飛行路線：%s",
        }
        strings.esMX = strings.esES
        for locale, value in pairs(strings) do
            local t = FDJ.Locales and FDJ.Locales[locale]
            if t and t.ROUTE_FLIGHT_PATH == nil then t.ROUTE_FLIGHT_PATH = value end
        end
    end

















    local ROUTE_TRIES = 600
    local ROUTE_HERE = 250
    local groupState, groupHeading, groupHeadCost = nil, nil, nil
    local groupHead = {}
    local function GroupNames()
        local names = {}
        for _, name in ipairs(ShownTracked()) do
            local dungeon = FDJ.DB and FDJ.DB[name]
            if dungeon and not dungeon.questChainPage and RouteOn(name) and not Locked(name) then names[#names + 1] = name end
        end
        table.sort(names)
        return names
    end
    FDJ.RouteGroupNames = GroupNames




    local function GroupTasks(names)
        local tasks, byID = {}, {}
        for _, name in ipairs(names) do
            local door = "entrance:" .. name
            local function Id(id) return id == "entrance" and door or id end
            local own = RouteTasks(name)
            if own.hereAtDoor then tasks.hereAtDoor = (tasks.hereAtDoor or "") .. "@" .. name .. (own.inRun and "+in" or "") end
            for _, task in ipairs(own) do
                local id = Id(task.id)
                local have = byID[id]
                if not have then
                    have = {}
                    for k, v in pairs(task) do have[k] = v end
                    have.id, have.after, have.owners, have.dungeon, have.skipFrom = id, {}, {}, name, nil
                    byID[id] = have
                    tasks[#tasks + 1] = have
                end
                have.owners[#have.owners + 1] = name
                for other in pairs(task.after) do have.after[Id(other)] = true end

                if task.skipQuest and not have.skipFrom then have.skipQuest, have.skipFrom = task.skipQuest, name end
            end
        end





        local seen = {}
        for _, name in ipairs(names) do
            local wings = FDJ.ROUTE_WINGS and FDJ.ROUTE_WINGS[name]
            if wings and not seen[wings] then
                seen[wings] = true
                local doors, isDoor = {}, {}
                for _, wing in ipairs(wings) do
                    local door = byID["entrance:" .. wing]
                    if door then doors[#doors + 1] = door; isDoor[door.id] = true end
                end
                if #doors >= 1 then
                    local post, pre, before = {}, {}, {}
                    for _, door in ipairs(doors) do
                        for id in pairs(door.after) do
                            if not isDoor[id] then before[id] = true end
                        end
                    end


                    for _, wing in ipairs(wings) do
                        for _, quest in ipairs((FDJ.DB and FDJ.DB[wing] and FDJ.DB[wing].quests) or {}) do
                            local hand = type(quest) == "table" and quest.id and byID["turn:" .. tostring(quest.id)]
                            if hand and not before[hand.id] then post[hand.id] = true end
                        end
                    end
                    for _, task in ipairs(tasks) do
                        if not isDoor[task.id] then
                            for _, door in ipairs(doors) do
                                if task.after[door.id] then post[task.id] = true break end
                            end
                        end
                    end
                    for id in pairs(before) do
                        if not post[id] then pre[id] = true end
                    end
                    for _, task in ipairs(tasks) do
                        if post[task.id] then
                            for _, door in ipairs(doors) do task.after[door.id] = true end
                        end
                    end
                    for i, door in ipairs(doors) do
                        for id in pairs(pre) do door.after[id] = true end
                        if i > 1 then door.after[doors[i - 1].id] = true end
                    end
                end
            end
        end
        return tasks, byID
    end


    local function Cyclic(tasks, byID)
        local mark = {}
        local function Visit(task)
            if mark[task.id] == 1 then return true end
            if mark[task.id] == 2 then return false end
            mark[task.id] = 1
            for id in pairs(task.after) do
                local other = byID[id]
                if other and Visit(other) then return true end
            end
            mark[task.id] = 2
            return false
        end
        for _, task in ipairs(tasks) do
            if Visit(task) then return true end
        end
        return false
    end

    local function GroupLong(tasks, byID, heading, force)
        local tries = 0
        local fromHere = {}


        local function Leg(a, b)
            if not b then return 0 end
            if not a then
                local c = fromHere[b.key]
                if c == nil then
                    c = RouteCost(nil, b)
                    fromHere[b.key] = c
                    tries = tries + 1
                end
                if heading and b.id == heading then c = force and 0 or c * ROUTE_KEEP end
                return c
            end
            if a.key ~= b.key and (routeCosts[a.key] == nil or routeCosts[a.key][b.key] == nil) then tries = tries + 1 end
            return RouteCost(a, b)
        end
        local function Waits(task, done)
            for id in pairs(task.after) do
                if byID[id] and not done[id] then return true end
            end
            return false
        end

        local order, done, last = {}, {}, nil
        while #order < #tasks do
            local pick, pickCost


            if force and not last and byID[heading] and not Waits(byID[heading], done) then
                pick, pickCost = byID[heading], 0
                for _, task in ipairs(tasks) do
                    if task ~= pick and not Waits(task, done) and Leg(nil, task) <= ROUTE_HERE then
                        pick, pickCost, force = nil, nil, false
                        break
                    end
                end
            end
            for _, task in ipairs(pick and {} or tasks) do
                if not done[task.id] and not Waits(task, done) then
                    local c = Leg(last, task)
                    if not pickCost or c < pickCost then pick, pickCost = task, c end
                    if c == 0 then break end
                end
            end
            if not pick then break end
            order[#order + 1] = pick
            done[pick.id] = true
            last = pick
        end


        local n = #order
        local moves, passes, improved = 0, 0, true
        while improved and passes < 8 and tries < ROUTE_TRIES do
            improved, passes = false, passes + 1
            local i = (force and order[1] and order[1].id == heading) and 2 or 1
            while i <= n and tries < ROUTE_TRIES and moves < 8 * n do
                local pos = {}
                for k, task in ipairs(order) do pos[task.id] = k end
                local j = i
                while j < n and order[j + 1].key == order[i].key do j = j + 1 end
                local first, final = order[i], order[j]
                local before, after = order[i - 1], order[j + 1]
                local gain = Leg(before, first) + Leg(final, after) - Leg(before, after)

                local lo, hi = (force and order[1] and order[1].id == heading) and 1 or 0, n
                for k = i, j do
                    for id in pairs(order[k].after) do
                        local p = pos[id]
                        if p and (p < i or p > j) and p > lo then lo = p end
                    end
                end
                for k = j + 1, n do
                    local waits = false
                    for m = i, j do
                        if order[k].after[order[m].id] then waits = true break end
                    end
                    if waits then hi = k - 1 break end
                end
                local best, at = 1, nil
                for g = lo, hi do
                    if g < i - 1 or g > j then
                        local p, q = order[g], order[g + 1]
                        local save = gain - (Leg(p, first) + Leg(final, q) - Leg(p, q))
                        if save > best then best, at = save, g end
                        if tries >= ROUTE_TRIES then break end
                    end
                end
                if at then
                    local block, rest = {}, {}
                    for k = 1, n do
                        if k >= i and k <= j then block[#block + 1] = order[k] else rest[#rest + 1] = order[k] end
                    end
                    if at > j then at = at - #block end
                    local new = {}
                    for _, task in ipairs(block) do if at == 0 then new[#new + 1] = task end end
                    for k, task in ipairs(rest) do
                        new[#new + 1] = task
                        if k == at then
                            for _, b in ipairs(block) do new[#new + 1] = b end
                        end
                    end
                    order = new
                    moves, improved = moves + 1, true
                else
                    i = j + 1
                end
            end
        end




        local k = #order + 1
        while k > 1 and tostring(order[k - 1].id):find("^turn:") do k = k - 1 end
        if k == 1 and #order > 0 then
            local out, gone = {}, {}
            for m = 1, k - 1 do
                out[m] = order[m]
                gone[order[m].id] = true
            end
            local tail, prev = {}, order[k - 1]
            for m = k, #order do tail[#tail + 1] = order[m] end
            for _ = 1, #tail do
                local pick, pickCost
                for _, task in ipairs(tail) do
                    if not gone[task.id] and not Waits(task, gone) then
                        local c = Leg(prev, task)
                        if not pickCost or c < pickCost then pick, pickCost = task, c end
                    end
                end
                if not pick then break end
                out[#out + 1] = pick
                gone[pick.id] = true
                prev = pick
            end
            order = out
        end
        return order
    end


    local function GroupApart(names)
        local plans = {}
        for _, name in ipairs(names) do
            local door = "entrance:" .. name
            local list = {}
            for _, task in ipairs(RoutePlan(name)) do
                local copy = {}
                for k, v in pairs(task) do copy[k] = v end
                copy.id = task.id == "entrance" and door or task.id
                copy.after = {}
                for id in pairs(task.after) do copy.after[id == "entrance" and door or id] = true end
                copy.owners, copy.dungeon = { name }, name
                if task.skipQuest then copy.skipFrom = name end
                list[#list + 1] = copy
            end
            if list[1] then plans[#plans + 1] = { list = list, cost = RouteCost(nil, list[1]) or ROUTE_FAR } end
        end
        table.sort(plans, function(a, b) return a.cost < b.cost end)
        local order = {}
        for _, plan in ipairs(plans) do
            for _, task in ipairs(plan.list) do order[#order + 1] = task end
        end
        return order
    end

    local function GroupPlan(names)
        local tasks, byID = GroupTasks(names)
        if #tasks == 0 then
            groupState, groupHeading, groupHeadCost = nil, nil, nil
            groupHead = {}
            CharDB().routeGroupHead = nil
            return tasks
        end
        local ids = { table.concat(names, "|") .. (tasks.hereAtDoor or "") }
        for _, task in ipairs(tasks) do
            ids[#ids + 1] = task.id .. ((type(task.spot) == "table" and task.spot.useItem) and "+use" or "")
                .. (task.buy and ("+" .. table.concat(task.buy, "|")) or "")
        end
        local signature = table.concat(ids, ",")
        local now = (GetTime and GetTime()) or 0
        local state = groupState
        if not state or state.signature ~= signature or state.stamp ~= FDJ.RouteStamp(now) or now - state.at > FDJ.routeStamp.STALE then
            state = { signature = signature, at = now, stamp = FDJ.RouteStamp(now), tasks = tasks, byID = byID, cyclic = Cyclic(tasks, byID) }
            if not state.cyclic and #tasks <= ROUTE_EXACT then state.solver = RouteSolve(tasks) end
            groupState = state
        end
        if state.cyclic then return GroupApart(names) end

        local keepGoal = FDJ.RouteStartedHead(tasks)
        local toFirst = state.order and state.order[1] and RouteCost(nil, state.order[1]) or nil
        if state.order and state.toFirst and toFirst and math.abs(toFirst - state.toFirst) < 150
            and not (keepGoal and state.order[1].id ~= keepGoal) then return state.order end




















        local function HeadCost(task)
            local okH, c = pcall(FDJ.WayCost, nil, task.spot, true)
            return (okH and type(c) == "number" and c) or RouteCost(nil, task)
        end
        if not groupHeading and type(CharDB().routeGroupHead) == "table" then
            local saved = CharDB().routeGroupHead
            groupHeading, groupHeadCost = saved.id, tonumber(saved.cost)
            groupHead = { from = tonumber(saved.from), near = saved.near == true, sig = saved.sig, best = tonumber(saved.best) }
        end







        if groupHead.sig ~= signature then
            groupHead.near, groupHead.from = false, nil
            groupHead.sig = signature
        end
        local head = groupHeading and state.byID[groupHeading] or nil
        local headCost = head and HeadCost(head) or nil
        if headCost and groupHead.from and headCost <= groupHead.from - 100 then groupHead.near = true end

        if headCost and (not groupHead.best or headCost < groupHead.best) then groupHead.best = headCost end
        local force = head ~= nil and headCost ~= nil and groupHeadCost ~= nil and groupHead.near == true
            and headCost <= (groupHead.best or groupHeadCost) + FDJ.RouteCommit.SLACK
        if force and state.solver then

            for _, task in ipairs(state.tasks) do
                local free = true
                for id in pairs(task.after) do
                    if state.byID[id] then free = false break end
                end
                if free and task ~= head and RouteCost(nil, task) <= ROUTE_HERE then force = false break end
            end
        end
        if keepGoal and state.byID[keepGoal] then groupHeading, force = keepGoal, true end
        local order
        if state.solver then
            order = RouteFrom(state.solver, groupHeading, force)
        else
            order = GroupLong(state.tasks, state.byID, groupHeading, force)
        end
        order = FDJ.RouteCityFirst(FDJ.RouteWaitLast(FDJ.RouteLogFirst(FDJ.RouteHearthLater(FDJ.RoutePolish(order, force)))))
        state.order = order
        state.toFirst = order[1] and RouteCost(nil, order[1]) or nil
        local firstCost = order[1] and HeadCost(order[1]) or nil
        if order[1] and order[1].id == groupHeading and groupHead.from then
            if firstCost and firstCost <= groupHead.from - 100 then groupHead.near = true end
        else
            groupHead = { from = firstCost, near = false, sig = signature, best = firstCost }
        end
        if firstCost and (not groupHead.best or firstCost < groupHead.best) then groupHead.best = firstCost end
        groupHeading = order[1] and order[1].id or nil
        groupHeadCost = firstCost
        CharDB().routeGroupHead = groupHeading and { id = groupHeading, cost = groupHeadCost, from = groupHead.from, near = groupHead.near or nil, sig = groupHead.sig, best = groupHead.best } or nil
        return order
    end
    FDJ.RouteGroupPlan = GroupPlan
    function FDJ.RouteGroupReset()
        groupState, groupHeading, groupHeadCost = nil, nil, nil
        groupHead = {}
        CharDB().routeGroupHead = nil
    end


    function FDJ.RouteStops(name)
        local names, mine = GroupNames(), false
        for _, other in ipairs(names) do
            if other == name then mine = true break end
        end
        if #names < 2 or not mine then return RoutePlan(name) end
        local out = {}
        for _, stop in ipairs(GroupPlan(names)) do
            for _, owner in ipairs(stop.owners or {}) do
                if owner == name then out[#out + 1] = stop break end
            end
        end
        return out
    end



    local function FollowGroup(names, now)
        local order = GroupPlan(names)


        for _, name in ipairs(names) do
            local first
            for _, stop in ipairs(order) do
                for _, owner in ipairs(stop.owners or {}) do
                    if owner == name then first = stop break end
                end
                if first then break end
            end
            if FDJ.RouteNotReady then
                if not first then FDJ.RouteNotReady(name, true)
                elseif not first.entrance then FDJ.RouteNotReady(name) end
            end
        end
        local passed, pick, boxUp = {}, nil, false
        for _, stop in ipairs(order) do
            local blocked = false
            for id in pairs(stop.after) do
                if passed[id] then blocked = true break end
            end
            if blocked then
                passed[stop.id] = true
            elseif stop.entrance then
                local name = stop.dungeon
                if FDJ.RouteReadyHide then FDJ.RouteReadyHide(name) end
                if not FDJ.RouteReady or FDJ.RouteReady(name) then
                    pick = stop
                    break
                elseif FDJ.RouteReadyClosed and FDJ.RouteReadyClosed(name) then
                    passed[stop.id] = true
                else
                    boxUp = true
                    break
                end
            else
                pick = stop
                break
            end
        end
        if not boxUp and FDJ.RouteReadyHide then FDJ.RouteReadyHide(nil) end
        local source = pick and ((pick.skipQuest and pick.skipFrom) or pick.dungeon) or nil
        for _, name in ipairs(names) do
            if FDJ.RouteNowFrom then FDJ.RouteNowFrom(name, order, name == source and pick or nil) end
            now[name] = true
            if name ~= source then FDJ.FollowWaypoint(name, nil) end
        end
        if pick then
            local goTo = type(pick.id) == "string" and (pick.id:find("^goto:") ~= nil or pick.id:find("^fp:") ~= nil)
                or (type(pick.spot) == "table" and pick.spot.questNamed == true)
            local lines = FDJ.RouteGoalHere and FDJ.RouteGoalHere(pick) and FDJ.RouteGoalLines and FDJ.RouteGoalLines(order, pick) or nil
            FDJ.FollowWaypoint(source, pick.spot, pick.title, pick.turnIn, lines, goTo, pick.skipQuest, FDJ.RouteOnWayLines and FDJ.RouteOnWayLines(pick.dungeon, pick) or nil)
        end
    end
    FDJ.FollowRouteGroup = FollowGroup







    function FDJ.RouteTooLow(name)
        local out = {}
        local level, skip = PlayerLevel(), RouteSkips(name)
        if not level then return out end
        for _, quest in ipairs(QuestsOf(name)) do





            if not skip[quest.id] and not OptedOut(quest, skip) and not StartsInDungeon(quest, name) then
                local info = RowInfo(quest, level)
                if info.state == "todo" then
                    local needs = info.low and quest.requires or nil
                    if not needs then
                        for _, entry in ipairs(ChainSteps(info)) do
                            if entry.state == "next" or entry.state == "later" or entry.state == "log" or entry.state == "ready" then
                                local r = entry.details and entry.details.requires
                                if type(r) == "number" and level < r and (not needs or r > needs) then needs = r end
                            end
                        end
                    end
                    if needs then out[#out + 1] = { name = info.name or quest.name, level = needs } end
                end
            end
        end
        return out
    end






    local NINE = { "TopLeftCorner", "TopRightCorner", "BottomLeftCorner", "BottomRightCorner",
        "TopEdge", "BottomEdge", "LeftEdge", "RightEdge" }
    local TOP_CORNERS = { "TopLeftCorner", "TopRightCorner" }
    local BOTTOM_CORNERS = { "BottomLeftCorner", "BottomRightCorner" }

    local function GameArt(f)
        local nine = _G.SettingsPanel and _G.SettingsPanel.NineSlice
        if not nine or not nine.TopLeftCorner or not nine.BottomLeftCorner then return false end



        local clip = CreateFrame("Frame", nil, f)
        clip:SetFrameLevel(f:GetFrameLevel() + 1)
        local holder = CreateFrame("Frame", nil, clip)
        holder:SetAllPoints(f)
        holder:SetFrameLevel(f:GetFrameLevel() + 1)
        local made, keyOf = {}, {}
        for _, key in ipairs(NINE) do
            if nine[key] then keyOf[nine[key]] = key end
        end
        for _, key in ipairs(NINE) do
            local src = nine[key]
            local atlas = src and src.GetAtlas and src:GetAtlas()
            if atlas then
                local layer, sub = src:GetDrawLayer()
                local t = holder:CreateTexture(nil, layer or "BORDER", nil, sub or 0)
                t:SetAtlas(atlas, false)
                if src.GetHorizTile and t.SetHorizTile then t:SetHorizTile(src:GetHorizTile()) end
                if src.GetVertTile and t.SetVertTile then t:SetVertTile(src:GetVertTile()) end
                if src.GetVertexColor then t:SetVertexColor(src:GetVertexColor()) end
                t:SetSize(src:GetWidth(), src:GetHeight())
                made[key] = t
            end
        end
        for _, key in ipairs(NINE) do
            if not made[key] then clip:Hide() return false end
        end
        for key, t in pairs(made) do
            local src = nine[key]
            for i = 1, src:GetNumPoints() do
                local point, rel, relPoint, x, y = src:GetPoint(i)
                local target = holder
                if rel and keyOf[rel] and made[keyOf[rel]] then target = made[keyOf[rel]] end
                t:SetPoint(point, target, relPoint, x, y)
            end
        end
        local reach = {}
        for _, key in ipairs({ "TopLeftCorner", "TopRightCorner", "BottomLeftCorner", "BottomRightCorner" }) do
            local t, src = made[key], nine[key]
            local _, _, _, x, y = src:GetPoint(1)
            t.fdjFullH = src:GetHeight()
            t.fdjOffsetY = y or 0
            t.fdjCoords = { t:GetTexCoord() }
            reach[key] = { x or 0, y or 0 }
            if not (t.fdjFullH and t.fdjFullH > 0 and #t.fdjCoords >= 8) then clip:Hide() return false end
        end
        local clipRight = math.max(0, reach.TopRightCorner[1], reach.BottomRightCorner[1])
        local clipBottom = math.min(0, reach.BottomLeftCorner[2], reach.BottomRightCorner[2])
        clip:SetPoint("TOPLEFT", f, "TOPLEFT", math.min(0, reach.TopLeftCorner[1], reach.BottomLeftCorner[1]),
            math.max(0, reach.TopLeftCorner[2], reach.TopRightCorner[2]))
        clip:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", clipRight, clipBottom)
        if clip.SetClipsChildren then clip:SetClipsChildren(true) end
        f.art = made
        f.artHolder = holder
        f.artClip = clip
        f.artClipRight, f.artClipBottom = clipRight, clipBottom
        return true
    end





    local UNDER_TITLE = { "BottomLeftCorner", "BottomRightCorner", "BottomEdge", "LeftEdge", "RightEdge" }

    local function FitArt(f, height, folded)
        local art = f.art
        if not art then return end
        local tl, bl = art.TopLeftCorner, art.BottomLeftCorner
        local above, below = math.max(0, tl.fdjOffsetY), math.max(0, -bl.fdjOffsetY)
        local function Crop(t, keep, fromTop)
            local c = t.fdjCoords
            local left, top, bottom, right = c[1], c[2], c[4], c[5]
            local part = (bottom - top) * keep / t.fdjFullH
            if fromTop then
                t:SetTexCoord(left, right, top, top + part)
            else
                t:SetTexCoord(left, right, bottom - part, bottom)
            end
            t:SetHeight(keep)
        end
        if folded then
            local keep = math.max(1, math.min(tl.fdjFullH, above + height))
            for _, key in ipairs(TOP_CORNERS) do Crop(art[key], keep, true) end
            for _, key in ipairs(UNDER_TITLE) do art[key]:Hide() end
            f.artClip:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", f.artClipRight, 0)
            return
        end
        f.artClip:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", f.artClipRight, f.artClipBottom)
        art.BottomLeftCorner:Show()
        art.BottomRightCorner:Show()
        art.BottomEdge:Show()
        local space = height + above + below
        local keepTop, keepBottom = tl.fdjFullH, bl.fdjFullH
        if keepTop + keepBottom > space then
            local minBottom = math.min(bl.fdjFullH, below + 10)
            keepTop = math.max(math.min(tl.fdjFullH, above + TITLE_H + 2), math.min(tl.fdjFullH, space - minBottom))
            keepBottom = math.max(1, math.min(bl.fdjFullH, space - keepTop))
        end
        for _, key in ipairs(TOP_CORNERS) do Crop(art[key], keepTop, true) end
        for _, key in ipairs(BOTTOM_CORNERS) do Crop(art[key], keepBottom, false) end
        local gap = space - keepTop - keepBottom
        art.LeftEdge:SetShown(gap > 0.5)
        art.RightEdge:SetShown(gap > 0.5)
    end



    local WINDOW_EDGE = {
        { 51, 31, 14 }, { 182, 150, 104 }, { 177, 150, 109 }, { 49, 31, 16 },
        { 112, 76, 38 }, { 59, 41, 25 }, { 10, 7, 6 },
    }
    local TITLE_RULE = { { 26, 17, 12 }, { 58, 39, 18 }, { 107, 74, 34 }, { 93, 67, 37 }, { 40, 16, 4 } }
    local function LinedArt(f)
        for i, c in ipairs(WINDOW_EDGE) do
            local d = i - 1
            local function Line()
                local t = f:CreateTexture(nil, "BORDER")
                t:SetTexture(WHITE)
                t:SetVertexColor(c[1] / 255, c[2] / 255, c[3] / 255, 1)
                return t
            end
            local top = Line(); top:SetPoint("TOPLEFT", d, -d); top:SetPoint("TOPRIGHT", -d, -d); top:SetHeight(1)
            local left = Line(); left:SetPoint("TOPLEFT", d, -d); left:SetPoint("BOTTOMLEFT", d, d); left:SetWidth(1)
            local right = Line(); right:SetPoint("TOPRIGHT", -d, -d); right:SetPoint("BOTTOMRIGHT", -d, d); right:SetWidth(1)
            local bottom = Line(); bottom:SetPoint("BOTTOMLEFT", d, d); bottom:SetPoint("BOTTOMRIGHT", -d, d); bottom:SetHeight(1)
        end
        local bar = f:CreateTexture(nil, "BACKGROUND", nil, 2)
        bar:SetPoint("TOPLEFT", 7, -7)
        bar:SetPoint("TOPRIGHT", -7, -7)
        bar:SetHeight(TITLE_H - 10)
        bar:SetTexture(WHITE)
        bar:SetVertexColor(0.15, 0.095, 0.06, 1)
        for i, c in ipairs(TITLE_RULE) do
            local t = f:CreateTexture(nil, "BORDER")
            t:SetTexture(WHITE)
            t:SetVertexColor(c[1] / 255, c[2] / 255, c[3] / 255, 1)
            t:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 0, -(i - 1))
            t:SetPoint("TOPRIGHT", bar, "BOTTOMRIGHT", 0, -(i - 1))
            t:SetHeight(1)
        end
        for _, p in ipairs({ "TOPLEFT", "TOPRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT" }) do
            local glint = f:CreateTexture(nil, "ARTWORK")
            glint:SetTexture(WHITE)
            glint:SetVertexColor(0.85, 0.77, 0.62, 1)
            glint:SetSize(3, 3)
            glint:SetPoint(p, (p:find("LEFT") and 1 or -1), (p:find("TOP") and -1 or 1))
        end
    end




    local function OnScreen(f, left, top)
        local s = f:GetEffectiveScale() or 1
        local u = ((UIParent and UIParent:GetEffectiveScale()) or 1) / s
        local sw = ((UIParent and UIParent:GetWidth()) or 0) * u
        local sh = ((UIParent and UIParent:GetHeight()) or 0) * u
        local w, h = f:GetWidth() or 0, f:GetHeight() or 0
        if sw > w then left = math.max(0, math.min(left, sw - w)) end
        if sh > h then top = math.max(h, math.min(top, sh)) end
        return left, top
    end

    local function SavePosition(f)
        local left, top = f:GetLeft(), f:GetTop()
        if not left or not top then return end
        left, top = OnScreen(f, left, top)
        local slot = Slot(f.slot)
        slot.left, slot.top = math.floor(left + 0.5), math.floor(top + 0.5)
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", slot.left, slot.top)
    end



    local function Place(f)
        if FDJ.TrackerInWindow(f) then FDJ.TrackerStack(f) return end
        local slot = Slot(f.slot)
        f:ClearAllPoints()
        if type(slot.left) == "number" and type(slot.top) == "number" then
            f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", slot.left, slot.top)
            return
        end
        local prev = windows[f.slot - 1]
        if prev and prev.fdjTop then prev = prev.fdjTop end
        local left, bottom = prev and prev:IsShown() and prev:GetLeft(), prev and prev:IsShown() and prev:GetBottom()
        if left and bottom then
            local ratio = (prev:GetEffectiveScale() or 1) / (f:GetEffectiveScale() or 1)
            f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left * ratio, bottom * ratio - WINDOW_GAP)
            SavePosition(f)
        else
            f:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -330, -230)
        end
    end

    local function WindowOf(region)
        while region and not region.fdjTracker do region = region:GetParent() end
        return region
    end


    function FDJ.TrackerInWindow(f)
        return f ~= nil and f.fdjTop ~= nil and not f.fdjDocked
    end

    function FDJ.TrackerWingLook(f)
        local bar = FDJ.TrackerInWindow(f)
        if f.fdjBarLook == bar then return end
        if f.fdjBarLook == nil and not bar then return end
        f.fdjBarLook = bar
        if f.artClip then f.artClip:SetShown(not bar) end
        for _, region in ipairs(f.linedArt or {}) do region:SetShown(not bar) end
        f:SetBackdropColor(0.176, 0.13, 0.15, bar and 0 or 0.90)
        f:SetClampedToScreen(not bar)
        f:SetFrameLevel(bar and 24 or 20)
        if not f.wingBar then

            local strip = { f:CreateTexture(nil, "BACKGROUND", nil, 3) }
            f.wingBar = strip
            strip[1]:SetTexture(WHITE)
            strip[1]:SetVertexColor(0.13, 0.085, 0.06, 1)
            strip[1]:SetPoint("TOPLEFT", f, "TOPLEFT", 6, 0)
            strip[1]:SetPoint("TOPRIGHT", f, "TOPRIGHT", -6, 0)
            strip[1]:SetHeight(TITLE_H + 2)
            for i, line in ipairs({ { 0, 58, 39, 18 }, { 1, 107, 74, 34 }, { 2, 40, 16, 4 }, { TITLE_H, 58, 39, 18 }, { TITLE_H + 1, 107, 74, 34 } }) do
                local tex = f:CreateTexture(nil, "BORDER")
                tex:SetTexture(WHITE)
                tex:SetVertexColor(line[2] / 255, line[3] / 255, line[4] / 255, 1)
                tex:SetPoint("TOPLEFT", f, "TOPLEFT", 6, -line[1])
                tex:SetPoint("TOPRIGHT", f, "TOPRIGHT", -6, -line[1])
                tex:SetHeight(1)
                strip[i + 1] = tex
            end
        end
        for _, tex in ipairs(f.wingBar) do tex:SetShown(bar) end
    end





    local mover = CreateFrame("Frame")
    mover:Hide()
    FDJ.trackerMover = mover
    local function MoveTo(f)
        local x, y = GetCursorPosition()
        local s = f:GetEffectiveScale() or 1
        local left, top = OnScreen(f, mover.left + (x - mover.x) / s, mover.top + (y - mover.y) / s)
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left, top)
    end
    local function MoveEnd()
        local f = mover.window
        mover.window = nil
        mover:Hide()
        if not f then return end
        dragEndedAt = (GetTime and GetTime()) or 0
        SavePosition(f)
    end
    mover:SetScript("OnUpdate", function(self)
        local f = self.window
        if not f or not f:IsShown() then
            MoveEnd()
            return
        end
        MoveTo(f)
        if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then MoveEnd() end
    end)

    local function MoveStart(self)
        local f = WindowOf(self)
        if not f then return end
        if FDJ.TrackerInWindow(f) then f = f.fdjTop end
        if f.fdjDocked then
            local a = _G.ForeverDungeonJournalArrow
            local start = a and a.GetScript and a:GetScript("OnDragStart")
            if start then
                mover.dockArrow = a
                start(a)
            end
            return
        end
        local left, top = f:GetLeft(), f:GetTop()
        if not left or not top then return end
        mover.window, mover.left, mover.top = f, left, top
        mover.x, mover.y = GetCursorPosition()
        mover:Show()
    end

    local function MoveStop(self)
        if mover.dockArrow then
            local a = mover.dockArrow
            mover.dockArrow = nil
            local stop = a.GetScript and a:GetScript("OnDragStop")
            if stop then stop(a) end
            dragEndedAt = (GetTime and GetTime()) or 0
            return
        end
        local f = mover.window
        local mine = WindowOf(self)
        if FDJ.TrackerInWindow(mine) then mine = mine.fdjTop end
        if not f or f ~= mine then return end
        MoveTo(f)
        MoveEnd()
    end


    local function JustDragged()
        return GetTime and (GetTime() - dragEndedAt) < 0.25
    end


    local function ScaleTo(f, scale)
        scale = math.max(MIN_SCALE, math.min(MAX_SCALE, scale))
        local eff = f:GetEffectiveScale()
        local left, top = f:GetLeft(), f:GetTop()
        f:SetScale(scale)
        for _, wing in ipairs(f.fdjWings or {}) do
            if FDJ.TrackerInWindow(wing) then wing:SetScale(scale) end
        end
        if left and top then
            local now = f:GetEffectiveScale()
            f:ClearAllPoints()
            f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left * eff / now, top * eff / now)
        end
    end

    local function ShowJournal()
        local journal = _G.ForeverDungeonJournalFrame
        if not journal then return nil end
        if not journal:IsShown() then journal:Show() end
        return journal
    end

    local function OpenInJournal(name, questID)
        if not name or not FDJ.OpenQuestPage or not ShowJournal() then return end
        FDJ.OpenQuestPage(name, questID)
    end

    local function OpenChainStep(name, questID, stepID)
        if not name or not ShowJournal() then return end
        if FDJ.OpenQuestChainStep then
            FDJ.OpenQuestChainStep(name, questID, stepID)
        elseif FDJ.OpenQuestPage then
            FDJ.OpenQuestPage(name, questID)
        end
    end


    local function TooltipBeside(owner, gap)
        GameTooltip:SetOwner(owner, "ANCHOR_NONE")
        GameTooltip:ClearAllPoints()
        local f = WindowOf(owner)
        local x = f and f:GetCenter()
        local onRight = false
        if x and UIParent then
            local ratio = (f:GetEffectiveScale() or 1) / (UIParent:GetEffectiveScale() or 1)
            onRight = x * ratio > (UIParent:GetWidth() or 0) / 2
        end
        if onRight then
            GameTooltip:SetPoint("TOPRIGHT", owner, "TOPLEFT", -gap, 4)
        else
            GameTooltip:SetPoint("TOPLEFT", owner, "TOPRIGHT", gap, 4)
        end
    end

    local function ShowRowTooltip(row)
        local info = row.info
        if not info then return end
        local quest = info.quest
        TooltipBeside(row, SIDE + 6)
        GameTooltip:SetText(info.name or "", 1, 0.82, 0, 1, true)
        if info.state == "done" then
            GameTooltip:AddLine(T("TRACK_DONE"), GREEN[1], GREEN[2], GREEN[3])
        elseif info.state == "ready" then
            GameTooltip:AddLine(T("TRACK_READY"), GREEN[1], GREEN[2], GREEN[3])
        elseif info.state == "log" then
            GameTooltip:AddLine(T("TRACK_IN_LOG"), 1.00, 0.82, 0.10)
        elseif quest.requires then
            if info.low then
                GameTooltip:AddLine(T("AVAILABLE_FROM_LEVEL", quest.requires), 1.00, 0.30, 0.30)
            else
                GameTooltip:AddLine(T("AVAILABLE_FROM_LEVEL", quest.requires), 0.80, 0.80, 0.80)
            end
        end
        local goal = Field(quest.id, "objective", quest.objective)
        if type(goal) == "string" and goal ~= "" and info.state ~= "done" then
            GameTooltip:AddLine(goal, 1, 1, 1, true)
        end
        if info.state == "todo" and quest.pickup then
            GameTooltip:AddLine(Hex(GOLD) .. T("STARTS_AT") .. ":|r " .. (Field(quest.id, "pickup", quest.pickup) or ""), 0.90, 0.90, 0.90, true)
        elseif (info.state == "log" or info.state == "ready") and quest.turnin then
            GameTooltip:AddLine(Hex(GOLD) .. T("TURN_IN") .. ":|r " .. (Field(quest.id, "turnin", quest.turnin) or ""), 0.90, 0.90, 0.90, true)
        end
        GameTooltip:AddLine(T("TRACK_CLICK"), 0.55, 0.55, 0.55)
        GameTooltip:Show()
    end


    local function ShowStepTooltip(button)
        local row = button:GetParent()
        local info = row and row.info
        local step = info and info.step
        if not step then return end
        local details = FDJ.QUEST_PREREQ_DETAILS and FDJ.QUEST_PREREQ_DETAILS[step.id] or {}
        TooltipBeside(button, SIDE + TEXT_X + 6)
        GameTooltip:SetText(info.stepName or "", 1, 0.82, 0, 1, true)
        GameTooltip:AddLine(T("TRACK_IN_LOG"), 1.00, 0.82, 0.10)
        local goal = Field(step.id, "objective", details.objective)
        if type(goal) == "string" and goal ~= "" then GameTooltip:AddLine(goal, 1, 1, 1, true) end
        local turnin = Field(step.id, "turnin", details.turnin)
        if type(turnin) == "string" and turnin ~= "" then
            GameTooltip:AddLine(Hex(GOLD) .. T("TURN_IN") .. ":|r " .. turnin, 0.90, 0.90, 0.90, true)
        end
        GameTooltip:AddLine(T("TRACK_CLICK"), 0.55, 0.55, 0.55)
        GameTooltip:Show()
    end


    local function Highlight(button, x1, y1, x2, y2)
        local highlight = button:CreateTexture(nil, "HIGHLIGHT")
        highlight:SetPoint("TOPLEFT", button, "TOPLEFT", x1, y1)
        highlight:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", x2, y2)
        highlight:SetColorTexture(1, 0.82, 0.25, 0.08)
        return highlight
    end




    local function ShowChainLineTooltip(line)
        local entry = line.entry
        if not entry then return end
        local id, details = entry.step.id, entry.details
        TooltipBeside(line, SIDE + TEXT_X + 6)
        GameTooltip:SetText(entry.name or "", 1, 0.82, 0, 1, true)
        if entry.state == "done" then
            GameTooltip:AddLine(T("TRACK_DONE"), GREEN[1], GREEN[2], GREEN[3])
        elseif entry.state == "ready" then
            GameTooltip:AddLine(T("TRACK_READY"), GREEN[1], GREEN[2], GREEN[3])
        elseif entry.state == "log" then
            GameTooltip:AddLine(T("TRACK_IN_LOG"), 1.00, 0.82, 0.10)
        end

        local goal = (not entry.combined) and Field(id, "objective", details.objective) or nil
        if type(goal) == "string" and goal ~= "" and entry.state ~= "done" then GameTooltip:AddLine(goal, 1, 1, 1, true) end
        local turnin = Field(id, "turnin", details.turnin)
        if type(turnin) == "string" and turnin ~= "" and entry.state ~= "done" then
            GameTooltip:AddLine(Hex(GOLD) .. T("TURN_IN") .. ":|r " .. turnin, 0.90, 0.90, 0.90, true)
        end
        GameTooltip:AddLine(T("TRACK_CLICK"), 0.55, 0.55, 0.55)
        GameTooltip:Show()
    end

    local function MakeChainLine(row)
        local line = CreateFrame("Button", nil, row)
        line:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        line:RegisterForDrag("LeftButton")
        line.text = line:CreateFontString(nil, "OVERLAY", "ForeverDJ_GameFontHighlightSmall")
        line.text:SetPoint("TOPLEFT", line, "TOPLEFT", STEP_TEXT_X, 0)
        line.text:SetJustifyH("LEFT")
        line.text:SetWordWrap(true)
        if line.text.SetSpacing then line.text:SetSpacing(2) end
        Highlight(line, -3, 2, 3, -2):SetColorTexture(1, 0.82, 0.25, 0.14)
        local mark = CreateFrame("Button", nil, line)
        line.mark = mark
        mark:SetSize(STEP_ICON, STEP_ICON)
        mark:SetPoint("CENTER", line, "TOPLEFT", STEP_ICON / 2, -6)
        mark:SetFrameLevel(line:GetFrameLevel() + 2)
        mark:RegisterForClicks("LeftButtonUp")
        mark:RegisterForDrag("LeftButton")
        mark.icon = mark:CreateTexture(nil, "ARTWORK")
        mark.icon:SetAllPoints()
        mark.glow = mark:CreateTexture(nil, "HIGHLIGHT")
        mark.glow:SetAllPoints()
        mark.glow:SetBlendMode("ADD")
        mark:SetScript("OnClick", function(self)
            local entry = self:GetParent().entry
            if JustDragged() or not entry then return end
            local spot, turnIn = entry.start, nil
            if entry.state == "ready" or entry.state == "log" then spot, turnIn = entry.turnin, not entry.goTo end
            local show = FDJ.MapMarkers and FDJ.MapMarkers.ShowRecordedLocationOnMap
            if not spot or not show then return end
            spot = (FDJ.LocalizeMapLocation and FDJ.LocalizeMapLocation(spot)) or spot
            FDJ.pendingMarkerQuestTitle = (entry.arrowName or entry.name)
            FDJ.pendingMarkerTurnIn = turnIn
            FDJ.pendingMarkerQuestID = entry.step and entry.step.id
            FDJ.pendingMarkerObjective = entry.goTo and true or nil
            show(spot, spot.label)
        end)
        mark:SetScript("OnEnter", function(self)
            local entry = self:GetParent().entry
            if not entry then return end
            local id, details = entry.step.id, entry.details
            TooltipBeside(self, SIDE + 4)
            local where
            if entry.goTo and entry.state == "log" then
                GameTooltip:SetText(T("SHOW_ON_MAP"), 1, 0.82, 0)
                where = FDJ.LocalizeFreeText and FDJ.LocalizeFreeText(entry.turnin.label) or entry.turnin.label
            elseif entry.state == "ready" or entry.state == "log" then
                GameTooltip:SetText(T("SHOW_TURN_IN"), 1, 0.82, 0)
                where = Field(id, "turnin", details.turnin)
            else
                GameTooltip:SetText(T("SHOW_GIVER_ON_MAP"), 1, 0.82, 0)
                where = Field(id, "pickup", details.pickup)
            end
            if type(where) == "string" and where ~= "" then GameTooltip:AddLine(where, 1, 1, 1, true) end
            GameTooltip:Show()
        end)
        mark:SetScript("OnLeave", function() GameTooltip:Hide() end)
        mark:SetScript("OnDragStart", MoveStart)
        mark:SetScript("OnDragStop", MoveStop)
        line:SetScript("OnClick", function(self, button)
            local entry = self.entry
            local info = self:GetParent().info
            if JustDragged() or not entry or not info then return end
            if button ~= "RightButton" and FDJ.RouteTestBack and FDJ.RouteTestBack() then return end



            if button == "RightButton" then
                if type(entry.step.id) == "number" and FDJ.ShowQuestRowMenu then FDJ.ShowQuestRowMenu(self, entry.step.id, entry.name) end
                return
            end
            if entry.step.id and FDJ.TryLinkQuest and FDJ.TryLinkQuest(entry.step.id, entry.name, nil) then return end
            local f = WindowOf(self)
            OpenChainStep(f and f.dungeon, info.quest.id, entry.step.id)
        end)
        line:SetScript("OnDragStart", MoveStart)
        line:SetScript("OnDragStop", MoveStop)
        line:SetScript("OnEnter", ShowChainLineTooltip)
        line:SetScript("OnLeave", function() GameTooltip:Hide() end)
        line:Hide()
        return line
    end


    local function SetChainLine(line, entry, width)
        line.entry = entry
        local mark, state = line.mark, entry.state
        local icon, grey, clickable
        if state == "done" then
            icon = ICON_DONE
        elseif state == "ready" then
            icon, clickable = ICON_LOG, entry.turnin ~= nil
        elseif state == "log" then
            icon, grey, clickable = ICON_LOG, true, entry.turnin ~= nil
        elseif state == "next" then
            icon, clickable = ICON_TODO, entry.start ~= nil
        end



        local roundMark = state == "ready" and entry.turnin ~= nil and FDJ.CreateTurnInButton ~= nil
        if roundMark then icon = nil end
        mark.icon:SetTexture(icon)
        mark.icon:SetDesaturated(grey == true)
        mark.icon:SetAlpha(grey and 0.75 or 1)
        mark.glow:SetTexture(icon)
        mark.glow:SetShown(clickable == true)
        mark:EnableMouse(clickable == true)
        mark:SetShown(icon ~= nil)
        local color = (state == "done" and DONE) or ((state == "ready" or state == "log") and GOLD)
            or (state == "next" and TODO) or GREY
        local label = (entry.label or (entry.index .. ". ")) .. (entry.name or "")
        local parts = { Hex(color) .. label .. "|r" }
        for _, text in ipairs(entry.parts or {}) do parts[#parts + 1] = text end
        local textW = math.max(40, width - STEP_TEXT_X)
        line.text:SetWidth(textW)
        line.text:SetText(table.concat(parts, "\n"))
        local height = math.max(12, line.text:GetStringHeight() or 12)
        line:SetSize(width, height)
        if roundMark then
            if not line.turnInMark then
                line.turnInMark = FDJ.CreateTurnInButton(line, 16)
                line.turnInMark:SetFrameLevel(line:GetFrameLevel() + 3)
                line.measure = line:CreateFontString(nil, "OVERLAY", "ForeverDJ_GameFontHighlightSmall")
                line.measure:Hide()
            end
            line.measure:SetText(label)
            local nameW = line.measure:GetStringWidth() or 0
            local size = FDJ.StepMarkSize()
            FDJ.ResizeTurnInButton(line.turnInMark, size)
            line.turnInMark:ClearAllPoints()
            line.turnInMark:SetPoint("LEFT", line, "TOPLEFT", STEP_TEXT_X + math.min(nameW + 4, math.max(0, textW - size)), -6)
            local details = entry.details or {}
            FDJ.SetTurnInButton(line.turnInMark,
                { id = entry.step and entry.step.id, turnin = details.turnin, turninMap = details.turninMap }, entry.name)
        elseif line.turnInMark then
            FDJ.SetTurnInButton(line.turnInMark, nil)
        end
        line:Show()
        return height
    end



    local function PressMark(mark, down)
        local button = mark.button
        if not button then return end
        button.ring:SetAtlas(down and POI_RING_DOWN or POI_RING)
        button.display:ClearAllPoints()
        button.display:SetPoint("CENTER", button, "CENTER", down and 1 or 0, down and -1 or 0)
        if mark.sharp then
            local shade = down and 0.8 or 1
            mark.sharp:SetVertexColor(shade, shade, shade)
            mark.sharp:ClearAllPoints()
            mark.sharp:SetPoint("CENTER", button, "CENTER", down and 1 or 0, down and -1 or 0)
        end
    end

    local function MakeRow(parent)
        local row = CreateFrame("Button", nil, parent)
        row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        row:RegisterForDrag("LeftButton")






        local okMark, made = pcall(CreateFrame, "Button", nil, row, "InsecureActionButtonTemplate")
        local mark = okMark and made or CreateFrame("Button", nil, row)
        mark._fdjCanTarget = (okMark and made) and true or false
        if mark._fdjCanTarget then mark:SetAttribute("useOnKeyDown", false) end
        row.mark = mark
        mark:SetSize(ICON_SIZE, ICON_SIZE)
        mark:SetPoint("CENTER", row, "TOPLEFT", ICON_X, -7)
        mark:RegisterForClicks("LeftButtonUp")
        mark:RegisterForDrag("LeftButton")
        row.icon = mark:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(ICON_SIZE, ICON_SIZE)
        row.icon:SetPoint("CENTER", mark, "CENTER", 0, 0)
        if HasQuestButton() then


            local button = CreateFrame("Frame", nil, mark)
            mark.button = button
            button:SetSize(POI_SIZE, POI_SIZE)
            button:SetPoint("CENTER", mark, "CENTER", 0, 0)
            button.ring = button:CreateTexture(nil, "ARTWORK")
            button.ring:SetAtlas(POI_RING)
            button.ring:SetSize(POI_SIZE, POI_SIZE)
            button.ring:SetPoint("CENTER")
            button.lit = button:CreateTexture(nil, "OVERLAY")
            button.lit:SetAtlas(POI_LIT)
            button.lit:SetBlendMode("ADD")
            button.lit:SetSize(POI_SIZE, POI_SIZE)
            button.lit:SetPoint("CENTER")
            button.lit:Hide()
            button.display = CreateFrame("Frame", nil, button)
            button.display:SetSize(POI_SIZE, POI_SIZE)
            button.display:SetFrameLevel(button:GetFrameLevel() + 1)
            button.icon = button.display:CreateTexture(nil, "ARTWORK")
            button.icon:SetAtlas(POI_TURN_IN)
            button.icon:SetSize(POI_SIZE, POI_SIZE)
            button.icon:SetPoint("CENTER")
            PressMark(mark, false)
            button:Hide()
        else
            mark.halo = mark:CreateTexture(nil, "BACKGROUND")
            mark.halo:SetSize(ICON_SIZE + 10, ICON_SIZE + 10)
            mark.halo:SetPoint("CENTER")
            mark.halo:SetTexture(GLOW)
            mark.halo:SetBlendMode("ADD")
            mark.halo:SetAlpha(0.55)
        end


        mark.glow = mark:CreateTexture(nil, "HIGHLIGHT")
        mark.glow:SetAllPoints(row.icon)
        mark.glow:SetTexture(ICON_LOG)
        mark.glow:SetBlendMode("ADD")

        mark:SetScript(mark._fdjCanTarget and "PostClick" or "OnClick", function(self)
            local info = self:GetParent().info
            if JustDragged() or not info then return end
            if info.state == "todo" then


                if info.start then
                    local spot = (FDJ.LocalizeMapLocation and FDJ.LocalizeMapLocation(info.start)) or info.start
                    local show = FDJ.MapMarkers and FDJ.MapMarkers.ShowRecordedLocationOnMap
                    if not show then return end
                    FDJ.pendingMarkerQuestTitle = info.name
                    FDJ.pendingMarkerQuestID = info.quest and info.quest.id
                    show(spot, spot.label or info.quest.pickup)
                elseif info.dungeonStart and FDJ.ShowTurnInOnDungeonMap and ShowJournal() then
                    FDJ.ShowTurnInOnDungeonMap(info.dungeonStart.dungeon, info.dungeonStart.spot, info.name, info.quest.id, true)
                end
                return
            end
            local inside = info.dungeonTurnin
            if inside then

                if FDJ.ShowTurnInOnDungeonMap and ShowJournal() then
                    FDJ.ShowTurnInOnDungeonMap(inside.dungeon, inside.spot, info.name, info.quest.id)
                end
                return
            end
            if not info.turnin then return end
            local spot = (FDJ.LocalizeMapLocation and FDJ.LocalizeMapLocation(info.turnin)) or info.turnin
            local show = FDJ.MapMarkers and FDJ.MapMarkers.ShowRecordedLocationOnMap
            if not show then return end
            FDJ.pendingMarkerQuestTitle = info.name
            FDJ.pendingMarkerTurnIn = not info.goTo
            FDJ.pendingMarkerQuestID = info.quest and info.quest.id
            FDJ.pendingMarkerObjective = info.goTo and true or nil
            show(spot, spot.label)
        end)
        mark:SetScript("OnMouseDown", function(self, button)
            if button == "LeftButton" then PressMark(self, true) end
        end)
        mark:SetScript("OnMouseUp", function(self)
            PressMark(self, false)
        end)
        mark:SetScript("OnEnter", function(self)
            local info = self:GetParent().info
            if not info then return end

            local configure = FDJ.MapMarkers and FDJ.MapMarkers.ConfigureTargetAndMarkAction
            if configure then configure(self, (info.state == "todo" and info.start) or info.turnin or nil, true) end
            if info.state == "todo" then
                if not (info.start or info.dungeonStart) then return end
                TooltipBeside(self, SIDE + 4)
                GameTooltip:SetText(T("SHOW_GIVER_ON_MAP"), 1, 0.82, 0)
                local where = Field(info.quest.id, "pickup", info.quest.pickup)
                if type(where) == "string" and where ~= "" then GameTooltip:AddLine(where, 1, 1, 1, true) end
                GameTooltip:Show()
                return
            end
            if not (info.turnin or info.dungeonTurnin) then return end
            if self.button then self.button.lit:Show() end
            if self.halo then self.halo:SetAlpha(1) end
            TooltipBeside(self, SIDE + 4)
            local where
            if info.goTo then
                GameTooltip:SetText(T("SHOW_ON_MAP"), 1, 0.82, 0)
                where = info.quest.objectiveWhere
            else
                GameTooltip:SetText(T("SHOW_TURN_IN"), 1, 0.82, 0)
                where = Field(info.quest.id, "turnin", info.quest.turnin)
            end
            if type(where) == "string" and where ~= "" then GameTooltip:AddLine(where, 1, 1, 1, true) end
            GameTooltip:Show()
        end)
        mark:SetScript("OnLeave", function(self)
            if self.button then self.button.lit:Hide() end
            if self.halo then self.halo:SetAlpha(0.55) end
            GameTooltip:Hide()
        end)
        mark:SetScript("OnDragStart", function(self)
            PressMark(self, false)
            MoveStart(self)
        end)
        mark:SetScript("OnDragStop", function(self)
            PressMark(self, false)
            MoveStop(self)
        end)
        mark:EnableMouse(false)



        local door = CreateFrame("Frame", nil, row)
        row.door = door
        door:SetSize(DOOR_SIZE, DOOR_SIZE)
        door:SetPoint("CENTER", row, "TOPLEFT", DOOR_X, -7)
        local inset = math.floor(DOOR_SIZE / 5)
        door:SetHitRectInsets(inset, inset, inset, inset)
        door.tex = door:CreateTexture(nil, "ARTWORK")
        door.tex:SetAllPoints()
        local atlas = C_Texture and type(C_Texture.GetAtlasInfo) == "function" and C_Texture.GetAtlasInfo("Dungeon")
        if atlas and door.tex.SetAtlas then
            door.tex:SetAtlas("Dungeon")
        else

            door.tex:ClearAllPoints()
            door.tex:SetPoint("CENTER")
            door.tex:SetSize(DOOR_SIZE * 0.66, DOOR_SIZE * 0.66)
            door.tex:SetTexture("Interface\\Icons\\INV_Misc_Rune_01")
            door.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        end
        if door.SetMouseClickEnabled and door.SetMouseMotionEnabled then
            door:SetMouseMotionEnabled(true)
            door:SetMouseClickEnabled(false)
        else
            door:EnableMouse(true)
        end
        door:SetScript("OnEnter", function(self)
            TooltipBeside(self, SIDE + 4)
            GameTooltip:SetText(T("IN_DUNGEON"), 1, 0.82, 0)
            GameTooltip:Show()
        end)
        door:SetScript("OnLeave", function() GameTooltip:Hide() end)
        door:Hide()



        local chainIcon = CreateFrame("Button", nil, row)
        row.chainIcon = chainIcon
        chainIcon:SetSize(CHAIN_SIZE, CHAIN_SIZE)
        chainIcon:RegisterForClicks("LeftButtonUp")
        chainIcon:RegisterForDrag("LeftButton")
        chainIcon.tex = chainIcon:CreateTexture(nil, "ARTWORK")
        chainIcon.tex:SetAllPoints()
        chainIcon.tex:SetTexture(CHAIN)
        local chainLit = chainIcon:CreateTexture(nil, "HIGHLIGHT")
        chainLit:SetAllPoints()
        chainLit:SetTexture(CHAIN)
        chainLit:SetBlendMode("ADD")
        chainIcon:SetScript("OnClick", function(self)
            local info = self:GetParent().info
            if JustDragged() or not info or not info.chain then return end
            local open = ChainsOpen()
            open[info.quest.id] = not open[info.quest.id] or nil
            if FDJ.RefreshQuestTracker then FDJ.RefreshQuestTracker() end
        end)
        chainIcon:SetScript("OnEnter", function(self)
            TooltipBeside(self, SIDE + 4)
            GameTooltip:SetText(T("REQUIRED_QUESTS"), 1, 0.82, 0.25)
            GameTooltip:AddLine(T("SHOW_WHOLE_CHAIN"), 0.85, 0.85, 0.85)
            GameTooltip:Show()
        end)
        chainIcon:SetScript("OnLeave", function() GameTooltip:Hide() end)
        chainIcon:SetScript("OnDragStart", MoveStart)
        chainIcon:SetScript("OnDragStop", MoveStop)
        chainIcon:Hide()
        row.chainLines = {}


        local okBox, box = pcall(CreateFrame, "CheckButton", nil, row, "UICheckButtonTemplate")
        if okBox and box then
            row.routeBox = box
            box:SetSize(20, 20)
            box:SetPoint("TOPRIGHT", row, "TOPRIGHT", 4, 3)
            box:SetScript("OnClick", function(self)
                local owner = self:GetParent()
                local info, window = owner.info, owner:GetParent()
                local name = window and window.dungeon
                if not (info and info.quest and info.quest.id and name) then return end


                if not RouteOn(name) then
                    FDJ.TrackerUntracked(name)[info.quest.id] = (not self:GetChecked()) or nil
                    if FDJ.RefreshQuestTracker then FDJ.RefreshQuestTracker() end
                    return
                end


                local value = nil
                if not self:GetChecked() then value = true elseif info.quest.routeOptIn then value = false end
                RouteSkips(name)[info.quest.id] = value
                if PlaySound and SOUNDKIT then
                    local sound = self:GetChecked() and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON or SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF
                    if sound then pcall(PlaySound, sound) end
                end
                if FDJ.RefreshQuestTracker then FDJ.RefreshQuestTracker() end
            end)
            box:SetScript("OnEnter", function(self)
                local window = self:GetParent() and self:GetParent():GetParent()
                local routedHere = window and window.dungeon and RouteOn(window.dungeon)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                if routedHere then
                    GameTooltip:SetText(T(self:GetChecked() and "ROUTE_BOX_ON" or "ROUTE_BOX_OFF"), 1, 1, 1, 1, true)
                else
                    GameTooltip:SetText(T(self:GetChecked() and "TRACK_BOX_ON" or "TRACK_BOX_OFF"), 1, 1, 1, 1, true)
                end
                GameTooltip:Show()
            end)
            box:SetScript("OnLeave", function() GameTooltip:Hide() end)
            box:Hide()
        end






        do
            local hb = CreateFrame("Button", nil, row)
            row.hideBtn = hb
            hb:SetSize(14, 14)
            hb:SetPoint("TOPRIGHT", row, "TOPRIGHT", 1, 0)
            hb:RegisterForClicks("LeftButtonUp")
            hb:RegisterForDrag("LeftButton")
            hb.tex = hb:CreateTexture(nil, "ARTWORK")
            hb.tex:SetAllPoints()
            hb.lit = hb:CreateTexture(nil, "HIGHLIGHT")
            hb.lit:SetAllPoints()
            hb.lit:SetBlendMode("ADD")
            hb:SetScript("OnClick", function(self)
                if JustDragged() then return end
                local owner = self:GetParent()
                local info, window = owner.info, owner:GetParent()
                local name = window and window.dungeon
                if not (info and info.quest and info.quest.id and name) then return end
                local list = FDJ.TrackerUntracked(name)
                list[info.quest.id] = (not list[info.quest.id]) or nil
                GameTooltip:Hide()
                if FDJ.RefreshQuestTracker then FDJ.RefreshQuestTracker() end
            end)
            hb:SetScript("OnDragStart", MoveStart)
            hb:SetScript("OnDragStop", MoveStop)
            hb:SetScript("OnEnter", function(self)
                local info = self:GetParent().info
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(T((info and info.untracked) and "TRACK_X_BACK" or "TRACK_X_HIDE"), 1, 1, 1, 1, true)
                GameTooltip:Show()
            end)
            hb:SetScript("OnLeave", function() GameTooltip:Hide() end)
            hb:Hide()
        end




        local ok, use = pcall(CreateFrame, "Button", nil, row, "InsecureActionButtonTemplate")
        if not ok or not use then use = nil end
        if use then
            row.use = use
            use:SetSize(ITEM_SIZE, ITEM_SIZE)
            use:SetPoint("CENTER", row, "TOPLEFT", ICON_X, -7)
            use:SetFrameLevel(mark:GetFrameLevel() + 2)
            use:RegisterForClicks("LeftButtonUp")
            use:SetAttribute("useOnKeyDown", false)
            use:SetAttribute("type", "item")
            use.icon = use:CreateTexture(nil, "ARTWORK")
            use.icon:SetAllPoints()
            use.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            local lit = use:CreateTexture(nil, "HIGHLIGHT")
            lit:SetAllPoints()
            lit:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
            lit:SetBlendMode("ADD")
            use:SetScript("PreClick", function(self)
                local info = self:GetParent().info
                if InCombatLockdown and InCombatLockdown() then
                    if UIErrorsFrame and ERR_NOT_IN_COMBAT then UIErrorsFrame:AddMessage(ERR_NOT_IN_COMBAT, 1, 0.1, 0.1) end
                    return
                end
                if info and info.quest then
                    FDJ.trackerAcceptQuest = { id = info.quest.id, at = GetTime and GetTime() or 0 }
                end
            end)
            use:SetScript("OnEnter", function(self)
                TooltipBeside(self, SIDE + 4)
                if self.itemID and GameTooltip.SetItemByID then
                    GameTooltip:SetItemByID(self.itemID)
                else
                    local info = self:GetParent().info
                    GameTooltip:SetText(info and info.name or "", 1, 0.82, 0)
                end
                GameTooltip:AddLine(T("TRACK_ACCEPT"), GREEN[1], GREEN[2], GREEN[3])
                GameTooltip:Show()
            end)
            use:SetScript("OnLeave", function() GameTooltip:Hide() end)
            use:Hide()
        end

        row.title = row:CreateFontString(nil, "OVERLAY", "ForeverDJ_GameFontNormal")
        row.title:SetPoint("TOPLEFT", row, "TOPLEFT", TEXT_X, 0)
        row.title:SetJustifyH("LEFT")
        row.title:SetWordWrap(true)

        row.sub = row:CreateFontString(nil, "OVERLAY", "ForeverDJ_GameFontHighlightSmall")
        row.sub:SetPoint("TOPLEFT", row.title, "BOTTOMLEFT", 0, -3)
        row.sub:SetJustifyH("LEFT")
        row.sub:SetWordWrap(true)
        if row.sub.SetSpacing then row.sub:SetSpacing(2) end

        Highlight(row, -5, 3, 5, -3)


        local step = CreateFrame("Button", nil, row)
        row.step = step
        step:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        step:RegisterForDrag("LeftButton")
        step.text = step:CreateFontString(nil, "OVERLAY", "ForeverDJ_GameFontHighlightSmall")
        step.text:SetPoint("TOPLEFT", step, "TOPLEFT", 0, 0)
        step.text:SetJustifyH("LEFT")
        step.text:SetWordWrap(true)
        if step.text.SetSpacing then step.text:SetSpacing(2) end
        Highlight(step, -3, 2, 3, -2):SetColorTexture(1, 0.82, 0.25, 0.14)
        step:SetScript("OnClick", function(self, button)
            local info = self:GetParent().info
            if JustDragged() or not info or not info.step then return end
            if button ~= "RightButton" and FDJ.RouteTestBack and FDJ.RouteTestBack() then return end
            if button == "RightButton" then
                if FDJ.ShowQuestRowMenu then FDJ.ShowQuestRowMenu(self, info.step.id, info.stepName) end
                return
            end
            if FDJ.TryLinkQuest and FDJ.TryLinkQuest(info.step.id, info.stepName, nil) then return end
            local f = WindowOf(self)
            OpenChainStep(f and f.dungeon, info.quest.id, info.step.id)
        end)
        step:SetScript("OnDragStart", MoveStart)
        step:SetScript("OnDragStop", MoveStop)
        step:SetScript("OnEnter", ShowStepTooltip)
        step:SetScript("OnLeave", function() GameTooltip:Hide() end)
        step:Hide()

        row:SetScript("OnClick", function(self, button)
            if JustDragged() or not self.info then return end
            if button ~= "RightButton" and FDJ.RouteTestBack and FDJ.RouteTestBack() then return end
            local quest = self.info.quest






            if button == "RightButton" then
                if FDJ.ShowQuestRowMenu then FDJ.ShowQuestRowMenu(self, quest.id, self.info.name) end
                return
            end
            if FDJ.TryLinkQuest and FDJ.TryLinkQuest(quest.id, self.info.name, quest.level) then return end
            local f = WindowOf(self)
            OpenInJournal(f and f.dungeon, quest.id)
        end)
        row:SetScript("OnDragStart", MoveStart)
        row:SetScript("OnDragStop", MoveStop)
        row:SetScript("OnEnter", ShowRowTooltip)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        return row
    end

    local Refresh, Layout


    local function Build(index)
        if windows[index] then return windows[index] end
        local name = "ForeverDungeonJournalQuestTracker" .. (index > 1 and index or "")
        local f = CreateFrame("Frame", name, UIParent, "BackdropTemplate")
        windows[index] = f
        f.fdjTracker = true
        f.slot = index
        f:SetSize(WIDTH, COLLAPSED_H)



        f:SetFrameStrata("MEDIUM")
        f:SetFrameLevel(20)
        f:SetClampedToScreen(true)
        f:SetMovable(true)
        f:EnableMouse(true)
        f:RegisterForDrag("LeftButton")
        if f.SetDontSavePosition then pcall(f.SetDontSavePosition, f, true) end
        f:SetScript("OnDragStart", MoveStart)
        f:SetScript("OnDragStop", MoveStop)

        f:SetScript("OnMouseWheel", function(self, delta) if FDJ.TrackerDockWheel then FDJ.TrackerDockWheel(self, delta) end end)
        if f.EnableMouseWheel then f:EnableMouseWheel(false) end

        f:SetBackdrop({ bgFile = WHITE, insets = { left = 6, right = 6, top = 6, bottom = 6 } })
        f:SetBackdropColor(0.176, 0.13, 0.15, 0.90)
        local ok, copied = pcall(GameArt, f)
        if not (ok and copied) then
            f.art = nil
            LinedArt(f)
            f.linedArt = { f:GetRegions() }
        end



        local over = CreateFrame("Button", nil, f)
        f.header = over
        over:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
        over:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
        over:SetHeight(TITLE_H + 2)
        over:SetFrameLevel(f:GetFrameLevel() + 4)
        over:RegisterForClicks("LeftButtonUp")
        over:RegisterForDrag("LeftButton")
        over:SetScript("OnDragStart", MoveStart)
        over:SetScript("OnDragStop", MoveStop)
        over:SetScript("OnClick", function()
            if JustDragged() then return end
            OpenInJournal(f.dungeon, nil)
        end)

        over.count = over:CreateFontString(nil, "OVERLAY", "ForeverDJ_GameFontDisableSmall")
        over.count:SetPoint("LEFT", f, "TOPLEFT", 12, -12)

        local close = CreateFrame("Button", nil, over, "UIPanelCloseButton")
        f.close = close
        close:SetPoint("CENTER", f, "TOPRIGHT", -13, -13)
        close:SetFrameLevel(over:GetFrameLevel() + 2)
        close:SetScript("OnClick", function()
            if f.dungeon and FDJ.ToggleQuestTracking then FDJ.ToggleQuestTracking(f.dungeon) end
        end)
        close:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(T("TRACK_STOP"), 1, 1, 1)
            GameTooltip:Show()
        end)
        close:SetScript("OnLeave", function() GameTooltip:Hide() end)




        local fold = CreateFrame("Button", nil, over)
        f.fold = fold
        fold:SetSize(14, 14)


        fold:SetPoint("LEFT", f, "TOPLEFT", 46, -12)
        fold:SetFrameLevel(over:GetFrameLevel() + 2)
        fold:SetHighlightTexture("Interface\\Buttons\\UI-PlusButton-Hilight", "ADD")
        fold:SetScript("OnClick", function()
            if not f.dungeon then return end
            local folded = FDJ.TrackerInWindow(f) and FDJ.TrackerWingOpen() or Folded()
            folded[f.dungeon] = not folded[f.dungeon] or nil
            if PlaySound and SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON then
                pcall(PlaySound, SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
            end
            Layout(f)
        end)

        over.icon = over:CreateTexture(nil, "OVERLAY")
        over.icon:SetSize(15, 15)
        over.icon:SetTexture(BOOK)
        over.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        over.title = over:CreateFontString(nil, "OVERLAY", "ForeverDJ_GameFontNormalSmall")
        over.title:SetPoint("LEFT", over.icon, "RIGHT", 4, 0)
        over.title:SetJustifyH("LEFT")
        over.title:SetWordWrap(false)



        local grip = CreateFrame("Button", nil, f)
        f.grip = grip
        grip:SetSize(14, 14)
        grip:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -3, 3)
        grip:SetFrameLevel(f:GetFrameLevel() + 20)
        grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
        grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
        grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
        grip:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        local function FinishScaling(self)
            self.dragging = false
            Slot(f.slot).scale = f:GetScale()
            SavePosition(f)
        end
        grip:SetScript("OnMouseDown", function(self, button)
            if button ~= "LeftButton" then return end
            self.startX = GetCursorPosition()
            self.startScale = f:GetScale() or 1
            self.unit = WIDTH * ((UIParent and UIParent:GetEffectiveScale()) or 1)
            self.dragging = true
        end)
        grip:SetScript("OnMouseUp", function(self, button)
            if button == "RightButton" then
                ScaleTo(f, 1)
                FinishScaling(self)
            elseif self.dragging then
                FinishScaling(self)
            end
        end)
        grip:SetScript("OnUpdate", function(self)
            if not self.dragging then return end
            if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then
                FinishScaling(self)
                return
            end


            local x = GetCursorPosition()
            local scale = self.startScale + (x - self.startX) / self.unit
            if math.abs(scale - (f:GetScale() or 1)) > 0.004 then ScaleTo(f, scale) end
        end)
        grip:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOPLEFT")
            GameTooltip:SetText(T("RESIZE_TIP_TITLE"), 1, 0.82, 0.27)
            GameTooltip:AddLine(T("RESIZE_TIP"), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        grip:SetScript("OnLeave", function() GameTooltip:Hide() end)






        close:SetAlpha(0)
        grip:SetAlpha(0)
        f:HookScript("OnUpdate", function(self)
            local over = (self:IsMouseOver(4, -4, -4, 4) or grip.dragging) and true or false
            if over ~= self.fdjHoverBits then
                self.fdjHoverBits = over
                close:SetAlpha(over and 1 or 0)
                grip:SetAlpha(over and 1 or 0)
            end
        end)

        f.rows = {}
        f:SetScale(math.max(MIN_SCALE, math.min(MAX_SCALE, tonumber(Slot(index).scale) or 1)))
        f:Hide()
        return f
    end

    Layout = function(f)
        local name = f and f.dungeon
        if not name then return end
        local quests = QuestsOf(name)
        local over = f.header



        local title = over.title
        title:SetWidth(0)
        title:SetText(FDJ.LocalizeDungeonName and FDJ.LocalizeDungeonName(name) or name)
        local full = (title.GetUnboundedStringWidth and title:GetUnboundedStringWidth()) or title:GetStringWidth() or 0



        local right = 29
        local textWidth = math.min(full, WIDTH - 46 - right - 18 - 19)
        title:SetWidth(math.ceil(textWidth))
        local blockWidth = 18 + 19 + textWidth
        local left = math.max(46, math.min(math.floor((WIDTH - blockWidth) / 2), WIDTH - right - blockWidth))
        f.fold:ClearAllPoints()
        f.fold:SetPoint("LEFT", f, "TOPLEFT", left, -12)
        over.icon:ClearAllPoints()
        over.icon:SetPoint("LEFT", f, "TOPLEFT", left + 18, -12)

        FDJ.TrackerWingLook(f)
        local collapsed = Folded()[name] == true
        if FDJ.TrackerInWindow(f) then collapsed = FDJ.TrackerWingOpen()[name] ~= true end
        f.fold:SetNormalTexture(collapsed and "Interface\\Buttons\\UI-PlusButton-Up" or "Interface\\Buttons\\UI-MinusButton-Up")
        f.fold:SetPushedTexture(collapsed and "Interface\\Buttons\\UI-PlusButton-Down" or "Interface\\Buttons\\UI-MinusButton-Down")
        if f.fdjDocked and FDJ.TrackerStepView and FDJ.TrackerStepView() and FDJ.TrackerSteps then

            for _, row in ipairs(f.rows) do row:Hide() end
            if FDJ.TrackerAllDone then FDJ.TrackerAllDone(f, false) end
            local level, doneCount = PlayerLevel(), 0
            for _, quest in ipairs(quests) do
                local state = RowInfo(quest, level).state
                if state == "done" or state == "ready" then doneCount = doneCount + 1 end
            end
            over.count:SetText(doneCount .. "/" .. #quests)
            local height = FDJ.TrackerSteps(f, name, collapsed)
            if collapsed then height = f.art and FOLDED_H or COLLAPSED_H end
            if FDJ.RouteTestTrackerRows then pcall(FDJ.RouteTestTrackerRows, f, name, 0, collapsed, WIDTH - SIDE * 2, SIDE, ROW_GAP) end
            f:SetHeight(height)
            f.grip:SetShown(not collapsed)
            FitArt(f, height, collapsed)
            return
        end
        if f.stepPool then
            for _, l in ipairs(f.stepPool) do l.icon:Hide() l.text:Hide() if l.btn then l.btn:Hide() end end
            if FDJ.TrackerStepsHideTicks then FDJ.TrackerStepsHideTicks(f) end
            for _, n in ipairs(f.stepNums or {}) do n:Hide() end
            for _, t in ipairs(f.stepSeps or {}) do t:Hide() end
            if f.stepNow then f.stepNow:Hide() end
            if f.stepNowEdge then f.stepNowEdge:Hide() end
            if f.stepToggle then f.stepToggle:Hide() end
        end

        local level = PlayerLevel()
        local rowWidth = WIDTH - SIDE * 2



        local infos, extra = {}, 0
        for i, quest in ipairs(quests) do
            local info = RowInfo(quest, level)

            if info.state == "todo" and not info.step then info.startItem = StartItemInBags(quest) end





            if info.state == "todo" and not info.step and not info.startItem and info.chain then
                for _, s in ipairs(info.chain) do
                    if type(s) == "table" and type(s.id) == "number" and not TurnedIn(s.id) then
                        local d = FDJ.QUEST_PREREQ_DETAILS and FDJ.QUEST_PREREQ_DETAILS[s.id]
                        if type(d) == "table" and not InLog(s.id) then
                            info.startItem = StartItemInBags({ startItem = d.startItem, startItemAlt = d.startItemAlt })
                        end
                        break
                    end
                end
            end
            info.inside = info.state == "todo" and not info.step and not info.startItem and StartsInDungeon(quest, name)

            local icons = ((info.chain and not info.startItem) and 1 or 0) + (info.inside and 1 or 0)
            if icons > extra then extra = icons end
            infos[i] = info
        end


        local function Rank(info)
            if info.state == "ready" then return 1 end
            if info.state == "log" then return 2 end
            if info.state == "done" then return 7 end
            if info.low then return 6 end
            if info.startItem then return 3 end
            if info.step then return 4 end
            return 5
        end
        local order = {}
        for i = 1, #quests do order[i] = i end
        table.sort(order, function(a, b)
            local ra, rb = Rank(infos[a]), Rank(infos[b])
            if ra ~= rb then return ra < rb end
            return a < b
        end)
        local textX = (extra == 0 and TEXT_X) or DOOR_TEXT_X + (extra - 1) * ICON_STEP
        local routed = RouteOn(name)
        local routeSkip = routed and RouteSkips(name) or nil






        local doneAll = 0
        for i = 1, #quests do
            local state = infos[i].state
            if state == "done" or state == "ready" then doneAll = doneAll + 1 end
        end
        local hiddenSet = (not routed) and FDJ.TrackerUntracked(name) or {}







        local shownOrder, hiddenOrder, doneOrder = {}, {}, {}
        for _, i in ipairs(order) do
            local info = infos[i]
            if info.state ~= "done" or not routed then
                if info.quest and info.quest.id ~= nil and hiddenSet[info.quest.id] then
                    info.untracked = true
                    if info.state == "done" then doneOrder[#doneOrder + 1] = i else hiddenOrder[#hiddenOrder + 1] = i end
                else
                    info.untracked = nil
                    shownOrder[#shownOrder + 1] = i
                end
            end
        end
        local untrackedOpen = FDJ.TrackerUntrackedOpen()[name] == true
        local doneOpen = FDJ.TrackerUntrackedOpen()[name .. "|done"] == true
        local hiddenFrom = #shownOrder + 1
        local doneFrom = hiddenFrom + (untrackedOpen and #hiddenOrder or 0)
        order = shownOrder
        if untrackedOpen then
            for _, i in ipairs(hiddenOrder) do order[#order + 1] = i end
        end
        if doneOpen then
            for _, i in ipairs(doneOrder) do order[#order + 1] = i end
        end
        local barPlaced, doneBarPlaced = false, false
        local textW = rowWidth - textX - 18
        local y = ROWS_TOP
        local done = 0
        local dock = { index = 0 }
        for n, i in ipairs(order) do
            local info = infos[i]
            if n == hiddenFrom and #hiddenOrder > 0 and not barPlaced then
                y = FDJ.TrackerUntrackedBar(f, y, #hiddenOrder, untrackedOpen, collapsed)
                barPlaced = true
            end
            if n == doneFrom and #doneOrder > 0 and doneOpen and not doneBarPlaced then
                if not barPlaced then
                    y = FDJ.TrackerUntrackedBar(f, y, #hiddenOrder, untrackedOpen, collapsed)
                    barPlaced = true
                end
                y = FDJ.TrackerUntrackedBar(f, y, #doneOrder, doneOpen, collapsed, true)
                doneBarPlaced = true
            end

            if info.state == "done" or info.state == "ready" then done = done + 1 end
            local row = f.rows[n]
            if not row then
                row = MakeRow(f)
                f.rows[n] = row
            end
            row.info = info
            row:SetWidth(rowWidth)


            local mark = row.mark
            local clickable = info.turnin ~= nil or info.dungeonTurnin ~= nil
                or info.start ~= nil or info.dungeonStart ~= nil
            local questButton = mark.button ~= nil and info.state == "ready"



            mark:ClearAllPoints()
            mark:SetPoint("CENTER", row, "TOPLEFT",
                info.state == "ready" and math.max(ICON_X, (textX - 3) / 2) or ICON_X, -7)
            local item = row.use ~= nil and info.startItem or nil
            if row.use then
                if item then
                    row.use.itemID = item
                    row.use:SetAttribute("item", "item:" .. item)
                    local icon = (C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(item))
                        or (GetItemIcon and GetItemIcon(item)) or "Interface\\Icons\\INV_Misc_QuestionMark"
                    row.use.icon:SetTexture(icon)
                    row.use.icon:SetDesaturated(info.low == true)






                    row.use:ClearAllPoints()
                    row.use:SetPoint("CENTER", row, "TOPLEFT", math.max(ICON_X, (textX - 3) / 2), -7)
                end
                row.use:SetShown(item ~= nil)
            end
            row.icon:SetShown(not questButton and not item)
            row.icon:SetTexture(info.icon)
            row.icon:SetDesaturated(info.grey == true)
            row.icon:SetAlpha(info.grey and 0.75 or 1)
            local iconX = DOOR_X
            row.chainIcon:ClearAllPoints()
            row.chainIcon:SetPoint("CENTER", row, "TOPLEFT", iconX, -7)
            row.chainIcon:SetShown(info.chain ~= nil and not item)
            if info.chain and not item then
                row.chainIcon.tex:SetDesaturated(info.low == true)
                row.chainIcon.tex:SetAlpha(info.low and 0.75 or 1)
                iconX = iconX + ICON_STEP
            end
            row.door:ClearAllPoints()
            row.door:SetPoint("CENTER", row, "TOPLEFT", iconX, -7)
            row.door:SetShown(info.inside)
            if info.inside then
                row.door.tex:SetDesaturated(info.low == true)
                row.door.tex:SetAlpha(info.low and 0.75 or 1)
            end
            mark:EnableMouse(clickable and not item)
            if mark.button then
                mark.button:SetShown(questButton)
                PressMark(mark, false)
                if not clickable then mark.button.lit:Hide() end
            else
                mark.halo:SetShown(clickable and info.state == "ready")
            end
            mark.glow:SetTexture(info.icon)
            mark.glow:SetShown(clickable and not questButton and not item)
            if row.routeBox then
                local boxed = routed and info.state ~= "done" and info.quest and info.quest.id ~= nil
                row.routeBox:SetShown(boxed and true or false)
                if boxed then
                    row.routeBox:SetChecked(not routeSkip[info.quest.id] and not OptedOut(info.quest, routeSkip))
                end
            end
            if row.hideBtn then
                local hb = row.hideBtn
                local shown = (not routed) and info.quest ~= nil and info.quest.id ~= nil
                hb:SetShown(shown and true or false)
                if shown and info.untracked then
                    hb.tex:SetTexture("Interface\\Buttons\\UI-PlusButton-Up")
                    hb.tex:SetDesaturated(false)
                    hb.tex:SetVertexColor(1, 1, 1)
                    hb.lit:SetTexture("Interface\\Buttons\\UI-PlusButton-Hilight")
                    hb.lit:SetVertexColor(1, 1, 1)
                elseif shown then
                    hb.tex:SetTexture("Interface\\RaidFrame\\ReadyCheck-NotReady")
                    hb.tex:SetDesaturated(true)
                    hb.tex:SetVertexColor(1, 0.82, 0)
                    hb.lit:SetTexture("Interface\\RaidFrame\\ReadyCheck-NotReady")
                    hb.lit:SetDesaturated(true)
                    hb.lit:SetVertexColor(1, 0.82, 0)
                end
            end
            row:SetAlpha(info.untracked and 0.6 or 1)
            row.title:ClearAllPoints()
            row.title:SetPoint("TOPLEFT", row, "TOPLEFT", textX, 0)
            row.title:SetWidth(textW)
            row.title:SetText(info.name or "")
            row.title:SetTextColor(info.color[1], info.color[2], info.color[3])
            local height = math.max(14, row.title:GetStringHeight() or 14)
            row.sub:SetWidth(textW)
            if row.sub.SetMaxLines then row.sub:SetMaxLines(info.short and 2 or 0) end
            if info.sub then
                row.sub:SetText(info.sub)
                row.sub:Show()
                height = height + 3 + math.max(10, row.sub:GetStringHeight() or 10)
            else
                row.sub:SetText("")
                row.sub:Hide()
            end
            local lines = 0
            if info.chain and info.chainOpen then


                row.step:Hide()








                local entries = ChainSteps(info)
                local _, allOpen = ChainsOpen()
                local foldable = f.dungeon ~= nil and (f.dungeon == FDJ.TIER05_PAGE or f.dungeon == "Onyxia Attunement")
                local whole = (not foldable) or allOpen[info.quest.id] == true
                local first, last
                for k, entry in ipairs(entries) do
                    if entry.state == "log" or entry.state == "ready" or entry.state == "next" then
                        first = first or k
                        last = k
                    end
                end
                local after = last and (#entries - last) or 0
                local more = row.chainMore
                local withMore = foldable and after > 0
                if withMore and not more then





                    more = CreateFrame("Button", nil, row)
                    row.chainMore = more
                    more:RegisterForClicks("LeftButtonUp")
                    more:RegisterForDrag("LeftButton")
                    more:SetHeight(16)
                    more.icon = more:CreateTexture(nil, "OVERLAY")
                    more.icon:SetSize(12, 12)
                    more.icon:SetPoint("LEFT", more, "LEFT", 1, 0)
                    more.text = more:CreateFontString(nil, "OVERLAY", "ForeverDJ_GameFontNormalSmall")
                    more.text:SetPoint("LEFT", more.icon, "RIGHT", 5, 0)
                    more.text:SetJustifyH("LEFT")
                    more:SetHighlightTexture("Interface\\Buttons\\WHITE8X8", "ADD")
                    local hl = more:GetHighlightTexture()
                    if hl then hl:SetVertexColor(1, 1, 1, 0.06) end
                    more:SetScript("OnClick", function(self)
                        if JustDragged() then return end
                        local id = self.fdjQuestID
                        if not id then return end
                        local _, open = ChainsOpen()
                        open[id] = (not open[id]) or nil
                        if Refresh then Refresh() end
                    end)
                    more:SetScript("OnDragStart", MoveStart)
                    more:SetScript("OnDragStop", MoveStop)
                end
                if more and not withMore then more:Hide() end
                for k, entry in ipairs(entries) do
                    if whole or (first and k >= first and k <= last
                        and (entry.state == "log" or entry.state == "ready" or entry.state == "next")) then
                        lines = lines + 1
                        local line = row.chainLines[lines]
                        if not line then
                            line = MakeChainLine(row)
                            row.chainLines[lines] = line
                        end
                        line:ClearAllPoints()
                        line:SetPoint("TOPLEFT", row, "TOPLEFT", textX, -(height + 3))
                        height = height + 3 + SetChainLine(line, entry, textW)
                    end
                    if withMore and k == last then
                        more.fdjQuestID = info.quest.id
                        more.icon:SetTexture(whole and "Interface\\Buttons\\UI-MinusButton-Up" or "Interface\\Buttons\\UI-PlusButton-Up")
                        more.text:SetText(whole and T("TRACK_STEPS_HIDE") or T("TRACK_STEPS_MORE", after))
                        more.text:SetTextColor(0.55, 0.55, 0.55)
                        more:ClearAllPoints()
                        more:SetPoint("TOPLEFT", row, "TOPLEFT", textX - 2, -(height + 3))
                        more:SetWidth(textW + 2)
                        more:Show()
                        height = height + 3 + 16
                    end
                end
            elseif info.stepText then
                if row.chainMore then row.chainMore:Hide() end
                local step = row.step
                step.text:SetWidth(textW)
                step.text:SetText(info.stepText)
                local stepHeight = math.max(12, step.text:GetStringHeight() or 12)
                step:ClearAllPoints()
                step:SetPoint("TOPLEFT", row, "TOPLEFT", textX, -(height + 3))
                step:SetSize(textW, stepHeight)
                step:Show()
                height = height + 3 + stepHeight


                if info.stepTurnIn and FDJ.CreateTurnInButton then
                    if not step.mark then
                        step.mark = FDJ.CreateTurnInButton(step, 16)
                        step.mark:SetFrameLevel(step:GetFrameLevel() + 3)
                        step.measure = step:CreateFontString(nil, "OVERLAY", "ForeverDJ_GameFontHighlightSmall")
                        step.measure:Hide()
                    end
                    step.measure:SetText(info.stepLabel or info.stepName or "")
                    local nameW = step.measure:GetStringWidth() or 0
                    local size = FDJ.StepMarkSize()
                    FDJ.ResizeTurnInButton(step.mark, size)
                    step.mark:ClearAllPoints()
                    step.mark:SetPoint("LEFT", step, "TOPLEFT", math.min(nameW + 4, math.max(0, textW - size)), -6)
                    FDJ.SetTurnInButton(step.mark, info.stepTurnIn, info.stepName)
                elseif step.mark then
                    FDJ.SetTurnInButton(step.mark, nil)
                end
            else
                row.step:Hide()
                if row.chainMore then row.chainMore:Hide() end
            end
            for k = lines + 1, #row.chainLines do
                row.chainLines[k].entry = nil
                row.chainLines[k]:Hide()
            end
            row:SetHeight(height)
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", f, "TOPLEFT", SIDE, -y)




            local now = f.fdjDocked and FDJ.TrackerRowIsNow and FDJ.TrackerRowIsNow(name, info) or false
            if now and not row.fdjNowGlow then
                row.fdjNowGlow = row:CreateTexture(nil, "BACKGROUND")
                row.fdjNowGlow:SetPoint("TOPLEFT", row, "TOPLEFT", -4, 3)
                row.fdjNowGlow:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", 4, -3)
                row.fdjNowGlow:SetTexture(WHITE)
                row.fdjNowGlow:SetVertexColor(1, 0.82, 0, 0.14)
            end
            if row.fdjNowGlow then row.fdjNowGlow:SetShown(now) end
            local cut = false
            if f.fdjDocked and not collapsed then
                dock.index = dock.index + 1
                if now and not dock.now then dock.now = dock.index end
                if dock.index <= (f.fdjScroll or 0) then
                    cut = true
                elseif dock.more or (y > ROWS_TOP and y + height + BOTTOM_PAD > FDJ.TRACKER_DOCK_MAX_H) then
                    cut, dock.more = true, true
                end
            end
            row:SetShown(not collapsed and not cut)
            if not cut then y = y + height + ROW_GAP end
        end
        if not barPlaced then
            y = FDJ.TrackerUntrackedBar(f, y, #hiddenOrder, untrackedOpen, collapsed)
        end
        if not doneBarPlaced then
            y = FDJ.TrackerUntrackedBar(f, y, #doneOrder, doneOpen, collapsed, true)
        end
        if FDJ.RouteTestTrackerRows then
            local okTest, testY = pcall(FDJ.RouteTestTrackerRows, f, name, y, collapsed, WIDTH - SIDE * 2, SIDE, ROW_GAP)
            if okTest and tonumber(testY) then y = testY end
        end
        done = doneAll





        do
            local allDone = routed and not collapsed and #quests > 0 and #order == 0
            if FDJ.TrackerAllDone then y = FDJ.TrackerAllDone(f, allDone, y) or y end
        end
        for i = #order + 1, #f.rows do
            f.rows[i].info = nil
            f.rows[i]:Hide()
        end
        f.fdjDockRows, f.fdjNowIndex = dock.index, dock.now
        if f.fdjDocked or f.dockUp then
            if not f.dockUp and FDJ.TrackerDockArrows then FDJ.TrackerDockArrows(f) end
            if not f.dockUp then


                f.dockUp = f:CreateTexture(nil, "OVERLAY")
                f.dockUp:SetSize(14, 14)
                f.dockUp:SetPoint("BOTTOM", f, "BOTTOM", -9, 1)
                f.dockUp:SetTexture("Interface\\ChatFrame\\UI-ChatIcon-ScrollUp-Up")
                f.dockDown = f:CreateTexture(nil, "OVERLAY")
                f.dockDown:SetSize(14, 14)
                f.dockDown:SetPoint("BOTTOM", f, "BOTTOM", 9, 1)
                f.dockDown:SetTexture("Interface\\ChatFrame\\UI-ChatIcon-ScrollDown-Up")
            end
            f.dockUp:SetShown(f.fdjDocked == true and not collapsed and (f.fdjScroll or 0) > 0)
            f.dockDown:SetShown(f.fdjDocked == true and not collapsed and dock.more == true)
        end

        over.count:SetText(done .. "/" .. #quests)


        local height
        if not collapsed then
            height = math.max(COLLAPSED_H, y - ROW_GAP + BOTTOM_PAD)
        elseif f.art then
            height = FOLDED_H
        else
            height = COLLAPSED_H
        end
        f:SetHeight(height)
        f.grip:SetShown(not collapsed)
        FitArt(f, height, collapsed)
        f.fdjOwnH, f.fdjShut = height, collapsed
        FDJ.TrackerStack(f)
    end


    function FDJ.TrackerStack(f)
        local top = f.fdjTop or f
        local wings = top.fdjWings
        if not wings or #wings == 0 or not top.fdjOwnH or top.fdjDocked then return end
        local y = top.fdjShut and TITLE_H + 1 or top.fdjOwnH - 5
        local last
        for _, wing in ipairs(wings) do
            if FDJ.TrackerInWindow(wing) and wing.dungeon and wing.fdjOwnH then
                local h = wing.fdjShut and TITLE_H + 2 or wing.fdjOwnH - 5
                wing:SetHeight(h)
                wing.grip:Hide()
                wing:SetScale(top:GetScale() or 1)
                wing:ClearAllPoints()
                wing:SetPoint("TOPLEFT", top, "TOPLEFT", 0, -y)
                y = y + h - (wing.fdjShut and 2 or 0)
                last = wing
            end
        end
        if not last then return end
        y = y + (last.fdjShut and 2 or 0) + 6
        top:SetHeight(y)
        top.grip:Show()
        FitArt(top, y, false)
    end




    function FDJ.TrackerUntrackedBar(f, y, count, open, collapsed, done)





        local bar
        if done then bar = f.completedBar else bar = f.untrackedBar end
        if count == 0 or collapsed then
            if bar then bar:Hide() end
            return y
        end
        if not bar then
            bar = CreateFrame("Button", nil, f)
            bar.fdjDone = done and true or nil
            if done then f.completedBar = bar else f.untrackedBar = bar end
            bar:SetHeight(16)
            bar:RegisterForClicks("LeftButtonUp")
            bar:RegisterForDrag("LeftButton")
            bar:SetScript("OnDragStart", MoveStart)
            bar:SetScript("OnDragStop", MoveStop)
            bar.sign = bar:CreateTexture(nil, "ARTWORK")
            bar.sign:SetSize(14, 14)
            bar.sign:SetPoint("LEFT", bar, "LEFT", 1, 0)
            bar.text = bar:CreateFontString(nil, "OVERLAY", "ForeverDJ_GameFontDisableSmall")
            bar.text:SetPoint("LEFT", bar.sign, "RIGHT", 4, 0)
            bar.text:SetJustifyH("LEFT")
            local lit = bar:CreateTexture(nil, "HIGHLIGHT")
            lit:SetTexture("Interface\\Buttons\\UI-PlusButton-Hilight")
            lit:SetBlendMode("ADD")
            lit:SetAllPoints(bar.sign)
            bar:SetScript("OnClick", function(self)
                if JustDragged() then return end
                local name = self:GetParent() and self:GetParent().dungeon
                if not name then return end
                local list = FDJ.TrackerUntrackedOpen()
                if self.fdjDone then name = name .. "|done" end
                list[name] = (not list[name]) or nil
                if FDJ.RefreshQuestTracker then FDJ.RefreshQuestTracker() end
            end)
        end
        bar.sign:SetTexture(open and "Interface\\Buttons\\UI-MinusButton-Up" or "Interface\\Buttons\\UI-PlusButton-Up")
        bar.text:SetText(T(done and "TRACK_COMPLETED" or "TRACK_UNTRACKED"))
        bar:ClearAllPoints()
        bar:SetPoint("TOPLEFT", f, "TOPLEFT", SIDE, -y)
        bar:SetWidth(WIDTH - SIDE * 2)
        bar:Show()
        return y + 16 + ROW_GAP
    end

















    FDJ.ChainHoldTurnIn = function(steps, i)
        local ready = steps[i]
        local who = ready and ready.details and ready.details.turnin
        if type(who) ~= "string" or who == "" then return nil end
        local function YardsTo(spot)
            if not (FDJ.YardsToSpot and type(spot) == "table") then return nil end
            local ok, yards = pcall(FDJ.YardsToSpot, spot)
            return ok and tonumber(yards) or nil
        end
        local near = YardsTo(ready.turnin)
        if near and near <= 400 then return nil end
        local best, bestYards
        for k = i + 1, #steps do
            local e = steps[k]
            if e.state == "log" and e.goTo and e.details and e.details.turnin == who then
                local yards = YardsTo(e.turnin)
                if not best or (yards and (not bestYards or yards < bestYards)) then best, bestYards = e, yards end
            end
        end
        return best
    end
    local followed = {}
    local function ArrowChains()
        local db = CharDB()
        if type(db.arrowChains) ~= "table" then db.arrowChains = {} end
        return db.arrowChains
    end
    local function FollowChains()
        if not FDJ.FollowWaypoint then return end
        local level = PlayerLevel()
        local now = {}
        local names = {}
        for _, name in ipairs(ShownTracked()) do names[#names + 1] = name end
        for name, on in pairs(ArrowChains()) do
            if on and FDJ.DB and FDJ.DB[name] and not IsTracked(name) then names[#names + 1] = name end
        end
        for _, name in ipairs(names) do
            local dungeon = FDJ.DB[name]


            local noArrow = dungeon and (dungeon.noArrow == true or (type(dungeon.noArrow) == "table" and dungeon.noArrow[Faction()] == true))
            if dungeon and dungeon.questChainPage and not noArrow and not Locked(name) then
                now[name] = true


                local spot, title, turnIn, goTo
                for _, quest in ipairs(QuestsOf(name)) do
                    local info = RowInfo(quest, level)
                    if info.state == "ready" or info.state == "log" then
                        spot, title, turnIn, goTo = info.turnin, info.name, not info.goTo, info.goTo
                    elseif info.state == "todo" then
                        local pending = false
                        local steps = ChainSteps(info)
                        for i, entry in ipairs(steps) do
                            if entry.state == "next" then
                                pending, spot, title, goTo = true, entry.start, (entry.arrowName or entry.name), entry.goTo
                                break
                            elseif entry.state == "log" or entry.state == "ready" then
                                if entry.state == "ready" then entry = FDJ.ChainHoldTurnIn(steps, i) or entry end
                                pending, spot, title, turnIn, goTo = true, entry.turnin, (entry.arrowName or entry.name), not entry.goTo, entry.goTo
                                break
                            end
                        end
                        if not pending then spot, title = info.start, info.name end
                    end
                    if spot then break end
                end
                FDJ.FollowWaypoint(name, spot, title, turnIn, nil, goTo and true or nil)
            end
        end


        local group = FDJ.RouteGroupNames and FDJ.RouteGroupNames() or {}
        if #group >= 2 and FDJ.FollowRouteGroup then
            FDJ.FollowRouteGroup(group, now)
            local inGroup = {}
            for _, name in ipairs(group) do inGroup[name] = true end
            for _, name in ipairs(ShownTracked()) do
                local dungeon = FDJ.DB[name]
                if dungeon and not dungeon.questChainPage and not inGroup[name] and FDJ.RouteNotReady then FDJ.RouteNotReady(name) end
            end
        end
        for _, name in ipairs(#group >= 2 and {} or ShownTracked()) do
            local dungeon = FDJ.DB[name]
            if dungeon and not dungeon.questChainPage and RouteOn(name) and not Locked(name)
                and FDJ.RouteTestOwns and FDJ.RouteTestOwns(name) then



                FDJ.FollowWaypoint(name, nil)
            elseif dungeon and not dungeon.questChainPage and RouteOn(name) and not Locked(name) then
                now[name] = true
                local plan = RoutePlan(name)
                local stop = plan[1]



                if FDJ.RouteNowFrom then FDJ.RouteNowFrom(name, plan, stop) end
                if stop and FDJ.WayWarm then pcall(FDJ.WayWarm, plan) end
                if stop and stop.entrance and FDJ.RouteReady and not FDJ.RouteReady(name) then
                    FDJ.FollowWaypoint(name, nil)
                elseif stop and FDJ.RouteGoalHere and FDJ.RouteGoalHere(stop) then




                    if FDJ.RouteNotReady then FDJ.RouteNotReady(name) end
                    FDJ.FollowWaypoint(name, stop.spot, FDJ.RouteStopSummary(plan, stop) or stop.title, stop.turnIn, FDJ.RouteGoalLines(plan, stop), (type(stop.id) == "string" and (stop.id:find("^goto:") ~= nil or stop.id:find("^fp:") ~= nil)) or stop.spot.questNamed == true, stop.skipQuest, FDJ.RouteOnWayLines(name, stop))
                elseif stop then
                    if not stop.entrance and FDJ.RouteNotReady then FDJ.RouteNotReady(name) end
                    FDJ.FollowWaypoint(name, stop.spot, FDJ.RouteStopSummary(plan, stop) or stop.title, stop.turnIn, nil, (type(stop.id) == "string" and (stop.id:find("^goto:") ~= nil or stop.id:find("^fp:") ~= nil)) or stop.spot.questNamed == true, stop.skipQuest, FDJ.RouteOnWayLines(name, stop))
                else
                    if FDJ.RouteNotReady then FDJ.RouteNotReady(name, true) end
                    FDJ.FollowWaypoint(name, nil)
                end
            elseif dungeon and FDJ.RouteNotReady then
                FDJ.RouteNotReady(name)
            end
        end
        for name in pairs(followed) do
            if not now[name] then FDJ.FollowWaypoint(name, nil) end
        end
        followed = now
    end
    FDJ.FollowRoutes = FollowChains









    function FDJ.RouteGoalHere(stop)
        if type(stop) ~= "table" or type(stop.id) ~= "string" or not stop.id:find("^goto:") then return false end
        if stop.exact then return false end
        if type(stop.spot) == "table" and stop.spot.exact then return false end
        local spot = stop.spot
        if type(spot) ~= "table" or spot.targetName or not spot.mapID then return false end



        if type(UnitOnTaxi) == "function" then
            local okTaxi, onTaxi = pcall(UnitOnTaxi, "player")
            if okTaxi and not (type(issecretvalue) == "function" and issecretvalue(onTaxi)) and (onTaxi == true or onTaxi == 1) then return false end
        end
        FDJ.routeGoalsHere = FDJ.routeGoalsHere or {}
        local here = FDJ.routeGoalsHere





        do
            local m, x, y = tonumber(spot.mapID), tonumber(spot.x), tonumber(spot.y)
            local inCave = false
            for _, place in ipairs(FDJ.ARROW_WALLED or {}) do
                if type(place) == "table" and place.cave and place.mapID == m and type(place.boxes) == "table" and x and y then
                    for _, b in ipairs(place.boxes) do
                        if x >= b[1] and x <= b[3] and y >= b[2] and y <= b[4] then inCave = true end
                    end
                end
            end
            if inCave then
                local okIn, indoors = pcall(IsIndoors)
                if not (okIn and (indoors == true or indoors == 1)) then
                    here[stop.id] = nil
                    if FDJ.routeGoalMobAt then FDJ.routeGoalMobAt[stop.id] = nil end
                    return false
                end
            end
        end






        local qid = tonumber(stop.id:match("^goto:(%d+)"))
        if qid and C_QuestLog and type(C_QuestLog.GetQuestObjectives) == "function" then
            local okObj, objectives = pcall(C_QuestLog.GetQuestObjectives, qid)
            if okObj and type(objectives) == "table" then
                local open, explore = 0, true
                for _, o in ipairs(objectives) do
                    if type(o) == "table" and not o.finished then
                        open = open + 1
                        if o.type ~= "event" then explore = false end
                    end
                end
                if open > 0 and explore then
                    here[stop.id] = nil
                    return false
                end
            end
        end



        if qid and FDJ.RouteGoalMob then
            local objective = tonumber(stop.id:match("^goto:%d+:o(%d+)$"))
            local dropItem = tonumber(stop.id:match("^goto:%d+:(%d+)$"))
            local okM, mob = pcall(FDJ.RouteGoalMob, qid, objective, dropItem)
            FDJ.routeGoalMobAt = FDJ.routeGoalMobAt or {}
            local px, py, pc
            if type(UnitPosition) == "function" then
                local okP, x, y, _, c = pcall(UnitPosition, "player")
                if okP and type(x) == "number" and type(y) == "number" and not (type(issecretvalue) == "function" and issecretvalue(x)) then px, py, pc = x, y, c end
            end
            if okM and mob then
                if px then FDJ.routeGoalMobAt[stop.id] = { px, py, pc } end
                here[stop.id] = true
                return true
            end
            local was = FDJ.routeGoalMobAt[stop.id]
            if was and px and was[3] == pc and math.sqrt((px - was[1]) ^ 2 + (py - was[2]) ^ 2) <= 80 then
                here[stop.id] = true
                return true
            end
            FDJ.routeGoalMobAt[stop.id] = nil
        end






        if tonumber(spot.goalAt) then
            local yardsAt = FDJ.YardsToSpot and FDJ.YardsToSpot(spot)
            local was = here[stop.id] == true
            local on = yardsAt ~= nil and yardsAt <= tonumber(spot.goalAt) + (was and 15 or 0)
            if on and spot.goalIndoors and not was then
                local okIn, indoors = pcall(IsIndoors)
                if not (okIn and indoors == true) then on = false end
            end
            here[stop.id] = on or nil
            return on
        end
        local areas = {}
        if type(ForeverDungeonJournalDB) == "table" then
            if type(ForeverDungeonJournalDB.goalAreas) ~= "table" then ForeverDungeonJournalDB.goalAreas = {} end
            areas = ForeverDungeonJournalDB.goalAreas
        end
        local key = string.format("%s|%.3f|%.3f", tostring(spot.mapID), tonumber(spot.x) or 0, tonumber(spot.y) or 0)
        local yards = FDJ.YardsToSpot and FDJ.YardsToSpot(spot)
        local sub = type(GetSubZoneText) == "function" and GetSubZoneText() or ""
        if type(sub) ~= "string" then sub = "" end
        local locale = type(GetLocale) == "function" and GetLocale() or ""


        local reach = tonumber(spot.goalNear)
        if yards and yards <= (reach or 100) and sub ~= "" then areas[key] = { sub = sub, locale = locale } end
        local learned = areas[key]
        local inArea = sub ~= "" and type(learned) == "table" and learned.sub == sub and learned.locale == locale
        if reach then inArea = inArea and yards ~= nil and yards <= reach + 150 end







        local killPlace = not (spot.pickUp or spot.talkTo)
        if killPlace and not reach then inArea = false end







        local leave = killPlace and (reach or 80) + 40 or (reach and reach + 110 or 400)


        if tonumber(spot.goalKeep) and not (reach and reach > tonumber(spot.goalKeep)) then leave = tonumber(spot.goalKeep) end
        if (yards and yards <= (reach or (killPlace and 80 or 250))) or inArea or (here[stop.id] and yards and yards <= leave) then
            here[stop.id] = true

            if stop.key then
                local db = CharDB()
                db.routeGoalStarted = type(db.routeGoalStarted) == "table" and db.routeGoalStarted or {}
                db.routeGoalStarted[stop.key] = (type(time) == "function" and time()) or 0
            end
            return true
        end
        here[stop.id] = nil
        return false
    end

























    function FDJ.RouteHereAtDoor(name, entrance)
        if type(IsInInstance) == "function" then
            local ok, inside = pcall(IsInInstance)
            if ok and not (type(issecretvalue) == "function" and issecretvalue(inside)) and (inside == true or inside == 1) then
                local okD, here = pcall(function() return FDJ.CurrentDungeon and FDJ.CurrentDungeon() end)
                return okD and here == name
            end
        end
        local site = FDJ.ROUTE_ON_WAY and FDJ.ROUTE_ON_WAY[name] and FDJ.ROUTE_ON_WAY[name].at
        if type(site) == "table" and C_Map and type(C_Map.GetPlayerMapPosition) == "function" then
            local ok, pos = pcall(C_Map.GetPlayerMapPosition, site.mapID, "player")
            local x, y
            if ok and type(pos) == "table" then
                if type(pos.GetXY) == "function" then x, y = pos:GetXY() else x, y = pos.x, pos.y end
            end
            x, y = tonumber(x), tonumber(y)
            if x and y and x >= site.x0 and x <= site.x1 and y >= site.y0 and y <= site.y1 then return true end
        end
        if type(entrance) ~= "table" or not FDJ.WayCost then return false end
        local ok, cost = pcall(FDJ.WayCost, nil, entrance)
        return ok and type(cost) == "number" and cost <= 400
    end


    function FDJ.RouteByTheDoor(name, spot, entrance)
        if type(spot) ~= "table" then return false end
        local site = FDJ.ROUTE_ON_WAY and FDJ.ROUTE_ON_WAY[name] and FDJ.ROUTE_ON_WAY[name].at
        local x, y = tonumber(spot.x), tonumber(spot.y)
        if type(site) == "table" and x and y and tonumber(spot.mapID) == tonumber(site.mapID)
            and x >= site.x0 and x <= site.x1 and y >= site.y0 and y <= site.y1 then return true end
        if type(entrance) ~= "table" or not FDJ.WayCost then return false end
        local ok, cost = pcall(FDJ.WayCost, spot, entrance)
        return ok and type(cost) == "number" and cost <= 400
    end
    function FDJ.RouteOnWayLines(name, stop)
        local list = FDJ.ROUTE_ON_WAY and FDJ.ROUTE_ON_WAY[name]
        if type(list) ~= "table" then return nil end
        local own = type(stop) == "table" and type(stop.id) == "string" and tonumber(stop.id:match(":(%d+)")) or nil








        local at = list.at
        if type(at) ~= "table" or type(at.quests) ~= "table" or not (own and at.quests[own]) then return nil end
        local spot = stop.spot
        local sx, sy = type(spot) == "table" and tonumber(spot.x), type(spot) == "table" and tonumber(spot.y)
        if not (sx and sy and tonumber(spot.mapID) == tonumber(at.mapID)
            and sx >= at.x0 and sx <= at.x1 and sy >= at.y0 and sy <= at.y1) then
            return nil
        end
        local lines, seen = {}, {}
        local inside = true
        for _, entry in ipairs(list) do
            local id = type(entry) == "table" and tonumber(entry.quest) or nil
            if id and id ~= own and not seen[id] and InLog(id) and not (FDJ.IsQuestFinished and FDJ.IsQuestFinished(id)) then
                seen[id] = true
                for _, line in ipairs(ObjectiveText(id)) do

                    if line:find("^|cffe8e8e8") then
                        lines[#lines + 1] = (line:gsub("^|cffe8e8e8", "|cffffffff"))
                        if not entry.inside then inside = false end
                    end
                end
            end
        end
        if #lines == 0 then return nil end
        if not FDJ.onWayStrings then
            FDJ.onWayStrings = {
                ARROW_ON_WAY = { enUS = "On your way:", deDE = "Unterwegs mitnehmen:", frFR = "En chemin :",
                    esES = "Por el camino:", itIT = "Lungo la strada:", ptBR = "No caminho:", ruRU = "По пути:",
                    koKR = "가는 길에:", zhCN = "顺路完成：", zhTW = "順路完成：" },
                ARROW_ON_WAY_LATER = { enUS = "No rush: you can finish these later.",
                    deDE = "Keine Eile: Das könnt Ihr auch später erledigen.",
                    frFR = "Rien ne presse : vous pourrez finir plus tard.",
                    esES = "Sin prisa: puedes terminarlo más tarde.",
                    itIT = "Nessuna fretta: puoi finirle più tardi.",
                    ptBR = "Sem pressa: você pode terminar depois.",
                    ruRU = "Не спешите: это можно закончить позже.",
                    koKR = "서두를 필요 없습니다. 나중에 마쳐도 됩니다.",
                    zhCN = "不着急，可以之后再完成。", zhTW = "不著急，可以之後再完成。" },




                ARROW_ON_WAY_INSIDE = { enUS = "No rush: you can finish this inside.",
                    deDE = "Keine Eile: Das könnt Ihr auch im Dungeon erledigen.",
                    frFR = "Rien ne presse : vous pourrez finir dans le donjon.",
                    esES = "Sin prisa: puedes terminarlo dentro de la mazmorra.",
                    itIT = "Nessuna fretta: puoi finirlo dentro la spedizione.",
                    ptBR = "Sem pressa: você pode terminar dentro da masmorra.",
                    ruRU = "Не спешите: это можно закончить в подземелье.",
                    koKR = "서두를 필요 없습니다. 던전 안에서 마쳐도 됩니다.",
                    zhCN = "不着急，可以在副本里完成。", zhTW = "不著急，可以在副本裡完成。" },
            }
            for key, texts in pairs(FDJ.onWayStrings) do
                texts.esMX = texts.esES
                for locale, text in pairs(texts) do
                    local t = FDJ.Locales and FDJ.Locales[locale]
                    if t and t[key] == nil then t[key] = text end
                end
            end
        end
        table.insert(lines, 1, "|cff8fd0ff" .. FDJ.L("ARROW_ON_WAY") .. "|r")
        lines[#lines + 1] = "|cffb0b0b0" .. FDJ.L(inside and "ARROW_ON_WAY_INSIDE" or "ARROW_ON_WAY_LATER") .. "|r"
        return lines
    end





    function FDJ.RouteBuyMark(id, lines)
        if not FDJ.routeBuyQuests then
            FDJ.routeBuyQuests = {}
            for _, page in pairs(FDJ.DB or {}) do
                for _, q in ipairs((type(page) == "table" and page.quests) or {}) do
                    if type(q) == "table" and q.id and (type(q.routeRunBuy) == "table" or type(q.routeBuy) == "table") then
                        FDJ.routeBuyQuests[q.id] = q.routeRunBuy or q.routeBuy
                    end
                end
            end
        end
        local d = id and FDJ.QUEST_PREREQ_DETAILS and FDJ.QUEST_PREREQ_DETAILS[id]
        local items = id and (FDJ.routeBuyQuests[id] or (type(d) == "table" and d.routeBuy))
        if type(items) ~= "table" or type(lines) ~= "table" then return lines end
        local names = {}
        for _, item in ipairs(items) do
            local nameNow
            if C_Item and type(C_Item.GetItemNameByID) == "function" then
                local okN, n = pcall(C_Item.GetItemNameByID, item[1])
                if okN and type(n) == "string" and n ~= "" then nameNow = n end
            end
            if not nameNow and type(GetItemInfo) == "function" then
                local okN, n = pcall(GetItemInfo, item[1])
                if okN and type(n) == "string" and n ~= "" then nameNow = n end
            end
            names[#names + 1] = nameNow or item[2]
        end
        for i, line in ipairs(lines) do
            if type(line) == "string" and not line:find(Hex(GREY), 1, true) and not line:find("|cffb0b0b0", 1, true) then
                for _, n in ipairs(names) do
                    if type(n) == "string" and n ~= "" and line:find(n, 1, true) then
                        local mark = " (" .. FDJ.L("ROUTE_BUY_AH") .. ")"
                        lines[i] = line:find("|r$") and (line:gsub("|r$", mark .. "|r")) or (line .. mark)
                        break
                    end
                end
            end
        end
        return lines
    end






    function FDJ.RouteStopSummary(plan, stop)
        if type(stop) ~= "table" or type(stop.id) ~= "string" or not stop.id:find("^goto:") then return nil end
        local parts, seen = {}, {}
        for _, task in ipairs(type(plan) == "table" and plan or {}) do
            local id = type(task) == "table" and type(task.id) == "string" and tonumber(task.id:match("^goto:(%d+)$") or task.id:match("^goto:(%d+):%d+$")) or nil
            if id and not seen[id] and (task == stop or (task.key ~= nil and task.key == stop.key)) then
                seen[id] = true
                if not (FDJ.IsQuestFinished and FDJ.IsQuestFinished(id)) then
                    local d = FDJ.QUEST_PREREQ_DETAILS and FDJ.QUEST_PREREQ_DETAILS[id]
                    if not (type(d) == "table" and d.doKey) then return nil end
                    parts[#parts + 1] = FDJ.L(d.doKey)
                end
            end
        end
        if #parts < 2 then return nil end
        if FDJ.L("ROUTE_DO_LOWER") == "1" then
            for i = 2, #parts do
                local a, b = parts[i]:byte(1, 2)
                if a and a >= 65 and a <= 90 then
                    parts[i] = string.char(a + 32) .. parts[i]:sub(2)
                elseif a == 208 and b and b >= 144 and b <= 159 then
                    parts[i] = string.char(208, b + 32) .. parts[i]:sub(3)
                elseif a == 208 and b and b >= 160 and b <= 175 then
                    parts[i] = string.char(209, b - 32) .. parts[i]:sub(3)
                end
            end
        end
        local last = table.remove(parts)



        return "|cffff4040" .. FDJ.L("ROUTE_DO_AND", table.concat(parts, ", "), last) .. "|r"
    end














    function FDJ.RouteGoalMob(questID, objective, dropItem)
        if type(questID) ~= "number" then return false end
        local kills = {}

        local drops
        if dropItem and FDJ.RouteDropWanted and FDJ.RouteDropMobs then
            for _, id in ipairs(FDJ.RouteDropWanted(questID, dropItem)) do
                for npc in pairs(FDJ.RouteDropMobs(id) or {}) do
                    drops = drops or {}
                    drops[npc] = true
                end
            end
        end
        if objective then
            local get = C_QuestLog and C_QuestLog.GetQuestObjectives
            local ok, list = pcall(get or error, questID)
            local o = ok and type(list) == "table" and list[objective] or nil
            if type(o) == "table" and o.type == "monster" and not o.finished and type(o.text) == "string" then
                for _, n in ipairs(FDJ.RouteKillNames(questID)) do
                    if o.text:find(n, 1, true) then kills[n] = true end
                end
            end
            if next(kills) == nil then return false end
        else
            for _, n in ipairs(FDJ.RouteKillNames(questID)) do kills[n] = true end
        end
        local title
        if not objective and C_QuestLog and type(C_QuestLog.GetTitleForQuestID) == "function" then
            local okT, t = pcall(C_QuestLog.GetTitleForQuestID, questID)
            if okT and type(t) == "string" and t ~= "" and not (type(issecretvalue) == "function" and issecretvalue(t)) then title = t end
        end
        local now = (GetTime and GetTime()) or 0
        FDJ.routeMobSeen = FDJ.routeMobSeen or {}
        local seen = FDJ.routeMobSeen
        local function Plain(v) return not (type(issecretvalue) == "function" and issecretvalue(v)) end
        local function Related(token)
            if type(token) ~= "string" or type(UnitExists) ~= "function" then return false end
            local okE, exists = pcall(UnitExists, token)
            if not okE or exists ~= true then return false end
            if type(UnitIsDead) == "function" then
                local okD, dead = pcall(UnitIsDead, token)
                if okD and Plain(dead) and dead == true then return false end
            end
            if type(UnitCanAttack) == "function" then
                local okA, can = pcall(UnitCanAttack, "player", token)
                if okA and Plain(can) and can ~= true then return false end
            end
            local okN, name = pcall(UnitName, token)
            if okN and type(name) == "string" and Plain(name) and kills[name] then return true end


            if drops and type(UnitGUID) == "function" then
                local okD, g = pcall(UnitGUID, token)
                local npc = okD and type(g) == "string" and Plain(g) and tonumber(g:match("^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)")) or nil
                if npc and drops[npc] then
                    if okN and type(name) == "string" and Plain(name) and name ~= "" and type(ForeverDungeonJournalDB) == "table" then
                        if type(ForeverDungeonJournalDB.dropMobNames) ~= "table" then ForeverDungeonJournalDB.dropMobNames = {} end
                        ForeverDungeonJournalDB.dropMobNames[npc] = name
                    end
                    return true
                end
            end
            if not title then return false end
            local okG, guid = pcall(UnitGUID, token)
            local key = okG and type(guid) == "string" and Plain(guid) and (guid .. "|" .. questID) or nil
            local hit = key and seen[key]
            if hit and now - hit.at < 5 then return hit.yes end
            local yes = false
            if C_QuestLog and type(C_QuestLog.UnitIsRelatedToActiveQuest) == "function" then
                local okR, related = pcall(C_QuestLog.UnitIsRelatedToActiveQuest, token)
                if okR and Plain(related) and related == false then
                    if key then seen[key] = { yes = false, at = now } end
                    return false
                end
            end
            if C_TooltipInfo and type(C_TooltipInfo.GetUnit) == "function" then
                local okI, data = pcall(C_TooltipInfo.GetUnit, token)
                for _, line in ipairs(okI and type(data) == "table" and type(data.lines) == "table" and data.lines or {}) do
                    local text = type(line) == "table" and line.leftText
                    if type(text) == "string" and Plain(text) and text == title then yes = true break end
                    if type(line) == "table" and line.id == questID and Plain(line.id) then yes = true break end
                end
            end
            if key then seen[key] = { yes = yes, at = now } end
            return yes
        end
        for _, token in ipairs({ "target", "mouseover" }) do
            local ok, yes = pcall(Related, token)
            if ok and yes then return true end
        end
        if C_NamePlate and type(C_NamePlate.GetNamePlates) == "function" then
            local okP, plates = pcall(C_NamePlate.GetNamePlates)
            for _, plate in ipairs(okP and type(plates) == "table" and plates or {}) do
                local token = plate and (plate.namePlateUnitToken or (plate.UnitFrame and plate.UnitFrame.unit))
                local ok, yes = pcall(Related, token)
                if ok and yes then return true end
            end
        end
        return false
    end
    function FDJ.RouteKillNames(questID)
        local out = {}
        local get = C_QuestLog and C_QuestLog.GetQuestObjectives
        if type(get) ~= "function" or type(questID) ~= "number" then return out end
        local ok, objectives = pcall(get, questID)
        if not ok or type(objectives) ~= "table" then return out end
        local pattern
        if type(QUEST_MONSTERS_KILLED) == "string" and QUEST_MONSTERS_KILLED ~= "" then
            pattern = QUEST_MONSTERS_KILLED:gsub("%%%d%$s", "\001"):gsub("%%%d%$d", "\002"):gsub("%%s", "\001"):gsub("%%d", "\002")
            pattern = pattern:gsub("[%^%$%(%)%.%[%]%*%+%-%?]", "%%%0")
            pattern = "^" .. pattern:gsub("\001", "(.-)"):gsub("\002", "%%d+") .. "$"
        end
        for _, o in ipairs(objectives) do
            if type(o) == "table" and o.type == "monster" and not o.finished and type(o.text) == "string" then
                local name = (pattern and o.text:match(pattern)) or o.text:match("^(.-) slain: %d+/%d+$") or o.text:match("^%d+/%d+ (.-) slain$")
                if type(name) == "string" and name ~= "" then out[#out + 1] = name end
            end
        end
        return out
    end
    function FDJ.RouteGoalLines(plan, stop)
        local lines, seen = {}, {}
        local ownAt = 1
        local kill, loot = false, false
        if type(stop) == "table" and type(stop.id) == "string" and stop.id:find("^goto:%d+:o?%d+$") then lines.detail = true end





        if lines.detail and type(stop.id) == "string" and C_QuestLog and type(C_QuestLog.GetQuestObjectives) == "function" then
            local q, o = stop.id:match("^goto:(%d+):o(%d+)$")
            local okK, objs = pcall(C_QuestLog.GetQuestObjectives, tonumber(q or 0))
            local obj = q and okK and type(objs) == "table" and objs[tonumber(o)] or nil
            if type(obj) == "table" and obj.type == "monster" then lines.detail = nil end
        end



        if type(stop) == "table" and type(stop.spot) == "table" and stop.spot.detailUnder then lines.detail = true end
        for _, task in ipairs(type(plan) == "table" and plan or {}) do
            local id = type(task) == "table" and type(task.id) == "string" and tonumber(task.id:match("^goto:(%d+)$") or task.id:match("^goto:(%d+):o?%d+$")) or nil
            if id and not seen[id] and (task == stop or (task.key ~= nil and task.key == stop.key)) then
                seen[id] = true

                lines.questIDs = lines.questIDs or {}
                lines.questIDs[#lines.questIDs + 1] = id



                local own = type(task.spot) == "table" and task.spot.goalLineKey
                if own and not (FDJ.IsQuestFinished and FDJ.IsQuestFinished(id)) then

                    table.insert(lines, ownAt, "|cffffffff" .. FDJ.L(own) .. "|r")
                    ownAt = ownAt + 1
                    if task.spot.goalNoteKey then
                        table.insert(lines, ownAt, "|cff8fd0ff" .. FDJ.L(task.spot.goalNoteKey) .. "|r")
                        ownAt = ownAt + 1
                    end
                else





                local all = FDJ.RouteBuyMark(id, ObjectiveText(id, nil, nil, true))
                local only = type(task.spot) == "table" and tonumber(task.spot.goalItem) or nil
                if only then
                    local name
                    if C_Item and type(C_Item.GetItemNameByID) == "function" then
                        local okN, n = pcall(C_Item.GetItemNameByID, only)
                        if okN and type(n) == "string" and n ~= "" then name = n end
                    end
                    name = name or task.spot.goalItemName
                    local mine = {}
                    for _, line in ipairs(type(name) == "string" and all or {}) do
                        if line:find(name, 1, true) then mine[#mine + 1] = line end
                    end
                    if #mine > 0 then all = mine end
                end
                for _, line in ipairs(all) do
                    line = line:gsub("^" .. Hex(GREY), "|cffb0b0b0"):gsub("^|cffe8e8e8", "|cffffffff")
                    lines[#lines + 1] = line
                end
                end


                if not (FDJ.IsQuestFinished and FDJ.IsQuestFinished(id)) then
                    if type(task.spot) == "table" and task.spot.pickUp then loot = true
                    elseif type(task.spot) == "table" and task.spot.talkTo then lines.talkOnly = true
                    else kill = true end
                end



                if not (FDJ.IsQuestFinished and FDJ.IsQuestFinished(id)) and FDJ.RouteKillNames
                    and not (type(task.spot) == "table" and (task.spot.pickUp or task.spot.talkTo)) then
                    for _, mob in ipairs(FDJ.RouteKillNames(id)) do
                        lines.killNames = lines.killNames or {}
                        local dup = false
                        for _, have in ipairs(lines.killNames) do if have == mob then dup = true end end
                        if not dup then lines.killNames[#lines.killNames + 1] = mob end
                    end
                end
            end
        end
        lines.pickUpOnly = (loot and not kill) or nil
        if kill or loot then lines.talkOnly = nil end











        if type(stop) == "table" and type(stop.id) == "string" and stop.id:find(":accept$") and #lines > 0 then lines.detail = true end
        do
            local farm
            for _, task in ipairs(type(plan) == "table" and plan or {}) do
                if type(task) == "table" and type(task.id) == "string" and task.id:find("^goto:%d+:drop$")
                    and type(task.spot) == "table" and type(task.spot.goalDrop) == "table"
                    and (task == stop or (task.key ~= nil and type(stop) == "table" and task.key == stop.key)) then farm = task break end
            end
            if not farm and type(stop) == "table" and type(stop.id) == "string" and stop.id:find("^goto:%d+:drop$")
                and type(stop.spot) == "table" and type(stop.spot.goalDrop) == "table" then farm = stop end
            local g = farm and farm.spot.goalDrop
            local item = g and type(g.item) == "table" and tonumber(g.item[1]) or nil
            local have = 0
            if item and C_Item and type(C_Item.GetItemCount) == "function" then
                local okC, n = pcall(C_Item.GetItemCount, item)
                have = okC and type(n) == "number" and n or 0
            elseif item and type(GetItemCount) == "function" then
                local okC, n = pcall(GetItemCount, item)
                have = okC and type(n) == "number" and n or 0
            end
            if item and have < 1 then
                local itemName
                if C_Item and type(C_Item.GetItemNameByID) == "function" then
                    local okN, n = pcall(C_Item.GetItemNameByID, item)
                    if okN and type(n) == "string" and n ~= "" and not (type(issecretvalue) == "function" and issecretvalue(n)) then itemName = n end
                end
                itemName = itemName or (FDJ.LocalizeFreeText and FDJ.LocalizeFreeText(g.item[2])) or g.item[2]
                table.insert(lines, 1, "|cffffffff" .. (FDJ.LOOT_LINE_ICON or "") .. "0/1 " .. tostring(itemName) .. "|r")
                local known = type(ForeverDungeonJournalDB) == "table" and type(ForeverDungeonJournalDB.dropMobNames) == "table" and ForeverDungeonJournalDB.dropMobNames[tonumber(g.npc) or 0] or nil
                local mob = (type(known) == "string" and known ~= "" and known) or (FDJ.LocalizeFreeText and FDJ.LocalizeFreeText(g.mob)) or g.mob
                if type(mob) == "string" and mob ~= "" then
                    lines.dropKill = FDJ.L("ROUTE_DROP_KILL1", mob)
                    lines.killNames = lines.killNames or {}
                    lines.killNames[#lines.killNames + 1] = mob
                    if g.mob ~= mob then lines.killNames[#lines.killNames + 1] = g.mob end
                end
                if tonumber(g.npc) then
                    lines.killNames = lines.killNames or {}
                    lines.killNames.npcs = lines.killNames.npcs or {}
                    lines.killNames.npcs[tonumber(g.npc)] = true
                end
                lines.dropItems = lines.dropItems or {}
                lines.dropItems[#lines.dropItems + 1] = item
                lines.pickUpOnly, lines.talkOnly = nil, nil
                lines.farmDrop = true
            end
        end






        if type(stop) == "table" and type(stop.spot) == "table" and type(stop.id) == "string" then
            local qid = tonumber(stop.id:match("^goto:(%d+)"))
            local sp = stop.spot
            local entry = qid and sp.mapID and FDJ.ROUTE_DROP_KILL and FDJ.ROUTE_DROP_KILL[string.format("%d|%.4f|%.4f", tonumber(sp.mapID) or 0, tonumber(sp.x) or 0, tonumber(sp.y) or 0)]








            local dropItem = qid and tonumber(stop.id:match("^goto:%d+:(%d+)$"))
            local items = not entry and dropItem and not sp.pickUp and FDJ.RouteDropMobs and FDJ.RouteDropMobs(dropItem)
                and FDJ.RouteDropWanted and FDJ.RouteDropWanted(qid, dropItem) or nil
            if items and #items > 0 then
                local known = type(ForeverDungeonJournalDB) == "table" and type(ForeverDungeonJournalDB.dropMobNames) == "table" and ForeverDungeonJournalDB.dropMobNames or {}
                local locale = type(GetLocale) == "function" and GetLocale() or "enUS"
                local english = locale == "enUS" or locale == "enGB"
                local function Pieces(detail)
                    if type(detail) ~= "string" then return {} end
                    local body = detail:match("^[Dd]ropped by (.+)$") or detail:match("[Dd]rop from (.+)$")
                    if not body then return {} end
                    local cut = #body + 1
                    for _, w in ipairs({ " on ", " in ", " at ", " around ", " near ", " north", " south", " east", " west", " (", ";", ", once", " all over", " along ", " behind ", " who " }) do
                        local at = body:find(w, 1, true)
                        if at and at < cut then cut = at end
                    end
                    local part = body:sub(1, cut - 1):gsub("%s+$", "")
                    local out = {}
                    for piece in (part:gsub(", and ", ", "):gsub(" and ", ", "):gsub(" or ", ", ") .. ", "):gmatch("(.-), ") do
                        piece = piece:gsub("^%s+", ""):gsub("%s+$", "")
                        if piece ~= "" then out[#out + 1] = piece end
                    end
                    return out
                end
                local groups = {}
                for _, id in ipairs(items) do
                    local detail = (id == dropItem) and sp.detail or nil
                    if not detail then
                        for _, t in ipairs(type(plan) == "table" and plan or {}) do
                            if type(t) == "table" and t.id == ("goto:" .. qid .. ":" .. id) and type(t.spot) == "table" then detail = t.spot.detail break end
                        end
                    end
                    local learned
                    local list = FDJ.ROUTE_DROP_ITEMS[id]
                    for k = 2, #list do
                        local n = known[tonumber(list[k]) or 0]
                        if type(n) == "string" and n ~= "" then learned = n break end
                    end
                    groups[#groups + 1] = { pieces = Pieces(detail), learned = learned }
                end
                local names, seen = {}, {}
                local function Put(n)
                    if type(n) == "string" and n ~= "" and not seen[n] and #names < 3 then seen[n] = true names[#names + 1] = n end
                end
                local total = 0
                for _, g in ipairs(groups) do total = total + math.max(#g.pieces, g.learned and 1 or 0) end
                for _, g in ipairs(groups) do
                    if english and #g.pieces > 0 then
                        if total <= 3 then for _, n in ipairs(g.pieces) do Put(n) end else Put(g.pieces[1]) end
                    else
                        Put(g.learned or g.pieces[1])
                    end
                end
                if #names > 0 then entry = names end
            end
            local wantsItem = false
            if entry and C_QuestLog and type(C_QuestLog.GetQuestObjectives) == "function" and not (FDJ.IsQuestFinished and FDJ.IsQuestFinished(qid)) then
                local okO, objs = pcall(C_QuestLog.GetQuestObjectives, qid)
                for _, o in ipairs(okO and type(objs) == "table" and objs or {}) do
                    if type(o) == "table" and o.type == "item" and not o.finished then wantsItem = true end
                end
            end
            if entry and wantsItem then
                local function Name(n) return (FDJ.LocalizeFreeText and FDJ.LocalizeFreeText(n)) or n end
                if entry.text then
                    lines.dropKill = Name(entry.text)
                elseif #entry >= 3 then
                    lines.dropKill = FDJ.L("ROUTE_DROP_KILL3", Name(entry[1]), Name(entry[2]), Name(entry[3]))
                elseif #entry == 2 then
                    lines.dropKill = FDJ.L("ROUTE_DROP_KILL2", Name(entry[1]), Name(entry[2]))
                elseif #entry == 1 then
                    lines.dropKill = FDJ.L("ROUTE_DROP_KILL1", Name(entry[1]))
                end
            end
        end
        return lines
    end
    do
        local strings = {
            enUS = { "Kill %s", "Kill %s or %s", "Kill %s, %s or %s" },
            deDE = { "Töte %s", "Töte %s oder %s", "Töte %s, %s oder %s" },
            frFR = { "Tuez : %s", "Tuez : %s ou %s", "Tuez : %s, %s ou %s" },
            esES = { "Mata: %s", "Mata: %s o %s", "Mata: %s, %s o %s" },
            itIT = { "Uccidi: %s", "Uccidi: %s o %s", "Uccidi: %s, %s o %s" },
            ptBR = { "Mate: %s", "Mate: %s ou %s", "Mate: %s, %s ou %s" },
            ruRU = { "Убейте: %s", "Убейте: %s или %s", "Убейте: %s, %s или %s" },
            koKR = { "%s 처치", "%s 또는 %s 처치", "%s, %s 또는 %s 처치" },
            zhCN = { "击杀%s", "击杀%s或%s", "击杀%s、%s或%s" },
            zhTW = { "擊殺%s", "擊殺%s或%s", "擊殺%s、%s或%s" },
        }
        strings.esMX = strings.esES
        for locale, t in pairs(strings) do
            local loc = FDJ.Locales and FDJ.Locales[locale]
            if loc and loc.ROUTE_DROP_KILL1 == nil then loc.ROUTE_DROP_KILL1, loc.ROUTE_DROP_KILL2, loc.ROUTE_DROP_KILL3 = t[1], t[2], t[3] end
        end
    end

    function FDJ.FollowChainArrow(name)
        local dungeon = name and FDJ.DB and FDJ.DB[name]
        if not (dungeon and dungeon.questChainPage) then return end
        ArrowChains()[name] = true
        FollowChains()
    end


    function FDJ.StopChainArrow(name)
        if name == nil then return false end
        ArrowChains()[name] = nil
        return not IsTracked(name)
    end


    function FDJ.TrackerAllDone(f, show, y)
        if not show then
            if f.doneFill then f.doneFill:Hide() end
            return y
        end
        local box = f.doneFill
        if not box then
            box = CreateFrame("Frame", nil, f)
            f.doneFill = box
            box.text = box:CreateFontString(nil, "OVERLAY", "ForeverDJ_GameFontNormalLarge")
            box.text:SetPoint("TOP", box, "TOP", 0, 0)
            box.text:SetJustifyH("CENTER")
            box.text:SetTextColor(GREEN[1], GREEN[2], GREEN[3])

            box.ring = box:CreateTexture(nil, "ARTWORK", nil, 1)
            box.ring:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask")
            box.ring:SetVertexColor(GREEN[1], GREEN[2], GREEN[3], 1)
            box.ring:SetSize(46, 46)
            box.ring:SetPoint("TOP", box.text, "BOTTOM", 0, -8)
            box.disc = box:CreateTexture(nil, "ARTWORK", nil, 2)
            box.disc:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask")
            box.disc:SetVertexColor(0.05, 0.12, 0.06, 1)
            box.disc:SetSize(40, 40)
            box.disc:SetPoint("CENTER", box.ring, "CENTER", 0, 0)
            box.tick = box:CreateTexture(nil, "ARTWORK", nil, 3)
            box.tick:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
            box.tick:SetSize(30, 30)
            box.tick:SetPoint("CENTER", box.ring, "CENTER", 0, 0)
        end
        box.text:SetText(T("TRACK_ALL_DONE"))
        local textH = math.max(14, box.text:GetStringHeight() or 14)
        local height = textH + 8 + 46
        box:ClearAllPoints()
        box:SetPoint("TOPLEFT", f, "TOPLEFT", SIDE, -(y + 4))
        box:SetPoint("TOPRIGHT", f, "TOPRIGHT", -SIDE, -(y + 4))
        box:SetHeight(height)
        box:Show()
        return y + 4 + height + ROW_GAP + 4
    end
    do
        local strings = {
            enUS = "Quests complete", deDE = "Quests abgeschlossen", frFR = "Quêtes terminées", esES = "Misiones completadas",
            itIT = "Missioni completate", ptBR = "Missões concluídas", ruRU = "Задания выполнены", koKR = "퀘스트 완료",
            zhCN = "任务已完成", zhTW = "任務已完成",
        }
        strings.esMX = strings.esES
        for locale, text in pairs(strings) do
            local loc = FDJ.Locales and FDJ.Locales[locale]
            if loc and loc.TRACK_ALL_DONE == nil then loc.TRACK_ALL_DONE = text end
        end
    end

    Refresh = function()

        if not CharDB().trackerWingsAdded then
            CharDB().trackerWingsAdded = true
            for _, name in ipairs(ShownTracked()) do
                if FDJ.TRACK_WINGS[name] then FDJ.TrackerAddWings(name) end
            end
        end
        local tops = {}
        local shown = {}
        for _, name in ipairs(ShownTracked()) do
            if not Locked(name) and #QuestsOf(name) > 0 then shown[#shown + 1] = name end
        end


        local slots, used, slotFor = WindowSlots(), {}, {}
        for name in pairs(slots) do
            if not IsTracked(name) then slots[name] = nil end
        end
        for _, name in ipairs(shown) do
            local index = slots[name]
            if type(index) == "number" and index >= 1 and not used[index] then
                used[index], slotFor[name] = true, index
            end
        end
        for _, name in ipairs(shown) do
            if not slotFor[name] then
                local index = 1
                while used[index] do index = index + 1 end
                used[index], slotFor[name], slots[name] = true, index, index
            end
        end
        for _, name in ipairs(shown) do
            local f = Build(slotFor[name])
            if f.dungeon ~= name and (f.fdjDocked or f.fdjDockHidden) then
                f.fdjDocked, f.fdjDockHidden, f.fdjScroll, f.fdjNowKey, f.fdjDockGap = nil, nil, 0, nil, nil
                if f.EnableMouseWheel then f:EnableMouseWheel(false) end
            end
            local fresh = (not f:IsShown() and not f.fdjDockHidden) or f.dungeon ~= name
            f.dungeon = name
            do
                local group, was = FDJ.TRACK_WINGS[name], f.fdjTop
                f.fdjTop, f.fdjWings = nil, nil
                if group and tops[group] then
                    f.fdjTop = tops[group]
                    table.insert(f.fdjTop.fdjWings, f)
                elseif group then
                    tops[group], f.fdjWings = f, {}
                end
                if was and not f.fdjTop then
                    f:SetScale(math.max(MIN_SCALE, math.min(MAX_SCALE, tonumber(Slot(f.slot).scale) or 1)))
                    fresh = true
                end
            end
            Layout(f)
            if fresh and not f.fdjDocked then Place(f) end
            if not f.fdjDockHidden then f:Show() end
        end
        for index, f in pairs(windows) do
            if not used[index] then
                f.dungeon = nil
                f:Hide()
                f.fdjTop, f.fdjWings, f.fdjOwnH = nil, nil, nil
            end
        end
        FollowChains()
    end
    FDJ.RefreshQuestTracker = Refresh



















    FDJ.TRACKER_DOCK_MAX_H = 330



    function FDJ.RouteDockOff() return false end



    FDJ.routeNowIds = FDJ.routeNowIds or {}
    function FDJ.RouteNowFrom(name, plan, stop)
        if type(name) ~= "string" then return end
        local ids, keys = {}, {}
        local area = type(stop) == "table" and tostring(stop.id):find("^goto:") ~= nil
        if type(stop) == "table" then
            for _, task in ipairs(type(plan) == "table" and plan or {}) do
                if task == stop or (area and stop.key ~= nil and task.key == stop.key and task.dungeon == stop.dungeon
                    and tostring(task.id):find("^goto:") ~= nil) then
                    local kind, n = tostring(task.id):match("^(%a+):(%d+)")
                    if (kind == "take" or kind == "turn" or kind == "goto" or kind == "buy") and tonumber(n) and not ids[tonumber(n)] then
                        ids[tonumber(n)] = true
                        keys[#keys + 1] = n
                    end
                end
            end
        end
        table.sort(keys)
        FDJ.routeNowIds[name] = { ids = ids, key = table.concat(keys, ","), plan = type(stop) == "table" and plan or nil, stop = stop }
    end

    function FDJ.TrackerRowIsNow(name, info)
        local now = FDJ.routeNowIds[name]
        local quest = type(info) == "table" and info.quest or nil
        if not (now and type(quest) == "table" and quest.id) then return false end
        if now.ids[quest.id] then return true end
        local chain = FDJ.QUEST_PREREQ_CHAINS and FDJ.QUEST_PREREQ_CHAINS[quest.id]
        for _, step in ipairs(type(chain) == "table" and chain or {}) do
            if type(step) == "table" and step.id and now.ids[step.id] then return true end
        end
        return false
    end












    function FDJ.TrackerKeepOffArrow(f, a)
        if not (f and f:IsShown() and a and a:IsShown() and (a:GetAlpha() or 0) > 0.05) then return end
        local m = FDJ.trackerMover
        if m and m:IsShown() and m.window == f then return end
        local l, r, b, t = a:GetLeft(), a:GetRight(), a:GetBottom(), a:GetTop()
        if not (l and r and b and t) then return end
        local function Take(x)
            if not (x and x.IsShown and x:IsShown() and x.GetBottom) then return end
            if x.GetAlpha and (x:GetAlpha() or 1) < 0.02 then return end
            if x.GetText and (x:GetText() or "") == "" then return end
            local xl, xr, xb, xt = x:GetLeft(), x:GetRight(), x:GetBottom(), x:GetTop()
            if xl and xl < l then l = xl end
            if xr and xr > r then r = xr end
            if xb and xb < b then b = xb end
            if xt and xt > t then t = xt end
        end
        for _, x in ipairs({ a:GetRegions() }) do Take(x) end
        for _, x in ipairs({ a:GetChildren() }) do Take(x) end
        local k = (a:GetEffectiveScale() or 1) / (f:GetEffectiveScale() or 1)
        l, r, b, t = l * k, r * k, b * k, t * k
        local fl, fr, fb, ft = f:GetLeft(), f:GetRight(), f:GetBottom(), f:GetTop()
        if not (fl and fr and fb and ft) then return end
        if fr <= l or fl >= r or fb >= t or ft <= b then return end
        local top = b - 8 * k
        if top - (ft - fb) < 0 then return end
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", fl, top)
    end
    function FDJ.TrackerDockTick()
        local a = _G.ForeverDungeonJournalArrow
        local source
        if a and a:IsShown() and (a:GetAlpha() or 0) > 0.05 and FDJ.WaypointArrowTarget then
            local spot, from, behind = FDJ.WaypointArrowTarget()




            if from == "corpse" and type(behind) == "string" then from = behind end
            if spot and type(from) == "string" then source = from end
        end
        local off = FDJ.RouteDockOff()
        local any, notes = false, false
        for _, f in pairs(windows) do
            local name = f.dungeon
            local want = "apart"
            if name and source and not off and RouteOn(name) and not Locked(name) then
                if source == name then
                    want = "dock"
                elseif RouteOn(source) then
                    want = "hide"
                end
            end





            if want == "apart" and name and source == name and not off and not Locked(name)
                and FDJ.DB and type(FDJ.DB[name]) == "table" and FDJ.DB[name].questChainPage then
                want = "dock"
            end

            if want == "apart" and name and source and source ~= name and not off
                and FDJ.TRACK_WINGS[name] and FDJ.TRACK_WINGS[name] == FDJ.TRACK_WINGS[source] and RouteOn(source) then
                want = "hide"
            end
            if want == "dock" then
                any = true
                if not Folded()[name] then notes = true end
                local entering = not f.fdjDocked
                if entering then
                    f.fdjDocked, f.fdjDockHidden, f.fdjScroll, f.fdjNowKey, f.fdjDockGap = true, nil, 0, nil, nil
                    if f.EnableMouseWheel then f:EnableMouseWheel(true) end
                end
                local now = FDJ.routeNowIds[name]
                local key = now and now.key or ""


                local here = (now and now.stop and FDJ.RouteGoalHere and FDJ.RouteGoalHere(now.stop)) and true or false
                FDJ.routeHereNow = FDJ.routeHereNow or {}
                if FDJ.routeHereNow[name] ~= here then
                    FDJ.routeHereNow[name] = here
                    if not entering and key == f.fdjNowKey then Layout(f) end
                end
                if (now and now.plan) ~= f.fdjStepPlan and not (entering or key ~= f.fdjNowKey) then
                    f.fdjStepPlan = now and now.plan
                    Layout(f)
                end
                if entering or key ~= f.fdjNowKey then

                    f.fdjNowKey, f.fdjScroll, f.fdjStepScroll, f.fdjStepPlan = key, 0, 0, now and now.plan
                    Layout(f)
                    if (f.fdjNowIndex or 0) > 1 then
                        f.fdjScroll = f.fdjNowIndex - 1
                        Layout(f)
                    end
                end
                local bottom = FDJ.ArrowStackBottom and FDJ.ArrowStackBottom()
                local top = a:GetTop()
                if bottom and top then
                    local gap = math.floor(((top - bottom) + 8) * (a:GetEffectiveScale() or 1) / (f:GetEffectiveScale() or 1) + 0.5)
                    local _, to = f:GetPoint(1)
                    if gap ~= f.fdjDockGap or to ~= a then
                        f.fdjDockGap = gap
                        f:ClearAllPoints()
                        f:SetPoint("TOP", a, "TOP", 0, -gap)
                    end
                end
                if not f:IsShown() then f:Show() end
            elseif want == "hide" then
                if f.fdjDocked then
                    f.fdjDocked, f.fdjScroll, f.fdjNowKey, f.fdjDockGap = nil, 0, nil, nil
                    if f.EnableMouseWheel then f:EnableMouseWheel(false) end
                end
                if not f.fdjDockHidden then
                    f.fdjDockHidden = true
                    f:Hide()
                end
            else
                if f.fdjDocked then
                    f.fdjDocked, f.fdjScroll, f.fdjNowKey, f.fdjDockGap = nil, 0, nil, nil
                    if f.EnableMouseWheel then f:EnableMouseWheel(false) end
                    if name then
                        Layout(f)
                        Place(f)
                    end
                end
                if f.fdjDockHidden then
                    f.fdjDockHidden = nil
                    if name then
                        Layout(f)
                        Place(f)
                        f:Show()
                    end
                end
                pcall(FDJ.TrackerKeepOffArrow, f, a)
            end
        end
        FDJ.arrowTrackerDocked = any or nil
        FDJ.arrowNotesInBox = notes and source or nil
    end
    function FDJ.TrackerDockWheel(f, delta)
        if not (f and f.fdjDocked) then return end
        if FDJ.TrackerStepView and FDJ.TrackerStepView() then
            if not FDJ.RouteStepsOpen() then return end
            local most = math.max(0, (f.fdjStepCount or 1) - 2)
            local scroll = math.max(0, math.min(most, (f.fdjStepScroll or 0) - (tonumber(delta) or 0)))
            if scroll ~= (f.fdjStepScroll or 0) then
                f.fdjStepScroll = scroll
                Layout(f)
            end
            return
        end
        local most = math.max(0, (f.fdjDockRows or 1) - 1)
        local scroll = math.max(0, math.min(most, (f.fdjScroll or 0) - (tonumber(delta) or 0)))
        if scroll ~= (f.fdjScroll or 0) then
            f.fdjScroll = scroll
            Layout(f)
        end
    end

























    function FDJ.TrackerStepView()
        return true
    end
    function FDJ.RouteStepsOpen()
        return type(ForeverDungeonJournalDB) == "table" and ForeverDungeonJournalDB.routeStepsOpen == true
    end

    function FDJ.RouteStepWarning(dungeon, id)
        local d = FDJ.QUEST_PREREQ_DETAILS and FDJ.QUEST_PREREQ_DETAILS[id]
        if type(d) == "table" and d.warningOffTracker then return nil end
        local text = type(d) == "table" and d.warning or nil
        if type(text) ~= "string" then
            for _, q in ipairs((dungeon and FDJ.DB[dungeon] and FDJ.DB[dungeon].quests) or {}) do
                if type(q) == "table" and q.id == id then
                    text = q.warning

                    if q.warningFaction and UnitFactionGroup and UnitFactionGroup("player") ~= q.warningFaction then text = nil end
                    break
                end
            end
        end
        if type(text) ~= "string" or text == "" then return nil end
        return Field(id, "warning", text)
    end
    function FDJ.TrackerDockArrows(f)
        if f.dockUp then return end
        f.dockUp = f:CreateTexture(nil, "OVERLAY")
        f.dockUp:SetSize(14, 14)
        f.dockUp:SetPoint("BOTTOM", f, "BOTTOM", -9, 1)
        f.dockUp:SetTexture("Interface\\ChatFrame\\UI-ChatIcon-ScrollUp-Up")
        f.dockDown = f:CreateTexture(nil, "OVERLAY")
        f.dockDown:SetSize(14, 14)
        f.dockDown:SetPoint("BOTTOM", f, "BOTTOM", 9, 1)
        f.dockDown:SetTexture("Interface\\ChatFrame\\UI-ChatIcon-ScrollDown-Up")
    end
    local STEP_ICONS = {
        talk = "Interface\\GossipFrame\\GossipGossipIcon",
        take = ICON_TODO,
        turn = ICON_LOG,
        kill = "Interface\\AddOns\\ForeverDungeonJournal\\Media\\TrashDropsIcon",
        buy = "Interface\\Icons\\INV_Misc_Coin_02",
        fp = "Interface\\TaxiFrame\\UI-Taxi-Icon-Green",
        enter = "Dungeon",
    }



    function FDJ.ChainPageStepList(name)
        local level = PlayerLevel()
        local steps, step = {}, nil
        local started = false
        local function Add(npc, line, warnID)
            if not (step and npc and npc == step.npc) then
                if #steps >= 40 then return end
                step = { lines = {}, notes = {}, noteSeen = {}, npc = npc }
                steps[#steps + 1] = step
                if npc then step.lines[#step.lines + 1] = { icon = "talk", text = T("ARROW_TALK_TO", "|cffffffff" .. npc .. "|r") } end
            end
            step.lines[#step.lines + 1] = line
            local warning = warnID and FDJ.RouteStepWarning(name, warnID)
            if warning and not step.noteSeen[warning] then
                step.noteSeen[warning] = true
                step.notes[#step.notes + 1] = { text = "|cffff8040" .. warning .. "|r" }
            end
        end
        local function Npc(spot)
            local npc = type(spot) == "table" and FDJ.ArrowSpotNames and FDJ.ArrowSpotNames(spot) or nil
            return type(npc) == "string" and npc ~= "" and npc or nil
        end
        local function Gold(text) return "|cffffd100" .. (text or "") .. "|r" end
        for _, quest in ipairs(QuestsOf(name)) do
            local info = RowInfo(quest, level)
            if info.state == "todo" then
                for _, entry in ipairs(ChainSteps(info)) do
                    local id = type(entry.step) == "table" and entry.step.id or nil
                    local title = entry.arrowName or entry.name
                    local d = entry.details or {}

                    local turnSpot = type(id) == "number" and TurnInSpot({ id = id, turnin = d.turnin, turninMap = d.turninMap }) or nil
                    local open = type(id) == "number" and { page = name, main = quest.id, step = id, quest = id, title = title } or nil
                    local accept = { icon = "take", text = T("ROUTE_STEP_ACCEPT", Gold(title)), open = open }
                    local handIn = { icon = "turn", text = T("ROUTE_STEP_TURNIN", Gold(title)), open = open }
                    if entry.state == "next" or entry.state == "log" or entry.state == "ready" then started = true end
                    if started then
                        if entry.state == "next" then
                            Add(not entry.goTo and Npc(entry.start) or nil, accept)
                            if type(d.objectiveMap) == "table" then Add(nil, { icon = "kill", text = Gold(title), open = open }) end
                            Add(Npc(turnSpot), handIn)
                        elseif entry.state == "log" then


                            local npc = not entry.goTo and Npc(entry.turnin) or nil
                            Add(npc, { icon = "kill", text = Gold(title), open = open }, id)
                            for _, line in ipairs(type(id) == "number" and ObjectiveText(id) or {}) do
                                step.lines[#step.lines + 1] = { indent = true, text = line, open = open }
                            end
                            if npc then
                                step.lines[#step.lines + 1] = handIn
                            else
                                Add(Npc(turnSpot), handIn)
                            end
                        elseif entry.state == "ready" then
                            Add(not entry.goTo and Npc(entry.turnin) or nil, handIn)
                        elseif entry.state == "later" then
                            local from = type(id) == "number" and StartSpot({ id = id, pickup = d.pickup, startMap = d.map, startItem = d.startItem }) or nil
                            Add(Npc(from), accept)
                            if type(d.objectiveMap) == "table" then Add(nil, { icon = "kill", text = Gold(title), open = open }) end
                            Add(Npc(turnSpot), handIn)
                        elseif entry.state == "item" then
                            Add(nil, { text = Gold(title), open = open })
                        end
                    end
                end


                local open = { page = name, main = quest.id, quest = quest.id, title = info.name }
                Add(Npc(StartSpot(quest)), { icon = "take", text = T("ROUTE_STEP_ACCEPT", Gold(info.name)), open = open })
                if type(quest.objectiveMap) == "table" then Add(nil, { icon = "kill", text = Gold(info.name), open = open }) end
                Add(Npc(TurnInSpot(quest)), { icon = "turn", text = T("ROUTE_STEP_TURNIN", Gold(info.name)), open = open })
            elseif info.state == "log" then
                local open = { page = name, main = quest.id, quest = quest.id, title = info.name }
                local npc = not info.goTo and Npc(info.turnin) or nil
                Add(npc, { icon = "kill", text = Gold(info.name), open = open }, quest.id)
                for _, line in ipairs(ObjectiveText(quest.id) or {}) do
                    step.lines[#step.lines + 1] = { indent = true, text = line, open = open }
                end
                if npc then step.lines[#step.lines + 1] = { icon = "turn", text = T("ROUTE_STEP_TURNIN", Gold(info.name)), open = open } end
            elseif info.state == "ready" then
                Add(Npc(info.turnin), { icon = "turn", text = T("ROUTE_STEP_TURNIN", Gold(info.name)), open = { page = name, main = quest.id, quest = quest.id, title = info.name } })
            end
        end
        return steps
    end








    local function RouteQuestHome(pages, id)
        if type(id) ~= "number" then return nil end
        local mine = Faction()
        local chains = FDJ.QUEST_PREREQ_CHAINS or {}
        local function Find(page, strict)
            local list = FDJ.DB and FDJ.DB[page] and FDJ.DB[page].quests
            if type(list) ~= "table" then return nil end
            local function Fits(q)
                return type(q) == "table" and q.id and not (strict and not Matches(q, mine))
            end
            for _, q in ipairs(list) do
                if Fits(q) and q.id == id then return q.id end
            end
            for _, q in ipairs(list) do
                if Fits(q) then
                    for _, step in ipairs(type(chains[q.id]) == "table" and chains[q.id] or {}) do
                        if type(step) == "table" and step.id == id then return q.id, id end
                    end
                end
            end

            for _, q in ipairs(list) do
                if Fits(q) and type(q.routeFollow) == "table" then
                    for _, f in pairs(q.routeFollow) do
                        if type(f) == "table" and (f.id == id or (type(f.next) == "table" and f.next.id == id)) then return q.id end
                    end
                end
            end
            return nil
        end
        local all = {}
        for _, page in ipairs(type(pages) == "table" and pages or {}) do all[#all + 1] = page end
        local rest = {}
        for page in pairs(FDJ.DB or {}) do rest[#rest + 1] = page end
        table.sort(rest)
        for _, page in ipairs(rest) do all[#all + 1] = page end
        for _, strict in ipairs({ true, false }) do
            for _, page in ipairs(all) do
                local main, step = Find(page, strict)
                if main then return page, main, step end
            end
        end
        return nil
    end
    function FDJ.RouteStepOpen(open)
        if type(open) ~= "table" then return end
        if FDJ.TryLinkQuest and FDJ.TryLinkQuest(open.quest, open.title, nil) then return end
        local page, main, step = open.page, open.main, open.step
        if not main then page, main, step = RouteQuestHome(open.pages, open.quest) end
        if not (page and main) then return end
        if step then OpenChainStep(page, main, step) else OpenInJournal(page, main) end
    end

    function FDJ.TrackerStepList(name)
        local page = FDJ.DB and FDJ.DB[name]
        if type(page) == "table" and page.questChainPage then return FDJ.ChainPageStepList(name) end
        local now = FDJ.routeNowIds[name]
        local plan = now and now.plan
        if type(plan) ~= "table" then return {} end
        local start = 1
        for i, task in ipairs(plan) do
            if task == now.stop then start = i break end
        end
        local steps, step = {}, nil
        for i = start, #plan do
            local task = plan[i]
            local id = tostring(task.id)
            local kind, qid = id:match("^(%a+):(%d+)")
            local entrance = id == "entrance" or task.entrance == true
            if not (step and not entrance and not step.entrance and task.key ~= nil and task.key == step.key and task.dungeon == step.dungeon) then
                if #steps >= 40 then break end
                step = { key = task.key, dungeon = task.dungeon, entrance = entrance, lines = {}, seen = {}, notes = {}, noteSeen = {} }
                steps[#steps + 1] = step
            end

            local function Note(text, color)
                if type(text) ~= "string" or text == "" or step.noteSeen[text] then return end
                step.noteSeen[text] = true
                step.notes[#step.notes + 1] = { text = "|cff" .. color .. text .. "|r" }
            end
            local spot = type(task.spot) == "table" and task.spot or {}








            if kind == "goto" and tonumber(qid) then
                Note(FDJ.RouteStepWarning(task.dungeon or name, tonumber(qid)), "ff8040")
            end





            if kind == "goto" and type(spot.detail) == "string" and spot.detail ~= ""
                and not (#steps == 1 and FDJ.routeHereNow and FDJ.routeHereNow[name]) then
                Note(FDJ.LocalizeFreeText and FDJ.LocalizeFreeText(spot.detail) or spot.detail, "59ff59")
            end
            local title = type(task.title) == "string" and task.title or ""
            local gold = "|cffffd100" .. title .. "|r"

            local open = (kind == "take" or kind == "turn" or kind == "goto") and tonumber(qid)
                and { quest = tonumber(qid), pages = task.owners or { task.dungeon or name }, title = title } or nil
            if kind == "take" or kind == "turn" then

                local npc = FDJ.ArrowSpotNames and FDJ.ArrowSpotNames(task.spot)
                if npc and npc ~= step.npc then
                    step.npc = npc
                    step.lines[#step.lines + 1] = { icon = "talk", text = T("ARROW_TALK_TO", "|cffffffff" .. npc .. "|r") }
                end
            end

            if kind == "take" then
                step.lines[#step.lines + 1] = { icon = "take", text = T("ROUTE_STEP_ACCEPT", gold), open = open, box = true }
            elseif kind == "turn" then
                step.lines[#step.lines + 1] = { icon = "turn", text = T("ROUTE_STEP_TURNIN", gold), open = open, box = true }
            elseif kind == "goto" and not step.seen[qid] then
                step.seen[qid] = true
                step.lines[#step.lines + 1] = { icon = "kill", text = gold, open = open, box = true }
                for _, line in ipairs(FDJ.RouteBuyMark(tonumber(qid), ObjectiveText(tonumber(qid)))) do
                    step.lines[#step.lines + 1] = { indent = true, text = line, open = open }
                end
            elseif kind == "buy" then
                step.lines[#step.lines + 1] = { icon = "buy", text = title ~= "" and title or T("ROUTE_BUY_TITLE") }
            elseif entrance then
                local dungeon = task.dungeon or name
                step.lines[#step.lines + 1] = { icon = "enter", text = T("ROUTE_STEP_ENTER", "|cffffd100" .. ((FDJ.LocalizeDungeonName and FDJ.LocalizeDungeonName(dungeon)) or dungeon) .. "|r") }
            elseif id:find("^fp:") then
                local _, place = FDJ.ArrowSpotNames and FDJ.ArrowSpotNames(task.spot)
                step.lines[#step.lines + 1] = { icon = "fp", text = (place and place ~= "") and T("ARROW_GET_FLIGHT_PATH", place) or title }
            elseif kind ~= "goto" and title ~= "" then
                step.lines[#step.lines + 1] = { text = title }
            end
        end
        local out = {}
        for _, s in ipairs(steps) do
            if #s.lines > 0 then out[#out + 1] = s end
        end
        return out
    end













    function FDJ.RouteCrumbGone(quest, crumbID)
        if FDJ.CrumbLost and FDJ.CrumbLost(crumbID) then return true end
        for _, crumb in ipairs(type(FDJ.QUEST_BREADCRUMBS) == "table" and FDJ.QUEST_BREADCRUMBS[quest.id] or {}) do
            if crumb.id == crumbID then return (FDJ.IsQuestInLog and FDJ.IsQuestInLog(quest.id)) and true or false end
        end
        return false
    end


    function FDJ.RouteCrumbOf(page, quest)
        local link = type(quest.noteQuestLink) == "table" and quest.noteQuestLink.id or nil
        if not link then return nil end
        for _, q in ipairs((FDJ.DB[page] and FDJ.DB[page].quests) or {}) do
            if type(q) == "table" and q.id == link then return q.hideFromMainList and q or nil end
        end
        return nil
    end
    do

    local function RouteMains(pages, id)
        local out = {}
        local chains = FDJ.QUEST_PREREQ_CHAINS or {}
        for _, page in ipairs(type(pages) == "table" and pages or {}) do
            if RouteOn(page) then
                for _, quest in ipairs(QuestsOf(page)) do
                    local hit = quest.id == id
                    for _, step in ipairs((not hit and type(chains[quest.id]) == "table") and chains[quest.id] or {}) do
                        if type(step) == "table" and step.id == id then hit = true break end
                    end
                    if not hit and type(quest.routeChoice) == "table" and quest.routeChoice.via == id then hit = true end
                    if not hit and type(quest.routeFollow) == "table" then
                        for _, f in pairs(quest.routeFollow) do
                            if type(f) == "table" and (f.id == id or (type(f.next) == "table" and f.next.id == id)) then hit = true end
                        end
                    end
                    if hit then out[#out + 1] = { page = page, quest = quest } end
                end
                if #out == 0 then
                    for _, quest in ipairs(QuestsOf(page)) do
                        local crumb = FDJ.RouteCrumbOf(page, quest)
                        if crumb and crumb.id == id then out[#out + 1] = { page = page, quest = crumb } break end
                    end
                end
            end
        end
        return out
    end

    local function RouteLeftOut(name)
        local pages = GroupNames()
        local mine = false
        for _, page in ipairs(pages) do if page == name then mine = true end end
        if not mine then pages = { name } end
        local out, level = {}, PlayerLevel()
        for _, page in ipairs(pages) do
            local skip = RouteSkips(page)
            for _, quest in ipairs(QuestsOf(page)) do
                if (skip[quest.id] or OptedOut(quest, skip)) and RowInfo(quest, level).state ~= "done" then
                    out[#out + 1] = { page = page, quest = quest }
                end
            end

            local seen = {}
            for _, quest in ipairs(QuestsOf(page)) do
                local crumb = FDJ.RouteCrumbOf(page, quest)
                if crumb and skip[crumb.id] and not seen[crumb.id] and not skip[quest.id] and RowInfo(quest, level).state ~= "done"
                    and RowInfo(crumb, level).state ~= "done" and not FDJ.RouteCrumbGone(quest, crumb.id) then
                    seen[crumb.id] = true
                    out[#out + 1] = { page = page, quest = crumb }
                end
            end
        end
        return out
    end
    local function StepBox(owner, f)
        if owner.box then return owner.box end
        local okBox, box = pcall(CreateFrame, "CheckButton", nil, f, "UICheckButtonTemplate")
        if not (okBox and box) then return nil end
        owner.box = box
        box:SetSize(18, 18)
        box:SetFrameLevel(f:GetFrameLevel() + 5)
        box:SetScript("OnClick", function(self)
            local on = self:GetChecked() and true or false
            for _, m in ipairs(self.mains or {}) do
                local value = nil
                if not on then value = true elseif m.quest.routeOptIn then value = false end
                RouteSkips(m.page)[m.quest.id] = value
            end
            if FDJ.RefreshQuestTracker then FDJ.RefreshQuestTracker() end
        end)
        box:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(T(self:GetChecked() and "ROUTE_BOX_ON" or "ROUTE_BOX_OFF"), 1, 1, 1, 1, true)
            GameTooltip:Show()
        end)
        box:SetScript("OnLeave", function() GameTooltip:Hide() end)
        box:Hide()
        return box
    end
    function FDJ.TrackerStepsHideTicks(f)
        for _, l in ipairs(f.stepPool or {}) do if l.box then l.box:Hide() end end
        for _, l in ipairs(f.stepSkipPool or {}) do l.text:Hide() if l.box then l.box:Hide() end end
    end
    function FDJ.TrackerSteps(f, name, collapsed)
        f.stepPool, f.stepNums, f.stepSeps = f.stepPool or {}, f.stepNums or {}, f.stepSeps or {}
        local BOX_W, boxed = 16, {}
        if f.completedBar then f.completedBar:Hide() end
        if not f.stepNow then
            f.stepNow = f:CreateTexture(nil, "BACKGROUND", nil, 2)
            f.stepNow:SetTexture(WHITE)
            f.stepNow:SetVertexColor(1, 0.82, 0, 0.13)
            f.stepNowEdge = f:CreateTexture(nil, "ARTWORK")
            f.stepNowEdge:SetTexture(WHITE)
            f.stepNowEdge:SetVertexColor(1, 0.82, 0, 0.85)
            f.stepNowEdge:SetWidth(2)
        end
        FDJ.TrackerDockArrows(f)
        local used, nums, seps = 0, 0, 0
        local function Line()
            used = used + 1
            local l = f.stepPool[used]
            if not l then
                l = {}
                l.icon = f:CreateTexture(nil, "OVERLAY")
                l.icon:SetSize(14, 14)
                l.text = f:CreateFontString(nil, "OVERLAY", "ForeverDJ_GameFontHighlightSmall")
                l.text:SetJustifyH("LEFT")
                if l.text.SetWordWrap then l.text:SetWordWrap(true) end


                local b = CreateFrame("Button", nil, f)
                l.btn = b
                b:SetFrameLevel(f:GetFrameLevel() + 3)
                b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
                b:RegisterForDrag("LeftButton")
                Highlight(b, 0, 0, 0, 0)
                b:SetScript("OnClick", function(self, button)
                    if JustDragged() then return end
                    if button ~= "RightButton" and FDJ.RouteTestBack and FDJ.RouteTestBack() then return end
                    if button == "RightButton" then
                        local q = self.open and tonumber(self.open.quest)
                        if q and FDJ.ShowQuestRowMenu then FDJ.ShowQuestRowMenu(self, q, self.open.title) end
                        return
                    end
                    FDJ.RouteStepOpen(self.open)
                end)
                b:SetScript("OnDragStart", MoveStart)
                b:SetScript("OnDragStop", MoveStop)
                if b.EnableMouseWheel then b:EnableMouseWheel(true) end
                b:SetScript("OnMouseWheel", function(_, delta) if FDJ.TrackerDockWheel then FDJ.TrackerDockWheel(f, delta) end end)
                b:SetScript("OnEnter", function(self)
                    if not self.open then return end
                    TooltipBeside(self, 6)
                    GameTooltip:SetText(self.open.title or "", 1, 0.82, 0, 1, true)
                    GameTooltip:AddLine(T("TRACK_CLICK"), 0.55, 0.55, 0.55)
                    GameTooltip:Show()
                end)
                b:SetScript("OnLeave", function() GameTooltip:Hide() end)
                b:Hide()
                f.stepPool[used] = l
            end
            l.open = nil
            l.btn:Hide()
            return l
        end
        local steps = collapsed and {} or FDJ.TrackerStepList(name)
        f.fdjStepCount = #steps
        local open = FDJ.RouteStepsOpen()
        if not f.stepToggle then
            local tg = CreateFrame("Button", nil, f)
            f.stepToggle = tg
            tg:SetHeight(16)
            tg:SetFrameLevel(f:GetFrameLevel() + 3)
            tg.icon = tg:CreateTexture(nil, "OVERLAY")
            tg.icon:SetSize(12, 12)
            tg.icon:SetPoint("LEFT", tg, "LEFT", 1, 0)
            tg.text = tg:CreateFontString(nil, "OVERLAY", "ForeverDJ_GameFontNormalSmall")
            tg.text:SetPoint("LEFT", tg.icon, "RIGHT", 5, 0)
            tg.text:SetJustifyH("LEFT")
            tg:SetHighlightTexture(WHITE, "ADD")
            local hl = tg:GetHighlightTexture()
            if hl then hl:SetVertexColor(1, 1, 1, 0.06) end
            tg:SetScript("OnClick", function()
                if type(ForeverDungeonJournalDB) ~= "table" then ForeverDungeonJournalDB = {} end
                ForeverDungeonJournalDB.routeStepsOpen = not ForeverDungeonJournalDB.routeStepsOpen or nil
                f.fdjStepScroll = 0
                Layout(f)
            end)
        end
        f.stepToggle:Hide()
        local width = WIDTH - SIDE * 2
        local TEXT_IN, NUM_W, INDENT = 18, 18, 10
        local y, scroll, shown, more = ROWS_TOP, f.fdjStepScroll or 0, 0, false
        f.stepNow:Hide()
        f.stepNowEdge:Hide()
        if not collapsed and #steps == 0 then
            local l = Line()
            l.icon:Hide()
            l.text:ClearAllPoints()
            l.text:SetPoint("TOPLEFT", f, "TOPLEFT", SIDE, -y)
            l.text:SetWidth(width)
            l.text:SetText(T("ROUTE_NONE"))
            l.text:SetTextColor(TODO[1], TODO[2], TODO[3])
            l.text:Show()
            y = y + 16
        end
        for s, step in ipairs(steps) do
            local pinned = s == 1
            if pinned or (open and s - 1 > scroll and not more) then
                local first, h = used + 1, 0
                local all = step.lines
                if pinned and #step.notes > 0 then
                    all = {}
                    for _, ln in ipairs(step.lines) do all[#all + 1] = ln end
                    for _, ln in ipairs(step.notes) do all[#all + 1] = ln end
                end
                for _, ln in ipairs(all) do
                    local l = Line()
                    local indent = ln.indent and INDENT or 0

                    l.boxMains = nil
                    local q = ln.box and type(ln.open) == "table" and tonumber(ln.open.quest) or nil
                    if q and not boxed[q] then
                        local mains = RouteMains(ln.open.pages, q)
                        if #mains > 0 then boxed[q], l.boxMains = true, mains end
                    end
                    l.text:SetWidth(width - TEXT_IN - NUM_W - indent - (l.boxMains and BOX_W or 0))
                    l.text:SetText(ln.text)
                    l.text:SetTextColor(TODO[1], TODO[2], TODO[3])
                    l.ty, l.tx = h, TEXT_IN + indent
                    l.open = ln.open
                    local icon = ln.icon and STEP_ICONS[ln.icon]
                    l.hasIcon = icon ~= nil
                    if icon == "Dungeon" and l.icon.SetAtlas then
                        l.icon:SetTexCoord(0, 1, 0, 1)
                        l.icon:SetAtlas("Dungeon")
                    elseif icon then
                        l.icon:SetTexture(icon)
                        l.icon:SetTexCoord(0, 1, 0, 1)
                    end
                    l.th = math.max(14, (l.text:GetStringHeight() or 12) + 2)
                    h = h + l.th
                end
                if not pinned and shown > 0 and y + h + BOTTOM_PAD > FDJ.TRACKER_DOCK_MAX_H then

                    for k = first, used do
                        f.stepPool[k].text:Hide()
                        f.stepPool[k].icon:Hide()
                        f.stepPool[k].btn:Hide()
                        if f.stepPool[k].box then f.stepPool[k].box:Hide() end
                    end
                    used = first - 1
                    more = true
                else
                    if not pinned then
                        seps = seps + 1
                        local sep = f.stepSeps[seps]
                        if not sep then
                            sep = f:CreateTexture(nil, "ARTWORK")
                            sep:SetTexture(WHITE)
                            sep:SetVertexColor(1, 1, 1, 0.08)
                            sep:SetHeight(1)
                            f.stepSeps[seps] = sep
                        end
                        sep:ClearAllPoints()
                        sep:SetPoint("TOPLEFT", f, "TOPLEFT", SIDE, -(y - 4))
                        sep:SetPoint("TOPRIGHT", f, "TOPRIGHT", -SIDE, -(y - 4))
                        sep:SetShown(shown > 1)
                    end
                    for k = first, used do
                        local l = f.stepPool[k]
                        l.icon:ClearAllPoints()
                        l.icon:SetPoint("TOPLEFT", f, "TOPLEFT", SIDE, -(y + l.ty))
                        l.icon:SetShown(l.hasIcon)
                        l.text:ClearAllPoints()
                        l.text:SetPoint("TOPLEFT", f, "TOPLEFT", SIDE + l.tx, -(y + l.ty + 1))
                        l.text:Show()
                        l.btn.open = l.open
                        l.btn:ClearAllPoints()
                        if l.open then
                            l.btn:SetPoint("TOPLEFT", f, "TOPLEFT", SIDE - 3, -(y + l.ty - 1))
                            l.btn:SetPoint("TOPRIGHT", f, "TOPRIGHT", -(SIDE + NUM_W + (l.boxMains and BOX_W or 0)), -(y + l.ty - 1))
                            l.btn:SetHeight(l.th or 14)
                            l.btn:Show()
                        else
                            l.btn:Hide()
                        end

                        local box = l.boxMains and StepBox(l, f) or l.box
                        if box and l.boxMains then
                            box.mains = l.boxMains
                            box:ClearAllPoints()
                            box:SetPoint("TOPRIGHT", f, "TOPRIGHT", -(SIDE + NUM_W) + 1, -(y + l.ty) + 2)
                            box:SetChecked(true)
                            box:Show()
                        elseif box then
                            box:Hide()
                        end
                    end
                    nums = nums + 1
                    local num = f.stepNums[nums]
                    if not num then
                        num = f:CreateFontString(nil, "OVERLAY", "ForeverDJ_GameFontNormalSmall")
                        num:SetJustifyH("RIGHT")
                        f.stepNums[nums] = num
                    end
                    num:ClearAllPoints()
                    num:SetPoint("TOPRIGHT", f, "TOPRIGHT", -SIDE, -(y + 1))
                    num:SetText(string.format("%02d", s))
                    if pinned then num:SetTextColor(GOLD[1], GOLD[2], GOLD[3]) else num:SetTextColor(GREY[1], GREY[2], GREY[3]) end
                    num:Show()
                    if pinned then
                        f.stepNow:ClearAllPoints()
                        f.stepNow:SetPoint("TOPLEFT", f, "TOPLEFT", SIDE - 6, -(y - 4))
                        f.stepNow:SetPoint("TOPRIGHT", f, "TOPRIGHT", -(SIDE - 6), -(y - 4))
                        f.stepNow:SetHeight(h + 6)
                        f.stepNow:Show()
                        f.stepNowEdge:ClearAllPoints()
                        f.stepNowEdge:SetPoint("TOPLEFT", f.stepNow, "TOPLEFT", 0, 0)
                        f.stepNowEdge:SetPoint("BOTTOMLEFT", f.stepNow, "BOTTOMLEFT", 0, 0)
                        f.stepNowEdge:Show()
                    end
                    y = y + h + (pinned and 12 or 9)
                    shown = shown + 1
                    if pinned and #steps > 1 then

                        local tg = f.stepToggle
                        tg:ClearAllPoints()
                        tg:SetPoint("TOPLEFT", f, "TOPLEFT", SIDE - 2, -(y - 6))
                        tg:SetPoint("TOPRIGHT", f, "TOPRIGHT", -(SIDE - 2), -(y - 6))
                        tg.icon:SetTexture(open and "Interface\\Buttons\\UI-MinusButton-Up" or "Interface\\Buttons\\UI-PlusButton-Up")
                        tg.text:SetText(open and T("ROUTE_STEPS_HIDE") or T("ROUTE_STEPS_MORE", #steps - 1))
                        tg.text:SetTextColor(GREY[1], GREY[2], GREY[3])
                        tg:Show()
                        y = y + (open and 18 or 12)
                    end
                end
            elseif open and not pinned and s - 1 > scroll then
                more = true
            end
        end


        f.stepSkipPool = f.stepSkipPool or {}
        local left = collapsed and {} or RouteLeftOut(name)
        local leftOpen = FDJ.TrackerUntrackedOpen()[name] == true
        y = FDJ.TrackerUntrackedBar(f, y, #left, leftOpen, collapsed)
        local skipUsed = 0
        if leftOpen and not collapsed then
            for _, m in ipairs(left) do
                skipUsed = skipUsed + 1
                local l = f.stepSkipPool[skipUsed]
                if not l then
                    l = {}
                    l.text = f:CreateFontString(nil, "OVERLAY", "ForeverDJ_GameFontHighlightSmall")
                    l.text:SetJustifyH("LEFT")
                    if l.text.SetWordWrap then l.text:SetWordWrap(true) end
                    f.stepSkipPool[skipUsed] = l
                end
                l.text:ClearAllPoints()
                l.text:SetPoint("TOPLEFT", f, "TOPLEFT", SIDE + TEXT_IN, -(y + 1))
                l.text:SetWidth(width - TEXT_IN - NUM_W - BOX_W)
                l.text:SetText("|cffffd100" .. tostring(RowInfo(m.quest, PlayerLevel()).name or m.quest.name) .. "|r")
                l.text:SetTextColor(TODO[1], TODO[2], TODO[3])
                l.text:SetAlpha(0.6)
                l.text:Show()
                local box = StepBox(l, f)
                if box then
                    box.mains = { m }
                    box:ClearAllPoints()
                    box:SetPoint("TOPRIGHT", f, "TOPRIGHT", -(SIDE + NUM_W) + 1, -y + 2)
                    box:SetChecked(false)
                    box:Show()
                end
                y = y + math.max(14, (l.text:GetStringHeight() or 12) + 2) + 4
            end
        end
        for k = skipUsed + 1, #f.stepSkipPool do
            f.stepSkipPool[k].text:Hide()
            if f.stepSkipPool[k].box then f.stepSkipPool[k].box:Hide() end
        end
        for k = used + 1, #f.stepPool do
            f.stepPool[k].text:Hide()
            f.stepPool[k].icon:Hide()
            f.stepPool[k].btn:Hide()
            if f.stepPool[k].box then f.stepPool[k].box:Hide() end
        end
        for k = nums + 1, #f.stepNums do f.stepNums[k]:Hide() end
        for k = seps + 1, #f.stepSeps do f.stepSeps[k]:Hide() end
        f.dockUp:SetShown(not collapsed and scroll > 0)
        f.dockDown:SetShown(not collapsed and more)
        return math.max(COLLAPSED_H, y - 4 + BOTTOM_PAD)
    end
    end
    FDJ.trackerDocker = CreateFrame("Frame")
    FDJ.trackerDocker.wait = 0
    FDJ.trackerDocker:SetScript("OnUpdate", function(self, elapsed)
        self.wait = self.wait - (tonumber(elapsed) or 0)
        if self.wait > 0 then return end
        self.wait = 0.1
        pcall(FDJ.TrackerDockTick)
    end)


    local worker = CreateFrame("Frame")
    worker:Hide()
    worker:SetScript("OnUpdate", function(self)
        self:Hide()
        Refresh()
    end)
    local function Schedule()
        worker:Show()
    end




    local TRACK_MAX = 112


    local function SizeTrackButton(b)
        local text = b.text
        text:SetScale(1)
        local check = b.check:IsShown() and 17 or 0
        local width = (text:GetStringWidth() or 40) + 28 + check
        local scale = 1
        if width > TRACK_MAX then
            scale = math.max(0.8, (TRACK_MAX - 28 - check) / math.max(1, text:GetStringWidth() or 1))
            text:SetScale(scale)
            width = TRACK_MAX
        end
        b:SetWidth(math.max(78, math.ceil(width)))
        text:ClearAllPoints()
        text:SetPoint("CENTER", b, "CENTER", -check / 2 / scale, 0)
        b.check:ClearAllPoints()
        b.check:SetPoint("LEFT", text, "RIGHT", 3, 0)
    end

    function FDJ.UpdateQuestTrackButton(name)
        local journal = _G.ForeverDungeonJournalFrame
        local b = journal and journal.questTrackButton
        if not b then return end
        if FDJ.UpdateRouteButton then FDJ.UpdateRouteButton(name) end
        if not name or #QuestsOf(name) == 0 or not Trackable(name) then
            b.dungeon = nil
            b:Hide()
            Schedule()
            return
        end
        b.dungeon = name

        b:ClearAllPoints()
        local route = journal.questRouteButton
        if route and route:IsShown() then
            b:SetPoint("LEFT", route, "RIGHT", 4, 0)
        else
            b:SetPoint("TOPLEFT", journal.questLeftPanel or b:GetParent(), "TOPLEFT", 10, -30)
        end
        local on = IsTracked(name)
        b:SetText(T(on and "TRACKING" or "TRACK"))
        b.text = b:GetFontString() or b.text
        if b.text then b.text:SetTextColor(1.00, 0.82, 0.27) end
        b.check:SetShown(on)
        if on then b:LockHighlight() else b:UnlockHighlight() end
        SizeTrackButton(b)
        b:Show()
        if b:IsMouseOver() and GameTooltip:IsOwned(b) and b:GetScript("OnEnter") then
            b:GetScript("OnEnter")(b)
        end
        Schedule()
    end




    local function PopOutBeside(f, journal)
        if not f or not journal or not journal:IsShown() then return end
        local js, ts = journal:GetEffectiveScale() or 1, f:GetEffectiveScale() or 1
        local left, right, top = journal:GetLeft(), journal:GetRight(), journal:GetTop()
        if not left or not right or not top or ts == 0 then return end
        left, right, top = left * js / ts, right * js / ts, top * js / ts
        local screen = (UIParent:GetWidth() or 0) * (UIParent:GetEffectiveScale() or 1) / ts
        local x
        if right + 4 + WIDTH <= screen then
            x = right + 4
        elseif left - 4 - WIDTH >= 0 then
            x = left - 4 - WIDTH
        else


            x = screen - WIDTH - 4
        end
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, top - 84 * js / ts)
        SavePosition(f)
    end


    function FDJ.ToggleQuestTracking(name)
        if not name or not (FDJ.DB and FDJ.DB[name]) then return end
        if not Trackable(name) then return end
        local list = TrackedList()
        local on = not IsTracked(name)
        local first = #ShownTracked() == 0
        local topWing = FDJ.TrackerTopWing(name)
        if on then
            list[#list + 1] = name
            if not topWing then FDJ.TrackerAddWings(name) end


            if FDJ.ResetWaypointDone then FDJ.ResetWaypointDone(name) end


            if FDJ.DB[name].questChainPage then
                for _, quest in ipairs(QuestsOf(name)) do
                    if FDJ.QUEST_PREREQ_CHAINS and FDJ.QUEST_PREREQ_CHAINS[quest.id] then ChainsOpen()[quest.id] = true end
                end
            end
        else
            for i = #list, 1, -1 do

                local wing = list[i]
                if wing == name or (topWing == name and FDJ.TRACK_WINGS[wing] == FDJ.TRACK_WINGS[name]) then
                    table.remove(list, i)
                    if wing ~= name then WindowSlots()[wing], Folded()[wing] = nil, nil end
                    FDJ.TrackerWingOpen()[wing] = nil
                end
            end
            WindowSlots()[name] = nil

            ArrowChains()[name] = nil
            Routes()[name] = nil
            for _, wing in ipairs(FDJ.ROUTE_WINGS and FDJ.ROUTE_WINGS[name] or {}) do Routes()[wing] = nil end
        end
        Folded()[name] = nil
        if PlaySound and SOUNDKIT then
            local sound = on and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON or SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF
            if sound then pcall(PlaySound, sound) end
        end
        Refresh()

        local index = on and first and WindowSlots()[name]
        if index and windows[index] and type(Slot(index).left) ~= "number" then
            PopOutBeside(windows[index], _G.ForeverDungeonJournalFrame)
        end
        local journal = _G.ForeverDungeonJournalFrame
        local b = journal and journal.questTrackButton
        if b and b.dungeon then FDJ.UpdateQuestTrackButton(b.dungeon) end
    end






    do

        local wingsText = {
            enUS = "This route includes all Dire Maul wings.",
            deDE = "Diese Route umfasst alle Flügel von Düsterbruch.",
            frFR = "Cet itinéraire comprend toutes les ailes de Haches-Tripes.",
            esES = "Esta ruta incluye todas las alas de La Masacre.",
            itIT = "Questo percorso include tutte le ali di Dire Maul.",
            ptBR = "Esta rota inclui todas as alas de Gládio Cruel.",
            ruRU = "Этот маршрут включает все крылья Забытого города.",
            koKR = "이 경로에는 혈투의 전장의 모든 구역이 포함됩니다.",
            zhCN = "此路线包含厄运之槌的所有区域。",
            zhTW = "此路線包含厄運之槌的所有區域。",
        }
        wingsText.esMX = wingsText.esES
        for locale, text in pairs(wingsText) do
            local t = FDJ.Locales and FDJ.Locales[locale]
            if t and t.ROUTE_WINGS_DIREMAUL == nil then t.ROUTE_WINGS_DIREMAUL = text end
        end
    end
    do
        local strings = {
            enUS = { ROUTE_LOW_ONE = "%s will be skipped because you are too low level (it needs level %d).", ROUTE_LOW_MANY = "These quests will be skipped because you are too low level:", ROUTE_LOW_ASK = "Continue?", ROUTE_LOW_GO = "Continue", ROUTE_LOW_NO = "Decline", ROUTE_LOW_LEVEL = "level %d" },
            deDE = { ROUTE_LOW_ONE = "%s wird übersprungen, weil deine Stufe zu niedrig ist (benötigt Stufe %d).", ROUTE_LOW_MANY = "Diese Quests werden übersprungen, weil deine Stufe zu niedrig ist:", ROUTE_LOW_ASK = "Fortfahren?", ROUTE_LOW_GO = "Fortfahren", ROUTE_LOW_NO = "Ablehnen", ROUTE_LOW_LEVEL = "Stufe %d" },
            frFR = { ROUTE_LOW_ONE = "%s sera ignorée car votre niveau est trop bas (niveau %d requis).", ROUTE_LOW_MANY = "Ces quêtes seront ignorées car votre niveau est trop bas :", ROUTE_LOW_ASK = "Continuer ?", ROUTE_LOW_GO = "Continuer", ROUTE_LOW_NO = "Refuser", ROUTE_LOW_LEVEL = "niveau %d" },
            esES = { ROUTE_LOW_ONE = "%s se omitirá porque tu nivel es demasiado bajo (requiere nivel %d).", ROUTE_LOW_MANY = "Estas misiones se omitirán porque tu nivel es demasiado bajo:", ROUTE_LOW_ASK = "¿Continuar?", ROUTE_LOW_GO = "Continuar", ROUTE_LOW_NO = "Rechazar", ROUTE_LOW_LEVEL = "nivel %d" },
            itIT = { ROUTE_LOW_ONE = "%s verrà saltata perché il tuo livello è troppo basso (richiede il livello %d).", ROUTE_LOW_MANY = "Queste missioni verranno saltate perché il tuo livello è troppo basso:", ROUTE_LOW_ASK = "Continuare?", ROUTE_LOW_GO = "Continua", ROUTE_LOW_NO = "Rifiuta", ROUTE_LOW_LEVEL = "livello %d" },
            ptBR = { ROUTE_LOW_ONE = "%s será ignorada porque seu nível é muito baixo (requer nível %d).", ROUTE_LOW_MANY = "Estas missões serão ignoradas porque seu nível é muito baixo:", ROUTE_LOW_ASK = "Continuar?", ROUTE_LOW_GO = "Continuar", ROUTE_LOW_NO = "Recusar", ROUTE_LOW_LEVEL = "nível %d" },
            ruRU = { ROUTE_LOW_ONE = "Задание «%s» будет пропущено: ваш уровень слишком низкий (нужен %d-й).", ROUTE_LOW_MANY = "Эти задания будут пропущены, потому что ваш уровень слишком низкий:", ROUTE_LOW_ASK = "Продолжить?", ROUTE_LOW_GO = "Продолжить", ROUTE_LOW_NO = "Отказаться", ROUTE_LOW_LEVEL = "уровень %d" },
            koKR = { ROUTE_LOW_ONE = "레벨이 너무 낮아 %s|1을;를; 건너뜁니다 (%d 레벨 필요).", ROUTE_LOW_MANY = "레벨이 너무 낮아 다음 퀘스트를 건너뜁니다:", ROUTE_LOW_ASK = "계속하시겠습니까?", ROUTE_LOW_GO = "계속", ROUTE_LOW_NO = "거절", ROUTE_LOW_LEVEL = "%d 레벨" },
            zhCN = { ROUTE_LOW_ONE = "你的等级太低，将跳过%s（需要%d级）。", ROUTE_LOW_MANY = "你的等级太低，将跳过以下任务：", ROUTE_LOW_ASK = "要继续吗？", ROUTE_LOW_GO = "继续", ROUTE_LOW_NO = "拒绝", ROUTE_LOW_LEVEL = "%d级" },
            zhTW = { ROUTE_LOW_ONE = "你的等級太低，將跳過%s（需要%d級）。", ROUTE_LOW_MANY = "你的等級太低，將跳過以下任務：", ROUTE_LOW_ASK = "要繼續嗎？", ROUTE_LOW_GO = "繼續", ROUTE_LOW_NO = "拒絕", ROUTE_LOW_LEVEL = "%d級" },
        }
        strings.esMX = strings.esES
        for locale, entries in pairs(strings) do
            local t = FDJ.Locales and FDJ.Locales[locale]
            if t then
                for key, value in pairs(entries) do
                    if t[key] == nil then t[key] = value end
                end
            end
        end
    end












    FDJ.RouteNoted = function(spot, d)
        if type(spot) ~= "table" or type(d) ~= "table" or not d.routeNote then return spot end
        local copy = {}
        for k, v in pairs(spot) do copy[k] = v end
        copy.noteKey, copy.noteArg = d.routeNote, d.routeNoteArg
        return copy
    end
    do
        local strings = {
            enUS = "Level %d Elite quest: find a group",
            deDE = "Elite-Quest der Stufe %d: Such dir eine Gruppe",
            frFR = "Quête élite de niveau %d : trouvez un groupe",
            esES = "Misión de élite de nivel %d: busca un grupo",
            itIT = "Missione élite di livello %d: trova un gruppo",
            ptBR = "Missão de elite de nível %d: encontre um grupo",
            ruRU = "Элитное задание %d-го уровня: найдите группу",
            koKR = "%d레벨 정예 퀘스트: 파티를 구하세요",
            zhCN = "%d级精英任务：请找队伍",
            zhTW = "%d級精英任務：請找隊伍",
        }
        strings.esMX = strings.esES
        for locale, text in pairs(strings) do
            local t = FDJ.Locales and FDJ.Locales[locale]
            if t and t.ROUTE_ELITE_GROUP == nil then t.ROUTE_ELITE_GROUP = text end
        end
    end


    do
        local strings = {
            enUS = "He walks along the road between here and 50, 86",
            deDE = "Er läuft die Straße zwischen hier und 50, 86 auf und ab",
            frFR = "Il fait des allers-retours sur la route entre ici et 50, 86",
            esES = "Camina por el camino entre aquí y 50, 86",
            itIT = "Cammina lungo la strada tra qui e 50, 86",
            ptBR = "Ele anda pela estrada entre aqui e 50, 86",
            ruRU = "Он ходит по дороге отсюда до 50, 86",
            koKR = "이곳과 50, 86 사이의 길을 따라 걸어 다닙니다",
            zhCN = "他在这里到50, 86之间的道路上来回走动",
            zhTW = "他在這裡到50, 86之間的道路上來回走動",
        }
        strings.esMX = strings.esES
        for locale, text in pairs(strings) do
            local t = FDJ.Locales and FDJ.Locales[locale]
            if t and t.ROUTE_PARIAH_WALKS == nil then t.ROUTE_PARIAH_WALKS = text end
        end
    end

    do
        local strings = {
            enUS = { "Accept %s", "Turn in %s", "Enter %s", "Next steps (%d)", "Hide the next steps" },
            deDE = { "Nimm %s an", "Gib %s ab", "Betritt %s", "Nächste Schritte (%d)", "Nächste Schritte ausblenden" },
            frFR = { "Acceptez %s", "Rendez %s", "Entrez dans %s", "Étapes suivantes (%d)", "Masquer les étapes suivantes" },
            esES = { "Acepta %s", "Entrega %s", "Entra en %s", "Siguientes pasos (%d)", "Ocultar los siguientes pasos" },
            itIT = { "Accetta %s", "Consegna %s", "Entra in %s", "Passi successivi (%d)", "Nascondi i passi successivi" },
            ptBR = { "Aceite %s", "Entregue %s", "Entre em %s", "Próximas etapas (%d)", "Ocultar as próximas etapas" },
            ruRU = { "Возьмите задание: %s", "Сдайте задание: %s", "Войдите: %s", "Следующие шаги (%d)", "Скрыть следующие шаги" },
            koKR = { "%s 수락", "%s 완료", "%s 입장", "다음 단계 (%d)", "다음 단계 숨기기" },
            zhCN = { "接受%s", "交付%s", "进入%s", "后续步骤（%d）", "隐藏后续步骤" },
            zhTW = { "接受%s", "交付%s", "進入%s", "後續步驟（%d）", "隱藏後續步驟" },
        }
        strings.esMX = strings.esES
        local keys = { "ROUTE_STEP_ACCEPT", "ROUTE_STEP_TURNIN", "ROUTE_STEP_ENTER", "ROUTE_STEPS_MORE", "ROUTE_STEPS_HIDE" }
        for locale, list in pairs(strings) do
            local t = FDJ.Locales and FDJ.Locales[locale]
            if t then
                for i, key in ipairs(keys) do
                    if t[key] == nil then t[key] = list[i] end
                end
            end
        end
    end
    do
        local strings = {
            enUS = { ROUTE_ASK_STEP = "%s has a quest chain with a step inside %s.\n\nDo you want to include the %s step?",
                ROUTE_GROUP_FIRST = "Find a group for %s and do this quest before entering the dungeon",
                ROUTE_GROUP_NOW = "Start looking for a group for %s now: pick up this quest as you go in",
                ROUTE_GROUP_RUNIN = "You can now find the group and complete this quest as you run in" },
            deDE = { ROUTE_ASK_STEP = "%s hat eine Questreihe mit einem Schritt in %s.\n\nMöchtest du den %s-Schritt einschließen?",
                ROUTE_GROUP_FIRST = "Such dir eine Gruppe für %s und erledige diese Quest, bevor du den Dungeon betrittst",
                ROUTE_GROUP_NOW = "Such dir jetzt schon eine Gruppe für %s: Nimm diese Quest an, wenn du hineingehst",
                ROUTE_GROUP_RUNIN = "Du kannst dir jetzt eine Gruppe suchen und diese Quest auf dem Weg hinein erledigen" },
            frFR = { ROUTE_ASK_STEP = "%s a une suite de quêtes avec une étape dans %s.\n\nVoulez-vous inclure l'étape de %s ?",
                ROUTE_GROUP_FIRST = "Trouvez un groupe pour %s et faites cette quête avant d'entrer dans le donjon",
                ROUTE_GROUP_NOW = "Commencez à chercher un groupe pour %s : prenez cette quête en entrant",
                ROUTE_GROUP_RUNIN = "Vous pouvez maintenant trouver un groupe et faire cette quête en entrant" },
            esES = { ROUTE_ASK_STEP = "%s tiene una cadena de misiones con un paso dentro de %s.\n\n¿Quieres incluir el paso de %s?",
                ROUTE_GROUP_FIRST = "Busca un grupo para %s y haz esta misión antes de entrar en la mazmorra",
                ROUTE_GROUP_NOW = "Empieza ya a buscar grupo para %s: recoge esta misión al entrar",
                ROUTE_GROUP_RUNIN = "Ya puedes buscar grupo y completar esta misión al entrar" },
            itIT = { ROUTE_ASK_STEP = "%s ha una catena di missioni con un passo dentro %s.\n\nVuoi includere il passo di %s?",
                ROUTE_GROUP_FIRST = "Trova un gruppo per %s e completa questa missione prima di entrare nella spedizione",
                ROUTE_GROUP_NOW = "Inizia a cercare un gruppo per %s: prendi questa missione mentre entri",
                ROUTE_GROUP_RUNIN = "Ora puoi cercare un gruppo e completare questa missione mentre entri" },
            ptBR = { ROUTE_ASK_STEP = "%s tem uma cadeia de missões com uma etapa dentro de %s.\n\nQuer incluir a etapa de %s?",
                ROUTE_GROUP_FIRST = "Encontre um grupo para %s e faça esta missão antes de entrar na masmorra",
                ROUTE_GROUP_NOW = "Comece a procurar um grupo para %s: pegue esta missão ao entrar",
                ROUTE_GROUP_RUNIN = "Agora você pode procurar um grupo e completar esta missão ao entrar" },
            ruRU = { ROUTE_ASK_STEP = "У задания «%s» есть цепочка с шагом в подземелье «%s».\n\nВключить шаг в «%s»?",
                ROUTE_GROUP_FIRST = "Найдите группу в «%s» и выполните это задание до входа в подземелье",
                ROUTE_GROUP_NOW = "Начните искать группу в «%s» уже сейчас: возьмите это задание у входа",
                ROUTE_GROUP_RUNIN = "Теперь можно искать группу и выполнить это задание по пути внутрь" },
            koKR = { ROUTE_ASK_STEP = "%s 퀘스트는 %s 안에서 진행하는 단계가 있는 연퀘입니다.\n\n%s 단계를 포함하시겠습니까?",
                ROUTE_GROUP_FIRST = "%s 파티를 구하고 던전에 들어가기 전에 이 퀘스트를 하세요",
                ROUTE_GROUP_NOW = "지금 %s 파티를 구하기 시작하세요. 이 퀘스트는 들어가면서 받으세요",
                ROUTE_GROUP_RUNIN = "이제 파티를 구하고, 들어가는 길에 이 퀘스트를 완료하세요" },
            zhCN = { ROUTE_ASK_STEP = "%s的任务链中有一步需要进入%s。\n\n要包含%s这一步吗？",
                ROUTE_GROUP_FIRST = "先组队前往%s，并在进入地下城前完成此任务",
                ROUTE_GROUP_NOW = "现在就开始寻找%s的队伍，进去时顺便接这个任务",
                ROUTE_GROUP_RUNIN = "现在可以找队伍了，进去的路上顺便完成这个任务" },
            zhTW = { ROUTE_ASK_STEP = "%s的任務鏈中有一步需要進入%s。\n\n要包含%s這一步嗎？",
                ROUTE_GROUP_FIRST = "先組隊前往%s，並在進入地城前完成此任務",
                ROUTE_GROUP_NOW = "現在就開始尋找%s的隊伍，進去時順便接這個任務",
                ROUTE_GROUP_RUNIN = "現在可以找隊伍了，進去的路上順便完成這個任務" },
        }
        strings.esMX = strings.esES
        for locale, entries in pairs(strings) do
            local t = FDJ.Locales and FDJ.Locales[locale]
            if t then
                for key, value in pairs(entries) do
                    if t[key] == nil then t[key] = value end
                end
            end
        end
    end




    do
        local strings = {
            enUS = "%s is a step of the %s chain.\n\nDo you want to include the %s chain?",
            deDE = "%s ist ein Schritt der Questreihe %s.\n\nMöchtest du die Questreihe %s einschließen?",
            frFR = "%s est une étape de la suite de quêtes %s.\n\nVoulez-vous inclure la suite de quêtes %s ?",
            esES = "%s es un paso de la cadena de misiones %s.\n\n¿Quieres incluir la cadena de misiones %s?",
            itIT = "%s è un passo della catena di missioni %s.\n\nVuoi includere la catena di missioni %s?",
            ptBR = "%s é uma etapa da cadeia de missões %s.\n\nQuer incluir a cadeia de missões %s?",
            ruRU = "«%s» — шаг цепочки заданий «%s».\n\nВключить цепочку «%s»?",
            koKR = "%s 퀘스트는 %s의 한 단계입니다.\n\n%s 전체를 포함하시겠습니까?",
            zhCN = "%s是%s的一步。\n\n要包含%s吗？",
            zhTW = "%s是%s的一步。\n\n要包含%s嗎？",
        }
        strings.esMX = strings.esES
        for locale, text in pairs(strings) do
            local t = FDJ.Locales and FDJ.Locales[locale]
            if t and t.ROUTE_ASK_CHAIN == nil then t.ROUTE_ASK_CHAIN = text end
        end
    end



    function FDJ.RouteShortWay(name, quest)
        local choice = type(quest) == "table" and quest.routeChoice
        if type(choice) ~= "table" then return false end
        if InLog(choice.via) or TurnedIn(choice.via) then return true end
        local db = CharDB()
        local picked = type(db.routeShort) == "table" and db.routeShort[name]
        return type(picked) == "table" and picked[quest.id] == true or false
    end
    function FDJ.RouteChoiceOpen(quest)
        local choice = type(quest) == "table" and quest.routeChoice
        if type(choice) ~= "table" then return false end
        for _, id in ipairs({ choice.via, choice.replaces }) do
            if InLog(id) or TurnedIn(id) then return false end
        end
        for _, step in ipairs((FDJ.QUEST_PREREQ_CHAINS and FDJ.QUEST_PREREQ_CHAINS[quest.id]) or {}) do
            if type(step) == "table" and step.optional and type(step.id) == "number" and (InLog(step.id) or TurnedIn(step.id)) then return false end
        end
        return true
    end
    function FDJ.RouteAskQuest(name, asked)
        local level = PlayerLevel()











        local function FirstHere(quest)
            local chain = FDJ.QUEST_PREREQ_CHAINS and FDJ.QUEST_PREREQ_CHAINS[quest.id]
            local first = type(chain) == "table" and chain[1]
            if type(first) ~= "table" or type(first.id) ~= "number" or not FDJ.ObjectiveInsideDungeonIn then return false end
            local d = {}
            for k, v in pairs((FDJ.QUEST_PREREQ_DETAILS and FDJ.QUEST_PREREQ_DETAILS[first.id]) or {}) do d[k] = v end
            for k, v in pairs(type(first.details) == "table" and first.details or {}) do d[k] = v end
            d.objectiveInDungeon = nil
            local here = string.lower(name)
            here = (here:match("^(.-):") or here):gsub("^the ", "")
            if type(d.turnin) ~= "string" or not string.lower(d.turnin):find(here, 1, true) then d.turnin = nil end
            return FDJ.ObjectiveInsideDungeonIn(d, name) == true
        end
        for _, quest in ipairs(QuestsOf(name)) do
            local ask = quest.routeAsk

            if type(ask) == "table" and not (asked and asked[quest.id]) and (ask.only == nil or ask.only == name) then
                local done = false
                if C_QuestLog and type(C_QuestLog.IsQuestFlaggedCompleted) == "function" then
                    local ok, v = pcall(C_QuestLog.IsQuestFlaggedCompleted, ask[2])
                    done = ok and v == true
                end
                local info = RowInfo(quest, level)
                if not done and info.state == "todo" and not info.low and not FirstHere(quest) then return quest, info end
            end





            if type(quest.routeChoice) == "table" and not (asked and asked[quest.id]) and FDJ.RouteChoiceOpen(quest) then
                local info = RowInfo(quest, level)
                local first = FDJ.QUEST_PREREQ_DETAILS and FDJ.QUEST_PREREQ_DETAILS[quest.routeChoice.chain]
                local from = first and tonumber(first.requires) or nil
                if info.state == "todo" and (not info.low or (from and level and level >= from)) then return quest, info end
            end
        end
    end
    function FDJ.StartRouteAsking(name, continuing)







        if not continuing then
            local db = CharDB()
            if type(db.routeSkip) == "table" then db.routeSkip[name] = nil end
            if type(db.routeShareSkip) == "table" then db.routeShareSkip[name] = nil end
            if type(db.routeShort) == "table" then db.routeShort[name] = nil end
        end
        FDJ.routeAsked = FDJ.routeAsked or {}
        if not continuing or not FDJ.routeAsked[name] then FDJ.routeAsked[name] = {} end
        local asked = FDJ.routeAsked[name]
        local quest, info = FDJ.RouteAskQuest(name, asked)
        if quest and type(quest.routeChoice) == "table" and StaticPopupDialogs and StaticPopup_Show then

            local choice = quest.routeChoice
            local function Pick(self, data, short)
                local dungeon = data or (self and self.data)
                if not dungeon then return end
                local db = CharDB()
                db.routeShort = type(db.routeShort) == "table" and db.routeShort or {}
                db.routeShort[dungeon] = type(db.routeShort[dungeon]) == "table" and db.routeShort[dungeon] or {}
                db.routeShort[dungeon][quest.id] = short and true or nil
                asked[quest.id] = true
                local function Next() if not RouteOn(dungeon) then FDJ.StartRouteAsking(dungeon, true) end end
                if C_Timer and C_Timer.After then C_Timer.After(0, Next) else Next() end
            end
            StaticPopupDialogs.FDJ_ROUTE_CHOICE = {
                text = "%s",
                button1 = T(choice.yes),
                button2 = T(choice.no),
                OnAccept = function(self, data) Pick(self, data, false) end,
                OnCancel = function(self, data, reason)
                    if reason == "clicked" or reason == nil then Pick(self, data, true) end
                end,
                timeout = 0,
                whileDead = true,
                hideOnEscape = false,
                preferredIndex = 3,
            }
            local chainName = Field(choice.chain, "name", "")
            local question = T(choice.key, "|cffffd100" .. tostring(info.name or quest.name) .. "|r", "|cffffd100" .. tostring(chainName) .. "|r")
            local popup = StaticPopup_Show("FDJ_ROUTE_CHOICE", question)
            if popup then popup.data = name return end
        elseif quest and StaticPopupDialogs and StaticPopup_Show then
            local other = quest.routeAsk[1] or ""
            if FDJ.LocalizeDungeonName and other ~= "" then other = FDJ.LocalizeDungeonName(other) or other end
            local function Go(self, data, include)
                local dungeon = data or (self and self.data)
                if not dungeon then return end
                RouteSkips(dungeon)[quest.id] = (not include) and true or nil
                asked[quest.id] = true



                local key = type(quest.routeAsk) == "table" and quest.routeAsk.chainKey or nil
                if key then
                    for _, other in ipairs(QuestsOf(dungeon)) do
                        if other ~= quest and type(other.routeAsk) == "table" and other.routeAsk.chainKey == key and other.id then
                            RouteSkips(dungeon)[other.id] = (not include) and true or nil
                            asked[other.id] = true
                        end
                    end
                end

                local function Next() if not RouteOn(dungeon) then FDJ.StartRouteAsking(dungeon, true) end end
                if C_Timer and C_Timer.After then C_Timer.After(0, Next) else Next() end
            end
            StaticPopupDialogs.FDJ_ROUTE_ASK = {
                text = "%s",
                button1 = YES or "Yes",
                button2 = NO or "No",
                OnAccept = function(self, data) Go(self, data, true) end,
                OnCancel = function(self, data, reason)
                    if reason == "clicked" or reason == nil then Go(self, data, false) end
                end,
                timeout = 0,
                whileDead = true,
                hideOnEscape = false,
                preferredIndex = 3,
            }
            local question
            if quest.routeAsk.chainKey then






                local chain = T(quest.routeAsk.chainKey)
                question = T("ROUTE_ASK_CHAIN", "|cffffd100" .. tostring(info.name or quest.name) .. "|r", chain, chain)
            else
                question = T("ROUTE_ASK_STEP", "|cffffd100" .. tostring(info.name or quest.name) .. "|r", other, other)
            end
            local popup = StaticPopup_Show("FDJ_ROUTE_ASK", question)
            if popup then popup.data = name return end
        end
        if continuing and RouteOn(name) then return end
        return FDJ.StartRoute(name)
    end
    function FDJ.ToggleRoute(name, told)
        if not name or not RouteAllowed(name) then return end


        local wings = FDJ.ROUTE_WINGS and FDJ.ROUTE_WINGS[name] or { name }
        local function StartAll()
            for _, wing in ipairs(wings) do
                if RouteAllowed(wing) and not RouteOn(wing) then FDJ.StartRouteAsking(wing) end
            end
        end
        local anyOn = RouteOn(name)
        for _, wing in ipairs(wings) do
            if RouteOn(wing) then anyOn = true end
        end
        if not anyOn then


            if wings.popupKey and not told and StaticPopupDialogs and StaticPopup_Show then
                StaticPopupDialogs.FDJ_ROUTE_WINGS = {
                    text = "%s",
                    button1 = OKAY or "Okay",
                    OnAccept = function(self, data)
                        local dungeon = data or (self and self.data)
                        if dungeon then FDJ.ToggleRoute(dungeon, true) end
                    end,
                    OnCancel = function(self, data, reason)
                        local dungeon = data or (self and self.data)
                        if dungeon and reason ~= "override" and reason ~= "timeout" then FDJ.ToggleRoute(dungeon, true) end
                    end,
                    timeout = 0,
                    whileDead = true,
                    hideOnEscape = true,
                    preferredIndex = 3,
                }
                local popup = StaticPopup_Show("FDJ_ROUTE_WINGS", T(wings.popupKey))
                if popup then popup.data = name return end
            end
            local low, lowSeen = {}, {}
            for _, wing in ipairs(wings) do
                for _, q in ipairs(FDJ.RouteTooLow and RouteAllowed(wing) and FDJ.RouteTooLow(wing) or {}) do
                    if not lowSeen[q.name] then lowSeen[q.name] = true; low[#low + 1] = q end
                end
            end
            if #low > 0 and StaticPopupDialogs and StaticPopup_Show then
                local text
                if #low == 1 then
                    text = T("ROUTE_LOW_ONE", "|cffffd100" .. tostring(low[1].name) .. "|r", low[1].level)
                else
                    local lines = {}
                    for i, q in ipairs(low) do
                        lines[i] = "|cffffd100" .. tostring(q.name) .. "|r  |cff9d9d9d(" .. T("ROUTE_LOW_LEVEL", q.level) .. ")|r"
                    end
                    text = T("ROUTE_LOW_MANY") .. "\n\n" .. table.concat(lines, "\n")
                end
                StaticPopupDialogs.FDJ_ROUTE_LOW = {
                    text = "%s",
                    button1 = T("ROUTE_LOW_GO"),
                    button2 = T("ROUTE_LOW_NO"),
                    OnAccept = function(self, data)
                        local dungeon = data or (self and self.data)
                        local all = dungeon and FDJ.ROUTE_WINGS and FDJ.ROUTE_WINGS[dungeon] or { dungeon }
                        for _, wing in ipairs(all) do
                            if wing and RouteAllowed(wing) and not RouteOn(wing) and FDJ.StartRouteAsking then FDJ.StartRouteAsking(wing) end
                        end
                    end,
                    timeout = 0,
                    whileDead = true,
                    hideOnEscape = true,
                    preferredIndex = 3,
                }
                local popup = StaticPopup_Show("FDJ_ROUTE_LOW", text .. "\n\n" .. T("ROUTE_LOW_ASK"))
                if popup then popup.data = name return end
            end
            return StartAll()
        end
        FDJ.StopRoute(name)
    end
    function FDJ.RouteOnlyOne(name)
        local keep = { [name] = true }
        for _, wing in ipairs(FDJ.ROUTE_WINGS and FDJ.ROUTE_WINGS[name] or {}) do keep[wing] = true end
        local routes, off = Routes(), {}
        for other in pairs(routes) do
            if not keep[other] then off[#off + 1] = other end
        end





        local list = TrackedList()
        for _, other in ipairs(off) do
            routes[other] = nil
            routeHeading[other], routeState[other] = nil, nil
            FDJ.RouteCommit.Store()[other] = nil


            local wings = FDJ.TRACK_WINGS[other]
            if not wings or FDJ.TRACK_WINGS[name] ~= wings then
                for i = #list, 1, -1 do
                    local gone = list[i]
                    if gone == other or (wings and FDJ.TRACK_WINGS[gone] == wings) then
                        table.remove(list, i)
                        WindowSlots()[gone], Folded()[gone], FDJ.TrackerWingOpen()[gone] = nil, nil, nil
                    end
                end
                ArrowChains()[other] = nil
            end
        end
        return #off
    end


    do
        local login = CreateFrame("Frame")
        login:RegisterEvent("PLAYER_LOGIN")
        login:SetScript("OnEvent", function()
            local names = {}
            for other, on in pairs(Routes()) do if on then names[#names + 1] = other end end
            table.sort(names)
            if names[1] and FDJ.RouteOnlyOne(names[1]) > 0 and FDJ.RouteGroupReset then FDJ.RouteGroupReset() end
        end)
    end
    function FDJ.StartRoute(name)
        if not name or not RouteAllowed(name) or RouteOn(name) then return end
        do




            FDJ.RouteOnlyOne(name)
            Routes()[name] = true
            routeHeading[name], routeState[name] = nil, nil
            FDJ.RouteCommit.Store()[name] = nil
            if FDJ.ResetWaypointDone then FDJ.ResetWaypointDone(name) end
            if FDJ.RouteGroupReset then FDJ.RouteGroupReset() end
            CharDB().routeFlightSkip = nil
            CharDB().routeCrumbPassed = nil
            if not IsTracked(name) then
                FDJ.ToggleQuestTracking(name)
            else
                if PlaySound and SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON then pcall(PlaySound, SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON) end
                Refresh()
            end
        end
        local journal = _G.ForeverDungeonJournalFrame
        local b = journal and journal.questTrackButton
        if b and b.dungeon then FDJ.UpdateQuestTrackButton(b.dungeon) end
    end
    function FDJ.StopRoute(name)
        if not name then return end
        do

            for _, wing in ipairs(FDJ.ROUTE_WINGS and FDJ.ROUTE_WINGS[name] or {}) do
                Routes()[wing] = nil
                routeHeading[wing] = nil
            end
            Routes()[name] = nil
            routeHeading[name] = nil
            FDJ.RouteCommit.Store()[name] = nil
            if FDJ.RouteGroupReset then FDJ.RouteGroupReset() end
            if PlaySound and SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF then pcall(PlaySound, SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF) end
            Refresh()
        end
        local journal = _G.ForeverDungeonJournalFrame
        local b = journal and journal.questTrackButton
        if b and b.dungeon then FDJ.UpdateQuestTrackButton(b.dungeon) end
    end
    local function UpdateRouteButton(name)
        local journal = _G.ForeverDungeonJournalFrame
        local b = journal and journal.questRouteButton
        if not b then return end
        if not name or not RouteAllowed(name) or #QuestsOf(name) == 0 then
            b.dungeon = nil
            b:Hide()
            return
        end
        b.dungeon = name
        local on = RouteOn(name)

        b.on = on and true or false
        if on then
            b:SetBackdropColor(0.42, 0.27, 0.03, 0.95)
            b:SetBackdropBorderColor(1.00, 0.95, 0.55, 1)
        else
            b:SetBackdropColor(0, 0, 0, 0.88)
            b:SetBackdropBorderColor(1.00, 0.82, 0.10, 1)
        end
        b:Show()
    end
    FDJ.UpdateRouteButton = UpdateRouteButton
    local function CreateRouteButton(journal, questLeft, trackButton)
        if journal.questRouteButton then return end








        local b = CreateFrame("Button", nil, questLeft, "BackdropTemplate")
        journal.questRouteButton = b



        b:SetSize(29, 29)
        b:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8X8",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            edgeSize = 10,
            insets = { left = 3, right = 3, top = 3, bottom = 3 },
        })
        b:SetBackdropColor(0, 0, 0, 0.88)
        b:SetBackdropBorderColor(1.00, 0.82, 0.10, 1)
        b.icon = b:CreateTexture(nil, "ARTWORK")
        if b.icon:SetTexture("Interface\\AddOns\\ForeverDungeonJournal\\Media\\RouteButtonArrow") == false then
            b.icon:SetTexture("Interface\\AddOns\\ForeverDungeonJournal\\Media\\WaypointArrow")
        end
        b.icon:SetSize(25, 25)
        b.icon:SetPoint("CENTER", 0, 0)
        b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
        local hl = b:GetHighlightTexture()
        if hl then hl:ClearAllPoints() hl:SetPoint("TOPLEFT", 3, -3) hl:SetPoint("BOTTOMRIGHT", -3, 3) end
        b:SetScript("OnMouseDown", function(self) self.fdjPress = true self.icon:SetPoint("CENTER", 1, -1) end)
        b:SetScript("OnMouseUp", function(self) self.fdjPress = false self.icon:SetPoint("CENTER", 0, 0) end)
        b:SetPoint("TOPLEFT", questLeft, "TOPLEFT", 10, -27)

        b.shine = b:CreateTexture(nil, "OVERLAY")
        b.shine:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
        b.shine:SetBlendMode("ADD")
        b.shine:SetVertexColor(1.00, 0.85, 0.25)
        b.shine:SetSize(56, 56)
        b.shine:SetPoint("CENTER", 0, 0)
        b.shine:Hide()









        local JIGGLE, REST = 0.6, 2.0
        b.sparkles = {}
        for i = 1, 5 do
            local sp = b:CreateTexture(nil, "OVERLAY", nil, 7)
            sp:SetTexture("Interface\\Cooldown\\star4")
            sp:SetBlendMode("ADD")
            sp:SetVertexColor(1.00, 0.88, 0.35)
            sp:Hide()
            b.sparkles[i] = sp
        end
        local function Seen()
            return type(ForeverDungeonJournalDB) == "table" and ForeverDungeonJournalDB.routeArrowPicked == true
        end
        local function StillArrow(self)
            self.icon:SetPoint("CENTER", self.fdjPress and 1 or 0, self.fdjPress and -1 or 0)
            for _, sp in ipairs(self.sparkles) do sp:Hide() end
        end
        local function Burst(self)
            for i, sp in ipairs(self.sparkles) do
                local angle = (i / #self.sparkles) * 2 * math.pi + math.random() * 0.9
                sp.fdjAngle = angle
                sp.fdjDelay = (i - 1) * 0.06
                sp.fdjFrom = 15 + math.random() * 3
            end
        end
        b:SetScript("OnUpdate", function(self, elapsed)
            if Seen() then
                if self.shine:IsShown() then self.shine:Hide() end
                if self.fdjJiggling ~= false then self.fdjJiggling = false StillArrow(self) end
                return
            end
            self.shineT = (self.shineT or 0) + elapsed
            self.shine:SetAlpha(0.35 + 0.65 * (0.5 + 0.5 * math.sin(self.shineT * 3.5)))
            if not self.shine:IsShown() then self.shine:Show() end

            local cycle = self.shineT % (JIGGLE + REST)
            if cycle < JIGGLE then
                if not self.fdjJiggling then self.fdjJiggling = true Burst(self) end
                local dx = 3.5 * math.sin(cycle * 2 * math.pi * 5) * (1 - cycle / JIGGLE)
                self.icon:SetPoint("CENTER", dx + (self.fdjPress and 1 or 0), self.fdjPress and -1 or 0)
                for _, sp in ipairs(self.sparkles) do
                    local t = cycle - (sp.fdjDelay or 0)
                    if t > 0 and t < 0.55 then
                        local k = t / 0.55
                        local r = (sp.fdjFrom or 15) + 7 * k
                        local size = 6 + 10 * math.sin(k * math.pi)
                        sp:SetSize(size, size)
                        sp:ClearAllPoints()
                        sp:SetPoint("CENTER", self, "CENTER", math.cos(sp.fdjAngle) * r, math.sin(sp.fdjAngle) * r)
                        sp:SetAlpha(1 - k * k)
                        sp:Show()
                    else
                        sp:Hide()
                    end
                end
            elseif self.fdjJiggling then
                self.fdjJiggling = nil
                StillArrow(self)
            end
        end)
        b:SetScript("OnClick", function(self)
            if type(ForeverDungeonJournalDB) == "table" then
                ForeverDungeonJournalDB.routeArrowSeen = true
                ForeverDungeonJournalDB.routeArrowPicked = true
            end
            self.shine:Hide()
            StillArrow(self)
            if self.dungeon then FDJ.ToggleRoute(self.dungeon) end
        end)
        b:SetScript("OnEnter", function(self)
            if self.on then self:SetBackdropBorderColor(1, 1, 0.8, 1) else self:SetBackdropBorderColor(1.00, 0.95, 0.55, 1) end
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            local on = self.dungeon and RouteOn(self.dungeon)





            if not on then
                GameTooltip:SetText(T("ROUTE_TIP"), 1, 1, 1, 1, true)
            else
                GameTooltip:SetText(T("ROUTE_STOP"), 1, 0.82, 0)

                local order = FDJ.RouteStops and FDJ.RouteStops(self.dungeon) or RoutePlan(self.dungeon)
                if #order == 0 then
                    GameTooltip:AddLine(T("ROUTE_NONE"), 1, 1, 1, true)
                else
                    GameTooltip:AddLine(T("ROUTE_NEXT"), 1, 1, 1)
                    for i, stop in ipairs(order) do
                        local where = type(stop.spot.label) == "string" and stop.spot.label or ""
                        local icon = stop.entrance and "" or ("|T" .. (stop.turnIn and ICON_LOG or ICON_TODO) .. ":0|t ")
                        GameTooltip:AddLine(i .. ". " .. icon .. (stop.title or "") .. (where ~= "" and ("  |cff9d9d9d" .. where .. "|r") or ""), 1.00, 0.82, 0.27, true)
                    end
                end
            end
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function(self)
            if self.on then self:SetBackdropBorderColor(1.00, 0.95, 0.55, 1) else self:SetBackdropBorderColor(1.00, 0.82, 0.10, 1) end
            GameTooltip:Hide()
        end)
        b:Hide()
    end

    if C_Timer and C_Timer.NewTicker then
        C_Timer.NewTicker(5, function()
            for name, on in pairs(Routes()) do
                if on and RouteOn(name) then
                    pcall(FDJ.FollowRoutes)
                    return
                end
            end
        end)
    end




    function FDJ.CreateQuestTrackButton(journal, questLeft)
        if not journal or not questLeft or journal.questTrackButton then return end
        local b = CreateFrame("Button", nil, questLeft, "UIPanelButtonTemplate")
        FDJ.OwnFonts(b)
        journal.questTrackButton = b


        b:SetSize(80, 22)
        b:SetText(T("TRACK"))

        if b.SetNormalFontObject then b:SetNormalFontObject("ForeverDJ_GameFontNormal") end
        if b.SetHighlightFontObject then b:SetHighlightFontObject("ForeverDJ_GameFontNormal") end
        if b.SetDisabledFontObject then b:SetDisabledFontObject("ForeverDJ_GameFontNormal") end
        b.text = b:GetFontString()
        if b.text then b.text:SetTextColor(1.00, 0.82, 0.27) end
        b.check = b:CreateTexture(nil, "OVERLAY")
        b.check:SetSize(14, 14)
        b.check:SetTexture(ICON_DONE)
        b.check:Hide()
        b:SetPoint("TOPLEFT", questLeft, "TOPLEFT", 10, -30)
        b:SetScript("OnClick", function(self)
            if self.dungeon then FDJ.ToggleQuestTracking(self.dungeon) end
        end)
        b:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            if self.dungeon and IsTracked(self.dungeon) then
                GameTooltip:SetText(T("TRACK_STOP"), 1, 1, 1)
            else
                GameTooltip:SetText(T("TRACK"), 1, 0.82, 0)
                GameTooltip:AddLine(T("TRACK_TIP"), 1, 1, 1, true)
            end
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
        b:Hide()
        CreateRouteButton(journal, questLeft, b)
    end





    local function ShowTurnIn(quest, title)
        local spot = TurnInSpot(quest)
        if spot then
            local show = FDJ.MapMarkers and FDJ.MapMarkers.ShowRecordedLocationOnMap
            if not show then return end
            spot = (FDJ.LocalizeMapLocation and FDJ.LocalizeMapLocation(spot)) or spot
            FDJ.pendingMarkerQuestTitle = title
            FDJ.pendingMarkerTurnIn = true
            FDJ.pendingMarkerQuestID = type(quest) == "table" and quest.id or nil
            show(spot, spot.label)
            return
        end
        local inside = DungeonTurnIn(quest)
        if inside and FDJ.ShowTurnInOnDungeonMap and ShowJournal() then
            FDJ.ShowTurnInOnDungeonMap(inside.dungeon, inside.spot, title, quest.id)
        end
    end

    function FDJ.CreateTurnInButton(parent, size)


        local okB, made = pcall(CreateFrame, "Button", nil, parent, "InsecureActionButtonTemplate")
        local b = okB and made or CreateFrame("Button", nil, parent)
        b._fdjCanTarget = (okB and made) and true or false
        if b._fdjCanTarget then b:SetAttribute("useOnKeyDown", false) end
        b:SetSize(size, size)
        b:RegisterForClicks("LeftButtonUp")
        if HasQuestButton() then
            local button = CreateFrame("Frame", nil, b)
            b.button = button
            button:SetSize(size, size)
            button:SetPoint("CENTER", b, "CENTER", 0, 0)
            button.ring = button:CreateTexture(nil, "ARTWORK")
            button.ring:SetAtlas(POI_RING)
            button.ring:SetSize(size, size)
            button.ring:SetPoint("CENTER")
            button.lit = button:CreateTexture(nil, "OVERLAY")
            button.lit:SetAtlas(POI_LIT)
            button.lit:SetBlendMode("ADD")
            button.lit:SetSize(size, size)
            button.lit:SetPoint("CENTER")
            button.lit:Hide()
            button.display = CreateFrame("Frame", nil, button)
            button.display:SetSize(size, size)
            button.display:SetFrameLevel(button:GetFrameLevel() + 1)
            button.icon = button.display:CreateTexture(nil, "ARTWORK")
            button.icon:SetAtlas(POI_TURN_IN)
            button.icon:SetSize(size, size)
            button.icon:SetPoint("CENTER")



            local sharp = button:CreateTexture(nil, "ARTWORK", nil, 1)
            if sharp:SetTexture(TURN_IN_ART, nil, nil, "TRILINEAR") ~= false then
                sharp:SetSize(size, size)
                b.sharp = sharp
                button.ring:Hide()
                button.icon:Hide()
            else
                sharp:Hide()
            end
            PressMark(b, false)
        else
            b.icon = b:CreateTexture(nil, "ARTWORK")
            b.icon:SetAllPoints()
            b.icon:SetTexture(ICON_LOG)
            local glow = b:CreateTexture(nil, "HIGHLIGHT")
            glow:SetAllPoints()
            glow:SetTexture(ICON_LOG)
            glow:SetBlendMode("ADD")
        end
        b:SetScript("OnMouseDown", function(self, mouse)
            if mouse == "LeftButton" then PressMark(self, true) end
        end)
        b:SetScript("OnMouseUp", function(self) PressMark(self, false) end)
        b:SetScript("OnEnter", function(self)
            if not self.quest then return end
            local configure = FDJ.MapMarkers and FDJ.MapMarkers.ConfigureTargetAndMarkAction
            if configure then configure(self, TurnInSpot(self.quest), true) end
            if self.button then self.button.lit:Show() end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(T("SHOW_TURN_IN"), 1, 0.82, 0)
            local where = Field(self.quest.id, "turnin", self.quest.turnin)
            if type(where) == "string" and where ~= "" then GameTooltip:AddLine(where, 1, 1, 1, true) end
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function(self)
            if self.button then self.button.lit:Hide() end
            GameTooltip:Hide()
        end)

        b.fdjClick = function(self)
            if self.quest then ShowTurnIn(self.quest, self.title) end
        end
        b:SetScript(b._fdjCanTarget and "PostClick" or "OnClick", b.fdjClick)
        b:Hide()
        return b
    end








    function FDJ.CreatePickUpButton(parent, size)
        local b = FDJ.CreateTurnInButton(parent, size)
        local art = "Interface\\AddOns\\ForeverDungeonJournal\\Media\\PickUpMark"
        if b.sharp then
            if b.sharp:SetTexture(art, nil, nil, "TRILINEAR") == false then
                b.sharp:SetTexture(ICON_TODO)
                b.sharp:SetSize(size * 0.62, size * 0.62)
                if b.button and b.button.ring then b.button.ring:Show() end
                b.fdjSmallMark = true
            end
        elseif b.button and b.button.icon then
            local t = b.button.icon
            if t:SetTexture(art, nil, nil, "TRILINEAR") == false then t:SetTexture(ICON_TODO) end
        elseif b.icon then
            b.icon:SetTexture(ICON_TODO)
        end
        b:SetScript("OnEnter", function(self)
            if not self.quest then return end
            if self.button then self.button.lit:Show() end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")


            local onMap = FDJ.PickUpOnMapSpot and FDJ.PickUpOnMapSpot(self.quest)
            local step = FDJ.NextChainStep and FDJ.NextChainStep(self.quest)

            GameTooltip:SetText(T(step and "SHOW_QUEST_CHAIN" or (onMap and "PICKUP_ON_MAP" or "PICKUP_HOW")), 1, 0.82, 0)
            if onMap then
                local where = Field(self.quest.id, "pickup", self.quest.pickup)
                if type(where) == "string" and where ~= "" then GameTooltip:AddLine(where, 1, 1, 1, true) end
                if step then
                    GameTooltip:AddLine(T("PICKUP_CHAIN_FIRST", Field(step.id, "name", step.name) or "?"), 1, 1, 1, true)
                end
            elseif step then
                GameTooltip:AddLine(T("PICKUP_CHAIN_FIRST", Field(step.id, "name", step.name) or "?"), 1, 1, 1, true)
            else
                local where = Field(self.quest.id, "pickup", self.quest.pickup)
                if type(where) == "string" and where ~= "" then GameTooltip:AddLine(where, 1, 1, 1, true) end
            end
            GameTooltip:Show()
        end)
        b.fdjClick = function(self)
            if self.quest and FDJ.ShowHowToPickUp then FDJ.ShowHowToPickUp(self.quest, self.dungeon) end
        end
        b:SetScript(b._fdjCanTarget and "PostClick" or "OnClick", b.fdjClick)
        return b
    end

    function FDJ.SetPickUpButton(b, quest, title, dungeon)
        if not b then return end
        b.quest, b.title, b.dungeon = quest or nil, title, dungeon
        if not quest then
            b:Hide()
            return
        end
        b:EnableMouse(true)
        if b.button then
            PressMark(b, false)
            b.button.lit:Hide()
        end
        if b.fdjSmallMark and b.sharp then b.sharp:SetSize(b:GetWidth() * 0.62, b:GetHeight() * 0.62) end
        b:Show()
    end



    function FDJ.StepMarkSize()
        return 24
    end
    function FDJ.ResizeTurnInButton(b, size)
        if not b or not size then return end
        b:SetSize(size, size)
        local button = b.button
        if button then
            button:SetSize(size, size)
            if button.ring then button.ring:SetSize(size, size) end
            if button.lit then button.lit:SetSize(size, size) end
            if button.display then button.display:SetSize(size, size) end
            if button.icon then button.icon:SetSize(size, size) end
        end
        if b.sharp then b.sharp:SetSize(size, size) end
    end




    function FDJ.TurnInSpotFor(quest)
        if type(quest) ~= "table" then return nil end
        return TurnInSpot(quest)
    end



    function FDJ.SetTurnInButton(b, quest, title)
        if not b then return end
        b.quest, b.title = quest or nil, title
        if not quest then
            b:Hide()
            return
        end
        b:EnableMouse(TurnInSpot(quest) ~= nil or DungeonTurnIn(quest) ~= nil)
        if b.button then
            PressMark(b, false)
            b.button.lit:Hide()
        end
        b:Show()
    end


    local events = CreateFrame("Frame")
    for _, event in ipairs({ "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "QUEST_LOG_UPDATE",
        "QUEST_ACCEPTED", "QUEST_REMOVED", "QUEST_TURNED_IN", "UNIT_QUEST_LOG_CHANGED",
        "PLAYER_LEVEL_UP", "QUEST_DATA_LOAD_RESULT", "BAG_UPDATE_DELAYED", "QUEST_DETAIL", "UNIT_AURA" }) do
        pcall(events.RegisterEvent, events, event)
    end
    events:SetScript("OnEvent", function(_, event, unit)
        if event == "UNIT_QUEST_LOG_CHANGED" and unit ~= "player" then return end

        if event == "UNIT_AURA" and (unit ~= "player" or not (FDJ.AuraReadyChanged and FDJ.AuraReadyChanged())) then return end
        if event == "QUEST_DETAIL" then

            local want = FDJ.trackerAcceptQuest
            FDJ.trackerAcceptQuest = nil
            if want and GetTime and GetTime() - want.at < 5 and type(GetQuestID) == "function"
                and GetQuestID() == want.id and type(AcceptQuest) == "function" then
                AcceptQuest()
            end
            return
        end
        Schedule()
    end)


    for _, key in ipairs({ "SetLanguage", "SetJournalMode" }) do
        local original = FDJ[key]
        if type(original) == "function" then
            FDJ[key] = function(...)
                local a, b, c = original(...)
                Schedule()
                return a, b, c
            end
        end
    end
end




do
    local PAGE = FDJ.MALLET_PAGE
    if PAGE and FDJ.DB and FDJ.DB[PAGE] then
        local baseName = FDJ.LocalizeDungeonName
        FDJ.LocalizeDungeonName = function(name, ...)
            if name == PAGE and FDJ.CanUseClientLocalizedText and FDJ.CanUseClientLocalizedText() then
                local get = (C_Item and C_Item.GetItemNameByID) or GetItemInfo
                if type(get) == "function" then
                    local ok, itemName = pcall(get, 9240)
                    if ok and type(itemName) == "string" and itemName ~= ""
                        and not (type(issecretvalue) == "function" and issecretvalue(itemName)) then
                        return itemName
                    end
                end
            end
            if baseName then return baseName(name, ...) end
            return name
        end
    end
end










;(function()
    do
        local strings = {
            enUS = "Requires %s", deDE = "Benötigt %s", frFR = "Requiert %s", esES = "Requiere %s",
            itIT = "Richiede %s", ptBR = "Requer %s", ruRU = "Требуется отношение «%s»",
            koKR = "평판 필요: %s", zhCN = "需要声望：%s", zhTW = "需要聲望：%s",
        }
        strings.esMX = strings.esES
        for locale, text in pairs(strings) do
            local t = FDJ.Locales and FDJ.Locales[locale]
            if t and t.REP_REQUIRES_ONLY == nil then t.REP_REQUIRES_ONLY = text end
        end
    end
    local STANDING_EN = { "Hated", "Hostile", "Unfriendly", "Neutral", "Friendly", "Honored", "Revered", "Exalted" }
    local COLORS = {
        { 0.80, 0.30, 0.22 }, { 0.80, 0.30, 0.22 }, { 0.75, 0.27, 0.00 }, { 0.90, 0.70, 0.00 },
        { 0.00, 0.60, 0.10 }, { 0.00, 0.60, 0.10 }, { 0.00, 0.60, 0.10 }, { 0.00, 0.60, 0.10 },
    }
    local function Secret(v) return type(issecretvalue) == "function" and issecretvalue(v) end
    local function Label(n)
        local sex = 2
        if type(UnitSex) == "function" then local ok, v = pcall(UnitSex, "player") if ok and tonumber(v) then sex = v end end
        if type(GetText) == "function" then
            local ok, text = pcall(GetText, "FACTION_STANDING_LABEL" .. n, sex)
            if ok and type(text) == "string" and text ~= "" and not text:find("^FACTION_STANDING") then return text end
        end
        local g = _G["FACTION_STANDING_LABEL" .. n]
        return (type(g) == "string" and g ~= "") and g or STANDING_EN[n] or "?"
    end
    local function Color(n)
        local c = type(FACTION_BAR_COLORS) == "table" and FACTION_BAR_COLORS[n]
        if type(c) == "table" and tonumber(c.r) then return c.r, c.g, c.b end
        c = COLORS[n] or COLORS[4]
        return c[1], c[2], c[3]
    end


    local function Standing(factionID)
        if C_Reputation and type(C_Reputation.GetFactionDataByID) == "function" then
            local ok, d = pcall(C_Reputation.GetFactionDataByID, factionID)
            if ok and type(d) == "table" and tonumber(d.reaction) and not Secret(d.reaction) then
                local low, high, cur = tonumber(d.currentReactionThreshold) or 0, tonumber(d.nextReactionThreshold) or 0, tonumber(d.currentStanding) or 0
                return d.name, d.reaction, cur - low, high - low
            end
        end
        if type(GetFactionInfoByID) == "function" then
            local ok, name, _, standing, low, high, value = pcall(GetFactionInfoByID, factionID)
            if ok and tonumber(standing) and not Secret(standing) then
                return name, standing, (tonumber(value) or 0) - (tonumber(low) or 0), (tonumber(high) or 0) - (tonumber(low) or 0)
            end
        end
        return nil
    end
    local function Row(journal, i)
        journal.fdjRepRows = journal.fdjRepRows or {}
        local row = journal.fdjRepRows[i]
        if row then return row end
        local parent = journal.questDetailContent
        row = {}
        row.text = parent:CreateFontString(nil, "OVERLAY", "ForeverDJ_GameFontNormal")
        row.text:SetJustifyH("LEFT")
        local bar = CreateFrame("StatusBar", nil, parent)
        bar:SetSize(230, 16)
        bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
        bar:SetMinMaxValues(0, 1)
        bar.bg = bar:CreateTexture(nil, "BACKGROUND")
        bar.bg:SetAllPoints()
        bar.bg:SetColorTexture(0, 0, 0, 0.55)

        for _, side in ipairs({ { "TOPLEFT", "TOPRIGHT", 0, 1 }, { "BOTTOMLEFT", "BOTTOMRIGHT", 0, -1 } }) do
            local line = bar:CreateTexture(nil, "BORDER")
            line:SetColorTexture(0.12, 0.08, 0.03, 1)
            line:SetPoint(side[1], bar, side[1], -1, side[4])
            line:SetPoint(side[2], bar, side[2], 1, side[4])
            line:SetHeight(1)
        end
        for _, side in ipairs({ { "TOPLEFT", "BOTTOMLEFT", -1 }, { "TOPRIGHT", "BOTTOMRIGHT", 1 } }) do
            local line = bar:CreateTexture(nil, "BORDER")
            line:SetColorTexture(0.12, 0.08, 0.03, 1)
            line:SetPoint(side[1], bar, side[1], side[3], 1)
            line:SetPoint(side[2], bar, side[2], side[3], -1)
            line:SetWidth(1)
        end
        bar.label = bar:CreateFontString(nil, "OVERLAY", "ForeverDJ_GameFontHighlightSmall")
        bar.label:SetPoint("CENTER", bar, "CENTER", 0, 0)
        row.bar = bar
        journal.fdjRepRows[i] = row
        return row
    end
    function FDJ.PlaceRepNeeds(quest, cursorY)
        local journal = _G.ForeverDungeonJournalFrame
        if not (journal and journal.questDetailContent) then return cursorY end
        local needs = type(quest) == "table" and type(quest.repNeeds) == "table" and quest.repNeeds or {}
        local shown = 0
        for i, need in ipairs(needs) do
            local factionID, want = tonumber(need.faction), tonumber(need.standing) or 4
            if factionID then
                shown = i
                local row = Row(journal, i)
                local name, have, value, size = Standing(factionID)
                if type(name) ~= "string" or name == "" or Secret(name) then name = need.name or "?" end


                local into = tonumber(need.value)
                local met = have and (have > want or (have == want and (not into or (tonumber(value) or 0) >= into)))
                local wanted = Label(want)
                if into then wanted = wanted .. " " .. into .. " / " .. ((want >= 8) and 1000 or math.max(into, tonumber(size) or into)) end
                row.text:ClearAllPoints()
                row.text:SetPoint("TOPLEFT", journal.questDetailContent, "TOPLEFT", 0, -cursorY)



                if into then
                    row.text:SetText(FDJ.L("REP_REQUIRES_ONLY", wanted))
                else
                    row.text:SetText(FDJ.L("REP_REQUIRES", wanted, name))
                end

                if met then
                    row.text:SetFontObject("ForeverDJ_GameFontNormal")
                    row.text:SetTextColor(0.05, 0.42, 0.05)
                else
                    if FDJ.WarningFont then FDJ.WarningFont(row.text) else row.text:SetTextColor(0.62, 0.10, 0.05) end
                end
                row.text:Show()
                cursorY = cursorY + (row.text:GetStringHeight() or 14) + 4
                local bar = row.bar
                bar:ClearAllPoints()
                bar:SetPoint("TOPLEFT", journal.questDetailContent, "TOPLEFT", 1, -cursorY)
                if have then
                    bar:SetStatusBarColor(Color(have))
                    if size and size > 0 then



                        local frac = math.max(0, math.min(1, value / size))
                        if frac * (tonumber(bar:GetWidth()) or 230) < 4 then frac = 0 end
                        bar:SetValue(frac)
                        bar.label:SetText(Label(have) .. "  " .. math.floor(value) .. " / " .. math.floor(size))
                    else
                        bar:SetValue(1)
                        bar.label:SetText(Label(have))
                    end
                else
                    bar:SetStatusBarColor(0.4, 0.4, 0.4)
                    bar:SetValue(0)
                    bar.label:SetText(type(UNKNOWN) == "string" and UNKNOWN or "Unknown")
                end
                bar:Show()
                cursorY = cursorY + 16 + 10
            end
        end
        for i, row in ipairs(journal.fdjRepRows or {}) do
            if i > shown then row.text:Hide() row.bar:Hide() end
        end
        return cursorY
    end






    do
        local strings = {
            enUS = "You first need %s with %s",
            deDE = "Du brauchst zuerst %s bei %s",
            frFR = "Il vous faut d'abord être %s auprès de %s",
            esES = "Primero necesitas %s con %s",
            itIT = "Prima ti serve %s con %s",
            ptBR = "Primeiro você precisa de %s com %s",
            ruRU = "Сначала нужно отношение «%s» с фракцией «%s»",
            koKR = "먼저 %s 평판이 필요합니다: %s",
            zhCN = "你首先需要%s声望：%s",
            zhTW = "你首先需要%s聲望：%s",
        }
        strings.esMX = strings.esES
        for locale, text in pairs(strings) do
            local t = FDJ.Locales and FDJ.Locales[locale]
            if t and t.ARROW_REP_FIRST == nil then t.ARROW_REP_FIRST = text end
        end
    end
    function FDJ.RepNeedLines(needs)
        if type(needs) ~= "table" then return nil end
        local out = {}
        for _, need in ipairs(needs) do
            local factionID, want = tonumber(need.faction), tonumber(need.standing) or 4
            if factionID then
                local name, have, value, size = Standing(factionID)
                if type(name) ~= "string" or name == "" or Secret(name) then name = need.name or "?" end
                local into = tonumber(need.value)
                local met = have and (have > want or (have == want and (not into or (tonumber(value) or 0) >= into)))
                if not met then
                    out[#out + 1] = "|cffff8040" .. FDJ.L("ARROW_REP_FIRST", Label(want), name) .. "|r"
                    if have then
                        local r, g, bl = Color(have)
                        out[#out + 1] = string.format("|cff%02x%02x%02x", math.floor(r * 255), math.floor(g * 255), math.floor(bl * 255))
                            .. Label(have) .. "|r" .. ((size and size > 0) and ("  |cffffffff" .. math.floor(value) .. " / " .. math.floor(size) .. "|r") or "")
                    end
                end
            end
        end
        return #out > 0 and table.concat(out, "\n") or nil
    end
end)()

