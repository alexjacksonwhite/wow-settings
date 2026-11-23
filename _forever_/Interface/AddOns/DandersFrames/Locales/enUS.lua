-- AceLocale silent mode is ALWAYS on by default. AceLocale's default
-- `readmeta` metatable calls geterrorhandler() on missing keys, which
-- causes spurious errors when external code (BugSack, debug helpers
-- calling :ToDebugString() etc.) introspects our L table — and also
-- fires for any source-build run where translations haven't been pulled.
--
-- To opt back into warnings (useful when developing locally to catch
-- missing L["..."] keys), use `/df debug localewarn` in-game. That swaps the
-- L table's metatable to one that calls geterrorhandler() on misses.
local L = LibStub("AceLocale-3.0"):NewLocale("DandersFrames", "enUS", true, true)
if not L then return end

-- ============================================================
-- ENGLISH SOURCE STRINGS
-- This file serves as the development fallback AND the source
-- for CurseForge localization. At build time, the packager
-- replaces the @localization@ block below with all registered
-- strings from CurseForge.
--
-- To add a new localizable string:
-- 1. Add L["Your String"] = true below (alphabetically)
-- 2. Use L["Your String"] in the code
-- 3. CurseForge discovers it on next build
-- ============================================================

L["    Show Frame Glow"] = true
L["    Show ZZZ Icon"] = true
L["— (shared across specs)"] = true
L["— click to edit"] = true
L[" filter"] = true
L[" filters"] = true
L[" indicator"] = true
L[" indicators"] = true
L["⚠ Note: Click-through icons will not show tooltips."] = true
L["' profile."] = true
L[" then "] = true
L["\"%s\" will be overwritten."] = true
L["%"] = true
L["%d - %d players"] = true
L["%d bindings"] = true
L["%d binds"] = true
L["%d blacklisted"] = true
L["%d changed from default"] = true
L["%d custom"] = true
L["%d filters"] = true
L["%d icons, drawn from Google Material Symbols (Apache 2.0)"] = true
L["%d linked"] = true
L["%d mirrored"] = true
L["%d more"] = true
L["%d more settings"] = true
L["%d of %d IDs"] = true
L["%d of %d on"] = true
L["%d of %d parts linked"] = true
L["%d of %d spells"] = true
L["%d of %d tracked"] = true
L["%d overridden"] = true
L["%d override"] = true
L["%d overrides"] = true
L["%d players"] = true
L["%d received"] = true
L["%d rules"] = true
L["%d separate"] = true
L["%d set by the active auto layout"] = true
L["%d set by this auto layout"] = true
L["%d settings"] = true
L["%d settings differ from defaults"] = true
L["%d spell IDs that don't exist on WoW Forever were left out of the import."] = true
L["%d spells"] = true
L["%d spells, from your Triggers"] = true
L["%d texture files couldn't be found, so a stock texture is shown instead. Reinstall or re-enable the addon that provides them."] = true
L["%d%% and above"] = true
L["%d-%d players"] = true
L["%d-%d%%"] = true
L["%d-%ds"] = true
L["%ds and above"] = true
L["%s - %s half"] = true
L["%s - %s quarter"] = true
L["%s - Full ring"] = true
L["%s - Position"] = true
L["%s (%s only)"] = true
L["%s (%s)"] = true
L["%s (Copy)"] = true
L["%s (currently %s)"] = true
L["%s (Ranks %d-%d)"] = true
L["%s already colours the border. Only one can show — tick '%s' on one of them, or move this signal somewhere else."] = true
L["%s already colours this text. Only one can show — raise this signal's priority, or move it somewhere else."] = true
L["%s and %d more"] = true
L[ [=[%s are lists of auras. You build them on this page; each display then picks the ones it wants, on its own page:

%s
%s
%s — inside a filter group

%s work differently: those categories are Blizzard's, they are fixed, and you pick them on the Debuff Bar page. Aura Designer debuff groups use the same categories.

Editing a filter changes it everywhere it is used.]=] ] = true
L[ [=[%s are lists of auras. You build them on this page; each display then picks the ones it wants, on its own page:

%s
%s
%s — inside a filter group

%s work differently: those categories are Blizzard's, they are fixed, and you pick them on the Debuff Bar page. Aura Designer debuff groups use the same categories.

Editing a filter changes it everywhere it is used.]=] ] = true
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = true
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = true
L["%s hidden"] = true
L["%s is a mirror image of %s."] = true
L["%s linked with %s"] = true
L["%s on %s is no longer linked to %s."] = true
L["%s only"] = true
L["%s or %s"] = true
L["%s reset to defaults in profile %s."] = true
L["%s settings reset to defaults."] = true
L["%s shown"] = true
L["%s style: %s"] = true
L["%s: %s position"] = true
L["%s: %s size & style"] = true
L["%sGlobal: 80%s %s— Setting matches global, no override stored%s"] = true
L["%sModified%s %s— Setting differs from global. Click%s %sreset%s %sto revert.%s"] = true
L["%s's settings for every linked part are copied to %s now."] = true
L["(%d found)"] = true
L["(click header to edit)"] = true
L["(Empty)"] = true
L["(Global: %s)"] = true
L["(missing)"] = true
L["(none)"] = true
L["(offline)"] = true
L["(skipped)"] = true
L["..."] = true
L[ [=['?

This will copy your current settings, then apply the selected import categories on top.]=] ] = true
L[ [=['?

This will copy your current settings, then apply the selected import categories on top.]=] ] = true
L["[Char]"] = true
L["[Cus]"] = true
L["[Gen]"] = true
L["[Linked]"] = true
L["[Override]"] = true
L["[Party]"] = true
L["[Raid]"] = true
L["[Unassigned]"] = true
L["+ Add"] = true
L["+ Add aura"] = true
L["+ Add Indicator"] = true
L["+ Add Layout"] = true
L["+ Add Option"] = true
L["+ Add Step"] = true
L["+ Add Trigger"] = true
L["+ Create Group"] = true
L["+ Drop Item"] = true
L["+ Import Filter"] = true
L["+ New"] = true
L["+ New Buff Filter"] = true
L["+ New Wizard"] = true
L["+%d triggers"] = true
L[ [=[• Having trouble seeing certain buffs or debuffs?
• This wizard helps you pick the right aura settings]=] ] = true
--[[Translation missing --]]
L[ [=[• Having trouble seeing certain buffs or debuffs?
• This wizard helps you pick the right aura settings]=] ] = ""
L[ [=[• Name Text
• Health Text
• Status Text (Dead/Offline)
• Buff Stack & Duration
• Debuff Stack & Duration
• Pet Frame Text
• Targeted Spell Duration
• Defensive Icon Duration
• Status Icon Text (Res, Summon, etc.)
• Group Labels (Raid)]=] ] = true
L[ [=[• Name Text
• Health Text
• Status Text (Dead/Offline)
• Buff Stack & Duration
• Debuff Stack & Duration
• Pet Frame Text
• Targeted Spell Duration
• Defensive Icon Duration
• Status Icon Text (Res, Summon, etc.)
• Group Labels (Raid)
• Targeted List
• Personal Targeted Spell
• Aura Designer Indicators
• Pinned Frames]=] ] = true
--[[Translation missing --]]
L[ [=[• Name Text
• Health Text
• Status Text (Dead/Offline)
• Buff Stack & Duration
• Debuff Stack & Duration
• Pet Frame Text
• Targeted Spell Duration
• Defensive Icon Duration
• Status Icon Text (Res, Summon, etc.)
• Group Labels (Raid)]=] ] = ""
L[ [=[• Recommended defaults work well for most players
• Manual lets you fine-tune every filter option]=] ] = true
--[[Translation missing --]]
L[ [=[• Recommended defaults work well for most players
• Manual lets you fine-tune every filter option]=] ] = ""
L[ [=[• Text Designer (Name, Health, Status & custom text)
• Buff Stack & Duration
• Debuff Stack & Duration
• Pet Frame Text
• Targeted Spell Duration
• Defensive Icon Duration
• All Icon Text (Res, Summon, etc.)
• Group Labels (Raid)
• Targeted List
• Personal Targeted Spell
• Aura Designer Indicators
• Pinned Frames]=] ] = true
L[ [=[• Text Designer (Name, Health, Status & custom text)
• Buff Stack & Duration
• Debuff Stack & Duration
• Pet Frame Text
• Targeted Spell Duration
• Defensive Icon Duration
• All Icon Text (Res, Summon, etc.)
• Group Labels (Raid)
• Targeted List
• Personal Targeted Spell
• Aura Designer Indicators
• Pinned Frames]=] ] = true
L["0=Auto, Higher=On top of more elements"] = true
L["1"] = true
L["1 = High"] = true
L["1 filter"] = true
L["1 received"] = true
L["1 rule"] = true
L["1. Open ElvUI config with %s/ec%s"] = true
L["10 = Low"] = true
L["12.1 AuraContainer factory (build, filters, capability gate)"] = true
L["2. Go to %sUnitFrames%s (left sidebar)"] = true
L["20 (Fixed)"] = true
L["20 players (fixed)"] = true
L["25 icons from Google Material Symbols (Apache 2.0)"] = true
L["2D Portrait"] = true
L["3. Click %sGeneral%s at the top"] = true
L["3D Model"] = true
L["3D Portrait"] = true
L["3D Rotation"] = true
L["3D Zoom"] = true
L["4. Scroll down to %sDisabled Blizzard Frames%s"] = true
L["5. Under %sGroup Units%s, uncheck %sParty%s and %sRaid%s"] = true
L["6. Click the reload button when prompted"] = true
L["A bar that drains as it expires"] = true
L["A condition group is empty and is being ignored."] = true
L["a debuff shows if it fits any ticked Show row."] = true
L[ [=[A few things to know:

- Party only — raid frames aren't supported.

- If two members share the same class, role, race and sex, they can't be told apart and won't show an icon (you'll be warned by name).

- This relies on Blizzard behaviour that isn't officially supported. Blizzard could change it at any time — if they do, the feature simply stops working and there's no fix. There's no guarantee it stays.]=] ] = true
L["A filter cannot drive this effect."] = true
L["A frame links to one other frame, so this replaces their current links."] = true
L["A layout with this name already exists in %s"] = true
L["A newer version is available (%s). Get it on CurseForge."] = true
L["A page in this category has an overridden setting."] = true
L["A page in this category has settings the layout changes."] = true
L["A paladin is reminded about their own blessing, so several paladins each cover everyone. If you don't know the chosen blessing, Kings is used."] = true
L["a placed indicator to remove it from the frame"] = true
L["a placed indicator to reposition it on the frame"] = true
L["A portrait on one frame's left sits on the other frame's right. Buffs growing right grow left. Up and down never flip, and shadows keep their direction."] = true
L["A profile with this name already exists"] = true
L["A resurrection is being cast on this player."] = true
L["A ring can't place these at the end of the health fill. Shields and heal prediction fill back from the far end, heal absorbs from the start. Turn one off here if it has its own ring."] = true
L["A ring holds at most %d bars."] = true
L["A row of icons that arranges itself as auras come and go."] = true
L["A short guide to filters and the displays that use them."] = true
L["A small coloured square"] = true
L["A small marker on the corner of the icon. It survives being shrunk better than a colour change, and it does not compete with the dispel border."] = true
L["A to Z"] = true
L["A UI reload is needed"] = true
L[ [=[A WoW API change prevents addons from detecting which party or raid member an enemy is targeting. Group-frame Targeted Spells can no longer function and has been disabled.

The Personal Targeted Spells display still works and will warn you about casts targeting you.]=] ] = true
L["Abbreviate"] = true
L["Abbreviate (K/M)"] = true
L["Above Health Bar"] = true
L["Above Owner"] = true
L["Above Party"] = true
L["Above Raid"] = true
L["Absorb Amount"] = true
L["Absorb Shield"] = true
L["Absorbs"] = true
L["Accept from"] = true
L["Accepted Text"] = true
L["Actions"] = true
L["active"] = true
L["Active"] = true
L["Active Bindings"] = true
L["Active Bindings (%d)"] = true
L["ACTIVE INDICATORS"] = true
L["Active:"] = true
L["Actually, disable it"] = true
L["Add"] = true
L["Add #showtooltip"] = true
L["Add /stopcasting"] = true
L["ADD A DEBUFF GROUP"] = true
L["ADD A LAYOUT GROUP"] = true
L["Add a nickname"] = true
L["ADD AN INDICATOR"] = true
L["Add aura"] = true
L["Add Bar"] = true
L["Add Color Stop"] = true
L["Add Filter"] = true
L["Add from"] = true
L["Add from a Filter"] = true
L["Add from a Spell"] = true
L["Add from Database"] = true
L["Add from:"] = true
L["Add Group"] = true
L["Add Indicator"] = true
L["Add Item"] = true
L["Add Layout"] = true
L["Add New Binding"] = true
L["Add Nickname"] = true
L["Add Offline Player"] = true
L[ [=[Add players from the roster
or use quick add buttons]=] ] = true
L[ [=[Add players from the roster
or use quick add buttons]=] ] = true
L["Add players here to watch only them."] = true
L["Add Ring"] = true
L["Add Text Element"] = true
L["Add to my frames"] = true
L["Add Trigger"] = true
L["Added"] = true
L["Added #%d as an unknown spell ID — name and icon will show if the ID is valid."] = true
L["Added %s."] = true
L["Additional Filters"] = true
L["Additive (ADD)"] = true
L["Addon Language"] = true
L["Addon nicknames conflict"] = true
L["Adjust For Frame Border"] = true
L["ADVANCED"] = true
L["Advanced"] = true
L["Advanced: stack up to two more textures on this bar. Unticking restores the plain bar and keeps these settings."] = true
L["Affected Elements"] = true
L["AFK"] = true
L["AFK Icon"] = true
L["Aggro"] = true
L["AGGRO"] = true
L["Aggro Flag"] = true
L["Aggro Highlight"] = true
L["Aggro Settings"] = true
L["Alert Below (%)"] = true
L["Alert Below (seconds)"] = true
L["Alert if anyone is missing the buff"] = true
L["Alert only if nobody has the buff"] = true
L["Alert Text"] = true
L["Alert When Expiring"] = true
L["Alignment"] = true
L["All"] = true
L["All %s movers are turned off under DandersFrames in /mover config."] = true
L["ALL (AND)"] = true
L["All Addons"] = true
L["All bindings, custom macros and saved consumables in the profile, and its options"] = true
L["All buffs"] = true
L["All Buffs"] = true
L["All Categories"] = true
L["All Classes"] = true
L["All Content"] = true
L["All Debuffs"] = true
L["All Dispellable"] = true
L["All Frames"] = true
L["All Frames lifts every unit frame while the mouse is on any of them, so the whole group is readable and clickable."] = true
L["All good. Nothing needs your attention."] = true
L["All Incoming"] = true
L["All macros already imported."] = true
L["All nicknames"] = true
L["All party and raid frame settings, including positions, pinned frames, auto layouts and synced sections"] = true
L["All players in a unified grid. Sorting applies raid-wide."] = true
L["All Spells"] = true
L["ALL triggers must be active"] = true
L["All unit frame settings and positions, including the Unit Frames Settings page"] = true
L["Alpha"] = true
L["Alphabetical"] = true
L["Alphabetical (within class/role)"] = true
L["Already added."] = true
L["Already added. Remove it from the list below to change it."] = true
L["Already in this filter."] = true
L["Already tracked in Any Buff."] = true
L["Already tracked in My Buffs."] = true
L["Also checked with auto-detect on, for the buffs your class can cast."] = true
L["Also make this unit your target when you click-cast on it. Overrides the global 'Target unit when click-casting' setting."] = true
L["Also used by: %s"] = true
L["Always"] = true
L["Always First"] = true
L["Always Green"] = true
L["Always Last"] = true
L["Always separate"] = true
L["Ambience"] = true
L["An icon, square or bar, wherever you put it"] = true
L["an indicator on the frame to expand its settings"] = true
L["Anchor"] = true
L["Anchor Point"] = true
L["Anchor Position"] = true
L["Anchor To"] = true
L["Anchor To Frames"] = true
L["Anchor To Party Frames"] = true
L["Anchor To Raid Frames"] = true
L["AND"] = true
L["and"] = true
L["Angle  <name>"] = true
L["Animate"] = true
L["Animate Health"] = true
L["Animate Targeted List"] = true
L["Animated Border"] = true
L["Animation Blend Mode"] = true
L["Animation Color"] = true
L["Animation Colour"] = true
L["Animation Frequency"] = true
L["Animation Inset"] = true
L["Animation Length"] = true
L["Animation Offset X"] = true
L["Animation Offset Y"] = true
L["Animation Particles"] = true
L["Animation Scale"] = true
L["Animation Thickness"] = true
L["Animations run per-border and may impact FPS in larger raids. Use sparingly on high-priority alerts."] = true
L["Another effect"] = true
L["Any"] = true
L["ANY (OR)"] = true
L["Any Buff"] = true
L["Any buff in the spell database, from any caster — including your own."] = true
L["Any debuff that can be dispelled, regardless of whether you can dispel it."] = true
L["any debuff with a dispel type."] = true
L["Any Dispel Type"] = true
L["Any look, driven by one spell"] = true
L["Any Target"] = true
L["ANY trigger activates the effect"] = true
L["Appearance"] = true
L["Apply"] = true
L["Apply to"] = true
L["Apply to All"] = true
L["Apply to Frames:"] = true
L["Arcane Intellect (Mage)"] = true
L["are independent of Aura Filters."] = true
L["are secret-tracked"] = true
L["Are you sure?"] = true
L["Arena"] = true
L["Arena header will show using raid1-5 unit IDs"] = true
L["Arena mode %sDISABLED%s"] = true
L["Arena mode %sENABLED%s for testing"] = true
L["Arrange Groups In"] = true
L["Arrange In"] = true
L["Arrange Players In"] = true
L["Arrangement"] = true
L["Assist"] = true
L["Assist Text"] = true
L["Asterisk  name*"] = true
L["At least one spell ID must stay ticked. Untick the spell itself to stop tracking it."] = true
L["At most %d rings."] = true
L["Attach the handle to the container, the first visible unit, or the last visible unit."] = true
L["Attach To"] = true
L["Attached"] = true
L["Attached (into health)"] = true
L["Attached (overflows)"] = true
L["Attached (wraps back)"] = true
L["Attached + Overflow"] = true
L["Attached puts each pet beside its owner's frame, so you read them together. Separate Pet Group collects every pet into one block you can place anywhere. The rest of this page changes to match your choice."] = true
L["Attached to Health"] = true
L["Attached to Owner"] = true
L["Attack Ping"] = true
L["Aura Blacklist"] = true
L["Aura Blacklist reset to defaults."] = true
L["Aura Colors"] = true
L["Aura Data Source"] = true
L["Aura Designer"] = true
L["Aura Designer (incl. sounds)"] = true
L["Aura Designer Alpha"] = true
L["Aura Designer filter groups and effects can use any of these filters."] = true
L["Aura Designer is active alongside Buffs."] = true
L["Aura Designer is disabled"] = true
L["Aura Designer Preset"] = true
L["Aura Designer settings in this import came from a different version of the game and were reset, because spell IDs differ between versions."] = true
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = true
--[[Translation missing --]]
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = ""
L["Aura Designer Template"] = true
L["Aura Designer Tooltips"] = true
L["Aura Duration Update Rate"] = true
L["Aura Filter Setup"] = true
L["Aura Filters"] = true
L["Aura Filters only affect the"] = true
L["Aura icons can't play the intro flash, so the effect always starts on its loop. Only the frame-level border can show the intro."] = true
L["Aura row drivers: rebuild vs tuning vs style, retargets"] = true
L["Auras"] = true
L["Auras Alpha"] = true
L["Auras displayed in the"] = true
L["Auto"] = true
L["Auto (%s)"] = true
L["Auto (detect class)"] = true
L["Auto (detect spec)"] = true
L["Auto (detect)"] = true
L["Auto (Spec Default)"] = true
L["Auto (texture's own)"] = true
L["Auto (use client language)"] = true
L["Auto Layout"] = true
L["Auto Layout \"%s\" is active"] = true
L["Auto layout \"%s\" is active. Unlock it from the Auto Layouts page to move its frames."] = true
L["Auto Layouts"] = true
L["Auto layouts can only change whether pinned frames are shown (Enable). All other pinned frame settings are shared across layouts."] = true
L["Auto Layouts change your raid frames by content. Party frames are not affected."] = true
L["Auto Layouts is a Raid-only feature. Switch to Raid mode to configure automatic layout switching based on content type and group size."] = true
L["Auto Layouts is disabled"] = true
L["Auto Layouts module not loaded."] = true
L["Auto-add DPS"] = true
L["Auto-add Healers"] = true
L["Auto-add Tanks"] = true
L["Auto-create disabled"] = true
L["Auto-Create Profiles"] = true
L["Auto-create profiles disabled. Profiles will not be created for new loadouts."] = true
L["Auto-create profiles enabled."] = true
L["Auto-create profiles for loadouts"] = true
L["Auto-created profile: %s"] = true
L["Auto-detect (your class's buff)"] = true
L["Auto-Fit Border to Frame Size"] = true
L["Automatic"] = true
L["Automatically add players by role when they join your group."] = true
L["Automatically detects player-dispellable debuffs via the RAID_PLAYER_DISPELLABLE filter. Configure the overlay on the Dispel Overlay page."] = true
L["Auto-Populate"] = true
L["Auto-profile \"%s\" activated (%s, %d players)"] = true
L["Auto-profile deactivated (profile deleted)"] = true
L["Auto-profile deactivated, using global settings"] = true
L["Auto-profile evaluation and runtime overlay"] = true
L["Auto-Profile Overrides"] = true
L["Auto-share on group join"] = true
L["Auto-Switch by Spec"] = true
L["Auto-switched to profile: %s"] = true
L["Auto-switching disabled"] = true
L["Available Profiles"] = true
L["A-Z"] = true
L["B.net"] = true
L["Back"] = true
L["Back to Effects"] = true
L["Back to List"] = true
L["Background"] = true
L["Background Alpha"] = true
L["Background Color"] = true
L["Background Fill"] = true
L["Background Mode"] = true
L["Background Only"] = true
L[ [=[Background Only: Normal solid background
Missing Health Only: Shows colored bar where health is missing
Both: Shows both]=] ] = true
L[ [=[Background Only: Normal solid background
Missing Health Only: Shows colored bar where health is missing
Both: Shows both]=] ] = true
L["Background Texture"] = true
L["Bar"] = true
L["Bar Color"] = true
L["Bar Height"] = true
L["Bar Style"] = true
L["Bar Texture"] = true
L["Bar Width"] = true
L["Bars"] = true
L["Bars & Overlays"] = true
L["Bars in this ring"] = true
L["Bars or Ring, ring size and portrait."] = true
L["Bars Text Template"] = true
L["Based on"] = true
L["Battle Shout (Warrior)"] = true
L["Battlegrounds"] = true
L["Before You Enable"] = true
L["Before you turn it on"] = true
L["Behavior"] = true
L["Behaviour"] = true
L["Behind the Bars"] = true
L["Below Health Bar"] = true
L["Below Owner"] = true
L["Below Party"] = true
L["Below Raid"] = true
L["Bevel"] = true
L["BG Carrier"] = true
L["BG Carrier Icon"] = true
L["Big Defensives"] = true
L["Bind Action"] = true
L["Bind Item"] = true
L["Bind Spell"] = true
L["Binding Tooltips"] = true
L["Binding:"] = true
L["Bindings only cast their assigned spell"] = true
L["BINDS"] = true
L["Binds"] = true
L["Bleed"] = true
L["Bleed / Enrage"] = true
L["Bleed effects."] = true
L["Blend"] = true
L["Blend %"] = true
L["Blend Colors Smoothly"] = true
L["Blend Mode"] = true
L["Blessing of Kings"] = true
L["Blessing of Might"] = true
L["Blessing of Salvation (Paladin)"] = true
L["Blessing of the Bronze (Evoker)"] = true
L["Blessing of Wisdom"] = true
L["Blink"] = true
L["Blizzard"] = true
L["Blizzard (Default)"] = true
L["Blizzard Click-Casting"] = true
L["Blizzard click-casting profile reset to default."] = true
L["Blizzard Flags"] = true
L["Blizzard Frame Settings"] = true
L["Blizzard Frames"] = true
L["Blizzard Mode"] = true
L["Blizzard Overlay"] = true
L["Blizzard party and raid frames are still showing"] = true
L["Blizzard party frames are still showing"] = true
L["Blizzard raid frames are still showing"] = true
L[ [=[Blizzard:
• Mirrors the buffs/debuffs from default Blizzard frames
• Requires Blizzard raid settings to be configured correctly
• Slightly more performance heavy in large groups

Direct API:
• Gives you control over what shows on your frames
• Some filters may miss certain buffs/debuffs
• Others might show unwanted ones
• Can be fine-tuned for best results]=] ] = true
--[[Translation missing --]]
L[ [=[Blizzard:
• Mirrors the buffs/debuffs from default Blizzard frames
• Requires Blizzard raid settings to be configured correctly
• Slightly more performance heavy in large groups

Direct API:
• Gives you control over what shows on your frames
• Some filters may miss certain buffs/debuffs
• Others might show unwanted ones
• Can be fine-tuned for best results]=] ] = ""
L[ [=[Blizzard's built-in click-casting may conflict with
DandersFrames click-casting settings.

We recommend clearing Blizzard's bindings from
frames where you use DandersFrames bindings.]=] ] = true
L[ [=[Blizzard's built-in click-casting may conflict with
DandersFrames click-casting settings.

We recommend clearing Blizzard's bindings from
frames where you use DandersFrames bindings.]=] ] = true
L["Blizzard's debuff categories"] = true
L["Blizzard's native overlay covers both normal debuffs and boss debuffs (private auras), with limited customisation options."] = true
L["Blocked"] = true
L["Blocked by you"] = true
L["Blocked: contained formatting codes"] = true
L["Blocked: contains a filtered word"] = true
L["Blocked: empty"] = true
L["Blocked: too long"] = true
L["Blue"] = true
L["Border"] = true
L["Border & Tint"] = true
L["Border Alpha"] = true
L["Border Animation"] = true
L["Border Blend Mode"] = true
L["Border Color"] = true
L["Border Color Source"] = true
L["Border Gradient"] = true
L["Border Inset"] = true
L["Border Mode:"] = true
L["Border Offset X"] = true
L["Border Offset Y"] = true
L["Border Opacity"] = true
L["Border Scale"] = true
L["Border Shadow"] = true
L["Border Size"] = true
L["Border Style"] = true
L["Border Texture"] = true
L["Border Thickness"] = true
L["BOSS"] = true
L["Boss"] = true
L["Boss %d"] = true
L["Boss Color"] = true
L["Boss Debuffs"] = true
L["Boss Debuffs (Private Auras) are special debuffs that Blizzard hides from addons."] = true
L["Boss Debuffs only trigger"] = true
L["Boss Layout"] = true
L["Boss NPCs"] = true
L["Boss, role and priority debuffs already sort to the front of the row. This also makes them larger and marks them, so they read at a glance without needing their own placement."] = true
L["Boss, Role, and Priority debuffs stay visible even when their duration is over the threshold."] = true
L["Both"] = true
L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = true
L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = true
L["Both Directions"] = true
L["Both frames match. Change either one and the other follows."] = true
L["Both frames put it in the same place. Moving it on either frame moves it on both."] = true
L["Both frames share its size and style. Change it on either frame and both change."] = true
L["Bottom"] = true
L["Bottom Center"] = true
L["Bottom Edge"] = true
L["Bottom Left"] = true
L["Bottom Right"] = true
L["Bottom to Top"] = true
L["Bounce"] = true
L["Bound: %s"] = true
L["Brackets  [name]"] = true
L["Branch"] = true
L["Branching Rules"] = true
L["Brewmaster Stagger"] = true
L["Buff Bar"] = true
L["BUFF BLACKLIST"] = true
L["Buff Dropped"] = true
L["Buff Filters"] = true
L["Buff Icon"] = true
L["Buff Icons"] = true
L["Buff Icons Click-Through"] = true
L["Buff Tooltips"] = true
L["Buffs"] = true
L["Buffs are disabled. Aura Designer is managing your auras."] = true
L["Buffs flagged by Blizzard to show up on raid frames."] = true
L["Buffs flagged to show on raid frames during combat, such as self-cast HoTs."] = true
L["Buffs from your own class, and only when you cast them."] = true
L["Buffs kept alongside Aura Designer."] = true
L["Buffs that belong to none of the filters above."] = true
L["Buffs that can be right-click cancelled."] = true
L["Buffs that cannot be cancelled by the player."] = true
L["Buffs to Check (Manual Mode)"] = true
L["Buffs turned off — Aura Designer is replacing them."] = true
L["Buffs:"] = true
L["Bug Fixes"] = true
L["Build and edit your buff filters in the Filter Designer."] = true
L["Building the list of settings..."] = true
L["Building: "] = true
L["Built-In Filters"] = true
L["Built-in filters are curated"] = true
L["Built-in filters can't be renamed or deleted."] = true
L["Built-in Wizards"] = true
L["By Health %"] = true
L["By Me"] = true
L["By Power Type"] = true
L["Cancel"] = true
L["Cancel Fade on Dispellable Debuff"] = true
L["Cancelable"] = true
L["Cannot change frame type during combat."] = true
L["Cannot delete Default profile."] = true
L["Cannot delete the default profile"] = true
L["Cannot disable test mode while frames are unlocked. Lock frames first."] = true
L["Cannot Edit"] = true
L["Cannot enter test mode during combat."] = true
L["Cannot rename the default profile"] = true
L["Cannot switch profiles during combat"] = true
L["Cannot toggle arena mode during combat"] = true
L["Cannot toggle test mode during combat."] = true
L["Cannot unlock - container doesn't exist!"] = true
L["Cannot unlock - failed to create mover frame!"] = true
L["Cannot unlock frames during combat."] = true
L["Cannot use this action in combat."] = true
L["Carrier Text"] = true
L["cast a resurrection spell instead."] = true
L["Cast Bar"] = true
L["Cast Bar Alpha"] = true
L["Cast By You"] = true
L["Cast on DOWN"] = true
L["Cast on mouse down"] = true
L["Caster Name"] = true
L["Casting Text"] = true
L["CATEGORIES"] = true
L["Categories"] = true
L["Categories shown here are hidden from the main debuff bar automatically."] = true
L["Category Filters"] = true
L["CC effects like stuns, roots, and incapacitates."] = true
L["Center"] = true
L["Center (Horizontal)"] = true
L["Center (Vertical)"] = true
L["Center Left"] = true
L["Center Mode"] = true
L["Center of Group"] = true
L["Center Right"] = true
L["Change this layout's name, or the player range that activates it."] = true
L["Changed from default"] = true
L["Changed from preset"] = true
L["Changed in this section"] = true
L["Changed Settings"] = true
L["Changelog"] = true
L["Changes stay on the frame you edit. Use it when one part should differ, like buffs in a different spot on Target."] = true
L["Changes the Blizzard game setting 'nameplateShowOffscreen', which decides whether enemies outside your view still get a nameplate. This feature spots casts by watching the game's enemy nameplates, so with the setting off an enemy casting behind you is missed until you turn to face it — even if you have it targeted. Note that this is a game setting, not a DandersFrames one: it applies to your whole account and changes the game's nameplates everywhere."] = true
L[ [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=] ] = true
L[ [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=] ] = true
L[ [=[Changing who draws a unit frame requires a UI reload to take effect.

Reload now?]=] ] = true
L["Channel"] = true
L["Channel:"] = true
L["Character"] = true
L["Character / text"] = true
L["Character Import"] = true
L["Character Imports"] = true
L["Charged Pip"] = true
L["Chase"] = true
L["Choose an aura first."] = true
L["Choose how DandersFrames reads aura data for buffs, debuffs, defensives, and dispel detection."] = true
L["Choose Icon"] = true
L["Choose the frame linked to %s. Changing this asks first, then copies %s's shared parts onto it."] = true
L["Choose whether to enable the frame border overlay."] = true
L["Choose which frame this link starts from. Mirrored parts are flipped relative to this frame."] = true
L["Choose which groups to display."] = true
L["Circle"] = true
L["Clamp Mode"] = true
L["Class"] = true
L["Class / Reaction"] = true
L["Class Buffs (WoW Forever)"] = true
L["Class Color"] = true
L["Class Color Alpha"] = true
L["Class Colors"] = true
L["Class Cooldowns"] = true
L["Class Filter"] = true
L["Class Icon"] = true
L["Class Options"] = true
L["Class Power"] = true
L["Class Power Pips"] = true
L["Class Priority"] = true
L["Classes"] = true
L["Classes and Cooldowns"] = true
L["Classic"] = true
L["Classification"] = true
L["Classification Border"] = true
L["Classification Colors"] = true
L["Clear"] = true
L["Clear All"] = true
L["Clear All Bindings"] = true
L["Clear Assignment"] = true
L["Clear Blizzard Bindings"] = true
L["Clear Log"] = true
L["Clear Log After (Days, 0 = Never)"] = true
L["clear stuck auto-layout overrides"] = true
L["Cleared %d override(s) from layout \"%s\":"] = true
L["Clearing is permanent — Blizzard's click-casting bindings cannot be restored afterwards."] = true
L["Clears this layout's Aura Designer preset override so it follows your global Aura Designer preset."] = true
L["Click"] = true
L["Click %sEdit Settings%s on a profile to customise it. This takes you to the settings tabs with an editing banner at the top. While editing, any setting you change is stored as an override for that profile only."] = true
L["Click %sExit Editing%s when done. Your overrides are saved to the profile. If you change a setting back to match global, the override is automatically removed."] = true
L["Click a color swatch to open the color picker. These settings are shared across party and raid frames."] = true
L["Click a setting to link it to your wizard"] = true
L["Click and hold to reset to the default"] = true
L["Click and hold to reset to the preset"] = true
L["Click and hold to reset to your global value"] = true
L["Click casting is not available."] = true
L["Click icon to copy path • Icons are white and can be tinted with SetVertexColor()"] = true
L["Click item slot to bind"] = true
L["Click macro to bind"] = true
L["Click or drag a spell onto the frame to place it"] = true
L["Click 'Save' to add current color"] = true
L["Click spell to bind"] = true
L["Click to assign a profile that activates"] = true
L["Click to assign a specific profile"] = true
L["Click to bind..."] = true
L["Click to change assignment"] = true
L["Click to copy texture path"] = true
L["Click to cycle through steps"] = true
L["Click to edit"] = true
L["Click to edit range"] = true
L["Click to open settings"] = true
L["Click to open the position panel"] = true
L["Click to set branch target"] = true
L["Click to show the full banner on the page again."] = true
L["Click to stop watching this player."] = true
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = true
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = true
L["Click to toggle"] = true
L["Click to watch this player."] = true
L["Click-cast bindings for every frame."] = true
L["Click-Cast Profile"] = true
L["Click-cast profile: %s"] = true
L["Click-Cast Profiles"] = true
L["Click-cast profiles are managed on the Profiles page."] = true
L["Click-cast profiles are saved per class and switch with your talent loadout. They are separate from the profiles on the Manage page."] = true
L["Click-Casting"] = true
L["Click-Casting Addon Conflict"] = true
L["Click-casting binding apply, hover, PreClick state"] = true
L[ [=[Click-casting changes require a UI reload to take effect.

Reload now?]=] ] = true
L[ [=[Click-casting changes require a UI reload to take effect.

Reload now?]=] ] = true
L["Click-casting conflicts with %s"] = true
L["Click-casting conflicts with another addon"] = true
L["Click-casting on a unit frame fires when you press the mouse button (down) instead of releasing it (up). Applies to mouse clicks on frames only — keyboard binds are unaffected."] = true
L["Click-casting will be disabled only while flying."] = true
L["Click-casting will be disabled while mounted/flying."] = true
L["Click-casting will no longer change your target."] = true
L["Click-casting will now also target the unit you cast on."] = true
L["Click-casting will stay active while flying."] = true
L["Click-casting will stay active while mounted/flying."] = true
L["Click-Through Icons"] = true
L["Clip Border to Frame"] = true
L["Clip Health Bar"] = true
L["Clock"] = true
L["Close"] = true
L["Closed"] = true
L["Closed shows each tip as a small icon: hover it to read the tip, click it to open. Hidden removes tips entirely. Notices about what is happening now still show until you close them."] = true
L["Cmd + Left Click unavailable on Mac"] = true
L["Collapse All"] = true
L["Color"] = true
L["Color already saved"] = true
L["Color and opacity of the empty/inactive pips."] = true
L["Color Bar by Duration"] = true
L["Color by Aura Type"] = true
L["Color by Class"] = true
L["Color by Dispel Type"] = true
L["Color by Time"] = true
L["Color by Time Remaining"] = true
L["Color deleted: %s"] = true
L["Color Duration by Time"] = true
L["Color Mode"] = true
L["Color Name Text"] = true
L["Color Picker"] = true
L["Color picker hook installed"] = true
L["Color picker hook removed"] = true
L["Color saved: %s"] = true
L["Color shown when in combat to indicate the handle is locked."] = true
L["Color the frame's border by the unit's classification, using the Classification Colors."] = true
L["Color this stop by each unit's own class."] = true
L["Colors"] = true
L["Colors appear here when you apply them"] = true
L["Colors page"] = true
L["Colour picker handover to/from Blizzard's picker"] = true
L["Colours for each dispel type, used by the dispel overlay and the debuff-icon border (when Color by Dispel Type is on). Reset restores the game's colours."] = true
L["Column Growth"] = true
L["Column Spacing"] = true
L["Columns"] = true
L["Columns Grow From"] = true
L["Combat"] = true
L["Combat Color"] = true
L["Combat Icon"] = true
L["Combat Limitation: All groups will not update with new players that join mid-combat."] = true
L["Combat Limitation: Players who join during combat appear when combat ends."] = true
L["Combat Limitation: Players who join your group during combat appear when combat ends."] = true
L["Combat Limitation: With Hide from Main Frames on, players who join during combat appear when combat ends."] = true
L["Combat Limitation: Your group will not update with new players that join mid-combat."] = true
L["Combat Mode"] = true
L["Combat Only"] = true
L["Coming in a later update."] = true
L["Coming soon"] = true
L["Command + Left Click bindings do not work on macOS. "] = true
L["Compact"] = true
L["Compatible (%d)"] = true
L["Compatible Bindings"] = true
L["Compatible Only"] = true
L["Completely enable or disable the Party or Raid frame system. Disabled modes are never created, consuming zero performance in the background. Requires a UI reload to apply."] = true
L["Condition"] = true
L["Confirm"] = true
L["Conflict warning disabled. Both addons will remain enabled."] = true
L["Console"] = true
L["console page"] = true
L["Consumables"] = true
L["Consumables (Drag items here)"] = true
L["Container"] = true
L["Contains"] = true
L["Contains: matches any character whose name contains this text."] = true
L["Content"] = true
L["Content type filters configured in Party tab."] = true
L["Content Types"] = true
L["Content:"] = true
L["Control"] = true
L["Controls Blizzard's debuff filtering (affects our display too)."] = true
L["Controls how multiple defensive icons are arranged when using Direct aura mode."] = true
L["Controls how multiple defensive icons are arranged."] = true
L["Cooldown Icons"] = true
L["Copied %d settings from %s to %s."] = true
L["Copied settings from %s to %s."] = true
L["Copied: "] = true
L["Copies these settings from %s to %s."] = true
L["Copy"] = true
L["Copy %s Settings"] = true
L["Copy %s settings from %s to %s?"] = true
L["Copy %s settings to %s?"] = true
L["Copy All"] = true
L["Copy all settings between Party and Raid modes."] = true
L["COPY APPEARANCE FROM"] = true
L["Copy as Text"] = true
L["Copy from..."] = true
L["Copy hex to clipboard"] = true
L["Copy Layout"] = true
L[ [=[Copy Party settings to Raid?

This will overwrite all Raid settings with your current Party settings.]=] ] = true
L[ [=[Copy Party settings to Raid?

This will overwrite all Raid settings with your current Party settings.]=] ] = true
L["Copy Profile"] = true
L[ [=[Copy Raid settings to Party?

This will overwrite all Party settings with your current Raid settings.]=] ] = true
L[ [=[Copy Raid settings to Party?

This will overwrite all Party settings with your current Raid settings.]=] ] = true
L["Copy Settings"] = true
L["Copy Settings to %s"] = true
L["Copy the string below to share this wizard:"] = true
L["Copy this string to share this filter. It will import as a custom filter."] = true
L["Copy this string to share this filter:"] = true
L["Copy this string to share your profile:"] = true
L["Copy To"] = true
L["Copy to Clipboard"] = true
L["Copy to Party"] = true
L["Copy to Raid"] = true
L["Copy to..."] = true
L["Corner and offsets of each icon."] = true
L["Corner and offsets of the PvP and elite/rare icons."] = true
L["Corner Length"] = true
L["Corners Only"] = true
L["Covers both normal debuffs and boss debuffs (private auras). Limited customisation."] = true
L["Create"] = true
L["Create a simple macro without opening the full editor."] = true
L["Create and manage setup wizards that guide users through configuring addon settings. Wizards can be shared with others via import/export strings."] = true
L["Create Custom Macro"] = true
L["Create Empty"] = true
L["Create Filter"] = true
L["Create Layout"] = true
L["Create layouts below for different player ranges within each content type. Layouts only store settings that %sdiffer%s from your global settings — everything else is inherited automatically."] = true
L["Create Macro"] = true
L["Create New Profile"] = true
L["Create new profile '"] = true
L["Create separate frame groups to pin specific players like tanks, healers, or key raid members, or to track NPC frames. Add players using the Members tab."] = true
L["Create separate frame groups to pin specific players like tanks, healers, or key raid members. Drag players from your group roster to add them."] = true
L["Create, duplicate, rename or delete a template."] = true
L["Created new profile: %s"] = true
L["Created profile: %s"] = true
L["created when you switch to a talent loadout that"] = true
L["Crisp Font Rendering (SDF)"] = true
L["Crowd Control"] = true
L["Current / Max"] = true
L["Current Health"] = true
L["Current HP"] = true
L["Current Power"] = true
L["Current Profile"] = true
L["CURRENT STATUS"] = true
L["Current: %s"] = true
L["Currently can't track: %s"] = true
L["Currently: Percent. Click for Seconds."] = true
L["Currently: Seconds. Click for Percent."] = true
L["Curse"] = true
L["Curse debuffs, whoever can dispel them."] = true
L["Cursor"] = true
L["Custom"] = true
L["Custom Border"] = true
L["Custom buff and frame effect indicators"] = true
L["Custom Buff Filters"] = true
L["Custom Color"] = true
L["Custom Dead Background"] = true
L["Custom Dispel Colors"] = true
L["Custom Health Color"] = true
L["Custom Macro"] = true
L["Custom Macros"] = true
L["Custom name, health and status text"] = true
L["Custom Power Color"] = true
L["Custom Sound Path"] = true
L["Custom Spell ID"] = true
L["Custom Static Text"] = true
L["Custom Text"] = true
L["Customise"] = true
L["Customize class colors used throughout DandersFrames. Changes apply to health bars, name text, borders, and all other class-colored elements."] = true
L["Customize duration colors on the %s."] = true
L["Customize resource bar colors per power type. Shared across party and raid frames."] = true
L["Customize role colors used by any border whose Color Source is set to Role. Applies to Tank, Healer, and Damager assignments."] = true
L["Cut"] = true
L["Cycle Next CC Profile"] = true
L["Cycle Next Profile"] = true
L["Damage"] = true
L["Damager"] = true
L["DandersFrames Auto-Profile Overrides:"] = true
L["DandersFrames Color Picker"] = true
L[ [=[DandersFrames doesn't support this version of the game.

This build is made for World of Warcraft 12.1. Please install the version that matches your client from CurseForge or Wago.]=] ] = true
L[ [=[DandersFrames doesn't support this version of the game.

This build is made for World of Warcraft 12.1. Please install the version that matches your client from CurseForge or Wago.]=] ] = true
L["DandersFrames for normal dispels, Blizzard for boss debuffs (private auras). Recommended."] = true
L["DandersFrames Mode"] = true
L[ [=[DandersFrames now has Unit Frames: player, target, focus, pet and boss frames.

Would you like to try them? Yes turns them on and reloads your UI. You can turn them on or off any time from the Modules page.]=] ] = true
L["DandersFrames Overlay"] = true
L["DandersFrames overlay handles all normal dispellable debuffs with full customisation. Boss debuffs (private auras) are not covered."] = true
L["DandersFrames overlay shows for normal dispellable debuffs. Blizzard overlay activates only when a boss debuff (private aura) is present — private auras are invisible to addons, so only Blizzard can show them."] = true
L["DandersMover is disabled"] = true
L["DandersMover is disabled. Re-enable it in the AddOns list, or turn on Enable Permanent Mover under Frame options for a basic drag handle."] = true
L["Darken Amount"] = true
L["Darken Behind Gradient"] = true
L["Darken Effect"] = true
L["Dashed Border"] = true
L["Dead"] = true
L["Dead / Offline / Ghost"] = true
L["Dead / Offline / Ghost / AFK"] = true
L["Dead + In combat: Cast Battle Res (Rebirth, etc.)"] = true
L["Dead + Out of combat: Cast Mass Res or normal Res"] = true
L["Dead Background Color"] = true
L["Dead/Offline Fading"] = true
L["Death Knight"] = true
L["Death Knight Runes"] = true
L["Debuff Bar"] = true
L["Debuff Blacklist"] = true
L["DEBUFF BLACKLIST"] = true
L["Debuff Filters"] = true
L["Debuff Group"] = true
L["DEBUFF GROUPS"] = true
L["Debuff Icon"] = true
L["Debuff Icons"] = true
L["Debuff Icons Click-Through"] = true
L["Debuff rows are set up on the Debuffs tab."] = true
L["Debuff Tooltips"] = true
L["Debuffs"] = true
L["Debuffs a player or their pet applied, including you: Sated, Forbearance and the like. Show adds them; Hide removes them."] = true
L["Debuffs applied by dungeon and raid bosses."] = true
L["Debuffs applied by enemies and the environment, never by a player or their pet. Use it to keep boss and trash effects while dropping player-cast clutter such as Sated or Forbearance."] = true
L["Debuffs Blizzard flags as high priority."] = true
L["Debuffs Blizzard flags as important (its IMPORTANT filter). Not the same set as the Highlight card, which marks boss, role and priority debuffs."] = true
L["Debuffs Blizzard flags as important for your role."] = true
L["Debuffs Blizzard flags to show on raid frames in combat."] = true
L["Debuffs no player or pet applied: from bosses, mobs and the environment. Show adds them; Hide removes them, leaving only player-cast debuffs."] = true
L["Debuffs relevant during combat in a raid context."] = true
L["Debuffs relevant in a raid context."] = true
L["Debuffs that can be dispelled. Use the dropdown below to choose which dispels count."] = true
L["Debuffs that can be dispelled. Which dispels count is set just below."] = true
L["Debuffs you or your pet applied. Show adds them; Hide removes them."] = true
L["Debuffs your current character can dispel."] = true
L["debuffs your current spec can remove."] = true
L["Debuffs:"] = true
L["Debug"] = true
L["debug commands"] = true
L["Debug Console"] = true
L["Debug console module not loaded."] = true
L["Debug Log Export (Filtered)"] = true
L["Debug Log Export (part %d of %d)"] = true
L["Debug logging"] = true
L["Debug logging %s"] = true
L["Debug logging is on"] = true
L["Debug mode %s"] = true
L["Debug Mode (print to chat)"] = true
L["Decimal Places"] = true
L["Decimals"] = true
L["Declined Text"] = true
L["Deduplication"] = true
L["Default"] = true
L["Default (Slot Order)"] = true
L["Default Frame Level"] = true
L["Default Frame Strata"] = true
L["Default Icon Size"] = true
L["Default Scale"] = true
L["Default: %s"] = true
L["Defensive buffs from other players, like Pain Suppression or Blessing of Sacrifice."] = true
L["Defensive Filters"] = true
L["Defensive Icon"] = true
L["Defensive Icon Alpha"] = true
L["Defensive Icon Click-Through"] = true
L["Defensive Icon Tooltips"] = true
L["Defensives"] = true
L["Defensives:"] = true
L["Del"] = true
L["Delete"] = true
L["Delete Binding"] = true
L["Delete binding for %s?"] = true
L["Delete Current Profile"] = true
L["Delete Filter"] = true
L["Delete filter \"%s\"? It will also be removed from every profile that uses it."] = true
L[ [=[Delete imported macro '%s'?
Any bindings using this macro will be removed.

(The original WoW macro will not be affected)]=] ] = true
L[ [=[Delete imported macro '%s'?
Any bindings using this macro will be removed.

(The original WoW macro will not be affected)]=] ] = true
L["Delete Layout"] = true
L["Delete layout \"%s\"?"] = true
L["Delete Macro"] = true
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = true
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = true
L["Delete preset \"%s\"? Anything using it reverts to Default."] = true
L["Delete Profile"] = true
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = true
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = true
L["Delete Step"] = true
L["Delete Template"] = true
L["Delete template \"%s\"? Anything using it reverts to Default."] = true
L["Delete Text Element"] = true
L["Delete this text element?"] = true
L["Deleted Filter"] = true
L["Deleted profile: %s"] = true
L["Demon Hunter"] = true
L["Desaturate When Dead"] = true
L["Desaturate When Missing"] = true
L["Description"] = true
L["Description (optional)"] = true
L["Detach"] = true
L["Detached"] = true
L["Detached or attached, and latency (Player only)."] = true
L["Detailed"] = true
L["dev build"] = true
L["Dev tools (alpha/beta builds only)"] = true
L["DF Chase"] = true
L["DF Dash"] = true
L["DF Flash"] = true
L["DF Pixel"] = true
L["DF Proc"] = true
L["DF Pulsate"] = true
L["DF Smooth"] = true
L["DF Stops"] = true
L["Diagonal Pattern"] = true
L["Diagonal Pattern + Gloss"] = true
L["Dialog"] = true
L["Different color in pandemic window"] = true
L["Dim on Hover"] = true
L["Dims a priest's frame while they are in Spirit of Redemption, since heals cannot land on them."] = true
L["Dims the frame underneath the wash so the dispel colour reads cleanly over a bright class colour or a busy health bar."] = true
L["Direct API"] = true
L["Direction"] = true
L["Disable"] = true
L["Disable (set to false)"] = true
L["Disable Blizzard Party Frames"] = true
L["Disable Blizzard Raid Frames"] = true
L["Disable Buffs"] = true
L["Disable in Combat"] = true
L["Disable in PvP"] = true
L["Disable Only While Flying"] = true
L["Disable only while flying"] = true
L["Disable Overlay"] = true
L["Disable Test Mode"] = true
L["Disable this if you want to use the same profile"] = true
L["Disable While Mounted"] = true
L["Disable while mounted/flying"] = true
L["Disabled"] = true
L["disabled"] = true
L["Disabled — WoW API Change"] = true
L[ [=[Disabling or enabling the Blizzard frames requires a UI reload to take full effect.

Reload now?]=] ] = true
L[ [=[Disabling or enabling the Blizzard frames requires a UI reload to take full effect.

Reload now?]=] ] = true
L["Discovered"] = true
L["Disease"] = true
L["Disease debuffs, whoever can dispel them."] = true
L["Dismiss"] = true
L["Dispel"] = true
L["Dispel Border Inset"] = true
L["Dispel Detection"] = true
L["Dispel Overlay"] = true
L["Dispel Overlay Alpha"] = true
L["Dispel overlay binds and colour resolution"] = true
L["Dispel Overlays"] = true
L["Dispel Symbol"] = true
L["Dispel Text"] = true
L["Dispel Type"] = true
L["Dispel Type Colors"] = true
L["Dispel Type Icon"] = true
L["Dispellable"] = true
L["Dispellable By Me"] = true
L["Dispellable By Me only lights up debuffs your current spec can actually remove. All Dispellable lights up every removable debuff, including ones for someone else to handle."] = true
L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled."] = true
L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled. Any Dispel Type: every debuff with a dispel type, even ones that cannot be dispelled."] = true
L["Dispellable Debuffs"] = true
L["Dispels"] = true
L["Display"] = true
L["Display labels above or beside each raid group."] = true
L["Display Mode"] = true
L["DISPLAYS"] = true
L["Displays class-specific resources (Holy Power, Chi, Combo Points, Soul Shards, Arcane Charges, Essence) as colored pips on your player frame."] = true
L["Divine Spirit (Priest)"] = true
L["DND"] = true
L["Does NOT work in Mythic+ keystones. In combat, results may be slightly delayed."] = true
L["doesn't have a profile assigned."] = true
L["Done"] = true
L["Don't show this warning again"] = true
L["Dots Pattern"] = true
L["Down"] = true
L["DPS"] = true
L["DPS Blessing"] = true
L["DPS Icon Path"] = true
L["Drag"] = true
L["Drag to move"] = true
L["Drag to reorder groups. Top = first."] = true
L["Drag to reorder. Top = first."] = true
L["Draw a dragon gripping the end of the frame on elite, rare and boss units."] = true
L["Draw above frame border"] = true
L["Draw the glow around the portrait too when it sits beside the frame."] = true
L["Drop on an anchor point to move %s"] = true
L["Drop on an anchor point to place %s"] = true
L["Druid"] = true
L["Dungeons"] = true
L["Duplicate"] = true
L["Duplicate Current"] = true
L["Duplicated profile '%s' to '%s'."] = true
L["Duration"] = true
L["Duration & stack display"] = true
L["Duration Anchor"] = true
L["Duration Bar"] = true
L["Duration Color"] = true
L["Duration Font"] = true
L["Duration Format"] = true
L["Duration in seconds for the Pull Timer quick action."] = true
L["Duration Offset X"] = true
L["Duration Offset Y"] = true
L["Duration Outline"] = true
L["Duration Position"] = true
L["Duration Scale"] = true
L["Duration Text"] = true
L["Duration Text Color"] = true
L["Each display picks its own filters on its own page — the Buff Bar, the Defensive Icon, and Aura Designer groups. This line lists the ones using it now, across both Party and Raid."] = true
L["Each frame keeps its own size and style."] = true
L["Each frame places it on its own. Moving it on one frame leaves the other alone."] = true
L["Echo to Chat"] = true
L["Edge Glow (All Sides)"] = true
L["Edit"] = true
L["Edit Binding"] = true
L["Edit Cooldowns"] = true
L["Edit Copy"] = true
L["Edit in Mover"] = true
L["Edit Layout"] = true
L["Edit Layout Range"] = true
L["Edit link"] = true
L["Edit Macro"] = true
L["Edit Settings"] = true
L["Edit Steps"] = true
L["Edit this filter"] = true
L["Edit this list"] = true
L["Editing"] = true
L["Editing built-in filter"] = true
L["Editing custom filter"] = true
L["Editing:"] = true
L["Editing: %s"] = true
L["Edits apply there too."] = true
L["Effects"] = true
L["Elapsed"] = true
L["Element-Specific Alpha"] = true
L["Elite"] = true
L["Elite / Rare"] = true
L["Elite and rare marks only matter on Target."] = true
L["Elite Color"] = true
L["Elite Dragon"] = true
L["Ellipsis"] = true
L["Ellipsis (...)"] = true
L["Empty import string"] = true
L["Empty Pip"] = true
L["Enable"] = true
L["Enable (set to true)"] = true
L["Enable AFK Icon"] = true
L["Enable Alert When Expiring"] = true
L["Enable Anyway"] = true
L["Enable Aura Designer"] = true
L["Enable BG Carrier Icon"] = true
L["Enable Binding Tooltips"] = true
L["Enable Boss Debuffs"] = true
L["Enable Buff Tooltips"] = true
L["Enable Buff-Dropped Sound"] = true
L["Enable Buffs"] = true
L["Enable Cast Bar"] = true
L["Enable Class Power"] = true
L["Enable Class Power Pips"] = true
L["Enable Combat Icon"] = true
L["Enable Custom Sorting"] = true
L["Enable Dead Fade"] = true
L["Enable Debuff Tooltips"] = true
L["Enable Debug Logging"] = true
L["Enable Defensive Icon"] = true
L["Enable Defensive Icon Tooltips"] = true
L["Enable Dispel Overlay"] = true
L["Enable Duration Bar"] = true
L["Enable Element-Specific Alpha"] = true
L["Enable Expiring"] = true
L["Enable Expiring Indicators"] = true
L["Enable Frame Border Overlay"] = true
L["Enable Frame Fade"] = true
L["Enable Frame Tooltips"] = true
L["Enable Group Labels"] = true
L["Enable Heal Prediction"] = true
L["Enable Health Threshold Fade"] = true
L["Enable Leader Icon"] = true
L["Enable Missing Buff Icon"] = true
L["Enable Missing Trigger"] = true
L["Enable Nicknames"] = true
L["Enable Offscreen Nameplates"] = true
L["Enable Overlay"] = true
L["Enable Party Frames"] = true
L["Enable Permanent Mover"] = true
L["Enable Personal Targeted Spells"] = true
L["Enable Pet Frames"] = true
L["Enable Phased Icon"] = true
L["Enable Ping Icon"] = true
L["Enable Power Infusion Helper"] = true
L["Enable Raid Auto-Switching Layouts"] = true
L["Enable Raid Frames"] = true
L["Enable Raid Role Icon"] = true
L["Enable Raid Target Icon"] = true
L["Enable Ready Check Icon"] = true
L["Enable Resource Bar"] = true
L["Enable Resurrection Icon"] = true
L["Enable Resurrection Icon Tooltips"] = true
L["Enable Sound Alert"] = true
L["Enable Spec Auto-Switch"] = true
L["Enable Stack-Gained Sound"] = true
L["Enable Status Text"] = true
L["Enable Summon Icon"] = true
L["Enable Target Marker Icon"] = true
L["Enable Targeted List"] = true
L["Enable Targeted Spells"] = true
L["Enable Test Mode"] = true
L["Enable Text Designer"] = true
L["Enable the checkbox above to use"] = true
L["Enable those only while reproducing a layout or sorting bug."] = true
L["Enable Vehicle Icon"] = true
L["enabled"] = true
L["Enabled"] = true
L["Enabled filters are combined â buffs matching any selected filter will be shown."] = true
L["Enabled filters are combined â debuffs matching any selected filter will be shown."] = true
L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = true
L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = true
L[ [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=] ] = true
L[ [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=] ] = true
L["End"] = true
L["END"] = true
L["End (Right/Bottom)"] = true
L["End of Group"] = true
L["Ends with"] = true
L["Ends with: matches any character whose name ends with this text."] = true
L["Energy"] = true
L["Enter a layout name"] = true
L["Enter a profile name"] = true
L["Enter a spell name above..."] = true
L["Enter a valid spell ID."] = true
L["Enter any spell ID for range checking. Press Enter to apply. Leave empty to use dropdown selection."] = true
L["Enter name for copy of '%s':"] = true
L["Enter new name for '%s':"] = true
L["Enter new profile name:"] = true
L["Enter WoW texture paths (file extensions are stripped automatically). Leave empty to use DF Icons as fallback."] = true
L["Equipment Slots"] = true
L["Error: %s"] = true
L["Errors Only"] = true
L["every debuff that can be dispelled, including ones you can't remove."] = true
L["Every indicator is already in use. Remove one below to add it again."] = true
L["Every part is the same on both frames, nothing flipped."] = true
L["Every part shares its size and style, and its position is mirrored. %s becomes a mirror image of %s."] = true
L["Everything else: sizes, colours, textures, fonts, borders, counts and timers."] = true
L["Everything is at its defaults."] = true
L["Everything on this page is saved for this character only."] = true
L["Evoker"] = true
L["Exact name"] = true
L["Exact: matches only this character. Add a realm as Name-Realm."] = true
L["Exclamation Mark"] = true
L["Exclude Self"] = true
L["Exit Editing"] = true
L["Expand All"] = true
L["Expand sections to toggle features. Click label text to jump to its settings page."] = true
L["Expiration"] = true
L["Expiration and Pandemic are both set to Tint. They cover the same area, so only one will ever be seen."] = true
L["Expiration and Pandemic both draw a border at this inset. Give one of them a different Inset to show both at once."] = true
L["Expire Alert"] = true
L["Expiring"] = true
L["Expiring Alpha"] = true
L["Expiring Alpha Override"] = true
L["Expiring Animation"] = true
L["Expiring Animation Frequency"] = true
L["Expiring Border Alpha"] = true
L["Expiring Border Color"] = true
L["Expiring Border Inset"] = true
L["Expiring Border Thickness"] = true
L["Expiring Color"] = true
L["Expiring Color Override"] = true
L["Expiring Effects"] = true
L["Expiring Fill Color"] = true
L["Expiring Indicator"] = true
L["Expiring indicator tracks the trigger with the least time remaining."] = true
L["Expiring indicator tracks the trigger with the most time remaining."] = true
L["Expiring Threshold (%)"] = true
L["Expiring Threshold (seconds)"] = true
L["Export"] = true
L["Export Failed"] = true
L["Export failed. Please try again or check for errors."] = true
L["Export failed: %s"] = true
L["Export Filter"] = true
L["Export for"] = true
L["Export Profile"] = true
L["Export Settings"] = true
L["Export Wizard"] = true
L["Exports your active click-cast profile: %s"] = true
L["External"] = true
L["External API callback fires (OnFramesSorted, etc.)"] = true
L["External Defensives"] = true
L["Externals First"] = true
L["Externals First: defensives cast on this player by others show first, their own last. Most Urgent: soonest to expire first."] = true
L["Faction"] = true
L["Fade Color"] = true
L["Fade frames or elements when a unit's health is above the set threshold (e.g. 100% or 80%)."] = true
L["Fade Out Duration"] = true
L["Fade Spirit of Redemption"] = true
L["Fade the portrait while the mouse is over the frame, so text shown on hover reads over it."] = true
L["Fade the Zs in and out. Off shows them still."] = true
L["Fade When Out of Range"] = true
L["Fading"] = true
L["Failed"] = true
L["Failed to decode import data"] = true
L["Failed to install hook (already hooked or API not available)"] = true
L["Favourite"] = true
L["FD"] = true
L["Fill and Cover Corners"] = true
L["Fill and Cover Corners needs the innermost ring's Gap at 0. Until then the model is fitted inside."] = true
L["Fill Color"] = true
L["Fill counter-clockwise."] = true
L["Fill Direction"] = true
L["Fill Pulsate"] = true
L["Fills in the layers below with a ready-made look, which you can then adjust. It does not change the bar's own texture or colour."] = true
L["Filter"] = true
L["Filter Designer"] = true
L["Filter Group"] = true
L["Filter Groups and Debuff Groups. Their icons come from a filter rather than being placed one by one, so a tooltip is the only way to see what each one is."] = true
L["Filter imported: %s. Find it in the Filter Designer."] = true
L["Filter Name"] = true
L["Filter registry: custom filter import, scrub and reference rewrites"] = true
L["Filter: %s"] = true
L["Filters"] = true
L["FILTERS"] = true
L["Finish"] = true
L["Finish editing the auto layout first."] = true
L["First frame"] = true
L["First Name"] = true
L["First Name + Last Initial"] = true
L["First Party Frame"] = true
L["First question"] = true
L["First Raid Frame"] = true
L["First Unit"] = true
L["Fit Inside"] = true
L["Fit to Bar"] = true
L["FIX"] = true
L["Fixed"] = true
L["Fixed at 20 players (Mythic)"] = true
L["Fixed Health"] = true
L["Flash"] = true
L["Flash Speed"] = true
L["Flat"] = true
L["Flat Grid Settings"] = true
L["Flat raid layout and sorting"] = true
L["Flipped left to right. If it sits on %s's left, it sits on %s's right, and growth directions reverse. Up and down stay the same."] = true
L["Floating Bar"] = true
L["Floating Bar Anchor"] = true
L["Floating Bar Position"] = true
L["Focus"] = true
L["FOCUS"] = true
L["Focus → Mouseover → Target"] = true
L["Focus Target"] = true
L["Focus Target can only be Blizzard when Focus is."] = true
L["Follow"] = true
L["Follow the Frame"] = true
L["Follow Triggers"] = true
L["Following the Triggers tab. Changing one of these stops that."] = true
L["Follows one of your filters"] = true
L["Font"] = true
L["Font Outline"] = true
L["Font Settings"] = true
L["Font settings for icons displayed as text (Summon, Res, AFK, etc.)"] = true
L["Font Size"] = true
L["Font sizes are not changed. Adjust sizes in each element's page."] = true
L["Font used for this settings panel. Does not affect in-game frame text — use the Health Text, Name Text, and Status Text pages for those."] = true
L["Font used for this settings panel. Does not affect in-game frame text — use the Text Designer for those."] = true
L["Fonts"] = true
L["Fonts, colors and integrations"] = true
L["for all your loadouts."] = true
L["For expiry colour, set the %s in Appearance."] = true
L["For expiry colour, set the %s in Texture & Colors."] = true
L["For items/macros that need @cursor, @mouseover, etc. Consumes the keybind and prevents action bar use."] = true
L["For nameplates & world units. %sDoes not work with action bar binds.%s"] = true
L["For NPCs Use"] = true
L["Format"] = true
L["Frame"] = true
L["Frame Alpha"] = true
L["Frame Alpha (Above Threshold)"] = true
L["Frame Alpha (Out of Range)"] = true
L["Frame Alpha (Out of Range, In Combat)"] = true
L["Frame Alpha (Out of Range, Out of Combat)"] = true
L["Frame Alpha (Spirit of Redemption)"] = true
L["Frame Border Overlay"] = true
L["Frame Count"] = true
L["Frame Display"] = true
L["Frame Fade"] = true
L["Frame Growth"] = true
L["Frame Height"] = true
L["Frame Layout"] = true
L["Frame Level"] = true
L["Frame Level Offset"] = true
L["Frame Modes"] = true
L["Frame opacity when health is above the threshold."] = true
L["Frame opacity while you are out of combat. The preview shows this value while you configure it."] = true
L["Frame Padding"] = true
L["FRAME PREVIEW"] = true
L["Frame Scale"] = true
L["Frame Size"] = true
L["Frame size, spacing, growth direction, container resize"] = true
L["Frame Source"] = true
L["Frame Spacing"] = true
L["Frame Strata"] = true
L["Frame Style"] = true
L["Frame Tooltips"] = true
L["Frame Type"] = true
L["Frame Width"] = true
L["Frame-Level Effect"] = true
L["FRAME-LEVEL EFFECTS"] = true
L["Frames"] = true
L["Frames & Layout"] = true
L["Frames are unlocked"] = true
L["Frames centered on screen."] = true
L["Frames Grow From"] = true
L["Frames locked."] = true
L["Frames unlocked. Drag to move, right-click to lock."] = true
L["Frames: %s"] = true
L[ [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=] ] = true
L[ [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=] ] = true
L["FrameSort addon integration"] = true
L["FrameSort Integration"] = true
L["Friendly"] = true
L["Friendly Boss NPCs"] = true
L["Friendly Only"] = true
L["Friends"] = true
L["From a Filter"] = true
L["From Any Player"] = true
L["From Center"] = true
L["Full"] = true
L["Full changelog"] = true
L["Full customisation. Does not cover boss debuffs (private auras)."] = true
L["Full Frame"] = true
L["Full Name"] = true
L["Fully Combat Safe: Frames will update normally during combat."] = true
L["Fury"] = true
L["G1"] = true
L["Gaining Aggro Text"] = true
L["Game Default"] = true
L["Gap"] = true
L["Gap between one column of groups and the column beside it."] = true
L["Gap between one group and the next along the same row."] = true
L["Gap between one group and the next down the same column."] = true
L["Gap between one row of groups and the row below it."] = true
L["Gap Between Pips"] = true
L["General"] = true
L["General Import"] = true
L["General Imports"] = true
L["Generate Export String"] = true
L["Gets its own independent border overlay. Multiple custom borders can be visible at the same time."] = true
L["Ghost"] = true
L["Give this aura its own border"] = true
L["Global"] = true
L["GLOBAL"] = true
L["Global Defaults"] = true
L["Global Font Settings"] = true
L["Global Fonts"] = true
L["Global Frame Fade"] = true
L["Global Keybind:"] = true
L["Global: "] = true
L["Global: %s"] = true
L["Gloss"] = true
L["Glow"] = true
L["Glow (ADD)"] = true
L["Glow Alpha"] = true
L["Glow Color"] = true
L["Glow Important Spells"] = true
L["Glow Style"] = true
L["Glyph"] = true
L["Go Back"] = true
L["Goes to: %s"] = true
L["Gradient"] = true
L["Gradient Color Alpha"] = true
L["Gradient Direction"] = true
L["Gradient End Color"] = true
L["Gradient End Colour"] = true
L["Gradient Intensity"] = true
L["Gradient Opacity"] = true
L["Gradient Position"] = true
L["Gradient Size"] = true
L["Gradient Start Color"] = true
L["Gradient Start Colour"] = true
L["Gray"] = true
L["Green"] = true
L["Grid"] = true
L["Grid Alignment"] = true
L["Grid Layout"] = true
L["Grid Pattern"] = true
L["Grid Size"] = true
L["Group"] = true
L["Group %d"] = true
L["Group %d Slot %d"] = true
L["Group %d Slot %d (header)"] = true
L["Group 1"] = true
L["Group Alignment"] = true
L["Group composition changes, throttling, sorting decisions"] = true
L["Group Display Order"] = true
L["Group Frames"] = true
L["Group Labels"] = true
L[ [=[Group labels are not available in Flat Grid layout.

Enable 'Use Group-Based Layout' in Frame settings
to use group labels.]=] ] = true
L[ [=[Group labels are not available in Flat Grid layout.

Enable 'Use Group-Based Layout' in Frame settings
to use group labels.]=] ] = true
L[ [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=] ] = true
L[ [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=] ] = true
L["Group Layout Settings"] = true
L["GROUP NAME"] = true
L["Group Number"] = true
L["Group Position"] = true
L["Group Roles"] = true
L["Group Roster"] = true
L["Group Settings"] = true
L["Group Spacing"] = true
L["Group Visibility"] = true
L["Group X Offset"] = true
L["Group Y Offset"] = true
L["Groups"] = true
L["Groups Anchor"] = true
L["Groups Before Wrap"] = true
L["Groups Grow From"] = true
L["Groups of debuffs picked by category — boss, crowd control, dispellable and so on — rather than one spell at a time."] = true
L["Groups Per Column"] = true
L["Groups Per Row"] = true
L["Groups without assigned roles show everyone."] = true
L["Grow"] = true
L["GROWTH"] = true
L["Growth"] = true
L["Growth Direction"] = true
L["GUI reset to default size, scale, and position."] = true
L["Guided setup for configuring which buffs and debuffs appear on your frames."] = true
L["Guided setup for the frame border overlay that highlights boss debuffs."] = true
L["Guild"] = true
L["Half"] = true
L["Handle Color"] = true
L["Handle Height"] = true
L["Handle is invisible until you hover over it. Fades in and out smoothly."] = true
L["Handle Position"] = true
L["Handle Width"] = true
L["Harmful"] = true
L["Has Aggro Text"] = true
L["Have a Hostile Target"] = true
L["Have a Target"] = true
L[ [=[Having multiple click-casting addons enabled
may cause conflicts and unexpected behavior.

%sUse at your own risk!%s]=] ] = true
L[ [=[Having multiple click-casting addons enabled
may cause conflicts and unexpected behavior.

%sUse at your own risk!%s]=] ] = true
L["Having trouble with buffs or debuffs? Run the setup wizard for guided help."] = true
L["Header show/hide and state-driver changes"] = true
L["Heal Absorb"] = true
L["Heal Absorb Amount"] = true
L["Heal Prediction"] = true
L["Heal Prediction Color"] = true
L["Healer"] = true
L["Healer Blessing"] = true
L["Healer Icon Path"] = true
L["Healers"] = true
L["Healing"] = true
L["Health"] = true
L["Health Bar"] = true
L["Health Bar Alpha"] = true
L["Health Bar Color"] = true
L["Health Bar Texture"] = true
L["Health bar value writes, including Reduced Max Health"] = true
L["Health colour mode, so Target can colour by reaction."] = true
L["Health Deficit"] = true
L["Health Format"] = true
L["Health Gradient"] = true
L["Health Text"] = true
L["Health Text Alpha"] = true
L["Health Text Anchor"] = true
L["Health Text Color"] = true
L["Health Threshold (%)"] = true
L["Health Threshold Fading"] = true
L["Health X Offset"] = true
L["Health Y Offset"] = true
L["Height"] = true
L["Height / Thickness"] = true
L["Height, colours, texture, interrupt marker."] = true
L["Height, texture, colours, background."] = true
L["Height, texture, colours."] = true
L["Hello, %s"] = true
L["Helpful"] = true
L["Here's what we'll set up:"] = true
L["Hex"] = true
L["Hidden"] = true
L["Hide"] = true
L["Hide % Symbol"] = true
L["Hide Above (seconds)"] = true
L["Hide Above Threshold"] = true
L["Hide and Reload"] = true
L["Hide Auras"] = true
L["Hide Blizzard Party Frames"] = true
L["Hide Blizzard Player Cast Bar"] = true
L["Hide Blizzard Player Frame"] = true
L["Hide Blizzard Raid Frames"] = true
L["Hide buffs from the buff bar when they are already displayed by the Defensive Bar or Aura Designer."] = true
L["Hide buffs whose total duration is longer than the threshold - e.g. hour-long food and flask buffs. Buffs with no duration (permanent auras) are also hidden while this is on."] = true
L["Hide buffs with no duration, such as auras that last until cancelled. Hide Long Buffs also hides these while it is on."] = true
L["Hide Casts Targeting You"] = true
L["Hide Cooldown Swipe"] = true
L["Hide debuffs whose total duration is longer than the threshold. Debuffs with no duration (permanent auras) are also hidden while this is on."] = true
L["Hide debuffs with no duration, such as auras that last until cancelled. Hide Long Debuffs also hides these while it is on."] = true
L["Hide Drag Overlay"] = true
L["Hide duplicate buffs"] = true
L["Hide Duplicate Buffs"] = true
L["Hide Duplicate Debuffs"] = true
L["Hide Duplicates Between Groups"] = true
L["Hide Duration Above Threshold"] = true
L["Hide Duration on Permanent Auras"] = true
L["Hide from Main Frames"] = true
L["Hide from Main Frames Tooltip"] = "Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved."
L["Hide Icon (Text Only)"] = true
L["Hide in Combat"] = true
L["Hide In Combat"] = true
L["Hide Intro Flash"] = true
L["Hide items when 0"] = true
L["Hide Legacy Text"] = true
L["Hide Long Buffs"] = true
L["Hide Long Debuffs"] = true
L["Hide Longer Than (minutes)"] = true
L["Hide Longer Than (seconds)"] = true
L["Hide Mover"] = true
L["Hide notice"] = true
L["Hide on Tanks"] = true
L["Hide Out of Combat"] = true
L["Hide Out-of-Combat Casts"] = true
L["Hide Permanent Auras"] = true
L["Hide raid buffs from buff bar"] = true
L["Hide Raid Buffs from Buff Bar"] = true
L["Hide rows remove debuffs either way."] = true
L["Hide Self from Party Frames"] = true
L["Hide specific buffs and debuffs from your frames. Click a spell to toggle blacklisting. Blacklisted auras will not appear on buff bars or Aura Designer indicators."] = true
L["Hide Status Icons"] = true
L["hide test frames"] = true
L["Hide the built-in name / health / status text on unit frames so only Text Designer elements render. Used while testing — turn off to restore your existing text widgets."] = true
L["Hide tip"] = true
L["Hide Tooltip on Mouseover"] = true
L["Hide warning"] = true
L["Hide When"] = true
L["Hide when 0"] = true
L["Hide When Empty"] = true
L["Hide When Not Casting"] = true
L["Hides a category from the bar when an Aura Designer group shows all of it. If a group narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras), its debuffs can appear in both places."] = true
L["Hides and unregisters all events on the default Blizzard party frames so they consume no performance."] = true
L["Hides and unregisters all events on the default Blizzard raid frames so they consume no performance."] = true
L["Hides Blizzard frames but keeps them active for aura filtering."] = true
L["Hides buffs that are already shown elsewhere — by an Aura Designer indicator, or on the Defensive Bar — so they don't appear twice."] = true
L["Hides debuffs that an Aura Designer group is already showing, so they don't appear twice."] = true
L["Hides the ambient spells idle NPCs cast while standing around: casts with no target, from an enemy that is not in combat. Casts aimed at you or a group member always show, so the opening cast of a pull is never hidden."] = true
L["Hides the Blizzard player frame only while you are in a raid group. In a party or solo it shows as normal."] = true
L["Hides the default Blizzard player portrait and health bar."] = true
L["Hides the handle during combat. If disabled, the handle changes color to indicate it is locked."] = true
L["Hiding %d"] = true
L["High"] = true
L["High Health (100%)"] = true
L["High Threat (Yellow)"] = true
L["Higher numbers draw on top of lower ones. Every Frame Level in DandersFrames uses the same scale, counted up from the unit frame, so you can compare them directly."] = true
L["Higher priority wins"] = true
L["Higher values render the bar above other elements. Frame border is at level 10."] = true
L["Highest Threat (Orange)"] = true
L["Highlight"] = true
L["Highlight Animation"] = true
L["Highlight Color"] = true
L["Highlight Dispellable"] = true
L["Highlight for User"] = true
L["Highlight for user to configure"] = true
L["Highlight Important Debuffs"] = true
L["Highlight Important Spells"] = true
L["Highlight Settings"] = true
L["Highlight Settings (comma-separated dbKeys)"] = true
L["Highlight Shadow"] = true
L["Highlight Style"] = true
L["Highlight the bar when the enemy is casting at you."] = true
L["Highlighted Units"] = true
L["Highlights"] = true
L["Highlights an aura once you can refresh it without losing any of its remaining time. The game decides when that is, and it differs per spell — auras that can't be refreshed never light up."] = true
L["Highlights each icon once the aura can be refreshed without losing time."] = true
L["Highlights: %s"] = true
L["Hold Alt"] = true
L["Hold Ctrl"] = true
L["Hold Shift"] = true
L["Holy Bulwark and Sacred Weapon share the same aura signature and cannot be tracked separately. Both buffs will trigger this single indicator."] = true
L["Home"] = true
L["Horizontal"] = true
L["Horizontal anchors lay pips left-to-right. Left/Right anchors stack pips vertically along the frame side."] = true
L["Horizontal Spacing"] = true
L["Horizontal: Players stack vertically, groups grow left-to-right."] = true
L["Hostile"] = true
L["Hostile Only"] = true
L["Hover Applies To"] = true
L["Hover Highlight"] = true
L["Hover Settings"] = true
L["Hovered Frame Only"] = true
L["How a 3D portrait sits in the round middle: fitted inside the circle, filling it with its corners covered, or drawn as the 2D portrait."] = true
L["How big one repeat of the texture is drawn. Auto uses the texture's own preset size; Fit to Bar makes one repeat as thick as the bar; Custom sets it in pixels."] = true
L["How far incoming heals may run past the end of the health bar, as a share of the bar's length. 0 keeps them inside the bar."] = true
L["How far inside the frame edge the dispel border sits. Negative values push it outward, ringing the frame rather than hugging it."] = true
L["How far inside the frame edge the highlight sits. Negative values push it outward, so it rings the frame instead of hugging it — useful when the highlight would otherwise sit under auras or text."] = true
L["How far inside the icon edge the highlight sits. Negative values push it outward, so it rings the icon rather than sitting on it."] = true
L["How far inside the icon edge the reveal sits. Negative values push it outward, so it rings the icon rather than sitting on it."] = true
L["How far the dispel-type ring sits inside the icon edge. Negative values push it outward into a halo around the icon instead."] = true
L["How far the effect runs along each edge from the corner before stopping. Small values leave four short brackets instead of a full outline."] = true
L["How far the shield may run past the end of the health bar, as a share of the bar's length. 0 keeps it inside the bar."] = true
L["How fast the effect runs. On DF Dash this is how quickly the dashes march around the edge, and 0 holds them still. On the others it is the pulse rate, where 0 means the effect's own default speed."] = true
L["How heavy the moving effect is. Separate from Border Thickness — the animation draws on its own layer, so it can be thicker or thinner than the border underneath."] = true
L["How it works"] = true
L["How large the effect draws. On %s, the size of each sparkle; on %s and %s, how far the glow reaches beyond the border."] = true
L["How large the mock frame is drawn here. Changes nothing in game."] = true
L["How long each moving segment is. Short values read as darting sparks, long ones as a sweeping tail."] = true
L["How many dispellable debuffs get their own symbol. 1 shows the one the overlay is showing."] = true
L["How many groups sit in a column before a new column starts. At 8, every group shares one column."] = true
L["How many groups sit on a row before a new row starts. At 8, every group shares one row."] = true
L["How many separate lights travel around the border. More reads as busier and costs a little more to draw."] = true
L["How much larger an important debuff renders. 1.00 keeps it the same size as the rest of the row."] = true
L["How often aura countdown text refreshes. Smooth updates ten times a second, Performance once a second. Normal keeps the standard rate."] = true
L["How often to check range (seconds). Lower = more responsive but higher CPU. Default: 0.5s"] = true
L["HOW SHOULD IT SHOW?"] = true
L["How the border colour mixes with whatever is behind it. Blend is normal. Add brightens and is what makes a colour glow. Modulate darkens. Disable ignores opacity entirely and draws the colour flat."] = true
L["How the effect's colour mixes with what is behind it. Add brightens whatever it crosses, so a red effect reads orange over a yellow border — it is what makes a glow glow. Blend draws the colour exactly as picked. Default keeps this effect's original look."] = true
L["How the Filter Designer works"] = true
L["How the text sits inside its own box, once Anchor has decided where that box goes. Only visible on text wide enough to have slack — Anchor is what moves it around the element."] = true
L["How the texture repeats. Auto uses the texture's own setting (DandersFrames' patterned textures repeat, everything else stretches); Off stretches it to fit; the others repeat it in those directions."] = true
L["How this renders"] = true
L["How this works"] = true
L["How visible the frame stays while the priest is in Spirit of Redemption."] = true
L["How would you like to configure the filters?"] = true
L["HP"] = true
L["HP Deficit"] = true
L["HP Percent"] = true
L["Hunter"] = true
L["Hybrid"] = true
L["Hybrid Mode"] = true
L["I understand, enable it"] = true
L["I, II, III..."] = true
L["Icon"] = true
L["Icon Effects"] = true
L["Icon Height"] = true
L["Icon Offset X"] = true
L["Icon Offset Y"] = true
L["Icon Opacity"] = true
L["Icon Position"] = true
L["Icon Ratio"] = true
L["Icon side, spell name and timer sides, offsets."] = true
L["Icon Size"] = true
L["Icon size, how many, rows, borders, timers."] = true
L["Icon size, scale & border"] = true
L["Icon Spacing"] = true
L["Icon Style"] = true
L["Icon Text Settings"] = true
L["Icon Width"] = true
L["Icons"] = true
L["Icons Alpha"] = true
L["Icons and squares you placed yourself. You already chose these, so tooltips add less here."] = true
L["Icons Per Row"] = true
L["Identical on both frames."] = true
L["Identity & Roster"] = true
L["Identity gate: park/hide verdicts with reasons, latches, recovery"] = true
L["Ignore"] = true
L["Ignore Full Health Fade"] = true
L["Import"] = true
L["Import All"] = true
L["Import All (%d)"] = true
L["Import as Copy"] = true
L["Import Buffs Tab Defaults"] = true
L["Import cancelled"] = true
L["Import Click Casting Profile"] = true
L["Import Current Text Settings"] = true
L["Import failed"] = true
L["Import failed. Please try again or check for errors."] = true
L["Import failed: %s"] = true
L["Import Filter"] = true
L["Import for"] = true
L["Import from Buffs Tab"] = true
L["Import Profile"] = true
L["Import Selected"] = true
L["Import Settings"] = true
L[ [=[Import settings into current profile?

]=] ] = true
L[ [=[Import settings into current profile?

]=] ] = true
L["Import String"] = true
L["Import Wizard"] = true
L["Import WoW Macros"] = true
L["Import your existing Buffs tab settings as defaults for all auras. Compatible settings will be applied automatically."] = true
L["Import/Export"] = true
L["Important"] = true
L["Important Debuffs"] = true
L["Important Glow"] = true
L["Important Spells"] = true
L["Important Spells Only"] = true
L["Imported %d macro(s). "] = true
L["Imported Profile"] = true
L["Imported profile: %s"] = true
L["Imported!"] = true
L["IMPROVED"] = true
L["Improvements"] = true
L["In a Group"] = true
L["In a Pet Battle"] = true
L["In a Vehicle"] = true
L["In an Instance"] = true
L["In Any Buff"] = true
L["In Combat"] = true
L["In Combat Frame Fade"] = true
L["In Combat Only"] = true
L["In Direct mode, all active big and external defensives are shown per unit (not just one). Adjust max count and layout on the Defensive Icon page."] = true
L["In Front of the Bars"] = true
L["in Hybrid or Blizzard mode."] = true
L["In My Buffs"] = true
L["In Range Text"] = true
L["In Text mode the timer joins the status text and uses its font, colour and position."] = true
L["Include Portrait"] = true
L["Include Realm Name"] = true
L["Incoming Heal"] = true
L["Incoming Heal From Me Only"] = true
L["Incompatible Bindings"] = true
L["Indexing settings..."] = true
L["Indicator Info"] = true
L["Indicators"] = true
L["Indicators & Icons"] = true
L["INFERRED TRACKING"] = true
L["Info (All)"] = true
L["Inherit"] = true
L["Inherit (Frame)"] = true
L["Inherit (Global)"] = true
L["Inherited value: %s"] = true
L["Initials"] = true
L["In-Range / OOR Text"] = true
L["Insanity"] = true
L["Inset"] = true
L["Inside (Bottom)"] = true
L["Inside (Top)"] = true
L["Inside cards: %d per row"] = true
L["Inside dungeons, raids, arenas and battlegrounds the frames hold the in-combat opacity the whole visit — no fading out between pulls."] = true
L["Inside Left"] = true
L["Inside Right"] = true
L["Instanced / PvP"] = true
L["Instanced/PvP"] = true
L["instead of Command for left click modifiers."] = true
L["Integration"] = true
L["Integration (advanced):"] = true
L["Integrations"] = true
L["Interface"] = true
L["Interrupt Settings"] = true
L["Interrupt Text"] = true
L["Interrupt Text Position"] = true
L["Interrupted"] = true
L["Interrupted / Failed"] = true
L["Interrupted Flash Duration"] = true
L["Interrupted Visual"] = true
L["Interrupted: %s"] = true
L["Interruptible"] = true
L["Interruptible Color"] = true
L["Interruptible First"] = true
L["Invalid format (expected !DFC1! or DF01: header)"] = true
L["Invalid profile data"] = true
L["is already bound to:"] = true
L["is secret-tracked"] = true
L["It is changing %d settings on your raid frames."] = true
L["it must fit every ticked Show row. Boss and Magic shows only magic boss debuffs; ticked dispel types count as one."] = true
L["It records extra data every session. Turn it off unless you are reporting a bug."] = true
L["It shrinks to an icon you can hover or click to bring back."] = true
L["It times every frame update. Turn it off unless you are measuring performance. Takes effect after a reload."] = true
L["item"] = true
L["Item already in list"] = true
L["items"] = true
L["Items"] = true
L["Join a raid group (2-5 players works best)"] = true
L["Join the DandersFrames Discord"] = true
L["Just Reload"] = true
L["Justify H"] = true
L["Justify V"] = true
L["Keep Buffs"] = true
L["Keep Health Bar Inside Border"] = true
L["Keep Health Bar Inside Border is on (Frame page), so the resource bar keeps inside the border too"] = true
L["Keep important debuffs"] = true
L["Keep when offline/left"] = true
L["Keep when offline/left Tooltip"] = "Players you add yourself (drag, the role buttons, or Add Offline Player) always stay pinned. This only affects members added automatically by role: leave it on to keep them after they go offline or leave the group, or off to drop them from the set."
L["Keeps the bar inside the frame border. Leave off to keep the bar as long as the health bar, overlapping the frame border where the two meet."] = true
L["Keeps the link but shares nothing. Each frame keeps its current settings."] = true
L["Keeps the resource bar exactly as long as the health bar, following the frame when it resizes. The matched size slider greys out while this is on; Thickness stays yours. Because the bar is pinned by its ends, the Anchor only takes effect along the other axis."] = true
L["Keeps the resource bar the same width as the health bar it sits under, so it stays lined up when you resize the frame. The Width slider below greys out while this is on."] = true
L["Keeps the wash inside the filled part of the health bar, so it shrinks as the unit takes damage instead of covering the empty section too."] = true
L["Key Already Bound"] = true
L["Key Used Elsewhere"] = true
L["Kick Not Ready"] = true
L["Label (optional)"] = true
L["Label Color"] = true
L["Label Format"] = true
L["Label Name"] = true
L["Label Position"] = true
L["Label:"] = true
L["Language"] = true
L["Last Party Frame"] = true
L["Last Raid Frame"] = true
L["Last Unit"] = true
L["Later"] = true
L["Layer"] = true
L["Layer 2: Pattern"] = true
L["Layer 3: Shading"] = true
L["Layout"] = true
L["Layout (Direct Mode)"] = true
L["Layout Direction"] = true
L["Layout Group"] = true
L["Layout Groups"] = true
L["LAYOUT GROUPS"] = true
L["Layout Mode"] = true
L["Layout Name"] = true
L["Layout:"] = true
L["Layout: %s"] = true
L["Leader Icon"] = true
L["Leans the texture's stripes the other way."] = true
L["Left"] = true
L["Left Click"] = true
L["Left Edge"] = true
L["Left of Health Bar"] = true
L["Left of Owner"] = true
L["Left of Party"] = true
L["Left of Raid"] = true
L["Left to Right"] = true
L["Left-click to add/edit binding"] = true
L["Left-click to select"] = true
L["Left-Click:"] = true
L["Left-click: Bind"] = true
L["Let Masque Control Aura Borders"] = true
L["Let me configure it myself"] = true
L["Level"] = true
L["Level (Difficulty Color)"] = true
L["Limited Options"] = true
L["Line"] = true
L["Lines below this level are not recorded at all, so raising it keeps a long capture readable and stops chatter evicting the part you need. Lowering it again only affects what is logged from that point on."] = true
L["Link"] = true
L[ [=[Link %s to %s?

%s's linked settings are copied to %s now, and from then on a change on either one changes the other.]=] ] = true
L[ [=[Link %s?

%s's %s settings are copied to %s now.]=] ] = true
L["Link Two Frames"] = true
L["Link two frames so that changing one also changes the other. For each part of the frame, choose what the two frames share."] = true
L["Link: %s"] = true
L["Linked by default"] = true
L["LINKED FILTERS"] = true
L["Linked Frames"] = true
L["Linked frames, back to just the default Player and Target link"] = true
L["Linked Settings"] = true
L["Linked to %s — %s. Linked settings changed here also change %s."] = true
L["linked with"] = true
L["List"] = true
L["list debug commands (on/off toggles debug logging)"] = true
L["Live Log"] = true
L["Live Testing"] = true
L["Loading..."] = true
L["LOADOUT ASSIGNMENTS"] = true
L["Loadout expects: %s"] = true
L["Lock"] = true
L["Lock Frames"] = true
L["Lock Position"] = true
L["Lock them so they can't be dragged by accident."] = true
L["lock/unlock party frames"] = true
L["lock/unlock raid frames"] = true
L["Locked by Auto Layout"] = true
L["Log entries: %d"] = true
L["Log Viewer"] = true
L["Logged Categories"] = true
L["Login Message"] = true
L["Look"] = true
L["Loop Interval (sec)"] = true
L["Low"] = true
L["Low Health (0%)"] = true
L["Lua script errors and pcall failures"] = true
L["Lunar Power"] = true
L["Mac Limitation"] = true
L["Macro Options:"] = true
L["Macro text exceeds 255 characters"] = true
L["Macro Text:"] = true
L["Macro: "] = true
L["Macros"] = true
L["Maelstrom"] = true
L["Mage"] = true
L["Magic"] = true
L["Magic debuffs, whoever can dispel them."] = true
L["Major defensive cooldowns like Divine Shield, Ice Block, or Barkskin."] = true
L["Make icons click-through for external click-casting addons. Not needed for DF built-in click-casting."] = true
L["Make Own Template"] = true
L["Makes boss, role and priority debuffs stand out in the normal debuff row."] = true
L["Makes this binding work everywhere, consuming the keybind."] = true
L["Mana"] = true
L["Manage"] = true
L["Manage Filters"] = true
L["Manage modules"] = true
L["Manage Profiles"] = true
L["Marching Ants"] = true
L["Mark nicknames"] = true
L["Mark of the Wild (Druid)"] = true
L["Marker"] = true
L["Marker Color"] = true
L["Marker Corner"] = true
L["Marker Offset X"] = true
L["Marker Offset Y"] = true
L["Marker Size"] = true
L["Marker style"] = true
L["Marker Symbol Color"] = true
L["Markers"] = true
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = true
--[[Translation missing --]]
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = ""
L["Masque Integration"] = true
L["Master"] = true
L["Match"] = true
L["Match ALL groups"] = true
L["Match ANY group"] = true
L["Match Frame Height"] = true
L["Match Frame Width"] = true
L["Match Health Bar Height"] = true
L["Match Health Bar Width"] = true
L["Match Health Bar Width/Height"] = true
L["Match Icon Size"] = true
L["Match Owner Height"] = true
L["Match Owner Width"] = true
L["Matched (not applied)"] = true
L["Material Icons Preview"] = true
L["Max Bars"] = true
L["Max Buffs"] = true
L["Max Debuffs"] = true
L["Max Health"] = true
L["Max HP"] = true
L["Max HP Reduction %"] = true
L["Max Icons"] = true
L["Max Length (0=off)"] = true
L["Max Log Entries"] = true
L["Max Name Length"] = true
L["Max Slots"] = true
L["Max Symbols"] = true
L["Max Text Width"] = true
L["Maximum saved colors reached (%d)"] = true
L["Medium"] = true
L["Medium Health (50%)"] = true
L["Melee DPS"] = true
L["Members"] = true
L["MEMBERS"] = true
L["Menu"] = true
L["Middle"] = true
L["Middle Click"] = true
L["Min Stacks to Show"] = true
L["Minimal"] = true
L["Minimap"] = true
L["Minimum Log Level"] = true
L["Minutes"] = true
L["Mirror"] = true
L["Mirror All"] = true
L["Mirrored"] = true
L["Missing Buff"] = true
L["Missing Buff Alpha"] = true
L["Missing Buffs"] = true
L["Missing Health"] = true
L["Missing Health Alpha"] = true
L["Missing Health Color"] = true
L["Missing Health Gradient"] = true
L["Missing Health Only"] = true
L["Missing Health Texture"] = true
L["Missing textures"] = true
L["Missing Trigger"] = true
L["Mod"] = true
L["Mode"] = true
L["Modified"] = true
L["Modulate"] = true
L["Modules"] = true
L["Modules page"] = true
L["Monk"] = true
L["Monochrome"] = true
L["Monochrome Outline"] = true
L["Monochrome Thick Outline"] = true
L["Most Urgent"] = true
L["Mounted"] = true
L["Mouse 4"] = true
L["Mouse 5"] = true
L["Mouse 6"] = true
L["Mouse 7"] = true
L["Mouse 8"] = true
L["Mouseover"] = true
L["Mouseover → Target (Harmful)"] = true
L["Mouseover → Target (Helpful)"] = true
L["Mouseover → Target → Self (Helpful)"] = true
L["Mouseover Only (Helpful)"] = true
L["Move this ring one step in."] = true
L["Move this ring one step out."] = true
L["Movement"] = true
L["Moves the effect in or out from the edge, independently of the border. Push it outward to make a glow spill past the frame."] = true
L["Moves the glow to the opposite side (no HP side instead of max HP side)."] = true
L["Moves the lower piece (the tail) left or right on its own."] = true
L["Moving frames needs it. Enable DandersMover in the AddOns list, then reload."] = true
L["Multi Select"] = true
L["Multiple bindings on the same key may not work as expected. Save anyway?"] = true
L["Multiple effects color the background. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."] = true
L["Multiple effects color the health bar. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."] = true
L["Multiply (MOD)"] = true
L["Music"] = true
L["My added"] = true
L["My Auras First"] = true
L["My Buffs"] = true
L["My Group First"] = true
L["My Heals"] = true
L["My Heals Color"] = true
L["My Party Frame"] = true
L["My Raid Frame"] = true
L["My Wizards"] = true
L["Mythic"] = true
L["Mythic has fixed range"] = true
L["Name"] = true
L["Name Alpha"] = true
L["Name already exists"] = true
L["Name Anchor"] = true
L["Name Color"] = true
L["Name Format"] = true
L["Name Precedence"] = true
L["Name precedence"] = true
L["Name Text"] = true
L["Name Text Alpha"] = true
L["Name Text Color"] = true
L["Name the duplicated filter:"] = true
L["Name the duplicated preset:"] = true
L["Name the duplicated template:"] = true
L["Name the new filter:"] = true
L["Name the new preset:"] = true
L["Name the new template:"] = true
L["Name X Offset"] = true
L["Name Y Offset"] = true
L["Name:"] = true
L["Names on frames decided by"] = true
L["Need support? Join our Discord"] = true
L["Needs attention"] = true
L["Needs re-link"] = true
L["Needs the current game build — these sound triggers aren't available on this client yet."] = true
L["Neutral"] = true
L["Never"] = true
L["Never checked on tanks. Off by default: on some game versions Salvation replaces your other blessing on that player."] = true
L["Never light the overlay for Bleed effects, including a Dwarf's own Stoneform bleeds."] = true
L["Never light the overlay for Curse debuffs."] = true
L["Never light the overlay for Disease debuffs."] = true
L["Never light the overlay for Magic debuffs."] = true
L["Never light the overlay for Poison debuffs."] = true
L["Never linked: where each frame sits on screen, and whether it uses DandersFrames or Blizzard's frame."] = true
L["NEW"] = true
L["New"] = true
L["New Binding"] = true
L["New Feature"] = true
L["New Feature: Frame Border Overlay"] = true
L["New Features"] = true
L["New Option"] = true
L["New Profile"] = true
L["New question"] = true
L["Newest First"] = true
L["Next"] = true
L["Next Part"] = true
L["Nickname"] = true
L["Nickname Settings"] = true
L["Nicknames"] = true
L["Nicknames are account-wide — shared across every character and profile, on both Party and Raid."] = true
L["No"] = true
L["No %s effects configured."] = true
L["No action selected"] = true
L["No auto-profile is currently active or being edited."] = true
L["No B.net friends found."] = true
L["No bars"] = true
L["No bindings to clear."] = true
L["No Boss Debuffs"] = true
L["no branch"] = true
L["No built-in spell list on WoW Forever yet. Create a custom filter, then add spells by ID."] = true
L["No built-in wizards available yet. Check back after updates!"] = true
L["No categories selected"] = true
L["No changelog available."] = true
L["No characters found."] = true
L["No custom wizards yet. Click 'New Wizard' to create one!"] = true
L["No data to export"] = true
L["No default profile set"] = true
L["No dispel overlay is displayed."] = true
L[ [=[No effects configured yet.
Add one from a spell or a filter above.]=] ] = true
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = true
L[ [=[No effects configured yet.
Pick a style above to get started.]=] ] = true
--[[Translation missing --]]
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = ""
L[ [=[No effects configured yet.
Pick a style above to get started.]=] ] = true
L["No filters available"] = true
L["No filters linked yet"] = true
L["No frames are linked. Use Link Two Frames to link two."] = true
L["No group members found."] = true
L["No groups yet. Click '+ Add Group' to create one."] = true
L["No item equipped"] = true
L["No items yet"] = true
L[ [=[No layout groups created yet.
Click '+ Create Group' to get started.]=] ] = true
--[[Translation missing --]]
L[ [=[No layout groups created yet.
Click '+ Create Group' to get started.]=] ] = ""
L["No layout set. Using global settings."] = true
L["No loadout detected"] = true
L["No macros match the current filter."] = true
L[ [=[No macros yet.
Click '+ New' to create one or 'Import' to import from WoW.]=] ] = true
L[ [=[No macros yet.
Click '+ New' to create one or 'Import' to import from WoW.]=] ] = true
L["No matching text elements. Try a different filter or click '+ Add Text Element'."] = true
L["No members yet"] = true
L["No nickname rules yet. Add one above."] = true
L["No nicknames received yet."] = true
L["No override matching \"%s\" on layout \"%s\"."] = true
L["No position settings"] = true
L["No profile to export"] = true
L["No recent colors yet"] = true
L["No results found"] = true
L["No saved colors yet"] = true
L["No saved position to reset to."] = true
L["No script to run."] = true
L[ [=[No settings found.
Try different keywords.]=] ] = true
L[ [=[No settings found.
Try different keywords.]=] ] = true
L["No sound file selected. Choose a sound from the dropdown or enter a custom path."] = true
L["No spells available for this class"] = true
L["No text elements yet. Click '+ Add Text Element' to create one."] = true
L["No thanks"] = true
L[ [=[No trackable spells found for this spec.

You can select a different spec using the dropdown above.]=] ] = true
L[ [=[No trackable spells found for this spec.

You can select a different spec using the dropdown above.]=] ] = true
L["No wizard selected. Go to 'My Wizards' tab to select or create a wizard first."] = true
L["Noisy category"] = true
L["None"] = true
L["None (no clamping)"] = true
L["None / Physical"] = true
L["None active (using global settings)"] = true
L["Non-Player"] = true
L["Non-Player Debuffs"] = true
L["Normal"] = true
L["Normal (BLEND)"] = true
L["Normal Dispels"] = true
L["Northern Sky Raid Tools can also show nicknames on DandersFrames frames. Choose which one decides the names shown here."] = true
L["Not available for Debuffs. Use Layout Groups instead."] = true
L["Not available on a Power Infusion Helper signal."] = true
L["Not Available on Raid Frames"] = true
L["Not available while this effect has more than one condition group."] = true
L["Not Cancelable"] = true
L["Not everything is listed: a few controls and ordered lists are not tracked here."] = true
L["Not for filters"] = true
L["Not in a raid group"] = true
L["not in database"] = true
L["Not in use"] = true
L["Not Interruptible"] = true
L["Not linked. Each frame has its own."] = true
L["Not linked. Each frame keeps its own setting."] = true
L["Not needed"] = true
L["Not Now"] = true
L["Not reset: %s"] = true
L["Not Set"] = true
L["Not used yet — pick it on a page that shows auras"] = true
L["Note"] = true
L["Note: Cmd + Left Click unavailable on Mac"] = true
L["Note: Font sizes are not changed. Adjust sizes in each element's page."] = true
L["Note: Some imported spells may not work with your current class/spec"] = true
L["Nothing is displayed for dispellable debuffs."] = true
L["Nothing ticked — this indicator will not show."] = true
L["Notice"] = true
L["Notifications"] = true
L["Notify me when a newer version is available"] = true
L["Off"] = true
L["Off (Stretch)"] = true
L["Off Mode"] = true
L["Off: the helper watches everyone. Your list is kept for next time."] = true
L["Off: the helper works wherever you are."] = true
L["Off: the helper's effects only appear while your Power Infusion is off cooldown."] = true
L["Off: the Power Infusion icon, on everyone worth infusing. On: the buff they actually used — one of them, if several are up at once."] = true
L["Off: this aura shares the frame's single border. If two auras both want it, the higher Priority one shows."] = true
L["Offensive Cooldowns"] = true
L["Offline"] = true
L["Offset X"] = true
L["Offset Y"] = true
L["OK"] = true
L["Okay"] = true
L["Oldest First"] = true
L["On"] = true
L["On the Health Ring"] = true
L["On Top of Health Bar"] = true
L["On Top of Health Bar draws the resource bar over the health bar, wherever Anchor and the offsets put it. The other choices run it along that side of the frame and shorten the health bar to make room, so the health bar can't show through when the frame fades. Frames that don't show a resource bar keep the whole health bar."] = true
L["On: it draws its own border alongside the others. Give them different Insets so they nest instead of covering each other."] = true
L["On: nothing shows until you are in combat. Independent of the cooldown setting above -- both have to pass."] = true
L["On: only the players listed below. An empty list still means everyone."] = true
L["On: they appear even while it is on cooldown."] = true
L["One icon per cooldown they have up, each showing its own."] = true
L["ones you can dispel."] = true
L["Only All Debuffs shows every debuff: all the categories combined still miss some debuffs."] = true
L["Only changed settings will be saved"] = true
L["Only Dispellable Debuffs"] = true
L["Only for position and direction."] = true
L["Only highlight threat while YOU are tanking. As a healer or damage dealer the highlight stays off entirely."] = true
L["Only in a Raid Group"] = true
L["Only My Buffs"] = true
L["Only on My Frame"] = true
L["Only plays while the helper is showing."] = true
L["Only show buffs that you cast. Applies to all buff filters."] = true
L["Only show casts from enemies that are in combat. Filters out idle mobs casting nearby."] = true
L["Only show other players' casts of these buffs."] = true
L["Only show this effect for other players' casts of the buff."] = true
L["Only show this effect on your own frame. Use it for self-buffs such as Inner Fire."] = true
L["Only show this while the mouse is over the frame, fading in and out."] = true
L["Only Show When Tanking"] = true
L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = true
L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = true
L["Only the aura on the caster can be blacklisted. The aura on the target cannot be blacklisted due to Blizzard limitations."] = true
L["Only the current click-casting profile, %s, is reset. Your other click-casting profiles are untouched."] = true
L["Only the current profile, %s, is reset. Your other profiles are untouched."] = true
L["Only used when the frames wrap into more than one row"] = true
L["Only watch these players"] = true
L["OOC"] = true
L["OOR"] = true
L["Opacity"] = true
L["Opacity of every unit frame. Multiplies with the out-of-range and health fades."] = true
L["Open"] = true
L["Open Aura Blacklist"] = true
L["Open Aura Designer"] = true
L["Open Cast History"] = true
L["Open Edit Mode"] = true
L["Open edit mode to preview the Blizzard dispel overlay."] = true
L["Open it in the Filter Designer."] = true
L["Open Menu"] = true
L["Open Personal Targeted Spells"] = true
L["Open Settings"] = true
L["open settings"] = true
L["Open Settings Tab"] = true
L["open the debug console page"] = true
L["Open the Profiles tab to manage profiles"] = true
L["Open this setting's own page and highlight it."] = true
L["Open Unit Menu"] = true
L["Open World"] = true
L["Opens it in the Filter Designer, where you can change which auras it holds."] = true
L["Opens tab: %s"] = true
L["Option (Alt)"] = true
L["Option A"] = true
L["Option B"] = true
L["Options"] = true
L["Options:    [S] = Link Setting    [->] = Branch    [x] = Delete"] = true
L["or "] = true
L["OR"] = true
L["Or enter Icon ID:"] = true
L["Orange"] = true
L["Order & Limits"] = true
L["Order Applied"] = true
L["Orientation"] = true
L["Other"] = true
L["Other (%d)"] = true
L["Other characters using this profile switch to Default at their next login."] = true
L["Other debuffs Blizzard flags for raid frames."] = true
L["Other Frames"] = true
L["Others' Heals"] = true
L["Others' Heals Color"] = true
L["Others Only"] = true
L["Out of Combat"] = true
L["Out of combat"] = true
L["Out of Combat Frame Fade"] = true
L["Out of Combat Only"] = true
L["Out of combat, a frame under the mouse uses the in-combat opacity so you can still read and interact with it."] = true
L["Out of Range"] = true
L["Out of range and out of combat fading."] = true
L["Out of Range Text"] = true
L["Outer"] = true
L["Outer: the portrait's side, on the edge away from the frame."] = true
L["Outline"] = true
L["Outlines the whole frame"] = true
L["Overflow (%)"] = true
L["overlap"] = true
L["Overlapping rule"] = true
L["Overlaps with \"%s\""] = true
L["Overlaps with \"%s\" (%d-%d)"] = true
L["Overlaps with rule(s) %s. For names they share, the rule higher in the list wins."] = true
L["Overlay (on health bar)"] = true
L["Overlay on Health"] = true
L[ [=[Overlay on Health: the heal absorb is drawn over the health bar from its start.
Attached (into health): the heal absorb runs back from the end of the current health and never goes past zero.
Floating Bar: a separate bar you place anywhere on the frame.]=] ] = true
L[ [=[Overlay on Health: the whole shield is drawn over the health bar from its empty end.
Attached (overflows): the shield fills the missing health and, with Overflow above 0, runs on past the end of the bar. Show Overshield Glow marks when it reaches the end.
Attached (wraps back): the shield fills the missing health, and once it no longer fits the whole shield is drawn back over the health from the end of the bar.
Floating Bar: a separate bar you place anywhere on the frame.
Only Attached (overflows) draws past the end of the bar.]=] ] = true
L["Overlay Source"] = true
L["Overridden"] = true
L["Overridden by Auto Layout"] = true
L["Overridden in this layout"] = true
L["Override active"] = true
L["Override Border"] = true
L["Override Details"] = true
L["Override the addon's display language. Auto follows your WoW client language. Translations are community-contributed and may be incomplete."] = true
L["Overriding inherited value"] = true
L["Owner's Class Color"] = true
L["Padding"] = true
L["Page Tips"] = true
L["Pain"] = true
L["Paladin"] = true
L["Paladin Blessing"] = true
L["Pandemic"] = true
L["Pandemic Color"] = true
L["Parentheses  (name)"] = true
L["Parse a string first."] = true
L["Parse String"] = true
L["Part"] = true
L["Party"] = true
L["PARTY"] = true
L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = true
L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = true
L["Party and raid frames: layout, bars, auras and indicators."] = true
L["Party Frames"] = true
L["Party frames are currently disabled. Changes here will apply after re-enabling Party in the General tab and reloading."] = true
L["Party frames are disabled. Enable them in General settings to use party test mode."] = true
L[ [=[Party Frames
Drag to move]=] ] = true
L["Party Pinned %d"] = true
L["Party Position"] = true
L["Party Slot %d"] = true
L["Party to Raid"] = true
L["Party: %s"] = true
L["Party-only feature"] = true
L["Paste a filter string to import:"] = true
L["Paste a profile string to import:"] = true
L["Paste a string first."] = true
L["Paste any DandersFrames string: a profile, a click-cast profile or a filter."] = true
L["Paste string above, then Parse"] = true
L["Paste the wizard export string below:"] = true
L["Paths are relative to your WoW folder and must start with Interface\\. Pasting a full path works — anything before 'Interface' is stripped. Leave empty for DF Icons."] = true
L["Pattern:"] = true
L["Pending Text"] = true
L["Per-aura overrides"] = true
L["Percent"] = true
L["Percentage"] = true
L["Performance"] = true
L["Permanent Mover"] = true
L["Per-setting reset is not available for Aura Designer"] = true
L["Persist (sec)"] = true
L["Persist (seconds)"] = true
L["Personal Targeted"] = true
L["Personal Targeted Spells"] = true
L["Personal Targeted Spells: cast pickup, target changes, and why a cast was skipped"] = true
L["PET"] = true
L["Pet"] = true
L["Pet Buffs"] = true
L["Pet frame lifecycle and visibility"] = true
L["Pet Frame Settings"] = true
L["Pet Frames"] = true
L["Pet frames are grouped together in a separate container."] = true
L["Pet frames are positioned relative to their owner's frame."] = true
L["Pet Spacing"] = true
L["Phased"] = true
L["Phased Icon"] = true
L["PI Helper"] = true
L["PI Helper — Already has active Power Infusion"] = true
L["PI Helper — Icon"] = true
L["PI Helper — PI Icon"] = true
L["Pick a filter first."] = true
L["Pick a look above."] = true
L["Pick a Text Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = true
L["Pick a Text Designer template below for this layout. 'Inherit (Global)' follows your global one."] = true
L["Pick an Aura Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = true
L["Pick an Aura Designer template below for this layout. 'Inherit (Global)' follows your global one."] = true
L["Pick two frames to link, like Focus and Target. A frame can be linked to one other frame at a time."] = true
L["Pick two frames, then Link."] = true
L["Picked setting: %s%s%s from tab %s%s%s"] = true
L["Pill"] = true
L["Pin"] = true
L["Pin settings in popout"] = true
L["Ping Icon"] = true
L[ [=[Ping icons in raids need the hidden Blizzard raid frames running in the background. Reload to apply this.

Reload now?]=] ] = true
L[ [=[Ping icons in raids need the hidden Blizzard raid frames running in the background. Reload to apply this.

Reload now?]=] ] = true
L["Pinned"] = true
L["pinned"] = true
L["Pinned %d"] = true
L["Pinned Frames"] = true
L["Pinned frames are a party/raid feature. Leave on to keep them hidden in arena and battlegrounds, where the constant unit churn can hurt performance. Applies to both party and raid pinned sets."] = true
L["Pinned frames are based on your Party or Raid frames — choose which below. Change any setting to override it for these frames; use the reset button beside an overridden setting to revert it to the inherited value."] = true
L["Pinned frames init, layout changes, boss handler, test mode"] = true
L["Pinned Units"] = true
L["Pip Color"] = true
L["Pip Gap"] = true
L["Pip Height"] = true
L["Pips"] = true
L["Pixel-Perfect"] = true
L["Pixel-Perfect Scaling"] = true
L["Place %s at %s"] = true
L["Placed"] = true
L["PLACED ON FRAME"] = true
L["Placed on the Frame"] = true
L["Placement"] = true
L["PLACEMENT"] = true
L["Play Once"] = true
L["Play when the buff is applied"] = true
L["Player"] = true
L["PLAYER"] = true
L["Player (in raid)"] = true
L["Player and Target show different icons (resting, combat, leader)."] = true
L["Player Dispellable"] = true
L["Player Frames"] = true
L["Player Range"] = true
L["Player, target, target of target, focus, pet and boss frames."] = true
L["Players"] = true
L["Players Grow From"] = true
L["Players Per Column"] = true
L["Players Per Row"] = true
L["Players stack horizontally, groups grow top-to-bottom."] = true
L["Players stack vertically, groups grow left-to-right."] = true
L["Players you add yourself (drag, the role buttons, or Add Offline Player) always stay pinned. This only affects members added automatically by role: leave it on to keep them after they go offline or leave the group, or off to drop them from the set."] = true
L["Plays a sound. Nothing changes on the frame."] = true
L["Plays your chosen sound when a group member's cooldown makes them worth infusing."] = true
L["Please enter a macro name"] = true
L["Please enter a profile name."] = true
L["Please enter a spell name"] = true
L["Please enter macro text"] = true
L["Please select an action!"] = true
L["Please set a binding key first."] = true
L["Poison"] = true
L["Poison debuffs, whoever can dispel them."] = true
L["Popup and dialog config errors"] = true
L["Portrait"] = true
L["Portrait Alpha"] = true
L["Portrait: on the portrait's top and bottom edges, clear of auras and cast bars. Uses the frame when the portrait is off or sits inside the frame."] = true
L["Position"] = true
L["Position & anchors"] = true
L["Position & Direction"] = true
L["Position managed by: %s"] = true
L["position mirrored"] = true
L["position mirrored, size and style shared"] = true
L["Position Overridden"] = true
L["Position reset."] = true
L["position shared"] = true
L["position, size and style shared"] = true
L["Positions mirror. %s keeps its own size and style."] = true
L["Potions"] = true
L["Power"] = true
L["Power %"] = true
L["Power Bar Alpha"] = true
L["Power Bar Color"] = true
L["Power Bar Height"] = true
L["Power Deficit"] = true
L["Power Externals"] = true
L["Power Infusion"] = true
L["Power Infusion Helper"] = true
L["Power Infusion, their cooldown, or one per cooldown they have up."] = true
L["Power Type"] = true
L["Power Type gives each resource its own game colour — blue mana, yellow energy, red rage. Class colours every bar by the unit's class instead, and Custom uses one fixed colour for everyone."] = true
L["Power Type String"] = true
L["Power Word: Fortitude (Priest)"] = true
L["Pre-configure players before they join the group"] = true
L["Prefix"] = true
L["Preset:"] = true
L["Preset: %s"] = true
L["Presets"] = true
L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = true
L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = true
L["Press Ctrl+A to select all, then Ctrl+C to copy"] = true
L["Press Ctrl+C to copy, then Escape to close"] = true
L["Press Ctrl+C to copy:"] = true
L["Press key/click/scroll..."] = true
L["Preview"] = true
L["Preview Frames"] = true
L["Preview placeholder (visual mockup)"] = true
L["Preview Scale"] = true
L["Preview Sound"] = true
L["Preview:"] = true
L["Priest"] = true
L["Priority"] = true
L["Priority Debuffs"] = true
L["Priority:"] = true
L["Private Aura Dispel Overlay"] = true
L["Private Aura Dispels"] = true
L["Private Aura Overlay Setup"] = true
L["Proc"] = true
L["Proc Start Flash"] = true
L["Profile"] = true
L["Profile \"%s\" has no overrides."] = true
L["Profile '%s' already exists."] = true
L["Profile '%s' does not exist."] = true
L["Profile Actions"] = true
L["Profile imported successfully!"] = true
L["Profile imported: %s"] = true
L["Profile load, save, switch, full refresh"] = true
L["Profile matched to loadout"] = true
L["Profile Name"] = true
L["Profile not found"] = true
L["Profile reset to defaults: %s"] = true
L["Profile Settings"] = true
L["Profile switch to '%s' queued (in combat)"] = true
L["Profile:"] = true
L["Profile: %s"] = true
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = true
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = true
L["Profiles"] = true
L["Profiles From Another Game Version"] = true
L["Profiles include both Party and Raid settings. Exporting and importing always works on the profile as a whole, no matter which mode tab is selected above. Use the 'Export for' and 'Import for' checkboxes in each column to choose which mode's settings are included."] = true
L["Profiles include both Party and Raid settings. Use the 'Export for' and 'Import for' checkboxes to choose which mode's settings are included."] = true
L["Pull Timer"] = true
L["Pull Timer Duration"] = true
L["Pulls the border inward (positive) or pushes it outward (negative) from the edge. Thickness is how heavy the line is, Inset is how far in it sits, Offset slides the whole border sideways."] = true
L["Pulsate"] = true
L["Pulsate Backing Frame"] = true
L["Pulsate Border"] = true
L["Pulse"] = true
L["Pulse Animation"] = true
L["Pulse Overlay"] = true
L["Pulses the highlight in and out instead of holding it steady."] = true
L["Purgeable"] = true
L["Purple"] = true
L["Puts an icon on the party member an enemy is about to hit, so you can react to incoming danger. It works by matching the enemy's target to your group by class, role, race, and sex."] = true
L["PvP Icon"] = true
L["Quarter"] = true
L["Question"] = true
L["Question:"] = true
L["Quick Bind"] = true
L["Quick Bind Mode"] = true
L["Quick Macro"] = true
L["Quick Macro Builder"] = true
L["QUICK PRESETS"] = true
L["Quick Switch CC Profile"] = true
L["Quick Switch Profile"] = true
L["Race"] = true
L["Race / Level / Faction"] = true
L["Racial"] = true
L["Racials"] = true
L["Rage"] = true
L["Raid"] = true
L["RAID"] = true
L["Raid Auto Layouts"] = true
L["Raid Buffs"] = true
L["Raid container position writes (jumping/stuck-position bug)"] = true
L["Raid Cooldowns"] = true
L["Raid Debuffs"] = true
L["Raid Frames"] = true
L["Raid frames are currently disabled. Changes here will apply after re-enabling Raid in the General tab and reloading."] = true
L["Raid frames are disabled. Enable them in General settings to use raid test mode."] = true
L["Raid frames centered."] = true
L["Raid Group %d"] = true
L["Raid Group %d (header)"] = true
L["Raid Group Labels"] = true
L["Raid In Combat"] = true
L["Raid Layout Mode"] = true
L["Raid Pinned %d"] = true
L["Raid Position"] = true
L["Raid position reset."] = true
L["Raid Role (MT/MA)"] = true
L["Raid Role Icon (MT/MA)"] = true
L["Raid Slot %d"] = true
L["Raid Target Icon"] = true
L["Raid to Party"] = true
L["Raid/Party"] = true
L["Raid: %s"] = true
L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = true
L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = true
L["Raids"] = true
L["Raids, battlegrounds (1-40)"] = true
L["Raise strata or frame level if the overlay is hidden by frame text on short/wide frames."] = true
L["Raise to HIGH if boss debuff icons render behind the frame on small icon sizes."] = true
L["Range"] = true
L["Range Check Interval"] = true
L["Range Check Spell"] = true
L["Range fading checks and cache decisions"] = true
L["Ranged DPS"] = true
L["Rank %d"] = true
L["Rare"] = true
L["Rare Color"] = true
L["Rare Elite"] = true
L["Rare Elite Color"] = true
L["Reaction"] = true
L["Ready Check"] = true
L["Ready Check Icon"] = true
L["Ready to add"] = true
L["Ready to copy"] = true
L["Rebuild the element list from your current built-in name, health, and status text. This replaces all existing Text Designer elements for this mode."] = true
L["Received Nicknames"] = true
L["Received nicknames"] = true
L["Received only"] = true
L["Recent"] = true
L["Recolours the frame background"] = true
L["Recolours the frame itself"] = true
L["Recolours the health bar"] = true
L["Recolours the health numbers"] = true
L["Recolours the player's name"] = true
L["Recommendation:"] = true
L["Recommended"] = true
L["Recommended: enable 'All Debuffs' to see all relevant debuffs, especially for healers."] = true
L["Recovered %d raid settings from interrupted auto layout editing session."] = true
L["Red"] = true
L["Red X"] = true
L["Redid: %s"] = true
L["Redo"] = true
L["Reduced Max Health"] = true
L["Refresh"] = true
L["Reload"] = true
L["Reload & Disable Blizzard Party"] = true
L["Reload & Disable Blizzard Raid"] = true
L["Reload & Enable Blizzard Party"] = true
L["Reload & Enable Blizzard Raid"] = true
L["Reload Later"] = true
L["Reload Now"] = true
L["Reload Required"] = true
L["Reload separators and init confirmation"] = true
L["Reload to finish turning on Unit Frames."] = true
L["Reload UI"] = true
L["Remaining"] = true
L["Remaining / Total"] = true
L["Remove"] = true
L["Remove all bindings from the current profile."] = true
L["Remove Offline"] = true
L["Remove Pinned Set"] = true
L["Remove this bar."] = true
L["Remove this condition group."] = true
L["Remove this pinned set? Its members and settings will be lost."] = true
L["Remove this ring."] = true
L["Remove this stop"] = true
L["Removes all Aura Designer overrides from this auto layout, restoring it to match your global profile."] = true
L["Removes this link. Both frames keep the settings they have now. Nothing is reset."] = true
L["Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved."] = true
L["Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved. Players who join during combat appear on the main frames when combat ends."] = true
L["Removes your player frame from the DandersFrames party display."] = true
L["Rename"] = true
L["Rename Current Profile"] = true
L["Rename filter:"] = true
L["Rename preset:"] = true
L["Rename Profile"] = true
L["Rename template:"] = true
L["Renamed profile '%s' to '%s'."] = true
L["Renamed profile: %s → %s"] = true
L["Rendering"] = true
L["Renders text with signed-distance-field smoothing for sharper edges at any size. Applies to None and Outline styles only (not Monochrome, Thick, or Shadow)."] = true
L["Replace"] = true
L["Replace Blizzard's color picker with the DandersFrames color picker for this addon."] = true
L["Replace Buffs"] = true
L["Replace character names with custom nicknames on party and raid frames."] = true
L["Request"] = true
L["Res + Mass"] = true
L["Res + Mass + Combat"] = true
L["Reset"] = true
L["Reset %d %s settings to defaults."] = true
L["Reset %s settings on %s mode to defaults. Other settings are not affected."] = true
L["Reset %s settings to defaults. This cannot be undone."] = true
L[ [=[Reset %s settings to defaults?

%s keeps its text: this frame gets its own template, and its text look is no longer linked.

This cannot be undone.]=] ] = true
L[ [=[Reset %s settings to defaults?

%s

This cannot be undone.]=] ] = true
L[ [=[Reset %s settings to defaults?

The linked settings on %s are reset too.

This cannot be undone.]=] ] = true
L[ [=[Reset %s settings to defaults?

This cannot be undone.]=] ] = true
L[ [=[Reset %s settings to defaults?

This only affects %s settings on the current %s mode. This cannot be undone.]=] ] = true
L[ [=[Reset %s settings to defaults?

%s

This cannot be undone.]=] ] = true
L[ [=[Reset %s settings to defaults?

This cannot be undone.]=] ] = true
L[ [=[Reset %s settings to defaults?

This only affects %s settings on the current %s mode. This cannot be undone.]=] ] = true
L["Reset %s?"] = true
L["Reset All Aura Configs"] = true
L[ [=[Reset ALL aura configurations to defaults?

This cannot be undone.]=] ] = true
L[ [=[Reset ALL aura configurations to defaults?

This cannot be undone.]=] ] = true
L[ [=[Reset all Aura Designer settings in this auto layout to match your global profile?

This cannot be undone.]=] ] = true
--[[Translation missing --]]
L[ [=[Reset all Aura Designer settings in this auto layout to match your global profile?

This cannot be undone.]=] ] = ""
L[ [=[Reset all bindings to defaults?

This will set:
• Left Click = Target Unit
• Right Click = Open Menu

%sThis cannot be undone.%s]=] ] = true
L[ [=[Reset all bindings to defaults?

This will set:
• Left Click = Target Unit
• Right Click = Open Menu

%sThis cannot be undone.%s]=] ] = true
L["Reset All to Default"] = true
L["Reset Aura Designer to Global"] = true
L["Reset bindings to defaults (Target + Menu). %d custom binding(s) removed."] = true
L["Reset Border to Inherited"] = true
L["Reset Colors to Default"] = true
L[ [=[Reset current profile to defaults?
Everything in it goes back to how a new profile starts, including Party, Raid, colours and auto layouts.]=] ] = true
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = true
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = true
L["Reset Page"] = true
L["reset party + raid profiles to defaults"] = true
L["Reset Position"] = true
L["Reset Position to Global"] = true
L["Reset Profile to Defaults"] = true
L["reset settings window size/position"] = true
L["Reset this setting to its global value."] = true
L["Reset to Default"] = true
L["Reset to Defaults"] = true
L["Reset to Global"] = true
L["Reset to Global Order"] = true
L["Reset to inherited value"] = true
L["Reset: %s"] = true
L["Resolve"] = true
L["Resource Bar"] = true
L["Resource Bar Settings"] = true
L["Resource Colors"] = true
L["Rested Indicator"] = true
L["Resting Icon"] = true
L["Restore this filter's spell list to its defaults. Other filters are not affected."] = true
L["Result"] = true
L["Result: %s"] = true
L["Resurrection"] = true
L["Resurrection Icon"] = true
L["Resurrection Icon Tooltips"] = true
L["Resurrection Incoming"] = true
L["Resurrection Pending"] = true
L["Reverse Fill"] = true
L["Reverse Fill Direction"] = true
L["Reverse Order"] = true
L["Reverse Overlay Fill"] = true
L["Reverse Position"] = true
L["Reverse the sort direction."] = true
L["Right"] = true
L["Right Click"] = true
L["Right Edge"] = true
L["Right Edge is not available in the Blizzard API."] = true
L["Right of Health Bar"] = true
L["Right of Owner"] = true
L["Right of Party"] = true
L["Right of Raid"] = true
L["Right to Left"] = true
L["Right-click"] = true
L["Right-click to delete"] = true
L["Right-click to save"] = true
L["Right-Click:"] = true
L["Right-click: Edit/View"] = true
L["Ring"] = true
L["Ring draws health and power as rings round a round portrait, and the frame becomes a square of Ring Size. The cast bar stays a bar."] = true
L["Ring Size"] = true
L["Ring Text Template"] = true
L["Ring: Above"] = true
L["Ring: Below"] = true
L["Ring: Center"] = true
L["Ring: Left Side"] = true
L["Ring: Right Side"] = true
L["Rings"] = true
L["Rings the buffs you can purge or steal from an enemy and shows them first."] = true
L["Rings: %d"] = true
L["Ripple"] = true
L["Rogue"] = true
L["Role"] = true
L["Role Colors"] = true
L["Role Debuffs"] = true
L["Role Icon"] = true
L["Role icon show/hide decisions and combat transitions"] = true
L["Role Priority"] = true
L["Roles"] = true
L["Rounded Box"] = true
L["Rounded Corners"] = true
L["Row Spacing"] = true
L["Rows"] = true
L["Rows Grow From"] = true
L["Rule #%d (%s) is higher in the list and already matches these names, so this rule never applies. Move it above #%d to use it."] = true
L["Rules are checked top to bottom — the first one that matches a name wins. Drag a row by its grip to change priority."] = true
L["Run"] = true
L["Run %s again to turn this off."] = true
L["Run Overlay Setup Wizard"] = true
L["Run Script"] = true
L["Run Setup Wizard"] = true
L["Runic Power"] = true
L["Runtime"] = true
L["Runtime: %s"] = true
L["s"] = true
L["Same"] = true
L["Same as Party Frames"] = true
L["Same on both frames."] = true
L["Same positions. %s keeps its own size and style."] = true
L["Same size and style. Each frame places it on its own."] = true
L["Save"] = true
L["Save & Close"] = true
L["Save Anyway"] = true
L["Save Changes"] = true
L["Saved"] = true
L["Saved Nicknames"] = true
L["Saved nicknames"] = true
L["Scale"] = true
L["Scale the settings window."] = true
L["Screen (Free)"] = true
L["Script executed successfully."] = true
L["Script Runner"] = true
L["Scroll Down"] = true
L["Scroll Up"] = true
L["Search every setting..."] = true
L["Search fonts..."] = true
L["Search Results"] = true
L["Search sounds..."] = true
L["Search spells..."] = true
L["Search textures..."] = true
L["Search unavailable during combat"] = true
L["Search..."] = true
L["Second frame"] = true
L["Seconds"] = true
L["Secure header creation, attributes and re-anchoring"] = true
L["Secure position handler trigger and snippet runs"] = true
L["Secure sort handler, snippets and frame registration"] = true
L["See Also:"] = true
L["Segment Reveal"] = true
L["Select"] = true
L["Select a debuff to hide it from this bar. These are the only debuffs the game lets us hide."] = true
L["Select a destination"] = true
L["Select a filter"] = true
L["Select a spell"] = true
L["Select a step to edit"] = true
L["Select All Text"] = true
L["Select any tab"] = true
L["Select Class"] = true
L["Select indicator..."] = true
L["Select or create a wizard"] = true
L["Select trigger for %s"] = true
L["Select which spell to use for range checking. Auto will use your spec's default healing/friendly spell."] = true
L["Select..."] = true
L["Selected filters are combined — a buff matching any of them is shown."] = true
L["Selected: %d"] = true
L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = true
L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = true
L["Selection"] = true
L["Selection Highlight"] = true
L["Selection Settings"] = true
L["Selection, hover, aggro and threat highlights."] = true
L["Self"] = true
L["Self Position"] = true
L["Self-Target Color"] = true
L["Separate"] = true
L["Separate All"] = true
L["Separate by default"] = true
L["Separate by default because it follows the way health fills, which mirroring does not flip."] = true
L["Separate by default for the same reason as Absorbs."] = true
L["Separate Combat Fade"] = true
L["Separate In-Combat Fade"] = true
L["Separate Melee & Ranged DPS"] = true
L["Separate Pet Group"] = true
L["Separator"] = true
L["Set 3D Portrait to 3D Model to change this."] = true
L["Set a font and outline style, then click Apply to update ALL text elements."] = true
L["Set by the active auto layout"] = true
L["Set by this auto layout"] = true
L["Set Focus"] = true
L["Set for this pinned set"] = true
L["Set Frame Style to Bars to change this."] = true
L["Set Frame Style to Ring to change this."] = true
L["Set per indicator. Can't blend colors — always steps."] = true
L["Set the per-dispel-type colours on the %s."] = true
L["Set up its Triggers, then add effects the same way as any other pool."] = true
L["Set up separately for each specialization."] = true
L[ [=[Setting: %s
Current value: %s

Enter the value to set, or highlight for the user.]=] ] = true
L[ [=[Setting: %s
Current value: %s

What should happen when '%s' is selected?]=] ] = true
--[[Translation missing --]]
L[ [=[Setting: %s
Current value: %s

Enter the value to set, or highlight for the user.]=] ] = ""
--[[Translation missing --]]
L[ [=[Setting: %s
Current value: %s

What should happen when '%s' is selected?]=] ] = ""
L["Settings"] = true
L["Settings Font"] = true
L["Settings Font Outline"] = true
L["Settings on this page apply globally — changes persist across both the Party and Raid sections."] = true
L["Settings Panel Appearance"] = true
L["Settings search: breadcrumb resolution and navigation failures"] = true
L["Settings that start out different on each frame."] = true
L["Settings to Apply"] = true
L["Settings to include"] = true
L["Settings window internals — slider drag paths, relayout"] = true
L["Setup"] = true
L["Setup wizard strings are no longer supported."] = true
L["Setup Wizards"] = true
L["Shadow"] = true
L["Shadow Color"] = true
L["Shadow Colour"] = true
L["Shadow offset and colour are controlled in General > Global Fonts."] = true
L["Shadow offset and colour are set in %s."] = true
L["Shadow Offset X"] = true
L["Shadow Offset Y"] = true
L["Shadow Settings"] = true
L["Shadow settings are controlled in General > Global Fonts."] = true
L["Shadow Size"] = true
L["Shadow X Offset"] = true
L["Shadow Y Offset"] = true
L["Shaman"] = true
L["Shape"] = true
L["Shapes"] = true
L["Share now"] = true
L["Share via"] = true
L["Shared"] = true
L["Shared across all your specializations."] = true
L["Shared Border"] = true
L["Shared by all duration text."] = true
L["Shared UI kit"] = true
L["Shared, but flipped left to right, so the frames face each other."] = true
L["Sharing & Sync"] = true
L["Shields & Heals"] = true
L["Shift+Left Click"] = true
L["Shift+Right Click"] = true
L["Shortens the bar so it sits inside the frame border instead of spanning its full length. Leave off to keep the bar exactly as long as the health bar, with the frame border overlapping its ends."] = true
L["Shortest Remaining"] = true
L["Show"] = true
L["SHOW"] = true
L["Show a pulsing yellow glow around the frame."] = true
L["Show a soft gold glow around the outside of the frame."] = true
L["Show All Roles Out of Combat"] = true
L["Show All Textures"] = true
L["Show Arrow Prefix"] = true
L["Show Arrow Suffix"] = true
L["Show as Text"] = true
L["Show Auras"] = true
L["Show Background"] = true
L["Show Border"] = true
L["Show Buffs"] = true
L["Show Caster Name"] = true
L["Show Cooldown Swipe"] = true
L["Show Corner Marker"] = true
L["show DandersFrames users in your group"] = true
L["Show Debuffs"] = true
L["Show Dispel Icon"] = true
L["Show Dispel Symbol"] = true
L["Show Dispel Text"] = true
L["Show DPS"] = true
L["Show Duration"] = true
L["Show Duration Numbers"] = true
L["Show Duration Text"] = true
L["Show Empower Stages"] = true
L["Show every buff with no filtering."] = true
L["Show every debuff with no filtering."] = true
L["Show every debuff. Tick Hide on a category to take it away."] = true
L["Show Expiring Border"] = true
L["Show Expiring Tint"] = true
L["Show for Roles"] = true
L["Show Frame Border"] = true
L["Show Gradient"] = true
L["Show Group Label"] = true
L["Show Healer"] = true
L["Show Heals From"] = true
L["Show health bars for player and party/raid member pets, anchored to their owner's frame. Pet frames hide when owner dies."] = true
L["Show Health Percentage"] = true
L["Show Hover State"] = true
L["Show Icon"] = true
L["Show In Combat"] = true
L["Show in content types:"] = true
L["Show in Solo Mode"] = true
L["Show In-Combat Fade When Hovering"] = true
L["Show Interrupted Visual"] = true
L["Show Kick-Ready Mark"] = true
L["Show Label"] = true
L["Show Latency"] = true
L["Show LFG Eye for Cross-Instance"] = true
L["Show Main Assist"] = true
L["Show Main Tank"] = true
L["Show me"] = true
L["Show Minimap Button"] = true
L["Show Offscreen Nameplates"] = true
L["Show older releases"] = true
L["Show On Current Health Only"] = true
L["Show on Hover"] = true
L["Show on Hover Only"] = true
L["Show only friendly boss units that can be healed"] = true
L["Show Out of Combat"] = true
L["Show Overheal"] = true
L["Show Overlay For"] = true
L["Show Overshield Glow"] = true
L["Show Party/Raid Side Menu"] = true
L["Show Pets"] = true
L["Show Placeholder Frames in Test Mode"] = true
L["Show Portrait"] = true
L["Show Power Bar"] = true
L["Show rested indicators when in a rested area (inn, city)."] = true
L["Show Shadow"] = true
L["Show Spark"] = true
L["Show Spell Name"] = true
L["Show Spell Target"] = true
L["Show Stacks"] = true
L["Show Tail"] = true
L["Show Tank"] = true
L["Show Target Name"] = true
L["Show Text"] = true
L["Show the animated ZZZ icon on the player frame."] = true
L["Show the DF color picker when any addon opens a color picker."] = true
L["Show the dragon and the border on this classification."] = true
L["Show the login message"] = true
L["Show the triggering cooldown's icon"] = true
L["Show Timer"] = true
L["Show Untargeted Casts"] = true
L["Show When"] = true
L["Show When Missing"] = true
L["Show when Power Infusion is on Cooldown"] = true
L["Show X Mark"] = true
L["Show:"] = true
L["Showing %d of %d effects. Untick any you don't want this indicator to show."] = true
L["Showing %s settings in the current profile. Click a row to jump to the setting."] = true
L["Showing the settings on the Global tab: account-wide ones, and those shared by Party and Raid. Click a row to jump to the setting."] = true
L["Shown"] = true
L["Shows a bar on each icon that drains with the aura's remaining time."] = true
L["Shows a bar when an enemy is casting a spell targeting a party/raid member."] = true
L["Shows a border ring around the entire frame when a boss debuff is active."] = true
L["Shows a colored border/glow when a dispellable debuff is present."] = true
L["Shows a glow at max health when absorb exceeds the clamp limit."] = true
L["Shows a glow at the end of the health bar when the absorb is bigger than the missing health."] = true
L["Shows a group member's ping on the frame of the unit they pinged."] = true
L["Shows a short letter code on each debuff for its dispel type — Ma for Magic, Po for Poison, and so on. Uses the game's own wording for your language."] = true
L["Shows an icon when an enemy is casting a spell targeting a party/raid member."] = true
L["Shows an icon when party members have a defensive cooldown active (Pain Suppression, Ironbark, etc.)."] = true
L["Shows crossed swords on a party/raid member who is in combat."] = true
L["Shows effects that reduce incoming healing (like Necrotic stacks)."] = true
L["Shows icon when party members are missing raid buffs."] = true
L["Shows incoming targeted spells on YOU in the center of your screen."] = true
L["Shows on a friendly party/raid member carrying a battleground objective (flag, orb). Only active inside battlegrounds."] = true
L["Shows the ping wheel & party management menu when Blizzard frames are disabled."] = true
L["Shows the ping wheel & party management menu."] = true
L["Shows who is worth infusing, and goes dark while your Power Infusion is on cooldown."] = true
L["Side"] = true
L["Side Menu"] = true
L["Sides Axis"] = true
L["Sides Only"] = true
L["Single Bar"] = true
L["Single Select"] = true
L["Size"] = true
L["Size & Orientation"] = true
L["Size & Position"] = true
L["Size & Spacing"] = true
L["Size & Spacing From"] = true
L["Size & Style"] = true
L["Size (0 = bar height)"] = true
L["Size (0 = frame height)"] = true
L["size and style shared"] = true
L["Size and style."] = true
L["Size Step"] = true
L["Size, colours and what it shows."] = true
L["Size, style (3D, 2D, class), zoom, border."] = true
L["Sized as %s"] = true
L["Sizes and positions are not copied from group frames."] = true
L["Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Height slider below greys out while this is on."] = true
L["Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Width slider below greys out while this is on."] = true
L["Skip for now"] = true
L["Skip the highlight on tanks in your group — they are supposed to have threat, so lighting them up is noise. Everyone else still shows."] = true
L["Skyfury (Shaman)"] = true
L["Skyriding"] = true
L["Slide In"] = true
L["Smart Res:"] = true
L["Smart Resurrection"] = true
L["Smooth"] = true
L["Smooth Bar Animation"] = true
L["Snap to Grid"] = true
L["Snaps sizes and borders to exact pixels for crisp rendering."] = true
L["Soft Edge"] = true
L["Softens the end of the fill."] = true
L["Solid"] = true
L["Solid (BLEND)"] = true
L["Solid Border"] = true
L["Solid Square"] = true
L["Solo"] = true
L["Solo Mode"] = true
L["Solo mode %s"] = true
L["Solo Mode: Show your player frame when not in a group."] = true
L["Some bars in this ring overlap and draw over each other."] = true
L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = true
L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = true
L["Some changes only take effect after a reload."] = true
L[ [=[Some of your profiles came from retail. Their Aura Designer setup has been put aside because spell IDs differ on WoW Forever, and comes back if you use them on retail again.

WoW Forever has no built-in spell list yet: create a custom filter in the Filter Designer and add spells by ID.]=] ] = true
L["Some of your profiles came from WoW Forever. Their Aura Designer setup has been put aside because spell IDs differ on retail, and comes back if you use them on WoW Forever again."] = true
L["Sort by Class (within role)"] = true
L["Sort Order"] = true
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = true
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = true
L["Sort your own auras before other players'. Unavailable on Default (which already shows yours first) and on Order Applied (which keeps one fixed order)."] = true
L["Sorted with Group"] = true
L["Sorting"] = true
L["Sound"] = true
L["Sound Alert"] = true
L["Sound Alerts"] = true
L["Sound alerts only work when you are in a group."] = true
L["Sound alerts play when anyone gains this buff, including your own casts."] = true
L["Sound Channel"] = true
L["Sound Effects"] = true
L["Sound file could not be played: %s"] = true
L["Source"] = true
L["Source Mode"] = true
L["Space inside this ring, between it and the ring or portrait within."] = true
L["Spacing"] = true
L["Spacing X"] = true
L["Spacing Y"] = true
L["Spark"] = true
L["Spec & Character"] = true
L["Spec Default"] = true
L["Spec Icon"] = true
L["Spec:"] = true
L["Specialization"] = true
L["Specialization data not available."] = true
L["Spell database may be outdated."] = true
L["Spell database: %s (build %d)"] = true
L["Spell Group"] = true
L["Spell Icon"] = true
L["Spell ID"] = true
L["Spell IDs: %s"] = true
L["Spell Name"] = true
L["Spell Name Position"] = true
L["Spell:"] = true
L["Spells"] = true
L["Spells flagged as important by Blizzard."] = true
L["Spells you choose yourself"] = true
L["Spirit of Redemption Fading"] = true
L["Split (Mine + Others)"] = true
L["Square"] = true
L["Square Color"] = true
L["Stack Anchor"] = true
L["Stack Count"] = true
L["Stack Font"] = true
L["Stack Gained"] = true
L["Stack Minimum"] = true
L["Stack Offset X"] = true
L["Stack Offset Y"] = true
L["Stack Outline"] = true
L["Stack Scale"] = true
L["Stack Text"] = true
L["Stack Text Color"] = true
L["Standalone"] = true
L["Standard"] = true
L["Standard buff visibility is managed on the Buff Bar page."] = true
L["Standard Buffs"] = true
L["Standard Buffs are also visible on frames."] = true
L["Star"] = true
L["START"] = true
L["Start"] = true
L["Start (Left/Top)"] = true
L["Start = Left/Top, End = Right/Bottom depending on direction."] = true
L["Start Delay (sec)"] = true
L["Start of Group"] = true
L[ [=[Start: Above/left of groups.
Center: Middle of the group.
End: Below/right of groups.]=] ] = true
L[ [=[Start: Above/left of groups.
Center: Middle of the group.
End: Below/right of groups.]=] ] = true
L["Starts at"] = true
L["Starts with"] = true
L["Starts with: matches any character whose name begins with this text."] = true
L["State Overrides"] = true
L["Static"] = true
L["Static (No Reorder)"] = true
L["Status"] = true
L["Status Icon Text Settings"] = true
L["Status Icons"] = true
L["Status Text"] = true
L["Status Text (Dead/Offline)"] = true
L["Status Text Alpha"] = true
L["Step %d of %d"] = true
L["Step 1: Click here with desired key combo"] = true
L["Step 2: Select Action"] = true
L["Step 3: Combat Condition (optional)"] = true
L["Step Editor"] = true
L["Step ID"] = true
L["Steps"] = true
L["steps"] = true
L["Stops the health bar at the inner edge of the frame border instead of running under it, so the border sits over the frame background rather than over health. The resource bar keeps inside the border too."] = true
L["Stops the raid buffs tracked here from also taking up a slot in the normal buff row, so the missing-buff icon is the only place they appear."] = true
L["Style"] = true
L["Suffix"] = true
L["Summary"] = true
L["Summary Step"] = true
L["Summon"] = true
L["Summon Icon"] = true
L["Support / diagnostics"] = true
L["Support DandersFrames Development"] = true
L["Support DandersFrames on Patreon"] = true
L["Support with Patreon"] = true
L["Support with PayPal"] = true
L["Switch this on under Triggers first — the helper is not watching it."] = true
L["Switched to profile: %s"] = true
L["Switched to profile: %s (%s)"] = true
L["Switches to a second color while the buff is inside its refresh window — the moment when recasting wastes none of the remaining time. The game sets this window per spell, so there is no threshold to choose. Buffs you cannot refresh never have one."] = true
L["Symbiotic Relationship"] = true
L["Symbol Opacity"] = true
L["Symbol Position"] = true
L["Symbol Size"] = true
L["Sync"] = true
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = true
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = true
L["Sync from WoW"] = true
L["Sync with %s"] = true
L["Sync with Raid"] = true
L["Sync: %s"] = true
L["Synced with %s"] = true
L["Synced: %s"] = true
L["Tail Offset X"] = true
L["Take Class Power off the rings to change this."] = true
L["Tank"] = true
L["Tank Blessing"] = true
L["Tank Cooldowns"] = true
L["Tank Icon Path"] = true
L["Tank Text"] = true
L["Tanking (Red)"] = true
L["Tanking Text"] = true
L["Tanks"] = true
L["Tapped"] = true
L["TARGET"] = true
L["Target"] = true
L["Target Marker Icon"] = true
L["Target Name"] = true
L["Target Name Class Color"] = true
L["Target Name Position"] = true
L["Target of Target"] = true
L["Target of Target can only be Blizzard when Target is."] = true
L["Target on cast"] = true
L["Target only exists when you have a target, so its rules usually differ."] = true
L["Target Order"] = true
L["Target Type:"] = true
L["Target Unit"] = true
L["Target unit when click-casting"] = true
L["Targeted List"] = true
L["Targeted List cast pickup + why a cast was dropped, stop, interrupter lookup"] = true
L["Targeted List is a Party-only feature. Switch to Party mode to configure."] = true
L["Targeted Spell Alpha"] = true
L["Targeted Spell Click-Through"] = true
L["Targeted Spells"] = true
L["Targeted Spells (on frames)"] = true
L["Targeted Spells can't tell %s apart (identical class/race/sex/role) — their casts won't show on frames."] = true
L["Targeted Spells guesses who an enemy is targeting from their class, role, race, and sex. Members who share all four can't be told apart and won't show an icon."] = true
L["Targeted Spells is back"] = true
L[ [=[Targeted Spells isn't available on raid frames — too many members share the same class, role, race, and sex to tell them apart.

Personal Targeted Spells still works for casts targeting you.]=] ] = true
L["Targeting"] = true
L["Targeting Fallback:"] = true
L["Targeting: %s"] = true
L["Template Name"] = true
L["Template:"] = true
L["Templates"] = true
L["Templates can be used by Party, Raid, Auto Layouts and Pinned Frames."] = true
L["Test"] = true
L["Test Count"] = true
L["Test frames stay visible while frames are unlocked - they will hide when you lock."] = true
L["Test Mode"] = true
L["Test mode disabled."] = true
L["Test mode enabled."] = true
L["Test mode ended — entering combat."] = true
L["Test mode is on"] = true
L["Test Mode: %s"] = true
L["Text"] = true
L["Text Alpha"] = true
L["Text Color"] = true
L["Text Colors:"] = true
L["Text Designer"] = true
L["Text Designer is disabled"] = true
L["Text Designer Preset"] = true
L["Text Designer render and mirror state"] = true
L["Text Designer Template"] = true
L["Text Elements"] = true
L["Text Font"] = true
L["Text Format"] = true
L["Text Group"] = true
L["Text Groups"] = true
L["Text Position"] = true
L["Text Scale"] = true
L["Texts"] = true
L["Texture"] = true
L["Texture & Colors"] = true
L["Texture and atlas resolution, including missing-file fallback"] = true
L["Texture Layers"] = true
L["Texture, colour, overshield glow."] = true
L["Texture, colour."] = true
L["That binding already exists."] = true
L["That doesn't look like a DandersFrames string."] = true
L["That doesn't look like a filter string."] = true
L["That filter can't be exported."] = true
L["That filter string is corrupt or incomplete."] = true
L["That filter string is too large."] = true
L["That's a click casting string. Import it from the Click Casting page instead."] = true
L["That's a profile string. Import it from the Profiles page instead."] = true
L["That's a setup wizard string, not a filter."] = true
L["The Aura Designer bar."] = true
L["The Aura Designer template."] = true
L["The bar runs the whole side while it matches the health bar"] = true
L["The binding will be saved, but it will not trigger in-game."] = true
L["The Buff Bar picks its own filters, on its own page."] = true
L["The buff bar shows auras. The Aura Designer makes the frame react to them — recolour the health bar, ring the frame, flash a corner icon, play a sound. Per spell, or per filter."] = true
L["The buff they actually used — one of them, if several are up at once."] = true
L["The corner it starts from, growth direction, offsets."] = true
L["The Default profile can't be renamed."] = true
L["The Defensive Icon picks its own filters, on its own page."] = true
L["The expiry border and tint always step between colors."] = true
L["The first image shows the overlay border active on a frame. The second shows the standard boss debuff icon only."] = true
L[ [=[The frame border overlay is rendered entirely by Blizzard and has some visual quirks that cannot be fixed:

%sOrange borders%s will appear for boss debuffs that are %snot dispellable%s. Only dispellable debuffs show the standard coloured border.

Floating %sstack count text%s may appear on the frame, separate from the icon.

The overlay is not a perfect solution and may look rough in some encounters. Enable at your own risk.]=] ] = true
--[[Translation missing --]]
L[ [=[The frame border overlay is rendered entirely by Blizzard and has some visual quirks that cannot be fixed:

%sOrange borders%s will appear for boss debuffs that are %snot dispellable%s. Only dispellable debuffs show the standard coloured border.

Floating %sstack count text%s may appear on the frame, separate from the icon.

The overlay is not a perfect solution and may look rough in some encounters. Enable at your own risk.]=] ] = ""
L["The frame position is overridden in this layout."] = true
L["The game applies this limit to each category separately. Your filters use %d categories, so up to %d debuffs can show at once."] = true
L["The innermost ring is at the top."] = true
L["The list starts with only the textures made for this layer. Tick to choose from every bar texture you have, including other addons'."] = true
L["The lower piece, under the frame. Off on Boss frames, where each boss's cast bar sits under it."] = true
L[ [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=] ] = true
L[ [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=] ] = true
L["The one-line greeting printed to chat when you log in. Takes effect at your next login."] = true
L["The Party and Raid Aura Designer and Text Designer setups"] = true
L["The preview frames are still showing."] = true
L["The profiler hook is on"] = true
L["The rings, and which side each bar sits on."] = true
L["The same frame changes, driven by a whole filter"] = true
L["The same picture on everyone worth infusing."] = true
L["The setting is shared. Editing it on either frame changes both."] = true
L["The shape each line of frames takes. Rows run left to right, Columns run top to bottom."] = true
L[ [=[The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.

The 'Groups Before Wrap' setting below counts the GROUPS, not the players.]=] ] = true
L[ [=[The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.

The 'Groups Before Wrap' setting below counts the GROUPS, not the players.]=] ] = true
L["The spell's own artwork"] = true
L["The Targeted List is a party-only feature, so it does nothing in raid mode."] = true
L["The Text Designer template, fonts and colours."] = true
L["The Unit Frames and Unit Frames (Small) text templates are rebuilt, so edits to them are lost"] = true
L["Their cooldown"] = true
L["Theme Color:"] = true
L["These categories are Blizzard's and cannot be edited."] = true
L["These defaults apply to all text elements that haven't been individually customized."] = true
L["These effects open with a one-off burst before settling into their loop. Turn this on to skip the burst and go straight to the loop."] = true
L["These frames are anchored to another frame, so dragging opens DandersMover instead."] = true
L["These go back to their defaults:"] = true
L["These indicators trigger no matter who casts the buff."] = true
L["These settings apply when using 'Shadow' outline style. Use larger offsets for more dramatic shadows."] = true
L["These usually differ between the two frames. You can still link them."] = true
L["They show alongside DandersFrames. Hiding them takes a UI reload."] = true
L["Thick"] = true
L["Thick Outline"] = true
L["Thickness"] = true
L["Thickness, colour, glow."] = true
L["Thin"] = true
L["This allows normal clicking on unit frames to select targets while traveling."] = true
L["This aura has no refresh window, so a pandemic highlight would never appear. Use Expiration to warn when it is about to run out."] = true
L["This aura's border always shows. Priority still applies to its other effects."] = true
L["This Battle.net friend could not be matched after an update. Remove this rule and add them again."] = true
L["This built-in filter has been changed from its defaults."] = true
L["This cannot be undone."] = true
L["This category can fill the log very quickly, burying the entries you are looking for."] = true
L["This character uses the profile: %s"] = true
L["This click-casting string was made on retail. Spells and ranks differ on WoW Forever, so it can't be imported here."] = true
L["This click-casting string was made on WoW Forever. Spells differ on retail, so it can't be imported here."] = true
L["This effect changes the whole frame."] = true
L[ [=[This feature adds a border around the entire unit frame when private aura boss debuffs are active.

Important: The border will appear for ALL boss debuffs, not just dispellable ones. Non-dispellable debuffs show a solid border.

The appearance of the border is controlled by Blizzard and cannot be customised — only the size can be adjusted.

Would you like to set up this feature now?]=] ] = true
--[[Translation missing --]]
L[ [=[This feature adds a border around the entire unit frame when private aura boss debuffs are active.

Important: The border will appear for ALL boss debuffs, not just dispellable ones. Non-dispellable debuffs show a solid border.

The appearance of the border is controlled by Blizzard and cannot be customised — only the size can be adjusted.

Would you like to set up this feature now?]=] ] = ""
L["This filter is empty."] = true
L["This filter was exported by a newer version of DandersFrames."] = true
L["This game build does not support refresh-window highlights."] = true
L["This icon only. It can show less than the Triggers tab watches, never more."] = true
L["This includes druid flight form, but not ground mounts."] = true
L["This is a curated list selected by Blizzard. Additional spells cannot be added as these are the only spells Blizzard has allowed. If more are permitted in the future, they will be added to this list."] = true
L["This is a World of Warcraft client limitation, not an addon bug."] = true
L["This layout changes the order. Use the reset button to go back to your global order."] = true
L["This layout moves the frames."] = true
L["This layout: %s"] = true
L["This list can't be built during combat."] = true
L["This only changes who controls names on DandersFrames frames - you can change it later in Nicknames settings."] = true
L["this option"] = true
L["This overlay is rendered by Blizzard and has limited customisation. It is separate from the DandersFrames overlay above."] = true
L["This page designs %s — lists of the buffs you want to see. Change what is in our built-in ones, or build your own. Then pick the ones you want on the %s, the %s, or in %s. %s are Blizzard's — they can't be edited, and you pick those on the %s page."] = true
L["This page has an overridden setting."] = true
L["This page has settings the layout changes."] = true
L["This part has nothing to place, so only its size and style can be linked."] = true
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = true
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = true
L["This setting differs from the global profile value. Click the reset button to revert."] = true
L["This setting is being overridden by the active auto layout profile. To change it, edit the profile in the Auto Layouts tab."] = true
L["This spell has %d spell IDs. Click to choose which ones to track."] = true
L["This step automatically shows a review of all the user's answers. It's always the last step."] = true
L["This warning will not appear again after confirming."] = true
L["This will capture %s everywhere — even away from the frames — and replace its current action:"] = true
L["This will clear all of your custom blacklist toggles."] = true
L["Thorns (Druid)"] = true
L["Thorns on Tanks Only"] = true
L["Threat"] = true
L["Threat %"] = true
L["Threat & Range"] = true
L["Threat Colors"] = true
L["Threat on Current Target"] = true
L["Threshold Mode"] = true
L["Threshold Unit"] = true
L["Tier Set Auras"] = true
L["Tile"] = true
L["Tile Size"] = true
L["Time Remaining"] = true
L["Timer"] = true
L["Timer Color"] = true
L["Timer Offset X"] = true
L["Timer Offset Y"] = true
L["Timer Text"] = true
L["Timing"] = true
L["Tint"] = true
L["Tint Color"] = true
L["Tint Entire Bar"] = true
L["Tint Opacity"] = true
L["Tip"] = true
L["Tip: Check 'Create New Profile' to import without affecting your current settings."] = true
L["Tip: for the crispest result at this resolution, set your UI Scale to %.4f — type /console UIScale %.4f to apply it (it may be below the in-game slider's minimum)."] = true
L["To blacklist specific auras, see the Aura Blacklist tab."] = true
L["To change this, edit the layout in Auto Layouts."] = true
L[ [=[to customise
this profile's settings]=] ] = true
L[ [=[to customise
this profile's settings]=] ] = true
L["To fix the ElvUI compatibility issue:"] = true
L["To keep a copy, export it first: %s > %s."] = true
L["To reposition: Unlock frames (/df unlock) and drag the mover."] = true
L["Toggle Solo Mode"] = true
L["Toggle Test Mode"] = true
L["toggle the test mode panel"] = true
L["toggle the unit frames test mode panel"] = true
L["Too many combinations (%d). Simplify the conditions."] = true
L["Too many to show here."] = true
L["Tooltips"] = true
L["Top"] = true
L["Top Center"] = true
L["Top Edge"] = true
L["Top Left"] = true
L["Top Right"] = true
L["Top to Bottom"] = true
L["TOT"] = true
L["ToT"] = true
L["Total:"] = true
L["Tracing is in the debug console - enable the COLORPICKER category."] = true
L["Track Highest Duration"] = true
L["Track Lowest Duration"] = true
L["Tracked IDs"] = true
L["Tracking %d auras."] = true
L["Tracking every buff."] = true
L["Trigger"] = true
L["Trigger Mode"] = true
L["TRIGGERED BY"] = true
L["Triggers"] = true
L["Trims the matched size on every side. Use it to clear an Aura Designer border indicator, which the frame's own border inset does not know about. Negative values push the bar back out past the health bar's edge."] = true
L["Trinkets"] = true
L["Trinkets & Items"] = true
L["Truncate Mode"] = true
L["Truncation"] = true
L["Tube"] = true
L["Turn it on only while reproducing the bug it relates to."] = true
L["Turn modules on or off on the %s."] = true
L["Turn Off"] = true
L["Turn off %s to change this"] = true
L["Turn off to keep this frame fully visible when the unit is out of range."] = true
L["Turn off what you don't use. A module that is off is not set up, and its icon leaves the rail."] = true
L["Turn on %s to change this"] = true
L["Turn on Others Only for an effect to ignore your own casts."] = true
L["Turn on Show Border to use this"] = true
L["Turning a module on or off takes effect after a reload. Its settings are kept either way."] = true
L["Turning it on or off stays separate on each frame."] = true
L[ [=[Turning Unit Frames on or off requires a UI reload to take effect.

Reload now?]=] ] = true
L["Turns every category on except the noisy ones, which log many lines per frame during layout and sorting."] = true
L["Two click-casting addons on the same frames fight over every click."] = true
L["Type"] = true
L["Type /dfarena again to disable"] = true
L["Type:"] = true
L["UI Scale:"] = true
L["Unbind"] = true
L["Uncategorised Buffs"] = true
L["Unchecked categories are not logged at all. Disable noisy categories before reproducing a bug to keep the buffer focused."] = true
L["under %d%%"] = true
L["Under %dm"] = true
L["Under %ds"] = true
L["under %ds"] = true
L["Undid: %s"] = true
L["Undo"] = true
L["Uninterruptible Color"] = true
L["Unit Colors"] = true
L["Unit Frame"] = true
L["Unit Frame Sorting"] = true
L["Unit Frames"] = true
L["Unit Frames handles the Blizzard player frame."] = true
L["Unit Frames is not loaded."] = true
L["Unit Icons"] = true
L["Unit Selection"] = true
L["Unit State"] = true
L["Units"] = true
L["Units + %"] = true
L["Units at or above this health percent are faded."] = true
L["Units Per Column"] = true
L["Units Per Row"] = true
L["Unknown"] = true
L["Unknown error"] = true
L["unknown error"] = true
L["unknown ID"] = true
L["Unknown Item"] = true
L["Unknown Spell"] = true
L["Unlink"] = true
L[ [=[Unlink %s and %s?

Both keep their settings as they are now. They just stop changing together.]=] ] = true
L["Unlock"] = true
L["Unlock Frames"] = true
L["Unlock this layout's frames to drag them. Changes save to this layout."] = true
L["Unlock to Move"] = true
L["Unnamed"] = true
L["Unsupported Game Version"] = true
L["Untick a class to stop watching its cooldowns."] = true
L["Untick Always to choose conditions. Any ticked condition shows the frame."] = true
L["Up"] = true
L["Update available"] = true
L["Updated %d macro(s)."] = true
L["Updates"] = true
L["Updates instantly, including in combat and Mythic+. Each tracked buff that is missing shows its own icon."] = true
L["Usage: /df clearoverride <key|prefix|all>  (see /df debug overrides for keys)"] = true
L["Usage: /df clearoverride <key|prefix|all>  (see /df overrides for keys)"] = true
L["Use "] = true
L["Use"] = true
L["USE"] = true
L["Use %s"] = true
L["Use %s nicknames"] = true
L["Use /df debug overrides for the full list — active layout, or Edit one to inspect it."] = true
L["Use /df overrides for full details in chat"] = true
L["Use /df overrides for the full list — active layout, or Edit one to inspect it."] = true
L["Use Class Color"] = true
L["Use Current (%s)"] = true
L["Use Current Value"] = true
L["Use Custom Colors"] = true
L["Use Custom Pip Color"] = true
L["Use DandersFrames"] = true
L["Use DF Color Picker"] = true
L["Use DF Color Picker for All Addons"] = true
L["Use Existing"] = true
L["Use FrameSort Addon"] = true
L["Use Group-Based Layout"] = true
L["Use In-Combat Fade In Instances"] = true
L["Use recommended defaults"] = true
L["Use Role Color"] = true
L["Use Seconds Instead of Percent"] = true
L["Use the + button above to add your first element."] = true
L["Use the reset button to go back to your global value."] = true
L["Used by: %s"] = true
L["Uses a single border per frame. Highest priority wins."] = true
L["Uses cast tracking to identify spells WoW marks as secret. Only tracks your own casts."] = true
L["Uses party frame settings/position"] = true
L["Using highest duration trigger"] = true
L["Using lowest duration trigger"] = true
L["Using spec default"] = true
L["Utility"] = true
L["v%s loaded. %s/df%s for settings, %s/df help%s for commands."] = true
L["v%s loaded. Type %s/df%s for settings, %s/df resetgui%s if window is offscreen."] = true
L["Valid range"] = true
L["Value:"] = true
L["Vehicle"] = true
L["Vehicle Icon"] = true
L["Vertical"] = true
L["Vertical Spacing"] = true
L["View Imported Macro"] = true
L["Visibility"] = true
L["Volume"] = true
L["Waiting for this player to accept the resurrection."] = true
L["Warlock"] = true
L["Warn About Untrackable Duplicates"] = true
L["Warning"] = true
L["Warning Ping"] = true
L["Warning Sign"] = true
L["WARNING: This will permanently overwrite settings in your '"] = true
L["Warnings + Errors"] = true
L["Warrior"] = true
L["Watches whichever raid buff your own class provides, and follows you when you change character. Turn it off to pick the buffs to watch by hand below."] = true
L["Weight"] = true
L[ [=[What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.

Default: all groups stay centred together, so they shift sideways as the raid fills up.

Fixed: the first groups stay put, and extra groups appear to one side of them.]=] ] = true
L[ [=[What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.

Default: all groups stay centred together, so they shift sideways as the raid fills up.

Fixed: the first groups stay put, and extra groups appear to one side of them.]=] ] = true
L["What should '%s' do with this setting?"] = true
L["What the tooltip attaches to. Aura tooltips are drawn by the game and can only attach to the icon or follow the cursor."] = true
L["What the tooltip attaches to. Game Default hands it back to Blizzard's own placement; Cursor follows the mouse; Unit Frame pins it to the frame you are hovering."] = true
L["What to Export"] = true
L["What to Import"] = true
L["What's new in %s"] = true
L["When \"%s\" selected:"] = true
L["When a group shows all of a category, groups further down the list leave it out. A group that narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras) does not, so its debuffs can also appear in later groups. Turn off to let every matching group show them."] = true
L["When auto-detect is OFF, select which raid buffs to monitor manually."] = true
L["When disabled: Click spell to open Binding Editor."] = true
L["When enabled, a new profile will be automatically"] = true
L["When enabled, a spark at the end of the health bar shows when incoming heals would overheal."] = true
L["When enabled, all pips use a single custom color instead of the class-specific default."] = true
L["When enabled, all role icons are shown outside of combat. The filters below only apply during combat."] = true
L["When enabled, click-casting a spell on a frame also makes that unit your target. Individual bindings can override this in the binding editor."] = true
L["When enabled, click-casting bindings will be"] = true
L["When enabled, click-casting bindings will be temporarily disabled while you are in a flying state."] = true
L["When enabled, click-casting bindings will be temporarily disabled while you are mounted or in druid flight form."] = true
L["When enabled, Masque skins aura icons and borders. DF border settings will be disabled."] = true
L["When enabled, shows incoming heals even if they would overheal."] = true
L["When enabled, the group you are in will always be displayed first."] = true
L["When enabled: Click spell, press key to bind instantly."] = true
L["When it shows."] = true
L["When My Buffs in the Aura Designer tracks a buff, your casts and other players' casts are limited separately, so up to %d buffs can show at once."] = true
L["when switching to this spec"] = true
L["When the frame shows (combat, group, target)."] = true
L["When this tooltip appears while you are in combat, independently of the out-of-combat setting. Set this to Never and no key will reveal it mid-fight. Press or release a Hold key while already hovering and the tooltip follows immediately."] = true
L["When this tooltip appears while you are out of combat. Always shows it on hover; a Hold option requires that key; Never suppresses it."] = true
L["When using any spell binding on a dead target,"] = true
L["When you enter matching content, the layout's overrides are applied on top of your global settings. If no layout matches, global settings are used as-is."] = true
L["Where incoming heals sit on the bar."] = true
L["Where it sits, offsets."] = true
L["Where its text and markers sit, left and right offsets."] = true
L["Where the bar sits on the frame. Along a side (Placement), only the Anchor's part along that side counts, and only for a bar shorter than the side: left, centre or right on a top or bottom side; top, middle or bottom on a left or right side."] = true
L["Where the border colour comes from. Static uses the colour below; Class and Role read it from the unit, so the border tells you who you are looking at without reading the name."] = true
L["Where the coloured wash sits on the frame. Full covers the whole bar; the edge options leave the middle clear so you can still read health and text underneath."] = true
L["Where the dispel display sits against the other frame elements. Raise it to draw over absorbs and heal prediction, lower it to sit beneath them. Show On Current Health Only ignores this and always stays below them."] = true
L["Where the shield sits on the bar."] = true
L["Where the tooltip opens."] = true
L["Where things sit on the frame: which side, which corner, offsets, and which way icons grow."] = true
L["Where this applies"] = true
L["WHERE?"] = true
L["whether click-casting is on, and the settings every click-casting profile shares"] = true
L["whether Party and Raid are on, settings on the Global page, and designer presets saved under other names"] = true
L["whether Unit Frames is on, and text templates under other names"] = true
L["Which audio channel alert sounds play on. Master keeps alerts audible even with Sound Effects or Music muted."] = true
L["Which aura data source would you like to use?"] = true
L["WHICH AURA?"] = true
L["Which buffs show (Player shows yours, Target shows all)."] = true
L["Which corner of the frame area the groups start from, and which way they fill. The area is always sized for all eight groups, so the unused space falls on the opposite side."] = true
L["Which debuffs show (Target shows enemy debuffs)."] = true
L["Which debuffs the Dispellable row means."] = true
L["Which edge it sits on, offsets."] = true
L["Which end of a group its players fill from. A group with fewer than five players leaves its empty space at the opposite end."] = true
L["Which filters a display uses is per mode, so Party and Raid keep separate choices. A custom filter's spells are shared by every profile on the account."] = true
L["Which filters a display uses is per mode, so Party and Raid keep separate choices. What a filter CONTAINS is not per mode: editing its spells changes both."] = true
L["Which icon?"] = true
L["Which incoming heals the bar shows: all sources, only yours, or only from others."] = true
L["WHICH KIND OF GROUP?"] = true
L["Which part of the element the text is pinned to. Offset X and Y then nudge it from there."] = true
L["Which point of the icon the tooltip hangs from. Under Cursor, it picks which side of the cursor the tooltip opens on."] = true
L["Which point of the thing above the tooltip hangs from. Greyed out under Game Default, because Blizzard is placing it."] = true
L["Which side each text sits on. Mirrored text is flipped when drawn; the Text Designer template itself is not changed."] = true
L["Which side of the frame it is on, offsets."] = true
L["Which side of your party or raid frames the whole pet block sits on. Use the offsets below to nudge it from there."] = true
L["While editing, each setting shows its override status:"] = true
L["While in a raid group you can only edit the active layout. Leave the raid group to edit other layouts."] = true
L["White"] = true
L["Whitelist buffs take priority for the expiring indicator."] = true
L["WHITELISTED"] = true
L["Who Cast It"] = true
L["Who is worth casting Power Infusion on, and how that shows on the frame."] = true
L["Whole Alpha Pulse"] = true
L["Width"] = true
L["Width / Length"] = true
L["Width, height, scale and frame fading."] = true
L["Width, height, scale, spacing and border follow your Party or Raid frames — choose which below. Change any of them to override it for these frames; use the reset button beside an overridden setting to revert it. Auras are not affected: they come from the Aura Designer Template below, or from the group you are in when it is left on Inherit."] = true
L["Will auto-create on switch"] = true
L["Will replace existing Mythic layout"] = true
L["Wipe"] = true
L["Wizard"] = true
L["Wizard '%s' saved!"] = true
L["Wizard Builder"] = true
L["Wizard Details"] = true
L["Wizard Name:"] = true
L["Works when hovering frames. Action bars work when not hovering."] = true
L["World bosses, outdoor raids (1-40)"] = true
L[ [=[Would you like to keep standard buff icons alongside
Aura Designer, or let it fully replace them?]=] ] = true
L[ [=[Would you like to keep standard buff icons alongside
Aura Designer, or let it fully replace them?]=] ] = true
L["Would you like to set up your aura filters?"] = true
L["WoW 12.0.5 removed addon access to Blizzard's party-frame aura data. The Blizzard source is no longer available; DandersFrames has switched to Direct API automatically."] = true
L["Wrap"] = true
L["Wrap Spacing"] = true
L["X Color"] = true
L["X Mark"] = true
L["X Position"] = true
L["X Size"] = true
L["Y Position"] = true
L["Yellow"] = true
L["Yellow=high, Orange=highest, Red=tanking."] = true
L["Yes"] = true
L["Yes, set it up"] = true
L["You already have a filter with that name. Name the imported filter:"] = true
L["You already have a filter with these spells: \"%s\". Import a separate copy anyway?"] = true
L["You are not in a guild."] = true
L["You can enable or disable the spells shown, but not add new ones. Create a custom filter to add your own."] = true
L["You can re-enable this warning by typing: /df debug cc resetconflict"] = true
L["Your bindings were copied to this new profile. You can customize it in the Profiles tab."] = true
L["Your click-casting bindings came from retail. They have been put aside because spells and ranks differ on WoW Forever, and come back if you use them on retail again."] = true
L["Your click-casting bindings came from WoW Forever. They have been put aside because spells differ on retail, and come back if you use them on WoW Forever again."] = true
L["Your modules"] = true
L["Your nickname (broadcast)"] = true
L["YOUR PROFILES"] = true
L["Your UI Scale is already pixel-perfect for this resolution."] = true
L["You're using %s. Running both may show two sets of frames, so turn one off."] = true
L["Z to A"] = true
L["Zoom Icon"] = true


-- ☠ EMPTY EXPORTS RENDER AS BLANK TEXT. CurseForge auto-discovers new phrases from
-- the uploaded package, and for phrases it picked up that way (as opposed to ones
-- pushed through an enUS import with a real string value) it stores an EMPTY English
-- source text. The packager then writes them out verbatim as L["Key"] = "" -- 790 of
-- them in v5.2.0 -- and since enUS is the baseline every client loads, every settings
-- label among them vanished for everyone (field report, 2026-08-17: "some texts in
-- menus are missing"). AceLocale's key-fallback only fires for keys that are ABSENT,
-- so an empty string sails straight through to SetText.
-- Sweep the app table right here, before any other file reads L at file scope: an
-- empty value is never a legitimate translation, so it reverts to the key. The
-- portal-side fix (an enUS import so the English text is really stored) is separate;
-- this makes the addon immune to the export regardless.
do
    local app = LibStub("AceLocale-3.0"):GetLocale("DandersFrames", true)
    if app then
        for k, v in pairs(app) do
            if v == "" then rawset(app, k, k) end
        end
    end
end

-- Development fallback: these strings are used when running
-- from source (not a packaged build). Keep in sync with usage.
