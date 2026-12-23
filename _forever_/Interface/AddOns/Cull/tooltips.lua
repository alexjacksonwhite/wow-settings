-- Cull: Tooltips
-- Adds an ItemLevel line to gear tooltips that lack one, and ItemID, StackSize, SpellID, NpcID and other ids to every tooltip,
-- one row per kind or packed on one line. /cull idtip

if not (TooltipDataProcessor or GameTooltip) then return end

local KINDS = {
    spell = "SpellID",
    item = "ItemID",
    unit = "NpcID",
    quest = "QuestID",
    talent = "TalentID",
    achievement = "AchievementID",
    criteria = "CriteriaID",
    ability = "AbilityID",
    artifactpower = "ArtifactPowerID",
    currency = "CurrencyID",
    enchant = "EnchantID",
    bonus = "BonusID",
    gem = "GemID",
    mount = "MountID",
    macro = "MacroID",
    set = "SetID",
    visual = "VisualID",
    source = "SourceID",
    species = "SpeciesID",
    icon = "IconID",
    stack = "StackSize",
    areapoi = "AreaPoiID",
    vignette = "VignetteID",
    expansion = "ExpansionID",
    object = "ObjectID",
    traitnode = "TraitNodeID",
    traitentry = "TraitEntryID",
    traitdef = "TraitDefinitionID",
}

local DEFAULT_OFF = { bonus = true, traitnode = true, traitentry = true, traitdef = true }
local IDTIP_OFF_KEY = "X-Cull-IdTipOff"
do
    local get = C_AddOns and C_AddOns.GetAddOnMetadata
    local off = get and get("Cull", IDTIP_OFF_KEY)
    for kind in string.gmatch(off or "", "[%w]+") do DEFAULT_OFF[kind] = true end
end
local DEFAULTS_VERSION = 1

local SECTIONS = {
    { name = "Items", "item", "stack", "currency", "enchant", "gem", "bonus", "set", "expansion" },
    { name = "Spells", "spell", "ability", "macro", "talent", "artifactpower", "traitnode", "traitentry", "traitdef" },
    { name = "World", "unit", "object", "quest", "achievement", "criteria", "areapoi", "vignette" },
    { name = "Collections", "mount", "species", "visual", "source", "icon" },
}

-- Enum.TooltipDataType values, identical on every client. Types with no useful id are absent.
local KIND_BY_DATA_TYPE = {
    [0] = "item",
    [1] = "spell",
    [2] = "unit",
    [3] = "unit",
    [4] = "object",
    [5] = "currency",
    [7] = "spell",
    [8] = "spell",
    [9] = "species",
    [10] = "mount",
    [11] = "spell",
    [12] = "achievement",
    [13] = "spell",
    [14] = "set",
    [17] = "spell",
    [18] = "spell",
    [19] = "item",
    [23] = "quest",
    [24] = "quest",
    [25] = "macro",
}

local ITEM_CLASS_WEAPON = 2
local MIN_STACKABLE = 2
local ITEM_CLASS_ARMOR = 4
local ITEM_INFO_LEVEL_INDEX = 4
local ITEM_INFO_CLASS_INDEX = 12
local LEVEL_LABEL = "ItemLevel"
local LEVEL_PREFIX = (ITEM_LEVEL or "Item Level %d"):match("^(.-)%%d") or ""
local GEM_SOCKETS = 4
local ITEM_FIELD_ENCHANT = 2
local ITEM_FIELD_BONUS_COUNT = 13
local ITEM_INFO_SELL_PRICE_INDEX = 11
local LINE_TYPE_SELL_PRICE = 11
local ITEM_INFO_EXPANSION_INDEX = 15
local EXPANSION_UNKNOWN = 254
local PET_BY_ITEM_SPECIES_INDEX = 13
local PET_BY_SPECIES_CREATURE_INDEX = 4
local ID_COLOR = ColorCode(CullColors.white)
local COLOR_END = "|r"
local COMPACT_PATTERN = "^%s*(%a+) " .. ID_COLOR .. "([^|]+)|r"

local CONFIG_KEY = {}
local COMPACT_LABELS = {}
for kind, label in pairs(KINDS) do
    CONFIG_KEY[kind] = kind .. "Enabled"
    COMPACT_LABELS[label] = true
end

local SIDES = { "Left", "Right" }
local category

local function Fetch(namespace, name, ...)
    local fn = namespace and namespace[name]
    if fn then return fn(...) end
end

local function Unreadable(value)
    if IsSecret(value) then return true end
    return type(value) == "table" and issecrettable ~= nil and issecrettable(value)
end

local function IsStringOrNumber(value)
    return type(value) == "string" or type(value) == "number"
end

local function IsValidId(id)
    if type(id) == "table" then return #id > 0 end
    return IsStringOrNumber(id) and id ~= ""
end

local function AddUnique(list, value)
    if not value then return end
    for _, existing in ipairs(list) do
        if existing == value then return end
    end
    list[#list + 1] = value
end

local function Hook(target, method, callback)
    if callback and target and target[method] then hooksecurefunc(target, method, callback) end
end

local function HookScript(target, script, callback)
    if callback and target and target.HasScript and target:HasScript(script) then
        target:HookScript(script, callback)
    end
end

local function InPetBattle()
    return C_PetBattles and C_PetBattles.IsInBattle and C_PetBattles.IsInBattle()
end

local function TooltipName(tooltip)
    return tooltip:GetName()
end

-- ============
-- Settings
-- ============
local function IsEnabled(kind)
    local db = CullIdTipDB
    if not db then return not DEFAULT_OFF[kind] end
    if db.enabled == false then return false end
    local setting = db[CONFIG_KEY[kind]]
    if type(setting) == "boolean" then return setting end
    return not DEFAULT_OFF[kind]
end

local function IsCompact()
    return CullIdTipDB ~= nil and CullIdTipDB.compact == true
end

local function ShouldAdd(id, kind)
    return not Unreadable(id) and IsValidId(id) and IsEnabled(kind)
end

-- ============
-- Rows
-- ============
local function CellText(name, side, index)
    local frame = _G[name .. "Text" .. side .. index]
    local text = frame and frame:GetText()
    if Unreadable(text) then return nil end
    return text, frame
end

local function ValuesOf(text)
    local values = {}
    for value in string.gmatch(text or "", "[^,]+") do values[#values + 1] = value end
    return values
end

local function MergeInto(values, id)
    local count = #values
    if type(id) == "table" then
        for _, value in ipairs(id) do AddUnique(values, tostring(value)) end
    else
        AddUnique(values, tostring(id))
    end
    return #values ~= count
end

-- Joins later ids onto the row this kind already has; returns whether one existed and whether it changed.
local function ExtendLine(tooltip, name, label, id)
    for index = tooltip:NumLines(), 1, -1 do
        if CellText(name, "Left", index) == label then
            local joined, right = CellText(name, "Right", index)
            if not right then return true, false end
            local values = ValuesOf(joined)
            if not MergeInto(values, id) then return true, false end
            right:SetText(table.concat(values, ","))
            return true, true
        end
    end
    return false, false
end

local function ParseCompact(text)
    if not text then return end
    local entries, position = {}, 1
    while position <= #text do
        local _, finish, label, joined = string.find(text, COMPACT_PATTERN, position)
        if not COMPACT_LABELS[label] then return end
        entries[#entries + 1] = { label = label, values = ValuesOf(joined) }
        position = finish + 1
    end
    return entries[1] and entries
end

local function FindCompact(tooltip, name)
    for index = tooltip:NumLines(), 1, -1 do
        local text, line = CellText(name, "Left", index)
        local entries = ParseCompact(text)
        if entries then return entries, line, index end
    end
end

local function CompactToken(entry)
    return entry.label .. " " .. ID_COLOR .. table.concat(entry.values, ",") .. COLOR_END
end

local function ContentWidth(tooltip, name, line, skip)
    local left = line:GetLeft()
    if not left or Unreadable(left) then return 0 end
    local right = left
    for index = 1, tooltip:NumLines() do
        for _, side in ipairs(SIDES) do
            local cell = index ~= skip and _G[name .. "Text" .. side .. index]
            local edge = cell and cell:IsShown() and cell:GetRight()
            if edge and not Unreadable(edge) then right = math.max(right, edge) end
        end
    end
    return right - left
end

local function Fits(line, text, limit)
    line:SetText(text)
    return line:GetStringWidth() <= limit
end

local packing
local function PackCompact(tooltip)
    if packing then return end
    local ok, name = pcall(TooltipName, tooltip)
    if not ok or not name then return end
    local entries, line, lineIndex = FindCompact(tooltip, name)
    if not entries or not line then return end

    local current = line:GetText()
    local limit = ContentWidth(tooltip, name, line, lineIndex)
    local rows, row = {}, nil
    for _, entry in ipairs(entries) do
        local token = CompactToken(entry)
        local joined = row and row .. " " .. token
        if joined and Fits(line, joined, limit) then
            row = joined
        else
            rows[#rows + 1] = row
            row = token
        end
    end
    rows[#rows + 1] = row
    local packed = table.concat(rows, "\n")
    line:SetText(packed)
    if packed == current then return end
    packing = true
    tooltip:Show()
    packing = false
end

local showHooked = setmetatable({}, { __mode = "k" })
local function AddCompact(tooltip, name, label, id)
    local entries, line = FindCompact(tooltip, name)
    entries = entries or {}

    local entry
    for _, existing in ipairs(entries) do
        if existing.label == label then entry = existing end
    end
    if not entry then
        entry = { label = label, values = {} }
        entries[#entries + 1] = entry
    end
    if not MergeInto(entry.values, id) then return false end

    if not showHooked[tooltip] then
        showHooked[tooltip] = true
        hooksecurefunc(tooltip, "Show", PackCompact)
    end
    local tokens = {}
    for index, existing in ipairs(entries) do tokens[index] = CompactToken(existing) end
    local narrowest = table.concat(tokens, "\n")
    if line then
        line:SetText(narrowest)
    else
        tooltip:AddLine(narrowest)
    end
    return true
end

-- Returns whether the tooltip changed, leaving the Show to the caller.
local function AddLine(tooltip, id, kind)
    if not ShouldAdd(id, kind) then return false end
    local ok, name = pcall(TooltipName, tooltip)
    if not ok or not name then return false end

    local label = KINDS[kind]
    if IsCompact() then return AddCompact(tooltip, name, label, id) end
    local found, changed = ExtendLine(tooltip, name, label, id)
    if found then return changed end
    local right = type(id) == "table" and table.concat(id, ",") or id
    local white = CullColors.white
    tooltip:AddDoubleLine(label, right, nil, nil, nil, white[1], white[2], white[3])
    return true
end

-- id may be a list; source is the kind it derives from, which ends mount and spell cycles.
local function Collect(tooltip, id, kind, source)
    if Unreadable(id) then return false end
    if type(id) == "table" and #id == 1 then id = id[1] end
    local changed = AddLine(tooltip, id, kind)
    if not IsStringOrNumber(id) then return changed end

    if kind == "spell" then
        local iconId = Fetch(C_Spell, "GetSpellTexture", id)
        if iconId then changed = Collect(tooltip, iconId, "icon") or changed end

        local mountId = source ~= "mount" and Fetch(C_MountJournal, "GetMountFromSpell", id)
        if mountId then changed = Collect(tooltip, mountId, "mount", kind) or changed end
    elseif kind == "item" then
        local iconId = Fetch(C_Item, "GetItemIconByID", id)
        if iconId then changed = Collect(tooltip, iconId, "icon") or changed end

        local stackSize = Fetch(C_Item, "GetItemMaxStackSizeByID", id)
        if type(stackSize) == "number" and not IsSecret(stackSize) and stackSize >= MIN_STACKABLE then
            changed = Collect(tooltip, stackSize, "stack") or changed
        end

        local spellId = select(2, Fetch(C_Item, "GetItemSpell", id))
        if spellId then changed = Collect(tooltip, spellId, "spell") or changed end

        local speciesId = select(PET_BY_ITEM_SPECIES_INDEX, Fetch(C_PetJournal, "GetPetInfoByItemID", id))
        if speciesId then changed = Collect(tooltip, speciesId, "species") or changed end

        local mountId = tonumber(id) and Fetch(C_MountJournal, "GetMountFromItem", tonumber(id))
        if mountId then changed = Collect(tooltip, mountId, "mount", kind) or changed end
    elseif kind == "mount" then
        local spellId = source ~= "spell" and select(2, Fetch(C_MountJournal, "GetMountInfoByID", id))
        if spellId then changed = Collect(tooltip, spellId, "spell", kind) or changed end
    end
    return changed
end

-- For hooks that run after Blizzard's own Show.
local function Add(tooltip, id, kind)
    if Collect(tooltip, id, kind) then tooltip:Show() end
end

-- ============
-- Units and items
-- ============
local function NpcIdFromGUID(guid)
    return tonumber(guid:match("^%a+%-%d+%-%d+%-%d+%-%d+%-(%d+)%-%x+$"))
end

local function WildPetSpecies(guid)
    local unit = guid and Fetch(_G, "UnitTokenFromGUID", guid)
    local speciesId = unit and Fetch(_G, "UnitBattlePetSpeciesID", unit)
    if speciesId and not IsSecret(speciesId) and speciesId > 0 then return speciesId end
end

local function AddNpc(tooltip, guid, fallbackId)
    return not InPetBattle() and Collect(tooltip, NpcIdFromGUID(guid or "") or fallbackId, "unit")
end

local function SplitItemString(link)
    local itemString = string.match(link, "item:([%-?%d:]+)")
    if not itemString then return end
    local fields = {}
    for value in string.gmatch(itemString .. ":", "([^:]*):") do fields[#fields + 1] = value end
    return fields
end

-- Nil without an item link, else whether the tooltip changed.
local function AddItemInfo(tooltip, link)
    if not link or Unreadable(link) then return end
    local fields = SplitItemString(link)
    if not fields then return end

    local itemId = string.match(link, "item:(%d*)")
    if not itemId or itemId == "" or itemId == "0" then return end
    local changed = Collect(tooltip, itemId, "item")

    local appearanceId, sourceId = Fetch(C_TransmogCollection, "GetItemInfo", link)
    changed = Collect(tooltip, appearanceId, "visual") or changed
    changed = Collect(tooltip, sourceId, "source") or changed

    local enchantId = tonumber(fields[ITEM_FIELD_ENCHANT])
    if enchantId and enchantId ~= 0 then changed = Collect(tooltip, fields[ITEM_FIELD_ENCHANT], "enchant") or changed end

    if IsEnabled("bonus") then
        local bonuses = {}
        local count = math.min(tonumber(fields[ITEM_FIELD_BONUS_COUNT]) or 0, #fields - ITEM_FIELD_BONUS_COUNT)
        for index = 1, count do bonuses[#bonuses + 1] = fields[ITEM_FIELD_BONUS_COUNT + index] end
        changed = Collect(tooltip, bonuses, "bonus") or changed
    end

    if C_Item and C_Item.GetItemGem and IsEnabled("gem") then
        local gems = {}
        for socket = 1, GEM_SOCKETS do
            local gemLink = select(2, C_Item.GetItemGem(link, socket))
            AddUnique(gems, gemLink and string.match(gemLink, "item:(%d+):"))
        end
        changed = Collect(tooltip, gems, "gem") or changed
    end

    local expansionId, setId = select(ITEM_INFO_EXPANSION_INDEX, Fetch(C_Item, "GetItemInfo", itemId))
    if expansionId and expansionId ~= EXPANSION_UNKNOWN then
        changed = Collect(tooltip, expansionId, "expansion") or changed
    end
    if setId then changed = Collect(tooltip, setId, "set") or changed end

    return changed
end

-- ============
-- Item level
-- ============
local function ItemLink(tooltip, data)
    if Unreadable(data.guid) or Unreadable(data.hyperlink) then return end
    local link = data.guid and Fetch(C_Item, "GetItemLinkByGUID", data.guid) or data.hyperlink
    if not link and tooltip.GetItem then link = select(2, tooltip:GetItem()) end
    return link
end

local function HasLevelLine(data)
    if LEVEL_PREFIX == "" then return false end
    for _, line in ipairs(data.lines or {}) do
        local text = line.leftText
        if text and not IsSecret(text) and text:find(LEVEL_PREFIX, 1, true) then return true end
    end
    return false
end

local function ItemLevel(ref)
    local level = Fetch(C_Item, "GetDetailedItemLevelInfo", ref)
    if level and level > 0 then return level end
    return select(ITEM_INFO_LEVEL_INDEX, Fetch(C_Item, "GetItemInfo", ref))
end

local function IsGear(ref)
    local classId = select(ITEM_INFO_CLASS_INDEX, Fetch(C_Item, "GetItemInfo", ref))
    return classId == ITEM_CLASS_WEAPON or classId == ITEM_CLASS_ARMOR
end

local function AddItemLevel(tooltip, data)
    if not data or HasLevelLine(data) then return end
    local ref = ItemLink(tooltip, data) or data.id
    if not ref or Unreadable(ref) or not IsGear(ref) then return end
    local level = ItemLevel(ref)
    if not level or level <= 0 then return end
    local gold, white = CullColors.gold, CullColors.white
    tooltip:AddDoubleLine(LEVEL_LABEL, level, gold[1], gold[2], gold[3], white[1], white[2], white[3])
end

local function HasSellPriceLine(data)
    for _, line in ipairs(data.lines or {}) do
        if not Unreadable(line.type) and line.type == LINE_TYPE_SELL_PRICE then return true end
    end
    return false
end

local function AddSellPrice(tooltip, data)
    if not data or HasSellPriceLine(data) then return end
    if CullIdTipDB and CullIdTipDB.sellprice == false then return end
    local ref = ItemLink(tooltip, data) or data.id
    if not ref or Unreadable(ref) then return end
    local price = select(ITEM_INFO_SELL_PRICE_INDEX, Fetch(C_Item, "GetItemInfo", ref))
    if type(price) ~= "number" or Unreadable(price) or price <= 0 then return end
    if GameTooltip_OnTooltipAddMoney then return GameTooltip_OnTooltipAddMoney(tooltip, price) end
    local money = Fetch(C_CurrencyInfo, "GetCoinTextureString", price)
    if not money then return end
    local white = CullColors.white
    ---@diagnostic disable-next-line: undefined-global
    tooltip:AddDoubleLine(SELL_PRICE or "Sell Price", money, white[1], white[2], white[3], white[1], white[2], white[3])
end

-- ============
-- Tooltip data
-- ============
if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and TooltipDataProcessor.AllTypes then
    TooltipDataProcessor.AddTooltipPostCall(TooltipDataProcessor.AllTypes, function(tooltip, data)
        if not data or not data.type then return end
        if Unreadable(data.type) or Unreadable(data.guid) then return end
        local kind = KIND_BY_DATA_TYPE[tonumber(data.type)]
        if not kind then return end

        if kind == "unit" then
            AddNpc(tooltip, data.guid, data.id)
            Collect(tooltip, WildPetSpecies(data.guid), "species")
        elseif kind == "item" then
            AddSellPrice(tooltip, data)
            AddItemLevel(tooltip, data)
            if AddItemInfo(tooltip, ItemLink(tooltip, data)) == nil then Collect(tooltip, data.id, kind) end
        else
            Collect(tooltip, data.id, kind)
        end
    end)
end

-- ============
-- Clients whose tooltips never mix in TooltipDataHandlerMixin, so no post call fires
-- ============
if GameTooltip and not GameTooltip.ProcessInfo then
    HookScript(GameTooltip, "OnTooltipSetItem", function(tooltip)
        if AddItemInfo(tooltip, select(2, tooltip:GetItem())) then tooltip:Show() end
    end)

    HookScript(GameTooltip, "OnTooltipSetSpell", function(tooltip)
        Add(tooltip, select(2, tooltip:GetSpell()), "spell")
    end)

    HookScript(GameTooltip, "OnTooltipSetUnit", function(tooltip)
        local unit = select(2, tooltip:GetUnit())
        if unit and UnitGUID and AddNpc(tooltip, UnitGUID(unit)) then tooltip:Show() end
    end)

    if C_UnitAuras then
        local byInstance = C_UnitAuras.GetAuraDataByAuraInstanceID
        local auraSetters = {
            SetUnitAura = C_UnitAuras.GetAuraDataByIndex,
            SetUnitBuff = C_UnitAuras.GetBuffDataByIndex,
            SetUnitDebuff = C_UnitAuras.GetDebuffDataByIndex,
            SetUnitAuraByAuraInstanceID = byInstance,
            SetUnitBuffByAuraInstanceID = byInstance,
            SetUnitDebuffByAuraInstanceID = byInstance,
        }
        for method, getAura in pairs(auraSetters) do
            Hook(GameTooltip, method, function(tooltip, unit, key, filter)
                local aura = getAura(unit, key, filter)
                Add(tooltip, aura and aura.spellId, "spell")
            end)
        end
    end

    local function OnSetHyperlink(tooltip, link)
        local kind, id = string.match(link, "^(%a+):(%d+)")
        if kind == "enchant" or kind == "trade" then kind = "spell" end
        if kind and KINDS[kind] then Add(tooltip, id, kind) end
    end
    Hook(GameTooltip, "SetHyperlink", OnSetHyperlink)
    Hook(ItemRefTooltip, "SetHyperlink", OnSetHyperlink)

    if GetActionInfo then
        Hook(GameTooltip, "SetAction", function(tooltip, slot)
            local kind, id = GetActionInfo(slot)
            if KINDS[kind] then Add(tooltip, id, kind) end
        end)
    end

    if C_CurrencyInfo and C_CurrencyInfo.GetCurrencyListLink then
        Hook(GameTooltip, "SetCurrencyToken", function(tooltip, index)
            local link = C_CurrencyInfo.GetCurrencyListLink(index)
            Add(tooltip, link and tonumber(link:match("currency:(%d+)")), "currency")
        end)
    end

    Hook(GameTooltip, "SetCurrencyByID", function(tooltip, id)
        Add(tooltip, id, "currency")
    end)
end

-- ============
-- Ids that tooltip data does not carry
-- ============
Hook(GameTooltip, "SetRecipeResultItem", function(tooltip, id)
    Add(tooltip, id, "spell")
end)

Hook(GameTooltip, "SetArtifactPowerByID", function(tooltip, id)
    Add(tooltip, id, "artifactpower")
end)

local function OnSetTalent(tooltip, id)
    Add(tooltip, id, "talent")
end
Hook(GameTooltip, "SetTalent", OnSetTalent)
Hook(GameTooltip, "SetPvpTalent", OnSetTalent)

if C_PetJournal and C_PetJournal.GetPetInfoByPetID then
    local function AddPetInfo(speciesId)
        if not speciesId then return end
        Add(GameTooltip, speciesId, "species")
        if C_PetJournal.GetPetInfoBySpeciesID then
            Add(GameTooltip, select(PET_BY_SPECIES_CREATURE_INDEX, C_PetJournal.GetPetInfoBySpeciesID(speciesId)), "unit")
        end
    end

    Hook(GameTooltip, "SetCompanionPet", function(_, petId)
        AddPetInfo(C_PetJournal.GetPetInfoByPetID(petId))
    end)
end

if TalentDisplayMixin then
    Hook(TalentDisplayMixin, "SetTooltipInternal", function(button)
        if not button then return end
        Add(GameTooltip, button.entryID, "traitentry")
        Add(GameTooltip, button.definitionID, "traitdef")
        local nodeInfo = button.GetNodeInfo and button:GetNodeInfo()
        Add(GameTooltip, nodeInfo and nodeInfo.ID, "traitnode")
    end)
end

Hook(_G, "TaskPOI_OnEnter", function(button)
    if button and button.questID then Add(GameTooltip, button.questID, "quest") end
end)

if C_QuestLog and C_QuestLog.GetQuestIDForLogIndex then
    Hook(_G, "QuestMapLogTitleButton_OnEnter", function(button)
        Add(GameTooltip, C_QuestLog.GetQuestIDForLogIndex(button.questLogIndex), "quest")
    end)
end

-- A pin with nothing to show gets no tooltip and the hook cannot see that, so ownership is the signal.
local function PinTooltip(pin)
    if not pin then return end
    for _, tooltip in ipairs({ GameTooltip, WorldMapTooltip }) do
        if tooltip:IsShown() and tooltip:IsOwned(pin) then return tooltip end
    end
end

Hook(AreaPOIPinMixin, "TryShowTooltip", function(pin)
    local tooltip = PinTooltip(pin)
    if tooltip then
        Add(tooltip, pin.areaPoiID or pin.poiInfo and pin.poiInfo.areaPoiID, "areapoi")
    end
end)

Hook(VignettePinMixin, "OnMouseEnter", function(pin)
    local tooltip = PinTooltip(pin)
    if tooltip and pin.vignetteInfo then Add(tooltip, pin.vignetteInfo.vignetteID, "vignette") end
end)

Hook(CollectionWardrobeUtil, "SetAppearanceTooltip", function(_, appearanceData)
    local sources = appearanceData and appearanceData.sources
    if not sources then return end

    local visualIds, sourceIds, itemIds = {}, {}, {}
    for _, source in ipairs(sources) do
        AddUnique(visualIds, source.visualID)
        AddUnique(sourceIds, source.sourceID)
        AddUnique(itemIds, source.itemID)
    end

    Add(GameTooltip, visualIds, "visual")
    Add(GameTooltip, sourceIds, "source")
    Add(GameTooltip, itemIds, "item")
end)

-- ============
-- Achievements
-- ============
local function AchievementOnEnter(button)
    if not IsEnabled("achievement") then return end
    GameTooltip:SetOwner(button, "ANCHOR_NONE")
    GameTooltip:SetPoint("TOPLEFT", button, "TOPRIGHT", 0, 0)
    Collect(GameTooltip, button.id, "achievement")
    GameTooltip:Show()
end

-- Blizzard pools frames per criteria kind, so a pool index equals the criteria index only while an achievement mixes no kinds.
local function CriteriaIndex(achievementId, kind, poolIndex)
    if not (GetAchievementNumCriteria and GetAchievementCriteriaInfo) then return end
    for index = 1, GetAchievementNumCriteria(achievementId) do
        local _, criteriaType, _, _, _, _, flags, assetId = GetAchievementCriteriaInfo(achievementId, index)
        local frameKind = criteriaType == CRITERIA_TYPE_ACHIEVEMENT and assetId and "metas"
            or bit.band(flags or 0, EVALUATION_TREE_FLAG_PROGRESS_BAR or 0) ~= 0 and "progressBars"
            or "criterias"
        if frameKind == kind then
            poolIndex = poolIndex - 1
            if poolIndex == 0 then return index end
        end
    end
end

local function CriteriaOnEnter(frame)
    if not IsEnabled("achievement") and not IsEnabled("criteria") then return end
    local button = frame:GetParent()
    while button and not button.id do button = button:GetParent() end
    if not button then return end
    local index = CriteriaIndex(button.id, frame.cullIdTipKind, frame.cullIdTipIndex)
    if not index then return end
    local criteriaId = select(10, GetAchievementCriteriaInfo(button.id, index))
    if not criteriaId then return end
    if not GameTooltip:IsVisible() then GameTooltip:SetOwner(button:GetParent(), "ANCHOR_NONE") end
    GameTooltip:SetPoint("TOPLEFT", button, "TOPRIGHT", 0, 0)
    Collect(GameTooltip, button.id, "achievement")
    Collect(GameTooltip, criteriaId, "criteria")
    GameTooltip:Show()
end

local function HookCriteria(frame, kind, index)
    if not frame then return end
    for _, target in ipairs({ frame, frame.Name }) do
        target.cullIdTipIndex = index
        target.cullIdTipKind = kind
        if not target.cullIdTipHooked then
            if target.SetMouseMotionEnabled then target:SetMouseMotionEnabled(true) end
            HookScript(target, "OnEnter", CriteriaOnEnter)
            HookScript(target, "OnLeave", GameTooltip_Hide)
            target.cullIdTipHooked = true
        end
    end
end

EventUtil.ContinueOnAddOnLoaded("Blizzard_AchievementUI", function()
    if AchievementTemplateMixin then
        Hook(AchievementTemplateMixin, "OnEnter", AchievementOnEnter)
        Hook(AchievementTemplateMixin, "OnLeave", GameTooltip_Hide)

        local objectives = AchievementTemplateMixin.GetObjectiveFrame and AchievementTemplateMixin:GetObjectiveFrame()
        for method, kind in pairs({ GetCriteria = "criterias", GetMeta = "metas", GetProgressBar = "progressBars" }) do
            Hook(objectives, method, function(self, index)
                if self and self[kind] then HookCriteria(self[kind][index], kind, index) end
            end)
        end
    elseif AchievementFrameAchievementsContainer and AchievementFrameAchievementsContainer.buttons then
        for _, button in ipairs(AchievementFrameAchievementsContainer.buttons) do
            HookScript(button, "OnEnter", AchievementOnEnter)
            HookScript(button, "OnLeave", GameTooltip_Hide)
        end

        Hook(_G, "AchievementButton_GetCriteria", function(index)
            HookCriteria(_G["AchievementFrameCriteria" .. index], "criterias", index)
        end)
    end
end)

EventUtil.ContinueOnAddOnLoaded("Blizzard_LegacySystem", function()
    local legacyMixin = LegacyChallengeTemplateMixin
    if legacyMixin and AchievementTemplateMixin and legacyMixin.OnEnter ~= AchievementTemplateMixin.OnEnter then
        Hook(legacyMixin, "OnEnter", AchievementOnEnter)
        Hook(legacyMixin, "OnLeave", GameTooltip_Hide)
    end
end)

EventUtil.ContinueOnAddOnLoaded("Blizzard_GarrisonUI", function()
    Hook(_G, "AddAutoCombatSpellToTooltip", function(tooltip, info)
        if info and info.autoCombatSpellID then Add(tooltip, info.autoCombatSpellID, "ability") end
    end)
end)

-- ============
-- Pet battles
-- ============
if C_PetBattles then
    -- PetBattlePrimaryAbilityTooltip is a bare Frame with no lines, so this appends to its description instead.
    local function AddPetBattleAbility(id)
        if not ShouldAdd(id, "ability") then return end
        local description = PetBattlePrimaryAbilityTooltip and PetBattlePrimaryAbilityTooltip.Description
        if not description then return end
        description:SetText((description:GetText() or "") .. "\r\r" .. KINDS.ability .. ID_COLOR .. " " .. id .. COLOR_END)
    end

    local ally = Enum and Enum.BattlePetOwner and Enum.BattlePetOwner.Ally or LE_BATTLE_PET_ALLY

    if C_PetBattles.GetAbilityInfo and C_PetBattles.GetActivePet then
        Hook(_G, "PetBattleAbilityButton_OnEnter", function(button)
            if button:GetEffectiveAlpha() > 0 then
                AddPetBattleAbility(C_PetBattles.GetAbilityInfo(ally, C_PetBattles.GetActivePet(ally), button:GetID()))
            end
        end)
    end

    if C_PetBattles.GetAuraInfo then
        Hook(_G, "PetBattleAura_OnEnter", function(frame)
            local parent = frame:GetParent()
            AddPetBattleAbility(C_PetBattles.GetAuraInfo(parent.petOwner, parent.petIndex, frame.auraIndex))
        end)
    end
end

-- ============
-- Saved data, options panel and /cull idtip
-- ============
local function InitDB()
    CullIdTipDB = CullIdTipDB or {}
    local db = CullIdTipDB
    if type(db.enabled) ~= "boolean" then db.enabled = true end
    if type(db.compact) ~= "boolean" then db.compact = false end
    if type(db.sellprice) ~= "boolean" then db.sellprice = true end
    for kind in pairs(KINDS) do
        if type(db[CONFIG_KEY[kind]]) ~= "boolean" then db[CONFIG_KEY[kind]] = not DEFAULT_OFF[kind] end
    end
    if (db.defaultsVersion or 0) < DEFAULTS_VERSION then
        if DEFAULT_OFF.expansion then db.expansionEnabled = false end
        db.defaultsVersion = DEFAULTS_VERSION
    end
end

local function RegisterOptions(parent)
    local layoutCategory, layout = Settings.RegisterVerticalLayoutSubcategory(parent, "IDs")

    local function AddCheckbox(key, label, default, tooltip)
        local setting = Settings.RegisterAddOnSetting(layoutCategory, "CullIdTip_" .. key, key, CullIdTipDB,
            "boolean", label, default)
        Settings.CreateCheckbox(layoutCategory, setting, tooltip)
    end

    AddCheckbox("enabled", "Enabled", true)
    AddCheckbox("compact", "Single Line", false, "Show all IDs on one line, wrapped to the tooltip's width")
    AddCheckbox("sellprice", "Sell Price", true,
        "Show the vendor sell price on item tooltips the game gives none, such as quest rewards")

    for _, section in ipairs(SECTIONS) do
        if layout and CreateSettingsListSectionHeaderInitializer then
            layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(section.name))
        end
        for _, kind in ipairs(section) do
            AddCheckbox(CONFIG_KEY[kind], KINDS[kind], not DEFAULT_OFF[kind])
        end
    end

    return layoutCategory
end

EventUtil.ContinueOnAddOnLoaded("Cull", InitDB)

CullSettingsSubpages = CullSettingsSubpages or {}
table.insert(CullSettingsSubpages, function(parent)
    InitDB()
    if Settings and Settings.RegisterVerticalLayoutSubcategory and Settings.RegisterAddOnSetting
        and Settings.CreateCheckbox then
        category = RegisterOptions(parent)
    end
end)

local function OnOff(value)
    return value and "on" or "off"
end

local function PrintStatus()
    local db = CullIdTipDB or {}
    local off = {}
    for _, section in ipairs(SECTIONS) do
        for _, kind in ipairs(section) do
            if not IsEnabled(kind) then off[#off + 1] = kind end
        end
    end
    CullPrint("id tooltips " .. OnOff(db.enabled ~= false) .. ", single line " .. OnOff(db.compact == true)
        .. ", sell price " .. OnOff(db.sellprice ~= false))
    CullPrint("kinds off: " .. (#off > 0 and table.concat(off, ", ") or "none"))
end

local USAGE = "on, off, compact or sellprice on or off, <kind> on or off, status, or no argument for the options panel"

CullCommands = CullCommands or {}
CullCommandUsage = CullCommandUsage or {}
CullCommandUsage["idtip"] = USAGE
CullCommands["idtip"] = function(_, words)
    InitDB()
    local db = CullIdTipDB
    local first = words[2] and words[2]:lower()
    local second = words[3] and words[3]:lower()

    if not first then
        if category and Settings.OpenToCategory then return Settings.OpenToCategory(category.ID) end
        return PrintStatus()
    end
    if first == "status" then return PrintStatus() end
    if first == "on" or first == "off" then
        db.enabled = first == "on"
        return CullPrint("id tooltips " .. first)
    end

    local flag = (first == "compact" or first == "sellprice") and first
    local key = flag or KINDS[first] and CONFIG_KEY[first]
    if key and (second == "on" or second == "off") then
        db[key] = second == "on"
        return CullPrint(first .. " " .. second)
    end
    CullPrint("Usage: /cull idtip " .. USAGE)
end

table.insert(CullFeatures, {
    module = "Tooltips",
    label = "ItemLevel",
    description = "Adds an ItemLevel line to weapon and armor tooltips that lack one",
})

table.insert(CullFeatures, {
    module = "Tooltips",
    label = "ID tooltips",
    description = "Adds ItemID, StackSize (stackable items only), SpellID, NpcID and other ids to tooltips. /cull idtip",
})

table.insert(CullFeatures, {
    module = "Tooltips",
    label = "Sell price",
    description = "Adds the vendor sell price to item tooltips the game gives none, such as quest rewards. /cull idtip sellprice",
})
-- GENERATED, edit src/modules/tooltips.lua
