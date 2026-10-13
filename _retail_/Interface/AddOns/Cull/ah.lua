-- Cull: Auction House tweaks
-- Runs when Blizzard_AuctionHouseUI loads (load-on-demand addon).

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:SetScript("OnEvent", function(_, _, addon)
  if addon ~= "Blizzard_AuctionHouseUI" then return end

  -- Default to "Current Expansion Only" filter
  -- Hook Reset instead of modifying AUCTION_HOUSE_DEFAULT_FILTERS so the
  -- filter count display stays accurate (shows "1 filter" when active).
  -- Skip when ClearFiltersButton is visible (user clicked "clear"); re-apply on next open.
  local searchBar = AuctionHouseFrame and AuctionHouseFrame.SearchBar
  if searchBar and searchBar.FilterButton then
    local clearing = false
    searchBar.FilterButton.ClearFiltersButton:HookScript("PreClick", function()
      clearing = true
    end)
    hooksecurefunc(searchBar.FilterButton, "Reset", function(self)
      if clearing then
        clearing = false
        return
      end
      -- Enum key doesn't exist pre-retail; guard so this channel never indexes with nil.
      securecallfunction(function()
        local filterKey = Enum.AuctionHouseFilter and Enum.AuctionHouseFilter.CurrentExpansionOnly
        if filterKey then
          self.filters[filterKey] = true
      ---@diagnostic disable-next-line: missing-return
        end
      end)
      searchBar:UpdateClearFiltersButton()
    end)
  end

  -- Mute AH open/close bell sounds
  local ah = AuctionHouseFrame
  if not ah then return end

  local origOnShow = ah:GetScript("OnShow")
  ah:SetScript("OnShow", function(self, ...)
    MuteSoundFile(567482)  -- AuctionWindowOpen.ogg
    if origOnShow then origOnShow(self, ...) end
    C_Timer.After(0.1, function() UnmuteSoundFile(567482) end)
  end)

  local origOnHide = ah:GetScript("OnHide")
  ah:SetScript("OnHide", function(self, ...)
    MuteSoundFile(567499)  -- AuctionWindowClose.ogg
    if origOnHide then origOnHide(self, ...) end
    C_Timer.After(0.1, function() UnmuteSoundFile(567499) end)
  end)

  f:UnregisterEvent("ADDON_LOADED")
end)


table.insert(CullFeatures, { module = "Auction House", label = "Default Filter", description = "Sets \"Current Expansion Only\" as default search filter" })
table.insert(CullFeatures, { module = "Auction House", label = "Bell Mute", description = "Mutes open/close bell sounds" })
-- GENERATED, edit src/modules/ah.lua
