# AllTheThings

## [5.5.12](https://github.com/ATTWoWAddon/AllTheThings/tree/5.5.12) (2026-12-26)
[Full Changelog](https://github.com/ATTWoWAddon/AllTheThings/compare/5.5.11...5.5.12) [Previous Releases](https://github.com/ATTWoWAddon/AllTheThings/releases)

- [DB] Rebuilt DB for Git users.  
- [DB] Use long brackets for description references.  
    - Use [[~L.KEY]] for Doomrigger's Coffer (object 175382) and Seal of  
      Ascension (item 12344) in all three Blackrock Spire files.  
    - Keep the lookup values unchanged and update the example in Standard.md.  
    Assisted-by: gpt-6.3-astra.  
- [DB] Make three descriptions translatable (#2892).  
    Keep createLocalizationString calls outside item and object records so  
    translators can add languages without making the records harder to read.  
    - Share the hints for Doomrigger's Coffer (object 175382) and Seal of  
      Ascension (item 12344) across all three Blackrock Spire files.  
    - Define the Smoke-Stained Locket (item 69854) hint at the top of  
      Molten Front.lua.  
    - Preserve the English text, line breaks and patch conditions.  
    - Mark ten missing translations per description with commented TODOs.  
    - Document when to use local and shared strings in Standard.md.  
    Refs #2693  
    Assisted-by: gpt-6.3-astra.  
- [Docs] Refresh the WoW API and wrapper audits.  
    - Date the Retail BNIsSelf shim and update the two PTR comparisons.  
    - Document the Forever region and ruleset helpers and the Diplomacy call.  
    - Record Lua 5.1 checks and callback issues across eight Parser outputs.  
    Assisted-by: gpt-6.3-astra.  
- [Settings] Fix text overlaps on the Features page.  
    * Button rows use fewer buttons per row when a translation doesn't fit.  
    * Icon legends start below their heading, even after an entry wraps.  
    * All icon legend entries are white and aligned, not just the first one.  
    Assisted-by: claude-opus-5-6.  
- [Settings] Fit the sound buttons to their text.  
    * The "Play Next" buttons on the Audio page widen for longer translations.  
    * In Spanish the text ran over the sound names and the counter next to it.  
    Assisted-by: claude-opus-5-6.  
- [Docs] Clarify instance coordinate rules.  
    - Make coordinates optional inside instances.  
    - Explain map API limits and how to recognize fallback positions.  
    - Keep the coordinate requirement for quest objects outside instances.  
    Assisted-by: gpt-6.3-astra.  
- [Docs] Revise the ATT database style guide.  
    - Link database templates to shared rules and current source examples.  
    - Separate quest, rare, and treasure fields into focused Lua examples.  
    - Clarify default timeline inheritance and the WoW Forever exception.  
    Assisted-by: GPT-6.  
- [Docs] Focus CLAUDE.md on ATT database edits.  
    - Defer shared contribution rules to AGENTS.md to prevent conflicts.  
    - Group quest, timeline, and WoW Forever guidance by editing task.  
    - Link to the Parser helpers and timeline constants for current defaults.  
    Assisted-by: GPT-6.  
- [Forever] Enable the Enchanted Thorium quests.  
    * Uncomment the Enchanted Thorium Platemail quests (7649, 7650, 7651).  
    * A player completed 7649 and 7650 on 1.60.1; Wowhead Forever lists all 3.  
    * Move plans 12725, 12726 and 12727 out of the unreleased recipes.  
    * Remove the quests and their items from the Missing DB.  
    * Rebuild the reagent data and the Forever database.  
    Assisted-by: claude-opus-5-6.  
- [Quests] Add mobs for Feeding the Fire.  
    * Feeding the Fire (66308): added the six creatures that drop Cindershard  
      Coal (191659), next to the object it was already listed from.  
    Sources: in-game report from milotic (Retail) that enemies drop it too;  
    Wowhead's drop list.  
    https://www.wowhead.com/item=191659  
    Assisted-by: claude-opus-5-6.  
- [Quests] Fix the Unlocking Our Past prerequisite.  
    * Unlocking Our Past (66130, Wrathion): removed Greater Obsidian Key  
      (72337) as its prerequisite, it is offered without it. Sabellian's  
      version (66131) never had one.  
    Sources: Contributor Report for 66130 (Retail, build 120107) posted by  
    milotic, who was offered it with 72337 not completed.  
    Assisted-by: claude-opus-5-6.  
- [Items] Add plans to the Obsidian Citadel caches.  
    * Obsidian Seared Crusher (194481), Hexsword (194476) and Slicer (194483)  
      plans are now linked in the Obsidian Cache (200069), Obsidian Strongbox  
      (200070) and Twilight Cache (201817).  
    * The Twilight Strongbox (201818) shows them through the Twilight Cache.  
    * Obsidian Forgemaster's Cache (201754) only had the Slicer, now all three.  
    Sources: in-game screenshot from milotic (Retail, build 120107) with the  
    Crusher plans from the Obsidian Cache; the contents on Wowhead.  
    https://www.wowhead.com/item=200069  
    https://www.wowhead.com/item=200070  
    https://www.wowhead.com/item=201754  
    https://www.wowhead.com/item=201817  
    https://www.wowhead.com/item=201818  
    Assisted-by: claude-opus-5-6.  
- [Quests] Add mobs for Honor Our Fallen.  
    * Honor Our Fallen (66445): added the 25 creatures that drop the  
      Earth-Warder's Flame Blade (194544) to its second objective.  
    * Left out creatures with only one recorded drop, or none.  
    Sources: in-game report from milotic (Retail, build 120107), who looted it  
    from Molten Uprising (187868) and Qalashi mobs; Wowhead's drop list.  
    https://www.wowhead.com/item=194544  
    Assisted-by: claude-opus-5-6.  
- [Quests] Add coords for Bar Their Efforts.  
    * Bar Their Efforts (66321): added the location of its giver, Exadria  
      (191193), in The Waking Shores.  
    Sources: Contributor Report for 66321 at 27.7, 56.4 (Retail, build 120107)  
    posted by milotic; Exadria's location on Wowhead.  
    https://www.wowhead.com/quest=66321  
    https://www.wowhead.com/npc=191193  
    Assisted-by: claude-opus-5-6.  
- [Docs] Organize ATT agent guidelines by task.  
    - Map addon, data, Parser, and documentation tasks to files and checks.  
    - Group evidence, Git, and GitHub rules while preserving existing anchors.  
    - Clarify required PR sections and simplify the AI disclosure templates.  
    Assisted-by: GPT-6.  
- [Mini List] Keep a list only once it is built.  
    - A list built over frames was put in the per-map cache before  
      its last pause. A build given up there (the map changed again)  
      left it without parents and without a time it was last shown.  
    - Showing that map again then failed in TrySwapFromCache with  
      "attempt to compare nil with number", e.g. when leaving and  
      entering a dungeon repeatedly.  
    - The list is now kept for its maps at the end of the build.  
    Assisted-by: claude-fable-5-2.  
- [Forever] Fix the source of Winter Veil Eggnog.  
    * Winter Veil Eggnog (21241): moved into the Gently Shaken Gift (21270)  
      of quest 8767, next to Winter Veil Roast. It was only listed under the  
      hidden spell caster quest (8788), so it showed as never available.  
    * Rebuilt the Forever database.  
    Sources: in-game screenshot from lightman\_666 with the Eggnog in their  
    bags (Forever); Wowhead's Forever guide lists the gift's contents as Roast  
    or Eggnog.  
    https://www.wowhead.com/forever/guide/holidays/feast-of-winter-veil  
    Assisted-by: claude-opus-5-6.  
- [Quests] Fix Erion Shadewhisper's prerequisite.  
    * Erion Shadewhisper (2259): removed The Apple Falls (2241) as its  
      prerequisite. Jannok Breezesong offers both at the same time.  
    * Applied to the Forever, Season of Discovery and Standard sources.  
    * Rebuilt the Forever and Classic databases.  
    Sources: in-game screenshot from toasts01012 (Forever) with both quests  
    offered by Jannok Breezesong (3599); Wowhead's quest series for 2259 starts  
    with 2259 itself.  
    https://www.wowhead.com/forever/quest=2259  
    https://www.wowhead.com/classic/quest=2259  
    Assisted-by: claude-opus-5-6.  
- [Holidays] Adjust a Winter Veil present's coords.  
    * A Carefully Wrapped Present (8744): moved the Ironforge spot to the  
      middle of where the presents are, so it no longer triggers reports.  
    * Applied to the Standard, Forever and Season of Discovery sources.  
    * Rebuilt the Forever and Classic databases.  
    Sources: Contributor Report for 8744 at 34.2, 65.5 in Ironforge (Retail,  
    build 120107) posted by milotic; locations of object 180743 on Wowhead.  
    https://www.wowhead.com/object=180743  
    https://www.wowhead.com/classic/object=180743  
    https://www.wowhead.com/forever/object=180743  
    Assisted-by: claude-opus-5-6.  
- [Holidays] Complete A Tiny, Fragile Gift.  
    * A Tiny, Fragile Gift 2026 (99343): added the Enchanted Snowflakes (264162)  
      it rewards, and corrected the Orgrimmar coordinates.  
    * Added its present (702445) to the ObjectDB, in English and Mexican Spanish.  
    Sources: Contributor Report and in-game screenshots by milotic (Retail,  
    build 120107).  
    Assisted-by: claude-opus-5-6.  
- Add new Druid decor, fix Winter Veil quest  
- [Forever] Prune the Winter Veil gift from Missing DB.  
    * A Winter Veil Gift (quest 99145, item 286210) and Festive Mystery Gift  
      (286203) are sourced in the Feast of Winter Veil file, so they are no  
      longer listed as missing.  
    Assisted-by: claude-opus-5-6.  
- [Forever] Move Winter Veil patterns to vendors.  
    * Pattern: Green Winter Clothes (34261) is sold by the Horde holiday vendors  
      and Pattern: Red Winter Clothes (34319) by the Alliance ones; neither is  
      mailed.  
    * Pattern: Winter Boots (34262) is sold by all of the holiday vendors, and  
      Khole Jinglepocket (13435) in Stormwind sells the common items too.  
    * Removed Pattern: Green Holiday Shirt (17724) from the Mailbox; it stays in  
      the quest gifts it comes from.  
    * Rebuilt the Forever database.  
    Sources: player report (Forever, Winter Veil 2026); vendors on Wowhead:  
    https://www.wowhead.com/forever/item=34261  
    https://www.wowhead.com/forever/item=34319  
    https://www.wowhead.com/forever/item=34262  
    https://www.wowhead.com/forever/item=17724  
    https://www.wowhead.com/forever/npc=13435  
    Assisted-by: claude-opus-5-6.  
- [Holidays] Fix the 2026 Winter Veil gift boxes.  
    * A Winter Veil Gift 2026 (99263): the Throw Bow (286660) now sits in the  
      Winter Veil Gift (286668) that the quest gives.  
    * A Gently Shaken Gift 2026 (99262): gives the Gently Shaken Gift 286667,  
      not the one from 2025 (244906).  
    Sources: in-game screenshots of 99263, 286668 and 286660 by milotic (Retail,  
    build 120107); 99262 and 286667 on Wowhead.  
    https://www.wowhead.com/quest=99262  
    https://www.wowhead.com/item=286667  
    Assisted-by: claude-opus-5-6.  
- [Holidays] Adjust the Festive Gift coordinates.  
    * A Festive Gift (8803): moved the Orgrimmar spot (Cataclysm and later) to  
      the middle of where the presents are, so it no longer triggers reports.  
    * Rebuilt the Cata and Mists databases.  
    Sources: Contributor Report for 8803 at 49.7, 78.9 (Retail, build 120107)  
    posted by milotic; locations of object 180793 on Wowhead.  
    https://www.wowhead.com/object=180793  
    Assisted-by: claude-opus-5-6.  
- [Quests] Fix the Set Them Ablaze! tower coords.  
    * Set Them Ablaze! (3463): corrected the coordinates of all four Sentry  
      Braziers (149025, 149030, 149031, 149032) in Searing Gorge.  
    * Rebuilt the Forever and Classic databases.  
    Sources: Contributor Report for object 149025 (Forever, build 16001) at  
    35.9, 60.7; the locations of all four objects on Wowhead Forever.  
    https://www.wowhead.com/forever/object=149025  
    Assisted-by: claude-opus-5-6.  
- [Contributor] Curator Thorius moves around.  
    * Curator Thorius (8256) walks through Ironforge, so reports no longer check  
      the coordinates of quests they give, such as Dwarven Justice (3371).  
    Sources: Contributor Report for 3371 (Forever, build 16001) at 76.8, 26.7;  
    the route of NPC 8256 on Wowhead Forever and Classic.  
    Assisted-by: claude-opus-5-6.  
- [Holidays] Remove wrong Winter Veil gift notes.  
    * A Gently Shaken Gift (8767, 8788): removed the "Given prior to 2015" note.  
      The tooltip already shows the classes and the patch it was removed in.  
    * A Winter Veil Gift of 2007 to 2013 (11528, 13203, 13966, 28878, 29385,  
      32106, 33252): the "Gift from <year>" notes only show in Retail now, the  
      years don't match the Classic versions.  
    * Rebuilt the Classic databases.  
    Source: in-game screenshot of 8767 in Mists Classic, posted by milotic.  
    Assisted-by: claude-opus-5-6.  
- [Holidays] Add coords to A Gently Shaken Gift.  
    * Both versions of A Gently Shaken Gift (8767, 8788) only listed the maps  
      after Cataclysm, so Mists reported missing coordinates.  
    * Rebuilt Cata and Mists.  
    Source: Contributor Report for 8767 (Mists, build 50504). 8788 starts from  
    the same object (180746).  
    Assisted-by: claude-opus-5-6.  
- Christmas gifts  
    Think this is correct.  
- 2026 Christmas Gift?  
- [Holidays] Add coordinates to old yearly gifts.  
    * A Winter Veil Gift of 2007 to 2013 (11528, 13203, 13966, 28878, 29385,  
      32106, 33252) only listed the maps, so the Classic versions reported  
      missing coordinates.  
    * TBC and Wrath use the Orgrimmar spot from before Cataclysm.  
    * Rebuilt TBC, Wrath, Cata and Mists.  
    Sources: Contributor Report for 11528 (TBC, build 20506) for the old  
    Orgrimmar spot; object 187236 on Wowhead Cata and MoP for the others.  
    Assisted-by: claude-opus-5-6.  
- Rebuild all flavors  
- [Holidays] Put all Winter Veil rewards in gifts.  
    * Classic to Retail: the rewards of the 36 Winter Veil gift quests were  
      listed directly on the quest. They are now listed in the gift the quest  
      rewards, like in Forever and SoD.  
    * The Gift Receipts (70928, 70932) of 2011 stay on their quest, no source  
      shows them in the gift.  
    * TBC: the gift of 2008 (43504) is hidden like its toy (37710), the item  
      isn't in the TBC data.  
    * Rebuilt the Classic databases. Retail still needs a rebuild.  
    Sources: the "Contains" lists of the gifts on Wowhead. It has none for the  
    gifts of 2007 (34426), 2008 (43504), 2010 (67443) and 2012 (90892), which  
    keep the rewards they already had.  
    Assisted-by: claude-opus-5-6.  
- [Holidays] Put Winter Veil rewards in their gifts.  
    * Forever and SoD: the rewards of 8744, 8767, 8768, 8769, 8788 and 8803 were  
      listed directly on the quests. They come out of the gift each quest rewards  
      (21191, 21270, 21310, 21327, 21271, 21363), so they are now listed in it.  
    * The gifts are no longer marked as items provided by the quest.  
    * Rebuilt both databases.  
    Sources: the item pages of the gifts on Wowhead Forever; milotic opened a  
    Gaily Wrapped Present (21310) for Snowman Kit (21309) in Forever.  
    Assisted-by: claude-opus-5-6.  
- [Search] Keep the row order in Auctionator lists.  
    * The shopping list made by shift-clicking a list at the Auction House was in  
      a random order. It now follows the order of the rows in the window.  
    Assisted-by: claude-opus-5-6.  
- [Holidays] Fix the Winter Veil gifts in Orgrimmar.  
    * Forever, Classic Era, SoD, TBC and Wrath: the gifts used the Orgrimmar  
      spots from Cataclysm. Updated 8744, 8768, 8769 and 8803, and added  
      coordinates to A Gently Shaken Gift (8767, 8788).  
    * Forever: added the Orgrimmar spot of A Winter Veil Gift (99145) and the  
      esMX name of its object (694801).  
    * Forever: A Gently Shaken Gift (8767) is for all classes, it was offered to  
      a Druid. The spell caster version (8788) is hidden until it is reported,  
      the client names its item (21271) DEPRECATED ITEM.  
    * Rebuilt the affected databases.  
    Sources: Contributor Reports for 8744, 8767, 8768, 8803 and 99145 (5.5.11,  
    Forever); the object pages on Wowhead Classic, TBC, WotLK and Forever.  
    Assisted-by: claude-opus-5-6.  
- [Search] Search cloaks in their own category.  
    * Auctionator searches for green and better cloaks used the Cloth category,  
      although Retail and Forever list cloaks separately under Miscellaneous.  
    * A category for the slot of the item now goes before a more general one.  
    Assisted-by: claude-opus-5-6.  
- [Search] Filter Auctionator searches for gear.  
    * Uncommon and better weapons and armor can't be searched by exact name, so  
      Barbaric Gloves also found its pattern and other plans.  
    * These searches now set the item's Auction House category, like Armor,  
      Leather, Hands. Items without a category (tabards) are searched as before.  
    * They also set the quality, except where bonus IDs can upgrade it (Retail).  
    * Items which share a name only keep the filters they have in common.  
    Assisted-by: claude-opus-5-6.  
- [Search] Use exact names in Auctionator searches.  
    * Shift-clicking a list at the Auction House searched Auctionator for any name  
      containing the item's name: War Hammer also found Bronze Warhammer.  
    * White and grey items, and items which aren't weapons or armor, are now  
      searched by their exact name.  
    * Uncommon and better weapons and armor keep the loose search, as they can  
      have a suffix such as "of the Eagle".  
    Assisted-by: claude-opus-5-6.  
- Objects  
- [Fix] Save the Maximum Above Vendor Price.  
    * The Auctions window forgot this limit on every logout or reload, while the  
      Maximum Price next to it was saved. Both are now saved with the window.  
    * A limit of 0 is kept, and no limit is stored as nothing.  
    Assisted-by: claude-opus-5-6.  
- [Forever] Trim Antonio Perelli's vendor list.  
    * Antonio Perelli (844) no longer lists the four weapons he had in Classic:  
      Ironwood Maul (4777), Heavy Spiked Mace (4778), Blessed Claymore (4817)  
      and Executioner's Sword (4818).  
    * Wowhead Forever shows only the Bear, Owl and Wolf Bracers on this vendor.  
    * The weapons stay listed on their other vendors.  
    * Rebuilt the Forever database.  
    Source: https://www.wowhead.com/forever/npc=844/antonio-perelli  
    Assisted-by: claude-opus-5-6.  
- [Fix] Hide learned cost items from Appearances.  
    - Learned appearances still needed as a cost stayed in the Auctions list's  
      Appearances, because their hidden rows read as visible.  
    - Appearances still to learn no longer show under Miscellaneous as well.  
    Assisted-by: claude-opus-5-6.  
- [Forever] Add the Winter Veil Gift object.  
    * Winter Veil Gift (694801) starts A Winter Veil Gift (99145)  
    * Add its name, icon and model to ObjectDB  
    Assisted-by: claude-opus-5-6.  
- [Forever] Add the Festive Mystery Gift toy.  
    * A Winter Veil Gift (99145) is live: Ironforge coord, yearly  
    * Its present (286210) holds Festive Mystery Gift (286203)  
    * Name the toy in ToyDB and drop it from the Missing DB  
    Assisted-by: claude-opus-5-6.  
- [Locale] Add the esMX Poisoned Spear Stash name.  
    * Object 376699 (Cache and Release) used the Spanish name on Mexican  
      clients, so the object wasn't recognized there  
    Assisted-by: claude-opus-5-6.  
- [NYI] Remove 25 quest items that players can get.  
    * Envenomed Spear (191308), for A Poisonous Palette  
    * Relic Recovery / Preserving the Past items (193395-193417)  
    * Exhumed Hunter's Spear, Enchanted Tools, Riverbeast Meat  
    * Shadowlands quest items (172220, 180785-180898, 182249, 183961)  
    * Abyssal Shard (169326)  
    * Their quests already list them; being in Never Implemented  
      dropped them from the objectives  
    Assisted-by: claude-opus-5-6.  
- [DB] Rebuild for the Morrowgrain vendors.  
    * Compiled Forever, Vanilla, SoD, TBC, Wrath, Cata and Mists data for  
      the vendors added in #2889: Mathrengyl Bearwalker, Bashana Runetotem  
      and Quintis Jonespyre.  
    Assisted-by: claude-opus-5-6.  
- [Vanilla, SoD, Forever] Added Morrowgrain vendors  
- [Forever] Count Apprentice Riding with Journeyman.  
    * Journeyman Riding (33391) replaces Apprentice Riding (33388) in the  
      game, so a character who trained both was shown as missing the first.  
    * The rank handling only matched ranks by spell name, and these two  
      have different names. Forever only.  
    * Reported in #forever-reports. Source: SkillLineAbility 15030, build  
      1.60.1.71619 (33391 supersedes 33388).  
    Assisted-by: claude-opus-5-6.  
- [Forever] Mark Darkspear Islands repeat quests.  
    * Conflict at Darkspear Islands 98888, 98890, 98892 and 98894 and  
      Darkspear Islands Clash 98900 and 98902 are the repeatable versions  
      (reported for 98894 in #forever-reports).  
    * Wowhead flags them like the known repeatables 98896 and 98898: less  
      reputation and no money, while the first of each pair pays full.  
    Assisted-by: claude-opus-5-6.  
- The Mantle Vault/Sojourner: Explosive Expectations  
    Assisted-by: nvidia/nemotron-3.5-super-vl-120b-a12b.  
- PTR/Eclipse: Forsaken Paladins, unlocking questline  
- PTR: Parse  
- PTR: Update Wago  
- Quel'Thalas/Zul'Aman: Update 'A Fiery Blast from the Past' to use questLineID  
- Retail: Parse to include zhCN locale updates  
- [Forever] Complete the vendors' shared weapons.  
    * Link the missing shared weapons on 34 vendors, such as Nargal  
      Deatheye (3479), Lizzarik (3658) and Ariyell Skyshadow (4203).  
    * Add 67 vendor entries for sellers of shared weapons, including the  
      Dalaran and Zephras Isle weapon merchants and general goods vendors.  
    * List Crude Throwing Axe (3111), Heavy Throwing Dagger (3108) and Small  
      Throwing Knife (2947) under Common Vendor Items.  
    * Fix wrong item IDs on Gavin Gnarltree (225) and Blixrez Goodstitch  
      (2846).  
    * Rebuild Forever.  
    Assisted-by: claude-opus-5-6.  
- [DB] Fix wrong item IDs on two vendors.  
    * Gavin Gnarltree (225) sells Battle Axe (926), not 929.  
    * Blixrez Goodstitch (2846) sells Pattern: Murloc Scale Bracers (5789)  
      and Pattern: Thick Murloc Armor (5788); the list had the NPC ID.  
    * Rebuild the Classic flavours.  
    Assisted-by: claude-opus-5-6.  
- [Forever] Move Disorienting Smog Potion to NYI.  
    * The recipe (250996) was only sold during the beta: remove it from  
      Apothecary Durelle (248196) and Nina Surefire (256729).  
    * Move the recipe and the potion it teaches (250952) to Never  
      Implemented.  
    * Rebuild Forever.  
    Assisted-by: claude-opus-5-6.  
- [Forever] Add missing guns to vendors.  
    * Link the shared guns on Uthrok (3488, The Barrens) and Starn (9551,  
      Thousand Needles), who only listed their bows.  
    * Add the gun vendors Kennah Hawkseye (3078, Mulgore) and Torq Ironblast  
      (4889, Dustwallow Marsh).  
    * Rebuild Forever.  
    Assisted-by: claude-opus-5-6.  
- [Forever] Add 42 new herb nodes.  
    * Add the Forever versions of the Classic herb nodes: 657384 to 657406,  
      657408 to 657411, and Wilted Peacebloom / Stunted Silverleaf  
      (657454, 657455).  
    * Add The Barrens (657456 to 657461) and Felwood (657462 to 657468)  
      versions, including the reported Earthroot (657458).  
    * Add their names and models to the ObjectDB and rebuild Forever.  
    * Zones and gathered items come from Wowhead Forever's object pages.  
    Assisted-by: claude-opus-5-6.  
- [DB] Add a Flawed Power Stone quest object.  
    * Flawed Power Stone (926) also starts at Flawed Power Stones (5621),  
      in Forever, Season of Discovery and Standard.  
    * Rebuild Forever, Vanilla, SoD, TBC, Wrath, Cata and Mists. This also  
      compiles the zhCN translations from #2887.  
    Assisted-by: claude-opus-5-6.  
- [Core] Skip removed shortcut locations.  
    * Remember deleted paths on other shortcuts with the same key and ID.  
    * Prefer the saved source and allow a move to one new location.  
    * Test removals, repeated logins, moved sources and manual re-adds.  
    Assisted-by: gpt-6.3-astra, gpt-6-luna.  
- [Locale] Localize objects and UI for zhCN (#2887).  
    - Add 238 zhCN object names and correct the English names of Mailbox (182939),  
      Rebel Writings (385002), and Blackrock Supplies (673385).  
    - Add 14 zhCN strings for the UI, quests, C.H.E.T.T., and Winter Veil.  
    - Explain in the zhCN +HQT tooltip how hidden quests count toward completion.  
    - Replace account unlock claims with English and zhCN story summaries for  
      the Night Elf (6392) and Darkspear troll (6286) Paladin quest lines.  
    Assisted-by: deepseek-v4.1-flash.  
- [DB] Keep Morrowgrain as pre-collectible.  
    - Morrowgrain (11040) isn't soulbound and is sold on the Auction House, so  
      it can be gathered before its quest is accepted.  
    - Show it as a pre-collectible objective again on Morrowgrain Research  
      (3785, 3786) and The Mystery of Morrowgrain (3791).  
    - Keep the Evergreen Pouch (11020) as their provided item.  
    Assisted-by: claude-opus-5-6.  
- [DB] Tie Morrowgrain to its first quests.  
    - Morrowgrain Research (3785, 3786) and The Mystery of Morrowgrain (3791)  
      hand out the Evergreen Pouch (11020) that makes Morrowgrain (11040).  
    - List the pouch as their provided item.  
    - Stop showing their Morrowgrain as a pre-collectible objective.  
    - Match the Forever change for Classic and Season of Discovery.  
    Assisted-by: claude-opus-5-6.  
- [Forever] Tie Morrowgrain to its first quests.  
    - Morrowgrain Research (3785, 3786) and The Mystery of Morrowgrain (3791)  
      hand out the Evergreen Pouch (11020) that makes Morrowgrain (11040).  
    - List the pouch as their provided item.  
    - Stop showing their Morrowgrain as a pre-collectible objective.  
    - Leave the repeatable turn-ins (3792, 3803, 3804) as they were.  
    Assisted-by: claude-opus-5-6.  
- Add Classic Timewalking decor, fix some reported errors  
- [Tools] Rebuild the ATT Sync Tool.  
    - Combine ATT's characters from several WoW accounts on this computer.  
    - Keep every game version apart; the old tool only knew two of them.  
    - Follow the in-game sync rules: the newest copy of a character wins.  
    - Leave out the Warband Cache and ignored or Forever Hardcore characters.  
    - Show each change first and allow characters to be unticked.  
    - Change only ATTCharacterData; keep the rest of each file as it was.  
    - Refuse to write while the game runs or after a file changed.  
    - Back up every file first and add an undo button.  
    - Remove the Lua runtime, CSV export, tray icon and hourly rewrite.  
    - Add tests and a README, and update the file list of the style check.  
    Assisted-by: claude-opus-5-6.  
