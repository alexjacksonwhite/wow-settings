-- ------------------------------------------------------------------------------ --
--                                TradeSkillMaster                                --
--                          https://tradeskillmaster.com                          --
--    All Rights Reserved - Detailed license information included with addon.     --
-- ------------------------------------------------------------------------------ --

local App = select(2, ...).App
local L = App.Locale.GetTable()
local EnumTypes = App:From("LibTSMTypes"):Include("EnumTypes")
local GlobalStrings = App:From("LibTSMWoW"):Include("Util.GlobalStrings")
local UIElements = App:From("LibTSMUI"):Include("UIElements")
local SIZE = 24
local TEXT_LOOKUP = {
	[EnumTypes.DASHBOARD_TIME_RANGE.ONE_DAY] = L["1D"],
	[EnumTypes.DASHBOARD_TIME_RANGE.ONE_WEEK] = L["1W"],
	[EnumTypes.DASHBOARD_TIME_RANGE.ONE_MONTH] = L["1M"],
	[EnumTypes.DASHBOARD_TIME_RANGE.THREE_MONTH] = L["3M"],
	[EnumTypes.DASHBOARD_TIME_RANGE.SIX_MONTH] = L["6M"],
	[EnumTypes.DASHBOARD_TIME_RANGE.ONE_YEAR] = L["1Y"],
	[EnumTypes.DASHBOARD_TIME_RANGE.TWO_YEAR] = L["2Y"],
	[EnumTypes.DASHBOARD_TIME_RANGE.ALL] = GlobalStrings.Get("ALL"),
}



-- ============================================================================
-- Element Definition
-- ============================================================================

local DashboardTimeButton = UIElements.Define("DashboardTimeButton", "BaseButton")
DashboardTimeButton._STATE_SCHEMA = DashboardTimeButton._STATE_SCHEMA:Extend("DashboardTimeButtonState")
	:AddOptionalEnumField("timeRange", EnumTypes.DASHBOARD_TIME_RANGE)
	:AddBooleanField("selected", false)
	:AddBooleanField("mouseOver", false)
	:AddBooleanField("mouseDown", false)
	:Commit()



-- ============================================================================
-- Meta Class Methods
-- ============================================================================

function DashboardTimeButton:__init()
	self.__super:__init()
	self._frame:TSMHookScript("OnEnter", self:__closure("_HandleFrameEnter"))
	self._frame:TSMHookScript("OnLeave", self:__closure("_HandleFrameLeave"))
	self._frame:TSMSetScript("OnMouseDown", self:__closure("_HandleMouseDown"))
	self._frame:TSMSetScript("OnMouseUp", self:__closure("_HandleMouseUp"))
	self._circle = self:_CreateRectangle()
	self._circle:SetCornerRadius(SIZE / 2)
	self._circle:SubscribeColor(self._state:Publisher([[selected and "accent/main" or (mouseDown and "container/high") or (mouseOver and "container/low+HOVER") or "TRANSPARENT"]])
		:IgnoreDuplicates()
	)
end



-- ============================================================================
-- Public Class Methods
-- ============================================================================

function DashboardTimeButton:Acquire()
	self.__super:Acquire()
	self
		:SetFont("body/medium/small")
		:SetSize(SIZE, SIZE)
	for _ in self._state:WithAutoStorePaused() do
		self
			:SetTextColor(self._state:Publisher("selected"):ReplaceBooleanWith("on/accent", "on/surface"))
			:SetText(self._state:Publisher("timeRange"):CoalesceNil(EnumTypes.DASHBOARD_TIME_RANGE.ALL):Map(TEXT_LOOKUP))
	end
end

---Configures the button.
---@param timeRange EnumValue The time range
---@param publisher ReactivePublisherSchemaBase The publisher for the selected time range
---@return DashboardTimeButton
function DashboardTimeButton:Configure(timeRange, publisher)
	assert(not self._state.timeRange)
	self._state.timeRange = timeRange
	return self:_AssignStateKeyPublisher(publisher:ToBooleanEquals(timeRange), "selected")
end



-- ============================================================================
-- Protected/Private Class Methods
-- ============================================================================

function DashboardTimeButton.__protected:_HandleClick()
	assert(self._state.timeRange)
	self:_SendActionScript("OnClick", self._state.timeRange)
end

function DashboardTimeButton.__private:_HandleFrameEnter()
	self._state.mouseOver = true
end

function DashboardTimeButton.__private:_HandleFrameLeave()
	self._state.mouseOver = false
	self._state.mouseDown = false
end

function DashboardTimeButton.__private:_HandleMouseDown(_, mouseButton)
	self._state.mouseDown = mouseButton == "LeftButton"
end

function DashboardTimeButton.__private:_HandleMouseUp()
	self._state.mouseDown = false
end
