# AllTheThings

## [5.4.12](https://github.com/ATTWoWAddon/AllTheThings/tree/5.4.12) (2026-11-14)
[Full Changelog](https://github.com/ATTWoWAddon/AllTheThings/compare/5.4.11...5.4.12) [Previous Releases](https://github.com/ATTWoWAddon/AllTheThings/releases)

- [Forever] Library books inherit their librarian.  
    - The header's librarian and coord are applied to each book quest by  
      an OnInit, so faction-only books no longer repeat them.  
    - The level 30 books (84395-84402) are given by Jennea Cannon  
      (Alliance) and Oran Snakewrithe (Horde).  
    - Milestone quests are listed first.  
    - Recompile db/Camelot.  
    Assisted-by: claude-opus-5-5.  
- [Logic] Use quest starter items for sources.  
    - A quest's popout lists where its starter item (qss) is obtained under  
      Source(s), with the item nested and always shown.  
    - Quests started by an item show the item's icon instead of the quest  
      giver's portrait.  
    - Plotting a quest also plots where its starter item is obtained.  
    - Plotted objects without an icon of their own use their content's  
      icon instead of the default chest.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Recompile db/Camelot.  
    - Covers the WANTED poster, library books, Stormwind Library, Tomb  
      Weed, Call of Air [Skyborne] and Krol'dok zone drops.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add library book givers and fix 579.  
    - Faction-only library book quests (incl. Archmage Theocritus' Research  
      Journal, 79092) list their librarian as giver: Garion Wendell for  
      Alliance, Owen Thadd for Horde.  
    - Stormwind Library (579): Donyal Tovald's coord is 75.2, 30.2.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Name the Forever WANTED poster.  
    - Add object 556670 (WANTED) to ObjectDB with its localized names, so  
      its tooltip shows a name.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Use the Forever WANTED poster.  
    - WANTED: Syndicate Personnel (549) and WANTED: Baron Vardus (566)  
      start from the WANTED poster 556670 in Forever, not 1763.  
    Assisted-by: claude-opus-5-5.  
- [Fill] Stop NPC/Object tooltips listing Things twice. (#2765)  
    - An NPC/Object search result already nests every reference to it, so  
      the NPC and OBJECT Fillers added the same groups again (e.g. a Zone  
      Drop listed plainly and under its 'Zone Drop' header).  
    - The NPC Filler now drops the plain copy of a group it re-adds under  
      its header, and skips Things already listed directly.  
    - The OBJECT Filler skips groups already listed directly.  
    Assisted-by: claude-opus-5-5.  
- [MoP] Krasarang Wilds - Equipment Locker: Note adjustments  
- [Style] Normalize database tool policies.  
    * Define scoped text policies for database Batch and Python tools.  
    * Add missing final newlines to database Batch scripts.  
    Assisted-by: gpt-6.1-sol, gpt-6.1-terra.  
- [Forever] Call of Air [Skyborne] is live.  
    - Call of Air (96136) is on Wowhead Forever and was completed in game,  
      so it's ADDED\_1\_60\_1 instead of CREATED; named [Skyborne] like the  
      Orgrimmar and Thunder Bluff versions.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Krol'dok Stronghold zone drops.  
    - Nine trash drops from Wowhead's Krol'dok Stronghold zone page  
      (287007-287016), including Stretched Footpads and the Krol'dok  
      Warplate pieces.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Tomb Weed is available to all Horde.  
    - Tomb Weed (99142) follows Doom Weed (5482), which is Horde-wide; an  
      Orc completed it, so it no longer requires Undead.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Uncanny Crystal in Un'Goro Crater.  
    - Uncanny Crystal (87492) from Torwa Pathfinder: bring back a Damaged  
      Blue Crystal.  
    - Recompile db/Camelot.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add the new Zul'Farrak loot.  
    - 17 new Forever items from Wowhead's Zul'Farrak drops, under Theka the  
      Martyr, Witch Doctor Zum'rah, Hydromancer Velratha, Gahz'rilla,  
      Nekrum Gutchewer, Sergeant Bly, Ruuzlu, Zerillis and Sandarr  
      Dunereaver.  
    - Recompile db/Camelot (also covers the Tirisfal races and Wall of  
      Water).  
    Assisted-by: claude-opus-5-5.  
- [Forever] Hydromancer Velratha drops Wall of Water.  
    - Wall of Water (274652) drops from Hydromancer Velratha (7795) in  
      Zul'Farrak.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Bandarion Keep follow-ups allow Orcs.  
    - A Righteous Cause (96896), Leonid's Letter (98545), As Above, So Below  
      (99152) and The One That Got Away (99153) use Orc and Undead, like  
      Bandarion Keep (96899); an Orc Warlock completed them.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Unstable Magic in Alterac Mountains.  
    - Unstable Magic (96603) from Archmage Celindra: bring 10 Motes of  
      Unstable Magic, with the Arcane Censer provided.  
    - Recompile db/Camelot.  
    Assisted-by: claude-opus-5-5.  
- Revise more NYI/Unsorted data  
- [Data] Source removed Elemental Unrest quests.  
    - Elemental Unrest: Speak with Captain Anton (27546), and a new  
      invasion section with A Natural Occurrence (25571, 25773), Earth  
      Girls Aren't So Easy (27137, 27138), Fired Up and Not So Good To Go.  
      (27122, 27127), This Blows (27207, 27209) and Water They Up To?  
      (26054, 26990).  
    - Winter Veil: Thanks, But No Thanks (29382, 29383), started by the  
      Gift Receipts and costing the Gaudy Winter Veil Sweater.  
    - Recompile db/Standard, Cata and Mists.  
    Assisted-by: claude-opus-5-5.  
- [DB] Reparsed all of the compiled dbs to include updated localization.  
- [Data] Add a Remix: Wrath of the Lich King placeholder.  
    - New REMIX\_WRATH header (header ID -822) and an Events metadata file,  
      hidden behind CREATED\_12\_2\_7 until the launch patch is known.  
    - The event ID isn't in HolidayNames yet (12.1.5 live, 12.1.7 PTR).  
    Assisted-by: claude-opus-5-5.  
- Fix various reported errors, update some QIs and formatting  
- [Logic] Drop the delayed secret-unit tooltip redraw.  
    - NPC tooltips with secret names are no longer redrawn from addon code  
      while ATT's text loads: secret tooltip lines (e.g. in boss combat)  
      made Blizzard's line handlers error. The next hover shows the text.  
    Fixes #2764  
    Assisted-by: claude-opus-5-5.  
- [Logic] Don't refresh tooltips of secret units.  
    - The delayed refresh for NPC tooltips with secret names skips units  
      whose token is a secret value (e.g. while carrying a passenger), where  
      Blizzard's unit handlers error on the tainted refresh.  
    Fixes #2764  
    Assisted-by: claude-opus-5-5.  
- [Forever] City of Dalaran needs the Sewer Key.  
    - The City of Dalaran (2959) lists the Dalaran Sewer Key (277507) as its  
      attunement, so it shows in the Attunements window.  
    - Recompile db/Camelot.  
    Assisted-by: claude-opus-5-5.  
- [Logic] Attunements respect phases and filters.  
    - Window entries copy phase, u, e, awp and rwp from their group or its  
      ancestors, and go through the group filter, so unreleased Classic  
      phases (e.g. Magisters' Terrace on TBC Anniversary) stay hidden.  
    Assisted-by: claude-opus-5-5.  
- [Data] Add the ICC keepsake quest givers.  
    - Jaina's Locket (24916), Muradin's Lament (24917), Sylvanas' Vengeance  
      (24918) and The Lightbringer's Redemption (24919) are given by Lady  
      Jaina Proudmoore, Muradin Bronzebeard, Lady Sylvanas Windrunner and  
      Uther the Lightbringer.  
    - Recompile db/Standard, Wrath, Cata and Mists.  
    Assisted-by: claude-opus-5-5.  
- [Data] Rebuild the ICC Personal Property chain.  
    - The Sealed Chest (51315) drops from the Lich King on 25-player only  
      and starts Personal Property (24914), which rewards the Unsealed Chest  
      (51316) holding the five keepsakes.  
    - Each keepsake is now the cost of its own quest (24915-24919);  
      Mograine's Reunion is given by Highlord Darion Mograine. The other  
      four givers aren't on Wowhead yet.  
    - Recompile db/Standard, Wrath, Cata and Mists.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add A Tale Spun Around the Fire.  
    - 96078 follows The Drowned City (95775) from Kin'weelay and ends at  
      Master Gadrin in Sen'jin Village.  
    Assisted-by: claude-opus-5-5.  
- [Data] Sylvessa sells Blix's goggles, not Belbi's.  
    - Sylvessa Luminweave (241196), the Horde Brewfest ensemble vendor,  
      sells Blix's Eyesight Enhancing Romance Goggles (34008), not the  
      Alliance Belbi's version (33047).  
    - Recompile db/Standard.  
    Assisted-by: claude-opus-5-5.  
- [Logic] Add an attunement field for instance keys.  
    - attunement = { { "i", itemID }, { "q", questID } } lists what grants  
      entry to an instance, wing or difficulty; any one is enough.  
    - Instance keys (Scarlet Key, Crescent Key, Skeleton Key, Key to the  
      City, Seal of Ascension, Drakefire Amulet, TBC heroic keys) move from  
      cost to attunement, so they no longer fill the content behind them.  
    - Instance-level attunement quests (MC, BWL, Naxx, SSC, TK, Hyjal, BT,  
      Black Morass, Magisters' Terrace heroic) move from sourceQuest.  
    - Attunement items show as needed until the character has one.  
    - New Attunements tooltip line; the Attunements window is now built  
      from the field instead of a hand-kept list.  
    - Recompile db/Camelot, Vanilla, TBC, Wrath, Cata and Mists.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add the Alcaz Operative Insignia toy.  
    - Alcaz Operative Insignia (279471) is combined from 6 Fractured  
      Insignia (279450); listed under Alcaz Prison's rewards.  
    - State Secrets 96376 [H] and 96379 [Steamwheedle] reward the insignia;  
      96379 is given by Rix Xizzix (214954) in Booty Bay.  
    - Name the toy in ToyDB; note the two Mason Connery NPC candidates.  
    - Recompile db/Camelot (also covers 93654 and the WC book coord).  
    Assisted-by: claude-opus-5-5.  
- [Forever] Fix the Secrets of the Dreamers coord.  
    - The Scrolls (409692) holding Secrets of the Dreamers (209846) sit in  
      the cave outside Wailing Caverns; its 52.8, 54.7 coord is on the  
      Kalimdor map, not The Barrens.  
    Assisted-by: claude-opus-5-5.  
- [Data] Source the Spiced Barbed Trout in Skettis.  
    - Spiced Barbed Trout object (233805) under Spires of Arak treasures:  
      contains the trout (114238), dropped by Darting Swift Feather  
      (84013) after it catches a fish.  
    - Fish Gotta Swim, Birds Gotta Eat (9613) costs the trout.  
    - 233805 is mobile, so contributor reports skip its coords.  
    - Recompile db/Standard.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Nerlokh hidden quest 93654.  
    - 93654 completes on its own near Nerlokh in Shen'dralas; no Wowhead  
      page, so it goes with 93655-93659 in Desolace's HQTs.  
    Assisted-by: claude-opus-5-5.  
- [Data] Lockboxes keep their launch timeline.  
    - Mithril Lockbox (5758) and Ornate Bronze Lockbox (4632) get their own  
      ADDED\_1\_1\_0 timeline, so Recipe: Thistle Tea (7678, 10.1.7) no longer  
      sets their awp to 10.1.7.  
    - Recompile db/Standard.  
    Assisted-by: claude-opus-5-5.  
- [Data] Oribos quartermasters don't sell decor.  
    - The five covenant quartermasters in Oribos copy their zone  
      quartermaster's goods minus decor ({"isnt","decorID"} after pop).  
    - Recompile db/Standard.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Mithera's quests follow Forlorn Gardens.  
    - What They've Done to My Peonies (93362) and Word of the Woods (93594)  
      require Forlorn Gardens (93341) (player report).  
    - Recompile the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Data] Blacktalon items need the chapter achievement.  
    - The Blacktalon Quartermaster items keep the Legendary Cloak exception  
      only when an account character has the matching Wrathion chapter  
      achievement; otherwise they count as removed (Remix players can reach  
      Ordos but not these).  
    - Recompile db/Standard.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Finish Shen'dralas quests.  
    - Mithera, Woodwyrd and Kog'thug's quests (93341, 93362, 93594, 93601,  
      93606, 93609), Corpsefeeder's Carapace (93574); Rot and Regret  
      (93404) in Maraudon and Agamaggan's Blood (93604) in Razorfen Downs.  
    - Expanding Horizons (97914) and Making Do (97926) are Alliance only.  
    - Recompile the Forever DB (also picks up the 70938 Wago tables).  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Vindael's quests in Shen'dralas.  
    - Phantasmal Problems (93450), Spectral Iron Ore (93546) and Tempered  
      Expectations (96060) from Vindael (Wowhead Forever, Contributor  
      Report from a Human character).  
    Assisted-by: claude-opus-5-5.  
- [Data] Lock Expedition Cloaks once all are learned.  
    - Expedition Cloaks (70812) can't be picked up after buying the four  
      Renowned Expeditioner's cloaks, so it locks on their sourceIDs.  
    - Recompile db/Standard.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Updated Wago db to 1.60.1.70938.  
    Assisted-by: claude-opus-5-5.  
- [Data] Revendreth treasure weapons aren't Venthyr.  
    - Faintly Smoldering Torch, Sturdy Pitch Fork and Rusty Hand Sickle are  
      generic Revendreth treasure loot; drop them from the Venthyr Transport  
      Network rewards so they no longer require Venthyr.  
    - Recompile db/Standard.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Source Talrendis Point and new reports.  
    - Azshara: Talrendis Point quests from Commander Truesong, Saria  
      Fairmoon and Keldara Sunblade; Blackmaw Hold: Beneath Nordrassil and  
      Get to the Roots of It.  
    - The Coldbringer's Eye [H] (97196), Stick 'Em (95955).  
    - Yeti Skinner on Bartolo's Yeti Fur Cloak; Tidal Bracers and Undertow  
      Legguards on The Curse of the Tides.  
    - Pattern: Black Whelp Tunic drops from Black Dragon Whelps; Blackheart's  
      Vest from Slave Master Blackheart; Waterlogged Burial Shroud from the  
      Drowned City's Primeval Elemental.  
    - Fall of Dun Modr locks once A Grim Task is done.  
    - Recompile the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [SoD][Vanilla] Fixed The Demon Scarred Cloak  
- [Tests] Respect Forever tooltip suppression.  
    * Expect Alive and Spawned rows to remain hidden on Forever.  
    * Keep other flavor, Layer, and SocialProgress toggle checks.  
    * Include the client build in unit-tooltip assertion diagnostics.  
    * Validation: all 14 Lua 5.1 suites and two regression mutations pass.  
    Assisted-by: gpt-6.1-sol.  
- [Forever] Add Wyrmak's Cuirass.  
    - Wyrmak's Cuirass (282008) drops from Lord Captain Wyrmak in Swamp of  
      Sorrows (player report in guild chat).  
    Assisted-by: claude-opus-5-5.  
