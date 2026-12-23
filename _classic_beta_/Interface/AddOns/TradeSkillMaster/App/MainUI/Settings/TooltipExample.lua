-- ------------------------------------------------------------------------------ --
--                                TradeSkillMaster                                --
--                          https://tradeskillmaster.com                          --
--    All Rights Reserved - Detailed license information included with addon.     --
-- ------------------------------------------------------------------------------ --

local App = select(2, ...).App
local UIElements = App:From("LibTSMUI"):Include("UIElements")
local TooltipApp = App:From("LibTSMApp"):Include("TooltipApp")
local private = {}
local LINE_HEIGHT = 20



-- ============================================================================
-- Element Definition
-- ============================================================================

local TooltipExample = UIElements.Define("TooltipExample", "Element")



-- ============================================================================
-- Public Class Methods
-- ============================================================================

function TooltipExample:__init()
	local frame = self:_CreateFrame()
	self._frame = frame
	self.__super:__init(frame)

	self._leftTexts = {} ---@type FontStringExtended[]
	self._rightTexts = {} ---@type FontStringExtended[]
end

function TooltipExample:Acquire()
	self.__super:Acquire()
	self:Update()
end

---Updates the lines to match the current tooltip settings.
---@return self
function TooltipExample:Update()
	local numLines = 0
	for _, left, right, lineColor in TooltipApp.SettingsLineIterator() do
		numLines = numLines + 1
		if not self._leftTexts[numLines] then
			local yOffset = -(numLines - 1) * LINE_HEIGHT
			self._leftTexts[numLines] = self:_CreateLineText("LEFT", yOffset)
			self._rightTexts[numLines] = self:_CreateLineText("RIGHT", yOffset)
		end
		private.ShowLineText(self._leftTexts[numLines], left, lineColor)
		private.ShowLineText(self._rightTexts[numLines], right or "", lineColor)
	end
	for i = numLines + 1, #self._leftTexts do
		self._leftTexts[i]:Hide()
		self._rightTexts[i]:Hide()
	end
	self:SetHeight(numLines * LINE_HEIGHT)
	return self
end



-- ============================================================================
-- Private Class Methods
-- ============================================================================

---@param justifyH "LEFT"|"RIGHT"
---@param yOffset number
---@return FontStringExtended
function TooltipExample.__private:_CreateLineText(justifyH, yOffset)
	local text = self:_CreateFontString(self._frame)
	text:TSMSetFont("display/regular/x-small")
	text:TSMSetJustifyH(justifyH)
	text:SetHeight(LINE_HEIGHT)
	text:SetPoint("TOP"..justifyH, 0, yOffset)
	return text
end



-- ============================================================================
-- Private Helper Functions
-- ============================================================================

---@param text FontStringExtended
---@param str string
---@param color ThemeColorKey
function private.ShowLineText(text, str, color)
	text:TSMSetTextColor(color)
	text:TSMSetText(str)
	text:Show()
end
