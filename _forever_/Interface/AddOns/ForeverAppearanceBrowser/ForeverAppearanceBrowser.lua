-- Forever Appearance Browser
-- WoW Forever's Blizzard_Collections ships a "Camelot" override that forces
-- C_TransmogCollection.SetUncollectedShown(false) every time the Appearances
-- filter menu is built, and hides the progress bar. The retail wardrobe code
-- underneath (greyed icons, tooltips, ctrl-click preview) is still loaded, so
-- this addon puts the retail filter menu and progress bar back, and adds
-- appearances the game hides when a requirement isn't met (see "Hidden
-- appearances" below).

local ADDON, ns = ...
local DEFAULTS = { showCollected = true, showUncollected = true, showProgressBar = true }

-- Armor type filter (one at a time, or "all"). Subclasses are Enum.ItemArmorSubclass.
local ARMOR_CLASS_ID = 4 -- Enum.ItemClass.Armor
local function SubclassName(subclass, fallback)
	local getInfo = (C_Item and C_Item.GetItemSubClassInfo) or GetItemSubClassInfo
	local name = getInfo and getInfo(ARMOR_CLASS_ID, subclass)
	return name or fallback
end
local ARMOR_TYPES = {
	{ key = "cloth",    subclass = 1, label = function() return SubclassName(1, "Cloth") end },
	{ key = "leather",  subclass = 2, label = function() return SubclassName(2, "Leather") end },
	{ key = "mail",     subclass = 3, label = function() return SubclassName(3, "Mail") end },
	{ key = "plate",    subclass = 4, label = function() return SubclassName(4, "Plate") end },
	{ key = "cosmetic", subclass = 5, label = function() return SubclassName(5, "Cosmetic") end },
}
local SUBCLASS_TO_KEY = {}
for _, t in ipairs(ARMOR_TYPES) do SUBCLASS_TO_KEY[t.subclass] = t.key end

-- Slots where the armor type matters. Back, shirt and tabard are left alone
-- (cloaks are all "Cloth", shirts and tabards are "Miscellaneous").
local ARMOR_SLOTS = { [1] = true, [3] = true, [5] = true, [6] = true, [7] = true, [8] = true, [9] = true, [10] = true }

local db
local armorDropdown
local visualArmorCache = {} -- visualID -> { [armorKey] = true } (false when unknown)
local AppendHiddenVisuals -- defined further down, used by FilterVisuals
local IsDevVisual -- defined further down, used by FilterVisuals
local IsArmorTypeAllowed -- defined further down, used by FilterVisuals

local function Refresh()
	local frame = WardrobeCollectionFrame
	local items = frame and frame.ItemsCollectionFrame
	if items and items:IsVisible() and items.activeCategory ~= nil then
		items:RefreshVisualsList()
		items:UpdateItems()
		if items.UpdateProgressBar and items.transmogLocation then
			items:UpdateProgressBar()
		end
	end
end

local function ApplyFilters()
	C_TransmogCollection.SetCollectedShown(db.showCollected)
	C_TransmogCollection.SetUncollectedShown(db.showUncollected)
end

local function SetFilter(key, value)
	db[key] = value
	ApplyFilters()
	Refresh()
end

local function ArmorFilterActive()
	return db.armorType ~= "all"
end
-- Which armor types an appearance comes in (one look can be shared by a
-- plate item and a cosmetic item, so it can have more than one), and whether
-- an item of that type is collected: { [armorKey] = { collected = bool } }.
local function GetVisualArmorTypes(visualID)
	local cached = visualArmorCache[visualID]
	if cached ~= nil then return cached end

	local types, found, pending = {}, false, false
	local sources = C_TransmogCollection.GetAllAppearanceSources(visualID)
	if sources then
		for _, sourceID in ipairs(sources) do
			local itemID = C_TransmogCollection.GetSourceItemID(sourceID)
			if itemID then
				local _, _, _, _, _, classID, subclassID = (C_Item.GetItemInfoInstant or GetItemInfoInstant)(itemID)
				if classID == nil then
					pending = true
				elseif classID == ARMOR_CLASS_ID and SUBCLASS_TO_KEY[subclassID] then
					local key = SUBCLASS_TO_KEY[subclassID]
					local info = C_TransmogCollection.GetSourceInfo(sourceID)
					types[key] = types[key] or { collected = false }
					if info and info.isCollected then types[key].collected = true end
					found = true
				end
			end
		end
	end

	local result = found and types or false
	if found or not pending then visualArmorCache[visualID] = result end
	return result
end

local function PassesArmorFilter(visualInfo)
	local types = GetVisualArmorTypes(visualInfo.visualID)
	if not types then return true end -- not armor, or unknown: never hide it
	return types[db.armorType] or false
end

local function IsArmorSlotActive(items)
	local loc = items.transmogLocation
	if not loc or not loc.IsAppearance or not loc:IsAppearance() then return false end
	return ARMOR_SLOTS[loc:GetSlotID()] or false
end

-- Armor types an appearance is listed under for this slot, counting only the
-- items the game actually lists for it (GetAllAppearanceSources also returns
-- unlisted items, which made identical duplicates). Same shape as
-- GetVisualArmorTypes: { [armorKey] = { collected = bool } }, or false.
local listedTypesCache = {}
local function GetListedArmorTypes(items, visualID)
	local catKey = items.activeCategory or 0
	local classKey = (C_TransmogCollection.GetClassFilter and C_TransmogCollection.GetClassFilter()) or 0
	local byCat = listedTypesCache[catKey]
	if not byCat then byCat = {}; listedTypesCache[catKey] = byCat end
	local byClass = byCat[classKey]
	if not byClass then byClass = {}; byCat[classKey] = byClass end
	local cached = byClass[visualID]
	if cached ~= nil then return cached end
	local ok, sources = pcall(C_TransmogCollection.GetAppearanceSources, visualID, items.activeCategory, items.transmogLocation)
	local types, found = {}, false
	if ok and sources then
		for _, source in ipairs(sources) do
			local itemID = source.itemID
			local classID, subclassID
			if itemID then
				local _, _, _, _, _, c, sc = (C_Item.GetItemInfoInstant or GetItemInfoInstant)(itemID)
				classID, subclassID = c, sc
			end
			local key = classID == ARMOR_CLASS_ID and SUBCLASS_TO_KEY[subclassID]
			if key then
				types[key] = types[key] or { collected = false }
				if source.isCollected then types[key].collected = true end
				found = true
			end
		end
	end
	local result = found and types or false
	byClass[visualID] = result
	return result
end

-- Copies of a grid entry, one per armor type, reused while the game's entry
-- stays the same (so refreshes don't redraw the models).
local splitCopies = setmetatable({}, { __mode = "k" })
local function GetSplitVisual(visualInfo, armorKey, collected)
	local byKey = splitCopies[visualInfo]
	if not byKey then byKey = {}; splitCopies[visualInfo] = byKey end
	local copy = byKey[armorKey]
	if not copy then
		copy = {}
		for k, v in pairs(visualInfo) do copy[k] = v end
		copy.fabArmorKey = armorKey
		byKey[armorKey] = copy
	end
	copy.isCollected = collected
	return copy
end

-- Instance replacement for WardrobeItemsCollectionMixin:FilterVisuals.
-- For a weapon type the character hasn't learned, the game returns an empty
-- list while that type is the active search category, though it returns the
-- full list for it otherwise. Point the search category at a learned type and
-- ask again.
local function FillUnlearnedWeaponList(self)
	local cat = self.activeCategory
	if not cat or cat < 12 or cat > 29 or (self.visualsList and #self.visualsList > 0) then return end
	if C_TransmogCollection.GetCategoryInfo(cat) then return end
	local loc = self.transmogLocation
	if not (loc and loc.IsAppearance and loc:IsAppearance()) then return end
	for other = 12, 29 do
		if C_TransmogCollection.GetCategoryInfo(other) then
			pcall(C_TransmogCollection.SetSearchAndFilterCategory, other)
			break
		end
	end
	local ok, list = pcall(C_TransmogCollection.GetCategoryAppearances, cat, loc:GetData())
	if ok and list then self.visualsList = list end
end

local function FilterVisuals(self)
	FillUnlearnedWeaponList(self)
	local armorSlot = IsArmorSlotActive(self)
	local applyArmor = armorSlot and ArmorFilterActive()
	local filtered = {}
	for _, visualInfo in ipairs(self.visualsList) do
		if not visualInfo.isHideVisual and not IsDevVisual(self, visualInfo.visualID) then
			local types = armorSlot and GetListedArmorTypes(self, visualInfo.visualID)
			local count = 0
			if types then for _ in pairs(types) do count = count + 1 end end
			if count >= 2 then
				-- Shared by items of different armor types: one entry per type.
				for _, t in ipairs(ARMOR_TYPES) do
					local typeInfo = types[t.key]
					if typeInfo and IsArmorTypeAllowed(t.key) and (not applyArmor or db.armorType == t.key)
						and ((typeInfo.collected and db.showCollected) or (not typeInfo.collected and db.showUncollected)) then
						filtered[#filtered + 1] = GetSplitVisual(visualInfo, t.key, typeInfo.collected)
					end
				end
			elseif count == 1 then
				-- One armor type listed: filter on that type only (other types
				-- with this look get their own entry, see AppendHiddenVisuals).
				if not applyArmor or types[db.armorType] then
					filtered[#filtered + 1] = visualInfo
				end
			elseif not applyArmor or PassesArmorFilter(visualInfo) then
				filtered[#filtered + 1] = visualInfo
			end
		end
	end
	AppendHiddenVisuals(self, filtered, applyArmor)
	self.filteredVisualsList = filtered
end

-- Progress bar counts follow the armor filter when it is in use.
local function UpdateProgressBar(self, ...)
	if ArmorFilterActive() and IsArmorSlotActive(self) and self.filteredVisualsList then
		local collected, total = 0, 0
		for _, visualInfo in ipairs(self.filteredVisualsList) do
			total = total + 1
			if visualInfo.isCollected then collected = collected + 1 end
		end
		self:GetParent():UpdateProgressBar(collected, total)
		return
	end
	return WardrobeItemsCollectionMixin.UpdateProgressBar(self, ...)
end

local function ArmorTypeLabel(key)
	for _, t in ipairs(ARMOR_TYPES) do
		if t.key == key then return t.label() end
	end
	return "All Armor Types"
end

local function SetArmorType(key)
	db.armorType = key
	Refresh()
end

-- Armor each class can wear (cosmetic is open to everyone).
local CLASS_ARMOR = {
	WARRIOR     = { cloth = true, leather = true, mail = true, plate = true },
	PALADIN     = { cloth = true, leather = true, mail = true, plate = true },
	DEATHKNIGHT = { cloth = true, leather = true, mail = true, plate = true },
	HUNTER      = { cloth = true, leather = true, mail = true },
	SHAMAN      = { cloth = true, leather = true, mail = true },
	EVOKER      = { cloth = true, leather = true, mail = true },
	ROGUE       = { cloth = true, leather = true },
	DRUID       = { cloth = true, leather = true },
	MONK        = { cloth = true, leather = true },
	DEMONHUNTER = { cloth = true, leather = true },
	MAGE        = { cloth = true },
	PRIEST      = { cloth = true },
	WARLOCK     = { cloth = true },
}

-- The class picked in Blizzard's class dropdown, or the player's own class.
local function GetViewedClassFile()
	local classID = C_TransmogCollection.GetClassFilter and C_TransmogCollection.GetClassFilter()
	local info = classID and C_CreatureInfo.GetClassInfo(classID)
	if info and info.classFile then return info.classFile end
	local _, classFile = UnitClass("player")
	return classFile
end

IsArmorTypeAllowed = function(key)
	if key == "all" or key == "cosmetic" then return true end
	local allowed = CLASS_ARMOR[GetViewedClassFile()]
	if not allowed then return true end -- unknown class: don't hide anything
	return allowed[key] or false
end

-- Hidden appearances -------------------------------------------------------
-- The game leaves some appearances out of the collection list entirely when
-- the character doesn't meet a requirement for the item (an exalted
-- reputation, for example). There's no API that lists them, but every
-- appearance ID can be asked for its items (this works without the item being
-- in the local cache, unlike looking items up by item ID), so a background scan
-- finds them and they are added to the grid greyed out. The game also refuses source info for them, so drawing,
-- the tooltip, ctrl-click and shift-click go through the item instead.

local SCAN_MAX_ID = 300000 -- appearance IDs (Nightclaw Mantle is 134318)
local SCAN_BUDGET_MS = 3 -- per frame, so the scan never costs noticeable FPS
local hiddenByCategory = {} -- categoryID -> { [visualID] = { itemID =, sourceID = } }
-- Where a running scan writes. When there is already a list (saved from last
-- session, or an earlier scan), the scan builds a fresh one and swaps it in when
-- it finishes, so the shown items don't disappear while it runs.
local scanTarget = hiddenByCategory
local hiddenFromCache = false
local scanNextID, scanDone = 1, false
local scanErrors, scanFound, scanLastError = 0, 0, nil
local scanWithAppearance, scanCantCollect = 0, 0
local scanFrame = CreateFrame("Frame")

local function ScanOnUpdate()
	local deadline = debugprofilestop() + SCAN_BUDGET_MS
	local getAllSources = C_TransmogCollection.GetAllAppearanceSources
	local getSourceInfo = C_TransmogCollection.GetSourceInfo
	while scanNextID <= SCAN_MAX_ID do
		local visualID = scanNextID
		scanNextID = visualID + 1
		-- pcall: one odd entry must not stop the whole scan.
		local ok, sources = pcall(getAllSources, visualID)
		if ok and sources and #sources > 0 then
			scanWithAppearance = scanWithAppearance + 1
			for _, sourceID in ipairs(sources) do
				local okInfo, info = pcall(getSourceInfo, sourceID)
				if okInfo and info then
					if info.playerCanCollect == false then scanCantCollect = scanCantCollect + 1 end
					-- isValidSourceForPlayer is only reliable once the item's data is
					-- loaded, so it is checked later, when the slot is shown.
					if info.categoryID and not info.isCollected and info.playerCanCollect == false
						and not info.isHideVisual then
						local list = scanTarget[info.categoryID]
						if not list then list = {}; scanTarget[info.categoryID] = list end
						local itemID = info.itemID or C_TransmogCollection.GetSourceItemID(sourceID)
						if itemID then
							local hidden = list[visualID]
							if not hidden then
								hidden = { itemID = itemID, sourceID = sourceID, alts = {} }
								list[visualID] = hidden
								scanFound = scanFound + 1
							end
							-- Every hidden item with this look, so the search box can
							-- find it by any of their names.
							hidden.alts[#hidden.alts + 1] = { itemID = itemID, sourceID = sourceID }
						end
					end
				elseif not okInfo then
					scanErrors = scanErrors + 1; scanLastError = info
				end
			end
		elseif not ok then
			scanErrors = scanErrors + 1; scanLastError = sources
		end
		if visualID % 25 == 0 and debugprofilestop() > deadline then return end
	end
	scanFrame:SetScript("OnUpdate", nil)
	if scanTarget ~= hiddenByCategory then
		-- Keep what was learned about items that are still in the list.
		local old = {}
		for _, list in pairs(hiddenByCategory) do
			for _, hidden in pairs(list) do
				for _, alt in ipairs(hidden.alts or { hidden }) do old[alt.sourceID] = alt end
			end
		end
		for categoryID, list in pairs(scanTarget) do
			local oldList = hiddenByCategory[categoryID]
			for visualID, hidden in pairs(list) do
				hidden.visualInfos = oldList and oldList[visualID] and oldList[visualID].visualInfos
				for _, alt in ipairs(hidden.alts) do
					local prev = old[alt.sourceID]
					if prev then
						alt.fabWasValid, alt.fabName, alt.fabShown = prev.fabWasValid, prev.fabName, prev.fabShown
					end
				end
			end
		end
		hiddenByCategory = scanTarget
	end
	scanDone, hiddenFromCache = true, false
	Refresh()
end

local function StartScan(force)
	if scanFrame:GetScript("OnUpdate") then return end
	if scanDone and not force then return end
	if next(hiddenByCategory) then
		scanTarget = {}
	else
		scanTarget = hiddenByCategory
	end
	scanNextID, scanDone = 1, false
	scanErrors, scanFound, scanLastError = 0, 0, nil
	scanWithAppearance, scanCantCollect = 0, 0
	scanFrame:SetScript("OnUpdate", ScanOnUpdate)
end

-- Saved hidden list ----------------------------------------------------------
-- The scan's list is saved account-wide (packed, per game build) and loaded at
-- once on the next login or /reload, so hidden items show right away. Which
-- items were shown is saved per character, since the game's answer can differ
-- per character. The scan still runs every session and replaces the list.

local function CurrentBuild()
	local version, build = GetBuildInfo()
	return tostring(version) .. "." .. tostring(build)
end

local function LoadHiddenCache()
	local cache = db.hiddenCache
	if not cache then return end
	if cache.build ~= CurrentBuild() or type(cache.cats) ~= "table" then
		db.hiddenCache = nil -- made on another game build: scan again
		return
	end
	local bySource = {}
	for categoryID, packed in pairs(cache.cats) do
		local list = {}
		for visualID, alts in packed:gmatch("(%d+)=([^;]+)") do
			local hidden
			for itemID, sourceID in alts:gmatch("(%d+):(%d+)") do
				itemID, sourceID = tonumber(itemID), tonumber(sourceID)
				if not hidden then hidden = { itemID = itemID, sourceID = sourceID, alts = {} } end
				local alt = { itemID = itemID, sourceID = sourceID }
				hidden.alts[#hidden.alts + 1] = alt
				bySource[sourceID] = alt
			end
			if hidden then list[tonumber(visualID)] = hidden end
		end
		hiddenByCategory[categoryID] = list
	end
	hiddenFromCache = next(hiddenByCategory) ~= nil
	local charDB = ForeverAppearanceBrowserCharDB
	if hiddenFromCache and type(charDB) == "table" and charDB.build == cache.build and type(charDB.shown) == "string" then
		for sourceID in charDB.shown:gmatch("%d+") do
			local alt = bySource[tonumber(sourceID)]
			if alt then alt.fabWasValid, alt.fabShown = true, true end
		end
	end
end

local function SaveHiddenCache()
	if not db then return end
	local build = CurrentBuild()
	-- Only a finished scan replaces the saved list; a list loaded from it and
	-- not yet rescanned is already saved.
	if scanDone then
		local cats = {}
		for categoryID, list in pairs(hiddenByCategory) do
			local parts = {}
			for visualID, hidden in pairs(list) do
				local alts = {}
				for _, alt in ipairs(hidden.alts or { hidden }) do
					alts[#alts + 1] = alt.itemID .. ":" .. alt.sourceID
				end
				parts[#parts + 1] = visualID .. "=" .. table.concat(alts, ",")
			end
			if #parts > 0 then cats[categoryID] = table.concat(parts, ";") end
		end
		db.hiddenCache = { build = build, cats = cats }
	end
	if scanDone or hiddenFromCache then
		local shown = {}
		for _, list in pairs(hiddenByCategory) do
			for _, hidden in pairs(list) do
				for _, alt in ipairs(hidden.alts or { hidden }) do
					if alt.fabShown then shown[#shown + 1] = alt.sourceID end
				end
			end
		end
		ForeverAppearanceBrowserCharDB = { build = build, shown = table.concat(shown, ",") }
	end
end

-- Items asked to load so their source info becomes reliable.
local requestedItems = {}
local MAX_REQUESTS_PER_REFRESH = 400
local refreshQueued = false
local loadWatcher = CreateFrame("Frame")
loadWatcher:RegisterEvent("GET_ITEM_INFO_RECEIVED")
loadWatcher:RegisterEvent("TRANSMOG_COLLECTION_UPDATED")
loadWatcher:SetScript("OnEvent", function(_, event, itemID)
	if event == "TRANSMOG_COLLECTION_UPDATED" then
		wipe(visualArmorCache) -- per-type collected state may have changed
		wipe(listedTypesCache)
		return
	end
	if not requestedItems[itemID] or refreshQueued then return end
	refreshQueued = true
	C_Timer.After(0.5, function()
		refreshQueued = false
		local items = WardrobeCollectionFrame and WardrobeCollectionFrame.ItemsCollectionFrame
		if items and items.Models then
			for _, model in ipairs(items.Models) do model.fabDrawn = nil end
		end
		Refresh()
	end)
end)

local function RequestItem(itemID)
	-- Ask again after a while: the server sometimes drops a request, and the
	-- client can forget an item later, which left that grid spot blank for good.
	local t = requestedItems[itemID]
	if type(t) == "number" and GetTime() - t < 10 then return false end
	requestedItems[itemID] = GetTime()
	C_Item.RequestLoadItemDataByID(itemID)
	return true
end

local function IsItemLoaded(itemID)
	if C_Item.IsItemDataCachedByID then return C_Item.IsItemDataCachedByID(itemID) end
	return C_Item.GetItemNameByID(itemID) ~= nil
end

-- Blizzard's search runs inside the game and never sees our added items, so
-- apply the search box text to them by item name.
local function GetSearchText()
	local box = WardrobeCollectionFrame and WardrobeCollectionFrame.SearchBox
	local text = box and box:GetText()
	if text and text ~= "" then return text:lower() end
end

local function GetItemArmorKey(itemID)
	local _, _, _, _, _, classID, subclassID = (C_Item.GetItemInfoInstant or GetItemInfoInstant)(itemID)
	if classID == ARMOR_CLASS_ID then return SUBCLASS_TO_KEY[subclassID] end
end

-- Developer and test items that are in the game data but were never meant
-- for players (for example "Transmog UI Trim Head Item"). Matched on the
-- lower-cased item name.
local DEV_NAME_PATTERNS = {
	"^transmog ui", "transmog test", "%f[%w]test%f[%W]", "%f[%w]qa%f[%W]",
	"%f[%w]dnt%f[%W]", "%f[%w]ph%f[%W]", "placeholder", "deprecated", "unused",
	"debug", "^monster %-", "^zz", "%f[%w]template%f[%W]",
	"do not use", "dev only", "^npc ", "^%[", "^ai ",
}
local function IsDevItemName(name)
	name = name:lower()
	for _, pattern in ipairs(DEV_NAME_PATTERNS) do
		if name:find(pattern) then return true end
	end
	return false
end

-- The game lists a few developer items too. An appearance is left out when
-- every item that has it is a developer item.
local devVisualCache = {}
IsDevVisual = function(items, visualID)
	local cached = devVisualCache[visualID]
	if cached ~= nil then return cached end
	local itemIDs = {}
	local ok, sources = pcall(C_TransmogCollection.GetAppearanceSources, visualID, items.activeCategory, items.transmogLocation)
	if ok and sources then
		for _, source in ipairs(sources) do
			if source.itemID then itemIDs[#itemIDs + 1] = source.itemID end
		end
	end
	if #itemIDs == 0 then
		local okAll, all = pcall(C_TransmogCollection.GetAllAppearanceSources, visualID)
		if okAll and all then
			for _, sourceID in ipairs(all) do
				local itemID = C_TransmogCollection.GetSourceItemID(sourceID)
				if itemID then itemIDs[#itemIDs + 1] = itemID end
			end
		end
	end
	if #itemIDs == 0 then devVisualCache[visualID] = false; return false end
	local allDev, unknown = true, false
	for _, itemID in ipairs(itemIDs) do
		local name = C_Item.GetItemNameByID(itemID)
		if not name then
			unknown = true
			RequestItem(itemID)
		elseif not IsDevItemName(name) then
			allDev = false
			break
		end
	end
	if not allDev then devVisualCache[visualID] = false; return false end
	if unknown then return false end -- decide once the names have loaded
	devVisualCache[visualID] = true
	return true
end

AppendHiddenVisuals = function(items, filtered, applyArmor)
	if not db.showUncollected then return end -- hidden ones always follow Not Collected
	local loc = items.transmogLocation
	if not (loc and loc.IsAppearance and loc:IsAppearance()) then return end
	local list = items.activeCategory and hiddenByCategory[items.activeCategory]
	if not list then return end

	-- Match the game's own uncollected entries on the fields its sort looks
	-- at before item level, so added items mix in by item level.
	local present, usable = {}, nil
	for _, visualInfo in ipairs(items.visualsList) do
		present[visualInfo.visualID] = true
		if usable == nil and not visualInfo.isCollected then usable = visualInfo.isUsable end
	end

	-- In armor slots one look can be shared by items of different armor types
	-- (Nightshade Tunic is leather, Heavy Scorpid Vest is mail). Each armor
	-- type gets its own entry, so a hidden item is added when the game lists
	-- no item of its armor type for that look, even if it lists the look.
	local armorSlot = IsArmorSlotActive(items)
	local requests = 0
	local search = GetSearchText()
	for visualID, hidden in pairs(list) do
		local listedTypes
		if present[visualID] then
			-- false: the game lists the look but its armor types aren't known
			-- (or it isn't armor), so leave it to the game's entry.
			listedTypes = armorSlot and GetListedArmorTypes(items, visualID) or false
		end
		if listedTypes ~= false then
			-- Pick one hidden item per armor type to show for this look: one the
			-- game still hides from this character, matching the search if there
			-- is one. Outside armor slots there is a single pick.
			local picks, order = {}, {}
			for _, alt in ipairs(hidden.alts or { hidden }) do
				local altKey = armorSlot and GetItemArmorKey(alt.itemID) or "any"
				if not picks[altKey] and not (listedTypes and listedTypes[altKey]) then
					local ok, info = pcall(C_TransmogCollection.GetSourceInfo, alt.sourceID)
					local valid = ok and info and info.isValidSourceForPlayer and not info.isCollected and info.playerCanCollect == false
					local loaded = IsItemLoaded(alt.itemID)
					if not valid and not loaded and requests < MAX_REQUESTS_PER_REFRESH then
						if RequestItem(alt.itemID) then requests = requests + 1 end
					end
					local name = C_Item.GetItemNameByID(alt.itemID)
					-- The game only answers reliably while the item's data is loaded, and
					-- the client forgets items again (after browsing other slots), which
					-- made whole pages of added items vanish. Remember what we learned.
					if valid then
						alt.fabWasValid = true
						if name then alt.fabName = name end
					elseif ok and info and (info.isCollected or loaded) then
						-- a real "no" (data loaded, or collected now)
						alt.fabWasValid, alt.fabShown = nil, nil
					end
					name = name or alt.fabName
					if valid or alt.fabWasValid then
						-- Names are needed to leave out developer items, so wait for them.
						if not name then
							if requests < MAX_REQUESTS_PER_REFRESH and RequestItem(alt.itemID) then
								requests = requests + 1
							end
							-- Shown before (so not a developer item, see below): keep
							-- showing it while the name loads, unless a search needs it.
							if alt.fabShown and not search then
								picks[altKey] = alt
								order[#order + 1] = altKey
							end
						elseif not IsDevItemName(name) and (not search or name:lower():find(search, 1, true)) then
							alt.fabShown = true
							picks[altKey] = alt
							order[#order + 1] = altKey
						end
					end
				end
				if not armorSlot and picks[altKey] then break end
			end
			for _, key in ipairs(order) do
				local pick = picks[key]
				local armorKey = GetItemArmorKey(pick.itemID)
				local fits = not armorKey or IsArmorTypeAllowed(armorKey)
				if fits and applyArmor then fits = (db.armorType == armorKey) end
				if fits then
					-- Reuse one table per item, so grid refreshes don't redraw models
					-- that are already showing the right item.
					hidden.visualInfos = hidden.visualInfos or {}
					local v = hidden.visualInfos[pick.itemID]
					if not v then
						v = {
							visualID = visualID, isCollected = false, isUsable = false, isFavorite = false,
							isHideVisual = false, canDisplayOnPlayer = true, uiOrder = 0, exclusions = 0,
							fabItemID = pick.itemID, fabSourceID = pick.sourceID,
						}
						hidden.visualInfos[pick.itemID] = v
					end
					v.isUsable = usable or false
					-- Always set (1 until the item level is known), so every added
					-- entry sorts the same way.
					if not v.fabHasIlvl then
						local level = select(4, C_Item.GetItemInfo(pick.itemID))
						if level and level > 0 then
							v.minIlvl, v.fabHasIlvl = level, true
						else
							v.minIlvl = 1
							RequestItem(pick.itemID)
						end
					end
					filtered[#filtered + 1] = v
				end
			end
		end
	end
end

local function ItemLink(itemID)
	local _, link = C_Item.GetItemInfo(itemID)
	return link or ("item:" .. itemID)
end

local ResetGridModel
-- Rebuild a stuck grid model from scratch (Blizzard's Reload skips the work
-- when nothing about the slot changed, so make it think something did), then
-- let Blizzard's grid put the look and camera back on.
ResetGridModel = function(items, model)
	local startInfo = model.visualInfo
	model.modelSetupData = nil
	model.shouldUseNativeForm = nil
	if not pcall(model.Reload, model) then return end
	local tries = 0
	local function Redraw()
		tries = tries + 1
		if not (items:IsVisible() and model:IsShown()) or model.visualInfo ~= startInfo then return end
		if not (model.IsGeoReady and model:IsGeoReady()) and tries < 20 then
			C_Timer.After(0.15, Redraw)
			return
		end
		model.visualInfo = nil
		model.cameraID = nil
		model.fabDrawn = nil
		model.fabShownKey = nil
		model.fabPendingTryOn = nil
		model.fabCheckInfo = nil
		model.fabCheckStep = nil
		model.fabHiddenInfo = nil
		model.fabHiddenStep = nil
		model.fabWeaponRetryInfo = nil
		items:UpdateItems()
	end
	C_Timer.After(0.15, Redraw)
end

-- What to put on a grid model for this look, and the item it needs loaded.
-- Prefers Blizzard's pick, then any source whose item is already loaded, so a
-- source the server never sends doesn't leave the spot blank.
local function PickDrawSource(items, info)
	if info.fabItemID then return "item:" .. info.fabItemID, info.fabItemID end
	local function ItemOf(src)
		local ok, si = pcall(C_TransmogCollection.GetSourceInfo, src)
		return ok and si and si.itemID
	end
	local ok, src = pcall(items.GetAnAppearanceSourceFromVisual, items, info.visualID)
	if ok and src and src ~= Constants.Transmog.NoTransmogID then
		local itemID = ItemOf(src)
		if not itemID or IsItemLoaded(itemID) then return src, itemID end
	else
		src = nil
	end
	local okAll, all = pcall(C_TransmogCollection.GetAllAppearanceSources, info.visualID)
	for _, other in ipairs(okAll and all or {}) do
		local itemID = ItemOf(other)
		if itemID and IsItemLoaded(itemID) then return other, itemID end
		if itemID then C_Item.RequestLoadItemDataByID(itemID) end
	end
	src = src or (okAll and all and all[1])
	return src, src and ItemOf(src)
end

-- Shared spinning loader + 50% dim overlay used on tiles and previews while 3D models load.
local function CurrentSpinnerAlpha(spinner, now)
	if not spinner:IsShown() then return 0 end
	if spinner.animMode == "in" then
		if now <= spinner.animStart then return spinner.animFrom end
		local p = math.min(1, (now - spinner.animStart) / spinner.animDur)
		return spinner.animFrom + (1 - spinner.animFrom) * p
	elseif spinner.animMode == "out" then
		local p = math.min(1, (now - spinner.animStart) / spinner.animDur)
		return spinner.animFrom * (1 - p)
	end
	return spinner:GetAlpha()
end

local function SetSpinnerActive(spinner, show)
	if not spinner then return end
	local now = GetTime()
	if show then
		if spinner:IsShown() and not spinner.fadingOut then return end
		local alpha = CurrentSpinnerAlpha(spinner, now)
		if spinner.fadeOut:IsPlaying() then spinner.fadeOut:Stop() end
		spinner.fadingOut = false
		spinner:SetAlpha(alpha)
		spinner:Show()
		if not spinner.spin:IsPlaying() then spinner.spin:Play() end
		local delay = alpha > 0.05 and 0 or 0.03
		spinner.animMode = "in"
		spinner.animStart = now + delay
		spinner.animDur = 0.35
		spinner.animFrom = alpha
		spinner.fadeInAnim:SetFromAlpha(alpha)
		spinner.fadeInAnim:SetStartDelay(delay)
		spinner.fadeIn:Play()

		-- Only fade the spinning ring in if loading lasts longer than 0.25s.
		if spinner.ringFadeIn:IsPlaying() then spinner.ringFadeIn:Stop() end
		local ringAlpha = spinner.ring:IsShown() and spinner.ring:GetAlpha() or 0
		if ringAlpha > 0.05 then
			spinner.ring:SetAlpha(ringAlpha)
			spinner.ring:Show()
			spinner.ringShownAt = now
			spinner.ringFadeInAnim:SetFromAlpha(ringAlpha)
			spinner.ringFadeInAnim:SetStartDelay(0)
			spinner.ringFadeIn:Play()
		else
			spinner.ring:SetAlpha(0)
			spinner.ring:Show()
			spinner.ringShownAt = now + 0.25
			spinner.ringFadeInAnim:SetFromAlpha(0)
			spinner.ringFadeInAnim:SetStartDelay(0.25)
			spinner.ringFadeIn:Play()
		end
	else
		if not spinner:IsShown() or spinner.fadingOut then return end
		local alpha = CurrentSpinnerAlpha(spinner, now)
		if spinner.fadeIn:IsPlaying() then spinner.fadeIn:Stop() end
		if spinner.ringFadeIn:IsPlaying() then
			spinner.ringFadeIn:Stop()
			if now <= (spinner.ringShownAt or now) then
				spinner.ring:SetAlpha(0)
				spinner.ring:Hide()
			else
				spinner.ring:SetAlpha(math.min(1, (now - spinner.ringShownAt) / 0.35))
			end
		end
		spinner:SetAlpha(alpha)
		if alpha <= 0.02 then
			spinner.animMode = nil
			spinner:Hide()
			return
		end
		spinner.fadingOut = true
		spinner.animMode = "out"
		spinner.animStart = now
		spinner.animDur = 0.45
		spinner.animFrom = alpha
		spinner.fadeOutAnim:SetFromAlpha(alpha)
		spinner.fadeOut:Play()
	end
end

local function CreateSpinner(parent, size, dimRegion)
	local f = CreateFrame("Frame", nil, parent)
	local s = size or 38
	f:SetSize(s, s)
	local dim = f:CreateTexture(nil, "BACKGROUND")
	dim:SetAllPoints(dimRegion or f)
	dim:SetColorTexture(0, 0, 0, 0.5)
	f.dim = dim

	local ring = CreateFrame("Frame", nil, f)
	ring:SetAllPoints()
	ring:SetAlpha(0)
	ring:Hide()
	f.ring = ring

	local tex = ring:CreateTexture(nil, "OVERLAY")
	tex:SetAllPoints()
	tex:SetTexture("Interface\\COMMON\\StreamCircle")
	tex:SetBlendMode("ADD")
	local spin = tex:CreateAnimationGroup()
	local rot = spin:CreateAnimation("Rotation")
	rot:SetDegrees(-360)
	rot:SetDuration(1.1)
	spin:SetLooping("REPEAT")
	f.spin = spin

	local ringFadeIn = ring:CreateAnimationGroup()
	local ringFadeInAnim = ringFadeIn:CreateAnimation("Alpha")
	ringFadeInAnim:SetFromAlpha(0)
	ringFadeInAnim:SetToAlpha(1)
	ringFadeInAnim:SetStartDelay(0.25)
	ringFadeInAnim:SetDuration(0.35)
	ringFadeInAnim:SetSmoothing("IN_OUT")
	ringFadeIn:SetScript("OnFinished", function() ring:SetAlpha(1) end)
	f.ringFadeIn = ringFadeIn
	f.ringFadeInAnim = ringFadeInAnim

	local fadeIn = f:CreateAnimationGroup()
	local fadeInAnim = fadeIn:CreateAnimation("Alpha")
	fadeInAnim:SetFromAlpha(0)
	fadeInAnim:SetToAlpha(1)
	fadeInAnim:SetStartDelay(0.03)
	fadeInAnim:SetDuration(0.35)
	fadeInAnim:SetSmoothing("IN_OUT")
	fadeIn:SetScript("OnFinished", function()
		f.animMode = nil
		f:SetAlpha(1)
	end)
	f.fadeIn = fadeIn
	f.fadeInAnim = fadeInAnim

	local fadeOut = f:CreateAnimationGroup()
	local fadeOutAnim = fadeOut:CreateAnimation("Alpha")
	fadeOutAnim:SetFromAlpha(1)
	fadeOutAnim:SetToAlpha(0)
	fadeOutAnim:SetDuration(0.45)
	fadeOutAnim:SetSmoothing("IN_OUT")
	fadeOut:SetScript("OnFinished", function()
		f.fadingOut = false
		f.animMode = nil
		f:SetAlpha(0)
		f:Hide()
		ring:SetAlpha(0)
		ring:Hide()
		spin:Stop()
	end)
	f.fadeOut = fadeOut
	f.fadeOutAnim = fadeOutAnim

	f:SetScript("OnHide", function()
		f.fadingOut = false
		f.animMode = nil
		spin:Stop()
		ringFadeIn:Stop()
		fadeIn:Stop()
		fadeOut:Stop()
		ring:SetAlpha(0)
		ring:Hide()
		f:SetAlpha(0)
		f:Hide()
	end)
	f.SetActive = SetSpinnerActive
	f:SetAlpha(0)
	f:Hide()
	return f
end

local function SetTileSpinner(items, model, show)
	model.fabSpinnerActive = show and true or false
	if show then
		if not model.fabSpinner then
			model.fabSpinner = CreateSpinner(items, 38, model)
			model.fabSpinner:SetPoint("CENTER", model, "CENTER")
		end
		model.fabSpinner:SetFrameLevel(model:GetFrameLevel() + 5)
		SetSpinnerActive(model.fabSpinner, true)
	elseif model.fabSpinner then
		SetSpinnerActive(model.fabSpinner, false)
	end
end

-- Single shared retry scheduler for all visible grid models, instead of
-- spawning dozens of per-model timers on every page turn.
local HIDDEN_RETRY_DELAYS = { 0.3, 1, 2.5 }
local ARMOR_CHECK_DELAYS = { 0.03, 0.2, 0.5, 1.5, 3, 5, 8, 12 }
local checkToken, checkScheduledAt = 0, nil
local seenVisible = {} -- shownKey -> true once observed visible this session

local function ScheduleModelChecks(items)
	if not (items and items:IsVisible() and items.Models) then
		checkScheduledAt = nil
		return
	end
	local now = GetTime()
	local earliest
	for _, model in ipairs(items.Models) do
		if model:IsShown() and model.visualInfo then
			if model.fabPendingTryOn == model.visualInfo then
				earliest = now
				break
			end
			if model.fabWeaponRetryInfo == model.visualInfo and model.fabWeaponRetryAt then
				if not earliest or model.fabWeaponRetryAt < earliest then earliest = model.fabWeaponRetryAt end
			end
			if model.fabWeaponGeoWait == model.visualInfo then
				local due = now + 0.15
				if not earliest or due < earliest then earliest = due end
			end
			if model.fabHiddenInfo == model.visualInfo and model.fabHiddenStep then
				local due = model.fabHiddenStart + HIDDEN_RETRY_DELAYS[model.fabHiddenStep]
				if not earliest or due < earliest then earliest = due end
			end
			if model.fabSpinnerActive then
				local due = now + 0.05
				if not earliest or due < earliest then earliest = due end
			end
			if model.fabCheckInfo == model.visualInfo and model.fabCheckStep then
				local due = model.fabCheckStart + ARMOR_CHECK_DELAYS[model.fabCheckStep]
				if not earliest or due < earliest then earliest = due end
			end
		end
	end
	if not earliest then
		checkScheduledAt = nil
		return
	end
	if checkScheduledAt and earliest >= checkScheduledAt - 0.04 then return end
	checkToken = checkToken + 1
	local token = checkToken
	checkScheduledAt = earliest
	C_Timer.After(math.max(0.01, earliest - now), function()
		if token ~= checkToken then return end
		checkScheduledAt = nil
		if not items:IsVisible() then return end
		local t = GetTime()
		for _, model in ipairs(items.Models) do
			local info = model:IsShown() and model.visualInfo
			if info then
				if model.fabPendingTryOn == info then
					model.fabPendingTryOn = nil
					if info.fabItemID then
						if IsItemLoaded(info.fabItemID) then
							model.fabDrawn = info
							model:TryOn("item:" .. info.fabItemID)
							model.fabHiddenInfo = info
							model.fabHiddenStart = t
							model.fabHiddenStep = 1
						else
							RequestItem(info.fabItemID)
						end
					else
						local tryOn, itemID = PickDrawSource(items, info)
						if tryOn then
							if type(tryOn) == "number" or not itemID or IsItemLoaded(itemID) then
								pcall(model.TryOn, model, tryOn)
							end
							if itemID and not IsItemLoaded(itemID) then
								RequestItem(itemID)
							end
						end
					end
					local slotID = model.fabCheckSlotID
					local geoReady = model.IsGeoReady and model:IsGeoReady()
					if info.canDisplayOnPlayer == false or (geoReady and slotID and (not model:IsSlotAllowed(slotID) or model:IsSlotVisible(slotID))) then
						if model.fabShownKey and geoReady and slotID and model:IsSlotVisible(slotID) then
							seenVisible[model.fabShownKey] = true
						end
						model.fabCheckStep = nil
						SetTileSpinner(items, model, false)
					end
				end
				if model.fabWeaponRetryInfo == info and model.fabWeaponRetryAt and t >= model.fabWeaponRetryAt then
					model.fabWeaponRetryInfo = nil
					model:ClearModel()
					model:SetItemAppearance(info.visualID)
					if model.cameraID then Model_ApplyUICamera(model, model.cameraID) end
				end
				if model.fabWeaponGeoWait == info then
					local ready = (model.IsGeoReady and model:IsGeoReady()) or (t - (model.fabWeaponGeoStart or t) >= 3)
					if ready then
						model.fabWeaponGeoWait = nil
						SetTileSpinner(items, model, false)
					end
				end
				if model.fabHiddenInfo == info and model.fabHiddenStep then
					local due = model.fabHiddenStart + HIDDEN_RETRY_DELAYS[model.fabHiddenStep]
					if t >= due then
						model:TryOn("item:" .. info.fabItemID)
						local nextStep = model.fabHiddenStep + 1
						if HIDDEN_RETRY_DELAYS[nextStep] then
							model.fabHiddenStep = nextStep
						else
							model.fabHiddenInfo, model.fabHiddenStep = nil, nil
						end
					end
				end
				if model.fabSpinnerActive and model.fabCheckInfo == info and model.fabPendingTryOn ~= info then
					local slotID = model.fabCheckSlotID
					local geoReady = model.IsGeoReady and model:IsGeoReady()
					if info.canDisplayOnPlayer == false or (geoReady and slotID and (not model:IsSlotAllowed(slotID) or model:IsSlotVisible(slotID))) then
						if model.fabShownKey and geoReady and slotID and model:IsSlotVisible(slotID) then
							seenVisible[model.fabShownKey] = true
						end
						model.fabCheckStep = nil
						SetTileSpinner(items, model, false)
					elseif model.fabCheckStart and (t - model.fabCheckStart >= 3) then
						model.fabSpinnerTimedOut = info
						SetTileSpinner(items, model, false)
					end
				end
				if model.fabCheckInfo == info and model.fabCheckStep then
					local delay = ARMOR_CHECK_DELAYS[model.fabCheckStep]
					if t >= model.fabCheckStart + delay then
						local slotID = model.fabCheckSlotID
						local geoReady = model.IsGeoReady and model:IsGeoReady()
						if info.canDisplayOnPlayer == false or (geoReady and slotID and (not model:IsSlotAllowed(slotID) or model:IsSlotVisible(slotID))) then
							if model.fabShownKey and geoReady and slotID and model:IsSlotVisible(slotID) then
								seenVisible[model.fabShownKey] = true
							end
							model.fabCheckStep = nil
							SetTileSpinner(items, model, false)
						else
							local tryOn, itemID = PickDrawSource(items, info)
							local loaded = tryOn and (type(tryOn) == "number" or not itemID or IsItemLoaded(itemID))
							if itemID and not IsItemLoaded(itemID) then
								RequestItem(itemID)
							end
							if delay >= 3 and model.fabReloaded ~= info and (not geoReady or loaded) then
								-- A model can get stuck: it stops taking new items, so it keeps
								-- showing the old look (or nothing) on every page after. TryOn
								-- alone never fixed it, so rebuild the model once.
								model.fabReloaded = info
								model.fabCheckStep = nil
								ResetGridModel(items, model)
							elseif geoReady and tryOn and loaded then
								pcall(model.TryOn, model, tryOn)
							end
							if model.fabCheckStep then
								local nextStep = model.fabCheckStep + 1
								model.fabCheckStep = ARMOR_CHECK_DELAYS[nextStep] and nextStep or nil
								if delay >= 3 or not model.fabCheckStep then
									model.fabSpinnerTimedOut = info
									SetTileSpinner(items, model, false)
								end
							else
								SetTileSpinner(items, model, false)
							end
						end
					end
				end
			else
				SetTileSpinner(items, model, false)
			end
		end
		ScheduleModelChecks(items)
	end)
end

-- Blizzard draws armor through the source lookup the game refuses for these,
-- so put the item on the model ourselves after each grid update.
local function DrawHiddenModels(items)
	local loc = items.transmogLocation
	if not (loc and loc.IsAppearance and loc:IsAppearance()) or not items.activeCategory then return end
	-- Weapons are drawn by Blizzard (SetItemAppearance works for them); only
	-- their camera needs fixing. Armor is put on the model here.
	local cat = items.activeCategory
	local _, gameSaysWeapon = C_TransmogCollection.GetCategoryInfo(cat)
	-- Weapon types the character hasn't learned: the game gives no category
	-- info, so Blizzard's grid treats them as armor and the models stay empty.
	-- Draw them as weapons here.
	local unlearnedWeapon = not gameSaysWeapon and cat >= 12 and cat <= 29
	local isArmor = not gameSaysWeapon and not unlearnedWeapon
	local variation = TransmogUtil and TransmogUtil.GetCameraVariation and TransmogUtil.GetCameraVariation(items.transmogLocation)
	local slotID = loc:GetSlotID()
	local now = GetTime()
	local needsCheck = false
	for _, model in ipairs(items.Models) do
		local info = model:IsShown() and model.visualInfo
		-- DressUpModel batches UndressSlot + TryOn in the same frame, which leaves
		-- the previous page's item on screen while the new one streams. Strip the
		-- slot now and defer TryOn by one frame so the model undresses first.
		local shownKey = info and (cat .. ":" .. info.visualID)
		if isArmor and info then
			if model.fabShownKey ~= shownKey then
				model.fabShownKey = shownKey
				model.fabDrawn = nil
				model.fabSpinnerTimedOut = (model.fabReloaded == info) and info or nil
				if seenVisible[shownKey] then
					-- Already loaded earlier this session: skip the 1-frame undress
					-- delay so going back to an earlier page renders immediately.
					model.fabPendingTryOn = nil
					if info.fabItemID then
						pcall(model.UndressSlot, model, slotID)
					end
				else
					pcall(model.UndressSlot, model, slotID)
					if info.canDisplayOnPlayer ~= false then
						model.fabPendingTryOn = info
						SetTileSpinner(items, model, model.fabSpinnerTimedOut ~= info)
						needsCheck = true
					else
						model.fabPendingTryOn = nil
						SetTileSpinner(items, model, false)
					end
				end
			end
		elseif info then
			model.fabPendingTryOn = nil
			if model.fabShownKey ~= shownKey then
				model.fabShownKey = shownKey
				if model.IsGeoReady and not model:IsGeoReady() then
					model.fabWeaponGeoWait = info
					model.fabWeaponGeoStart = now
					SetTileSpinner(items, model, true)
					needsCheck = true
				else
					model.fabWeaponGeoWait = nil
					SetTileSpinner(items, model, false)
				end
			end
		else
			model.fabShownKey = nil
			model.fabPendingTryOn = nil
			model.fabWeaponGeoWait = nil
			SetTileSpinner(items, model, false)
		end
		if unlearnedWeapon then
			if info then
				if model.fabWeaponDrawn ~= info then
					model.fabWeaponDrawn = info
					-- Blizzard already ran TryOn on this model (it thinks this is
					-- armor), which leaves a second copy; clear it first.
					model:ClearModel()
					model:SetItemAppearance(info.visualID)
					model.cameraID = nil -- re-apply the camera below
					model.fabWeaponRetryInfo = info
					model.fabWeaponRetryAt = now + 0.2
					model.fabWeaponGeoWait = info
					model.fabWeaponGeoStart = now
					SetTileSpinner(items, model, true)
					needsCheck = true
				end
				-- The appearance's own camera is wrong for these (zoomed in and
				-- cut off); a source's camera frames them right. Blizzard puts
				-- its own back on each update, so apply this every time.
				if not info.fabItemID then
					if info.fabCameraSource == nil then
						local okAll, all = pcall(C_TransmogCollection.GetAllAppearanceSources, info.visualID)
						info.fabCameraSource = okAll and all and all[1] or false
					end
					if info.fabCameraSource then
						local ok, cameraID = pcall(C_TransmogCollection.GetAppearanceCameraIDBySource, info.fabCameraSource, variation)
						if ok and cameraID and cameraID ~= 0 and model.cameraID ~= cameraID then
							Model_ApplyUICamera(model, cameraID)
							model.cameraID = cameraID
						end
					end
				end
			else
				model.fabWeaponDrawn = nil
				model.fabWeaponRetryInfo = nil
			end
		else
			model.fabWeaponDrawn = nil
			model.fabWeaponRetryInfo = nil
		end
		if info and info.fabItemID then
			-- Blizzard picks the camera from the appearance, which the game won't
			-- describe for these, so the framing comes out wrong. Use the source's
			-- camera instead, every update, since Blizzard re-applies its own.
			local ok, cameraID = pcall(C_TransmogCollection.GetAppearanceCameraIDBySource, info.fabSourceID, variation)
			if ok and cameraID and cameraID ~= 0 and model.cameraID ~= cameraID then
				Model_ApplyUICamera(model, cameraID)
				model.cameraID = cameraID
			end
			if isArmor and model.fabDrawn ~= info and model.fabPendingTryOn ~= info then
				-- The model stays empty if the item isn't loaded yet; ask for it and
				-- draw again once it arrives (GET_ITEM_INFO_RECEIVED refreshes the grid).
				if IsItemLoaded(info.fabItemID) then
					model.fabDrawn = info
					model:TryOn("item:" .. info.fabItemID)
					-- A model can come up empty even with the item loaded (its 3D
					-- data still streaming in), so put the item on again shortly.
					model.fabHiddenInfo = info
					model.fabHiddenStart = now
					model.fabHiddenStep = 1
					needsCheck = true
				else
					RequestItem(info.fabItemID)
				end
			end
		else
			model.fabDrawn = nil
			model.fabHiddenInfo, model.fabHiddenStep = nil, nil
		end
		-- Armor models sometimes come up empty (the 3D data is still streaming
		-- in), which also makes the tooltip wrongly say the look isn't visible
		-- in Dracthyr form. Check a little later and put the item on again.
		if isArmor and info then
			local geoReady = model.IsGeoReady and model:IsGeoReady()
			local pending = (model.fabPendingTryOn == info)
			local ready = (not pending) and ((info.canDisplayOnPlayer == false) or (geoReady and (not model:IsSlotAllowed(slotID) or model:IsSlotVisible(slotID))))
			if ready then
				model.fabSpinnerTimedOut = nil
				if geoReady and model:IsSlotVisible(slotID) then seenVisible[shownKey] = true end
			end
			SetTileSpinner(items, model, not ready and model.fabSpinnerTimedOut ~= info)
			if model.fabCheckInfo ~= info then
				model.fabCheckInfo = info
				model.fabCheckSlotID = slotID
				model.fabCheckStart = now
				model.fabCheckStep = ready and nil or 1
				if not ready then needsCheck = true end
			end
		else
			model.fabCheckInfo, model.fabCheckStep = nil, nil
			model.fabSpinnerTimedOut = nil
		end
	end
	if needsCheck then ScheduleModelChecks(items) end
end

-- Armor type label of one item ("Leather", "Cosmetic"), or nil if not armor.
local function ItemArmorLabel(itemID)
	local key = itemID and GetItemArmorKey(itemID)
	if not key then return nil end
	for _, t in ipairs(ARMOR_TYPES) do
		if t.key == key then return t.label() end
	end
end

-- Rewrites Blizzard's appearance tooltip so the shown item's armor type goes
-- right under the title. GameTooltip can only append, so the lines are read
-- back and re-added (they are plain text lines). Items of other armor types
-- get their own grid entry, so the "other items" rows need no type.
local function AddArmorTypesToTooltip(tooltip, sources, skipShow)
	local labelByName = {}
	for _, source in ipairs(sources) do
		if source.name and source.itemID then
			labelByName[source.name] = labelByName[source.name] or ItemArmorLabel(source.itemID)
		end
	end
	if not next(labelByName) then return false end

	local name = tooltip:GetName()
	local lines = {}
	for i = 1, tooltip:NumLines() do
		local left, right = _G[name .. "TextLeft" .. i], _G[name .. "TextRight" .. i]
		local lt = left:GetText() or " "
		local rt = right and right:IsShown() and right:GetText()
		local l = { lt = lt, rt = rt }
		l.lr, l.lg, l.lb = left:GetTextColor()
		if rt then
			l.rr, l.rg, l.rb = right:GetTextColor()
		end
		lines[i] = l
	end
	if #lines == 0 then return false end

	local titleLabel = labelByName[lines[1].lt]
	tooltip:ClearLines()
	for i, l in ipairs(lines) do
		if l.rt then
			tooltip:AddDoubleLine(l.lt, l.rt, l.lr, l.lg, l.lb, l.rr, l.rg, l.rb)
		else
			tooltip:AddLine(l.lt, l.lr, l.lg, l.lb, i > 1)
		end
		if i == 1 and titleLabel then tooltip:AddLine(titleLabel, 1, 1, 1) end
	end
	if not skipShow then tooltip:Show() end
	return true
end


-- Blizzard leaves out where an appearance comes from once it's collected.
-- Add it back so the tooltip always says where the item drops.
local function SourceText(src)
	if not (src and src.sourceType) then return nil end
	if src.sourceType == TRANSMOG_SOURCE_BOSS_DROP and src.sourceID then
		local ok, drops = pcall(C_TransmogCollection.GetAppearanceSourceDrops, src.sourceID)
		if ok and drops and #drops == 1 and drops[1].encounter and WARDROBE_TOOLTIP_BOSS_DROP_FORMAT then
			local where = WARDROBE_TOOLTIP_ENCOUNTER_SOURCE:format(drops[1].encounter, drops[1].instance)
			return WARDROBE_TOOLTIP_BOSS_DROP_FORMAT:format(where)
		elseif ok and drops and #drops > 1 and drops[1].instance and WARDROBE_TOOLTIP_BOSS_DROP_FORMAT then
			return WARDROBE_TOOLTIP_BOSS_DROP_FORMAT:format(drops[1].instance)
		end
	end
	return _G["TRANSMOG_SOURCE_" .. src.sourceType]
end
local function AddCollectedSource(tooltip, src, skipShow)
	if not (src and src.isCollected) then return false end
	local text = SourceText(src)
	if text and text ~= "" then
		tooltip:AddLine(text, 1, 1, 1)
		if not skipShow then tooltip:Show() end
		return true
	end
	return false
end

-- On weapon types the character hasn't learned, the game gives no item list
-- for an appearance, so tooltips and ctrl-click find nothing. Pick an item
-- with that appearance ourselves.
local function IsUnlearnedWeaponCategory(cat)
	return cat and cat >= 12 and cat <= 29 and not C_TransmogCollection.GetCategoryInfo(cat)
end
local function AnyItemForVisual(visualID)
	local ok, all = pcall(C_TransmogCollection.GetAllAppearanceSources, visualID)
	if not (ok and all) then return end
	local fallback
	for _, sourceID in ipairs(all) do
		local okInfo, info = pcall(C_TransmogCollection.GetSourceInfo, sourceID)
		local itemID = okInfo and info and info.itemID or C_TransmogCollection.GetSourceItemID(sourceID)
		if itemID then
			local name = C_Item.GetItemNameByID(itemID)
			if name and not IsDevItemName(name) then return itemID end
			if not name then RequestItem(itemID) end
			fallback = fallback or itemID
		end
	end
	return fallback
end

-- Blizzard-style source list for an appearance on an unlearned weapon type,
-- built from every item with that appearance in the active category.
local function BuildUnlearnedSources(items, visualID)
	local ok, all = pcall(C_TransmogCollection.GetAllAppearanceSources, visualID)
	local sources, seen = {}, {}
	if not (ok and all) then return sources end
	for _, sourceID in ipairs(all) do
		local okInfo, info = pcall(C_TransmogCollection.GetSourceInfo, sourceID)
		if okInfo and info and info.itemID and (not info.categoryID or info.categoryID == items.activeCategory) then
			local name = info.name or C_Item.GetItemNameByID(info.itemID)
			if not name then
				RequestItem(info.itemID)
			elseif not IsDevItemName(name) and not seen[name] then
				seen[name] = true
				info.name = name
				info.quality = info.quality or C_Item.GetItemQualityByID(info.itemID)
				-- The game says the class can't use it because the weapon skill
				-- isn't learned yet; the class can learn it, so drop the error.
				info.useError, info.useErrorType = nil, nil
				sources[#sources + 1] = info
			end
		end
	end
	table.sort(sources, function(a, b)
		if (a.isCollected or false) ~= (b.isCollected or false) then return a.isCollected or false end
		return a.name < b.name
	end)
	return sources
end

local function InstallHidden(items)
	local origTooltip = items.SetAppearanceTooltip
	items.SetAppearanceTooltip = function(self, frame, ...)
		local info = frame and frame.visualInfo
		if info and not info.fabItemID and IsUnlearnedWeaponCategory(self.activeCategory) then
			GameTooltip:SetOwner(frame, "ANCHOR_RIGHT")
			self.tooltipModel = frame
			self.tooltipVisualID = info.visualID
			self:RefreshAppearanceTooltip()
			return
		end
		if info and info.fabItemID then
			-- Hidden look: Blizzard's appearance tooltip, with the list built
			-- below (RefreshAppearanceTooltip).
			GameTooltip:SetOwner(frame, "ANCHOR_RIGHT")
			self.tooltipModel = frame
			self.tooltipVisualID = info.visualID
			self:RefreshAppearanceTooltip()
			return
		end
		return origTooltip(self, frame, ...)
	end

	local origDressUp = items.DressUpVisual
	items.DressUpVisual = function(self, visualInfo, ...)
		-- Because this addon changes the grid, ctrl-click runs as addon code, and
		-- the game blocks addon code from opening the dressing room in combat
		-- ("Interface action failed"). Say so instead of triggering the error.
		if InCombatLockdown() then
			-- What's blocked is opening the window. If it's already open, the
			-- appearance can go straight onto its model.
			local scene = DressUpFrame and DressUpFrame:IsShown() and DressUpFrame.ModelScene
			local actor = scene and scene.GetPlayerActor and scene:GetPlayerActor()
			if actor and visualInfo then
				local tryItem = visualInfo.fabItemID
					or (IsUnlearnedWeaponCategory(self.activeCategory) and AnyItemForVisual(visualInfo.visualID))
				local tryOn = tryItem and ItemLink(tryItem)
					or self:GetAnAppearanceSourceFromVisual(visualInfo.visualID)
				if tryOn and pcall(actor.TryOn, actor, tryOn) then return end
			end
			UIErrorsFrame:AddMessage("Can't open dressing room in combat.", 1, 0.1, 0.1)
			return
		end
		local itemID = visualInfo and (visualInfo.fabItemID
			or (IsUnlearnedWeaponCategory(self.activeCategory) and AnyItemForVisual(visualInfo.visualID)))
		if itemID then
			DressUpItemLink(ItemLink(itemID))
			return
		end
		return origDressUp(self, visualInfo, ...)
	end

	for _, model in ipairs(items.Models) do
		model:HookScript("OnMouseDown", function(m)
			local info = m.visualInfo
			if info and IsModifiedClick("CHATLINK") then
				-- (Unlearned weapon types link through GetAppearanceLink below.)
				local itemID = info.fabItemID
				if itemID then HandleModifiedItemClick(ItemLink(itemID)) end
			end
		end)
	end

	-- Right-click "View on Wowhead", for uncollected looks only (collected
	-- ones keep Blizzard's own menu as it is). The item is the one the tooltip
	-- shows (Tab cycles it).
	local function IsIllusionSlot()
		local loc = items.GetTransmogLocation and items:GetTransmogLocation() or items.transmogLocation
		return loc and loc.IsIllusion and loc:IsIllusion()
	end
	-- The item the tooltip shows right now: the list it was built from
	-- (fabWowheadSources, set in RefreshAppearanceTooltip below) at the index
	-- Tab has moved to. The index is saved after each tooltip refresh, since
	-- the tooltip (and the game's index with it) may be gone by the time the
	-- menu is built.
	local function TooltipItemFor(model)
		local sources = items.fabWowheadSources
		if not (sources and #sources > 0 and items.fabWowheadModel == model) then return nil end
		local info = model.visualInfo
		if not (info and items.fabWowheadVisualID == info.visualID) then return nil end
		local idx = math.max(1, math.min(items.fabWowheadIndex or 1, #sources))
		local src = sources[idx]
		local itemID = src and src.itemID
		if not itemID and src and src.sourceID then
			local ok, si = pcall(C_TransmogCollection.GetSourceInfo, src.sourceID)
			itemID = ok and si and si.itemID
		end
		return itemID
	end
	local function WowheadItemFor(model)
		local info = model.visualInfo
		if not info or info.isHideVisual then return nil end
		local shown = TooltipItemFor(model)
		if shown then return shown end
		if info.fabItemID then return info.fabItemID end
		local ok, link = pcall(model.GetAppearanceLink, model)
		local itemID = ok and link and tonumber(link:match("item:(%d+)"))
		return itemID or AnyItemForVisual(info.visualID)
	end
	local function AddWowheadButton(rootDescription, model)
		local itemID = WowheadItemFor(model)
		if not itemID then return end
		rootDescription:CreateButton(ns.WOWHEAD_MENU_TEXT, function() ns.ShowWowheadItem(itemID) end)
	end
	for _, model in ipairs(items.Models) do
		model:HookScript("OnMouseUp", function(m, button)
			if button ~= "RightButton" or not MenuUtil then return end
			local info = m.visualInfo
			if not info or info.isHideVisual or info.isCollected or IsIllusionSlot() then return end
			if not WowheadItemFor(m) then return end
			MenuUtil.CreateContextMenu(m, function(_, rootDescription)
				rootDescription:SetTag("MENU_FAB_APPEARANCE")
				AddWowheadButton(rootDescription, m)
			end)
		end)
	end

	hooksecurefunc(items, "UpdateItems", DrawHiddenModels)

	-- On unlearned weapon types the game has no source list for an
	-- appearance, and Blizzard's lookups report "No appearance sources found"
	-- errors. Answer those lookups ourselves there.
	local function FirstSourceFor(visualID)
		local ok, all = pcall(C_TransmogCollection.GetAllAppearanceSources, visualID)
		return ok and all and all[1]
	end
	local origGetSource = items.GetAnAppearanceSourceFromVisual
	items.GetAnAppearanceSourceFromVisual = function(self, visualID, ...)
		local loc = self.transmogLocation
		local okS, sources = true, nil
		if loc and loc.GetData then
			okS, sources = pcall(C_TransmogCollection.GetAppearanceSources, visualID, self.activeCategory, loc:GetData())
		end
		if IsUnlearnedWeaponCategory(self.activeCategory) or (okS and sources == nil) then
			return FirstSourceFor(visualID) or Constants.Transmog.NoTransmogID
		end
		return origGetSource(self, visualID, ...)
	end
	-- True when the game has no class source list for this appearance (the
	-- case Blizzard reports as an error): unlearned weapon types, and looks the
	-- game hides that the addon added.
	local function NoClassSources(visualInfo)
		if not visualInfo then return false end
		if visualInfo.fabItemID or IsUnlearnedWeaponCategory(items.activeCategory) then return true end
		local loc = items.transmogLocation
		if not (loc and loc.IsAppearance and loc:IsAppearance()) then return false end
		local ok, sources = pcall(C_TransmogCollection.GetValidAppearanceSourcesForClass, visualInfo.visualID,
			C_TransmogCollection.GetClassFilter(), items.activeCategory, loc:GetData())
		return ok and sources == nil
	end
	for _, model in ipairs(items.Models) do
		model.UpdateContentTracking = function(m)
			if m.ClearTrackables then m:ClearTrackables() end
			if m.UpdateTrackingCheckmark then m:UpdateTrackingCheckmark() end
		end
		model.GetAppearanceLink = function(m, ...)
			local info = m.visualInfo
			if info and info.fabItemID then return nil end -- linked by the OnMouseDown hook
			if info and NoClassSources(info) then
				local itemID = AnyItemForVisual(info.visualID)
				return itemID and ItemLink(itemID)
			end
			return WardrobeItemModelMixin.GetAppearanceLink(m, ...)
		end
		model.GetSourceInfoForTracking = function() return nil end
		if model.ToggleTracked or (WardrobeItemModelMixin and WardrobeItemModelMixin.ToggleTracked) then
			model.ToggleTracked = function() end
		end
	end

	-- Keep movement keys working while the cursor is on an appearance.
	-- Blizzard's key handler passes keys on by its return value, but once this
	-- addon's tooltip code has run, the game ignores that return value and the
	-- collection window swallows every key (WASD included). Setting the frame
	-- to pass keys on directly avoids that; only the tooltip cycle key (Tab,
	-- over an appearance with several items) is kept by the window.
	local collection = items:GetParent()
	local function SetPropagate(on)
		if not InCombatLockdown() then collection:SetPropagateKeyboardInput(on) end
	end
	SetPropagate(true)
	collection:HookScript("OnShow", function() SetPropagate(true) end)
	collection:HookScript("OnKeyDown", function(frame, key)
		if frame.tooltipCycle and key == WARDROBE_CYCLE_KEY then
			SetPropagate(false)
			C_Timer.After(0, function() SetPropagate(true) end)
		else
			SetPropagate(true)
		end
	end)
	local combatWatcher = CreateFrame("Frame")
	combatWatcher:RegisterEvent("PLAYER_REGEN_DISABLED")
	combatWatcher:SetScript("OnEvent", function() collection:SetPropagateKeyboardInput(true) end)

	-- Add the armor type to Blizzard's appearance tooltip (hidden items use the
	-- item's own tooltip, which already shows it).
	-- A split entry only lists the items of its own armor type.
	-- Source rows for the hidden items that share a look, so the tooltip lists
	-- them together with the items the game lists (for example Sanguine
	-- Handwraps next to Gloves of Kapelan).
	local function HiddenAltSources(self, visualID, armorKey, have)
		local out = {}
		local list = self.activeCategory and hiddenByCategory[self.activeCategory]
		local hidden = list and list[visualID]
		if not hidden then return out end
		for _, alt in ipairs(hidden.alts or { hidden }) do
			if not have[alt.sourceID] then
				local okInfo, src = pcall(C_TransmogCollection.GetSourceInfo, alt.sourceID)
				local name = okInfo and src and (src.name or C_Item.GetItemNameByID(alt.itemID))
				if not name then
					RequestItem(alt.itemID)
				elseif not src.isCollected and not IsDevItemName(name) and not have[name]
					and (not armorKey or GetItemArmorKey(alt.itemID) == armorKey) then
					src.name = name
					src.itemID = src.itemID or alt.itemID
					src.quality = src.quality or C_Item.GetItemQualityByID(alt.itemID)
					have[alt.sourceID], have[name] = true, true
					out[#out + 1] = src
				end
			end
		end
		return out
	end

	local origRefresh = items.RefreshAppearanceTooltip
	items.RefreshAppearanceTooltip = function(self, ...)
		self.fabTooltipSources = nil
		self.fabWowheadSources = nil
		local model = self.tooltipModel
		local info = model and model.visualInfo
		local loc = self.transmogLocation
		if not (info and self.tooltipVisualID == info.visualID and loc and loc:IsAppearance()) then
			return origRefresh(self, ...)
		end
		local visualID = info.visualID

		if not info.fabItemID and NoClassSources(info) then
			local sources = BuildUnlearnedSources(self, visualID)
			local shown = #sources > 0
				and pcall(self:GetParent().SetAppearanceTooltip, self:GetParent(), self, sources, sources[1].sourceID, nil)
			if shown then
				self.fabWowheadSources, self.fabWowheadModel, self.fabWowheadVisualID = sources, model, visualID
			end
			if not shown then
				local itemID = AnyItemForVisual(visualID)
				if itemID then
					GameTooltip:SetItemByID(itemID)
					GameTooltip:Show()
				end
			end
			return
		end

		-- The items the game lists for this look (only one armor type's for a
		-- split entry), then the hidden ones.
		local sources, have = {}, {}
		-- The armor type this entry stands for: its split type, its hidden
		-- item's type, or the one type the game lists for it in an armor slot.
		local armorKey = info.fabArmorKey or (info.fabItemID and GetItemArmorKey(info.fabItemID)) or nil
		if not armorKey and IsArmorSlotActive(self) then
			local listed = GetListedArmorTypes(self, visualID)
			local only = listed and next(listed)
			if only and not next(listed, only) then armorKey = only end
		end
		-- Raw API, not Blizzard's helper: the helper reports an error when the
		-- game has no list (as for most hidden looks).
		local ok, all = pcall(C_TransmogCollection.GetValidAppearanceSourcesForClass, visualID,
			C_TransmogCollection.GetClassFilter(), self.activeCategory, self.transmogLocation:GetData())
		if ok and all then
			all = CollectionWardrobeUtil.SortSources(all)
			for _, source in ipairs(all) do
				if not armorKey or (source.itemID and GetItemArmorKey(source.itemID) == armorKey) then
					sources[#sources + 1] = source
					have[source.sourceID] = true
					if source.name then have[source.name] = true end
				end
			end
		end
		local alts = HiddenAltSources(self, visualID, armorKey, have)
		for _, src in ipairs(alts) do sources[#sources + 1] = src end

		if #sources > 0 then
			local primary = info.fabSourceID
			if not primary then
				local chosen = self:GetChosenVisualSource(visualID)
				primary = (chosen and chosen ~= Constants.Transmog.NoTransmogID) and chosen or sources[1].sourceID
			end
			local warning = (not info.fabItemID) and CollectionWardrobeUtil.GetBestVisibilityWarning(model, self.transmogLocation, sources) or nil
			-- An empty model reads as "not visible in Dracthyr form"; that warning
			-- only makes sense for Dracthyr characters.
			if warning and warning == TRANSMOG_DRACTHYR_APPEARANCE_INVISIBLE and select(2, UnitRace("player")) ~= "Dracthyr" then
				warning = nil
			end
			self.fabTooltipSources = sources
			if pcall(self:GetParent().SetAppearanceTooltip, self:GetParent(), self, sources, primary, warning) then
				self.fabWowheadSources, self.fabWowheadModel, self.fabWowheadVisualID = sources, model, visualID
				return
			end
			self.fabTooltipSources = nil
		end
		if info.fabItemID then
			GameTooltip:SetItemByID(info.fabItemID)
			GameTooltip:Show()
			return
		end
		return origRefresh(self, ...)
	end

	local function IsTrackingLine(text)
		if type(text) ~= "string" or text == "" then return false end
		local clean = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|A.-|a", ""):gsub("|T.-|t", "")
		if (CONTENT_TRACKING_TOOLTIP_PROMPT and clean:find(CONTENT_TRACKING_TOOLTIP_PROMPT, 1, true))
			or (CONTENT_TRACKING_TRACK_TOOLTIP_PROMPT and clean:find(CONTENT_TRACKING_TRACK_TOOLTIP_PROMPT, 1, true))
			or (CONTENT_TRACKING_UNTRACK_TOOLTIP_PROMPT and clean:find(CONTENT_TRACKING_UNTRACK_TOOLTIP_PROMPT, 1, true))
			or (CONTENT_TRACKING_UNABLE_TO_TRACK_TOOLTIP and clean:find(CONTENT_TRACKING_UNABLE_TO_TRACK_TOOLTIP, 1, true))
			or (CONTENT_TRACKING_UNTRACKABLE_TOOLTIP_PROMPT and clean:find(CONTENT_TRACKING_UNTRACKABLE_TOOLTIP_PROMPT, 1, true))
			or (CONTENT_TRACKING_DISABLED_TOOLTIP and clean:find(CONTENT_TRACKING_DISABLED_TOOLTIP, 1, true)) then
			return true
		end
		local lower = clean:lower()
		return lower:find("to track", 1, true) ~= nil
			or lower:find("to untrack", 1, true) ~= nil
			or lower:find("cannot be tracked", 1, true) ~= nil
			or lower:find("can't be tracked", 1, true) ~= nil
			or lower:find("tracking unavailable", 1, true) ~= nil
			or lower:find("tracking currently unavailable", 1, true) ~= nil
			or lower:find("tracking is currently unavailable", 1, true) ~= nil
			or lower:find("not trackable", 1, true) ~= nil
	end

	local function StripTrackingLines(tooltip)
		local name = tooltip:GetName()
		local n = tooltip:NumLines()
		if not name or not n or n == 0 then return false end
		local lines, removed = {}, false
		for i = 1, n do
			local left, right = _G[name .. "TextLeft" .. i], _G[name .. "TextRight" .. i]
			local lt = left and left:GetText() or " "
			local rt = right and right:IsShown() and right:GetText()
			if IsTrackingLine(lt) or IsTrackingLine(rt) then
				removed = true
			else
				local l = { lt = lt, rt = rt }
				if left then l.lr, l.lg, l.lb = left:GetTextColor() end
				if rt and right then l.rr, l.rg, l.rb = right:GetTextColor() end
				lines[#lines + 1] = l
			end
		end
		if not removed then return false end
		while #lines > 1 and (lines[#lines].lt == " " or lines[#lines].lt == "") and not lines[#lines].rt do
			lines[#lines] = nil
		end
		tooltip:ClearLines()
		for i, l in ipairs(lines) do
			if l.rt then
				tooltip:AddDoubleLine(l.lt, l.rt, l.lr, l.lg, l.lb, l.rr, l.rg, l.rb)
			else
				tooltip:AddLine(l.lt, l.lr, l.lg, l.lb, i > 1)
			end
		end
		return true
	end

	if collection.SetAppearanceTooltip then
		hooksecurefunc(collection, "SetAppearanceTooltip", function()
			if StripTrackingLines(GameTooltip) then GameTooltip:Show() end
		end)
	end

	hooksecurefunc(items, "RefreshAppearanceTooltip", function(self)
		if self.fabWowheadSources then
			self.fabWowheadIndex = WardrobeCollectionFrame and WardrobeCollectionFrame.tooltipSourceIndex or 1
		end
	end)

	hooksecurefunc(items, "RefreshAppearanceTooltip", function(self)
		local model = self.tooltipModel
		if not (model and self.tooltipVisualID and GameTooltip:IsOwned(model)) then return end
		local changed = StripTrackingLines(GameTooltip)
		if IsArmorSlotActive(self) then
			local sources = self.fabTooltipSources
			if sources or not (model.visualInfo and model.visualInfo.fabItemID) then
				if not sources then
					local ok, all = pcall(CollectionWardrobeUtil.GetSortedAppearanceSourcesForClass, self.tooltipVisualID,
						C_TransmogCollection.GetClassFilter(), self.activeCategory, self.transmogLocation)
					sources = ok and all or nil
				end
				if sources and #sources > 0 then
					if AddArmorTypesToTooltip(GameTooltip, sources, true) then changed = true end
					local idx = WardrobeCollectionFrame and WardrobeCollectionFrame.tooltipSourceIndex or 1
					idx = math.max(1, math.min(idx, #sources))
					if AddCollectedSource(GameTooltip, sources[idx], true) then changed = true end
				end
			end
		end
		if changed then GameTooltip:Show() end
	end)
	StartScan()
end

-- Falls back to "all" when the selected type doesn't fit the viewed class.
local function ValidateArmorType()
	if not IsArmorTypeAllowed(db.armorType) then
		db.armorType = "all"
		return true
	end
	return false
end

local function CreateArmorFilters(description)
	local function IsSelected(key) return db.armorType == key end
	description:CreateRadio("All Armor Types", IsSelected, SetArmorType, "all")
	for _, t in ipairs(ARMOR_TYPES) do
		if IsArmorTypeAllowed(t.key) then
			description:CreateRadio(t.label(), IsSelected, SetArmorType, t.key)
		end
	end
end

-- Retail ("Standard") version of the Appearances filter menu.
local function SetupMenu(self, dropdown, rootDescription, CreateSourceFilters)
	rootDescription:SetTag("MENU_WARDROBE_FILTER")
	ApplyFilters()

	rootDescription:CreateCheckbox(COLLECTED,
		function() return db.showCollected end,
		function() SetFilter("showCollected", not db.showCollected) end)

	rootDescription:CreateCheckbox(NOT_COLLECTED,
		function() return db.showUncollected end,
		function() SetFilter("showUncollected", not db.showUncollected) end)

	rootDescription:CreateDivider()
	CreateSourceFilters(rootDescription:CreateButton(SOURCES or "Sources"))
end

-- Armor type dropdown, in the spot Blizzard uses for the weapon type dropdown.

local function ArmorSummary()
	return ArmorTypeLabel(db.armorType)
end
local function UpdateArmorDropdown()
	local frame = WardrobeCollectionFrame
	if not armorDropdown or not frame then return end
	local items = frame.ItemsCollectionFrame
	-- Same spot as Blizzard's weapon type dropdown, which only shows on weapon
	-- slots, so this one only shows on armor slots.
	armorDropdown:SetShown(items and items:IsShown() and IsArmorSlotActive(items) and true or false)
	if ValidateArmorType() then Refresh() end
	armorDropdown:GenerateMenu()
end

local function CreateArmorDropdown(items)
	local dd = CreateFrame("DropdownButton", nil, items, "WowStyle1DropdownTemplate")
	dd:SetWidth(140)
	dd:SetPoint("TOPRIGHT", items, "TOPRIGHT", -25, -58)
	dd:SetSelectionText(function() return ArmorSummary() end)
	dd:SetupMenu(function(_, rootDescription)
		rootDescription:SetTag("MENU_FOREVER_APPEARANCE_BROWSER_ARMOR")
		CreateArmorFilters(rootDescription)
	end)
	dd:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetText(ARMOR or "Armor")
		GameTooltip:Show()
	end)
	dd:SetScript("OnLeave", GameTooltip_Hide)
	return dd
end

local function ShowProgressBar(self, category)
	local show = db.showProgressBar
	if show and TransmogUtil and TransmogUtil.IsCategoryLegionArtifact and category then
		show = not TransmogUtil.IsCategoryLegionArtifact(category)
	end
	WardrobeCollectionFrame.progressBar:SetShown(show)
end

-- Weapon types ------------------------------------------------------------
-- The game only lists weapon types the character has learned, but it still
-- has appearances for the rest. List every type the viewed class can use.
local WEAPON_CATEGORIES = { -- categoryID -> item class/subclass for the name, and slot
	[12] = { 2, 19, ranged = true },          -- wands
	[13] = { 2, 0, mh = true, oneHand = true }, -- one-handed axes
	[14] = { 2, 7, mh = true, oneHand = true }, -- one-handed swords
	[15] = { 2, 4, mh = true, oneHand = true }, -- one-handed maces
	[16] = { 2, 15, mh = true, oneHand = true }, -- daggers
	[17] = { 2, 13, mh = true, oneHand = true }, -- fist weapons
	[18] = { 4, 6, oh = true },               -- shields
	[19] = { nil, nil, oh = true },           -- held in off-hand
	[20] = { 2, 1, mh = true },               -- two-handed axes
	[21] = { 2, 8, mh = true },               -- two-handed swords
	[22] = { 2, 5, mh = true },               -- two-handed maces
	[23] = { 2, 10, mh = true },              -- staves
	[24] = { 2, 6, mh = true },               -- polearms
	[25] = { 2, 2, ranged = true },           -- bows
	[26] = { 2, 3, ranged = true },           -- guns
	[27] = { 2, 18, ranged = true },          -- crossbows
	[28] = { 2, 9, mh = true, oh = true },    -- warglaives
}
-- Weapon skills per class in WoW Forever (warcrafttavern.com weapon trainer
-- guide, Nov 2026); shields and off-hand items added for the classes that use them.
local CLASS_WEAPONS = {
	WARRIOR     = { 13, 14, 15, 16, 17, 18, 20, 21, 22, 23, 24, 25, 26, 27, dual = true },
	PALADIN     = { 13, 14, 15, 18, 19, 20, 21, 22, 24 },
	DEATHKNIGHT = { 13, 14, 15, 20, 21, 22, 24, dual = true },
	HUNTER      = { 13, 14, 16, 17, 20, 21, 23, 24, 25, 26, 27, dual = true },
	SHAMAN      = { 13, 15, 16, 17, 18, 19, 20, 22, 23 },
	EVOKER      = { 13, 14, 15, 16, 17, 19, 20, 21, 22, 23 },
	ROGUE       = { 13, 14, 15, 16, 17, 25, 26, 27, dual = true },
	DRUID       = { 15, 16, 17, 19, 22, 23, 24 },
	MONK        = { 13, 14, 15, 17, 19, 23, 24, dual = true },
	DEMONHUNTER = { 13, 14, 16, 17, 28, dual = true },
	MAGE        = { 12, 14, 16, 19, 23 },
	PRIEST      = { 12, 15, 16, 19, 23 },
	WARLOCK     = { 12, 14, 16, 19, 23 },
}

local function WeaponCategoryName(categoryID)
	local name = C_TransmogCollection.GetCategoryInfo(categoryID)
	if name then return name end
	local def = WEAPON_CATEGORIES[categoryID]
	if def and def[1] then
		local subName = C_Item.GetItemSubClassInfo(def[1], def[2])
		if subName then return subName end
	end
	if categoryID == 19 then return INVTYPE_HOLDABLE or "Held In Off-hand" end
end

local function ClassCanUseWeaponCategory(categoryID, location)
	local def = WEAPON_CATEGORIES[categoryID]
	local list = CLASS_WEAPONS[GetViewedClassFile()]
	if not (def and list) then return false end
	local listed = false
	for _, id in ipairs(list) do if id == categoryID then listed = true break end end
	if not listed then return false end
	if location:IsMainHand() then return def.mh or false end
	if location:IsOffHand() then return def.oh or (def.oneHand and list.dual) or false end
	if location.IsRangedSlot and location:IsRangedSlot() then return def.ranged or false end
	return false
end

-- Instance replacement for WardrobeItemsCollectionMixin:IsValidWeaponCategoryForSlot.
local function IsValidWeaponCategoryForSlot(self, categoryID)
	-- The weapon menu can be rebuilt when the window opens, before a slot is
	-- set; Blizzard's check would then fail on the missing slot.
	if not self.transmogLocation then return false end
	-- Forever's off-hand rules differ from Retail's (e.g. Shamans cannot dual-wield),
	-- so use our class table directly for the off-hand slot.
	if self.transmogLocation:IsOffHand() then
		return ClassCanUseWeaponCategory(categoryID, self.transmogLocation)
	end
	if WardrobeItemsCollectionMixin.IsValidWeaponCategoryForSlot(self, categoryID) then return true end
	return ClassCanUseWeaponCategory(categoryID, self.transmogLocation)
end

-- Instance replacement for WardrobeItemsCollectionMixin:UpdateWeaponDropdown,
-- the same menu with the unlearned types added.
local function UpdateWeaponDropdown(self)
	if not self.transmogLocation then return end
	local activeCategory = self:GetActiveCategory()
	local isWeaponCategory = false
	if self.transmogLocation:IsAppearance() and activeCategory then
		local _, isWeapon = C_TransmogCollection.GetCategoryInfo(activeCategory)
		isWeaponCategory = isWeapon or WEAPON_CATEGORIES[activeCategory] ~= nil
	end
	self.WeaponDropdown:SetShown(isWeaponCategory)
	if not isWeaponCategory then return end

	local first = FIRST_TRANSMOG_COLLECTION_WEAPON_TYPE or 12
	local last = LAST_TRANSMOG_COLLECTION_WEAPON_TYPE or 29
	if not self:IsValidWeaponCategoryForSlot(activeCategory) then
		for categoryID = first, last do
			if self:IsValidWeaponCategoryForSlot(categoryID) then
				self:SetActiveCategory(categoryID)
				return
			end
		end
	end

	local function IsSelected(categoryID) return categoryID == self:GetActiveCategory() end
	local function SetSelected(categoryID)
		if self:GetActiveCategory() ~= categoryID then self:SetActiveCategory(categoryID) end
	end
	self.WeaponDropdown:SetupMenu(function(_, rootDescription)
		rootDescription:SetTag("MENU_WARDROBE_WEAPONS_FILTER")
		for categoryID = first, last do
			if self:IsValidWeaponCategoryForSlot(categoryID) then
				local name = WeaponCategoryName(categoryID)
				if name then rootDescription:CreateRadio(name, IsSelected, SetSelected, categoryID) end
			end
		end
		self.WeaponDropdown:SetEnabled(rootDescription:HasElements())
	end)
end

-- Forever's own defaults hide uncollected appearances, so with this addon the
-- game always reported non-default filters and the filter button kept its
-- reset "x". Judge defaults by this addon's settings instead.
local function IsUsingOurDefaults()
	if not (db.showCollected and db.showUncollected) then return false end
	for i = 1, C_TransmogCollection.GetNumTransmogSources() do
		local valid = not C_TransmogCollection.IsValidTransmogSource or C_TransmogCollection.IsValidTransmogSource(i)
		if valid and not C_TransmogCollection.IsSourceTypeFilterChecked(i) then
			return false
		end
	end
	return true
end
local function ResetOurFilters()
	C_TransmogCollection.SetAllSourceTypeFilters(true)
	db.showCollected, db.showUncollected = true, true
	ApplyFilters()
	Refresh()
end

-- Blizzard only redraws the grid after a slot change when the game reports
-- that the search for the new slot finished (TRANSMOG_SEARCH_UPDATED with that
-- slot's category). In Forever that report doesn't always arrive the first
-- time a search runs for a slot, which left the grid empty until the search
-- text changed. Watch the search ourselves and redraw once it's done.
local function InstallSearchRefresh(frame, items)
	local watcher = CreateFrame("Frame")
	watcher:Hide()
	local waited, category = 0, nil
	watcher:SetScript("OnUpdate", function(self, elapsed)
		waited = waited + elapsed
		if waited > 15 or items.activeCategory ~= category or not items:IsVisible() then
			self:Hide()
			return
		end
		if waited < 0.1 then return end -- give the search a moment to start
		if not C_TransmogCollection.IsSearchInProgress(frame:GetSearchType()) then
			self:Hide()
			Refresh()
			if items.resetPageOnSearchUpdated then
				items.resetPageOnSearchUpdated = nil
				items:ResetPage()
			end
		end
	end)
	hooksecurefunc(frame, "SwitchSearchCategory", function(self)
		if self.activeFrame ~= items then return end
		local text = self.SearchBox and self.SearchBox:GetText()
		if not text or text == "" then return end
		category = items.activeCategory
		waited = 0
		watcher:Show()
	end)
end

local function Install()
	local frame = WardrobeCollectionFrame
	if not frame or frame.ForeverAppearanceBrowserInstalled then return end
	frame.ForeverAppearanceBrowserInstalled = true

	-- The menu generator calls self:InitItemsFilterButtonSetupMenu(...), so an
	-- instance-level replacement wins over Blizzard's Camelot override.
	frame.InitItemsFilterButtonSetupMenu = SetupMenu
	if frame.InitItemsFilterButton then
		hooksecurefunc(frame, "InitItemsFilterButton", function(self)
			local button = self.FilterButton
			if not (button and button.SetIsDefaultCallback and button.SetDefaultCallback) then return end
			button:SetIsDefaultCallback(IsUsingOurDefaults)
			button:SetDefaultCallback(ResetOurFilters)
			if button.ValidateResetState then button:ValidateResetState() end
		end)
	end
	local items = frame.ItemsCollectionFrame
	if items then
		items.SetProgressBarVisibility = ShowProgressBar
		items.FilterVisuals = FilterVisuals
		items.UpdateProgressBar = UpdateProgressBar
		items.IsValidWeaponCategoryForSlot = IsValidWeaponCategoryForSlot
		items.UpdateWeaponDropdown = UpdateWeaponDropdown
		InstallHidden(items)
	end

	if items then
		armorDropdown = CreateArmorDropdown(items)
		hooksecurefunc(frame, "SetTab", UpdateArmorDropdown)
		hooksecurefunc(items, "SetActiveSlot", UpdateArmorDropdown)
		InstallSearchRefresh(frame, items)
		-- Switching class in Blizzard's class dropdown changes which types and weapons fit.
		if C_TransmogCollection.SetClassFilter then
			hooksecurefunc(C_TransmogCollection, "SetClassFilter", function()
				if items:IsShown() and items.transmogLocation then items:UpdateWeaponDropdown() end
				UpdateArmorDropdown()
			end)
		end
		items:HookScript("OnShow", UpdateArmorDropdown)
		UpdateArmorDropdown()
	end

	-- Rebuild the filter menu if the Appearances tab is already set up.
	if frame.selectedCollectionTab == WARDROBE_TAB_ITEMS and frame.InitItemsFilterButton then
		frame:InitItemsFilterButton()
	end

	-- Blizzard's "reset filters" button can restore Camelot defaults; reapply ours.
	if C_TransmogCollection.SetDefaultFilters then
		hooksecurefunc(C_TransmogCollection, "SetDefaultFilters", function()
			db.showCollected, db.showUncollected = true, true
			ApplyFilters()
		end)
	end

	ApplyFilters()
	Refresh()
end

-- Item tooltips ---------------------------------------------------------------
-- The game only sometimes adds "You haven't collected this appearance" to item
-- tooltips in Forever. Add it whenever the item's look isn't collected yet.
local UNKNOWN_TEXT = TRANSMOGRIFY_TOOLTIP_APPEARANCE_UNKNOWN or "You haven't collected this appearance"
local function AppearanceCollected(appearanceID)
	local ok, sources = pcall(C_TransmogCollection.GetAllAppearanceSources, appearanceID)
	if not (ok and sources) then return false end
	for _, sourceID in ipairs(sources) do
		local okInfo, info = pcall(C_TransmogCollection.GetSourceInfo, sourceID)
		if okInfo and info and info.isCollected then return true end
	end
	return false
end
local function AddUncollectedLine(tooltip, data)
	if not (tooltip and tooltip.AddLine and tooltip.NumLines) or (tooltip.IsForbidden and tooltip:IsForbidden()) then return end
	local _, link = tooltip:GetItem()
	local item = link or (data and data.id)
	if not item then return end
	local ok, appearanceID, sourceID = pcall(C_TransmogCollection.GetItemInfo, item)
	if not (ok and appearanceID and sourceID) then return end
	local okInfo, info = pcall(C_TransmogCollection.GetSourceInfo, sourceID)
	if not (okInfo and info) or info.isCollected or info.isHideVisual then return end
	-- One call for the whole look. Walking every item with this look (the
	-- fallback) makes the game load their data, and each load rebuilds open
	-- tooltips; a loot roll tooltip can vanish on such a rebuild.
	local okA, appInfo = false, nil
	if C_TransmogCollection.GetAppearanceInfoBySource then
		okA, appInfo = pcall(C_TransmogCollection.GetAppearanceInfoBySource, sourceID)
	end
	if okA and appInfo then
		if appInfo.appearanceIsCollected then return end
	elseif AppearanceCollected(appearanceID) then
		return
	end
	local name = tooltip:GetName()
	for i = 1, tooltip:NumLines() do
		local line = name and _G[name .. "TextLeft" .. i]
		if line and line:GetText() == UNKNOWN_TEXT then return end -- the game added it already
	end
	tooltip:AddLine(UNKNOWN_TEXT, 0.53, 0.67, 1)
end
if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum.TooltipDataType then
	TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, data)
		pcall(AddUncollectedLine, tooltip, data)
	end)
end

-- Chat message for new appearances --------------------------------------------
-- The game only sometimes prints "<item> has been added to your appearance
-- collection." in Forever. Print it ourselves every time, and hide the game's
-- own copy so it never shows twice.
local LEARN_FORMAT = ERR_LEARN_TRANSMOG_S or "%s has been added to your appearance collection."
local LEARN_PATTERN = "^" .. LEARN_FORMAT:gsub("([%(%)%.%+%-%*%?%[%]%^%$])", "%%%1"):gsub("%%s", ".+") .. "$"
if ChatFrame_AddMessageEventFilter then
	ChatFrame_AddMessageEventFilter("CHAT_MSG_SYSTEM", function(_, _, text)
		if type(text) == "string" and text:find(LEARN_PATTERN) then return true end
	end)
end
local learnWatcher = CreateFrame("Frame")
learnWatcher:RegisterEvent("TRANSMOG_COLLECTION_SOURCE_ADDED")
learnWatcher:SetScript("OnEvent", function(_, _, sourceID)
	local ok, info = pcall(C_TransmogCollection.GetSourceInfo, sourceID)
	local itemID = ok and info and (info.itemID or C_TransmogCollection.GetSourceItemID(sourceID))
	if not itemID then return end
	local function Announce()
		local _, link = C_Item.GetItemInfo(itemID)
		link = link or (info.name and ("[" .. info.name .. "]"))
		if not link then return false end
		local color = ChatTypeInfo and ChatTypeInfo.SYSTEM or { r = 1, g = 1, b = 0 }
		DEFAULT_CHAT_FRAME:AddMessage(LEARN_FORMAT:format(link), color.r, color.g, color.b)
		return true
	end
	if not Announce() then
		C_Item.RequestLoadItemDataByID(itemID)
		C_Timer.After(1, Announce)
	end
end)

-- Shared with Sets.lua.
ns.IsDevItemName = IsDevItemName
ns.AppearanceCollected = AppearanceCollected
ns.ARMOR_TYPES = ARMOR_TYPES
ns.IsArmorTypeAllowed = function(key) return IsArmorTypeAllowed(key) end
-- Same check for a given class (the Sets tab has its own class filter).
ns.ClassCanWear = function(classFile, key)
	if key == "all" or key == "cosmetic" then return true end
	local allowed = classFile and CLASS_ARMOR[classFile]
	if not allowed then return true end
	return allowed[key] or false
end
ns.GetDB = function() return db end
ns.AddCollectedSource = function(tooltip, src, skipShow) return AddCollectedSource(tooltip, src, skipShow) end
ns.AddArmorTypesToTooltip = function(tooltip, sources, skipShow) return AddArmorTypesToTooltip(tooltip, sources, skipShow) end
ns.CreateSpinner = CreateSpinner
ns.SetSpinnerActive = SetSpinnerActive

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_LOGOUT")
f:SetScript("OnEvent", function(_, event, name)
	if event == "ADDON_LOADED" and name == ADDON then
		ForeverAppearanceBrowserDB = ForeverAppearanceBrowserDB or {}
		db = ForeverAppearanceBrowserDB
		for k, v in pairs(DEFAULTS) do
			if db[k] == nil then db[k] = v end
		end
		db.armor = nil -- 1.1/1.2 multi-select setting, replaced by armorType
		db.showHidden = nil -- 1.6.x option; hidden appearances now always show
		local valid = false
		for _, t in ipairs(ARMOR_TYPES) do
			if t.key == db.armorType then valid = true end
		end
		if not valid then db.armorType = "all" end
		LoadHiddenCache()
		if C_AddOns.IsAddOnLoaded("Blizzard_Collections") then Install() end
	elseif event == "ADDON_LOADED" and name == "Blizzard_Collections" then
		if db then Install() end
	elseif event == "PLAYER_LOGIN" then
		ApplyFilters()
	elseif event == "PLAYER_LOGOUT" then
		SaveHiddenCache()

	end
end)

local function PrintStatus()
	local P = "|cff66ccffForever Appearance Browser|r: "
	print(P .. ("scan %s, at appearance %d of %d, %d candidates found, %d errors"):format(
		scanDone and "done" or (scanFrame:GetScript("OnUpdate") and "running" or "not started"),
		scanNextID - 1, SCAN_MAX_ID, scanFound, scanErrors))
	print(P .. ("appearances found: %d, item sources not collectable: %d"):format(scanWithAppearance, scanCantCollect))
	if scanLastError then print(P .. "last error: " .. tostring(scanLastError)) end
	local items = WardrobeCollectionFrame and WardrobeCollectionFrame.ItemsCollectionFrame
	local cat = items and items.activeCategory
	local n, shown = 0, 0
	for _, h in pairs(cat and hiddenByCategory[cat] or {}) do
		n = n + 1
		local info = C_TransmogCollection.GetSourceInfo(h.sourceID)
		if info and info.isValidSourceForPlayer then shown = shown + 1 end
	end
	print(P .. ("showUncollected=%s armorType=%s, open category=%s has %d candidates, %d valid"):format(
		tostring(db.showUncollected), tostring(db.armorType), tostring(cat), n, shown))
	-- Nightclaw Mantle check
	local okA, a, src = pcall(C_TransmogCollection.GetItemInfo, 280363)
	local info = okA and src and C_TransmogCollection.GetSourceInfo(src)
	if info then
		print(P .. ("test item 280363: category %s, in hidden list %s, canCollect %s, valid %s"):format(
			tostring(info.categoryID), tostring(hiddenByCategory[info.categoryID] and hiddenByCategory[info.categoryID][a] and true or false),
			tostring(info.playerCanCollect), tostring(info.isValidSourceForPlayer)))
	end
end

SLASH_FOREVERAPPEARANCEBROWSER1 = "/fab"
SlashCmdList.FOREVERAPPEARANCEBROWSER = function(msg)
	if (msg or ""):lower():match("^%s*grid") then
		-- Diagnostic: what each spot on the current page is trying to show.
		local items = WardrobeCollectionFrame and WardrobeCollectionFrame.ItemsCollectionFrame
		if not (items and items.Models and items.transmogLocation) then print("|cff33ff99FAB|r open the Appearances tab first") return end
		local slotID = items.transmogLocation:GetSlotID()
		local out = {}
		for i, m in ipairs(items.Models) do
			local v = m:IsShown() and m.visualInfo
			if v then
				local src, itemID = PickDrawSource(items, v)
				local line = ("%d vis %d col %s hidden %s disp %s geo %s allowed %s visible %s src %s item %s %s loaded %s"):format(i, v.visualID,
					tostring(v.isCollected), tostring(v.fabItemID or false), tostring(v.canDisplayOnPlayer),
					tostring(m.IsGeoReady and m:IsGeoReady()), tostring(m:IsSlotAllowed(slotID)), tostring(m:IsSlotVisible(slotID)),
					tostring(src), tostring(itemID), tostring(itemID and C_Item.GetItemNameByID(itemID)), tostring(itemID and IsItemLoaded(itemID)))
				out[#out + 1] = line
				if not m:IsSlotVisible(slotID) then print("|cff33ff99FAB|r " .. line) end
			end
		end
		print("|cff33ff99FAB|r grid: " .. #out .. " spots, blank ones printed above (all saved on /reload)")
		ForeverAppearanceBrowserDB.gridDump = out
		return
	end
	local linkID = (msg or ""):match("item:(%d+)")
	if (msg or ""):lower():match("^%s*item") and linkID then
		-- Diagnostic: why an item does or doesn't show in the grid.
		local itemID = tonumber(linkID)
		-- Ask for the item's data, so a second run shows its name if the server has it.
		C_Item.RequestLoadItemDataByID(itemID)
		local out = { "item " .. itemID .. " " .. tostring(C_Item.GetItemNameByID(itemID)) }
		local okI, visualID, sourceID = pcall(C_TransmogCollection.GetItemInfo, itemID)
		out[#out + 1] = ("visual %s source %s"):format(tostring(visualID), tostring(sourceID))
		local info = sourceID and C_TransmogCollection.GetSourceInfo(sourceID)
		if info then
			out[#out + 1] = ("cat %s collected %s canCollect %s valid %s hideVisual %s errType %s err '%s'"):format(tostring(info.categoryID),
				tostring(info.isCollected), tostring(info.playerCanCollect), tostring(info.isValidSourceForPlayer), tostring(info.isHideVisual),
				tostring(info.useErrorType), tostring(info.useError))
			local hidden = hiddenByCategory[info.categoryID] and hiddenByCategory[info.categoryID][visualID]
			out[#out + 1] = ("hiddenList %s armorKey %s scanDone %s"):format(tostring(hidden and true or false),
				tostring((GetItemArmorKey(itemID))), tostring(scanDone))
			if hidden then
				out[#out + 1] = ("  primary %s %s"):format(tostring(hidden.itemID), tostring(C_Item.GetItemNameByID(hidden.itemID)))
				for _, alt in ipairs(hidden.alts or {}) do
					out[#out + 1] = ("  alt %s %s"):format(tostring(alt.itemID), tostring(C_Item.GetItemNameByID(alt.itemID)))
				end
				local okP, pinfo = pcall(C_TransmogCollection.GetSourceInfo, hidden.sourceID)
				out[#out + 1] = ("  primary valid %s collected %s canCollect %s dev %s"):format(tostring(okP and pinfo and pinfo.isValidSourceForPlayer),
					tostring(okP and pinfo and pinfo.isCollected), tostring(okP and pinfo and pinfo.playerCanCollect),
					tostring(C_Item.GetItemNameByID(hidden.itemID) and IsDevItemName(C_Item.GetItemNameByID(hidden.itemID))))
			end
		end
		local items = WardrobeCollectionFrame and WardrobeCollectionFrame.ItemsCollectionFrame
		if items and items.visualsList and visualID then
			local inList, inFiltered = false, false
			for _, v in ipairs(items.visualsList) do if v.visualID == visualID then inList = true end end
			for _, v in ipairs(items.filteredVisualsList or {}) do if v.visualID == visualID then inFiltered = true end end
			out[#out + 1] = ("activeCat %s inGameList %s(%d) inGrid %s search '%s'"):format(tostring(items.activeCategory), tostring(inList),
				#items.visualsList, tostring(inFiltered), tostring((GetSearchText())))
			local okS, srcs = pcall(C_TransmogCollection.GetAppearanceSources, visualID, items.activeCategory, items.transmogLocation and items.transmogLocation:GetData())
			out[#out + 1] = "sources " .. (okS and srcs and #srcs or -1)
			if okS and srcs then
				for _, src in ipairs(srcs) do
					out[#out + 1] = ("  %s %s %s"):format(tostring(src.itemID), tostring(src.name), tostring(src.itemID and (GetItemArmorKey(src.itemID))))
				end
			end
		end
		db.itemDump = out
		for _, line in ipairs(out) do print(line) end
		return
	end
	local findArg = (msg or ""):match("^%s*[Ff][Ii][Nn][Dd]%s+(.-)%s*$")
	local findID = findArg and tonumber(findArg)
	local findName = findArg and not findID and findArg ~= "" and findArg:lower()
	if findID or findName then
		-- Diagnostic: look through every appearance for sources of this item,
		-- for items the game won't map to an appearance directly.
		local out, nextID, finder = { "find " .. tostring(findID or findName) .. " " .. tostring(findID and C_Item.GetItemNameByID(findID)) }, 1, CreateFrame("Frame")
		print("FAB: searching all appearances for " .. tostring(findID or findName) .. ", takes a few seconds...")
		finder:SetScript("OnUpdate", function(self)
			local deadline = debugprofilestop() + 8
			while nextID <= SCAN_MAX_ID and debugprofilestop() < deadline do
				local visualID = nextID
				nextID = nextID + 1
				local ok, sources = pcall(C_TransmogCollection.GetAllAppearanceSources, visualID)
				if ok and sources then
					for _, sourceID in ipairs(sources) do
						local srcItem = C_TransmogCollection.GetSourceItemID(sourceID)
						local hit = findID and srcItem == findID
						if not hit and findName and srcItem then
							local name = C_Item.GetItemNameByID(srcItem)
							hit = name and name:lower():find(findName, 1, true)
						end
						if hit then
							local okI, info = pcall(C_TransmogCollection.GetSourceInfo, sourceID)
							info = okI and info or {}
							out[#out + 1] = ("item %s %s visual %d source %d cat %s collected %s canCollect %s valid %s invType %s"):format(tostring(srcItem), tostring(C_Item.GetItemNameByID(srcItem)), visualID, sourceID,
								tostring(info.categoryID), tostring(info.isCollected), tostring(info.playerCanCollect),
								tostring(info.isValidSourceForPlayer), tostring(info.invType))
						end
					end
				end
			end
			if nextID > SCAN_MAX_ID then
				self:SetScript("OnUpdate", nil)
				if #out == 1 then out[2] = "no appearance has this item" end
				db.itemDump = out
				for _, line in ipairs(out) do print(line) end
			end
		end)
		return
	end
	msg = (msg or ""):lower():match("^%s*(.-)%s*$")
	if msg == "status" then
		PrintStatus()
		return
	elseif msg == "rescan" then
		StartScan(true)
		print("|cff66ccffForever Appearance Browser|r: scanning again, check /fab status in a minute")
		return
	elseif msg == "weapons" then
		-- Diagnostic: what the game says about each weapon category.
		local items = WardrobeCollectionFrame and WardrobeCollectionFrame.ItemsCollectionFrame
		local loc = items and items.transmogLocation
		local first = FIRST_TRANSMOG_COLLECTION_WEAPON_TYPE or 12
		local last = LAST_TRANSMOG_COLLECTION_WEAPON_TYPE or 29
		print(("FAB weapons %d-%d, slot %s"):format(first, last, loc and tostring(loc:GetSlotID()) or "?"))
		db.weaponDump = { "class " .. tostring(GetViewedClassFile()) .. " filter " .. tostring(C_TransmogCollection.GetClassFilter and C_TransmogCollection.GetClassFilter()) }
		for id = first - 2, last + 2 do
			local name, isWeapon, _, mh, oh, ranged = C_TransmogCollection.GetCategoryInfo(id)
			local ok, list = pcall(C_TransmogCollection.GetCategoryAppearances, id, loc and loc:GetData())
			local ok2, list2 = pcall(C_TransmogCollection.GetCategoryAppearances, id)
			local okT, total = pcall(C_TransmogCollection.GetCategoryTotal, id)
			local okC, collected = pcall(C_TransmogCollection.GetCategoryCollectedCount, id)
			local hidden = 0
			for _ in pairs(hiddenByCategory[id] or {}) do hidden = hidden + 1 end
			local line = ("%d %s w%s mh%s oh%s r%s n%s nNoLoc%s t%s c%s hidden%d"):format(id, tostring(name), tostring(isWeapon), tostring(mh), tostring(oh),
				tostring(ranged), ok and list and tostring(#list) or "err", ok2 and list2 and tostring(#list2) or "err",
				okT and tostring(total) or "err", okC and tostring(collected) or "err", hidden)
			print(line)
			db.weaponDump[#db.weaponDump + 1] = line
		end
		print("Saved. Type /reload to write it to disk.")
		return
	elseif msg == "sets" then
		-- Diagnostic: what the game has for transmog sets.
		local out = {}
		local function add(label, fn, ...)
			local ok, a = pcall(fn, ...)
			if type(a) == "table" then a = "table#" .. #a end
			out[#out + 1] = label .. " " .. tostring(ok) .. " " .. tostring(a)
		end
		add("HasAnyValidSets", C_TransmogSets.HasAnyValidSets)
		add("GetAllSets", C_TransmogSets.GetAllSets)
		add("GetBaseSets", C_TransmogSets.GetBaseSets)
		add("GetUsableSets", C_TransmogSets.GetUsableSets)
		add("ClassFilter", C_TransmogSets.GetTransmogSetsClassFilter)
		add("filterCollected", C_TransmogSets.GetBaseSetsFilter, 1)
		add("filterUncollected", C_TransmogSets.GetBaseSetsFilter, 2)
		local okA, all = pcall(C_TransmogSets.GetAllSets)
		if okA and all then
			for i = 1, math.min(15, #all) do
				local set = all[i]
				local okC, prim = pcall(C_TransmogSets.GetSetPrimaryAppearances, set.setID)
				local have, total = 0, 0
				for _, p in ipairs(okC and prim or {}) do total = total + 1; if p.collected then have = have + 1 end end
				out[#out + 1] = ("set %s '%s' desc '%s' label '%s' class %s collected %s valid %s items %d/%d"):format(tostring(set.setID), tostring(set.name),
					tostring(set.description), tostring(set.label), tostring(set.classMask), tostring(set.collected),
					tostring(set.validForCharacter), have, total)
			end
		end
		-- Probe set IDs directly; the client DB may know sets GetAllSets hides.
		local found, shown = 0, 0
		for id = 1, 6000 do
			local okI, info = pcall(C_TransmogSets.GetSetInfo, id)
			if okI and info then
				found = found + 1
				local okS, srcs = pcall(C_TransmogSets.GetAllSourceIDs, id)
				local okP, prim = pcall(C_TransmogSets.GetSetPrimaryAppearances, id)
				local have, total = 0, 0
				for _, p in ipairs(okP and prim or {}) do total = total + 1; if p.collected then have = have + 1 end end
				if shown < 40 or id == 1268 then
					shown = shown + 1
					out[#out + 1] = ("probe %d '%s' label '%s' desc '%s' class %s valid %s hidden %s src %s prim %d/%d"):format(id,
						tostring(info.name), tostring(info.label), tostring(info.description), tostring(info.classMask),
						tostring(info.validForCharacter), tostring(info.hiddenUntilCollected),
						tostring(okS and srcs and #srcs), have, total)
				end
			end
		end
		out[#out + 1] = "probe found " .. found
		db.setsDump = out
		for _, line in ipairs(out) do print(line) end
		print("Saved. Type /reload to write it to disk.")
		return
	elseif msg == "names" then
		-- Saves the names of all added appearances, to review for dev items.
		local ids = {}
		for _, list in pairs(hiddenByCategory) do
			for _, h in pairs(list) do ids[#ids + 1] = h.itemID; RequestItem(h.itemID) end
		end
		print(("|cff66ccffForever Appearance Browser|r: collecting %d item names, wait 10 seconds"):format(#ids))
		C_Timer.After(10, function()
			local out, missing = {}, 0
			for _, id in ipairs(ids) do
				local name = C_Item.GetItemNameByID(id)
				if name then
					out[#out + 1] = id .. "\t" .. name .. (IsDevItemName(name) and "\tDEV" or "")
				else
					missing = missing + 1
				end
			end
			table.sort(out)
			db.nameDump = out
			print(("|cff66ccffForever Appearance Browser|r: saved %d names (%d not loaded). Type /reload to write them to disk."):format(#out, missing))
		end)
		return
	elseif msg == "bar" then
		db.showProgressBar = not db.showProgressBar
		local items = WardrobeCollectionFrame and WardrobeCollectionFrame.ItemsCollectionFrame
		if items and items:IsVisible() then items:SetProgressBarVisibility(items:GetActiveCategory()) end
		print("|cff66ccffForever Appearance Browser|r: progress bar " .. (db.showProgressBar and "on" or "off"))
	elseif msg == "dress" then
		local cfLoaded = C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded("ForeverAppearanceBrowser")
		local devLoaded = C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded("ForeverAppearanceBrowser-development")
		print(("|cff66ccffFAB|r addons: release=%s dev=%s"):format(tostring(cfLoaded), tostring(devLoaded)))
		local timing, log, state = ns.GetDressLog and ns.GetDressLog()
		if state then print("|cff66ccffFAB|r state: " .. tostring(state)) end
		for _, line in ipairs(timing or {}) do print("|cff66ccffFAB|r " .. line) end
		if not log then
			print("|cff66ccffForever Appearance Browser|r: click a set in Sets List View first")
			return
		end
		for _, line in ipairs(log) do print("|cff66ccffFAB|r " .. line) end
		db.setDressDump = log
		return
	elseif msg == "debug" then
		db.debug = not db.debug
		print("|cff66ccffForever Appearance Browser|r: diagnostic dumps " .. (db.debug and "on" or "off"))
	else
		SetFilter("showUncollected", not db.showUncollected)
		print("|cff66ccffForever Appearance Browser|r: uncollected appearances " .. (db.showUncollected and "shown" or "hidden"))
	end
end
