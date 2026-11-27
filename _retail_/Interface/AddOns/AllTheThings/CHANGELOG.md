# AllTheThings

## [5.4.19](https://github.com/ATTWoWAddon/AllTheThings/tree/5.4.19) (2026-11-25)
[Full Changelog](https://github.com/ATTWoWAddon/AllTheThings/compare/5.4.18...5.4.19) [Previous Releases](https://github.com/ATTWoWAddon/AllTheThings/releases)

- [SoD] Fix recipe skill requirements.  
    * Use the recipe item's own requirement from the client (ItemSparse) for  
      170 recipes; Wowhead's spell lists were off, some above the cap of 300.  
    * Rebuilt the Season of Discovery DB, which also compiles earlier source  
      changes.  
    Assisted-by: claude-opus-5-5.  
- [DB] Fix Classic recipe skill requirements.  
    * Use the recipe item's own requirement where only an item teaches it:  
      Alchemist Stone, Bag of Many Hides, Beer Basted Boar Ribs, Westfall  
      Stew, Goblin Rocket Boots, Cooking and First Aid (Master) in TBC, and  
      four Jewelcrafting designs in Cata and Mists.  
    * Add the level of seven Mists Way of Cooking recipes.  
    * Rebuilt Vanilla, TBC, Wrath, Cata and Mists, which also compiles  
      earlier source changes.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add the missing Forever recipe levels.  
    * 33 recipe items had no skill or level: they were still listed as  
      UNKNOWN in the profession DB, or had no entry. Move them to ITEM.  
    * Add a Forever Fishing profession file for Expert Fishing, Fishing Hut  
      and Fishing Rack.  
    * Lower five levels to the item's own requirement: Barbaric Iron Boots,  
      Golden Scale Gauntlets, Heavy Mithril Pants, Ornate Mithril Gloves and  
      Powerful Poultice.  
    * Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [DB] Fix Forever recipe skill requirements.  
    * Use the recipe item's own requirement from the client (ItemSparse) for  
      120 Forever recipes: the 116 from the issue, plus Girdle of the Dawn,  
      Golden Mantle of the Dawn, Argent Boots and Argent Shoulders.  
    * The Wowhead spell lists gave most of them a level that was too high.  
    * Rebuilt the Forever DB, which also compiles earlier source changes.  
    Fixes #2799  
    Assisted-by: claude-opus-5-5.  
- [DB] Group the Prey reward HQTs for review.  
    * Add a commented-out section for the 12 Season 2 reward HQTs: 98502 to  
      98509, and 97761 with 97763 to 97765, assumed weekly.  
    * Move 98504 into it and drop the older notes on 98507 to 98509, which  
      the reports contradict.  
    * Note the ring drop seen right after 97761.  
    * Rebuilt retail's hidden quest triggers.  
    Assisted-by: claude-opus-5-5.  
    Co-authored-by: Eremeir <20992519+Eremeir@users.noreply.github.com>  
- [DB] Make sure Slumbering Coil Curio is treated as BoP during MID  
- [DB] Add Midnight Season 2's Elite PvP sets.  
    * Venomous Gladiator's Elite section only had the weapon vendor: add the  
      nine pieces per class (117 items), like Galactic Gladiator's, with  
      their Elite appearances (bonusID 7532, appearance modifier 160).  
    * Remove those sources from the Midnight Missing DB.  
    * Rebuilt retail's PvP file, which also picks up the Arathi Basin  
      turn-in changes.  
    Assisted-by: claude-opus-5-5.  
    Co-authored-by: Eremeir <20992519+Eremeir@users.noreply.github.com>  
- Update Halls of Origination with InstanceHelper  
- Update Lost City of the Tol'Vir with InstanceHelper  
- [Symlink] Fix unrelated Also Available From rows.  
    * Popping out a header (e.g. Weapons) listed the links of every header  
      with the same ID. Only Things look at their other Sources now.  
    * Follow the source parent, so a Thing popped out of another window  
      still finds the header it belongs to.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Howling Hide to Mezzir the Howler.  
    * Howling Hide (284262) drops from Mezzir the Howler (10197) in  
      Winterspring in Forever; removed from the Missing DB.  
    Assisted-by: claude-opus-5-5.  
- [DB] Fix which AB mark turn-ins are repeatable.  
    * The repeat turn-ins give 100 reputation, the first ones 150:  
      Claiming Arathi Basin 8384, 8391, 8392, 8397 and 8398, and  
      Conquering Arathi Basin 8390 and 8440-8443 are the repeatable ones.  
    * 8393 and 8394 were wrongly marked repeatable in Forever, and 8391 and  
      8392 showed as locked after the first turn-in.  
    * Only the first-time turn-ins lock each other now.  
    * Forever, Season of Discovery and Standard, with the PvP files of  
      Forever, Vanilla and Season of Discovery rebuilt.  
    Assisted-by: claude-opus-5-5.  
- [DB] Drop Signal for Pickup as an Arcane Runes need.  
    * Arcane Runes (3449) only requires Passing the Burden (3448): a player  
      accepted it in Forever without Signal for Pickup (3451), and Wowhead  
      lists the same series for Classic and TBC.  
    * Forever, Season of Discovery and Standard.  
    Assisted-by: claude-opus-5-5.  
- [DB] List Big Zokk's oldest season first.  
    * Headers merged by a sym are filtered by the phase of the first season  
      they come from, so Brutal (TBC Phase 5) hid the earlier seasons' gear  
      on Big Zokk Torquewrench (26352) while that phase is off.  
    * Rebuilt the TBC DB.  
    Assisted-by: claude-opus-5-5.  
    Co-authored-by: milotic <al0305@hotmail.com>  
- [DB] Add The Shaper's Terrace loot in Forever.  
    * Add the boss drops (280009-280029, 280031, 280032, 280045) from  
      Wowhead's loot lists.  
    * Enable King Op (3504), now that the creature is known (261993).  
    * Add Tor'Rel to the Ravasaur Hunters encounter.  
    * Add four trash drops (287038, 287041, 287043, 287045).  
    * Set Nanaya as the source of Freya's Sigil (272028).  
    * Remove the added sources from the Missing DB.  
    Assisted-by: claude-opus-5-5.  
- [DB] Add The Shaper's Terrace entrance in Un'Goro.  
    * Add the Forever instance portal's coordinates to its entry.  
    Assisted-by: claude-opus-5-5.  
- [Maps] Find instances that only report a continent.  
    * The Shaper's Terrace reports Kalimdor as its map in WoW Forever, so  
      the Mini List showed the nearest zone (Un'Goro Crater). Check for an  
      instance before falling back to the closest map.  
    * Use the custom map of instances that have no mapID of their own.  
    * Match the instance's name before its ID, since the game's IDs can  
      belong to another instance (230 is Blackrock Depths, not Dire Maul).  
    Assisted-by: claude-opus-5-5.  
- [Forever] Fix build and bump wago files to 1.60.1.71091  
- Aqir Invasions: Update 12.1.7 Vendor related stuff  
- [Locale] Translate Information page to zhTW.  
    - Localize the new group labels and empty search message.  
    - Explain the group toggle, ATT-only display, and technical options.  
    Assisted-by: gpt-6.2-sol.  
- PTR: Parse to include changes to Locale Strings  
- [DB] Rebuild for the Information page strings.  
    * Rebuild Era, SoD, TBC, Wrath, Cata, Mists and Retail with the 18  
      INFORMATION\_* strings and pending zhTW translations.  
    * Retail also compiles the pending Aqir Research Satchel quest (97456)  
      and the Ritual Sites maps and hidden quest names.  
    Assisted-by: claude-opus-5-5.  
- [Settings] Redesign the Information page.  
    * Show the options in collapsible groups with a search box and scrolling.  
    * Group checkboxes toggle everything listed and show how many are on.  
    * Move All, Default and None to the top of the page.  
    * Explain the unclear options and mark those limited to ATT windows.  
    * Information types can pick their group with SettingsGroup.  
    * Add 18 INFORMATION\_* strings in English, with TODOs for other locales.  
    * Rebuild the Forever LocalizationDB, which also adds pending zhTW text.  
    Assisted-by: claude-opus-5-5.  
- [Tooltips] Show where quest starter items come from.  
    * List the coordinates of quest starter items before the quest giver's,  
      marked with the item's icon.  
    * Show quest starter items under Quest Giver instead of Provider(s),  
      followed by the NPC that the quest is turned in to.  
    Assisted-by: claude-opus-5-5.  
- [Tooltips] Show the nearest area on coordinates.  
    * Append the closest exploration area's name to coordinate lines.  
    * Add app.GetNearestExplorationName, indexed by map on first use.  
    * Skip exploration areas and maps without exploration data.  
    Assisted-by: claude-opus-5-5.  
- [Locale] Add zhTW for logistics and objectives.  
    - Translate the Trade Logistics and Waylaid Crates titles and descriptions.  
    - Localize the Quest Objectives checkbox and tooltip.  
    Assisted-by: gpt-6.2-sol, gpt-6.2-astra.  
- [Locale] Add zhTW labels and object names.  
    - Translate Wrath Remix, Quest Mobs, and the Zone Drops option and tooltip.  
    - Localize the Forever Craftsman's Writs title and description.  
    - Localize Scrolls objects 409496, 409711, 409717, 409731, 423897, and 423899.  
    - Flag the provisional name for object 423897.  
    Assisted-by: gpt-6.2-sol, gpt-6.2-astra.  
