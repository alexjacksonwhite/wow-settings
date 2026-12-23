# AllTheThings

## [5.5.10](https://github.com/ATTWoWAddon/AllTheThings/tree/5.5.10) (2026-12-22)
[Full Changelog](https://github.com/ATTWoWAddon/AllTheThings/compare/5.5.9...5.5.10) [Previous Releases](https://github.com/ATTWoWAddon/AllTheThings/releases)

- [DB] Rebuilt all DBs to include updated localizations for release.  
- [Forever] Add loot to four bounty rares.  
    - Ursol'lok drops Ursol'lok's Paws (284573)  
    - Diamond Head drops Diamond Studded Belt (284848)  
    - Gretheer drops Sand-Covered Silk Sash (286612)  
    - Krellack drops Krellack's Carapace (286609)  
    - Their bounties are gone, the items leave the Missing DB  
    - The rebuild includes the new spell of item 1399 from the Wago update  
    Assisted-by: claude-opus-5-6.  
- [Forever/retail] Redownload wago files to grab hotfixes of yesterday  
- [Debug] Show kept Mini Lists in /att memory.  
    - The lists the Mini List keeps for the maps it has shown are a root  
      of the memory report. The table holds them weakly, so the row shows  
      the ones something else still keeps alive after a collection.  
    Assisted-by: claude-fable-5-2.  
- [Debug] Show cached search results in /att memory.  
    - The cache of search results (tooltips and searches) and the cache of  
      tooltip lines are roots of the memory report. Only their own files  
      hold them, so what they add up to while playing was not reached.  
    Assisted-by: claude-fable-5-2.  
- [Forever] Describe the Crest of Lordaeron spots.  
    - List the five places where the Crest of Lordaeron treasure (614679) can  
      spawn in Ruins of Lordaeron, one at random per instance  
    Assisted-by: claude-opus-5-6.  
- [Harvester] Generate the ReagentsDB of Retail.  
    - ReagentsDB.py builds Retail from the client's data tables as well  
    - It reads the crafting data and required reagent slots of newer recipes  
    - Every pair it shares with an in-game harvest of 12.1.7 is identical  
    - Correct the reagent counts of three Shadowghast Waistguard recipes  
    - Add Arcanist's Research Board and items combined from their parts  
    - Drop unsourced recipes, such as unused quest item combinations  
    - Rebuild the ReferenceDB of Retail  
    Assisted-by: claude-opus-5-6.  
- [Docs] Document Lua tests and strategy (#2697).  
    * Add a Lua 5.1 regression testing guide under docs/tests/.  
    * Map test suites to addon behavior and relevant source files.  
    * Explain local execution, CI triggers, CSV exports, and troubleshooting.  
    * Walk through a Forever login regression and compare cache test setups.  
    * Document Parser checks, in-game verification, and testing frameworks.  
    * Include testing references from seven other WoW addons.  
    Assisted-by: gpt-6.3-astra.  
- [Performance] Store ReagentsDB pairs as numbers.  
    * The addon had a small table for each reagent and recipe pair. It is  
      now one number: craftedItemID * 10000 + reagentCount. Saves 4.4 MB  
      on Retail (measured) and about 0.7 MB on Forever (calculated).  
    * The Parser packs the pairs when it writes the ReferenceDB, so the  
      ReagentsDB source files stay readable. A pair in another format is  
      logged as an error.  
    * Add app.PackReagent and app.UnpackReagent, and use them in the  
      Reagent filler, the reagent collector and the crafted item search.  
    * /att harvest-reagents saves the readable format of the source file.  
    * Rebuild Parser.exe and the ReferenceDBs.  
    Assisted-by: claude-opus-5-6.  
- [Performance] Shrink the Item cost cache.  
    * Remember Items which aren't a Cost for anything in one flat table  
    * Items only get a cache table when there is something to put in it  
    * List the new table under the class caches of '/att memory'  
    * Add a test for finding and remembering the Costs of Items  
    Assisted-by: claude-opus-5-6.  
- [Forever] Fix Barkskin Burrow quest reputation.  
    * Deeproar Down (95107), Shatter the Stonewatchers (93832), Mystic Mix  
      (95108) and the elite Water of Hyjal (95273) need Friendly  
    * Reported by a player in game; the other quests stay at Neutral  
    Assisted-by: claude-opus-5-6.  
- [Fix] Keep Mini Lists of overlapping instances apart.  
    * A list built for one map is only reused for another map of the  
      same instance when that map has no other instance or map group  
    * Zoning into Zul'Gurub through map 233 stored the old raid's list  
      for map 337 too, so the current dungeon showed no entries  
    * Add a test for which maps share a list  
    Assisted-by: claude-opus-5-6.  
- [Forever] Add Mossmane Groverunner to The Wild King.  
    * Add the mount (item 280603, spell 1309381) to Hyjal Summit's last boss  
    * It was renamed from Gray Druid Moose Mount  
    * Remove it from the Missing DB  
    * Source: https://www.wowhead.com/forever/item=280603  
    Assisted-by: claude-opus-5-6.  
- [Locale] Update zhTW filters and labels (#2875).  
    - Localize nine collection filters, settings labels, and window controls.  
    - Use in-game names for Scenario Completion, Group Finder, and Titanforged.  
    - Update four Castle Nathria wing names and Skyhold chapters 46223–46228.  
    - Use distinct Obsidian Fragment vendor titles in Cataclysm and Mists Classic.  
    - Revise the Season of Discovery intro and label the promotion 龍與地下城（D&D）.  
    Assisted-by: gpt-6.3-astra.  
- [Feature] Use quest items by clicking Objectives.  
    - Left clicking an unfinished Objective in a window uses the item its quest  
      gives you for it, e.g. the Hippogryph Muisek Vessel. The tooltip says so.  
    - Uses one invisible secure button, placed over the hovered row. It isn't  
      available in combat, where rows work as before.  
    - Keep that button in the strata above its window: a raised window is above  
      the other frames of its own strata, so the button got no clicks there.  
    - Add tests/quest-items.lua.  
    - Add the hint text (translations need verifying) and rebuild all databases.  
    Assisted-by: claude-opus-5-6.  
- [DB] Link Soldier's Solace to Last Wishes.  
    - Soldier's Solace (96558): add its Fishing Trip (274800) reward, and the  
      Spectral Frostwyrm (255691) and Battle Cache (613848) to its objective.  
    - Last Wishes (96561): started by Fishing Trip, after Soldier's Solace;  
      ends at the Broken Fishing Basket (654150).  
    - Add both objects to the ObjectDB.  
    - Source: in-game screenshots of the reward and the cache, and  
      https://www.wowhead.com/forever/quest=96558  
      https://www.wowhead.com/forever/quest=96561  
    - Rebuild the Forever database.  
    Assisted-by: claude-opus-5-6.  
- [DB] Add objectives to the Veteran's memory quests.  
    - Wake Memories (93510): visit the Weathered Anchor (654126) on Lake  
      Everstill, at 30.5, 56.7 in Redridge Mountains.  
    - Lifted by Legacy (92101): visit the Carving (652438) on the Great Lift,  
      at 31.9, 24.0 in Thousand Needles. Also list the quest on that map.  
    - Add the Carving to the ObjectDB.  
    - Source: in-game screenshot of 93510 completing at 30.48, 56.73, and  
      https://www.wowhead.com/forever/quest=93510 (start, end and text),  
      https://www.wowhead.com/forever/quest=92101 and  
      https://www.wowhead.com/forever/object=652438  
    - Rebuild the Forever database.  
    Assisted-by: claude-opus-5-6.  
- [Fix] Read flat coords of provider-only objects.  
    - Interacting with an object that's only listed as a provider of a quest  
      objective raised "bad argument #1 to 'pairs'" for contributors (e.g.  
      object 556766 for quest 93730). Searching for one did the same.  
    - It was the last place which still expected coords to be kept by map.  
    - Add it to tests/packed-coords.lua.  
    Assisted-by: claude-opus-5-6.  
- [DB] Add owlbeasts to Testing the Vessel.  
    - Primitive (2928) and Savage Owlbeasts (2929) also count for the Wildkin  
      Muisek objective of quest 3123, not just Vicious Owlbeasts (2927).  
    - Fixed for Forever, Season of Discovery and the Standard database.  
    - Source: the quest text names all three, on  
      https://www.wowhead.com/forever/quest=3123 and  
      https://www.wowhead.com/classic/quest=3123  
    - Rebuild the databases of every flavour.  
    Assisted-by: claude-opus-5-6.  
- [Perf] Store single IDs without a list.  
    - The Parser writes qg, qs, qi, cr and sourceQuest as a number when there  
      is one ID, instead of a list of one in qgs, qss, qis, crs, sourceQuests.  
    - That's 60,965 fewer tables on Retail (5.6 MB) and 10,066 on Forever  
      (0.9 MB). The source files stay as they are.  
    - Read both forms with app.EachID, app.FirstID, app.CountIDs, app.ListIDs  
      and app.GetRelativeIDs. Lists of one, like those from before this change,  
      still work.  
    - Merging groups and resolving faction quest data treat the number and the  
      list as one property, so they can't end up next to each other.  
    - Update the functions of Brewfest, the Selfie filters and Library Books.  
    - Add tests/single-ids.lua, and run the quest chain tests with both forms.  
    - Rebuild Parser.exe and the databases of every flavour.  
    Assisted-by: claude-opus-5-6.  
- [DB] Add Segallia's other locations.  
    - Like Harleen Chirpsnide, she stands at different spots in Thaldraszus  
      depending on the order the quests are done in.  
    - List all three on Plucking Parts and It's Plucking Time.  
    - Source: https://www.wowhead.com/npc=184591  
    Assisted-by: claude-opus-5-6.  
- [DB] Add Harleen Chirpsnide's other locations.  
    - She stands at one of four spots in Thaldraszus, depending on the order  
      her quests are done in, which triggered false coordinate reports.  
    - List all four on A Roc-ing Appetite, Explosive Excrement, A Nest of Our  
      Own, Separating the Yolk, Screechflight Potluck and The Awaited  
      Egg-splosion.  
    - Source: https://www.wowhead.com/npc=183912 and a Contributor Report for  
      quest 65371 (43.0, 71.4; ATT 5.5.9-175, build 120107).  
    Assisted-by: claude-opus-5-6.  
- [Perf] Store coords as a flat list of numbers.  
    - A point is one number which also holds its map: 23930518404853 is  
      { 51.84, 48.53 } on map 2393. A single point is the number itself,  
      more are a list, sorted by map. There are no tables per map anymore.  
    - A point which doesn't fit (negative, or more than 2 decimals) stays  
      { x, y, mapID }. World Quests and the Debugger make theirs that way.  
    - The Parser packs ExplorationAreaPositionDB the same way. The harvest  
      still saves the format of the source files.  
    - Read coords with app.EachCoord, app.EachCoordMap, app.HasCoordOnMap.  
    - The cache only notes the maps to undo for groups which hold sub-groups,  
      instead of for every Thing with maps or coords.  
    - Add tests/packed-coords.lua, and update tests/battle-pet-coords.lua.  
    - The old format can't be read anymore: rebuild Parser.exe and the  
      databases of every flavour.  
    Assisted-by: claude-opus-5-6.  
- [Fix] Show coords in the Battle Pets window again.  
    - The window still read coords as a plain list, but they are stored by  
      map, so pets which take them from their NPC ended up with none.  
    - The coords of every source of a pet are now merged by map, and a  
      point which sources share is listed once.  
    - A source with coords of its own no longer replaces those of the  
      other sources.  
    - Add tests/battle-pet-coords.lua.  
    Assisted-by: claude-opus-5-6.  
- [DB] Add Vibrant Plume's Retail droppers.  
    - From Cataclysm on, Vibrant Plume (5117) is listed with the 12  
      creatures in 6 zones that drop it at 5% or more on Wowhead Retail  
      (Hinterlands owlbeasts and gryphons, Sky Shadow, Tanaris rocs,  
      Thousand Needles birds, Ironbeak Owl, Badlands buzzards).  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Vibrant Plume to Classic World Drops.  
    - Vibrant Plume (5117) had no drop source in Standard or Season of  
      Discovery. Added it to World Drops with maps + crs from Wowhead  
      Classic: 43 creatures in 13 zones for Standard (BEFORE 4.0.3 only),  
      plus the 7 SoD-only creatures (50 in 14 zones) for SoD.  
    - Retail's post-Cata drop list (120+ creatures) is not added yet.  
    - Rebuilt Vanilla and VanillaSOD world drops; db/Standard unchanged.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Vibrant Plume to World Drops.  
    - Vibrant Plume (5117) drops from 53 birds, owlbeasts, harpies and  
      hippogryphs across 17 zones per Wowhead Forever (incl. Mount Hyjal  
      Wormwings and Moonglade striders); listed with maps + crs and pruned  
      from the Missing DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Den Guardian's Crusher to Rorgish Jowl.  
    - Den Guardian's Crusher (284700) drops from Rorgish Jowl (10639) in  
      Ashenvale per Wowhead Forever; the rare is no longer a bounty, and  
      the item is pruned from the Missing DB.  
    Assisted-by: claude-opus-5-5.  
- [DB] Fix Unrepentant Heels from Galakras (#2877).  
    - Correct the six legacy item IDs across the original raid difficulties.  
    - Replace the duplicate helm (105488) with Heroic Warforged boots (105484).  
    - Update the Mists Classic and Retail instance databases.  
    Assisted-by: gpt-6.3-astra.  
- [DB] Nest Forbidden Reach knowledge in dailies.  
    - 11 profession knowledge drops of the Forbidden Reach rares now sit in  
      a dailyReward header with the daily quest that lets them drop  
    - Quests 74926 to 74936 are no longer hidden quest triggers  
    - Sir Pinchalot (74937) and Luttrok (74938) stay hidden triggers, as no  
      matching item is known  
    Assisted-by: claude-opus-5-6.  
- Fix a few minor errors  
- [Fix] Style quest objective lines in popouts too.  
    A popout moves a quest's Objectives into their own header, so the quest  
    tooltip now looks for them there as well (like Saving the Best for Last  
    97414).  
    Assisted-by: claude-opus-5-5.  
- [Feature] Show progress of sliced window updates.  
    - While a window's Update is spread over many frames, its root row shows  
      a pocket watch and "Processing..." instead of its incomplete totals  
    - From a list's second Update on it also shows a percentage: the groups  
      reached so far against those of its last complete Update  
    - The text is a temporary summaryText of the root group, removed once  
      the Update is done, cancelled or replaced  
    - The Main list lets the sliced Update of another shown window go first,  
      so the Mini List no longer waits until the Main list is done  
    - Commented-out debug prints for the timing of these Updates  
    Assisted-by: claude-opus-5-6.  
- [Forever] Hide the Alliance Silithyst quests too.  
    - Report to Marshal Bluewall (9415) and Scouring the Desert [ALLIANCE]  
      (9419) belong to the same Silithyst event, which is not in Forever  
      yet: marked CREATED\_1\_60\_1 like the Horde pair.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Hide the Horde Silithyst quests for now.  
    - Report to General Kirika (9416) and Scouring the Desert [HORDE]  
      (9422) are not in the game yet in Forever: marked CREATED\_1\_60\_1.  
    Assisted-by: claude-opus-5-5.  
- [DB] Nest Twilight Slaver's Key in its coffer.  
    - Question the Slaves (26261): the Slavemaster's Coffer (205097) is  
      now listed with Twilight Slaver's Key (60739) inside it, instead of  
      as the key's object provider, which the Parser warned about since  
      objectives were enabled.  
    Assisted-by: claude-opus-5-5.  
- [DB] List Brann's Lost Letter in Silithus drops.  
    - Brann Bronzebeard's Lost Letter (20461) now sits in Silithus zone  
      drops with its silithid droppers in Standard and Season of  
      Discovery, and starts Brann Bronzebeard's Lost Letter (8308) as qs,  
      matching Forever.  
    - Rebuilt Vanilla and VanillaSOD zones; db/Standard not included.  
    Assisted-by: claude-opus-5-5.  
- [Forever] List Brann's Lost Letter in Silithus drops.  
    - Brann Bronzebeard's Lost Letter (20461), which starts Brann  
      Bronzebeard's Lost Letter (8308), now sits in Silithus zone drops  
      with the 17 silithids Wowhead Forever lists it from, instead of  
      those creatures being on the quest.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Source Irondeep Supplies from its crate.  
    - Irondeep Supplies (17522) is looted from the Irondeep Supplies object  
      (178785) in Alterac Valley; added it as a provider on both Irondeep  
      Supplies quests (5892, 6985) and removed the item from the Missing DB.  
    Assisted-by: claude-opus-5-5.  
- [DB] Make two quest reward toys rewards again.  
    - Holy Pet Leash (263871) from Pet Wranglin' (93965) and Aqir Egg  
      Cluster (175063) from Coming Out of His Shell (58810) are toys the  
      quests reward, not items they provide, so they collect again.  
    Assisted-by: claude-opus-5-5.  
- [DB] Make Lucky Duck a reward of Friend on the Mend.  
    - Lucky Duck (198857) is the toy Friend on the Mend (70058) rewards on  
      turn-in, not an item it provides, so it collects as a toy again.  
    Assisted-by: claude-opus-5-5.  
- [Fix] Cache window settings on startup as well.  
    - Row indent adjustment and icon portrait settings are cached on  
      OnStartup too: OnSettingsRefreshed no longer fires after login until  
      a setting changes, so rows used the defaults until then  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add the classic Tier 0.5 quests as HQTs.  
    - 40 classic Tier 0.5 quests that are in the Forever client but had no  
      entry: An Earnest Proposition [H] (8913-8920), Anthion's Parting  
      Words (8951-8959, 9016-9022) and Saving the Best for Last  
      (8999-9014), all hidden quest triggers in the Tier 0.5 file.  
    - The TBC-only Draenei and Blood Elf versions (10492-10499) are left  
      out: Forever's client doesn't have them.  
    - Rebuilt db/Camelot (also picks up the druid quest maps from #2881).  
    Assisted-by: claude-opus-5-5.  
- [Fix] Keep hidden lists out of window categories.  
    - New app.IsInDatabase (Cache.lua): whether a group is under the main  
      list, not only in Unsorted, Never Implemented or another hidden list.  
    - Battle Pets, Appearances, Achievements and Attunements now skip  
      sources outside the main list, and Things that are only there.  
    - Professions picks a recipe's source from the main list only.  
    - Instances and the field search windows use the shared helper.  
    - New tests/database-root-check.lua covers the helper.  
    Assisted-by: claude-opus-5-5.  
- Reorder refresh events and Transmog passes (#2880)  
    * [Perf] Reorder refresh events and Transmog passes.  
    - The refresh chain ends at OnRefreshComplete: OnRefreshCollectionsDone  
      is removed and its hooks moved there, to OnRecalculateDone (quest cost  
      pass) or to OnRefreshCollections (saved instances, pet ID sync)  
    - Completed quests and Classic achievements are read on  
      OnRefreshCollections instead of on every OnRecalculate  
    - The Done message prints only after a refresh, not a settings change  
    - The SourceID scan runs on every refresh, whatever the settings  
    - The Unique pass reruns on OnRecalculate only when its mode changed  
      (Completionist, Main Only, profile switch, Transmog tracked) or after  
      a scan, and starts over if the mode changes while it runs  
    - Window refreshes are no longer skipped before the first refresh  
    Assisted-by: claude-opus-5-5.  
    * [Perf] Save a settings slider only when it changes.  
    - A settings refresh sets each slider to its stored value, which fired  
      OnValueChanged and saved the setting again: Settings.OnSet, a search  
      cache wipe and another settings refresh, for every slider  
    - The slider now saves only when its value differs from the setting  
    Assisted-by: claude-opus-5-5.  
    * [Perf] Drop redundant window redraws on settings.  
    - Every change of a setting refreshes the settings, then the windows  
      (OnSettingsRefreshed -> OnRefreshWindows), and a window Refresh  
      redraws its rows: the explicit OnRedrawWindows only drew them twice  
    - Removed from the Tooltips display swaps and progress colors (Color),  
      the icon portrait options (Interface) and the color pickers and  
      resets (Accessibility)  
    Assisted-by: claude-opus-5-5.  
    * [Perf] Read saves on refresh without OnSavesUpdated.  
    - ReadSaves() only reads the lockouts; RefreshSavesCallback() reads and  
      then fires OnSavesUpdated, for game events and delayed reads  
    - A refresh of the collections reads the saves right away, so its  
      OnRefreshComplete shows them without an extra window redraw; only a  
      read which has to wait (combat, game not ready) fires OnSavesUpdated  
    - The minimap difficulty icon also updates on OnRefreshComplete  
    Assisted-by: claude-opus-5-5.  
    * [Fix] Run the quest cost pass on OnRefreshComplete.  
    - On OnRecalculateDone, the later OnRecalculate\_NewSettings full cost  
      update reset the Costs runner and dropped the queued quest checks  
    Assisted-by: claude-opus-5-5.  
    * [Fix] Count appearances learned mid Unique pass.  
    - AccountUniqueSources\_ADD takes a 'live' flag: a SourceID unlocked by  
      a learn event during the Unique pass also counts right away, so its  
      shared appearances are reported and updated  
    - SourceIDs found by the pass itself still wait for the pass to end  
    Assisted-by: claude-opus-5-5.  
    * [Perf] Drop events superseded by pending ones.  
    - SupersededBy lists the events which cover an event: OnRefreshWindows  
      is covered by OnRefreshComplete and OnUpdateWindows  
    - Events whose EventSequence chain reaches a covering event are added  
      on first use, and rebuilt after LinkEventSequence  
    - A superseded event is dropped in HandleEvent and QueueSequenceEvents  
      while a covering event is queued, in the sequence stack, or waiting  
      for its CallbackEvent (now tracked)  
    - A settings change which recalculates no longer refreshes the windows  
      mid-recalculate before OnRefreshComplete updates them  
    Assisted-by: claude-opus-5-5.  
    * [Perf] Refresh settings after refresh only if waited.  
    - OnRefreshComplete no longer runs a second UpdateMode, which applied  
      every filter and refreshed the settings again after every refresh  
    - It only clears NeedsRefresh (Skip:AutoRefresh) and refreshes the  
      settings, so the 'after refresh' mode text goes  
    Assisted-by: claude-opus-5-5.  
    * [Fix] Always recalculate on a profile switch.  
    - Switch, Copy, the automatic profile and the profile keybind use  
      UpdateMode("FORCE"), whatever the new profile's Skip:AutoRefresh  
    - Deleting the active profile forces the following UpdateMode as well  
    - A profile with Skip:AutoRefresh no longer leaves stale windows and  
      the 'after refresh' mode text until a manual refresh  
    Assisted-by: claude-opus-5-5.  
    * [Perf] Supersede OnUpdateWindows during recalculate.  
    - OnUpdateWindows is dropped while OnRecalculateDone, or an event which  
      leads to it, is still to come: OnRefreshComplete updates the windows  
    - OnRefreshComplete itself isn't listed, since the OnUpdateWindows  
      which covers the others is triggered while it is still queued  
    Assisted-by: claude-opus-5-5.  
- [Feature] Show ATT objectives on quest objective lines.  
    With Objectives on in the Information section, a quest tooltip's own  
    objective lines take the look of ATT's matching Objective.  
    - The line keeps the game's text and color, and gains the Objective's  
      icon and progress (finished, hidden Objectives included).  
    - Lines without an ATT Objective get the icon an Objective falls back  
      to (the quest's), so they line up with the others.  
    - Those Objectives are left out of the Contains list; their children  
      still show there.  
    - Objectives now runs just before the Contains list (2.89), so the order  
      no longer depends on the localized name.  
    Assisted-by: claude-opus-5-5.  
- [Feature] Merge instance quest objectives into master.  
    Assisted-by: claude-opus-5-5.  
- [Contrib] Treat Araj's Phylactery as mobile.  
    - Araj's Phylactery (177241) spawns where Araj the Summoner dies, so  
      its position varies; skip the coordinate check for it.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Classic-Mists instance quests.  
    Wowhead quest objectives for the dungeon and raid quests of Classic  
    through Mists of Pandaria (46 files, 1119 objectives).  
    - Item turn-ins move from the quest cost to cost objectives; gold and  
      non-objective items stay on the quest.  
    - Faction-pair wrappers (aqd/hqd) get shared objectives when both  
      quests list the same objectives (Tier 0.5 sets).  
    - Provided items become qi; kill targets use an NPC provider.  
    - Dire Maul trap/Knot objectives stay BEFORE 4.0.3 like their costs.  
    - Removed quest-level cr that duplicated a kill objective (8995, 30093).  
    - No coords inside instances (dropped Wowhead's Zul'Aman points).  
    - 7632 and 8784 left as they were: their starter items need checking.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Added maps missing in the kitty druid quest chain  
- [Forever] Add every Stone of Binding spot.  
    * The Stones That Bind Us (2681) now lists the positions of all 18  
      Stones of Binding (141812, 141857, 141858, 141859) in Blasted Lands.  
    Assisted-by: claude-opus-5-5.  
- [Feature] Skip repeatables in the Warband Cache.  
    * The Warband Cache scan leaves out quests ATT knows as repeatable  
      (daily, weekly, world quests, ...), since those unflag for every  
      character anyway. Entries from older scans drop out on the next scan.  
    * Add tests/warband-cache.lua, covering which quests a scan keeps.  
    Assisted-by: claude-opus-5-5.  
- [Fix] Only track Quest Objectives along with Quests.  
    - With Quests disabled, Quest Objectives kept counting: it showed in the  
      mode (e.g. "Transmog + QuestObjectives Only") and could not be unticked  
    - Quest Objectives now only counts for the mode and as collectible while  
      Quests is tracked, and keeps its own setting for when it is again  
    - Heirloom Upgrades follows the same rule with Heirlooms, which only the  
      mode did before  
    - Adds tests/tracked-thing-parents.lua  
    Assisted-by: claude-opus-5-5.  
- [Contrib] Stop reporting more generic chests.  
    * Ignore Battered Chest (2843) and Solid Chest (2855, 4149, 153451,  
      153453): they spawn in dozens of places and are not sourced.  
    Assisted-by: claude-opus-5-5.  
- [Parser] Build PTR with quest objectives.  
    * Add the OBJECTIVES tag to ptr.config, matching retail.config.  
    Assisted-by: claude-opus-5-5.  
- [DB] Parsed Retail with Objectives.  
- [Parser] Build Retail with quest objectives.  
    * Add the OBJECTIVES tag to retail.config, like every other flavour.  
    * Quests in Retail now list their objectives, and the Quest Objectives  
      settings show up there.  
    * PTR keeps its own tag list and is unchanged.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Missed a change in the last commit  
- [Forever] Open Metzen (8746) to Alliance.  
    * Remove the Horde restriction from the Orgrimmar version of Metzen the  
      Reindeer (8746): Alliance characters can accept it too.  
    * Rebuild the compiled DB, which also adds the Great Cat Spirit Statue  
      (673394) and the relic object translations from #2878.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Extra fixes to the druid cat form quests  
    [DB] Added entries to all languages less IT to the objects of the cat form in forever  
    [DB] Added Great Cat Spirit Statue because if the player doesn't click the object, the player is killed during the quest.  
- [DB] Add boss objectives to Legion+ instance quests.  
    - Quests whose Wowhead objective only names a boss now list it with the  
      creature this instance's file already has for that boss  
    - Legion: Trial of Valor, Nighthold, Return to Karazhan  
    - Shadowlands: De Other Side, Sanguine Depths, Necrotic Wake, Tazavesh  
    - Dragonflight: Dawn of the Infinite, Halls of Infusion  
    - The War Within: Ara-Kara, City of Threads. Midnight: Sporefall  
    - To the Test: Rune of Shadowbinding 78154 lists its three bosses, with  
      Lydiara's Rune 209999 as a provider of each instead of a quest item  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Noggle's Razorblade.  
    * Source Noggle's Razorblade (287076) as a reward from Noggle's Lost  
      Satchel (8282) in Silithus.  
    * Remove its appearance from the Missing DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add the druid cat relic objects.  
    * Relics of the Fang (672821), Claw (673093) and Silent Shadow (673094)  
      now provide their items on the Moonglade quests 98342, 98396, 98404.  
    * Add their coordinates in the Stormrage Barrow Dens.  
    * Add their names and models to the ObjectDB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Fix the Great Cat Spirit druid quests.  
    * Correct the Great Cat Spirit's position on 98342, 98396 and 98739.  
    * Link the Tauren chain: 98340, 98405, 98342, 98739.  
    * Link the Night Elf chain: 98393, 98394, 98396, 98731.  
    * Offer The Great Cat Spirit (98340) to Windshaper Skyborne.  
    * Mark the faction and step of the same-named quests.  
    Assisted-by: claude-opus-5-5.  
- [Misc] Remove some commented code  
- [Logic] Protect attempting to refresh windows before any data has actually finished refreshing on login/reload  
- [Locale] Update Warforged translations.  
    - Use the Mists Classic frFR and zhTW labels for Warforged header -228.  
    - Use the base koKR label from ItemNameDescription 11428 without Heroic.  
    Assisted-by: gpt-6.3-astra.  
- [Quests] Follow quest starter items in Quest Chain.  
    * Show the items which start a quest under it again: the chain only  
      read them from providers, and they are in qss now  
    * Continue the chain with the quests those items come from, in all  
      three Quest Chain layouts  
    * List quests started by a quest's rewards as its follow-ups  
    * Stop at items that can be traded or have a source without a quest  
    * Add tests/quest-chain-starters.lua  
    Assisted-by: claude-opus-5-5.  
- Moved the Lost Mail quest chain to Legion Dalaran rather than Broken Isles.  
- [DB] Add Windle Sparkshine in Northrend Dalaran.  
    * Add vendor Windle Sparkshine (29261) to the Northrend Dalaran  
    * Source Windle's Lighter (44435) from him  
    * Rebuild the Wrath, Cata and Mists DBs, which also applies the  
      recent removal of objectives that restate a quest's starter  
    Source: https://www.wowhead.com/npc=29261  
    https://www.wowhead.com/wotlk/npc=29261  
    https://www.wowhead.com/mop-classic/npc=29261  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Windle Sparkshine in Legion Dalaran.  
    * Add vendor Windle Sparkshine (97213) to the Broken Isles Dalaran  
    * Source Windle's Lighter (44435) from him  
    Source: in-game screenshot, https://www.wowhead.com/npc=97213  
    Assisted-by: claude-opus-5-5.  
- [DB] Drop objectives that restate a quest's starter.  
    - 102 quests started by an item (qs) also listed an objective named  
      after that same item and holding nothing else: 101 in Standard, and  
      Combine Diseased Nature Staff (95555) in Forever. It is removed.  
    - Lost Mail (41368): its objective also named the Lost Mail object  
      (247797) and a coordinate; the coordinate moves onto the object,  
      which already lists the item.  
    - An objective which uses the starter but is named otherwise stays,  
      e.g. "Brinestone Shards collected" of What Will It Mine? (55531).  
    - Rebuilt the Forever compiled DB.  
    Assisted-by: claude-fable-5-2.  
- [CI] Update tool binaries in NuGet PRs (#2876).  
    - Centralize eight NuGet versions and generate KeraLua binding redirects.  
    - Group minor and patch updates in a daily Dependabot check.  
    - Build the Dependabot PR head on Windows x64 with read-only access.  
    - Check shared CSV dependencies and reject stale or incomplete builds.  
    - Commit changed outputs to the same PR and leave merging to maintainers.  
    - Test package discovery, deployment paths and PR safeguards offline.  
    Assisted-by: gpt-6.3-astra.  
- [Docs] Add comment guidelines for maintainers.  
    - Explain the purpose and behavior of code in comments readers can scan.  
    - Cover inputs, outputs, side effects, failure cases and test expectations.  
    Assisted-by: gpt-6.3-astra.  
- [Forever] Complete the Tier 1 token quests.  
    - Loren Ravenlock (268044) starts all 18 token quests in Mount Hyjal.  
    - Add Blood Pact (99008, 99010, 99015), A Kingly Tribute (99027,  
      99030, 99033) and Heart of Flesh, Heart of Stone (99019).  
    - Add the tier helm, shoulder and boot rewards seen on Wowhead.  
    - The token is the first objective on all but quest 98970.  
    - Corrupted Gloves (279034-279036) drop from Ravus in Barrow Deeps.  
    - Mantle of the Grand Crusader (285872) drops in Stratholme from  
      Grand Crusader Dathrohan.  
    - Remove the newly sourced items from the Missing DB files.  
    - Sources: Wowhead Forever news 384297, NPCs 268044 and 259905, and  
      the quest and item pages.  
    - Compiled Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [DB] Fix six open data issues.  
    * Voices From the Dust (12068) costs 5 Sacred Mojo (36758), which now  
      lists its droppers.  
    * SoD: sell Darkclaw Bisque, Smoked Redgill and Dense Runecloth Bandage  
      (232434/232437/232443) at Enkles (17068) and Quinard (17070).  
    * Grimand Elmore (1700) is only for Humans.  
    * The Heartblood's Strength (12732): add the Suntouched Water coord.  
    * Scouting Map quests 94957 and 89388 are breadcrumbs; the latter  
      leads to Magisters' Terrace: Homecoming (86543).  
    * He's Gone Mad! (50466) is a breadcrumb. Lock Building For Professions  
      (36100) and the low level Shadowmoon Invasion! (37289).  
    Source: https://www.wowhead.com/quest=12068  
    Source: https://www.wowhead.com/item=36758  
    Source: https://www.wowhead.com/classic/npc=17068  
    Source: https://www.wowhead.com/classic/npc=17070  
    Source: https://www.wowhead.com/classic/quest=1700  
    Source: https://www.wowhead.com/quest=12732  
    Source: https://www.wowhead.com/quest=89388  
    Source: https://www.wowhead.com/quest=47586  
    Source: https://www.wowhead.com/quest=36412  
    Fixes #2793  
    Fixes #2542  
    Fixes #2320  
    Fixes #2174  
    Fixes #1931  
    Fixes #1244  
    Assisted-by: claude-opus-5-5.  
- [DB] Rebuilt all dbs.  
- [Forever] Hide the Twilight Cultist items.  
    * The Twilight Cultist Cowl, Mantle and Robe (20406-20408) and the Ring  
      of Lordship (20451) belong to the Abyssal Council, which isn't live:  
      mark them as CREATED\_1\_60\_1.  
    * None of the Twilight's Hammer mobs with Forever kills on Wowhead drops  
      the set (e.g. 0 in 7937 for Twilight Avenger). The creatures which  
      still list it have the same counts as on Wowhead Classic.  
    Source: https://www.wowhead.com/forever/npc=11880  
    Source: https://www.wowhead.com/forever/item=20406  
    Assisted-by: claude-opus-5-5.  
- [DB] Add a ReagentsDB for the Classic flavours.  
    * ReagentsDB.py (was ForeverReagents.py) builds the ReagentsDB of  
      Forever, Era, TBC, Wrath, Cata and Mists from the clients' data, for  
      the recipes which are sourced in each compiled DB.  
    * Season of Discovery runs on the Era client and uses its ReferenceDB:  
      its own recipes are in SeasonOfDiscoveryReagentsDB, which base.lua  
      only adds in that season. Add tests/reagents-season.lua for this.  
    * Remove ClassicCost from the Standard and Season of Discovery DBs,  
      since the ReagentsDB has the same reagents.  
    * Keep the costs of the seven Mists discovery headers and of Titanium  
      Powder (prospecting) as Classic-only costs: no recipe has those.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add a ReagentsDB.  
    * Add ForeverReagents.py, which builds the ReagentsDB of Forever from  
      the client's SpellReagents and SpellEffect tables on wago.tools, for  
      the recipes which are sourced in the compiled Forever DB.  
    * Reagents now show what they craft, e.g. Sandworm Meat (20424) for  
      Smoked Desert Dumplings (20452), and Total Reagents works in popouts.  
    * Remove ClassicCost from the Forever smelting items: the ReagentsDB  
      has the same reagents.  
    Assisted-by: claude-opus-5-5.  
- [Tools] Read CSV records with CsvHelper (#2872).  
    - Replace CsvRecordReader with CsvHelper 34.1.0 in Parser and CSVCleaner.  
    - Parse quoted translations with escaped quotes and line breaks as one record.  
    - Validate Wago IDs and column counts before filtering.  
    - Preserve padding around quoted report fields for regex filters and output.  
    - Reject malformed quotes and duplicate BOMs without rewriting the input.  
    - Rebuild both x64 tools and ship shared DLLs and normalized XML documentation.  
    - Test report handling and verify shared binaries and XML in CI.  
    Assisted-by: gpt-6.3-astra.  
- [UI] Remember if Shortcuts is collapsed.  
    * The Shortcuts header of the main list opens as it was at the last  
      logout or reload, for all characters of the account.  
    * It still starts expanded; only a collapsed header is saved.  
    * Which groups are open inside of it is not saved.  
    * Extend tests/shortcuts.lua to cover saving and loading the state.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Fix Tier 0.5 quest item sources.  
    * Three Kings of Flame (8961): Forever asks for the Ash of Asharell  
      (279415) from Executor Asharell (270451) in the Burning Steppes, not  
      the Cinder of Cynders; fix the objective and the quest's maps.  
    * List the droppers of Soul Ashes of the Banished, Ogre Warbeads,  
      Jeering Spectre's Essence, Incendicite of Incendius, Ember of  
      Emberseer and the Top Piece of Lord Valthalak's Amulet.  
    * Source Incendicite of Incendius (21987) on Lord Incendius.  
    * Add missing droppers of Ogre Warbeads and Jeering Spectre's Essence  
      in Blackrock Spire and Dire Maul.  
    Source: https://www.wowhead.com/forever/quest=8961  
    Source: https://www.wowhead.com/forever/npc=270451  
    Source: https://www.wowhead.com/forever/item=22229  
    Source: https://www.wowhead.com/forever/item=21982  
    Source: https://www.wowhead.com/forever/item=22224  
    Source: https://www.wowhead.com/forever/item=21987  
    Source: https://www.wowhead.com/forever/item=21988  
    Source: https://www.wowhead.com/forever/item=22047  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add An Earnest Proposition droppers.  
    * Silithus Venom Sample (22381): list its five creatures on the  
      Paladin's Horde quest (97411), like the other classes, and add the  
      quest's maps.  
    * Winterspring Blood Sample (21928): list its eleven creatures on the  
      Alliance quests of all nine classes.  
    Source: https://www.wowhead.com/forever/item=22381  
    Source: https://www.wowhead.com/forever/item=21928  
    Assisted-by: claude-opus-5-5.  
- [Forever] Hide the Silithus Wind Stones.  
    * Mark the Lesser Wind Stone (180456), Wind Stone (180461) and Greater  
      Wind Stone (180466) as CREATED\_1\_60\_1, so ATT hides the summons, the  
      Templars, Dukes and High Council bosses, and their loot until the  
      Abyssal Council is live.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Hide the Abyssal Council quests.  
    * Mark the 14 Abyssal Council quests in Silithus (Bor Wildmane, Aurel  
      Goldleaf and Huum Wildmane) as CREATED\_1\_60\_1, so ATT hides them  
      until they are live: 8331-8333, 8341-8343, 8348, 8349, 8351, 8352  
      and 8361-8364.  
    * Bor Wildmane doesn't offer Abyssal Contacts (8361) in game yet.  
    Assisted-by: claude-opus-5-5.  
- [Debug] Count copies and inherited fields.  
    - /att memory lists the Things of each root and how many of them are  
      copies made for a list (they have a 'sourceParent').  
    - A section lists the fields which hold what the same field of the  
      Thing's parent holds, and what reading each from the parent would  
      save; fields worked out while playing are left out.  
    Assisted-by: claude-fable-5-2.  
- [Debug] Measure sizes for /att memory.  
    - Each report first makes tables of known shapes, reads how much the  
      heap grew, and uses the measured sizes of a table, an array slot, a  
      hash slot and a string. Both clients measure 72 / 24 / 56 bytes.  
    - A table whose keys are ids with gaps is sized the way Lua lays it  
      out, and the room appended lists may have is shown as a bound.  
    - Every cache made with app.CreateCache is a root, and a section  
      lists each one with its ids and most common fields.  
    Assisted-by: claude-fable-5-2.  
- [Fix] Only list the Objectives a cost is for.  
    - A Quest listed for the cost of its Objective keeps only the  
      Objectives which need that item or currency; its other Objectives  
      are left out. What else the Quest holds (its rewards) stays.  
    Assisted-by: claude-fable-5-2.  
- [Fix] List the Quest for an Objective's cost.  
    - What an item or currency is a cost for lists the Quest in place of  
      its Objective (once per Quest), in tooltips and wherever purchases  
      are filled. The Objective alone only showed "0/60 Runecloth".  
    Assisted-by: claude-fable-5-2.  
- [Perf] Stop refreshes making cache lists.  
    - The cost update goes through the ids of itemIDAsCost,  
      itemIDAsAttunement, currencyIDAsCost and spellIDAsCost, and each  
      update looks up what refers to its id, a lone Thing included.  
    - The toy, battle pet, azerite essence, first craft, artifact,  
      conduit, runeforge power, warband scene, garrison building and  
      follower refreshes, and the recipe teach-spell lookup, read the ids  
      of their field instead of its whole table.  
    - New app.GetCachedFieldIDList(field).  
    Assisted-by: claude-fable-5-2.  
- [Perf] Keep lone Things in the caches without a list.  
    - A Thing which is alone under its id in a search cache is kept  
      without a list; it gets one the first time that id is asked for.  
    - Asking for the whole table of a field gives every id of it a list,  
      and that field keeps lists from then on.  
    - New app.HasCachedField, HasCachedFieldIDs, CachedFieldIDs and  
      GetRawFieldThings read a field without making lists; the header,  
      search, dynamic category, transmog, achievement, warband cache,  
      tradeskill and spell refresh readers use them.  
    - Replaces the lists shared between the itemID and modItemID caches.  
    - Search caches: 10.93 MB to 7.67 MB on Forever, 134.54 MB to  
      94.79 MB on Retail.  
    - /att memory counts the Things kept without a list.  
    Assisted-by: claude-fable-5-2.  
- [Debug] Clarify shared lists in /att memory.  
    - Each search cache row now says how many of its single lists it  
      counted itself, since a list shared with an earlier row is only  
      counted there.  
    Assisted-by: claude-fable-5-2.  
- [Debug] Estimate the net of a b = 1 default.  
    - /att memory now shows, for Things with a sourceID, what losing the  
      field saves where b is 1 and what adding one costs where there is  
      no b, and the net of the two.  
    Assisted-by: claude-fable-5-2.  
- [Debug] Record search cache reads for /att memory.  
    - /att memory reads reloads the UI and records which search cache  
      lists are asked for by id, and how often a field's whole table is.  
    - The report then shows how many lists with one Thing were never  
      asked for, per field and in total.  
    - The cache accessors check one local while nothing is recording.  
    Assisted-by: claude-fable-5-2.  
- [DB} Use proper name for HQT  
- [Perf] Share variant item lists between caches.  
    - An Item with a modID or bonusID is listed under its modItemID in the  
      itemID and modItemID search caches: both now use one list for it.  
    - /att memory counts a list or table which two fields share once, and  
      shows how many lists are shared.  
    Assisted-by: claude-fable-5-2.  
- [DB] Add a spot for A Musical Gift.  
    - A Musical Gift (99601), Feast of Winter Veil: another coordinate in  
      Founder's Point, from a Contributor Report  
    Assisted-by: claude-opus-5-5.  
- [Contrib] Mark Rok Orhan as a mobile NPC.  
    - Rok Orhan (7777) in Feralas moves around, so contributor reports no  
      longer check the player's distance to the coordinate for this giver  
    Assisted-by: claude-opus-5-5.  
- [Perf] Share plain item lists between caches.  
    - An Item which is the only Thing with its itemID, and whose modItemID  
      is that itemID, now has one list for both the itemID and modItemID  
      search caches instead of a copy in each.  
    - Anything else added under that itemID gives the modItemID cache its  
      own list first, so readers see the same lists as before.  
    Assisted-by: claude-fable-5-2.  
- [Debug] List the search caches in /att memory.  
    - A section per cache and field: how many ids, how many lists are  
      empty or hold one Thing, and an estimate of the memory.  
    Assisted-by: claude-fable-5-2.  
- [Perf] Trim default fields; add /att memory.  
    - costTotal and upgradeTotal are only kept on a group while above 0.  
    - nmc and nmr are only cached on a Thing when true.  
    - modItemID is only cached when it differs from the itemID.  
    - progress and total are only kept above 0, for Classes which read a  
      missing one as 0.  
    - On Forever, ATT's memory went from 86.93 MB to 77.26 MB.  
    - /att memory (lib/Memory.lua) estimates where the memory sits: by  
      window and search cache, Things by type, fields and copies.  
    Assisted-by: claude-fable-5-2.  
- [UI] Let All Instances hide expansions.  
    - Ctrl + Alt + Right Click on an instance in All Instances hides every  
      instance of its expansion; on the top row it shows them all again  
    - The top row's tooltip lists the hidden expansions; the choice is saved  
      with the window's settings  
    - New strings ALL\_INSTANCES\_HIDE\_HELP, \_SHOW\_HELP and \_HIDDEN (en)  
    Assisted-by: claude-opus-5-5.  
- [DB] Silence 4 quests contrib reports  
- [Settings] Use new keys for the debug spawn types.  
    - Where spawn GUIDs are obfuscated, Alive, Spawned and Layer are stored  
      as DebugAlive, DebugSpawned and DebugLayer, so a toggle saved before  
      they became Debug-only can't turn them on with no checkbox to undo it  
    - The information settings test checks that an old toggle stays inert  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Forever Wild King loot from a report.  
    - The Wild King: King's Covenant (278495)  
    - Corrupted Chestguard of the Sentinel (279025) and Darkened Apotheosis  
      Signet (280213) seen dropping: drop their CREATED timelines  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Forever Hyjal Summit loot from a report.  
    - Council of Thorns: Sacred Glade Talwar (278447)  
    - Nythus the Dreambound (Dreambound Cache 673725): Chaps of Faded  
      Reverie (278408), Bark of the Scale (278476)  
    - Froststride Sabatons (278316) seen dropping from Elder Minderel:  
      drop the CREATED timeline  
    Assisted-by: claude-opus-5-5.  
- [DB] Move more Forever quest costs to objectives.  
    - 718 Forever quests: item costs listed as objectives on Wowhead Forever  
      become objective() entries with the cost, like the first batch.  
    - Covers zones, dungeons and raids, PvP, holidays, professions and the  
      Craftsman's Writs; gold costs stay on the quest.  
    - Rebuilt the Forever compiled DB.  
    Assisted-by: claude-fable-5-2.  
- [Tools] Rebuild Parser.exe with the coord-shift fix.  
    - The Parser.exe from the Wago CSV PRs was built without 3e038afb15, so  
      objective providers lost \_nocoordshift and The Ringing Deeps logged  
      "Non-Timelined data being coord-shifted" warnings  
    - Rebuilt from master; a retail test parse has no such warnings  
    Assisted-by: claude-opus-5-5.  
- ,  
- Fix a few minor errors  
- PTR/Eclipse: Re-parse  
- [DB] Drop the root bubbleDown in Legion PvP S5-S7.  
    - Fierce, Dominant and Demonic seasons now carry their timeline on the  
      season header like S1-S4 (#2757) instead of a root bubbleDownSelf.  
    - Their class gear, rings, necks and trinkets are now removed on each  
      item, not only on the header, matching S4; the Ensembles stay  
      available from 8.0.1.  
    Assisted-by: claude-opus-5-5.  
- Revert "Squashed commit of the following:"  
- PTR/Eclipse: Parse  
- PTR/Eclipse: Update Wago  
- Squashed commit of the following:  
    commit 806f19b070de883d566526cff40467a061e4db27  
    Author: Exodius <Exodius@users.noreply.github.com>  
    Date:   Sun Dec 20 20:43:38 2026 +0100  
        I hate uneven braces  
    commit 4907759bd3a85a2225f298aa90a3c512cb565369  
    Author: Crieve <dylanfortune@live.com>  
    Date:   Sun Dec 20 13:39:16 2026 -0600  
        [PTR] Add unsourced 12.2.0 items and achievements.  
        - Unsorted: 2775 items in the 12.2.0.71569 PTR client but not in live  
          12.1.7.71586 that aren't sourced anywhere in the Standard DB, under  
          expansion(EXPANSION.MID, patch(2,0)). 668 are still encrypted and  
          have no name yet.  
        - 99 - Midnight/MissingAchievements.txt: 443 achievements from the  
          12.2.0 client that aren't sourced (249 new in 12.2.0); statistics are  
          left out.  
        Assisted-by: claude-opus-5-5.  
- [Forever] Add two Wild King drops in Hyjal Summit.  
    - Cloak of Wild Majesty (280205) and Ritualforged Breastplate (280210)  
      drop from The Wild King, seen in a player's loot screenshot.  
    - The same kill dropped Corrupted Chestguard of the Harbinger (279026),  
      so it is no longer hidden as unconfirmed.  
    Assisted-by: claude-opus-5-5.  
- [Feature] Put quest costs on their objectives.  
    - Item costs of a quest which are an objective of that quest are now  
      the cost of that objective: 587 Standard, 224 Forever and 237 Season  
      of Discovery quests, matched against Wowhead's objective lists  
    - A Quick Craft 95821 follows the objective order seen in game  
    - Gold, currency and items which are no objective stay on the quest  
    - New General > Content setting Show Pre-collectible Objectives, on by  
      default: an objective with a cost and no providers is listed in its  
      quest while the quest is not completed, also outside of the quest log  
      and in quest popouts (not in Retail)  
    - Its cost stays needed until the quest is turned in  
    - The Cost section of a quest popout includes objective costs  
    - Objectives which had a provider and a cost: quest items used to  
      complete them (Muisek Vessels, Zorbin's Ultra-Shrinker, keys, phials)  
      are now providers; trade goods stay a cost (2 Thorium Bar of 5802)  
    - Retail folds objectives into the quest: moved costs only change the  
      order of some cost entries there  
    - The Innocent Essence 96305 had both g and groups, which could drop  
      Spirit of Tok'jara 273838; the mount is now inside groups  
    - Compiled Forever and Season of Discovery included  
    Assisted-by: claude-fable-5-2.  
- Talebound: Update itemIDs for Decor  
- [Feature] Merge quest objectives into master.  
    - Merges claude/siren-isle-objectives: quests in the Standard DB list  
      their objectives with objective(), with the creatures, objects and  
      items needed for each one.  
    - Item-only objectives got drop and object sources from Wowhead where  
      10 or fewer creatures or 1-6 objects give the item.  
    - No conflicts.  
    Assisted-by: claude-opus-5-5.  
- [Merge] Merge master into the objectives branch.  
    * Brings in the Warband Cache, Shortcuts list, Buy All fix, regional  
      names for Forever and the rebuilt locales.  
    * No conflicts.  
    Assisted-by: claude-opus-5-5.  
- [Feature] Merge the Warband Cache into master.  
    - Merges claude/warband-cache: a "Warband (game only)" entry that keeps  
      quests the game reports as done on the account but on no known  
      character.  
    - Account Management conflict with the regional names rewrite (#2832):  
      kept the new UpdateOnlineAccounts loop and skip the Warband Cache  
      entry in its Battle.net lookup.  
    Assisted-by: claude-opus-5-5.  
- [Fix] Buy All only buys what the list shows.  
    - Buy All queued items whose vendor price wasn't loaded yet, though the  
      Appearances list hides them until it loads, and skipped the list's  
      filters for them, so it bought items that weren't listed.  
    - It now loads those prices first (up to 10 seconds), then queues only  
      rows within the price limits that pass the list's filters.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add object sources to new item objectives.  
    - Objectives added since the Dec 16 pass whose item comes from 1-6  
      objects, per the item's Wowhead "Contained in" list, now list the  
      item and the objects as providers: 376 objectives in 78 files.  
    - 269 of them get the objects' coords on the quest's own maps; 20 are  
      in instances (no coords) and 87 have no spawn on the quest's maps.  
    - Creatures that also drop the item (10 or fewer) are added as cr/crs  
      (22 objectives).  
    - Objectives whose object already has its own entry in the same file  
      keep only the item (6).  
    - ObjectDB gets the 12 new objects. The Heavy, Pilfered and Bountiful  
      Heavy Trunks (5) take their names from the item's object list and  
      have no model, since Wowhead shows no single display for them.  
    Assisted-by: claude-opus-5-5.  
- [Merge] Merge master into the objectives branch.  
    - ObjectDB\_420000\_429999: keep master's Book (423901) and the branch's  
      Missing Key (423909), in ID order.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add drop sources to new item objectives.  
    - Objectives added since the Dec 16 pass that only named their item  
      now list the creatures that drop it, per the item's Wowhead  
      "Dropped by" list, when 10 or fewer do: 161 objectives in 57 files  
      (60 cr, 101 crs).  
    - Items already listed under their boss in the same instance file do  
      not repeat the boss (32 objectives in Blackrock Depths, Blackrock  
      Spire, Dire Maul, Gnomeregan, Razorfen Kraul, Scholomance, The  
      Temple of Atal'hakkar, Uldaman, Wailing Caverns, Shattered Halls).  
    Assisted-by: claude-opus-5-5.  
- [DB] Restore Sealed Vial of Poison turn-in NPC.  
    - Sealed Vial of Poison (13845) keeps qs = 46004 and lists Alchemist  
      Cinesra (29535) as provider with her coord, since she is where the  
      vial is turned in.  
    Assisted-by: claude-opus-5-5.  
- [DB] Remove duplicate objective providers.  
    - Drop repeated identical provider entries from 16 blocks in 9 files  
      (Emerald Nightmare, Isle of Thunder, Talador, Broken Isles,  
      Krokuun, Stormheim, Val'sharah, Undermine, The Anglers).  
    - Call of Water (1535): the objective uses Filled Brown Waterskin  
      (7769), with Empty Brown Waterskin (7766) as the second provider,  
      in The Barrens and Northern Barrens.  
    - Sealed Vial of Poison (13845) starts from the Sealed Vial of  
      Poison item (46004); Alchemist Cinesra only ends it.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Dragonflight and later quest objectives.  
    - Add 605 objectives from Wowhead quest data to the Dragonflight,  
      The War Within and Midnight features (287 / 62 / 127), their  
      dungeons and raids, TWW and Midnight Delves, and WoD raids,  
      plus 12 provided-item (qi) lines.  
    - Lorewalking, The Price and Dark Waters keep their coords in the  
      zones those quests visit (Icecrown, Ardenweald, Moonglade, ...).  
    - Add ObjectDB entries for the 31 new objects, including Bloodsworn  
      Cage, Diagnostic Console and Mislaid Treasure.  
    Assisted-by: claude-opus-5-5.  
- Merge remote-tracking branch 'origin/master' into claude/siren-isle-objectives  
- [DB] Add Shadowlands quest objectives.  
    - Add 2,425 objectives from Wowhead quest data to the Shadowlands  
      zones (Bastion, Maldraxxus, Ardenweald, Revendreth, The Maw,  
      Korthia, Zereth Mortis, Oribos), the Shadowlands features  
      (covenants, sanctum upgrades, Torghast, Return to Lordaeron) and  
      Shadowlands dungeons and raids, plus 105 provided-item (qi) lines.  
    - Memory and story quests keep their Azeroth coords (Redridge,  
      Western Plaguelands, Nazmir, Vol'dun and others).  
    - RSVP: Cryptkeeper Kassir (60236): no Drustvar coord on the  
      Crypt Door.  
    - Tazavesh: Raiders of the Lost Artifact (63986): no coord on  
      So'leah inside the instance.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Battle for Azeroth quest objectives.  
    - Add 3,939 objectives from Wowhead quest data to the BfA zones  
      (Kul Tiras, Zandalar, Nazjatar, Exile's Reach), BfA features  
      (war campaigns, warfronts, N'Zoth assaults, Island Expeditions) and  
      BfA dungeons and raids, plus 158 provided-item (qi) lines.  
    - World Quest objectives keep only coords in their own zone; Wowhead  
      also lists the other faction's spawns of shared objects and NPCs.  
    - Siege of Boralus: What's Yours is Mine (52775) has no outdoor coord.  
    - Deepcoil Cleansing (57353): Voidtinged Substance is an objective.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Legion quest objectives.  
    - 2,345 objectives from Wowhead quest pages: Broken Isles zones (1,439),  
      Legion features and class halls (747), Legion dungeons and raids (159).  
    - Old (QI!)/(PQI!) group items become objective providers or qi (83).  
    - Single-item quest objects fold into their objectives.  
    - Hidden credit markers and "Kill Credit" rows are left out.  
    - Coords only on mapped floors; none inside instances.  
    Assisted-by: claude-opus-5-5.  
- [Merge] Merge master into the objectives branch.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add drop and object sources to item objectives.  
    - Objectives that only named their item now list the creatures that  
      drop it (cr/crs) when 10 or fewer do (245 objectives), per the  
      item's Wowhead "Dropped by" list.  
    - Objectives whose item comes from 1-6 objects list the item and the  
      objects as providers, with the objects' coords on the quest's own  
      maps (510 objectives; none in instances or The Ringing Deeps).  
    - ObjectDB gets the 47 new objects (31 with models).  
    - Quest objects that only held their quest's item are removed where  
      the objective already names them, and their hints or coords move  
      onto the objective: Uldaman's Tablet of Will, Conspicuous Urn and  
      Shadowforge Cache, Heart of the Mountain, Scarlet Onslaught Trunk,  
      Sage Liao's Belongings, three Zskera Vaults objects and two Garrison  
      Inn objects. The Stratholme Supply Crate stays a treasure.  
    - Objectives whose object already has its own entry in the same file  
      (Fathom Stone, Stratholme Supply Crate, Primitive Chest, Bag of Wu  
      Kao Supplies, the Abu'gar objects, Relocation Crate) keep only the  
      item, and objectives for items already listed under their boss  
      (Blackrock Depths, Dire Maul, Uldaman, Wailing Caverns and others)  
      do not repeat the boss. The Gauntlet of Gordok Might and Book of  
      Incantations now live only on their objectives.  
    - Objectives that listed a creature as qg: The Test of Skulls  
      (Chronalis, Scryer, Somnus) and Ambassador Infernus' Bracer use cr,  
      and Ithania is the provider of her rescue objective.  
    Assisted-by: claude-opus-5-5.  
- [UI] Skip windows without data in the completion check.  
    - CheckOpenWindowsForCompletion indexed window.data on every shown  
      window; one shown before its data exists errored (Window  
      Definitions.lua:2890, attempt to index field 'data')  
    Assisted-by: claude-opus-5-5.  
- [Feature] Don't sort the Warband Cache list.  
    - New skipPopoutSort flag: a popout keeps its content's order instead of  
      the Global sort, which lags on lists of thousands of quests  
    - The Warband Cache list sets it (it's already sorted by questID)  
    Assisted-by: claude-opus-5-5.  
- [Feature] Add a Warband Cache of account-only quests.  
    - Retail only: once per session (and with /att warband), list quests  
      the game reports as completed on the Warband but that no character  
      ATT knows about has completed  
    - Kept as a "Warband (game only)" pseudo-character in ATTCharacterData  
      (key Warband-AccountCache, realm AccountCache), rebuilt on each scan  
    - Count Toward Progress option (off by default): when off, the entry  
      is ignored like any ignored character and never reaches account data  
    - /att warband list shows the cached quests; Scan Now, Show List and  
      Clear buttons on the Features settings page  
    - The entry is never synced to linked accounts or sent to Battle.net  
    Assisted-by: claude-opus-5-5.  
- [Merge] Merge master into the objectives branch.  
    Assisted-by: claude-opus-5-5.  
- [DB] Use qs for item providers that start quests.  
    - Quests whose only provider is an item that starts the quest now  
      use qs (1,211 quests in 236 files), per Wowhead's "This Item Begins  
      a Quest" tooltips (retail, and Classic/TBC/Wrath for older quest  
      versions), e.g. Diabolical Plans (9520, 9535, 26443, 26447).  
    - Item providers that don't start their quest are unchanged.  
    Assisted-by: claude-opus-5-5.  
- [DB] Use qs for more quest starter items.  
    - Items whose Wowhead tooltip says "This Item Begins a Quest" for the  
      quest they're on are qs, not qi (19 entries), e.g. Reply-Code Alpha  
      (46052) for All Is Well That Ends Well (13631), the Lorewalkers  
      scrolls and the Darkmoon Faire artifact quests.  
    Assisted-by: claude-opus-5-5.  
- [DB] Use qi and qs for items in quest providers.  
    - Items in quest-level providers that Wowhead lists as provided for  
      the quest are now qi (206 items in 65 files).  
    - Items that start their own quest (client StartQuestID, or tagged  
      QS) are now qs (58), e.g. the Dire Maul class books.  
    - Items Wowhead lists as objectives or not at all stay providers;  
      a single remaining provider uses provider.  
    Assisted-by: claude-opus-5-5.  
- [DB] Move provided quest items out of providers.  
    - Captain Sanders' Hidden Treasure (138-140, 26354-26356), A Pilot's  
      Revenge (417, 26855), Report to Thomas (71) and Theocritus'  
      Retrieval (178): the provided item is a qi, not a provider.  
    - Captain Sanders' Hidden Treasure (136, 26353) and Theocritus'  
      Retrieval use qs for their quest starter items.  
    - Good Luck Charm (5050) and Yagyin's Digest (Badlands) keep one qi  
      instead of one per faction.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to the last Eastern Kingdoms zones.  
    - Western Plaguelands (Dalson keys), Westfall (Old MacDonald pet  
      battle) and Wetlands quests get objectives and provided quest items.  
      This completes the Classic zone pass.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Stranglethorn to Tirisfal.  
    - Stranglethorn Vale, Swamp of Sorrows, The Cape of Stranglethorn,  
      The Hinterlands and Tirisfal Glades quests get objectives and  
      provided quest items.  
    - Avast Ye, Admiral! (4621) target coords use the Stranglethorn Vale  
      map before Cata.  
    Assisted-by: claude-opus-5-5.  
- [Merge] Merge master into the objectives branch.  
    - Abandoned Investigations (8891), Hints of the Past (9162) and Return  
      to Thunder Bluff (1067) got the same qi from both sides; keep one.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to five more Eastern Kingdoms zones.  
    - Loch Modan, Northern Stranglethorn, Redridge Mountains, Searing  
      Gorge and Silverpine Forest quests get objectives and provided  
      quest items.  
    - Pyrewood torch target credits are left out.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Hillsbrad and Quel'Thalas.  
    - Hillsbrad Foothills: Rite of Cunning objective and provided items  
      (Lydon's Toxin, The Battle for Hillsbrad); the Ghouls Hate My Grains  
      wave credits are left out.  
    - Eversong Woods and Ghostlands: Magister Duskwither's Journal and  
      Dar'Khan's Journal become provided quest items.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Elwynn Forest quests.  
    - Julia Stevens's pet battle and Guard Roberts (Heal Guard Roberts)  
      get their objective targets.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to four Eastern Kingdoms zones.  
    - Deadwind Pass, Dun Morogh, Duskwood and Eastern Plaguelands: pet  
      tamer battle objectives and provided quest items (class quest runes  
      and memorandums, Morbent's Bane, Joseph's Key, Waterlogged Tome).  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to five Eastern Kingdoms zones.  
    - Alterac Mountains, Badlands and Burning Steppes quests get  
      objectives and provided quest items; Arathi Highlands and Blasted  
      Lands had nothing new to add.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Stormwind and Undercity.  
    - Stormwind City and Undercity quests get objectives and provided  
      quest items from Wowhead quest data.  
    - Hidden credit NPCs (Speak With Mathias Shaw, JC stardust credit) are  
      left out; an empty groups block is removed.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Ironforge heirloom quests.  
    - Krom Stoutarm's heirloom upgrade quests list their Misprinted Draenic  
      Coin objectives. Silvermoon City had nothing new to add.  
    Assisted-by: claude-opus-5-5.  
- [DB] Fix the Goblin Show Your Work cost.  
    - Show Your Work (3639) costs 20 Big Iron Bombs, 20 Solid Dynamite and  
      5 Explosive Sheep (per Wowhead Classic); the Gnome turn-in items were  
      copied by mistake. The objectives that repeated the cost are gone.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to the last Kalimdor zones.  
    - Tanaris, Thousand Needles, Timbermaw Hold, Un'Goro Crater and  
      Winterspring quests get objectives and provided quest items.  
    - Deadwood of the North: the Den Watcher objective lists only the  
      Den Watcher; the Avenger and Shaman keep their own objectives.  
    Assisted-by: claude-opus-5-5.  
- [DB] Restore NPC objectives in Kalimdor quests.  
    - Objectives for named NPCs that were skipped for missing names are  
      back: pet tamer fights, "Speak with" steps, kill lists, the Azshara  
      questioning, Heart of Azeroth steps and more (67 quests).  
    - Hidden credit NPCs (trough and tent markers, kill credits, NPCs named  
      after the objective) stay out.  
    - Stonetalon Mountains and Teldrassil get their objectives.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to the Barrens and Silithus.  
    - Northern Barrens, Southern Barrens, The Barrens and Silithus (The  
      Wound) quests get objectives and provided quest items.  
    - Heart of Azeroth scenario objectives name their creatures; the  
      Chamber of Heart entry credit is left out.  
    - Object provider comments across the branch use the object's name  
      instead of the objective text.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to four more Kalimdor zones.  
    - Dustwallow Marsh, Felwood, Feralas and Mulgore quests get objectives  
      and provided quest items from Wowhead quest data.  
    - Old (QI!) group items and costs become qi where the quest hands  
      the item out.  
    - Salve via Disenchanting keeps its Lesser Nether Essence cost (per  
      Wowhead Classic); no retail-era objective added.  
    Assisted-by: claude-opus-5-5.  
- [DB] Drop QI items repeated by qi.  
    - Remove i() (QI!) entries for items the same quest lists as qi:  
      SI:7 Emblem (52581), Diabolical Plans (23780), Surveyor's Beacon  
      (48665), Fireliminator X-21 (49132), Luther's Journal (34719),  
      Blight Specimen (37027), Lysander's Strain (33619), Dragonskin Map  
      (33411).  
    Assisted-by: claude-opus-5-5.  
- [DB] Drop old cost fields replaced by qi.  
    - Remove costs for provided quest items that the quest now lists as qi  
      (The Exodar, Azuremyst Isle, Bloodmyst Isle, Blade's Edge Mountains).  
    - The Master's Glaive (944): Phial of Scrying stays only on the objective.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to five Kalimdor zones.  
    - Azuremyst Isle, Bloodmyst Isle, Darkshore, Desolace and Durotar quests  
      get objectives and provided quest items from Wowhead quest data.  
    - To the Hilt! (14357/14219): Satyr Saber from the Desolace Weapon Racks.  
    - Ju-Ju Heaps (1884): new ObjectDB entry for the Ju-Ju Heap (102986).  
    - Lazy Peons: Foreman's Blackjack (16114) comment fixed.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add object sources to quest objectives.  
    - Objectives whose item is looted from an object listed under the same  
      quest now name that object as a provider, with its coords:  
      26227, 36223, 76027, 85079, 85080, 85084, 88938, 98388, 37149, 37245.  
    - Restore object coords capped at 8 when Honest as Bone (92605) and  
      Heirlooming Danger (91800) got objectives.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Azshara quests.  
    - Add objectives from Wowhead to Azshara quests that had none, and  
      provided quest items (qi) where Wowhead lists them.  
    - Move the Armed Azsharite Core of A Hello to Arms (24458) into its  
      objective.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Kalimdor capitals and Ashenvale.  
    - Add objectives from Wowhead to quests in Orgrimmar, Thunder Bluff  
      and Ashenvale that had none.  
    - Add provided quest items (qi) in Darnassus, The Exodar, Thunder  
      Bluff and Ashenvale.  
    - An Unexpected Gift (6342) provides Sister Aquinne's Note 16263,  
      not 16262.  
    Assisted-by: claude-opus-5-5.  
- [DB] Drop objectives repeating a quest cost.  
    The quest's cost already lists these items, and each item has its own  
    source (zone or world drops, vendor, dungeon, fishing, or the quest).  
    - Dun Morogh: Beer Basted Boar Ribs 384 (Crag Boar Rib, Rhapsody Malt),  
      Stocking Jetsteam 317 (Chunk of Boar Meat).  
    - Nagrand: The Ultimate Bloodsport 9852 (Heart of Tusker).  
    - Ohn'ahran Plains: A Whispering Breeze 72512, To Tame A Thunderspine  
      71196, 71198, 71199.  
    - The Azure Span: Fishing: Aileron Seamoth 66212.  
    Assisted-by: claude-opus-5-5.  
- [DB] Fix the Horde Oshu'gun Crystal Powder cost.  
    - Oshu'gun Crystal Powder (H) 10074/10075 cost the Horde sample 26042  
      instead of the Alliance sample 26043.  
    - Drop their objectives: the cost already covers the powder.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Outland quest objectives.  
    - 55 objectives: Netherstorm 18, Blade's Edge 16, Nagrand 13,  
      Terokkar 6, Zangarmarsh 2.  
    - 36 provided items become qi, including 3 Netherwing quests.  
    - More Spore Sacs lists the Mature Spore Sac object like its first quest.  
    - Most Outland quests already had objectives; Hellfire Peninsula and  
      Shadowmoon Valley needed none.  
    Assisted-by: claude-opus-5-5.  
- [DB] Drop "Suggested players" objective rows.  
    - The Ironwall Rampart (A/H): remove the objective that only held  
      Wowhead's group-size note.  
    - Infrastructure Improvements and Setting the Signal: the object  
      objectives keep their beacon, now labeled by the object's name.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Shattrath City quest objectives.  
    - Clearing the Air (44863): the three Cardinal Cores are objectives,  
      dropped by Kal'okkar, Ohme and the Scalewing Queen.  
    - Losing Gracefully (10169): Vial of Sedative Serum is a provided item.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Icecrown and Wintergrasp objectives.  
    - Icecrown: 195 quest objectives, Wintergrasp: 15, with kill targets,  
      item droppers, provided tool items and objects from Wowhead.  
    - Object providers use their ObjectDB names in comments (Orb Stands,  
      Metal Stake, Vrykul Banner, Embalming Fluid, Blood Orb).  
    - Argent Tournament, Crystalsong Forest and the Death Knight start  
      already had objectives for every quest that has any.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Zul'Drak, Sholazar and Storm Peaks objectives.  
    - Add 331 objectives from Wowhead quest data to quests that had none:  
      Zul'Drak 127, Sholazar Basin 88, The Storm Peaks 116.  
    - Provided quest items become qi on their quests.  
    - Some Make Lemonade, Some Make Liquor (12634): the fruit objects  
      (Orange, Banana Bunch, Papaya) stay as providers next to the  
      Sturdy Vine.  
    - Hidden markers (Lightning Forges, Great Hunter's Challenge Counter,  
      Gooey Ghoul Drool) are left out.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Dragonblight and Grizzly Hills objectives.  
    - Add 110 objectives from Wowhead quest data to quests that had none:  
      Dragonblight 58, Grizzly Hills 52.  
    - Provided quest items become qi on their quests.  
    - Hidden location markers (North/South/East Building, the North/East/  
      South Stones, the Wintergarde mine shafts) are left out.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Dalaran, Howling Fjord and Borean objectives.  
    - Add 149 objectives from Wowhead quest data to Northrend quests that  
      had none: Dalaran 2, Howling Fjord 72, Borean Tundra 75.  
    - Provided quest items become qi on their quests.  
    - Hidden location markers (sinkholes, platforms, cauldrons, Kvaldir  
      vessels, Dragonflayer installations, Plaguehound counter) are left  
      out of objective providers.  
    - A Lesson in Fear (11282) skips the Ulf objective, which Wowhead  
      links to the unrelated Frostbrood Guardian.  
    Assisted-by: claude-opus-5-5.  
- [Merge] Merge master into the objectives branch.  
    - Brings in 40 master commits (Forever data, Parser and tool updates,  
      settings strings, EditorConfig rules). No conflicts; no file is  
      changed on both sides outside the compiled db.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Cataclysm feature quest objectives.  
    - Molten Front: objectives on 4 quests; Unlocking the Secrets Within  
      (29302) uses its Smoke-Stained Locket as the objective provider.  
    - Elemental Bonds: Aggra and Thrall protection objectives.  
    - Tol Barad: Bombs Away! [A]/[H] supply boat objectives.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Ruins of Gilneas objectives.  
    - Add objectives to Summons to Lord Greymane (78596), Clandestine  
      Movements (78597) and Hounds of War (78185) from Wowhead quest data.  
    - Add the Gilneas Gate (410897) to ObjectDB.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Deepholm objectives.  
    - Add 16 objectives from Wowhead quest data to Deepholm quests that  
      had none (kill, collect, rescue and item-use).  
    - Provided quest items become qi on 3 quests.  
    - The Agitated Tunneler Transform credit NPC is left out.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Twilight Highlands objectives.  
    - Add 41 objectives from Wowhead quest data to Twilight Highlands quests  
      that had none (kill, collect, rescue, speak-to and item-use).  
    - Provided quest items become qi on 10 quests.  
    - Hidden credit NPCs (Shrine 1-3 Cleansed) are left out.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Hyjal, Uldum and Vashj'ir objectives.  
    * Mount Hyjal 7, Uldum 21, Vashj'ir 52 objectives from Wowhead  
    * Provided quest items added as qi (19 across the three zones)  
    * Uldum's Schnottz Guests and Hyjal's Guardian Flag Tracker credit  
      NPCs left out  
    Assisted-by: claude-opus-5-5.  
- [DB] Make provided quest items qi, not objectives.  
    * Items the quest giver hands over (Wowhead "(Provided)" objective  
      rows) are now qi on their quests instead of objective() blocks  
    * Later objectives on the same quest are renumbered, since provided  
      items don't count toward objective numbering  
    * Items that already start their quest are not repeated as qi  
    * Covers 108 objectives across MoP, WoD, Dragon Isles, Khaz Algar and  
      Quel'Thalas zones and the MoP/WoD expansion features  
    * Gorgrond's Doomshot objective stays: its items come from an object  
    Assisted-by: claude-opus-5-5.  
- [DB] Restore the Mantid Assault quest objectives.  
    * The Mantid Assault chain moved from Dread Wastes to the N'Zoth  
      Vale of Eternal Blossoms file without four quests' objectives  
    * Restore them on Crippling the Hive (56577), Heart of the Swarm  
      (56645), Old Faces, New Problems (56616) and Rotten at the Roots  
      (56578)  
    * Drop the loose Corrupted Amber Chunk next to the Amber Secrets  
      (56580) objective  
    Assisted-by: claude-opus-5-5.  
- [Merge] Merge master into the objectives branch.  
- [DB] Add MoP expansion feature objectives.  
    * Krasarang Wilds Campaign: 169 quest objectives from Wowhead.  
    * The Anglers: 20, replacing loose quest items.  
    * Legendary, Warlock, Order of the Cloud Serpent, Scenario, The  
      Lorewalkers, The Tillers, The Golden Lotus and the Battlefield:  
      Barrens chain: objectives for the quests that had none.  
    * A Little Field Work (32808) gets none; its only credit is hidden.  
    Assisted-by: claude-opus-5-5.  
- [DB] Drop the Noodle Time credit objectives.  
    * Noodle Time (33146) and Noodle Time: Bonus (33358) pointed at hidden  
      credit NPCs 73417 and 74052.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add the remaining Pandaria zone objectives.  
    * Kun-Lai Summit: 158 quest objectives from Wowhead.  
    * Timeless Isle: 20, including the Vision of Time and Epoch Stone  
      quests.  
    * Krasarang Wilds, The Jade Forest, The Wandering Isle, Townlong  
      Steppes, Vale of Eternal Blossoms and Valley of the Four Winds:  
      objectives for the quests that had none.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Dread Wastes and Isle of Thunder objectives.  
    * Isle of Thunder: 48 quest objectives from Wowhead, replacing loose  
      quest items and the Loa-Infused Blade and Stormy Chest object lists.  
    * Dread Wastes: pet tamer and provided-item objectives for 4 quests.  
    * The Shrines and Isle of Giants needed no changes.  
    Assisted-by: claude-opus-5-5.  
- [Merge] Merge master into the objectives branch.  
    * Kept both sides' new ObjectDB entries in the 440000, 560000, 640000  
      and 650000 ranges, in ID order.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add the On the Mend objective.  
    - On the Mend (35026): Quenching Waters objective from the Turbulent  
      and Rippling Steamfury instead of a loose quest item  
    Assisted-by: claude-opus-5-5.  
- [DB] Add remaining WoD feature quest objectives.  
    - Legendary ring chain, The Iron Invasion and Garrison Invasions  
    - Stables, Tailoring Emporium, The Forge, The Tannery, Trading Post  
      and War Mill/Bunker building quests  
    - Internal credit NPCs are left out of the objectives  
    Assisted-by: claude-opus-5-5.  
- [DB] Drop internal credit NPCs from WoD objectives.  
    - Remove objectives that only pointed at hidden [INTERNAL ONLY] credit  
      NPCs in Frostfire Ridge, Shadowmoon Valley and the Garrison quests  
    Assisted-by: claude-opus-5-5.  
- [DB] Add WoD Garrison building quest objectives.  
    - Battle Pet, Alchemy Lab, Barracks, Enchanter's Study, Engineering  
      Works, Fishing Shack, Gem Boutique, Inn, Lumber Mill, Salvage Yard,  
      Scribe's Quarters and Shipyard quests get objectives from Wowhead  
    - Loose (QI!) items fold into the matching objective providers  
    Assisted-by: claude-opus-5-5.  
- [DB] Add WoD Garrison quest objectives.  
    - Draenor Garrison quests: 297 objectives from Wowhead quest data  
    - Loose (QI!) items fold into the matching objective providers  
    - Ship Salvage: drop the stale (QI!) tag on its provider comment  
    Assisted-by: claude-opus-5-5.  
- [DB] Fold leftover object blocks into objectives.  
    - Chapter I: Plant Food (A/H), The Right Parts for the Job and The  
      Blood of K'aresh: the object's coords and loot move onto the  
      objective, and the duplicate o() block is removed  
    - What We Need, Words of the Raven Mother and They've Got The  
      Goods!: drop newer NPCs that share an ID with the quest's object  
      (230880, 230881, 231065, 230148), plus Spawning Clutch (231811)  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to the Dark Portal intro quests.  
    - 20 objectives from Wowhead quest data on the Assault on the Dark  
      Portal quests, with coords on the instanced Tanaan Jungle map  
    - Iron Horde weapon racks and loose QI items move onto their  
      objectives (3 QI tags removed)  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Tanaan Jungle quests.  
    - 144 objectives from Wowhead quest data on the Tanaan Jungle  
      quests  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Nagrand quests.  
    - 167 objectives from Wowhead quest data on the Draenor Nagrand  
      quests  
    - Loose QI items move onto their objectives (8 QI tags removed)  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Spires of Arak quests.  
    - 161 objectives from Wowhead quest data on the Spires of Arak  
      quests  
    - Loose QI items move onto their objectives (3 QI tags removed)  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Talador quests.  
    - 180 objectives from Wowhead quest data on the Talador quests  
    - Loose QI items move onto their objectives (3 QI tags removed)  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Gorgrond quests.  
    - 158 objectives from Wowhead quest data on the Gorgrond quests  
    - Loose QI items move onto their objectives (23 QI tags removed)  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Shadowmoon Valley quests.  
    - 135 objectives from Wowhead quest data on the Draenor Shadowmoon  
      Valley quests  
    - Loose QI items move onto their objectives (6 QI tags removed)  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Frostfire Ridge quests.  
    - 156 objectives from Wowhead quest data on the Frostfire Ridge  
      quests, dailies and pet battle quests  
    - Loose QI items move onto their objectives (4 QI tags removed)  
    - Garrison (Frostwall) coords are left off: Wowhead's garrison map  
      doesn't match the DB's Frostwall map  
    Assisted-by: claude-opus-5-5.  
- [DB] Add ObjectDB entries for Dragon Isles objectives.  
    - Add 32 ObjectDB entries (name and model) for objects used by the  
      new Dragon Isles quest objectives; names and display IDs from  
      Wowhead, models from wago.tools GameObjectDisplayInfo  
    Assisted-by: claude-opus-5-5.  
- [DB] Drop proxy credit NPCs from objectives.  
    - Remove hidden proxy and wave/puzzle credit NPCs from objective  
      providers in Emerald Dream, Thaldraszus, Azure Span and Zaralek  
      Cavern quests (186772, 187395, 195901, 196423, 196567, 199012,  
      204115, 205284, 210498, 210500)  
    - Drop the Phase Diving objective that only pointed at the Puzzle  
      Complete credit NPC (110005)  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Dragon Isles side content.  
    - 487 objectives from Wowhead quest data on the Dragon Isles world  
      quests, Whelp Daycare, Sniffenseeking, the Dracthyr starting  
      quests, Eon Fringe, Zskera Vaults, Winterpelt Furbolg, Zaralek  
      bonus objectives, Harbinger, Time Rifts and other side quests  
    - Loose QI items and o() blocks move onto their objectives  
      (94 QI tags removed)  
    Assisted-by: claude-opus-5-5.  
- [DB] Drop objectives that repeat a quest cost.  
    - Items that can be gathered off the quest stay a cost on the quest;  
      37 objectives that only repeated that cost item are removed  
    - Affects Valdrakken, Emerald Dream, Ohn'ahran Plains, Azure Span,  
      Waking Shores, Wrathion and Sabellian, Hallowfall and Ringing  
      Deeps quests  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Wrathion and Sabellian quests.  
    - 50 objectives on the Wrathion and Sabellian quests and 4 on the  
      continent-wide Dragon Isles quests, from Wowhead quest data  
    - Loose QI items and o() blocks move onto their objectives  
      (QI tags 26 -> 1)  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Emerald Dream quests.  
    - 144 objectives from Wowhead quest data on the Emerald Dream quests,  
      with their targets, droppers, objects and coords  
    - Loose QI items and o() blocks move onto their objectives  
      (QI tags 55 -> 17)  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Zaralek Cavern quests.  
    - 108 objectives from Wowhead quest data on the Zaralek Cavern  
      quests, with their targets, droppers, objects and coords  
    - Loose QI items and o() blocks move onto their objectives  
      (QI tags 31 -> 7)  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Forbidden Reach quests.  
    - 73 objectives from Wowhead quest data on The Forbidden Reach  
      (10.0.7) quests, with their targets, droppers, objects and coords  
    - Loose QI items and o() blocks move onto their objectives  
      (QI tags 12 -> 2)  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Valdrakken quests.  
    - 43 objectives from Wowhead quest data on the Valdrakken quests,  
      with their targets, droppers, objects and coords  
    - Loose QI items and o() blocks move onto their objectives  
      (QI tags 17 -> 7)  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Thaldraszus quests.  
    - 151 objectives from Wowhead quest data on the Thaldraszus quests,  
      with their targets, droppers, objects and coords  
    - Loose QI items and o() blocks move onto their objectives  
      (QI tags 36 -> 6)  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Azure Span quests.  
    - 250 objectives from Wowhead quest data on The Azure Span quests,  
      with their targets, droppers, objects and coords  
    - Loose QI items and o() blocks move onto their objectives  
      (QI tags 80 -> 18)  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Ohn'ahran Plains quests.  
    - 201 objectives from Wowhead quest data on the Ohn'ahran Plains  
      quests, with their targets, droppers, objects and coords  
    - Loose QI items and o() blocks move onto their objectives  
      (QI tags 60 -> 19)  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Waking Shores quests.  
    - 200 objectives from Wowhead quest data on The Waking Shores quests,  
      with their targets, droppers, objects and coords  
    - Loose QI items and o() blocks move onto their objectives  
      (QI tags 39 -> 9)  
    Assisted-by: claude-opus-5-5.  
- [DB] Drop DNT credit objectives in Isle of Dorn.  
    - Two Dalaran quest objectives pointed at <DNT> proxy and kill credit  
      NPCs (220527, 220530, 220533, 227371); those objectives are removed  
    Assisted-by: claude-opus-5-5.  
- [DB] Add ObjectDB entries for TWW objectives.  
    - Add 264 ObjectDB entries (name and model) for objects used by the  
      new Khaz Algar quest objectives; names and display IDs from  
      Wowhead, models from wago.tools GameObjectDisplayInfo  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Khaz Algar side content.  
    - 226 objectives from Wowhead quest data on the Khaz Algar world  
      quests, weekly rares, Phase Diving, The K'aresh Trust, Assembly  
      of the Deeps, Council of Dornogal, Nightfall, Dornogal  
      professions and PvP quests  
    - Loose QI items and o() blocks move onto their objectives  
      (QI tags 78 -> 34)  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to more Khaz Algar quests.  
    - 110 objectives from Wowhead quest data: The Severed Threads (48),  
      Hallowfall Arathi (55), Dornogal quests (6) and the Call of the  
      Worldsoul (1), with their targets, droppers, objects and coords  
    - Loose QI items and o() blocks move onto their objectives  
      (QI tags 102 -> 55, incl. the new PQI below)  
    - Dastardly Invitation 234449 is now the PQI of Dastardly Duos in  
      the Dome!  
    Assisted-by: claude-opus-5-5.  
- [DB] Drop a credit NPC objective on Severing the Void.  
    - Objective 7 of Severing the Void pointed at the hidden credit NPC  
      246317 (Pylon Destroyed); the objective is removed  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Khaz Algar quests.  
    - 177 objectives from Wowhead quest data on the continent-wide  
      Khaz Algar quests, with their targets, droppers, objects and coords  
    - Loose QI items and o() blocks move onto their objectives  
      (QI tags 22 -> 5)  
    - Ringing Deeps coords on objectives use the 11.1 frame and carry  
      \_nocoordshift  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Azj-Kahet quests.  
    - 133 objectives from Wowhead quest data on the Azj-Kahet quests,  
      with their targets, droppers, objects and coords  
    - Loose QI items and o() blocks move onto their objectives  
      (QI tags 56 -> 21)  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Hallowfall quests.  
    - 172 objectives from Wowhead quest data on the Hallowfall quests,  
      with their targets, droppers, objects and coords  
    - Loose QI items and o() blocks move onto their objectives  
      (QI tags 82 -> 17); Order of Night Propaganda 217900 stays a QI  
      on Nightwatch since Wowhead lists other propaganda items there  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Isle of Dorn quests.  
    - 144 objectives from Wowhead quest data on the Isle of Dorn quests,  
      with their targets, droppers, objects and coords  
    - Loose QI items and o() blocks move onto their objectives  
      (QI tags 65 -> 15)  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Ringing Deeps quests.  
    - 196 objectives from Wowhead quest data on The Ringing Deeps quests,  
      with their targets, droppers, objects and coords  
    - Loose QI items and o() blocks move onto their objectives  
      (QI tags 67 -> 26)  
    - Wowhead lists most pre-11.1 spawns in both map frames; objective  
      coords use the 11.1 frame (file coords moved by -4.2) and carry  
      \_nocoordshift  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Undermine quests.  
    - 179 objectives from Wowhead quest data on the Undermine quests, with  
      their targets, droppers, objects and coords  
    - Loose QI items and o() blocks move onto their objectives  
      (QI tags 64 -> 19)  
    - Ringing Deeps coords on objectives are in the 11.1 frame and carry  
      \_nocoordshift  
    Assisted-by: claude-opus-5-5.  
- [Parser] Keep \_nocoordshift on objective providers.  
    - Objectives folded into n()/o() providers now carry the objective's  
      \_nocoordshift, so their coords skip MAPID\_COORD\_SHIFTS like the  
      objective itself (The Ringing Deeps 11.1 shift)  
    - Parser.exe still needs a rebuild for this to apply  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to K'aresh quests.  
    - 380 objectives from Wowhead quest data on the K'aresh and Tazavesh  
      quests, with their targets, droppers, objects and coords  
    - Loose QI items and o() blocks move onto their objectives  
      (QI tags 118 -> 37)  
    Assisted-by: claude-opus-5-5.  
- [DB] Restore full coords on Midnight objectives.  
    - 28 objectives that replaced an o() block kept only its first 8 coords  
    - Restore the missing coords from the original o() blocks (Eversong,  
      Harandar, Voidstorm, Zul'Aman, Quel'Thalas quests and world quests)  
    Assisted-by: claude-opus-5-5.  
- [Merge] Merge master into the objectives branch.  
- [DB] Add Mantle Vault rares and Shadow Strings loot.  
    - Lombercrysh (262577): quest 99299, Remains of Lombercrysh, bonus  
      rep HQT 99765.  
    - Riftbender Tozhae (262576): quest 99298, Riftbender's Plate  
      Wristguards, bonus rep HQT 99764.  
    - Shadow Strings (95724): Mantle Vault Handaxe and Stabber rewards.  
    - HQT 95565: The Radiant Core unlock after Shadow Strings.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Make A Taste of Darkness paladin only.  
    - A Taste of Darkness (95771) from Ada Gelhardt is a hidden Alliance  
      paladin quest: races ALLIANCE\_PALADINS, classes PALADIN.  
    - Compiled Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Docs] Refresh wrapper design for PTR2.  
    * Document synchronous spell loading and chat metadata on 12.2.0.  
    * Record the shipped guards and scope remaining client checks.  
    Assisted-by: gpt-6.2-sol, gpt-6.2-astra, gpt-6.1-sol.  
- [Docs] Rescan APIs for Retail 12.2.0 PTR.  
    * Record the PTR2 findings and refresh all current client pins.  
    * Recount the master call paths and verify the declaration changes.  
    Assisted-by: gpt-6.2-sol, gpt-6.2-astra, gpt-6.1-sol.  
- [DB] Fix Stormsong Kraken Sconce syntax.  
    Add the missing comma after the cost of item 284654 so the database parser can load the Stormsong Valley vendors.  
    Assisted-by: gpt-6.2-astra.  
- [Merge] Merge master into the objectives branch.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add ObjectDB entries for Midnight objectives.  
    - Add 205 ObjectDB entries (name and model) for objects used by the  
      new Midnight quest objectives; names and display IDs from Wowhead,  
      models from wago.tools GameObjectDisplayInfo.  
    - Drop two objectives whose objects have no Wowhead data yet  
      (519449, 641440) rather than guess their names.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Voidstorm and Zul'Aman extras.  
    - Add 81 objectives to the Voidstorm and Zul'Aman world quests,  
      Stormarion Assault, Zul'Jarra's Forces and Abyss Anglers, sourced  
      from Wowhead quest objectives and map data.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Give Hyjal Summit and Barrow Deeps zone areas.  
    * Neither raid has a uiMap, so ATT couldn't tell the player was in  
      them (empty mini list, "Map ID #???" headers). They now get their  
      zone areas (in-game GetAreaInfo): Hyjal Summit 16597, The Barrow  
      Deeps 16871 and 17180.  
    * Hyjal Summit uses its instance ID 2981 (GetInstanceInfo) instead of  
      the placeholder 78789.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Chillhowl's loot to Barrow Deeps.  
    * Chillhowl (259867) drops Eskhandar's Pelt, the Corrupted Chillhowl  
      Shard and five new items (Wowhead Forever drop list); those are  
      removed from the Missing DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add more Hyjal Summit and Barrow Deeps loot.  
    * Hyjal Summit: loot for Anara Chillwind, Elder Minderel and Nythus  
      the Dreambound, plus the rest of Kathris the Haunted's and Tracker  
      Stillwind's drops (Wowhead Forever drop lists).  
    * Barrow Deeps: loot for Elder Tangleclaw, Khalith the Dreadspinner,  
      Amethrax and the Well of Sorrow, including their Corrupted Shards  
      (Wowhead Forever; creature IDs from the Conqueror of the Deeps  
      criteria).  
    * Those items are removed from the Missing DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add the Hyjal Summit entrance coordinate.  
    - Hyjal Summit (78789) entrance at 89.0, 32.0 in Mount Hyjal, from  
      Wowhead's Forever raid guide.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Hyjal Summit and Onyxia loot.  
    * Hyjal Summit: loot for Bandalar, Ancient of Decay, the Time-Lost  
      Battalion, Sylvestris Dusksong, Old Gloomlurker and Gharalis the  
      Abyssal (Wowhead Forever drop lists; boss creature IDs from the  
      Conqueror of the Wilds criteria or Wowhead), in achievement order.  
    * Onyxia also drops Black Court Bindings, Bracers of Royal Authority,  
      Grips of Influence, Sash of the Broodmother, Deceit, Dragonslayer's  
      Javelin and Key to the Kingdom (Wowhead Forever).  
    * Those items are removed from the Missing DB.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add objectives to Midnight world quests.  
    - Add 98 objectives to the Eversong, Harandar and Coiled Isle world  
      quests and the Silvermoon profession and PvP quests, sourced from  
      Wowhead quest objectives and map data.  
    Assisted-by: claude-opus-5-5.  
- [DB] Fix a missing comma in Stormsong vendors.  
    - Stormsong Kraken Sconce (284654) lacked a comma after its cost,  
      which stopped the Parser.  
    Assisted-by: claude-opus-5-5.  
- [Merge] Merge master into the objectives branch.  
    Assisted-by: claude-opus-5-5.  
- Fix many reported errors, add some 12.1.7 decor, update some QIs and formatting  
- [Housing] Add the Theater Curtains decor vendors.  
    * Torm Swindel (255943) in Founder's Point and Zin'nin (255949) in  
      Razorwind Shores sell the ten Theater Curtains (288021-288039) for  
      15 Community Coupons each (Wowhead NPC pages); listed as Common  
      Vendor Items, with both vendors added to their neighborhoods.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add quest objectives to Legends of the Haranir.  
    - Add 38 objectives to the Legends of the Haranir quests, sourced from  
      Wowhead quest objectives and map data.  
    - Move sorted QI items and quest objects into objectives.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add quest objectives to Saltheril's Soiree.  
    - Add 34 objectives to the Saltheril's Soiree quests, sourced from  
      Wowhead quest objectives and map data.  
    - Move sorted QI items and quest objects into objectives.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add quest objectives to Captain Tokka.  
    - Add 14 objectives to the Captain Tokka quests, sourced from  
      Wowhead quest objectives and map data.  
    - Move sorted QI items and quest objects into objectives.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add quest objectives to Vaults of Atal'Utek.  
    - Add 20 objectives to the Vaults of Atal'Utek quests, sourced from  
      Wowhead quest objectives and map data.  
    - Move sorted QI items and quest objects into objectives.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add quest objectives to Isle of Quel'Danas.  
    - Add 46 objectives to the Isle of Quel'Danas quests, sourced from  
      Wowhead quest objectives and map data.  
    - Move sorted QI items and quest objects into objectives.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add quest objectives to Quel'Thalas.  
    - Add 113 objectives to the Quel'Thalas quests, sourced from  
      Wowhead quest objectives and map data.  
    - Move sorted QI items and quest objects into objectives.  
    Assisted-by: claude-opus-5-5.  
- [DB] Link Lard's Picnic Basket in Classic and SoD.  
    * Lard Lost His Lunch (7840): the objective lists Lard's Picnic Basket  
      (179910) like in Forever (4b8a73d6d7), so the basket's tooltip shows  
      the quest. The post-Cataclysm version (26212) is unchanged.  
    * Compiled Era, SoD, TBC and Wrath; also picks up already pushed  
      source changes (The Prodigal Lich Returns maps, auction strings).  
    Assisted-by: claude-opus-5-5.  
- [Forever] Link Lard's Picnic Basket to Lard Lost His Lunch.  
    * Lard Lost His Lunch (7840): the objective now lists Lard's Picnic  
      Basket (179910), which you open at the Overlook Cliffs, so its  
      tooltip shows the quest (in-game screenshot).  
    Assisted-by: claude-opus-5-5.  
- [DB] Add quest objectives to Silvermoon City.  
    - Add 8 objectives to the Midnight Silvermoon City quests, sourced  
      from Wowhead; most city quests are weeklies with generic goals.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Open Chains That Bind to every class.  
    * Chains That Bind (81917) is offered to a Paladin after The Burning  
      Beast (contributor report), so it's not limited to Warriors, Hunters  
      and Druids (Wowhead's class mask from Season of Discovery).  
    Assisted-by: claude-opus-5-5.  
- [DB] Add the Naigtal Mana Spores HQTs.  
    * 95893, 95894, 95896, 95898, 95899 and 95902 complete with Marsh  
      Mana Spores (96268); 95895 and 95897 with Forest Mana Spores  
      (95575), per every contributor report of them since July (first  
      entry of LastQuests). Hidden quest triggers in Naigtal; removed  
      from the Midnight Missing DB.  
    * Both world quests now list the Mana Spore as a provided quest item.  
    * Forest Mana Spores gets the coord of a contributor report.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Hide the Beckoning items until confirmed.  
    * The Crest, Signet and Scepter of Beckoning items (Silithus rewards)  
      and the twelve scrolls that create them are likely not in Forever  
      yet; they get CREATED\_1\_60\_1 so they stop showing under reagents  
      like Dense Stone and as summon costs, until someone sees them.  
    Assisted-by: claude-opus-5-5.  
- [Objects] Add ObjectDB entries for Forever objects.  
    * Weathered Etching (441061), which starts The Burning Beast in  
      Searing Gorge, showed no name in its tooltip: it had no ObjectDB  
      entry.  
    * A sweep of every object the Forever DB references found seven more:  
      the Graves 424264-424267, Scarlet Banner 424373, Especially  
      Delicious Berry Bush 654509 and Argent Wayfinder 668183.  
    * Names from Wowhead Forever; models from the Forever build's  
      GameObjectDisplayInfo.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Shroud of Bygone Thrones to Old Gloomlurker.  
    * Old Gloomlurker (250070) in Hyjal Summit also drops Shroud of  
      Bygone Thrones (278514) (contributor report); removed from the  
      Missing DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Old Gloomlurker to Hyjal Summit.  
    * Old Gloomlurker (250070, from the Hyjal Summit criteria) drops  
      Belt of Faded Steps (278416) (contributor report); removed from the  
      Missing DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add the first tier tokens and Onyxia loot.  
    * Corrupted Helm tokens (279031-279033) drop from Onyxia, Corrupted  
      Pauldrons (279028-279030) from Kathris the Haunted (250077) and  
      Corrupted Boots (279040-279042) from Tracker Stillwind (250074) in  
      Hyjal Summit (Wowhead Forever news 384171; creature IDs from the  
      Hyjal Summit achievement criteria).  
    * Onyxia also drops Matron's Call (278551), Regent's Veil (278550)  
      and the classic Deathbringer, Vis'kag, Ancient Cornerstone  
      Grimoire, Eskhandar's Collar, Sapphiron Drape, Ring of Binding and  
      Shard of the Scale (Wowhead Forever drop list); the Tier 2 helms  
      stay commented out.  
    Assisted-by: claude-opus-5-5.  
- [Settings] Re-check buttons on show and hover.  
    * Settings buttons with a usable check only updated on a settings  
      refresh, so a Cache button stayed disabled after its names were  
      saved again. They now also check when shown or hovered.  
    Assisted-by: claude-opus-5-5.  
- [Perf] Request quest names newest first.  
    * The quests Runner sends quest data requests until 1 ms has gone by  
      each frame, at most 100 a frame (was a fixed 10 a frame).  
    * Pending requests are sent newest first, and a quest asked for again  
      while it waits (its row is still drawn) moves back to the front, so  
      what's on screen loads before a long backlog.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add quest objectives to The Coiled Isle.  
    - Add 152 objectives to the Midnight Coiled Isle quests, sourced from  
      Wowhead quest objectives and map data.  
    - Move sorted QI items and quest objects into objectives; provided  
      items stay as qi.  
    Assisted-by: claude-opus-5-5.  
- [Shop] Add the World of Warcraft Celebration Bundle.  
    * The $50 Battle.net 30th Anniversary bundle (until January 5th)  
      sells seven old Recruit-a-Friend rewards in the In-Game Shop:  
      Jade Tiger, Rikki, Renowned Explorer's Attire/Rucksack/Tabard,  
      Explorer's Dunetrekker and Explorer's Jungle Hopper  
      (Wowhead news 384142).  
    * Listed in the shop's available sections from 12.1.7, so they're  
      collectible there despite the removed Recruit-a-Friend copies.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add quest objectives to Voidstorm.  
    - Add 190 objectives to the Midnight Voidstorm quests, sourced from  
      Wowhead quest objectives and map data.  
    - Move sorted QI items and quest objects into objectives; provided  
      items stay as qi.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Head of the Obliterator.  
    * Head of the Obliterator (93162) starts from the Head of the  
      Obliterator object (441909) in Searing Gorge (contributor report,  
      Wowhead Forever): bring the Obliterator's arms and feet  
      (221256-221259); their source is still unknown.  
    * ObjectDB entry for 441909; parts removed from the Missing DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Bandalar to Hyjal Summit.  
    * Bandalar (249790, the first boss in the Hyjal Summit criteria)  
      drops Vest of the Lightless Sky (278509) (contributor report);  
      removed from the Missing DB.  
    Assisted-by: claude-opus-5-5.  
- [Perf] Save quest and NPC names between sessions.  
    * Quest names, NPC names and NPC titles are saved in AllTheThingsAD  
      (QuestNames, NPCNames, NPCTitles) for one locale and game version,  
      so they show at once after a relog without asking the server or  
      loading a tooltip. Saved NPC names stay readable in instances.  
    * Secret values and placeholder names are never saved.  
    * Features has new Macros (Rare Target Macro) and Cache sections;  
      Cache has Quest Names, NPC Names and Rare Names buttons that clear  
      each saved list and show its size in the tooltip.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add quest objectives to Harandar.  
    - Add 183 objectives to the Midnight Harandar quests, sourced from  
      Wowhead quest objectives and map data.  
    - Move sorted QI items and quest objects into objectives; provided  
      items stay as qi.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add quest objectives to Zul'Aman.  
    - Add objectives to the Midnight Zul'Aman quests (171 objective  
      lines including the 5 already there), sourced from Wowhead quest  
      objectives and map data.  
    - Move sorted QI items, quest objects and o\_repeated blocks into  
      objectives; provided items stay as qi.  
    Assisted-by: claude-opus-5-5.  
- [DB] Refine Eversong Woods objectives.  
    - Fold shrine and naga sub-criteria into their counted objective.  
    - Use real object names in provider comments.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Postmaster Malown's daily HQT.  
    * 83986 flags with the Tarnished Undermine Real from Postmaster  
      Malown (11143) in Stratholme (contributor report); added to the  
      currency's Stratholme dailies and removed from the Missing DB.  
    Assisted-by: claude-opus-5-5.  
- Eclipse/The Mantle Vault: A couple more Quests and Lore Objects  
    - Correct typos from previous commits  
- [DB] Add quest objectives to Eversong Woods.  
    - Add 191 objectives to the Midnight Eversong Woods quests, sourced  
      from Wowhead quest objectives and map data.  
    - Progress-bar quests get one 0/100% objective listing the creatures  
      and objects that fill the bar.  
    - Move sorted QI items, quest objects and o\_repeated blocks into  
      objectives; provided items stay as qi.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Mark Uncle Carlin as a breadcrumb.  
    * Uncle Carlin (5241) leads to Defenders of Darrowshire (5211), which  
      Carlin Redpath offers without it (contributor report; Wowhead Forever  
      shows no prerequisite for 5211).  
    Assisted-by: claude-opus-5-5.  
- Reversed the maps change so that the Wailing Caverns map shows when it is supposed to. Ruins of Undercity will need to be fixed a different way.  
- [Forever] Add Ada Gelhardt's leftover HQTs.  
    * 75939 (Brother Romulus) and 75940 (Charred Note), Season of  
      Discovery paladin rune steps, complete with A Taste of Darkness  
      (95771) in Duskwood (contributor report); hidden quest triggers  
      next to 75969, removed from the Missing DB.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add quest objectives to Siren Isle.  
    - Add 87 objectives to Siren Isle quests, invasion weeklies and the  
      Seafury Tempest quests, sourced from Wowhead.  
    - Move sorted QI items, objects and the Salvageable Scrap o\_repeated  
      into objectives; tool items become objective providers.  
    - Sturdy Toolbox, Mysterious Tattered Journal and Leave the Storm  
      are now provided quest items.  
    - Transcribed Kul Tiran Journal is a reward of 85573, not a QI.  
    - Add ObjectDB entries for the Earthen Pylons, Survey Devices,  
      Crashed Ore Carts and the Thrayir murals.  
    Assisted-by: claude-opus-5-5.  
- [Data] Add Dread Wastes and 90485 objectives.  
    * Dread Wastes quests: quest items, objects and kill targets become  
      objective() entries with their providers, coords and creatures  
    * Afterthought Artifacts (90485): the four item objects become  
      objectives 1-3 and 5, plus a bare objective 4 (Rubble cleared)  
    Assisted-by: claude-opus-5-5.  
- [Objects] Show objective items' quest as their source.  
    * Item popouts for items provided on a quest objective now list the  
      objective's quest under Source(s), with the objective nested inside  
    Assisted-by: claude-opus-5-5.  
- [Objects] Show the quest as provider-only objects' source.  
    * The popout of an object that is only a provider on quest objectives  
      now lists the objectives' quests under Source(s), without the  
      objectives' own providers (the object itself and its items)  
    Assisted-by: claude-opus-5-5.  
- [Objects] Build provider-only objects from their uses.  
    * An object only listed as a provider (e.g. on a quest objective) now  
      gets its search root from the groups using it: their coords and  
      maps, the items provided with it (so it lists them and takes their  
      icon), and their parent as its source  
    * Contributor coord checks now cover objects that are only providers  
      on quest objectives, using those objectives' coords  
    Assisted-by: claude-opus-5-5.  
- [Forever] Move Bolvar's Blackrock Depths quests.  
    * The Dragon's Eye (6501) and The True Masters (4185, 4186) still had  
      Highlord Bolvar Fordragon (1748) at his old Classic spot; he stands  
      in Stormwind Keep like his other Forever quests (contributor report).  
    Assisted-by: claude-opus-5-5.  
- [Forever] Move Reginald Windsor's escort start.  
    * The Great Masquerade (6403): Reginald Windsor (12580) gives the  
      escort at the Stormwind City gates, per a contributor report and  
      his Wowhead Forever spawn path.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Move Squire Rowe to the Stormwind gates.  
    * The Great Masquerade (99435): Squire Rowe (17804) stands at the  
      Stormwind City gates, per a contributor report and Wowhead Forever.  
    * Compiled Forever DB, also covering the Undercity maps added to The  
      Prodigal Lich Returns and Whispering Horror Residue.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add quest objectives to Townlong Steppes.  
    - 128 objective() groups from Wowhead across the zone's quests and the  
      Shado-Pan dailies, with coords (Wowhead matches the file here).  
    - Every sorted QI! item and o\_repeated block moves into objectives.  
    - Items sorted under the wrong quest move to the right one: Dread  
      Orbs (Improvised Ammunition), Krik'thik Limb (Rummaging Through the  
      Remains), Gunpowder Casks (Set the Mantid Back), Violet Citron  
      (Treatment for the Troops); the torch and quiver now sit on the  
      quests that use or deliver them.  
    - Credit NPCs are left out; quests with only credit objectives get  
      none.  
    Assisted-by: claude-opus-5-5.  
- [DB] Fix the objective order for 447 on Kezan.  
    - 447 (14125): Gasbot is objective 1; Wowhead's mapper puts the  
      Defective Generator, Leaky Stove and Flammable Bed at indices 1-3,  
      so they become objectives 2-4.  
    Assisted-by: claude-opus-5-5.  
- [UI] Keep the tooltip model steady on redraws.  
    * Window redraws rebuilt a row's tooltip by leaving and re-entering  
      the row, which hid the tooltip, reloaded the model preview (blank  
      for a frame) and reset its rotation. This happened on window  
      refreshes and every 0.1s while a row's data was still loading.  
    * RedrawRowTooltip now rebuilds the tooltip in place without hiding  
      it, and the loaded model is reused when the reference is the same.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add quest objectives to Valley of the Four Winds.  
    - 109 objective() groups from Wowhead across the zone's quests and the  
      Halfhill cooking dailies, with coords (Wowhead matches the file here).  
    - Every sorted QI! item and the o\_repeated Sack of Grain block move  
      into objectives; delivery items become qi.  
    - New sources: Cindergut Pepper (Kunzen hozen, Ritual Candle),  
      Shadelight Truffle and Raw Silk objects, Animal Blood, Virmen Tooth  
      and Spindly Bloodfeather droppers.  
    - Tool items become objective providers.  
    - Credit NPCs are left out; quests with only credit objectives (Fog  
      Wards, the Keg deliveries, Unyielding Fists trials, The Emperor,  
      Noodle Time) get none.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add quest objectives to Krasarang Wilds.  
    - 62 Krasarang Wilds quests get 85 objective() groups from Wowhead:  
      kill, rescue and speak targets as NPC providers, drops with crs.  
    - Loose quest items and objects move into objectives, including the  
      o\_repeated Slick Mudfish and Mogu Artifact blocks; no QI! entries  
      are left in the file.  
    - Tailfeathers get their Lory droppers and Dynastic Tablets their  
      Ancient Dynastic Tablet objects.  
    - No coords: Wowhead still uses the old Krasarang map frame, as the  
      file's header warns.  
    - Credit NPCs and beacon bunnies are left out.  
    Assisted-by: claude-opus-5-5.  
- [Vanilla,SoD,Forever] The Prodigal Lich Returns and Whispering Horror Residue added to undercity map  
- [DB] Add quest objectives to The Lost Isles.  
    - 46 Lost Isles quests get 58 objective() groups from Wowhead: kill  
      targets as NPC providers, drops with their creatures, coords.  
    - Loose quest items and objects move into objectives: Crate of Tools,  
      Biggest Egg, Raptor Eggs, Soulstone, Rockin' Powder, SI:7 heads and  
      the o\_repeated Kaja'Cola cans and Spare Shredder Parts.  
    - Provided tool items become objective providers (Snapflash, Bananas,  
      Bootzooka, Rocket Boots, ...); Field Journal and Sealed Package  
      become qi.  
    - Credit NPCs are left out; six quests with only a credit objective  
      and no tool item get none.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Mark Mayara Brightwing as a breadcrumb.  
    - Mayara Brightwing (4766) only leads to Doomrigger's Clasp (4764), which  
      Mayara offers without it (contributor report), so 4766 is a breadcrumb.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add quest objectives to Kezan.  
    - 21 Kezan quests get objective() groups from Wowhead: kill and speak  
      targets as NPC providers, objects and items with their coords.  
    - Liberate the Kaja'mite (14124): the sorted Kaja'mite Chunk object and  
      Kablooey Bombs become one objective with cr Rebellious Troll.  
    - The New You (14109/14110): each item objective names its Swindle  
      Street vendor (35126, 35128, 35130) with Cata Classic coords.  
    - Rolling with my Homies (14071): Keys to the Hot Rod is the provider  
      of objective 1; Necessary Roughness keeps only the shark objective.  
    - Provided items as qi: Life Savings, Sassy's Incentive, Six-Pack of  
      Kaja'Cola and Stack of Macaroons.  
    - Credit NPCs (Spell Practice Credit, kill credits, Fourth And Goal  
      Target) are left out; the removed class quests are unchanged.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Restore Remember Alterac Valley! max rep.  
    - Remember Alterac Valley! (8383) gets its maxReputation back: it marks  
      the quest as a way to gain Stormpike Guard reputation, so taking it at  
      Exalted is expected.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Fix Alliance Brigadier General reports.  
    - Alliance Brigadier General (15351) stands at 81.0, 38.2 in Stormwind  
      (contributor report + Wowhead Forever), moving all 34 of his quests.  
    - Remember Alterac Valley! (8383) can still be taken at Exalted with  
      Stormpike Guard, so it loses its maxReputation.  
    - Coldtooth Supplies (object 178784) joins the contributor ignore list.  
    Assisted-by: claude-opus-5-5.  
- [Transmog] Check 1000 SourceIDs per scan step.  
    * The SourceID scan's step now checks a block of 1000 SourceIDs, so the  
      ~318K scan is ~318 steps instead of 318K function calls  
    * The clock is read once per block (fixed batch of 1)  
    Assisted-by: claude-opus-5-5.  
- [Forever] Make Pristine Hide of the Beast available.  
    - Mobs above level 60 can be skinned since a hotfix (Wowhead news  
      384157), so Pristine Hide of the Beast (12731) from The Beast is no  
      longer a bounty / unseen item. Its description also names Enchant  
      Gloves - Advanced Skinning.  
    Assisted-by: claude-opus-5-5.  
- Bump wago files for Forever:  
    Forever: 1.60.1.71346  
    - Compiled: battleground exalted criteria (62046-62049) under their  
      factions, and the class list on appearance 160617 (item 12752).  
    Assisted-by: claude-opus-5-5.  
- [Forever] Date the Darkmoon deck quests to 71346.  
    - Darkmoon deck turn-in quests 7907, 7927, 7928 and 7929 were enabled on  
      December 9, so they get the new ADDED\_1\_60\_1\_71346 timeline.  
    - Forever's DataPatch (and the debug config's) is now 1.60.1.71346, the  
      current build on wago.tools.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Drop the classic phase from Darkmoon decks.  
    - Forever has no Classic content phases, so the four Darkmoon decks and  
      their turn-in quests (7907, 7927, 7928, 7929) no longer use  
      applyclassicphase(PHASE\_THREE\_DMF\_CARDS).  
    - The compiled DB loses the now unused Phase 3 entry and its locales.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Move Sealed Apprentice's Writ to NYI.  
    - Sealed Apprentice's Writ (262887) was never implemented, so it moves  
      from the Craftsman's Writs to Never Implemented items.  
    Assisted-by: claude-opus-5-5.  
- [DB] Source the Cuddly Sapphire Grrgle.  
    - Cuddly Sapphire Grrgle (264689) is the reward for viewing your account  
      stats on Blizzard's Timewalking site (Battle.net 30th Anniversary,  
      Wowhead news 384144). Moved from NYI Decor to Midnight promotions.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add the Darkmoon deck turn-in quests.  
    - Darkmoon Beast/Elementals/Portals/Warlords Deck quests (7907, 7929,  
      7927, 7928) turned in to Professor Thaddeus Paleo, rewarding the  
      Darkmoon Cards Blue Dragon, Maelstrom, Twisting Nether and Heroism.  
    - Removed the four cards from the Missing DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Make the In Demand quests weekly.  
    - In Demand quests 96075, 96076, 96087 and 96088 from Pix Xizzix are the  
      weekly gold quest rotation (Wowhead news 384140), so they use isWeekly  
      instead of repeatable.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Mark the In Demand quests as repeatable.  
    - In Demand quests 96075, 96076, 96087 and 96088 from Pix Xizzix get  
      unflagged by the game after completion, so ATT now treats them as  
      repeatable.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Legacy of Valor to Burning Steppes.  
    - Legacy of Valor (84124): hidden warrior quest offered by the Revered  
      Champion (208841) at the Altar of Reverence, rewards Old Guard  
      Retaliator (208222). Removed from the Missing DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Mark Beads for Brerufa as repeatable.  
    - Beads for Brerufa (93925) is a repeatable Barkskin Burrow turn-in, so  
      it no longer shows as uncompleted after the first turn-in.  
    Assisted-by: claude-opus-5-5.  
- [Perf] Scan appearances only when needed.  
    - The SourceID pass ran on every settings change (OnRecalculate). It now  
      runs at login, on a collections refresh, and once Appearances become  
      tracked; learned/removed events keep it current in between.  
    - The Unique pass follows it, and reruns only when Completionist or  
      Main Only changes.  
    - The SourceID pass reads the clock every 1000 SourceIDs: sliced  
      handlers take a fixed 'batch' for steps that cost the same.  
    Assisted-by: claude-opus-5-5.  
- [Perf] Trim the sliced handler budget check.  
    - Compute the frame's stop time once and compare the clock to it.  
    - Keep math.floor in a local.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Mark The Shamed Lieutenant as a breadcrumb.  
    - The Shamed Lieutenant (98219) leads to Down the Coast (536) and is  
      unavailable once that quest is completed.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Sprite Darter Egg to Feralas drops.  
    - Sprite Darter Egg (11474) drops from Sprite Darter (5278) and Captured  
      Sprite Darter (7997) in Feralas, so Horde can collect it too.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Unlimit Pattern: Felcloth Pants.  
    - Lorelae Wintersong in Moonglade still had Pattern: Felcloth Pants  
      (14483) for sale after one was bought (in-game screenshot), so it's  
      no longer marked isLimited.  
    - Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Cap Crate Return at Exalted.  
    - Crate Return (93862) has maxReputation Exalted with each faction's  
      trade organization (ACA in Marcy Baker's data, DSL in Dokimi's), so it  
      shows as a repeatable way to earn reputation until then.  
    - Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Crate Return to the writ tooltip.  
    - The Trade Logistics faction tooltip lists Crate Return as a  
      repeatable 50 reputation source (from Friendly, via the Uncertified  
      Scribes' Forged Delivery Receipt), and when writs and quests fall  
      short of Exalted, how many Crate Returns make up the rest.  
    - Crate Return (93862) is on Wowhead Forever (50 reputation, Marcy  
      Baker / Dokimi): dropped CREATED and added its givers.  
    - Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Cap the writ tooltip at the writs left.  
    - Writs are one-time, so the Trade Logistics faction tooltip no longer  
      counts uncapped turn-ins per rank. Each rank shows completed / total  
      and the reputation left in it; the one-time quests show their  
      reputation and completion.  
    - Below Exalted it adds the reputation left and to Exalted, then the  
      fewest writs to Exalted after the open quests (highest reputation  
      first, capped per rank), or how far everything left falls short.  
    - Counts the Human reputation bonus and groups large numbers.  
    - Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Use the tabard icons for the trade factions.  
    - Azeroth Commerce Authority uses its tabard's icon (7941108, item  
      262765) and Durotar Supply and Logistics its tabard's (7941397, item  
      262764), from Forever's ItemAppearance data.  
    - Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add the one-time quests to the writ tooltip.  
    - The Trade Logistics faction tooltip also lists Shipping Label (2000,  
      Wowhead Forever), You're Hired! (3000) and Special Deliveries (4000,  
      Dec 8 hotfix notes) for the faction's side, with a completion icon,  
      and counts the ones still open in the reputation left.  
    - Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add a writ reputation tooltip.  
    - Azeroth Commerce Authority (Alliance) and Durotar Supply and  
      Logistics (Horde) are listed under Trade Logistics > Factions; DSL  
      had no faction entry yet (pruned from the Missing DB).  
    - Their tooltip (also on ACA in Redridge) shows, per writ rank  
      (Journeyman 175, Expert 225, Artisan 300 rep), the turn-ins left to  
      Exalted, how many of that rank's writs are completed out of the total,  
      and the reputation still left in uncompleted writs (they're one-time).  
    - Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Fix] Skip group updates before the filters load.  
    - The filter functions are cached on OnStartup, which now waits for the  
      progressive database load. Other addons searching through ATT at  
      login (e.g. TransmogLootHelper's item overlays via GetLinkReference)  
      ran TopLevelUpdateGroup first and called a nil SetThingVisibility  
      (DataHandling.lua:296). It now leaves the group as is until then.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Drop common goods from Aza'bek.  
    - Aza'bek keeps only her recipes; the spices and Refreshing Spring  
      Water are common vendor goods and aren't listed.  
    - Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Aza'bek's smoothie recipes.  
    - Aza'bek <Chef> (248198) in the Crossroads sells the six smoothie  
      recipes for Merchant's Favor like the Alliance chef, gated by Durotar  
      Supply and Logistics (Calcified/Spicy Friendly, Wicked Honored), plus  
      Hot, Mild and Soothing Spices and Refreshing Spring Water (in-game  
      screenshot of her vendor page).  
    - Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add the profession certification titles.  
    - Each Trade Logistics certification now lists the title it unlocks  
      (Forever CharTitles): Alchemy - the Alchemist (3), Blacksmithing -  
      the Blacksmith (40), Enchanting - the Enchanter (4), Engineering -  
      the Engineer (5), Leatherworking - the Leatherworker (6), Tailoring  
      - the Tailor (7), at both factions' vendors.  
    - Pruned the six titles from the Missing DB.  
    - Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Special Deliveries for Horde.  
    - Special Deliveries (100363, Horde) from Dokimi after You're Hired!  
      (H), the counterpart of 100362 (Contributor Report: accepted from  
      Dokimi in The Barrens). This completes the Dec 8 writ quests.  
    - Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Fix] Skip secret stacks when naming Timing rows.  
    - debugstack returns a secret string while ATT runs restricted (e.g.  
      in combat), and parsing it errored in Timing.NameCallback.  
    - Such a Callback is named the next time it is scheduled; a handler  
      noted then keeps its plain "Event #n" name.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add the Ruined Lifeboat coordinate.  
    - Enticing Negolash (619) starts at the Ruined Lifeboat (2289) at  
      32.5, 81.9 in Stranglethorn Vale (Contributor Report); without a  
      coordinate it used Sprogger's, 10 units away.  
    - Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Special Deliveries for Alliance.  
    - Special Deliveries (100362, Alliance) from Marcy Baker after You're  
      Hired! (A): fulfill 3 Craftsman's Writs for Merchant's Favor and a  
      choice of Sealed Journeyman's, Expert's or Artisan's Writ (Dec 8  
      hotfix notes; quest ID and name from a player's screenshot).  
    - The Horde version is still a TODO.  
    - Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Open six Craftsman's Writs to both sides.  
    - Elixir of Defense (94218), Pearl-Handled Dagger (94220), Phoenix  
      Pants (94251), Red Woolen Boots (94252), Colorful Kilt (94253) and  
      Spider Silk Slippers (94255) had Horde/Alliance only races, but  
      Wowhead Forever lists all six for both factions.  
    - Bath'rah the Windwatcher's coordinate (94251) is 80.4, 66.8.  
    - Rebuilt the Forever DB (also compiles #2838's Undercity change).  
    Assisted-by: claude-opus-5-5.  
- [Forever] Link the Sealed Crates to their quests.  
    - The eight A Sealed Crate quests (91899-91907) now have their sealed  
      crate as qs, keeping the Marcy Baker / Dokimi givers, instead of an  
      objective for the crate.  
    - Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Perf] Cap the sliced handler stride.  
    - The stride grew to 4096 steps on cheap steps (cached Artifacts), and  
      the slow ones after them then ran 512 ms in one frame.  
    - Size it from the slowest steps seen lately (about 1 ms of them per  
      clock reading), and keep it at 16 steps or fewer.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Fixed WRIGGLE. objective and silence the QG reports  
- [Forever] Source Knot Thimblejack's Cache patterns.  
    - The eleven tailoring and leatherworking patterns in Knot  
      Thimblejack's Cache (179501) in Dire Maul were commented out until  
      confirmed. Wowhead Forever lists all of them from the cache and a  
      player learned Pattern: Belt of the Archmage (18414), so they're  
      back, and their recipes now count as collected once learned.  
    - Pruned them from the Missing DB.  
    - Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Show writs without their profession.  
    - Craftsman's Writs don't require the profession they're sorted under,  
      but the prof() headers set requireSkill, so the RequireSkill filter  
      hid each profession's writs from characters without it. The writs  
      header now sets DontEnforceSkillRequirements (like Crafted Items),  
      with its children moved into groups.  
    - Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add You're Hired! for Alliance.  
    - You're Hired! (100360, Alliance) from Marcy Baker, after Shipping  
      Label (A): the Alliance counterpart of 100361 from the Dec 8 writ  
      hotfix, seen in a Contributor Report (accepted from Marcy Baker).  
    - Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Unlimit the Stormshroud Pants pattern.  
    - Pattern: Stormshroud Pants (15741) is back on Werg Thickblade and  
      Leonard Porter (already sourced there) and no longer has limited  
      stock, so it isn't marked isLimited anymore.  
    - Rebuilt the Forever DB.  
    Source: Wowhead Forever news "Stormshroud Pants Now Available in WoW:  
    Forever" (Dec 8, 2026).  
    Assisted-by: claude-opus-5-5.  
- [Forever] Apply the Dec 8 writ hotfixes.  
    - Craftsman's Writs are one-time quests now (were daily): removed  
      isDaily from all 150 writs and reworded the header description.  
    - Expert writs require level 20 and Artisan writs level 35.  
    - Added You're Hired! (100361, Horde) from Dokimi after Shipping Label:  
      Merchant's Favor and a Sealed Journeyman's Writ. The Alliance version  
      and Special Deliveries have no quest IDs on Wowhead Forever yet (TODO).  
    - Rebuilt the Forever DB.  
    Source: Wowhead Forever, WoW: Forever hotfixes for December 8, 2026.  
    Assisted-by: claude-opus-5-5.  
- [Perf] Read the clock less often in sliced handlers.  
    - app.CreateSlicedHandler read the clock before every step. For the  
      appearance passes a step is one SourceID (318K on Retail), which  
      takes less time than reading the clock.  
    - It now reads it every so many steps. That stride adapts to how long  
      the steps take (0.5 to 2 ms of work between reads, up to 4096  
      steps): hundreds of SourceIDs per read, still about one per read for  
      Artifacts at about 1 ms each. The 10 ms frame budget still holds.  
    Assisted-by: claude-opus-5-5.  
- [Fix] Keep Appearances collected while refreshing.  
    - The appearance refresh no longer empties the saved Sources table  
      before going through every SourceID over many frames. Each one is set  
      in place, so a pass cut short by a logout or an error no longer  
      leaves the account's Appearances uncollected until the next refresh,  
      and windows Updated during a pass don't drop their totals.  
    - The Unique pass collects into a table of its own and swaps it in  
      when done; Appearances collected meanwhile show right away.  
    Assisted-by: claude-opus-5-5.  
- [Fix] Update once when setting many filters.  
    - settings:SetFilter ran a full UpdateMode (mode filters, settings  
      refresh, recalculate) for every filter, so the Appearance Filters  
      "All" button (IDs 1-113), "Uncheck All" and the Start page presets  
      ran it over a hundred times in a row. They now pass skipUpdate and  
      update once when they're done.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Fix the Tier 0.5 Deliana/Mokvar data.  
    - A Supernatural Device (8922/8923) is also given by Forever's Deliana  
      (230319) and Mokvar (230317), next to the classic ones (Wowhead  
      Forever lists both givers); both are now qgs.  
    - Turning in An Earnest Proposition [A] (84148) also completes the  
      eight classic An Earnest Proposition quests (8905-8912): added them  
      to the Hidden Quest Triggers.  
    - Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Source the Nordrassil Root Cap object.  
    - The Nordrassil Root Cap object (571511) in Blackmaw Hold holds the  
      Nordrassil Root Cap (250773) for Get to the Roots of It (92343,  
      92344); added it to both objectives' providers.  
    - Added the object to the shared ObjectDB (name, model 326873, the  
      de/fr/ko/ru names from Wowhead Forever).  
    - Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Open two library books to Alliance.  
    - The Apothecary's Metaphysical Primer (79095) and Ataeric: On Arcane  
      Curiosities (79096) are no longer Horde only: an Alliance character  
      saw both at Garion Wendell in Stormwind, and Wowhead Forever lists  
      79095 for both factions. The header's Garion Wendell / Owen Thadd  
      givers apply to them like the other books.  
    - Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Make the Earthen Ring Horde only.  
    - The Earthen Ring (2787) is a Horde faction in Forever: its faction  
      entry and its quartermaster Sutara Plainstalker (264078) in Mulgore  
      are now Horde only, so Alliance no longer sees them in the mini list.  
    - Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Fix] Keep open Dynamic Categories through expand-all.  
    - Expanding everything (Ctrl + Click on a header or row) no longer  
      closes a Dynamic Category or a collapsedByDefault group which was  
      opened by itself.  
    - A click which also opens the matching sub-group skips groups marked  
      collapsedByDefault, so a profession's All Recipes category no longer  
      opens in place of the profession's own content.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Make the Pouch of Violet Dust uncollectible.  
    - The toy was taken away from every collection when the Launch  
      Celebration ended, so it no longer counts as collectible.  
    - Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
