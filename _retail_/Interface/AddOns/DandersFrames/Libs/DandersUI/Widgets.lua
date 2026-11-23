local addonName, NS = ...
local UI = NS.__DandersUI
if not UI then return end

local S = UI._state
local P = UI._priv
local C_PANEL, C_ELEMENT, C_BORDER, C_HOVER, C_TEXT, C_TEXT_DIM =
      UI.Colors.panel, UI.Colors.element, UI.Colors.border, UI.Colors.hover, UI.Colors.text, UI.Colors.textDim



local C_NOTICE = UI.Colors.notice
local SnapLen = UI.SnapLen
local SnapHeightEven = UI.SnapHeightEven
local CreateElementBackdrop = UI._priv.CreateElementBackdrop
local CreatePanelBackdrop = UI._priv.CreatePanelBackdrop
local StyleScrollBar = UI.StyleScrollBar
local MEDIA = UI.MEDIA

local CreateFrame, PixelUtil, GameTooltip = CreateFrame, PixelUtil, GameTooltip
local ipairs, pairs, type, format, unpack, wipe = ipairs, pairs, type, string.format, unpack, wipe
local math, tinsert, tostring, tonumber = math, table.insert, tostring, tonumber
local PlaySound, SOUNDKIT, InCombatLockdown, C_Timer = PlaySound, SOUNDKIT, InCombatLockdown, C_Timer
local strtrim, _G = strtrim, _G


local GetTime = GetTime or function() return 0 end















local function RefreshOwnerStates(parent)
    if parent and rawget(parent, "RefreshStates") then parent:RefreshStates() end
end



function UI:HideTooltip()
    GameTooltip:Hide()
end


























local function ResolveTooltipSpec(widget, label)
    local t = widget.tooltip
    if type(t) == "table" then


        if t.title == nil then t.title = label end
        return t
    end
    if type(t) == "string" and t ~= "" then
        return { title = label, lines = { t } }
    end




    if widget.tooltipText then
        return {
            title = widget.tooltipText,
            lines = widget.tooltipSubText and { widget.tooltipSubText } or nil,
        }
    end
    return nil
end





















local function ResolveDisableReason(host, widget)
    if not rawget(widget, "dfGreyed") then return nil end
    local reason = widget.disableReason
    if type(reason) == "function" then
        local ok, r = pcall(reason, host:Call("getSettingsDB"))
        reason = ok and r or nil
    end
    if type(reason) ~= "string" or reason == "" then return nil end
    return reason
end




local function HoverSpec(host, widget, label)
    local spec = ResolveTooltipSpec(widget, label)
    local reason = ResolveDisableReason(host, widget)
    if not reason then return spec end
    local out = { title = (spec and spec.title) or label, tone = spec and spec.tone,
                  icons = spec and spec.icons, iconSize = spec and spec.iconSize }
    if not out.title then return spec end
    local lines = { { text = reason, accent = true } }
    if spec and type(spec.lines) == "table" then
        for _, line in ipairs(spec.lines) do lines[#lines + 1] = line end
    end
    out.lines = lines
    return out
end
UI.ResolveDisableReason = ResolveDisableReason
UI.HoverSpec = HoverSpec

























function UI:AttachTooltip(widget, label, labelRegion, opts)
    local host = self
    opts = opts or {}
    if opts.noHit then return nil end



    local region = opts.hit or labelRegion
    if not region then return nil end

    local anchorTo = opts.hit or widget
    local hit = CreateFrame("Frame", nil, anchorTo)
    if opts.hit then


        hit:SetPoint("TOPLEFT", region, "TOPLEFT", 0, 0)
        hit:SetPoint("BOTTOMRIGHT", region, "BOTTOMRIGHT", 0, 0)
    else



        hit:SetPoint("TOPLEFT", region, "TOPLEFT", 0, 2)
        hit:SetPoint("BOTTOMRIGHT", region, "BOTTOMRIGHT", 0, -2)
    end
    hit:SetMouseMotionEnabled(true)
    hit:SetMouseClickEnabled(false)

    hit:SetFrameLevel((anchorTo:GetFrameLevel() or 0) + (opts.hit and 1 or 5))

    hit:SetScript("OnEnter", function()







        if widget.tooltipSpellID and host.ShowGameTooltip then
            host:ShowGameTooltip(hit, {
                spellID       = widget.tooltipSpellID,
                fallbackTitle = widget.tooltipSpellFallback,
            })
            return
        end
        local spec = HoverSpec(host, widget, label)
        if spec then host:ShowTooltip(hit, spec) end
    end)
    hit:SetScript("OnLeave", function() host:HideTooltip() end)

    widget.dfTooltipHit = hit
    return hit
end




UI.ButtonToneLabel = UI.ButtonToneLabel or {
    danger  = { 0.9, 0.45, 0.45 },
    success = { 0.4, 0.85, 0.5 },
}

function UI:StyleButton(btn, opts)
    local host = self
    opts = opts or {}
    if opts.width or opts.height then
        btn:SetSize(opts.width or btn:GetWidth(), opts.height or btn:GetHeight())
    end







    local bh = btn:GetHeight()
    if bh and bh > 0 then
        local sh = SnapHeightEven(btn, bh)
        if sh and math.abs(sh - bh) > 1e-4 then btn:SetHeight(sh) end
    end
    CreateElementBackdrop(btn)






    if opts.rounded and not rawget(btn, "RoundedSurface") then
        local radius = (type(opts.rounded) == "number") and opts.rounded or 6
        local surf = host:CreateRoundedSurface(btn, { radius = radius, borderWidth = 1 })
        if surf then
            local setColor, setBorder = btn.SetBackdropColor, btn.SetBackdropBorderColor
            if setColor then setColor(btn, 0, 0, 0, 0) end
            if setBorder then setBorder(btn, 0, 0, 0, 0) end
            btn.SetBackdropColor = function(_, r, g, b, a) surf:SetFillColor(r, g, b, a) end
            btn.SetBackdropBorderColor = function(_, r, g, b, a) surf:SetBorderColor(r, g, b, a) end
            btn.RoundedSurface = surf
        end
    end









    local iconOpt = opts.icon
    local iconGap = (iconOpt and iconOpt.gap) or 4
    local iconW = (iconOpt and (iconOpt.size or 18)) or 0
    local hasText = opts.text ~= nil and opts.text ~= ""
    local align = opts.align or "center"
    local leftPad = opts.leftPad or 12




    local toneLabel = opts.tone and UI.ButtonToneLabel[opts.tone] or nil

    if opts.text ~= nil then
        if not btn.Text then
            btn.Text = btn:CreateFontString(nil, "OVERLAY", opts.font or "DFFontHighlightSmall")





            if btn.SetFontString then btn:SetFontString(btn.Text) end
        end
        btn.Text:SetText(opts.text)
        if toneLabel then
            btn.Text:SetTextColor(toneLabel[1], toneLabel[2], toneLabel[3])
        else
            btn.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
        end






















        if opts.fitText ~= false then



















            local occupied = opts.icon and (iconW + iconGap) or 0
            local function FitToLabel()
                if not btn.Text then return end
                local tw = btn.Text:GetStringWidth() or 0


                if tw <= 0 then return end
                local needed = math.ceil(tw) + occupied



                if needed > (btn:GetWidth() or 0) then btn:SetWidth(needed + 10) end
            end
            FitToLabel()


            if not btn._dfFitScheduled and C_Timer and C_Timer.After then
                btn._dfFitScheduled = true
                C_Timer.After(0, function()
                    btn._dfFitScheduled = nil
                    FitToLabel()
                end)
            end
        end
    end

    if iconOpt then
        btn.Icon = btn.Icon or btn:CreateTexture(nil, "OVERLAY")
        btn.Icon:SetTexture(iconOpt.texture)
        btn.Icon:SetSize(iconW, iconW)
        if iconOpt.color then
            btn.Icon:SetVertexColor(iconOpt.color.r, iconOpt.color.g, iconOpt.color.b)
        elseif toneLabel then
            btn.Icon:SetVertexColor(toneLabel[1], toneLabel[2], toneLabel[3])
        end
    end


    if align == "left" then
        if iconOpt then
            btn.Icon:ClearAllPoints()
            btn.Icon:SetPoint("LEFT", leftPad, 0)
        end
        if btn.Text then
            btn.Text:ClearAllPoints()
            if iconOpt then
                btn.Text:SetPoint("LEFT", btn.Icon, "RIGHT", iconGap, 0)
            else
                btn.Text:SetPoint("LEFT", leftPad, 0)
            end
        end
    else
        if btn.Text then
            btn.Text:ClearAllPoints()

            btn.Text:SetPoint("CENTER", btn, "CENTER", (iconOpt and hasText) and (iconW + iconGap) / 2 or 0, 0)
        end
        if iconOpt then
            btn.Icon:ClearAllPoints()
            if hasText then
                btn.Icon:SetPoint("RIGHT", btn.Text, "LEFT", -iconGap, 0)
            else
                btn.Icon:SetPoint("CENTER", btn, "CENTER", 0, 0)
            end
        end
    end






    local accent = opts.accent





    if not accent then
        if opts.tone == "danger" then
            accent = { r = 1, g = 0.27, b = 0.27 }
        elseif opts.tone == "success" then
            accent = { r = 0.3, g = 0.8, b = 0.45 }
        end
    end
    local primary = opts.primary
    local fadeActiveText = opts.fadeActiveText




    local isTabStyle = opts.tab






    local wantStripe = isTabStyle and opts.tabStripe ~= false


    local ghost = opts.ghost




    local tinted = opts.tinted




    local neutralHover = opts.hoverTone == "neutral"





    local restBorder = opts.restBorderColor






    local segment = opts.segment
    local hl = btn:GetHighlightTexture() or btn:CreateTexture(nil, "HIGHLIGHT")
    hl:SetTexture("Interface\\Buttons\\WHITE8x8")
    hl:SetAllPoints(btn)
    btn.Highlight = hl

    if wantStripe then
        local stripe = btn:CreateTexture(nil, "OVERLAY")
        stripe:SetTexture("Interface\\Buttons\\WHITE8x8")
        stripe:SetHeight(3)
        stripe:SetPoint("BOTTOMLEFT", 0, 0)
        stripe:SetPoint("BOTTOMRIGHT", 0, 0)
        stripe:Hide()
        btn.dfTabStripe = stripe
    end






    local a0 = accent or host:GetAccent()
    local restColor = { r = a0.r, g = a0.g, b = a0.b }




    local function restBackdrop(self, a)
        restColor.r, restColor.g, restColor.b = a.r, a.g, a.b
        if segment then
            if self.dfActive then
                self:SetBackdropColor(a.r, a.g, a.b, 0.22)
                self:SetBackdropBorderColor(a.r, a.g, a.b, 0.55)
            else
                self:SetBackdropColor(0, 0, 0, 0)
                self:SetBackdropBorderColor(0, 0, 0, 0)
            end
            if self.Text then
                local c = self.dfActive and C_TEXT or C_TEXT_DIM
                self.Text:SetTextColor(c.r, c.g, c.b)
            end
            return
        end
        if isTabStyle then




            if self.dfActive then
                self:SetBackdropColor(a.r, a.g, a.b, 0.18)
            else
                self:SetBackdropColor(1, 1, 1, 0.05)
            end
            self:SetBackdropBorderColor(0, 0, 0, 0)
            return
        end
        if ghost then



            self:SetBackdropColor(1, 1, 1, 0.05)
            self:SetBackdropBorderColor(0, 0, 0, 0)
            return
        end
        if tinted then



            self:SetBackdropColor(a.r * 0.15, a.g * 0.15, a.b * 0.15, 0.9)
            self:SetBackdropBorderColor(a.r * 0.5, a.g * 0.5, a.b * 0.5, 0.8)
            return
        end
        if self.dfActive then



            self:SetBackdropColor(a.r * 0.3, a.g * 0.3, a.b * 0.3, 1)
            self:SetBackdropBorderColor(a.r * 0.6, a.g * 0.6, a.b * 0.6, 1)
        elseif primary then




            self:SetBackdropColor(a.r * 0.5, a.g * 0.5, a.b * 0.5, 1)
            self:SetBackdropBorderColor(a.r * 0.4, a.g * 0.4, a.b * 0.4, 1)
        elseif self.isTab and self.isActive then
            self:SetBackdropColor(C_PANEL.r, C_PANEL.g, C_PANEL.b, 1)
            self:SetBackdropBorderColor(C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.5)
        else
            self:SetBackdropColor(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 1)
            if restBorder then
                self:SetBackdropBorderColor(restBorder.r or restBorder[1],
                                            restBorder.g or restBorder[2],
                                            restBorder.b or restBorder[3],
                                            restBorder.a or restBorder[4] or 1)
            else
                self:SetBackdropBorderColor(C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.5)
            end
        end
    end









    local function applyWash(c)
        if segment then
            hl:SetVertexColor(c.r, c.g, c.b, 0)
        elseif neutralHover then
            hl:SetVertexColor(C_HOVER.r, C_HOVER.g, C_HOVER.b, 0.55)
        else
            hl:SetVertexColor(c.r, c.g, c.b, (isTabStyle or ghost) and 0.15 or 0.30)
        end
    end

    btn.ApplyThemeColor = function(c)



        if btn.dfDisabled then
            hl:SetVertexColor(c.r, c.g, c.b, 0)
            if (ghost or tinted) and btn.Text then btn.Text:SetTextColor(c.r, c.g, c.b) end
            if (ghost or tinted) and btn.Icon then btn.Icon:SetVertexColor(c.r, c.g, c.b) end
            return
        end
        applyWash(c)
        if isTabStyle then
            restBackdrop(btn, c)

            if btn.dfTabStripe then btn.dfTabStripe:SetColorTexture(c.r, c.g, c.b, 1) end
            if btn.dfActive and btn.Text then btn.Text:SetTextColor(c.r, c.g, c.b) end
        elseif ghost or tinted then
            restBackdrop(btn, c)
            if btn.Text then btn.Text:SetTextColor(c.r, c.g, c.b) end
            if btn.Icon then btn.Icon:SetVertexColor(c.r, c.g, c.b) end
        elseif segment then
            restBackdrop(btn, c)
        elseif primary or btn.dfActive then
            restBackdrop(btn, c)
        end
    end





    btn.SetActive = function(self, active)
        self.dfActive = active and true or false
        restBackdrop(self, accent or host:GetAccent())
        if isTabStyle then


            local a = accent or host:GetAccent()
            if self.dfTabStripe then
                self.dfTabStripe:SetColorTexture(a.r, a.g, a.b, 1)
                self.dfTabStripe:SetShown(self.dfActive)
            end
            if self.Text then
                if self.dfActive then
                    self.Text:SetTextColor(a.r, a.g, a.b)
                else
                    self.Text:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
                end
            end
        end
        if fadeActiveText then




            local a = self.dfActive and 0.7 or 1
            if self.Text then self.Text:SetAlpha(a) end
            if self.Icon then self.Icon:SetAlpha(a) end
        end
    end







    btn.SetDisabled = function(self, disabled)
        disabled = disabled and true or false







        if (self.dfDisabled and true or false) == disabled then return end
        self.dfDisabled = disabled
        if self.dfDisabled then
            self:SetBackdropColor(C_ELEMENT.r * 0.55, C_ELEMENT.g * 0.55, C_ELEMENT.b * 0.55, 0.6)
            self:SetBackdropBorderColor(C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.25)






            local wc = accent or host:GetAccent()
            hl:SetVertexColor(wc.r, wc.g, wc.b, 0)
            if self.Text then self.Text:SetAlpha(0.35) end
            if self.Icon then self.Icon:SetAlpha(0.35) end
        else
            self.ApplyThemeColor(accent or host:GetAccent())
            restBackdrop(self, accent or host:GetAccent())
            if self.Text then self.Text:SetAlpha(1) end
            if self.Icon then self.Icon:SetAlpha(1) end
        end
    end






    local nativeSetEnabled = btn.SetEnabled
    btn.SetEnabled = function(self, enabled)
        nativeSetEnabled(self, enabled)
        self:SetAlpha(enabled and 1 or 0.4)
    end

    btn.ApplyThemeColor(accent or host:GetAccent())
    if not accent then
        btn.UpdateTheme = function() btn.ApplyThemeColor(host:GetAccent()) end
        local root = opts.themeRoot or btn:GetParent()
        if root then
            root.ThemeListeners = root.ThemeListeners or {}
            table.insert(root.ThemeListeners, btn)
        end
    end

























    local function applyHoverState(self, hovered, rest)
        if segment then
            if self.dfDisabled or not self:IsEnabled() then return end
            if hovered and not self.dfActive then
                self:SetBackdropColor(C_HOVER.r, C_HOVER.g, C_HOVER.b, 1)
                self:SetBackdropBorderColor(0, 0, 0, 0)
                if self.Text then self.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b) end
            else
                restBackdrop(self, rest or accent or host:GetAccent())
            end
            return
        end
        if not hovered then
            if isTabStyle or ghost then return end
            if self:IsEnabled() and not self.dfDisabled then
                restBackdrop(self, rest or accent or host:GetAccent())
            end
            return
        end




        if not accent and not self.dfDisabled then applyWash(host:GetAccent()) end

        if isTabStyle or ghost or neutralHover then return end
        if self:IsEnabled() and not self.dfDisabled then
            local a = accent or host:GetAccent()
            if tinted then
                self:SetBackdropBorderColor(a.r, a.g, a.b, 1)
            elseif self.dfActive then


                self:SetBackdropBorderColor(a.r * 0.6, a.g * 0.6, a.b * 0.6, 1)
            else




                self:SetBackdropBorderColor(a.r * 0.4, a.g * 0.4, a.b * 0.4, 1)
            end
        end
    end






    function btn:SetHovered(hovered)


        if self.LockHighlight then
            if hovered then self:LockHighlight() else self:UnlockHighlight() end
        end
        applyHoverState(self, hovered)
    end

    btn:SetScript("OnEnter", function(self) applyHoverState(self, true) end)
    btn:SetScript("OnLeave", function(self) applyHoverState(self, false) end)













    btn:HookScript("OnHide", function(self) applyHoverState(self, false, restColor) end)
    return btn
end






































function UI:CreateSelectionMarker(parent, opts)
    opts = opts or {}
    local host = self
    local axis = opts.axis == "y" and "y" or "x"
    local thickness = opts.thickness or 3
    local dur = opts.duration or 0.12

    local marker = CreateFrame("Frame", nil, parent)


    marker:SetFrameLevel((parent:GetFrameLevel() or 1) + 5)
    marker:EnableMouse(false)
    if axis == "x" then marker:SetHeight(thickness) else marker:SetWidth(thickness) end
    local tex = marker:CreateTexture(nil, "OVERLAY")
    tex:SetTexture("Interface\\Buttons\\WHITE8x8")
    tex:SetAllPoints(marker)
    marker.Texture = tex
    marker:Hide()




    local function Place(target)
        marker:ClearAllPoints()
        if axis == "x" then
            marker:SetPoint("BOTTOMLEFT", target, "BOTTOMLEFT", 0, 0)
            marker:SetPoint("BOTTOMRIGHT", target, "BOTTOMRIGHT", 0, 0)
        else
            marker:SetPoint("TOPLEFT", target, "TOPLEFT", 0, 0)
            marker:SetPoint("BOTTOMLEFT", target, "BOTTOMLEFT", 0, 0)
        end
    end














    local owner
    local hooked = {}
    local function Follow(target)
        if hooked[target] then return end
        hooked[target] = true
        target:HookScript("OnHide", function(s) if owner == s then marker:Hide() end end)
        target:HookScript("OnShow", function(s) if owner == s then marker:Show() end end)
    end

    function marker:SetTo(target, color, instant)
        if not target then return self:Clear() end
        local c = color or opts.color or host:GetAccent()




        if c then tex:SetColorTexture(c.r, c.g, c.b, c.a or 1) end
        local prev = owner
        owner = target
        Follow(target)
        local canGlide = not instant and prev and prev ~= target and self:IsShown()
            and prev.IsShown and prev:IsShown()
        if canGlide and UI.Fx and UI.Fx.MoveTo then
            UI.Fx.MoveTo(self, function() Place(target) end, dur)
        else
            Place(target)
        end
        self:Show()
        return self
    end

    function marker:Clear()
        if UI.Fx and UI.Fx.Cancel then UI.Fx.Cancel(self) end
        owner = nil
        self:Hide()
        return self
    end




    function marker:ClearIf(target)
        if target and owner == target then self:Clear() end
        return self
    end

    function marker:GetOwner() return owner end

    return marker
end
UI.CreateSelectionMarkerNative = UI.CreateSelectionMarker



























function UI:SetLabelMark(btn, spec)
    if not btn then return nil end
    local text = rawget(btn, "Text")
    local mark = rawget(btn, "dfLabelMark")
    if not spec then
        if mark then
            mark:Hide()

            local rest = rawget(btn, "dfLabelMarkRest")
            if text and rest and rest[1] == "CENTER" then
                text:ClearAllPoints()
                text:SetPoint(rest[1], rest[2], rest[3], rest[4], rest[5])
            end
        end
        return nil
    end
    if not text then return nil end
    local size = spec.size or 12
    local gap = spec.gap or 3
    if not mark then
        mark = btn:CreateTexture(nil, "OVERLAY")
        btn.dfLabelMark = mark
    end
    mark:SetTexture(spec.texture)
    mark:SetSize(size, size)
    local c = spec.color or C_TEXT_DIM
    mark:SetVertexColor(c.r or c[1] or 1, c.g or c[2] or 1, c.b or c[3] or 1)
    mark:ClearAllPoints()
    mark:SetPoint("LEFT", text, "RIGHT", gap, 0)
    mark:Show()


    local rest = rawget(btn, "dfLabelMarkRest")
    if not rest then
        local p, rel, relP, x, y = text:GetPoint(1)
        if p then
            rest = { p, rel or btn, relP or p, x or 0, y or 0 }
            btn.dfLabelMarkRest = rest
        end
    end
    if rest and rest[1] == "CENTER" then
        text:ClearAllPoints()
        text:SetPoint("CENTER", rest[2], rest[3], rest[4] - (size + gap) / 2, rest[5])
    end
    if spec.grow then
        local tw = text:GetStringWidth() or 0
        if tw > 0 then
            local need = math.ceil(tw) + size + gap + 10
            if need > (btn:GetWidth() or 0) then btn:SetWidth(need) end
        end
    end
    return mark
end


function UI:CreateCloseButton(parent, opts)
    local host = self
    opts = opts or {}
    local size = opts.size or 20


    local restColor  = (opts.tone == "danger") and { r = 0.9, g = 0.45, b = 0.45 } or C_TEXT_DIM
    local hoverColor = (opts.tone == "danger") and { r = 1, g = 0.4, b = 0.4 } or { r = 1, g = 1, b = 1 }
    local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    host:StyleButton(btn, {
        width = size, height = size,
        tone = "danger",
        icon = {
            texture = MEDIA .. "Icons\\close.png",
            size = math.max(8, math.floor(size * 0.55)),
            color = restColor,
        },
    })
    btn:HookScript("OnEnter", function(self) self.Icon:SetVertexColor(hoverColor.r, hoverColor.g, hoverColor.b) end)
    btn:HookScript("OnLeave", function(self) self.Icon:SetVertexColor(restColor.r, restColor.g, restColor.b) end)
    btn:SetScript("OnClick", function(self)
        if opts.onClick then opts.onClick(self) end
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    end)






    if opts.tooltip then
        btn:HookScript("OnEnter", function(self)
            if type(opts.tooltip) == "table" then
                host:ShowTooltip(self, opts.tooltip)
            else
                host:ShowTooltip(self, { title = opts.tooltip, lines = opts.tooltipDesc and { opts.tooltipDesc } or nil })
            end
        end)
        btn:HookScript("OnLeave", function() host:HideTooltip() end)
    end
    return btn
end






























function UI:CreateGlyphButton(parent, opts)
    local host = self
    opts = opts or {}
    local size = opts.size or 16
    local iconSize = opts.iconSize or size

    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(opts.width or size, opts.height or size)

    local icon = btn:CreateTexture(nil, "OVERLAY")
    icon:SetSize(iconSize, iconSize)
    icon:SetPoint("CENTER", 0, 0)
    if opts.texture then icon:SetTexture(opts.texture) end
    if opts.rotation then icon:SetRotation(opts.rotation) end
    btn.Icon = icon

    local function unpackColor(c, dr, dg, db)
        if not c then return dr, dg, db end
        return c.r or c[1], c.g or c[2], c.b or c[3]
    end
    local hr, hg, hb = unpackColor(opts.hoverColor, 1, 1, 1)
    btn._glyphHover = true
    btn._glyphRest = { unpackColor(opts.color, C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b) }
    icon:SetVertexColor(unpack(btn._glyphRest))

    function btn:SetGlyph(texture, color)
        if texture then self.Icon:SetTexture(texture) end
        if color then self._glyphRest = { unpackColor(color) } end
        self.Icon:SetVertexColor(unpack(self._glyphRest))
    end

    function btn:SetGlyphHover(enabled)
        self._glyphHover = enabled and true or false
    end









    function btn:SetGlyphEnabled(enabled)
        enabled = enabled and true or false
        self:SetEnabled(enabled)
        self:SetGlyphHover(enabled)
        self:SetAlpha(enabled and 1 or 0.4)


        self.Icon:SetVertexColor(unpack(self._glyphRest))
    end








    local function GlyphTooltipSpec()
        local t = opts.tooltip


        if type(t) == "function" then t = t() end
        if type(t) == "table" then return t end
        if type(t) == "string" and t ~= "" then return { title = t } end
        return nil
    end
    btn:SetScript("OnEnter", function(self)
        if self._glyphHover then self.Icon:SetVertexColor(hr, hg, hb) end
        local spec = GlyphTooltipSpec()
        if spec then host:ShowTooltip(self, spec) end
    end)
    btn:SetScript("OnLeave", function(self)
        self.Icon:SetVertexColor(unpack(self._glyphRest))
        if opts.tooltip then host:HideTooltip() end
    end)
    if opts.onClick then
        btn:SetScript("OnClick", function(self) opts.onClick(self) end)
    end
    return btn
end





function UI:CreatePanelBackdrop(frame, opts)
    opts = opts or {}
    local bg = opts.bgColor or C_PANEL



    local bc = opts.borderColor
    return CreateElementBackdrop(frame, {
        outline     = opts.border ~= false,
        bgColor     = { bg.r or bg[1], bg.g or bg[2], bg.b or bg[3],
                        opts.bgAlpha or bg.a or 0.95 },
        borderColor = bc and { bc.r or bc[1], bc.g or bc[2], bc.b or bc[3],
                               bc.a or bc[4] or 1 }
                          or { C_BORDER.r, C_BORDER.g, C_BORDER.b, 1 },
    })
end






function UI:CreateElementBackdrop(frame, opts)
    return CreateElementBackdrop(frame, opts)
end


















function UI:CreateGroupBox(parent, opts)
    local host = self
    opts = opts or {}
    local pad = opts.padding or UI.Space.section
    local titleH = UI.RowHeight.groupTitle
    local box = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    box:SetSize(opts.width or 280, pad * 2 + titleH)
    box.padding = pad

    CreateElementBackdrop(box, {
        bgColor     = { 1, 1, 1, 0.03 },
        borderColor = { 1, 1, 1, 0.08 },
    })

    local title = box:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    title:SetPoint("TOPLEFT", box, "TOPLEFT", pad, -pad)
    title:SetPoint("TOPRIGHT", box, "TOPRIGHT", -pad, -pad)
    title:SetJustifyH("LEFT")
    title:SetText(opts.title or "")
    local a = host:GetAccent()
    title:SetTextColor(a.r, a.g, a.b)








    box._accentListener = function(c) title:SetTextColor(c.r, c.g, c.b) end
    host:RegisterAccentListener(box._accentListener, box)
    box.title = title

    local content = CreateFrame("Frame", nil, box)
    content:SetPoint("TOPLEFT", box, "TOPLEFT", pad, -(pad + titleH))
    content:SetPoint("TOPRIGHT", box, "TOPRIGHT", -pad, -(pad + titleH))
    content:SetHeight(1)
    box.content = content

    function box:SetContentHeight(h)
        h = math.max(h or 0, 1)
        content:SetHeight(h)
        self:SetHeight(pad + titleH + h + pad)
    end
    return box
end




function UI:PromptName(opts)
    opts = opts or {}
    self:ShowPopupInput({
        title       = opts.title,
        message     = opts.message,
        text        = opts.default or "",
        acceptLabel = opts.acceptLabel,
        maxLetters  = opts.maxLetters or 40,
        onAccept    = function(text)


            if opts.onAccept then opts.onAccept(strtrim(text or "")) end
        end,
    })
end













S.overrideDebugMode = false


local overrideWidgets = {}


local function IsOverrideDebugMode()
    return S.overrideDebugMode
end
UI.IsOverrideDebugMode = IsOverrideDebugMode


function UI:RefreshAllOverrideIndicators()
    for _, widget in ipairs(overrideWidgets) do
        if widget and widget.UpdateOverrideIndicators then
            widget:UpdateOverrideIndicators()
        end
    end

    if self.UpdatePositionOverrideIndicator then self.UpdatePositionOverrideIndicator() end
    self:Call("onIndicatorsRefreshed")
end


function UI.RegisterOverrideWidget(widget)
    table.insert(overrideWidgets, widget)
end










UI.OVERRIDE_MARKER_COLOR = { 1, 0.8, 0.2 }




function UI:CreateOverrideMarker(parent, size)
    local host = self
    size = size or 12
    local c = UI.OVERRIDE_MARKER_COLOR
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(size + 6, size + 6)






    if btn.SetPropagateMouseClicks and not InCombatLockdown() then btn:SetPropagateMouseClicks(true) end
    local icon = btn:CreateTexture(nil, "OVERLAY")
    icon:SetPoint("CENTER")
    icon:SetSize(size, size)
    icon:SetTexture(MEDIA .. "Icons\\dot.png")
    icon:SetVertexColor(c[1], c[2], c[3])
    btn.icon = icon
    btn:SetScript("OnEnter", function(s)
        if s.tooltipText then
            host:ShowTooltip(s, { title = s.tooltipText, lines = s.tooltipSubText and { s.tooltipSubText } or nil })
        end
    end)
    btn:SetScript("OnLeave", function() host:HideTooltip() end)
    btn:Hide()
    return btn
end





function UI:CreateOverrideResetButton(parent, opts)
    local host = self
    opts = opts or {}
    local size = opts.size or 18
    local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    host:StyleButton(btn, {
        width = size, height = size,
        tone = "danger",
        icon = { texture = MEDIA .. "Icons\\refresh.png", size = size - 6 },
    })
    btn:Hide()

    btn:HookScript("OnEnter", function(self)
        if opts.tooltip then
            host:ShowTooltip(self, { title = opts.tooltip, lines = opts.tooltipDesc and { opts.tooltipDesc } or nil })
        end
    end)
    btn:HookScript("OnLeave", function() host:HideTooltip() end)
    if opts.onClick then btn:SetScript("OnClick", opts.onClick) end
    return btn
end








































































local DOT_SIZE, DOT_HOLD_SIZE, DOT_HIT = 6, 10, 16
local DOT_HOLD_TIME = 0.6






local DOT_RING = 22
local DOT_RING_TRACK_ALPHA = 0.25




local COLOR_SWATCH_TEX = "Interface\\Buttons\\WHITE8X8"




function UI.FormatColorValue(c)
    if type(c) ~= "table" then return tostring(c) end
    local r, g, b = c.r or c[1] or 0, c.g or c[2] or 0, c.b or c[3] or 0
    local R = math.floor(r * 255 + 0.5)
    local G = math.floor(g * 255 + 0.5)
    local B = math.floor(b * 255 + 0.5)
    local s = format("|T%s:12:12:0:0:8:8:0:8:0:8:%d:%d:%d|t #%02X%02X%02X",
        COLOR_SWATCH_TEX, R, G, B, R, G, B)
    local a = c.a or c[4]
    if type(a) == "number" and a < 1 then
        s = format("%s  %d%%", s, math.floor(a * 100 + 0.5))
    end
    return s
end



local function DotSameValue(a, b)
    if a == b then return true end
    if type(a) ~= "table" or type(b) ~= "table" then return false end
    for k, v in pairs(a) do if b[k] ~= v then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
end

local function AddModifiedDot(host, container, lbl, dbTable, dbKey, onOverrideReset)
    local dot = container:CreateTexture(nil, "OVERLAY")
    dot:SetSize(DOT_SIZE, DOT_SIZE)
    dot:SetTexture(MEDIA .. "Icons\\dot.png")
    dot:SetVertexColor(C_NOTICE.r, C_NOTICE.g, C_NOTICE.b)
    dot:Hide()
    container.modifiedDot = dot



    local hit
    local holding, holdElapsed, holdDefault, holdWrite = false, 0, nil, nil

    local function FormatValue(v)
        local fmt = rawget(container, "FormatDotValue")
        if type(fmt) == "function" then
            local s = fmt(v)
            if s ~= nil then return tostring(s) end
        end
        local L = host.hooks.L
        if v == nil then return L["None"] end
        if type(v) == "boolean" then return v and L["On"] or L["Off"] end
        if type(v) == "table" and v.r then return UI.FormatColorValue(v) end
        return tostring(v)
    end



    local function ResetWriter(def)
        if def == nil or not dbTable then return nil end
        if rawget(container, "dotLocked") then return nil end
        local write = rawget(container, "DotWrite")
        if type(write) ~= "function" then return nil end
        local accepts = rawget(container, "DotAccepts")
        if type(accepts) == "function" and not accepts(def) then return nil end
        local read = rawget(container, "DotReadValue")
        if type(read) == "function" and not DotSameValue(read(), dbTable[dbKey]) then return nil end
        return write
    end





    local function HoldPlan()
        local L = host.hooks.L
        local kind = rawget(container, "modifiedDotKind")
        if kind == "overridden" then
            if onOverrideReset and not rawget(container, "dotLocked") then
                return onOverrideReset, nil, L["Click and hold to reset to your global value"]
            end
            return nil
        elseif kind == "runtime" then
            return nil
        end
        local def = host:Call("getDefaultValue", dbTable, dbKey)
        local write = ResetWriter(def)
        if write then
            local preset = host:Call("isPresetBaseline", dbTable, dbKey)
            return write, def, preset and L["Click and hold to reset to the preset"]
                or L["Click and hold to reset to the default"]
        end
        return nil
    end



    local function ShowDotTooltip()
        if not hit then return end
        local L = host.hooks.L
        local kind = rawget(container, "modifiedDotKind")
        local ov, globalValue = host:Call("getOverrideState", dbTable, dbKey)
        local inLayout = ov ~= nil and ov ~= "none"
        local def = host:Call("getDefaultValue", dbTable, dbKey)
        local preset = def ~= nil and host:Call("isPresetBaseline", dbTable, dbKey)
        local lines = {}
        if def ~= nil then
            lines[#lines + 1] = format(preset and L["Preset: %s"] or L["Default: %s"], FormatValue(def))
        end
        if inLayout then lines[#lines + 1] = format(L["Global: %s"], FormatValue(globalValue)) end


        local current
        if dbTable then
            current = dbTable[dbKey]
        else
            local read = rawget(container, "DotReadValue")
            if type(read) == "function" then current = read() end
        end
        lines[#lines + 1] = format(inLayout and L["This layout: %s"] or L["Current: %s"], FormatValue(current))
        local _, _, hint = HoldPlan()
        if hint then
            lines[#lines + 1] = { text = hint, hint = true }
        elseif kind == "runtime" then
            lines[#lines + 1] = { text = L["To change this, edit the layout in Auto Layouts."], hint = true }
        end
        local title = (kind == "overridden" and L["Set by this auto layout"])
            or (kind == "runtime" and L["Set by the active auto layout"])
            or (preset and L["Changed from preset"])
            or L["Changed from default"]
        host:ShowTooltip(hit, { title = title, lines = lines })
    end

    local ringTrack, ringFill

    local HoldUpdate
    local function CancelHold()
        if not holding then return end
        holding, holdElapsed, holdDefault, holdWrite = false, 0, nil, nil
        hit:SetScript("OnUpdate", nil)
        dot:SetSize(DOT_SIZE, DOT_SIZE)
        if ringTrack then ringTrack:Hide() end
        if ringFill then ringFill:Hide() end
    end



    HoldUpdate = function(_, elapsed)
        if InCombatLockdown() then CancelHold(); return end
        holdElapsed = holdElapsed + (elapsed or 0)
        if holdElapsed < DOT_HOLD_TIME then
            local s = DOT_SIZE + (DOT_HOLD_SIZE - DOT_SIZE) * (holdElapsed / DOT_HOLD_TIME)
            dot:SetSize(s, s)
            return
        end
        local write, def = holdWrite, holdDefault
        CancelHold()



        write(def)
        container:UpdateModifiedDot()
        if dot:IsShown() then



            ShowDotTooltip()
        else
            host:HideTooltip()
        end
    end

    local function StartHold()
        if holding or InCombatLockdown() then return end
        local write, arg = HoldPlan()
        if not write then return end
        holding, holdElapsed, holdDefault, holdWrite = true, 0, arg, write
        hit:SetScript("OnUpdate", HoldUpdate)


        local r, g, b = dot:GetVertexColor()
        if ringTrack then
            ringTrack:SetVertexColor(r, g, b, DOT_RING_TRACK_ALPHA)
            ringTrack:Show()
        end
        if ringFill then
            if ringFill.SetSwipeColor then ringFill:SetSwipeColor(r, g, b, 1) end
            ringFill:Show()
            ringFill:SetCooldown(GetTime(), DOT_HOLD_TIME)
        end
    end

    local function EnsureHit()
        if hit then return hit end
        hit = CreateFrame("Frame", nil, container)
        hit:SetSize(DOT_HIT, DOT_HIT)

        hit:EnableMouse(true)


        hit:SetFrameLevel((container:GetFrameLevel() or 0) + 6)
        hit:SetScript("OnEnter", ShowDotTooltip)
        hit:SetScript("OnLeave", function()
            CancelHold()
            host:HideTooltip()
        end)
        hit:SetScript("OnMouseDown", function(_, button)
            if button == "LeftButton" then StartHold() end
        end)
        hit:SetScript("OnMouseUp", function() CancelHold() end)
        hit:SetScript("OnHide", function() CancelHold() end)



        ringTrack = hit:CreateTexture(nil, "ARTWORK")
        ringTrack:SetTexture(MEDIA .. "DF_Ring")
        ringTrack:SetSize(DOT_RING, DOT_RING)
        ringTrack:SetPoint("CENTER", dot, "CENTER", 0, 0)
        ringTrack:Hide()
        ringFill = CreateFrame("Cooldown", nil, hit)
        ringFill:SetSize(DOT_RING, DOT_RING)
        ringFill:SetPoint("CENTER", dot, "CENTER", 0, 0)
        if ringFill.SetSwipeTexture then ringFill:SetSwipeTexture(MEDIA .. "DF_Ring") end

        if ringFill.SetReverse then ringFill:SetReverse(true) end
        if ringFill.SetDrawEdge then ringFill:SetDrawEdge(false) end
        if ringFill.SetDrawBling then ringFill:SetDrawBling(false) end
        if ringFill.SetHideCountdownNumbers then ringFill:SetHideCountdownNumbers(true) end
        ringFill:Hide()
        hit.ringTrack, hit.ringFill = ringTrack, ringFill

        hit:Hide()
        container.modifiedDotHit = hit
        return hit
    end





    container.UpdateModifiedDot = function(self)



        local ov = host:Call("getOverrideState", dbTable, dbKey)
        local kind
        if ov == "overridden" or ov == "runtime" then
            kind = ov
        elseif host:Call("isModifiedDefault", dbTable, dbKey) then
            kind = "default"
        end
        container.modifiedDotKind = kind
        local on = kind ~= nil
        if on then
            local c = (kind ~= "default") and host:Call("accentFor", true) or C_NOTICE
            dot:SetVertexColor(c.r, c.g, c.b)




            local anchor = rawget(container, "modifiedDotLabel") or lbl
            local x = (anchor:GetStringWidth() or 0)
            local maxX = rawget(container, "modifiedDotMaxX")
            if type(maxX) == "number" and x > maxX then x = maxX end
            dot:ClearAllPoints()
            dot:SetPoint("LEFT", anchor, "LEFT", x + 4, 0)




            local h = EnsureHit()
            h:ClearAllPoints()
            h:SetPoint("CENTER", anchor, "LEFT", x + 4 + DOT_SIZE / 2, 0)
        end
        dot:SetShown(on)
        if hit then hit:SetShown(on) end
        return on, kind
    end
    return dot
end
P.AddModifiedDot = AddModifiedDot

local function AddOverrideIndicators(host, container, lbl, dbKey, onReset, verticalOffset, optionsMap, dbTable)
    local L = host.hooks.L

    if dbTable and rawget(dbTable, "_skipOverrideIndicators") then return end
    verticalOffset = verticalOffset or 0
    container.overrideOptionsMap = optionsMap
    


    local resetBtn = host:CreateOverrideResetButton(container, {
        tooltip = L["Reset to Global"],
        tooltipDesc = L["Reset this setting to its global value."],
        onClick = function() if onReset then onReset() end end,
    })
    resetBtn:SetPoint("TOPRIGHT", container, "TOPRIGHT", 0, verticalOffset)
    container.overrideResetBtn = resetBtn

    local starBtn = host:CreateOverrideMarker(container)
    starBtn:SetPoint("RIGHT", resetBtn, "LEFT", -2, 0)
    container.overrideStar = starBtn


    local globalText = container:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    globalText:SetPoint("LEFT", lbl, "RIGHT", 4, 0)
    globalText:SetTextColor(0.4, 0.4, 0.4)
    globalText:Hide()
    container.overrideGlobalText = globalText
    

    local checkIcon = container:CreateTexture(nil, "OVERLAY")
    checkIcon:SetSize(8, 8)
    checkIcon:SetTexture(MEDIA .. "Icons\\check.png")
    checkIcon:SetVertexColor(0.3, 0.7, 0.3)
    checkIcon:Hide()
    container.overrideCheckIcon = checkIcon
    

    container.overrideDbKey = dbKey











    AddModifiedDot(host, container, lbl, dbTable, dbKey, onReset)





    container.UpdateOverrideIndicators = function(self, currentValue)
        if self.UpdateModifiedDot then self:UpdateModifiedDot() end
        local debug = S.overrideDebugMode and true or false
        self.overrideStar:SetShown(debug)
        self.overrideResetBtn:SetShown(debug)
        self.overrideCheckIcon:Hide()
        if debug then
            self.overrideGlobalText:SetText("(debug)")
            self.overrideGlobalText:SetTextColor(1, 0.8, 0.2)
        end
        self.overrideGlobalText:SetShown(debug)
    end
    

    table.insert(overrideWidgets, container)
    
    return container
end
P.AddOverrideIndicators = AddOverrideIndicators



local function AddOrderListOverrideIndicators(host, container, dbKey, onReset, dbTable)
    local L = host.hooks.L

    local resetBtn = host:CreateOverrideResetButton(container, {
        tooltip = L["Reset to Global Order"],
        onClick = function() if onReset then onReset() end end,
    })
    resetBtn:SetPoint("TOPRIGHT", container, "TOPRIGHT", 0, 14)
    container.overrideResetBtn = resetBtn

    local starBtn = host:CreateOverrideMarker(container)
    starBtn:SetPoint("RIGHT", resetBtn, "LEFT", -2, 0)
    container.overrideStar = starBtn
    local starIcon = starBtn.icon


    local modifiedText = container:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    modifiedText:SetPoint("RIGHT", starIcon, "LEFT", -2, 0)
    modifiedText:SetText(L["Modified"])
    modifiedText:SetTextColor(1, 0.8, 0.2, 0.8)
    modifiedText:Hide()
    container.overrideModifiedText = modifiedText
    

    container.overrideDbKey = dbKey
    

    container.UpdateOverrideIndicators = function(self, currentValue)

        if S.overrideDebugMode then
            self.overrideStar:Show()
            self.overrideResetBtn:Show()
            self.overrideModifiedText:SetText("Modified (debug)")
            self.overrideModifiedText:Show()
            return
        end
        
        local state = host:Call("getOverrideState", dbTable, dbKey)
        local on = (state == "overridden")
        self.overrideStar:SetShown(on)
        self.overrideResetBtn:SetShown(on)
        self.overrideModifiedText:SetShown(on)

        local c = on and host:Call("accentFor", true)
        if c then
            self.overrideStar.icon:SetVertexColor(c.r, c.g, c.b)
            self.overrideModifiedText:SetTextColor(c.r, c.g, c.b, 0.8)
        end
        if on then
            self.overrideStar.tooltipText = L["Set by this auto layout"]
            self.overrideStar.tooltipSubText = L["This layout changes the order. Use the reset button to go back to your global order."]
        end
    end


    table.insert(overrideWidgets, container)
end
P.AddOrderListOverrideIndicators = AddOrderListOverrideIndicators

















function UI:StyleCheckButton(cb, opts)
    local host = self
    opts = opts or {}
    PixelUtil.SetSize(cb, opts.size or 18, opts.size or 18)
    CreateElementBackdrop(cb)

    local check = cb.Check or cb:CreateTexture(nil, "OVERLAY")
    check:SetTexture("Interface\\Buttons\\WHITE8x8")
    local cs = opts.checkSize or 10
    PixelUtil.SetSize(check, cs, cs)
    PixelUtil.SetPoint(check, "CENTER", cb, "CENTER", 0, 0)

    local accent = opts.accent
    local col = accent or host:GetAccent()
    cb.Check = check



    if opts.manualCheck then
        check:Hide()
    else
        cb:SetCheckedTexture(check)
    end





    local hl = cb:CreateTexture(nil, "HIGHLIGHT")
    hl:SetTexture("Interface\\Buttons\\WHITE8x8")
    hl:SetAllPoints(cb)
    cb.Highlight = hl




    cb.ApplyThemeColor = function(c)
        check:SetVertexColor(c.r, c.g, c.b)
        hl:SetVertexColor(c.r, c.g, c.b, 0.35)
    end
    cb.ApplyThemeColor(col)

    if not accent then
        cb.UpdateTheme = function()
            cb.ApplyThemeColor(host:GetAccent())
        end
        local root = opts.themeRoot or cb:GetParent()
        if root then
            root.ThemeListeners = root.ThemeListeners or {}
            table.insert(root.ThemeListeners, cb)
        end
    end
    return check
end







































local INPUT_FILL = { 0, 0, 0, 0.5 }
local INPUT_EDGE = { 0.3, 0.3, 0.3, 1 }



UI.InputColors = { fill = INPUT_FILL, edge = INPUT_EDGE }





function UI:StyleEditBox(eb, opts)
    opts = opts or {}
    CreateElementBackdrop(eb, {
        bgColor     = INPUT_FILL,
        borderColor = INPUT_EDGE,
    })
    if not opts.skipFont then
        eb:SetFontObject(DFFontHighlightSmall)
        eb:SetTextInsets(5, 5, opts.multiline and 5 or 0, opts.multiline and 5 or 0)
    end



    if opts.multiline then
        eb:SetMultiLine(true)
        eb:SetAutoFocus(false)
    end
    return eb
end





































local TEXTAREA_PAD    = 4
local TEXTAREA_GUTTER = 18

function UI:CreateTextArea(parent, opts)
    opts = opts or {}

    local well = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    if opts.width and opts.height then well:SetSize(opts.width, opts.height) end
    local pad = opts.plain and 0 or TEXTAREA_PAD
    if not opts.plain then
        CreateElementBackdrop(well, {
            bgColor     = opts.bgColor or INPUT_FILL,
            borderColor = opts.borderColor or INPUT_EDGE,
        })
    end

    local scroll = CreateFrame("ScrollFrame", nil, well, "ScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", pad, -pad)
    scroll:SetPoint("BOTTOMRIGHT", -(pad + TEXTAREA_GUTTER), pad)
    StyleScrollBar(scroll)

    local eb = CreateFrame("EditBox", nil, scroll)
    eb:SetMultiLine(true)
    eb:SetAutoFocus(false)
    if opts.fontSize then
        self:SetSettingsFont(eb, opts.fontSize, opts.fontFlags or "")
    else
        eb:SetFontObject(opts.fontObject or DFFontHighlightSmall)
    end
    eb:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    local inset = opts.insets or (opts.plain and 0 or TEXTAREA_PAD)
    eb:SetTextInsets(inset, inset, inset, inset)
    if opts.maxLetters then eb:SetMaxLetters(opts.maxLetters) end
    eb:SetScript("OnEscapePressed", opts.onEscape or function(s) s:ClearFocus() end)
    scroll:SetScrollChild(eb)










    local heightSeeded = false
    local function SyncSize(w, h)
        if w and w > 0 then eb:SetWidth(w) end
        if h and h > 0 and not heightSeeded then
            heightSeeded = true
            eb:SetHeight(h)
        end
    end
    scroll:SetScript("OnSizeChanged", function(_, w, h) SyncSize(w, h) end)
    SyncSize(scroll:GetWidth(), scroll:GetHeight())



    well:EnableMouse(true)
    well:SetScript("OnMouseDown", function() eb:SetFocus() end)
    scroll:EnableMouse(true)
    scroll:SetScript("OnMouseDown", function() eb:SetFocus() end)

    well.EditBox, well.ScrollFrame = eb, scroll
    well.GetText       = function(_) return eb:GetText() end
    well.HighlightText = function(_, ...) eb:HighlightText(...) end
    well.SetFocus      = function(_) eb:SetFocus() end
    well.ClearFocus    = function(_) eb:ClearFocus() end
    well.SetText       = function(_, text)
        eb:SetText(text or "")
        eb:SetCursorPosition(0)
    end



    well.SetEnabled = function(self, enabled)
        self:SetAlpha(enabled and 1 or 0.4)
        eb:SetEnabled(enabled)
    end



    if opts.readOnly then
        local locked = opts.text or ""
        eb:SetScript("OnTextChanged", function(s, user)
            if user and s:GetText() ~= locked then
                s:SetText(locked)
                s:HighlightText()
            end
        end)
        well.SetText = function(_, text)
            locked = text or ""
            eb:SetText(locked)
            eb:SetCursorPosition(0)
        end
    elseif opts.onTextChanged then
        eb:SetScript("OnTextChanged", function(s, user)
            opts.onTextChanged(s:GetText(), user)
        end)
    end

    if opts.text then well:SetText(opts.text) end
    if opts.autoFocus then
        eb:SetAutoFocus(true)
        eb:SetFocus()
        eb:HighlightText()
    end

    return well
end















































function UI:CreateSlider(parent, opts)
    local host = self
    opts = opts or {}
    local label = opts.label or ""
    local minVal, maxVal, step = opts.min or 0, opts.max or 1, opts.step or 1
    local callback = opts.onChanged
    local lightweightUpdate = opts.lightweight
    local usePreviewMode = opts.previewMode
    local accentColor = opts.accent
    local customGet, customSet = opts.get, opts.set
    local dbTable = opts.dbRef and opts.dbRef.db or nil
    local dbKey = opts.dbRef and opts.dbRef.key or nil
    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(260, 50)
    container.preferredHeight = UI.RowHeight.slider
    container.rowKind = "slider"
    container.fixedRowHeight = true
    

    local lbl = container:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    lbl:SetPoint("TOPLEFT", 0, 0)
    lbl:SetText(label)
    lbl:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)



    if dbKey and type(dbKey) == "string" then
        local function onReset()
            local globalVal = host:Call("resetOverride", dbTable, dbKey)
            if globalVal ~= nil then

                if container.slider then
                    container.slider:SetValue(globalVal)
                end
                if container.UpdateOverrideIndicators then
                    container:UpdateOverrideIndicators(globalVal)
                end
                host:Call("refreshNow")
            end
        end
        AddOverrideIndicators(host, container, lbl, dbKey, onReset, 6, nil, dbTable)
    end





    local track = CreateFrame("Frame", nil, container, "BackdropTemplate")
    track:SetPoint("TOPLEFT", 0, SnapLen(track, -18) or -18)
    track:SetHeight(SnapLen(track, 8) or 8)
    CreateElementBackdrop(track)
    

    local fill = track:CreateTexture(nil, "ARTWORK")
    fill:SetPoint("LEFT", 1, 0)
    fill:SetHeight(6)
    local c = accentColor or host:GetAccent()
    fill:SetColorTexture(c.r, c.g, c.b, 0.8)
    

    local slider = CreateFrame("Slider", nil, container)


    slider:SetPoint("TOPLEFT", 0, SnapLen(slider, -18) or -18)
    slider:SetHeight(SnapLen(slider, 8) or 8)
    slider:SetOrientation("HORIZONTAL")
    slider:SetMinMaxValues(minVal, maxVal)
    slider:SetValueStep(step)














    slider:SetObeyStepOnDrag(false)
    slider:SetHitRectInsets(-4, -4, -8, -8)
    container.slider = slider
    



    local isDragging = false






    local hasDragHooks = host:Hook("onDragStart") ~= nil


    local pendingValue, lastPreviewed = nil, nil









    local lastQuantized


    local sliderUsePreviewMode = usePreviewMode or false
    

    local thumb = slider:CreateTexture(nil, "OVERLAY")
    thumb:SetSize(12, 16)
    thumb:SetColorTexture(c.r, c.g, c.b, 1)
    slider:SetThumbTexture(thumb)
    

    local input = CreateFrame("EditBox", nil, container, "BackdropTemplate")
    input:SetSize(50, 20)



    input:SetPoint("TOPRIGHT", 0, -12)
    track:SetPoint("RIGHT", input, "LEFT", -8, 0)
    slider:SetPoint("RIGHT", input, "LEFT", -8, 0)
    CreateElementBackdrop(input)
    input:SetFontObject(DFFontHighlightSmall)
    input:SetJustifyH("CENTER")
    input:SetAutoFocus(false)
    input:SetTextInsets(2, 2, 0, 0)
    









    local RefreshBubble

    local function UpdateFill()
        local val = slider:GetValue()
        local pct = (val - minVal) / (maxVal - minVal)


        local usable = (track:GetWidth() or 0) - 2
        if usable < 1 then usable = 1 end
        fill:SetWidth(math.max(1, pct * usable))



        if RefreshBubble then RefreshBubble(pct, usable) end
    end



    track:SetScript("OnSizeChanged", function() UpdateFill() end)
    
    container.SetEnabled = function(self, enabled)
        self.dotLocked = not enabled
        slider:SetEnabled(enabled)



        self:SetAlpha(enabled and 1 or 0.4)
        input:EnableMouse(enabled)
        input:SetEnabled(enabled)
        local tc = accentColor or host:GetAccent()
        if enabled then
            lbl:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
            thumb:SetColorTexture(tc.r, tc.g, tc.b, 1)
            fill:SetColorTexture(tc.r, tc.g, tc.b, 0.8)
        else
            lbl:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
            thumb:SetColorTexture(0.4, 0.4, 0.4, 1)
            fill:SetColorTexture(0.4, 0.4, 0.4, 0.5)
        end
    end
    





    container.ApplyThemeColor = function(c)
        local nc = accentColor or c
        if nc and slider:IsEnabled() then
            thumb:SetColorTexture(nc.r, nc.g, nc.b, 1)
            fill:SetColorTexture(nc.r, nc.g, nc.b, 0.8)
        end
    end




    container.UpdateTheme = function()
        container.ApplyThemeColor(host:GetAccent())
    end
    if not parent.ThemeListeners then parent.ThemeListeners = {} end
    table.insert(parent.ThemeListeners, container)
    
    local suppressCallback = false























    local stepFactor = 1
    local function DecimalsOf(n)
        local d, s = 0, math.abs(n or 0)
        while d < 6 and math.abs(s - math.floor(s + 0.5)) > 1e-9 do
            s = s * 10
            d = d + 1
        end
        return d
    end
    local function RecomputeStepFactor()
        local d = DecimalsOf(step)
        local dm = DecimalsOf(minVal)
        if dm > d then d = dm end
        stepFactor = 10 ^ d
    end
    RecomputeStepFactor()








    local function Quantize(v)
        if v == nil then return nil end
        if step and step > 0 then
            v = minVal + math.floor((v - minVal) / step + 0.5 + 1e-9) * step
            v = math.floor(v * stepFactor + 0.5) / stepFactor
        end
        if v < minVal then v = minVal elseif v > maxVal then v = maxVal end
        return v
    end


    local function FormatValue(val)
        if val == math.floor(val) then
            return string.format("%d", val)
        elseif val * 10 == math.floor(val * 10) then
            return string.format("%.1f", val)
        else
            return string.format("%.2f", val)
        end
    end
    































    local bubble, lastText
    local function EnsureBubble()
        if bubble then return bubble end
        bubble = CreateFrame("Frame", nil, container, "BackdropTemplate")
        bubble:EnableMouse(false)
        bubble:SetFrameLevel((container:GetFrameLevel() or 0) + 10)
        CreateElementBackdrop(bubble)
        bubble.Text = bubble:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        bubble.Text:SetPoint("CENTER", 0, 0)
        bubble.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)



        local sample = FormatValue(maxVal)
        if #FormatValue(minVal) > #sample then sample = FormatValue(minVal) end
        if step < 1 then sample = sample .. ".00" end
        bubble.Text:SetText(sample)
        lastText = sample
        bubble:SetSize(math.max(28, math.ceil(bubble.Text:GetStringWidth() or 0) + 10), 16)
        bubble:Hide()
        container.dragBubble = bubble
        return bubble
    end




























    local bubbleAnchor, bubbleClampX

    local function PlaceBubble(pct, usable)
        if not bubble then return end
        local span = maxVal - minVal
        if span <= 0 then
            pct = 0
        elseif not pct then
            pct = (slider:GetValue() - minVal) / span
        end
        if not usable then
            usable = (track:GetWidth() or 0) - 2
            if usable < 1 then usable = 1 end
        end
        local half = (bubble:GetWidth() or 0) / 2
        local cw = container:GetWidth() or 0
        local x = 1 + pct * usable
        local want, wx = "thumb", nil
        if cw > half * 2 then
            if x < half then want, wx = "left", half
            elseif x > cw - half then want, wx = "right", cw - half end
        end



        if want == bubbleAnchor and wx == bubbleClampX then return end
        bubbleAnchor, bubbleClampX = want, wx
        bubble:ClearAllPoints()
        if want == "thumb" then
            bubble:SetPoint("BOTTOM", thumb, "TOP", 0, 2)
        else










            local h = slider:GetHeight() or 8
            bubble:SetPoint("BOTTOM", slider, "TOPLEFT", wx, (16 - h) / 2 + 2)
        end
    end

    RefreshBubble = function(pct, usable)
        if not (bubble and bubble:IsShown()) then return end



        local s = FormatValue(Quantize(slider:GetValue()))
        if s ~= lastText then
            lastText = s
            bubble.Text:SetText(s)
        end
        PlaceBubble(pct, usable)
    end

    local function ShowBubble()
        local b = EnsureBubble()
        if UI.Fx and UI.Fx.Cancel then UI.Fx.Cancel(b) end
        b:Show()
        b:SetAlpha(1)
        RefreshBubble()
    end





    local function HideBubble()
        if not (bubble and bubble:IsShown()) then return end
        if UI.Fx and UI.Fx.FadeOut then
            UI.Fx.FadeOut(bubble, 0.15, function() bubble:Hide() end)
        else
            bubble:Hide()
        end
    end




    local function ReadValue()
        if customGet then return customGet() end
        if dbTable then return dbTable[dbKey] end
        return nil
    end
    local function WriteValue(v)
        if customSet then return customSet(v) end
        if dbTable then dbTable[dbKey] = v end
    end

    local function UpdateValue(val)
        val = val or minVal
        suppressCallback = true
        slider:SetValue(val)
        suppressCallback = false
        input:SetText(FormatValue(val))
        UpdateFill()

        if container.UpdateOverrideIndicators then
            container:UpdateOverrideIndicators(val)
        end
    end
    



    container.RefreshValue = function(self)
        local v = ReadValue()
        if v ~= nil then UpdateValue(math.max(minVal, math.min(maxVal, v))) end
    end



    container.refreshValue = container.RefreshValue



    container.SetRange = function(self, newMin, newMax)
        if newMin ~= minVal or newMax ~= maxVal then
            minVal, maxVal = newMin, newMax
            slider:SetMinMaxValues(minVal, maxVal)


            RecomputeStepFactor()
        end
        self:RefreshValue()
    end













    local function SettleThumb()
        local raw = slider:GetValue()
        local q = Quantize(raw)
        if q ~= nil and q ~= raw then
            suppressCallback = true
            slider:SetValue(q)
            suppressCallback = false
            UpdateFill()
        end
        return q
    end









    local function ReleaseDrag()
        if not isDragging then return end
        isDragging = false
        slider:SetScript("OnUpdate", nil)
        pendingValue, lastPreviewed = nil, nil


        local settled = SettleThumb()
        HideBubble()

        host:Call("onDragStop")
        if callback then callback() end
        host:Call("refreshNow")
        RefreshOwnerStates(parent)


        if container.UpdateOverrideIndicators then
            container:UpdateOverrideIndicators(settled)
        end
    end




    local function OnDragUpdate()







        if isDragging and IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then


            ReleaseDrag()
            return
        end
        if pendingValue ~= nil and pendingValue ~= lastPreviewed then
            lastPreviewed = pendingValue
            if lightweightUpdate then lightweightUpdate() end
        end
    end


    slider:SetScript("OnMouseDown", function(self, button)
        if button == "LeftButton" then
            isDragging = true





            lastQuantized = nil



            ShowBubble()
            local funcName = lightweightUpdate and ((dbKey or label or "slider") .. " lightweight") or nil
            host:Call("onDragStart", lightweightUpdate, funcName, sliderUsePreviewMode)
            if hasDragHooks then
                pendingValue, lastPreviewed = nil, nil
                slider:SetScript("OnUpdate", OnDragUpdate)
            end
        end
    end)


    slider:SetScript("OnMouseUp", function(self, button)
        if button ~= "LeftButton" then return end
        if hasDragHooks then

            ReleaseDrag()
            return
        end



        if isDragging then
            isDragging = false



            local settled = SettleThumb()
            HideBubble()
            host:Call("onDragStop")





            RefreshOwnerStates(parent)

            if container.UpdateOverrideIndicators then
                container:UpdateOverrideIndicators(settled)
            end
        end
    end)












    slider:SetScript("OnHide", function()
        if isDragging then
            isDragging = false
            slider:SetScript("OnUpdate", nil)
            pendingValue, lastPreviewed = nil, nil
            host:Call("onDragStop")
        end





        if bubble and bubble:IsShown() then
            if UI.Fx and UI.Fx.Cancel then UI.Fx.Cancel(bubble) end
            bubble:Hide()
        end
    end)

    slider:SetScript("OnShow", function()
        local v = ReadValue()
        if v ~= nil then UpdateValue(v) end
    end)

    slider:SetScript("OnValueChanged", function(self, value)
        if suppressCallback then return end
        if not (dbTable or customSet) then return end
        value = Quantize(value)







        if isDragging and value == lastQuantized then
            UpdateFill()
            return
        end
        lastQuantized = value


        if dbKey and host:Call("interceptWrite", dbTable, dbKey, value) then
            if not input:HasFocus() then input:SetText(FormatValue(value)) end
            UpdateFill()
            if container.UpdateOverrideIndicators then container:UpdateOverrideIndicators(value) end
            return
        end

        WriteValue(value)










        if dbKey then host:Call("onSettingWritten", dbTable, dbKey, value, label, callback) end

        if not input:HasFocus() then
            input:SetText(FormatValue(value))
        end
        UpdateFill()





        if hasDragHooks and isDragging then
            pendingValue = value
            return
        end




        host:Call("refresh")
        if callback and not host:Call("isDragging") then
            callback()
        end



        if not isDragging then RefreshOwnerStates(parent) end
    end)
    


    local function CommitValue(val)
        val = math.max(minVal, math.min(maxVal, val))


        if dbKey and host:Call("interceptWrite", dbTable, dbKey, val) then
            input:SetText(FormatValue(val))
            suppressCallback = true
            slider:SetValue(val)
            suppressCallback = false
            UpdateFill()
            if container.UpdateOverrideIndicators then container:UpdateOverrideIndicators(val) end
            return
        end

        WriteValue(val)
        suppressCallback = true
        slider:SetValue(val)
        suppressCallback = false


        input:SetText(FormatValue(val))
        UpdateFill()



        if dbKey then host:Call("onSettingWritten", dbTable, dbKey, val, label, callback) end


        if container.UpdateOverrideIndicators then
            container:UpdateOverrideIndicators(val)
        end








        if callback then
            callback()
        end


        host:Call("refreshNow")
        RefreshOwnerStates(parent)
    end

    input:SetScript("OnEnterPressed", function(self)
        local val = tonumber(self:GetText())
        if val then
            CommitValue(val)
        else
            local v = ReadValue(); if v ~= nil then UpdateValue(v) end
        end
        self:ClearFocus()
    end)




    container.DotWrite = CommitValue
    container.DotReadValue = ReadValue
    container.DotAccepts = function(v)
        return type(v) == "number" and v >= minVal and v <= maxVal
    end
    container.FormatDotValue = function(v)
        if type(v) == "number" then return FormatValue(v) end
    end

    input:SetScript("OnEscapePressed", function(self)
        local v = ReadValue(); if v ~= nil then UpdateValue(v) end
        self:ClearFocus()
    end)

    local initial = ReadValue()
    if initial ~= nil then UpdateValue(initial) end
    

    if dbKey and type(dbKey) == "string" then


        host:Call("registerSearch", "slider", label, dbKey, container, { minVal = minVal, maxVal = maxVal, step = step, callback = callback })
    end
    

    container.label = lbl










    if opts.tooltip ~= nil then container.tooltip = opts.tooltip end


    host:AttachTooltip(container, label, lbl,
        { hit = opts.tooltipHit, noHit = opts.noTooltipHit })

    return container
end

UI.CreateSliderNative = UI.CreateSlider











UI._menus = UI._menus or {}
function UI:RegisterMenu(frame) UI._menus[frame] = true end



local MENU_STRATA = "FULLSCREEN_DIALOG"




















local function RaiseMenuOverOpener(menu, opener)
    local want = MENU_STRATA
    if opener.GetFrameStrata and opener:GetFrameStrata() == "TOOLTIP" then
        want = "TOOLTIP"
    end



    menu:SetFrameStrata(want)
    local ol = opener.GetFrameLevel and opener:GetFrameLevel() or 0
    if (menu:GetFrameLevel() or 0) <= ol then menu:SetFrameLevel(ol + 1) end
end








function UI:RaiseMenuOverOpener(menu, opener)
    RaiseMenuOverOpener(menu, opener)
end













function UI:CloseAllMenus()
    for f in pairs(UI._menus) do
        if f:IsShown() then f:Hide() end
    end


    S.currentOpenDropdown = nil
end























function UI:CreateAnchorGrid(parent, opts)
    local host = self
    local L = host.hooks.L
    opts = opts or {}
    local label = opts.label or ""
    local callback = opts.onChanged
    local dbTable = opts.dbRef and opts.dbRef.db or nil
    local keyH = opts.dbRef and opts.dbRef.keyH or nil
    local keyV = opts.dbRef and opts.dbRef.keyV or nil
    local getH = opts.getH or function() return dbTable and dbTable[keyH] end
    local getV = opts.getV or function() return dbTable and dbTable[keyV] end
    local setH = opts.setH or function(v) if dbTable then dbTable[keyH] = v end end
    local setV = opts.setV or function(v) if dbTable then dbTable[keyV] = v end end
    local CELL_W, CELL_H, GUTTER = 34, 18, 2










    local ALIGN = { "START", "CENTER", "END" }
    local WRAP  = { "START", "END" }



    local CAPTION = {
        START  = { START = L["Top Left"],    CENTER = L["Top Center"],    END = L["Top Right"] },
        CENTER = { START = L["Center Left"], CENTER = L["Center"],        END = L["Center Right"] },
        END    = { START = L["Bottom Left"], CENTER = L["Bottom Center"], END = L["Bottom Right"] },
    }



    local SOLO = {
        [false] = { START = L["Left"], CENTER = L["Center"], END = L["Right"] },
        [true]  = { START = L["Top"],  CENTER = L["Center"], END = L["Bottom"] },
    }

    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(260, UI.RowHeight.anchorgrid)
    container.rowKind = "anchorgrid"
    container.fixedRowHeight = true

    local lbl = container:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    lbl:SetPoint("TOPLEFT", 0, 0)
    lbl:SetText(label)
    lbl:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    container.label = lbl

    local transposed = opts.transposedFn and opts.transposedFn(dbTable) or false
    local COLS = transposed and WRAP or ALIGN
    local ROWS = transposed and ALIGN or WRAP





    local gridH = #ROWS * CELL_H + (#ROWS + 1) * GUTTER
    local rowH = 16 + gridH + UI.RowGap
    container:SetHeight(rowH)
    container.preferredHeight = rowH

    local grid = CreateFrame("Frame", nil, container, "BackdropTemplate")
    grid:SetSize(#COLS * CELL_W + (#COLS + 1) * GUTTER, gridH)
    grid:SetPoint("TOPLEFT", 0, SnapLen(grid, -16) or -16)
    CreateElementBackdrop(grid)

    local caption = container:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    caption:SetPoint("LEFT", grid, "RIGHT", 8, 0)
    caption:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)

    local cells = {}
    for r, vy in ipairs(ROWS) do
        for c, vx in ipairs(COLS) do
            local btn = CreateFrame("Button", nil, grid, "BackdropTemplate")
            host:StyleButton(btn, { width = CELL_W, height = CELL_H })
            btn:SetPoint("TOPLEFT", grid, "TOPLEFT",
                GUTTER + (c - 1) * (CELL_W + GUTTER), -(GUTTER + (r - 1) * (CELL_H + GUTTER)))


            btn.vx, btn.vy = vx, vy
            btn.align = transposed and vy or vx
            btn.screenWrap = transposed and vx or vy
            btn:SetScript("OnClick", function(self)
                if container.wrapInert and self.screenWrap == "END" then return end





                local liveWrite = container:WriteKey(keyH, self.align)
                if not container.wrapInert then
                    liveWrite = container:WriteKey(keyV, container:WrapKey(self.screenWrap)) or liveWrite
                end
                container:Refresh()
                container:UpdateOverrideIndicatorsBoth()
                if liveWrite and callback then callback() end
            end)
            cells[#cells + 1] = btn
        end
    end











    function container:WrapKey(v)
        if opts.wrapMirroredFn and opts.wrapMirroredFn(dbTable) then
            return v == "START" and "END" or "START"
        end
        return v
    end

    function container:Refresh()
        self.wrapInert = opts.verticalInertFn and opts.verticalInertFn(dbTable) or false
        local curAlign = getH() or "START"
        local curWrap  = getV() or "START"

        local shownWrap = self.wrapInert and "START" or self:WrapKey(curWrap)







        local enabled = self.enabled ~= false
        for _, b in ipairs(cells) do
            local dead = self.wrapInert and b.screenWrap == "END"
            b:SetShown(not dead)
            b:SetActive(not dead and b.align == curAlign and b.screenWrap == shownWrap)
            b:EnableMouse(enabled and not dead)
        end

        local liveCols = (self.wrapInert and transposed) and 1 or #COLS
        local liveRows = (self.wrapInert and not transposed) and 1 or #ROWS
        grid:SetSize(liveCols * CELL_W + (liveCols + 1) * GUTTER,
                     liveRows * CELL_H + (liveRows + 1) * GUTTER)


        if self.wrapInert then
            caption:SetText(SOLO[transposed][curAlign] or "")
        else
            local vy = transposed and curAlign or shownWrap
            local vx = transposed and shownWrap or curAlign
            caption:SetText((CAPTION[vy] and CAPTION[vy][vx]) or "")
        end
    end
    container.refreshContent = function(self) self:Refresh() end


    container.refreshValue = function(self) self:Refresh() end

    container.SetEnabled = function(self, enabled)
        self.enabled = enabled and true or false
        self.dotLocked = not enabled
        self:SetAlpha(enabled and 1 or 0.4)
        for _, b in ipairs(cells) do b:EnableMouse(self.enabled and not (self.wrapInert and b.screenWrap == "END")) end
    end





    function container:WriteKey(key, value)
        if dbTable and host:Call("interceptWrite", dbTable, key, value) then
            return false
        end
        if key == keyH then setH(value) else setV(value) end




        if dbTable then host:Call("onSettingWritten", dbTable, key, value, label, callback) end
        return true
    end







    local vHost
    if dbTable and keyH and keyV then
        vHost = CreateFrame("Frame", nil, container)
        vHost:SetSize(40, 16)
        vHost:SetPoint("TOPRIGHT", container, "TOPRIGHT", -44, 0)
        local function resetKey(indHost, key)
            return function()
                local v = host:Call("resetOverride", dbTable, key)
                if v == nil then return end
                container:Refresh()
                if indHost.UpdateOverrideIndicators then indHost:UpdateOverrideIndicators(key == keyH and getH() or getV()) end
                if callback then callback() end
            end
        end
        local alignWords = { START = SOLO[transposed].START, CENTER = SOLO[transposed].CENTER, END = SOLO[transposed].END }
        local wrapWords  = { START = L["Start"], END = L["End"] }
        AddOverrideIndicators(host, container, lbl, keyH, resetKey(container, keyH), 6, alignWords, dbTable)
        AddOverrideIndicators(host, vHost, caption, keyV, resetKey(vHost, keyV), 0, wrapWords, dbTable)



        local function dotHooks(indHost, key, get, words)
            indHost.DotWrite = function(v)
                local live = container:WriteKey(key, v)
                container:Refresh()
                container:UpdateOverrideIndicatorsBoth()
                if live and callback then callback() end
            end
            indHost.DotReadValue = get
            indHost.FormatDotValue = function(v) return words[v] end


            indHost.DotAccepts = function() return not rawget(container, "dotLocked") end
        end
        dotHooks(container, keyH, getH, alignWords)
        dotHooks(vHost, keyV, getV, wrapWords)
    end
    function container:UpdateOverrideIndicatorsBoth()
        if self.UpdateOverrideIndicators then self:UpdateOverrideIndicators(getH()) end
        if vHost and vHost.UpdateOverrideIndicators then vHost:UpdateOverrideIndicators(getV()) end
    end




    host:AttachTooltip(container, label, lbl)

    container.UpdateTheme = function() container:Refresh() end
    if not parent.ThemeListeners then parent.ThemeListeners = {} end
    table.insert(parent.ThemeListeners, container)

    container:Refresh()
    return container
end

UI.CreateAnchorGridNative = UI.CreateAnchorGrid






function UI:CreateDropdown(parent, opts)
    local host = self
    local L = host.hooks.L
    opts = opts or {}
    local label = opts.label or ""
    local options = opts.options or {}
    local callback = opts.onChanged
    local customGet, customSet = opts.get, opts.set
    local dbTable = opts.dbRef and opts.dbRef.db or nil
    local dbKey = opts.dbRef and opts.dbRef.key or nil
    local accentColor = opts.accent
    local optionsFunc = opts.optionsFunc

    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(260, opts.inline and 24 or 50)


    if not opts.inline then
        container.preferredHeight = UI.RowHeight.dropdown
        container.rowKind = "dropdown"
        container.fixedRowHeight = true
    end


    local lbl = container:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    lbl:SetPoint("TOPLEFT", 0, 0)
    lbl:SetText(label)
    lbl:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)

    container.label = lbl
    if opts.inline then
        lbl:Hide()
    end
    

    if dbKey and type(dbKey) == "string" then
        local function onReset()
            local globalVal = host:Call("resetOverride", dbTable, dbKey)
            if globalVal ~= nil then
                if container.UpdateText then
                    container:UpdateText()
                end
                if container.UpdateOverrideIndicators then
                    container:UpdateOverrideIndicators(globalVal)
                end
                host:Call("refreshNow")
            end
        end
        AddOverrideIndicators(host, container, lbl, dbKey, onReset, 6, options, dbTable)
    end


    local btn = CreateFrame("Button", nil, container, "BackdropTemplate")
    if opts.inline then



        btn:SetAllPoints(container)
    else
        local dY = SnapLen(btn, -16) or -16
        btn:SetPoint("TOPLEFT", 0, dY)
        btn:SetPoint("TOPRIGHT", 0, dY)
        btn:SetHeight(SnapLen(btn, 24) or 24)
    end
    CreateElementBackdrop(btn)

    btn.Text = btn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    btn.Text:SetPoint("LEFT", 8, 0)
    btn.Text:SetPoint("RIGHT", -20, 0)
    btn.Text:SetJustifyH("LEFT")
    btn.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    

    local arrow = btn:CreateTexture(nil, "OVERLAY")
    arrow:SetPoint("RIGHT", -8, 0)
    arrow:SetSize(12, 12)
    arrow:SetTexture(MEDIA .. "Icons\\expand_more.png")
    arrow:SetVertexColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    




    local displayOverride
    local function UpdateText()
        if displayOverride then
            btn.Text:SetText(displayOverride)
            return
        end
        if customGet or (dbTable and dbKey) then



            local val
            if customGet then val = customGet()
            elseif dbTable and dbKey then val = dbTable[dbKey] end
            local displayVal = options[val]

            local optColor
            if type(displayVal) == "table" then
                optColor = displayVal.color
                displayVal = displayVal.text or displayVal.label or tostring(val)
            end


            btn.Text:SetText(displayVal or (val ~= nil and tostring(val)) or L["Select..."])




            if btn:IsEnabled() then
                local tc = optColor or C_TEXT
                btn.Text:SetTextColor(tc.r, tc.g, tc.b)
            end

            if container.UpdateOverrideIndicators then
                container:UpdateOverrideIndicators(val)
            end
        end
    end
    container.UpdateText = UpdateText


    container.refreshValue = UpdateText
    container.SetDisplayOverride = function(self, text)
        displayOverride = text
        UpdateText()
    end
    





    local menuFrame = CreateFrame("Frame", nil, btn, "BackdropTemplate")
    if opts.menuAlign == "RIGHT" then
        menuFrame:SetPoint("TOPRIGHT", btn, "BOTTOMRIGHT", 0, -2)
    else
        menuFrame:SetPoint("TOPLEFT", btn, "BOTTOMLEFT", 0, -2)
    end





    menuFrame:EnableMouse(true)
    RaiseMenuOverOpener(menuFrame, btn)
    host:RegisterMenu(menuFrame)
    menuFrame:SetClampedToScreen(true)
    CreateElementBackdrop(menuFrame)
    menuFrame:SetBackdropColor(C_PANEL.r, C_PANEL.g, C_PANEL.b, 0.98)
    menuFrame:Hide()
    






    local searchable = opts.searchable
    local ITEM_HEIGHT = 22
    local SEARCH_HEIGHT = 26

    local MAX_VISIBLE = 12
    local searchBox, scrollFrame, scrollChild, searchPlaceholder
    if searchable then
        searchBox = CreateFrame("EditBox", nil, menuFrame, "BackdropTemplate")
        searchBox:SetPoint("TOPLEFT", 4, -4)
        searchBox:SetPoint("TOPRIGHT", -4, -4)
        searchBox:SetHeight(22)
        searchBox:SetAutoFocus(false)
        searchBox:SetFontObject(DFFontHighlightSmall)
        searchBox:SetTextInsets(24, 8, 0, 0)
        CreateElementBackdrop(searchBox)
        searchBox:SetBackdropColor(0.1, 0.1, 0.1, 1)

        local searchIcon = searchBox:CreateTexture(nil, "OVERLAY")
        searchIcon:SetPoint("LEFT", 6, 0)
        searchIcon:SetSize(12, 12)
        searchIcon:SetTexture(MEDIA .. "Icons\\search.png")
        searchIcon:SetVertexColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)

        searchPlaceholder = searchBox:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        searchPlaceholder:SetPoint("LEFT", 24, 0)
        searchPlaceholder:SetText(L["Search..."])
        searchPlaceholder:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 0.6)

        searchBox:SetScript("OnEditFocusGained", function() searchPlaceholder:Hide() end)
        searchBox:SetScript("OnEditFocusLost", function()
            if searchBox:GetText() == "" then searchPlaceholder:Show() end
        end)
        searchBox:SetScript("OnEscapePressed", function() menuFrame:Hide() end)

        scrollFrame = CreateFrame("ScrollFrame", nil, menuFrame, "ScrollFrameTemplate")
        scrollFrame:SetPoint("TOPLEFT", 2, -(SEARCH_HEIGHT + 4))
        scrollFrame:SetPoint("BOTTOMRIGHT", -20, 2)
        scrollChild = CreateFrame("Frame", nil, scrollFrame)
        scrollChild:SetWidth(200)
        scrollFrame:SetScrollChild(scrollChild)
        StyleScrollBar(scrollFrame)
    end


    menuFrame:SetScript("OnHide", function()
        if S.currentOpenDropdown == menuFrame then
            S.currentOpenDropdown = nil
        end
        if searchBox then
            searchBox:SetText("")
            searchBox:ClearFocus()
            searchPlaceholder:Show()
        end
    end)



    local function SelectOption(optKey)






        local prevGlobal
        if opts.onRuntimeWrite and dbKey then
            local _, g = host:Call("getOverrideState", dbTable, dbKey)
            prevGlobal = g
        end
        if dbKey and host:Call("interceptWrite", dbTable, dbKey, optKey) then
            if opts.onRuntimeWrite then opts.onRuntimeWrite(optKey, prevGlobal) end
            UpdateText()
            menuFrame:Hide()
            if container.UpdateOverrideIndicators then container:UpdateOverrideIndicators(optKey) end
            return
        end

        if customSet then
            customSet(optKey)
        else
            dbTable[dbKey] = optKey
        end






        if dbKey then host:Call("onSettingWritten", dbTable, dbKey, customGet and customGet() or optKey, label, callback) end

        UpdateText()
        menuFrame:Hide()
        host:Call("refreshNow")
        if callback then callback() end
        RefreshOwnerStates(parent)
    end




    container.DotWrite = SelectOption
    container.DotReadValue = function()
        if customGet then return customGet() end
        return dbTable and dbKey and dbTable[dbKey]
    end
    container.FormatDotValue = function(v)
        local d = options[v]
        if type(d) == "table" then d = d.text or d.label end
        if d ~= nil then return tostring(d) end
    end

    local menuButtons = {}
    local menuHeight = 0
    local sortedOptions = {}





    local menuContentW = 0
    local function BuildMenuButtons(filterText)
        for _, b in ipairs(menuButtons) do b:Hide() end
        wipe(sortedOptions)
        menuHeight = 0


        local ordered = {}

        if options._order then

            for _, k in ipairs(options._order) do
                local v = options[k]
                if v then

                    local isTable = type(v) == "table"
                    table.insert(ordered, {
                        key = k,
                        value = isTable and (v.text or v.label or tostring(k)) or v,
                        color = isTable and v.color or nil,
                        header = isTable and v.header or nil,
                        separatorAbove = isTable and v.separatorAbove or nil,
                    })
                end
            end
        else

            for k, v in pairs(options) do
                local isTable = type(v) == "table"
                table.insert(ordered, {
                    key = k,
                    value = isTable and (v.text or v.label or tostring(k)) or v,
                    color = isTable and v.color or nil,
                    header = isTable and v.header or nil,
                    separatorAbove = isTable and v.separatorAbove or nil,
                })
            end
            table.sort(ordered, function(a, b)
                local aVal = type(a.value) == "string" and a.value or tostring(a.key)
                local bVal = type(b.value) == "string" and b.value or tostring(b.key)
                return aVal < bVal
            end)
        end



        local filter = filterText and filterText ~= "" and filterText:lower() or nil
        if filter then
            local pendingHeader
            for _, opt in ipairs(ordered) do
                if opt.header then
                    pendingHeader = opt
                else
                    local txt = type(opt.value) == "string" and opt.value:lower() or tostring(opt.key):lower()
                    if txt:find(filter, 1, true) then
                        if pendingHeader then
                            table.insert(sortedOptions, pendingHeader)
                            pendingHeader = nil
                        end
                        table.insert(sortedOptions, opt)
                    end
                end
            end
        else
            for _, opt in ipairs(ordered) do
                table.insert(sortedOptions, opt)
            end
        end

        local itemParent = scrollChild or menuFrame
        local currentVal = customGet and customGet() or (dbTable and dbKey and dbTable[dbKey])
        local selColor = accentColor or host:GetAccent()


        local seenHeader = false

        for i, opt in ipairs(sortedOptions) do
            local menuBtn = menuButtons[i]
            if not menuBtn then
                menuBtn = CreateFrame("Button", nil, itemParent)
                menuBtn:SetPoint("TOPLEFT", 2, -2 - (i - 1) * ITEM_HEIGHT)
                menuBtn:SetPoint("TOPRIGHT", -2, -2 - (i - 1) * ITEM_HEIGHT)
                menuBtn:SetHeight(ITEM_HEIGHT)

                menuBtn.Text = menuBtn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
                menuBtn.Text:SetPoint("LEFT", 8, 0)



                menuBtn.Sep = menuBtn:CreateTexture(nil, "ARTWORK")
                menuBtn.Sep:SetHeight(1)
                menuBtn.Sep:SetPoint("TOPLEFT", 4, 1)
                menuBtn.Sep:SetPoint("TOPRIGHT", -4, 1)
                menuBtn.Sep:SetColorTexture(C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.6)
                menuBtn.Sep:Hide()

                menuBtn.Highlight = menuBtn:CreateTexture(nil, "HIGHLIGHT")
                menuBtn.Highlight:SetAllPoints()

                menuBtn:SetScript("OnClick", function(self)
                    SelectOption(self.optKey)
                end)

                menuButtons[i] = menuBtn
            end

            menuBtn.optKey = opt.key
            menuBtn.Text:SetText(opt.value)
            menuBtn.Highlight:SetColorTexture(selColor.r, selColor.g, selColor.b, 0.3)
            if opt.header then





                menuBtn:EnableMouse(false)
                local hc = opt.color or C_TEXT_DIM
                menuBtn.Text:SetTextColor(hc.r, hc.g, hc.b)


                menuBtn.Text:SetTextScale(0.85)
                if type(opt.value) == "string" then
                    menuBtn.Text:SetText(opt.value:upper())
                end
                menuBtn.Text:ClearAllPoints()
                menuBtn.Text:SetPoint("LEFT", 8, 0)
                menuBtn.Sep:SetShown(i > 1)
                seenHeader = true
            else
                menuBtn.Text:SetTextScale(1)
                menuBtn.Text:ClearAllPoints()
                menuBtn.Text:SetPoint("LEFT", seenHeader and 16 or 8, 0)

                menuBtn.Sep:SetShown(opt.separatorAbove and i > 1 or false)
                menuBtn:EnableMouse(true)
                if opt.color then

                    menuBtn.Text:SetTextColor(opt.color.r, opt.color.g, opt.color.b)
                elseif currentVal == opt.key then
                    menuBtn.Text:SetTextColor(selColor.r, selColor.g, selColor.b)
                else
                    menuBtn.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
                end
            end
            menuBtn:Show()
            menuHeight = menuHeight + ITEM_HEIGHT
        end



        menuContentW = 0
        for i = 1, #sortedOptions do
            menuContentW = math.max(menuContentW, menuButtons[i].Text:GetStringWidth() or 0)
        end
        if searchable then
            local visible = math.min(#sortedOptions, MAX_VISIBLE)
            menuFrame:SetWidth(math.max(btn:GetWidth() or 0, menuContentW + 44))
            menuFrame:SetHeight(visible * ITEM_HEIGHT + SEARCH_HEIGHT + 8)
            scrollChild:SetWidth(menuFrame:GetWidth() - 24)
            scrollChild:SetHeight(menuHeight + 4)
            scrollFrame:SetVerticalScroll(0)
        else
            menuFrame:SetWidth(menuContentW + 24)
            menuFrame:SetHeight(menuHeight + 4)
        end
    end

    BuildMenuButtons()

    if searchBox then
        searchBox:SetScript("OnTextChanged", function(self)
            if menuFrame:IsShown() then BuildMenuButtons(self:GetText()) end
        end)
    end


    container.RebuildOptions = function(_, newOptions)
        if newOptions then options = newOptions end
        BuildMenuButtons(searchBox and searchBox:GetText() or nil)
        UpdateText()
    end



    container.opener = btn



    container.menuFrame = menuFrame

    btn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(C_HOVER.r, C_HOVER.g, C_HOVER.b, 1)







        local spec = container.openerTooltip
        if spec then
            if type(spec) == "string" then spec = { title = label, lines = { spec } } end
            host:ShowTooltip(self, spec)
        end
    end)
    btn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 1)
        if container.openerTooltip then host:HideTooltip() end
    end)
    
    btn:SetScript("OnClick", function(self)
        if menuFrame:IsShown() then
            menuFrame:Hide()
            S.currentOpenDropdown = nil
        else

            host:CloseAllMenus()

            if optionsFunc then
                container:RebuildOptions(optionsFunc())
            elseif searchable then

                BuildMenuButtons()
            else

                local currentVal = customGet and customGet() or (dbTable and dbKey and dbTable[dbKey])
                local selColor = accentColor or host:GetAccent()
                for i, opt in ipairs(sortedOptions) do
                    local menuBtn = menuButtons[i]
                    if menuBtn and not opt.header then
                        if opt.color then

                            menuBtn.Text:SetTextColor(opt.color.r, opt.color.g, opt.color.b)
                        elseif currentVal == opt.key then
                            menuBtn.Text:SetTextColor(selColor.r, selColor.g, selColor.b)
                        else
                            menuBtn.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
                        end
                    end
                end
            end
            if searchable then
                menuFrame:SetWidth(math.max(btn:GetWidth() or 0, menuContentW + 44))
                scrollChild:SetWidth(menuFrame:GetWidth() - 24)
            else
                menuFrame:SetWidth(math.max(btn:GetWidth() or 0, menuContentW + 24))
            end



            RaiseMenuOverOpener(menuFrame, btn)
            menuFrame:Show()
            S.currentOpenDropdown = menuFrame
            if searchBox then searchBox:SetFocus() end
        end
    end)
    
    btn:SetScript("OnShow", UpdateText)
    UpdateText()

    container.SetEnabled = function(self, enabled)


        self.dotLocked = not enabled
        self:SetAlpha(enabled and 1 or 0.4)
        btn:SetEnabled(enabled)
        if enabled then
            lbl:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
            btn.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
            UpdateText()
        else
            lbl:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
            btn.Text:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        end
    end
    








    if opts.tooltip ~= nil then container.tooltip = opts.tooltip end
    host:AttachTooltip(container, label, lbl,
        { hit = opts.tooltipHit, noHit = opts.noTooltipHit })


    if dbKey and type(dbKey) == "string" then
        host:Call("registerSearch", "dropdown", label, dbKey, container, { options = options, callback = callback })
    end

    return container
end

UI.CreateDropdownNative = UI.CreateDropdown









function UI:CreateCheckbox(parent, opts)
    local host = self
    opts = opts or {}
    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(260, UI.RowHeight.checkbox)
    container.preferredHeight = UI.RowHeight.checkbox
    container.rowKind = "checkbox"
    container.fixedRowHeight = true

    local cb = CreateFrame("CheckButton", nil, container, "BackdropTemplate")
    cb:SetPoint("TOPLEFT", 0, -3)
    host:StyleCheckButton(cb, { accent = opts.accent, size = opts.size, themeRoot = parent })

    local lbl = container:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    lbl:SetPoint("LEFT", cb, "RIGHT", 6, 0)
    lbl:SetPoint("RIGHT", container, "RIGHT", 0, 0)
    lbl:SetJustifyH("LEFT")
    lbl:SetText(opts.label or "")
    lbl:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    container.label = lbl
    container.checkButton = cb

    cb:SetScript("OnClick", function(self)
        local v = self:GetChecked() and true or false
        if opts.set then opts.set(v) end
        if opts.onChanged then opts.onChanged(v) end
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    end)

    container.Refresh = function() cb:SetChecked(opts.get and opts.get() and true or false) end
    container.refreshContent = container.Refresh


    container.refreshValue = container.Refresh
    container.SetEnabled = function(self, enabled)
        cb:SetEnabled(enabled)
        self:SetAlpha(enabled and 1 or 0.4)
        local c = enabled and C_TEXT or C_TEXT_DIM
        lbl:SetTextColor(c.r, c.g, c.b)
    end
    container.tooltip = opts.tooltip
    host:AttachTooltip(container, opts.label, lbl)
    container:Refresh()
    return container
end

UI.CreateCheckboxNative = UI.CreateCheckbox




function UI:CreateEditBox(parent, opts)
    local host = self
    opts = opts or {}
    local eb = CreateFrame("EditBox", nil, parent, "BackdropTemplate")
    eb:SetSize(opts.width or 80, opts.height or 20)
    eb:SetAutoFocus(false)
    host:StyleEditBox(eb)
    if opts.maxLetters then eb:SetMaxLetters(opts.maxLetters) end

    eb.Refresh = function(self)
        local v = opts.get and opts.get()
        self:SetText(v ~= nil and tostring(v) or "")
        self:SetCursorPosition(0)
    end




    eb:SetScript("OnEnterPressed", function(self)
        local text = self:GetText()
        if opts.numeric then
            local n = tonumber(text)
            if not n then self:Refresh() self:ClearFocus() return end
            text = n
        end
        if opts.set then opts.set(text) end
        if opts.onCommit then opts.onCommit(text) end
        self:ClearFocus()
    end)
    eb:SetScript("OnEscapePressed", function(self) self:Refresh() self:ClearFocus() end)

    local nativeSetEnabled = eb.SetEnabled
    eb.SetEnabled = function(self, enabled)
        nativeSetEnabled(self, enabled)
        self:EnableMouse(enabled)
        self:SetAlpha(enabled and 1 or 0.4)
    end

    if opts.placeholder then
        local ph = eb:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        ph:SetPoint("LEFT", 6, 0)
        ph:SetText(opts.placeholder)
        ph:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 0.6)
        eb:HookScript("OnTextChanged", function(self) ph:SetShown(self:GetText() == "") end)
        eb.Placeholder = ph
    end
    if opts.tooltip then
        eb:HookScript("OnEnter", function(self)
            host:ShowTooltip(self, type(opts.tooltip) == "table" and opts.tooltip or { title = opts.tooltip })
        end)
        eb:HookScript("OnLeave", function() host:HideTooltip() end)
    end
    eb:Refresh()
    return eb
end

UI.CreateEditBoxNative = UI.CreateEditBox



function UI:CreateButton(parent, opts)
    local host = self
    opts = opts or {}
    local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    btn:SetSize(opts.width or 100, opts.height or 22)
    local style = opts.style
    host:StyleButton(btn, {
        text = opts.text, width = opts.width, height = opts.height,
        icon = opts.icon, align = opts.align, accent = opts.accent, tone = opts.tone,
        primary = style == "primary" or nil,
        ghost   = style == "ghost" or nil,
        tab     = style == "tab" or nil,
        tinted  = style == "tinted" or nil,
        fitText = opts.fitText,
        themeRoot = opts.themeRoot,
    })
    if opts.onClick then
        btn:SetScript("OnClick", function(self)
            if self.dfDisabled then return end
            opts.onClick(self)
            PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        end)
    end
    if opts.tooltip then
        btn:HookScript("OnEnter", function(self)
            host:ShowTooltip(self, type(opts.tooltip) == "table" and opts.tooltip or { title = opts.tooltip })
        end)
        btn:HookScript("OnLeave", function() host:HideTooltip() end)
    end
    return btn
end

UI.CreateButtonNative = UI.CreateButton



function UI:CreateLabel(parent, opts)
    opts = opts or {}
    local fs = parent:CreateFontString(nil, "OVERLAY", opts.font or "DFFontHighlightSmall")
    if opts.size and not opts.font then self:SetSettingsFont(fs, opts.size) end
    local c = opts.color or C_TEXT
    fs:SetTextColor(c.r or c[1], c.g or c[2], c.b or c[3], c.a or c[4] or 1)
    fs:SetText(opts.text or "")
    if opts.width then fs:SetWidth(opts.width) fs:SetWordWrap(true) end
    fs:SetJustifyH(opts.justify or "LEFT")
    return fs
end

UI.CreateLabelNative = UI.CreateLabel













































local INFO_BANNER_TONES = {
    info = {
        bg = {0.15, 0.18, 0.28, 1},
        useThemeBorder = true, borderAlpha = 0.5,
        icon = "info",
        textColor = {0.85, 0.85, 0.85},
        accent = {0.6, 0.8, 1},
    },


    caution = {
        bg = {0.5, 0.45, 0.1, 0.9},
        border = {0.7, 0.6, 0.1, 1},
        icon = "warning", iconColor = {1, 0.9, 0.3},
        textColor = {1, 0.95, 0.7},
        accent = {1, 0.82, 0},
    },
    danger = {
        bg = {0.6, 0.3, 0.1, 0.9},
        border = {0.8, 0.4, 0.1, 1},

        icon = "warning", iconColor = {1, 0.9, 0.72},
        textColor = {1, 0.85, 0.7},
        accent = {1, 0.27, 0.27},
    },
    success = {
        bg = {0.1, 0.4, 0.2, 0.9},
        border = {0.2, 0.6, 0.3, 1},
        icon = "check", iconColor = {0.3, 1, 0.5},
        textColor = {0.7, 1, 0.8},
        accent = {0.4, 0.85, 0.5},
    },
}

INFO_BANNER_TONES.warning = INFO_BANNER_TONES.caution
P.INFO_BANNER_TONES = INFO_BANNER_TONES










local HINT_STEP = 2
local shrunkLines = {}
local function RestoreShrunkLines()
    for fs, s in pairs(shrunkLines) do


        local restored = false
        if s.obj then
            fs:SetFontObject(s.obj)
            local file, size, flags = fs:GetFont()
            restored = file == s.file and size == s.size and (flags or "") == (s.flags or "")
        end
        if not restored then fs:SetFont(s.file, s.size, s.flags) end
        shrunkLines[fs] = nil
    end
end
if GameTooltip and GameTooltip.HookScript then
    GameTooltip:HookScript("OnTooltipCleared", RestoreShrunkLines)
end
local function ShrinkLastTooltipLine()
    if not GameTooltip.NumLines then return end
    local fs = _G["GameTooltipTextLeft" .. GameTooltip:NumLines()]
    if not fs or shrunkLines[fs] then return end
    local file, size, flags = fs:GetFont()
    if not file or not size then return end
    shrunkLines[fs] = { obj = fs:GetFontObject(), file = file, size = size, flags = flags }
    fs:SetFont(file, size - HINT_STEP, flags)
end

local function AddTooltipLines(host, lines)
    if not lines then return end
    local acc
    for _, line in ipairs(lines) do
        if line == " " or line == "" then
            GameTooltip:AddLine(" ")
        elseif type(line) == "string" then
            GameTooltip:AddLine(line, 0.7, 0.7, 0.7, true)
        elseif type(line) == "table" and (line.text or line.left) then
            local r, g, b = 0.7, 0.7, 0.7
            if line.hint then
                r, g, b = 0.48, 0.48, 0.48
            elseif line.accent then
                acc = acc or host:GetAccent()
                r, g, b = acc.r, acc.g, acc.b
            elseif line.color then


                local c = line.color
                r, g, b = c.r or c[1], c.g or c[2], c.b or c[3]
            end
            if line.left then


                GameTooltip:AddDoubleLine(line.left, line.right, r, g, b, 1, 1, 1)
            else
                GameTooltip:AddLine(line.text, r, g, b, true)
                if line.hint then ShrinkLastTooltipLine() end
            end
        end
    end
end















local CURSOR_LIFT_X, CURSOR_LIFT_Y = 0, 8







P.CURSOR_LIFT_X, P.CURSOR_LIFT_Y = CURSOR_LIFT_X, CURSOR_LIFT_Y










local function SetTooltipOwner(host, owner, opts)
    if opts.anchor then
        GameTooltip:SetOwner(owner, opts.anchor, opts.anchorX or 0, opts.anchorY or 0)
        return
    end
    local place = host.Hook and host:Hook("tooltipAnchor")
    if place then
        local a, ax, ay = place(owner)
        if a then
            GameTooltip:SetOwner(owner, a, ax or 0, ay or 0)
            return
        end
    end
    GameTooltip:SetOwner(owner, "ANCHOR_CURSOR_RIGHT", CURSOR_LIFT_X, CURSOR_LIFT_Y)
end
P.SetTooltipOwner = SetTooltipOwner














local TIP_ICON_GAP = 6
local tipIconRow
local function HideTooltipIcons()
    if tipIconRow then tipIconRow:Hide() end
end
local function AddTooltipIcons(icons, size)
    size = size or 24
    local n = #icons




    local padR = math.max(0, -(icons[n].inset or 0))
    local rowW = n * size + (n - 1) * TIP_ICON_GAP
    GameTooltip:AddLine(format("|T%sspacer.png:%d:%d|t", MEDIA, size, math.ceil(rowW + padR)))
    local line = _G["GameTooltipTextLeft" .. GameTooltip:NumLines()]
    if not line then return end
    if not tipIconRow then
        tipIconRow = CreateFrame("Frame", nil, GameTooltip)
        tipIconRow.tex = {}
        GameTooltip:HookScript("OnTooltipCleared", HideTooltipIcons)
        GameTooltip:HookScript("OnHide", HideTooltipIcons)
    end
    local row = tipIconRow
    row:SetFrameLevel(GameTooltip:GetFrameLevel() + 2)
    row:ClearAllPoints()
    row:SetPoint("LEFT", line, "LEFT", 0, 0)
    row:SetSize(rowW, size)
    for i, e in ipairs(icons) do
        local t = row.tex[i]
        if not t then
            t = row:CreateTexture(nil, "ARTWORK")
            row.tex[i] = t
        end
        local s = size - 2 * (e.inset or 0)
        t:SetSize(s, s)
        t:ClearAllPoints()
        t:SetPoint("CENTER", row, "LEFT", size / 2 + (i - 1) * (size + TIP_ICON_GAP), 0)
        local co = e.coords
        if C_Texture and C_Texture.GetAtlasInfo and e.texture and C_Texture.GetAtlasInfo(e.texture) then
            t:SetTexCoord(0, 1, 0, 1)
            t:SetAtlas(e.texture)
        else
            t:SetTexture(e.texture)
            if co then t:SetTexCoord(co[1], co[2], co[3], co[4]) else t:SetTexCoord(0, 1, 0, 1) end
        end
        local dim = e.desaturate and true or false
        t:SetDesaturated(dim)

        local c = (not dim) and e.color
        if c then
            t:SetVertexColor(c.r or c[1] or 1, c.g or c[2] or 1, c.b or c[3] or 1, c.a or c[4] or 1)
        else
            t:SetVertexColor(1, 1, 1, 1)
        end
        t:Show()
    end
    for i = n + 1, #row.tex do row.tex[i]:Hide() end
    row:Show()
end

function UI:ShowTooltip(owner, opts)
    if not owner or not opts or not opts.title then return end
    SetTooltipOwner(self, owner, opts)


    local toneDef = opts.tone and INFO_BANNER_TONES[opts.tone]
    local ac = toneDef and toneDef.accent
    if ac then
        GameTooltip:SetText(opts.title, ac[1], ac[2], ac[3])
    else
        GameTooltip:SetText(opts.title, 1, 1, 1)
    end
    if type(opts.icons) == "table" and #opts.icons > 0 then AddTooltipIcons(opts.icons, opts.iconSize) end
    AddTooltipLines(self, opts.lines)
    GameTooltip:Show()
end








P.AddTooltipLines = AddTooltipLines
