-- Forever Appearance Browser: Sets tab
-- Forever's own transmog set list is nearly empty, so the native Sets tab is
-- hidden. This brings the tab back with our own panel, built from the game's
-- item sets (SetsData.lua). Set names are green when every piece's look is
-- collected, white when some are, and grey when none are.

local ADDON, ns = ...

local SETS_TAB = WARDROBE_TAB_SETS or 2
local COLOR_ALL = { 0.12, 1, 0.12 }
local COLOR_SOME = { 1, 1, 1 }
local COLOR_NONE = { 0.5, 0.5, 0.5 }
local ARMOR_CLASS_ID = 4

local panel -- our frame, created on first use
local sets -- prepared list: { id, name, pieces = { {items}, ... }, armor = key }
local appearanceOf = {} -- itemID -> appearanceID (false = item has no look)
local collectedCache = {} -- appearanceID -> bool, cleared when the collection changes
local pendingItems = {} -- itemIDs waiting for item data
local selectedSet

-- Data ------------------------------------------------------------------------

local retryAt = {} -- items whose look lookup failed: don't ask again on every refresh
local function ItemAppearance(itemID)
	local a = appearanceOf[itemID]
	if a ~= nil then return a end
	local now = GetTime()
	if retryAt[itemID] and now < retryAt[itemID] then return nil end
	retryAt[itemID] = now + 10
	local ok, appearanceID = pcall(C_TransmogCollection.GetItemInfo, itemID)
	if ok and appearanceID then
		appearanceOf[itemID] = appearanceID
		return appearanceID
	end
	if C_Item.IsItemDataCachedByID and C_Item.IsItemDataCachedByID(itemID) then
		-- Loaded but no look: only final for items that can't be worn; for
		-- gear the look lookup can just fail for a moment, so try again later.
		local _, _, _, equipLoc = C_Item.GetItemInfoInstant(itemID)
		if not equipLoc or equipLoc == "" or equipLoc == "INVTYPE_NON_EQUIP_IGNORE" or equipLoc == "INVTYPE_NON_EQUIP" then
			appearanceOf[itemID] = false
			return false
		end
		return nil
	end
	pendingItems[itemID] = true
	return nil
end

local function IsAppearanceCollected(appearanceID)
	local c = collectedCache[appearanceID]
	if c == nil then
		c = ns.AppearanceCollected(appearanceID) and true or false
		collectedCache[appearanceID] = c
	end
	return c
end

-- A piece counts as collected when any of its items' looks is collected.
local function PieceCollected(piece)
	for _, itemID in ipairs(piece) do
		local a = ItemAppearance(itemID)
		if a and IsAppearanceCollected(a) then return true end
	end
	return false
end

-- Items the server never sends data for aren't in Forever yet (unreleased
-- content). An item counts as that once it has gone 30 seconds unanswered;
-- it's remembered between sessions and cleared as soon as it does load.
local requestTime = {}
-- When the server last sent any item. While it's still sending, a slow item
-- is just waiting in line, not missing.
local lastArrival = 0
local function ServerQuiet()
	return GetTime() - lastArrival > 15
end
-- Items that have loaded once this session. The game drops item data from
-- its cache again after a while, which must not make a set lose pieces.
local seenLoaded = {}
local unavailableList
local function UnavailableList()
	if not unavailableList then
		local db = ns.GetDB()
		db.sets = db.sets or {}
		-- Older versions marked items too eagerly while the server was busy.
		if db.sets.unavailableVersion ~= 2 then
			db.sets.unavailable, db.sets.unavailableVersion = {}, 2
		end
		db.sets.unavailable = db.sets.unavailable or {}
		unavailableList = db.sets.unavailable
	end
	return unavailableList
end
local function Unavailable(itemID)
	if seenLoaded[itemID] then return false end
	local list = UnavailableList()
	if list[itemID] then
		if not C_Item.IsItemDataCachedByID(itemID) then return true end
		list[itemID] = nil
	end
	if C_Item.IsItemDataCachedByID(itemID) then
		seenLoaded[itemID] = true
		return false
	end
	local t = requestTime[itemID]
	if t and GetTime() - t > 30 and ServerQuiet() then
		list[itemID] = true
		return true
	end
	return false
end
local function PieceAvailable(piece)
	for _, itemID in ipairs(piece) do
		if not Unavailable(itemID) then return true end
	end
	return false
end

local progressVersion = 1

local function SetProgress(set)
	local have, total = 0, 0
	for _, piece in ipairs(set.pieces) do
		local hasLook = false
		for _, itemID in ipairs(piece) do
			if ItemAppearance(itemID) ~= false then hasLook = true break end
		end
		hasLook = hasLook and PieceAvailable(piece)
		if hasLook then
			total = total + 1
			if PieceCollected(piece) then have = have + 1 end
		end
	end
	return have, total
end

local function EnsureSetProgress(set)
	if set.progressVer ~= progressVersion then
		set.have, set.total = SetProgress(set)
		set.progressVer = progressVersion
	end
	return set.have, set.total
end

-- Names stay white (gray when nothing is collected); only the count turns green.
local function NameColor(have, total)
	if have and have > 0 then return COLOR_SOME end
	return COLOR_NONE
end

local function SetColor(have, total)
	if total > 0 and have >= total then return COLOR_ALL end
	if have > 0 then return COLOR_SOME end
	return COLOR_NONE
end

local ARMOR_KEYS = { "cloth", "leather", "mail", "plate", "cosmetic" }
local mixedSets = {}

-- The armor type most pieces have (cloaks left out: they're cloth for
-- everyone). Sets that mix armor types are noted for a check.
local function SetArmorKey(pieces, name)
	local count, best, kinds = {}, nil, 0
	for _, piece in ipairs(pieces) do
		local _, _, _, equipLoc, _, classID, subclassID = C_Item.GetItemInfoInstant(piece[1])
		if classID == ARMOR_CLASS_ID and equipLoc ~= "INVTYPE_CLOAK" and subclassID and subclassID >= 1 and subclassID <= 5 then
			local key = ARMOR_KEYS[subclassID]
			if not count[key] then kinds = kinds + 1 end
			count[key] = (count[key] or 0) + 1
			if not best or count[key] > count[best] then best = key end
		end
	end
	if kinds > 1 then
		local parts = {}
		for _, key in ipairs(ARMOR_KEYS) do
			if count[key] then parts[#parts + 1] = key .. "=" .. count[key] end
		end
		mixedSets[#mixedSets + 1] = name .. ": " .. table.concat(parts, " ")
	end
	return best or "other"
end

-- Season of Discovery items (IDs 207000-239999) are in Forever's game files
-- but mostly not in the game. One is kept only when its look is shared with an
-- item outside that range (a classic or Forever item), so SoD-only looks drop.
local SOD_MIN, SOD_MAX = 207000, 239999
local function IsSoDID(itemID) return itemID >= SOD_MIN and itemID <= SOD_MAX end
local sodLookCache = {}
-- For an SoD item: the non-SoD items that share its look (empty when none do).
local function NonSoDSharers(itemID)
	local ok, appearanceID = pcall(C_TransmogCollection.GetItemInfo, itemID)
	if not (ok and appearanceID) then return nil end
	local cached = sodLookCache[appearanceID]
	if cached then return cached end
	local sharers = {}
	local okA, sources = pcall(C_TransmogCollection.GetAllAppearanceSources, appearanceID)
	for _, sourceID in ipairs(okA and sources or {}) do
		local okS, info = pcall(C_TransmogCollection.GetSourceInfo, sourceID)
		local other = okS and info and info.itemID
		if not other and C_TransmogCollection.GetSourceItemID then
			local okI, id = pcall(C_TransmogCollection.GetSourceItemID, sourceID)
			other = okI and id
		end
		if other and not IsSoDID(other) then sharers[#sharers + 1] = other end
	end
	sodLookCache[appearanceID] = sharers
	return sharers
end

local function PrepareSets()
	if sets then return end
	sets = {}
	local dropped = {}
	-- Sets the game's own set list knows are in Forever whatever their item IDs.
	local gameSets = {}
	local okG, all = pcall(C_TransmogSets.GetAllSets)
	for _, info in ipairs(okG and all or {}) do
		if info.name then gameSets[info.name] = true end
	end
	for _, raw in ipairs(ns.SETS or {}) do
		local id, name = raw[1], raw[2]
		-- Leave out items this client doesn't have at all.
		local pieces = {}
		for _, rawPiece in ipairs(raw[3]) do
			local piece = {}
			-- SoD items are swapped for the classic/Forever items with the same
			-- look (the SoD copies often don't load in Forever); an SoD item
			-- whose look nothing else has is left out.
			local seen = {}
			local function Add(itemID)
				if not seen[itemID] and C_Item.GetItemInfoInstant(itemID) then
					seen[itemID] = true
					piece[#piece + 1] = itemID
				end
			end
			for _, itemID in ipairs(rawPiece) do
				if gameSets[name] or not IsSoDID(itemID) then
					Add(itemID)
				else
					for _, other in ipairs(NonSoDSharers(itemID) or {}) do Add(other) end
				end
			end
			if #piece > 0 then pieces[#pieces + 1] = piece end
		end
		if #pieces > 0 and not ns.IsDevItemName(name) then
			sets[#sets + 1] = { id = id, name = name, nameLower = name:lower(), pieces = pieces, armor = SetArmorKey(pieces, name),
				classes = (raw[4] and raw[4] > 0) and raw[4] or nil,
				faction = (raw[5] == "A" and "Alliance") or (raw[5] == "H" and "Horde") or nil }
		elseif #pieces == 0 then
			dropped[#dropped + 1] = name
		end
	end
	-- Drop a set whose every piece is already a piece of a bigger set (after
	-- the SoD swap, SoD variants often turn into part of the classic set).
	local itemToSets = {}
	for _, set in ipairs(sets) do
		set.items = {}
		for _, piece in ipairs(set.pieces) do
			for _, itemID in ipairs(piece) do
				if not set.items[itemID] then
					set.items[itemID] = true
					local bucket = itemToSets[itemID]
					if not bucket then bucket = {}; itemToSets[itemID] = bucket end
					bucket[#bucket + 1] = set
				end
			end
		end
	end
	local kept = {}
	for _, a in ipairs(sets) do
		local covered = false
		local firstPiece = a.pieces[1]
		if firstPiece then
			local checked = {}
			for _, itemID in ipairs(firstPiece) do
				for _, b in ipairs(itemToSets[itemID] or {}) do
					if b ~= a and not b.dropped and not checked[b] then
						checked[b] = true
						if #b.pieces > #a.pieces or (#b.pieces == #a.pieces and b.id < a.id) then
							local all = true
							for _, piece in ipairs(a.pieces) do
								local hit = false
								for _, pItem in ipairs(piece) do
									if b.items[pItem] then hit = true break end
								end
								if not hit then all = false break end
							end
							if all then covered = true break end
						end
					end
				end
				if covered then break end
			end
		end
		if covered then
			a.dropped = true
			dropped[#dropped + 1] = a.name .. " (part of another set)"
		else
			kept[#kept + 1] = a
		end
	end
	for _, set in ipairs(sets) do set.items = nil end
	sets = kept
	-- Load every item in the background (needed to tell which aren't in Forever).
	for _, set in ipairs(sets) do
		for _, piece in ipairs(set.pieces) do
			for _, itemID in ipairs(piece) do
				if not C_Item.IsItemDataCachedByID(itemID) then pendingItems[itemID] = true end
			end
		end
	end
	local db = ns.GetDB()
	if db and db.debug then
		db.setsDropped = dropped
		db.setsMixedArmor = mixedSets
	else
		-- Free the raw catalog table once processed unless debug dumps need it.
		ns.SETS = nil
	end
	table.sort(sets, function(a, b)
		if a.name ~= b.name then return a.name < b.name end
		return a.id < b.id
	end)
end

-- Ask the game for item data a little at a time.
local requestQueue, requesting = {}, false

-- True once every asked-for item has either arrived or timed out, so the
-- set count won't change any more.
local function LoadingDone()
	if requesting or #requestQueue > 0 or next(pendingItems) then return false end
	local now = GetTime()
	for itemID, t in pairs(requestTime) do
		if (now - t <= 30 or not ServerQuiet()) and not C_Item.IsItemDataCachedByID(itemID) then return false end
	end
	return true
end
local failedOnce = {}
local requestedOnce = {} -- each item is asked for once; asking again only floods the server

local function TooltipOpen(tip)
	return tip and tip:IsShown() and (not tip.GetAlpha or tip:GetAlpha() > 0.05)
end

-- Pause background requests during play whenever an item tooltip, loot window,
-- loot roll, or combat is active so arriving items don't rebuild/vanish open tooltips.
local function BackgroundPaused()
	if panel and panel:IsVisible() then return false end
	if InCombatLockdown and InCombatLockdown() then return true end
	if TooltipOpen(GameTooltip) or TooltipOpen(ItemRefTooltip) then return true end
	if TooltipOpen(ShoppingTooltip1) or TooltipOpen(ShoppingTooltip2) then return true end
	if LootFrame and LootFrame:IsShown() then return true end
	for i = 1, (NUM_GROUP_LOOT_FRAMES or 4) do
		local f = _G["GroupLootFrame" .. i]
		if f and f:IsShown() then return true end
	end
	return false
end

local function RequestPending()
	for itemID in pairs(pendingItems) do
		pendingItems[itemID] = nil
		if not requestedOnce[itemID] then
			requestedOnce[itemID] = true
			requestQueue[#requestQueue + 1] = itemID
		end
	end
	if requesting or #requestQueue == 0 then return end
	requesting = true
	-- Background loading stays throttled and pauses while a clicked set loads
	-- (or while a tooltip/loot roll is open when the Sets tab is closed).
	local function Step()
		if BackgroundPaused() then
			C_Timer.After(0.5, Step)
			return
		end
		if panel and (panel.dressWaiting or (panel.dressPriorityUntil and GetTime() < panel.dressPriorityUntil)) then
			C_Timer.After(0.25, Step)
			return
		end
		-- Small batches: keeps server latency low behind any clicked set and
		-- avoids flooding tooltips if the user hovers right as items arrive.
		local sent = 0
		while sent < 6 do
			local itemID = table.remove(requestQueue)
			if not itemID then break end
			if not Unavailable(itemID) and not C_Item.IsItemDataCachedByID(itemID) then
				C_Item.RequestLoadItemDataByID(itemID)
				requestTime[itemID] = GetTime()
				sent = sent + 1
			end
		end
		if #requestQueue > 0 then
			C_Timer.After(0.5, Step)
		else
			requesting = false
			-- Show the final count as soon as the last items time out.
			local function FinalRefresh()
				progressVersion = progressVersion + 1
				if panel and panel:IsShown() then panel:Refresh() end
			end
			C_Timer.After(31, FinalRefresh)
			C_Timer.After(46, FinalRefresh)
		end
	end
	C_Timer.After(2.0, Step)
end


-- Piece tooltip: Blizzard's appearance tooltip, like on the Items tab (where
-- to get it, every item sharing the look, armor type), then the items with a
-- different look that also count for the slot.
local function AppearanceSources(appearanceID)
	local out = {}
	local ok, ids = pcall(C_TransmogCollection.GetAllAppearanceSources, appearanceID)
	if not ok or not ids then return out end
	for _, sourceID in ipairs(ids) do
		local okInfo, src = pcall(C_TransmogCollection.GetSourceInfo, sourceID)
		if okInfo and src then
			src.name = src.name or (src.itemID and C_Item.GetItemNameByID(src.itemID))
			if not src.name and src.itemID then C_Item.RequestLoadItemDataByID(src.itemID) end
			if src.name and not ns.IsDevItemName(src.name) and not (src.itemID and src.itemID >= 207000 and src.itemID <= 239999) then
				out[#out + 1] = src
			end
		end
	end
	if CollectionWardrobeUtil and CollectionWardrobeUtil.SortSources then
		local okSort, sorted = pcall(CollectionWardrobeUtil.SortSources, out)
		if okSort and sorted then out = sorted end
	end
	return out
end

local function HidePieceTooltip(self, hideTooltip)
	local frame = WardrobeCollectionFrame
	if frame and frame.tooltipContentFrame == self then
		-- Call Blizzard's HideAppearanceTooltip so its tooltip event/refresh state
		-- unregisters before tooltipContentFrame becomes nil.
		if frame.HideAppearanceTooltip then
			pcall(frame.HideAppearanceTooltip, frame)
		else
			if hideTooltip then GameTooltip_Hide() end
			frame.tooltipContentFrame = nil
			return
		end
	end
	if hideTooltip then GameTooltip_Hide() end
end

local function ShowPieceTooltip(self)
	-- Blizzard refreshes this tooltip when item data arrives, also after the
	-- mouse has left the piece; don't pop it up again then.
	if not (self:IsVisible() and self:IsMouseOver()) then
		HidePieceTooltip(self, false)
		return
	end
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
	local appearanceID = ItemAppearance(self.itemID)
	local sources = appearanceID and AppearanceSources(appearanceID) or {}
	local primary
	for _, src in ipairs(sources) do
		if src.itemID == self.itemID then primary = src.sourceID end
	end
	local frame = WardrobeCollectionFrame
	local shown = false
	if #sources > 0 and frame and frame.SetAppearanceTooltip then
		shown = pcall(frame.SetAppearanceTooltip, frame, self, sources, primary or sources[1].sourceID, nil)
		if shown then
			pcall(ns.AddArmorTypesToTooltip, GameTooltip, sources, true)
			local idx = frame.tooltipSourceIndex or 1
			idx = math.max(1, math.min(idx, #sources))
			pcall(ns.AddCollectedSource, GameTooltip, sources[idx], true)
		end
	end
	if not shown then GameTooltip:SetItemByID(self.itemID) end

	-- Items with a different look that also count for this slot.
	local piece = self.piece
	if piece and #piece > 1 then
		local others = {}
		for _, itemID in ipairs(piece) do
			local a = ItemAppearance(itemID)
			if not (a and appearanceID and a == appearanceID) then others[#others + 1] = itemID end
		end
		if #others > 0 then
			GameTooltip:AddLine(" ")
			GameTooltip:AddLine("Other looks for this slot:")
			for i, itemID in ipairs(others) do
				if i > 15 then
					GameTooltip:AddLine(("+ %d more"):format(#others - 15), 0.6, 0.6, 0.6)
					break
				end
				local name = C_Item.GetItemNameByID(itemID)
				if not name then C_Item.RequestLoadItemDataByID(itemID) end
				local a = ItemAppearance(itemID)
				local have = a and IsAppearanceCollected(a)
				local c = have and COLOR_ALL or COLOR_NONE
				GameTooltip:AddLine((have and "|A:common-icon-checkmark:12:12|a " or "") .. (name or RETRIEVING_ITEM_INFO or "Loading..."),
					c[1] + (have and 0 or 0.3), c[2] + (have and 0 or 0.3), c[3] + (have and 0 or 0.3))
			end
		end
	end
	GameTooltip:Show()
end

-- Filters ---------------------------------------------------------------------

-- The class picked in the class dropdown while on the Sets tab. Blizzard keeps
-- a separate class filter for sets, so read that one first.
local function SetsClassFile()
	local classID
	if C_TransmogSets and C_TransmogSets.GetTransmogSetsClassFilter then
		classID = C_TransmogSets.GetTransmogSetsClassFilter()
	end
	if not classID and C_TransmogCollection.GetClassFilter then
		classID = C_TransmogCollection.GetClassFilter()
	end
	local info = classID and C_CreatureInfo.GetClassInfo(classID)
	if info and info.classFile then return info.classFile end
	local _, classFile = UnitClass("player")
	return classFile
end

-- Class sets only for the class picked in the class dropdown.
local classFileToBit
local function ClassBitForFile(classFile)
	if not classFileToBit then
		classFileToBit = {}
		for classID = 1, (GetNumClasses and GetNumClasses() or 13) do
			local info = C_CreatureInfo.GetClassInfo(classID)
			if info and info.classFile then
				classFileToBit[info.classFile] = bit.lshift(1, classID - 1)
			end
		end
	end
	return classFile and classFileToBit[classFile]
end

local function SetsClassAllowed(set, classBit)
	if not set.classes then return true end
	local mask = classBit or ClassBitForFile(SetsClassFile())
	if not mask then return true end
	return bit.band(set.classes, mask) ~= 0
end

local function SetsArmorAllowed(key)
	return ns.ClassCanWear(SetsClassFile(), key)
end

local function Settings()
	local db = ns.GetDB()
	db.sets = db.sets or {}
	local s = db.sets
	if s.collected == nil then s.collected = true end
	if s.partial == nil then s.partial = true end
	if s.uncollected == nil then s.uncollected = true end
	s.armor = s.armor or "all"
	return s
end

local function ItemNameMatches(set, text)
	for _, piece in ipairs(set.pieces) do
		for _, itemID in ipairs(piece) do
			local name = C_Item.GetItemNameByID(itemID)
			if name and name:lower():find(text, 1, true) then return true end
		end
	end
	return false
end

local function BuildList()
	PrepareSets()
	local s = Settings()
	local text = panel.SearchBox:GetText()
	text = text and text:lower() or ""
	local playerFaction = UnitFactionGroup("player")
	local classFile = SetsClassFile()
	local classBit = ClassBitForFile(classFile)
	local list, setsDone = {}, 0
	local shown = 0
	for _, set in ipairs(sets) do
		-- Sets of the other faction can't be had at all, so they don't count;
		-- class sets count only for the class picked in the class dropdown.
		if not set.dead and (not set.faction or set.faction == playerFaction) and SetsClassAllowed(set, classBit) then
			local have, total = EnsureSetProgress(set)
			if total > 0 then
				shown = shown + 1
				if have >= total then setsDone = setsDone + 1 end
				local status = (have >= total and "collected") or (have > 0 and "partial") or "uncollected"
				local ok = s[status]
				if ok and s.armor ~= "all" and set.armor ~= s.armor then ok = false end
				-- Like the Items tab, hide armor the class picked in the class dropdown can't wear.
				if ok and set.armor and set.armor ~= "other" and not ns.ClassCanWear(classFile, set.armor) then ok = false end
				if ok and text ~= "" and not set.nameLower:find(text, 1, true) and not ItemNameMatches(set, text) then
					ok = false
				end
				if ok then list[#list + 1] = set end
			end
		end
	end
	RequestPending()
	return list, setsDone, shown
end

-- Details (right side) --------------------------------------------------------

local function ItemLink(itemID)
	local _, link = C_Item.GetItemInfo(itemID)
	return link or ("item:" .. itemID)
end

-- The item shown for a piece: a collected one if there is one.
-- Robe or tunic: chest items are one or the other by equip slot, so a chest
-- slot that has both kinds offers a choice.
local function ChestKind(itemID)
	local _, _, _, equipLoc = C_Item.GetItemInfoInstant(itemID)
	if equipLoc == "INVTYPE_ROBE" then return "robe" end
	if equipLoc == "INVTYPE_CHEST" then return "tunic" end
	return nil
end
local function PieceHasChestChoice(piece)
	if piece.chestChoice == nil then
		local robe, tunic = false, false
		for _, itemID in ipairs(piece) do
			local kind = ChestKind(itemID)
			if kind == "robe" then robe = true elseif kind == "tunic" then tunic = true end
		end
		piece.chestChoice = robe and tunic
	end
	return piece.chestChoice
end
local function SetHasChestChoice(set)
	for _, piece in ipairs(set.pieces) do
		if PieceHasChestChoice(piece) then return true end
	end
	return false
end
local function ChestStyle()
	local db = ns.GetDB()
	return db and db.sets and db.sets.chestStyle or "robe"
end

local function PieceItem(piece)
	local style = PieceHasChestChoice(piece) and ChestStyle()
	local function Fits(itemID) return not style or ChestKind(itemID) == style end
	for _, itemID in ipairs(piece) do
		local a = ItemAppearance(itemID)
		if Fits(itemID) and a and IsAppearanceCollected(a) then return itemID end
	end
	-- Otherwise one whose data is already loaded, so it draws right away.
	for _, itemID in ipairs(piece) do
		if Fits(itemID) and C_Item.IsItemDataCachedByID(itemID) then return itemID end
	end
	-- Forever's own remakes (IDs 240000+) load more reliably than the
	-- original classic items they replaced.
	for _, itemID in ipairs(piece) do
		if Fits(itemID) and itemID >= 240000 then return itemID end
	end
	for _, itemID in ipairs(piece) do
		if Fits(itemID) then return itemID end
	end
	return piece[1]
end

-- Right-click menu on an uncollected piece icon: that item on Wowhead.
local function OpenPieceMenu(owner, itemID)
	if not (itemID and MenuUtil) then return end
	MenuUtil.CreateContextMenu(owner, function(_, root)
		root:SetTag("MENU_FAB_SET_PIECE")
		root:CreateButton(ns.WOWHEAD_MENU_TEXT, function() ns.ShowWowheadItem(itemID) end)
	end)
end

local lastDressLog, lastDressTiming, lastDressState
ns.GetDressLog = function() return lastDressTiming, lastDressLog, lastDressState end

-- Put each piece on the model. Uses the item's appearance source when the game
-- gives one, otherwise the item itself. Items that aren't loaded yet don't go
-- on, so this runs a few more times while they load.
local function ApplyPieces(model, set)
	local db = ns.GetDB()
	local log = { set.name .. " (" .. set.id .. ")" }
	for _, piece in ipairs(set.pieces) do
		local itemID = PieceItem(piece)
		local cached = C_Item.IsItemDataCachedByID(itemID)
		local _, itemLink = C_Item.GetItemInfo(itemID)
		local ok, _, sourceID = pcall(C_TransmogCollection.GetItemInfo, itemID)
		sourceID = ok and sourceID or nil
		local okL, rL, okS, rS
		-- Never pass uncached/unimplemented items to TryOn: even when GetItemInfo
		-- returns a static sourceID, TryOn stalls the 3D model's texture baking
		-- for ~30s waiting on the missing server item data.
		if cached and itemLink then
			-- The item link first; then the source, which wins when the game accepts it.
			okL, rL = pcall(model.TryOn, model, itemLink)
			if sourceID then okS, rS = pcall(model.TryOn, model, sourceID) end
		elseif not Unavailable(itemID) then
			C_Item.RequestLoadItemDataByID(itemID)
		end
		log[#log + 1] = ("item %d (%s) cached=%s link=%s failed=%s unavail=%s src=%s linkTry=%s/%s srcTry=%s/%s"):format(
			itemID, tostring(C_Item.GetItemNameByID(itemID)), tostring(cached), tostring(itemLink ~= nil),
			tostring(failedOnce[itemID] or false), tostring(Unavailable(itemID)), tostring(sourceID),
			tostring(okL), tostring(rL), tostring(okS), tostring(rS))
	end
	log[#log + 1] = "scene actor " .. tostring(panel.actor ~= nil)
	lastDressLog = log
	if db and db.debug then
		db.setDressDump = log
	end
end

local previewAlpha = 0
local previewTargetAlpha = 0
local previewFadeFrom = 0
local previewFadeStart = 0
local previewFadeDur = 0.18

local function ApplyPreviewAlpha(alpha)
	previewAlpha = alpha
	if panel and panel.Model then panel.Model:SetAlpha(alpha) end
	if panel and panel.Scene then panel.Scene:SetAlpha(alpha) end
end

local function UpdatePreviewFade()
	local d = panel and panel.Details
	if not d then return end
	local p = math.min(1, (GetTime() - previewFadeStart) / previewFadeDur)
	ApplyPreviewAlpha(previewFadeFrom + (previewTargetAlpha - previewFadeFrom) * p)
	if p >= 1 then d:SetScript("OnUpdate", nil) end
end

local function SetPreviewLoading(loading, instant)
	if not panel then return end
	local target = loading and 0 or 1
	local d = panel.Details
	if instant or not d then
		if d then d:SetScript("OnUpdate", nil) end
		previewTargetAlpha = target
		ApplyPreviewAlpha(target)
	elseif previewTargetAlpha ~= target or math.abs(previewAlpha - target) > 0.01 then
		previewTargetAlpha = target
		previewFadeFrom = previewAlpha
		previewFadeStart = GetTime()
		previewFadeDur = loading and 0.18 or 0.25
		d:SetScript("OnUpdate", UpdatePreviewFade)
	end
	if d and d.Spinner then
		ns.SetSpinnerActive(d.Spinner, loading)
	end
end

local function SetHasMissingItems(set)
	if not set then return false end
	for _, piece in ipairs(set.pieces) do
		if not PieceAvailable(piece) or not C_Item.IsItemDataCachedByID(PieceItem(piece)) then
			return true
		end
	end
	return false
end

local function UpdatePartialNote(hideOnly)
	local d = panel and panel.Details
	if not (d and d.PartialNote) then return end
	local note = d.PartialNote
	local show = (not hideOnly) and selectedSet and not panel.dressWaiting and SetHasMissingItems(selectedSet)
	if show then
		if not note:IsShown() then
			if note.fadeIn and note.fadeIn:IsPlaying() then note.fadeIn:Stop() end
			note:SetAlpha(0)
			note:Show()
			if note.fadeIn then note.fadeIn:Play() else note:SetAlpha(1) end
		end
	else
		if note.fadeIn and note.fadeIn:IsPlaying() then note.fadeIn:Stop() end
		note:SetAlpha(0)
		note:Hide()
	end
end

local dressToken = 0
-- Pieces only show on a freshly loaded character in Forever: putting a new
-- set on a model that already wore one shows nothing, and an item whose data
-- isn't loaded yet doesn't go on at all. So wait (up to a few seconds) for the
-- items' data, then reload the character and dress it.
local function DressModel(force, skipWait)
	local set = selectedSet
	if not (set and panel:IsShown()) then
		lastDressState = ("skip: set=%s shown=%s"):format(tostring(set and set.name), tostring(panel and panel:IsShown()))
		return
	end
	local target = panel.actor or panel.Model
	if not force and target.dressedSet == set then
		lastDressState = ("already dressed: %s"):format(tostring(set.name))
		return
	end
	target.dressedSet = set
	dressToken = dressToken + 1
	local token = dressToken
	local clickTime = GetTime()
	lastDressState = ("started: %s (force=%s skip=%s)"):format(tostring(set.name), tostring(force), tostring(skipWait))
	local waitFadeOut = (not skipWait) and (previewAlpha > 0.05)
	if not skipWait then
		SetPreviewLoading(true)
		UpdatePartialNote(true)
	end
	local function Current() return token == dressToken and selectedSet == set and panel:IsShown() end
	local function Dress()
		panel.dressWaiting = false
		if not Current() then
			lastDressState = ("cancelled before Dress: %s"):format(tostring(set.name))
			if token == dressToken then SetPreviewLoading(false) end
			return
		end
		lastDressState = ("Dress() running: %s"):format(tostring(set.name))
		-- Pieces still loading go on later, when their data arrives.
		panel.redressSet = nil
		for _, piece in ipairs(set.pieces) do
			if not C_Item.IsItemDataCachedByID(PieceItem(piece)) then panel.redressSet = set end
		end
		panel.dressPriorityUntil = panel.redressSet and (GetTime() + 4) or nil
		local t0 = GetTime()
		local db = ns.GetDB()
		local timing = { set.name, ("items ready after %.1fs"):format(t0 - clickTime) }
		lastDressTiming = timing
		if db and db.debug then
			db.setTiming = timing
		end
		panel:ReloadCharacter()
		-- Wait until the character itself has loaded (up to 10s); pieces put on
		-- before that are lost. Then put them on, plus a couple of retries.
		local function Loaded()
			local target = panel.actor or panel.Model
			if target.IsLoaded then
				local ok, loaded = pcall(target.IsLoaded, target)
				if ok then return loaded end
			end
			return GetTime() - t0 > 0.3 -- no way to ask; just give it a moment
		end
		local function WaitForCharacter()
			if not Current() then
				if token == dressToken then SetPreviewLoading(false) end
				return
			end
			-- The old character still counts as loaded right after the reload,
			-- so always give it a moment first; cap at 1s in case IsLoaded() lags.
			local elapsed = GetTime() - t0
			if elapsed < 0.3 or (not Loaded() and elapsed < 1.0) then
				C_Timer.After(0.05, WaitForCharacter)
				return
			end
			if timing then timing[#timing + 1] = ("character ready after %.1fs"):format(GetTime() - t0) end
			lastDressState = ("WaitForCharacter ready after %.1fs: %s"):format(GetTime() - t0, tostring(set.name))
			local function TryApply()
				if not Current() then
					lastDressState = ("TryApply skipped (not Current): %s"):format(tostring(set.name))
					return
				end
				local ok, err = pcall(ApplyPieces, panel.actor or panel.Model, set)
				if not ok then
					lastDressState = ("ApplyPieces ERROR: %s"):format(tostring(err))
				end
			end
			TryApply()
			for _, delay in ipairs({ 0.3, 1 }) do
				C_Timer.After(delay, TryApply)
			end
			C_Timer.After(0.15, function()
				if Current() then
					SetPreviewLoading(false)
					UpdatePartialNote()
				end
			end)
		end
		WaitForCharacter()
	end
	local waited = 0
	local function WaitForItems()
		if not Current() then
			if token == dressToken then
				panel.dressWaiting = false
				SetPreviewLoading(false)
			end
			return
		end
		local missing = false
		for _, piece in ipairs(set.pieces) do
			local itemID = PieceItem(piece)
			if not C_Item.IsItemDataCachedByID(itemID) and not Unavailable(itemID) and not failedOnce[itemID] then
				missing = true
				-- Ask once (and check alternates) without blocking ready pieces for seconds.
				if waited == 0 then
					C_Item.RequestLoadItemDataByID(itemID)
					for _, altID in ipairs(piece) do
						if altID ~= itemID and not Unavailable(altID) and not failedOnce[altID] and not C_Item.IsItemDataCachedByID(altID) then
							C_Item.RequestLoadItemDataByID(altID)
						end
					end
				end
			end
		end
		local fadingOut = waitFadeOut and (GetTime() - clickTime < 0.18)
		if (missing and waited < 0.25) or fadingOut then
			panel.dressWaiting = true
			local step = (missing and waited < 0.25) and 0.1 or 0.05
			if missing then waited = waited + step end
			C_Timer.After(step, WaitForItems)
		else
			Dress()
		end
	end
	if skipWait then Dress() else WaitForItems() end
end

local function FirstAtlas(...)
	if not (C_Texture and C_Texture.GetAtlasInfo) then return nil end
	for i = 1, select("#", ...) do
		local name = select(i, ...)
		if C_Texture.GetAtlasInfo(name) then return name end
	end
end

local SELECTED_ROW_ATLAS = FirstAtlas("Options_List_Active", "Professions_Recipe_Active", "auctionhouse-nav-button-select")
local HOVER_ROW_ATLAS = FirstAtlas("Options_List_Hover", "auctionhouse-nav-button-highlight")
local CHECKMARK_ATLAS = FirstAtlas("common-icon-checkmark", "UI-LFG-ReadyMark")

local function SetPieceCheckmark(check, collected)
	if not check then return end
	if collected and CHECKMARK_ATLAS then
		check:Show()
	else
		check:Hide()
	end
end

local function CreatePieceCheckmark(parent, size, ox, oy)
	if not CHECKMARK_ATLAS then return nil end
	local c = parent:CreateTexture(nil, "OVERLAY")
	c:SetSize(size, size)
	c:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", ox or 0, oy or 0)
	c:SetAtlas(CHECKMARK_ATLAS)
	c:SetVertexColor(0.25, 0.9, 0.35)
	c:Hide()
	return c
end

local function UpdateDetails()
	local d = panel.Details
	local set = selectedSet
	for _, b in ipairs(d.Pieces) do b:Hide() end
	if not set then
		d.Name:SetText("")
		d.Label:SetText("")
		d.ChestToggle:Hide()
		if d.PartialNote then d.PartialNote:Hide() end
		SetPreviewLoading(false, true)
		panel.Model:Hide()
		if panel.Scene then panel.Scene:Hide() end
		return
	end
	panel.Model:SetShown(not panel.actor)
	if panel.Scene then panel.Scene:SetShown(panel.actor ~= nil) end
	local have, total = EnsureSetProgress(set)
	d.Name:SetText(set.name)
	local nameColor = NameColor(have, total)
	d.Name:SetTextColor(nameColor[1], nameColor[2], nameColor[3])
	d.Label:SetFormattedText("%d/%d %s", have, total, COLLECTED or "Collected")
	local labelColor = (total > 0 and have >= total) and COLOR_ALL or COLOR_SOME
	d.Label:SetTextColor(labelColor[1], labelColor[2], labelColor[3])
	local choice = SetHasChestChoice(set)
	d.ChestToggle:SetShown(choice)
	if choice then
		d.ChestToggle:SetText(ChestStyle() == "robe" and "Showing: Robe" or "Showing: Tunic")
	end

	-- Default item icons spaced evenly across the icon band.
	local size, space = 30, 37
	local shownPieces = {}
	for _, piece in ipairs(set.pieces) do
		if PieceAvailable(piece) then shownPieces[#shownPieces + 1] = piece end
	end
	local count = #shownPieces
	for i, piece in ipairs(shownPieces) do
		local b = d.Pieces[i]
		if not b then
			b = CreateFrame("Button", nil, d)
			b:SetSize(size, size)
			b.Icon = b:CreateTexture(nil, "BORDER")
			b.Icon:SetAllPoints()
			b.Check = CreatePieceCheckmark(b, 12, 2, -2)
			b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
			local hl = b:GetHighlightTexture()
			if hl then hl:SetAllPoints(b.Icon) end
			b:SetScript("OnEnter", ShowPieceTooltip)
			-- Blizzard's Tab key cycling of the tooltip calls this.
			b.RefreshAppearanceTooltip = ShowPieceTooltip
			b:SetScript("OnLeave", function(self) HidePieceTooltip(self, true) end)
			b:SetScript("OnHide", function(self) HidePieceTooltip(self, GameTooltip:IsOwned(self)) end)
			b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
			b:SetScript("OnClick", function(self, mouseButton)
				if mouseButton == "RightButton" then
					-- Same as the Appearances tab: uncollected pieces only.
					if self.piece and not PieceCollected(self.piece) then
						OpenPieceMenu(self, self.itemID)
					end
					return
				end
				local link = ItemLink(self.itemID)
				if IsModifiedClick("CHATLINK") then
					ChatEdit_InsertLink(link)
				elseif IsModifiedClick("DRESSUP") then
					DressUpItemLink(link)
				end
			end)
			d.Pieces[i] = b
		end
		local itemID = PieceItem(piece)
		b.itemID = itemID
		b.piece = piece
		b.Icon:SetTexture(C_Item.GetItemIconByID(itemID))
		local collected = PieceCollected(piece)
		b.Icon:SetDesaturated(not collected)
		b.Icon:SetAlpha(collected and 1 or 0.42)
		SetPieceCheckmark(b.Check, collected)
		b:ClearAllPoints()
		b:SetPoint("TOP", d, "TOP", -math.floor((count - 1) * space / 2) + (i - 1) * space, -95)
		b:Show()
	end
	DressModel()
end

-- List (left side) ------------------------------------------------------------

local function InitRow(button, set)
	if not button.Name then
		button:SetHeight(24)
		button.Selected = button:CreateTexture(nil, "BORDER")
		button.Selected:SetPoint("TOPLEFT", 1, -1)
		button.Selected:SetPoint("BOTTOMRIGHT", -1, 1)
		if SELECTED_ROW_ATLAS then
			button.Selected:SetAtlas(SELECTED_ROW_ATLAS)
		else
			if button.Selected.SetGradient and CreateColor then
				button.Selected:SetColorTexture(1, 1, 1, 1)
				button.Selected:SetGradient("HORIZONTAL", CreateColor(0.85, 0.65, 0.15, 0.36), CreateColor(0.85, 0.65, 0.15, 0.06))
			else
				button.Selected:SetColorTexture(0.85, 0.65, 0.15, 0.25)
			end
			button.SelectedBar = button:CreateTexture(nil, "ARTWORK")
			button.SelectedBar:SetPoint("TOPLEFT", 1, -2)
			button.SelectedBar:SetPoint("BOTTOMLEFT", 1, 2)
			button.SelectedBar:SetWidth(2)
			button.SelectedBar:SetColorTexture(1, 0.82, 0.2, 0.95)
		end

		local hl = button:CreateTexture(nil, "HIGHLIGHT")
		hl:SetPoint("TOPLEFT", 1, -1)
		hl:SetPoint("BOTTOMRIGHT", -1, 1)
		hl:SetBlendMode("ADD")
		if HOVER_ROW_ATLAS then
			hl:SetAtlas(HOVER_ROW_ATLAS)
			hl:SetAlpha(0.7)
		elseif hl.SetGradient and CreateColor then
			hl:SetColorTexture(1, 1, 1, 1)
			hl:SetGradient("HORIZONTAL", CreateColor(1, 0.9, 0.65, 0.16), CreateColor(1, 0.9, 0.65, 0.02))
		else
			hl:SetColorTexture(1, 1, 1, 0.1)
		end

		if CHECKMARK_ATLAS then
			button.Check = button:CreateTexture(nil, "ARTWORK")
			button.Check:SetSize(12, 12)
			button.Check:SetPoint("LEFT", 6, 0)
			button.Check:SetAtlas(CHECKMARK_ATLAS)
			button.Check:SetVertexColor(0.25, 0.9, 0.35)
		end
		button.Count = button:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
		button.Count:SetPoint("RIGHT", -8, 0)
		button.Name = button:CreateFontString(nil, "ARTWORK", "GameFontNormal")
		button.Name:SetPoint("LEFT", CHECKMARK_ATLAS and 22 or 10, 0)
		button.Name:SetPoint("RIGHT", button.Count, "LEFT", -6, 0)
		button.Name:SetJustifyH("LEFT")
		button.Name:SetWordWrap(false)
		button:SetScript("OnClick", function(self)
			-- Ctrl-click: the whole set in the dressing room.
			if IsModifiedClick("DRESSUP") and not InCombatLockdown() then
				for i, piece in ipairs(self.set.pieces) do
					local link = ItemLink(PieceItem(piece))
					if i == 1 and DressUpFrame and DressUpFrame:IsShown() and DressUpFrame.ModelScene then
						local actor = DressUpFrame.ModelScene:GetPlayerActor()
						if actor then pcall(actor.Undress, actor) end
					end
					DressUpItemLink(link)
				end
			end
			selectedSet = self.set
			selectedSet.redressCount = 0
			-- Diagnostic: what the game says about every item of the clicked set (debug mode only).
			local db = ns.GetDB()
			if db and db.debug then
				local out = { self.set.name .. " (" .. self.set.id .. ")" }
				for _, piece in ipairs(self.set.pieces) do
					for _, itemID in ipairs(piece) do
						local okI, appearanceID, sourceID = pcall(C_TransmogCollection.GetItemInfo, itemID)
						local inList, info = false, nil
						if okI and appearanceID then
							local okA, list = pcall(C_TransmogCollection.GetAllAppearanceSources, appearanceID)
							for _, src in ipairs(okA and list or {}) do if src == sourceID then inList = true end end
						end
						if okI and sourceID then
							local okS, si = pcall(C_TransmogCollection.GetSourceInfo, sourceID)
							info = okS and si
						end
						out[#out + 1] = ("%d %s app %s src %s inList %s valid %s canCollect %s type %s"):format(itemID,
							tostring(C_Item.GetItemNameByID(itemID)), tostring(okI and appearanceID), tostring(okI and sourceID),
							tostring(inList), tostring(info and info.isValidSourceForPlayer), tostring(info and info.playerCanCollect),
							tostring(info and info.sourceType))
					end
				end
				-- And the raw data for the set, before any filtering.
				for _, raw in ipairs(ns.SETS or {}) do
					if raw[1] == self.set.id then
						for _, rawPiece in ipairs(raw[3]) do
							for _, itemID in ipairs(rawPiece) do
								local inst = C_Item.GetItemInfoInstant(itemID)
								local okI, app = pcall(C_TransmogCollection.GetItemInfo, itemID)
								out[#out + 1] = ("raw %d instant %s app %s sod %s cached %s"):format(itemID, tostring(inst),
									tostring(okI and app), tostring(IsSoDID(itemID)), tostring(C_Item.IsItemDataCachedByID(itemID)))
							end
						end
					end
				end
				db.setItemDumps = db.setItemDumps or {}
				table.insert(db.setItemDumps, 1, out)
				while #db.setItemDumps > 4 do table.remove(db.setItemDumps) end
			end
			panel:Refresh()
		end)
	end
	button.set = set
	local selected = (set == selectedSet)
	local complete = (set.total or 0) > 0 and (set.have or 0) >= set.total
	local color = SetColor(set.have, set.total)
	button.Name:SetText(set.name)
	if selected then
		button.Name:SetTextColor(1, 1, 1)
	else
		local nameColor = NameColor(set.have, set.total)
		button.Name:SetTextColor(nameColor[1], nameColor[2], nameColor[3])
	end
	button.Count:SetFormattedText("%d/%d", set.have, set.total)
	button.Count:SetTextColor(color[1], color[2], color[3])
	if button.Check then button.Check:SetShown(complete) end
	button.Selected:SetShown(selected)
	if button.SelectedBar then button.SelectedBar:SetShown(selected) end
end

local function CreateFilterMenu(dd)
	dd:SetupMenu(function(_, root)
		root:SetTag("MENU_FOREVER_APPEARANCE_BROWSER_SETS")
		local s = Settings()
		local function Toggle(key) s[key] = not s[key]; panel:Refresh() end
		root:CreateCheckbox(COLLECTED or "Collected", function() return s.collected end, Toggle, "collected")
		root:CreateCheckbox("Partly Collected", function() return s.partial end, Toggle, "partial")
		root:CreateCheckbox(NOT_COLLECTED or "Not Collected", function() return s.uncollected end, Toggle, "uncollected")
	end)
end

-- Armor type dropdown, in the same spot as the one on the Items tab.
local function ArmorLabel(key)
	if key == "other" then return WEAPON or "Weapons" end
	for _, t in ipairs(ns.ARMOR_TYPES) do
		if t.key == key then return t.label() end
	end
	return "All Armor Types"
end

local function ValidateArmor()
	local s = Settings()
	if s.armor ~= "all" and (s.armor == "other" or not SetsArmorAllowed(s.armor)) then
		s.armor = "all"
	end
end

local function CreateArmorDropdown(frame)
	local dd = CreateFrame("DropdownButton", nil, frame, "WowStyle1DropdownTemplate")
	dd:SetWidth(140)
	dd:SetPoint("TOPRIGHT", frame.ItemsCollectionFrame or frame, "TOPRIGHT", -25, -15)
	dd:SetSelectionText(function() return ArmorLabel(Settings().armor) end)
	dd:SetupMenu(function(_, root)
		root:SetTag("MENU_FOREVER_APPEARANCE_BROWSER_SETS_ARMOR")
		local s = Settings()
		local function IsArmor(key) return s.armor == key end
		local function SetArmor(key) s.armor = key; panel:Refresh() end
		root:CreateRadio("All Armor Types", IsArmor, SetArmor, "all")
		for _, t in ipairs(ns.ARMOR_TYPES) do
			if SetsArmorAllowed(t.key) then
				root:CreateRadio(t.label(), IsArmor, SetArmor, t.key)
			end
		end
	end)
	dd:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetText(ARMOR or "Armor")
		GameTooltip:Show()
	end)
	dd:SetScript("OnLeave", GameTooltip_Hide)
	return dd
end

local function HideTopCornerDecorations(bg)
	if not bg then return end
	local nsFrame = bg.NineSlice
	local function StripFrame(f)
		for _, region in ipairs({ f:GetRegions() }) do
			if region.GetObjectType and region:GetObjectType() == "Texture" then
				local atlas = region.GetAtlas and region:GetAtlas()
				local tex = region.GetTexture and region:GetTexture()
				local isInset = (type(atlas) == "string" and (atlas:find("InsetFrame", 1, true) or atlas:find("UI%-Frame")))
					or (type(tex) == "string" and (tex:find("InsetFrame", 1, true) or tex:find("UI%-Frame") or tex:find("Border", 1, true)))
				if not isInset and region:GetNumPoints() > 0 then
					local point, _, relPoint = region:GetPoint(1)
					local isTopCorner = point == "TOPLEFT" or point == "TOPRIGHT" or relPoint == "TOPLEFT" or relPoint == "TOPRIGHT"
					if isTopCorner then
						local isCornerAtlas = type(atlas) == "string" and (
							atlas:find("collections%-background%-corner")
							or atlas:find("collections%-background%-fil")
						)
						local w, h = region:GetSize()
						local looksLikeCorner = region:GetNumPoints() == 1 and w and h and w >= 28 and w <= 160 and h >= 28 and h <= 160
						if isCornerAtlas or (looksLikeCorner and atlas == nil) then
							region:SetAlpha(0)
							region:Hide()
						end
					end
				end
			end
		end
	end
	StripFrame(bg)
	for _, child in ipairs({ bg:GetChildren() }) do
		if child ~= nsFrame then StripFrame(child) end
	end
end

local function CreatePanel(frame)
	local p = CreateFrame("Frame", nil, frame)
	p:Hide()
	-- Match the Items tab's outer frame so Class/View/Armor controls sit inside it.
	p.ArmorDropdown = CreateArmorDropdown(frame)
	p.ArmorDropdown:Hide()
	if frame.ItemsCollectionFrame then
		p:SetAllPoints(frame.ItemsCollectionFrame)
	else
		p:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -60)
		p:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -6, 5)
	end

	-- Shared outer backdrop for both Grid and List view, styled like the Items tab.
	p.Bg = CreateFrame("Frame", nil, p, "CollectionsBackgroundTemplate")
	p.Bg:SetAllPoints()
	HideTopCornerDecorations(p.Bg)

	p.LeftInset = CreateFrame("Frame", nil, p, "InsetFrameTemplate")
	p.LeftInset:SetWidth(260)
	p.LeftInset:SetPoint("TOPLEFT", p, "TOPLEFT", 10, -46)
	p.LeftInset:SetPoint("BOTTOMLEFT", p, "BOTTOMLEFT", 10, 10)
	if p.LeftInset.Bg then p.LeftInset.Bg:SetVertexColor(0.18, 0.18, 0.2, 0.92) end
	local listFill = p.LeftInset:CreateTexture(nil, "BACKGROUND")
	listFill:SetPoint("TOPLEFT", 3, -3)
	listFill:SetPoint("BOTTOMRIGHT", -3, 3)
	listFill:SetColorTexture(0.05, 0.05, 0.06, 0.6)

	p.RightInset = CreateFrame("Frame", nil, p, "InsetFrameTemplate")
	p.RightInset:SetPoint("TOPLEFT", p.LeftInset, "TOPRIGHT", 10, 0)
	p.RightInset:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", -10, 10)
	if p.RightInset.Bg then p.RightInset.Bg:Hide() end
	for _, region in ipairs({ p.RightInset:GetRegions() }) do
		if region.GetObjectType and region:GetObjectType() == "Texture" and region:GetDrawLayer() == "BACKGROUND" then
			region:Hide()
		end
	end

	p.SearchBox = CreateFrame("EditBox", nil, p, "SearchBoxTemplate")
	p.SearchBox:SetSize(145, 20)
	p.SearchBox:SetPoint("TOPLEFT", p, "TOPLEFT", 19, -9)
	p.SearchBox:SetAutoFocus(false)
	local searchToken = 0
	p.SearchBox:HookScript("OnTextChanged", function(self)
		searchToken = searchToken + 1
		local text = self:GetText()
		if not text or text == "" then
			p:Refresh()
			return
		end
		local token = searchToken
		C_Timer.After(0.12, function()
			if token == searchToken then p:Refresh() end
		end)
	end)

	p.Filter = CreateFrame("DropdownButton", nil, p, "WowStyle1FilterDropdownTemplate")
	p.Filter:SetPoint("LEFT", p.SearchBox, "RIGHT", 6, 0)
	p.Filter:SetWidth(80)
	if p.Filter.Text then p.Filter.Text:SetText(FILTER or "Filter") end
	CreateFilterMenu(p.Filter)
	if p.Filter.SetIsDefaultCallback then
		p.Filter:SetIsDefaultCallback(function()
			local s = Settings()
			return s.collected and s.partial and s.uncollected
		end)
		p.Filter:SetDefaultCallback(function()
			local s = Settings()
			s.collected, s.partial, s.uncollected = true, true, true
			p:Refresh()
		end)
	end

	p.ScrollBox = CreateFrame("Frame", nil, p, "WowScrollBoxList")
	p.ScrollBox:SetPoint("TOPLEFT", p.LeftInset, "TOPLEFT", 5, -6)
	p.ScrollBox:SetPoint("BOTTOMRIGHT", p.LeftInset, "BOTTOMRIGHT", -20, 6)
	p.ScrollBar = CreateFrame("EventFrame", nil, p, "MinimalScrollBar")
	p.ScrollBar:SetPoint("TOPLEFT", p.ScrollBox, "TOPRIGHT", 6, 0)
	p.ScrollBar:SetPoint("BOTTOMLEFT", p.ScrollBox, "BOTTOMRIGHT", 6, 0)
	local view = CreateScrollBoxListLinearView()
	view:SetElementExtent(24)
	if view.SetPadding then view:SetPadding(2, 2, 2, 2, 2) end
	view:SetElementInitializer("Button", InitRow)
	ScrollUtil.InitScrollBoxListWithScrollBar(p.ScrollBox, p.ScrollBar, view)

	local model = CreateFrame("DressUpModel", nil, p)
	model:SetPoint("TOPLEFT", p.RightInset, "TOPLEFT", 3, -90) -- below the name and icons
	model:SetPoint("BOTTOMRIGHT", p.RightInset, "BOTTOMRIGHT", -4, 3)
	model:SetFrameLevel(p.RightInset:GetFrameLevel() + 2)
	if model.SetAutoDress then model:SetAutoDress(false) end
	model:SetUnit("player", false)
	if model.SetLight and CreateVector3D and CreateColor then
		model:SetLight(true, { omnidirectional = false, point = CreateVector3D(-1, 0, 0), ambientIntensity = 0.7,
			ambientColor = CreateColor(0.7, 0.7, 0.7), diffuseIntensity = 0.6, diffuseColor = CreateColor(1, 1, 1) })
	end
	if model.SetKeepModelOnHide then model:SetKeepModelOnHide(false) end
	model:EnableMouse(true)
	model:EnableMouseWheel(true)
	model:SetScript("OnMouseDown", function(self) self.dragX = GetCursorPosition() end)
	model:SetScript("OnMouseUp", function(self) self.dragX = nil end)
	model:SetScript("OnUpdate", function(self)
		if not self.dragX then return end
		local x = GetCursorPosition()
		self:SetFacing(self:GetFacing() + (x - self.dragX) * 0.02)
		self.dragX = x
	end)
	model:SetScript("OnMouseWheel", function(self, delta)
		self.zoom = math.max(0, math.min(0.8, (self.zoom or 0) + delta * 0.1))
		if self.SetPortraitZoom then self:SetPortraitZoom(self.zoom) end
	end)
	model:SetScript("OnModelLoaded", function(self)
		if self.dressedSet and not panel.actor then ApplyPieces(self, self.dressedSet) end
	end)
	p.Model = model

	-- Preferred: a model scene with the player actor, like the dressing room,
	-- which draws Forever's items reliably. The plain model is the fallback.
	local okScene, scene = pcall(CreateFrame, "ModelScene", nil, p, "PanningModelSceneMixinTemplate")
	if okScene and scene then
		scene:SetAllPoints(model)
		scene:SetFrameLevel(model:GetFrameLevel())
		scene:Hide()
		p.Scene = scene
	end
	function p:ReloadCharacter()
		-- Closing and reopening the window is what makes a set show, so hide
		-- and show the model frame and load the character again.
		if self.actor then
			local set = self.actor.dressedSet
			self.Scene:Hide()
			self.Scene:Show()
			self:SetupActor()
			if self.actor then self.actor.dressedSet = set end
		else
			self.Model:Hide()
			self.Model:Show()
			self.Model:SetUnit("player", false)
		end
	end
	function p:SetupActor()
		self.actor = nil
		if not self.Scene then return end
		local ok = pcall(self.Scene.TransitionToModelSceneID, self.Scene, 290,
			CAMERA_TRANSITION_TYPE_IMMEDIATE, CAMERA_MODIFICATION_TYPE_DISCARD, true)
		local actor = ok and self.Scene:GetPlayerActor()
		if actor and pcall(actor.SetModelByUnit, actor, "player", true, false, false, true) then
			if actor.SetAnimationBlendOperation and Enum.ModelBlendOperation then
				actor:SetAnimationBlendOperation(Enum.ModelBlendOperation.None)
			end
			self.actor = actor
		end
	end

	local d = CreateFrame("Frame", nil, p)
	d:SetPoint("TOPLEFT", p.RightInset, "TOPLEFT", 0, -3)
	d:SetPoint("BOTTOMRIGHT", p.RightInset, "BOTTOMRIGHT", -3, 2)
	d:SetFrameLevel(math.max(model:GetFrameLevel(), scene and scene:GetFrameLevel() or 0) + 5)
	-- Blizzard's backdrop for the top: fades the model out under the name and
	-- puts a band behind the item icons.
	d.ModelFade = d:CreateTexture(nil, "BACKGROUND")
	d.ModelFade:SetAtlas("transmog-set-model-cutoff-fade")
	d.ModelFade:SetHeight(178)
	d.ModelFade:SetPoint("TOPLEFT", 2, 0)
	d.ModelFade:SetPoint("TOPRIGHT")
	d.IconRow = d:CreateTexture(nil, "BORDER")
	d.IconRow:SetAtlas("transmog-set-iconrow-background", true)
	d.IconRow:SetPoint("TOP", 0, -78)
	d.Name = d:CreateFontString(nil, "ARTWORK", "Fancy24Font")
	d.Name:SetPoint("TOP", 0, -37)
	d.Name:SetTextColor(1, 0.82, 0)
	d.Name:SetShadowOffset(1, -1)
	d.Name:SetWidth(380)
	d.Name:SetWordWrap(false)
	d.Label = d:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	d.Label:SetPoint("TOP", 0, -63)
	d.PartialNote = d:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
	d.PartialNote:SetPoint("TOP", 0, -134)
	d.PartialNote:SetWidth(380)
	d.PartialNote:SetJustifyH("CENTER")
	d.PartialNote:SetWordWrap(true)
	d.PartialNote:SetTextColor(1, 0.78, 0.28)
	d.PartialNote:SetText("This set contains items not yet available in the game. It may take longer to load.")
	d.PartialNote:SetAlpha(0)
	d.PartialNote:Hide()
	local noteFadeIn = d.PartialNote:CreateAnimationGroup()
	local noteFadeAnim = noteFadeIn:CreateAnimation("Alpha")
	noteFadeAnim:SetFromAlpha(0)
	noteFadeAnim:SetToAlpha(1)
	noteFadeAnim:SetDuration(0.3)
	noteFadeAnim:SetSmoothing("IN_OUT")
	noteFadeIn:SetScript("OnFinished", function() d.PartialNote:SetAlpha(1) end)
	d.PartialNote.fadeIn = noteFadeIn
	d.Pieces = {}
	d.Spinner = ns.CreateSpinner(d, 52, model)
	if d.Spinner.dim then d.Spinner.dim:Hide() end
	d.Spinner:SetPoint("CENTER", model, "CENTER", 0, 8)
	d.SpinnerLabel = d.Spinner:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	d.SpinnerLabel:SetPoint("TOP", d.Spinner, "BOTTOM", 0, -6)
	d.SpinnerLabel:SetText("Loading set...")
	-- Robe / tunic switch, for sets that have both.
	d.ChestToggle = CreateFrame("Button", nil, d, "UIPanelButtonTemplate")
	d.ChestToggle:SetSize(130, 22)
	d.ChestToggle:SetPoint("BOTTOM", 0, 16)
	d.ChestToggle:Hide()
	d.ChestToggle:SetScript("OnClick", function()
		local db = ns.GetDB()
		db.sets = db.sets or {}
		db.sets.chestStyle = (ChestStyle() == "robe") and "tunic" or "robe"
		p:Refresh()
		DressModel(true)
	end)
	d.ChestToggle:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:SetText("This set has a robe and a tunic.")
		GameTooltip:AddLine("Click to switch which one is shown.", 1, 1, 1)
		GameTooltip:Show()
	end)
	d.ChestToggle:SetScript("OnLeave", GameTooltip_Hide)
	p.Details = d

	-- Grid view --------------------------------------------------------------
	-- Each set on its own (otherwise naked) character, 4 x 2 per page.
	local GRID_COLS, GRID_ROWS = 4, 2
	local PER_PAGE = GRID_COLS * GRID_ROWS
	local grid = CreateFrame("Frame", nil, p)
	grid:SetPoint("TOPLEFT")
	grid:SetPoint("BOTTOMRIGHT")
	grid:Hide()
	grid.page = 1
	grid.cells = {}
	p.Grid = grid

	local function CellLoaded(cell, t0)
		local elapsed = GetTime() - t0
		if elapsed < 0.25 then return false end
		if cell.actor and cell.actor.IsLoaded then
			local ok, loaded = pcall(cell.actor.IsLoaded, cell.actor)
			if ok and not loaded and elapsed < 10 then return false end
		end
		return true
	end
	local function DressCell(cell)
		local set = cell.set
		cell.token = (cell.token or 0) + 1
		local token = cell.token
		if cell.actor and cell.actor.Undress then pcall(cell.actor.Undress, cell.actor) end
		if not set then
			cell.Scene:Hide()
			cell.Scene:SetAlpha(1)
			if cell.Spinner then ns.SetSpinnerActive(cell.Spinner, false) end
			return
		end
		cell.Scene:Show()
		cell.Scene:SetAlpha(0)
		if cell.Spinner then ns.SetSpinnerActive(cell.Spinner, true) end
		pcall(cell.Scene.TransitionToModelSceneID, cell.Scene, 290,
			CAMERA_TRANSITION_TYPE_IMMEDIATE, CAMERA_MODIFICATION_TYPE_DISCARD, true)
		local actor = cell.Scene:GetPlayerActor()
		cell.actor = nil
		if not (actor and pcall(actor.SetModelByUnit, actor, "player", true, false, false, true)) then
			cell.Scene:SetAlpha(1)
			if cell.Spinner then ns.SetSpinnerActive(cell.Spinner, false) end
			return
		end
		cell.actor = actor
		local t0 = GetTime()
		local function Wait()
			if cell.token ~= token or not grid:IsShown() then return end
			if not CellLoaded(cell, t0) then C_Timer.After(0.05, Wait) return end
			local allCached = true
			for _, piece in ipairs(set.pieces) do
				if not C_Item.IsItemDataCachedByID(PieceItem(piece)) then allCached = false break end
			end
			for _, delay in ipairs({ 0, 0.3, 1 }) do
				C_Timer.After(delay, function()
					if cell.token == token and grid:IsShown() then ApplyPieces(actor, set) end
				end)
			end
			C_Timer.After(allCached and 0.08 or 0.3, function()
				if cell.token == token then
					cell.Scene:SetAlpha(1)
					if cell.Spinner then ns.SetSpinnerActive(cell.Spinner, false) end
				end
			end)
		end
		Wait()
	end
	p.DressCell = DressCell

	for i = 1, PER_PAGE do
		local cell = CreateFrame("Button", nil, grid)
		-- Card styled like the Items tab's appearance tiles; name and count below.
		cell.Card = CreateFrame("Frame", nil, cell)
		cell.Card:SetPoint("CENTER")
		cell.Card:SetSize(1, 1) -- set in grid:Layout
		-- Black behind the model, as on the Items tab (the border art adds the rest).
		cell.Bg = cell.Card:CreateTexture(nil, "BACKGROUND")
		cell.Bg:SetAllPoints()
		cell.Bg:SetColorTexture(0, 0, 0, 1)
		cell.Scene = CreateFrame("ModelScene", nil, cell.Card, "PanningModelSceneMixinTemplate")
		cell.Scene:SetPoint("TOPLEFT", 4, -4)
		cell.Scene:SetPoint("BOTTOMRIGHT", -4, 42)
		cell.Scene:EnableMouse(false)
		cell.Scene:EnableMouseWheel(false)
		local over = CreateFrame("Frame", nil, cell.Card)
		over:SetAllPoints()
		over:SetFrameLevel(cell.Scene:GetFrameLevel() + 5)
		cell.Border = over:CreateTexture(nil, "OVERLAY")
		cell.Border:SetAtlas("transmog-wardrobe-border-uncollected")

		cell.Highlight = over:CreateTexture(nil, "OVERLAY", nil, 2)
		cell.Highlight:SetAtlas("transmog-wardrobe-border-highlighted")
		cell.Highlight:SetBlendMode("ADD")

		cell.Highlight:Hide()
		-- Above the border, whose edges are shaded.
		cell.Name = over:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		cell.Name:SetDrawLayer("OVERLAY", 3)
		cell.Name:SetPoint("BOTTOMLEFT", 8, 26)
		cell.Name:SetPoint("BOTTOMRIGHT", -8, 26)
		cell.Name:SetWordWrap(false)
		cell.Count = over:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		cell.Count:SetDrawLayer("OVERLAY", 3)
		cell.Count:SetPoint("BOTTOM", 0, 12)
		cell.Spinner = ns.CreateSpinner(over, 46, cell.Card)
		cell.Spinner:SetPoint("CENTER", cell.Scene, "CENTER")
		cell:SetScript("OnClick", function(self)
			if not self.set then return end
			if IsModifiedClick("DRESSUP") then
				if InCombatLockdown() then
					UIErrorsFrame:AddMessage("Can't open dressing room in combat.", 1, 0.1, 0.1)
					return
				end
				for i, piece in ipairs(self.set.pieces) do
					local link = ItemLink(PieceItem(piece))
					if i == 1 and DressUpFrame and DressUpFrame:IsShown() and DressUpFrame.ModelScene then
						local actor = DressUpFrame.ModelScene:GetPlayerActor()
						if actor then pcall(actor.Undress, actor) end
					end
					DressUpItemLink(link)
				end
				return
			end
			-- Open the set in the list view, with its pieces.
			selectedSet = self.set
			selectedSet.redressCount = 0
			Settings().view = "list"
			p:ApplyView()
			p:Refresh()
			if p.ScrollBox.ScrollToElementDataByPredicate then
				local set = self.set
				pcall(p.ScrollBox.ScrollToElementDataByPredicate, p.ScrollBox, function(data) return data == set end,
					ScrollBoxConstants.AlignCenter)
			end
		end)
		cell:SetScript("OnEnter", function(self)
			if not self.set then return end
			self.Highlight:Show()
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(self.set.name)
			GameTooltip:AddLine(("%d/%d %s"):format(self.set.have or 0, self.set.total or 0, COLLECTED or "Collected"), 1, 1, 1)
			GameTooltip:AddLine("Click to see the pieces. Ctrl-click for the dressing room.", 0.6, 0.6, 0.6)
			GameTooltip:Show()
		end)
		cell:SetScript("OnLeave", function(self)
			self.Highlight:Hide()
			GameTooltip_Hide()
		end)
		grid.cells[i] = cell
	end

	grid.Prev = CreateFrame("Button", nil, grid)
	grid.Prev:SetSize(32, 32)
	grid.Prev:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Up")
	grid.Prev:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Down")
	grid.Prev:SetDisabledTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Disabled")
	grid.Next = CreateFrame("Button", nil, grid)
	grid.Next:SetSize(32, 32)
	grid.Next:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up")
	grid.Next:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Down")
	grid.Next:SetDisabledTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Disabled")
	grid.PageText = grid:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	grid.PageText:SetPoint("BOTTOM", 0, 14)
	grid.Prev:SetPoint("RIGHT", grid.PageText, "LEFT", -10, 0)
	grid.Next:SetPoint("LEFT", grid.PageText, "RIGHT", 10, 0)
	local function Turn(delta)
		grid.page = grid.page + delta
		p:Refresh()
	end
	grid.Prev:SetScript("OnClick", function() Turn(-1) end)
	grid.Next:SetScript("OnClick", function() Turn(1) end)
	grid:EnableMouseWheel(true)
	grid:SetScript("OnMouseWheel", function(_, delta) Turn(delta > 0 and -1 or 1) end)

	-- The Items tab tiles are 78x104 with the border and highlight art at their
	-- own size around them; scale both the same way for these bigger cards.
	local function SizeArt(tex, card, info, yOffset)
		local cw, ch = card:GetSize()
		local sx, sy = cw / 78, ch / 104
		tex:ClearAllPoints()
		if info and info.width and info.width > 0 then
			tex:SetSize(info.width * sx, info.height * sy)
			tex:SetPoint("CENTER", card, "CENTER", 0, (yOffset or 0) * sy)
		else
			tex:SetPoint("TOPLEFT", card, "TOPLEFT", -9 * sx, 9 * sy)
			tex:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", 9 * sx, -9 * sy)
		end
	end

	function grid:Layout(force)
		-- Keep clear of the top controls and the frame's ornate border, like the Items tab grid.
		local padX, padTop, padBottom = 10, 48, 40
		local w, h = self:GetWidth() - padX * 2, self:GetHeight() - padTop - padBottom
		if w <= 0 or h <= 0 then return end
		if not force and self.layoutW == w and self.layoutH == h then return end
		self.layoutW, self.layoutH = w, h
		local getAtlas = C_Texture and C_Texture.GetAtlasInfo
		local borderInfo = getAtlas and getAtlas("transmog-wardrobe-border-collected")
		local hlInfo = getAtlas and getAtlas("transmog-wardrobe-border-highlighted")
		local fx = (borderInfo and borderInfo.width and borderInfo.width > 0) and (78 / borderInfo.width) or 0.85
		local fy = (borderInfo and borderInfo.height and borderInfo.height > 0) and (104 / borderInfo.height) or 0.85
		local cw, ch = w / GRID_COLS, h / GRID_ROWS
		-- The art has see-through edges, so neighbours may overlap a little.
		local cardW, cardH = (cw + 14) * fx, (ch + 14) * fy
		for i, cell in ipairs(self.cells) do
			local col, row = (i - 1) % GRID_COLS, math.floor((i - 1) / GRID_COLS)
			cell:SetSize(cw, ch)
			cell:ClearAllPoints()
			cell:SetPoint("TOPLEFT", padX + col * cw, -(padTop + row * ch))
			if cardW > 0 and cardH > 0 then
				cell.Card:SetSize(cardW, cardH)
				SizeArt(cell.Border, cell.Card, borderInfo, -3)
				SizeArt(cell.Highlight, cell.Card, hlInfo, 0)
			end
		end
	end
	grid:SetScript("OnSizeChanged", function(self) self:Layout(true) end)

	function grid:Update(list)
		self:Layout()
		local pages = math.max(1, math.ceil(#list / PER_PAGE))
		self.page = math.max(1, math.min(self.page, pages))
		self.PageText:SetFormattedText("%d / %d", self.page, pages)
		self.Prev:SetEnabled(self.page > 1)
		self.Next:SetEnabled(self.page < pages)
		local first = (self.page - 1) * PER_PAGE
		for i, cell in ipairs(self.cells) do
			local set = list[first + i]
			cell:SetShown(set ~= nil)
			if set then
				local color = SetColor(set.have or 0, set.total or 0)
				cell.Name:SetText(set.name)
				local nameColor = NameColor(set.have or 0, set.total or 0)
				cell.Name:SetTextColor(nameColor[1], nameColor[2], nameColor[3])
				cell.Count:SetFormattedText("%d/%d", set.have or 0, set.total or 0)
				cell.Count:SetTextColor(color[1], color[2], color[3])
				local done = (set.total or 0) > 0 and (set.have or 0) >= set.total
				cell.Border:SetAtlas(done and "transmog-wardrobe-border-collected" or "transmog-wardrobe-border-uncollected")
			end
			if cell.set ~= set then
				cell.set = set
				cell.redressCount = 0
				if set then
					-- This page's items go first.
					for _, piece in ipairs(set.pieces) do
						local itemID = PieceItem(piece)
						if not C_Item.IsItemDataCachedByID(itemID) then C_Item.RequestLoadItemDataByID(itemID) end
					end
				end
				DressCell(cell)
			end
		end
	end

	local function SetHasItem(set, itemID)
		for _, piece in ipairs(set.pieces) do
			for _, id in ipairs(piece) do
				if id == itemID then return true end
			end
		end
		return false
	end

	-- A piece of a set on this page finished loading: dress that cell again.
	function grid:ItemArrived(itemID)
		if not self:IsShown() then return end
		for _, cell in ipairs(self.cells) do
			local set = cell.set
			if set and not cell.redressPending and (cell.redressCount or 0) < 6 and SetHasItem(set, itemID) then
				cell.redressPending = true
				C_Timer.After(0.5, function()
					cell.redressPending = false
					if cell.set == set then
						cell.redressCount = (cell.redressCount or 0) + 1
						DressCell(cell)
					end
				end)
			end
		end
	end

	-- List / grid switch.
	p.ViewToggle = CreateFrame("Button", nil, p, "UIPanelButtonTemplate")
	p.ViewToggle:SetSize(90, 22)
	p.ViewToggle:SetPoint("RIGHT", p.ArmorDropdown, "LEFT", -10, 0)
	p.ViewToggle:SetScript("OnClick", function()
		local s = Settings()
		s.view = (s.view == "list") and "grid" or "list"
		p:ApplyView()
		p:Refresh()
	end)
	function p:ApplyView()
		local isGrid = Settings().view ~= "list"
		self.ViewToggle:SetText(isGrid and "List View" or "Grid View")
		self.LeftInset:SetShown(not isGrid)
		self.RightInset:SetShown(not isGrid)
		self.ScrollBox:SetShown(not isGrid)
		self.ScrollBar:SetShown(not isGrid)
		self.Details:SetShown(not isGrid)
		if isGrid then
			SetPreviewLoading(false, true)
			self.Model:Hide()
			if self.Scene then self.Scene:Hide() end
		else
			if self.Details then self.Details:SetScript("OnUpdate", nil) end
			previewTargetAlpha = 0
			ApplyPreviewAlpha(0)
			if self.Details and self.Details.Spinner then ns.SetSpinnerActive(self.Details.Spinner, false) end
			self.Model.dressedSet = nil
			if self.actor then self.actor.dressedSet = nil end
			for _, cell in ipairs(grid.cells) do
				cell.set = nil
				if cell.Spinner then ns.SetSpinnerActive(cell.Spinner, false) end
			end
		end
		grid:SetShown(isGrid)
	end

	function p:Refresh()
		if not self:IsShown() then return end
		local list, done, total = BuildList()
		local found = false
		for _, set in ipairs(list) do
			if set == selectedSet then found = true break end
		end
		if not found then selectedSet = list[1] end
		if Settings().view ~= "list" then
			self.Grid:Update(list)
		else
			self.ScrollBox:SetDataProvider(CreateDataProvider(list), ScrollBoxConstants.RetainScrollPosition)
		end
		local bar = frame.progressBar
		if bar then
			if LoadingDone() then
				bar:SetMinMaxValues(0, math.max(total, 1))
				bar:SetValue(done)
				bar.text:SetFormattedText(HEIRLOOMS_PROGRESS_FORMAT or "%d/%d", done, total)
			else
				-- The count still moves while items load; show it once it's final.
				bar:SetMinMaxValues(0, 1)
				bar:SetValue(0)
				bar.text:SetText("Loading sets...")
			end
			bar:SetShown(ns.GetDB().showProgressBar and true or false)
		end
		if Settings().view == "list" then UpdateDetails() end
	end

	-- Refresh again as item data and collection changes arrive.
	local pending = false
	local function SoonRefresh()
		if pending then return end
		pending = true
		C_Timer.After(0.5, function()
			pending = false
			p:Refresh()
		end)
	end
	-- Called by the persistent item-event listener when panel is shown.
	function p:OnItemArrived(itemID)
		self.Grid:ItemArrived(itemID)
		-- A piece of the shown set finished loading after it was dressed.
		-- Apply it directly onto the current actor instead of reloading the character
		-- (reloading would strip already-dressed pieces).
		local set = self.redressSet
		if set and set == selectedSet and not self.redressPending and SetHasItem(set, itemID) then
			self.redressPending = true
			C_Timer.After(0.15, function()
				self.redressPending = false
				local s2 = self.redressSet
				if s2 and s2 == selectedSet and panel:IsShown() then
					s2.redressCount = (s2.redressCount or 0) + 1
					if s2.redressCount <= 12 then
						ApplyPieces(panel.actor or panel.Model, s2)
						UpdatePartialNote()
					end
				end
			end)
		end
		SoonRefresh()
	end
	p:SetScript("OnEvent", function()
		wipe(collectedCache)
		progressVersion = progressVersion + 1
		SoonRefresh()
	end)
	p:SetScript("OnShow", function(self)
		-- Recheck now and then while items are loading, so sets whose items never arrive drop out.
		if self.ticker then self.ticker:Cancel() end
		self.ticker = C_Timer.NewTicker(15, function()
			progressVersion = progressVersion + 1
			self:Refresh()
			if LoadingDone() and self.ticker then
				self.ticker:Cancel()
				self.ticker = nil
			end
		end)
		self:RegisterEvent("TRANSMOG_COLLECTION_UPDATED")
		self:RegisterEvent("TRANSMOG_COLLECTION_SOURCE_ADDED")
		wipe(collectedCache)
		progressVersion = progressVersion + 1
		self.Model.dressedSet = nil
		for _, cell in ipairs(self.Grid.cells) do cell.set = nil end
		self:ApplyView()
		self:SetupActor()
		if self.actor then self.actor.dressedSet = nil end
		self:Refresh()
	end)
	p:SetScript("OnHide", function(self)
		self:UnregisterAllEvents()
		if self.ticker then self.ticker:Cancel(); self.ticker = nil end
		self.dressWaiting = false
		SetPreviewLoading(false, true)
		for _, cell in ipairs(self.Grid.cells) do
			if cell.Spinner then ns.SetSpinnerActive(cell.Spinner, false) end
		end
	end)
	return p
end

-- Tab -------------------------------------------------------------------------

-- Put our widget exactly where Blizzard's own one sits on the Items tab.
-- Blizzard moves these around per tab, so remember where they are on the
-- Items tab and use that spot on the Sets tab too.
local itemsPlacement = {}

local function CapturePlacement(frame)
	for _, key in ipairs({ "SearchBox", "FilterButton", "ClassDropdown" }) do
		local w = frame[key]
		if w and w:GetNumPoints() > 0 then
			local pts = {}
			for i = 1, w:GetNumPoints() do pts[i] = { w:GetPoint(i) } end
			local saved = { points = pts, width = w:GetWidth(), height = w:GetHeight() }
			-- Also where it sits on screen relative to the window, for widgets
			-- anchored to something that moves (the filter button is).
			local l, t, fl, ft = w:GetLeft(), w:GetTop(), frame:GetLeft(), frame:GetTop()
			if l and t and fl and ft then saved.dx, saved.dy, saved.frame = l - fl, t - ft, frame end
			itemsPlacement[key] = saved
		end
	end
end

local function ApplyPlacement(widget, key, absolute)
	local saved = itemsPlacement[key]
	if not widget or not saved then return end
	widget:ClearAllPoints()
	if absolute and saved.dx then
		widget:SetPoint("TOPLEFT", saved.frame, "TOPLEFT", saved.dx, saved.dy)
	else
		for _, pt in ipairs(saved.points) do widget:SetPoint(unpack(pt)) end
	end
	if saved.width and saved.width > 0 then widget:SetWidth(saved.width) end
	if saved.height and saved.height > 0 then widget:SetHeight(saved.height) end
end

local function ShowOurPanel(frame, show)
	if not panel then return end
	panel:SetShown(show)
	if show then
		ApplyPlacement(panel.SearchBox, "SearchBox")
		ApplyPlacement(panel.Filter, "FilterButton", true)
		if not (itemsPlacement.FilterButton and itemsPlacement.FilterButton.dx) then
			panel.Filter:ClearAllPoints()
			panel.Filter:SetPoint("LEFT", panel.SearchBox, "RIGHT", 6, 0)
		end
		ApplyPlacement(frame.ClassDropdown, "ClassDropdown")
		if frame.ClassDropdown and not itemsPlacement.ClassDropdown then
			frame.ClassDropdown:ClearAllPoints()
			frame.ClassDropdown:SetPoint("TOPLEFT", panel, "TOPLEFT", 25, -14)
		end
		-- Armor dropdown (and the List/Grid button left of it) on the class dropdown's row.
		local dd, cd, items = panel.ArmorDropdown, frame.ClassDropdown, frame.ItemsCollectionFrame
		local ct, ch, ft, fr = cd and cd:GetTop(), cd and cd:GetHeight(), frame:GetTop(), frame:GetRight()
		local ir = items and items:GetRight()
		dd:ClearAllPoints()
		if ct and ch and ft and fr and ir then
			dd:SetPoint("TOPRIGHT", frame, "TOPRIGHT", (ir - 25) - fr, (ct - ft) - (ch - dd:GetHeight()) / 2)
		else
			dd:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -25, -14)
		end
		local topLevel = math.max(panel:GetFrameLevel(), panel.Bg:GetFrameLevel(), panel.Details:GetFrameLevel(), panel.Grid:GetFrameLevel()) + 10
		dd:SetFrameLevel(topLevel)
		if panel.ViewToggle then panel.ViewToggle:SetFrameLevel(topLevel) end
		if frame.ClassDropdown then frame.ClassDropdown:SetFrameLevel(topLevel) end
		dd:Show()
		if frame.SetsCollectionFrame then frame.SetsCollectionFrame:Hide() end
		if frame.SearchBox then frame.SearchBox:Hide() end
		if frame.FilterButton then frame.FilterButton:Hide() end
		-- The class dropdown stays where the Items tab has it, and filters sets too.
		if frame.ClassDropdown then frame.ClassDropdown:Show() end
		ValidateArmor()
		panel.ArmorDropdown:GenerateMenu()
	else
		panel.ArmorDropdown:Hide()
		if frame.SearchBox then frame.SearchBox:Show() end
		if frame.ClassDropdown then frame.ClassDropdown:Show() end
		-- In case Blizzard doesn't put it back itself.
		ApplyPlacement(frame.ClassDropdown, "ClassDropdown")
	end
end

local function Install()
	local frame = WardrobeCollectionFrame
	if not frame or frame.ForeverAppearanceBrowserSets or not frame.SetsTab then return end
	frame.ForeverAppearanceBrowserSets = true
	panel = CreatePanel(frame)

	-- Always offer the Sets tab; Blizzard hides it when the game has no sets.
	frame.UpdateTabButtons = function(self)
		self.SetsTab:Show()
		if self.SetsTab.FlashFrame then self.SetsTab.FlashFrame:Hide() end
	end
	frame:UpdateTabButtons()
	hooksecurefunc(frame, "SetTab", function(self, tabID)
		if tabID ~= SETS_TAB then CapturePlacement(self) end
		ShowOurPanel(self, tabID == SETS_TAB)
	end)
	if frame.ItemsCollectionFrame then
		frame.ItemsCollectionFrame:HookScript("OnShow", function() CapturePlacement(frame) end)
	end
	if frame.selectedCollectionTab ~= SETS_TAB then CapturePlacement(frame) end
	ShowOurPanel(frame, frame.selectedCollectionTab == SETS_TAB)
	local function ClassChanged()
		if panel and panel:IsShown() then
			ValidateArmor()
			panel.ArmorDropdown:GenerateMenu()
			panel:Refresh()
		end
	end
	if C_TransmogCollection.SetClassFilter then
		hooksecurefunc(C_TransmogCollection, "SetClassFilter", ClassChanged)
	end
	if C_TransmogSets and C_TransmogSets.SetTransmogSetsClassFilter then
		hooksecurefunc(C_TransmogSets, "SetTransmogSetsClassFilter", ClassChanged)
	end
end

local bgStarted = false
local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:RegisterEvent("PLAYER_ENTERING_WORLD")
loader:RegisterEvent("GET_ITEM_INFO_RECEIVED")
loader:RegisterEvent("ITEM_DATA_LOAD_RESULT")
loader:SetScript("OnEvent", function(_, event, arg1, arg2)
	if event == "ADDON_LOADED" then
		local name = arg1
		if name == "Blizzard_Collections" or (name == ADDON and C_AddOns.IsAddOnLoaded("Blizzard_Collections")) then
			if ns.GetDB() then Install() else C_Timer.After(0, Install) end
		end
	elseif event == "PLAYER_ENTERING_WORLD" then
		if not bgStarted then
			bgStarted = true
			-- Delay slightly after zoning in so login completes first, then cache sets quietly.
			C_Timer.After(4, function()
				PrepareSets()
				RequestPending()
			end)
		end
	elseif event == "ITEM_DATA_LOAD_RESULT" then
		local itemID, success = arg1, arg2
		if success or not itemID then return end
		if not failedOnce[itemID] then
			failedOnce[itemID] = true
			C_Timer.After(10, function()
				if not C_Item.IsItemDataCachedByID(itemID) then
					requestedOnce[itemID] = nil
					pendingItems[itemID] = true
					RequestPending()
				end
			end)
		end
	elseif event == "GET_ITEM_INFO_RECEIVED" then
		local itemID = arg1
		lastArrival = GetTime()
		progressVersion = progressVersion + 1
		if itemID then seenLoaded[itemID] = true; failedOnce[itemID] = nil; retryAt[itemID] = nil end
		local db = ns.GetDB()
		if db and db.sets and db.sets.unavailable and db.sets.unavailable[itemID] then
			db.sets.unavailable[itemID] = nil -- it's in the game after all
		end
		if panel and panel:IsShown() and panel.OnItemArrived then
			panel:OnItemArrived(itemID)
		end
	end
end)
