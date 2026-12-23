-- ------------------------------------------------------------------------------ --
--                                TradeSkillMaster                                --
--                          https://tradeskillmaster.com                          --
--    All Rights Reserved - Detailed license information included with addon.     --
-- ------------------------------------------------------------------------------ --

local LibTSMUI = select(2, ...).LibTSMUI
local ComponentRegistry = LibTSMUI:Include("ComponentRegistry")
local CheckIndicator = LibTSMUI:IncludeClassType("CheckIndicator")
local Theme = LibTSMUI:From("LibTSMService"):Include("UI.Theme")
local private = {}
local THEMES = {
	CHECK = true,
	RADIO = true,
}
local CHECKBOX_SPACING = 8
local HOVER_CORNER_RADIUS = 8
local HOVER_OUTSET_HORIZONTAL = 8
local HOVER_OUTSET_VERTICAL = 4
local DISABLED_ALPHA = 0.4



-- ============================================================================
-- Element Definition
-- ============================================================================

local Checkbox = ComponentRegistry.Define("Checkbox", "Text")
Checkbox._STATE_SCHEMA = Checkbox._STATE_SCHEMA:Extend("CheckboxState")
	:UpdateFieldDefault("font", "body/regular/small")
	:AddStringField("theme", "CHECK", private.ValidateTheme)
	:AddBooleanField("checked", false)
	:AddBooleanField("disabled", false)
	:AddBooleanField("mouseOver", false)
	:AddStringField("enabledColor", "on/surface", Theme.IsValidColor)
	:Commit()
Checkbox:_AddActionScripts("OnValueChanged")



-- ============================================================================
-- Public Class Methods
-- ============================================================================

function Checkbox:__init()
	local frame = self:_CreateButton()
	self._frame = frame
	self.__super:__init(frame)

	self._settingTable = nil
	self._settingKey = nil

	local disabledPublisher = self._state:Publisher("disabled")
		:Share()

	self._frame:TSMSetDisabled(disabledPublisher)
	self._frame:TSMSetScript("OnClick", self:__closure("_HandleClick"))
	self._frame:TSMHookScript("OnEnter", self:__closure("_HandleFrameEnter"))
	self._frame:TSMHookScript("OnLeave", self:__closure("_HandleFrameLeave"))
	self._frame:SetHitRectInsets(-HOVER_OUTSET_HORIZONTAL, -HOVER_OUTSET_HORIZONTAL, -HOVER_OUTSET_VERTICAL, -HOVER_OUTSET_VERTICAL)
	disabledPublisher
		:ReplaceBooleanWith(DISABLED_ALPHA, 1)
		:CallMethod(self._frame, "SetAlpha")

	-- Create the hover background
	self._hover = self:_CreateRectangle()
	self._hover:SetCornerRadius(HOVER_CORNER_RADIUS)
	self._hover:SetOutset(HOVER_OUTSET_HORIZONTAL, HOVER_OUTSET_VERTICAL)
	self._hover:SubscribeColor(self:_GetOneShotPublisher("container/low"))
	self._hover:SetShown(self._state:Publisher([[mouseOver and not disabled]]))

	disabledPublisher:EndShare()

	-- Create the check indicator
	self._indicator = CheckIndicator.New(frame)
	self._state:Publisher("theme")
		:CallMethod(self._indicator, "SetType")
	self._state:Publisher("checked")
		:CallMethod(self._indicator, "SetChecked")

	-- Layout the text and check indicator
	local indicatorFrame = self._indicator:GetFrame()
	self._text:ClearAllPoints()
	indicatorFrame:SetPoint("LEFT")
	self._text:SetJustifyH("LEFT")
	self._text:SetPoint("LEFT", indicatorFrame, "RIGHT", CHECKBOX_SPACING, 0)
	self._text:SetPoint("TOPRIGHT")
	self._text:SetPoint("BOTTOMRIGHT")

	self._state:Publisher("enabledColor")
		:AssignToTableKey(self._state, "color")
end

function Checkbox:Release()
	self._settingTable = nil
	self._settingKey = nil
	self.__super:Release()
end

---Sets the color of the text when not disabled.
---@param color ThemeColorKey The text color as a theme color key
---@return self
function Checkbox:SetTextColor(color)
	self._state.enabledColor = color
	return self
end

---Sets the checkbox theme
---@param theme "RADIO"|"CHECK" The checkbox theme
---@return self
function Checkbox:SetTheme(theme)
	self._state.theme = theme
	return self
end

---Sets whether or not the checkbox is disabled.
---@param value boolean|ReactivePublisherSchemaBase Whether or not the checkbox is disabled
---@return self
function Checkbox:SetDisabled(value)
	if type(value) == "boolean" then
		self._state.disabled = value
	else
		self:_MethodPublisher(value, "SetDisabled")
	end
	return self
end

---Sets whether or not the checkbox is checked.
---@param value boolean Whether or not the checkbox is checked
---@param silent? boolean If true, will not trigger the `OnValueChanged` script
---@return self
function Checkbox:SetChecked(value, silent)
	self:SetCheckedSilent(value)
	if not silent then
		self:_SendActionScript("OnValueChanged")
	end
	return self
end

---Sets whether or not the checkbox is checked without calling the value changed handler.
---@param value boolean|ReactivePublisherSchemaBase Whether or not the checkbox is checked or a publisher
---@return self
function Checkbox:SetCheckedSilent(value)
	if type(value) == "boolean" then
		self._state.checked = value
	else
		self:_MethodPublisher(value, "SetCheckedSilent")
	end
	return self
end

---Sets the setting info.
---
---This method is used to have the state of the checkbox automatically correspond with the boolean state of a field in
---a table. This is useful for checkboxes which are tied directly to settings.
---@param tbl table The table which the field to set belongs to
---@param key string The key into the table to be set based on the checkbox state
---@return self
function Checkbox:SetSettingInfo(tbl, key)
	self._settingTable = tbl
	self._settingKey = key
	self:SetChecked(tbl[key] and true or false)
	return self
end

---Gets the checked state.
---@return boolean
function Checkbox:IsChecked()
	return self._state.checked
end

---Mirrors the checked value with the specified state.
---@param state ReactiveState The state to mirror
---@param key string The state key to mirror
---@return self
function Checkbox:MirrorIsCheckedState(state, key)
	self:SetCheckedSilent(state:Publisher(key))
	self._state:Publisher("checked")
		:AssignToTableKey(state, key)
	return self
end



-- ============================================================================
-- Private Class Methods
-- ============================================================================

function Checkbox.__private:_HandleClick()
	local value = not self._state.checked
	if self._settingTable and self._settingKey then
		self._settingTable[self._settingKey] = value
	end
	self:SetChecked(value)
end

function Checkbox.__private:_HandleFrameEnter()
	self._state.mouseOver = true
end

function Checkbox.__private:_HandleFrameLeave()
	self._state.mouseOver = false
end

function Checkbox:_GetMinimumDimension(dimension)
	if dimension == "WIDTH" and self._state.autoWidth then
		local textWidth = self:GetStringWidth()
		local width = CheckIndicator.GetSize() + (textWidth > 0 and (CHECKBOX_SPACING + textWidth) or 0)
		return width, nil
	else
		return self.__super:_GetMinimumDimension(dimension)
	end
end



-- ============================================================================
-- Private Helper Functions
-- ============================================================================

function private.ValidateTheme(theme)
	return THEMES[theme] or false
end
