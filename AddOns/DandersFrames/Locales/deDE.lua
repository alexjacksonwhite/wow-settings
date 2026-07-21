-- Populate DF_AllLocales["deDE"] so Core.lua's ADDON_LOADED handler
-- can apply this locale's translations as an overlay if the user's
-- languageOverride selects it. No AceLocale interaction here — the
-- overlay step happens once the SavedVariable is actually populated,
-- which is only guaranteed at ADDON_LOADED time (not file-scope).
DF_AllLocales = DF_AllLocales or {}
DF_AllLocales.deDE = {}
local L = DF_AllLocales.deDE
L["    Show Frame Glow"] = "Zeige leuchtende Rahmen"
L["    Show ZZZ Icon"] = "Zeige ZZZ Symbol"
L["— click to edit"] = "— zum bearbeiten Klicken"
L[" indicator"] = "Indikator"
L[" indicators"] = "Indikatoren"
L["⚠ Note: Click-through icons will not show tooltips."] = "⚠ Hinweis: Bei durchklickbaren Symbolen werden keine Tooltips angezeigt."
L["\"%s\" will be overwritten."] = "\"%s\" wird überschrieben."
L["%d - %d players"] = [=[%d - %d Spieler
Basis Namensabstand]=]
L["%d binds"] = [=[%d bindet
Namen Abstand: Basis-Namen Abstand]=]
L["%d blacklisted"] = [=[Phrasenschlüssel: %d auf der Blacklist
Namensraum: Basis-Namensraum
%d auf der Blacklist]=]
--[[Translation missing --]]
--[[ L["%d overridden"] = "%d overridden"--]] 
L["%d override"] = "%d überschreiben"
L["%d overrides"] = "%d überschreiben"
L["%d players"] = "%d Spieler"
--[[Translation missing --]]
--[[ L["%d received"] = "%d received"--]] 
--[[Translation missing --]]
--[[ L["%d rules"] = "%d rules"--]] 
L["%d-%d players"] = "%d-%d Spieler"
--[[Translation missing --]]
--[[ L["%s - Position"] = "%s - Position"--]] 
L["%s (Copy)"] = "%s (Kopieren)"
L["%s (currently %s)"] = "%s (aktuelle %s)"
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = "%s erkannt. Welches Addon für \"Klick-Zaubern\" möchtest du verwenden?"
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = "%s erkannt. Welches Addon für \"Klick-Zaubern\" möchtest du verwenden?"
L["%s settings reset to defaults."] = "%s Einstellungen auf Standardwerte zurückgesetzt"
--[[Translation missing --]]
--[[ L["%sGlobal: 80%s %s— Setting matches global, no override stored%s"] = "%sGlobal: 80%s %s— Setting matches global, no override stored%s"--]] 
--[[Translation missing --]]
--[[ L["%sModified%s %s— Setting differs from global. Click%s %sreset%s %sto revert.%s"] = "%sModified%s %s— Setting differs from global. Click%s %sreset%s %sto revert.%s"--]] 
L["(none)"] = "(none)"
L["(offline)"] = "(offline)"
L["(skipped)"] = "(übersprungen)"
L["[Linked]"] = "[verknüpft]"
L["[Override]"] = "[Override]"
L["[Unassigned]"] = "[Nicht zugewiesen]"
L["+ Add"] = "+ hinzufügen"
L["+ Add aura"] = "+ Aura hinzufügen"
L["+ Add Indicator"] = "+ Indikator hinzufügen"
L["+ Add Layout"] = "+ Layout hinzufügen"
L["+ Add Option"] = "+ Option hinzufügen"
L["+ Add Step"] = "+ Schritt hinzufügen"
L["+ Add Trigger"] = "+ Auslöser hinzufügen"
L["+ Create Group"] = "+ Gruppe erstellen"
L["+ New"] = "+ Neu"
L["+ New Wizard"] = "+ Neuen Zauber"
L[ [=[• Having trouble seeing certain buffs or debuffs?
• This wizard helps you pick the right aura settings]=] ] = "• Du hast Probleme bestimmte Buffs oder Debuffs zu sehen? • Dieser Assistent hilft dir die richtige Aura Einstellung auszuwählen."
L[ [=[• Having trouble seeing certain buffs or debuffs?
• This wizard helps you pick the right aura settings]=] ] = [=[• Du hast Probleme bestimmte Buffs oder Debuffs zu sehen? 
• Dieser Assistent hilft dir die richtige Aura Einstellung auszuwählen.]=]
--[[Translation missing --]]
--[[ L[ [=[• Name Text
• Health Text
• Status Text (Dead/Offline)
• Buff Stack & Duration
• Debuff Stack & Duration
• Pet Frame Text
• Targeted Spell Duration
• Defensive Icon Duration
• Status Icon Text (Res, Summon, etc.)
• Group Labels (Raid)]=] ] = [=[• Name Text
• Health Text
• Status Text (Dead/Offline)
• Buff Stack & Duration
• Debuff Stack & Duration
• Pet Frame Text
• Targeted Spell Duration
• Defensive Icon Duration
• Status Icon Text (Res, Summon, etc.)
• Group Labels (Raid)]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[• Name Text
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
• Pinned Frames]=] ] = [=[• Name Text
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
• Pinned Frames]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[• Name Text
• Health Text
• Status Text (Dead/Offline)
• Buff Stack & Duration
• Debuff Stack & Duration
• Pet Frame Text
• Targeted Spell Duration
• Defensive Icon Duration
• Status Icon Text (Res, Summon, etc.)
• Group Labels (Raid)]=] ] = ""--]] 
--[[Translation missing --]]
--[[ L[ [=[• Recommended defaults work well for most players
• Manual lets you fine-tune every filter option]=] ] = [=[• Recommended defaults work well for most players
• Manual lets you fine-tune every filter option]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[• Recommended defaults work well for most players
• Manual lets you fine-tune every filter option]=] ] = ""--]] 
--[[Translation missing --]]
--[[ L["0=Auto, Higher=On top of more elements"] = "0=Auto, Higher=On top of more elements"--]] 
L["1"] = "1"
L["1 = High"] = "1 = Hoch"
--[[Translation missing --]]
--[[ L["1 received"] = "1 received"--]] 
--[[Translation missing --]]
--[[ L["1 rule"] = "1 rule"--]] 
L["1. Open ElvUI config with %s/ec%s"] = "1. Öffne die ElvUI-Config mit %s/ec%s"
L["10 = Low"] = "10 = Niedrig"
L["2. Go to %sUnitFrames%s (left sidebar)"] = "2. Gehe zu %sUnitFrames%s (Linke Seitenleiste)"
L["20 players (fixed)"] = "20 Spieler (fixed)"
L["3. Click %sGeneral%s at the top"] = " Klicke %sGeneral%s oben"
--[[Translation missing --]]
--[[ L["4. Scroll down to %sDisabled Blizzard Frames%s"] = "4. Scroll down to %sDisabled Blizzard Frames%s"--]] 
--[[Translation missing --]]
--[[ L["5. Under %sGroup Units%s, uncheck %sParty%s and %sRaid%s"] = "5. Under %sGroup Units%s, uncheck %sParty%s and %sRaid%s"--]] 
--[[Translation missing --]]
--[[ L["6. Click the reload button when prompted"] = "6. Click the reload button when prompted"--]] 
--[[Translation missing --]]
--[[ L[ [=[A few things to know:

- Party only — raid frames aren't supported.

- If two members share the same class, role, race and sex, they can't be told apart and won't show an icon (you'll be warned by name).

- This relies on Blizzard behaviour that isn't officially supported. Blizzard could change it at any time — if they do, the feature simply stops working and there's no fix. There's no guarantee it stays.]=] ] = [=[A few things to know:

- Party only — raid frames aren't supported.

- If two members share the same class, role, race and sex, they can't be told apart and won't show an icon (you'll be warned by name).

- This relies on Blizzard behaviour that isn't officially supported. Blizzard could change it at any time — if they do, the feature simply stops working and there's no fix. There's no guarantee it stays.]=]--]] 
--[[Translation missing --]]
--[[ L["A layout with this name already exists in %s"] = "A layout with this name already exists in %s"--]] 
--[[Translation missing --]]
--[[ L["A newer version is available (%s). Get it on CurseForge."] = "A newer version is available (%s). Get it on CurseForge."--]] 
--[[Translation missing --]]
--[[ L["a placed indicator to remove it from the frame"] = "a placed indicator to remove it from the frame"--]] 
--[[Translation missing --]]
--[[ L["a placed indicator to reposition it on the frame"] = "a placed indicator to reposition it on the frame"--]] 
L["A profile with this name already exists"] = "Ein Profil mit diesem Namen existiert bereits"
L["A to Z"] = "A bis Z"
--[[Translation missing --]]
--[[ L[ [=[A WoW API change prevents addons from detecting which party or raid member an enemy is targeting. Group-frame Targeted Spells can no longer function and has been disabled.

The Personal Targeted Spells display still works and will warn you about casts targeting you.]=] ] = [=[A WoW API change prevents addons from detecting which party or raid member an enemy is targeting. Group-frame Targeted Spells can no longer function and has been disabled.

The Personal Targeted Spells display still works and will warn you about casts targeting you.]=]--]] 
--[[Translation missing --]]
--[[ L["Abbreviate"] = "Abbreviate"--]] 
L["Abbreviate (K/M)"] = "Abkürzen (K/M)"
L["Above Health Bar"] = "Über Lebensbalken"
L["Above Owner"] = "Über den Eigentümer"
L["Above Party"] = "Über die Gruppe"
L["Above Raid"] = "Über den Raid"
--[[Translation missing --]]
--[[ L["Absorb Amount"] = "Absorb Amount"--]] 
L["Absorb Shield"] = "Absorb Shield"
L["Absorbs"] = "Absorbs"
--[[Translation missing --]]
--[[ L["Accept from"] = "Accept from"--]] 
L["Actions"] = "Actions"
--[[Translation missing --]]
--[[ L["active"] = "active"--]] 
L["Active"] = "Aktiv"
L["Active Bindings"] = "Aktiv Bindings"
L["Active Bindings (%d)"] = "Aktiv Bindings (%d)"
L["ACTIVE INDICATORS"] = "Aktive Indikatoren"
L["Active:"] = "Aktiv:"
L["Actually, disable it"] = "Deaktiviere, es einfach!"
L["Add"] = "Hinzufügen"
L["Add #showtooltip"] = "#showtooltip Hinzufügen"
L["Add /stopcasting"] = "/stopcasting Hinzufügen"
--[[Translation missing --]]
--[[ L["Add a nickname"] = "Add a nickname"--]] 
--[[Translation missing --]]
--[[ L["Add from"] = "Add from"--]] 
--[[Translation missing --]]
--[[ L["Add from:"] = "Add from:"--]] 
--[[Translation missing --]]
--[[ L["Add Group"] = "Add Group"--]] 
--[[Translation missing --]]
--[[ L["Add Item"] = "Add Item"--]] 
L["Add Layout"] = "Layout hinzufügen"
L["Add New Binding"] = "Tastenbelegung hinzufügen"
L["Add Offline Player"] = "Offline-Player hinzufügen"
L[ [=[Add players from the roster
or use quick add buttons]=] ] = "Füge Spieler aus dem  Raid/Gruppe hinzu oder nutze die Schnellauswahl-Schaltflächen"
L[ [=[Add players from the roster
or use quick add buttons]=] ] = "Füge Spieler aus dem Raid/Gruppe hinzu oder nutze die Schnellauswahl-Schaltflächen"
--[[Translation missing --]]
--[[ L["Add Text Element"] = "Add Text Element"--]] 
--[[Translation missing --]]
--[[ L["Added"] = "Added"--]] 
--[[Translation missing --]]
--[[ L["Additive (ADD)"] = "Additive (ADD)"--]] 
--[[Translation missing --]]
--[[ L["Addon Language"] = "Addon Language"--]] 
--[[Translation missing --]]
--[[ L["Addon nicknames conflict"] = "Addon nicknames conflict"--]] 
L["Advanced"] = "Fortgeschritten"
L["Affected Elements"] = "Beeinflusste Elemente"
L["AFK"] = "AFK"
L["AFK Icon"] = "AFK Symbol"
--[[Translation missing --]]
--[[ L["Aggro"] = "Aggro"--]] 
--[[Translation missing --]]
--[[ L["AGGRO"] = "AGGRO"--]] 
--[[Translation missing --]]
--[[ L["Aggro Flag"] = "Aggro Flag"--]] 
L["Aggro Highlight"] = "Aggro Highlight"
L["Aggro Settings"] = "Aggro Einstellungen"
L["Alert if anyone is missing the buff"] = "Informiere, wenn dieser Buff jemanden fehlt"
L["Alert only if nobody has the buff"] = "Informiere nur, wenn keiner den Buff hat. "
L["Alert When Expiring"] = "Informieren wenn es abläuft"
--[[Translation missing --]]
--[[ L["Alignment"] = "Alignment"--]] 
L["All"] = "Alle"
L["ALL (AND)"] = "Alle (Und)"
L["All Buffs"] = "Alle Buffs"
L["All Debuffs"] = "Alle Debuffs"
--[[Translation missing --]]
--[[ L["All Dispellable"] = "All Dispellable"--]] 
--[[Translation missing --]]
--[[ L["All Incoming"] = "All Incoming"--]] 
--[[Translation missing --]]
--[[ L["All nicknames"] = "All nicknames"--]] 
--[[Translation missing --]]
--[[ L["All players in a unified grid. Sorting applies raid-wide."] = "All players in a unified grid. Sorting applies raid-wide."--]] 
--[[Translation missing --]]
--[[ L["ALL triggers must be active"] = "ALL triggers must be active"--]] 
L["Alpha"] = "Deckkraft"
L["Alphabetical"] = "Alphabetisch"
L["Alphabetical (within class/role)"] = "Alphabetisch (innerhalb Klasse/Rolle)"
--[[Translation missing --]]
--[[ L["Also make this unit your target when you click-cast on it. Overrides the global 'Target unit when click-casting' setting."] = "Also make this unit your target when you click-cast on it. Overrides the global 'Target unit when click-casting' setting."--]] 
L["Always"] = "Immer"
L["Always First"] = "Immer als erstes"
L["Always Green"] = "Immer grün"
L["Always Last"] = "Immer als letztes"
--[[Translation missing --]]
--[[ L["Ambience"] = "Ambience"--]] 
--[[Translation missing --]]
--[[ L["an indicator on the frame to expand its settings"] = "an indicator on the frame to expand its settings"--]] 
L["Anchor"] = "Anker"
L["Anchor Point"] = "Ankerpunkt"
L["Anchor Position"] = "Anker Position"
--[[Translation missing --]]
--[[ L["Anchor To"] = "Anchor To"--]] 
--[[Translation missing --]]
--[[ L["and"] = "and"--]] 
--[[Translation missing --]]
--[[ L["Angle  <name>"] = "Angle  <name>"--]] 
--[[Translation missing --]]
--[[ L["Animate Health"] = "Animate Health"--]] 
--[[Translation missing --]]
--[[ L["Animate Targeted List"] = "Animate Targeted List"--]] 
L["Animated Border"] = "Animierter Rahmen"
--[[Translation missing --]]
--[[ L["Animation Colour"] = "Animation Colour"--]] 
--[[Translation missing --]]
--[[ L["Animation Frequency"] = "Animation Frequency"--]] 
--[[Translation missing --]]
--[[ L["Animation Inset"] = "Animation Inset"--]] 
--[[Translation missing --]]
--[[ L["Animation Length"] = "Animation Length"--]] 
--[[Translation missing --]]
--[[ L["Animation Offset X"] = "Animation Offset X"--]] 
--[[Translation missing --]]
--[[ L["Animation Offset Y"] = "Animation Offset Y"--]] 
--[[Translation missing --]]
--[[ L["Animation Particles"] = "Animation Particles"--]] 
--[[Translation missing --]]
--[[ L["Animation Scale"] = "Animation Scale"--]] 
--[[Translation missing --]]
--[[ L["Animation Thickness"] = "Animation Thickness"--]] 
--[[Translation missing --]]
--[[ L["Animations run per-border and may impact FPS in larger raids. Use sparingly on high-priority alerts."] = "Animations run per-border and may impact FPS in larger raids. Use sparingly on high-priority alerts."--]] 
L["ANY (OR)"] = "Alle (oder)"
--[[Translation missing --]]
--[[ L["Any debuff that can be dispelled, regardless of whether you can dispel it."] = "Any debuff that can be dispelled, regardless of whether you can dispel it."--]] 
L["Any Target"] = "Alle Target"
--[[Translation missing --]]
--[[ L["ANY trigger activates the effect"] = "ANY trigger activates the effect"--]] 
L["Appearance"] = "Erscheinung"
L["Apply"] = "Akzeptieren"
--[[Translation missing --]]
--[[ L["Apply to"] = "Apply to"--]] 
L["Apply to All"] = "Für alles akzeptieren"
L["Apply to Frames:"] = "Auf Rahmen anwenden:"
L["Arcane Intellect (Mage)"] = "Arkane Intelligenz (Magier)"
--[[Translation missing --]]
--[[ L["are independent of Aura Filters."] = "are independent of Aura Filters."--]] 
--[[Translation missing --]]
--[[ L["are secret-tracked"] = "are secret-tracked"--]] 
L["Are you sure?"] = "Bist du dir sicher?"
L["Arena"] = "Arena"
L["Arena header will show using raid1-5 unit IDs"] = "In der Arena-Kopfzeile werden die Unit-IDs von RAID 1–5 angezeigt!"
L["Arena mode %sDISABLED%s"] = "Arena Modus %s deaktiviert %s"
L["Arena mode %sENABLED%s for testing"] = "Arena Modus %s aktiviert%s fürs testen"
--[[Translation missing --]]
--[[ L["Arrange Groups In"] = "Arrange Groups In"--]] 
L["Arrange In"] = "Anordnen in"
L["Arrange Players In"] = "Spieler anordnen in"
--[[Translation missing --]]
--[[ L["Asterisk  name*"] = "Asterisk  name*"--]] 
--[[Translation missing --]]
--[[ L["Attach the handle to the container, the first visible unit, or the last visible unit."] = "Attach the handle to the container, the first visible unit, or the last visible unit."--]] 
--[[Translation missing --]]
--[[ L["Attach To"] = "Attach To"--]] 
--[[Translation missing --]]
--[[ L["Attached + Overflow"] = "Attached + Overflow"--]] 
--[[Translation missing --]]
--[[ L["Attached to Health"] = "Attached to Health"--]] 
--[[Translation missing --]]
--[[ L["Attached to Owner"] = "Attached to Owner"--]] 
L["Aura Blacklist"] = "Aura-Blacklist"
--[[Translation missing --]]
--[[ L["Aura Blacklist reset to defaults."] = "Aura Blacklist reset to defaults."--]] 
--[[Translation missing --]]
--[[ L["Aura Data Source"] = "Aura Data Source"--]] 
L["Aura Designer"] = "Aura Designer"
L["Aura Designer Alpha"] = "Deckkraft für Aura Designer"
L["Aura Designer is active alongside Buffs."] = "Aura Designer ist zusätzlich zu Buffs aktiv."
L["Aura Designer is disabled"] = "Aura Designer ist deaktiviert"
--[[Translation missing --]]
--[[ L["Aura Designer Preset"] = "Aura Designer Preset"--]] 
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = [=[Aura Designer unterstützt Heiler-Spezialisierungen und Verstärkungs-Rufer.
 
Du kannst über das Dropdown-Menü oben manuell eine Spezialisierung auswählen, um Indikatoren im Voraus zu konfigurieren.]=]
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = [=[Aura Designer unterstützt Heiler-Spezialisierungen und Verstärkungs-Rufer.
 
Du kannst über das Dropdown-Menü oben manuell eine Spezialisierung auswählen, um Indikatoren im Voraus zu konfigurieren.]=]
--[[Translation missing --]]
--[[ L["Aura Filter Setup"] = "Aura Filter Setup"--]] 
L["Aura Filters"] = "Aura Filters"
--[[Translation missing --]]
--[[ L["Aura Filters only affect the"] = "Aura Filters only affect the"--]] 
L["Auras"] = "Auras"
L["Auras Alpha"] = "Deckkraft für Auren"
--[[Translation missing --]]
--[[ L["Auras displayed in the"] = "Auras displayed in the"--]] 
L["Auto (%s)"] = "Auto (%s)"
L["Auto (detect class)"] = "Auto (Klasse erkennen)"
L["Auto (detect spec)"] = "Auto (Spezialisierung erkennen)"
L["Auto (detect)"] = "Auto (erkennen)"
L["Auto (Spec Default)"] = "Auto (Spezialisierungs-Standard)"
--[[Translation missing --]]
--[[ L["Auto (use client language)"] = "Auto (use client language)"--]] 
L["Auto Layouts"] = " Auto Layouts"
--[[Translation missing --]]
--[[ L["Auto layouts can only change whether pinned frames are shown (Enable). All other pinned frame settings are shared across layouts."] = "Auto layouts can only change whether pinned frames are shown (Enable). All other pinned frame settings are shared across layouts."--]] 
--[[Translation missing --]]
--[[ L["Auto Layouts is a Raid-only feature. Switch to Raid mode to configure automatic layout switching based on content type and group size."] = "Auto Layouts is a Raid-only feature. Switch to Raid mode to configure automatic layout switching based on content type and group size."--]] 
--[[Translation missing --]]
--[[ L["Auto Layouts module not loaded."] = "Auto Layouts module not loaded."--]] 
L["Auto-add DPS"] = "DPS automatisch hinzufügen"
L["Auto-add Healers"] = "Heiler automatisch hinzufügen"
L["Auto-add Tanks"] = "Tanks automatisch hinzufügen"
L["Auto-create disabled"] = "Automatisches Erstellen deaktiviert"
L["Auto-Create Profiles"] = "Profile automatisch erstellen"
--[[Translation missing --]]
--[[ L["Auto-create profiles for loadouts"] = "Auto-create profiles for loadouts"--]] 
L["Auto-detect (your class's buff)"] = "Automatisch erkennen (Buff deiner Klasse)"
--[[Translation missing --]]
--[[ L["Auto-Fit Border to Frame Size"] = "Auto-Fit Border to Frame Size"--]] 
--[[Translation missing --]]
--[[ L["Automatically add players by role when they join your group."] = "Automatically add players by role when they join your group."--]] 
L["Automatically detects player-dispellable debuffs via the RAID_PLAYER_DISPELLABLE filter. Configure the overlay on the Dispel Overlay page."] = "Erkennt automatisch spielerbannbare Debuffs über den RAID_PLAYER_DISPELLABLE-Filter. Konfiguriere die Überlagerung auf der Bann-Überlagerung-Seite."
--[[Translation missing --]]
--[[ L["Auto-Populate"] = "Auto-Populate"--]] 
--[[Translation missing --]]
--[[ L["Auto-profile \"%s\" activated (%s, %d players)"] = "Auto-profile \"%s\" activated (%s, %d players)"--]] 
--[[Translation missing --]]
--[[ L["Auto-profile deactivated (profile deleted)"] = "Auto-profile deactivated (profile deleted)"--]] 
--[[Translation missing --]]
--[[ L["Auto-profile deactivated, using global settings"] = "Auto-profile deactivated, using global settings"--]] 
--[[Translation missing --]]
--[[ L["Auto-share on group join"] = "Auto-share on group join"--]] 
L["Auto-Switch by Spec"] = "Automatischer Wechsel (Spezialisierung)"
L["Auto-switched to profile: %s"] = "Automatisch gewechselt zu Profil: %s"
L["Auto-switching disabled"] = "Automatischer Wechsel deaktiviert"
L["Available Profiles"] = "Verfügbare Profile"
L["A-Z"] = "A-Z"
--[[Translation missing --]]
--[[ L["B.net"] = "B.net"--]] 
L["Back"] = "Zurück"
--[[Translation missing --]]
--[[ L["Back to List"] = "Back to List"--]] 
L["Background"] = "Hintergrund"
L["Background Alpha"] = "Deckkraft für Hintergrund"
L["Background Color"] = "Hintergrundfarbe"
--[[Translation missing --]]
--[[ L["Background Fill"] = "Background Fill"--]] 
--[[Translation missing --]]
--[[ L["Background Mode"] = "Background Mode"--]] 
L["Background Only"] = "Nur Hintergrund"
--[[Translation missing --]]
--[[ L[ [=[Background Only: Normal solid background
Missing Health Only: Shows colored bar where health is missing
Both: Shows both]=] ] = [=[Background Only: Normal solid background
Missing Health Only: Shows colored bar where health is missing
Both: Shows both]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Background Only: Normal solid background
Missing Health Only: Shows colored bar where health is missing
Both: Shows both]=] ] = ""--]] 
--[[Translation missing --]]
--[[ L["Background Texture"] = "Background Texture"--]] 
L["Bar"] = "Balken"
L["Bar Color"] = "Balkenfarbe"
--[[Translation missing --]]
--[[ L["Bar Height"] = "Bar Height"--]] 
--[[Translation missing --]]
--[[ L["Bar Style"] = "Bar Style"--]] 
L["Bar Texture"] = "Balkentextur"
--[[Translation missing --]]
--[[ L["Bar Width"] = "Bar Width"--]] 
L["Bars"] = "Balken"
--[[Translation missing --]]
--[[ L["Bars & Overlays"] = "Bars & Overlays"--]] 
--[[Translation missing --]]
--[[ L["Based on"] = "Based on"--]] 
L["Battle Shout (Warrior)"] = "Schlachtruf (Krieger)"
L["Battlegrounds"] = "Schlachtfelder"
--[[Translation missing --]]
--[[ L["Before You Enable"] = "Before You Enable"--]] 
--[[Translation missing --]]
--[[ L["Before you turn it on"] = "Before you turn it on"--]] 
--[[Translation missing --]]
--[[ L["Behavior"] = "Behavior"--]] 
L["Below Health Bar"] = "Unter Lebensbalken"
--[[Translation missing --]]
--[[ L["Below Owner"] = "Below Owner"--]] 
--[[Translation missing --]]
--[[ L["Below Party"] = "Below Party"--]] 
--[[Translation missing --]]
--[[ L["Below Raid"] = "Below Raid"--]] 
--[[Translation missing --]]
--[[ L["BG Carrier"] = "BG Carrier"--]] 
--[[Translation missing --]]
--[[ L["BG Carrier Icon"] = "BG Carrier Icon"--]] 
--[[Translation missing --]]
--[[ L["Big Defensives"] = "Big Defensives"--]] 
--[[Translation missing --]]
--[[ L["Bind Action"] = "Bind Action"--]] 
--[[Translation missing --]]
--[[ L["Bind Item"] = "Bind Item"--]] 
--[[Translation missing --]]
--[[ L["Bind Spell"] = "Bind Spell"--]] 
--[[Translation missing --]]
--[[ L["Binding Tooltips"] = "Binding Tooltips"--]] 
L["Binding:"] = "Binding:"
--[[Translation missing --]]
--[[ L["Bindings only cast their assigned spell"] = "Bindings only cast their assigned spell"--]] 
--[[Translation missing --]]
--[[ L["BINDS"] = "BINDS"--]] 
--[[Translation missing --]]
--[[ L["Bleed / Enrage"] = "Bleed / Enrage"--]] 
--[[Translation missing --]]
--[[ L["Blend"] = "Blend"--]] 
--[[Translation missing --]]
--[[ L["Blend %"] = "Blend %"--]] 
--[[Translation missing --]]
--[[ L["Blend Mode"] = "Blend Mode"--]] 
L["Blessing of the Bronze (Evoker)"] = "Segen der Bronzenen (Rufer)"
L["Blizzard"] = "Blizzard"
--[[Translation missing --]]
--[[ L["Blizzard (Default)"] = "Blizzard (Default)"--]] 
L["Blizzard Click-Casting"] = "Blizzard Klickzauber"
L["Blizzard Frame Settings"] = "Bizzard Frame Einstellungen"
L["Blizzard Frames"] = "Blizzard Frames"
--[[Translation missing --]]
--[[ L["Blizzard Mode"] = "Blizzard Mode"--]] 
--[[Translation missing --]]
--[[ L["Blizzard Overlay"] = "Blizzard Overlay"--]] 
L[ [=[Blizzard:
• Mirrors the buffs/debuffs from default Blizzard frames
• Requires Blizzard raid settings to be configured correctly
• Slightly more performance heavy in large groups

Direct API:
• Gives you control over what shows on your frames
• Some filters may miss certain buffs/debuffs
• Others might show unwanted ones
• Can be fine-tuned for best results]=] ] = [=[Blizzard:
• Spiegelt die Buffs und Debuffs der standardmäßigen Blizzard-Rahmen wider.
• Erfordert korrekt konfigurierte Blizzard-Schlachtzugrahmen.
• Kann in großen Gruppen etwas mehr Leistung beanspruchen.

Direkte API:
• Gibt dir die volle Kontrolle darüber, welche Buffs und Debuffs auf deinen Rahmen angezeigt werden.
• Einige Filter erkennen möglicherweise bestimmte Buffs oder Debuffs nicht.
• Andere können unerwünschte Buffs oder Debuffs anzeigen.
• Kann für optimale Ergebnisse fein abgestimmt werden.]=]
L[ [=[Blizzard:
• Mirrors the buffs/debuffs from default Blizzard frames
• Requires Blizzard raid settings to be configured correctly
• Slightly more performance heavy in large groups

Direct API:
• Gives you control over what shows on your frames
• Some filters may miss certain buffs/debuffs
• Others might show unwanted ones
• Can be fine-tuned for best results]=] ] = [=[Blizzard:
• Spiegelt die Buffs und Debuffs der standardmäßigen Blizzard-Rahmen wider.
• Erfordert korrekt konfigurierte Blizzard-Schlachtzugrahmen.
• Kann in großen Gruppen etwas mehr Leistung beanspruchen.

Direkte API:
• Gibt dir die volle Kontrolle darüber, welche Buffs und Debuffs auf deinen Rahmen angezeigt werden.
• Einige Filter erkennen möglicherweise bestimmte Buffs oder Debuffs nicht.
• Andere können unerwünschte Buffs oder Debuffs anzeigen.
• Kann für optimale Ergebnisse fein abgestimmt werden.]=]
L[ [=[Blizzard's built-in click-casting may conflict with
DandersFrames click-casting settings.

We recommend clearing Blizzard's bindings from
frames where you use DandersFrames bindings.]=] ] = [=[Blizzards integriertes Klick-Zaubern kann mit den
DandersFrames-Klick-Zaubern-Einstellungen in Konflikt geraten.
 
Wir empfehlen, Blizzards Bindungen von Rahmen zu entfernen,
auf denen du DandersFrames-Bindungen verwendest.]=]
L[ [=[Blizzard's built-in click-casting may conflict with
DandersFrames click-casting settings.

We recommend clearing Blizzard's bindings from
frames where you use DandersFrames bindings.]=] ] = [=[Blizzards integriertes Klick-Zaubern kann mit den
DandersFrames-Klick-Zaubern-Einstellungen in Konflikt geraten.
 
Wir empfehlen, Blizzards Bindungen von Rahmen zu entfernen,
auf denen du DandersFrames-Bindungen verwendest.]=]
--[[Translation missing --]]
--[[ L["Blizzard's native overlay covers both normal debuffs and boss debuffs (private auras), with limited customisation options."] = "Blizzard's native overlay covers both normal debuffs and boss debuffs (private auras), with limited customisation options."--]] 
--[[Translation missing --]]
--[[ L["Blocked"] = "Blocked"--]] 
--[[Translation missing --]]
--[[ L["Blocked by you"] = "Blocked by you"--]] 
--[[Translation missing --]]
--[[ L["Blocked: contained formatting codes"] = "Blocked: contained formatting codes"--]] 
--[[Translation missing --]]
--[[ L["Blocked: contains a filtered word"] = "Blocked: contains a filtered word"--]] 
--[[Translation missing --]]
--[[ L["Blocked: empty"] = "Blocked: empty"--]] 
--[[Translation missing --]]
--[[ L["Blocked: too long"] = "Blocked: too long"--]] 
L["Border"] = "Rahmen"
--[[Translation missing --]]
--[[ L["Border Alpha"] = "Border Alpha"--]] 
--[[Translation missing --]]
--[[ L["Border Animation"] = "Border Animation"--]] 
--[[Translation missing --]]
--[[ L["Border Blend Mode"] = "Border Blend Mode"--]] 
--[[Translation missing --]]
--[[ L["Border Color"] = "Border Color"--]] 
--[[Translation missing --]]
--[[ L["Border Color Source"] = "Border Color Source"--]] 
--[[Translation missing --]]
--[[ L["Border Gradient"] = "Border Gradient"--]] 
--[[Translation missing --]]
--[[ L["Border Inset"] = "Border Inset"--]] 
--[[Translation missing --]]
--[[ L["Border Mode:"] = "Border Mode:"--]] 
--[[Translation missing --]]
--[[ L["Border Offset X"] = "Border Offset X"--]] 
--[[Translation missing --]]
--[[ L["Border Offset Y"] = "Border Offset Y"--]] 
--[[Translation missing --]]
--[[ L["Border Opacity"] = "Border Opacity"--]] 
--[[Translation missing --]]
--[[ L["Border Scale"] = "Border Scale"--]] 
--[[Translation missing --]]
--[[ L["Border Shadow"] = "Border Shadow"--]] 
--[[Translation missing --]]
--[[ L["Border Size"] = "Border Size"--]] 
--[[Translation missing --]]
--[[ L["Border Style"] = "Border Style"--]] 
--[[Translation missing --]]
--[[ L["Border Texture"] = "Border Texture"--]] 
--[[Translation missing --]]
--[[ L["Border Thickness"] = "Border Thickness"--]] 
L["Boss Debuffs"] = "Boss Debuffs"
L["Boss Debuffs (Private Auras) are special debuffs that Blizzard hides from addons."] = "Boss-Debuffs (private Auren) sind spezielle Debuffs, die Blizzard vor Addons verbirgt."
--[[Translation missing --]]
--[[ L["Boss Debuffs only trigger"] = "Boss Debuffs only trigger"--]] 
--[[Translation missing --]]
--[[ L["Boss NPCs"] = "Boss NPCs"--]] 
L["Both"] = "Beides"
--[[Translation missing --]]
--[[ L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=]--]] 
L["Bottom"] = "Unten"
--[[Translation missing --]]
--[[ L["Bottom Edge"] = "Bottom Edge"--]] 
--[[Translation missing --]]
--[[ L["Bottom Left"] = "Bottom Left"--]] 
--[[Translation missing --]]
--[[ L["Bottom Right"] = "Bottom Right"--]] 
--[[Translation missing --]]
--[[ L["Bottom to Top"] = "Bottom to Top"--]] 
--[[Translation missing --]]
--[[ L["Bounce"] = "Bounce"--]] 
--[[Translation missing --]]
--[[ L["Bound: %s"] = "Bound: %s"--]] 
--[[Translation missing --]]
--[[ L["Brackets  [name]"] = "Brackets  [name]"--]] 
--[[Translation missing --]]
--[[ L["Branch"] = "Branch"--]] 
--[[Translation missing --]]
--[[ L["Branching Rules"] = "Branching Rules"--]] 
--[[Translation missing --]]
--[[ L["Buff Bar"] = "Buff Bar"--]] 
L["BUFF BLACKLIST"] = "BUFF-BLACKLIST"
L["Buff Filters"] = "Buff Filter"
L["Buff Icon"] = "Buff Icon"
L["Buff Icons"] = "Buff Icons"
L["Buff Icons Click-Through"] = "Buff Symbole durchklickbar"
L["Buff Tooltips"] = "Buff Tooltips"
L["Buffs"] = "Buffs"
L["Buffs are disabled. Aura Designer is managing your auras."] = "Buffs sind deaktiviert. Aura Designer verwaltet deine Auren."
L["Buffs flagged by Blizzard to show up on raid frames."] = "Buffs, die von Blizzard für die Anzeige auf Schlachtzugrahmen markiert wurden."
L["Buffs flagged to show on raid frames during combat, such as self-cast HoTs."] = "Buffs, die während des Kampfes auf Schlachtzugrahmen angezeigt werden, z. B. selbst gewirkte HoTs."
L["Buffs that can be right-click cancelled."] = "Buffs, die per Rechtsklick abgebrochen werden können."
L["Buffs that cannot be cancelled by the player."] = "Buffs, die vom Spieler nicht abgebrochen werden können."
L["Buffs to Check (Manual Mode)"] = "Zu prüfende Buffs (Manueller Modus)"
--[[Translation missing --]]
--[[ L["Buffs:"] = "Buffs:"--]] 
L["Building: "] = "Building:"
L["Built-in Wizards"] = "Integrierte Assistenten"
--[[Translation missing --]]
--[[ L["By Health %"] = "By Health %"--]] 
L["Cancel"] = "Abbrechen"
L["Cancel Fade on Dispellable Debuff"] = "Verblassen bei bannbarem Debuff abbrechen"
L["Cancelable"] = "unterbrechbar"
--[[Translation missing --]]
--[[ L["Cannot change frame type during combat."] = "Cannot change frame type during combat."--]] 
--[[Translation missing --]]
--[[ L["Cannot delete Default profile."] = "Cannot delete Default profile."--]] 
--[[Translation missing --]]
--[[ L["Cannot disable test mode while frames are unlocked. Lock frames first."] = "Cannot disable test mode while frames are unlocked. Lock frames first."--]] 
L["Cannot Edit"] = "Kann nicht bearbeitet werden"
--[[Translation missing --]]
--[[ L["Cannot enter test mode during combat."] = "Cannot enter test mode during combat."--]] 
L["Cannot toggle arena mode during combat"] = "Wechsel des Arenamodus im Kampf nicht möglich"
--[[Translation missing --]]
--[[ L["Cannot toggle test mode during combat."] = "Cannot toggle test mode during combat."--]] 
--[[Translation missing --]]
--[[ L["Cannot unlock - container doesn't exist!"] = "Cannot unlock - container doesn't exist!"--]] 
--[[Translation missing --]]
--[[ L["Cannot unlock - failed to create mover frame!"] = "Cannot unlock - failed to create mover frame!"--]] 
--[[Translation missing --]]
--[[ L["Cannot unlock frames during combat."] = "Cannot unlock frames during combat."--]] 
--[[Translation missing --]]
--[[ L["Cannot use this action in combat."] = "Cannot use this action in combat."--]] 
--[[Translation missing --]]
--[[ L["Cast on DOWN"] = "Cast on DOWN"--]] 
--[[Translation missing --]]
--[[ L["Cast on mouse down"] = "Cast on mouse down"--]] 
L["Categories"] = "Kategorien"
L["Category Filters"] = "Kategorien Filters"
--[[Translation missing --]]
--[[ L["CC effects like stuns, roots, and incapacitates."] = "CC effects like stuns, roots, and incapacitates."--]] 
L["Center"] = "Center"
--[[Translation missing --]]
--[[ L["Center (Horizontal)"] = "Center (Horizontal)"--]] 
--[[Translation missing --]]
--[[ L["Center (Vertical)"] = "Center (Vertical)"--]] 
--[[Translation missing --]]
--[[ L["Center of Group"] = "Center of Group"--]] 
--[[Translation missing --]]
--[[ L[ [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=] ] = [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=]--]] 
--[[Translation missing --]]
--[[ L["Channel:"] = "Channel:"--]] 
L["Character"] = "Charakter"
--[[Translation missing --]]
--[[ L["Character / text"] = "Character / text"--]] 
L["Character Import"] = "Charakter-Import"
--[[Translation missing --]]
--[[ L["Chase"] = "Chase"--]] 
L["Choose how DandersFrames reads aura data for buffs, debuffs, defensives, and dispel detection."] = "Wähle, wie DandersFrames Aura-Daten für Buffs, Debuffs, Verteidigungscooldowns und Bannerkennung liest."
--[[Translation missing --]]
--[[ L["Choose Icon"] = "Choose Icon"--]] 
L["Choose whether to enable the frame border overlay."] = "Wähle, ob die Rahmenumrandungs-Überlagerung aktiviert werden soll."
--[[Translation missing --]]
--[[ L["Choose which groups to display."] = "Choose which groups to display."--]] 
--[[Translation missing --]]
--[[ L["Clamp Mode"] = "Clamp Mode"--]] 
L["Class"] = "Klasse"
L["Class Color"] = "Klassenfarbe"
L["Class Color Alpha"] = "Deckkraft für Klassenfarben"
L["Class Colors"] = "Klassenfarben"
L["Class Filter"] = "Klassenfilter"
--[[Translation missing --]]
--[[ L["Class Power"] = "Class Power"--]] 
--[[Translation missing --]]
--[[ L["Class Power Pips"] = "Class Power Pips"--]] 
--[[Translation missing --]]
--[[ L["Class Priority"] = "Class Priority"--]] 
L["Clear"] = "Leeren"
L["Clear All"] = "Leere alles"
--[[Translation missing --]]
--[[ L["Clear All Bindings"] = "Clear All Bindings"--]] 
--[[Translation missing --]]
--[[ L["Clear Blizzard Bindings"] = "Clear Blizzard Bindings"--]] 
L["Clear Log"] = "Log leeren"
--[[Translation missing --]]
--[[ L["Cleared %d override(s) from layout \"%s\":"] = "Cleared %d override(s) from layout \"%s\":"--]] 
--[[Translation missing --]]
--[[ L["Clears this layout's Aura Designer preset override so it follows your global Aura Designer preset."] = "Clears this layout's Aura Designer preset override so it follows your global Aura Designer preset."--]] 
L["Click"] = "Klick"
--[[Translation missing --]]
--[[ L["Click %sEdit Settings%s on a profile to customise it. This takes you to the settings tabs with an editing banner at the top. While editing, any setting you change is stored as an override for that profile only."] = "Click %sEdit Settings%s on a profile to customise it. This takes you to the settings tabs with an editing banner at the top. While editing, any setting you change is stored as an override for that profile only."--]] 
--[[Translation missing --]]
--[[ L["Click %sExit Editing%s when done. Your overrides are saved to the profile. If you change a setting back to match global, the override is automatically removed."] = "Click %sExit Editing%s when done. Your overrides are saved to the profile. If you change a setting back to match global, the override is automatically removed."--]] 
L["Click a color swatch to open the color picker. These settings are shared across party and raid frames."] = "Klick auf ein Farbmuster um die Farbauswahl zu öffnen. Diese Einstellungen werden für Gruppen- und Schlachtzugsfenster gemeinsam genutzt."
L["Click a setting to link it to your wizard"] = "Klicke auf eine Einstellung, um sie mit deinem Assistenten zu verknüpfen."
--[[Translation missing --]]
--[[ L["Click item slot to bind"] = "Click item slot to bind"--]] 
L["Click macro to bind"] = "Klicke auf das Makro zum Binden"
--[[Translation missing --]]
--[[ L["Click or drag a spell onto the frame to place it"] = "Click or drag a spell onto the frame to place it"--]] 
--[[Translation missing --]]
--[[ L["Click spell to bind"] = "Click spell to bind"--]] 
L["Click to bind..."] = "Klick zum bind..."
--[[Translation missing --]]
--[[ L["Click to cycle through steps"] = "Click to cycle through steps"--]] 
L["Click to edit"] = "Zum Bearbeiten anklicken"
--[[Translation missing --]]
--[[ L["Click to edit range"] = "Click to edit range"--]] 
--[[Translation missing --]]
--[[ L["Click to open settings"] = "Click to open settings"--]] 
--[[Translation missing --]]
--[[ L["Click to set branch target"] = "Click to set branch target"--]] 
--[[Translation missing --]]
--[[ L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = ""--]] 
L["Click to toggle"] = "Klicken zum umschalten"
L["Click-cast profile: %s"] = "Klickzauber Profil: %s"
L["Click-Casting"] = "Klickzauber"
L["Click-Casting Addon Conflict"] = "Klickzauber Addon Konflikt"
--[[Translation missing --]]
--[[ L["Click-casting on a unit frame fires when you press the mouse button (down) instead of releasing it (up). Applies to mouse clicks on frames only — keyboard binds are unaffected."] = "Click-casting on a unit frame fires when you press the mouse button (down) instead of releasing it (up). Applies to mouse clicks on frames only — keyboard binds are unaffected."--]] 
L["Click-Through Icons"] = "Durchklickbare Symbole"
--[[Translation missing --]]
--[[ L["Clip Border to Frame"] = "Clip Border to Frame"--]] 
--[[Translation missing --]]
--[[ L["Clip Health Bar"] = "Clip Health Bar"--]] 
L["Close"] = "Schließen"
L["Color"] = "Farbe"
--[[Translation missing --]]
--[[ L["Color and opacity of the empty/inactive pips."] = "Color and opacity of the empty/inactive pips."--]] 
--[[Translation missing --]]
--[[ L["Color Bar by Duration"] = "Color Bar by Duration"--]] 
--[[Translation missing --]]
--[[ L["Color by Aura Type"] = "Color by Aura Type"--]] 
--[[Translation missing --]]
--[[ L["Color by Dispel Type"] = "Color by Dispel Type"--]] 
--[[Translation missing --]]
--[[ L["Color by Time"] = "Color by Time"--]] 
--[[Translation missing --]]
--[[ L["Color by Time Remaining"] = "Color by Time Remaining"--]] 
--[[Translation missing --]]
--[[ L["Color Duration by Time"] = "Color Duration by Time"--]] 
--[[Translation missing --]]
--[[ L["Color Mode"] = "Color Mode"--]] 
--[[Translation missing --]]
--[[ L["Color Name Text"] = "Color Name Text"--]] 
L["Color Picker"] = "Farbauswahl"
--[[Translation missing --]]
--[[ L["Color shown when in combat to indicate the handle is locked."] = "Color shown when in combat to indicate the handle is locked."--]] 
L["Colors"] = "Farben"
--[[Translation missing --]]
--[[ L["Column Growth"] = "Column Growth"--]] 
--[[Translation missing --]]
--[[ L["Column Spacing"] = "Column Spacing"--]] 
--[[Translation missing --]]
--[[ L["Columns"] = "Columns"--]] 
--[[Translation missing --]]
--[[ L["Columns Grow From"] = "Columns Grow From"--]] 
L["Combat"] = "Kampf"
--[[Translation missing --]]
--[[ L["Combat Color"] = "Combat Color"--]] 
--[[Translation missing --]]
--[[ L["Combat Icon"] = "Combat Icon"--]] 
--[[Translation missing --]]
--[[ L["Combat Limitation: All groups will not update with new players that join mid-combat."] = "Combat Limitation: All groups will not update with new players that join mid-combat."--]] 
--[[Translation missing --]]
--[[ L["Combat Limitation: Your group will not update with new players that join mid-combat."] = "Combat Limitation: Your group will not update with new players that join mid-combat."--]] 
L["Combat Mode"] = "Kampfmodus"
--[[Translation missing --]]
--[[ L["Combat Only"] = "Combat Only"--]] 
--[[Translation missing --]]
--[[ L["Compact"] = "Compact"--]] 
--[[Translation missing --]]
--[[ L["Compatible (%d)"] = "Compatible (%d)"--]] 
--[[Translation missing --]]
--[[ L["Compatible Bindings"] = "Compatible Bindings"--]] 
--[[Translation missing --]]
--[[ L["Compatible Only"] = "Compatible Only"--]] 
--[[Translation missing --]]
--[[ L["Completely enable or disable the Party or Raid frame system. Disabled modes are never created, consuming zero performance in the background. Requires a UI reload to apply."] = "Completely enable or disable the Party or Raid frame system. Disabled modes are never created, consuming zero performance in the background. Requires a UI reload to apply."--]] 
L["Confirm"] = "Bestätigen"
--[[Translation missing --]]
--[[ L["Console"] = "Console"--]] 
L["Container"] = "Behälter"
--[[Translation missing --]]
--[[ L["Contains"] = "Contains"--]] 
--[[Translation missing --]]
--[[ L["Contains: matches any character whose name contains this text."] = "Contains: matches any character whose name contains this text."--]] 
--[[Translation missing --]]
--[[ L["Content"] = "Content"--]] 
--[[Translation missing --]]
--[[ L["Content type filters configured in Party tab."] = "Content type filters configured in Party tab."--]] 
--[[Translation missing --]]
--[[ L["Content Types"] = "Content Types"--]] 
--[[Translation missing --]]
--[[ L["Content:"] = "Content:"--]] 
L["Controls Blizzard's debuff filtering (affects our display too)."] = "Steuert Blizzards Debuff-Filterung (beeinflusst auch unsere Anzeige)."
--[[Translation missing --]]
--[[ L["Controls how multiple defensive icons are arranged when using Direct aura mode."] = "Controls how multiple defensive icons are arranged when using Direct aura mode."--]] 
--[[Translation missing --]]
--[[ L["Copied %d settings from %s to %s."] = "Copied %d settings from %s to %s."--]] 
--[[Translation missing --]]
--[[ L["Copied settings from %s to %s."] = "Copied settings from %s to %s."--]] 
--[[Translation missing --]]
--[[ L["Copies these settings from %s to %s."] = "Copies these settings from %s to %s."--]] 
L["Copy"] = "Kopieren"
L["Copy %s Settings"] = "%s Einstellungen kopieren"
L["Copy %s settings to %s?"] = "Kopiere %s Einstellungen zu %s?"
L["Copy all settings between Party and Raid modes."] = "Kopiere alle Einstellungen zwischen Party und Raid Modus."
--[[Translation missing --]]
--[[ L["COPY APPEARANCE FROM"] = "COPY APPEARANCE FROM"--]] 
L["Copy Layout"] = "Layout kopieren"
L["Copy Settings"] = "Einstellungen kopieren"
--[[Translation missing --]]
--[[ L["Copy Settings to %s"] = "Copy Settings to %s"--]] 
L["Copy the string below to share this wizard:"] = "Kopiere die folgende Zeichenfolge, um diesen Assistenten zu teilen:"
--[[Translation missing --]]
--[[ L["Copy this string to share your profile:"] = "Copy this string to share your profile:"--]] 
L["Copy To"] = "Kopiere zu"
L["Copy to Clipboard"] = "Kopiere in Zwischenablage"
L["Copy to Party"] = "Kopiere zu Party"
L["Copy to Raid"] = "Kopiere zum Raid"
--[[Translation missing --]]
--[[ L["Corner Length"] = "Corner Length"--]] 
--[[Translation missing --]]
--[[ L["Corners Only"] = "Corners Only"--]] 
--[[Translation missing --]]
--[[ L["Covers both normal debuffs and boss debuffs (private auras). Limited customisation."] = "Covers both normal debuffs and boss debuffs (private auras). Limited customisation."--]] 
L["Create"] = "Erstelle"
L["Create and manage setup wizards that guide users through configuring addon settings. Wizards can be shared with others via import/export strings."] = "Erstelle und verwalte Einrichtungsassistenten, die Benutzer durch die Konfiguration der Addon-Einstellungen führen. Assistenten können über Import-/Export-Zeichenfolgen mit anderen geteilt werden."
L["Create Custom Macro"] = "Benutzerdefiniertes Makro erstellen"
L["Create Empty"] = "Erstelle leeres"
--[[Translation missing --]]
--[[ L["Create Layout"] = "Create Layout"--]] 
--[[Translation missing --]]
--[[ L["Create layouts below for different player ranges within each content type. Layouts only store settings that %sdiffer%s from your global settings — everything else is inherited automatically."] = "Create layouts below for different player ranges within each content type. Layouts only store settings that %sdiffer%s from your global settings — everything else is inherited automatically."--]] 
L["Create Macro"] = "Makro erstellen"
L["Create New Profile"] = "Neues Profil erstellen"
L["Create separate frame groups to pin specific players like tanks, healers, or key raid members. Drag players from your group roster to add them."] = "Erstelle separate Rahmengruppen, um bestimmte Spieler wie Tanks, Heiler oder wichtige Schlachtzugsmitglieder anzuheften. Ziehe Spieler aus deiner Gruppenübersicht per Drag-and-drop hinein, um sie hinzuzufügen."
L["Created new profile: %s"] = "Neues Profil erstellt: %s"
--[[Translation missing --]]
--[[ L["Crisp Font Rendering (SDF)"] = "Crisp Font Rendering (SDF)"--]] 
L["Crowd Control"] = "Massenkontrolle"
L["Current / Max"] = "Aktuell / Maximum"
L["Current Health"] = "Aktuelles Leben"
--[[Translation missing --]]
--[[ L["Current HP"] = "Current HP"--]] 
--[[Translation missing --]]
--[[ L["Current Power"] = "Current Power"--]] 
L["Current Profile"] = "Aktuelles Profil"
--[[Translation missing --]]
--[[ L["CURRENT STATUS"] = "CURRENT STATUS"--]] 
--[[Translation missing --]]
--[[ L["Currently can't track: %s"] = "Currently can't track: %s"--]] 
--[[Translation missing --]]
--[[ L["Currently: Percent. Click for Seconds."] = "Currently: Percent. Click for Seconds."--]] 
--[[Translation missing --]]
--[[ L["Currently: Seconds. Click for Percent."] = "Currently: Seconds. Click for Percent."--]] 
--[[Translation missing --]]
--[[ L["Curse"] = "Curse"--]] 
L["Cursor"] = "Zeiger"
L["Custom"] = "Benutzer"
--[[Translation missing --]]
--[[ L["Custom Border"] = "Custom Border"--]] 
L["Custom buff and frame effect indicators"] = "Benutzerdefinierte Buff- und Rahmeneffekt-Indikatoren"
--[[Translation missing --]]
--[[ L["Custom Color"] = "Custom Color"--]] 
L["Custom Dead Background"] = "Benutzerdefinierte Hintergrund wenn Tot"
--[[Translation missing --]]
--[[ L["Custom Dispel Colors"] = "Custom Dispel Colors"--]] 
--[[Translation missing --]]
--[[ L["Custom Health Color"] = "Custom Health Color"--]] 
L["Custom Macro"] = "Benutzerdefiniertes Makro"
--[[Translation missing --]]
--[[ L["Custom Sound Path"] = "Custom Sound Path"--]] 
L["Custom Spell ID"] = "Benutzerdefinierte Zauber ID"
--[[Translation missing --]]
--[[ L["Custom Static Text"] = "Custom Static Text"--]] 
--[[Translation missing --]]
--[[ L["Customise"] = "Customise"--]] 
L["Customize class colors used throughout DandersFrames. Changes apply to health bars, name text, borders, and all other class-colored elements."] = "Bearbeite Klassenfarben die DandersFrames verwenden soll. Änderungen gelten für Lebensbalken, Namenstexte, Rahmen und alle anderen Elemente die Klassenfarben verwenden."
L["Customize resource bar colors per power type. Shared across party and raid frames."] = "Passe Farben der Ressourcenbalken für jeden Power Typ an. Gemeinsam genutzt Gruppen und Schlachtzug Frames."
--[[Translation missing --]]
--[[ L["Cut"] = "Cut"--]] 
--[[Translation missing --]]
--[[ L["Cycle Next CC Profile"] = "Cycle Next CC Profile"--]] 
--[[Translation missing --]]
--[[ L["Cycle Next Profile"] = "Cycle Next Profile"--]] 
L["Damage"] = "Schaden"
--[[Translation missing --]]
--[[ L["Damager"] = "Damager"--]] 
--[[Translation missing --]]
--[[ L["DandersFrames Auto-Profile Overrides:"] = "DandersFrames Auto-Profile Overrides:"--]] 
--[[Translation missing --]]
--[[ L["DandersFrames for normal dispels, Blizzard for boss debuffs (private auras). Recommended."] = "DandersFrames for normal dispels, Blizzard for boss debuffs (private auras). Recommended."--]] 
--[[Translation missing --]]
--[[ L["DandersFrames Mode"] = "DandersFrames Mode"--]] 
--[[Translation missing --]]
--[[ L["DandersFrames Overlay"] = "DandersFrames Overlay"--]] 
--[[Translation missing --]]
--[[ L["DandersFrames overlay handles all normal dispellable debuffs with full customisation. Boss debuffs (private auras) are not covered."] = "DandersFrames overlay handles all normal dispellable debuffs with full customisation. Boss debuffs (private auras) are not covered."--]] 
--[[Translation missing --]]
--[[ L["DandersFrames overlay shows for normal dispellable debuffs. Blizzard overlay activates only when a boss debuff (private aura) is present — private auras are invisible to addons, so only Blizzard can show them."] = "DandersFrames overlay shows for normal dispellable debuffs. Blizzard overlay activates only when a boss debuff (private aura) is present — private auras are invisible to addons, so only Blizzard can show them."--]] 
--[[Translation missing --]]
--[[ L["Darken Amount"] = "Darken Amount"--]] 
--[[Translation missing --]]
--[[ L["Darken Behind Gradient"] = "Darken Behind Gradient"--]] 
--[[Translation missing --]]
--[[ L["Darken Effect"] = "Darken Effect"--]] 
--[[Translation missing --]]
--[[ L["Dashed Border"] = "Dashed Border"--]] 
--[[Translation missing --]]
--[[ L["Dead"] = "Dead"--]] 
--[[Translation missing --]]
--[[ L["Dead / Offline / Ghost"] = "Dead / Offline / Ghost"--]] 
--[[Translation missing --]]
--[[ L["Dead + In combat: Cast Battle Res (Rebirth, etc.)"] = "Dead + In combat: Cast Battle Res (Rebirth, etc.)"--]] 
--[[Translation missing --]]
--[[ L["Dead + Out of combat: Cast Mass Res or normal Res"] = "Dead + Out of combat: Cast Mass Res or normal Res"--]] 
--[[Translation missing --]]
--[[ L["Dead Background Color"] = "Dead Background Color"--]] 
L["Dead/Offline Fading"] = "Tot/Offline Verblassen"
L["Death Knight"] = "Todesritter"
--[[Translation missing --]]
--[[ L["Debuff Bar"] = "Debuff Bar"--]] 
L["DEBUFF BLACKLIST"] = "DEBUFF BLACKLIST"
L["Debuff Filters"] = "Debuff Filter"
L["Debuff Icon"] = "Debuff Icon"
L["Debuff Icons"] = "Debuff Icons"
L["Debuff Icons Click-Through"] = "Debuff Symbole durchklickbar"
L["Debuff Tooltips"] = "Debuff Tooltips"
L["Debuffs"] = "Debuffs"
L["Debuffs relevant during combat in a raid context."] = "Debuffs, die im Kampf in Schlachtzügen relevant sind."
L["Debuffs relevant in a raid context."] = "Debuffs, die in Schlachtzügen relevant sind."
--[[Translation missing --]]
--[[ L["Debuffs your current character can dispel."] = "Debuffs your current character can dispel."--]] 
--[[Translation missing --]]
--[[ L["Debuffs:"] = "Debuffs:"--]] 
L["Debug"] = "Debug"
L["Debug Console"] = "Debug Console"
L["Debug Log Export (Filtered)"] = "Debug Log Export (Filtered)"
--[[Translation missing --]]
--[[ L["Debug logging %s"] = "Debug logging %s"--]] 
--[[Translation missing --]]
--[[ L["Debug mode %s"] = "Debug mode %s"--]] 
--[[Translation missing --]]
--[[ L["Debug Mode (print to chat)"] = "Debug Mode (print to chat)"--]] 
--[[Translation missing --]]
--[[ L["Decimal Places"] = "Decimal Places"--]] 
--[[Translation missing --]]
--[[ L["Deduplication"] = "Deduplication"--]] 
--[[Translation missing --]]
--[[ L["Default"] = "Default"--]] 
--[[Translation missing --]]
--[[ L["Default (Slot Order)"] = "Default (Slot Order)"--]] 
--[[Translation missing --]]
--[[ L["Default Frame Level"] = "Default Frame Level"--]] 
--[[Translation missing --]]
--[[ L["Default Frame Strata"] = "Default Frame Strata"--]] 
--[[Translation missing --]]
--[[ L["Default Icon Size"] = "Default Icon Size"--]] 
--[[Translation missing --]]
--[[ L["Default Scale"] = "Default Scale"--]] 
L["Defensive buffs from other players, like Pain Suppression or Blessing of Sacrifice."] = "Verteidigungs-Buffs von anderen Spielern, wie Schmerzunterdrückung oder Segen der Aufopferung."
--[[Translation missing --]]
--[[ L["Defensive Icon"] = "Defensive Icon"--]] 
--[[Translation missing --]]
--[[ L["Defensive Icon Alpha"] = "Defensive Icon Alpha"--]] 
L["Defensive Icon Click-Through"] = "Defensive Symbole durchklickbar"
--[[Translation missing --]]
--[[ L["Defensive Icon Tooltips"] = "Defensive Icon Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Defensives"] = "Defensives"--]] 
L["Del"] = "Löschen"
L["Delete"] = "Löschen"
L["Delete Current Profile"] = "Aktuelles Profil löschen"
L[ [=[Delete imported macro '%s'?
Any bindings using this macro will be removed.

(The original WoW macro will not be affected)]=] ] = [=[Importiertes Makro '%s' löschen?
Alle Bindungen, die dieses Makro nutzen, werden entfernt.
 
(Das originale WoW-Makro ist davon nicht betroffen)]=]
L[ [=[Delete imported macro '%s'?
Any bindings using this macro will be removed.

(The original WoW macro will not be affected)]=] ] = [=[Importiertes Makro '%s' löschen?
Alle Bindungen, die dieses Makro nutzen, werden entfernt.
 
(Das originale WoW-Makro ist davon nicht betroffen)]=]
L["Delete Layout"] = "Layout löschen"
L["Delete layout \"%s\"?"] = "Layout \"%s\" löschen?"
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = "Makro '%s' löschen? Alle Tastenbelegungen, welche dieses Makro nutzen, werden entfernt."
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = "Makro '%s' löschen? Alle Tastenbelegungen, welche dieses Makro nutzen, werden entfernt."
--[[Translation missing --]]
--[[ L["Delete preset \"%s\"? Anything using it reverts to Default."] = "Delete preset \"%s\"? Anything using it reverts to Default."--]] 
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = "Profil '%s' löschen? Dies kann nicht rückgängig gemacht werden."
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = "Lösche Profil '%s'? Dies kann nicht rückgängig gemacht werden."
--[[Translation missing --]]
--[[ L["Delete Step"] = "Delete Step"--]] 
--[[Translation missing --]]
--[[ L["Delete Text Element"] = "Delete Text Element"--]] 
--[[Translation missing --]]
--[[ L["Delete this text element?"] = "Delete this text element?"--]] 
L["Deleted profile: %s"] = "Gelöschtes Profil: %s"
L["Demon Hunter"] = "Dämonenjäger"
--[[Translation missing --]]
--[[ L["Desaturate When Missing"] = "Desaturate When Missing"--]] 
L["Description"] = "Beschreibung"
--[[Translation missing --]]
--[[ L["Description (optional)"] = "Description (optional)"--]] 
--[[Translation missing --]]
--[[ L["Detailed"] = "Detailed"--]] 
--[[Translation missing --]]
--[[ L["DF Dash"] = "DF Dash"--]] 
--[[Translation missing --]]
--[[ L["DF Pulsate"] = "DF Pulsate"--]] 
L["Dialog"] = "Dialoge"
L["Direct API"] = "Direct API"
L["Direction"] = "Richtung"
--[[Translation missing --]]
--[[ L["Disable"] = "Disable"--]] 
--[[Translation missing --]]
--[[ L["Disable (set to false)"] = "Disable (set to false)"--]] 
--[[Translation missing --]]
--[[ L["Disable Blizzard Party Frames"] = "Disable Blizzard Party Frames"--]] 
--[[Translation missing --]]
--[[ L["Disable Blizzard Raid Frames"] = "Disable Blizzard Raid Frames"--]] 
L["Disable Buffs"] = "Buffs deaktivieren"
--[[Translation missing --]]
--[[ L["Disable in Combat"] = "Disable in Combat"--]] 
--[[Translation missing --]]
--[[ L["Disable in PvP"] = "Disable in PvP"--]] 
--[[Translation missing --]]
--[[ L["Disable Only While Flying"] = "Disable Only While Flying"--]] 
--[[Translation missing --]]
--[[ L["Disable only while flying"] = "Disable only while flying"--]] 
L["Disable Overlay"] = "Überlagerung deaktivieren"
--[[Translation missing --]]
--[[ L["Disable Test Mode"] = "Disable Test Mode"--]] 
--[[Translation missing --]]
--[[ L["Disable While Mounted"] = "Disable While Mounted"--]] 
--[[Translation missing --]]
--[[ L["Disable while mounted/flying"] = "Disable while mounted/flying"--]] 
L["Disabled"] = "Deaktiviert"
L["disabled"] = "deaktiviert"
--[[Translation missing --]]
--[[ L["Disabled — WoW API Change"] = "Disabled — WoW API Change"--]] 
--[[Translation missing --]]
--[[ L["Discovered"] = "Discovered"--]] 
--[[Translation missing --]]
--[[ L["Disease"] = "Disease"--]] 
--[[Translation missing --]]
--[[ L["Dispel Detection"] = "Dispel Detection"--]] 
L["Dispel Overlay"] = "Bann-Überlagerung"
L["Dispel Overlay Alpha"] = "Bann-Überlagerung Deckkraft"
--[[Translation missing --]]
--[[ L["Dispel Overlays"] = "Dispel Overlays"--]] 
--[[Translation missing --]]
--[[ L["Dispel Type Colors"] = "Dispel Type Colors"--]] 
--[[Translation missing --]]
--[[ L["Dispel Type Icon"] = "Dispel Type Icon"--]] 
L["Dispellable By Me"] = "Bannbar durch mich"
--[[Translation missing --]]
--[[ L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled."] = "Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled."--]] 
L["Display"] = "Anzeige"
--[[Translation missing --]]
--[[ L["Display labels above or beside each raid group."] = "Display labels above or beside each raid group."--]] 
L["Display Mode"] = "Anzeigemodus"
--[[Translation missing --]]
--[[ L["Displays class-specific resources (Holy Power, Chi, Combo Points, Soul Shards, Arcane Charges, Essence) as colored pips on your player frame."] = "Displays class-specific resources (Holy Power, Chi, Combo Points, Soul Shards, Arcane Charges, Essence) as colored pips on your player frame."--]] 
--[[Translation missing --]]
--[[ L["DND"] = "DND"--]] 
L["Done"] = "Fertig"
--[[Translation missing --]]
--[[ L["Don't show this warning again"] = "Don't show this warning again"--]] 
L["Down"] = "Unten"
L["DPS"] = "DPS"
L["Drag"] = "Ziehen"
L["Drag to reorder groups. Top = first."] = "Ziehen zum anordnen der Gruppen. Oben = Erster."
L["Drag to reorder. Top = first."] = "Ziehen zum anordnen. Oben = Erster"
--[[Translation missing --]]
--[[ L["Draw above frame border"] = "Draw above frame border"--]] 
--[[Translation missing --]]
--[[ L["Drop on an anchor point to move %s"] = "Drop on an anchor point to move %s"--]] 
--[[Translation missing --]]
--[[ L["Drop on an anchor point to place %s"] = "Drop on an anchor point to place %s"--]] 
L["Druid"] = "Druide"
L["Dungeons"] = "Dungeons"
L["Duplicate"] = "Duplikat"
L["Duplicate Current"] = "Aktuelles kopieren"
--[[Translation missing --]]
--[[ L["Duplicated profile '%s' to '%s'."] = "Duplicated profile '%s' to '%s'."--]] 
L["Duration"] = "Dauer"
--[[Translation missing --]]
--[[ L["Duration & stack display"] = "Duration & stack display"--]] 
--[[Translation missing --]]
--[[ L["Duration Anchor"] = "Duration Anchor"--]] 
--[[Translation missing --]]
--[[ L["Duration Color"] = "Duration Color"--]] 
--[[Translation missing --]]
--[[ L["Duration Font"] = "Duration Font"--]] 
--[[Translation missing --]]
--[[ L["Duration in seconds for the Pull Timer quick action."] = "Duration in seconds for the Pull Timer quick action."--]] 
--[[Translation missing --]]
--[[ L["Duration Offset X"] = "Duration Offset X"--]] 
--[[Translation missing --]]
--[[ L["Duration Offset Y"] = "Duration Offset Y"--]] 
--[[Translation missing --]]
--[[ L["Duration Outline"] = "Duration Outline"--]] 
--[[Translation missing --]]
--[[ L["Duration Position"] = "Duration Position"--]] 
--[[Translation missing --]]
--[[ L["Duration Scale"] = "Duration Scale"--]] 
--[[Translation missing --]]
--[[ L["Duration Text"] = "Duration Text"--]] 
--[[Translation missing --]]
--[[ L["Duration Text Color"] = "Duration Text Color"--]] 
--[[Translation missing --]]
--[[ L["Echo to Chat"] = "Echo to Chat"--]] 
--[[Translation missing --]]
--[[ L["Edge Glow (All Sides)"] = "Edge Glow (All Sides)"--]] 
L["Edit"] = "Bearbeiten"
--[[Translation missing --]]
--[[ L["Edit Binding"] = "Edit Binding"--]] 
--[[Translation missing --]]
--[[ L["Edit Copy"] = "Edit Copy"--]] 
--[[Translation missing --]]
--[[ L["Edit Layout Range"] = "Edit Layout Range"--]] 
L["Edit Macro"] = "Makro bearbeiten"
--[[Translation missing --]]
--[[ L["Edit Settings"] = "Edit Settings"--]] 
--[[Translation missing --]]
--[[ L["Edit Steps"] = "Edit Steps"--]] 
--[[Translation missing --]]
--[[ L["Editing"] = "Editing"--]] 
--[[Translation missing --]]
--[[ L["Editing:"] = "Editing:"--]] 
--[[Translation missing --]]
--[[ L["Editing: %s"] = "Editing: %s"--]] 
L["Effects"] = "Effekte"
--[[Translation missing --]]
--[[ L["Ellipsis"] = "Ellipsis"--]] 
--[[Translation missing --]]
--[[ L["Ellipsis (...)"] = "Ellipsis (...)"--]] 
L["Enable"] = "Aktivieren"
--[[Translation missing --]]
--[[ L["Enable (set to true)"] = "Enable (set to true)"--]] 
L["Enable AFK Icon"] = "aktiviere AFK Symbol"
--[[Translation missing --]]
--[[ L["Enable Alert When Expiring"] = "Enable Alert When Expiring"--]] 
L["Enable Aura Designer"] = "aktiviere Aura Designer"
--[[Translation missing --]]
--[[ L["Enable BG Carrier Icon"] = "Enable BG Carrier Icon"--]] 
L["Enable Binding Tooltips"] = "aktiviere Tastenbelegung Tooltips"
L["Enable Boss Debuffs"] = "aktiviere Boss Debuffs"
L["Enable Buff Tooltips"] = "Aktiviere Buff Tooltips"
L["Enable Buffs"] = "aktiviere Buffs"
--[[Translation missing --]]
--[[ L["Enable Class Power Pips"] = "Enable Class Power Pips"--]] 
--[[Translation missing --]]
--[[ L["Enable Combat Icon"] = "Enable Combat Icon"--]] 
L["Enable Custom Sorting"] = "Aktiviere benutzerdefinierte Sortierung"
L["Enable Dead Fade"] = "Aktiviere Verblassung wenn Tot"
L["Enable Debuff Tooltips"] = "Aktiviere DeBuff Tooltips"
--[[Translation missing --]]
--[[ L["Enable Debug Logging"] = "Enable Debug Logging"--]] 
--[[Translation missing --]]
--[[ L["Enable Defensive Icon"] = "Enable Defensive Icon"--]] 
--[[Translation missing --]]
--[[ L["Enable Defensive Icon Tooltips"] = "Enable Defensive Icon Tooltips"--]] 
L["Enable Dispel Overlay"] = "Bann-Überlagerung aktiviere"
--[[Translation missing --]]
--[[ L["Enable Element-Specific Alpha"] = "Enable Element-Specific Alpha"--]] 
--[[Translation missing --]]
--[[ L["Enable Expiring"] = "Enable Expiring"--]] 
--[[Translation missing --]]
--[[ L["Enable Expiring Indicators"] = "Enable Expiring Indicators"--]] 
L["Enable Frame Border Overlay"] = "Rahmenrand-Überlagerung aktivieren"
--[[Translation missing --]]
--[[ L["Enable Frame Tooltips"] = "Enable Frame Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Enable Group Labels"] = "Enable Group Labels"--]] 
--[[Translation missing --]]
--[[ L["Enable Heal Prediction"] = "Enable Heal Prediction"--]] 
--[[Translation missing --]]
--[[ L["Enable Health Threshold Fade"] = "Enable Health Threshold Fade"--]] 
--[[Translation missing --]]
--[[ L["Enable Leader Icon"] = "Enable Leader Icon"--]] 
L["Enable Missing Buff Icon"] = "Symbol für fehlenden Buff aktivieren"
--[[Translation missing --]]
--[[ L["Enable Missing Trigger"] = "Enable Missing Trigger"--]] 
--[[Translation missing --]]
--[[ L["Enable Nicknames"] = "Enable Nicknames"--]] 
--[[Translation missing --]]
--[[ L["Enable Offscreen Nameplates"] = "Enable Offscreen Nameplates"--]] 
L["Enable Overlay"] = "Überlagerung aktivieren"
--[[Translation missing --]]
--[[ L["Enable Party Frames"] = "Enable Party Frames"--]] 
--[[Translation missing --]]
--[[ L["Enable Permanent Mover"] = "Enable Permanent Mover"--]] 
--[[Translation missing --]]
--[[ L["Enable Personal Targeted Spells"] = "Enable Personal Targeted Spells"--]] 
--[[Translation missing --]]
--[[ L["Enable Pet Frames"] = "Enable Pet Frames"--]] 
--[[Translation missing --]]
--[[ L["Enable Phased Icon"] = "Enable Phased Icon"--]] 
--[[Translation missing --]]
--[[ L["Enable Raid Auto-Switching Layouts"] = "Enable Raid Auto-Switching Layouts"--]] 
--[[Translation missing --]]
--[[ L["Enable Raid Frames"] = "Enable Raid Frames"--]] 
--[[Translation missing --]]
--[[ L["Enable Raid Role Icon"] = "Enable Raid Role Icon"--]] 
--[[Translation missing --]]
--[[ L["Enable Raid Target Icon"] = "Enable Raid Target Icon"--]] 
--[[Translation missing --]]
--[[ L["Enable Ready Check Icon"] = "Enable Ready Check Icon"--]] 
L["Enable Resource Bar"] = "Aktiviere Ressourcenbalken"
--[[Translation missing --]]
--[[ L["Enable Resurrection Icon"] = "Enable Resurrection Icon"--]] 
--[[Translation missing --]]
--[[ L["Enable Resurrection Icon Tooltips"] = "Enable Resurrection Icon Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Enable Sound Alert"] = "Enable Sound Alert"--]] 
L["Enable Spec Auto-Switch"] = "Aktiviere Auto-Wechsel (Spez.)"
--[[Translation missing --]]
--[[ L["Enable Status Text"] = "Enable Status Text"--]] 
--[[Translation missing --]]
--[[ L["Enable Summon Icon"] = "Enable Summon Icon"--]] 
--[[Translation missing --]]
--[[ L["Enable Target Marker Icon"] = "Enable Target Marker Icon"--]] 
--[[Translation missing --]]
--[[ L["Enable Targeted Spells"] = "Enable Targeted Spells"--]] 
--[[Translation missing --]]
--[[ L["Enable Test Mode"] = "Enable Test Mode"--]] 
--[[Translation missing --]]
--[[ L["Enable Text Designer"] = "Enable Text Designer"--]] 
--[[Translation missing --]]
--[[ L["Enable the checkbox above to use"] = "Enable the checkbox above to use"--]] 
--[[Translation missing --]]
--[[ L["Enable Vehicle Icon"] = "Enable Vehicle Icon"--]] 
L["enabled"] = "aktiviert"
L["Enabled"] = "Aktiviert"
--[[Translation missing --]]
--[[ L["Enabled filters are combined â buffs matching any selected filter will be shown."] = "Enabled filters are combined â buffs matching any selected filter will be shown."--]] 
--[[Translation missing --]]
--[[ L["Enabled filters are combined â debuffs matching any selected filter will be shown."] = "Enabled filters are combined â debuffs matching any selected filter will be shown."--]] 
--[[Translation missing --]]
--[[ L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = ""--]] 
--[[Translation missing --]]
--[[ L[ [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=] ] = [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=]--]] 
L["End"] = "Ende"
L["END"] = "ENDE"
--[[Translation missing --]]
--[[ L["End (Right/Bottom)"] = "End (Right/Bottom)"--]] 
--[[Translation missing --]]
--[[ L["End of Group"] = "End of Group"--]] 
--[[Translation missing --]]
--[[ L["Ends with"] = "Ends with"--]] 
--[[Translation missing --]]
--[[ L["Ends with: matches any character whose name ends with this text."] = "Ends with: matches any character whose name ends with this text."--]] 
L["Energy"] = "Energie"
--[[Translation missing --]]
--[[ L["Enter a layout name"] = "Enter a layout name"--]] 
--[[Translation missing --]]
--[[ L["Enter a profile name"] = "Enter a profile name"--]] 
--[[Translation missing --]]
--[[ L["Enter a spell name above..."] = "Enter a spell name above..."--]] 
--[[Translation missing --]]
--[[ L["Enter any spell ID for range checking. Press Enter to apply. Leave empty to use dropdown selection."] = "Enter any spell ID for range checking. Press Enter to apply. Leave empty to use dropdown selection."--]] 
--[[Translation missing --]]
--[[ L["Enter name for copy of '%s':"] = "Enter name for copy of '%s':"--]] 
--[[Translation missing --]]
--[[ L["Enter new name for '%s':"] = "Enter new name for '%s':"--]] 
--[[Translation missing --]]
--[[ L["Enter new profile name:"] = "Enter new profile name:"--]] 
--[[Translation missing --]]
--[[ L["Enter WoW texture paths (file extensions are stripped automatically). Leave empty to use DF Icons as fallback."] = "Enter WoW texture paths (file extensions are stripped automatically). Leave empty to use DF Icons as fallback."--]] 
--[[Translation missing --]]
--[[ L["Errors Only"] = "Errors Only"--]] 
L["Evoker"] = "Rufer"
--[[Translation missing --]]
--[[ L["Exact name"] = "Exact name"--]] 
--[[Translation missing --]]
--[[ L["Exact: matches only this character. Add a realm as Name-Realm."] = "Exact: matches only this character. Add a realm as Name-Realm."--]] 
--[[Translation missing --]]
--[[ L["Exclude Self"] = "Exclude Self"--]] 
--[[Translation missing --]]
--[[ L["Exit Editing"] = "Exit Editing"--]] 
--[[Translation missing --]]
--[[ L["Expand sections to toggle features. Click label text to jump to its settings page."] = "Expand sections to toggle features. Click label text to jump to its settings page."--]] 
--[[Translation missing --]]
--[[ L["Expire Alert"] = "Expire Alert"--]] 
--[[Translation missing --]]
--[[ L["Expiring"] = "Expiring"--]] 
--[[Translation missing --]]
--[[ L["Expiring Alpha"] = "Expiring Alpha"--]] 
--[[Translation missing --]]
--[[ L["Expiring Alpha Override"] = "Expiring Alpha Override"--]] 
--[[Translation missing --]]
--[[ L["Expiring Animation"] = "Expiring Animation"--]] 
--[[Translation missing --]]
--[[ L["Expiring Animation Frequency"] = "Expiring Animation Frequency"--]] 
--[[Translation missing --]]
--[[ L["Expiring Border Alpha"] = "Expiring Border Alpha"--]] 
--[[Translation missing --]]
--[[ L["Expiring Border Color"] = "Expiring Border Color"--]] 
--[[Translation missing --]]
--[[ L["Expiring Border Inset"] = "Expiring Border Inset"--]] 
--[[Translation missing --]]
--[[ L["Expiring Border Thickness"] = "Expiring Border Thickness"--]] 
--[[Translation missing --]]
--[[ L["Expiring Color"] = "Expiring Color"--]] 
--[[Translation missing --]]
--[[ L["Expiring Color Override"] = "Expiring Color Override"--]] 
--[[Translation missing --]]
--[[ L["Expiring Effects"] = "Expiring Effects"--]] 
--[[Translation missing --]]
--[[ L["Expiring Fill Color"] = "Expiring Fill Color"--]] 
--[[Translation missing --]]
--[[ L["Expiring Indicator"] = "Expiring Indicator"--]] 
--[[Translation missing --]]
--[[ L["Expiring indicator tracks the trigger with the least time remaining."] = "Expiring indicator tracks the trigger with the least time remaining."--]] 
--[[Translation missing --]]
--[[ L["Expiring indicator tracks the trigger with the most time remaining."] = "Expiring indicator tracks the trigger with the most time remaining."--]] 
--[[Translation missing --]]
--[[ L["Expiring Threshold (%)"] = "Expiring Threshold (%)"--]] 
--[[Translation missing --]]
--[[ L["Expiring Threshold (seconds)"] = "Expiring Threshold (seconds)"--]] 
--[[Translation missing --]]
--[[ L["Export"] = "Export"--]] 
--[[Translation missing --]]
--[[ L["Export failed. Please try again or check for errors."] = "Export failed. Please try again or check for errors."--]] 
--[[Translation missing --]]
--[[ L["Export Settings"] = "Export Settings"--]] 
L["Export Wizard"] = "Assistent exportieren"
--[[Translation missing --]]
--[[ L["External"] = "External"--]] 
L["External Defensives"] = "Externe Verteidigungseffekte"
--[[Translation missing --]]
--[[ L["Faction"] = "Faction"--]] 
--[[Translation missing --]]
--[[ L["Fade frames or elements when a unit's health is above the set threshold (e.g. 100% or 80%)."] = "Fade frames or elements when a unit's health is above the set threshold (e.g. 100% or 80%)."--]] 
--[[Translation missing --]]
--[[ L["Fade Out Duration"] = "Fade Out Duration"--]] 
L["Fading"] = "Verblassen"
--[[Translation missing --]]
--[[ L["Favourite"] = "Favourite"--]] 
--[[Translation missing --]]
--[[ L["FD"] = "FD"--]] 
--[[Translation missing --]]
--[[ L["Fill Color"] = "Fill Color"--]] 
L["Fill Direction"] = "Füllungsrichtung"
--[[Translation missing --]]
--[[ L["Fill Pulsate"] = "Fill Pulsate"--]] 
--[[Translation missing --]]
--[[ L["Finish"] = "Finish"--]] 
--[[Translation missing --]]
--[[ L["First question"] = "First question"--]] 
--[[Translation missing --]]
--[[ L["First Unit"] = "First Unit"--]] 
--[[Translation missing --]]
--[[ L["Fixed at 20 players (Mythic)"] = "Fixed at 20 players (Mythic)"--]] 
--[[Translation missing --]]
--[[ L["Flash"] = "Flash"--]] 
--[[Translation missing --]]
--[[ L["Flat Grid Settings"] = "Flat Grid Settings"--]] 
--[[Translation missing --]]
--[[ L["Floating Bar"] = "Floating Bar"--]] 
--[[Translation missing --]]
--[[ L["Floating Bar Anchor"] = "Floating Bar Anchor"--]] 
--[[Translation missing --]]
--[[ L["Floating Bar Position"] = "Floating Bar Position"--]] 
L["Focus"] = "Fokus"
L["Font"] = "Schriftart"
--[[Translation missing --]]
--[[ L["Font Outline"] = "Font Outline"--]] 
--[[Translation missing --]]
--[[ L["Font Settings"] = "Font Settings"--]] 
--[[Translation missing --]]
--[[ L["Font settings for icons displayed as text (Summon, Res, AFK, etc.)"] = "Font settings for icons displayed as text (Summon, Res, AFK, etc.)"--]] 
L["Font Size"] = "Schriftgröße"
--[[Translation missing --]]
--[[ L["Font used for this settings panel. Does not affect in-game frame text — use the Health Text, Name Text, and Status Text pages for those."] = "Font used for this settings panel. Does not affect in-game frame text — use the Health Text, Name Text, and Status Text pages for those."--]] 
L["For items/macros that need @cursor, @mouseover, etc. Consumes the keybind and prevents action bar use."] = "Für Gegenstände/Makros, die @cursor, @mouseover usw. benötigen. Verbraucht die Tastenbelegung und verhindert die Nutzung der Aktionsleiste."
--[[Translation missing --]]
--[[ L["For nameplates & world units. %sDoes not work with action bar binds.%s"] = "For nameplates & world units. %sDoes not work with action bar binds.%s"--]] 
--[[Translation missing --]]
--[[ L["Format"] = "Format"--]] 
L["Frame"] = "Rahmen"
L["Frame Alpha"] = "Rahmen-Deckkraft"
L["Frame Alpha (Above Threshold)"] = "Rahmen-Deckkraft (über Schwellenwert)"
L["Frame Alpha (Out of Range)"] = "Rahmen-Deckkraft (außerhalb des Bereichs)"
L["Frame Border Overlay"] = "Rahmenrand-Überlagerung"
--[[Translation missing --]]
--[[ L["Frame Count"] = "Frame Count"--]] 
L["Frame Display"] = "Rahmenanzeige"
L["Frame Growth"] = "Rahmenwachstum"
L["Frame Height"] = "Rahmenhöhe"
L["Frame Level"] = "Rahmenebene"
L["Frame Level Offset"] = "Rahmenebenenversatz"
--[[Translation missing --]]
--[[ L["Frame Modes"] = "Frame Modes"--]] 
--[[Translation missing --]]
--[[ L["Frame opacity when health is above the threshold."] = "Frame opacity when health is above the threshold."--]] 
L["Frame Padding"] = "Rahmenabstand"
L["FRAME PREVIEW"] = "RAHMEN-VORSCHAU"
L["Frame Scale"] = "Rahmenskalierung"
L["Frame Size"] = "Rahmengröße"
L["Frame Spacing"] = "Rahmenabstand"
L["Frame Strata"] = "Rahmen-Schicht"
--[[Translation missing --]]
--[[ L["Frame Style"] = "Frame Style"--]] 
--[[Translation missing --]]
--[[ L["Frame Tooltips"] = "Frame Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Frame Type"] = "Frame Type"--]] 
L["Frame Width"] = "Rahmenbreite"
--[[Translation missing --]]
--[[ L["FRAME-LEVEL EFFECTS"] = "FRAME-LEVEL EFFECTS"--]] 
--[[Translation missing --]]
--[[ L["Frames & Layout"] = "Frames & Layout"--]] 
--[[Translation missing --]]
--[[ L["Frames centered on screen."] = "Frames centered on screen."--]] 
--[[Translation missing --]]
--[[ L["Frames Grow From"] = "Frames Grow From"--]] 
--[[Translation missing --]]
--[[ L["Frames locked."] = "Frames locked."--]] 
--[[Translation missing --]]
--[[ L["Frames unlocked. Drag to move, right-click to lock."] = "Frames unlocked. Drag to move, right-click to lock."--]] 
--[[Translation missing --]]
--[[ L["Frames: %s"] = "Frames: %s"--]] 
--[[Translation missing --]]
--[[ L[ [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=] ] = [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=] ] = ""--]] 
--[[Translation missing --]]
--[[ L["FrameSort Integration"] = "FrameSort Integration"--]] 
--[[Translation missing --]]
--[[ L["Friendly Boss NPCs"] = "Friendly Boss NPCs"--]] 
--[[Translation missing --]]
--[[ L["Friendly Only"] = "Friendly Only"--]] 
--[[Translation missing --]]
--[[ L["Friends"] = "Friends"--]] 
--[[Translation missing --]]
--[[ L["Full"] = "Full"--]] 
--[[Translation missing --]]
--[[ L["Full customisation. Does not cover boss debuffs (private auras)."] = "Full customisation. Does not cover boss debuffs (private auras)."--]] 
--[[Translation missing --]]
--[[ L["Full Frame"] = "Full Frame"--]] 
--[[Translation missing --]]
--[[ L["Fully Combat Safe: Frames will update normally during combat."] = "Fully Combat Safe: Frames will update normally during combat."--]] 
L["Fury"] = "Furor"
L["G1"] = "G1"
--[[Translation missing --]]
--[[ L["Gaining Aggro Text"] = "Gaining Aggro Text"--]] 
--[[Translation missing --]]
--[[ L["Game Default"] = "Game Default"--]] 
--[[Translation missing --]]
--[[ L["Gap Between Pips"] = "Gap Between Pips"--]] 
L["General"] = "Allgemein"
L["General Import"] = "Allgemeiner Import"
--[[Translation missing --]]
--[[ L["Generate Export String"] = "Generate Export String"--]] 
L["Gets its own independent border overlay. Multiple custom borders can be visible at the same time."] = "Erhält eine eigene, unabhängige Rahmen-Überlagerung. Mehrere benutzerdefinierte Rahmen können gleichzeitig sichtbar sein."
--[[Translation missing --]]
--[[ L["Ghost"] = "Ghost"--]] 
--[[Translation missing --]]
--[[ L["Global"] = "Global"--]] 
--[[Translation missing --]]
--[[ L["Global Defaults"] = "Global Defaults"--]] 
L["Global Font Settings"] = "Globale Schriftarten Einstellungen"
L["Global Fonts"] = "Globale Schriftarten"
--[[Translation missing --]]
--[[ L["Global Keybind:"] = "Global Keybind:"--]] 
--[[Translation missing --]]
--[[ L["Glow"] = "Glow"--]] 
--[[Translation missing --]]
--[[ L["Glow (ADD)"] = "Glow (ADD)"--]] 
--[[Translation missing --]]
--[[ L["Glow Alpha"] = "Glow Alpha"--]] 
--[[Translation missing --]]
--[[ L["Glow Color"] = "Glow Color"--]] 
--[[Translation missing --]]
--[[ L["Glow Style"] = "Glow Style"--]] 
L["Go Back"] = "Zurückkehren"
--[[Translation missing --]]
--[[ L["Goes to: %s"] = "Goes to: %s"--]] 
--[[Translation missing --]]
--[[ L["Gradient"] = "Gradient"--]] 
--[[Translation missing --]]
--[[ L["Gradient Color Alpha"] = "Gradient Color Alpha"--]] 
--[[Translation missing --]]
--[[ L["Gradient Direction"] = "Gradient Direction"--]] 
--[[Translation missing --]]
--[[ L["Gradient End Colour"] = "Gradient End Colour"--]] 
--[[Translation missing --]]
--[[ L["Gradient Intensity"] = "Gradient Intensity"--]] 
--[[Translation missing --]]
--[[ L["Gradient Opacity"] = "Gradient Opacity"--]] 
--[[Translation missing --]]
--[[ L["Gradient Position"] = "Gradient Position"--]] 
--[[Translation missing --]]
--[[ L["Gradient Size"] = "Gradient Size"--]] 
--[[Translation missing --]]
--[[ L["Gradient Start Colour"] = "Gradient Start Colour"--]] 
--[[Translation missing --]]
--[[ L["Grid"] = "Grid"--]] 
--[[Translation missing --]]
--[[ L["Grid Alignment"] = "Grid Alignment"--]] 
--[[Translation missing --]]
--[[ L["Grid Layout"] = "Grid Layout"--]] 
--[[Translation missing --]]
--[[ L["Grid Size"] = "Grid Size"--]] 
L["Group"] = "Gruppe"
L["Group 1"] = "Gruppe 1"
--[[Translation missing --]]
--[[ L["Group Alignment"] = "Group Alignment"--]] 
--[[Translation missing --]]
--[[ L["Group Display Order"] = "Group Display Order"--]] 
L["Group Labels"] = "Gruppenbezeichnung"
--[[Translation missing --]]
--[[ L[ [=[Group labels are not available in Flat Grid layout.

Enable 'Use Group-Based Layout' in Frame settings
to use group labels.]=] ] = [=[Group labels are not available in Flat Grid layout.

Enable 'Use Group-Based Layout' in Frame settings
to use group labels.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Group labels are not available in Flat Grid layout.

Enable 'Use Group-Based Layout' in Frame settings
to use group labels.]=] ] = ""--]] 
--[[Translation missing --]]
--[[ L[ [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=] ] = [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=] ] = ""--]] 
--[[Translation missing --]]
--[[ L["Group Layout Settings"] = "Group Layout Settings"--]] 
--[[Translation missing --]]
--[[ L["GROUP NAME"] = "GROUP NAME"--]] 
--[[Translation missing --]]
--[[ L["Group Number"] = "Group Number"--]] 
--[[Translation missing --]]
--[[ L["Group Position"] = "Group Position"--]] 
--[[Translation missing --]]
--[[ L["Group Roster"] = "Group Roster"--]] 
L["Group Settings"] = "Gruppeneinstellungen"
--[[Translation missing --]]
--[[ L["Group Spacing"] = "Group Spacing"--]] 
--[[Translation missing --]]
--[[ L["Group Visibility"] = "Group Visibility"--]] 
--[[Translation missing --]]
--[[ L["Group X Offset"] = "Group X Offset"--]] 
--[[Translation missing --]]
--[[ L["Group Y Offset"] = "Group Y Offset"--]] 
--[[Translation missing --]]
--[[ L["Groups Grow From"] = "Groups Grow From"--]] 
--[[Translation missing --]]
--[[ L["Groups Per Column"] = "Groups Per Column"--]] 
--[[Translation missing --]]
--[[ L["Groups Per Row"] = "Groups Per Row"--]] 
--[[Translation missing --]]
--[[ L["Growth"] = "Growth"--]] 
--[[Translation missing --]]
--[[ L["GROWTH"] = "GROWTH"--]] 
--[[Translation missing --]]
--[[ L["Growth Direction"] = "Growth Direction"--]] 
--[[Translation missing --]]
--[[ L["GUI reset to default size, scale, and position."] = "GUI reset to default size, scale, and position."--]] 
L["Guided setup for configuring which buffs and debuffs appear on your frames."] = "Geführte Einrichtung für die Rahmenrand-Überlagerung, die Boss-Debuffs hervorhebt."
L["Guided setup for the frame border overlay that highlights boss debuffs."] = "Geführter Assistent zum Konfigurieren, welche Buffs und Debuffs auf deinen Einheitenrahmen angezeigt werden."
--[[Translation missing --]]
--[[ L["Guild"] = "Guild"--]] 
--[[Translation missing --]]
--[[ L["Handle Color"] = "Handle Color"--]] 
--[[Translation missing --]]
--[[ L["Handle Height"] = "Handle Height"--]] 
--[[Translation missing --]]
--[[ L["Handle is invisible until you hover over it. Fades in and out smoothly."] = "Handle is invisible until you hover over it. Fades in and out smoothly."--]] 
--[[Translation missing --]]
--[[ L["Handle Position"] = "Handle Position"--]] 
--[[Translation missing --]]
--[[ L["Handle Width"] = "Handle Width"--]] 
--[[Translation missing --]]
--[[ L["Has Aggro Text"] = "Has Aggro Text"--]] 
L[ [=[Having multiple click-casting addons enabled
may cause conflicts and unexpected behavior.

%sUse at your own risk!%s]=] ] = [=[Mehrere aktivierte Klick-Zaubern-Addons
können Konflikte und unerwartetes Verhalten verursachen.
 
%sNutzung auf eigene Gefahr!%s]=]
L[ [=[Having multiple click-casting addons enabled
may cause conflicts and unexpected behavior.

%sUse at your own risk!%s]=] ] = [=[Mehrere aktivierte Klick-Zaubern-Addons
können Konflikte und unerwartetes Verhalten verursachen.
 
%sNutzung auf eigene Gefahr!%s]=]
L["Having trouble with buffs or debuffs? Run the setup wizard for guided help."] = "Probleme mit Buffs oder Debuffs? Starte den Einrichtungsassistenten für eine geführte Einrichtung."
--[[Translation missing --]]
--[[ L["Heal Absorb"] = "Heal Absorb"--]] 
--[[Translation missing --]]
--[[ L["Heal Absorb Amount"] = "Heal Absorb Amount"--]] 
--[[Translation missing --]]
--[[ L["Heal Prediction"] = "Heal Prediction"--]] 
--[[Translation missing --]]
--[[ L["Heal Prediction Color"] = "Heal Prediction Color"--]] 
L["Healer"] = "Heiler"
L["Healers"] = "Heiler"
L["Health"] = "Leben"
L["Health Bar"] = "Lebensbalken"
L["Health Bar Alpha"] = "Deckkraft für Lebensbalken"
L["Health Bar Color"] = "Lebensbalkenfarbe"
L["Health Bar Texture"] = "Lebensbalken-Textur"
--[[Translation missing --]]
--[[ L["Health Deficit"] = "Health Deficit"--]] 
--[[Translation missing --]]
--[[ L["Health Format"] = "Health Format"--]] 
--[[Translation missing --]]
--[[ L["Health Gradient"] = "Health Gradient"--]] 
--[[Translation missing --]]
--[[ L["Health Text"] = "Health Text"--]] 
--[[Translation missing --]]
--[[ L["Health Text Alpha"] = "Health Text Alpha"--]] 
--[[Translation missing --]]
--[[ L["Health Text Anchor"] = "Health Text Anchor"--]] 
--[[Translation missing --]]
--[[ L["Health Text Color"] = "Health Text Color"--]] 
--[[Translation missing --]]
--[[ L["Health Threshold (%)"] = "Health Threshold (%)"--]] 
--[[Translation missing --]]
--[[ L["Health Threshold Fading"] = "Health Threshold Fading"--]] 
--[[Translation missing --]]
--[[ L["Health X Offset"] = "Health X Offset"--]] 
--[[Translation missing --]]
--[[ L["Health Y Offset"] = "Health Y Offset"--]] 
L["Height"] = "Höhe"
L["Height / Thickness"] = "Höhe / Dicke"
--[[Translation missing --]]
--[[ L["Here's what we'll set up:"] = "Here's what we'll set up:"--]] 
--[[Translation missing --]]
--[[ L["Hidden"] = "Hidden"--]] 
--[[Translation missing --]]
--[[ L["Hide % Symbol"] = "Hide % Symbol"--]] 
--[[Translation missing --]]
--[[ L["Hide Above (seconds)"] = "Hide Above (seconds)"--]] 
--[[Translation missing --]]
--[[ L["Hide Above Threshold"] = "Hide Above Threshold"--]] 
--[[Translation missing --]]
--[[ L["Hide Auras"] = "Hide Auras"--]] 
L["Hide Blizzard Party Frames"] = "Versteckt Blizzard Gruppen Frames"
L["Hide Blizzard Player Frame"] = "Versteckt Blizzard Player Frames"
L["Hide Blizzard Raid Frames"] = "Versteckt Blizzard  Raid Frames"
L["Hide buffs from the buff bar when they are already displayed by the Defensive Bar or Aura Designer."] = "Blende Buffs aus der Buffleiste aus, wenn sie bereits von der Verteidigungsleiste oder dem Aura Designer angezeigt werden."
--[[Translation missing --]]
--[[ L["Hide Casts Targeting You"] = "Hide Casts Targeting You"--]] 
--[[Translation missing --]]
--[[ L["Hide Cooldown Swipe"] = "Hide Cooldown Swipe"--]] 
--[[Translation missing --]]
--[[ L["Hide Drag Overlay"] = "Hide Drag Overlay"--]] 
L["Hide duplicate buffs"] = "Verstecke doppelte Buffs"
--[[Translation missing --]]
--[[ L["Hide Duration Above Threshold"] = "Hide Duration Above Threshold"--]] 
--[[Translation missing --]]
--[[ L["Hide from Main Frames"] = "Hide from Main Frames"--]] 
--[[Translation missing --]]
--[[ L["Hide from Main Frames Tooltip"] = "Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved."--]] 
--[[Translation missing --]]
--[[ L["Hide Icon (Text Only)"] = "Hide Icon (Text Only)"--]] 
--[[Translation missing --]]
--[[ L["Hide in Combat"] = "Hide in Combat"--]] 
--[[Translation missing --]]
--[[ L["Hide items when 0"] = "Hide items when 0"--]] 
--[[Translation missing --]]
--[[ L["Hide Legacy Text"] = "Hide Legacy Text"--]] 
--[[Translation missing --]]
--[[ L["Hide Mover"] = "Hide Mover"--]] 
--[[Translation missing --]]
--[[ L["Hide Out-of-Combat Casts"] = "Hide Out-of-Combat Casts"--]] 
L["Hide raid buffs from buff bar"] = "Schlachtzug-Buffs in der Buffleiste ausblenden"
L["Hide Self from Party Frames"] = "Versteckt dich von der Gruppen Frame"
L["Hide specific buffs and debuffs from your frames. Click a spell to toggle blacklisting. Blacklisted auras will not appear on buff bars or Aura Designer indicators."] = "Blende Buffs aus der Buffleiste aus, wenn sie bereits von der Verteidigungsleiste oder dem Aura Designer angezeigt werden."
--[[Translation missing --]]
--[[ L["Hide Status Icons"] = "Hide Status Icons"--]] 
--[[Translation missing --]]
--[[ L["Hide the built-in name / health / status text on unit frames so only Text Designer elements render. Used while testing — turn off to restore your existing text widgets."] = "Hide the built-in name / health / status text on unit frames so only Text Designer elements render. Used while testing — turn off to restore your existing text widgets."--]] 
--[[Translation missing --]]
--[[ L["Hide Tooltip on Mouseover"] = "Hide Tooltip on Mouseover"--]] 
--[[Translation missing --]]
--[[ L["Hide when 0"] = "Hide when 0"--]] 
--[[Translation missing --]]
--[[ L["Hides and unregisters all events on the default Blizzard party frames so they consume no performance."] = "Hides and unregisters all events on the default Blizzard party frames so they consume no performance."--]] 
--[[Translation missing --]]
--[[ L["Hides and unregisters all events on the default Blizzard raid frames so they consume no performance."] = "Hides and unregisters all events on the default Blizzard raid frames so they consume no performance."--]] 
--[[Translation missing --]]
--[[ L["Hides Blizzard frames but keeps them active for aura filtering."] = "Hides Blizzard frames but keeps them active for aura filtering."--]] 
--[[Translation missing --]]
--[[ L["Hides the default Blizzard player portrait and health bar."] = "Hides the default Blizzard player portrait and health bar."--]] 
--[[Translation missing --]]
--[[ L["Hides the handle during combat. If disabled, the handle changes color to indicate it is locked."] = "Hides the handle during combat. If disabled, the handle changes color to indicate it is locked."--]] 
--[[Translation missing --]]
--[[ L["High"] = "High"--]] 
--[[Translation missing --]]
--[[ L["High Health (100%)"] = "High Health (100%)"--]] 
--[[Translation missing --]]
--[[ L["High Threat (Yellow)"] = "High Threat (Yellow)"--]] 
--[[Translation missing --]]
--[[ L["Higher values render the bar above other elements. Frame border is at level 10."] = "Higher values render the bar above other elements. Frame border is at level 10."--]] 
--[[Translation missing --]]
--[[ L["Highest Threat (Orange)"] = "Highest Threat (Orange)"--]] 
--[[Translation missing --]]
--[[ L["Highlight"] = "Highlight"--]] 
--[[Translation missing --]]
--[[ L["Highlight Color"] = "Highlight Color"--]] 
--[[Translation missing --]]
--[[ L["Highlight Dispellable"] = "Highlight Dispellable"--]] 
--[[Translation missing --]]
--[[ L["Highlight for User"] = "Highlight for User"--]] 
--[[Translation missing --]]
--[[ L["Highlight for user to configure"] = "Highlight for user to configure"--]] 
L["Highlight Important Spells"] = "Wichtige Zauber hervorheben"
--[[Translation missing --]]
--[[ L["Highlight Settings"] = "Highlight Settings"--]] 
--[[Translation missing --]]
--[[ L["Highlight Settings (comma-separated dbKeys)"] = "Highlight Settings (comma-separated dbKeys)"--]] 
--[[Translation missing --]]
--[[ L["Highlight Style"] = "Highlight Style"--]] 
--[[Translation missing --]]
--[[ L["Highlight the bar when the enemy is casting at you."] = "Highlight the bar when the enemy is casting at you."--]] 
--[[Translation missing --]]
--[[ L["Highlighted Units"] = "Highlighted Units"--]] 
--[[Translation missing --]]
--[[ L["Highlights"] = "Highlights"--]] 
--[[Translation missing --]]
--[[ L["Highlights: %s"] = "Highlights: %s"--]] 
--[[Translation missing --]]
--[[ L["Holy Bulwark and Sacred Weapon share the same aura signature and cannot be tracked separately. Both buffs will trigger this single indicator."] = "Holy Bulwark and Sacred Weapon share the same aura signature and cannot be tracked separately. Both buffs will trigger this single indicator."--]] 
--[[Translation missing --]]
--[[ L["Horizontal"] = "Horizontal"--]] 
--[[Translation missing --]]
--[[ L["Horizontal anchors lay pips left-to-right. Left/Right anchors stack pips vertically along the frame side."] = "Horizontal anchors lay pips left-to-right. Left/Right anchors stack pips vertically along the frame side."--]] 
--[[Translation missing --]]
--[[ L["Horizontal Spacing"] = "Horizontal Spacing"--]] 
--[[Translation missing --]]
--[[ L["Horizontal: Players stack vertically, groups grow left-to-right."] = "Horizontal: Players stack vertically, groups grow left-to-right."--]] 
--[[Translation missing --]]
--[[ L["Hostile Only"] = "Hostile Only"--]] 
--[[Translation missing --]]
--[[ L["Hover Highlight"] = "Hover Highlight"--]] 
--[[Translation missing --]]
--[[ L["Hover Settings"] = "Hover Settings"--]] 
--[[Translation missing --]]
--[[ L["How it works"] = "How it works"--]] 
--[[Translation missing --]]
--[[ L["How often to check range (seconds). Lower = more responsive but higher CPU. Default: 0.5s"] = "How often to check range (seconds). Lower = more responsive but higher CPU. Default: 0.5s"--]] 
--[[Translation missing --]]
--[[ L["How would you like to configure the filters?"] = "How would you like to configure the filters?"--]] 
L["HP"] = "GP"
--[[Translation missing --]]
--[[ L["HP Deficit"] = "HP Deficit"--]] 
--[[Translation missing --]]
--[[ L["HP Percent"] = "HP Percent"--]] 
L["Hunter"] = "Jäger"
--[[Translation missing --]]
--[[ L["Hybrid"] = "Hybrid"--]] 
--[[Translation missing --]]
--[[ L["Hybrid Mode"] = "Hybrid Mode"--]] 
--[[Translation missing --]]
--[[ L["I understand, enable it"] = "I understand, enable it"--]] 
--[[Translation missing --]]
--[[ L["I, II, III..."] = "I, II, III..."--]] 
L["Icon"] = "Symbol"
--[[Translation missing --]]
--[[ L["Icon Effects"] = "Icon Effects"--]] 
--[[Translation missing --]]
--[[ L["Icon Height"] = "Icon Height"--]] 
--[[Translation missing --]]
--[[ L["Icon Offset X"] = "Icon Offset X"--]] 
--[[Translation missing --]]
--[[ L["Icon Offset Y"] = "Icon Offset Y"--]] 
--[[Translation missing --]]
--[[ L["Icon Opacity"] = "Icon Opacity"--]] 
--[[Translation missing --]]
--[[ L["Icon Position"] = "Icon Position"--]] 
--[[Translation missing --]]
--[[ L["Icon Ratio"] = "Icon Ratio"--]] 
L["Icon Size"] = "Symbolgröße"
--[[Translation missing --]]
--[[ L["Icon size, scale & border"] = "Icon size, scale & border"--]] 
--[[Translation missing --]]
--[[ L["Icon Spacing"] = "Icon Spacing"--]] 
--[[Translation missing --]]
--[[ L["Icon Style"] = "Icon Style"--]] 
--[[Translation missing --]]
--[[ L["Icon Text Settings"] = "Icon Text Settings"--]] 
--[[Translation missing --]]
--[[ L["Icon Width"] = "Icon Width"--]] 
--[[Translation missing --]]
--[[ L["Icons"] = "Icons"--]] 
L["Icons Alpha"] = "Deckkraft für Symbole"
--[[Translation missing --]]
--[[ L["Icons Per Row"] = "Icons Per Row"--]] 
--[[Translation missing --]]
--[[ L["Identity & Roster"] = "Identity & Roster"--]] 
L["Ignore"] = "Ignorieren"
--[[Translation missing --]]
--[[ L["Ignore Full Health Fade"] = "Ignore Full Health Fade"--]] 
L["Import"] = "Importieren"
L["Import All"] = "Alles importieren"
L["Import All (%d)"] = "Alles importieren (%d)"
L["Import Buffs Tab Defaults"] = "Buffs-Tab-Standardwerte importieren"
L["Import Click Casting Profile"] = "Klick-Zaubern-Profil importieren"
--[[Translation missing --]]
--[[ L["Import Current Text Settings"] = "Import Current Text Settings"--]] 
L["Import failed"] = "Import fehlgeschlagen"
L["Import from Buffs Tab"] = "Aus Buffs-Tab importiere"
L["Import Selected"] = "Auswahl importieren"
L["Import Settings"] = "Einstellungen importieren"
L["Import String"] = "Zeichenfolge importieren"
L["Import Wizard"] = "Import-Assistent"
L["Import WoW Macros"] = "WoW-Makros importieren"
L["Import your existing Buffs tab settings as defaults for all auras. Compatible settings will be applied automatically."] = "Importiere deine bestehenden Buffs-Tab-Einstellungen als Standard für alle Auren. Kompatible Einstellungen werden automatisch übernommen."
L["Import/Export"] = "Import/Export"
L["Important Spells"] = "Wichtige Zauber"
L["Important Spells Only"] = "Nur wichtige Zauber"
L["Imported Profile"] = "Importiertes Profil"
L["Imported!"] = "Importiert!"
--[[Translation missing --]]
--[[ L["In Combat Only"] = "In Combat Only"--]] 
--[[Translation missing --]]
--[[ L["In Direct mode, all active big and external defensives are shown per unit (not just one). Adjust max count and layout on the Defensive Icon page."] = "In Direct mode, all active big and external defensives are shown per unit (not just one). Adjust max count and layout on the Defensive Icon page."--]] 
--[[Translation missing --]]
--[[ L["in Hybrid or Blizzard mode."] = "in Hybrid or Blizzard mode."--]] 
--[[Translation missing --]]
--[[ L["In Range Text"] = "In Range Text"--]] 
--[[Translation missing --]]
--[[ L["Incoming Heal"] = "Incoming Heal"--]] 
--[[Translation missing --]]
--[[ L["Incoming Heal From Me Only"] = "Incoming Heal From Me Only"--]] 
--[[Translation missing --]]
--[[ L["Incompatible Bindings"] = "Incompatible Bindings"--]] 
--[[Translation missing --]]
--[[ L["Indicators"] = "Indicators"--]] 
--[[Translation missing --]]
--[[ L["Indicators & Icons"] = "Indicators & Icons"--]] 
--[[Translation missing --]]
--[[ L["INFERRED TRACKING"] = "INFERRED TRACKING"--]] 
--[[Translation missing --]]
--[[ L["Info (All)"] = "Info (All)"--]] 
--[[Translation missing --]]
--[[ L["Inherit (Frame)"] = "Inherit (Frame)"--]] 
--[[Translation missing --]]
--[[ L["Inherit (Global)"] = "Inherit (Global)"--]] 
--[[Translation missing --]]
--[[ L["Inherited value: %s"] = "Inherited value: %s"--]] 
--[[Translation missing --]]
--[[ L["In-Range / OOR Text"] = "In-Range / OOR Text"--]] 
L["Insanity"] = "Wahnsinn"
--[[Translation missing --]]
--[[ L["Inset"] = "Inset"--]] 
--[[Translation missing --]]
--[[ L["Inside (Bottom)"] = "Inside (Bottom)"--]] 
--[[Translation missing --]]
--[[ L["Inside (Top)"] = "Inside (Top)"--]] 
--[[Translation missing --]]
--[[ L["Instanced / PvP"] = "Instanced / PvP"--]] 
L["Integration"] = "Integration"
L["Integration (advanced):"] = "Integration (erweitert):"
L["Integrations"] = "Integrationen"
--[[Translation missing --]]
--[[ L["Interrupt Settings"] = "Interrupt Settings"--]] 
--[[Translation missing --]]
--[[ L["Interrupt Text"] = "Interrupt Text"--]] 
--[[Translation missing --]]
--[[ L["Interrupted Flash Duration"] = "Interrupted Flash Duration"--]] 
--[[Translation missing --]]
--[[ L["Interrupted Visual"] = "Interrupted Visual"--]] 
--[[Translation missing --]]
--[[ L["Interruptible Color"] = "Interruptible Color"--]] 
--[[Translation missing --]]
--[[ L["Interruptible First"] = "Interruptible First"--]] 
--[[Translation missing --]]
--[[ L["is secret-tracked"] = "is secret-tracked"--]] 
--[[Translation missing --]]
--[[ L["item"] = "item"--]] 
--[[Translation missing --]]
--[[ L["items"] = "items"--]] 
L["Items"] = "Gegenstände"
--[[Translation missing --]]
--[[ L["Join a raid group (2-5 players works best)"] = "Join a raid group (2-5 players works best)"--]] 
--[[Translation missing --]]
--[[ L["Just Reload"] = "Just Reload"--]] 
L["Keep Buffs"] = "Buffs behalten"
--[[Translation missing --]]
--[[ L["Keep when offline/left"] = "Keep when offline/left"--]] 
--[[Translation missing --]]
--[[ L["Keep when offline/left Tooltip"] = "Players you add yourself (drag, the role buttons, or Add Offline Player) always stay pinned. This only affects members added automatically by role: leave it on to keep them after they go offline or leave the group, or off to drop them from the set."--]] 
--[[Translation missing --]]
--[[ L["Label (optional)"] = "Label (optional)"--]] 
--[[Translation missing --]]
--[[ L["Label Color"] = "Label Color"--]] 
--[[Translation missing --]]
--[[ L["Label Format"] = "Label Format"--]] 
--[[Translation missing --]]
--[[ L["Label Name"] = "Label Name"--]] 
--[[Translation missing --]]
--[[ L["Label Position"] = "Label Position"--]] 
--[[Translation missing --]]
--[[ L["Label:"] = "Label:"--]] 
--[[Translation missing --]]
--[[ L["Language"] = "Language"--]] 
--[[Translation missing --]]
--[[ L["Last Unit"] = "Last Unit"--]] 
--[[Translation missing --]]
--[[ L["Later"] = "Later"--]] 
L["Layout"] = "Layout"
--[[Translation missing --]]
--[[ L["Layout (Direct Mode)"] = "Layout (Direct Mode)"--]] 
--[[Translation missing --]]
--[[ L["Layout Direction"] = "Layout Direction"--]] 
--[[Translation missing --]]
--[[ L["Layout Group"] = "Layout Group"--]] 
--[[Translation missing --]]
--[[ L["Layout Groups"] = "Layout Groups"--]] 
--[[Translation missing --]]
--[[ L["Layout Mode"] = "Layout Mode"--]] 
--[[Translation missing --]]
--[[ L["Layout Name"] = "Layout Name"--]] 
L["Layout:"] = "Layout:"
--[[Translation missing --]]
--[[ L["Leader Icon"] = "Leader Icon"--]] 
L["Left"] = "Links"
L["Left Click"] = "Linksklick"
--[[Translation missing --]]
--[[ L["Left Edge"] = "Left Edge"--]] 
--[[Translation missing --]]
--[[ L["Left of Health Bar"] = "Left of Health Bar"--]] 
--[[Translation missing --]]
--[[ L["Left of Owner"] = "Left of Owner"--]] 
--[[Translation missing --]]
--[[ L["Left of Party"] = "Left of Party"--]] 
--[[Translation missing --]]
--[[ L["Left of Raid"] = "Left of Raid"--]] 
--[[Translation missing --]]
--[[ L["Left to Right"] = "Left to Right"--]] 
--[[Translation missing --]]
--[[ L["Left-click to add/edit binding"] = "Left-click to add/edit binding"--]] 
--[[Translation missing --]]
--[[ L["Left-click: Bind"] = "Left-click: Bind"--]] 
--[[Translation missing --]]
--[[ L["Let Masque Control Aura Borders"] = "Let Masque Control Aura Borders"--]] 
--[[Translation missing --]]
--[[ L["Let me configure it myself"] = "Let me configure it myself"--]] 
--[[Translation missing --]]
--[[ L["Level"] = "Level"--]] 
--[[Translation missing --]]
--[[ L["Limited Options"] = "Limited Options"--]] 
--[[Translation missing --]]
--[[ L["Line"] = "Line"--]] 
--[[Translation missing --]]
--[[ L["Link: %s"] = "Link: %s"--]] 
--[[Translation missing --]]
--[[ L["Linked Settings"] = "Linked Settings"--]] 
--[[Translation missing --]]
--[[ L["List"] = "List"--]] 
--[[Translation missing --]]
--[[ L["Live Log"] = "Live Log"--]] 
--[[Translation missing --]]
--[[ L["Live Testing"] = "Live Testing"--]] 
L["Loading..."] = "Lädt..."
--[[Translation missing --]]
--[[ L["LOADOUT ASSIGNMENTS"] = "LOADOUT ASSIGNMENTS"--]] 
--[[Translation missing --]]
--[[ L["Loadout expects: %s"] = "Loadout expects: %s"--]] 
L["Lock"] = "Sperren"
--[[Translation missing --]]
--[[ L["Lock Frames"] = "Lock Frames"--]] 
--[[Translation missing --]]
--[[ L["Lock Position"] = "Lock Position"--]] 
--[[Translation missing --]]
--[[ L["Log entries: %d"] = "Log entries: %d"--]] 
--[[Translation missing --]]
--[[ L["Log Viewer"] = "Log Viewer"--]] 
--[[Translation missing --]]
--[[ L["Logged Categories"] = "Logged Categories"--]] 
--[[Translation missing --]]
--[[ L["Loop Interval (sec)"] = "Loop Interval (sec)"--]] 
L["Low"] = "Niedrig"
--[[Translation missing --]]
--[[ L["Low Health (0%)"] = "Low Health (0%)"--]] 
--[[Translation missing --]]
--[[ L["Lunar Power"] = "Lunar Power"--]] 
L["Macro Options:"] = "Makro-Optionen:"
L["Macro Text:"] = "Makrotext:"
L["Macros"] = "Makros"
--[[Translation missing --]]
--[[ L["Maelstrom"] = "Maelstrom"--]] 
L["Mage"] = "Magier"
L["Magic"] = "Magischer"
--[[Translation missing --]]
--[[ L["Major defensive cooldowns like Divine Shield, Ice Block, or Barkskin."] = "Major defensive cooldowns like Divine Shield, Ice Block, or Barkskin."--]] 
L["Make icons click-through for external click-casting addons. Not needed for DF built-in click-casting."] = "Mache Symbole durchklickbar für externe Klickzauber Addons. Nicht nötig für das eingebaute DF Klickzaubern."
--[[Translation missing --]]
--[[ L["Makes this binding work everywhere, consuming the keybind."] = "Makes this binding work everywhere, consuming the keybind."--]] 
L["Mana"] = "Mana"
--[[Translation missing --]]
--[[ L["Manage"] = "Manage"--]] 
--[[Translation missing --]]
--[[ L["Manage Profiles"] = "Manage Profiles"--]] 
L["Marching Ants"] = "Ameisenstraße"
--[[Translation missing --]]
--[[ L["Mark nicknames"] = "Mark nicknames"--]] 
L["Mark of the Wild (Druid)"] = "Mal der Wildnis (Druide)"
--[[Translation missing --]]
--[[ L["Marker style"] = "Marker style"--]] 
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = "Masque addon ist nicht installiert. Masque erlaubt es dir Buff/Debuff Symbole mit eigenen Texturen anzuzeigen. Installiere Masque von CurseForge um es zu aktivieren."
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = "Masque addon ist nicht installiert. Masque erlaubt es dir Buff/Debuff Symbole mit eigenen Texturen anzuzeigen. Installiere Masque von CurseForge um es zu aktivieren."
L["Masque Integration"] = "Masque Integration"
--[[Translation missing --]]
--[[ L["Master"] = "Master"--]] 
--[[Translation missing --]]
--[[ L["Match"] = "Match"--]] 
--[[Translation missing --]]
--[[ L["Match Frame Height"] = "Match Frame Height"--]] 
--[[Translation missing --]]
--[[ L["Match Frame Width"] = "Match Frame Width"--]] 
--[[Translation missing --]]
--[[ L["Match Health Bar Width/Height"] = "Match Health Bar Width/Height"--]] 
L["Match Owner Height"] = "Höhe an Besitzer anpassen"
L["Match Owner Width"] = "Breite an Besitzer anpassen"
--[[Translation missing --]]
--[[ L["Matched (not applied)"] = "Matched (not applied)"--]] 
--[[Translation missing --]]
--[[ L["Max Bars"] = "Max Bars"--]] 
L["Max Buffs"] = "Max. Buffs"
L["Max Debuffs"] = "Max. Debuffs"
--[[Translation missing --]]
--[[ L["Max Health"] = "Max Health"--]] 
--[[Translation missing --]]
--[[ L["Max HP"] = "Max HP"--]] 
--[[Translation missing --]]
--[[ L["Max HP Reduction %"] = "Max HP Reduction %"--]] 
--[[Translation missing --]]
--[[ L["Max Icons"] = "Max Icons"--]] 
--[[Translation missing --]]
--[[ L["Max Length (0=off)"] = "Max Length (0=off)"--]] 
--[[Translation missing --]]
--[[ L["Max Log Entries"] = "Max Log Entries"--]] 
--[[Translation missing --]]
--[[ L["Max Name Length"] = "Max Name Length"--]] 
--[[Translation missing --]]
--[[ L["Max Slots"] = "Max Slots"--]] 
--[[Translation missing --]]
--[[ L["Max Text Width"] = "Max Text Width"--]] 
L["Medium"] = "Mittel"
--[[Translation missing --]]
--[[ L["Medium Health (50%)"] = "Medium Health (50%)"--]] 
--[[Translation missing --]]
--[[ L["Melee DPS"] = "Melee DPS"--]] 
--[[Translation missing --]]
--[[ L["Members"] = "Members"--]] 
L["MEMBERS"] = "MITGLIEDER"
--[[Translation missing --]]
--[[ L["Min Stacks to Show"] = "Min Stacks to Show"--]] 
--[[Translation missing --]]
--[[ L["Minimal"] = "Minimal"--]] 
--[[Translation missing --]]
--[[ L["Minimap"] = "Minimap"--]] 
--[[Translation missing --]]
--[[ L["Minimum Log Level"] = "Minimum Log Level"--]] 
--[[Translation missing --]]
--[[ L["Missing Buff"] = "Missing Buff"--]] 
L["Missing Buff Alpha"] = "Deckkraft bei fehlendem Buff"
L["Missing Buffs"] = "Fehlende Buffs"
L["Missing Health"] = "Fehlendes Leben"
L["Missing Health Alpha"] = "Deckkraft für fehlendes Leben"
L["Missing Health Color"] = "Farbe für fehlendes Leben"
L["Missing Health Only"] = "Nur fehlendes Leben"
L["Missing Health Texture"] = "Textur für fehlendes Leben"
--[[Translation missing --]]
--[[ L["Missing Trigger"] = "Missing Trigger"--]] 
--[[Translation missing --]]
--[[ L["Mod"] = "Mod"--]] 
L["Mode"] = "Modus"
--[[Translation missing --]]
--[[ L["Modified"] = "Modified"--]] 
L["Monk"] = "Mönch"
--[[Translation missing --]]
--[[ L["Monochrome"] = "Monochrome"--]] 
--[[Translation missing --]]
--[[ L["Monochrome Outline"] = "Monochrome Outline"--]] 
--[[Translation missing --]]
--[[ L["Monochrome Thick Outline"] = "Monochrome Thick Outline"--]] 
--[[Translation missing --]]
--[[ L["Moves the glow to the opposite side (no HP side instead of max HP side)."] = "Moves the glow to the opposite side (no HP side instead of max HP side)."--]] 
--[[Translation missing --]]
--[[ L["Multi Select"] = "Multi Select"--]] 
--[[Translation missing --]]
--[[ L["Music"] = "Music"--]] 
--[[Translation missing --]]
--[[ L["My added"] = "My added"--]] 
--[[Translation missing --]]
--[[ L["My Group First"] = "My Group First"--]] 
--[[Translation missing --]]
--[[ L["My Heals"] = "My Heals"--]] 
--[[Translation missing --]]
--[[ L["My Heals Color"] = "My Heals Color"--]] 
L["My Wizards"] = "Meine Assistenten"
L["Mythic"] = "Mythisch"
--[[Translation missing --]]
--[[ L["Mythic has fixed range"] = "Mythic has fixed range"--]] 
L["Name"] = "Name"
--[[Translation missing --]]
--[[ L["Name Alpha"] = "Name Alpha"--]] 
--[[Translation missing --]]
--[[ L["Name already exists"] = "Name already exists"--]] 
--[[Translation missing --]]
--[[ L["Name Anchor"] = "Name Anchor"--]] 
--[[Translation missing --]]
--[[ L["Name Color"] = "Name Color"--]] 
--[[Translation missing --]]
--[[ L["Name precedence"] = "Name precedence"--]] 
--[[Translation missing --]]
--[[ L["Name Text"] = "Name Text"--]] 
--[[Translation missing --]]
--[[ L["Name Text Alpha"] = "Name Text Alpha"--]] 
--[[Translation missing --]]
--[[ L["Name Text Color"] = "Name Text Color"--]] 
--[[Translation missing --]]
--[[ L["Name the duplicated preset:"] = "Name the duplicated preset:"--]] 
--[[Translation missing --]]
--[[ L["Name the new preset:"] = "Name the new preset:"--]] 
--[[Translation missing --]]
--[[ L["Name X Offset"] = "Name X Offset"--]] 
--[[Translation missing --]]
--[[ L["Name Y Offset"] = "Name Y Offset"--]] 
L["Name:"] = "Name:"
--[[Translation missing --]]
--[[ L["Names on frames decided by"] = "Names on frames decided by"--]] 
--[[Translation missing --]]
--[[ L["Needs re-link"] = "Needs re-link"--]] 
L["New"] = "Neu"
--[[Translation missing --]]
--[[ L["New Binding"] = "New Binding"--]] 
L["New Feature: Frame Border Overlay"] = "Neue Funktion: Rahmenrand-Überlagerun"
--[[Translation missing --]]
--[[ L["New Option"] = "New Option"--]] 
--[[Translation missing --]]
--[[ L["New question"] = "New question"--]] 
--[[Translation missing --]]
--[[ L["Newest First"] = "Newest First"--]] 
L["Next"] = "Weiter"
--[[Translation missing --]]
--[[ L["Nickname"] = "Nickname"--]] 
--[[Translation missing --]]
--[[ L["Nicknames"] = "Nicknames"--]] 
L["No"] = "Nein"
--[[Translation missing --]]
--[[ L["No %s effects configured."] = "No %s effects configured."--]] 
--[[Translation missing --]]
--[[ L["No action selected"] = "No action selected"--]] 
--[[Translation missing --]]
--[[ L["No auto-profile is currently active or being edited."] = "No auto-profile is currently active or being edited."--]] 
--[[Translation missing --]]
--[[ L["No B.net friends found."] = "No B.net friends found."--]] 
--[[Translation missing --]]
--[[ L["No Boss Debuffs"] = "No Boss Debuffs"--]] 
--[[Translation missing --]]
--[[ L["no branch"] = "no branch"--]] 
L["No built-in wizards available yet. Check back after updates!"] = "Derzeit sind keine integrierten Assistenten verfügbar. Schau nach einem Update erneut vorbei!"
--[[Translation missing --]]
--[[ L["No changelog available."] = "No changelog available."--]] 
--[[Translation missing --]]
--[[ L["No characters found."] = "No characters found."--]] 
L["No custom wizards yet. Click 'New Wizard' to create one!"] = "Noch keine benutzerdefinierten Assistenten. Klicke auf „Neuer Assistent“, um einen zu erstellen!"
--[[Translation missing --]]
--[[ L["No data to export"] = "No data to export"--]] 
--[[Translation missing --]]
--[[ L["No default profile set"] = "No default profile set"--]] 
--[[Translation missing --]]
--[[ L["No dispel overlay is displayed."] = "No dispel overlay is displayed."--]] 
--[[Translation missing --]]
--[[ L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = ""--]] 
--[[Translation missing --]]
--[[ L["No group members found."] = "No group members found."--]] 
--[[Translation missing --]]
--[[ L["No groups yet. Click '+ Add Group' to create one."] = "No groups yet. Click '+ Add Group' to create one."--]] 
--[[Translation missing --]]
--[[ L["No item equipped"] = "No item equipped"--]] 
--[[Translation missing --]]
--[[ L["No items yet"] = "No items yet"--]] 
--[[Translation missing --]]
--[[ L[ [=[No layout groups created yet.
Click '+ Create Group' to get started.]=] ] = [=[No layout groups created yet.
Click '+ Create Group' to get started.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[No layout groups created yet.
Click '+ Create Group' to get started.]=] ] = ""--]] 
--[[Translation missing --]]
--[[ L["No layout set. Using global settings."] = "No layout set. Using global settings."--]] 
--[[Translation missing --]]
--[[ L["No loadout detected"] = "No loadout detected"--]] 
L["No macros match the current filter."] = "Keine Makros entsprechen dem aktuellen Filter."
L[ [=[No macros yet.
Click '+ New' to create one or 'Import' to import from WoW.]=] ] = [=[Noch keine Makros.
Klicke auf '+ Neu', um eines zu erstellen, oder auf 'Importieren', um aus WoW zu importieren.]=]
L[ [=[No macros yet.
Click '+ New' to create one or 'Import' to import from WoW.]=] ] = [=[Noch keine Makros.
Klicke auf '+ Neu', um eines zu erstellen, oder auf 'Importieren', um aus WoW zu importieren.]=]
--[[Translation missing --]]
--[[ L["No matching text elements. Try a different filter or click '+ Add Text Element'."] = "No matching text elements. Try a different filter or click '+ Add Text Element'."--]] 
--[[Translation missing --]]
--[[ L["No members yet"] = "No members yet"--]] 
--[[Translation missing --]]
--[[ L["No nickname rules yet. Add one above."] = "No nickname rules yet. Add one above."--]] 
--[[Translation missing --]]
--[[ L["No nicknames received yet."] = "No nicknames received yet."--]] 
--[[Translation missing --]]
--[[ L["No override matching \"%s\" on layout \"%s\"."] = "No override matching \"%s\" on layout \"%s\"."--]] 
--[[Translation missing --]]
--[[ L["No saved position to reset to."] = "No saved position to reset to."--]] 
--[[Translation missing --]]
--[[ L["No sound file selected. Choose a sound from the dropdown or enter a custom path."] = "No sound file selected. Choose a sound from the dropdown or enter a custom path."--]] 
--[[Translation missing --]]
--[[ L["No spells available for this class"] = "No spells available for this class"--]] 
--[[Translation missing --]]
--[[ L["No text elements yet. Click '+ Add Text Element' to create one."] = "No text elements yet. Click '+ Add Text Element' to create one."--]] 
--[[Translation missing --]]
--[[ L["No thanks"] = "No thanks"--]] 
L["No wizard selected. Go to 'My Wizards' tab to select or create a wizard first."] = "Kein Assistent ausgewählt. Wechsle zuerst zum Reiter „Meine Assistenten“, um einen Assistenten auszuwählen oder zu erstellen."
L["None"] = "Nichts"
--[[Translation missing --]]
--[[ L["None (no clamping)"] = "None (no clamping)"--]] 
--[[Translation missing --]]
--[[ L["None / Physical"] = "None / Physical"--]] 
--[[Translation missing --]]
--[[ L["None active (using global settings)"] = "None active (using global settings)"--]] 
--[[Translation missing --]]
--[[ L["Normal (BLEND)"] = "Normal (BLEND)"--]] 
--[[Translation missing --]]
--[[ L["Normal Dispels"] = "Normal Dispels"--]] 
--[[Translation missing --]]
--[[ L["Northern Sky Raid Tools can also show nicknames on DandersFrames frames. Choose which one decides the names shown here."] = "Northern Sky Raid Tools can also show nicknames on DandersFrames frames. Choose which one decides the names shown here."--]] 
--[[Translation missing --]]
--[[ L["Not Available on Raid Frames"] = "Not Available on Raid Frames"--]] 
--[[Translation missing --]]
--[[ L["Not Cancelable"] = "Not Cancelable"--]] 
--[[Translation missing --]]
--[[ L["Not in a raid group"] = "Not in a raid group"--]] 
--[[Translation missing --]]
--[[ L["Not Now"] = "Not Now"--]] 
--[[Translation missing --]]
--[[ L["Not Set"] = "Not Set"--]] 
--[[Translation missing --]]
--[[ L["Note: Cmd + Left Click unavailable on Mac"] = "Note: Cmd + Left Click unavailable on Mac"--]] 
L["Note: Font sizes are not changed. Adjust sizes in each element's page."] = "Notiz: Schriftgröße wird nicht geändert. Passe die Größe in den einzelnen Element Seiten an."
--[[Translation missing --]]
--[[ L["Nothing is displayed for dispellable debuffs."] = "Nothing is displayed for dispellable debuffs."--]] 
--[[Translation missing --]]
--[[ L["Notice"] = "Notice"--]] 
--[[Translation missing --]]
--[[ L["Notifications"] = "Notifications"--]] 
--[[Translation missing --]]
--[[ L["Notify me when a newer version is available"] = "Notify me when a newer version is available"--]] 
L["Off"] = "Aus"
--[[Translation missing --]]
--[[ L["Off Mode"] = "Off Mode"--]] 
--[[Translation missing --]]
--[[ L["Offline"] = "Offline"--]] 
--[[Translation missing --]]
--[[ L["Offset X"] = "Offset X"--]] 
--[[Translation missing --]]
--[[ L["Offset Y"] = "Offset Y"--]] 
--[[Translation missing --]]
--[[ L["OK"] = "OK"--]] 
--[[Translation missing --]]
--[[ L["Oldest First"] = "Oldest First"--]] 
--[[Translation missing --]]
--[[ L["Only changed settings will be saved"] = "Only changed settings will be saved"--]] 
L["Only Dispellable Debuffs"] = "Nur bannbare Debuffs"
L["Only My Buffs"] = "Nur meine Buffs"
L["Only show buffs that you cast. Applies to all buff filters."] = "Zeigt nur Buffs, die du gewirkt hast. Gilt für alle Buff-Filter."
--[[Translation missing --]]
--[[ L["Only show casts from enemies that are in combat. Filters out idle mobs casting nearby."] = "Only show casts from enemies that are in combat. Filters out idle mobs casting nearby."--]] 
--[[Translation missing --]]
--[[ L["Only Show When Tanking"] = "Only Show When Tanking"--]] 
--[[Translation missing --]]
--[[ L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = [=[Only the active layout can be edited
while auto layouts are running.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = ""--]] 
--[[Translation missing --]]
--[[ L["Only the aura on the caster can be blacklisted. The aura on the target cannot be blacklisted due to Blizzard limitations."] = "Only the aura on the caster can be blacklisted. The aura on the target cannot be blacklisted due to Blizzard limitations."--]] 
L["OOC"] = "AdK"
--[[Translation missing --]]
--[[ L["OOR"] = "OOR"--]] 
--[[Translation missing --]]
--[[ L["Open Aura Blacklist"] = "Open Aura Blacklist"--]] 
L["Open Aura Designer"] = "Aura Designer öffnen"
--[[Translation missing --]]
--[[ L["Open Cast History"] = "Open Cast History"--]] 
--[[Translation missing --]]
--[[ L["Open Edit Mode"] = "Open Edit Mode"--]] 
--[[Translation missing --]]
--[[ L["Open edit mode to preview the Blizzard dispel overlay."] = "Open edit mode to preview the Blizzard dispel overlay."--]] 
--[[Translation missing --]]
--[[ L["Open Personal Targeted Spells"] = "Open Personal Targeted Spells"--]] 
--[[Translation missing --]]
--[[ L["Open Settings"] = "Open Settings"--]] 
--[[Translation missing --]]
--[[ L["Open Settings Tab"] = "Open Settings Tab"--]] 
--[[Translation missing --]]
--[[ L["Open the Profiles tab to manage profiles"] = "Open the Profiles tab to manage profiles"--]] 
--[[Translation missing --]]
--[[ L["Open Unit Menu"] = "Open Unit Menu"--]] 
--[[Translation missing --]]
--[[ L["Open World"] = "Open World"--]] 
--[[Translation missing --]]
--[[ L["Opens tab: %s"] = "Opens tab: %s"--]] 
--[[Translation missing --]]
--[[ L["Option A"] = "Option A"--]] 
--[[Translation missing --]]
--[[ L["Option B"] = "Option B"--]] 
L["Options"] = "Optionen"
--[[Translation missing --]]
--[[ L["Options:    [S] = Link Setting    [->] = Branch    [x] = Delete"] = "Options:    [S] = Link Setting    [->] = Branch    [x] = Delete"--]] 
--[[Translation missing --]]
--[[ L["Or enter Icon ID:"] = "Or enter Icon ID:"--]] 
L["Orientation"] = "Ausrichtung"
L["Other"] = "Anderes"
L["Other (%d)"] = "Anderes (%d)"
--[[Translation missing --]]
--[[ L["Other Frames"] = "Other Frames"--]] 
--[[Translation missing --]]
--[[ L["Others' Heals"] = "Others' Heals"--]] 
--[[Translation missing --]]
--[[ L["Others' Heals Color"] = "Others' Heals Color"--]] 
--[[Translation missing --]]
--[[ L["Out of Combat"] = "Out of Combat"--]] 
L["Out of combat"] = "Außerhalb des Kampfes"
--[[Translation missing --]]
--[[ L["Out of Combat Only"] = "Out of Combat Only"--]] 
L["Out of Range"] = "Außerhalb der Reichweite"
--[[Translation missing --]]
--[[ L["Out of Range Text"] = "Out of Range Text"--]] 
L["Outline"] = "Umriss"
--[[Translation missing --]]
--[[ L["Overlapping rule"] = "Overlapping rule"--]] 
--[[Translation missing --]]
--[[ L["Overlaps with \"%s\""] = "Overlaps with \"%s\""--]] 
--[[Translation missing --]]
--[[ L["Overlaps with \"%s\" (%d-%d)"] = "Overlaps with \"%s\" (%d-%d)"--]] 
--[[Translation missing --]]
--[[ L["Overlaps with rule(s) %s. For names they share, the rule higher in the list wins."] = "Overlaps with rule(s) %s. For names they share, the rule higher in the list wins."--]] 
L["Overlay (on health bar)"] = "Überlagerung (auf Lebensbalken)"
--[[Translation missing --]]
--[[ L["Overlay Source"] = "Overlay Source"--]] 
--[[Translation missing --]]
--[[ L["Overridden"] = "Overridden"--]] 
--[[Translation missing --]]
--[[ L["Overridden by Auto Layout"] = "Overridden by Auto Layout"--]] 
--[[Translation missing --]]
--[[ L["Overridden in this layout"] = "Overridden in this layout"--]] 
--[[Translation missing --]]
--[[ L["Override Border"] = "Override Border"--]] 
--[[Translation missing --]]
--[[ L["Override Details"] = "Override Details"--]] 
--[[Translation missing --]]
--[[ L["Override the addon's display language. Auto follows your WoW client language. Translations are community-contributed and may be incomplete."] = "Override the addon's display language. Auto follows your WoW client language. Translations are community-contributed and may be incomplete."--]] 
--[[Translation missing --]]
--[[ L["Overriding inherited value"] = "Overriding inherited value"--]] 
--[[Translation missing --]]
--[[ L["Owner's Class Color"] = "Owner's Class Color"--]] 
--[[Translation missing --]]
--[[ L["Pain"] = "Pain"--]] 
L["Paladin"] = "Paladin"
--[[Translation missing --]]
--[[ L["Parentheses  (name)"] = "Parentheses  (name)"--]] 
--[[Translation missing --]]
--[[ L["Parse String"] = "Parse String"--]] 
L["Party"] = "Gruppe"
L["PARTY"] = "GRUPPE"
--[[Translation missing --]]
--[[ L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = [=[Party & Raid %s settings are synced.
Click to stop syncing.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = ""--]] 
--[[Translation missing --]]
--[[ L["Party frames are currently disabled. Changes here will apply after re-enabling Party in the General tab and reloading."] = "Party frames are currently disabled. Changes here will apply after re-enabling Party in the General tab and reloading."--]] 
--[[Translation missing --]]
--[[ L["Party frames are disabled. Enable them in General settings to use party test mode."] = "Party frames are disabled. Enable them in General settings to use party test mode."--]] 
--[[Translation missing --]]
--[[ L[ [=[Party Frames
Drag to move]=] ] = [=[Party Frames
Drag to move]=]--]] 
--[[Translation missing --]]
--[[ L["Party Position"] = "Party Position"--]] 
L["Party to Raid"] = "Gruppe zu Schlachtzug"
L["Party: %s"] = "Gruppe: %s"
L["Paste a profile string to import:"] = "Füge eine Profil-Zeichenfolge zum Importieren ein:"
L["Paste the wizard export string below:"] = "Füge unten die Export-Zeichenfolge des Assistenten ein:"
--[[Translation missing --]]
--[[ L["Pattern:"] = "Pattern:"--]] 
--[[Translation missing --]]
--[[ L["Per-aura overrides"] = "Per-aura overrides"--]] 
--[[Translation missing --]]
--[[ L["Percent"] = "Percent"--]] 
L["Percentage"] = "Prozentsatz"
--[[Translation missing --]]
--[[ L["Permanent Mover"] = "Permanent Mover"--]] 
L["Per-setting reset is not available for Aura Designer"] = "Zurücksetzen pro Einstellung ist für Aura Designer nicht verfügbar"
--[[Translation missing --]]
--[[ L["Persist (sec)"] = "Persist (sec)"--]] 
--[[Translation missing --]]
--[[ L["Personal Targeted"] = "Personal Targeted"--]] 
--[[Translation missing --]]
--[[ L["Personal Targeted Spells"] = "Personal Targeted Spells"--]] 
--[[Translation missing --]]
--[[ L["Pet Frame Settings"] = "Pet Frame Settings"--]] 
--[[Translation missing --]]
--[[ L["Pet Frames"] = "Pet Frames"--]] 
--[[Translation missing --]]
--[[ L["Pet frames are grouped together in a separate container."] = "Pet frames are grouped together in a separate container."--]] 
--[[Translation missing --]]
--[[ L["Pet frames are positioned relative to their owner's frame."] = "Pet frames are positioned relative to their owner's frame."--]] 
--[[Translation missing --]]
--[[ L["Pet Spacing"] = "Pet Spacing"--]] 
--[[Translation missing --]]
--[[ L["Phased"] = "Phased"--]] 
--[[Translation missing --]]
--[[ L["Phased Icon"] = "Phased Icon"--]] 
--[[Translation missing --]]
--[[ L["Pick a Text Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "Pick a Text Designer preset below for this layout. 'Inherit (Global)' follows your global one."--]] 
--[[Translation missing --]]
--[[ L["Pick an Aura Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "Pick an Aura Designer preset below for this layout. 'Inherit (Global)' follows your global one."--]] 
--[[Translation missing --]]
--[[ L["Picked setting: %s%s%s from tab %s%s%s"] = "Picked setting: %s%s%s from tab %s%s%s"--]] 
--[[Translation missing --]]
--[[ L["Pinned"] = "Pinned"--]] 
--[[Translation missing --]]
--[[ L["pinned"] = "pinned"--]] 
--[[Translation missing --]]
--[[ L["Pinned %d"] = "Pinned %d"--]] 
--[[Translation missing --]]
--[[ L["Pinned Frames"] = "Pinned Frames"--]] 
--[[Translation missing --]]
--[[ L["Pinned frames are a party/raid feature. Leave on to keep them hidden in arena and battlegrounds, where the constant unit churn can hurt performance. Applies to both party and raid pinned sets."] = "Pinned frames are a party/raid feature. Leave on to keep them hidden in arena and battlegrounds, where the constant unit churn can hurt performance. Applies to both party and raid pinned sets."--]] 
--[[Translation missing --]]
--[[ L["Pinned frames are based on your Party or Raid frames — choose which below. Change any setting to override it for these frames; use the reset button beside an overridden setting to revert it to the inherited value."] = "Pinned frames are based on your Party or Raid frames — choose which below. Change any setting to override it for these frames; use the reset button beside an overridden setting to revert it to the inherited value."--]] 
--[[Translation missing --]]
--[[ L["Pinned Units"] = "Pinned Units"--]] 
--[[Translation missing --]]
--[[ L["Pip Color"] = "Pip Color"--]] 
--[[Translation missing --]]
--[[ L["Pip Height"] = "Pip Height"--]] 
--[[Translation missing --]]
--[[ L["Pixel-Perfect Scaling"] = "Pixel-Perfect Scaling"--]] 
--[[Translation missing --]]
--[[ L["Place %s at %s"] = "Place %s at %s"--]] 
--[[Translation missing --]]
--[[ L["Placed"] = "Placed"--]] 
--[[Translation missing --]]
--[[ L["PLACED ON FRAME"] = "PLACED ON FRAME"--]] 
--[[Translation missing --]]
--[[ L["PLACEMENT"] = "PLACEMENT"--]] 
--[[Translation missing --]]
--[[ L["Play Once"] = "Play Once"--]] 
--[[Translation missing --]]
--[[ L["Player Dispellable"] = "Player Dispellable"--]] 
--[[Translation missing --]]
--[[ L["Player Frames"] = "Player Frames"--]] 
--[[Translation missing --]]
--[[ L["Player Range"] = "Player Range"--]] 
--[[Translation missing --]]
--[[ L["Players Grow From"] = "Players Grow From"--]] 
--[[Translation missing --]]
--[[ L["Players Per Column"] = "Players Per Column"--]] 
--[[Translation missing --]]
--[[ L["Players Per Row"] = "Players Per Row"--]] 
--[[Translation missing --]]
--[[ L["Players stack horizontally, groups grow top-to-bottom."] = "Players stack horizontally, groups grow top-to-bottom."--]] 
--[[Translation missing --]]
--[[ L["Players stack vertically, groups grow left-to-right."] = "Players stack vertically, groups grow left-to-right."--]] 
L["Please enter a profile name."] = "Bitte gib einen Profilnamen ein."
--[[Translation missing --]]
--[[ L["Please select an action!"] = "Please select an action!"--]] 
--[[Translation missing --]]
--[[ L["Poison"] = "Poison"--]] 
L["Position"] = "Position"
--[[Translation missing --]]
--[[ L["Position & anchors"] = "Position & anchors"--]] 
--[[Translation missing --]]
--[[ L["Position managed by: %s"] = "Position managed by: %s"--]] 
--[[Translation missing --]]
--[[ L["Position Overridden"] = "Position Overridden"--]] 
--[[Translation missing --]]
--[[ L["Position reset."] = "Position reset."--]] 
--[[Translation missing --]]
--[[ L["Power"] = "Power"--]] 
--[[Translation missing --]]
--[[ L["Power %"] = "Power %"--]] 
--[[Translation missing --]]
--[[ L["Power Bar Alpha"] = "Power Bar Alpha"--]] 
--[[Translation missing --]]
--[[ L["Power Deficit"] = "Power Deficit"--]] 
--[[Translation missing --]]
--[[ L["Power Type"] = "Power Type"--]] 
--[[Translation missing --]]
--[[ L["Power Type String"] = "Power Type String"--]] 
L["Power Word: Fortitude (Priest)"] = "Machtwort: Seelenstärke (Priester)"
--[[Translation missing --]]
--[[ L["Pre-configure players before they join the group"] = "Pre-configure players before they join the group"--]] 
--[[Translation missing --]]
--[[ L["Prefix"] = "Prefix"--]] 
--[[Translation missing --]]
--[[ L["Preset:"] = "Preset:"--]] 
--[[Translation missing --]]
--[[ L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = ""--]] 
--[[Translation missing --]]
--[[ L["Press Ctrl+A to select all, then Ctrl+C to copy"] = "Press Ctrl+A to select all, then Ctrl+C to copy"--]] 
--[[Translation missing --]]
--[[ L["Press Ctrl+C to copy, then Escape to close"] = "Press Ctrl+C to copy, then Escape to close"--]] 
--[[Translation missing --]]
--[[ L["Press key/click/scroll..."] = "Press key/click/scroll..."--]] 
L["Preview"] = "Vorschau"
--[[Translation missing --]]
--[[ L["Preview placeholder (visual mockup)"] = "Preview placeholder (visual mockup)"--]] 
--[[Translation missing --]]
--[[ L["Preview Scale"] = "Preview Scale"--]] 
--[[Translation missing --]]
--[[ L["Preview Sound"] = "Preview Sound"--]] 
L["Preview:"] = "Vorschau:"
L["Priest"] = "Priester"
L["Priority"] = "Priorität"
L["Priority:"] = "Priorität:"
--[[Translation missing --]]
--[[ L["Private Aura Dispel Overlay"] = "Private Aura Dispel Overlay"--]] 
--[[Translation missing --]]
--[[ L["Private Aura Dispels"] = "Private Aura Dispels"--]] 
L["Private Aura Overlay Setup"] = "Private Aura-Überlagerung Einrichtung"
--[[Translation missing --]]
--[[ L["Proc"] = "Proc"--]] 
--[[Translation missing --]]
--[[ L["Proc Start Flash"] = "Proc Start Flash"--]] 
--[[Translation missing --]]
--[[ L["Profile \"%s\" has no overrides."] = "Profile \"%s\" has no overrides."--]] 
L["Profile '%s' already exists."] = "Profil '%s' existiert bereits."
L["Profile Actions"] = "Profil Aktionen"
L["Profile imported successfully!"] = "Profil erfolgreich importiert!"
--[[Translation missing --]]
--[[ L["Profile matched to loadout"] = "Profile matched to loadout"--]] 
L["Profile Name"] = "Profilname"
L["Profile not found"] = "Profil nicht gefunden"
--[[Translation missing --]]
--[[ L["Profile Settings"] = "Profile Settings"--]] 
L["Profile:"] = "Profil:"
L["Profile: %s"] = "Profil: %s"
--[[Translation missing --]]
--[[ L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = ""--]] 
--[[Translation missing --]]
--[[ L["Profiles"] = "Profiles"--]] 
--[[Translation missing --]]
--[[ L["Pull Timer"] = "Pull Timer"--]] 
--[[Translation missing --]]
--[[ L["Pull Timer Duration"] = "Pull Timer Duration"--]] 
--[[Translation missing --]]
--[[ L["Pulsate"] = "Pulsate"--]] 
--[[Translation missing --]]
--[[ L["Pulsate Backing Frame"] = "Pulsate Backing Frame"--]] 
--[[Translation missing --]]
--[[ L["Pulsate Border"] = "Pulsate Border"--]] 
--[[Translation missing --]]
--[[ L["Pulse"] = "Pulse"--]] 
--[[Translation missing --]]
--[[ L["Pulse Animation"] = "Pulse Animation"--]] 
--[[Translation missing --]]
--[[ L["Puts an icon on the party member an enemy is about to hit, so you can react to incoming danger. It works by matching the enemy's target to your group by class, role, race, and sex."] = "Puts an icon on the party member an enemy is about to hit, so you can react to incoming danger. It works by matching the enemy's target to your group by class, role, race, and sex."--]] 
--[[Translation missing --]]
--[[ L["Question"] = "Question"--]] 
--[[Translation missing --]]
--[[ L["Question:"] = "Question:"--]] 
--[[Translation missing --]]
--[[ L["Quick Bind"] = "Quick Bind"--]] 
L["Quick Bind Mode"] = "Schnelle Tastenbelegung"
L["Quick Macro"] = "Schnellmakro"
L["Quick Macro Builder"] = "Schnellmakro-Generator"
--[[Translation missing --]]
--[[ L["QUICK PRESETS"] = "QUICK PRESETS"--]] 
--[[Translation missing --]]
--[[ L["Quick Switch CC Profile"] = "Quick Switch CC Profile"--]] 
--[[Translation missing --]]
--[[ L["Quick Switch Profile"] = "Quick Switch Profile"--]] 
--[[Translation missing --]]
--[[ L["Race"] = "Race"--]] 
--[[Translation missing --]]
--[[ L["Race / Level / Faction"] = "Race / Level / Faction"--]] 
L["Rage"] = "Wut"
L["Raid"] = "Schlachtzug"
L["RAID"] = "SCHLACHTZUG"
--[[Translation missing --]]
--[[ L["Raid Auto Layouts"] = "Raid Auto Layouts"--]] 
L["Raid Buffs"] = "Schlachtzug-Buffs"
L["Raid Debuffs"] = "Schlachtzug-Debuffs"
--[[Translation missing --]]
--[[ L["Raid frames are currently disabled. Changes here will apply after re-enabling Raid in the General tab and reloading."] = "Raid frames are currently disabled. Changes here will apply after re-enabling Raid in the General tab and reloading."--]] 
--[[Translation missing --]]
--[[ L["Raid frames are disabled. Enable them in General settings to use raid test mode."] = "Raid frames are disabled. Enable them in General settings to use raid test mode."--]] 
--[[Translation missing --]]
--[[ L["Raid frames centered."] = "Raid frames centered."--]] 
--[[Translation missing --]]
--[[ L["Raid Group Labels"] = "Raid Group Labels"--]] 
--[[Translation missing --]]
--[[ L["Raid In Combat"] = "Raid In Combat"--]] 
--[[Translation missing --]]
--[[ L["Raid Layout Mode"] = "Raid Layout Mode"--]] 
--[[Translation missing --]]
--[[ L["Raid Position"] = "Raid Position"--]] 
--[[Translation missing --]]
--[[ L["Raid position reset."] = "Raid position reset."--]] 
--[[Translation missing --]]
--[[ L["Raid Role (MT/MA)"] = "Raid Role (MT/MA)"--]] 
--[[Translation missing --]]
--[[ L["Raid Role Icon (MT/MA)"] = "Raid Role Icon (MT/MA)"--]] 
--[[Translation missing --]]
--[[ L["Raid Target Icon"] = "Raid Target Icon"--]] 
L["Raid to Party"] = "Schlachtzug zu Gruppe"
--[[Translation missing --]]
--[[ L["Raid/Party"] = "Raid/Party"--]] 
L["Raid: %s"] = "Schlachtzug: %s"
--[[Translation missing --]]
--[[ L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = ""--]] 
L["Raids"] = "Schlachtzüge"
L["Raids, battlegrounds (1-40)"] = "Schlachtzüge, Schlachtfelder (1-40)"
--[[Translation missing --]]
--[[ L["Raise strata or frame level if the overlay is hidden by frame text on short/wide frames."] = "Raise strata or frame level if the overlay is hidden by frame text on short/wide frames."--]] 
--[[Translation missing --]]
--[[ L["Raise to HIGH if boss debuff icons render behind the frame on small icon sizes."] = "Raise to HIGH if boss debuff icons render behind the frame on small icon sizes."--]] 
L["Range Check Interval"] = "Intervall für Reichweitenprüfung"
L["Range Check Spell"] = "Zauber für Reichweitenprüfung"
--[[Translation missing --]]
--[[ L["Ranged DPS"] = "Ranged DPS"--]] 
L["Ready Check"] = "Bereitschaft"
--[[Translation missing --]]
--[[ L["Ready Check Icon"] = "Ready Check Icon"--]] 
--[[Translation missing --]]
--[[ L["Ready to copy"] = "Ready to copy"--]] 
--[[Translation missing --]]
--[[ L["Rebuild the element list from your current built-in name, health, and status text. This replaces all existing Text Designer elements for this mode."] = "Rebuild the element list from your current built-in name, health, and status text. This replaces all existing Text Designer elements for this mode."--]] 
--[[Translation missing --]]
--[[ L["Received nicknames"] = "Received nicknames"--]] 
--[[Translation missing --]]
--[[ L["Received only"] = "Received only"--]] 
--[[Translation missing --]]
--[[ L["Recommended"] = "Recommended"--]] 
--[[Translation missing --]]
--[[ L["Recommended: enable 'All Debuffs' to see all relevant debuffs, especially for healers."] = "Recommended: enable 'All Debuffs' to see all relevant debuffs, especially for healers."--]] 
--[[Translation missing --]]
--[[ L["Recovered %d raid settings from interrupted auto layout editing session."] = "Recovered %d raid settings from interrupted auto layout editing session."--]] 
--[[Translation missing --]]
--[[ L["Reduced Max Health"] = "Reduced Max Health"--]] 
L["Refresh"] = "Aktualisieren"
--[[Translation missing --]]
--[[ L["Reload & Disable Blizzard Party"] = "Reload & Disable Blizzard Party"--]] 
--[[Translation missing --]]
--[[ L["Reload & Disable Blizzard Raid"] = "Reload & Disable Blizzard Raid"--]] 
--[[Translation missing --]]
--[[ L["Reload & Enable Blizzard Party"] = "Reload & Enable Blizzard Party"--]] 
--[[Translation missing --]]
--[[ L["Reload & Enable Blizzard Raid"] = "Reload & Enable Blizzard Raid"--]] 
--[[Translation missing --]]
--[[ L["Reload Later"] = "Reload Later"--]] 
--[[Translation missing --]]
--[[ L["Reload Now"] = "Reload Now"--]] 
--[[Translation missing --]]
--[[ L["Reload Required"] = "Reload Required"--]] 
L["Reload UI"] = "Neu laden"
--[[Translation missing --]]
--[[ L["Remove all bindings from the current profile."] = "Remove all bindings from the current profile."--]] 
--[[Translation missing --]]
--[[ L["Remove Offline"] = "Remove Offline"--]] 
--[[Translation missing --]]
--[[ L["Remove this pinned set? Its members and settings will be lost."] = "Remove this pinned set? Its members and settings will be lost."--]] 
L["Removes all Aura Designer overrides from this auto layout, restoring it to match your global profile."] = "Entfernt alle Aura Designer-Overrides aus diesem Auto-Layout und setzt es auf dein globales Profil zurück."
--[[Translation missing --]]
--[[ L["Removes your player frame from the DandersFrames party display."] = "Removes your player frame from the DandersFrames party display."--]] 
L["Rename"] = "Umbenennen"
--[[Translation missing --]]
--[[ L["Rename preset:"] = "Rename preset:"--]] 
--[[Translation missing --]]
--[[ L["Rendering"] = "Rendering"--]] 
--[[Translation missing --]]
--[[ L["Renders text with signed-distance-field smoothing for sharper edges at any size. Applies to None and Outline styles only (not Monochrome, Thick, or Shadow)."] = "Renders text with signed-distance-field smoothing for sharper edges at any size. Applies to None and Outline styles only (not Monochrome, Thick, or Shadow)."--]] 
L["Replace"] = "Ersetzen"
L["Replace Blizzard's color picker with the DandersFrames color picker for this addon."] = "Ersetze Blizzard's Farbauswahl mit der DandersFrames Farbauwahl für dieses Addon."
L["Replace Buffs"] = "Buffs ersetzen"
--[[Translation missing --]]
--[[ L["Request"] = "Request"--]] 
--[[Translation missing --]]
--[[ L["Res + Mass"] = "Res + Mass"--]] 
--[[Translation missing --]]
--[[ L["Res + Mass + Combat"] = "Res + Mass + Combat"--]] 
L["Reset"] = "Rücksetzen"
--[[Translation missing --]]
--[[ L["Reset %d %s settings to defaults."] = "Reset %d %s settings to defaults."--]] 
--[[Translation missing --]]
--[[ L["Reset %s settings on %s mode to defaults. Other settings are not affected."] = "Reset %s settings on %s mode to defaults. Other settings are not affected."--]] 
--[[Translation missing --]]
--[[ L["Reset %s settings to defaults. This cannot be undone."] = "Reset %s settings to defaults. This cannot be undone."--]] 
--[[Translation missing --]]
--[[ L[ [=[Reset %s settings to defaults?

%s

This cannot be undone.]=] ] = [=[Reset %s settings to defaults?

%s

This cannot be undone.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Reset %s settings to defaults?

This cannot be undone.]=] ] = [=[Reset %s settings to defaults?

This cannot be undone.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Reset %s settings to defaults?

This only affects %s settings on the current %s mode. This cannot be undone.]=] ] = [=[Reset %s settings to defaults?

This only affects %s settings on the current %s mode. This cannot be undone.]=]--]] 
--[[Translation missing --]]
--[[ L["Reset All Aura Configs"] = "Reset All Aura Configs"--]] 
L[ [=[Reset all Aura Designer settings in this auto layout to match your global profile?

This cannot be undone.]=] ] = [=[Alle Aura Designer-Einstellungen in diesem Auto-Layout auf dein globales Profil zurücksetzen?
 
Dies kann nicht rückgängig gemacht werden.]=]
L[ [=[Reset all Aura Designer settings in this auto layout to match your global profile?

This cannot be undone.]=] ] = [=[Alle Aura Designer-Einstellungen in diesem Auto-Layout auf dein globales Profil zurücksetzen?
 
Dies kann nicht rückgängig gemacht werden.]=]
--[[Translation missing --]]
--[[ L[ [=[Reset all bindings to defaults?

This will set:
• Left Click = Target Unit
• Right Click = Open Menu

%sThis cannot be undone.%s]=] ] = [=[Reset all bindings to defaults?

This will set:
• Left Click = Target Unit
• Right Click = Open Menu

%sThis cannot be undone.%s]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Reset all bindings to defaults?

This will set:
• Left Click = Target Unit
• Right Click = Open Menu

%sThis cannot be undone.%s]=] ] = ""--]] 
L["Reset All to Default"] = "Setze alle auf Standardwerte zurück"
L["Reset Aura Designer to Global"] = "Aura Designer auf global zurücksetzen"
--[[Translation missing --]]
--[[ L["Reset Border to Inherited"] = "Reset Border to Inherited"--]] 
--[[Translation missing --]]
--[[ L["Reset Colors to Default"] = "Reset Colors to Default"--]] 
--[[Translation missing --]]
--[[ L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = ""--]] 
--[[Translation missing --]]
--[[ L["Reset Page"] = "Reset Page"--]] 
L["Reset Position"] = "Position zurücksetzen"
--[[Translation missing --]]
--[[ L["Reset Position to Global"] = "Reset Position to Global"--]] 
L["Reset Profile to Defaults"] = "Profil auf Standardwerte zurücksetzen"
L["Reset to Defaults"] = "Auf Standardwerte zurücksetzen"
--[[Translation missing --]]
--[[ L["Reset to Global"] = "Reset to Global"--]] 
--[[Translation missing --]]
--[[ L["Reset to Global Order"] = "Reset to Global Order"--]] 
--[[Translation missing --]]
--[[ L["Reset to inherited value"] = "Reset to inherited value"--]] 
--[[Translation missing --]]
--[[ L["Reset: %s"] = "Reset: %s"--]] 
L["Resource Bar"] = "Ressourcenbalken"
L["Resource Bar Settings"] = "Ressourcenbalken Einstellungen"
L["Resource Colors"] = "Ressourcenfarben"
--[[Translation missing --]]
--[[ L["Rested Indicator"] = "Rested Indicator"--]] 
--[[Translation missing --]]
--[[ L["Resurrection"] = "Resurrection"--]] 
--[[Translation missing --]]
--[[ L["Resurrection Icon"] = "Resurrection Icon"--]] 
--[[Translation missing --]]
--[[ L["Resurrection Icon Tooltips"] = "Resurrection Icon Tooltips"--]] 
L["Reverse Fill"] = "Umgekehrte Füllung"
L["Reverse Fill Direction"] = "Umgekehrte Füllrichtung"
--[[Translation missing --]]
--[[ L["Reverse Order"] = "Reverse Order"--]] 
L["Reverse Overlay Fill"] = "Überlagerungsfüllung umkehren"
--[[Translation missing --]]
--[[ L["Reverse Position"] = "Reverse Position"--]] 
L["Right"] = "Rechts"
L["Right Click"] = "Rechtsklick"
--[[Translation missing --]]
--[[ L["Right Edge"] = "Right Edge"--]] 
--[[Translation missing --]]
--[[ L["Right Edge is not available in the Blizzard API."] = "Right Edge is not available in the Blizzard API."--]] 
--[[Translation missing --]]
--[[ L["Right of Health Bar"] = "Right of Health Bar"--]] 
--[[Translation missing --]]
--[[ L["Right of Owner"] = "Right of Owner"--]] 
--[[Translation missing --]]
--[[ L["Right of Party"] = "Right of Party"--]] 
--[[Translation missing --]]
--[[ L["Right of Raid"] = "Right of Raid"--]] 
--[[Translation missing --]]
--[[ L["Right to Left"] = "Right to Left"--]] 
L["Right-click"] = "Rechtsklick"
--[[Translation missing --]]
--[[ L["Right-click: Edit/View"] = "Right-click: Edit/View"--]] 
--[[Translation missing --]]
--[[ L["Ripple"] = "Ripple"--]] 
L["Rogue"] = "Schurke"
--[[Translation missing --]]
--[[ L["Role"] = "Role"--]] 
--[[Translation missing --]]
--[[ L["Role Colors"] = "Role Colors"--]] 
L["Role Icon"] = "Rollenicon"
L["Role Priority"] = "Rollenpriorität"
L["Row Spacing"] = "Reihenabstand"
L["Rows"] = "Reihen"
L["Rows Grow From"] = "Reihen wachsen von"
--[[Translation missing --]]
--[[ L["Rule #%d (%s) is higher in the list and already matches these names, so this rule never applies. Move it above #%d to use it."] = "Rule #%d (%s) is higher in the list and already matches these names, so this rule never applies. Move it above #%d to use it."--]] 
--[[Translation missing --]]
--[[ L["Rules are checked top to bottom — the first one that matches a name wins. Drag a row by its grip to change priority."] = "Rules are checked top to bottom — the first one that matches a name wins. Drag a row by its grip to change priority."--]] 
--[[Translation missing --]]
--[[ L["Run"] = "Run"--]] 
L["Run Overlay Setup Wizard"] = "Überlagerungs-Einrichtungsassistent ausführen"
--[[Translation missing --]]
--[[ L["Run Script"] = "Run Script"--]] 
L["Run Setup Wizard"] = "Einrichtungsassistent starten"
L["Runic Power"] = "Runenmacht"
--[[Translation missing --]]
--[[ L["Runtime"] = "Runtime"--]] 
L["Save"] = "speichern"
L["Save & Close"] = "speichern & schließen"
L["Save Changes"] = "Änderungen speichern"
--[[Translation missing --]]
--[[ L["Saved nicknames"] = "Saved nicknames"--]] 
--[[Translation missing --]]
--[[ L["Scale"] = "Scale"--]] 
--[[Translation missing --]]
--[[ L["Script Runner"] = "Script Runner"--]] 
--[[Translation missing --]]
--[[ L["Search fonts..."] = "Search fonts..."--]] 
--[[Translation missing --]]
--[[ L["Search sounds..."] = "Search sounds..."--]] 
--[[Translation missing --]]
--[[ L["Search spells..."] = "Search spells..."--]] 
--[[Translation missing --]]
--[[ L["Search textures..."] = "Search textures..."--]] 
L["Search..."] = "suche..."
L["Seconds"] = "Sekunden"
--[[Translation missing --]]
--[[ L["See Also:"] = "See Also:"--]] 
--[[Translation missing --]]
--[[ L["Segment Reveal"] = "Segment Reveal"--]] 
--[[Translation missing --]]
--[[ L["Select a destination"] = "Select a destination"--]] 
--[[Translation missing --]]
--[[ L["Select a spell"] = "Select a spell"--]] 
--[[Translation missing --]]
--[[ L["Select a step to edit"] = "Select a step to edit"--]] 
--[[Translation missing --]]
--[[ L["Select All Text"] = "Select All Text"--]] 
--[[Translation missing --]]
--[[ L["Select any tab"] = "Select any tab"--]] 
--[[Translation missing --]]
--[[ L["Select Class"] = "Select Class"--]] 
--[[Translation missing --]]
--[[ L["Select indicator..."] = "Select indicator..."--]] 
L["Select or create a wizard"] = "Assistent auswählen oder erstellen"
--[[Translation missing --]]
--[[ L["Select trigger for %s"] = "Select trigger for %s"--]] 
--[[Translation missing --]]
--[[ L["Select which spell to use for range checking. Auto will use your spec's default healing/friendly spell."] = "Select which spell to use for range checking. Auto will use your spec's default healing/friendly spell."--]] 
--[[Translation missing --]]
--[[ L["Select..."] = "Select..."--]] 
--[[Translation missing --]]
--[[ L["Selected: %d"] = "Selected: %d"--]] 
--[[Translation missing --]]
--[[ L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = [=[Selecting an option will disable the other addon(s)
and reload your UI.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = ""--]] 
--[[Translation missing --]]
--[[ L["Selection"] = "Selection"--]] 
--[[Translation missing --]]
--[[ L["Selection Highlight"] = "Selection Highlight"--]] 
--[[Translation missing --]]
--[[ L["Selection Settings"] = "Selection Settings"--]] 
L["Self Position"] = "Eigene Position"
--[[Translation missing --]]
--[[ L["Self-Target Color"] = "Self-Target Color"--]] 
L["Separate Melee & Ranged DPS"] = "Trenne Nahkampf & Fernkampf DPS"
--[[Translation missing --]]
--[[ L["Separate Pet Group"] = "Separate Pet Group"--]] 
--[[Translation missing --]]
--[[ L["Separator"] = "Separator"--]] 
L["Set a font and outline style, then click Apply to update ALL text elements."] = "Wähle eine Schriftart und Umrissart, dann klicke auf akzeptieren um ALLE Text Elemente zu aktualisieren."
--[[Translation missing --]]
--[[ L[ [=[Setting: %s
Current value: %s

Enter the value to set, or highlight for the user.]=] ] = [=[Setting: %s
Current value: %s

Enter the value to set, or highlight for the user.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Setting: %s
Current value: %s

What should happen when '%s' is selected?]=] ] = [=[Setting: %s
Current value: %s

What should happen when '%s' is selected?]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Setting: %s
Current value: %s

Enter the value to set, or highlight for the user.]=] ] = ""--]] 
--[[Translation missing --]]
--[[ L[ [=[Setting: %s
Current value: %s

What should happen when '%s' is selected?]=] ] = ""--]] 
L["Settings"] = "Einstellungen"
--[[Translation missing --]]
--[[ L["Settings Font"] = "Settings Font"--]] 
--[[Translation missing --]]
--[[ L["Settings Font Outline"] = "Settings Font Outline"--]] 
--[[Translation missing --]]
--[[ L["Settings on this page apply globally — changes persist across both the Party and Raid sections."] = "Settings on this page apply globally — changes persist across both the Party and Raid sections."--]] 
--[[Translation missing --]]
--[[ L["Settings Panel Appearance"] = "Settings Panel Appearance"--]] 
--[[Translation missing --]]
--[[ L["Settings to Apply"] = "Settings to Apply"--]] 
--[[Translation missing --]]
--[[ L["Setup"] = "Setup"--]] 
L["Setup Wizards"] = "Einrichtungsassistenten"
L["Shadow"] = "Schatten"
L["Shadow Color"] = "Schattenfarbe"
--[[Translation missing --]]
--[[ L["Shadow Colour"] = "Shadow Colour"--]] 
--[[Translation missing --]]
--[[ L["Shadow offset and colour are controlled in General > Global Fonts."] = "Shadow offset and colour are controlled in General > Global Fonts."--]] 
--[[Translation missing --]]
--[[ L["Shadow Offset X"] = "Shadow Offset X"--]] 
--[[Translation missing --]]
--[[ L["Shadow Offset Y"] = "Shadow Offset Y"--]] 
L["Shadow Settings"] = "Schatten Einstellungen"
--[[Translation missing --]]
--[[ L["Shadow settings are controlled in General > Global Fonts."] = "Shadow settings are controlled in General > Global Fonts."--]] 
--[[Translation missing --]]
--[[ L["Shadow Size"] = "Shadow Size"--]] 
L["Shadow X Offset"] = "Schatten X Offset"
L["Shadow Y Offset"] = "Schatten Y Offset"
L["Shaman"] = "Schamane"
--[[Translation missing --]]
--[[ L["Share now"] = "Share now"--]] 
--[[Translation missing --]]
--[[ L["Share via"] = "Share via"--]] 
--[[Translation missing --]]
--[[ L["Shared"] = "Shared"--]] 
--[[Translation missing --]]
--[[ L["Shared Border"] = "Shared Border"--]] 
--[[Translation missing --]]
--[[ L["Sharing & Sync"] = "Sharing & Sync"--]] 
--[[Translation missing --]]
--[[ L["Shields & Heals"] = "Shields & Heals"--]] 
L["Shift+Left Click"] = "Shift+Linksklick"
L["Shift+Right Click"] = "Shift+Rechtsklick"
--[[Translation missing --]]
--[[ L["Shortest Remaining"] = "Shortest Remaining"--]] 
--[[Translation missing --]]
--[[ L["Show"] = "Show"--]] 
--[[Translation missing --]]
--[[ L["Show a pulsing yellow glow around the frame."] = "Show a pulsing yellow glow around the frame."--]] 
--[[Translation missing --]]
--[[ L["Show All Roles Out of Combat"] = "Show All Roles Out of Combat"--]] 
--[[Translation missing --]]
--[[ L["Show Arrow Prefix"] = "Show Arrow Prefix"--]] 
--[[Translation missing --]]
--[[ L["Show Arrow Suffix"] = "Show Arrow Suffix"--]] 
--[[Translation missing --]]
--[[ L["Show as Text"] = "Show as Text"--]] 
--[[Translation missing --]]
--[[ L["Show Auras"] = "Show Auras"--]] 
L["Show Background"] = "Hintergrund anzeigen"
--[[Translation missing --]]
--[[ L["Show Border"] = "Show Border"--]] 
L["Show Buffs"] = "Buffs anzeigen"
--[[Translation missing --]]
--[[ L["Show Cooldown Swipe"] = "Show Cooldown Swipe"--]] 
L["Show Debuffs"] = "Debuffs anzeigen"
--[[Translation missing --]]
--[[ L["Show Dispel Icon"] = "Show Dispel Icon"--]] 
--[[Translation missing --]]
--[[ L["Show DPS"] = "Show DPS"--]] 
--[[Translation missing --]]
--[[ L["Show Duration"] = "Show Duration"--]] 
--[[Translation missing --]]
--[[ L["Show Duration Numbers"] = "Show Duration Numbers"--]] 
--[[Translation missing --]]
--[[ L["Show Duration Text"] = "Show Duration Text"--]] 
L["Show every buff with no filtering."] = "Zeigt jeden Buff ohne Filterung."
L["Show every debuff with no filtering."] = "Zeigt jeden Debuff ohne Filterung."
--[[Translation missing --]]
--[[ L["Show Expiring Border"] = "Show Expiring Border"--]] 
--[[Translation missing --]]
--[[ L["Show Expiring Tint"] = "Show Expiring Tint"--]] 
--[[Translation missing --]]
--[[ L["Show for Roles"] = "Show for Roles"--]] 
--[[Translation missing --]]
--[[ L["Show Frame Border"] = "Show Frame Border"--]] 
--[[Translation missing --]]
--[[ L["Show Gradient"] = "Show Gradient"--]] 
--[[Translation missing --]]
--[[ L["Show Group Label"] = "Show Group Label"--]] 
L["Show Healer"] = "Zeige Heiler"
--[[Translation missing --]]
--[[ L["Show Heals From"] = "Show Heals From"--]] 
--[[Translation missing --]]
--[[ L["Show health bars for player and party/raid member pets, anchored to their owner's frame. Pet frames hide when owner dies."] = "Show health bars for player and party/raid member pets, anchored to their owner's frame. Pet frames hide when owner dies."--]] 
--[[Translation missing --]]
--[[ L["Show Health Percentage"] = "Show Health Percentage"--]] 
--[[Translation missing --]]
--[[ L["Show Icon"] = "Show Icon"--]] 
--[[Translation missing --]]
--[[ L["Show in content types:"] = "Show in content types:"--]] 
--[[Translation missing --]]
--[[ L["Show in Solo Mode"] = "Show in Solo Mode"--]] 
--[[Translation missing --]]
--[[ L["Show Interrupted Visual"] = "Show Interrupted Visual"--]] 
--[[Translation missing --]]
--[[ L["Show Label"] = "Show Label"--]] 
--[[Translation missing --]]
--[[ L["Show LFG Eye for Cross-Instance"] = "Show LFG Eye for Cross-Instance"--]] 
--[[Translation missing --]]
--[[ L["Show Main Assist"] = "Show Main Assist"--]] 
--[[Translation missing --]]
--[[ L["Show Main Tank"] = "Show Main Tank"--]] 
L["Show Minimap Button"] = "Minimap Button anzeigen "
--[[Translation missing --]]
--[[ L["Show On Current Health Only"] = "Show On Current Health Only"--]] 
--[[Translation missing --]]
--[[ L["Show on Hover Only"] = "Show on Hover Only"--]] 
--[[Translation missing --]]
--[[ L["Show only friendly boss units that can be healed"] = "Show only friendly boss units that can be healed"--]] 
--[[Translation missing --]]
--[[ L["Show Overheal"] = "Show Overheal"--]] 
L["Show Overlay For"] = "Überlagerung anzeigen für"
--[[Translation missing --]]
--[[ L["Show Overshield Glow"] = "Show Overshield Glow"--]] 
--[[Translation missing --]]
--[[ L["Show Party/Raid Side Menu"] = "Show Party/Raid Side Menu"--]] 
--[[Translation missing --]]
--[[ L["Show Pets"] = "Show Pets"--]] 
--[[Translation missing --]]
--[[ L["Show rested indicators when in a rested area (inn, city)."] = "Show rested indicators when in a rested area (inn, city)."--]] 
--[[Translation missing --]]
--[[ L["Show Shadow"] = "Show Shadow"--]] 
--[[Translation missing --]]
--[[ L["Show Spell Name"] = "Show Spell Name"--]] 
--[[Translation missing --]]
--[[ L["Show Stacks"] = "Show Stacks"--]] 
--[[Translation missing --]]
--[[ L["Show Tank"] = "Show Tank"--]] 
--[[Translation missing --]]
--[[ L["Show Target Name"] = "Show Target Name"--]] 
--[[Translation missing --]]
--[[ L["Show the animated ZZZ icon on the player frame."] = "Show the animated ZZZ icon on the player frame."--]] 
L["Show the DF color picker when any addon opens a color picker."] = "Zeige DF Farbauswahl immer wenn ein Addon eine Farbauswahl öffnet."
L["Show Timer"] = "Timer anzeigen"
--[[Translation missing --]]
--[[ L["Show Untargeted Casts"] = "Show Untargeted Casts"--]] 
--[[Translation missing --]]
--[[ L["Show When Missing"] = "Show When Missing"--]] 
--[[Translation missing --]]
--[[ L["Show X Mark"] = "Show X Mark"--]] 
L["Show:"] = "Anzeigen:"
L["Shows a border ring around the entire frame when a boss debuff is active."] = "Zeigt einen Rahmenring um den gesamten Rahmen, wenn ein Boss-Debuff aktiv ist."
L["Shows a colored border/glow when a dispellable debuff is present."] = "Zeigt einen farbigen Rahmen/ein Leuchten, wenn ein bannbarer Debuff vorhanden ist."
--[[Translation missing --]]
--[[ L["Shows a glow at max health when absorb exceeds the clamp limit."] = "Shows a glow at max health when absorb exceeds the clamp limit."--]] 
--[[Translation missing --]]
--[[ L["Shows an icon when an enemy is casting a spell targeting a party/raid member."] = "Shows an icon when an enemy is casting a spell targeting a party/raid member."--]] 
--[[Translation missing --]]
--[[ L["Shows an icon when party members have a defensive cooldown active (Pain Suppression, Ironbark, etc.)."] = "Shows an icon when party members have a defensive cooldown active (Pain Suppression, Ironbark, etc.)."--]] 
--[[Translation missing --]]
--[[ L["Shows crossed swords on a party/raid member who is in combat."] = "Shows crossed swords on a party/raid member who is in combat."--]] 
--[[Translation missing --]]
--[[ L["Shows effects that reduce incoming healing (like Necrotic stacks)."] = "Shows effects that reduce incoming healing (like Necrotic stacks)."--]] 
L["Shows icon when party members are missing raid buffs."] = "Zeigt ein Symbol an, wenn Gruppenmitgliedern Schlachtzug-Buffs fehlen."
--[[Translation missing --]]
--[[ L["Shows incoming targeted spells on YOU in the center of your screen."] = "Shows incoming targeted spells on YOU in the center of your screen."--]] 
--[[Translation missing --]]
--[[ L["Shows on a friendly party/raid member carrying a battleground objective (flag, orb). Only active inside battlegrounds."] = "Shows on a friendly party/raid member carrying a battleground objective (flag, orb). Only active inside battlegrounds."--]] 
--[[Translation missing --]]
--[[ L["Shows the ping wheel & party management menu when Blizzard frames are disabled."] = "Shows the ping wheel & party management menu when Blizzard frames are disabled."--]] 
--[[Translation missing --]]
--[[ L["Shows the ping wheel & party management menu."] = "Shows the ping wheel & party management menu."--]] 
--[[Translation missing --]]
--[[ L["Sides Axis"] = "Sides Axis"--]] 
--[[Translation missing --]]
--[[ L["Sides Only"] = "Sides Only"--]] 
--[[Translation missing --]]
--[[ L["Single Select"] = "Single Select"--]] 
L["Size"] = "Größe"
L["Size & Orientation"] = "Größe & Position"
--[[Translation missing --]]
--[[ L["Size & Spacing"] = "Size & Spacing"--]] 
--[[Translation missing --]]
--[[ L["Skip for now"] = "Skip for now"--]] 
L["Skyfury (Shaman)"] = "Himmelszorn (Schamane)"
--[[Translation missing --]]
--[[ L["Smart Res:"] = "Smart Res:"--]] 
--[[Translation missing --]]
--[[ L["Smart Resurrection"] = "Smart Resurrection"--]] 
L["Smooth Bar Animation"] = "Flüssige Balkenanimation"
--[[Translation missing --]]
--[[ L["Snap to Grid"] = "Snap to Grid"--]] 
--[[Translation missing --]]
--[[ L["Snaps sizes and borders to exact pixels for crisp rendering."] = "Snaps sizes and borders to exact pixels for crisp rendering."--]] 
--[[Translation missing --]]
--[[ L["Solid"] = "Solid"--]] 
--[[Translation missing --]]
--[[ L["Solid (BLEND)"] = "Solid (BLEND)"--]] 
--[[Translation missing --]]
--[[ L["Solid Border"] = "Solid Border"--]] 
--[[Translation missing --]]
--[[ L["Solo Mode"] = "Solo Mode"--]] 
--[[Translation missing --]]
--[[ L["Solo mode %s"] = "Solo mode %s"--]] 
L["Solo Mode: Show your player frame when not in a group."] = "Solo-Modus: Zeige deinen Spielerrahmen an, wenn du nicht in einer Gruppe bist."
--[[Translation missing --]]
--[[ L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = [=[Some bindings use spells that are not available
to your current class or specialization.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = ""--]] 
L["Sort by Class (within role)"] = "Sortiere nach Klasse (innerhalb der Rolle)"
--[[Translation missing --]]
--[[ L["Sort Order"] = "Sort Order"--]] 
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = "Sortiere Gruppenmitglieder nach Rolle, Klasse und Name. Sortierreihenfolge: Eigene Position > Rolle > Klasse > Name"
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = "Sortiere Gruppenmitglieder nach Rolle, Klasse und Name. Sortierreihenfolge: Eigene Position > Rolle > Klasse > Name"
L["Sorted with Group"] = "Nach Gruppe sortiert"
L["Sorting"] = "Sortierung"
--[[Translation missing --]]
--[[ L["Sound"] = "Sound"--]] 
--[[Translation missing --]]
--[[ L["Sound Alert"] = "Sound Alert"--]] 
--[[Translation missing --]]
--[[ L["Sound Alerts"] = "Sound Alerts"--]] 
--[[Translation missing --]]
--[[ L["Sound alerts only work when you are in a group."] = "Sound alerts only work when you are in a group."--]] 
--[[Translation missing --]]
--[[ L["Sound Channel"] = "Sound Channel"--]] 
--[[Translation missing --]]
--[[ L["Sound Effects"] = "Sound Effects"--]] 
--[[Translation missing --]]
--[[ L["Sound file could not be played: %s"] = "Sound file could not be played: %s"--]] 
--[[Translation missing --]]
--[[ L["Source"] = "Source"--]] 
--[[Translation missing --]]
--[[ L["Source Mode"] = "Source Mode"--]] 
--[[Translation missing --]]
--[[ L["Spacing"] = "Spacing"--]] 
--[[Translation missing --]]
--[[ L["Spacing X"] = "Spacing X"--]] 
--[[Translation missing --]]
--[[ L["Spacing Y"] = "Spacing Y"--]] 
--[[Translation missing --]]
--[[ L["Spark"] = "Spark"--]] 
--[[Translation missing --]]
--[[ L["Spec Default"] = "Spec Default"--]] 
--[[Translation missing --]]
--[[ L["Spec:"] = "Spec:"--]] 
--[[Translation missing --]]
--[[ L["Specialization data not available."] = "Specialization data not available."--]] 
--[[Translation missing --]]
--[[ L["Spell Name"] = "Spell Name"--]] 
L["Spell:"] = "Spell:"
L["Spells"] = "Spells"
L["Spells flagged as important by Blizzard."] = "Zauber, die von Blizzard als wichtig markiert wurden."
--[[Translation missing --]]
--[[ L["Split (Mine + Others)"] = "Split (Mine + Others)"--]] 
L["Square"] = "Quadrat"
--[[Translation missing --]]
--[[ L["Stack Anchor"] = "Stack Anchor"--]] 
--[[Translation missing --]]
--[[ L["Stack Count"] = "Stack Count"--]] 
--[[Translation missing --]]
--[[ L["Stack Font"] = "Stack Font"--]] 
--[[Translation missing --]]
--[[ L["Stack Minimum"] = "Stack Minimum"--]] 
--[[Translation missing --]]
--[[ L["Stack Offset X"] = "Stack Offset X"--]] 
--[[Translation missing --]]
--[[ L["Stack Offset Y"] = "Stack Offset Y"--]] 
--[[Translation missing --]]
--[[ L["Stack Outline"] = "Stack Outline"--]] 
--[[Translation missing --]]
--[[ L["Stack Scale"] = "Stack Scale"--]] 
--[[Translation missing --]]
--[[ L["Stack Text"] = "Stack Text"--]] 
--[[Translation missing --]]
--[[ L["Stack Text Color"] = "Stack Text Color"--]] 
--[[Translation missing --]]
--[[ L["Standalone"] = "Standalone"--]] 
L["Standard Buffs are also visible on frames."] = "Standard-Buffs sind ebenfalls auf Rahmen sichtbar."
L["START"] = "START"
L["Start"] = "Start"
--[[Translation missing --]]
--[[ L["Start (Left/Top)"] = "Start (Left/Top)"--]] 
--[[Translation missing --]]
--[[ L["Start = Left/Top, End = Right/Bottom depending on direction."] = "Start = Left/Top, End = Right/Bottom depending on direction."--]] 
--[[Translation missing --]]
--[[ L["Start Delay (sec)"] = "Start Delay (sec)"--]] 
--[[Translation missing --]]
--[[ L["Start of Group"] = "Start of Group"--]] 
--[[Translation missing --]]
--[[ L[ [=[Start: Above/left of groups.
Center: Middle of the group.
End: Below/right of groups.]=] ] = [=[Start: Above/left of groups.
Center: Middle of the group.
End: Below/right of groups.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Start: Above/left of groups.
Center: Middle of the group.
End: Below/right of groups.]=] ] = ""--]] 
--[[Translation missing --]]
--[[ L["Starts with"] = "Starts with"--]] 
--[[Translation missing --]]
--[[ L["Starts with: matches any character whose name begins with this text."] = "Starts with: matches any character whose name begins with this text."--]] 
--[[Translation missing --]]
--[[ L["State Overrides"] = "State Overrides"--]] 
--[[Translation missing --]]
--[[ L["Static"] = "Static"--]] 
--[[Translation missing --]]
--[[ L["Static (No Reorder)"] = "Static (No Reorder)"--]] 
--[[Translation missing --]]
--[[ L["Status"] = "Status"--]] 
--[[Translation missing --]]
--[[ L["Status Icon Text Settings"] = "Status Icon Text Settings"--]] 
--[[Translation missing --]]
--[[ L["Status Text"] = "Status Text"--]] 
--[[Translation missing --]]
--[[ L["Status Text (Dead/Offline)"] = "Status Text (Dead/Offline)"--]] 
L["Status Text Alpha"] = "Deckkraft für Statustext"
--[[Translation missing --]]
--[[ L["Step %d of %d"] = "Step %d of %d"--]] 
--[[Translation missing --]]
--[[ L["Step 1: Click here with desired key combo"] = "Step 1: Click here with desired key combo"--]] 
--[[Translation missing --]]
--[[ L["Step 2: Select Action"] = "Step 2: Select Action"--]] 
--[[Translation missing --]]
--[[ L["Step 3: Combat Condition (optional)"] = "Step 3: Combat Condition (optional)"--]] 
--[[Translation missing --]]
--[[ L["Step Editor"] = "Step Editor"--]] 
--[[Translation missing --]]
--[[ L["Step ID"] = "Step ID"--]] 
--[[Translation missing --]]
--[[ L["Steps"] = "Steps"--]] 
--[[Translation missing --]]
--[[ L["Style"] = "Style"--]] 
--[[Translation missing --]]
--[[ L["Suffix"] = "Suffix"--]] 
--[[Translation missing --]]
--[[ L["Summary"] = "Summary"--]] 
--[[Translation missing --]]
--[[ L["Summary Step"] = "Summary Step"--]] 
L["Summon"] = "Beschwören"
--[[Translation missing --]]
--[[ L["Summon Icon"] = "Summon Icon"--]] 
--[[Translation missing --]]
--[[ L["Switched to profile: %s"] = "Switched to profile: %s"--]] 
--[[Translation missing --]]
--[[ L["Symbiotic Relationship"] = "Symbiotic Relationship"--]] 
--[[Translation missing --]]
--[[ L["Sync"] = "Sync"--]] 
--[[Translation missing --]]
--[[ L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = ""--]] 
--[[Translation missing --]]
--[[ L["Sync from WoW"] = "Sync from WoW"--]] 
L["Sync with %s"] = "Sync. mit %s"
--[[Translation missing --]]
--[[ L["Sync: %s"] = "Sync: %s"--]] 
--[[Translation missing --]]
--[[ L["Synced with %s"] = "Synced with %s"--]] 
--[[Translation missing --]]
--[[ L["Synced: %s"] = "Synced: %s"--]] 
L["Tank"] = "Tank"
--[[Translation missing --]]
--[[ L["Tanking (Red)"] = "Tanking (Red)"--]] 
--[[Translation missing --]]
--[[ L["Tanking Text"] = "Tanking Text"--]] 
--[[Translation missing --]]
--[[ L["Tanks"] = "Tanks"--]] 
--[[Translation missing --]]
--[[ L["Target Marker Icon"] = "Target Marker Icon"--]] 
--[[Translation missing --]]
--[[ L["Target Name"] = "Target Name"--]] 
--[[Translation missing --]]
--[[ L["Target Name Class Color"] = "Target Name Class Color"--]] 
--[[Translation missing --]]
--[[ L["Target on cast"] = "Target on cast"--]] 
--[[Translation missing --]]
--[[ L["Target Order"] = "Target Order"--]] 
--[[Translation missing --]]
--[[ L["Target Type:"] = "Target Type:"--]] 
--[[Translation missing --]]
--[[ L["Target Unit"] = "Target Unit"--]] 
--[[Translation missing --]]
--[[ L["Target unit when click-casting"] = "Target unit when click-casting"--]] 
--[[Translation missing --]]
--[[ L["Targeted List"] = "Targeted List"--]] 
--[[Translation missing --]]
--[[ L["Targeted List is a Party-only feature. Switch to Party mode to configure."] = "Targeted List is a Party-only feature. Switch to Party mode to configure."--]] 
--[[Translation missing --]]
--[[ L["Targeted Spell Alpha"] = "Targeted Spell Alpha"--]] 
L["Targeted Spell Click-Through"] = "Ausgewählter Zauber durchklickbar"
--[[Translation missing --]]
--[[ L["Targeted Spells"] = "Targeted Spells"--]] 
--[[Translation missing --]]
--[[ L["Targeted Spells (on frames)"] = "Targeted Spells (on frames)"--]] 
--[[Translation missing --]]
--[[ L["Targeted Spells can't tell %s apart (identical class/race/sex/role) — their casts won't show on frames."] = "Targeted Spells can't tell %s apart (identical class/race/sex/role) — their casts won't show on frames."--]] 
--[[Translation missing --]]
--[[ L["Targeted Spells guesses who an enemy is targeting from their class, role, race, and sex. Members who share all four can't be told apart and won't show an icon."] = "Targeted Spells guesses who an enemy is targeting from their class, role, race, and sex. Members who share all four can't be told apart and won't show an icon."--]] 
--[[Translation missing --]]
--[[ L["Targeted Spells is back"] = "Targeted Spells is back"--]] 
--[[Translation missing --]]
--[[ L[ [=[Targeted Spells isn't available on raid frames — too many members share the same class, role, race, and sex to tell them apart.

Personal Targeted Spells still works for casts targeting you.]=] ] = [=[Targeted Spells isn't available on raid frames — too many members share the same class, role, race, and sex to tell them apart.

Personal Targeted Spells still works for casts targeting you.]=]--]] 
--[[Translation missing --]]
--[[ L["Targeting Fallback:"] = "Targeting Fallback:"--]] 
--[[Translation missing --]]
--[[ L["Targeting: %s"] = "Targeting: %s"--]] 
L["Test"] = "Test"
--[[Translation missing --]]
--[[ L["Test Count"] = "Test Count"--]] 
L["Test Mode"] = "Testmodus"
L["Test mode disabled."] = "Testmodus deaktiviert."
L["Test mode enabled."] = "Testmodus aktiviert."
--[[Translation missing --]]
--[[ L["Test mode ended — entering combat."] = "Test mode ended — entering combat."--]] 
L["Test Mode: %s"] = "Test Mode: %s"
L["Text"] = "Text"
--[[Translation missing --]]
--[[ L["Text Alpha"] = "Text Alpha"--]] 
L["Text Color"] = "Text Color"
L["Text Colors:"] = "Text Colors:"
--[[Translation missing --]]
--[[ L["Text Designer"] = "Text Designer"--]] 
--[[Translation missing --]]
--[[ L["Text Designer is disabled"] = "Text Designer is disabled"--]] 
--[[Translation missing --]]
--[[ L["Text Designer Preset"] = "Text Designer Preset"--]] 
--[[Translation missing --]]
--[[ L["Text Elements"] = "Text Elements"--]] 
L["Text Format"] = "Text Format"
--[[Translation missing --]]
--[[ L["Text Group"] = "Text Group"--]] 
--[[Translation missing --]]
--[[ L["Text Groups"] = "Text Groups"--]] 
--[[Translation missing --]]
--[[ L["Text Position"] = "Text Position"--]] 
L["Text Scale"] = "Textgröße"
--[[Translation missing --]]
--[[ L["Texts"] = "Texts"--]] 
L["Texture"] = "Textur"
--[[Translation missing --]]
--[[ L["Texture & Colors"] = "Texture & Colors"--]] 
L["The first image shows the overlay border active on a frame. The second shows the standard boss debuff icon only."] = "Das erste Bild zeigt den aktiven Überlagerungsrand auf einem Rahmen. Das zweite zeigt nur das Standard-Boss-Debuff-Symbol."
L[ [=[The frame border overlay is rendered entirely by Blizzard and has some visual quirks that cannot be fixed:

%sOrange borders%s will appear for boss debuffs that are %snot dispellable%s. Only dispellable debuffs show the standard coloured border.

Floating %sstack count text%s may appear on the frame, separate from the icon.

The overlay is not a perfect solution and may look rough in some encounters. Enable at your own risk.]=] ] = [=[Die Rahmenrand-Überlagerung wird vollständig von Blizzard gerendert und weist einige visuelle Eigenheiten auf, die nicht behoben werden können:
 
%sOrange Rahmen%s erscheinen bei Boss-Debuffs, die %snicht bannbar%s sind. Nur bannbare Debuffs zeigen den standardmäßigen farbigen Rahmen.
 
Schwebender %sStapelanzahl-Text%s kann getrennt vom Symbol auf dem Rahmen erscheinen.
 
Die Überlagerung ist keine perfekte Lösung und kann bei manchen Encountern unsauber aussehen. Aktivierung auf eigene Gefahr.]=]
L[ [=[The frame border overlay is rendered entirely by Blizzard and has some visual quirks that cannot be fixed:

%sOrange borders%s will appear for boss debuffs that are %snot dispellable%s. Only dispellable debuffs show the standard coloured border.

Floating %sstack count text%s may appear on the frame, separate from the icon.

The overlay is not a perfect solution and may look rough in some encounters. Enable at your own risk.]=] ] = [=[Die Rahmenrand-Überlagerung wird vollständig von Blizzard gerendert und weist einige visuelle Eigenheiten auf, die nicht behoben werden können:
 
%sOrange Rahmen%s erscheinen bei Boss-Debuffs, die %snicht bannbar%s sind. Nur bannbare Debuffs zeigen den standardmäßigen farbigen Rahmen.
 
Schwebender %sStapelanzahl-Text%s kann getrennt vom Symbol auf dem Rahmen erscheinen.
 
Die Überlagerung ist keine perfekte Lösung und kann bei manchen Encountern unsauber aussehen. Aktivierung auf eigene Gefahr.]=]
--[[Translation missing --]]
--[[ L[ [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=] ] = [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=]--]] 
--[[Translation missing --]]
--[[ L["These defaults apply to all text elements that haven't been individually customized."] = "These defaults apply to all text elements that haven't been individually customized."--]] 
--[[Translation missing --]]
--[[ L["These settings apply when using 'Shadow' outline style. Use larger offsets for more dramatic shadows."] = "These settings apply when using 'Shadow' outline style. Use larger offsets for more dramatic shadows."--]] 
--[[Translation missing --]]
--[[ L["Thick Outline"] = "Thick Outline"--]] 
L["Thickness"] = "Dicke"
--[[Translation missing --]]
--[[ L["This allows normal clicking on unit frames to select targets while traveling."] = "This allows normal clicking on unit frames to select targets while traveling."--]] 
--[[Translation missing --]]
--[[ L["This Battle.net friend could not be matched after an update. Remove this rule and add them again."] = "This Battle.net friend could not be matched after an update. Remove this rule and add them again."--]] 
L[ [=[This feature adds a border around the entire unit frame when private aura boss debuffs are active.

Important: The border will appear for ALL boss debuffs, not just dispellable ones. Non-dispellable debuffs show a solid border.

The appearance of the border is controlled by Blizzard and cannot be customised — only the size can be adjusted.

Would you like to set up this feature now?]=] ] = [=[Diese Funktion fügt einen Rahmen um den gesamten Einheitenrahmen hinzu, wenn private Aura-Boss-Debuffs aktiv sind.
 
Wichtig: Der Rahmen erscheint bei ALLEN Boss-Debuffs, nicht nur bei bannbaren. Nicht bannbare Debuffs zeigen einen durchgehenden Rahmen.
 
Das Aussehen des Rahmens wird von Blizzard gesteuert und kann nicht angepasst werden — nur die Größe kann angepasst werden.
 
Möchtest du diese Funktion jetzt einrichten?]=]
L[ [=[This feature adds a border around the entire unit frame when private aura boss debuffs are active.

Important: The border will appear for ALL boss debuffs, not just dispellable ones. Non-dispellable debuffs show a solid border.

The appearance of the border is controlled by Blizzard and cannot be customised — only the size can be adjusted.

Would you like to set up this feature now?]=] ] = [=[Diese Funktion fügt einen Rahmen um den gesamten Einheitenrahmen hinzu, wenn private Aura-Boss-Debuffs aktiv sind.
 
Wichtig: Der Rahmen erscheint bei ALLEN Boss-Debuffs, nicht nur bei bannbaren. Nicht bannbare Debuffs zeigen einen durchgehenden Rahmen.
 
Das Aussehen des Rahmens wird von Blizzard gesteuert und kann nicht angepasst werden — nur die Größe kann angepasst werden.
 
Möchtest du diese Funktion jetzt einrichten?]=]
--[[Translation missing --]]
--[[ L["This includes druid flight form, but not ground mounts."] = "This includes druid flight form, but not ground mounts."--]] 
--[[Translation missing --]]
--[[ L["This is a curated list selected by Blizzard. Additional spells cannot be added as these are the only spells Blizzard has allowed. If more are permitted in the future, they will be added to this list."] = "This is a curated list selected by Blizzard. Additional spells cannot be added as these are the only spells Blizzard has allowed. If more are permitted in the future, they will be added to this list."--]] 
--[[Translation missing --]]
--[[ L["This only changes who controls names on DandersFrames frames - you can change it later in Nicknames settings."] = "This only changes who controls names on DandersFrames frames - you can change it later in Nicknames settings."--]] 
L["this option"] = "diese Option"
--[[Translation missing --]]
--[[ L["This overlay is rendered by Blizzard and has limited customisation. It is separate from the DandersFrames overlay above."] = "This overlay is rendered by Blizzard and has limited customisation. It is separate from the DandersFrames overlay above."--]] 
--[[Translation missing --]]
--[[ L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = ""--]] 
--[[Translation missing --]]
--[[ L["This setting differs from the global profile value. Click the reset button to revert."] = "This setting differs from the global profile value. Click the reset button to revert."--]] 
--[[Translation missing --]]
--[[ L["This setting is being overridden by the active auto layout profile. To change it, edit the profile in the Auto Layouts tab."] = "This setting is being overridden by the active auto layout profile. To change it, edit the profile in the Auto Layouts tab."--]] 
--[[Translation missing --]]
--[[ L["This step automatically shows a review of all the user's answers. It's always the last step."] = "This step automatically shows a review of all the user's answers. It's always the last step."--]] 
L["This warning will not appear again after confirming."] = "Diese Warnung wird nach dem Bestätigen nicht wieder angezeigt."
--[[Translation missing --]]
--[[ L["This will clear all of your custom blacklist toggles."] = "This will clear all of your custom blacklist toggles."--]] 
--[[Translation missing --]]
--[[ L["Threat %"] = "Threat %"--]] 
--[[Translation missing --]]
--[[ L["Threat & Range"] = "Threat & Range"--]] 
--[[Translation missing --]]
--[[ L["Threat Colors"] = "Threat Colors"--]] 
--[[Translation missing --]]
--[[ L["Threat on Current Target"] = "Threat on Current Target"--]] 
--[[Translation missing --]]
--[[ L["Threshold Mode"] = "Threshold Mode"--]] 
L["Time Remaining"] = "Verbleibende Zeit"
--[[Translation missing --]]
--[[ L["Timing"] = "Timing"--]] 
--[[Translation missing --]]
--[[ L["Tint"] = "Tint"--]] 
--[[Translation missing --]]
--[[ L["Tint Color"] = "Tint Color"--]] 
--[[Translation missing --]]
--[[ L["Tint Entire Bar"] = "Tint Entire Bar"--]] 
--[[Translation missing --]]
--[[ L["Tint Opacity"] = "Tint Opacity"--]] 
--[[Translation missing --]]
--[[ L["To blacklist specific auras, see the Aura Blacklist tab."] = "To blacklist specific auras, see the Aura Blacklist tab."--]] 
--[[Translation missing --]]
--[[ L[ [=[to customise
this profile's settings]=] ] = [=[to customise
this profile's settings]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[to customise
this profile's settings]=] ] = ""--]] 
--[[Translation missing --]]
--[[ L["To fix the ElvUI compatibility issue:"] = "To fix the ElvUI compatibility issue:"--]] 
--[[Translation missing --]]
--[[ L["To reposition: Unlock frames (/df unlock) and drag the mover."] = "To reposition: Unlock frames (/df unlock) and drag the mover."--]] 
--[[Translation missing --]]
--[[ L["Toggle Solo Mode"] = "Toggle Solo Mode"--]] 
--[[Translation missing --]]
--[[ L["Toggle Test Mode"] = "Toggle Test Mode"--]] 
--[[Translation missing --]]
--[[ L["Too many to show here."] = "Too many to show here."--]] 
L["Tooltips"] = "Tooltips"
L["Top"] = "Oben"
--[[Translation missing --]]
--[[ L["Top Edge"] = "Top Edge"--]] 
L["Top Left"] = "Oben links"
L["Top Right"] = "Oben rechts"
--[[Translation missing --]]
--[[ L["Top to Bottom"] = "Top to Bottom"--]] 
L["Total:"] = "Gesamt:"
--[[Translation missing --]]
--[[ L["Track Highest Duration"] = "Track Highest Duration"--]] 
--[[Translation missing --]]
--[[ L["Track Lowest Duration"] = "Track Lowest Duration"--]] 
L["Trigger"] = "Auslöser"
--[[Translation missing --]]
--[[ L["Trigger Mode"] = "Trigger Mode"--]] 
--[[Translation missing --]]
--[[ L["TRIGGERED BY"] = "TRIGGERED BY"--]] 
--[[Translation missing --]]
--[[ L["Truncate Mode"] = "Truncate Mode"--]] 
--[[Translation missing --]]
--[[ L["Truncation"] = "Truncation"--]] 
L["Type"] = "Typ"
--[[Translation missing --]]
--[[ L["Type /dfarena again to disable"] = "Type /dfarena again to disable"--]] 
L["Type:"] = "Typ:"
L["UI Scale:"] = "UI Skalierung:"
--[[Translation missing --]]
--[[ L["Unchecked categories are not logged at all. Disable noisy categories before reproducing a bug to keep the buffer focused."] = "Unchecked categories are not logged at all. Disable noisy categories before reproducing a bug to keep the buffer focused."--]] 
--[[Translation missing --]]
--[[ L["Uninterruptible Color"] = "Uninterruptible Color"--]] 
--[[Translation missing --]]
--[[ L["Unit Frame"] = "Unit Frame"--]] 
--[[Translation missing --]]
--[[ L["Unit Frame Sorting"] = "Unit Frame Sorting"--]] 
--[[Translation missing --]]
--[[ L["Unit Selection"] = "Unit Selection"--]] 
--[[Translation missing --]]
--[[ L["Units at or above this health percent are faded."] = "Units at or above this health percent are faded."--]] 
--[[Translation missing --]]
--[[ L["Units Per Row"] = "Units Per Row"--]] 
L["Unknown"] = "Unbekannt"
L["Unknown error"] = "Unbekannter Fehler"
L["Unlock"] = "Freischalten"
--[[Translation missing --]]
--[[ L["Unlock Frames"] = "Unlock Frames"--]] 
--[[Translation missing --]]
--[[ L["Unnamed"] = "Unnamed"--]] 
L["Up"] = "Hoch"
--[[Translation missing --]]
--[[ L["Usage: /df clearoverride <key|prefix|all>  (see /df overrides for keys)"] = "Usage: /df clearoverride <key|prefix|all>  (see /df overrides for keys)"--]] 
L["Use"] = "Nutze"
L["USE"] = "NUTZE"
L["Use %s"] = "Nutze %s"
--[[Translation missing --]]
--[[ L["Use %s nicknames"] = "Use %s nicknames"--]] 
L["Use /df overrides for full details in chat"] = "Nutze /df overrides für vollständige Details im Chat"
--[[Translation missing --]]
--[[ L["Use /df overrides for the full list — active layout, or Edit one to inspect it."] = "Use /df overrides for the full list — active layout, or Edit one to inspect it."--]] 
L["Use Class Color"] = "Nutze Klassenfarbe"
L["Use Current (%s)"] = "Nutze aktuelle (%s)"
--[[Translation missing --]]
--[[ L["Use Current Value"] = "Use Current Value"--]] 
L["Use Custom Colors"] = "Nutze benutzerdefinierte Farben"
--[[Translation missing --]]
--[[ L["Use Custom Pip Color"] = "Use Custom Pip Color"--]] 
L["Use DandersFrames"] = "Nutze DandersFrames"
L["Use DF Color Picker"] = "Benutze DF Farbauswahl"
L["Use DF Color Picker for All Addons"] = "Benutze DF Farbauswahl für alle Addons"
--[[Translation missing --]]
--[[ L["Use FrameSort Addon"] = "Use FrameSort Addon"--]] 
--[[Translation missing --]]
--[[ L["Use Group-Based Layout"] = "Use Group-Based Layout"--]] 
--[[Translation missing --]]
--[[ L["Use recommended defaults"] = "Use recommended defaults"--]] 
--[[Translation missing --]]
--[[ L["Use Role Color"] = "Use Role Color"--]] 
--[[Translation missing --]]
--[[ L["Use Seconds Instead of Percent"] = "Use Seconds Instead of Percent"--]] 
--[[Translation missing --]]
--[[ L["Use the + button above to add your first element."] = "Use the + button above to add your first element."--]] 
--[[Translation missing --]]
--[[ L["Uses a single border per frame. Highest priority wins."] = "Uses a single border per frame. Highest priority wins."--]] 
--[[Translation missing --]]
--[[ L["Uses cast tracking to identify spells WoW marks as secret. Only tracks your own casts."] = "Uses cast tracking to identify spells WoW marks as secret. Only tracks your own casts."--]] 
L["Uses party frame settings/position"] = "Nutze Gruppenrahmen Einstellungen/Position"
--[[Translation missing --]]
--[[ L["Using highest duration trigger"] = "Using highest duration trigger"--]] 
--[[Translation missing --]]
--[[ L["Using lowest duration trigger"] = "Using lowest duration trigger"--]] 
--[[Translation missing --]]
--[[ L["Using spec default"] = "Using spec default"--]] 
--[[Translation missing --]]
--[[ L["v%s loaded. Type %s/df%s for settings, %s/df resetgui%s if window is offscreen."] = "v%s loaded. Type %s/df%s for settings, %s/df resetgui%s if window is offscreen."--]] 
--[[Translation missing --]]
--[[ L["Valid range"] = "Valid range"--]] 
--[[Translation missing --]]
--[[ L["Value:"] = "Value:"--]] 
L["Vehicle"] = "Fahrzeug"
L["Vehicle Icon"] = "Fahrzeugsymbol"
L["Vertical"] = "Vertikal"
L["Vertical Spacing"] = "Vertikaler Abstand"
L["View Imported Macro"] = "Zeige importiertes Makro"
L["Visibility"] = "Sichtbarkeit"
L["Volume"] = "Lautstärke"
L["Warlock"] = "Hexenmeister"
--[[Translation missing --]]
--[[ L["Warn About Untrackable Duplicates"] = "Warn About Untrackable Duplicates"--]] 
--[[Translation missing --]]
--[[ L["Warnings + Errors"] = "Warnings + Errors"--]] 
L["Warrior"] = "Krieger"
L["Weight"] = "Gewicht"
--[[Translation missing --]]
--[[ L["What should '%s' do with this setting?"] = "What should '%s' do with this setting?"--]] 
L["When \"%s\" selected:"] = "Wenn \"%s\" ausgewählt ist:"
L["When auto-detect is OFF, select which raid buffs to monitor manually."] = "Wenn die automatische Erkennung deaktiviert ist, wähle die Schlachtzug-Buffs aus, die überwacht werden sollen."
--[[Translation missing --]]
--[[ L["When disabled: Click spell to open Binding Editor."] = "When disabled: Click spell to open Binding Editor."--]] 
--[[Translation missing --]]
--[[ L["When enabled, a new profile will be automatically"] = "When enabled, a new profile will be automatically"--]] 
--[[Translation missing --]]
--[[ L["When enabled, all pips use a single custom color instead of the class-specific default."] = "When enabled, all pips use a single custom color instead of the class-specific default."--]] 
--[[Translation missing --]]
--[[ L["When enabled, all role icons are shown outside of combat. The filters below only apply during combat."] = "When enabled, all role icons are shown outside of combat. The filters below only apply during combat."--]] 
--[[Translation missing --]]
--[[ L["When enabled, click-casting a spell on a frame also makes that unit your target. Individual bindings can override this in the binding editor."] = "When enabled, click-casting a spell on a frame also makes that unit your target. Individual bindings can override this in the binding editor."--]] 
L["When enabled, click-casting bindings will be"] = "Wenn aktiviert, werden Klick-Zaubern-Bindungen"
--[[Translation missing --]]
--[[ L["When enabled, click-casting bindings will be temporarily disabled while you are in a flying state."] = "When enabled, click-casting bindings will be temporarily disabled while you are in a flying state."--]] 
--[[Translation missing --]]
--[[ L["When enabled, click-casting bindings will be temporarily disabled while you are mounted or in druid flight form."] = "When enabled, click-casting bindings will be temporarily disabled while you are mounted or in druid flight form."--]] 
--[[Translation missing --]]
--[[ L["When enabled, Masque skins aura icons and borders. DF border settings will be disabled."] = "When enabled, Masque skins aura icons and borders. DF border settings will be disabled."--]] 
--[[Translation missing --]]
--[[ L["When enabled, shows incoming heals even if they would overheal."] = "When enabled, shows incoming heals even if they would overheal."--]] 
--[[Translation missing --]]
--[[ L["When enabled, the group you are in will always be displayed first."] = "When enabled, the group you are in will always be displayed first."--]] 
--[[Translation missing --]]
--[[ L["When enabled: Click spell, press key to bind instantly."] = "When enabled: Click spell, press key to bind instantly."--]] 
--[[Translation missing --]]
--[[ L["When you enter matching content, the layout's overrides are applied on top of your global settings. If no layout matches, global settings are used as-is."] = "When you enter matching content, the layout's overrides are applied on top of your global settings. If no layout matches, global settings are used as-is."--]] 
--[[Translation missing --]]
--[[ L["Which audio channel alert sounds play on. Master keeps alerts audible even with Sound Effects or Music muted."] = "Which audio channel alert sounds play on. Master keeps alerts audible even with Sound Effects or Music muted."--]] 
--[[Translation missing --]]
--[[ L["Which aura data source would you like to use?"] = "Which aura data source would you like to use?"--]] 
--[[Translation missing --]]
--[[ L["Which incoming heals the bar shows: all sources, only yours, or only from others."] = "Which incoming heals the bar shows: all sources, only yours, or only from others."--]] 
--[[Translation missing --]]
--[[ L["While editing, each setting shows its override status:"] = "While editing, each setting shows its override status:"--]] 
--[[Translation missing --]]
--[[ L["While in a raid group you can only edit the active layout. Leave the raid group to edit other layouts."] = "While in a raid group you can only edit the active layout. Leave the raid group to edit other layouts."--]] 
L["Whitelist buffs take priority for the expiring indicator."] = "Whitelist-Buffs haben Priorität für den Ablauf-Indikator."
L["WHITELISTED"] = "WHITELISTED"
--[[Translation missing --]]
--[[ L["Whole Alpha Pulse"] = "Whole Alpha Pulse"--]] 
L["Width"] = "Breite"
L["Width / Length"] = "Breite / Länge"
--[[Translation missing --]]
--[[ L["Will auto-create on switch"] = "Will auto-create on switch"--]] 
L["Will replace existing Mythic layout"] = "Ersetzt das bestehende Mythic-Layout"
--[[Translation missing --]]
--[[ L["Wipe"] = "Wipe"--]] 
L["Wizard"] = "Zauber"
L["Wizard '%s' saved!"] = "Zauber '%s' gespeichert!"
L["Wizard Builder"] = "Zauber Builder"
L["Wizard Details"] = "Zauber Details"
L["Wizard Name:"] = "Zauber Name:"
L["Works when hovering frames. Action bars work when not hovering."] = "Funktioniert beim Bewegen des Mauszeigers über Frames. Aktionsleisten funktionieren, wenn der Mauszeiger nicht darüber bewegt wird."
L["World bosses, outdoor raids (1-40)"] = "Weltenbosse, Schlachtzug im Freien (1–40)"
L[ [=[Would you like to keep standard buff icons alongside
Aura Designer, or let it fully replace them?]=] ] = "Möchtest du die Standard-Buff-Symbole neben dem Aura Designer beibehalten oder sollen sie vollständig durch diesen ersetzt werden?"
L[ [=[Would you like to keep standard buff icons alongside
Aura Designer, or let it fully replace them?]=] ] = "Möchtest du die Standard-Buff-Symbole neben dem Aura Designer beibehalten oder sollen sie vollständig durch diesen ersetzt werden?"
L["Would you like to set up your aura filters?"] = "Möchten Sie Ihre Aura-Filter einrichten?"
--[[Translation missing --]]
--[[ L["WoW 12.0.5 removed addon access to Blizzard's party-frame aura data. The Blizzard source is no longer available; DandersFrames has switched to Direct API automatically."] = "WoW 12.0.5 removed addon access to Blizzard's party-frame aura data. The Blizzard source is no longer available; DandersFrames has switched to Direct API automatically."--]] 
--[[Translation missing --]]
--[[ L["Wrap"] = "Wrap"--]] 
L["X Color"] = "X Farbe"
L["X Mark"] = "X Zeichen"
--[[Translation missing --]]
--[[ L["X Position"] = "X Position"--]] 
L["X Size"] = "X Größe "
--[[Translation missing --]]
--[[ L["Y Position"] = "Y Position"--]] 
L["Yellow=high, Orange=highest, Red=tanking."] = "Gelb = Hoch, Orange = Am höchsten, Rot = Tanking."
L["Yes"] = "Ja"
L["Yes, set it up"] = "Ja, richte es ein"
--[[Translation missing --]]
--[[ L["You are not in a guild."] = "You are not in a guild."--]] 
--[[Translation missing --]]
--[[ L["Your nickname (broadcast)"] = "Your nickname (broadcast)"--]] 
L["YOUR PROFILES"] = "DEINE PROFILE"
L["Z to A"] = " Z bis A"
--[[Translation missing --]]
--[[ L["Zoom Icon"] = "Zoom Icon"--]] 

