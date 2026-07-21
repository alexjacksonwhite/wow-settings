# AllTheThings

## [5.2.11](https://github.com/ATTWoWAddon/AllTheThings/tree/5.2.11) (2026-07-19)
[Full Changelog](https://github.com/ATTWoWAddon/AllTheThings/compare/5.2.10...5.2.11) [Previous Releases](https://github.com/ATTWoWAddon/AllTheThings/releases)

- prase  
- [Parser] Harvested some object names & cleaned some span-ed object names  
- [DB] Added Prize Chest for Decor Duel  
- [DB] De-duped Schematic: Reaves Module: Wormhole Generator Mode  
- [DB] Removed a Healing Potion on a quest due to API data  
- [DB] Added a bunch of BossObjects  
- [Logic] Improved the ShouldExcludeFromTooltip performance when processing search results  
- [Logic] Game tooltips for NPC/Objects now ensure they apply the current Instance Difficulty to the root search so that Fillers properly account for it (when Objects are only sourced as providers, the Difficulty context of the Search is not persisted into the root of the search)  
- [DB][Classic] Fix Dalaran Brilliance mage books  
- [DB] Switched a lot of Classic Herbalism Items from having raw coords to using maps\_disp (for now, this also feels redundant...) since they are linked via provider to proper Object nodes with identical coord data  
- [Logic] Passive Mini List expansion should bypass 'Filled' Things for a cleaner default appearance  
- [Logic] Added a report helper for duplicate event registrations in ATT  
- [Logic] Fixed an overridden Event registration causing instance lockouts to not automatically refresh  
- [Logic] RefreshAllQuestInfo hooked to LOOT\_READY instead of LOOT\_OPENED (some fast loot addons can loot without opening the loot window, thereby skipping the event and ATT detection of quest completions)  
- [DB] Fixed Evergreen Vine questIDs  
    [Contrib] Added another looting object spell  
- [DB] Adjusted World Drops & Nefarian NPCID links (fixes #2213)  
    [Misc] Added a Python script to batch convert Item names into ItemID with comment using itemDB.json as reference  
- Fix a few reported quest and object errors  
- Bump wago files to Anniversary 2.5.6.68775  
- [Contrib] Various Event and Object report updates  
    - Contributor Events are now registered separately from Main ATT Events so that they can be hooked/unhooked without conflict with other components that may use the same Event  
    - Contributor Events are included in /att debug-events chat output  
    - Added Contributor.ParseLoot to consolidate handling of loot-parsing needs in ATT  
    - 'Looting' spell cast no longer performs the Object existence check in ATT (this led to many inaccurate reports in areas with many lootable objects in close proximity depending on character facing direction etc.)  
    - 'Looting' spell cast is now registered for 10 sec whenever an Interactible is 'noticed' by the Client (previously it required the Interactible to be the 'current' Interaction for the Client, which led to missing potential reports if someone turns their character away from the Object before looting)  
    - Object detection is now verified from the actual loot event after 'Opening' an Object (this allows perfect accuracy of knowing what ObjectID was used to give the Loot, and also allows capturing the looted Items/Currency into the Report Dialog if the Object is missing for aiding in proper Sourcing)  
- [DB] Couple providers on raid achieves  
- [Debug] Handle secret values safely in PrintTable  
- [Logic] Fixed objects & NPC providers potentially being reported as an unhandled cost type when also linked to a completable Thing  
- Correction to Request of the Arcantina requirements  
- [Logic] /att debug-events now fires an ATT event so that multiple Event sources can switch to Debug printing for handled Events  
- [Logic] Load Events before Commands  
- [Logic] Revised handling of TryPopulateQuestRewards so that Filling logic and API quest population work in tandem better (fixed many situations where various World Quests would show duplicated Item rewards with no quantifyable differences)  
- [Logic] Shifted priority of 'Source Locations' information type so it reliably falls in the correct tooltip order  
- [Logic] Micro-optimization in NestObjects  
- [Logic] The \_\_FillImmediate flag on a group in FillGroups will now force it to fill immediately (instead of potentially being delegated to a host Window's Runner)  
- [DB] [CN Wrath] Remove Duplicated Golden Ashes of Al'ar with wrong spell id  
- DB Updates to SOD, Wrath CN and MOP  
    * Bump wago files to MOP 5.5.4.68716  
    * [DB] 22 Long forgotten Classic Mounts added  
    * Bump wago files to patch 3.4.5.63697  
    * Bump toc  
- Bump TBC anniversary wago files to 2.5.6.68749 (#2464)  
- [Logic] Custom Collect info is now a proper information type  
- [Logic] Removed redundant tooltip info line (already an information type)  
- [Logic] Title is now a proper information type  
- [Logic] Time Remaining is now a proper information type and placed much higher up in the tooltip  
- [Logic] Active World Quests now show an indicator icon in ATT lists  
- Fix some reported quest and object errors  
- [Logic] Converted ipairs use in Cost logic to raw for loops for better performance  
- [Logic] Adhoc Updates now send their sub-groups for Cost updates as well to ensure that visibility is accurately updated for Costs listed under freshly-completed content  
- [Logic] Simplified Cost adhoc update functions and added a report if a Cost tries to update an unhandled Type  
- [Logic] Currency Costs are now considered Costs in ATT until no Purchases remain using that Currency (possibly temporary to ensure visibility of Currencies since some ATT cost amounts are not accurate for certain currencies)  
- Corrected comments of some Abundance HQTs.  
- [Logic] Allow secret name values when printing quest completion to chat (haven't been able to test this specifically hopefully it's fine)  
- [DB] Removed the extra Miniature Winter Veil Tree so there's no misleading timelines  
- Adjust Showdown lore and update some FP details  
- Fixed the logic on the Brewfest Rams vendor.  
- Fix a few reported errors  
- MOP: Added the 502 ilvl Miniature Winter Veil Tree.  
- Moved Monk Training (Draenei) to NYI Quests.  
- MOP: Removed Horde Trauma.  
- MOP: Added spell ranks for Master of Anatomy.  
- MOP: Rebuilt DB.  
- MOP: Fixed FactionBonus to be properly account wide again.  
- Misc fixes (#2463)  
    * Added timeline of the patch 1.15.9  
    * [TBC] Fix Akama's Promise 2 variants triggering reports  
    * Timeline correctly vainilla pvp quest/items/titles  
    * [CN] Proper implementation of China's Lunar New Year event retail version  
    * [DB] Added Sunflare Driftmoth item id, added to promo list  
    * [MOP] Update wago locales  
    * fix conflict to merge  
- [Classic] Class Trial 90 not available in MOP Classic yet (#2461)  
    and fix real money status  
- MOP: Legend of Pandaria title wasn't available until WOD.  
- MOP: Fixed syncing Toys that are tracked as "ToyEventually".  
- MOP: Fixed the Cursed Swabby Helmet.  
- [Logic] Fixed an issue where entering a partially-saved Instance or Difficulty would fail to expand the Mini List as expected (based on settings)  
- [DB] De-duplicated the Showdown World Bosses in a hopefully-agreeable way... (Blizzard always makes up some new way to design content that we try to deal with)  
- [DB] Fix maps assignment so that Val and Naigtal mini lists are not janked up  
- [Logic] Ignore an empty displayID  
- [DB] Last 'Seeking Knowledge' quest has diff quest giver  
- Vaults of Atal'Utek: Altar of Fangs  
- [Logic] Don't try to populate quest rewards for quests in /att rawlist  
- Update Mount/PetDB for 12.1.0.68675, add shop pet, fix some reported errors  
- [Logic] Cache by 'criteriaID' again so that Criteria show Source Paths and do not consider themselves as 'missing' in ATT when shown in windows without their Achievement context  
- [Logic] Minor adjustments to /att rawlist  
- [Logic] Fixed a currency display issue when a deleted currency is a Cost on an old Item  
- [Logic] Use wipearray when force updating a window's rowdata  
    [Logic] Removed unused 'got' param from DGU  
    [Logic] Removed unnecessary 'Raw List' window refresh attempt from DirectGroupRefresh  
    [Logic] Use DirectGroupRedraw from Raw List DLOs instead of Refresh  
- The Coiled Isle: Even MORE stuff (mostly Treasures)  
- [Logic] Fixed an issue with rawlist where the "smart" expansion was causing a Lua error when checking DLO rows which had not yet been loaded  
- Added quest item.  
- PTR: Update Wago  
- Mounts: Sunflare Driftmoth, a new 6-month-subscription reward  
- [DB] Added 'Offering of Unalloyed Abundance'  
- Fix some reported errors, add new quests  
- The Coiled Isle: More stuff (mostly Rares)  
- PTR: Parse with DynamicObjectDB  
- [Logic] Clean up some unused locals  
- [Logic] Adjust Contains tooltip sorting to show non-filled Things before filled Things (i.e. a Cost directly for a Thing is prioritized above a Cost for a Cost etc.)  
- [Parser] Removed a redundant duplicate compressed data export function  
    [Parser] Empty Custom Headers which contain no useful data after parsing will now be omitted from export  
- [Logic] Fixed popouts being still connected to their original parent group and affecting Main list data with dynamic popout processing  
- [Logic] Spell Rank collection/detection is now only performed in Classic environments  
- Added currencies into DB harvester.  
- [DB] 'Early Morning Training' is no longer available  
- Classic: Rebuilt the DB for all flavors.  
- [Misc.] Fix typo: README.  
- [Classic DB] Update MOP Classic ItemDBs (#2462)  
- [Parser] Retail: Simplified how we clean Wago CSVs in batch update  
- [Logic] Instead of throwing an error (which is sometimes within another thread context and gets lost) we will capture a report dialog  
- [Logic] Couple fixes for /attfinditems in Classic (though it still seems horribly broken)  
- [Logic] Blizzard stop it with the 'ToDebugString' checking on every table omg  
- The Coiled Isle: Some additional work  
- PTR: Update Wago  
- [Sync] Don't store character lookups by guid if it isn't saved for that character (maybe really old data)  
- [Logic] Added check/cleanup to not store Timestamp values for character saved variable keys prefixed with "\_\_"  
- [Logic] Fix nil compare in NPCNameFromID  
