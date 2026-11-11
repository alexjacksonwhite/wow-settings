local _, addon_data = ...

-- The options window. What it edits (defaults, upgrades, profiles, sharing
-- and frame positions) lives in the Settings*.lua files.
local config = addon_data.config

-- Helpers the Config*.lua files share, each set by the file that makes it.
config.shared = {}

-- The dialogs. Export shows the string ready-selected (Ctrl+C and done).
-- Import checks the paste first, then asks before overwriting anything.
local function ShareSay(msg)
    print("|cFF33D94DAppelSwingsForever|r: " .. msg)
end

local function PopupBox(self) return self.editBox or self.EditBox end

if StaticPopupDialogs then
    StaticPopupDialogs.APPELSWINGSFOREVER_EXPORT = {
        text = "Copy this (Ctrl+C) and send it to whoever wants your setup.",
        button1 = CLOSE or "Close",
        hasEditBox = true, editBoxWidth = 350, maxLetters = 0, maxBytes = 0,
        OnShow = function(self)
            local box = PopupBox(self)
            if not box then return end
            -- data.string: a saved profile's export; otherwise the current settings.
            box:SetText(self.data and self.data.string or config.ExportString())
            box:HighlightText()
            box:SetFocus()
        end,
        -- Enter and Escape just close: nothing here to accept.
        EditBoxOnEnterPressed = function(self) self:GetParent():Hide() end,
        EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
        timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
    }

    -- data: a style key, or "aeppel" for the Äppel style.
    StaticPopupDialogs.APPELSWINGSFOREVER_SET_STYLE = {
        text = "Switch to the %s style?\n\n|cFFFF5555Warning:|r this resets EVERYTHING back to "
            .. "this style's default settings: looks, colours, sizes, text, which bars are "
            .. "shown and where they sit.\n\nTo change one bar's look only, use its Bar style.",
        button1 = "Switch",
        button2 = CANCEL or "Cancel",
        -- A little lower than the game's top spot.
        OnShow = function(self)
            self:ClearAllPoints()
            self:SetPoint("TOP", UIParent, "TOP", 0, -220)
        end,
        OnAccept = function(_, data)
            if data == "aeppel" then config.SetAppelLook() else config.SetSkin(data) end
        end,
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
    }
    StaticPopupDialogs.APPELSWINGSFOREVER_CONFIRM_IMPORT = {
        text = "This saves it as a profile and replaces every AppelSwingsForever setting on this character. Continue?",
        button1 = YES or "Yes",
        button2 = NO or "No",
        OnAccept = function(_, data)
            local ok, info, count = config.ImportString(data and data.string)
            if ok then
                ShareSay(string.format("imported and saved as profile '%s' (%d values).", info, count or 0))
            else
                ShareSay(info or "that settings string could not be read.")
            end
        end,
        timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
    }

    StaticPopupDialogs.APPELSWINGSFOREVER_IMPORT = {
        text = "Paste a settings string here (Ctrl+V).",
        button1 = ACCEPT or "Accept",
        button2 = CANCEL or "Cancel",
        hasEditBox = true, editBoxWidth = 350, maxLetters = 0, maxBytes = 0,
        OnShow = function(self)
            local box = PopupBox(self)
            if box then box:SetText(""); box:SetFocus() end
        end,
        -- Checked before the confirm, so a bad paste says so straight away.
        OnAccept = function(self)
            local box = PopupBox(self)
            local str = box and box:GetText() or ""
            local settings, err = config.ParseShare(str)
            if not settings then
                ShareSay(err or "that settings string could not be read.")
                return
            end
            StaticPopup_Show("APPELSWINGSFOREVER_CONFIRM_IMPORT", nil, nil, { string = str })
        end,
        EditBoxOnEnterPressed = function(self)
            local parent = self:GetParent()
            local b = parent and parent.button1
            if b and b:GetScript("OnClick") then b:GetScript("OnClick")(b) end
        end,
        EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
        timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
    }
end
