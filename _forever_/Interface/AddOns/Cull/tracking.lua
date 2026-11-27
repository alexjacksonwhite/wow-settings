-- Cull/tracking.lua
-- Forever only: one catalog of every minimap tracking filter with an explicit default, applied at login (docs/tracking.md)

local SHOW_ALL_CVAR = "minimapTrackingShowAll"
local MENU_TAG = "MENU_MINIMAP_TRACKING"
local REAPPLY_DELAY = 3
local ICON_SIZE = 20
local ROW_PADDING = 60
local MORE_LABEL = "More tracking"
local ON, OFF, GAME = true, false, "game"

local CATALOG = {
    { key = "Target", default = ON },
    { key = "Focus", default = ON },
    { key = "TaxiNode", default = ON, label = "Flight Master" },
    { key = "Innkeeper", default = ON },
    { key = "Mailbox", default = ON },
    { key = "Repair", default = ON },
    { key = "Stablemaster", default = OFF },
    { key = "Battlemaster", default = OFF },
    { key = "Banker", default = OFF },
    { key = "AccountBanker", default = OFF, label = "Account Banker" },
    { key = "Auctioneer", default = OFF },
    { key = "Barber", default = OFF },
    { key = "Transmogrifier", default = OFF },
    { key = "ItemUpgrade", default = OFF, label = "Item Upgrade" },
    { key = "TrainerClass", default = OFF, label = "Class Trainer" },
    { key = "TrainerProfession", default = OFF, label = "Profession Trainer" },
    { key = "VenderFood", default = OFF, label = "Food Vendor" },
    { key = "VendorAmmo", default = OFF, label = "Ammo Vendor" },
    { key = "VendorPoison", default = OFF, label = "Poison Vendor" },
    { key = "VendorReagent", default = OFF, label = "Reagent Vendor" },
    { key = "POI", default = OFF, label = "Points of Interest" },
    { key = "Digsites", default = OFF },
    { key = "QuestPOIs", default = GAME },
    { key = "AccountCompletedQuests", default = GAME },
    { key = "TrivialQuests", default = GAME },
}
local ROOT_KEYS = { Target = true, Focus = true }

if not (Menu and Menu.ModifyMenu and C_Minimap and C_Minimap.SetTracking and Enum.MinimapTrackingFilter) then return end

local BY_KEY = {}
local KEY_BY_ID = {}
for _, entry in ipairs(CATALOG) do
    BY_KEY[entry.key:lower()] = entry
    local filterID = Enum.MinimapTrackingFilter[entry.key]
    if filterID then KEY_BY_ID[filterID] = entry.key end
end

local pending = false

local function ShowAll()
    return C_CVar.GetCVarBool(SHOW_ALL_CVAR)
end

local function Overrides()
    CullTrackingDB = CullTrackingDB or {}
    CullTrackingDB.overrides = CullTrackingDB.overrides or {}
    return CullTrackingDB.overrides
end

local function Label(entry)
    return entry.label or entry.key
end

local function Effective(entry)
    if entry.default == GAME then return nil end
    local override = Overrides()[entry.key]
    if override ~= nil then return override end
    return entry.default
end

local function FindIndex(key)
    local filterID = Enum.MinimapTrackingFilter[key]
    if not filterID then return nil end
    for index = 1, C_Minimap.GetNumTrackingTypes() do
        local filter = C_Minimap.GetTrackingFilter(index)
        if filter and filter.filterID == filterID then return index end
    end
end

local function KeyAt(index)
    local filter = C_Minimap.GetTrackingFilter(index)
    return filter and filter.filterID and KEY_BY_ID[filter.filterID]
end

local function IsActive(key)
    local index = FindIndex(key)
    local info = index and C_Minimap.GetTrackingInfo(index)
    return info ~= nil and info.active == true
end

local function SetActive(key, active)
    local index = FindIndex(key)
    if index and IsActive(key) ~= active then C_Minimap.SetTracking(index, active) end
end

local function Record(entry, value)
    if entry.default == GAME then return end
    value = value and true or false
    local overrides = Overrides()
    if value == entry.default then
        overrides[entry.key] = nil
    else
        overrides[entry.key] = value
    end
end

local function Apply()
    if ShowAll() then
        CullLog("tracking", "apply skipped, %s is on", SHOW_ALL_CVAR)
        return
    end
    if InCombatLockdown() then
        CullLog("tracking", "apply deferred, in combat")
        pending = true
        return
    end
    pending = false
    CullLog("tracking", "apply")
    for _, entry in ipairs(CATALOG) do
        local wanted = Effective(entry)
        if wanted ~= nil then SetActive(entry.key, wanted) end
    end
end

local function MenuOpen()
    local button = MinimapCluster and MinimapCluster.Tracking
    local isOpen = button and button["IsMenuOpen"]
    return isOpen ~= nil and isOpen(button) == true
end

local function LogCall(index, active, menuOpen, recorded)
    local filter = C_Minimap.GetTrackingFilter(index) or {}
    local info = C_Minimap.GetTrackingInfo(index) or {}
    local what = filter.spellID and ("spell " .. filter.spellID) or tostring(KEY_BY_ID[filter.filterID] or filter.filterID)
    CullLog("tracking", "SetTracking %d %s %s menu=%s recorded=%s now=%s combat=%s mounted=%s", index, what,
        tostring(active), tostring(menuOpen), tostring(recorded), tostring(info.active), tostring(InCombatLockdown()),
        tostring(IsMounted()))
    C_Timer.After(1, function()
        local later = C_Minimap.GetTrackingInfo(index) or {}
        CullLog("tracking", "after 1s %d %s active=%s", index, what, tostring(later.active))
    end)
end

hooksecurefunc(C_Minimap, "SetTracking", function(index, active)
    local menuOpen = MenuOpen()
    local key = menuOpen and KeyAt(index)
    if key then Record(BY_KEY[key:lower()], active) end
    if CullLogActive("tracking") then LogCall(index, active, menuOpen, key and true or false) end
end)

if C_Minimap.ClearAllTracking then
    hooksecurefunc(C_Minimap, "ClearAllTracking", function()
        local menuOpen = MenuOpen()
        CullLog("tracking", "ClearAllTracking menu=%s", tostring(menuOpen))
        if not menuOpen then return end
        for _, entry in ipairs(CATALOG) do Record(entry, false) end
    end)
end

local function Toggle(key)
    local index = FindIndex(key)
    if index then C_Minimap.SetTracking(index, not IsActive(key)) end
end

local function AddCheckbox(description, entry)
    local index = FindIndex(entry.key)
    local info = index and C_Minimap.GetTrackingInfo(index)
    if not info then return end
    local checkbox = description:CreateCheckbox(Label(entry), IsActive, Toggle, entry.key)
    checkbox:AddInitializer(function(button)
        local icon = button:AttachTexture()
        icon:SetSize(ICON_SIZE, ICON_SIZE)
        icon:SetPoint("RIGHT")
        icon:SetTexture(info.texture)
        button.fontString:SetPoint("RIGHT", icon, "LEFT")
        return button.fontString:GetUnboundedStringWidth() + ROW_PADDING, ICON_SIZE
    end)
end

Menu.ModifyMenu(MENU_TAG, function(_, rootDescription)
    if ShowAll() then return end
    local constants = _G["MinimapConstants"]
    local optional = constants and constants.OPTIONAL_FILTERS or {}
    local root, hidden = {}, {}
    for _, entry in ipairs(CATALOG) do
        local filterID = Enum.MinimapTrackingFilter[entry.key]
        if FindIndex(entry.key) then
            if ROOT_KEYS[entry.key] then
                table.insert(root, entry)
            elseif entry.default ~= GAME and not optional[filterID] then
                table.insert(hidden, entry)
            end
        end
    end
    if #root == 0 and #hidden == 0 then return end
    rootDescription:CreateDivider()
    for _, entry in ipairs(root) do AddCheckbox(rootDescription, entry) end
    if #hidden > 0 then
        ---@diagnostic disable-next-line: missing-parameter
        local more = rootDescription:CreateButton(MORE_LABEL)
        for _, entry in ipairs(hidden) do AddCheckbox(more, entry) end
    end
end)

local function DefaultText(entry)
    if entry.default == GAME then return "game owned" end
    return "default " .. (entry.default and "on" or "off")
end

local function PrintRow(entry)
    local index = FindIndex(entry.key)
    if not index then
        CullPrint(("%s: not offered by this client, %s"):format(entry.key, DefaultText(entry)), CullColors.gray)
        return
    end
    local active = IsActive(entry.key)
    local note = DefaultText(entry)
    if Overrides()[entry.key] ~= nil then note = note .. ", you set " .. (Overrides()[entry.key] and "on" or "off") end
    CullPrint(("%s: %s (%s)"):format(entry.key, active and "ON" or "off", note),
        active and CullColors.green or CullColors.red)
end

local function Status()
    if ShowAll() then CullPrint(SHOW_ALL_CVAR .. " is on, Cull applies nothing", CullColors.gold) end
    for _, entry in ipairs(CATALOG) do PrintRow(entry) end
    for index = 1, C_Minimap.GetNumTrackingTypes() do
        local filter = C_Minimap.GetTrackingFilter(index)
        local info = C_Minimap.GetTrackingInfo(index)
        if filter and filter.spellID and info then
            CullPrint(("spell %d %s: %s (not managed)"):format(filter.spellID, tostring(info.name), info.active and "ON" or "off"),
                CullColors.gray)
        end
    end
end

local function FilterName(filterID)
    return KEY_BY_ID[filterID] or ("filter " .. tostring(filterID))
end

local function Dump()
    local count = C_Minimap.GetNumTrackingTypes()
    CullPrint(count .. " tracking entries")
    for index = 1, count do
        local filter = C_Minimap.GetTrackingFilter(index) or {}
        local info = C_Minimap.GetTrackingInfo(index) or {}
        local key = filter.spellID and ("spell " .. filter.spellID) or FilterName(filter.filterID)
        CullPrint(("%d %s | %s | %s | type %s sub %s | %s"):format(
            index, key, tostring(info.name), tostring(info.texture), tostring(info.type), tostring(info.subType),
            info.active and "ON" or "off"), info.active and CullColors.green or CullColors.gray)
    end
end

local function SetKeys(words, value)
    if #words < 3 then
        CullPrint("Usage: /cull track " .. CullCommandUsage["track"])
        return
    end
    for position = 3, #words do
        local entry = BY_KEY[words[position]:lower()]
        if not entry then
            CullPrint("unknown tracking entry: " .. words[position], CullColors.red)
        elseif entry.default == GAME then
            CullPrint(entry.key .. " is owned by the game, change it in the tracking menu or Options", CullColors.gold)
        else
            Record(entry, value)
            SetActive(entry.key, value)
            PrintRow(entry)
        end
    end
end

local function Reset(words)
    local target = words[3] and words[3]:lower()
    if target == "all" then
        CullTrackingDB = CullTrackingDB or {}
        CullTrackingDB.overrides = {}
        Apply()
        CullPrint("tracking reset to the defaults")
        return
    end
    local entry = target and BY_KEY[target]
    if not entry then
        CullPrint("Usage: /cull track reset <entry or all>")
        return
    end
    Overrides()[entry.key] = nil
    local wanted = Effective(entry)
    if wanted ~= nil then SetActive(entry.key, wanted) end
    PrintRow(entry)
end

local function HandleTrack(_, words)
    local action = words[2] and words[2]:lower()
    if action == "status" then
        Status()
    elseif action == "on" or action == "off" then
        SetKeys(words, action == "on")
    elseif action == "reset" then
        Reset(words)
    elseif action == "dump" then
        Dump()
    else
        CullPrint("Usage: /cull track " .. CullCommandUsage["track"])
    end
end

CullCommands = CullCommands or {}
CullCommands["track"] = HandleTrack
CullCommandUsage = CullCommandUsage or {}
CullCommandUsage["track"] = "status, on <entry...>, off <entry...>, reset <entry or all>, dump"

local lastSpells

local function ActiveSpells()
    local ids = {}
    for index = 1, C_Minimap.GetNumTrackingTypes() do
        local filter = C_Minimap.GetTrackingFilter(index)
        local info = filter and filter.spellID and C_Minimap.GetTrackingInfo(index)
        if info and info.active then table.insert(ids, filter.spellID) end
    end
    return #ids > 0 and table.concat(ids, ",") or "none"
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:RegisterEvent("MINIMAP_UPDATE_TRACKING")
ev:SetScript("OnEvent", function(_, event)
    if event == "MINIMAP_UPDATE_TRACKING" then
        if not CullLogActive("tracking") then return end
        local now = ActiveSpells()
        if now ~= lastSpells then CullLog("tracking", "active spells %s -> %s", tostring(lastSpells), now) end
        lastSpells = now
        return
    end
    if event == "PLAYER_REGEN_ENABLED" then
        if pending then Apply() end
        return
    end
    Apply()
    C_Timer.After(REAPPLY_DELAY, Apply)
end)

table.insert(CullFeatures, {
    module = "Tracking",
    label = "Minimap tracking defaults",
    description = "Keeps Target, Focus, Flight Master, Innkeeper, Mailbox and Repair tracked, and every other minimap filter off unless you turn it on, for each character. Entries the tracking menu hides are under More tracking. /cull track status lists every entry with its default",
})
-- GENERATED, edit src/modules/tracking.lua
