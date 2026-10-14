-- Cull: Crafting Order tweaks
-- Sets "Current Expansion Only" as the default filter in Browse Orders.

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:SetScript("OnEvent", function(_, _, addon)
  if addon ~= "Blizzard_ProfessionsCustomerOrders" then return end

  local browseOrders = ProfessionsCustomerOrdersFrame and ProfessionsCustomerOrdersFrame.BrowseOrders
  if not browseOrders then return end

  -- Hook the frame instance — SetDefaultFilters runs in Init() on every window open.
  -- The original isDefaultCallback compares against AUCTION_HOUSE_DEFAULT_FILTERS
  -- (CurrentExpansionOnly=false), so the ResetButton indicator stays visible.
  -- Clicking ResetButton clears the filter; next open re-applies it.
  hooksecurefunc(browseOrders, "SetDefaultFilters", function(self)
    local fd = self.SearchBar and self.SearchBar.FilterDropdown
    if fd and fd.filters then
      securecallfunction(function()
        ---@diagnostic disable-next-line: missing-return
        fd.filters[Enum.AuctionHouseFilter.CurrentExpansionOnly] = true
      end)
    end
  end)

  f:UnregisterEvent("ADDON_LOADED")
end)

table.insert(CullFeatures, {
  module = "Crafting Orders",
  label = "Default Filter",
  description = "Sets \"Current Expansion Only\" as default search filter",
})
-- GENERATED, edit src/modules/crafting.lua
