-- Cull: Item Level on Tooltips
-- Appends an "ItemLevel N" line to weapon and armor tooltips that lack one.

if not (TooltipDataProcessor and Enum and Enum.TooltipDataType and C_Item and C_Item.GetItemInfo) then return end

local issecretvalue = issecretvalue or function() return false end

local ITEM_CLASS_WEAPON = 2
local ITEM_CLASS_ARMOR = 4
local GET_ITEM_INFO_CLASS_INDEX = 12
local LEVEL_COLOR = "|cffffd100"
local DISPLAY_FORMAT = "ItemLevel %d"
local FALLBACK_NATIVE_FORMAT = "Item Level %d"

local levelPrefix = (ITEM_LEVEL or FALLBACK_NATIVE_FORMAT):match("^(.-)%%d") or ""

local function HasLevelLine(data)
    if levelPrefix == "" then return false end
    for _, line in ipairs(data.lines or {}) do
        local text = line.leftText
        if text and not issecretvalue(text) and text:find(levelPrefix, 1, true) then return true end
    end
    return false
end

local function ItemLevel(link)
    if C_Item.GetDetailedItemLevelInfo then
        local level = C_Item.GetDetailedItemLevelInfo(link)
        if level and level > 0 then return level end
    end
    return select(4, C_Item.GetItemInfo(link))
end

local function IsGear(link)
    local classID = select(GET_ITEM_INFO_CLASS_INDEX, C_Item.GetItemInfo(link))
    return classID == ITEM_CLASS_WEAPON or classID == ITEM_CLASS_ARMOR
end

local function ItemRef(data)
    if data.hyperlink then return data.hyperlink end
    if data.guid and C_Item.GetItemLinkByGUID then
        local link = C_Item.GetItemLinkByGUID(data.guid)
        if link then return link end
    end
    return data.id
end

local function AddItemLevel(tooltip, data)
    if not data or HasLevelLine(data) then return end
    local link = ItemRef(data)
    if not link or issecretvalue(link) or not IsGear(link) then return end
    local level = ItemLevel(link)
    if not level or level <= 0 then return end
    tooltip:AddLine(LEVEL_COLOR .. string.format(DISPLAY_FORMAT, level) .. "|r")
end

TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, AddItemLevel)

table.insert(CullFeatures, {
    module = "Tooltips",
    label = "ItemLevel",
    description = "Adds an ItemLevel line to weapon and armor tooltips that lack one",
})
-- GENERATED, edit src/modules/itemlevel.lua
