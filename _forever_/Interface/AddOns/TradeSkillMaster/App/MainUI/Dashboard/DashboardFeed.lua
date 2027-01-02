-- ------------------------------------------------------------------------------ --
--                                TradeSkillMaster                                --
--                          https://tradeskillmaster.com                          --
--    All Rights Reserved - Detailed license information included with addon.     --
-- ------------------------------------------------------------------------------ --

local App = select(2, ...).App
local L = App.Locale.GetTable()
local Money = App:From("LibTSMUtil"):Include("UI.Money")
local TimeFormat = App:From("LibTSMWoW"):Include("UI.TimeFormat")
local TimeUtil = App:From("LibTSMWoW"):Include("UI.TimeUtil")
local Activity = App:From("LibTSMService"):Include("Ledger.Activity")
local Theme = App:From("LibTSMService"):Include("UI.Theme")
local Analytics = App:From("LibTSMService"):Include("Util.Analytics")
local UIElements = App:From("LibTSMUI"):Include("UIElements")
local private = {}
local MAX_NEWS_AGE = 30 * 24 * 60 * 60
local LINE_HEIGHT = 20
local HEADER_HEIGHT = 24
local CARD_PADDING = 8
local ACTIVITY_LINES_TOP = 4 + HEADER_HEIGHT + 4
local NET_HEIGHT = 16
local NEWS_HEIGHT = 96
local LINE_INDENT = 8
local QUANTITY_DIGIT_WIDTH = 8
local LINE_NAMES = {
	[Activity.LINE.EXPIRED] = L["Expired"],
	[Activity.LINE.CANCELLED] = L["Cancelled"],
	[Activity.LINE.PURCHASED] = L["Purchased"],
	[Activity.LINE.SOLD] = L["Sold"],
}
local TEXT_KEYS = { "day", "empty", "title", "content", "player", "time", "net" }
for i = 1, Activity.MAX_LINES do
	tinsert(TEXT_KEYS, "quantity"..i)
	tinsert(TEXT_KEYS, "label"..i)
	tinsert(TEXT_KEYS, "amount"..i)
end

---@alias DashboardFeedRowKind "DAY"|"EMPTY"|"NEWS"|"ACTIVITY"



-- ============================================================================
-- Element Definition
-- ============================================================================

local DashboardFeed = UIElements.Define("DashboardFeed", "FlexList")



-- ============================================================================
-- Meta Class Methods
-- ============================================================================

function DashboardFeed:__init()
	self.__super:__init()
	self._query = nil ---@type DatabaseQuery<ACTIVITY_LOG>!
	self._lineQuery = nil ---@type DatabaseQuery<ACTIVITY_LOG_LINE>!
	self._news = {} ---@type AppInfoNewsEntry[]
	self._emptyText = nil ---@type string!
	self._lastDayIndex = nil ---@type number?
	self._rowKind = {} ---@type DashboardFeedRowKind[]
	self._rowDayStart = {} ---@type table<number,number>
	self._rowDayNet = {} ---@type table<number,number>
	self._rowNews = {} ---@type table<number,AppInfoNewsEntry>
	self._rowActivityId = {} ---@type table<number,number>
	self._rowPlayer = {} ---@type table<number,string>
	self._rowTime = {} ---@type table<number,number>
	self._rowNet = {} ---@type table<number,number>
	self._rowNumLines = {} ---@type table<number,number>
end

function DashboardFeed:Release()
	local query = self._query
	local lineQuery = self._lineQuery
	self._query = nil
	self._lineQuery = nil
	wipe(self._news)
	self:_WipeRows()
	self.__super:Release()
	if query then
		query:Release()
	end
	if lineQuery then
		lineQuery:Release()
	end
end



-- ============================================================================
-- Public Class Methods
-- ============================================================================

---Populates the feed with news entries.
---@param news? AppInfoNewsEntry[] The news entries
---@return self
function DashboardFeed:SetNews(news)
	assert(not self._query and #self._news == 0)
	if news then
		local minTime = App.GetTime() - MAX_NEWS_AGE
		for _, entry in ipairs(news) do
			if entry.timestamp >= minTime then
				tinsert(self._news, entry)
			end
		end
		sort(self._news, private.NewsSortComparator)
	end
	for _, entry in ipairs(self._news) do
		self:_AddDayRowIfNeeded(TimeUtil.Floor(entry.timestamp, "DAY"))
		self._rowNews[self:_AddRow("NEWS")] = entry
	end
	self:_SetNumRowsOrEmpty(L["No recent addon updates"])
	return self
end

---Populates the feed with the results of an activity query.
---@param query DatabaseQuery<ACTIVITY_LOG> The query object
---@return self
function DashboardFeed:SetQuery(query)
	assert(not self._query and #self._news == 0)
	self._query = query
	self._lineQuery = Activity.CreateLineQuery()
	self:_AddQueryUpdatePublisher(query, self:__closure("_HandleQueryUpdate"))
	return self
end



-- ============================================================================
-- Protected Class Methods
-- ============================================================================

---@param dataIndex number
---@return number
function DashboardFeed.__protected:_GetRowHeight(dataIndex)
	local kind = self._rowKind[dataIndex]
	if kind == "ACTIVITY" then
		return ACTIVITY_LINES_TOP + LINE_HEIGHT * self._rowNumLines[dataIndex] + (self._rowNet[dataIndex] ~= 0 and (8 + NET_HEIGHT) or 0) + CARD_PADDING
	elseif kind == "NEWS" then
		return NEWS_HEIGHT
	else
		return LINE_HEIGHT
	end
end

---@param dataIndex number
---@return number
function DashboardFeed.__protected:_GetRowMargin(dataIndex)
	local kind = self._rowKind[dataIndex]
	if kind == "DAY" then
		return dataIndex > 1 and 16 or 0
	elseif kind == "EMPTY" then
		return 0
	else
		return self._rowKind[dataIndex - 1] == "DAY" and 4 or 8
	end
end

---@param row ListRow
function DashboardFeed.__protected:_HandleRowAcquired(row)
	row:SetBackgroundColor("container/low")
	row:SetHighlightEnabled(false)

	local day = row:AddText("day")
	day:TSMSetFont("body/regular/small")
	day:TSMSetTextColor("on/surface")
	day:SetJustifyH("LEFT")
	day:SetAllPoints()

	local empty = row:AddText("empty")
	empty:TSMSetFont("body/regular/x-small")
	empty:TSMSetTextColor("on/surface/low")
	empty:SetJustifyH("CENTER")
	empty:SetAllPoints()

	local newsIcon = row:AddTexture("newsIcon")
	newsIcon:TSMSetTextureAndSize("iconPack.14x14/Popout#on/surface")
	local newsIconOffset = (HEADER_HEIGHT - newsIcon:GetHeight()) / 2
	newsIcon:SetPoint("TOPRIGHT", -CARD_PADDING - 5, -CARD_PADDING - newsIconOffset)
	local title = row:AddText("title")
	title:TSMSetFont("body/medium/p")
	title:TSMSetTextColor("on/surface")
	title:SetJustifyH("LEFT")
	title:SetHeight(HEADER_HEIGHT)
	title:SetPoint("TOPLEFT", CARD_PADDING, -CARD_PADDING)
	title:SetPoint("TOPRIGHT", newsIcon, "TOPLEFT", -8, newsIconOffset)
	local content = row:AddText("content")
	content:TSMSetFont("body/regular/x-small")
	content:SetSpacing(Theme.GetFont("body/regular/x-small"):GetSpacing())
	content:TSMSetTextColor("on/surface")
	content:SetJustifyH("LEFT")
	content:SetWordWrap(true)
	content:SetJustifyV("TOP")
	content:SetPoint("TOPLEFT", CARD_PADDING, -(CARD_PADDING + HEADER_HEIGHT + 4))
	content:SetPoint("BOTTOMRIGHT", -CARD_PADDING, CARD_PADDING)

	local icon = row:AddTexture("icon")
	icon:TSMSetTextureAndSize("iconPack.14x14/Mailing#on/surface")
	local iconOffset = (HEADER_HEIGHT - icon:GetHeight()) / 2
	icon:SetPoint("TOPLEFT", CARD_PADDING, -4 - iconOffset)
	local time = row:AddText("time")
	time:TSMSetFont("body/regular/x-small")
	time:TSMSetTextColor("on/surface")
	time:SetJustifyH("RIGHT")
	time:SetHeight(HEADER_HEIGHT)
	time:SetPoint("TOPRIGHT", -CARD_PADDING, -4)
	local player = row:AddText("player")
	player:TSMSetFont("body/regular/small")
	player:TSMSetTextColor("on/surface")
	player:SetJustifyH("LEFT")
	player:SetHeight(HEADER_HEIGHT)
	player:SetPoint("TOPLEFT", icon, "TOPRIGHT", 4, iconOffset)
	player:SetPoint("TOPRIGHT", time, "TOPLEFT", -8, 0)
	for i = 1, Activity.MAX_LINES do
		local lineOffset = ACTIVITY_LINES_TOP + LINE_HEIGHT * (i - 1)
		local quantity = row:AddText("quantity"..i)
		quantity:TSMSetFont("numeric/regular/small")
		quantity:TSMSetTextColor("on/surface")
		quantity:SetJustifyH("RIGHT")
		quantity:SetHeight(LINE_HEIGHT)
		quantity:SetPoint("TOPLEFT", CARD_PADDING + LINE_INDENT, -lineOffset)
		local amount = row:AddText("amount"..i)
		amount:TSMSetFont("numeric/regular/small")
		amount:TSMSetTextColor("on/surface")
		amount:SetJustifyH("RIGHT")
		amount:SetHeight(LINE_HEIGHT)
		amount:SetPoint("TOPRIGHT", -CARD_PADDING, -lineOffset)
		local label = row:AddText("label"..i)
		label:TSMSetFont("body/regular/small")
		label:TSMSetTextColor("on/surface/low")
		label:SetJustifyH("LEFT")
		label:SetHeight(LINE_HEIGHT)
		label:SetPoint("TOPLEFT", quantity, "TOPRIGHT", 8, 0)
		label:SetPoint("TOPRIGHT", amount, "TOPLEFT", -8, 0)
	end
	local net = row:AddText("net")
	net:TSMSetFont("numeric/regular/x-small")
	net:TSMSetTextColor("on/surface")
	net:SetJustifyH("RIGHT")
	net:SetHeight(NET_HEIGHT)
	net:SetPoint("BOTTOMLEFT", CARD_PADDING + LINE_INDENT, CARD_PADDING)
	net:SetPoint("BOTTOMRIGHT", -CARD_PADDING, CARD_PADDING)
end

---@param row ListRow
function DashboardFeed.__protected:_HandleRowDraw(row)
	for _, key in ipairs(TEXT_KEYS) do
		row:GetText(key):SetText("")
	end
	local dataIndex = row:GetDataIndex()
	local kind = self._rowKind[dataIndex]
	local isCard = kind == "NEWS" or kind == "ACTIVITY"
	row:SetRoundedBackgroundColor(isCard and "container/medium" or nil)
	row:GetTexture("newsIcon"):SetShown(kind == "NEWS")
	row:GetTexture("icon"):SetShown(kind == "ACTIVITY")
	if kind == "DAY" then
		local dayNet = self._rowDayNet[dataIndex]
		row:GetText("day"):SetText(private.GetDayText(self._rowDayStart[dataIndex])..(dayNet and " ("..private.GetNetText(dayNet)..")" or ""))
	elseif kind == "EMPTY" then
		row:GetText("empty"):SetText(self._emptyText)
	elseif kind == "NEWS" then
		local entry = self._rowNews[dataIndex]
		row:GetText("title"):SetText(entry.title)
		row:GetText("content"):SetText(entry.content)
	elseif kind == "ACTIVITY" then
		self:_DrawActivityRow(row, dataIndex)
	else
		error("Invalid kind: "..tostring(kind))
	end
end

---@param row ListRow
---@param mouseButton string
function DashboardFeed.__protected:_HandleRowClick(row, mouseButton)
	local dataIndex = row:GetDataIndex()
	if mouseButton ~= "LeftButton" or self._rowKind[dataIndex] ~= "NEWS" then
		return
	end
	local entry = self._rowNews[dataIndex]
	Analytics.Action("NEWS_READ_MORE", entry.title)
	self:GetBaseElement():ShowDialogFrame(UIElements.New("DashboardNewsDialog", "newsDialog")
		:SetSize(600, 450)
		:AddAnchor("CENTER")
		:Configure(entry.title, entry.content, entry.link)
	)
end



-- ============================================================================
-- Private Class Methods
-- ============================================================================

function DashboardFeed.__private:_HandleQueryUpdate()
	self:_WipeRows()
	for _, id, player, timestamp, dayStart, net, numLines in self._query:Iterator("id", "player", "time", "dayStart", "net", "numLines") do
		local dayIndex = self:_AddDayRowIfNeeded(dayStart)
		self._rowDayNet[dayIndex] = (self._rowDayNet[dayIndex] or 0) + net
		local dataIndex = self:_AddRow("ACTIVITY")
		self._rowActivityId[dataIndex] = id
		self._rowPlayer[dataIndex] = player
		self._rowTime[dataIndex] = timestamp
		self._rowNet[dataIndex] = net
		self._rowNumLines[dataIndex] = numLines
	end
	self:_SetNumRowsOrEmpty(L["No recent activity"])
	self:Draw()
end

---@param kind DashboardFeedRowKind
---@return number
function DashboardFeed.__private:_AddRow(kind)
	tinsert(self._rowKind, kind)
	return #self._rowKind
end

---@param dayStart number
---@return number
function DashboardFeed.__private:_AddDayRowIfNeeded(dayStart)
	local dayIndex = self._lastDayIndex
	if dayIndex and self._rowDayStart[dayIndex] == dayStart then
		return dayIndex
	end
	dayIndex = self:_AddRow("DAY")
	self._rowDayStart[dayIndex] = dayStart
	self._lastDayIndex = dayIndex
	return dayIndex
end

---@param emptyText string
function DashboardFeed.__private:_SetNumRowsOrEmpty(emptyText)
	if #self._rowKind == 0 then
		self._emptyText = emptyText
		self:_AddRow("EMPTY")
	end
	self:_SetNumRows(#self._rowKind)
end

function DashboardFeed.__private:_WipeRows()
	self._emptyText = nil
	self._lastDayIndex = nil
	wipe(self._rowKind)
	wipe(self._rowDayStart)
	wipe(self._rowDayNet)
	wipe(self._rowNews)
	wipe(self._rowActivityId)
	wipe(self._rowPlayer)
	wipe(self._rowTime)
	wipe(self._rowNet)
	wipe(self._rowNumLines)
end

---@param row ListRow
---@param dataIndex number
function DashboardFeed.__private:_DrawActivityRow(row, dataIndex)
	row:GetText("player"):SetText(self._rowPlayer[dataIndex])
	row:GetText("time"):SetText(TimeFormat.Time(self._rowTime[dataIndex]))
	self._lineQuery:BindParams(self._rowActivityId[dataIndex])
	local maxQuantity = 0
	for _, quantity in self._lineQuery:Iterator("quantity") do
		maxQuantity = max(maxQuantity, quantity)
	end
	local quantityWidth = #tostring(maxQuantity) * QUANTITY_DIGIT_WIDTH
	local numLines = 0
	for _, kind, quantity, amount in self._lineQuery:Iterator("kind", "quantity", "amount") do
		numLines = numLines + 1
		local quantityText = row:GetText("quantity"..numLines)
		quantityText:SetWidth(quantityWidth)
		quantityText:SetText(tostring(quantity))
		row:GetText("label"..numLines):SetText(LINE_NAMES[kind])
		row:GetText("amount"..numLines):SetText(amount ~= 0 and Money.ToStringForUI(abs(amount)) or "")
	end
	local net = self._rowNet[dataIndex]
	if net ~= 0 then
		row:GetText("net"):SetText(private.GetNetText(net))
	end
end



-- ============================================================================
-- Private Helper Functions
-- ============================================================================

function private.NewsSortComparator(a, b)
	return a.timestamp > b.timestamp
end

function private.GetNetText(net)
	local color = Theme.GetColor(net > 0 and "positive/main" or (net < 0 and "error/main" or "on/surface/low"))
	return (net > 0 and color:ColorText("+") or "")..Money.ToStringForUI(net, color:GetTextColorPrefix())
end

function private.GetDayText(dayStart)
	local today = TimeUtil.Floor(App.GetTime(), "DAY")
	if dayStart == today then
		return L["Today"]
	elseif dayStart == TimeUtil.Floor(today - 1, "DAY") then
		return L["Yesterday"]
	end
	return TimeFormat.Weekday(dayStart)..", "..TimeFormat.MonthDay(dayStart)
end
