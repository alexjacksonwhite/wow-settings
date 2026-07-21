local app = select(2,...);

--Blizzard_Transmog/Blizzard_Transmog.lua
--Sets start at line 2348

local SetsForTransmogrify = nil;
local SetsForTransmogrifyIndex = nil;

local TransmogrifierOpenedOnce = false;
local ExpansionCount = GetClientDisplayExpansionLevel() + 1;

local searchText = nil;

----
-- List of sets that shouldn't be used in the transmogrify window.
----
local setsToHide = {[1822] = true, -- BfA Brawler's Garb (horde and alliance versions)
                    [1823] = true, -- BfA Brawler's Garb (horde and alliance versions)
                    [1902] = true, -- Renowned Explorer's Attire
                    
                    [2748] = true, --DF dup Primal Elements green set(plate)
                    [2249] = true, --SL Season 2 Aspirant (Same as SL Dungeon Set)(Plate)
                    [2177] = true, --SL Season 1 Aspirant (Same as SL Dungeon Set)(Plate)
                    --[1775] = true, --BfA Deathguard dup (Darkshore)(Plate)(Alliance)
                    [1665] = true, --BfA Honorbound dup (Arathi)(Plate)(Alliance)
                    --[1745] = true, --BfA Deathguard dup (Darkshore)(Plate)(Horde)
                    [1677] = true, --BfA Honorbound dup (Arathi)(Plate)(Horde)
                    [1349] = true, --Legion Season 5/6, Plate dup (Horde)
                    [1379] = true, --Legion Season 5/6, Plate dup (Horde)
                    [1368] = true, --Legion Season 5/6, Plate dup (Alliance)
                    [1348] = true, --Legion Season 5/6, Plate dup (Alliance)
                    [1291] = true, --Legion Season 3/4, Plate dup (Horde)
                    [1269] = true, --Legion Season 3/4, Plate dup (Horde)
                    [1280] = true, --Legion Season 3/4, Plate dup (Alliance)
                    [1292] = true, --Legion Season 3/4, Plate dup (Alliance)
                    [1165] = true, --Legion Season 1/2, Plate dup (Horde)
                    [1069] = true, --Legion Season 1/2, Plate dup (Horde)
                    [1164] = true, --Legion Season 1/2, Plate dup (Alliance)
                    [1163] = true, --Legion Season 1/2, Plate dup (Alliance)
                    [46] = true, --WoD Season 3, Plate dup (Horde)
                    [49] = true, --WoD Season 3, Plate dup (Horde)
                    [48] = true, --WoD Season 3, Plate dup (Alliance)
                    [45] = true, --WoD Season 3, Plate dup (Alliance)
                    [18] = true, --WoD Season 2, Plate dup (Horde)
                    [21] = true, --WoD Season 2, Plate dup (Horde)
                    [19] = true, --WoD Season 2, Plate dup (Alliance)
                    [17] = true, --WoD Season 2, Plate dup (Alliance)
                    [67] = true, --WoD Season 1, Plate dup (Horde)
                    [71] = true, --WoD Season 1, Plate dup (Horde)
                    [70] = true, --WoD Season 1, Plate dup (Alliance)
                    [68] = true, --WoD Season 1, Plate dup (Alliance)
                    
                    [2744] = true, --DF dup Primal Elements green set(mail)
                    [2248] = true, --SL Season 2 Aspirant (Same as SL Dungeon Set)(Mail)
                    [2176] = true, --SL Season 1 Aspirant (Same as SL Dungeon Set)(Mail)
                    --[1782] = true, --BfA Blightguard dup (Darkshore)(Mail)(Alliance)
                    [1662] = true, --BfA Honorbound dup (Arathi)(Mail)(Alliance)
                    --[1752] = true, --BfA Blightguard dup (Darkshore)(Mail)(Horde)
                    [1674] = true, --BfA Honorbound dup (Arathi)(Mail)(Horde)
                    [1285] = true, --Legion Season 3/4, Mail Shaman/Hunter dup (Horde)
                    [1286] = true, --Legion Season 3/4, Mail Shaman/Hunter dup (Alliance)
                    [38] = true, --WoD Season 3, Mail Shaman/Hunter dup (Horde)
                    [37] = true, --WoD Season 3, Mail Shaman/Hunter dup (Alliance)
                    [16] = true, --WoD Season 2, Mail Shaman/Hunter dup (Horde)
                    [15] = true, --WoD Season 2, Mail Shaman/Hunter dup (Alliance)
                    [59] = true, --WoD Season 1, Mail Shaman/Hunter dup (Horde)
                    [58] = true, --WoD Season 1, Mail Shaman/Hunter dup (Alliance)
                    
                    [2746] = true, --DF dup Primal Elements green set(leather)
                    [2247] = true, --SL Season 2 Aspirant (Same as SL Dungeon Set)(leather)
                    [2175] = true, --SL Season 1 Aspirant (Same as SL Dungeon Set)(leather)
                    --[1789] = true, --BfA Deathguard dup (Darkshore)(leather)(Alliance)
                    [1659] = true, --BfA Honorbound dup (Arathi)(leather)(Alliance)
                    --[1759] = true, --BfA Deathguard dup (Darkshore)(leather)(Horde)
                    [1671] = true, --BfA Honorbound dup (Arathi)(leather)(Horde)
                    [1355] = true, --Legion Season 5/6, leather dup (Horde)
                    [1361] = true, --Legion Season 5/6, leather dup (Horde)
                    [1367] = true, --Legion Season 5/6, leather dup (Horde)
                    [1289] = true, --Legion Season 3/4, leather dup (Horde)
                    [1287] = true, --Legion Season 3/4, leather dup (Horde)
                    [1281] = true, --Legion Season 3/4, leather dup (Horde)
                    [1170] = true, --Legion Season 1/2, leather dup (Horde)
                    [1171] = true, --Legion Season 1/2, leather dup (Horde)
                    [1172] = true, --Legion Season 1/2, leather dup (Horde)
                    [1366] = true, --Legion Season 5/6, leather dup (Alliance)
                    [1360] = true, --Legion Season 5/6, leather dup (Alliance)
                    [1354] = true, --Legion Season 5/6, leather dup (Alliance)
                    [1282] = true, --Legion Season 3/4, leather dup (Alliance)
                    [1288] = true, --Legion Season 3/4, leather dup (Alliance)
                    [1290] = true, --Legion Season 3/4, leather dup (Alliance)
                    [1169] = true, --Legion Season 1/2, leather dup (Alliance)
                    [1168] = true, --Legion Season 1/2, leather dup (Alliance)
                    [1167] = true, --Legion Season 1/2, leather dup (Alliance)
                    [40] = true, --WoD Season 3, leather dup (Horde)
                    [43] = true, --WoD Season 3, leather dup (Horde)
                    [44] = true, --WoD Season 3, leather dup (Alliance)
                    [39] = true, --WoD Season 3, leather dup (Alliance)
                    [25] = true, --WoD Season 2, leather dup (Horde)
                    [27] = true, --WoD Season 2, leather dup (Horde)
                    [26] = true, --WoD Season 2, leather dup (Alliance)
                    [28] = true, --WoD Season 2, leather dup (Alliance)
                    [65] = true, --WoD Season 1, leather dup (Horde)
                    [61] = true, --WoD Season 1, leather dup (Horde)
                    [66] = true, --WoD Season 1, leather dup (Alliance)
                    [62] = true, --WoD Season 1, leather dup (Alliance)
                    
                    [2742] = true, --DF dup Primal Elements green set(cloth)
                    [2246] = true, --SL Season 2 Aspirant (Same as SL Dungeon Set)(cloth)
                    [2174] = true, --SL Season 1 Aspirant (Same as SL Dungeon Set)(cloth)
                    --[1796] = true, --BfA Deathguard dup (Darkshore)(cloth)(Alliance)
                    [1656] = true, --BfA Honorbound dup (Arathi)(cloth)(Alliance)
                    --[1766] = true, --BfA Deathguard dup (Darkshore)(cloth)(Horde)
                    [1668] = true, --BfA Honorbound dup (Arathi)(cloth)(Horde)
                    [1377] = true, --Legion Season 5/6, cloth dup (Horde)
                    [1371] = true, --Legion Season 5/6, cloth dup (Horde)
                    [1277] = true, --Legion Season 3/4, cloth dup (Horde)
                    [1271] = true, --Legion Season 3/4, cloth dup (Horde)
                    [1072] = true, --Legion Season 1/2, cloth dup (Horde)
                    [1160] = true, --Legion Season 1/2, cloth dup (Horde)
                    [1364] = true, --Legion Season 5/6, cloth dup (Alliance)
                    [1376] = true, --Legion Season 5/6, cloth dup (Alliance)
                    [1284] = true, --Legion Season 3/4, cloth dup (Alliance)
                    [1272] = true, --Legion Season 3/4, cloth dup (Alliance)
                    [1137] = true, --Legion Season 1/2, cloth dup (Alliance)
                    [1158] = true, --Legion Season 1/2, cloth dup (Alliance)
                    [51] = true, --WoD Season 3, cloth dup (Horde)
                    [55] = true, --WoD Season 3, cloth dup (Horde)
                    [53] = true, --WoD Season 3, cloth dup (Alliance)
                    [56] = true, --WoD Season 3, cloth dup (Alliance)
                    [32] = true, --WoD Season 2, cloth dup (Horde)
                    [33] = true, --WoD Season 2, cloth dup (Horde)
                    [29] = true, --WoD Season 2, cloth dup (Alliance)
                    [34] = true, --WoD Season 2, cloth dup (Alliance)
                    [75] = true, --WoD Season 1, cloth dup (Horde)
                    [73] = true, --WoD Season 1, cloth dup (Horde)
                    [78] = true, --WoD Season 1, cloth dup (Alliance)
                    [74] = true, --WoD Season 1, cloth dup (Alliance)
                    
                    [1450] = true, --Trial of Style cloth duplicate with new Blizz TBC Dungeon
                    [2677] = true, --trading post void-bound plate
                    [2676] = true, --trading post void-bound mail
                    [2660] = true, --trading post void-bound leather
                    [2659] = true, --trading post void-bound cloth
                    
                  [4492] = true, --Mail, Legion(set 1), EMerald Drake Hunter's Kit (duplicate of the TW set)
                  [4446] = true, --Mail, Valhallas gold/Sunborne Runemail (duplicate)
                  [4482] = true, --Leather, Argus, Gold/Arinor Keeper's (duplicate of 1470 Burnished Triumvirate Armor)
                  [4456] = true, --Plate, Valhallas gold/Winged Plate (duplicate)
                  
                  --legion:remix artifact weapons
                  --plate
                  [4575] = true,
                  [4916] = true,
                  [4917] = true,
                  [4918] = true,
                  [4919] = true,
                  [4920] = true,
                  [4921] = true,
                  [4922] = true,
                  [4923] = true,
                  [4924] = true,
                  [4925] = true,
                  [4925] = true,
                  [4926] = true,
                  [4927] = true,
                  [4928] = true,
                  [4929] = true,
                  [5006] = true,
                  [5007] = true,
                  [5005] = true,
                  [5008] = true,
                  [5009] = true,
                  [5010] = true,
                  [5011] = true,
                  [5012] = true,
                  [5013] = true,
                  [5014] = true,
                  [5015] = true,
                  [5016] = true,
                  [5017] = true,
                  [5018] = true,
                  [5019] = true,
                  [5080] = true,
                  [5081] = true,
                  [5082] = true,
                  [5083] = true,
                  [5084] = true,
                  [5085] = true,
                  [5086] = true,
                  [5087] = true,
                  [5088] = true,
                  [5089] = true,
                  [5090] = true,
                  [5091] = true,
                  [5092] = true,
                  [5093] = true,
                  [5094] = true,
                  --mail
                  [4960] = true,
                  [4961] = true,
                  [4962] = true,
                  [4963] = true,
                  [4964] = true,
                  [4965] = true,
                  [4966] = true,
                  [4967] = true,
                  [4968] = true,
                  [4969] = true,
                  [4970] = true,
                  [4971] = true,
                  [4972] = true,
                  [4973] = true,
                  [4974] = true,
                  [5051] = true,
                  [5052] = true,
                  [5053] = true,
                  [5054] = true,
                  [5050] = true,
                  [5055] = true,
                  [5056] = true,
                  [5057] = true,
                  [5058] = true,
                  [5059] = true,
                  [5060] = true,
                  [5061] = true,
                  [5062] = true,
                  [5063] = true,
                  [5064] = true,
                  --leather
                  [4930] = true,
                  [4931] = true,
                  [4932] = true,
                  [4933] = true,
                  [4934] = true,
                  [4935] = true,
                  [4936] = true,
                  [4937] = true,
                  [4938] = true,
                  [4939] = true,
                  [4940] = true,
                  [4941] = true,
                  [4942] = true,
                  [4943] = true,
                  [4944] = true,
                  [4945] = true,
                  [4946] = true,
                  [4947] = true,
                  [4948] = true,
                  [4949] = true,
                  [4950] = true,
                  [4951] = true,
                  [4952] = true,
                  [4953] = true,
                  [4954] = true,
                  [4955] = true,
                  [4956] = true,
                  [4957] = true,
                  [4958] = true,
                  [4959] = true,
                  [4990] = true,
                  [4991] = true,
                  [4992] = true,
                  [4993] = true,
                  [4994] = true,
                  [4995] = true,
                  [4996] = true,
                  [4997] = true,
                  [4998] = true,
                  [4999] = true,
                  [5000] = true,
                  [5001] = true,
                  [5002] = true,
                  [5003] = true,
                  [5004] = true,
                  [5035] = true,
                  [5036] = true,
                  [5037] = true,
                  [5038] = true,
                  [5039] = true,
                  [5040] = true,
                  [5041] = true,
                  [5042] = true,
                  [5043] = true,
                  [5044] = true,
                  [5045] = true,
                  [5046] = true,
                  [5047] = true,
                  [5048] = true,
                  [5049] = true,
                  --cloth
                  [4975] = true,
                  [4976] = true,
                  [4977] = true,
                  [4978] = true,
                  [4979] = true,
                  [4980] = true,
                  [4981] = true,
                  [4982] = true,
                  [4983] = true,
                  [4984] = true,
                  [4985] = true,
                  [4986] = true,
                  [4987] = true,
                  [4988] = true,
                  [4989] = true,
                  [5020] = true,
                  [5021] = true,
                  [5022] = true,
                  [5023] = true,
                  [5024] = true,
                  [5025] = true,
                  [5026] = true,
                  [5027] = true,
                  [5028] = true,
                  [5029] = true,
                  [5030] = true,
                  [5031] = true,
                  [5032] = true,
                  [5033] = true,
                  [5034] = true,
                  [5065] = true,
                  [5066] = true,
                  [5067] = true,
                  [5068] = true,
                  [5069] = true,
                  [5070] = true,
                  [5071] = true,
                  [5072] = true,
                  [5073] = true,
                  [5074] = true,
                  [5075] = true,
                  [5076] = true,
                  [5077] = true,
                  [5078] = true,
                  [5079] = true,
};

--Gets favorite state from savedvariables
local function IsFavorite(setID)
  return ExS_TmogFavorites[setID];
end
--Sets favorite state to savedvariables
local function SetFavorite(setID, isFav)
  ExS_TmogFavorites[setID] = isFav and true or nil;
  
  TransmogFrame.WardrobeCollection.TabContent.SetsFrame:RefreshCollectionEntries();
end

----
-- Get the set data by its ID.
----
local function GetTransmogrifySetByID(SetID)
  if (SetsForTransmogrifyIndex and SetsForTransmogrifyIndex[SetID] ~= nil) then
    return SetsForTransmogrify[SetsForTransmogrifyIndex[SetID]];
  end
  
	return nil;
end

----
-- Sort Sets.
----
local function SortSets()
  local comparison = function(set1, set2)
    if set1 == nil then
      if set2 ~= nil then return false; end
      if set2 == nil then return; end
    end
    if set2 == nil then return true; end
    
		if ( ExS_TmogFavorites[set1.setID] ~= ExS_TmogFavorites[set2.setID] ) then
			return ExS_TmogFavorites[set1.setID];
		end
    
    
    if ExS_Settings.transmogrifierSortNotFullyUsableLast and set1.collected ~= set2.collected then
      return set1.collected and true or false;
    end
    
    if app.heritageSets[set1.setID] ~= nil and app.heritageSets[set2.setID] == nil then return true; end
    if app.heritageSets[set2.setID] ~= nil and app.heritageSets[set1.setID] == nil then return false; end
    
    if ExS_Settings.transmogrifierSortHolidaysFirst then
      local isSet1HolidayActive = app.CheckSetActiveMonth(set1.holiday);
      local isSet2HolidayActive = app.CheckSetActiveMonth(set2.holiday);
      if isSet1HolidayActive ~= isSet2HolidayActive then
        return isSet1HolidayActive;
      end
    end
    
		if ( set1.patchID ~= set2.patchID ) then
			return set1.patchID > set2.patchID;
		end
    
    if set1.classMask ~= set2.classMask then
      return set1.classMask < set2.classMask;
    end
    
		if ( set1.uiOrder ~= set2.uiOrder ) then
		  return set1.uiOrder > set2.uiOrder;
		end
    
		return set1.setID > set2.setID;
	end

	table.sort(SetsForTransmogrify, comparison);
  
  for i=1,#SetsForTransmogrify do
    SetsForTransmogrifyIndex[SetsForTransmogrify[i].setID] = i;
  end
end

----
--Predefined % values for using incomplete sets.
----
local incompletePercents = {
  [1] = {
      0,--1
      0,--2
      0,--3
      0,--4
      0,--5
      0,--6
      0,--7
      0,--8
      0,--9
      0,--10
    },
  [2] = {
      1,--1
      1,--2
      1,--3
      1,--4
      1,--5
      0,--6
      0,--7
      0,--8
      0,--9
      0,--10
    },
  [3] = {
      2,--1
      2,--2
      2,--3
      1,--4
      1,--5
      1,--6
      0,--7
      0,--8
      0,--9
      0,--10
    },
  [4] = {
      3,--1
      3,--2
      2,--3
      2,--4
      2,--5
      1,--6
      1,--7
      0,--8
      0,--9
      0,--10
    },
  [5] = {
      4,--1
      4,--2
      3,--3
      3,--4
      2,--5
      2,--6
      1,--7
      1,--8
      0,--9
      0,--10
    },
  [6] = {
      5,--1
      4,--2
      4,--3
      3,--4
      3,--5
      2,--6
      1,--7
      1,--8
      0,--9
      0,--10
    },
  [7] = {
      6,--1
      5,--2
      4,--3
      4,--4
      3,--5
      2,--6
      2,--7
      1,--8
      0,--9
      0,--10
    },
  [8] = {
      7,--1
      6,--2
      5,--3
      4,--4
      4,--5
      3,--6
      2,--7
      1,--8
      0,--9
      0,--10
    },
  [9] = {
      8,--1
      7,--2
      6,--3
      5,--4
      4,--5
      3,--6
      2,--7
      1,--8
      0,--9
      0,--10
    },
  [10] = {
      9,--1
      8,--2
      7,--3
      6,--4
      5,--5
      4,--6
      3,--7
      2,--8
      1,--9
      0,--10
    },
  [11] = {
      9,--1
      8,--2
      7,--3
      6,--4
      5,--5
      4,--6
      3,--7
      2,--8
      1,--9
      0,--10
    }
}

----
-- Test if the source is usable.
----
local function TransmogrifySourceTest(sourceID)
  local appInfo = C_TransmogCollection.GetAppearanceInfoBySource(sourceID);
  
  if appInfo and appInfo.appearanceIsUsable and appInfo.isAnySourceValidForPlayer then
    return true;
  end
  return false, appInfo and appInfo.isAnySourceValidForPlayer or nil;
end

----
-- Returns if the set is complete and usable.
----
local function IsSetCompletedAndUsable(setID, givenSet)
  local set = givenSet;
  if not givenSet then set = GetTransmogrifySetByID(setID) end
  if not set.sources then set.sources = app.GetSetSources(setID, givenSet); end
  --local sourcesToRemove = {};
  --local sourcesToAdd = {};
  if not set.altSourcesChecked and not set.altSources and app.altAppearancesDB[set.expansionID+1] then
    for i=1,#app.altAppearancesDB[set.expansionID+1] do
      if app.altAppearancesDB[set.expansionID+1][i][1] == setID then
        if not set.altSources then
          set.altSources = {};
          set.altSourceNumbers = {};
        end
        local sID = app.altAppearancesDB[set.expansionID+1][i][2];
        if not set.altSources[sID] then
          set.altSources[sID] = { sID, app.altAppearancesDB[set.expansionID+1][i][3] };
          set.altSourceNumbers[sID] = 1;
        else
          tinsert(set.altSources[sID], app.altAppearancesDB[set.expansionID+1][i][3]);
        end
      end
    end
    set.altSourcesChecked = true;
  end
  
  if not set.sourcesCount then
    set.sourcesCount = 0;
    for a,b in pairs(set.sources) do
      set.sourcesCount = set.sourcesCount + 1;
    end
  end
  
  if set.sourcesCount == 0 then return end
  
  local maxMissing = incompletePercents[set.sourcesCount][ExS_Settings.transmogrifierIncompleteFilter];
  local numMissing = 0;
  
  set.slottedSources = {}
  set.unusableSlottedSources = {}
  
  local removeSources = {}
  local addSources = {}
  
  for sourceID,_ in pairs(set.sources) do
    --invSlot
    local invSlot = C_TransmogCollection.GetSourceInfo(sourceID).inventorySlot;
    if not invSlot then
      invSlot = C_TransmogOutfitInfo.GetTransmogOutfitSlotForInventoryType(C_TransmogCollection.GetSourceInfo(sourceID).invType);
    end
    
    local usableSource = false;
    --if not alt appearance
    if not (set.altSources and set.altSources[sourceID]) then
      if TransmogrifySourceTest(sourceID) then
        usableSource = true;
        set.slottedSources[invSlot] = sourceID;
      else
        if ExS_Settings.transmogrifierHideNonUsableSlots then
          tinsert(removeSources, sourceID)
        end
        set.unusableSlottedSources[invSlot] = true;
      end
    else
      --check the alt appearances
      for i=#set.altSources[sourceID],1,-1 do
        if not TransmogrifySourceTest(set.altSources[sourceID][i]) then
          table.remove(set.altSources[sourceID], i);
        end
      end
      
      if #set.altSources[sourceID] <= 1 then
        --if there were alt appearances but only 1 appearance is usable
        if #set.altSources[sourceID] == 1 then
          local sID = sourceID;
          if set.altSources[sourceID][1] ~= sourceID then
            local altApp = set.altSources[sourceID][1];
            tinsert(removeSources, sourceID)
            tinsert(addSources,altApp)
            sID = altApp;
          end
          usableSource = true;
          set.slottedSources[invSlot] = sID;
        --if there were alt appearances but none of the them were usable
        else
          if ExS_Settings.transmogrifierHideNonUsableSlots then
            tinsert(removeSources, sourceID)
          end
          set.unusableSlottedSources[invSlot] = true;
        end
        set.altSources[sourceID] = nil;
        set.altSourceNumbers[sourceID] = nil;
      --if there were alt appearances and more than 1 are usable
      else
        if #set.altSources[sourceID] < set.altSourceNumbers[sourceID] then
          set.altSourceNumbers[sourceID] = #set.altSources[sourceID];
        end
        usableSource = true;
        --if the original source isn't collected, but one of the alt appearances is, need to swap stuff around
        if set.altSources[sourceID][1] ~= sourceID then
          set.altSources[set.altSources[sourceID][1]] = set.altSources[sourceID];
          tinsert(addSources,set.altSources[sourceID][1])
          
          set.slottedSources[invSlot] = set.altSources[sourceID][1];
          set.altSourceNumbers[set.altSources[sourceID][1]] = set.altSourceNumbers[sourceID]
          set.altSourceNumbers[sourceID] = nil;
          set.altSources[sourceID] = nil;
          tinsert(removeSources, sourceID)
        else
          set.slottedSources[invSlot] = sourceID;
        end
      end
    end
    
    
    if not usableSource then
      --return false;
      numMissing = numMissing + 1;
      if numMissing > maxMissing then
        return false;
      end
    end
  end
  
  for i=1,#removeSources do
    set.sources[removeSources[i]] = nil;
  end
  for i=1,#addSources do
    set.sources[addSources[i]] = true;
  end
  
  --remove the alt sources if we are left with none
  if set.altSources then
    local deleteAltSources = true
    for a,b in pairs(set.altSources) do
      deleteAltSources = false;
      break;
    end
    if deleteAltSources then
      set.altSources = nil
      set.altSourcesNumbers = nil
    end
  end
  
  if numMissing > 0 then
    set.collected = false;
    set.numUsable = set.sourcesCount - numMissing;
    set.UsablePerc = set.numUsable / set.sourcesCount;
  else
    set.collected = true;
  end
  
  return true;
end

----
--
----
local transmogrifyLevel = UnitLevel('player');
local _,_,transmogrifyRace = UnitRace('player');
local _,_,transmogrifyClass = UnitClass('player');
local transmogrifyFaction = UnitFactionGroup('player');
--Adds a set to the transmogrify list if it is usable.
local function UseSetForTransmogrify(data)
  if data.name == "PH" then return; end
  -- If this is a set to hide, don't use it. This check done first as it is super cheap.
  if setsToHide[data.setID] then return; end
  
  if ExS_Settings.transmogrifierHideTradingPost and (data.tp or app.setsFlagTP[data.setID]) then return; end
  if ExS_Settings.transmogrifierHideShopsets and (data.shop or app.setsFlagShop[data.setID]) then return; end
  if ExS_Settings.transmogrifierHidePartial and (data.incomplete or app.setsFlagPartial[data.setID]) then return; end
  
  if app.racialSets[data.setID] then data.raceID = app.racialSets[data.setID] end
  if app.setsAltExpansionID[data.setID] then data.expansionID = app.setsAltExpansionID[data.setID] end
  
  -- If we are only showing Raid Sets, hide everything else.
  if ExS_Settings.transmogrifierShowOnlyRaidSets then
    if app.isRaidSet[data.expansionID+1] then
      if not app.isRaidSet[data.expansionID+1][data.setID] then return; end
    else
      return;
    end
  end
  
  -- If it is a Heritage set, use if for current race.
  if app.heritageSets[data.setID] ~= nil then
    if type(app.heritageSets[data.setID]) == "number" then
      if app.heritageSets[data.setID] ~= transmogrifyRace then
        return;
      end
    else
      if not app.heritageSets[data.setID][transmogrifyRace] then return; end
    end
  elseif data.raceID then
    if type(data.raceID) == "number" then
      if data.raceID ~= transmogrifyRace then
        return;
      end
    elseif not data.raceID[transmogrifyRace] then
      return;
    end
  end
  
  -- If this is for the other faction, don't use it.
  if (data.requiredFaction ~= nil) and not (data.requiredFaction == transmogrifyFaction) then return; end
  -- If this is from an expansion that is hidden by a filter setting, don't use it.
  -- For possible future use.
  if data.expansionID ~=100 and not ExS_Settings.transmogrifierExpansionToggles[data.expansionID + 1] then return; end
  
  -- Show/Hide based on PvP/PvE filters.
  local isPvp = app.pvpDescriptions[data.description]
  if isPvp and not ExS_Settings.transmogrifierFilterPvP then
    return;
  elseif not isPvp and not ExS_Settings.transmogrifierFilterPvE then
    return;
  end
  
  if app.setsSetClassMask[data.setID] then data.classMask = app.setsSetClassMask[data.setID] end
  -- Check for correct class. (Or corect weight if displayOnlyMyClass is not checked).
  if not (data.classMask == 0 or data.classMask == 16383 or data.classMask == 8191 or data.classMask == 24575) then
    local ClassArmors-- = app.ClassMaskMap[transmogrifyClass];
    
    if ExS_Settings.transmogrifierDisplayOnlyMyClass then
      ClassArmors = app.ClassArmorMask[transmogrifyClass];
    else
      ClassArmors = app.ClassMaskMap[transmogrifyClass];
    end
    
    local classCorrect = false;
    for i = 1, #ClassArmors do
      if data.classMask == ClassArmors[i] then
        classCorrect = true;
        break;
      end
    end
    if not classCorrect then return; end
  end
  
  data.sources = app.GetSetSources(data.setID, data);
  if app.altAppearancesDB[data.expansionID+1] and app.altAppearancesDB[data.expansionID+1][data.setID] then
    data.altSources = {}
    data.altSourceNumbers = {}
    for i=1,#app.altAppearancesDB[data.expansionID+1][data.setID] do
      if not data.altSources[app.altAppearancesDB[data.expansionID+1][data.setID][i][1]] then
        data.altSources[app.altAppearancesDB[data.expansionID+1][data.setID][i][1]] = { app.altAppearancesDB[data.expansionID+1][data.setID][i][1] };
        data.altSourceNumbers[app.altAppearancesDB[data.expansionID+1][data.setID][i][1]] = 1;
      end
      tinsert(data.altSources[app.altAppearancesDB[data.expansionID+1][data.setID][i][1]], app.altAppearancesDB[data.expansionID+1][data.setID][i][2]);
    end
  end
  
  if searchText then
    local start, _ = string.find(string.lower(data.name), searchText);
    if start == nil then
      if data.label then
        start, _ = string.find(string.lower(data.label), searchText);
        if start == nil then
          if data.description then
            start, _ = string.find(string.lower(data.description), searchText);
            if start == nil then return; end
          else
            return;
          end
        end
      else
        return;
      end
    end
  end
  
  -- If we are here and the set is complete, it can be added to the transmogrify list.
  if IsSetCompletedAndUsable(data.setID, data) then
    if IsFavorite(data.setID) then data.favorite = true;end
    
    --check for updated patchIDs
    if app.altPatchID[data.expansionID+1] and app.altPatchID[data.expansionID+1][data.setID] then
      data.patchID = app.altPatchID[data.expansionID+1][data.setID];
    end
    
    --check for Holiday flag
    if app.holidayDB[data.expansionID+1] and app.holidayDB[data.expansionID+1][data.setID] then
      data.holiday = app.holidayDB[data.expansionID+1][data.setID];
    end
    
    --check for updated labels
    if app.altLabelDB[data.expansionID+1] and app.altLabelDB[data.expansionID+1][data.setID] then
      data.label = app.altLabelDB[data.expansionID+1][data.setID];
    elseif app.altLabelAppendDB[data.expansionID+1] and app.altLabelAppendDB[data.expansionID+1][data.setID] then
      data.label = data.label..app.altLabelAppendDB[data.expansionID+1][data.setID];
    end
    
    --data.slottedSources = {}
    --for a,b in pairs(data.sources) do
    --  local invSlot = C_TransmogCollection.GetSourceInfo(a).inventorySlot;
    --  if not invSlot then
    --    invSlot = C_TransmogOutfitInfo.GetTransmogOutfitSlotForInventoryType(C_TransmogCollection.GetSourceInfo(a).invType);
    --  end
    --  data.slottedSources[invSlot] = a;
    --end
    
    table.insert(SetsForTransmogrify, data);
  end
end
app.UseSetForTransmogrify = UseSetForTransmogrify;

----
-- Gettor for the transmogrify sets.
-- Will Fill in the transmogrify table if it hasn't be filled yet.
----
--app.transmogrifyCallback = false;
local function GetUsableSets(force)
  if not TransmogrifierOpenedOnce then return; end
  if force then wipe(SetsForTransmogrify); SetsForTransmogrify = nil; wipe(SetsForTransmogrifyIndex); SetsForTransmogrifyIndex = nil; end
  if SetsForTransmogrify == nil then
    SetsForTransmogrify = {}
    SetsForTransmogrifyIndex = {}
    
    local sets = C_TransmogSets.GetAllSets();
    for _,data in pairs(sets) do
      UseSetForTransmogrify(data);
    end
    --app.transmogrifyCallback = true;
    for _,callback in pairs(app.ExpandedCallbacks) do
      callback(true);
    end
    --app.transmogrifyCallback = false;
    
    --sort list
    SortSets()
    
    TransmogFrame.WardrobeCollection.TabContent.SetsFrame:RefreshCollectionEntries();
  end
  
  return SetsForTransmogrify;
end

----
--
----
local function GetSetSourceData(self, setID)
  local set = GetTransmogrifySetByID(setID);
  
  if set.transmogrifierSources == nil then
    set.transmogrifierSources = { primaryAppearances = {} }
    for source,isCollected in pairs(set.sources) do
      tinsert(set.transmogrifierSources.primaryAppearances, {collected=isCollected,appearanceID=source})
    end
  end
  
  return set.transmogrifierSources
end

----
-- Find the first worn item that is included in a set.
----

--need to listen for when the slots get updated to update these
--VIEWED_TRNASMOG_OUTFIT_SLOT_REFRESH
local firstWornSetID, firstWornIsPend;
local function GetFirstWornSetID(self)
  --if self.selectedSetID then return self.selectedSetID end
	--local transmogSourceIDs = { };
	for tmogLoc, info in pairs(TransmogFrame.CharacterPreview:GetCurrentTransmogInfo()) do
		if tmogLoc:IsAppearance() then
			--local sourceID = select(sourceIndex, TransmogUtil.GetInfoForEquippedSlot(tmogLoc));
			--if ( sourceID ~= Constants.Transmog.NoTransmogID ) then
				--transmogSourceIDs[button.transmogLocation:GetSlotID()] = app.AppID(sourceID)
        local setIDs, isArmor = app.FindSetIDBySourceID(info.transmogID)
        if setIDs and isArmor then
          for i=1,#setIDs do
            if GetTransmogrifySetByID(setIDs[i]) then
              firstWornSetID = setIDs[i];
              firstWornIsPend = info.hasPending;
              return;
            end
          end
        end
			--end
		end
	end
	--local usableSets = GetUsableSets();
	--for _, set in ipairs(usableSets) do
	--	local setMatched = false;
	--	for slotID, transmogSourceID in pairs(transmogSourceIDs) do
	--		local appID = GetSetSourcesForSlot(set.setID, slotID,set.sources,true);
	--			if ( transmogSourceID == appID ) then
	--				setMatched = true;
	--				break;
	--			end
	--	end
	--	if ( setMatched ) then
	--		return set.setID;
	--	end
	--end
	--return nil, nil;
end

----
--
----
local function UpdateSet(self)
	if not self.elementData then
		return;
	end
	-- Base Appearance
	--for sourceID, collected in pairs(self.elementData.set.sources) do
	--	self:TryOn(sourceID);
	--end
	for _index, primaryAppearance in ipairs(self.elementData.sourceData.primaryAppearances) do
		self:TryOn(primaryAppearance.appearanceID);
	end
	-- Collected Border/Overlay appearances
	local borderAtlas = self.elementData.set.collected and "transmog-setcard-default" or "transmog-setcard-incomplete";
	self.Border:SetAtlas(borderAtlas);
	self.Highlight:SetAtlas(borderAtlas);
	self.IncompleteOverlay:SetShown(not self.elementData.set.collected);
  
  --Transmog applied State
	local transmogStateAtlas;
  if not firstWornSetID then GetFirstWornSetID(self); end
	if self.elementData.set.setID == firstWornSetID then
		if firstWornIsPend then
			transmogStateAtlas = "transmog-setcard-transmogrified-pending";
		else
			transmogStateAtlas = "transmog-setcard-transmogrified";
		end
	end
	if transmogStateAtlas then
		self.TransmogStateTexture:SetAtlas(transmogStateAtlas, TextureKitConstants.IgnoreAtlasSize);
		self.TransmogStateTexture:Show();
		if firstWornIsPend then
			self.PendingFrame:Show();
			self.PendingFrame.Anim:Restart();
		else
			self.PendingFrame.Anim:Stop();
			self.PendingFrame:Hide();
		end
		if self.elementData.collectionFrame:GetOutfitSlotSavedState() then
			self.SavedFrame:Show();
			self.SavedFrame.Anim:Restart();
			local outfitSlotSaved = false;
			self.elementData.collectionFrame:SetOutfitSlotSavedState(outfitSlotSaved);
		end
	else
		self.TransmogStateTexture:Hide();
		self.PendingFrame.Anim:Stop();
		self.PendingFrame:Hide();
	end
	-- Icons
	self.Favorite.Icon:SetShown(IsFavorite(self.elementData.set.setID));
end

----
--
----
local function UpdateSetSourceDataAltApp(setID, sourceID, altSourceID)
  local set = GetTransmogrifySetByID(setID);
  
  if set.transmogrifierSources ~= nil then
    for a,b in pairs(set.transmogrifierSources.primaryAppearances) do
      if b.appearanceID == sourceID then
        b.appearanceID = altSourceID;
        break;
      end
    end
  end
  
  for a,b in pairs(set.slottedSources) do
    if b == sourceID then
      set.slottedSources[a] = altSourceID;
    end
  end
end

----
--
----
local function SwapToAltSpecific(setID, sourceID, altSourceID)
  local set = GetTransmogrifySetByID(setID);
  
  local index;
  set.altSources[altSourceID] = {}
  for i=1,#set.altSources[sourceID] do
    if set.altSources[sourceID][i] == altSourceID then
      index = i;
    end
    set.altSources[altSourceID][i] = set.altSources[sourceID][i]
  end
  
  set.altSourceNumbers[altSourceID] = index;
  set.altSources[sourceID] = nil;
  set.altSourceNumbers[sourceID] = nil;
  
  UpdateSetSourceDataAltApp(setID, sourceID, altSourceID)
end

----
--
----
local function SwapToAlt(setID, sourceID)
  local set = GetTransmogrifySetByID(setID);
  
  local index = 1
  if set.altSourceNumbers[sourceID] ~= #set.altSources[sourceID] then
    index = set.altSourceNumbers[sourceID] + 1
  end
  local altSourceID = set.altSources[sourceID][index];
  
  SwapToAltSpecific(setID, sourceID, altSourceID);
end

----
--
----
local function SwapToAltBySlot(setID, slot)
  local set = GetTransmogrifySetByID(setID);
  local sourceID = set.slottedSources[slot];
  
  SwapToAlt(setID, sourceID);
end

local hiddenVisuals = {
  [0] = 77344,--head
  [1] = 77343,--shoulderL
  [2] = 77343,--shoulderR
  [3] = 77345,--Back
  [4] = 104602,--Chest
  [5] = 83203,--Tabard
  [6] = 83202,--Shirt
  [7] = 104604,--Wrist
  [8] = 94331,--Glove
  [9] = 84223,--Belt
  [10] = 198608,--Pants
  [11] = 104603,--boots
}
local slotNames = { app.GetLocalizedString("Helm"),
                    app.GetLocalizedString("Shoulders"),
                    app.GetLocalizedString("Back"),
                    app.GetLocalizedString("Chest"),
                    app.GetLocalizedString("Tabard"),
                    app.GetLocalizedString("Shirt"),
                    app.GetLocalizedString("Wrists"),
                    app.GetLocalizedString("Gloves"),
                    app.GetLocalizedString("Waist"),
                    app.GetLocalizedString("Pants"),
                    app.GetLocalizedString("Boots"),
                  };
local function SetTransmogToFirstKnownSource(sourceID, slot)
  local s;
  for a,b in pairs(C_TransmogCollection.GetAllAppearanceSources(app.AppID(sourceID))) do
    local sInfo = C_TransmogCollection.GetSourceInfo(b)
    if sInfo.isValidSourceForPlayer and sInfo.isCollected then
      s = b;
      break;
    end
  end
  
  if s == nil then
    RunNextFrame(function() SetTransmogToFirstKnownSource(sourceID, slot) end)
  else
    C_TransmogOutfitInfo.SetPendingTransmog(slot,0,0,s,Enum.TransmogOutfitDisplayType.Assigned);
  end
end
----
-- Handle mouse left click on a set in the sets tab.
----
local function OnLeftClickSet(self, button)
  if button == "LeftButton" then
		PlaySound(SOUNDKIT.UI_TRANSMOG_ITEM_CLICK);
    
    local set = GetTransmogrifySetByID(self.elementData.set.setID)
    
    --apply the slots to the outfit
    --if set to hide unused slots, apply a hidden transmo
    --duplicate for both shoulders
    for ind=1,11 do
      i = ind; if i < 3 then i = i - 1; end
      if set.slottedSources[i] then
        
        SetTransmogToFirstKnownSource(set.slottedSources[i], i)
        --C_TransmogOutfitInfo.SetPendingTransmog(i,0,0,set.slottedSources[i],Enum.TransmogOutfitDisplayType.Assigned)
        if i == 1 then
          SetTransmogToFirstKnownSource(set.slottedSources[i], 2)
          --C_TransmogOutfitInfo.SetPendingTransmog(2,0,0,set.slottedSources[i],Enum.TransmogOutfitDisplayType.Assigned)
        end
      elseif ExS_Settings.transmogrifierHideEmptySlots then
        C_TransmogOutfitInfo.SetPendingTransmog(i,0,0,hiddenVisuals[i],Enum.TransmogOutfitDisplayType.Hidden)
        if i == 1 then
          C_TransmogOutfitInfo.SetPendingTransmog(2,0,0,hiddenVisuals[i],Enum.TransmogOutfitDisplayType.Hidden)
        end
      end
    end
  end
end

----
-- Handle mouse right click on a set in the sets tab.
----
local function OnRightClickSet(self, button)
  if button == "RightButton" then
    MenuUtil.CreateContextMenu(self, function(_owner, root)
      root:SetTag("MENU_TRANSMOG_SETS_MODEL_FILTER");
      --set/unset fav
      local isFavorite = IsFavorite(self.elementData.set.setID);
      local text = isFavorite and TRANSMOG_ITEM_UNSET_FAVORITE or TRANSMOG_ITEM_SET_FAVORITE;
      root:CreateButton(text, function()
        SetFavorite(self.elementData.set.setID, not isFavorite);
        SortSets();
        TransmogFrame.WardrobeCollection.TabContent.SetsFrame:RefreshCollectionEntries();
      end);
      
      local set = GetTransmogrifySetByID(self.elementData.set.setID);
      
      --Apply only one slot's appearance
      local but = root:CreateButton(app.GetLocalizedString("xmogApplySpecificSlots"), nil);
      for ind=1,11 do
        local i = ind; if i < 3 then i = i - 1; end
        if not set.slottedSources[i] or set.unusableSlottedSources[i] then
          local subbut = but:CreateCheckbox(slotNames[ind],function() return false end,function() return end);
          subbut:SetEnabled(false)
        else
          local subbut = but:CreateCheckbox(slotNames[ind],
                            function()
                                local setSlot = app.AppID(set.slottedSources[i]);
                                local outfitSlot = app.AppID(C_TransmogOutfitInfo.GetViewedOutfitSlotInfo(i,0,0).transmogID)
                                return setSlot == outfitSlot;
                                --return set.slottedSources[i] == C_TransmogOutfitInfo.GetViewedOutfitSlotInfo(i,0,0).transmogID;
                              end,
                            function()
                              C_TransmogOutfitInfo.SetPendingTransmog(i,0,0,set.slottedSources[i],Enum.TransmogOutfitDisplayType.Assigned);
                              --if shoulders, apply the other shoulder
                              if i == 1 then
                                C_TransmogOutfitInfo.SetPendingTransmog(2,0,0,set.slottedSources[i],Enum.TransmogOutfitDisplayType.Assigned);
                              end
                            end
                       );
          subbut:SetResponse(MenuResponse.Refresh);
        end
      end
      but:CreateDivider();
      local subbut = but:CreateButton(CANCEL,function() return end);
      subbut:SetResponse(MenuResponse.CloseAll);
      
      --Handle Alt Appearances
      if set.altSources then
        root:CreateDivider();
        root:CreateTitle(app.GetLocalizedString("xmogAltAppearances"));
        
        for ind=1,11 do
          local i = ind; if i < 3 then i = i - 1; end
          if not set.slottedSources[i] then
            local but = root:CreateButton(slotNames[ind],nil);
            but:SetEnabled(false)
          else
            if not set.altSources[set.slottedSources[i]] then
              local but = root:CreateButton(slotNames[ind],nil);
              but:SetEnabled(false)
            else
              local but = root:CreateButton(slotNames[ind],function()
                  SwapToAltBySlot(self.elementData.set.setID, i);
                  UpdateSet(self)
                end);
              but:SetResponse(MenuResponse.CloseAll);
              but:SetShouldRespondIfSubmenu(true)
              for j=1,#set.altSources[set.slottedSources[i]] do
                but:CreateRadio(C_TransmogCollection.GetSourceInfo(set.altSources[set.slottedSources[i]][j]).name,
                                function() return j==set.altSourceNumbers[set.slottedSources[i]] end,
                                function()
                                    SwapToAltSpecific(self.elementData.set.setID, set.slottedSources[i], set.altSources[set.slottedSources[i]][j])
                                    UpdateSet(self)
                                  end )
              end
            end
          end
        end
      else
        root:CreateDivider();
        local but = root:CreateButton(app.GetLocalizedString("xmogNoAltAppearances"), nil);
        but:SetEnabled(false);
      end
      
      
      --open to collection
      root:CreateDivider();
      root:CreateButton(TRANSMOG_SET_OPEN_COLLECTION, function()
        TransmogUtil.OpenCollectionToSet(self.elementData.set.setID);
      end);
      root:CreateButton(CANCEL, function()
        return;
      end);
    end);
  end
end

----
-- Create the tooltip when over a set in the sets tab.
----
local UNUSABLE_SLOT_ICON = "|A:Islands-MarkedArea:12:12:0:-1|a";
local function RefreshTooltip(self)
	if not self.elementData then
		return;
	end

	GameTooltip:SetOwner(self, "ANCHOR_RIGHT");

  local setQuality = self.elementData.set.setID < app.expandedID and app.colors.EPIC or app.colors.RARE;
  
  GameTooltip:SetText(self.elementData.set.name, setQuality.r, setQuality.g, setQuality.b);

  if self.elementData.set.label then
    GameTooltip:AddLine(self.elementData.set.label);
  end
  if self.elementData.set.description then
    GameTooltip_AddDisabledLine(GameTooltip,self.elementData.set.description);
  end
  GameTooltip_AddColoredLine(GameTooltip,_G["EXPANSION_NAME"..(self.elementData.set.expansionID)],app.colors.EXP[self.elementData.set.expansionID])
  
  if not self.elementData.set.collected then
    GameTooltip_AddColoredDoubleLine(GameTooltip,app.GetLocalizedString("transmogrifierNotFullyUsable"),self.elementData.set.numUsable.."/"..self.elementData.set.sourcesCount,app.colors.YELLOW_FONT_COLOR,app.MergeColors(self.elementData.set.UsablePerc))
    
    for ind=1,11 do
      local i = ind; if i < 3 then i = i - 1; end
      if self.elementData.set.unusableSlottedSources[i] then
        GameTooltip:AddLine("  "..UNUSABLE_SLOT_ICON..slotNames[ind]);
      end
    end
  end
  
  if app.devMode then
    if self.elementData.set.setID then
      GameTooltip:AddDoubleLine("SetID:",self.elementData.set.setID);
    end
    if self.elementData.set.expansionID then
      GameTooltip:AddDoubleLine("ExpansionID:",self.elementData.set.expansionID);
    end
    if self.elementData.set.patchID then
      GameTooltip:AddDoubleLine("PatchID:",self.elementData.set.patchID);
    end
    if self.elementData.set.classMask then
      GameTooltip:AddDoubleLine("ClassMask:",self.elementData.set.classMask);
    end
  end
	--	GameTooltip_AddDisabledLine(GameTooltip, TRANSMOG_SET_INCOMPLETE);

	GameTooltip:Show();
end

----
--Helper function for easily making a checkbox button for the filter dropdown menu.
----
local function AddSimpleCheckbox(root, labelName, variableAsString)
  local button = root:CreateCheckbox(labelName, 
        function() return ExS_Settings[variableAsString] end,
        function()
          ExS_Settings[variableAsString] = not ExS_Settings[variableAsString];
          
          GetUsableSets(true);
        end)
  button:SetResponse(MenuResponse.Refresh);
  return button;
end

----
--Filter Dropdown
----
local function TransmogrifierInitFilterButton()
	TransmogFrame.WardrobeCollection.TabContent.SetsFrame.FilterButton:SetupMenu(function(_dropdown, root)
		root:SetTag("MENU_TRANSMOG_SETS_FILTER");
    
    --Show/Hide Pve/Pvp
    AddSimpleCheckbox(root,TRANSMOG_SET_PVE, "transmogrifierFilterPvE")
    AddSimpleCheckbox(root,TRANSMOG_SET_PVP, "transmogrifierFilterPvP")
    
    --Show/Hide other class sets for player's armor weight
    button = AddSimpleCheckbox(root, app.GetLocalizedString("ShowOnlyMyClass"), "transmogrifierDisplayOnlyMyClass");
  
    --Show/Hide only raid sets
    button = AddSimpleCheckbox(root, app.GetLocalizedString("ShowOnlyRaidSets"), "transmogrifierShowOnlyRaidSets");
    
    --Show/Hide trading post sets
    button = AddSimpleCheckbox(root, app.GetLocalizedString("HideTPSets"), "transmogrifierHideTradingPost");
    
    --Show/Hide shop sets
    button = AddSimpleCheckbox(root, app.GetLocalizedString("HideOOGSets"), "transmogrifierHideShopsets");
    
    --Show/Hide partial sets
    button = AddSimpleCheckbox(root, app.GetLocalizedString("HidePartialSets"), "transmogrifierHidePartial");
    
    button = root:CreateButton(EXPANSION_FILTER_TEXT,
        nil
      )
      
    for i = ExpansionCount,1,-1 do
      local subButton = button:CreateCheckbox(_G["EXPANSION_NAME"..(i-1)], 
          function() return ExS_Settings.transmogrifierExpansionToggles[i] end,
          function()
              ExS_Settings.transmogrifierExpansionToggles[i] = not ExS_Settings.transmogrifierExpansionToggles[i];
              GetUsableSets(true);
            end
        )
      subButton:SetResponse(MenuResponse.Refresh);
    end
    
    --Enable all expansions
    local subButton = button:CreateButton(app.GetLocalizedString("EnableAll"),
        function() 
          for i = 1,ExpansionCount do
            ExS_Settings.transmogrifierExpansionToggles[i] = true;
          end
          GetUsableSets(true);
        end
      )
      subButton:SetResponse(MenuResponse.CloseAll);
      
    --Disable all expansions
    subButton = button:CreateButton(app.GetLocalizedString("DisableAll"),
        function() 
          for i = 1,ExpansionCount do
            ExS_Settings.transmogrifierExpansionToggles[i] = false;
          end
          GetUsableSets(true);
        end
      )
      subButton:SetResponse(MenuResponse.Refresh);
    
    root:CreateDivider();
    
    --Allow sets with less that 100% usable pieces
    button = root:CreateButton(app.GetLocalizedString("transmogrifierMinUsablePerc"),
        nil
      )
    button:SetTooltip(function(tooltip, elementDescription)
          GameTooltip_SetTitle(tooltip, MenuUtil.GetElementText(elementDescription));
          GameTooltip_AddNormalLine(tooltip, app.GetLocalizedString("transmogrifierMinUsablePercTT"));
          GameTooltip_AddDisabledLine(tooltip, app.GetLocalizedString("transmogrifierMinUsablePercTT2"));
      end)
      
    for i = 1,10 do
      subButton = button:CreateRadio(tostring(i*10).."%",
        function() return i == ExS_Settings.transmogrifierIncompleteFilter end,
        function() 
          ExS_Settings.transmogrifierIncompleteFilter = i;
          GetUsableSets(true);
        end
      )
      subButton:SetResponse(MenuResponse.CloseAll);
    end
    
    --Hide unusable slots in preview
    AddSimpleCheckbox(root, app.GetLocalizedString("transmogrifierHideNonusableSlots"), "transmogrifierHideNonUsableSlots")
    
    --Sort less than 100% usable sets last
    button = root:CreateCheckbox(app.GetLocalizedString("transmogrifierSortNotFullyUsableLast"),
          function() return ExS_Settings.transmogrifierSortNotFullyUsableLast end,
          function()
            ExS_Settings.transmogrifierSortNotFullyUsableLast = not ExS_Settings.transmogrifierSortNotFullyUsableLast;
            
            SortSets();
            TransmogFrame.WardrobeCollection.TabContent.SetsFrame:RefreshCollectionEntries();
          end)
    button:SetResponse(MenuResponse.Refresh);
      
    root:CreateDivider();
    
    --Hide/ignore Unused Slots
    button = root:CreateCheckbox(app.GetLocalizedString("xmogHideUnusedSlots"),
          function() return ExS_Settings.transmogrifierHideEmptySlots end,
          function()
            ExS_Settings.transmogrifierHideEmptySlots = not ExS_Settings.transmogrifierHideEmptySlots;
          end)
    button:SetResponse(MenuResponse.Refresh);
    button:SetTooltip(function(tooltip, elementDescription)
          GameTooltip_SetTitle(tooltip, MenuUtil.GetElementText(elementDescription));
          GameTooltip_AddNormalLine(tooltip, app.GetLocalizedString("xmogHideUnusedSlotsTT"));
          GameTooltip_AddDisabledLine(tooltip, app.GetLocalizedString("xmogHideUnusedSlotsTT2"));
      end)
    
    --Sort Holiday sets
    button = AddSimpleCheckbox(root, app.GetLocalizedString("SortHolidaysFirst"), "transmogrifierSortHolidaysFirst");
    button:SetTooltip(function(tooltip, elementDescription)
          GameTooltip_SetTitle(tooltip, MenuUtil.GetElementText(elementDescription));
          GameTooltip_AddNormalLine(tooltip, app.GetLocalizedString("SortHolidaysFirstTT"));
          GameTooltip_AddDisabledLine(tooltip, app.GetLocalizedString("SortHolidaysFirstTT2"));
      end)
    
    root:CreateDivider();
    root:CreateButton(CANCEL,function() return end);
	end);
  
	--TransmogFrame.WardrobeCollection.TabContent.SetsFrame.FilterButton:SetIsDefaultCallback(function()
	--	return C_TransmogSets.IsUsingDefaultSetsFilters();
	--end);
	--TransmogFrame.WardrobeCollection.TabContent.SetsFrame.FilterButton:SetDefaultCallback(function()
	--	return C_TransmogSets.SetDefaultSetsFilters();
	--end);
end

----
--
----
local filterInit = false;
local function TransmogrifierSetsOnShow(self)
  if not filterInit then
    TransmogrifierInitFilterButton();
    filterInit = true;
  end

	local hasAlternateForm, inAlternateForm = C_PlayerInfo.GetAlternateFormInfo();
	if hasAlternateForm then
		self:RegisterUnitEvent("UNIT_FORM_CHANGED", "player");
		self.inAlternateForm = inAlternateForm;
	end
	FrameUtil.RegisterFrameForEvents(self, self.DYNAMIC_EVENTS);
  
  TransmogrifierOpenedOnce = true;
  GetUsableSets();
	self:RefreshCollectionEntries();
end

----
-- Load the Transmog system. Then override stuff.
----
app.GetUsableSets = GetUsableSets;
--if not C_AddOns.IsAddOnLoaded("Blizzard_Transmog") then
--  C_AddOns.LoadAddOn("Blizzard_Transmog")
--end

local function InitTheBlizzStuff()
  TransmogSetModelMixin.OnMouseDown = OnLeftClickSet;
  TransmogSetModelMixin.OnMouseUp = OnRightClickSet;
  TransmogSetModelMixin.RefreshTooltip = RefreshTooltip;
  TransmogSetModelMixin.UpdateSet = UpdateSet;

  TransmogFrame.WardrobeCollection.TabContent.SetsFrame:SetScript("OnShow", TransmogrifierSetsOnShow)
  TransmogFrame.WardrobeCollection.TabContent.SetsFrame.SearchBox:HookScript("OnTextChanged", function(a, b)
      local text = TransmogFrame.WardrobeCollection.TabContent.SetsFrame.SearchBox:GetText();
      if text ~= searchText then
        if text == "" then
          searchText = nil;
        else
          searchText = string.lower(text)
        end
        GetUsableSets(true);
      end
    end)

  local TransmogrifierDataProvider = {}
  TransmogrifierDataProvider.SortSets = SortSets;
  TransmogrifierDataProvider.GetUsableSets = GetUsableSets;
  TransmogrifierDataProvider.ClearSets = function() return end
  TransmogrifierDataProvider.GetAvailableSets = function() return SetsForTransmogrify end
  TransmogrifierDataProvider.GetSetSourceData = GetSetSourceData;
  TransmogFrame.WardrobeCollection.TabContent.SetsFrame.setsDataProvider = TransmogrifierDataProvider;
end

local frame = CreateFrame("frame")
if C_AddOns.IsAddOnLoaded("Blizzard_Transmog") then
  InitTheBlizzStuff();
else
  frame:RegisterEvent("ADDON_LOADED");
  frame:SetScript("OnEvent", function(self,event,name)
      if name == "Blizzard_Transmog" then
        InitTheBlizzStuff();
        frame:UnregisterEvent("ADDON_LOADED");
      end
    end)
end