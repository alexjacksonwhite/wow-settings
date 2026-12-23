-- ------------------------------------------------------------------------------ --
--                                TradeSkillMaster                                --
--                          https://tradeskillmaster.com                          --
--    All Rights Reserved - Detailed license information included with addon.     --
-- ------------------------------------------------------------------------------ --

local LibTSMUI = select(2, ...).LibTSMUI
local ComponentRegistry = LibTSMUI:Include("ComponentRegistry")
local ListRow = LibTSMUI:IncludeClassType("ListRow")
local BinarySearch = LibTSMUI:From("LibTSMUtil"):Include("Util.BinarySearch")
local Theme = LibTSMUI:From("LibTSMService"):Include("UI.Theme")



-- ============================================================================
-- Element Definition
-- ============================================================================

local FlexList = ComponentRegistry.Define("FlexList", "Element", "ABSTRACT")



-- ============================================================================
-- Meta Class Methods
-- ============================================================================

function FlexList:__init()
	local frame = self:_CreateFrame()
	self._frame = frame
	self.__super:__init(frame)

	self._rows = {} ---@type table<number,ListRow>
	self._freeRows = {} ---@type ListRow[]
	self._rowOffsets = {} ---@type number[]
	self._rowHeights = {} ---@type number[]
	self._contentHeight = 0
	self._scrollValue = 0

	self._scrollFrame = self:_CreateScrollFrame()
	self._scrollFrame:EnableMouseWheel(true)
	self._scrollFrame:SetClipsChildren(true)
	self._scrollFrame:TSMSetScript("OnUpdate", self:__closure("_ScrollFrameOnUpdate"))
	self._scrollFrame:TSMSetScript("OnMouseWheel", self:__closure("_ScrollFrameOnMouseWheel"))

	self._content = self:_CreateFrame(self._scrollFrame)
	self._content:SetPoint("TOPLEFT")
	self._scrollFrame:SetScrollChild(self._content)

	self._scrollbar = self:_CreateScrollbar()
	self._scrollbar:TSMSetScript("OnValueChanged", self:__closure("_OnScrollbarValueChanged"))
end

function FlexList:Acquire()
	self.__super:Acquire()
	self._scrollValue = 0
	self._scrollbar:SetValue(0)
end

function FlexList:Release()
	self:_FreeAllRows()
	for _, row in ipairs(self._freeRows) do
		row:Release()
	end
	wipe(self._freeRows)
	wipe(self._rowOffsets)
	wipe(self._rowHeights)
	self._contentHeight = 0
	self.__super:Release()
end



-- ============================================================================
-- Public Class Methods
-- ============================================================================

function FlexList:Draw()
	self.__super:Draw()

	local paddingLeft = self:_GetPadding("LEFT")
	local paddingRight = self:_GetPadding("RIGHT")
	self._scrollFrame:ClearAllPoints()
	self._scrollFrame:SetPoint("TOPLEFT", paddingLeft, -self:_GetPadding("TOP"))
	self._scrollFrame:SetPoint("BOTTOMRIGHT", -paddingRight, self:_GetPadding("BOTTOM"))
	self._content:SetWidth(self:_GetDimension("WIDTH") - paddingLeft - paddingRight)
	self._content:SetHeight(self._contentHeight)

	local maxScroll = self:_GetMaxScroll()
	self._scrollbar:TSMUpdateThumbLength(self._contentHeight, self:_GetVisibleHeight())
	self._scrollbar:SetMinMaxValues(0, maxScroll)
	self._scrollbar:SetValue(min(self._scrollValue, maxScroll))
	self:_UpdateRows()
end



-- ============================================================================
-- Abstract Class Methods
-- ============================================================================

---@param dataIndex number
---@return number
function FlexList.__abstract:_GetRowHeight(dataIndex) ---@diagnostic disable-line: missing-return
end

---@param row ListRow
function FlexList.__abstract:_HandleRowDraw(row)
end



-- ============================================================================
-- Protected Class Methods
-- ============================================================================

---Sets the number of rows, getting each row's height and margin from the subclass.
---@param numRows number The number of rows
function FlexList.__protected:_SetNumRows(numRows)
	self:_FreeAllRows()
	wipe(self._rowOffsets)
	wipe(self._rowHeights)
	local offset = 0
	for dataIndex = 1, numRows do
		offset = offset + self:_GetRowMargin(dataIndex)
		self._rowOffsets[dataIndex] = offset
		local height = self:_GetRowHeight(dataIndex)
		self._rowHeights[dataIndex] = height
		offset = offset + height
	end
	self._contentHeight = offset
end

---@param dataIndex number
---@return number
function FlexList.__protected:_GetRowMargin(dataIndex)
	return 0
end

---@param row ListRow
function FlexList.__protected:_HandleRowAcquired(row)
end

---@param row ListRow
---@param mouseButton string
function FlexList.__protected:_HandleRowClick(row, mouseButton)
end



-- ============================================================================
-- Private Class Methods
-- ============================================================================

function FlexList.__private:_UpdateRows()
	local top = self._scrollValue
	local bottom = top + self:_GetVisibleHeight()
	for dataIndex in pairs(self._rows) do
		if self._rowOffsets[dataIndex] + self._rowHeights[dataIndex] <= top or self._rowOffsets[dataIndex] >= bottom then
			self:_FreeRow(dataIndex)
		end
	end
	local numRows = #self._rowOffsets
	if numRows == 0 then
		return
	end
	local index, insertIndex = BinarySearch.Table(self._rowOffsets, top)
	local dataIndex = max(index or (insertIndex - 1), 1)
	while dataIndex <= numRows and self._rowOffsets[dataIndex] < bottom do
		if not self._rows[dataIndex] and self._rowOffsets[dataIndex] + self._rowHeights[dataIndex] > top then
			local row = tremove(self._freeRows) or self:_AcquireRow()
			row:SetHeight(self._rowHeights[dataIndex])
			row:SetTop(self._rowOffsets[dataIndex])
			row:SetDataIndex(dataIndex)
			self._rows[dataIndex] = row
			self:_HandleRowDraw(row)
		end
		dataIndex = dataIndex + 1
	end
end

function FlexList.__private:_FreeRow(dataIndex)
	local row = self._rows[dataIndex]
	self._rows[dataIndex] = nil
	row:SetDataIndex(nil)
	tinsert(self._freeRows, row)
end

function FlexList.__private:_FreeAllRows()
	for dataIndex in pairs(self._rows) do
		self:_FreeRow(dataIndex)
	end
end

function FlexList.__private:_AcquireRow()
	local row = ListRow.Get(self._content, 0, self:__closure("_HandleRowFrameEvent"))
	self:_HandleRowAcquired(row)
	return row
end

function FlexList.__private:_GetVisibleHeight()
	return self:_GetDimension("HEIGHT") - self:_GetPadding("TOP") - self:_GetPadding("BOTTOM")
end

function FlexList.__private:_GetMaxScroll()
	return max(self._contentHeight - self:_GetVisibleHeight(), 0)
end

function FlexList.__private:_HandleRowFrameEvent(row, event, ...)
	if event == "OnClick" then
		self:_HandleRowClick(row, ...)
	end
end

function FlexList.__private:_OnScrollbarValueChanged(_, value)
	self._scrollValue = max(min(value, self:_GetMaxScroll()), 0)
	self._scrollFrame:SetVerticalScroll(self._scrollValue)
	self:_UpdateRows()
end

function FlexList.__private:_ScrollFrameOnMouseWheel(_, direction)
	self._scrollbar:SetValue(self._scrollbar:GetValue() - direction * Theme.GetMouseWheelScrollAmount())
end

function FlexList.__private:_ScrollFrameOnUpdate()
	if (self._frame:IsMouseOver() and self:_GetMaxScroll() > 0) or self._scrollbar.dragging then
		self._scrollbar:Show()
	else
		self._scrollbar:Hide()
	end
end
