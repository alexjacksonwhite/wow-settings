# AllTheThings

## [5.4.13](https://github.com/ATTWoWAddon/AllTheThings/tree/5.4.13) (2026-11-15)
[Full Changelog](https://github.com/ATTWoWAddon/AllTheThings/compare/5.4.12...5.4.13) [Previous Releases](https://github.com/ATTWoWAddon/AllTheThings/releases)

- [DB] Reparsed for nightly Forever release.  
- [Style] Set auxiliary text format rules.  
    - Define separate UTF-8, LF, tab, and whitespace rules for each target.  
    - Set Git LF attributes for the CodeGraph ignore and Standard.lua files.  
    Assisted-by: gpt-6-luna, gpt-6.1-terra, gpt-6.1-sol.  
- [Forever] Add new Rescue OOX-09/HL! reward.  
    * 836 Rescue OOX-09/HL!: Gnomish Floatation Device 270101 is a new  
      reward choice (Wowhead Forever).  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add new Rescue OOX-17/TN! rewards.  
    * 648 Rescue OOX-17/TN!: Projectile Redirectors 270102 and Reloading  
      Assist Armbands 270103 are new reward choices (Wowhead Forever).  
    Assisted-by: claude-opus-5-5.  
- [CI] Explain issue triage workflow blocks.  
    * Document flavor parsing, API requests and manual-label protection.  
    * Explain offline tests and the event dispatch boundary.  
    Assisted-by: gpt-6-astra.  
- [CI] Triage issue flavors automatically.  
    * Map issue-form flavor selections to existing flavor labels.  
    * Preserve previous classifications and manual label removal.  
    * Use runner-native Python and gh with offline self-tests.  
    Assisted-by: gpt-6-astra.  
- [Forever] Foul Magics rewards Stromgarde Cuffs.  
    * 673 Foul Magics (2/2): Stromgarde Cuffs 270073 is a new reward choice  
      (Wowhead Forever, in-game screenshot).  
    Assisted-by: claude-opus-5-5.  
- [Forever] Drop Ruined Gyrostabilizer from a rare.  
    * Ruined Gyrostabilizer 255154 is a junk item that isn't unique to the  
      Decrepit Harvester, so it's no longer listed under it.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Gyrostabilizer is a quest-only drop.  
    * Harvester Gyrostabilizer 255010 only drops for 92909 Harvesting the  
      Harvesters: its droppers move to the objective, and it's no longer a  
      Westfall zone drop.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Nest the Chicken Egg in its object.  
    * CLUCK! 3861: Westfall Chicken 11110 is listed inside the Farm Chicken  
      Egg object 161513, its only source, instead of using a provider.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Source the Chicken Egg from its object.  
    * Westfall Chicken 11110 (CLUCK! 3861) comes from the Farm Chicken Egg  
      object 161513, which is now its provider.  
    * 161513 spawns wherever the chicken is, so contributor reports treat  
      it as a mobile object.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Rebuild Parser.exe and recompile db/Camelot.  
    * Parser.exe built from caab7d810a: class skill lines no longer become  
      requireSkill (e.g. Sunder Armor, Taunt, Beast Training).  
    * db/Camelot includes today's source changes (Sunken Temple hidden  
      quests, Warrior quest altQuests, Arathi and vendor fixes).  
    Assisted-by: claude-opus-5-5.  
- [Contrib] Treat Chickens as mobile NPCs.  
    * Chicken (620), the CLUCK! (3861) giver, spawns all over; contributor  
      reports no longer ask for its coordinates.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Sunken Temple hidden quests are daily.  
    * 96185-96190: these hidden quest triggers reset at the daily reset  
      (Sammy's report, Nov 15), so they are marked isDaily.  
    Assisted-by: claude-opus-5-5.  
- [Parser] Drop class skill lines from requireSkill.  
    * SKILL\_ID\_CONVERSION\_TABLE maps the 136 class skill lines (SkillLine  
      category 7: talent trees, specs, pet families) to 0, and the Parser  
      removes requireSkill when a conversion gives 0, so class spells such  
      as Sunder Armor (257 Protection) are no longer filtered.  
    * Runeforging, Beast Training and Rogue keep their mapping.  
    * Forever Beast Training and Berserker Stance no longer need \_drop.  
    * Needs a Parser.exe rebuild.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Unlink the level 10 Warrior quests.  
    * 1665 Bartleby's Mug, 1678 Vejrek, 1683 Vorlus Vilehoof: no longer  
      altQuests of each other. Forever flags the other cities' versions  
      as completed, which hid the one the character still had to do.  
    Assisted-by: claude-opus-5-5.  
- [Style] Extend Markdown format coverage.  
    * Include CLAUDE.md and docs/deprecated-wow-api-audit.md in Markdown rules.  
    * Set LF Git checkouts while preserving Markdown trailing whitespace.  
    Assisted-by: gpt-6.1-sol, gpt-6.1-terra.  
- [Forever] Fill in two Arathi quest objectives.  
    * 79677 A Quick Grocery Run: Hybrid Haunch drops from Wild Gryphon,  
      Granistad and Kurdros in Hillsbrad Foothills (Wowhead).  
    * 92872 Dutiful Steps: throw objective with the cliff spots behind  
      Stromgarde Keep (Wowhead comments).  
    Assisted-by: claude-opus-5-5.  
- [Forever] Remove two items from Common Vendor Items.  
    * High Warlord's Shield Wall 18826 is Sergeant Thunderhorn's stock and  
      Furbolg Medicine Totem 16769 is Gorn One Eye's; both are listed on  
      their vendor again instead of in Common Vendor Items.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Witherbark Mallet and Packaged Tonics.  
    * Witherbark Mallet 216483: zone drop from Witherbark Axe Thrower; it  
      summons the Witherbark Goliath, so it's a cost of Goliath's Wristguards  
      253711 (one per kill per person).  
    * 92519 Ward Restocking: Packaged Tonics object 667686 at Go'shek Farm,  
      added to ObjectDB.  
    Assisted-by: claude-opus-5-5.  
- [Vanilla][SoD][Forever] added objective to Great Bear Spirit A/H  
- [Forever] Fix An Enticing Offer objectives.  
    * 99130 An Enticing Offer: objectives in Wowhead's order (6 Vials of  
      Animal Blood, then 18 Duskweed Petals).  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add the Shade of Eranikus hidden quest.  
    * 96189: hidden quest trigger completed after killing the Shade of  
      Eranikus in the Sunken Temple (Sammy's report, Nov 14).  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add another Sunken Temple hidden quest.  
    * 96188: hidden quest trigger completed after the two dragons before  
      the final boss in the Sunken Temple (Sammy's report, Nov 14).  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add the Avatar of Hakkar hidden quest.  
    * 96190: hidden quest trigger completed after killing the Avatar of  
      Hakkar in the Sunken Temple (Sammy's Contributor Report, Nov 14).  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Atal'alarion's hidden quest.  
    * 96185: hidden quest trigger completed after killing Atal'alarion in  
      the Sunken Temple (Sammy's Contributor Report, Nov 14).  
    Assisted-by: claude-opus-5-5.  
- [Forever] Fix Slimy Menace objectives.  
    * 99128 Slimy Menace: objectives in Wowhead's order (7 Murlocs, then  
      4 Murloc Streamrunners).  
    * Single-item objectives in Elwynn Forest and Felwood use provider  
      instead of providers.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Sunken Temple hidden quests.  
    * 96186, 96187: hidden quest triggers completed after the temple's troll  
      and first two dragon bosses (Sammy's Contributor Reports, Nov 14).  
    Assisted-by: claude-opus-5-5.  
- [Data] Widen Leprithus's retail spawn time.  
    * Leprithus (572): retail description now gives an evening window  
      (20:00-22:00 server time); a player camped its spawn at 22:00. The  
      Classic text keeps 20:00.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Seeking Caitlin is a breadcrumb.  
    * 95737 Seeking Caitlin: breadcrumb to Caitlin Grassman, locked once  
      95647 Lost in the Thicket Things is done.  
    Assisted-by: claude-opus-5-5.  
- WotLK/Raids: Add Lore sections  
- [DB] Rebuilt all dbs to include attunements for testing other flavors.  
- [Forever] Source 155 Mount Hyjal quests.  
    Quests from the Missing DB that Wowhead Forever lists for Mount Hyjal,  
    with givers, coords, objectives and rewards:  
    * 155 quests in mount hyjal.lua, incl. breadcrumbs given in other zones.  
    * 10 quests keep a giver TODO (no giver on Wowhead yet).  
    Assisted-by: claude-opus-5-5.  
- [Vanilla][SoD][Forever] Added a note on how the Ghost Howl spawn works.  
- [Forever] Gilmorian drops Flesheater's Scales.  
    * Gilmorian (14447): Flesheater's Scales 282004, from a player report  
      (#forever-reports, Nov 14); Wowhead has no drop data for it yet.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Umbra to The Drowned City.  
    * Umbra (264172): rare elite with Deep-Dweller's Grips 286662 and  
      Umbral Scaled Belt 286658.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Chain Visions of Another after 93678.  
    * 93679 Visions of Another: sourceQuest 93678 Abridged Notes on  
      Draenethyst, which ends at Magtoor.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Gul'gash to the Riverglades rares.  
    * Gul'gash (259758): rare elite with its spawn points and Gul'gash's  
      Greathammer 281648.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add new Uldaman loot.  
    * Obsidian Sentinel: White Obsidian Wand 274425, Dark Golem Breastplate  
      274428, Rock Sentinel Slicer 274430, Axe of Lingering Dread 274485.  
    * Ironaya: Axe of Inevitable Ruin 274484.  
    * Ancient Stone Keeper: Sandstorm Staff 274431.  
    * Archaedas: Stone Keeper Spire 274432.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Source 143 new quests from Wowhead.  
    Quests that are new in WoW Forever, listed in the Missing DB and on  
    Wowhead Forever, with givers, coords, objectives and rewards:  
    * Azshara (33), Tirisfal Glades (9), Blasted Lands (7), Felwood (6),  
      Dustwallow Marsh (6), Orgrimmar (5) and 21 other zones.  
    * Blackmaw Hold (8), Alcaz Prison (6), The Shaper's Terrace (6),  
      Blackrock Depths, Blackrock Spire, Zul'Farrak, Maraudon (1 each).  
    * Swift as the Wind riding quests, Danitha Morr paladin chain,  
      Kor'kron chain, Pay Dirt!/Deadliest Catch fishing quests.  
    * 24 quests keep a giver TODO (no giver on Wowhead yet).  
    * Silver Wing donations 99191-99199 use cloth costs, not objectives.  
    Assisted-by: claude-opus-5-5.  
- [Data] Make the Mallet of Zul'Farrak an attunement.  
    * Gahz'rilla (483): Mallet of Zul'Farrak 9240 is an attunement instead  
      of a cost in Forever and Classic (before 3.0.8).  
    Assisted-by: claude-opus-5-5.  
- [Logic] Count missing attunement items in costs.  
    * Items used to make an attunement item the character doesn't have yet  
      (e.g. Sacred Mallet for the Mallet of Zul'Farrak) count as costs.  
    Assisted-by: claude-opus-5-5.  
- [Data] Make the Nightbane quest an attunement.  
    * Nightbane (17225): quest 9644 Nightbane is now an attunement instead  
      of a source quest (before 7.1).  
    Assisted-by: claude-opus-5-5.  
- [Logic] Show Attunements whenever the DB has them.  
    * The Attunements window is no longer limited to Classic builds: it  
      opens (and shows its category) only when attunements are cached.  
    * Entries whose requirements are all filtered out (e.g. a quest  
      removed from the game in this flavour) are hidden.  
    Assisted-by: claude-opus-5-5.  
- [Style] Align localization test formatting.  
    * Add the localization test to PowerShell format policies.  
    * Use tab indentation while preserving embedded C# text.  
    Assisted-by: gpt-6.1-sol, gpt-6.1-terra.  
- [Forever] Move the Forever Beta achievement to NYI.  
    * 64283 Played in the WoW: Forever Beta: moved from Character  
      achievements to Never Implemented (.nyi/achievements.lua).  
    Assisted-by: claude-opus-5-5.  
- [Style] Complete solution format fields.  
    * Set the indentation size for traditional solution files.  
    * Set the tab width for XML solution files.  
    Assisted-by: gpt-6.1-sol, gpt-6.1-terra.  
- [Logic] Count cached spells for lower spell ranks.  
    * A known higher rank now marks lower ranks collected even when it was  
      cached in an earlier refresh. Pet spells (e.g. Grimoire of Tainted  
      Blood) are only detected while the pet is out, so a refresh without  
      the pet left their lower ranks uncollected.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add new Razorfen Downs loot.  
    * 3341 Bring the End / 3636 Bring the Light: Purified Ring 270081.  
    * Plaguemaw the Rotting: Decaying Flesh Bands 274380.  
    * Glutton: Abomination Chain 274385.  
    * Amnennar the Coldbringer: Coldbringer Spine 274381.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Make the Tome of Dalaran Lyn's attunement.  
    * Lyn the Ignored (3310): Tome of Dalaran (275989) is an attunement  
      instead of a cost, since it isn't consumed.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add the City of Dalaran entrance coord.  
    * City of Dalaran (2959): entrance coordinate in Alterac Mountains.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Source Partial Mystical Notes quest.  
    * 95384 Partial Mystical Notes: starts from item 213127 (QS) instead  
      of an unknown giver; no longer CREATED.  
    * 213127 Partial Mystical Notes: zone drop from Skullsplitter Mystic.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Let Horde take Important Heirlooms.  
    * 96403 Important Heirlooms: Thom Filch belongs to the Gadgetzan  
      faction, so the quest is available to both factions.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Lock Crimson Crate Delivery after 98245.  
    - Crimson Crate Delivery (98240) can't be taken once Razormaw Needling  
      (98245) is done.  
    Assisted-by: claude-opus-5-5.  
- [Data] Timely Summons quests need Timewalking.  
    - A Timely Summons from Northrend (50318) and from Shattrath (47663)  
      only show during their Timewalking events.  
    - Recompile db/Standard (also covers other uncompiled source).  
    Assisted-by: claude-opus-5-5.  
- [Forever] Source new quest rewards and fixes.  
    - New rewards: Shapeshifter's Helm (270117) for The God Hakkar,  
      Rebel Breastplate and Archer's Leggings for Mai'Zoth, Gryphon  
      Rider's Crop and the Cleansed Vilebranch Icon/Medallion for Saving  
      Sharpbeak, Leggings of Freedom and Sorrow for Jammal'an the Prophet.  
    - Add Jarl Needs a Blade (81570), the Moonsteel Broadsword 217281  
      version.  
    - An Ancient Grudge (96395) is no longer Alliance-only.  
    - Uncommon Herb Seeds also come from Stranglekelp.  
    - Recompile db/Camelot.  
    Assisted-by: claude-opus-5-5.  
- Revert some bad provider<i> to QI conversions on things which cannot be called questlike  
- Revert some bad provider<n> to QG conversions on things which cannot be called questlike  
- [Forever] Fix #2766 Daily Delivery breadcrumb.  
    - Link Young Crocolisk Skins (484) to Daily Delivery (469) as a breadcrumb.  
    Assisted-by: gpt-6-luna, gpt-6.1-terra, gpt-6.1-sol.  
- [Forever] Add the Rog'mar flight path.  
    - Rog'mar, Riverglades (3203) from Grakna <Wind Rider Master>, Horde  
      only.  
    Assisted-by: claude-opus-5-5.  
