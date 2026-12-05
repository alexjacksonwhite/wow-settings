


local DF = DandersFrames
DF.CHANGELOG_TEXT = [===[
# DandersFrames Changelog

## [6.2.0]

### New Features

- (Aura Designer) Debuff groups can now color their icon border by dispel type (Magic, Curse, Poison, Disease, Bleed), like the Debuffs bar. Turn on **Color by Dispel Type** in a debuff group's **Border** section; the colors come from **Display > Colors**.
- (Resource Bar) New **Power Type** option for druids, Shadow priests and Elemental shamans: keep your own power bar on mana in every form. It's saved per specialization, under **Resource Bar > Settings**, and the power text follows the bar.

### Bug Fixes

- (General) Updated for patch 12.1.7.
- (Unit Frames) Fix the Units page asking you to reload again and again when Unit Frames was unticked for that character in the AddOns list. It now says it's off for this character, with a button to turn it on and reload. If the game can't load it (for example out of date), the page shows why instead of asking for a reload.
- (Localization) The resource colour list (**Resource Colors**) now uses WoW's own names for each resource. Focus was sharing a translation with the Focus frame, so one of them was always wrong in some languages (Spanish "Enfoque" vs "Foco"). Druid Lunar Power now shows as **Astral Power**, as it does in game.
- (Pinned Frames) With **Disable in PvP** on (the default), pinned frames now stay hidden for the whole arena or battleground. Before, toggling a set, a profile or auto layout change, adding a player or leaving test mode could bring them back. Unticking **Disable in PvP** brings them back straight away, no reload needed, and the Pinned Frames page now tells you when they're paused.
- (Debuffs) With **Highlight Important Debuffs** making important debuffs bigger (**Size Step**), a row where every debuff is important now holds your **Icons Per Row** instead of wrapping one early. Raid frames set to 3 per row showed bigger debuffs 2 per row on players whose debuffs were all boss or role debuffs. (by Krathe)
]===]
