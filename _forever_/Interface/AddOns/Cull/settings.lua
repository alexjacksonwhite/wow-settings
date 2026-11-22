-- Cull: Settings Panel (read-only feature list)
-- Registers under Interface > AddOns > Cull

EventUtil.ContinueOnAddOnLoaded("Cull", function()
  local panel = CreateFrame("Frame")

  local scroll = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", 16, -16)
  scroll:SetPoint("BOTTOMRIGHT", -32, 16)

  local content = CreateFrame("Frame", nil, scroll)
  content:SetWidth(560)
  scroll:SetScrollChild(content)

  scroll:SetScript("OnSizeChanged", function(self)
    content:SetWidth(self:GetWidth())
  end)

  local grouped = {}
  local order = {}
  for _, feat in ipairs(CullFeatures or {}) do
    if not grouped[feat.module] then
      grouped[feat.module] = {}
      table.insert(order, feat.module)
    end
    table.insert(grouped[feat.module], feat)
  end

  local y = 0
  local HEADER_SPACING = 20
  local ITEM_SPACING = 14
  local DESC_SPACING = 12

  for _, mod in ipairs(order) do
    local header = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    header:SetPoint("TOPLEFT", 0, -y)
    header:SetText(mod)
    header:SetTextColor(unpack(CullColors.gold))
    y = y + HEADER_SPACING

    for _, feat in ipairs(grouped[mod]) do
      local label = content:CreateFontString(nil, "OVERLAY", "GameFontNormal")
      label:SetPoint("TOPLEFT", 8, -y)
      label:SetText(feat.label)
      label:SetTextColor(unpack(CullColors.white))
      y = y + ITEM_SPACING

      if feat.description then
        local desc = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        desc:SetPoint("TOPLEFT", 16, -y)
        desc:SetText(feat.description)
        desc:SetTextColor(unpack(CullColors.gray))
        y = y + DESC_SPACING
      end
    end

    y = y + 8
  end

  content:SetHeight(y + 16)

  local category = Settings.RegisterCanvasLayoutCategory(panel, "Cull")
  Settings.RegisterAddOnCategory(category)
  for _, register in ipairs(CullSettingsSubpages or {}) do register(category) end
end)
-- GENERATED, edit src/modules/settings.lua
