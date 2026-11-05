local ADDON, ns = ...

-- the optional minimap button that opens the arcade.
-- Drag it to slide it around the minimap's edge; the angle is kept in the
-- part's saved table. Off by default (settings: add minimap button to open arcade).

local button

local function place()
    local db = ns.db
    if not (button and db) then return end
    local angle = math.rad(db.minimapAngle or 215)
    local x, y = math.cos(angle), math.sin(angle)
    local radius = (Minimap:GetWidth() / 2) + 5
    local square = GetMinimapShape and GetMinimapShape() == "SQUARE"
    if square then
        local half = Minimap:GetWidth() / 2 + 5
        local m = math.max(math.abs(x), math.abs(y))
        x, y = x / m * half, y / m * half
    else
        x, y = x * radius, y * radius
    end
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

local function dragUpdate()
    local mx, my = Minimap:GetCenter()
    local scale = Minimap:GetEffectiveScale()
    local cx, cy = GetCursorPosition()
    ns.db.minimapAngle = math.deg(math.atan2(cy / scale - my, cx / scale - mx))
    place()
end

local function create()
    button = CreateFrame("Button", "FlightMinigamesMinimapButton", Minimap)
    button:SetSize(31, 31)
    button:SetFrameStrata("MEDIUM")
    button:SetFrameLevel(8)
    button:RegisterForClicks("LeftButtonUp")
    button:RegisterForDrag("LeftButton")
    button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetSize(20, 20)
    icon:SetPoint("CENTER", 0, 1)
    icon:SetTexture("Interface\\Icons\\Trade_Engineering")
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    local border = button:CreateTexture(nil, "OVERLAY")
    border:SetSize(53, 53)
    border:SetPoint("TOPLEFT")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

    button:SetScript("OnClick", function() if ns.Toggle then ns.Toggle() end end)
    button:SetScript("OnDragStart", function(self) self:SetScript("OnUpdate", dragUpdate) end)
    button:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("Flight Games")
        GameTooltip:AddLine("Click to open the arcade. Drag to move.", 1, 1, 1)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", GameTooltip_Hide)
end

-- Show or hide the button to match the setting; made on first use.
function ns.UpdateMinimapButton()
    local db = ns.db
    local want = db and db.enabled and db.minimapButton
    if want and not button then create() end
    if not button then return end
    if want then place(); button:Show() else button:Hide() end
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent", function() ns.UpdateMinimapButton() end)
