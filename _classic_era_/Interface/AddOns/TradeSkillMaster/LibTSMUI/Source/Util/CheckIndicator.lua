-- ------------------------------------------------------------------------------ --
--                                TradeSkillMaster                                --
--                          https://tradeskillmaster.com                          --
--    All Rights Reserved - Detailed license information included with addon.     --
-- ------------------------------------------------------------------------------ --

local LibTSMUI = select(2, ...).LibTSMUI
local CheckIndicator = LibTSMUI:DefineClassType("CheckIndicator")
local Widgets = LibTSMUI:Include("Util.Widgets")
local Theme = LibTSMUI:From("LibTSMService"):Include("UI.Theme")
local SIZE = 16
local TEXTURE_PATH = "Interface\\AddOns\\TradeSkillMaster\\Media\\CheckIndicator\\"
local TEXTURES = {
	CHECK = {
		fill = TEXTURE_PATH.."check_fill.png",
		border = TEXTURE_PATH.."check_border.png",
		mark = TEXTURE_PATH.."check_mark.png",
	},
	RADIO = {
		fill = TEXTURE_PATH.."radio_fill.png",
		border = TEXTURE_PATH.."radio_border.png",
		mark = TEXTURE_PATH.."radio_dot.png",
	},
}

---@alias CheckIndicatorType
---|'"CHECK"'
---|'"RADIO"'



-- ============================================================================
-- Module Functions
-- ============================================================================

---Creates a check indicator.
---@param parentFrame Frame The parent frame
---@return CheckIndicator
function CheckIndicator.__static.New(parentFrame)
	assert(parentFrame)
	return CheckIndicator(parentFrame)
end

---Gets the size of the check indicator.
---@return number
function CheckIndicator.__static.GetSize()
	return SIZE
end



-- ============================================================================
-- Meta Class Methods
-- ============================================================================

function CheckIndicator.__private:__init(parentFrame)
	self._checked = false

	local frame = Widgets.CreateFrame(self, parentFrame)
	frame:SetSize(SIZE, SIZE)
	self._frame = frame

	self._fill = self:_CreateTexture(0)
	self._border = self:_CreateTexture(1)
	self._mark = self:_CreateTexture(2)

	self:SetType("CHECK")
	self:SetChecked(false)
	Theme.RegisterChangeCallback(self:__closure("_UpdateColors"))
end



-- ============================================================================
-- Public Class Methods
-- ============================================================================

---Gets the frame which contains the check indicator for anchoring.
---@return FrameExtended
function CheckIndicator:GetFrame()
	return self._frame
end

---Sets whether or not the check indicator is shown.
---@param shown boolean Whether or not the check indicator should be shown
function CheckIndicator:SetShown(shown)
	self._frame:SetShown(shown)
end

---Sets the type of the check indicator.
---@param indicatorType CheckIndicatorType The type
function CheckIndicator:SetType(indicatorType)
	local textures = TEXTURES[indicatorType]
	assert(textures)
	self._fill:SetTexture(textures.fill, "CLAMP", "CLAMP", "TRILINEAR")
	self._border:SetTexture(textures.border, "CLAMP", "CLAMP", "TRILINEAR")
	self._mark:SetTexture(textures.mark, "CLAMP", "CLAMP", "TRILINEAR")
end

---Sets whether or not the check indicator is checked.
---@param checked boolean Whether or not the check indicator is checked
function CheckIndicator:SetChecked(checked)
	self._checked = checked
	self._mark:SetShown(checked)
	self:_UpdateColors()
end



-- ============================================================================
-- Private Class Methods
-- ============================================================================

function CheckIndicator.__private:_CreateTexture(subLayer)
	local texture = Widgets.CreateTexture(self, self._frame, "ARTWORK", subLayer)
	texture:SetAllPoints()
	return texture
end

function CheckIndicator.__private:_UpdateColors()
	self._fill:TSMSetVertexColor("container/lowest")
	self._border:TSMSetVertexColor(self._checked and "accent/main" or "primary/main")
	self._mark:TSMSetVertexColor("accent/main")
end
