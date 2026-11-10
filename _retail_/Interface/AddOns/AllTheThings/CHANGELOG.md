# AllTheThings

## [5.4.8](https://github.com/ATTWoWAddon/AllTheThings/tree/5.4.8) (2026-11-08)
[Full Changelog](https://github.com/ATTWoWAddon/AllTheThings/compare/5.4.7...5.4.8) [Previous Releases](https://github.com/ATTWoWAddon/AllTheThings/releases)

- parse  
- Aqir Invasions: Vendor cost for 12.1.7  
- [Parser] Fixed o\_repeated for the rare case of nesting one inside another  
    [Logic] o\_repeated groups which have a specific questID defined now work properly for trackable/repeatable/saved handling  
    [DB] Made Radiant Remnant objects into o\_repeated for easier grouping & confirmed some missing coords [1 object is still elusive...]  
- [DB] Dedupe a few questID's  
    [DB] Dedupe Grand Hunts  
- [Logic] Abandon Quest link in breadcrumb warning.  
    - The breadcrumb warning printed when accepting a quest now ends with  
      a clickable [Abandon Quest] link while that quest is in the quest  
      log. The label uses the game's ABANDON\_QUEST string.  
    - Clicking it opens the game's own abandon confirmation for that  
      quest (C\_QuestLog.SetSelectedQuest + SetAbandonQuest, or  
      SelectQuestLogEntry + SetAbandonQuest on index-based quest logs),  
      then restores the previous quest log selection.  
    - Commands.lua handles the new "abandon" ATT chat link type.  
    Assisted-by: claude-opus-5-5.  
- [DB] Revised implementation of the 'Special' Legion NPCs who trigger a questID when killed  
- [Logic] Allow fallback to displayID icon if allowed in general and it would otherwise just be undefined for the specific group  
- [Docs] Clarify commit and branch guidelines.  
    * Prefer 50-character subjects with a hard limit of 72 characters.  
    * Limit every commit-body bullet item to 80 characters.  
    * Identify DB records; exact coordinates and cost quantities are optional.  
    * Prohibit force pushes to protected master, including force-with-lease.  
    Assisted-by: gpt-6.1-sol.  
- [DB] Adjusted Exploring the High Seas criteria to remove some duplication and nest properly based on Blizzard's data  
- [Data] Chunk of Boar Meat World Drops cleanup.  
    - Forever: Chunk of Boar Meat (769) keeps its original World Drops  
      coords instead of maps; every drop zone already has a coord.  
    - Standard: removed its duplicate zone-drop listings in Durotar, Dun  
      Morogh, Elwynn Forest, Loch Modan and Westfall; it lives only in  
      World Drops now.  
    - Standard World Drops: the Redridge coord (32.2, 71.0, inside Great  
      Goretusk spawns before and after Cataclysm) is shared by both  
      versions; Silverpine Forest is added as a map after 4.0.3.  
    - Standard crs: added the post-Cataclysm droppers from Wowhead retail  
      (Bellygrub, Darktusk Boar, Finn's Gambit, Mature Swine, Snoot the  
      Rooter, Wild Mature Swine). The pre-4.0.3 list already matched  
      Wowhead Classic.  
    - Rebuilt the compiled Forever, Retail and Vanilla DBs. The Retail and  
      Vanilla rebuilds also pick up earlier source changes that hadn't  
      been compiled yet.  
    Assisted-by: claude-opus-5-5.  
- [Logic] Use native Forever achievement info.  
    * Exempt Forever from the pre-Wrath quest-based achievement notice.  
    * Cover achievement ID output and notices across flavor fixtures.  
    Assisted-by: gpt-6.1-sol.  
- [Logic] Display native item binding types.  
    * Display account binding types and retain unfamiliar nonzero codes.  
    * Disambiguate internal account overrides using native item data.  
    * Cover localized labels, missing data and active-row context.  
    Assisted-by: gpt-6.1-sol.  
- [Logic] Handle incomplete owned-pet data.  
    * Scan the full journal index range for owned pets.  
    * Show noncombat pet names and tolerate missing stats or identity data.  
    * Cover journal ordering and partial pet records.  
    Assisted-by: gpt-6.1-sol.  
- [Logic] Separate quest lore and objectives.  
    * Give quest lore its own property and Information switch.  
    * Read the requested quest and restore legacy log selection.  
    * Cover both quest-text APIs and independent toggle states.  
    Assisted-by: gpt-6.1-sol.  
- [Logic] Refresh late Information controls.  
    * Reconcile late Information checkboxes and reuse their frames.  
    * Wait for settings initialization and invalidate cached tooltip data.  
    * Cover every visible switch, presets, profiles and registration timing.  
    Assisted-by: gpt-6.1-sol.  
- [Forever] Chunk of Boar Meat only in World Drops.  
    - Chunk of Boar Meat (769): World Drops entry now uses maps (Dun  
      Morogh, Durotar, Elwynn Forest, Loch Modan, Redridge Mountains,  
      Westfall, per Wowhead Forever's dropped-by) instead of coords, and  
      keeps its boar crs.  
    - Removed its duplicate zone-drop listings in Dun Morogh, Elwynn  
      Forest, Loch Modan, Westfall and Durotar. Quest objectives that use  
      it as a provider are unchanged.  
    - Rebuilt the compiled Forever DB, which also picks up the Tauren  
      exclusion on the Gloomrise quests from 9a71514324.  
    Assisted-by: claude-opus-5-5.  
- Fix Quest Objectives toggle not working properly anymore after moving it. Note: someone should probably make this not a Thing: but a TooltipSetting, but I'm too afraid to touch that particular bit  
- [Forever] Gloomrise quests exclude Tauren.  
    Mulgore's Gloomrise quests are Horde-only but not offered to Tauren,  
    per a #forever-reports player report (Tauren can't pick them up):  
    - Defending the Dead (96259)  
    - Stronger than Steel (96260)  
    - Talkin' bout Toxins, Mon (96241)  
    - A Darker Truth (96294)  
    They now use exclude(TAUREN, HORDE\_ONLY) instead of HORDE\_ONLY.  
    Assisted-by: claude-opus-5-5.  
- [Forever] HQT of the tutorial quest 96605 in Mulgore  
- [Forever] Triage: Lost City, Kobolds, Peacebloom.  
    - Stranglethorn Vale: Locating the Lost City (95770) is live. Giver  
      Kin'weelay (2519), after The Gurubashi Legends of Old (95748), from  
      a Contributor Report accepting it at 32.3, 27.9.  
    - Elwynn Forest: second coord (51.2, 40.9) for Tordrin Sternblade on  
      Shhh! We're Hunting Kobolds (91772), from a Contributor Report.  
    - Herb Gathering: Wilted Peacebloom (656160) node in the six starting  
      zones (Wowhead Forever), added as a Peacebloom (2447) provider.  
    - Rebuilt the compiled Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Logic] Import window Type selectors are now always sorted alphabetically and generated consistently  
- [Docs] Add CLAUDE.md for Claude Code.  
    * Import AGENTS.md so its contribution rules apply to Claude Code sessions.  
    * Document the repository layout and the Parser build and rebuild steps.  
    * Add the data, formatting, quest and exploration conventions.  
    * Add the timeline rules, including shared-header and HQT handling.  
    * Add the WoW Forever DB conventions.  
    Assisted-by: claude-opus-5-5.  
- [Logic] Simplify Import of global table chain  
- [Refactor] More tinsert replacements with multi-line Regex  
- [Refactor] Replaced more tinsert calls after revised Regex  
- [Refactor] Replace tinsert calls with table indexing for improved performance  
    [Logic] Fixed a couple bad replacements from earlier  
- [Refactor] Replace some simple tinsert calls with table indexing for performance improvements  
- [Refactor] Replace some simple tinsert calls with table indexing for performance improvements  
- Added McDonald's Canada promo  
    this is getting ridiculous  
- [Logic] Recognize nonbattlepet links.  
    Map nonbattlepet link IDs to speciesID so collection pet links  
    resolve through the existing species search and popout handling.  
    Assisted-by: gpt-6.1-sol.  
- [Logic] Rename shared Item class file.  
    * Rename Item.Retail.lua to Item.lua and update the TOC load path.  
    * Update related filename references in source comments.  
    Assisted-by: gpt-6.1-sol.  
- [Logic] Display item levels in tooltips.  
    * Resolve item levels through the existing API wrapper using the  
      available item link or ID.  
    * Read levels on demand so variant and player-scaled values stay current.  
    Assisted-by: gpt-6.1-sol.  
- [Logic] Hide Expansion ID before TBC.  
    Require client version 2.0 or later for Expansion ID information,  
    hiding its setting and tooltip entry on the Era family and Forever.  
    Assisted-by: gpt-6.1-sol.  
- [Forever] #forever-reports triage: Highway Robbery, Gravis Slipknot, Nightclaw title, HQTs, quivers.  
    - Desolace: Highway Robbery (79229) from the Extinguished Campfire.  
    - Alterac Mountains: Syndicate Executioner's Slicer under Gravis Slipknot.  
    - Zephras Isle: Skyseer's Vest under The Lost One; "of the Nightclaw" title (Exalted with the Nightclaw Druids); HQTs 93175 and 93458.  
    - Blackfathom Deeps: HQT 909 (completes alongside Baron Aquanis 6922).  
    - HQTs 98338 and 99582.  
    - PetDB: Arctic (280797) and Brown (280801) rabbit crates mapped to species 4180 and 5157.  
    - Common Vendor Items: Light, Medium and Small Quiver.  
    - Parser: Forever builds keep SourceIDs for Bags (quivers have appearances).  
    - Camping 101: Engineering (98287) confirmed added; Student Fodder rested XP description removed.  
    - Rebuilt Parser and compiled Forever DB.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Claude-Session: https://claude.ai/code/session\_01LyuRnjwdcL4Sgcv7Gq527s  
- [Forever] Ashenvale: Apothecary's Concoction (Apothecary Falthis) and Frostbitten Staff (Lady Vespia).  
    Reported by a player.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Claude-Session: https://claude.ai/code/session\_01LyuRnjwdcL4Sgcv7Gq527s  
- [Forever] Player reports: SM SoD drops, Thendal Watcher's Vest, Skyborne druid Moonglade chain.  
    - Scarlet Monastery: Ancestral Sword and Crusader's Mace (SoD items that  
      still drop in Forever).  
    - Zephras Isle: Thendal Watcher's Vest drops from The Lost One.  
    - Heeding the Call breadcrumbs are Night Elf (5923-5925) / Tauren  
      (5926-5928) only. The Skyborne Moonglade quests (94914, 94913) no longer  
      list them as source quests, 94913 is Windshaper Skyborne only, and Great  
      Bear Spirit accepts either Moonglade quest.  
    - Update the compiled DB.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Claude-Session: https://claude.ai/code/session\_01LyuRnjwdcL4Sgcv7Gq527s  
- [DB] Determined more Account-Wide quests  
- [Parser] Set PvP flagging back to how it was so filtering works properly  
- [Forever] SourceIDs for ammo and thrown weapons; common vendor ammo; SM SoD drops.  
    - Parser: DetermineSourceID skipped every filter from Thrown (36) up, so  
      ammo and thrown weapons never got SourceIDs. Forever's client has  
      appearances for them, so Forever builds (FOREVER preprocessor tag) now  
      keep them; other builds are unchanged. Rebuild Parser.exe.  
    - Add Common Vendor Items under Character with the vendor-sold arrows,  
      shot and throwing weapons that weren't in the DB yet.  
    - Scarlet Monastery: Silver Hand Training Hammer and Tactician's Staff  
      (SoD items that still drop in Forever).  
    - Update the compiled Forever DB.  
    Reported by players (missing appearances).  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Claude-Session: https://claude.ai/code/session\_01LyuRnjwdcL4Sgcv7Gq527s  
- [DB] Rebuilt all DBs (potentially destructive commit coming next that I want to make sure DOES NOT touch retail)  
- [Forever] Add hidden quest trigger 3366 (The Glowing Shard, completed with 6981).  
    Reported by a player.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Claude-Session: https://claude.ai/code/session\_01LyuRnjwdcL4Sgcv7Gq527s  
- [Forever] Sweep: coordinates for quest starts and newly known quest givers.  
    - Coordinates for quests started by items: A Simmering Storm, Ukor's Lost  
      Pack, Fang of Githyiss; and on the zone-drop starters Nibbled on Book and  
      Precessive Autocognition Assembly.  
    - Quest givers now known (CREATED -> ADDED): Divine Grace (Laurna  
      Morninglight, Nara Meideros, High Priest Rohan), Confounding Flash  
      (Laurna Morninglight), Where's the Key? (Zimmix Sputterspark), Call of  
      Fire (Beram Skychaser) and The Eye of Bhossca (Silverpine Dead Drop after  
      a letter from "C"). Quests moved to their giver's zone.  
    - Update the compiled DB.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Claude-Session: https://claude.ai/code/session\_01LyuRnjwdcL4Sgcv7Gq527s  
- [Forever] Camping 101: Tailoring faction banners; A Strategic Alliance is NYI.  
    - The Horde Camping 101: Tailoring quests (Durotar, Mulgore, Tirisfal)  
      rewarded the Alliance Faction Banner recipe; they now teach the Horde  
      one (1229504). The Alliance versions (Dun Morogh, Elwynn, Teldrassil)  
      used the Horde spell in lockCriteria; they now use 1263425.  
    - Move A Strategic Alliance (785), a Classic beta quest with no giver in  
      Forever, from Durotar to Never Implemented.  
    - Update the compiled DB.  
    Reported by a player.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Claude-Session: https://claude.ai/code/session\_01LyuRnjwdcL4Sgcv7Gq527s  
- [Forever] Stormy Potential: add Rezlak's Spare Knife as a reward choice.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Claude-Session: https://claude.ai/code/session\_01LyuRnjwdcL4Sgcv7Gq527s  
- [Forever] New dungeons: real map IDs, zone text areas and encounters (1.60.1.70840).  
    - The Drowned City (2970), Krol'dok Stronghold (3039), Alcaz Prison (2994),  
      Blackmaw Hold (2974) and The Shaper's Terrace (3001) replace their  
      placeholder instance IDs and get their zoneTextAreaIDs.  
    - Add their 34 DungeonEncounter entries in boss order with creature IDs  
      from Wowhead; Overseer Wrex and King Op stay commented out until their  
      creatures are known.  
    - Update the compiled DB.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Claude-Session: https://claude.ai/code/session\_01LyuRnjwdcL4Sgcv7Gq527s  
- [Forever] Bump wago files to 1.60.1.70840  
- [Forever] Call of Earth (96243) is a breadcrumb to Call of Earth (1/3).  
    - Mark the Ironforge Call of Earth as a breadcrumb (level 4, per Wowhead).  
    - Call of Earth (1/3) lists it as a source quest so ATT knows when the  
      breadcrumb can no longer be picked up.  
    - Update the compiled DB.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Claude-Session: https://claude.ai/code/session\_01LyuRnjwdcL4Sgcv7Gq527s  
- [Forever] Durotar: Hexed Pendant zone drop for A Pain in the Neck.  
    - Add Hexed Pendant (275724), dropped by Hexed Trolls and Voodoo Trolls on  
      the Echo Isles.  
    - A Pain in the Neck: Luminous Residue comes from disenchanting Hexed  
      Pendants (like Crude Wax Effigies in Elwynn).  
    - Update the compiled DB.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Claude-Session: https://claude.ai/code/session\_01LyuRnjwdcL4Sgcv7Gq527s  
- [Docs] Require PR numbers in merge subjects.  
    * Include PR numbers in merge and squash subjects within the  
      50-character limit, shortening the summary when needed.  
    * Require final-subject checks before and after merging.  
    Assisted-by: gpt-6.1-sol.  
- [Docs] Clarify commit body bullet lists.  
    - Require asterisk or hyphen bullets for multiple commit body points.  
    Assisted-by: gpt-6-luna, gpt-6.1-terra, gpt-6.1-sol.  
- [Parser] Fix locale fallback (#2741).  
    - Preserve regional overrides that differ from their inherited values.  
    - Correct debug locale cleanup and add regression coverage.  
    - Update Parser.exe.  
    Closes #2741  
    Assisted-by: gpt-6-luna, gpt-6.1-terra, gpt-6.1-sol.  
- [Logic] Gate systems by client version.  
    Gate settings, command help, imports, tooltip information and dynamic  
    categories at the introduction version of their systems.  
    Preserve Forever's Pet Battle backport and correct its native-collection  
    support tooltips. Restrict Skyriding information to Dragonflight. Keep  
    first-craft detection through recipe information when the dedicated API  
    is unavailable.  
    Validation: Lua 5.1 syntax for 15 files, profession-rank regression,  
    38 window-suffix checks, Skyriding boundaries and 60 collection-tooltip  
    cases. No in-game validation was performed.  
    Assisted-by: gpt-6.1-sol.  
- [Forever] City of Dalaran: Black Tome and Tome of Dalaran for Lyn the Ignored.  
    - Black Tome (276561): looted from the table next to Archmage Arugal in  
      Shadowfang Keep.  
    - Tome of Dalaran (275989): made from the Black Tome at the Ambermill  
      Leyline Focus; summons Lyn the Ignored on the ritual circle in the City  
      of Dalaran.  
    - Update the compiled DB.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Claude-Session: https://claude.ai/code/session\_01LyuRnjwdcL4Sgcv7Gq527s  
- [Style] Normalize C# project files.  
    - Normalize project files to UTF-8 without BOM and LF.  
    - Add matching UTF-8, LF, and two-space EditorConfig rules.  
    Assisted-by: gpt-6-luna, gpt-6.1-terra, gpt-6.1-sol.  
- [Forever] An Underrated Talent now requires A Moon-Kissed Blade.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Claude-Session: https://claude.ai/code/session\_01LyuRnjwdcL4Sgcv7Gq527s  
- [Forever] Ruins of Lordaeron: Blisterweed and Crest of Lordaeron objects.  
    - Unending Torment (4/5): Blisterweed comes from the Blisterweed object  
      (673933) behind Katrina Alliestar in the Undercity.  
    - Crest of Lordaeron: both crests come from the Crest of Lordaeron object  
      (614679); the Horde quest turns in at the Undercity, not Stormwind.  
    - Update the compiled DB.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Claude-Session: https://claude.ai/code/session\_01LyuRnjwdcL4Sgcv7Gq527s  
- [Forever] The Last Element: Essence of the Elements droppers; 3911 as an HQT.  
    - The Last Element (7201): list the Blackrock Depths droppers of Essence of  
      the Elements.  
    - Add 3911, an unused duplicate of The Last Element with no quest giver,  
      as a hidden quest trigger.  
    - Update the compiled DB.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Claude-Session: https://claude.ai/code/session\_01LyuRnjwdcL4Sgcv7Gq527s  
- [Style] Unify project file layout.  
    - Align property ordering and indentation across 11 project files.  
    - Remove excess blank lines and redundant icon item groups.  
    - Preserve application icons and existing build settings.  
    Assisted-by: gpt-6-luna, gpt-6.1-terra, gpt-6.1-sol.  
- [Forever] Add hidden quest triggers 93462 (Windshapers) and 5659 (Touch of Weakness).  
    - 93462: completed by the 'DNT Windshapers' spells, likely the Horde  
      counterpart of 93463 for The Windshapers on Zephras Isle.  
    - 5659: the never-implemented Touch of Weakness quest, likely flagged  
      alongside the Undead Priest Touch of Weakness quests.  
    - Update the compiled DB.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Claude-Session: https://claude.ai/code/session\_01LyuRnjwdcL4Sgcv7Gq527s  
- PTR: Wago Regex  
- PTR: Update Wago  
- [Forever] Old Fire-Eye now requires The Moonsilver Blade.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Claude-Session: https://claude.ai/code/session\_01LyuRnjwdcL4Sgcv7Gq527s  
- [Logic] SearchForObject is already localized in Quest module  
- [Forever] Silverpine Forest: fill in missing quest objectives; Arugal's Folly (5/5).  
    - Arugal's Folly (5/5): 6 Worgen Bits from Moonrage Bloodhowlers. Renumber  
      the chain to (1/5)-(5/5) and have Stop the Spread require part 4.  
    - Lumina Windsinger: Fenris Isle Key droppers.  
    - The Offering Stone: Note Scrap droppers.  
    - The Offering of Blood: offer blood, release and slay the Tortured Soul.  
    - A Moon-Kissed Blade: Trevan's Weapon Notes from Trevan Rol.  
    - Seeking the Kor Gem: Blackfathom Sea Witch also drops the gem.  
    - Update the compiled DB.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Claude-Session: https://claude.ai/code/session\_01LyuRnjwdcL4Sgcv7Gq527s  
- [Build] Align project platforms with x64.  
    - Align project platform names, defaults, and solution mappings with x64.  
    - Rebuild the Harvester, Classic Item Detector, and DB Compare executables as x64.  
    Assisted-by: gpt-6-luna, gpt-6.1-terra, gpt-6.1-sol.  
- [Forever] A Curious Pair now requires Diplomatic Incident.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Claude-Session: https://claude.ai/code/session\_01LyuRnjwdcL4Sgcv7Gq527s  
- [Logic] Revised how Quests which were determined as a Cost update themselves after refreshing collections (Quests as Costs still needs to be revised to match how other Costs actually work to become accurate)  
- [Build] Convert Item to SDK style.  
    - Convert Item Database Consolidator to SDK style for .NET Framework 4.8.  
    - Refresh its validated Release executable.  
    Assisted-by: gpt-6-luna, gpt-6.1-terra, gpt-6.1-sol.  
- [Build] Convert Sync to SDK style.  
    - Convert Sync Tool to SDK style for .NET Framework 4.8.  
    - Refresh the validated executable and configuration.  
    Assisted-by: gpt-6-luna, gpt-6.1-terra, gpt-6.1-sol.  
- [Build] Convert Database to SDK style.  
    - Convert the Database project to SDK style and preserve its target settings.  
    - Refresh the validated Database assembly and XML documentation.  
    Assisted-by: gpt-6-luna, gpt-6.1-terra, gpt-6.1-sol.  
- [Build] Target source tools at x64.  
    - Target the remaining source projects at x64.  
    - Refresh the three .NET 10 executables and assemblies.  
    - Preserve dependency and runtime settings.  
    Assisted-by: gpt-6-luna, gpt-6.1-terra, gpt-6.1-sol.  
- [Text] Correct names using Wowhead records.  
    Correct four object names, two Profession Liaison NPC subtitles,  
    and the Balloon spelling in a pet item comment. Preserve non-English  
    translations, identifiers, behavior, and source line endings.  
    Each of the six groups has one supporting Wowhead provider. English  
    spelling and context analysis contributes no additional provider.  
    Assisted-by: gpt-6-luna, gpt-6.1-terra, gpt-6.1-sol.  
- [Build] Exclude docs from addon packages.  
    Ignore the complete docs directory in the shared packager metadata  
    and Git archive exports, including non-Markdown documentation.  
    Assisted-by: gpt-6.1-sol.  
- [Docs] Audit deprecated APIs by WoW flavour.  
    Record all 68 public wrapper members and their underlying APIs across  
    six live client tracks and the current Retail PTR. Cite Gethe source  
    for flavour-specific deprecation, removal and retained fallbacks,  
    with Wiki as secondary evidence. Retain migration history, generated  
    calls and the rank-aware spell requirement.  
    Assisted-by: gpt-6.1-sol.  
- [Build] Upgrade Item to .NET Framework 4.8.  
    - Target Item Database Consolidator at .NET Framework 4.8.  
    - Match its startup SKU and executable to the new target.  
    - Preserve the existing Lua packages and shared runtime files.  
    Assisted-by: gpt-6-luna, gpt-6.1-terra, gpt-6.1-sol.  
- [Build] Upgrade Database to .NET Framework 4.8.  
    - Target Database at .NET Framework 4.8.  
    - Include its rebuilt shared library for the new target.  
    - Preserve the existing Lua package versions and runtime files.  
    Assisted-by: gpt-6-luna, gpt-6.1-terra, gpt-6.1-sol.  
- [Build] Upgrade Sync to .NET Framework 4.8.  
    - Target ATT Sync Tool at .NET Framework 4.8.  
    - Match its startup SKU and executable to the new target.  
    - Preserve existing Lua packages and shared runtime binaries.  
    Assisted-by: gpt-6-luna, gpt-6.1-terra, gpt-6.1-sol.  
- [Git] Ignore local CodeGraph data.  
    Ignore generated files under `.codegraph/` while keeping its `.gitignore` trackable. This hides local databases, logs, sockets, and daemon files from Git.  
    Assisted-by: gpt-6-luna, gpt-6.1-terra, gpt-6.1-sol.  
- [Forever] Add pendant sources in Dun Morogh.  
    Add Frostmane Troll Whelp (706) and Frostmane Novice (946) as sources for Iceclaw Bear Pendant (264356) in Dun Morogh.  
    Wowhead sources (Forever):  
    - https://www.wowhead.com/forever/item=264356/iceclaw-bear-pendant  
    - https://www.wowhead.com/forever/npc=706/frostmane-troll-whelp  
    - https://www.wowhead.com/forever/npc=946/frostmane-novice  
    - https://www.wowhead.com/forever/quest=94373/call-of-earth  
    Assisted-by: gpt-6-luna, gpt-6.1-terra, gpt-6.1-sol.  
- [DB] Coords for Eversong (94871)  
- [Forever] Traditions of the Bluff: incense recipe and Spread incense objective.  
    - Prepared Incense objective lists its four vendor reagents as a cost.  
    - Add the Spread incense objective at the Incense Burner on Hunter Rise.  
    - Move the crafting steps from a comment into a description.  
    - Update the compiled DB.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Claude-Session: https://claude.ai/code/session\_01LyuRnjwdcL4Sgcv7Gq527s  
- [Test] Update some test functions  
- [Logic] Quest variants are now combined dynamically and utilized directly  
- [Logic] Added GlobalVariants.DoAllCombinations to make it simpler to combine multiple variants for use within classes  
- Add hidden quest trigger for Zephras Isle  
