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
L["— (shared across specs)"] = "— (partagé entre les spécialisations)"
L["— click to edit"] = "— cliquer pour modifier"
L[" filter"] = " filtre"
L[" filters"] = " filtres"
L[" indicator"] = " indicateur"
L[" indicators"] = " indicateurs"
L["⚠ Note: Click-through icons will not show tooltips."] = "⚠ Note : Les icônes cliquables à travers n'afficheront plus d'infobulles."
L["' profile."] = " » profil."
L[" then "] = " puis "
L["\"%s\" will be overwritten."] = "« %s » sera écrasé."
L["%"] = "%"
L["%d - %d players"] = "%d - %d joueurs"
--[[Translation missing --]]
--[[ L["%d bindings"] = "%d bindings"--]] 
L["%d binds"] = "%d raccourcis"
L["%d blacklisted"] = "%d sur liste noire"
--[[Translation missing --]]
--[[ L["%d changed from default"] = "%d changed from default"--]] 
--[[Translation missing --]]
--[[ L["%d custom"] = "%d custom"--]] 
L["%d filters"] = "%d filtres"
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
L["%d of %d IDs"] = "%d ID sur %d"
--[[Translation missing --]]
--[[ L["%d of %d on"] = "%d of %d on"--]] 
--[[Translation missing --]]
--[[ L["%d of %d parts linked"] = "%d of %d parts linked"--]] 
--[[Translation missing --]]
--[[ L["%d of %d spells"] = "%d of %d spells"--]] 
L["%d of %d tracked"] = "%d sur %d suivi(s)"
L["%d overridden"] = "%d remplacement(s)"
L["%d override"] = "%d surcharge"
L["%d overrides"] = "%d surcharges"
L["%d players"] = "%d joueurs"
L["%d received"] = "%d reçu(s)"
L["%d rules"] = "%d règles"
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
L["%d spells"] = "%d sorts"
--[[Translation missing --]]
--[[ L["%d spells, from your Triggers"] = "%d spells, from your Triggers"--]] 
--[[Translation missing --]]
--[[ L["%d texture files couldn't be found, so a stock texture is shown instead. Reinstall or re-enable the addon that provides them."] = "%d texture files couldn't be found, so a stock texture is shown instead. Reinstall or re-enable the addon that provides them."--]] 
L["%d%% and above"] = "%d%% et plus"
L["%d-%d players"] = "%d-%d joueurs"
L["%d-%d%%"] = "%d-%d%%"
L["%d-%ds"] = "%d-%d s"
L["%ds and above"] = "%d s et plus"
--[[Translation missing --]]
--[[ L["%s - %s half"] = "%s - %s half"--]] 
--[[Translation missing --]]
--[[ L["%s - %s quarter"] = "%s - %s quarter"--]] 
--[[Translation missing --]]
--[[ L["%s - Full ring"] = "%s - Full ring"--]] 
L["%s - Position"] = "%s - Position"
L["%s (%s only)"] = "%s (%s uniquement)"
L["%s (%s)"] = "%s (%s)"
L["%s (Copy)"] = "%s (Copie)"
L["%s (currently %s)"] = "%s (actuellement %s)"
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

Editing a filter changes it everywhere it is used.]=] ] = [=[%s sont des listes d'auras. Vous les construisez sur cette page ; chaque affichage choisit ensuite celles qu'il veut, sur sa propre page :

%s
%s
%s — dans un groupe de filtres

%s fonctionnent différemment : ces catégories appartiennent à Blizzard, elles sont fixes, et vous les choisissez sur la page Barre d'affaiblissements. Les groupes d'affaiblissements du Concepteur d'auras utilisent les mêmes catégories.

Modifier un filtre le change partout où il est utilisé.]=]
L[ [=[%s are lists of auras. You build them on this page; each display then picks the ones it wants, on its own page:

%s
%s
%s — inside a filter group

%s work differently: those categories are Blizzard's, they are fixed, and you pick them on the Debuff Bar page. Aura Designer debuff groups use the same categories.

Editing a filter changes it everywhere it is used.]=] ] = [=[%s sont des listes d'auras. Vous les construisez sur cette page ; chaque affichage choisit ensuite celles qu'il veut, sur sa propre page :

%s
%s
%s — dans un groupe de filtres

%s fonctionnent différemment : ces catégories appartiennent à Blizzard, elles sont fixes, et vous les choisissez sur la page Barre d'affaiblissements. Les groupes d'affaiblissements du Concepteur d'auras utilisent les mêmes catégories.

Modifier un filtre le change partout où il est utilisé.]=]
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = "%s détecté. Quel addon de sort au clic souhaitez vous utiliser ?"
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = [=[%s détecté.

Quel addon de click-casting souhaitez-vous utiliser ?]=]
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
L["%s or %s"] = "%s ou %s"
--[[Translation missing --]]
--[[ L["%s reset to defaults in profile %s."] = "%s reset to defaults in profile %s."--]] 
L["%s settings reset to defaults."] = "Paramètres de %s réinitialisés aux valeurs par défaut."
--[[Translation missing --]]
--[[ L["%s shown"] = "%s shown"--]] 
--[[Translation missing --]]
--[[ L["%s style: %s"] = "%s style: %s"--]] 
--[[Translation missing --]]
--[[ L["%s: %s position"] = "%s: %s position"--]] 
--[[Translation missing --]]
--[[ L["%s: %s size & style"] = "%s: %s size & style"--]] 
L["%sGlobal: 80%s %s— Setting matches global, no override stored%s"] = "%sGlobal : 80%s %s : le paramètre correspond à l'ensemble, aucun remplacement n'est stocké%s"
L["%sModified%s %s— Setting differs from global. Click%s %sreset%s %sto revert.%s"] = "%sModified%s %s : le paramètre diffère du paramètre global. Cliquez%s %sreset%s %spour revenir en arrière.%s"
--[[Translation missing --]]
--[[ L["%s's settings for every linked part are copied to %s now."] = "%s's settings for every linked part are copied to %s now."--]] 
L["(%d found)"] = "(%d trouvé(s))"
L["(click header to edit)"] = "(cliquez sur l'en-tête pour modifier)"
L["(Empty)"] = "(Vide)"
L["(Global: %s)"] = "(Global : %s)"
L["(missing)"] = "(manquant)"
L["(none)"] = "(aucun)"
L["(offline)"] = "(hors ligne)"
L["(skipped)"] = "(ignoré)"
L["..."] = "..."
L[ [=['?

This will copy your current settings, then apply the selected import categories on top.]=] ] = [=[' ?

Ceci copiera vos paramètres actuels, puis appliquera par-dessus les catégories d'importation sélectionnées.]=]
L[ [=['?

This will copy your current settings, then apply the selected import categories on top.]=] ] = [=[' ?

Ceci copiera vos paramètres actuels, puis appliquera par-dessus les catégories d'importation sélectionnées.]=]
L["[Char]"] = "[Personnage]"
L["[Cus]"] = "[Personnalisé]"
L["[Gen]"] = "[Général]"
L["[Linked]"] = "[lié]"
L["[Override]"] = "[Surcharge]"
L["[Party]"] = "[Groupe]"
L["[Raid]"] = "[Raid]"
L["[Unassigned]"] = "[Non assigné]"
L["+ Add"] = "+ Ajouter"
L["+ Add aura"] = "+ Ajouter une aura"
L["+ Add Indicator"] = "+ Ajouter un indicateur"
L["+ Add Layout"] = "+ Ajouter une disposition"
L["+ Add Option"] = "+ Ajouter une option"
L["+ Add Step"] = "+ Ajouter une étape"
L["+ Add Trigger"] = "+ Ajouter un déclencheur"
L["+ Create Group"] = "+ Créer un groupe"
L["+ Drop Item"] = "+ Déposer un objet"
L["+ Import Filter"] = "+ Importer un filtre"
L["+ New"] = "+ Nouveau"
L["+ New Buff Filter"] = "+ Nouveau filtre d'amélioration"
L["+ New Wizard"] = "+ Nouvel assistant"
L["+%d triggers"] = "+%d déclencheurs"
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
• Pinned Frames]=] ] = [=[• Texte de nom
• Texte de vie
• Texte de statut (mort/hors ligne)
• Charge et durée d'amélioration
• Charge et durée d'affaiblissement
• Texte de cadre de familier
• Durée de sort ciblé
• Durée de l'icône défensive
• Texte d'icône de statut (résurrection, invocation, etc.)
• Étiquettes de groupe (raid)
• Liste ciblée
• Sort ciblé personnel
• Indicateurs du concepteur d'auras
• Cadres épinglés]=]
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
• Pinned Frames]=] ] = [=[• Concepteur de texte (nom, vie, statut et texte personnalisé)
• Charge et durée d'amélioration
• Charge et durée d'affaiblissement
• Texte de cadre de familier
• Durée de sort ciblé
• Durée de l'icône défensive
• Tout texte d'icône (résurrection, invocation, etc.)
• Étiquettes de groupe (raid)
• Liste ciblée
• Sort ciblé personnel
• Indicateurs du concepteur d'auras
• Cadres épinglés]=]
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
• Pinned Frames]=] ] = [=[• Concepteur de texte (nom, vie, statut et texte personnalisé)
• Charge et durée d'amélioration
• Charge et durée d'affaiblissement
• Texte de cadre de familier
• Durée de sort ciblé
• Durée de l'icône défensive
• Tout texte d'icône (résurrection, invocation, etc.)
• Étiquettes de groupe (raid)
• Liste ciblée
• Sort ciblé personnel
• Indicateurs du concepteur d'auras
• Cadres épinglés]=]
L["0=Auto, Higher=On top of more elements"] = "0=Auto, Supérieur=Au-dessus de plus d'éléments"
L["1"] = "1"
L["1 = High"] = "1 = Élevé"
L["1 filter"] = "1 filtre"
L["1 received"] = "1 reçu"
L["1 rule"] = "1 règle"
L["1. Open ElvUI config with %s/ec%s"] = "1. Ouvrez la configuration ElvUI avec %s/ec%s"
L["10 = Low"] = "10 = Bas"
L["12.1 AuraContainer factory (build, filters, capability gate)"] = "Fabrique AuraContainer 12.1 (construction, filtres, verrou de capacité)"
L["2. Go to %sUnitFrames%s (left sidebar)"] = "2. Accédez à %sUnitFrames%s (barre latérale gauche)"
L["20 (Fixed)"] = "20 (fixe)"
L["20 players (fixed)"] = "20 joueurs (fixe)"
L["25 icons from Google Material Symbols (Apache 2.0)"] = "25 icônes de Google Material Symbols (Apache 2.0)"
--[[Translation missing --]]
--[[ L["2D Portrait"] = "2D Portrait"--]] 
L["3. Click %sGeneral%s at the top"] = "3. Cliquez sur %sGénéral%s en haut"
--[[Translation missing --]]
--[[ L["3D Model"] = "3D Model"--]] 
--[[Translation missing --]]
--[[ L["3D Portrait"] = "3D Portrait"--]] 
--[[Translation missing --]]
--[[ L["3D Rotation"] = "3D Rotation"--]] 
--[[Translation missing --]]
--[[ L["3D Zoom"] = "3D Zoom"--]] 
L["4. Scroll down to %sDisabled Blizzard Frames%s"] = "4. Faites défiler jusqu'à %sCadres Blizzard désactivés%s"
L["5. Under %sGroup Units%s, uncheck %sParty%s and %sRaid%s"] = "5. Sous %sGroup Units%s, décochez %sParty%s et %sRaid%s."
L["6. Click the reload button when prompted"] = "6. Cliquez sur le bouton de rechargement lorsque vous y êtes invité"
L["A bar that drains as it expires"] = "Une barre qui se vide à mesure que l’effet expire"
L["A condition group is empty and is being ignored."] = "Un groupe de conditions est vide et est ignoré."
--[[Translation missing --]]
--[[ L["a debuff shows if it fits any ticked Show row."] = "a debuff shows if it fits any ticked Show row."--]] 
L[ [=[A few things to know:

- Party only — raid frames aren't supported.

- If two members share the same class, role, race and sex, they can't be told apart and won't show an icon (you'll be warned by name).

- This relies on Blizzard behaviour that isn't officially supported. Blizzard could change it at any time — if they do, the feature simply stops working and there's no fix. There's no guarantee it stays.]=] ] = [=[Quelques points à savoir : 

- Groupe uniquement — les cadres de raid ne sont pas pris en charge. 

- Si deux membres partagent la même classe, le même rôle, la même race et le même sexe, ils ne peuvent pas être distingués et n'afficheront pas d'icône (vous serez averti par nom). 

- Ceci repose sur un comportement de Blizzard qui n'est pas officiellement pris en charge. Blizzard pourrait le modifier à tout moment — si c'est le cas, la fonctionnalité cesse simplement de fonctionner et il n'y a pas de correctif. Rien ne garantit qu'elle perdurera]=]
--[[Translation missing --]]
--[[ L["A filter cannot drive this effect."] = "A filter cannot drive this effect."--]] 
--[[Translation missing --]]
--[[ L["A frame links to one other frame, so this replaces their current links."] = "A frame links to one other frame, so this replaces their current links."--]] 
L["A layout with this name already exists in %s"] = "Une disposition avec ce nom existe déjà dans %s"
L["A newer version is available (%s). Get it on CurseForge."] = "Une nouvelle version est disponible (%s). Récupérez-la sur CurseForge."
L["A page in this category has an overridden setting."] = "Une page de cette catégorie contient un paramètre remplacé."
--[[Translation missing --]]
--[[ L["A page in this category has settings the layout changes."] = "A page in this category has settings the layout changes."--]] 
--[[Translation missing --]]
--[[ L["A paladin is reminded about their own blessing, so several paladins each cover everyone. If you don't know the chosen blessing, Kings is used."] = "A paladin is reminded about their own blessing, so several paladins each cover everyone. If you don't know the chosen blessing, Kings is used."--]] 
L["a placed indicator to remove it from the frame"] = "un indicateur placé pour le retirer du cadre"
L["a placed indicator to reposition it on the frame"] = "un indicateur placé pour le repositionner sur le cadre"
--[[Translation missing --]]
--[[ L["A portrait on one frame's left sits on the other frame's right. Buffs growing right grow left. Up and down never flip, and shadows keep their direction."] = "A portrait on one frame's left sits on the other frame's right. Buffs growing right grow left. Up and down never flip, and shadows keep their direction."--]] 
L["A profile with this name already exists"] = "Un profil avec ce nom existe déjà"
L["A resurrection is being cast on this player."] = "Une résurrection est en cours de lancement sur ce joueur."
--[[Translation missing --]]
--[[ L["A ring can't place these at the end of the health fill. Shields and heal prediction fill back from the far end, heal absorbs from the start. Turn one off here if it has its own ring."] = "A ring can't place these at the end of the health fill. Shields and heal prediction fill back from the far end, heal absorbs from the start. Turn one off here if it has its own ring."--]] 
--[[Translation missing --]]
--[[ L["A ring holds at most %d bars."] = "A ring holds at most %d bars."--]] 
L["A row of icons that arranges itself as auras come and go."] = "Une rangée d'icônes qui s'organise d'elle-même au fil des auras."
L["A short guide to filters and the displays that use them."] = "Un court guide sur les filtres et les affichages qui les utilisent."
L["A small coloured square"] = "Un petit carré coloré"
L["A small marker on the corner of the icon. It survives being shrunk better than a colour change, and it does not compete with the dispel border."] = "Un petit marqueur sur le coin de l'icône. Il résiste mieux à la réduction de taille qu'un changement de couleur et n'entre pas en conflit avec la bordure de dissipation."
L["A to Z"] = "De A à Z"
--[[Translation missing --]]
--[[ L["A UI reload is needed"] = "A UI reload is needed"--]] 
L[ [=[A WoW API change prevents addons from detecting which party or raid member an enemy is targeting. Group-frame Targeted Spells can no longer function and has been disabled.

The Personal Targeted Spells display still works and will warn you about casts targeting you.]=] ] = [=[Un changement de l'API WoW empêche les addons de détecter quel membre du groupe ou du raid un ennemi cible. Les sorts ciblés des cadres de groupe ne peuvent plus fonctionner et ont été désactivés. 

L'affichage des sorts ciblés personnels fonctionne toujours et vous avertira des lancements vous ciblant]=]
L["Abbreviate"] = "Abréger"
L["Abbreviate (K/M)"] = "Abréger (K/M)"
L["Above Health Bar"] = "Au-dessus de la barre de vie"
L["Above Owner"] = "Au-dessus du joueur"
L["Above Party"] = "Au-dessus du groupe"
L["Above Raid"] = "Au-dessus du raid"
L["Absorb Amount"] = "Quantité d'absorption"
L["Absorb Shield"] = "Bouclier d'absorption"
L["Absorbs"] = "Absorptions"
L["Accept from"] = "Accepter de"
L["Accepted Text"] = "Texte accepté"
L["Actions"] = "Actions"
L["active"] = "actif"
L["Active"] = "Actif"
L["Active Bindings"] = "Raccourcis actifs"
L["Active Bindings (%d)"] = "Raccourcis actifs (%d)"
L["ACTIVE INDICATORS"] = "INDICATEURS ACTIFS"
L["Active:"] = "Actif :"
L["Actually, disable it"] = "En fait, le désactiver"
L["Add"] = "Ajouter"
L["Add #showtooltip"] = "Ajouter #showtooltip"
L["Add /stopcasting"] = "Ajouter /stopcasting"
L["ADD A DEBUFF GROUP"] = "AJOUTER UN GROUPE D'AFFAIBLISSEMENTS"
L["ADD A LAYOUT GROUP"] = "AJOUTER UN GROUPE DE MISE EN PAGE"
L["Add a nickname"] = "Ajouter un surnom"
L["ADD AN INDICATOR"] = "AJOUTER UN INDICATEUR"
L["Add aura"] = "Ajouter une aura"
--[[Translation missing --]]
--[[ L["Add Bar"] = "Add Bar"--]] 
L["Add Color Stop"] = "Ajouter un point de couleur"
L["Add Filter"] = "Ajouter un filtre"
L["Add from"] = "Ajouter depuis"
--[[Translation missing --]]
--[[ L["Add from a Filter"] = "Add from a Filter"--]] 
--[[Translation missing --]]
--[[ L["Add from a Spell"] = "Add from a Spell"--]] 
L["Add from Database"] = "Ajouter depuis la base de données"
L["Add from:"] = "Ajouter depuis :"
L["Add Group"] = "Ajouter un groupe"
--[[Translation missing --]]
--[[ L["Add Indicator"] = "Add Indicator"--]] 
L["Add Item"] = "Ajouter un objet"
L["Add Layout"] = "Ajouter une disposition"
L["Add New Binding"] = "Ajouter un nouveau raccourci"
L["Add Nickname"] = "Ajouter un surnom"
L["Add Offline Player"] = "Ajouter un joueur hors ligne"
L[ [=[Add players from the roster
or use quick add buttons]=] ] = [=[Ajouter des joueurs de la liste
ou utiliser les boutons d'ajout rapide]=]
L[ [=[Add players from the roster
or use quick add buttons]=] ] = [=[Ajouter des joueurs de la liste
ou utiliser les boutons d'ajout rapide]=]
--[[Translation missing --]]
--[[ L["Add players here to watch only them."] = "Add players here to watch only them."--]] 
--[[Translation missing --]]
--[[ L["Add Ring"] = "Add Ring"--]] 
L["Add Text Element"] = "Ajouter un élément de texte"
--[[Translation missing --]]
--[[ L["Add to my frames"] = "Add to my frames"--]] 
L["Add Trigger"] = "Ajouter un déclencheur"
L["Added"] = "Ajouté"
L["Added #%d as an unknown spell ID — name and icon will show if the ID is valid."] = "Ajout de #%d comme ID de sort inconnu — le nom et l'icône s'afficheront si l'ID est valide."
L["Added %s."] = "%s ajouté."
--[[Translation missing --]]
--[[ L["Additional Filters"] = "Additional Filters"--]] 
L["Additive (ADD)"] = "Additif (AJOUT)"
L["Addon Language"] = "Langue de l'addon"
L["Addon nicknames conflict"] = "Conflit de surnoms d'addon"
L["Adjust For Frame Border"] = "Ajuster pour la bordure du cadre"
L["ADVANCED"] = "AVANCÉ"
L["Advanced"] = "Avancé"
--[[Translation missing --]]
--[[ L["Advanced: stack up to two more textures on this bar. Unticking restores the plain bar and keeps these settings."] = "Advanced: stack up to two more textures on this bar. Unticking restores the plain bar and keeps these settings."--]] 
L["Affected Elements"] = "Éléments affectés"
L["AFK"] = "AFK"
L["AFK Icon"] = "Icône AFK"
L["Aggro"] = "Menace"
L["AGGRO"] = "MENACE"
L["Aggro Flag"] = "Indicateur de menace"
L["Aggro Highlight"] = "Surbrillance de menace"
L["Aggro Settings"] = "Paramètres de menace"
L["Alert Below (%)"] = "Alerte en dessous de (%)"
L["Alert Below (seconds)"] = "Alerte en dessous de (secondes)"
L["Alert if anyone is missing the buff"] = "Alerte si quelqu'un manque de l'amélioration"
L["Alert only if nobody has the buff"] = "Alerte seulement si personne n'a l'amélioration"
L["Alert Text"] = "Texte d'alerte"
L["Alert When Expiring"] = "Alerte lors de l'expiration"
L["Alignment"] = "Alignement"
L["All"] = "Tout"
L["All %s movers are turned off under DandersFrames in /mover config."] = "Tous les déplaceurs %s sont désactivés sous DandersFrames dans /mover config."
L["ALL (AND)"] = "TOUS (ET)"
--[[Translation missing --]]
--[[ L["All Addons"] = "All Addons"--]] 
--[[Translation missing --]]
--[[ L["All bindings, custom macros and saved consumables in the profile, and its options"] = "All bindings, custom macros and saved consumables in the profile, and its options"--]] 
L["All buffs"] = "Toutes les améliorations"
L["All Buffs"] = "Toutes les améliorations"
L["All Categories"] = "Toutes les catégories"
L["All Classes"] = "Toutes les classes"
--[[Translation missing --]]
--[[ L["All Content"] = "All Content"--]] 
L["All Debuffs"] = "Tous les affaiblissements"
L["All Dispellable"] = "Tous les dissipables"
L["All Frames"] = "Tous les cadres"
L["All Frames lifts every unit frame while the mouse is on any of them, so the whole group is readable and clickable."] = "Tous les cadres relève tous les cadres d'unité lorsque la souris se trouve sur l'un d'eux, pour que tout le groupe reste lisible et cliquable."
--[[Translation missing --]]
--[[ L["All good. Nothing needs your attention."] = "All good. Nothing needs your attention."--]] 
L["All Incoming"] = "Tous les entrants"
L["All macros already imported."] = "Toutes les macros sont déjà importées."
L["All nicknames"] = "Tous les surnoms"
--[[Translation missing --]]
--[[ L["All party and raid frame settings, including positions, pinned frames, auto layouts and synced sections"] = "All party and raid frame settings, including positions, pinned frames, auto layouts and synced sections"--]] 
L["All players in a unified grid. Sorting applies raid-wide."] = "Tous les joueurs dans une grille unique. Le tri s'applique à tout le raid."
--[[Translation missing --]]
--[[ L["All Spells"] = "All Spells"--]] 
L["ALL triggers must be active"] = "TOUS les déclencheurs doivent être actifs"
--[[Translation missing --]]
--[[ L["All unit frame settings and positions, including the Unit Frames Settings page"] = "All unit frame settings and positions, including the Unit Frames Settings page"--]] 
L["Alpha"] = "Opacité"
L["Alphabetical"] = "Alphabétique"
L["Alphabetical (within class/role)"] = "Alphabétique (par classe/rôle)"
L["Already added."] = "Déjà ajouté."
--[[Translation missing --]]
--[[ L["Already added. Remove it from the list below to change it."] = "Already added. Remove it from the list below to change it."--]] 
L["Already in this filter."] = "Déjà dans ce filtre."
L["Already tracked in Any Buff."] = "Déjà suivi dans Toute amélioration."
L["Already tracked in My Buffs."] = "Déjà suivi dans Mes améliorations."
--[[Translation missing --]]
--[[ L["Also checked with auto-detect on, for the buffs your class can cast."] = "Also checked with auto-detect on, for the buffs your class can cast."--]] 
L["Also make this unit your target when you click-cast on it. Overrides the global 'Target unit when click-casting' setting."] = "Fait également de cette unité votre cible lorsque vous lancez un sort au clic sur elle. Remplace le paramètre global « Cibler l'unité lors du sort au clic »."
L["Also used by: %s"] = "Également utilisé par : %s"
L["Always"] = "Toujours"
L["Always First"] = "Toujours en premier"
L["Always Green"] = "Toujours vert"
L["Always Last"] = "Toujours en dernier"
--[[Translation missing --]]
--[[ L["Always separate"] = "Always separate"--]] 
L["Ambience"] = "Ambiance"
L["An icon, square or bar, wherever you put it"] = "Une icône, un carré ou une barre, où que vous la placiez"
L["an indicator on the frame to expand its settings"] = "un indicateur sur le cadre pour étendre ses paramètres"
L["Anchor"] = "Ancrage"
L["Anchor Point"] = "Point d'ancrage"
L["Anchor Position"] = "Position d'ancrage"
L["Anchor To"] = "Ancrer à"
L["Anchor To Frames"] = "Ancrer aux cadres"
L["Anchor To Party Frames"] = "Ancrer aux cadres de groupe"
L["Anchor To Raid Frames"] = "Ancrer aux cadres de raid"
L["AND"] = "ET"
L["and"] = "et"
L["Angle  <name>"] = "Chevron  <nom>"
--[[Translation missing --]]
--[[ L["Animate"] = "Animate"--]] 
L["Animate Health"] = "Animer la vie"
L["Animate Targeted List"] = "Animer la liste ciblée"
L["Animated Border"] = "Bordure animée"
--[[Translation missing --]]
--[[ L["Animation Blend Mode"] = "Animation Blend Mode"--]] 
L["Animation Color"] = "Couleur de l’animation"
L["Animation Colour"] = "Couleur de l’animation"
L["Animation Frequency"] = "Fréquence de l'animation"
L["Animation Inset"] = "Retrait de l'animation"
L["Animation Length"] = "Longueur de l'animation"
L["Animation Offset X"] = "Décalage X de l'animation"
L["Animation Offset Y"] = "Décalage Y de l'animation"
L["Animation Particles"] = "Particules de l'animation"
L["Animation Scale"] = "Particules de l'animation"
L["Animation Thickness"] = "Échelle de l'animation"
L["Animations run per-border and may impact FPS in larger raids. Use sparingly on high-priority alerts."] = "Les animations s'exécutent par bordure et peuvent affecter les FPS dans les grands raids. À utiliser avec parcimonie sur les alertes de haute priorité."
--[[Translation missing --]]
--[[ L["Another effect"] = "Another effect"--]] 
--[[Translation missing --]]
--[[ L["Any"] = "Any"--]] 
L["ANY (OR)"] = "N'IMPORTE LEQUEL (OU)"
L["Any Buff"] = "Toute amélioration"
L["Any buff in the spell database, from any caster — including your own."] = "Toute amélioration de la base de données de sorts, quel que soit le lanceur — y compris les vôtres."
L["Any debuff that can be dispelled, regardless of whether you can dispel it."] = "Tout affaiblissement dissipable, que vous puissiez ou non le dissiper vous-même."
--[[Translation missing --]]
--[[ L["any debuff with a dispel type."] = "any debuff with a dispel type."--]] 
L["Any Dispel Type"] = "Tout type de dissipation"
--[[Translation missing --]]
--[[ L["Any look, driven by one spell"] = "Any look, driven by one spell"--]] 
L["Any Target"] = "N'importe quelle cible"
L["ANY trigger activates the effect"] = "N'IMPORTE QUEL déclencheur active l'effet"
L["Appearance"] = "Apparence"
L["Apply"] = "Appliquer"
L["Apply to"] = "Appliquer à"
L["Apply to All"] = "Appliquer à tous"
L["Apply to Frames:"] = "Appliquer aux cadres :"
L["Arcane Intellect (Mage)"] = "Intelligence des Arcanes (Mage)"
L["are independent of Aura Filters."] = "sont indépendants des filtres d'auras."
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
--[[ L["Arrangement"] = "Arrangement"--]] 
L["Assist"] = "Assistance"
L["Assist Text"] = "Texte d'assistance"
L["Asterisk  name*"] = "Astérisque  nom*"
L["At least one spell ID must stay ticked. Untick the spell itself to stop tracking it."] = "Au moins un ID de sort doit rester coché. Décochez le sort lui-même pour arrêter de le suivre."
--[[Translation missing --]]
--[[ L["At most %d rings."] = "At most %d rings."--]] 
L["Attach the handle to the container, the first visible unit, or the last visible unit."] = "Attacher l'ancre du conteneur, à la première unité visible ou à la dernière unité visible."
L["Attach To"] = "Attacher à"
--[[Translation missing --]]
--[[ L["Attached"] = "Attached"--]] 
--[[Translation missing --]]
--[[ L["Attached (into health)"] = "Attached (into health)"--]] 
--[[Translation missing --]]
--[[ L["Attached (overflows)"] = "Attached (overflows)"--]] 
--[[Translation missing --]]
--[[ L["Attached (wraps back)"] = "Attached (wraps back)"--]] 
L["Attached + Overflow"] = "Attaché + Débordement"
L["Attached puts each pet beside its owner's frame, so you read them together. Separate Pet Group collects every pet into one block you can place anywhere. The rest of this page changes to match your choice."] = "Attaché place chaque familier à côté du cadre de son propriétaire, pour les lire ensemble. Groupe de familiers séparé regroupe tous les familiers dans un seul bloc que vous pouvez placer où vous voulez. Le reste de cette page s'adapte à votre choix."
L["Attached to Health"] = "Attaché à la vie"
L["Attached to Owner"] = "Attaché au joueur"
L["Attack Ping"] = "Ping d’attaque"
L["Aura Blacklist"] = "Liste noire d'auras"
L["Aura Blacklist reset to defaults."] = "Liste noire d'auras réinitialisée aux valeurs par défaut."
--[[Translation missing --]]
--[[ L["Aura Colors"] = "Aura Colors"--]] 
L["Aura Data Source"] = "Source de données des auras"
L["Aura Designer"] = "Concepteur d'auras"
L["Aura Designer (incl. sounds)"] = "Concepteur d'auras (avec les sons)"
L["Aura Designer Alpha"] = "Opacité du concepteur d'Auras"
L["Aura Designer filter groups and effects can use any of these filters."] = "Les groupes de filtres et effets du Concepteur d'auras peuvent utiliser n'importe lequel de ces filtres."
L["Aura Designer is active alongside Buffs."] = "Le concepteur d'Auras est actif aux côtés des améliorations."
L["Aura Designer is disabled"] = "Le concepteur d'Auras est désactivé"
L["Aura Designer Preset"] = "Préréglage du concepteur d’auras"
--[[Translation missing --]]
--[[ L["Aura Designer settings in this import came from a different version of the game and were reset, because spell IDs differ between versions."] = "Aura Designer settings in this import came from a different version of the game and were reset, because spell IDs differ between versions."--]] 
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = "Le concepteur d'aura est compatible avec les spécialisations soigneurs et l'Évocateur Augmentation. Vous pouvez sélectionner manuellement une spécialisation en utilisant le menu déroulant ci-dessus afin de configurer les indicateurs à l'avance."
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = [=[Le Designer d'Auras prend en charge les spécialisations de soigneur et l'Évocateur Augmentation.

Vous pouvez sélectionner manuellement une spécialisation à l'aide du menu déroulant ci-dessus pour configurer les indicateurs à l'avance.]=]
L["Aura Designer Template"] = "Modèle du Concepteur d'auras"
L["Aura Designer Tooltips"] = "Infobulles du Concepteur d'auras"
L["Aura Duration Update Rate"] = "Fréquence de mise à jour de la durée des auras"
L["Aura Filter Setup"] = "Configuration du filtre d'aura"
L["Aura Filters"] = "Filtres d'auras"
L["Aura Filters only affect the"] = "Les filtres d'auras n'affectent que"
--[[Translation missing --]]
--[[ L["Aura icons can't play the intro flash, so the effect always starts on its loop. Only the frame-level border can show the intro."] = "Aura icons can't play the intro flash, so the effect always starts on its loop. Only the frame-level border can show the intro."--]] 
L["Aura row drivers: rebuild vs tuning vs style, retargets"] = "Pilotes de la rangée d'auras : reconstruction, réglage, style, reciblages"
L["Auras"] = "Auras"
L["Auras Alpha"] = "Opacité des Auras"
L["Auras displayed in the"] = "Auras affichées dans"
--[[Translation missing --]]
--[[ L["Auto"] = "Auto"--]] 
L["Auto (%s)"] = "Auto (%s)"
L["Auto (detect class)"] = "Auto (détecte la classe)"
L["Auto (detect spec)"] = "Auto (détecte la spé)"
L["Auto (detect)"] = "Auto (détecte)"
L["Auto (Spec Default)"] = "Auto (Défaut de la spé)"
--[[Translation missing --]]
--[[ L["Auto (texture's own)"] = "Auto (texture's own)"--]] 
L["Auto (use client language)"] = "Auto (utiliser la langue du client)"
L["Auto Layout"] = "Disposition automatique"
--[[Translation missing --]]
--[[ L["Auto Layout \"%s\" is active"] = "Auto Layout \"%s\" is active"--]] 
L["Auto layout \"%s\" is active. Unlock it from the Auto Layouts page to move its frames."] = "La mise en page auto « %s » est active. Déverrouillez-la depuis la page Mises en page auto pour déplacer ses cadres."
L["Auto Layouts"] = "Dispositions Auto"
L["Auto layouts can only change whether pinned frames are shown (Enable). All other pinned frame settings are shared across layouts."] = "Les mises en page auto ne peuvent modifier que l'affichage des cadres épinglés (Activer). Tous les autres paramètres des cadres épinglés sont partagés entre les mises en page."
--[[Translation missing --]]
--[[ L["Auto Layouts change your raid frames by content. Party frames are not affected."] = "Auto Layouts change your raid frames by content. Party frames are not affected."--]] 
L["Auto Layouts is a Raid-only feature. Switch to Raid mode to configure automatic layout switching based on content type and group size."] = "Les mises en page automatiques sont une fonctionnalité réservée à Raid. Passez en mode Raid pour configurer le changement de mise en page automatique en fonction du type de contenu et de la taille du groupe."
L["Auto Layouts is disabled"] = "Les dispositions automatiques sont désactivées"
L["Auto Layouts module not loaded."] = "Module des dispositions Auto non chargé."
L["Auto-add DPS"] = "Ajouter automatiquement les DPS"
L["Auto-add Healers"] = "Ajouter automatiquement les Soigneurs"
L["Auto-add Tanks"] = "Ajouter automatiquement les Tanks"
L["Auto-create disabled"] = "Création auto désactivée"
L["Auto-Create Profiles"] = "Créer automatiquement les profils"
L["Auto-create profiles disabled. Profiles will not be created for new loadouts."] = "Création automatique de profils désactivée. Aucun profil ne sera créé pour les nouveaux plans de spécialisation."
L["Auto-create profiles enabled."] = "Création automatique de profils activée."
L["Auto-create profiles for loadouts"] = "Créer automatiquement les profils pour les ensembles"
L["Auto-created profile: %s"] = "Profil créé automatiquement : %s"
L["Auto-detect (your class's buff)"] = "Auto-détecte (buff de votre classe)"
L["Auto-Fit Border to Frame Size"] = "Ajustement auto de la bordure à la taille du cadre"
--[[Translation missing --]]
--[[ L["Automatic"] = "Automatic"--]] 
L["Automatically add players by role when they join your group."] = "Ajouter automatiquement les joueurs par rôle quand ils rejoignent le groupe."
L["Automatically detects player-dispellable debuffs via the RAID_PLAYER_DISPELLABLE filter. Configure the overlay on the Dispel Overlay page."] = "Détecte automatiquement les debuffs que les joueurs peuvent dissiper via le filtre RAID_PLAYER_DISPELLABLE. Configurez la superposition sur la page Superposition de dissipation."
L["Auto-Populate"] = "Auto-remplir"
L["Auto-profile \"%s\" activated (%s, %d players)"] = "Profil auto « %s » activé (%s, %d joueurs)"
L["Auto-profile deactivated (profile deleted)"] = "Profil auto désactivé (profil supprimé)"
L["Auto-profile deactivated, using global settings"] = "Profil auto désactivé, utilisation des paramètres globaux"
L["Auto-profile evaluation and runtime overlay"] = "Évaluation des profils auto et superposition en temps réel"
L["Auto-Profile Overrides"] = "Remplacements de profil auto"
L["Auto-share on group join"] = "Partage automatique en rejoignant un groupe"
L["Auto-Switch by Spec"] = "Changement auto selon la spécialisation"
L["Auto-switched to profile: %s"] = "Changement auto vers le profil : %s"
L["Auto-switching disabled"] = "Changement auto désactivé"
L["Available Profiles"] = "Profils disponibles"
L["A-Z"] = "A-Z"
L["B.net"] = "B.net"
L["Back"] = "Retour"
--[[Translation missing --]]
--[[ L["Back to Effects"] = "Back to Effects"--]] 
L["Back to List"] = "Retour à la liste"
L["Background"] = "Fond"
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
L["Bar Height"] = "Hauteur de la barre"
L["Bar Style"] = "Style de la barre"
L["Bar Texture"] = "Texture de la barre"
L["Bar Width"] = "Largeur de la barre"
L["Bars"] = "Barres"
L["Bars & Overlays"] = "Barres et superpositions"
--[[Translation missing --]]
--[[ L["Bars in this ring"] = "Bars in this ring"--]] 
--[[Translation missing --]]
--[[ L["Bars or Ring, ring size and portrait."] = "Bars or Ring, ring size and portrait."--]] 
--[[Translation missing --]]
--[[ L["Bars Text Template"] = "Bars Text Template"--]] 
L["Based on"] = "Basé sur"
L["Battle Shout (Warrior)"] = "Cri de guerre (Guerrier)"
L["Battlegrounds"] = "Champs de bataille"
L["Before You Enable"] = "Avant d'activer"
L["Before you turn it on"] = "Avant de l'activer"
L["Behavior"] = "Comportement"
--[[Translation missing --]]
--[[ L["Behaviour"] = "Behaviour"--]] 
--[[Translation missing --]]
--[[ L["Behind the Bars"] = "Behind the Bars"--]] 
L["Below Health Bar"] = "Sous la barre de vie"
L["Below Owner"] = "Sous le joueur"
L["Below Party"] = "Sous le groupe"
L["Below Raid"] = "Sous le raid"
--[[Translation missing --]]
--[[ L["Bevel"] = "Bevel"--]] 
L["BG Carrier"] = "Porteur de champ de bataille"
L["BG Carrier Icon"] = "Icône de porteur de champ de bataille"
L["Big Defensives"] = "Gros temps de recharge défensifs"
L["Bind Action"] = "Lier l'action"
L["Bind Item"] = "Lier l'objet"
L["Bind Spell"] = "Lier le sort"
L["Binding Tooltips"] = "Infobulles de raccourcis"
L["Binding:"] = "Raccourci :"
L["Bindings only cast their assigned spell"] = "Les raccourcis lancent uniquement leur sort assigné"
L["BINDS"] = "RACCOURCIS"
--[[Translation missing --]]
--[[ L["Binds"] = "Binds"--]] 
--[[Translation missing --]]
--[[ L["Bleed"] = "Bleed"--]] 
L["Bleed / Enrage"] = "Saignement / Enrager"
--[[Translation missing --]]
--[[ L["Bleed effects."] = "Bleed effects."--]] 
L["Blend"] = "Fusion"
L["Blend %"] = "% Fusion"
L["Blend Colors Smoothly"] = "Fusionner les couleurs en douceur"
L["Blend Mode"] = "Mode de fusion"
--[[Translation missing --]]
--[[ L["Blessing of Kings"] = "Blessing of Kings"--]] 
--[[Translation missing --]]
--[[ L["Blessing of Might"] = "Blessing of Might"--]] 
--[[Translation missing --]]
--[[ L["Blessing of Salvation (Paladin)"] = "Blessing of Salvation (Paladin)"--]] 
L["Blessing of the Bronze (Evoker)"] = "Bénédiction de Bronze (Évocateur)"
--[[Translation missing --]]
--[[ L["Blessing of Wisdom"] = "Blessing of Wisdom"--]] 
L["Blink"] = "Clignotement"
L["Blizzard"] = "Blizzard"
L["Blizzard (Default)"] = "Blizzard (Défaut)"
L["Blizzard Click-Casting"] = "Lancement de sorts par clic (Blizzard)"
L["Blizzard click-casting profile reset to default."] = "Profil de sort au clic Blizzard réinitialisé par défaut."
--[[Translation missing --]]
--[[ L["Blizzard Flags"] = "Blizzard Flags"--]] 
L["Blizzard Frame Settings"] = "Paramètres des cadres Blizzard"
L["Blizzard Frames"] = "Cadres Blizzard"
L["Blizzard Mode"] = "Mode Blizzard"
L["Blizzard Overlay"] = "Superposition Blizzard"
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
L["Blizzard's debuff categories"] = "Catégories d'affaiblissements de Blizzard"
L["Blizzard's native overlay covers both normal debuffs and boss debuffs (private auras), with limited customisation options."] = "La superposition native de Blizzard couvre à la fois les affaiblissements normaux et les affaiblissements de boss (auras privées), avec des options de personnalisation limitées."
L["Blocked"] = "Bloqué"
L["Blocked by you"] = "Bloqué par vous"
L["Blocked: contained formatting codes"] = "Bloqué : contenait des codes de mise en forme"
L["Blocked: contains a filtered word"] = "Bloqué : contient un mot filtré"
L["Blocked: empty"] = "Bloqué : vide"
L["Blocked: too long"] = "Bloqué : trop long"
L["Blue"] = "Bleu"
L["Border"] = "Bordure"
L["Border & Tint"] = "Bordure et teinte"
L["Border Alpha"] = "Opacité de la bordure"
L["Border Animation"] = "Animation de la bordure"
L["Border Blend Mode"] = "Mode de fusion de la bordure"
L["Border Color"] = "Couleur de la bordure"
L["Border Color Source"] = "Source de couleur de la bordure"
L["Border Gradient"] = "Dégradé de la bordure"
L["Border Inset"] = "Encart de bordure"
L["Border Mode:"] = "Mode de bordure :"
L["Border Offset X"] = "Décalage X de la bordure"
L["Border Offset Y"] = "Décalage Y de la bordure"
L["Border Opacity"] = "Opacité de bordure"
L["Border Scale"] = "Échelle de bordure"
L["Border Shadow"] = "Ombre de la bordure"
L["Border Size"] = "Taille de bordure"
L["Border Style"] = "Style de bordure"
L["Border Texture"] = "Texture de la bordure"
L["Border Thickness"] = "Épaisseur de bordure"
--[[Translation missing --]]
--[[ L["BOSS"] = "BOSS"--]] 
--[[Translation missing --]]
--[[ L["Boss"] = "Boss"--]] 
--[[Translation missing --]]
--[[ L["Boss %d"] = "Boss %d"--]] 
--[[Translation missing --]]
--[[ L["Boss Color"] = "Boss Color"--]] 
L["Boss Debuffs"] = "Affaiblissements de boss"
L["Boss Debuffs (Private Auras) are special debuffs that Blizzard hides from addons."] = "Les affaiblissements de boss (Auras privées) sont des effets spéciaux que Blizzard cache aux addons."
L["Boss Debuffs only trigger"] = "Les affaiblissements de boss ne se déclenchent que"
--[[Translation missing --]]
--[[ L["Boss Layout"] = "Boss Layout"--]] 
L["Boss NPCs"] = "PNJ de boss"
L["Boss, role and priority debuffs already sort to the front of the row. This also makes them larger and marks them, so they read at a glance without needing their own placement."] = "Les affaiblissements de boss, de rôle et prioritaires sont déjà triés en tête de rangée. Cela les agrandit aussi et les marque, pour qu'ils se distinguent d'un coup d'œil sans avoir besoin d'un emplacement dédié."
L["Boss, Role, and Priority debuffs stay visible even when their duration is over the threshold."] = "Les affaiblissements de boss, de rôle et prioritaires restent visibles même lorsque leur durée dépasse le seuil."
L["Both"] = "Les deux"
L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = [=[%s et %s sont tous deux réglés pour afficher des surnoms sur vos cadres.

Lequel doit décider des noms affichés ici?]=]
L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = [=[%s et %s sont tous deux réglés pour afficher des surnoms sur vos cadres.

Lequel doit décider des noms affichés ici?]=]
--[[Translation missing --]]
--[[ L["Both Directions"] = "Both Directions"--]] 
--[[Translation missing --]]
--[[ L["Both frames match. Change either one and the other follows."] = "Both frames match. Change either one and the other follows."--]] 
--[[Translation missing --]]
--[[ L["Both frames put it in the same place. Moving it on either frame moves it on both."] = "Both frames put it in the same place. Moving it on either frame moves it on both."--]] 
--[[Translation missing --]]
--[[ L["Both frames share its size and style. Change it on either frame and both change."] = "Both frames share its size and style. Change it on either frame and both change."--]] 
L["Bottom"] = "Bas"
L["Bottom Center"] = "Centre bas"
L["Bottom Edge"] = "Bord inférieur"
L["Bottom Left"] = "Bas Gauche"
L["Bottom Right"] = "Bas Droite"
L["Bottom to Top"] = "De bas en haut"
L["Bounce"] = "Rebond"
L["Bound: %s"] = "Lié : %s"
L["Brackets  [name]"] = "Crochets  [nom]"
L["Branch"] = "Branche"
L["Branching Rules"] = "Règles de branchement"
--[[Translation missing --]]
--[[ L["Brewmaster Stagger"] = "Brewmaster Stagger"--]] 
L["Buff Bar"] = "Barre d'améliorations"
L["BUFF BLACKLIST"] = "LISTE NOIRE D'AMÉLIORATIONS"
L["Buff Dropped"] = "Amélioration perdue"
L["Buff Filters"] = "Filtres d'améliorations"
L["Buff Icon"] = "Icône d'amélioration"
L["Buff Icons"] = "Icônes d'Améliorations"
L["Buff Icons Click-Through"] = "Améliorations cliquables à travers"
L["Buff Tooltips"] = "Infobulles des améliorations"
L["Buffs"] = "Améliorations"
L["Buffs are disabled. Aura Designer is managing your auras."] = "Les buffs sont désactivés. Aura Designer gère vos auras."
L["Buffs flagged by Blizzard to show up on raid frames."] = "Buffs signalés par Blizzard pour apparaître sur les images de raid."
L["Buffs flagged to show on raid frames during combat, such as self-cast HoTs."] = "Buffs signalés pour s'afficher sur les images de raid pendant le combat, tels que les HoT auto-lancements."
L["Buffs from your own class, and only when you cast them."] = "Améliorations de votre propre classe, uniquement lorsque vous les lancez."
L["Buffs kept alongside Aura Designer."] = "Améliorations conservées aux côtés du Concepteur d'auras."
L["Buffs that belong to none of the filters above."] = "Améliorations n'appartenant à aucun des filtres ci-dessus."
L["Buffs that can be right-click cancelled."] = "Améliorations qui peuvent être annulées par un clic droit."
L["Buffs that cannot be cancelled by the player."] = "Améliorations qui ne peuvent pas être annulées par le joueur."
L["Buffs to Check (Manual Mode)"] = "Améliorations à vérifier (Mode manuel)"
L["Buffs turned off — Aura Designer is replacing them."] = "Améliorations désactivées — le Concepteur d'auras les remplace."
L["Buffs:"] = "Améliorations :"
L["Bug Fixes"] = "Corrections de bugs"
L["Build and edit your buff filters in the Filter Designer."] = "Créez et modifiez vos filtres d'améliorations dans le Concepteur de filtres."
--[[Translation missing --]]
--[[ L["Building the list of settings..."] = "Building the list of settings..."--]] 
L["Building: "] = "En construction : "
L["Built-In Filters"] = "Filtres intégrés"
L["Built-in filters are curated"] = "Les filtres intégrés sont sélectionnés"
L["Built-in filters can't be renamed or deleted."] = "Les filtres intégrés ne peuvent pas être renommés ni supprimés."
L["Built-in Wizards"] = "Assistants intégrés"
L["By Health %"] = "Par % de vie"
--[[Translation missing --]]
--[[ L["By Me"] = "By Me"--]] 
L["By Power Type"] = "Par type de ressource"
L["Cancel"] = "Annuler"
L["Cancel Fade on Dispellable Debuff"] = "Annuler l'estompage sur l'affaiblissement dissipable"
L["Cancelable"] = "Annulable"
L["Cannot change frame type during combat."] = "Impossible de changer le type de cadre en combat."
L["Cannot delete Default profile."] = "Impossible de supprimer le profil par défaut."
L["Cannot delete the default profile"] = "Impossible de supprimer le profil par défaut"
L["Cannot disable test mode while frames are unlocked. Lock frames first."] = "Impossible de désactiver le mode test lorsque les cadres sont déverrouillés. Verrouillez les d'abord."
L["Cannot Edit"] = "Impossible à modifier"
L["Cannot enter test mode during combat."] = "Impossible de passer en mode test pendant le combat."
L["Cannot rename the default profile"] = "Impossible de renommer le profil par défaut"
L["Cannot switch profiles during combat"] = "Impossible de changer de profil en combat"
L["Cannot toggle arena mode during combat"] = "Impossible de changer le mode arène en combat"
L["Cannot toggle test mode during combat."] = "Impossible de basculer en mode test pendant le combat."
L["Cannot unlock - container doesn't exist!"] = "Impossible de déverrouiller : le conteneur n'existe pas !"
L["Cannot unlock - failed to create mover frame!"] = "Impossible de déverrouiller : échec de la création du cadre de déplacement !"
L["Cannot unlock frames during combat."] = "Impossible de déverrouiller les cadres pendant le combat."
L["Cannot use this action in combat."] = "Impossible d'utiliser cette action en combat."
L["Carrier Text"] = "Texte de porteur"
L["cast a resurrection spell instead."] = "lancez plutôt un sort de résurrection."
--[[Translation missing --]]
--[[ L["Cast Bar"] = "Cast Bar"--]] 
--[[Translation missing --]]
--[[ L["Cast Bar Alpha"] = "Cast Bar Alpha"--]] 
--[[Translation missing --]]
--[[ L["Cast By You"] = "Cast By You"--]] 
L["Cast on DOWN"] = "Incantation à la PRESSION (bas)"
L["Cast on mouse down"] = "Lancer à l'appui du bouton"
--[[Translation missing --]]
--[[ L["Caster Name"] = "Caster Name"--]] 
L["Casting Text"] = "Texte de lancement"
L["CATEGORIES"] = "CATÉGORIES"
L["Categories"] = "Catégories"
L["Categories shown here are hidden from the main debuff bar automatically."] = "Les catégories affichées ici sont automatiquement masquées de la barre d'affaiblissements principale."
L["Category Filters"] = "Filtres de catégories"
L["CC effects like stuns, roots, and incapacitates."] = "Effets CC comme étourdissements, immobilisations et neutralisation."
L["Center"] = "Centre"
L["Center (Horizontal)"] = "Centre (Horizontal)"
L["Center (Vertical)"] = "Centre (Vertical)"
L["Center Left"] = "Centre gauche"
L["Center Mode"] = "Mode centré"
L["Center of Group"] = "Centre du groupe"
L["Center Right"] = "Centre droit"
L["Change this layout's name, or the player range that activates it."] = "Changez le nom de cette mise en page, ou la fourchette de joueurs qui l'active."
--[[Translation missing --]]
--[[ L["Changed from default"] = "Changed from default"--]] 
--[[Translation missing --]]
--[[ L["Changed from preset"] = "Changed from preset"--]] 
--[[Translation missing --]]
--[[ L["Changed in this section"] = "Changed in this section"--]] 
--[[Translation missing --]]
--[[ L["Changed Settings"] = "Changed Settings"--]] 
L["Changelog"] = "Journal des modifications"
--[[Translation missing --]]
--[[ L["Changes stay on the frame you edit. Use it when one part should differ, like buffs in a different spot on Target."] = "Changes stay on the frame you edit. Use it when one part should differ, like buffs in a different spot on Target."--]] 
L["Changes the Blizzard game setting 'nameplateShowOffscreen', which decides whether enemies outside your view still get a nameplate. This feature spots casts by watching the game's enemy nameplates, so with the setting off an enemy casting behind you is missed until you turn to face it — even if you have it targeted. Note that this is a game setting, not a DandersFrames one: it applies to your whole account and changes the game's nameplates everywhere."] = "Modifie le paramètre de jeu Blizzard « nameplateShowOffscreen », qui détermine si les ennemis hors de votre vue conservent un bandeau de nom. Cette fonctionnalité repère les lancements en observant les bandeaux de nom ennemis du jeu ; si le paramètre est désactivé, un ennemi qui lance un sort derrière vous passe inaperçu jusqu'à ce que vous vous tourniez vers lui — même s'il est ciblé. Notez qu'il s'agit d'un paramètre de jeu, pas d'un paramètre de DandersFrames : il s'applique à tout votre compte et modifie les bandeaux de nom du jeu partout."
L[ [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=] ] = [=[Changer la langue de l'addon nécessite un rechargement de l'interface pour prendre effet.

Recharger maintenant ?]=]
L[ [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=] ] = [=[Changer la langue de l'addon nécessite un rechargement de l'interface pour prendre effet.

Recharger maintenant ?]=]
--[[Translation missing --]]
--[[ L[ [=[Changing who draws a unit frame requires a UI reload to take effect.

Reload now?]=] ] = [=[Changing who draws a unit frame requires a UI reload to take effect.

Reload now?]=]--]] 
L["Channel"] = "Canal"
L["Channel:"] = "Canal :"
L["Character"] = "Personnage"
L["Character / text"] = "Caractère / texte"
L["Character Import"] = "Importation de Personnage"
L["Character Imports"] = "Importations de personnage"
--[[Translation missing --]]
--[[ L["Charged Pip"] = "Charged Pip"--]] 
L["Chase"] = "Poursuite"
--[[Translation missing --]]
--[[ L["Choose an aura first."] = "Choose an aura first."--]] 
L["Choose how DandersFrames reads aura data for buffs, debuffs, defensives, and dispel detection."] = "Choisissez comment DandersFrames lit les données d'auras pour les améliorations, affaiblissements, sorts défensifs et la détection de dissipation."
L["Choose Icon"] = "Choisir Icône"
--[[Translation missing --]]
--[[ L["Choose the frame linked to %s. Changing this asks first, then copies %s's shared parts onto it."] = "Choose the frame linked to %s. Changing this asks first, then copies %s's shared parts onto it."--]] 
L["Choose whether to enable the frame border overlay."] = "Choisissez d'activer ou non la superposition de bordure de cadre."
--[[Translation missing --]]
--[[ L["Choose which frame this link starts from. Mirrored parts are flipped relative to this frame."] = "Choose which frame this link starts from. Mirrored parts are flipped relative to this frame."--]] 
L["Choose which groups to display."] = "Choisissez les groupes à afficher."
L["Circle"] = "Cercle"
L["Clamp Mode"] = "Mode restriction (Clamp)"
L["Class"] = "Classe"
--[[Translation missing --]]
--[[ L["Class / Reaction"] = "Class / Reaction"--]] 
--[[Translation missing --]]
--[[ L["Class Buffs (WoW Forever)"] = "Class Buffs (WoW Forever)"--]] 
L["Class Color"] = "Couleur de classe"
L["Class Color Alpha"] = "Opacité de couleur de classe"
L["Class Colors"] = "Couleurs de classe"
--[[Translation missing --]]
--[[ L["Class Cooldowns"] = "Class Cooldowns"--]] 
L["Class Filter"] = "Filtre de classe"
--[[Translation missing --]]
--[[ L["Class Icon"] = "Class Icon"--]] 
--[[Translation missing --]]
--[[ L["Class Options"] = "Class Options"--]] 
L["Class Power"] = "Ressource de classe"
L["Class Power Pips"] = "Points de ressource de classe"
L["Class Priority"] = "Priorité de classe"
--[[Translation missing --]]
--[[ L["Classes"] = "Classes"--]] 
--[[Translation missing --]]
--[[ L["Classes and Cooldowns"] = "Classes and Cooldowns"--]] 
L["Classic"] = "Classique"
--[[Translation missing --]]
--[[ L["Classification"] = "Classification"--]] 
--[[Translation missing --]]
--[[ L["Classification Border"] = "Classification Border"--]] 
--[[Translation missing --]]
--[[ L["Classification Colors"] = "Classification Colors"--]] 
L["Clear"] = "Effacer"
L["Clear All"] = "Tout effacer"
L["Clear All Bindings"] = "Effacer tous les raccourcis"
L["Clear Assignment"] = "Effacer l'attribution"
L["Clear Blizzard Bindings"] = "Effacer les raccourcis Blizzard"
L["Clear Log"] = "Effacer le journal"
L["Clear Log After (Days, 0 = Never)"] = "Effacer le journal après (jours, 0 = jamais)"
L["clear stuck auto-layout overrides"] = "effacer les remplacements de mise en page auto bloqués"
L["Cleared %d override(s) from layout \"%s\":"] = "%d remplacement(s) effacé(s) de la mise en page « %s » :"
L["Clearing is permanent — Blizzard's click-casting bindings cannot be restored afterwards."] = "L'effacement est définitif — les raccourcis de sort au clic de Blizzard ne pourront pas être restaurés ensuite."
L["Clears this layout's Aura Designer preset override so it follows your global Aura Designer preset."] = "Efface le remplacement du préréglage du Concepteur d'auras de cette mise en page afin qu'elle suive votre préréglage global du Concepteur d'auras."
L["Click"] = "Clic"
L["Click %sEdit Settings%s on a profile to customise it. This takes you to the settings tabs with an editing banner at the top. While editing, any setting you change is stored as an override for that profile only."] = "Cliquez sur %sModifier les paramètres%s sur un profil pour le personnaliser. Cela vous amène aux onglets de paramètres avec une bannière d'édition en haut. Lors de l'édition, tout paramètre que vous modifiez est stocké comme remplacement pour ce profil uniquement."
L["Click %sExit Editing%s when done. Your overrides are saved to the profile. If you change a setting back to match global, the override is automatically removed."] = "Cliquez sur %sQuitter l'édition%s lorsque vous avez terminé. Vos remplacements sont enregistrés dans le profil. Si vous modifiez un paramètre pour qu'il corresponde à global, le remplacement est automatiquement supprimé."
L["Click a color swatch to open the color picker. These settings are shared across party and raid frames."] = "Cliquez sur une couleur pour ouvrir le sélecteur de couleurs. Ces paramètres sont partagés entre les cadres de groupe et de raid."
L["Click a setting to link it to your wizard"] = "Cliquez sur un paramètre pour le lier à votre assistant"
--[[Translation missing --]]
--[[ L["Click and hold to reset to the default"] = "Click and hold to reset to the default"--]] 
--[[Translation missing --]]
--[[ L["Click and hold to reset to the preset"] = "Click and hold to reset to the preset"--]] 
--[[Translation missing --]]
--[[ L["Click and hold to reset to your global value"] = "Click and hold to reset to your global value"--]] 
--[[Translation missing --]]
--[[ L["Click casting is not available."] = "Click casting is not available."--]] 
L["Click icon to copy path • Icons are white and can be tinted with SetVertexColor()"] = "Cliquez sur une icône pour copier son chemin • Les icônes sont blanches et peuvent être teintées avec SetVertexColor()"
L["Click item slot to bind"] = "Cliquez sur l'emplacement d'objet pour lier"
L["Click macro to bind"] = "Cliquez sur la macro pour lier"
L["Click or drag a spell onto the frame to place it"] = "Cliquez ou glissez un sort sur le cadre pour le placer"
L["Click 'Save' to add current color"] = "Cliquez sur « Enregistrer » pour ajouter la couleur actuelle"
L["Click spell to bind"] = "Cliquez sur le sort pour le lier"
L["Click to assign a profile that activates"] = "Cliquez pour attribuer un profil qui s'active"
L["Click to assign a specific profile"] = "Cliquez pour attribuer un profil spécifique"
L["Click to bind..."] = "Cliquez pour lier..."
L["Click to change assignment"] = "Cliquez pour changer l'attribution"
L["Click to copy texture path"] = "Cliquez pour copier le chemin de la texture"
L["Click to cycle through steps"] = "Cliquez pour parcourir les étapes"
L["Click to edit"] = "Cliquez pour modifier"
L["Click to edit range"] = "Cliquez pour modifier la portée"
L["Click to open settings"] = "Cliquez pour ouvrir les paramètres"
L["Click to open the position panel"] = "Cliquez pour ouvrir le panneau de position"
L["Click to set branch target"] = "Cliquez pour définir la cible de la branche"
--[[Translation missing --]]
--[[ L["Click to show the full banner on the page again."] = "Click to show the full banner on the page again."--]] 
--[[Translation missing --]]
--[[ L["Click to stop watching this player."] = "Click to stop watching this player."--]] 
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = [=[Cliquez pour synchroniser les paramètres de groupe et de raid %s.
Les modifications apportées dans un mode s'appliqueront automatiquement à l'autre.]=]
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = [=[Cliquez pour synchroniser les paramètres de groupe et de raid %s.
Les modifications apportées dans un mode s'appliqueront automatiquement à l'autre.]=]
L["Click to toggle"] = "Cliquez pour basculer"
--[[Translation missing --]]
--[[ L["Click to watch this player."] = "Click to watch this player."--]] 
--[[Translation missing --]]
--[[ L["Click-cast bindings for every frame."] = "Click-cast bindings for every frame."--]] 
--[[Translation missing --]]
--[[ L["Click-Cast Profile"] = "Click-Cast Profile"--]] 
L["Click-cast profile: %s"] = "Profil de Click-cast : %s"
L["Click-Cast Profiles"] = "Profils de sort au clic"
--[[Translation missing --]]
--[[ L["Click-cast profiles are managed on the Profiles page."] = "Click-cast profiles are managed on the Profiles page."--]] 
--[[Translation missing --]]
--[[ L["Click-cast profiles are saved per class and switch with your talent loadout. They are separate from the profiles on the Manage page."] = "Click-cast profiles are saved per class and switch with your talent loadout. They are separate from the profiles on the Manage page."--]] 
L["Click-Casting"] = "Click-Casting (lancement de sorts au clic)"
L["Click-Casting Addon Conflict"] = "Conflit d'Addon Click-Casting"
L["Click-casting binding apply, hover, PreClick state"] = "Application des raccourcis de sort au clic, survol, état PreClick"
L[ [=[Click-casting changes require a UI reload to take effect.

Reload now?]=] ] = [=[Les changements de sort au clic nécessitent un rechargement de l'interface pour prendre effet.

Recharger maintenant ?]=]
L[ [=[Click-casting changes require a UI reload to take effect.

Reload now?]=] ] = [=[Les changements de sort au clic nécessitent un rechargement de l'interface pour prendre effet.

Recharger maintenant ?]=]
--[[Translation missing --]]
--[[ L["Click-casting conflicts with %s"] = "Click-casting conflicts with %s"--]] 
--[[Translation missing --]]
--[[ L["Click-casting conflicts with another addon"] = "Click-casting conflicts with another addon"--]] 
L["Click-casting on a unit frame fires when you press the mouse button (down) instead of releasing it (up). Applies to mouse clicks on frames only — keyboard binds are unaffected."] = "Le sort au clic sur un cadre d'unité se déclenche lorsque vous appuyez sur le bouton de la souris (down) plutôt qu'en le relâchant (up). S'applique uniquement aux clics de souris sur les cadres — les raccourcis clavier ne sont pas affectés."
L["Click-casting will be disabled only while flying."] = "Le sort au clic sera désactivé uniquement en vol."
L["Click-casting will be disabled while mounted/flying."] = "Le sort au clic sera désactivé en monture/en vol."
L["Click-casting will no longer change your target."] = "Le sort au clic ne changera plus votre cible."
L["Click-casting will now also target the unit you cast on."] = "Le sort au clic ciblera désormais aussi l'unité sur laquelle vous lancez le sort."
L["Click-casting will stay active while flying."] = "Le sort au clic restera actif en vol."
L["Click-casting will stay active while mounted/flying."] = "Le sort au clic restera actif en monture/en vol."
L["Click-Through Icons"] = "Icônes cliquables à travers"
L["Clip Border to Frame"] = "Couper la bordure au cadre"
L["Clip Health Bar"] = "Rogner la barre de vie"
L["Clock"] = "Horloge"
L["Close"] = "Fermer"
--[[Translation missing --]]
--[[ L["Closed"] = "Closed"--]] 
--[[Translation missing --]]
--[[ L["Closed shows each tip as a small icon: hover it to read the tip, click it to open. Hidden removes tips entirely. Notices about what is happening now still show until you close them."] = "Closed shows each tip as a small icon: hover it to read the tip, click it to open. Hidden removes tips entirely. Notices about what is happening now still show until you close them."--]] 
L["Cmd + Left Click unavailable on Mac"] = "Cmd + Clic gauche indisponible sur Mac"
--[[Translation missing --]]
--[[ L["Collapse All"] = "Collapse All"--]] 
L["Color"] = "Couleur"
L["Color already saved"] = "Couleur déjà enregistrée"
L["Color and opacity of the empty/inactive pips."] = "Couleur et opacité des points de ressources vides/inactifs."
L["Color Bar by Duration"] = "Colorer la barre selon la durée"
L["Color by Aura Type"] = "Couleur selon le type d'aura"
--[[Translation missing --]]
--[[ L["Color by Class"] = "Color by Class"--]] 
L["Color by Dispel Type"] = "Colorer selon le type de dissipation"
L["Color by Time"] = "Colorer selon le temps"
L["Color by Time Remaining"] = "Colorer selon le temps restant"
L["Color deleted: %s"] = "Couleur supprimée : %s"
L["Color Duration by Time"] = "Colorer la durée selon le temps"
L["Color Mode"] = "Mode de couleur"
L["Color Name Text"] = "Colorer le nom"
L["Color Picker"] = "Sélecteur de couleur"
L["Color picker hook installed"] = "Crochet du sélecteur de couleur installé"
L["Color picker hook removed"] = "Crochet du sélecteur de couleur retiré"
L["Color saved: %s"] = "Couleur enregistrée : %s"
L["Color shown when in combat to indicate the handle is locked."] = "Couleur affichée en combat pour indiquer que l'ancre est verrouillée."
--[[Translation missing --]]
--[[ L["Color the frame's border by the unit's classification, using the Classification Colors."] = "Color the frame's border by the unit's classification, using the Classification Colors."--]] 
L["Color this stop by each unit's own class."] = "Colorer ce point selon la classe propre à chaque unité."
L["Colors"] = "Couleurs"
L["Colors appear here when you apply them"] = "Les couleurs apparaissent ici lorsque vous les appliquez"
L["Colors page"] = "Page des couleurs"
L["Colour picker handover to/from Blizzard's picker"] = "Transfert du sélecteur de couleur vers/depuis celui de Blizzard"
L["Colours for each dispel type, used by the dispel overlay and the debuff-icon border (when Color by Dispel Type is on). Reset restores the game's colours."] = "Couleurs pour chaque type de dissipation, utilisées par la superposition de dissipation et la bordure des icônes d'affaiblissement (lorsque Couleur selon le type de dissipation est activé). Réinitialiser restaure les couleurs du jeu."
L["Column Growth"] = "Croissance des colonnes"
L["Column Spacing"] = "Espacement des colonnes"
L["Columns"] = "Colonnes"
L["Columns Grow From"] = "Les colonnes croissent de"
L["Combat"] = "Combat"
L["Combat Color"] = "Couleur de Combat"
L["Combat Icon"] = "Icône de combat"
L["Combat Limitation: All groups will not update with new players that join mid-combat."] = "Limitation en combat : Les groupes ne seront pas mis à jour pour les joueurs rejoignant en cours de combat."
--[[Translation missing --]]
--[[ L["Combat Limitation: Players who join during combat appear when combat ends."] = "Combat Limitation: Players who join during combat appear when combat ends."--]] 
--[[Translation missing --]]
--[[ L["Combat Limitation: Players who join your group during combat appear when combat ends."] = "Combat Limitation: Players who join your group during combat appear when combat ends."--]] 
--[[Translation missing --]]
--[[ L["Combat Limitation: With Hide from Main Frames on, players who join during combat appear when combat ends."] = "Combat Limitation: With Hide from Main Frames on, players who join during combat appear when combat ends."--]] 
L["Combat Limitation: Your group will not update with new players that join mid-combat."] = "Limitation en combat : Votre groupe ne sera pas mis à jour pour les joueurs rejoignant en cours de combat."
L["Combat Mode"] = "Mode de combat"
L["Combat Only"] = "En combat uniquement"
--[[Translation missing --]]
--[[ L["Coming in a later update."] = "Coming in a later update."--]] 
--[[Translation missing --]]
--[[ L["Coming soon"] = "Coming soon"--]] 
L["Command + Left Click bindings do not work on macOS. "] = "Les raccourcis Command + Clic gauche ne fonctionnent pas sous macOS. "
L["Compact"] = "Compact"
L["Compatible (%d)"] = "Compatible (%d)"
L["Compatible Bindings"] = "Raccourcis compatibles"
L["Compatible Only"] = "Compatibles uniquement"
L["Completely enable or disable the Party or Raid frame system. Disabled modes are never created, consuming zero performance in the background. Requires a UI reload to apply."] = "Active ou désactive complètement le système de cadres de groupe ou de raid. Les modes désactivés ne sont jamais créés et ne consomment aucune performance en arrière-plan. Nécessite un rechargement de l'interface pour s'appliquer."
L["Condition"] = "Condition"
L["Confirm"] = "Confirmer"
L["Conflict warning disabled. Both addons will remain enabled."] = "Avertissement de conflit désactivé. Les deux addons resteront activés."
L["Console"] = "Console"
L["console page"] = "page de la console"
L["Consumables"] = "Consommables"
L["Consumables (Drag items here)"] = "Consommables (glissez les objets ici)"
L["Container"] = "Conteneur"
L["Contains"] = "Contient"
L["Contains: matches any character whose name contains this text."] = "Contient : correspond à tout personnage dont le nom contient ce texte."
L["Content"] = "Contenu"
L["Content type filters configured in Party tab."] = "Filtres de type de contenu configurés dans l'onglet Groupe."
L["Content Types"] = "Types de contenu"
L["Content:"] = "Contenu :"
L["Control"] = "Ctrl"
L["Controls Blizzard's debuff filtering (affects our display too)."] = "Contrôle le filtre d'affaiblissements de Blizzard (affecte aussi notre affichage)."
L["Controls how multiple defensive icons are arranged when using Direct aura mode."] = "Contrôle comment les icônes défensives sont arrangées en utilisant le mode d'aura Direct."
L["Controls how multiple defensive icons are arranged."] = "Détermine la disposition des icônes défensives multiples."
--[[Translation missing --]]
--[[ L["Cooldown Icons"] = "Cooldown Icons"--]] 
L["Copied %d settings from %s to %s."] = "%d paramètres copiés de %s vers %s."
L["Copied settings from %s to %s."] = "Paramètres copiés de %s vers %s."
L["Copied: "] = "Copié : "
L["Copies these settings from %s to %s."] = "Copie ces paramètres de %s vers %s."
L["Copy"] = "Copier"
L["Copy %s Settings"] = "Copier les paramètres %s"
--[[Translation missing --]]
--[[ L["Copy %s settings from %s to %s?"] = "Copy %s settings from %s to %s?"--]] 
L["Copy %s settings to %s?"] = "Copier les paramètres %s vers %s ?"
--[[Translation missing --]]
--[[ L["Copy All"] = "Copy All"--]] 
L["Copy all settings between Party and Raid modes."] = "Copier tous les paramètres entre les modes Groupe et Raid."
L["COPY APPEARANCE FROM"] = "COPIER L'APPARENCE DE"
--[[Translation missing --]]
--[[ L["Copy as Text"] = "Copy as Text"--]] 
--[[Translation missing --]]
--[[ L["Copy from..."] = "Copy from..."--]] 
L["Copy hex to clipboard"] = "Copier le code hexadécimal dans le presse-papiers"
L["Copy Layout"] = "Copier la disposition"
L[ [=[Copy Party settings to Raid?

This will overwrite all Raid settings with your current Party settings.]=] ] = [=[Copier les paramètres de groupe vers le raid ? 

Ceci écrasera tous les paramètres de raid avec vos paramètres de groupe actuels.]=]
L[ [=[Copy Party settings to Raid?

This will overwrite all Raid settings with your current Party settings.]=] ] = [=[Copier les paramètres de groupe vers le raid ? 

Ceci écrasera tous les paramètres de raid avec vos paramètres de groupe actuels.]=]
L["Copy Profile"] = "Copier le profil"
L[ [=[Copy Raid settings to Party?

This will overwrite all Party settings with your current Raid settings.]=] ] = [=[Copier les paramètres de raid vers le groupe ? 

Ceci écrasera tous les paramètres de groupe avec vos paramètres de raid actuels.]=]
L[ [=[Copy Raid settings to Party?

This will overwrite all Party settings with your current Raid settings.]=] ] = [=[Copier les paramètres de raid vers le groupe ? 

Ceci écrasera tous les paramètres de groupe avec vos paramètres de raid actuels.]=]
L["Copy Settings"] = "Copier les paramètres"
L["Copy Settings to %s"] = "Copier les paramètres vers %s"
L["Copy the string below to share this wizard:"] = "Copiez la chaîne de caractères ci-dessous pour partager cet assistant :"
L["Copy this string to share this filter. It will import as a custom filter."] = "Copiez cette chaîne pour partager ce filtre. Il sera importé comme filtre personnalisé."
L["Copy this string to share this filter:"] = "Copiez cette chaîne pour partager ce filtre :"
L["Copy this string to share your profile:"] = "Copiez la chaîne de caractères pour partager votre profil :"
L["Copy To"] = "Copier vers"
L["Copy to Clipboard"] = "Copier dans le presse-papiers"
L["Copy to Party"] = "Copier vers le groupe"
L["Copy to Raid"] = "Copier vers le raid"
--[[Translation missing --]]
--[[ L["Copy to..."] = "Copy to..."--]] 
--[[Translation missing --]]
--[[ L["Corner and offsets of each icon."] = "Corner and offsets of each icon."--]] 
--[[Translation missing --]]
--[[ L["Corner and offsets of the PvP and elite/rare icons."] = "Corner and offsets of the PvP and elite/rare icons."--]] 
L["Corner Length"] = "Longueur d'angle"
L["Corners Only"] = "Angles uniquement"
L["Covers both normal debuffs and boss debuffs (private auras). Limited customisation."] = "Couvre à la fois les affaiblissements normaux et les affaiblissements de boss (auras privées). Personnalisation limitée."
L["Create"] = "Créer"
L["Create a simple macro without opening the full editor."] = "Créez une macro simple sans ouvrir l'éditeur complet."
L["Create and manage setup wizards that guide users through configuring addon settings. Wizards can be shared with others via import/export strings."] = "Créez et gérez des assistants de configuration qui guident les utilisateurs dans la configuration des paramètres du module complémentaire. Les assistants peuvent être partagés avec d’autres via des chaînes d’importation/exportation."
L["Create Custom Macro"] = "Créer une Macro personnalisée"
L["Create Empty"] = "Créer vide"
L["Create Filter"] = "Créer un filtre"
L["Create Layout"] = "Créer une Disposition"
L["Create layouts below for different player ranges within each content type. Layouts only store settings that %sdiffer%s from your global settings — everything else is inherited automatically."] = "Créez des mises en page ci-dessous pour différentes gammes de lecteurs au sein de chaque type de contenu. Les mises en page stockent uniquement les paramètres qui %sdiffèrent%s de vos paramètres globaux ; tout le reste est hérité automatiquement."
L["Create Macro"] = "Créer Macro"
L["Create New Profile"] = "Créer un nouveau profil"
L["Create new profile '"] = "Créer un nouveau profil « "
L["Create separate frame groups to pin specific players like tanks, healers, or key raid members, or to track NPC frames. Add players using the Members tab."] = "Créez des groupes de cadres séparés pour épingler des joueurs spécifiques comme les tanks, les soigneurs ou les membres clés du raid, ou pour suivre des cadres de PNJ. Ajoutez des joueurs depuis l'onglet Membres."
L["Create separate frame groups to pin specific players like tanks, healers, or key raid members. Drag players from your group roster to add them."] = "Créez des cadres de groupes séparés pour épingler des joueurs spécifiques comme les tanks, soigneurs ou membres clés du raid. Glissez les joueurs de la liste de groupe pour les ajouter."
--[[Translation missing --]]
--[[ L["Create, duplicate, rename or delete a template."] = "Create, duplicate, rename or delete a template."--]] 
L["Created new profile: %s"] = "Nouveau profil créé : %s"
L["Created profile: %s"] = "Profil créé : %s"
L["created when you switch to a talent loadout that"] = "créé lorsque vous passez à un plan de spécialisation qui"
L["Crisp Font Rendering (SDF)"] = "Rendu de police net (SDF)"
L["Crowd Control"] = "Contrôle de foule (CC)"
L["Current / Max"] = "Actuel / Max"
L["Current Health"] = "Vie actuelle"
L["Current HP"] = "PV actuels"
L["Current Power"] = "Ressource actuelle"
L["Current Profile"] = "Profil actuel"
L["CURRENT STATUS"] = "STATUT ACTUEL"
--[[Translation missing --]]
--[[ L["Current: %s"] = "Current: %s"--]] 
L["Currently can't track: %s"] = "Impossible de suivre actuellement : %s"
L["Currently: Percent. Click for Seconds."] = "Actuellement : Pourcentage. Cliquez pour les Secondes."
L["Currently: Seconds. Click for Percent."] = "Actuellement : Secondes. Cliquez pour le Pourcentage."
L["Curse"] = "Malédiction"
--[[Translation missing --]]
--[[ L["Curse debuffs, whoever can dispel them."] = "Curse debuffs, whoever can dispel them."--]] 
L["Cursor"] = "Curseur"
L["Custom"] = "Personnalisé"
L["Custom Border"] = "Bordure personnalisée"
L["Custom buff and frame effect indicators"] = "Améliorations personnalisées et indicateurs d'effet de cadre"
L["Custom Buff Filters"] = "Filtres d'améliorations personnalisés"
L["Custom Color"] = "Couleur personnalisée"
L["Custom Dead Background"] = "Fond personnalisé de mort"
L["Custom Dispel Colors"] = "Couleurs d'interruption personnalisées"
L["Custom Health Color"] = "Couleur de vie personnalisée"
L["Custom Macro"] = "Macro personnalisée"
L["Custom Macros"] = "Macros personnalisées"
L["Custom name, health and status text"] = "Texte personnalisé de nom, de vie et de statut"
L["Custom Power Color"] = "Couleur de ressource personnalisée"
L["Custom Sound Path"] = "Chemin de son personnalisé"
L["Custom Spell ID"] = "ID de sort personnalisé"
L["Custom Static Text"] = "Texte statique personnalisé"
L["Custom Text"] = "Texte personnalisé"
L["Customise"] = "Personnaliser"
L["Customize class colors used throughout DandersFrames. Changes apply to health bars, name text, borders, and all other class-colored elements."] = "Personnaliser les couleurs de classe de DandersFrames. S'applique aux barres de vie, noms, bordures, etc."
L["Customize duration colors on the %s."] = "Personnalisez les couleurs de durée sur %s."
L["Customize resource bar colors per power type. Shared across party and raid frames."] = "Personnaliser les couleurs des barres de ressources par type de pouvoir. Partagé entre les défis de groupe et raid."
L["Customize role colors used by any border whose Color Source is set to Role. Applies to Tank, Healer, and Damager assignments."] = "Personnalisez les couleurs de rôle utilisées par toute bordure dont la source de couleur est réglée sur Rôle. S'applique aux attributions Tank, Soigneur et Dégâts."
L["Cut"] = "Couper"
L["Cycle Next CC Profile"] = "Profil de click-cast suivant"
L["Cycle Next Profile"] = "Profil suivant"
L["Damage"] = "Dégât"
L["Damager"] = "Dégâts"
L["DandersFrames Auto-Profile Overrides:"] = "Surcharges de profils automatique DandersFrames :"
L["DandersFrames Color Picker"] = "Sélecteur de couleur DandersFrames"
L[ [=[DandersFrames doesn't support this version of the game.

This build is made for World of Warcraft 12.1. Please install the version that matches your client from CurseForge or Wago.]=] ] = [=[DandersFrames ne prend pas en charge cette version du jeu. 

Cette version est conçue pour World of Warcraft 12.1. Veuillez installer la version correspondant à votre client depuis CurseForge ou Wago.]=]
L[ [=[DandersFrames doesn't support this version of the game.

This build is made for World of Warcraft 12.1. Please install the version that matches your client from CurseForge or Wago.]=] ] = [=[DandersFrames ne prend pas en charge cette version du jeu. 

Cette version est conçue pour World of Warcraft 12.1. Veuillez installer la version correspondant à votre client depuis CurseForge ou Wago.]=]
L["DandersFrames for normal dispels, Blizzard for boss debuffs (private auras). Recommended."] = "DandersFrames pour les dissipations normales, Blizzard pour les affaiblissements de boss (auras privées). Recommandé."
L["DandersFrames Mode"] = "Mode DandersFrames"
--[[Translation missing --]]
--[[ L[ [=[DandersFrames now has Unit Frames: player, target, focus, pet and boss frames.

Would you like to try them? Yes turns them on and reloads your UI. You can turn them on or off any time from the Modules page.]=] ] = [=[DandersFrames now has Unit Frames: player, target, focus, pet and boss frames.

Would you like to try them? Yes turns them on and reloads your UI. You can turn them on or off any time from the Modules page.]=]--]] 
L["DandersFrames Overlay"] = "Superposition DandersFrames"
L["DandersFrames overlay handles all normal dispellable debuffs with full customisation. Boss debuffs (private auras) are not covered."] = "La superposition DandersFrames gère tous les affaiblissements dissipables normaux avec une personnalisation complète. Les affaiblissements de boss (auras privées) ne sont pas couverts."
L["DandersFrames overlay shows for normal dispellable debuffs. Blizzard overlay activates only when a boss debuff (private aura) is present — private auras are invisible to addons, so only Blizzard can show them."] = "La superposition DandersFrames s'affiche pour les affaiblissements dissipables normaux. La superposition Blizzard s'active uniquement en présence d'un affaiblissement de boss (aura privée) — les auras privées sont invisibles pour les addons, donc seul Blizzard peut les afficher."
--[[Translation missing --]]
--[[ L["DandersMover is disabled"] = "DandersMover is disabled"--]] 
L["DandersMover is disabled. Re-enable it in the AddOns list, or turn on Enable Permanent Mover under Frame options for a basic drag handle."] = "DandersMover est désactivé. Réactivez-le dans la liste des addons, ou activez « Activer l'ancre de déplacement permanente » dans les options de cadre pour une poignée de déplacement basique."
L["Darken Amount"] = "Quantité d'assombrissement"
L["Darken Behind Gradient"] = "Assombrir l'arrière du dégradé"
L["Darken Effect"] = "Effet d'assombrissement"
L["Dashed Border"] = "Bordure en pointillés"
L["Dead"] = "Mort"
L["Dead / Offline / Ghost"] = "Mort / Hors ligne / Fantôme"
--[[Translation missing --]]
--[[ L["Dead / Offline / Ghost / AFK"] = "Dead / Offline / Ghost / AFK"--]] 
L["Dead + In combat: Cast Battle Res (Rebirth, etc.)"] = "Mort + En combat : Lancer Résurrection de combat (Renaissance, etc.)"
L["Dead + Out of combat: Cast Mass Res or normal Res"] = "Mort + Hors combat : Lancer Résurrection de masse ou Résurrection normale"
L["Dead Background Color"] = "Couleur de fond (Mort)"
L["Dead/Offline Fading"] = "Estompage Mort/Hors ligne"
L["Death Knight"] = "Chevalier de la Mort"
--[[Translation missing --]]
--[[ L["Death Knight Runes"] = "Death Knight Runes"--]] 
L["Debuff Bar"] = "Barre d'affaiblissements"
L["Debuff Blacklist"] = "Liste noire d'affaiblissements"
L["DEBUFF BLACKLIST"] = "LISTE NOIRE D'AFFAIBLISSEMENTS"
L["Debuff Filters"] = "Filtres d'affaiblissements"
L["Debuff Group"] = "Groupe d'affaiblissements"
L["DEBUFF GROUPS"] = "GROUPES D'AFFAIBLISSEMENTS"
L["Debuff Icon"] = "Icône d'affaiblissement"
L["Debuff Icons"] = "Icônes d'affaiblissement"
L["Debuff Icons Click-Through"] = "Icônes d'affaiblissement Cliquables à travers"
L["Debuff rows are set up on the Debuffs tab."] = "Les rangées d'affaiblissements se configurent dans l'onglet Affaiblissements."
L["Debuff Tooltips"] = "Infobulles d'affaiblissements"
L["Debuffs"] = "Affaiblissements"
--[[Translation missing --]]
--[[ L["Debuffs a player or their pet applied, including you: Sated, Forbearance and the like. Show adds them; Hide removes them."] = "Debuffs a player or their pet applied, including you: Sated, Forbearance and the like. Show adds them; Hide removes them."--]] 
L["Debuffs applied by dungeon and raid bosses."] = "Affaiblissements appliqués par les boss de donjon et de raid."
L["Debuffs applied by enemies and the environment, never by a player or their pet. Use it to keep boss and trash effects while dropping player-cast clutter such as Sated or Forbearance."] = "Affaiblissements appliqués par les ennemis et l'environnement, jamais par un joueur ou son familier. Utilisez-le pour conserver les effets de boss et de trash tout en éliminant l'encombrement des effets lancés par des joueurs comme Rassasié ou Rémission."
L["Debuffs Blizzard flags as high priority."] = "Affaiblissements que Blizzard marque comme haute priorité."
--[[Translation missing --]]
--[[ L["Debuffs Blizzard flags as important (its IMPORTANT filter). Not the same set as the Highlight card, which marks boss, role and priority debuffs."] = "Debuffs Blizzard flags as important (its IMPORTANT filter). Not the same set as the Highlight card, which marks boss, role and priority debuffs."--]] 
L["Debuffs Blizzard flags as important for your role."] = "Affaiblissements que Blizzard marque comme importants pour votre rôle."
--[[Translation missing --]]
--[[ L["Debuffs Blizzard flags to show on raid frames in combat."] = "Debuffs Blizzard flags to show on raid frames in combat."--]] 
--[[Translation missing --]]
--[[ L["Debuffs no player or pet applied: from bosses, mobs and the environment. Show adds them; Hide removes them, leaving only player-cast debuffs."] = "Debuffs no player or pet applied: from bosses, mobs and the environment. Show adds them; Hide removes them, leaving only player-cast debuffs."--]] 
L["Debuffs relevant during combat in a raid context."] = "Affaiblissements pertinents en combat dans un contexte de raid."
L["Debuffs relevant in a raid context."] = "Affaiblissements pertinents dans un contexte de raid."
L["Debuffs that can be dispelled. Use the dropdown below to choose which dispels count."] = "Affaiblissements dissipables. Utilisez le menu déroulant ci-dessous pour choisir quelles dissipations comptent."
L["Debuffs that can be dispelled. Which dispels count is set just below."] = "Affaiblissements dissipables. Les dissipations prises en compte se règlent juste en dessous."
--[[Translation missing --]]
--[[ L["Debuffs you or your pet applied. Show adds them; Hide removes them."] = "Debuffs you or your pet applied. Show adds them; Hide removes them."--]] 
L["Debuffs your current character can dispel."] = "Affaiblissements que votre personnage actuel peut dissiper."
--[[Translation missing --]]
--[[ L["debuffs your current spec can remove."] = "debuffs your current spec can remove."--]] 
L["Debuffs:"] = "Affaiblissements :"
L["Debug"] = "Débogage"
L["debug commands"] = "commandes de débogage"
L["Debug Console"] = "Console de débogage"
L["Debug console module not loaded."] = "Module de console de débogage non chargé."
L["Debug Log Export (Filtered)"] = "Exportation de journal de débogage (Filtré)"
L["Debug Log Export (part %d of %d)"] = "Export du journal de débogage (partie %d sur %d)"
L["Debug logging"] = "Journalisation de débogage"
L["Debug logging %s"] = "Journalisation de débogage %s"
--[[Translation missing --]]
--[[ L["Debug logging is on"] = "Debug logging is on"--]] 
L["Debug mode %s"] = "Mode débogage %s"
L["Debug Mode (print to chat)"] = "Mode débogage (impression dans le chat)"
L["Decimal Places"] = "Décimales"
--[[Translation missing --]]
--[[ L["Decimals"] = "Decimals"--]] 
L["Declined Text"] = "Texte de refus"
L["Deduplication"] = "Déduplication"
L["Default"] = "Par défaut"
L["Default (Slot Order)"] = "Défaut (Ordre d'apparition)"
L["Default Frame Level"] = "Niveau du cadre par défaut"
L["Default Frame Strata"] = "Strate du cadre par défaut"
L["Default Icon Size"] = "Taille d'icône par défaut"
L["Default Scale"] = "Échelle par défaut"
--[[Translation missing --]]
--[[ L["Default: %s"] = "Default: %s"--]] 
L["Defensive buffs from other players, like Pain Suppression or Blessing of Sacrifice."] = "Améliorations défensives provenant d'autres joueurs (par ex. Suppression de la douleur)."
L["Defensive Filters"] = "Filtres défensifs"
L["Defensive Icon"] = "Icône Défensive"
L["Defensive Icon Alpha"] = "Opacité de l'icône défensive"
L["Defensive Icon Click-Through"] = "L'icône défensive est cliquable à travers"
L["Defensive Icon Tooltips"] = "Infobulles des icônes défensives"
L["Defensives"] = "Défensifs"
L["Defensives:"] = "Défensifs :"
L["Del"] = "Suppr"
L["Delete"] = "Supprimer"
L["Delete Binding"] = "Supprimer le raccourci"
L["Delete binding for %s?"] = "Supprimer le raccourci pour %s ?"
L["Delete Current Profile"] = "Supprimer Profil Actuel"
L["Delete Filter"] = "Supprimer le filtre"
L["Delete filter \"%s\"? It will also be removed from every profile that uses it."] = "Supprimer le filtre « %s » ? Il sera également retiré de tous les profils qui l'utilisent."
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
L["Delete layout \"%s\"?"] = "Supprimer la mise en page « %s » ?"
L["Delete Macro"] = "Supprimer la macro"
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = [=[Supprimer la macro '%s' ?
Tous les raccourcis utilisant cette macro seront supprimés.]=]
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = [=[Supprimer la macro '%s' ?
Tous les raccourcis utilisant cette macro seront supprimés.]=]
L["Delete preset \"%s\"? Anything using it reverts to Default."] = "Supprimer le préréglage « %s » ? Tout ce qui l'utilise reviendra à Par défaut."
L["Delete Profile"] = "Supprimer le profil"
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = [=[Supprimer le profil '%s' ?

Cette action ne peut pas être annulée.]=]
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = [=[Supprimer le profil '%s' ?

Cette action ne peut pas être annulée.]=]
L["Delete Step"] = "Supprimer l'étape"
L["Delete Template"] = "Supprimer le modèle"
L["Delete template \"%s\"? Anything using it reverts to Default."] = "Supprimer le modèle « %s » ? Tout ce qui l'utilise reviendra à Par défaut."
L["Delete Text Element"] = "Supprimer l'élément de texte"
L["Delete this text element?"] = "Supprimer cet élément de texte ?"
L["Deleted Filter"] = "Filtre supprimé"
L["Deleted profile: %s"] = "Profil supprimé : %s"
L["Demon Hunter"] = "Chasseur de démons"
--[[Translation missing --]]
--[[ L["Desaturate When Dead"] = "Desaturate When Dead"--]] 
L["Desaturate When Missing"] = "Désaturer lorsque manquant"
L["Description"] = "Description"
L["Description (optional)"] = "Description (optionnelle)"
--[[Translation missing --]]
--[[ L["Detach"] = "Detach"--]] 
--[[Translation missing --]]
--[[ L["Detached"] = "Detached"--]] 
--[[Translation missing --]]
--[[ L["Detached or attached, and latency (Player only)."] = "Detached or attached, and latency (Player only)."--]] 
L["Detailed"] = "Détaillé"
L["dev build"] = "version de développement"
L["Dev tools (alpha/beta builds only)"] = "Outils de développement (versions alpha/bêta uniquement)"
L["DF Chase"] = "DF Poursuite"
L["DF Dash"] = "DF Tirets"
L["DF Flash"] = "DF Éclair"
L["DF Pixel"] = "DF Pixel"
L["DF Proc"] = "DF Proc"
L["DF Pulsate"] = "DF Pulsation"
L["DF Smooth"] = "DF Lisse"
L["DF Stops"] = "DF Points"
--[[Translation missing --]]
--[[ L["Diagonal Pattern"] = "Diagonal Pattern"--]] 
--[[Translation missing --]]
--[[ L["Diagonal Pattern + Gloss"] = "Diagonal Pattern + Gloss"--]] 
L["Dialog"] = "Dialogue"
L["Different color in pandemic window"] = "Couleur différente dans la fenêtre de pandémie"
--[[Translation missing --]]
--[[ L["Dim on Hover"] = "Dim on Hover"--]] 
--[[Translation missing --]]
--[[ L["Dims a priest's frame while they are in Spirit of Redemption, since heals cannot land on them."] = "Dims a priest's frame while they are in Spirit of Redemption, since heals cannot land on them."--]] 
L["Dims the frame underneath the wash so the dispel colour reads cleanly over a bright class colour or a busy health bar."] = "Assombrit le cadre sous le lavage de couleur pour que la couleur de dissipation ressorte clairement sur une couleur de classe vive ou une barre de vie chargée."
L["Direct API"] = "API Directe"
L["Direction"] = "Direction"
L["Disable"] = "Désactiver"
L["Disable (set to false)"] = "Désactiver (mettre à false)"
L["Disable Blizzard Party Frames"] = "Désactiver les cadres de groupe Blizzard"
L["Disable Blizzard Raid Frames"] = "Désactiver les cadres de raid Blizzard"
L["Disable Buffs"] = "Désactiver Améliorations"
L["Disable in Combat"] = "Désactiver en Combat"
L["Disable in PvP"] = "Désactiver en JcJ"
L["Disable Only While Flying"] = "Désactiver uniquement en vol"
L["Disable only while flying"] = "Désactiver uniquement en vol"
L["Disable Overlay"] = "Désactiver la Superposition"
L["Disable Test Mode"] = "Désactiver le mode test"
L["Disable this if you want to use the same profile"] = "Désactivez ceci si vous voulez utiliser le même profil"
L["Disable While Mounted"] = "Désactiver sur monture"
L["Disable while mounted/flying"] = "Désactiver en monture/vol"
L["Disabled"] = "Désactivé"
L["disabled"] = "désactivé"
L["Disabled — WoW API Change"] = "Désactivé — changement d'API WoW"
L[ [=[Disabling or enabling the Blizzard frames requires a UI reload to take full effect.

Reload now?]=] ] = [=[Désactiver ou activer les cadres Blizzard nécessite un rechargement de l'interface pour prendre pleinement effet. 

Recharger maintenant ?]=]
L[ [=[Disabling or enabling the Blizzard frames requires a UI reload to take full effect.

Reload now?]=] ] = [=[Désactiver ou activer les cadres Blizzard nécessite un rechargement de l'interface pour prendre pleinement effet. 

Recharger maintenant ?]=]
L["Discovered"] = "Découvert"
L["Disease"] = "Maladie"
--[[Translation missing --]]
--[[ L["Disease debuffs, whoever can dispel them."] = "Disease debuffs, whoever can dispel them."--]] 
--[[Translation missing --]]
--[[ L["Dismiss"] = "Dismiss"--]] 
L["Dispel"] = "Dissipation"
L["Dispel Border Inset"] = "Retrait de la bordure de dissipation"
L["Dispel Detection"] = "Détection de dissipation"
L["Dispel Overlay"] = "Superposition de Dissipation"
L["Dispel Overlay Alpha"] = "Opacité de la superposition de dissipation"
L["Dispel overlay binds and colour resolution"] = "Liaisons de la superposition de dissipation et résolution des couleurs"
L["Dispel Overlays"] = "Superpositions de dissipation"
L["Dispel Symbol"] = "Symbole de dissipation"
L["Dispel Text"] = "Texte de dissipation"
--[[Translation missing --]]
--[[ L["Dispel Type"] = "Dispel Type"--]] 
L["Dispel Type Colors"] = "Couleur par type de dissipation"
L["Dispel Type Icon"] = "Icône du type de dissipation"
--[[Translation missing --]]
--[[ L["Dispellable"] = "Dispellable"--]] 
L["Dispellable By Me"] = "Dissipable par moi"
L["Dispellable By Me only lights up debuffs your current spec can actually remove. All Dispellable lights up every removable debuff, including ones for someone else to handle."] = "Dissipable par moi n'illumine que les affaiblissements que votre spécialisation actuelle peut réellement retirer. Tout dissipable illumine tous les affaiblissements dissipables, y compris ceux à traiter par quelqu'un d'autre."
L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled."] = "Dissipable par moi : uniquement les affaiblissements que vous pouvez dissiper. Tout dissipable : tout affaiblissement dissipable."
L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled. Any Dispel Type: every debuff with a dispel type, even ones that cannot be dispelled."] = "Dissipable par moi : uniquement les affaiblissements que vous pouvez dissiper. Tout dissipable : tout affaiblissement dissipable. Tout type de dissipation : tout affaiblissement ayant un type de dissipation, même ceux qui ne peuvent pas être dissipés."
L["Dispellable Debuffs"] = "Affaiblissements dissipables"
--[[Translation missing --]]
--[[ L["Dispels"] = "Dispels"--]] 
L["Display"] = "Affichage"
L["Display labels above or beside each raid group."] = "Affiche les étiquettes au-dessus ou à coté de chaque groupe de raid"
L["Display Mode"] = "Mode d'affichage"
L["DISPLAYS"] = "AFFICHAGES"
L["Displays class-specific resources (Holy Power, Chi, Combo Points, Soul Shards, Arcane Charges, Essence) as colored pips on your player frame."] = "Affiche les ressources spécifiques aux classes comme des points sur le cadre du joueur."
--[[Translation missing --]]
--[[ L["Divine Spirit (Priest)"] = "Divine Spirit (Priest)"--]] 
L["DND"] = "NPD"
L["Does NOT work in Mythic+ keystones. In combat, results may be slightly delayed."] = "Ne fonctionne PAS dans les donjons Mythique+. En combat, les résultats peuvent être légèrement retardés."
L["doesn't have a profile assigned."] = "n'a pas de profil attribué."
L["Done"] = "Terminé"
L["Don't show this warning again"] = "Ne plus afficher ce message"
--[[Translation missing --]]
--[[ L["Dots Pattern"] = "Dots Pattern"--]] 
L["Down"] = "Bas"
L["DPS"] = "dps"
--[[Translation missing --]]
--[[ L["DPS Blessing"] = "DPS Blessing"--]] 
L["DPS Icon Path"] = "Chemin de l'icône DPS"
L["Drag"] = "Glisser"
L["Drag to move"] = "Glisser pour déplacer"
L["Drag to reorder groups. Top = first."] = "Glissez pour réorganiser les groupes. Haut = premier."
L["Drag to reorder. Top = first."] = "Glissez pour réorganiser. Haut = premier."
--[[Translation missing --]]
--[[ L["Draw a dragon gripping the end of the frame on elite, rare and boss units."] = "Draw a dragon gripping the end of the frame on elite, rare and boss units."--]] 
L["Draw above frame border"] = "Dessiner au-dessus de la bordure du cadre"
--[[Translation missing --]]
--[[ L["Draw the glow around the portrait too when it sits beside the frame."] = "Draw the glow around the portrait too when it sits beside the frame."--]] 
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
L["Duration Bar"] = "Barre de durée"
L["Duration Color"] = "Couleur de la Durée"
L["Duration Font"] = "Police de Durée"
L["Duration Format"] = "Format de la durée"
L["Duration in seconds for the Pull Timer quick action."] = "Durée en secondes pour l'action rapide de Minute de Pull."
L["Duration Offset X"] = "Décalage X de la Durée"
L["Duration Offset Y"] = "Décalage Y de la Durée"
L["Duration Outline"] = "Contour de la Durée"
L["Duration Position"] = "Position de la Durée"
L["Duration Scale"] = "Echelle de la Durée"
L["Duration Text"] = "Texte de Durée"
L["Duration Text Color"] = "Couleur de Texte de Durée"
L["Each display picks its own filters on its own page — the Buff Bar, the Defensive Icon, and Aura Designer groups. This line lists the ones using it now, across both Party and Raid."] = "Chaque affichage choisit ses propres filtres sur sa propre page — la Barre d'améliorations, l'Icône défensive, et les groupes du Concepteur d'auras. Cette ligne liste ceux qui l'utilisent actuellement, en groupe comme en raid."
--[[Translation missing --]]
--[[ L["Each frame keeps its own size and style."] = "Each frame keeps its own size and style."--]] 
--[[Translation missing --]]
--[[ L["Each frame places it on its own. Moving it on one frame leaves the other alone."] = "Each frame places it on its own. Moving it on one frame leaves the other alone."--]] 
L["Echo to Chat"] = "Echo dans le chat"
L["Edge Glow (All Sides)"] = "Lueur de bord (tous côtés)"
L["Edit"] = "Modifier"
L["Edit Binding"] = "Modifier le raccourci"
--[[Translation missing --]]
--[[ L["Edit Cooldowns"] = "Edit Cooldowns"--]] 
L["Edit Copy"] = "Modifier la copie"
--[[Translation missing --]]
--[[ L["Edit in Mover"] = "Edit in Mover"--]] 
L["Edit Layout"] = "Modifier la disposition"
L["Edit Layout Range"] = "Modifier la portée de la disposition"
--[[Translation missing --]]
--[[ L["Edit link"] = "Edit link"--]] 
L["Edit Macro"] = "Modifier la macro"
L["Edit Settings"] = "Modifier les paramètres"
L["Edit Steps"] = "Modifier les étapes"
L["Edit this filter"] = "Modifier ce filtre"
--[[Translation missing --]]
--[[ L["Edit this list"] = "Edit this list"--]] 
L["Editing"] = "Edition"
L["Editing built-in filter"] = "Modification d'un filtre intégré"
L["Editing custom filter"] = "Modification d'un filtre personnalisé"
L["Editing:"] = "En cours d'édition :"
L["Editing: %s"] = "En cours d'édition : %s"
L["Edits apply there too."] = "Les modifications s'appliquent aussi là-bas."
L["Effects"] = "Effets"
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
L["Ellipsis"] = "Points de suspension"
L["Ellipsis (...)"] = "Points de suspension (...)"
L["Empty import string"] = "Chaîne d'importation vide"
--[[Translation missing --]]
--[[ L["Empty Pip"] = "Empty Pip"--]] 
L["Enable"] = "Activer"
L["Enable (set to true)"] = "Activer (mettre à true)"
L["Enable AFK Icon"] = "Activer l'icône ABS"
L["Enable Alert When Expiring"] = "Activer l'alerte à l'expiration"
L["Enable Anyway"] = "Activer quand même"
L["Enable Aura Designer"] = "Activer le concepteur d'aura"
L["Enable BG Carrier Icon"] = "Activer l'icône de porteur de champ de bataille"
L["Enable Binding Tooltips"] = "Activer Infobulles pour raccourcis"
L["Enable Boss Debuffs"] = "Activer Affaiblissements de boss"
L["Enable Buff Tooltips"] = "Activer les Infobulles d'améliorations"
L["Enable Buff-Dropped Sound"] = "Activer le son de perte d'amélioration"
L["Enable Buffs"] = "Activer Améliorations"
--[[Translation missing --]]
--[[ L["Enable Cast Bar"] = "Enable Cast Bar"--]] 
--[[Translation missing --]]
--[[ L["Enable Class Power"] = "Enable Class Power"--]] 
L["Enable Class Power Pips"] = "Activer Indicateurs de ressources de classe"
L["Enable Combat Icon"] = "Activer l'icône de combat"
L["Enable Custom Sorting"] = "Activer Triage personnalisé"
L["Enable Dead Fade"] = "Activer fondu des morts"
L["Enable Debuff Tooltips"] = "Activer l'info-bulle des affaiblissements"
L["Enable Debug Logging"] = "Activer log de débogage"
L["Enable Defensive Icon"] = "Activer Icône Défensive"
L["Enable Defensive Icon Tooltips"] = "Activer l'info-bulle de l'icône défensive"
L["Enable Dispel Overlay"] = "Activer superposition de Dissipation"
L["Enable Duration Bar"] = "Activer la barre de durée"
L["Enable Element-Specific Alpha"] = "Activer Opacité spécifique à l'élement"
L["Enable Expiring"] = "Activer l'expiration"
L["Enable Expiring Indicators"] = "Activer indicateur d'Expiration"
L["Enable Frame Border Overlay"] = "Activer superposition de bordure cadre"
--[[Translation missing --]]
--[[ L["Enable Frame Fade"] = "Enable Frame Fade"--]] 
L["Enable Frame Tooltips"] = "Activer infobulles du Cadre"
L["Enable Group Labels"] = "Activer labels de Groupes"
L["Enable Heal Prediction"] = "Activer la prédiction de soins"
L["Enable Health Threshold Fade"] = "Activer l'Opacité au seuil de PV"
L["Enable Leader Icon"] = "Activer Icône du chef"
L["Enable Missing Buff Icon"] = "Activer Icône d'amélioration manquante"
L["Enable Missing Trigger"] = "Activer le déclencheur d'absence"
L["Enable Nicknames"] = "Activer les surnoms"
L["Enable Offscreen Nameplates"] = "Activer les plaques On-Screen"
L["Enable Overlay"] = "Activer Superposition"
L["Enable Party Frames"] = "Activer les cadres de groupe"
L["Enable Permanent Mover"] = "Activer l'ancre de déplacement permanente"
L["Enable Personal Targeted Spells"] = "Activer sorts ennemis vous ciblant"
L["Enable Pet Frames"] = "Activer le cadre du Familier"
L["Enable Phased Icon"] = "Activer Icône de Phasage"
L["Enable Ping Icon"] = "Activer l’icône de ping"
--[[Translation missing --]]
--[[ L["Enable Power Infusion Helper"] = "Enable Power Infusion Helper"--]] 
L["Enable Raid Auto-Switching Layouts"] = "Activer la disposition Raid auto"
L["Enable Raid Frames"] = "Activer les cadres de raid"
L["Enable Raid Role Icon"] = "Activer icône de rôle de raid"
L["Enable Raid Target Icon"] = "Activer Icône cible de raid"
L["Enable Ready Check Icon"] = "Activer icône de préparation"
L["Enable Resource Bar"] = "Activer Barre de ressources"
L["Enable Resurrection Icon"] = "Activer icône de Résurrection"
L["Enable Resurrection Icon Tooltips"] = "Activer les info-bulles de résurrection"
L["Enable Sound Alert"] = "Activer alerte sonore"
L["Enable Spec Auto-Switch"] = "Autoriser le changement selon la spécialisation."
L["Enable Stack-Gained Sound"] = "Activer le son de gain de charge"
L["Enable Status Text"] = "Activer le texte d'état"
L["Enable Summon Icon"] = "Activer Icônes d'Invocations"
L["Enable Target Marker Icon"] = "Activer l'icône de marqueur de cible"
--[[Translation missing --]]
--[[ L["Enable Targeted List"] = "Enable Targeted List"--]] 
L["Enable Targeted Spells"] = "Activer ciblages ciblés"
L["Enable Test Mode"] = "Activer le mode test"
L["Enable Text Designer"] = "Activer le Concepteur de texte"
L["Enable the checkbox above to use"] = "Cochez pour utiliser les paramètres ci-haut."
L["Enable those only while reproducing a layout or sorting bug."] = "N'activez ceux-ci que pour reproduire un bug de mise en page ou de tri."
L["Enable Vehicle Icon"] = "Activer icônes de véhicule"
L["enabled"] = "activé"
L["Enabled"] = "Activé"
L["Enabled filters are combined â buffs matching any selected filter will be shown."] = "Les filtres activés se combinent — les améliorations correspondant à au moins un filtre sélectionné seront affichées."
L["Enabled filters are combined â debuffs matching any selected filter will be shown."] = "Les filtres activés se combinent — les affaiblissements correspondant à au moins un filtre sélectionné seront affichés."
L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = [=[Activé : Les joueurs sont organisés par groupes de raid (1-8).
Désactivé : Tous les joueurs dans une grille unique.]=]
L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = [=[Activé : Les joueurs sont organisés par groupes de raid (1-8).
Désactivé : Tous les joueurs dans une grille unique.]=]
L[ [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=] ] = [=[Activer ou désactiver un mode de cadre nécessite un rechargement de l'interface pour prendre effet. 

Recharger maintenant ?]=]
L[ [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=] ] = [=[Activer ou désactiver un mode de cadre nécessite un rechargement de l'interface pour prendre effet. 

Recharger maintenant ?]=]
L["End"] = "Fin"
L["END"] = "FIN"
L["End (Right/Bottom)"] = "Fin (Droite/Bas)"
L["End of Group"] = "Fin du Groupe"
L["Ends with"] = "Se termine par"
L["Ends with: matches any character whose name ends with this text."] = "Se termine par : correspond à tout personnage dont le nom se termine par ce texte."
L["Energy"] = "Énergie"
L["Enter a layout name"] = "Entrer un nom de disposition"
L["Enter a profile name"] = "Entrer un nom de profil"
L["Enter a spell name above..."] = "Entrez le nom d'un sort ci-dessus..."
L["Enter a valid spell ID."] = "Entrez un ID de sort valide."
L["Enter any spell ID for range checking. Press Enter to apply. Leave empty to use dropdown selection."] = "Entrez un ID de sort pour la vérification de la portée. Appuyez sur Entrée. Laissez vide pour utiliser la liste."
L["Enter name for copy of '%s':"] = "Entrez le nom pour la copie de '%s' :"
L["Enter new name for '%s':"] = "Entrez le nouveau nom pour '%s' :"
L["Enter new profile name:"] = "Entrez le nouveau nom de profil :"
L["Enter WoW texture paths (file extensions are stripped automatically). Leave empty to use DF Icons as fallback."] = "Entrez les chemins des textures WoW (les extensions sont supprimées). Laissez vide pour les icônes DF."
L["Equipment Slots"] = "Emplacements d'équipement"
L["Error: %s"] = "Erreur : %s"
L["Errors Only"] = "Erreurs uniquement"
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
L["Evoker"] = "Évocateur"
L["Exact name"] = "Nom exact"
L["Exact: matches only this character. Add a realm as Name-Realm."] = "Exact : correspond uniquement à ce personnage. Ajoutez un royaume sous la forme Nom-Royaume."
L["Exclamation Mark"] = "Point d'exclamation"
L["Exclude Self"] = "Exclure soi-même"
L["Exit Editing"] = "Quitter l'édition"
--[[Translation missing --]]
--[[ L["Expand All"] = "Expand All"--]] 
L["Expand sections to toggle features. Click label text to jump to its settings page."] = "Développez les sections pour activer les fonctionnalités. Cliquez sur le texte d'un libellé pour accéder à sa page de paramètres."
L["Expiration"] = "Expiration"
L["Expiration and Pandemic are both set to Tint. They cover the same area, so only one will ever be seen."] = "Expiration et Pandémie sont tous deux réglés sur Teinte. Ils couvrent la même zone, un seul sera donc jamais visible."
L["Expiration and Pandemic both draw a border at this inset. Give one of them a different Inset to show both at once."] = "Expiration et Pandémie dessinent tous deux une bordure à ce retrait. Donnez à l'un d'eux un retrait différent pour afficher les deux à la fois."
L["Expire Alert"] = "Alerte d'expiration"
L["Expiring"] = "Expirant"
L["Expiring Alpha"] = "Opacité d'expiration"
L["Expiring Alpha Override"] = "Opacité d'expiration (Ecrasement)"
L["Expiring Animation"] = "Animation d'expiration"
L["Expiring Animation Frequency"] = "Fréquence de l'animation d'expiration"
L["Expiring Border Alpha"] = "Opacité de la bordure d'expiration"
L["Expiring Border Color"] = "Couleur de la bordure d'expiration"
L["Expiring Border Inset"] = "Retrait de la bordure d'expiration"
L["Expiring Border Thickness"] = "Épaisseur de la bordure d'expiration"
L["Expiring Color"] = "Couleur d'expiration"
L["Expiring Color Override"] = "Couleur d'expiration (Ecrasement)"
L["Expiring Effects"] = "Effets d'expiration"
L["Expiring Fill Color"] = "Couleur de remplissage d'expiration"
L["Expiring Indicator"] = "Indicateur d'expiration"
L["Expiring indicator tracks the trigger with the least time remaining."] = "L'indicateur d'expiration suit le déclencheur avec le moins de temps restant."
L["Expiring indicator tracks the trigger with the most time remaining."] = "L'indicateur d'expiration suit le déclencheur avec le plus de temps restant."
L["Expiring Threshold (%)"] = "Seuil d'expiration (%)"
L["Expiring Threshold (seconds)"] = "Seuil d'expiration (secondes)"
L["Export"] = "Exporter"
L["Export Failed"] = "Échec de l'exportation"
L["Export failed. Please try again or check for errors."] = "L'export a échoué. Veuillez réessayer."
L["Export failed: %s"] = "Échec de l'exportation : %s"
L["Export Filter"] = "Exporter le filtre"
L["Export for"] = "Exporter pour"
L["Export Profile"] = "Exporter le profil"
L["Export Settings"] = "Exporter les paramètres"
L["Export Wizard"] = "Assistant d'export"
--[[Translation missing --]]
--[[ L["Exports your active click-cast profile: %s"] = "Exports your active click-cast profile: %s"--]] 
L["External"] = "Externe"
L["External API callback fires (OnFramesSorted, etc.)"] = "Déclenchements de rappels d'API externe (OnFramesSorted, etc.)"
L["External Defensives"] = "Défensifs externes"
L["Externals First"] = "Externes d'abord"
L["Externals First: defensives cast on this player by others show first, their own last. Most Urgent: soonest to expire first."] = "Externes d'abord : les défensives lancées sur ce joueur par d'autres s'affichent en premier, les siennes en dernier. Plus urgent : celles qui expirent le plus tôt en premier."
L["Faction"] = "Faction"
--[[Translation missing --]]
--[[ L["Fade Color"] = "Fade Color"--]] 
L["Fade frames or elements when a unit's health is above the set threshold (e.g. 100% or 80%)."] = "Estompe les cadres si la vie de l'unité dépasse le seuil fixé (par ex. 100 % ou 80 %)."
L["Fade Out Duration"] = "Durée du fondu de sortie"
--[[Translation missing --]]
--[[ L["Fade Spirit of Redemption"] = "Fade Spirit of Redemption"--]] 
--[[Translation missing --]]
--[[ L["Fade the portrait while the mouse is over the frame, so text shown on hover reads over it."] = "Fade the portrait while the mouse is over the frame, so text shown on hover reads over it."--]] 
--[[Translation missing --]]
--[[ L["Fade the Zs in and out. Off shows them still."] = "Fade the Zs in and out. Off shows them still."--]] 
--[[Translation missing --]]
--[[ L["Fade When Out of Range"] = "Fade When Out of Range"--]] 
L["Fading"] = "Estompage"
--[[Translation missing --]]
--[[ L["Failed"] = "Failed"--]] 
L["Failed to decode import data"] = "Échec du décodage des données d'importation"
L["Failed to install hook (already hooked or API not available)"] = "Échec de l'installation du crochet (déjà accroché ou API indisponible)"
L["Favourite"] = "Favori"
L["FD"] = "FM"
--[[Translation missing --]]
--[[ L["Fill and Cover Corners"] = "Fill and Cover Corners"--]] 
--[[Translation missing --]]
--[[ L["Fill and Cover Corners needs the innermost ring's Gap at 0. Until then the model is fitted inside."] = "Fill and Cover Corners needs the innermost ring's Gap at 0. Until then the model is fitted inside."--]] 
L["Fill Color"] = "Couleur de remplissage"
--[[Translation missing --]]
--[[ L["Fill counter-clockwise."] = "Fill counter-clockwise."--]] 
L["Fill Direction"] = "Direction de remplissage"
L["Fill Pulsate"] = "Pulsation de remplissage"
--[[Translation missing --]]
--[[ L["Fills in the layers below with a ready-made look, which you can then adjust. It does not change the bar's own texture or colour."] = "Fills in the layers below with a ready-made look, which you can then adjust. It does not change the bar's own texture or colour."--]] 
L["Filter"] = "Filtre"
L["Filter Designer"] = "Concepteur de filtres"
L["Filter Group"] = "Groupe de filtres"
L["Filter Groups and Debuff Groups. Their icons come from a filter rather than being placed one by one, so a tooltip is the only way to see what each one is."] = "Groupes de filtres et groupes d'affaiblissements. Leurs icônes proviennent d'un filtre plutôt que d'être placées une par une, donc une infobulle est le seul moyen de voir de quoi il s'agit."
--[[Translation missing --]]
--[[ L["Filter imported: %s. Find it in the Filter Designer."] = "Filter imported: %s. Find it in the Filter Designer."--]] 
L["Filter Name"] = "Nom du filtre"
L["Filter registry: custom filter import, scrub and reference rewrites"] = "Registre des filtres : importation de filtres personnalisés, nettoyage et réécriture des références"
--[[Translation missing --]]
--[[ L["Filter: %s"] = "Filter: %s"--]] 
--[[Translation missing --]]
--[[ L["Filters"] = "Filters"--]] 
L["FILTERS"] = "FILTRES"
L["Finish"] = "Terminer"
--[[Translation missing --]]
--[[ L["Finish editing the auto layout first."] = "Finish editing the auto layout first."--]] 
--[[Translation missing --]]
--[[ L["First frame"] = "First frame"--]] 
--[[Translation missing --]]
--[[ L["First Name"] = "First Name"--]] 
--[[Translation missing --]]
--[[ L["First Name + Last Initial"] = "First Name + Last Initial"--]] 
L["First Party Frame"] = "Premier cadre de groupe"
L["First question"] = "Première question"
L["First Raid Frame"] = "Premier cadre de raid"
L["First Unit"] = "Première unité"
--[[Translation missing --]]
--[[ L["Fit Inside"] = "Fit Inside"--]] 
--[[Translation missing --]]
--[[ L["Fit to Bar"] = "Fit to Bar"--]] 
--[[Translation missing --]]
--[[ L["FIX"] = "FIX"--]] 
L["Fixed"] = "Fixe"
L["Fixed at 20 players (Mythic)"] = "Fixé à 20 joueurs (Mythique)"
--[[Translation missing --]]
--[[ L["Fixed Health"] = "Fixed Health"--]] 
L["Flash"] = "Éclair"
L["Flash Speed"] = "Vitesse de l'éclair"
--[[Translation missing --]]
--[[ L["Flat"] = "Flat"--]] 
L["Flat Grid Settings"] = "Paramètres de grille"
L["Flat raid layout and sorting"] = "Mise en page et tri de raid à plat"
--[[Translation missing --]]
--[[ L["Flipped left to right. If it sits on %s's left, it sits on %s's right, and growth directions reverse. Up and down stay the same."] = "Flipped left to right. If it sits on %s's left, it sits on %s's right, and growth directions reverse. Up and down stay the same."--]] 
L["Floating Bar"] = "Barre flottante"
L["Floating Bar Anchor"] = "Ancrage de la barre flottante"
L["Floating Bar Position"] = "Position de la barre flottante"
L["Focus"] = "Focalisation"
--[[Translation missing --]]
--[[ L["FOCUS"] = "FOCUS"--]] 
L["Focus → Mouseover → Target"] = "Focalisation → Survol → Cible"
--[[Translation missing --]]
--[[ L["Focus Target"] = "Focus Target"--]] 
--[[Translation missing --]]
--[[ L["Focus Target can only be Blizzard when Focus is."] = "Focus Target can only be Blizzard when Focus is."--]] 
L["Follow"] = "Suivre"
--[[Translation missing --]]
--[[ L["Follow the Frame"] = "Follow the Frame"--]] 
--[[Translation missing --]]
--[[ L["Follow Triggers"] = "Follow Triggers"--]] 
--[[Translation missing --]]
--[[ L["Following the Triggers tab. Changing one of these stops that."] = "Following the Triggers tab. Changing one of these stops that."--]] 
L["Follows one of your filters"] = "Suit l'un de vos filtres"
L["Font"] = "Police"
L["Font Outline"] = "Contour de police"
L["Font Settings"] = "Paramètre de police"
L["Font settings for icons displayed as text (Summon, Res, AFK, etc.)"] = "Options de police pour icônes au format texte (Invoc, Rés, ABS, etc.)"
L["Font Size"] = "Taille de la police"
L["Font sizes are not changed. Adjust sizes in each element's page."] = "Les tailles de police ne sont pas modifiées. Ajustez les tailles sur la page de chaque élément."
L["Font used for this settings panel. Does not affect in-game frame text — use the Health Text, Name Text, and Status Text pages for those."] = "Police utilisée pour ce panneau de paramètres. N'affecte pas le texte des cadres en jeu — utilisez les pages Texte de vie, Texte de nom et Texte de statut pour cela."
L["Font used for this settings panel. Does not affect in-game frame text — use the Text Designer for those."] = "Police utilisée pour ce panneau de paramètres. N'affecte pas le texte des cadres en jeu — utilisez le Concepteur de texte pour cela."
--[[Translation missing --]]
--[[ L["Fonts"] = "Fonts"--]] 
--[[Translation missing --]]
--[[ L["Fonts, colors and integrations"] = "Fonts, colors and integrations"--]] 
L["for all your loadouts."] = "pour tous vos plans de spécialisation."
L["For expiry colour, set the %s in Appearance."] = "Pour la couleur d'expiration, réglez %s dans Apparence"
L["For expiry colour, set the %s in Texture & Colors."] = "Pour la couleur d'expiration, réglez %s dans Texture et couleurs."
L["For items/macros that need @cursor, @mouseover, etc. Consumes the keybind and prevents action bar use."] = "Pour les macros nécessitant @cursor, etc. Consomme le raccourci."
L["For nameplates & world units. %sDoes not work with action bar binds.%s"] = "Pour les barres d'info et unités monde. %sNe marche pas avec les barres d'action.%s"
--[[Translation missing --]]
--[[ L["For NPCs Use"] = "For NPCs Use"--]] 
L["Format"] = "Format"
L["Frame"] = "Cadre"
L["Frame Alpha"] = "Opacité du cadre"
L["Frame Alpha (Above Threshold)"] = "Opacité du cadre (Au-dessus du seuil)"
L["Frame Alpha (Out of Range)"] = "Opacité du cadre (Hors de portée)"
L["Frame Alpha (Out of Range, In Combat)"] = "Opacité du cadre (hors de portée, en combat)"
L["Frame Alpha (Out of Range, Out of Combat)"] = "Opacité du cadre (hors de portée, hors combat)"
--[[Translation missing --]]
--[[ L["Frame Alpha (Spirit of Redemption)"] = "Frame Alpha (Spirit of Redemption)"--]] 
L["Frame Border Overlay"] = "Superposition de bordure du cadre"
L["Frame Count"] = "Nombre de cadres"
L["Frame Display"] = "Affichage du cadre"
L["Frame Fade"] = "Fondu du cadre"
L["Frame Growth"] = "Croissance du cadre"
L["Frame Height"] = "Hauteur du cadre"
L["Frame Layout"] = "Mise en page du cadre"
L["Frame Level"] = "Niveau du cadre"
L["Frame Level Offset"] = "Décalage du niveau du cadre"
L["Frame Modes"] = "Modes de cadre"
L["Frame opacity when health is above the threshold."] = "Opacité du cadre si les PV dépassent le seuil."
L["Frame opacity while you are out of combat. The preview shows this value while you configure it."] = "Opacité du cadre hors combat. L'aperçu affiche cette valeur pendant que vous la configurez."
L["Frame Padding"] = "Remplissage du cadre"
L["FRAME PREVIEW"] = "APERÇU DU CADRE"
L["Frame Scale"] = "Échelle du cadre"
L["Frame Size"] = "Taille du cadre"
L["Frame size, spacing, growth direction, container resize"] = "Taille du cadre, espacement, direction de croissance, redimensionnement du conteneur"
--[[Translation missing --]]
--[[ L["Frame Source"] = "Frame Source"--]] 
L["Frame Spacing"] = "Espacement de cadre"
L["Frame Strata"] = "Couche du cadre"
L["Frame Style"] = "Style de cadre"
L["Frame Tooltips"] = "Infobulles de cadre"
L["Frame Type"] = "Type de cadre"
L["Frame Width"] = "Largeur de cadre"
L["Frame-Level Effect"] = "Effet au niveau du cadre"
L["FRAME-LEVEL EFFECTS"] = "EFFETS AU NIVEAU DU CADRE"
--[[Translation missing --]]
--[[ L["Frames"] = "Frames"--]] 
L["Frames & Layout"] = "Cadres et mise en page"
--[[Translation missing --]]
--[[ L["Frames are unlocked"] = "Frames are unlocked"--]] 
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
L["FrameSort addon integration"] = "Intégration de l'addon FrameSort"
L["FrameSort Integration"] = "Intégration FrameSort"
--[[Translation missing --]]
--[[ L["Friendly"] = "Friendly"--]] 
L["Friendly Boss NPCs"] = "PNJ de boss amicaux"
L["Friendly Only"] = "Amical Uniquement"
L["Friends"] = "Amis"
L["From a Filter"] = "Depuis un filtre"
--[[Translation missing --]]
--[[ L["From Any Player"] = "From Any Player"--]] 
L["From Center"] = "Depuis le centre"
L["Full"] = "Entier"
--[[Translation missing --]]
--[[ L["Full changelog"] = "Full changelog"--]] 
L["Full customisation. Does not cover boss debuffs (private auras)."] = "Personnalisation complète. Ne couvre pas les affaiblissements de boss (auras privées)."
L["Full Frame"] = "Cadre entier"
--[[Translation missing --]]
--[[ L["Full Name"] = "Full Name"--]] 
L["Fully Combat Safe: Frames will update normally during combat."] = "Sûr en combat : Les cadres se mettront à jour normalement."
L["Fury"] = "Fureur"
L["G1"] = "G1"
L["Gaining Aggro Text"] = "Texte de gain de menace"
L["Game Default"] = "Par défaut"
L["Gap"] = "Espacement"
L["Gap between one column of groups and the column beside it."] = "Espace entre une colonne de groupes et la colonne adjacente."
L["Gap between one group and the next along the same row."] = "Espace entre un groupe et le suivant sur la même ligne."
L["Gap between one group and the next down the same column."] = "Espace entre un groupe et le suivant dans la même colonne."
L["Gap between one row of groups and the row below it."] = "Espace entre une ligne de groupes et celle située en dessous."
L["Gap Between Pips"] = "Espace entre les points de ressources"
L["General"] = "Général"
L["General Import"] = "Importation générale"
L["General Imports"] = "Importations générales"
L["Generate Export String"] = "Générer la chaîne d'export"
L["Gets its own independent border overlay. Multiple custom borders can be visible at the same time."] = "A sa propre superposition. Plusieurs bordures peuvent être visibles simultanément."
L["Ghost"] = "Fantôme"
L["Give this aura its own border"] = "Donner à cette aura sa propre bordure"
L["Global"] = "Global"
--[[Translation missing --]]
--[[ L["GLOBAL"] = "GLOBAL"--]] 
L["Global Defaults"] = "Valeurs par défaut globales"
L["Global Font Settings"] = "Paramètres de police globaux"
L["Global Fonts"] = "Polices globales"
L["Global Frame Fade"] = "Fondu global du cadre"
L["Global Keybind:"] = "Raccourci global :"
L["Global: "] = "Global : "
--[[Translation missing --]]
--[[ L["Global: %s"] = "Global: %s"--]] 
--[[Translation missing --]]
--[[ L["Gloss"] = "Gloss"--]] 
L["Glow"] = "Lueur"
L["Glow (ADD)"] = "Lueur (Ajout)"
L["Glow Alpha"] = "Opacité de la lueur"
L["Glow Color"] = "Couleur de lueur"
--[[Translation missing --]]
--[[ L["Glow Important Spells"] = "Glow Important Spells"--]] 
L["Glow Style"] = "Style de lueur"
L["Glyph"] = "Glyphe"
L["Go Back"] = "Retourner"
L["Goes to: %s"] = "Va à : %s"
L["Gradient"] = "Dégradé"
L["Gradient Color Alpha"] = "Opacité couleur du dégradé"
L["Gradient Direction"] = "Direction du dégradé"
L["Gradient End Color"] = "Couleur de fin du dégradé"
L["Gradient End Colour"] = "Couleur de fin du dégradé"
L["Gradient Intensity"] = "Intensité du dégradé"
L["Gradient Opacity"] = "Opacité du dégradé"
L["Gradient Position"] = "Position du dégradé"
L["Gradient Size"] = "Taille du dégradé"
L["Gradient Start Color"] = "Couleur de début du dégradé"
L["Gradient Start Colour"] = "Couleur de début du dégradé"
L["Gray"] = "Gris"
L["Green"] = "Vert"
L["Grid"] = "Grille"
L["Grid Alignment"] = "Alignement sur la grille"
L["Grid Layout"] = "Disposition en grille"
--[[Translation missing --]]
--[[ L["Grid Pattern"] = "Grid Pattern"--]] 
L["Grid Size"] = "Taille de la grille"
L["Group"] = "Groupe"
L["Group %d"] = "Groupe %d"
L["Group %d Slot %d"] = "Groupe %d Emplacement %d"
L["Group %d Slot %d (header)"] = "Groupe %d Emplacement %d (en-tête)"
L["Group 1"] = "Groupe 1"
L["Group Alignment"] = "Alignement du groupe"
L["Group composition changes, throttling, sorting decisions"] = "Changements de composition du groupe, limitation, décisions de tri"
L["Group Display Order"] = "Ordre d'affichage du groupe"
L["Group Frames"] = "Cadres de groupe"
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
L["Group Number"] = "Numéro de groupe"
L["Group Position"] = "Position du groupe"
--[[Translation missing --]]
--[[ L["Group Roles"] = "Group Roles"--]] 
L["Group Roster"] = "Liste des joueurs"
L["Group Settings"] = "Paramètres des groupes"
L["Group Spacing"] = "Espacement des groupes"
L["Group Visibility"] = "Visibilité des groupes"
L["Group X Offset"] = "Décalage X groupe"
L["Group Y Offset"] = "Décalage Y groupe"
L["Groups"] = "Groupes"
L["Groups Anchor"] = "Point d'ancrage des groupes"
L["Groups Before Wrap"] = "Groupes avant retour à la ligne"
L["Groups Grow From"] = "Les groupes croissent depuis"
L["Groups of debuffs picked by category — boss, crowd control, dispellable and so on — rather than one spell at a time."] = "Groupes d'affaiblissements choisis par catégorie — boss, contrôle de foule, dissipable, etc. — plutôt que sort par sort."
L["Groups Per Column"] = "Groupes par colonne"
L["Groups Per Row"] = "Groupes par ligne"
--[[Translation missing --]]
--[[ L["Groups without assigned roles show everyone."] = "Groups without assigned roles show everyone."--]] 
L["Grow"] = "Croître"
L["GROWTH"] = "CROISSANCE"
L["Growth"] = "Croissance"
L["Growth Direction"] = "Direction de croissance"
L["GUI reset to default size, scale, and position."] = "UI réinitialisée (taille et position par défaut)."
L["Guided setup for configuring which buffs and debuffs appear on your frames."] = "Assistant pour pour configurer les auras sur vos cadres."
L["Guided setup for the frame border overlay that highlights boss debuffs."] = "Assistant pour la superposition de bordure (affaiblissements de boss)."
L["Guild"] = "Guilde"
--[[Translation missing --]]
--[[ L["Half"] = "Half"--]] 
L["Handle Color"] = "Couleur de l'ancre"
L["Handle Height"] = "Hauteur de l'ancre"
L["Handle is invisible until you hover over it. Fades in and out smoothly."] = "L'ancre est invisible jusqu'au survol."
L["Handle Position"] = "Position de l'ancre"
L["Handle Width"] = "Largeur de l'ancre"
L["Harmful"] = "Néfaste"
L["Has Aggro Text"] = "Texte de possession de menace"
--[[Translation missing --]]
--[[ L["Have a Hostile Target"] = "Have a Hostile Target"--]] 
--[[Translation missing --]]
--[[ L["Have a Target"] = "Have a Target"--]] 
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
L["Header show/hide and state-driver changes"] = "Affichage/masquage de l'en-tête et changements des pilotes d'état"
L["Heal Absorb"] = "Absorption de soins"
L["Heal Absorb Amount"] = "Quantité d'absorption de soins"
L["Heal Prediction"] = "Prédiction de soins"
L["Heal Prediction Color"] = "Couleur de prédiction"
L["Healer"] = "Soigneur"
--[[Translation missing --]]
--[[ L["Healer Blessing"] = "Healer Blessing"--]] 
L["Healer Icon Path"] = "Chemin de l'icône de soigneur"
L["Healers"] = "Soigneurs"
L["Healing"] = "Soins"
L["Health"] = "Vie"
L["Health Bar"] = "Barre de vie"
L["Health Bar Alpha"] = "Opacité de la barre de vie"
L["Health Bar Color"] = "Couleur de la barre de vie"
L["Health Bar Texture"] = "Texture de la barre"
L["Health bar value writes, including Reduced Max Health"] = "Écritures de valeur de la barre de vie, y compris la réduction des PV max"
--[[Translation missing --]]
--[[ L["Health colour mode, so Target can colour by reaction."] = "Health colour mode, so Target can colour by reaction."--]] 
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
--[[Translation missing --]]
--[[ L["Height, colours, texture, interrupt marker."] = "Height, colours, texture, interrupt marker."--]] 
--[[Translation missing --]]
--[[ L["Height, texture, colours, background."] = "Height, texture, colours, background."--]] 
--[[Translation missing --]]
--[[ L["Height, texture, colours."] = "Height, texture, colours."--]] 
--[[Translation missing --]]
--[[ L["Hello, %s"] = "Hello, %s"--]] 
L["Helpful"] = "Bénéfique"
L["Here's what we'll set up:"] = "Voici ce que nous allons régler :"
L["Hex"] = "Hexa"
L["Hidden"] = "Caché"
--[[Translation missing --]]
--[[ L["Hide"] = "Hide"--]] 
L["Hide % Symbol"] = "Cacher le symbole %"
L["Hide Above (seconds)"] = "Cacher Au-dessus (secondes)"
L["Hide Above Threshold"] = "Cacher au-dessus du seuil"
--[[Translation missing --]]
--[[ L["Hide and Reload"] = "Hide and Reload"--]] 
L["Hide Auras"] = "Masquer les auras"
L["Hide Blizzard Party Frames"] = "Masquer les cadres Blizzard de groupe"
--[[Translation missing --]]
--[[ L["Hide Blizzard Player Cast Bar"] = "Hide Blizzard Player Cast Bar"--]] 
L["Hide Blizzard Player Frame"] = "Masquer le cadre du joueur Blizzard"
L["Hide Blizzard Raid Frames"] = "Masquer les cadres de Raid Blizzard"
L["Hide buffs from the buff bar when they are already displayed by the Defensive Bar or Aura Designer."] = "Masquer les améliorations quand elles sont déjà visibles via le concepteur d'aura."
L["Hide buffs whose total duration is longer than the threshold - e.g. hour-long food and flask buffs. Buffs with no duration (permanent auras) are also hidden while this is on."] = "Masque les améliorations dont la durée totale dépasse le seuil, par ex. les améliorations de nourriture et de fiole d'une heure. Les améliorations sans durée (auras permanentes) sont aussi masquées tant que ceci est activé."
L["Hide buffs with no duration, such as auras that last until cancelled. Hide Long Buffs also hides these while it is on."] = "Masque les améliorations sans durée, comme les auras qui durent jusqu'à annulation. Masquer les améliorations longues les masque aussi tant qu'il est activé."
L["Hide Casts Targeting You"] = "Masquer les lancements vous ciblant"
L["Hide Cooldown Swipe"] = "Masquer le lissage de temps de recharge"
L["Hide debuffs whose total duration is longer than the threshold. Debuffs with no duration (permanent auras) are also hidden while this is on."] = "Masque les affaiblissements dont la durée totale dépasse le seuil. Les affaiblissements sans durée (auras permanentes) sont aussi masqués tant que ceci est activé."
--[[Translation missing --]]
--[[ L["Hide debuffs with no duration, such as auras that last until cancelled. Hide Long Debuffs also hides these while it is on."] = "Hide debuffs with no duration, such as auras that last until cancelled. Hide Long Debuffs also hides these while it is on."--]] 
L["Hide Drag Overlay"] = "Masquer la superposition de glisser-déposer"
L["Hide duplicate buffs"] = "Masquer les améliorations en double"
L["Hide Duplicate Buffs"] = "Masquer les améliorations en double"
L["Hide Duplicate Debuffs"] = "Masquer les affaiblissements en double"
--[[Translation missing --]]
--[[ L["Hide Duplicates Between Groups"] = "Hide Duplicates Between Groups"--]] 
L["Hide Duration Above Threshold"] = "Masquer la durée pour >"
L["Hide Duration on Permanent Auras"] = "Masquer la durée sur les auras permanentes"
L["Hide from Main Frames"] = "Masquer des cadres principaux"
L["Hide from Main Frames Tooltip"] = "Masquer de l'infobulle des cadres principaux"
L["Hide Icon (Text Only)"] = "Masquer l'icône (Texte uni.)"
L["Hide in Combat"] = "Masquer en combat"
L["Hide In Combat"] = "Masquer en combat"
L["Hide Intro Flash"] = "Masquer l'éclair d'introduction"
L["Hide items when 0"] = "Masquer les objets à 0"
L["Hide Legacy Text"] = "Masquer le texte hérité"
L["Hide Long Buffs"] = "Masquer les améliorations longues"
L["Hide Long Debuffs"] = "Masquer les affaiblissements longs"
L["Hide Longer Than (minutes)"] = "Masquer si plus long que (minutes)"
--[[Translation missing --]]
--[[ L["Hide Longer Than (seconds)"] = "Hide Longer Than (seconds)"--]] 
L["Hide Mover"] = "Masquer le déplaceur"
--[[Translation missing --]]
--[[ L["Hide notice"] = "Hide notice"--]] 
L["Hide on Tanks"] = "Masquer sur les tanks"
--[[Translation missing --]]
--[[ L["Hide Out of Combat"] = "Hide Out of Combat"--]] 
L["Hide Out-of-Combat Casts"] = "Masquer les lancements hors combat"
L["Hide Permanent Auras"] = "Masquer les auras permanentes"
L["Hide raid buffs from buff bar"] = "Masquer les améliorations de raid de la barre d'améliorations"
L["Hide Raid Buffs from Buff Bar"] = "Masquer les améliorations de raid de la barre d'améliorations"
--[[Translation missing --]]
--[[ L["Hide rows remove debuffs either way."] = "Hide rows remove debuffs either way."--]] 
L["Hide Self from Party Frames"] = "Masquer le joueur dans le groupe"
L["Hide specific buffs and debuffs from your frames. Click a spell to toggle blacklisting. Blacklisted auras will not appear on buff bars or Aura Designer indicators."] = "Cacher des auras spécifiques des cadres. Cliquez sur un sort pour l'ajouter à la liste noire."
L["Hide Status Icons"] = "Masquer les icônes de statut"
L["hide test frames"] = "masquer les cadres de test"
L["Hide the built-in name / health / status text on unit frames so only Text Designer elements render. Used while testing — turn off to restore your existing text widgets."] = "Masque le texte intégré de nom / vie / statut sur les cadres d'unité pour que seuls les éléments du Concepteur de texte s'affichent. Utilisé pendant les tests — désactivez pour restaurer vos widgets de texte existants."
--[[Translation missing --]]
--[[ L["Hide tip"] = "Hide tip"--]] 
L["Hide Tooltip on Mouseover"] = "Masquer au survol"
--[[Translation missing --]]
--[[ L["Hide warning"] = "Hide warning"--]] 
--[[Translation missing --]]
--[[ L["Hide When"] = "Hide When"--]] 
L["Hide when 0"] = "Masquer à 0"
--[[Translation missing --]]
--[[ L["Hide When Empty"] = "Hide When Empty"--]] 
--[[Translation missing --]]
--[[ L["Hide When Not Casting"] = "Hide When Not Casting"--]] 
--[[Translation missing --]]
--[[ L["Hides a category from the bar when an Aura Designer group shows all of it. If a group narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras), its debuffs can appear in both places."] = "Hides a category from the bar when an Aura Designer group shows all of it. If a group narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras), its debuffs can appear in both places."--]] 
L["Hides and unregisters all events on the default Blizzard party frames so they consume no performance."] = "Masque et désenregistre tous les événements des cadres de groupe Blizzard par défaut afin qu'ils ne consomment aucune performance."
L["Hides and unregisters all events on the default Blizzard raid frames so they consume no performance."] = "Masque et désenregistre tous les événements des cadres de raid Blizzard par défaut afin qu'ils ne consomment aucune performance."
L["Hides Blizzard frames but keeps them active for aura filtering."] = "Masque les cadres Blizzard mais les garde pour le filtrage."
L["Hides buffs that are already shown elsewhere — by an Aura Designer indicator, or on the Defensive Bar — so they don't appear twice."] = "Masque les améliorations déjà affichées ailleurs — par un indicateur du Concepteur d'auras, ou sur la barre défensive — pour qu'elles n'apparaissent pas deux fois."
L["Hides debuffs that an Aura Designer group is already showing, so they don't appear twice."] = "Masque les affaiblissements déjà affichés par un groupe du Concepteur d'auras, pour qu'ils n'apparaissent pas deux fois."
L["Hides the ambient spells idle NPCs cast while standing around: casts with no target, from an enemy that is not in combat. Casts aimed at you or a group member always show, so the opening cast of a pull is never hidden."] = "Masque les sorts d'ambiance que les PNJ inactifs lancent en restant sur place : des lancements sans cible, d'un ennemi hors combat. Les lancements visant vous ou un membre du groupe s'affichent toujours, donc le premier lancement d'un pull n'est jamais masqué."
--[[Translation missing --]]
--[[ L["Hides the Blizzard player frame only while you are in a raid group. In a party or solo it shows as normal."] = "Hides the Blizzard player frame only while you are in a raid group. In a party or solo it shows as normal."--]] 
L["Hides the default Blizzard player portrait and health bar."] = "Masque la barre de vie et le cadre par défaut du joueur."
L["Hides the handle during combat. If disabled, the handle changes color to indicate it is locked."] = "Masque l'ancre en combat. Si désactivé, l'ancre change de couleur pour indiquer qu'elle est verrouillée."
--[[Translation missing --]]
--[[ L["Hiding %d"] = "Hiding %d"--]] 
L["High"] = "Élevé"
L["High Health (100%)"] = "Vie haute (100%)"
L["High Threat (Yellow)"] = "Menace haute (Jaune)"
L["Higher numbers draw on top of lower ones. Every Frame Level in DandersFrames uses the same scale, counted up from the unit frame, so you can compare them directly."] = "Les nombres plus élevés se dessinent au-dessus des plus faibles. Chaque niveau de cadre dans DandersFrames utilise la même échelle, comptée à partir du cadre d'unité, donc vous pouvez les comparer directement."
L["Higher priority wins"] = "La priorité la plus élevée l'emporte"
L["Higher values render the bar above other elements. Frame border is at level 10."] = "Dessine la barre au dessus des autres. (Bordure = 10)."
L["Highest Threat (Orange)"] = "Menace Max. (Orange)"
L["Highlight"] = "Surbrillance"
--[[Translation missing --]]
--[[ L["Highlight Animation"] = "Highlight Animation"--]] 
L["Highlight Color"] = "Couleurs surbrillance"
L["Highlight Dispellable"] = "Surbrillance des dissipables"
L["Highlight for User"] = "Surbrillance pour user"
L["Highlight for user to configure"] = "Surbrillance pour que l'utilisateur configure"
L["Highlight Important Debuffs"] = "Surligner les affaiblissements importants"
L["Highlight Important Spells"] = "Surbrillance des sorts importants"
L["Highlight Settings"] = "Paramètres surbrillance"
L["Highlight Settings (comma-separated dbKeys)"] = "Paramètres (clés séparées par virgule)"
--[[Translation missing --]]
--[[ L["Highlight Shadow"] = "Highlight Shadow"--]] 
L["Highlight Style"] = "Style de surbrillance"
L["Highlight the bar when the enemy is casting at you."] = "Surligne la barre lorsque l'ennemi lance un sort sur vous."
L["Highlighted Units"] = "Unités en surbr."
L["Highlights"] = "Surbrillances"
L["Highlights an aura once you can refresh it without losing any of its remaining time. The game decides when that is, and it differs per spell — auras that can't be refreshed never light up."] = "Surligne une aura dès que vous pouvez la rafraîchir sans perdre de temps restant. Le jeu décide de ce moment, et il diffère selon le sort — les auras qui ne peuvent pas être rafraîchies ne s'allument jamais."
L["Highlights each icon once the aura can be refreshed without losing time."] = "Surligne chaque icône dès que l'aura peut être rafraîchie sans perte de temps."
L["Highlights: %s"] = "Surbrillances : %s"
L["Hold Alt"] = "Maintenir Alt"
L["Hold Ctrl"] = "Maintenir Ctrl"
L["Hold Shift"] = "Maintenir Maj"
L["Holy Bulwark and Sacred Weapon share the same aura signature and cannot be tracked separately. Both buffs will trigger this single indicator."] = "Rempart sacré et Arme sacrée partagent la même signature d'aura et ne peuvent pas être suivis séparément. Les deux améliorations déclencheront cet indicateur unique."
--[[Translation missing --]]
--[[ L["Home"] = "Home"--]] 
L["Horizontal"] = "Horizontal"
L["Horizontal anchors lay pips left-to-right. Left/Right anchors stack pips vertically along the frame side."] = "Les ancrages horizontaux disposent les pips de gauche à droite. Les ancrages Gauche/Droite empilent les pips verticalement le long du cadre."
L["Horizontal Spacing"] = "Espacement horizontal"
L["Horizontal: Players stack vertically, groups grow left-to-right."] = "Horizontal : Joueurs empilés, groupes gauche/droite."
--[[Translation missing --]]
--[[ L["Hostile"] = "Hostile"--]] 
L["Hostile Only"] = "Hostile"
L["Hover Applies To"] = "Le survol s'applique à"
L["Hover Highlight"] = "Surbrill. au survol"
L["Hover Settings"] = "Paramètres survol"
L["Hovered Frame Only"] = "Cadre survolé uniquement"
--[[Translation missing --]]
--[[ L["How a 3D portrait sits in the round middle: fitted inside the circle, filling it with its corners covered, or drawn as the 2D portrait."] = "How a 3D portrait sits in the round middle: fitted inside the circle, filling it with its corners covered, or drawn as the 2D portrait."--]] 
--[[Translation missing --]]
--[[ L["How big one repeat of the texture is drawn. Auto uses the texture's own preset size; Fit to Bar makes one repeat as thick as the bar; Custom sets it in pixels."] = "How big one repeat of the texture is drawn. Auto uses the texture's own preset size; Fit to Bar makes one repeat as thick as the bar; Custom sets it in pixels."--]] 
--[[Translation missing --]]
--[[ L["How far incoming heals may run past the end of the health bar, as a share of the bar's length. 0 keeps them inside the bar."] = "How far incoming heals may run past the end of the health bar, as a share of the bar's length. 0 keeps them inside the bar."--]] 
L["How far inside the frame edge the dispel border sits. Negative values push it outward, ringing the frame rather than hugging it."] = "À quelle distance à l'intérieur du bord du cadre se trouve la bordure de dissipation. Des valeurs négatives la repoussent vers l'extérieur, entourant le cadre plutôt que de l'épouser."
L["How far inside the frame edge the highlight sits. Negative values push it outward, so it rings the frame instead of hugging it — useful when the highlight would otherwise sit under auras or text."] = "À quelle distance à l'intérieur du bord du cadre se trouve le surlignage. Des valeurs négatives le repoussent vers l'extérieur, pour qu'il entoure le cadre au lieu de l'épouser — utile lorsque le surlignage se retrouverait sinon sous des auras ou du texte."
L["How far inside the icon edge the highlight sits. Negative values push it outward, so it rings the icon rather than sitting on it."] = "À quelle distance à l'intérieur du bord de l'icône se trouve le surlignage. Des valeurs négatives le repoussent vers l'extérieur, pour qu'il entoure l'icône plutôt que de se poser dessus."
L["How far inside the icon edge the reveal sits. Negative values push it outward, so it rings the icon rather than sitting on it."] = "À quelle distance à l'intérieur du bord de l'icône se trouve la révélation. Des valeurs négatives la repoussent vers l'extérieur, pour qu'elle entoure l'icône plutôt que de se poser dessus."
L["How far the dispel-type ring sits inside the icon edge. Negative values push it outward into a halo around the icon instead."] = "À quelle distance à l'intérieur du bord de l'icône se trouve l'anneau de type de dissipation. Des valeurs négatives le repoussent vers l'extérieur en un halo autour de l'icône."
L["How far the effect runs along each edge from the corner before stopping. Small values leave four short brackets instead of a full outline."] = "Sur quelle distance l'effet s'étend le long de chaque bord depuis le coin avant de s'arrêter. De petites valeurs laissent quatre courts crochets au lieu d'un contour complet."
--[[Translation missing --]]
--[[ L["How far the shield may run past the end of the health bar, as a share of the bar's length. 0 keeps it inside the bar."] = "How far the shield may run past the end of the health bar, as a share of the bar's length. 0 keeps it inside the bar."--]] 
L["How fast the effect runs. On DF Dash this is how quickly the dashes march around the edge, and 0 holds them still. On the others it is the pulse rate, where 0 means the effect's own default speed."] = "À quelle vitesse l'effet s'exécute. Sur DF Tirets, c'est la vitesse à laquelle les tirets défilent le long du bord, et 0 les fige. Sur les autres, c'est le taux de pulsation, où 0 signifie la vitesse par défaut propre à l'effet."
L["How heavy the moving effect is. Separate from Border Thickness — the animation draws on its own layer, so it can be thicker or thinner than the border underneath."] = "L'épaisseur de l'effet en mouvement. Indépendant de l'épaisseur de la bordure — l'animation se dessine sur sa propre couche, elle peut donc être plus épaisse ou plus fine que la bordure sous-jacente."
L["How it works"] = "Comment ça marche"
--[[Translation missing --]]
--[[ L["How large the effect draws. On %s, the size of each sparkle; on %s and %s, how far the glow reaches beyond the border."] = "How large the effect draws. On %s, the size of each sparkle; on %s and %s, how far the glow reaches beyond the border."--]] 
--[[Translation missing --]]
--[[ L["How large the mock frame is drawn here. Changes nothing in game."] = "How large the mock frame is drawn here. Changes nothing in game."--]] 
L["How long each moving segment is. Short values read as darting sparks, long ones as a sweeping tail."] = "La longueur de chaque segment en mouvement. Des valeurs courtes se lisent comme des étincelles fugaces, des longues comme une traînée balayante."
--[[Translation missing --]]
--[[ L["How many dispellable debuffs get their own symbol. 1 shows the one the overlay is showing."] = "How many dispellable debuffs get their own symbol. 1 shows the one the overlay is showing."--]] 
L["How many groups sit in a column before a new column starts. At 8, every group shares one column."] = "Nombre de groupes placés dans une colonne avant de commencer une nouvelle colonne. À 8, tous les groupes partagent une seule colonne."
L["How many groups sit on a row before a new row starts. At 8, every group shares one row."] = "Nombre de groupes placés sur une ligne avant de commencer une nouvelle ligne. À 8, tous les groupes partagent une seule ligne."
L["How many separate lights travel around the border. More reads as busier and costs a little more to draw."] = "Combien de lumières distinctes se déplacent autour de la bordure. Un nombre plus élevé paraît plus chargé et coûte un peu plus cher à dessiner."
L["How much larger an important debuff renders. 1.00 keeps it the same size as the rest of the row."] = "De combien un affaiblissement important est agrandi. 1,00 conserve la même taille que le reste de la rangée."
L["How often aura countdown text refreshes. Smooth updates ten times a second, Performance once a second. Normal keeps the standard rate."] = "À quelle fréquence le texte de décompte des auras se rafraîchit. Lisse met à jour dix fois par seconde, Performance une fois par seconde. Normal conserve le taux standard."
L["How often to check range (seconds). Lower = more responsive but higher CPU. Default: 0.5s"] = "Fréquence vérification portée. (Déf: 0.5s)."
--[[Translation missing --]]
--[[ L["HOW SHOULD IT SHOW?"] = "HOW SHOULD IT SHOW?"--]] 
L["How the border colour mixes with whatever is behind it. Blend is normal. Add brightens and is what makes a colour glow. Modulate darkens. Disable ignores opacity entirely and draws the colour flat."] = "Comment la couleur de la bordure se mélange avec ce qui se trouve derrière elle. Fondu est normal. Ajout éclaircit et fait briller une couleur. Modulation assombrit. Désactiver ignore complètement l'opacité et dessine la couleur à plat."
--[[Translation missing --]]
--[[ L["How the effect's colour mixes with what is behind it. Add brightens whatever it crosses, so a red effect reads orange over a yellow border — it is what makes a glow glow. Blend draws the colour exactly as picked. Default keeps this effect's original look."] = "How the effect's colour mixes with what is behind it. Add brightens whatever it crosses, so a red effect reads orange over a yellow border — it is what makes a glow glow. Blend draws the colour exactly as picked. Default keeps this effect's original look."--]] 
L["How the Filter Designer works"] = "Comment fonctionne le Concepteur de filtres"
L["How the text sits inside its own box, once Anchor has decided where that box goes. Only visible on text wide enough to have slack — Anchor is what moves it around the element."] = "Comment le texte se positionne dans sa propre boîte, une fois que l'ancrage a décidé où va cette boîte. Visible uniquement sur un texte assez large pour avoir du jeu — l'ancrage est ce qui le déplace autour de l'élément."
--[[Translation missing --]]
--[[ L["How the texture repeats. Auto uses the texture's own setting (DandersFrames' patterned textures repeat, everything else stretches); Off stretches it to fit; the others repeat it in those directions."] = "How the texture repeats. Auto uses the texture's own setting (DandersFrames' patterned textures repeat, everything else stretches); Off stretches it to fit; the others repeat it in those directions."--]] 
L["How this renders"] = "Comment cela s'affiche"
L["How this works"] = "Comment cela fonctionne"
--[[Translation missing --]]
--[[ L["How visible the frame stays while the priest is in Spirit of Redemption."] = "How visible the frame stays while the priest is in Spirit of Redemption."--]] 
L["How would you like to configure the filters?"] = "Comment configurer les filtres ?"
L["HP"] = "PV"
L["HP Deficit"] = "Déficit de PV"
L["HP Percent"] = "Pourcentage de PV"
L["Hunter"] = "Chasseur"
L["Hybrid"] = "Hybride"
L["Hybrid Mode"] = "Mode hybride"
L["I understand, enable it"] = "J'ai compris, l'activer"
L["I, II, III..."] = "I, II, III..."
L["Icon"] = "Icône"
L["Icon Effects"] = "Effets d'icône"
L["Icon Height"] = "Hauteur d'icône"
L["Icon Offset X"] = "Décalage X d'Icône"
L["Icon Offset Y"] = "Décalage Y d'Icône"
L["Icon Opacity"] = "Opacité d'icône"
L["Icon Position"] = "Position d'icône"
L["Icon Ratio"] = "Ratio d'icône"
--[[Translation missing --]]
--[[ L["Icon side, spell name and timer sides, offsets."] = "Icon side, spell name and timer sides, offsets."--]] 
L["Icon Size"] = "Taille d'icône"
--[[Translation missing --]]
--[[ L["Icon size, how many, rows, borders, timers."] = "Icon size, how many, rows, borders, timers."--]] 
L["Icon size, scale & border"] = "Taille, ratio & bord"
L["Icon Spacing"] = "Espacement icône"
L["Icon Style"] = "Style icône"
L["Icon Text Settings"] = "Paramètres de texte d'icône"
L["Icon Width"] = "Largeur icône"
L["Icons"] = "Icônes"
L["Icons Alpha"] = "Opacité des icônes"
L["Icons and squares you placed yourself. You already chose these, so tooltips add less here."] = "Icônes et carrés que vous avez placés vous-même. Vous les avez déjà choisis, donc les infobulles apportent moins ici."
L["Icons Per Row"] = "Icônes / Ligne"
--[[Translation missing --]]
--[[ L["Identical on both frames."] = "Identical on both frames."--]] 
L["Identity & Roster"] = "Identité et effectif"
L["Identity gate: park/hide verdicts with reasons, latches, recovery"] = "Filtre d'identité : verdicts de mise en attente/masquage avec raisons, verrous, récupération"
L["Ignore"] = "Ignorer"
L["Ignore Full Health Fade"] = "Ignorer l'estomp. full PV"
L["Import"] = "Importer"
L["Import All"] = "Tout Importer"
L["Import All (%d)"] = "Tout Importer (%d)"
L["Import as Copy"] = "Importer comme copie"
L["Import Buffs Tab Defaults"] = "Import. tab Défaut amél."
L["Import cancelled"] = "Importation annulée"
L["Import Click Casting Profile"] = "Importer profil Click-Cast"
L["Import Current Text Settings"] = "Importer les paramètres de texte actuels"
L["Import failed"] = "Échec d'importation"
L["Import failed. Please try again or check for errors."] = "Échec de l'importation. Veuillez réessayer ou vérifier les erreurs."
L["Import failed: %s"] = "Échec de l'importation : %s"
L["Import Filter"] = "Importer un filtre"
L["Import for"] = "Importer pour"
L["Import from Buffs Tab"] = "Importer du Tab d'Améliorations"
L["Import Profile"] = "Importer un profil"
L["Import Selected"] = "Importer sélection"
L["Import Settings"] = "Importer paramètres"
L[ [=[Import settings into current profile?

]=] ] = [=[Importer les paramètres dans le profil actuel ? 

]=]
L[ [=[Import settings into current profile?

]=] ] = [=[Importer les paramètres dans le profil actuel ? 

]=]
L["Import String"] = "Importer chaîne"
L["Import Wizard"] = "Assistant d'import"
L["Import WoW Macros"] = "Importer Macros WoW"
L["Import your existing Buffs tab settings as defaults for all auras. Compatible settings will be applied automatically."] = "Importe vos paramètres existants de l'onglet « Améliorations » comme valeurs par défaut pour toutes les auras. Les paramètres compatibles seront appliqués automatiquement."
L["Import/Export"] = "Import/Export"
--[[Translation missing --]]
--[[ L["Important"] = "Important"--]] 
L["Important Debuffs"] = "Affaiblissements importants"
--[[Translation missing --]]
--[[ L["Important Glow"] = "Important Glow"--]] 
L["Important Spells"] = "Sorts Importants"
L["Important Spells Only"] = "Sorts importants uniquement"
L["Imported %d macro(s). "] = "%d macro(s) importée(s). "
L["Imported Profile"] = "Profil importé"
L["Imported profile: %s"] = "Profil importé : %s"
L["Imported!"] = "Importé !"
--[[Translation missing --]]
--[[ L["IMPROVED"] = "IMPROVED"--]] 
L["Improvements"] = "Améliorations"
--[[Translation missing --]]
--[[ L["In a Group"] = "In a Group"--]] 
--[[Translation missing --]]
--[[ L["In a Pet Battle"] = "In a Pet Battle"--]] 
--[[Translation missing --]]
--[[ L["In a Vehicle"] = "In a Vehicle"--]] 
--[[Translation missing --]]
--[[ L["In an Instance"] = "In an Instance"--]] 
L["In Any Buff"] = "Dans Toute amélioration"
--[[Translation missing --]]
--[[ L["In Combat"] = "In Combat"--]] 
L["In Combat Frame Fade"] = "Fondu du cadre en combat"
L["In Combat Only"] = "Combat Uni."
L["In Direct mode, all active big and external defensives are shown per unit (not just one). Adjust max count and layout on the Defensive Icon page."] = "En mode Direct, toutes les défenses majeures et externes actives sont affichées par unité (pas une seule). Ajustez le nombre maximum et la disposition sur la page Icône défensive."
--[[Translation missing --]]
--[[ L["In Front of the Bars"] = "In Front of the Bars"--]] 
L["in Hybrid or Blizzard mode."] = "en mode hybride ou Blizzard."
L["In My Buffs"] = "Dans Mes améliorations"
L["In Range Text"] = "Texte à portée"
L["In Text mode the timer joins the status text and uses its font, colour and position."] = "En mode texte, le minuteur rejoint le texte de statut et utilise sa police, sa couleur et sa position."
--[[Translation missing --]]
--[[ L["Include Portrait"] = "Include Portrait"--]] 
--[[Translation missing --]]
--[[ L["Include Realm Name"] = "Include Realm Name"--]] 
L["Incoming Heal"] = "Soin entrant"
L["Incoming Heal From Me Only"] = "Soin entrant uniquement de moi"
L["Incompatible Bindings"] = "Raccourcis inc."
--[[Translation missing --]]
--[[ L["Indexing settings..."] = "Indexing settings..."--]] 
L["Indicator Info"] = "Informations sur l’indicateur"
L["Indicators"] = "Indicateurs"
L["Indicators & Icons"] = "Indicateurs et icônes"
L["INFERRED TRACKING"] = "SUIVI SOUS-ENTENDU"
L["Info (All)"] = "Infos"
L["Inherit"] = "Hériter"
L["Inherit (Frame)"] = "Hériter (Cadre)"
L["Inherit (Global)"] = "Hériter (Global)"
L["Inherited value: %s"] = "Valeur héritée : %s"
--[[Translation missing --]]
--[[ L["Initials"] = "Initials"--]] 
L["In-Range / OOR Text"] = "Texte à portée / hors de portée"
L["Insanity"] = "Folie"
L["Inset"] = "Encart"
L["Inside (Bottom)"] = "À l'intérieur (Bas)"
L["Inside (Top)"] = "À l'intérieur (Haut)"
--[[Translation missing --]]
--[[ L["Inside cards: %d per row"] = "Inside cards: %d per row"--]] 
L["Inside dungeons, raids, arenas and battlegrounds the frames hold the in-combat opacity the whole visit — no fading out between pulls."] = "À l'intérieur des donjons, raids, arènes et champs de bataille, les cadres conservent l'opacité de combat pendant toute la visite — aucun fondu entre les pulls."
--[[Translation missing --]]
--[[ L["Inside Left"] = "Inside Left"--]] 
--[[Translation missing --]]
--[[ L["Inside Right"] = "Inside Right"--]] 
L["Instanced / PvP"] = "Instance / JcJ"
L["Instanced/PvP"] = "Instance/JcJ"
L["instead of Command for left click modifiers."] = "au lieu de Command pour les modificateurs de clic gauche."
L["Integration"] = "Intégration"
L["Integration (advanced):"] = "Intégration (avancé) :"
L["Integrations"] = "Intégrations"
--[[Translation missing --]]
--[[ L["Interface"] = "Interface"--]] 
L["Interrupt Settings"] = "Options d'Interruption"
L["Interrupt Text"] = "Texte d'interruption"
L["Interrupt Text Position"] = "Position du texte d'interruption"
--[[Translation missing --]]
--[[ L["Interrupted"] = "Interrupted"--]] 
--[[Translation missing --]]
--[[ L["Interrupted / Failed"] = "Interrupted / Failed"--]] 
L["Interrupted Flash Duration"] = "Durée de l'éclair d'interruption"
L["Interrupted Visual"] = "Visuel d'interruption"
L["Interrupted: %s"] = "Interrompu : %s"
--[[Translation missing --]]
--[[ L["Interruptible"] = "Interruptible"--]] 
L["Interruptible Color"] = "Couleur interruptible"
L["Interruptible First"] = "Interruptible en premier"
L["Invalid format (expected !DFC1! or DF01: header)"] = "Format invalide (en-tête !DFC1! ou DF01 : attendu)"
L["Invalid profile data"] = "Données de profil invalides"
L["is already bound to:"] = "est déjà lié à :"
L["is secret-tracked"] = "est suivi secrètement."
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
L["item"] = "élément"
L["Item already in list"] = "élément déjà dans la liste"
L["items"] = "éléments"
L["Items"] = "Objets"
L["Join a raid group (2-5 players works best)"] = "Rejoignez un groupe (2-5 jrs)"
L["Join the DandersFrames Discord"] = "Rejoindre le Discord de DandersFrames"
L["Just Reload"] = "Juste recharger"
L["Justify H"] = "Justification H"
L["Justify V"] = "Justification V"
L["Keep Buffs"] = "Garder les Améliorations"
--[[Translation missing --]]
--[[ L["Keep Health Bar Inside Border"] = "Keep Health Bar Inside Border"--]] 
--[[Translation missing --]]
--[[ L["Keep Health Bar Inside Border is on (Frame page), so the resource bar keeps inside the border too"] = "Keep Health Bar Inside Border is on (Frame page), so the resource bar keeps inside the border too"--]] 
L["Keep important debuffs"] = "Conserver les affaiblissements importants"
L["Keep when offline/left"] = "Garder si hors ligne/quitté"
L["Keep when offline/left Tooltip"] = "Conserver hors ligne/quitté l'infobulle"
--[[Translation missing --]]
--[[ L["Keeps the bar inside the frame border. Leave off to keep the bar as long as the health bar, overlapping the frame border where the two meet."] = "Keeps the bar inside the frame border. Leave off to keep the bar as long as the health bar, overlapping the frame border where the two meet."--]] 
--[[Translation missing --]]
--[[ L["Keeps the link but shares nothing. Each frame keeps its current settings."] = "Keeps the link but shares nothing. Each frame keeps its current settings."--]] 
L["Keeps the resource bar exactly as long as the health bar, following the frame when it resizes. The matched size slider greys out while this is on; Thickness stays yours. Because the bar is pinned by its ends, the Anchor only takes effect along the other axis."] = "Maintient la barre de ressource exactement à la même longueur que la barre de vie et la fait suivre lorsque le cadre est redimensionné. Le curseur de taille correspondante est désactivé lorsque cette option est active ; l’épaisseur reste à votre choix. Comme la barre est ancrée par ses extrémités, l’ancrage ne s’applique que sur l’autre axe."
L["Keeps the resource bar the same width as the health bar it sits under, so it stays lined up when you resize the frame. The Width slider below greys out while this is on."] = "Conserve la barre de ressource à la même largeur que la barre de vie sous laquelle elle se trouve, pour qu'elle reste alignée lorsque vous redimensionnez le cadre. Le curseur de largeur ci-dessous se grise tant que ceci est activé."
L["Keeps the wash inside the filled part of the health bar, so it shrinks as the unit takes damage instead of covering the empty section too."] = "Conserve le lavage de couleur dans la partie remplie de la barre de vie, pour qu'il rétrécisse à mesure que l'unité subit des dégâts au lieu de couvrir aussi la section vide."
L["Key Already Bound"] = "Touche déjà liée"
L["Key Used Elsewhere"] = "Touche utilisée ailleurs"
--[[Translation missing --]]
--[[ L["Kick Not Ready"] = "Kick Not Ready"--]] 
L["Label (optional)"] = "Étiquette (facultatif)"
L["Label Color"] = "Couleur Étiquette"
L["Label Format"] = "Format d'Étiquette"
L["Label Name"] = "Nom Étiquette"
L["Label Position"] = "Posit. Étiquette"
L["Label:"] = "Étiquette :"
L["Language"] = "Langue"
L["Last Party Frame"] = "Dernier cadre de groupe"
L["Last Raid Frame"] = "Dernier cadre de raid"
L["Last Unit"] = "Dernière Unité"
L["Later"] = "Plus tard"
--[[Translation missing --]]
--[[ L["Layer"] = "Layer"--]] 
--[[Translation missing --]]
--[[ L["Layer 2: Pattern"] = "Layer 2: Pattern"--]] 
--[[Translation missing --]]
--[[ L["Layer 3: Shading"] = "Layer 3: Shading"--]] 
L["Layout"] = "Disposition"
L["Layout (Direct Mode)"] = "Disposition (Mode Direct)"
L["Layout Direction"] = "Direction de la disposition"
L["Layout Group"] = "Groupe de disposition"
L["Layout Groups"] = "Groupes de disposition"
L["LAYOUT GROUPS"] = "GROUPES DE DISPOSITION"
L["Layout Mode"] = "Mode de disposition"
L["Layout Name"] = "Nom de la disposition"
L["Layout:"] = "Disposition :"
--[[Translation missing --]]
--[[ L["Layout: %s"] = "Layout: %s"--]] 
L["Leader Icon"] = "Icône de chef"
--[[Translation missing --]]
--[[ L["Leans the texture's stripes the other way."] = "Leans the texture's stripes the other way."--]] 
L["Left"] = "Gauche"
L["Left Click"] = "Clic Gauche"
L["Left Edge"] = "Bord Gauche"
L["Left of Health Bar"] = "À gauche de la barre de vie"
L["Left of Owner"] = "À gauche du joueur"
L["Left of Party"] = "À gauche du groupe"
L["Left of Raid"] = "À gauche du raid"
L["Left to Right"] = "Gauche à droite"
L["Left-click to add/edit binding"] = "Clic-gauche lier"
L["Left-click to select"] = "Clic gauche pour sélectionner"
L["Left-Click:"] = "Clic-gauche :"
L["Left-click: Bind"] = "Clic-gauche lier"
L["Let Masque Control Aura Borders"] = "Laisser Masque gérer les Bordures d'Auras"
L["Let me configure it myself"] = "Je le configure"
L["Level"] = "Niveau"
--[[Translation missing --]]
--[[ L["Level (Difficulty Color)"] = "Level (Difficulty Color)"--]] 
L["Limited Options"] = "Options limitées"
L["Line"] = "Ligne"
L["Lines below this level are not recorded at all, so raising it keeps a long capture readable and stops chatter evicting the part you need. Lowering it again only affects what is logged from that point on."] = "Les lignes situées en dessous de ce niveau ne sont pas enregistrées du tout. L’augmenter permet donc de garder une longue capture lisible et d’éviter que des messages superflus ne chassent la partie dont vous avez besoin. Le diminuer à nouveau ne modifie que ce qui sera enregistré à partir de ce moment."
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
L["Link: %s"] = "Lié : %s"
--[[Translation missing --]]
--[[ L["Linked by default"] = "Linked by default"--]] 
L["LINKED FILTERS"] = "FILTRES LIÉS"
--[[Translation missing --]]
--[[ L["Linked Frames"] = "Linked Frames"--]] 
--[[Translation missing --]]
--[[ L["Linked frames, back to just the default Player and Target link"] = "Linked frames, back to just the default Player and Target link"--]] 
L["Linked Settings"] = "Paramètres liés"
--[[Translation missing --]]
--[[ L["Linked to %s — %s. Linked settings changed here also change %s."] = "Linked to %s — %s. Linked settings changed here also change %s."--]] 
--[[Translation missing --]]
--[[ L["linked with"] = "linked with"--]] 
L["List"] = "Liste"
L["list debug commands (on/off toggles debug logging)"] = "lister les commandes de débogage (on/off active/désactive la journalisation de débogage)"
L["Live Log"] = "Journal en direct"
L["Live Testing"] = "Test en direct"
L["Loading..."] = "Chargement..."
L["LOADOUT ASSIGNMENTS"] = "ATTRIBUTIONS D'ENSEMBLE"
L["Loadout expects: %s"] = "Ensemble attendu : %s"
L["Lock"] = "Verrouiller"
L["Lock Frames"] = "Verrouiller Cadres"
L["Lock Position"] = "Verrouiller Posi."
--[[Translation missing --]]
--[[ L["Lock them so they can't be dragged by accident."] = "Lock them so they can't be dragged by accident."--]] 
L["lock/unlock party frames"] = "verrouiller/déverrouiller les cadres de groupe"
L["lock/unlock raid frames"] = "verrouiller/déverrouiller les cadres de raid"
L["Locked by Auto Layout"] = "Verrouillé par la mise en page auto"
L["Log entries: %d"] = "Entrées du journal : %d"
L["Log Viewer"] = "Log"
L["Logged Categories"] = "Catégories journalisées"
--[[Translation missing --]]
--[[ L["Login Message"] = "Login Message"--]] 
L["Look"] = "Apparence"
L["Loop Interval (sec)"] = "Fréq (sec)"
L["Low"] = "Bas"
L["Low Health (0%)"] = "0%"
L["Lua script errors and pcall failures"] = "Erreurs de script Lua et échecs de pcall"
L["Lunar Power"] = "Puissance Astrale"
L["Mac Limitation"] = "Limitation Mac"
L["Macro Options:"] = "Options Macro :"
L["Macro text exceeds 255 characters"] = "Le texte de la macro dépasse 255 caractères"
L["Macro Text:"] = "Texte Macro :"
L["Macro: "] = "Macro : "
L["Macros"] = "Macros"
L["Maelstrom"] = "Maelström"
L["Mage"] = "Mage"
L["Magic"] = "Magique"
--[[Translation missing --]]
--[[ L["Magic debuffs, whoever can dispel them."] = "Magic debuffs, whoever can dispel them."--]] 
L["Major defensive cooldowns like Divine Shield, Ice Block, or Barkskin."] = "Temps de recharge défensifs majeurs comme Bouclier Divin, Bloc de Glace ou Écorce."
L["Make icons click-through for external click-casting addons. Not needed for DF built-in click-casting."] = "Rendre les icônes non-cliquables pour les addons externes de click-casting. Pas nécessaire pour le click-casting intégré de DF."
--[[Translation missing --]]
--[[ L["Make Own Template"] = "Make Own Template"--]] 
L["Makes boss, role and priority debuffs stand out in the normal debuff row."] = "Fait ressortir les affaiblissements de boss, de rôle et prioritaires dans la rangée d'affaiblissements normale."
L["Makes this binding work everywhere, consuming the keybind."] = "Faire fonctionner ce raccourci partout, le rendant indisponible pour les autres addons."
L["Mana"] = "Mana"
L["Manage"] = "Gérer"
L["Manage Filters"] = "Gérer les filtres"
--[[Translation missing --]]
--[[ L["Manage modules"] = "Manage modules"--]] 
L["Manage Profiles"] = "Gérer les Profils"
L["Marching Ants"] = "Fourmis"
L["Mark nicknames"] = "Marquer les surnoms"
L["Mark of the Wild (Druid)"] = "Marque du Fauve"
L["Marker"] = "Marqueur"
L["Marker Color"] = "Couleur du marqueur"
L["Marker Corner"] = "Coin du marqueur"
L["Marker Offset X"] = "Décalage X du marqueur"
L["Marker Offset Y"] = "Décalage Y du marqueur"
L["Marker Size"] = "Taille du marqueur"
L["Marker style"] = "Style du marqueur"
L["Marker Symbol Color"] = "Couleur du symbole du marqueur"
--[[Translation missing --]]
--[[ L["Markers"] = "Markers"--]] 
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = [=[L'addon Masque n'est pas installé.

Masque permet de styliser les icônes d'améliorations/affaiblissements avec des textures personnalisées. Installez Masque depuis CurseForge pour activer.]=]
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = [=[L'addon Masque n'est pas installé.

Masque permet de styliser les icônes d'améliorations/affaiblissements avec des textures personnalisées. Installez Masque depuis CurseForge pour activer.]=]
L["Masque Integration"] = "Masque Intro."
L["Master"] = "Principal"
L["Match"] = "Correspondance"
L["Match ALL groups"] = "Correspondre à TOUS les groupes"
L["Match ANY group"] = "Correspondre à N'IMPORTE QUEL groupe"
L["Match Frame Height"] = "Ajust. Hauteur"
L["Match Frame Width"] = "Ajust. Largeur"
L["Match Health Bar Height"] = "Adapter à la hauteur de la barre de vie"
L["Match Health Bar Width"] = "Adapter à la largeur de la barre de vie"
L["Match Health Bar Width/Height"] = "Ajust. PV"
L["Match Icon Size"] = "Correspondre à la taille de l'icône"
L["Match Owner Height"] = "Ajust. propriétaire H"
L["Match Owner Width"] = "Ajust. propriétaire L"
L["Matched (not applied)"] = "Correspondance trouvée (non appliquée)"
L["Material Icons Preview"] = "Aperçu des Material Icons"
L["Max Bars"] = "Barres max"
L["Max Buffs"] = "Améliorations max"
L["Max Debuffs"] = "Affaiblissements max"
L["Max Health"] = "PV Max"
L["Max HP"] = "PV max"
L["Max HP Reduction %"] = "% de réduction des PV max"
L["Max Icons"] = "Max Icônes"
L["Max Length (0=off)"] = "L. Max (0=off)"
L["Max Log Entries"] = "Entrées. Max"
L["Max Name Length"] = "Long. max. du nom"
L["Max Slots"] = "Max"
--[[Translation missing --]]
--[[ L["Max Symbols"] = "Max Symbols"--]] 
L["Max Text Width"] = "Largeur de texte max"
L["Maximum saved colors reached (%d)"] = "Nombre maximal de couleurs enregistrées atteint (%d)"
L["Medium"] = "Moyen"
L["Medium Health (50%)"] = "50%"
L["Melee DPS"] = "DPS mêlée"
L["Members"] = "Membres"
L["MEMBERS"] = "MEMBRES"
L["Menu"] = "Menu"
L["Middle"] = "Milieu"
L["Middle Click"] = "Clic milieu"
L["Min Stacks to Show"] = "Min. Piles avant affich."
L["Minimal"] = "Minimal"
L["Minimap"] = "Minicarte"
L["Minimum Log Level"] = "Min. Niveau"
--[[Translation missing --]]
--[[ L["Minutes"] = "Minutes"--]] 
--[[Translation missing --]]
--[[ L["Mirror"] = "Mirror"--]] 
--[[Translation missing --]]
--[[ L["Mirror All"] = "Mirror All"--]] 
--[[Translation missing --]]
--[[ L["Mirrored"] = "Mirrored"--]] 
L["Missing Buff"] = "Amélioration manquante"
L["Missing Buff Alpha"] = "Opacité des buffs manquants"
L["Missing Buffs"] = "Amélio manquantes"
L["Missing Health"] = "Vie manquante"
L["Missing Health Alpha"] = "Opacité des PV manquants"
L["Missing Health Color"] = "Couleur des PV manquants"
--[[Translation missing --]]
--[[ L["Missing Health Gradient"] = "Missing Health Gradient"--]] 
L["Missing Health Only"] = "PV manquants uniquement"
L["Missing Health Texture"] = "Texture PV"
--[[Translation missing --]]
--[[ L["Missing textures"] = "Missing textures"--]] 
L["Missing Trigger"] = "Déclencheur d'absence"
L["Mod"] = "Mod"
L["Mode"] = "Mode"
L["Modified"] = "Modifié"
L["Modulate"] = "Modulation"
--[[Translation missing --]]
--[[ L["Modules"] = "Modules"--]] 
--[[Translation missing --]]
--[[ L["Modules page"] = "Modules page"--]] 
L["Monk"] = "Moine"
L["Monochrome"] = "Monochrome"
L["Monochrome Outline"] = "Contour monochrome"
L["Monochrome Thick Outline"] = "Contour épais monochrome"
L["Most Urgent"] = "Plus urgent"
--[[Translation missing --]]
--[[ L["Mounted"] = "Mounted"--]] 
L["Mouse 4"] = "Souris 4"
L["Mouse 5"] = "Souris 5"
L["Mouse 6"] = "Souris 6"
L["Mouse 7"] = "Souris 7"
L["Mouse 8"] = "Souris 8"
L["Mouseover"] = "Survol"
L["Mouseover → Target (Harmful)"] = "Survol → Cible (néfaste)"
L["Mouseover → Target (Helpful)"] = "Survol → Cible (bénéfique)"
L["Mouseover → Target → Self (Helpful)"] = "Survol → Cible → Soi-même (bénéfique)"
L["Mouseover Only (Helpful)"] = "Survol uniquement (bénéfique)"
--[[Translation missing --]]
--[[ L["Move this ring one step in."] = "Move this ring one step in."--]] 
--[[Translation missing --]]
--[[ L["Move this ring one step out."] = "Move this ring one step out."--]] 
L["Movement"] = "Mouvement"
L["Moves the effect in or out from the edge, independently of the border. Push it outward to make a glow spill past the frame."] = "Déplace l'effet vers l'intérieur ou l'extérieur du bord, indépendamment de la bordure. Poussez-le vers l'extérieur pour qu'une lueur déborde du cadre."
L["Moves the glow to the opposite side (no HP side instead of max HP side)."] = "Déplace lueur sur l'autre extrem."
--[[Translation missing --]]
--[[ L["Moves the lower piece (the tail) left or right on its own."] = "Moves the lower piece (the tail) left or right on its own."--]] 
--[[Translation missing --]]
--[[ L["Moving frames needs it. Enable DandersMover in the AddOns list, then reload."] = "Moving frames needs it. Enable DandersMover in the AddOns list, then reload."--]] 
L["Multi Select"] = "Choix Multi"
L["Multiple bindings on the same key may not work as expected. Save anyway?"] = "Plusieurs raccourcis sur la même touche peuvent ne pas fonctionner comme prévu. Enregistrer quand même ?"
L["Multiple effects color the background. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."] = "Plusieurs effets colorent l'arrière-plan. L'amélioration active s'affiche ; si plusieurs sont actives à la fois, la priorité la plus élevée se dessine au-dessus et les teintes translucides se mélangent."
L["Multiple effects color the health bar. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."] = "Plusieurs effets colorent la barre de vie. L'amélioration active s'affiche ; si plusieurs sont actives à la fois, la priorité la plus élevée se dessine au-dessus et les teintes translucides se mélangent."
--[[Translation missing --]]
--[[ L["Multiply (MOD)"] = "Multiply (MOD)"--]] 
L["Music"] = "Musique"
L["My added"] = "Mes ajouts"
L["My Auras First"] = "Mes auras en premier"
L["My Buffs"] = "Mes améliorations"
L["My Group First"] = "MonGrp 1"
L["My Heals"] = "Mes soins"
L["My Heals Color"] = "Couleur de mes soins"
L["My Party Frame"] = "Mon cadre de groupe"
L["My Raid Frame"] = "Mon cadre de raid"
L["My Wizards"] = "Mes assistants"
L["Mythic"] = "Mythique"
L["Mythic has fixed range"] = "Mythique a un max fixe"
L["Name"] = "Nom"
L["Name Alpha"] = "Opacité"
L["Name already exists"] = "Ce nom existe déjà"
L["Name Anchor"] = "Ancre du nom"
L["Name Color"] = "Couleur du nom"
--[[Translation missing --]]
--[[ L["Name Format"] = "Name Format"--]] 
L["Name Precedence"] = "Priorité du nom"
L["Name precedence"] = "Priorité du nom"
L["Name Text"] = "Texte du nom"
L["Name Text Alpha"] = "Opacité du nom"
L["Name Text Color"] = "Couleur du nom"
L["Name the duplicated filter:"] = "Nommez le filtre dupliqué :"
L["Name the duplicated preset:"] = "Nommez le préréglage dupliqué :"
L["Name the duplicated template:"] = "Nommez le modèle dupliqué :"
L["Name the new filter:"] = "Nommez le nouveau filtre :"
L["Name the new preset:"] = "Nommez le nouveau préréglage :"
L["Name the new template:"] = "Nommez le nouveau modèle :"
L["Name X Offset"] = "X"
L["Name Y Offset"] = "Y"
L["Name:"] = "Nom :"
L["Names on frames decided by"] = "Noms sur les cadres décidés par"
L["Need support? Join our Discord"] = "Besoin d'aide ? Rejoignez notre Discord"
--[[Translation missing --]]
--[[ L["Needs attention"] = "Needs attention"--]] 
L["Needs re-link"] = "Nécessite une reliaison"
L["Needs the current game build — these sound triggers aren't available on this client yet."] = "Nécessite la version de jeu actuelle — ces déclencheurs sonores ne sont pas encore disponibles sur ce client."
--[[Translation missing --]]
--[[ L["Neutral"] = "Neutral"--]] 
L["Never"] = "Jamais"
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
L["New"] = "Nouveau"
L["New Binding"] = "Nouveau Raccourci"
L["New Feature"] = "Nouvelle fonctionnalité"
L["New Feature: Frame Border Overlay"] = "Nouvelle fonctionnalité : Superposition de bordure"
L["New Features"] = "Nouvelles fonctionnalités"
L["New Option"] = "Nouvelle Option"
L["New Profile"] = "Nouveau profil"
L["New question"] = "Nouvelle question"
L["Newest First"] = "Plus récent d'abord"
L["Next"] = "Suivant"
L["Next Part"] = "Partie suivante"
L["Nickname"] = "Surnom"
L["Nickname Settings"] = "Paramètres de surnom"
L["Nicknames"] = "Surnoms"
L["Nicknames are account-wide — shared across every character and profile, on both Party and Raid."] = "Les surnoms sont partagés à l'échelle du compte — communs à tous les personnages et profils, en groupe comme en raid."
L["No"] = "Non"
L["No %s effects configured."] = "Aucun effet de %s configuré."
L["No action selected"] = "Aucune action sélectionnée"
L["No auto-profile is currently active or being edited."] = "Aucun profil automatique n'est actif ou en cours d'édition."
L["No B.net friends found."] = "Aucun ami Battle.net trouvé."
--[[Translation missing --]]
--[[ L["No bars"] = "No bars"--]] 
L["No bindings to clear."] = "Aucun raccourci à effacer."
L["No Boss Debuffs"] = "Aucun affaiblissement de boss"
L["no branch"] = "no branch"
--[[Translation missing --]]
--[[ L["No built-in spell list on WoW Forever yet. Create a custom filter, then add spells by ID."] = "No built-in spell list on WoW Forever yet. Create a custom filter, then add spells by ID."--]] 
L["No built-in wizards available yet. Check back after updates!"] = "Aucun assistant intégré disponible. Revenez plus tard !"
L["No categories selected"] = "Aucune catégorie sélectionnée"
L["No changelog available."] = "Aucune note de mise à jour disponible."
L["No characters found."] = "Aucun personnage trouvé."
L["No custom wizards yet. Click 'New Wizard' to create one!"] = "Aucun assistant personnalisé. Cliquez sur « Nouvel assistant » pour en créer un !"
L["No data to export"] = "Aucune donnée à exporter"
L["No default profile set"] = "Aucun profil par défaut défini"
L["No dispel overlay is displayed."] = "Aucune superposition de dissipation n'est affichée."
--[[Translation missing --]]
--[[ L[ [=[No effects configured yet.
Add one from a spell or a filter above.]=] ] = [=[No effects configured yet.
Add one from a spell or a filter above.]=]--]] 
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = "Aucun effet configuré pour le moment. Cliquez sur « + Ajouter un indicateur » pour commencer."
L[ [=[No effects configured yet.
Pick a style above to get started.]=] ] = [=[Aucun effet configuré pour le moment.
Choisissez un style ci-dessus pour commencer.]=]
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = "Aucun effet configuré. Cliquez sur '+ Ajouter un indicateur' pour commencer."
L[ [=[No effects configured yet.
Pick a style above to get started.]=] ] = [=[Aucun effet configuré pour le moment.
Choisissez un style ci-dessus pour commencer.]=]
L["No filters available"] = "Aucun filtre disponible"
L["No filters linked yet"] = "Aucun filtre lié pour le moment"
--[[Translation missing --]]
--[[ L["No frames are linked. Use Link Two Frames to link two."] = "No frames are linked. Use Link Two Frames to link two."--]] 
L["No group members found."] = "Aucun membre du groupe trouvé."
L["No groups yet. Click '+ Add Group' to create one."] = "Aucun groupe pour le moment. Cliquez sur « + Ajouter un groupe » pour en créer un."
L["No item equipped"] = "Aucun objet équipé"
L["No items yet"] = "Aucun objet pour le moment"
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
L["No matching text elements. Try a different filter or click '+ Add Text Element'."] = "Aucun élément de texte correspondant. Essayez un autre filtre ou cliquez sur « + Ajouter un élément de texte »."
L["No members yet"] = "Pas encore de membres"
L["No nickname rules yet. Add one above."] = "Aucune règle de surnom pour le moment. Ajoutez-en une ci-dessus."
L["No nicknames received yet."] = "Aucun surnom reçu pour le moment."
L["No override matching \"%s\" on layout \"%s\"."] = "Aucun remplacement correspondant à « %s » sur la mise en page « %s »."
--[[Translation missing --]]
--[[ L["No position settings"] = "No position settings"--]] 
L["No profile to export"] = "Aucun profil à exporter"
L["No recent colors yet"] = "Aucune couleur récente pour le moment"
L["No results found"] = "Aucun résultat trouvé"
L["No saved colors yet"] = "Aucune couleur enregistrée pour le moment"
L["No saved position to reset to."] = "Aucune position enregistrée à réinitialiser."
L["No script to run."] = "Aucun script à exécuter."
L[ [=[No settings found.
Try different keywords.]=] ] = [=[Aucun paramètre trouvé.
Essayez d'autres mots-clés.]=]
L[ [=[No settings found.
Try different keywords.]=] ] = [=[Aucun paramètre trouvé.
Essayez d'autres mots-clés.]=]
L["No sound file selected. Choose a sound from the dropdown or enter a custom path."] = "Aucun fichier son sélectionné. Choisissez un son dans la liste déroulante ou entrez un chemin personnalisé."
L["No spells available for this class"] = "Aucun sort disponible pour cette classe"
L["No text elements yet. Click '+ Add Text Element' to create one."] = "Aucun élément de texte pour le moment. Cliquez sur « + Ajouter un élément de texte » pour en créer un."
L["No thanks"] = "Non merci"
L[ [=[No trackable spells found for this spec.

You can select a different spec using the dropdown above.]=] ] = [=[Aucun sort traçable trouvé pour cette spécialisation. 

Vous pouvez sélectionner une autre spécialisation via le menu déroulant ci-dessus.]=]
L[ [=[No trackable spells found for this spec.

You can select a different spec using the dropdown above.]=] ] = [=[Aucun sort traçable trouvé pour cette spécialisation. 

Vous pouvez sélectionner une autre spécialisation via le menu déroulant ci-dessus.]=]
L["No wizard selected. Go to 'My Wizards' tab to select or create a wizard first."] = "Aucun assistant sélectionné. Accédez à l'onglet « Mes assistants » pour sélectionner ou créer d'abord un assistant."
L["Noisy category"] = "Catégorie bruyante"
L["None"] = "Aucun"
L["None (no clamping)"] = "Aucun (pas de serrage)"
L["None / Physical"] = "Aucun / Physique"
L["None active (using global settings)"] = "Aucun actif (en utilisant les paramètres globaux)"
--[[Translation missing --]]
--[[ L["Non-Player"] = "Non-Player"--]] 
L["Non-Player Debuffs"] = "Affaiblissements non liés à un joueur"
L["Normal"] = "Normal"
L["Normal (BLEND)"] = "Normal (MÉLANGE)"
L["Normal Dispels"] = "Dissipations normales"
L["Northern Sky Raid Tools can also show nicknames on DandersFrames frames. Choose which one decides the names shown here."] = "Northern Sky Raid Tools peut aussi afficher des surnoms sur les cadres DandersFrames. Choisissez lequel décide des noms affichés ici."
L["Not available for Debuffs. Use Layout Groups instead."] = "Non disponible pour les affaiblissements. Utilisez plutôt les groupes de mise en page."
--[[Translation missing --]]
--[[ L["Not available on a Power Infusion Helper signal."] = "Not available on a Power Infusion Helper signal."--]] 
L["Not Available on Raid Frames"] = "Non disponible sur les cadres de raid"
L["Not available while this effect has more than one condition group."] = "Non disponible tant que cet effet a plus d'un groupe de conditions."
L["Not Cancelable"] = "Non annulable"
--[[Translation missing --]]
--[[ L["Not everything is listed: a few controls and ordered lists are not tracked here."] = "Not everything is listed: a few controls and ordered lists are not tracked here."--]] 
--[[Translation missing --]]
--[[ L["Not for filters"] = "Not for filters"--]] 
L["Not in a raid group"] = "Pas dans un groupe de raid"
L["not in database"] = "absent de la base de données"
L["Not in use"] = "Non utilisé"
--[[Translation missing --]]
--[[ L["Not Interruptible"] = "Not Interruptible"--]] 
--[[Translation missing --]]
--[[ L["Not linked. Each frame has its own."] = "Not linked. Each frame has its own."--]] 
--[[Translation missing --]]
--[[ L["Not linked. Each frame keeps its own setting."] = "Not linked. Each frame keeps its own setting."--]] 
--[[Translation missing --]]
--[[ L["Not needed"] = "Not needed"--]] 
L["Not Now"] = "Pas maintenant"
--[[Translation missing --]]
--[[ L["Not reset: %s"] = "Not reset: %s"--]] 
L["Not Set"] = "Non défini"
L["Not used yet — pick it on a page that shows auras"] = "Pas encore utilisé — choisissez-le sur une page qui affiche des auras"
L["Note"] = "Remarque"
L["Note: Cmd + Left Click unavailable on Mac"] = "Remarque : Cmd + clic gauche indisponible sur Mac"
L["Note: Font sizes are not changed. Adjust sizes in each element's page."] = "Remarque : Les tailles de police ne sont pas modifiées. Ajustez les tailles dans la page de chaque élément."
L["Note: Some imported spells may not work with your current class/spec"] = "Remarque : certains sorts importés peuvent ne pas fonctionner avec votre classe/spécialisation actuelle"
L["Nothing is displayed for dispellable debuffs."] = "Rien n'est affiché pour les affaiblissements dissipables."
L["Nothing ticked — this indicator will not show."] = "Rien n'est coché — cet indicateur ne s'affichera pas."
L["Notice"] = "Avis"
L["Notifications"] = "Notifications"
L["Notify me when a newer version is available"] = "Me notifier quand une nouvelle version est disponible"
L["Off"] = "Désactivé"
--[[Translation missing --]]
--[[ L["Off (Stretch)"] = "Off (Stretch)"--]] 
L["Off Mode"] = "Mode désactivé"
--[[Translation missing --]]
--[[ L["Off: the helper watches everyone. Your list is kept for next time."] = "Off: the helper watches everyone. Your list is kept for next time."--]] 
--[[Translation missing --]]
--[[ L["Off: the helper works wherever you are."] = "Off: the helper works wherever you are."--]] 
--[[Translation missing --]]
--[[ L["Off: the helper's effects only appear while your Power Infusion is off cooldown."] = "Off: the helper's effects only appear while your Power Infusion is off cooldown."--]] 
--[[Translation missing --]]
--[[ L["Off: the Power Infusion icon, on everyone worth infusing. On: the buff they actually used — one of them, if several are up at once."] = "Off: the Power Infusion icon, on everyone worth infusing. On: the buff they actually used — one of them, if several are up at once."--]] 
L["Off: this aura shares the frame's single border. If two auras both want it, the higher Priority one shows."] = "Désactivé : cette aura partage la bordure unique du cadre. Si deux auras la veulent toutes les deux, celle avec la priorité la plus élevée s'affiche."
L["Offensive Cooldowns"] = "Temps de recharge offensifs"
L["Offline"] = "Hors ligne"
L["Offset X"] = "Décalage X"
L["Offset Y"] = "Décalage Y"
L["OK"] = "OK"
L["Okay"] = "OK"
L["Oldest First"] = "Plus ancien d'abord"
--[[Translation missing --]]
--[[ L["On"] = "On"--]] 
--[[Translation missing --]]
--[[ L["On the Health Ring"] = "On the Health Ring"--]] 
--[[Translation missing --]]
--[[ L["On Top of Health Bar"] = "On Top of Health Bar"--]] 
--[[Translation missing --]]
--[[ L["On Top of Health Bar draws the resource bar over the health bar, wherever Anchor and the offsets put it. The other choices run it along that side of the frame and shorten the health bar to make room, so the health bar can't show through when the frame fades. Frames that don't show a resource bar keep the whole health bar."] = "On Top of Health Bar draws the resource bar over the health bar, wherever Anchor and the offsets put it. The other choices run it along that side of the frame and shorten the health bar to make room, so the health bar can't show through when the frame fades. Frames that don't show a resource bar keep the whole health bar."--]] 
L["On: it draws its own border alongside the others. Give them different Insets so they nest instead of covering each other."] = "Activé : elle dessine sa propre bordure aux côtés des autres. Donnez-leur des retraits différents pour qu'elles s'emboîtent au lieu de se superposer."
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
L["Only All Debuffs shows every debuff: all the categories combined still miss some debuffs."] = "Seul Tous les affaiblissements montre tous les affaiblissements : toutes les catégories combinées en manquent encore certains."
L["Only changed settings will be saved"] = "Seuls les paramètres modifiés seront enregistrés"
L["Only Dispellable Debuffs"] = "Uniquement les débuffs dispersables"
--[[Translation missing --]]
--[[ L["Only for position and direction."] = "Only for position and direction."--]] 
L["Only highlight threat while YOU are tanking. As a healer or damage dealer the highlight stays off entirely."] = "Ne surligne la menace que si VOUS tenez le tank. En tant que soigneur ou attaquant, le surlignage reste totalement désactivé."
--[[Translation missing --]]
--[[ L["Only in a Raid Group"] = "Only in a Raid Group"--]] 
L["Only My Buffs"] = "Seulement mes buffs"
--[[Translation missing --]]
--[[ L["Only on My Frame"] = "Only on My Frame"--]] 
--[[Translation missing --]]
--[[ L["Only plays while the helper is showing."] = "Only plays while the helper is showing."--]] 
L["Only show buffs that you cast. Applies to all buff filters."] = "Affiche uniquement les améliorations que vous lancez. S'applique à tous les filtres d'amélioration."
L["Only show casts from enemies that are in combat. Filters out idle mobs casting nearby."] = "N'affiche que les lancements des ennemis en combat. Filtre les monstres inactifs qui lancent des sorts à proximité."
L["Only show other players' casts of these buffs."] = "N'affiche que les lancements de ces améliorations par d'autres joueurs."
L["Only show this effect for other players' casts of the buff."] = "N'affiche cet effet que pour les lancements de l'amélioration par d'autres joueurs."
--[[Translation missing --]]
--[[ L["Only show this effect on your own frame. Use it for self-buffs such as Inner Fire."] = "Only show this effect on your own frame. Use it for self-buffs such as Inner Fire."--]] 
--[[Translation missing --]]
--[[ L["Only show this while the mouse is over the frame, fading in and out."] = "Only show this while the mouse is over the frame, fading in and out."--]] 
L["Only Show When Tanking"] = "Afficher uniquement lors du tanking"
L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = "Seule la disposition active peut être modifiée pendant l'exécution des dispositions automatiques."
L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = "Seule la disposition active peut être modifiée pendant l'exécution des dispositions automatiques."
L["Only the aura on the caster can be blacklisted. The aura on the target cannot be blacklisted due to Blizzard limitations."] = "Seule l'aura sur le lanceur peut être mise sur liste noire. L'aura sur la cible ne peut pas l'être en raison de limitations de Blizzard."
--[[Translation missing --]]
--[[ L["Only the current click-casting profile, %s, is reset. Your other click-casting profiles are untouched."] = "Only the current click-casting profile, %s, is reset. Your other click-casting profiles are untouched."--]] 
--[[Translation missing --]]
--[[ L["Only the current profile, %s, is reset. Your other profiles are untouched."] = "Only the current profile, %s, is reset. Your other profiles are untouched."--]] 
--[[Translation missing --]]
--[[ L["Only used when the frames wrap into more than one row"] = "Only used when the frames wrap into more than one row"--]] 
--[[Translation missing --]]
--[[ L["Only watch these players"] = "Only watch these players"--]] 
L["OOC"] = "HDC"
L["OOR"] = "HDP"
L["Opacity"] = "Opacité"
L["Opacity of every unit frame. Multiplies with the out-of-range and health fades."] = "Opacité de chaque cadre d'unité. Se multiplie avec les fondus de hors de portée et de vie."
--[[Translation missing --]]
--[[ L["Open"] = "Open"--]] 
L["Open Aura Blacklist"] = "Ouvrir la liste noire d'auras"
L["Open Aura Designer"] = "Concepteur d'aura ouvert"
L["Open Cast History"] = "Historique de diffusion ouverte"
L["Open Edit Mode"] = "Ouvrir le mode édition"
L["Open edit mode to preview the Blizzard dispel overlay."] = "Ouvrez le mode édition pour prévisualiser la superposition de dissipation de Blizzard."
--[[Translation missing --]]
--[[ L["Open it in the Filter Designer."] = "Open it in the Filter Designer."--]] 
L["Open Menu"] = "Ouvrir le menu"
L["Open Personal Targeted Spells"] = "Ouvrir les sorts ciblés personnels"
L["Open Settings"] = "Ouvrir paramètres"
L["open settings"] = "ouvrir les paramètres"
L["Open Settings Tab"] = "Ouvrir l'onglet Paramètres"
L["open the debug console page"] = "ouvrir la page de la console de débogage"
L["Open the Profiles tab to manage profiles"] = "Ouvrez l'onglet Profils pour gérer les profils"
L["Open this setting's own page and highlight it."] = "Ouvrez la page propre à ce paramètre et surlignez-le."
L["Open Unit Menu"] = "Ouvrir le menu de l'unité"
L["Open World"] = "Monde ouvert"
L["Opens it in the Filter Designer, where you can change which auras it holds."] = "L'ouvre dans le Concepteur de filtres, où vous pouvez modifier les auras qu'il contient."
L["Opens tab: %s"] = "Ouvre l'onglet : %s"
L["Option (Alt)"] = "Option (Alt)"
L["Option A"] = "Option A"
L["Option B"] = "Option B"
L["Options"] = "Options"
L["Options:    [S] = Link Setting    [->] = Branch    [x] = Delete"] = "Options : [S] = Paramètres de lien [->] = Branche [x] = Supprimer"
L["or "] = "ou "
L["OR"] = "OU"
L["Or enter Icon ID:"] = "Ou entrez l'ID de l'icône :"
L["Orange"] = "Orange"
L["Order & Limits"] = "Ordre et limites"
L["Order Applied"] = "Ordre appliqué"
L["Orientation"] = "Orientation"
L["Other"] = "Autre"
L["Other (%d)"] = "Autre (%d)"
--[[Translation missing --]]
--[[ L["Other characters using this profile switch to Default at their next login."] = "Other characters using this profile switch to Default at their next login."--]] 
L["Other debuffs Blizzard flags for raid frames."] = "Autres affaiblissements que Blizzard marque pour les cadres de raid."
L["Other Frames"] = "Autres cadres"
L["Others' Heals"] = "Soins des autres"
L["Others' Heals Color"] = "Couleur des soins des autres"
L["Others Only"] = "Autres uniquement"
L["Out of Combat"] = "Hors combat"
L["Out of combat"] = "Hors combat"
L["Out of Combat Frame Fade"] = "Fondu du cadre hors combat"
L["Out of Combat Only"] = "Hors combat uniquement"
L["Out of combat, a frame under the mouse uses the in-combat opacity so you can still read and interact with it."] = "Hors combat, un cadre sous la souris utilise l'opacité de combat pour que vous puissiez toujours le lire et interagir avec."
L["Out of Range"] = "Hors de portée"
--[[Translation missing --]]
--[[ L["Out of range and out of combat fading."] = "Out of range and out of combat fading."--]] 
L["Out of Range Text"] = "Texte hors de portée"
--[[Translation missing --]]
--[[ L["Outer"] = "Outer"--]] 
--[[Translation missing --]]
--[[ L["Outer: the portrait's side, on the edge away from the frame."] = "Outer: the portrait's side, on the edge away from the frame."--]] 
L["Outline"] = "Contour"
L["Outlines the whole frame"] = "Contourne tout le cadre"
--[[Translation missing --]]
--[[ L["Overflow (%)"] = "Overflow (%)"--]] 
--[[Translation missing --]]
--[[ L["overlap"] = "overlap"--]] 
L["Overlapping rule"] = "Règle en chevauchement"
L["Overlaps with \"%s\""] = "Chevauche avec « %s »"
L["Overlaps with \"%s\" (%d-%d)"] = "Chevauche avec « %s » (%d-%d)"
L["Overlaps with rule(s) %s. For names they share, the rule higher in the list wins."] = "Chevauche la ou les règles %s. Pour les noms qu'elles partagent, la règle la plus haute dans la liste l'emporte."
L["Overlay (on health bar)"] = "Superposition (sur la barre de vie)"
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
L["Overlay Source"] = "Source de la superposition"
L["Overridden"] = "Remplacé"
L["Overridden by Auto Layout"] = "Remplacé par la mise en page automatique"
L["Overridden in this layout"] = "Remplacé dans cette mise en page"
L["Override active"] = "Remplacement actif"
L["Override Border"] = "Remplacer la bordure"
L["Override Details"] = "Remplacer les détails"
L["Override the addon's display language. Auto follows your WoW client language. Translations are community-contributed and may be incomplete."] = "Remplace la langue d'affichage de l'addon. Auto suit la langue de votre client WoW. Les traductions sont fournies par la communauté et peuvent être incomplètes."
L["Overriding inherited value"] = "Remplacement de la valeur héritée"
L["Owner's Class Color"] = "Couleur de la classe du joueur"
--[[Translation missing --]]
--[[ L["Padding"] = "Padding"--]] 
--[[Translation missing --]]
--[[ L["Page Tips"] = "Page Tips"--]] 
L["Pain"] = "Souffrance"
L["Paladin"] = "Paladin"
--[[Translation missing --]]
--[[ L["Paladin Blessing"] = "Paladin Blessing"--]] 
L["Pandemic"] = "Pandémie"
L["Pandemic Color"] = "Couleur de pandémie"
L["Parentheses  (name)"] = "Parenthèses  (nom)"
--[[Translation missing --]]
--[[ L["Parse a string first."] = "Parse a string first."--]] 
L["Parse String"] = "Analyser la chaîne"
--[[Translation missing --]]
--[[ L["Part"] = "Part"--]] 
L["Party"] = "Groupe"
L["PARTY"] = "GROUPE"
L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = [=[Les paramètres du groupe et du raid %s sont synchronisés.
Cliquez pour arrêter la synchronisation.]=]
L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = [=[Les paramètres du groupe et du raid %s sont synchronisés.
Cliquez pour arrêter la synchronisation.]=]
--[[Translation missing --]]
--[[ L["Party and raid frames: layout, bars, auras and indicators."] = "Party and raid frames: layout, bars, auras and indicators."--]] 
L["Party Frames"] = "Cadres de groupe"
L["Party frames are currently disabled. Changes here will apply after re-enabling Party in the General tab and reloading."] = "Les cadres de groupe sont actuellement désactivés. Les modifications ici s'appliqueront après réactivation du groupe dans l'onglet Général et rechargement."
L["Party frames are disabled. Enable them in General settings to use party test mode."] = "Les cadres de groupe sont désactivés. Activez-les dans les paramètres généraux pour utiliser le mode test de groupe."
L[ [=[Party Frames
Drag to move]=] ] = [=[Cadres de groupe
Glisser pour déplacer]=]
L["Party Pinned %d"] = "Groupe épinglé %d"
L["Party Position"] = "Position du groupe"
L["Party Slot %d"] = "Emplacement de groupe %d"
L["Party to Raid"] = "Groupe au raid"
L["Party: %s"] = "Groupe : %s"
L["Party-only feature"] = "Fonctionnalité réservée au groupe"
L["Paste a filter string to import:"] = "Collez une chaîne de filtre à importer :"
L["Paste a profile string to import:"] = "Collez une chaîne de profil à importer :"
--[[Translation missing --]]
--[[ L["Paste a string first."] = "Paste a string first."--]] 
--[[Translation missing --]]
--[[ L["Paste any DandersFrames string: a profile, a click-cast profile or a filter."] = "Paste any DandersFrames string: a profile, a click-cast profile or a filter."--]] 
L["Paste string above, then Parse"] = "Collez la chaîne ci-dessus, puis analysez"
L["Paste the wizard export string below:"] = "Collez la chaîne d'exportation de l'assistant ci-dessous :"
L["Paths are relative to your WoW folder and must start with Interface\\. Pasting a full path works — anything before 'Interface' is stripped. Leave empty for DF Icons."] = "Les chemins sont relatifs à votre dossier WoW et doivent commencer par Interface\\. Coller un chemin complet fonctionne — tout ce qui précède « Interface » est retiré. Laissez vide pour les icônes DF."
L["Pattern:"] = "Modèle :"
L["Pending Text"] = "Texte en attente"
L["Per-aura overrides"] = "Remplacements par aura"
L["Percent"] = "Pour cent"
L["Percentage"] = "Pourcentage"
L["Performance"] = "Performance"
L["Permanent Mover"] = "Ancre de déplacement permanente"
L["Per-setting reset is not available for Aura Designer"] = "La réinitialisation par paramètre n'est pas disponible pour Aura Designer"
L["Persist (sec)"] = "Persister (sec)"
L["Persist (seconds)"] = "Persistance (secondes)"
L["Personal Targeted"] = "Ciblé personnel"
L["Personal Targeted Spells"] = "Sorts ciblés personnels"
L["Personal Targeted Spells: cast pickup, target changes, and why a cast was skipped"] = "Sorts ciblés personnels : détection de lancement, changements de cible, et raison d'un lancement ignoré"
--[[Translation missing --]]
--[[ L["PET"] = "PET"--]] 
--[[Translation missing --]]
--[[ L["Pet"] = "Pet"--]] 
L["Pet Buffs"] = "Améliorations de familier"
L["Pet frame lifecycle and visibility"] = "Cycle de vie et visibilité des cadres de familier"
L["Pet Frame Settings"] = "Paramètres du cadre pour familiers"
L["Pet Frames"] = "Cadres pour familiers"
L["Pet frames are grouped together in a separate container."] = "Les cadres pour familiers sont regroupés dans un groupe séparé."
L["Pet frames are positioned relative to their owner's frame."] = "Les cadres des familiers sont positionnés par rapport au cadre de leur joueur."
L["Pet Spacing"] = "Espacement des familiers"
L["Phased"] = "Par étapes"
L["Phased Icon"] = "Icône de phase"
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
L["Pick a Text Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "Choisissez un préréglage du Concepteur de texte ci-dessous pour cette mise en page. « Hériter (Global) » suit votre préréglage global."
L["Pick a Text Designer template below for this layout. 'Inherit (Global)' follows your global one."] = "Choisissez un modèle du Concepteur de texte ci-dessous pour cette mise en page. « Hériter (Global) » suit votre modèle global."
L["Pick an Aura Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "Choisissez un préréglage du Concepteur d'auras ci-dessous pour cette mise en page. « Hériter (Global) » suit votre préréglage global."
L["Pick an Aura Designer template below for this layout. 'Inherit (Global)' follows your global one."] = "Choisissez un modèle du Concepteur d'auras ci-dessous pour cette mise en page. « Hériter (Global) » suit votre modèle global."
--[[Translation missing --]]
--[[ L["Pick two frames to link, like Focus and Target. A frame can be linked to one other frame at a time."] = "Pick two frames to link, like Focus and Target. A frame can be linked to one other frame at a time."--]] 
--[[Translation missing --]]
--[[ L["Pick two frames, then Link."] = "Pick two frames, then Link."--]] 
L["Picked setting: %s%s%s from tab %s%s%s"] = "Paramètre sélectionné : %s%s%s dans l'onglet %s%s%s"
--[[Translation missing --]]
--[[ L["Pill"] = "Pill"--]] 
--[[Translation missing --]]
--[[ L["Pin"] = "Pin"--]] 
--[[Translation missing --]]
--[[ L["Pin settings in popout"] = "Pin settings in popout"--]] 
L["Ping Icon"] = "Icône de ping"
--[[Translation missing --]]
--[[ L[ [=[Ping icons in raids need the hidden Blizzard raid frames running in the background. Reload to apply this.

Reload now?]=] ] = [=[Ping icons in raids need the hidden Blizzard raid frames running in the background. Reload to apply this.

Reload now?]=]--]] 
L[ [=[Ping icons in raids need the hidden Blizzard raid frames running in the background. Reload to apply this.

Reload now?]=] ] = [=[Les icônes de ping dans les raids nécessitent que les cadres de raid Blizzard masqués fonctionnent en arrière-plan. Rechargez l’interface pour appliquer ce changement.

Recharger maintenant ?]=]
L["Pinned"] = "Épinglé"
L["pinned"] = "épinglé"
L["Pinned %d"] = "Épinglé %d"
L["Pinned Frames"] = "Cadres épinglés"
L["Pinned frames are a party/raid feature. Leave on to keep them hidden in arena and battlegrounds, where the constant unit churn can hurt performance. Applies to both party and raid pinned sets."] = "Les cadres épinglés sont une fonctionnalité de groupe/raid. Laissez activé pour les garder masqués en arène et en champ de bataille, où le renouvellement constant des unités peut nuire aux performances. S'applique aux ensembles épinglés de groupe et de raid."
L["Pinned frames are based on your Party or Raid frames — choose which below. Change any setting to override it for these frames; use the reset button beside an overridden setting to revert it to the inherited value."] = "Les cadres épinglés se basent sur vos cadres de groupe ou de raid — choisissez lequel ci-dessous. Modifiez n'importe quel paramètre pour le remplacer pour ces cadres ; utilisez le bouton de réinitialisation à côté d'un paramètre remplacé pour revenir à la valeur héritée."
L["Pinned frames init, layout changes, boss handler, test mode"] = "Initialisation des cadres épinglés, changements de mise en page, gestionnaire de boss, mode test"
L["Pinned Units"] = "Unités épinglées"
L["Pip Color"] = "Couleur des points de ressources"
--[[Translation missing --]]
--[[ L["Pip Gap"] = "Pip Gap"--]] 
L["Pip Height"] = "Hauteur des points de ressources"
--[[Translation missing --]]
--[[ L["Pips"] = "Pips"--]] 
--[[Translation missing --]]
--[[ L["Pixel-Perfect"] = "Pixel-Perfect"--]] 
L["Pixel-Perfect Scaling"] = "Mise à l'échelle parfaite au pixel près"
L["Place %s at %s"] = "Placer %s à %s"
L["Placed"] = "Mis"
L["PLACED ON FRAME"] = "PLACÉ SUR CADRE"
L["Placed on the Frame"] = "Placé sur le cadre"
--[[Translation missing --]]
--[[ L["Placement"] = "Placement"--]] 
L["PLACEMENT"] = "PLACEMENT"
L["Play Once"] = "Jouer une fois"
L["Play when the buff is applied"] = "Jouer lorsque l'amélioration est appliquée"
--[[Translation missing --]]
--[[ L["Player"] = "Player"--]] 
--[[Translation missing --]]
--[[ L["PLAYER"] = "PLAYER"--]] 
--[[Translation missing --]]
--[[ L["Player (in raid)"] = "Player (in raid)"--]] 
--[[Translation missing --]]
--[[ L["Player and Target show different icons (resting, combat, leader)."] = "Player and Target show different icons (resting, combat, leader)."--]] 
L["Player Dispellable"] = "Dissipable par un joueur"
L["Player Frames"] = "Cadres de joueur"
L["Player Range"] = "Portée des joueurs"
--[[Translation missing --]]
--[[ L["Player, target, target of target, focus, pet and boss frames."] = "Player, target, target of target, focus, pet and boss frames."--]] 
--[[Translation missing --]]
--[[ L["Players"] = "Players"--]] 
L["Players Grow From"] = "Les joueurs grandissent à partir de"
L["Players Per Column"] = "Joueurs par colonne"
L["Players Per Row"] = "Joueurs par rangée"
L["Players stack horizontally, groups grow top-to-bottom."] = "Les joueurs s'empilent horizontalement, les groupes croissent de haut en bas."
L["Players stack vertically, groups grow left-to-right."] = "Les joueurs s'empilent verticalement, les groupes croissent de gauche à droite."
L["Players you add yourself (drag, the role buttons, or Add Offline Player) always stay pinned. This only affects members added automatically by role: leave it on to keep them after they go offline or leave the group, or off to drop them from the set."] = "Les joueurs que vous ajoutez vous-même (glisser, les boutons de rôle, ou Ajouter un joueur hors ligne) restent toujours épinglés. Ceci n'affecte que les membres ajoutés automatiquement par rôle : laissez activé pour les conserver après qu'ils passent hors ligne ou quittent le groupe, ou désactivez pour les retirer de l'ensemble."
L["Plays a sound. Nothing changes on the frame."] = "Joue un son. Rien ne change sur le cadre."
--[[Translation missing --]]
--[[ L["Plays your chosen sound when a group member's cooldown makes them worth infusing."] = "Plays your chosen sound when a group member's cooldown makes them worth infusing."--]] 
L["Please enter a macro name"] = "Veuillez entrer un nom de macro"
L["Please enter a profile name."] = "Veuillez saisir un nom de profil."
L["Please enter a spell name"] = "Veuillez entrer un nom de sort"
L["Please enter macro text"] = "Veuillez entrer le texte de la macro"
L["Please select an action!"] = "Veuillez sélectionner une action !"
L["Please set a binding key first."] = "Veuillez d'abord définir une touche de raccourci."
L["Poison"] = "Poison"
--[[Translation missing --]]
--[[ L["Poison debuffs, whoever can dispel them."] = "Poison debuffs, whoever can dispel them."--]] 
L["Popup and dialog config errors"] = "Erreurs de configuration des fenêtres surgissantes et dialogues"
--[[Translation missing --]]
--[[ L["Portrait"] = "Portrait"--]] 
--[[Translation missing --]]
--[[ L["Portrait Alpha"] = "Portrait Alpha"--]] 
--[[Translation missing --]]
--[[ L["Portrait: on the portrait's top and bottom edges, clear of auras and cast bars. Uses the frame when the portrait is off or sits inside the frame."] = "Portrait: on the portrait's top and bottom edges, clear of auras and cast bars. Uses the frame when the portrait is off or sits inside the frame."--]] 
L["Position"] = "Position"
L["Position & anchors"] = "Positionnement et ancrages"
--[[Translation missing --]]
--[[ L["Position & Direction"] = "Position & Direction"--]] 
L["Position managed by: %s"] = "Poste géré par : %s"
--[[Translation missing --]]
--[[ L["position mirrored"] = "position mirrored"--]] 
--[[Translation missing --]]
--[[ L["position mirrored, size and style shared"] = "position mirrored, size and style shared"--]] 
L["Position Overridden"] = "Position remplacée"
L["Position reset."] = "Réinitialisation de la position."
--[[Translation missing --]]
--[[ L["position shared"] = "position shared"--]] 
--[[Translation missing --]]
--[[ L["position, size and style shared"] = "position, size and style shared"--]] 
--[[Translation missing --]]
--[[ L["Positions mirror. %s keeps its own size and style."] = "Positions mirror. %s keeps its own size and style."--]] 
--[[Translation missing --]]
--[[ L["Potions"] = "Potions"--]] 
L["Power"] = "Ressource"
L["Power %"] = "% de ressource"
L["Power Bar Alpha"] = "Opacité de la barre de ressource"
L["Power Bar Color"] = "Couleur de la barre de ressource"
L["Power Bar Height"] = "Hauteur de la barre de ressource"
L["Power Deficit"] = "Déficit de ressource"
L["Power Externals"] = "Externes de ressource"
--[[Translation missing --]]
--[[ L["Power Infusion"] = "Power Infusion"--]] 
--[[Translation missing --]]
--[[ L["Power Infusion Helper"] = "Power Infusion Helper"--]] 
--[[Translation missing --]]
--[[ L["Power Infusion, their cooldown, or one per cooldown they have up."] = "Power Infusion, their cooldown, or one per cooldown they have up."--]] 
L["Power Type"] = "Type de ressource"
L["Power Type gives each resource its own game colour — blue mana, yellow energy, red rage. Class colours every bar by the unit's class instead, and Custom uses one fixed colour for everyone."] = "Type de ressource donne à chaque ressource sa propre couleur de jeu — mana bleu, énergie jaune, rage rouge. Classe colore plutôt chaque barre selon la classe de l'unité, et Personnalisé utilise une couleur fixe unique pour tout le monde."
L["Power Type String"] = "Chaîne du type de ressource"
L["Power Word: Fortitude (Priest)"] = "Mot de pouvoir : Courage (Prêtre)"
L["Pre-configure players before they join the group"] = "Préconfigurer les joueurs avant qu'ils rejoignent le groupe"
L["Prefix"] = "Préfixe"
L["Preset:"] = "Préréglage :"
--[[Translation missing --]]
--[[ L["Preset: %s"] = "Preset: %s"--]] 
--[[Translation missing --]]
--[[ L["Presets"] = "Presets"--]] 
L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = [=[Appuyez sur n'importe quelle touche, bouton de souris ou molette
(avec modificateurs si désiré)]=]
L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = [=[Appuyez sur n'importe quelle touche, bouton de souris ou molette
(avec modificateurs si désiré)]=]
L["Press Ctrl+A to select all, then Ctrl+C to copy"] = "Appuyez sur Ctrl+A pour tout sélectionner, puis sur Ctrl+C pour copier"
L["Press Ctrl+C to copy, then Escape to close"] = "Appuyez sur Ctrl+C pour copier, puis sur Échap pour fermer"
L["Press Ctrl+C to copy:"] = "Appuyez sur Ctrl+C pour copier :"
L["Press key/click/scroll..."] = "Appuyez sur la touche/cliquez/faites défiler..."
L["Preview"] = "Aperçu"
--[[Translation missing --]]
--[[ L["Preview Frames"] = "Preview Frames"--]] 
L["Preview placeholder (visual mockup)"] = "Espace réservé à l'aperçu (maquette visuelle)"
L["Preview Scale"] = "Échelle d'aperçu"
L["Preview Sound"] = "Aperçu du son"
L["Preview:"] = "Aperçu :"
L["Priest"] = "Prêtre"
L["Priority"] = "Priorité"
L["Priority Debuffs"] = "Affaiblissements prioritaires"
L["Priority:"] = "Priorité:"
L["Private Aura Dispel Overlay"] = "Superposition de dissipation des auras privées"
L["Private Aura Dispels"] = "Dissipations d'auras privées"
L["Private Aura Overlay Setup"] = "Configuration de la superposition d'aura privée"
L["Proc"] = "Proc"
L["Proc Start Flash"] = "Éclair de déclenchement de proc"
--[[Translation missing --]]
--[[ L["Profile"] = "Profile"--]] 
L["Profile \"%s\" has no overrides."] = "Le profil « %s » n'a aucun remplacement."
L["Profile '%s' already exists."] = "Le profil '%s' existe déjà."
L["Profile '%s' does not exist."] = "Le profil « %s » n'existe pas."
L["Profile Actions"] = "Actions de profil"
L["Profile imported successfully!"] = "Profil importé avec succès !"
L["Profile imported: %s"] = "Profil importé : %s"
L["Profile load, save, switch, full refresh"] = "Chargement, enregistrement, changement de profil, actualisation complète"
L["Profile matched to loadout"] = "Profil adapté à l'ensemble"
L["Profile Name"] = "Nom du profil"
L["Profile not found"] = "Profil introuvable"
--[[Translation missing --]]
--[[ L["Profile reset to defaults: %s"] = "Profile reset to defaults: %s"--]] 
L["Profile Settings"] = "Paramètres du profil"
L["Profile switch to '%s' queued (in combat)"] = "Changement de profil vers « %s » mis en file d'attente (en combat)"
L["Profile:"] = "Profil :"
L["Profile: %s"] = "Profil : %s"
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[Profil : %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=]
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[Profil : %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=]
L["Profiles"] = "Profils"
--[[Translation missing --]]
--[[ L["Profiles From Another Game Version"] = "Profiles From Another Game Version"--]] 
L["Profiles include both Party and Raid settings. Exporting and importing always works on the profile as a whole, no matter which mode tab is selected above. Use the 'Export for' and 'Import for' checkboxes in each column to choose which mode's settings are included."] = "Les profils incluent les paramètres de groupe et de raid. L'exportation et l'importation portent toujours sur le profil dans son ensemble, quel que soit l'onglet de mode sélectionné ci-dessus. Utilisez les cases « Exporter pour » et « Importer pour » de chaque colonne pour choisir quels paramètres de mode sont inclus."
--[[Translation missing --]]
--[[ L["Profiles include both Party and Raid settings. Use the 'Export for' and 'Import for' checkboxes to choose which mode's settings are included."] = "Profiles include both Party and Raid settings. Use the 'Export for' and 'Import for' checkboxes to choose which mode's settings are included."--]] 
L["Pull Timer"] = "Compte à rebours du pull"
L["Pull Timer Duration"] = "Durée du minuteur de préparation"
L["Pulls the border inward (positive) or pushes it outward (negative) from the edge. Thickness is how heavy the line is, Inset is how far in it sits, Offset slides the whole border sideways."] = "Tire la bordure vers l'intérieur (positif) ou la pousse vers l'extérieur (négatif) depuis le bord. L'épaisseur détermine l'épaisseur de la ligne, le retrait détermine sa distance vers l'intérieur, le décalage fait glisser toute la bordure latéralement."
L["Pulsate"] = "Palpiter"
L["Pulsate Backing Frame"] = "Faire pulser le cadre de fond"
L["Pulsate Border"] = "Pulsation de la bordure"
L["Pulse"] = "Impulsion"
L["Pulse Animation"] = "Animation par impulsions"
L["Pulse Overlay"] = "Superposition de pulsation"
L["Pulses the highlight in and out instead of holding it steady."] = "Fait pulser le surlignage au lieu de le maintenir fixe."
--[[Translation missing --]]
--[[ L["Purgeable"] = "Purgeable"--]] 
L["Purple"] = "Violet"
L["Puts an icon on the party member an enemy is about to hit, so you can react to incoming danger. It works by matching the enemy's target to your group by class, role, race, and sex."] = "Place une icône sur le membre du groupe qu'un ennemi est sur le point de frapper, pour que vous puissiez réagir au danger imminent. Cela fonctionne en associant la cible de l'ennemi à votre groupe par classe, rôle, race et sexe."
--[[Translation missing --]]
--[[ L["PvP Icon"] = "PvP Icon"--]] 
--[[Translation missing --]]
--[[ L["Quarter"] = "Quarter"--]] 
L["Question"] = "Question"
L["Question:"] = "Question:"
L["Quick Bind"] = "Liaison rapide"
L["Quick Bind Mode"] = "Mode de liaison rapide"
L["Quick Macro"] = "Macro rapide"
L["Quick Macro Builder"] = "Générateur de macros rapide"
L["QUICK PRESETS"] = "PRÉRÉGLAGES RAPIDES"
L["Quick Switch CC Profile"] = "Changement rapide de profil de click-cast"
L["Quick Switch Profile"] = "Changement rapide de profil"
L["Race"] = "Race"
L["Race / Level / Faction"] = "Race / Niveau / Faction"
L["Racial"] = "Racial"
L["Racials"] = "Racials"
L["Rage"] = "Rage"
L["Raid"] = "Raid"
L["RAID"] = "RAID"
L["Raid Auto Layouts"] = "Dispositions automatiques de raid"
L["Raid Buffs"] = "Buffs de raid"
L["Raid container position writes (jumping/stuck-position bug)"] = "Écritures de position du conteneur de raid (bug de saut/blocage de position)"
L["Raid Cooldowns"] = "Temps de recharge de raid"
L["Raid Debuffs"] = "Affaiblissements de raid"
L["Raid Frames"] = "Cadres de raid"
L["Raid frames are currently disabled. Changes here will apply after re-enabling Raid in the General tab and reloading."] = "Les cadres de raid sont actuellement désactivés. Les modifications ici s'appliqueront après réactivation du raid dans l'onglet Général et rechargement."
L["Raid frames are disabled. Enable them in General settings to use raid test mode."] = "Les cadres de raid sont désactivés. Activez-les dans les paramètres généraux pour utiliser le mode test de raid."
L["Raid frames centered."] = "Cadres de raid centrés."
L["Raid Group %d"] = "Groupe de raid %d"
L["Raid Group %d (header)"] = "Groupe de raid %d (en-tête)"
L["Raid Group Labels"] = "Étiquettes de groupe de raid"
L["Raid In Combat"] = "Raid au combat"
L["Raid Layout Mode"] = "Mode de mise en page de raid"
L["Raid Pinned %d"] = "Raid épinglé %d"
L["Raid Position"] = "Position de raid"
L["Raid position reset."] = "Réinitialisation de la position du raid."
L["Raid Role (MT/MA)"] = "Rôle de raid (MT/MA)"
L["Raid Role Icon (MT/MA)"] = "Icône de rôle de raid (MT/MA)"
L["Raid Slot %d"] = "Emplacement de raid %d"
L["Raid Target Icon"] = "Icône de cible de raid"
L["Raid to Party"] = "Raid vers groupe"
L["Raid/Party"] = "Raid/Groupe"
L["Raid: %s"] = "Raid : %s"
L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = [=[Raid: La disposition de groupe trie à l'intérieur de chaque groupe.
La disposition en grille trie tous les joueurs ensemble.]=]
L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = [=[Raid: La disposition de groupe trie à l'intérieur de chaque groupe.
La disposition en grille trie tous les joueurs ensemble.]=]
L["Raids"] = "Raids"
L["Raids, battlegrounds (1-40)"] = "Raids, champs de bataille (1-40)"
L["Raise strata or frame level if the overlay is hidden by frame text on short/wide frames."] = "Augmentez le strate ou le niveau de cadre si la superposition est masquée par le texte du cadre sur des cadres courts/larges."
L["Raise to HIGH if boss debuff icons render behind the frame on small icon sizes."] = "Passez à HAUT si les icônes d'affaiblissement de boss s'affichent derrière le cadre sur de petites tailles d'icône."
--[[Translation missing --]]
--[[ L["Range"] = "Range"--]] 
L["Range Check Interval"] = "Intervalle de vérification de la portée"
L["Range Check Spell"] = "Sort de vérification de portée"
L["Range fading checks and cache decisions"] = "Vérifications de l'estompage à distance et décisions de cache"
L["Ranged DPS"] = "DPS à distance"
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
L["Ready Check"] = "Préparation"
L["Ready Check Icon"] = "Icône de préparation"
--[[Translation missing --]]
--[[ L["Ready to add"] = "Ready to add"--]] 
L["Ready to copy"] = "Prêt à copier"
L["Rebuild the element list from your current built-in name, health, and status text. This replaces all existing Text Designer elements for this mode."] = "Reconstruit la liste des éléments à partir de votre texte intégré actuel de nom, vie et statut. Ceci remplace tous les éléments existants du Concepteur de texte pour ce mode."
L["Received Nicknames"] = "Surnoms reçus"
L["Received nicknames"] = "Surnoms reçus"
L["Received only"] = "Reçus uniquement"
L["Recent"] = "Récent"
L["Recolours the frame background"] = "Recolore l'arrière-plan du cadre"
L["Recolours the frame itself"] = "Recolore le cadre lui-même"
L["Recolours the health bar"] = "Recolore la barre de vie"
L["Recolours the health numbers"] = "Recolore les nombres de vie"
L["Recolours the player's name"] = "Recolore le nom du joueur"
L["Recommendation:"] = "Recommandation :"
L["Recommended"] = "Recommandé"
L["Recommended: enable 'All Debuffs' to see all relevant debuffs, especially for healers."] = "Recommandé : activez « Tous les affaiblissements » pour voir tous les affaiblissements pertinents, en particulier pour les soigneurs."
L["Recovered %d raid settings from interrupted auto layout editing session."] = "%d paramètres de raid récupérés suite à une session d'édition automatique de mise en page interrompue."
L["Red"] = "Rouge"
L["Red X"] = "X rouge"
--[[Translation missing --]]
--[[ L["Redid: %s"] = "Redid: %s"--]] 
--[[Translation missing --]]
--[[ L["Redo"] = "Redo"--]] 
L["Reduced Max Health"] = "PV max réduits"
L["Refresh"] = "Rafraîchir"
L["Reload"] = "Recharger"
L["Reload & Disable Blizzard Party"] = "Recharger et désactiver le groupe Blizzard"
L["Reload & Disable Blizzard Raid"] = "Recharger et désactiver le raid Blizzard"
L["Reload & Enable Blizzard Party"] = "Recharger et activer le groupe Blizzard"
L["Reload & Enable Blizzard Raid"] = "Recharger et activer le raid Blizzard"
L["Reload Later"] = "Recharger plus tard"
L["Reload Now"] = "Recharger maintenant"
L["Reload Required"] = "Rechargement requis"
L["Reload separators and init confirmation"] = "Rechargement des séparateurs et confirmation d'initialisation"
--[[Translation missing --]]
--[[ L["Reload to finish turning on Unit Frames."] = "Reload to finish turning on Unit Frames."--]] 
L["Reload UI"] = "Recharger IU"
--[[Translation missing --]]
--[[ L["Remaining"] = "Remaining"--]] 
--[[Translation missing --]]
--[[ L["Remaining / Total"] = "Remaining / Total"--]] 
L["Remove"] = "Retirer"
L["Remove all bindings from the current profile."] = "Supprimez toutes les liaisons du profil actuel."
L["Remove Offline"] = "Supprimer hors ligne"
L["Remove Pinned Set"] = "Retirer l'ensemble épinglé"
--[[Translation missing --]]
--[[ L["Remove this bar."] = "Remove this bar."--]] 
L["Remove this condition group."] = "Retirer ce groupe de conditions."
L["Remove this pinned set? Its members and settings will be lost."] = "Retirer cet ensemble épinglé ? Ses membres et paramètres seront perdus."
--[[Translation missing --]]
--[[ L["Remove this ring."] = "Remove this ring."--]] 
L["Remove this stop"] = "Retirer ce point"
L["Removes all Aura Designer overrides from this auto layout, restoring it to match your global profile."] = "Supprime tous les remplacements d'Aura Designer de cette disposition automatique, en la restaurant pour qu'elle corresponde à votre profil global."
--[[Translation missing --]]
--[[ L["Removes this link. Both frames keep the settings they have now. Nothing is reset."] = "Removes this link. Both frames keep the settings they have now. Nothing is reset."--]] 
L["Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved."] = "Retire les membres épinglés de cet ensemble de vos cadres de groupe/raid principaux pour qu'ils n'apparaissent que dans l'ensemble épinglé. S'applique hors combat. Votre paramètre de tri des cadres est préservé."
--[[Translation missing --]]
--[[ L["Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved. Players who join during combat appear on the main frames when combat ends."] = "Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved. Players who join during combat appear on the main frames when combat ends."--]] 
L["Removes your player frame from the DandersFrames party display."] = "Supprime le cadre de votre joueur de l'affichage du groupe DandersFrames."
L["Rename"] = "Rebaptiser"
--[[Translation missing --]]
--[[ L["Rename Current Profile"] = "Rename Current Profile"--]] 
L["Rename filter:"] = "Renommer le filtre :"
L["Rename preset:"] = "Renommer le préréglage :"
L["Rename Profile"] = "Renommer le profil"
L["Rename template:"] = "Renommer le modèle :"
--[[Translation missing --]]
--[[ L["Renamed profile '%s' to '%s'."] = "Renamed profile '%s' to '%s'."--]] 
L["Renamed profile: %s → %s"] = "Profil renommé : %s → %s"
L["Rendering"] = "Rendu"
L["Renders text with signed-distance-field smoothing for sharper edges at any size. Applies to None and Outline styles only (not Monochrome, Thick, or Shadow)."] = "Affiche le texte avec un lissage par champ de distance signé pour des bords plus nets à toute taille. S'applique uniquement aux styles Aucun et Contour (pas Monochrome, Épais, ou Ombre)."
L["Replace"] = "Remplacer"
L["Replace Blizzard's color picker with the DandersFrames color picker for this addon."] = "Remplacez le sélecteur de couleurs de Blizzard par le sélecteur de couleurs DandersFrames pour cet addon."
L["Replace Buffs"] = "Remplacer les buffs"
L["Replace character names with custom nicknames on party and raid frames."] = "Remplace les noms de personnage par des surnoms personnalisés sur les cadres de groupe et de raid."
L["Request"] = "Demande"
L["Res + Mass"] = "Rés + Masse"
L["Res + Mass + Combat"] = "Rés + Masse + Combat"
L["Reset"] = "Réinitialiser"
L["Reset %d %s settings to defaults."] = "%d paramètres %s réinitialisés aux valeurs par défaut."
L["Reset %s settings on %s mode to defaults. Other settings are not affected."] = "Paramètres %s réinitialisés aux valeurs par défaut en mode %s. Les autres paramètres ne sont pas affectés."
L["Reset %s settings to defaults. This cannot be undone."] = "Paramètres %s réinitialisés aux valeurs par défaut. Cette action est irréversible."
--[[Translation missing --]]
--[[ L[ [=[Reset %s settings to defaults?

%s keeps its text: this frame gets its own template, and its text look is no longer linked.

This cannot be undone.]=] ] = [=[Reset %s settings to defaults?

%s keeps its text: this frame gets its own template, and its text look is no longer linked.

This cannot be undone.]=]--]] 
L[ [=[Reset %s settings to defaults?

%s

This cannot be undone.]=] ] = [=[Réinitialiser les paramètres %s aux valeurs par défaut ? 

%s 

Cette action est irréversible.]=]
--[[Translation missing --]]
--[[ L[ [=[Reset %s settings to defaults?

The linked settings on %s are reset too.

This cannot be undone.]=] ] = [=[Reset %s settings to defaults?

The linked settings on %s are reset too.

This cannot be undone.]=]--]] 
L[ [=[Reset %s settings to defaults?

This cannot be undone.]=] ] = [=[Réinitialiser les paramètres %s aux valeurs par défaut ? 

Cette action est irréversible.]=]
L[ [=[Reset %s settings to defaults?

This only affects %s settings on the current %s mode. This cannot be undone.]=] ] = [=[Réinitialiser les paramètres %s aux valeurs par défaut ? 

Ceci n'affecte que les paramètres %s du mode %s actuel. Cette action est irréversible.]=]
L[ [=[Reset %s settings to defaults?

%s

This cannot be undone.]=] ] = [=[Réinitialiser les paramètres %s aux valeurs par défaut ? 

%s 

Cette action est irréversible.]=]
L[ [=[Reset %s settings to defaults?

This cannot be undone.]=] ] = [=[Réinitialiser les paramètres %s aux valeurs par défaut ? 

Cette action est irréversible.]=]
L[ [=[Reset %s settings to defaults?

This only affects %s settings on the current %s mode. This cannot be undone.]=] ] = [=[Réinitialiser les paramètres %s aux valeurs par défaut ? 

Ceci n'affecte que les paramètres %s du mode %s actuel. Cette action est irréversible.]=]
--[[Translation missing --]]
--[[ L["Reset %s?"] = "Reset %s?"--]] 
L["Reset All Aura Configs"] = "Réinitialiser toutes les configurations Aura"
L[ [=[Reset ALL aura configurations to defaults?

This cannot be undone.]=] ] = [=[Réinitialiser TOUTES les configurations d'auras aux valeurs par défaut ? 

Cette action est irréversible.]=]
L[ [=[Reset ALL aura configurations to defaults?

This cannot be undone.]=] ] = [=[Réinitialiser TOUTES les configurations d'auras aux valeurs par défaut ? 

Cette action est irréversible.]=]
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
L["Reset bindings to defaults (Target + Menu). %d custom binding(s) removed."] = "Raccourcis réinitialisés aux valeurs par défaut (Cible + Menu). %d raccourci(s) personnalisé(s) supprimé(s)."
L["Reset Border to Inherited"] = "Réinitialiser la bordure à la valeur héritée"
L["Reset Colors to Default"] = "Réinitialiser les couleurs par défaut"
--[[Translation missing --]]
--[[ L[ [=[Reset current profile to defaults?
Everything in it goes back to how a new profile starts, including Party, Raid, colours and auto layouts.]=] ] = [=[Reset current profile to defaults?
Everything in it goes back to how a new profile starts, including Party, Raid, colours and auto layouts.]=]--]] 
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[Réinitialiser le profil actuel aux valeurs par défaut ?
Cela réinitialisera les paramètres du groupe ET du raid.]=]
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[Réinitialiser le profil actuel aux valeurs par défaut ?
Cela réinitialisera les paramètres du groupe ET du raid.]=]
L["Reset Page"] = "Réinitialiser la page"
L["reset party + raid profiles to defaults"] = "réinitialiser les profils de groupe + raid aux valeurs par défaut"
L["Reset Position"] = "Réinitialiser la position"
L["Reset Position to Global"] = "Réinitialiser la position à la valeur globale"
L["Reset Profile to Defaults"] = "Réinitialiser le profil aux valeurs par défaut"
L["reset settings window size/position"] = "réinitialiser la taille/position de la fenêtre de paramètres"
L["Reset this setting to its global value."] = "Réinitialise ce paramètre à sa valeur globale."
L["Reset to Default"] = "Réinitialiser par défaut"
L["Reset to Defaults"] = "Réinitialiser aux valeurs par défaut"
L["Reset to Global"] = "Réinitialiser à Global"
L["Reset to Global Order"] = "Réinitialiser à l'ordre global"
L["Reset to inherited value"] = "Réinitialiser à la valeur héritée"
L["Reset: %s"] = "Réinitialiser : %s"
--[[Translation missing --]]
--[[ L["Resolve"] = "Resolve"--]] 
L["Resource Bar"] = "Barre de ressources"
L["Resource Bar Settings"] = "Paramètres de la barre de ressources"
L["Resource Colors"] = "Couleurs des ressources"
L["Rested Indicator"] = "Indicateur de repos"
--[[Translation missing --]]
--[[ L["Resting Icon"] = "Resting Icon"--]] 
L["Restore this filter's spell list to its defaults. Other filters are not affected."] = "Restaure la liste de sorts de ce filtre à ses valeurs par défaut. Les autres filtres ne sont pas affectés."
--[[Translation missing --]]
--[[ L["Result"] = "Result"--]] 
L["Result: %s"] = "Résultat : %s"
L["Resurrection"] = "Résurrection"
L["Resurrection Icon"] = "Icône de résurrection"
L["Resurrection Icon Tooltips"] = "Info-bulles de l'icône de résurrection"
L["Resurrection Incoming"] = "Résurrection en cours"
L["Resurrection Pending"] = "Résurrection en attente"
L["Reverse Fill"] = "Remplissage inversé"
L["Reverse Fill Direction"] = "Sens de remplissage inversé"
L["Reverse Order"] = "Ordre inversé"
L["Reverse Overlay Fill"] = "Remplissage par superposition inversée"
L["Reverse Position"] = "Position inversée"
L["Reverse the sort direction."] = "Inverser le sens du tri."
L["Right"] = "Droite"
L["Right Click"] = "Clic droit"
L["Right Edge"] = "Bord droit"
L["Right Edge is not available in the Blizzard API."] = "Bord droit n'est pas disponible dans l'API Blizzard."
L["Right of Health Bar"] = "À droite de la barre de vie"
L["Right of Owner"] = "À droite du joueur"
L["Right of Party"] = "À droite du groupe"
L["Right of Raid"] = "À droite du raid"
L["Right to Left"] = "De droite à gauche"
L["Right-click"] = "Clic droit"
L["Right-click to delete"] = "Clic droit pour supprimer"
L["Right-click to save"] = "Clic droit pour enregistrer"
L["Right-Click:"] = "Clic droit :"
L["Right-click: Edit/View"] = "Clic droit : Modifier/Afficher"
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
L["Ripple"] = "Onde"
L["Rogue"] = "Voleur"
L["Role"] = "Rôle"
L["Role Colors"] = "Couleurs de rôle"
L["Role Debuffs"] = "Affaiblissements de rôle"
L["Role Icon"] = "Icône de rôle"
L["Role icon show/hide decisions and combat transitions"] = "Décisions d'affichage/masquage de l'icône de rôle et transitions de combat"
L["Role Priority"] = "Priorité de rôle"
--[[Translation missing --]]
--[[ L["Roles"] = "Roles"--]] 
--[[Translation missing --]]
--[[ L["Rounded Box"] = "Rounded Box"--]] 
--[[Translation missing --]]
--[[ L["Rounded Corners"] = "Rounded Corners"--]] 
L["Row Spacing"] = "Espacement des rangées"
L["Rows"] = "Lignes"
L["Rows Grow From"] = "Les lignes s'agrandissent à partir de"
L["Rule #%d (%s) is higher in the list and already matches these names, so this rule never applies. Move it above #%d to use it."] = "La règle n°%d (%s) est plus haute dans la liste et correspond déjà à ces noms, donc cette règle ne s'applique jamais. Déplacez-la au-dessus de la n°%d pour l'utiliser."
L["Rules are checked top to bottom — the first one that matches a name wins. Drag a row by its grip to change priority."] = "Les règles sont vérifiées de haut en bas — la première qui correspond à un nom l'emporte. Faites glisser une ligne par sa poignée pour changer la priorité."
L["Run"] = "Courir"
L["Run %s again to turn this off."] = "Exécutez à nouveau %s pour désactiver ceci."
L["Run Overlay Setup Wizard"] = "Exécuter l'assistant de configuration de superposition"
L["Run Script"] = "Exécuter le script"
L["Run Setup Wizard"] = "Exécuter l'assistant d'installation"
L["Runic Power"] = "Pouvoir runique"
L["Runtime"] = "Durée d'exécution"
L["Runtime: %s"] = "Temps d'exécution : %s"
L["s"] = "s"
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
L["Save"] = "Enregistrer"
L["Save & Close"] = "Enregistrer et fermer"
L["Save Anyway"] = "Enregistrer quand même"
L["Save Changes"] = "Enregistrer les modifications"
L["Saved"] = "Enregistré"
L["Saved Nicknames"] = "Surnoms enregistrés"
L["Saved nicknames"] = "Surnoms enregistrés"
L["Scale"] = "Échelle"
--[[Translation missing --]]
--[[ L["Scale the settings window."] = "Scale the settings window."--]] 
L["Screen (Free)"] = "Écran (libre)"
L["Script executed successfully."] = "Script exécuté avec succès."
L["Script Runner"] = "Exécuteur de script"
L["Scroll Down"] = "Défiler vers le bas"
L["Scroll Up"] = "Défiler vers le haut"
--[[Translation missing --]]
--[[ L["Search every setting..."] = "Search every setting..."--]] 
L["Search fonts..."] = "Rechercher des polices..."
L["Search Results"] = "Résultats de recherche"
L["Search sounds..."] = "Rechercher des sons..."
L["Search spells..."] = "Rechercher des sorts..."
L["Search textures..."] = "Rechercher des textures..."
L["Search unavailable during combat"] = "Recherche indisponible pendant le combat"
L["Search..."] = "Recherche..."
--[[Translation missing --]]
--[[ L["Second frame"] = "Second frame"--]] 
L["Seconds"] = "Secondes"
L["Secure header creation, attributes and re-anchoring"] = "Création d'en-têtes sécurisés, attributs et réancrage"
L["Secure position handler trigger and snippet runs"] = "Déclenchement du gestionnaire de position sécurisé et exécutions de fragments"
L["Secure sort handler, snippets and frame registration"] = "Gestionnaire de tri sécurisé, fragments et enregistrement des cadres"
L["See Also:"] = "Voir aussi :"
L["Segment Reveal"] = "Révélation de segment"
--[[Translation missing --]]
--[[ L["Select"] = "Select"--]] 
L["Select a debuff to hide it from this bar. These are the only debuffs the game lets us hide."] = "Sélectionnez un affaiblissement pour le masquer de cette barre. Ce sont les seuls affaiblissements que le jeu nous permet de masquer."
L["Select a destination"] = "Sélectionnez une destination"
--[[Translation missing --]]
--[[ L["Select a filter"] = "Select a filter"--]] 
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
L["Selected filters are combined — a buff matching any of them is shown."] = "Les filtres sélectionnés se combinent — une amélioration correspondant à l'un d'eux est affichée."
L["Selected: %d"] = "Sélectionné : %d"
L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = "La sélection d'une option désactivera les autre(s) addon(s) et rechargera votre interface."
L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = "La sélection d'une option désactivera les autre(s) addon(s) et rechargera votre interface."
L["Selection"] = "Sélection"
L["Selection Highlight"] = "Surbrillance de la sélection"
L["Selection Settings"] = "Paramètres de sélection"
--[[Translation missing --]]
--[[ L["Selection, hover, aggro and threat highlights."] = "Selection, hover, aggro and threat highlights."--]] 
L["Self"] = "Soi-même"
L["Self Position"] = "Position personnelle"
L["Self-Target Color"] = "Couleur d'auto-ciblage"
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
L["Separate Combat Fade"] = "Fondu de combat séparé"
L["Separate In-Combat Fade"] = "Estompage séparé en combat"
L["Separate Melee & Ranged DPS"] = "DPS séparés (Mêlée / Distance)"
L["Separate Pet Group"] = "Groupe des familiers séparé"
L["Separator"] = "Séparateur"
--[[Translation missing --]]
--[[ L["Set 3D Portrait to 3D Model to change this."] = "Set 3D Portrait to 3D Model to change this."--]] 
L["Set a font and outline style, then click Apply to update ALL text elements."] = "Définissez une police et un style de contour, puis cliquez sur Appliquer pour mettre à jour TOUS les éléments de texte."
--[[Translation missing --]]
--[[ L["Set by the active auto layout"] = "Set by the active auto layout"--]] 
--[[Translation missing --]]
--[[ L["Set by this auto layout"] = "Set by this auto layout"--]] 
L["Set Focus"] = "Définir la focalisation"
--[[Translation missing --]]
--[[ L["Set for this pinned set"] = "Set for this pinned set"--]] 
--[[Translation missing --]]
--[[ L["Set Frame Style to Bars to change this."] = "Set Frame Style to Bars to change this."--]] 
--[[Translation missing --]]
--[[ L["Set Frame Style to Ring to change this."] = "Set Frame Style to Ring to change this."--]] 
L["Set per indicator. Can't blend colors — always steps."] = "Défini par indicateur. Ne peut pas fondre les couleurs — toujours par paliers."
L["Set the per-dispel-type colours on the %s."] = "Définissez les couleurs par type de dissipation sur %s."
--[[Translation missing --]]
--[[ L["Set up its Triggers, then add effects the same way as any other pool."] = "Set up its Triggers, then add effects the same way as any other pool."--]] 
L["Set up separately for each specialization."] = "Configuré séparément pour chaque spécialisation."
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
L["Settings Font"] = "Police des paramètres"
L["Settings Font Outline"] = "Contour de la police des paramètres"
L["Settings on this page apply globally — changes persist across both the Party and Raid sections."] = "Les paramètres de cette page s'appliquent globalement — les modifications persistent dans les sections Groupe et Raid."
L["Settings Panel Appearance"] = "Apparence du panneau de paramètres"
L["Settings search: breadcrumb resolution and navigation failures"] = "Recherche de paramètres : résolution du fil d'Ariane et échecs de navigation"
--[[Translation missing --]]
--[[ L["Settings that start out different on each frame."] = "Settings that start out different on each frame."--]] 
L["Settings to Apply"] = "Paramètres à appliquer"
L["Settings to include"] = "Paramètres à inclure"
L["Settings window internals — slider drag paths, relayout"] = "Internes de la fenêtre de paramètres — trajets de glissement des curseurs, réagencement"
L["Setup"] = "Configuration"
--[[Translation missing --]]
--[[ L["Setup wizard strings are no longer supported."] = "Setup wizard strings are no longer supported."--]] 
L["Setup Wizards"] = "Assistants de configuration"
L["Shadow"] = "Ombre"
L["Shadow Color"] = "Couleur de l'ombre"
L["Shadow Colour"] = "Couleur de l'ombre"
L["Shadow offset and colour are controlled in General > Global Fonts."] = "Le décalage et la couleur de l'ombre sont contrôlés dans Général > Polices globales."
L["Shadow offset and colour are set in %s."] = "Le décalage et la couleur de l'ombre sont définis dans %s."
L["Shadow Offset X"] = "Décalage X de l'ombre"
L["Shadow Offset Y"] = "Décalage Y de l'ombre"
L["Shadow Settings"] = "Paramètres d'ombre"
L["Shadow settings are controlled in General > Global Fonts."] = "Les paramètres d'ombre sont contrôlés dans Général > Polices globales."
L["Shadow Size"] = "Taille de l'ombre"
L["Shadow X Offset"] = "Décalage ombre X"
L["Shadow Y Offset"] = "Décalage ombre Y"
L["Shaman"] = "Chaman"
L["Shape"] = "Forme"
--[[Translation missing --]]
--[[ L["Shapes"] = "Shapes"--]] 
L["Share now"] = "Partager maintenant"
L["Share via"] = "Partager via"
L["Shared"] = "Commun"
L["Shared across all your specializations."] = "Partagé entre toutes vos spécialisations."
L["Shared Border"] = "Bordure partagée"
L["Shared by all duration text."] = "Partagé par tout le texte de durée."
--[[Translation missing --]]
--[[ L["Shared UI kit"] = "Shared UI kit"--]] 
--[[Translation missing --]]
--[[ L["Shared, but flipped left to right, so the frames face each other."] = "Shared, but flipped left to right, so the frames face each other."--]] 
L["Sharing & Sync"] = "Partage et synchronisation"
L["Shields & Heals"] = "Boucliers et soins"
L["Shift+Left Click"] = "Maj+Clic gauche"
L["Shift+Right Click"] = "Maj+Clic droit"
L["Shortens the bar so it sits inside the frame border instead of spanning its full length. Leave off to keep the bar exactly as long as the health bar, with the frame border overlapping its ends."] = "Raccourcit la barre afin qu’elle reste à l’intérieur de la bordure du cadre au lieu de s’étendre sur toute sa longueur. Désactivez cette option pour conserver une barre exactement aussi longue que la barre de vie, la bordure du cadre recouvrant alors ses extrémités."
L["Shortest Remaining"] = "Temps restant le plus court"
L["Show"] = "Afficher"
--[[Translation missing --]]
--[[ L["SHOW"] = "SHOW"--]] 
L["Show a pulsing yellow glow around the frame."] = "Affichez une lueur jaune pulsée autour du cadre."
--[[Translation missing --]]
--[[ L["Show a soft gold glow around the outside of the frame."] = "Show a soft gold glow around the outside of the frame."--]] 
L["Show All Roles Out of Combat"] = "Afficher tous les rôles hors combat"
--[[Translation missing --]]
--[[ L["Show All Textures"] = "Show All Textures"--]] 
L["Show Arrow Prefix"] = "Afficher le préfixe fléché"
L["Show Arrow Suffix"] = "Afficher le suffixe fléché"
L["Show as Text"] = "Afficher sous forme de texte"
L["Show Auras"] = "Afficher les auras"
L["Show Background"] = "Afficher l'arrière-plan"
L["Show Border"] = "Afficher la bordure"
L["Show Buffs"] = "Afficher les améliorations"
--[[Translation missing --]]
--[[ L["Show Caster Name"] = "Show Caster Name"--]] 
L["Show Cooldown Swipe"] = "Afficher le balayage du temps de recharge"
L["Show Corner Marker"] = "Afficher le marqueur de coin"
L["show DandersFrames users in your group"] = "afficher les utilisateurs de DandersFrames dans votre groupe"
L["Show Debuffs"] = "Afficher les affaiblissements"
L["Show Dispel Icon"] = "Afficher l'icône de dissipation"
L["Show Dispel Symbol"] = "Afficher le symbole de dissipation"
L["Show Dispel Text"] = "Afficher le texte de dissipation"
L["Show DPS"] = "Afficher le DPS"
L["Show Duration"] = "Afficher la durée"
L["Show Duration Numbers"] = "Afficher les numéros de durée"
L["Show Duration Text"] = "Afficher le texte de durée"
--[[Translation missing --]]
--[[ L["Show Empower Stages"] = "Show Empower Stages"--]] 
L["Show every buff with no filtering."] = "Affiche toutes les améliorations sans filtrage."
L["Show every debuff with no filtering."] = "Afficher tous les affaiblissements sans filtrage."
--[[Translation missing --]]
--[[ L["Show every debuff. Tick Hide on a category to take it away."] = "Show every debuff. Tick Hide on a category to take it away."--]] 
L["Show Expiring Border"] = "Afficher la bordure expirante"
L["Show Expiring Tint"] = "Afficher la teinte expirée"
L["Show for Roles"] = "Afficher pour les rôles"
L["Show Frame Border"] = "Afficher la bordure du cadre"
L["Show Gradient"] = "Afficher le dégradé"
L["Show Group Label"] = "Afficher l'étiquette du groupe"
L["Show Healer"] = "Afficher le guérisseur"
L["Show Heals From"] = "Afficher les soins de"
L["Show health bars for player and party/raid member pets, anchored to their owner's frame. Pet frames hide when owner dies."] = "Afficher les barres de vie des joueurs et des familiers des membres du groupe/raid, ancrées au cadre du joueur. Les cadres des familiers se cachent lorsque le joueur meurt."
L["Show Health Percentage"] = "Afficher le pourcentage de vie"
--[[Translation missing --]]
--[[ L["Show Hover State"] = "Show Hover State"--]] 
L["Show Icon"] = "Afficher l'icône"
L["Show In Combat"] = "Afficher en combat"
L["Show in content types:"] = "Afficher dans les types de contenu :"
L["Show in Solo Mode"] = "Afficher en mode Solo"
L["Show In-Combat Fade When Hovering"] = "Afficher le fondu de combat au survol"
L["Show Interrupted Visual"] = "Afficher le visuel d'interruption"
--[[Translation missing --]]
--[[ L["Show Kick-Ready Mark"] = "Show Kick-Ready Mark"--]] 
L["Show Label"] = "Afficher l'étiquette"
--[[Translation missing --]]
--[[ L["Show Latency"] = "Show Latency"--]] 
L["Show LFG Eye for Cross-Instance"] = "Afficher LFG Eye pour plusieurs instances"
L["Show Main Assist"] = "Afficher l'assistance principale"
L["Show Main Tank"] = "Afficher le réservoir principal"
L["Show me"] = "Montre-moi"
L["Show Minimap Button"] = "Afficher le bouton de la mini-carte"
L["Show Offscreen Nameplates"] = "Afficher les barres d’info hors écran"
L["Show older releases"] = "Afficher les anciennes versions"
L["Show On Current Health Only"] = "Afficher uniquement sur la vie actuelle"
--[[Translation missing --]]
--[[ L["Show on Hover"] = "Show on Hover"--]] 
L["Show on Hover Only"] = "Afficher au survol uniquement"
L["Show only friendly boss units that can be healed"] = "Afficher uniquement les unités de boss amicales soignables"
L["Show Out of Combat"] = "Afficher hors combat"
L["Show Overheal"] = "Afficher les soins excédentaires"
L["Show Overlay For"] = "Afficher la superposition pour"
L["Show Overshield Glow"] = "Afficher la lueur du bouclier supérieur"
L["Show Party/Raid Side Menu"] = "Afficher le menu latéral Groupe/Raid"
L["Show Pets"] = "Afficher les familiers"
--[[Translation missing --]]
--[[ L["Show Placeholder Frames in Test Mode"] = "Show Placeholder Frames in Test Mode"--]] 
--[[Translation missing --]]
--[[ L["Show Portrait"] = "Show Portrait"--]] 
L["Show Power Bar"] = "Afficher la barre de ressource"
L["Show rested indicators when in a rested area (inn, city)."] = "Afficher les indicateurs de repos lorsque vous vous trouvez dans une zone de repos (auberge, ville)."
L["Show Shadow"] = "Afficher l'ombre"
--[[Translation missing --]]
--[[ L["Show Spark"] = "Show Spark"--]] 
L["Show Spell Name"] = "Afficher le nom du sort"
--[[Translation missing --]]
--[[ L["Show Spell Target"] = "Show Spell Target"--]] 
L["Show Stacks"] = "Afficher les piles"
--[[Translation missing --]]
--[[ L["Show Tail"] = "Show Tail"--]] 
L["Show Tank"] = "Afficher le réservoir"
L["Show Target Name"] = "Afficher le nom de la cible"
L["Show Text"] = "Afficher le texte"
L["Show the animated ZZZ icon on the player frame."] = "Afficher l'icône ZZZ animée sur le cadre du lecteur."
L["Show the DF color picker when any addon opens a color picker."] = "Afficher le sélecteur de couleurs de DF lorsqu'un module complémentaire ouvre un sélecteur de couleurs."
--[[Translation missing --]]
--[[ L["Show the dragon and the border on this classification."] = "Show the dragon and the border on this classification."--]] 
L["Show the login message"] = "Afficher le message de connexion"
--[[Translation missing --]]
--[[ L["Show the triggering cooldown's icon"] = "Show the triggering cooldown's icon"--]] 
L["Show Timer"] = "Afficher la minuterie"
L["Show Untargeted Casts"] = "Afficher les lancements sans cible"
--[[Translation missing --]]
--[[ L["Show When"] = "Show When"--]] 
L["Show When Missing"] = "Afficher en cas d'absence"
--[[Translation missing --]]
--[[ L["Show when Power Infusion is on Cooldown"] = "Show when Power Infusion is on Cooldown"--]] 
L["Show X Mark"] = "Afficher la marque X"
L["Show:"] = "Montrer :"
L["Showing %d of %d effects. Untick any you don't want this indicator to show."] = "Affichage de %d effets sur %d. Décochez ceux que vous ne voulez pas voir affichés par cet indicateur."
--[[Translation missing --]]
--[[ L["Showing %s settings in the current profile. Click a row to jump to the setting."] = "Showing %s settings in the current profile. Click a row to jump to the setting."--]] 
--[[Translation missing --]]
--[[ L["Showing the settings on the Global tab: account-wide ones, and those shared by Party and Raid. Click a row to jump to the setting."] = "Showing the settings on the Global tab: account-wide ones, and those shared by Party and Raid. Click a row to jump to the setting."--]] 
--[[Translation missing --]]
--[[ L["Shown"] = "Shown"--]] 
L["Shows a bar on each icon that drains with the aura's remaining time."] = "Affiche une barre sur chaque icône qui se vide avec le temps restant de l'aura."
L["Shows a bar when an enemy is casting a spell targeting a party/raid member."] = "Affiche une barre lorsqu'un ennemi lance un sort ciblant un membre du groupe/raid."
L["Shows a border ring around the entire frame when a boss debuff is active."] = "Affiche un anneau de bordure autour de tout le cadre lorsqu'un affaiblissement de boss est actif."
L["Shows a colored border/glow when a dispellable debuff is present."] = "Affiche une bordure/lueur colorée lorsqu'un affaiblissement dissipable est présent."
L["Shows a glow at max health when absorb exceeds the clamp limit."] = "Affiche une lueur lorsque les PV sont au max et que l'absorption dépasse la limite."
--[[Translation missing --]]
--[[ L["Shows a glow at the end of the health bar when the absorb is bigger than the missing health."] = "Shows a glow at the end of the health bar when the absorb is bigger than the missing health."--]] 
L["Shows a group member's ping on the frame of the unit they pinged."] = "Affiche le ping d’un membre du groupe sur le cadre de l’unité qu’il a ciblée avec son ping."
L["Shows a short letter code on each debuff for its dispel type — Ma for Magic, Po for Poison, and so on. Uses the game's own wording for your language."] = "Affiche un court code de lettre sur chaque affaiblissement pour son type de dissipation — Mg pour Magie, Po pour Poison, etc. Utilise la terminologie propre du jeu pour votre langue."
L["Shows an icon when an enemy is casting a spell targeting a party/raid member."] = "Affiche une icône lorsqu'un ennemi lance un sort ciblant un membre du groupe/raid."
L["Shows an icon when party members have a defensive cooldown active (Pain Suppression, Ironbark, etc.)."] = "Affiche une icône lorsque les membres du groupe ont un sort de protection actif (Suppression de la douleur, Écorce de fer, etc.)."
L["Shows crossed swords on a party/raid member who is in combat."] = "Affiche des épées croisées sur un membre du groupe/raid en combat."
L["Shows effects that reduce incoming healing (like Necrotic stacks)."] = "Affiche les effets qui réduisent les soins reçus (comme les cumuls nécrotiques)."
L["Shows icon when party members are missing raid buffs."] = "Affiche l'icône lorsque les membres du groupe manquent de buffs de raid."
L["Shows incoming targeted spells on YOU in the center of your screen."] = "Affiche les sorts vous ciblant au centre de votre écran."
L["Shows on a friendly party/raid member carrying a battleground objective (flag, orb). Only active inside battlegrounds."] = "S'affiche sur un membre du groupe/raid amical portant un objectif de champ de bataille (drapeau, orbe). Actif uniquement dans les champs de bataille."
L["Shows the ping wheel & party management menu when Blizzard frames are disabled."] = "Affiche la roue de pings et le menu de gestion de groupe lorsque les cadres Blizzard sont désactivés."
L["Shows the ping wheel & party management menu."] = "Affiche la roue de ping et le menu de gestion des groupes."
--[[Translation missing --]]
--[[ L["Shows who is worth infusing, and goes dark while your Power Infusion is on cooldown."] = "Shows who is worth infusing, and goes dark while your Power Infusion is on cooldown."--]] 
--[[Translation missing --]]
--[[ L["Side"] = "Side"--]] 
--[[Translation missing --]]
--[[ L["Side Menu"] = "Side Menu"--]] 
L["Sides Axis"] = "Axe des côtés"
L["Sides Only"] = "Côtés uniquement"
--[[Translation missing --]]
--[[ L["Single Bar"] = "Single Bar"--]] 
L["Single Select"] = "Sélection unique"
L["Size"] = "Taille"
L["Size & Orientation"] = "Taille et orientation"
--[[Translation missing --]]
--[[ L["Size & Position"] = "Size & Position"--]] 
L["Size & Spacing"] = "Taille et espacement"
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
L["Size Step"] = "Incrément de taille"
--[[Translation missing --]]
--[[ L["Size, colours and what it shows."] = "Size, colours and what it shows."--]] 
--[[Translation missing --]]
--[[ L["Size, style (3D, 2D, class), zoom, border."] = "Size, style (3D, 2D, class), zoom, border."--]] 
--[[Translation missing --]]
--[[ L["Sized as %s"] = "Sized as %s"--]] 
--[[Translation missing --]]
--[[ L["Sizes and positions are not copied from group frames."] = "Sizes and positions are not copied from group frames."--]] 
L["Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Height slider below greys out while this is on."] = "Ajuste la taille de chaque cadre de familier à celle de son propriétaire, pour que la paire reste alignée lorsque vous redimensionnez les cadres d'unité. Le curseur de hauteur ci-dessous se grise tant que ceci est activé."
L["Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Width slider below greys out while this is on."] = "Ajuste la taille de chaque cadre de familier à celle de son propriétaire, pour que la paire reste alignée lorsque vous redimensionnez les cadres d'unité. Le curseur de largeur ci-dessous se grise tant que ceci est activé."
L["Skip for now"] = "Passer pour l'instant"
L["Skip the highlight on tanks in your group — they are supposed to have threat, so lighting them up is noise. Everyone else still shows."] = "Ignore le surlignage sur les tanks de votre groupe — ils sont censés avoir la menace, donc les surligner est du bruit. Tout le reste s'affiche toujours."
L["Skyfury (Shaman)"] = "Furieciel (Chaman)"
--[[Translation missing --]]
--[[ L["Skyriding"] = "Skyriding"--]] 
--[[Translation missing --]]
--[[ L["Slide In"] = "Slide In"--]] 
L["Smart Res:"] = "Résolution intelligente :"
L["Smart Resurrection"] = "Résurrection intelligente"
L["Smooth"] = "Fluide"
L["Smooth Bar Animation"] = "Animation de barre fluide"
L["Snap to Grid"] = "Aligner sur la grille"
L["Snaps sizes and borders to exact pixels for crisp rendering."] = "Aligne les tailles et les bordures aux pixels exacts pour un rendu net."
--[[Translation missing --]]
--[[ L["Soft Edge"] = "Soft Edge"--]] 
--[[Translation missing --]]
--[[ L["Softens the end of the fill."] = "Softens the end of the fill."--]] 
L["Solid"] = "Solide"
L["Solid (BLEND)"] = "Solide (MÉLANGE)"
L["Solid Border"] = "Bordure solide"
L["Solid Square"] = "Carré plein"
--[[Translation missing --]]
--[[ L["Solo"] = "Solo"--]] 
L["Solo Mode"] = "Mode Solo"
L["Solo mode %s"] = "Mode solo %s"
L["Solo Mode: Show your player frame when not in a group."] = "Mode Solo : affichez le cadre de votre joueur lorsqu'il n'est pas en groupe."
--[[Translation missing --]]
--[[ L["Some bars in this ring overlap and draw over each other."] = "Some bars in this ring overlap and draw over each other."--]] 
L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = [=[Certains raccourcis utilisent des sorts qui ne sont pas disponibles
pour votre classe ou spécialisation actuelle.]=]
L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = [=[Certains raccourcis utilisent des sorts qui ne sont pas disponibles
pour votre classe ou spécialisation actuelle.]=]
--[[Translation missing --]]
--[[ L["Some changes only take effect after a reload."] = "Some changes only take effect after a reload."--]] 
--[[Translation missing --]]
--[[ L[ [=[Some of your profiles came from retail. Their Aura Designer setup has been put aside because spell IDs differ on WoW Forever, and comes back if you use them on retail again.

WoW Forever has no built-in spell list yet: create a custom filter in the Filter Designer and add spells by ID.]=] ] = [=[Some of your profiles came from retail. Their Aura Designer setup has been put aside because spell IDs differ on WoW Forever, and comes back if you use them on retail again.

WoW Forever has no built-in spell list yet: create a custom filter in the Filter Designer and add spells by ID.]=]--]] 
--[[Translation missing --]]
--[[ L["Some of your profiles came from WoW Forever. Their Aura Designer setup has been put aside because spell IDs differ on retail, and comes back if you use them on WoW Forever again."] = "Some of your profiles came from WoW Forever. Their Aura Designer setup has been put aside because spell IDs differ on retail, and comes back if you use them on WoW Forever again."--]] 
L["Sort by Class (within role)"] = "Trier par classe (au sein du rôle)"
L["Sort Order"] = "Ordre de tri"
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = [=[Trier les membres du groupe par rôle, classe et nom.

Ordre de tri : Joueur > Rôle > Classe > Nom]=]
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = [=[Trier les membres du groupe par rôle, classe et nom.

Ordre de tri : Joueur > Rôle > Classe > Nom]=]
L["Sort your own auras before other players'. Unavailable on Default (which already shows yours first) and on Order Applied (which keeps one fixed order)."] = "Trie vos propres auras avant celles des autres joueurs. Indisponible sur Par défaut (qui affiche déjà les vôtres en premier) et sur Ordre appliqué (qui conserve un ordre fixe)."
L["Sorted with Group"] = "Trié par groupe"
L["Sorting"] = "Tri"
L["Sound"] = "Son"
L["Sound Alert"] = "Alerte sonore"
L["Sound Alerts"] = "Alertes sonores"
L["Sound alerts only work when you are in a group."] = "Les alertes sonores ne fonctionnent que lorsque vous êtes en groupe."
L["Sound alerts play when anyone gains this buff, including your own casts."] = "Les alertes sonores se déclenchent lorsque quelqu'un obtient cette amélioration, y compris vos propres lancements."
L["Sound Channel"] = "Canal sonore"
L["Sound Effects"] = "Effets sonores"
L["Sound file could not be played: %s"] = "Le fichier son n'a pas pu être lu : %s"
L["Source"] = "Source"
L["Source Mode"] = "Mode source"
--[[Translation missing --]]
--[[ L["Space inside this ring, between it and the ring or portrait within."] = "Space inside this ring, between it and the ring or portrait within."--]] 
L["Spacing"] = "Espacement"
L["Spacing X"] = "Espacement X"
L["Spacing Y"] = "Espacement Y"
L["Spark"] = "Lueur"
--[[Translation missing --]]
--[[ L["Spec & Character"] = "Spec & Character"--]] 
L["Spec Default"] = "Spécialisation par défaut"
--[[Translation missing --]]
--[[ L["Spec Icon"] = "Spec Icon"--]] 
L["Spec:"] = "Spécialisation :"
L["Specialization"] = "Spécialisation"
L["Specialization data not available."] = "Données de spécialisation non disponibles."
L["Spell database may be outdated."] = "La base de données de sorts est peut-être obsolète."
L["Spell database: %s (build %d)"] = "Base de données de sorts : %s (version %d)"
L["Spell Group"] = "Groupe de sorts"
L["Spell Icon"] = "Icône du sort"
L["Spell ID"] = "ID du sort"
L["Spell IDs: %s"] = "ID de sorts : %s"
L["Spell Name"] = "Nom du sort"
L["Spell Name Position"] = "Position du nom du sort"
L["Spell:"] = "Sort :"
L["Spells"] = "Sorts"
L["Spells flagged as important by Blizzard."] = "Sorts signalés comme importants par Blizzard."
L["Spells you choose yourself"] = "Sorts que vous choisissez vous-même"
--[[Translation missing --]]
--[[ L["Spirit of Redemption Fading"] = "Spirit of Redemption Fading"--]] 
L["Split (Mine + Others)"] = "Séparé (moi + autres)"
L["Square"] = "Carré"
L["Square Color"] = "Couleur du carré"
L["Stack Anchor"] = "Ancre de pile"
L["Stack Count"] = "Compteur de pile"
L["Stack Font"] = "Police de pile"
L["Stack Gained"] = "Charge obtenue"
L["Stack Minimum"] = "Minimum de pile"
L["Stack Offset X"] = "Décalage de pile X"
L["Stack Offset Y"] = "Décalage de pile Y"
L["Stack Outline"] = "Aperçu de la pile"
L["Stack Scale"] = "Échelle de pile"
L["Stack Text"] = "Texte de pile"
L["Stack Text Color"] = "Couleur du texte de la pile"
L["Standalone"] = "Autonome"
L["Standard"] = "Standard"
L["Standard buff visibility is managed on the Buff Bar page."] = "La visibilité des améliorations standard se gère sur la page Barre d'améliorations."
L["Standard Buffs"] = "Améliorations standard"
L["Standard Buffs are also visible on frames."] = "Les buffs standards sont également visibles sur les cadres d'unités."
L["Star"] = "Étoile"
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
L["Starts at"] = "Commence à"
L["Starts with"] = "Commence par"
L["Starts with: matches any character whose name begins with this text."] = "Commence par : correspond à tout personnage dont le nom commence par ce texte."
L["State Overrides"] = "Remplacements d'état"
L["Static"] = "Statique"
L["Static (No Reorder)"] = "Statique (pas de réorganisation)"
L["Status"] = "Statut"
L["Status Icon Text Settings"] = "Paramètres de texte de l'icône d'état"
L["Status Icons"] = "Icônes de statut"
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
L["steps"] = "paliers"
--[[Translation missing --]]
--[[ L["Stops the health bar at the inner edge of the frame border instead of running under it, so the border sits over the frame background rather than over health. The resource bar keeps inside the border too."] = "Stops the health bar at the inner edge of the frame border instead of running under it, so the border sits over the frame background rather than over health. The resource bar keeps inside the border too."--]] 
L["Stops the raid buffs tracked here from also taking up a slot in the normal buff row, so the missing-buff icon is the only place they appear."] = "Empêche les améliorations de raid suivies ici d'occuper aussi un emplacement dans la rangée d'améliorations normale, afin que l'icône d'amélioration manquante soit le seul endroit où elles apparaissent."
L["Style"] = "Style"
L["Suffix"] = "Suffixe"
L["Summary"] = "Résumé"
L["Summary Step"] = "Étape récapitulative"
L["Summon"] = "Convoquer"
L["Summon Icon"] = "Icône d'invocation"
L["Support / diagnostics"] = "Support / diagnostics"
L["Support DandersFrames Development"] = "Soutenir le développement de DandersFrames"
L["Support DandersFrames on Patreon"] = "Soutenir DandersFrames sur Patreon"
L["Support with Patreon"] = "Soutenir avec Patreon"
L["Support with PayPal"] = "Soutenir avec PayPal"
--[[Translation missing --]]
--[[ L["Switch this on under Triggers first — the helper is not watching it."] = "Switch this on under Triggers first — the helper is not watching it."--]] 
L["Switched to profile: %s"] = "Basculé vers le profil : %s"
L["Switched to profile: %s (%s)"] = "Basculé vers le profil : %s (%s)"
L["Switches to a second color while the buff is inside its refresh window — the moment when recasting wastes none of the remaining time. The game sets this window per spell, so there is no threshold to choose. Buffs you cannot refresh never have one."] = "Bascule vers une seconde couleur pendant que l'amélioration est dans sa fenêtre de rafraîchissement — le moment où la relancer ne gaspille aucun temps restant. Le jeu définit cette fenêtre par sort, il n'y a donc aucun seuil à choisir. Les améliorations que vous ne pouvez pas rafraîchir n'en ont jamais."
L["Symbiotic Relationship"] = "Relation symbiotique"
L["Symbol Opacity"] = "Opacité du symbole"
L["Symbol Position"] = "Position du symbole"
L["Symbol Size"] = "Taille du symbole"
L["Sync"] = "Synchroniser"
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[Synchroniser les paramètres de %s ?

Ceci copiera les paramètres actuels de %s vers %s et les maintiendra synchronisés.]=]
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[Synchroniser les paramètres de %s ?

Ceci copiera les paramètres actuels de %s vers %s et les maintiendra synchronisés.]=]
L["Sync from WoW"] = "Synchronisation depuis WoW"
L["Sync with %s"] = "Synchroniser avec %s"
L["Sync with Raid"] = "Synchroniser avec le raid"
L["Sync: %s"] = "Synchronisation : %s"
L["Synced with %s"] = "Synchronisé avec %s"
L["Synced: %s"] = "Synchronisé : %s"
--[[Translation missing --]]
--[[ L["Tail Offset X"] = "Tail Offset X"--]] 
--[[Translation missing --]]
--[[ L["Take Class Power off the rings to change this."] = "Take Class Power off the rings to change this."--]] 
L["Tank"] = "Tank"
--[[Translation missing --]]
--[[ L["Tank Blessing"] = "Tank Blessing"--]] 
L["Tank Cooldowns"] = "Temps de recharge de tank"
L["Tank Icon Path"] = "Chemin de l'icône de tank"
L["Tank Text"] = "Texte de tank"
L["Tanking (Red)"] = "Tanking (rouge)"
L["Tanking Text"] = "Texte de tank actif"
L["Tanks"] = "Tanks"
--[[Translation missing --]]
--[[ L["Tapped"] = "Tapped"--]] 
--[[Translation missing --]]
--[[ L["TARGET"] = "TARGET"--]] 
L["Target"] = "Cible"
L["Target Marker Icon"] = "Icône de marqueur de cible"
L["Target Name"] = "Nom de la cible"
L["Target Name Class Color"] = "Couleur de classe du nom de la cible"
L["Target Name Position"] = "Position du nom de la cible"
--[[Translation missing --]]
--[[ L["Target of Target"] = "Target of Target"--]] 
--[[Translation missing --]]
--[[ L["Target of Target can only be Blizzard when Target is."] = "Target of Target can only be Blizzard when Target is."--]] 
L["Target on cast"] = "Cibler au lancement"
--[[Translation missing --]]
--[[ L["Target only exists when you have a target, so its rules usually differ."] = "Target only exists when you have a target, so its rules usually differ."--]] 
L["Target Order"] = "Ordre des cibles"
L["Target Type:"] = "Type de cible :"
L["Target Unit"] = "Unité cible"
L["Target unit when click-casting"] = "Cibler l'unité lors du sort au clic"
L["Targeted List"] = "Liste ciblée"
L["Targeted List cast pickup + why a cast was dropped, stop, interrupter lookup"] = "Détection de lancement de la liste ciblée + raison d'abandon d'un lancement, arrêt, recherche d'interrupteur"
L["Targeted List is a Party-only feature. Switch to Party mode to configure."] = "La liste ciblée est une fonctionnalité réservée au groupe. Passez en mode groupe pour la configurer."
L["Targeted Spell Alpha"] = "Opacité du sort ciblé"
L["Targeted Spell Click-Through"] = "Clic sur un sort ciblé"
L["Targeted Spells"] = "Sorts ciblés"
L["Targeted Spells (on frames)"] = "Sorts ciblés (sur les cadres d'unités)"
L["Targeted Spells can't tell %s apart (identical class/race/sex/role) — their casts won't show on frames."] = "Les sorts ciblés ne peuvent pas distinguer %s (classe/race/sexe/rôle identiques) — leurs lancements ne s'afficheront pas sur les cadres."
L["Targeted Spells guesses who an enemy is targeting from their class, role, race, and sex. Members who share all four can't be told apart and won't show an icon."] = "Les sorts ciblés devinent qui un ennemi cible d'après sa classe, son rôle, sa race et son sexe. Les membres partageant ces quatre critères ne peuvent pas être distingués et n'afficheront pas d'icône."
L["Targeted Spells is back"] = "Les sorts ciblés sont de retour"
L[ [=[Targeted Spells isn't available on raid frames — too many members share the same class, role, race, and sex to tell them apart.

Personal Targeted Spells still works for casts targeting you.]=] ] = [=[Les sorts ciblés ne sont pas disponibles sur les cadres de raid — trop de membres partagent la même classe, le même rôle, la même race et le même sexe pour être distingués. 

Les sorts ciblés personnels fonctionnent toujours pour les lancements vous ciblant.]=]
--[[Translation missing --]]
--[[ L["Targeting"] = "Targeting"--]] 
L["Targeting Fallback:"] = "Ciblage de secours :"
L["Targeting: %s"] = "Ciblage : %s"
L["Template Name"] = "Nom du modèle"
L["Template:"] = "Modèle :"
L["Templates"] = "Modèles"
L["Templates can be used by Party, Raid, Auto Layouts and Pinned Frames."] = "Les modèles peuvent être utilisés par le groupe, le raid, les mises en page auto et les cadres épinglés."
L["Test"] = "Test"
L["Test Count"] = "Nombre de test"
L["Test frames stay visible while frames are unlocked - they will hide when you lock."] = "Les cadres de test restent visibles tant que les cadres sont déverrouillés - ils se masqueront au verrouillage."
L["Test Mode"] = "Mode test"
L["Test mode disabled."] = "Mode test désactivé."
L["Test mode enabled."] = "Mode test activé."
L["Test mode ended — entering combat."] = "Le mode test est terminé – entrée en combat."
--[[Translation missing --]]
--[[ L["Test mode is on"] = "Test mode is on"--]] 
L["Test Mode: %s"] = "Mode test : %s"
L["Text"] = "Texte"
L["Text Alpha"] = "Opacité du texte"
L["Text Color"] = "Couleur du texte"
L["Text Colors:"] = "Couleurs du texte :"
L["Text Designer"] = "Concepteur de texte"
L["Text Designer is disabled"] = "Le Concepteur de texte est désactivé"
L["Text Designer Preset"] = "Préréglage du Concepteur de texte"
L["Text Designer render and mirror state"] = "Rendu et état miroir du Concepteur de texte"
L["Text Designer Template"] = "Modèle du Concepteur de texte"
L["Text Elements"] = "Éléments de texte"
L["Text Font"] = "Police du texte"
L["Text Format"] = "Format du texte"
L["Text Group"] = "Groupe de texte"
L["Text Groups"] = "Groupes de texte"
L["Text Position"] = "Position du texte"
L["Text Scale"] = "Échelle du texte"
L["Texts"] = "Textes"
L["Texture"] = "Texture"
L["Texture & Colors"] = "Textures et couleurs"
L["Texture and atlas resolution, including missing-file fallback"] = "Résolution des textures et atlas, y compris le repli en cas de fichier manquant"
--[[Translation missing --]]
--[[ L["Texture Layers"] = "Texture Layers"--]] 
--[[Translation missing --]]
--[[ L["Texture, colour, overshield glow."] = "Texture, colour, overshield glow."--]] 
--[[Translation missing --]]
--[[ L["Texture, colour."] = "Texture, colour."--]] 
L["That binding already exists."] = "Ce raccourci existe déjà."
--[[Translation missing --]]
--[[ L["That doesn't look like a DandersFrames string."] = "That doesn't look like a DandersFrames string."--]] 
L["That doesn't look like a filter string."] = "Cela ne ressemble pas à une chaîne de filtre."
--[[Translation missing --]]
--[[ L["That filter can't be exported."] = "That filter can't be exported."--]] 
L["That filter string is corrupt or incomplete."] = "Cette chaîne de filtre est corrompue ou incomplète."
L["That filter string is too large."] = "Cette chaîne de filtre est trop volumineuse."
L["That's a click casting string. Import it from the Click Casting page instead."] = "Ceci est une chaîne de sort au clic. Importez-la plutôt depuis la page Sort au clic."
L["That's a profile string. Import it from the Profiles page instead."] = "Ceci est une chaîne de profil. Importez-la plutôt depuis la page Profils."
L["That's a setup wizard string, not a filter."] = "Ceci est une chaîne de l'assistant de configuration, pas un filtre."
L["The Aura Designer bar."] = "La barre du Concepteur d'auras."
--[[Translation missing --]]
--[[ L["The Aura Designer template."] = "The Aura Designer template."--]] 
--[[Translation missing --]]
--[[ L["The bar runs the whole side while it matches the health bar"] = "The bar runs the whole side while it matches the health bar"--]] 
L["The binding will be saved, but it will not trigger in-game."] = "Le raccourci sera enregistré, mais ne se déclenchera pas en jeu."
L["The Buff Bar picks its own filters, on its own page."] = "La barre d'améliorations choisit ses propres filtres, sur sa propre page."
L["The buff bar shows auras. The Aura Designer makes the frame react to them — recolour the health bar, ring the frame, flash a corner icon, play a sound. Per spell, or per filter."] = "La barre d'améliorations affiche les auras. Le Concepteur d'auras fait réagir le cadre à celles-ci — recolorer la barre de vie, entourer le cadre, faire clignoter une icône de coin, jouer un son. Par sort, ou par filtre."
--[[Translation missing --]]
--[[ L["The buff they actually used — one of them, if several are up at once."] = "The buff they actually used — one of them, if several are up at once."--]] 
--[[Translation missing --]]
--[[ L["The corner it starts from, growth direction, offsets."] = "The corner it starts from, growth direction, offsets."--]] 
--[[Translation missing --]]
--[[ L["The Default profile can't be renamed."] = "The Default profile can't be renamed."--]] 
L["The Defensive Icon picks its own filters, on its own page."] = "L'icône défensive choisit ses propres filtres, sur sa propre page."
L["The expiry border and tint always step between colors."] = "La bordure et la teinte d'expiration passent toujours d'une couleur à l'autre par paliers."
L["The first image shows the overlay border active on a frame. The second shows the standard boss debuff icon only."] = "La première image montre la bordure de superposition active sur un cadre. La seconde affiche uniquement l’icône d’affaiblissement de boss standard."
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
L["The frame position is overridden in this layout."] = "La position du cadre est remplacée dans cette mise en page."
--[[Translation missing --]]
--[[ L["The game applies this limit to each category separately. Your filters use %d categories, so up to %d debuffs can show at once."] = "The game applies this limit to each category separately. Your filters use %d categories, so up to %d debuffs can show at once."--]] 
--[[Translation missing --]]
--[[ L["The innermost ring is at the top."] = "The innermost ring is at the top."--]] 
--[[Translation missing --]]
--[[ L["The list starts with only the textures made for this layer. Tick to choose from every bar texture you have, including other addons'."] = "The list starts with only the textures made for this layer. Tick to choose from every bar texture you have, including other addons'."--]] 
--[[Translation missing --]]
--[[ L["The lower piece, under the frame. Off on Boss frames, where each boss's cast bar sits under it."] = "The lower piece, under the frame. Off on Boss frames, where each boss's cast bar sits under it."--]] 
L[ [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=] ] = [=[Le nouveau profil modifie les modes de cadre activés. Un rechargement de l'interface est requis pour l'appliquer. 

Recharger maintenant ?]=]
L[ [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=] ] = [=[Le nouveau profil modifie les modes de cadre activés. Un rechargement de l'interface est requis pour l'appliquer. 

Recharger maintenant ?]=]
L["The one-line greeting printed to chat when you log in. Takes effect at your next login."] = "Le message de bienvenue d'une ligne affiché dans le chat à la connexion. Prend effet à votre prochaine connexion."
--[[Translation missing --]]
--[[ L["The Party and Raid Aura Designer and Text Designer setups"] = "The Party and Raid Aura Designer and Text Designer setups"--]] 
--[[Translation missing --]]
--[[ L["The preview frames are still showing."] = "The preview frames are still showing."--]] 
--[[Translation missing --]]
--[[ L["The profiler hook is on"] = "The profiler hook is on"--]] 
--[[Translation missing --]]
--[[ L["The rings, and which side each bar sits on."] = "The rings, and which side each bar sits on."--]] 
L["The same frame changes, driven by a whole filter"] = "Les mêmes changements de cadre, pilotés par un filtre entier"
--[[Translation missing --]]
--[[ L["The same picture on everyone worth infusing."] = "The same picture on everyone worth infusing."--]] 
--[[Translation missing --]]
--[[ L["The setting is shared. Editing it on either frame changes both."] = "The setting is shared. Editing it on either frame changes both."--]] 
L["The shape each line of frames takes. Rows run left to right, Columns run top to bottom."] = "La forme prise par chaque ligne de cadres. Les lignes s’étendent de gauche à droite, les colonnes de haut en bas."
--[[Translation missing --]]
--[[ L[ [=[The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.

The 'Groups Before Wrap' setting below counts the GROUPS, not the players.]=] ] = [=[The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.

The 'Groups Before Wrap' setting below counts the GROUPS, not the players.]=]--]] 
L[ [=[The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.

The 'Groups Before Wrap' setting below counts the GROUPS, not the players.]=] ] = "La disposition de chaque groupe de raid. Les colonnes empilent les cinq joueurs verticalement et répartissent les groupes horizontalement ; les lignes disposent les joueurs horizontalement et empilent les groupes verticalement. Le paramètre « Groupes avant retour à la ligne » ci-dessous compte les GROUPES, et non les joueurs."
L["The spell's own artwork"] = "L'illustration propre du sort"
L["The Targeted List is a party-only feature, so it does nothing in raid mode."] = "La liste ciblée est une fonctionnalité réservée au groupe, elle n'a donc aucun effet en mode raid."
--[[Translation missing --]]
--[[ L["The Text Designer template, fonts and colours."] = "The Text Designer template, fonts and colours."--]] 
--[[Translation missing --]]
--[[ L["The Unit Frames and Unit Frames (Small) text templates are rebuilt, so edits to them are lost"] = "The Unit Frames and Unit Frames (Small) text templates are rebuilt, so edits to them are lost"--]] 
--[[Translation missing --]]
--[[ L["Their cooldown"] = "Their cooldown"--]] 
L["Theme Color:"] = "Couleur du thème :"
L["These categories are Blizzard's and cannot be edited."] = "Ces catégories sont celles de Blizzard et ne peuvent pas être modifiées."
L["These defaults apply to all text elements that haven't been individually customized."] = "Ces valeurs par défaut s'appliquent à tous les éléments de texte qui n'ont pas été personnalisés individuellement."
L["These effects open with a one-off burst before settling into their loop. Turn this on to skip the burst and go straight to the loop."] = "Ces effets débutent par une brève salve avant de s'installer dans leur boucle. Activez ceci pour ignorer la salve et aller directement à la boucle."
--[[Translation missing --]]
--[[ L["These frames are anchored to another frame, so dragging opens DandersMover instead."] = "These frames are anchored to another frame, so dragging opens DandersMover instead."--]] 
--[[Translation missing --]]
--[[ L["These go back to their defaults:"] = "These go back to their defaults:"--]] 
L["These indicators trigger no matter who casts the buff."] = "Ces indicateurs se déclenchent quel que soit le lanceur de l'amélioration."
L["These settings apply when using 'Shadow' outline style. Use larger offsets for more dramatic shadows."] = "Ces paramètres s'appliquent lors de l'utilisation du style de contour « Ombre ». Utilisez des décalages plus grands pour des ombres plus imposantes."
--[[Translation missing --]]
--[[ L["These usually differ between the two frames. You can still link them."] = "These usually differ between the two frames. You can still link them."--]] 
--[[Translation missing --]]
--[[ L["They show alongside DandersFrames. Hiding them takes a UI reload."] = "They show alongside DandersFrames. Hiding them takes a UI reload."--]] 
L["Thick"] = "Épais"
L["Thick Outline"] = "Contour épais"
L["Thickness"] = "Épaisseur"
--[[Translation missing --]]
--[[ L["Thickness, colour, glow."] = "Thickness, colour, glow."--]] 
L["Thin"] = "Fin"
L["This allows normal clicking on unit frames to select targets while traveling."] = "Ceci permet le clic normal sur les cadres d'unité pour sélectionner des cibles pendant un déplacement."
--[[Translation missing --]]
--[[ L["This aura has no refresh window, so a pandemic highlight would never appear. Use Expiration to warn when it is about to run out."] = "This aura has no refresh window, so a pandemic highlight would never appear. Use Expiration to warn when it is about to run out."--]] 
L["This aura's border always shows. Priority still applies to its other effects."] = "La bordure de cette aura s'affiche toujours. La priorité s'applique toujours à ses autres effets."
L["This Battle.net friend could not be matched after an update. Remove this rule and add them again."] = "Cet ami Battle.net n'a pas pu être associé après une mise à jour. Retirez cette règle et rajoutez-le."
L["This built-in filter has been changed from its defaults."] = "Ce filtre intégré a été modifié par rapport à ses valeurs par défaut."
--[[Translation missing --]]
--[[ L["This cannot be undone."] = "This cannot be undone."--]] 
L["This category can fill the log very quickly, burying the entries you are looking for."] = "Cette catégorie peut remplir le journal très rapidement, enfouissant les entrées que vous recherchez."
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
L["This filter is empty."] = "Ce filtre est vide."
L["This filter was exported by a newer version of DandersFrames."] = "Ce filtre a été exporté par une version plus récente de DandersFrames."
L["This game build does not support refresh-window highlights."] = "Cette version de jeu ne prend pas en charge les surlignages de fenêtre de rafraîchissement."
--[[Translation missing --]]
--[[ L["This icon only. It can show less than the Triggers tab watches, never more."] = "This icon only. It can show less than the Triggers tab watches, never more."--]] 
L["This includes druid flight form, but not ground mounts."] = "Ceci inclut la forme de vol du druide, mais pas les montures terrestres."
L["This is a curated list selected by Blizzard. Additional spells cannot be added as these are the only spells Blizzard has allowed. If more are permitted in the future, they will be added to this list."] = "Ceci est une liste sélectionnée par Blizzard. Aucun sort supplémentaire ne peut être ajouté, car ce sont les seuls sorts autorisés par Blizzard. Si d'autres sont permis à l'avenir, ils seront ajoutés à cette liste."
L["This is a World of Warcraft client limitation, not an addon bug."] = "Ceci est une limitation du client World of Warcraft, pas un bug de l'addon."
--[[Translation missing --]]
--[[ L["This layout changes the order. Use the reset button to go back to your global order."] = "This layout changes the order. Use the reset button to go back to your global order."--]] 
--[[Translation missing --]]
--[[ L["This layout moves the frames."] = "This layout moves the frames."--]] 
--[[Translation missing --]]
--[[ L["This layout: %s"] = "This layout: %s"--]] 
--[[Translation missing --]]
--[[ L["This list can't be built during combat."] = "This list can't be built during combat."--]] 
L["This only changes who controls names on DandersFrames frames - you can change it later in Nicknames settings."] = "Ceci ne change que qui contrôle les noms sur les cadres DandersFrames - vous pouvez le modifier plus tard dans les paramètres de surnoms."
L["this option"] = "cette option"
L["This overlay is rendered by Blizzard and has limited customisation. It is separate from the DandersFrames overlay above."] = "Cette superposition est affichée par Blizzard et a une personnalisation limitée. Elle est distincte de la superposition DandersFrames ci-dessus."
L["This page designs %s — lists of the buffs you want to see. Change what is in our built-in ones, or build your own. Then pick the ones you want on the %s, the %s, or in %s. %s are Blizzard's — they can't be edited, and you pick those on the %s page."] = "Cette page conçoit %s — des listes des améliorations que vous voulez voir. Modifiez le contenu de nos filtres intégrés, ou créez le vôtre. Choisissez ensuite ceux que vous voulez sur %s, %s, ou dans %s. %s appartiennent à Blizzard — ils ne peuvent pas être modifiés, et vous les choisissez sur la page %s."
L["This page has an overridden setting."] = "Cette page contient un paramètre remplacé."
--[[Translation missing --]]
--[[ L["This page has settings the layout changes."] = "This page has settings the layout changes."--]] 
--[[Translation missing --]]
--[[ L["This part has nothing to place, so only its size and style can be linked."] = "This part has nothing to place, so only its size and style can be linked."--]] 
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[Ce profil a été créé pour %s%s%s.
Certains raccourcis peuvent ne pas être compatibles avec %s%s%s.]=]
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[Ce profil a été créé pour %s%s%s.
Certains raccourcis peuvent ne pas être compatibles avec %s%s%s.]=]
L["This setting differs from the global profile value. Click the reset button to revert."] = "Ce paramètre diffère de la valeur du profil global. Cliquez sur le bouton de réinitialisation pour revenir en arrière."
L["This setting is being overridden by the active auto layout profile. To change it, edit the profile in the Auto Layouts tab."] = "Ce paramètre est remplacé par le profil de mise en page automatique actif. Pour le modifier, modifiez le profil dans l'onglet Mises en page automatiques."
L["This spell has %d spell IDs. Click to choose which ones to track."] = "Ce sort a %d ID de sort. Cliquez pour choisir lesquels suivre."
L["This step automatically shows a review of all the user's answers. It's always the last step."] = "Cette étape affiche automatiquement un examen de toutes les réponses de l'utilisateur. C'est toujours la dernière étape."
L["This warning will not appear again after confirming."] = "Cet avertissement n'apparaîtra plus après confirmation."
L["This will capture %s everywhere — even away from the frames — and replace its current action:"] = "Ceci capturera %s partout — même en dehors des cadres — et remplacera son action actuelle :"
L["This will clear all of your custom blacklist toggles."] = "Ceci effacera tous vos réglages de liste noire personnalisés."
--[[Translation missing --]]
--[[ L["Thorns (Druid)"] = "Thorns (Druid)"--]] 
--[[Translation missing --]]
--[[ L["Thorns on Tanks Only"] = "Thorns on Tanks Only"--]] 
--[[Translation missing --]]
--[[ L["Threat"] = "Threat"--]] 
L["Threat %"] = "% de menace"
L["Threat & Range"] = "Menace et portée"
L["Threat Colors"] = "Couleurs des menaces"
L["Threat on Current Target"] = "Menace sur la cible actuelle"
L["Threshold Mode"] = "Mode seuil"
--[[Translation missing --]]
--[[ L["Threshold Unit"] = "Threshold Unit"--]] 
L["Tier Set Auras"] = "Auras d’ensemble de palier"
--[[Translation missing --]]
--[[ L["Tile"] = "Tile"--]] 
--[[Translation missing --]]
--[[ L["Tile Size"] = "Tile Size"--]] 
L["Time Remaining"] = "Temps restant"
L["Timer"] = "Chronomètre"
--[[Translation missing --]]
--[[ L["Timer Color"] = "Timer Color"--]] 
--[[Translation missing --]]
--[[ L["Timer Offset X"] = "Timer Offset X"--]] 
--[[Translation missing --]]
--[[ L["Timer Offset Y"] = "Timer Offset Y"--]] 
L["Timer Text"] = "Texte du chronomètre"
L["Timing"] = "Timing"
L["Tint"] = "Teinte"
L["Tint Color"] = "Couleur de teinte"
L["Tint Entire Bar"] = "Teinter toute la barre"
L["Tint Opacity"] = "Opacité de la teinte"
L["Tip"] = "Astuce"
L["Tip: Check 'Create New Profile' to import without affecting your current settings."] = "Astuce : cochez « Créer un nouveau profil » pour importer sans affecter vos paramètres actuels."
L["Tip: for the crispest result at this resolution, set your UI Scale to %.4f — type /console UIScale %.4f to apply it (it may be below the in-game slider's minimum)."] = "Astuce : pour un résultat le plus net possible à cette résolution, réglez votre échelle d'interface sur %.4f — tapez /console UIScale %.4f pour l'appliquer (elle peut être inférieure au minimum du curseur en jeu)."
L["To blacklist specific auras, see the Aura Blacklist tab."] = "Pour mettre des auras spécifiques sur liste noire, consultez l'onglet Liste noire d'auras."
--[[Translation missing --]]
--[[ L["To change this, edit the layout in Auto Layouts."] = "To change this, edit the layout in Auto Layouts."--]] 
L[ [=[to customise
this profile's settings]=] ] = [=[pour personnaliser
les paramètres de ce profil]=]
L[ [=[to customise
this profile's settings]=] ] = [=[pour personnaliser
les paramètres de ce profil]=]
L["To fix the ElvUI compatibility issue:"] = "Pour résoudre le problème de compatibilité ElvUI :"
--[[Translation missing --]]
--[[ L["To keep a copy, export it first: %s > %s."] = "To keep a copy, export it first: %s > %s."--]] 
L["To reposition: Unlock frames (/df unlock) and drag the mover."] = "Pour repositionner : Déverrouillez les images (/df unlock) et faites glisser le déménageur."
L["Toggle Solo Mode"] = "Activer/désactiver le mode solo"
L["Toggle Test Mode"] = "Activer/désactiver le mode test"
L["toggle the test mode panel"] = "basculer le panneau de mode test"
--[[Translation missing --]]
--[[ L["toggle the unit frames test mode panel"] = "toggle the unit frames test mode panel"--]] 
L["Too many combinations (%d). Simplify the conditions."] = "Trop de combinaisons (%d). Simplifiez les conditions."
L["Too many to show here."] = "Trop nombreux pour être affichés ici."
L["Tooltips"] = "Info-bulles"
L["Top"] = "Haut"
L["Top Center"] = "Centre haut"
L["Top Edge"] = "Bord supérieur"
L["Top Left"] = "Haut Gauche"
L["Top Right"] = "Haut Droite"
L["Top to Bottom"] = "De haut en bas"
--[[Translation missing --]]
--[[ L["TOT"] = "TOT"--]] 
--[[Translation missing --]]
--[[ L["ToT"] = "ToT"--]] 
L["Total:"] = "Total:"
L["Tracing is in the debug console - enable the COLORPICKER category."] = "Le traçage se trouve dans la console de débogage - activez la catégorie COLORPICKER."
L["Track Highest Duration"] = "Suivre la durée la plus élevée"
L["Track Lowest Duration"] = "Suivre la durée la plus basse"
L["Tracked IDs"] = "ID suivis"
L["Tracking %d auras."] = "Suivi de %d auras."
L["Tracking every buff."] = "Suivi de toutes les améliorations."
L["Trigger"] = "Déclenchement"
L["Trigger Mode"] = "Mode de déclenchement"
L["TRIGGERED BY"] = "DÉCLENCHÉ PAR"
--[[Translation missing --]]
--[[ L["Triggers"] = "Triggers"--]] 
L["Trims the matched size on every side. Use it to clear an Aura Designer border indicator, which the frame's own border inset does not know about. Negative values push the bar back out past the health bar's edge."] = "Rogne la taille correspondante de chaque côté. Utilisez-le pour dégager un indicateur de bordure du Concepteur d'auras, dont le retrait de bordure propre au cadre n'a pas connaissance. Des valeurs négatives repoussent la barre au-delà du bord de la barre de vie."
--[[Translation missing --]]
--[[ L["Trinkets"] = "Trinkets"--]] 
L["Trinkets & Items"] = "Bijoux et objets"
L["Truncate Mode"] = "Mode Tronquer"
L["Truncation"] = "Troncature"
--[[Translation missing --]]
--[[ L["Tube"] = "Tube"--]] 
L["Turn it on only while reproducing the bug it relates to."] = "Activez ceci uniquement pour reproduire le bug auquel il se rapporte."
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
L["Turn on Others Only for an effect to ignore your own casts."] = "Activez Autres uniquement pour qu'un effet ignore vos propres lancements."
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
L["Turns every category on except the noisy ones, which log many lines per frame during layout and sorting."] = "Active toutes les catégories sauf les bruyantes, qui journalisent de nombreuses lignes par image pendant la mise en page et le tri."
--[[Translation missing --]]
--[[ L["Two click-casting addons on the same frames fight over every click."] = "Two click-casting addons on the same frames fight over every click."--]] 
L["Type"] = "Taper"
L["Type /dfarena again to disable"] = "Tapez à nouveau /dfarena pour désactiver"
L["Type:"] = "Type :"
L["UI Scale:"] = "Échelle de l'interface utilisateur :"
L["Unbind"] = "Délier"
L["Uncategorised Buffs"] = "Améliorations non catégorisées"
L["Unchecked categories are not logged at all. Disable noisy categories before reproducing a bug to keep the buffer focused."] = "Les catégories décochées ne sont pas journalisées du tout. Désactivez les catégories bruyantes avant de reproduire un bug pour garder le tampon ciblé."
L["under %d%%"] = "sous %d%%"
--[[Translation missing --]]
--[[ L["Under %dm"] = "Under %dm"--]] 
--[[Translation missing --]]
--[[ L["Under %ds"] = "Under %ds"--]] 
L["under %ds"] = "sous %d s"
--[[Translation missing --]]
--[[ L["Undid: %s"] = "Undid: %s"--]] 
--[[Translation missing --]]
--[[ L["Undo"] = "Undo"--]] 
L["Uninterruptible Color"] = "Couleur non interruptible"
--[[Translation missing --]]
--[[ L["Unit Colors"] = "Unit Colors"--]] 
L["Unit Frame"] = "Cadre de l'unité"
L["Unit Frame Sorting"] = "Tri des cadres d'unités"
--[[Translation missing --]]
--[[ L["Unit Frames"] = "Unit Frames"--]] 
--[[Translation missing --]]
--[[ L["Unit Frames handles the Blizzard player frame."] = "Unit Frames handles the Blizzard player frame."--]] 
--[[Translation missing --]]
--[[ L["Unit Frames is not loaded."] = "Unit Frames is not loaded."--]] 
--[[Translation missing --]]
--[[ L["Unit Icons"] = "Unit Icons"--]] 
L["Unit Selection"] = "Sélection d'unité"
--[[Translation missing --]]
--[[ L["Unit State"] = "Unit State"--]] 
L["Units"] = "Unités"
L["Units + %"] = "Unités + %"
L["Units at or above this health percent are faded."] = "Les unités égales ou supérieures à ce pourcentage de vie sont estompées."
L["Units Per Column"] = "Unités par colonne"
L["Units Per Row"] = "Unités par ligne"
L["Unknown"] = "Inconnu"
L["Unknown error"] = "Erreur inconnue"
L["unknown error"] = "erreur inconnue"
L["unknown ID"] = "ID inconnu"
L["Unknown Item"] = "Objet inconnu"
L["Unknown Spell"] = "Sort inconnu"
--[[Translation missing --]]
--[[ L["Unlink"] = "Unlink"--]] 
--[[Translation missing --]]
--[[ L[ [=[Unlink %s and %s?

Both keep their settings as they are now. They just stop changing together.]=] ] = [=[Unlink %s and %s?

Both keep their settings as they are now. They just stop changing together.]=]--]] 
L["Unlock"] = "Déverrouiller"
L["Unlock Frames"] = "Déverrouiller les cadres d'unités"
L["Unlock this layout's frames to drag them. Changes save to this layout."] = "Déverrouillez les cadres de cette mise en page pour les faire glisser. Les modifications s'enregistrent dans cette mise en page."
L["Unlock to Move"] = "Déverrouiller pour déplacer"
L["Unnamed"] = "Anonyme"
L["Unsupported Game Version"] = "Version de jeu non prise en charge"
--[[Translation missing --]]
--[[ L["Untick a class to stop watching its cooldowns."] = "Untick a class to stop watching its cooldowns."--]] 
--[[Translation missing --]]
--[[ L["Untick Always to choose conditions. Any ticked condition shows the frame."] = "Untick Always to choose conditions. Any ticked condition shows the frame."--]] 
L["Up"] = "En haut"
--[[Translation missing --]]
--[[ L["Update available"] = "Update available"--]] 
L["Updated %d macro(s)."] = "%d macro(s) mise(s) à jour."
--[[Translation missing --]]
--[[ L["Updates"] = "Updates"--]] 
L["Updates instantly, including in combat and Mythic+. Each tracked buff that is missing shows its own icon."] = "Se met à jour instantanément, y compris en combat et en Mythique+. Chaque amélioration suivie manquante affiche sa propre icône."
L["Usage: /df clearoverride <key|prefix|all>  (see /df debug overrides for keys)"] = "Utilisation : /df clearoverride <clé|préfixe|all>  (voir /df debug overrides pour les clés)"
L["Usage: /df clearoverride <key|prefix|all>  (see /df overrides for keys)"] = "Utilisation : /df clearoverride <clé|préfixe|all>  (voir /df overrides pour les clés)"
L["Use "] = "Utiliser "
L["Use"] = "Utiliser"
L["USE"] = "UTILISER"
L["Use %s"] = "Utiliser %s"
L["Use %s nicknames"] = "Utiliser les surnoms de %s"
L["Use /df debug overrides for the full list — active layout, or Edit one to inspect it."] = "Utilisez /df debug overrides pour la liste complète — mise en page active, ou modifiez-en une pour l'inspecter."
L["Use /df overrides for full details in chat"] = "Utilisez les remplacements /df pour tous les détails dans le chat"
L["Use /df overrides for the full list — active layout, or Edit one to inspect it."] = "Utilisez /df overrides pour la liste complète — mise en page active, ou modifiez-en une pour l'inspecter."
L["Use Class Color"] = "Utiliser la couleur de la classe"
L["Use Current (%s)"] = "Utiliser le courant (%s)"
L["Use Current Value"] = "Utiliser la valeur actuelle"
L["Use Custom Colors"] = "Utiliser des couleurs personnalisées"
L["Use Custom Pip Color"] = "Utiliser une couleur des points de ressources personnalisée"
L["Use DandersFrames"] = "Utiliser DandersFrames"
L["Use DF Color Picker"] = "Utiliser le sélecteur de couleurs de DF"
L["Use DF Color Picker for All Addons"] = "Utilisez le sélecteur de couleurs de DF pour tous les modules complémentaires"
L["Use Existing"] = "Utiliser l'existant"
L["Use FrameSort Addon"] = "Utiliser le module complémentaire FrameSort"
L["Use Group-Based Layout"] = "Utiliser la mise en page basée sur un groupe"
L["Use In-Combat Fade In Instances"] = "Utiliser le fondu de combat en instance"
L["Use recommended defaults"] = "Utiliser les valeurs par défaut recommandées"
L["Use Role Color"] = "Utiliser la couleur de rôle"
L["Use Seconds Instead of Percent"] = "Utilisez des secondes au lieu du pourcentage"
L["Use the + button above to add your first element."] = "Utilisez le bouton + ci-dessus pour ajouter votre premier élément."
--[[Translation missing --]]
--[[ L["Use the reset button to go back to your global value."] = "Use the reset button to go back to your global value."--]] 
L["Used by: %s"] = "Utilisé par : %s"
L["Uses a single border per frame. Highest priority wins."] = "Utilise une seule bordure par image. La priorité la plus élevée gagne."
L["Uses cast tracking to identify spells WoW marks as secret. Only tracks your own casts."] = "Utilise le suivi de lancement pour identifier les sorts que WoW marque comme secrets. Ne suit que vos propres lancers."
L["Uses party frame settings/position"] = "Utilise les paramètres/position du cadre de groupe"
L["Using highest duration trigger"] = "Utilisation du déclencheur de durée la plus élevée"
L["Using lowest duration trigger"] = "Utilisation du déclencheur de durée la plus basse"
L["Using spec default"] = "Utilisation des spécifications par défaut"
L["Utility"] = "Utilitaire"
L["v%s loaded. %s/df%s for settings, %s/df help%s for commands."] = "v%s chargé. %s/df%s pour les paramètres, %s/df help%s pour les commandes."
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
L["Waiting for this player to accept the resurrection."] = "En attente que ce joueur accepte la résurrection."
L["Warlock"] = "Sorcier"
L["Warn About Untrackable Duplicates"] = "Avertir des doublons non traçables"
L["Warning"] = "Avertissement"
L["Warning Ping"] = "Ping d'avertissement"
L["Warning Sign"] = "Panneau d'avertissement"
L["WARNING: This will permanently overwrite settings in your '"] = "AVERTISSEMENT : ceci écrasera définitivement les paramètres de votre « "
L["Warnings + Errors"] = "Avertissements + erreurs"
L["Warrior"] = "Guerrier"
L["Watches whichever raid buff your own class provides, and follows you when you change character. Turn it off to pick the buffs to watch by hand below."] = "Surveille l'amélioration de raid fournie par votre propre classe, et vous suit lorsque vous changez de personnage. Désactivez pour choisir manuellement les améliorations à surveiller ci-dessous."
L["Weight"] = "Poids"
--[[Translation missing --]]
--[[ L[ [=[What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.

Default: all groups stay centred together, so they shift sideways as the raid fills up.

Fixed: the first groups stay put, and extra groups appear to one side of them.]=] ] = [=[What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.

Default: all groups stay centred together, so they shift sideways as the raid fills up.

Fixed: the first groups stay put, and extra groups appear to one side of them.]=]--]] 
L[ [=[What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.

Default: all groups stay centred together, so they shift sideways as the raid fills up.

Fixed: the first groups stay put, and extra groups appear to one side of them.]=] ] = "Ce qui se passe lorsque vos groupes s’étendent sur plusieurs lignes. Nécessite que « Ancrage des groupes » soit défini sur une position centrale. Par défaut : tous les groupes restent centrés ensemble et se décalent latéralement au fur et à mesure que le raid se remplit. Fixe : les premiers groupes restent en place et les groupes supplémentaires apparaissent sur l’un de leurs côtés."
L["What should '%s' do with this setting?"] = "Que doit faire « %s » avec ce paramètre ?"
--[[Translation missing --]]
--[[ L["What the tooltip attaches to. Aura tooltips are drawn by the game and can only attach to the icon or follow the cursor."] = "What the tooltip attaches to. Aura tooltips are drawn by the game and can only attach to the icon or follow the cursor."--]] 
L["What the tooltip attaches to. Game Default hands it back to Blizzard's own placement; Cursor follows the mouse; Unit Frame pins it to the frame you are hovering."] = "Ce à quoi l'infobulle s'attache. Par défaut du jeu la remet au placement propre de Blizzard ; Curseur suit la souris ; Cadre d'unité l'épingle au cadre survolé."
L["What to Export"] = "Quoi exporter"
L["What to Import"] = "Quoi importer"
--[[Translation missing --]]
--[[ L["What's new in %s"] = "What's new in %s"--]] 
L["When \"%s\" selected:"] = "Lorsque « %s » est sélectionné :"
--[[Translation missing --]]
--[[ L["When a group shows all of a category, groups further down the list leave it out. A group that narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras) does not, so its debuffs can also appear in later groups. Turn off to let every matching group show them."] = "When a group shows all of a category, groups further down the list leave it out. A group that narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras) does not, so its debuffs can also appear in later groups. Turn off to let every matching group show them."--]] 
L["When auto-detect is OFF, select which raid buffs to monitor manually."] = "Lorsque la détection automatique est désactivée, sélectionnez les buffs de raid à surveiller manuellement."
L["When disabled: Click spell to open Binding Editor."] = "Lorsqu'il est désactivé : cliquez sur le sort pour ouvrir l'éditeur de liaison."
L["When enabled, a new profile will be automatically"] = "Lorsqu'il est activé, un nouveau profil sera automatiquement"
--[[Translation missing --]]
--[[ L["When enabled, a spark at the end of the health bar shows when incoming heals would overheal."] = "When enabled, a spark at the end of the health bar shows when incoming heals would overheal."--]] 
L["When enabled, all pips use a single custom color instead of the class-specific default."] = "Lorsqu'ils sont activés, tous les points de ressources utilisent une seule couleur personnalisée au lieu de la couleur par défaut spécifique à la classe."
L["When enabled, all role icons are shown outside of combat. The filters below only apply during combat."] = "Lorsqu'elle est activée, toutes les icônes de rôle sont affichées en dehors du combat. Les filtres ci-dessous ne s'appliquent que pendant le combat."
L["When enabled, click-casting a spell on a frame also makes that unit your target. Individual bindings can override this in the binding editor."] = "Lorsqu'il est activé, le sort au clic sur un cadre fait également de cette unité votre cible. Les raccourcis individuels peuvent remplacer ceci dans l'éditeur de liaison."
L["When enabled, click-casting bindings will be"] = "Lorsqu'elles sont activées, les liaisons de diffusion par clic seront"
L["When enabled, click-casting bindings will be temporarily disabled while you are in a flying state."] = "Lorsqu'il est activé, les raccourcis de sort au clic seront temporairement désactivés en état de vol."
L["When enabled, click-casting bindings will be temporarily disabled while you are mounted or in druid flight form."] = "Lorsqu'il est activé, les raccourcis de sort au clic seront temporairement désactivés en monture ou en forme de vol de druide."
L["When enabled, Masque skins aura icons and borders. DF border settings will be disabled."] = "Lorsqu'il est activé, Masque skins aura des icônes et des bordures. Les paramètres de bordure DF seront désactivés."
L["When enabled, shows incoming heals even if they would overheal."] = "Lorsqu'il est activé, affiche les soins entrants même s'ils risquent d'être excédentaires."
L["When enabled, the group you are in will always be displayed first."] = "Lorsqu'il est activé, le groupe dans lequel vous appartenez sera toujours affiché en premier."
L["When enabled: Click spell, press key to bind instantly."] = "Lorsqu'il est activé : cliquez sur un sort, puis appuyer sur une touche pour le mettre en raccourci instantanément."
--[[Translation missing --]]
--[[ L["When it shows."] = "When it shows."--]] 
--[[Translation missing --]]
--[[ L["When My Buffs in the Aura Designer tracks a buff, your casts and other players' casts are limited separately, so up to %d buffs can show at once."] = "When My Buffs in the Aura Designer tracks a buff, your casts and other players' casts are limited separately, so up to %d buffs can show at once."--]] 
L["when switching to this spec"] = "lors du passage à cette spécialisation"
--[[Translation missing --]]
--[[ L["When the frame shows (combat, group, target)."] = "When the frame shows (combat, group, target)."--]] 
L["When this tooltip appears while you are in combat, independently of the out-of-combat setting. Set this to Never and no key will reveal it mid-fight. Press or release a Hold key while already hovering and the tooltip follows immediately."] = "Quand cette infobulle apparaît pendant un combat, indépendamment du réglage hors combat. Sélectionnez « Jamais » pour qu’aucune touche ne puisse l’afficher en plein combat. Appuyez sur une touche de maintien ou relâchez-la alors que la souris survole déjà le cadre, et l’infobulle s’actualisera immédiatement."
L["When this tooltip appears while you are out of combat. Always shows it on hover; a Hold option requires that key; Never suppresses it."] = "Quand cette infobulle apparaît lorsque vous êtes hors combat. « Toujours » l’affiche au survol ; l’option « Maintenir » nécessite d’appuyer sur la touche correspondante ; « Jamais » la masque."
L["When using any spell binding on a dead target,"] = "Lors de l'utilisation de tout raccourci de sort sur une cible morte,"
L["When you enter matching content, the layout's overrides are applied on top of your global settings. If no layout matches, global settings are used as-is."] = "Lorsque vous saisissez un contenu correspondant, les remplacements de la mise en page sont appliqués en plus de vos paramètres globaux. Si aucune disposition ne correspond, les paramètres globaux sont utilisés tels quels."
--[[Translation missing --]]
--[[ L["Where incoming heals sit on the bar."] = "Where incoming heals sit on the bar."--]] 
--[[Translation missing --]]
--[[ L["Where it sits, offsets."] = "Where it sits, offsets."--]] 
--[[Translation missing --]]
--[[ L["Where its text and markers sit, left and right offsets."] = "Where its text and markers sit, left and right offsets."--]] 
--[[Translation missing --]]
--[[ L["Where the bar sits on the frame. Along a side (Placement), only the Anchor's part along that side counts, and only for a bar shorter than the side: left, centre or right on a top or bottom side; top, middle or bottom on a left or right side."] = "Where the bar sits on the frame. Along a side (Placement), only the Anchor's part along that side counts, and only for a bar shorter than the side: left, centre or right on a top or bottom side; top, middle or bottom on a left or right side."--]] 
L["Where the border colour comes from. Static uses the colour below; Class and Role read it from the unit, so the border tells you who you are looking at without reading the name."] = "D'où provient la couleur de la bordure. Statique utilise la couleur ci-dessous ; Classe et Rôle la lisent depuis l'unité, pour que la bordure vous indique qui vous regardez sans lire le nom."
L["Where the coloured wash sits on the frame. Full covers the whole bar; the edge options leave the middle clear so you can still read health and text underneath."] = "Où se situe le lavage de couleur sur le cadre. Plein couvre toute la barre ; les options de bord laissent le milieu dégagé pour que vous puissiez toujours lire la vie et le texte en dessous."
L["Where the dispel display sits against the other frame elements. Raise it to draw over absorbs and heal prediction, lower it to sit beneath them. Show On Current Health Only ignores this and always stays below them."] = "Où l'affichage de dissipation se situe par rapport aux autres éléments du cadre. Augmentez-le pour qu'il se dessine par-dessus les absorptions et la prédiction de soins, diminuez-le pour qu'il se place en dessous. Afficher uniquement sur les PV actuels ignore ceci et reste toujours en dessous."
--[[Translation missing --]]
--[[ L["Where the shield sits on the bar."] = "Where the shield sits on the bar."--]] 
--[[Translation missing --]]
--[[ L["Where the tooltip opens."] = "Where the tooltip opens."--]] 
--[[Translation missing --]]
--[[ L["Where things sit on the frame: which side, which corner, offsets, and which way icons grow."] = "Where things sit on the frame: which side, which corner, offsets, and which way icons grow."--]] 
L["Where this applies"] = "Où ceci s'applique"
--[[Translation missing --]]
--[[ L["WHERE?"] = "WHERE?"--]] 
--[[Translation missing --]]
--[[ L["whether click-casting is on, and the settings every click-casting profile shares"] = "whether click-casting is on, and the settings every click-casting profile shares"--]] 
--[[Translation missing --]]
--[[ L["whether Party and Raid are on, settings on the Global page, and designer presets saved under other names"] = "whether Party and Raid are on, settings on the Global page, and designer presets saved under other names"--]] 
--[[Translation missing --]]
--[[ L["whether Unit Frames is on, and text templates under other names"] = "whether Unit Frames is on, and text templates under other names"--]] 
L["Which audio channel alert sounds play on. Master keeps alerts audible even with Sound Effects or Music muted."] = "Sur quel canal audio les sons d'alerte sont joués. Principal garde les alertes audibles même avec les effets sonores ou la musique coupés."
L["Which aura data source would you like to use?"] = "Quelle source de données d’aura souhaitez-vous utiliser ?"
--[[Translation missing --]]
--[[ L["WHICH AURA?"] = "WHICH AURA?"--]] 
--[[Translation missing --]]
--[[ L["Which buffs show (Player shows yours, Target shows all)."] = "Which buffs show (Player shows yours, Target shows all)."--]] 
L["Which corner of the frame area the groups start from, and which way they fill. The area is always sized for all eight groups, so the unused space falls on the opposite side."] = "Le coin de la zone des cadres à partir duquel les groupes commencent, ainsi que la direction dans laquelle ils se remplissent. La zone est toujours dimensionnée pour les huit groupes, de sorte que l’espace inutilisé se retrouve du côté opposé."
--[[Translation missing --]]
--[[ L["Which debuffs show (Target shows enemy debuffs)."] = "Which debuffs show (Target shows enemy debuffs)."--]] 
--[[Translation missing --]]
--[[ L["Which debuffs the Dispellable row means."] = "Which debuffs the Dispellable row means."--]] 
--[[Translation missing --]]
--[[ L["Which edge it sits on, offsets."] = "Which edge it sits on, offsets."--]] 
L["Which end of a group its players fill from. A group with fewer than five players leaves its empty space at the opposite end."] = "L’extrémité du groupe à partir de laquelle ses joueurs sont placés. Un groupe de moins de cinq joueurs laisse son espace vide à l’extrémité opposée."
L["Which filters a display uses is per mode, so Party and Raid keep separate choices. A custom filter's spells are shared by every profile on the account."] = "Les filtres utilisés par un affichage sont propres à chaque mode, donc groupe et raid conservent des choix séparés. Les sorts d'un filtre personnalisé sont partagés par tous les profils du compte."
L["Which filters a display uses is per mode, so Party and Raid keep separate choices. What a filter CONTAINS is not per mode: editing its spells changes both."] = "Les filtres utilisés par un affichage sont propres à chaque mode, donc groupe et raid conservent des choix séparés. Ce qu'un filtre CONTIENT n'est pas propre à un mode : modifier ses sorts change les deux."
--[[Translation missing --]]
--[[ L["Which icon?"] = "Which icon?"--]] 
L["Which incoming heals the bar shows: all sources, only yours, or only from others."] = "Quels soins entrants la barre affiche : toutes les sources, uniquement les vôtres, ou uniquement ceux des autres."
--[[Translation missing --]]
--[[ L["WHICH KIND OF GROUP?"] = "WHICH KIND OF GROUP?"--]] 
L["Which part of the element the text is pinned to. Offset X and Y then nudge it from there."] = "À quelle partie de l'élément le texte est épinglé. Décalage X et Y le déplace ensuite légèrement à partir de là."
--[[Translation missing --]]
--[[ L["Which point of the icon the tooltip hangs from. Under Cursor, it picks which side of the cursor the tooltip opens on."] = "Which point of the icon the tooltip hangs from. Under Cursor, it picks which side of the cursor the tooltip opens on."--]] 
L["Which point of the thing above the tooltip hangs from. Greyed out under Game Default, because Blizzard is placing it."] = "À quel point de l'élément au-dessus l'infobulle est suspendue. Grisé sous Par défaut du jeu, car c'est Blizzard qui la place."
--[[Translation missing --]]
--[[ L["Which side each text sits on. Mirrored text is flipped when drawn; the Text Designer template itself is not changed."] = "Which side each text sits on. Mirrored text is flipped when drawn; the Text Designer template itself is not changed."--]] 
--[[Translation missing --]]
--[[ L["Which side of the frame it is on, offsets."] = "Which side of the frame it is on, offsets."--]] 
L["Which side of your party or raid frames the whole pet block sits on. Use the offsets below to nudge it from there."] = "De quel côté de vos cadres de groupe ou de raid se situe tout le bloc de familiers. Utilisez les décalages ci-dessous pour l'ajuster à partir de là."
L["While editing, each setting shows its override status:"] = "Lors de l'édition, chaque paramètre affiche son état de remplacement :"
L["While in a raid group you can only edit the active layout. Leave the raid group to edit other layouts."] = "En groupe de raid, vous ne pouvez modifier que la mise en page active. Quittez le groupe de raid pour modifier d'autres mises en page."
L["White"] = "Blanc"
L["Whitelist buffs take priority for the expiring indicator."] = "Les buffs de la liste blanche sont prioritaires pour l’indicateur d’expiration."
L["WHITELISTED"] = "SUR LISTE BLANCHE"
--[[Translation missing --]]
--[[ L["Who Cast It"] = "Who Cast It"--]] 
--[[Translation missing --]]
--[[ L["Who is worth casting Power Infusion on, and how that shows on the frame."] = "Who is worth casting Power Infusion on, and how that shows on the frame."--]] 
L["Whole Alpha Pulse"] = "Pouls alpha entier"
L["Width"] = "Largeur"
L["Width / Length"] = "Largeur / Longueur"
--[[Translation missing --]]
--[[ L["Width, height, scale and frame fading."] = "Width, height, scale and frame fading."--]] 
--[[Translation missing --]]
--[[ L["Width, height, scale, spacing and border follow your Party or Raid frames — choose which below. Change any of them to override it for these frames; use the reset button beside an overridden setting to revert it. Auras are not affected: they come from the Aura Designer Template below, or from the group you are in when it is left on Inherit."] = "Width, height, scale, spacing and border follow your Party or Raid frames — choose which below. Change any of them to override it for these frames; use the reset button beside an overridden setting to revert it. Auras are not affected: they come from the Aura Designer Template below, or from the group you are in when it is left on Inherit."--]] 
L["Will auto-create on switch"] = "Créera automatiquement lors du changement"
L["Will replace existing Mythic layout"] = "Remplacera la mise en page Mythic existante"
L["Wipe"] = "Balayage"
L["Wizard"] = "Assistant"
L["Wizard '%s' saved!"] = "Assistant « %s » enregistré !"
L["Wizard Builder"] = "Générateur d'assistants"
L["Wizard Details"] = "Détails de l'assistant"
L["Wizard Name:"] = "Nom de l'assistant :"
L["Works when hovering frames. Action bars work when not hovering."] = "Fonctionne lors du survol des cadres d'unités. Les barres d'action fonctionnent lorsqu'elles ne sont pas en survol."
L["World bosses, outdoor raids (1-40)"] = "Boss mondiaux, raids extérieurs (1-40)"
L[ [=[Would you like to keep standard buff icons alongside
Aura Designer, or let it fully replace them?]=] ] = [=[Souhaitez-vous conserver les icônes d'amélioration standard avec ceux du
Concepteur d'auras, ou le laisser les remplacer complètement ?]=]
L[ [=[Would you like to keep standard buff icons alongside
Aura Designer, or let it fully replace them?]=] ] = [=[Souhaitez-vous conserver les icônes d'amélioration standard avec ceux du
Concepteur d'auras, ou le laisser les remplacer complètement ?]=]
L["Would you like to set up your aura filters?"] = "Souhaitez-vous configurer vos filtres d’aura ?"
L["WoW 12.0.5 removed addon access to Blizzard's party-frame aura data. The Blizzard source is no longer available; DandersFrames has switched to Direct API automatically."] = "WoW 12.0.5 a retiré l'accès des addons aux données d'auras des cadres de groupe de Blizzard. La source Blizzard n'est plus disponible ; DandersFrames est automatiquement passé à l'API directe."
L["Wrap"] = "Inclusion"
L["Wrap Spacing"] = "Espacement lors du retour à la ligne"
L["X Color"] = "X Couleur"
L["X Mark"] = "Marque X"
L["X Position"] = "Position X"
L["X Size"] = "Taille X"
L["Y Position"] = "Position Y"
L["Yellow"] = "Jaune"
L["Yellow=high, Orange=highest, Red=tanking."] = "Jaune = élevé, Orange = le plus élevé, Rouge = tank."
L["Yes"] = "Oui"
L["Yes, set it up"] = "Oui, configure-le"
L["You already have a filter with that name. Name the imported filter:"] = "Vous avez déjà un filtre avec ce nom. Nommez le filtre importé :"
L["You already have a filter with these spells: \"%s\". Import a separate copy anyway?"] = "Vous avez déjà un filtre avec ces sorts : « %s ». Importer quand même une copie séparée ?"
L["You are not in a guild."] = "Vous n'êtes pas dans une guilde."
L["You can enable or disable the spells shown, but not add new ones. Create a custom filter to add your own."] = "Vous pouvez activer ou désactiver les sorts affichés, mais pas en ajouter de nouveaux. Créez un filtre personnalisé pour ajouter les vôtres."
L["You can re-enable this warning by typing: /df debug cc resetconflict"] = "Vous pouvez réactiver cet avertissement en tapant : /df debug cc resetconflict"
L["Your bindings were copied to this new profile. You can customize it in the Profiles tab."] = "Vos raccourcis ont été copiés vers ce nouveau profil. Vous pouvez le personnaliser dans l'onglet Profils."
--[[Translation missing --]]
--[[ L["Your click-casting bindings came from retail. They have been put aside because spells and ranks differ on WoW Forever, and come back if you use them on retail again."] = "Your click-casting bindings came from retail. They have been put aside because spells and ranks differ on WoW Forever, and come back if you use them on retail again."--]] 
--[[Translation missing --]]
--[[ L["Your click-casting bindings came from WoW Forever. They have been put aside because spells differ on retail, and come back if you use them on WoW Forever again."] = "Your click-casting bindings came from WoW Forever. They have been put aside because spells differ on retail, and come back if you use them on WoW Forever again."--]] 
--[[Translation missing --]]
--[[ L["Your modules"] = "Your modules"--]] 
L["Your nickname (broadcast)"] = "Votre surnom (diffusion)"
L["YOUR PROFILES"] = "VOS PROFILS"
L["Your UI Scale is already pixel-perfect for this resolution."] = "Votre échelle d'interface est déjà parfaitement nette pour cette résolution."
--[[Translation missing --]]
--[[ L["You're using %s. Running both may show two sets of frames, so turn one off."] = "You're using %s. Running both may show two sets of frames, so turn one off."--]] 
L["Z to A"] = "Z à A"
L["Zoom Icon"] = "Zoom de l’icône"

