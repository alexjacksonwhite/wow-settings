local app = select(2,...);

--local holidays;
--Midsummer Fire Festival
--Day of the Dead
--Feast of Winter Veil
--Pilgrim's Bounty
--Hallow's End
--Noblegarden
--Brewfest
----
--  Function to 
-- visualInfo interesting things:
-- isUsable
-- hasRequiredHoliday
-- exclusions?? seems to be a bit operator
-- canDisplayOnPlayer
----
local function FilterVisuals()
  local self = WardrobeCollectionFrame.ItemsCollectionFrame;

	local visualsList = self.visualsList;
	local filteredVisualsList = { };
  
  --isHideVisual is just removing those 'hidden' visuals that hide the transmog for that slot, like "Hidden Helm"
	for i, visualInfo in ipairs(visualsList) do
		if not visualInfo.isHideVisual and (ExS_Settings.itemsShowHidden or not ExS_Settings.itemHiddenAppIDs[visualInfo.visualID]) then
			table.insert(filteredVisualsList, visualInfo);
		end
	end
  
	self.filteredVisualsList = filteredVisualsList;
end

----
--Filter Dropdown
----
local function InitItemsFilterButton(self)
	self.FilterButton:SetIsDefaultCallback(function()
		return C_TransmogCollection.IsUsingDefaultFilters();
	end);
	self.FilterButton:SetDefaultCallback(function()
		return C_TransmogCollection.SetDefaultFilters();
	end);
  
	self.FilterButton:SetupMenu(function(dropdown, root)
		root:SetTag("MENU_WARDROBE_FILTER");
    --collected
		root:CreateCheckbox(COLLECTED, C_TransmogCollection.GetCollectedShown, function()
			C_TransmogCollection.SetCollectedShown(not C_TransmogCollection.GetCollectedShown());
		end);
    --not collected
		root:CreateCheckbox(NOT_COLLECTED, C_TransmogCollection.GetUncollectedShown, function()
			C_TransmogCollection.SetUncollectedShown(not C_TransmogCollection.GetUncollectedShown());
		end);
    --all factions
		root:CreateCheckbox(TRANSMOG_SHOW_ALL_FACTIONS, C_TransmogCollection.GetAllFactionsShown, function()
			C_TransmogCollection.SetAllFactionsShown(not C_TransmogCollection.GetAllFactionsShown());
		end);
    --all races
		root:CreateCheckbox(TRANSMOG_SHOW_ALL_RACES, C_TransmogCollection.GetAllRacesShown, function()
			C_TransmogCollection.SetAllRacesShown(not C_TransmogCollection.GetAllRacesShown());
		end);
    
    --sources submenu
		local submenu = root:CreateButton(SOURCES);
        --check all
        submenu:CreateButton(CHECK_ALL, function()
          C_TransmogCollection.SetAllSourceTypeFilters(true);
          return MenuResponse.Refresh;
        end);
        --uncheck all
        submenu:CreateButton(UNCHECK_ALL, function()
          C_TransmogCollection.SetAllSourceTypeFilters(false);
          return MenuResponse.Refresh;
        end);
        
        --sources helpers
        local function IsChecked(filter)
          return C_TransmogCollection.IsSourceTypeFilterChecked(filter);
        end
        local function SetChecked(filter)
          C_TransmogCollection.SetSourceTypeFilter(filter, not IsChecked(filter));
        end
        --sources loop
        for filterIndex = 1, C_TransmogCollection.GetNumTransmogSources() do
          if (C_TransmogCollection.IsValidTransmogSource(filterIndex)) then
            submenu:CreateCheckbox(_G["TRANSMOG_SOURCE_"..filterIndex], IsChecked, SetChecked, filterIndex);
          end
        end
    
    root:CreateDivider();
    
    if not ExS_Settings.disableExSItems then
      --show hidden items
      root:CreateCheckbox(app.GetLocalizedString("Items_ShowHidden"), 
          function() return ExS_Settings.itemsShowHidden end,
          function()
            ExS_Settings.itemsShowHidden = not ExS_Settings.itemsShowHidden;
            FilterVisuals();
            --WardrobeCollectionFrame.ItemsCollectionFrame:ResetPage()
            WardrobeCollectionFrame.ItemsCollectionFrame:RefreshVisualsList()
            WardrobeCollectionFrame.ItemsCollectionFrame:UpdateItems()
          end
        );
    end
    
    --enable exs items
		local button = root:CreateCheckbox(app.GetLocalizedString("EnableExSItems"), 
        function() return not ExS_Settings.disableExSItems end,
        function()
          ExS_Settings.disableExSItems = not ExS_Settings.disableExSItems;
          C_UI.Reload()
          --InitItemsFilterButton(self);
        end
      );
      button:SetResponse(MenuResponse.Close);
	end);
end

----
--Item Model click
----
local function ModelOnClick(self, button)
    local appearanceInfo = self:GetAppearanceInfo();
    local itemsCollectionFrame = self:GetCollectionFrame();
    if not appearanceInfo or not itemsCollectionFrame then
      return;
    end

  if button ~= "RightButton" then
    if IsModifiedClick("CHATLINK") then
      local link;
      if itemsCollectionFrame:GetTransmogLocation():IsIllusion() then
        link = self:GetIllusionLink();
      else
        link = self:GetAppearanceLink();
      end
      if link then
        HandleModifiedItemClick(link);
      end
    elseif IsModifiedClick("DRESSUP") and self:CanCheckDressUpClick() then
      itemsCollectionFrame:DressUpVisual(appearanceInfo);
    elseif itemsCollectionFrame.SelectVisual then
      itemsCollectionFrame:SelectVisual(appearanceInfo.visualID);
    end
  else
    --if not appearanceInfo.isCollected or appearanceInfo.isHideVisual or itemsCollectionFrame:GetTransmogLocation():IsIllusion() then
    --	return;
    --end
    MenuUtil.CreateContextMenu(self, function(_owner, root)
      root:SetTag("MENU_WARDROBE_ITEMS_MODEL_FILTER");
      local visualID = appearanceInfo.visualID;
      
      --favorite
      local favorite = C_TransmogCollection.GetIsAppearanceFavorite(visualID);
      local text = favorite and TRANSMOG_ITEM_UNSET_FAVORITE or TRANSMOG_ITEM_SET_FAVORITE;
      root:CreateButton(text, function()
        self:ToggleFavorite(visualID, not favorite);
      end);
      
      --hide visual
      local text = ExS_Settings.itemHiddenAppIDs[visualID] and app.GetLocalizedString("Items_ShowItem") or app.GetLocalizedString("Items_HideItem");
      root:CreateButton(text, function()
        ExS_Settings.itemHiddenAppIDs[visualID] = not ExS_Settings.itemHiddenAppIDs[visualID];
        WardrobeCollectionFrame.ItemsCollectionFrame:RefreshVisualsList()
        WardrobeCollectionFrame.ItemsCollectionFrame:UpdateItems()
      end);
      
      --Selecting other source names
      root:QueueSpacer();
      root:QueueTitle(WARDROBE_TRANSMOGRIFY_AS);--need to change this name
      
      local activeCategory = itemsCollectionFrame:GetActiveCategory();
      local transmogLocation = itemsCollectionFrame:GetTransmogLocation();
      local chosenSourceID = itemsCollectionFrame:GetChosenVisualSource(visualID);
      for _index, source in ipairs(CollectionWardrobeUtil.GetSortedAppearanceSources(visualID, activeCategory, transmogLocation)) do
        if --[[source.isCollected and]] itemsCollectionFrame:IsAppearanceUsableForActiveCategory(source) then
          if chosenSourceID == Constants.Transmog.NoTransmogID then
            chosenSourceID = source.sourceID;
          end
          
          --radio/button helper functions
          local function IsChecked(data)
            return chosenSourceID == data.sourceID;
          end
          local function SetChecked(data)
            itemsCollectionFrame:SetChosenVisualSource(data.visualID, data.sourceID);
            if itemsCollectionFrame.SelectVisual then
              itemsCollectionFrame:SelectVisual(data.visualID);
            end
          end
          
          --create radio/button
          local name, color = itemsCollectionFrame:GetAppearanceNameTextAndColor(source);
          if name and color then
            local coloredText = color:WrapTextInColorCode(name);
            local data = {
              visualID = visualID,
              sourceID = source.sourceID
            };
            if source.isCollected then
              local radio = root:CreateRadio(coloredText, IsChecked, SetChecked, data);
              radio:SetEnabled(true);
            else
              local button = root:CreateButton(coloredText, nil);
              button:SetEnabled(false);
              button:AddInitializer(function(button, desc, menu)
                  button.Icon = button:AttachTexture();
                  button.Icon:SetPoint("LEFT", -3,0);
                  button.Icon:SetSize(18,19);
                  button.Icon:SetAtlas("islands-markedarea");
                  
                  button.fontString:SetPoint("LEFT", button.Icon, "RIGHT", 1, 0);
                end)
            end
          end
        end
      end
    end);
  end
end

----
-- For updating any icons on each model such as the hidden item icon
----
local function UpdateStuffAttachedToModels()
  for i=1,WardrobeCollectionFrame.ItemsCollectionFrame.PAGE_SIZE do
    local model = WardrobeCollectionFrame.ItemsCollectionFrame.Models[i];
    if not model.visualInfo then break; end
    
    if ExS_Settings.itemsShowHidden then
      model.HiddenIcon:SetShown(ExS_Settings.itemHiddenAppIDs[model.visualInfo.visualID]);
    else
      model.HiddenIcon:Hide();
    end
    
    --if model.visualInfo.hasRequiredHoliday then
    --  local holiday = C_TransmogCollection.GetSourceRequiredHoliday(C_TransmogCollection.GetAllAppearanceSources(model.visualInfo.visualID)[1])
    --  model.HolidayIcon:SetTexture(holidays[holiday])
    --  model.HolidayIcon:SetTexCoord(holidays[holiday][1],holidays[holiday][2],holidays[holiday][3],holidays[holiday][4])
    --end
    --model.HolidayIcon:SetShown(model.visualInfo.hasRequiredHoliday);
  end
end

----
-- The Initial setup to hookup/replace the default functionality with the ExS functionality
----
local function ReplaceBlizzardFunctions()
  app.InitSavedVar()
  
  if not ExS_Settings.disableExSItems then
    WardrobeCollectionFrame.InitItemsFilterButton = InitItemsFilterButton;
    WardrobeCollectionFrame.ItemsCollectionFrame.WeaponDropdown:SetWidth(177);
  
    WardrobeCollectionFrame.ItemsCollectionFrame.FilterVisuals = FilterVisuals;
    
    hooksecurefunc(WardrobeCollectionFrame.ItemsCollectionFrame, "UpdateItems", UpdateStuffAttachedToModels)
    --Adding Stuff to each Model
    for i=1,WardrobeCollectionFrame.ItemsCollectionFrame.PAGE_SIZE do
      WardrobeCollectionFrame.ItemsCollectionFrame.Models[i]:SetScript("OnMouseUp", nil)
      WardrobeCollectionFrame.ItemsCollectionFrame.Models[i]:SetScript("OnMouseDown", ModelOnClick)
      
      --Hidden Item Icon
      WardrobeCollectionFrame.ItemsCollectionFrame.Models[i].HiddenIcon = WardrobeCollectionFrame.ItemsCollectionFrame.Models[i]:CreateTexture(nil, "OVERLAY");
      WardrobeCollectionFrame.ItemsCollectionFrame.Models[i].HiddenIcon:SetPoint("BOTTOMRIGHT",WardrobeCollectionFrame.ItemsCollectionFrame.Models[i], "BOTTOMRIGHT", -1,0);
      WardrobeCollectionFrame.ItemsCollectionFrame.Models[i].HiddenIcon:SetSize(15,15);
      WardrobeCollectionFrame.ItemsCollectionFrame.Models[i].HiddenIcon:SetTexture([[Interface\Addons\ExtendedSets\textures\ShowHideIcons.tga]]);
      WardrobeCollectionFrame.ItemsCollectionFrame.Models[i].HiddenIcon:SetTexCoord(0,.5,0,1);
      WardrobeCollectionFrame.ItemsCollectionFrame.Models[i].HiddenIcon:SetDesaturation(.4);
      WardrobeCollectionFrame.ItemsCollectionFrame.Models[i].HiddenIcon:SetAlpha(0.9);
      WardrobeCollectionFrame.ItemsCollectionFrame.Models[i].HiddenIcon:SetShown(false);
    end
    
    --Setting up texture paths for each holiday (function returns the localized name of the holiday so we can't just bake this in)
    --Maybe put all of the holiday textures in one file then just up the Texture Coords
    --holidays = {
    --  [C_TransmogCollection.GetSourceRequiredHoliday(15335)] = TEXTURE PATH OF HOLIDAY HERE,--Hallow's End
    --  [C_TransmogCollection.GetSourceRequiredHoliday(15664)] = TEXTURE PATH OF HOLIDAY HERE,--Brewfest
    --  [C_TransmogCollection.GetSourceRequiredHoliday(21598)] = TEXTURE PATH OF HOLIDAY HERE,--Noblegarden
    --  [C_TransmogCollection.GetSourceRequiredHoliday(22471)] = TEXTURE PATH OF HOLIDAY HERE,--Day of the Dead
    --  [C_TransmogCollection.GetSourceRequiredHoliday(38054)] = TEXTURE PATH OF HOLIDAY HERE,--Midsummer Fire Festival
    --  [C_TransmogCollection.GetSourceRequiredHoliday(21594)] = TEXTURE PATH OF HOLIDAY HERE,--Pilgrim's Bounty
    --  [C_TransmogCollection.GetSourceRequiredHoliday(36332)] = TEXTURE PATH OF HOLIDAY HERE,--Feast of Winter Veil
    --}
  end
end


----
--Handling the Addon Loaded/Player Login events.
----
--local frame = CreateFrame("frame")
--frame:RegisterEvent("PLAYER_LOGIN");
--if C_AddOns.IsAddOnLoaded("Blizzard_Collections") and C_AddOns.IsAddOnLoaded("ExtendedSets") then
--  ReplaceBlizzardFunctions();
--else
--frame:RegisterEvent("ADDON_LOADED");
----end
--frame:SetScript("OnEvent", function(self,event,name)
--    if event == "ADDON_LOADED" and name == "Blizzard_Collections" then
--      if C_AddOns.IsAddOnLoaded("ExtendedSets") then
--        ReplaceBlizzardFunctions();
--        frame:UnregisterEvent("ADDON_LOADED");
--      end
--    elseif event == "ADDON_LOADED" and name == "ExtendedSets" then
--      if C_AddOns.IsAddOnLoaded("Blizzard_Collections") then
--        ReplaceBlizzardFunctions();
--        frame:UnregisterEvent("ADDON_LOADED");
--      end
--    end
--    --elseif event == "PLAYER_LOGIN" then
--    --  if not ExS_Settings.itemHiddenAppIDs then
--    --    ExS_Settings.itemHiddenAppIDs = {}
--    --    ExS_Settings.itemsShowHidden = true;
--    --    ExS_Settings.disableExSItems = false;
--    --  end
--    --  frame:UnregisterEvent("PLAYER_LOGIN");
--    --end
--  end)