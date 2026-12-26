---@class ForeverObjectFixes
local ForeverObjectFixes = QuestieLoader:CreateModule("ForeverObjectFixes")

---@type QuestieDB
local QuestieDB = QuestieLoader:ImportModule("QuestieDB")
---@type ZoneDB
local ZoneDB = QuestieLoader:ImportModule("ZoneDB")

-- Static Corrections: shared by all characters and folded in during Generation.
function ForeverObjectFixes:Load()
  -- Static body stripped at package time (tools/distribution/strip-static.lua): this correction is
  -- already folded into the TOC metadata store. The repository copy keeps the full body.
  return {}
end

-- Dynamic Corrections: selected from character/game facts such as faction, race or class.
-- These override legacy Dynamic Corrections and all Static Corrections at query time.
function ForeverObjectFixes:LoadDynamic()
    local objectKeys = QuestieDB.objectKeys
    local zoneIDs = ZoneDB.zoneIDs

    local objectFixesHorde = {
        [187236] = { -- Winter Veil Gift
            [objectKeys.spawns] = {[zoneIDs.ORGRIMMAR] = {{52.43,69.27}}},
            [objectKeys.zoneID] = zoneIDs.ORGRIMMAR,
        },
    }

    local objectFixesAlliance = {
        [187236] = { -- Winter Veil Gift
            [objectKeys.spawns] = {[zoneIDs.IRONFORGE] = {{33.71,65.85}}},
            [objectKeys.zoneID] = zoneIDs.IRONFORGE,
        },
    }

    if UnitFactionGroup("Player") == "Horde" then
        return objectFixesHorde
    else
        return objectFixesAlliance
    end
end
