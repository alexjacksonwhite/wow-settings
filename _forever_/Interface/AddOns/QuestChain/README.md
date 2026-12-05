# QuestChain

QuestChain for WoW: Forever opens a panel next to your quest log. When you select a quest, it shows the full chain that quest belongs to.

## Features

- Every step of the chain, in order, with status: done, in your log, ready to turn in, available, too low level, or locked.
- Locked steps say what they need (an earlier quest and/or a level).
- **Unlocks**: quests the chain opens up outside itself, so hidden prerequisites are visible. That includes quests that need this chain *and* another one (e.g. Kurzen's Mystery needs both Bad Medicine and The Second Rebellion), and the next chain when this one ends where it begins. Click one for its details, with an "Open its chain" link.
- Hover a quest to see its objective and every reward with stats, XP and money.
- Click a quest to open a detail card: objective, start and end NPC with coordinates, and reward items. Hover an item for its normal tooltip; shift-click it to link it in chat.
- Quests in your quest log that belong to a chain show their step after the name in grey, e.g. "2/4", and "Part 2/4 of a quest chain" when you hover them.
- Left-click a quest icon on the world map (Questie or EverythingQuests, if you use them) to see its chain.
- Shift-click any quest in the panel to link it in chat.
- Hover a quest's reward icon to see the full item tooltips of its equippable rewards; hold Shift to compare with your equipped gear.
- Click a start or end location to set a waypoint (TomTom if installed) and switch the map to that zone.
- Summary of what's left in the chain (quests, XP, money).
- Requirements: hover or click a quest you haven't taken to see each requirement (level, earlier quests, reputation, profession skill, either/or quests, max level) ticked or crossed, and whether you can take it now.
- Where to level: Browse's zone picker counts the quests you can pick up right now in each zone, and sorts by it. Hover a zone for quest and mob levels.
- Mob levels and quest item drop chances on quest tooltips and details ("Mobs: level 30-31", elites marked).
- A Tips button in the header lists the less obvious features.
- Optional lead-in quests fold away once you've started a chain, and can be unfolded when someone asks where the chain begins.
- Browse: see every quest and chain starting in your current zone, or pick other zones (several at once, each with its level range), or search by quest or zone name. Filters: near your level, hide finished, gear (any, or chosen rarities), chains only. Scroll with the mouse wheel.
- Movable, scalable and collapsible.

## Commands

- `/qc`: show or hide the panel
- `/qc scale 1.2`: set the size (the - and + buttons do the same)
- `/qc reset`: dock the panel beside the map again at normal size
- `/qc news`: show the "what's new" note again
- `/qc errors`: show QuestChain's error log (Lua errors in the addon, kept in your saved settings); `/qc errors clear` empties it
- `/qc tags`: turn the "2/4" chain step tags in the quest log on or off
- `/qc debug`: record a debug log (saved on /reload or logout)

## Limitations

- Quest and NPC names are in English.
- Chains are only as complete as the underlying quest data. New Forever quests are still being added upstream.

## Credits and license

- Quest chains, levels, NPCs, coordinates and objectives come from **Questie**'s quest database (https://github.com/Questie/Questie), in the form compiled by **Completao!!: Forever** (BakalaoStudios / LechuckThePirate), with extra chain links, mob levels and quest item drop chances (Questie's drop tables, from Wowhead and private-server data) read from **QuestieDB**. All are licensed GPL-3.0. Many thanks to both teams.
- Item names and stats come from the Blizzard Game Data API.
- QuestChain is licensed under the GNU General Public License v3.0. See LICENSE.
