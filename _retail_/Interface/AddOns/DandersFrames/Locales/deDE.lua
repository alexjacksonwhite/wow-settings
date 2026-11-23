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
L["— (shared across specs)"] = "— (Für alle Spezialisierungen)"
L["— click to edit"] = "— zum bearbeiten Klicken"
L[" filter"] = "Filter"
L[" filters"] = "Filter"
L[" indicator"] = "Indikator"
L[" indicators"] = "Indikatoren"
L["⚠ Note: Click-through icons will not show tooltips."] = "⚠ Hinweis: Bei durchklickbaren Symbolen werden keine Tooltips angezeigt."
L["' profile."] = "' Profil."
L[" then "] = " dann "
L["\"%s\" will be overwritten."] = "\"%s\" wird überschrieben."
L["%"] = "%"
L["%d - %d players"] = "%d - %d Spieler"
--[[Translation missing --]]
--[[ L["%d bindings"] = "%d bindings"--]] 
L["%d binds"] = "%d Tastenbelegungen"
L["%d blacklisted"] = "%d auf der Sperrliste"
--[[Translation missing --]]
--[[ L["%d changed from default"] = "%d changed from default"--]] 
--[[Translation missing --]]
--[[ L["%d custom"] = "%d custom"--]] 
L["%d filters"] = "%d Filter"
--[[Translation missing --]]
--[[ L["%d icons, drawn from Google Material Symbols (Apache 2.0)"] = "%d icons, drawn from Google Material Symbols (Apache 2.0)"--]] 
--[[Translation missing --]]
--[[ L["%d linked"] = "%d linked"--]] 
--[[Translation missing --]]
--[[ L["%d mirrored"] = "%d mirrored"--]] 
--[[Translation missing --]]
--[[ L["%d more"] = "%d more"--]] 
--[[Translation missing --]]
--[[ L["%d more settings"] = "%d more settings"--]] 
L["%d of %d IDs"] = "%d von %d IDs"
--[[Translation missing --]]
--[[ L["%d of %d on"] = "%d of %d on"--]] 
--[[Translation missing --]]
--[[ L["%d of %d parts linked"] = "%d of %d parts linked"--]] 
--[[Translation missing --]]
--[[ L["%d of %d spells"] = "%d of %d spells"--]] 
L["%d of %d tracked"] = "%d von %d verfolgt"
L["%d overridden"] = "%d überschrieben"
L["%d override"] = "%d überschreiben"
L["%d overrides"] = "%d überschreiben"
L["%d players"] = "%d Spieler"
L["%d received"] = "%d erhalten"
L["%d rules"] = "%d Regeln"
--[[Translation missing --]]
--[[ L["%d separate"] = "%d separate"--]] 
--[[Translation missing --]]
--[[ L["%d set by the active auto layout"] = "%d set by the active auto layout"--]] 
--[[Translation missing --]]
--[[ L["%d set by this auto layout"] = "%d set by this auto layout"--]] 
--[[Translation missing --]]
--[[ L["%d settings"] = "%d settings"--]] 
--[[Translation missing --]]
--[[ L["%d settings differ from defaults"] = "%d settings differ from defaults"--]] 
--[[Translation missing --]]
--[[ L["%d spell IDs that don't exist on WoW Forever were left out of the import."] = "%d spell IDs that don't exist on WoW Forever were left out of the import."--]] 
L["%d spells"] = "%d Zauber"
--[[Translation missing --]]
--[[ L["%d spells, from your Triggers"] = "%d spells, from your Triggers"--]] 
--[[Translation missing --]]
--[[ L["%d texture files couldn't be found, so a stock texture is shown instead. Reinstall or re-enable the addon that provides them."] = "%d texture files couldn't be found, so a stock texture is shown instead. Reinstall or re-enable the addon that provides them."--]] 
L["%d%% and above"] = "%d%% und höher"
L["%d-%d players"] = "%d-%d Spieler"
L["%d-%d%%"] = "%d-%d%%"
L["%d-%ds"] = "%d-%ds"
L["%ds and above"] = "%ds und höher"
--[[Translation missing --]]
--[[ L["%s - %s half"] = "%s - %s half"--]] 
--[[Translation missing --]]
--[[ L["%s - %s quarter"] = "%s - %s quarter"--]] 
--[[Translation missing --]]
--[[ L["%s - Full ring"] = "%s - Full ring"--]] 
L["%s - Position"] = "%s – Position"
L["%s (%s only)"] = "%s (nur %s)"
L["%s (%s)"] = "%s (%s)"
L["%s (Copy)"] = "%s (Kopieren)"
L["%s (currently %s)"] = "%s (aktuelle %s)"
--[[Translation missing --]]
--[[ L["%s (Ranks %d-%d)"] = "%s (Ranks %d-%d)"--]] 
--[[Translation missing --]]
--[[ L["%s already colours the border. Only one can show — tick '%s' on one of them, or move this signal somewhere else."] = "%s already colours the border. Only one can show — tick '%s' on one of them, or move this signal somewhere else."--]] 
--[[Translation missing --]]
--[[ L["%s already colours this text. Only one can show — raise this signal's priority, or move it somewhere else."] = "%s already colours this text. Only one can show — raise this signal's priority, or move it somewhere else."--]] 
--[[Translation missing --]]
--[[ L["%s and %d more"] = "%s and %d more"--]] 
L[ [=[%s are lists of auras. You build them on this page; each display then picks the ones it wants, on its own page:

%s
%s
%s — inside a filter group

%s work differently: those categories are Blizzard's, they are fixed, and you pick them on the Debuff Bar page. Aura Designer debuff groups use the same categories.

Editing a filter changes it everywhere it is used.]=] ] = [=[%s sind Listen von Auren. Du erstellst sie auf dieser Seite; jede Anzeige wählt dann auf ihrer eigenen Seite die gewünschten Auren aus: 

%s 
%s 
%s — innerhalb einer Filtergruppe funktionieren 

%s anders: Diese Kategorien stammen von Blizzard, sind fest vorgegeben und werden auf der Seite „Debuff-Leiste“ ausgewählt. Die Debuff-Gruppen des Aura-Designers verwenden dieselben Kategorien.

Wenn du einen Filter bearbeitest, wird er überall dort geändert, wo er verwendet wird.]=]
L[ [=[%s are lists of auras. You build them on this page; each display then picks the ones it wants, on its own page:

%s
%s
%s — inside a filter group

%s work differently: those categories are Blizzard's, they are fixed, and you pick them on the Debuff Bar page. Aura Designer debuff groups use the same categories.

Editing a filter changes it everywhere it is used.]=] ] = [=[%s sind Listen von Auren. Du erstellst sie auf dieser Seite; jede Anzeige wählt dann auf ihrer eigenen Seite die gewünschten Auren aus: 

%s 
%s 
%s — innerhalb einer Filtergruppe funktionieren 

%s anders: Diese Kategorien stammen von Blizzard, sind fest vorgegeben und werden auf der Seite „Debuff-Leiste“ ausgewählt. Die Debuff-Gruppen des Aura-Designers verwenden dieselben Kategorien. 

Wenn du einen Filter bearbeitest, wird er überall dort geändert, wo er verwendet wird.]=]
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = "%s erkannt. Welches Addon für \"Klick-Zaubern\" möchtest du verwenden?"
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = "%s erkannt. Welches Addon für \"Klick-Zaubern\" möchtest du verwenden?"
--[[Translation missing --]]
--[[ L["%s hidden"] = "%s hidden"--]] 
--[[Translation missing --]]
--[[ L["%s is a mirror image of %s."] = "%s is a mirror image of %s."--]] 
--[[Translation missing --]]
--[[ L["%s linked with %s"] = "%s linked with %s"--]] 
--[[Translation missing --]]
--[[ L["%s on %s is no longer linked to %s."] = "%s on %s is no longer linked to %s."--]] 
--[[Translation missing --]]
--[[ L["%s only"] = "%s only"--]] 
L["%s or %s"] = "%s oder %s"
--[[Translation missing --]]
--[[ L["%s reset to defaults in profile %s."] = "%s reset to defaults in profile %s."--]] 
L["%s settings reset to defaults."] = "%s Einstellungen auf Standardwerte zurückgesetzt"
--[[Translation missing --]]
--[[ L["%s shown"] = "%s shown"--]] 
--[[Translation missing --]]
--[[ L["%s style: %s"] = "%s style: %s"--]] 
--[[Translation missing --]]
--[[ L["%s: %s position"] = "%s: %s position"--]] 
--[[Translation missing --]]
--[[ L["%s: %s size & style"] = "%s: %s size & style"--]] 
L["%sGlobal: 80%s %s— Setting matches global, no override stored%s"] = "%sGlobal: 80%s %s— Einstellung entspricht der globalen Einstellung, kein Override gespeichert%s"
L["%sModified%s %s— Setting differs from global. Click%s %sreset%s %sto revert.%s"] = "%sGeändert%s %s— Einstellung weicht von der globalen Einstellung ab. Klicke auf%s %sZurücksetzen%s %s, um sie zurückzusetzen.%s"
--[[Translation missing --]]
--[[ L["%s's settings for every linked part are copied to %s now."] = "%s's settings for every linked part are copied to %s now."--]] 
L["(%d found)"] = "(%d gefunden)"
L["(click header to edit)"] = "(zum Bearbeiten auf die Kopfzeile klicken)"
L["(Empty)"] = "(Leer)"
L["(Global: %s)"] = "(Global: %s)"
L["(missing)"] = "(fehlt)"
L["(none)"] = "(none)"
L["(offline)"] = "(offline)"
L["(skipped)"] = "(übersprungen)"
L["..."] = "..."
L[ [=['?

This will copy your current settings, then apply the selected import categories on top.]=] ] = [=['? 

Dadurch werden deine aktuellen Einstellungen kopiert und anschließend die ausgewählten Importkategorien darüber angewendet.]=]
L[ [=['?

This will copy your current settings, then apply the selected import categories on top.]=] ] = [=['? 

Dadurch werden deine aktuellen Einstellungen kopiert und anschließend die ausgewählten Importkategorien darüber angewendet.]=]
L["[Char]"] = "[Char]"
L["[Cus]"] = "[Ben]"
L["[Gen]"] = "[Allg]"
L["[Linked]"] = "[verknüpft]"
L["[Override]"] = "[Override]"
L["[Party]"] = "[Gruppe]"
L["[Raid]"] = "[Schlachtzug]"
L["[Unassigned]"] = "[Nicht zugewiesen]"
L["+ Add"] = "+ hinzufügen"
L["+ Add aura"] = "+ Aura hinzufügen"
L["+ Add Indicator"] = "+ Indikator hinzufügen"
L["+ Add Layout"] = "+ Layout hinzufügen"
L["+ Add Option"] = "+ Option hinzufügen"
L["+ Add Step"] = "+ Schritt hinzufügen"
L["+ Add Trigger"] = "+ Auslöser hinzufügen"
L["+ Create Group"] = "+ Gruppe erstellen"
--[[Translation missing --]]
--[[ L["+ Drop Item"] = "+ Drop Item"--]] 
--[[Translation missing --]]
--[[ L["+ Import Filter"] = "+ Import Filter"--]] 
L["+ New"] = "+ Neu"
--[[Translation missing --]]
--[[ L["+ New Buff Filter"] = "+ New Buff Filter"--]] 
L["+ New Wizard"] = "+ Neuen Zauber"
--[[Translation missing --]]
--[[ L["+%d triggers"] = "+%d triggers"--]] 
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
--[[ L[ [=[• Text Designer (Name, Health, Status & custom text)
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
• Pinned Frames]=] ] = [=[• Text Designer (Name, Health, Status & custom text)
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
• Pinned Frames]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[• Text Designer (Name, Health, Status & custom text)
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
• Pinned Frames]=] ] = [=[• Text Designer (Name, Health, Status & custom text)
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
• Pinned Frames]=]--]] 
--[[Translation missing --]]
--[[ L["0=Auto, Higher=On top of more elements"] = "0=Auto, Higher=On top of more elements"--]] 
L["1"] = "1"
L["1 = High"] = "1 = Hoch"
--[[Translation missing --]]
--[[ L["1 filter"] = "1 filter"--]] 
--[[Translation missing --]]
--[[ L["1 received"] = "1 received"--]] 
--[[Translation missing --]]
--[[ L["1 rule"] = "1 rule"--]] 
L["1. Open ElvUI config with %s/ec%s"] = "1. Öffne die ElvUI-Config mit %s/ec%s"
L["10 = Low"] = "10 = Niedrig"
--[[Translation missing --]]
--[[ L["12.1 AuraContainer factory (build, filters, capability gate)"] = "12.1 AuraContainer factory (build, filters, capability gate)"--]] 
L["2. Go to %sUnitFrames%s (left sidebar)"] = "2. Gehe zu %sUnitFrames%s (Linke Seitenleiste)"
L["20 (Fixed)"] = "20 (fixed)"
L["20 players (fixed)"] = "20 Spieler (fixed)"
--[[Translation missing --]]
--[[ L["25 icons from Google Material Symbols (Apache 2.0)"] = "25 icons from Google Material Symbols (Apache 2.0)"--]] 
--[[Translation missing --]]
--[[ L["2D Portrait"] = "2D Portrait"--]] 
L["3. Click %sGeneral%s at the top"] = " Klicke %sGeneral%s oben"
--[[Translation missing --]]
--[[ L["3D Model"] = "3D Model"--]] 
--[[Translation missing --]]
--[[ L["3D Portrait"] = "3D Portrait"--]] 
--[[Translation missing --]]
--[[ L["3D Rotation"] = "3D Rotation"--]] 
--[[Translation missing --]]
--[[ L["3D Zoom"] = "3D Zoom"--]] 
--[[Translation missing --]]
--[[ L["4. Scroll down to %sDisabled Blizzard Frames%s"] = "4. Scroll down to %sDisabled Blizzard Frames%s"--]] 
--[[Translation missing --]]
--[[ L["5. Under %sGroup Units%s, uncheck %sParty%s and %sRaid%s"] = "5. Under %sGroup Units%s, uncheck %sParty%s and %sRaid%s"--]] 
--[[Translation missing --]]
--[[ L["6. Click the reload button when prompted"] = "6. Click the reload button when prompted"--]] 
--[[Translation missing --]]
--[[ L["A bar that drains as it expires"] = "A bar that drains as it expires"--]] 
--[[Translation missing --]]
--[[ L["A condition group is empty and is being ignored."] = "A condition group is empty and is being ignored."--]] 
--[[Translation missing --]]
--[[ L["a debuff shows if it fits any ticked Show row."] = "a debuff shows if it fits any ticked Show row."--]] 
--[[Translation missing --]]
--[[ L[ [=[A few things to know:

- Party only — raid frames aren't supported.

- If two members share the same class, role, race and sex, they can't be told apart and won't show an icon (you'll be warned by name).

- This relies on Blizzard behaviour that isn't officially supported. Blizzard could change it at any time — if they do, the feature simply stops working and there's no fix. There's no guarantee it stays.]=] ] = [=[A few things to know:

- Party only — raid frames aren't supported.

- If two members share the same class, role, race and sex, they can't be told apart and won't show an icon (you'll be warned by name).

- This relies on Blizzard behaviour that isn't officially supported. Blizzard could change it at any time — if they do, the feature simply stops working and there's no fix. There's no guarantee it stays.]=]--]] 
--[[Translation missing --]]
--[[ L["A filter cannot drive this effect."] = "A filter cannot drive this effect."--]] 
--[[Translation missing --]]
--[[ L["A frame links to one other frame, so this replaces their current links."] = "A frame links to one other frame, so this replaces their current links."--]] 
--[[Translation missing --]]
--[[ L["A layout with this name already exists in %s"] = "A layout with this name already exists in %s"--]] 
--[[Translation missing --]]
--[[ L["A newer version is available (%s). Get it on CurseForge."] = "A newer version is available (%s). Get it on CurseForge."--]] 
--[[Translation missing --]]
--[[ L["A page in this category has an overridden setting."] = "A page in this category has an overridden setting."--]] 
--[[Translation missing --]]
--[[ L["A page in this category has settings the layout changes."] = "A page in this category has settings the layout changes."--]] 
--[[Translation missing --]]
--[[ L["A paladin is reminded about their own blessing, so several paladins each cover everyone. If you don't know the chosen blessing, Kings is used."] = "A paladin is reminded about their own blessing, so several paladins each cover everyone. If you don't know the chosen blessing, Kings is used."--]] 
--[[Translation missing --]]
--[[ L["a placed indicator to remove it from the frame"] = "a placed indicator to remove it from the frame"--]] 
--[[Translation missing --]]
--[[ L["a placed indicator to reposition it on the frame"] = "a placed indicator to reposition it on the frame"--]] 
--[[Translation missing --]]
--[[ L["A portrait on one frame's left sits on the other frame's right. Buffs growing right grow left. Up and down never flip, and shadows keep their direction."] = "A portrait on one frame's left sits on the other frame's right. Buffs growing right grow left. Up and down never flip, and shadows keep their direction."--]] 
L["A profile with this name already exists"] = "Ein Profil mit diesem Namen existiert bereits"
--[[Translation missing --]]
--[[ L["A resurrection is being cast on this player."] = "A resurrection is being cast on this player."--]] 
--[[Translation missing --]]
--[[ L["A ring can't place these at the end of the health fill. Shields and heal prediction fill back from the far end, heal absorbs from the start. Turn one off here if it has its own ring."] = "A ring can't place these at the end of the health fill. Shields and heal prediction fill back from the far end, heal absorbs from the start. Turn one off here if it has its own ring."--]] 
--[[Translation missing --]]
--[[ L["A ring holds at most %d bars."] = "A ring holds at most %d bars."--]] 
--[[Translation missing --]]
--[[ L["A row of icons that arranges itself as auras come and go."] = "A row of icons that arranges itself as auras come and go."--]] 
--[[Translation missing --]]
--[[ L["A short guide to filters and the displays that use them."] = "A short guide to filters and the displays that use them."--]] 
--[[Translation missing --]]
--[[ L["A small coloured square"] = "A small coloured square"--]] 
--[[Translation missing --]]
--[[ L["A small marker on the corner of the icon. It survives being shrunk better than a colour change, and it does not compete with the dispel border."] = "A small marker on the corner of the icon. It survives being shrunk better than a colour change, and it does not compete with the dispel border."--]] 
L["A to Z"] = "A bis Z"
--[[Translation missing --]]
--[[ L["A UI reload is needed"] = "A UI reload is needed"--]] 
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
--[[Translation missing --]]
--[[ L["Accepted Text"] = "Accepted Text"--]] 
L["Actions"] = "Actions"
L["active"] = "aktiv"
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
--[[ L["ADD A DEBUFF GROUP"] = "ADD A DEBUFF GROUP"--]] 
--[[Translation missing --]]
--[[ L["ADD A LAYOUT GROUP"] = "ADD A LAYOUT GROUP"--]] 
--[[Translation missing --]]
--[[ L["Add a nickname"] = "Add a nickname"--]] 
--[[Translation missing --]]
--[[ L["ADD AN INDICATOR"] = "ADD AN INDICATOR"--]] 
--[[Translation missing --]]
--[[ L["Add aura"] = "Add aura"--]] 
--[[Translation missing --]]
--[[ L["Add Bar"] = "Add Bar"--]] 
--[[Translation missing --]]
--[[ L["Add Color Stop"] = "Add Color Stop"--]] 
--[[Translation missing --]]
--[[ L["Add Filter"] = "Add Filter"--]] 
--[[Translation missing --]]
--[[ L["Add from"] = "Add from"--]] 
--[[Translation missing --]]
--[[ L["Add from a Filter"] = "Add from a Filter"--]] 
--[[Translation missing --]]
--[[ L["Add from a Spell"] = "Add from a Spell"--]] 
--[[Translation missing --]]
--[[ L["Add from Database"] = "Add from Database"--]] 
--[[Translation missing --]]
--[[ L["Add from:"] = "Add from:"--]] 
--[[Translation missing --]]
--[[ L["Add Group"] = "Add Group"--]] 
--[[Translation missing --]]
--[[ L["Add Indicator"] = "Add Indicator"--]] 
--[[Translation missing --]]
--[[ L["Add Item"] = "Add Item"--]] 
L["Add Layout"] = "Layout hinzufügen"
L["Add New Binding"] = "Tastenbelegung hinzufügen"
--[[Translation missing --]]
--[[ L["Add Nickname"] = "Add Nickname"--]] 
L["Add Offline Player"] = "Offline-Player hinzufügen"
L[ [=[Add players from the roster
or use quick add buttons]=] ] = "Füge Spieler aus dem  Raid/Gruppe hinzu oder nutze die Schnellauswahl-Schaltflächen"
L[ [=[Add players from the roster
or use quick add buttons]=] ] = "Füge Spieler aus dem Raid/Gruppe hinzu oder nutze die Schnellauswahl-Schaltflächen"
--[[Translation missing --]]
--[[ L["Add players here to watch only them."] = "Add players here to watch only them."--]] 
--[[Translation missing --]]
--[[ L["Add Ring"] = "Add Ring"--]] 
--[[Translation missing --]]
--[[ L["Add Text Element"] = "Add Text Element"--]] 
--[[Translation missing --]]
--[[ L["Add to my frames"] = "Add to my frames"--]] 
--[[Translation missing --]]
--[[ L["Add Trigger"] = "Add Trigger"--]] 
--[[Translation missing --]]
--[[ L["Added"] = "Added"--]] 
--[[Translation missing --]]
--[[ L["Added #%d as an unknown spell ID — name and icon will show if the ID is valid."] = "Added #%d as an unknown spell ID — name and icon will show if the ID is valid."--]] 
--[[Translation missing --]]
--[[ L["Added %s."] = "Added %s."--]] 
--[[Translation missing --]]
--[[ L["Additional Filters"] = "Additional Filters"--]] 
--[[Translation missing --]]
--[[ L["Additive (ADD)"] = "Additive (ADD)"--]] 
--[[Translation missing --]]
--[[ L["Addon Language"] = "Addon Language"--]] 
--[[Translation missing --]]
--[[ L["Addon nicknames conflict"] = "Addon nicknames conflict"--]] 
--[[Translation missing --]]
--[[ L["Adjust For Frame Border"] = "Adjust For Frame Border"--]] 
L["ADVANCED"] = "FORTGESCHRITTEN"
L["Advanced"] = "Fortgeschritten"
--[[Translation missing --]]
--[[ L["Advanced: stack up to two more textures on this bar. Unticking restores the plain bar and keeps these settings."] = "Advanced: stack up to two more textures on this bar. Unticking restores the plain bar and keeps these settings."--]] 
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
--[[Translation missing --]]
--[[ L["Alert Below (%)"] = "Alert Below (%)"--]] 
--[[Translation missing --]]
--[[ L["Alert Below (seconds)"] = "Alert Below (seconds)"--]] 
L["Alert if anyone is missing the buff"] = "Informiere, wenn dieser Buff jemanden fehlt"
L["Alert only if nobody has the buff"] = "Informiere nur, wenn keiner den Buff hat. "
--[[Translation missing --]]
--[[ L["Alert Text"] = "Alert Text"--]] 
L["Alert When Expiring"] = "Informieren wenn es abläuft"
--[[Translation missing --]]
--[[ L["Alignment"] = "Alignment"--]] 
L["All"] = "Alle"
--[[Translation missing --]]
--[[ L["All %s movers are turned off under DandersFrames in /mover config."] = "All %s movers are turned off under DandersFrames in /mover config."--]] 
L["ALL (AND)"] = "Alle (Und)"
--[[Translation missing --]]
--[[ L["All Addons"] = "All Addons"--]] 
--[[Translation missing --]]
--[[ L["All bindings, custom macros and saved consumables in the profile, and its options"] = "All bindings, custom macros and saved consumables in the profile, and its options"--]] 
--[[Translation missing --]]
--[[ L["All buffs"] = "All buffs"--]] 
L["All Buffs"] = "Alle Buffs"
--[[Translation missing --]]
--[[ L["All Categories"] = "All Categories"--]] 
--[[Translation missing --]]
--[[ L["All Classes"] = "All Classes"--]] 
--[[Translation missing --]]
--[[ L["All Content"] = "All Content"--]] 
L["All Debuffs"] = "Alle Debuffs"
--[[Translation missing --]]
--[[ L["All Dispellable"] = "All Dispellable"--]] 
--[[Translation missing --]]
--[[ L["All Frames"] = "All Frames"--]] 
--[[Translation missing --]]
--[[ L["All Frames lifts every unit frame while the mouse is on any of them, so the whole group is readable and clickable."] = "All Frames lifts every unit frame while the mouse is on any of them, so the whole group is readable and clickable."--]] 
--[[Translation missing --]]
--[[ L["All good. Nothing needs your attention."] = "All good. Nothing needs your attention."--]] 
--[[Translation missing --]]
--[[ L["All Incoming"] = "All Incoming"--]] 
--[[Translation missing --]]
--[[ L["All macros already imported."] = "All macros already imported."--]] 
--[[Translation missing --]]
--[[ L["All nicknames"] = "All nicknames"--]] 
--[[Translation missing --]]
--[[ L["All party and raid frame settings, including positions, pinned frames, auto layouts and synced sections"] = "All party and raid frame settings, including positions, pinned frames, auto layouts and synced sections"--]] 
--[[Translation missing --]]
--[[ L["All players in a unified grid. Sorting applies raid-wide."] = "All players in a unified grid. Sorting applies raid-wide."--]] 
--[[Translation missing --]]
--[[ L["All Spells"] = "All Spells"--]] 
--[[Translation missing --]]
--[[ L["ALL triggers must be active"] = "ALL triggers must be active"--]] 
--[[Translation missing --]]
--[[ L["All unit frame settings and positions, including the Unit Frames Settings page"] = "All unit frame settings and positions, including the Unit Frames Settings page"--]] 
L["Alpha"] = "Deckkraft"
L["Alphabetical"] = "Alphabetisch"
L["Alphabetical (within class/role)"] = "Alphabetisch (innerhalb Klasse/Rolle)"
--[[Translation missing --]]
--[[ L["Already added."] = "Already added."--]] 
--[[Translation missing --]]
--[[ L["Already added. Remove it from the list below to change it."] = "Already added. Remove it from the list below to change it."--]] 
--[[Translation missing --]]
--[[ L["Already in this filter."] = "Already in this filter."--]] 
--[[Translation missing --]]
--[[ L["Already tracked in Any Buff."] = "Already tracked in Any Buff."--]] 
--[[Translation missing --]]
--[[ L["Already tracked in My Buffs."] = "Already tracked in My Buffs."--]] 
--[[Translation missing --]]
--[[ L["Also checked with auto-detect on, for the buffs your class can cast."] = "Also checked with auto-detect on, for the buffs your class can cast."--]] 
--[[Translation missing --]]
--[[ L["Also make this unit your target when you click-cast on it. Overrides the global 'Target unit when click-casting' setting."] = "Also make this unit your target when you click-cast on it. Overrides the global 'Target unit when click-casting' setting."--]] 
--[[Translation missing --]]
--[[ L["Also used by: %s"] = "Also used by: %s"--]] 
L["Always"] = "Immer"
L["Always First"] = "Immer als erstes"
L["Always Green"] = "Immer grün"
L["Always Last"] = "Immer als letztes"
--[[Translation missing --]]
--[[ L["Always separate"] = "Always separate"--]] 
--[[Translation missing --]]
--[[ L["Ambience"] = "Ambience"--]] 
--[[Translation missing --]]
--[[ L["An icon, square or bar, wherever you put it"] = "An icon, square or bar, wherever you put it"--]] 
--[[Translation missing --]]
--[[ L["an indicator on the frame to expand its settings"] = "an indicator on the frame to expand its settings"--]] 
L["Anchor"] = "Anker"
L["Anchor Point"] = "Ankerpunkt"
L["Anchor Position"] = "Anker Position"
--[[Translation missing --]]
--[[ L["Anchor To"] = "Anchor To"--]] 
--[[Translation missing --]]
--[[ L["Anchor To Frames"] = "Anchor To Frames"--]] 
--[[Translation missing --]]
--[[ L["Anchor To Party Frames"] = "Anchor To Party Frames"--]] 
--[[Translation missing --]]
--[[ L["Anchor To Raid Frames"] = "Anchor To Raid Frames"--]] 
--[[Translation missing --]]
--[[ L["AND"] = "AND"--]] 
--[[Translation missing --]]
--[[ L["and"] = "and"--]] 
--[[Translation missing --]]
--[[ L["Angle  <name>"] = "Angle  <name>"--]] 
--[[Translation missing --]]
--[[ L["Animate"] = "Animate"--]] 
--[[Translation missing --]]
--[[ L["Animate Health"] = "Animate Health"--]] 
--[[Translation missing --]]
--[[ L["Animate Targeted List"] = "Animate Targeted List"--]] 
L["Animated Border"] = "Animierter Rahmen"
--[[Translation missing --]]
--[[ L["Animation Blend Mode"] = "Animation Blend Mode"--]] 
L["Animation Color"] = "Animationsfarbe"
L["Animation Colour"] = "Animationsfarbe"
L["Animation Frequency"] = "Animationsfrequenz"
L["Animation Inset"] = "Animationseinzug"
L["Animation Length"] = "Animationslänge"
L["Animation Offset X"] = "Animationsversatz X"
L["Animation Offset Y"] = "Animationsversatz Y"
L["Animation Particles"] = "Animationspartikel"
L["Animation Scale"] = "Animationsskalierung"
L["Animation Thickness"] = "Animationstärke"
L["Animations run per-border and may impact FPS in larger raids. Use sparingly on high-priority alerts."] = "Animationen laufen pro Rahmen und können in größeren Schlachtzügen die FPS beeinträchtigen. Bei Warnungen mit hoher Priorität sparsam verwenden."
--[[Translation missing --]]
--[[ L["Another effect"] = "Another effect"--]] 
--[[Translation missing --]]
--[[ L["Any"] = "Any"--]] 
L["ANY (OR)"] = "Alle (oder)"
--[[Translation missing --]]
--[[ L["Any Buff"] = "Any Buff"--]] 
--[[Translation missing --]]
--[[ L["Any buff in the spell database, from any caster — including your own."] = "Any buff in the spell database, from any caster — including your own."--]] 
--[[Translation missing --]]
--[[ L["Any debuff that can be dispelled, regardless of whether you can dispel it."] = "Any debuff that can be dispelled, regardless of whether you can dispel it."--]] 
--[[Translation missing --]]
--[[ L["any debuff with a dispel type."] = "any debuff with a dispel type."--]] 
--[[Translation missing --]]
--[[ L["Any Dispel Type"] = "Any Dispel Type"--]] 
--[[Translation missing --]]
--[[ L["Any look, driven by one spell"] = "Any look, driven by one spell"--]] 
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
--[[ L["Arrangement"] = "Arrangement"--]] 
--[[Translation missing --]]
--[[ L["Assist"] = "Assist"--]] 
--[[Translation missing --]]
--[[ L["Assist Text"] = "Assist Text"--]] 
--[[Translation missing --]]
--[[ L["Asterisk  name*"] = "Asterisk  name*"--]] 
--[[Translation missing --]]
--[[ L["At least one spell ID must stay ticked. Untick the spell itself to stop tracking it."] = "At least one spell ID must stay ticked. Untick the spell itself to stop tracking it."--]] 
--[[Translation missing --]]
--[[ L["At most %d rings."] = "At most %d rings."--]] 
--[[Translation missing --]]
--[[ L["Attach the handle to the container, the first visible unit, or the last visible unit."] = "Attach the handle to the container, the first visible unit, or the last visible unit."--]] 
--[[Translation missing --]]
--[[ L["Attach To"] = "Attach To"--]] 
--[[Translation missing --]]
--[[ L["Attached"] = "Attached"--]] 
--[[Translation missing --]]
--[[ L["Attached (into health)"] = "Attached (into health)"--]] 
--[[Translation missing --]]
--[[ L["Attached (overflows)"] = "Attached (overflows)"--]] 
--[[Translation missing --]]
--[[ L["Attached (wraps back)"] = "Attached (wraps back)"--]] 
--[[Translation missing --]]
--[[ L["Attached + Overflow"] = "Attached + Overflow"--]] 
--[[Translation missing --]]
--[[ L["Attached puts each pet beside its owner's frame, so you read them together. Separate Pet Group collects every pet into one block you can place anywhere. The rest of this page changes to match your choice."] = "Attached puts each pet beside its owner's frame, so you read them together. Separate Pet Group collects every pet into one block you can place anywhere. The rest of this page changes to match your choice."--]] 
--[[Translation missing --]]
--[[ L["Attached to Health"] = "Attached to Health"--]] 
--[[Translation missing --]]
--[[ L["Attached to Owner"] = "Attached to Owner"--]] 
--[[Translation missing --]]
--[[ L["Attack Ping"] = "Attack Ping"--]] 
L["Aura Blacklist"] = "Aura-Blacklist"
--[[Translation missing --]]
--[[ L["Aura Blacklist reset to defaults."] = "Aura Blacklist reset to defaults."--]] 
--[[Translation missing --]]
--[[ L["Aura Colors"] = "Aura Colors"--]] 
--[[Translation missing --]]
--[[ L["Aura Data Source"] = "Aura Data Source"--]] 
L["Aura Designer"] = "Aura Designer"
--[[Translation missing --]]
--[[ L["Aura Designer (incl. sounds)"] = "Aura Designer (incl. sounds)"--]] 
L["Aura Designer Alpha"] = "Deckkraft für Aura Designer"
--[[Translation missing --]]
--[[ L["Aura Designer filter groups and effects can use any of these filters."] = "Aura Designer filter groups and effects can use any of these filters."--]] 
L["Aura Designer is active alongside Buffs."] = "Aura Designer ist zusätzlich zu Buffs aktiv."
L["Aura Designer is disabled"] = "Aura Designer ist deaktiviert"
--[[Translation missing --]]
--[[ L["Aura Designer Preset"] = "Aura Designer Preset"--]] 
--[[Translation missing --]]
--[[ L["Aura Designer settings in this import came from a different version of the game and were reset, because spell IDs differ between versions."] = "Aura Designer settings in this import came from a different version of the game and were reset, because spell IDs differ between versions."--]] 
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = [=[Aura Designer unterstützt Heiler-Spezialisierungen und Verstärkungs-Rufer.
 
Du kannst über das Dropdown-Menü oben manuell eine Spezialisierung auswählen, um Indikatoren im Voraus zu konfigurieren.]=]
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = [=[Aura Designer unterstützt Heiler-Spezialisierungen und Verstärkungs-Rufer.
 
Du kannst über das Dropdown-Menü oben manuell eine Spezialisierung auswählen, um Indikatoren im Voraus zu konfigurieren.]=]
--[[Translation missing --]]
--[[ L["Aura Designer Template"] = "Aura Designer Template"--]] 
--[[Translation missing --]]
--[[ L["Aura Designer Tooltips"] = "Aura Designer Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Aura Duration Update Rate"] = "Aura Duration Update Rate"--]] 
--[[Translation missing --]]
--[[ L["Aura Filter Setup"] = "Aura Filter Setup"--]] 
L["Aura Filters"] = "Aura Filters"
--[[Translation missing --]]
--[[ L["Aura Filters only affect the"] = "Aura Filters only affect the"--]] 
--[[Translation missing --]]
--[[ L["Aura icons can't play the intro flash, so the effect always starts on its loop. Only the frame-level border can show the intro."] = "Aura icons can't play the intro flash, so the effect always starts on its loop. Only the frame-level border can show the intro."--]] 
--[[Translation missing --]]
--[[ L["Aura row drivers: rebuild vs tuning vs style, retargets"] = "Aura row drivers: rebuild vs tuning vs style, retargets"--]] 
L["Auras"] = "Auras"
L["Auras Alpha"] = "Deckkraft für Auren"
--[[Translation missing --]]
--[[ L["Auras displayed in the"] = "Auras displayed in the"--]] 
--[[Translation missing --]]
--[[ L["Auto"] = "Auto"--]] 
L["Auto (%s)"] = "Auto (%s)"
L["Auto (detect class)"] = "Auto (Klasse erkennen)"
L["Auto (detect spec)"] = "Auto (Spezialisierung erkennen)"
L["Auto (detect)"] = "Auto (erkennen)"
L["Auto (Spec Default)"] = "Auto (Spezialisierungs-Standard)"
--[[Translation missing --]]
--[[ L["Auto (texture's own)"] = "Auto (texture's own)"--]] 
--[[Translation missing --]]
--[[ L["Auto (use client language)"] = "Auto (use client language)"--]] 
--[[Translation missing --]]
--[[ L["Auto Layout"] = "Auto Layout"--]] 
--[[Translation missing --]]
--[[ L["Auto Layout \"%s\" is active"] = "Auto Layout \"%s\" is active"--]] 
--[[Translation missing --]]
--[[ L["Auto layout \"%s\" is active. Unlock it from the Auto Layouts page to move its frames."] = "Auto layout \"%s\" is active. Unlock it from the Auto Layouts page to move its frames."--]] 
L["Auto Layouts"] = " Auto Layouts"
--[[Translation missing --]]
--[[ L["Auto layouts can only change whether pinned frames are shown (Enable). All other pinned frame settings are shared across layouts."] = "Auto layouts can only change whether pinned frames are shown (Enable). All other pinned frame settings are shared across layouts."--]] 
--[[Translation missing --]]
--[[ L["Auto Layouts change your raid frames by content. Party frames are not affected."] = "Auto Layouts change your raid frames by content. Party frames are not affected."--]] 
--[[Translation missing --]]
--[[ L["Auto Layouts is a Raid-only feature. Switch to Raid mode to configure automatic layout switching based on content type and group size."] = "Auto Layouts is a Raid-only feature. Switch to Raid mode to configure automatic layout switching based on content type and group size."--]] 
--[[Translation missing --]]
--[[ L["Auto Layouts is disabled"] = "Auto Layouts is disabled"--]] 
--[[Translation missing --]]
--[[ L["Auto Layouts module not loaded."] = "Auto Layouts module not loaded."--]] 
L["Auto-add DPS"] = "DPS automatisch hinzufügen"
L["Auto-add Healers"] = "Heiler automatisch hinzufügen"
L["Auto-add Tanks"] = "Tanks automatisch hinzufügen"
L["Auto-create disabled"] = "Automatisches Erstellen deaktiviert"
L["Auto-Create Profiles"] = "Profile automatisch erstellen"
--[[Translation missing --]]
--[[ L["Auto-create profiles disabled. Profiles will not be created for new loadouts."] = "Auto-create profiles disabled. Profiles will not be created for new loadouts."--]] 
--[[Translation missing --]]
--[[ L["Auto-create profiles enabled."] = "Auto-create profiles enabled."--]] 
--[[Translation missing --]]
--[[ L["Auto-create profiles for loadouts"] = "Auto-create profiles for loadouts"--]] 
--[[Translation missing --]]
--[[ L["Auto-created profile: %s"] = "Auto-created profile: %s"--]] 
L["Auto-detect (your class's buff)"] = "Automatisch erkennen (Buff deiner Klasse)"
--[[Translation missing --]]
--[[ L["Auto-Fit Border to Frame Size"] = "Auto-Fit Border to Frame Size"--]] 
--[[Translation missing --]]
--[[ L["Automatic"] = "Automatic"--]] 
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
--[[ L["Auto-profile evaluation and runtime overlay"] = "Auto-profile evaluation and runtime overlay"--]] 
--[[Translation missing --]]
--[[ L["Auto-Profile Overrides"] = "Auto-Profile Overrides"--]] 
--[[Translation missing --]]
--[[ L["Auto-share on group join"] = "Auto-share on group join"--]] 
L["Auto-Switch by Spec"] = "Automatischer Wechsel (Spezialisierung)"
L["Auto-switched to profile: %s"] = "Automatisch gewechselt zu Profil: %s"
L["Auto-switching disabled"] = "Automatischer Wechsel deaktiviert"
L["Available Profiles"] = "Verfügbare Profile"
L["A-Z"] = "A-Z"
L["B.net"] = "B.net"
L["Back"] = "Zurück"
--[[Translation missing --]]
--[[ L["Back to Effects"] = "Back to Effects"--]] 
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
Both: Shows both]=] ] = [=[Background Only: Normal solid background
Missing Health Only: Shows colored bar where health is missing
Both: Shows both]=]--]] 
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
--[[ L["Bars in this ring"] = "Bars in this ring"--]] 
--[[Translation missing --]]
--[[ L["Bars or Ring, ring size and portrait."] = "Bars or Ring, ring size and portrait."--]] 
--[[Translation missing --]]
--[[ L["Bars Text Template"] = "Bars Text Template"--]] 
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
--[[Translation missing --]]
--[[ L["Behaviour"] = "Behaviour"--]] 
--[[Translation missing --]]
--[[ L["Behind the Bars"] = "Behind the Bars"--]] 
L["Below Health Bar"] = "Unter Lebensbalken"
--[[Translation missing --]]
--[[ L["Below Owner"] = "Below Owner"--]] 
--[[Translation missing --]]
--[[ L["Below Party"] = "Below Party"--]] 
--[[Translation missing --]]
--[[ L["Below Raid"] = "Below Raid"--]] 
--[[Translation missing --]]
--[[ L["Bevel"] = "Bevel"--]] 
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
--[[ L["Binds"] = "Binds"--]] 
--[[Translation missing --]]
--[[ L["Bleed"] = "Bleed"--]] 
--[[Translation missing --]]
--[[ L["Bleed / Enrage"] = "Bleed / Enrage"--]] 
--[[Translation missing --]]
--[[ L["Bleed effects."] = "Bleed effects."--]] 
--[[Translation missing --]]
--[[ L["Blend"] = "Blend"--]] 
--[[Translation missing --]]
--[[ L["Blend %"] = "Blend %"--]] 
--[[Translation missing --]]
--[[ L["Blend Colors Smoothly"] = "Blend Colors Smoothly"--]] 
--[[Translation missing --]]
--[[ L["Blend Mode"] = "Blend Mode"--]] 
--[[Translation missing --]]
--[[ L["Blessing of Kings"] = "Blessing of Kings"--]] 
--[[Translation missing --]]
--[[ L["Blessing of Might"] = "Blessing of Might"--]] 
--[[Translation missing --]]
--[[ L["Blessing of Salvation (Paladin)"] = "Blessing of Salvation (Paladin)"--]] 
L["Blessing of the Bronze (Evoker)"] = "Segen der Bronzenen (Rufer)"
--[[Translation missing --]]
--[[ L["Blessing of Wisdom"] = "Blessing of Wisdom"--]] 
--[[Translation missing --]]
--[[ L["Blink"] = "Blink"--]] 
L["Blizzard"] = "Blizzard"
--[[Translation missing --]]
--[[ L["Blizzard (Default)"] = "Blizzard (Default)"--]] 
L["Blizzard Click-Casting"] = "Blizzard Klickzauber"
--[[Translation missing --]]
--[[ L["Blizzard click-casting profile reset to default."] = "Blizzard click-casting profile reset to default."--]] 
--[[Translation missing --]]
--[[ L["Blizzard Flags"] = "Blizzard Flags"--]] 
L["Blizzard Frame Settings"] = "Bizzard Frame Einstellungen"
L["Blizzard Frames"] = "Blizzard Frames"
--[[Translation missing --]]
--[[ L["Blizzard Mode"] = "Blizzard Mode"--]] 
--[[Translation missing --]]
--[[ L["Blizzard Overlay"] = "Blizzard Overlay"--]] 
--[[Translation missing --]]
--[[ L["Blizzard party and raid frames are still showing"] = "Blizzard party and raid frames are still showing"--]] 
--[[Translation missing --]]
--[[ L["Blizzard party frames are still showing"] = "Blizzard party frames are still showing"--]] 
--[[Translation missing --]]
--[[ L["Blizzard raid frames are still showing"] = "Blizzard raid frames are still showing"--]] 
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
--[[ L["Blizzard's debuff categories"] = "Blizzard's debuff categories"--]] 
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
L["Blue"] = "Blau"
L["Border"] = "Rahmen"
--[[Translation missing --]]
--[[ L["Border & Tint"] = "Border & Tint"--]] 
--[[Translation missing --]]
--[[ L["Border Alpha"] = "Border Alpha"--]] 
L["Border Animation"] = "Rahmenanimation"
--[[Translation missing --]]
--[[ L["Border Blend Mode"] = "Border Blend Mode"--]] 
--[[Translation missing --]]
--[[ L["Border Color"] = "Border Color"--]] 
--[[Translation missing --]]
--[[ L["Border Color Source"] = "Border Color Source"--]] 
L["Border Gradient"] = "Rahmenfarbverlauf"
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
--[[Translation missing --]]
--[[ L["BOSS"] = "BOSS"--]] 
--[[Translation missing --]]
--[[ L["Boss"] = "Boss"--]] 
--[[Translation missing --]]
--[[ L["Boss %d"] = "Boss %d"--]] 
--[[Translation missing --]]
--[[ L["Boss Color"] = "Boss Color"--]] 
L["Boss Debuffs"] = "Boss Debuffs"
L["Boss Debuffs (Private Auras) are special debuffs that Blizzard hides from addons."] = "Boss-Debuffs (private Auren) sind spezielle Debuffs, die Blizzard vor Addons verbirgt."
--[[Translation missing --]]
--[[ L["Boss Debuffs only trigger"] = "Boss Debuffs only trigger"--]] 
--[[Translation missing --]]
--[[ L["Boss Layout"] = "Boss Layout"--]] 
--[[Translation missing --]]
--[[ L["Boss NPCs"] = "Boss NPCs"--]] 
--[[Translation missing --]]
--[[ L["Boss, role and priority debuffs already sort to the front of the row. This also makes them larger and marks them, so they read at a glance without needing their own placement."] = "Boss, role and priority debuffs already sort to the front of the row. This also makes them larger and marks them, so they read at a glance without needing their own placement."--]] 
--[[Translation missing --]]
--[[ L["Boss, Role, and Priority debuffs stay visible even when their duration is over the threshold."] = "Boss, Role, and Priority debuffs stay visible even when their duration is over the threshold."--]] 
L["Both"] = "Beides"
--[[Translation missing --]]
--[[ L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=]--]] 
--[[Translation missing --]]
--[[ L["Both Directions"] = "Both Directions"--]] 
--[[Translation missing --]]
--[[ L["Both frames match. Change either one and the other follows."] = "Both frames match. Change either one and the other follows."--]] 
--[[Translation missing --]]
--[[ L["Both frames put it in the same place. Moving it on either frame moves it on both."] = "Both frames put it in the same place. Moving it on either frame moves it on both."--]] 
--[[Translation missing --]]
--[[ L["Both frames share its size and style. Change it on either frame and both change."] = "Both frames share its size and style. Change it on either frame and both change."--]] 
L["Bottom"] = "Unten"
--[[Translation missing --]]
--[[ L["Bottom Center"] = "Bottom Center"--]] 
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
--[[ L["Brewmaster Stagger"] = "Brewmaster Stagger"--]] 
--[[Translation missing --]]
--[[ L["Buff Bar"] = "Buff Bar"--]] 
L["BUFF BLACKLIST"] = "BUFF-BLACKLIST"
--[[Translation missing --]]
--[[ L["Buff Dropped"] = "Buff Dropped"--]] 
L["Buff Filters"] = "Buff Filter"
L["Buff Icon"] = "Buff Icon"
L["Buff Icons"] = "Buff Icons"
L["Buff Icons Click-Through"] = "Buff Symbole durchklickbar"
L["Buff Tooltips"] = "Buff Tooltips"
L["Buffs"] = "Buffs"
L["Buffs are disabled. Aura Designer is managing your auras."] = "Buffs sind deaktiviert. Aura Designer verwaltet deine Auren."
L["Buffs flagged by Blizzard to show up on raid frames."] = "Buffs, die von Blizzard für die Anzeige auf Schlachtzugrahmen markiert wurden."
L["Buffs flagged to show on raid frames during combat, such as self-cast HoTs."] = "Buffs, die während des Kampfes auf Schlachtzugrahmen angezeigt werden, z. B. selbst gewirkte HoTs."
--[[Translation missing --]]
--[[ L["Buffs from your own class, and only when you cast them."] = "Buffs from your own class, and only when you cast them."--]] 
--[[Translation missing --]]
--[[ L["Buffs kept alongside Aura Designer."] = "Buffs kept alongside Aura Designer."--]] 
--[[Translation missing --]]
--[[ L["Buffs that belong to none of the filters above."] = "Buffs that belong to none of the filters above."--]] 
L["Buffs that can be right-click cancelled."] = "Buffs, die per Rechtsklick abgebrochen werden können."
L["Buffs that cannot be cancelled by the player."] = "Buffs, die vom Spieler nicht abgebrochen werden können."
L["Buffs to Check (Manual Mode)"] = "Zu prüfende Buffs (Manueller Modus)"
--[[Translation missing --]]
--[[ L["Buffs turned off — Aura Designer is replacing them."] = "Buffs turned off — Aura Designer is replacing them."--]] 
--[[Translation missing --]]
--[[ L["Buffs:"] = "Buffs:"--]] 
--[[Translation missing --]]
--[[ L["Bug Fixes"] = "Bug Fixes"--]] 
--[[Translation missing --]]
--[[ L["Build and edit your buff filters in the Filter Designer."] = "Build and edit your buff filters in the Filter Designer."--]] 
--[[Translation missing --]]
--[[ L["Building the list of settings..."] = "Building the list of settings..."--]] 
L["Building: "] = "Building:"
--[[Translation missing --]]
--[[ L["Built-In Filters"] = "Built-In Filters"--]] 
--[[Translation missing --]]
--[[ L["Built-in filters are curated"] = "Built-in filters are curated"--]] 
--[[Translation missing --]]
--[[ L["Built-in filters can't be renamed or deleted."] = "Built-in filters can't be renamed or deleted."--]] 
L["Built-in Wizards"] = "Integrierte Assistenten"
--[[Translation missing --]]
--[[ L["By Health %"] = "By Health %"--]] 
--[[Translation missing --]]
--[[ L["By Me"] = "By Me"--]] 
--[[Translation missing --]]
--[[ L["By Power Type"] = "By Power Type"--]] 
L["Cancel"] = "Abbrechen"
L["Cancel Fade on Dispellable Debuff"] = "Verblassen bei bannbarem Debuff abbrechen"
L["Cancelable"] = "unterbrechbar"
--[[Translation missing --]]
--[[ L["Cannot change frame type during combat."] = "Cannot change frame type during combat."--]] 
--[[Translation missing --]]
--[[ L["Cannot delete Default profile."] = "Cannot delete Default profile."--]] 
--[[Translation missing --]]
--[[ L["Cannot delete the default profile"] = "Cannot delete the default profile"--]] 
--[[Translation missing --]]
--[[ L["Cannot disable test mode while frames are unlocked. Lock frames first."] = "Cannot disable test mode while frames are unlocked. Lock frames first."--]] 
L["Cannot Edit"] = "Kann nicht bearbeitet werden"
--[[Translation missing --]]
--[[ L["Cannot enter test mode during combat."] = "Cannot enter test mode during combat."--]] 
--[[Translation missing --]]
--[[ L["Cannot rename the default profile"] = "Cannot rename the default profile"--]] 
--[[Translation missing --]]
--[[ L["Cannot switch profiles during combat"] = "Cannot switch profiles during combat"--]] 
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
--[[ L["Carrier Text"] = "Carrier Text"--]] 
--[[Translation missing --]]
--[[ L["cast a resurrection spell instead."] = "cast a resurrection spell instead."--]] 
--[[Translation missing --]]
--[[ L["Cast Bar"] = "Cast Bar"--]] 
--[[Translation missing --]]
--[[ L["Cast Bar Alpha"] = "Cast Bar Alpha"--]] 
--[[Translation missing --]]
--[[ L["Cast By You"] = "Cast By You"--]] 
--[[Translation missing --]]
--[[ L["Cast on DOWN"] = "Cast on DOWN"--]] 
--[[Translation missing --]]
--[[ L["Cast on mouse down"] = "Cast on mouse down"--]] 
--[[Translation missing --]]
--[[ L["Caster Name"] = "Caster Name"--]] 
--[[Translation missing --]]
--[[ L["Casting Text"] = "Casting Text"--]] 
--[[Translation missing --]]
--[[ L["CATEGORIES"] = "CATEGORIES"--]] 
L["Categories"] = "Kategorien"
--[[Translation missing --]]
--[[ L["Categories shown here are hidden from the main debuff bar automatically."] = "Categories shown here are hidden from the main debuff bar automatically."--]] 
L["Category Filters"] = "Kategorien Filters"
--[[Translation missing --]]
--[[ L["CC effects like stuns, roots, and incapacitates."] = "CC effects like stuns, roots, and incapacitates."--]] 
L["Center"] = "Center"
--[[Translation missing --]]
--[[ L["Center (Horizontal)"] = "Center (Horizontal)"--]] 
--[[Translation missing --]]
--[[ L["Center (Vertical)"] = "Center (Vertical)"--]] 
--[[Translation missing --]]
--[[ L["Center Left"] = "Center Left"--]] 
--[[Translation missing --]]
--[[ L["Center Mode"] = "Center Mode"--]] 
--[[Translation missing --]]
--[[ L["Center of Group"] = "Center of Group"--]] 
--[[Translation missing --]]
--[[ L["Center Right"] = "Center Right"--]] 
--[[Translation missing --]]
--[[ L["Change this layout's name, or the player range that activates it."] = "Change this layout's name, or the player range that activates it."--]] 
--[[Translation missing --]]
--[[ L["Changed from default"] = "Changed from default"--]] 
--[[Translation missing --]]
--[[ L["Changed from preset"] = "Changed from preset"--]] 
--[[Translation missing --]]
--[[ L["Changed in this section"] = "Changed in this section"--]] 
--[[Translation missing --]]
--[[ L["Changed Settings"] = "Changed Settings"--]] 
--[[Translation missing --]]
--[[ L["Changelog"] = "Changelog"--]] 
--[[Translation missing --]]
--[[ L["Changes stay on the frame you edit. Use it when one part should differ, like buffs in a different spot on Target."] = "Changes stay on the frame you edit. Use it when one part should differ, like buffs in a different spot on Target."--]] 
--[[Translation missing --]]
--[[ L["Changes the Blizzard game setting 'nameplateShowOffscreen', which decides whether enemies outside your view still get a nameplate. This feature spots casts by watching the game's enemy nameplates, so with the setting off an enemy casting behind you is missed until you turn to face it — even if you have it targeted. Note that this is a game setting, not a DandersFrames one: it applies to your whole account and changes the game's nameplates everywhere."] = "Changes the Blizzard game setting 'nameplateShowOffscreen', which decides whether enemies outside your view still get a nameplate. This feature spots casts by watching the game's enemy nameplates, so with the setting off an enemy casting behind you is missed until you turn to face it — even if you have it targeted. Note that this is a game setting, not a DandersFrames one: it applies to your whole account and changes the game's nameplates everywhere."--]] 
--[[Translation missing --]]
--[[ L[ [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=] ] = [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=] ] = [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Changing who draws a unit frame requires a UI reload to take effect.

Reload now?]=] ] = [=[Changing who draws a unit frame requires a UI reload to take effect.

Reload now?]=]--]] 
--[[Translation missing --]]
--[[ L["Channel"] = "Channel"--]] 
--[[Translation missing --]]
--[[ L["Channel:"] = "Channel:"--]] 
L["Character"] = "Charakter"
--[[Translation missing --]]
--[[ L["Character / text"] = "Character / text"--]] 
L["Character Import"] = "Charakter-Import"
--[[Translation missing --]]
--[[ L["Character Imports"] = "Character Imports"--]] 
--[[Translation missing --]]
--[[ L["Charged Pip"] = "Charged Pip"--]] 
--[[Translation missing --]]
--[[ L["Chase"] = "Chase"--]] 
--[[Translation missing --]]
--[[ L["Choose an aura first."] = "Choose an aura first."--]] 
L["Choose how DandersFrames reads aura data for buffs, debuffs, defensives, and dispel detection."] = "Wähle, wie DandersFrames Aura-Daten für Buffs, Debuffs, Verteidigungscooldowns und Bannerkennung liest."
--[[Translation missing --]]
--[[ L["Choose Icon"] = "Choose Icon"--]] 
--[[Translation missing --]]
--[[ L["Choose the frame linked to %s. Changing this asks first, then copies %s's shared parts onto it."] = "Choose the frame linked to %s. Changing this asks first, then copies %s's shared parts onto it."--]] 
L["Choose whether to enable the frame border overlay."] = "Wähle, ob die Rahmenumrandungs-Überlagerung aktiviert werden soll."
--[[Translation missing --]]
--[[ L["Choose which frame this link starts from. Mirrored parts are flipped relative to this frame."] = "Choose which frame this link starts from. Mirrored parts are flipped relative to this frame."--]] 
--[[Translation missing --]]
--[[ L["Choose which groups to display."] = "Choose which groups to display."--]] 
--[[Translation missing --]]
--[[ L["Circle"] = "Circle"--]] 
--[[Translation missing --]]
--[[ L["Clamp Mode"] = "Clamp Mode"--]] 
L["Class"] = "Klasse"
--[[Translation missing --]]
--[[ L["Class / Reaction"] = "Class / Reaction"--]] 
--[[Translation missing --]]
--[[ L["Class Buffs (WoW Forever)"] = "Class Buffs (WoW Forever)"--]] 
L["Class Color"] = "Klassenfarbe"
L["Class Color Alpha"] = "Deckkraft für Klassenfarben"
L["Class Colors"] = "Klassenfarben"
--[[Translation missing --]]
--[[ L["Class Cooldowns"] = "Class Cooldowns"--]] 
L["Class Filter"] = "Klassenfilter"
--[[Translation missing --]]
--[[ L["Class Icon"] = "Class Icon"--]] 
--[[Translation missing --]]
--[[ L["Class Options"] = "Class Options"--]] 
--[[Translation missing --]]
--[[ L["Class Power"] = "Class Power"--]] 
--[[Translation missing --]]
--[[ L["Class Power Pips"] = "Class Power Pips"--]] 
--[[Translation missing --]]
--[[ L["Class Priority"] = "Class Priority"--]] 
--[[Translation missing --]]
--[[ L["Classes"] = "Classes"--]] 
--[[Translation missing --]]
--[[ L["Classes and Cooldowns"] = "Classes and Cooldowns"--]] 
--[[Translation missing --]]
--[[ L["Classic"] = "Classic"--]] 
--[[Translation missing --]]
--[[ L["Classification"] = "Classification"--]] 
--[[Translation missing --]]
--[[ L["Classification Border"] = "Classification Border"--]] 
--[[Translation missing --]]
--[[ L["Classification Colors"] = "Classification Colors"--]] 
L["Clear"] = "Leeren"
L["Clear All"] = "Leere alles"
--[[Translation missing --]]
--[[ L["Clear All Bindings"] = "Clear All Bindings"--]] 
--[[Translation missing --]]
--[[ L["Clear Assignment"] = "Clear Assignment"--]] 
--[[Translation missing --]]
--[[ L["Clear Blizzard Bindings"] = "Clear Blizzard Bindings"--]] 
L["Clear Log"] = "Log leeren"
--[[Translation missing --]]
--[[ L["Clear Log After (Days, 0 = Never)"] = "Clear Log After (Days, 0 = Never)"--]] 
--[[Translation missing --]]
--[[ L["clear stuck auto-layout overrides"] = "clear stuck auto-layout overrides"--]] 
--[[Translation missing --]]
--[[ L["Cleared %d override(s) from layout \"%s\":"] = "Cleared %d override(s) from layout \"%s\":"--]] 
--[[Translation missing --]]
--[[ L["Clearing is permanent — Blizzard's click-casting bindings cannot be restored afterwards."] = "Clearing is permanent — Blizzard's click-casting bindings cannot be restored afterwards."--]] 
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
--[[ L["Click and hold to reset to the default"] = "Click and hold to reset to the default"--]] 
--[[Translation missing --]]
--[[ L["Click and hold to reset to the preset"] = "Click and hold to reset to the preset"--]] 
--[[Translation missing --]]
--[[ L["Click and hold to reset to your global value"] = "Click and hold to reset to your global value"--]] 
--[[Translation missing --]]
--[[ L["Click casting is not available."] = "Click casting is not available."--]] 
--[[Translation missing --]]
--[[ L["Click icon to copy path • Icons are white and can be tinted with SetVertexColor()"] = "Click icon to copy path • Icons are white and can be tinted with SetVertexColor()"--]] 
--[[Translation missing --]]
--[[ L["Click item slot to bind"] = "Click item slot to bind"--]] 
L["Click macro to bind"] = "Klicke auf das Makro zum Binden"
--[[Translation missing --]]
--[[ L["Click or drag a spell onto the frame to place it"] = "Click or drag a spell onto the frame to place it"--]] 
--[[Translation missing --]]
--[[ L["Click 'Save' to add current color"] = "Click 'Save' to add current color"--]] 
--[[Translation missing --]]
--[[ L["Click spell to bind"] = "Click spell to bind"--]] 
--[[Translation missing --]]
--[[ L["Click to assign a profile that activates"] = "Click to assign a profile that activates"--]] 
--[[Translation missing --]]
--[[ L["Click to assign a specific profile"] = "Click to assign a specific profile"--]] 
L["Click to bind..."] = "Klick zum bind..."
--[[Translation missing --]]
--[[ L["Click to change assignment"] = "Click to change assignment"--]] 
--[[Translation missing --]]
--[[ L["Click to copy texture path"] = "Click to copy texture path"--]] 
--[[Translation missing --]]
--[[ L["Click to cycle through steps"] = "Click to cycle through steps"--]] 
L["Click to edit"] = "Zum Bearbeiten anklicken"
--[[Translation missing --]]
--[[ L["Click to edit range"] = "Click to edit range"--]] 
--[[Translation missing --]]
--[[ L["Click to open settings"] = "Click to open settings"--]] 
--[[Translation missing --]]
--[[ L["Click to open the position panel"] = "Click to open the position panel"--]] 
--[[Translation missing --]]
--[[ L["Click to set branch target"] = "Click to set branch target"--]] 
--[[Translation missing --]]
--[[ L["Click to show the full banner on the page again."] = "Click to show the full banner on the page again."--]] 
--[[Translation missing --]]
--[[ L["Click to stop watching this player."] = "Click to stop watching this player."--]] 
--[[Translation missing --]]
--[[ L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=]--]] 
L["Click to toggle"] = "Klicken zum umschalten"
--[[Translation missing --]]
--[[ L["Click to watch this player."] = "Click to watch this player."--]] 
--[[Translation missing --]]
--[[ L["Click-cast bindings for every frame."] = "Click-cast bindings for every frame."--]] 
--[[Translation missing --]]
--[[ L["Click-Cast Profile"] = "Click-Cast Profile"--]] 
L["Click-cast profile: %s"] = "Klickzauber Profil: %s"
--[[Translation missing --]]
--[[ L["Click-Cast Profiles"] = "Click-Cast Profiles"--]] 
--[[Translation missing --]]
--[[ L["Click-cast profiles are managed on the Profiles page."] = "Click-cast profiles are managed on the Profiles page."--]] 
--[[Translation missing --]]
--[[ L["Click-cast profiles are saved per class and switch with your talent loadout. They are separate from the profiles on the Manage page."] = "Click-cast profiles are saved per class and switch with your talent loadout. They are separate from the profiles on the Manage page."--]] 
L["Click-Casting"] = "Klickzauber"
L["Click-Casting Addon Conflict"] = "Klickzauber Addon Konflikt"
--[[Translation missing --]]
--[[ L["Click-casting binding apply, hover, PreClick state"] = "Click-casting binding apply, hover, PreClick state"--]] 
--[[Translation missing --]]
--[[ L[ [=[Click-casting changes require a UI reload to take effect.

Reload now?]=] ] = [=[Click-casting changes require a UI reload to take effect.

Reload now?]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Click-casting changes require a UI reload to take effect.

Reload now?]=] ] = [=[Click-casting changes require a UI reload to take effect.

Reload now?]=]--]] 
--[[Translation missing --]]
--[[ L["Click-casting conflicts with %s"] = "Click-casting conflicts with %s"--]] 
--[[Translation missing --]]
--[[ L["Click-casting conflicts with another addon"] = "Click-casting conflicts with another addon"--]] 
--[[Translation missing --]]
--[[ L["Click-casting on a unit frame fires when you press the mouse button (down) instead of releasing it (up). Applies to mouse clicks on frames only — keyboard binds are unaffected."] = "Click-casting on a unit frame fires when you press the mouse button (down) instead of releasing it (up). Applies to mouse clicks on frames only — keyboard binds are unaffected."--]] 
--[[Translation missing --]]
--[[ L["Click-casting will be disabled only while flying."] = "Click-casting will be disabled only while flying."--]] 
--[[Translation missing --]]
--[[ L["Click-casting will be disabled while mounted/flying."] = "Click-casting will be disabled while mounted/flying."--]] 
--[[Translation missing --]]
--[[ L["Click-casting will no longer change your target."] = "Click-casting will no longer change your target."--]] 
--[[Translation missing --]]
--[[ L["Click-casting will now also target the unit you cast on."] = "Click-casting will now also target the unit you cast on."--]] 
--[[Translation missing --]]
--[[ L["Click-casting will stay active while flying."] = "Click-casting will stay active while flying."--]] 
--[[Translation missing --]]
--[[ L["Click-casting will stay active while mounted/flying."] = "Click-casting will stay active while mounted/flying."--]] 
L["Click-Through Icons"] = "Durchklickbare Symbole"
--[[Translation missing --]]
--[[ L["Clip Border to Frame"] = "Clip Border to Frame"--]] 
--[[Translation missing --]]
--[[ L["Clip Health Bar"] = "Clip Health Bar"--]] 
--[[Translation missing --]]
--[[ L["Clock"] = "Clock"--]] 
L["Close"] = "Schließen"
--[[Translation missing --]]
--[[ L["Closed"] = "Closed"--]] 
--[[Translation missing --]]
--[[ L["Closed shows each tip as a small icon: hover it to read the tip, click it to open. Hidden removes tips entirely. Notices about what is happening now still show until you close them."] = "Closed shows each tip as a small icon: hover it to read the tip, click it to open. Hidden removes tips entirely. Notices about what is happening now still show until you close them."--]] 
--[[Translation missing --]]
--[[ L["Cmd + Left Click unavailable on Mac"] = "Cmd + Left Click unavailable on Mac"--]] 
--[[Translation missing --]]
--[[ L["Collapse All"] = "Collapse All"--]] 
L["Color"] = "Farbe"
--[[Translation missing --]]
--[[ L["Color already saved"] = "Color already saved"--]] 
--[[Translation missing --]]
--[[ L["Color and opacity of the empty/inactive pips."] = "Color and opacity of the empty/inactive pips."--]] 
--[[Translation missing --]]
--[[ L["Color Bar by Duration"] = "Color Bar by Duration"--]] 
--[[Translation missing --]]
--[[ L["Color by Aura Type"] = "Color by Aura Type"--]] 
--[[Translation missing --]]
--[[ L["Color by Class"] = "Color by Class"--]] 
--[[Translation missing --]]
--[[ L["Color by Dispel Type"] = "Color by Dispel Type"--]] 
--[[Translation missing --]]
--[[ L["Color by Time"] = "Color by Time"--]] 
--[[Translation missing --]]
--[[ L["Color by Time Remaining"] = "Color by Time Remaining"--]] 
--[[Translation missing --]]
--[[ L["Color deleted: %s"] = "Color deleted: %s"--]] 
--[[Translation missing --]]
--[[ L["Color Duration by Time"] = "Color Duration by Time"--]] 
--[[Translation missing --]]
--[[ L["Color Mode"] = "Color Mode"--]] 
--[[Translation missing --]]
--[[ L["Color Name Text"] = "Color Name Text"--]] 
L["Color Picker"] = "Farbauswahl"
--[[Translation missing --]]
--[[ L["Color picker hook installed"] = "Color picker hook installed"--]] 
--[[Translation missing --]]
--[[ L["Color picker hook removed"] = "Color picker hook removed"--]] 
--[[Translation missing --]]
--[[ L["Color saved: %s"] = "Color saved: %s"--]] 
--[[Translation missing --]]
--[[ L["Color shown when in combat to indicate the handle is locked."] = "Color shown when in combat to indicate the handle is locked."--]] 
--[[Translation missing --]]
--[[ L["Color the frame's border by the unit's classification, using the Classification Colors."] = "Color the frame's border by the unit's classification, using the Classification Colors."--]] 
--[[Translation missing --]]
--[[ L["Color this stop by each unit's own class."] = "Color this stop by each unit's own class."--]] 
L["Colors"] = "Farben"
--[[Translation missing --]]
--[[ L["Colors appear here when you apply them"] = "Colors appear here when you apply them"--]] 
--[[Translation missing --]]
--[[ L["Colors page"] = "Colors page"--]] 
--[[Translation missing --]]
--[[ L["Colour picker handover to/from Blizzard's picker"] = "Colour picker handover to/from Blizzard's picker"--]] 
--[[Translation missing --]]
--[[ L["Colours for each dispel type, used by the dispel overlay and the debuff-icon border (when Color by Dispel Type is on). Reset restores the game's colours."] = "Colours for each dispel type, used by the dispel overlay and the debuff-icon border (when Color by Dispel Type is on). Reset restores the game's colours."--]] 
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
--[[ L["Combat Limitation: Players who join during combat appear when combat ends."] = "Combat Limitation: Players who join during combat appear when combat ends."--]] 
--[[Translation missing --]]
--[[ L["Combat Limitation: Players who join your group during combat appear when combat ends."] = "Combat Limitation: Players who join your group during combat appear when combat ends."--]] 
--[[Translation missing --]]
--[[ L["Combat Limitation: With Hide from Main Frames on, players who join during combat appear when combat ends."] = "Combat Limitation: With Hide from Main Frames on, players who join during combat appear when combat ends."--]] 
--[[Translation missing --]]
--[[ L["Combat Limitation: Your group will not update with new players that join mid-combat."] = "Combat Limitation: Your group will not update with new players that join mid-combat."--]] 
L["Combat Mode"] = "Kampfmodus"
--[[Translation missing --]]
--[[ L["Combat Only"] = "Combat Only"--]] 
--[[Translation missing --]]
--[[ L["Coming in a later update."] = "Coming in a later update."--]] 
--[[Translation missing --]]
--[[ L["Coming soon"] = "Coming soon"--]] 
--[[Translation missing --]]
--[[ L["Command + Left Click bindings do not work on macOS. "] = "Command + Left Click bindings do not work on macOS. "--]] 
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
--[[Translation missing --]]
--[[ L["Condition"] = "Condition"--]] 
L["Confirm"] = "Bestätigen"
--[[Translation missing --]]
--[[ L["Conflict warning disabled. Both addons will remain enabled."] = "Conflict warning disabled. Both addons will remain enabled."--]] 
--[[Translation missing --]]
--[[ L["Console"] = "Console"--]] 
--[[Translation missing --]]
--[[ L["console page"] = "console page"--]] 
--[[Translation missing --]]
--[[ L["Consumables"] = "Consumables"--]] 
--[[Translation missing --]]
--[[ L["Consumables (Drag items here)"] = "Consumables (Drag items here)"--]] 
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
--[[Translation missing --]]
--[[ L["Control"] = "Control"--]] 
L["Controls Blizzard's debuff filtering (affects our display too)."] = "Steuert Blizzards Debuff-Filterung (beeinflusst auch unsere Anzeige)."
--[[Translation missing --]]
--[[ L["Controls how multiple defensive icons are arranged when using Direct aura mode."] = "Controls how multiple defensive icons are arranged when using Direct aura mode."--]] 
--[[Translation missing --]]
--[[ L["Controls how multiple defensive icons are arranged."] = "Controls how multiple defensive icons are arranged."--]] 
--[[Translation missing --]]
--[[ L["Cooldown Icons"] = "Cooldown Icons"--]] 
--[[Translation missing --]]
--[[ L["Copied %d settings from %s to %s."] = "Copied %d settings from %s to %s."--]] 
--[[Translation missing --]]
--[[ L["Copied settings from %s to %s."] = "Copied settings from %s to %s."--]] 
--[[Translation missing --]]
--[[ L["Copied: "] = "Copied: "--]] 
--[[Translation missing --]]
--[[ L["Copies these settings from %s to %s."] = "Copies these settings from %s to %s."--]] 
L["Copy"] = "Kopieren"
L["Copy %s Settings"] = "%s Einstellungen kopieren"
--[[Translation missing --]]
--[[ L["Copy %s settings from %s to %s?"] = "Copy %s settings from %s to %s?"--]] 
L["Copy %s settings to %s?"] = "Kopiere %s Einstellungen zu %s?"
--[[Translation missing --]]
--[[ L["Copy All"] = "Copy All"--]] 
L["Copy all settings between Party and Raid modes."] = "Kopiere alle Einstellungen zwischen Party und Raid Modus."
--[[Translation missing --]]
--[[ L["COPY APPEARANCE FROM"] = "COPY APPEARANCE FROM"--]] 
--[[Translation missing --]]
--[[ L["Copy as Text"] = "Copy as Text"--]] 
--[[Translation missing --]]
--[[ L["Copy from..."] = "Copy from..."--]] 
--[[Translation missing --]]
--[[ L["Copy hex to clipboard"] = "Copy hex to clipboard"--]] 
L["Copy Layout"] = "Layout kopieren"
--[[Translation missing --]]
--[[ L[ [=[Copy Party settings to Raid?

This will overwrite all Raid settings with your current Party settings.]=] ] = [=[Copy Party settings to Raid?

This will overwrite all Raid settings with your current Party settings.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Copy Party settings to Raid?

This will overwrite all Raid settings with your current Party settings.]=] ] = [=[Copy Party settings to Raid?

This will overwrite all Raid settings with your current Party settings.]=]--]] 
--[[Translation missing --]]
--[[ L["Copy Profile"] = "Copy Profile"--]] 
--[[Translation missing --]]
--[[ L[ [=[Copy Raid settings to Party?

This will overwrite all Party settings with your current Raid settings.]=] ] = [=[Copy Raid settings to Party?

This will overwrite all Party settings with your current Raid settings.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Copy Raid settings to Party?

This will overwrite all Party settings with your current Raid settings.]=] ] = [=[Copy Raid settings to Party?

This will overwrite all Party settings with your current Raid settings.]=]--]] 
L["Copy Settings"] = "Einstellungen kopieren"
--[[Translation missing --]]
--[[ L["Copy Settings to %s"] = "Copy Settings to %s"--]] 
L["Copy the string below to share this wizard:"] = "Kopiere die folgende Zeichenfolge, um diesen Assistenten zu teilen:"
--[[Translation missing --]]
--[[ L["Copy this string to share this filter. It will import as a custom filter."] = "Copy this string to share this filter. It will import as a custom filter."--]] 
--[[Translation missing --]]
--[[ L["Copy this string to share this filter:"] = "Copy this string to share this filter:"--]] 
--[[Translation missing --]]
--[[ L["Copy this string to share your profile:"] = "Copy this string to share your profile:"--]] 
L["Copy To"] = "Kopiere zu"
L["Copy to Clipboard"] = "Kopiere in Zwischenablage"
L["Copy to Party"] = "Kopiere zu Party"
L["Copy to Raid"] = "Kopiere zum Raid"
--[[Translation missing --]]
--[[ L["Copy to..."] = "Copy to..."--]] 
--[[Translation missing --]]
--[[ L["Corner and offsets of each icon."] = "Corner and offsets of each icon."--]] 
--[[Translation missing --]]
--[[ L["Corner and offsets of the PvP and elite/rare icons."] = "Corner and offsets of the PvP and elite/rare icons."--]] 
--[[Translation missing --]]
--[[ L["Corner Length"] = "Corner Length"--]] 
--[[Translation missing --]]
--[[ L["Corners Only"] = "Corners Only"--]] 
--[[Translation missing --]]
--[[ L["Covers both normal debuffs and boss debuffs (private auras). Limited customisation."] = "Covers both normal debuffs and boss debuffs (private auras). Limited customisation."--]] 
L["Create"] = "Erstelle"
--[[Translation missing --]]
--[[ L["Create a simple macro without opening the full editor."] = "Create a simple macro without opening the full editor."--]] 
L["Create and manage setup wizards that guide users through configuring addon settings. Wizards can be shared with others via import/export strings."] = "Erstelle und verwalte Einrichtungsassistenten, die Benutzer durch die Konfiguration der Addon-Einstellungen führen. Assistenten können über Import-/Export-Zeichenfolgen mit anderen geteilt werden."
L["Create Custom Macro"] = "Benutzerdefiniertes Makro erstellen"
L["Create Empty"] = "Erstelle leeres"
--[[Translation missing --]]
--[[ L["Create Filter"] = "Create Filter"--]] 
--[[Translation missing --]]
--[[ L["Create Layout"] = "Create Layout"--]] 
--[[Translation missing --]]
--[[ L["Create layouts below for different player ranges within each content type. Layouts only store settings that %sdiffer%s from your global settings — everything else is inherited automatically."] = "Create layouts below for different player ranges within each content type. Layouts only store settings that %sdiffer%s from your global settings — everything else is inherited automatically."--]] 
L["Create Macro"] = "Makro erstellen"
L["Create New Profile"] = "Neues Profil erstellen"
--[[Translation missing --]]
--[[ L["Create new profile '"] = "Create new profile '"--]] 
--[[Translation missing --]]
--[[ L["Create separate frame groups to pin specific players like tanks, healers, or key raid members, or to track NPC frames. Add players using the Members tab."] = "Create separate frame groups to pin specific players like tanks, healers, or key raid members, or to track NPC frames. Add players using the Members tab."--]] 
L["Create separate frame groups to pin specific players like tanks, healers, or key raid members. Drag players from your group roster to add them."] = "Erstelle separate Rahmengruppen, um bestimmte Spieler wie Tanks, Heiler oder wichtige Schlachtzugsmitglieder anzuheften. Ziehe Spieler aus deiner Gruppenübersicht per Drag-and-drop hinein, um sie hinzuzufügen."
--[[Translation missing --]]
--[[ L["Create, duplicate, rename or delete a template."] = "Create, duplicate, rename or delete a template."--]] 
L["Created new profile: %s"] = "Neues Profil erstellt: %s"
--[[Translation missing --]]
--[[ L["Created profile: %s"] = "Created profile: %s"--]] 
--[[Translation missing --]]
--[[ L["created when you switch to a talent loadout that"] = "created when you switch to a talent loadout that"--]] 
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
--[[ L["Current: %s"] = "Current: %s"--]] 
--[[Translation missing --]]
--[[ L["Currently can't track: %s"] = "Currently can't track: %s"--]] 
--[[Translation missing --]]
--[[ L["Currently: Percent. Click for Seconds."] = "Currently: Percent. Click for Seconds."--]] 
--[[Translation missing --]]
--[[ L["Currently: Seconds. Click for Percent."] = "Currently: Seconds. Click for Percent."--]] 
--[[Translation missing --]]
--[[ L["Curse"] = "Curse"--]] 
--[[Translation missing --]]
--[[ L["Curse debuffs, whoever can dispel them."] = "Curse debuffs, whoever can dispel them."--]] 
L["Cursor"] = "Zeiger"
L["Custom"] = "Benutzer"
--[[Translation missing --]]
--[[ L["Custom Border"] = "Custom Border"--]] 
L["Custom buff and frame effect indicators"] = "Benutzerdefinierte Buff- und Rahmeneffekt-Indikatoren"
--[[Translation missing --]]
--[[ L["Custom Buff Filters"] = "Custom Buff Filters"--]] 
--[[Translation missing --]]
--[[ L["Custom Color"] = "Custom Color"--]] 
L["Custom Dead Background"] = "Benutzerdefinierte Hintergrund wenn Tot"
--[[Translation missing --]]
--[[ L["Custom Dispel Colors"] = "Custom Dispel Colors"--]] 
--[[Translation missing --]]
--[[ L["Custom Health Color"] = "Custom Health Color"--]] 
L["Custom Macro"] = "Benutzerdefiniertes Makro"
--[[Translation missing --]]
--[[ L["Custom Macros"] = "Custom Macros"--]] 
--[[Translation missing --]]
--[[ L["Custom name, health and status text"] = "Custom name, health and status text"--]] 
--[[Translation missing --]]
--[[ L["Custom Power Color"] = "Custom Power Color"--]] 
--[[Translation missing --]]
--[[ L["Custom Sound Path"] = "Custom Sound Path"--]] 
L["Custom Spell ID"] = "Benutzerdefinierte Zauber ID"
--[[Translation missing --]]
--[[ L["Custom Static Text"] = "Custom Static Text"--]] 
--[[Translation missing --]]
--[[ L["Custom Text"] = "Custom Text"--]] 
--[[Translation missing --]]
--[[ L["Customise"] = "Customise"--]] 
L["Customize class colors used throughout DandersFrames. Changes apply to health bars, name text, borders, and all other class-colored elements."] = "Bearbeite Klassenfarben die DandersFrames verwenden soll. Änderungen gelten für Lebensbalken, Namenstexte, Rahmen und alle anderen Elemente die Klassenfarben verwenden."
--[[Translation missing --]]
--[[ L["Customize duration colors on the %s."] = "Customize duration colors on the %s."--]] 
L["Customize resource bar colors per power type. Shared across party and raid frames."] = "Passe Farben der Ressourcenbalken für jeden Power Typ an. Gemeinsam genutzt Gruppen und Schlachtzug Frames."
--[[Translation missing --]]
--[[ L["Customize role colors used by any border whose Color Source is set to Role. Applies to Tank, Healer, and Damager assignments."] = "Customize role colors used by any border whose Color Source is set to Role. Applies to Tank, Healer, and Damager assignments."--]] 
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
--[[ L["DandersFrames Color Picker"] = "DandersFrames Color Picker"--]] 
--[[Translation missing --]]
--[[ L[ [=[DandersFrames doesn't support this version of the game.

This build is made for World of Warcraft 12.1. Please install the version that matches your client from CurseForge or Wago.]=] ] = [=[DandersFrames doesn't support this version of the game.

This build is made for World of Warcraft 12.1. Please install the version that matches your client from CurseForge or Wago.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[DandersFrames doesn't support this version of the game.

This build is made for World of Warcraft 12.1. Please install the version that matches your client from CurseForge or Wago.]=] ] = [=[DandersFrames doesn't support this version of the game.

This build is made for World of Warcraft 12.1. Please install the version that matches your client from CurseForge or Wago.]=]--]] 
--[[Translation missing --]]
--[[ L["DandersFrames for normal dispels, Blizzard for boss debuffs (private auras). Recommended."] = "DandersFrames for normal dispels, Blizzard for boss debuffs (private auras). Recommended."--]] 
--[[Translation missing --]]
--[[ L["DandersFrames Mode"] = "DandersFrames Mode"--]] 
--[[Translation missing --]]
--[[ L[ [=[DandersFrames now has Unit Frames: player, target, focus, pet and boss frames.

Would you like to try them? Yes turns them on and reloads your UI. You can turn them on or off any time from the Modules page.]=] ] = [=[DandersFrames now has Unit Frames: player, target, focus, pet and boss frames.

Would you like to try them? Yes turns them on and reloads your UI. You can turn them on or off any time from the Modules page.]=]--]] 
--[[Translation missing --]]
--[[ L["DandersFrames Overlay"] = "DandersFrames Overlay"--]] 
--[[Translation missing --]]
--[[ L["DandersFrames overlay handles all normal dispellable debuffs with full customisation. Boss debuffs (private auras) are not covered."] = "DandersFrames overlay handles all normal dispellable debuffs with full customisation. Boss debuffs (private auras) are not covered."--]] 
--[[Translation missing --]]
--[[ L["DandersFrames overlay shows for normal dispellable debuffs. Blizzard overlay activates only when a boss debuff (private aura) is present — private auras are invisible to addons, so only Blizzard can show them."] = "DandersFrames overlay shows for normal dispellable debuffs. Blizzard overlay activates only when a boss debuff (private aura) is present — private auras are invisible to addons, so only Blizzard can show them."--]] 
--[[Translation missing --]]
--[[ L["DandersMover is disabled"] = "DandersMover is disabled"--]] 
--[[Translation missing --]]
--[[ L["DandersMover is disabled. Re-enable it in the AddOns list, or turn on Enable Permanent Mover under Frame options for a basic drag handle."] = "DandersMover is disabled. Re-enable it in the AddOns list, or turn on Enable Permanent Mover under Frame options for a basic drag handle."--]] 
--[[Translation missing --]]
--[[ L["Darken Amount"] = "Darken Amount"--]] 
L["Darken Behind Gradient"] = "Farbverlauf im Hintergrund abdunkeln"
--[[Translation missing --]]
--[[ L["Darken Effect"] = "Darken Effect"--]] 
--[[Translation missing --]]
--[[ L["Dashed Border"] = "Dashed Border"--]] 
--[[Translation missing --]]
--[[ L["Dead"] = "Dead"--]] 
--[[Translation missing --]]
--[[ L["Dead / Offline / Ghost"] = "Dead / Offline / Ghost"--]] 
--[[Translation missing --]]
--[[ L["Dead / Offline / Ghost / AFK"] = "Dead / Offline / Ghost / AFK"--]] 
--[[Translation missing --]]
--[[ L["Dead + In combat: Cast Battle Res (Rebirth, etc.)"] = "Dead + In combat: Cast Battle Res (Rebirth, etc.)"--]] 
--[[Translation missing --]]
--[[ L["Dead + Out of combat: Cast Mass Res or normal Res"] = "Dead + Out of combat: Cast Mass Res or normal Res"--]] 
--[[Translation missing --]]
--[[ L["Dead Background Color"] = "Dead Background Color"--]] 
L["Dead/Offline Fading"] = "Tot/Offline Verblassen"
L["Death Knight"] = "Todesritter"
--[[Translation missing --]]
--[[ L["Death Knight Runes"] = "Death Knight Runes"--]] 
--[[Translation missing --]]
--[[ L["Debuff Bar"] = "Debuff Bar"--]] 
--[[Translation missing --]]
--[[ L["Debuff Blacklist"] = "Debuff Blacklist"--]] 
L["DEBUFF BLACKLIST"] = "DEBUFF BLACKLIST"
L["Debuff Filters"] = "Debuff Filter"
--[[Translation missing --]]
--[[ L["Debuff Group"] = "Debuff Group"--]] 
--[[Translation missing --]]
--[[ L["DEBUFF GROUPS"] = "DEBUFF GROUPS"--]] 
L["Debuff Icon"] = "Debuff Icon"
L["Debuff Icons"] = "Debuff Icons"
L["Debuff Icons Click-Through"] = "Debuff Symbole durchklickbar"
--[[Translation missing --]]
--[[ L["Debuff rows are set up on the Debuffs tab."] = "Debuff rows are set up on the Debuffs tab."--]] 
L["Debuff Tooltips"] = "Debuff Tooltips"
L["Debuffs"] = "Debuffs"
--[[Translation missing --]]
--[[ L["Debuffs a player or their pet applied, including you: Sated, Forbearance and the like. Show adds them; Hide removes them."] = "Debuffs a player or their pet applied, including you: Sated, Forbearance and the like. Show adds them; Hide removes them."--]] 
--[[Translation missing --]]
--[[ L["Debuffs applied by dungeon and raid bosses."] = "Debuffs applied by dungeon and raid bosses."--]] 
--[[Translation missing --]]
--[[ L["Debuffs applied by enemies and the environment, never by a player or their pet. Use it to keep boss and trash effects while dropping player-cast clutter such as Sated or Forbearance."] = "Debuffs applied by enemies and the environment, never by a player or their pet. Use it to keep boss and trash effects while dropping player-cast clutter such as Sated or Forbearance."--]] 
--[[Translation missing --]]
--[[ L["Debuffs Blizzard flags as high priority."] = "Debuffs Blizzard flags as high priority."--]] 
--[[Translation missing --]]
--[[ L["Debuffs Blizzard flags as important (its IMPORTANT filter). Not the same set as the Highlight card, which marks boss, role and priority debuffs."] = "Debuffs Blizzard flags as important (its IMPORTANT filter). Not the same set as the Highlight card, which marks boss, role and priority debuffs."--]] 
--[[Translation missing --]]
--[[ L["Debuffs Blizzard flags as important for your role."] = "Debuffs Blizzard flags as important for your role."--]] 
--[[Translation missing --]]
--[[ L["Debuffs Blizzard flags to show on raid frames in combat."] = "Debuffs Blizzard flags to show on raid frames in combat."--]] 
--[[Translation missing --]]
--[[ L["Debuffs no player or pet applied: from bosses, mobs and the environment. Show adds them; Hide removes them, leaving only player-cast debuffs."] = "Debuffs no player or pet applied: from bosses, mobs and the environment. Show adds them; Hide removes them, leaving only player-cast debuffs."--]] 
L["Debuffs relevant during combat in a raid context."] = "Debuffs, die im Kampf in Schlachtzügen relevant sind."
L["Debuffs relevant in a raid context."] = "Debuffs, die in Schlachtzügen relevant sind."
--[[Translation missing --]]
--[[ L["Debuffs that can be dispelled. Use the dropdown below to choose which dispels count."] = "Debuffs that can be dispelled. Use the dropdown below to choose which dispels count."--]] 
--[[Translation missing --]]
--[[ L["Debuffs that can be dispelled. Which dispels count is set just below."] = "Debuffs that can be dispelled. Which dispels count is set just below."--]] 
--[[Translation missing --]]
--[[ L["Debuffs you or your pet applied. Show adds them; Hide removes them."] = "Debuffs you or your pet applied. Show adds them; Hide removes them."--]] 
--[[Translation missing --]]
--[[ L["Debuffs your current character can dispel."] = "Debuffs your current character can dispel."--]] 
--[[Translation missing --]]
--[[ L["debuffs your current spec can remove."] = "debuffs your current spec can remove."--]] 
--[[Translation missing --]]
--[[ L["Debuffs:"] = "Debuffs:"--]] 
L["Debug"] = "Debug"
--[[Translation missing --]]
--[[ L["debug commands"] = "debug commands"--]] 
L["Debug Console"] = "Debug Console"
--[[Translation missing --]]
--[[ L["Debug console module not loaded."] = "Debug console module not loaded."--]] 
L["Debug Log Export (Filtered)"] = "Debug Log Export (Filtered)"
--[[Translation missing --]]
--[[ L["Debug Log Export (part %d of %d)"] = "Debug Log Export (part %d of %d)"--]] 
--[[Translation missing --]]
--[[ L["Debug logging"] = "Debug logging"--]] 
--[[Translation missing --]]
--[[ L["Debug logging %s"] = "Debug logging %s"--]] 
--[[Translation missing --]]
--[[ L["Debug logging is on"] = "Debug logging is on"--]] 
--[[Translation missing --]]
--[[ L["Debug mode %s"] = "Debug mode %s"--]] 
--[[Translation missing --]]
--[[ L["Debug Mode (print to chat)"] = "Debug Mode (print to chat)"--]] 
--[[Translation missing --]]
--[[ L["Decimal Places"] = "Decimal Places"--]] 
--[[Translation missing --]]
--[[ L["Decimals"] = "Decimals"--]] 
--[[Translation missing --]]
--[[ L["Declined Text"] = "Declined Text"--]] 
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
--[[Translation missing --]]
--[[ L["Default: %s"] = "Default: %s"--]] 
L["Defensive buffs from other players, like Pain Suppression or Blessing of Sacrifice."] = "Verteidigungs-Buffs von anderen Spielern, wie Schmerzunterdrückung oder Segen der Aufopferung."
--[[Translation missing --]]
--[[ L["Defensive Filters"] = "Defensive Filters"--]] 
--[[Translation missing --]]
--[[ L["Defensive Icon"] = "Defensive Icon"--]] 
--[[Translation missing --]]
--[[ L["Defensive Icon Alpha"] = "Defensive Icon Alpha"--]] 
L["Defensive Icon Click-Through"] = "Defensive Symbole durchklickbar"
--[[Translation missing --]]
--[[ L["Defensive Icon Tooltips"] = "Defensive Icon Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Defensives"] = "Defensives"--]] 
--[[Translation missing --]]
--[[ L["Defensives:"] = "Defensives:"--]] 
L["Del"] = "Löschen"
L["Delete"] = "Löschen"
--[[Translation missing --]]
--[[ L["Delete Binding"] = "Delete Binding"--]] 
--[[Translation missing --]]
--[[ L["Delete binding for %s?"] = "Delete binding for %s?"--]] 
L["Delete Current Profile"] = "Aktuelles Profil löschen"
--[[Translation missing --]]
--[[ L["Delete Filter"] = "Delete Filter"--]] 
--[[Translation missing --]]
--[[ L["Delete filter \"%s\"? It will also be removed from every profile that uses it."] = "Delete filter \"%s\"? It will also be removed from every profile that uses it."--]] 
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
--[[Translation missing --]]
--[[ L["Delete Macro"] = "Delete Macro"--]] 
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = "Makro '%s' löschen? Alle Tastenbelegungen, welche dieses Makro nutzen, werden entfernt."
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = "Makro '%s' löschen? Alle Tastenbelegungen, welche dieses Makro nutzen, werden entfernt."
--[[Translation missing --]]
--[[ L["Delete preset \"%s\"? Anything using it reverts to Default."] = "Delete preset \"%s\"? Anything using it reverts to Default."--]] 
--[[Translation missing --]]
--[[ L["Delete Profile"] = "Delete Profile"--]] 
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = "Profil '%s' löschen? Dies kann nicht rückgängig gemacht werden."
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = "Lösche Profil '%s'? Dies kann nicht rückgängig gemacht werden."
--[[Translation missing --]]
--[[ L["Delete Step"] = "Delete Step"--]] 
--[[Translation missing --]]
--[[ L["Delete Template"] = "Delete Template"--]] 
--[[Translation missing --]]
--[[ L["Delete template \"%s\"? Anything using it reverts to Default."] = "Delete template \"%s\"? Anything using it reverts to Default."--]] 
--[[Translation missing --]]
--[[ L["Delete Text Element"] = "Delete Text Element"--]] 
--[[Translation missing --]]
--[[ L["Delete this text element?"] = "Delete this text element?"--]] 
--[[Translation missing --]]
--[[ L["Deleted Filter"] = "Deleted Filter"--]] 
L["Deleted profile: %s"] = "Gelöschtes Profil: %s"
L["Demon Hunter"] = "Dämonenjäger"
--[[Translation missing --]]
--[[ L["Desaturate When Dead"] = "Desaturate When Dead"--]] 
--[[Translation missing --]]
--[[ L["Desaturate When Missing"] = "Desaturate When Missing"--]] 
L["Description"] = "Beschreibung"
--[[Translation missing --]]
--[[ L["Description (optional)"] = "Description (optional)"--]] 
--[[Translation missing --]]
--[[ L["Detach"] = "Detach"--]] 
--[[Translation missing --]]
--[[ L["Detached"] = "Detached"--]] 
--[[Translation missing --]]
--[[ L["Detached or attached, and latency (Player only)."] = "Detached or attached, and latency (Player only)."--]] 
--[[Translation missing --]]
--[[ L["Detailed"] = "Detailed"--]] 
--[[Translation missing --]]
--[[ L["dev build"] = "dev build"--]] 
--[[Translation missing --]]
--[[ L["Dev tools (alpha/beta builds only)"] = "Dev tools (alpha/beta builds only)"--]] 
--[[Translation missing --]]
--[[ L["DF Chase"] = "DF Chase"--]] 
--[[Translation missing --]]
--[[ L["DF Dash"] = "DF Dash"--]] 
--[[Translation missing --]]
--[[ L["DF Flash"] = "DF Flash"--]] 
--[[Translation missing --]]
--[[ L["DF Pixel"] = "DF Pixel"--]] 
--[[Translation missing --]]
--[[ L["DF Proc"] = "DF Proc"--]] 
--[[Translation missing --]]
--[[ L["DF Pulsate"] = "DF Pulsate"--]] 
--[[Translation missing --]]
--[[ L["DF Smooth"] = "DF Smooth"--]] 
--[[Translation missing --]]
--[[ L["DF Stops"] = "DF Stops"--]] 
--[[Translation missing --]]
--[[ L["Diagonal Pattern"] = "Diagonal Pattern"--]] 
--[[Translation missing --]]
--[[ L["Diagonal Pattern + Gloss"] = "Diagonal Pattern + Gloss"--]] 
L["Dialog"] = "Dialoge"
--[[Translation missing --]]
--[[ L["Different color in pandemic window"] = "Different color in pandemic window"--]] 
--[[Translation missing --]]
--[[ L["Dim on Hover"] = "Dim on Hover"--]] 
--[[Translation missing --]]
--[[ L["Dims a priest's frame while they are in Spirit of Redemption, since heals cannot land on them."] = "Dims a priest's frame while they are in Spirit of Redemption, since heals cannot land on them."--]] 
--[[Translation missing --]]
--[[ L["Dims the frame underneath the wash so the dispel colour reads cleanly over a bright class colour or a busy health bar."] = "Dims the frame underneath the wash so the dispel colour reads cleanly over a bright class colour or a busy health bar."--]] 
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
--[[ L["Disable this if you want to use the same profile"] = "Disable this if you want to use the same profile"--]] 
--[[Translation missing --]]
--[[ L["Disable While Mounted"] = "Disable While Mounted"--]] 
--[[Translation missing --]]
--[[ L["Disable while mounted/flying"] = "Disable while mounted/flying"--]] 
L["Disabled"] = "Deaktiviert"
L["disabled"] = "deaktiviert"
--[[Translation missing --]]
--[[ L["Disabled — WoW API Change"] = "Disabled — WoW API Change"--]] 
--[[Translation missing --]]
--[[ L[ [=[Disabling or enabling the Blizzard frames requires a UI reload to take full effect.

Reload now?]=] ] = [=[Disabling or enabling the Blizzard frames requires a UI reload to take full effect.

Reload now?]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Disabling or enabling the Blizzard frames requires a UI reload to take full effect.

Reload now?]=] ] = [=[Disabling or enabling the Blizzard frames requires a UI reload to take full effect.

Reload now?]=]--]] 
--[[Translation missing --]]
--[[ L["Discovered"] = "Discovered"--]] 
--[[Translation missing --]]
--[[ L["Disease"] = "Disease"--]] 
--[[Translation missing --]]
--[[ L["Disease debuffs, whoever can dispel them."] = "Disease debuffs, whoever can dispel them."--]] 
--[[Translation missing --]]
--[[ L["Dismiss"] = "Dismiss"--]] 
--[[Translation missing --]]
--[[ L["Dispel"] = "Dispel"--]] 
--[[Translation missing --]]
--[[ L["Dispel Border Inset"] = "Dispel Border Inset"--]] 
--[[Translation missing --]]
--[[ L["Dispel Detection"] = "Dispel Detection"--]] 
L["Dispel Overlay"] = "Bann-Überlagerung"
L["Dispel Overlay Alpha"] = "Bann-Überlagerung Deckkraft"
--[[Translation missing --]]
--[[ L["Dispel overlay binds and colour resolution"] = "Dispel overlay binds and colour resolution"--]] 
--[[Translation missing --]]
--[[ L["Dispel Overlays"] = "Dispel Overlays"--]] 
--[[Translation missing --]]
--[[ L["Dispel Symbol"] = "Dispel Symbol"--]] 
--[[Translation missing --]]
--[[ L["Dispel Text"] = "Dispel Text"--]] 
--[[Translation missing --]]
--[[ L["Dispel Type"] = "Dispel Type"--]] 
--[[Translation missing --]]
--[[ L["Dispel Type Colors"] = "Dispel Type Colors"--]] 
--[[Translation missing --]]
--[[ L["Dispel Type Icon"] = "Dispel Type Icon"--]] 
--[[Translation missing --]]
--[[ L["Dispellable"] = "Dispellable"--]] 
L["Dispellable By Me"] = "Bannbar durch mich"
--[[Translation missing --]]
--[[ L["Dispellable By Me only lights up debuffs your current spec can actually remove. All Dispellable lights up every removable debuff, including ones for someone else to handle."] = "Dispellable By Me only lights up debuffs your current spec can actually remove. All Dispellable lights up every removable debuff, including ones for someone else to handle."--]] 
--[[Translation missing --]]
--[[ L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled."] = "Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled."--]] 
--[[Translation missing --]]
--[[ L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled. Any Dispel Type: every debuff with a dispel type, even ones that cannot be dispelled."] = "Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled. Any Dispel Type: every debuff with a dispel type, even ones that cannot be dispelled."--]] 
--[[Translation missing --]]
--[[ L["Dispellable Debuffs"] = "Dispellable Debuffs"--]] 
--[[Translation missing --]]
--[[ L["Dispels"] = "Dispels"--]] 
L["Display"] = "Anzeige"
--[[Translation missing --]]
--[[ L["Display labels above or beside each raid group."] = "Display labels above or beside each raid group."--]] 
L["Display Mode"] = "Anzeigemodus"
--[[Translation missing --]]
--[[ L["DISPLAYS"] = "DISPLAYS"--]] 
--[[Translation missing --]]
--[[ L["Displays class-specific resources (Holy Power, Chi, Combo Points, Soul Shards, Arcane Charges, Essence) as colored pips on your player frame."] = "Displays class-specific resources (Holy Power, Chi, Combo Points, Soul Shards, Arcane Charges, Essence) as colored pips on your player frame."--]] 
--[[Translation missing --]]
--[[ L["Divine Spirit (Priest)"] = "Divine Spirit (Priest)"--]] 
--[[Translation missing --]]
--[[ L["DND"] = "DND"--]] 
--[[Translation missing --]]
--[[ L["Does NOT work in Mythic+ keystones. In combat, results may be slightly delayed."] = "Does NOT work in Mythic+ keystones. In combat, results may be slightly delayed."--]] 
--[[Translation missing --]]
--[[ L["doesn't have a profile assigned."] = "doesn't have a profile assigned."--]] 
L["Done"] = "Fertig"
--[[Translation missing --]]
--[[ L["Don't show this warning again"] = "Don't show this warning again"--]] 
--[[Translation missing --]]
--[[ L["Dots Pattern"] = "Dots Pattern"--]] 
L["Down"] = "Unten"
L["DPS"] = "DPS"
--[[Translation missing --]]
--[[ L["DPS Blessing"] = "DPS Blessing"--]] 
--[[Translation missing --]]
--[[ L["DPS Icon Path"] = "DPS Icon Path"--]] 
L["Drag"] = "Ziehen"
--[[Translation missing --]]
--[[ L["Drag to move"] = "Drag to move"--]] 
L["Drag to reorder groups. Top = first."] = "Ziehen zum anordnen der Gruppen. Oben = Erster."
L["Drag to reorder. Top = first."] = "Ziehen zum anordnen. Oben = Erster"
--[[Translation missing --]]
--[[ L["Draw a dragon gripping the end of the frame on elite, rare and boss units."] = "Draw a dragon gripping the end of the frame on elite, rare and boss units."--]] 
--[[Translation missing --]]
--[[ L["Draw above frame border"] = "Draw above frame border"--]] 
--[[Translation missing --]]
--[[ L["Draw the glow around the portrait too when it sits beside the frame."] = "Draw the glow around the portrait too when it sits beside the frame."--]] 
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
--[[ L["Duration Bar"] = "Duration Bar"--]] 
--[[Translation missing --]]
--[[ L["Duration Color"] = "Duration Color"--]] 
--[[Translation missing --]]
--[[ L["Duration Font"] = "Duration Font"--]] 
--[[Translation missing --]]
--[[ L["Duration Format"] = "Duration Format"--]] 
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
--[[ L["Each display picks its own filters on its own page — the Buff Bar, the Defensive Icon, and Aura Designer groups. This line lists the ones using it now, across both Party and Raid."] = "Each display picks its own filters on its own page — the Buff Bar, the Defensive Icon, and Aura Designer groups. This line lists the ones using it now, across both Party and Raid."--]] 
--[[Translation missing --]]
--[[ L["Each frame keeps its own size and style."] = "Each frame keeps its own size and style."--]] 
--[[Translation missing --]]
--[[ L["Each frame places it on its own. Moving it on one frame leaves the other alone."] = "Each frame places it on its own. Moving it on one frame leaves the other alone."--]] 
--[[Translation missing --]]
--[[ L["Echo to Chat"] = "Echo to Chat"--]] 
--[[Translation missing --]]
--[[ L["Edge Glow (All Sides)"] = "Edge Glow (All Sides)"--]] 
L["Edit"] = "Bearbeiten"
--[[Translation missing --]]
--[[ L["Edit Binding"] = "Edit Binding"--]] 
--[[Translation missing --]]
--[[ L["Edit Cooldowns"] = "Edit Cooldowns"--]] 
--[[Translation missing --]]
--[[ L["Edit Copy"] = "Edit Copy"--]] 
--[[Translation missing --]]
--[[ L["Edit in Mover"] = "Edit in Mover"--]] 
--[[Translation missing --]]
--[[ L["Edit Layout"] = "Edit Layout"--]] 
--[[Translation missing --]]
--[[ L["Edit Layout Range"] = "Edit Layout Range"--]] 
--[[Translation missing --]]
--[[ L["Edit link"] = "Edit link"--]] 
L["Edit Macro"] = "Makro bearbeiten"
--[[Translation missing --]]
--[[ L["Edit Settings"] = "Edit Settings"--]] 
--[[Translation missing --]]
--[[ L["Edit Steps"] = "Edit Steps"--]] 
--[[Translation missing --]]
--[[ L["Edit this filter"] = "Edit this filter"--]] 
--[[Translation missing --]]
--[[ L["Edit this list"] = "Edit this list"--]] 
--[[Translation missing --]]
--[[ L["Editing"] = "Editing"--]] 
--[[Translation missing --]]
--[[ L["Editing built-in filter"] = "Editing built-in filter"--]] 
--[[Translation missing --]]
--[[ L["Editing custom filter"] = "Editing custom filter"--]] 
--[[Translation missing --]]
--[[ L["Editing:"] = "Editing:"--]] 
--[[Translation missing --]]
--[[ L["Editing: %s"] = "Editing: %s"--]] 
--[[Translation missing --]]
--[[ L["Edits apply there too."] = "Edits apply there too."--]] 
L["Effects"] = "Effekte"
--[[Translation missing --]]
--[[ L["Elapsed"] = "Elapsed"--]] 
--[[Translation missing --]]
--[[ L["Element-Specific Alpha"] = "Element-Specific Alpha"--]] 
--[[Translation missing --]]
--[[ L["Elite"] = "Elite"--]] 
--[[Translation missing --]]
--[[ L["Elite / Rare"] = "Elite / Rare"--]] 
--[[Translation missing --]]
--[[ L["Elite and rare marks only matter on Target."] = "Elite and rare marks only matter on Target."--]] 
--[[Translation missing --]]
--[[ L["Elite Color"] = "Elite Color"--]] 
--[[Translation missing --]]
--[[ L["Elite Dragon"] = "Elite Dragon"--]] 
--[[Translation missing --]]
--[[ L["Ellipsis"] = "Ellipsis"--]] 
--[[Translation missing --]]
--[[ L["Ellipsis (...)"] = "Ellipsis (...)"--]] 
--[[Translation missing --]]
--[[ L["Empty import string"] = "Empty import string"--]] 
--[[Translation missing --]]
--[[ L["Empty Pip"] = "Empty Pip"--]] 
L["Enable"] = "Aktivieren"
--[[Translation missing --]]
--[[ L["Enable (set to true)"] = "Enable (set to true)"--]] 
L["Enable AFK Icon"] = "aktiviere AFK Symbol"
--[[Translation missing --]]
--[[ L["Enable Alert When Expiring"] = "Enable Alert When Expiring"--]] 
--[[Translation missing --]]
--[[ L["Enable Anyway"] = "Enable Anyway"--]] 
L["Enable Aura Designer"] = "aktiviere Aura Designer"
--[[Translation missing --]]
--[[ L["Enable BG Carrier Icon"] = "Enable BG Carrier Icon"--]] 
L["Enable Binding Tooltips"] = "aktiviere Tastenbelegung Tooltips"
L["Enable Boss Debuffs"] = "aktiviere Boss Debuffs"
L["Enable Buff Tooltips"] = "Aktiviere Buff Tooltips"
--[[Translation missing --]]
--[[ L["Enable Buff-Dropped Sound"] = "Enable Buff-Dropped Sound"--]] 
L["Enable Buffs"] = "aktiviere Buffs"
--[[Translation missing --]]
--[[ L["Enable Cast Bar"] = "Enable Cast Bar"--]] 
--[[Translation missing --]]
--[[ L["Enable Class Power"] = "Enable Class Power"--]] 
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
--[[ L["Enable Duration Bar"] = "Enable Duration Bar"--]] 
--[[Translation missing --]]
--[[ L["Enable Element-Specific Alpha"] = "Enable Element-Specific Alpha"--]] 
--[[Translation missing --]]
--[[ L["Enable Expiring"] = "Enable Expiring"--]] 
--[[Translation missing --]]
--[[ L["Enable Expiring Indicators"] = "Enable Expiring Indicators"--]] 
L["Enable Frame Border Overlay"] = "Rahmenrand-Überlagerung aktivieren"
--[[Translation missing --]]
--[[ L["Enable Frame Fade"] = "Enable Frame Fade"--]] 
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
--[[ L["Enable Ping Icon"] = "Enable Ping Icon"--]] 
--[[Translation missing --]]
--[[ L["Enable Power Infusion Helper"] = "Enable Power Infusion Helper"--]] 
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
--[[ L["Enable Stack-Gained Sound"] = "Enable Stack-Gained Sound"--]] 
--[[Translation missing --]]
--[[ L["Enable Status Text"] = "Enable Status Text"--]] 
--[[Translation missing --]]
--[[ L["Enable Summon Icon"] = "Enable Summon Icon"--]] 
--[[Translation missing --]]
--[[ L["Enable Target Marker Icon"] = "Enable Target Marker Icon"--]] 
--[[Translation missing --]]
--[[ L["Enable Targeted List"] = "Enable Targeted List"--]] 
--[[Translation missing --]]
--[[ L["Enable Targeted Spells"] = "Enable Targeted Spells"--]] 
--[[Translation missing --]]
--[[ L["Enable Test Mode"] = "Enable Test Mode"--]] 
--[[Translation missing --]]
--[[ L["Enable Text Designer"] = "Enable Text Designer"--]] 
--[[Translation missing --]]
--[[ L["Enable the checkbox above to use"] = "Enable the checkbox above to use"--]] 
--[[Translation missing --]]
--[[ L["Enable those only while reproducing a layout or sorting bug."] = "Enable those only while reproducing a layout or sorting bug."--]] 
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
Disabled: All players in one flat grid.]=] ] = [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=] ] = [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=]--]] 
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
--[[ L["Enter a valid spell ID."] = "Enter a valid spell ID."--]] 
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
--[[ L["Equipment Slots"] = "Equipment Slots"--]] 
--[[Translation missing --]]
--[[ L["Error: %s"] = "Error: %s"--]] 
--[[Translation missing --]]
--[[ L["Errors Only"] = "Errors Only"--]] 
--[[Translation missing --]]
--[[ L["every debuff that can be dispelled, including ones you can't remove."] = "every debuff that can be dispelled, including ones you can't remove."--]] 
--[[Translation missing --]]
--[[ L["Every indicator is already in use. Remove one below to add it again."] = "Every indicator is already in use. Remove one below to add it again."--]] 
--[[Translation missing --]]
--[[ L["Every part is the same on both frames, nothing flipped."] = "Every part is the same on both frames, nothing flipped."--]] 
--[[Translation missing --]]
--[[ L["Every part shares its size and style, and its position is mirrored. %s becomes a mirror image of %s."] = "Every part shares its size and style, and its position is mirrored. %s becomes a mirror image of %s."--]] 
--[[Translation missing --]]
--[[ L["Everything else: sizes, colours, textures, fonts, borders, counts and timers."] = "Everything else: sizes, colours, textures, fonts, borders, counts and timers."--]] 
--[[Translation missing --]]
--[[ L["Everything is at its defaults."] = "Everything is at its defaults."--]] 
--[[Translation missing --]]
--[[ L["Everything on this page is saved for this character only."] = "Everything on this page is saved for this character only."--]] 
L["Evoker"] = "Rufer"
--[[Translation missing --]]
--[[ L["Exact name"] = "Exact name"--]] 
--[[Translation missing --]]
--[[ L["Exact: matches only this character. Add a realm as Name-Realm."] = "Exact: matches only this character. Add a realm as Name-Realm."--]] 
--[[Translation missing --]]
--[[ L["Exclamation Mark"] = "Exclamation Mark"--]] 
--[[Translation missing --]]
--[[ L["Exclude Self"] = "Exclude Self"--]] 
--[[Translation missing --]]
--[[ L["Exit Editing"] = "Exit Editing"--]] 
--[[Translation missing --]]
--[[ L["Expand All"] = "Expand All"--]] 
--[[Translation missing --]]
--[[ L["Expand sections to toggle features. Click label text to jump to its settings page."] = "Expand sections to toggle features. Click label text to jump to its settings page."--]] 
--[[Translation missing --]]
--[[ L["Expiration"] = "Expiration"--]] 
--[[Translation missing --]]
--[[ L["Expiration and Pandemic are both set to Tint. They cover the same area, so only one will ever be seen."] = "Expiration and Pandemic are both set to Tint. They cover the same area, so only one will ever be seen."--]] 
--[[Translation missing --]]
--[[ L["Expiration and Pandemic both draw a border at this inset. Give one of them a different Inset to show both at once."] = "Expiration and Pandemic both draw a border at this inset. Give one of them a different Inset to show both at once."--]] 
--[[Translation missing --]]
--[[ L["Expire Alert"] = "Expire Alert"--]] 
--[[Translation missing --]]
--[[ L["Expiring"] = "Expiring"--]] 
--[[Translation missing --]]
--[[ L["Expiring Alpha"] = "Expiring Alpha"--]] 
--[[Translation missing --]]
--[[ L["Expiring Alpha Override"] = "Expiring Alpha Override"--]] 
L["Expiring Animation"] = "Ablaufanimation"
L["Expiring Animation Frequency"] = "Ablaufanimationsfrequenz"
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
--[[ L["Export Failed"] = "Export Failed"--]] 
--[[Translation missing --]]
--[[ L["Export failed. Please try again or check for errors."] = "Export failed. Please try again or check for errors."--]] 
--[[Translation missing --]]
--[[ L["Export failed: %s"] = "Export failed: %s"--]] 
--[[Translation missing --]]
--[[ L["Export Filter"] = "Export Filter"--]] 
--[[Translation missing --]]
--[[ L["Export for"] = "Export for"--]] 
--[[Translation missing --]]
--[[ L["Export Profile"] = "Export Profile"--]] 
--[[Translation missing --]]
--[[ L["Export Settings"] = "Export Settings"--]] 
L["Export Wizard"] = "Assistent exportieren"
--[[Translation missing --]]
--[[ L["Exports your active click-cast profile: %s"] = "Exports your active click-cast profile: %s"--]] 
--[[Translation missing --]]
--[[ L["External"] = "External"--]] 
--[[Translation missing --]]
--[[ L["External API callback fires (OnFramesSorted, etc.)"] = "External API callback fires (OnFramesSorted, etc.)"--]] 
L["External Defensives"] = "Externe Verteidigungseffekte"
--[[Translation missing --]]
--[[ L["Externals First"] = "Externals First"--]] 
--[[Translation missing --]]
--[[ L["Externals First: defensives cast on this player by others show first, their own last. Most Urgent: soonest to expire first."] = "Externals First: defensives cast on this player by others show first, their own last. Most Urgent: soonest to expire first."--]] 
--[[Translation missing --]]
--[[ L["Faction"] = "Faction"--]] 
--[[Translation missing --]]
--[[ L["Fade Color"] = "Fade Color"--]] 
--[[Translation missing --]]
--[[ L["Fade frames or elements when a unit's health is above the set threshold (e.g. 100% or 80%)."] = "Fade frames or elements when a unit's health is above the set threshold (e.g. 100% or 80%)."--]] 
--[[Translation missing --]]
--[[ L["Fade Out Duration"] = "Fade Out Duration"--]] 
--[[Translation missing --]]
--[[ L["Fade Spirit of Redemption"] = "Fade Spirit of Redemption"--]] 
--[[Translation missing --]]
--[[ L["Fade the portrait while the mouse is over the frame, so text shown on hover reads over it."] = "Fade the portrait while the mouse is over the frame, so text shown on hover reads over it."--]] 
--[[Translation missing --]]
--[[ L["Fade the Zs in and out. Off shows them still."] = "Fade the Zs in and out. Off shows them still."--]] 
--[[Translation missing --]]
--[[ L["Fade When Out of Range"] = "Fade When Out of Range"--]] 
L["Fading"] = "Verblassen"
--[[Translation missing --]]
--[[ L["Failed"] = "Failed"--]] 
--[[Translation missing --]]
--[[ L["Failed to decode import data"] = "Failed to decode import data"--]] 
--[[Translation missing --]]
--[[ L["Failed to install hook (already hooked or API not available)"] = "Failed to install hook (already hooked or API not available)"--]] 
--[[Translation missing --]]
--[[ L["Favourite"] = "Favourite"--]] 
--[[Translation missing --]]
--[[ L["FD"] = "FD"--]] 
--[[Translation missing --]]
--[[ L["Fill and Cover Corners"] = "Fill and Cover Corners"--]] 
--[[Translation missing --]]
--[[ L["Fill and Cover Corners needs the innermost ring's Gap at 0. Until then the model is fitted inside."] = "Fill and Cover Corners needs the innermost ring's Gap at 0. Until then the model is fitted inside."--]] 
--[[Translation missing --]]
--[[ L["Fill Color"] = "Fill Color"--]] 
--[[Translation missing --]]
--[[ L["Fill counter-clockwise."] = "Fill counter-clockwise."--]] 
L["Fill Direction"] = "Füllungsrichtung"
--[[Translation missing --]]
--[[ L["Fill Pulsate"] = "Fill Pulsate"--]] 
--[[Translation missing --]]
--[[ L["Fills in the layers below with a ready-made look, which you can then adjust. It does not change the bar's own texture or colour."] = "Fills in the layers below with a ready-made look, which you can then adjust. It does not change the bar's own texture or colour."--]] 
--[[Translation missing --]]
--[[ L["Filter"] = "Filter"--]] 
--[[Translation missing --]]
--[[ L["Filter Designer"] = "Filter Designer"--]] 
--[[Translation missing --]]
--[[ L["Filter Group"] = "Filter Group"--]] 
--[[Translation missing --]]
--[[ L["Filter Groups and Debuff Groups. Their icons come from a filter rather than being placed one by one, so a tooltip is the only way to see what each one is."] = "Filter Groups and Debuff Groups. Their icons come from a filter rather than being placed one by one, so a tooltip is the only way to see what each one is."--]] 
--[[Translation missing --]]
--[[ L["Filter imported: %s. Find it in the Filter Designer."] = "Filter imported: %s. Find it in the Filter Designer."--]] 
--[[Translation missing --]]
--[[ L["Filter Name"] = "Filter Name"--]] 
--[[Translation missing --]]
--[[ L["Filter registry: custom filter import, scrub and reference rewrites"] = "Filter registry: custom filter import, scrub and reference rewrites"--]] 
--[[Translation missing --]]
--[[ L["Filter: %s"] = "Filter: %s"--]] 
--[[Translation missing --]]
--[[ L["Filters"] = "Filters"--]] 
--[[Translation missing --]]
--[[ L["FILTERS"] = "FILTERS"--]] 
--[[Translation missing --]]
--[[ L["Finish"] = "Finish"--]] 
--[[Translation missing --]]
--[[ L["Finish editing the auto layout first."] = "Finish editing the auto layout first."--]] 
--[[Translation missing --]]
--[[ L["First frame"] = "First frame"--]] 
--[[Translation missing --]]
--[[ L["First Name"] = "First Name"--]] 
--[[Translation missing --]]
--[[ L["First Name + Last Initial"] = "First Name + Last Initial"--]] 
--[[Translation missing --]]
--[[ L["First Party Frame"] = "First Party Frame"--]] 
--[[Translation missing --]]
--[[ L["First question"] = "First question"--]] 
--[[Translation missing --]]
--[[ L["First Raid Frame"] = "First Raid Frame"--]] 
--[[Translation missing --]]
--[[ L["First Unit"] = "First Unit"--]] 
--[[Translation missing --]]
--[[ L["Fit Inside"] = "Fit Inside"--]] 
--[[Translation missing --]]
--[[ L["Fit to Bar"] = "Fit to Bar"--]] 
--[[Translation missing --]]
--[[ L["FIX"] = "FIX"--]] 
--[[Translation missing --]]
--[[ L["Fixed"] = "Fixed"--]] 
--[[Translation missing --]]
--[[ L["Fixed at 20 players (Mythic)"] = "Fixed at 20 players (Mythic)"--]] 
--[[Translation missing --]]
--[[ L["Fixed Health"] = "Fixed Health"--]] 
--[[Translation missing --]]
--[[ L["Flash"] = "Flash"--]] 
--[[Translation missing --]]
--[[ L["Flash Speed"] = "Flash Speed"--]] 
--[[Translation missing --]]
--[[ L["Flat"] = "Flat"--]] 
--[[Translation missing --]]
--[[ L["Flat Grid Settings"] = "Flat Grid Settings"--]] 
--[[Translation missing --]]
--[[ L["Flat raid layout and sorting"] = "Flat raid layout and sorting"--]] 
--[[Translation missing --]]
--[[ L["Flipped left to right. If it sits on %s's left, it sits on %s's right, and growth directions reverse. Up and down stay the same."] = "Flipped left to right. If it sits on %s's left, it sits on %s's right, and growth directions reverse. Up and down stay the same."--]] 
--[[Translation missing --]]
--[[ L["Floating Bar"] = "Floating Bar"--]] 
--[[Translation missing --]]
--[[ L["Floating Bar Anchor"] = "Floating Bar Anchor"--]] 
--[[Translation missing --]]
--[[ L["Floating Bar Position"] = "Floating Bar Position"--]] 
L["Focus"] = "Fokus"
--[[Translation missing --]]
--[[ L["FOCUS"] = "FOCUS"--]] 
--[[Translation missing --]]
--[[ L["Focus → Mouseover → Target"] = "Focus → Mouseover → Target"--]] 
--[[Translation missing --]]
--[[ L["Focus Target"] = "Focus Target"--]] 
--[[Translation missing --]]
--[[ L["Focus Target can only be Blizzard when Focus is."] = "Focus Target can only be Blizzard when Focus is."--]] 
--[[Translation missing --]]
--[[ L["Follow"] = "Follow"--]] 
--[[Translation missing --]]
--[[ L["Follow the Frame"] = "Follow the Frame"--]] 
--[[Translation missing --]]
--[[ L["Follow Triggers"] = "Follow Triggers"--]] 
--[[Translation missing --]]
--[[ L["Following the Triggers tab. Changing one of these stops that."] = "Following the Triggers tab. Changing one of these stops that."--]] 
--[[Translation missing --]]
--[[ L["Follows one of your filters"] = "Follows one of your filters"--]] 
L["Font"] = "Schriftart"
--[[Translation missing --]]
--[[ L["Font Outline"] = "Font Outline"--]] 
--[[Translation missing --]]
--[[ L["Font Settings"] = "Font Settings"--]] 
--[[Translation missing --]]
--[[ L["Font settings for icons displayed as text (Summon, Res, AFK, etc.)"] = "Font settings for icons displayed as text (Summon, Res, AFK, etc.)"--]] 
L["Font Size"] = "Schriftgröße"
--[[Translation missing --]]
--[[ L["Font sizes are not changed. Adjust sizes in each element's page."] = "Font sizes are not changed. Adjust sizes in each element's page."--]] 
--[[Translation missing --]]
--[[ L["Font used for this settings panel. Does not affect in-game frame text — use the Health Text, Name Text, and Status Text pages for those."] = "Font used for this settings panel. Does not affect in-game frame text — use the Health Text, Name Text, and Status Text pages for those."--]] 
--[[Translation missing --]]
--[[ L["Font used for this settings panel. Does not affect in-game frame text — use the Text Designer for those."] = "Font used for this settings panel. Does not affect in-game frame text — use the Text Designer for those."--]] 
--[[Translation missing --]]
--[[ L["Fonts"] = "Fonts"--]] 
--[[Translation missing --]]
--[[ L["Fonts, colors and integrations"] = "Fonts, colors and integrations"--]] 
--[[Translation missing --]]
--[[ L["for all your loadouts."] = "for all your loadouts."--]] 
--[[Translation missing --]]
--[[ L["For expiry colour, set the %s in Appearance."] = "For expiry colour, set the %s in Appearance."--]] 
--[[Translation missing --]]
--[[ L["For expiry colour, set the %s in Texture & Colors."] = "For expiry colour, set the %s in Texture & Colors."--]] 
L["For items/macros that need @cursor, @mouseover, etc. Consumes the keybind and prevents action bar use."] = "Für Gegenstände/Makros, die @cursor, @mouseover usw. benötigen. Verbraucht die Tastenbelegung und verhindert die Nutzung der Aktionsleiste."
--[[Translation missing --]]
--[[ L["For nameplates & world units. %sDoes not work with action bar binds.%s"] = "For nameplates & world units. %sDoes not work with action bar binds.%s"--]] 
--[[Translation missing --]]
--[[ L["For NPCs Use"] = "For NPCs Use"--]] 
--[[Translation missing --]]
--[[ L["Format"] = "Format"--]] 
L["Frame"] = "Rahmen"
L["Frame Alpha"] = "Rahmen-Deckkraft"
L["Frame Alpha (Above Threshold)"] = "Rahmen-Deckkraft (über Schwellenwert)"
L["Frame Alpha (Out of Range)"] = "Rahmen-Deckkraft (außerhalb des Bereichs)"
--[[Translation missing --]]
--[[ L["Frame Alpha (Out of Range, In Combat)"] = "Frame Alpha (Out of Range, In Combat)"--]] 
--[[Translation missing --]]
--[[ L["Frame Alpha (Out of Range, Out of Combat)"] = "Frame Alpha (Out of Range, Out of Combat)"--]] 
--[[Translation missing --]]
--[[ L["Frame Alpha (Spirit of Redemption)"] = "Frame Alpha (Spirit of Redemption)"--]] 
L["Frame Border Overlay"] = "Rahmenrand-Überlagerung"
--[[Translation missing --]]
--[[ L["Frame Count"] = "Frame Count"--]] 
L["Frame Display"] = "Rahmenanzeige"
--[[Translation missing --]]
--[[ L["Frame Fade"] = "Frame Fade"--]] 
L["Frame Growth"] = "Rahmenwachstum"
L["Frame Height"] = "Rahmenhöhe"
--[[Translation missing --]]
--[[ L["Frame Layout"] = "Frame Layout"--]] 
L["Frame Level"] = "Rahmenebene"
L["Frame Level Offset"] = "Rahmenebenenversatz"
--[[Translation missing --]]
--[[ L["Frame Modes"] = "Frame Modes"--]] 
--[[Translation missing --]]
--[[ L["Frame opacity when health is above the threshold."] = "Frame opacity when health is above the threshold."--]] 
--[[Translation missing --]]
--[[ L["Frame opacity while you are out of combat. The preview shows this value while you configure it."] = "Frame opacity while you are out of combat. The preview shows this value while you configure it."--]] 
L["Frame Padding"] = "Rahmenabstand"
L["FRAME PREVIEW"] = "RAHMEN-VORSCHAU"
L["Frame Scale"] = "Rahmenskalierung"
L["Frame Size"] = "Rahmengröße"
--[[Translation missing --]]
--[[ L["Frame size, spacing, growth direction, container resize"] = "Frame size, spacing, growth direction, container resize"--]] 
--[[Translation missing --]]
--[[ L["Frame Source"] = "Frame Source"--]] 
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
--[[ L["Frame-Level Effect"] = "Frame-Level Effect"--]] 
--[[Translation missing --]]
--[[ L["FRAME-LEVEL EFFECTS"] = "FRAME-LEVEL EFFECTS"--]] 
--[[Translation missing --]]
--[[ L["Frames"] = "Frames"--]] 
--[[Translation missing --]]
--[[ L["Frames & Layout"] = "Frames & Layout"--]] 
--[[Translation missing --]]
--[[ L["Frames are unlocked"] = "Frames are unlocked"--]] 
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

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=] ] = [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=]--]] 
--[[Translation missing --]]
--[[ L["FrameSort addon integration"] = "FrameSort addon integration"--]] 
--[[Translation missing --]]
--[[ L["FrameSort Integration"] = "FrameSort Integration"--]] 
--[[Translation missing --]]
--[[ L["Friendly"] = "Friendly"--]] 
--[[Translation missing --]]
--[[ L["Friendly Boss NPCs"] = "Friendly Boss NPCs"--]] 
--[[Translation missing --]]
--[[ L["Friendly Only"] = "Friendly Only"--]] 
--[[Translation missing --]]
--[[ L["Friends"] = "Friends"--]] 
--[[Translation missing --]]
--[[ L["From a Filter"] = "From a Filter"--]] 
--[[Translation missing --]]
--[[ L["From Any Player"] = "From Any Player"--]] 
--[[Translation missing --]]
--[[ L["From Center"] = "From Center"--]] 
--[[Translation missing --]]
--[[ L["Full"] = "Full"--]] 
--[[Translation missing --]]
--[[ L["Full changelog"] = "Full changelog"--]] 
--[[Translation missing --]]
--[[ L["Full customisation. Does not cover boss debuffs (private auras)."] = "Full customisation. Does not cover boss debuffs (private auras)."--]] 
--[[Translation missing --]]
--[[ L["Full Frame"] = "Full Frame"--]] 
--[[Translation missing --]]
--[[ L["Full Name"] = "Full Name"--]] 
--[[Translation missing --]]
--[[ L["Fully Combat Safe: Frames will update normally during combat."] = "Fully Combat Safe: Frames will update normally during combat."--]] 
L["Fury"] = "Furor"
L["G1"] = "G1"
--[[Translation missing --]]
--[[ L["Gaining Aggro Text"] = "Gaining Aggro Text"--]] 
--[[Translation missing --]]
--[[ L["Game Default"] = "Game Default"--]] 
--[[Translation missing --]]
--[[ L["Gap"] = "Gap"--]] 
--[[Translation missing --]]
--[[ L["Gap between one column of groups and the column beside it."] = "Gap between one column of groups and the column beside it."--]] 
--[[Translation missing --]]
--[[ L["Gap between one group and the next along the same row."] = "Gap between one group and the next along the same row."--]] 
--[[Translation missing --]]
--[[ L["Gap between one group and the next down the same column."] = "Gap between one group and the next down the same column."--]] 
--[[Translation missing --]]
--[[ L["Gap between one row of groups and the row below it."] = "Gap between one row of groups and the row below it."--]] 
--[[Translation missing --]]
--[[ L["Gap Between Pips"] = "Gap Between Pips"--]] 
L["General"] = "Allgemein"
L["General Import"] = "Allgemeiner Import"
--[[Translation missing --]]
--[[ L["General Imports"] = "General Imports"--]] 
--[[Translation missing --]]
--[[ L["Generate Export String"] = "Generate Export String"--]] 
L["Gets its own independent border overlay. Multiple custom borders can be visible at the same time."] = "Erhält eine eigene, unabhängige Rahmen-Überlagerung. Mehrere benutzerdefinierte Rahmen können gleichzeitig sichtbar sein."
--[[Translation missing --]]
--[[ L["Ghost"] = "Ghost"--]] 
--[[Translation missing --]]
--[[ L["Give this aura its own border"] = "Give this aura its own border"--]] 
--[[Translation missing --]]
--[[ L["Global"] = "Global"--]] 
--[[Translation missing --]]
--[[ L["GLOBAL"] = "GLOBAL"--]] 
--[[Translation missing --]]
--[[ L["Global Defaults"] = "Global Defaults"--]] 
L["Global Font Settings"] = "Globale Schriftarten Einstellungen"
L["Global Fonts"] = "Globale Schriftarten"
--[[Translation missing --]]
--[[ L["Global Frame Fade"] = "Global Frame Fade"--]] 
--[[Translation missing --]]
--[[ L["Global Keybind:"] = "Global Keybind:"--]] 
--[[Translation missing --]]
--[[ L["Global: "] = "Global: "--]] 
--[[Translation missing --]]
--[[ L["Global: %s"] = "Global: %s"--]] 
--[[Translation missing --]]
--[[ L["Gloss"] = "Gloss"--]] 
--[[Translation missing --]]
--[[ L["Glow"] = "Glow"--]] 
--[[Translation missing --]]
--[[ L["Glow (ADD)"] = "Glow (ADD)"--]] 
--[[Translation missing --]]
--[[ L["Glow Alpha"] = "Glow Alpha"--]] 
--[[Translation missing --]]
--[[ L["Glow Color"] = "Glow Color"--]] 
--[[Translation missing --]]
--[[ L["Glow Important Spells"] = "Glow Important Spells"--]] 
--[[Translation missing --]]
--[[ L["Glow Style"] = "Glow Style"--]] 
--[[Translation missing --]]
--[[ L["Glyph"] = "Glyph"--]] 
L["Go Back"] = "Zurückkehren"
--[[Translation missing --]]
--[[ L["Goes to: %s"] = "Goes to: %s"--]] 
L["Gradient"] = "Farbverlauf"
L["Gradient Color Alpha"] = "Alpha des Farbverlaufs"
L["Gradient Direction"] = "Farbverlaufsrichtung"
L["Gradient End Color"] = "Endfarbe des Farbverlaufs"
L["Gradient End Colour"] = "Endfarbe des Farbverlaufs"
L["Gradient Intensity"] = "Intensität des Farbverlaufs"
L["Gradient Opacity"] = "Deckkraft des Farbverlaufs"
L["Gradient Position"] = "Position des Farbverlaufs"
L["Gradient Size"] = "Größe des Farbverlaufs"
L["Gradient Start Color"] = "Startfarbe des Farbverlaufs"
L["Gradient Start Colour"] = "Startfarbe des Farbverlaufs"
L["Gray"] = "Grau"
L["Green"] = "Grün"
--[[Translation missing --]]
--[[ L["Grid"] = "Grid"--]] 
--[[Translation missing --]]
--[[ L["Grid Alignment"] = "Grid Alignment"--]] 
--[[Translation missing --]]
--[[ L["Grid Layout"] = "Grid Layout"--]] 
--[[Translation missing --]]
--[[ L["Grid Pattern"] = "Grid Pattern"--]] 
--[[Translation missing --]]
--[[ L["Grid Size"] = "Grid Size"--]] 
L["Group"] = "Gruppe"
--[[Translation missing --]]
--[[ L["Group %d"] = "Group %d"--]] 
--[[Translation missing --]]
--[[ L["Group %d Slot %d"] = "Group %d Slot %d"--]] 
--[[Translation missing --]]
--[[ L["Group %d Slot %d (header)"] = "Group %d Slot %d (header)"--]] 
L["Group 1"] = "Gruppe 1"
--[[Translation missing --]]
--[[ L["Group Alignment"] = "Group Alignment"--]] 
--[[Translation missing --]]
--[[ L["Group composition changes, throttling, sorting decisions"] = "Group composition changes, throttling, sorting decisions"--]] 
--[[Translation missing --]]
--[[ L["Group Display Order"] = "Group Display Order"--]] 
--[[Translation missing --]]
--[[ L["Group Frames"] = "Group Frames"--]] 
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
to use group labels.]=] ] = [=[Group labels are not available in Flat Grid layout.

Enable 'Use Group-Based Layout' in Frame settings
to use group labels.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=] ] = [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=] ] = [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=]--]] 
--[[Translation missing --]]
--[[ L["Group Layout Settings"] = "Group Layout Settings"--]] 
--[[Translation missing --]]
--[[ L["GROUP NAME"] = "GROUP NAME"--]] 
--[[Translation missing --]]
--[[ L["Group Number"] = "Group Number"--]] 
--[[Translation missing --]]
--[[ L["Group Position"] = "Group Position"--]] 
--[[Translation missing --]]
--[[ L["Group Roles"] = "Group Roles"--]] 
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
--[[ L["Groups"] = "Groups"--]] 
--[[Translation missing --]]
--[[ L["Groups Anchor"] = "Groups Anchor"--]] 
--[[Translation missing --]]
--[[ L["Groups Before Wrap"] = "Groups Before Wrap"--]] 
--[[Translation missing --]]
--[[ L["Groups Grow From"] = "Groups Grow From"--]] 
--[[Translation missing --]]
--[[ L["Groups of debuffs picked by category — boss, crowd control, dispellable and so on — rather than one spell at a time."] = "Groups of debuffs picked by category — boss, crowd control, dispellable and so on — rather than one spell at a time."--]] 
--[[Translation missing --]]
--[[ L["Groups Per Column"] = "Groups Per Column"--]] 
--[[Translation missing --]]
--[[ L["Groups Per Row"] = "Groups Per Row"--]] 
--[[Translation missing --]]
--[[ L["Groups without assigned roles show everyone."] = "Groups without assigned roles show everyone."--]] 
--[[Translation missing --]]
--[[ L["Grow"] = "Grow"--]] 
--[[Translation missing --]]
--[[ L["GROWTH"] = "GROWTH"--]] 
--[[Translation missing --]]
--[[ L["Growth"] = "Growth"--]] 
--[[Translation missing --]]
--[[ L["Growth Direction"] = "Growth Direction"--]] 
--[[Translation missing --]]
--[[ L["GUI reset to default size, scale, and position."] = "GUI reset to default size, scale, and position."--]] 
L["Guided setup for configuring which buffs and debuffs appear on your frames."] = "Geführte Einrichtung für die Rahmenrand-Überlagerung, die Boss-Debuffs hervorhebt."
L["Guided setup for the frame border overlay that highlights boss debuffs."] = "Geführter Assistent zum Konfigurieren, welche Buffs und Debuffs auf deinen Einheitenrahmen angezeigt werden."
--[[Translation missing --]]
--[[ L["Guild"] = "Guild"--]] 
--[[Translation missing --]]
--[[ L["Half"] = "Half"--]] 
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
--[[ L["Harmful"] = "Harmful"--]] 
--[[Translation missing --]]
--[[ L["Has Aggro Text"] = "Has Aggro Text"--]] 
--[[Translation missing --]]
--[[ L["Have a Hostile Target"] = "Have a Hostile Target"--]] 
--[[Translation missing --]]
--[[ L["Have a Target"] = "Have a Target"--]] 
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
--[[ L["Header show/hide and state-driver changes"] = "Header show/hide and state-driver changes"--]] 
--[[Translation missing --]]
--[[ L["Heal Absorb"] = "Heal Absorb"--]] 
--[[Translation missing --]]
--[[ L["Heal Absorb Amount"] = "Heal Absorb Amount"--]] 
--[[Translation missing --]]
--[[ L["Heal Prediction"] = "Heal Prediction"--]] 
--[[Translation missing --]]
--[[ L["Heal Prediction Color"] = "Heal Prediction Color"--]] 
L["Healer"] = "Heiler"
--[[Translation missing --]]
--[[ L["Healer Blessing"] = "Healer Blessing"--]] 
--[[Translation missing --]]
--[[ L["Healer Icon Path"] = "Healer Icon Path"--]] 
L["Healers"] = "Heiler"
--[[Translation missing --]]
--[[ L["Healing"] = "Healing"--]] 
L["Health"] = "Leben"
L["Health Bar"] = "Lebensbalken"
L["Health Bar Alpha"] = "Deckkraft für Lebensbalken"
L["Health Bar Color"] = "Lebensbalkenfarbe"
L["Health Bar Texture"] = "Lebensbalken-Textur"
L["Health bar value writes, including Reduced Max Health"] = "Lebensbalken-Werte, einschließlich reduziertem maximalen Leben"
--[[Translation missing --]]
--[[ L["Health colour mode, so Target can colour by reaction."] = "Health colour mode, so Target can colour by reaction."--]] 
L["Health Deficit"] = "Lebensdefizit"
L["Health Format"] = "Lebensformat"
L["Health Gradient"] = "Lebensfarbverlauf"
L["Health Text"] = "Lebenstext"
L["Health Text Alpha"] = "Lebenstext-Alpha"
L["Health Text Anchor"] = "Lebenstext-Verankerung"
L["Health Text Color"] = "Lebenstextfarbe"
L["Health Threshold (%)"] = "Lebensschwellenwert (%)"
L["Health Threshold Fading"] = "Ausblenden des Lebensschwellenwerts"
L["Health X Offset"] = "X-Versatz des Lebens"
L["Health Y Offset"] = "Y-Versatz des Lebens"
L["Height"] = "Höhe"
L["Height / Thickness"] = "Höhe / Dicke"
--[[Translation missing --]]
--[[ L["Height, colours, texture, interrupt marker."] = "Height, colours, texture, interrupt marker."--]] 
--[[Translation missing --]]
--[[ L["Height, texture, colours, background."] = "Height, texture, colours, background."--]] 
--[[Translation missing --]]
--[[ L["Height, texture, colours."] = "Height, texture, colours."--]] 
--[[Translation missing --]]
--[[ L["Hello, %s"] = "Hello, %s"--]] 
--[[Translation missing --]]
--[[ L["Helpful"] = "Helpful"--]] 
--[[Translation missing --]]
--[[ L["Here's what we'll set up:"] = "Here's what we'll set up:"--]] 
--[[Translation missing --]]
--[[ L["Hex"] = "Hex"--]] 
--[[Translation missing --]]
--[[ L["Hidden"] = "Hidden"--]] 
--[[Translation missing --]]
--[[ L["Hide"] = "Hide"--]] 
--[[Translation missing --]]
--[[ L["Hide % Symbol"] = "Hide % Symbol"--]] 
--[[Translation missing --]]
--[[ L["Hide Above (seconds)"] = "Hide Above (seconds)"--]] 
--[[Translation missing --]]
--[[ L["Hide Above Threshold"] = "Hide Above Threshold"--]] 
--[[Translation missing --]]
--[[ L["Hide and Reload"] = "Hide and Reload"--]] 
--[[Translation missing --]]
--[[ L["Hide Auras"] = "Hide Auras"--]] 
L["Hide Blizzard Party Frames"] = "Versteckt Blizzard Gruppen Frames"
--[[Translation missing --]]
--[[ L["Hide Blizzard Player Cast Bar"] = "Hide Blizzard Player Cast Bar"--]] 
L["Hide Blizzard Player Frame"] = "Versteckt Blizzard Player Frames"
L["Hide Blizzard Raid Frames"] = "Versteckt Blizzard  Raid Frames"
L["Hide buffs from the buff bar when they are already displayed by the Defensive Bar or Aura Designer."] = "Blende Buffs aus der Buffleiste aus, wenn sie bereits von der Verteidigungsleiste oder dem Aura Designer angezeigt werden."
--[[Translation missing --]]
--[[ L["Hide buffs whose total duration is longer than the threshold - e.g. hour-long food and flask buffs. Buffs with no duration (permanent auras) are also hidden while this is on."] = "Hide buffs whose total duration is longer than the threshold - e.g. hour-long food and flask buffs. Buffs with no duration (permanent auras) are also hidden while this is on."--]] 
--[[Translation missing --]]
--[[ L["Hide buffs with no duration, such as auras that last until cancelled. Hide Long Buffs also hides these while it is on."] = "Hide buffs with no duration, such as auras that last until cancelled. Hide Long Buffs also hides these while it is on."--]] 
--[[Translation missing --]]
--[[ L["Hide Casts Targeting You"] = "Hide Casts Targeting You"--]] 
--[[Translation missing --]]
--[[ L["Hide Cooldown Swipe"] = "Hide Cooldown Swipe"--]] 
--[[Translation missing --]]
--[[ L["Hide debuffs whose total duration is longer than the threshold. Debuffs with no duration (permanent auras) are also hidden while this is on."] = "Hide debuffs whose total duration is longer than the threshold. Debuffs with no duration (permanent auras) are also hidden while this is on."--]] 
--[[Translation missing --]]
--[[ L["Hide debuffs with no duration, such as auras that last until cancelled. Hide Long Debuffs also hides these while it is on."] = "Hide debuffs with no duration, such as auras that last until cancelled. Hide Long Debuffs also hides these while it is on."--]] 
--[[Translation missing --]]
--[[ L["Hide Drag Overlay"] = "Hide Drag Overlay"--]] 
L["Hide duplicate buffs"] = "Verstecke doppelte Buffs"
--[[Translation missing --]]
--[[ L["Hide Duplicate Buffs"] = "Hide Duplicate Buffs"--]] 
--[[Translation missing --]]
--[[ L["Hide Duplicate Debuffs"] = "Hide Duplicate Debuffs"--]] 
--[[Translation missing --]]
--[[ L["Hide Duplicates Between Groups"] = "Hide Duplicates Between Groups"--]] 
--[[Translation missing --]]
--[[ L["Hide Duration Above Threshold"] = "Hide Duration Above Threshold"--]] 
--[[Translation missing --]]
--[[ L["Hide Duration on Permanent Auras"] = "Hide Duration on Permanent Auras"--]] 
--[[Translation missing --]]
--[[ L["Hide from Main Frames"] = "Hide from Main Frames"--]] 
--[[Translation missing --]]
--[[ L["Hide from Main Frames Tooltip"] = "Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved."--]] 
--[[Translation missing --]]
--[[ L["Hide Icon (Text Only)"] = "Hide Icon (Text Only)"--]] 
--[[Translation missing --]]
--[[ L["Hide in Combat"] = "Hide in Combat"--]] 
--[[Translation missing --]]
--[[ L["Hide In Combat"] = "Hide In Combat"--]] 
--[[Translation missing --]]
--[[ L["Hide Intro Flash"] = "Hide Intro Flash"--]] 
--[[Translation missing --]]
--[[ L["Hide items when 0"] = "Hide items when 0"--]] 
--[[Translation missing --]]
--[[ L["Hide Legacy Text"] = "Hide Legacy Text"--]] 
--[[Translation missing --]]
--[[ L["Hide Long Buffs"] = "Hide Long Buffs"--]] 
--[[Translation missing --]]
--[[ L["Hide Long Debuffs"] = "Hide Long Debuffs"--]] 
--[[Translation missing --]]
--[[ L["Hide Longer Than (minutes)"] = "Hide Longer Than (minutes)"--]] 
--[[Translation missing --]]
--[[ L["Hide Longer Than (seconds)"] = "Hide Longer Than (seconds)"--]] 
--[[Translation missing --]]
--[[ L["Hide Mover"] = "Hide Mover"--]] 
--[[Translation missing --]]
--[[ L["Hide notice"] = "Hide notice"--]] 
--[[Translation missing --]]
--[[ L["Hide on Tanks"] = "Hide on Tanks"--]] 
--[[Translation missing --]]
--[[ L["Hide Out of Combat"] = "Hide Out of Combat"--]] 
--[[Translation missing --]]
--[[ L["Hide Out-of-Combat Casts"] = "Hide Out-of-Combat Casts"--]] 
--[[Translation missing --]]
--[[ L["Hide Permanent Auras"] = "Hide Permanent Auras"--]] 
L["Hide raid buffs from buff bar"] = "Schlachtzug-Buffs in der Buffleiste ausblenden"
--[[Translation missing --]]
--[[ L["Hide Raid Buffs from Buff Bar"] = "Hide Raid Buffs from Buff Bar"--]] 
--[[Translation missing --]]
--[[ L["Hide rows remove debuffs either way."] = "Hide rows remove debuffs either way."--]] 
L["Hide Self from Party Frames"] = "Versteckt dich von der Gruppen Frame"
L["Hide specific buffs and debuffs from your frames. Click a spell to toggle blacklisting. Blacklisted auras will not appear on buff bars or Aura Designer indicators."] = "Blende Buffs aus der Buffleiste aus, wenn sie bereits von der Verteidigungsleiste oder dem Aura Designer angezeigt werden."
--[[Translation missing --]]
--[[ L["Hide Status Icons"] = "Hide Status Icons"--]] 
--[[Translation missing --]]
--[[ L["hide test frames"] = "hide test frames"--]] 
--[[Translation missing --]]
--[[ L["Hide the built-in name / health / status text on unit frames so only Text Designer elements render. Used while testing — turn off to restore your existing text widgets."] = "Hide the built-in name / health / status text on unit frames so only Text Designer elements render. Used while testing — turn off to restore your existing text widgets."--]] 
--[[Translation missing --]]
--[[ L["Hide tip"] = "Hide tip"--]] 
--[[Translation missing --]]
--[[ L["Hide Tooltip on Mouseover"] = "Hide Tooltip on Mouseover"--]] 
--[[Translation missing --]]
--[[ L["Hide warning"] = "Hide warning"--]] 
--[[Translation missing --]]
--[[ L["Hide When"] = "Hide When"--]] 
--[[Translation missing --]]
--[[ L["Hide when 0"] = "Hide when 0"--]] 
--[[Translation missing --]]
--[[ L["Hide When Empty"] = "Hide When Empty"--]] 
--[[Translation missing --]]
--[[ L["Hide When Not Casting"] = "Hide When Not Casting"--]] 
--[[Translation missing --]]
--[[ L["Hides a category from the bar when an Aura Designer group shows all of it. If a group narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras), its debuffs can appear in both places."] = "Hides a category from the bar when an Aura Designer group shows all of it. If a group narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras), its debuffs can appear in both places."--]] 
--[[Translation missing --]]
--[[ L["Hides and unregisters all events on the default Blizzard party frames so they consume no performance."] = "Hides and unregisters all events on the default Blizzard party frames so they consume no performance."--]] 
--[[Translation missing --]]
--[[ L["Hides and unregisters all events on the default Blizzard raid frames so they consume no performance."] = "Hides and unregisters all events on the default Blizzard raid frames so they consume no performance."--]] 
--[[Translation missing --]]
--[[ L["Hides Blizzard frames but keeps them active for aura filtering."] = "Hides Blizzard frames but keeps them active for aura filtering."--]] 
--[[Translation missing --]]
--[[ L["Hides buffs that are already shown elsewhere — by an Aura Designer indicator, or on the Defensive Bar — so they don't appear twice."] = "Hides buffs that are already shown elsewhere — by an Aura Designer indicator, or on the Defensive Bar — so they don't appear twice."--]] 
--[[Translation missing --]]
--[[ L["Hides debuffs that an Aura Designer group is already showing, so they don't appear twice."] = "Hides debuffs that an Aura Designer group is already showing, so they don't appear twice."--]] 
--[[Translation missing --]]
--[[ L["Hides the ambient spells idle NPCs cast while standing around: casts with no target, from an enemy that is not in combat. Casts aimed at you or a group member always show, so the opening cast of a pull is never hidden."] = "Hides the ambient spells idle NPCs cast while standing around: casts with no target, from an enemy that is not in combat. Casts aimed at you or a group member always show, so the opening cast of a pull is never hidden."--]] 
--[[Translation missing --]]
--[[ L["Hides the Blizzard player frame only while you are in a raid group. In a party or solo it shows as normal."] = "Hides the Blizzard player frame only while you are in a raid group. In a party or solo it shows as normal."--]] 
--[[Translation missing --]]
--[[ L["Hides the default Blizzard player portrait and health bar."] = "Hides the default Blizzard player portrait and health bar."--]] 
--[[Translation missing --]]
--[[ L["Hides the handle during combat. If disabled, the handle changes color to indicate it is locked."] = "Hides the handle during combat. If disabled, the handle changes color to indicate it is locked."--]] 
--[[Translation missing --]]
--[[ L["Hiding %d"] = "Hiding %d"--]] 
--[[Translation missing --]]
--[[ L["High"] = "High"--]] 
--[[Translation missing --]]
--[[ L["High Health (100%)"] = "High Health (100%)"--]] 
--[[Translation missing --]]
--[[ L["High Threat (Yellow)"] = "High Threat (Yellow)"--]] 
--[[Translation missing --]]
--[[ L["Higher numbers draw on top of lower ones. Every Frame Level in DandersFrames uses the same scale, counted up from the unit frame, so you can compare them directly."] = "Higher numbers draw on top of lower ones. Every Frame Level in DandersFrames uses the same scale, counted up from the unit frame, so you can compare them directly."--]] 
--[[Translation missing --]]
--[[ L["Higher priority wins"] = "Higher priority wins"--]] 
--[[Translation missing --]]
--[[ L["Higher values render the bar above other elements. Frame border is at level 10."] = "Higher values render the bar above other elements. Frame border is at level 10."--]] 
--[[Translation missing --]]
--[[ L["Highest Threat (Orange)"] = "Highest Threat (Orange)"--]] 
--[[Translation missing --]]
--[[ L["Highlight"] = "Highlight"--]] 
--[[Translation missing --]]
--[[ L["Highlight Animation"] = "Highlight Animation"--]] 
--[[Translation missing --]]
--[[ L["Highlight Color"] = "Highlight Color"--]] 
--[[Translation missing --]]
--[[ L["Highlight Dispellable"] = "Highlight Dispellable"--]] 
--[[Translation missing --]]
--[[ L["Highlight for User"] = "Highlight for User"--]] 
--[[Translation missing --]]
--[[ L["Highlight for user to configure"] = "Highlight for user to configure"--]] 
--[[Translation missing --]]
--[[ L["Highlight Important Debuffs"] = "Highlight Important Debuffs"--]] 
L["Highlight Important Spells"] = "Wichtige Zauber hervorheben"
--[[Translation missing --]]
--[[ L["Highlight Settings"] = "Highlight Settings"--]] 
--[[Translation missing --]]
--[[ L["Highlight Settings (comma-separated dbKeys)"] = "Highlight Settings (comma-separated dbKeys)"--]] 
--[[Translation missing --]]
--[[ L["Highlight Shadow"] = "Highlight Shadow"--]] 
--[[Translation missing --]]
--[[ L["Highlight Style"] = "Highlight Style"--]] 
--[[Translation missing --]]
--[[ L["Highlight the bar when the enemy is casting at you."] = "Highlight the bar when the enemy is casting at you."--]] 
--[[Translation missing --]]
--[[ L["Highlighted Units"] = "Highlighted Units"--]] 
--[[Translation missing --]]
--[[ L["Highlights"] = "Highlights"--]] 
--[[Translation missing --]]
--[[ L["Highlights an aura once you can refresh it without losing any of its remaining time. The game decides when that is, and it differs per spell — auras that can't be refreshed never light up."] = "Highlights an aura once you can refresh it without losing any of its remaining time. The game decides when that is, and it differs per spell — auras that can't be refreshed never light up."--]] 
--[[Translation missing --]]
--[[ L["Highlights each icon once the aura can be refreshed without losing time."] = "Highlights each icon once the aura can be refreshed without losing time."--]] 
--[[Translation missing --]]
--[[ L["Highlights: %s"] = "Highlights: %s"--]] 
--[[Translation missing --]]
--[[ L["Hold Alt"] = "Hold Alt"--]] 
--[[Translation missing --]]
--[[ L["Hold Ctrl"] = "Hold Ctrl"--]] 
--[[Translation missing --]]
--[[ L["Hold Shift"] = "Hold Shift"--]] 
--[[Translation missing --]]
--[[ L["Holy Bulwark and Sacred Weapon share the same aura signature and cannot be tracked separately. Both buffs will trigger this single indicator."] = "Holy Bulwark and Sacred Weapon share the same aura signature and cannot be tracked separately. Both buffs will trigger this single indicator."--]] 
--[[Translation missing --]]
--[[ L["Home"] = "Home"--]] 
--[[Translation missing --]]
--[[ L["Horizontal"] = "Horizontal"--]] 
--[[Translation missing --]]
--[[ L["Horizontal anchors lay pips left-to-right. Left/Right anchors stack pips vertically along the frame side."] = "Horizontal anchors lay pips left-to-right. Left/Right anchors stack pips vertically along the frame side."--]] 
--[[Translation missing --]]
--[[ L["Horizontal Spacing"] = "Horizontal Spacing"--]] 
--[[Translation missing --]]
--[[ L["Horizontal: Players stack vertically, groups grow left-to-right."] = "Horizontal: Players stack vertically, groups grow left-to-right."--]] 
--[[Translation missing --]]
--[[ L["Hostile"] = "Hostile"--]] 
--[[Translation missing --]]
--[[ L["Hostile Only"] = "Hostile Only"--]] 
--[[Translation missing --]]
--[[ L["Hover Applies To"] = "Hover Applies To"--]] 
--[[Translation missing --]]
--[[ L["Hover Highlight"] = "Hover Highlight"--]] 
--[[Translation missing --]]
--[[ L["Hover Settings"] = "Hover Settings"--]] 
--[[Translation missing --]]
--[[ L["Hovered Frame Only"] = "Hovered Frame Only"--]] 
--[[Translation missing --]]
--[[ L["How a 3D portrait sits in the round middle: fitted inside the circle, filling it with its corners covered, or drawn as the 2D portrait."] = "How a 3D portrait sits in the round middle: fitted inside the circle, filling it with its corners covered, or drawn as the 2D portrait."--]] 
--[[Translation missing --]]
--[[ L["How big one repeat of the texture is drawn. Auto uses the texture's own preset size; Fit to Bar makes one repeat as thick as the bar; Custom sets it in pixels."] = "How big one repeat of the texture is drawn. Auto uses the texture's own preset size; Fit to Bar makes one repeat as thick as the bar; Custom sets it in pixels."--]] 
--[[Translation missing --]]
--[[ L["How far incoming heals may run past the end of the health bar, as a share of the bar's length. 0 keeps them inside the bar."] = "How far incoming heals may run past the end of the health bar, as a share of the bar's length. 0 keeps them inside the bar."--]] 
--[[Translation missing --]]
--[[ L["How far inside the frame edge the dispel border sits. Negative values push it outward, ringing the frame rather than hugging it."] = "How far inside the frame edge the dispel border sits. Negative values push it outward, ringing the frame rather than hugging it."--]] 
--[[Translation missing --]]
--[[ L["How far inside the frame edge the highlight sits. Negative values push it outward, so it rings the frame instead of hugging it — useful when the highlight would otherwise sit under auras or text."] = "How far inside the frame edge the highlight sits. Negative values push it outward, so it rings the frame instead of hugging it — useful when the highlight would otherwise sit under auras or text."--]] 
--[[Translation missing --]]
--[[ L["How far inside the icon edge the highlight sits. Negative values push it outward, so it rings the icon rather than sitting on it."] = "How far inside the icon edge the highlight sits. Negative values push it outward, so it rings the icon rather than sitting on it."--]] 
--[[Translation missing --]]
--[[ L["How far inside the icon edge the reveal sits. Negative values push it outward, so it rings the icon rather than sitting on it."] = "How far inside the icon edge the reveal sits. Negative values push it outward, so it rings the icon rather than sitting on it."--]] 
--[[Translation missing --]]
--[[ L["How far the dispel-type ring sits inside the icon edge. Negative values push it outward into a halo around the icon instead."] = "How far the dispel-type ring sits inside the icon edge. Negative values push it outward into a halo around the icon instead."--]] 
--[[Translation missing --]]
--[[ L["How far the effect runs along each edge from the corner before stopping. Small values leave four short brackets instead of a full outline."] = "How far the effect runs along each edge from the corner before stopping. Small values leave four short brackets instead of a full outline."--]] 
--[[Translation missing --]]
--[[ L["How far the shield may run past the end of the health bar, as a share of the bar's length. 0 keeps it inside the bar."] = "How far the shield may run past the end of the health bar, as a share of the bar's length. 0 keeps it inside the bar."--]] 
--[[Translation missing --]]
--[[ L["How fast the effect runs. On DF Dash this is how quickly the dashes march around the edge, and 0 holds them still. On the others it is the pulse rate, where 0 means the effect's own default speed."] = "How fast the effect runs. On DF Dash this is how quickly the dashes march around the edge, and 0 holds them still. On the others it is the pulse rate, where 0 means the effect's own default speed."--]] 
L["How heavy the moving effect is. Separate from Border Thickness — the animation draws on its own layer, so it can be thicker or thinner than the border underneath."] = "Gibt an, wie stark der Bewegungseffekt ist. Unabhängig von der Rahmenstärke – die Animation wird auf einer eigenen Ebene gezeichnet und kann daher dicker oder dünner als der darunterliegende Rahmen sein."
--[[Translation missing --]]
--[[ L["How it works"] = "How it works"--]] 
--[[Translation missing --]]
--[[ L["How large the effect draws. On %s, the size of each sparkle; on %s and %s, how far the glow reaches beyond the border."] = "How large the effect draws. On %s, the size of each sparkle; on %s and %s, how far the glow reaches beyond the border."--]] 
--[[Translation missing --]]
--[[ L["How large the mock frame is drawn here. Changes nothing in game."] = "How large the mock frame is drawn here. Changes nothing in game."--]] 
--[[Translation missing --]]
--[[ L["How long each moving segment is. Short values read as darting sparks, long ones as a sweeping tail."] = "How long each moving segment is. Short values read as darting sparks, long ones as a sweeping tail."--]] 
--[[Translation missing --]]
--[[ L["How many dispellable debuffs get their own symbol. 1 shows the one the overlay is showing."] = "How many dispellable debuffs get their own symbol. 1 shows the one the overlay is showing."--]] 
--[[Translation missing --]]
--[[ L["How many groups sit in a column before a new column starts. At 8, every group shares one column."] = "How many groups sit in a column before a new column starts. At 8, every group shares one column."--]] 
--[[Translation missing --]]
--[[ L["How many groups sit on a row before a new row starts. At 8, every group shares one row."] = "How many groups sit on a row before a new row starts. At 8, every group shares one row."--]] 
--[[Translation missing --]]
--[[ L["How many separate lights travel around the border. More reads as busier and costs a little more to draw."] = "How many separate lights travel around the border. More reads as busier and costs a little more to draw."--]] 
--[[Translation missing --]]
--[[ L["How much larger an important debuff renders. 1.00 keeps it the same size as the rest of the row."] = "How much larger an important debuff renders. 1.00 keeps it the same size as the rest of the row."--]] 
--[[Translation missing --]]
--[[ L["How often aura countdown text refreshes. Smooth updates ten times a second, Performance once a second. Normal keeps the standard rate."] = "How often aura countdown text refreshes. Smooth updates ten times a second, Performance once a second. Normal keeps the standard rate."--]] 
--[[Translation missing --]]
--[[ L["How often to check range (seconds). Lower = more responsive but higher CPU. Default: 0.5s"] = "How often to check range (seconds). Lower = more responsive but higher CPU. Default: 0.5s"--]] 
--[[Translation missing --]]
--[[ L["HOW SHOULD IT SHOW?"] = "HOW SHOULD IT SHOW?"--]] 
--[[Translation missing --]]
--[[ L["How the border colour mixes with whatever is behind it. Blend is normal. Add brightens and is what makes a colour glow. Modulate darkens. Disable ignores opacity entirely and draws the colour flat."] = "How the border colour mixes with whatever is behind it. Blend is normal. Add brightens and is what makes a colour glow. Modulate darkens. Disable ignores opacity entirely and draws the colour flat."--]] 
--[[Translation missing --]]
--[[ L["How the effect's colour mixes with what is behind it. Add brightens whatever it crosses, so a red effect reads orange over a yellow border — it is what makes a glow glow. Blend draws the colour exactly as picked. Default keeps this effect's original look."] = "How the effect's colour mixes with what is behind it. Add brightens whatever it crosses, so a red effect reads orange over a yellow border — it is what makes a glow glow. Blend draws the colour exactly as picked. Default keeps this effect's original look."--]] 
--[[Translation missing --]]
--[[ L["How the Filter Designer works"] = "How the Filter Designer works"--]] 
--[[Translation missing --]]
--[[ L["How the text sits inside its own box, once Anchor has decided where that box goes. Only visible on text wide enough to have slack — Anchor is what moves it around the element."] = "How the text sits inside its own box, once Anchor has decided where that box goes. Only visible on text wide enough to have slack — Anchor is what moves it around the element."--]] 
--[[Translation missing --]]
--[[ L["How the texture repeats. Auto uses the texture's own setting (DandersFrames' patterned textures repeat, everything else stretches); Off stretches it to fit; the others repeat it in those directions."] = "How the texture repeats. Auto uses the texture's own setting (DandersFrames' patterned textures repeat, everything else stretches); Off stretches it to fit; the others repeat it in those directions."--]] 
--[[Translation missing --]]
--[[ L["How this renders"] = "How this renders"--]] 
--[[Translation missing --]]
--[[ L["How this works"] = "How this works"--]] 
--[[Translation missing --]]
--[[ L["How visible the frame stays while the priest is in Spirit of Redemption."] = "How visible the frame stays while the priest is in Spirit of Redemption."--]] 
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
--[[Translation missing --]]
--[[ L["Icon side, spell name and timer sides, offsets."] = "Icon side, spell name and timer sides, offsets."--]] 
L["Icon Size"] = "Symbolgröße"
--[[Translation missing --]]
--[[ L["Icon size, how many, rows, borders, timers."] = "Icon size, how many, rows, borders, timers."--]] 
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
--[[ L["Icons and squares you placed yourself. You already chose these, so tooltips add less here."] = "Icons and squares you placed yourself. You already chose these, so tooltips add less here."--]] 
--[[Translation missing --]]
--[[ L["Icons Per Row"] = "Icons Per Row"--]] 
--[[Translation missing --]]
--[[ L["Identical on both frames."] = "Identical on both frames."--]] 
--[[Translation missing --]]
--[[ L["Identity & Roster"] = "Identity & Roster"--]] 
--[[Translation missing --]]
--[[ L["Identity gate: park/hide verdicts with reasons, latches, recovery"] = "Identity gate: park/hide verdicts with reasons, latches, recovery"--]] 
L["Ignore"] = "Ignorieren"
--[[Translation missing --]]
--[[ L["Ignore Full Health Fade"] = "Ignore Full Health Fade"--]] 
L["Import"] = "Importieren"
L["Import All"] = "Alles importieren"
L["Import All (%d)"] = "Alles importieren (%d)"
--[[Translation missing --]]
--[[ L["Import as Copy"] = "Import as Copy"--]] 
L["Import Buffs Tab Defaults"] = "Buffs-Tab-Standardwerte importieren"
--[[Translation missing --]]
--[[ L["Import cancelled"] = "Import cancelled"--]] 
L["Import Click Casting Profile"] = "Klick-Zaubern-Profil importieren"
--[[Translation missing --]]
--[[ L["Import Current Text Settings"] = "Import Current Text Settings"--]] 
L["Import failed"] = "Import fehlgeschlagen"
--[[Translation missing --]]
--[[ L["Import failed. Please try again or check for errors."] = "Import failed. Please try again or check for errors."--]] 
--[[Translation missing --]]
--[[ L["Import failed: %s"] = "Import failed: %s"--]] 
--[[Translation missing --]]
--[[ L["Import Filter"] = "Import Filter"--]] 
--[[Translation missing --]]
--[[ L["Import for"] = "Import for"--]] 
L["Import from Buffs Tab"] = "Aus Buffs-Tab importiere"
--[[Translation missing --]]
--[[ L["Import Profile"] = "Import Profile"--]] 
L["Import Selected"] = "Auswahl importieren"
L["Import Settings"] = "Einstellungen importieren"
--[[Translation missing --]]
--[[ L[ [=[Import settings into current profile?

]=] ] = [=[Import settings into current profile?

]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Import settings into current profile?

]=] ] = [=[Import settings into current profile?

]=]--]] 
L["Import String"] = "Zeichenfolge importieren"
L["Import Wizard"] = "Import-Assistent"
L["Import WoW Macros"] = "WoW-Makros importieren"
L["Import your existing Buffs tab settings as defaults for all auras. Compatible settings will be applied automatically."] = "Importiere deine bestehenden Buffs-Tab-Einstellungen als Standard für alle Auren. Kompatible Einstellungen werden automatisch übernommen."
L["Import/Export"] = "Import/Export"
--[[Translation missing --]]
--[[ L["Important"] = "Important"--]] 
--[[Translation missing --]]
--[[ L["Important Debuffs"] = "Important Debuffs"--]] 
--[[Translation missing --]]
--[[ L["Important Glow"] = "Important Glow"--]] 
L["Important Spells"] = "Wichtige Zauber"
L["Important Spells Only"] = "Nur wichtige Zauber"
--[[Translation missing --]]
--[[ L["Imported %d macro(s). "] = "Imported %d macro(s). "--]] 
L["Imported Profile"] = "Importiertes Profil"
--[[Translation missing --]]
--[[ L["Imported profile: %s"] = "Imported profile: %s"--]] 
L["Imported!"] = "Importiert!"
--[[Translation missing --]]
--[[ L["IMPROVED"] = "IMPROVED"--]] 
--[[Translation missing --]]
--[[ L["Improvements"] = "Improvements"--]] 
--[[Translation missing --]]
--[[ L["In a Group"] = "In a Group"--]] 
--[[Translation missing --]]
--[[ L["In a Pet Battle"] = "In a Pet Battle"--]] 
--[[Translation missing --]]
--[[ L["In a Vehicle"] = "In a Vehicle"--]] 
--[[Translation missing --]]
--[[ L["In an Instance"] = "In an Instance"--]] 
--[[Translation missing --]]
--[[ L["In Any Buff"] = "In Any Buff"--]] 
--[[Translation missing --]]
--[[ L["In Combat"] = "In Combat"--]] 
--[[Translation missing --]]
--[[ L["In Combat Frame Fade"] = "In Combat Frame Fade"--]] 
--[[Translation missing --]]
--[[ L["In Combat Only"] = "In Combat Only"--]] 
--[[Translation missing --]]
--[[ L["In Direct mode, all active big and external defensives are shown per unit (not just one). Adjust max count and layout on the Defensive Icon page."] = "In Direct mode, all active big and external defensives are shown per unit (not just one). Adjust max count and layout on the Defensive Icon page."--]] 
--[[Translation missing --]]
--[[ L["In Front of the Bars"] = "In Front of the Bars"--]] 
--[[Translation missing --]]
--[[ L["in Hybrid or Blizzard mode."] = "in Hybrid or Blizzard mode."--]] 
--[[Translation missing --]]
--[[ L["In My Buffs"] = "In My Buffs"--]] 
--[[Translation missing --]]
--[[ L["In Range Text"] = "In Range Text"--]] 
--[[Translation missing --]]
--[[ L["In Text mode the timer joins the status text and uses its font, colour and position."] = "In Text mode the timer joins the status text and uses its font, colour and position."--]] 
--[[Translation missing --]]
--[[ L["Include Portrait"] = "Include Portrait"--]] 
--[[Translation missing --]]
--[[ L["Include Realm Name"] = "Include Realm Name"--]] 
--[[Translation missing --]]
--[[ L["Incoming Heal"] = "Incoming Heal"--]] 
--[[Translation missing --]]
--[[ L["Incoming Heal From Me Only"] = "Incoming Heal From Me Only"--]] 
--[[Translation missing --]]
--[[ L["Incompatible Bindings"] = "Incompatible Bindings"--]] 
--[[Translation missing --]]
--[[ L["Indexing settings..."] = "Indexing settings..."--]] 
--[[Translation missing --]]
--[[ L["Indicator Info"] = "Indicator Info"--]] 
--[[Translation missing --]]
--[[ L["Indicators"] = "Indicators"--]] 
--[[Translation missing --]]
--[[ L["Indicators & Icons"] = "Indicators & Icons"--]] 
--[[Translation missing --]]
--[[ L["INFERRED TRACKING"] = "INFERRED TRACKING"--]] 
--[[Translation missing --]]
--[[ L["Info (All)"] = "Info (All)"--]] 
--[[Translation missing --]]
--[[ L["Inherit"] = "Inherit"--]] 
--[[Translation missing --]]
--[[ L["Inherit (Frame)"] = "Inherit (Frame)"--]] 
--[[Translation missing --]]
--[[ L["Inherit (Global)"] = "Inherit (Global)"--]] 
--[[Translation missing --]]
--[[ L["Inherited value: %s"] = "Inherited value: %s"--]] 
--[[Translation missing --]]
--[[ L["Initials"] = "Initials"--]] 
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
--[[ L["Inside cards: %d per row"] = "Inside cards: %d per row"--]] 
--[[Translation missing --]]
--[[ L["Inside dungeons, raids, arenas and battlegrounds the frames hold the in-combat opacity the whole visit — no fading out between pulls."] = "Inside dungeons, raids, arenas and battlegrounds the frames hold the in-combat opacity the whole visit — no fading out between pulls."--]] 
--[[Translation missing --]]
--[[ L["Inside Left"] = "Inside Left"--]] 
--[[Translation missing --]]
--[[ L["Inside Right"] = "Inside Right"--]] 
--[[Translation missing --]]
--[[ L["Instanced / PvP"] = "Instanced / PvP"--]] 
--[[Translation missing --]]
--[[ L["Instanced/PvP"] = "Instanced/PvP"--]] 
--[[Translation missing --]]
--[[ L["instead of Command for left click modifiers."] = "instead of Command for left click modifiers."--]] 
L["Integration"] = "Integration"
L["Integration (advanced):"] = "Integration (erweitert):"
L["Integrations"] = "Integrationen"
--[[Translation missing --]]
--[[ L["Interface"] = "Interface"--]] 
--[[Translation missing --]]
--[[ L["Interrupt Settings"] = "Interrupt Settings"--]] 
--[[Translation missing --]]
--[[ L["Interrupt Text"] = "Interrupt Text"--]] 
--[[Translation missing --]]
--[[ L["Interrupt Text Position"] = "Interrupt Text Position"--]] 
--[[Translation missing --]]
--[[ L["Interrupted"] = "Interrupted"--]] 
--[[Translation missing --]]
--[[ L["Interrupted / Failed"] = "Interrupted / Failed"--]] 
--[[Translation missing --]]
--[[ L["Interrupted Flash Duration"] = "Interrupted Flash Duration"--]] 
--[[Translation missing --]]
--[[ L["Interrupted Visual"] = "Interrupted Visual"--]] 
--[[Translation missing --]]
--[[ L["Interrupted: %s"] = "Interrupted: %s"--]] 
--[[Translation missing --]]
--[[ L["Interruptible"] = "Interruptible"--]] 
--[[Translation missing --]]
--[[ L["Interruptible Color"] = "Interruptible Color"--]] 
--[[Translation missing --]]
--[[ L["Interruptible First"] = "Interruptible First"--]] 
--[[Translation missing --]]
--[[ L["Invalid format (expected !DFC1! or DF01: header)"] = "Invalid format (expected !DFC1! or DF01: header)"--]] 
--[[Translation missing --]]
--[[ L["Invalid profile data"] = "Invalid profile data"--]] 
--[[Translation missing --]]
--[[ L["is already bound to:"] = "is already bound to:"--]] 
--[[Translation missing --]]
--[[ L["is secret-tracked"] = "is secret-tracked"--]] 
--[[Translation missing --]]
--[[ L["It is changing %d settings on your raid frames."] = "It is changing %d settings on your raid frames."--]] 
--[[Translation missing --]]
--[[ L["it must fit every ticked Show row. Boss and Magic shows only magic boss debuffs; ticked dispel types count as one."] = "it must fit every ticked Show row. Boss and Magic shows only magic boss debuffs; ticked dispel types count as one."--]] 
--[[Translation missing --]]
--[[ L["It records extra data every session. Turn it off unless you are reporting a bug."] = "It records extra data every session. Turn it off unless you are reporting a bug."--]] 
--[[Translation missing --]]
--[[ L["It shrinks to an icon you can hover or click to bring back."] = "It shrinks to an icon you can hover or click to bring back."--]] 
--[[Translation missing --]]
--[[ L["It times every frame update. Turn it off unless you are measuring performance. Takes effect after a reload."] = "It times every frame update. Turn it off unless you are measuring performance. Takes effect after a reload."--]] 
--[[Translation missing --]]
--[[ L["item"] = "item"--]] 
--[[Translation missing --]]
--[[ L["Item already in list"] = "Item already in list"--]] 
--[[Translation missing --]]
--[[ L["items"] = "items"--]] 
L["Items"] = "Gegenstände"
--[[Translation missing --]]
--[[ L["Join a raid group (2-5 players works best)"] = "Join a raid group (2-5 players works best)"--]] 
--[[Translation missing --]]
--[[ L["Join the DandersFrames Discord"] = "Join the DandersFrames Discord"--]] 
--[[Translation missing --]]
--[[ L["Just Reload"] = "Just Reload"--]] 
--[[Translation missing --]]
--[[ L["Justify H"] = "Justify H"--]] 
--[[Translation missing --]]
--[[ L["Justify V"] = "Justify V"--]] 
L["Keep Buffs"] = "Buffs behalten"
--[[Translation missing --]]
--[[ L["Keep Health Bar Inside Border"] = "Keep Health Bar Inside Border"--]] 
--[[Translation missing --]]
--[[ L["Keep Health Bar Inside Border is on (Frame page), so the resource bar keeps inside the border too"] = "Keep Health Bar Inside Border is on (Frame page), so the resource bar keeps inside the border too"--]] 
--[[Translation missing --]]
--[[ L["Keep important debuffs"] = "Keep important debuffs"--]] 
--[[Translation missing --]]
--[[ L["Keep when offline/left"] = "Keep when offline/left"--]] 
--[[Translation missing --]]
--[[ L["Keep when offline/left Tooltip"] = "Players you add yourself (drag, the role buttons, or Add Offline Player) always stay pinned. This only affects members added automatically by role: leave it on to keep them after they go offline or leave the group, or off to drop them from the set."--]] 
--[[Translation missing --]]
--[[ L["Keeps the bar inside the frame border. Leave off to keep the bar as long as the health bar, overlapping the frame border where the two meet."] = "Keeps the bar inside the frame border. Leave off to keep the bar as long as the health bar, overlapping the frame border where the two meet."--]] 
--[[Translation missing --]]
--[[ L["Keeps the link but shares nothing. Each frame keeps its current settings."] = "Keeps the link but shares nothing. Each frame keeps its current settings."--]] 
--[[Translation missing --]]
--[[ L["Keeps the resource bar exactly as long as the health bar, following the frame when it resizes. The matched size slider greys out while this is on; Thickness stays yours. Because the bar is pinned by its ends, the Anchor only takes effect along the other axis."] = "Keeps the resource bar exactly as long as the health bar, following the frame when it resizes. The matched size slider greys out while this is on; Thickness stays yours. Because the bar is pinned by its ends, the Anchor only takes effect along the other axis."--]] 
--[[Translation missing --]]
--[[ L["Keeps the resource bar the same width as the health bar it sits under, so it stays lined up when you resize the frame. The Width slider below greys out while this is on."] = "Keeps the resource bar the same width as the health bar it sits under, so it stays lined up when you resize the frame. The Width slider below greys out while this is on."--]] 
--[[Translation missing --]]
--[[ L["Keeps the wash inside the filled part of the health bar, so it shrinks as the unit takes damage instead of covering the empty section too."] = "Keeps the wash inside the filled part of the health bar, so it shrinks as the unit takes damage instead of covering the empty section too."--]] 
--[[Translation missing --]]
--[[ L["Key Already Bound"] = "Key Already Bound"--]] 
--[[Translation missing --]]
--[[ L["Key Used Elsewhere"] = "Key Used Elsewhere"--]] 
--[[Translation missing --]]
--[[ L["Kick Not Ready"] = "Kick Not Ready"--]] 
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
--[[ L["Last Party Frame"] = "Last Party Frame"--]] 
--[[Translation missing --]]
--[[ L["Last Raid Frame"] = "Last Raid Frame"--]] 
--[[Translation missing --]]
--[[ L["Last Unit"] = "Last Unit"--]] 
--[[Translation missing --]]
--[[ L["Later"] = "Later"--]] 
--[[Translation missing --]]
--[[ L["Layer"] = "Layer"--]] 
--[[Translation missing --]]
--[[ L["Layer 2: Pattern"] = "Layer 2: Pattern"--]] 
--[[Translation missing --]]
--[[ L["Layer 3: Shading"] = "Layer 3: Shading"--]] 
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
--[[ L["LAYOUT GROUPS"] = "LAYOUT GROUPS"--]] 
--[[Translation missing --]]
--[[ L["Layout Mode"] = "Layout Mode"--]] 
--[[Translation missing --]]
--[[ L["Layout Name"] = "Layout Name"--]] 
L["Layout:"] = "Layout:"
--[[Translation missing --]]
--[[ L["Layout: %s"] = "Layout: %s"--]] 
--[[Translation missing --]]
--[[ L["Leader Icon"] = "Leader Icon"--]] 
--[[Translation missing --]]
--[[ L["Leans the texture's stripes the other way."] = "Leans the texture's stripes the other way."--]] 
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
--[[ L["Left-click to select"] = "Left-click to select"--]] 
--[[Translation missing --]]
--[[ L["Left-Click:"] = "Left-Click:"--]] 
--[[Translation missing --]]
--[[ L["Left-click: Bind"] = "Left-click: Bind"--]] 
--[[Translation missing --]]
--[[ L["Let Masque Control Aura Borders"] = "Let Masque Control Aura Borders"--]] 
--[[Translation missing --]]
--[[ L["Let me configure it myself"] = "Let me configure it myself"--]] 
--[[Translation missing --]]
--[[ L["Level"] = "Level"--]] 
--[[Translation missing --]]
--[[ L["Level (Difficulty Color)"] = "Level (Difficulty Color)"--]] 
--[[Translation missing --]]
--[[ L["Limited Options"] = "Limited Options"--]] 
--[[Translation missing --]]
--[[ L["Line"] = "Line"--]] 
--[[Translation missing --]]
--[[ L["Lines below this level are not recorded at all, so raising it keeps a long capture readable and stops chatter evicting the part you need. Lowering it again only affects what is logged from that point on."] = "Lines below this level are not recorded at all, so raising it keeps a long capture readable and stops chatter evicting the part you need. Lowering it again only affects what is logged from that point on."--]] 
--[[Translation missing --]]
--[[ L["Link"] = "Link"--]] 
--[[Translation missing --]]
--[[ L[ [=[Link %s to %s?

%s's linked settings are copied to %s now, and from then on a change on either one changes the other.]=] ] = [=[Link %s to %s?

%s's linked settings are copied to %s now, and from then on a change on either one changes the other.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Link %s?

%s's %s settings are copied to %s now.]=] ] = [=[Link %s?

%s's %s settings are copied to %s now.]=]--]] 
--[[Translation missing --]]
--[[ L["Link Two Frames"] = "Link Two Frames"--]] 
--[[Translation missing --]]
--[[ L["Link two frames so that changing one also changes the other. For each part of the frame, choose what the two frames share."] = "Link two frames so that changing one also changes the other. For each part of the frame, choose what the two frames share."--]] 
--[[Translation missing --]]
--[[ L["Link: %s"] = "Link: %s"--]] 
--[[Translation missing --]]
--[[ L["Linked by default"] = "Linked by default"--]] 
--[[Translation missing --]]
--[[ L["LINKED FILTERS"] = "LINKED FILTERS"--]] 
--[[Translation missing --]]
--[[ L["Linked Frames"] = "Linked Frames"--]] 
--[[Translation missing --]]
--[[ L["Linked frames, back to just the default Player and Target link"] = "Linked frames, back to just the default Player and Target link"--]] 
--[[Translation missing --]]
--[[ L["Linked Settings"] = "Linked Settings"--]] 
--[[Translation missing --]]
--[[ L["Linked to %s — %s. Linked settings changed here also change %s."] = "Linked to %s — %s. Linked settings changed here also change %s."--]] 
--[[Translation missing --]]
--[[ L["linked with"] = "linked with"--]] 
--[[Translation missing --]]
--[[ L["List"] = "List"--]] 
--[[Translation missing --]]
--[[ L["list debug commands (on/off toggles debug logging)"] = "list debug commands (on/off toggles debug logging)"--]] 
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
--[[ L["Lock them so they can't be dragged by accident."] = "Lock them so they can't be dragged by accident."--]] 
--[[Translation missing --]]
--[[ L["lock/unlock party frames"] = "lock/unlock party frames"--]] 
--[[Translation missing --]]
--[[ L["lock/unlock raid frames"] = "lock/unlock raid frames"--]] 
--[[Translation missing --]]
--[[ L["Locked by Auto Layout"] = "Locked by Auto Layout"--]] 
--[[Translation missing --]]
--[[ L["Log entries: %d"] = "Log entries: %d"--]] 
--[[Translation missing --]]
--[[ L["Log Viewer"] = "Log Viewer"--]] 
--[[Translation missing --]]
--[[ L["Logged Categories"] = "Logged Categories"--]] 
--[[Translation missing --]]
--[[ L["Login Message"] = "Login Message"--]] 
--[[Translation missing --]]
--[[ L["Look"] = "Look"--]] 
--[[Translation missing --]]
--[[ L["Loop Interval (sec)"] = "Loop Interval (sec)"--]] 
L["Low"] = "Niedrig"
--[[Translation missing --]]
--[[ L["Low Health (0%)"] = "Low Health (0%)"--]] 
--[[Translation missing --]]
--[[ L["Lua script errors and pcall failures"] = "Lua script errors and pcall failures"--]] 
--[[Translation missing --]]
--[[ L["Lunar Power"] = "Lunar Power"--]] 
--[[Translation missing --]]
--[[ L["Mac Limitation"] = "Mac Limitation"--]] 
L["Macro Options:"] = "Makro-Optionen:"
--[[Translation missing --]]
--[[ L["Macro text exceeds 255 characters"] = "Macro text exceeds 255 characters"--]] 
L["Macro Text:"] = "Makrotext:"
--[[Translation missing --]]
--[[ L["Macro: "] = "Macro: "--]] 
L["Macros"] = "Makros"
--[[Translation missing --]]
--[[ L["Maelstrom"] = "Maelstrom"--]] 
L["Mage"] = "Magier"
L["Magic"] = "Magischer"
--[[Translation missing --]]
--[[ L["Magic debuffs, whoever can dispel them."] = "Magic debuffs, whoever can dispel them."--]] 
--[[Translation missing --]]
--[[ L["Major defensive cooldowns like Divine Shield, Ice Block, or Barkskin."] = "Major defensive cooldowns like Divine Shield, Ice Block, or Barkskin."--]] 
L["Make icons click-through for external click-casting addons. Not needed for DF built-in click-casting."] = "Mache Symbole durchklickbar für externe Klickzauber Addons. Nicht nötig für das eingebaute DF Klickzaubern."
--[[Translation missing --]]
--[[ L["Make Own Template"] = "Make Own Template"--]] 
--[[Translation missing --]]
--[[ L["Makes boss, role and priority debuffs stand out in the normal debuff row."] = "Makes boss, role and priority debuffs stand out in the normal debuff row."--]] 
--[[Translation missing --]]
--[[ L["Makes this binding work everywhere, consuming the keybind."] = "Makes this binding work everywhere, consuming the keybind."--]] 
L["Mana"] = "Mana"
--[[Translation missing --]]
--[[ L["Manage"] = "Manage"--]] 
--[[Translation missing --]]
--[[ L["Manage Filters"] = "Manage Filters"--]] 
--[[Translation missing --]]
--[[ L["Manage modules"] = "Manage modules"--]] 
--[[Translation missing --]]
--[[ L["Manage Profiles"] = "Manage Profiles"--]] 
L["Marching Ants"] = "Ameisenstraße"
--[[Translation missing --]]
--[[ L["Mark nicknames"] = "Mark nicknames"--]] 
L["Mark of the Wild (Druid)"] = "Mal der Wildnis (Druide)"
--[[Translation missing --]]
--[[ L["Marker"] = "Marker"--]] 
--[[Translation missing --]]
--[[ L["Marker Color"] = "Marker Color"--]] 
--[[Translation missing --]]
--[[ L["Marker Corner"] = "Marker Corner"--]] 
--[[Translation missing --]]
--[[ L["Marker Offset X"] = "Marker Offset X"--]] 
--[[Translation missing --]]
--[[ L["Marker Offset Y"] = "Marker Offset Y"--]] 
--[[Translation missing --]]
--[[ L["Marker Size"] = "Marker Size"--]] 
--[[Translation missing --]]
--[[ L["Marker style"] = "Marker style"--]] 
--[[Translation missing --]]
--[[ L["Marker Symbol Color"] = "Marker Symbol Color"--]] 
--[[Translation missing --]]
--[[ L["Markers"] = "Markers"--]] 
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
--[[ L["Match ALL groups"] = "Match ALL groups"--]] 
--[[Translation missing --]]
--[[ L["Match ANY group"] = "Match ANY group"--]] 
--[[Translation missing --]]
--[[ L["Match Frame Height"] = "Match Frame Height"--]] 
--[[Translation missing --]]
--[[ L["Match Frame Width"] = "Match Frame Width"--]] 
--[[Translation missing --]]
--[[ L["Match Health Bar Height"] = "Match Health Bar Height"--]] 
--[[Translation missing --]]
--[[ L["Match Health Bar Width"] = "Match Health Bar Width"--]] 
--[[Translation missing --]]
--[[ L["Match Health Bar Width/Height"] = "Match Health Bar Width/Height"--]] 
--[[Translation missing --]]
--[[ L["Match Icon Size"] = "Match Icon Size"--]] 
L["Match Owner Height"] = "Höhe an Besitzer anpassen"
L["Match Owner Width"] = "Breite an Besitzer anpassen"
--[[Translation missing --]]
--[[ L["Matched (not applied)"] = "Matched (not applied)"--]] 
--[[Translation missing --]]
--[[ L["Material Icons Preview"] = "Material Icons Preview"--]] 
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
--[[ L["Max Symbols"] = "Max Symbols"--]] 
--[[Translation missing --]]
--[[ L["Max Text Width"] = "Max Text Width"--]] 
--[[Translation missing --]]
--[[ L["Maximum saved colors reached (%d)"] = "Maximum saved colors reached (%d)"--]] 
L["Medium"] = "Mittel"
--[[Translation missing --]]
--[[ L["Medium Health (50%)"] = "Medium Health (50%)"--]] 
--[[Translation missing --]]
--[[ L["Melee DPS"] = "Melee DPS"--]] 
--[[Translation missing --]]
--[[ L["Members"] = "Members"--]] 
L["MEMBERS"] = "MITGLIEDER"
--[[Translation missing --]]
--[[ L["Menu"] = "Menu"--]] 
--[[Translation missing --]]
--[[ L["Middle"] = "Middle"--]] 
--[[Translation missing --]]
--[[ L["Middle Click"] = "Middle Click"--]] 
--[[Translation missing --]]
--[[ L["Min Stacks to Show"] = "Min Stacks to Show"--]] 
--[[Translation missing --]]
--[[ L["Minimal"] = "Minimal"--]] 
--[[Translation missing --]]
--[[ L["Minimap"] = "Minimap"--]] 
--[[Translation missing --]]
--[[ L["Minimum Log Level"] = "Minimum Log Level"--]] 
--[[Translation missing --]]
--[[ L["Minutes"] = "Minutes"--]] 
--[[Translation missing --]]
--[[ L["Mirror"] = "Mirror"--]] 
--[[Translation missing --]]
--[[ L["Mirror All"] = "Mirror All"--]] 
--[[Translation missing --]]
--[[ L["Mirrored"] = "Mirrored"--]] 
--[[Translation missing --]]
--[[ L["Missing Buff"] = "Missing Buff"--]] 
L["Missing Buff Alpha"] = "Deckkraft bei fehlendem Buff"
L["Missing Buffs"] = "Fehlende Buffs"
L["Missing Health"] = "Fehlendes Leben"
L["Missing Health Alpha"] = "Deckkraft für fehlendes Leben"
L["Missing Health Color"] = "Farbe für fehlendes Leben"
--[[Translation missing --]]
--[[ L["Missing Health Gradient"] = "Missing Health Gradient"--]] 
L["Missing Health Only"] = "Nur fehlendes Leben"
L["Missing Health Texture"] = "Textur für fehlendes Leben"
--[[Translation missing --]]
--[[ L["Missing textures"] = "Missing textures"--]] 
--[[Translation missing --]]
--[[ L["Missing Trigger"] = "Missing Trigger"--]] 
--[[Translation missing --]]
--[[ L["Mod"] = "Mod"--]] 
L["Mode"] = "Modus"
--[[Translation missing --]]
--[[ L["Modified"] = "Modified"--]] 
--[[Translation missing --]]
--[[ L["Modulate"] = "Modulate"--]] 
--[[Translation missing --]]
--[[ L["Modules"] = "Modules"--]] 
--[[Translation missing --]]
--[[ L["Modules page"] = "Modules page"--]] 
L["Monk"] = "Mönch"
--[[Translation missing --]]
--[[ L["Monochrome"] = "Monochrome"--]] 
--[[Translation missing --]]
--[[ L["Monochrome Outline"] = "Monochrome Outline"--]] 
--[[Translation missing --]]
--[[ L["Monochrome Thick Outline"] = "Monochrome Thick Outline"--]] 
--[[Translation missing --]]
--[[ L["Most Urgent"] = "Most Urgent"--]] 
--[[Translation missing --]]
--[[ L["Mounted"] = "Mounted"--]] 
L["Mouse 4"] = "Maus 4"
L["Mouse 5"] = "Maus 5"
L["Mouse 6"] = "Maus 6"
L["Mouse 7"] = "Maus 7"
L["Mouse 8"] = "Maus 8"
L["Mouseover"] = "Mausover"
L["Mouseover → Target (Harmful)"] = "Mausover → Ziel (Schädlich)"
L["Mouseover → Target (Helpful)"] = "Mausover → Ziel (Hilfreich)"
L["Mouseover → Target → Self (Helpful)"] = "Mausover → Ziel → Selbst (Hilfreich)"
L["Mouseover Only (Helpful)"] = "Nur Mausover (Hilfreich)"
--[[Translation missing --]]
--[[ L["Move this ring one step in."] = "Move this ring one step in."--]] 
--[[Translation missing --]]
--[[ L["Move this ring one step out."] = "Move this ring one step out."--]] 
--[[Translation missing --]]
--[[ L["Movement"] = "Movement"--]] 
--[[Translation missing --]]
--[[ L["Moves the effect in or out from the edge, independently of the border. Push it outward to make a glow spill past the frame."] = "Moves the effect in or out from the edge, independently of the border. Push it outward to make a glow spill past the frame."--]] 
--[[Translation missing --]]
--[[ L["Moves the glow to the opposite side (no HP side instead of max HP side)."] = "Moves the glow to the opposite side (no HP side instead of max HP side)."--]] 
--[[Translation missing --]]
--[[ L["Moves the lower piece (the tail) left or right on its own."] = "Moves the lower piece (the tail) left or right on its own."--]] 
--[[Translation missing --]]
--[[ L["Moving frames needs it. Enable DandersMover in the AddOns list, then reload."] = "Moving frames needs it. Enable DandersMover in the AddOns list, then reload."--]] 
--[[Translation missing --]]
--[[ L["Multi Select"] = "Multi Select"--]] 
--[[Translation missing --]]
--[[ L["Multiple bindings on the same key may not work as expected. Save anyway?"] = "Multiple bindings on the same key may not work as expected. Save anyway?"--]] 
--[[Translation missing --]]
--[[ L["Multiple effects color the background. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."] = "Multiple effects color the background. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."--]] 
--[[Translation missing --]]
--[[ L["Multiple effects color the health bar. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."] = "Multiple effects color the health bar. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."--]] 
--[[Translation missing --]]
--[[ L["Multiply (MOD)"] = "Multiply (MOD)"--]] 
--[[Translation missing --]]
--[[ L["Music"] = "Music"--]] 
--[[Translation missing --]]
--[[ L["My added"] = "My added"--]] 
--[[Translation missing --]]
--[[ L["My Auras First"] = "My Auras First"--]] 
--[[Translation missing --]]
--[[ L["My Buffs"] = "My Buffs"--]] 
--[[Translation missing --]]
--[[ L["My Group First"] = "My Group First"--]] 
--[[Translation missing --]]
--[[ L["My Heals"] = "My Heals"--]] 
--[[Translation missing --]]
--[[ L["My Heals Color"] = "My Heals Color"--]] 
--[[Translation missing --]]
--[[ L["My Party Frame"] = "My Party Frame"--]] 
--[[Translation missing --]]
--[[ L["My Raid Frame"] = "My Raid Frame"--]] 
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
--[[ L["Name Format"] = "Name Format"--]] 
--[[Translation missing --]]
--[[ L["Name Precedence"] = "Name Precedence"--]] 
--[[Translation missing --]]
--[[ L["Name precedence"] = "Name precedence"--]] 
--[[Translation missing --]]
--[[ L["Name Text"] = "Name Text"--]] 
--[[Translation missing --]]
--[[ L["Name Text Alpha"] = "Name Text Alpha"--]] 
--[[Translation missing --]]
--[[ L["Name Text Color"] = "Name Text Color"--]] 
--[[Translation missing --]]
--[[ L["Name the duplicated filter:"] = "Name the duplicated filter:"--]] 
--[[Translation missing --]]
--[[ L["Name the duplicated preset:"] = "Name the duplicated preset:"--]] 
--[[Translation missing --]]
--[[ L["Name the duplicated template:"] = "Name the duplicated template:"--]] 
--[[Translation missing --]]
--[[ L["Name the new filter:"] = "Name the new filter:"--]] 
--[[Translation missing --]]
--[[ L["Name the new preset:"] = "Name the new preset:"--]] 
--[[Translation missing --]]
--[[ L["Name the new template:"] = "Name the new template:"--]] 
--[[Translation missing --]]
--[[ L["Name X Offset"] = "Name X Offset"--]] 
--[[Translation missing --]]
--[[ L["Name Y Offset"] = "Name Y Offset"--]] 
L["Name:"] = "Name:"
--[[Translation missing --]]
--[[ L["Names on frames decided by"] = "Names on frames decided by"--]] 
--[[Translation missing --]]
--[[ L["Need support? Join our Discord"] = "Need support? Join our Discord"--]] 
--[[Translation missing --]]
--[[ L["Needs attention"] = "Needs attention"--]] 
--[[Translation missing --]]
--[[ L["Needs re-link"] = "Needs re-link"--]] 
--[[Translation missing --]]
--[[ L["Needs the current game build — these sound triggers aren't available on this client yet."] = "Needs the current game build — these sound triggers aren't available on this client yet."--]] 
--[[Translation missing --]]
--[[ L["Neutral"] = "Neutral"--]] 
--[[Translation missing --]]
--[[ L["Never"] = "Never"--]] 
--[[Translation missing --]]
--[[ L["Never checked on tanks. Off by default: on some game versions Salvation replaces your other blessing on that player."] = "Never checked on tanks. Off by default: on some game versions Salvation replaces your other blessing on that player."--]] 
--[[Translation missing --]]
--[[ L["Never light the overlay for Bleed effects, including a Dwarf's own Stoneform bleeds."] = "Never light the overlay for Bleed effects, including a Dwarf's own Stoneform bleeds."--]] 
--[[Translation missing --]]
--[[ L["Never light the overlay for Curse debuffs."] = "Never light the overlay for Curse debuffs."--]] 
--[[Translation missing --]]
--[[ L["Never light the overlay for Disease debuffs."] = "Never light the overlay for Disease debuffs."--]] 
--[[Translation missing --]]
--[[ L["Never light the overlay for Magic debuffs."] = "Never light the overlay for Magic debuffs."--]] 
--[[Translation missing --]]
--[[ L["Never light the overlay for Poison debuffs."] = "Never light the overlay for Poison debuffs."--]] 
--[[Translation missing --]]
--[[ L["Never linked: where each frame sits on screen, and whether it uses DandersFrames or Blizzard's frame."] = "Never linked: where each frame sits on screen, and whether it uses DandersFrames or Blizzard's frame."--]] 
--[[Translation missing --]]
--[[ L["NEW"] = "NEW"--]] 
L["New"] = "Neu"
--[[Translation missing --]]
--[[ L["New Binding"] = "New Binding"--]] 
--[[Translation missing --]]
--[[ L["New Feature"] = "New Feature"--]] 
L["New Feature: Frame Border Overlay"] = "Neue Funktion: Rahmenrand-Überlagerun"
--[[Translation missing --]]
--[[ L["New Features"] = "New Features"--]] 
--[[Translation missing --]]
--[[ L["New Option"] = "New Option"--]] 
--[[Translation missing --]]
--[[ L["New Profile"] = "New Profile"--]] 
--[[Translation missing --]]
--[[ L["New question"] = "New question"--]] 
--[[Translation missing --]]
--[[ L["Newest First"] = "Newest First"--]] 
L["Next"] = "Weiter"
--[[Translation missing --]]
--[[ L["Next Part"] = "Next Part"--]] 
--[[Translation missing --]]
--[[ L["Nickname"] = "Nickname"--]] 
--[[Translation missing --]]
--[[ L["Nickname Settings"] = "Nickname Settings"--]] 
--[[Translation missing --]]
--[[ L["Nicknames"] = "Nicknames"--]] 
--[[Translation missing --]]
--[[ L["Nicknames are account-wide — shared across every character and profile, on both Party and Raid."] = "Nicknames are account-wide — shared across every character and profile, on both Party and Raid."--]] 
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
--[[ L["No bars"] = "No bars"--]] 
--[[Translation missing --]]
--[[ L["No bindings to clear."] = "No bindings to clear."--]] 
--[[Translation missing --]]
--[[ L["No Boss Debuffs"] = "No Boss Debuffs"--]] 
--[[Translation missing --]]
--[[ L["no branch"] = "no branch"--]] 
--[[Translation missing --]]
--[[ L["No built-in spell list on WoW Forever yet. Create a custom filter, then add spells by ID."] = "No built-in spell list on WoW Forever yet. Create a custom filter, then add spells by ID."--]] 
L["No built-in wizards available yet. Check back after updates!"] = "Derzeit sind keine integrierten Assistenten verfügbar. Schau nach einem Update erneut vorbei!"
--[[Translation missing --]]
--[[ L["No categories selected"] = "No categories selected"--]] 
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
Add one from a spell or a filter above.]=] ] = [=[No effects configured yet.
Add one from a spell or a filter above.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[No effects configured yet.
Pick a style above to get started.]=] ] = [=[No effects configured yet.
Pick a style above to get started.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = ""--]] 
--[[Translation missing --]]
--[[ L[ [=[No effects configured yet.
Pick a style above to get started.]=] ] = [=[No effects configured yet.
Pick a style above to get started.]=]--]] 
--[[Translation missing --]]
--[[ L["No filters available"] = "No filters available"--]] 
--[[Translation missing --]]
--[[ L["No filters linked yet"] = "No filters linked yet"--]] 
--[[Translation missing --]]
--[[ L["No frames are linked. Use Link Two Frames to link two."] = "No frames are linked. Use Link Two Frames to link two."--]] 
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
--[[ L["No position settings"] = "No position settings"--]] 
--[[Translation missing --]]
--[[ L["No profile to export"] = "No profile to export"--]] 
--[[Translation missing --]]
--[[ L["No recent colors yet"] = "No recent colors yet"--]] 
--[[Translation missing --]]
--[[ L["No results found"] = "No results found"--]] 
--[[Translation missing --]]
--[[ L["No saved colors yet"] = "No saved colors yet"--]] 
--[[Translation missing --]]
--[[ L["No saved position to reset to."] = "No saved position to reset to."--]] 
--[[Translation missing --]]
--[[ L["No script to run."] = "No script to run."--]] 
--[[Translation missing --]]
--[[ L[ [=[No settings found.
Try different keywords.]=] ] = [=[No settings found.
Try different keywords.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[No settings found.
Try different keywords.]=] ] = [=[No settings found.
Try different keywords.]=]--]] 
--[[Translation missing --]]
--[[ L["No sound file selected. Choose a sound from the dropdown or enter a custom path."] = "No sound file selected. Choose a sound from the dropdown or enter a custom path."--]] 
--[[Translation missing --]]
--[[ L["No spells available for this class"] = "No spells available for this class"--]] 
--[[Translation missing --]]
--[[ L["No text elements yet. Click '+ Add Text Element' to create one."] = "No text elements yet. Click '+ Add Text Element' to create one."--]] 
--[[Translation missing --]]
--[[ L["No thanks"] = "No thanks"--]] 
--[[Translation missing --]]
--[[ L[ [=[No trackable spells found for this spec.

You can select a different spec using the dropdown above.]=] ] = [=[No trackable spells found for this spec.

You can select a different spec using the dropdown above.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[No trackable spells found for this spec.

You can select a different spec using the dropdown above.]=] ] = [=[No trackable spells found for this spec.

You can select a different spec using the dropdown above.]=]--]] 
L["No wizard selected. Go to 'My Wizards' tab to select or create a wizard first."] = "Kein Assistent ausgewählt. Wechsle zuerst zum Reiter „Meine Assistenten“, um einen Assistenten auszuwählen oder zu erstellen."
--[[Translation missing --]]
--[[ L["Noisy category"] = "Noisy category"--]] 
L["None"] = "Nichts"
--[[Translation missing --]]
--[[ L["None (no clamping)"] = "None (no clamping)"--]] 
--[[Translation missing --]]
--[[ L["None / Physical"] = "None / Physical"--]] 
--[[Translation missing --]]
--[[ L["None active (using global settings)"] = "None active (using global settings)"--]] 
--[[Translation missing --]]
--[[ L["Non-Player"] = "Non-Player"--]] 
--[[Translation missing --]]
--[[ L["Non-Player Debuffs"] = "Non-Player Debuffs"--]] 
--[[Translation missing --]]
--[[ L["Normal"] = "Normal"--]] 
--[[Translation missing --]]
--[[ L["Normal (BLEND)"] = "Normal (BLEND)"--]] 
--[[Translation missing --]]
--[[ L["Normal Dispels"] = "Normal Dispels"--]] 
--[[Translation missing --]]
--[[ L["Northern Sky Raid Tools can also show nicknames on DandersFrames frames. Choose which one decides the names shown here."] = "Northern Sky Raid Tools can also show nicknames on DandersFrames frames. Choose which one decides the names shown here."--]] 
--[[Translation missing --]]
--[[ L["Not available for Debuffs. Use Layout Groups instead."] = "Not available for Debuffs. Use Layout Groups instead."--]] 
--[[Translation missing --]]
--[[ L["Not available on a Power Infusion Helper signal."] = "Not available on a Power Infusion Helper signal."--]] 
--[[Translation missing --]]
--[[ L["Not Available on Raid Frames"] = "Not Available on Raid Frames"--]] 
--[[Translation missing --]]
--[[ L["Not available while this effect has more than one condition group."] = "Not available while this effect has more than one condition group."--]] 
--[[Translation missing --]]
--[[ L["Not Cancelable"] = "Not Cancelable"--]] 
--[[Translation missing --]]
--[[ L["Not everything is listed: a few controls and ordered lists are not tracked here."] = "Not everything is listed: a few controls and ordered lists are not tracked here."--]] 
--[[Translation missing --]]
--[[ L["Not for filters"] = "Not for filters"--]] 
--[[Translation missing --]]
--[[ L["Not in a raid group"] = "Not in a raid group"--]] 
--[[Translation missing --]]
--[[ L["not in database"] = "not in database"--]] 
--[[Translation missing --]]
--[[ L["Not in use"] = "Not in use"--]] 
--[[Translation missing --]]
--[[ L["Not Interruptible"] = "Not Interruptible"--]] 
--[[Translation missing --]]
--[[ L["Not linked. Each frame has its own."] = "Not linked. Each frame has its own."--]] 
--[[Translation missing --]]
--[[ L["Not linked. Each frame keeps its own setting."] = "Not linked. Each frame keeps its own setting."--]] 
--[[Translation missing --]]
--[[ L["Not needed"] = "Not needed"--]] 
--[[Translation missing --]]
--[[ L["Not Now"] = "Not Now"--]] 
--[[Translation missing --]]
--[[ L["Not reset: %s"] = "Not reset: %s"--]] 
--[[Translation missing --]]
--[[ L["Not Set"] = "Not Set"--]] 
--[[Translation missing --]]
--[[ L["Not used yet — pick it on a page that shows auras"] = "Not used yet — pick it on a page that shows auras"--]] 
--[[Translation missing --]]
--[[ L["Note"] = "Note"--]] 
--[[Translation missing --]]
--[[ L["Note: Cmd + Left Click unavailable on Mac"] = "Note: Cmd + Left Click unavailable on Mac"--]] 
L["Note: Font sizes are not changed. Adjust sizes in each element's page."] = "Notiz: Schriftgröße wird nicht geändert. Passe die Größe in den einzelnen Element Seiten an."
--[[Translation missing --]]
--[[ L["Note: Some imported spells may not work with your current class/spec"] = "Note: Some imported spells may not work with your current class/spec"--]] 
--[[Translation missing --]]
--[[ L["Nothing is displayed for dispellable debuffs."] = "Nothing is displayed for dispellable debuffs."--]] 
--[[Translation missing --]]
--[[ L["Nothing ticked — this indicator will not show."] = "Nothing ticked — this indicator will not show."--]] 
--[[Translation missing --]]
--[[ L["Notice"] = "Notice"--]] 
--[[Translation missing --]]
--[[ L["Notifications"] = "Notifications"--]] 
--[[Translation missing --]]
--[[ L["Notify me when a newer version is available"] = "Notify me when a newer version is available"--]] 
L["Off"] = "Aus"
--[[Translation missing --]]
--[[ L["Off (Stretch)"] = "Off (Stretch)"--]] 
--[[Translation missing --]]
--[[ L["Off Mode"] = "Off Mode"--]] 
--[[Translation missing --]]
--[[ L["Off: the helper watches everyone. Your list is kept for next time."] = "Off: the helper watches everyone. Your list is kept for next time."--]] 
--[[Translation missing --]]
--[[ L["Off: the helper works wherever you are."] = "Off: the helper works wherever you are."--]] 
--[[Translation missing --]]
--[[ L["Off: the helper's effects only appear while your Power Infusion is off cooldown."] = "Off: the helper's effects only appear while your Power Infusion is off cooldown."--]] 
--[[Translation missing --]]
--[[ L["Off: the Power Infusion icon, on everyone worth infusing. On: the buff they actually used — one of them, if several are up at once."] = "Off: the Power Infusion icon, on everyone worth infusing. On: the buff they actually used — one of them, if several are up at once."--]] 
--[[Translation missing --]]
--[[ L["Off: this aura shares the frame's single border. If two auras both want it, the higher Priority one shows."] = "Off: this aura shares the frame's single border. If two auras both want it, the higher Priority one shows."--]] 
--[[Translation missing --]]
--[[ L["Offensive Cooldowns"] = "Offensive Cooldowns"--]] 
--[[Translation missing --]]
--[[ L["Offline"] = "Offline"--]] 
--[[Translation missing --]]
--[[ L["Offset X"] = "Offset X"--]] 
--[[Translation missing --]]
--[[ L["Offset Y"] = "Offset Y"--]] 
--[[Translation missing --]]
--[[ L["OK"] = "OK"--]] 
--[[Translation missing --]]
--[[ L["Okay"] = "Okay"--]] 
--[[Translation missing --]]
--[[ L["Oldest First"] = "Oldest First"--]] 
--[[Translation missing --]]
--[[ L["On"] = "On"--]] 
--[[Translation missing --]]
--[[ L["On the Health Ring"] = "On the Health Ring"--]] 
--[[Translation missing --]]
--[[ L["On Top of Health Bar"] = "On Top of Health Bar"--]] 
--[[Translation missing --]]
--[[ L["On Top of Health Bar draws the resource bar over the health bar, wherever Anchor and the offsets put it. The other choices run it along that side of the frame and shorten the health bar to make room, so the health bar can't show through when the frame fades. Frames that don't show a resource bar keep the whole health bar."] = "On Top of Health Bar draws the resource bar over the health bar, wherever Anchor and the offsets put it. The other choices run it along that side of the frame and shorten the health bar to make room, so the health bar can't show through when the frame fades. Frames that don't show a resource bar keep the whole health bar."--]] 
--[[Translation missing --]]
--[[ L["On: it draws its own border alongside the others. Give them different Insets so they nest instead of covering each other."] = "On: it draws its own border alongside the others. Give them different Insets so they nest instead of covering each other."--]] 
--[[Translation missing --]]
--[[ L["On: nothing shows until you are in combat. Independent of the cooldown setting above -- both have to pass."] = "On: nothing shows until you are in combat. Independent of the cooldown setting above -- both have to pass."--]] 
--[[Translation missing --]]
--[[ L["On: only the players listed below. An empty list still means everyone."] = "On: only the players listed below. An empty list still means everyone."--]] 
--[[Translation missing --]]
--[[ L["On: they appear even while it is on cooldown."] = "On: they appear even while it is on cooldown."--]] 
--[[Translation missing --]]
--[[ L["One icon per cooldown they have up, each showing its own."] = "One icon per cooldown they have up, each showing its own."--]] 
--[[Translation missing --]]
--[[ L["ones you can dispel."] = "ones you can dispel."--]] 
--[[Translation missing --]]
--[[ L["Only All Debuffs shows every debuff: all the categories combined still miss some debuffs."] = "Only All Debuffs shows every debuff: all the categories combined still miss some debuffs."--]] 
--[[Translation missing --]]
--[[ L["Only changed settings will be saved"] = "Only changed settings will be saved"--]] 
L["Only Dispellable Debuffs"] = "Nur bannbare Debuffs"
--[[Translation missing --]]
--[[ L["Only for position and direction."] = "Only for position and direction."--]] 
--[[Translation missing --]]
--[[ L["Only highlight threat while YOU are tanking. As a healer or damage dealer the highlight stays off entirely."] = "Only highlight threat while YOU are tanking. As a healer or damage dealer the highlight stays off entirely."--]] 
--[[Translation missing --]]
--[[ L["Only in a Raid Group"] = "Only in a Raid Group"--]] 
L["Only My Buffs"] = "Nur meine Buffs"
--[[Translation missing --]]
--[[ L["Only on My Frame"] = "Only on My Frame"--]] 
--[[Translation missing --]]
--[[ L["Only plays while the helper is showing."] = "Only plays while the helper is showing."--]] 
L["Only show buffs that you cast. Applies to all buff filters."] = "Zeigt nur Buffs, die du gewirkt hast. Gilt für alle Buff-Filter."
--[[Translation missing --]]
--[[ L["Only show casts from enemies that are in combat. Filters out idle mobs casting nearby."] = "Only show casts from enemies that are in combat. Filters out idle mobs casting nearby."--]] 
--[[Translation missing --]]
--[[ L["Only show other players' casts of these buffs."] = "Only show other players' casts of these buffs."--]] 
--[[Translation missing --]]
--[[ L["Only show this effect for other players' casts of the buff."] = "Only show this effect for other players' casts of the buff."--]] 
--[[Translation missing --]]
--[[ L["Only show this effect on your own frame. Use it for self-buffs such as Inner Fire."] = "Only show this effect on your own frame. Use it for self-buffs such as Inner Fire."--]] 
--[[Translation missing --]]
--[[ L["Only show this while the mouse is over the frame, fading in and out."] = "Only show this while the mouse is over the frame, fading in and out."--]] 
--[[Translation missing --]]
--[[ L["Only Show When Tanking"] = "Only Show When Tanking"--]] 
--[[Translation missing --]]
--[[ L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = [=[Only the active layout can be edited
while auto layouts are running.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = [=[Only the active layout can be edited
while auto layouts are running.]=]--]] 
--[[Translation missing --]]
--[[ L["Only the aura on the caster can be blacklisted. The aura on the target cannot be blacklisted due to Blizzard limitations."] = "Only the aura on the caster can be blacklisted. The aura on the target cannot be blacklisted due to Blizzard limitations."--]] 
--[[Translation missing --]]
--[[ L["Only the current click-casting profile, %s, is reset. Your other click-casting profiles are untouched."] = "Only the current click-casting profile, %s, is reset. Your other click-casting profiles are untouched."--]] 
--[[Translation missing --]]
--[[ L["Only the current profile, %s, is reset. Your other profiles are untouched."] = "Only the current profile, %s, is reset. Your other profiles are untouched."--]] 
--[[Translation missing --]]
--[[ L["Only used when the frames wrap into more than one row"] = "Only used when the frames wrap into more than one row"--]] 
--[[Translation missing --]]
--[[ L["Only watch these players"] = "Only watch these players"--]] 
L["OOC"] = "AdK"
--[[Translation missing --]]
--[[ L["OOR"] = "OOR"--]] 
--[[Translation missing --]]
--[[ L["Opacity"] = "Opacity"--]] 
--[[Translation missing --]]
--[[ L["Opacity of every unit frame. Multiplies with the out-of-range and health fades."] = "Opacity of every unit frame. Multiplies with the out-of-range and health fades."--]] 
--[[Translation missing --]]
--[[ L["Open"] = "Open"--]] 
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
--[[ L["Open it in the Filter Designer."] = "Open it in the Filter Designer."--]] 
--[[Translation missing --]]
--[[ L["Open Menu"] = "Open Menu"--]] 
--[[Translation missing --]]
--[[ L["Open Personal Targeted Spells"] = "Open Personal Targeted Spells"--]] 
--[[Translation missing --]]
--[[ L["Open Settings"] = "Open Settings"--]] 
--[[Translation missing --]]
--[[ L["open settings"] = "open settings"--]] 
--[[Translation missing --]]
--[[ L["Open Settings Tab"] = "Open Settings Tab"--]] 
--[[Translation missing --]]
--[[ L["open the debug console page"] = "open the debug console page"--]] 
--[[Translation missing --]]
--[[ L["Open the Profiles tab to manage profiles"] = "Open the Profiles tab to manage profiles"--]] 
--[[Translation missing --]]
--[[ L["Open this setting's own page and highlight it."] = "Open this setting's own page and highlight it."--]] 
--[[Translation missing --]]
--[[ L["Open Unit Menu"] = "Open Unit Menu"--]] 
--[[Translation missing --]]
--[[ L["Open World"] = "Open World"--]] 
--[[Translation missing --]]
--[[ L["Opens it in the Filter Designer, where you can change which auras it holds."] = "Opens it in the Filter Designer, where you can change which auras it holds."--]] 
--[[Translation missing --]]
--[[ L["Opens tab: %s"] = "Opens tab: %s"--]] 
--[[Translation missing --]]
--[[ L["Option (Alt)"] = "Option (Alt)"--]] 
--[[Translation missing --]]
--[[ L["Option A"] = "Option A"--]] 
--[[Translation missing --]]
--[[ L["Option B"] = "Option B"--]] 
L["Options"] = "Optionen"
--[[Translation missing --]]
--[[ L["Options:    [S] = Link Setting    [->] = Branch    [x] = Delete"] = "Options:    [S] = Link Setting    [->] = Branch    [x] = Delete"--]] 
--[[Translation missing --]]
--[[ L["or "] = "or "--]] 
--[[Translation missing --]]
--[[ L["OR"] = "OR"--]] 
--[[Translation missing --]]
--[[ L["Or enter Icon ID:"] = "Or enter Icon ID:"--]] 
--[[Translation missing --]]
--[[ L["Orange"] = "Orange"--]] 
--[[Translation missing --]]
--[[ L["Order & Limits"] = "Order & Limits"--]] 
--[[Translation missing --]]
--[[ L["Order Applied"] = "Order Applied"--]] 
L["Orientation"] = "Ausrichtung"
L["Other"] = "Anderes"
L["Other (%d)"] = "Anderes (%d)"
--[[Translation missing --]]
--[[ L["Other characters using this profile switch to Default at their next login."] = "Other characters using this profile switch to Default at their next login."--]] 
--[[Translation missing --]]
--[[ L["Other debuffs Blizzard flags for raid frames."] = "Other debuffs Blizzard flags for raid frames."--]] 
--[[Translation missing --]]
--[[ L["Other Frames"] = "Other Frames"--]] 
--[[Translation missing --]]
--[[ L["Others' Heals"] = "Others' Heals"--]] 
--[[Translation missing --]]
--[[ L["Others' Heals Color"] = "Others' Heals Color"--]] 
--[[Translation missing --]]
--[[ L["Others Only"] = "Others Only"--]] 
--[[Translation missing --]]
--[[ L["Out of Combat"] = "Out of Combat"--]] 
L["Out of combat"] = "Außerhalb des Kampfes"
--[[Translation missing --]]
--[[ L["Out of Combat Frame Fade"] = "Out of Combat Frame Fade"--]] 
--[[Translation missing --]]
--[[ L["Out of Combat Only"] = "Out of Combat Only"--]] 
--[[Translation missing --]]
--[[ L["Out of combat, a frame under the mouse uses the in-combat opacity so you can still read and interact with it."] = "Out of combat, a frame under the mouse uses the in-combat opacity so you can still read and interact with it."--]] 
L["Out of Range"] = "Außerhalb der Reichweite"
--[[Translation missing --]]
--[[ L["Out of range and out of combat fading."] = "Out of range and out of combat fading."--]] 
--[[Translation missing --]]
--[[ L["Out of Range Text"] = "Out of Range Text"--]] 
--[[Translation missing --]]
--[[ L["Outer"] = "Outer"--]] 
--[[Translation missing --]]
--[[ L["Outer: the portrait's side, on the edge away from the frame."] = "Outer: the portrait's side, on the edge away from the frame."--]] 
L["Outline"] = "Umriss"
--[[Translation missing --]]
--[[ L["Outlines the whole frame"] = "Outlines the whole frame"--]] 
--[[Translation missing --]]
--[[ L["Overflow (%)"] = "Overflow (%)"--]] 
--[[Translation missing --]]
--[[ L["overlap"] = "overlap"--]] 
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
--[[ L["Overlay on Health"] = "Overlay on Health"--]] 
--[[Translation missing --]]
--[[ L[ [=[Overlay on Health: the heal absorb is drawn over the health bar from its start.
Attached (into health): the heal absorb runs back from the end of the current health and never goes past zero.
Floating Bar: a separate bar you place anywhere on the frame.]=] ] = [=[Overlay on Health: the heal absorb is drawn over the health bar from its start.
Attached (into health): the heal absorb runs back from the end of the current health and never goes past zero.
Floating Bar: a separate bar you place anywhere on the frame.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Overlay on Health: the whole shield is drawn over the health bar from its empty end.
Attached (overflows): the shield fills the missing health and, with Overflow above 0, runs on past the end of the bar. Show Overshield Glow marks when it reaches the end.
Attached (wraps back): the shield fills the missing health, and once it no longer fits the whole shield is drawn back over the health from the end of the bar.
Floating Bar: a separate bar you place anywhere on the frame.
Only Attached (overflows) draws past the end of the bar.]=] ] = [=[Overlay on Health: the whole shield is drawn over the health bar from its empty end.
Attached (overflows): the shield fills the missing health and, with Overflow above 0, runs on past the end of the bar. Show Overshield Glow marks when it reaches the end.
Attached (wraps back): the shield fills the missing health, and once it no longer fits the whole shield is drawn back over the health from the end of the bar.
Floating Bar: a separate bar you place anywhere on the frame.
Only Attached (overflows) draws past the end of the bar.]=]--]] 
--[[Translation missing --]]
--[[ L["Overlay Source"] = "Overlay Source"--]] 
--[[Translation missing --]]
--[[ L["Overridden"] = "Overridden"--]] 
--[[Translation missing --]]
--[[ L["Overridden by Auto Layout"] = "Overridden by Auto Layout"--]] 
--[[Translation missing --]]
--[[ L["Overridden in this layout"] = "Overridden in this layout"--]] 
--[[Translation missing --]]
--[[ L["Override active"] = "Override active"--]] 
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
--[[ L["Padding"] = "Padding"--]] 
--[[Translation missing --]]
--[[ L["Page Tips"] = "Page Tips"--]] 
--[[Translation missing --]]
--[[ L["Pain"] = "Pain"--]] 
L["Paladin"] = "Paladin"
--[[Translation missing --]]
--[[ L["Paladin Blessing"] = "Paladin Blessing"--]] 
--[[Translation missing --]]
--[[ L["Pandemic"] = "Pandemic"--]] 
--[[Translation missing --]]
--[[ L["Pandemic Color"] = "Pandemic Color"--]] 
--[[Translation missing --]]
--[[ L["Parentheses  (name)"] = "Parentheses  (name)"--]] 
--[[Translation missing --]]
--[[ L["Parse a string first."] = "Parse a string first."--]] 
--[[Translation missing --]]
--[[ L["Parse String"] = "Parse String"--]] 
--[[Translation missing --]]
--[[ L["Part"] = "Part"--]] 
L["Party"] = "Gruppe"
L["PARTY"] = "GRUPPE"
--[[Translation missing --]]
--[[ L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = [=[Party & Raid %s settings are synced.
Click to stop syncing.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = [=[Party & Raid %s settings are synced.
Click to stop syncing.]=]--]] 
--[[Translation missing --]]
--[[ L["Party and raid frames: layout, bars, auras and indicators."] = "Party and raid frames: layout, bars, auras and indicators."--]] 
--[[Translation missing --]]
--[[ L["Party Frames"] = "Party Frames"--]] 
--[[Translation missing --]]
--[[ L["Party frames are currently disabled. Changes here will apply after re-enabling Party in the General tab and reloading."] = "Party frames are currently disabled. Changes here will apply after re-enabling Party in the General tab and reloading."--]] 
--[[Translation missing --]]
--[[ L["Party frames are disabled. Enable them in General settings to use party test mode."] = "Party frames are disabled. Enable them in General settings to use party test mode."--]] 
--[[Translation missing --]]
--[[ L[ [=[Party Frames
Drag to move]=] ] = [=[Party Frames
Drag to move]=]--]] 
--[[Translation missing --]]
--[[ L["Party Pinned %d"] = "Party Pinned %d"--]] 
--[[Translation missing --]]
--[[ L["Party Position"] = "Party Position"--]] 
--[[Translation missing --]]
--[[ L["Party Slot %d"] = "Party Slot %d"--]] 
L["Party to Raid"] = "Gruppe zu Schlachtzug"
L["Party: %s"] = "Gruppe: %s"
--[[Translation missing --]]
--[[ L["Party-only feature"] = "Party-only feature"--]] 
--[[Translation missing --]]
--[[ L["Paste a filter string to import:"] = "Paste a filter string to import:"--]] 
L["Paste a profile string to import:"] = "Füge eine Profil-Zeichenfolge zum Importieren ein:"
--[[Translation missing --]]
--[[ L["Paste a string first."] = "Paste a string first."--]] 
--[[Translation missing --]]
--[[ L["Paste any DandersFrames string: a profile, a click-cast profile or a filter."] = "Paste any DandersFrames string: a profile, a click-cast profile or a filter."--]] 
--[[Translation missing --]]
--[[ L["Paste string above, then Parse"] = "Paste string above, then Parse"--]] 
L["Paste the wizard export string below:"] = "Füge unten die Export-Zeichenfolge des Assistenten ein:"
--[[Translation missing --]]
--[[ L["Paths are relative to your WoW folder and must start with Interface\\. Pasting a full path works — anything before 'Interface' is stripped. Leave empty for DF Icons."] = "Paths are relative to your WoW folder and must start with Interface\\. Pasting a full path works — anything before 'Interface' is stripped. Leave empty for DF Icons."--]] 
--[[Translation missing --]]
--[[ L["Pattern:"] = "Pattern:"--]] 
--[[Translation missing --]]
--[[ L["Pending Text"] = "Pending Text"--]] 
--[[Translation missing --]]
--[[ L["Per-aura overrides"] = "Per-aura overrides"--]] 
--[[Translation missing --]]
--[[ L["Percent"] = "Percent"--]] 
L["Percentage"] = "Prozentsatz"
--[[Translation missing --]]
--[[ L["Performance"] = "Performance"--]] 
--[[Translation missing --]]
--[[ L["Permanent Mover"] = "Permanent Mover"--]] 
L["Per-setting reset is not available for Aura Designer"] = "Zurücksetzen pro Einstellung ist für Aura Designer nicht verfügbar"
--[[Translation missing --]]
--[[ L["Persist (sec)"] = "Persist (sec)"--]] 
--[[Translation missing --]]
--[[ L["Persist (seconds)"] = "Persist (seconds)"--]] 
--[[Translation missing --]]
--[[ L["Personal Targeted"] = "Personal Targeted"--]] 
--[[Translation missing --]]
--[[ L["Personal Targeted Spells"] = "Personal Targeted Spells"--]] 
--[[Translation missing --]]
--[[ L["Personal Targeted Spells: cast pickup, target changes, and why a cast was skipped"] = "Personal Targeted Spells: cast pickup, target changes, and why a cast was skipped"--]] 
--[[Translation missing --]]
--[[ L["PET"] = "PET"--]] 
--[[Translation missing --]]
--[[ L["Pet"] = "Pet"--]] 
--[[Translation missing --]]
--[[ L["Pet Buffs"] = "Pet Buffs"--]] 
--[[Translation missing --]]
--[[ L["Pet frame lifecycle and visibility"] = "Pet frame lifecycle and visibility"--]] 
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
--[[ L["PI Helper"] = "PI Helper"--]] 
--[[Translation missing --]]
--[[ L["PI Helper — Already has active Power Infusion"] = "PI Helper — Already has active Power Infusion"--]] 
--[[Translation missing --]]
--[[ L["PI Helper — Icon"] = "PI Helper — Icon"--]] 
--[[Translation missing --]]
--[[ L["PI Helper — PI Icon"] = "PI Helper — PI Icon"--]] 
--[[Translation missing --]]
--[[ L["Pick a filter first."] = "Pick a filter first."--]] 
--[[Translation missing --]]
--[[ L["Pick a look above."] = "Pick a look above."--]] 
--[[Translation missing --]]
--[[ L["Pick a Text Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "Pick a Text Designer preset below for this layout. 'Inherit (Global)' follows your global one."--]] 
--[[Translation missing --]]
--[[ L["Pick a Text Designer template below for this layout. 'Inherit (Global)' follows your global one."] = "Pick a Text Designer template below for this layout. 'Inherit (Global)' follows your global one."--]] 
--[[Translation missing --]]
--[[ L["Pick an Aura Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "Pick an Aura Designer preset below for this layout. 'Inherit (Global)' follows your global one."--]] 
--[[Translation missing --]]
--[[ L["Pick an Aura Designer template below for this layout. 'Inherit (Global)' follows your global one."] = "Pick an Aura Designer template below for this layout. 'Inherit (Global)' follows your global one."--]] 
--[[Translation missing --]]
--[[ L["Pick two frames to link, like Focus and Target. A frame can be linked to one other frame at a time."] = "Pick two frames to link, like Focus and Target. A frame can be linked to one other frame at a time."--]] 
--[[Translation missing --]]
--[[ L["Pick two frames, then Link."] = "Pick two frames, then Link."--]] 
--[[Translation missing --]]
--[[ L["Picked setting: %s%s%s from tab %s%s%s"] = "Picked setting: %s%s%s from tab %s%s%s"--]] 
--[[Translation missing --]]
--[[ L["Pill"] = "Pill"--]] 
--[[Translation missing --]]
--[[ L["Pin"] = "Pin"--]] 
--[[Translation missing --]]
--[[ L["Pin settings in popout"] = "Pin settings in popout"--]] 
--[[Translation missing --]]
--[[ L["Ping Icon"] = "Ping Icon"--]] 
--[[Translation missing --]]
--[[ L[ [=[Ping icons in raids need the hidden Blizzard raid frames running in the background. Reload to apply this.

Reload now?]=] ] = [=[Ping icons in raids need the hidden Blizzard raid frames running in the background. Reload to apply this.

Reload now?]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Ping icons in raids need the hidden Blizzard raid frames running in the background. Reload to apply this.

Reload now?]=] ] = [=[Ping icons in raids need the hidden Blizzard raid frames running in the background. Reload to apply this.

Reload now?]=]--]] 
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
--[[ L["Pinned frames init, layout changes, boss handler, test mode"] = "Pinned frames init, layout changes, boss handler, test mode"--]] 
--[[Translation missing --]]
--[[ L["Pinned Units"] = "Pinned Units"--]] 
--[[Translation missing --]]
--[[ L["Pip Color"] = "Pip Color"--]] 
--[[Translation missing --]]
--[[ L["Pip Gap"] = "Pip Gap"--]] 
--[[Translation missing --]]
--[[ L["Pip Height"] = "Pip Height"--]] 
--[[Translation missing --]]
--[[ L["Pips"] = "Pips"--]] 
--[[Translation missing --]]
--[[ L["Pixel-Perfect"] = "Pixel-Perfect"--]] 
--[[Translation missing --]]
--[[ L["Pixel-Perfect Scaling"] = "Pixel-Perfect Scaling"--]] 
--[[Translation missing --]]
--[[ L["Place %s at %s"] = "Place %s at %s"--]] 
--[[Translation missing --]]
--[[ L["Placed"] = "Placed"--]] 
--[[Translation missing --]]
--[[ L["PLACED ON FRAME"] = "PLACED ON FRAME"--]] 
--[[Translation missing --]]
--[[ L["Placed on the Frame"] = "Placed on the Frame"--]] 
--[[Translation missing --]]
--[[ L["Placement"] = "Placement"--]] 
--[[Translation missing --]]
--[[ L["PLACEMENT"] = "PLACEMENT"--]] 
--[[Translation missing --]]
--[[ L["Play Once"] = "Play Once"--]] 
--[[Translation missing --]]
--[[ L["Play when the buff is applied"] = "Play when the buff is applied"--]] 
--[[Translation missing --]]
--[[ L["Player"] = "Player"--]] 
--[[Translation missing --]]
--[[ L["PLAYER"] = "PLAYER"--]] 
--[[Translation missing --]]
--[[ L["Player (in raid)"] = "Player (in raid)"--]] 
--[[Translation missing --]]
--[[ L["Player and Target show different icons (resting, combat, leader)."] = "Player and Target show different icons (resting, combat, leader)."--]] 
--[[Translation missing --]]
--[[ L["Player Dispellable"] = "Player Dispellable"--]] 
--[[Translation missing --]]
--[[ L["Player Frames"] = "Player Frames"--]] 
--[[Translation missing --]]
--[[ L["Player Range"] = "Player Range"--]] 
--[[Translation missing --]]
--[[ L["Player, target, target of target, focus, pet and boss frames."] = "Player, target, target of target, focus, pet and boss frames."--]] 
--[[Translation missing --]]
--[[ L["Players"] = "Players"--]] 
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
--[[Translation missing --]]
--[[ L["Players you add yourself (drag, the role buttons, or Add Offline Player) always stay pinned. This only affects members added automatically by role: leave it on to keep them after they go offline or leave the group, or off to drop them from the set."] = "Players you add yourself (drag, the role buttons, or Add Offline Player) always stay pinned. This only affects members added automatically by role: leave it on to keep them after they go offline or leave the group, or off to drop them from the set."--]] 
--[[Translation missing --]]
--[[ L["Plays a sound. Nothing changes on the frame."] = "Plays a sound. Nothing changes on the frame."--]] 
--[[Translation missing --]]
--[[ L["Plays your chosen sound when a group member's cooldown makes them worth infusing."] = "Plays your chosen sound when a group member's cooldown makes them worth infusing."--]] 
--[[Translation missing --]]
--[[ L["Please enter a macro name"] = "Please enter a macro name"--]] 
L["Please enter a profile name."] = "Bitte gib einen Profilnamen ein."
--[[Translation missing --]]
--[[ L["Please enter a spell name"] = "Please enter a spell name"--]] 
--[[Translation missing --]]
--[[ L["Please enter macro text"] = "Please enter macro text"--]] 
--[[Translation missing --]]
--[[ L["Please select an action!"] = "Please select an action!"--]] 
--[[Translation missing --]]
--[[ L["Please set a binding key first."] = "Please set a binding key first."--]] 
--[[Translation missing --]]
--[[ L["Poison"] = "Poison"--]] 
--[[Translation missing --]]
--[[ L["Poison debuffs, whoever can dispel them."] = "Poison debuffs, whoever can dispel them."--]] 
--[[Translation missing --]]
--[[ L["Popup and dialog config errors"] = "Popup and dialog config errors"--]] 
--[[Translation missing --]]
--[[ L["Portrait"] = "Portrait"--]] 
--[[Translation missing --]]
--[[ L["Portrait Alpha"] = "Portrait Alpha"--]] 
--[[Translation missing --]]
--[[ L["Portrait: on the portrait's top and bottom edges, clear of auras and cast bars. Uses the frame when the portrait is off or sits inside the frame."] = "Portrait: on the portrait's top and bottom edges, clear of auras and cast bars. Uses the frame when the portrait is off or sits inside the frame."--]] 
L["Position"] = "Position"
--[[Translation missing --]]
--[[ L["Position & anchors"] = "Position & anchors"--]] 
--[[Translation missing --]]
--[[ L["Position & Direction"] = "Position & Direction"--]] 
--[[Translation missing --]]
--[[ L["Position managed by: %s"] = "Position managed by: %s"--]] 
--[[Translation missing --]]
--[[ L["position mirrored"] = "position mirrored"--]] 
--[[Translation missing --]]
--[[ L["position mirrored, size and style shared"] = "position mirrored, size and style shared"--]] 
--[[Translation missing --]]
--[[ L["Position Overridden"] = "Position Overridden"--]] 
--[[Translation missing --]]
--[[ L["Position reset."] = "Position reset."--]] 
--[[Translation missing --]]
--[[ L["position shared"] = "position shared"--]] 
--[[Translation missing --]]
--[[ L["position, size and style shared"] = "position, size and style shared"--]] 
--[[Translation missing --]]
--[[ L["Positions mirror. %s keeps its own size and style."] = "Positions mirror. %s keeps its own size and style."--]] 
--[[Translation missing --]]
--[[ L["Potions"] = "Potions"--]] 
--[[Translation missing --]]
--[[ L["Power"] = "Power"--]] 
--[[Translation missing --]]
--[[ L["Power %"] = "Power %"--]] 
--[[Translation missing --]]
--[[ L["Power Bar Alpha"] = "Power Bar Alpha"--]] 
--[[Translation missing --]]
--[[ L["Power Bar Color"] = "Power Bar Color"--]] 
--[[Translation missing --]]
--[[ L["Power Bar Height"] = "Power Bar Height"--]] 
--[[Translation missing --]]
--[[ L["Power Deficit"] = "Power Deficit"--]] 
--[[Translation missing --]]
--[[ L["Power Externals"] = "Power Externals"--]] 
--[[Translation missing --]]
--[[ L["Power Infusion"] = "Power Infusion"--]] 
--[[Translation missing --]]
--[[ L["Power Infusion Helper"] = "Power Infusion Helper"--]] 
--[[Translation missing --]]
--[[ L["Power Infusion, their cooldown, or one per cooldown they have up."] = "Power Infusion, their cooldown, or one per cooldown they have up."--]] 
--[[Translation missing --]]
--[[ L["Power Type"] = "Power Type"--]] 
--[[Translation missing --]]
--[[ L["Power Type gives each resource its own game colour — blue mana, yellow energy, red rage. Class colours every bar by the unit's class instead, and Custom uses one fixed colour for everyone."] = "Power Type gives each resource its own game colour — blue mana, yellow energy, red rage. Class colours every bar by the unit's class instead, and Custom uses one fixed colour for everyone."--]] 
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
--[[ L["Preset: %s"] = "Preset: %s"--]] 
--[[Translation missing --]]
--[[ L["Presets"] = "Presets"--]] 
--[[Translation missing --]]
--[[ L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=]--]] 
--[[Translation missing --]]
--[[ L["Press Ctrl+A to select all, then Ctrl+C to copy"] = "Press Ctrl+A to select all, then Ctrl+C to copy"--]] 
--[[Translation missing --]]
--[[ L["Press Ctrl+C to copy, then Escape to close"] = "Press Ctrl+C to copy, then Escape to close"--]] 
--[[Translation missing --]]
--[[ L["Press Ctrl+C to copy:"] = "Press Ctrl+C to copy:"--]] 
--[[Translation missing --]]
--[[ L["Press key/click/scroll..."] = "Press key/click/scroll..."--]] 
L["Preview"] = "Vorschau"
--[[Translation missing --]]
--[[ L["Preview Frames"] = "Preview Frames"--]] 
--[[Translation missing --]]
--[[ L["Preview placeholder (visual mockup)"] = "Preview placeholder (visual mockup)"--]] 
--[[Translation missing --]]
--[[ L["Preview Scale"] = "Preview Scale"--]] 
--[[Translation missing --]]
--[[ L["Preview Sound"] = "Preview Sound"--]] 
L["Preview:"] = "Vorschau:"
L["Priest"] = "Priester"
L["Priority"] = "Priorität"
--[[Translation missing --]]
--[[ L["Priority Debuffs"] = "Priority Debuffs"--]] 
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
--[[ L["Profile"] = "Profile"--]] 
--[[Translation missing --]]
--[[ L["Profile \"%s\" has no overrides."] = "Profile \"%s\" has no overrides."--]] 
L["Profile '%s' already exists."] = "Profil '%s' existiert bereits."
--[[Translation missing --]]
--[[ L["Profile '%s' does not exist."] = "Profile '%s' does not exist."--]] 
L["Profile Actions"] = "Profil Aktionen"
L["Profile imported successfully!"] = "Profil erfolgreich importiert!"
--[[Translation missing --]]
--[[ L["Profile imported: %s"] = "Profile imported: %s"--]] 
--[[Translation missing --]]
--[[ L["Profile load, save, switch, full refresh"] = "Profile load, save, switch, full refresh"--]] 
--[[Translation missing --]]
--[[ L["Profile matched to loadout"] = "Profile matched to loadout"--]] 
L["Profile Name"] = "Profilname"
L["Profile not found"] = "Profil nicht gefunden"
--[[Translation missing --]]
--[[ L["Profile reset to defaults: %s"] = "Profile reset to defaults: %s"--]] 
--[[Translation missing --]]
--[[ L["Profile Settings"] = "Profile Settings"--]] 
--[[Translation missing --]]
--[[ L["Profile switch to '%s' queued (in combat)"] = "Profile switch to '%s' queued (in combat)"--]] 
L["Profile:"] = "Profil:"
L["Profile: %s"] = "Profil: %s"
--[[Translation missing --]]
--[[ L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=]--]] 
--[[Translation missing --]]
--[[ L["Profiles"] = "Profiles"--]] 
--[[Translation missing --]]
--[[ L["Profiles From Another Game Version"] = "Profiles From Another Game Version"--]] 
--[[Translation missing --]]
--[[ L["Profiles include both Party and Raid settings. Exporting and importing always works on the profile as a whole, no matter which mode tab is selected above. Use the 'Export for' and 'Import for' checkboxes in each column to choose which mode's settings are included."] = "Profiles include both Party and Raid settings. Exporting and importing always works on the profile as a whole, no matter which mode tab is selected above. Use the 'Export for' and 'Import for' checkboxes in each column to choose which mode's settings are included."--]] 
--[[Translation missing --]]
--[[ L["Profiles include both Party and Raid settings. Use the 'Export for' and 'Import for' checkboxes to choose which mode's settings are included."] = "Profiles include both Party and Raid settings. Use the 'Export for' and 'Import for' checkboxes to choose which mode's settings are included."--]] 
--[[Translation missing --]]
--[[ L["Pull Timer"] = "Pull Timer"--]] 
--[[Translation missing --]]
--[[ L["Pull Timer Duration"] = "Pull Timer Duration"--]] 
--[[Translation missing --]]
--[[ L["Pulls the border inward (positive) or pushes it outward (negative) from the edge. Thickness is how heavy the line is, Inset is how far in it sits, Offset slides the whole border sideways."] = "Pulls the border inward (positive) or pushes it outward (negative) from the edge. Thickness is how heavy the line is, Inset is how far in it sits, Offset slides the whole border sideways."--]] 
--[[Translation missing --]]
--[[ L["Pulsate"] = "Pulsate"--]] 
--[[Translation missing --]]
--[[ L["Pulsate Backing Frame"] = "Pulsate Backing Frame"--]] 
--[[Translation missing --]]
--[[ L["Pulsate Border"] = "Pulsate Border"--]] 
--[[Translation missing --]]
--[[ L["Pulse"] = "Pulse"--]] 
L["Pulse Animation"] = "Pulsanimation"
--[[Translation missing --]]
--[[ L["Pulse Overlay"] = "Pulse Overlay"--]] 
--[[Translation missing --]]
--[[ L["Pulses the highlight in and out instead of holding it steady."] = "Pulses the highlight in and out instead of holding it steady."--]] 
--[[Translation missing --]]
--[[ L["Purgeable"] = "Purgeable"--]] 
--[[Translation missing --]]
--[[ L["Purple"] = "Purple"--]] 
--[[Translation missing --]]
--[[ L["Puts an icon on the party member an enemy is about to hit, so you can react to incoming danger. It works by matching the enemy's target to your group by class, role, race, and sex."] = "Puts an icon on the party member an enemy is about to hit, so you can react to incoming danger. It works by matching the enemy's target to your group by class, role, race, and sex."--]] 
--[[Translation missing --]]
--[[ L["PvP Icon"] = "PvP Icon"--]] 
--[[Translation missing --]]
--[[ L["Quarter"] = "Quarter"--]] 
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
--[[Translation missing --]]
--[[ L["Racial"] = "Racial"--]] 
--[[Translation missing --]]
--[[ L["Racials"] = "Racials"--]] 
L["Rage"] = "Wut"
L["Raid"] = "Schlachtzug"
L["RAID"] = "SCHLACHTZUG"
--[[Translation missing --]]
--[[ L["Raid Auto Layouts"] = "Raid Auto Layouts"--]] 
L["Raid Buffs"] = "Schlachtzug-Buffs"
--[[Translation missing --]]
--[[ L["Raid container position writes (jumping/stuck-position bug)"] = "Raid container position writes (jumping/stuck-position bug)"--]] 
--[[Translation missing --]]
--[[ L["Raid Cooldowns"] = "Raid Cooldowns"--]] 
L["Raid Debuffs"] = "Schlachtzug-Debuffs"
--[[Translation missing --]]
--[[ L["Raid Frames"] = "Raid Frames"--]] 
--[[Translation missing --]]
--[[ L["Raid frames are currently disabled. Changes here will apply after re-enabling Raid in the General tab and reloading."] = "Raid frames are currently disabled. Changes here will apply after re-enabling Raid in the General tab and reloading."--]] 
--[[Translation missing --]]
--[[ L["Raid frames are disabled. Enable them in General settings to use raid test mode."] = "Raid frames are disabled. Enable them in General settings to use raid test mode."--]] 
--[[Translation missing --]]
--[[ L["Raid frames centered."] = "Raid frames centered."--]] 
--[[Translation missing --]]
--[[ L["Raid Group %d"] = "Raid Group %d"--]] 
--[[Translation missing --]]
--[[ L["Raid Group %d (header)"] = "Raid Group %d (header)"--]] 
--[[Translation missing --]]
--[[ L["Raid Group Labels"] = "Raid Group Labels"--]] 
--[[Translation missing --]]
--[[ L["Raid In Combat"] = "Raid In Combat"--]] 
--[[Translation missing --]]
--[[ L["Raid Layout Mode"] = "Raid Layout Mode"--]] 
--[[Translation missing --]]
--[[ L["Raid Pinned %d"] = "Raid Pinned %d"--]] 
--[[Translation missing --]]
--[[ L["Raid Position"] = "Raid Position"--]] 
--[[Translation missing --]]
--[[ L["Raid position reset."] = "Raid position reset."--]] 
--[[Translation missing --]]
--[[ L["Raid Role (MT/MA)"] = "Raid Role (MT/MA)"--]] 
--[[Translation missing --]]
--[[ L["Raid Role Icon (MT/MA)"] = "Raid Role Icon (MT/MA)"--]] 
--[[Translation missing --]]
--[[ L["Raid Slot %d"] = "Raid Slot %d"--]] 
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
Flat grid layout sorts all players together.]=] ] = [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=]--]] 
L["Raids"] = "Schlachtzüge"
L["Raids, battlegrounds (1-40)"] = "Schlachtzüge, Schlachtfelder (1-40)"
--[[Translation missing --]]
--[[ L["Raise strata or frame level if the overlay is hidden by frame text on short/wide frames."] = "Raise strata or frame level if the overlay is hidden by frame text on short/wide frames."--]] 
--[[Translation missing --]]
--[[ L["Raise to HIGH if boss debuff icons render behind the frame on small icon sizes."] = "Raise to HIGH if boss debuff icons render behind the frame on small icon sizes."--]] 
--[[Translation missing --]]
--[[ L["Range"] = "Range"--]] 
L["Range Check Interval"] = "Intervall für Reichweitenprüfung"
L["Range Check Spell"] = "Zauber für Reichweitenprüfung"
--[[Translation missing --]]
--[[ L["Range fading checks and cache decisions"] = "Range fading checks and cache decisions"--]] 
--[[Translation missing --]]
--[[ L["Ranged DPS"] = "Ranged DPS"--]] 
--[[Translation missing --]]
--[[ L["Rank %d"] = "Rank %d"--]] 
--[[Translation missing --]]
--[[ L["Rare"] = "Rare"--]] 
--[[Translation missing --]]
--[[ L["Rare Color"] = "Rare Color"--]] 
--[[Translation missing --]]
--[[ L["Rare Elite"] = "Rare Elite"--]] 
--[[Translation missing --]]
--[[ L["Rare Elite Color"] = "Rare Elite Color"--]] 
--[[Translation missing --]]
--[[ L["Reaction"] = "Reaction"--]] 
L["Ready Check"] = "Bereitschaft"
--[[Translation missing --]]
--[[ L["Ready Check Icon"] = "Ready Check Icon"--]] 
--[[Translation missing --]]
--[[ L["Ready to add"] = "Ready to add"--]] 
--[[Translation missing --]]
--[[ L["Ready to copy"] = "Ready to copy"--]] 
--[[Translation missing --]]
--[[ L["Rebuild the element list from your current built-in name, health, and status text. This replaces all existing Text Designer elements for this mode."] = "Rebuild the element list from your current built-in name, health, and status text. This replaces all existing Text Designer elements for this mode."--]] 
--[[Translation missing --]]
--[[ L["Received Nicknames"] = "Received Nicknames"--]] 
--[[Translation missing --]]
--[[ L["Received nicknames"] = "Received nicknames"--]] 
--[[Translation missing --]]
--[[ L["Received only"] = "Received only"--]] 
--[[Translation missing --]]
--[[ L["Recent"] = "Recent"--]] 
--[[Translation missing --]]
--[[ L["Recolours the frame background"] = "Recolours the frame background"--]] 
--[[Translation missing --]]
--[[ L["Recolours the frame itself"] = "Recolours the frame itself"--]] 
--[[Translation missing --]]
--[[ L["Recolours the health bar"] = "Recolours the health bar"--]] 
--[[Translation missing --]]
--[[ L["Recolours the health numbers"] = "Recolours the health numbers"--]] 
--[[Translation missing --]]
--[[ L["Recolours the player's name"] = "Recolours the player's name"--]] 
--[[Translation missing --]]
--[[ L["Recommendation:"] = "Recommendation:"--]] 
--[[Translation missing --]]
--[[ L["Recommended"] = "Recommended"--]] 
--[[Translation missing --]]
--[[ L["Recommended: enable 'All Debuffs' to see all relevant debuffs, especially for healers."] = "Recommended: enable 'All Debuffs' to see all relevant debuffs, especially for healers."--]] 
--[[Translation missing --]]
--[[ L["Recovered %d raid settings from interrupted auto layout editing session."] = "Recovered %d raid settings from interrupted auto layout editing session."--]] 
L["Red"] = "Rot"
--[[Translation missing --]]
--[[ L["Red X"] = "Red X"--]] 
--[[Translation missing --]]
--[[ L["Redid: %s"] = "Redid: %s"--]] 
--[[Translation missing --]]
--[[ L["Redo"] = "Redo"--]] 
--[[Translation missing --]]
--[[ L["Reduced Max Health"] = "Reduced Max Health"--]] 
L["Refresh"] = "Aktualisieren"
--[[Translation missing --]]
--[[ L["Reload"] = "Reload"--]] 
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
--[[Translation missing --]]
--[[ L["Reload separators and init confirmation"] = "Reload separators and init confirmation"--]] 
--[[Translation missing --]]
--[[ L["Reload to finish turning on Unit Frames."] = "Reload to finish turning on Unit Frames."--]] 
L["Reload UI"] = "Neu laden"
--[[Translation missing --]]
--[[ L["Remaining"] = "Remaining"--]] 
--[[Translation missing --]]
--[[ L["Remaining / Total"] = "Remaining / Total"--]] 
--[[Translation missing --]]
--[[ L["Remove"] = "Remove"--]] 
--[[Translation missing --]]
--[[ L["Remove all bindings from the current profile."] = "Remove all bindings from the current profile."--]] 
--[[Translation missing --]]
--[[ L["Remove Offline"] = "Remove Offline"--]] 
--[[Translation missing --]]
--[[ L["Remove Pinned Set"] = "Remove Pinned Set"--]] 
--[[Translation missing --]]
--[[ L["Remove this bar."] = "Remove this bar."--]] 
--[[Translation missing --]]
--[[ L["Remove this condition group."] = "Remove this condition group."--]] 
--[[Translation missing --]]
--[[ L["Remove this pinned set? Its members and settings will be lost."] = "Remove this pinned set? Its members and settings will be lost."--]] 
--[[Translation missing --]]
--[[ L["Remove this ring."] = "Remove this ring."--]] 
--[[Translation missing --]]
--[[ L["Remove this stop"] = "Remove this stop"--]] 
L["Removes all Aura Designer overrides from this auto layout, restoring it to match your global profile."] = "Entfernt alle Aura Designer-Overrides aus diesem Auto-Layout und setzt es auf dein globales Profil zurück."
--[[Translation missing --]]
--[[ L["Removes this link. Both frames keep the settings they have now. Nothing is reset."] = "Removes this link. Both frames keep the settings they have now. Nothing is reset."--]] 
--[[Translation missing --]]
--[[ L["Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved."] = "Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved."--]] 
--[[Translation missing --]]
--[[ L["Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved. Players who join during combat appear on the main frames when combat ends."] = "Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved. Players who join during combat appear on the main frames when combat ends."--]] 
--[[Translation missing --]]
--[[ L["Removes your player frame from the DandersFrames party display."] = "Removes your player frame from the DandersFrames party display."--]] 
L["Rename"] = "Umbenennen"
--[[Translation missing --]]
--[[ L["Rename Current Profile"] = "Rename Current Profile"--]] 
--[[Translation missing --]]
--[[ L["Rename filter:"] = "Rename filter:"--]] 
--[[Translation missing --]]
--[[ L["Rename preset:"] = "Rename preset:"--]] 
--[[Translation missing --]]
--[[ L["Rename Profile"] = "Rename Profile"--]] 
--[[Translation missing --]]
--[[ L["Rename template:"] = "Rename template:"--]] 
--[[Translation missing --]]
--[[ L["Renamed profile '%s' to '%s'."] = "Renamed profile '%s' to '%s'."--]] 
--[[Translation missing --]]
--[[ L["Renamed profile: %s → %s"] = "Renamed profile: %s → %s"--]] 
--[[Translation missing --]]
--[[ L["Rendering"] = "Rendering"--]] 
--[[Translation missing --]]
--[[ L["Renders text with signed-distance-field smoothing for sharper edges at any size. Applies to None and Outline styles only (not Monochrome, Thick, or Shadow)."] = "Renders text with signed-distance-field smoothing for sharper edges at any size. Applies to None and Outline styles only (not Monochrome, Thick, or Shadow)."--]] 
L["Replace"] = "Ersetzen"
L["Replace Blizzard's color picker with the DandersFrames color picker for this addon."] = "Ersetze Blizzard's Farbauswahl mit der DandersFrames Farbauwahl für dieses Addon."
L["Replace Buffs"] = "Buffs ersetzen"
--[[Translation missing --]]
--[[ L["Replace character names with custom nicknames on party and raid frames."] = "Replace character names with custom nicknames on party and raid frames."--]] 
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

%s keeps its text: this frame gets its own template, and its text look is no longer linked.

This cannot be undone.]=] ] = [=[Reset %s settings to defaults?

%s keeps its text: this frame gets its own template, and its text look is no longer linked.

This cannot be undone.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Reset %s settings to defaults?

%s

This cannot be undone.]=] ] = [=[Reset %s settings to defaults?

%s

This cannot be undone.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Reset %s settings to defaults?

The linked settings on %s are reset too.

This cannot be undone.]=] ] = [=[Reset %s settings to defaults?

The linked settings on %s are reset too.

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
--[[ L["Reset %s?"] = "Reset %s?"--]] 
--[[Translation missing --]]
--[[ L["Reset All Aura Configs"] = "Reset All Aura Configs"--]] 
--[[Translation missing --]]
--[[ L[ [=[Reset ALL aura configurations to defaults?

This cannot be undone.]=] ] = [=[Reset ALL aura configurations to defaults?

This cannot be undone.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Reset ALL aura configurations to defaults?

This cannot be undone.]=] ] = [=[Reset ALL aura configurations to defaults?

This cannot be undone.]=]--]] 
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

%sThis cannot be undone.%s]=] ] = [=[Reset all bindings to defaults?

This will set:
• Left Click = Target Unit
• Right Click = Open Menu

%sThis cannot be undone.%s]=]--]] 
L["Reset All to Default"] = "Setze alle auf Standardwerte zurück"
L["Reset Aura Designer to Global"] = "Aura Designer auf global zurücksetzen"
--[[Translation missing --]]
--[[ L["Reset bindings to defaults (Target + Menu). %d custom binding(s) removed."] = "Reset bindings to defaults (Target + Menu). %d custom binding(s) removed."--]] 
--[[Translation missing --]]
--[[ L["Reset Border to Inherited"] = "Reset Border to Inherited"--]] 
--[[Translation missing --]]
--[[ L["Reset Colors to Default"] = "Reset Colors to Default"--]] 
--[[Translation missing --]]
--[[ L[ [=[Reset current profile to defaults?
Everything in it goes back to how a new profile starts, including Party, Raid, colours and auto layouts.]=] ] = [=[Reset current profile to defaults?
Everything in it goes back to how a new profile starts, including Party, Raid, colours and auto layouts.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=]--]] 
--[[Translation missing --]]
--[[ L["Reset Page"] = "Reset Page"--]] 
--[[Translation missing --]]
--[[ L["reset party + raid profiles to defaults"] = "reset party + raid profiles to defaults"--]] 
L["Reset Position"] = "Position zurücksetzen"
--[[Translation missing --]]
--[[ L["Reset Position to Global"] = "Reset Position to Global"--]] 
L["Reset Profile to Defaults"] = "Profil auf Standardwerte zurücksetzen"
--[[Translation missing --]]
--[[ L["reset settings window size/position"] = "reset settings window size/position"--]] 
--[[Translation missing --]]
--[[ L["Reset this setting to its global value."] = "Reset this setting to its global value."--]] 
--[[Translation missing --]]
--[[ L["Reset to Default"] = "Reset to Default"--]] 
L["Reset to Defaults"] = "Auf Standardwerte zurücksetzen"
--[[Translation missing --]]
--[[ L["Reset to Global"] = "Reset to Global"--]] 
--[[Translation missing --]]
--[[ L["Reset to Global Order"] = "Reset to Global Order"--]] 
--[[Translation missing --]]
--[[ L["Reset to inherited value"] = "Reset to inherited value"--]] 
--[[Translation missing --]]
--[[ L["Reset: %s"] = "Reset: %s"--]] 
--[[Translation missing --]]
--[[ L["Resolve"] = "Resolve"--]] 
L["Resource Bar"] = "Ressourcenbalken"
L["Resource Bar Settings"] = "Ressourcenbalken Einstellungen"
L["Resource Colors"] = "Ressourcenfarben"
--[[Translation missing --]]
--[[ L["Rested Indicator"] = "Rested Indicator"--]] 
--[[Translation missing --]]
--[[ L["Resting Icon"] = "Resting Icon"--]] 
--[[Translation missing --]]
--[[ L["Restore this filter's spell list to its defaults. Other filters are not affected."] = "Restore this filter's spell list to its defaults. Other filters are not affected."--]] 
--[[Translation missing --]]
--[[ L["Result"] = "Result"--]] 
--[[Translation missing --]]
--[[ L["Result: %s"] = "Result: %s"--]] 
--[[Translation missing --]]
--[[ L["Resurrection"] = "Resurrection"--]] 
--[[Translation missing --]]
--[[ L["Resurrection Icon"] = "Resurrection Icon"--]] 
--[[Translation missing --]]
--[[ L["Resurrection Icon Tooltips"] = "Resurrection Icon Tooltips"--]] 
--[[Translation missing --]]
--[[ L["Resurrection Incoming"] = "Resurrection Incoming"--]] 
--[[Translation missing --]]
--[[ L["Resurrection Pending"] = "Resurrection Pending"--]] 
L["Reverse Fill"] = "Umgekehrte Füllung"
L["Reverse Fill Direction"] = "Umgekehrte Füllrichtung"
--[[Translation missing --]]
--[[ L["Reverse Order"] = "Reverse Order"--]] 
L["Reverse Overlay Fill"] = "Überlagerungsfüllung umkehren"
--[[Translation missing --]]
--[[ L["Reverse Position"] = "Reverse Position"--]] 
--[[Translation missing --]]
--[[ L["Reverse the sort direction."] = "Reverse the sort direction."--]] 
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
--[[ L["Right-click to delete"] = "Right-click to delete"--]] 
--[[Translation missing --]]
--[[ L["Right-click to save"] = "Right-click to save"--]] 
--[[Translation missing --]]
--[[ L["Right-Click:"] = "Right-Click:"--]] 
--[[Translation missing --]]
--[[ L["Right-click: Edit/View"] = "Right-click: Edit/View"--]] 
--[[Translation missing --]]
--[[ L["Ring"] = "Ring"--]] 
--[[Translation missing --]]
--[[ L["Ring draws health and power as rings round a round portrait, and the frame becomes a square of Ring Size. The cast bar stays a bar."] = "Ring draws health and power as rings round a round portrait, and the frame becomes a square of Ring Size. The cast bar stays a bar."--]] 
--[[Translation missing --]]
--[[ L["Ring Size"] = "Ring Size"--]] 
--[[Translation missing --]]
--[[ L["Ring Text Template"] = "Ring Text Template"--]] 
--[[Translation missing --]]
--[[ L["Ring: Above"] = "Ring: Above"--]] 
--[[Translation missing --]]
--[[ L["Ring: Below"] = "Ring: Below"--]] 
--[[Translation missing --]]
--[[ L["Ring: Center"] = "Ring: Center"--]] 
--[[Translation missing --]]
--[[ L["Ring: Left Side"] = "Ring: Left Side"--]] 
--[[Translation missing --]]
--[[ L["Ring: Right Side"] = "Ring: Right Side"--]] 
--[[Translation missing --]]
--[[ L["Rings"] = "Rings"--]] 
--[[Translation missing --]]
--[[ L["Rings the buffs you can purge or steal from an enemy and shows them first."] = "Rings the buffs you can purge or steal from an enemy and shows them first."--]] 
--[[Translation missing --]]
--[[ L["Rings: %d"] = "Rings: %d"--]] 
--[[Translation missing --]]
--[[ L["Ripple"] = "Ripple"--]] 
L["Rogue"] = "Schurke"
--[[Translation missing --]]
--[[ L["Role"] = "Role"--]] 
--[[Translation missing --]]
--[[ L["Role Colors"] = "Role Colors"--]] 
--[[Translation missing --]]
--[[ L["Role Debuffs"] = "Role Debuffs"--]] 
L["Role Icon"] = "Rollenicon"
--[[Translation missing --]]
--[[ L["Role icon show/hide decisions and combat transitions"] = "Role icon show/hide decisions and combat transitions"--]] 
L["Role Priority"] = "Rollenpriorität"
--[[Translation missing --]]
--[[ L["Roles"] = "Roles"--]] 
--[[Translation missing --]]
--[[ L["Rounded Box"] = "Rounded Box"--]] 
--[[Translation missing --]]
--[[ L["Rounded Corners"] = "Rounded Corners"--]] 
L["Row Spacing"] = "Reihenabstand"
L["Rows"] = "Reihen"
L["Rows Grow From"] = "Reihen wachsen von"
--[[Translation missing --]]
--[[ L["Rule #%d (%s) is higher in the list and already matches these names, so this rule never applies. Move it above #%d to use it."] = "Rule #%d (%s) is higher in the list and already matches these names, so this rule never applies. Move it above #%d to use it."--]] 
--[[Translation missing --]]
--[[ L["Rules are checked top to bottom — the first one that matches a name wins. Drag a row by its grip to change priority."] = "Rules are checked top to bottom — the first one that matches a name wins. Drag a row by its grip to change priority."--]] 
--[[Translation missing --]]
--[[ L["Run"] = "Run"--]] 
--[[Translation missing --]]
--[[ L["Run %s again to turn this off."] = "Run %s again to turn this off."--]] 
L["Run Overlay Setup Wizard"] = "Überlagerungs-Einrichtungsassistent ausführen"
--[[Translation missing --]]
--[[ L["Run Script"] = "Run Script"--]] 
L["Run Setup Wizard"] = "Einrichtungsassistent starten"
L["Runic Power"] = "Runenmacht"
--[[Translation missing --]]
--[[ L["Runtime"] = "Runtime"--]] 
--[[Translation missing --]]
--[[ L["Runtime: %s"] = "Runtime: %s"--]] 
--[[Translation missing --]]
--[[ L["s"] = "s"--]] 
--[[Translation missing --]]
--[[ L["Same"] = "Same"--]] 
--[[Translation missing --]]
--[[ L["Same as Party Frames"] = "Same as Party Frames"--]] 
--[[Translation missing --]]
--[[ L["Same on both frames."] = "Same on both frames."--]] 
--[[Translation missing --]]
--[[ L["Same positions. %s keeps its own size and style."] = "Same positions. %s keeps its own size and style."--]] 
--[[Translation missing --]]
--[[ L["Same size and style. Each frame places it on its own."] = "Same size and style. Each frame places it on its own."--]] 
L["Save"] = "speichern"
L["Save & Close"] = "speichern & schließen"
--[[Translation missing --]]
--[[ L["Save Anyway"] = "Save Anyway"--]] 
L["Save Changes"] = "Änderungen speichern"
--[[Translation missing --]]
--[[ L["Saved"] = "Saved"--]] 
--[[Translation missing --]]
--[[ L["Saved Nicknames"] = "Saved Nicknames"--]] 
--[[Translation missing --]]
--[[ L["Saved nicknames"] = "Saved nicknames"--]] 
--[[Translation missing --]]
--[[ L["Scale"] = "Scale"--]] 
--[[Translation missing --]]
--[[ L["Scale the settings window."] = "Scale the settings window."--]] 
--[[Translation missing --]]
--[[ L["Screen (Free)"] = "Screen (Free)"--]] 
--[[Translation missing --]]
--[[ L["Script executed successfully."] = "Script executed successfully."--]] 
--[[Translation missing --]]
--[[ L["Script Runner"] = "Script Runner"--]] 
L["Scroll Down"] = "Nach unten scrollen"
L["Scroll Up"] = "Nach oben scrollen"
--[[Translation missing --]]
--[[ L["Search every setting..."] = "Search every setting..."--]] 
--[[Translation missing --]]
--[[ L["Search fonts..."] = "Search fonts..."--]] 
--[[Translation missing --]]
--[[ L["Search Results"] = "Search Results"--]] 
--[[Translation missing --]]
--[[ L["Search sounds..."] = "Search sounds..."--]] 
--[[Translation missing --]]
--[[ L["Search spells..."] = "Search spells..."--]] 
--[[Translation missing --]]
--[[ L["Search textures..."] = "Search textures..."--]] 
--[[Translation missing --]]
--[[ L["Search unavailable during combat"] = "Search unavailable during combat"--]] 
L["Search..."] = "suche..."
--[[Translation missing --]]
--[[ L["Second frame"] = "Second frame"--]] 
L["Seconds"] = "Sekunden"
--[[Translation missing --]]
--[[ L["Secure header creation, attributes and re-anchoring"] = "Secure header creation, attributes and re-anchoring"--]] 
--[[Translation missing --]]
--[[ L["Secure position handler trigger and snippet runs"] = "Secure position handler trigger and snippet runs"--]] 
--[[Translation missing --]]
--[[ L["Secure sort handler, snippets and frame registration"] = "Secure sort handler, snippets and frame registration"--]] 
--[[Translation missing --]]
--[[ L["See Also:"] = "See Also:"--]] 
--[[Translation missing --]]
--[[ L["Segment Reveal"] = "Segment Reveal"--]] 
--[[Translation missing --]]
--[[ L["Select"] = "Select"--]] 
--[[Translation missing --]]
--[[ L["Select a debuff to hide it from this bar. These are the only debuffs the game lets us hide."] = "Select a debuff to hide it from this bar. These are the only debuffs the game lets us hide."--]] 
--[[Translation missing --]]
--[[ L["Select a destination"] = "Select a destination"--]] 
--[[Translation missing --]]
--[[ L["Select a filter"] = "Select a filter"--]] 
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
--[[ L["Selected filters are combined — a buff matching any of them is shown."] = "Selected filters are combined — a buff matching any of them is shown."--]] 
--[[Translation missing --]]
--[[ L["Selected: %d"] = "Selected: %d"--]] 
--[[Translation missing --]]
--[[ L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = [=[Selecting an option will disable the other addon(s)
and reload your UI.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = [=[Selecting an option will disable the other addon(s)
and reload your UI.]=]--]] 
--[[Translation missing --]]
--[[ L["Selection"] = "Selection"--]] 
--[[Translation missing --]]
--[[ L["Selection Highlight"] = "Selection Highlight"--]] 
--[[Translation missing --]]
--[[ L["Selection Settings"] = "Selection Settings"--]] 
--[[Translation missing --]]
--[[ L["Selection, hover, aggro and threat highlights."] = "Selection, hover, aggro and threat highlights."--]] 
--[[Translation missing --]]
--[[ L["Self"] = "Self"--]] 
L["Self Position"] = "Eigene Position"
--[[Translation missing --]]
--[[ L["Self-Target Color"] = "Self-Target Color"--]] 
--[[Translation missing --]]
--[[ L["Separate"] = "Separate"--]] 
--[[Translation missing --]]
--[[ L["Separate All"] = "Separate All"--]] 
--[[Translation missing --]]
--[[ L["Separate by default"] = "Separate by default"--]] 
--[[Translation missing --]]
--[[ L["Separate by default because it follows the way health fills, which mirroring does not flip."] = "Separate by default because it follows the way health fills, which mirroring does not flip."--]] 
--[[Translation missing --]]
--[[ L["Separate by default for the same reason as Absorbs."] = "Separate by default for the same reason as Absorbs."--]] 
--[[Translation missing --]]
--[[ L["Separate Combat Fade"] = "Separate Combat Fade"--]] 
--[[Translation missing --]]
--[[ L["Separate In-Combat Fade"] = "Separate In-Combat Fade"--]] 
L["Separate Melee & Ranged DPS"] = "Trenne Nahkampf & Fernkampf DPS"
--[[Translation missing --]]
--[[ L["Separate Pet Group"] = "Separate Pet Group"--]] 
--[[Translation missing --]]
--[[ L["Separator"] = "Separator"--]] 
--[[Translation missing --]]
--[[ L["Set 3D Portrait to 3D Model to change this."] = "Set 3D Portrait to 3D Model to change this."--]] 
L["Set a font and outline style, then click Apply to update ALL text elements."] = "Wähle eine Schriftart und Umrissart, dann klicke auf akzeptieren um ALLE Text Elemente zu aktualisieren."
--[[Translation missing --]]
--[[ L["Set by the active auto layout"] = "Set by the active auto layout"--]] 
--[[Translation missing --]]
--[[ L["Set by this auto layout"] = "Set by this auto layout"--]] 
--[[Translation missing --]]
--[[ L["Set Focus"] = "Set Focus"--]] 
--[[Translation missing --]]
--[[ L["Set for this pinned set"] = "Set for this pinned set"--]] 
--[[Translation missing --]]
--[[ L["Set Frame Style to Bars to change this."] = "Set Frame Style to Bars to change this."--]] 
--[[Translation missing --]]
--[[ L["Set Frame Style to Ring to change this."] = "Set Frame Style to Ring to change this."--]] 
--[[Translation missing --]]
--[[ L["Set per indicator. Can't blend colors — always steps."] = "Set per indicator. Can't blend colors — always steps."--]] 
--[[Translation missing --]]
--[[ L["Set the per-dispel-type colours on the %s."] = "Set the per-dispel-type colours on the %s."--]] 
--[[Translation missing --]]
--[[ L["Set up its Triggers, then add effects the same way as any other pool."] = "Set up its Triggers, then add effects the same way as any other pool."--]] 
--[[Translation missing --]]
--[[ L["Set up separately for each specialization."] = "Set up separately for each specialization."--]] 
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
--[[ L["Settings search: breadcrumb resolution and navigation failures"] = "Settings search: breadcrumb resolution and navigation failures"--]] 
--[[Translation missing --]]
--[[ L["Settings that start out different on each frame."] = "Settings that start out different on each frame."--]] 
--[[Translation missing --]]
--[[ L["Settings to Apply"] = "Settings to Apply"--]] 
--[[Translation missing --]]
--[[ L["Settings to include"] = "Settings to include"--]] 
--[[Translation missing --]]
--[[ L["Settings window internals — slider drag paths, relayout"] = "Settings window internals — slider drag paths, relayout"--]] 
--[[Translation missing --]]
--[[ L["Setup"] = "Setup"--]] 
--[[Translation missing --]]
--[[ L["Setup wizard strings are no longer supported."] = "Setup wizard strings are no longer supported."--]] 
L["Setup Wizards"] = "Einrichtungsassistenten"
L["Shadow"] = "Schatten"
L["Shadow Color"] = "Schattenfarbe"
--[[Translation missing --]]
--[[ L["Shadow Colour"] = "Shadow Colour"--]] 
--[[Translation missing --]]
--[[ L["Shadow offset and colour are controlled in General > Global Fonts."] = "Shadow offset and colour are controlled in General > Global Fonts."--]] 
--[[Translation missing --]]
--[[ L["Shadow offset and colour are set in %s."] = "Shadow offset and colour are set in %s."--]] 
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
--[[ L["Shape"] = "Shape"--]] 
--[[Translation missing --]]
--[[ L["Shapes"] = "Shapes"--]] 
--[[Translation missing --]]
--[[ L["Share now"] = "Share now"--]] 
--[[Translation missing --]]
--[[ L["Share via"] = "Share via"--]] 
--[[Translation missing --]]
--[[ L["Shared"] = "Shared"--]] 
--[[Translation missing --]]
--[[ L["Shared across all your specializations."] = "Shared across all your specializations."--]] 
--[[Translation missing --]]
--[[ L["Shared Border"] = "Shared Border"--]] 
--[[Translation missing --]]
--[[ L["Shared by all duration text."] = "Shared by all duration text."--]] 
--[[Translation missing --]]
--[[ L["Shared UI kit"] = "Shared UI kit"--]] 
--[[Translation missing --]]
--[[ L["Shared, but flipped left to right, so the frames face each other."] = "Shared, but flipped left to right, so the frames face each other."--]] 
--[[Translation missing --]]
--[[ L["Sharing & Sync"] = "Sharing & Sync"--]] 
--[[Translation missing --]]
--[[ L["Shields & Heals"] = "Shields & Heals"--]] 
L["Shift+Left Click"] = "Shift+Linksklick"
L["Shift+Right Click"] = "Shift+Rechtsklick"
--[[Translation missing --]]
--[[ L["Shortens the bar so it sits inside the frame border instead of spanning its full length. Leave off to keep the bar exactly as long as the health bar, with the frame border overlapping its ends."] = "Shortens the bar so it sits inside the frame border instead of spanning its full length. Leave off to keep the bar exactly as long as the health bar, with the frame border overlapping its ends."--]] 
--[[Translation missing --]]
--[[ L["Shortest Remaining"] = "Shortest Remaining"--]] 
--[[Translation missing --]]
--[[ L["Show"] = "Show"--]] 
--[[Translation missing --]]
--[[ L["SHOW"] = "SHOW"--]] 
--[[Translation missing --]]
--[[ L["Show a pulsing yellow glow around the frame."] = "Show a pulsing yellow glow around the frame."--]] 
--[[Translation missing --]]
--[[ L["Show a soft gold glow around the outside of the frame."] = "Show a soft gold glow around the outside of the frame."--]] 
--[[Translation missing --]]
--[[ L["Show All Roles Out of Combat"] = "Show All Roles Out of Combat"--]] 
--[[Translation missing --]]
--[[ L["Show All Textures"] = "Show All Textures"--]] 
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
--[[ L["Show Caster Name"] = "Show Caster Name"--]] 
--[[Translation missing --]]
--[[ L["Show Cooldown Swipe"] = "Show Cooldown Swipe"--]] 
--[[Translation missing --]]
--[[ L["Show Corner Marker"] = "Show Corner Marker"--]] 
--[[Translation missing --]]
--[[ L["show DandersFrames users in your group"] = "show DandersFrames users in your group"--]] 
L["Show Debuffs"] = "Debuffs anzeigen"
--[[Translation missing --]]
--[[ L["Show Dispel Icon"] = "Show Dispel Icon"--]] 
--[[Translation missing --]]
--[[ L["Show Dispel Symbol"] = "Show Dispel Symbol"--]] 
--[[Translation missing --]]
--[[ L["Show Dispel Text"] = "Show Dispel Text"--]] 
--[[Translation missing --]]
--[[ L["Show DPS"] = "Show DPS"--]] 
--[[Translation missing --]]
--[[ L["Show Duration"] = "Show Duration"--]] 
--[[Translation missing --]]
--[[ L["Show Duration Numbers"] = "Show Duration Numbers"--]] 
--[[Translation missing --]]
--[[ L["Show Duration Text"] = "Show Duration Text"--]] 
--[[Translation missing --]]
--[[ L["Show Empower Stages"] = "Show Empower Stages"--]] 
L["Show every buff with no filtering."] = "Zeigt jeden Buff ohne Filterung."
L["Show every debuff with no filtering."] = "Zeigt jeden Debuff ohne Filterung."
--[[Translation missing --]]
--[[ L["Show every debuff. Tick Hide on a category to take it away."] = "Show every debuff. Tick Hide on a category to take it away."--]] 
--[[Translation missing --]]
--[[ L["Show Expiring Border"] = "Show Expiring Border"--]] 
--[[Translation missing --]]
--[[ L["Show Expiring Tint"] = "Show Expiring Tint"--]] 
--[[Translation missing --]]
--[[ L["Show for Roles"] = "Show for Roles"--]] 
--[[Translation missing --]]
--[[ L["Show Frame Border"] = "Show Frame Border"--]] 
L["Show Gradient"] = "Farbverlauf anzeigen"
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
--[[ L["Show Hover State"] = "Show Hover State"--]] 
--[[Translation missing --]]
--[[ L["Show Icon"] = "Show Icon"--]] 
--[[Translation missing --]]
--[[ L["Show In Combat"] = "Show In Combat"--]] 
--[[Translation missing --]]
--[[ L["Show in content types:"] = "Show in content types:"--]] 
--[[Translation missing --]]
--[[ L["Show in Solo Mode"] = "Show in Solo Mode"--]] 
--[[Translation missing --]]
--[[ L["Show In-Combat Fade When Hovering"] = "Show In-Combat Fade When Hovering"--]] 
--[[Translation missing --]]
--[[ L["Show Interrupted Visual"] = "Show Interrupted Visual"--]] 
--[[Translation missing --]]
--[[ L["Show Kick-Ready Mark"] = "Show Kick-Ready Mark"--]] 
--[[Translation missing --]]
--[[ L["Show Label"] = "Show Label"--]] 
--[[Translation missing --]]
--[[ L["Show Latency"] = "Show Latency"--]] 
--[[Translation missing --]]
--[[ L["Show LFG Eye for Cross-Instance"] = "Show LFG Eye for Cross-Instance"--]] 
--[[Translation missing --]]
--[[ L["Show Main Assist"] = "Show Main Assist"--]] 
--[[Translation missing --]]
--[[ L["Show Main Tank"] = "Show Main Tank"--]] 
--[[Translation missing --]]
--[[ L["Show me"] = "Show me"--]] 
L["Show Minimap Button"] = "Minimap Button anzeigen "
--[[Translation missing --]]
--[[ L["Show Offscreen Nameplates"] = "Show Offscreen Nameplates"--]] 
--[[Translation missing --]]
--[[ L["Show older releases"] = "Show older releases"--]] 
--[[Translation missing --]]
--[[ L["Show On Current Health Only"] = "Show On Current Health Only"--]] 
--[[Translation missing --]]
--[[ L["Show on Hover"] = "Show on Hover"--]] 
--[[Translation missing --]]
--[[ L["Show on Hover Only"] = "Show on Hover Only"--]] 
--[[Translation missing --]]
--[[ L["Show only friendly boss units that can be healed"] = "Show only friendly boss units that can be healed"--]] 
--[[Translation missing --]]
--[[ L["Show Out of Combat"] = "Show Out of Combat"--]] 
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
--[[ L["Show Placeholder Frames in Test Mode"] = "Show Placeholder Frames in Test Mode"--]] 
--[[Translation missing --]]
--[[ L["Show Portrait"] = "Show Portrait"--]] 
--[[Translation missing --]]
--[[ L["Show Power Bar"] = "Show Power Bar"--]] 
--[[Translation missing --]]
--[[ L["Show rested indicators when in a rested area (inn, city)."] = "Show rested indicators when in a rested area (inn, city)."--]] 
--[[Translation missing --]]
--[[ L["Show Shadow"] = "Show Shadow"--]] 
--[[Translation missing --]]
--[[ L["Show Spark"] = "Show Spark"--]] 
--[[Translation missing --]]
--[[ L["Show Spell Name"] = "Show Spell Name"--]] 
--[[Translation missing --]]
--[[ L["Show Spell Target"] = "Show Spell Target"--]] 
--[[Translation missing --]]
--[[ L["Show Stacks"] = "Show Stacks"--]] 
--[[Translation missing --]]
--[[ L["Show Tail"] = "Show Tail"--]] 
--[[Translation missing --]]
--[[ L["Show Tank"] = "Show Tank"--]] 
--[[Translation missing --]]
--[[ L["Show Target Name"] = "Show Target Name"--]] 
--[[Translation missing --]]
--[[ L["Show Text"] = "Show Text"--]] 
L["Show the animated ZZZ icon on the player frame."] = "Das animierte ZZZ-Symbol am Spielerfenster anzeigen."
L["Show the DF color picker when any addon opens a color picker."] = "Zeige DF Farbauswahl immer wenn ein Addon eine Farbauswahl öffnet."
--[[Translation missing --]]
--[[ L["Show the dragon and the border on this classification."] = "Show the dragon and the border on this classification."--]] 
--[[Translation missing --]]
--[[ L["Show the login message"] = "Show the login message"--]] 
--[[Translation missing --]]
--[[ L["Show the triggering cooldown's icon"] = "Show the triggering cooldown's icon"--]] 
L["Show Timer"] = "Timer anzeigen"
--[[Translation missing --]]
--[[ L["Show Untargeted Casts"] = "Show Untargeted Casts"--]] 
--[[Translation missing --]]
--[[ L["Show When"] = "Show When"--]] 
--[[Translation missing --]]
--[[ L["Show When Missing"] = "Show When Missing"--]] 
--[[Translation missing --]]
--[[ L["Show when Power Infusion is on Cooldown"] = "Show when Power Infusion is on Cooldown"--]] 
--[[Translation missing --]]
--[[ L["Show X Mark"] = "Show X Mark"--]] 
L["Show:"] = "Anzeigen:"
--[[Translation missing --]]
--[[ L["Showing %d of %d effects. Untick any you don't want this indicator to show."] = "Showing %d of %d effects. Untick any you don't want this indicator to show."--]] 
--[[Translation missing --]]
--[[ L["Showing %s settings in the current profile. Click a row to jump to the setting."] = "Showing %s settings in the current profile. Click a row to jump to the setting."--]] 
--[[Translation missing --]]
--[[ L["Showing the settings on the Global tab: account-wide ones, and those shared by Party and Raid. Click a row to jump to the setting."] = "Showing the settings on the Global tab: account-wide ones, and those shared by Party and Raid. Click a row to jump to the setting."--]] 
--[[Translation missing --]]
--[[ L["Shown"] = "Shown"--]] 
--[[Translation missing --]]
--[[ L["Shows a bar on each icon that drains with the aura's remaining time."] = "Shows a bar on each icon that drains with the aura's remaining time."--]] 
--[[Translation missing --]]
--[[ L["Shows a bar when an enemy is casting a spell targeting a party/raid member."] = "Shows a bar when an enemy is casting a spell targeting a party/raid member."--]] 
L["Shows a border ring around the entire frame when a boss debuff is active."] = "Zeigt einen Rahmenring um den gesamten Rahmen, wenn ein Boss-Debuff aktiv ist."
L["Shows a colored border/glow when a dispellable debuff is present."] = "Zeigt einen farbigen Rahmen/ein Leuchten, wenn ein bannbarer Debuff vorhanden ist."
--[[Translation missing --]]
--[[ L["Shows a glow at max health when absorb exceeds the clamp limit."] = "Shows a glow at max health when absorb exceeds the clamp limit."--]] 
--[[Translation missing --]]
--[[ L["Shows a glow at the end of the health bar when the absorb is bigger than the missing health."] = "Shows a glow at the end of the health bar when the absorb is bigger than the missing health."--]] 
--[[Translation missing --]]
--[[ L["Shows a group member's ping on the frame of the unit they pinged."] = "Shows a group member's ping on the frame of the unit they pinged."--]] 
--[[Translation missing --]]
--[[ L["Shows a short letter code on each debuff for its dispel type — Ma for Magic, Po for Poison, and so on. Uses the game's own wording for your language."] = "Shows a short letter code on each debuff for its dispel type — Ma for Magic, Po for Poison, and so on. Uses the game's own wording for your language."--]] 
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
--[[ L["Shows who is worth infusing, and goes dark while your Power Infusion is on cooldown."] = "Shows who is worth infusing, and goes dark while your Power Infusion is on cooldown."--]] 
--[[Translation missing --]]
--[[ L["Side"] = "Side"--]] 
--[[Translation missing --]]
--[[ L["Side Menu"] = "Side Menu"--]] 
--[[Translation missing --]]
--[[ L["Sides Axis"] = "Sides Axis"--]] 
--[[Translation missing --]]
--[[ L["Sides Only"] = "Sides Only"--]] 
--[[Translation missing --]]
--[[ L["Single Bar"] = "Single Bar"--]] 
--[[Translation missing --]]
--[[ L["Single Select"] = "Single Select"--]] 
L["Size"] = "Größe"
L["Size & Orientation"] = "Größe & Position"
--[[Translation missing --]]
--[[ L["Size & Position"] = "Size & Position"--]] 
--[[Translation missing --]]
--[[ L["Size & Spacing"] = "Size & Spacing"--]] 
--[[Translation missing --]]
--[[ L["Size & Spacing From"] = "Size & Spacing From"--]] 
--[[Translation missing --]]
--[[ L["Size & Style"] = "Size & Style"--]] 
--[[Translation missing --]]
--[[ L["Size (0 = bar height)"] = "Size (0 = bar height)"--]] 
--[[Translation missing --]]
--[[ L["Size (0 = frame height)"] = "Size (0 = frame height)"--]] 
--[[Translation missing --]]
--[[ L["size and style shared"] = "size and style shared"--]] 
--[[Translation missing --]]
--[[ L["Size and style."] = "Size and style."--]] 
--[[Translation missing --]]
--[[ L["Size Step"] = "Size Step"--]] 
--[[Translation missing --]]
--[[ L["Size, colours and what it shows."] = "Size, colours and what it shows."--]] 
--[[Translation missing --]]
--[[ L["Size, style (3D, 2D, class), zoom, border."] = "Size, style (3D, 2D, class), zoom, border."--]] 
--[[Translation missing --]]
--[[ L["Sized as %s"] = "Sized as %s"--]] 
--[[Translation missing --]]
--[[ L["Sizes and positions are not copied from group frames."] = "Sizes and positions are not copied from group frames."--]] 
--[[Translation missing --]]
--[[ L["Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Height slider below greys out while this is on."] = "Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Height slider below greys out while this is on."--]] 
--[[Translation missing --]]
--[[ L["Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Width slider below greys out while this is on."] = "Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Width slider below greys out while this is on."--]] 
--[[Translation missing --]]
--[[ L["Skip for now"] = "Skip for now"--]] 
--[[Translation missing --]]
--[[ L["Skip the highlight on tanks in your group — they are supposed to have threat, so lighting them up is noise. Everyone else still shows."] = "Skip the highlight on tanks in your group — they are supposed to have threat, so lighting them up is noise. Everyone else still shows."--]] 
L["Skyfury (Shaman)"] = "Himmelszorn (Schamane)"
--[[Translation missing --]]
--[[ L["Skyriding"] = "Skyriding"--]] 
--[[Translation missing --]]
--[[ L["Slide In"] = "Slide In"--]] 
--[[Translation missing --]]
--[[ L["Smart Res:"] = "Smart Res:"--]] 
--[[Translation missing --]]
--[[ L["Smart Resurrection"] = "Smart Resurrection"--]] 
--[[Translation missing --]]
--[[ L["Smooth"] = "Smooth"--]] 
L["Smooth Bar Animation"] = "Flüssige Balkenanimation"
--[[Translation missing --]]
--[[ L["Snap to Grid"] = "Snap to Grid"--]] 
--[[Translation missing --]]
--[[ L["Snaps sizes and borders to exact pixels for crisp rendering."] = "Snaps sizes and borders to exact pixels for crisp rendering."--]] 
--[[Translation missing --]]
--[[ L["Soft Edge"] = "Soft Edge"--]] 
--[[Translation missing --]]
--[[ L["Softens the end of the fill."] = "Softens the end of the fill."--]] 
--[[Translation missing --]]
--[[ L["Solid"] = "Solid"--]] 
--[[Translation missing --]]
--[[ L["Solid (BLEND)"] = "Solid (BLEND)"--]] 
--[[Translation missing --]]
--[[ L["Solid Border"] = "Solid Border"--]] 
--[[Translation missing --]]
--[[ L["Solid Square"] = "Solid Square"--]] 
--[[Translation missing --]]
--[[ L["Solo"] = "Solo"--]] 
--[[Translation missing --]]
--[[ L["Solo Mode"] = "Solo Mode"--]] 
--[[Translation missing --]]
--[[ L["Solo mode %s"] = "Solo mode %s"--]] 
L["Solo Mode: Show your player frame when not in a group."] = "Solo-Modus: Zeige deinen Spielerrahmen an, wenn du nicht in einer Gruppe bist."
--[[Translation missing --]]
--[[ L["Some bars in this ring overlap and draw over each other."] = "Some bars in this ring overlap and draw over each other."--]] 
--[[Translation missing --]]
--[[ L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = [=[Some bindings use spells that are not available
to your current class or specialization.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = [=[Some bindings use spells that are not available
to your current class or specialization.]=]--]] 
--[[Translation missing --]]
--[[ L["Some changes only take effect after a reload."] = "Some changes only take effect after a reload."--]] 
--[[Translation missing --]]
--[[ L[ [=[Some of your profiles came from retail. Their Aura Designer setup has been put aside because spell IDs differ on WoW Forever, and comes back if you use them on retail again.

WoW Forever has no built-in spell list yet: create a custom filter in the Filter Designer and add spells by ID.]=] ] = [=[Some of your profiles came from retail. Their Aura Designer setup has been put aside because spell IDs differ on WoW Forever, and comes back if you use them on retail again.

WoW Forever has no built-in spell list yet: create a custom filter in the Filter Designer and add spells by ID.]=]--]] 
--[[Translation missing --]]
--[[ L["Some of your profiles came from WoW Forever. Their Aura Designer setup has been put aside because spell IDs differ on retail, and comes back if you use them on WoW Forever again."] = "Some of your profiles came from WoW Forever. Their Aura Designer setup has been put aside because spell IDs differ on retail, and comes back if you use them on WoW Forever again."--]] 
L["Sort by Class (within role)"] = "Sortiere nach Klasse (innerhalb der Rolle)"
--[[Translation missing --]]
--[[ L["Sort Order"] = "Sort Order"--]] 
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = "Sortiere Gruppenmitglieder nach Rolle, Klasse und Name. Sortierreihenfolge: Eigene Position > Rolle > Klasse > Name"
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = "Sortiere Gruppenmitglieder nach Rolle, Klasse und Name. Sortierreihenfolge: Eigene Position > Rolle > Klasse > Name"
--[[Translation missing --]]
--[[ L["Sort your own auras before other players'. Unavailable on Default (which already shows yours first) and on Order Applied (which keeps one fixed order)."] = "Sort your own auras before other players'. Unavailable on Default (which already shows yours first) and on Order Applied (which keeps one fixed order)."--]] 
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
--[[ L["Sound alerts play when anyone gains this buff, including your own casts."] = "Sound alerts play when anyone gains this buff, including your own casts."--]] 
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
--[[ L["Space inside this ring, between it and the ring or portrait within."] = "Space inside this ring, between it and the ring or portrait within."--]] 
--[[Translation missing --]]
--[[ L["Spacing"] = "Spacing"--]] 
--[[Translation missing --]]
--[[ L["Spacing X"] = "Spacing X"--]] 
--[[Translation missing --]]
--[[ L["Spacing Y"] = "Spacing Y"--]] 
--[[Translation missing --]]
--[[ L["Spark"] = "Spark"--]] 
--[[Translation missing --]]
--[[ L["Spec & Character"] = "Spec & Character"--]] 
--[[Translation missing --]]
--[[ L["Spec Default"] = "Spec Default"--]] 
--[[Translation missing --]]
--[[ L["Spec Icon"] = "Spec Icon"--]] 
--[[Translation missing --]]
--[[ L["Spec:"] = "Spec:"--]] 
--[[Translation missing --]]
--[[ L["Specialization"] = "Specialization"--]] 
--[[Translation missing --]]
--[[ L["Specialization data not available."] = "Specialization data not available."--]] 
--[[Translation missing --]]
--[[ L["Spell database may be outdated."] = "Spell database may be outdated."--]] 
--[[Translation missing --]]
--[[ L["Spell database: %s (build %d)"] = "Spell database: %s (build %d)"--]] 
--[[Translation missing --]]
--[[ L["Spell Group"] = "Spell Group"--]] 
--[[Translation missing --]]
--[[ L["Spell Icon"] = "Spell Icon"--]] 
--[[Translation missing --]]
--[[ L["Spell ID"] = "Spell ID"--]] 
--[[Translation missing --]]
--[[ L["Spell IDs: %s"] = "Spell IDs: %s"--]] 
--[[Translation missing --]]
--[[ L["Spell Name"] = "Spell Name"--]] 
--[[Translation missing --]]
--[[ L["Spell Name Position"] = "Spell Name Position"--]] 
L["Spell:"] = "Spell:"
L["Spells"] = "Spells"
L["Spells flagged as important by Blizzard."] = "Zauber, die von Blizzard als wichtig markiert wurden."
--[[Translation missing --]]
--[[ L["Spells you choose yourself"] = "Spells you choose yourself"--]] 
--[[Translation missing --]]
--[[ L["Spirit of Redemption Fading"] = "Spirit of Redemption Fading"--]] 
--[[Translation missing --]]
--[[ L["Split (Mine + Others)"] = "Split (Mine + Others)"--]] 
L["Square"] = "Quadrat"
--[[Translation missing --]]
--[[ L["Square Color"] = "Square Color"--]] 
--[[Translation missing --]]
--[[ L["Stack Anchor"] = "Stack Anchor"--]] 
--[[Translation missing --]]
--[[ L["Stack Count"] = "Stack Count"--]] 
--[[Translation missing --]]
--[[ L["Stack Font"] = "Stack Font"--]] 
--[[Translation missing --]]
--[[ L["Stack Gained"] = "Stack Gained"--]] 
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
--[[Translation missing --]]
--[[ L["Standard"] = "Standard"--]] 
--[[Translation missing --]]
--[[ L["Standard buff visibility is managed on the Buff Bar page."] = "Standard buff visibility is managed on the Buff Bar page."--]] 
--[[Translation missing --]]
--[[ L["Standard Buffs"] = "Standard Buffs"--]] 
L["Standard Buffs are also visible on frames."] = "Standard-Buffs sind ebenfalls auf Rahmen sichtbar."
--[[Translation missing --]]
--[[ L["Star"] = "Star"--]] 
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
End: Below/right of groups.]=] ] = [=[Start: Above/left of groups.
Center: Middle of the group.
End: Below/right of groups.]=]--]] 
--[[Translation missing --]]
--[[ L["Starts at"] = "Starts at"--]] 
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
--[[ L["Status Icons"] = "Status Icons"--]] 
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
--[[ L["steps"] = "steps"--]] 
--[[Translation missing --]]
--[[ L["Stops the health bar at the inner edge of the frame border instead of running under it, so the border sits over the frame background rather than over health. The resource bar keeps inside the border too."] = "Stops the health bar at the inner edge of the frame border instead of running under it, so the border sits over the frame background rather than over health. The resource bar keeps inside the border too."--]] 
--[[Translation missing --]]
--[[ L["Stops the raid buffs tracked here from also taking up a slot in the normal buff row, so the missing-buff icon is the only place they appear."] = "Stops the raid buffs tracked here from also taking up a slot in the normal buff row, so the missing-buff icon is the only place they appear."--]] 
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
--[[ L["Support / diagnostics"] = "Support / diagnostics"--]] 
--[[Translation missing --]]
--[[ L["Support DandersFrames Development"] = "Support DandersFrames Development"--]] 
--[[Translation missing --]]
--[[ L["Support DandersFrames on Patreon"] = "Support DandersFrames on Patreon"--]] 
--[[Translation missing --]]
--[[ L["Support with Patreon"] = "Support with Patreon"--]] 
--[[Translation missing --]]
--[[ L["Support with PayPal"] = "Support with PayPal"--]] 
--[[Translation missing --]]
--[[ L["Switch this on under Triggers first — the helper is not watching it."] = "Switch this on under Triggers first — the helper is not watching it."--]] 
--[[Translation missing --]]
--[[ L["Switched to profile: %s"] = "Switched to profile: %s"--]] 
--[[Translation missing --]]
--[[ L["Switched to profile: %s (%s)"] = "Switched to profile: %s (%s)"--]] 
--[[Translation missing --]]
--[[ L["Switches to a second color while the buff is inside its refresh window — the moment when recasting wastes none of the remaining time. The game sets this window per spell, so there is no threshold to choose. Buffs you cannot refresh never have one."] = "Switches to a second color while the buff is inside its refresh window — the moment when recasting wastes none of the remaining time. The game sets this window per spell, so there is no threshold to choose. Buffs you cannot refresh never have one."--]] 
--[[Translation missing --]]
--[[ L["Symbiotic Relationship"] = "Symbiotic Relationship"--]] 
--[[Translation missing --]]
--[[ L["Symbol Opacity"] = "Symbol Opacity"--]] 
--[[Translation missing --]]
--[[ L["Symbol Position"] = "Symbol Position"--]] 
--[[Translation missing --]]
--[[ L["Symbol Size"] = "Symbol Size"--]] 
--[[Translation missing --]]
--[[ L["Sync"] = "Sync"--]] 
--[[Translation missing --]]
--[[ L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=]--]] 
--[[Translation missing --]]
--[[ L["Sync from WoW"] = "Sync from WoW"--]] 
L["Sync with %s"] = "Sync. mit %s"
--[[Translation missing --]]
--[[ L["Sync with Raid"] = "Sync with Raid"--]] 
--[[Translation missing --]]
--[[ L["Sync: %s"] = "Sync: %s"--]] 
--[[Translation missing --]]
--[[ L["Synced with %s"] = "Synced with %s"--]] 
--[[Translation missing --]]
--[[ L["Synced: %s"] = "Synced: %s"--]] 
--[[Translation missing --]]
--[[ L["Tail Offset X"] = "Tail Offset X"--]] 
--[[Translation missing --]]
--[[ L["Take Class Power off the rings to change this."] = "Take Class Power off the rings to change this."--]] 
L["Tank"] = "Tank"
--[[Translation missing --]]
--[[ L["Tank Blessing"] = "Tank Blessing"--]] 
--[[Translation missing --]]
--[[ L["Tank Cooldowns"] = "Tank Cooldowns"--]] 
--[[Translation missing --]]
--[[ L["Tank Icon Path"] = "Tank Icon Path"--]] 
--[[Translation missing --]]
--[[ L["Tank Text"] = "Tank Text"--]] 
--[[Translation missing --]]
--[[ L["Tanking (Red)"] = "Tanking (Red)"--]] 
--[[Translation missing --]]
--[[ L["Tanking Text"] = "Tanking Text"--]] 
--[[Translation missing --]]
--[[ L["Tanks"] = "Tanks"--]] 
--[[Translation missing --]]
--[[ L["Tapped"] = "Tapped"--]] 
--[[Translation missing --]]
--[[ L["TARGET"] = "TARGET"--]] 
--[[Translation missing --]]
--[[ L["Target"] = "Target"--]] 
--[[Translation missing --]]
--[[ L["Target Marker Icon"] = "Target Marker Icon"--]] 
--[[Translation missing --]]
--[[ L["Target Name"] = "Target Name"--]] 
--[[Translation missing --]]
--[[ L["Target Name Class Color"] = "Target Name Class Color"--]] 
--[[Translation missing --]]
--[[ L["Target Name Position"] = "Target Name Position"--]] 
--[[Translation missing --]]
--[[ L["Target of Target"] = "Target of Target"--]] 
--[[Translation missing --]]
--[[ L["Target of Target can only be Blizzard when Target is."] = "Target of Target can only be Blizzard when Target is."--]] 
--[[Translation missing --]]
--[[ L["Target on cast"] = "Target on cast"--]] 
--[[Translation missing --]]
--[[ L["Target only exists when you have a target, so its rules usually differ."] = "Target only exists when you have a target, so its rules usually differ."--]] 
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
--[[ L["Targeted List cast pickup + why a cast was dropped, stop, interrupter lookup"] = "Targeted List cast pickup + why a cast was dropped, stop, interrupter lookup"--]] 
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
--[[ L["Targeting"] = "Targeting"--]] 
--[[Translation missing --]]
--[[ L["Targeting Fallback:"] = "Targeting Fallback:"--]] 
--[[Translation missing --]]
--[[ L["Targeting: %s"] = "Targeting: %s"--]] 
--[[Translation missing --]]
--[[ L["Template Name"] = "Template Name"--]] 
--[[Translation missing --]]
--[[ L["Template:"] = "Template:"--]] 
--[[Translation missing --]]
--[[ L["Templates"] = "Templates"--]] 
--[[Translation missing --]]
--[[ L["Templates can be used by Party, Raid, Auto Layouts and Pinned Frames."] = "Templates can be used by Party, Raid, Auto Layouts and Pinned Frames."--]] 
L["Test"] = "Test"
--[[Translation missing --]]
--[[ L["Test Count"] = "Test Count"--]] 
--[[Translation missing --]]
--[[ L["Test frames stay visible while frames are unlocked - they will hide when you lock."] = "Test frames stay visible while frames are unlocked - they will hide when you lock."--]] 
L["Test Mode"] = "Testmodus"
L["Test mode disabled."] = "Testmodus deaktiviert."
L["Test mode enabled."] = "Testmodus aktiviert."
--[[Translation missing --]]
--[[ L["Test mode ended — entering combat."] = "Test mode ended — entering combat."--]] 
--[[Translation missing --]]
--[[ L["Test mode is on"] = "Test mode is on"--]] 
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
--[[ L["Text Designer render and mirror state"] = "Text Designer render and mirror state"--]] 
--[[Translation missing --]]
--[[ L["Text Designer Template"] = "Text Designer Template"--]] 
--[[Translation missing --]]
--[[ L["Text Elements"] = "Text Elements"--]] 
--[[Translation missing --]]
--[[ L["Text Font"] = "Text Font"--]] 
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
--[[Translation missing --]]
--[[ L["Texture and atlas resolution, including missing-file fallback"] = "Texture and atlas resolution, including missing-file fallback"--]] 
--[[Translation missing --]]
--[[ L["Texture Layers"] = "Texture Layers"--]] 
--[[Translation missing --]]
--[[ L["Texture, colour, overshield glow."] = "Texture, colour, overshield glow."--]] 
--[[Translation missing --]]
--[[ L["Texture, colour."] = "Texture, colour."--]] 
--[[Translation missing --]]
--[[ L["That binding already exists."] = "That binding already exists."--]] 
--[[Translation missing --]]
--[[ L["That doesn't look like a DandersFrames string."] = "That doesn't look like a DandersFrames string."--]] 
--[[Translation missing --]]
--[[ L["That doesn't look like a filter string."] = "That doesn't look like a filter string."--]] 
--[[Translation missing --]]
--[[ L["That filter can't be exported."] = "That filter can't be exported."--]] 
--[[Translation missing --]]
--[[ L["That filter string is corrupt or incomplete."] = "That filter string is corrupt or incomplete."--]] 
--[[Translation missing --]]
--[[ L["That filter string is too large."] = "That filter string is too large."--]] 
--[[Translation missing --]]
--[[ L["That's a click casting string. Import it from the Click Casting page instead."] = "That's a click casting string. Import it from the Click Casting page instead."--]] 
--[[Translation missing --]]
--[[ L["That's a profile string. Import it from the Profiles page instead."] = "That's a profile string. Import it from the Profiles page instead."--]] 
--[[Translation missing --]]
--[[ L["That's a setup wizard string, not a filter."] = "That's a setup wizard string, not a filter."--]] 
--[[Translation missing --]]
--[[ L["The Aura Designer bar."] = "The Aura Designer bar."--]] 
--[[Translation missing --]]
--[[ L["The Aura Designer template."] = "The Aura Designer template."--]] 
--[[Translation missing --]]
--[[ L["The bar runs the whole side while it matches the health bar"] = "The bar runs the whole side while it matches the health bar"--]] 
--[[Translation missing --]]
--[[ L["The binding will be saved, but it will not trigger in-game."] = "The binding will be saved, but it will not trigger in-game."--]] 
--[[Translation missing --]]
--[[ L["The Buff Bar picks its own filters, on its own page."] = "The Buff Bar picks its own filters, on its own page."--]] 
--[[Translation missing --]]
--[[ L["The buff bar shows auras. The Aura Designer makes the frame react to them — recolour the health bar, ring the frame, flash a corner icon, play a sound. Per spell, or per filter."] = "The buff bar shows auras. The Aura Designer makes the frame react to them — recolour the health bar, ring the frame, flash a corner icon, play a sound. Per spell, or per filter."--]] 
--[[Translation missing --]]
--[[ L["The buff they actually used — one of them, if several are up at once."] = "The buff they actually used — one of them, if several are up at once."--]] 
--[[Translation missing --]]
--[[ L["The corner it starts from, growth direction, offsets."] = "The corner it starts from, growth direction, offsets."--]] 
--[[Translation missing --]]
--[[ L["The Default profile can't be renamed."] = "The Default profile can't be renamed."--]] 
--[[Translation missing --]]
--[[ L["The Defensive Icon picks its own filters, on its own page."] = "The Defensive Icon picks its own filters, on its own page."--]] 
--[[Translation missing --]]
--[[ L["The expiry border and tint always step between colors."] = "The expiry border and tint always step between colors."--]] 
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
--[[ L["The frame position is overridden in this layout."] = "The frame position is overridden in this layout."--]] 
--[[Translation missing --]]
--[[ L["The game applies this limit to each category separately. Your filters use %d categories, so up to %d debuffs can show at once."] = "The game applies this limit to each category separately. Your filters use %d categories, so up to %d debuffs can show at once."--]] 
--[[Translation missing --]]
--[[ L["The innermost ring is at the top."] = "The innermost ring is at the top."--]] 
--[[Translation missing --]]
--[[ L["The list starts with only the textures made for this layer. Tick to choose from every bar texture you have, including other addons'."] = "The list starts with only the textures made for this layer. Tick to choose from every bar texture you have, including other addons'."--]] 
--[[Translation missing --]]
--[[ L["The lower piece, under the frame. Off on Boss frames, where each boss's cast bar sits under it."] = "The lower piece, under the frame. Off on Boss frames, where each boss's cast bar sits under it."--]] 
--[[Translation missing --]]
--[[ L[ [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=] ] = [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=] ] = [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=]--]] 
--[[Translation missing --]]
--[[ L["The one-line greeting printed to chat when you log in. Takes effect at your next login."] = "The one-line greeting printed to chat when you log in. Takes effect at your next login."--]] 
--[[Translation missing --]]
--[[ L["The Party and Raid Aura Designer and Text Designer setups"] = "The Party and Raid Aura Designer and Text Designer setups"--]] 
--[[Translation missing --]]
--[[ L["The preview frames are still showing."] = "The preview frames are still showing."--]] 
--[[Translation missing --]]
--[[ L["The profiler hook is on"] = "The profiler hook is on"--]] 
--[[Translation missing --]]
--[[ L["The rings, and which side each bar sits on."] = "The rings, and which side each bar sits on."--]] 
--[[Translation missing --]]
--[[ L["The same frame changes, driven by a whole filter"] = "The same frame changes, driven by a whole filter"--]] 
--[[Translation missing --]]
--[[ L["The same picture on everyone worth infusing."] = "The same picture on everyone worth infusing."--]] 
--[[Translation missing --]]
--[[ L["The setting is shared. Editing it on either frame changes both."] = "The setting is shared. Editing it on either frame changes both."--]] 
--[[Translation missing --]]
--[[ L["The shape each line of frames takes. Rows run left to right, Columns run top to bottom."] = "The shape each line of frames takes. Rows run left to right, Columns run top to bottom."--]] 
--[[Translation missing --]]
--[[ L[ [=[The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.

The 'Groups Before Wrap' setting below counts the GROUPS, not the players.]=] ] = [=[The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.

The 'Groups Before Wrap' setting below counts the GROUPS, not the players.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.

The 'Groups Before Wrap' setting below counts the GROUPS, not the players.]=] ] = [=[The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.

The 'Groups Before Wrap' setting below counts the GROUPS, not the players.]=]--]] 
--[[Translation missing --]]
--[[ L["The spell's own artwork"] = "The spell's own artwork"--]] 
--[[Translation missing --]]
--[[ L["The Targeted List is a party-only feature, so it does nothing in raid mode."] = "The Targeted List is a party-only feature, so it does nothing in raid mode."--]] 
--[[Translation missing --]]
--[[ L["The Text Designer template, fonts and colours."] = "The Text Designer template, fonts and colours."--]] 
--[[Translation missing --]]
--[[ L["The Unit Frames and Unit Frames (Small) text templates are rebuilt, so edits to them are lost"] = "The Unit Frames and Unit Frames (Small) text templates are rebuilt, so edits to them are lost"--]] 
--[[Translation missing --]]
--[[ L["Their cooldown"] = "Their cooldown"--]] 
--[[Translation missing --]]
--[[ L["Theme Color:"] = "Theme Color:"--]] 
--[[Translation missing --]]
--[[ L["These categories are Blizzard's and cannot be edited."] = "These categories are Blizzard's and cannot be edited."--]] 
--[[Translation missing --]]
--[[ L["These defaults apply to all text elements that haven't been individually customized."] = "These defaults apply to all text elements that haven't been individually customized."--]] 
--[[Translation missing --]]
--[[ L["These effects open with a one-off burst before settling into their loop. Turn this on to skip the burst and go straight to the loop."] = "These effects open with a one-off burst before settling into their loop. Turn this on to skip the burst and go straight to the loop."--]] 
--[[Translation missing --]]
--[[ L["These frames are anchored to another frame, so dragging opens DandersMover instead."] = "These frames are anchored to another frame, so dragging opens DandersMover instead."--]] 
--[[Translation missing --]]
--[[ L["These go back to their defaults:"] = "These go back to their defaults:"--]] 
--[[Translation missing --]]
--[[ L["These indicators trigger no matter who casts the buff."] = "These indicators trigger no matter who casts the buff."--]] 
--[[Translation missing --]]
--[[ L["These settings apply when using 'Shadow' outline style. Use larger offsets for more dramatic shadows."] = "These settings apply when using 'Shadow' outline style. Use larger offsets for more dramatic shadows."--]] 
--[[Translation missing --]]
--[[ L["These usually differ between the two frames. You can still link them."] = "These usually differ between the two frames. You can still link them."--]] 
--[[Translation missing --]]
--[[ L["They show alongside DandersFrames. Hiding them takes a UI reload."] = "They show alongside DandersFrames. Hiding them takes a UI reload."--]] 
--[[Translation missing --]]
--[[ L["Thick"] = "Thick"--]] 
--[[Translation missing --]]
--[[ L["Thick Outline"] = "Thick Outline"--]] 
L["Thickness"] = "Dicke"
--[[Translation missing --]]
--[[ L["Thickness, colour, glow."] = "Thickness, colour, glow."--]] 
--[[Translation missing --]]
--[[ L["Thin"] = "Thin"--]] 
--[[Translation missing --]]
--[[ L["This allows normal clicking on unit frames to select targets while traveling."] = "This allows normal clicking on unit frames to select targets while traveling."--]] 
--[[Translation missing --]]
--[[ L["This aura has no refresh window, so a pandemic highlight would never appear. Use Expiration to warn when it is about to run out."] = "This aura has no refresh window, so a pandemic highlight would never appear. Use Expiration to warn when it is about to run out."--]] 
--[[Translation missing --]]
--[[ L["This aura's border always shows. Priority still applies to its other effects."] = "This aura's border always shows. Priority still applies to its other effects."--]] 
--[[Translation missing --]]
--[[ L["This Battle.net friend could not be matched after an update. Remove this rule and add them again."] = "This Battle.net friend could not be matched after an update. Remove this rule and add them again."--]] 
--[[Translation missing --]]
--[[ L["This built-in filter has been changed from its defaults."] = "This built-in filter has been changed from its defaults."--]] 
--[[Translation missing --]]
--[[ L["This cannot be undone."] = "This cannot be undone."--]] 
--[[Translation missing --]]
--[[ L["This category can fill the log very quickly, burying the entries you are looking for."] = "This category can fill the log very quickly, burying the entries you are looking for."--]] 
--[[Translation missing --]]
--[[ L["This character uses the profile: %s"] = "This character uses the profile: %s"--]] 
--[[Translation missing --]]
--[[ L["This click-casting string was made on retail. Spells and ranks differ on WoW Forever, so it can't be imported here."] = "This click-casting string was made on retail. Spells and ranks differ on WoW Forever, so it can't be imported here."--]] 
--[[Translation missing --]]
--[[ L["This click-casting string was made on WoW Forever. Spells differ on retail, so it can't be imported here."] = "This click-casting string was made on WoW Forever. Spells differ on retail, so it can't be imported here."--]] 
--[[Translation missing --]]
--[[ L["This effect changes the whole frame."] = "This effect changes the whole frame."--]] 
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
--[[ L["This filter is empty."] = "This filter is empty."--]] 
--[[Translation missing --]]
--[[ L["This filter was exported by a newer version of DandersFrames."] = "This filter was exported by a newer version of DandersFrames."--]] 
--[[Translation missing --]]
--[[ L["This game build does not support refresh-window highlights."] = "This game build does not support refresh-window highlights."--]] 
--[[Translation missing --]]
--[[ L["This icon only. It can show less than the Triggers tab watches, never more."] = "This icon only. It can show less than the Triggers tab watches, never more."--]] 
--[[Translation missing --]]
--[[ L["This includes druid flight form, but not ground mounts."] = "This includes druid flight form, but not ground mounts."--]] 
--[[Translation missing --]]
--[[ L["This is a curated list selected by Blizzard. Additional spells cannot be added as these are the only spells Blizzard has allowed. If more are permitted in the future, they will be added to this list."] = "This is a curated list selected by Blizzard. Additional spells cannot be added as these are the only spells Blizzard has allowed. If more are permitted in the future, they will be added to this list."--]] 
--[[Translation missing --]]
--[[ L["This is a World of Warcraft client limitation, not an addon bug."] = "This is a World of Warcraft client limitation, not an addon bug."--]] 
--[[Translation missing --]]
--[[ L["This layout changes the order. Use the reset button to go back to your global order."] = "This layout changes the order. Use the reset button to go back to your global order."--]] 
--[[Translation missing --]]
--[[ L["This layout moves the frames."] = "This layout moves the frames."--]] 
--[[Translation missing --]]
--[[ L["This layout: %s"] = "This layout: %s"--]] 
--[[Translation missing --]]
--[[ L["This list can't be built during combat."] = "This list can't be built during combat."--]] 
--[[Translation missing --]]
--[[ L["This only changes who controls names on DandersFrames frames - you can change it later in Nicknames settings."] = "This only changes who controls names on DandersFrames frames - you can change it later in Nicknames settings."--]] 
L["this option"] = "diese Option"
--[[Translation missing --]]
--[[ L["This overlay is rendered by Blizzard and has limited customisation. It is separate from the DandersFrames overlay above."] = "This overlay is rendered by Blizzard and has limited customisation. It is separate from the DandersFrames overlay above."--]] 
--[[Translation missing --]]
--[[ L["This page designs %s — lists of the buffs you want to see. Change what is in our built-in ones, or build your own. Then pick the ones you want on the %s, the %s, or in %s. %s are Blizzard's — they can't be edited, and you pick those on the %s page."] = "This page designs %s — lists of the buffs you want to see. Change what is in our built-in ones, or build your own. Then pick the ones you want on the %s, the %s, or in %s. %s are Blizzard's — they can't be edited, and you pick those on the %s page."--]] 
--[[Translation missing --]]
--[[ L["This page has an overridden setting."] = "This page has an overridden setting."--]] 
--[[Translation missing --]]
--[[ L["This page has settings the layout changes."] = "This page has settings the layout changes."--]] 
--[[Translation missing --]]
--[[ L["This part has nothing to place, so only its size and style can be linked."] = "This part has nothing to place, so only its size and style can be linked."--]] 
--[[Translation missing --]]
--[[ L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=]--]] 
--[[Translation missing --]]
--[[ L["This setting differs from the global profile value. Click the reset button to revert."] = "This setting differs from the global profile value. Click the reset button to revert."--]] 
--[[Translation missing --]]
--[[ L["This setting is being overridden by the active auto layout profile. To change it, edit the profile in the Auto Layouts tab."] = "This setting is being overridden by the active auto layout profile. To change it, edit the profile in the Auto Layouts tab."--]] 
--[[Translation missing --]]
--[[ L["This spell has %d spell IDs. Click to choose which ones to track."] = "This spell has %d spell IDs. Click to choose which ones to track."--]] 
--[[Translation missing --]]
--[[ L["This step automatically shows a review of all the user's answers. It's always the last step."] = "This step automatically shows a review of all the user's answers. It's always the last step."--]] 
L["This warning will not appear again after confirming."] = "Diese Warnung wird nach dem Bestätigen nicht wieder angezeigt."
--[[Translation missing --]]
--[[ L["This will capture %s everywhere — even away from the frames — and replace its current action:"] = "This will capture %s everywhere — even away from the frames — and replace its current action:"--]] 
--[[Translation missing --]]
--[[ L["This will clear all of your custom blacklist toggles."] = "This will clear all of your custom blacklist toggles."--]] 
--[[Translation missing --]]
--[[ L["Thorns (Druid)"] = "Thorns (Druid)"--]] 
--[[Translation missing --]]
--[[ L["Thorns on Tanks Only"] = "Thorns on Tanks Only"--]] 
--[[Translation missing --]]
--[[ L["Threat"] = "Threat"--]] 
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
--[[Translation missing --]]
--[[ L["Threshold Unit"] = "Threshold Unit"--]] 
--[[Translation missing --]]
--[[ L["Tier Set Auras"] = "Tier Set Auras"--]] 
--[[Translation missing --]]
--[[ L["Tile"] = "Tile"--]] 
--[[Translation missing --]]
--[[ L["Tile Size"] = "Tile Size"--]] 
L["Time Remaining"] = "Verbleibende Zeit"
--[[Translation missing --]]
--[[ L["Timer"] = "Timer"--]] 
--[[Translation missing --]]
--[[ L["Timer Color"] = "Timer Color"--]] 
--[[Translation missing --]]
--[[ L["Timer Offset X"] = "Timer Offset X"--]] 
--[[Translation missing --]]
--[[ L["Timer Offset Y"] = "Timer Offset Y"--]] 
--[[Translation missing --]]
--[[ L["Timer Text"] = "Timer Text"--]] 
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
--[[ L["Tip"] = "Tip"--]] 
--[[Translation missing --]]
--[[ L["Tip: Check 'Create New Profile' to import without affecting your current settings."] = "Tip: Check 'Create New Profile' to import without affecting your current settings."--]] 
--[[Translation missing --]]
--[[ L["Tip: for the crispest result at this resolution, set your UI Scale to %.4f — type /console UIScale %.4f to apply it (it may be below the in-game slider's minimum)."] = "Tip: for the crispest result at this resolution, set your UI Scale to %.4f — type /console UIScale %.4f to apply it (it may be below the in-game slider's minimum)."--]] 
--[[Translation missing --]]
--[[ L["To blacklist specific auras, see the Aura Blacklist tab."] = "To blacklist specific auras, see the Aura Blacklist tab."--]] 
--[[Translation missing --]]
--[[ L["To change this, edit the layout in Auto Layouts."] = "To change this, edit the layout in Auto Layouts."--]] 
--[[Translation missing --]]
--[[ L[ [=[to customise
this profile's settings]=] ] = [=[to customise
this profile's settings]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[to customise
this profile's settings]=] ] = [=[to customise
this profile's settings]=]--]] 
--[[Translation missing --]]
--[[ L["To fix the ElvUI compatibility issue:"] = "To fix the ElvUI compatibility issue:"--]] 
--[[Translation missing --]]
--[[ L["To keep a copy, export it first: %s > %s."] = "To keep a copy, export it first: %s > %s."--]] 
--[[Translation missing --]]
--[[ L["To reposition: Unlock frames (/df unlock) and drag the mover."] = "To reposition: Unlock frames (/df unlock) and drag the mover."--]] 
--[[Translation missing --]]
--[[ L["Toggle Solo Mode"] = "Toggle Solo Mode"--]] 
--[[Translation missing --]]
--[[ L["Toggle Test Mode"] = "Toggle Test Mode"--]] 
--[[Translation missing --]]
--[[ L["toggle the test mode panel"] = "toggle the test mode panel"--]] 
--[[Translation missing --]]
--[[ L["toggle the unit frames test mode panel"] = "toggle the unit frames test mode panel"--]] 
--[[Translation missing --]]
--[[ L["Too many combinations (%d). Simplify the conditions."] = "Too many combinations (%d). Simplify the conditions."--]] 
--[[Translation missing --]]
--[[ L["Too many to show here."] = "Too many to show here."--]] 
L["Tooltips"] = "Tooltips"
L["Top"] = "Oben"
--[[Translation missing --]]
--[[ L["Top Center"] = "Top Center"--]] 
--[[Translation missing --]]
--[[ L["Top Edge"] = "Top Edge"--]] 
L["Top Left"] = "Oben links"
L["Top Right"] = "Oben rechts"
--[[Translation missing --]]
--[[ L["Top to Bottom"] = "Top to Bottom"--]] 
--[[Translation missing --]]
--[[ L["TOT"] = "TOT"--]] 
--[[Translation missing --]]
--[[ L["ToT"] = "ToT"--]] 
L["Total:"] = "Gesamt:"
--[[Translation missing --]]
--[[ L["Tracing is in the debug console - enable the COLORPICKER category."] = "Tracing is in the debug console - enable the COLORPICKER category."--]] 
--[[Translation missing --]]
--[[ L["Track Highest Duration"] = "Track Highest Duration"--]] 
--[[Translation missing --]]
--[[ L["Track Lowest Duration"] = "Track Lowest Duration"--]] 
--[[Translation missing --]]
--[[ L["Tracked IDs"] = "Tracked IDs"--]] 
--[[Translation missing --]]
--[[ L["Tracking %d auras."] = "Tracking %d auras."--]] 
--[[Translation missing --]]
--[[ L["Tracking every buff."] = "Tracking every buff."--]] 
L["Trigger"] = "Auslöser"
--[[Translation missing --]]
--[[ L["Trigger Mode"] = "Trigger Mode"--]] 
--[[Translation missing --]]
--[[ L["TRIGGERED BY"] = "TRIGGERED BY"--]] 
--[[Translation missing --]]
--[[ L["Triggers"] = "Triggers"--]] 
--[[Translation missing --]]
--[[ L["Trims the matched size on every side. Use it to clear an Aura Designer border indicator, which the frame's own border inset does not know about. Negative values push the bar back out past the health bar's edge."] = "Trims the matched size on every side. Use it to clear an Aura Designer border indicator, which the frame's own border inset does not know about. Negative values push the bar back out past the health bar's edge."--]] 
--[[Translation missing --]]
--[[ L["Trinkets"] = "Trinkets"--]] 
--[[Translation missing --]]
--[[ L["Trinkets & Items"] = "Trinkets & Items"--]] 
--[[Translation missing --]]
--[[ L["Truncate Mode"] = "Truncate Mode"--]] 
--[[Translation missing --]]
--[[ L["Truncation"] = "Truncation"--]] 
--[[Translation missing --]]
--[[ L["Tube"] = "Tube"--]] 
--[[Translation missing --]]
--[[ L["Turn it on only while reproducing the bug it relates to."] = "Turn it on only while reproducing the bug it relates to."--]] 
--[[Translation missing --]]
--[[ L["Turn modules on or off on the %s."] = "Turn modules on or off on the %s."--]] 
--[[Translation missing --]]
--[[ L["Turn Off"] = "Turn Off"--]] 
--[[Translation missing --]]
--[[ L["Turn off %s to change this"] = "Turn off %s to change this"--]] 
--[[Translation missing --]]
--[[ L["Turn off to keep this frame fully visible when the unit is out of range."] = "Turn off to keep this frame fully visible when the unit is out of range."--]] 
--[[Translation missing --]]
--[[ L["Turn off what you don't use. A module that is off is not set up, and its icon leaves the rail."] = "Turn off what you don't use. A module that is off is not set up, and its icon leaves the rail."--]] 
--[[Translation missing --]]
--[[ L["Turn on %s to change this"] = "Turn on %s to change this"--]] 
--[[Translation missing --]]
--[[ L["Turn on Others Only for an effect to ignore your own casts."] = "Turn on Others Only for an effect to ignore your own casts."--]] 
--[[Translation missing --]]
--[[ L["Turn on Show Border to use this"] = "Turn on Show Border to use this"--]] 
--[[Translation missing --]]
--[[ L["Turning a module on or off takes effect after a reload. Its settings are kept either way."] = "Turning a module on or off takes effect after a reload. Its settings are kept either way."--]] 
--[[Translation missing --]]
--[[ L["Turning it on or off stays separate on each frame."] = "Turning it on or off stays separate on each frame."--]] 
--[[Translation missing --]]
--[[ L[ [=[Turning Unit Frames on or off requires a UI reload to take effect.

Reload now?]=] ] = [=[Turning Unit Frames on or off requires a UI reload to take effect.

Reload now?]=]--]] 
--[[Translation missing --]]
--[[ L["Turns every category on except the noisy ones, which log many lines per frame during layout and sorting."] = "Turns every category on except the noisy ones, which log many lines per frame during layout and sorting."--]] 
--[[Translation missing --]]
--[[ L["Two click-casting addons on the same frames fight over every click."] = "Two click-casting addons on the same frames fight over every click."--]] 
L["Type"] = "Typ"
--[[Translation missing --]]
--[[ L["Type /dfarena again to disable"] = "Type /dfarena again to disable"--]] 
L["Type:"] = "Typ:"
L["UI Scale:"] = "UI Skalierung:"
--[[Translation missing --]]
--[[ L["Unbind"] = "Unbind"--]] 
--[[Translation missing --]]
--[[ L["Uncategorised Buffs"] = "Uncategorised Buffs"--]] 
--[[Translation missing --]]
--[[ L["Unchecked categories are not logged at all. Disable noisy categories before reproducing a bug to keep the buffer focused."] = "Unchecked categories are not logged at all. Disable noisy categories before reproducing a bug to keep the buffer focused."--]] 
--[[Translation missing --]]
--[[ L["under %d%%"] = "under %d%%"--]] 
--[[Translation missing --]]
--[[ L["Under %dm"] = "Under %dm"--]] 
--[[Translation missing --]]
--[[ L["Under %ds"] = "Under %ds"--]] 
--[[Translation missing --]]
--[[ L["under %ds"] = "under %ds"--]] 
--[[Translation missing --]]
--[[ L["Undid: %s"] = "Undid: %s"--]] 
--[[Translation missing --]]
--[[ L["Undo"] = "Undo"--]] 
--[[Translation missing --]]
--[[ L["Uninterruptible Color"] = "Uninterruptible Color"--]] 
--[[Translation missing --]]
--[[ L["Unit Colors"] = "Unit Colors"--]] 
--[[Translation missing --]]
--[[ L["Unit Frame"] = "Unit Frame"--]] 
--[[Translation missing --]]
--[[ L["Unit Frame Sorting"] = "Unit Frame Sorting"--]] 
--[[Translation missing --]]
--[[ L["Unit Frames"] = "Unit Frames"--]] 
--[[Translation missing --]]
--[[ L["Unit Frames handles the Blizzard player frame."] = "Unit Frames handles the Blizzard player frame."--]] 
--[[Translation missing --]]
--[[ L["Unit Frames is not loaded."] = "Unit Frames is not loaded."--]] 
--[[Translation missing --]]
--[[ L["Unit Icons"] = "Unit Icons"--]] 
--[[Translation missing --]]
--[[ L["Unit Selection"] = "Unit Selection"--]] 
--[[Translation missing --]]
--[[ L["Unit State"] = "Unit State"--]] 
--[[Translation missing --]]
--[[ L["Units"] = "Units"--]] 
--[[Translation missing --]]
--[[ L["Units + %"] = "Units + %"--]] 
--[[Translation missing --]]
--[[ L["Units at or above this health percent are faded."] = "Units at or above this health percent are faded."--]] 
--[[Translation missing --]]
--[[ L["Units Per Column"] = "Units Per Column"--]] 
--[[Translation missing --]]
--[[ L["Units Per Row"] = "Units Per Row"--]] 
L["Unknown"] = "Unbekannt"
L["Unknown error"] = "Unbekannter Fehler"
--[[Translation missing --]]
--[[ L["unknown error"] = "unknown error"--]] 
--[[Translation missing --]]
--[[ L["unknown ID"] = "unknown ID"--]] 
--[[Translation missing --]]
--[[ L["Unknown Item"] = "Unknown Item"--]] 
--[[Translation missing --]]
--[[ L["Unknown Spell"] = "Unknown Spell"--]] 
--[[Translation missing --]]
--[[ L["Unlink"] = "Unlink"--]] 
--[[Translation missing --]]
--[[ L[ [=[Unlink %s and %s?

Both keep their settings as they are now. They just stop changing together.]=] ] = [=[Unlink %s and %s?

Both keep their settings as they are now. They just stop changing together.]=]--]] 
L["Unlock"] = "Freischalten"
--[[Translation missing --]]
--[[ L["Unlock Frames"] = "Unlock Frames"--]] 
--[[Translation missing --]]
--[[ L["Unlock this layout's frames to drag them. Changes save to this layout."] = "Unlock this layout's frames to drag them. Changes save to this layout."--]] 
--[[Translation missing --]]
--[[ L["Unlock to Move"] = "Unlock to Move"--]] 
--[[Translation missing --]]
--[[ L["Unnamed"] = "Unnamed"--]] 
--[[Translation missing --]]
--[[ L["Unsupported Game Version"] = "Unsupported Game Version"--]] 
--[[Translation missing --]]
--[[ L["Untick a class to stop watching its cooldowns."] = "Untick a class to stop watching its cooldowns."--]] 
--[[Translation missing --]]
--[[ L["Untick Always to choose conditions. Any ticked condition shows the frame."] = "Untick Always to choose conditions. Any ticked condition shows the frame."--]] 
L["Up"] = "Hoch"
--[[Translation missing --]]
--[[ L["Update available"] = "Update available"--]] 
--[[Translation missing --]]
--[[ L["Updated %d macro(s)."] = "Updated %d macro(s)."--]] 
--[[Translation missing --]]
--[[ L["Updates"] = "Updates"--]] 
--[[Translation missing --]]
--[[ L["Updates instantly, including in combat and Mythic+. Each tracked buff that is missing shows its own icon."] = "Updates instantly, including in combat and Mythic+. Each tracked buff that is missing shows its own icon."--]] 
--[[Translation missing --]]
--[[ L["Usage: /df clearoverride <key|prefix|all>  (see /df debug overrides for keys)"] = "Usage: /df clearoverride <key|prefix|all>  (see /df debug overrides for keys)"--]] 
--[[Translation missing --]]
--[[ L["Usage: /df clearoverride <key|prefix|all>  (see /df overrides for keys)"] = "Usage: /df clearoverride <key|prefix|all>  (see /df overrides for keys)"--]] 
--[[Translation missing --]]
--[[ L["Use "] = "Use "--]] 
L["Use"] = "Nutze"
L["USE"] = "NUTZE"
L["Use %s"] = "Nutze %s"
--[[Translation missing --]]
--[[ L["Use %s nicknames"] = "Use %s nicknames"--]] 
--[[Translation missing --]]
--[[ L["Use /df debug overrides for the full list — active layout, or Edit one to inspect it."] = "Use /df debug overrides for the full list — active layout, or Edit one to inspect it."--]] 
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
--[[ L["Use Existing"] = "Use Existing"--]] 
--[[Translation missing --]]
--[[ L["Use FrameSort Addon"] = "Use FrameSort Addon"--]] 
--[[Translation missing --]]
--[[ L["Use Group-Based Layout"] = "Use Group-Based Layout"--]] 
--[[Translation missing --]]
--[[ L["Use In-Combat Fade In Instances"] = "Use In-Combat Fade In Instances"--]] 
--[[Translation missing --]]
--[[ L["Use recommended defaults"] = "Use recommended defaults"--]] 
--[[Translation missing --]]
--[[ L["Use Role Color"] = "Use Role Color"--]] 
--[[Translation missing --]]
--[[ L["Use Seconds Instead of Percent"] = "Use Seconds Instead of Percent"--]] 
--[[Translation missing --]]
--[[ L["Use the + button above to add your first element."] = "Use the + button above to add your first element."--]] 
--[[Translation missing --]]
--[[ L["Use the reset button to go back to your global value."] = "Use the reset button to go back to your global value."--]] 
--[[Translation missing --]]
--[[ L["Used by: %s"] = "Used by: %s"--]] 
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
--[[ L["Utility"] = "Utility"--]] 
--[[Translation missing --]]
--[[ L["v%s loaded. %s/df%s for settings, %s/df help%s for commands."] = "v%s loaded. %s/df%s for settings, %s/df help%s for commands."--]] 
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
--[[Translation missing --]]
--[[ L["Waiting for this player to accept the resurrection."] = "Waiting for this player to accept the resurrection."--]] 
L["Warlock"] = "Hexenmeister"
--[[Translation missing --]]
--[[ L["Warn About Untrackable Duplicates"] = "Warn About Untrackable Duplicates"--]] 
--[[Translation missing --]]
--[[ L["Warning"] = "Warning"--]] 
--[[Translation missing --]]
--[[ L["Warning Ping"] = "Warning Ping"--]] 
--[[Translation missing --]]
--[[ L["Warning Sign"] = "Warning Sign"--]] 
--[[Translation missing --]]
--[[ L["WARNING: This will permanently overwrite settings in your '"] = "WARNING: This will permanently overwrite settings in your '"--]] 
--[[Translation missing --]]
--[[ L["Warnings + Errors"] = "Warnings + Errors"--]] 
L["Warrior"] = "Krieger"
--[[Translation missing --]]
--[[ L["Watches whichever raid buff your own class provides, and follows you when you change character. Turn it off to pick the buffs to watch by hand below."] = "Watches whichever raid buff your own class provides, and follows you when you change character. Turn it off to pick the buffs to watch by hand below."--]] 
L["Weight"] = "Gewicht"
--[[Translation missing --]]
--[[ L[ [=[What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.

Default: all groups stay centred together, so they shift sideways as the raid fills up.

Fixed: the first groups stay put, and extra groups appear to one side of them.]=] ] = [=[What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.

Default: all groups stay centred together, so they shift sideways as the raid fills up.

Fixed: the first groups stay put, and extra groups appear to one side of them.]=]--]] 
--[[Translation missing --]]
--[[ L[ [=[What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.

Default: all groups stay centred together, so they shift sideways as the raid fills up.

Fixed: the first groups stay put, and extra groups appear to one side of them.]=] ] = [=[What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.

Default: all groups stay centred together, so they shift sideways as the raid fills up.

Fixed: the first groups stay put, and extra groups appear to one side of them.]=]--]] 
--[[Translation missing --]]
--[[ L["What should '%s' do with this setting?"] = "What should '%s' do with this setting?"--]] 
--[[Translation missing --]]
--[[ L["What the tooltip attaches to. Aura tooltips are drawn by the game and can only attach to the icon or follow the cursor."] = "What the tooltip attaches to. Aura tooltips are drawn by the game and can only attach to the icon or follow the cursor."--]] 
--[[Translation missing --]]
--[[ L["What the tooltip attaches to. Game Default hands it back to Blizzard's own placement; Cursor follows the mouse; Unit Frame pins it to the frame you are hovering."] = "What the tooltip attaches to. Game Default hands it back to Blizzard's own placement; Cursor follows the mouse; Unit Frame pins it to the frame you are hovering."--]] 
--[[Translation missing --]]
--[[ L["What to Export"] = "What to Export"--]] 
--[[Translation missing --]]
--[[ L["What to Import"] = "What to Import"--]] 
--[[Translation missing --]]
--[[ L["What's new in %s"] = "What's new in %s"--]] 
L["When \"%s\" selected:"] = "Wenn \"%s\" ausgewählt ist:"
--[[Translation missing --]]
--[[ L["When a group shows all of a category, groups further down the list leave it out. A group that narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras) does not, so its debuffs can also appear in later groups. Turn off to let every matching group show them."] = "When a group shows all of a category, groups further down the list leave it out. A group that narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras) does not, so its debuffs can also appear in later groups. Turn off to let every matching group show them."--]] 
L["When auto-detect is OFF, select which raid buffs to monitor manually."] = "Wenn die automatische Erkennung deaktiviert ist, wähle die Schlachtzug-Buffs aus, die überwacht werden sollen."
--[[Translation missing --]]
--[[ L["When disabled: Click spell to open Binding Editor."] = "When disabled: Click spell to open Binding Editor."--]] 
--[[Translation missing --]]
--[[ L["When enabled, a new profile will be automatically"] = "When enabled, a new profile will be automatically"--]] 
--[[Translation missing --]]
--[[ L["When enabled, a spark at the end of the health bar shows when incoming heals would overheal."] = "When enabled, a spark at the end of the health bar shows when incoming heals would overheal."--]] 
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
--[[ L["When it shows."] = "When it shows."--]] 
--[[Translation missing --]]
--[[ L["When My Buffs in the Aura Designer tracks a buff, your casts and other players' casts are limited separately, so up to %d buffs can show at once."] = "When My Buffs in the Aura Designer tracks a buff, your casts and other players' casts are limited separately, so up to %d buffs can show at once."--]] 
--[[Translation missing --]]
--[[ L["when switching to this spec"] = "when switching to this spec"--]] 
--[[Translation missing --]]
--[[ L["When the frame shows (combat, group, target)."] = "When the frame shows (combat, group, target)."--]] 
--[[Translation missing --]]
--[[ L["When this tooltip appears while you are in combat, independently of the out-of-combat setting. Set this to Never and no key will reveal it mid-fight. Press or release a Hold key while already hovering and the tooltip follows immediately."] = "When this tooltip appears while you are in combat, independently of the out-of-combat setting. Set this to Never and no key will reveal it mid-fight. Press or release a Hold key while already hovering and the tooltip follows immediately."--]] 
--[[Translation missing --]]
--[[ L["When this tooltip appears while you are out of combat. Always shows it on hover; a Hold option requires that key; Never suppresses it."] = "When this tooltip appears while you are out of combat. Always shows it on hover; a Hold option requires that key; Never suppresses it."--]] 
--[[Translation missing --]]
--[[ L["When using any spell binding on a dead target,"] = "When using any spell binding on a dead target,"--]] 
--[[Translation missing --]]
--[[ L["When you enter matching content, the layout's overrides are applied on top of your global settings. If no layout matches, global settings are used as-is."] = "When you enter matching content, the layout's overrides are applied on top of your global settings. If no layout matches, global settings are used as-is."--]] 
--[[Translation missing --]]
--[[ L["Where incoming heals sit on the bar."] = "Where incoming heals sit on the bar."--]] 
--[[Translation missing --]]
--[[ L["Where it sits, offsets."] = "Where it sits, offsets."--]] 
--[[Translation missing --]]
--[[ L["Where its text and markers sit, left and right offsets."] = "Where its text and markers sit, left and right offsets."--]] 
--[[Translation missing --]]
--[[ L["Where the bar sits on the frame. Along a side (Placement), only the Anchor's part along that side counts, and only for a bar shorter than the side: left, centre or right on a top or bottom side; top, middle or bottom on a left or right side."] = "Where the bar sits on the frame. Along a side (Placement), only the Anchor's part along that side counts, and only for a bar shorter than the side: left, centre or right on a top or bottom side; top, middle or bottom on a left or right side."--]] 
--[[Translation missing --]]
--[[ L["Where the border colour comes from. Static uses the colour below; Class and Role read it from the unit, so the border tells you who you are looking at without reading the name."] = "Where the border colour comes from. Static uses the colour below; Class and Role read it from the unit, so the border tells you who you are looking at without reading the name."--]] 
--[[Translation missing --]]
--[[ L["Where the coloured wash sits on the frame. Full covers the whole bar; the edge options leave the middle clear so you can still read health and text underneath."] = "Where the coloured wash sits on the frame. Full covers the whole bar; the edge options leave the middle clear so you can still read health and text underneath."--]] 
--[[Translation missing --]]
--[[ L["Where the dispel display sits against the other frame elements. Raise it to draw over absorbs and heal prediction, lower it to sit beneath them. Show On Current Health Only ignores this and always stays below them."] = "Where the dispel display sits against the other frame elements. Raise it to draw over absorbs and heal prediction, lower it to sit beneath them. Show On Current Health Only ignores this and always stays below them."--]] 
--[[Translation missing --]]
--[[ L["Where the shield sits on the bar."] = "Where the shield sits on the bar."--]] 
--[[Translation missing --]]
--[[ L["Where the tooltip opens."] = "Where the tooltip opens."--]] 
--[[Translation missing --]]
--[[ L["Where things sit on the frame: which side, which corner, offsets, and which way icons grow."] = "Where things sit on the frame: which side, which corner, offsets, and which way icons grow."--]] 
--[[Translation missing --]]
--[[ L["Where this applies"] = "Where this applies"--]] 
--[[Translation missing --]]
--[[ L["WHERE?"] = "WHERE?"--]] 
--[[Translation missing --]]
--[[ L["whether click-casting is on, and the settings every click-casting profile shares"] = "whether click-casting is on, and the settings every click-casting profile shares"--]] 
--[[Translation missing --]]
--[[ L["whether Party and Raid are on, settings on the Global page, and designer presets saved under other names"] = "whether Party and Raid are on, settings on the Global page, and designer presets saved under other names"--]] 
--[[Translation missing --]]
--[[ L["whether Unit Frames is on, and text templates under other names"] = "whether Unit Frames is on, and text templates under other names"--]] 
--[[Translation missing --]]
--[[ L["Which audio channel alert sounds play on. Master keeps alerts audible even with Sound Effects or Music muted."] = "Which audio channel alert sounds play on. Master keeps alerts audible even with Sound Effects or Music muted."--]] 
--[[Translation missing --]]
--[[ L["Which aura data source would you like to use?"] = "Which aura data source would you like to use?"--]] 
--[[Translation missing --]]
--[[ L["WHICH AURA?"] = "WHICH AURA?"--]] 
--[[Translation missing --]]
--[[ L["Which buffs show (Player shows yours, Target shows all)."] = "Which buffs show (Player shows yours, Target shows all)."--]] 
--[[Translation missing --]]
--[[ L["Which corner of the frame area the groups start from, and which way they fill. The area is always sized for all eight groups, so the unused space falls on the opposite side."] = "Which corner of the frame area the groups start from, and which way they fill. The area is always sized for all eight groups, so the unused space falls on the opposite side."--]] 
--[[Translation missing --]]
--[[ L["Which debuffs show (Target shows enemy debuffs)."] = "Which debuffs show (Target shows enemy debuffs)."--]] 
--[[Translation missing --]]
--[[ L["Which debuffs the Dispellable row means."] = "Which debuffs the Dispellable row means."--]] 
--[[Translation missing --]]
--[[ L["Which edge it sits on, offsets."] = "Which edge it sits on, offsets."--]] 
--[[Translation missing --]]
--[[ L["Which end of a group its players fill from. A group with fewer than five players leaves its empty space at the opposite end."] = "Which end of a group its players fill from. A group with fewer than five players leaves its empty space at the opposite end."--]] 
--[[Translation missing --]]
--[[ L["Which filters a display uses is per mode, so Party and Raid keep separate choices. A custom filter's spells are shared by every profile on the account."] = "Which filters a display uses is per mode, so Party and Raid keep separate choices. A custom filter's spells are shared by every profile on the account."--]] 
--[[Translation missing --]]
--[[ L["Which filters a display uses is per mode, so Party and Raid keep separate choices. What a filter CONTAINS is not per mode: editing its spells changes both."] = "Which filters a display uses is per mode, so Party and Raid keep separate choices. What a filter CONTAINS is not per mode: editing its spells changes both."--]] 
--[[Translation missing --]]
--[[ L["Which icon?"] = "Which icon?"--]] 
--[[Translation missing --]]
--[[ L["Which incoming heals the bar shows: all sources, only yours, or only from others."] = "Which incoming heals the bar shows: all sources, only yours, or only from others."--]] 
--[[Translation missing --]]
--[[ L["WHICH KIND OF GROUP?"] = "WHICH KIND OF GROUP?"--]] 
--[[Translation missing --]]
--[[ L["Which part of the element the text is pinned to. Offset X and Y then nudge it from there."] = "Which part of the element the text is pinned to. Offset X and Y then nudge it from there."--]] 
--[[Translation missing --]]
--[[ L["Which point of the icon the tooltip hangs from. Under Cursor, it picks which side of the cursor the tooltip opens on."] = "Which point of the icon the tooltip hangs from. Under Cursor, it picks which side of the cursor the tooltip opens on."--]] 
--[[Translation missing --]]
--[[ L["Which point of the thing above the tooltip hangs from. Greyed out under Game Default, because Blizzard is placing it."] = "Which point of the thing above the tooltip hangs from. Greyed out under Game Default, because Blizzard is placing it."--]] 
--[[Translation missing --]]
--[[ L["Which side each text sits on. Mirrored text is flipped when drawn; the Text Designer template itself is not changed."] = "Which side each text sits on. Mirrored text is flipped when drawn; the Text Designer template itself is not changed."--]] 
--[[Translation missing --]]
--[[ L["Which side of the frame it is on, offsets."] = "Which side of the frame it is on, offsets."--]] 
--[[Translation missing --]]
--[[ L["Which side of your party or raid frames the whole pet block sits on. Use the offsets below to nudge it from there."] = "Which side of your party or raid frames the whole pet block sits on. Use the offsets below to nudge it from there."--]] 
--[[Translation missing --]]
--[[ L["While editing, each setting shows its override status:"] = "While editing, each setting shows its override status:"--]] 
--[[Translation missing --]]
--[[ L["While in a raid group you can only edit the active layout. Leave the raid group to edit other layouts."] = "While in a raid group you can only edit the active layout. Leave the raid group to edit other layouts."--]] 
L["White"] = "Weiß"
L["Whitelist buffs take priority for the expiring indicator."] = "Whitelist-Buffs haben Priorität für den Ablauf-Indikator."
L["WHITELISTED"] = "WHITELISTED"
--[[Translation missing --]]
--[[ L["Who Cast It"] = "Who Cast It"--]] 
--[[Translation missing --]]
--[[ L["Who is worth casting Power Infusion on, and how that shows on the frame."] = "Who is worth casting Power Infusion on, and how that shows on the frame."--]] 
--[[Translation missing --]]
--[[ L["Whole Alpha Pulse"] = "Whole Alpha Pulse"--]] 
L["Width"] = "Breite"
L["Width / Length"] = "Breite / Länge"
--[[Translation missing --]]
--[[ L["Width, height, scale and frame fading."] = "Width, height, scale and frame fading."--]] 
--[[Translation missing --]]
--[[ L["Width, height, scale, spacing and border follow your Party or Raid frames — choose which below. Change any of them to override it for these frames; use the reset button beside an overridden setting to revert it. Auras are not affected: they come from the Aura Designer Template below, or from the group you are in when it is left on Inherit."] = "Width, height, scale, spacing and border follow your Party or Raid frames — choose which below. Change any of them to override it for these frames; use the reset button beside an overridden setting to revert it. Auras are not affected: they come from the Aura Designer Template below, or from the group you are in when it is left on Inherit."--]] 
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
L["WoW 12.0.5 removed addon access to Blizzard's party-frame aura data. The Blizzard source is no longer available; DandersFrames has switched to Direct API automatically."] = "WoW 12.0.5 hat den Zugriff von Addons auf die Auren-Daten der Blizzard-Gruppenfenster entfernt. Die Blizzard-Datenquelle ist nicht mehr verfügbar; DandersFrames verwendet automatisch die direkte API."
--[[Translation missing --]]
--[[ L["Wrap"] = "Wrap"--]] 
--[[Translation missing --]]
--[[ L["Wrap Spacing"] = "Wrap Spacing"--]] 
L["X Color"] = "X Farbe"
L["X Mark"] = "X Zeichen"
--[[Translation missing --]]
--[[ L["X Position"] = "X Position"--]] 
L["X Size"] = "X Größe "
--[[Translation missing --]]
--[[ L["Y Position"] = "Y Position"--]] 
L["Yellow"] = "Gelb"
L["Yellow=high, Orange=highest, Red=tanking."] = "Gelb = Hoch, Orange = Am höchsten, Rot = Tanking."
L["Yes"] = "Ja"
L["Yes, set it up"] = "Ja, richte es ein"
--[[Translation missing --]]
--[[ L["You already have a filter with that name. Name the imported filter:"] = "You already have a filter with that name. Name the imported filter:"--]] 
--[[Translation missing --]]
--[[ L["You already have a filter with these spells: \"%s\". Import a separate copy anyway?"] = "You already have a filter with these spells: \"%s\". Import a separate copy anyway?"--]] 
--[[Translation missing --]]
--[[ L["You are not in a guild."] = "You are not in a guild."--]] 
--[[Translation missing --]]
--[[ L["You can enable or disable the spells shown, but not add new ones. Create a custom filter to add your own."] = "You can enable or disable the spells shown, but not add new ones. Create a custom filter to add your own."--]] 
--[[Translation missing --]]
--[[ L["You can re-enable this warning by typing: /df debug cc resetconflict"] = "You can re-enable this warning by typing: /df debug cc resetconflict"--]] 
--[[Translation missing --]]
--[[ L["Your bindings were copied to this new profile. You can customize it in the Profiles tab."] = "Your bindings were copied to this new profile. You can customize it in the Profiles tab."--]] 
--[[Translation missing --]]
--[[ L["Your click-casting bindings came from retail. They have been put aside because spells and ranks differ on WoW Forever, and come back if you use them on retail again."] = "Your click-casting bindings came from retail. They have been put aside because spells and ranks differ on WoW Forever, and come back if you use them on retail again."--]] 
--[[Translation missing --]]
--[[ L["Your click-casting bindings came from WoW Forever. They have been put aside because spells differ on retail, and come back if you use them on WoW Forever again."] = "Your click-casting bindings came from WoW Forever. They have been put aside because spells differ on retail, and come back if you use them on WoW Forever again."--]] 
--[[Translation missing --]]
--[[ L["Your modules"] = "Your modules"--]] 
--[[Translation missing --]]
--[[ L["Your nickname (broadcast)"] = "Your nickname (broadcast)"--]] 
L["YOUR PROFILES"] = "DEINE PROFILE"
--[[Translation missing --]]
--[[ L["Your UI Scale is already pixel-perfect for this resolution."] = "Your UI Scale is already pixel-perfect for this resolution."--]] 
--[[Translation missing --]]
--[[ L["You're using %s. Running both may show two sets of frames, so turn one off."] = "You're using %s. Running both may show two sets of frames, so turn one off."--]] 
L["Z to A"] = " Z bis A"
--[[Translation missing --]]
--[[ L["Zoom Icon"] = "Zoom Icon"--]] 

