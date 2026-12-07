# AllTheThings

## [5.5.2](https://github.com/ATTWoWAddon/AllTheThings/tree/5.5.2) (2026-12-07)
[Full Changelog](https://github.com/ATTWoWAddon/AllTheThings/compare/5.5.1...5.5.2) [Previous Releases](https://github.com/ATTWoWAddon/AllTheThings/releases)

- [DB] Rebuilt all DBs for localization and release.  
- [Forever] Name the Vectus and Marduk Undermine triggers.  
    * 83975 completes for Vectus and 83974 for Marduk Blackpool: with both  
      killed and only Vectus looted, 83975 was flagged and 83974 was not  
      (screenshot in the Undermine Real thread).  
    Assisted-by: claude-opus-5-5.  
- [Parser] Skip the select helper in SymSelector.  
    * Reading the SymSelector table at PreProcessingSetup parsed every  
      value, so its 'select' helper function logged "Functions are not  
      directly supported". Read the raw values and keep only numeric IDs.  
    * Rebuilt Parser.exe.  
    Assisted-by: claude-opus-5-5.  
- [Timing] Add the /att timing command.  
    * /att timing start, stop and report replace the /run macros.  
    * report takes a row count and 'memory', in either order.  
    * /att timing reload records from the next load and reloads the UI.  
    * The recorder's chat hints name the command instead of the macros.  
    Co-authored-by: ImUnicke <imunicke+github@gmail.com>  
    Assisted-by: claude-fable-5-2.  
- [Forever] Add the King Gordok Undermine Real trigger.  
    * Hidden quest 83964 completes on killing King Gordok in Dire Maul North  
      (Contributor Report in the Undermine Real thread; SpellEffect 1166140).  
      Listed under the Tarnished Undermine Real's Dire Maul daily triggers  
      and removed from the Missing DB.  
    Assisted-by: claude-opus-5-5.  
- [Timing] Add version and stale notes to Report.  
    * Report starts with the ATT version and the WoW version and build.  
    * A stopped recording says how long ago it stopped.  
    * A report with no new runs since the last one says so.  
    Assisted-by: claude-fable-5-2.  
- [Forever] Move EPL coords to Forever's map bounds.  
    * Forever's client widened the Eastern Plaguelands map (UiMapAssignment  
      46733), so coords copied from Classic pointed at the wrong spot, e.g.  
      Khaelyn Steelwing 81.6, 59.2 -> 71.8, 49.5 (Wowhead Forever: 71.8,  
      49.6).  
    * Converted 408 EPL coords across 14 Forever files with the Classic  
      1.15.9 and Forever 1.60.1.71309 map bounds: flight masters, quest  
      givers, rares, objects, Stratholme/Naxxramas/Scholomance entrances.  
    * Kept coords already taken from Forever data (Adon and Augustus writ  
      customers, Nathanos in Tirisfal, Argent Medic 2614, Argent Wayfinder  
      668183, Carrie Hearthfire).  
    * Dropped the duplicate Classic-map spot on Books 463207 and 463208.  
    * Rebuilt db/Camelot (also picks up the Battle Pets locale strings).  
    Assisted-by: claude-opus-5-5.  
- [Fix] Keep re-learned Battle Pets listed.  
    - With Max Copies on, learning the first copy or caging the last one also  
      updates the windows fully, so a header kept visible by a part-owned pet  
      no longer hides it until a manual refresh.  
    Assisted-by: claude-opus-5-5.  
- [Fix] Hide Battle Pet headers once copies are maxed.  
    - With Max Copies on, a copy count change now updates the windows fully,  
      so headers that a part-owned pet kept visible (e.g. Brutallus) hide  
      again once its last copy is learned. Runs once per frame.  
    Assisted-by: claude-opus-5-5.  
- [Feature] Localize the Max Copies Battle Pet option.  
    - BATTLE\_PETS\_MAX\_COPIES\_CHECKBOX and its tooltip in all 10 other  
      locales, each marked to verify.  
    Assisted-by: claude-opus-5-5.  
- [Feature] Show over-limit Battle Pet copy counts.  
    - With Max Copies on, species owned beyond their limit show their count  
      too, also when the limit is 1 (e.g. 3/1 after a lowered limit).  
    Co-authored-by: Eremeir <20992519+Eremeir@users.noreply.github.com>  
    Assisted-by: claude-opus-5-5.  
- [Feature] Track max Battle Pet copies (opt-in).  
    - New General option "Max Copies" next to Battle Pets  
      (Track:BattlePetMaxCopies, off by default, not part of any mode).  
    - With it on, a species is only saved once the game's copy limit is owned  
      (C\_PetJournal.GetNumCollectedInfo); collected and totals are unchanged.  
    - Owned species below their limit show "(2/3)" after their name, stay  
      listed while Collected Things are hidden, and the Owned Pets tooltip  
      heading shows owned/limit. MaxCopyExceptions overrides a wrong limit.  
    - Adding or removing a copy refreshes the species rows.  
    - Locale strings for the option (English only).  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add the Resurged Axe to Drowned City.  
    - Resurged Axe (287006) drops from Drowned City trash (Wowhead Forever),  
      now in the dungeon's Zone Drops; pruned from the Missing DB.  
    - Rebuilt the Forever DB (also picks up the Battle Pets window strings).  
    Assisted-by: claude-opus-5-5.  
- PTR/Eclipse: The Radiant Core Renown Quartermaster  
    - Plus a couple of Quests and Treasures  
- [Fix] Delay the built-in extension notice.  
    * The "now built into ATT" notice for an installed extension (such as  
      ATT-Window-Battle-Pets) now prints 3 seconds after ATT is ready,  
      instead of during addon loading where other login text buried it.  
    Assisted-by: claude-opus-5-5.  
- [Fix] Reuse an existing Battle Pets PetType class.  
    * The ATT-Window-Battle-Pets extension defines a PetType class when it  
      loads (after ATT), so with it still installed the built-in window's  
      own PetType reported a duplicate class and a non-unique class key.  
    * Define PetType only when the Battle Pets window is first built, and  
      reuse the extension's class if it already exists.  
    * Add app.GetClassConstructor(className, classKey) to look up a class  
      that is already defined.  
    * Test both paths: the extension's class reused, and ATT's own class.  
    Assisted-by: claude-opus-5-5.  
- [Feature] Build the Battle Pets window into ATT.  
    * The Battle Pets window from the ATT-Window-Battle-Pets extension  
      is now part of ATT (src/UI/Windows/Battle Pets.lua), loaded in  
      every flavour: species listed under their pet family, with  
      /attbattlepets and /attpets, and as a Dynamic Category in Classic.  
    * Move its ten pet family icons into assets/.  
    * A one-time fix moves the extension's saved window settings and  
      profile layouts ("/attbattlepets") to the new "Battle Pets" window.  
    * If the extension is still installed, ATT skips its window and  
      commands and says it can be disabled or uninstalled.  
    * Add the BATTLE\_PETS\_TOOLTIP and ADDON\_NOW\_BUILT\_IN strings; the  
      code falls back to English until the locales are rebuilt.  
    * Extend the window suffix migration test to cover the move.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add the Alliance Wild Leather Vest HQT.  
    * Hidden quest 82657 (Wild Leather Vest [A], SoD copy) completes with  
      Wild Leather Vest [A] (2849) in Feralas, like 82656 does for Horde  
    Assisted-by: claude-opus-5-5.  
- [Perf] Update the Mini List in slices.  
    * The full Update of the Mini List ran in one frame, up to 53 ms in a  
      delve. It now uses the pausable Update of the Main list.  
    * When the window gets other data during a walk (a zone change), that  
      walk is dropped and one for the new data begins, with its own rows.  
    * A group whose walk was cancelled loses its TLUG, so a cached zone  
      which is shown again gets Updated.  
    * The rows of a pausable window are built in the frame after its walk  
      ends, which kept the last frame of a walk over its budget before.  
    Assisted-by: claude-fable-5-2.  
- [Forever] Add the Alzzin Undermine Real trigger.  
    * Dire Maul's Alzzin the Wildshaper (11492) daily kill flags hidden  
      quest 83963, listed under the Tarnished Undermine Real  
    Assisted-by: claude-opus-5-5.  
- Fix Talebound vendor rewards, fix some minor errors  
- [Forever] Add the Zevrim Undermine Real trigger.  
    * Dire Maul's Zevrim Thornhoof (11490) daily kill flags hidden quest  
      83962, listed under the Tarnished Undermine Real  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add the Hydrospawn Undermine Real trigger.  
    * Dire Maul's Hydrospawn (13280) daily kill flags hidden quest 83961,  
      listed under the Tarnished Undermine Real with the other DM bosses  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add the Lethtendris Undermine Real trigger.  
    * Dire Maul's Lethtendris (14327) daily kill flags hidden quest 83960,  
      listed under the Tarnished Undermine Real next to Pusillin  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add the Pusillin Undermine Real trigger.  
    * Dire Maul's Pusillin (14354) daily kill flags hidden quest 83959,  
      listed under the Tarnished Undermine Real with the other bosses  
    Assisted-by: claude-opus-5-5.  
- [Data] Source four BfA vendor consumables.  
    * Anchor Drop (163149), Rockskip Mineral Water (159867), Scroll of  
      Subsistence (163692) and Seafarer's Biscuit (163051) move from  
      Unsorted to the BfA common vendor items, with their sellers from  
      Wowhead (coords not added yet)  
    Assisted-by: claude-opus-5-5.  
- [Docs] Add GitHub SSH and signing guides (#2751).  
    - Document SSH login, SSH and GPG commit signing, and Sourcetree setup.  
    - Recommend separate RSA-3072 login and signing keys locally and in 1Password.  
    - Compare SSH key and signature sizes and explain the P-256 and Ed25519 caveats.  
    Assisted-by: gpt-6.1-sol, gpt-6.1-terra, gpt-6.2-astra.  
- [Forever] Open Leonid's Letter to all Horde.  
    * Leonid's Letter (98545) is available to every Horde race, not only  
      Orcs and Undead (a Tauren druid was offered it)  
    Co-authored-by: milotic <al0305@hotmail.com>  
    Assisted-by: claude-opus-5-5.  
- [Forever] Open A Righteous Cause to all Horde.  
    * A Righteous Cause (96896) is available to every Horde race, not only  
      Orcs and Undead (a Tauren druid was offered it)  
    Co-authored-by: milotic <al0305@hotmail.com>  
    Assisted-by: claude-opus-5-5.  
- [Data] Make the Dalson keys quest starters.  
    * Locked Away (5059, 5060) is started from the Outhouse and Locked  
      Cabinet with the Dalson Outhouse Key (12738) and Dalson Cabinet Key  
      (12739); the keys are now quest starters (qs) instead of item  
      providers, which compiled as provided items and hid that the quests  
      need them  
    * Forever and Standard (Classic Era compiled; SoD/TBC/Wrath not rebuilt)  
    Assisted-by: claude-opus-5-5.  
- [Data] Add Counterspiral Wooden Stairs decor.  
    * Devin Slatesmith's wooden decor list gains Counterspiral Wooden  
      Stairs (287521, added in 12.1.7)  
    * Devin Slatesmith in Founder's Point uses his own NPC ID (257332)  
      instead of Fel'orei Moonstrider's (257321)  
    Assisted-by: claude-opus-5-5.  
- [Data] Add the Elegant Tied-Left Curtain decor.  
    * Balen Starfinder's elven decor list gains Elegant Tied-Left Curtain  
      (287524, added in 12.1.7); its twin 246431 is now named Elegant  
      Tied-Right Curtain  
    Assisted-by: claude-opus-5-5.  
- [Forever] Reward Greater Mender's Potion in Reagent Run.  
    * Badlands Reagent Run II (2501 Alliance, 2203 Horde) teaches Greater  
      Mender's Potion (1251744) in Forever instead of Restorative Potion  
      (11452), per an in-game report and Wowhead Forever's quest rewards  
    Assisted-by: claude-opus-5-5.  
- [Forever] Limit trainer poison recipes to Rogues.  
    * The 19 Poisons recipes carry the Rogue class themselves, so the rogue  
      trainers that pop them from the Poisons header no longer show them  
      to other classes (they lost their skill filter when class skill  
      lines stopped mapping to a profession)  
    Co-authored-by: milotic <al0305@hotmail.com>  
    Assisted-by: claude-opus-5-5.  
- [Perf] Build large tooltip results in slices.  
    * A tooltip for a Currency or Item which buys 100+ Things (Honor,  
      Conquest, Mark of Honor) froze the game while its result was built.  
    * Such a result is now built over many frames, 10 ms each. Until it is  
      done the tooltip shows a Loading line, then refreshes itself.  
    * The clone, nest, Fill, Update and sort of the result can all pause.  
    * The Update may pause inside a BoE Item: the filter is put back first.  
    * Mark of Honor and Bronze list their purchases in tooltips again, and  
      their "view in a popout" note is hidden once they do.  
    * The sort of such a result is stable, so equal entries keep their order.  
    * Recordings name long stretches without a pause and slow tooltip  
      Information Types. SetBackgroundSearchBudget is there for testing.  
    Assisted-by: claude-fable-5-2.  
- [Forever] Open Bandarion Keep to all Horde.  
    * Bandarion Keep (96899) is available to every Horde race, not only  
      Orcs and Undead (a Tauren druid accepted it)  
    Co-authored-by: milotic <al0305@hotmail.com>  
    Assisted-by: claude-opus-5-5.  
- Unremove WoW's 22nd Anniversary, it's still ongoing  
- [Forever] Open Rear Guard Patrol (2/2) to all Horde.  
    * Rear Guard Patrol (2/2) (99156) is available to every Horde race,  
      not only Orcs and Undead (a Tauren druid accepted it)  
    Co-authored-by: milotic <al0305@hotmail.com>  
    Assisted-by: claude-opus-5-5.  
- [Data] Add Sellemental's decor in Dalaran.  
    * Sellemental (275126) in the hidden Postmaster's Office of Legion  
      Dalaran sells Premium Parcel, Postage Paid (284863) for 500g and  
      200 Order Resources (added in 12.1.7)  
    * Map coord left as a TODO until the room's UiMap ID is in the data  
    Assisted-by: claude-opus-5-5.  
- [Forever] Sell Serrated Knife at Abigail Sawyer.  
    * Abigail Sawyer (4604) in Undercity sells Serrated Knife (287063) in  
      limited supply, like the other bow merchants  
    Assisted-by: claude-opus-5-5.  
- [Perf] Rebuild dynamic windows after the walk.  
    * A Dynamic Category rebuilt its whole window inside the sliced Update of  
      the Main list, which made those slices run past their budget.  
    * During a sliced Update it now uses the totals its window has, and the  
      windows with a pending Update are rebuilt afterwards, one each frame.  
    * The new totals are then applied to the category and its parent groups.  
    * An Update done in one go still rebuilds the windows inside of it.  
    Assisted-by: claude-fable-5-2.  
- Fix some reported errors  
- [Fix] Skip secret source names and stale prices.  
    * Shared vendor Source lines skip names the game marks secret instead of  
      erroring in AbbreviateString.  
    * GetAuctionPrice ignores non-number entries left by older scans.  
    Fixes #2829  
    Fixes #2828  
    Assisted-by: claude-opus-5-5.  
- [Forever] Open Hides for the Forsaken to all Horde.  
    * 97558 Hides for the Forsaken is offered to every Horde race (seen on a  
      Tauren druid by milotic).  
    Co-authored-by: milotic <al0305@hotmail.com>  
    Assisted-by: claude-opus-5-5.  
- [Forever] Limit Grimand Elmore to Human warriors.  
    * 1700 Grimand Elmore is Human-only like its siblings 1703 (Night Elf)  
      and 1704 (Dwarf, Gnome), so other races no longer get a breadcrumb  
      warning for it on 1705 Burning Blood.  
    Fixes #2797  
    Assisted-by: claude-opus-5-5.  
- [Forever] Sell the Honored Argent Dawn recipes.  
    * Quartermaster Miranda Breechlock sells 19446, 19216, 19203 and 19442  
      at Honored (seen in game by seraniel).  
    Assisted-by: claude-opus-5-5.  
- [Tools] Export one JSON record per line.  
    - Keep each record compact on its own line in four JSON data snapshots.  
    - Normalize the ID list and record SDK metadata formatting rules.  
    - Update both exporters and their bundled Windows x64 executables.  
    Assisted-by: gpt-6.2-sol, gpt-6-luna, gpt-6.2-astra.  
- [Forever] Add the last Scholomance Undermine HQTs.  
    * 83971 Kirtonos the Herald, 83972 Jandice Barov, 83973 Rattlegore  
      (reported in game by seraniel).  
    Assisted-by: claude-opus-5-5.  
- [Forever] Limit the Goldshire hunter chain to Humans.  
    - Taming the Beast (94792, 94863, 94864) and Training the Beast (94793)  
      from Josephine Carson in Goldshire were Alliance-wide, so Dwarf and  
      Night Elf hunters saw them next to their own chains. Forever's  
      CharBaseInfo allows Alliance hunters for Human, Dwarf, Night Elf and  
      Skyborne; the others tame in Dun Morogh, Teldrassil and Zephras Isle,  
      so this chain is Human-only. Number the three steps (1/3)-(3/3).  
    Assisted-by: claude-opus-5-5.  
- [Forever] Make Sentinel Amarassan Horde-only.  
    - Sentinel Amarassan (5916) in Stonetalon Mountains is friendly to the  
      Alliance (Darnassus) and her Shapeshifting Sentinel's Strides  
      (284403) bind on pickup (Wowhead Forever), so only Horde can get it.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Source A Taste of Darkness in Duskwood.  
    - A Taste of Darkness (95771) was hidden as not yet live, but players  
      have its Unholy Icon (270298) reward. Wowhead Forever lists Ada  
      Gelhardt (205153) in western Duskwood as its giver (Alliance), so  
      move it from Elwynn Forest to Duskwood with her coord.  
    Assisted-by: claude-opus-5-5.  
- [Perf] Keep faction objects between scans.  
    * The scan for newly collected factions runs on every UPDATE\_FACTION.  
    * It keeps each uncollected Faction object and its max standing.  
    * Both are dropped on a collection refresh and on new settings.  
    * A faction missing from the database is reported once, not each scan.  
    Assisted-by: claude-fable-5-2.  
- [Perf] Update the Main list in slices.  
    * A full Update of the Main list runs in a coroutine, 20 ms each frame.  
    * The list keeps its rows (or shows its header) until the Update is done.  
    * It starts while the list is closed once costs are known, 8 ms a frame.  
    * ForceUpdate still updates in one go; a forced Update restarts the walk.  
    * The profile string and Random window finish a paused Update first.  
    * A DirectGroupUpdate in a window being updated is applied afterwards.  
    Assisted-by: claude-fable-5-2.  
- [Forever] Add Altsoba Ragetotem to Felwood.  
    - Add Altsoba Ragetotem (10379) <Weapon Merchant> at Bloodvenom Post,  
      selling ten weapons (Battle Staff through War Staff), from an  
      in-game screenshot; ID, title and coord from Wowhead Forever.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Azshara objective sources.  
    - Add droppers and coords to 18 Azshara quest objectives: A Monumental  
      Task, An Explosive Gambit, Deadliest Catch, Felfire Burn, Home on the  
      Range, Ley of the Land, Long Walks on the Beach, Master Feardred,  
      Scalebeard, Seals of the Sin'dorei and Toil and Trouble.  
    - Add ObjectDB entries for Fel Mote (507731), Satyrweed Bramble  
      (507746), Mark of the Queen (525677) and Loose Sand (556367).  
    - Sources: Wowhead Forever item, NPC and object pages; models from  
      wago.tools GameObjectDisplayInfo (1.60.1.71309).  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Winterspring objective droppers.  
    - Shroud of the Winter Wilds (92859, 98462): Chillwind Chimaera Fur  
      drops from the Chillwind Chimaera/Ravager and Fledgling Chillwind,  
      Winterspring Owl Feather from the Winterspring Owl/Screecher.  
    - Too Bad to Bear (97404): Kuroma's Head and Kamuro's Head drop from  
      Kuroma (269275) and Kamuro (269276), with their coord.  
    - Sources: Wowhead Forever item and NPC pages.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Felwood objective droppers.  
    - A Sampling of Putrescence (86577): Putrescent Bear Organs drop from  
      the Angerclaw Bear/Grizzly/Mauler, Putrescent Wolf Organs from the  
      Felpaw Wolf/Scavenger/Ravager (Wowhead Forever).  
    - Chieftain Bloodmaw (87346): Bloodmaw's Basher drops from Chieftain  
      Bloodmaw (9462), with his coord (Wowhead Forever).  
    Assisted-by: claude-opus-5-5.  
- [Perf] Cache the Never Implemented list in slices.  
    - Runners get RunPausable: the function runs in a coroutine and continues  
      next frame once it has used its time budget for the frame.  
    - The Never Implemented list is cached, flagged and given its parents in  
      20 ms slices, after the other hidden lists.  
    - CacheFieldsPausable accepts skipMapCaching.  
    - Retail: its 113 ms frame at login becomes 7 frames of up to 20 ms.  
    Assisted-by: claude-fable-5-2.  
- [Perf] Pause the database caching each frame.  
    - The root categories are cached inside a coroutine which pauses once a  
      frame has spent 20 ms, instead of one whole category per frame.  
    - app.CacheFieldsPausable caches a group with a check which may yield.  
    - Any other CacheFields call finishes a paused caching first.  
    - Runners get RepeatNextFrame, so a step can continue next frame ahead  
      of what is queued behind it.  
    - Retail: the longest caching frame drops from about 320 ms to 32 ms.  
    Assisted-by: claude-fable-5-2.  
- [Perf] Load the database progressively by default.  
    - The handlers which build and cache the category data each run in  
      their own frame on the Event Runner unless Instant was chosen.  
    - /att use-progressive-loading now switches from the default to Instant  
      and back; the chat reminder only shows when Progressive was chosen.  
    - Retail: the longest login frame drops from about 585 ms to 320 ms.  
    Assisted-by: claude-fable-5-2.  
- [Forever] Open The Cult of the Damned to all Horde.  
    - The Cult of the Damned (96897) from Hadric Harlson in Tirisfal Glades  
      was limited to Orc, Undead and Troll like Remnants of War (96898);  
      Wowhead Forever lists it as Horde with no race restriction.  
    Co-authored-by: milotic <al0305@hotmail.com>  
    Assisted-by: claude-opus-5-5.  
- [Forever] Open Remnants of War to all Horde races.  
    - Remnants of War (96898) from Hadric Harlson in Tirisfal Glades was  
      limited to Orc, Undead and Troll, but a Tauren could take it and  
      Wowhead Forever lists it as Horde with no race restriction.  
    Co-authored-by: milotic <al0305@hotmail.com>  
    Assisted-by: claude-opus-5-5.  
- [DB] Add Oliver Dwor to Tirisfal Glades.  
    - Add Oliver Dwor (2136) <Apprentice Weaponsmith> in Brill to Retail,  
      the Classic flavours, Season of Discovery and Forever, selling the  
      eight basic weapons 2488-2495 (Wowhead Classic, Retail and Forever).  
    - Retail uses his post-Cataclysm coord; the compiled Classic DBs also  
      pick up the es/mx locale updates.  
    Co-authored-by: milotic <al0305@hotmail.com>  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add the harness to the Battered Leather set.  
    - Battered Leather Harness (2370) is sold by all six vendors of the  
      Battered Leather set (Wowhead Forever), but the set left it out, so  
      Eliza Callen (2137), Varg Windwhisper (3079) and Cutac (3166) were  
      missing it.  
    - Add it to the set and drop the per-vendor copies on Lauren Newcomb  
      (4558), Morgum (3321) and Grod (3093).  
    - The compiled DB also picks up the es/mx locale updates.  
    Co-authored-by: milotic <al0305@hotmail.com>  
    Assisted-by: claude-opus-5-5.  
- [Perf] Cache the database one category per frame.  
    - The root categories are nested in one Event Runner step, then each one  
      gets its own step to assign parents and cache its fields.  
    - OnDataCached fires after the last category, so its handlers and the  
      OnLoad sequence still see a complete cache.  
    - Retail: the PLAYER\_LOGIN frame drops from about 1575 ms to 585 ms.  
    - The largest category still takes about 320 ms in one frame.  
    Assisted-by: claude-fable-5-2.  
- [DB] Add the Forever Peacebloom node 657382.  
    - Peacebloom (657382) is a 1.60.1 herb node in Durotar, Mulgore,  
      Tirisfal Glades, Silverpine Forest and Zephras Isle that gives  
      Peacebloom and Commonplace Herb Seeds (Wowhead Forever).  
    - Add its ObjectDB entry (same model and names as Peacebloom 1618).  
    Co-authored-by: milotic <al0305@hotmail.com>  
    Assisted-by: claude-opus-5-5.  
- PTR/Eclipse: The Mantle Vault, Initial work  
    - Partial work on the initial quest chain  
    - A couple of Treasures, Rares, Battle Pets  
    - Exploration Nodes  
    - Zone Achievements (Partial)  
    - Placeholder data for the rest of the headers  
- [Locale] Es and Mx checks  
- [Perf] Stop scanning every recipe on SPELLS\_CHANGED.  
    - Recipes with a teachSpellID are collected once, after the data is cached,  
      instead of searching every recipe on each SPELLS\_CHANGED.  
    - SPELLS\_CHANGED is only registered when such recipes exist, which is  
      only the Forever beast training recipes.  
    - The refresh and the event share one check of the known teach spells.  
    Assisted-by: claude-fable-5-2.  
- [Tooltip] Don't match same-named objects on other maps.  
    * Classic flavours look up object tooltips by name. When only one  
      object in the DB had that name, it always matched, even when ATT  
      places it on another map. A Torn Scroll in Blackrock Depths showed  
      the Eastern Plaguelands Torn Scroll (177667) and Hameya's Plea.  
    * The single match now needs its coords, mapID or maps to include the  
      current map; objects with no known location still match.  
    Assisted-by: claude-opus-5-5.  
- PTR/Eclipse: Darkspear Troll Paladins, unlocking questline  
- PTR/Eclipse: Night Elf Paladins, unlocking questline  
- [Forever] Hide the Silithus AQ war effort quests.  
    * Mark the 56 Silithus quests that the Standard DB gates behind the  
      Ahn'Qiraj phase (Field Duty, Target/Scout Report and turn-in  
      repeatables, the Templar summons, the Battlegear rewards, The Perfect  
      Poison and A Humble Offering) as CREATED\_1\_60\_1, so ATT hides them  
      until the AQ war effort is live in Forever.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Release Kania's recipes in the profession DB.  
    * Kania (15419, Silithus) already sells these in Forever, but their  
      profession DB entries sat in the commented-out unreleased block, so  
      they compiled without a skill line or skill level.  
    * Move Lesser Mana Oil, Wizard Oil, Enchant Cloak - Greater Fire and  
      Greater Nature Resistance (enchanting) and Enchanted Runecloth Bag  
      (tailoring) into the live ITEM sections.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add Aendel Windspear's new patterns.  
    * Aendel Windspear (15293, Silithus) sells 12 new leatherworking  
      patterns with Cenarion Circle reputation: Bileblister,  
      Broodwatcher's, Hivethrasher's and Scalegut claws/clenchers at  
      Friendly, belts and boots at Honored (275586-275597).  
    * Link each pattern to its recipe (1297126-1297137) in the Forever  
      leatherworking profession DB and prune them from Missing Items.  
    Assisted-by: claude-opus-5-5.  
- [Debug] Time runner steps and event handlers.  
    - While recording, each function a runner executes gets its own row  
    - Steps are named after the file and line which queued them  
    - Event handlers are named by event and registration order  
    - Immediate events are broken down per handler as well  
    Assisted-by: claude-fable-5-2.  
- [Feature] Let the Rare Macro name cache be cleared.  
    * Save the Rare Target Macro's seen NPC names and instance Rare names in  
      AllTheThingsAD with the other name caches, and move 5.5.1's copies  
      out of ATTAccountWideData on load.  
    * Add a Clear Saved Names button under the option; its tooltip shows  
      how many names are saved and roughly how much memory they use.  
    * Settings buttons can add tooltip lines when shown (OnTooltip).  
    Co-authored-by: ImUnicke <imunicke+github@gmail.com>  
    Assisted-by: claude-opus-5-5.  
- [Style] Unify PowerShell formatting rules.  
    - Apply the 5.1 format and LF attributes to every PowerShell script.  
    - Select PowerShell scripts by extension in EditorConfig validation.  
    Assisted-by: gpt-6.2-sol.  
- [Style] Use the PowerShell 5.1 format.  
    - Apply UTF-8 BOM and LF to the MiniJSON notice script.  
    - Include the script in the shared PowerShell format checks.  
    Assisted-by: gpt-6.2-sol, gpt-6-luna, gpt-6.2-astra.  
- [Forever] Link the Shadowgale Squirrel pet species.  
    * Map item 280347 (Shadowgale Squirrel, sold by Vayn Moongaze at  
      Revered with the Nightclaw Druids) to battle pet species 5135.  
    * Prune species 5135 from the Forever Missing Pets list.  
    Assisted-by: claude-opus-5-5.  
- [Search] Keep header filter flags on cloned Things.  
    - Search results wrap headers in visual headers, which drop pvp, pb  
      and sr, so Things flagged only through a header (e.g. the PvP root's  
      battleground achievements) ignored those filters.  
    - Each cloned Thing now takes pvp, pb and sr from its original parents,  
      so the Added With Patch window hides PvP content with PvP turned off.  
    Co-authored-by: Eremeir <20992519+Eremeir@users.noreply.github.com>  
    Assisted-by: claude-opus-5-5.  
