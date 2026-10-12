local app = select(2, ...);

local SetsFrame = {};
app.SetsFrame = SetsFrame;

--local currToc = select(4,GetBuildInfo());
local month = C_DateAndTime.GetCurrentCalendarTime().month;

local baseListEstSize = 360;

app.locale = GetLocale();

local ModelFrame;
local setStats = { numberSets = 0, numberCollected = 0 };
local maxGarbage = 4;

local currentRaceID = 0;
local ExpansionCount = GetClientDisplayExpansionLevel() + 1;

local BaseSets = {};
local BaseSetsData = {};
local BaseList = {};
local VariantSets = {};
local VariantSetsIDs = {};
local NotUsedSets = {};
--local SetsForTransmogrify = nil;
--local SetsForTransmogrifyIndex = nil;
--local PendingSetsForTransmogrify = {};
local BaseListLabels = {}

local factionNames = { playerFaction = "", opposingFaction = "", playerFactionEnlish };

local ClassName;
local ClassIndex = nil;
local AllClassMasks = {
[1] = true,
[2] = true,
[32] = true,
[35] = true,
[4] = true,
[64] = true,
[4096] = true,
[4164] = true,
[68] = true,
[8] = true,
[512] = true,
[1024] = true,
[2048] = true,
[3592] = true,
[11784] = true,
[16] = true,
[128] = true,
[256] = true,
[400] = true,
[0] = true,
[16383] = true,
[8191] = true,
[24575] = true,
}
app.ClassMaskMap = {
    [1] = {1, 2, 32, 35}, -- Plate Wearer
    [2] = {1, 2, 32, 35}, -- Plate Wearer
    [3] = {4, 64, 4096, 4164, 68},    -- Mail Wearer
    [4] = {8, 512, 1024, 2048, 3592, 11784}, -- Leather Wearer
    [5] = {16, 128, 256, 400}, -- Cloth Wearer
    [6] = {1, 2, 32, 35}, -- Plate Wearer
    [7] = {4, 64, 4096, 4164, 68},    -- Mail Wearer
    [8] = {16, 128, 256, 400}, -- Cloth Wearer
    [9] = {16, 128, 256, 400}, -- Cloth Wearer
    [10] = {8, 512, 1024, 2048, 3592, 11784}, -- Leather Wearer
    [11] = {8, 512, 1024, 2048, 3592, 11784}, -- Leather Wearer
    [12] = {8, 512, 1024, 2048, 3592, 11784}, -- Leather Wearer
    [13] = {4, 64, 4096, 4164, 68},    -- Mail Wearer
}
local ClassNameMask = {
    -- don't know why I added the armor weights.
    [0] = app.GetLocalizedString("Cosmetic"),
    [400] =     app.GetLocalizedString("Cloth"),
    [35] =      app.GetLocalizedString("Plate"),
    [68] =       app.GetLocalizedString("Mail"),
    [4164] =     app.GetLocalizedString("Mail"),
    [11784] = app.GetLocalizedString("Leather"),
    [3592] =  app.GetLocalizedString("Leather"),
--classes filled in by loop below
--    [1] = "Warrior",
--    [2] = "Paladin",
--    [4] = "Hunter",
--    [8] = "Rogue",
--    [16] = "Priest",
--    [32] = "Death Knight",
--    [64] = "Shaman",
--    [128] = "Mage",
--    [256] = "Warlock",
--    [512]  = "Monk",
--    [1024] = "Druid",
--    [2048] = "Demon Hunter",
--    [4096] = "Evoker",
}
app.ClassNameMask = ClassNameMask;
local ClassNameLookupMask = {
    [1] = "WARRIOR",
    [2] = "PALADIN",
    [4] = "HUNTER",
    [8] = "ROGUE",
    [16] = "PRIEST",
    [32] = "DEATHKNIGHT",
    [64] = "SHAMAN",
    [128] = "MAGE",
    [256] = "WARLOCK",
    [512] = "MONK",
    [1024] = "DRUID",
    [2048] = "DEMONHUNTER",
    [4096] = "EVOKER",
}
--local ClassMaskToIndex = {
--    [1] = 1,
--    [2] = 2,
--    [4] = 3,
--    [8] = 4,
--    [16] = 5,
--    [32] = 6,
--    [64] = 7,
--    [128] = 8,
--    [256] = 9,
--    [512] = 10,
--    [1024] = 11,
--    [2048] = 12,
--    [4096] = 13,
--}

--local LClassList = LocalizedClassList()
--for a,b in pairs(ClassNameLookupMask) do
--  ClassNameMask[a] = LClassList[b];
--  ClassIndexToLocalizedName[ClassMaskToIndex[a]] = LClassList[b]
--end
--LClassList = nil;

  
local EngClassToNameMask = {
  ["Warrior"] =      1,
  ["Paladin"] =      2,
  ["Hunter"] =       4,
  ["Rogue"] =        8,
  ["Priest"] =       16,
  ["Death Knight"] = 32,
  ["Shaman"] =       64,
  ["Mage"] =         128,
  ["Warlock"] =      256,
  ["Monk"] =         512,
  ["Druid"] =        1024,
  ["Demon Hunter"] = 2048,
  ["Evoker"] =       4096,
}
local ClassToMask = {
    [1] = 1,
    [2] = 2,
    [3] = 4,
    [4] = 8,
    [5] = 16,
    [6] = 32,
    [7] = 64,
    [8] = 128,
    [9] = 256,
    [10] = 512,
    [11] = 1024,
    [12] = 2048,
    [13] = 4096,
}
--local ClassIndexToLocalizedName = {}
for i=1,GetNumClasses() do
  --ClassIndexToLocalizedName[i] = GetClassInfo(i);
  ClassNameMask[ClassToMask[i]] = GetClassInfo(i);
end
local ClassArmorType = {
    [1]  = 4, --[1]  = 1, --[1] =    
    [2]  = 4, --[2]  = 1, --[2] =    
    [3]  = 3, --[3]  = 2, --[4] =    
    [4]  = 2, --[4]  = 3, --[8] =    
    [5]  = 1, --[5]  = 4, --[16] =   
    [6]  = 4, --[6]  = 1, --[32] =   
    [7]  = 3, --[7]  = 2, --[64] =   
    [8]  = 1, --[8]  = 4, --[128] =  
    [9]  = 1, --[9]  = 4, --[256] =  
    [10] = 2, --[10] = 3, --[512] =  
    [11] = 2, --[11] = 3, --[1024] = 
    [12] = 2, --[12] = 3, --[2048] = 
    [13] = 3,
}
local ClassArmorMask = {
    [1]  = {1, 35},
    [2]  = {2, 35},
    [3]  = {4, 4164, 68},
    [4]  = {8, 3592, 11784},
    [5]  = {16, 400},
    [6]  = {32, 35},
    [7]  = {64, 4164, 68},
    [8]  = {128, 400},
    [9]  = {256, 400},
    [10] = {512, 3592, 11784},
    [11] = {1024, 3592, 11784},
    [12] = {2048, 3592, 11784},
    [13] = {4096, 4164, 68},
}
app.ClassArmorMask = ClassArmorMask
local pvpDescriptions = {
    [app.GetLocalizedString("Honor")] = 1,
    [app.GetLocalizedString("Gladiator")] = 2,
    [app.GetLocalizedString("Elite")] = 3,
    [app.GetLocalizedString("Warfront")] = 1,
    [app.GetLocalizedString("Aspirant")] = 1,
    [app.GetLocalizedString("Combatant")] = 1,
    [app.GetLocalizedString("Combatant I")] = 1,
}
app.pvpDescriptions = pvpDescriptions
app.heritageSets = {
    [1522] = 28, --Highmountain
    [1523] = 27, --Nightborne
    [1524] = 29, --Void Elves
    [1525] = 30, --Lightforged Draenei
    [1679] = 34, --Dark Iron Dwarves
    [1680] = 36, --Warsong (Mag'har)
    [1681] = 36, --BlackRock (Mag'har)
    [1682] = 36, --Frostwolves (Mag'har)
    [1741] = 32, --Kul Tirans
    [1742] = 31, --Zandalari
    [1803] = 3, --Dwarves
    [1804] = 10, --Blood Elves
    [1828] = 7, --Gnome
    [1829] = 6, --Tauren
    [1976] = 22, --Worgen
    [1977] = 9, --Goblin
    [1980] = 37, --Mechagnome
    [1981] = 35, --Vulpera
    [3121] = 4, -- Night Elf
    [3130] = 4, -- Night Elf
    [3086] = 5, -- Forsaken
    [2831] = 1, -- Human
    [2832] = 1, -- Human
    [2830] = 1, -- Human
    [2833] = 2, -- Orc
    [2834] = 2, -- Orc
    [2835] = 2, -- Orc
    [3515] = 8, -- Troll
    [3350] = 8, -- Troll
    [3346] = 11, -- Draenei
    [3347] = 11, -- Draenei
    [3700] = {[84]=true,[85]=true}, -- Earthen
    [3701] = {[84]=true,[85]=true}, -- Earthen
    [3702] = {[84]=true,[85]=true}, -- Earthen
    [4331] = 30, --Lightforged Draenei
    [4463] = 30, --Lightforged Draenei
    [4462] = 30, --Lightforged Draenei
    [4464] = 27, --Nightborne
    [5368] = {[25]=true,[26]=true},--Pandaren, neutral
    [5367] = {[25]=true,[26]=true},--Pandaren, horde
    [5366] = {[25]=true,[26]=true},--Pandaren, alliance
    [5381] = {[86]=true,[91]=true},--Haranir, Har'alnor
    [5382] = {[86]=true,[91]=true},--Haranir, Shul'ka
}
app.racialSets = {
    [5336] = {[86]=true,[91]=true},--Haranir, starting armor
}

local ScrollFrameUpdate;
local ExS_ScrollFrame = nil;
local ExS_ButtonCount = 12;
local ArmorTypeRadioIsChecked = { false, false, false, false };
local CurrArmorType = 1;

local VARIANT_SET_BUTTON_HEIGHT = 20;
local SET_PROGRESS_BAR_MAX_WIDTH = 200;
local LINK_PIPE = "\124";

app.colors = {    TRANSMOG_PINK = "cffff80ff",
                  PINK_BAR_COLOR = CreateColor(.8, 0.4, 0.8),
                  SYSTEM_YELLOW = "cffFFFC01",
                  GREEN_FONT_COLOR = CreateColor(0.251, 0.753, 0.251),
                  GREEN_FONT_COLOR_CODE = "|cff40c040",
                  GREEN_LIST_COLOR = CreateColor(0.149, 0.580, 0.149),
                  RED_FONT_COLOR = CreateColor(0.8, 0.2, 0.08),--Horde Red
                  YELLOW_FONT_COLOR = CreateColor(0.69, 0.62, 0.23),
                  BLUE_FONT_COLOR = CreateColor(0.34, 0.47, 0.84),--Alliance Blue
                  BLUE_BAR_COLOR = CreateColor(0.27, 0.39, 0.75),
                  GRAY_BAR_COLOR = CreateColor(0.2, 0.2, 0.2),
                  RARE = CreateColor(0,.4392,.8667),
                  UNCOMMON = CreateColor(0.1176,1,0),
                  EPIC = CreateColor(.6392,.2078,.9333),
                EXP = {
                  [0] = CreateColorFromHexString("FFF3DC0B"),--Classic
                  [1] = CreateColorFromHexString("FF5a783a"),--TBC
                  [2] = CreateColorFromHexString("FF3ea9c1"),--WotLK
                  [3] = CreateColorFromHexString("FF93330B"),--Cata
                  [4] = CreateColorFromHexString("FF2C8C70"),--MOP
                  [5] = CreateColorFromHexString("FFa9340a"),--WOD
                  [6] = CreateColorFromHexString("FF087B0A"),--LEGION
                  [7] = CreateColorFromHexString("FF0f60bd"),--BFA
                  [8] = CreateColorFromHexString("FF466686"),--SL
                  [9] = CreateColorFromHexString("FFe1aa6b"),--DF
                  [10] = CreateColorFromHexString("FFf36839"),--TWW
                  [11] = CreateColorFromHexString("FF704FF2"),--Midnight
                },
                PERC = {
                  [1]  = CreateColor(.8,.2,.08),
                  [2]  = CreateColor(.75,.26,.10),
                  [3]  = CreateColor(.69,.31,.11),
                  [4]  = CreateColor(.64,.37,.13),
                  [5]  = CreateColor(.58,.42,.15),
                  [6]  = CreateColor(.53,.48,.17),
                  [7]  = CreateColor(.47,.53,.18),
                  [8]  = CreateColor(.42,.59,.20),
                  [9]  = CreateColor(.36,.64,.22),
                  [10] = CreateColor(.31,.70,.23),
                },
              }

app.expandedID = 1000000;

local ExpandedCallbacks = {};
app.ExpandedCallbacks = ExpandedCallbacks;
app.altAppearancesDB = {};
app.altLabelDB = {};
app.altLabelAppendDB = {};
app.altNoteDB = {};
app.altPatchID = {};
app.addedAppearance = {};
app.replaceAppearance = {}
app.GetExpacWepSetNameBySetID = {};
app.GetExpacArmorSetNameBySetID = {};
app.GetExpacArmorSetSourcesBySetID = {};
app.GetExpacWepSetSourcesBySetID = {};
app.isRaidSet = {};
app.neverObtainDB = {};
app.GenerateSetInfo = {};
app.holidayDB = {};

-----------------------------------------------------------------------------------------------------------
  --Debug--
-----------------------------------------------------------------------------------------------------------
local function SilentError(...)
  if not app.devMode then return end

  local arg = {...};
  local dstack = debugstack(2);
  local line = strmatch(dstack,":(%d+):")
  local _,func = strmatch(strsub(dstack,1,string.find(dstack,"\n")),"(%a+)'");
  local str = "Extended Transmog Sets Warning:"..line;
  if func then 
    str = str.." in function "..func;
  end
  str = str.."\n";
  for i=1,#arg do
    if type(arg[i]) == "table" then
      str = str.."table";
    else
      str = str..(arg[i] or "nil");
    end
  end
  --HandleLuaWarning(1, str)
  ScriptErrorsFrame:Warn(str)
end

-----------------------------------------------------------------------------------------------------------
  --Outfit Linking--
-----------------------------------------------------------------------------------------------------------

local hiddenVisuals = {
  [1] = 77344,--head
  [3] = 77343,--shoulderL
  [4] = 83202,--Shirt
  [5] = 104602,--Chest
  [6] = 84223,--Belt
  [7] = 198608,--Pants
  [8] = 104603,--boots
  [9] = 104604,--Wrist
  [10] = 94331,--Glove
  [16] = 77345,--Back
  [19] = 83203,--Tabard
}

--    [1] = {77344,134110},helm
--    [2] = {0},--0,
--    [3] = {77343,134112},shoulder
--    [4] = {83202,142503},shirt
--    [5] = {104602,168659},chest
--    [6] = {84223,143539},waist
--    [7] = {0},--0,pants
--    [8] = {104603,168664},shoes
--    [9] = {104604,168665},wrist
--    [10] = {94331,158329},gloves
--    [11] = {0},--0,
--    [12] = {0},--0,
--    [13] = {0},--0,
--    [14] = {0},--0,
--    [15] = {77345,134111},
--    [16] = {0},--0,--back
--    [17] = {0},--0,
--    [18] = {0},--0,
--    [19] = {83203,142504},
--Function for creating a link in chat for sharing a set as an outfit.
local function LinkSetInChat(setID)
  local itemTransmogInfoList = {}--TransmogUtil.GetEmptyItemTransmogInfoList();

  for i=1,19 do
    itemTransmogInfoList[i] = {}
    itemTransmogInfoList[i].secondaryAppearanceID = 0;
    itemTransmogInfoList[i].appearanceID = hiddenVisuals[i] or 0;
    itemTransmogInfoList[i].illusionID = 0;
  end
  
  local sortedSources = SetsFrame.GetSortedSetSources(setID);
  
  for i=1,#sortedSources do
  
    local invType = sortedSources[i].invType -1;
    
    if (invType == 20) then invType = 5; end
    if (invType == 14) or (invType == 15) or (invType == 17) or (invType == 21) or (invType == 22) then invType = 13; end

    itemTransmogInfoList[invType].appearanceID = sortedSources[i].sourceID;
  end

  local hyperlink = C_TransmogCollection.GetCustomSetHyperlinkFromItemTransmogInfoList(itemTransmogInfoList);
  if not ChatEdit_InsertLink(hyperlink) then
    ChatFrame_OpenChat(hyperlink);
  end
  --for a,b in pairs(C_TransmogCollection.GetItemTransmogInfoListFromCustomSetHyperlink(hyperlink)) do print(a,"  ",b.appearanceID) end
end

--Function to create a personal toast to the player if they completed a set.
local function LinkCompletedSetInChat(setID)
  local set = SetsFrame.GetSetByID(setID);
  local setLink = LINK_PIPE..app.colors.TRANSMOG_PINK..LINK_PIPE.."Htransmogset:"..setID..LINK_PIPE.."h["..set.name.."]"..LINK_PIPE.."h"..LINK_PIPE.."r";
  print(LINK_PIPE..app.colors.SYSTEM_YELLOW..app.GetLocalizedString("SetCompleteMsg")..setLink.."."..LINK_PIPE.."r");
end

--Function to create a personal toast to the player if they completed a set.
local function LinkCompletedSetInChatBySetInfo(setID, name, label, armorWeight)
  local armorName = app.GetColoredClassNameString(armorWeight);
  if armorName ~= "" then
    armorName = " ("..armorName..")";
  end
  if label == nil then label = "" else label = label.." => " end
  local setLink = LINK_PIPE..app.colors.TRANSMOG_PINK..LINK_PIPE.."Htransmogset:"..setID..LINK_PIPE.."h["..label..name..armorName.."]"..LINK_PIPE.."h"..LINK_PIPE.."r";
  print(LINK_PIPE..app.colors.SYSTEM_YELLOW..app.GetLocalizedString("SetCompleteMsg")..setLink.."."..LINK_PIPE.."r");
end

-----------------------------------------------------------------------------------------------------------
  --Gettors--
-----------------------------------------------------------------------------------------------------------
--Gets favorite state from savedvariables
local function IsFavorite(setID)
  return ExS_Favorites[setID];
end

--Get the set data by its ID.
local function GetSetByID(SetID)
  if (BaseSets[SetID] ~= nil) then
    return BaseSets[SetID];
  end
  
  if (VariantSetsIDs[SetID] ~= nil) then
    local baseSet = VariantSetsIDs[SetID];
    
    for i=1,#VariantSets[baseSet] do
      if VariantSets[baseSet][i].setID == SetID then
        return VariantSets[baseSet][i];
      end
    end
  end
  
  if (NotUsedSets[SetID] ~= nil) then
    return NotUsedSets[SetID];
  end
  
  if SetID >= app.expandedID then
    app.GenerateSetInfoFromSetID(SetID);
    return GetSetByID(SetID);
  end
  
	return nil;
end

function GetAlternateBaseSourceID(set, sourceID)
  if type(set) == "number" then set = GetSetByID(set) end
  if not set.altSources then return nil; end
  if set.altSources[sourceID] then
    return sourceID;
  else
    for a,b in pairs(set.altSources) do
      for i=1,#b do
        if b[i] == sourceID then
          return a;
        end
      end
    end
  end
end

local function SwapToNextSourceCombo(set)
  local altSourceBaseIDs = {}
  for a,b in pairs(set.altSources) do
    tinsert(altSourceBaseIDs, a);
  end
  local i = 1;
  while true do
    if set.altSourceNumbers[altSourceBaseIDs[i]] == #set.altSources[altSourceBaseIDs[i]] then
      local baseSourceID = altSourceBaseIDs[i];
      local num = set.altSourceNumbers[altSourceBaseIDs[i]];
      set.sources[set.altSources[baseSourceID][num]] = nil;
      set.sources[set.altSources[baseSourceID][1]] = C_TransmogCollection.GetSourceInfo(set.altSources[baseSourceID][1]).isCollected;
      
      set.altSourceNumbers[altSourceBaseIDs[i]] = 1;
      if i ~= #altSourceBaseIDs then
        i = i + 1;
      else
        set.altNumber = 1;
        break;
      end
    else
      set.altNumber = set.altNumber + 1;
      local baseSourceID = altSourceBaseIDs[i];
      local num = set.altSourceNumbers[altSourceBaseIDs[i]];
      set.sources[set.altSources[baseSourceID][num]] = nil;
      set.sources[set.altSources[baseSourceID][num + 1]] = C_TransmogCollection.GetSourceInfo(set.altSources[baseSourceID][num + 1]).isCollected;
      
      set.altSourceNumbers[altSourceBaseIDs[i]] = set.altSourceNumbers[altSourceBaseIDs[i]] + 1;
      break;
    end
  end
  
end

local function HasAlternateSources(setID, sourceID)
  return GetAlternateBaseSourceID(GetSetByID(setID), sourceID) ~= nil;
end

local function GetAltSourceList(setID, sourceID)
  local set = GetSetByID(setID);
  if set and set.altSources then
    local baseSourceID = GetAlternateBaseSourceID(set, sourceID);
    return set.altSources[baseSourceID];
  end
end

local function GetAlternateSourceID(set, sourceID)
  if set and set.altSources ~= nil then
    local baseSourceID = GetAlternateBaseSourceID(set, sourceID);
    if baseSourceID then
      local oldSourceID = set.altSources[baseSourceID][set.altSourceNumbers[baseSourceID]]
      if set.altSourceNumbers[baseSourceID] == #set.altSources[baseSourceID] then
        set.altSourceNumbers[baseSourceID] = 1;
      else
        set.altSourceNumbers[baseSourceID] = set.altSourceNumbers[baseSourceID] + 1;
      end
    
      return oldSourceID, set.altSources[baseSourceID][set.altSourceNumbers[baseSourceID]];
    end
  end
  return nil;
end

local function SwapAlternateSourceID(setID, sourceID, givenSet)
  local set;
  if givenSet then
    set = givenSet;
  else
    set = GetSetByID(setID);
  end
  if set.altSources ~= nil then
    local oldSourceID, newSourceID = GetAlternateSourceID(set, sourceID);
    if oldSourceID then
      set.sources[oldSourceID] = nil;
      set.sources[newSourceID] = C_TransmogCollection.GetSourceInfo(newSourceID).isCollected;
      if not C_Transmog.IsAtTransmogNPC() then WardrobeCollectionFrame.SetsCollectionFrame:DisplaySet(nil, setID, true); end
    end
  end
end

local function SetAlternateSourceByIndex(setID, baseSourceID, currSourceID, index)
--print("setID: ",setID,"  baseSID: ",baseSourceID,"  currSID: ",currSourceID,"  index: ",index);
  local set = GetSetByID(setID);
  if currSourceID ~= set.altSources[baseSourceID][index] then
    set.sources[currSourceID] = nil;
    set.sources[set.altSources[baseSourceID][index]] = C_TransmogCollection.GetSourceInfo(set.altSources[baseSourceID][index]).isCollected;
    if not C_Transmog.IsAtTransmogNPC() then WardrobeCollectionFrame.SetsCollectionFrame:DisplaySet(nil, setID, true); end
  end
end

--Get the ID of this set's Base Set.
local function GetBaseSetID(SetID)
  if (NotUsedSets[SetID] ~= nil) then
    return SetID;
  end
  
  if (BaseSets[SetID] ~= nil) then
    return SetID;
  end
  
  --else get from the var set
  if VariantSetsIDs[SetID] ~= nil then
    return VariantSetsIDs[SetID];
  end
  
  return SetID;
  ----else, get the variable set and return its baseSetID
  --local varSet = VariantSets[VariantSetsIDs[SetID]];
  --
  ----If filters are set that would hide the set, then it won't be found.
  --if varSet then
  --  return varSet.baseSetID;
  --else
  --  return nil;
  --end
end

--Returns a string with the name of the class colored with its class color.
local function GetColoredClassNameString(classMask, useArmorWeightNames)
  if type(classMask) == "string" then
    classMask = EngClassToNameMask[classMask];
    if classMask == nil then return "" end
  end
  
  if ClassNameLookupMask[classMask] == nil then
    if ClassNameMask[classMask] ~= nil and useArmorWeightNames then
      return ClassNameMask[classMask];
    else
      return ""
    end
  end
  local classColorRet = C_ClassColor.GetClassColor(ClassNameLookupMask[classMask]);
  return classColorRet:WrapTextInColorCode(ClassNameMask[classMask]);
end
app.GetColoredClassNameString = GetColoredClassNameString;

--Returns a string colored based on the required faction.
local function GetFactionColoredString(stringToColor, faction)
  if faction == "Horde" or faction == app.GetLocalizedString("Horde") then
    return "|A:worldquest-icon-horde:12:12:0:-1|a |cFFB02626"..stringToColor.."|r"; --8C1616
  else
    return "|A:worldquest-icon-alliance:12:12:0:-1|a |cFF0E50D0"..stringToColor.."|r"; --2150AA
  end
end
app.GetFactionColoredString = GetFactionColoredString;

--Returns a string that is a colorized version of the given string.
--If it fails to color, it will return the given string.
local function ColorStringByClass(toColor,classMask)
  if type(classMask) == "string" then
    for a,b in pairs(ClassNameMask) do
      if b == classMask then
        classMask = a;
        break;
      end
    end
    if type(classMask) == "string" then return toColor; end
  end
  
  if ClassNameLookupMask[classMask] == nil then return toColor; end
  local classColorRet = C_ClassColor.GetClassColor(ClassNameLookupMask[classMask]);
  return classColorRet:WrapTextInColorCode(toColor);
end
app.ColorStringByClass = ColorStringByClass;

--Returns a string that is a colorized version of the given string.
--Inputs: String, Red value, Green value, Blue value
local function ColorString(toColor,r,g,b)
  if r <= 1 and r > 0 then r=r*256; g=g*256; b=b*256; end
  local color = string.format("%02X%02X%02X",r,g,b);
  return "|cFF"..color..toColor.."|r";
end
app.ColorString = ColorString;

local function GetPlayerClassArmorType()
  return ClassArmorType[select(3,UnitClass('player'))];
end

--Check if the Set has new sources
local function SetHasNewSources(setID, givenSources)
  if setID and setID >= app.expandedID then
    local sources = givenSources or app.GetSetSources(setID);
    for sourceID,_ in pairs(sources) do
      local visID = app.AppID(sourceID, setID, true)--C_TransmogCollection.GetSourceInfo(sourceID).visualID;
      for i=1,#SetsFrame.NewVisualIDs do
        if visID == SetsFrame.NewVisualIDs[i] then
          return true;
        end
      end
    end
    return false;
  elseif setID then
    return C_TransmogSets.SetHasNewSources(setID);
  end
end

--Find if Base Set is New
local function IsBaseSetNew(baseSetID)
	local baseSetData = SetsFrame.GetBaseSetData(baseSetID);
	if ( not baseSetData.newStatus ) then
		local newStatus = SetHasNewSources(baseSetID);--C_TransmogSets.SetHasNewSources(baseSetID);
		if ( not newStatus ) then
			-- check variants
			local variantSets = SetsFrame.GetVariantSets(baseSetID);
			for i, variantSet in ipairs(variantSets) do
				if(variantSet.setID ~= nil) then
					if ( SetHasNewSources(variantSet.setID) ) then
						newStatus = true;
						break;
					end
				end
			end
		end
		baseSetData.newStatus = newStatus;
	end
	return baseSetData.newStatus;
end

--Reset the new status on the base set.
local function ResetBaseSetNewStatus(baseSetID)
	local baseSetData = SetsFrame.GetBaseSetData(baseSetID);
  local isNew = false;
  
  if SetHasNewSources(baseSetID) then
    isNew = true;
  else
    local varSets = SetsFrame.GetVariantSets(baseSetID);
    for i = 1, #varSets do
      if SetHasNewSources(varSets[i].setID) then
        isNew = true;
        break;
      end
    end
  end
	
	baseSetData.newStatus = isNew;
  return isNew;
end

--Returns if the set is complete.
--Used for determining if a new source should create a set link for the custom sets.
local function IsSetCompleted(setID, givenSet)  
  local sources = app.GetSetSources(setID, givenSet);
  for source,collected in pairs(sources) do
    if not collected then
      return false;
    end
  end
  return true;
end

----
--
----
local function SourceTest(sourceID) 
  local appInfo = C_TransmogCollection.GetAppearanceInfoBySource(sourceID);
  if appInfo and appInfo.appearanceIsUsable and appInfo.isAnySourceValidForPlayer then
    return true;
  end
  return false, appInfo and appInfo.isAnySourceValidForPlayer or nil;
end

--[[
--Returns if the set is complete and usable.
local function IsSetCompletedAndUsable(setID, givenSet)
  local sources = app.GetSetSources(setID, givenSet);
  local set = givenSet;
  if not givenSet then set = SetsForTransmogrify[SetsForTransmogrifyIndex[setID] ] end
  --local sourcesToRemove = {};
  --local sourcesToAdd = {};
  if not set.altSources and app.altAppearancesDB[set.expansionID+1] then
    for i=1,#app.altAppearancesDB[set.expansionID+1] do
      if app.altAppearancesDB[set.expansionID+1][i][1] == setID then
        set.altNumber = 1;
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
  end
  
  
  for sourceID,collected in pairs(sources) do
    local usableSource = false;
    if not set.altSources or not set.altSources[sourceID] then
      --local sourceInfo = C_TransmogCollection.GetSourceInfo(sourceID);
      if TransmogrifySourceTest(sourceID) then
        usableSource = true;
      end
    else
      for i=#set.altSources[sourceID],1,-1 do
        --local sourceInfo = C_TransmogCollection.GetSourceInfo(set.altSources[sourceID][i]);
        if TransmogrifySourceTest(set.altSources[sourceID][i]) then
          usableSource = true;
        else
          table.remove(set.altSources[sourceID], i);
        end
      end
      
      if #set.altSources[sourceID] == 0 then 
        set.altSources[sourceID] = nil;
      elseif #set.altSources[sourceID] < set.altSourceNumbers[sourceID] then
        set.altSourceNumbers[sourceID] = #set.altSources[sourceID];
      end
    end
    
    ---- test alt appearances for expanded sets
    --if set.altSources and set.altSources[sourceID] then
    --  sourceInfo = C_TransmogCollection.GetSourceInfo(set.altSources[sourceID]);
    --  if sourceInfo and TransmogrifySourceTest(sourceInfo) then
    --    if not usableSource then
    --      usableSource = true;
    --      --sources[sourceID] = nil
    --      --sources[ExpandedAltAppearances[setID][2] ] = true;
    --      table.insert(sourcesToRemove, sourceID);
    --      table.insert(sourcesToAdd, set.altSources[sourceID]);
    --    end
    --  else
    --    set.altSources[set.altSources[sourceID] ] = nil;
    --    set.altSources[sourceID] = nil;
    --    
    --    local i = 0;
    --    for a,b in pairs(set.altSources) do i = i + 1; end
    --    if i == 0 then set.altSources = nil end
    --  end
    --end
    ---- testing alt appearances for built-in setSet
    --if ExpandedAltAppearances[setID] and ExpandedAltAppearances[setID][1] == sourceID then
    --  sourceInfo = C_TransmogCollection.GetSourceInfo(ExpandedAltAppearances[setID][2]);
    --  if sourceInfo and TransmogrifySourceTest(sourceInfo) then
    --    if not usableSource then
    --      usableSource = true;
    --      --sources[sourceID] = nil
    --      --sources[ExpandedAltAppearances[setID][2] ] = true;
    --      table.insert(sourcesToRemove, sourceID);
    --      table.insert(sourcesToAdd, ExpandedAltAppearances[setID][2]);
    --    else
    --      if givenSet.altSources == nil then givenSet.altSources = {} end
    --      givenSet.altSources[sourceID] = ExpandedAltAppearances[setID][2];
    --      givenSet.altSources[ExpandedAltAppearances[setID][2] ] = sourceID;
    --      givenSet.altNumber = 1;
    --    end
    --  end
    --end
    
    if not usableSource then
      return false;
    end
  end
  
  --for i=1,#sourcesToRemove do
  --  sources[sourcesToRemove[i] ]=nil;
  --end
  --for i=1,#sourcesToAdd do
  --  sources[sourcesToAdd[i] ]=true;
  --end
  return true;
end
]]
--Check to see if this is giving a new source for an already obtained appearance.
local function IsNewSourceOnlyObtainedSource(sourceID)
  local appearanceID = app.AppID(sourceID)
  
  if appearanceID then
    local appSources = C_TransmogCollection.GetAllAppearanceSources(appearanceID);
    
    for _,sourceID2 in pairs(appSources) do
      if sourceID2 ~= sourceID then
        local sourceInfos = C_TransmogCollection.GetSourceInfo(sourceID2);
        if sourceInfos ~= nil then
          if sourceInfos.isCollected then
            return false;
          end
        end
      end
    end
  end
  return true;
end

--Get the default set to be displayed when a set is opened.
local function GetDefaultSetIDForBaseSet(setID)
  local baseSetID = setID;
  if type(baseSetID) ~= "number" then
    baseSetID = baseSetID.selectedSetID;
  end
  baseSetID = GetBaseSetID(baseSetID);
  
	if ( IsBaseSetNew(baseSetID) ) then
		if ( SetHasNewSources(baseSetID) ) then
			return baseSetID;
		else
			local variantSets = SetsFrame.GetVariantSets(baseSetID);
			for i, variantSet in ipairs(variantSets) do
				if ( SetHasNewSources(variantSet.setID) ) then
					return variantSet.setID;
				end
			end
		end
	end

	local baseSet = BaseSets[baseSetID];
	if ( baseSet and baseSet.favoriteSetID ) then
		return baseSet.favoriteSetID;
	end
	-- pick the one with most collected
  -- In ties the higher difficulty wins ties, unless the tie is across classes
  -- In which case the first class wins (which puts the player's current class in favor)
	local highestCount = 0;
	local highestCountSetID = baseSetID;
  local highestCountClassMask = 0;
  local highestPatchID = 0;
	local variantSets = SetsFrame.GetVariantSets(baseSetID, true);
	for i = 1, #variantSets do
		local variantSetID = variantSets[i].setID
		local numCollected = SetsFrame.GetSetSourceCounts(variantSetID);
    if ExS_Settings.openPreferMostRecent then
      if variantSets[i].patchID > highestPatchID or (variantSets[i].patchID == highestPatchID and (numCollected > highestCount or (highestCountClassMask ~= ClassToMask[ClassIndex] and variantSets[i].classMask == ClassToMask[ClassIndex]))) then
        highestCount = numCollected;
        highestCountSetID = variantSetID;
        highestCountClassMask = variantSets[i].classMask;
        highestPatchID = variantSets[i].patchID;       
      end
    else
      if (numCollected > highestCount) or (numCollected == highestCount and ((variantSets[i].classMask == ClassToMask[ClassIndex] and variantSets[i].patchID <= highestPatchID) or (variantSets[i].patchID > highestPatchID))) then
        highestCount = numCollected;
        highestCountSetID = variantSetID;
        highestCountClassMask = variantSets[i].classMask;
        highestPatchID = variantSets[i].patchID;
      end
    end
	end
	return highestCountSetID;
end

local classOrder = {
  [0] = -5,
  [35] = -4,
  [68] = -3,
  [3592] = -2,
  [400] = -1,

  [1] = 3,--"WARRIOR",
  [2] = 2,--"PALADIN",
  [4] = 5,--"HUNTER",
  [8] = 10,--"ROGUE",
  [16] = 12,--"PRIEST",
  [32] = 1,--"DEATHKNIGHT",
  [64] = 6,--"SHAMAN",
  [128] = 11,--"MAGE",
  [256] = 13,--"WARLOCK",
  [512] = 9,--"MONK",
  [1024] = 8,--"DRUID",
  [2048] = 7,--"DEMONHUNTER",
  [4096] = 4,--"EVOKER",
};
--Gets the Variant Sets for the specified baseSetID.
--Gets them from the VarSets map.
local function GetVariantSets(setID, sort)
  local variantSetsAll = VariantSets[VariantSetsIDs[setID]];
  if not variantSetsAll then
    variantSetsAll = {NotUsedSets[setID]};
  end
  local anyHidden = false;
  
  local variantSets = {};
  for i=1,#variantSetsAll do
    if ExS_HiddenSets[CurrArmorType][variantSetsAll[i].setID] then
      if ExS_Settings.showHiddenSets then
        tinsert(variantSets,variantSetsAll[i]);
      end
      anyHidden = true;
    else
      tinsert(variantSets,variantSetsAll[i]);
    end
  end
  
  if sort == true then
    local comparison = function (set1, set2)
      if ( set1.requiredFaction ~= set2.requiredFaction) then
        if (set1.requiredFaction == factionNames.playerFaction or set1.requiredFaction == factionNames.playerFactionEnglish) then
          return true;
        elseif (set2.requiredFaction == factionNames.playerFaction or set2.requiredFaction == factionNames.playerFactionEnglish) then
          return false;
        elseif (set1.requiredFaction == nil) then
          return true;
        else
          return false;
        end
      end
      if set1.classMask ~= set2.classMask then
        if ClassNameLookupMask[set1.classMask] == nil and ClassNameLookupMask[set2.classMask] ~= nil then return true;  end
        if ClassNameLookupMask[set2.classMask] == nil and ClassNameLookupMask[set1.classMask] ~= nil then return false; end
        if set1.classMask == ClassToMask[ClassIndex] then return true; end
        if set2.classMask == ClassToMask[ClassIndex] then return false; end

        local set1order = classOrder[set1.classMask]; if set1order == nil then set1order = 100; end
        local set2order = classOrder[set2.classMask]; if set2order == nil then set2order = 100; end
        return set1order < set2order;
      end
      
      if set1.pvp and set2.pvp and set1.pvp ~= set2.pvp then
        return set1.pvp < set2.pvp;
      end
      --if BaseSetsPvPFlag[set1.setID] and BaseSetsPvPFlag[set2.setID] and BaseSetsPvPFlag[set1.setID] ~= BaseSetsPvPFlag[set2.setID] then
      --  return BaseSetsPvPFlag[set1.setID] < BaseSetsPvPFlag[set2.setID];
      --end
      return set1.uiOrder < set2.uiOrder;
    end
    table.sort(variantSets, comparison);
  end
  
  return variantSets, anyHidden;
end

--Get the data for the items in the set.
local function GetSetSourceData(setID, sources, quick, forceUpdate)
	if ( not SetsFrame.sourceData ) then
		SetsFrame.sourceData = { };
	end
  
	--local sourceData = SetsFrame.sourceData[setID];
	if ( forceUpdate or not SetsFrame.sourceData[setID] or SetsFrame.sourceData[setID].numTotal == 0 or SetHasNewSources(setID, sources) or (SetsFrame.sourceData[setID].quick and not quick)) then
    if not sources then
      sources = app.GetSetSources(setID);
    end
    
    local numCollected = 0;
		local numTotal = 0;
    local numUsable = 0;
    
    if not quick then
      for sourceID,collected in pairs(sources) do
        numTotal = numTotal + 1;
        local appearanceID = app.AppID(sourceID, setID, true);
        if appearanceID then
          local appSources = C_TransmogCollection.GetAllAppearanceSources(appearanceID);
            
          local isCollectedChecked, isTransmogrifyChecked = false, false;
          for _,sourceID2 in pairs(appSources) do
              
            local sourceInfos = C_TransmogCollection.GetSourceInfo(sourceID2);
            if sourceInfos ~= nil then
              if not isCollectedChecked and sourceInfos.isCollected then
                numCollected = numCollected + 1;
                --thisCollected = true;
                isCollectedChecked = true;
              end
              if not isTransmogrifyChecked --[[and TransmogrifySourceTest(sourceID2)]] then
                local usable, anySourceValid = SourceTest(sourceID2)
                if usable then
                  numUsable = numUsable + 1;
                  isTransmogrifyChecked = true;
                elseif not anySourceValid then
                  isTransmogrifyChecked = true;
                end
              end
              if isCollectedChecked and isTransmogrifyChecked then
                break;
              end
            end
          end
          --else
          --  local appInfo = C_TransmogCollection.GetAppearanceInfoBySource(sourceID);
          --  if appInfo and appInfo.appearanceIsCollected then numCollected = numCollected + 1 end
          --end
        end
        --if not thisCollected and quick then 
        --  sourceData = { numCollected = nil, numTotal = nil, sources = sources, collected = false };
        --  SetsFrame.sourceData[setID] = sourceData;
        --  return sourceData;
      end
    else
      for sourceID,collected in pairs(sources) do
        numTotal = numTotal + 1;
        if collected then
          numCollected = numCollected + 1;
        else
          local appearanceID = app.AppID(sourceID, setID, true);
          if appearanceID then
            local appInfo = C_TransmogCollection.GetAppearanceInfoBySource(sourceID);
            if appInfo and appInfo.appearanceIsCollected then numCollected = numCollected + 1 end
          end
        end
      end
    end
		SetsFrame.sourceData[setID] = { numCollected = numCollected, numUsable = numUsable, numTotal = numTotal, sources = sources, collected = numCollected == numTotal, quick = quick };
	end
	return SetsFrame.sourceData[setID];
end

--Get the number of sets and the number of completed sets
local function CalculateCount()
	setStats.numberSets = 0;
	setStats.numberCollected = 0;
  
  if(not SetsFrame.alreadyFilled) then
    SetsFrame.InitializeSets();
  end
  
  local useCache = false;
  
  for _, varSet in pairs(VariantSets) do
    if SetsFrame.sourceData[varSet[1].setID] then
      useCache = true;
    end
    break
  end
  
  if useCache then
    -- look through all the variantSets
    for _, varSet in pairs(VariantSets) do
      for i=1,#varSet do
        local quickSet = GetSetSourceData(varSet[i].setID, varSet.sources, true);
        setStats.numberSets = setStats.numberSets + 1;
        if quickSet.collected then setStats.numberCollected = setStats.numberCollected + 1; end
      end
    end
  else
    for _, varSet in pairs(VariantSets) do
      for i=1,#varSet do
        --print("----");printTable(varSet);print("----")
        if not varSet[i].sources then varSet[i].sources = app.GetSetSources(varSet[i].setID); end
        local countSet = true;
        for sourceID,collected in pairs(varSet[i].sources) do
          if not collected then
            local appearanceID = app.AppID(sourceID, setID, true);
            if appearanceID then
              local appInfo = C_TransmogCollection.GetAppearanceInfoBySource(sourceID);
              if not (appInfo and appInfo.appearanceIsCollected) then countSet = false; break; end
            end
          end
        end
        
        setStats.numberSets = setStats.numberSets + 1;
        if countSet then setStats.numberCollected = setStats.numberCollected + 1; end
      end
    end
  end
end

--Get the Number collected and total number of items in the set.
local function GetSetSourceCounts(setID, givenSources, forceUpdate)
	local sourceData = GetSetSourceData(setID, givenSources, nil, forceUpdate);
	return sourceData.numCollected, sourceData.numTotal, sourceData.numUsable;
end

--Get the data for the selected set (used for left list).
local function GetBaseSetData(setID, forceUpdate)
  if NotUsedSets[setID] ~= nil then
    local hasNew = SetHasNewSources(setID);
    local topCollected, topTotal = GetSetSourceCounts(setID, NotUsedSets[setID].sources);
    local numFinishedSets = 0;
    if topCollected == topTotal then numFinishedSets = 1; end
    return { topCollected = topCollected, topTotal = topTotal, completed = (topCollected == topTotal), numSets = 1, numFinishedSets = numFinishedSets, allCompleted = numSets == numFinishedSets, isPvP = false };
  end
  local baseSetID = GetBaseSetID(setID);
  local variantSets = GetVariantSets(baseSetID);
  
  local hasNew = SetHasNewSources(baseSetID);
  if not hasNew then
    for i = 1, #variantSets do
      if SetHasNewSources(variantSets[i].setID) then
        hasNew = true;
        break;
      end
    end
  end
  
	if ( not BaseSetsData[baseSetID] or hasNew or forceUpdate) then
		--local baseSetID = GetBaseSetID(setID);
    local setCounts = {};
    local varSets = GetVariantSets(baseSetID, true);
    setCounts.numSets = #varSets
    --setCounts.isPvP = BaseSetsPvPFlag[baseSetID];
    local bestCompleted = 0;
    for i=1,#varSets do
      local tCollected, tTotal, tUsable = GetSetSourceCounts(varSets[i].setID, varSets[i].sources, forceUpdate);
      setCounts[i] = {usable = tUsable == tTotal, percCollected = (tTotal > 0) and tCollected / tTotal or 0};
      --if tCollected == 0 then setCounts[i].numMissing = 10;
      --else setCounts[i].numMissing = tTotal - tCollected end
      
      if bestCompleted < 2 then
        if tCollected == tTotal then
          bestCompleted = 2;
        elseif tCollected > 0 then
          bestCompleted = 1;
        end
      end
    end
    setCounts.bestCompleted = bestCompleted;
    BaseSetsData[baseSetID] = setCounts;
    
    
		--local topCollected, topTotal, topUsable = GetSetSourceCounts(baseSetID, nil, forceUpdate);
    --local numSets = 0;
    --local numFinishedSets = 0;
    --local numUsableSets = 0;
    --  
		----local variantSets = GetVariantSets(baseSetID);
		--for i = 1, #variantSets do
		--	local numCollected, numTotal, numUsable = GetSetSourceCounts(variantSets[i].setID, nil, forceUpdate);
    --  
    --  numSets = numSets + 1;
    --  if (numCollected == numTotal) then
    --    numFinishedSets = numFinishedSets + 1;
    --  end
    --  if (numUsable == numTotal) then
    --    numUsableSets = numUsableSets + 1;
    --  end
    --  
		--	if ( numCollected > topCollected ) then
		--		topCollected = numCollected;
		--		topTotal = numTotal;
		--	end
		--end
    --
		--local setInfo = { topCollected = topCollected, topTotal = topTotal, completed = (topCollected == topTotal), numSets = numSets, numFinishedSets = numFinishedSets, numUsableSets = numUsableSets, allCompleted = (numSets == numFinishedSets), isPvP = BaseSetsPvPFlag[baseSetID] };
		--BaseSetsData[baseSetID] = setInfo;
	end
	return BaseSetsData[baseSetID];
end
    
--Helper function. Gets tooltip text for the item and parses it to see if it has 
--red error text related to class requirements.
--returns: true/false for isNotUsable,true/false for hasClassReqs
local function IsForClass(itemID)
  local tooltipInfo = C_TooltipInfo.GetItemByID(itemID)
  
  if tooltipInfo.lines[1].leftText == app.GetLocalizedString("ItemInfoPending") then return nil; end
  
  for i=1,#tooltipInfo.lines do  
    if tooltipInfo.lines[i].type == 43 and tooltipInfo.lines[i].requirementType == 0 then --/script printTable(C_TooltipInfo.GetItemByID(245967).lines[1])
      if tooltipInfo.lines[i].leftColor.r == 1 and tooltipInfo.lines[i].leftColor.g == 1 and tooltipInfo.lines[i].leftColor.b == 1 then
        return true, true;
      else
        return false, true;
      end
    end
  end
  return true, false;
end

--Get the items in the set, sorted.
local function GetSortedSetSources(setID, givenSet)
	local returnTable = { };
 
  local sources = app.GetSetSources(setID, givenSet);
  
  --local set = givenSet; if set == nil then set = GetSetByID(setID) end
  
  for sourceID,_ in pairs(sources) do
    local sourceInfo = C_TransmogCollection.GetSourceInfo(sourceID);
    if sourceInfo == nil then
      SilentError("Failed to get setInfo\n Set: ",WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.Name:GetText(),"\n Label: ",WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.Label:GetText(),"\n sourceID:",sourceID);
    else
      local sortOrder = EJ_GetInvTypeSortOrder(sourceInfo.invType);
      
      ----Interesting shortcut, but wouldn't work for other armor types. Also doesn't work with HiddenUntilCollected items.
      --local canCharUse = C_TransmogCollection.GetAppearanceInfoBySource(sourceID);
      --local canCharCollectItNew;
      --local isCollectedCharNew;
      --local isCollectedAccountNew = false;
      --if canCharUse == nil then
      --  canCharCollectItNew = false;
      --  isCollectedCharNew = false;
      --else
      --  isCollectedAccountNew = canCharUse.appearanceIsCollected
      --  canCharCollectItNew = true;
      --  isCollectedCharNew = canCharUse.appearanceIsUsable;
      --end
      --
      --if not appearanceID then
      --  appearanceID = sourceInfo.visualID;
      --end
      
      local updatePending = false;
      local anyNotPending = false;
      
      local sourceCollectedThatCharCanUse = false;
      local sourceExistsWithoutClassRestriction = false;
      local sourceCollected = 0; --0 not collected, 1 collected but class restricted, 2 collected w/ no class restriction
      
      local itemArmorType = select(7,C_Item.GetItemInfoInstant(sourceInfo.itemID));
      local isPlayerArmorWeight = (sourceInfo.invType == 17) or (itemArmorType == 0) or (itemArmorType == 5) or (ClassArmorType[select(3,UnitClass('player'))] == itemArmorType);
      
      local isRemix = app.legionRemixFlag[setID] and true-- or app.mopRemixFlag[setID] and true;
      
      --GetAppearanceSources will only return sources that the character could use (so nil for other weight classes,
      --but also nil for cases such as a source being from a quest given to the other faction).
      --GetAllAppearanceSources will return all the sources regardless of ability to use.
      local appSources = C_TransmogCollection.GetAllAppearanceSources(app.AppID(sourceID, setID, true));
      for i=1,#appSources do
        
        local sourceInfo2 = C_TransmogCollection.GetSourceInfo(appSources[i]);
      
        --local isRemixActive = false;
        --if isRemixActive and isRemix and app.legionItemRemixFlag[setID] and app.legionItemRemixFlag[setID][appSources[i]] then
        --  if sourceInfo2.isCollected then
        --    sourceCollected = 2;
        --    sourceExistsWithoutClassRestriction = true;
        --    break;
        --  end
        ----elseif isRemix and app.mopItemRemixFlag[setID] and app.mopItemRemixFlag[setID][appSources[i]] then
        --else
          local isForClass, hasClassRestriction = IsForClass(sourceInfo2.itemID);
          if isForClass == nil then
            updatePending = true;
          else
            anyNotPending = true;
            if not hasClassRestriction then
              sourceExistsWithoutClassRestriction = true;
            end
            if sourceInfo2.isCollected then
              if hasClassRestriction then
                sourceCollected = 1;
              else
                sourceCollected = 2;
              end
              if isForClass then
                sourceCollectedThatCharCanUse = true;
              end
            end
            if sourceCollected == 2 then break; end
          end
        --end
      end
      
      
      

      --local appInfo = C_TransmogCollection.GetAppearanceInfoBySource(sourceID)
      --local canCharCollectIt = nil;
      --if appInfo then
      --  canCharCollectIt = appInfo.isAnySourceValidForPlayer;
      --end
      --
      --
      --local isCollectedAccount = false;
      --local isCollectedChar = false;
      --local updatePending = false;
      --local anyNotPending = false;
      --local otherClassCanCollect = 0;
      --
      --
      ----GetAppearanceSources will only return sources that the character could use (so nil for other weight classes,
      ----but also nil for cases such as a source being from a quest given to the other faction).
      ----GetAllAppearanceSources will return all the sources regardless of ability to use.
      --local appSources = C_TransmogCollection.GetAllAppearanceSources(app.AppID(sourceID, setID, true));--(sourceInfo.visualID);
      --for i=1,#appSources do
      --  local sourceInfo = C_TransmogCollection.GetSourceInfo(appSources[i]);
      --  
      --  if sourceInfo.isCollected then
      --    isCollectedAccount = true;
      --    if sourceInfo.isValidSourceForPlayer then
      --      isCollectedChar = true;
      --    end
      --  end
      --
      --  local isForClass, hasClassRestriction = IsForClass(sourceInfo.itemID);
      --  if isForClass == nil then
      --    updatePending = true;
      --  else
      --    anyNotPending = true;
      --    if isForClass then
      --      canCharCollectIt = true;
      --    end
      --  end
      --  --if canCharCollectIt == nil then
      --  --  --local itemArmorType = select(7,C_Item.GetItemInfoInstant(sourceInfo.itemID));
      --  --  --
      --  --  --local isPlayerArmorWeight = (sourceInfo.invType == 17) or (itemArmorType == 0) or (itemArmorType == 5) or (ClassArmorType[select(3,UnitClass('player'))] == itemArmorType);
      --  --  --
      --  --  --
      --  --  --if isPlayerArmorWeight then
      --  --    --local isForClass, hasClassRestriction = IsForClass(sourceInfo.itemID);
      --  --    if isForClass == nil then
      --  --      updatePending = true;
      --  --    else
      --  --      anyNotPending = true;
      --  --      if isForClass then
      --  --        canCharCollectIt = true;
      --  --      end
      --  --    end
      --  --  --end
      --  --end
      --  if otherClassCanCollect < 2 then
      --    --local itemArmorType = select(7,C_Item.GetItemInfoInstant(sourceInfo.itemID));
      --    --local isPlayerArmorWeight = (sourceInfo.invType == 17) or (itemArmorType == 0) or (itemArmorType == 5) or (ClassArmorType[select(3,UnitClass('player'))] == itemArmorType);
      --    --
      --    --if isPlayerArmorWeight then
      --      --local isForClass, hasClassRestriction = IsForClass(sourceInfo.itemID);
      --      --if isForClass == nil then
      --      --  updatePending = true;
      --      --else
      --      --  anyNotPending = true;
      --        if isForClass and not hasClassRestriction then
      --          if sourceInfo.isValidSourceForPlayer and sourceInfo.isCollected then
      --            otherClassCanCollect = 2;
      --          else
      --            otherClassCanCollect = 1;
      --          end
      --        end
      --      --end
      --    --end
      --  end
      --  
      --  if isCollectedAccount and canCharCollectIt and isCollectedChar and (otherClassCanCollect == 2) then
      --    break;
      --  end
      --end
      
      if anyNotPending then updatePending = false; end
      
      --tinsert(returnTable, { sourceID = sourceID, collected = isCollectedAccount, sortOrder = sortOrder, itemID = sourceInfo.itemID, quality = sourceInfo.quality,
      --                       invType = sourceInfo.invType, isCollectedChar = isCollectedChar, canCharCollectIt = canCharCollectIt,
      --                       otherClassCanCollect = otherClassCanCollect == 1, updatePending = updatePending });
      
      tinsert(returnTable, { sourceID = sourceID, sortOrder = sortOrder, itemID = sourceInfo.itemID, quality = sourceInfo.quality,
                             invType = sourceInfo.invType, updatePending = updatePending,
                             notCollected = sourceCollected == 0, collectedRestrictNoClassless = sourceCollected == 1 and not sourceExistsWithoutClassRestriction,
                             collectedNoRestriction = sourceCollected == 2, collectedRestrictYesClassless = sourceCollected == 1 and sourceExistsWithoutClassRestriction,
                             collectedThatCharCanUse = sourceCollectedThatCharCanUse, sourceExistsWithoutClassRestriction = sourceExistsWithoutClassRestriction });
    end
  end

	local comparison = function(entry1, entry2)
		if ( entry1.sortOrder == entry2.sortOrder ) then
			return entry1.itemID < entry2.itemID;
		else
			return entry1.sortOrder < entry2.sortOrder;
		end
	end
	table.sort(returnTable, comparison);
	return returnTable;
end

--Get Table of Sources for a given slot (helmet, shoulder, etc.). Used for tooltips.
local function GetSetSourcesForSlot(setID, slot, givenSources, firstAppID)  
  if slot == 16 then slot = 13; end
  --Because for some reasons the cloaks all have the wrong slot.
  if slot == 15 then slot = 16; end
  
  --local setSources = C_Transmog.GetAllSetAppearancesByID(setID);
  --if setSources and #setSources > 0 then
  --  local aSources = {}
  --  for a,b in pairs(setSources) do
  --    printTable(b)
  --    local invSlot = b.invSlot + 1;
  --    --if (invSlot == 20) then invSlot = 5; end
  --    --if (invSlot == 14) or (invSlot == 15) or (invSlot == 17) or (invSlot == 21) or (invSlot == 22) then invSlot = 13; end
  --    
  --    if invSlot == slot then
  --      if firstAppID then
  --        return app.AppID(b.itemModifiedAppearanceID);
  --      else
  --        local sourceInfo =C_TransmogCollection.GetSourceInfo(b.itemModifiedAppearanceID)
  --        if sourceInfo then
  --          tinsert(aSources, sourceInfo);
  --        end
  --      end
  --    end
  --  end
  --  return aSources;
  --else
  
  local sources = givenSources;
  if not sources then sources = app.GetSetSources(setID); end
  
  for sourceID,_ in pairs(sources) do
    local sourceInfo = C_TransmogCollection.GetSourceInfo(sourceID);
    
    local sourceInvType = sourceInfo.invType - 1;
    if (sourceInvType == 20) then sourceInvType = 5; end
    if (sourceInvType == 14) or (sourceInvType == 15) or (sourceInvType == 17) or (sourceInvType == 21) or (sourceInvType == 22) then sourceInvType = 13; end
    
    
    if (slot == sourceInvType) then
      if not firstAppID then
        local appSourcesIDs = C_TransmogCollection.GetAllAppearanceSources(app.AppID(sourceID, setID, true));
        
        local appSources = {};
        for i=1,#appSourcesIDs do
          table.insert(appSources, C_TransmogCollection.GetSourceInfo(appSourcesIDs[i]));
        end
        
        return appSources;
      else
        return app.AppID(sourceID, setID, true)
      end
    end
  end
  
  --end
end

----
--Get icon for the set.
----
local function GetIconForSet(setID)
  local cTM = ClassToMask[ClassIndex]
	local variantSets = SetsFrame.GetVariantSets(setID, true);
  setID = nil;
	for i = #variantSets,1,-1 do
		if setID == nil or (variantSets[i].classMask == cTM) then
			setID = variantSets[i].setID;
      if variantSets[i].classMask == cTM then break; end
		end
	end
  
	local sourceData = GetSetSourceData(setID,nil,true);
	if ( not sourceData.icon or sourceData.icon == QUESTION_MARK_ICON ) then
    local index = 50;
    local icon = nil;
    
    for a,b in pairs(sourceData.sources) do
      local ind = C_TransmogCollection.GetCategoryForItem(a)
      if ind then
        if ind < index then
          index = ind;
          icon = C_TransmogCollection.GetSourceIcon(a)
        end
      elseif not icon then
        icon = C_TransmogCollection.GetSourceIcon(a)
        index = 10000000;
      end
    end
    
    if not icon then
      sourceData.icon = QUESTION_MARK_ICON
    else
      sourceData.icon = icon;
    end
	end
	return sourceData.icon;
end

--Gets a table of the items in the set. Returns a map with the sourceID as the key.
local function GetSetSources(setID, givenSet)
  local set;
  if givenSet ~= nil then
    set = givenSet;
  else
    set = GetSetByID(setID);
  end
  if set == nil then
    set = {}
    --if we got here and sets were already filled, we have a problem.
    if app.devMode and app.SetsFrame.alreadyFilled then SilentError("Failed to find set for setID of ",setID); end
  end
  if setID == nil then
    setID = set.setID;
  end
  
  if set.sources == nil then
    if setID < app.expandedID then
      set.sources = {};
      local setAppearances = C_TransmogSets.GetSetPrimaryAppearances(setID);
      if #setAppearances == 0 then 
        setAppearances = C_TransmogSets.GetAllSourceIDs(setID);
        if app.devMode and #setAppearances > 0 then print("Set with no Primary Appearances, but All Source IDs: ",setID,"  ",#setAppearances) end
        for i, appearanceInfo in ipairs(setAppearances) do
          set.sources[appearanceInfo] = C_TransmogCollection.GetSourceInfo(appearanceInfo).isCollected;
        end
      else
        for i, appearanceInfo in ipairs(setAppearances) do
          local passesRemix = true;
          if app.mopItemRemixFlag[setID] and app.mopItemRemixFlag[setID][appearanceInfo.appearanceID] then
            if ExS_Settings.hideMopRemix then
              passesRemix = false;
            else
              set.hasRemix = 4;
            end
          elseif app.legionItemRemixFlag[setID] and app.legionItemRemixFlag[setID][appearanceInfo.appearanceID] then
            if ExS_Settings.hideLegionRemix then
              passesRemix = false;
            else
              set.hasRemix = 6;
            end
          end
          
          if passesRemix then
            set.sources[appearanceInfo.appearanceID] = appearanceInfo.collected;
          end
          --elseif set.expansionID == 4 then
          --  for i=1,#app.altAppearancesDB[4] do
          --    if app.altAppearancesDB[4][i][1] == setID and app.altAppearancesDB[4][i][2] == appearanceInfo.appearanceID then
          --      if not (app.mopItemRemixFlag[data.setID] and app.mopItemRemixFlag[data.setID][app.altAppearancesDB[4][i][2]]) then
          --        set.sources[app.altAppearancesDB[4][i][2]] = C_TransmogCollection.GetSourceInfo(app.altAppearancesDB[4][i][2]).isCollected;
          --      end
          --    end
          --  end
          --end
        end
      end
    else
      local tsources = app.GetExSetSourcesFromSetID(setID, false)
      set.sources = {}
      for i=1,#tsources do
        
        set.sources[tsources[i]] = C_TransmogCollection.GetAppearanceInfoBySource(tsources[i]).appearanceIsCollected
      end
    end
  end
  
  if setID > app.expandedID and not set.collectedInfoUpdated then
    set.collectedInfoUpdated = true;
    for a,b in pairs(set.sources) do
      local collected = false
      local appInfo = C_TransmogCollection.GetAppearanceInfoBySource(a)
      if not appInfo then
        if C_TransmogCollection.GetSourceInfo(a).isCollected then
          collected = true;
        else
          set.collectedInfoUpdated = false;
          collected = false;
        end;
      else
        collected = appInfo.appearanceIsCollected;
      end
      set.sources[a] = collected;
    end
  end
  
  return set.sources;
end

-----------------------------------------------------------------------------------------------------------
  --Events--
-----------------------------------------------------------------------------------------------------------
local isCollectionSetup = false;
local function OnShow()
	--WardrobeCollectionFrame.SetsCollectionFrame:RegisterEvent("GET_ITEM_INFO_RECEIVED");
	WardrobeCollectionFrame.SetsCollectionFrame:RegisterEvent("TRANSMOG_COLLECTION_ITEM_UPDATE");
	WardrobeCollectionFrame.SetsCollectionFrame:RegisterEvent("TRANSMOG_COLLECTION_UPDATED");
	WardrobeCollectionFrame.SetsCollectionFrame:RegisterEvent("UNIT_FORM_CHANGED");
	
  WardrobeCollectionFrame.SetsCollectionFrame.Model.inAlternateForm = select(2,C_PlayerInfo.GetAlternateFormInfo())
  WardrobeCollectionFrame.SetsCollectionFrame.Model:SetUnit("player", false, not WardrobeCollectionFrame.SetsCollectionFrame.Model.inAlternateForm);
  
  if not isCollectionSetup then
		--SetsFrame.CreateScrollbar(frame);
    isCollectionSetup = true;
  end
  -- select the first set if not init
	if ( not WardrobeCollectionFrame.SetsCollectionFrame.init ) then
		WardrobeCollectionFrame.SetsCollectionFrame.init = true;
    if app.devMode then
      debugprofilestart()
    end
    if(not SetsFrame.alreadyFilled) then
      SetsFrame.InitializeSets();
    end
    if app.devMode then
      print(debugprofilestop())
    end
	else
    SetsFrame.DisplaySet(nil, nil, true);
	end

  local scrollToSet = nil;
	local latestSource = SetsFrame.LatestSource;
  if latestSource == nil then
    latestSource = C_TransmogSets.GetLatestSource();
  end
	if ( latestSource ~= NO_TRANSMOG_SOURCE_ID and latestSource ~= 0) then
    local setIDs, isArmor = app.FindSetIDBySourceID(latestSource);
    if isArmor and setIDs and #setIDs > 0 then
      if (VariantSetsIDs[setIDs[1]] ~= nil) then
        --SetsFrame.ScrollToSet(setIDs[1]);
        scrollToSet = setIDs[1];
      end
    end
		WardrobeCollectionFrame.SetsCollectionFrame:ClearLatestSource();
    SetsFrame.LatestSource = nil;
	end
  if scrollToSet == nil then
    for i = #SetsFrame.NewVisualIDs, 1, -1 do
      local setIDs, isArmor = app.FindSetIDBySourceID(latestSource);
      if isArmor and setIDs and #setIDs > 0 then
        if (VariantSetsIDs[setIDs[1]] ~= nil) then
          scrollToSet = setIDs[1];
          break;
        end
      end
    end  
  end
  
  if scrollToSet then
    SetsFrame.ScrollToSet(scrollToSet);
  end

	WardrobeCollectionFrame.progressBar:Show();
	WardrobeCollectionFrame.SetsCollectionFrame:UpdateProgressBar();
	WardrobeCollectionFrame.SetsCollectionFrame:RefreshCameras();
  
  if ExS_Settings.showHiddenSets then
    WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Icon:SetTexCoord(.5,1,0,1);
  else
    WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Icon:SetTexCoord(0,.5,0,1);
  end

  HelpTip:Hide(WardrobeCollectionFrame, TRANSMOG_SETS_TAB_TUTORIAL);
  SetCVarBitfield("closedInfoFrames", LE_FRAME_TUTORIAL_TRANSMOG_SETS_TAB, true);
  
  if #BaseList == 0 then
    SetsFrame.DisplaySet();
  end
  
  --WardrobeCollectionFrame.FilterButton:Hide();
end

local function OnHide()
	--WardrobeCollectionFrame.SetsCollectionFrame:UnregisterEvent("GET_ITEM_INFO_RECEIVED");
	WardrobeCollectionFrame.SetsCollectionFrame:UnregisterEvent("TRANSMOG_COLLECTION_ITEM_UPDATE");
	WardrobeCollectionFrame.SetsCollectionFrame:UnregisterEvent("TRANSMOG_COLLECTION_UPDATED");
	WardrobeCollectionFrame.SetsCollectionFrame:UnregisterEvent("UNIT_FORM_CHANGED");
	WardrobeCollectionFrame:ClearSearch(Enum.TransmogSearchType.BaseSets);
  
  --WardrobeCollectionFrame.FilterButton:Show();
end

--Callback for Updating Item Frames. Used to limit refreshing/multiple false refreshes as loading in a set
--could cause the update event to trigger up to 9 times.
--local alreadyADelayedItemUpdateCallback = false;
local repeater = nil;
--local function UpdateItemCallback()
--  for itemFrame in WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.itemFramesPool:EnumerateActive() do
--    SetsFrame.HandleItemFrames(itemFrame, false);
--  end
--  if SetsFrame.selectedSetID ~= nil then --Can happen if you set filters in a way to make an empty list.
--    SetsFrame.DisplaySet(nil,nil,true);
--  end
--  
--  alreadyADelayedItemUpdateCallback = false;
--end
--
--local lastTime = 0;
--local thisTime = 0;
--local function DelayItemCallback()
--  if thisTime ~= lastTime then
--    thisTime = lastTime;
--  else
--    repeater:Cancel();
--    lastTime = 0;
--    thisTime = 0;
--    UpdateItemCallback();
--  end
--end

local function DelayItemCallback()
  repeater = nil;
  
  for itemFrame in WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.itemFramesPool:EnumerateActive() do
    SetsFrame.HandleItemFrames(itemFrame, false);
  end
  if SetsFrame.selectedSetID ~= nil then --Can happen if you set filters in a way to make an empty list.
    SetsFrame.DisplaySet(nil,nil,true);
  end
end

local setsToLinkCheck = {}
local setsToLinkCheckSingleton;
----
--
----
local function CheckCompletionAndLink()
  for i=1,#setsToLinkCheck do
    local sources = app.GetExSetSourcesFromSetID(setsToLinkCheck[i][1],false);
    
    --if sources returned, look through them checking for collected status
    if sources then
      local linkTheSet = true;
      
      for k=1,#sources do
        local sourceID = sources[k]; if type(sourceID) == "table" then sourceID = sourceID[1] end
        local appID = app.AppID(sourceID)
        local appSources = C_TransmogCollection.GetAllAppearanceSources(appID);
        
        --if this source is what was just collected, check if any other sources were collected
        if appID == setsToLinkCheck[i][2] then
          local thisSourceCollected = false;
          for j=1,#appSources do
            if appSources[j] ~= setsToLinkCheck[i][3] then
              local sourceInfo = C_TransmogCollection.GetSourceInfo(appSources[j]);
              if sourceInfo.isCollected then
                thisSourceCollected = true;
                break;
              end
            end
          end
          if thisSourceCollected then linkTheSet = false; break; end
        --else this source is one of the other parts of this set
        else
          local thisSourceCollected = false;
          for j=1,#appSources do
            local sourceInfo = C_TransmogCollection.GetSourceInfo(appSources[j]);
            if sourceInfo.isCollected then
              thisSourceCollected = true;
              break;
            end
          end
          if not thisSourceCollected then linkTheSet = false; break; end
        end
      end
      
      --if we should, then link the set
      if linkTheSet then
        local label, name, armorWeight = app.GetExSetInfoFromSetID(setsToLinkCheck[i][1]);
        LinkCompletedSetInChatBySetInfo(setsToLinkCheck[i][1], name, label, armorWeight)
      end
    end
  end
  setsToLinkCheck = {};
  setsToLinkCheckSingleton = nil;
end

----
--
----
local function OnEvent(self, event, ...)
	--if ( event == "GET_ITEM_INFO_RECEIVED" ) then
		--local itemID = ...;
		--for itemFrame in WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.itemFramesPool:EnumerateActive() do
		--	if ( itemFrame.itemID == itemID ) then
		--		WardrobeCollectionFrame.SetsCollectionFrame:SetItemFrameQuality(itemFrame);
		--		break;
		--	end
		--end
	if ( event == "TRANSMOG_COLLECTION_ITEM_UPDATE" ) then
    --lastTime = lastTime + 1;
    --if not alreadyADelayedItemUpdateCallback then
    --  alreadyADelayedItemUpdateCallback = true;
    --  repeater = C_Timer.NewTicker(0.5, DelayItemCallback);
    --end
    if not repeater then
      repeater = C_Timer.NewTimer(0.5, DelayItemCallback);
    end
	elseif ( event == "TRANSMOG_COLLECTION_UPDATED" ) then
    local a,b,c,d = ...;
    --shifting into other forms is for some reason triggering collection update with all nil value, check and ignore
    if a == nil and b==nil and c==nil and d==nil then return; end
    if app.devMode then
      print("TRANSMOG_COLLECTION_UPDATED    ",a,"  ",b,"  ",c,"  ",d)
    end
    local setID = ExS_ScrollFrame.selectedSetID;
    
    --previously coded
    SetsFrame.InitializeSets();
		WardrobeCollectionFrame.SetsCollectionFrame:Refresh();
		WardrobeCollectionFrame.SetsCollectionFrame:UpdateProgressBar();
		WardrobeCollectionFrame.SetsCollectionFrame:ClearLatestSource();
    --end previously coded
    
    WardrobeCollectionFrame.SetsCollectionFrame.SelectSet(setID, true)
  elseif ( event == "TRANSMOG_COLLECTION_SOURCE_ADDED" ) then
    local visID = app.AppID(...);--C_TransmogCollection.GetSourceInfo(...).visualID;
    local sets, isArmor = app.FindSetIDByAppID(visID);
    
    if sets and isArmor then
      --if it's armor, add it to the latest sources
      table.insert(SetsFrame.NewVisualIDs, visID);
      SetsFrame.LatestSource = ...;
      
      --linking a completed set
      for i=1,#sets do
        if sets[i] >= app.expandedID then
          local addToLinkCheck = true;
          for j=1,#setsToLinkCheck do
            if setsToLinkCheck[j][1] == sets[i] then
              addToLinkCheck = false;
              break;
            end
          end
          if addToLinkCheck then
            tinsert(setsToLinkCheck, {sets[i],visID,...})
          end
        end
        
        if sets[i] == SetsFrame.selectedSetID then
          SetsFrame.DisplaySet(nil,nil,true)
        end
      end
      if not setsToLinkCheckSingleton then
        setsToLinkCheckSingleton = C_Timer.NewTimer(0.2, CheckCompletionAndLink);
      end
    end
    
    ----If the item is part of an exisiting set, can skip needing to load everything.
    --if C_TransmogSets.GetSetsContainingSourceID(...) ~= nil then
    --  table.insert(SetsFrame.NewVisualIDs, visID);
    --  SetsFrame.LatestSource = ...;
    --else
    --  --Load everything if it isn't already loaded.
    --  if(not SetsFrame.alreadyFilled) then
    --    SetsFrame.InitializeSets();
    --  end
    --  --So we can find the corresponding set (if it exists).
    --  local setID = SetIDForSource[visID];
    --  if setID then
    --    table.insert(SetsFrame.NewVisualIDs, visID);
    --    SetsFrame.LatestSource = ...;
    --    --If this isn't obtaining a new source for an appearance already collected,
    --    --check if it completes the set and link it if it does.
    --    if IsNewSourceOnlyObtainedSource(...) then
    --      for i=1,#setID do
    --        if setID[i] >= ExpandedID and IsSetCompleted(setID[i]) then
    --          LinkCompletedSetInChat(setID[i]);
    --        end
    --      end
    --    end
    --  end
    --end
  elseif ( event == "TRANSMOG_COLLECTION_SOURCE_REMOVED" ) then
    local visID = app.AppID(...);--C_TransmogCollection.GetSourceInfo(...).visualID;
    --If the removed visualId was in the list of new visual ids, then remove it from that list.
    for i=0,#SetsFrame.NewVisualIDs do
      if SetsFrame.NewVisualIDs[i] == visID then
        table.remove(SetsFrame.NewVisualIDs, i);
        break;
      end
    end
    --If we are set up, see if the removed item is part of a set.
    --If it is, update that set.
    --Then see if any of the current buttons in the sets window is for that set and update it too.
    if SetsFrame.alreadyFilled then
      local setIDs, isArmor = app.FindSetIDByAppID(visID);
      --local setIDs = SetIDForSource[visID];
      if isArmor and setIDs then
        for i=1,#setIDs do
          local baseSetID = GetBaseSetID(setIDs[i])
          GetBaseSetData(baseSetID, true)
          for j=1,#ExS_ScrollFrame.buttons do
            if ExS_ScrollFrame.buttons[j].setID == baseSetID then
              SetsFrame.SetButtonData(ExS_ScrollFrame.buttons[j], GetSetByID(baseSetID));
            end
          end
        end
      end
    end
    if SetsFrame.LatestSource == ... then
      SetsFrame.LatestSource = SetsFrame.NewVisualIDs[1];
    end
  elseif ( event == "UNIT_FORM_CHANGED" and ... == "player" ) then
    --WardrobeCollectionFrame.SetsCollectionFrame.Model:SetUnit("player")
    WardrobeCollectionFrame.SetsCollectionFrame.Model:SetUnit("player", false, not WardrobeCollectionFrame.SetsCollectionFrame.Model.inAlternateForm);
    local sources = GetSetSources(ExS_ScrollFrame.selectedSetID);
    for a,b in pairs(sources) do
      WardrobeCollectionFrame.SetsCollectionFrame.Model:TryOn(a);
    end
	end
end

----
--Handles Setting or Refreshing the collection based appearances for the row of ItemFrames.
----
local function HandleItemFrames(itemFrame, forceItemFrameDataUpdate)
  if (forceItemFrameDataUpdate) then
    SetsFrame.DisplaySet(nil,nil,true);
    return;
  end
  
  local itemFrameType = itemFrame.itemFrameType;
  if not ExS_Settings.showCharCollectionIcons then
    if --[[itemFrameType == "CollectedCharCantUse" or]] itemFrameType == "CollectedCharCantGet" or itemFrameType == "OtherClassCanCollect" or itemFrameType == "CollectedUpdatePending" then
      itemFrameType = "Collected";
    elseif itemFrameType == "NotCollectedCharCantGet" or itemFrameType == "NotCollectedUpdatePending" then
      itemFrameType = "NotCollected";
    end
  end
  
  if itemFrameType == "Collected" or itemFrameType == "OtherClassCanCollect"  or --[[itemFrameType == "CollectedCharCantUse" or]] itemFrameType == "CollectedCharCantGet" or itemFrameType == "CollectedUpdatePending" then
    itemFrame.Icon:SetDesaturated(false);
    itemFrame.IconBorder:Show();
    itemFrame.IconBorder:SetDesaturation(0);
    
    local quality = itemFrame.quality;
    if ( quality == Enum.ItemQuality.Uncommon ) then
			itemFrame.IconBorder:SetAtlas("loottab-set-itemborder-green", true);
		elseif ( quality == Enum.ItemQuality.Rare ) then
			itemFrame.IconBorder:SetAtlas("loottab-set-itemborder-blue", true);
		elseif ( quality == Enum.ItemQuality.Epic ) then
			itemFrame.IconBorder:SetAtlas("loottab-set-itemborder-purple", true);
    else
			itemFrame.IconBorder:SetAtlas("loottab-set-itemborder-white", true);
		end
    
    if itemFrameType == "OtherClassCanCollect" or itemFrameType == "Collected" or itemFrameType == "CollectedUpdatePending" then
      
      if not app.heritageSets[itemFrame.setID] and not itemFrame.racial then
        if itemFrameType == "OtherClassCanCollect" then
          itemFrame.CollectionIcon:SetShown(true);
          itemFrame.CollectionIcon.Icon:SetVertexColor(1,1,1);
          itemFrame.CollectionIcon.Icon:SetAtlas("UI-QuestIcon-TurnIn-Normal");
          itemFrame.CollectionIcon.Text = app.GetLocalizedString("CollectedOtherClassSourceExists")
        elseif itemFrameType == "CollectedUpdatePending" then
          itemFrame.CollectionIcon:SetShown(true);
          itemFrame.CollectionIcon.Icon:SetVertexColor(.9,.9,.9);
          itemFrame.CollectionIcon.Icon:SetAtlas("unitframeicon-chromietime");
          itemFrame.CollectionIcon.Text = app.GetLocalizedString("ItemInfoPending")
        else
          itemFrame.CollectionIcon:SetShown(false);
          itemFrame.CollectionIcon.Icon:SetAtlas(nil);
          itemFrame.CollectionIcon.Text = "";
        end
      else
        itemFrame.CollectionIcon:SetShown(false);
        --itemFrame.CollectionIcon.Icon:SetAtlas(nil);
        itemFrame.CollectionIcon.Text = "";
      end
      
      itemFrame.Icon:SetAlpha(1);
      itemFrame.IconBorder:SetAlpha(1);
    else
      --if itemFrameType == "CollectedCharCantUse" then
      --  itemFrame.CollectionIcon.Icon:SetVertexColor(1,0.8,0);
      --  itemFrame.CollectionIcon.Text = app.GetLocalizedString("CollectedCharCantUse")
      --else
      
      if not app.heritageSets[itemFrame.setID] and not itemFrame.racial then
        itemFrame.CollectionIcon.Icon:SetVertexColor(1,0,0);
        itemFrame.CollectionIcon.Text = app.GetLocalizedString("CollectedNoOtherClassSourceExists")
      --end
      itemFrame.CollectionIcon:SetShown(true);
      itemFrame.CollectionIcon.Icon:SetAtlas("PlayerRaidBlip");
      else
        itemFrame.CollectionIcon:SetShown(false);
        --itemFrame.CollectionIcon.Icon:SetAtlas(nil);
        itemFrame.CollectionIcon.Text = "";
      end
      
      itemFrame.Icon:SetAlpha(0.6);
      itemFrame.IconBorder:SetAlpha(0.5);
    end
    
    local transmogSlot = C_Transmog.GetSlotForInventoryType(itemFrame.invType);
    if ( C_TransmogSets.SetHasNewSourcesForSlot(itemFrame.setID, transmogSlot) ) then
      itemFrame.New:Show();
      itemFrame.New.Anim:Play();
    elseif #SetsFrame.NewVisualIDs > 0 then
      local itemFrameVisID = app.AppID(itemFrame.sourceID, itemFrame.setID, true)--C_TransmogCollection.GetSourceInfo(itemFrame.sourceID).visualID;
      local setNew = false;
      for i = 1,#SetsFrame.NewVisualIDs do
        if SetsFrame.NewVisualIDs[i] == itemFrameVisID then
          setNew = true;
          itemFrame.New:Show();
          itemFrame.New.Anim:Play();
          break;
        end
      end
      if not setNew then
        itemFrame.New:Hide();
        itemFrame.New.Anim:Stop();
      end;
    else
      itemFrame.New:Hide();
      itemFrame.New.Anim:Stop();
    end
  else
    itemFrame.Icon:SetDesaturated(true);
    itemFrame.Icon:SetAlpha(0.3);
    itemFrame.IconBorder:Hide();
    itemFrame.New:Hide();
    if itemFrame.Icon.backdrop then
      itemFrame.Icon.backdrop:Hide();
    end
    
    
    if not app.heritageSets[itemFrame.setID] then
      if itemFrameType == "NotCollectedCharCantGet" then
        itemFrame.CollectionIcon:SetShown(true);
        itemFrame.CollectionIcon.Icon:SetVertexColor(1,0,0);
        itemFrame.CollectionIcon.Icon:SetAtlas("islands-markedarea");
        itemFrame.CollectionIcon.Text = app.GetLocalizedString("NotCollectedNoOtherClassSourceExists")
      elseif itemFrameType == "NotCollectedUpdatePending" then
        itemFrame.CollectionIcon:SetShown(true);
        itemFrame.CollectionIcon.Icon:SetVertexColor(.9,.9,.9);
        itemFrame.CollectionIcon.Icon:SetAtlas("unitframeicon-chromietime");
        itemFrame.CollectionIcon.Text = app.GetLocalizedString("ItemInfoPending")
      else
        itemFrame.CollectionIcon:SetShown(false);
      end
    else
      itemFrame.CollectionIcon:SetShown(false);
    end
  end
end
  
----
--
----
local testCount = 0;
local function DisplaySet(self, givenSetID, force)
  --geterrorhandler()("DisplaySet  ",testCount)
  local setID;
  if givenSetID then
    setID = givenSetID
  else
    setID = SetsFrame.selectedSetID;
  end
  
  if not force and (setID == WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.setID) then return; end
  
  SetsFrame.selectedSetID = setID;

  local setinfo = GetSetByID(setID);
  if not setinfo then return; end
  
	WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:Show();
	WardrobeCollectionFrame.SetsCollectionFrame.Model:Show();

  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.setID = setID;
	WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.Name:SetText(setinfo.name);
	if ( WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.Name:IsTruncated() ) then
		WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.Name:Hide();
		WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LongName:SetText(setinfo.name);
		WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LongName:Show();
	else
		WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.Name:Show();
		WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LongName:Hide();
	end
  if setinfo.note then
    --if setinfo.itemID then
    --  local itemLink = select(2,C_Item.GetItemInfo(setinfo.itemID));
    --  if itemLink then
    --    setinfo.note = app.GetLocalizedString("Item:")..itemLink;
    --    setinfo.itemID = nil;
    --  end
    --end
    if type(setinfo.note) == "table" then
      setinfo.note = app.GetFormattedLabel(setinfo.note[2]);
    end
    if type(setinfo.note) ~= "table" then
      WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.Label:SetText(setinfo.note);
    else
      WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.Label:SetText("");
      WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LabelID = setinfo.note[1];
      WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LabelsetID = setinfo.note[1];
      WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:RegisterEvent("GET_ITEM_INFO_RECEIVED");
    end
  elseif setinfo.tp then
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.Label:SetText(app.GetLocalizedString("TradingPost"));
  elseif setinfo.shop then
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.Label:SetText(app.GetLocalizedString("ShopPromotionSet"));
  else
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.Label:SetText("");
  end
  
  --Set HiddenSetIcon based on hidden status
  if ExS_HiddenSets[CurrArmorType][setID] then
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.HiddenSetButton.backgroundTexture:SetTexCoord(0,.5,0,1);
  else
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.HiddenSetButton.backgroundTexture:SetTexCoord(.5,1,0,1);
  end
  
  --Set FavoriteSetIcon based on favorite status
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.FavoriteSetButton.backgroundTexture:SetDesaturated(not ExS_Favorites[setID]);
  
  local upgradeShown = false;
  if setinfo.grantAsPrecedingVariant then
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.UpgradeIcon:SetShown(true);
    upgradeShown = true;
  else
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.UpgradeIcon:SetShown(false);
  end
  
  local limitedShown = true;
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LimitedSet:Show();
  if (setinfo.requiredFaction ~= nil and not (setinfo.requiredFaction == factionNames.playerFaction or setinfo.requiredFaction == factionNames.playerFactionEnglish)) then
    local atlas;
    if (setinfo.requiredFaction == app.GetLocalizedString("Horde") or setinfo.requiredFaction == "Horde") then
      atlas = "worldquest-icon-horde";
      WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LimitedSet.Text:SetText(ITEM_REQ_HORDE);
    else
      atlas = "worldquest-icon-alliance";
      WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LimitedSet.Text:SetText(ITEM_REQ_ALLIANCE);
    end
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LimitedSet.Icon:SetAtlas(atlas);
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LimitedSet:SetScript("OnEnter", function(self) return; end);
  elseif setinfo.limitedTimeSet then
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LimitedSet.Text:SetText(TRANSMOG_SET_LIMITED_TIME_SET);
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LimitedSet:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
        GameTooltip_SetTitle(GameTooltip, TRANSMOG_SET_LIMITED_TIME_SET_TOOLTIP, NORMAL_FONT_COLOR, true);
        GameTooltip:Show();
      end);
  elseif setinfo.noLongerObtainable then
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LimitedSet.Icon:SetAtlas("transmog-icon-remove");
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LimitedSet.Text:SetText(app.GetLocalizedString("NoLongerObtainable"));
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LimitedSet:SetScript("OnEnter", nil);
  elseif setinfo.neverObtainable then
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LimitedSet.Icon:SetAtlas("transmog-icon-remove");
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LimitedSet.Text:SetText(app.GetLocalizedString("NeverObtainable"));
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LimitedSet:SetScript("OnEnter", nil);
  else
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LimitedSet:Hide();
    limitedShown = false;
  end
  
  if limitedShown then
    if upgradeShown then
      WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LimitedSet:SetPoint("TOPLEFT", WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.UpgradeIcon, "TOPRIGHT", 6, 0);
    else
      WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LimitedSet:SetPoint("TOPLEFT", WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame, "TOPLEFT", 6, -6);
    end
  end
	
	--local newSourceIDs = C_TransmogSets.GetSetNewSources(setID);

	WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.itemFramesPool:ReleaseAll();
	local sortedSources = GetSortedSetSources(setID);
  local buttonSizing = { 37, -floor((#sortedSources - 1) * 37 / 2) };
  
  
    --WardrobeCollectionFrame.SetsCollectionFrame.Model:SetCustomRace(4, 1);
  WardrobeCollectionFrame.SetsCollectionFrame.Model:Undress()
  
  local showRemix = false;
  --if setinfo.expacID == 4 and not ExS_Settings.hideMopRemix then
  --  if app.mopRemixFlag[setID] then
  --    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixIcon:SetShown(true);
  --    showRemix = true;
  --  elseif app.mopItemRemixFlag[setID] then
  --    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixIcon:SetShown(true);
  --  else
  --    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixIcon:SetShown(false);
  --  end
  
  --Show Large Remix Icon in bottom right
  if setinfo.isRemix == 4 or setinfo.hasRemix == 4 then
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixIcon:SetShown(true);
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixLegIcon:SetShown(false);
  elseif setinfo.isRemix == 6 or setinfo.hasRemix == 6 then
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixIcon:SetShown(false);
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixLegIcon:SetShown(true);
  else
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixIcon:SetShown(false);
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixLegIcon:SetShown(false);
  end
  
  local invTypeToSlotSettings = {[2] = 1,--head
                                 [4] = 2,--shoulders
                                 --[5] = 4,--chest
                                 [6] = 4,--chest
                                 [21] = 4,--chest
                                 [20] = 5,--tabard
                                 [7] =  8,--waist
                                 [8] =  9,--legs
                                 [9] =  10,--feet
                                 [10] = 6,--wrist
                                 [11] = 7,--hands
                                 [17] = 3,--back
                                 [5] = 11,--shirt
    };

	for i = 1, #sortedSources do
		local itemFrame = WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.itemFramesPool:Acquire();
    
    itemFrame:SetScript("OnEnter",SetsFrame.AppearanceTooltipOnEnter);
  
    itemFrame.sourceID = sortedSources[i].sourceID;
    --itemFrame.altSourceID = GetAlternateSourceID(setID, itemFrame.sourceID);
		itemFrame.itemID = sortedSources[i].itemID;
    itemFrame.setID = setID;
    if setinfo.raceID ~= nil then itemFrame.racial = true else itemFrame.racial = false end;
		itemFrame.collected = sortedSources[i].collected;
		itemFrame.invType = sortedSources[i].invType;
		itemFrame.invSlot = invTypeToSlotSettings[itemFrame.invType];
    itemFrame.quality = sortedSources[i].quality;
		itemFrame.Icon:SetTexture(C_TransmogCollection.GetSourceIcon(itemFrame.sourceID));
    itemFrame.IconBorder:Hide();
    if setinfo.expansionID == 4 and app.mopItemRemixFlag[setID] and app.mopItemRemixFlag[setID][itemFrame.sourceID] then
      itemFrame.isRemix = 4;
    elseif setinfo.expansionID == 6 and not setinfo.isRemix and app.legionItemRemixFlag[setID] and app.legionItemRemixFlag[setID][itemFrame.sourceID] then
      itemFrame.isRemix = 6;
    else
      itemFrame.isRemix = false;
    end
    
    if itemFrame.CollectionIcon == nil then
      itemFrame.CollectionIcon = CreateFrame("frame", nil, itemFrame);
      itemFrame.CollectionIcon:SetPoint("CENTER",itemFrame,"TOP",0,2);
      itemFrame.CollectionIcon:SetSize(25,25);
      itemFrame.CollectionIcon.Icon = itemFrame.CollectionIcon:CreateTexture(nil, "OVERLAY");
      itemFrame.CollectionIcon.Icon:SetAllPoints();
      itemFrame.CollectionIcon.Icon:SetDrawLayer("OVERLAY", 2);
      itemFrame.CollectionIcon.Text = "";
      
      itemFrame.CollectionIcon:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
                GameTooltip_SetTitle(GameTooltip, self.Text, NORMAL_FONT_COLOR, true);
                GameTooltip:Show();
          end);
      itemFrame.CollectionIcon:SetScript("OnLeave", function(self)
                GameTooltip:Hide();
          end);
    end
    
    if itemFrame.isRemix == 4 then
      if itemFrame.RemixIcon == nil then
        itemFrame.RemixIcon = CreateFrame("frame", nil, itemFrame);
        itemFrame.RemixIcon:SetPoint("CENTER",itemFrame,"BOTTOM",-1,-4);
        itemFrame.RemixIcon:SetSize(25,25);
        itemFrame.RemixIcon.Icon = itemFrame.RemixIcon:CreateTexture(nil, "OVERLAY");
        itemFrame.RemixIcon.Icon:SetAllPoints();
        itemFrame.RemixIcon.Icon:SetDrawLayer("OVERLAY", 2);
        itemFrame.RemixIcon.Icon:SetTexture([[Interface\Addons\ExtendedSets\textures\Remix_icon_vert.tga]]);
        itemFrame.RemixIcon.Icon:SetAlpha(0.9);
        itemFrame.RemixIcon.Icon:SetDesaturation(.4);
        itemFrame.RemixIcon.Text = app.GetLocalizedString("MoPRemixExclusive")
        
        itemFrame.RemixIcon:SetScript("OnEnter", function(self)
                  GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
                  GameTooltip_SetTitle(GameTooltip, self.Text, NORMAL_FONT_COLOR, true);
                  GameTooltip:Show();
            end);
        itemFrame.RemixIcon:SetScript("OnLeave", function(self)
                  GameTooltip:Hide();
            end);
      end
      itemFrame.RemixIcon:SetShown(true);
      if itemFrame.RemixLegIcon then
        itemFrame.RemixLegIcon:SetShown(false);
      end
    elseif itemFrame.isRemix == 6 then
      if itemFrame.RemixLegIcon == nil then
        itemFrame.RemixLegIcon = CreateFrame("frame", nil, itemFrame);
        itemFrame.RemixLegIcon:SetPoint("CENTER",itemFrame,"BOTTOM",-1,-4);
        itemFrame.RemixLegIcon:SetSize(25,25);
        itemFrame.RemixLegIcon.Icon = itemFrame.RemixLegIcon:CreateTexture(nil, "OVERLAY");
        itemFrame.RemixLegIcon.Icon:SetAllPoints();
        itemFrame.RemixLegIcon.Icon:SetDrawLayer("OVERLAY", 2);
        itemFrame.RemixLegIcon.Icon:SetTexture([[Interface\Addons\ExtendedSets\textures\Remix_legion_icon_vert.tga]]);
        itemFrame.RemixLegIcon.Icon:SetAlpha(1.0);
        itemFrame.RemixLegIcon.Icon:SetDesaturation(.4);
        itemFrame.RemixLegIcon.Text = app.GetLocalizedString("LegRemixExclusive")
        
        itemFrame.RemixLegIcon:SetScript("OnEnter", function(self)
                  GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
                  GameTooltip_SetTitle(GameTooltip, self.Text, NORMAL_FONT_COLOR, true);
                  GameTooltip:Show();
            end);
        itemFrame.RemixLegIcon:SetScript("OnLeave", function(self)
                  GameTooltip:Hide();
            end);
      end
      if itemFrame.RemixIcon then
        itemFrame.RemixIcon:SetShown(false);
      end
      itemFrame.RemixLegIcon:SetShown(true);
    else
      if itemFrame.RemixIcon then
        itemFrame.RemixIcon:SetShown(false);
      end
      if itemFrame.RemixLegIcon then
        itemFrame.RemixLegIcon:SetShown(false);
      end
    end
    
    if itemFrame.HiddenSlot == nil and not ExS_Settings.toggleSlotPreview[invTypeToSlotSettings[itemFrame.invType]] then
      itemFrame.HiddenSlot = CreateFrame("frame", nil, itemFrame);
      itemFrame.HiddenSlot:SetPoint("CENTER",itemFrame,"CENTER");
      itemFrame.HiddenSlot:SetSize(25,25);
      itemFrame.HiddenSlot.Icon = itemFrame.HiddenSlot:CreateTexture(nil, "OVERLAY");
      itemFrame.HiddenSlot.Icon:SetAllPoints();
      itemFrame.HiddenSlot.Icon:SetDrawLayer("OVERLAY", 2);
      itemFrame.HiddenSlot.Icon:SetTexture([[Interface\Addons\ExtendedSets\textures\ShowHideIcons.tga]]);
      itemFrame.HiddenSlot.Icon:SetTexCoord(0,.5,0,1);
      itemFrame.HiddenSlot.Icon:SetAlpha(0.9);
      itemFrame.HiddenSlot.Icon:SetDesaturation(.4);
      
      --itemFrame.HiddenSlot:SetScript("OnEnter", function(self)
      --          GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
      --          GameTooltip_SetTitle(GameTooltip, self.Text, NORMAL_FONT_COLOR, true);
      --          GameTooltip:Show();
      --    end);
      --itemFrame.HiddenSlot:SetScript("OnLeave", function(self)
      --          GameTooltip:Hide();
      --    end);
      itemFrame.HiddenSlot:SetShown(false);
    end
    
    itemFrame.hasAlt = nil;
    if HasAlternateSources(setID, itemFrame.sourceID) then
      if itemFrame.AltAppBorder == nil then
        itemFrame.AltAppBorder = itemFrame:CreateTexture(nil, "OVERLAY");
        itemFrame.AltAppBorder:SetPoint("CENTER");
        itemFrame.AltAppBorder:SetSize(34,34);
        itemFrame.AltAppBorder:SetDrawLayer("OVERLAY", 2);
        --itemFrame.AltAppBorder:SetTexture([[Interface\Addons\ExtendedSets\textures\alt_vers_border.tga]]);
        itemFrame.AltAppBorder:SetTexture([[Interface\Addons\ExtendedSets\textures\Alt_icon_corners.tga]]);
        --itemFrame.AltAppBorder:SetTexCoord(0,130/256,0,175/256);
      end
      
      itemFrame.AltAppBorder:Show();
      itemFrame.hasAlt = true;
    elseif itemFrame.AltAppBorder then
      itemFrame.AltAppBorder:Hide();
    end
    
    
    --11.1.7 updated checks
    if sortedSources[i].updatePending then
      if sortedSources[i].collected then
        itemFrame.itemFrameType = "CollectedUpdatePending";
      else
        itemFrame.itemFrameType = "NotCollectedUpdatePending";
      end
    elseif sortedSources[i].notCollected then
      if sortedSources[i].sourceExistsWithoutClassRestriction then
        itemFrame.itemFrameType = "NotCollected";
      else
        itemFrame.itemFrameType = "NotCollectedCharCantGet";
      end
    elseif sortedSources[i].collectedNoRestriction then
      itemFrame.itemFrameType = "Collected";
    elseif sortedSources[i].collectedRestrictYesClassless then
      itemFrame.itemFrameType = "OtherClassCanCollect";
    elseif sortedSources[i].collectedRestrictNoClassless then
      itemFrame.itemFrameType = "CollectedCharCantGet";
    else
      itemFrame.itemFrameType = "Collected";
    end
      
      
      
      
      
      
    --elseif ( sortedSources[i].collected ) then
    --  if sortedSources[i].isCollectedChar then
    --    if sortedSources[i].otherClassCanCollect then
    --      itemFrame.itemFrameType = "OtherClassCanCollect";
    --    else
    --      itemFrame.itemFrameType = "Collected";
    --    end
    --  else
    --    if sortedSources[i].canCharCollectIt then
    --      itemFrame.itemFrameType = "CollectedCharCantUse";
    --    else
    --      itemFrame.itemFrameType = "CollectedCharCantGet";
    --    end
    --  end
		--else
    --  if (not sortedSources[i].canCharCollectIt) then
    --    itemFrame.itemFrameType = "NotCollectedCharCantGet";
    --  else
    --    itemFrame.itemFrameType = "NotCollected";
    --  end
    --end
    HandleItemFrames(itemFrame, false);
    
    itemFrame:SetScript("OnMouseDown", SetsFrame.ExS_SetSources_OnMouseDown);
		itemFrame:SetPoint("TOP", WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame, "TOP", buttonSizing[2] + (i - 1) * buttonSizing[1], -94);
		itemFrame:Show();
    
    
    if ExS_Settings.toggleSlotPreview[invTypeToSlotSettings[itemFrame.invType]] then
      WardrobeCollectionFrame.SetsCollectionFrame.Model:TryOn(itemFrame.sourceID);
      if itemFrame.HiddenSlot then itemFrame.HiddenSlot:Hide() end
    else
      itemFrame.HiddenSlot:Show();
      itemFrame.Icon:SetDesaturated(true);
      itemFrame.Icon:SetAlpha(0.3);
    end
	end

	-- variant sets
	local variantSets = GetVariantSets(setID)
	if ( #variantSets <= 1 )  then
		WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.VariantSetsDropdown:Hide();
    SetsFrame.UpdateExtraButtons();
	else
		WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.VariantSetsDropdown:Show();
    if setinfo.description == nil then
      WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.VariantSetsDropdown:OverrideText(setinfo.name);
    else
      WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.VariantSetsDropdown:OverrideText(setinfo.description);
    end
    SetsFrame.UpdateExtraButtons();
	end
  
  if app.devMode then
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devExpac:SetText("Expac: "..setinfo.expansionID);
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devPatch:SetText("Patch: "..setinfo.patchID);
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devSetID:SetText("SetID: "..setinfo.setID);
    
    if app.devModeNoisy then
      if setinfo.setID < app.expandedID then
        local addedAppCount = 0;
        local addedAppStr = "";
        local allApps = C_TransmogSets.GetAllSourceIDs(setinfo.setID);
        if allApps then
          for i=1,#allApps do
            local appID = app.AppID(allApps[i]);--C_TransmogCollection.GetSourceInfo(allApps[i]).visualID
            if not app.FindSetIDByAppID(appID) then
              addedAppCount = addedAppCount + 1;
              addedAppStr = addedAppStr..allApps[i]..", ";
            end
          end
        end
        WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devAddAppNum:SetText("Add App Num: "..addedAppCount);
        WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devAddAppStr:SetText("Add App Str: "..addedAppStr);
      else
        WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devAddAppNum:SetText("Add App Num: EXTENDED_SET");
        WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devAddAppStr:SetText("Add App Str: EXTENDED_SET");
      end
    else
      WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devAddAppNum:SetText("Add App Num: NOT_NOISY");
      WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devAddAppStr:SetText("Add App Str: NOT_NOISY");
    end
  end
end


--Helper function for checking if the search value is related to the given set.
local function SearchValueFound(set, searchValue)
  local start, _ = string.find(string.lower(set.name), searchValue);
  if start ~= nil then return true; end
  
  if set.label then
    start, _ = string.find(string.lower(set.label), searchValue);
    if start ~= nil then return true; end
  end
  
  local varSets = GetVariantSets(set.setID, false);
  
  for id,varSet in pairs(varSets) do
    start, _ = string.find(string.lower(varSet.name), searchValue);
    if start ~= nil then return true; end
  end
  
  return false;
end

local ignoreSearch = true;--don't update search when it first loads
local oldSearchValue = "";
--Update the list of sets based on the current search parameter (searching the name and source of the set).
local function OnSearchUpdate()
  if ignoreSearch then ignoreSearch = false; return; end --don't update search when it first loads

  local searchValue = string.lower(WardrobeCollectionFrameSearchBox:GetText());
  
  local updateSearchValueStart = string.find(searchValue, oldSearchValue);
  
  if    (updateSearchValueStart == 1 and strlen(oldSearchValue) < strlen(searchValue)) then
    for i = #BaseList, 1, -1 do
      if not SearchValueFound(BaseList[i], searchValue) then
        table.remove(BaseList, i);
      end
    end
    
  else
    wipe(BaseList);
    
    for _, baseSet in pairs(BaseSets) do
      if SearchValueFound(baseSet, searchValue) then
        table.insert(BaseList, baseSet);
      end
    end
    
    app.SortSets(BaseList, false);
  end
  
  oldSearchValue = searchValue;
  
  --SetsFrame.ExS_ScrollFrame_Update();
  
  if #BaseList > 0 then --Can happen if you set filters in a way to make an empty list.
    SetsFrame.ScrollToOffset(1, true, true);
    WardrobeCollectionFrame.SetsCollectionFrame:Refresh();
  else
    SetsFrame.ExS_ScrollFrame_Update();
  end
end

-- Hide the current set if it is set to hidden (and show hidden sets option isn't checked)
local function HideSet(setID)
  if ExS_Settings.showHiddenSets then
    --if show sets, update the hide button to show its current show/hide state
    --note: not is because we are updating the button before updating the save show/hide state of the set
    if not ExS_HiddenSets[CurrArmorType][setID] then
      WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.HiddenSetButton.backgroundTexture:SetTexCoord(0,.5,0,1);
      GameTooltip_SetTitle(GameTooltip, app.GetLocalizedString("ShowSet"), NORMAL_FONT_COLOR, true);
      if ExS_Settings.disableHideSetButton then
        GameTooltip_AddErrorLine(GameTooltip, ADDON_DISABLED);
      end
    else
      WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.HiddenSetButton.backgroundTexture:SetTexCoord(.5,1,0,1);
      GameTooltip_SetTitle(GameTooltip, app.GetLocalizedString("HideSet"), NORMAL_FONT_COLOR, true);
      if ExS_Settings.disableHideSetButton then
        GameTooltip_AddErrorLine(GameTooltip, ADDON_DISABLED);
      end
    end
  else
    ExS_Settings.showHiddenSets = true;
    --else we are hiding sets, find the next best set to show
    local variants = GetVariantSets(GetBaseSetID(setID), true);
    local nextInBaseList = false;
    --if there is another variant, 
    if #variants > 1 then
      for i = 1, #variants do
        if variants[i].setID == setID then
          --after the variant is found, look down the list for a new variant to show
          local foundSet = false;
          if i < #variants then 
            for j = i + 1, #variants do
              if not ExS_HiddenSets[CurrArmorType][variants[j].setID] then
                foundSet = true;
                DisplaySet(nil, variants[j].setID);
                break;
              end
            end
          end
          --if still not found then look up the list for a new variant to show
          if not foundSet and i > 1 then
            for j = i - 1, 1, -1 do
              if not ExS_HiddenSets[CurrArmorType][variants[j].setID] then
                foundSet = true;
                DisplaySet(nil, variants[j].setID);
                break;
              end
            end
          end
          
          --if still no variant is found, then we need to move to a different set
          if not foundSet then
            nextInBaseList = true;
          end
          break;
        end
      end
    else
      nextInBaseList = true;
    end
    
    --get the next best set from the baselist
    if nextInBaseList and #BaseList > 1 then
      local baseSetID = GetBaseSetID(setID);
      for i = 1, #BaseList do
        if BaseList[i].setID == baseSetID then
          --once found, if we are not at the end of the list, use next set, otherwise the previous set.
          if i < #BaseList then
            DisplaySet(nil, BaseList[i+1].setID);
          else
            DisplaySet(nil, BaseList[i-1].setID);
          end
          table.remove(BaseList, i);
          SetsFrame.ExS_ScrollFrame_Update();
          break;
        end
      end
    end
    ExS_Settings.showHiddenSets = false;
  end
end

----
--Fill in the variant sets dropdown when it is opened.
----
local function OpenVariantSetsDropDown(owner, root)
	local selectedSetID = SetsFrame.selectedSetID;
  
	if ( not selectedSetID ) then
		return;
	end
  
	local baseSetID = GetBaseSetID(selectedSetID);
  
  local prevClass = 0;
	local variantSets = GetVariantSets(baseSetID, true);
  
	for i = 1, #variantSets do
    --Create class title if needed
    if prevClass ~= variantSets[i].classMask then--and ClassNameLookupMask[variantSets[i].classMask] then
      if ClassNameLookupMask[variantSets[i].classMask] then
        root:CreateTitle(GetColoredClassNameString(variantSets[i].classMask));

        prevClass = variantSets[i].classMask;
      elseif ArmorTypeRadioIsChecked[5] then
        root:CreateTitle(ClassNameMask[variantSets[i].classMask]);

        prevClass = variantSets[i].classMask;
      end
    end
      
    --Get Counts and Count color
		local numSourcesCollected, numSourcesTotal, numUsable = GetSetSourceCounts(variantSets[i].setID);
		local colorCode = app.colors.GREEN_FONT_COLOR_CODE;
    
    if numUsable < numSourcesCollected then
      colorCode = "|cffc8520f";
		elseif ( numSourcesCollected == numSourcesTotal ) then
			colorCode = NORMAL_FONT_COLOR_CODE;
		elseif ( numSourcesCollected == 0 ) then
			colorCode = GRAY_FONT_COLOR_CODE;
		end
    
    --Decide name/desc, color it for faction
    local desc = variantSets[i].description;
    if desc == nil then
      desc = variantSets[i].name;
    end
    if variantSets[i].requiredFaction ~= nil then
      desc = GetFactionColoredString(desc, variantSets[i].requiredFaction)
      
      --local atlas;
      --if (variantSets[i].requiredFaction == app.GetLocalizedString("Horde") or variantSets[i].requiredFaction == "Horde") then
      --  atlas = "worldquest-icon-horde";
      --else
      --  atlas = "worldquest-icon-alliance";
      --end
      --desc = "|A:"..atlas..":12:12:0:-1|a "..desc;
    end
    
    --create radio button
    root:CreateRadio(format(ITEM_SET_NAME, desc..colorCode, numSourcesCollected, numSourcesTotal),
        function(set) return set.setID == selectedSetID end,
        function(set) SetsFrame.SelectSet(set.setID, true); end,
        variantSets[i]
      )
	end
end

--Interpolate between two colors.
--[[ Depricated. Only needed to use this to go from Red->Green, so simplifying to a pre-built solution.
local function MergeColors(color1, color2, t)
  if t == 1 then
    return color2;
  elseif t == 0 then
    return color1;
  end

  local Cmax = max(color1.r, color1.g, color1.b);
  local Cmin = min(color1.r, color1.g, color1.b);
  local delta = Cmax - Cmin;
  
  local hue1;
  if delta == 0 then hue1 = 0;
  elseif Cmax == color1.r then
    hue1 = (((color1.g - color1.b) / delta));
  elseif Cmax == color1.g then
    hue1 = (((color1.b - color1.r) / delta) + 2);
  elseif Cmax == color1.b then
    hue1 = (((color1.r - color1.g) / delta) + 4);
  end
  if hue1 < 0 then hue1 = hue1 + 6; end
  local sat1 = 0;
  if Cmax ~= 0 then sat1 = delta / Cmax; end
  local val1 = Cmax;
  
  Cmax = max(color2.r, color2.g, color2.b);
  Cmin = min(color2.r, color2.g, color2.b);
  delta = Cmax - Cmin;
  
  local hue2;
  if delta == 0 then hue1 = 0;
  elseif Cmax == color2.r then
    hue2 = (((color2.g - color2.b) / delta));
  elseif Cmax == color2.g then
    hue2 = (((color2.b - color2.r) / delta) + 2);
  elseif Cmax == color2.b then
    hue2 = (((color2.r - color2.g) / delta) + 4);
  end
  if hue2 < 0 then hue2 = hue2 + 6; end
  local sat2 = 0;
  if Cmax ~= 0 then sat2 = delta / Cmax; end
  local val2 = Cmax;
    
  local angle = ((hue2 - hue1) + 3) % 6 - 3;
  
  local hue = hue1 + (angle * t) % 6;
  local sat = sat1 * (1.0 - t) + sat2 * t;
  local val = val1 * (1.0 - t) + val2 * t;
  
  local i = floor(hue);
  local f = hue - i;
  local p = val * (1 - sat);
  local q = val * (1 - sat * f);
  local t = val * (1 - sat * (1 - f));
  
  local retColor = {};
  if i == 0 then
    retColor.r = val;
    retColor.g = t;
    retColor.b = p;
  elseif i == 1 then
    retColor.r = q;
    retColor.g = val;
    retColor.b = p;
  elseif i == 2 then
    retColor.r = p;
    retColor.g = val;
    retColor.b = t;
  elseif i == 3 then
    retColor.r = p;
    retColor.g = q;
    retColor.b = val;
  elseif i == 4 then
    retColor.r = t;
    retColor.g = p;
    retColor.b = val;
  else
    retColor.r = val;
    retColor.g = p;
    retColor.b = q;
  end
  return retColor;
end]]
app.MergeColors = function(percent)
  if percent <= 0 then
    return app.colors.GRAY_BAR_COLOR;
  elseif percent >= 1 then
    --return {r = .25, g = .75, b = .25};
    return app.colors.BLUE_BAR_COLOR;
  elseif percent <= 0.1 then
    return app.colors.PERC[1]--{r = .8, g = .2, b = .08};
  elseif percent <= 0.2 then
    return app.colors.PERC[2]--{r = .75, g = .26, b = .10};
  elseif percent <= 0.3 then
    return app.colors.PERC[3]--{r = .69, g = .31, b = .11};
  elseif percent <= 0.4 then
    return app.colors.PERC[4]--{r = .64, g = .37, b = .13};
  elseif percent <= 0.5 then
    return app.colors.PERC[5]--{r = .58, g = .42, b = .15};
  elseif percent <= 0.6 then
    return app.colors.PERC[6]--{r = .53, g = .48, b = .17};
  elseif percent <= 0.7 then
    return app.colors.PERC[7]--{r = .47, g = .53, b = .18};
  elseif percent <= 0.8 then
    return app.colors.PERC[8]--{r = .42, g = .59, b = .20};
  elseif percent <= 0.9 then
    return app.colors.PERC[9]--{r = .36, g = .64, b = .22};
  elseif percent < 1 then
    return app.colors.PERC[10]--{r = .31, g = .70, b = .23};
  end
end

--Sets the Progress Bar at the top of the sets window.
local function UpdateProgressBar()
  CalculateCount();
	
	WardrobeCollectionFrame.progressBar:SetMinMaxValues(0, setStats.numberSets);
  WardrobeCollectionFrame.progressBar:SetValue(setStats.numberCollected);
	WardrobeCollectionFrame.progressBar.text:SetFormattedText(HEIRLOOMS_PROGRESS_FORMAT, setStats.numberCollected, setStats.numberSets);
  local percent = setStats.numberCollected / setStats.numberSets;
  
  local color = app.MergeColors(percent);
  WardrobeCollectionFrame.progressBar:SetStatusBarColor(color.r, color.g, color.b);
end

-----------------------------------------------------------------------------------------------------------
  --Set Map/List/Hash Creation/Management--
-----------------------------------------------------------------------------------------------------------

--Fills in the Class Name (localized) and the Index (for reading into the class masks map).
local function SetClassIDs(armorType)
	local localizedClass, _, classInd = UnitClass('player');
  if armorType then
    if armorType < 5 then
      if armorType == ClassArmorType[classInd] then
        ClassName = localizedClass;
        ClassIndex = classInd;
        return;
      end
    
      for i,j in pairs(ClassArmorType) do
        if j == armorType then ClassName, _, ClassIndex = GetClassInfo(i); break; end
      end
    else
      for i,j in pairs(ClassArmorMask) do
        local found = false;
        for a,b in pairs(j) do
          if ExS_Settings.customArmorType[b] then
            ClassName, _, ClassIndex = GetClassInfo(i);
            found = true;
            break;
          end
        end
        if found then break; end
      end
    end
  else
    ClassName = localizedClass;
    ClassIndex = classInd;
    _,_,currentRaceID = UnitRace('player');
  end
end

local function ClearSets()
  SetsFrame.alreadyFilled = false;
  --wipe(BaseList);
  BaseList = table.create(baseListEstSize)--{};
  --wipe(BaseSets);
  BaseSets = table.create(baseListEstSize)--{};
  --wipe(BaseSetsPvPFlag);
  --BaseSetsPvPFlag = table.create(baseListEstSize*5)--{};
  --wipe(BaseSetsData);
  BaseSetsData = table.create(baseListEstSize)--{};
  --wipe(VariantSets);
  VariantSets = table.create(baseListEstSize)--{};
  --wipe(VariantSetsIDs);
  VariantSetsIDs = table.create(baseListEstSize*5)--{};
  --wipe(NotUsedSets);
  NotUsedSets = table.create(baseListEstSize*10)--{};
  --wipe(BaseListLabels);
  BaseListLabels = table.create(baseListEstSize)--{};
  
  RunNextFrame(function() collectgarbage() end);
end

--local prevTime = 0;
--local function timeTest(doPrint, outputName)
--  local newTime = debugprofilestop();
--  if doPrint then
--    print(outputName,": ",newTime - prevTime);
--  end
--  local diff = newTime - prevTime;
--  prevTime = newTime;
--  return diff;
--end

local function InitializeSets(armorType, force, keepLabel)
  if (not force) and armorType and ArmorTypeRadioIsChecked[armorType] then return; end
    
  local label;
  if keepLabel and #BaseList > 0 then
    label = VariantSets[VariantSetsIDs[ExS_ScrollFrame.selectedSetID]][1].label;
  end
  ExS_ScrollFrame.selectedSetID = nil;

  ClearSets();
  
  SetClassIDs(armorType);
  if not armorType then
    if ExS_Settings.customArmorTypeLastSet then
      armorType = 5;
    else
      armorType = ClassArmorType[ClassIndex];
    end
  end
  
  for i=1,5 do
    ArmorTypeRadioIsChecked[i] = false;
    if i == armorType then
      ArmorTypeRadioIsChecked[i] = true;
      CurrArmorType = i;
    end
  end
  
  ExS_Settings.customArmorTypeLastSet = CurrArmorType == 5;
  
  SetsFrame.FillSetMaps();
  if app.devMode then print("BaseListSize: ",#BaseList) end
  
  local scrollMax = max(#BaseList - ExS_ButtonCount +1, ExS_ButtonCount);
  ExS_ScrollFrame.scrollBar:SetMinMaxValues(1, scrollMax);
	ExS_ScrollFrame.range = max(#BaseList,1);
  ExS_ScrollFrame.scrollBar:SetVisibleExtentPercentage(min(1/(#BaseList-ExS_ButtonCount),1));
  ExS_ScrollFrame.scrollBar:SetPanExtentPercentage(min(1/(#BaseList-ExS_ButtonCount),1));
  
  local offset = 1;
  if keepLabel and #BaseList > 0 and label then
    for i=1,#BaseList do
      if BaseList[i].label == label then
        offset = i;
        break;
      end
    end
  end
  
  SetsFrame.ScrollToOffset(offset, true, true);
  UpdateProgressBar();
  
  local hiddenCount = 0;
  for a,b in pairs(ExS_HiddenSets[CurrArmorType]) do
    hiddenCount = hiddenCount + 1;
  end
  WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Text:SetText(hiddenCount);
  
  C_TransmogCollection.ClearSearch(1);
  C_TransmogCollection.ClearSearch(2);
  C_TransmogCollection.ClearSearch(3);
  --WardrobeCollectionFrame.FilterButton:Hide();
end

local function AddToVarSets(set, baseSetID)
  if not VariantSets[baseSetID] then
    VariantSets[baseSetID] = {};
  end
  
  set.baseSetID = baseSetID;
  tinsert(VariantSets[baseSetID], set)
  VariantSetsIDs[set.setID] = baseSetID;
end
local function MoveVarSetsIntoNewBase(set, newBaseID)
  if not VariantSets[newBaseID] then
    VariantSets[newBaseID] = {};
  end
  
  local baseID = set.baseSetID;
  --if not baseID then baseID = set.setID; end
  
  if VariantSets[baseID] then
    for i=1,#VariantSets[baseID] do
      tinsert(VariantSets[newBaseID], VariantSets[baseID][i]);
      VariantSetsIDs[VariantSets[baseID][i].setID] = newBaseID;
      VariantSets[baseID][i].baseSetID = newBaseID;
    end
  end
  if VariantSets[set.setID] then
    for i=1,#VariantSets[set.setID] do
      tinsert(VariantSets[newBaseID], VariantSets[set.setID][i]);
      VariantSetsIDs[VariantSets[set.setID][i].setID] = newBaseID;
      VariantSets[set.setID][i].baseSetID = newBaseID;
    end
  end
  
  set.baseSetID = newBaseID;
  VariantSets[baseID] = nil;
  VariantSets[set.setID] = nil;
end

app.CheckSetActiveMonth = function(setMonth)
  if type(setMonth) == "table" then
    for i=1,#setMonth do
      if setMonth[i] == month then
        return true;
      end
    end
    return false;
  else
    return setMonth == month;
  end
end

--Sort the given set.
local function SortSets(sets, reverseUIOrder)
	local comparison = function(set1, set2)
    if set1 == nil then
      if set2 ~= nil then return false; end
      if set2 == nil then return; end
    end
    if set2 == nil then return true; end
		local groupFavorite1 = false; if set1.favoriteSetID or IsFavorite(set1.setID) then groupFavorite1 = true; end;
		local groupFavorite2 = false; if set2.favoriteSetID or IsFavorite(set2.setID) then groupFavorite2 = true; end;
		if ( groupFavorite1 ~= groupFavorite2 ) then
			return groupFavorite1;
		end
    
    if app.heritageSets[set1.setID] ~= nil and app.heritageSets[set2.setID] == nil then return true; end
    if app.heritageSets[set2.setID] ~= nil and app.heritageSets[set1.setID] == nil then return false; end
    
    if ExS_Settings.sortHolidaysFirst then
      local isSet1HolidayActive = app.CheckSetActiveMonth(set1.holiday);
      local isSet2HolidayActive = app.CheckSetActiveMonth(set2.holiday);
      if isSet1HolidayActive ~= isSet2HolidayActive then
        if isSet1HolidayActive then
          return true;
        else
          return false;
        end
      end
    end
    
    local set1patchID = 0;
    if VariantSets[set1.baseSetID] == nil then
      set1patchID = set1.patchID;
    else
      for i = 1, #VariantSets[set1.baseSetID] do
        if VariantSets[set1.baseSetID][i].patchID > set1patchID then
          set1patchID = VariantSets[set1.baseSetID][i].patchID;
        end
      end
    end
    local set2patchID = 0;
    if VariantSets[set2.baseSetID] == nil then
      set2patchID = set2.patchID;
    else
      for i = 1, #VariantSets[set2.baseSetID] do
        if VariantSets[set2.baseSetID][i].patchID > set2patchID then
          set2patchID = VariantSets[set2.baseSetID][i].patchID;
        end
      end
    end
    
		if ( set1patchID ~= set2patchID ) then
			return set1patchID > set2patchID;
		end
    
		if ( set1.uiOrder ~= set2.uiOrder ) then
			if ( reverseUIOrder ) then
				return set1.uiOrder < set2.uiOrder;
			else
				return set1.uiOrder > set2.uiOrder;
			end
		end
    
		return set1.setID > set2.setID;
	end
  

  if app.devColor then
    local colorComp = function(set1, set2)
        if set1.expansionID ~= set2.expansionID then
          return set1.expansionID > set2.expansionID;
        end
        return set1.setID > set2.setID;
      end
      
    table.sort(sets, colorComp)
  else
    table.sort(sets, comparison);
  end
end

--Removes sets from baselist if they and all their varients are flagged to be hidden
local function RemoveHiddenSetsFromBaseList()
  for i=#BaseList, 1, -1 do
    if ExS_HiddenSets[CurrArmorType][BaseList[i].setID] then
      local variantSets = GetVariantSets(BaseList[i].setID);
      local removeFromList = true;
      for j = 1, #variantSets do
        if not ExS_HiddenSets[CurrArmorType][variantSets[j].setID] then
          removeFromList = false;
          break;
        end
      end
      if removeFromList then
        table.remove(BaseList, i);
      end
    end
  end
  SetsFrame.ScrollToSet(ExS_ScrollFrame.selectedSetID);
  --SetsFrame.ExS_ScrollFrame_Update();
end

--Check for if the set shouldn't be used in the collections window.
local setsToHide = {[1822] = true, -- BfA Brawler's Garb (horde and alliance versions)
                    [1823] = true, -- BfA Brawler's Garb (horde and alliance versions)
                    [1902] = true, -- Renowned Explorer's Attire
                    [2485] = true, -- The extra Dracthyr Battlegear that showed for all armor weights
                    [2742] = true, --DF dup Primal Elements green set(cloth)
                    [2746] = true, --DF dup Primal Elements green set(leather)
                    [2744] = true, --DF dup Primal Elements green set(mail)
                    [2748] = true, --DF dup Primal Elements green set(plate)
                    [4136] = true, --TBC: Dungeon Plate Silver (like...why..?)
                    [4131] = true, --TBC: Dungeon Mail Purple (like...why..?)
                    [4128] = true, --TBC: Dungeon Leather Purple (like...why..?)
                    [1450] = true, --Trial of Style cloth duplicate with new Blizz TBC Dungeon
                    [2677] = true, --trading post void-bound plate
                    [2676] = true, --trading post void-bound mail
                    [2660] = true, --trading post void-bound leather
                    [2659] = true, --trading post void-bound cloth
                    [5246] = true, --phase diving shoulders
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
                    
                    [4439] = true, --blank Barkbinds of teh Archdruid's Nightmare
  };
  
--Function to check if the set can be displayed with the current class and filters.
local function UseSet(data)
  if app.devMode and not AllClassMasks[data.classMask] then print("ClassMask Error: ",data.setID,": ",data.name,"  ",data.classMask) end
  -- If this is a set to hide, don't display it.
  --if setsToHide[data.setID] then return false; end
  
  if app.devColor then
    if not app.CheckIfSetHasColors(data.setID, true) then
      if app.heritageSets[data.setID] ~= nil then
        local race;
        if type(app.heritageSets[data.setID]) == "number" then
          race = app.heritageSets[data.setID];
        else
          for a,b in pairs(app.heritageSets[data.setID]) do
            race = a;
            break;
          end
        end
        data.label = app.GetLocalizedString("HeritageArmor")..": "..C_CreatureInfo.GetRaceInfo(race).raceName;
      else
        data.label = (data.label or "nil")..": "..data.setID;
      end
      app.devColorCount[data.expansionID+1] = app.devColorCount[data.expansionID+1]+1;
      return true;
    else
      return false;
    end
  end
  
  -- If we are only showing Raid Sets, hide everything else.
  if ExS_Settings.showOnlyRaidSets then
    if app.isRaidSet[data.expansionID+1] then
      if not app.isRaidSet[data.expansionID+1][data.setID] then return false; end
    else
      return false;
    end
  end
  -- If it is a Heritage set, show/hide if for current race.
  if app.heritageSets[data.setID] ~= nil then
    if type(app.heritageSets[data.setID]) == "number" then
      if app.heritageSets[data.setID] == currentRaceID then
        if data.isRemix ~= 6 or not ExS_Settings.hideLegionRemix or IsSetCompleted(data.setID,data) then
          if CurrArmorType == 5 and not ExS_Settings.customArmorType[-1] then
            return false;
          else
            data.label = app.GetLocalizedString("HeritageArmor")
            return true;
          end
        else
          return false;
        end
      else
        return false;
      end
    else
      if app.heritageSets[data.setID][currentRaceID] then
        if data.isRemix ~= 6 or not ExS_Settings.hideLegionRemix or IsSetCompleted(data.setID,data) then
          if CurrArmorType == 5 and not ExS_Settings.customArmorType[-1] then
            return false;
          else
            data.label = app.GetLocalizedString("HeritageArmor")
            return true;
          end
        end
      else
        return false;
      end
    end
  end
  if data.raceID then
    if type(data.raceID) == "number" then
      if data.raceID == currentRaceID then
        if CurrArmorType == 5 and not ExS_Settings.customArmorType[-1] then
          return false;
        else
          return true;
        end
      else
        return false;
      end
    else
      if data.raceID[currentRaceID] then
        if CurrArmorType == 5 and not ExS_Settings.customArmorType[-1] then
          return false;
        else
          return true;
        end
      else
        return false;
      end
    end
  end
  
  -- If this the other faction and we are not showing other faction, don't display it.
  if data.requiredFaction ~= nil and not (data.requiredFaction == factionNames.playerFaction or data.requiredFaction == factionNames.playerFactionEnglish) and (ExS_Settings.displayOtherFaction == false) then return false; end
  -- If this is from an expansion that is hidden, don't show it.
  if data.expansionID ~= 100 and (ExS_Settings.expansionToggles[data.expansionID + 1] ~= nil and not ExS_Settings.expansionToggles[data.expansionID + 1]) then return false; end
  -- If we are hiding partial sets, don't show it
  if data.incomplete and ExS_Settings.hideIncomplete then return false end
  -- If we are hiding no longer obtainable and this set applies, don't show it.
  if data.neverObtainable and ExS_Settings.hideNeverObtainableArmor then return false; end
  -- If we are hiding no longer obtainable and this set applies, don't show it.
  if (data.noLongerObtainable and ExS_Settings.hideNoLongerObtainable and not IsSetCompleted(data.setID,data)) then return false; end
  -- If we are hiding trading post sets, don't show it.
  if (data.tp and ExS_Settings.hideTradingPost and not IsSetCompleted(data.setID,data)) then return false; end
  -- If we are hiding shop sets, don't show it.
  if (data.shop and ExS_Settings.hideShopsets and not IsSetCompleted(data.setID,data)) then return false; end
  -- If we are hiding Mop Remix, don't show it.
  if (data.isRemix == 4 and ExS_Settings.hideMopRemix and not app.shouldUseMopRemix(data)) then return false; end
  -- If we are hiding Mop Remix, don't show it.
  if (data.isRemix == 6 and ExS_Settings.hideLegionRemix and not app.shouldUseLegionRemix(data)) then return false; end

  
  -- Check for correct class. (Or corect weight if displayOnlyMyClass is not checked)
  if CurrArmorType ~= 5 then
    if data.classMask ~= 0 and ClassIndex then
      local ClassArmors;
      
      if ExS_Settings.displayOnlyMyClass then
        ClassArmors = ClassArmorMask[ClassIndex];
      else
        ClassArmors = app.ClassMaskMap[ClassIndex];
      end
      
      local classCorrect = false;
      for i = 1, #ClassArmors do
        if data.classMask == ClassArmors[i] then
          classCorrect = true;
          break;
        end
      end
      if not classCorrect then return false; end
    end
  elseif not ExS_Settings.customArmorType[data.classMask] then
    return false;
  end
  
  -- Show/Hide based on PvP/PvE filters.
  if data.pvp and not C_TransmogSets.GetBaseSetsFilter(LE_TRANSMOG_SET_FILTER_PVP) then
    return false;
  elseif not data.pvp and not C_TransmogSets.GetBaseSetsFilter(LE_TRANSMOG_SET_FILTER_PVE) then
    return false;
  end
  
  
  
  --if data.description ~= nil then
  --  if (not C_TransmogSets.GetBaseSetsFilter(LE_TRANSMOG_SET_FILTER_PVP) or not C_TransmogSets.GetBaseSetsFilter(LE_TRANSMOG_SET_FILTER_PVE)) then
  --    --local dataDescription = data.description;
  --    --if (string.sub(data.description,1,1) == "|") then
  --    --  dataDescription = string.sub(data.description, 12, -3)
  --    --end
  --    --local isPvP = pvpDescriptions[data.description] or false;    
  --    if (
  --              (data.pvp and not C_TransmogSets.GetBaseSetsFilter(LE_TRANSMOG_SET_FILTER_PVP) ) or
  --              (not data.pvp and not C_TransmogSets.GetBaseSetsFilter(LE_TRANSMOG_SET_FILTER_PVE) )
  --       ) then
  --        return false;
  --    end
  --  end
  --elseif not C_TransmogSets.GetBaseSetsFilter(LE_TRANSMOG_SET_FILTER_PVE) then
  --  return false;
  --end
  
  -- Show/Hide based on collection filters.
  if not C_TransmogSets.GetBaseSetsFilter(LE_TRANSMOG_SET_FILTER_COLLECTED) or not C_TransmogSets.GetBaseSetsFilter(LE_TRANSMOG_SET_FILTER_UNCOLLECTED) then
    local setSourceData = GetSetSourceData(data.setID, data.sources, true)
    
    if not ((setSourceData.collected and C_TransmogSets.GetBaseSetsFilter(LE_TRANSMOG_SET_FILTER_COLLECTED)) or
       (not setSourceData.collected and C_TransmogSets.GetBaseSetsFilter(LE_TRANSMOG_SET_FILTER_UNCOLLECTED))) then
       return false;
    end
  end
  
  return true;
end

--local function CombineIntoSpecial(setID)
--  local setsToCombine = {
--        --1903, -- Wendigo Woolies
--        1913, -- Vestments of the Eternal Traveler
--        1914, -- Sprite Darter's Wings
--        2200, -- Celestial Observer's Ensemble
--        2482, -- Fireplume Regalia
--        3085, -- High Scholar's Arcana
--        2857, -- Waveborne Diplomat's Regalia
--    };
--    
--  for i = 1, #setsToCombine do
--    if setID == setsToCombine[i] then
--      return true;
--    end
--  end
--  return false;
--end

--table for adding labels to sets that blizzard left without a label.
local setsCustomLabels = {
  [2481] = app.GetLocalizedString("LabelBelfPaladin"),--"Blood Elf Paladin",
  [2292] = app.GetLocalizedString("LabelTWLegion"),--"Timewalking (Legion)",
  [2484] = app.GetLocalizedString("LabelDarkRanger"),--"Dark Ranger",
  [891] = app.GetLocalizedString("LabelNaxxClassic"),--"Naxxramas (Classic)",
  [924] = app.GetLocalizedString("LabelNaxxClassic"),--"Naxxramas (Classic)",
  [907] = app.GetLocalizedString("LabelNaxxClassic"),--"Naxxramas (Classic)",
  [355] = app.GetLocalizedString("LabelNaxxClassic"),--"Naxxramas (Classic)",
  [865] = app.GetLocalizedString("LabelNaxxClassic"),--"Naxxramas (Classic)",
  [873] = app.GetLocalizedString("LabelNaxxClassic"),--"Naxxramas (Classic)",
  [914] = app.GetLocalizedString("LabelNaxxClassic"),--"Naxxramas (Classic)",
  [850] = app.GetLocalizedString("LabelNaxxClassic"),--"Naxxramas (Classic)",
  [899] = app.GetLocalizedString("LabelNaxxClassic"),--"Naxxramas (Classic)",
  [3306] = app.GetLocalizedString("TradingPost"),
  [1529] = app.GetLocalizedString("LabelTBCDungeonSet2"),--"Dungeon (BC)(Set 2)",
  [2669] = app.GetLocalizedString("WatchmansGarb"),
}
app.setsCustomLabels = setsCustomLabels;
local setsFlagTP = {
  [3487] = true,
  [2320] = true, --Fel-Automaton Exoplate
  [2321] = true, --Vestment of the Honored Valarjar
  [2323] = true, --Twisted Arcanum Reaglia
  [2327] = true, --Darkmoon Harlequin's Bells
  [2331] = true, --Chains of the Hnoored Valarjar
  [2334] = true, --Battlewraps of the Honored Valarjar
  --[2337] = true, --Vestments of the Nightmare Forest, Became Legion Remix set
  [2338] = true, --Slumber Cladera Regalia (mail)
  [2339] = true, --Bones of the Bloodhunter
  [2343] = true, --Battleplate of the Honored Valarjar
  [2346] = true,
  [2340] = true,
  [2654] = true, --Glorious Dragonrider's mail
  [2655] = true, --Corrupted Runelord's Regalia
  [2656] = true, --Val'sharah Protector's battleplate
  [2657] = true, --Sylvan Stalker's Leathers
  [2669] = true, --Solemn Watchman's
  [2678] = true, --Kvaldir Scout Leathers
  [2679] = true, --Helarjar Berserker Warplate (plate)
  [3085] = true, -- high scholar's
  [3190] = true, --Sky-Captain's Formal Attire
  [3306] = true, --Wastewander Tracker's Kit
  [3356] = true, --Love Witch's Attire
  [3357] = true, --Sky Witch's Attire
  [3358] = true, -- Twilight Witch's Attire
  [3360] = true, --Spring Reveler's Lavender Collection
  [3361] = true, --Spring Reveler's Lavendar Apparel
  [3362] = true, --dark ranger general's kit
  [3444] = true, --Spring Reveler's Dandelion Apparel
  [3445] = true, --Spring Reveler's Dandelion Collection
  [3448] = true, --Spring Reveler's Cornsilk Apparel
  [3449] = true, --Spring Reveler's Cornsilk Collection
  [3452] = true, --Gladiator's Batter Armor
  [3649] = true, --deep diver
  [3650] = true, --deep diver
  --[3651] = true, --deep diver, green
  [3652] = true, --deep diver, copper
  [3644] = true, --swimwear
  [3645] = true, --swimwear
  --[3646] = true, --swimwear
  [3647] = true, --swimwear
  [3636] = true, --swimwear (shorts)
  [3637] = true, --swimwear (shorts)
  --[3638] = true, --swimwear (shorts)
  [3639] = true, --swimwear (shorts)
  [3875] = true, -- Plunderlord's Finery (yellow/orange)
  [3885] = true, --Battered Harvest Golem(red)
  --[3886] = true, --Battered Harvest Golem(purple)--purple was from Hallow's End
  [3887] = true, --Battered Harvest Golem(green)
  [3888] = true, --Battered Harvest Golem(blue)
  [3635] = true, -- purple murloc romper
  [4213] = true, --Ornate Lunar Festival (Red)
  [4215] = true, --Ornate Lunar Festival (Purple)
  [4214] = true, --Ornate Lunar Festival (Pink)
  [4216] = true, --Ornate Lunar Festival (Teal)
  [4208] = true, --Clockwork Attire (Blue)
  [4210] = true, --Clockwork Attire (Green)
  [4209] = true, --Clockwork Attire (Gold)
  [4211] = true, --Clockwork Attire (Purple)
  [4264] = true, --Pearlescent Butterfly (purple)
  [4261] = true, --Pearlescent Butterfly (pearl)
  [4263] = true, --Pearlescent Butterfly (red)
  [4262] = true, --Pearlescent Butterfly (pink)
  [4271] = true, --Forest Dweller's (green)
  [4273] = true, --Forest Dweller's (purple)
  [4272] = true, --Forest Dweller's (pink)
  [4274] = true, --Forest Dweller's (blue)
  [4369] = true, --Woodland Attire (silver)
  [4367] = true, --Woodland Attire (grey)
  [4368] = true, --Woodland Attire (red)
  [4366] = true, --Woodland Attire (brown)
  [4376] = true, --Lavaborn (yellow)
  [4373] = true, --Lavaborn (blue)
  [4375] = true, --Lavaborn (red)
  [4374] = true, --Lavaborn (green)
  [4557] = true, --Banshee's (Yellow)
  [4555] = true, --Banshee's (Green)
  [4556] = true, --Banshee's (Purple)
  [4554] = true, --Banshee's (Blue)
  [4549] = true, --Grandmaster's (White)
  [4545] = true, --Grandmaster's (Blue)
  [4548] = true, --Grandmaster's (Gold)
  [4544] = true, --Grandmaster's (Red)
  [4522] = true, --Rainy Day (Yellow)
  [4520] = true, --Rainy Day (Green)
  [4521] = true, --Rainy Day (Red)
  [4519] = true, --Rainy Day (Blue)
  [5166] = true, --Dwarven Ceremonial Collection (bronze)
  [5167] = true, --Dwarven Ceremonial Collection (white)
  [5168] = true, --Dwarven Ceremonial Collection (blue)
  [5162] = true, --The Horseman's Collection (white)
  --[5160] = true, --The Horseman's Collection (green)
  [5156] = true, --The Horseman's Collection (blue)
  [5161] = true, --The Horseman's Collection (red)
  [5151] = true, --Felreaver's Attire (blue)
  [5153] = true, --Felreaver's Attire (orange)
  --[5241] = true, --The Winter Collection (purple)
  [5238] = true, --The Winter Collection (blue)
  [5239] = true, --The Winter Collection (teal)
  [5242] = true, --The Villager Collection (green)
  [5243] = true, --The Villager Collection (blue)
  [5244] = true, --The Villager Collection (brown)
  [5245] = true, --The Villager Collection (red)
  [5251] = true, --The Villager Collection (Maiden, green)
  [5252] = true, --The Villager Collection (Maiden, blue)
  [5253] = true, --The Villager Collection (Maiden, brown)
  [5254] = true, --The Villager Collection (Maiden, red)
  [5377] = true, --Raiment of the South Guardian, Silver
  --[5379] = true, --Raiment of the South Guardian, Copper
  [5378] = true, --Raiment of the South Guardian, Gold
  [5380] = true, --Raiment of the South Guardian, Black
  [5365] = true, --Regalia of the Crusader, White
  [5363] = true, --Regalia of the Crusader, Purple
  [5364] = true, --Regalia of the Crusader, Red
  [5362] = true, --Regalia of the Crusader, Green
  [5369] = true, --Elaborate Mageweave, Black
  [5370] = true, --Elaborate Mageweave, Purple
  [5371] = true, --Elaborate Mageweave, Red
  [5372] = true, --Elaborate Mageweave, Yellow
  [5653] = true, --Gilneas Streetwear, silver
  [5654] = true, --Gilneas Streetwear, green
  [5655] = true, --Gilneas Streetwear, gold
  [5656] = true, --Gilneas Streetwear, purple
  [5657] = true, --Painted Battle Garb, blue
  [5658] = true, --Painted Battle Garb, dark
  [5659] = true, --Painted Battle Garb, gold
  [5660] = true, --Painted Battle Garb, white
  [5695] = true, --Badlands Justice (White)
  [5696] = true, --Badlands Justice (Red)
  [5697] = true, --Badlands Justice (Purple)
  [5698] = true, --Badlands Justice (Orange)
  [5699] = true, --Badlands Justice (Black)
  [5889] = true, --Assassin's Attire (Black)
  [5890] = true, --Assassin's Attire (Green)
  [5891] = true, --Assassin's Attire (Red)
  [5892] = true, --Assassin's Attire (White)
  [5908] = true, --Witchwick Ensemble (Blue)
  [5909] = true, --Witchwick Ensemble (Green)
  [5910] = true, --Witchwick Ensemble (Grey)
  [5911] = true, --Witchwick Ensemble (Red)
  [5912] = true, --Witchwick Ensemble (Orange)
  [5913] = true, --Witchwick Ensemble (Pink)
  
}
app.setsFlagTP = setsFlagTP
local setsFlagShop = {
  [1903] = true, -- wendigo woolies
  [1913] = true, -- eternal traveler
  [1914] = true, -- sprite darter's
  [2200] = true, -- celestial observer's
  [2482] = true, -- fireplume regalia
  [2857] = true, -- waveborne diplomat's
  [3128] = true, -- stormrider's attire
  [3129] = true, -- thundering stormrider's attire
  [3189] = true, -- Sky-Captain's Masquerade Attire
  [3354] = true, -- Dreadlord's Shadowbane Armor
  [3355] = true, -- dreadlord's venombane
  --[3358] = true, -- Twilight Witch's Attire
  [3451] = true, -- Gladiator's Ragged Armor
  [3634] = true, -- green murloc romper
  [4206] = true, -- shining vestments of the heavens (blue)
  [4207] = true, -- shining vestments of the heavens (purple)
  [4372] = true, --Stormstout Sha-Warped
  --[4374] = true, --Lavaborn (green)
  [4396] = true, --Soulrune Regalia
  [4395] = true, --Spiritrune Regalia
  [4394] = true, --Soulbringer Regalia
  [4393] = true, --Spiritbringer Regalia
  [4550] = true, -- Wings and Wisdom (blue)
  [4551] = true, -- Wings and Wisdom (red)
  [5096] = true, --Lana'thel's Crimson Couture
  [5149] = true, --Void's Binding Swimwear
  [5152] = true, --Felreaver's Attire (green)
  [5154] = true, --Felreaver's Attire (purple)
  [5164] = true, --Voidstrider Raiment
  [5165] = true, --Lightstrider Raiment
  [5240] = true, --The Winter Collection (orange)
  [5335] = true,--Scorching Conqueror
  [5379] = true, --Raiment of the South Guardian, Copper
  [5408] = true, --Kobold Romper, Tan
  [5406] = true, --Kobold Romper, Blue
  [5407] = true, --Kobold Romper, Brown
  [5405] = true, --Kobold Romper, Pink
  [5667] = true, --Azshara's Raiment, Red
  [5667] = true, --Azshara's Raiment, White
  [5688] = true, --Sire's Ornate Attire
  [5691] = true, --Petalweave, White
  [5692] = true, --Petalweave, Red
  [5693] = true, --Petalweave, Pink
  [5694] = true, --Petalweave, Blue
  [5705] = true, --Varian's Azure Dragon Attire
  [5715] = true, --Dawnfire Phoenix
}
app.setsFlagShop = setsFlagShop
local setsFlagNoLongerObtainable = {
  [4175] = true, --Plunderstorm 2025 Finery

  --TWW s3 Elite
  [4112] = true,--DK
  [4119] = true,--Paladin
  [4124] = true,--Warrior
  [4115] = true,--Evoker
  [4116] = true,--Hunter
  [4122] = true,--Shaman
  [4113] = true,--DH
  [4114] = true,--Druid
  [4118] = true,--Monk
  [4121] = true,--Rogue
  [4117] = true,--Mage
  [4120] = true,--Priest
  [4123] = true,--Warlock
  
  [279] = true, --Malevolent Gladiator's Ironskin
  [366] = true, --Cataclysmic Gladiator's Satin
  [370] = true, --Vicious Gladiator's Satin
  [392] = true, --Vindictive Gladiator's Satin
  [393] = true, --Vindictive Gladiator's Satin
  [394] = true, --Cruel Gladiator's Satin
  [395] = true, --Cruel Gladiator's Satin
  [396] = true, --Malevolent Gladiator's Satin
  [397] = true, --Tyrannical Gladiator's Satin
  [398] = true, --Tyrannical Gladiator's Satin
  [399] = true, --Prideful Gladiator's Satin
  [400] = true, --Prideful Gladiator's Satin
  [401] = true, --Grievous Gladiator's Satin
  [402] = true, --Grievous Gladiator's Satin
  [403] = true, --Primal Gladiator's Satin
  [404] = true, --Primal Gladiator's Satin
  [405] = true, --Wild Gladiator's Satin
  [406] = true, --Wild Gladiator's Satin
  [407] = true, --Warmongering Gladiator's Satin
  [408] = true, --Warmongering Gladiator's Satin
  [589] = true, --Cataclysmic Gladiator's Plate
  [591] = true, --Cataclysmic Gladiator's Felweave
  [593] = true, --Cataclysmic Gladiator's Ringmail
  [595] = true, --Cataclysmic Gladiator's Leather
  [597] = true, --Cataclysmic Gladiator's Scaled
  [599] = true, --Cataclysmic Gladiator's Silk
  [601] = true, --Cataclysmic Gladiator's Chain
  [603] = true, --Cataclysmic Gladiator's Dragonhide
  [605] = true, --Cataclysmic Gladiator's Dreadplate
  [607] = true, --Ruthless Gladiator's Plate
  [609] = true, --Ruthless Gladiator's Felweave
  [611] = true, --Ruthless Gladiator's Ringmail
  [613] = true, --Ruthless Gladiator's Leather
  [614] = true, --Ruthless Gladiator's Satin
  [617] = true, --Ruthless Gladiator's Scaled
  [619] = true, --Ruthless Gladiator's Silk
  [621] = true, --Ruthless Gladiator's Chain
  [623] = true, --Ruthless Gladiator's Dragonhide
  [625] = true, --Ruthless Gladiator's Dreadplate
  [627] = true, --Viscious Gladiator's Plate
  [629] = true, --Viscious Gladiator's Felweave
  [748] = true, --Viscious Gladiator's Ringmail
  [750] = true, --Viscious Gladiator's leather
  [752] = true, --Viscious Gladiator's Scaled
  [754] = true, --Viscious Gladiator's Silk
  [756] = true, --Viscious Gladiator's Chain
  [758] = true, --Viscious Gladiator's Dragonhide
  [760] = true, --Viscious Gladiator's Dreadplate
  [1010] = true, --Tyrannical Gladiator's Dreadpalte
  [1011] = true, --Tyrannical Gladiator's Dreadplate
  [1012] = true, --Tyrannical Gladiator's Dragonhide
  [1013] = true, --Tyrannical Gladiator's Dragonhide
  [1014] = true, --Tyrannical Gladiator's Chain
  [1015] = true, --Tyrannical Gladiator's Chain
  [1016] = true, --Tyrannical Gladiator's Silk
  [1017] = true, --Tyrannical Gladiator's Silk
  [1018] = true, --Tyrannical Gladiator's Ironskin
  [1019] = true, --Tyrannical Gladiator's Ironskin
  [1020] = true, --Tyrannical Gladiator's Scaled
  [1021] = true, --Tyrannical Gladiator's Scaled
  [1022] = true, --Tyrannical Gladiator's Leather
  [1023] = true, --Tyrannical Gladiator's Leather
  [1024] = true, --Tyrannical Gladiator's Ringmail
  [1025] = true, --Tyrannical Gladiator's Ringmail
  [1026] = true, --Tyrannical Gladiator's Felweave
  [1027] = true, --Tyrannical Gladiator's Felweave
  [1028] = true, --Tyrannical Gladiator's Plate
  [1029] = true, --Tyrannical Gladiator's Plate
  [1030] = true, --Grievous Gladiator's Dreadplate
  [1031] = true, --Grievous Gladiator's Dreadplate
  [1032] = true, --Grievous Gladiator's Dragonhide
  [1033] = true, --Grievous Gladiator's Dragonhide
  [1034] = true, --Grievous Gladiator's Chain
  [1035] = true, --Grievous Gladiator's Chain
  [1036] = true, --Grievous Gladiator's Silk
  [1037] = true, --Grievous Gladiator's Silk
  [1038] = true, --Grievous Gladiator's Ironskin
  [1039] = true, --Grievous Gladiator's Ironskin
  [1040] = true, --Grievous Gladiator's Scaled
  [1041] = true, --Grievous Gladiator's Scaled
  [1042] = true, --Grievous Gladiator's Leather
  [1043] = true, --Grievous Gladiator's Leather
  [1044] = true, --Grievous Gladiator's Ringmial
  [1045] = true, --Grievous Gladiator's Ringmail
  [1046] = true, --Grievous Gladiator's Felweave
  [1047] = true, --Grievous Gladiator's Felweave
  [1048] = true, --Grievous Gladiator's Plate
  [1049] = true, --Grievous Gladiator's Plate
  [1054] = true, --Malevolent Gladiator's Dreadplate
  [1055] = true, --Malevolent Gladiator's Dragonhide
  [1056] = true, --Malevolent Gladiator's Chain
  [1057] = true, --Malevolent Gladiator's Silk
  [1060] = true, --Malevolent Gladiator's Scaled
  [1061] = true, --Malevolent Gladiator's Leather
  [1062] = true, --Malevolent Gladiator's Ringmail
  [1063] = true, --Malevolent Gladiator's Felweave
  [1064] = true, --Malevolent Gladiator's Plate
  [1073] = true, --Prideful Gladiator's Dreadplate
  [1074] = true, --Prideful Gladiator's Dreadplate
  [1075] = true, --Prideful Gladiator's Dragonhide
  [1076] = true, --Prideful Gladiator's Dragonhide
  [1077] = true, --Prideful Gladiator's Chain
  [1078] = true, --Prideful Gladiator's Chain
  [1079] = true, --Prideful Gladiator's Silk
  [1080] = true, --Prideful Gladiator's Silk
  [1081] = true, --Prideful Gladiator's Ironskin
  [1082] = true, --Prideful Gladiator's Ironskin
  [1083] = true, --Prideful Gladiator's Scaled
  [1084] = true, --Prideful Gladiator's Scaled
  [1085] = true, --Prideful Gladiator's Leather
  [1086] = true, --Prideful Gladiator's Leather
  [1087] = true, --Prideful Gladiator's Ringmail
  [1088] = true, --Prideful Gladiator's Ringmail
  [1089] = true, --Prideful Gladiator's Felweave
  [1090] = true, --Prideful Gladiator's Felweave
  [1091] = true, --Prideful Gladiator's Plate
  [1092] = true, --Prideful Gladiator's Plate
  [1095] = true, --Vindictive Gladiator's Silk
  [1096] = true, --Vindictive Gladiator's Silk
  [1099] = true, --Vindictive Gladiator's Dragonhide
  [1100] = true, --Vindictive Gladiator's Dragonhide
  [1103] = true, --Vindictive Gladiator's Felweave
  [1104] = true, --Vindictive Gladiator's Felweave
  [1107] = true, --Vindictive Gladiator's Dreadplate
  [1108] = true, --Vindictive Gladiator's Dreadplate
  [1111] = true, --Vindictive Gladiator's Felskin
  [1112] = true, --Vindictive Gladiator's Felskin
  [1115] = true, --Vindictive Gladiator's Chain
  [1116] = true, --Vindictive Gladiator's Chain
  [1119] = true, --Vindictive Gladiator's Ironskin
  [1120] = true, --Vindictive Gladiator's Ironskin
  [1123] = true, --Vindictive Gladiator's Scaled
  [1124] = true, --Vindictive Gladiator's Scaled
  [1127] = true, --Vindictive Gladiator's Leather
  [1128] = true, --Vindictive Gladiator's Leather
  [1131] = true, --Vindictive Gladiator's Ringmail
  [1132] = true, --Vindictive Gladiator's Ringmail
  [1135] = true, --Vindictive Gladiator's Plate
  [1136] = true, --Vindictive Gladiator's Plate
  [1138] = true, --Primal Gladiator's Dreadplate
  [1139] = true, --Primal Gladiator's Dreadplate
  [1140] = true, --Primal Gladiator's Dragonhide
  [1141] = true, --Primal Gladiator's Dreagonhide
  [1142] = true, --Primal Gladiator's Chain
  [1143] = true, --Primal Gladiator's Chain
  [1144] = true, --Primal Gladiator's Silk
  [1145] = true, --Primal Gladiator's Silk
  [1146] = true, --Primal Gladiator's Ironskin
  [1147] = true, --Primal Gladiator's Ironskin
  [1148] = true, --Primal Gladiator's Scaled
  [1149] = true, --Primal Gladiator's Scaled
  [1150] = true, --Primal Gladiator's Leather
  [1151] = true, --Primal Gladiator's Leather
  [1152] = true, --Primal Gladiator's Ringmail
  [1153] = true, --Primal Gladiator's Ringmail
  [1154] = true, --Primal Gladiator's Felweave
  [1155] = true, --Primal Gladiator's Felweave
  [1156] = true, --Primal Gladiator's Plate
  [1157] = true, --Primal Gladiator's Plate
  [1173] = true, --Wild Gladiator's Dreadplate
  [1174] = true, --Wild Gladiator's Dreadplate
  [1175] = true, --Wild Gladiator's Dragonhide
  [1176] = true, --Wild Gladiator's Dragonhide
  [1177] = true, --Wild Gladiator's Chain
  [1178] = true, --Wild Gladiator's Chain
  [1179] = true, --Wild Gladiator's Silk
  [1180] = true, --Wild Gladiator's Silk
  [1181] = true, --Wild Gladiator's Ironskin
  [1182] = true, --Wild Gladiator's Ironskin
  [1183] = true, --Wild Gladiator's Scaled
  [1184] = true, --Wild Gladiator's Scaled
  [1185] = true, --Wild Gladiator's Leather
  [1186] = true, --Wild Gladiator's Leather
  [1187] = true, --Wild Gladiator's Ringmail
  [1188] = true, --Wild Gladiator's Ringmail
  [1189] = true, --Wild Gladiator's Felweave
  [1190] = true, --Wild Gladiator's Felweave
  [1191] = true, --Wild Gladiator's Plate
  [1192] = true, --Wild Gladiator's Plate
  [1204] = true, --Warmongering Gladiator's Dreadplate
  [1205] = true, --Warmongering Gladiator's Dreadplate
  [1206] = true, --Warmongering Gladiator's Dragonhide
  [1207] = true, --Warmongering Gladiator's dragonhide
  [1208] = true, --Warmongering Gladiator's Chain
  [1209] = true, --Warmongering Gladiator's Chain
  [1210] = true, --Warmongering Gladiator's Silk
  [1211] = true, --Warmongering Gladiator's Silk
  [1212] = true, --Warmongering Gladiator's Ironskin
  [1213] = true, --Warmongering Gladiator's Ironskin
  [1214] = true, --Warmongering Gladiator's Scaled
  [1215] = true, --Warmongering Gladiator's Scaled
  [1216] = true, --Warmongering Gladiator's Leather
  [1217] = true, --Warmongering Gladiator's Leather
  [1218] = true, --Warmongering Gladiator's Ringmail
  [1219] = true, --Warmongering Gladiator's Ringmail
  [1220] = true, --Warmongering Gladiator's Felweave
  [1221] = true, --Warmongering Gladiator's Felweave
  [1222] = true, --Warmongering Gladiator's Plate
  [1223] = true, --Warmongering Gladiator's Plate
  [1227] = true, --Cruel Gladiator's Plate
  [1228] = true, --Cruel Gladiator's Plate
  [1231] = true, --Cruel Gladiator's Felweave
  [1232] = true, --Cruel Gladiator's Felweave
  [1235] = true, --Cruel Gladiator's Ringmail
  [1236] = true, --Cruel Gladiator's Ringmail
  [1239] = true, --Cruel Gladiator's Leather
  [1240] = true, --Cruel Gladiator's Leather
  [1243] = true, --Cruel Gladiator's Scaled
  [1244] = true, --Cruel Gladiator's Scaled
  [1247] = true, --Cruel Gladiator's Ironskin
  [1248] = true, --Cruel Gladiator's Ironskin
  [1251] = true, --Cruel Gladiator's Silk
  [1252] = true, --Cruel Gladiator's Silk
  [1255] = true, --Cruel Gladiator's Chain
  [1256] = true, --Cruel Gladiator's Chain
  [1259] = true, --Cruel Gladiator's Dragonhide
  [1260] = true, --Cruel Gladiator's Dragonhide
  [1263] = true, --Cruel Gladiator's Felskin
  [1264] = true, --Cruel Gladiator's Felskin
  [1267] = true, --Cruel Gladiator's Dreadplate
  [1268] = true, --Cruel Gladiator's dreadplate
  [1352] = true, --Fierce Gladiator's Dreaplate
  [1353] = true, --Fierce Gladiator's Dreadplate
  [1358] = true, --Fierce Gladiator's Felskin
  [1359] = true, --Fierce Gladiator's Felskin
  [1380] = true, --Fierce Gladiator's Dragonhide
  [1381] = true, --Fierce Gladiator's Dragonhide
  [1382] = true, --Fierce Gladiator's Chain
  [1383] = true, --Fierce Gladiator's Chain
  [1384] = true, --Fierce Gladiator's Silk Armor
  [1385] = true, --Fierce Gladiator's Silk Armor
  [1386] = true, --Fierce Gladiator's Ironskin Armor
  [1387] = true, --Fierce Gladiator's Ironskin Armor
  [1388] = true, --Fierce Gladiator's Scaled Armor
  [1389] = true, --Fierce Gladiator's Scaled Armor
  [1390] = true, --Fierce Gladiator's Satin Armor
  [1391] = true, --Fierce Gladiator's Satin Armor
  [1392] = true, --Fierce Gladiator's Leather Armor
  [1393] = true, --Fierce Gladiator's Leather Armor
  [1394] = true, --Fierce Gladiator's Ringmail Armor
  [1395] = true, --Fierce Gladiator's Ringmail Armor
  [1396] = true, --Fierce Gladiator's Felweave Armor
  [1397] = true, --Fierce Gladiator's Felweave Armor
  [1398] = true, --Fierce Gladiator's Plate Armor
  [1399] = true, --Fierce Gladiator's Plate Armor
  [1731] = true, --Dread Gladiator's Plate
  [1732] = true, --Dread Gladiator's Chain
  [1733] = true, --Dread Gladiator's Leathers
  [1734] = true, --Dread Gladiator's Vestment
  [1735] = true, --Dread Gladiator's Plate
  [1736] = true, --Dread Gladiator's Chain
  [1737] = true, --Dread Gladiator's Leathers
  [1738] = true, --Dread Gladiator's Vestment
  [1750] = true, --Sinister Gladiator's Plate
  [1757] = true, --Sinister Gladiator's Chain
  [1764] = true, --Sinister Gladiator's Leathers
  [1771] = true, --Sinister Gladiator's Vestment
  [1780] = true, --Sinister Gladiator's Plate
  [1787] = true, --Sinister Gladiator's Chain
  [1794] = true, --Sinister Gladiator's Leathers
  [1801] = true, --Sinister Gladiator's Vestment
  [1950] = true, --Corrupted Gladiator's Plate
  [1956] = true, --Corrupted Gladiator's Chain
  [1962] = true, --Corrupted Gladiator's Leathers
  [1968] = true, --Corrupted Gladiator's Vestment
  [1972] = true, --Corrupted Gladiator's Plate
  [1973] = true, --Corrupted Gladiator's Chain
  [1974] = true, --Corrupted Gladiator's Leathers
  [1975] = true, --Corrupted Gladiator's Vestment
  [2166] = true, --Sinful Gladiator's Vestment
  [2167] = true, --Sinful Gladiator's Leathers
  [2168] = true, --Sinful Gladiator's Chain
  [2169] = true, --Sinful Gladiator's Plate
  [2228] = true, --Unchained Gladiator's Vestment
  [2229] = true, --Unchained Gladiator's Leathers
  [2230] = true, --Unchained Gladiator's Chain
  [2231] = true, --Unchained Gladiator's Plate
  [2569] = true, --Eternal Gladiator's Dreadplate Armor
  [2570] = true, --Eternal Gladiator's Felskin Armor
  [2571] = true, --Eternal Gladiator's Dragonhide Armor
  [2572] = true, --Eternal Gladiator's Chain Armor
  [2573] = true, --Eternal Gladiator's Silk Armor
  [2574] = true, --Eternal Gladiator's Ironskin Armor
  [2575] = true, --Eternal Gladiator's Scaled
  [2576] = true, --Eternal Gladiator's Satin
  [2577] = true, --Eternal Gladiator's Leather
  [2578] = true, --Eternal Gladiator's Ringmail
  [2579] = true, --Eternal Gladiator's Felweave
  [2580] = true, --Eternal Gladiator's Plate
  [2717] = true, --Crimson Gladiator's Silk
  [2719] = true, --Crimson Gladiator's Silk
  [2721] = true, --Crimson Gladiator's Silk
  [2723] = true, --Crimson Gladiator's Leather
  [2725] = true, --Crimson Gladiator's Leather
  [2727] = true, --Crimson Gladiator's Leather
  [2729] = true, --Crimson Gladiator's Leather
  [2731] = true, --Crimson Gladiator's Chain
  [2733] = true, --Crimson Gladiator's Chain
  [2735] = true, --Crimson Gladiator's Chain
  [2737] = true, --Crimson Gladiator's Plate
  [2739] = true, --Crimson Gladiator's Plate
  [2741] = true, --Crimson Gladiator's Plate
  [2911] = true, --Obsidian Gladiator's Chain
  [2914] = true, --Obsidian Gladiator's Plate
  [2916] = true, --Obsidian Gladiator's Silk
  [2918] = true, --Obsidian Gladiator's Silk
  [2920] = true, --Obsidian Gladiator's Leather
  [2922] = true, --Obsidian Gladiator's Leather
  [2924] = true, --Obsidian Gladiator's Leather
  [2926] = true, --Obsidian Gladiator's Leather
  [2928] = true, --Obsidian Gladiator's Chain
  [2930] = true, --Obsidian Gladiator's Chain
  [2932] = true, --Obsidian Gladiator's Plate
  [2934] = true, --Obsidian Gladiator's Plate
  [2936] = true, --Obsidian Gladiator's Silk
  [3196] = true, --Verdant Gladiator's Silk
  [3198] = true, --Verdant Gladiator's Silk
  [3200] = true, --Verdant Gladiator's Silk
  [3202] = true, --Verdant Gladiator's Leather
  [3204] = true, --Verdant Gladiator's Leather
  [3206] = true, --Verdant Gladiator's Leather
  [3208] = true, --Verdant Gladiator's Leather
  [3210] = true, --Verdant Gladiator's Chain
  [3212] = true, --Verdant Gladiator's Chain
  [3214] = true, --Verdant Gladiator's Chain
  [3216] = true, --Verdant Gladiator's Plate
  [3218] = true, --Verdant Gladiator's Plate
  [3220] = true, --Verdant Gladiator's Plate
  [3834] = true, --Forged Gladiator's Silk
  [3835] = true, --Forged Gladiator's Plate
  [3836] = true, --Forged Gladiator's Leather
  [3837] = true, --Forged Gladiator's Leather
  [3838] = true, --Forged Gladiator's Chain
  [3839] = true, --Forged Gladiator's Chain
  [3840] = true, --Forged Gladiator's Leather
  [3841] = true, --Forged Gladiator's Plate
  [3842] = true, --Forged Gladiator's Silk
  [3843] = true, --Forged Gladiator's Leather
  [3844] = true, --Forged Gladiator's Chain
  [3845] = true, --Forged Gladiator's Plate
  [3846] = true, --Forged Gladiator's Silk
  [4019] = true, --Prized Gladiator's Plate
  [4020] = true, --Prized Gladiator's Leather
  [4021] = true, --Prized Gladiator's Leather
  [4022] = true, --Prized Gladiator's Chain
  [4023] = true, --Prized Gladiator's Chain
  [4024] = true, --Prized Gladiator's Silk
  [4025] = true, --Prized Gladiator's Leather
  [4026] = true, --Prized Gladiator's Plate
  [4027] = true, --Prized Gladiator's Silk
  [4028] = true, --Prized Gladiator's Leather
  [4029] = true, --Prized Gladiator's Chain
  [4030] = true, --Prized Gladiator's Silk
  [4031] = true, --Prized Gladiator's Plate
  
  [1903] = true, --wendigo woolies
  [3443] = true, --plunderlord's finery
  [3440] = true, --MoP Remix Warrior HoF Exclusive
  
  --mop challenge dungeons
  [1444] = true, --hunter
  [1438] = true, --shaman
  [1436] = true, --warrior
  [1446] = true, --DK
  [1441] = true, --paladin
  [1439] = true, --rogue
  [1445] = true, --druid
  [1442] = true, --monk
  [1443] = true, --mage
  [1440] = true, --priest
  [1437] = true, --warlock
}
local setsFlagPartial = {
  [4229] = true, --Honorary Councimember's... > Awakened Ambassador's Silver Drapery
  [3874] = true, --Honorary Councimember's... > Awakened Ambassador's Copper Drapery
  [4561] = true, --Reshii Regalia
  [5095] = true, --Regalia of the Trust
  [4551] = true, --Wings and Wisdom, Red
  [4550] = true, --Wings and Wisdom, Blue
  [4336] = true, --Undermine Cosmetic Armor Vendor, Blue
  [4266] = true, --Undermine Cosmetic Armor Vendor, Purple
  [4333] = true, --Undermine Cosmetic Armor Vendor, Yellow
  [4335] = true, --Undermine Cosmetic Armor Vendor, Red
  [4334] = true, --Undermine Cosmetic Armor Vendor, Green
  [4265] = true, --Undermine Cosmetic Armor Vendor, Black
  [4264] = true, --Ornaments of the Butterfly, Purple
  [4262] = true, --Ornaments of the Butterfly, Pink
  [4263] = true, --Ornaments of the Butterfly, Red
  [4261] = true, --Ornaments of the Butterfly, Pearl
  [3877] = true, --Arathi Attire, Purple
  [3876] = true, --Arathi Attire, Dark
  [4228] = true, --Arathi Attire, Yellow
  [4227] = true, --Arathi Attire, Black
  [3518] = true, --Arathi Attire, Renown
  [3521] = true, --thread-bearer's carapace
  [3520] = true, --finery of the assembly
  [3883] = true, --honorary councilmember's 
  [3302] = true, --elegant green dragon outerwear
  [3076] = true, --draconic mortal's attire, soridormi
  [2912] = true, --draconic mortal's attire, black
  [2852] = true, --draconic mortal's attire, obsidian
  [2938] = true, --draconic mortal's attire, azure
  [4558] = true, --Stillwater Fisher Attire
  [5401] = true, --Earthwarden's Battlegear
  [5409] = true, --Pristine Draconic Scholar's Finery
  [5410] = true,--Winter's Dreaming Garb
}
app.setsFlagPartial = setsFlagPartial
local setsSetClassMask = {
  [4152] = 400, --Khaz Algar Trophymaster's Cloth Armor (was 0)
  [5185] = 35, --Plate K'areshi Gear, Monster Hunting
  [5303] = 400,--Cloth, eredar Robes, Forgotten Conservatory Cloths (was 0)
  
  [3848] = 256,--20th Anniversary, Void Assaults, Warlock
  [3850] = 2,--20th Anniversary, Void Assaults, Paladin
  [3853] = 128,--20th Anniversary, Void Assaults, Mage
  [3854] = 8,--20th Anniversary, Void Assaults, Rogue
  [3855] = 64,--20th Anniversary, Void Assaults, Shaman
  [3858] = 2048,--20th Anniversary, Void Assaults, DH
  [3859] = 4096,--20th Anniversary, Void Assaults, Evoker
  [5551] = 32,--20th Anniversary, Void Assaults, DK
  [5552] = 1024,--20th Anniversary, Void Assaults, Druid
  [5553] = 4,--20th Anniversary, Void Assaults, Hunter
  [5554] = 512,--20th Anniversary, Void Assaults, Monk
  [5555] = 1,--20th Anniversary, Void Assaults, Warrior
  [5556] = 16,--20th Anniversary, Void Assaults, Priest
}
app.setsSetClassMask = setsSetClassMask


--Fills the Set Maps.
local function FillSetMaps()
  local sets = C_TransmogSets.GetAllSets();

  for index, data in pairs(sets) do
    if not setsToHide[data.setID] then
    
    if app.devMode and data.expansionID == 0 and not app.setsAltExpansionID[data.setID] and not app.ignore0xpacCheck[data.setID] then print("XpacID of 0: ",data.setID,"  ",data.name,"  ",data.label) end
    
    if app.setsAltExpansionID[data.setID] then data.expansionID = app.setsAltExpansionID[data.setID] end
    
    if setsFlagNoLongerObtainable[data.setID] then
      data.noLongerObtainable = true;
    elseif app.neverObtainDB[data.expansionID+1] and app.neverObtainDB[data.expansionID+1][data.setID] then
      data.neverObtainable = true
    end
    
    if app.devModeNoisy then
      if not setsFlagTP[data.setID] and (data.label == app.GetLocalizedString("TradingPost") or (data.description and string.find(data.description, app.GetLocalizedString("TradingPost")))) then
        print("TP flag missing: ["..data.setID.."] = "..data.name)
      end
      if not setsFlagShop[data.setID] and data.description == app.GetLocalizedString("Shop") then
        print("Shop flag missing: ["..data.setID.."] = "..data.name)
      end
      if not setsFlagNoLongerObtainable[data.setID] and not data.limitedTimeSet and (data.description == app.GetLocalizedString("Elite"))  then
        print("Elite noLongObtain flag missing: ["..data.setID.."] = "..data.name)
      end
    end
    
    data.pvp = pvpDescriptions[data.description] or false;
    
    --Added trading post flag
    data.tp = setsFlagTP[data.setID]
    data.shop = setsFlagShop[data.setID]
    --Alt Expac ID
    --if app.altExpacID[data.expansionID+1] and app.altPatchID[data.expansionID+1][data.setID] then
    --  data.expansionID = app.altExpacID[data.expansionID+1][data.setID];
    --end
    --Added Remix flag
    if data.expansionID == 4 then
      if app.mopRemixFlag[data.setID] then
        data.isRemix = 4;
        data.noLongerObtainable = true;
      elseif app.mopItemRemixFlag[data.setID] then
        data.hasRemix = 4;
      end
    elseif data.expansionID == 6 then
      if app.legionRemixFlag[data.setID] then
        data.isRemix = 6;
        --data.noLongerObtainable = true; --uncomment after remix ends
      --elseif app.legionItemRemixFlag[data.setID] then
      --  data.hasRemix = 6;
      end
    end
    if setsFlagPartial[data.setID] then
      data.incomplete = true;
    end
    if setsSetClassMask[data.setID] then
      data.classMask = setsSetClassMask[data.setID];
    elseif data.classMask == 16383 or data.classMask == 8191 or data.classMask == 24575 then
      data.classMask = 0;
    elseif data.classMask == 4164 then
      data.classMask = 68; --mail fix
    elseif data.classMask == 11784 then
      data.classMask = 3592; --leather fix
    end
    if app.racialSets[data.setID] then data.raceID = app.racialSets[data.setID] end
    
    data.sources = GetSetSources(data.setID);
    if app.addedAppearance[data.expansionID+1] and app.addedAppearance[data.expansionID+1][data.setID] then
      for i=1,#app.addedAppearance[data.expansionID+1][data.setID] do
        local isKnown = false;
        for a,b in pairs(C_TransmogCollection.GetAllAppearanceSources(app.AppID(app.addedAppearance[data.expansionID+1][data.setID][i]), data.setID, true)) do
          if C_TransmogCollection.PlayerKnowsSource(b) then
            isKnown = true;
            break;
          end
        end
        data.sources[app.addedAppearance[data.expansionID+1][data.setID][i]] = isKnown;
      end
    end
    if app.replaceAppearance[data.expansionID+1] and app.replaceAppearance[data.expansionID+1][data.setID] then
      for i=1,#app.replaceAppearance[data.expansionID+1][data.setID] do
        if data.sources[app.replaceAppearance[data.expansionID+1][data.setID][i][1]] ~= nil then
          data.sources[app.replaceAppearance[data.expansionID+1][data.setID][i][2]] = data.sources[app.replaceAppearance[data.expansionID+1][data.setID][i][1]];
          data.sources[app.replaceAppearance[data.expansionID+1][data.setID][i][1]] = nil;
        end
      end
    end
    --
    if data.expansionID == 4 and not ExS_Settings.hideMopRemix then
      for a,b in pairs(data.sources) do
        if app.mopItemRemixFlag[data.setID] and app.mopItemRemixFlag[data.setID][a] then
          data.hasRemix = 4;
          break;
        end
      end
    elseif data.expansionID == 6 and not ExS_Settings.hideLegionRemix then
      for a,b in pairs(data.sources) do
        if app.legionItemRemixFlag[data.setID] and app.legionItemRemixFlag[data.setID][a] then
          data.hasRemix = 6;
          break;
        end
      end
    end
    
    if UseSet(data) then
      --BaseSetsPvPFlag[data.setID] = pvpDescriptions[data.description] or false;
      
      --Add the alt appearances
      if app.altAppearancesDB[data.expansionID+1] and app.altAppearancesDB[data.expansionID+1][data.setID] then
        if data.altSources == nil then
          data.altSources = {};
          data.altSourceNumbers = {};
        end
        for i=1,#app.altAppearancesDB[data.expansionID+1][data.setID] do
          if app.devMode then
            app.AppID(app.altAppearancesDB[data.expansionID+1][data.setID][i][2], data.setID, true);
          end
          if data.altSources[app.altAppearancesDB[data.expansionID+1][data.setID][i][1]] == nil then
            data.altSources[app.altAppearancesDB[data.expansionID+1][data.setID][i][1]] = { app.altAppearancesDB[data.expansionID+1][data.setID][i][1], app.altAppearancesDB[data.expansionID+1][data.setID][i][2] };
            data.altSourceNumbers[app.altAppearancesDB[data.expansionID+1][data.setID][i][1]] = 1;
          else
            tinsert(data.altSources[app.altAppearancesDB[data.expansionID+1][data.setID][i][1]], app.altAppearancesDB[data.expansionID+1][data.setID][i][2]);
          end
        end
      end
      
      if IsFavorite(data.setID) then
        data.favorite = true;
        data.favoriteSetID = data.setID;
      else
        data.favorite = false;
        data.favoriteSetID = nil;
      end
      
      --Check if there is an updated label.
      --This is either Blizz didn't give it a label or to seperate the 2 Naxxramas raids.
      if setsCustomLabels[data.setID] then
        data.label = setsCustomLabels[data.setID];
        if app.devColor then data.label = data.label..": "..data.setID; end
      end
      if app.altLabelDB[data.expansionID+1] and app.altLabelDB[data.expansionID+1][data.setID] then
        data.label = app.altLabelDB[data.expansionID+1][data.setID];
        if app.devColor then data.label = data.label..": "..data.setID; end
      elseif app.altLabelAppendDB[data.expansionID+1] and app.altLabelAppendDB[data.expansionID+1][data.setID] then
        data.label = data.label..app.altLabelAppendDB[data.expansionID+1][data.setID];
        if app.devColor then data.label = data.label..": "..data.setID; end
      end
      
      if app.holidayDB[data.expansionID+1] and app.holidayDB[data.expansionID+1][data.setID] then
        data.holiday = app.holidayDB[data.expansionID+1][data.setID];
      end
      
      --Alt Note
      if app.altNoteDB[data.expansionID+1] and app.altNoteDB[data.expansionID+1][data.setID] then
        if type(app.altNoteDB[data.expansionID+1][data.setID]) == "table" then
          if type(app.altNoteDB[data.expansionID+1][data.setID][1]) == "boolean" then
            data.note = app.GetFormattedLabel(app.altNoteDB[data.expansionID+1][data.setID][2]);
          else
            data.note = app.altNoteDB[data.expansionID+1][data.setID][2];
            data.itemID = app.altNoteDB[data.expansionID+1][data.setID][1];
          end
        else
          data.note = app.altNoteDB[data.expansionID+1][data.setID];
        end
      end
      --Alt Patch ID
      if app.altPatchID[data.expansionID+1] and app.altPatchID[data.expansionID+1][data.setID] then
        data.patchID = app.altPatchID[data.expansionID+1][data.setID];
      end
      
      --For Legion Class Hall Variants Dropdown
      if (data.description == nil) then
        if ClassNameMask[data.classMask] ~= nil then
          data.description = ClassNameMask[data.classMask];
        else
          data.description = data.name;
        end
      end
      
      if ClassNameMask[data.classMask] ~= nil then
        data.description = ColorStringByClass(data.description,data.classMask);
      end
      
      --add to either base or var sets
      if not (data.label and BaseListLabels[data.label]) then --This is the first set, defaulting to base set.
        BaseSets[data.setID] = data;
        if data.label then
          BaseListLabels[data.label] = data.setID;
        end
        -- If this is a set to hide, don't display it.
        if ExS_Settings.showHiddenSets or not ExS_HiddenSets[CurrArmorType][data.setID] then
          table.insert(BaseList,data);
        end
        AddToVarSets(data, data.setID);
      else
        local otherBaseID = BaseListLabels[data.label]

        if data.favorite then
          if not BaseSets[otherBaseID].favoriteSetID then
            BaseSets[otherBaseID].favoriteSetID = data.setID;
          end
        end
        if data.tp then
          BaseSets[otherBaseID].tp = true;
        end
        if data.isRemix or data.hasRemix then
          BaseSets[otherBaseID].variantRemix = data.expansionID;
        end
        
        AddToVarSets(data, otherBaseID);
        data.baseSetID = otherBaseID;
      end
    else
      NotUsedSets[data.setID] = data;
    end
    end
  end
  
  for i,callback in ipairs(ExpandedCallbacks) do
    if ExS_Settings.expansionToggles[i] then
      callback(false);
    end
  end
  ExpandedCallbacks[100]();--run the Misc file
  
  app.SortSets(BaseList, false);
  
  SetsFrame.alreadyFilled = true;
  if app.devColor then
    print("-----")
    print("Dev Color Expansion Counts:")
    for i=1,ExpansionCount do
      print(i,": ",app.devColorCount[i])
    end
    print("-----")
  end
end

local function AddSetToNotUsedTable(data)
  NotUsedSets[data.setID] = data;
end
app.AddSetToNotUsedTable = AddSetToNotUsedTable;

--Function that handles adding the sets from the extended sets files.
local function AddSetToTables(data)
  if data == nil or data.setID == nil then return; end --in case an empty set for some reason tries to get added.
  
  --if this callback was called because the transmogrify needs to be filled do just that
  --if transmogrifyOnlyCallback then
  --  UseSetForTransmogrify(data);
  --  return;
  --end
  
  if not UseSet(data) then NotUsedSets[data.setID] = data; return; end
  data.favorite = IsFavorite(data.setID);
  if data.favorite then
    data.favoriteSetID = data.setID;
  end
  if data.description == "" or data.description == nil then data.description = data.name; end
  if ClassNameMask[data.classMask] ~= nil then
    data.description = ColorStringByClass(data.description,data.classMask);
  end
  local combineWithOtherBaseSet = false;
  local otherBaseID = 0;
  --for _, baseSet in pairs(BaseSets) do
  --  if (data.label ~= nil and baseSet.label ~= nil and data.label == baseSet.label) then
  --    combineWithOtherBaseSet = true;
  --    otherBaseID = baseSet.setID;
  --    if data.favorite and not baseSet.favoriteSetID then
  --      baseSet.favoriteSetID = data.setID;
  --    end
  --    break;
  --  end
  --end
  if data.label and BaseListLabels[data.label] then
    combineWithOtherBaseSet = true;
    otherBaseID = BaseListLabels[data.label]
  end
  if not combineWithOtherBaseSet then
    data.baseSetID = data.setID;
    BaseSets[data.setID] = data;
    BaseListLabels[data.label] = data.setID;
    table.insert(BaseList,data);
    AddToVarSets(data, data.setID);
  else
    data.baseSetID = otherBaseID;
    if data.tp then
      BaseSets[otherBaseID].tp = true;
    end
    --AddSetToHash(data, otherBaseID);
    AddToVarSets(data, otherBaseID);
  end
end

--local function AddAltAppearancesToTables(setID, sourceID, altSourceID)
--  if true then return; end
--  if app.devMode then
--    app.AppID(altSourceID, setID, true);
--  end
--  local set = GetSetByID(setID);
--  if set ~= nil then
--    if set.altSources == nil then
--      set.altSources = {};
--      set.altSources[sourceID] = { sourceID };
--      set.altSourceNumbers = {};
--      set.altSourceNumbers[sourceID] = 1;
--      set.altNumber = 1;
--    elseif set.altSources[sourceID] == nil then
--      set.altSources[sourceID] = { sourceID };
--      set.altSourceNumbers[sourceID] = 1;
--    end
--    tinsert(set.altSources[sourceID], altSourceID);
--    --set.altSources[altSourceID] = sourceID;
--  end
--end

--Creates the buttons shown in the list on the left side of the sets window.
local function SetButtonData(button, set)
  local setInfo = GetBaseSetData(set.setID, false);
  
  button.setID = set.setID;
  button:Show();
  
  --Sets the name for the button and its color based on completion.
  local color;
  if setInfo.bestCompleted == 2 then
    color = NORMAL_FONT_COLOR;
  elseif setInfo.bestCompleted == 0 then
    color = GRAY_FONT_COLOR;
  else 
    color = app.colors.GREEN_FONT_COLOR;
  end
  button.Name:SetTextColor(color.r, color.g, color.b);
  
  if setInfo.numSets > 1 then
    button.NumSets:SetShown(true);
    button.NumSets.label:SetText(setInfo.numSets);
  else
    button.NumSets:SetShown(false);
  end
  
  --Sets the sub-name on the button.
  if ExS_Settings.hideListDescription then
    button.Label:SetShown(false);
    button.Name:SetText(set.name);
  elseif ExS_Settings.flipNameAndLabel then
    button.Label:SetShown(true);
    button.Label:SetText(set.name);
    button.Name:SetText(set.label);
  else
    button.Label:SetShown(true);
    button.Label:SetText(set.label);
    button.Name:SetText(set.name);
  end
  
  if button:IsMouseOver() then
    if button.Name:IsTruncated() or button.Label:IsTruncated() then
      GameTooltip:SetOwner(button, "ANCHOR_NONE");
      GameTooltip:SetPoint("TOPLEFT",button,"TOPRIGHT",0,2)
      GameTooltip_SetTitle(GameTooltip, button.Name:GetText(), NORMAL_FONT_COLOR, true);
      GameTooltip:AddLine(button.Label:GetText(),WHITE_FONT_COLOR.r,WHITE_FONT_COLOR.g,WHITE_FONT_COLOR.b);
      GameTooltip:Show();
      truncatedTooltip = true;
    else
      GameTooltip:Hide()
    end
  end
  
  if NotUsedSets[set.setID] ~= nil then 
    local setSource;
    if not NotUsedSets[set.setID].sources then 
      local setAppearances = C_TransmogSets.GetSetPrimaryAppearances(set.setID);
      NotUsedSets[set.setID].sources = {};
      for i, appearanceInfo in ipairs(setAppearances) do
        NotUsedSets[set.setID].sources[appearanceInfo.appearanceID] = appearanceInfo.collected;
        if not setSource then setSource = appearanceInfo.appearanceID; end
      end
    end
    for a,b in pairs(NotUsedSets[set.setID].sources) do setSource = a; break; end
    local icon = C_TransmogCollection.GetSourceIcon(setSource);
    
    button.IconFrame:SetIconTexture(icon);
    button.IconFrame:SetIconCoverShown(true);
  else
    button.IconFrame:SetIconTexture(GetIconForSet(set.setID));
    button.IconFrame:SetIconCoverShown((set.setID == GetBaseSetID(ExS_ScrollFrame.selectedSetID)) or false);
  end
  
  button.IconFrame:SetIconDesaturation((setInfo.bestCompleted == 0) and 1 or 0);
  button.IconFrame:SetFavoriteIconShown(set.favoriteSetID);

  button.TradingPost:SetShown(set.tp);
  button.Remix:SetShown(set.isRemix == 4 or set.hasRemix == 4 or set.variantRemix == 4);
  button.RemixLeg:SetShown(not ExS_Settings.hideLegionRemix and (set.isRemix == 6 or set.hasRemix == 6 or set.variantRemix == 6));
  
  --Setting if special apperance needed for newness or selectedness.
  if NotUsedSets[set.setID] == nil then 
    button.New:SetShown(IsBaseSetNew(set.setID));
    button.SelectedTexture:SetShown(set.setID == GetBaseSetID(ExS_ScrollFrame.selectedSetID));
  else
    button.SelectedTexture:SetShown(true);
  end
  
  -- + atlases
    -- bags-icon-addslots
    -- communities-icon-addgroupplus
    -- communities-icon-addchannelplus
    -- editmode-new-layout-plus-disabled    --this one is grey
    -- editmode-new-layout-plus
    -- Professions-Slot-Plus-Over
    -- UI-QuestTrackerButton-Secondary-Expand
    -- roleicon-tiny-healer
    -- glues-characterSelect-icon-plus-pressed
    -- glues-characterSelect-icon-plus
    --
  -- down arrow -- helptip-arrow
  
  if NotUsedSets[set.setID] ~= nil then 
    for i = 1, #button.ProgressBars do
      button.ProgressBars[i]:Hide();
    end
  else
    local setProgWidth = SET_PROGRESS_BAR_MAX_WIDTH / (1.1 * setInfo.numSets - 0.1);
    local setProgSpacer = setProgWidth * 0.1;
    
    for i = 1, setInfo.numSets do
      if not button.ProgressBars[i] then
        button.ProgressBars[i] = button:CreateTexture(nil, "ARTWORK");
        button.ProgressBars[i]:SetDrawLayer("ARTWORK", -1);
        button.ProgressBars[i]:SetHeight(2);
      end
      if setInfo.numSets == 1 then
        button.ProgressBars[i]:SetWidth(SET_PROGRESS_BAR_MAX_WIDTH);
      else
        button.ProgressBars[i]:SetWidth(setProgWidth);
      end
      if i ~= 1 then
        button.ProgressBars[i]:SetPoint("LEFT", button.ProgressBars[i-1], "RIGHT", setProgSpacer, 0);
      end
      button.ProgressBars[i]:Show();
      
      
      if setInfo[i].usable then
        button.ProgressBars[i]:SetColorTexture(app.colors.PINK_BAR_COLOR.r,app.colors.PINK_BAR_COLOR.g,app.colors.PINK_BAR_COLOR.b);
      else
        local color = app.MergeColors(setInfo[i].percCollected);
        button.ProgressBars[i]:SetColorTexture(color.r,color.g,color.b);
      end
    end
    
    if setInfo.numSets < #button.ProgressBars then
      for i = setInfo.numSets+1, #button.ProgressBars do
        button.ProgressBars[i]:Hide();
      end
    end
  end
  
  --Sets the Progress Bar and Color for set completion along bottom of the button.
  --if setInfo.topCollected == 0 then
  --  button.ProgressBar:Hide();
  --  button.AltProgressBar:Hide();
  --else
  --  button.ProgressBar:Show();
  --  if setInfo.completed then
  --    if setInfo.numUsableSets and setInfo.numUsableSets ~= setInfo.numFinishedSets then
  --      if setInfo.numUsableSets > 0 then
  --        button.ProgressBar:SetWidth(SET_PROGRESS_BAR_MAX_WIDTH * setInfo.numUsableSets / setInfo.numSets);
  --        button.ProgressBar:SetColorTexture(color.r, color.g, color.b);
  --        button.ProgressBar:Show();
  --      else
  --        button.ProgressBar:Hide();
  --      end
  --      if setInfo.numSets ~= 0 then
  --        button.AltProgressBar:SetWidth(SET_PROGRESS_BAR_MAX_WIDTH * setInfo.numFinishedSets / setInfo.numSets);
  --      else
  --        button.AltProgressBar:SetWidth(0);
  --      end
  --      button.AltProgressBar:Show();
  --    else
  --      button.ProgressBar:SetWidth(SET_PROGRESS_BAR_MAX_WIDTH * (setInfo.numFinishedSets or 1) / (setInfo.numSets or 1));
  --      button.ProgressBar:SetColorTexture(color.r, color.g, color.b);
  --      button.AltProgressBar:Hide();
  --    end
  --  else
  --    button.ProgressBar:SetWidth(SET_PROGRESS_BAR_MAX_WIDTH * setInfo.topCollected / setInfo.topTotal);
  --    button.ProgressBar:SetColorTexture(app.colors.IN_PROGRESS_FONT_COLOR.r, app.colors.IN_PROGRESS_FONT_COLOR.g, app.colors.IN_PROGRESS_FONT_COLOR.b);
  --    button.AltProgressBar:Hide();
  --  end
  --end
end

-----------------------------------------------------------------------------------------------------------
  --Scroll Frame--
-----------------------------------------------------------------------------------------------------------

--Select a set. Optional additional input to make it just choose the given set and not find a default set for it.
local function ScrollFrame_SelectSet(setID, notDefault)
  if type(setID) ~= "number" then
    if type(notDefault) == "number" then
      setID = notDefault;
    else
      setID = setID.selectedSetID;
    end
  end
  local baseID = GetBaseSetID(setID);
  
  --Loop through the buttons updating the current selection and new status.
  for i = 1, #ExS_ScrollFrame.buttons do 
    if ExS_ScrollFrame.buttons[i]:IsShown() and ExS_ScrollFrame.buttons[i].setID ~= nil then 
      ExS_ScrollFrame.buttons[i].SelectedTexture:SetShown(baseID == GetBaseSetID(ExS_ScrollFrame.buttons[i].setID));
      ExS_ScrollFrame.buttons[i].IconFrame:SetIconCoverShown(baseID == GetBaseSetID(ExS_ScrollFrame.buttons[i].setID));
      ExS_ScrollFrame.buttons[i].New:SetShown(ResetBaseSetNewStatus(ExS_ScrollFrame.buttons[i].setID));
    end
	end
  
  if (not notDefault) then--and (baseID == setID) then
    setID = GetDefaultSetIDForBaseSet(baseID);
  end
  
	WardrobeCollectionFrame.SetsCollectionFrame.selectedSetID = setID;
	ExS_ScrollFrame.selectedSetID = setID;
  DisplaySet(nil,setID);
end

local truncatedTooltip = false;
--Sets the scroll position and updates the buttons to have the data for where its scroll position is.
local function ScrollToOffset(offset, minimizeScrolling, setSet)
  --if not ExS_ButtonCount then return; end
  if truncatedTooltip then
    truncatedTooltip = false;
    GameTooltip:Hide();
  end
  
	local currButton = 1;
  local mutableOffset = offset;
  local setToSet;
  local topButtonNum = nil;
  
  if #BaseList > 0 then
    local index = 0;
    local offsetToSet = offset;
    
    local currTop = ExS_ScrollFrame.buttons[1].setID;
    local currOffset = 0;
    
    --Loop through the List, updating the buttons once we get to the offset.
    for _, baseSet in pairs(BaseList) do
      if currButton > #ExS_ScrollFrame.buttons then
        break;
      end
      index = index + 1;
      
      
      if minimizeScrolling and ((baseSet.setID == currTop) or (index == mutableOffset)) then
        if (mutableOffset - index) > 0 then 
          if (mutableOffset - index + 1) < ExS_ButtonCount then
            mutableOffset = index;
          else
            mutableOffset = mutableOffset - ExS_ButtonCount + 1;
          end
        end
        minimizeScrolling = false;
      end
      
      --If we need to select the set, set it if we are there.
      if setSet and index == offsetToSet then
        if type(setSet) == "number" then
          setToSet = setSet;
        else
          setToSet = baseSet.setID;
        end
        setSet = false;
      end
      
      --If we are past the offset (don't need to check max as currButton does that).
      --mutableOffset = math.floor(mutableOffset + 0.5); --was getting a weird floating point error
      if index >= mutableOffset then
        if not topButtonNum then topButtonNum = index end
        SetButtonData(ExS_ScrollFrame.buttons[currButton], baseSet);
        currButton = currButton + 1;
      end
    end
  end
  
  --If there are leftover buttons, hide them.
	for i = currButton, #ExS_ScrollFrame.buttons do
    --ExS_ScrollFrame.buttons[i]:SetShown(false);
		ExS_ScrollFrame.buttons[i]:Hide();
	end
  if setToSet then
    ScrollFrame_SelectSet(setToSet);
  end
  
  --local scrollMax = max(#BaseList - ExS_ButtonCount +1, ExS_ButtonCount);
  --ExS_ScrollFrame.scrollBar:SetMinMaxValues(1, scrollMax);
	--ExS_ScrollFrame.range = max(#BaseList,1);
  
  --if topButtonNum and topButtonNum == 1 then
  --  --ExS_ScrollFrame.scrollUp:Disable();
  --  --ExS_ScrollFrame.scrollBar.Back:Disable();
  --elseif topButtonNum and topButtonNum + #ExS_ScrollFrame.buttons - 1 >= scrollMax then
  --  --ExS_ScrollFrame.scrollDown:Disable();
  --  --ExS_ScrollFrame.scrollBar.Forward:Disable();
  --end
  
  --Update the scroll bar visual for our current scrolled position.
  ExS_ScrollFrame.scrollBar:SetValue(mutableOffset);
  ExS_ScrollFrame.scrollBar:Update()
end

--On scrolling update, scroll to offset
local function ExS_ScrollFrame_Update()
  local offset = ExS_ScrollFrame.scrollBar:GetValue();

  --if #BaseList > 0 then
    ScrollToOffset(offset, false, false);
  --end
end

--WIP
local function ScrollFrame_ScrollToSet(setID, id)
  if type(setID) == "table" then setID = tonumber(id); end
  WardrobeCollectionFrame:ClickTab(WardrobeCollectionFrameTab2);

  if NotUsedSets[setID] then 
    wipe(BaseList);
    table.insert(BaseList, NotUsedSets[setID]);
    ScrollToOffset(1, false, true);
    WardrobeCollectionFrameSearchBox:SetText("\""..NotUsedSets[setID].name.."\"");
    return;
  end
  local baseID = GetBaseSetID(setID);
  local offset = 1;
	local found = false;
	for _,set in pairs(BaseList) do
    if set.setID == baseID then
      found = true;
      break;
    end
    
    offset = offset + 1;
	end
  
  if found then
    ScrollToOffset(offset, true, setID);
  else
    ScrollToOffset(1);
  end
end

local keyTimer;
local function ScrollFrame_HandleKey(pKey, delay)
  if WardrobeCollectionFrame.SetsCollectionFrame.selectedSetID == nil or UnitAffectingCombat('player') then return; end
	if pKey ~= WARDROBE_DOWN_VISUAL_KEY and pKey ~= WARDROBE_UP_VISUAL_KEY and pKey ~= "RIGHT" and pKey ~= "LEFT" then
		ExS_ScrollFrame:SetPropagateKeyboardInput(true);
		return;
	end
	
  local baseID = GetBaseSetID(WardrobeCollectionFrame.SetsCollectionFrame.selectedSetID);
  
  if pKey == WARDROBE_DOWN_VISUAL_KEY or pKey == WARDROBE_UP_VISUAL_KEY then
    local offset = 0;
    local foundSet = false;
    for _,set in pairs(BaseList) do
      offset = offset + 1;
      if set.setID == baseID then
        foundSet = true;
        break;
      end
    end
        
    ExS_ScrollFrame:SetPropagateKeyboardInput(false);

    --Down was pressed, get the next set.
    if pKey == WARDROBE_DOWN_VISUAL_KEY then
      if not foundSet then
        ScrollToOffset(1, true, true);
      elseif offset < #BaseList then
        ScrollToOffset(offset + 1, true, true);
      end
    --Up was pressed, get the previous set.
    elseif pKey == WARDROBE_UP_VISUAL_KEY then
      if not foundSet then
        ScrollToOffset(1, true, true);
      elseif offset > 1 then
        ScrollToOffset(offset - 1, true, true);
      end
    end
    if not delay then delay = 0.45 end
    if keyTimer then
      keyTimer:Cancel()
    end
    keyTimer = C_Timer.NewTicker(delay, function() delay = max(delay*0.85,0.2); ScrollFrame_HandleKey(pKey, delay) end, 1)
  else
  --left or right were pushed, so cycle through the variant sets
    local variantSets = GetVariantSets(baseID);
    
    local ind = 1;
    for i = 1, #variantSets do
      if variantSets[i].setID == WardrobeCollectionFrame.SetsCollectionFrame.selectedSetID then
        if pKey == "RIGHT" then
          ind = i+1;
          if ind > #variantSets then ind = 1 end
        else
          ind = i-1;
          if ind <= 0 then ind = #variantSets end
        end
        break;
      end
    end
    ScrollFrame_SelectSet(variantSets[ind].setID, true)
  end
end

local function MarkSetAsFavorite(setID, markAsFav)
  local baseSet = GetSetByID(GetBaseSetID(setID));
  local favSet = GetSetByID(setID);
  
  favSet.favorite = markAsFav;
  ExS_Favorites[setID] = markAsFav or nil;
  
  --if setting it as fav, make it the base favorite set if there wasn't one already
  if markAsFav then
    if not baseSet.favoriteSetID then
      baseSet.favoriteSetID = setID;
    end
  else
    --else clear the favorite set ids
    favSet.favoriteSetID = nil;
    baseSet.favoriteSetID = nil;
    --and check if there is a different favorite to set as the favorite set
    local varSets = GetVariantSets(baseSet.setID);
    for i=1,#varSets do
      if varSets[i].favorite then
        --varSets[i].favoriteSetID = varSets[i].setID;
        baseSet.favoriteSetID = varSets[i].setID;
        break;
      end
    end
  end
  
  --Refresh the collection
  app.SortSets(BaseList, false);
  ExS_ScrollFrame_Update();
  if setID == ExS_ScrollFrame.selectedSetID then
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.FavoriteSetButton.backgroundTexture:SetDesaturated(not ExS_Favorites[ExS_ScrollFrame.selectedSetID]);
  end
end

local function FavoriteDropDown_Init(button)
  local baseButtonSetID = SetsFrame.GetBaseSetID(button.setID);
  local baseButtonSet = GetSetByID(baseButtonSetID);
  
  local setID = baseButtonSetID;
  if (baseButtonSet.favoriteSetID ~= nil) then
    setID = baseButtonSet.favoriteSetID
  else
    local baseSelectedSetID = SetsFrame.GetBaseSetID(ExS_ScrollFrame.selectedSetID);
    if (baseButtonSetID == baseSelectedSetID) then
      setID = ExS_ScrollFrame.selectedSetID;
    end
  end
  
  local variantSets, anyHidden = SetsFrame.GetVariantSets(baseButtonSetID, true);
  local set = GetSetByID(setID);
  local useDescription = (#variantSets > 1);
  local desc = set.description;
  if desc == nil then desc = set.name; end

  MenuUtil.CreateContextMenu(button, function(owner, root)
    root:CreateButton(LINK_TRANSMOG_OUTFIT,
        function() LinkSetInChat(setID); end
      )
      
    --Favorite button
    local text;
    local func;
    if baseButtonSet.favoriteSetID then
      if useDescription then
        text = format(TRANSMOG_SETS_UNFAVORITE_WITH_DESCRIPTION, desc);
      else
        text = TRANSMOG_ITEM_UNSET_FAVORITE;
      end
      func = function() MarkSetAsFavorite(baseButtonSet.favoriteSetID, false); end
    else
      local targetSetID = WardrobeCollectionFrame.SetsCollectionFrame:GetDefaultSetIDForBaseSet(button.setID);
      if useDescription then
        text = format(TRANSMOG_SETS_FAVORITE_WITH_DESCRIPTION, desc);
      else
        text = TRANSMOG_ITEM_SET_FAVORITE;
      end
      func = function() MarkSetAsFavorite(setID, true); end
    end
    root:CreateButton(text, func);
  
    -- Hide All Variants of Set
    if ExS_Settings.disableHideSetButton then
        local disHSb = root:CreateButton(app.GetLocalizedString("HideSetsButtonDisabled"), nil)
        disHSb:SetEnabled(false);
    else
      --No sets hidden, so hiding all sets.
      if not anyHidden then
        root:CreateButton(app.GetLocalizedString("HideAllVersions"),
            function(button)
              local baseSetID = GetBaseSetID(button.setID);
              
              local varSets = VariantSets[baseSetID];
              if not varSets then
                varSets = {NotUsedSets[baseSetID]};
              end
              
              local hiddenLabel = tonumber(WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Text:GetText());
              for i=1, #varSets do
                if not ExS_HiddenSets[CurrArmorType][varSets[i].setID] then
                  ExS_HiddenSets[CurrArmorType][varSets[i].setID] = true;
                  hiddenLabel = hiddenLabel + 1;
                end
              end
              WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Text:SetText(hiddenLabel);
              
              if GetBaseSetID(ExS_ScrollFrame.selectedSetID) == baseSetID then
                local selectedSetID = ExS_ScrollFrame.selectedSetID;
                ExS_HiddenSets[CurrArmorType][selectedSetID] = nil;
                HideSet(ExS_ScrollFrame.selectedSetID);
                ExS_HiddenSets[CurrArmorType][selectedSetID] = true;
              elseif not ExS_Settings.showHiddenSets then
                RemoveHiddenSetsFromBaseList();
              end
            end,
            button
          )
      else --at least one set is hidden, so show all sets.
        root:CreateButton(app.GetLocalizedString("ShowAllVersions"),
            function(button)
              local baseSetID = GetBaseSetID(button.setID);
              
              local varSets = VariantSets[baseSetID];
              if not varSets then
                varSets = {NotUsedSets[baseSetID]};
              end
              
              local hiddenLabel = tonumber(WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Text:GetText());
              for i=1, #varSets do
                if ExS_HiddenSets[CurrArmorType][varSets[i].setID] then
                  ExS_HiddenSets[CurrArmorType][varSets[i].setID] = nil;
                  hiddenLabel = hiddenLabel - 1;
                end
              end
              WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Text:SetText(hiddenLabel);
              if GetBaseSetID(ExS_ScrollFrame.selectedSetID) == baseSetID then
                WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.HiddenSetButton.backgroundTexture:SetTexCoord(.5,1,0,1);
              end
            end,
            button
          )
      end
    end
    
    -- Cancel
    root:CreateSpacer();
    local cancel = root:CreateButton(CANCEL,function() end);
    cancel:SetResponse(MenuResponse.CloseAll);
    end)
end

--function to handle toggling show/hiding hidden sets.
local function ShowHideSetsToggle()
  if ExS_Settings.showHiddenSets then
    ExS_Settings.showHiddenSets = false;
    while ExS_HiddenSets[CurrArmorType][SetsFrame.selectedSetID] do
      HideSet(ExS_ScrollFrame.selectedSetID);
    end
    RemoveHiddenSetsFromBaseList();
    --WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Icon:SetAtlas("worldquest-icon-raid");
    WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Icon:SetTexCoord(0,.5,0,1);
  else
    ExS_Settings.showHiddenSets = true;
    wipe(BaseList);
    for a,b in pairs(BaseSets) do
      tinsert(BaseList, b);
    end
    app.SortSets(BaseList, false);
    ScrollFrame_ScrollToSet(ExS_ScrollFrame.selectedSetID);
    --WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Icon:SetAtlas("worldquest-icon-dungeon");
    WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Icon:SetTexCoord(.5,1,0,1);
  end
end

local scrollBarInit = false;
local function CreateScrollbar()
  if scrollBarInit then return; end
  scrollBarInit = true;

	WardrobeCollectionFrame.SetsCollectionFrame.ListContainer:Hide();
  WardrobeCollectionFrame.SetsCollectionFrame.ListContainer:SetScript("OnLoad",nil);
  WardrobeCollectionFrame.SetsCollectionFrame.ListContainer:SetScript("OnShow",nil);
  WardrobeCollectionFrame.SetsCollectionFrame.ListContainer:SetScript("OnHide",nil);
  WardrobeCollectionFrame.SetsCollectionFrame.ListContainer:SetScript("OnEvent",nil);
	
	WardrobeCollectionFrame.SetsCollectionFrame.ExS_ScrollFrame = CreateFrame("ScrollFrame", "ExS_ScrollFrame", WardrobeCollectionFrame.SetsCollectionFrame, "HybridScrollFrameTemplate");
	ExS_ScrollFrame = WardrobeCollectionFrame.SetsCollectionFrame.ExS_ScrollFrame;
  ExS_ScrollFrame:SetPoint("TOPLEFT",WardrobeCollectionFrame.SearchBox,"BOTTOMLEFT",-10,-6);
  ExS_ScrollFrame:SetPoint("BOTTOMRIGHT",WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame,"BOTTOMLEFT",-7,2);
  ExS_ScrollFrame:Show()
  ExS_ScrollFrame.offset = 0;
	--ExS_ScrollFrame.scrollBar = CreateFrame("Slider", "SetCollectionUngroupScrollFrameScrollBar", ExS_ScrollFrame, "HybridScrollBarTrimTemplate");
	ExS_ScrollFrame.scrollBar = CreateFrame("Slider", "SetCollectionUngroupScrollFrameScrollBar", ExS_ScrollFrame, "MinimalScrollBar");
  
  ExS_ScrollFrame.scrollBar.wheelPanScalar = 1;
  --ExS_ScrollFrame.scrollBar:EnableSnapToInterval()
  
  for a,b in pairs(CallbackRegistryMixin) do
    ExS_ScrollFrame.scrollBar[a] = b;
  end
  ExS_ScrollFrame.scrollBar:OnLoad()
  ExS_ScrollFrame.scrollBar:RegisterCallback("OnScroll", function(_,val)
      local newVal = (#BaseList-ExS_ButtonCount)*val
      local newValFloor = floor(newVal+0.5)+1;
      ScrollToOffset(newValFloor, false, false);
    end)
  
  --Moving the scrollBar to be in the right place
	ExS_ScrollFrame.scrollBar:SetPoint("TOPRIGHT", ExS_ScrollFrame, "TOPRIGHT", -4, -4)
	ExS_ScrollFrame.scrollBar:SetPoint("BOTTOMLEFT", ExS_ScrollFrame, "BOTTOMRIGHT", -15, 7);
  WardrobeCollectionFrame.SetsCollectionFrame.LeftInset:SetWidth(282);
  WardrobeCollectionFrame.SetsCollectionFrame.RightInset:SetPoint("TOPLEFT", WardrobeCollectionFrame.SetsCollectionFrame, "TOPLEFT", 283,0)
  WardrobeCollectionFrame.SetsCollectionFrame.RightInset:SetPoint("BOTTOMRIGHT", WardrobeCollectionFrame.SetsCollectionFrame, "BOTTOMRIGHT", 3,0)

	ExS_ScrollFrame.scrollBar:SetScript("OnValueChanged", function(self, val)
          self.scrollValue = val;
          self:GetParent():SetVerticalScroll(val/select(2,self:GetMinMaxValues()));
          ExS_ScrollFrame.scrollBar:SetScrollPercentage((val-1)/(#BaseList-ExS_ButtonCount))
        end);
  
	--HybridScrollFrame_CreateButtons(ExS_ScrollFrame, "WardrobeSetsScrollFrameButtonTemplate", ExS_ScrollFrame:GetHeight()/ExS_ButtonCount+2, 0);--44
  
  ExS_ScrollFrame.scrollBar:SetValueStep(1);
  ExS_ScrollFrame.scrollBar:SetObeyStepOnDrag(true);
  ExS_ScrollFrame.stepSize = 1;
  ExS_ScrollFrame:SetVerticalScroll(0);
  ExS_ScrollFrame.buttons = {}
	--for _, button in pairs(ExS_ScrollFrame.buttons) do
  local buttonHeight = (ExS_ScrollFrame:GetHeight()-1.5*(ExS_ButtonCount-1))/(ExS_ButtonCount+1)
  local buttonWidth = 205--ExS_ScrollFrame:GetWidth()-30, unlike height, width doesn't get updated this frame so magic number
  
  
  for i=1,ExS_ButtonCount do
    ExS_ScrollFrame.buttons[i] = CreateFrame("BUTTON", "ExS_ScrollFrameButton"..i, ExS_ScrollFrame, "WardrobeSetsScrollFrameButtonTemplate");
    if i == 1 then
      ExS_ScrollFrame.buttons[i]:SetPoint("TOPLEFT", ExS_ScrollFrame, "TOPLEFT", 44, 0);
      ExS_ScrollFrame.buttons[i]:SetPoint("BOTTOMRIGHT", ExS_ScrollFrame, "TOPLEFT", 44+buttonWidth, 0-buttonHeight);
    else
      ExS_ScrollFrame.buttons[i]:SetPoint("TOPLEFT", ExS_ScrollFrame.buttons[i-1], "BOTTOMLEFT", 0, -2);
      ExS_ScrollFrame.buttons[i]:SetPoint("BOTTOMRIGHT", ExS_ScrollFrame.buttons[i-1], "BOTTOMLEFT", 0+buttonWidth, -2-buttonHeight);
    end
    --ExS_ScrollFrame.buttons[i]:SetHeight(buttonHeight)--42);
    --ExS_ScrollFrame.buttons[i]:SetWidth(buttonWidth)--42);
		ExS_ScrollFrame.buttons[i]:RegisterForClicks("AnyUp");
		ExS_ScrollFrame.buttons[i]:SetScript("OnClick", function(pSelf, pButton, pDown)
			if pButton == "LeftButton" then
        if ( IsModifiedClick("CHATLINK") ) then
          local setID = ExS_ScrollFrame.buttons[i].setID;
          local baseSelectedSetID = SetsFrame.GetBaseSetID(ExS_ScrollFrame.selectedSetID);
          if (ExS_ScrollFrame.buttons[i].setID == baseSelectedSetID) then
            setID = ExS_ScrollFrame.selectedSetID;
          end
          if app.devMode then
            print("Set: ",setID);
          else
            LinkSetInChat(setID);
          end
        else
          ScrollFrame_SelectSet(pSelf.setID);
        end
			elseif pButton == "RightButton" then
        FavoriteDropDown_Init(ExS_ScrollFrame.buttons[i]);
			end
		end)
    ExS_ScrollFrame.buttons[i]:SetScript("OnMouseUp", nil);--maybe
    ExS_ScrollFrame.buttons[i]:SetScript("OnEnter", function()
        if ExS_ScrollFrame.buttons[i].Name:IsTruncated() or ExS_ScrollFrame.buttons[i].Label:IsTruncated() then
          GameTooltip:SetOwner(ExS_ScrollFrame.buttons[i], "ANCHOR_NONE");
          GameTooltip:SetPoint("TOPLEFT",ExS_ScrollFrame.buttons[i],"TOPRIGHT",0,2)
          GameTooltip_SetTitle(GameTooltip, ExS_ScrollFrame.buttons[i].Name:GetText(), NORMAL_FONT_COLOR, true);
          GameTooltip:AddLine(ExS_ScrollFrame.buttons[i].Label:GetText(),WHITE_FONT_COLOR.r,WHITE_FONT_COLOR.g,WHITE_FONT_COLOR.b);
          GameTooltip:Show();
          truncatedTooltip = true;
        end
      end)
    ExS_ScrollFrame.buttons[i]:SetScript("OnLeave", function()
      if ExS_ScrollFrame.buttons[i].Name:IsTruncated() or ExS_ScrollFrame.buttons[i].Label:IsTruncated() and GameTooltip:IsShown() then
        GameTooltip:Hide();
        truncatedTooltip = false;
      end
    end);

    ExS_ScrollFrame.buttons[i].Name:SetWidth(173);
    ExS_ScrollFrame.buttons[i].Name:SetWordWrap(false);
    ExS_ScrollFrame.buttons[i].Label:SetWidth(185);
    ExS_ScrollFrame.buttons[i].Label:SetWordWrap(false);

    ExS_ScrollFrame.buttons[i].NumSets = CreateFrame("Frame", nil, ExS_ScrollFrame.buttons[i]);
    ExS_ScrollFrame.buttons[i].NumSets:SetAllPoints();
    ExS_ScrollFrame.buttons[i].NumSets.icon = ExS_ScrollFrame.buttons[i].NumSets:CreateTexture(nil, "BACKGROUND");
    ExS_ScrollFrame.buttons[i].NumSets.icon:SetPoint("TOPRIGHT",ExS_ScrollFrame.buttons[i].NumSets, "TOPRIGHT", -8,-8);
    ExS_ScrollFrame.buttons[i].NumSets.icon:SetSize(10,10);
    ExS_ScrollFrame.buttons[i].NumSets.icon:SetTexture([[Interface\Addons\ExtendedSets\textures\multipleSymbol.tga]]);
    ExS_ScrollFrame.buttons[i].NumSets.icon:SetVertexColor(.8,.7,.4,.65);

    ExS_ScrollFrame.buttons[i].NumSets.label = ExS_ScrollFrame.buttons[i].NumSets:CreateFontString(nil, "OVERLAY", "GameTooltipText")
    ExS_ScrollFrame.buttons[i].NumSets.label:SetPoint("RIGHT",ExS_ScrollFrame.buttons[i].NumSets.icon,"LEFT",-1,0);
    ExS_ScrollFrame.buttons[i].NumSets.label:SetText("1");
    ExS_ScrollFrame.buttons[i].NumSets.label:SetTextColor(.8,.7,.4,.65);

    ExS_ScrollFrame.buttons[i].TradingPost = CreateFrame("Frame", nil, ExS_ScrollFrame.buttons[i]);
    ExS_ScrollFrame.buttons[i].TradingPost:SetAllPoints();
    ExS_ScrollFrame.buttons[i].TradingPost.icon = ExS_ScrollFrame.buttons[i].TradingPost:CreateTexture(nil, "BACKGROUND");
    ExS_ScrollFrame.buttons[i].TradingPost.icon:SetPoint("BOTTOMRIGHT",ExS_ScrollFrame.buttons[i].TradingPost, "BOTTOMRIGHT", -1,4);
    ExS_ScrollFrame.buttons[i].TradingPost.icon:SetSize(12,12);
    ExS_ScrollFrame.buttons[i].TradingPost.icon:SetTexture(4696085);
    ExS_ScrollFrame.buttons[i].TradingPost.icon:SetDesaturation(.4);
    ExS_ScrollFrame.buttons[i].TradingPost.icon:SetVertexColor(.9,.85,.1,.45);
    ExS_ScrollFrame.buttons[i].TradingPost.icon:SetTexCoord(.2,.95,.1,.9);
    ExS_ScrollFrame.buttons[i].TradingPost.icon:SetRotation(math.pi);

    ExS_ScrollFrame.buttons[i].Remix = CreateFrame("Frame", nil, ExS_ScrollFrame.buttons[i]);
    ExS_ScrollFrame.buttons[i].Remix:SetAllPoints();
    ExS_ScrollFrame.buttons[i].Remix.icon = ExS_ScrollFrame.buttons[i].Remix:CreateTexture(nil, "BACKGROUND");
    ExS_ScrollFrame.buttons[i].Remix.icon:SetPoint("BOTTOMRIGHT",ExS_ScrollFrame.buttons[i].Remix, "BOTTOMRIGHT", -1,4);
    ExS_ScrollFrame.buttons[i].Remix.icon:SetSize(20,20);
    ExS_ScrollFrame.buttons[i].Remix.icon:SetTexture([[Interface\Addons\ExtendedSets\textures\Remix_icon.tga]]);
    ExS_ScrollFrame.buttons[i].Remix.icon:SetVertexColor(1,1,1,.3);

    ExS_ScrollFrame.buttons[i].RemixLeg = CreateFrame("Frame", nil, ExS_ScrollFrame.buttons[i]);
    ExS_ScrollFrame.buttons[i].RemixLeg:SetAllPoints();
    ExS_ScrollFrame.buttons[i].RemixLeg.icon = ExS_ScrollFrame.buttons[i].RemixLeg:CreateTexture(nil, "BACKGROUND");
    ExS_ScrollFrame.buttons[i].RemixLeg.icon:SetPoint("BOTTOMRIGHT",ExS_ScrollFrame.buttons[i].RemixLeg, "BOTTOMRIGHT", -1,4);
    ExS_ScrollFrame.buttons[i].RemixLeg.icon:SetSize(20,20);
    ExS_ScrollFrame.buttons[i].RemixLeg.icon:SetTexture([[Interface\Addons\ExtendedSets\textures\Remix_legion_icon.tga]]);
    ExS_ScrollFrame.buttons[i].RemixLeg.icon:SetVertexColor(1,1,1,.6);

    ExS_ScrollFrame.buttons[i].ProgressBars = {};
    ExS_ScrollFrame.buttons[i].ProgressBars[1] = ExS_ScrollFrame.buttons[i].ProgressBar;
    ExS_ScrollFrame.buttons[i].ProgressBar:SetHeight(2);
    
    --button.AltProgressBar = button:CreateTexture(nil, "ARTWORK");
    --button.AltProgressBar:SetDrawLayer("ARTWORK", -1);
    --button.AltProgressBar:SetPoint("BOTTOMLEFT", button.Background, "BOTTOMLEFT", 2, 2);
    --button.AltProgressBar:SetSize(204,2);
    --button.AltProgressBar:SetColorTexture(0.78, 0.32, 0.06);
    --button.AltProgressBar:Show();
	end
  
  ExS_ScrollFrame.scrollBar:SetObeyStepOnDrag(true);
	


	ExS_ScrollFrame:SetScript("OnKeyDown", function(pSelf, pKey)
		ScrollFrame_HandleKey(pKey);
	end);
	ExS_ScrollFrame:SetScript("OnKeyUp", function(pSelf, pKey)
		if keyTimer then
      keyTimer:Cancel();
      keyTimer = nil;
    end
	end);
  
  
  
  -- Hidden Set Button --
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.HiddenSetButton = CreateFrame("Frame", "ExS_HiddenSetButton", WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.HiddenSetButton:SetSize(16,20);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.HiddenSetButton:SetPoint("RIGHT", WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.VariantSetsDropdown, "LEFT", -4, 0);

  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.HiddenSetButton.backgroundTexture = WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.HiddenSetButton:CreateTexture(nil, "BACKGROUND");
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.HiddenSetButton.backgroundTexture:SetAllPoints();
  
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.HiddenSetButton.backgroundTexture:SetTexture([[Interface\Addons\ExtendedSets\textures\ShowHideIcons.tga]]);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.HiddenSetButton.backgroundTexture:SetTexCoord(0,.5,0,1);

  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.HiddenSetButton:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT");
    if ExS_HiddenSets[CurrArmorType][WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.setID] then
      GameTooltip_SetTitle(GameTooltip, app.GetLocalizedString("ShowSet"), NORMAL_FONT_COLOR, true);
      if ExS_Settings.disableHideSetButton then
        GameTooltip_AddErrorLine(GameTooltip, ADDON_DISABLED);
      end
    else
      GameTooltip_SetTitle(GameTooltip, app.GetLocalizedString("HideSet"), NORMAL_FONT_COLOR, true);
      if ExS_Settings.disableHideSetButton then
        GameTooltip_AddErrorLine(GameTooltip, ADDON_DISABLED);
      end
    end
    GameTooltip:Show();
  end);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.HiddenSetButton:SetScript("OnLeave", function(self)
    GameTooltip:Hide();
  end);
  
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.HiddenSetButton:SetScript("OnMouseUp", function(pSelf, pButton, pDown)
    if pButton == "LeftButton" and not ExS_Settings.disableHideSetButton then
      local setID = WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.setID;
      HideSet(setID);
      ExS_HiddenSets[CurrArmorType][setID] = not ExS_HiddenSets[CurrArmorType][setID] or nil;
      local hiddenCount = tonumber(WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Text:GetText());
      if ExS_HiddenSets[CurrArmorType][setID] then hiddenCount = hiddenCount + 1;
      else hiddenCount = hiddenCount - 1; end
      WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Text:SetText(hiddenCount);
    end
  end);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.HiddenSetButton:SetShown(ExS_Settings.extraButtonToggles[4]);
  
  -- Favorite Set Button --
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.FavoriteSetButton = CreateFrame("Frame", "ExS_FavoriteSetButton", WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.FavoriteSetButton:SetSize(16,20);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.FavoriteSetButton:SetPoint("RIGHT", WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.HiddenSetButton, "LEFT", -2, 0);

  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.FavoriteSetButton.backgroundTexture = WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.FavoriteSetButton:CreateTexture(nil, "BACKGROUND");
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.FavoriteSetButton.backgroundTexture:SetPoint("CENTER");
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.FavoriteSetButton.backgroundTexture:SetSize(22,22);
  
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.FavoriteSetButton.backgroundTexture:SetAtlas("PetJournal-FavoritesIcon");

  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.FavoriteSetButton:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT");
    if ExS_HiddenSets[CurrArmorType][WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.setID] then
      GameTooltip_SetTitle(GameTooltip, app.GetLocalizedString("MarkSetFav"), NORMAL_FONT_COLOR, true);
    else
      GameTooltip_SetTitle(GameTooltip, app.GetLocalizedString("MarkSetNotFav"), NORMAL_FONT_COLOR, true);
    end
    GameTooltip:Show();
  end);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.FavoriteSetButton:SetScript("OnLeave", function(self)
    GameTooltip:Hide();
  end);
  
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.FavoriteSetButton:SetScript("OnMouseUp", function(pSelf, pButton, pDown)
    if pButton == "LeftButton" then
      local setID = WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.setID;
      MarkSetAsFavorite(setID, not ExS_Favorites[setID]);
    end
  end);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.FavoriteSetButton:SetShown(ExS_Settings.extraButtonToggles[3]);
  
  -- Link Outfit Button --
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LinkOutfitButton = CreateFrame("Frame", "ExS_LinkOutfitButton", WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LinkOutfitButton:SetSize(16,20);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LinkOutfitButton:SetPoint("RIGHT", WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.FavoriteSetButton, "LEFT", -2, 0);

  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LinkOutfitButton.backgroundTexture = WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LinkOutfitButton:CreateTexture(nil, "BACKGROUND");
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LinkOutfitButton.backgroundTexture:SetAllPoints();
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LinkOutfitButton.backgroundTexture:SetAtlas("poi-transmogrifier");

  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LinkOutfitButton:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT");
    GameTooltip_SetTitle(GameTooltip, LINK_TRANSMOG_OUTFIT, NORMAL_FONT_COLOR, true);
    GameTooltip:Show();
  end);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LinkOutfitButton:SetScript("OnLeave", function(self)
    GameTooltip:Hide();
  end);
  
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LinkOutfitButton:SetScript("OnMouseUp", function(pSelf, pButton, pDown)
    if pButton == "LeftButton" then
      LinkSetInChat(ExS_ScrollFrame.selectedSetID);
    end
  end);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.FavoriteSetButton:SetShown(ExS_Settings.extraButtonToggles[2]);
  
  -- Grant as Preceding Variant (Upgrade) icon --
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.UpgradeIcon = CreateFrame("Frame", "ExS_UpgradeIcon", WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.UpgradeIcon:SetSize(20,24);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.UpgradeIcon:SetPoint("TOPLEFT", WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame, "TOPLEFT", 6, -6);

  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.UpgradeIcon.backgroundTexture = WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.UpgradeIcon:CreateTexture(nil, "BACKGROUND");
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.UpgradeIcon.backgroundTexture:SetAllPoints();
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.UpgradeIcon.backgroundTexture:SetTexture([[Interface\Addons\ExtendedSets\textures\Upgrade.tga]]);

  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.UpgradeIcon:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT");
    GameTooltip_SetTitle(GameTooltip, app.GetLocalizedString("CanUnlockByCompletingHigherTierTT"), NORMAL_FONT_COLOR, true);
    GameTooltip:Show();
  end);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.UpgradeIcon:SetScript("OnLeave", function(self)
    GameTooltip:Hide();
  end);
  
  -- Hidden Set Count --
  WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount = CreateFrame("Frame", nil, WardrobeCollectionFrame.SetsCollectionFrame);
  WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount:SetSize(40,20);
  WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount:SetPoint("BOTTOMRIGHT", WardrobeCollectionFrame.SetsCollectionFrame, "TOPRIGHT", 0, 6);

  WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Icon = WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount:CreateTexture(nil, "BACKGROUND");
  WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Icon:SetPoint("RIGHT");
  WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Icon:SetSize(16,16);
  --WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Icon:SetAtlas("worldquest-icon-dungeon");
  WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Icon:SetTexture([[Interface\Addons\ExtendedSets\textures\ShowHideIcons.tga]]);
  if ExS_Settings.showHiddenSets then
    WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Icon:SetTexCoord(.5,1,0,1);
  else
    WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Icon:SetTexCoord(0,.5,0,1);
  end
  
  WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Text = WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount:CreateFontString(nil, "OVERLAY", "GameTooltipText");
  WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Text:SetPoint("RIGHT", WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Icon, "LEFT", -2,0);
  WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Text:SetJustifyH("RIGHT");
  WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Text:SetText("1");
  
  local function SetHiddenSetsTooltip()
    local str = WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount.Text:GetText()..app.GetLocalizedString("CountSetsHidden")
    GameTooltip_SetTitle(GameTooltip, str, NORMAL_FONT_COLOR, true);
    if ExS_Settings.showHiddenSets then
      str = app.GetLocalizedString("HideHiddenSetsTT")
    else
      str = app.GetLocalizedString("ShowHiddenSetsTT")
    end
    GameTooltip:AddLine(str,.55,.55,.7);
    GameTooltip:Show();
  end
  
  WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT");
    SetHiddenSetsTooltip();
  end);
  WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount:SetScript("OnLeave", function(self)
    GameTooltip:Hide();
  end);
  
  WardrobeCollectionFrame.SetsCollectionFrame.HiddenSetsCount:SetScript("OnMouseUp", function(pSelf, pButton, pDown)
    ShowHideSetsToggle();
    SetHiddenSetsTooltip();
  end);
end

----
-- Helper for FILTER DropDown buttons
----
local function ReInitSets(force, keepLabel)
  local setType;
  for i = 1, 5 do
    if (ArmorTypeRadioIsChecked[i]) then
      setType = i;
      break;
    end
  end
  InitializeSets(setType, force, keepLabel);
end

----
-- Helper function to set up the extra buttons after a visibility toggle for them has been triggered.
----
local function UpdateExtraButtons()
  local rightMostButton = nil;
  if WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.VariantSetsDropdown:IsShown() then
    rightMostButton = WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.VariantSetsDropdown;
  end
  
  local buttons = {
      WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.AHButton,
      WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LinkOutfitButton,
      WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.FavoriteSetButton,
      WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.HiddenSetButton
  }
  
  for i=#buttons,1,-1 do
    buttons[i]:SetShown(ExS_Settings.extraButtonToggles[i]);
    if ExS_Settings.extraButtonToggles[i] then
      if rightMostButton then
        buttons[i]:SetPoint("RIGHT", rightMostButton, "LEFT", -2, 0);
      else
        buttons[i]:SetPoint("RIGHT", WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.VariantSetsDropdown, "RIGHT", 0, 0);
      end
      rightMostButton = buttons[i];
    end
  end
end

----
--Helper function for easily making a checkbox button for the filter dropdown menu.
----
local function AddSimpleCheckbox(root, labelName, variableAsString)
  local button = root:CreateCheckbox(labelName, 
        function() return ExS_Settings[variableAsString] end,
        function()
          ExS_Settings[variableAsString] = not ExS_Settings[variableAsString];
          
          ReInitSets(true, true);
        end)
  button:SetResponse(MenuResponse.Refresh);
  return button;
end

local colorTest = {1,.9,.8};

local colorFilterCheck = false;
----
-- Function to fill in the Filter dropdown list.
-- owner is the dropdown button, root is the start of the list
----
local function ExS_FilterDropDown_Init(owner, root)--self, level, menuList)
  if not WardrobeCollectionFrame:IsShown() then return; end
  
  if app.devColor then
    local colorCheck;
    colorCheck = root:CreateCheckbox("Color Filter",
      function() return colorFilterCheck end,
      function(self) 
          if colorFilterCheck then
            colorFilterCheck = false;
            colorCheck:DeactivateSubmenu();
          else
            colorFilterCheck = true;
            colorCheck.deactivateSubmenu = false;
          end
          owner:CloseMenu();
          owner:OpenMenu();
        end)
    if not colorFilterCheck then colorCheck:DeactivateSubmenu() else colorCheck.deactivateSubmenu = false end
    colorCheck:SetResponse(MenuResponse.Refresh);
    
    local function Initializer(frame, description, menu)
      --local fontString = MenuVariants.CreateFontString(frame);
      --frame.fontString = fontString;
      --frame.fontString:SetTextToFit("Color Filter");
      local colorSwatch = frame:AttachTemplate("ColorSwatchTemplate");
      --colorSwatch = colorCheck:AttachTemplate("ColorSwatchTemplate");
      colorSwatch:SetPoint("CENTER");
      colorSwatch:SetSize(12, 12);
      colorSwatch:SetColorRGB(colorTest[1], colorTest[2], colorTest[3]);
    end
    
    colorCheck:AddInitializer(Initializer);

		--colorCheck.colorSwatch = colorCheck:AttachTemplate("ColorSwatchTemplate");
		--colorCheck.colorSwatch:SetPoint("RIGHT",-10,0);
		--colorCheck.colorSwatch:SetSize(16, 16);
		--colorCheck.colorSwatch:SetColorRGB(colorTest[1], colorTest[2], colorTest[3]);
    
    local colorPick = colorCheck:CreateColorSwatch("Color Picker",function(color,mouseButton,desc,d)
        
        info = {
            ["r"] = color.r,
            ["g"] = color.g,
            ["b"] = color.b  }
        
        info.swatchFunc = function()
            local r,g,b = ColorPickerFrame:GetColorRGB();
            color:SetRGB(r,g,b);
            colorTest = {r,g,b};
          end;
          
        info.cancelFunc = function()
            local r,g,b = ColorPickerFrame:GetPreviousValues();
            color:SetRGB(r,g,b);
            colorTest = {r,g,b};
          end;
        
        ColorPickerFrame:SetupColorPickerAndShow(info);
      end,
      CreateColor(colorTest[1],colorTest[2],colorTest[3])
      )
    colorPick:SetResponse(MenuResponse.Refresh);
    
    colorCheck:CreateSpacer();
    
    local exactness = colorCheck:CreateButton("Color Exactness",nil)
    local subExact = exactness:CreateRadio("High",function() return true; end,function() a = not a; end)
      subExact:SetResponse(MenuResponse.Refresh);
    subExact = exactness:CreateRadio("Medium",function() return true; end,function() a = not a; end)
      subExact:SetResponse(MenuResponse.Refresh);
    subExact = exactness:CreateRadio("Low",function() return true; end,function() a = not a; end)
      subExact:SetResponse(MenuResponse.Refresh);
    
    colorCheck:CreateSpacer();
    
    local subButton = colorCheck:CreateCheckbox("Include Primary Set Color",
        function() return true end,
        function() a = not a end)
      subButton:SetResponse(MenuResponse.Refresh);
    subButton = colorCheck:CreateCheckbox("Include Secondary Set Color",
        function() return true end,
        function() a = not a end)
      subButton:SetResponse(MenuResponse.Refresh);
    subButton = colorCheck:CreateCheckbox("Include Tertiary Set Color",
        function() return true end,
        function() a = not a end)
      subButton:SetResponse(MenuResponse.Refresh);
    subButton = colorCheck:CreateCheckbox("Include Quaternary Set Color",
        function() return true end,
        function() a = not a end)
      subButton:SetResponse(MenuResponse.Refresh);
    subButton = colorCheck:CreateCheckbox("Include Quinary Set Color",
        function() return true end,
        function() a = not a end)
      subButton:SetResponse(MenuResponse.Refresh);
  end
 
  --Collected Checkbox
  local button = root:CreateCheckbox(COLLECTED, 
        function() return C_TransmogSets.GetBaseSetsFilter(LE_TRANSMOG_SET_FILTER_COLLECTED) == true end,
        function()
          local state = not C_TransmogSets.GetBaseSetsFilter(LE_TRANSMOG_SET_FILTER_COLLECTED);
          C_TransmogSets.SetBaseSetsFilter(LE_TRANSMOG_SET_FILTER_COLLECTED, state);

          ReInitSets(true, true);
        end)
  button:SetResponse(MenuResponse.Refresh);
  
  --Not Collected Checkbox
  button = root:CreateCheckbox(NOT_COLLECTED, 
        function() return C_TransmogSets.GetBaseSetsFilter(LE_TRANSMOG_SET_FILTER_UNCOLLECTED) == true end,
        function()
          local state = not C_TransmogSets.GetBaseSetsFilter(LE_TRANSMOG_SET_FILTER_UNCOLLECTED);
          C_TransmogSets.SetBaseSetsFilter(LE_TRANSMOG_SET_FILTER_UNCOLLECTED, state);

          ReInitSets(true, true);
        end)
  button:SetResponse(MenuResponse.Refresh);
        
  root:CreateSpacer();
  
  --PvE
  button = root:CreateCheckbox(TRANSMOG_SET_PVE, 
        function() return C_TransmogSets.GetBaseSetsFilter(LE_TRANSMOG_SET_FILTER_PVE) == true end,
        function()
          local state = not C_TransmogSets.GetBaseSetsFilter(LE_TRANSMOG_SET_FILTER_PVE);
          C_TransmogSets.SetBaseSetsFilter(LE_TRANSMOG_SET_FILTER_PVE, state);

          ReInitSets(true, true);
        end)
  --button:SetTooltip(function(tooltip, elementDescription)
  --      GameTooltip_SetTitle(tooltip, MenuUtil.GetElementText(elementDescription));
  --      GameTooltip_AddInstructionLine(tooltip, "Test Tooltip Instruction");
  --      GameTooltip_AddNormalLine(tooltip, "Test Tooltip Normal Line");
  --      GameTooltip_AddErrorLine(tooltip, "Test Tooltip Colored Line");
  --  end)
  button:SetResponse(MenuResponse.Refresh);
  
  --PvP
  button = root:CreateCheckbox(TRANSMOG_SET_PVP, 
        function() return C_TransmogSets.GetBaseSetsFilter(LE_TRANSMOG_SET_FILTER_PVP) == true end,
        function()
          local state = not C_TransmogSets.GetBaseSetsFilter(LE_TRANSMOG_SET_FILTER_PVP);
          C_TransmogSets.SetBaseSetsFilter(LE_TRANSMOG_SET_FILTER_PVP, state);

          ReInitSets(true, true);
        end)
  button:SetResponse(MenuResponse.Refresh);
  
  root:CreateDivider();
  
  --Other Faction
  button = AddSimpleCheckbox(root, factionNames.opposingFaction, "displayOtherFaction");
  
  --Show/Hide other class sets for player's armor weight
  button = AddSimpleCheckbox(root, app.GetLocalizedString("ShowOnlyMyClass"), "displayOnlyMyClass");
  
  --Show/Hide only raid sets
  button = AddSimpleCheckbox(root, app.GetLocalizedString("ShowOnlyRaidSets"), "showOnlyRaidSets");
  
  --Show/Hide no longer obtainable sets
  button = AddSimpleCheckbox(root, app.GetLocalizedString("HideNoLongerObtain"), "hideNoLongerObtainable");
  
  --Show/Hide never obtainable sets
  button = AddSimpleCheckbox(root, app.GetLocalizedString("HideNeverObtain2"), "hideNeverObtainableArmor");
  
  --Show/Hide trading post sets
  button = AddSimpleCheckbox(root, app.GetLocalizedString("HideTPSets"), "hideTradingPost");
  
  --Show/Hide shop sets
  button = AddSimpleCheckbox(root, app.GetLocalizedString("HideOOGSets"), "hideShopsets");
  
  --Show/Hide partial sets
  button = AddSimpleCheckbox(root, app.GetLocalizedString("HidePartialSets"), "hideIncomplete");
  
  --Show/Hide MoP remix sets
  button = AddSimpleCheckbox(root, app.GetLocalizedString("HideMoPRemixSets"), "hideMopRemix");
  
  --Show/Hide legion remix sets
  button = AddSimpleCheckbox(root, app.GetLocalizedString("HideLegionRemixSets"), "hideLegionRemix");
  
  --Show/Hide hidden sets
  button = root:CreateCheckbox(app.GetLocalizedString("ShowHiddenSets"), 
        function() return ExS_Settings.showHiddenSets end,
        ShowHideSetsToggle)
  button:SetResponse(MenuResponse.Refresh);
  
  --Sort Holiday sets
  button = AddSimpleCheckbox(root, app.GetLocalizedString("SortHolidaysFirst"), "sortHolidaysFirst");
  button:SetTooltip(function(tooltip, elementDescription)
        GameTooltip_SetTitle(tooltip, MenuUtil.GetElementText(elementDescription));
        GameTooltip_AddNormalLine(tooltip, app.GetLocalizedString("SortHolidaysFirstTT"));
        GameTooltip_AddDisabledLine(tooltip, app.GetLocalizedString("SortHolidaysFirstTT2"));
    end)
  
  root:CreateSpacer();
  
  button = root:CreateButton(EXPANSION_FILTER_TEXT,
      nil
    )
    
  for i = ExpansionCount,1,-1 do
    local subButton = button:CreateCheckbox(_G["EXPANSION_NAME"..(i-1)], 
        function() return ExS_Settings.expansionToggles[i] end,
        function()
            ExS_Settings.expansionToggles[i] = not ExS_Settings.expansionToggles[i];
            ReInitSets(true, true);
          end
      )
    subButton:SetResponse(MenuResponse.Refresh);
  end
  
  --Enable all expansions
  local subButton = button:CreateButton(app.GetLocalizedString("EnableAll"),
      function() 
        for i = 1,ExpansionCount do
          ExS_Settings.expansionToggles[i] = true;
        end
        ReInitSets(true, true);
      end
    )
    subButton:SetResponse(MenuResponse.CloseAll);
    
  --Disable all expansions
  subButton = button:CreateButton(app.GetLocalizedString("DisableAll"),
      function() 
        for i = 1,ExpansionCount do
          ExS_Settings.expansionToggles[i] = false;
        end
        ReInitSets(true, true);
      end
    )
    subButton:SetResponse(MenuResponse.Refresh);
  
  --Armor Type select
  button = root:CreateRadio(app.GetLocalizedString("Plate"),
      function() return ArmorTypeRadioIsChecked[4] end,
      function() InitializeSets(4, false, true); end
    )
  button = root:CreateRadio(app.GetLocalizedString("Mail"),
      function() return ArmorTypeRadioIsChecked[3] end,
      function() InitializeSets(3, false, true); end
    )
  button = root:CreateRadio(app.GetLocalizedString("Leather"),
      function() return ArmorTypeRadioIsChecked[2] end,
      function() InitializeSets(2, false, true); end
    )
  button = root:CreateRadio(app.GetLocalizedString("Cloth"),
      function() return ArmorTypeRadioIsChecked[1] end,
      function() InitializeSets(1, false, true); end
    )
  
  --Custom Armor Type
  button = root:CreateRadio(app.GetLocalizedString("CustomArmorType"),
      function() return ArmorTypeRadioIsChecked[5] end,
      function() InitializeSets(5, false, true); end
    )
    button:SetResponse(MenuResponse.Refresh);
    button:SetTooltip(function(tooltip, elementDescription)
          GameTooltip_SetTitle(tooltip, MenuUtil.GetElementText(elementDescription));
          GameTooltip_AddNormalLine(tooltip, app.GetLocalizedString("CustomArmorTypeTT"));
          GameTooltip_AddDisabledLine(tooltip, app.GetLocalizedString("CustomArmorTypeTT2"));
      end)
    
    
  local subButton = button:CreateCheckbox(app.GetLocalizedString("Racial"),
      function() return ExS_Settings.customArmorType[-1] end,
      function() 
        ExS_Settings.customArmorType[-1] = not ExS_Settings.customArmorType[-1];
        InitializeSets(5, true, true);
      end
    )
    subButton:SetResponse(MenuResponse.Refresh);
  local subButton = button:CreateCheckbox(app.GetLocalizedString("Cosmetic"),
      function() return ExS_Settings.customArmorType[0] end,
      function() 
        ExS_Settings.customArmorType[0] = not ExS_Settings.customArmorType[0];
        InitializeSets(5, true, true);
      end
    )
    subButton:SetResponse(MenuResponse.Refresh);
    
  button:CreateDivider();
  
  local customArmorTypeList = {
      {35,app.GetLocalizedString("Plate")},
      {68,app.GetLocalizedString("Mail")},
      {3592,app.GetLocalizedString("Leather")},
      {400,app.GetLocalizedString("Cloth")},
    }
  for i=1,4 do
    subButton = button:CreateCheckbox(customArmorTypeList[i][2],
        function() return ExS_Settings.customArmorType[customArmorTypeList[i][1]] end,
        function() 
          ExS_Settings.customArmorType[customArmorTypeList[i][1]] = not ExS_Settings.customArmorType[customArmorTypeList[i][1]];
          InitializeSets(5, true, true);
        end
      )
      subButton:SetResponse(MenuResponse.Refresh);
  end
  
  button:CreateDivider();
  
  local ClassOrder = {6,2,1,"break",13,3,7,"break",12,11,10,4,"break",8,5,9}
  for i=1,#ClassOrder do
    if type(ClassOrder[i]) == "number" then
      subButton = button:CreateCheckbox(ClassNameMask[ClassToMask[ClassOrder[i]]],
          function() return ExS_Settings.customArmorType[ClassToMask[ClassOrder[i]]] end,
          function()
            ExS_Settings.customArmorType[ClassToMask[ClassOrder[i]]] = not ExS_Settings.customArmorType[ClassToMask[ClassOrder[i]]];
            InitializeSets(5, true, true);
          end
        )
        subButton:SetResponse(MenuResponse.Refresh);
    else
      button:CreateSpacer();
    end
  end
  
  --Divider
  root:CreateDivider();
  
  --Armor Slot Toggles
  button = root:CreateButton(app.GetLocalizedString("ArmorSlotToggles"),
      nil
    )
  button:SetTooltip(function(tooltip, elementDescription)
        GameTooltip_SetTitle(tooltip, MenuUtil.GetElementText(elementDescription));
        GameTooltip_AddNormalLine(tooltip, app.GetLocalizedString("ArmorSlotTogglesTT"));
    end)
  local slotNames = { app.GetLocalizedString("Helm"), app.GetLocalizedString("Shoulders"), app.GetLocalizedString("Back"), app.GetLocalizedString("Chest"), app.GetLocalizedString("Tabard"), app.GetLocalizedString("Wrists"), app.GetLocalizedString("Gloves"), app.GetLocalizedString("Waist"), app.GetLocalizedString("Pants"), app.GetLocalizedString("Boots"), app.GetLocalizedString("Shirt") };
  for i=1,#slotNames do
    local subButton = button:CreateCheckbox(slotNames[i],
                                 function() return ExS_Settings.toggleSlotPreview[i] end,
                                 function() ExS_Settings.toggleSlotPreview[i] = not ExS_Settings.toggleSlotPreview[i]; DisplaySet(nil,nil,true); end)
    subButton:SetTooltip(function(tooltip, elementDescription)
        GameTooltip_AddNormalLine(tooltip, app.GetLocalizedString("ArmorSlotTogglesPre")..slotNames[i]..app.GetLocalizedString("ArmorSlotTogglesPost"))
      end);
    subButton:SetResponse(MenuResponse.Refresh);
  end
  
  --Opening Prefer most recent
  button = AddSimpleCheckbox(root, app.GetLocalizedString("OpenPreferMostRecent"), "openPreferMostRecent");
  button:SetTooltip(function(tooltip, elementDescription)
        GameTooltip_SetTitle(tooltip, MenuUtil.GetElementText(elementDescription));
        GameTooltip_AddNormalLine(tooltip, app.GetLocalizedString("OpenPreferMostRecentTT"));
        GameTooltip_AddDisabledLine(tooltip, app.GetLocalizedString("OpenPreferMostRecentTT2"));
    end)
  
  --Disable Show/Hide hidden sets button
  button = root:CreateCheckbox(app.GetLocalizedString("DisableHideSetButton"), 
      function() return ExS_Settings.disableHideSetButton end,
      function()
          ExS_Settings.disableHideSetButton = not ExS_Settings.disableHideSetButton;
          WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.HiddenSetButton.backgroundTexture:SetDesaturated(ExS_Settings.disableHideSetButton);
        end
    )
  button:SetResponse(MenuResponse.Refresh);
    
  --UI Visibiilty Toggles
  button = root:CreateButton(app.GetLocalizedString("UIToggles"),
      nil
    )
  --Show/Hide CharCollectionIcons
  local subButton = button:CreateCheckbox(app.GetLocalizedString("ShowCollectionIcons"), 
      function() return ExS_Settings.showCharCollectionIcons end,
      function()
          ExS_Settings.showCharCollectionIcons = not ExS_Settings.showCharCollectionIcons;
          
          for itemFrame in WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.itemFramesPool:EnumerateActive() do
            SetsFrame.HandleItemFrames(itemFrame, false);
          end
        end
    )
    subButton:SetTooltip(function(tooltip, elementDescription)
        GameTooltip_SetTitle(tooltip, MenuUtil.GetElementText(elementDescription));
        GameTooltip_AddInstructionLine(tooltip, app.GetLocalizedString("ShowCollectionIconsTT_newHeader"));
        GameTooltip_AddNormalLine(tooltip, ColorString(app.GetLocalizedString("Desc_Red").." X: ",235,20,20)..app.GetLocalizedString("NotCollectedNoOtherClassSourceExists"));
        GameTooltip_AddNormalLine(tooltip, ColorString(app.GetLocalizedString("Desc_Red").." O: ",235,20,20)..app.GetLocalizedString("CollectedNoOtherClassSourceExists"));
        GameTooltip_AddNormalLine(tooltip, ColorString(app.GetLocalizedString("Desc_Yellow").." ?: ",160,180,10)..app.GetLocalizedString("CollectedOtherClassSourceExists"));
      end)
    subButton:SetResponse(MenuResponse.Refresh);
  
  --Hide Description on left list
  subButton = button:CreateCheckbox(app.GetLocalizedString("ShowListLabel"), 
      function() return not ExS_Settings.hideListDescription end,
      function()
          ExS_Settings.hideListDescription = not ExS_Settings.hideListDescription;

          SetsFrame.ScrollToSet(ExS_ScrollFrame.selectedSetID);
        end
    )
    --subButton:SetTooltip(function(tooltip, elementDescription)
    --    GameTooltip_SetTitle(tooltip, MenuUtil.GetElementText(elementDescription));
    --    GameTooltip_AddNormalLine(tooltip, app.GetLocalizedString("ShowCollectionIconsTT"));
    --  )
    subButton:SetResponse(MenuResponse.Refresh);
  
  --Flip name and label on left list
  subButton = button:CreateCheckbox(app.GetLocalizedString("FlipListNameAndLabel"), 
      function() return ExS_Settings.flipNameAndLabel end,
      function()
          ExS_Settings.flipNameAndLabel = not ExS_Settings.flipNameAndLabel;

          SetsFrame.ScrollToSet(ExS_ScrollFrame.selectedSetID);
        end
    )
    subButton:SetResponse(MenuResponse.Refresh);
    
  button:CreateDivider();
  
  --Show AH Button
  subButton = button:CreateCheckbox(app.GetLocalizedString("ShowAHButton"), 
      function() return ExS_Settings.extraButtonToggles[1] end,
      function()
          ExS_Settings.extraButtonToggles[1] = not ExS_Settings.extraButtonToggles[1];

          app.AHSearchButton:SetShown(ExS_Settings.extraButtonToggles[1]);
          UpdateExtraButtons();
        end
    )
    subButton:SetResponse(MenuResponse.Refresh);
  
  --Show Link Outfit Button
  subButton = button:CreateCheckbox(app.GetLocalizedString("ShowLinkOutfitButton"), 
      function() return ExS_Settings.extraButtonToggles[2] end,
      function()
          ExS_Settings.extraButtonToggles[2] = not ExS_Settings.extraButtonToggles[2];

          UpdateExtraButtons();
        end
    )
    subButton:SetResponse(MenuResponse.Refresh);
    
  --Show Favorite Star Button
  subButton = button:CreateCheckbox(app.GetLocalizedString("ShowFavButton"), 
      function() return ExS_Settings.extraButtonToggles[3] end,
      function()
          ExS_Settings.extraButtonToggles[3] = not ExS_Settings.extraButtonToggles[3];

          UpdateExtraButtons();
        end
    )
    subButton:SetResponse(MenuResponse.Refresh);
    
  --Show Hide Set Button
  subButton = button:CreateCheckbox(app.GetLocalizedString("ShowHideSetButton"), 
      function() return ExS_Settings.extraButtonToggles[4] end,
      function()
          ExS_Settings.extraButtonToggles[4] = not ExS_Settings.extraButtonToggles[4];

          UpdateExtraButtons();
        end
    )
    subButton:SetResponse(MenuResponse.Refresh);
    
  button:CreateDivider();
    
  --Show Tooltip Set info
  subButton = button:CreateCheckbox(app.GetLocalizedString("ShowTooltipSetInfo"), 
      function() return ExS_Settings.showTooltipSetInfo end,
      function()
          ExS_Settings.showTooltipSetInfo = not ExS_Settings.showTooltipSetInfo;
        end
    )
    subButton:SetResponse(MenuResponse.Refresh);
    
  --Enable Weapon Sets
  subButton = button:CreateCheckbox(app.GetLocalizedString("EnableWepSets"), 
      function() return not ExS_Settings.hideWeaponsTab end,
      function()
          ExS_Settings.hideWeaponsTab = not ExS_Settings.hideWeaponsTab;
        end
    )
    subButton:SetResponse(MenuResponse.Refresh);
    
  --Enable Items
  subButton = button:CreateCheckbox(app.GetLocalizedString("EnableExSItems"), 
      function() return not ExS_Settings.disableExSItems end,
      function()
          ExS_Settings.disableExSItems = not ExS_Settings.disableExSItems;
          C_UI.Reload()
        end
    )
    subButton:SetResponse(MenuResponse.Refresh);
  
  button = root:CreateButton(app.GetLocalizedString("sourceRowModifiedClickSettings"),
      nil
    )
  button:SetTooltip(function(tooltip, elementDescription)
      GameTooltip_SetTitle(tooltip, MenuUtil.GetElementText(elementDescription));
      GameTooltip_AddNormalLine(tooltip, app.GetLocalizedString("sourceRowModifiedClickSettingsTT"));
      GameTooltip_AddDisabledLine(tooltip, app.GetLocalizedString("sourceRowModifiedClickSettingsTT2"));
    end)
    
  local function createModClickRadios(subButton, modifier)
      local subSubButton = subButton:CreateRadio(app.GetLocalizedString("sourceRowModifiedClickSettings_DoNothing"),
          function() return ExS_Settings.sourceRowMouseInteracts[modifier] == 1 end,
          function() ExS_Settings.sourceRowMouseInteracts[modifier] = 1 end
        )
      subSubButton:SetResponse(MenuResponse.Refresh);
      subSubButton = subButton:CreateRadio(app.GetLocalizedString("sourceRowModifiedClickSettings_LinkItem"),
          function() return ExS_Settings.sourceRowMouseInteracts[modifier] == 2 end,
          function() ExS_Settings.sourceRowMouseInteracts[modifier] = 2 end
        )
      subSubButton:SetResponse(MenuResponse.Refresh);
      subSubButton = subButton:CreateRadio(app.GetLocalizedString("sourceRowModifiedClickSettings_DressUp"),
          function() return ExS_Settings.sourceRowMouseInteracts[modifier] == 3 end,
          function() ExS_Settings.sourceRowMouseInteracts[modifier] = 3 end
        )
      subSubButton:SetResponse(MenuResponse.Refresh);
      subSubButton = subButton:CreateRadio(app.GetLocalizedString("sourceRowModifiedClickSettings_AltApps"),
          function() return ExS_Settings.sourceRowMouseInteracts[modifier] == 4 end,
          function() ExS_Settings.sourceRowMouseInteracts[modifier] = 4 end
        )
      subSubButton:SetResponse(MenuResponse.Refresh);
      subSubButton = subButton:CreateRadio(app.GetLocalizedString("sourceRowModifiedClickSettings_ToggleSlotPreview"),
          function() return ExS_Settings.sourceRowMouseInteracts[modifier] == 5 end,
          function() ExS_Settings.sourceRowMouseInteracts[modifier] = 5 end
        )
      subSubButton:SetResponse(MenuResponse.Refresh);
    end
  
  subButton = button:CreateButton(app.GetLocalizedString("sourceRowModifiedClickSettings_None"),
      nil
    )
  createModClickRadios(subButton, "None")
  
  subButton = button:CreateButton(app.GetLocalizedString("sourceRowModifiedClickSettings_Ctrl"),
      nil
    )
  createModClickRadios(subButton, "Ctrl")
  
  subButton = button:CreateButton(app.GetLocalizedString("sourceRowModifiedClickSettings_Shift"),
      nil
    )
  createModClickRadios(subButton, "Shift")
  
  subButton = button:CreateButton(app.GetLocalizedString("sourceRowModifiedClickSettings_Alt"),
      nil
    )
  createModClickRadios(subButton, "Alt")
end

function AppearanceTooltipOnEnter(self)
  SetsFrame.tooltipFrame = self;
  WardrobeCollectionFrame.SetsCollectionFrame.tooltipTransmogSlot = C_Transmog.GetSlotForInventoryType(self.invType);
  WardrobeCollectionFrame.SetsCollectionFrame.tooltipPrimarySourceID = self.sourceID;
  WardrobeCollectionFrame.tooltipContentFrame = WardrobeCollectionFrame.SetsCollectionFrame;
  
  WardrobeCollectionFrame.SetsCollectionFrame:RefreshAppearanceTooltip();
	self:SetScript("OnUpdate",
		function()
			if (IsControlKeyDown() and ExS_Settings.sourceRowMouseInteracts["Ctrl"] == 3) or
         (IsAltKeyDown() and ExS_Settings.sourceRowMouseInteracts["Alt"] == 3) or
         (IsShiftKeyDown() and ExS_Settings.sourceRowMouseInteracts["Shift"] == 3) or 
         (not (IsControlKeyDown() or IsAltKeyDown() or IsShiftKeyDown()) and ExS_Settings.sourceRowMouseInteracts["None"] == 3) then
				ShowInspectCursor();
			elseif (IsControlKeyDown() and ExS_Settings.sourceRowMouseInteracts["Ctrl"] == 2) or
             (IsAltKeyDown() and ExS_Settings.sourceRowMouseInteracts["Alt"] == 2) or
             (IsShiftKeyDown() and ExS_Settings.sourceRowMouseInteracts["Shift"] == 2) or 
             (not (IsControlKeyDown() or IsAltKeyDown() or IsShiftKeyDown()) and ExS_Settings.sourceRowMouseInteracts["None"] == 2) then
        SetCursor("SPEAK_CURSOR")
      else
				ResetCursor();
			end
		end
	);
	if ( self.New:IsShown() ) then
		local transmogSlot = C_Transmog.GetSlotForInventoryType(self.invType);
    if self.setID < app.expandedID then
      C_TransmogSets.ClearSetNewSourcesForSlot(self.setID, transmogSlot);
    end
    
    local visID = app.AppID(self.sourceID, self.setID, true)--C_TransmogCollection.GetSourceInfo(self.sourceID).visualID;
    for i=0,#SetsFrame.NewVisualIDs do
      if SetsFrame.NewVisualIDs[i] == visID then
        table.remove(SetsFrame.NewVisualIDs, i);
        break;
      end
    end
    
		local baseSetID = GetBaseSetID(self.setID);
		ResetBaseSetNewStatus(baseSetID);
    
    HandleItemFrames(self, true);
    
		WardrobeCollectionFrame.SetsCollectionFrame:Refresh();
	end
end

----
-- Handles showing the tooltips for items in the SetSources row.
-- All Blizzard code save for setting sources variable which calls my GetSetSourcesForSlot and the last handful lines
----
local function RefreshAppearanceTooltip()
  local self = WardrobeCollectionFrame.SetsCollectionFrame;
	if ( not self.tooltipTransmogSlot ) then
		return;
	end
  
	local sources = GetSetSourcesForSlot(self.selectedSetID, self.tooltipTransmogSlot);

	if ( #sources == 0 ) then
		-- can happen if a slot only has HiddenUntilCollected sources
		local sourceInfo = C_TransmogCollection.GetSourceInfo(self.tooltipPrimarySourceID);
		tinsert(sources, sourceInfo);
	end
  for i=#sources,1,-1 do
    if not sources[i].name then
      tremove(sources, i);
    end
  end
  
  if sources[1] then
    CollectionWardrobeUtil.SortSources(sources, sources[1].visualID, self.tooltipPrimarySourceID);
  
    GameTooltip:SetOwner(SetsFrame.tooltipFrame, "RIGHT")
    WardrobeCollectionFrame.tooltipSourceIndex, WardrobeCollectionFrame.tooltipCycle = CollectionWardrobeUtil.SetAppearanceTooltip(GameTooltip, {
            ["sources"] = sources,
            ["primarySourceID"] = self.tooltipPrimarySourceID,
            ["selectedIndex"] = WardrobeCollectionFrame.tooltipSourceIndex,
            ["shouldUseError"] = true})
  end
end

----
--Right click menu for alt appearances.
----
local function HandleAltRightClickMenu(button)
  MenuUtil.CreateContextMenu(button, function(owner, root)
      local baseSourceID = GetAlternateBaseSourceID(GetSetByID(button.setID), button.sourceID);
      local altSources = GetAltSourceList(button.setID, button.sourceID);
      for i=1,#altSources do
        local sourceInfo = C_TransmogCollection.GetSourceInfo(altSources[i]);
        root:CreateRadio(sourceInfo.name or " ",
            function(button) return button.sourceID == altSources[i] end,
            function(button) SetAlternateSourceByIndex(button.setID, baseSourceID, button.sourceID, i); end,
            button
          )
      end
      
      root:CreateSpacer();
      local cancel = root:CreateButton(CANCEL,function() end);
      cancel:SetResponse(MenuResponse.CloseAll);
    end)
end

local sourceRowFunctions = {
--Do Nothing
[1] = function() return end,
--Link item
[2] = function(button)
    local link = C_TransmogCollection.GetAppearanceSourceInfo(button.sourceID).itemLink;

		if ( not ChatEdit_InsertLink(link) ) then
			if ( SocialPostFrame and Social_IsShown() ) then
        Social_InsertLink(link);
			end
		end
  end,
--Dress Up
[3] = function(button)
    DressUpVisual(button.sourceID);
  end,
--Alt Appearances
[4] = function(button)
    SwapAlternateSourceID(button.setID, button.sourceID);
  end,
--Toggle Slot Preview
[5] = function(button)
    ExS_Settings.toggleSlotPreview[button.invSlot] = not ExS_Settings.toggleSlotPreview[button.invSlot];
    DisplaySet(nil, SetsFrame.selectedSetID, true)
  end
}


--Handles Mouse click in the SetSources row.
--if Shift+Left Click, puts link in open chat
--if Ctrl+Left Click, preview in DressUp model
--else swaps appearance if multiple appearances for that slot
local function ExS_SetSources_OnMouseDown(button, mouseButton)
  if button.hasAlt and mouseButton == "RightButton" then
    local altSources = GetAltSourceList(button.setID, button.sourceID);
    for i=1,#altSources do
      local sourceInfo = C_TransmogCollection.GetSourceInfo(altSources[i]);
    end
    
    C_Timer.After(0, function() HandleAltRightClickMenu(button) end)
    return;
  end

	if IsShiftKeyDown() then
    sourceRowFunctions[ExS_Settings.sourceRowMouseInteracts["Shift"]](button);
	elseif IsControlKeyDown() then
    sourceRowFunctions[ExS_Settings.sourceRowMouseInteracts["Ctrl"]](button);
	elseif IsAltKeyDown() then
    sourceRowFunctions[ExS_Settings.sourceRowMouseInteracts["Alt"]](button);
  else
    sourceRowFunctions[ExS_Settings.sourceRowMouseInteracts["None"]](button);
  end
  ----For help filling in alt appearance db.
  if app.devMode then
    local setInfo = GetSetByID(button.setID);

    print("Set: ",button.setID,"  Source: ",button.sourceID,"  Xpac: ",setInfo.expansionID,"  Patch: ",setInfo.patchID);
    tinsert(app.setIDFiller, button.setID);
	end
end

------
--Items Collection
------

--local function ExItems_FilterVisuals()
--  local self = WardrobeCollectionFrame.ItemsCollectionFrame;
--	local isAtTransmogrifier = C_Transmog.IsAtTransmogNPC();
--	local visualsList = self.visualsList;
--	local filteredVisualsList = { };
--	local slotID = self.transmogLocation.slotID;
--	for i, visualInfo in ipairs(visualsList) do
--		local skip = false;
--		if visualInfo.restrictedSlotID then
--			skip = (slotID ~= visualInfo.restrictedSlotID);
--		end
--		if not skip then
--			if isAtTransmogrifier then
--				if (visualInfo.isUsable and visualInfo.isCollected) or visualInfo.alwaysShowItem then
--					table.insert(filteredVisualsList, visualInfo);
--				end
--			else
--				--if not visualInfo.isHideVisual then
--					table.insert(filteredVisualsList, visualInfo);
--				--end
--			end
--		end
--	end
--	self.filteredVisualsList = filteredVisualsList;
--end

local function InitSavedVar()
  if (ExS_Settings == nil) then
    ExS_Settings = {};
    ExS_Settings.displayOtherFaction = false;
    ExS_Settings.displayOnlyMyClass = false;
    ExS_Settings.showCharCollectionIcons = true;
    ExS_Settings.expansionToggles = {true, true, true, true, true, true, true, true, true};
    ExS_Settings.hideNoLongerObtainable = false;
    ExS_Settings.hideNeverObtainable = true;
    ExS_Settings.hideTradingPost = false;
    ExS_Settings.hideShopsets = false;
    ExS_Settings.showHiddenSets = false;
    ExS_Settings.disableHideSetButton = false;
    ExS_Settings.hideListDescription = false;
    ExS_HiddenSets = {};
    ExS_HiddenSets[1] = {};
    ExS_HiddenSets[2] = {};
    ExS_HiddenSets[3] = {};
    ExS_HiddenSets[4] = {};
    ExS_Settings.extraButtonToggles = {};
    ExS_Settings.extraButtonToggles[1] = true; --AH
    ExS_Settings.extraButtonToggles[2] = true; --Link Outfit
    ExS_Settings.extraButtonToggles[3] = true; --Favorite
    ExS_Settings.extraButtonToggles[4] = true; --Hide Set
    ExS_Settings.toggleSlotPreview = {true, true, true, true, true, true, true, true, true, true, true, true};
    ExS_Settings.hideWeaponsTab = false;
    ExS_Settings.hideMopRemix = false;
    ExS_Settings.showTooltipSetInfo = true;
    ExS_Settings.hideIncomplete = false;
    ExS_Settings.showOnlyRaidSets = false;
    ExS_Settings.flipNameAndLabel = false;
  end
  if ExS_Favorites == nil then
    ExS_Favorites = {};
  end

  if (ExS_Settings.hideLegionRemix == nil) then
    ExS_Settings.hideLegionRemix = false;
  end
  if (ExS_Settings.hideNeverObtainableArmor == nil) then
    ExS_Settings.hideNeverObtainableArmor = false;
  end
  if (ExS_Settings.sortHolidaysFirst == nil) then
    ExS_Settings.sortHolidaysFirst = true;
  end
  if ExS_Settings.toggleSlotPreview[11] == nil then
    ExS_Settings.toggleSlotPreview[11] = true;
  end
  if not ExS_TmogFavorites then
    ExS_TmogFavorites = {};
  end
  if not ExS_HiddenSets then
    ExS_HiddenSets = {{},{},{},{}};
  end
  if not ExS_Settings.toggleSlotPreview then
    ExS_Settings.toggleSlotPreview = {true, true, true, true, true, true, true, true, true, true, true, true};
  end
  if not ExS_Settings.extraButtonToggles then
    ExS_Settings.extraButtonToggles = {true,true,true,true};
  end

  if not ExS_Settings.transmogrifierHideEmptySlots then
    ExS_Settings.transmogrifierHideEmptySlots = true;
    ExS_Settings.transmogrifierSortHolidaysFirst = true;
    ExS_Settings.transmogrifierDisplayOnlyMyClass = false;
    ExS_Settings.transmogrifierShowOnlyRaidSets = false;
    ExS_Settings.transmogrifierFilterPvE = true;
    ExS_Settings.transmogrifierFilterPvP = true;
    ExS_Settings.transmogrifierHideTradingPost = false;
    ExS_Settings.transmogrifierHideShopsets = false;
    ExS_Settings.transmogrifierHidePartial = false;
    ExS_Settings.transmogrifierExpansionToggles = {true, true, true, true, true, true, true, true, true, true, true, true};
  end
  if not ExS_Settings.sourceRowMouseInteracts then
    ExS_Settings.sourceRowMouseInteracts = {
        ["Alt"] = 1,
        ["Ctrl"] = 3,
        ["Shift"] = 2,
        ["None"] = 4,
      }
  end
  if not ExS_Settings.transmogrifierIncompleteFilter then
    ExS_Settings.transmogrifierIncompleteFilter = 10;
    ExS_Settings.transmogrifierHideNonUsableSlots = true;
    ExS_Settings.transmogrifierSortNotFullyUsableLast = false;
  end
  if not ExS_Settings.customArmorType then
    ExS_Settings.customArmorType = {
      [-1] = true,
      [0] = true,
      [35] = true,
      [68] = true,
      [3592] = true,
      [400] = true,
      
      [1] =    true,
      [2] =    true,
      [4] =    true,
      [8] =    true,
      [16] =   true,
      [32] =   true,
      [64] =   true,
      [128] =  true,
      [256] =  true,
      [512] =  true,
      [1024] = true,
      [2048] = true,
      [4096] = true,
    }
    ExS_HiddenSets[5] = {};
    ExS_Settings.customArmorTypeLastSet = false;
  end
  for i=1,ExpansionCount do
    if ExS_Settings.expansionToggles[i] == nil then
      ExS_Settings.expansionToggles[i] = true;
    end
  end
  if not ExS_Settings.openPreferMostRecent then
    ExS_Settings.openPreferMostRecent = false;
  end
  
  --Items Settings
  ExS_Settings.itemHiddenAppIDs = {}
  ExS_Settings.itemsShowHidden = true;
  ExS_Settings.disableExSItems = false;
  
  --Weapon Settings
  app.InitWepVars()
end

local function LoadAfterBlizzCollections()
  --Wep
  app.WepPostBlizzCollectionLoad()
  
  WardrobeCollectionFrame.SetsCollectionFrame.OnShow = OnShow;
  WardrobeCollectionFrame.SetsCollectionFrame:SetScript("OnShow", OnShow);
  WardrobeCollectionFrame.SetsCollectionFrame.OnHide = OnHide;
  WardrobeCollectionFrame.SetsCollectionFrame:SetScript("OnHide", OnHide);
  --WardrobeCollectionFrame.SetsCollectionFrame.OnEvent = OnEvent;
    
  --frame:SetScript("OnEvent", OnEvent);
  WardrobeCollectionFrame.SetsCollectionFrame:SetScript("OnEvent", OnEvent);
  WardrobeCollectionFrame.SetsCollectionFrame.DisplaySet = DisplaySet;
  WardrobeCollectionFrame.SetsCollectionFrame.OnSearchUpdate = OnSearchUpdate;
  WardrobeCollectionFrame.SetsCollectionFrame.SelectSet = ScrollFrame_SelectSet;
  WardrobeCollectionFrame.SetsCollectionFrame.GetDefaultSetIDForBaseSet = GetDefaultSetIDForBaseSet;
  --WardrobeCollectionFrame.SetsCollectionFrame.GetBaseSets = GetBaseSets;
  WardrobeCollectionFrame.SetsCollectionFrame.UpdateProgressBar = UpdateProgressBar;
  WardrobeCollectionFrame.SetsCollectionFrame.ScrollToSet = ScrollFrame_ScrollToSet;
  WardrobeCollectionFrame.GoToSet = WardrobeCollectionFrame.SetsCollectionFrame.ScrollToSet;
  WardrobeCollectionFrame.SetsCollectionFrame.RefreshAppearanceTooltip = RefreshAppearanceTooltip;
  WardrobeCollectionFrame.SetsCollectionFrame.GetBaseSetData = GetBaseSetData;
  WardrobeCollectionFrame.SetsCollectionFrame.SetsDataProvider = SetsFrame;
  WardrobeCollectionFrame.SetsCollectionFrame.OnLoad = nil;
  
  WardrobeCollectionFrame.SetsCollectionFrame:RegisterEvent("TRANSMOG_COLLECTION_SOURCE_ADDED");
  WardrobeCollectionFrame.SetsCollectionFrame:RegisterEvent("TRANSMOG_COLLECTION_SOURCE_REMOVED");
  WardrobeCollectionFrame:SetPropagateKeyboardInput(true)
  
    --Filter Dropdown
  WardrobeCollectionFrame.SetsCollectionFrame.FilterDropDownButton = CreateFrame("DropdownButton", nil, WardrobeCollectionFrame.SetsCollectionFrame, "WowStyle1FilterDropdownTemplate")
  WardrobeCollectionFrame.SetsCollectionFrame.FilterDropDownButton:SetPoint("TOPLEFT", WardrobeCollectionFrame.SearchBox, "TOPRIGHT", 2,0)
  WardrobeCollectionFrame.SetsCollectionFrame.FilterDropDownButton:SetPoint("BOTTOMRIGHT", WardrobeCollectionFrame.SetsCollectionFrame.LeftInset, "TOPRIGHT", -6,-28)
  WardrobeCollectionFrame.SetsCollectionFrame.FilterDropDownButton:SetText(FILTER)
  
  WardrobeCollectionFrame.SetsCollectionFrame.FilterDropDownButton:SetMenuAnchor(AnchorUtil.CreateAnchor("TOPLEFT", WardrobeCollectionFrame.SetsCollectionFrame.FilterDropDownButton, "TOPRIGHT", 4, 2))
  WardrobeCollectionFrame.SetsCollectionFrame.FilterDropDownButton:SetupMenu(ExS_FilterDropDown_Init)
  
  Menu.HandleGlobalMouseEvent = function(buttonName, event)
            --print("HandleGlobalMouseEvent")
      self = WardrobeCollectionFrame.SetsCollectionFrame.FilterDropDownButton
      if event == "GLOBAL_MOUSE_DOWN" and (buttonName == "LeftButton" or buttonName == "RightButton") then
        if isEditorShown or isEditMenuShown then
          return false;
        end
        if not self:ContainsCursor() then
          if ColorPickerFrame:IsShown() then
            --print("colore picker")
            return false;
          else
            self:CloseMenus();
            return true;
          end
        end
      end
      return false;
    end

  --Variants Dropdown
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.VariantSetsDropdown:SetWidth(135);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.VariantSetsDropdown:SetMenuAnchor(AnchorUtil.CreateAnchor("TOPRIGHT", WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.VariantSetsDropdown, "BOTTOMRIGHT", -2, -1))
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.VariantSetsDropdown:SetupMenu(OpenVariantSetsDropDown);
    
  --large remix icon in bottom right corner of frame
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixIcon = CreateFrame("frame", nil, WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixIcon:SetPoint("BOTTOMRIGHT",WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame,"BOTTOMRIGHT",-2,1);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixIcon:SetSize(200,200);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixIcon.Icon = WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixIcon:CreateTexture(nil, "BACKGROUND", nil, -2);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixIcon.Icon:SetAllPoints();
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixIcon:SetFrameLevel(4);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixIcon.Icon:SetTexture([[Interface\Addons\ExtendedSets\textures\Remix_icon_large.tga]]);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixIcon.Icon:SetAlpha(0.2);
  
  --large legion remix icon in bottom right corner of frame
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixLegIcon = CreateFrame("frame", nil, WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixLegIcon:SetPoint("BOTTOMRIGHT",WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame,"BOTTOMRIGHT",-2,1);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixLegIcon:SetSize(200,200);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixLegIcon.Icon = WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixLegIcon:CreateTexture(nil, "BACKGROUND", nil, -2);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixLegIcon.Icon:SetAllPoints();
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixLegIcon:SetFrameLevel(4);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixLegIcon.Icon:SetTexture([[Interface\Addons\ExtendedSets\textures\Remix_legion_icon_large.tga]]);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixLegIcon.Icon:SetAlpha(0.4);
  
  --devmode text on left of details frame
  if app.devMode then
    local Y = 60;
    local offset = 15;
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devSetID = WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLeftGrey");
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devSetID:SetPoint("BOTTOMLEFT", WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame, "BOTTOMLEFT", 5, Y);
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devSetID:SetWidth(WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:GetWidth());
    Y = Y + offset;
    
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devExpac = WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLeftGrey");
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devExpac:SetPoint("BOTTOMLEFT", WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame, "BOTTOMLEFT", 5, Y);
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devExpac:SetWidth(WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:GetWidth());
    Y = Y + offset;
    
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devPatch = WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLeftGrey");
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devPatch:SetPoint("BOTTOMLEFT", WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame, "BOTTOMLEFT", 5, Y);
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devPatch:SetWidth(WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:GetWidth());
    Y = Y + offset;
    
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devAddAppStr = WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLeftGrey");
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devAddAppStr:SetPoint("BOTTOMLEFT", WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame, "BOTTOMLEFT", 5, Y);
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devAddAppStr:SetWidth(WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:GetWidth());
    Y = Y + offset;
    
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devAddAppNum = WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLeftGrey");
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devAddAppNum:SetPoint("BOTTOMLEFT", WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame, "BOTTOMLEFT", 5, Y);
    WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devAddAppNum:SetWidth(WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:GetWidth());
    Y = Y + offset;
  end


  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:SetScript("OnEvent", function(pSelf, pEvent, pUnit)
      if pEvent == "GET_ITEM_INFO_RECEIVED" and
         pUnit == WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LabelID then
        if WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LabelsetID == WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.setID then
          local setinfo = GetSetByID(WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.setID);
          setinfo.note = app.GetFormattedLabel(setinfo.note[2]);
          
          if type(setinfo.note) ~= "table" then
            --print("success")
            WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.Label:SetText(setinfo.note);
            WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:UnregisterEvent("GET_ITEM_INFO_RECEIVED");
            WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LabelsetID = nil;
            WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LabelID = nil;
          end
        else
          WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:UnregisterEvent("GET_ITEM_INFO_RECEIVED");
          WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LabelsetID = nil;
          WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LabelID = nil;
        end
      end
    end)

  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:SetHyperlinksEnabled(true);
  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:SetScript("OnHyperlinkClick", function(self, link, text, button)
              SetItemRef(link, text, button, self)
            end)

  app.ExS_AH_Init();
end


------
-- On Load Setup for whole Addon
------
local frame = CreateFrame("frame"); 
frame:RegisterEvent("PLAYER_LOGIN");
frame:SetScript("OnEvent", function(pSelf, pEvent, pUnit)
  if pEvent == "ADDON_LOADED" and pUnit == "Blizzard_Collections" then
    CreateScrollbar();
    LoadAfterBlizzCollections()
    frame:UnregisterEvent("ADDON_LOADED");
  elseif pEvent == "PLAYER_LOGIN" then
    InitSavedVar()
    
    --if not C_AddOns.IsAddOnLoaded("Blizzard_Collections") then
    --  C_AddOns.LoadAddOn("Blizzard_Collections")
    --end
    
    
    SetsFrame.alreadyFilled = false;
    
    if C_AddOns.IsAddOnLoaded("Blizzard_Collections") then
      CreateScrollbar();
      LoadAfterBlizzCollections()
    else
      frame:RegisterEvent("ADDON_LOADED");
    end
    
    SetsFrame.GetSetByID = GetSetByID;
		SetsFrame.GetVariantSets = GetVariantSets;
    SetsFrame.FillSetMaps = FillSetMaps;
		SetsFrame.IsBaseSetNew = IsBaseSetNew;
		SetsFrame.GetBaseSetData = GetBaseSetData;
		SetsFrame.GetSetSourceData = GetSetSourceData;
		SetsFrame.GetSetSourceCounts = GetSetSourceCounts;
		SetsFrame.ResetBaseSetNewStatus = ResetBaseSetNewStatus;
		SetsFrame.GetSortedSetSources = GetSortedSetSources;
		SetsFrame.GetBaseSetID = GetBaseSetID;
    app.SortSets = SortSets;
    SetsFrame.SelectSet = ScrollFrame_SelectSet;
    SetsFrame.ScrollToSet = ScrollFrame_ScrollToSet;
    SetsFrame.ScrollToOffset = ScrollToOffset;
    SetsFrame.InitializeSets = InitializeSets;
    SetsFrame.AddSetToTables = AddSetToTables;
    app.GetSetSources = GetSetSources;
    SetsFrame.ExS_SetSources_OnMouseDown = ExS_SetSources_OnMouseDown;
    SetsFrame.HandleItemFrames = HandleItemFrames;
    SetsFrame.DisplaySet = DisplaySet;
    SetsFrame.AppearanceTooltipOnEnter = AppearanceTooltipOnEnter;
    SetsFrame.UseSet = UseSet;
    SetsFrame.ExS_ScrollFrame_Update = ExS_ScrollFrame_Update;
    SetsFrame.AddAltAppearancesToTables = AddAltAppearancesToTables;
    SetsFrame.SetButtonData = SetButtonData;
    SetsFrame.GetUsableSets = GetUsableSets;
    SetsFrame.IsForClass = IsForClass;
    SetsFrame.GetPlayerClassArmorType = GetPlayerClassArmorType;
    SetsFrame.UpdateExtraButtons = UpdateExtraButtons;
    
    SetsFrame.NewVisualIDs = {};
    
    app.GetUsableSets();
		------------------------------------------------------------------------
		--WardrobeCollectionFrame.SetsCollectionFrame.OnShow = OnShow;
    --WardrobeCollectionFrame.SetsCollectionFrame:SetScript("OnShow", OnShow);
		--WardrobeCollectionFrame.SetsCollectionFrame.OnHide = OnHide;
    --WardrobeCollectionFrame.SetsCollectionFrame:SetScript("OnHide", OnHide);
		----WardrobeCollectionFrame.SetsCollectionFrame.OnEvent = OnEvent;
    --  
    ----frame:SetScript("OnEvent", OnEvent);
    --WardrobeCollectionFrame.SetsCollectionFrame:SetScript("OnEvent", OnEvent);
		--WardrobeCollectionFrame.SetsCollectionFrame.DisplaySet = DisplaySet;
		--WardrobeCollectionFrame.SetsCollectionFrame.OnSearchUpdate = OnSearchUpdate;
		--WardrobeCollectionFrame.SetsCollectionFrame.SelectSet = ScrollFrame_SelectSet;
		--WardrobeCollectionFrame.SetsCollectionFrame.GetDefaultSetIDForBaseSet = GetDefaultSetIDForBaseSet;
		----WardrobeCollectionFrame.SetsCollectionFrame.GetBaseSets = GetBaseSets;
		--WardrobeCollectionFrame.SetsCollectionFrame.UpdateProgressBar = UpdateProgressBar;
    --WardrobeCollectionFrame.SetsCollectionFrame.ScrollToSet = ScrollFrame_ScrollToSet;
    --WardrobeCollectionFrame.GoToSet = WardrobeCollectionFrame.SetsCollectionFrame.ScrollToSet;
		--WardrobeCollectionFrame.SetsCollectionFrame.RefreshAppearanceTooltip = RefreshAppearanceTooltip;
    --WardrobeCollectionFrame.SetsCollectionFrame.GetBaseSetData = GetBaseSetData;
    --WardrobeCollectionFrame.SetsCollectionFrame.SetsDataProvider = SetsFrame;
    --WardrobeCollectionFrame.SetsCollectionFrame.OnLoad = nil;
    --
    --WardrobeCollectionFrame.SetsCollectionFrame:RegisterEvent("TRANSMOG_COLLECTION_SOURCE_ADDED");
    --WardrobeCollectionFrame.SetsCollectionFrame:RegisterEvent("TRANSMOG_COLLECTION_SOURCE_REMOVED");
    --WardrobeCollectionFrame:SetPropagateKeyboardInput(true)
    
    -------------------------------------------------------------------------
    factionNames.playerFactionEnglish, factionNames.playerFaction = UnitFactionGroup('player');
    if factionNames.playerFaction == app.GetLocalizedString("Alliance") or factionNames.playerFactionEnglish == "Alliance" then
      factionNames.opposingFaction = app.GetLocalizedString("Horde");
    else
      factionNames.opposingFaction = app.GetLocalizedString("Alliance");
    end
     
    ----Filter Dropdown
    --WardrobeCollectionFrame.SetsCollectionFrame.FilterDropDownButton = CreateFrame("DropdownButton", nil, WardrobeCollectionFrame.SetsCollectionFrame, "WowStyle1FilterDropdownTemplate")
    --WardrobeCollectionFrame.SetsCollectionFrame.FilterDropDownButton:SetPoint("TOPLEFT", WardrobeCollectionFrame.SearchBox, "TOPRIGHT", 2,0)
    --WardrobeCollectionFrame.SetsCollectionFrame.FilterDropDownButton:SetPoint("BOTTOMRIGHT", WardrobeCollectionFrame.SetsCollectionFrame.LeftInset, "TOPRIGHT", -6,-28)
    --WardrobeCollectionFrame.SetsCollectionFrame.FilterDropDownButton:SetText(FILTER)
    --
    --WardrobeCollectionFrame.SetsCollectionFrame.FilterDropDownButton:SetMenuAnchor(AnchorUtil.CreateAnchor("TOPLEFT", WardrobeCollectionFrame.SetsCollectionFrame.FilterDropDownButton, "TOPRIGHT", 4, 2))
    --WardrobeCollectionFrame.SetsCollectionFrame.FilterDropDownButton:SetupMenu(ExS_FilterDropDown_Init)
    --
    --Menu.HandleGlobalMouseEvent = function(buttonName, event)
    --          print("HandleGlobalMouseEvent")
    --    self = WardrobeCollectionFrame.SetsCollectionFrame.FilterDropDownButton
    --    if event == "GLOBAL_MOUSE_DOWN" and (buttonName == "LeftButton" or buttonName == "RightButton") then
    --      if isEditorShown or isEditMenuShown then
    --        return false;
    --      end
    --      if not self:ContainsCursor() then
    --        if ColorPickerFrame:IsShown() then
    --          print("colore picker")
    --          return false;
    --        else
    --          self:CloseMenus();
    --          return true;
    --        end
    --      end
    --    end
    --    return false;
    --  end
    --
    ----Variants Dropdown
    --WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.VariantSetsDropdown:SetWidth(135);
    --WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.VariantSetsDropdown:SetMenuAnchor(AnchorUtil.CreateAnchor("TOPRIGHT", WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.VariantSetsDropdown, "BOTTOMRIGHT", -2, -1))
    --WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.VariantSetsDropdown:SetupMenu(OpenVariantSetsDropDown);
    --  
    ----large remix icon in bottom right corner of frame
    --WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixIcon = CreateFrame("frame", nil, WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame);
    --WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixIcon:SetPoint("BOTTOMRIGHT",WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame,"BOTTOMRIGHT",-2,1);
    --WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixIcon:SetSize(200,200);
    --WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixIcon.Icon = WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixIcon:CreateTexture(nil, "BACKGROUND", nil, -2);
    --WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixIcon.Icon:SetAllPoints();
    --WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixIcon:SetFrameLevel(4);
    --WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixIcon.Icon:SetTexture([[Interface\Addons\ExtendedSets\textures\Remix_icon_large.tga]]);
    --WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixIcon.Icon:SetAlpha(0.2);
    --
    ----large legion remix icon in bottom right corner of frame
    --WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixLegIcon = CreateFrame("frame", nil, WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame);
    --WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixLegIcon:SetPoint("BOTTOMRIGHT",WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame,"BOTTOMRIGHT",-2,1);
    --WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixLegIcon:SetSize(200,200);
    --WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixLegIcon.Icon = WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixLegIcon:CreateTexture(nil, "BACKGROUND", nil, -2);
    --WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixLegIcon.Icon:SetAllPoints();
    --WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixLegIcon:SetFrameLevel(4);
    --WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixLegIcon.Icon:SetTexture([[Interface\Addons\ExtendedSets\textures\Remix_legion_icon_large.tga]]);
    --WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.RemixLegIcon.Icon:SetAlpha(0.4);
    --
    ----devmode text on left of details frame
    --if app.devMode then
    --  local Y = 60;
    --  local offset = 15;
    --  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devSetID = WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLeftGrey");
    --  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devSetID:SetPoint("BOTTOMLEFT", WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame, "BOTTOMLEFT", 5, Y);
    --  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devSetID:SetWidth(WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:GetWidth());
    --  Y = Y + offset;
    --  
    --  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devExpac = WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLeftGrey");
    --  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devExpac:SetPoint("BOTTOMLEFT", WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame, "BOTTOMLEFT", 5, Y);
    --  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devExpac:SetWidth(WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:GetWidth());
    --  Y = Y + offset;
    --  
    --  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devPatch = WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLeftGrey");
    --  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devPatch:SetPoint("BOTTOMLEFT", WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame, "BOTTOMLEFT", 5, Y);
    --  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devPatch:SetWidth(WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:GetWidth());
    --  Y = Y + offset;
    --  
    --  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devAddAppStr = WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLeftGrey");
    --  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devAddAppStr:SetPoint("BOTTOMLEFT", WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame, "BOTTOMLEFT", 5, Y);
    --  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devAddAppStr:SetWidth(WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:GetWidth());
    --  Y = Y + offset;
    --  
    --  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devAddAppNum = WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLeftGrey");
    --  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devAddAppNum:SetPoint("BOTTOMLEFT", WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame, "BOTTOMLEFT", 5, Y);
    --  WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.devAddAppNum:SetWidth(WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:GetWidth());
    --  Y = Y + offset;
    --end
    --
    --
    --WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:SetScript("OnEvent", function(pSelf, pEvent, pUnit)
    --    if pEvent == "GET_ITEM_INFO_RECEIVED" and
    --       pUnit == WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LabelID then
    --      if WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LabelsetID == WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.setID then
    --        local setinfo = GetSetByID(WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.setID);
    --        setinfo.note = app.GetFormattedLabel(setinfo.note[2]);
    --        
    --        if type(setinfo.note) ~= "table" then
    --          --print("success")
    --          WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.Label:SetText(setinfo.note);
    --          WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:UnregisterEvent("GET_ITEM_INFO_RECEIVED");
    --          WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LabelsetID = nil;
    --          WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LabelID = nil;
    --        end
    --      else
    --        WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:UnregisterEvent("GET_ITEM_INFO_RECEIVED");
    --        WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LabelsetID = nil;
    --        WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame.LabelID = nil;
    --      end
    --    end
    --  end)
    --
    --WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:SetHyperlinksEnabled(true);
    --WardrobeCollectionFrame.SetsCollectionFrame.DetailsFrame:SetScript("OnHyperlinkClick", function(self, link, text, button)
    --            SetItemRef(link, text, button, self)
    --          end)
    --
    --app.ExS_AH_Init();
	end
end)
