# Changelog

## 1.0.7

- Inside a dungeon the panel opens on that dungeon's quests, the ones in your log first (named after the step you're on, and never hidden by "My level"); leaving puts back what it showed before, unless you picked something else meanwhile. Dying and running back doesn't switch it.
- With OneForAll installed, the panel also shows beside OneForAll's window (inside a dungeon its map key opens that window instead of the world map). Drag it to move it; that spot is remembered separately from the one beside the log. `/qc oneforall` turns it off.
- Clicking a Browse result opens its chain with that quest's card already open (no second click). A chain you've started opens on the step you're at, the one its row and tooltip describe. A card for a step you've done says so.
- In a group, a small person icon on a quest means someone in your group is on it; hover it to see who and whether they're ready to turn it in. In Browse it shows on a chain when someone is on any of its steps (and "My level" never hides a chain your group is on). Works when they run QuestChain or Questie. `/qc group` turns it off (and stops sharing your quest log with the group).
- A quest you're on shows your progress from the quest log ("0/1 Zalfan Moonshadow slain") when you hover it, and its card now says you're on it (or ready to turn it in), with the same progress. A failed escort or timed quest says so. In Browse, a chain you're midway through is about the step in your log (hover and click), and "My level" never hides a chain you have a quest from.
- A quest's tooltip and card say which factions it gives reputation with, and how much ("Reputation: Kirin Tor +250, Brotherhood of the Horse +150"; the base amount, before bonuses like Diplomat).
- A quest's tooltip and card say when it's Alliance only or Horde only, with the faction's emblem, and which races when only some can take it ("Horde only: Orc, Tauren, Troll" on Compendium of the Fallen). In a dungeon's list those quests have the emblem before their name. Quests both sides get from their own NPC (Tabetha's Task from the mage trainers, the library quests from Garion Wendell or Owen Thadd) now name your side's. Additional Runecloth (Mulgore) is a Horde quest, and 7 newer Forever quests have the side Questie gives them now (An Ancient Grudge is for both sides).
- Quest givers and turn-ins inside a dungeon (like Belnistrasz in Razorfen Downs) now say "(inside)" and link to the dungeon's entrance: click for a waypoint there.
- Click a dungeon's entrance on the world map (Blizzard's or OpenMap's) to list the quests for that dungeon, as picking it under Browse > Zones does. The list says where the entrance is, tags quests given inside the dungeon ("inside Razorfen Downs"), and the tooltip says which step of a chain is for the dungeon. Back now goes one step back through what the panel showed (your log, a list, a chain, with its card still open) and its tooltip says where it goes.
- While browsing, the header button reads "My log" instead of "Close" (it never closed the panel: it goes back to the chain of the quest selected in your log), and its tooltip says so.
- A list with everything filtered out says which filters hid them ("All 16 hidden by filters (My level): untick to see them") instead of "Nothing found".
- Error log: if QuestChain itself hits a Lua error, it's kept (with when and where) in your saved settings. `/qc errors` shows it, `/qc errors clear` empties it. Handy when reporting a bug.

- Fixed after an audit of quests marked "You can take it now" that the quest giver doesn't offer:
  - Reputation rules only written in the quest text now count: Buying Friendship: Magram/Gelkis needs Neutral with that clan, and Forever's Desolace centaur quests need Friendly ("Maintain your reputation with the Gelkis").
  - A faction you haven't met yet counts as Neutral (as Questie does) instead of as met, and says "not met yet".
  - Breadcrumbs are gone once you've done or picked up the quest they lead to (Fiora Longears, Raven Hill, The Greenwarden, ...).
  - Stranglethorn's Chapter I-IV (and An Easy Pickup, Love Song for Narain) only while their main quest is in your log.
  - Skyborne-only quests (Zephras Isle, Learning to Ride there) are no longer shown to other races, and Skyborne characters see their own quests (Alliance and Horde Skyborne apart).
  - When your quest log is full (40), quest tooltips and Browse say so.
  - About 300 quests Questie marks as not in the game (duplicates, never added, region-only) are left out.
  - A chain you've started counts under the zone where its next quest is given (The Legend of Stalvan: Westfall, not Duskwood).
  - Quests that start from a dropped item say so instead of "You can take it now".
  - A Donation of Runecloth (Mulgore) is a Horde quest.
  - Forever quests from an NPC that only one quest sends you to ("locate Nerlokh near the Valley of Bones") need that quest first: Nerlokh's and Orgrul's Valley of Bones quests and about 30 more. The requirement says "likely", because no source lists it.
  - A requirement that can't be checked (a faction you haven't met) shows "?" and the quest says "Probably available" instead of "You can take it now", and isn't counted or lit green.
  - Quests without a known required level (new Forever quests) no longer count as available at any level: the required level is taken as about 5 below the quest's level, and said so.
  - A breadcrumb you passed by (its follow-up is in your log) no longer shows as "Completed" or counts as chain progress.
  - Reputation changes (from kills) update the panel right away. A collapsed quest log header no longer hides a full log.
  - The Gelkis Valley of Bones finale (A Cleansing Cry, Test Your Theory, Khan Jehn, Checking Things Out) is no longer "Horde only".
  - Holiday quests are back (Questie hides them outside their event only), and An Unfortunate End (Duskwood).
  - Mob levels and drop chances leave out creatures that barely drop the item.
  - "Needs: turn in X" when the quest you need is done but not handed in. Browse lists "Quests in <zone>".

## 1.0.6

- Dungeons: search a dungeon or raid by name in Browse, or pick it under Zones >, to see the quests for it, each listed from the first quest of its chain, with the zone where that starts, so the prerequisites are easy to find. Quests for a dungeon have the world map's dungeon entrance icon left of their name (in Browse, any chain that leads to a dungeon has it) and a tag in their details and tooltip ("Dungeon: The Drowned City"). Forever's new dungeons included. The empty search box now says what you can search for: "Search a quest, zone or dungeon".
- Quests whose quest giver isn't known yet say so in their details. About 50 more quests (Forever's new zones and dungeons) got their quest giver, map position and chain from ForeverChanges.
- Fixed after a full audit of the panel and its data:
  - Quests with every objective done now show "ready to turn in".
  - An either/or choice you didn't take no longer keeps a chain open ("Left: 1 quest" forever); it counts as done.
  - Browse rows of a chain you've started: the tooltip is about the next step (the one the row's level, mobs and colour are for), and says a click opens the chain.
  - The zone counts update as soon as you accept or turn in a quest or level up; the zone picker sorted by "Available now" opens at the top.
  - Quests started by an item that drops (Sharptalon's Claw and about 380 more) say so ("Starts from an item: ...") and aren't counted as quests to pick up.
  - Escort and event quests (Rescue OOX-17/TN!, Missing In Action, ~150 more) were wrongly left out of the zone counts; Camping 101 and Alterac Valley battleground quests are now left out.
  - Coordinates: about 290 quest givers and turn-ins had lost half of their map position (no waypoint); quests inside dungeons showed "(-1, -1)"; Dun Morogh givers had no zone.
  - Alterac Mountains quests were filed under "Alterac Valley" (the battleground).
  - Riverglades: Alliance quests no longer need a Horde quest first (Apple of My Eye, A Few Furs for Friz).
  - Zephras Isle quests of one side no longer show for the other.
  - A quest in your log always shows its chain, even when its class/race data doesn't match you.
  - Wording: "waiting on an earlier quest or a requirement" (it counts reputation and skill too), "A step of this chain leads to it".
- Where to level: Browse's zone picker shows, per zone, how many quests and chains you can pick up right now from a quest giver: exactly the rows Browse lights green for that zone (available to you, not grey; quests started by a dropped item or from an unknown place, and holiday, repeatable and profession quests are left out). Sort by "Available now" to see where you can pick up the most at once (columns "available" and "levels", headed right above the zones); the Browse list then also shows each quest's mob levels ("mobs 33-35", "elite") for kill and collect quests, with the quests you can take now lit green and those already in your log edged in gold. Hovering one in your log says "Already on this quest" (or "Already on this chain") right under its name, with the quest log icon. Hover a zone for the quest levels, the mob levels (and elites), and how many are in your log, a few levels off, waiting on an earlier quest, or grey.
- Consistent: one grey rule everywhere (the game's own, as on the [level] tags) for the green rows, the zone counts and the My level filter. Rows you could pick up now but a filter hides are counted in the "hidden by filters" line, takeable quests that aren't green say why on hover ("grey: little XP", "not a leveling quest"), and green rows sort first.
- Drop chances: on its own line under the mob levels, how often the quest items drop from those mobs ("Drop chance: 22%"; in Browse "mobs 33-35 (22%)"), from Questie's drop tables (Wowhead's numbers first: the private-server ones it also has are mostly a flat 80% or 100%). Known for about 1,150 quests.
- Mob levels: quest tooltips and details say what level the creatures are ("Mobs: level 30-31", "level 22-27, elite (group up)"), from the creatures you kill or that drop the quest items, so a zone doesn't surprise you. The chain's summary line gives the range over the steps you have left ("Left: 2 quests, 200 XP  mobs 33-35"). Known for about 1,800 quests. Only fights count: talk, escort and "use an item on" objectives and invisible quest-credit markers are left out, and for items that drop, it's the normal mobs where the quest is (the Green Hills pages: 32-36, not "31-52 elite").
- Requirements: hover or click a quest you haven't taken for every requirement Questie knows, each with a tick or a cross: level, prerequisite quests, reputation ("Honored with Stormwind (you: Friendly)"), profession skill ("Skinning 200 (you: 225)"), quests that exclude each other, max level, spells, and quests that block it. A green "You can take it" line when all are met, so you know before walking to the NPC.
- Quests you can no longer take (you picked the other quest of an either/or pair, you're over its max level) show as "can't take" with the reason, instead of looking available.
- Quests that need a reputation or profession skill you don't have are now Locked, with the missing requirement in the "Needs:" line.
- Tidier quest tooltip: the status line says it all ("You can take it now", "Locked  Needs: ...", "Can't be taken: <why>"), with the requirements in their own block below it.
- New Tips button beside Browse/Back: the less obvious things QuestChain does, like clicking quest icons on the map for quests you haven't picked up.
- Quests under "Unlocks" now expand on click like the chain's own steps (objective, requirements, start/end, rewards). Their own chain is one click away with "Open its chain >" in the details, and Back returns you to where you were.
- Fixed: in Browse's zone picker, your own zone and "Zone you're in" were both ticked and neither could be unticked. Now only "Zone you're in" is ticked by default; ticking your zone's row picks just it, and unticking it goes back to the default. Ticking another zone now lists just that zone, without also ticking the one you're in; tick more to combine. "(here)" is yellow.
- `/qc news` shows the "what's new" note again after you've closed it. Its button now says "That's crazy".
- Back moved to the panel's bottom-right corner, with some space above it, whenever you're looking at a chain from the map or from Browse. The header button just says Browse, or Close while browsing.
- Clicking a quest on the map now opens its chain with that quest's details already expanded (objective, start/end with waypoints, rewards).
- No more judging gear for you: removed the "Best for you" summary line, the green star on rewards in the details card and "<- your pick" in the tooltip. You know your gear better.

## 1.0.5

- Riverglades and other new Forever quests: about 170 Riverglades quests, with quest givers, turn-ins, coordinates and chains filled in from ForeverChanges (crowd-sourced from its addon's players) where Questie's database has none yet. Coverage is partial: about 7 in 10 have a known giver, 6 in 10 a turn-in, about half a known chain. A chain that is a guess may show a quest one step early.
- Missing data is left out instead of shown wrong: no "[0]" or "Level 0" for quests without a level, no Start/End line without a known NPC, no waypoint pin without a map location, no "0 XP".
- The update note's button now says "Sick mate!".

## 1.0.4

- New "Unlocks" section under the chain: quests the chain opens up outside itself, so a prerequisite you'd never guess is visible. Two kinds:
  - quests that need this chain and another one (e.g. Tharil'zun needs Blackrock Menace and Blackrock Blockade); the row names the other quest it also needs;
  - the next chain, when this chain's last quest ends at the NPC who starts it (e.g. Report to Goldshire leads on to The Fargodeep Mine).
- The summary line counts them ("Unlocks 2"). Click an unlocked quest to open its own chain; hover it for what else it needs.
- Quests that need two chains are no longer listed as a step of either chain.
- Fixed: clicking a quest icon on the map sometimes jumped back to your selected quest, when the click also moved the map to another zone.
- After an update, a short note under the panel says what's new. Close it with "Got it"; it comes back only with the next update.

## 1.0.3

- Left-click a quest icon on the world map to see its chain in the panel ("Back" returns to the quest selected in your log). Works with the icons of Questie and EverythingQuests; neither is required.
- Quest log chain tags: only on the quest's name (not on its objective lines too), and a quieter grey "2/4".
- Hovering a quest in the log adds "Part 2/4 of a quest chain" to its tooltip.

## 1.0.2

- Quests in the quest log that are part of a chain show their step in the chain after their name, e.g. "2/4"; single quests get none. `/qc tags` turns it off.
- The Gear filter is now a menu: any gear, or only Uncommon, Rare and/or Epic (tick several). The reward icon and its tooltips then show gear of those rarities.

## 1.0.1

- About 140 missing chain links added, mostly for new Forever quests: turning in a quest no longer unlocks follow-ups the panel didn't show.
- Breadcrumb quests (e.g. Raven Hill → Jitters' Growling Gut) and quests offered while another is active now show up in their chain.
- Hovering a quest's reward icon shows the real item tooltips of its equippable rewards (up to 4, best for you first); in Browse it's the chain's gear for you, with which quest gives each. Hold Shift to compare the top one with what you're wearing (also works on the detail card's items). Hovering the rest of the row shows just the quest.
- New "Chains" filter in Browse: only chains, no single quests. Filter labels shortened to fit: My level, Hide done, Gear, Chains.
- Browse lists every quest that starts in a zone, single quests included, not just chains.
- Zone picker in Browse: tick one or more zones, or all; each shows its level range, coloured for your level. Dungeons, raids and battlegrounds and cities (no level range) are grouped after the zones. Browse still opens on the zone you're in. Searching also matches zone names.
- The Browse list scrolls with the mouse wheel instead of stopping at 20 rows.
- Fixed Browse sorting sometimes putting rows out of level order.
- Shift-click a quest in the panel to link it in chat (native link if it's in your log, otherwise Questie's [[level] name (id)] format). Shift-clicking a reward item links it even if the game hadn't loaded the item yet, and either one opens the chat box if it's closed.

## 1.0.0

First public release.

- Chain panel beside the quest log / world map, following the quest log, map and objective tracker selection.
- Status per step, what locked steps need, hover rewards, detail cards with item buttons.
- Waypoints that also switch the map to the right zone.
- Class-aware "best reward" pick for every class.
- Lead-in folding, browse by zone or search, with level, finished and gear filters.
- Movable, scalable, collapsible. Debug log is opt-in (`/qc debug`).
