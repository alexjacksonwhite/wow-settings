# AllTheThings

## [5.3.13](https://github.com/ATTWoWAddon/AllTheThings/tree/5.3.13) (2026-09-20)
[Full Changelog](https://github.com/ATTWoWAddon/AllTheThings/compare/5.3.12...5.3.13) [Previous Releases](https://github.com/ATTWoWAddon/AllTheThings/releases)

- parse  
- [DB] Fix typo.  
- [FOREVER] Pruned Teldrassil.  
- brewstuff, coords missing  
- [FOREVER] Pruned Durotar.  
- [FOREVER] Pruned Mulgore.  
- [DB] Remove the header that is unique to Forever CE.  
- [FOREVER] Added a bunch of achievements.  
- [FOREVER] Pruned Molten Core, The Stockades, World Bosses, Dungeons Sets.  
    Removed SOD specific versions of outdoor world bosses and instances. (Perhaps they'll add them back in for forever? We have the data stored elsewhere)  
- [Locale] Update zhCN/TW: Forever upgrade.  
- [DB] Update Collector's Edition.  
    A clearer distinction between product packages.  
- [FOREVER] Ragefire Chasm pruned.  
    Fixed a parsing bug in Zephras Isle.  
- [FOREVER] Since Stormwind City uses Wrath harbor coordinates, updated the rest of the coordinates that reference stormwind to match.  
- [FOREVER] Since Stormwind City uses Wrath harbor coordinates, updated the coordinates for the barrens that reference stormwind to match.  
- Marked WoW Forever Collection as time limited  
- [FOREVER] Stormwind Partially pruned (using Wrath coords since forever is using wrath map of stormwind with harbour)  
- [FOREVER] Update Zephras Isle.  
- [FOREVER] Arathi Highlands Pruned  
- [CD] Delete git-merge hook.  
- [VSCode] Ignore more DBs.  
- [VSCode] Ignore more DBs.  
- [VSCode] Ignore DBs.  
- [DB] Deprecated and removed all references to the unused "TransmogPresets" database module. This was originally used for RWP transmog detection in Classic prior to transmog being a thing.  
    [DB] Added Skyborne to their respective faction presets.  
    [DB] No longer exporting class presets for expansions that do not have that class.  
    [DB] Rebuild DB to remove all references to newly deprecated database features.  
- Moved the ClassPresets and Category DB modules to the shared modules folder.  
- The Warband header now properly timelines itself out of older game flavors.  
- [FOREVER] Crude Throwing Axe is also Starting Gear for Dwarf Rogue.  
- Missed Human Rogue on the Worn Dagger starter gear list.  
- Fixed a bug with the Deaths class.  
- [FOREVER] Cleaned up the Starter Gear section and segregated the data by class.  
- [Classic/SoD/Forever] Fixed Nat's Measuring Tape  
- [FOREVER] Alterac Mountains pruned  
- [FOREVER] Added a base timeline for ATT's root and explicitly assigned 1.60.1 for all new content in Elwynn Forest.  
- Some maproot changes  
- [FOREVER] Ironforge Pruned  
- [DB] Pirate's Day: Note about where to find Harlan Sweete.  
- [FOREVER] Loch Modan pruned of all timelines  
- Fixed Primitive Kilt.  
- Fixed Trapper's Boots and Trapper's Shirt (previously used by rogues as the Thug boots and shirts.  
- Fixed Trapper's Pants.  
- [FOREVER] Added flight master information for Gretchen Mayberry in the Riverlands.  
- Temporarily turning on itemID, creatureID, and achID by default since the beta doesn't currently save variables and I'm TIRED OF CLICKING THIS BUTTON FOR THE LOVE OF GOD.  
- [Retail] Refactor Zul'Aman quest item definitions to use "qi"  
- Quests: Remove a couple of Crafted Items from quest rewards from bad API  
- Moved the FilterDB over to "modules", this should prevent the modules within from executing before the functions folder so that they have access to both function definitions and constants.  
- [FOREVER] Added the flight path for Farholde Keep, Riverglades. (still missing the flight master and race requirements)  
- Timeline out some Blizzcon items  
- Removed Pirate's Eyepatch from Unsorted  
- [FOREVER] updated dun morogh  
- Updated build to 12.1.0.69875  
- [FOREVER] Updated the remaining holiday files and moved them into the forver database.  
- [Era] With the removal of trash tracking, we no longer need to write the item's quality directly to the database. INCLUDE\_QUALITY can now be removed from the configs.  
- [FOREVER] Updated The Barrens by removing old timeline and preprocessor data. (nothing new to forever has been added yet)  
- New item for Pirates' Day - Pirate's Eyepatch  
- [FOREVER] Northern Stranglethorn isn't a standalone map in Forever.  
- [DB] Rebuilt all DBs to get rid of all traces of those deprecated fields and localization.  
- [Era] Deprecated and removed the filterForRWP, Filter Trash Items, and Only RWP settings. They didn't work very well and transmog isn't officially supported in Era anyways.  
- [Parser] Moved the Dynamic Header IDs file into the .contrib/.db/shared/constants directory and rebuilt Parser to account for that new location.  
- [FOREVER] Appearance Collection is now turned on by default and required for Insane, Core, and Ranked Modes.  
- [PARSER] Parser now expects object data in the .contrib/.db/shared/objects folder.  
- [ERA] Apparently the reputation for Timbermaw Hold stops at Revered killing the winterfall rurbolgs.  
- [FOREVER] Imported Chrales' item database.  
- [Forever] Initialize ItemDB (#2563)  
    * [Forever] Initialize ItemDB  
    from very instable /attfinditems on beta  
    * 0 - 50000  
    * 50000 - 150000  
    * 150000 - 200000  
    * 200000 - 250000  
    * 250000 - 300000  
    * fully updated from 1 to 300000  
- [FOREVER] Removed Draenei, Blood Elf, and modern starter gear from the character section. Added template data for forever starter gear using races\_disp.  
- [FOREVER] Updated Wago DB to 1.60.1.69913  
- [FOREVER] Migrated all PvP related content to the forever datase.  
    [FOREVER] Added placeholder Darkspear Islands battleground data.  
- [Misc.] Remove annotations.  
    Remove function, class, and alias annotations.  
- Timeline vanilla noblegarden items  
    [Locale][Vanilla/TBC/Forever] Add missing entries to Hallow's end, Love is in the air and Noblegarden to DE, FR, IT, KO, RU, TW  
- [FORVER] Added map constant for COLDRIDGE\_VALLEY.  
- [Logic] Don't pull Quest Objectives by themselves into profession list  
- [Logic] Added a debug print table for orphaned quest objectives  
- [Logic] Force questID when objective is orphaned for now  
- [Logic] Add Lua error workaround protection for Quest Objective losing its parent Quest (not sure where or how this is happening currently) (will print in chat with /att debug-print)  
- [Forever] Update lore: Riverglades & Mount Hyjal.  
- [Forever] Update Zephras Isle: Lore.  
- [Logic] Use a non-colored minimap button name  
- [Debug] RawFields information types now include the Link of field tables for easier reference  
- [Logic] Fixed an issue where Minilists with multiple root groups can result in a sourceParent on sub-groups that alter the filtering in unexpected ways (fixes #2528)  
    [Misc] Some semantic type comments for coloring  
- [Forever]: Newlines at the end of the files  
- [FOREVER] Removed a bunch of preprocessors.  
    [FOREVER] Added the first part of The Adventurer quest chain to Elwynn Forest.  
- [TOC] Update forever.  
- [FOREVER] Updated the structure of stranglethorn vale.  
- [FOREVER] Fixed a bug where forever thought it was on the same timeline as TLT.  
- [FOREVER] Purged battlepets, petbattles, heroscall, warchiefscommand, tbc, wrath, cata maps.  
    [FOREVER] Cleaned up darkmoon faire, hallow's end, feast of the winter veil, shadowfang keep, and children's week.  
- Forever Dun Morogh  
- [CI] Update Forever config.  
- [FOREVER] Updated the Wetlands.  
- [FOREVER] Updated a bunch of holidays and added template maps for shendralas, mount hyjal, and the riverlands.  
- [FOREVER] Updated all dungeon map constants.  
- [FOREVER] Removed duplicated versions of the adjusted forever maps.  
- [FOREVER] Moved all Forever related zones to the forever database.  
- [FOREVER] Enabled Classic-Style Dynamic Categories.  
- [FOREVER] Updated all non-dungeon Map Constants to utilize the MAP.* prefix.  
- [FOREVER] Updated Alterac Valley, Arathi Basin, and Warsong Gulch.  
- [FOREVER] Copied all relevant database files over to .contrib/.db/forever/zzOld.  
    Now pointing Forever database builds to the respective folder.  
- [FOREVER] Added initial version of Elwynn Forest.  
- [CI] Update Forever config.  
- [Forever] Update ZePhras Isle.  
- [FOREVER] Achievements now use the Retail implementation.  
- Restore some delve nemesis drops  
- Unremove perfectly good prisoner key  
- Adjusted some more constants and made it so that an empty database no longer kills ATT.  
- [Forever] Update ZePhras Isle.  
- [DB] Rebuilt all flavors (to make sure it still builds correctly)  
- [Parser] Added the ability to define a shared-data folder where source files will execute first. Files prefixed with a period will execute first within their given folders.  
    [Parser] No longer crashes if any of the common DB files are empty. (Fixed Forever parsing in the empty database folder)  
    Moved a number of shared constants to the .contrib/.db/constants folder.  
- [Logic] Check if GetNumTalentGroups is available.  
- Sort Recipes  
- Harvest: 1.60.1.69893  
- Harvest: 1.60.1.69876  
- Some changes of harvester for forever  
- Correct version number for Warlords classes  
- Warlords classes shouldn't load in Forever  
- [FOREVER] Moved the forever database configuration files to .contrib/.db/forever. This will eventually be the primary development folder for this environment.  
- [Logic] Transmog reporting should coalesce into fewer report dialogs now when learning unsourced ensembles and similar situations  
- [FOREVER] ATT now loads correctly on Forever. Use /att debugger to gather data!  
- Several fixes to prevent retail exclusive data from appearing in Forever.  
- [CD] New CI only in forever-beta.  
- Legion classes shouldn't load in Forever.  
- [DB] MoP: KLS and VoEB battle pets + misc  
- [Perf] Fix tooltip/minilist caches evicting under GC pressure, O(n) strip (#2533)  
    * [Perf] Fix tooltip/minilist caches evicting under GC pressure, O(n) strip  
    - TooltipInfoCache: \_\_mode "kv" -> "k". GC could evict the expensive  
      computed tooltip content per item/NPC/quest and force a recompute on  
      re-hover even though explicit invalidation already handles staleness.  
    - StripColorAndTextureData: rewritten from repeated str = str .. c  
      (O(n^2)) to a table + table.concat build (O(n)); adds the  
      table\_concat local alias needed for it. Runs on nearly every tooltip  
      that merges ATT progress text into an existing line.  
    - Mini List RetailMapDataStyleMetatable: removed \_\_mode = "kv". Same  
      class of bug as the tooltip cache, but for the per-mapID cache - GC  
      could silently drop the built map/quest hierarchy despite the  
      60-second reuse design and existing explicit invalidation, causing  
      rebuild stutters when revisiting zones.  
    Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>  
    * [Perf] Revert RetailMapDataStyleMetatable weak-mode change per review  
    ImUnicke pointed out on PR #2533 that the map cache's \_\_mode = "kv" is  
    intentional: the cache isn't meant to persist for the whole session  
    since each generation's content is large, so GC-driven eviction is  
    desired. Removing \_\_mode = "kv" also wouldn't have addressed the  
    concern the PR was written for anyway, since the cache keys are plain  
    numeric mapIDs rather than held references. Reinstating \_\_mode = "kv"  
    and keeping only the Tooltip.lua fix from this PR.  
    Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>  
    ---------  
    Co-authored-by: Claude Sonnet 5 <noreply@anthropic.com>  
- [PARSER] Now supports hosting a .config folder within the root-data directory that will always execute before the rest of the content.  
- The Labyrinth of Kindo'Jan: Minor updates  
    Note: File rename is intentional. Will be fixed in next commit.  
- PTR: Parse  
- Raids/The Unbinding of Kith'ix: Restore proper UpgradeMapping  
- Raids: The Unbinding of Kith'ix  
- [Tool] Add commit-matched database synchronization  
    Download public release assets for the current Git commit, verify checksums before replacement, and provide optional non-blocking Git hooks.  
- [CI] Publish commit-addressed database snapshots  
    Build Parser output for selected commits, upload short-lived Actions bundles, and publish checksum-verified release assets with retention metadata.  
- PTR: Update Wago  
- Moved some QI fields and updated Standard.lua  
- Fixed mistake in QI refactor for Zul'Aman WQs  
- [Timeline] Update forever beta.  
- [Misc.] Update annotated: InstanceHelper.  
- Refactor quest item definitions to use "qi" for quest items in Zul'Aman WQs  
- [Misc.] Update annotated: shortcuts.  
- [Locale] Update zhCN: Forever.  
- Fix a few more reported errors  
- [ERA] Adjusted blacklisted criteria data types.  
- Deprecated some IsClassic conditionals that had weird requirements.  
- Updated requirement for Exploration being required. (Forever is technically not IsClassic flagged)  
- Fix a few reported errors, add Blizzcon gacha pets  
- Moved the TAXIMAP\_OPENED handler to the FlightPath file where it is used.  
- Refactored the No Skill Level filter to only exist in the Season of Discovery environment.  
    You can now add an event handler for OnUpdateModeFilters events.  
- [DB] Barter Boulder forced as BoP so it works properly with Costs prior to being loaded in the game client  
- Deprecated app.AfterCata as its only reference is no longer required.  
- Deprecated app.GetSpellName as all classic environments seem to support C\_Spell.GetSpellName now.  
- [FOREVER] Updated Wago DB to 1.60.1.69893. This appears to have fixed a number of column names.  
- [Logic] Moved some field cache assignments to the classes which define them  
- [Misc.] Add function annotation.  
- [Logic] Remove debug print from social updates & use ATT print for target request  
- [Misc.] Add function annotation.  
- [CLASSIC] Removed the SkillLineAbility wago file as it was causing some weird issues with skills that don't have a valid ATT spellID assigned.  
- Fix expansion filter for content added in later patches (#2499)  
    * fix: honor parent expansion in expansion filter  
    * Enhance ExpansionContent filter logic  
    Add logic to keep non-collectible containers traversable for mixed-expansion content.  
    * Reduce comments  
- [CLASSIC]: Call in the Cavalry: restrict criteria to the races that can use them (#2536)  
    Call in the Cavalry: restrict criteria to the races that can use each mount  
    The criteria of achievement 727 are automated from the War Mount each one is  
    earned by, but the restrictions that mount carries are not carried with it, so  
    every mount in the achievement counts against every character.  
    On a pre-2.0.1 client the War Mounts need the matching riding skill, which is  
    why the items themselves are race restricted (Whistle of the Black War Raptor  
    is Orc/Undead/Troll, Black Battlestrider is Dwarf/Gnome, and so on). A Human  
    therefore sees seven criteria it can never complete: the four Horde mounts, the  
    Gnome mechanostrider, and the two Draenei/Blood Elf mounts that do not exist  
    yet. The same race restrictions are already on the vendor items in Stormwind  
    City and Orgrimmar and in the item DB; this puts them on the criteria too.  
    2.0.1 replaced those items with unrestricted versions, so the race data is  
    fenced to before that patch. Swift Warstrider and Black War Elekk get the  
    timeline of the mounts they are earned by, which keeps them out of builds where  
    those mounts do not exist.  
    Co-authored-by: Claude Opus 5 <noreply@anthropic.com>  
- The Labyrinth of Kindo'Jan: Introductory Quests  
- Cache GetTradeSkillDisplayName for performance.  
- [UI] Move the default window handler registers prior to OnInit for each window (don't assume to register every event just because a window has defined it)  
- [UI] Window handler registration is now performed automatically following the OnInit action of a window when it is built. Manually calling self:RegisterEvent within Window OnLoad is no longer necessary  
- [Phase] Forever: update build.  
- [DB] Forever: Update timeline.  
- [DB] Forever: update Ruins of Lordaeron.  
- [DB] Forever: Update Hall of Thanes.  
- [DB] Forever: Update timeline.  
- [DB] Forever: Update timeline.  
- [DB] Removed some obsolete ALL\_BOSSES variables  
    [Parser] InstanceHelper.TreatBossesAsNpcOnly can now be set for old/non-Retail Instance definitions to expect utilization of NPCIDs directly instead of EncounterID  
- PTR: Parse  
- [ERA] New DB files broke Beast Training.  
- [DB] Forever: Update raceid.  
- [DB] Forever: Update mapid.  
- [ERA] Updated Wago DB files.  
- [FOREVER] Added initial Wago DB 1.60.1.69876  
- [DB] Couple new Heritage quests added to LockedQuestDB  
    [Logic] Fixed the Once-per-account indicator not showing on some OPA quests  
    [Logic] Fixed completed Locked quests no longer being considered collectible once they became Locked Account-wide  
- [DB] Forgot Highmountain...  
- [DB] Added source achievements & lock criteria for Heritage quests  
- [Logic] Fix possible issue with Coroutine handling  
- [Logic] Use a simple StackIndex var for running a stack since Stack and StackParams will always be in sync  
- Merge branch 'master' of https://github.com/ATTWoWAddon/AllTheThings  
- [Logic] Double OnInit functions combined into one  
    [Logic] Commented out all handling for 'achievement\_criteria' symlink. This is obsolete and no longer used in any game flavor.  
- Fix a few reported errors, update Mount/ToyDB for 12.1.5.69848, setup Wow Forever collector items  
- [UI] Window Definition adjustments  
    * Moved logic from BuildSettingsForWindow directly into RecordSettings since it had no other callers  
    * Removed the report if a window loaded with no Settings (technically we can allow this)  
    * Window Definition Defaults are now applied to window settings as a fallback table  
- [UI] Window Definition refactoring  
    * Moved more functionality into self-referencing Window functions  
    * DefaultWindowSettings is now a static table and only referenced in the metatable of regular window settings tables  
    * Separated ApplyWindowSettings & ApplyGlobalWindowSettings (driven by app.Settings)  
    * Window loading delayed from OnSavedVariablesAvailable to OnInit (still prior to loading screen completion) so that Settings will always be initialized  
    * Applying window settings always removes RecordSettings to prevent inaccurate current window states from being recorded  
    * Load/Save are now reserved window-based functions (OnLoad/OnSave can be provided by the Definition as normal) and cleaned up their usage  
    * Pre-called Windows are now shown during OnLoad instead of OnRefreshCollectionsDone (much earlier in intro sequence)  
- [Logic] Adjusted Profile window settings being copied into window settings table (noop)  
    [Debug] PrintTable can now accept a 3rd param for a preface text to display prior to printing the table  
- [Logic] Save the 'visible' state of a window into the Profile properly (how did this ever work before wtf)  
- [UI] Apply proper visibility to windows based on their settings when loading  
    [Logic] Moved RecordSettings as a direct function  
- Fix several reported errors, adjust tabs  
- [Locale] Update zhCN. (#2549)  
    * [Locale] Update zhCN: punctuation, spacing and terminology cleanup  
    * [Locale] Update zhCN: fill in remaining TODO cn strings  
    * [Locale] Update zhCN: fill remaining commented-out cn placeholders  
    * [Locale] Update zhCN: fill in missing cn and drop duplicated ones  
- Fixed timelines of:  
    Vanilla hallow's end  
    Cata rework of hallow's end  
    Harvest festival  
    Vanilla love is the air  
    Vanilla lunar festival elders  
    Vanilla midsummer fire festival  
    Vanilla winter veil original quests  
    Vanilla second winter veil quest chain and gifts  
    Vanilla children´s week  
    TBC children´s week  
    TBC brewfest  
- [DB] Forever: add Ruins of Lordaeron.  
- [DB] Forever: add Hall of Thanes.  
- Zul'Aman/Achievements: Fix an issue of ach62413 re-appearing as NYI  
    - ach 62413 was deleted with the launch of 12.1.0 and was replaced by ach62297  
    Parser: Silence warnings related to shop cosmetics added in 7f8155322361d95018daf2049ddf4a7fe6423e51  
- The Labyrinth of Kindo'Jan: Add Achievement Titles  
- [Misc.] Fix typo.  
