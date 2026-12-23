


local DF = DandersFrames
DF.CHANGELOG_TEXT = [===[
# DandersFrames Changelog

## [6.3.0]

### New Features

- (Resource Bar) New **Show Mana in Forms** option adds a thin mana bar to your own power bar while it shows another power, such as druid forms, Shadow, Elemental or a vehicle. It's on by default for the unit frames player frame and off for party and raid frames. Find it in **Bars > Resource Bar > Settings**, with its own Height and Position (Above/Below).

### Bug Fixes

- (Unit Frames) Fix the cast bar sometimes continuing after a cast was interrupted or finished, especially after releasing an empowered spell.
- (Click Casting) Fix Smart Resurrection and resurrection bindings not working on WoW Forever, including higher spell ranks. Druids use Revive out of combat and Rebirth in combat.
- (Frames) Fix your own health, power or name sometimes freezing on the party frame after leaving an arena.
- (Missing Buffs) Missing buff icons now line up and centre properly when several buffs are tracked and only some are missing. The layout updates out of combat.
- (Unit Frames) Health bars in Class colour mode now show the reaction colour for bosses and enemies whose class can't be read, instead of plain grey.
- (Click Casting) Fix click casting not working on party and raid pet frames.
- (Frames) Fix Brawl: Packed House and other large arena-style brawls showing only 5 frames.
- (Buffs/Debuffs) Fix **Hide Cooldown Swipe** being ignored in test mode.
- (Debuffs) **Dispel Border Inset** now works the same way as **Border Inset**: positive values push the ring outward. Existing settings are converted, so nothing moves.
]===]
