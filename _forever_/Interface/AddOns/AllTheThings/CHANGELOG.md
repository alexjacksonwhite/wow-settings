# AllTheThings

## [5.5.11](https://github.com/ATTWoWAddon/AllTheThings/tree/5.5.11) (2026-12-22)
[Full Changelog](https://github.com/ATTWoWAddon/AllTheThings/compare/5.5.10...5.5.11) [Previous Releases](https://github.com/ATTWoWAddon/AllTheThings/releases)

- [Pets] Fix other-faction levels and copy limits.  
    - Max Level & Rare: the game doesn't tell the level of pets locked to the  
      other faction (Horde Fanatic, Moonkin Hatchling...), so they always  
      showed 0/1. Counts are now remembered account-wide by a character who  
      can read them. Until one has, such pets only count copies.  
    - Max Copies: Timbered Sky Snakelet (4684), Hopeflutter (4811) and  
      Doomfeathers (4812) can only be owned once, although the game says 3.  
    - Max Copies: pets which aren't owned yet show 0/1 or 0/3.  
    - Extend tests/battle-pet-progression.lua with all three.  
    Assisted-by: claude-opus-5-6.  
- [Forever] Remove Harlown Darkweave's pattern.  
    - Harlown Darkweave (6731) no longer sells Pattern: Herbalist's Gloves  
      (7361) in Forever: it only drops from Shadethicket Raincaller (3783).  
    Source: https://www.wowhead.com/forever/item=7361  
    Source: https://www.wowhead.com/forever/npc=6731  
    Assisted-by: claude-opus-5-6.  
- [Forever] Add the Herbalist's Gloves pattern drop.  
    - Pattern: Herbalist's Gloves (7361) drops from Shadethicket Raincaller  
      (3783) in Ashenvale.  
    - Add a TODO to confirm that Harlown Darkweave (6731) still sells it.  
    Source: https://www.wowhead.com/forever/item=7361  
    Source: https://www.wowhead.com/forever/npc=3783  
    Assisted-by: claude-opus-5-6.  
- [Fix] Make Buy All match the Auctions list.  
    - Learned appearances that are still needed as a cost are listed under  
      Miscellaneous instead of Appearances, unless completed Things show.  
    - Remember vendor prices once seen, so items don't leave the list when  
      the game drops them from its cache.  
    - Buy All waits as long as vendor prices keep arriving (it stopped after  
      10 seconds) and no longer depends on the last window refresh.  
    - Buy All includes items priced low enough without a vendor price.  
    Assisted-by: claude-opus-5-6.  
- [Locale] Unify the zhTW Twilight vendor title.  
    - Use 黑曜石碎魂交易商 for Protocol Twilight NPCs 241467 and 241468.  
    - Remove the MoP override for the shared Obsidian Fragment Exchange header.  
    - See https://www.wowhead.com/cata/tw/npc=241468  
    Assisted-by: GPT-6.  
- [Forever] Fix the shaman Call of Fire races.  
    * Call of Fire (2983, 1522-1527) and Fire Sapta (1464) are for Orc, Tauren  
      and Troll shamans; Skyborne have their own chain on Zephras Isle.  
    * Call of Fire (2984), Call of Earth (1519-1521) and Earth Sapta (1462) in  
      Mulgore are for Orc and Tauren shamans.  
    * Move the Skyborne breadcrumb Call of Fire (98517) to Zephras Isle with all  
      of its givers, and link it to Call of Fire (97243).  
    * Add Aarnor Galestrike and the provided torch to Call of Fire (97243).  
    * Add the Totem of Charged Flames (263412) to 1527 and 97257.  
    Assisted-by: claude-opus-5-6.  
- [Forever] Fill in the Hyjal Summit boss loot.  
    * Added 29 newly seen boss drops, as listed on Wowhead and in a player  
      report, including Direclaw Greaves (278459), Grovemender's Cinch  
      (278392), Wild God's Favor (278487) and Bracers of Borrowed Power  
      (280211).  
    * Nythus the Dreambound: loot comes from the Dreambound Cache (673725).  
      Band of the Bound Wyrm (278395) and Secare'alas (278461) have been  
      seen, so they are no longer hidden.  
    * Dreamless Sky Epaulets (278441) moved from Gharalis to Nythus.  
    * Basaltus' Seal (278269) and Phantom Commander Cloak (278259) moved  
      from the Council of Thorns to the Time-Lost Battalion.  
    * Council of Thorns: added Mave Whisperwind (250085).  
    * Pruned the Missing DB and rebuilt the Forever database.  
    Assisted-by: claude-opus-5-6.  
- [Forever] Add newly seen Hyjal Summit drops.  
    * Added the toy Gift of Cenarius (279519) to the trash drops.  
    * These boss drops have been seen now, so they are no longer hidden as  
      never available: Convergence Plate (278500), Moonsplitter Cord  
      (278308), Crown of Vigilance (278451), Yjn'raathma (278224),  
      Shriekstep Slippers (278463) and Sorlandris (278477).  
    * Pruned the toy from the Missing DB, named it in the Toy DB and  
      rebuilt the Forever database.  
    Assisted-by: claude-opus-5-6.  
- [Forever] Link the Hyjal armor crafting quests.  
    * Friendly Advice (96344) now follows Skill Issue (96351), and the note  
      about 300 skill moved to Skill Issue, where it is needed to turn in.  
    * Added the next step, Honorable Mentions (96366).  
    * Pruned 96366 from the Missing DB and rebuilt the Forever database.  
    Assisted-by: claude-opus-5-6.  
- [Forever] Fix Guardians of Hyjal quest limits.  
    * Skill Issue (96351) and A Useful Concoction (96404) are no longer  
      Horde only; Wowhead lists both for both factions.  
    * Both now require Friendly with the Guardians of Hyjal, as do Choice  
      Ammunition (96414), Dust to Dust (96422) and Friendly Advice (96344).  
    * Rebuilt the Forever database.  
    Assisted-by: claude-opus-5-6.  
- [Forever] Add the Flask of Natural recipes.  
    * List the Accuracy, Aggression, Precision and Swiftness recipes as rewards  
      of A Useful Concoction (96404)  
    * Add their hidden quest triggers (96396-96399), completed by learning each  
      recipe (ItemEffect and SpellEffect, build 1.60.1.71619)  
    * Move the recipes to the sourced part of Alchemy and add their reagents  
    * Remove these items and quests from the Missing DB  
    Assisted-by: claude-opus-5-6.  
- [Forever] Add rewards of Loren Ravenlock's quests.  
    * Add 40 class armor rewards listed on Wowhead (NPC 268044) to Blood Pact,  
      Heart of Flesh, Heart of Stone, The Eyes of the Spire, The Path of Frost  
      and The Weight of the World  
    * Add Spiritcaller Greaves (280945) to The Path of Frost (Harbinger), from  
      a player's report  
    * Remove these items from the Missing DB  
    Assisted-by: claude-opus-5-6.  
- [DB] Merge combined item costs into master.  
    * Give items made by combining other items those parts as their cost  
    * Don't repeat a cost on objectives or below the group which already has it  
    * List treasure keys next to their treasure instead of inside of it  
    * Rebuild every flavour, which also brings in the data changes made on  
      master since the last rebuild  
    Assisted-by: claude-opus-5-6.  
- [DB] Fix Dornogal profession table coords.  
    * Give the tables of the 7 Dornogal Crafting Orders quests their coords in  
      the city instead of on the Isle of Dorn map, so using them isn't reported  
    * Alchemy, Blacksmithing, Engineering, Inscription, Jewelcrafting and  
      Leatherworking come from Contributor Reports  
    * Tailoring had no report: its Isle of Dorn coord is converted to the city map  
    Assisted-by: claude-opus-5-6.  
- [Settings] Add a toggle for popout totals.  
    * Add "Show Total Cost & Reagents" to the Interface settings, on by default  
    * Hide both headers in popouts while it is off, also in open ones  
    * Skip the scans behind the headers while they are hidden  
    * Add the texts for every locale and rebuild the Forever ones  
    * Add a test for the setting  
    Assisted-by: claude-opus-5-6.  
- [Docs] Allow official sites for names and titles.  
    - Accept official sites for brand names, collaboration event names, and titles.  
    - Require direct links showing the name or title in the relevant language.  
    - Document the exception in PR and issue guidance and keep other rules intact.  
    Assisted-by: GPT-6.  
- [Forever] Add the giver of Legashi Horns.  
    - Ekkal (235903) offers Legashi Horns (86747) in Azshara, from a  
      Contributor Report.  
    - Rebuild the Forever database.  
    Assisted-by: claude-opus-5-6.  
- [Forever] Move unused PvP achievements to NYI.  
    - Move the second copies of the PvP Legacy achievements (64021-64029,  
      64031-64033) from PvP to Never Implemented.  
    - Data for Azeroth shows no player with any of them, while most first  
      copies (62041-62049, 63340-63342) have been earned.  
    - Rebuild the Forever database.  
    Assisted-by: claude-opus-5-6.  
- [Forever] Fix factions of the PvP achievements.  
    - Rank 3 to 14 (62041-62045), Field of Honor (63340-63342) and Master of  
      Darkspear Islands (62049) are no longer limited to one faction.  
    - Hide their second copies (64021-64029, 64031-64033) until someone earns  
      one: same requirements, and the client marks both for both factions.  
    - Rebuild the Forever database.  
    Assisted-by: claude-opus-5-6.  
- [Forever] Add coords for the Sin'dorei Tome quests.  
    - Add the giver's coordinate to Seals of the Sin'dorei (91497), An  
      Explosive Gambit (91500) and Sin'dorei Tome of Summoning (91538).  
    - Betrayed (3505): the objective comments now say 6 kills instead of 10.  
    - Rebuild the Forever database.  
    Assisted-by: claude-opus-5-6.  
- [Docs] Accept Wago DB2 as a data source.  
    - List Wago DB2 alongside the other sources for ATT data changes.  
    - Specify the table, record ID, build, and locale for localized data.  
    - Update the PR and issue templates to include direct Wago links.  
    Assisted-by: GPT-6.  
- [Settings] Show ammo by default, add Thrown filter.  
    - Hunters, Rogues and Warriors have Ammo on by default before Cataclysm.  
    - List Thrown with the weapon filters before Mists of Pandaria.  
    - Rebuild Forever, Vanilla, Season of Discovery, TBC and Wrath; this also  
      compiles the texts for once-per-account quests and the Rare macro.  
    Assisted-by: claude-opus-5-6.  
- [Settings] Add Ammo and Bag appearance filters.  
    - List both under Other on the Filters page's appearances section.  
    - Offer Ammo only before Cataclysm, which removed it.  
    - Skip filters missing from EquipmentFilters, as Artifacts did by itself.  
    Assisted-by: claude-opus-5-6.  
- [UI] Stop looping over EmptyTable in waypoints.  
    - Check for a table before each loop instead of looping over an empty one.  
    - Covers the TomTom waypoint checks and the nested search for coordinates.  
    Assisted-by: claude-opus-5-6.  
- [UI] Localize type in Waypoints.lua.  
    - The TomTom waypoint checks now use a local instead of the global.  
    Assisted-by: claude-opus-5-6.  
- [UI] Skip non-table TomTom waypoint entries (#2886)  
    Removing completed waypoints reads TomTom.waypoints as if every value were TomTom's per-map table. On WoW Forever, where addons can stand in for TomTom, one of the values was a number:  
    src/UI/Waypoints.lua:455: bad argument #1 to 'pairs' (table expected, got number)  
    Both loops over TomTom.waypoints now read tables only. Nothing changes with TomTom itself.  
    Reproduced and checked with this file in Lua 5.1 outside the game.  
- [Mini List] Free the lists of maps left behind.  
    - A list not shown for 5 minutes leaves the per-map cache. The  
      cache still covers flying back and forth over a zone border.  
    - The cache holds its lists itself instead of by weak values.  
    - The build clears its work lists once a list is put together;  
      they kept the last built list's copies until the next build.  
    - A newly resolved symlink returns copies, so its cache no longer  
      points into the list which asked first.  
    - Rows no longer store their previous Thing in \_\_ref.  
    - Two quest cost tables have weak keys, so a quest of a list  
      which is gone is dropped.  
    - Built lists are counted for /att memory holders.  
    Assisted-by: claude-fable-5-2.  
- [Debug] Add /att memory holders and leaked.  
    - /att memory holders lists, for each list a root should hold  
      alone, the fields which lead to it from another place.  
    - /att memory leaked also takes lists nothing keeps apart and  
      names the Things something still holds, and the places whose  
      tables point into such a list.  
    - app.Memory.Track counts tables still in memory after a  
      collection; both reports print that count.  
    - AddRoot can mark a root as the only holder of its values.  
    Assisted-by: claude-fable-5-2.  
- [Quests] Fix once-per-account tracking (#2882).  
    - Mark quests unavailable only when a known character has completed them.  
    - Preserve active quests and direct character credit.  
    - Exclude unavailable quests from character totals and show them with +Locked.  
    - Explain the restriction in search results, quest chains and tooltips.  
    - Keep active quests visible in the Tracker after collecting follow-up rewards.  
    - Skip unavailable quests on indirect TomTom routes and ignore stale searches.  
    - Add Lua 5.1 regression tests for progress, visibility and waypoints.  
    Refs #2649  
    Assisted-by: gpt-6.3-astra.  
- [Quests] Add Waywatcher Alvi's second location.  
    * Dragon Isles Adventuring: Being Yourself (79513): Waywatcher Alvi (191753)  
      moves to the Emerald Gardens in Ohn'ahran Plains after Alvi's side quests.  
      List both locations on objective 3.  
    Assisted-by: claude-opus-5-6.  
- [Quests] Clarify when interviews count.  
    * Dragon Isles Adventuring: Being Yourself (79513): residents may offer the  
      interview early, but it only counts once their own side quests are done.  
    Assisted-by: claude-opus-5-6.  
- [Quests] Correct the note on Being Yourself.  
    * Dragon Isles Adventuring: Being Yourself (79513): only some residents need  
      their own side quests done first. Waywatcher Alvi (191753) offers the  
      interview while Alvi's quests are still open.  
    Assisted-by: claude-opus-5-6.  
- [Quests] Add Scout Santuun to Being Yourself.  
    * Dragon Isles Adventuring: Being Yourself (79513): add the missing  
      objective 2, Scout Santuun (196734), with her location.  
    * Say "interviewed" instead of "slain" in its objective comments.  
    Assisted-by: claude-opus-5-6.  
- [Quests] Fix when Being Yourself is offered.  
    * Dragon Isles Adventuring: Being Yourself (79513) is offered without For  
      the Ward! (65920): remove it from the source quests.  
    * That quest is only needed to interview Zuttiki, so describe the residents'  
      side quests on the quest instead.  
    Assisted-by: claude-opus-5-6.  
- [Forever] Bump wago files to 1.60.1.71619  
- [Forever] Add the Blackmaw Hold entrance.  
    * Blackmaw Hold (2974): add the coordinates of its entrance in Azshara, as  
      seen in game.  
    * Rebuild the Forever database.  
    Assisted-by: claude-opus-5-6.  
- [Forever] Show The Legashi Threat to the Horde.  
    * The Legashi Threat (86746) from Ekkal is for both factions, not only for  
      the Alliance.  
    * Rebuild the Forever database.  
    Assisted-by: claude-opus-5-6.  
- [Forever] Add the Wasp Nest to Gettin' Buzzed.  
    * The Honey Wasps of Gettin' Buzzed (89013, 91608) come out of Wasp Nests  
      (525441) shot with the Pellet Gun: add the nest and two locations.  
    * Move the Pellet Gun (238501) from the quest to the objective it is for.  
    * Add the Wasp Nest to the ObjectDB, without a model (not known yet).  
    * Rebuild the Forever database.  
    Assisted-by: claude-opus-5-6.  
- [Rares] Add old world bosses to the Rare macro.  
    * The Rare Target Macro also lists the world bosses from before Mists of  
      Pandaria (e.g. Garr in Mount Hyjal), which respawn as rarely as Rares.  
    * World bosses from Mists on respawn faster and are left out.  
    * Say so in the tooltip of the option.  
    * Add tests/rare-macro-world-bosses.lua.  
    Assisted-by: claude-opus-5-6.  
- [Forever] Add Kurll and Berdun's quest order.  
    * Gettin' Buzzed (89013, 91608) and Winter Frontier Fishery (89228, 91610)  
      are offered after Home on the Range (89001, 91488).  
    * Deadliest Catch (89015, 91611) follows Winter Frontier Fishery.  
    * Rebuild the Forever database.  
    Assisted-by: claude-opus-5-6.  
- [Fix] Show needed tokens in Shortcuts after login.  
    * The copies in Shortcuts are made before ATT knows which tokens still buy  
      something that is needed, so after a login or reload they stayed hidden.  
    * Every group in a shortcut now reads this from the group it is a copy of.  
    * Extend tests/shortcuts.lua with a token whose cost state changes.  
    Assisted-by: claude-opus-5-6.  
- [Fix] Show raids added from other lists in Shortcuts.  
    * Adding a row of a popout or Mini List looked its group up by ID only. That  
      could find the raid of the Hidden Quest Triggers, which never shows.  
    * Shortcuts now use the group of the Main list when there is one, e.g. for  
      Hellfire Citadel, Sepulcher of the First Ones and Aberrus.  
    * Shortcuts which were already saved that way are repaired on login.  
    * Extend tests/shortcuts.lua with groups that hidden lists have as well.  
    Assisted-by: claude-opus-5-6.  
- [Forever] Add where Calefactus roams.  
    - Brought to Heel (81919): add coordinates for Calefactus the Unleashed  
      (221740) in Blasted Lands to the Fel Lifeblood objective.  
    Assisted-by: claude-opus-5-6.  
- [Fix] Collapse expanded groups on Ctrl + Click.  
    - Ctrl + Click on a group now does the opposite of how it shows: an  
      expanded one, partly or fully, collapses with everything in it, and  
      a collapsed one expands fully  
    - Before, a partly expanded group was expanded fully first  
    - The same goes for the row of a Dynamic Category  
    - Only the choice made by the click itself changes: the inherited  
      expand states, and how groups take them on, are not changed  
- [Forever] Fix two Blasted Lands records.  
    - Snickerfang Jowl (8391) also drops from Snickerfang Matriarch (272386).  
    - Brought to Heel (81919) is open to every class, not only Hunters and  
      Druids as in Season of Discovery.  
    - The rebuilt locales drop a text key that no longer has a source.  
    Assisted-by: claude-opus-5-6.  
- [Tooltip] Show only the nearest object in combat.  
    - In combat, Forever hides an Object's name, so ATT showed every Object  
      on the map with that name, e.g. all four Stones of Binding.  
    - Now it shows the one nearest to the player, as it does out of combat.  
      The choice is made on each hover, so it follows the player.  
    - Every Object with that name is still shown if none is nearest.  
    - Add tests/combat-object-tooltip.lua.  
    Assisted-by: claude-opus-5-6.  
- [Forever] Don't repeat item costs on objectives.  
    - 11 objectives list only the final item, and its parts are the cost of  
      that item, like in the Standard DB: Lord Valthalak's Amulet, Filled  
      Egg of Hakkar, Pamela's Doll, Good Luck Charm, Divined Scroll and the  
      chapters of the Shredder Operating Manual.  
    - Rebuild Forever.  
    Assisted-by: claude-opus-5-6.  
- [DB] List treasure keys next to their treasure.  
    - Cache of the Moon, The Harvest, Old Trunk, Rookery Cache, Stone Vat,  
      Triple-Locked Safebox and Void-Shielded Tomb: a header for the object  
      holds the treasure and its keys, so no cost is inside of itself.  
    - Otto and Jenafur: list the parts next to the step which needs them.  
    - Soulsteel Anvil: remove the Armored Husk as cost, it's crafted there.  
    - Rebuild Retail.  
    Assisted-by: claude-opus-5-6.  
- Update Mount/ToyDB for 12.2.0.71601  
- Fix some reported errors  
- [DB] Don't repeat an item's cost on its objective.  
    - Objectives list only the final item. Its parts are the cost of that  
      item, such as Filled Egg of Hakkar, the Shredder Operating Manual,  
      Lord Valthalak's Amulet, Divined Scroll and Pamela's Doll.  
    - Staff of the Lightborn and The Sunbloom: don't list their parts again,  
      these are sourced where they drop or are sold.  
    - Artifacts.lua: an item without nested content stays a plain item.  
    - Sack of Fragrant Sands: name the Empty Pouch.  
    - Rebuild every flavour.  
    Assisted-by: claude-opus-5-6.  
- [DB] Leave out combinations cast by another item.  
    - 108 more recipes leave the ReagentsDB of Retail, such as the decks  
      and the charms of Zul'Gurub: most items already had the right cost.  
    - Evergreen Herb Casing, Bountiful Feast and Draconic For Dummies are  
      listed next to the item which makes them, with their cost.  
    - Rivermane Remedy: add its cost. Bloodcup Braid: only on its objective.  
    - Add Runic Healing Injector and Runic Mana Injector.  
    - ReagentsDB.py: a recipe without a profession which any item casts is  
      a combination.  
    - Rebuild every flavour.  
    Assisted-by: claude-opus-5-6.  
- [Harvester] Exclude two recipes nobody can craft.  
    - ReagentsDB.py: add EXCLUDED\_RECIPES, with Obliterum from Obliterum  
      Ash and Nightshade from Nightshade Petals.  
    - Thousand Boat Bash: list Submarine Tar under Zone Drops.  
    - Rebuild Retail.  
    Assisted-by: claude-opus-5-6.  
- [DB] Don't list items inside of their own cost.  
    - 64 herbs and ores from their nuggets, petals and stems, Knothide and  
      Borean Leather: the cost is on the entry which they already had.  
    - 16 other items, such as Elemental Tablet and Spark of Ingenuity, are  
      listed next to the item which they are made of.  
    - Hopebreaker's Boots and the 3 other pairs cost both of their boots.  
    - Rebuild every flavour.  
    Assisted-by: claude-opus-5-6.  
- [DB] Merge master, list combined items only once.  
    - Leave out the 10 combined items which an objective of the same quest  
      already lists with its parts, such as Pamela's Doll.  
    - Clamshell Band: in the Zone Drops of Krasarang Wilds. Clawlord  
      Kril'mandar costs only the band.  
    - Small Boat: with its parts under Thousand Boat Bash.  
    - Mark of the Slumbering Somnowl takes 1 Runed Writhebark.  
    - ReagentsDB.py: the items of objectives count as sourced.  
    - Rebuild every flavour.  
    Assisted-by: claude-opus-5-6.  
- [Fix] Hide unneeded heirloom upgrade tokens.  
    - With "+Upgrades" off, one Heirloom which isn't owned still marked its  
      upgrade tokens as needed, such as the Eternal Heirloom Armor Casing.  
    - Costs: the clone which checks what gets filled into a Thing no longer  
      uses the content of the Thing which it wraps.  
    - Add tests/cost-heirloom-tokens.lua.  
    Assisted-by: claude-opus-5-6.  
- [DB] List quest items of objectives only once.  
    - 251 quest items were both on an objective and in the groups of the  
      quest, such as Azerite Cutlass and Anima Survey Notes. They stay on  
      the objective.  
    - Items with their own data, and items which aren't quest items, stay.  
    - Rebuild Mists, Cata and Wrath.  
    Assisted-by: claude-opus-5-6.  
- [DB] Don't repeat the cost of a parent.  
    - Rhok'delar, the Solved Cipher and Felsoul Ink repeated a part which  
      the item or quest they are listed under already costs.  
    - Rebuild the flavours which have them.  
    Assisted-by: claude-opus-5-6.  
- [DB] Rebuild every flavour for the combined items.  
    - Also drops the text of the removed harvest-reagents command.  
    Assisted-by: claude-opus-5-6.  
- [DB] Give combined items their parts as cost.  
    - 348 combinations, such as 10 Motes into a Primal or 8 cards into a  
      deck, leave the ReagentsDB of Retail: they belong to no profession.  
    - Add the parts as cost to about 200 items which didn't have them.  
    - Source 13 combined items which were missing, such as Pamela's Doll,  
      Ley Pigment and the Universal Language Module.  
    - Angler's Glimmerline takes 5 Weak Glimmerlines, not 20.  
    - ReagentsDB.py lists the combinations whose item ATT doesn't have.  
    Assisted-by: claude-opus-5-6.  
- [DB] Merge doubled groups and drop wrong objects.  
    - The objective import gave about 40 quests a second "groups", and Lua  
      only keeps the last one. Merge both, which brings back 22 items.  
    - Do the same for other doubled fields (qg, maps, provider), such as the  
      NPCs of three runes in Season of Discovery.  
    - Remove 131 objects from 99 objectives: creatures drop those items, and  
      the cages, books and banners aren't sources of them.  
    - Rebuild the Classic flavours.  
    Assisted-by: claude-opus-5-6.  
- [Harvester] Warn about recipes without a source.  
    - ReagentsDB.py lists the profession recipes it can't write because ATT  
      has no source for them. Those in Never Implemented aren't listed.  
    - Remove /att harvest-reagents and its text: the script builds the same  
      data from the client's tables.  
    - Opening a profession while debugging still harvests its recipes and  
      lists the ones which ATT is missing.  
    Assisted-by: claude-opus-5-6.  
- [Harvester] Count the used item in combine recipes.  
    - "Combine 10 of X" recipes said 9: using X takes one more than the  
      reagents of the recipe. ReagentsDB.py now adds it for items which lose  
      their charge by casting the recipe (ItemEffect).  
    - Corrects 153 recipes of Retail, such as the Primals, the Greater  
      Essences, the Sparks, the Frame of Atiesh and Val'anyr's fragments.  
    - The Classic flavours have no such recipes in their files.  
    - Rebuild the ReferenceDB of Retail.  
    Assisted-by: claude-opus-5-6.  
- [DB] Don't source quest items to M+ caches.  
    - Remove the Challenger's Caches from 35 quest item objectives. The items  
      drop from the bosses, which are still listed.  
    - Affects quests of Plaguefall, The Nokhud Offensive, Oribos, Valdrakken,  
      The Azure Span and the Valdrakken Accord.  
    Assisted-by: claude-opus-5-6.  
- [DB] Restore a Soulstone Fragment for warlocks.  
    - The Soulstone Fragment 216327 is a correct source for the Netherstorm,  
      Blade's Edge and Shadowmoon Fragments of Seeking the Soulstones, as  
      confirmed by Eremeir. It was removed in ba63ab4953.  
    - Remove the Challenger's Cache (390748) from the Earthbound Primordial  
      Core again: Eremeir confirmed it's not a source.  
    - Includes the compiled Mists DB.  
    Assisted-by: claude-opus-5-6.  
- [DB] Restore the Wandering Isle weapon racks.  
    - The Weapon Racks (181627, 195519, 210005) are correct sources for the  
      weapons of The Lesson of the Iron Bough, as confirmed by Eremeir. They  
      were removed in ba63ab4953 because of a low share of their lootings on  
      Wowhead.  
    - Restore the Challenger's Cache (390748) for the Earthbound Primordial  
      Core, removed for the same reason.  
    - Includes the compiled Mists DB.  
    Assisted-by: claude-opus-5-6.  
- [Contributor] Check objects with their zone's coords.  
    - An object sourced in several zones was only checked with one of them,  
      so Blood of Heroes (176213) reported "No Coordinates on current Map!"  
      in Western Plaguelands. The copy with coords on the current map is now  
      used.  
    - Blood of Heroes' position isn't checked anymore: it has over 250  
      spawns in the Plaguelands.  
    - Add tests/contributor-object-map.lua.  
    Assisted-by: claude-opus-5-6.  
- [DB] Drop objects that aren't an item's real source.  
    - Objectives listed every object from an item's Wowhead "Contained in"  
      list when there were six or fewer, also when the item was only looted  
      next to it: Tidespray Linen from an Ancient Gong or a War Supply Crate.  
    - Remove 162 such objects from 76 objectives, and the coords which came  
      with them:  
      - all objects on cloth, gems, meat and other general goods (the BfA  
        work orders and warfront donations, Zereth Mortis, Ember Court),  
      - objects where creatures drop the item at least 100 times as often  
        (Sandfury Head, the Freehold crews' orders),  
      - objects under 5% while another holds the item (the Weapon Racks in  
        The Wandering Isle), or with a single stray loot.  
    - The counts are from the items' Wowhead pages. Hochenblume and Blood of  
      Sargeras keep their nodes.  
    - Includes the compiled TBC, Wrath, Cata and Mists DBs.  
    Assisted-by: claude-opus-5-6.  
- [Classic/SoD] Add Andorhal's Small Lockbox spawns.  
    - Small Lockbox (175802), which holds the Andorhal Watch for Counting Out  
      Time (4972, 4973), only had one of its spawn points. The others are from  
      its Wowhead Classic page, without near-identical ones.  
    - Includes the compiled Classic Era, SoD, TBC, Wrath, Cata and Mists DBs.  
    Assisted-by: claude-opus-5-6.  
- [Forever] Add the Small Lockbox spawns in Andorhal.  
    - Small Lockbox (175802), which holds the Andorhal Watch for Counting Out  
      Time (4972, 4973), only had one of its spawn points. The others are from  
      its Wowhead Forever page, without near-identical ones.  
    - Includes the compiled Forever DB.  
    Assisted-by: claude-opus-5-6.  
- [Fix] Let the quest item keybind take turns.  
    - An NPC which counts for several quests (a Cliff Giant for Mountain  
      Giant Muisek and Again With the Zapped Giants) only ever got the first  
      item. Each key press now uses the next one, in combat as well.  
    - The tooltip of the target lists all of them, the next one first.  
    - Extend tests/quest-items.lua with several items for one target.  
    Assisted-by: claude-opus-5-6.  
- [DB] Rebuild all DBs for the quest item keybind.  
    - Adds the keybinding's name and the tooltip line of the target in every  
      language, for every flavour. Nothing else changes.  
    Assisted-by: claude-opus-5-6.  
- [Feature] Add a quest item keybind for the target.  
    - "Use Quest Item on Target" uses the item of an unfinished Objective  
      which lists the targeted NPC, e.g. a Muisek Vessel on a Wildkin.  
    - The key presses a hidden secure button. Its item is picked when the key  
      is pressed, and when combat starts: it can't be changed in combat.  
    - The tooltip of the target says which key uses which item, once a key  
      is set. Nothing happens for targets the game keeps secret.  
    - Extend tests/quest-items.lua, and stub the new tooltip line in  
      tests/information-settings.lua.  
    - Add the texts (translations need verifying). The databases aren't  
      rebuilt yet, so the texts are in English until then.  
    Assisted-by: claude-opus-5-6.  
