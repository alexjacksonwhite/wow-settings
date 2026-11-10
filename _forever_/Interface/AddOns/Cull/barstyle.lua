local FLAT_TEXTURE = [[Interface\Buttons\WHITE8X8]]
local BORDER = 1
local BORDER_SUBLEVEL = -8
local GRADIENT_DARK = 0.6
local TEXT_FONT = "GameFontHighlightSmall"
local TEXT_SIZE = 14

local IsSecret = issecretvalue or function() return false end

local function Readable(value)
    if IsSecret(value) then return false end
    if canaccessvalue and not canaccessvalue(value) then return false end
    return true
end

local function AddBorder(frame)
    local border = frame:CreateTexture(nil, "BACKGROUND", nil, BORDER_SUBLEVEL)
    border:SetPoint("TOPLEFT", frame, "TOPLEFT", -BORDER, BORDER)
    border:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", BORDER, -BORDER)
    border:SetTexture(FLAT_TEXTURE)
    border:SetVertexColor(0, 0, 0, 1)
    return border
end

local function AddTrack(bar, color)
    local track = bar:CreateTexture(nil, "BACKGROUND")
    track:SetAllPoints()
    track:SetTexture(FLAT_TEXTURE)
    if color then track:SetVertexColor(unpack(color)) end
    return track
end

local function CreateText(parent, point)
    local text = parent:CreateFontString(nil, "OVERLAY", TEXT_FONT)
    if STANDARD_TEXT_FONT then text:SetFont(STANDARD_TEXT_FONT, TEXT_SIZE, "OUTLINE") end
    if point then text:SetPoint(point) end
    return text
end

local function Shade(position)
    return GRADIENT_DARK + (1 - GRADIENT_DARK) * position
end

local function ColorBar(bar, r, g, b, from, to)
    bar:SetStatusBarColor(r, g, b)
    local texture = bar:GetStatusBarTexture()
    if CreateColor and texture and texture.SetGradient then
        local dark, light = Shade(from or 0), Shade(to or 1)
        texture:SetGradient("HORIZONTAL", CreateColor(r * dark, g * dark, b * dark, 1), CreateColor(r * light, g * light, b * light, 1))
    end
end

local function Suppress(frame, on)
    frame.cullSuppressed = on
    frame:SetAlpha(on and 0 or 1)
    if frame.cullSuppressHooked then return false end
    frame.cullSuppressHooked = true
    hooksecurefunc(frame, "SetAlpha", function(self, alpha)
        if self.cullSuppressed and alpha ~= 0 then self:SetAlpha(0) end
    end)
    return true
end

CullBarStyle = {
    FLAT_TEXTURE = FLAT_TEXTURE,
    IsSecret = IsSecret,
    Readable = Readable,
    AddBorder = AddBorder,
    AddTrack = AddTrack,
    CreateText = CreateText,
    ColorBar = ColorBar,
    Suppress = Suppress,
}
-- GENERATED, edit src/modules/barstyle.lua
