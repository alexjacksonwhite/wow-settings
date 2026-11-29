# AllTheThings

## [5.4.20](https://github.com/ATTWoWAddon/AllTheThings/tree/5.4.20) (2026-11-29)
[Full Changelog](https://github.com/ATTWoWAddon/AllTheThings/compare/5.4.19...5.4.20) [Previous Releases](https://github.com/ATTWoWAddon/AllTheThings/releases)

- [DB] Rebuilt all DBs.  
- [Forever] Add hidden quest triggers.  
    - Shen'dralar: 98642, Narassin's Tome handed to Mordent Evenshade.  
    - Feralas: 82656, the SoD Wild Leather Vest [H], done with 2856.  
    - Azshara: note the Horde Pay Dirt! (91607) on HQT 90817.  
    - Pruned the new HQTs from the Missing DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Fix quest data and lockouts.  
    - Priest quests 5679, 5646 and 5644 are now Dark Sacrifice and teach  
      Dark Sacrifice (1277324) instead of Devouring Plague.  
    - Legashi Horns (86747): repeatable, Timbermaw Hold reputation.  
    - Blackmaw Pouches (96246): Ekkal's repeatable Timbermaw turn-in.  
    - James Hyal (1301) locked once Smiling Jim (1282) is done.  
    - With Wind Beneath Your Wings (79365), Horde shaman quest.  
    - End of the Dark Horde (84377), started by Head of Rend Blackhand.  
    - Farsight Guided (96830) is Horde only.  
    - Onu is meditating (960/961) lock on 949/950.  
    - Feralas: 97270, 99233 and 95555 start from items (Razza's Heart,  
      Skarr's Broken Gauntlet, Diseased Nature Staff).  
    - Pruned the sourced IDs from the Missing DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add missing world loot and rares.  
    - Upperdeck Tabard #3 (23710) on the Black Market Auction House.  
    - Moonchaser's Headdress (283545) from Razortalon in The Hinterlands.  
    - Riverglades rare Mad Marrius (257034) with his Corrupted Riverglades  
      Pendant (281657).  
    - Pruned the sourced IDs from the Missing DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add missing dungeon loot.  
    - Excavation Site: Abandoned Leggings (286986) and Unearthed Barrier  
      (286982) from their Wowhead Forever droppers.  
    - The Drowned City: Linken's Boots of Iron (271718) as a common boss  
      drop, rare Gill (264177) with Gill's Gills and Tidebound Dagger, and  
      Risen Sentry's Links (287002).  
    - The Shaper's Terrace: Recipe: Prehistoric Pulled Raptor (250183) from  
      the Ravasaurs; moved to ITEM in the cooking profession DB.  
    - Dire Maul: Greenroot Mail (18304) from Pusillin.  
    - Pruned the sourced IDs from the Missing DB.  
    Assisted-by: claude-opus-5-5.  
- [Docs] Audit WoW API wrapper contracts.  
    * Record 55 wrapper contracts across seven client tracks.  
    * Propose compatibility fixes and document Lua 5.1 reproductions.  
    Assisted-by: gpt-6.2-sol, gpt-6.2-astra.  
- Revert "[CI] Pause scheduled alpha releases."  
- [Data] Update database name comments (#2569).  
    - Update 891 item comments, including Voice Amplifying Greathelm (89280).  
    - Correct quest and NPC names, including Scuttering Beetle (NPC 205213).  
    - Update achievement names, including A Tribute to Skill (3808).  
    - Update spell names, including Basic Silkweave Robe (186799).  
    - Correct names for currency 738 and the Alarm-o-Dog pet (2533).  
    Assisted-by: gpt-6.2-sol, gpt-6.1-terra, gpt-6-luna, gpt-6.2-astra.  
- [Refactor] Add JSON backend selection (#1795).  
    - Default to MiniJSON on .NET Framework and System.Text.Json on modern .NET.  
    - Add Newtonsoft.Json and let AttJsonBackend select any backend at build time.  
    - Preserve mutable Parser values and AssetDB's sorted, unique numeric IDs.  
    - Keep the startup notice, embedded MIT license, and Database API for MiniJSON.  
    - Test all three backends on Windows and ship six default x64 assemblies.  
    Assisted-by: gpt-6.2-astra, gpt-6.2-sol, gpt-6.1-terra, gpt-6-luna.  
- [Docs] Refresh the deprecated API audit.  
    * Update the master baseline and Gethe client evidence.  
    * Record the Information page template and remaining SoD call sites.  
    * Clarify spell rank handling and repair historical source links.  
    Assisted-by: gpt-6.2-sol, gpt-6.2-astra.  
- [Forever] All quest of Rezlak are factionless Close #2804  
- [Docs] Format model names in Markdown.  
    Use inline code for model names in pull request and issue disclosures.  
    Assisted-by: gpt-6.2-sol, gpt-6-luna.  
- Kalimdor/Thousand Needles: Update lockCriteria for quests Get the Gnomes/Goblins Drunk (Ref #2771)  
- Kalimdor/Thousand Needles: Update lockCriteria for quests Get the Gnomes/Goblins Drunk (Closes #2771)  
- [Tests] Repair Information settings suite.  
    * Rebuild the fixture around actual options page frames and hooks.  
    * Verify grouped checkbox layout, refresh, presets, and profile overrides.  
    * Exercise tooltip modifier gates, including Forever retained NPC overrides.  
    Assisted-by: GPT-6, gpt-6.2-astra, gpt-6-luna.  
- Events/Aqir Invasions: Mini-List  
- [Parser] Keep the highest u on merge ties (#2809)  
    * [Parser] Sort tied post-process merges by content.  
    - Objects queued for a post-process merge with the same type and key  
      (e.g. crit 34637, cloned from both copies of achievement 6848) were  
      added in parallel-processing order and sorted with an unstable sort,  
      so the last merge, and its 'u', changed between parses.  
    - DataComparer now breaks those ties by the objects' own scalar fields  
      (and lists of scalars), so the merge order is the same every parse.  
    - Two retail parses give identical output; with the same source the  
      output matches master's Parser.exe on a run where it chose u=3.  
    Co-authored-by: Exodius <Exodius@users.noreply.github.com>  
    Assisted-by: claude-opus-5-5.  
    * [Parser] Warn on tied merges and keep the highest u.  
    - Replaces the content-based tie-breaker: ties in DataComparer now sort  
      by 'u' only, lowest first, so the most accessible value merges last.  
    - Logs a warning once per tie whose copies differ in 'u' (the same  
      Thing Sourced in two places with differing availability).  
    - Retail: two parses identical; one warning, crit 34637 (ach 6848),  
      which keeps u=3.  
    Co-authored-by: ImUnicke <imunicke+github@gmail.com>  
    Co-authored-by: Exodius <Exodius@users.noreply.github.com>  
    Assisted-by: claude-opus-5-5.  
    ---------  
    Co-authored-by: Crieve <dylanfortune@live.com>  
    Co-authored-by: ImUnicke <imunicke+github@gmail.com>  
- Update Deep Winter Toque availability  
- Update Temple of the Jade Serpent with InstanceHelper  
- Update Stormstout Brewery with InstanceHelper  
- Update Siege of Niuzao Temple with InstanceHelper  
- Update Shado-Pan Monastery with InstanceHelper  
- Update Mogu'shan Palace with InstanceHelper  
- Update Gate of the Setting Sun with InstanceHelper  
- Update The Steamvault with InstanceHelper  
- Update The Slave Pens with InstanceHelper  
- Update The Shattered Halls with InstanceHelper  
- Update The Mechanar with InstanceHelper  
- Update The Botanica with InstanceHelper  
- Update The Blood Furnace with InstanceHelper  
- Update The Black Morass with InstanceHelper  
- Update The Arcatraz with InstanceHelper  
- Update Shadow Labyrinth with InstanceHelper  
- Update Sethekk Halls with InstanceHelper  
- Update Old Hillsbrad Foothills with InstanceHelper  
- Update Mana Tombs with InstanceHelper  
- Update Scarlet Halls with InstanceHelper  
- [Forever] Add the Ras Frostwhisper kill HQT.  
    - Scholomance: hidden quest 83976 completes when Ras Frostwhisper dies  
      (from a Contributor Report).  
    - Remove 83976 from the Missing DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Cap Thorium Brotherhood at Honored.  
    - Lokhtos Darkbargainer isn't in Forever yet, so Honored (from the  
      Searing Gorge repeatables) is the highest reachable standing; the  
      faction now completes there and says so in its description.  
    - Compiled the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Immol'thar and Tortheldrin kill HQTs.  
    - Quests 83969 and 83970 complete when killing Immol'thar and Prince  
      Tortheldrin in Dire Maul (Contributor Reports in the "sammy post"  
      thread); added them as hidden quest triggers.  
    - Removed them from the Missing DB.  
    - Compiled the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add two more Dire Maul kill HQTs.  
    - Quests 83966 and 83968 complete when killing Magister Kalendris and  
      Illyanna Ravenoak in Dire Maul (Contributor Reports in the "sammy  
      post" thread); added them as hidden quest triggers.  
    - Removed them from the Missing DB.  
    - Compiled the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Build] Refresh tools with shared MiniJSON.  
    - Rebuild the five Windows x64 tools with the shared MiniJSON backend.  
    - Ship Database.dll with the same MiniJSON source and embedded MIT notice.  
    - Print the MiniJSON attribution when each command-line tool starts.  
    Assisted-by: gpt-6.2-astra, gpt-6.2-sol, gpt-6.1-terra, gpt-6-luna.  
- [DB] Add Blackened Defias Boots to Timewalking DM.  
    - Blackened Defias Boots (10402) drop from trash in Timewalking  
      Deadmines (#retail-errors report, Wowhead comment from Oct 2024);  
      added them under the instance's Zone Drops. The Classic copy stays  
      removed in 4.0.3.  
    - Compiled the retail DB.  
    Assisted-by: claude-opus-5-5.  
    Co-authored-by: Eremeir <20992519+Eremeir@users.noreply.github.com>  
- [Refactor] Share MiniJSON across tools (#1849).  
    * Compile one unchanged MiniJSON source into all six contributor projects.  
    * Add IJsonBackend so tools can select the JSON backend at construction.  
    * Preserve Parser sequence handling and mask g and \_\_parent in debug JSON.  
    * Print one attribution line in five tools and embed the MIT license in all six.  
    * Verify stdout, stderr, embedded license bytes and generated Lua in Windows CI.  
    Assisted-by: gpt-6.2-astra, gpt-6.2-sol, gpt-6.1-terra, gpt-6-luna.  
- [Forever] Hide Lokhtos's quests until he's in BRD.  
    - Commented out the Favor Amongst the Brotherhood quests (6642-6646):  
      their giver Lokhtos Darkbargainer isn't in Blackrock Depths in  
      Forever yet (reported in #forever-reports). His vendor list was  
      already commented out until confirmed.  
    - Compiled the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add the Tendris Warpwood kill HQT.  
    - Quest 83965 completes when killing Tendris Warpwood in Dire Maul  
      (Contributor Report in the "sammy post" thread); added it as a hidden  
      quest trigger.  
    - Removed it from the Missing DB.  
    - Compiled the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Tabard of Frost to the Black Market.  
    - Tabard of Frost (23709) was seen on the Black Market Auction House  
      (screenshot in the "sammy post" thread); added it under Tabards.  
    - Removed it from the Missing DB.  
    - Compiled the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- The Hunter's Path breadcrumb that was in Teldrassil has been moved to Darkshore in Forever  
- [Fix] Fix the debug JSON config separator.  
    - Restore the missing separator between currencyID and decorID.  
    - Keep the shared debug config parseable by System.Text.Json.  
    Assisted-by: gpt-6.2-astra, gpt-6.2-sol, gpt-6-luna.  
- [Forever] Source the Pay Dirt! quests in Azshara.  
    - Pay Dirt! (90813 [A], 91607 [H]) start from the Humongous Crystal  
      (243203 [A], 246888 [H]), which drops from Cliff Breakers, Cliff  
      Thunderers and Cliff Walkers; added both crystals to Zone Drops.  
    - Added HQT 90817, completed together with 90813, reported in  
      #forever-reports.  
    - Removed them from the Missing DB.  
    - Compiled the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Trading post] Remove the outdated note of Gill'el and the TWW promo  
- [Forever] Add the rare Needletooth to Arathi Highlands.  
    - Needletooth (217836), a Forever-new rare in Arathi Highlands, drops  
      Needletooth's Needletooth (282703), reported in #forever-reports.  
    - Removed 282703 from the Missing DB.  
    - Compiled the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Logic] Don't chain 'sharedDescription' through 'sourceIgnored' hierarchy  
- [Pilgrim Bounty] Suppressing a coordinate report due to character phasing in Undercity  
- [DB] Add Nida Winterhoof's flowers in Thunder Bluff.  
    * Nida Winterhoof <Herbalism Supplies> (3014) in Thunder Bluff, in  
      Standard and SoD, Horde only, selling her six flowers and roses.  
    * Forever already had her; add the same flowers there.  
    * Rebuild the zones of every flavour.  
    Assisted-by: claude-opus-5-5.  
    Co-authored-by: milotic <al0305@hotmail.com>  
- [Forever] Add Pattern: Phoenix Bindings to Desolace.  
    - Pattern: Phoenix Bindings (211247) drops from Burning Blade Augur (4663)  
    - Map it to Phoenix Bindings (428424) in the tailoring profession DB  
    - Prune 211247 from the Missing DB; compiled the Forever DB  
    Assisted-by: claude-opus-5-5.  
- [Vanilla/SoD/Forever] Moved Eye of Burning Shadow to zone drops  
- [Forever] Make Economic Warfare (Gelkis) repeatable.  
    - Economic Warfare (92812) can be turned in again (in-game report in  
      #forever-reports); marked repeatable.  
    - Both Economic Warfare quests (92811, 92812) ask for 5 Carved Centaur  
      Totems (254432) per Wowhead Forever; added the objective.  
    - Compiled the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add the Wilted Lashling to the Regurgitated Seed Pod.  
    - The Regurgitated Seed Pod (249900) from Feeding Time! (92067) in  
      Blackmaw Hold contains the Wilted Lashling Bud (249898), reported  
      in #forever-reports.  
    - PetDB: Wilted Lashling Bud teaches species 5202 (its item spell  
      1250016 is the species' summon spell in BattlePetSpecies).  
    - Compiled the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add the Moontouched Wanderer to Blackmaw Hold.  
    - Moontouched Wanderer (269104), a rare in Blackmaw Hold, drops the  
      Claymore of Two Moons (280080) and Lunarlight Robe (280079).  
    - Removed both from the Missing Transmog list.  
    - Compiled the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Mark three unseen Riverglades quests created.  
    - Magic Over Might (96028), Might Over Magic (96027) and Twilight  
      Scouting Report (95181) have no giver on Wowhead Forever and no  
      completions on Data for Azeroth; hidden as CREATED\_1\_60\_1 until  
      someone reports one in game.  
    - Compiled the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Mark the old Desolace Khan quests removed.  
    - Khan Jehn (1374), Khan Shaka (1375) and Khan Hratha (1380, 1381) are  
      no longer offered in Forever. Ongeku's series on Wowhead Forever goes  
      on to Valley of Bones, and Khan Hratha (96222), Khan Jehn (93128,  
      93196) replace them; 96222 keeps 1380/1381's rewards.  
    - Reported in #forever-reports with an in-game screenshot.  
    - Compiled the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add the Silithid Sinew Crossbow to Qirot.  
    - Qirot (5350) in Feralas drops the Silithid Sinew Crossbow (284859),  
      new in Forever (in-game screenshot in #forever-reports).  
    - Removed it from the Missing Transmog list.  
    - Compiled the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Professions] Shorten the dye pigment recipe timelines.  
    - The 20 Alchemy and Inscription Dye Pigment recipes now carry only  
      REMOVED\_12\_1\_0 and inherit ADDED\_11\_2\_7 from their DECOR header.  
    - The headers are unchanged: Alchemy's DECOR headers merge in  
      CLASSIC\_ALCHEMY with other decor recipes.  
    - The compiled retail database is unchanged.  
    Co-authored-by: Exodius <Exodius@users.noreply.github.com>  
    Assisted-by: claude-opus-5-5.  
- [CI] Pause scheduled alpha releases.  
    - Pause both alpha cron schedules while keeping manual alpha builds.  
    - Keep tag-triggered releases unchanged and update the README.  
    Assisted-by: GPT-6.2-Sol.  
- Fix a few reported errors  
- Update The Underbog with InstanceHelper  
- Update Zil'Aman with InstanceHelper  
- Update Blackrock Caverns with InstanceHelper  
- Update Zul'Gurub with InstanceHelper  
- [Anniversary] Fix the removed flags on BRD cache contents.  
    - SYM\_ALL\_BRD\_DROPS copied the 102 items from the Blackrock Depths  
      vendor, which was removed in 11.0.7, so every item showed as removed.  
    - It now takes the boss drops of the event difficulty (116) instead,  
      leaving out the zone drops and the Timewarped Ironforge Blueprints.  
      That gives the same 102 items without the removed state.  
    Assisted-by: claude-opus-5-5.  
    Co-authored-by: Eremeir <20992519+Eremeir@users.noreply.github.com>  
- [DB] Move Festive Eve to 12.1.7 in the PetDB.  
    - Festive Eve (252199) is first obtainable from the December 2026  
      Trading Post, so it moves from the 11.2.5 NYI list to 12.1.7.  
    - No compiled changes.  
    Assisted-by: claude-opus-5-5.  
    Co-authored-by: Eremeir <20992519+Eremeir@users.noreply.github.com>  
- [Trading Post] Add the December 2026 Trading Post.  
    - Brrrgl (229366) and Festive Eve (252199), 250 Trader's Tender each.  
    - Ensemble: Ice-Walker's Guise of the Wight (284016) for 700 and  
      Ensemble: The Seafarer's Winter Collection (249745) for 600.  
    - December starts with 12.1.7, which ends November.  
    - Remove the December items from NYI and Unsorted.  
    - Rebuild the retail NeverImplemented, TradingPost and Unsorted categories.  
    Assisted-by: claude-opus-5-5.  
    Co-authored-by: Eremeir <20992519+Eremeir@users.noreply.github.com>  
- [Professions] Mark the dye pigments as removed.  
    - The ten dye pigments and their Alchemy and Inscription recipes were  
      removed in 12.1.0, when housing dyes replaced them.  
    - All 20 recipes are gone from the 12.1.5 SkillLineAbility data.  
    - Rebuild the retail Craftables and Zones categories.  
    Assisted-by: claude-opus-5-5.  
    Co-authored-by: Eremeir <20992519+Eremeir@users.noreply.github.com>  
- [DB] Fix the factions of The Star, the Hand and the Heart.  
    - Quest 735 (Gerrig Bonegrip, Ironforge) is Alliance only.  
    - Quest 736 (Keeper Bel'dugur, Undercity) is Horde only.  
    - Rebuild the Forever Zones category.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Doomhowl's daily trigger to Forever.  
    - Add hidden trigger 83951 (Urok Doomhowl, 10584).  
    - List it under Blackrock Spire on Tarnished Undermine Real.  
    - Remove 83951 from the Missing DB and rebuild the category.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Halycon's daily trigger to Forever.  
    - Add hidden trigger 83953 (Halycon, 10220).  
    - List it under Blackrock Spire on Tarnished Undermine Real.  
    - Remove 83953 from the Missing DB and rebuild the category.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Bump wago files to 1.60.1.71139  
- [DB] Add Vosh'gajin's daily trigger to Forever.  
    - Add hidden trigger 83948 (Shadow Hunter Vosh'gajin, 9236).  
    - List it under Blackrock Spire on Tarnished Undermine Real.  
    - Remove 83948 from the Missing DB and rebuild the category.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Voone's daily trigger to Forever.  
    - Add hidden trigger 83949 (War Master Voone, 9237).  
    - List it under Blackrock Spire on Tarnished Undermine Real.  
    - Remove 83949 from the Missing DB and rebuild the category.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Moved Dull Storm Orb to zone drops  
- [DB] Add Phalanx's daily trigger to Forever.  
    - Add hidden trigger 83941 (Phalanx, 9502).  
    - List it under Blackrock Depths on Tarnished Undermine Real.  
    - Remove 83941 from the Missing DB and rebuild the category.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Blackbreath's daily trigger to Forever.  
    - Add hidden trigger 83944 (Hurley Blackbreath, 9537).  
    - List it under Blackrock Depths on Tarnished Undermine Real.  
    - Remove 83944 from the Missing DB and rebuild the category.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Argelmach's daily trigger to Forever.  
    - Add hidden trigger 83942 (Golem Lord Argelmach, 8983).  
    - List it under Blackrock Depths on Tarnished Undermine Real.  
    - Remove 83942 from the Missing DB and rebuild the category.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Angerforge's trigger to Forever.  
    - Add hidden trigger 83943 (General Angerforge, 9033) to Blackrock Depths.  
    - Remove 83943 and the sourced 83947, 83950, 83952 and 83954 from the  
      Missing DB, and rebuild the category.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Balnazzar's daily trigger to Forever.  
    - Add hidden trigger 83992 (Balnazzar, 10813) to Stratholme.  
    - Remove 83992 from the Missing DB and rebuild the category.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Galford's daily trigger to Forever.  
    - Add hidden trigger 83991 (Archivist Galford, 10811) to Stratholme.  
    - Remove 83991 from the Missing DB and rebuild the category.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Willey's daily trigger to Forever.  
    - Add hidden trigger 83990 (Cannon Master Willey, 10997) to Stratholme.  
    - Remove 83990 from the Missing DB and rebuild the category.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Fineous Darkvire's trigger to Forever.  
    - Add hidden trigger 83946 (Fineous Darkvire, 9056) to Blackrock Depths.  
    - Remove 83946 from the Missing DB and rebuild the category.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add two dungeon daily triggers to Forever.  
    - Add hidden trigger 83988 (Malor the Zealous, 11032) to Stratholme.  
    - Add 83940 (Lord Incendius, 9017) to Blackrock Depths.  
    - Remove both from the Missing DB and rebuild the category.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Ghrawt to Razor Hill.  
    * Ghrawt <Bowyer> (3165) in Razor Hill, Durotar, in Forever, SoD and  
      Standard, Horde only, selling his two recurve bows.  
    * Forever also lists his Medium and Small Quiver.  
    * Rebuild the zones of every flavour.  
    Assisted-by: claude-opus-5-5.  
    Co-authored-by: milotic <al0305@hotmail.com>  
- [DB] Add Bael'Gar's daily trigger to Forever.  
    - Add hidden trigger 83945 (Bael'Gar, 9016) to Blackrock Depths.  
    - Remove 83945 from the Missing DB and rebuild the category.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Timmy the Cruel's trigger to Forever.  
    - Add hidden trigger 83987 (Timmy the Cruel, 10808) to Stratholme.  
    - Remove 83987 from the Missing DB and rebuild the category.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Ezra Grimm's daily trigger to Forever.  
    - Add hidden trigger 83984 (Ezra Grimm, 11058) to Stratholme.  
    - Remove 83984 from the Missing DB and rebuild the category.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add The Unforgiven's trigger to Forever.  
    - Add hidden trigger 83985 (The Unforgiven, 10516) to Stratholme.  
    - Remove 83985 from the Missing DB and rebuild the category.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Rivendare's daily trigger to Forever.  
    - Add hidden trigger 83998 (Baron Rivendare, 10440) to Stratholme.  
    - Remove 83998 from the Missing DB and rebuild the category.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Ramstein's daily trigger to Forever.  
    - Add hidden trigger 83997 (Ramstein the Gorger, 10439) to Stratholme.  
    - Remove 83997 from the Missing DB and rebuild the category.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Maleki's daily trigger to Forever.  
    - Add hidden trigger 83995 (Maleki the Pallid, 10438) to Stratholme.  
    - Remove 83995 from the Missing DB and rebuild the category.  
    Assisted-by: claude-opus-5-5.  
- [Promotions] Add the Seafoam Grrgle Twitch drop.  
    - Cuddly Seafoam Grrgle (263241) moves from NYI Decor to the Midnight  
      Seasonal Promotions (Twitch drop, Dec. 1-29, 2026, with 12.1.7).  
    - Rebuild the retail NeverImplemented category.  
    Assisted-by: claude-opus-5-5.  
    Co-authored-by: Eremeir <20992519+Eremeir@users.noreply.github.com>  
- [DB] Add Anastari's daily trigger to Forever.  
    - Add hidden trigger 83996 (Baroness Anastari, 10436) to Stratholme.  
    - Remove 83996 from the Missing DB and rebuild the category.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Nerub'enkan's daily trigger to Forever.  
    - Add hidden trigger 83994 (Nerub'enkan, 10437) under Stratholme.  
    - Remove 83994 from the Missing DB and rebuild the category.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add a Stratholme daily trigger to Forever.  
    - Add hidden trigger 83993 (Magistrate Barthilas, 10435).  
    - List it under Stratholme on Tarnished Undermine Real.  
    - Remove 83993 from the Missing DB and rebuild the category.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add the faction to four Forever quests.  
    - Make A Donation of Runecloth (99194) Alliance only.  
    - Make The Grand Alliance (91882) Alliance only.  
    - Make Sisters In Duty (98096) and More Work? (90750) Alliance only.  
    - Remove sourced quests from the Missing DB and rebuild the zones.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Ghostfang Alpha to Forever Beast Training.  
    - Ghostfang Alpha (249225) teaches Bite (17261) and Furious Howl (24597).  
    - Rebuild the Forever character database.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add factions to three Forever quests.  
    - The Great Masquerade (99435) is Alliance only.  
    - A Quick Craft is Alliance only (95818) and Horde only (95821).  
    - Rebuild the Forever zones database.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Blackmaw Hold dailies, quest and items.  
    - Add the daily boss triggers 96191-96197 to Tarnished Undermine Real.  
    - Add Feeding Time! (92067), given by Flesh-Eating Lasher (249717).  
    - Add Fel-Tainted Flesh (249695) and Regurgitated Seed Pod (249900).  
    - Add Satyr's Touch (287036) as a zone drop.  
    - Remove the sourced entries and quest 99435 from the Missing DB files.  
    - Rebuild the affected Forever database categories.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Alyx as the giver of nine Anniversary quests.  
    * Alyx (232405) also offers Lost and Busy (84143), Secret in the Sands  
      (85475), Torn Dreams (83832), Nola's Last Wish (84435), A Legacy of  
      Destruction (84932), A Bird's Tale (84923), Pet Pursuit (84506), Lost  
      and... Found? (85477) and Not Ready on Set (84985), from a screenshot.  
    * Rebuilt retail's Holidays file.  
    Assisted-by: claude-opus-5-5.  
    Co-authored-by: milotic <al0305@hotmail.com>  
