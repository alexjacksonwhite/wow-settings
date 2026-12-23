-- Forever Appearance Browser: "View on Wowhead".
-- Addons can't open a web browser, so this shows the Wowhead link in a small
-- box with the text selected, ready for Ctrl+C. The box closes itself once the
-- link is copied.
local _, ns = ...

local WOWHEAD = "https://www.wowhead.com/forever/"

ns.WowheadItemURL = function(itemID)
	return itemID and (WOWHEAD .. "item=" .. itemID) or nil
end

-- Sets tab IDs: under 100000 are Wowhead's own transmog set IDs, 100000+ are
-- the game's item sets (offset by 100000). 200000+ (retail sets) and 300000+
-- (look families) are this addon's own and have no Wowhead page.
ns.WowheadSetURL = function(setID)
	if not setID then return nil end
	if setID < 100000 then return WOWHEAD .. "transmog-set=" .. setID end
	if setID < 200000 then return WOWHEAD .. "item-set=" .. (setID - 100000) end
	return nil
end

ns.WOWHEAD_MENU_TEXT = "View on Wowhead"

local box
local function CreateBox()
	local f = CreateFrame("Frame", "ForeverAppearanceBrowserWowheadBox", UIParent, "BackdropTemplate")
	f:SetSize(420, 96)
	f:SetPoint("CENTER", 0, 180)
	f:SetFrameStrata("FULLSCREEN_DIALOG")
	f:SetToplevel(true)
	f:EnableMouse(true)
	f:SetMovable(true)
	f:SetClampedToScreen(true)
	f:RegisterForDrag("LeftButton")
	f:SetScript("OnDragStart", f.StartMoving)
	f:SetScript("OnDragStop", f.StopMovingOrSizing)
	f:SetBackdrop({
		bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
		edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
		tile = true, tileSize = 32, edgeSize = 32,
		insets = { left = 11, right = 12, top = 12, bottom = 11 },
	})

	f.Title = f:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	f.Title:SetPoint("TOPLEFT", 20, -18)
	f.Title:SetPoint("TOPRIGHT", -36, -18)
	f.Title:SetJustifyH("LEFT")
	f.Title:SetWordWrap(false)

	f.Close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
	f.Close:SetPoint("TOPRIGHT", -6, -6)

	local edit = CreateFrame("EditBox", nil, f, "InputBoxTemplate")
	edit:SetPoint("TOPLEFT", 26, -40)
	edit:SetPoint("TOPRIGHT", -22, -40)
	edit:SetHeight(22)
	edit:SetAutoFocus(false)
	edit:SetFontObject(ChatFontNormal)
	f.Edit = edit

	f.Hint = f:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
	f.Hint:SetPoint("TOP", edit, "BOTTOM", 0, -6)
	f.Hint:SetText("Press Ctrl+C to copy, then paste it in your browser.")

	-- Keep the link as it is, whatever is typed.
	edit:SetScript("OnTextChanged", function(self, userInput)
		if userInput and f.url and self:GetText() ~= f.url then
			self:SetText(f.url)
			self:HighlightText()
		end
	end)
	edit:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
	edit:SetScript("OnMouseUp", function(self) self:HighlightText() end)
	edit:SetScript("OnEscapePressed", function() f:Hide() end)
	edit:SetScript("OnEnterPressed", function() f:Hide() end)
	edit:SetScript("OnKeyDown", function(_, key)
		if key == "C" and IsControlKeyDown() then f.copied = true end
	end)
	edit:SetScript("OnKeyUp", function(_, key)
		if f.copied and (key == "C" or key == "LCTRL" or key == "RCTRL") then
			f.copied = nil
			UIErrorsFrame:AddMessage("Wowhead link copied.", 1, 0.82, 0)
			f:Hide()
		end
	end)

	f:SetScript("OnHide", function(self)
		self.Edit:ClearFocus()
		self.copied = nil
	end)
	tinsert(UISpecialFrames, f:GetName())
	f:Hide()
	return f
end

-- Shows the box with url selected. title is what the link points at.
ns.ShowWowheadURL = function(url, title)
	if not url then return end
	box = box or CreateBox()
	box.url = url
	box.Title:SetText(title and title ~= "" and ("Wowhead: " .. title) or "Wowhead link")
	box.Edit:SetText(url)
	box.Edit:SetCursorPosition(0)
	box:Show()
	box:Raise()
	box.Edit:SetFocus()
	box.Edit:HighlightText()
end

ns.ShowWowheadItem = function(itemID)
	if not itemID then return end
	ns.ShowWowheadURL(ns.WowheadItemURL(itemID), C_Item.GetItemNameByID(itemID) or ("item " .. itemID))
end
