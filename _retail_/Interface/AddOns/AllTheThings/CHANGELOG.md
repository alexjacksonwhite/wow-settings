# AllTheThings

## [5.4.17](https://github.com/ATTWoWAddon/AllTheThings/tree/5.4.17) (2026-11-22)
[Full Changelog](https://github.com/ATTWoWAddon/AllTheThings/compare/5.4.16...5.4.17) [Previous Releases](https://github.com/ATTWoWAddon/AllTheThings/releases)

- [DB] Mark the repeat AB mark turn-ins repeatable.  
    * Claiming Arathi Basin (8384, 8393, 8394, 8397, 8398) and Conquering  
      Arathi Basin (8390, 8440, 8441, 8442, 8443) are the repeat turn-ins:  
      the server clears their flag, so they're now repeatable and no longer  
      locked by the one-time quests through altQuests.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Add the Portable Repair Bot.  
    * Portable Repair Bot (287961): reward from the WoW: Forever launch  
      event on the Chinese World of Warcraft site.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Add the Portable Wormhole Generator.  
    * Portable Wormhole Generator (287960): reward from the WoW: Forever  
      launch event on the Chinese World of Warcraft site.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Add coords to Partial Mystical Notes.  
    * Partial Mystical Notes (213127): Skullsplitter Mystic (780) spawn  
      coords in Stranglethorn Vale.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Add Unerring Purpose to Mount Hyjal.  
    * Unerring Purpose (274517) drops from the Forgotten Soldier (249247)  
      in Mount Hyjal; removed from the Missing DB.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Make The Cook in the Cage available to Horde.  
    * The Cook in the Cage (97047) is available to both factions.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Add source quests to two STV quests.  
    * No Honor Among Thieves (79242) follows Cherry for Your Thoughts?  
      (79236).  
    * Returning to Port (97048) follows The Cook in the Cage (97047).  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Add critters to My Little Friends.  
    * My Little Friends (93176): Hay Weevil (217589) in Arathi Highlands  
      and Flesh Picker (217590) in Desolace for objectives 2 and 3, with  
      coords; quest maps now list both zones.  
    * Goblin Lockpicks (78270): Shredded Work Order (210188), which drops  
      when the Venture Co. goblins are killed instead of pickpocketed.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Add the Arbor Tarantula to My Little Friends.  
    * My Little Friends (93176): the Arbor Tarantula Specimen comes from  
      the Arbor Tarantula (217588) critter in Stranglethorn Vale; add it  
      with its coord and Stranglethorn to the quest's maps.  
    * Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Add Trapped Critter to Terror of the Desert Skies.  
    * Terror of the Desert Skies (78830): using the Empty Bait Cage on a  
      critter gives a Trapped Critter (211273), the bait that lures  
      Gharrik. List it as a provider of the objective with a short note.  
    * Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Add Goblin Lockpicks to Forever.  
    * Stonetalon Mountains: Veenix's rogue quest Goblin Lockpicks (78270),  
      the optional Breaching Charge step of The Horn of Xelthos, ported  
      from SoD without the rune lock; removed its items from the Missing  
      DB.  
    * Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Use Forever's Kum'isha quests.  
    * To Serve Kum'isha (2521) and Kum'isha's Endeavors (2522) aren't in  
      Forever: mark them REMOVED\_1\_60\_1. Forever replaces them with 93685  
      (already listed) and the repeatable Kum'isha's Endeavors (93686),  
      added after it.  
    * Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Add Flipfin as the Tip the Scales quest giver.  
    * Stranglethorn Fishing Extravaganza: "Flipfin" (267806) in Booty Bay  
      gives the three Tip the Scales quests (97065, 97066, 97067); they  
      are confirmed in game, so they're ADDED instead of CREATED.  
    * Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Add Season 3 gear to the TBC arena vendors.  
    * Ten TBC arena vendors in Nagrand, Blade's Edge, Tanaris, Netherstorm  
      and Shattrath also sell the Vengeful Gladiator (Season 3) set; list  
      it after Gladiator and Merciless. They already sold earlier seasons,  
      so their phase and timeline stay the same.  
    * Rebuilt the compiled DBs.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Co-authored-by: milotic <al0305@hotmail.com>  
- [DB] List two unsourced Forever items as NYI.  
    * Polished Bronze Safety Goggles (260704) and Restored Leather Hood  
      (281693) are in the Forever client but have no known source yet: add  
      them to a new .nyi/items.lua and remove them from the Missing DB.  
    * Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Use per-trainer racial priest quests everywhere.  
    * Shadowguard, Devouring Plague, Touch of Weakness and Arcane Feedback  
      now use one quest per priest trainer in every flavour, like Hex of  
      Weakness and Returning Home (db239a7770). Classic folded each into  
      one quest (5680, 5679, 5658, 5676) with altQuests, so the other IDs  
      showed up as missing quests.  
    * Standard: removed the ANYCLASSIC combined quests and the NOT  
      ANYCLASSIC wrappers around the per-trainer quests.  
    * SoD and Forever: replaced the combined quests and added the missing  
      per-trainer quests (Forever also gets Hex of Weakness 5656/5657);  
      removed the added quests from Forever's Missing DB.  
    * Clears 78 "Referenced Alternate Quest" Parser warnings.  
    * Rebuilt the compiled DBs.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Gate altQuests that point at other flavours.  
    * Un'Goro (13903, 13889, 13904, 13905), Thousand Needles (25542,  
      25543) and Brewfest (12278, 12306) list alternate quests that only  
      exist outside Classic: gate those altQuests with NOT ANYCLASSIC.  
    * Clamlette Surprise (6610): its alternate 13825 only exists from  
      3.1.0; gate it in Standard and drop it from SoD and Forever.  
    * Clears 22 "Referenced Alternate Quest" Parser warnings.  
    * Rebuilt the compiled DBs.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Use the Horde faction ID on Flayed Demon Skin.  
    * The TBC item DB had minReputation = { "Horde", 0 } on Flayed Demon  
      Skin (20310), which the Parser can't convert; use 67 like the other  
      flavours. Clears two TBC Parser warnings.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Co-authored-by: ImUnicke <imunicke+github@gmail.com>  
    Co-authored-by: milotic <al0305@hotmail.com>  
- [DB] Merge sub results before popping them.  
    * A "sub" finalizes its results, so a "pop" right after it did  
      nothing: add the "merge" the Parser asks for on 38 PvP vendors  
      (Wrath arena vendors in Dalaran and Area 52, the Champion's Hall  
      quartermasters, Krixel Pinchwhistle, and Classic Captain  
      Dirgehammer in Standard and SoD), so their lists drop the season  
      header layer as intended.  
    * Clears the 39 "must be followed by a 'merge'" Parser warnings.  
    * Rebuilt the compiled DBs.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Clean up sym commands the Parser warns about.  
    * Drop the trailing "merge" from six Wrath arena vendors in Dalaran and  
      Netherstorm (Trapjaw Rix, Grex Brainboiler and others).  
    * Combine Lieutenant Rachel Vaccar's four season selects into one  
      select.  
    * Combine the two itemID excludes on the Crudely Wrapped Gift (34077)  
      in Hallow's End.  
    * Same results; clears 11 Parser warnings across TBC-Mists.  
    * Rebuilt the compiled DBs.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Drop the remaining finalize after sub commands.  
    * "sub" already finalizes its results, so a "finalize" right after it  
      does nothing (the Parser warns about it): remove the last ones on  
      Captain Dirgehammer (Stormwind) and Big Zokk Torquewrench  
      (Netherstorm).  
    * Rebuilt the compiled DBs (also covers 595792258a).  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Co-authored-by: ImUnicke <imunicke+github@gmail.com>  
- [DB] Use Forever's Master Angler title ID.  
    * Master Angler (8193) grants title 37 ("Master Angler %s") in  
      Forever, not 1313; removed 37 from the Missing DB.  
    * Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Add the repeatable Shroud of the Winter Wilds.  
    * Winterspring: Evie Whirlbrew's repeatable Shroud of the Winter Wilds  
      (98462) follows 92859 and rewards a Potion of Winterspring  
      Shrouding.  
    * Rebuilt the Forever DB (also covers the paladin chain fix).  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Limit the Aeonas paladin chain to paladins.  
    * The Broken Hammer (79939), A Lost Brother (79940), Orders from the  
      Grand Crusader (79945), A Brother In Need (79946), By The Light's  
      Grace (79963) and Aeonas the Vindicated (79970) had only  
      races = ALLIANCE\_PALADINS: add classes = { PALADIN } so other  
      classes stop seeing them.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Removed a bunch of unnecessary 'finalize' commands following 'sub' commands  
- [Logic] Retail: The AH window now removes it's obsolete auto-open setting once per session instead of every time the window is toggled  
- [DB] Remove mapping from Delve > Special  
- [DB] Add Season 1 gear to the TBC arena vendors.  
    * The 11 TBC arena vendors added for the Merciless set also sell the  
      Gladiator (Season 1) set: list both seasons and gate them from TBC  
      phase 1, ADDED\_2\_0\_3 to REMOVED\_3\_0\_2.  
    * Rebuilt the compiled DBs.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Co-authored-by: milotic <al0305@hotmail.com>  
- [DB] Add Unleashed Swarm to Lapress in Silithus.  
    * Lapress (14473) drops the Unleashed Swarm toy (286573) in Forever;  
      add it with a new spawn point (65.0, 81.0), name it in ToyDB and  
      remove it from the Missing DB.  
    * Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Add Forever's paladin Whisper quest chain.  
    * Felwood: Materials of Significance (81790) with A Newly Discovered  
      Purpose... (81944), The Ritual (81885) and The Price of Hope (82135),  
      which rewards Whisper (221518); ported from SoD without the rune.  
    * Hidden quest triggers 81879, 81883 and 81884 for the chain's talks  
      with Aeonas and Gregory; all removed from the Missing DB.  
    * Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Teach Forever leather helms from patterns.  
    * The six Leather Helm recipes (1255088-1255093) are taught by the  
      world-drop patterns 252814-252819, not by trainers: map them to the  
      patterns in the profession DB and drop them from the Journeyman  
      trainer list, so trainers like Simon Tanner stop listing them.  
    * Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Add Trayexir to Durotar in every flavour.  
    * Trayexir <Weapon Merchant> (10369) in Sen'jin Village sells ten  
      weapons (Wowhead Classic/Forever/retail): add him to Forever, SoD and  
      Standard Durotar, Horde only.  
    * Rebuilt the compiled DBs.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Co-authored-by: milotic <al0305@hotmail.com>  
- [DB] List Egan's Blaster on The Restless Souls.  
    * Egan's Blaster (13289) has an appearance in Forever: list it with  
      The Restless Souls (2/2) (5282), which provides it; removed from the  
      Missing DB.  
    * Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Add the start of Forever's High Order chain.  
    * River Ends (7790) from the Fallen Skyborne in Western Plaguelands  
      and Rapid Escape (8152) from the Argent Wayfinder in Eastern  
      Plaguelands now lead into Argent Arbiter (97986); removed from the  
      Missing DB.  
    * Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [Maps] Find the instance map when the game gives none.  
    * In WoW Forever, C\_Map.GetBestMapForUnit returns nil inside dungeons  
      (e.g. Blackrock Spire), so the Mini List showed nothing. When there  
      is no map but the player is in an instance, use the mapID of the  
      instance ATT knows for GetInstanceInfo()'s instanceID before falling  
      back to the zone text matching.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [TBC] Timeline Don Carlos  
- [DB] Add TBC Merciless Gladiator arena vendors.  
    * Add the 11 arena vendors that sell the Merciless Gladiator set in TBC  
      Classic (Nagrand, Blade's Edge, Tanaris, Netherstorm, Shattrath):  
      TBC phase 3, ADDED\_2\_1\_2 to REMOVED\_3\_0\_2.  
    * Rebuilt the compiled DBs.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
    Co-authored-by: milotic <al0305@hotmail.com>  
- [Forever] Added Ukor's Lost Pack to zone drops  
- [DB] Add Forever rewards to Lethtendris's Web.  
    * Lethtendris's Web (7488, 7489) also offers Satyrhide Armbands  
      (270125) and Warpwood Bracers (270124) in Forever; removed from the  
      Missing DB.  
    * Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Add Incanter's Pantaloons to Pusillin's quest.  
    * Pusillin and the Elder Azj'Tordin (7441) also offers Incanter's  
      Pantaloons (270127) in Forever; removed from the Missing DB.  
    * Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- PTR: Build 71087, Hidden Achievement Triggers  
- [Settings] Hide Alive, Spawned and Layer in Forever.  
    * Forever obfuscates the spawn time and layer in NPC GUIDs, so only  
      add the Alive, Spawned and Layer information types outside Forever.  
    * NPC tooltips skip all three behind a single Forever check.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- PTR: Update Wago  
- [DB] Move Of Mice and Milk to Never Implemented.  
    * Of Mice and Milk (93928) worked during the Forever beta but was  
      removed before launch: move it from Westfall to the Forever NYI  
      quests with a description saying so.  
    * Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Mark unavailable Forever quests removed.  
    * Of Mice and Milk (93928) was only in the Forever beta.  
    * Betrayed (3506, 3507) are no longer offered; the chain continues  
      after 3505 through Seals of the Sin'dorei, An Explosive Gambit and  
      Revenge Exacted, which keeps 3507's rewards.  
    * Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
- [DB] Add Forever Bruiseweed seeds and an HQT.  
    * Uncommon Herb Seeds (268416) also come from Bruiseweed.  
    * Wetlands: hidden quest trigger 98224, completed at 59.9, 39.0  
      (trigger unknown); removed from the Missing DB.  
    * Rebuilt the Forever DB.  
    Assisted-by: claude-opus-5-5.  
    Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>  
