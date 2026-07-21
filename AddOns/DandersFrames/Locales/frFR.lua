-- Populate DF_AllLocales["frFR"] so Core.lua's ADDON_LOADED handler
-- can apply this locale's translations as an overlay if the user's
-- languageOverride selects it. No AceLocale interaction here — the
-- overlay step happens once the SavedVariable is actually populated,
-- which is only guaranteed at ADDON_LOADED time (not file-scope).
DF_AllLocales = DF_AllLocales or {}
DF_AllLocales.frFR = {}
local L = DF_AllLocales.frFR
L["    Show Frame Glow"] = "    Afficher la lueur du cadre"
L["    Show ZZZ Icon"] = "    Afficher l'icône ZZZ"
L["— click to edit"] = "— cliquer pour modifier"
L[" indicator"] = " indicateur"
L[" indicators"] = " indicateurs"
L["⚠ Note: Click-through icons will not show tooltips."] = "⚠ Note : Les icônes cliquables à travers n'afficheront plus d'infobulles."
L["\"%s\" will be overwritten."] = "\"%s\" sera écrasé."
L["%d - %d players"] = "%d - %d joueurs"
L["%d binds"] = "%d raccourcis"
L["%d blacklisted"] = "%d sur liste noire"
--[[Translation missing --]]
--[[ L["%d overridden"] = "%d overridden"--]] 
L["%d override"] = "%d surcharge"
L["%d overrides"] = "%d surcharges"
L["%d players"] = "%d joueurs"
--[[Translation missing --]]
--[[ L["%d received"] = "%d received"--]] 
--[[Translation missing --]]
--[[ L["%d rules"] = "%d rules"--]] 
L["%d-%d players"] = "%d-%d joueurs"
--[[Translation missing --]]
--[[ L["%s - Position"] = "%s - Position"--]] 
L["%s (Copy)"] = "%s (Copie)"
L["%s (currently %s)"] = "%s (actuellement %s)"
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = "%s détecté. Quel addon de sort au clic souhaitez vous utiliser ?"
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = [=[%s détecté.

Quel addon de click-casting souhaitez-vous utiliser ?]=]
L["%s settings reset to defaults."] = "Paramètres de %s réinitialisés aux valeurs par défaut."
L["%sGlobal: 80%s %s— Setting matches global, no override stored%s"] = "%sGlobal : 80%s %s : le paramètre correspond à l'ensemble, aucun remplacement n'est stocké%s"
L["%sModified%s %s— Setting differs from global. Click%s %sreset%s %sto revert.%s"] = "%sModified%s %s : le paramètre diffère du paramètre global. Cliquez%s %sreset%s %spour revenir en arrière.%s"
L["(none)"] = "(aucun)"
L["(offline)"] = "(hors ligne)"
L["(skipped)"] = "(ignoré)"
L["[Linked]"] = "[lié]"
L["[Override]"] = "[Surcharge]"
L["[Unassigned]"] = "[Non assigné]"
L["+ Add"] = "+ Ajouter"
L["+ Add aura"] = "+ Ajouter une aura"
L["+ Add Indicator"] = "+ Ajouter un indicateur"
L["+ Add Layout"] = "+ Ajouter une disposition"
L["+ Add Option"] = "+ Ajouter une option"
L["+ Add Step"] = "+ Ajouter une étape"
L["+ Add Trigger"] = "+ Ajouter un déclencheur"
L["+ Create Group"] = "+ Créer un groupe"
L["+ New"] = "+ Nouveau"
L["+ New Wizard"] = "+ Nouvel assistant"
L[ [=[• Having trouble seeing certain buffs or debuffs?
• This wizard helps you pick the right aura settings]=] ] = "• Vous avez du mal à voir certains effets d’amélioration ou d’affaiblissement ? • Cet assistant vous aide à choisir le bon paramétrage des auras"
L[ [=[• Having trouble seeing certain buffs or debuffs?
• This wizard helps you pick the right aura settings]=] ] = [=[• Vous avez du mal à voir certains buffs ou debuffs ?
• Cet assistant vous aide à choisir les bons paramètres d'aura]=]
L[ [=[• Name Text
• Health Text
• Status Text (Dead/Offline)
• Buff Stack & Duration
• Debuff Stack & Duration
• Pet Frame Text
• Targeted Spell Duration
• Defensive Icon Duration
• Status Icon Text (Res, Summon, etc.)
• Group Labels (Raid)]=] ] = "• Texte de nom • Texte de vie • Texte de statut (Mort/Hors ligne) • Amélioration quantité et durée • Affaiblissement quantité et durée • Texte du cadre de familier • Durée du sort ciblé • Durée de l'icône défensive • Texte de l'icône de statut (Réssurection, Invocation, etc.) • Étiquettes de groupe (Raid)"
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
L[ [=[• Name Text
• Health Text
• Status Text (Dead/Offline)
• Buff Stack & Duration
• Debuff Stack & Duration
• Pet Frame Text
• Targeted Spell Duration
• Defensive Icon Duration
• Status Icon Text (Res, Summon, etc.)
• Group Labels (Raid)]=] ] = [=[• Texte du Nom
• Texte de la vie
• Texte du statut (Mort/Hors ligne)
• Nombre de piles et durée des buffs
• Nombre de piles et durée des debuffs
• Texte du cadre de familier
• Durée du sort ciblé
• Durée de l'icône défensive
• Texte de l'icône de statut (Res, Invocation, etc.)
• Labels de groupe (Raid)]=]
L[ [=[• Recommended defaults work well for most players
• Manual lets you fine-tune every filter option]=] ] = [=[• Les paramètres par défaut recommandés fonctionnent bien pour la plupart des joueurs
• Le mode manuel vous permet d'affiner chaque option de filtrage]=]
L[ [=[• Recommended defaults work well for most players
• Manual lets you fine-tune every filter option]=] ] = [=[• Les paramètres par défaut recommandés fonctionnent bien pour la plupart des joueurs
• Le mode manuel vous permet d'affiner chaque option de filtrage]=]
L["0=Auto, Higher=On top of more elements"] = "0=Auto, Supérieur=Au-dessus de plus d'éléments"
L["1"] = "1"
L["1 = High"] = "1 = Élevé"
--[[Translation missing --]]
--[[ L["1 received"] = "1 received"--]] 
--[[Translation missing --]]
--[[ L["1 rule"] = "1 rule"--]] 
L["1. Open ElvUI config with %s/ec%s"] = "1. Ouvrez la configuration ElvUI avec %s/ec%s"
L["10 = Low"] = "10 = Bas"
L["2. Go to %sUnitFrames%s (left sidebar)"] = "2. Accédez à %sUnitFrames%s (barre latérale gauche)"
L["20 players (fixed)"] = "20 joueurs (fixe)"
L["3. Click %sGeneral%s at the top"] = "3. Cliquez sur %sGénéral%s en haut"
L["4. Scroll down to %sDisabled Blizzard Frames%s"] = "4. Faites défiler jusqu'à %sCadres Blizzard désactivés%s"
L["5. Under %sGroup Units%s, uncheck %sParty%s and %sRaid%s"] = "5. Sous %sGroup Units%s, décochez %sParty%s et %sRaid%s."
L["6. Click the reload button when prompted"] = "6. Cliquez sur le bouton de rechargement lorsque vous y êtes invité"
--[[Translation missing --]]
--[[ L[ [=[A few things to know:

- Party only — raid frames aren't supported.

- If two members share the same class, role, race and sex, they can't be told apart and won't show an icon (you'll be warned by name).

- This relies on Blizzard behaviour that isn't officially supported. Blizzard could change it at any time — if they do, the feature simply stops working and there's no fix. There's no guarantee it stays.]=] ] = [=[A few things to know:

- Party only — raid frames aren't supported.

- If two members share the same class, role, race and sex, they can't be told apart and won't show an icon (you'll be warned by name).

- This relies on Blizzard behaviour that isn't officially supported. Blizzard could change it at any time — if they do, the feature simply stops working and there's no fix. There's no guarantee it stays.]=]--]] 
L["A layout with this name already exists in %s"] = "Une disposition avec ce nom existe déjà dans %s"
--[[Translation missing --]]
--[[ L["A newer version is available (%s). Get it on CurseForge."] = "A newer version is available (%s). Get it on CurseForge."--]] 
L["a placed indicator to remove it from the frame"] = "un indicateur placé pour le retirer du cadre"
L["a placed indicator to reposition it on the frame"] = "un indicateur placé pour le repositionner sur le cadre"
L["A profile with this name already exists"] = "Un profil avec ce nom existe déjà"
L["A to Z"] = "De A à Z"
--[[Translation missing --]]
--[[ L[ [=[A WoW API change prevents addons from detecting which party or raid member an enemy is targeting. Group-frame Targeted Spells can no longer function and has been disabled.

The Personal Targeted Spells display still works and will warn you about casts targeting you.]=] ] = [=[A WoW API change prevents addons from detecting which party or raid member an enemy is targeting. Group-frame Targeted Spells can no longer function and has been disabled.

The Personal Targeted Spells display still works and will warn you about casts targeting you.]=]--]] 
--[[Translation missing --]]
--[[ L["Abbreviate"] = "Abbreviate"--]] 
L["Abbreviate (K/M)"] = "Abréger (K/M)"
L["Above Health Bar"] = "Au-dessus de la barre de vie"
L["Above Owner"] = "Au-dessus du joueur"
L["Above Party"] = "Au-dessus du groupe"
L["Above Raid"] = "Au-dessus du raid"
--[[Translation missing --]]
--[[ L["Absorb Amount"] = "Absorb Amount"--]] 
L["Absorb Shield"] = "Bouclier d'absorption"
L["Absorbs"] = "Absorptions"
--[[Translation missing --]]
--[[ L["Accept from"] = "Accept from"--]] 
L["Actions"] = "Actions"
--[[Translation missing --]]
--[[ L["active"] = "active"--]] 
L["Active"] = "Actif"
L["Active Bindings"] = "Raccourcis actifs"
L["Active Bindings (%d)"] = "Raccourcis actifs (%d)"
L["ACTIVE INDICATORS"] = "INDICATEURS ACTIFS"
L["Active:"] = "Actif :"
L["Actually, disable it"] = "En fait, le désactiver"
L["Add"] = "Ajouter"
L["Add #showtooltip"] = "Ajouter #showtooltip"
L["Add /stopcasting"] = "Ajouter /stopcasting"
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
L["Add Layout"] = "Ajouter une disposition"
L["Add New Binding"] = "Ajouter un nouveau raccourci"
L["Add Offline Player"] = "Ajouter un joueur hors ligne"
L[ [=[Add players from the roster
or use quick add buttons]=] ] = [=[Ajouter des joueurs de la liste
ou utiliser les boutons d'ajout rapide]=]
L[ [=[Add players from the roster
or use quick add buttons]=] ] = [=[Ajouter des joueurs de la liste
ou utiliser les boutons d'ajout rapide]=]
--[[Translation missing --]]
--[[ L["Add Text Element"] = "Add Text Element"--]] 
--[[Translation missing --]]
--[[ L["Added"] = "Added"--]] 
L["Additive (ADD)"] = "Additif (AJOUT)"
--[[Translation missing --]]
--[[ L["Addon Language"] = "Addon Language"--]] 
--[[Translation missing --]]
--[[ L["Addon nicknames conflict"] = "Addon nicknames conflict"--]] 
L["Advanced"] = "Avancé"
L["Affected Elements"] = "Éléments affectés"
L["AFK"] = "AFK"
L["AFK Icon"] = "Icône AFK"
--[[Translation missing --]]
--[[ L["Aggro"] = "Aggro"--]] 
--[[Translation missing --]]
--[[ L["AGGRO"] = "AGGRO"--]] 
--[[Translation missing --]]
--[[ L["Aggro Flag"] = "Aggro Flag"--]] 
L["Aggro Highlight"] = "Surbrillance d'aggro"
L["Aggro Settings"] = "Paramètres d'aggro"
L["Alert if anyone is missing the buff"] = "Alerte si quelqu'un manque de l'amélioration"
L["Alert only if nobody has the buff"] = "Alerte seulement si personne n'a l'amélioration"
L["Alert When Expiring"] = "Alerte lors de l'expiration"
--[[Translation missing --]]
--[[ L["Alignment"] = "Alignment"--]] 
L["All"] = "Tout"
L["ALL (AND)"] = "TOUS (ET)"
L["All Buffs"] = "Toutes les améliorations"
L["All Debuffs"] = "Tous les affaiblissements"
L["All Dispellable"] = "Tous les dissipables"
--[[Translation missing --]]
--[[ L["All Incoming"] = "All Incoming"--]] 
--[[Translation missing --]]
--[[ L["All nicknames"] = "All nicknames"--]] 
L["All players in a unified grid. Sorting applies raid-wide."] = "Tous les joueurs dans une grille unique. Le tri s'applique à tout le raid."
L["ALL triggers must be active"] = "TOUS les déclencheurs doivent être actifs"
L["Alpha"] = "Opacité"
L["Alphabetical"] = "Alphabétique"
L["Alphabetical (within class/role)"] = "Alphabétique (par classe/rôle)"
--[[Translation missing --]]
--[[ L["Also make this unit your target when you click-cast on it. Overrides the global 'Target unit when click-casting' setting."] = "Also make this unit your target when you click-cast on it. Overrides the global 'Target unit when click-casting' setting."--]] 
L["Always"] = "Toujours"
L["Always First"] = "Toujours en premier"
L["Always Green"] = "Toujours vert"
L["Always Last"] = "Toujours en dernier"
--[[Translation missing --]]
--[[ L["Ambience"] = "Ambience"--]] 
L["an indicator on the frame to expand its settings"] = "un indicateur sur le cadre pour étendre ses paramètres"
L["Anchor"] = "Ancrage"
L["Anchor Point"] = "Point d'ancrage"
L["Anchor Position"] = "Position d'ancrage"
L["Anchor To"] = "Ancrer à"
--[[Translation missing --]]
--[[ L["and"] = "and"--]] 
--[[Translation missing --]]
--[[ L["Angle  <name>"] = "Angle  <name>"--]] 
--[[Translation missing --]]
--[[ L["Animate Health"] = "Animate Health"--]] 
--[[Translation missing --]]
--[[ L["Animate Targeted List"] = "Animate Targeted List"--]] 
L["Animated Border"] = "Bordure animée"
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
L["ANY (OR)"] = "N'IMPORTE LEQUEL (OU)"
--[[Translation missing --]]
--[[ L["Any debuff that can be dispelled, regardless of whether you can dispel it."] = "Any debuff that can be dispelled, regardless of whether you can dispel it."--]] 
L["Any Target"] = "N'importe quelle cible"
L["ANY trigger activates the effect"] = "N'IMPORTE QUEL déclencheur active l'effet"
L["Appearance"] = "Apparence"
L["Apply"] = "Appliquer"
--[[Translation missing --]]
--[[ L["Apply to"] = "Apply to"--]] 
L["Apply to All"] = "Appliquer à tous"
L["Apply to Frames:"] = "Appliquer aux cadres :"
L["Arcane Intellect (Mage)"] = "Intelligence des Arcanes (Mage)"
--[[Translation missing --]]
--[[ L["are independent of Aura Filters."] = "are independent of Aura Filters."--]] 
L["are secret-tracked"] = "sont suivis en secret"
L["Are you sure?"] = "Êtes-vous sûr(e) ?"
L["Arena"] = "Arène"
L["Arena header will show using raid1-5 unit IDs"] = "L'en-tête d'arène s'affichera en utilisant les ID d'unité raid1-5"
L["Arena mode %sDISABLED%s"] = "Mode Arène %sDESACTIVE%s"
L["Arena mode %sENABLED%s for testing"] = "Mode Arène %sACTIVE%s pour les tests"
L["Arrange Groups In"] = "Disposition des groupes en"
L["Arrange In"] = "Disposition en"
L["Arrange Players In"] = "Disposition des joueurs en"
--[[Translation missing --]]
--[[ L["Asterisk  name*"] = "Asterisk  name*"--]] 
L["Attach the handle to the container, the first visible unit, or the last visible unit."] = "Attacher l'ancre du conteneur, à la première unité visible ou à la dernière unité visible."
L["Attach To"] = "Attacher à"
L["Attached + Overflow"] = "Attaché + Débordement"
L["Attached to Health"] = "Attaché à la vie"
L["Attached to Owner"] = "Attaché au joueur"
L["Aura Blacklist"] = "Liste noire d'auras"
--[[Translation missing --]]
--[[ L["Aura Blacklist reset to defaults."] = "Aura Blacklist reset to defaults."--]] 
L["Aura Data Source"] = "Source de données des auras"
L["Aura Designer"] = "Concepteur d'auras"
L["Aura Designer Alpha"] = "Opacité du concepteur d'Auras"
L["Aura Designer is active alongside Buffs."] = "Le concepteur d'Auras est actif aux côtés des améliorations."
L["Aura Designer is disabled"] = "Le concepteur d'Auras est désactivé"
--[[Translation missing --]]
--[[ L["Aura Designer Preset"] = "Aura Designer Preset"--]] 
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = "Le concepteur d'aura est compatible avec les spécialisations soigneurs et l'Évocateur Augmentation. Vous pouvez sélectionner manuellement une spécialisation en utilisant le menu déroulant ci-dessus afin de configurer les indicateurs à l'avance."
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = [=[Le Designer d'Auras prend en charge les spécialisations de soigneur et l'Évocateur Augmentation.

Vous pouvez sélectionner manuellement une spécialisation à l'aide du menu déroulant ci-dessus pour configurer les indicateurs à l'avance.]=]
L["Aura Filter Setup"] = "Configuration du filtre d'aura"
L["Aura Filters"] = "Filtres d'auras"
--[[Translation missing --]]
--[[ L["Aura Filters only affect the"] = "Aura Filters only affect the"--]] 
L["Auras"] = "Auras"
L["Auras Alpha"] = "Opacité des Auras"
--[[Translation missing --]]
--[[ L["Auras displayed in the"] = "Auras displayed in the"--]] 
L["Auto (%s)"] = "Auto (%s)"
L["Auto (detect class)"] = "Auto (détecte la classe)"
L["Auto (detect spec)"] = "Auto (détecte la spé)"
L["Auto (detect)"] = "Auto (détecte)"
L["Auto (Spec Default)"] = "Auto (Défaut de la spé)"
--[[Translation missing --]]
--[[ L["Auto (use client language)"] = "Auto (use client language)"--]] 
L["Auto Layouts"] = "Dispositions Auto"
--[[Translation missing --]]
--[[ L["Auto layouts can only change whether pinned frames are shown (Enable). All other pinned frame settings are shared across layouts."] = "Auto layouts can only change whether pinned frames are shown (Enable). All other pinned frame settings are shared across layouts."--]] 
L["Auto Layouts is a Raid-only feature. Switch to Raid mode to configure automatic layout switching based on content type and group size."] = "Les mises en page automatiques sont une fonctionnalité réservée à Raid. Passez en mode Raid pour configurer le changement de mise en page automatique en fonction du type de contenu et de la taille du groupe."
L["Auto Layouts module not loaded."] = "Module des dispositions Auto non chargé."
L["Auto-add DPS"] = "Ajouter automatiquement les DPS"
L["Auto-add Healers"] = "Ajouter automatiquement les Soigneurs"
L["Auto-add Tanks"] = "Ajouter automatiquement les Tanks"
L["Auto-create disabled"] = "Création auto désactivée"
L["Auto-Create Profiles"] = "Créer automatiquement les profils"
L["Auto-create profiles for loadouts"] = "Créer automatiquement les profils pour les ensembles"
L["Auto-detect (your class's buff)"] = "Auto-détecte (buff de votre classe)"
L["Auto-Fit Border to Frame Size"] = "Ajustement auto de la bordure à la taille du cadre"
L["Automatically add players by role when they join your group."] = "Ajouter automatiquement les joueurs par rôle quand ils rejoignent le groupe."
L["Automatically detects player-dispellable debuffs via the RAID_PLAYER_DISPELLABLE filter. Configure the overlay on the Dispel Overlay page."] = "Détecte automatiquement les debuffs que les joueurs peuvent dissiper via le filtre RAID_PLAYER_DISPELLABLE. Configurez la superposition sur la page Superposition de dissipation."
L["Auto-Populate"] = "Auto-remplir"
L["Auto-profile \"%s\" activated (%s, %d players)"] = "Profil auto \"%s\" activé (%s, %d joueurs)"
L["Auto-profile deactivated (profile deleted)"] = "Profil auto désactivé (profil supprimé)"
L["Auto-profile deactivated, using global settings"] = "Profil auto désactivé, utilisation des paramètres globaux"
--[[Translation missing --]]
--[[ L["Auto-share on group join"] = "Auto-share on group join"--]] 
L["Auto-Switch by Spec"] = "Changement auto selon la spécialisation"
L["Auto-switched to profile: %s"] = "Changement auto vers le profil : %s"
L["Auto-switching disabled"] = "Changement auto désactivé"
L["Available Profiles"] = "Profils disponibles"
L["A-Z"] = "A-Z"
--[[Translation missing --]]
--[[ L["B.net"] = "B.net"--]] 
L["Back"] = "Retour"
L["Back to List"] = "Retour à la liste"
L["Background"] = "Arrière-plan"
L["Background Alpha"] = "Opacité du fond"
L["Background Color"] = "Couleur de fond"
L["Background Fill"] = "Remplissage du fond"
L["Background Mode"] = "Mode de fond"
L["Background Only"] = "Fond uniquement"
L[ [=[Background Only: Normal solid background
Missing Health Only: Shows colored bar where health is missing
Both: Shows both]=] ] = [=[Fond uniquement : Arrière-plan solide normal
Santé manquante uniquement : Affiche la barre colorée là où la vie est en déficit
Les deux : Affiche les deux]=]
L[ [=[Background Only: Normal solid background
Missing Health Only: Shows colored bar where health is missing
Both: Shows both]=] ] = [=[Fond uniquement : Arrière-plan solide normal
Santé manquante uniquement : Affiche la barre colorée là où la vie est en déficit
Les deux : Affiche les deux]=]
L["Background Texture"] = "Texture de fond"
L["Bar"] = "Barre"
L["Bar Color"] = "Couleur de la barre"
--[[Translation missing --]]
--[[ L["Bar Height"] = "Bar Height"--]] 
--[[Translation missing --]]
--[[ L["Bar Style"] = "Bar Style"--]] 
L["Bar Texture"] = "Texture de la barre"
--[[Translation missing --]]
--[[ L["Bar Width"] = "Bar Width"--]] 
L["Bars"] = "Barres"
--[[Translation missing --]]
--[[ L["Bars & Overlays"] = "Bars & Overlays"--]] 
--[[Translation missing --]]
--[[ L["Based on"] = "Based on"--]] 
L["Battle Shout (Warrior)"] = "Cri de guerre (Guerrier)"
L["Battlegrounds"] = "Champs de bataille"
L["Before You Enable"] = "Avant d'activer"
--[[Translation missing --]]
--[[ L["Before you turn it on"] = "Before you turn it on"--]] 
--[[Translation missing --]]
--[[ L["Behavior"] = "Behavior"--]] 
L["Below Health Bar"] = "Sous la barre de vie"
L["Below Owner"] = "Sous le joueur"
L["Below Party"] = "Sous le groupe"
L["Below Raid"] = "Sous le raid"
--[[Translation missing --]]
--[[ L["BG Carrier"] = "BG Carrier"--]] 
--[[Translation missing --]]
--[[ L["BG Carrier Icon"] = "BG Carrier Icon"--]] 
L["Big Defensives"] = "Gros temps de recharge défensifs"
L["Bind Action"] = "Lier l'action"
L["Bind Item"] = "Lier l'objet"
L["Bind Spell"] = "Lier le sort"
L["Binding Tooltips"] = "Infobulles de raccourcis"
L["Binding:"] = "Raccourci :"
L["Bindings only cast their assigned spell"] = "Les raccourcis lancent uniquement leur sort assigné"
L["BINDS"] = "RACCOURCIS"
L["Bleed / Enrage"] = "Saignement / Enrager"
--[[Translation missing --]]
--[[ L["Blend"] = "Blend"--]] 
L["Blend %"] = "% Fusion"
L["Blend Mode"] = "Mode de fusion"
L["Blessing of the Bronze (Evoker)"] = "Bénédiction de Bronze (Évocateur)"
L["Blizzard"] = "Blizzard"
L["Blizzard (Default)"] = "Blizzard (Défaut)"
L["Blizzard Click-Casting"] = "Lancement de sorts par clic (Blizzard)"
L["Blizzard Frame Settings"] = "Paramètres des cadres Blizzard"
L["Blizzard Frames"] = "Cadres Blizzard"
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
• Reflète les buffs/debuffs des cadres par défaut de Blizzard
• Nécessite que les paramètres de raid de Blizzard soient correctement configurés
• Légèrement plus gourmand en ressources dans les grands groupes

API Directe:
• Vous donne le contrôle sur ce qui s'affiche sur vos cadres
• Certains filtres peuvent manquer certains buffs/debuffs
• D'autres peuvent afficher des éléments indésirables
• Peut être affiné pour de meilleurs résultats]=]
L[ [=[Blizzard:
• Mirrors the buffs/debuffs from default Blizzard frames
• Requires Blizzard raid settings to be configured correctly
• Slightly more performance heavy in large groups

Direct API:
• Gives you control over what shows on your frames
• Some filters may miss certain buffs/debuffs
• Others might show unwanted ones
• Can be fine-tuned for best results]=] ] = [=[Blizzard:
• Reflète les buffs/debuffs des cadres par défaut de Blizzard
• Nécessite que les paramètres de raid de Blizzard soient correctement configurés
• Légèrement plus gourmand en ressources dans les grands groupes

API Directe:
• Vous donne le contrôle sur ce qui s'affiche sur vos cadres
• Certains filtres peuvent manquer certains buffs/debuffs
• D'autres peuvent afficher des éléments indésirables
• Peut être affiné pour de meilleurs résultats]=]
L[ [=[Blizzard's built-in click-casting may conflict with
DandersFrames click-casting settings.

We recommend clearing Blizzard's bindings from
frames where you use DandersFrames bindings.]=] ] = [=[Le lancement de sorts à la souris intégré de Blizzard peut entrer en conflit avec
les paramètres de lancement de sorts à la souris de DandersFrames.

Nous vous recommandons de supprimer les raccourcis de Blizzard des
cadres où vous utilisez les raccourcis de DandersFrames.]=]
L[ [=[Blizzard's built-in click-casting may conflict with
DandersFrames click-casting settings.

We recommend clearing Blizzard's bindings from
frames where you use DandersFrames bindings.]=] ] = [=[Le lancement de sorts à la souris intégré de Blizzard peut entrer en conflit avec
les paramètres de lancement de sorts à la souris de DandersFrames.

Nous vous recommandons de supprimer les raccourcis de Blizzard des
cadres où vous utilisez les raccourcis de DandersFrames.]=]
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
L["Border"] = "Bordure"
--[[Translation missing --]]
--[[ L["Border Alpha"] = "Border Alpha"--]] 
--[[Translation missing --]]
--[[ L["Border Animation"] = "Border Animation"--]] 
--[[Translation missing --]]
--[[ L["Border Blend Mode"] = "Border Blend Mode"--]] 
L["Border Color"] = "Couleur de la bordure"
--[[Translation missing --]]
--[[ L["Border Color Source"] = "Border Color Source"--]] 
--[[Translation missing --]]
--[[ L["Border Gradient"] = "Border Gradient"--]] 
L["Border Inset"] = "Encart de bordure"
L["Border Mode:"] = "Mode de bordure :"
--[[Translation missing --]]
--[[ L["Border Offset X"] = "Border Offset X"--]] 
--[[Translation missing --]]
--[[ L["Border Offset Y"] = "Border Offset Y"--]] 
L["Border Opacity"] = "Opacité de bordure"
L["Border Scale"] = "Échelle de bordure"
--[[Translation missing --]]
--[[ L["Border Shadow"] = "Border Shadow"--]] 
L["Border Size"] = "Taille de bordure"
--[[Translation missing --]]
--[[ L["Border Style"] = "Border Style"--]] 
--[[Translation missing --]]
--[[ L["Border Texture"] = "Border Texture"--]] 
L["Border Thickness"] = "Épaisseur de bordure"
L["Boss Debuffs"] = "Affaiblissements de boss"
L["Boss Debuffs (Private Auras) are special debuffs that Blizzard hides from addons."] = "Les affaiblissements de boss (Auras privées) sont des effets spéciaux que Blizzard cache aux addons."
--[[Translation missing --]]
--[[ L["Boss Debuffs only trigger"] = "Boss Debuffs only trigger"--]] 
--[[Translation missing --]]
--[[ L["Boss NPCs"] = "Boss NPCs"--]] 
L["Both"] = "Les deux"
--[[Translation missing --]]
--[[ L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=]--]] 
L["Bottom"] = "Bas"
L["Bottom Edge"] = "Bord inférieur"
L["Bottom Left"] = "Bas Gauche"
L["Bottom Right"] = "Bas Droite"
L["Bottom to Top"] = "De bas en haut"
L["Bounce"] = "Rebond"
L["Bound: %s"] = "Lié : %s"
--[[Translation missing --]]
--[[ L["Brackets  [name]"] = "Brackets  [name]"--]] 
L["Branch"] = "Branche"
L["Branching Rules"] = "Règles de branchement"
--[[Translation missing --]]
--[[ L["Buff Bar"] = "Buff Bar"--]] 
L["BUFF BLACKLIST"] = "LISTE NOIRE D'AMÉLIORATIONS"
L["Buff Filters"] = "Filtres d'améliorations"
L["Buff Icon"] = "Icône d'amélioration"
L["Buff Icons"] = "Icônes d'Améliorations"
L["Buff Icons Click-Through"] = "Améliorations cliquables à travers"
L["Buff Tooltips"] = "Infobulles des améliorations"
L["Buffs"] = "Améliorations"
L["Buffs are disabled. Aura Designer is managing your auras."] = "Les buffs sont désactivés. Aura Designer gère vos auras."
L["Buffs flagged by Blizzard to show up on raid frames."] = "Buffs signalés par Blizzard pour apparaître sur les images de raid."
L["Buffs flagged to show on raid frames during combat, such as self-cast HoTs."] = "Buffs signalés pour s'afficher sur les images de raid pendant le combat, tels que les HoT auto-lancements."
L["Buffs that can be right-click cancelled."] = "Améliorations qui peuvent être annulées par un clic droit."
L["Buffs that cannot be cancelled by the player."] = "Améliorations qui ne peuvent pas être annulées par le joueur."
L["Buffs to Check (Manual Mode)"] = "Améliorations à vérifier (Mode manuel)"
--[[Translation missing --]]
--[[ L["Buffs:"] = "Buffs:"--]] 
L["Building: "] = "En construction : "
L["Built-in Wizards"] = "Assistants intégrés"
L["By Health %"] = "Par % de vie"
L["Cancel"] = "Annuler"
L["Cancel Fade on Dispellable Debuff"] = "Annuler l'estompage sur l'affaiblissement dissipable"
L["Cancelable"] = "Annulable"
--[[Translation missing --]]
--[[ L["Cannot change frame type during combat."] = "Cannot change frame type during combat."--]] 
L["Cannot delete Default profile."] = "Impossible de supprimer le profil par défaut."
L["Cannot disable test mode while frames are unlocked. Lock frames first."] = "Impossible de désactiver le mode test lorsque les cadres sont déverrouillés. Verrouillez les d'abord."
L["Cannot Edit"] = "Impossible à modifier"
L["Cannot enter test mode during combat."] = "Impossible de passer en mode test pendant le combat."
L["Cannot toggle arena mode during combat"] = "Impossible de changer le mode arène en combat"
L["Cannot toggle test mode during combat."] = "Impossible de basculer en mode test pendant le combat."
L["Cannot unlock - container doesn't exist!"] = "Impossible de déverrouiller : le conteneur n'existe pas !"
L["Cannot unlock - failed to create mover frame!"] = "Impossible de déverrouiller : échec de la création du cadre de déplacement !"
L["Cannot unlock frames during combat."] = "Impossible de déverrouiller les cadres pendant le combat."
L["Cannot use this action in combat."] = "Impossible d'utiliser cette action en combat."
L["Cast on DOWN"] = "Incantation à la PRESSION (bas)"
--[[Translation missing --]]
--[[ L["Cast on mouse down"] = "Cast on mouse down"--]] 
L["Categories"] = "Catégories"
L["Category Filters"] = "Filtres de catégories"
L["CC effects like stuns, roots, and incapacitates."] = "Effets CC comme étourdissements, immobilisations et neutralisation."
L["Center"] = "Centre"
L["Center (Horizontal)"] = "Centre (Horizontal)"
L["Center (Vertical)"] = "Centre (Vertical)"
L["Center of Group"] = "Centre du groupe"
--[[Translation missing --]]
--[[ L[ [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=] ] = [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=]--]] 
--[[Translation missing --]]
--[[ L["Channel:"] = "Channel:"--]] 
L["Character"] = "Personnage"
--[[Translation missing --]]
--[[ L["Character / text"] = "Character / text"--]] 
L["Character Import"] = "Importation de Personnage"
--[[Translation missing --]]
--[[ L["Chase"] = "Chase"--]] 
L["Choose how DandersFrames reads aura data for buffs, debuffs, defensives, and dispel detection."] = "Choisissez comment DandersFrames lit les données d'auras pour les améliorations, affaiblissements, sorts défensifs et la détection de dissipation."
L["Choose Icon"] = "Choisir Icône"
L["Choose whether to enable the frame border overlay."] = "Choisissez d'activer ou non la superposition de bordure de cadre."
L["Choose which groups to display."] = "Choisissez les groupes à afficher."
L["Clamp Mode"] = "Mode restriction (Clamp)"
L["Class"] = "Classe"
L["Class Color"] = "Couleur de classe"
L["Class Color Alpha"] = "Opacité de couleur de classe"
L["Class Colors"] = "Couleurs de classe"
L["Class Filter"] = "Filtre de classe"
L["Class Power"] = "Ressource de classe"
L["Class Power Pips"] = "Points de ressource de classe"
L["Class Priority"] = "Priorité de classe"
L["Clear"] = "Effacer"
L["Clear All"] = "Tout effacer"
L["Clear All Bindings"] = "Effacer tous les raccourcis"
L["Clear Blizzard Bindings"] = "Effacer les raccourcis Blizzard"
L["Clear Log"] = "Effacer le journal"
--[[Translation missing --]]
--[[ L["Cleared %d override(s) from layout \"%s\":"] = "Cleared %d override(s) from layout \"%s\":"--]] 
--[[Translation missing --]]
--[[ L["Clears this layout's Aura Designer preset override so it follows your global Aura Designer preset."] = "Clears this layout's Aura Designer preset override so it follows your global Aura Designer preset."--]] 
L["Click"] = "Clic"
L["Click %sEdit Settings%s on a profile to customise it. This takes you to the settings tabs with an editing banner at the top. While editing, any setting you change is stored as an override for that profile only."] = "Cliquez sur %sModifier les paramètres%s sur un profil pour le personnaliser. Cela vous amène aux onglets de paramètres avec une bannière d'édition en haut. Lors de l'édition, tout paramètre que vous modifiez est stocké comme remplacement pour ce profil uniquement."
L["Click %sExit Editing%s when done. Your overrides are saved to the profile. If you change a setting back to match global, the override is automatically removed."] = "Cliquez sur %sQuitter l'édition%s lorsque vous avez terminé. Vos remplacements sont enregistrés dans le profil. Si vous modifiez un paramètre pour qu'il corresponde à global, le remplacement est automatiquement supprimé."
L["Click a color swatch to open the color picker. These settings are shared across party and raid frames."] = "Cliquez sur une couleur pour ouvrir le sélecteur de couleurs. Ces paramètres sont partagés entre les cadres de groupe et de raid."
L["Click a setting to link it to your wizard"] = "Cliquez sur un paramètre pour le lier à votre assistant"
L["Click item slot to bind"] = "Cliquez sur l'emplacement d'objet pour lier"
L["Click macro to bind"] = "Cliquez sur la macro pour lier"
L["Click or drag a spell onto the frame to place it"] = "Cliquez ou glissez un sort sur le cadre pour le placer"
L["Click spell to bind"] = "Cliquez sur le sort pour le lier"
L["Click to bind..."] = "Cliquez pour lier..."
L["Click to cycle through steps"] = "Cliquez pour parcourir les étapes"
L["Click to edit"] = "Cliquez pour modifier"
L["Click to edit range"] = "Cliquez pour modifier la portée"
--[[Translation missing --]]
--[[ L["Click to open settings"] = "Click to open settings"--]] 
L["Click to set branch target"] = "Cliquez pour définir la cible de la branche"
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = [=[Cliquez pour synchroniser les paramètres de groupe et de raid %s.
Les modifications apportées dans un mode s'appliqueront automatiquement à l'autre.]=]
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = [=[Cliquez pour synchroniser les paramètres de groupe et de raid %s.
Les modifications apportées dans un mode s'appliqueront automatiquement à l'autre.]=]
L["Click to toggle"] = "Cliquez pour basculer"
L["Click-cast profile: %s"] = "Profil de Click-cast : %s"
L["Click-Casting"] = "Click-Casting (lancement de sorts au clic)"
L["Click-Casting Addon Conflict"] = "Conflit d'Addon Click-Casting"
--[[Translation missing --]]
--[[ L["Click-casting on a unit frame fires when you press the mouse button (down) instead of releasing it (up). Applies to mouse clicks on frames only — keyboard binds are unaffected."] = "Click-casting on a unit frame fires when you press the mouse button (down) instead of releasing it (up). Applies to mouse clicks on frames only — keyboard binds are unaffected."--]] 
L["Click-Through Icons"] = "Icônes cliquables à travers"
L["Clip Border to Frame"] = "Couper la bordure au cadre"
--[[Translation missing --]]
--[[ L["Clip Health Bar"] = "Clip Health Bar"--]] 
L["Close"] = "Fermer"
L["Color"] = "Couleur"
L["Color and opacity of the empty/inactive pips."] = "Couleur et opacité des points de ressources vides/inactifs."
L["Color Bar by Duration"] = "Colorer la barre selon la durée"
--[[Translation missing --]]
--[[ L["Color by Aura Type"] = "Color by Aura Type"--]] 
L["Color by Dispel Type"] = "Colorer selon le type de dissipation"
L["Color by Time"] = "Colorer selon le temps"
L["Color by Time Remaining"] = "Colorer selon le temps restant"
L["Color Duration by Time"] = "Colorer la durée selon le temps"
L["Color Mode"] = "Mode de couleur"
L["Color Name Text"] = "Colorer le nom"
L["Color Picker"] = "Sélecteur de couleur"
L["Color shown when in combat to indicate the handle is locked."] = "Couleur affichée en combat pour indiquer que l'ancre est verrouillée."
L["Colors"] = "Couleurs"
L["Column Growth"] = "Croissance des colonnes"
L["Column Spacing"] = "Espacement des colonnes"
L["Columns"] = "Colonnes"
L["Columns Grow From"] = "Les colonnes croissent de"
L["Combat"] = "Combat"
L["Combat Color"] = "Couleur de Combat"
--[[Translation missing --]]
--[[ L["Combat Icon"] = "Combat Icon"--]] 
L["Combat Limitation: All groups will not update with new players that join mid-combat."] = "Limitation en combat : Les groupes ne seront pas mis à jour pour les joueurs rejoignant en cours de combat."
L["Combat Limitation: Your group will not update with new players that join mid-combat."] = "Limitation en combat : Votre groupe ne sera pas mis à jour pour les joueurs rejoignant en cours de combat."
L["Combat Mode"] = "Mode de combat"
L["Combat Only"] = "En combat uniquement"
--[[Translation missing --]]
--[[ L["Compact"] = "Compact"--]] 
L["Compatible (%d)"] = "Compatible (%d)"
L["Compatible Bindings"] = "Raccourcis compatibles"
L["Compatible Only"] = "Compatibles uniquement"
--[[Translation missing --]]
--[[ L["Completely enable or disable the Party or Raid frame system. Disabled modes are never created, consuming zero performance in the background. Requires a UI reload to apply."] = "Completely enable or disable the Party or Raid frame system. Disabled modes are never created, consuming zero performance in the background. Requires a UI reload to apply."--]] 
L["Confirm"] = "Confirmer"
L["Console"] = "Console"
L["Container"] = "Conteneur"
--[[Translation missing --]]
--[[ L["Contains"] = "Contains"--]] 
--[[Translation missing --]]
--[[ L["Contains: matches any character whose name contains this text."] = "Contains: matches any character whose name contains this text."--]] 
--[[Translation missing --]]
--[[ L["Content"] = "Content"--]] 
L["Content type filters configured in Party tab."] = "Filtres de type de contenu configurés dans l'onglet Groupe."
L["Content Types"] = "Types de contenu"
L["Content:"] = "Contenu :"
L["Controls Blizzard's debuff filtering (affects our display too)."] = "Contrôle le filtre d'affaiblissements de Blizzard (affecte aussi notre affichage)."
L["Controls how multiple defensive icons are arranged when using Direct aura mode."] = "Contrôle comment les icônes défensives sont arrangées en utilisant le mode d'aura Direct."
L["Copied %d settings from %s to %s."] = "%d paramètres copiés de %s vers %s."
L["Copied settings from %s to %s."] = "Paramètres copiés de %s vers %s."
L["Copies these settings from %s to %s."] = "Copie ces paramètres de %s vers %s."
L["Copy"] = "Copier"
L["Copy %s Settings"] = "Copier les paramètres %s"
L["Copy %s settings to %s?"] = "Copier les paramètres %s vers %s ?"
L["Copy all settings between Party and Raid modes."] = "Copier tous les paramètres entre les modes Groupe et Raid."
L["COPY APPEARANCE FROM"] = "COPIER L'APPARENCE DE"
L["Copy Layout"] = "Copier la disposition"
L["Copy Settings"] = "Copier les paramètres"
L["Copy Settings to %s"] = "Copier les paramètres vers %s"
L["Copy the string below to share this wizard:"] = "Copiez la chaîne de caractères ci-dessous pour partager cet assistant :"
L["Copy this string to share your profile:"] = "Copiez la chaîne de caractères pour partager votre profil :"
L["Copy To"] = "Copier vers"
L["Copy to Clipboard"] = "Copier dans le presse-papiers"
L["Copy to Party"] = "Copier vers le groupe"
L["Copy to Raid"] = "Copier vers le raid"
--[[Translation missing --]]
--[[ L["Corner Length"] = "Corner Length"--]] 
L["Corners Only"] = "Angles uniquement"
--[[Translation missing --]]
--[[ L["Covers both normal debuffs and boss debuffs (private auras). Limited customisation."] = "Covers both normal debuffs and boss debuffs (private auras). Limited customisation."--]] 
L["Create"] = "Créer"
L["Create and manage setup wizards that guide users through configuring addon settings. Wizards can be shared with others via import/export strings."] = "Créez et gérez des assistants de configuration qui guident les utilisateurs dans la configuration des paramètres du module complémentaire. Les assistants peuvent être partagés avec d’autres via des chaînes d’importation/exportation."
L["Create Custom Macro"] = "Créer une Macro personnalisée"
L["Create Empty"] = "Créer vide"
L["Create Layout"] = "Créer une Disposition"
L["Create layouts below for different player ranges within each content type. Layouts only store settings that %sdiffer%s from your global settings — everything else is inherited automatically."] = "Créez des mises en page ci-dessous pour différentes gammes de lecteurs au sein de chaque type de contenu. Les mises en page stockent uniquement les paramètres qui %sdiffèrent%s de vos paramètres globaux ; tout le reste est hérité automatiquement."
L["Create Macro"] = "Créer Macro"
L["Create New Profile"] = "Créer un nouveau profil"
L["Create separate frame groups to pin specific players like tanks, healers, or key raid members. Drag players from your group roster to add them."] = "Créez des cadres de groupes séparés pour épingler des joueurs spécifiques comme les tanks, soigneurs ou membres clés du raid. Glissez les joueurs de la liste de groupe pour les ajouter."
L["Created new profile: %s"] = "Nouveau profil créé : %s"
--[[Translation missing --]]
--[[ L["Crisp Font Rendering (SDF)"] = "Crisp Font Rendering (SDF)"--]] 
L["Crowd Control"] = "Contrôle de foule (CC)"
L["Current / Max"] = "Actuel / Max"
L["Current Health"] = "Vie actuelle"
--[[Translation missing --]]
--[[ L["Current HP"] = "Current HP"--]] 
--[[Translation missing --]]
--[[ L["Current Power"] = "Current Power"--]] 
L["Current Profile"] = "Profil actuel"
L["CURRENT STATUS"] = "STATUT ACTUEL"
--[[Translation missing --]]
--[[ L["Currently can't track: %s"] = "Currently can't track: %s"--]] 
L["Currently: Percent. Click for Seconds."] = "Actuellement : Pourcentage. Cliquez pour les Secondes."
L["Currently: Seconds. Click for Percent."] = "Actuellement : Secondes. Cliquez pour le Pourcentage."
L["Curse"] = "Malédiction"
L["Cursor"] = "Curseur"
L["Custom"] = "Personnalisé"
L["Custom Border"] = "Bordure personnalisée"
L["Custom buff and frame effect indicators"] = "Améliorations personnalisées et indicateurs d'effet de cadre"
L["Custom Color"] = "Couleur personnalisée"
L["Custom Dead Background"] = "Fond personnalisé de mort"
L["Custom Dispel Colors"] = "Couleurs d'interruption personnalisées"
L["Custom Health Color"] = "Couleur de vie personnalisée"
L["Custom Macro"] = "Macro personnalisée"
L["Custom Sound Path"] = "Chemin de son personnalisé"
L["Custom Spell ID"] = "ID de sort personnalisé"
--[[Translation missing --]]
--[[ L["Custom Static Text"] = "Custom Static Text"--]] 
L["Customise"] = "Personnaliser"
L["Customize class colors used throughout DandersFrames. Changes apply to health bars, name text, borders, and all other class-colored elements."] = "Personnaliser les couleurs de classe de DandersFrames. S'applique aux barres de vie, noms, bordures, etc."
L["Customize resource bar colors per power type. Shared across party and raid frames."] = "Personnaliser les couleurs des barres de ressources par type de pouvoir. Partagé entre les défis de groupe et raid."
L["Cut"] = "Couper"
L["Cycle Next CC Profile"] = "Profil de Click-Cast suivant"
L["Cycle Next Profile"] = "Profil suivant"
L["Damage"] = "Dégât"
--[[Translation missing --]]
--[[ L["Damager"] = "Damager"--]] 
L["DandersFrames Auto-Profile Overrides:"] = "Surcharges de profils automatique DandersFrames :"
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
L["Darken Amount"] = "Quantité d'assombrissement"
L["Darken Behind Gradient"] = "Assombrir l'arrière du dégradé"
L["Darken Effect"] = "Effet d'assombrissement"
L["Dashed Border"] = "Bordure en pointillés"
--[[Translation missing --]]
--[[ L["Dead"] = "Dead"--]] 
--[[Translation missing --]]
--[[ L["Dead / Offline / Ghost"] = "Dead / Offline / Ghost"--]] 
L["Dead + In combat: Cast Battle Res (Rebirth, etc.)"] = "Mort + En combat : Lancer Résurrection de combat (Renaissance, etc.)"
L["Dead + Out of combat: Cast Mass Res or normal Res"] = "Mort + Hors combat : Lancer Résurrection de masse ou Résurrection normale"
L["Dead Background Color"] = "Couleur de fond (Mort)"
L["Dead/Offline Fading"] = "Estompage Mort/Hors ligne"
L["Death Knight"] = "Chevalier de la Mort"
--[[Translation missing --]]
--[[ L["Debuff Bar"] = "Debuff Bar"--]] 
L["DEBUFF BLACKLIST"] = "LISTE NOIRE D'AFFAIBLISSEMENTS"
L["Debuff Filters"] = "Filtres d'affaiblissements"
L["Debuff Icon"] = "Icône d'affaiblissement"
L["Debuff Icons"] = "Icônes d'affaiblissement"
L["Debuff Icons Click-Through"] = "Icônes d'affaiblissement Cliquables à travers"
L["Debuff Tooltips"] = "Infobulles d'affaiblissements"
L["Debuffs"] = "Affaiblissements"
L["Debuffs relevant during combat in a raid context."] = "Affaiblissements pertinents en combat dans un contexte de raid."
L["Debuffs relevant in a raid context."] = "Affaiblissements pertinents dans un contexte de raid."
--[[Translation missing --]]
--[[ L["Debuffs your current character can dispel."] = "Debuffs your current character can dispel."--]] 
--[[Translation missing --]]
--[[ L["Debuffs:"] = "Debuffs:"--]] 
L["Debug"] = "Débogage"
L["Debug Console"] = "Console de débogage"
L["Debug Log Export (Filtered)"] = "Exportation de journal de débogage (Filtré)"
L["Debug logging %s"] = "Journalisation de débogage %s"
L["Debug mode %s"] = "Mode débogage %s"
L["Debug Mode (print to chat)"] = "Mode débogage (impression dans le chat)"
--[[Translation missing --]]
--[[ L["Decimal Places"] = "Decimal Places"--]] 
L["Deduplication"] = "Déduplication"
--[[Translation missing --]]
--[[ L["Default"] = "Default"--]] 
L["Default (Slot Order)"] = "Défaut (Ordre d'apparition)"
L["Default Frame Level"] = "Niveau du cadre par défaut"
L["Default Frame Strata"] = "Strate du cadre par défaut"
L["Default Icon Size"] = "Taille d'icône par défaut"
L["Default Scale"] = "Échelle par défaut"
L["Defensive buffs from other players, like Pain Suppression or Blessing of Sacrifice."] = "Améliorations défensives provenant d'autres joueurs (ex: Suppression de la douleur)."
L["Defensive Icon"] = "Icône Défensive"
L["Defensive Icon Alpha"] = "Opacité de l'icône défensive"
L["Defensive Icon Click-Through"] = "L'icône défensive est cliquable à travers"
L["Defensive Icon Tooltips"] = "Infobulles des icônes défensives"
L["Defensives"] = "Défensifs"
L["Del"] = "Suppr"
L["Delete"] = "Supprimer"
L["Delete Current Profile"] = "Supprimer Profil Actuel"
L[ [=[Delete imported macro '%s'?
Any bindings using this macro will be removed.

(The original WoW macro will not be affected)]=] ] = [=[Supprimer la macro importée '%s' ?
Tous les raccourcis utilisant cette macro seront supprimés.

(La macro WoW d'origine ne sera pas affectée)]=]
L[ [=[Delete imported macro '%s'?
Any bindings using this macro will be removed.

(The original WoW macro will not be affected)]=] ] = [=[Supprimer la macro importée '%s' ?
Tous les raccourcis utilisant cette macro seront supprimés.

(La macro WoW d'origine ne sera pas affectée)]=]
L["Delete Layout"] = "Supprimer Disposition"
L["Delete layout \"%s\"?"] = "Supprimer la mise en page \"%s\" ?"
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = [=[Supprimer la macro '%s' ?
Tous les raccourcis utilisant cette macro seront supprimés.]=]
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = [=[Supprimer la macro '%s' ?
Tous les raccourcis utilisant cette macro seront supprimés.]=]
--[[Translation missing --]]
--[[ L["Delete preset \"%s\"? Anything using it reverts to Default."] = "Delete preset \"%s\"? Anything using it reverts to Default."--]] 
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = [=[Supprimer le profil '%s' ?

Cette action ne peut pas être annulée.]=]
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = [=[Supprimer le profil '%s' ?

Cette action ne peut pas être annulée.]=]
L["Delete Step"] = "Supprimer l'étape"
--[[Translation missing --]]
--[[ L["Delete Text Element"] = "Delete Text Element"--]] 
--[[Translation missing --]]
--[[ L["Delete this text element?"] = "Delete this text element?"--]] 
L["Deleted profile: %s"] = "Profil supprimé : %s"
L["Demon Hunter"] = "Chasseur de démons"
L["Desaturate When Missing"] = "Désaturer lorsque manquant"
L["Description"] = "Description"
L["Description (optional)"] = "Description (optionnelle)"
--[[Translation missing --]]
--[[ L["Detailed"] = "Detailed"--]] 
--[[Translation missing --]]
--[[ L["DF Dash"] = "DF Dash"--]] 
--[[Translation missing --]]
--[[ L["DF Pulsate"] = "DF Pulsate"--]] 
L["Dialog"] = "Dialogue"
L["Direct API"] = "API Directe"
L["Direction"] = "Direction"
--[[Translation missing --]]
--[[ L["Disable"] = "Disable"--]] 
L["Disable (set to false)"] = "Désactiver (mettre à false)"
--[[Translation missing --]]
--[[ L["Disable Blizzard Party Frames"] = "Disable Blizzard Party Frames"--]] 
--[[Translation missing --]]
--[[ L["Disable Blizzard Raid Frames"] = "Disable Blizzard Raid Frames"--]] 
L["Disable Buffs"] = "Désactiver Améliorations"
L["Disable in Combat"] = "Désactiver en Combat"
--[[Translation missing --]]
--[[ L["Disable in PvP"] = "Disable in PvP"--]] 
--[[Translation missing --]]
--[[ L["Disable Only While Flying"] = "Disable Only While Flying"--]] 
--[[Translation missing --]]
--[[ L["Disable only while flying"] = "Disable only while flying"--]] 
L["Disable Overlay"] = "Désactiver la Superposition"
--[[Translation missing --]]
--[[ L["Disable Test Mode"] = "Disable Test Mode"--]] 
L["Disable While Mounted"] = "Désactiver sur monture"
L["Disable while mounted/flying"] = "Désactiver en monture/vol"
L["Disabled"] = "Désactivé"
L["disabled"] = "désactivé"
--[[Translation missing --]]
--[[ L["Disabled — WoW API Change"] = "Disabled — WoW API Change"--]] 
--[[Translation missing --]]
--[[ L["Discovered"] = "Discovered"--]] 
L["Disease"] = "Maladie"
L["Dispel Detection"] = "Détection de dissipation"
L["Dispel Overlay"] = "Superposition de Dissipation"
L["Dispel Overlay Alpha"] = "Opacité Superposition Dissipation"
--[[Translation missing --]]
--[[ L["Dispel Overlays"] = "Dispel Overlays"--]] 
L["Dispel Type Colors"] = "Couleur par type de dissipation"
L["Dispel Type Icon"] = "Icône du type de dissipation"
L["Dispellable By Me"] = "Dissipable Par Moi"
--[[Translation missing --]]
--[[ L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled."] = "Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled."--]] 
L["Display"] = "Affichage"
L["Display labels above or beside each raid group."] = "Affiche les étiquettes au-dessus ou à coté de chaque groupe de raid"
L["Display Mode"] = "Mode d'affichage"
L["Displays class-specific resources (Holy Power, Chi, Combo Points, Soul Shards, Arcane Charges, Essence) as colored pips on your player frame."] = "Affiche les ressources spécifiques aux classes comme des points sur le cadre du joueur."
--[[Translation missing --]]
--[[ L["DND"] = "DND"--]] 
L["Done"] = "Terminé"
L["Don't show this warning again"] = "Ne plus afficher ce message"
L["Down"] = "Bas"
L["DPS"] = "dps"
L["Drag"] = "Glisser"
L["Drag to reorder groups. Top = first."] = "Glissez pour réorganiser les groupes. Haut = premier."
L["Drag to reorder. Top = first."] = "Glissez pour réorganiser. Haut = premier."
--[[Translation missing --]]
--[[ L["Draw above frame border"] = "Draw above frame border"--]] 
L["Drop on an anchor point to move %s"] = "Déposer sur un point d'origine pour déplacer %s"
L["Drop on an anchor point to place %s"] = "Déposer sur un point d'origine pour placer %s"
L["Druid"] = "Druide"
L["Dungeons"] = "Donjons"
L["Duplicate"] = "Dupliquer"
L["Duplicate Current"] = "Dupliquer Actuel"
L["Duplicated profile '%s' to '%s'."] = "Profil dupliqué '%s' vers '%s'."
L["Duration"] = "Durée"
L["Duration & stack display"] = "Affichage Durée & Pile"
L["Duration Anchor"] = "Point d'ancrage de la Durée"
L["Duration Color"] = "Couleur de la Durée"
L["Duration Font"] = "Police de Durée"
L["Duration in seconds for the Pull Timer quick action."] = "Durée en secondes pour l'action rapide de Minute de Pull."
L["Duration Offset X"] = "Décalage X de la Durée"
L["Duration Offset Y"] = "Décalage Y de la Durée"
L["Duration Outline"] = "Contour de la Durée"
L["Duration Position"] = "Position de la Durée"
L["Duration Scale"] = "Echelle de la Durée"
L["Duration Text"] = "Texte de Durée"
L["Duration Text Color"] = "Couleur de Texte de Durée"
L["Echo to Chat"] = "Echo dans le chat"
L["Edge Glow (All Sides)"] = "Lueur de Bord (Tous Côtés)"
L["Edit"] = "Modifier"
L["Edit Binding"] = "Editer le raccourci"
L["Edit Copy"] = "Editer la Copie"
L["Edit Layout Range"] = "Editer la portée de la disposition"
L["Edit Macro"] = "Editer la Macro"
L["Edit Settings"] = "Editer Paramètres"
L["Edit Steps"] = "Editer les étapes"
L["Editing"] = "Edition"
L["Editing:"] = "En cours d'édition :"
L["Editing: %s"] = "En cours d'édition : %s"
L["Effects"] = "Effets"
--[[Translation missing --]]
--[[ L["Ellipsis"] = "Ellipsis"--]] 
L["Ellipsis (...)"] = "Points de suspension (...)"
L["Enable"] = "Activer"
L["Enable (set to true)"] = "Activer (mettre à true)"
L["Enable AFK Icon"] = "Activer Icône ABS"
--[[Translation missing --]]
--[[ L["Enable Alert When Expiring"] = "Enable Alert When Expiring"--]] 
L["Enable Aura Designer"] = "Activer le concepteur d'aura"
--[[Translation missing --]]
--[[ L["Enable BG Carrier Icon"] = "Enable BG Carrier Icon"--]] 
L["Enable Binding Tooltips"] = "Activer Infobulles pour raccourcis"
L["Enable Boss Debuffs"] = "Activer Affaiblissements de boss"
L["Enable Buff Tooltips"] = "Activer les Infobulles d'améliorations"
L["Enable Buffs"] = "Activer Améliorations"
L["Enable Class Power Pips"] = "Activer Indicateurs de ressources de classe"
--[[Translation missing --]]
--[[ L["Enable Combat Icon"] = "Enable Combat Icon"--]] 
L["Enable Custom Sorting"] = "Activer Triage personnalisé"
L["Enable Dead Fade"] = "Activer fondu des morts"
L["Enable Debuff Tooltips"] = "Activer l'info-bulle des affaiblissements"
L["Enable Debug Logging"] = "Activer log de débogage"
L["Enable Defensive Icon"] = "Activer Icône Défensive"
L["Enable Defensive Icon Tooltips"] = "Activer Info-bulle Icône Déf."
L["Enable Dispel Overlay"] = "Activer superposition de Dissipation"
L["Enable Element-Specific Alpha"] = "Activer Opacité spécifique à l'élement"
--[[Translation missing --]]
--[[ L["Enable Expiring"] = "Enable Expiring"--]] 
L["Enable Expiring Indicators"] = "Activer indicateur d'Expiration"
L["Enable Frame Border Overlay"] = "Activer superposition de bordure cadre"
L["Enable Frame Tooltips"] = "Activer infobulles du Cadre"
L["Enable Group Labels"] = "Activer labels de Groupes"
L["Enable Heal Prediction"] = "Activer la prédiction de soins"
L["Enable Health Threshold Fade"] = "Activer l'Opacité au seuil de PV"
L["Enable Leader Icon"] = "Activer Icône du chef"
L["Enable Missing Buff Icon"] = "Activer Icône d'amélioration manquante"
--[[Translation missing --]]
--[[ L["Enable Missing Trigger"] = "Enable Missing Trigger"--]] 
--[[Translation missing --]]
--[[ L["Enable Nicknames"] = "Enable Nicknames"--]] 
L["Enable Offscreen Nameplates"] = "Activer les plaques On-Screen"
L["Enable Overlay"] = "Activer Superposition"
--[[Translation missing --]]
--[[ L["Enable Party Frames"] = "Enable Party Frames"--]] 
L["Enable Permanent Mover"] = "Activer l'ancre de déplacement permanente"
L["Enable Personal Targeted Spells"] = "Activer sorts ennemis vous ciblant"
L["Enable Pet Frames"] = "Activer le cadre du Familier"
L["Enable Phased Icon"] = "Activer Icône de Phasage"
L["Enable Raid Auto-Switching Layouts"] = "Activer la disposition Raid auto"
--[[Translation missing --]]
--[[ L["Enable Raid Frames"] = "Enable Raid Frames"--]] 
L["Enable Raid Role Icon"] = "Activer icône de rôle de raid"
L["Enable Raid Target Icon"] = "Activer Icône cible de raid"
L["Enable Ready Check Icon"] = "Activer icône de préparation"
L["Enable Resource Bar"] = "Activer Barre de ressources"
L["Enable Resurrection Icon"] = "Activer icône de Résurrection"
L["Enable Resurrection Icon Tooltips"] = "Activer Info-bulles Résurrection"
L["Enable Sound Alert"] = "Activer alerte sonore"
L["Enable Spec Auto-Switch"] = "Autoriser le changement selon la spécialisation."
L["Enable Status Text"] = "Activer Status Text"
L["Enable Summon Icon"] = "Activer Icônes d'Invocations"
--[[Translation missing --]]
--[[ L["Enable Target Marker Icon"] = "Enable Target Marker Icon"--]] 
L["Enable Targeted Spells"] = "Activer ciblages ciblés"
--[[Translation missing --]]
--[[ L["Enable Test Mode"] = "Enable Test Mode"--]] 
--[[Translation missing --]]
--[[ L["Enable Text Designer"] = "Enable Text Designer"--]] 
L["Enable the checkbox above to use"] = "Cochez pour utiliser les paramètres ci-haut."
L["Enable Vehicle Icon"] = "Activer icônes de véhicule"
L["enabled"] = "activé"
L["Enabled"] = "Activé"
--[[Translation missing --]]
--[[ L["Enabled filters are combined â buffs matching any selected filter will be shown."] = "Enabled filters are combined â buffs matching any selected filter will be shown."--]] 
--[[Translation missing --]]
--[[ L["Enabled filters are combined â debuffs matching any selected filter will be shown."] = "Enabled filters are combined â debuffs matching any selected filter will be shown."--]] 
L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = [=[Activé : Les joueurs sont organisés par groupes de raid (1-8).
Désactivé : Tous les joueurs dans une grille unique.]=]
L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = [=[Activé : Les joueurs sont organisés par groupes de raid (1-8).
Désactivé : Tous les joueurs dans une grille unique.]=]
--[[Translation missing --]]
--[[ L[ [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=] ] = [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=]--]] 
L["End"] = "Fin"
L["END"] = "FIN"
L["End (Right/Bottom)"] = "Fin (Droite/Bas)"
L["End of Group"] = "Fin du Groupe"
--[[Translation missing --]]
--[[ L["Ends with"] = "Ends with"--]] 
--[[Translation missing --]]
--[[ L["Ends with: matches any character whose name ends with this text."] = "Ends with: matches any character whose name ends with this text."--]] 
L["Energy"] = "Énergie"
L["Enter a layout name"] = "Entrer un nom de disposition"
L["Enter a profile name"] = "Entrer un nom de profil"
L["Enter a spell name above..."] = "Entrez le nom d'un sort ci-dessus..."
L["Enter any spell ID for range checking. Press Enter to apply. Leave empty to use dropdown selection."] = "Entrez un ID de sort pour la vérification de la portée. Appuyez sur Entrée. Laissez vide pour utiliser la liste."
L["Enter name for copy of '%s':"] = "Entrez le nom pour la copie de '%s' :"
L["Enter new name for '%s':"] = "Entrez le nouveau nom pour '%s' :"
L["Enter new profile name:"] = "Entrez le nouveau nom de profil :"
L["Enter WoW texture paths (file extensions are stripped automatically). Leave empty to use DF Icons as fallback."] = "Entrez les chemins des textures WoW (les extensions sont supprimées). Laissez vide pour les icônes DF."
L["Errors Only"] = "Erreurs uniquement"
L["Evoker"] = "Évocateur"
--[[Translation missing --]]
--[[ L["Exact name"] = "Exact name"--]] 
--[[Translation missing --]]
--[[ L["Exact: matches only this character. Add a realm as Name-Realm."] = "Exact: matches only this character. Add a realm as Name-Realm."--]] 
--[[Translation missing --]]
--[[ L["Exclude Self"] = "Exclude Self"--]] 
L["Exit Editing"] = "Quitter l'édition"
--[[Translation missing --]]
--[[ L["Expand sections to toggle features. Click label text to jump to its settings page."] = "Expand sections to toggle features. Click label text to jump to its settings page."--]] 
L["Expire Alert"] = "Alerte d'expiration"
L["Expiring"] = "Expirant"
L["Expiring Alpha"] = "Opacité d'expiration"
L["Expiring Alpha Override"] = "Opacité d'expiration (Ecrasement)"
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
L["Expiring Color"] = "Couleur d'expiration"
L["Expiring Color Override"] = "Couleur d'expiration (Ecrasement)"
--[[Translation missing --]]
--[[ L["Expiring Effects"] = "Expiring Effects"--]] 
--[[Translation missing --]]
--[[ L["Expiring Fill Color"] = "Expiring Fill Color"--]] 
L["Expiring Indicator"] = "Indicateur d'expiration"
L["Expiring indicator tracks the trigger with the least time remaining."] = "L'indicateur d'expiration suit le déclencheur avec le moins de temps restant."
L["Expiring indicator tracks the trigger with the most time remaining."] = "L'indicateur d'expiration suit le déclencheur avec le plus de temps restant."
L["Expiring Threshold (%)"] = "Seuil d'expiration (%)"
L["Expiring Threshold (seconds)"] = "Seuil d'expiration (secondes)"
L["Export"] = "Exporter"
L["Export failed. Please try again or check for errors."] = "L'export a échoué. Veuillez réessayer."
L["Export Settings"] = "Exporter les paramètres"
L["Export Wizard"] = "Assistant d'export"
L["External"] = "Externe"
L["External Defensives"] = "Défensifs externes"
--[[Translation missing --]]
--[[ L["Faction"] = "Faction"--]] 
L["Fade frames or elements when a unit's health is above the set threshold (e.g. 100% or 80%)."] = "Estompe les cadres si la vie de l'unité dépasse le seuil fixé (ex: 100% ou 80%)."
--[[Translation missing --]]
--[[ L["Fade Out Duration"] = "Fade Out Duration"--]] 
L["Fading"] = "Estompage"
--[[Translation missing --]]
--[[ L["Favourite"] = "Favourite"--]] 
--[[Translation missing --]]
--[[ L["FD"] = "FD"--]] 
L["Fill Color"] = "Couleur de remplissage"
L["Fill Direction"] = "Direction de remplissage"
L["Fill Pulsate"] = "Pulsation de remplissage"
L["Finish"] = "Terminer"
L["First question"] = "Première question"
L["First Unit"] = "Première unité"
L["Fixed at 20 players (Mythic)"] = "Fixé à 20 joueurs (Mythique)"
--[[Translation missing --]]
--[[ L["Flash"] = "Flash"--]] 
L["Flat Grid Settings"] = "Paramètres de grille"
L["Floating Bar"] = "Barre flottante"
L["Floating Bar Anchor"] = "Ancrage de la barre flottante"
L["Floating Bar Position"] = "Position de la barre flottante"
L["Focus"] = "Focalisation"
L["Font"] = "Police"
L["Font Outline"] = "Contour de police"
L["Font Settings"] = "Paramètre de police"
L["Font settings for icons displayed as text (Summon, Res, AFK, etc.)"] = "Options de police pour icônes au format texte (Invoc, Rés, ABS, etc.)"
L["Font Size"] = "Taille de la police"
--[[Translation missing --]]
--[[ L["Font used for this settings panel. Does not affect in-game frame text — use the Health Text, Name Text, and Status Text pages for those."] = "Font used for this settings panel. Does not affect in-game frame text — use the Health Text, Name Text, and Status Text pages for those."--]] 
L["For items/macros that need @cursor, @mouseover, etc. Consumes the keybind and prevents action bar use."] = "Pour les macros nécessitant @cursor, etc. Consomme le raccourci."
L["For nameplates & world units. %sDoes not work with action bar binds.%s"] = "Pour les barres d'info et unités monde. %sNe marche pas avec les barres d'action.%s"
--[[Translation missing --]]
--[[ L["Format"] = "Format"--]] 
L["Frame"] = "Cadre"
L["Frame Alpha"] = "Opacité du cadre"
L["Frame Alpha (Above Threshold)"] = "Opacité du cadre (Au-dessus du seuil)"
L["Frame Alpha (Out of Range)"] = "Opacité du cadre (Hors de portée)"
L["Frame Border Overlay"] = "Superposition de bordure du cadre"
--[[Translation missing --]]
--[[ L["Frame Count"] = "Frame Count"--]] 
L["Frame Display"] = "Affichage du cadre"
L["Frame Growth"] = "Croissance du cadre"
L["Frame Height"] = "Hauteur du cadre"
L["Frame Level"] = "Niveau du cadre"
L["Frame Level Offset"] = "Décalage du niveau du cadre"
--[[Translation missing --]]
--[[ L["Frame Modes"] = "Frame Modes"--]] 
L["Frame opacity when health is above the threshold."] = "Opacité du cadre si les PV dépassent le seuil."
L["Frame Padding"] = "Remplissage du cadre"
L["FRAME PREVIEW"] = "APERÇU DU CADRE"
L["Frame Scale"] = "Échelle du cadre"
L["Frame Size"] = "Taille du cadre"
L["Frame Spacing"] = "Espacement de cadre"
L["Frame Strata"] = "Couche du cadre"
--[[Translation missing --]]
--[[ L["Frame Style"] = "Frame Style"--]] 
L["Frame Tooltips"] = "Infobulles de cadre"
--[[Translation missing --]]
--[[ L["Frame Type"] = "Frame Type"--]] 
L["Frame Width"] = "Largeur de cadre"
L["FRAME-LEVEL EFFECTS"] = "EFFETS AU NIVEAU DU CADRE"
--[[Translation missing --]]
--[[ L["Frames & Layout"] = "Frames & Layout"--]] 
L["Frames centered on screen."] = "Cadres centrés sur l'écran."
L["Frames Grow From"] = "Orientation des cadres"
L["Frames locked."] = "Cadres verrouillés."
L["Frames unlocked. Drag to move, right-click to lock."] = "Cadres déverrouillés. Glissez pour déplacer, clic droit pour verrouiller."
L["Frames: %s"] = "Cadres : %s"
L[ [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=] ] = [=[L'addon FrameSort a été détecté. Activez-le pour permettre à FrameSort de contrôler l'ordre des cadres.

%sExpérimental:%s Cette fonctionnalité est nouvelle et peut ne pas fonctionner parfaitement dans tous les scénarios. Veuillez signaler tout problème.]=]
L[ [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=] ] = [=[L'addon FrameSort a été détecté. Activez-le pour permettre à FrameSort de contrôler l'ordre des cadres.

%sExpérimental:%s Cette fonctionnalité est nouvelle et peut ne pas fonctionner parfaitement dans tous les scénarios. Veuillez signaler tout problème.]=]
L["FrameSort Integration"] = "Intégration FrameSort"
--[[Translation missing --]]
--[[ L["Friendly Boss NPCs"] = "Friendly Boss NPCs"--]] 
L["Friendly Only"] = "Amical Uniquement"
--[[Translation missing --]]
--[[ L["Friends"] = "Friends"--]] 
--[[Translation missing --]]
--[[ L["Full"] = "Full"--]] 
--[[Translation missing --]]
--[[ L["Full customisation. Does not cover boss debuffs (private auras)."] = "Full customisation. Does not cover boss debuffs (private auras)."--]] 
L["Full Frame"] = "Cadre entier"
L["Fully Combat Safe: Frames will update normally during combat."] = "Sûr en combat : Les cadres se mettront à jour normalement."
L["Fury"] = "Fureur"
L["G1"] = "G1"
--[[Translation missing --]]
--[[ L["Gaining Aggro Text"] = "Gaining Aggro Text"--]] 
L["Game Default"] = "Par défaut"
L["Gap Between Pips"] = "Espace entre les points de ressources"
L["General"] = "Général"
L["General Import"] = "Importation générale"
L["Generate Export String"] = "Générer la chaîne d'export"
L["Gets its own independent border overlay. Multiple custom borders can be visible at the same time."] = "A sa propre superposition. Plusieurs bordures peuvent être visibles simultanément."
--[[Translation missing --]]
--[[ L["Ghost"] = "Ghost"--]] 
L["Global"] = "Global"
--[[Translation missing --]]
--[[ L["Global Defaults"] = "Global Defaults"--]] 
L["Global Font Settings"] = "Paramètres de police globaux"
L["Global Fonts"] = "Polices globales"
L["Global Keybind:"] = "Raccourci global :"
L["Glow"] = "Lueur"
L["Glow (ADD)"] = "Lueur (Ajout)"
L["Glow Alpha"] = "Opacité de la lueur"
L["Glow Color"] = "Couleur de lueur"
L["Glow Style"] = "Style de lueur"
L["Go Back"] = "Retourner"
L["Goes to: %s"] = "Va à : %s"
L["Gradient"] = "Dégradé"
L["Gradient Color Alpha"] = "Opacité couleur du dégradé"
--[[Translation missing --]]
--[[ L["Gradient Direction"] = "Gradient Direction"--]] 
--[[Translation missing --]]
--[[ L["Gradient End Colour"] = "Gradient End Colour"--]] 
L["Gradient Intensity"] = "Intensité du dégradé"
L["Gradient Opacity"] = "Opacité du dégradé"
L["Gradient Position"] = "Position du dégradé"
L["Gradient Size"] = "Taille du dégradé"
--[[Translation missing --]]
--[[ L["Gradient Start Colour"] = "Gradient Start Colour"--]] 
L["Grid"] = "Grille"
--[[Translation missing --]]
--[[ L["Grid Alignment"] = "Grid Alignment"--]] 
L["Grid Layout"] = "Disposition en grille"
--[[Translation missing --]]
--[[ L["Grid Size"] = "Grid Size"--]] 
L["Group"] = "Groupe"
L["Group 1"] = "Groupe 1"
--[[Translation missing --]]
--[[ L["Group Alignment"] = "Group Alignment"--]] 
L["Group Display Order"] = "Ordre d'affichage du groupe"
L["Group Labels"] = "Étiquettes de groupe"
L[ [=[Group labels are not available in Flat Grid layout.

Enable 'Use Group-Based Layout' in Frame settings
to use group labels.]=] ] = [=[Les étiquettes de groupe ne sont pas disponibles dans la disposition en grille unique.

Activez 'Utiliser la disposition basée sur les groupes' dans les paramètres des cadres d'unités
pour utiliser les étiquettes de groupe.]=]
L[ [=[Group labels are not available in Flat Grid layout.

Enable 'Use Group-Based Layout' in Frame settings
to use group labels.]=] ] = [=[Les étiquettes de groupe ne sont pas disponibles dans la disposition en grille unique.

Activez 'Utiliser la disposition basée sur les groupes' dans les paramètres des cadres d'unités
pour utiliser les étiquettes de groupe.]=]
L[ [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=] ] = [=[Les étiquettes de groupe ne sont disponibles que pour les cadres d'unités de raid.

Activez le mode Raid en utilisant le bouton d'activation en haut
des paramètres pour configurer les étiquettes de groupe.]=]
L[ [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=] ] = [=[Les étiquettes de groupe ne sont disponibles que pour les cadres d'unités de raid.

Activez le mode Raid en utilisant le bouton d'activation en haut
des paramètres pour configurer les étiquettes de groupe.]=]
L["Group Layout Settings"] = "Paramètres de disposition de groupes"
L["GROUP NAME"] = "NOM DU GROUPE"
--[[Translation missing --]]
--[[ L["Group Number"] = "Group Number"--]] 
L["Group Position"] = "Position du groupe"
L["Group Roster"] = "Liste des joueurs"
L["Group Settings"] = "Paramètres des groupes"
L["Group Spacing"] = "Espacement des groupes"
L["Group Visibility"] = "Visibilité des groupes"
L["Group X Offset"] = "Décalage X groupe"
L["Group Y Offset"] = "Décalage Y groupe"
L["Groups Grow From"] = "Les groupes croissent depuis"
L["Groups Per Column"] = "Groupes par colonne"
L["Groups Per Row"] = "Groupes par ligne"
L["Growth"] = "Croissance"
L["GROWTH"] = "CROISSANCE"
L["Growth Direction"] = "Direction de croissance"
L["GUI reset to default size, scale, and position."] = "UI réinitialisée (taille et position par défaut)."
L["Guided setup for configuring which buffs and debuffs appear on your frames."] = "Assistant pour pour configurer les auras sur vos cadres."
L["Guided setup for the frame border overlay that highlights boss debuffs."] = "Assistant pour la superposition de bordure (affaiblissements de boss)."
--[[Translation missing --]]
--[[ L["Guild"] = "Guild"--]] 
L["Handle Color"] = "Couleur de l'ancre"
L["Handle Height"] = "Hauteur de l'ancre"
L["Handle is invisible until you hover over it. Fades in and out smoothly."] = "L'ancre est invisible jusqu'au survol."
L["Handle Position"] = "Position de l'ancre"
L["Handle Width"] = "Largeur de l'ancre"
--[[Translation missing --]]
--[[ L["Has Aggro Text"] = "Has Aggro Text"--]] 
L[ [=[Having multiple click-casting addons enabled
may cause conflicts and unexpected behavior.

%sUse at your own risk!%s]=] ] = [=[Avoir plusieurs addons de click-casting activés
peut causer des conflits et des comportements inattendus.

%sÀ utiliser en connaissance de cause!%s]=]
L[ [=[Having multiple click-casting addons enabled
may cause conflicts and unexpected behavior.

%sUse at your own risk!%s]=] ] = [=[Avoir plusieurs addons de click-casting activés
peut causer des conflits et des comportements inattendus.

%sÀ utiliser en connaissance de cause!%s]=]
L["Having trouble with buffs or debuffs? Run the setup wizard for guided help."] = "Des problèmes avec les auras ? Lancez l'assistant."
L["Heal Absorb"] = "Absorption de soins"
--[[Translation missing --]]
--[[ L["Heal Absorb Amount"] = "Heal Absorb Amount"--]] 
L["Heal Prediction"] = "Prédiction de soins"
L["Heal Prediction Color"] = "Couleur de prédiction"
L["Healer"] = "Soigneur"
L["Healers"] = "Soigneurs"
L["Health"] = "Vie"
L["Health Bar"] = "Barre de vie"
L["Health Bar Alpha"] = "Opacité de la barre de vie"
L["Health Bar Color"] = "Couleur de la barre de vie"
L["Health Bar Texture"] = "Texture de la barre"
L["Health Deficit"] = "Déficit de vie"
L["Health Format"] = "Format de vie"
L["Health Gradient"] = "Dégradé de vie"
L["Health Text"] = "Texte de la vie"
L["Health Text Alpha"] = "Opacité du texte de vie"
L["Health Text Anchor"] = "Ancrage texte de vie"
L["Health Text Color"] = "Couleur texte de vie"
L["Health Threshold (%)"] = "Seuil de vie (%)"
L["Health Threshold Fading"] = "Estompage au seuil de vie"
L["Health X Offset"] = "Décalage X de vie"
L["Health Y Offset"] = "Décalage Y de vie"
L["Height"] = "Hauteur"
L["Height / Thickness"] = "Hauteur / Épaisseur"
L["Here's what we'll set up:"] = "Voici ce que nous allons régler :"
L["Hidden"] = "Caché"
L["Hide % Symbol"] = "Cacher le symbole %"
L["Hide Above (seconds)"] = "Cacher Au-dessus (secondes)"
L["Hide Above Threshold"] = "Cacher au-dessus du seuil"
--[[Translation missing --]]
--[[ L["Hide Auras"] = "Hide Auras"--]] 
L["Hide Blizzard Party Frames"] = "Masquer les cadres Blizzard de groupe"
L["Hide Blizzard Player Frame"] = "Masquer le cadre du joueur Blizzard"
L["Hide Blizzard Raid Frames"] = "Masquer les cadres de Raid Blizzard"
L["Hide buffs from the buff bar when they are already displayed by the Defensive Bar or Aura Designer."] = "Masquer les améliorations quand elles sont déjà visibles via le concepteur d'aura."
--[[Translation missing --]]
--[[ L["Hide Casts Targeting You"] = "Hide Casts Targeting You"--]] 
L["Hide Cooldown Swipe"] = "Masquer le lissage de temps de recharge"
--[[Translation missing --]]
--[[ L["Hide Drag Overlay"] = "Hide Drag Overlay"--]] 
L["Hide duplicate buffs"] = "Masquer les améliorations en double"
L["Hide Duration Above Threshold"] = "Masquer la durée pour >"
--[[Translation missing --]]
--[[ L["Hide from Main Frames"] = "Hide from Main Frames"--]] 
--[[Translation missing --]]
--[[ L["Hide from Main Frames Tooltip"] = "Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved."--]] 
L["Hide Icon (Text Only)"] = "Masquer l'icône (Texte uni.)"
L["Hide in Combat"] = "Masquer en combat"
--[[Translation missing --]]
--[[ L["Hide items when 0"] = "Hide items when 0"--]] 
--[[Translation missing --]]
--[[ L["Hide Legacy Text"] = "Hide Legacy Text"--]] 
--[[Translation missing --]]
--[[ L["Hide Mover"] = "Hide Mover"--]] 
--[[Translation missing --]]
--[[ L["Hide Out-of-Combat Casts"] = "Hide Out-of-Combat Casts"--]] 
L["Hide raid buffs from buff bar"] = "Cacher les auras de raid de la barre"
L["Hide Self from Party Frames"] = "Masquer le joueur dans le groupe"
L["Hide specific buffs and debuffs from your frames. Click a spell to toggle blacklisting. Blacklisted auras will not appear on buff bars or Aura Designer indicators."] = "Cacher des auras spécifiques des cadres. Cliquez sur un sort pour l'ajouter à la liste noire."
--[[Translation missing --]]
--[[ L["Hide Status Icons"] = "Hide Status Icons"--]] 
--[[Translation missing --]]
--[[ L["Hide the built-in name / health / status text on unit frames so only Text Designer elements render. Used while testing — turn off to restore your existing text widgets."] = "Hide the built-in name / health / status text on unit frames so only Text Designer elements render. Used while testing — turn off to restore your existing text widgets."--]] 
L["Hide Tooltip on Mouseover"] = "Masquer au survol"
--[[Translation missing --]]
--[[ L["Hide when 0"] = "Hide when 0"--]] 
--[[Translation missing --]]
--[[ L["Hides and unregisters all events on the default Blizzard party frames so they consume no performance."] = "Hides and unregisters all events on the default Blizzard party frames so they consume no performance."--]] 
--[[Translation missing --]]
--[[ L["Hides and unregisters all events on the default Blizzard raid frames so they consume no performance."] = "Hides and unregisters all events on the default Blizzard raid frames so they consume no performance."--]] 
L["Hides Blizzard frames but keeps them active for aura filtering."] = "Masque les cadres Blizzard mais les garde pour le filtrage."
L["Hides the default Blizzard player portrait and health bar."] = "Masque la barre de vie et le cadre par défaut du joueur."
L["Hides the handle during combat. If disabled, the handle changes color to indicate it is locked."] = "Masque l'ancre en combat."
L["High"] = "Élevé"
L["High Health (100%)"] = "Vie haute (100%)"
L["High Threat (Yellow)"] = "Menace haute (Jaune)"
L["Higher values render the bar above other elements. Frame border is at level 10."] = "Dessine la barre au dessus des autres. (Bordure = 10)."
L["Highest Threat (Orange)"] = "Menace Max. (Orange)"
L["Highlight"] = "Surbrillance"
L["Highlight Color"] = "Couleurs surbrillance"
L["Highlight Dispellable"] = "Surbrillance des dissipables"
L["Highlight for User"] = "Surbrillance pour user"
L["Highlight for user to configure"] = "Surbrillance pour que l'utilisateur configure"
L["Highlight Important Spells"] = "Surbrillance Sorts Importants"
L["Highlight Settings"] = "Paramètres surbrillance"
L["Highlight Settings (comma-separated dbKeys)"] = "Paramètres (clés séparées par virgule)"
L["Highlight Style"] = "Style de surbrillance"
--[[Translation missing --]]
--[[ L["Highlight the bar when the enemy is casting at you."] = "Highlight the bar when the enemy is casting at you."--]] 
L["Highlighted Units"] = "Unités en surbr."
L["Highlights"] = "Surbrillances"
L["Highlights: %s"] = "Surbrillances : %s"
--[[Translation missing --]]
--[[ L["Holy Bulwark and Sacred Weapon share the same aura signature and cannot be tracked separately. Both buffs will trigger this single indicator."] = "Holy Bulwark and Sacred Weapon share the same aura signature and cannot be tracked separately. Both buffs will trigger this single indicator."--]] 
L["Horizontal"] = "Horizontal"
L["Horizontal anchors lay pips left-to-right. Left/Right anchors stack pips vertically along the frame side."] = "Ancrages horizontaux de gauche à droite."
L["Horizontal Spacing"] = "Espacement horizontal"
L["Horizontal: Players stack vertically, groups grow left-to-right."] = "Horizontal : Joueurs empilés, groupes gauche/droite."
L["Hostile Only"] = "Hostile"
L["Hover Highlight"] = "Surbrill. au survol"
L["Hover Settings"] = "Paramètres survol"
L["How it works"] = "Comment ça marche"
L["How often to check range (seconds). Lower = more responsive but higher CPU. Default: 0.5s"] = "Fréquence vérification portée. (Déf: 0.5s)."
L["How would you like to configure the filters?"] = "Comment configurer les filtres ?"
L["HP"] = "PV"
--[[Translation missing --]]
--[[ L["HP Deficit"] = "HP Deficit"--]] 
--[[Translation missing --]]
--[[ L["HP Percent"] = "HP Percent"--]] 
L["Hunter"] = "Chasseur"
--[[Translation missing --]]
--[[ L["Hybrid"] = "Hybrid"--]] 
--[[Translation missing --]]
--[[ L["Hybrid Mode"] = "Hybrid Mode"--]] 
L["I understand, enable it"] = "J'ai compris, l'activer"
L["I, II, III..."] = "I, II, III..."
L["Icon"] = "Icône"
--[[Translation missing --]]
--[[ L["Icon Effects"] = "Icon Effects"--]] 
L["Icon Height"] = "Hauteur d'icône"
L["Icon Offset X"] = "Décalage X d'Icône"
L["Icon Offset Y"] = "Décalage Y d'Icône"
L["Icon Opacity"] = "Opacité d'icône"
L["Icon Position"] = "Position d'icône"
L["Icon Ratio"] = "Ratio d'icône"
L["Icon Size"] = "Taille d'icône"
L["Icon size, scale & border"] = "Taille, ratio & bord"
L["Icon Spacing"] = "Espacement icône"
L["Icon Style"] = "Style icône"
--[[Translation missing --]]
--[[ L["Icon Text Settings"] = "Icon Text Settings"--]] 
L["Icon Width"] = "Largeur icône"
L["Icons"] = "Icônes"
L["Icons Alpha"] = "Opacité des icônes"
L["Icons Per Row"] = "Icônes / Ligne"
--[[Translation missing --]]
--[[ L["Identity & Roster"] = "Identity & Roster"--]] 
L["Ignore"] = "Ignorer"
L["Ignore Full Health Fade"] = "Ignorer l'estomp. full PV"
L["Import"] = "Importer"
L["Import All"] = "Tout Importer"
L["Import All (%d)"] = "Tout Importer (%d)"
L["Import Buffs Tab Defaults"] = "Import. tab Défaut amél."
L["Import Click Casting Profile"] = "Importer profil Click-Cast"
--[[Translation missing --]]
--[[ L["Import Current Text Settings"] = "Import Current Text Settings"--]] 
L["Import failed"] = "Échec d'importation"
L["Import from Buffs Tab"] = "Importer du Tab d'Améliorations"
L["Import Selected"] = "Importer sélection"
L["Import Settings"] = "Importer paramètres"
L["Import String"] = "Importer chaîne"
L["Import Wizard"] = "Assistant d'import"
L["Import WoW Macros"] = "Importer Macros WoW"
L["Import your existing Buffs tab settings as defaults for all auras. Compatible settings will be applied automatically."] = "Importe vos paramètres du tab 'Améliorations'."
L["Import/Export"] = "Import/Export"
L["Important Spells"] = "Sorts Importants"
L["Important Spells Only"] = "Sorts Impr. Uniqu."
L["Imported Profile"] = "Profil importé"
L["Imported!"] = "Importé !"
L["In Combat Only"] = "Combat Uni."
L["In Direct mode, all active big and external defensives are shown per unit (not just one). Adjust max count and layout on the Defensive Icon page."] = "Affiche les CDs défensifs actifs par unité."
--[[Translation missing --]]
--[[ L["in Hybrid or Blizzard mode."] = "in Hybrid or Blizzard mode."--]] 
--[[Translation missing --]]
--[[ L["In Range Text"] = "In Range Text"--]] 
--[[Translation missing --]]
--[[ L["Incoming Heal"] = "Incoming Heal"--]] 
--[[Translation missing --]]
--[[ L["Incoming Heal From Me Only"] = "Incoming Heal From Me Only"--]] 
L["Incompatible Bindings"] = "Raccourcis inc."
L["Indicators"] = "Indicateurs"
--[[Translation missing --]]
--[[ L["Indicators & Icons"] = "Indicators & Icons"--]] 
L["INFERRED TRACKING"] = "SUIVI SOUS-ENTENDU"
L["Info (All)"] = "Infos"
L["Inherit (Frame)"] = "Hériter (Cadre)"
--[[Translation missing --]]
--[[ L["Inherit (Global)"] = "Inherit (Global)"--]] 
--[[Translation missing --]]
--[[ L["Inherited value: %s"] = "Inherited value: %s"--]] 
--[[Translation missing --]]
--[[ L["In-Range / OOR Text"] = "In-Range / OOR Text"--]] 
L["Insanity"] = "Folie"
L["Inset"] = "Encart"
L["Inside (Bottom)"] = "À l'intérieur (Bas)"
L["Inside (Top)"] = "À l'intérieur (Haut)"
L["Instanced / PvP"] = "Instance / JcJ"
L["Integration"] = "Intégration"
L["Integration (advanced):"] = "Intégration (avancé) :"
L["Integrations"] = "Intégrations"
L["Interrupt Settings"] = "Options d'Interruption"
--[[Translation missing --]]
--[[ L["Interrupt Text"] = "Interrupt Text"--]] 
--[[Translation missing --]]
--[[ L["Interrupted Flash Duration"] = "Interrupted Flash Duration"--]] 
L["Interrupted Visual"] = "Visuel d'interruption"
--[[Translation missing --]]
--[[ L["Interruptible Color"] = "Interruptible Color"--]] 
--[[Translation missing --]]
--[[ L["Interruptible First"] = "Interruptible First"--]] 
L["is secret-tracked"] = "est suivi secrètement."
--[[Translation missing --]]
--[[ L["item"] = "item"--]] 
--[[Translation missing --]]
--[[ L["items"] = "items"--]] 
L["Items"] = "Objets"
L["Join a raid group (2-5 players works best)"] = "Rejoignez un groupe (2-5 jrs)"
--[[Translation missing --]]
--[[ L["Just Reload"] = "Just Reload"--]] 
L["Keep Buffs"] = "Garder les Améliorations"
L["Keep when offline/left"] = "Garder si hors ligne/quitté"
--[[Translation missing --]]
--[[ L["Keep when offline/left Tooltip"] = "Players you add yourself (drag, the role buttons, or Add Offline Player) always stay pinned. This only affects members added automatically by role: leave it on to keep them after they go offline or leave the group, or off to drop them from the set."--]] 
--[[Translation missing --]]
--[[ L["Label (optional)"] = "Label (optional)"--]] 
L["Label Color"] = "Couleur Étiquette"
L["Label Format"] = "Format d'Étiquette"
L["Label Name"] = "Nom Étiquette"
L["Label Position"] = "Posit. Étiquette"
L["Label:"] = "Étiquette :"
--[[Translation missing --]]
--[[ L["Language"] = "Language"--]] 
L["Last Unit"] = "Dernière Unité"
--[[Translation missing --]]
--[[ L["Later"] = "Later"--]] 
L["Layout"] = "Disposition"
L["Layout (Direct Mode)"] = "Disposition (Mode Direct)"
L["Layout Direction"] = "Direction de la disposition"
L["Layout Group"] = "Groupe de disposition"
L["Layout Groups"] = "Groupes de disposition"
L["Layout Mode"] = "Mode de disposition"
L["Layout Name"] = "Nom de la disposition"
L["Layout:"] = "Disposition :"
L["Leader Icon"] = "Icône de chef"
L["Left"] = "Gauche"
L["Left Click"] = "Clic Gauche"
L["Left Edge"] = "Bord Gauche"
L["Left of Health Bar"] = "À gauche de la barre de vie"
L["Left of Owner"] = "À gauche du joueur"
L["Left of Party"] = "À gauche du groupe"
L["Left of Raid"] = "À gauche du raid"
L["Left to Right"] = "Gauche à droite"
L["Left-click to add/edit binding"] = "Clic-gauche lier"
L["Left-click: Bind"] = "Clic-gauche lier"
L["Let Masque Control Aura Borders"] = "Laisser Masque gérer les Bordures d'Auras"
L["Let me configure it myself"] = "Je le configure"
--[[Translation missing --]]
--[[ L["Level"] = "Level"--]] 
--[[Translation missing --]]
--[[ L["Limited Options"] = "Limited Options"--]] 
L["Line"] = "Ligne"
L["Link: %s"] = "Lié : %s"
L["Linked Settings"] = "Paramètres liés"
L["List"] = "Liste"
--[[Translation missing --]]
--[[ L["Live Log"] = "Live Log"--]] 
--[[Translation missing --]]
--[[ L["Live Testing"] = "Live Testing"--]] 
L["Loading..."] = "Chargement..."
L["LOADOUT ASSIGNMENTS"] = "ATTRIBUTIONS D'ENSEMBLE"
L["Loadout expects: %s"] = "Ensemble attendu : %s"
L["Lock"] = "Verrouiller"
L["Lock Frames"] = "Verrouiller Cadres"
L["Lock Position"] = "Verrouiller Posi."
--[[Translation missing --]]
--[[ L["Log entries: %d"] = "Log entries: %d"--]] 
L["Log Viewer"] = "Log"
--[[Translation missing --]]
--[[ L["Logged Categories"] = "Logged Categories"--]] 
L["Loop Interval (sec)"] = "Fréq (sec)"
L["Low"] = "Bas"
L["Low Health (0%)"] = "0%"
L["Lunar Power"] = "Puissance Astrale"
L["Macro Options:"] = "Options Macro :"
L["Macro Text:"] = "Texte Macro :"
L["Macros"] = "Macros"
--[[Translation missing --]]
--[[ L["Maelstrom"] = "Maelstrom"--]] 
L["Mage"] = "Mage"
L["Magic"] = "Magique"
L["Major defensive cooldowns like Divine Shield, Ice Block, or Barkskin."] = "CD Défensifs majeurs comme Bouclier Divin, Bloc de Glace, etc."
L["Make icons click-through for external click-casting addons. Not needed for DF built-in click-casting."] = "Rendre les icônes non-cliquables pour les addons externes de click-casting. Pas nécessaire pour le click-casting intégré de DF."
L["Makes this binding work everywhere, consuming the keybind."] = "Faire fonctionner ce raccourci partout, le rendant indisponible pour les autres addons."
L["Mana"] = "Mana"
L["Manage"] = "Gérer"
L["Manage Profiles"] = "Gérer les Profils"
L["Marching Ants"] = "Fourmis"
--[[Translation missing --]]
--[[ L["Mark nicknames"] = "Mark nicknames"--]] 
L["Mark of the Wild (Druid)"] = "Marque du Fauve"
--[[Translation missing --]]
--[[ L["Marker style"] = "Marker style"--]] 
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = [=[L'addon Masque n'est pas installé.

Masque permet de styliser les icônes de buffs/debuffs avec des textures personnalisées. Installez Masque depuis CurseForge pour activer.]=]
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = [=[L'addon Masque n'est pas installé.

Masque permet de styliser les icônes de buffs/debuffs avec des textures personnalisées. Installez Masque depuis CurseForge pour activer.]=]
L["Masque Integration"] = "Masque Intro."
--[[Translation missing --]]
--[[ L["Master"] = "Master"--]] 
--[[Translation missing --]]
--[[ L["Match"] = "Match"--]] 
L["Match Frame Height"] = "Ajust. Hauteur"
L["Match Frame Width"] = "Ajust. Largeur"
L["Match Health Bar Width/Height"] = "Ajust. PV"
L["Match Owner Height"] = "Ajust. Proprio H"
L["Match Owner Width"] = "Ajust. Proprio W"
L["Matched (not applied)"] = "Correspondance trouvée (non appliquée)"
--[[Translation missing --]]
--[[ L["Max Bars"] = "Max Bars"--]] 
L["Max Buffs"] = "Améliorations max"
L["Max Debuffs"] = "Affaiblissements max"
L["Max Health"] = "PV Max"
--[[Translation missing --]]
--[[ L["Max HP"] = "Max HP"--]] 
--[[Translation missing --]]
--[[ L["Max HP Reduction %"] = "Max HP Reduction %"--]] 
L["Max Icons"] = "Max Icônes"
L["Max Length (0=off)"] = "L. Max (0=off)"
L["Max Log Entries"] = "Entrées. Max"
L["Max Name Length"] = "L. Max Nom"
L["Max Slots"] = "Max"
--[[Translation missing --]]
--[[ L["Max Text Width"] = "Max Text Width"--]] 
L["Medium"] = "Moyen"
L["Medium Health (50%)"] = "50%"
L["Melee DPS"] = "DPS mêlée"
--[[Translation missing --]]
--[[ L["Members"] = "Members"--]] 
L["MEMBERS"] = "MEMBRES"
L["Min Stacks to Show"] = "Min. Piles avant affich."
--[[Translation missing --]]
--[[ L["Minimal"] = "Minimal"--]] 
--[[Translation missing --]]
--[[ L["Minimap"] = "Minimap"--]] 
L["Minimum Log Level"] = "Min. Niveau"
--[[Translation missing --]]
--[[ L["Missing Buff"] = "Missing Buff"--]] 
L["Missing Buff Alpha"] = "Opacité des buffs manquants"
L["Missing Buffs"] = "Amélio manquantes"
L["Missing Health"] = "Vie manquante"
L["Missing Health Alpha"] = "Opacité des PV manquants"
L["Missing Health Color"] = "Couleur des PV manquants"
L["Missing Health Only"] = "PV manquants uniquement"
L["Missing Health Texture"] = "Texture PV"
--[[Translation missing --]]
--[[ L["Missing Trigger"] = "Missing Trigger"--]] 
--[[Translation missing --]]
--[[ L["Mod"] = "Mod"--]] 
L["Mode"] = "Mode"
L["Modified"] = "Modifié"
L["Monk"] = "Moine"
L["Monochrome"] = "Monochrome"
--[[Translation missing --]]
--[[ L["Monochrome Outline"] = "Monochrome Outline"--]] 
--[[Translation missing --]]
--[[ L["Monochrome Thick Outline"] = "Monochrome Thick Outline"--]] 
L["Moves the glow to the opposite side (no HP side instead of max HP side)."] = "Déplace lueur sur l'autre extrem."
L["Multi Select"] = "Choix Multi"
--[[Translation missing --]]
--[[ L["Music"] = "Music"--]] 
--[[Translation missing --]]
--[[ L["My added"] = "My added"--]] 
L["My Group First"] = "MonGrp 1"
--[[Translation missing --]]
--[[ L["My Heals"] = "My Heals"--]] 
--[[Translation missing --]]
--[[ L["My Heals Color"] = "My Heals Color"--]] 
L["My Wizards"] = "Mes assistants"
L["Mythic"] = "Mythique"
L["Mythic has fixed range"] = "Mythique a un max fixe"
L["Name"] = "Nom"
L["Name Alpha"] = "Opacité"
L["Name already exists"] = "Ce nom existe déjà"
L["Name Anchor"] = "Ancre du nom"
L["Name Color"] = "Couleur du nom"
--[[Translation missing --]]
--[[ L["Name precedence"] = "Name precedence"--]] 
L["Name Text"] = "Texte du nom"
L["Name Text Alpha"] = "Opacité du nom"
L["Name Text Color"] = "Couleur du nom"
--[[Translation missing --]]
--[[ L["Name the duplicated preset:"] = "Name the duplicated preset:"--]] 
--[[Translation missing --]]
--[[ L["Name the new preset:"] = "Name the new preset:"--]] 
L["Name X Offset"] = "X"
L["Name Y Offset"] = "Y"
L["Name:"] = "Nom :"
--[[Translation missing --]]
--[[ L["Names on frames decided by"] = "Names on frames decided by"--]] 
--[[Translation missing --]]
--[[ L["Needs re-link"] = "Needs re-link"--]] 
L["New"] = "Nouveau"
L["New Binding"] = "Nouveau Raccourci"
L["New Feature: Frame Border Overlay"] = "Nouvelle fonctionnalité : Superposition de bordure"
L["New Option"] = "Nouvelle Option"
L["New question"] = "Nouvelle question"
--[[Translation missing --]]
--[[ L["Newest First"] = "Newest First"--]] 
L["Next"] = "Suivant"
--[[Translation missing --]]
--[[ L["Nickname"] = "Nickname"--]] 
--[[Translation missing --]]
--[[ L["Nicknames"] = "Nicknames"--]] 
L["No"] = "Non"
L["No %s effects configured."] = "Aucun effet de %s configuré."
L["No action selected"] = "Aucune action sélectionnée"
L["No auto-profile is currently active or being edited."] = "Aucun profil automatique n'est actif ou en cours d'édition."
--[[Translation missing --]]
--[[ L["No B.net friends found."] = "No B.net friends found."--]] 
--[[Translation missing --]]
--[[ L["No Boss Debuffs"] = "No Boss Debuffs"--]] 
L["no branch"] = "no branch"
L["No built-in wizards available yet. Check back after updates!"] = "Aucun assistant intégré disponible. Revenez plus tard !"
L["No changelog available."] = "Aucune note de mise à jour disponible."
--[[Translation missing --]]
--[[ L["No characters found."] = "No characters found."--]] 
L["No custom wizards yet. Click 'New Wizard' to create one!"] = "Aucun assistant personnalisé. Cliquez sur 'Nouvel assistant' pour en créer un !"
L["No data to export"] = "Aucune donnée à exporter"
L["No default profile set"] = "Aucun profil par défaut défini"
--[[Translation missing --]]
--[[ L["No dispel overlay is displayed."] = "No dispel overlay is displayed."--]] 
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = "Aucun effet configuré pour le moment. Cliquez sur '+ Ajouter un indicateur' pour commencer."
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = "Aucun effet configuré. Cliquez sur '+ Ajouter un indicateur' pour commencer."
--[[Translation missing --]]
--[[ L["No group members found."] = "No group members found."--]] 
--[[Translation missing --]]
--[[ L["No groups yet. Click '+ Add Group' to create one."] = "No groups yet. Click '+ Add Group' to create one."--]] 
L["No item equipped"] = "Aucun objet équipé"
--[[Translation missing --]]
--[[ L["No items yet"] = "No items yet"--]] 
L[ [=[No layout groups created yet.
Click '+ Create Group' to get started.]=] ] = "Aucun groupe de disposition créé. Cliquez sur '+ Créer un groupe' pour commencer."
L[ [=[No layout groups created yet.
Click '+ Create Group' to get started.]=] ] = "Aucun groupe de disposition créé. Cliquez sur '+ Créer un groupe' pour commencer."
L["No layout set. Using global settings."] = "Aucune disposition définie. Utilisation des paramètres globaux."
L["No loadout detected"] = "Aucun chargement détecté"
L["No macros match the current filter."] = "Aucune macro ne correspond au filtre actuel."
L[ [=[No macros yet.
Click '+ New' to create one or 'Import' to import from WoW.]=] ] = "Aucune macro. Cliquez sur '+ Nouveau' pour en créer une ou 'Importer' pour en importer depuis WoW."
L[ [=[No macros yet.
Click '+ New' to create one or 'Import' to import from WoW.]=] ] = "Aucune macro. Cliquez sur '+ Nouveau' pour en créer une ou 'Importer' pour en importer depuis WoW."
--[[Translation missing --]]
--[[ L["No matching text elements. Try a different filter or click '+ Add Text Element'."] = "No matching text elements. Try a different filter or click '+ Add Text Element'."--]] 
L["No members yet"] = "Pas encore de membres"
--[[Translation missing --]]
--[[ L["No nickname rules yet. Add one above."] = "No nickname rules yet. Add one above."--]] 
--[[Translation missing --]]
--[[ L["No nicknames received yet."] = "No nicknames received yet."--]] 
--[[Translation missing --]]
--[[ L["No override matching \"%s\" on layout \"%s\"."] = "No override matching \"%s\" on layout \"%s\"."--]] 
L["No saved position to reset to."] = "Aucune position enregistrée à réinitialiser."
L["No sound file selected. Choose a sound from the dropdown or enter a custom path."] = "Aucun fichier son sélectionné. Choisissez un son dans la liste déroulante ou entrez un chemin personnalisé."
L["No spells available for this class"] = "Aucun sort disponible pour cette classe"
--[[Translation missing --]]
--[[ L["No text elements yet. Click '+ Add Text Element' to create one."] = "No text elements yet. Click '+ Add Text Element' to create one."--]] 
L["No thanks"] = "Non merci"
L["No wizard selected. Go to 'My Wizards' tab to select or create a wizard first."] = "Aucun assistant sélectionné. Accédez à l'onglet « Mes assistants » pour sélectionner ou créer d'abord un assistant."
L["None"] = "Aucun"
L["None (no clamping)"] = "Aucun (pas de serrage)"
L["None / Physical"] = "Aucun / Physique"
L["None active (using global settings)"] = "Aucun actif (en utilisant les paramètres globaux)"
L["Normal (BLEND)"] = "Normal (MÉLANGE)"
--[[Translation missing --]]
--[[ L["Normal Dispels"] = "Normal Dispels"--]] 
--[[Translation missing --]]
--[[ L["Northern Sky Raid Tools can also show nicknames on DandersFrames frames. Choose which one decides the names shown here."] = "Northern Sky Raid Tools can also show nicknames on DandersFrames frames. Choose which one decides the names shown here."--]] 
--[[Translation missing --]]
--[[ L["Not Available on Raid Frames"] = "Not Available on Raid Frames"--]] 
L["Not Cancelable"] = "Non annulable"
L["Not in a raid group"] = "Pas dans un groupe de raid"
--[[Translation missing --]]
--[[ L["Not Now"] = "Not Now"--]] 
L["Not Set"] = "Non défini"
L["Note: Cmd + Left Click unavailable on Mac"] = "Remarque : Cmd + clic gauche indisponible sur Mac"
L["Note: Font sizes are not changed. Adjust sizes in each element's page."] = "Remarque : Les tailles de police ne sont pas modifiées. Ajustez les tailles dans la page de chaque élément."
--[[Translation missing --]]
--[[ L["Nothing is displayed for dispellable debuffs."] = "Nothing is displayed for dispellable debuffs."--]] 
L["Notice"] = "Avis"
--[[Translation missing --]]
--[[ L["Notifications"] = "Notifications"--]] 
--[[Translation missing --]]
--[[ L["Notify me when a newer version is available"] = "Notify me when a newer version is available"--]] 
L["Off"] = "Désactivé"
--[[Translation missing --]]
--[[ L["Off Mode"] = "Off Mode"--]] 
--[[Translation missing --]]
--[[ L["Offline"] = "Offline"--]] 
L["Offset X"] = "Décalage X"
L["Offset Y"] = "Décalage Y"
L["OK"] = "OK"
--[[Translation missing --]]
--[[ L["Oldest First"] = "Oldest First"--]] 
L["Only changed settings will be saved"] = "Seuls les paramètres modifiés seront enregistrés"
L["Only Dispellable Debuffs"] = "Uniquement les débuffs dispersables"
L["Only My Buffs"] = "Seulement mes buffs"
L["Only show buffs that you cast. Applies to all buff filters."] = "Affichez uniquement les buffs que vous lancez. S'applique à tous les filtres buff."
--[[Translation missing --]]
--[[ L["Only show casts from enemies that are in combat. Filters out idle mobs casting nearby."] = "Only show casts from enemies that are in combat. Filters out idle mobs casting nearby."--]] 
L["Only Show When Tanking"] = "Afficher uniquement lors du tanking"
L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = "Seule la disposition active peut être modifiée pendant l'exécution des dispositions automatiques."
L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = "Seule la disposition active peut être modifiée pendant l'exécution des dispositions automatiques."
--[[Translation missing --]]
--[[ L["Only the aura on the caster can be blacklisted. The aura on the target cannot be blacklisted due to Blizzard limitations."] = "Only the aura on the caster can be blacklisted. The aura on the target cannot be blacklisted due to Blizzard limitations."--]] 
L["OOC"] = "HDC"
--[[Translation missing --]]
--[[ L["OOR"] = "OOR"--]] 
--[[Translation missing --]]
--[[ L["Open Aura Blacklist"] = "Open Aura Blacklist"--]] 
L["Open Aura Designer"] = "Concepteur d'aura ouvert"
L["Open Cast History"] = "Historique de diffusion ouverte"
--[[Translation missing --]]
--[[ L["Open Edit Mode"] = "Open Edit Mode"--]] 
--[[Translation missing --]]
--[[ L["Open edit mode to preview the Blizzard dispel overlay."] = "Open edit mode to preview the Blizzard dispel overlay."--]] 
--[[Translation missing --]]
--[[ L["Open Personal Targeted Spells"] = "Open Personal Targeted Spells"--]] 
L["Open Settings"] = "Ouvrir Paramètres"
L["Open Settings Tab"] = "Ouvrir l'onglet Paramètres"
L["Open the Profiles tab to manage profiles"] = "Ouvrez l'onglet Profils pour gérer les profils"
L["Open Unit Menu"] = "Ouvrir le menu de l'unité"
L["Open World"] = "Monde ouvert"
L["Opens tab: %s"] = "Ouvre l'onglet : %s"
L["Option A"] = "Option A"
L["Option B"] = "Option B"
L["Options"] = "Options"
L["Options:    [S] = Link Setting    [->] = Branch    [x] = Delete"] = "Options : [S] = Paramètres de lien [->] = Branche [x] = Supprimer"
L["Or enter Icon ID:"] = "Ou entrez l'ID de l'icône :"
L["Orientation"] = "Orientation"
L["Other"] = "Autre"
L["Other (%d)"] = "Autre (%d)"
L["Other Frames"] = "Autres cadres"
--[[Translation missing --]]
--[[ L["Others' Heals"] = "Others' Heals"--]] 
--[[Translation missing --]]
--[[ L["Others' Heals Color"] = "Others' Heals Color"--]] 
--[[Translation missing --]]
--[[ L["Out of Combat"] = "Out of Combat"--]] 
L["Out of combat"] = "Hors combat"
L["Out of Combat Only"] = "Hors combat uniquement"
L["Out of Range"] = "Hors de portée"
--[[Translation missing --]]
--[[ L["Out of Range Text"] = "Out of Range Text"--]] 
L["Outline"] = "Contour"
--[[Translation missing --]]
--[[ L["Overlapping rule"] = "Overlapping rule"--]] 
L["Overlaps with \"%s\""] = "Chevauche avec \"%s\""
L["Overlaps with \"%s\" (%d-%d)"] = "Chevauche avec \"%s\" (%d-%d)"
--[[Translation missing --]]
--[[ L["Overlaps with rule(s) %s. For names they share, the rule higher in the list wins."] = "Overlaps with rule(s) %s. For names they share, the rule higher in the list wins."--]] 
L["Overlay (on health bar)"] = "Superposition (sur la barre de vie)"
--[[Translation missing --]]
--[[ L["Overlay Source"] = "Overlay Source"--]] 
--[[Translation missing --]]
--[[ L["Overridden"] = "Overridden"--]] 
L["Overridden by Auto Layout"] = "Remplacé par la mise en page automatique"
L["Overridden in this layout"] = "Remplacé dans cette mise en page"
--[[Translation missing --]]
--[[ L["Override Border"] = "Override Border"--]] 
L["Override Details"] = "Remplacer les détails"
--[[Translation missing --]]
--[[ L["Override the addon's display language. Auto follows your WoW client language. Translations are community-contributed and may be incomplete."] = "Override the addon's display language. Auto follows your WoW client language. Translations are community-contributed and may be incomplete."--]] 
--[[Translation missing --]]
--[[ L["Overriding inherited value"] = "Overriding inherited value"--]] 
L["Owner's Class Color"] = "Couleur de la classe du joueur"
--[[Translation missing --]]
--[[ L["Pain"] = "Pain"--]] 
L["Paladin"] = "Paladin"
--[[Translation missing --]]
--[[ L["Parentheses  (name)"] = "Parentheses  (name)"--]] 
L["Parse String"] = "Analyser la chaîne"
L["Party"] = "Groupe"
L["PARTY"] = "GROUPE"
L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = [=[Les paramètres du groupe et du raid %s sont synchronisés.
Cliquez pour arrêter la synchronisation.]=]
L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = [=[Les paramètres du groupe et du raid %s sont synchronisés.
Cliquez pour arrêter la synchronisation.]=]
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
L["Party to Raid"] = "Groupe au raid"
L["Party: %s"] = "Groupe : %s"
L["Paste a profile string to import:"] = "Collez une chaîne de profil à importer :"
L["Paste the wizard export string below:"] = "Collez la chaîne d'exportation de l'assistant ci-dessous :"
L["Pattern:"] = "Modèle:"
L["Per-aura overrides"] = "Remplacements par aura"
L["Percent"] = "Pour cent"
L["Percentage"] = "Pourcentage"
L["Permanent Mover"] = "Ancre de déplacement permanente"
L["Per-setting reset is not available for Aura Designer"] = "La réinitialisation par paramètre n'est pas disponible pour Aura Designer"
L["Persist (sec)"] = "Persister (sec)"
L["Personal Targeted"] = "Ciblé personnel"
L["Personal Targeted Spells"] = "Sorts ciblés personnels"
L["Pet Frame Settings"] = "Paramètres du cadre pour familiers"
L["Pet Frames"] = "Cadres pour familiers"
L["Pet frames are grouped together in a separate container."] = "Les cadres pour familiers sont regroupés dans un groupe séparé."
L["Pet frames are positioned relative to their owner's frame."] = "Les cadres des familiers sont positionnés par rapport au cadre de leur joueur."
L["Pet Spacing"] = "Espacement des familiers"
L["Phased"] = "Par étapes"
L["Phased Icon"] = "Icône de phase"
--[[Translation missing --]]
--[[ L["Pick a Text Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "Pick a Text Designer preset below for this layout. 'Inherit (Global)' follows your global one."--]] 
--[[Translation missing --]]
--[[ L["Pick an Aura Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "Pick an Aura Designer preset below for this layout. 'Inherit (Global)' follows your global one."--]] 
L["Picked setting: %s%s%s from tab %s%s%s"] = "Paramètre sélectionné : %s%s%s dans l'onglet %s%s%s"
--[[Translation missing --]]
--[[ L["Pinned"] = "Pinned"--]] 
--[[Translation missing --]]
--[[ L["pinned"] = "pinned"--]] 
--[[Translation missing --]]
--[[ L["Pinned %d"] = "Pinned %d"--]] 
L["Pinned Frames"] = "Cadres épinglés"
--[[Translation missing --]]
--[[ L["Pinned frames are a party/raid feature. Leave on to keep them hidden in arena and battlegrounds, where the constant unit churn can hurt performance. Applies to both party and raid pinned sets."] = "Pinned frames are a party/raid feature. Leave on to keep them hidden in arena and battlegrounds, where the constant unit churn can hurt performance. Applies to both party and raid pinned sets."--]] 
--[[Translation missing --]]
--[[ L["Pinned frames are based on your Party or Raid frames — choose which below. Change any setting to override it for these frames; use the reset button beside an overridden setting to revert it to the inherited value."] = "Pinned frames are based on your Party or Raid frames — choose which below. Change any setting to override it for these frames; use the reset button beside an overridden setting to revert it to the inherited value."--]] 
--[[Translation missing --]]
--[[ L["Pinned Units"] = "Pinned Units"--]] 
L["Pip Color"] = "Couleur des points de ressources"
L["Pip Height"] = "Hauteur des points de ressources"
L["Pixel-Perfect Scaling"] = "Mise à l'échelle parfaite au pixel près"
L["Place %s at %s"] = "Placer %s à %s"
L["Placed"] = "Mis"
L["PLACED ON FRAME"] = "PLACÉ SUR CADRE"
L["PLACEMENT"] = "PLACEMENT"
--[[Translation missing --]]
--[[ L["Play Once"] = "Play Once"--]] 
--[[Translation missing --]]
--[[ L["Player Dispellable"] = "Player Dispellable"--]] 
--[[Translation missing --]]
--[[ L["Player Frames"] = "Player Frames"--]] 
L["Player Range"] = "Portée des joueurs"
L["Players Grow From"] = "Les joueurs grandissent à partir de"
L["Players Per Column"] = "Joueurs par colonne"
L["Players Per Row"] = "Joueurs par rangée"
--[[Translation missing --]]
--[[ L["Players stack horizontally, groups grow top-to-bottom."] = "Players stack horizontally, groups grow top-to-bottom."--]] 
--[[Translation missing --]]
--[[ L["Players stack vertically, groups grow left-to-right."] = "Players stack vertically, groups grow left-to-right."--]] 
L["Please enter a profile name."] = "Veuillez saisir un nom de profil."
L["Please select an action!"] = "Veuillez sélectionner une action !"
L["Poison"] = "Poison"
L["Position"] = "Position"
L["Position & anchors"] = "Positionnement et ancrages"
L["Position managed by: %s"] = "Poste géré par : %s"
--[[Translation missing --]]
--[[ L["Position Overridden"] = "Position Overridden"--]] 
L["Position reset."] = "Réinitialisation de la position."
--[[Translation missing --]]
--[[ L["Power"] = "Power"--]] 
--[[Translation missing --]]
--[[ L["Power %"] = "Power %"--]] 
L["Power Bar Alpha"] = "Opacité de la barre de ressource"
--[[Translation missing --]]
--[[ L["Power Deficit"] = "Power Deficit"--]] 
--[[Translation missing --]]
--[[ L["Power Type"] = "Power Type"--]] 
--[[Translation missing --]]
--[[ L["Power Type String"] = "Power Type String"--]] 
L["Power Word: Fortitude (Priest)"] = "Mot de pouvoir : Courage (Prêtre)"
L["Pre-configure players before they join the group"] = "Préconfigurer les joueurs avant qu'ils rejoignent le groupe"
--[[Translation missing --]]
--[[ L["Prefix"] = "Prefix"--]] 
--[[Translation missing --]]
--[[ L["Preset:"] = "Preset:"--]] 
L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = [=[Appuyez sur n'importe quelle touche, bouton de souris ou molette
(avec modificateurs si désiré)]=]
L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = [=[Appuyez sur n'importe quelle touche, bouton de souris ou molette
(avec modificateurs si désiré)]=]
L["Press Ctrl+A to select all, then Ctrl+C to copy"] = "Appuyez sur Ctrl+A pour tout sélectionner, puis sur Ctrl+C pour copier"
L["Press Ctrl+C to copy, then Escape to close"] = "Appuyez sur Ctrl+C pour copier, puis sur Échap pour fermer"
L["Press key/click/scroll..."] = "Appuyez sur la touche/cliquez/faites défiler..."
L["Preview"] = "Aperçu"
--[[Translation missing --]]
--[[ L["Preview placeholder (visual mockup)"] = "Preview placeholder (visual mockup)"--]] 
L["Preview Scale"] = "Échelle d'aperçu"
L["Preview Sound"] = "Aperçu du son"
L["Preview:"] = "Aperçu :"
L["Priest"] = "Prêtre"
L["Priority"] = "Priorité"
L["Priority:"] = "Priorité:"
--[[Translation missing --]]
--[[ L["Private Aura Dispel Overlay"] = "Private Aura Dispel Overlay"--]] 
--[[Translation missing --]]
--[[ L["Private Aura Dispels"] = "Private Aura Dispels"--]] 
L["Private Aura Overlay Setup"] = "Configuration de la superposition d'aura privée"
--[[Translation missing --]]
--[[ L["Proc"] = "Proc"--]] 
--[[Translation missing --]]
--[[ L["Proc Start Flash"] = "Proc Start Flash"--]] 
L["Profile \"%s\" has no overrides."] = "Le profil \"%s\" n'a aucun remplacement."
L["Profile '%s' already exists."] = "Le profil '%s' existe déjà."
L["Profile Actions"] = "Actions de profil"
L["Profile imported successfully!"] = "Profil importé avec succès !"
L["Profile matched to loadout"] = "Profil adapté à l'ensemble"
L["Profile Name"] = "Nom du profil"
L["Profile not found"] = "Profil introuvable"
L["Profile Settings"] = "Paramètres du profil"
L["Profile:"] = "Profil:"
L["Profile: %s"] = "Profil : %s"
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[Profil : %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=]
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[Profil : %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=]
L["Profiles"] = "Profils"
L["Pull Timer"] = "Compte à rebours du pull"
L["Pull Timer Duration"] = "Durée du minuteur du Pull Timer"
L["Pulsate"] = "Palpiter"
--[[Translation missing --]]
--[[ L["Pulsate Backing Frame"] = "Pulsate Backing Frame"--]] 
L["Pulsate Border"] = "Pulsation de la bordure"
L["Pulse"] = "Impulsion"
L["Pulse Animation"] = "Animation par impulsions"
--[[Translation missing --]]
--[[ L["Puts an icon on the party member an enemy is about to hit, so you can react to incoming danger. It works by matching the enemy's target to your group by class, role, race, and sex."] = "Puts an icon on the party member an enemy is about to hit, so you can react to incoming danger. It works by matching the enemy's target to your group by class, role, race, and sex."--]] 
L["Question"] = "Question"
L["Question:"] = "Question:"
L["Quick Bind"] = "Liaison rapide"
L["Quick Bind Mode"] = "Mode de liaison rapide"
L["Quick Macro"] = "Macro rapide"
L["Quick Macro Builder"] = "Générateur de macros rapide"
--[[Translation missing --]]
--[[ L["QUICK PRESETS"] = "QUICK PRESETS"--]] 
L["Quick Switch CC Profile"] = "Changement rapide de profil de Click-Cast"
L["Quick Switch Profile"] = "Changement rapide de profil"
--[[Translation missing --]]
--[[ L["Race"] = "Race"--]] 
--[[Translation missing --]]
--[[ L["Race / Level / Faction"] = "Race / Level / Faction"--]] 
L["Rage"] = "Rage"
L["Raid"] = "Raid"
L["RAID"] = "RAID"
L["Raid Auto Layouts"] = "Dispositions automatiques de raid"
L["Raid Buffs"] = "Buffs de raid"
L["Raid Debuffs"] = "Affaiblissements de raid"
--[[Translation missing --]]
--[[ L["Raid frames are currently disabled. Changes here will apply after re-enabling Raid in the General tab and reloading."] = "Raid frames are currently disabled. Changes here will apply after re-enabling Raid in the General tab and reloading."--]] 
--[[Translation missing --]]
--[[ L["Raid frames are disabled. Enable them in General settings to use raid test mode."] = "Raid frames are disabled. Enable them in General settings to use raid test mode."--]] 
L["Raid frames centered."] = "Cadres de raid centrés."
L["Raid Group Labels"] = "Étiquettes de groupe de raid"
L["Raid In Combat"] = "Raid au combat"
L["Raid Layout Mode"] = "Mode de mise en page de raid"
--[[Translation missing --]]
--[[ L["Raid Position"] = "Raid Position"--]] 
L["Raid position reset."] = "Réinitialisation de la position du raid."
L["Raid Role (MT/MA)"] = "Rôle de raid (MT/MA)"
L["Raid Role Icon (MT/MA)"] = "Icône de rôle de raid (MT/MA)"
L["Raid Target Icon"] = "Icône de cible de raid"
L["Raid to Party"] = "Raid vers groupe"
--[[Translation missing --]]
--[[ L["Raid/Party"] = "Raid/Party"--]] 
L["Raid: %s"] = "Raid : %s"
L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = [=[Raid: La disposition de groupe trie à l'intérieur de chaque groupe.
La disposition en grille trie tous les joueurs ensemble.]=]
L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = [=[Raid: La disposition de groupe trie à l'intérieur de chaque groupe.
La disposition en grille trie tous les joueurs ensemble.]=]
L["Raids"] = "Raids"
L["Raids, battlegrounds (1-40)"] = "Raids, champs de bataille (1-40)"
--[[Translation missing --]]
--[[ L["Raise strata or frame level if the overlay is hidden by frame text on short/wide frames."] = "Raise strata or frame level if the overlay is hidden by frame text on short/wide frames."--]] 
--[[Translation missing --]]
--[[ L["Raise to HIGH if boss debuff icons render behind the frame on small icon sizes."] = "Raise to HIGH if boss debuff icons render behind the frame on small icon sizes."--]] 
L["Range Check Interval"] = "Intervalle de vérification de la portée"
L["Range Check Spell"] = "Sort de vérification de portée"
L["Ranged DPS"] = "DPS à distance"
L["Ready Check"] = "Préparation"
L["Ready Check Icon"] = "Icône de préparation"
L["Ready to copy"] = "Prêt à copier"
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
L["Recovered %d raid settings from interrupted auto layout editing session."] = "%d paramètres de raid récupérés suite à une session d'édition automatique de mise en page interrompue."
--[[Translation missing --]]
--[[ L["Reduced Max Health"] = "Reduced Max Health"--]] 
L["Refresh"] = "Rafraîchir"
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
L["Reload UI"] = "Recharger IU"
L["Remove all bindings from the current profile."] = "Supprimez toutes les liaisons du profil actuel."
L["Remove Offline"] = "Supprimer hors ligne"
--[[Translation missing --]]
--[[ L["Remove this pinned set? Its members and settings will be lost."] = "Remove this pinned set? Its members and settings will be lost."--]] 
L["Removes all Aura Designer overrides from this auto layout, restoring it to match your global profile."] = "Supprime tous les remplacements d'Aura Designer de cette disposition automatique, en la restaurant pour qu'elle corresponde à votre profil global."
L["Removes your player frame from the DandersFrames party display."] = "Supprime le cadre de votre joueur de l'affichage du groupe DandersFrames."
L["Rename"] = "Rebaptiser"
--[[Translation missing --]]
--[[ L["Rename preset:"] = "Rename preset:"--]] 
--[[Translation missing --]]
--[[ L["Rendering"] = "Rendering"--]] 
--[[Translation missing --]]
--[[ L["Renders text with signed-distance-field smoothing for sharper edges at any size. Applies to None and Outline styles only (not Monochrome, Thick, or Shadow)."] = "Renders text with signed-distance-field smoothing for sharper edges at any size. Applies to None and Outline styles only (not Monochrome, Thick, or Shadow)."--]] 
L["Replace"] = "Remplacer"
L["Replace Blizzard's color picker with the DandersFrames color picker for this addon."] = "Remplacez le sélecteur de couleurs de Blizzard par le sélecteur de couleurs DandersFrames pour cet addon."
L["Replace Buffs"] = "Remplacer les buffs"
--[[Translation missing --]]
--[[ L["Request"] = "Request"--]] 
L["Res + Mass"] = "Rés + Masse"
L["Res + Mass + Combat"] = "Rés + Masse + Combat"
L["Reset"] = "Réinitialiser"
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
L["Reset All Aura Configs"] = "Réinitialiser toutes les configurations Aura"
L[ [=[Reset all Aura Designer settings in this auto layout to match your global profile?

This cannot be undone.]=] ] = [=[Réinitialiser tous les paramètres du Concepteur d'auras de cette mise en page automatique pour qu'ils correspondent à votre profil global ?

Cette action ne peut pas être annulée.]=]
L[ [=[Reset all Aura Designer settings in this auto layout to match your global profile?

This cannot be undone.]=] ] = [=[Réinitialiser tous les paramètres du Concepteur d'auras de cette mise en page automatique pour qu'ils correspondent à votre profil global ?

Cette action ne peut pas être annulée.]=]
L[ [=[Reset all bindings to defaults?

This will set:
• Left Click = Target Unit
• Right Click = Open Menu

%sThis cannot be undone.%s]=] ] = [=[Réinitialiser tous les raccourcis aux valeurs par défaut ?

Ceci définira :
• Clic gauche = Cibler l'unité
• Clic droit = Ouvrir le menu

%sCette action ne peut pas être annulée.%s]=]
L[ [=[Reset all bindings to defaults?

This will set:
• Left Click = Target Unit
• Right Click = Open Menu

%sThis cannot be undone.%s]=] ] = [=[Réinitialiser tous les raccourcis aux valeurs par défaut ?

Ceci définira :
• Clic gauche = Cibler l'unité
• Clic droit = Ouvrir le menu

%sCette action ne peut pas être annulée.%s]=]
L["Reset All to Default"] = "Réinitialiser tout par défaut"
L["Reset Aura Designer to Global"] = "Réinitialiser Aura Designer sur Global"
--[[Translation missing --]]
--[[ L["Reset Border to Inherited"] = "Reset Border to Inherited"--]] 
--[[Translation missing --]]
--[[ L["Reset Colors to Default"] = "Reset Colors to Default"--]] 
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[Réinitialiser le profil actuel aux valeurs par défaut ?
Cela réinitialisera les paramètres du groupe ET du raid.]=]
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[Réinitialiser le profil actuel aux valeurs par défaut ?
Cela réinitialisera les paramètres du groupe ET du raid.]=]
--[[Translation missing --]]
--[[ L["Reset Page"] = "Reset Page"--]] 
L["Reset Position"] = "Réinitialiser la position"
--[[Translation missing --]]
--[[ L["Reset Position to Global"] = "Reset Position to Global"--]] 
L["Reset Profile to Defaults"] = "Réinitialiser le profil aux valeurs par défaut"
L["Reset to Defaults"] = "Réinitialiser aux valeurs par défaut"
L["Reset to Global"] = "Réinitialiser à Global"
L["Reset to Global Order"] = "Réinitialiser à l'ordre global"
--[[Translation missing --]]
--[[ L["Reset to inherited value"] = "Reset to inherited value"--]] 
--[[Translation missing --]]
--[[ L["Reset: %s"] = "Reset: %s"--]] 
L["Resource Bar"] = "Barre de ressources"
L["Resource Bar Settings"] = "Paramètres de la barre de ressources"
L["Resource Colors"] = "Couleurs des ressources"
L["Rested Indicator"] = "Indicateur de repos"
L["Resurrection"] = "Résurrection"
L["Resurrection Icon"] = "Icône de résurrection"
L["Resurrection Icon Tooltips"] = "Info-bulles de l'icône de résurrection"
L["Reverse Fill"] = "Remplissage inversé"
L["Reverse Fill Direction"] = "Sens de remplissage inversé"
L["Reverse Order"] = "Ordre inversé"
L["Reverse Overlay Fill"] = "Remplissage par superposition inversée"
L["Reverse Position"] = "Position inversée"
L["Right"] = "Droite"
L["Right Click"] = "Clic droit"
L["Right Edge"] = "Bord droit"
--[[Translation missing --]]
--[[ L["Right Edge is not available in the Blizzard API."] = "Right Edge is not available in the Blizzard API."--]] 
L["Right of Health Bar"] = "À droite de la barre de vie"
L["Right of Owner"] = "À droite du joueur"
L["Right of Party"] = "À droite du groupe"
L["Right of Raid"] = "À droite du raid"
L["Right to Left"] = "De droite à gauche"
L["Right-click"] = "Clic droit"
L["Right-click: Edit/View"] = "Clic droit : Modifier/Afficher"
--[[Translation missing --]]
--[[ L["Ripple"] = "Ripple"--]] 
L["Rogue"] = "Voleur"
--[[Translation missing --]]
--[[ L["Role"] = "Role"--]] 
--[[Translation missing --]]
--[[ L["Role Colors"] = "Role Colors"--]] 
L["Role Icon"] = "Icône de rôle"
L["Role Priority"] = "Priorité de rôle"
L["Row Spacing"] = "Espacement des rangées"
L["Rows"] = "Lignes"
L["Rows Grow From"] = "Les lignes s'agrandissent à partir de"
--[[Translation missing --]]
--[[ L["Rule #%d (%s) is higher in the list and already matches these names, so this rule never applies. Move it above #%d to use it."] = "Rule #%d (%s) is higher in the list and already matches these names, so this rule never applies. Move it above #%d to use it."--]] 
--[[Translation missing --]]
--[[ L["Rules are checked top to bottom — the first one that matches a name wins. Drag a row by its grip to change priority."] = "Rules are checked top to bottom — the first one that matches a name wins. Drag a row by its grip to change priority."--]] 
L["Run"] = "Courir"
L["Run Overlay Setup Wizard"] = "Exécuter l'assistant de configuration de superposition"
L["Run Script"] = "Exécuter le script"
L["Run Setup Wizard"] = "Exécuter l'assistant d'installation"
L["Runic Power"] = "Pouvoir runique"
L["Runtime"] = "Durée d'exécution"
L["Save"] = "Sauvegarder"
L["Save & Close"] = "Enregistrer et fermer"
L["Save Changes"] = "Enregistrer les modifications"
--[[Translation missing --]]
--[[ L["Saved nicknames"] = "Saved nicknames"--]] 
L["Scale"] = "Échelle"
L["Script Runner"] = "Exécuteur de script"
L["Search fonts..."] = "Rechercher des polices..."
L["Search sounds..."] = "Rechercher des sons..."
L["Search spells..."] = "Rechercher des sorts..."
L["Search textures..."] = "Rechercher des textures..."
L["Search..."] = "Recherche..."
L["Seconds"] = "Secondes"
L["See Also:"] = "Voir aussi :"
--[[Translation missing --]]
--[[ L["Segment Reveal"] = "Segment Reveal"--]] 
L["Select a destination"] = "Sélectionnez une destination"
L["Select a spell"] = "Sélectionnez un sort"
L["Select a step to edit"] = "Sélectionnez une étape à modifier"
L["Select All Text"] = "Sélectionner tout le texte"
L["Select any tab"] = "Sélectionnez n'importe quel onglet"
L["Select Class"] = "Sélectionnez une classe"
L["Select indicator..."] = "Sélectionnez l'indicateur..."
L["Select or create a wizard"] = "Sélectionner ou créer un assistant"
L["Select trigger for %s"] = "Sélectionnez le déclencheur pour %s"
L["Select which spell to use for range checking. Auto will use your spec's default healing/friendly spell."] = "Sélectionnez le sort à utiliser pour la vérification de la portée. Auto utilisera le sort de guérison/ami par défaut de votre spécialisation."
L["Select..."] = "Sélectionner..."
L["Selected: %d"] = "Sélectionné : %d"
L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = "La sélection d'une option désactivera les autre(s) addon(s) et rechargera votre interface."
L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = "La sélection d'une option désactivera les autre(s) addon(s) et rechargera votre interface."
--[[Translation missing --]]
--[[ L["Selection"] = "Selection"--]] 
L["Selection Highlight"] = "Surbrillance de la sélection"
L["Selection Settings"] = "Paramètres de sélection"
L["Self Position"] = "Position personnelle"
--[[Translation missing --]]
--[[ L["Self-Target Color"] = "Self-Target Color"--]] 
L["Separate Melee & Ranged DPS"] = "DPS séparés (Mêlée / Distance)"
L["Separate Pet Group"] = "Groupe des familiers séparé"
--[[Translation missing --]]
--[[ L["Separator"] = "Separator"--]] 
L["Set a font and outline style, then click Apply to update ALL text elements."] = "Définissez une police et un style de contour, puis cliquez sur Appliquer pour mettre à jour TOUS les éléments de texte."
L[ [=[Setting: %s
Current value: %s

Enter the value to set, or highlight for the user.]=] ] = [=[Paramètre : %s
Valeur actuelle : %s

Entrez la valeur à définir, ou mettez en surbrillance pour l'utilisateur.]=]
L[ [=[Setting: %s
Current value: %s

What should happen when '%s' is selected?]=] ] = [=[Paramètre : %s
Valeur actuelle : %s

Que doit-il se passer lorsque '%s' est sélectionné ?]=]
L[ [=[Setting: %s
Current value: %s

Enter the value to set, or highlight for the user.]=] ] = [=[Paramètre : %s
Valeur actuelle : %s

Entrez la valeur à définir, ou mettez en surbrillance pour l'utilisateur.]=]
L[ [=[Setting: %s
Current value: %s

What should happen when '%s' is selected?]=] ] = [=[Paramètre : %s
Valeur actuelle : %s

Que doit-il se passer lorsque '%s' est sélectionné ?]=]
L["Settings"] = "Paramètres"
--[[Translation missing --]]
--[[ L["Settings Font"] = "Settings Font"--]] 
--[[Translation missing --]]
--[[ L["Settings Font Outline"] = "Settings Font Outline"--]] 
--[[Translation missing --]]
--[[ L["Settings on this page apply globally — changes persist across both the Party and Raid sections."] = "Settings on this page apply globally — changes persist across both the Party and Raid sections."--]] 
--[[Translation missing --]]
--[[ L["Settings Panel Appearance"] = "Settings Panel Appearance"--]] 
L["Settings to Apply"] = "Paramètres à appliquer"
--[[Translation missing --]]
--[[ L["Setup"] = "Setup"--]] 
L["Setup Wizards"] = "Assistants de configuration"
L["Shadow"] = "Ombre"
L["Shadow Color"] = "Couleur de l'ombre"
--[[Translation missing --]]
--[[ L["Shadow Colour"] = "Shadow Colour"--]] 
--[[Translation missing --]]
--[[ L["Shadow offset and colour are controlled in General > Global Fonts."] = "Shadow offset and colour are controlled in General > Global Fonts."--]] 
--[[Translation missing --]]
--[[ L["Shadow Offset X"] = "Shadow Offset X"--]] 
--[[Translation missing --]]
--[[ L["Shadow Offset Y"] = "Shadow Offset Y"--]] 
L["Shadow Settings"] = "Paramètres d'ombre"
L["Shadow settings are controlled in General > Global Fonts."] = "Les paramètres d'ombre sont contrôlés dans Général > Polices globales."
--[[Translation missing --]]
--[[ L["Shadow Size"] = "Shadow Size"--]] 
L["Shadow X Offset"] = "Décalage ombre X"
L["Shadow Y Offset"] = "Décalage ombre Y"
L["Shaman"] = "Chaman"
--[[Translation missing --]]
--[[ L["Share now"] = "Share now"--]] 
--[[Translation missing --]]
--[[ L["Share via"] = "Share via"--]] 
L["Shared"] = "Commun"
L["Shared Border"] = "Bordure partagée"
--[[Translation missing --]]
--[[ L["Sharing & Sync"] = "Sharing & Sync"--]] 
--[[Translation missing --]]
--[[ L["Shields & Heals"] = "Shields & Heals"--]] 
L["Shift+Left Click"] = "Maj+Clic gauche"
L["Shift+Right Click"] = "Maj+Clic droit"
--[[Translation missing --]]
--[[ L["Shortest Remaining"] = "Shortest Remaining"--]] 
--[[Translation missing --]]
--[[ L["Show"] = "Show"--]] 
L["Show a pulsing yellow glow around the frame."] = "Affichez une lueur jaune pulsée autour du cadre."
L["Show All Roles Out of Combat"] = "Afficher tous les rôles hors combat"
--[[Translation missing --]]
--[[ L["Show Arrow Prefix"] = "Show Arrow Prefix"--]] 
--[[Translation missing --]]
--[[ L["Show Arrow Suffix"] = "Show Arrow Suffix"--]] 
L["Show as Text"] = "Afficher sous forme de texte"
--[[Translation missing --]]
--[[ L["Show Auras"] = "Show Auras"--]] 
L["Show Background"] = "Afficher l'arrière-plan"
L["Show Border"] = "Afficher la bordure"
L["Show Buffs"] = "Afficher les améliorations"
L["Show Cooldown Swipe"] = "Afficher le balayage du temps de recharge"
L["Show Debuffs"] = "Afficher les affaiblissements"
L["Show Dispel Icon"] = "Afficher l'icône de dissipation"
L["Show DPS"] = "Afficher le DPS"
L["Show Duration"] = "Afficher la durée"
L["Show Duration Numbers"] = "Afficher les numéros de durée"
L["Show Duration Text"] = "Afficher le texte de durée"
L["Show every buff with no filtering."] = "Affichez tous les buffs sans filtrage."
L["Show every debuff with no filtering."] = "Afficher chaque débuff sans filtrage."
L["Show Expiring Border"] = "Afficher la bordure expirante"
L["Show Expiring Tint"] = "Afficher la teinte expirée"
L["Show for Roles"] = "Afficher pour les rôles"
L["Show Frame Border"] = "Afficher la bordure du cadre"
L["Show Gradient"] = "Afficher le dégradé"
L["Show Group Label"] = "Afficher l'étiquette du groupe"
L["Show Healer"] = "Afficher le guérisseur"
--[[Translation missing --]]
--[[ L["Show Heals From"] = "Show Heals From"--]] 
L["Show health bars for player and party/raid member pets, anchored to their owner's frame. Pet frames hide when owner dies."] = "Afficher les barres de vie des joueurs et des familiers des membres du groupe/raid, ancrées au cadre du joueur. Les cadres des familiers se cachent lorsque le joueur meurt."
L["Show Health Percentage"] = "Afficher le pourcentage de vie"
--[[Translation missing --]]
--[[ L["Show Icon"] = "Show Icon"--]] 
L["Show in content types:"] = "Afficher dans les types de contenu :"
L["Show in Solo Mode"] = "Afficher en mode Solo"
L["Show Interrupted Visual"] = "Afficher le visuel d'interruption"
L["Show Label"] = "Afficher l'étiquette"
L["Show LFG Eye for Cross-Instance"] = "Afficher LFG Eye pour plusieurs instances"
L["Show Main Assist"] = "Afficher l'assistance principale"
L["Show Main Tank"] = "Afficher le réservoir principal"
L["Show Minimap Button"] = "Afficher le bouton de la mini-carte"
L["Show On Current Health Only"] = "Afficher uniquement sur la vie actuelle"
L["Show on Hover Only"] = "Afficher au survol uniquement"
--[[Translation missing --]]
--[[ L["Show only friendly boss units that can be healed"] = "Show only friendly boss units that can be healed"--]] 
L["Show Overheal"] = "Afficher les soins excédentaires"
L["Show Overlay For"] = "Afficher la superposition pour"
L["Show Overshield Glow"] = "Afficher la lueur du bouclier supérieur"
L["Show Party/Raid Side Menu"] = "Afficher le menu latéral Groupe/Raid"
--[[Translation missing --]]
--[[ L["Show Pets"] = "Show Pets"--]] 
L["Show rested indicators when in a rested area (inn, city)."] = "Afficher les indicateurs de repos lorsque vous vous trouvez dans une zone de repos (auberge, ville)."
L["Show Shadow"] = "Afficher l'ombre"
--[[Translation missing --]]
--[[ L["Show Spell Name"] = "Show Spell Name"--]] 
L["Show Stacks"] = "Afficher les piles"
L["Show Tank"] = "Afficher le réservoir"
--[[Translation missing --]]
--[[ L["Show Target Name"] = "Show Target Name"--]] 
L["Show the animated ZZZ icon on the player frame."] = "Afficher l'icône ZZZ animée sur le cadre du lecteur."
L["Show the DF color picker when any addon opens a color picker."] = "Afficher le sélecteur de couleurs de DF lorsqu'un module complémentaire ouvre un sélecteur de couleurs."
L["Show Timer"] = "Afficher la minuterie"
--[[Translation missing --]]
--[[ L["Show Untargeted Casts"] = "Show Untargeted Casts"--]] 
L["Show When Missing"] = "Afficher en cas d'absence"
L["Show X Mark"] = "Afficher la marque X"
L["Show:"] = "Montrer:"
L["Shows a border ring around the entire frame when a boss debuff is active."] = "Affiche un anneau de bordure autour de tout le cadre lorsqu'un débuff de boss est actif."
L["Shows a colored border/glow when a dispellable debuff is present."] = "Affiche une bordure/lueur colorée lorsqu'un débuff dispersable est présent."
L["Shows a glow at max health when absorb exceeds the clamp limit."] = "Affiche une lueur lorsque les PV sont au max et que l'absorption dépasse la limite."
L["Shows an icon when an enemy is casting a spell targeting a party/raid member."] = "Affiche une icône lorsqu'un ennemi lance un sort ciblant un membre du groupe/raid."
L["Shows an icon when party members have a defensive cooldown active (Pain Suppression, Ironbark, etc.)."] = "Affiche une icône lorsque les membres du groupe ont un sort de protection actif (Suppression de la douleur, Écorce de fer, etc.)."
--[[Translation missing --]]
--[[ L["Shows crossed swords on a party/raid member who is in combat."] = "Shows crossed swords on a party/raid member who is in combat."--]] 
L["Shows effects that reduce incoming healing (like Necrotic stacks)."] = "Affiche les effets qui réduisent les soins reçus (comme les cumuls nécrotiques)."
L["Shows icon when party members are missing raid buffs."] = "Affiche l'icône lorsque les membres du groupe manquent de buffs de raid."
L["Shows incoming targeted spells on YOU in the center of your screen."] = "Affiche les sorts vous ciblant au centre de votre écran."
--[[Translation missing --]]
--[[ L["Shows on a friendly party/raid member carrying a battleground objective (flag, orb). Only active inside battlegrounds."] = "Shows on a friendly party/raid member carrying a battleground objective (flag, orb). Only active inside battlegrounds."--]] 
--[[Translation missing --]]
--[[ L["Shows the ping wheel & party management menu when Blizzard frames are disabled."] = "Shows the ping wheel & party management menu when Blizzard frames are disabled."--]] 
L["Shows the ping wheel & party management menu."] = "Affiche la roue de ping et le menu de gestion des groupes."
--[[Translation missing --]]
--[[ L["Sides Axis"] = "Sides Axis"--]] 
--[[Translation missing --]]
--[[ L["Sides Only"] = "Sides Only"--]] 
L["Single Select"] = "Sélection unique"
L["Size"] = "Taille"
L["Size & Orientation"] = "Taille et orientation"
L["Size & Spacing"] = "Taille et espacement"
L["Skip for now"] = "Passer pour l'instant"
L["Skyfury (Shaman)"] = "Furieciel (Chaman)"
L["Smart Res:"] = "Résolution intelligente :"
L["Smart Resurrection"] = "Résurrection intelligente"
L["Smooth Bar Animation"] = "Animation de barre fluide"
--[[Translation missing --]]
--[[ L["Snap to Grid"] = "Snap to Grid"--]] 
L["Snaps sizes and borders to exact pixels for crisp rendering."] = "Aligne les tailles et les bordures aux pixels exacts pour un rendu net."
--[[Translation missing --]]
--[[ L["Solid"] = "Solid"--]] 
L["Solid (BLEND)"] = "Solide (MÉLANGE)"
L["Solid Border"] = "Bordure solide"
L["Solo Mode"] = "Mode Solo"
L["Solo mode %s"] = "Mode solo %s"
L["Solo Mode: Show your player frame when not in a group."] = "Mode Solo : affichez le cadre de votre joueur lorsqu'il n'est pas en groupe."
L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = [=[Certains raccourcis utilisent des sorts qui ne sont pas disponibles
pour votre classe ou spécialisation actuelle.]=]
L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = [=[Certains raccourcis utilisent des sorts qui ne sont pas disponibles
pour votre classe ou spécialisation actuelle.]=]
L["Sort by Class (within role)"] = "Trier par classe (au sein du rôle)"
L["Sort Order"] = "Ordre de tri"
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = [=[Trier les membres du groupe par rôle, classe et nom.

Ordre de tri : Joueur > Rôle > Classe > Nom]=]
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = [=[Trier les membres du groupe par rôle, classe et nom.

Ordre de tri : Joueur > Rôle > Classe > Nom]=]
L["Sorted with Group"] = "Trié par groupe"
L["Sorting"] = "Tri"
L["Sound"] = "Son"
L["Sound Alert"] = "Alerte sonore"
L["Sound Alerts"] = "Alertes sonores"
--[[Translation missing --]]
--[[ L["Sound alerts only work when you are in a group."] = "Sound alerts only work when you are in a group."--]] 
--[[Translation missing --]]
--[[ L["Sound Channel"] = "Sound Channel"--]] 
--[[Translation missing --]]
--[[ L["Sound Effects"] = "Sound Effects"--]] 
L["Sound file could not be played: %s"] = "Le fichier son n'a pas pu être lu : %s"
--[[Translation missing --]]
--[[ L["Source"] = "Source"--]] 
L["Source Mode"] = "Mode source"
L["Spacing"] = "Espacement"
L["Spacing X"] = "Espacement X"
L["Spacing Y"] = "Espacement Y"
L["Spark"] = "Lueur"
L["Spec Default"] = "Spécialisation par défaut"
L["Spec:"] = "Spécialisation :"
L["Specialization data not available."] = "Données de spécialisation non disponibles."
--[[Translation missing --]]
--[[ L["Spell Name"] = "Spell Name"--]] 
L["Spell:"] = "Épeler:"
L["Spells"] = "Sorts"
L["Spells flagged as important by Blizzard."] = "Sorts signalés comme importants par Blizzard."
--[[Translation missing --]]
--[[ L["Split (Mine + Others)"] = "Split (Mine + Others)"--]] 
L["Square"] = "Carré"
L["Stack Anchor"] = "Ancre de pile"
L["Stack Count"] = "Compteur de pile"
L["Stack Font"] = "Police de pile"
L["Stack Minimum"] = "Minimum de pile"
L["Stack Offset X"] = "Décalage de pile X"
L["Stack Offset Y"] = "Décalage de pile Y"
L["Stack Outline"] = "Aperçu de la pile"
L["Stack Scale"] = "Échelle de pile"
L["Stack Text"] = "Texte de pile"
L["Stack Text Color"] = "Couleur du texte de la pile"
--[[Translation missing --]]
--[[ L["Standalone"] = "Standalone"--]] 
L["Standard Buffs are also visible on frames."] = "Les buffs standards sont également visibles sur les cadres d'unités."
L["START"] = "COMMENCER"
L["Start"] = "Commencer"
L["Start (Left/Top)"] = "Début (Gauche/Haut)"
L["Start = Left/Top, End = Right/Bottom depending on direction."] = "Début = Gauche/Haut, Fin = Droite/Bas selon la direction."
L["Start Delay (sec)"] = "Délai de démarrage (sec)"
L["Start of Group"] = "Début du groupe"
L[ [=[Start: Above/left of groups.
Center: Middle of the group.
End: Below/right of groups.]=] ] = [=[Début : au-dessus/à gauche des groupes.
Centre : au milieu du groupe.
Fin : en dessous/à droite des groupes.]=]
L[ [=[Start: Above/left of groups.
Center: Middle of the group.
End: Below/right of groups.]=] ] = [=[Début : au-dessus/à gauche des groupes.
Centre : au milieu du groupe.
Fin : en dessous/à droite des groupes.]=]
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
L["Status Icon Text Settings"] = "Paramètres de texte de l'icône d'état"
L["Status Text"] = "Texte d'état"
L["Status Text (Dead/Offline)"] = "Texte d'état (mort/hors ligne)"
L["Status Text Alpha"] = "Opacité du texte d'état"
L["Step %d of %d"] = "Étape %d sur %d"
L["Step 1: Click here with desired key combo"] = "Étape 1 : Cliquez ici avec la combinaison de touches souhaitée"
L["Step 2: Select Action"] = "Étape 2 : Sélectionnez une action"
L["Step 3: Combat Condition (optional)"] = "Étape 3 : Condition de combat (facultatif)"
L["Step Editor"] = "Éditeur d'étapes"
L["Step ID"] = "ID d'étape"
L["Steps"] = "Mesures"
L["Style"] = "Style"
--[[Translation missing --]]
--[[ L["Suffix"] = "Suffix"--]] 
L["Summary"] = "Résumé"
L["Summary Step"] = "Étape récapitulative"
L["Summon"] = "Convoquer"
L["Summon Icon"] = "Icône d'invocation"
L["Switched to profile: %s"] = "Basculé vers le profil : %s"
--[[Translation missing --]]
--[[ L["Symbiotic Relationship"] = "Symbiotic Relationship"--]] 
L["Sync"] = "Synchroniser"
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[Synchroniser les paramètres de %s ?

Ceci copiera les paramètres actuels de %s vers %s et les maintiendra synchronisés.]=]
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[Synchroniser les paramètres de %s ?

Ceci copiera les paramètres actuels de %s vers %s et les maintiendra synchronisés.]=]
L["Sync from WoW"] = "Synchronisation depuis WoW"
L["Sync with %s"] = "Synchroniser avec %s"
L["Sync: %s"] = "Synchronisation : %s"
L["Synced with %s"] = "Synchronisé avec %s"
L["Synced: %s"] = "Synchronisé : %s"
L["Tank"] = "Tank"
L["Tanking (Red)"] = "Tanking (rouge)"
--[[Translation missing --]]
--[[ L["Tanking Text"] = "Tanking Text"--]] 
L["Tanks"] = "Tanks"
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
L["Target Type:"] = "Type de cible :"
L["Target Unit"] = "Unité cible"
--[[Translation missing --]]
--[[ L["Target unit when click-casting"] = "Target unit when click-casting"--]] 
--[[Translation missing --]]
--[[ L["Targeted List"] = "Targeted List"--]] 
--[[Translation missing --]]
--[[ L["Targeted List is a Party-only feature. Switch to Party mode to configure."] = "Targeted List is a Party-only feature. Switch to Party mode to configure."--]] 
L["Targeted Spell Alpha"] = "Opacité du sort ciblé"
L["Targeted Spell Click-Through"] = "Clic sur un sort ciblé"
L["Targeted Spells"] = "Sorts ciblés"
L["Targeted Spells (on frames)"] = "Sorts ciblés (sur les cadres d'unités)"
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
L["Targeting Fallback:"] = "Ciblage de secours :"
L["Targeting: %s"] = "Ciblage : %s"
L["Test"] = "Test"
--[[Translation missing --]]
--[[ L["Test Count"] = "Test Count"--]] 
L["Test Mode"] = "Mode test"
L["Test mode disabled."] = "Mode test désactivé."
L["Test mode enabled."] = "Mode test activé."
L["Test mode ended — entering combat."] = "Le mode test est terminé – entrée en combat."
L["Test Mode: %s"] = "Mode test : %s"
L["Text"] = "Texte"
--[[Translation missing --]]
--[[ L["Text Alpha"] = "Text Alpha"--]] 
L["Text Color"] = "Couleur du texte"
L["Text Colors:"] = "Couleurs du texte :"
--[[Translation missing --]]
--[[ L["Text Designer"] = "Text Designer"--]] 
--[[Translation missing --]]
--[[ L["Text Designer is disabled"] = "Text Designer is disabled"--]] 
--[[Translation missing --]]
--[[ L["Text Designer Preset"] = "Text Designer Preset"--]] 
--[[Translation missing --]]
--[[ L["Text Elements"] = "Text Elements"--]] 
L["Text Format"] = "Format du texte"
--[[Translation missing --]]
--[[ L["Text Group"] = "Text Group"--]] 
--[[Translation missing --]]
--[[ L["Text Groups"] = "Text Groups"--]] 
--[[Translation missing --]]
--[[ L["Text Position"] = "Text Position"--]] 
L["Text Scale"] = "Échelle du texte"
--[[Translation missing --]]
--[[ L["Texts"] = "Texts"--]] 
L["Texture"] = "Texture"
L["Texture & Colors"] = "Textures et couleurs"
L["The first image shows the overlay border active on a frame. The second shows the standard boss debuff icon only."] = "La première image montre la bordure de superposition active sur un cadre. La seconde affiche uniquement l’icône de débuff de boss standard."
L[ [=[The frame border overlay is rendered entirely by Blizzard and has some visual quirks that cannot be fixed:

%sOrange borders%s will appear for boss debuffs that are %snot dispellable%s. Only dispellable debuffs show the standard coloured border.

Floating %sstack count text%s may appear on the frame, separate from the icon.

The overlay is not a perfect solution and may look rough in some encounters. Enable at your own risk.]=] ] = [=[La bordure de superposition est entièrement gérée par Blizzard et présente des particularités visuelles qui ne peuvent pas être corrigées :

Des %sOrange borders%s apparaîtront pour les débuffs de boss qui ne sont pas %snot dispellable%s. Seuls les débuffs supprimables affichent la bordure colorée standard.

Du texte de %sstack count text%s peut apparaître sur le cadre, séparé de l'icône.

La superposition n'est pas une solution parfaite et peut sembler imparfaite dans certains combats. Activez en connaissance de cause.]=]
L[ [=[The frame border overlay is rendered entirely by Blizzard and has some visual quirks that cannot be fixed:

%sOrange borders%s will appear for boss debuffs that are %snot dispellable%s. Only dispellable debuffs show the standard coloured border.

Floating %sstack count text%s may appear on the frame, separate from the icon.

The overlay is not a perfect solution and may look rough in some encounters. Enable at your own risk.]=] ] = [=[La bordure de superposition est entièrement gérée par Blizzard et présente des particularités visuelles qui ne peuvent pas être corrigées :

Des %sOrange borders%s apparaîtront pour les débuffs de boss qui ne sont pas %snot dispellable%s. Seuls les débuffs supprimables affichent la bordure colorée standard.

Du texte de %sstack count text%s peut apparaître sur le cadre, séparé de l'icône.

La superposition n'est pas une solution parfaite et peut sembler imparfaite dans certains combats. Activez en connaissance de cause.]=]
--[[Translation missing --]]
--[[ L[ [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=] ] = [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=]--]] 
--[[Translation missing --]]
--[[ L["These defaults apply to all text elements that haven't been individually customized."] = "These defaults apply to all text elements that haven't been individually customized."--]] 
L["These settings apply when using 'Shadow' outline style. Use larger offsets for more dramatic shadows."] = "Ces paramètres s'appliquent lors de l'utilisation du style de contour « Ombre ». Utilisez des décalages plus grands pour des ombres plus imposantes."
L["Thick Outline"] = "Contour épais"
L["Thickness"] = "Épaisseur"
--[[Translation missing --]]
--[[ L["This allows normal clicking on unit frames to select targets while traveling."] = "This allows normal clicking on unit frames to select targets while traveling."--]] 
--[[Translation missing --]]
--[[ L["This Battle.net friend could not be matched after an update. Remove this rule and add them again."] = "This Battle.net friend could not be matched after an update. Remove this rule and add them again."--]] 
L[ [=[This feature adds a border around the entire unit frame when private aura boss debuffs are active.

Important: The border will appear for ALL boss debuffs, not just dispellable ones. Non-dispellable debuffs show a solid border.

The appearance of the border is controlled by Blizzard and cannot be customised — only the size can be adjusted.

Would you like to set up this feature now?]=] ] = [=[Cette fonctionnalité ajoute une bordure autour de l'ensemble du cadre d'unité lorsque des débuffs de boss privés sont actifs.

Important: La bordure apparaîtra pour TOUS les débuffs de boss, pas seulement ceux qui peuvent être supprimés. Les débuffs non supprimables affichent une bordure solide.

L'apparence de la bordure est contrôlée par Blizzard et ne peut pas être personnalisée — seule la taille peut être ajustée.

Voulez-vous configurer cette fonctionnalité maintenant ?]=]
L[ [=[This feature adds a border around the entire unit frame when private aura boss debuffs are active.

Important: The border will appear for ALL boss debuffs, not just dispellable ones. Non-dispellable debuffs show a solid border.

The appearance of the border is controlled by Blizzard and cannot be customised — only the size can be adjusted.

Would you like to set up this feature now?]=] ] = [=[Cette fonctionnalité ajoute une bordure autour de l'ensemble du cadre d'unité lorsque des débuffs de boss privés sont actifs.

Important: La bordure apparaîtra pour TOUS les débuffs de boss, pas seulement ceux qui peuvent être supprimés. Les débuffs non supprimables affichent une bordure solide.

L'apparence de la bordure est contrôlée par Blizzard et ne peut pas être personnalisée — seule la taille peut être ajustée.

Voulez-vous configurer cette fonctionnalité maintenant ?]=]
--[[Translation missing --]]
--[[ L["This includes druid flight form, but not ground mounts."] = "This includes druid flight form, but not ground mounts."--]] 
--[[Translation missing --]]
--[[ L["This is a curated list selected by Blizzard. Additional spells cannot be added as these are the only spells Blizzard has allowed. If more are permitted in the future, they will be added to this list."] = "This is a curated list selected by Blizzard. Additional spells cannot be added as these are the only spells Blizzard has allowed. If more are permitted in the future, they will be added to this list."--]] 
--[[Translation missing --]]
--[[ L["This only changes who controls names on DandersFrames frames - you can change it later in Nicknames settings."] = "This only changes who controls names on DandersFrames frames - you can change it later in Nicknames settings."--]] 
L["this option"] = "cette option"
--[[Translation missing --]]
--[[ L["This overlay is rendered by Blizzard and has limited customisation. It is separate from the DandersFrames overlay above."] = "This overlay is rendered by Blizzard and has limited customisation. It is separate from the DandersFrames overlay above."--]] 
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[Ce profil a été créé pour %s%s%s.
Certains raccourcis peuvent ne pas être compatibles avec %s%s%s.]=]
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[Ce profil a été créé pour %s%s%s.
Certains raccourcis peuvent ne pas être compatibles avec %s%s%s.]=]
L["This setting differs from the global profile value. Click the reset button to revert."] = "Ce paramètre diffère de la valeur du profil global. Cliquez sur le bouton de réinitialisation pour revenir en arrière."
L["This setting is being overridden by the active auto layout profile. To change it, edit the profile in the Auto Layouts tab."] = "Ce paramètre est remplacé par le profil de mise en page automatique actif. Pour le modifier, modifiez le profil dans l'onglet Mises en page automatiques."
L["This step automatically shows a review of all the user's answers. It's always the last step."] = "Cette étape affiche automatiquement un examen de toutes les réponses de l'utilisateur. C'est toujours la dernière étape."
L["This warning will not appear again after confirming."] = "Cet avertissement n'apparaîtra plus après confirmation."
--[[Translation missing --]]
--[[ L["This will clear all of your custom blacklist toggles."] = "This will clear all of your custom blacklist toggles."--]] 
--[[Translation missing --]]
--[[ L["Threat %"] = "Threat %"--]] 
--[[Translation missing --]]
--[[ L["Threat & Range"] = "Threat & Range"--]] 
L["Threat Colors"] = "Couleurs des menaces"
--[[Translation missing --]]
--[[ L["Threat on Current Target"] = "Threat on Current Target"--]] 
L["Threshold Mode"] = "Mode seuil"
L["Time Remaining"] = "Temps restant"
L["Timing"] = "Timing"
L["Tint"] = "Teinte"
L["Tint Color"] = "Couleur de teinte"
--[[Translation missing --]]
--[[ L["Tint Entire Bar"] = "Tint Entire Bar"--]] 
L["Tint Opacity"] = "Opacité de la teinte"
--[[Translation missing --]]
--[[ L["To blacklist specific auras, see the Aura Blacklist tab."] = "To blacklist specific auras, see the Aura Blacklist tab."--]] 
L[ [=[to customise
this profile's settings]=] ] = [=[pour personnaliser
les paramètres de ce profil]=]
L[ [=[to customise
this profile's settings]=] ] = [=[pour personnaliser
les paramètres de ce profil]=]
L["To fix the ElvUI compatibility issue:"] = "Pour résoudre le problème de compatibilité ElvUI :"
L["To reposition: Unlock frames (/df unlock) and drag the mover."] = "Pour repositionner : Déverrouillez les images (/df unlock) et faites glisser le déménageur."
L["Toggle Solo Mode"] = "Activer/désactiver le mode solo"
L["Toggle Test Mode"] = "Activer/désactiver le mode test"
--[[Translation missing --]]
--[[ L["Too many to show here."] = "Too many to show here."--]] 
L["Tooltips"] = "Info-bulles"
L["Top"] = "Haut"
L["Top Edge"] = "Bord supérieur"
L["Top Left"] = "Haut Gauche"
L["Top Right"] = "Haut Droite"
L["Top to Bottom"] = "De haut en bas"
L["Total:"] = "Total:"
L["Track Highest Duration"] = "Suivre la durée la plus élevée"
L["Track Lowest Duration"] = "Suivre la durée la plus basse"
L["Trigger"] = "Déclenchement"
L["Trigger Mode"] = "Mode de déclenchement"
L["TRIGGERED BY"] = "DÉCLENCHÉ PAR"
L["Truncate Mode"] = "Mode Tronquer"
L["Truncation"] = "Troncature"
L["Type"] = "Taper"
L["Type /dfarena again to disable"] = "Tapez à nouveau /dfarena pour désactiver"
L["Type:"] = "Taper:"
L["UI Scale:"] = "Échelle de l'interface utilisateur :"
--[[Translation missing --]]
--[[ L["Unchecked categories are not logged at all. Disable noisy categories before reproducing a bug to keep the buffer focused."] = "Unchecked categories are not logged at all. Disable noisy categories before reproducing a bug to keep the buffer focused."--]] 
--[[Translation missing --]]
--[[ L["Uninterruptible Color"] = "Uninterruptible Color"--]] 
L["Unit Frame"] = "Cadre de l'unité"
L["Unit Frame Sorting"] = "Tri des cadres d'unités"
L["Unit Selection"] = "Sélection d'unité"
L["Units at or above this health percent are faded."] = "Les unités égales ou supérieures à ce pourcentage de vie sont estompées."
L["Units Per Row"] = "Unités par ligne"
L["Unknown"] = "Inconnu"
L["Unknown error"] = "Erreur inconnue"
L["Unlock"] = "Déverrouiller"
L["Unlock Frames"] = "Déverrouiller les cadres d'unités"
L["Unnamed"] = "Anonyme"
L["Up"] = "En haut"
--[[Translation missing --]]
--[[ L["Usage: /df clearoverride <key|prefix|all>  (see /df overrides for keys)"] = "Usage: /df clearoverride <key|prefix|all>  (see /df overrides for keys)"--]] 
L["Use"] = "Utiliser"
L["USE"] = "UTILISER"
L["Use %s"] = "Utiliser %s"
--[[Translation missing --]]
--[[ L["Use %s nicknames"] = "Use %s nicknames"--]] 
L["Use /df overrides for full details in chat"] = "Utilisez les remplacements /df pour tous les détails dans le chat"
--[[Translation missing --]]
--[[ L["Use /df overrides for the full list — active layout, or Edit one to inspect it."] = "Use /df overrides for the full list — active layout, or Edit one to inspect it."--]] 
L["Use Class Color"] = "Utiliser la couleur de la classe"
L["Use Current (%s)"] = "Utiliser le courant (%s)"
L["Use Current Value"] = "Utiliser la valeur actuelle"
L["Use Custom Colors"] = "Utiliser des couleurs personnalisées"
L["Use Custom Pip Color"] = "Utiliser une couleur des points de ressources personnalisée"
L["Use DandersFrames"] = "Utiliser DandersFrames"
L["Use DF Color Picker"] = "Utiliser le sélecteur de couleurs de DF"
L["Use DF Color Picker for All Addons"] = "Utilisez le sélecteur de couleurs de DF pour tous les modules complémentaires"
L["Use FrameSort Addon"] = "Utiliser le module complémentaire FrameSort"
L["Use Group-Based Layout"] = "Utiliser la mise en page basée sur un groupe"
L["Use recommended defaults"] = "Utiliser les valeurs par défaut recommandées"
--[[Translation missing --]]
--[[ L["Use Role Color"] = "Use Role Color"--]] 
L["Use Seconds Instead of Percent"] = "Utilisez des secondes au lieu du pourcentage"
--[[Translation missing --]]
--[[ L["Use the + button above to add your first element."] = "Use the + button above to add your first element."--]] 
L["Uses a single border per frame. Highest priority wins."] = "Utilise une seule bordure par image. La priorité la plus élevée gagne."
L["Uses cast tracking to identify spells WoW marks as secret. Only tracks your own casts."] = "Utilise le suivi de lancement pour identifier les sorts que WoW marque comme secrets. Ne suit que vos propres lancers."
L["Uses party frame settings/position"] = "Utilise les paramètres/position du cadre de groupe"
L["Using highest duration trigger"] = "Utilisation du déclencheur de durée la plus élevée"
L["Using lowest duration trigger"] = "Utilisation du déclencheur de durée la plus basse"
L["Using spec default"] = "Utilisation des spécifications par défaut"
L["v%s loaded. Type %s/df%s for settings, %s/df resetgui%s if window is offscreen."] = "v%s chargé. Tapez %s/df%s pour les paramètres, %s/df resetgui%s si la fenêtre est hors écran."
L["Valid range"] = "Plage valide"
L["Value:"] = "Valeur:"
L["Vehicle"] = "Véhicule"
L["Vehicle Icon"] = "Icône du véhicule"
L["Vertical"] = "Vertical"
L["Vertical Spacing"] = "Espacement vertical"
L["View Imported Macro"] = "Afficher la macro importée"
L["Visibility"] = "Visibilité"
L["Volume"] = "Volume"
L["Warlock"] = "Sorcier"
--[[Translation missing --]]
--[[ L["Warn About Untrackable Duplicates"] = "Warn About Untrackable Duplicates"--]] 
L["Warnings + Errors"] = "Avertissements + erreurs"
L["Warrior"] = "Guerrier"
L["Weight"] = "Poids"
L["What should '%s' do with this setting?"] = "Que doit faire « %s » avec ce paramètre ?"
L["When \"%s\" selected:"] = "Lorsque \"%s\" est sélectionné :"
L["When auto-detect is OFF, select which raid buffs to monitor manually."] = "Lorsque la détection automatique est désactivée, sélectionnez les buffs de raid à surveiller manuellement."
L["When disabled: Click spell to open Binding Editor."] = "Lorsqu'il est désactivé : cliquez sur le sort pour ouvrir l'éditeur de liaison."
L["When enabled, a new profile will be automatically"] = "Lorsqu'il est activé, un nouveau profil sera automatiquement"
L["When enabled, all pips use a single custom color instead of the class-specific default."] = "Lorsqu'ils sont activés, tous les points de ressources utilisent une seule couleur personnalisée au lieu de la couleur par défaut spécifique à la classe."
L["When enabled, all role icons are shown outside of combat. The filters below only apply during combat."] = "Lorsqu'elle est activée, toutes les icônes de rôle sont affichées en dehors du combat. Les filtres ci-dessous ne s'appliquent que pendant le combat."
--[[Translation missing --]]
--[[ L["When enabled, click-casting a spell on a frame also makes that unit your target. Individual bindings can override this in the binding editor."] = "When enabled, click-casting a spell on a frame also makes that unit your target. Individual bindings can override this in the binding editor."--]] 
L["When enabled, click-casting bindings will be"] = "Lorsqu'elles sont activées, les liaisons de diffusion par clic seront"
--[[Translation missing --]]
--[[ L["When enabled, click-casting bindings will be temporarily disabled while you are in a flying state."] = "When enabled, click-casting bindings will be temporarily disabled while you are in a flying state."--]] 
--[[Translation missing --]]
--[[ L["When enabled, click-casting bindings will be temporarily disabled while you are mounted or in druid flight form."] = "When enabled, click-casting bindings will be temporarily disabled while you are mounted or in druid flight form."--]] 
L["When enabled, Masque skins aura icons and borders. DF border settings will be disabled."] = "Lorsqu'il est activé, Masque skins aura des icônes et des bordures. Les paramètres de bordure DF seront désactivés."
L["When enabled, shows incoming heals even if they would overheal."] = "Lorsqu'il est activé, affiche les soins entrants même s'ils risquent d'être excédentaires."
L["When enabled, the group you are in will always be displayed first."] = "Lorsqu'il est activé, le groupe dans lequel vous appartenez sera toujours affiché en premier."
L["When enabled: Click spell, press key to bind instantly."] = "Lorsqu'il est activé : cliquez sur un sort, puis appuyer sur une touche pour le mettre en raccourci instantanément."
L["When you enter matching content, the layout's overrides are applied on top of your global settings. If no layout matches, global settings are used as-is."] = "Lorsque vous saisissez un contenu correspondant, les remplacements de la mise en page sont appliqués en plus de vos paramètres globaux. Si aucune disposition ne correspond, les paramètres globaux sont utilisés tels quels."
--[[Translation missing --]]
--[[ L["Which audio channel alert sounds play on. Master keeps alerts audible even with Sound Effects or Music muted."] = "Which audio channel alert sounds play on. Master keeps alerts audible even with Sound Effects or Music muted."--]] 
L["Which aura data source would you like to use?"] = "Quelle source de données d’aura souhaitez-vous utiliser ?"
--[[Translation missing --]]
--[[ L["Which incoming heals the bar shows: all sources, only yours, or only from others."] = "Which incoming heals the bar shows: all sources, only yours, or only from others."--]] 
L["While editing, each setting shows its override status:"] = "Lors de l'édition, chaque paramètre affiche son état de remplacement :"
--[[Translation missing --]]
--[[ L["While in a raid group you can only edit the active layout. Leave the raid group to edit other layouts."] = "While in a raid group you can only edit the active layout. Leave the raid group to edit other layouts."--]] 
L["Whitelist buffs take priority for the expiring indicator."] = "Les buffs de la liste blanche sont prioritaires pour l’indicateur d’expiration."
L["WHITELISTED"] = "SUR LISTE BLANCHE"
L["Whole Alpha Pulse"] = "Pouls alpha entier"
L["Width"] = "Largeur"
L["Width / Length"] = "Largeur / Longueur"
L["Will auto-create on switch"] = "Créera automatiquement lors du changement"
L["Will replace existing Mythic layout"] = "Remplacera la mise en page Mythic existante"
--[[Translation missing --]]
--[[ L["Wipe"] = "Wipe"--]] 
L["Wizard"] = "Assistant"
L["Wizard '%s' saved!"] = "Assistant '%s' enregistré !"
L["Wizard Builder"] = "Générateur d'assistants"
L["Wizard Details"] = "Détails de l'assistant"
L["Wizard Name:"] = "Nom de l'assistant :"
L["Works when hovering frames. Action bars work when not hovering."] = "Fonctionne lors du survol des cadres d'unités. Les barres d'action fonctionnent lorsqu'elles ne sont pas en survol."
L["World bosses, outdoor raids (1-40)"] = "Boss mondiaux, raids extérieurs (1-40)"
L[ [=[Would you like to keep standard buff icons alongside
Aura Designer, or let it fully replace them?]=] ] = [=[Souhaitez-vous conserver les icônes de buff standard avec ceux du
Concepteur d'auras, ou le laisser les remplacer complètement ?]=]
L[ [=[Would you like to keep standard buff icons alongside
Aura Designer, or let it fully replace them?]=] ] = [=[Souhaitez-vous conserver les icônes de buff standard avec ceux du
Concepteur d'auras, ou le laisser les remplacer complètement ?]=]
L["Would you like to set up your aura filters?"] = "Souhaitez-vous configurer vos filtres d’aura ?"
--[[Translation missing --]]
--[[ L["WoW 12.0.5 removed addon access to Blizzard's party-frame aura data. The Blizzard source is no longer available; DandersFrames has switched to Direct API automatically."] = "WoW 12.0.5 removed addon access to Blizzard's party-frame aura data. The Blizzard source is no longer available; DandersFrames has switched to Direct API automatically."--]] 
--[[Translation missing --]]
--[[ L["Wrap"] = "Wrap"--]] 
L["X Color"] = "X Couleur"
L["X Mark"] = "Marque X"
--[[Translation missing --]]
--[[ L["X Position"] = "X Position"--]] 
L["X Size"] = "Taille X"
--[[Translation missing --]]
--[[ L["Y Position"] = "Y Position"--]] 
L["Yellow=high, Orange=highest, Red=tanking."] = "Jaune = élevé, Orange = le plus élevé, Rouge = tank."
L["Yes"] = "Oui"
L["Yes, set it up"] = "Oui, configure-le"
--[[Translation missing --]]
--[[ L["You are not in a guild."] = "You are not in a guild."--]] 
--[[Translation missing --]]
--[[ L["Your nickname (broadcast)"] = "Your nickname (broadcast)"--]] 
L["YOUR PROFILES"] = "VOS PROFILS"
L["Z to A"] = "Z à A"
--[[Translation missing --]]
--[[ L["Zoom Icon"] = "Zoom Icon"--]] 

