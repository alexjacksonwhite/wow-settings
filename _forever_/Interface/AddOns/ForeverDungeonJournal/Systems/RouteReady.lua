








local FDJ = _G.ForeverDungeonJournal_NS
if not FDJ then return end

do
    local strings = {
        enUS = { ROUTE_TELEPORTER = "Get on the teleporter", ROUTE_READY = "You're ready to go in!" },
        deDE = { ROUTE_TELEPORTER = "Stell dich auf den Teleporter", ROUTE_READY = "Du bist bereit für den Dungeon!" },
        frFR = { ROUTE_TELEPORTER = "Montez sur le téléporteur", ROUTE_READY = "Vous êtes prêt à entrer !" },
        esES = { ROUTE_TELEPORTER = "Súbete al teletransportador", ROUTE_READY = "¡Ya puedes entrar!" },
        itIT = { ROUTE_TELEPORTER = "Sali sul teletrasporto", ROUTE_READY = "Sei pronto per entrare!" },
        ptBR = { ROUTE_TELEPORTER = "Suba no teleportador", ROUTE_READY = "Você está pronto para entrar!" },
        ruRU = { ROUTE_TELEPORTER = "Встаньте на телепорт", ROUTE_READY = "Вы готовы войти!" },
        koKR = { ROUTE_TELEPORTER = "순간이동기에 올라서세요", ROUTE_READY = "입장할 준비가 되었습니다!" },
        zhCN = { ROUTE_TELEPORTER = "站上传送器", ROUTE_READY = "可以进入副本了！" },
        zhTW = { ROUTE_TELEPORTER = "站上傳送器", ROUTE_READY = "可以進入副本了！" },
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
local function L(key) return FDJ.L and FDJ.L(key) or key end



local state = {}
local box








local function EnteredList(create)
    if type(ForeverDungeonJournalCharacterDB) ~= "table" then
        if not create then return nil end
        ForeverDungeonJournalCharacterDB = {}
    end
    local db = ForeverDungeonJournalCharacterDB
    if type(db.routeEntered) ~= "table" then
        if not create then return nil end
        db.routeEntered = {}
    end
    return db.routeEntered
end
local function Entered(name)
    local list = EnteredList(false)
    return list ~= nil and list[name] == true
end
local function MarkEntered()
    if type(IsInInstance) ~= "function" or not IsInInstance() then return end
    local ok, here = pcall(function() return FDJ.CurrentDungeon and FDJ.CurrentDungeon() end)
    if not ok or type(here) ~= "string" then return end
    if not (FDJ.IsRouteOn and FDJ.IsRouteOn(here)) then return end
    EnteredList(true)[here] = true
    if box and box.dungeon == here then box:Hide() end
end
do
    local watch = CreateFrame("Frame")
    for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS" }) do
        pcall(watch.RegisterEvent, watch, event)
    end
    watch:SetScript("OnEvent", function() pcall(MarkEntered) end)
end






local function Build()
    box = CreateFrame("Frame", "ForeverDungeonJournalRouteReady", UIParent, "BackdropTemplate")
    box:SetSize(260, 104)
    box:SetFrameStrata("HIGH")
    box:EnableMouse(true)
    box:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    box:SetBackdropColor(0.02, 0.02, 0.02, 0.9)
    box:SetBackdropBorderColor(0.34, 0.34, 0.34, 1)
    box.art = box:CreateTexture(nil, "ARTWORK", nil, 1)
    box.art:SetPoint("TOPLEFT", 4, -4)
    box.art:SetPoint("BOTTOMRIGHT", -4, 4)

    box.topShade = box:CreateTexture(nil, "ARTWORK", nil, 2)
    box.topShade:SetPoint("TOPLEFT", 4, -4)
    box.topShade:SetPoint("BOTTOMRIGHT", -4, 4)
    box.topShade:SetColorTexture(0, 0, 0, 0.55)
    box.innerGlow = box:CreateTexture(nil, "ARTWORK", nil, 3)
    box.innerGlow:SetPoint("TOPLEFT", 4, -4)
    box.innerGlow:SetPoint("TOPRIGHT", -4, -4)
    box.innerGlow:SetHeight(1)
    box.innerGlow:SetColorTexture(1.0, 0.84, 0.25, 0.30)
    box.name = box:CreateFontString(nil, "OVERLAY", "ForeverDJ_GameFontNormalLarge")
    box.name:SetPoint("TOP", 0, -11)
    box.name:SetWidth(236)
    box.name:SetJustifyH("CENTER")
    box.name:SetTextColor(1.00, 0.88, 0.24)
    box.name:SetShadowColor(0, 0, 0, 1)
    box.name:SetShadowOffset(1, -1)

    box.title = box:CreateFontString(nil, "OVERLAY", "ForeverDJ_GameFontNormal")
    box.title:SetPoint("TOP", box.name, "BOTTOM", 0, -4)
    box.title:SetWidth(236)
    box.title:SetJustifyH("CENTER")
    do
        local font, size = box.title:GetFont()
        if font then pcall(box.title.SetFont, box.title, font, (tonumber(size) or 12) + 1, "OUTLINE") end
    end
    box.title:SetTextColor(0.25, 1.00, 0.25)
    box.title:SetShadowColor(0, 0, 0, 1)
    box.title:SetShadowOffset(1, -1)

    box.show = CreateFrame("Button", nil, box)
    box.show:SetSize(46, 46)
    box.show:SetPoint("BOTTOM", 0, 5)
    box.show.icon = box.show:CreateTexture(nil, "ARTWORK")
    box.show.icon:SetPoint("CENTER")
    box.show.icon:SetSize(44, 44)
    local atlasOK = false
    if box.show.icon.SetAtlas then atlasOK = pcall(box.show.icon.SetAtlas, box.show.icon, "Dungeon", false) end
    if not atlasOK then
        box.show.icon:SetTexture("Interface\\Icons\\INV_Misc_Rune_01")
        box.show.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end
    box.show:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    box.show:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L("SHOW_LOCATION"))
        GameTooltip:Show()
    end)
    box.show:SetScript("OnLeave", function() GameTooltip:Hide() end)
    box.show:SetScript("OnClick", function()
        if box.dungeon then state[box.dungeon] = "shown" end
        GameTooltip:Hide()
        box:Hide()
        if FDJ.FollowRoutes then pcall(FDJ.FollowRoutes) end
    end)
    box.close = CreateFrame("Button", nil, box, "UIPanelCloseButton")
    box.close:SetSize(20, 20)
    box.close:SetPoint("TOPRIGHT", 0, 0)
    box.close:SetScript("OnClick", function()
        if box.dungeon then state[box.dungeon] = "closed" end
        box:Hide()

        if FDJ.FollowRoutes then pcall(FDJ.FollowRoutes) end
    end)
end

local function Show(name)
    if not box then Build() end
    if box:IsShown() and box.dungeon == name then return end
    box.dungeon = name
    local art = FDJ.DUNGEON_HOME_ART and FDJ.DUNGEON_HOME_ART[name]
    if art then
        box.art:SetTexture(art)
        box.art:SetVertexColor(1, 1, 1, 1)
    else
        box.art:SetTexture("Interface\\FrameGeneral\\UI-Background-Rock")
        box.art:SetVertexColor(0.42, 0.36, 0.28, 1)
    end
    local crop = (FDJ.DUNGEON_HOME_TEXCOORD and FDJ.DUNGEON_HOME_TEXCOORD[name]) or { 0.03, 0.97, 0.05, 0.95 }
    box.art:SetTexCoord(crop[1], crop[2], crop[3], crop[4])
    box.name:SetText(FDJ.LocalizeDungeonName and FDJ.LocalizeDungeonName(name) or name)




    local tele = false
    do
        local okF, faction = pcall(UnitFactionGroup, "player")
        local own = FDJ.ROUTE_ENTRANCES and FDJ.ROUTE_ENTRANCES[name] and okF and FDJ.ROUTE_ENTRANCES[name][faction]
        tele = type(own) == "table" and own.teleporter and true or false
    end
    box.title:SetText(L("ROUTE_READY") .. (tele and ("\n" .. L("ROUTE_TELEPORTER")) or ""))
    box:SetHeight(tele and 122 or 104)

    local arrow = _G.ForeverDungeonJournalArrow
    box:ClearAllPoints()
    if arrow and arrow.GetCenter and arrow:GetCenter() then
        box:SetPoint("CENTER", arrow, "CENTER", 0, 0)
    else
        box:SetPoint("CENTER", UIParent, "CENTER", 0, 120)
    end
    box:Show()
end



function FDJ.RouteReady(name)
    if type(IsInInstance) == "function" and IsInInstance() then
        if box and box.dungeon == name then box:Hide() end
        if not Entered(name) then pcall(MarkEntered) end
        return true
    end
    if Entered(name) then
        if box and box.dungeon == name then box:Hide() end
        return true
    end
    if state[name] == "shown" then return true end
    if state[name] ~= "closed" then

        if not (box and box:IsShown() and box.dungeon ~= name) then Show(name) end
    end
    return false
end


function FDJ.RouteNotReady(name, done)
    state[name] = nil
    if done then
        local list = EnteredList(false)
        if list then list[name] = nil end
    end
    if box and box.dungeon == name then box:Hide() end
end





function FDJ.RouteReadyClosed(name)
    return state[name] == "closed"
end


function FDJ.RouteReadyHide(keep)
    if box and box:IsShown() and box.dungeon ~= keep then box:Hide() end
end










do
    local strings = {
        enUS = "Kill Qiaga the Keeper to loot the Sacred Mallet",
        deDE = "Tötet Qiaga die Bewahrerin und erbeutet den Hochheiligen Schlaghammer",
        frFR = "Tuez Qiaga la Gardienne pour obtenir le Maillet sacré",
        esES = "Mata a Qiaga el Vigilante para conseguir la Marra sacra",
        esMX = "Mata a Qiaga la Vigilante para conseguir la Marra sacra",
        itIT = "Uccidi Qiaga the Keeper per ottenere il Sacred Mallet",
        ptBR = "Mate Qiaga, a Guardiã, para saquear a Marreta Sagrada",
        ruRU = "Убейте Квиагу Хранительницу, чтобы добыть Священный молот",
        koKR = "문지기 퀴아가를 처치하고 신성한 나무망치를 획득하세요",
        zhCN = "击杀守护者奇尔加，拾取神圣之槌",
        zhTW = "擊殺守護者奇爾加，拾取神聖之槌",
    }
    for locale, value in pairs(strings) do
        local t = FDJ.Locales and FDJ.Locales[locale]
        if t and t.ROUTE_KILL_QIAGA == nil then t.ROUTE_KILL_QIAGA = value end
    end
end







do
    local strings = {
        enUS = "Use the Sacred Mallet on the altar at the top of Jintha'Alor",
        deDE = "Benutzt den Hochheiligen Schlaghammer am Altar ganz oben auf Jintha'Alor",
        frFR = "Utilisez le Maillet sacré sur l'autel au sommet de Jintha'Alor",
        esES = "Usa la Marra sacra en el altar de lo alto de Jintha'Alor",
        esMX = "Usa la Marra sacra en el altar de lo alto de Jintha'Alor",
        itIT = "Usa il Sacred Mallet sull'altare in cima a Jintha'Alor",
        ptBR = "Use a Marreta Sagrada no altar no topo de Jintha'Alor",
        ruRU = "Используйте Священный молот у алтаря на вершине Джинта'Алора",
        koKR = "진타알로 꼭대기의 제단에서 신성한 나무망치를 사용하세요",
        zhCN = "在辛萨罗顶部的祭坛上使用神圣之槌",
        zhTW = "在辛薩羅頂部的祭壇上使用神聖之槌",
    }
    for locale, value in pairs(strings) do
        local t = FDJ.Locales and FDJ.Locales[locale]
        if t and t.ROUTE_USE_SACRED_MALLET == nil then t.ROUTE_USE_SACRED_MALLET = value end
    end
end

local QIAGA = { mapID = 1425, x = 0.486, y = 0.680 }
local QIAGA_NEAR = 150
local ALTAR = { mapID = 1425, x = 0.585, y = 0.775 }
local ALTAR_NEAR = 150
local SACRED_MALLET, ZF_MALLET, GAHZRILLA = 9241, 9240, 2770
local note, noteOff = nil, {}

local function HasItem(itemID, bagsOnly)
    local get = (C_Item and C_Item.GetItemCount) or GetItemCount
    if type(get) ~= "function" then return false end
    local ok, n = pcall(get, itemID, not bagsOnly)
    if not ok or (type(issecretvalue) == "function" and issecretvalue(n)) then return false end
    return (tonumber(n) or 0) > 0
end


local function AltarWanted()
    if noteOff.ROUTE_USE_SACRED_MALLET then return false end
    local yards = FDJ.YardsToSpot and FDJ.YardsToSpot(ALTAR)
    if not (yards and yards <= ALTAR_NEAR) then return false end
    return HasItem(SACRED_MALLET, true) and not HasItem(ZF_MALLET)
end


function FDJ.RouteMalletNoteWanted()
    if AltarWanted() then return "ROUTE_USE_SACRED_MALLET" end
    if noteOff.ROUTE_KILL_QIAGA then return false end
    if not (FDJ.IsRouteOn and FDJ.IsRouteOn("Zul'Farrak")) then return false end
    local yards = FDJ.YardsToSpot and FDJ.YardsToSpot(QIAGA)
    if not (yards and yards <= QIAGA_NEAR) then return false end
    if HasItem(SACRED_MALLET) or HasItem(ZF_MALLET) then return false end

    local ok, tasks = pcall(FDJ.RouteTasks, "Zul'Farrak")
    for _, task in ipairs((ok and type(tasks) == "table") and tasks or {}) do
        if task.id == "take:" .. GAHZRILLA then return "ROUTE_KILL_QIAGA" end
        if task.id == "turn:" .. GAHZRILLA then
            return not (FDJ.IsQuestFinished and FDJ.IsQuestFinished(GAHZRILLA)) and "ROUTE_KILL_QIAGA" or false
        end
    end
    return false
end

local function BuildNote()
    note = CreateFrame("Frame", "ForeverDungeonJournalRouteNote", UIParent)
    note:SetSize(480, 40)
    note:SetPoint("TOP", UIParent, "TOP", 0, -190)
    note:SetFrameStrata("HIGH")
    note:EnableMouse(true)
    note.icon = note:CreateTexture(nil, "ARTWORK")
    note.icon:SetSize(34, 34)
    note.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    note.icon:SetPoint("LEFT", note, "LEFT", 4, 0)
    note.text = note:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
    note.text:SetTextColor(0.35, 1, 0.35)
    note.text:SetShadowColor(0, 0, 0, 1)
    note.text:SetShadowOffset(2, -2)
    note.text:SetPoint("LEFT", note.icon, "RIGHT", 8, 0)
    note:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:SetText(L("MINIMAP_RIGHT"), 1, 1, 1)
        GameTooltip:Show()
    end)
    note:SetScript("OnLeave", function() GameTooltip:Hide() end)
    note:SetScript("OnMouseUp", function(self, button)
        if button == "RightButton" then
            noteOff[self.key or "ROUTE_KILL_QIAGA"] = true
            GameTooltip:Hide()
            self:Hide()
        end
    end)
    note:Hide()
end

local function ShowNote(key)
    if not note then BuildNote() end
    key = type(key) == "string" and key or "ROUTE_KILL_QIAGA"
    if note:IsShown() and note.key == key then return end
    note.key = key
    local icon
    local getIcon = (C_Item and C_Item.GetItemIconByID) or GetItemIcon
    if type(getIcon) == "function" then
        local ok, value = pcall(getIcon, SACRED_MALLET)
        icon = ok and value or nil
    end
    note.icon:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark")
    note.text:SetText(L(key))
    note:SetWidth(math.max(200, (note.text:GetStringWidth() or 400) + 52))
    note:Show()
end

do
    local tick = CreateFrame("Frame")
    tick.wait = 0
    tick:SetScript("OnUpdate", function(self, elapsed)
        self.wait = self.wait - (elapsed or 0)
        if self.wait > 0 then return end
        self.wait = 1
        local ok, wanted = pcall(FDJ.RouteMalletNoteWanted)
        if ok and wanted then
            pcall(ShowNote, wanted)
        elseif note and note:IsShown() then
            note:Hide()
        end
    end)
end
