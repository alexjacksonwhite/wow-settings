local ADDON_NAME, FDJ = ...
FDJ = FDJ or _G.ForeverDungeonJournal_NS
local QUEST_START_MAPS = FDJ.QUEST_START_MAPS or {}
local function L(key, ...)
    if FDJ and FDJ.L then return FDJ.L(key, ...) end
    return key
end
local function FreeText(text)
    return FDJ.LocalizeFreeText and FDJ.LocalizeFreeText(text) or text
end





local mapTargets = {}
local mapMarkers = {}
local questStartMapTicker



local activeRouteMap
local routeOverlayParent
local routeOverlayCanvas
local routeOverlayFrame
local routeOverlayLines = {}
local routeOverlayShadows = {}
local routeOverlayDots = {}




local QUEST_GIVER_MARK_PRIORITY = { 6, 3, 4, 2, 8, 5, 1 }
local QUEST_GIVER_MARK_NAMES = {
    [1] = "Star",
    [2] = "Circle",
    [3] = "Diamond",
    [4] = "Triangle",
    [5] = "Moon",
    [6] = "Square",
    [8] = "Skull",
}

local function GetWorldMapCanvasChild()
    if not WorldMapFrame then return nil end
    if type(WorldMapFrame.GetCanvas) == "function" then
        local ok, canvas = pcall(WorldMapFrame.GetCanvas, WorldMapFrame)
        if ok and canvas then return canvas end
    end
    if WorldMapFrame.ScrollContainer then
        return WorldMapFrame.ScrollContainer.Child or WorldMapFrame.ScrollContainer
    end
    return nil
end

local function TargetKey(loc)
    if not loc then return nil end
    return table.concat({
        tostring(loc.mapID or ""),
        string.format("%.5f", tonumber(loc.x) or 0),
        string.format("%.5f", tonumber(loc.y) or 0),
        tostring(loc.markerType or "quest"),
        tostring(loc.label or "")
    }, "|")
end

local function IsTargetableNPCMarker(target)
    if not target then return false end
    return target.markerType ~= "dungeon" and target.markerType ~= "location"
end

local function RemoveTarget(target, quiet)
    if not target then return end
    local key = target._fdjKey or TargetKey(target)
    if key then mapTargets[key] = nil end

    local db = ForeverDungeonJournalDB
    local allKeys = FDJ.MapMarkers and FDJ.MapMarkers.allPlaceKeys
    if key and type(db) == "table" and db.allPlaces and allKeys and allKeys[key] then
        db.allPlacesOff = type(db.allPlacesOff) == "table" and db.allPlacesOff or {}
        db.allPlacesOff[key] = true
    end
    if FDJ.ClearWaypointArrow then FDJ.ClearWaypointArrow(target) end
    local marker = key and mapMarkers[key]
    if marker then
        marker:Hide()
        marker.target = nil
    end
    GameTooltip:Hide()
    if DEFAULT_CHAT_FRAME and not quiet then
        FDJ.ChatLine("|cffffd36bDungeonJournal:|r " .. L("MAP_MARKER_REMOVED"))
    end
end

local function QuestGiverName(target)
    if not IsTargetableNPCMarker(target) then return nil end
    local name = target.targetName or target.label
    if type(name) ~= "string" then return nil end


    name = name:match("^%s*(.-)%s+—%s+.+$") or name
    name = name:gsub("[\r\n]", " "):gsub("^%s+", ""):gsub("%s+$", "")
    if name == "" then return nil end
    return name
end

local function RaidMarkIndexForTarget(target)
    local npcName = QuestGiverName(target)
    if not npcName then return nil end


    local used = {}
    for _, active in pairs(mapTargets) do
        if active and IsTargetableNPCMarker(active) then
            local activeName = QuestGiverName(active)
            if activeName == npcName and active.raidMarkIndex then
                return active.raidMarkIndex
            end
            if active.raidMarkIndex then
                used[active.raidMarkIndex] = true
            end
        end
    end

    for _, index in ipairs(QUEST_GIVER_MARK_PRIORITY) do
        if not used[index] then return index end
    end
    return nil
end

local function PlayerIsNearRecordedLocation(target)
    if not target or not target.mapID or not C_Map then return false end
    if type(C_Map.GetBestMapForUnit) ~= "function" or type(C_Map.GetPlayerMapPosition) ~= "function" then
        return false
    end

    local okMap, playerMapID = pcall(C_Map.GetBestMapForUnit, "player")
    if not okMap or not playerMapID or playerMapID ~= target.mapID then return false end

    local okPos, pos = pcall(C_Map.GetPlayerMapPosition, target.mapID, "player")
    if not okPos or not pos then return false end

    local px, py
    if type(pos.GetXY) == "function" then
        local okXY, x, y = pcall(pos.GetXY, pos)
        if okXY then px, py = x, y end
    elseif type(pos.x) == "number" and type(pos.y) == "number" then
        px, py = pos.x, pos.y
    end
    if type(px) ~= "number" or type(py) ~= "number" then return false end

    local dx = px - (tonumber(target.x) or 0)
    local dy = py - (tonumber(target.y) or 0)



    return (dx * dx + dy * dy) <= (0.04 * 0.04)
end

local function BuildTargetAndMarkMacro(target)
    local npcName = QuestGiverName(target)
    if not npcName then return nil, nil end
    local markIndex = target.raidMarkIndex or RaidMarkIndexForTarget(target)
    if not markIndex then return nil, nil end





    local text = "/targetexact " .. npcName .. "\n/tm ~" .. tostring(markIndex)
    return text, markIndex
end

local function ApplyQuestGiverRaidMark(button, target)



end

local function ConfigureTargetAndMarkAction(button, target, requireNearby)
    if not button or not button._fdjCanTarget then return end
    if InCombatLockdown and InCombatLockdown() then
        button._fdjPendingTarget = target
        return
    end

    button._fdjPendingTarget = nil
    if not IsTargetableNPCMarker(target) or (requireNearby and not PlayerIsNearRecordedLocation(target)) then
        button:SetAttribute("type1", nil)
        button:SetAttribute("macrotext1", nil)
        button:SetAttribute("macrotext", nil)
        button._fdjTargetName = nil
        button._fdjRaidMarkIndex = nil
        button._fdjTargetEnabled = false
        return
    end

    local macroText, markIndex = BuildTargetAndMarkMacro(target)
    if macroText then
        button:SetAttribute("type1", "macro")
        button:SetAttribute("macrotext1", macroText)
        button:SetAttribute("useOnKeyDown", false)
        button._fdjTargetName = QuestGiverName(target)
        button._fdjRaidMarkIndex = markIndex
        button._fdjTargetEnabled = true
    else
        button:SetAttribute("type1", nil)
        button:SetAttribute("macrotext1", nil)
        button:SetAttribute("macrotext", nil)
        button._fdjTargetName = nil
        button._fdjRaidMarkIndex = nil
        button._fdjTargetEnabled = false
    end
end

local function ConfigureMarkerTargetAction(marker, target)


    ConfigureTargetAndMarkAction(marker, target, true)
end



local DUNGEON_ENTRANCE_ICON_SCALE = 1.4
local DUNGEON_ENTRANCE_ICON_FALLBACK = 24






local TURN_IN = {
    size = 38,
    ring = "UI-QuestPoi-QuestNumber",
    lit = "UI-QuestPoi-InnerGlow",
    icon = "UI-QuestIcon-TurnIn-Normal",
    art = "Interface\\AddOns\\ForeverDungeonJournal\\Media\\TurnInMark",
}
function TURN_IN.HasAtlas()
    if TURN_IN.hasAtlas == nil then
        local get = C_Texture and C_Texture.GetAtlasInfo
        local ok = type(get) == "function"
        for _, atlas in ipairs({ TURN_IN.ring, TURN_IN.lit, TURN_IN.icon }) do
            if ok then
                local fine, info = pcall(get, atlas)
                ok = fine and info ~= nil
            end
        end
        TURN_IN.hasAtlas = ok
    end
    return TURN_IN.hasAtlas
end









function FDJ.EntranceDungeonName(target)
    local maps = FDJ.DUNGEON_MAPS
    if type(target) ~= "table" or type(maps) ~= "table" then return nil end
    local function Near(e)
        return type(e) == "table" and e.mapID == target.mapID and tonumber(e.x) and tonumber(target.x)
            and tonumber(e.y) and tonumber(target.y)
            and math.abs(e.x - target.x) < 0.002 and math.abs(e.y - target.y) < 0.002
    end
    local exact, list, seen = nil, {}, {}
    local function Add(name)
        if maps[name] and not seen[name] then seen[name] = true list[#list + 1] = name end
    end
    for name, d in pairs(FDJ.DB or {}) do
        local e = type(d) == "table" and d.entrance or nil
        if Near(e) then
            Add(name)
            if e == target or (e.label == target.label and e.detail == target.detail) then exact = exact or name end
        end
    end
    for name, sides in pairs(FDJ.ROUTE_ENTRANCES or {}) do
        for _, own in pairs(type(sides) == "table" and sides or {}) do
            if type(own) == "table" and Near(own.spot) then Add(name) exact = exact or name end
        end
    end
    local name = type(target.dungeon) == "string" and maps[target.dungeon] and target.dungeon or nil
    if not name and exact and maps[exact] then name = exact end
    if not name and type(target.label) == "string" then
        local base = target.label:gsub(" Entrance$", "")
        if maps[base] then name = base elseif maps[base .. ": Graveyard"] then name = base .. ": Graveyard" end
    end
    name = name or list[1]
    if name then Add(name) end
    return name, list
end
do
    local strings = {
        enUS = "Left Click to open the dungeon map",
        deDE = "Linksklick, um die Dungeonkarte zu öffnen",
        frFR = "Clic gauche pour ouvrir la carte du donjon",
        esES = "Clic izquierdo para abrir el mapa de la mazmorra",
        itIT = "Clic sinistro per aprire la mappa della spedizione",
        ptBR = "Clique esquerdo para abrir o mapa da masmorra",
        ruRU = "ЛКМ — открыть карту подземелья",
        koKR = "왼쪽 클릭: 던전 지도 열기",
        zhCN = "左键：打开地下城地图",
        zhTW = "左鍵：打開地城地圖",
    }
    strings.esMX = strings.esES
    for locale, text in pairs(strings) do
        local t = FDJ.Locales and FDJ.Locales[locale]
        if t and t.MAP_LEFT_DUNGEON_MAP == nil then t.MAP_LEFT_DUNGEON_MAP = text end
    end
end

local function CreateMapMarker(key)
    local parent = GetWorldMapCanvasChild()
    if not parent then return nil end




    local marker
    local ok, created = pcall(CreateFrame, "Button", nil, parent, "InsecureActionButtonTemplate")
    if ok and created then
        marker = created
        marker._fdjCanTarget = true
    else
        marker = CreateFrame("Button", nil, parent)
        marker._fdjCanTarget = false
    end
    marker:SetSize(44, 44)
    marker:SetFrameLevel(10000)
    marker:EnableMouse(true)
    marker._fdjKey = key


    marker.backing = marker:CreateTexture(nil, "BACKGROUND", nil, -2)
    marker.backing:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask")
    marker.backing:SetVertexColor(0, 0, 0, 0.62)
    marker.backing:SetSize(32, 32)
    marker.backing:SetPoint("CENTER")


    marker.pulse = marker:CreateTexture(nil, "BACKGROUND", nil, -3)
    marker.pulse:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask")
    marker.pulse:SetVertexColor(1.00, 0.30, 0.10, 0.55)
    marker.pulse:SetBlendMode("ADD")
    marker.pulse:SetSize(32, 32)
    marker.pulse:SetPoint("CENTER")


    marker.pulse:SetAlpha(0)
    pcall(function()
        local group = marker.pulse:CreateAnimationGroup()
        group:SetLooping("REPEAT")
        local grow = group:CreateAnimation("Scale")
        grow:SetDuration(1.8)
        if grow.SetScaleFrom then grow:SetScaleFrom(0.9, 0.9); grow:SetScaleTo(2.0, 2.0) else grow:SetScale(2.0, 2.0) end
        grow:SetOrigin("CENTER", 0, 0)
        grow:SetEndDelay(0.7)
        local fadeIn = group:CreateAnimation("Alpha")
        fadeIn:SetDuration(0.45)
        fadeIn:SetFromAlpha(0)
        fadeIn:SetToAlpha(0.55)
        local fadeOut = group:CreateAnimation("Alpha")
        fadeOut:SetStartDelay(0.45)
        fadeOut:SetDuration(1.35)
        fadeOut:SetFromAlpha(0.55)
        fadeOut:SetToAlpha(0)
        fadeOut:SetEndDelay(0.7)
        marker.pulseAnim = group
    end)

    marker.glow = marker:CreateFontString(nil, "BACKGROUND", "ForeverDJ_GameFontNormalLarge")
    marker.glow:SetPoint("CENTER", marker, "CENTER", 0, 0)
    marker.glow:SetText("X")
    marker.glow:SetTextColor(1.00, 0.82, 0.20, 0.32)
    marker.glow:SetScale(1.80)

    marker.outline = {}
    local offsets = { {-1, 0}, {1, 0}, {0, -1}, {0, 1} }
    for i = 1, #offsets do
        local shadow = marker:CreateFontString(nil, "OVERLAY", "ForeverDJ_GameFontNormalLarge")
        shadow:SetPoint("CENTER", marker, "CENTER", offsets[i][1], offsets[i][2])
        shadow:SetText("X")
        shadow:SetTextColor(0, 0, 0, 1)
        shadow:SetScale(1.35)
        marker.outline[i] = shadow
    end

    marker.x = marker:CreateFontString(nil, "OVERLAY", "ForeverDJ_GameFontNormalLarge")
    marker.x:SetPoint("CENTER", marker, "CENTER", 0, 0)
    marker.x:SetText("X")
    marker.x:SetTextColor(1.00, 0.88, 0.10, 1)
    marker.x:SetScale(1.35)


    do
        local button = CreateFrame("Frame", nil, marker)
        marker.turnInButton = button
        button:SetSize(TURN_IN.size, TURN_IN.size)
        button:SetPoint("CENTER")
        button:EnableMouse(false)
        if TURN_IN.HasAtlas() then
            button.ring = button:CreateTexture(nil, "ARTWORK")
            button.ring:SetAtlas(TURN_IN.ring)
            button.ring:SetSize(TURN_IN.size, TURN_IN.size)
            button.ring:SetPoint("CENTER")
            button.lit = button:CreateTexture(nil, "OVERLAY", nil, 1)
            button.lit:SetAtlas(TURN_IN.lit)
            button.lit:SetBlendMode("ADD")
            button.lit:SetSize(TURN_IN.size, TURN_IN.size)
            button.lit:SetPoint("CENTER")
            button.lit:Hide()
            button.icon = button:CreateTexture(nil, "OVERLAY", nil, 2)
            button.icon:SetAtlas(TURN_IN.icon)
            button.icon:SetSize(TURN_IN.size, TURN_IN.size)
            button.icon:SetPoint("CENTER")
        else
            button.icon = button:CreateTexture(nil, "OVERLAY")
            button.icon:SetTexture(TURN_IN.art)
            button.icon:SetSize(TURN_IN.size, TURN_IN.size)
            button.icon:SetPoint("CENTER")
        end
        button:Hide()
    end

    marker.dungeonIcon = marker:CreateTexture(nil, "OVERLAY")
    marker.dungeonIcon:SetPoint("CENTER")
    local atlasOK = false
    if marker.dungeonIcon.SetAtlas then
        atlasOK = pcall(marker.dungeonIcon.SetAtlas, marker.dungeonIcon, "Dungeon", true)
    end


    local nativeSize = atlasOK and marker.dungeonIcon:GetWidth() or 0
    if not nativeSize or nativeSize < 8 then nativeSize = DUNGEON_ENTRANCE_ICON_FALLBACK / DUNGEON_ENTRANCE_ICON_SCALE end
    local iconSize = math.floor(nativeSize * DUNGEON_ENTRANCE_ICON_SCALE + 0.5)
    marker.dungeonIcon:SetSize(iconSize, iconSize)
    if not atlasOK then
        marker.dungeonIcon:SetTexture("Interface\\Icons\\INV_Misc_Rune_01")
        marker.dungeonIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end
    marker.dungeonIcon:Hide()

    marker.dungeonGlow = marker:CreateTexture(nil, "BACKGROUND")
    marker.dungeonGlow:SetPoint("CENTER")
    local glowAtlasOK = false
    if marker.dungeonGlow.SetAtlas then
        glowAtlasOK = pcall(marker.dungeonGlow.SetAtlas, marker.dungeonGlow, "Dungeon", true)
    end
    marker.dungeonGlow:SetSize(iconSize + 8, iconSize + 8)
    if not glowAtlasOK then
        marker.dungeonGlow:SetTexture("Interface\\Icons\\INV_Misc_Rune_01")
        marker.dungeonGlow:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end
    marker.dungeonGlow:SetBlendMode("ADD")
    marker.dungeonGlow:SetVertexColor(1.00, 0.86, 0.35, 0.42)
    marker.dungeonGlow:SetAlpha(0.55)
    marker.dungeonGlow:Hide()

    marker:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    if marker._fdjCanTarget then
        marker:SetAttribute("useOnKeyDown", false)


        marker:SetScript("PostClick", function(self, button)
            if button == "RightButton" then
                RemoveTarget(self.target)
            elseif button == "LeftButton" and self.target and self.target.markerType == "dungeon" and FDJ.PeekDungeonMap then
                FDJ.PeekDungeonMap(FDJ.EntranceDungeonName(self.target))
            end
        end)
    else
        marker:SetScript("OnClick", function(self, button)
            if button == "RightButton" then
                RemoveTarget(self.target)
            elseif button == "LeftButton" and self.target and self.target.markerType == "dungeon" and FDJ.PeekDungeonMap then
                FDJ.PeekDungeonMap(FDJ.EntranceDungeonName(self.target))
            end
        end)
    end
    marker:SetScript("OnEnter", function(self)
        local target = self.target
        if not target then return end


        ConfigureMarkerTargetAction(self, target)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        local labelText = FreeText(target.label)
        local detailText = FreeText(target.detail)


        if target.markerType == "dungeon" and type(target.label) == "string" and labelText == target.label then
            local dungeonName = target.label:gsub(" Entrance$", "")
            if FDJ.DB and not FDJ.DB[dungeonName] and FDJ.DB[dungeonName .. ": Graveyard"] then
                dungeonName = dungeonName .. ": Graveyard"
            end
            local localName = FDJ.LocalizeDungeonName and FDJ.LocalizeDungeonName(dungeonName) or dungeonName
            if FDJ.DB and FDJ.DB[dungeonName] and localName and localName ~= dungeonName then
                labelText = localName
                if detailText == target.detail and target.detail ~= "" then
                    local place = FDJ.LocalizeDungeonField and FDJ.LocalizeDungeonField(dungeonName, "location", nil)
                    detailText = L("DUNGEON_ENTRANCE")
                    if type(place) == "string" and place ~= "" then detailText = detailText .. ": " .. place end
                end
            end
        end

        if target.markerType ~= "dungeon" and type(target.questTitle) == "string" and target.questTitle ~= "" and type(labelText) == "string" then
            local dash = " \226\128\148 "
            local cut = labelText:find(dash, 1, true)
            local npc = cut and labelText:sub(1, cut - 1) or labelText
            labelText = npc .. dash .. target.questTitle
        end
        GameTooltip:SetText(labelText or (target.markerType == "dungeon" and L("DUNGEON_ENTRANCE") or L("QUEST_GIVER")))
        local fallbackDetail = target.markerType == "dungeon" and L("DUNGEON_ENTRANCE") or L("QUEST_STARTS_HERE")
        if target.turnIn then detailText, fallbackDetail = nil, L("TURN_IN_HERE") end
        if detailText ~= "" then GameTooltip:AddLine(detailText or fallbackDetail, 1, 0.82, 0.05) end
        if type(target.patrol) == "table" then
            GameTooltip:AddLine(L("MAP_PATROL"), 1.00, 0.86, 0.35, true)
        end
        if IsTargetableNPCMarker(target) and self._fdjCanTarget then
            GameTooltip:AddLine(L("MAP_LEFT_TARGET"), 0.35, 1.00, 0.35)
        end
        if target.markerType == "dungeon" and FDJ.PeekDungeonMap and FDJ.EntranceDungeonName(target) then
            GameTooltip:AddLine(L("MAP_LEFT_DUNGEON_MAP"), 0.35, 1.00, 0.35)
        end
        GameTooltip:AddLine(L("MAP_RIGHT_REMOVE"), 1, 1, 1)
        GameTooltip:Show()
    end)
    marker:SetScript("OnLeave", function() GameTooltip:Hide() end)

    marker:HookScript("OnEnter", function(self)
        local lit = self.turnInButton and self.turnInButton.lit
        if lit and self.turnInButton:IsShown() then lit:Show() end
    end)
    marker:HookScript("OnLeave", function(self)
        local lit = self.turnInButton and self.turnInButton.lit
        if lit then lit:Hide() end
    end)
    marker:Hide()
    return marker
end

local function EnsureMarkerForTarget(target)
    local key = target and target._fdjKey
    if not key then return nil end
    local marker = mapMarkers[key]
    if not marker then
        marker = CreateMapMarker(key)
        mapMarkers[key] = marker
    end
    return marker
end

local function GetCurrentMapID()
    if not WorldMapFrame or type(WorldMapFrame.GetMapID) ~= "function" then return nil end
    local ok, value = pcall(WorldMapFrame.GetMapID, WorldMapFrame)
    if ok then return value end
    return nil
end

local function PositionMarker(marker, target, parent)
    if not marker or not target or not parent then return end
    if marker:GetParent() ~= parent then marker:SetParent(parent) end
    marker:SetFrameLevel(10000)
    if marker.target ~= target then
        marker.target = target
        ConfigureMarkerTargetAction(marker, target)
    elseif marker._fdjPendingTarget and (not InCombatLockdown or not InCombatLockdown()) then
        ConfigureMarkerTargetAction(marker, target)
    end


    local px, py = target.x, target.y
    if type(target.patrol) == "table" and FDJ.MapPatrol and FDJ.MapPatrol.Position then
        local ok, ax, ay = pcall(FDJ.MapPatrol.Position, target, marker, parent)
        if ok and ax and ay then px, py = ax, ay end
    end
    local positioned = false
    if type(WorldMapFrame.SetPinPosition) == "function" then
        local ok = pcall(WorldMapFrame.SetPinPosition, WorldMapFrame, marker, px, py)
        positioned = ok
    end
    if not positioned then
        local width, height = parent:GetWidth(), parent:GetHeight()
        if not width or not height or width <= 1 or height <= 1 then return end
        marker:ClearAllPoints()
        marker:SetPoint("CENTER", parent, "TOPLEFT", width * px, -height * py)
    end

    local isDungeon = target.markerType == "dungeon"
    local isTurnIn = not isDungeon and target.turnIn and marker.turnInButton ~= nil
    local showX = not isDungeon and not isTurnIn
    marker.dungeonIcon:SetShown(isDungeon)
    marker.dungeonGlow:SetShown(isDungeon)
    if marker.turnInButton then marker.turnInButton:SetShown(isTurnIn and true or false) end
    marker.glow:SetShown(showX)
    marker.x:SetShown(showX)
    for _, shadow in ipairs(marker.outline) do shadow:SetShown(showX) end
    if marker.backing then marker.backing:SetShown(showX) end
    if marker.pulse then
        marker.pulse:SetShown(not isDungeon)
        if marker.pulseAnim then
            if isDungeon then marker.pulseAnim:Stop() elseif not marker.pulseAnim:IsPlaying() then marker.pulseAnim:Play() end
        end
    end

    marker:Show()
end








do
local Patrol = {
    lines = {}, shadowLines = {}, joints = {}, shadowJoints = {},
    state = setmetatable({}, { __mode = "k" }),
    COLOR = { 1.00, 0.55, 0.15 }, SHADOW_COLOR = { 0.05, 0.01, 0.01, 0.75 },
    THICK = 3, SHADOW_THICK = 6,
}
FDJ.MapPatrol = Patrol

function Patrol.Hide()
    Patrol.key = nil
    for _, pool in ipairs({ Patrol.lines, Patrol.shadowLines, Patrol.joints, Patrol.shadowJoints }) do
        for _, piece in ipairs(pool) do piece:Hide() end
    end
end

function Patrol.Line(index, shadow)
    local pool = shadow and Patrol.shadowLines or Patrol.lines
    local line = pool[index]
    if not line and type(Patrol.frame.CreateLine) == "function" then
        line = Patrol.frame:CreateLine(nil, "OVERLAY", nil, shadow and 5 or 6)
        if shadow then
            local c = Patrol.SHADOW_COLOR
            line:SetColorTexture(c[1], c[2], c[3], c[4])
        else
            local c = Patrol.COLOR
            line:SetColorTexture(c[1], c[2], c[3], 1)
        end
        line:SetThickness(shadow and Patrol.SHADOW_THICK or Patrol.THICK)
        pool[index] = line
    end
    return line
end


function Patrol.Joint(index, shadow)
    local pool = shadow and Patrol.shadowJoints or Patrol.joints
    local dot = pool[index]
    if not dot then
        dot = Patrol.frame:CreateTexture(nil, "OVERLAY", nil, shadow and 5 or 6)
        dot:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask")
        local c = shadow and Patrol.SHADOW_COLOR or Patrol.COLOR
        dot:SetVertexColor(c[1], c[2], c[3], c[4] or 1)
        local size = shadow and Patrol.SHADOW_THICK or Patrol.THICK
        dot:SetSize(size, size)
        pool[index] = dot
    end
    return dot
end


function Patrol.Curve(points, loop)
    local n = #points
    local function P(i)
        if loop then return points[(i - 1) % n + 1] end
        if i < 1 then i = 1 elseif i > n then i = n end
        return points[i]
    end
    local out = {}
    for i = 1, loop and n or (n - 1) do
        local p0, p1, p2, p3 = P(i - 1), P(i), P(i + 1), P(i + 2)
        for s = 0, 15 do
            local t = s / 16
            local t2, t3 = t * t, t * t * t
            out[#out + 1] = {
                x = 0.5 * (2 * p1.x + (p2.x - p0.x) * t + (2 * p0.x - 5 * p1.x + 4 * p2.x - p3.x) * t2
                    + (3 * p1.x - p0.x - 3 * p2.x + p3.x) * t3),
                y = 0.5 * (2 * p1.y + (p2.y - p0.y) * t + (2 * p0.y - 5 * p1.y + 4 * p2.y - p3.y) * t2
                    + (3 * p1.y - p0.y - 3 * p2.y + p3.y) * t3),
            }
        end
    end
    local last = loop and points[1] or points[n]
    out[#out + 1] = { x = last.x, y = last.y }
    return out
end



function Patrol.Path(target, width, height)
    if type(target.patrol) ~= "table" or not width or not height or width <= 1 or height <= 1 then return nil end
    local key = math.floor(width + 0.5) .. "x" .. math.floor(height + 0.5)
    local cached = target._fdjPatrolPath
    if cached and cached.key == key then return cached end
    local points = {}
    for _, p in ipairs(target.patrol) do
        local px, py = tonumber(p[1] or p.x), tonumber(p[2] or p.y)
        if px and py then points[#points + 1] = { x = px * width, y = py * height } end
    end
    if #points < 2 then return nil end
    local curve = Patrol.Curve(points, target.patrolLoop ~= false)
    local cum, total = { 0 }, 0
    for i = 2, #curve do
        local dx, dy = curve[i].x - curve[i - 1].x, curve[i].y - curve[i - 1].y
        total = total + math.sqrt(dx * dx + dy * dy)
        cum[i] = total
    end
    if total <= 0 then return nil end
    cached = { key = key, curve = curve, cum = cum, total = total, loop = target.patrolLoop ~= false }
    target._fdjPatrolPath = cached
    return cached
end


function Patrol.Position(target, marker, parent)
    local width, height = parent:GetWidth(), parent:GetHeight()
    local path = Patrol.Path(target, width, height)
    if not path then return nil end
    local now = (GetTime and GetTime()) or 0
    local st = Patrol.state[target]
    if not st then
        st = { dist = 0, last = now }
        Patrol.state[target] = st
    end
    local dt = now - st.last
    st.last = now
    if dt < 0 or dt > 0.5 then dt = 0 end
    local lap = math.max(6, math.min(16, path.total / 16))
    local span = path.loop and path.total or path.total * 2
    if not (marker and marker.IsMouseOver and marker:IsMouseOver()) then
        st.dist = (st.dist + dt * path.total / lap) % span
    end
    local d = st.dist
    if not path.loop and d > path.total then d = span - d end
    local cum, curve = path.cum, path.curve
    local lo, hi = 1, #cum
    while hi - lo > 1 do
        local mid = math.floor((lo + hi) / 2)
        if cum[mid] <= d then lo = mid else hi = mid end
    end
    local seg = cum[hi] - cum[lo]
    local f = seg > 0 and (d - cum[lo]) / seg or 0
    local a, b = curve[lo], curve[hi]
    return (a.x + (b.x - a.x) * f) / width, (a.y + (b.y - a.y) * f) / height
end

function Patrol.Update(parent, currentMapID)
    local list = {}
    for _, target in pairs(mapTargets) do
        if type(target.patrol) == "table" and #target.patrol >= 2 and target.mapID == currentMapID then
            list[#list + 1] = target
        end
    end
    local width, height = parent:GetWidth(), parent:GetHeight()
    if #list == 0 or not width or not height or width <= 1 or height <= 1 then
        Patrol.Hide()
        return
    end
    table.sort(list, function(a, b) return tostring(a._fdjKey) < tostring(b._fdjKey) end)
    local key = tostring(currentMapID) .. ":" .. math.floor(width + 0.5) .. "x" .. math.floor(height + 0.5)
    for _, target in ipairs(list) do key = key .. ":" .. tostring(target._fdjKey) end
    if not Patrol.frame then
        Patrol.frame = CreateFrame("Frame", nil, parent)
        Patrol.frame:EnableMouse(false)
    end
    local frame = Patrol.frame
    if frame:GetParent() ~= parent then
        frame:SetParent(parent)
        Patrol.key = nil
    end
    frame:ClearAllPoints()
    frame:SetAllPoints(parent)
    frame:SetFrameLevel(9990)
    frame:Show()
    if Patrol.key == key then return end
    Patrol.key = key

    local usedLines, usedJoints = 0, 0
    for _, target in ipairs(list) do
        local path = Patrol.Path(target, width, height)
        local curve = path and path.curve or {}
        for i = 1, #curve do
            local a = curve[i]
            usedJoints = usedJoints + 1
            for _, shadow in ipairs({ true, false }) do
                local dot = Patrol.Joint(usedJoints, shadow)
                dot:ClearAllPoints()
                dot:SetPoint("CENTER", frame, "TOPLEFT", a.x, -a.y)
                dot:Show()
            end
            local b = curve[i + 1]
            if b then
                usedLines = usedLines + 1
                for _, shadow in ipairs({ true, false }) do
                    local line = Patrol.Line(usedLines, shadow)
                    if line then
                        line:SetStartPoint("TOPLEFT", frame, a.x, -a.y)
                        line:SetEndPoint("TOPLEFT", frame, b.x, -b.y)
                        line:Show()
                    end
                end
            end
        end
    end
    for i = usedLines + 1, #Patrol.lines do Patrol.lines[i]:Hide() end
    for i = usedLines + 1, #Patrol.shadowLines do Patrol.shadowLines[i]:Hide() end
    for i = usedJoints + 1, #Patrol.joints do Patrol.joints[i]:Hide() end
    for i = usedJoints + 1, #Patrol.shadowJoints do Patrol.shadowJoints[i]:Hide() end
end
end




local routeGeometryCache = { key = nil, segments = nil }


local ROUTE_COLOR = { 0.95, 0.08, 0.05 }
local ROUTE_HOVER_COLOR = { 1.00, 0.55, 0.15 }
local ROUTE_HOVER_DISTANCE = 8
local routeHovered = false

local HideRouteWaypointsHook

local function HideRouteOverlay()
    routeGeometryCache.key = nil
    routeGeometryCache.segments = nil
    if HideRouteWaypointsHook then HideRouteWaypointsHook() end
    for _, line in ipairs(routeOverlayLines) do line:Hide() end
    for _, line in ipairs(routeOverlayShadows) do line:Hide() end
    for _, dot in ipairs(routeOverlayDots) do dot:Hide() end
end



local routeRectCache = {}
local function MapRectOn(mapID, onMapID)
    if mapID == onMapID then return 0, 1, 0, 1 end
    local key = tostring(mapID) .. ":" .. tostring(onMapID)
    local cached = routeRectCache[key]
    if cached ~= nil then
        if cached == false then return nil end
        return cached[1], cached[2], cached[3], cached[4]
    end
    local result = false
    if C_Map and type(C_Map.GetMapRectOnMap) == "function" then
        local ok, minX, maxX, minY, maxY = pcall(C_Map.GetMapRectOnMap, mapID, onMapID)
        if ok and minX and maxX and minY and maxY and maxX > minX and maxY > minY then
            result = { minX, maxX, minY, maxY }
        end
    end
    routeRectCache[key] = result
    if not result then return nil end
    return result[1], result[2], result[3], result[4]
end



local function WorldRoundTrip(pointMapID, x, y, targetMapID)
    if not (C_Map and type(C_Map.GetWorldPosFromMapPos) == "function"
        and type(C_Map.GetMapPosFromWorldPos) == "function") then
        return nil
    end
    local pos = (type(CreateVector2D) == "function" and CreateVector2D(x, y)) or { x = x, y = y }
    local okWorld, continentID, worldPos = pcall(C_Map.GetWorldPosFromMapPos, pointMapID, pos)
    if not okWorld or not continentID or not worldPos then return nil end
    local okMap, _, mapPos = pcall(C_Map.GetMapPosFromWorldPos, continentID, worldPos, targetMapID)
    if not okMap or not mapPos then return nil end
    local mx, my = mapPos.x, mapPos.y
    if (not mx or not my) and mapPos.GetXY then mx, my = mapPos:GetXY() end
    return mx, my
end






local routeAncestorCache = {}
local function MapIsAncestorOf(ancestorID, mapID)
    if not ancestorID or not mapID or ancestorID == mapID then return false end
    local key = tostring(ancestorID) .. "<" .. tostring(mapID)
    local cached = routeAncestorCache[key]
    if cached ~= nil then return cached end
    local found = false
    if C_Map and type(C_Map.GetMapInfo) == "function" then
        local id, guard = mapID, 0
        while id and id ~= 0 and guard < 12 do
            local ok, info = pcall(C_Map.GetMapInfo, id)
            if not ok or not info then break end
            if info.parentMapID == ancestorID then found = true; break end
            id = info.parentMapID
            guard = guard + 1
        end
    end
    routeAncestorCache[key] = found
    return found
end

local function ProjectRoutePoint(point, targetMapID, continentID)
    local px, py = tonumber(point.x), tonumber(point.y)
    if not point.mapID or not px or not py then return nil end
    if point.mapID == targetMapID then return px, py end




    if MapIsAncestorOf(targetMapID, continentID) then
        local aMinX, aMaxX, aMinY, aMaxY = MapRectOn(point.mapID, continentID)
        local cMinX, cMaxX, cMinY, cMaxY = MapRectOn(continentID, targetMapID)
        if not aMinX or not cMinX then return nil end
        local cx = aMinX + (aMaxX - aMinX) * px
        local cy = aMinY + (aMaxY - aMinY) * py
        return cMinX + (cMaxX - cMinX) * cx, cMinY + (cMaxY - cMinY) * cy
    end

    local aMinX, aMaxX, aMinY, aMaxY = MapRectOn(point.mapID, continentID)
    local tMinX, tMaxX, tMinY, tMaxY = MapRectOn(targetMapID, continentID)
    if aMinX and tMinX then
        local cx = aMinX + (aMaxX - aMinX) * px
        local cy = aMinY + (aMaxY - aMinY) * py
        return (cx - tMinX) / (tMaxX - tMinX), (cy - tMinY) / (tMaxY - tMinY)
    end
    return WorldRoundTrip(point.mapID, px, py, targetMapID)
end


local function RoutePointOnMap(routeMapID, point)
    return ProjectRoutePoint(point, routeMapID, routeMapID)
end







local function GetRouteOverlayFrame(canvas)
    if not canvas then return nil end

    if not routeOverlayFrame then
        routeOverlayFrame = CreateFrame("Frame", nil, canvas)
        routeOverlayFrame:EnableMouse(false)
    elseif routeOverlayCanvas ~= canvas then
        routeOverlayFrame:SetParent(canvas)
    end

    routeOverlayCanvas = canvas
    routeOverlayFrame:ClearAllPoints()
    routeOverlayFrame:SetAllPoints(canvas)



    if type(routeOverlayFrame.SetFrameStrata) == "function" then
        routeOverlayFrame:SetFrameStrata("HIGH")
    end
    if type(routeOverlayFrame.SetFrameLevel) == "function" then
        local baseLevel = (type(canvas.GetFrameLevel) == "function" and canvas:GetFrameLevel()) or 0
        routeOverlayFrame:SetFrameLevel(math.max(baseLevel + 500, 10000))
    end
    routeOverlayFrame:Show()
    return routeOverlayFrame
end

local function ResetRouteOverlayForParent(parent)
    if routeOverlayParent == parent then return end
    HideRouteOverlay()
    routeOverlayParent = parent
    routeOverlayLines = {}
    routeOverlayShadows = {}
    routeOverlayDots = {}
end

local ROUTE_LINE_THICKNESS = 3
local ROUTE_SHADOW_THICKNESS = 6

local function EnsureRouteLine(parent, index, shadow)
    local pool = shadow and routeOverlayShadows or routeOverlayLines
    local line = pool[index]
    if not line and parent and type(parent.CreateLine) == "function" then
        line = parent:CreateLine(nil, "OVERLAY", nil, shadow and 5 or 6)
        if shadow then
            line:SetColorTexture(0.05, 0.01, 0.01, 0.75)
        else
            local c = routeHovered and ROUTE_HOVER_COLOR or ROUTE_COLOR
            line:SetColorTexture(c[1], c[2], c[3], 1.00)
        end
        pool[index] = line
    end
    if line then
        line:SetThickness(shadow and ROUTE_SHADOW_THICKNESS or ROUTE_LINE_THICKNESS)
    end
    return line
end




local function EnsureRouteDot(parent, index, shadow)
    local slot = index * 2 - (shadow and 1 or 0)
    local dot = routeOverlayDots[slot]
    if not dot and parent then
        dot = parent:CreateTexture(nil, "OVERLAY", nil, shadow and 5 or 6)
        dot:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask")
        if shadow then
            dot:SetVertexColor(0.05, 0.01, 0.01, 0.75)
        else
            local c = routeHovered and ROUTE_HOVER_COLOR or ROUTE_COLOR
            dot:SetVertexColor(c[1], c[2], c[3], 1.00)
        end
        routeOverlayDots[slot] = dot
    end
    if dot then
        local size = shadow and ROUTE_SHADOW_THICKNESS or ROUTE_LINE_THICKNESS
        dot:SetSize(size, size)
    end
    return dot
end




local function CatmullRomRun(run, out, stepPx)
    local n = #run
    if n == 1 then out[#out + 1] = run[1]; return end
    local function P(i)
        if i < 1 then
            return { x = 2 * run[1].x - run[2].x, y = 2 * run[1].y - run[2].y }
        elseif i > n then
            return { x = 2 * run[n].x - run[n - 1].x, y = 2 * run[n].y - run[n - 1].y }
        end
        return run[i]
    end
    local function tj(ti, a, b)
        local dx, dy = b.x - a.x, b.y - a.y
        local d = math.sqrt(dx * dx + dy * dy)
        return ti + math.max(math.sqrt(d), 1e-4)
    end
    for i = 1, n - 1 do
        local p0, p1, p2, p3 = P(i - 1), P(i), P(i + 1), P(i + 2)
        local t0 = 0
        local t1 = tj(t0, p0, p1)
        local t2 = tj(t1, p1, p2)
        local t3 = tj(t2, p2, p3)
        local dx, dy = p2.x - p1.x, p2.y - p1.y
        local steps = math.max(1, math.min(24, math.floor(math.sqrt(dx * dx + dy * dy) / stepPx + 0.5)))
        out[#out + 1] = { x = p1.x, y = p1.y }
        for s = 1, steps - 1 do
            local t = t1 + (t2 - t1) * (s / steps)
            local a1x = (t1 - t) / (t1 - t0) * p0.x + (t - t0) / (t1 - t0) * p1.x
            local a1y = (t1 - t) / (t1 - t0) * p0.y + (t - t0) / (t1 - t0) * p1.y
            local a2x = (t2 - t) / (t2 - t1) * p1.x + (t - t1) / (t2 - t1) * p2.x
            local a2y = (t2 - t) / (t2 - t1) * p1.y + (t - t1) / (t2 - t1) * p2.y
            local a3x = (t3 - t) / (t3 - t2) * p2.x + (t - t2) / (t3 - t2) * p3.x
            local a3y = (t3 - t) / (t3 - t2) * p2.y + (t - t2) / (t3 - t2) * p3.y
            local b1x = (t2 - t) / (t2 - t0) * a1x + (t - t0) / (t2 - t0) * a2x
            local b1y = (t2 - t) / (t2 - t0) * a1y + (t - t0) / (t2 - t0) * a2y
            local b2x = (t3 - t) / (t3 - t1) * a2x + (t - t1) / (t3 - t1) * a3x
            local b2y = (t3 - t) / (t3 - t1) * a2y + (t - t1) / (t3 - t1) * a3y
            out[#out + 1] = {
                x = (t2 - t) / (t2 - t1) * b1x + (t - t1) / (t2 - t1) * b2x,
                y = (t2 - t) / (t2 - t1) * b1y + (t - t1) / (t2 - t1) * b2y,
            }
        end
    end
    out[#out + 1] = { x = run[n].x, y = run[n].y }
end

local function SmoothRoutePixels(points, stepPx)
    local out = {}
    local run = {}
    for i, p in ipairs(points) do
        run[#run + 1] = p
        if (p.corner and #run > 1) or i == #points then
            local seg = {}
            CatmullRomRun(run, seg, stepPx)
            local startIndex = (#out > 0) and 2 or 1
            for k = startIndex, #seg do out[#out + 1] = seg[k] end
            run = { p }
        end
    end
    return out
end


local function ClipSegment(x1, y1, x2, y2, w, h)
    local dx, dy = x2 - x1, y2 - y1
    local t0, t1 = 0, 1
    local p = { -dx, dx, -dy, dy }
    local q = { x1, w - x1, y1, h - y1 }
    for i = 1, 4 do
        if p[i] == 0 then
            if q[i] < 0 then return nil end
        else
            local r = q[i] / p[i]
            if p[i] < 0 then
                if r > t1 then return nil end
                if r > t0 then t0 = r end
            else
                if r < t0 then return nil end
                if r < t1 then t1 = r end
            end
        end
    end
    return x1 + t0 * dx, y1 + t0 * dy, x1 + t1 * dx, y1 + t1 * dy
end

local function BuildRouteSegments(currentMapID, width, height)
    local continentID = activeRouteMap.mapID
    local projected = {}
    for _, point in ipairs(activeRouteMap.points or {}) do
        local x, y = ProjectRoutePoint(point, currentMapID, continentID)
        if x and y then
            projected[#projected + 1] = { x = x * width, y = y * height, corner = point.corner }
        end
    end
    if #projected < 2 then return {} end


    local near = false
    for _, p in ipairs(projected) do
        if p.x >= -width * 0.05 and p.x <= width * 1.05 and p.y >= -height * 0.05 and p.y <= height * 1.05 then
            near = true
            break
        end
    end
    if not near then return {} end


    local smooth = SmoothRoutePixels(projected, 4)
    local segments = {}
    for i = 1, #smooth - 1 do
        local a, b = smooth[i], smooth[i + 1]
        local x1, y1, x2, y2 = ClipSegment(a.x, a.y, b.x, b.y, width, height)
        if x1 and ((x2 - x1) ~= 0 or (y2 - y1) ~= 0) then
            segments[#segments + 1] = { x1, y1, x2, y2 }
        end
    end
    return segments
end




local routeWaypointFrames = {}
local routeHoverButton
local routeHoverDriver
local ClearRouteOnMap

local function SetRouteTint(color)
    for _, line in ipairs(routeOverlayLines) do
        line:SetColorTexture(color[1], color[2], color[3], 1.00)
    end
    for slot, dot in pairs(routeOverlayDots) do
        if slot % 2 == 0 then dot:SetVertexColor(color[1], color[2], color[3], 1.00) end
    end
end

local WAYPOINT_ICONS = {
    flightpath = "Interface\\Minimap\\Tracking\\FlightMaster",
}

local function EnsureWaypointFrame(parent, index)
    local frame = routeWaypointFrames[index]
    if frame and frame:GetParent() ~= parent then frame:SetParent(parent) end
    if not frame then
        frame = CreateFrame("Frame", nil, parent)
        frame:SetSize(22, 22)
        frame:EnableMouse(true)
        frame.icon = frame:CreateTexture(nil, "ARTWORK")
        frame.icon:SetPoint("CENTER")
        frame.icon:SetSize(20, 20)
        frame:SetScript("OnEnter", function(self)
            if not GameTooltip or not self.waypoint then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(L(self.waypoint.titleKey), 1, 0.82, 0)
            if self.waypoint.textKey then
                GameTooltip:AddLine(L(self.waypoint.textKey), 1, 1, 1, true)
            end
            GameTooltip:AddLine(L("ROUTE_REMOVE_HINT"), 0.6, 0.6, 0.6)
            GameTooltip:Show()
        end)
        frame:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
        frame:SetScript("OnMouseUp", function(self, button)
            if button == "RightButton" then
                if ClearRouteOnMap then ClearRouteOnMap() end
            elseif button == "LeftButton" and self.opensMapID and WorldMapFrame
                and type(WorldMapFrame.SetMapID) == "function" then
                if GameTooltip then GameTooltip:Hide() end
                pcall(WorldMapFrame.SetMapID, WorldMapFrame, self.opensMapID)
            end
        end)
        routeWaypointFrames[index] = frame
    end
    frame:SetFrameLevel(10001)
    return frame
end

local function HideRouteWaypoints()
    for _, frame in ipairs(routeWaypointFrames) do frame:Hide() end
end
HideRouteWaypointsHook = HideRouteWaypoints



local function UpdateRouteWaypoints(parent, currentMapID, width, height)
    local waypoints = activeRouteMap and activeRouteMap.waypoints
    if not waypoints or #waypoints == 0 then HideRouteWaypoints(); return end
    local canvasScale = parent:GetScale() or 1
    if canvasScale <= 0 then canvasScale = 1 end
    local shown = 0
    for i, waypoint in ipairs(waypoints) do
        local frame = EnsureWaypointFrame(parent, i)
        local x, y = ProjectRoutePoint(waypoint, currentMapID, activeRouteMap.mapID)
        if frame and x and y and x >= 0 and x <= 1 and y >= 0 and y <= 1 then
            frame.waypoint = waypoint
            if waypoint.mapID ~= currentMapID then
                frame.opensMapID = waypoint.mapID
            else
                frame.opensMapID = nil
            end
            frame.icon:SetTexture(WAYPOINT_ICONS[waypoint.icon] or WAYPOINT_ICONS.flightpath)
            frame:SetScale(1 / canvasScale)
            frame:ClearAllPoints()
            frame:SetPoint("CENTER", parent, "TOPLEFT", width * x * canvasScale, -height * y * canvasScale)
            frame:Show()
            shown = i
        elseif frame then
            frame:Hide()
        end
    end
    for i = #waypoints + 1, #routeWaypointFrames do routeWaypointFrames[i]:Hide() end
end

local function DistanceToSegmentSq(px, py, x1, y1, x2, y2)
    local dx, dy = x2 - x1, y2 - y1
    local len = dx * dx + dy * dy
    local t = 0
    if len > 0 then
        t = ((px - x1) * dx + (py - y1) * dy) / len
        if t < 0 then t = 0 elseif t > 1 then t = 1 end
    end
    local qx, qy = x1 + t * dx - px, y1 + t * dy - py
    return qx * qx + qy * qy
end

local function EnsureRouteHoverButton(parent)
    if not routeHoverButton then
        routeHoverButton = CreateFrame("Button", nil, parent)
        routeHoverButton:SetSize(24, 24)
        routeHoverButton:RegisterForClicks("RightButtonUp")

        if type(routeHoverButton.SetPassThroughButtons) == "function" then
            pcall(routeHoverButton.SetPassThroughButtons, routeHoverButton, "LeftButton", "MiddleButton")
        end
        routeHoverButton:SetScript("OnClick", function(_, button)
            if button == "RightButton" and ClearRouteOnMap then ClearRouteOnMap() end
        end)
        routeHoverButton:Hide()
    end
    if routeHoverButton:GetParent() ~= parent then routeHoverButton:SetParent(parent) end
    routeHoverButton:SetFrameLevel(9999)
    return routeHoverButton
end

local function SetRouteHovered(hovered, parent)
    if hovered == routeHovered then return end
    routeHovered = hovered
    SetRouteTint(hovered and ROUTE_HOVER_COLOR or ROUTE_COLOR)
    if hovered then
        if GameTooltip and routeHoverButton then
            GameTooltip:SetOwner(routeHoverButton, "ANCHOR_NONE")
            GameTooltip:ClearAllPoints()

            GameTooltip:SetPoint("LEFT", routeHoverButton, "RIGHT", 10, 0)
            GameTooltip:SetText(L("ROUTE_REMOVE_HINT"), 1, 1, 1)
            GameTooltip:Show()
        end
    else
        if routeHoverButton then routeHoverButton:Hide() end
        if GameTooltip and routeHoverButton and GameTooltip:GetOwner() == routeHoverButton then
            GameTooltip:Hide()
        end
    end
end

local function UpdateRouteHover()
    local segments = routeGeometryCache.segments
    local parent = routeOverlayParent
    if not activeRouteMap or not segments or #segments == 0 or not parent
        or not WorldMapFrame or not WorldMapFrame:IsShown() or not parent:IsVisible() then
        SetRouteHovered(false)
        return
    end

    for _, frame in ipairs(routeWaypointFrames) do
        if frame:IsShown() and frame:IsMouseOver() then SetRouteHovered(false); return end
    end
    local scroll = WorldMapFrame.ScrollContainer
    if (scroll and not scroll:IsMouseOver()) or (not scroll and not parent:IsMouseOver()) then
        SetRouteHovered(false)
        return
    end

    local scale = parent:GetEffectiveScale()
    local left, top = parent:GetLeft(), parent:GetTop()
    if not scale or scale <= 0 or not left or not top then SetRouteHovered(false); return end
    local cx, cy = GetCursorPosition()
    local px, py = cx / scale - left, top - cy / scale

    local uiScale = (UIParent and UIParent:GetEffectiveScale()) or 1
    local threshold = ROUTE_HOVER_DISTANCE * uiScale / scale
    local thresholdSq = threshold * threshold
    local near = false
    for _, seg in ipairs(segments) do
        if DistanceToSegmentSq(px, py, seg[1], seg[2], seg[3], seg[4]) <= thresholdSq then
            near = true
            break
        end
    end

    if near then
        local button = EnsureRouteHoverButton(parent)
        local canvasScale = parent:GetScale() or 1
        if canvasScale <= 0 then canvasScale = 1 end
        button:SetScale(1 / canvasScale)
        button:ClearAllPoints()
        button:SetPoint("CENTER", parent, "TOPLEFT", px * canvasScale, -py * canvasScale)
        button:Show()
        SetRouteHovered(true, parent)
    else
        SetRouteHovered(false)
    end
end

local function StartRouteHoverDriver()
    if routeHoverDriver then routeHoverDriver:Show(); return end
    routeHoverDriver = CreateFrame("Frame")
    routeHoverDriver.elapsed = 0
    routeHoverDriver:SetScript("OnUpdate", function(self, elapsed)
        if not activeRouteMap then self:Hide(); SetRouteHovered(false); return end
        self.elapsed = self.elapsed + elapsed
        if self.elapsed < 0.02 then return end
        self.elapsed = 0
        UpdateRouteHover()
    end)
end



local routeMapInsideCache = {}
local function MapIsInsideContinent(mapID, continentID)
    if mapID == continentID then return true end
    local key = tostring(mapID) .. ">" .. tostring(continentID)
    local cached = routeMapInsideCache[key]
    if cached ~= nil then return cached end
    local inside = false
    if C_Map and type(C_Map.GetMapInfo) == "function" then
        local id, guard = mapID, 0
        while id and id ~= 0 and guard < 12 do
            local ok, info = pcall(C_Map.GetMapInfo, id)
            if not ok or not info then break end
            if info.parentMapID == continentID then inside = true; break end
            id = info.parentMapID
            guard = guard + 1
        end
    end
    routeMapInsideCache[key] = inside
    return inside
end






local routeStability = { key = nil, stable = false }
local routeMapChangeHooked = false
local function HookRouteMapChanges()
    if routeMapChangeHooked or not WorldMapFrame or type(hooksecurefunc) ~= "function" then return end
    if type(WorldMapFrame.OnMapChanged) == "function" then
        routeMapChangeHooked = pcall(hooksecurefunc, WorldMapFrame, "OnMapChanged", function()
            routeStability.key = nil
            routeStability.stable = false
            HideRouteOverlay()
        end)
    end
end

local function UpdateRouteOverlay()
    if not activeRouteMap or not WorldMapFrame or not WorldMapFrame:IsShown() then
        routeStability.key = nil
        routeStability.stable = false
        HideRouteOverlay()
        return
    end

    local currentMapID = GetCurrentMapID()
    if not currentMapID or not (MapIsInsideContinent(currentMapID, activeRouteMap.mapID)
        or MapIsAncestorOf(currentMapID, activeRouteMap.mapID)) then
        routeStability.key = nil
        routeStability.stable = false
        HideRouteOverlay()
        return
    end

    local canvas = GetWorldMapCanvasChild()
    if not canvas then return end
    local parent = GetRouteOverlayFrame(canvas)
    if not parent then return end
    if routeOverlayParent ~= parent then routeGeometryCache.key = nil end
    ResetRouteOverlayForParent(parent)



    local width, height = canvas:GetWidth(), canvas:GetHeight()
    if not width or not height or width <= 1 or height <= 1 then return end

    local key = tostring(activeRouteMap) .. ":" .. currentMapID .. ":" .. math.floor(width + 0.5) .. "x" .. math.floor(height + 0.5)

    if routeStability.key ~= key then

        routeStability.key = key
        routeStability.stable = false
        HideRouteOverlay()
        return
    end
    routeStability.stable = true



    if routeOverlayFrame then
        if type(routeOverlayFrame.SetFrameStrata) == "function" then
            routeOverlayFrame:SetFrameStrata("HIGH")
        end
        if type(routeOverlayFrame.SetFrameLevel) == "function" then
            local baseLevel = (type(canvas.GetFrameLevel) == "function" and canvas:GetFrameLevel()) or 0
            routeOverlayFrame:SetFrameLevel(math.max(baseLevel + 500, 10000))
        end
    end

    UpdateRouteWaypoints(parent, currentMapID, width, height)
    if routeGeometryCache.key == key and routeGeometryCache.drawn then return end

    local segments = BuildRouteSegments(currentMapID, width, height)
    routeGeometryCache.key = key
    routeGeometryCache.segments = segments

    if #segments == 0 then
        HideRouteOverlay()
        routeGeometryCache.key = key
        routeGeometryCache.drawn = true
        return
    end

    for i, seg in ipairs(segments) do
        local x1, y1, x2, y2 = seg[1], -seg[2], seg[3], -seg[4]

        local shadow = EnsureRouteLine(parent, i, true)
        if shadow then
            shadow:SetStartPoint("TOPLEFT", parent, x1, y1)
            shadow:SetEndPoint("TOPLEFT", parent, x2, y2)
            shadow:Show()
        end
        local line = EnsureRouteLine(parent, i, false)
        if line then
            line:SetStartPoint("TOPLEFT", parent, x1, y1)
            line:SetEndPoint("TOPLEFT", parent, x2, y2)
            line:Show()
        end

        for _, isShadow in ipairs({ true, false }) do
            local dot = EnsureRouteDot(parent, i, isShadow)
            if dot then
                dot:ClearAllPoints()
                dot:SetPoint("CENTER", parent, "TOPLEFT", x1, y1)
                dot:Show()
            end
        end
    end

    local n = #segments
    for i = n + 1, #routeOverlayLines do routeOverlayLines[i]:Hide() end
    for i = n + 1, #routeOverlayShadows do routeOverlayShadows[i]:Hide() end
    for slot = n * 2 + 1, #routeOverlayDots do
        if routeOverlayDots[slot] then routeOverlayDots[slot]:Hide() end
    end
    routeGeometryCache.drawn = true
    SetRouteTint(routeHovered and ROUTE_HOVER_COLOR or ROUTE_COLOR)
end

local function UpdateMapMarkers()
    if not WorldMapFrame or not WorldMapFrame:IsShown() then
        for _, marker in pairs(mapMarkers) do marker:Hide() end
        FDJ.MapPatrol.Hide()
        return false
    end

    local currentMapID = GetCurrentMapID()
    local parent = GetWorldMapCanvasChild()
    if not parent then return true end

    for key, target in pairs(mapTargets) do
        local marker = EnsureMarkerForTarget(target)
        if marker then
            if currentMapID and currentMapID ~= target.mapID then
                marker:Hide()
            else
                PositionMarker(marker, target, parent)
            end
        end
    end


    for key, marker in pairs(mapMarkers) do
        if not mapTargets[key] then marker:Hide() end
    end
    pcall(FDJ.MapPatrol.Update, parent, currentMapID)
    UpdateRouteOverlay()
    return true
end






local function StartQuestStartMapTicker()
    if questStartMapTicker then
        questStartMapTicker:Show()
        return
    end
    questStartMapTicker = CreateFrame("Frame")
    questStartMapTicker.elapsed = 0
    questStartMapTicker:SetScript("OnUpdate", function(self, elapsed)
        if not self.fdjMapHooked and WorldMapFrame and WorldMapFrame.HookScript then
            self.fdjMapHooked = true
            WorldMapFrame:HookScript("OnShow", function() self.elapsed = 0.05 self:Show() end)
        end
        self.elapsed = self.elapsed + elapsed
        if self.elapsed < 0.05 then return end
        self.elapsed = 0
        if UpdateMapMarkers() == false and self.fdjMapHooked then self:Hide() end
    end)
end

local function ForceWorldMapMapID(mapID)
    if not WorldMapFrame or not mapID then return false end
    if not WorldMapFrame:IsShown() then


        if InCombatLockdown and InCombatLockdown() then return false end
        local shown = false
        if type(ShowUIPanel) == "function" then shown = pcall(ShowUIPanel, WorldMapFrame) end
        if not shown then pcall(WorldMapFrame.Show, WorldMapFrame) end
    end
    if type(WorldMapFrame.SetMapID) == "function" then
        local ok = pcall(WorldMapFrame.SetMapID, WorldMapFrame, mapID)
        if ok then return true end
    end
    return false
end

local function ShowRecordedLocationOnMap(loc, fallbackText)
    if not loc then return end

    local key = TargetKey(loc)
    if not key then return end
    local target = {}
    for k, v in pairs(loc) do target[k] = v end
    target._fdjKey = key

    target.questTitle = FDJ.pendingMarkerQuestTitle
    FDJ.pendingMarkerQuestTitle = nil

    target.turnIn = FDJ.pendingMarkerTurnIn and true or nil
    FDJ.pendingMarkerTurnIn = nil


    target.fdjAutoQuest = tonumber(FDJ.pendingMarkerQuestID)
    target.fdjAutoObjective = FDJ.pendingMarkerObjective and true or nil
    FDJ.pendingMarkerQuestID, FDJ.pendingMarkerObjective = nil, nil
    if target.fdjAutoQuest and FDJ.MapMarkers.SnapshotAutoClear then FDJ.MapMarkers.SnapshotAutoClear(target) end
    local existing = mapTargets[key]
    if existing and existing.raidMarkIndex then
        target.raidMarkIndex = existing.raidMarkIndex
    elseif IsTargetableNPCMarker(target) then
        target.raidMarkIndex = RaidMarkIndexForTarget(target)
    end
    mapTargets[key] = target

    if FDJ.SetWaypointArrow then FDJ.SetWaypointArrow(target) end





















    local padUI = InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled()
    if padUI and FDJ.GamePadMode and FDJ.GamePadMode() then
        StartQuestStartMapTicker()
        UpdateMapMarkers()
        if not (InCombatLockdown and InCombatLockdown()) then FDJ.padMapWanted = true end
        local padText = FreeText(target.label or fallbackText or "recorded location")
        padText = tostring(padText):gsub("%s*\226\128\148%s*", " - "):gsub("%s*\226\128\147%s*", " - ")
        if not padText:find(" - ", 1, true) and target.mapID and C_Map and C_Map.GetMapInfo then
            local ok, info = pcall(C_Map.GetMapInfo, target.mapID)
            if ok and info and info.name and info.name ~= "" then padText = padText .. " - " .. info.name end
        end

        local function Say()
            if not DEFAULT_CHAT_FRAME then return end
            local key
            if WorldMapFrame and WorldMapFrame:IsShown() then
                key = (GetCurrentMapID() == target.mapID) and "MAP_MARKED" or "MAP_PAD_ELSEWHERE"
            else
                key = "MAP_PAD_MARKED"
            end
            FDJ.ChatLine("|cffffd36bDungeonJournal:|r " .. L(key, padText))
        end
        if C_Timer and C_Timer.After then C_Timer.After(0.2, Say) else Say() end
        return
    end

    local opened = false
    local inCombat = InCombatLockdown and InCombatLockdown()
    if inCombat then


        opened = ForceWorldMapMapID(target.mapID)
        if not opened and FDJ.RememberCombatMapSpot then FDJ.RememberCombatMapSpot(target.mapID) end
    else
        if C_Map and type(C_Map.OpenWorldMap) == "function" then
            local ok = pcall(C_Map.OpenWorldMap, target.mapID)
            opened = ok
        elseif type(OpenWorldMap) == "function" then
            local ok = pcall(OpenWorldMap, target.mapID)
            opened = ok
        end
        opened = ForceWorldMapMapID(target.mapID) or opened
    end
    StartQuestStartMapTicker()
    UpdateMapMarkers()

    if C_Timer and type(C_Timer.After) == "function" then
        for _, delay in ipairs({0.03, 0.10, 0.25, 0.50}) do
            C_Timer.After(delay, function()
                if not mapTargets[key] then return end
                ForceWorldMapMapID(target.mapID)
                UpdateMapMarkers()
            end)
        end
    end

    if DEFAULT_CHAT_FRAME then
        local mapText = FreeText(target.label or fallbackText or "recorded location")

        mapText = tostring(mapText):gsub("%s*\226\128\148%s*", " - "):gsub("%s*\226\128\147%s*", " - ")

        if not mapText:find(" - ", 1, true) and target.mapID and C_Map and C_Map.GetMapInfo then
            local ok, info = pcall(C_Map.GetMapInfo, target.mapID)
            if ok and info and info.name and info.name ~= "" then mapText = mapText .. " - " .. info.name end
        end
        if opened then
            FDJ.ChatLine("|cffffd36bDungeonJournal:|r " .. L("MAP_MARKED", mapText))
        elseif inCombat then
            local key = GetBindingKey and GetBindingKey("TOGGLEWORLDMAP")
            FDJ.ChatLine("|cffffd36bDungeonJournal:|r " .. L("MAP_COMBAT", key or "M"))
        else
            FDJ.ChatLine("|cffffd36bDungeonJournal:|r " .. L("MAP_OPEN_FAILED"))
        end
    end
end

local function ShowRouteOnMap(routeMap)
    if not routeMap or not routeMap.mapID or not routeMap.points or #routeMap.points < 2 then return end
    activeRouteMap = routeMap
    routeGeometryCache.key = nil
    HookRouteMapChanges()
    StartRouteHoverDriver()

    local opened = false
    if not (InCombatLockdown and InCombatLockdown()) then
        if C_Map and type(C_Map.OpenWorldMap) == "function" then
            opened = pcall(C_Map.OpenWorldMap, routeMap.mapID)
        elseif type(OpenWorldMap) == "function" then
            opened = pcall(OpenWorldMap, routeMap.mapID)
        end
    elseif FDJ.RememberCombatMapSpot and not (WorldMapFrame and WorldMapFrame:IsShown()) then
        FDJ.RememberCombatMapSpot(routeMap.mapID)
    end

    ForceWorldMapMapID(routeMap.mapID)
    StartQuestStartMapTicker()
    UpdateMapMarkers()

    if C_Timer and type(C_Timer.After) == "function" then
        for _, delay in ipairs({0.03, 0.10, 0.25, 0.50}) do
            C_Timer.After(delay, function()
                if activeRouteMap ~= routeMap then return end
                ForceWorldMapMapID(routeMap.mapID)
                UpdateMapMarkers()
            end)
        end
    end
end


ClearRouteOnMap = function()
    activeRouteMap = nil
    SetRouteHovered(false)
    if routeHoverButton then routeHoverButton:Hide() end
    HideRouteOverlay()
    if GameTooltip then GameTooltip:Hide() end
end

local function ShowQuestStartOnMap(quest)
    if not quest then return end
    local loc = QUEST_START_MAPS[quest.id]
    if not loc then return end
    ShowRecordedLocationOnMap(loc, quest.pickup or quest.name)
end

FDJ.MapMarkers = FDJ.MapMarkers or {}
FDJ.MapMarkers.ShowRecordedLocationOnMap = ShowRecordedLocationOnMap










function FDJ.MapMarkers.EntrancePlaces()
    local list, keys = {}, {}
    for _, d in pairs(FDJ.DB or {}) do
        local e = type(d) == "table" and d.entrance or nil
        local key = type(e) == "table" and e.mapID and TargetKey(e) or nil
        if key and not keys[key] then keys[key] = true list[#list + 1] = { key = key, place = e } end
    end
    FDJ.MapMarkers.allPlaceKeys = keys
    return list
end
function FDJ.MapMarkers.AllPlacesOn()
    return type(ForeverDungeonJournalDB) == "table" and ForeverDungeonJournalDB.allPlaces == true
end
function FDJ.MapMarkers.AddAllPlaces()
    local db = ForeverDungeonJournalDB
    local off = type(db) == "table" and type(db.allPlacesOff) == "table" and db.allPlacesOff or {}
    for _, one in ipairs(FDJ.MapMarkers.EntrancePlaces()) do
        if not off[one.key] and not mapTargets[one.key] then
            local target = {}
            for k, v in pairs(one.place) do target[k] = v end
            target._fdjKey = one.key
            mapTargets[one.key] = target
        end
    end
    StartQuestStartMapTicker()
    UpdateMapMarkers()
end
function FDJ.MapMarkers.SetAllPlaces(on)
    ForeverDungeonJournalDB = type(ForeverDungeonJournalDB) == "table" and ForeverDungeonJournalDB or {}
    local db = ForeverDungeonJournalDB
    db.allPlaces, db.allPlacesOff = on and true or nil, nil
    if on then
        FDJ.MapMarkers.AddAllPlaces()
    else
        for _, one in ipairs(FDJ.MapMarkers.EntrancePlaces()) do
            if mapTargets[one.key] then RemoveTarget(mapTargets[one.key], true) end
        end
        UpdateMapMarkers()
    end
end
do
    local login = CreateFrame("Frame")
    login:RegisterEvent("PLAYER_LOGIN")
    login:SetScript("OnEvent", function()
        if FDJ.MapMarkers.AllPlacesOn() then pcall(FDJ.MapMarkers.AddAllPlaces) end
    end)
end
FDJ.MapMarkers.ShowRouteOnMap = ShowRouteOnMap
FDJ.MapMarkers.ClearRouteOnMap = ClearRouteOnMap
FDJ.MapMarkers.ShowQuestStartOnMap = ShowQuestStartOnMap
FDJ.MapMarkers.UpdateMapMarkers = UpdateMapMarkers
FDJ.MapMarkers.ConfigureTargetAndMarkAction = ConfigureTargetAndMarkAction
FDJ.MapMarkers.ApplyQuestGiverRaidMark = ApplyQuestGiverRaidMark
FDJ.MapMarkers.RaidMarkIndexForTarget = RaidMarkIndexForTarget
FDJ.MapMarkers.QuestGiverName = QuestGiverName








FDJ.MapMarkers.InitAutoClear = function()
    local justTurnedIn = {}
    local function State(id)
        return {
            log = (FDJ.IsQuestInLog and FDJ.IsQuestInLog(id)) and true or false,
            done = (justTurnedIn[id] or (FDJ.QuestTurnedIn and FDJ.QuestTurnedIn(id))) and true or false,
            finished = (FDJ.IsQuestFinished and FDJ.IsQuestFinished(id)) and true or false,
        }
    end
    FDJ.MapMarkers.SnapshotAutoClear = function(target)
        if target and target.fdjAutoQuest then target.fdjAutoWas = State(target.fdjAutoQuest) end
    end
    local function Sweep()
        local gone = {}
        for _, target in pairs(mapTargets) do
            local id, was = target.fdjAutoQuest, target.fdjAutoWas
            if id and was then
                local now = State(id)
                local handedIn = now.done and not was.done
                local clear
                if target.turnIn then
                    clear = handedIn
                elseif target.fdjAutoObjective then
                    clear = handedIn or (now.finished and not was.finished)
                else
                    clear = handedIn or (now.log and not was.log)
                end
                if clear then gone[#gone + 1] = target end
            end
        end
        for _, target in ipairs(gone) do RemoveTarget(target) end
        if #gone > 0 then UpdateMapMarkers() end
    end
    local watch = CreateFrame("Frame")
    watch:RegisterEvent("QUEST_ACCEPTED")
    watch:RegisterEvent("QUEST_TURNED_IN")
    watch:RegisterEvent("QUEST_LOG_UPDATE")






    local function NamesOf(id)
        local names = {}
        if C_QuestLog and type(C_QuestLog.GetTitleForQuestID) == "function" then
            local ok, title = pcall(C_QuestLog.GetTitleForQuestID, id)
            if ok and type(title) == "string" and title ~= "" then names[title] = true end
        end
        local function Add(name)
            if type(name) ~= "string" or name == "" then return end
            names[name] = true
            local shown = FDJ.LocalizeQuestField and FDJ.LocalizeQuestField(id, "name", name)
            if type(shown) == "string" and shown ~= "" then names[shown] = true end
        end
        for _, chain in pairs(FDJ.QUEST_PREREQ_CHAINS or {}) do
            if type(chain) == "table" then
                for _, step in ipairs(chain) do
                    if type(step) == "table" and step.id == id then Add(step.name) end
                end
            end
        end
        for _, dungeon in pairs(FDJ.DB or {}) do
            if type(dungeon) == "table" and type(dungeon.quests) == "table" then
                for _, quest in ipairs(dungeon.quests) do
                    if type(quest) == "table" and quest.id == id then Add(quest.name) end
                end
            end
        end
        return names
    end
    local function SweepByName(id)
        local names, gone = nil, {}
        for _, target in pairs(mapTargets) do
            if target.turnIn and not target.fdjAutoQuest and type(target.questTitle) == "string" then
                names = names or NamesOf(id)
                if names[target.questTitle] then gone[#gone + 1] = target end
            end
        end
        for _, target in ipairs(gone) do RemoveTarget(target) end
        if #gone > 0 then UpdateMapMarkers() end
    end
    watch:SetScript("OnEvent", function(_, event, a)
        if event == "QUEST_TURNED_IN" and tonumber(a) then justTurnedIn[tonumber(a)] = true end
        if next(mapTargets) == nil then return end
        if event == "QUEST_TURNED_IN" and tonumber(a) then pcall(SweepByName, tonumber(a)) end
        if next(mapTargets) == nil then return end
        local ok = pcall(Sweep)
        if not ok then return end
    end)
end
FDJ.MapMarkers.InitAutoClear()

FDJ.MapMarkers.QUEST_GIVER_MARK_PRIORITY = QUEST_GIVER_MARK_PRIORITY
FDJ.MapMarkers.QUEST_GIVER_MARK_NAMES = QUEST_GIVER_MARK_NAMES













local GAME_MAP_BUTTONS = { "WorldMapMicroButton", "MiniMapWorldMapButton" }
local combatClicks = {}

local function GameMapButtonName()
    for _, name in ipairs(GAME_MAP_BUTTONS) do
        local b = _G[name]
        if type(b) == "table" and b.Click then return name end
    end
end



local pendingSpot
local mapShowHooked = false
function FDJ.RememberCombatMapSpot(mapID)
    if not mapID then return end
    pendingSpot = { mapID = mapID, at = GetTime and GetTime() or 0 }
    if mapShowHooked or not (WorldMapFrame and WorldMapFrame.HookScript) then return end
    mapShowHooked = true
    WorldMapFrame:HookScript("OnShow", function()
        local spot = pendingSpot
        pendingSpot = nil
        if not spot or (GetTime and GetTime() - spot.at > 120) then return end
        local function Apply()
            if WorldMapFrame:IsShown() and WorldMapFrame.SetMapID then
                pcall(WorldMapFrame.SetMapID, WorldMapFrame, spot.mapID)
            end
        end
        Apply()
        if C_Timer and C_Timer.After then
            for _, delay in ipairs({ 0.03, 0.10, 0.25 }) do C_Timer.After(delay, Apply) end
        end
    end)
end


local function CoverRect(real)
    local l, b, w, h = real:GetLeft(), real:GetBottom(), real:GetWidth(), real:GetHeight()
    if not (l and b and w and h) then return nil end
    local s = real:GetEffectiveScale() / UIParent:GetEffectiveScale()
    return l * s, b * s, w * s, h * s
end

local function MakeCombatClick(i)
    if InCombatLockdown and InCombatLockdown() then return nil end
    local ok, o = pcall(CreateFrame, "Button", "ForeverDungeonJournalMapClick" .. i, UIParent, "SecureActionButtonTemplate")
    if not ok or not o then return nil end
    o:Hide()
    o:RegisterForClicks("LeftButtonUp")
    o:SetAttribute("useOnKeyDown", false)

    o:SetScript("OnEnter", function(self)
        local real = self.fdjReal
        if not (real and real:IsVisible()) then return end
        local enter = real:GetScript("OnEnter")
        if enter then pcall(enter, real) end
        if real.LockHighlight then real:LockHighlight() end
    end)
    o:SetScript("OnLeave", function(self)
        local real = self.fdjReal
        if real and real.UnlockHighlight then real:UnlockHighlight() end
        GameTooltip:Hide()
    end)

    o:SetScript("PostClick", function(self)
        local real = self.fdjReal
        if not (real and real:IsVisible()) then return end
        local open = real:GetScript("PostClick") or real:GetScript("OnClick")
        if open then pcall(open, real, "LeftButton", false) end
    end)
    local blocker = CreateFrame("Frame", nil, UIParent)
    blocker:EnableMouse(true)
    blocker:Hide()
    o.fdjBlocker = blocker
    return o
end


local combatWatch = CreateFrame("Frame")
combatWatch:Hide()
combatWatch.t = 0
combatWatch:SetScript("OnUpdate", function(self, elapsed)
    self.t = self.t + elapsed
    if self.t < 0.1 then return end
    self.t = 0
    for _, o in pairs(combatClicks) do
        if o:IsShown() then
            local real, r = o.fdjReal, o.fdjRect
            local stray = true
            if real and r and real:IsVisible() then
                local l, b, w, h = CoverRect(real)
                stray = not l or math.abs(l - r[1]) > 1 or math.abs(b - r[2]) > 1
                    or math.abs(w - r[3]) > 1 or math.abs(h - r[4]) > 1
            end
            if o.fdjBlocker:IsShown() ~= stray then o.fdjBlocker:SetShown(stray) end
        end
    end
end)



local function ArmCombatClicks()
    if InCombatLockdown and InCombatLockdown() then return end
    local journal = _G.ForeverDungeonJournalFrame
    local mapButton = GameMapButtonName()
    if not (journal and journal:IsVisible() and mapButton) then return end
    local armed = false
    for i, real in ipairs({ journal.questMapButton, journal.questTurninMapButton }) do
        if real and real:IsVisible() then
            combatClicks[i] = combatClicks[i] or MakeCombatClick(i)
            local o = combatClicks[i]
            local l, b, w, h = CoverRect(real)
            if o and l then
                o.fdjReal = real
                o.fdjRect = { l, b, w, h }
                o:SetAttribute("type", "macro")
                o:SetAttribute("macrotext", "/click " .. mapButton)
                o:SetFrameStrata(journal:GetFrameStrata())
                o:SetFrameLevel(math.min(9000, journal:GetFrameLevel() + 300))
                o:ClearAllPoints()
                o:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", l, b)
                o:SetSize(w, h)
                o:Show()
                local blocker = o.fdjBlocker
                blocker:SetFrameStrata(o:GetFrameStrata())
                blocker:SetFrameLevel(o:GetFrameLevel() + 1)
                blocker:ClearAllPoints()
                blocker:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", l, b)
                blocker:SetSize(w, h)
                blocker:Hide()
                armed = true
            end
        end
    end
    if armed then combatWatch:Show() end
end

local function DisarmCombatClicks()
    combatWatch:Hide()
    for _, o in pairs(combatClicks) do
        o:Hide()
        o.fdjBlocker:Hide()
        if o.fdjReal and o.fdjReal.UnlockHighlight then o.fdjReal:UnlockHighlight() end
        o.fdjReal = nil
    end
end

local combatEvents = CreateFrame("Frame")
combatEvents:RegisterEvent("PLAYER_LOGIN")
combatEvents:RegisterEvent("PLAYER_REGEN_DISABLED")
combatEvents:RegisterEvent("PLAYER_REGEN_ENABLED")
combatEvents:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_DISABLED" then
        pcall(ArmCombatClicks)
    elseif event == "PLAYER_REGEN_ENABLED" then
        pcall(DisarmCombatClicks)
    elseif event == "PLAYER_LOGIN" then
        for i = 1, 2 do combatClicks[i] = combatClicks[i] or MakeCombatClick(i) end

        local base = SlashCmdList and SlashCmdList.FOREVERDUNGEONJOURNAL
        if false and base then
            SlashCmdList.FOREVERDUNGEONJOURNAL = function(msg, ...)
                local cmd = tostring(msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
                if cmd == "devmap" then
                    local made, armed = 0, 0
                    for _, o in pairs(combatClicks) do
                        made = made + 1
                        if o:IsShown() then armed = armed + 1 end
                    end
                    local protected = WorldMapFrame and WorldMapFrame.IsProtected and WorldMapFrame:IsProtected()
                    print("|cffd8a83cDungeon Journal:|r map in combat (dev): game map button "
                        .. tostring(GameMapButtonName() or "NOT FOUND") .. ", secure buttons " .. made
                        .. ", armed now " .. armed .. ", world map protected " .. tostring(protected))
                    return
                end
                return base(msg, ...)
            end
        end
    end
end)





local dumpCleanup = CreateFrame("Frame")
dumpCleanup:RegisterEvent("PLAYER_LOGIN")
dumpCleanup:SetScript("OnEvent", function(self)
    self:UnregisterAllEvents()
    if type(ForeverDungeonJournalDB) == "table" then ForeverDungeonJournalDB.devMapDump = nil end
end)














do
    local pool = {}



    local STROKE = { { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 }, { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }
    function FDJ.StrokeIcon(owner, icon, size)
        if not owner or not icon then return end
        local tex = icon.GetTexture and icon:GetTexture()
        if not tex then return end
        local w = math.max(1, math.floor((size or 24) * 0.06 + 0.5))
        owner.fdjStroke = owner.fdjStroke or {}
        for i, o in ipairs(STROKE) do
            local s = owner.fdjStroke[i]
            if not s then
                s = owner:CreateTexture(nil, "ARTWORK")
                owner.fdjStroke[i] = s
            end
            s:SetTexture(tex)
            s:SetVertexColor(0, 0, 0, 1)
            s:ClearAllPoints()
            s:SetPoint("TOPLEFT", icon, "TOPLEFT", o[1] * w, o[2] * w)
            s:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", o[1] * w, o[2] * w)
            s:Show()
        end
    end

    local function L(key, ...)
        if FDJ.L then return FDJ.L(key, ...) end
        return key
    end

    local function Plain(v)
        if type(issecretvalue) == "function" and issecretvalue(v) then return nil end
        return v
    end


    local function Entry(q)
        local d = FDJ.DB and FDJ.DB[q.dungeon]
        local want = q.main or q.id
        for _, quest in ipairs((d and d.quests) or {}) do
            if type(quest) == "table" and quest.id == want then return quest end
        end
    end

    local function Shown(q, faction)
        local entry = Entry(q)
        if not entry then return false end
        if faction and FDJ.QuestMatchesFaction and not FDJ.QuestMatchesFaction(entry, faction) then return false end
        if FDJ.RPGQuestHidden and FDJ.RPGQuestHidden(q.dungeon, entry) then return false end
        return true
    end

    local function ItemName(id, fallback)
        local name


        local get = (C_Item and C_Item.GetItemInfo) or GetItemInfo
        if id and type(get) == "function" then
            local ok, n = pcall(get, id)
            if ok then name = Plain(n) end
        end
        if not name and id and C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, id) end
        if type(name) == "string" and name ~= "" then return name end
        return fallback or ""
    end

    local function Title(q)
        if FDJ.LocalizeQuestField then
            local ok, name = pcall(FDJ.LocalizeQuestField, q.id, "name", q.name)
            if ok and type(name) == "string" and name ~= "" then return name end
        end
        return q.name or ""
    end


    local function Lines(q)
        if q.textKey then return { L(q.textKey) } end
        local out = {}
        for _, act in ipairs(q.acts or {}) do
            if act == "start" then
                out[#out + 1] = L("QUEST_STARTS_HERE")
            elseif act == "end" then
                out[#out + 1] = L("TURN_IN_HERE")
            elseif act == "loot" then
                out[#out + 1] = L("MAP_OBJ_LOOT", ItemName(q.item, q.itemName))
            elseif act == "use" then
                out[#out + 1] = L("MAP_OBJ_USE")
            elseif act == "explore" then
                out[#out + 1] = L("MAP_OBJ_EXPLORE")
            end
        end
        return out
    end

    local function OnEnter(self)

        local npc = self.fdjNpc
        if type(npc) == "table" and type(npc.title) == "table" then
            local lang = (FDJ.GetLanguage and FDJ.GetLanguage()) or "enUS"
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(npc.title[lang] or npc.title.enUS or "", 1, 1, 1)
            GameTooltip:Show()
            return
        end
        local spots = self.fdjSpots
        if not spots then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        local first = true
        local function Add(text, r, g, b, wrap)
            if first then
                GameTooltip:SetText(text, r, g, b, 1, wrap)
                first = false
            else
                GameTooltip:AddLine(text, r, g, b, wrap)
            end
        end
        for i, spot in ipairs(spots) do
            if i > 1 then GameTooltip:AddLine(" ") end
            if spot.name and spot.name ~= "" then
                Add(FDJ.LocalizeFreeText and FDJ.LocalizeFreeText(spot.name) or spot.name, 1, 1, 1)
            end
            for _, q in ipairs(spot.shown) do
                Add(Title(q), 1, 0.82, 0)
                for _, line in ipairs(Lines(q)) do Add(line, 0.92, 0.92, 0.92, true) end
            end
        end
        GameTooltip:Show()
    end

    local function OnClick(self)
        local q = self.fdjFirst
        if not q then return end
        local main = q.main or q.id
        local step = q.main and q.id or nil
        GameTooltip:Hide()

        if FDJ.IsWorldMapOverlayAttached and FDJ.IsWorldMapOverlayAttached() and FDJ.OpenQuestFromWorldMap then
            FDJ.OpenQuestFromWorldMap(q.dungeon, main, step)
            return
        end
        if step and FDJ.OpenQuestChainStep then
            FDJ.OpenQuestChainStep(q.dungeon, main, step)
        elseif FDJ.OpenQuestPage then
            FDJ.OpenQuestPage(q.dungeon, main)
        end
    end

    local last

    function FDJ.RenderMapQuestPins(dungeonName, floorIndex, holder, artW, artH, baseH, faction)
        last = { dungeonName, floorIndex, holder, artW, artH, baseH, faction }
        local list = (FDJ.MAP_QUEST_PINS and FDJ.MAP_QUEST_PINS[dungeonName]) or {}

        local both = FDJ.dungeonMapBoth
        if both and both.fdjName == dungeonName and FDJ.BothLevelsList then list = FDJ.BothLevelsList(both, list) else both = nil end


        local mapData = FDJ.DUNGEON_MAPS and FDJ.DUNGEON_MAPS[dungeonName]
        local tracked = mapData and FDJ.dungeonTurnIns and FDJ.dungeonTurnIns[mapData]
        local skip = tracked and (both or (tracked.floor or 1) == floorIndex) and tracked.questID or nil
        local n = 0
        local inLog = FDJ.IsQuestInLog or function() return false end
        local turnedIn = FDJ.QuestTurnedIn or function() return false end


        local hideAll = FDJ.MapQuestsHidden and FDJ.MapQuestsHidden(dungeonName)
        local focus = FDJ.dungeonMapFocus
        if focus and ((GetTime and GetTime()) or 0) > (focus.untilT or 0) then focus = nil end
        local function Wanted(pin)
            if not hideAll then return true end
            if not focus then return false end
            pin = pin.fdjOrig or pin
            if focus.x and focus.y and (focus.floor or 1) == (pin.floor or 1)
                and math.abs(focus.x - pin.x) < 0.015 and math.abs(focus.y - pin.y) < 0.015 then return true end
            for _, spot in ipairs(pin.spots or {}) do
                for _, q in ipairs(spot.quests or {}) do
                    if focus.questID and (q.id == focus.questID or q.main == focus.questID) then return true end
                end
            end
            return false
        end
        for _, pin in ipairs(list) do


            local npcPin = type(pin.npc) == "table"
            if (pin.floor or 1) == floorIndex and (npcPin or Wanted(pin)) then
                local spots, start, firstQuest = {}, false, nil
                local logged, available, firstLogged = false, false, nil
                local allRepeat = true
                for _, spot in ipairs(pin.spots or {}) do
                    local shown = {}
                    for _, q in ipairs(spot.quests or {}) do
                        if q.id ~= skip and Shown(q, faction) then
                            shown[#shown + 1] = q
                            if not (FDJ.IsRepeatableQuest and FDJ.IsRepeatableQuest(q.id)) then allRepeat = false end
                            firstQuest = firstQuest or q
                            local have = inLog(q.id) and true or false
                            for _, act in ipairs(q.acts or {}) do
                                if act == "start" then
                                    start = true
                                    if not have and not turnedIn(q.id) then available = true end
                                elseif have then
                                    logged = true
                                    firstLogged = firstLogged or q
                                end
                            end
                        end
                    end
                    if #shown > 0 then spots[#spots + 1] = { name = spot.name, shown = shown } end
                end



                local bang = (not logged) and (available or start)
                local idle = not logged and not available and not npcPin
                firstQuest = firstLogged or firstQuest
                if #spots > 0 or npcPin then
                    n = n + 1
                    local b = pool[n]
                    if not b then
                        b = CreateFrame("Button", nil, holder)
                        b.icon = b:CreateTexture(nil, "OVERLAY")
                        b.icon:SetAllPoints()
                        b:SetScript("OnEnter", OnEnter)
                        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
                        b:SetScript("OnClick", OnClick)
                        pool[n] = b
                    end
                    if b:GetParent() ~= holder then b:SetParent(holder) end
                    b.fdjSpots, b.fdjFirst, b.fdjStart = (not npcPin) and spots or nil, firstQuest, bang
                    b.fdjNpc = npcPin and pin.npc or nil
                    local own = pin.fdjOrig or pin
                    b.fdjFloor, b.fdjX, b.fdjY = own.floor or 1, own.x, own.y

                    if pin.itemIcon or npcPin then



                        local file
                        if pin.itemIcon and C_Item and type(C_Item.GetItemIconByID) == "function" then
                            local okI, got = pcall(C_Item.GetItemIconByID, pin.itemIcon)
                            if okI and got then file = got end
                        end
                        b.icon:SetTexture(file or pin.iconFile or "Interface\\Icons\\INV_Misc_QuestionMark")
                        b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
                    elseif FDJ.SetQuestIconTexture then
                        FDJ.SetQuestIconTexture(b.icon, allRepeat, bang and "Interface\\GossipFrame\\AvailableQuestIcon" or "Interface\\GossipFrame\\ActiveQuestIcon")
                    else
                        b.icon:SetTexture(bang and "Interface\\GossipFrame\\AvailableQuestIcon" or "Interface\\GossipFrame\\ActiveQuestIcon")
                    end
                    if b.icon.SetDesaturated then b.icon:SetDesaturated(idle) end
                    b.icon:SetAlpha(idle and 0.75 or 1)
                    local size = math.max(22, math.floor((baseH or 0) * 0.07))
                    if pin.itemIcon or npcPin then size = math.max(16, math.floor(size * 0.72)) end
                    b:SetSize(size, size)
                    FDJ.StrokeIcon(b, b.icon, size)
                    b:SetFrameLevel(holder:GetFrameLevel() + 15)
                    b:ClearAllPoints()




                    local qx, qy = pin.x * artW, pin.y * artH
                    local journal = _G.ForeverDungeonJournalFrame
                    for _, m in ipairs((journal and journal.dungeonMapBossMarkers) or {}) do
                        if m:IsShown() and m:GetParent() == holder then
                            local okP, _, _, _, mx, my = pcall(m.GetPoint, m, 1)
                            if okP and type(mx) == "number" and type(my) == "number" then
                                my = -my
                                local ring = ((m.border and m.border:GetWidth()) or (m:GetWidth() * 1.55)) * 0.42
                                local need = ring + size * 0.36 + 2
                                local dx, dy = qx - mx, qy - my
                                local d = math.sqrt(dx * dx + dy * dy)
                                if d < need then
                                    if d < 0.5 then dx, dy, d = -1, 0, 1 end
                                    qx, qy = mx + dx / d * need, my + dy / d * need
                                end
                            end
                        end
                    end
                    b:SetPoint("CENTER", holder, "TOPLEFT", qx, -qy)
                    b:Show()
                end
            end
        end
        for i = n + 1, #pool do pool[i]:Hide() end
        return n
    end







    function FDJ.MapQuestsAllDoneInside(dungeonName)
        local list = dungeonName and FDJ.MAP_QUEST_PINS and FDJ.MAP_QUEST_PINS[dungeonName]
        if type(list) ~= "table" then return false end
        local faction = UnitFactionGroup and select(1, UnitFactionGroup("player")) or nil
        local inLog = FDJ.IsQuestInLog or function() return false end
        local turnedIn = FDJ.QuestTurnedIn or function() return false end
        local function Complete(id)
            if C_QuestLog and C_QuestLog.IsComplete then
                local ok, done = pcall(C_QuestLog.IsComplete, id)
                if ok and done ~= nil then return done == true end
            end
            if IsQuestComplete then
                local ok, done = pcall(IsQuestComplete, id)
                if ok then return done == true or done == 1 end
            end
            return false
        end
        local seen = 0
        for _, pin in ipairs(list) do
            for _, spot in ipairs(pin.spots or {}) do
                for _, q in ipairs(spot.quests or {}) do
                    if q.id and Shown(q, faction) then
                        seen = seen + 1
                        if not turnedIn(q.id) then
                            if not inLog(q.id) then return false end
                            for _, act in ipairs(q.acts or {}) do
                                if act == "end" then return false end
                            end
                            if not Complete(q.id) then return false end
                        end
                    end
                end
            end
        end
        return seen > 0
    end



    function FDJ.RefreshMapQuestPins()
        if last then return FDJ.RenderMapQuestPins(unpack(last, 1, 7)) end
    end



    local watcher = CreateFrame("Frame")
    for _, event in ipairs({ "QUEST_ACCEPTED", "QUEST_TURNED_IN", "QUEST_REMOVED" }) do
        pcall(watcher.RegisterEvent, watcher, event)
    end
    local pending = false
    watcher:SetScript("OnEvent", function()
        if pending or not last or not (last[3] and last[3].IsVisible and last[3]:IsVisible()) then return end
        pending = true
        local function Redraw()
            pending = false
            if last and last[3] and last[3]:IsVisible() then pcall(FDJ.RefreshMapQuestPins) end
        end
        if C_Timer and C_Timer.After then C_Timer.After(0.5, Redraw) else Redraw() end
    end)


    function FDJ.MapQuestPinButtons() return pool end



    function FDJ.MapQuestItemSpot(questID, itemID)
        if not questID or not itemID then return nil end
        for name, list in pairs(FDJ.MAP_QUEST_PINS or {}) do
            for _, pin in ipairs(list) do
                for _, spot in ipairs(pin.spots or {}) do
                    for _, q in ipairs(spot.quests or {}) do
                        if q.item == itemID and (q.id == questID or q.main == questID) then
                            return { dungeon = name, floor = pin.floor or 1, x = pin.x, y = pin.y, label = spot.name, questID = questID }
                        end
                    end
                end
            end
        end
    end
end

