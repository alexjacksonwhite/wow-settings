-- ------------------------------------------------------------------------------ --
--                                TradeSkillMaster                                --
--                          https://tradeskillmaster.com                          --
--    All Rights Reserved - Detailed license information included with addon.     --
-- ------------------------------------------------------------------------------ --

local App = select(2, ...).App
local L = App.Locale.GetTable()
local Theme = App:From("LibTSMService"):Include("UI.Theme")
local UIElements = App:From("LibTSMUI"):Include("UIElements")
local ICON_SPACING = 4
local EDIT_TEXTURE = "iconPack.18x18/Edit"
local DELETE_TEXTURE = "iconPack.18x18/Delete"
local LABEL_FONT = "body/medium/small"
local COL_INFO = {
	name = {
		title = L["Name"],
		justifyH = "LEFT",
		cellType = "TEXT",
		disableHiding = true,
		sortField = "name",
	},
	format = {
		title = L["Format"],
		justifyH = "LEFT",
		cellType = "TEXT",
		sortField = "formatText",
	},
	value = {
		title = L["String"],
		justifyH = "LEFT",
		cellType = "TEXT",
		sortField = "value",
	},
}



-- ============================================================================
-- Element Definition
-- ============================================================================

local CustomSourcesScrollTable = UIElements.Define("CustomSourcesScrollTable", "ScrollTable")
CustomSourcesScrollTable:_AddActionScripts("OnEdit", "OnDelete")



-- ============================================================================
-- Public Class Methods
-- ============================================================================

function CustomSourcesScrollTable:__init()
	self.__super:__init(COL_INFO)
	self._query = nil ---@type DatabaseQuery<CUSTOM_SOURCES_SETTINGS>!
	self._filter = ""
end

function CustomSourcesScrollTable:Release()
	self._filter = ""
	self.__super:Release()
end

---Sets the query used to populate the table.
---@param query DatabaseQuery<CUSTOM_SOURCES_SETTINGS> The query object
---@return self
function CustomSourcesScrollTable:SetQuery(query)
	return self:_SetSortedQuery(query, true)
end

---Sets the search filter.
---@param value string|ReactivePublisherSchemaBase The filter text or a publisher
---@return self
function CustomSourcesScrollTable:SetFilter(value)
	if type(value) ~= "string" then
		self:_MethodPublisher(value, "SetFilter")
		return self
	elseif value == self._filter then
		return self
	end
	self._filter = value
	self._query:ResetFilters()
	if value ~= "" then
		self._query:Or()
			:Contains("name", value)
			:Contains("value", value)
			:End()
	end
	self:_HandleQueryUpdate()
	return self
end



-- ============================================================================
-- Protected/Private Class Methods
-- ============================================================================

function CustomSourcesScrollTable.__protected:_HandleQueryUpdate()
	for _, tbl in pairs(self._data) do
		wipe(tbl)
	end
	for _, name, formatText, value in self._query:Iterator("name", "formatText", "value") do
		tinsert(self._data.name, name)
		tinsert(self._data.format, formatText)
		tinsert(self._data.value, value)
	end
	self:_SetNumRows(#self._data.name)
	self:Draw()
end

---@param row ListRow
function CustomSourcesScrollTable.__protected:_HandleRowAcquired(row)
	self.__super:_HandleRowAcquired(row)
	row:GetText("name"):TSMSetFont(LABEL_FONT)
	row:GetText("format"):TSMSetFont(LABEL_FONT)

	local colSpacing = Theme.GetColSpacing()
	local delete = row:AddTexture("delete")
	delete:TSMSetTextureAndSize(DELETE_TEXTURE)
	delete:SetPoint("RIGHT", -colSpacing / 2, 0)
	delete:Hide()

	local edit = row:AddTexture("edit")
	edit:TSMSetTextureAndSize(EDIT_TEXTURE)
	edit:SetPoint("RIGHT", delete, "LEFT", -ICON_SPACING, 0)
	edit:Hide()
end

---@param row ListRow
function CustomSourcesScrollTable.__protected:_HandleRowEnter(row)
	row:GetTexture("edit"):Show()
	row:GetTexture("delete"):Show()
end

---@param row ListRow
function CustomSourcesScrollTable.__protected:_HandleRowLeave(row)
	row:GetTexture("edit"):Hide()
	row:GetTexture("delete"):Hide()
end

---@param row ListRow
function CustomSourcesScrollTable.__protected:_HandleRowClick(row, mouseButton)
	if mouseButton ~= "LeftButton" then
		return
	end
	local name = self._query:GetNthResult(row:GetDataIndex(), "name")
	if row:GetTexture("delete"):IsMouseOver() then
		self:_SendActionScript("OnDelete", name)
	else
		self:_SendActionScript("OnEdit", name)
	end
end
