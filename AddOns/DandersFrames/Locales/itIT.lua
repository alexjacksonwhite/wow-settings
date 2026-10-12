-- Populate DF_AllLocales["itIT"] so Core.lua's ADDON_LOADED handler
-- can apply this locale's translations as an overlay if the user's
-- languageOverride selects it. No AceLocale interaction here — the
-- overlay step happens once the SavedVariable is actually populated,
-- which is only guaranteed at ADDON_LOADED time (not file-scope).
DF_AllLocales = DF_AllLocales or {}
DF_AllLocales.itIT = {}
local L = DF_AllLocales.itIT
L["    Show Frame Glow"] = "    Mostra bagliore del riquadro"
L["    Show ZZZ Icon"] = "    Mostra icona ZZZ"
L["— (shared across specs)"] = "— (condiviso tra le specializzazioni)"
L["— click to edit"] = "— clicca per modificare"
L[" filter"] = "filtro"
L[" filters"] = "filtri"
L[" indicator"] = " indicatore"
L[" indicators"] = " indicatori"
L["⚠ Note: Click-through icons will not show tooltips."] = "⚠ Nota: Le icone con passaggio clic non mostreranno le descrizioni."
L["' profile."] = "’ profilo."
L[" then "] = " poi "
L["\"%s\" will be overwritten."] = "\"%s\" verrà sovrascritto."
L["%"] = "%"
L["%d - %d players"] = "%d - %d giocatori"
L["%d binds"] = "%d assegnazioni"
L["%d blacklisted"] = "%d nella lista nera"
L["%d filters"] = "%d filtri"
L["%d of %d IDs"] = "%d di %d ID"
L["%d of %d tracked"] = "%d di %d tracciati"
L["%d overridden"] = "%d sostituite"
L["%d override"] = "%d sostituzione"
L["%d overrides"] = "%d sostituzioni"
L["%d players"] = "%d giocatori"
L["%d received"] = "%d ricevuti"
L["%d rules"] = "%d regole"
L["%d spells"] = "%d incantesimi"
L["%d%% and above"] = "%d%% e oltre"
L["%d-%d players"] = "%d-%d giocatori"
L["%d-%d%%"] = "%d-%d%%"
L["%d-%ds"] = "%d-%ds"
L["%ds and above"] = "%ds e oltre"
L["%s - Position"] = "%s - Posizione"
L["%s (%s only)"] = "%s (solo %s)"
L["%s (%s)"] = "%s (%s)"
L["%s (Copy)"] = "%s (Copia)"
L["%s (currently %s)"] = "%s (attualmente %s)"
L[ [=[%s are lists of auras. You build them on this page; each display then picks the ones it wants, on its own page:

%s
%s
%s — inside a filter group

%s work differently: those categories are Blizzard's, they are fixed, and you pick them on the Debuff Bar page. Aura Designer debuff groups use the same categories.

Editing a filter changes it everywhere it is used.]=] ] = [=[%s sono elenchi di aure. Le costruisci in questa pagina; ogni visualizzazione sceglie poi quelle che vuole, nella propria pagina: 

%s
%s
%s — all’interno di un gruppo di filtri 

%s funzionano diversamente: quelle categorie sono di Blizzard, sono fisse, e le scegli nella pagina Barra penalità. I gruppi di penalità di Progettazione aure usano le stesse categorie. 

Modificare un filtro lo cambia ovunque venga usato.]=]
L[ [=[%s are lists of auras. You build them on this page; each display then picks the ones it wants, on its own page:

%s
%s
%s — inside a filter group

%s work differently: those categories are Blizzard's, they are fixed, and you pick them on the Debuff Bar page. Aura Designer debuff groups use the same categories.

Editing a filter changes it everywhere it is used.]=] ] = [=[%s sono elenchi di aure. Le costruisci in questa pagina; ogni visualizzazione sceglie poi quelle che vuole, nella propria pagina: 

%s
%s
%s — all’interno di un gruppo di filtri 

%s funzionano diversamente: quelle categorie sono di Blizzard, sono fisse, e le scegli nella pagina Barra penalità. I gruppi di penalità di Progettazione aure usano le stesse categorie. 

Modificare un filtro lo cambia ovunque venga usato.]=]
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = [=[%s rilevato.

Quale addon per il lancio al clic desideri utilizzare?]=]
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = [=[%s rilevato.

Quale addon per il lancio al clic desideri utilizzare?]=]
L["%s or %s"] = "%s o %s"
L["%s settings reset to defaults."] = "Impostazioni di %s ripristinate ai valori predefiniti."
L["%sGlobal: 80%s %s— Setting matches global, no override stored%s"] = "%sGlobale: 80%s %s— L'impostazione corrisponde al globale, nessuna sostituzione salvata%s"
L["%sModified%s %s— Setting differs from global. Click%s %sreset%s %sto revert.%s"] = "%sModificato%s %s— L'impostazione differisce dal globale. Clicca%s %sripristina%s %sper annullare.%s"
L["(%d found)"] = "(%d trovati)"
L["(click header to edit)"] = "(clicca sull’intestazione per modificare)"
L["(Empty)"] = "(Vuoto)"
L["(Global: %s)"] = "(Globale: %s)"
L["(missing)"] = "(mancante)"
L["(none)"] = "(nessuno)"
L["(offline)"] = "(offline)"
L["(skipped)"] = "(saltato)"
L["..."] = "..."
L[ [=['?

This will copy your current settings, then apply the selected import categories on top.]=] ] = [=[’? 

Questo copierà le tue impostazioni attuali, poi applicherà sopra le categorie di importazione selezionate.]=]
L[ [=['?

This will copy your current settings, then apply the selected import categories on top.]=] ] = [=[’? 

Questo copierà le tue impostazioni attuali, poi applicherà sopra le categorie di importazione selezionate.]=]
L["[Char]"] = "[PG]"
L["[Cus]"] = "[Pers]"
L["[Gen]"] = "[Gen]"
L["[Linked]"] = "[Collegato]"
L["[Override]"] = "[Sostituzione]"
L["[Party]"] = "[Gruppo]"
L["[Raid]"] = "[Incursione]"
L["[Unassigned]"] = "[Non assegnato]"
L["+ Add"] = "+ Aggiungi"
L["+ Add aura"] = "+ Aggiungi aure"
L["+ Add Indicator"] = "+ Aggiungi indicatore"
L["+ Add Layout"] = "+ Aggiungi disposizione"
L["+ Add Option"] = "+ Aggiungi opzione"
L["+ Add Step"] = "+ Aggiungi passaggio"
L["+ Add Trigger"] = "+ Aggiungi attivatore"
L["+ Create Group"] = "+ Crea gruppo"
L["+ Drop Item"] = "+ Trascina oggetto"
L["+ Import Filter"] = "+ Importa filtro"
L["+ New"] = "+ Nuovo"
L["+ New Buff Filter"] = "+ Nuovo filtro benefici"
L["+ New Wizard"] = "+ Nuova procedura guidata"
L["+%d triggers"] = "+%d attivatori"
L[ [=[• Having trouble seeing certain buffs or debuffs?
• This wizard helps you pick the right aura settings]=] ] = [=[• Hai difficoltà a visualizzare determinati benefici o penalità? 
• Questa procedura guidata ti aiuta a scegliere le impostazioni delle aure più adatte.]=]
L[ [=[• Having trouble seeing certain buffs or debuffs?
• This wizard helps you pick the right aura settings]=] ] = [=[• Hai difficoltà a visualizzare determinati benefici o penalità? 
• Questa procedura guidata ti aiuta a scegliere le impostazioni delle aure più adatte.]=]
L[ [=[• Name Text
• Health Text
• Status Text (Dead/Offline)
• Buff Stack & Duration
• Debuff Stack & Duration
• Pet Frame Text
• Targeted Spell Duration
• Defensive Icon Duration
• Status Icon Text (Res, Summon, etc.)
• Group Labels (Raid)]=] ] = [=[• Testo del nome 
• Testo della salute
• Testo di stato (morto/offline)
• Accumulo e durata dei benefici
• Accumulo e durata delle penalità
• Testo del riquadro del famiglio
• Durata degli incantesimi mirati
• Durata dell’icona difensiva
• Testo dell’icona di stato (resurrezione, evocazione, ecc.)
• Etichette di gruppo (incursione)]=]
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
• Pinned Frames]=] ] = [=[• Testo del nome
• Testo della salute
• Testo di stato (morto/offline)
• Accumulo e durata dei benefici
• Accumulo e durata delle penalità
• Testo del riquadro del famiglio
• Durata degli incantesimi mirati
• Durata dell’icona difensiva
• Testo dell’icona di stato (resurrezione, evocazione, ecc.)
• Etichette di gruppo (incursione)
• Elenco mirato
• Incantesimo mirato personale
• Indicatori di progettazione aure
• Riquadri fissati]=]
L[ [=[• Name Text
• Health Text
• Status Text (Dead/Offline)
• Buff Stack & Duration
• Debuff Stack & Duration
• Pet Frame Text
• Targeted Spell Duration
• Defensive Icon Duration
• Status Icon Text (Res, Summon, etc.)
• Group Labels (Raid)]=] ] = [=[• Testo del nome 
• Testo della salute
• Testo di stato (morto/offline)
• Accumulo e durata dei benefici
• Accumulo e durata delle penalità
• Testo del riquadro del famiglio
• Durata degli incantesimi mirati
• Durata dell’icona difensiva
• Testo dell’icona di stato (resurrezione, evocazione, ecc.)
• Etichette di gruppo (incursione)]=]
L[ [=[• Recommended defaults work well for most players
• Manual lets you fine-tune every filter option]=] ] = [=[• I valori predefiniti consigliati funzionano bene per la maggior parte dei giocatori 
• La modalità manuale ti permette di ottimizzare ogni opzione di filtro]=]
L[ [=[• Recommended defaults work well for most players
• Manual lets you fine-tune every filter option]=] ] = [=[• I valori predefiniti consigliati funzionano bene per la maggior parte dei giocatori
• La modalità manuale ti permette di ottimizzare ogni opzione di filtro]=]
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
• Pinned Frames]=] ] = [=[• Progettazione testo (nome, salute, stato e testo personalizzato)
• Accumulo e durata dei benefici
• Accumulo e durata delle penalità
• Testo del riquadro del famiglio
• Durata degli incantesimi mirati
• Durata dell’icona difensiva
• Testo di tutte le icone (resurrezione, evocazione, ecc.)
• Etichette di gruppo (incursione)
• Elenco mirato
• Incantesimo mirato personale
• Indicatori di progettazione aure
• Riquadri fissati]=]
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
• Pinned Frames]=] ] = [=[• Progettazione testo (nome, salute, stato e testo personalizzato)
• Accumulo e durata dei benefici
• Accumulo e durata delle penalità
• Testo del riquadro del famiglio
• Durata degli incantesimi mirati
• Durata dell’icona difensiva
• Testo di tutte le icone (resurrezione, evocazione, ecc.)
• Etichette di gruppo (incursione)
• Elenco mirato
• Incantesimo mirato personale
• Indicatori di progettazione aure
• Riquadri fissati]=]
L["0=Auto, Higher=On top of more elements"] = "0=Auto, Più alto=Sopra più elementi"
L["1"] = "1"
L["1 = High"] = "1 = Alto"
L["1 filter"] = "1 filtro"
L["1 received"] = "1 ricevuto"
L["1 rule"] = "1 regola"
L["1. Open ElvUI config with %s/ec%s"] = "1. Apri la configurazione di ElvUI con %s/ec%s"
L["10 = Low"] = "10 = Basso"
L["12.1 AuraContainer factory (build, filters, capability gate)"] = "Fabbrica AuraContainer 12.1 (build, filtri, controllo capacità)"
L["2. Go to %sUnitFrames%s (left sidebar)"] = "2. Vai a %sRiquadri Unità%s (barra laterale sinistra)"
L["20 (Fixed)"] = "20 (Fisso)"
L["20 players (fixed)"] = "20 giocatori (fisso)"
L["25 icons from Google Material Symbols (Apache 2.0)"] = "25 icone da Google Material Symbols (Apache 2.0)"
L["3. Click %sGeneral%s at the top"] = "3. Clicca %sGenerale%s in alto"
L["4. Scroll down to %sDisabled Blizzard Frames%s"] = "4. Scorri verso il basso fino a %sRiquadri Blizzard Disabilitati%s"
L["5. Under %sGroup Units%s, uncheck %sParty%s and %sRaid%s"] = "5. In %sUnità Gruppo%s, deseleziona %sGruppo%s e %sIncursione%s"
L["6. Click the reload button when prompted"] = "6. Clicca sul pulsante di ricarica quando richiesto"
L["A bar that drains as it expires"] = "Una barra che si svuota man mano che scade"
L["A condition group is empty and is being ignored."] = "Un gruppo di condizioni è vuoto e viene ignorato."
L[ [=[A few things to know:

- Party only — raid frames aren't supported.

- If two members share the same class, role, race and sex, they can't be told apart and won't show an icon (you'll be warned by name).

- This relies on Blizzard behaviour that isn't officially supported. Blizzard could change it at any time — if they do, the feature simply stops working and there's no fix. There's no guarantee it stays.]=] ] = [=[Alcune cose da sapere:
 
- Solo gruppo — i riquadri incursione non sono supportati.
 
- Se due membri condividono la stessa classe, ruolo, razza e sesso, non possono essere distinti e non mostreranno un’icona (riceverai un avviso con il nome).
 
- Questa funzionalità si basa su un comportamento di Blizzard che non è ufficialmente supportato. Blizzard potrebbe modificarlo in qualsiasi momento — se lo facesse, la funzionalità smetterebbe semplicemente di funzionare e non ci sarebbe alcuna soluzione. Non c’è garanzia che rimanga disponibile.]=]
L["A layout with this name already exists in %s"] = "Esiste già una disposizione con questo nome in %s"
L["A newer version is available (%s). Get it on CurseForge."] = "È disponibile una versione più recente (%s). Scaricala su CurseForge."
L["A page in this category has an overridden setting."] = "Una pagina di questa categoria ha un’impostazione sostituita."
L["a placed indicator to remove it from the frame"] = "un indicatore posizionato per rimuoverlo dal riquadro"
L["a placed indicator to reposition it on the frame"] = "un indicatore posizionato per riposizionarlo sul riquadro"
L["A profile with this name already exists"] = "Esiste già un profilo con questo nome"
L["A resurrection is being cast on this player."] = "Una resurrezione è in corso di lancio su questo giocatore."
L["A row of icons that arranges itself as auras come and go."] = "Una fila di icone che si dispone da sola man mano che le aure compaiono e scompaiono."
L["A short guide to filters and the displays that use them."] = "Una breve guida ai filtri e alle visualizzazioni che li usano."
L["A small coloured square"] = "Un piccolo quadrato colorato"
L["A small marker on the corner of the icon. It survives being shrunk better than a colour change, and it does not compete with the dispel border."] = "Un piccolo indicatore sull’angolo dell’icona. Resiste meglio di un cambio di colore quando l’icona viene rimpicciolita e non entra in conflitto con il bordo di dissoluzione."
L["A to Z"] = "Dalla A alla Z"
L[ [=[A WoW API change prevents addons from detecting which party or raid member an enemy is targeting. Group-frame Targeted Spells can no longer function and has been disabled.

The Personal Targeted Spells display still works and will warn you about casts targeting you.]=] ] = [=[Una modifica dell’API di WoW impedisce agli addon di rilevare quale membro del gruppo o dell’incursione un nemico sta prendendo di mira. Gli incantesimi mirati a livello di gruppo non possono più funzionare e sono stati disattivati.
 
La visualizzazione degli incantesimi mirati personali continua a funzionare e ti avviserà dei lanci che ti prendono di mira.]=]
L["Abbreviate"] = "Abbrevia"
L["Abbreviate (K/M)"] = "Abbrevia (K/M)"
L["Above Health Bar"] = "Sopra la barra della salute"
L["Above Owner"] = "Sopra il proprietario"
L["Above Party"] = "Sopra il gruppo"
L["Above Raid"] = "Sopra l'incursione"
L["Absorb Amount"] = "Quantità di assorbimento"
L["Absorb Shield"] = "Scudo assorbimento"
L["Absorbs"] = "Assorbimenti"
L["Accept from"] = "Accetta da"
L["Accepted Text"] = "Testo accettato"
L["Actions"] = "Azioni"
L["active"] = "attivo"
L["Active"] = "Attivo"
L["Active Bindings"] = "Assegnazioni attive"
L["Active Bindings (%d)"] = "Assegnazioni attive (%d)"
L["ACTIVE INDICATORS"] = "INDICATORI ATTIVI"
L["Active:"] = "Attivo:"
L["Actually, disable it"] = "Disabilitalo effettivamente"
L["Add"] = "Aggiungi"
L["Add #showtooltip"] = "Aggiungi #showtooltip"
L["Add /stopcasting"] = "Aggiungi /stopcasting"
L["ADD A DEBUFF GROUP"] = "AGGIUNGI UN GRUPPO DI PENALITÀ"
L["ADD A LAYOUT GROUP"] = "AGGIUNGI UN GRUPPO DI DISPOSIZIONE"
L["Add a nickname"] = "Aggiungi un soprannome"
L["ADD AN INDICATOR"] = "AGGIUNGI UN INDICATORE"
L["Add aura"] = "Aggiungi aura"
L["Add Color Stop"] = "Aggiungi tappa colore"
L["Add Filter"] = "Aggiungi filtro"
L["Add from"] = "Aggiungi da"
L["Add from Database"] = "Aggiungi dal database"
L["Add from:"] = "Aggiungi da:"
L["Add Group"] = "Aggiungi gruppo"
L["Add Item"] = "Aggiungi elemento"
L["Add Layout"] = "Aggiungi disposizione"
L["Add New Binding"] = "Aggiungi nuova assegnazione"
L["Add Nickname"] = "Aggiungi soprannome"
L["Add Offline Player"] = "Aggiungi giocatore offline"
L[ [=[Add players from the roster
or use quick add buttons]=] ] = [=[Aggiungi giocatori dall'elenco
o usa i pulsanti di 
aggiunta rapida]=]
L[ [=[Add players from the roster
or use quick add buttons]=] ] = [=[Aggiungi giocatori dall'elenco
o usa i pulsanti di 
aggiunta rapida]=]
L["Add Text Element"] = "Aggiungi elemento di testo"
L["Add Trigger"] = "Aggiungi attivatore"
L["Added"] = "Aggiunto"
L["Added #%d as an unknown spell ID — name and icon will show if the ID is valid."] = "Aggiunto #%d come ID incantesimo sconosciuto: nome e icona verranno mostrati se l’ID è valido."
L["Added %s."] = "Aggiunto %s."
L["Additive (ADD)"] = "Additivo (ADD)"
L["Addon Language"] = "Lingua dell’addon"
L["Addon nicknames conflict"] = "Conflitto soprannomi addon"
L["Adjust For Frame Border"] = "Adatta al bordo del riquadro"
L["ADVANCED"] = "AVANZATE"
L["Advanced"] = "Avanzate"
L["Affected Elements"] = "Elementi coinvolti"
L["AFK"] = "Assente"
L["AFK Icon"] = "Icona assente"
L["Aggro"] = "Minaccia"
L["AGGRO"] = "MINACCIA"
L["Aggro Flag"] = "Contrassegno di minaccia"
L["Aggro Highlight"] = "Evidenziazione minaccia"
L["Aggro Settings"] = "Impostazioni minaccia"
L["Alert Below (%)"] = "Avviso sotto (%)"
L["Alert Below (seconds)"] = "Avviso sotto (secondi)"
L["Alert if anyone is missing the buff"] = "Avvisa se manca il beneficio a qualcuno"
L["Alert only if nobody has the buff"] = "Avvisa solo se nessuno ha il beneficio"
L["Alert Text"] = "Testo avviso"
L["Alert When Expiring"] = "Avvisa in scadenza"
L["Alignment"] = "Allineamento"
L["All"] = "Tutti"
L["All %s movers are turned off under DandersFrames in /mover config."] = "Tutti i mover %s sono disattivati in DandersFrames in /mover config."
L["ALL (AND)"] = "TUTTI (AND)"
L["All Buffs"] = "Tutti i benefici"
L["All buffs"] = "Tutti i benefici"
L["All Categories"] = "Tutte le categorie"
L["All Classes"] = "Tutte le classi"
L["All Debuffs"] = "Tutte le penalità"
L["All Dispellable"] = "Tutti i dissolvibili"
L["All Frames"] = "Tutti i riquadri"
L["All Frames lifts every unit frame while the mouse is on any of them, so the whole group is readable and clickable."] = "Tutti i riquadri solleva ogni riquadro unità quando il mouse si trova su uno qualsiasi di essi, così l'intero gruppo resta leggibile e cliccabile."
L["All Incoming"] = "Tutte in arrivo"
L["All macros already imported."] = "Tutte le macro sono già state importate."
L["All nicknames"] = "Tutti i soprannomi"
L["All players in a unified grid. Sorting applies raid-wide."] = "Tutti i giocatori in una griglia unificata. L’ordinamento si applica all’intera incursione."
L["ALL triggers must be active"] = "TUTTI gli attivatori devono essere attivi"
L["Alpha"] = "Opacità"
L["Alphabetical"] = "Alfabetico"
L["Alphabetical (within class/role)"] = "Alfabetico (all'interno di classe/ruolo)"
L["Already added."] = "Già aggiunto."
L["Already in this filter."] = "Già in questo filtro."
L["Already tracked in Any Buff."] = "Già tracciato in Qualsiasi beneficio."
L["Already tracked in My Buffs."] = "Già tracciato in I miei benefici."
L["Also make this unit your target when you click-cast on it. Overrides the global 'Target unit when click-casting' setting."] = "Rende inoltre questa unità il tuo bersaglio quando lanci un incantesimo al clic su di essa. Sostituisce l’impostazione globale \"Imposta come bersaglio l’unità durante il lancio al clic\"."
L["Also used by: %s"] = "Usato anche da: %s"
L["Always"] = "Sempre"
L["Always First"] = "Sempre primo"
L["Always Green"] = "Sempre verde"
L["Always Last"] = "Sempre ultimo"
L["Ambience"] = "Ambiente"
L["An icon, square or bar, wherever you put it"] = "Un’icona, quadrata o a barra, ovunque tu la metta"
L["an indicator on the frame to expand its settings"] = "un indicatore sul riquadro per espandere le sue impostazioni"
L["Anchor"] = "Ancoraggio"
L["Anchor Point"] = "Punto di ancoraggio"
L["Anchor Position"] = "Posizione dell'ancoraggio"
L["Anchor To"] = "Ancora a"
L["Anchor To Frames"] = "Ancora ai riquadri"
L["Anchor To Party Frames"] = "Ancora ai riquadri di gruppo"
L["Anchor To Raid Frames"] = "Ancora ai riquadri incursione"
L["AND"] = "E"
L["and"] = "e"
L["Angle  <name>"] = "Parentesi angolari  <nome>"
L["Animate Health"] = "Anima salute"
L["Animate Targeted List"] = "Anima elenco mirato"
L["Animated Border"] = "Bordo animato"
L["Animation Color"] = "Colore animazione"
L["Animation Colour"] = "Colore animazione"
L["Animation Frequency"] = "Frequenza animazione"
L["Animation Inset"] = "Rientro animazione"
L["Animation Length"] = "Durata animazione"
L["Animation Offset X"] = "Scostamento animazione X"
L["Animation Offset Y"] = "Scostamento animazione Y"
L["Animation Particles"] = "Particelle animazione"
L["Animation Scale"] = "Scala animazione"
L["Animation Thickness"] = "Spessore animazione"
L["Animations run per-border and may impact FPS in larger raids. Use sparingly on high-priority alerts."] = "Le animazioni vengono eseguite per singolo bordo e possono incidere sugli FPS nelle incursioni più grandi. Usale con moderazione sugli avvisi ad alta priorità."
L["ANY (OR)"] = "QUALSIASI (OR)"
L["Any Buff"] = "Qualsiasi beneficio"
L["Any buff in the spell database, from any caster — including your own."] = "Qualsiasi beneficio nel database degli incantesimi, da qualsiasi lanciatore, incluso te stesso."
L["Any debuff that can be dispelled, regardless of whether you can dispel it."] = "Qualsiasi penalità dissolvibile, indipendentemente dal fatto che tu possa dissolverla o meno."
L["Any Dispel Type"] = "Qualsiasi tipo di dissoluzione"
L["Any Target"] = "Qualsiasi bersaglio"
L["ANY trigger activates the effect"] = "Qualsiasi attivatore attiva l’effetto"
L["Appearance"] = "Aspetto"
L["Apply"] = "Applica"
L["Apply to"] = "Applica a"
L["Apply to All"] = "Applica a tutti"
L["Apply to Frames:"] = "Applica ai riquadri:"
L["Arcane Intellect (Mage)"] = "Intelletto Arcano (Mago)"
L["are independent of Aura Filters."] = "sono indipendenti dai filtri aure."
L["are secret-tracked"] = "sono tracciati come segreti"
L["Are you sure?"] = "Sei sicuro?"
L["Arena"] = "Arena"
L["Arena header will show using raid1-5 unit IDs"] = "L’intestazione dell’arena verrà mostrata utilizzando gli ID unità raid1-5"
L["Arena mode %sDISABLED%s"] = "Modalità arena %sDISATTIVATA%s"
L["Arena mode %sENABLED%s for testing"] = "Modalità arena %sATTIVATA%s per la prova"
L["Arrange Groups In"] = "Disponi gruppi in"
L["Arrange In"] = "Disponi in"
L["Arrange Players In"] = "Disponi giocatori in"
L["Assist"] = "Assisti"
L["Assist Text"] = "Testo assistenza"
L["Asterisk  name*"] = "Asterisco  nome*"
L["At least one spell ID must stay ticked. Untick the spell itself to stop tracking it."] = "Deve rimanere spuntato almeno un ID incantesimo. Deseleziona l’incantesimo stesso per smettere di tracciarlo."
L["Attach the handle to the container, the first visible unit, or the last visible unit."] = "Collega la maniglia al contenitore, alla prima unità visibile o all'ultima unità visibile."
L["Attach To"] = "Collega a"
L["Attached + Overflow"] = "Collegato + Eccedenza"
L["Attached puts each pet beside its owner's frame, so you read them together. Separate Pet Group collects every pet into one block you can place anywhere. The rest of this page changes to match your choice."] = "Attaccato mette ogni famiglio accanto al riquadro del suo proprietario, così li leggi insieme. Gruppo famigli separato raccoglie tutti i famigli in un unico blocco che puoi posizionare ovunque. Il resto di questa pagina cambia in base alla tua scelta."
L["Attached to Health"] = "Collegato alla salute"
L["Attached to Owner"] = "Collegato al proprietario"
L["Attack Ping"] = "Ping attacco"
L["Aura Blacklist"] = "Lista nera delle aure"
L["Aura Blacklist reset to defaults."] = "Lista nera aure ripristinata ai valori predefiniti."
L["Aura Data Source"] = "Origine dati delle aure"
L["Aura Designer"] = "Progettazione aure"
L["Aura Designer (incl. sounds)"] = "Progettazione aure (incl. suoni)"
L["Aura Designer Alpha"] = "Progettazione aure opacità"
L["Aura Designer filter groups and effects can use any of these filters."] = "I gruppi di filtri e gli effetti di Progettazione aure possono usare uno qualsiasi di questi filtri."
L["Aura Designer is active alongside Buffs."] = "Progettazione aure è attiva insieme ai benefici."
L["Aura Designer is disabled"] = "Progettazione aure è disattivata"
L["Aura Designer Preset"] = "Preimpostazione progettazione aure"
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = [=[Progettazione aure supporta le specializzazioni da guaritore e l’Evocatore di Fortificazione. 
Puoi selezionare manualmente una specializzazione dal menu a discesa qui sopra per configurare in anticipo gli indicatori.]=]
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = [=[Progettazione aure supporta le specializzazioni da guaritore e l’Evocatore di Fortificazione. 
Puoi selezionare manualmente una specializzazione dal menu a discesa qui sopra per configurare in anticipo gli indicatori.]=]
L["Aura Designer Template"] = "Modello di progettazione aure"
L["Aura Designer Tooltips"] = "Descrizioni di progettazione aure"
L["Aura Duration Update Rate"] = "Frequenza aggiornamento durata aura"
L["Aura Filter Setup"] = "Configurazione filtro aure"
L["Aura Filters"] = "Filtri aure"
L["Aura Filters only affect the"] = "I filtri aure influenzano solo il"
L["Aura row drivers: rebuild vs tuning vs style, retargets"] = "Motori di riga delle aure: ricostruzione, ottimizzazione, stile, ricalcolo bersaglio"
L["Auras"] = "Aure"
L["Auras Alpha"] = "Opacità delle aure"
L["Auras displayed in the"] = "Aure visualizzate nel"
L["Auto (%s)"] = "Auto (%s)"
L["Auto (detect class)"] = "Auto (rileva classe)"
L["Auto (detect spec)"] = "Auto (rileva specializzazione)"
L["Auto (detect)"] = "Auto (rileva)"
L["Auto (Spec Default)"] = "Auto (predefinito specializzazione)"
L["Auto (use client language)"] = "Auto (usa la lingua del client)"
L["Auto Layout"] = "Disposizione automatica"
L["Auto layout \"%s\" is active. Unlock it from the Auto Layouts page to move its frames."] = "La disposizione automatica \"%s\" è attiva. Sbloccala dalla pagina Disposizioni automatiche per spostare i suoi riquadri."
L["Auto Layouts"] = "Disposizioni automatiche"
L["Auto layouts can only change whether pinned frames are shown (Enable). All other pinned frame settings are shared across layouts."] = "Le disposizioni automatiche possono modificare solo se i riquadri fissati sono mostrati (Attiva). Tutte le altre impostazioni dei riquadri fissati sono condivise tra le disposizioni."
L["Auto Layouts is a Raid-only feature. Switch to Raid mode to configure automatic layout switching based on content type and group size."] = "Le disposizioni automatiche sono una funzionalità solo per le incursioni. Passa alla modalità incursione per configurare il cambio automatico delle disposizioni in base al tipo di contenuto e alla dimensione del gruppo. "
L["Auto Layouts is disabled"] = "Disposizioni automatiche disattivata"
L["Auto Layouts module not loaded."] = "Il modulo delle disposizioni automatiche non è caricato."
L["Auto-add DPS"] = "Aggiungi automaticamente DPS"
L["Auto-add Healers"] = "Aggiungi automaticamente guaritori"
L["Auto-add Tanks"] = "Aggiunta automatica difensori"
L["Auto-create disabled"] = "Creazione automatica disabilitata"
L["Auto-Create Profiles"] = "Crea profili automaticamente"
L["Auto-create profiles disabled. Profiles will not be created for new loadouts."] = "Creazione automatica di profili disattivata. Non verranno creati profili per le nuove configurazioni."
L["Auto-create profiles enabled."] = "Creazione automatica di profili attivata."
L["Auto-create profiles for loadouts"] = "Crea automaticamente profili per le configurazioni"
L["Auto-created profile: %s"] = "Profilo creato automaticamente: %s"
L["Auto-detect (your class's buff)"] = "Rilevamento automatico (beneficio della tua classe)"
L["Auto-Fit Border to Frame Size"] = "Adatta automaticamente il bordo alla dimensione del riquadro"
L["Automatically add players by role when they join your group."] = "Aggiungi automaticamente i giocatori in base al ruolo quando si uniscono al tuo gruppo."
L["Automatically detects player-dispellable debuffs via the RAID_PLAYER_DISPELLABLE filter. Configure the overlay on the Dispel Overlay page."] = "Rileva automaticamente i malus dissolvibili dal giocatore tramite il filtro RAID_PLAYER_DISPELLABLE. Configura la sovrapposizione nella pagina sovrapposizione dissoluzione."
L["Auto-Populate"] = "Popolamento automatico"
L["Auto-profile \"%s\" activated (%s, %d players)"] = "Profilo automatico \"%s\" attivato (%s, %d giocatori)"
L["Auto-profile deactivated (profile deleted)"] = "Profilo automatico disattivato (profilo eliminato)"
L["Auto-profile deactivated, using global settings"] = "Profilo automatico disattivato, uso delle impostazioni globali"
L["Auto-profile evaluation and runtime overlay"] = "Valutazione dei profili automatici e sovrapposizione in tempo reale"
L["Auto-Profile Overrides"] = "Sostituzioni profilo automatico"
L["Auto-share on group join"] = "Condividi automaticamente all’ingresso nel gruppo"
L["Auto-Switch by Spec"] = "Cambio automatico per specializzazione"
L["Auto-switched to profile: %s"] = "Passato automaticamente al profilo: %s"
L["Auto-switching disabled"] = "Cambio automatico disabilitato"
L["Available Profiles"] = "Profili disponibili"
L["A-Z"] = "A-Z"
L["B.net"] = "B.net"
L["Back"] = "Indietro"
L["Back to List"] = "Torna all'elenco"
L["Background"] = "Sfondo"
L["Background Alpha"] = "Opacità dello sfondo"
L["Background Color"] = "Colore sfondo"
L["Background Fill"] = "Riempimento sfondo"
L["Background Mode"] = "Modalità sfondo"
L["Background Only"] = "Solo sfondo"
L[ [=[Background Only: Normal solid background
Missing Health Only: Shows colored bar where health is missing
Both: Shows both]=] ] = [=[Solo sfondo: Sfondo solido normale 
Solo salute mancante: Mostra la barra colorata dove manca la salute
Entrambi: Mostra entrambi]=]
L[ [=[Background Only: Normal solid background
Missing Health Only: Shows colored bar where health is missing
Both: Shows both]=] ] = [=[Solo sfondo: Sfondo solido normale 
Solo salute mancante: Mostra la barra colorata dove manca la salute
Entrambi: Mostra entrambi]=]
L["Background Texture"] = "Trama di sfondo"
L["Bar"] = "Barra"
L["Bar Color"] = "Colore barra"
L["Bar Height"] = "Altezza barra"
L["Bar Style"] = "Stile barra"
L["Bar Texture"] = "Trama della barra"
L["Bar Width"] = "Larghezza barra"
L["Bars"] = "Barre"
L["Bars & Overlays"] = "Barre e sovrapposizioni"
L["Based on"] = "Basato su"
L["Battle Shout (Warrior)"] = "Grido di Battaglia (Guerriero)"
L["Battlegrounds"] = "Campi di battaglia"
L["Before You Enable"] = "Prima di attivare"
L["Before you turn it on"] = "Prima di attivarlo"
L["Behavior"] = "Comportamento"
L["Below Health Bar"] = "Sotto la barra della salute"
L["Below Owner"] = "Sotto il proprietario"
L["Below Party"] = "Sotto il gruppo"
L["Below Raid"] = "Sotto l'incursione"
L["BG Carrier"] = "Portatore CdB"
L["BG Carrier Icon"] = "Icona portatore CdB"
L["Big Defensives"] = "Grandi difensive"
L["Bind Action"] = "Assegna azione"
L["Bind Item"] = "Assegna oggetto"
L["Bind Spell"] = "Assegna incantesimo"
L["Binding Tooltips"] = "Descrizioni assegnazioni"
L["Binding:"] = "Assegnazione:"
L["Bindings only cast their assigned spell"] = "Le assegnazioni lanciano solo l'incantesimo loro assegnato"
L["BINDS"] = "ASSEGNAZIONI"
L["Bleed / Enrage"] = "Sanguinamento / Rabbia"
L["Blend"] = "Miscela"
L["Blend %"] = "Miscela %"
L["Blend Colors Smoothly"] = "Miscela colori in modo fluido"
L["Blend Mode"] = "Modalità miscela"
L["Blessing of the Bronze (Evoker)"] = "Benedizione del Bronzo (Evocatore)"
L["Blink"] = "Lampo"
L["Blizzard"] = "Blizzard"
L["Blizzard (Default)"] = "Blizzard (Predefinito)"
L["Blizzard Click-Casting"] = "Lancio al clic Blizzard"
L["Blizzard click-casting profile reset to default."] = "Profilo di lancio al clic di Blizzard ripristinato ai valori predefiniti."
L["Blizzard Frame Settings"] = "Impostazioni riquadri Blizzard"
L["Blizzard Frames"] = "Riquadri Blizzard"
L["Blizzard Mode"] = "Modalità Blizzard"
L["Blizzard Overlay"] = "Sovrapposizione Blizzard"
L[ [=[Blizzard:
• Mirrors the buffs/debuffs from default Blizzard frames
• Requires Blizzard raid settings to be configured correctly
• Slightly more performance heavy in large groups

Direct API:
• Gives you control over what shows on your frames
• Some filters may miss certain buffs/debuffs
• Others might show unwanted ones
• Can be fine-tuned for best results]=] ] = [=[Blizzard: 
• Rispecchia i benefici/penalità delle interfacce predefinite di Blizzard
• Richiede che le impostazioni delle incursioni di Blizzard siano configurate correttamente
• Leggermente più pesante in termini di prestazioni nei gruppi numerosi

API Diretta:
• Ti dà il controllo su ciò che viene mostrato sulle tue interfacce
• Alcuni filtri potrebbero non rilevare determinati benefici/penalità
• Altri potrebbero mostrare elementi non desiderati
• Può essere ottimizzato per ottenere i migliori risultati]=]
L[ [=[Blizzard:
• Mirrors the buffs/debuffs from default Blizzard frames
• Requires Blizzard raid settings to be configured correctly
• Slightly more performance heavy in large groups

Direct API:
• Gives you control over what shows on your frames
• Some filters may miss certain buffs/debuffs
• Others might show unwanted ones
• Can be fine-tuned for best results]=] ] = [=[Blizzard: 
• Rispecchia i benefici/penalità delle interfacce predefinite di Blizzard
• Richiede che le impostazioni delle incursioni di Blizzard siano configurate correttamente
• Leggermente più pesante in termini di prestazioni nei gruppi numerosi

API Diretta:
• Ti dà il controllo su ciò che viene mostrato sulle tue interfacce
• Alcuni filtri potrebbero non rilevare determinati benefici/penalità
• Altri potrebbero mostrare elementi non desiderati
• Può essere ottimizzato per ottenere i migliori risultati]=]
L[ [=[Blizzard's built-in click-casting may conflict with
DandersFrames click-casting settings.

We recommend clearing Blizzard's bindings from
frames where you use DandersFrames bindings.]=] ] = [=[Il lancio al clic integrato di Blizzard potrebbe entrare in conflitto con le impostazioni di lancio al clic di DandersFrames.
 
Ti consigliamo di rimuovere le assegnazioni di Blizzard dalle interfacce in cui utilizzi quelle di DandersFrames.]=]
L[ [=[Blizzard's built-in click-casting may conflict with
DandersFrames click-casting settings.

We recommend clearing Blizzard's bindings from
frames where you use DandersFrames bindings.]=] ] = [=[Il lancio al clic integrato di Blizzard potrebbe entrare in conflitto con le impostazioni di lancio al clic di DandersFrames.
 
Ti consigliamo di rimuovere le assegnazioni di Blizzard dalle interfacce in cui utilizzi quelle di DandersFrames.]=]
L["Blizzard's debuff categories"] = "Categorie di penalità di Blizzard"
L["Blizzard's native overlay covers both normal debuffs and boss debuffs (private auras), with limited customisation options."] = "La sovrapposizione nativa di Blizzard copre sia le penalità normali sia le penalità dei boss (aure private), con opzioni di personalizzazione limitate."
L["Blocked"] = "Bloccato"
L["Blocked by you"] = "Bloccato da te"
L["Blocked: contained formatting codes"] = "Bloccato: conteneva codici di formattazione"
L["Blocked: contains a filtered word"] = "Bloccato: contiene una parola filtrata"
L["Blocked: empty"] = "Bloccato: vuoto"
L["Blocked: too long"] = "Bloccato: troppo lungo"
L["Blue"] = "Blu"
L["Border"] = "Bordo"
L["Border & Tint"] = "Bordo e tinta"
L["Border Alpha"] = "Opacità bordo"
L["Border Animation"] = "Animazione bordo"
L["Border Blend Mode"] = "Modalità miscela bordo"
L["Border Color"] = "Colore bordo"
L["Border Color Source"] = "Origine colore bordo"
L["Border Gradient"] = "Sfumatura bordo"
L["Border Inset"] = "Rientro bordo"
L["Border Mode:"] = "Modalità bordo:"
L["Border Offset X"] = "Scostamento bordo X"
L["Border Offset Y"] = "Scostamento bordo Y"
L["Border Opacity"] = "Opacità bordo"
L["Border Scale"] = "Scala bordo"
L["Border Shadow"] = "Ombra bordo"
L["Border Size"] = "Dimensione bordo"
L["Border Style"] = "Stile bordo"
L["Border Texture"] = "Texture bordo"
L["Border Thickness"] = "Spessore bordo"
L["Boss Debuffs"] = "Penalità del boss"
L["Boss Debuffs (Private Auras) are special debuffs that Blizzard hides from addons."] = "Le penalità del boss (Aure private) sono penalità speciali che Blizzard nasconde agli addon."
L["Boss Debuffs only trigger"] = "Le penalità dei boss si attivano solo"
L["Boss NPCs"] = "PNG boss"
L["Boss, role and priority debuffs already sort to the front of the row. This also makes them larger and marks them, so they read at a glance without needing their own placement."] = "Le penalità di boss, ruolo e priorità vengono già ordinate all’inizio della fila. Questo le rende anche più grandi e le contrassegna, così si riconoscono a colpo d’occhio senza bisogno di un posizionamento dedicato."
L["Boss, Role, and Priority debuffs stay visible even when their duration is over the threshold."] = "Le penalità di boss, ruolo e priorità restano visibili anche quando la loro durata supera la soglia."
L["Both"] = "Entrambi"
L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = [=[Sia %s che %s sono impostati per mostrare i soprannomi sui tuoi riquadri.
 
Quale dei due dovrebbe decidere i nomi mostrati qui?]=]
L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = [=[Sia %s che %s sono impostati per mostrare i soprannomi sui tuoi riquadri.
 
Quale dei due dovrebbe decidere i nomi mostrati qui?]=]
L["Bottom"] = "In basso"
L["Bottom Center"] = "In basso al centro"
L["Bottom Edge"] = "Bordo inferiore"
L["Bottom Left"] = "In basso a sinistra"
L["Bottom Right"] = "In basso a destra"
L["Bottom to Top"] = "Dal basso verso l'alto"
L["Bounce"] = "Rimbalzo"
L["Bound: %s"] = "Assegnato: %s"
L["Brackets  [name]"] = "Parentesi quadre  [nome]"
L["Branch"] = "Diramazione"
L["Branching Rules"] = "Regole di diramazione"
L["Buff Bar"] = "Barra benefici"
L["BUFF BLACKLIST"] = "LISTA NERA DEI BENEFICI"
L["Buff Dropped"] = "Beneficio rimosso"
L["Buff Filters"] = "Filtri benefici"
L["Buff Icon"] = "Icona beneficio"
L["Buff Icons"] = "Icone benefici"
L["Buff Icons Click-Through"] = "Icone benefici attraversabili dai clic"
L["Buff Tooltips"] = "Descrizioni benefici"
L["Buffs"] = "Benefici"
L["Buffs are disabled. Aura Designer is managing your auras."] = "I benefici sono disattivati. Progettazione aure sta gestendo le tue aure."
L["Buffs flagged by Blizzard to show up on raid frames."] = "Benefici contrassegnati da Blizzard per la visualizzazione nelle interfacce di incursione."
L["Buffs flagged to show on raid frames during combat, such as self-cast HoTs."] = "Benefici contrassegnati per la visualizzazione nelle interfacce di incursione durante il combattimento, come le cure nel tempo lanciate su se stessi."
L["Buffs from your own class, and only when you cast them."] = "Benefici della tua stessa classe, e solo quando li lanci tu."
L["Buffs kept alongside Aura Designer."] = "Benefici mantenuti insieme a Progettazione aure."
L["Buffs that belong to none of the filters above."] = "Benefici che non appartengono a nessuno dei filtri sopra."
L["Buffs that can be right-click cancelled."] = "Benefici che possono essere rimossi con clic destro."
L["Buffs that cannot be cancelled by the player."] = "Benefici che non possono essere rimossi dal giocatore."
L["Buffs to Check (Manual Mode)"] = "Benefici da controllare (modalità manuale)"
L["Buffs turned off — Aura Designer is replacing them."] = "Benefici disattivati — Progettazione aure li sta sostituendo."
L["Buffs:"] = "Benefici:"
L["Bug Fixes"] = "Correzioni di bug"
L["Build and edit your buff filters in the Filter Designer."] = "Crea e modifica i tuoi filtri benefici nella Progettazione filtri."
L["Building: "] = "Costruzione: "
L["Built-In Filters"] = "Filtri integrati"
L["Built-in filters are curated"] = "I filtri integrati sono curati"
L["Built-in filters can't be renamed or deleted."] = "I filtri integrati non possono essere rinominati né eliminati."
L["Built-in Wizards"] = "Procedure guidate integrate"
L["By Health %"] = "Per % salute"
L["By Power Type"] = "Per tipo di potere"
L["Cancel"] = "Annulla"
L["Cancel Fade on Dispellable Debuff"] = "Annulla dissolvenza su penalità dissolvibili"
L["Cancelable"] = "Annullabile"
L["Cannot change frame type during combat."] = "Impossibile cambiare il tipo di riquadro durante il combattimento."
L["Cannot delete Default profile."] = "Impossibile eliminare il profilo predefinito."
L["Cannot delete the default profile"] = "Impossibile eliminare il profilo predefinito"
L["Cannot disable test mode while frames are unlocked. Lock frames first."] = "Impossibile disattivare la modalità prova mentre i riquadri sono sbloccati. Blocca prima i riquadri."
L["Cannot Edit"] = "Impossibile modificare"
L["Cannot enter test mode during combat."] = "Impossibile entrare nella modalità prova durante il combattimento. "
L["Cannot rename the default profile"] = "Impossibile rinominare il profilo predefinito"
L["Cannot switch profiles during combat"] = "Impossibile cambiare profilo durante il combattimento."
L["Cannot toggle arena mode during combat"] = "Impossibile attivare/disattivare la modalità arena durante il combattimento"
L["Cannot toggle test mode during combat."] = "Impossibile attivare/disattivare la modalità prova durante il combattimento."
L["Cannot unlock - container doesn't exist!"] = "Impossibile sbloccare - il contenitore non esiste!"
L["Cannot unlock - failed to create mover frame!"] = "Impossibile sbloccare - impossibile creare il riquadro di spostamento!"
L["Cannot unlock frames during combat."] = "Impossibile sbloccare i riquadri durante il combattimento."
L["Cannot use this action in combat."] = "Impossibile usare questa azione in combattimento."
L["Carrier Text"] = "Testo portatore"
L["cast a resurrection spell instead."] = "lancia invece un incantesimo di resurrezione."
L["Cast on DOWN"] = "Lancia al MOMENTO DELLA PRESSIONE"
L["Cast on mouse down"] = "Lancia al clic del mouse (premuto)"
L["Casting Text"] = "Testo lancio"
L["CATEGORIES"] = "CATEGORIE"
L["Categories"] = "Categorie"
L["Categories shown here are hidden from the main debuff bar automatically."] = "Le categorie mostrate qui vengono nascoste automaticamente dalla barra principale delle penalità"
L["Category Filters"] = "Filtri per categoria"
L["CC effects like stuns, roots, and incapacitates."] = "Effetti di controllo come stordimenti, radicamenti e incapacità."
L["Center"] = "Centro"
L["Center (Horizontal)"] = "Centro (Orizzontale)"
L["Center (Vertical)"] = "Centro (Verticale)"
L["Center Left"] = "Al centro a sinistra"
L["Center Mode"] = "Modalità di centraggio"
L["Center of Group"] = "Centro del gruppo"
L["Center Right"] = "Al centro a destra"
L["Change this layout's name, or the player range that activates it."] = "Cambia il nome di questa disposizione, oppure l'intervallo di giocatori che la attiva."
L["Changelog"] = "Registro modifiche"
L["Changes the Blizzard game setting 'nameplateShowOffscreen', which decides whether enemies outside your view still get a nameplate. This feature spots casts by watching the game's enemy nameplates, so with the setting off an enemy casting behind you is missed until you turn to face it — even if you have it targeted. Note that this is a game setting, not a DandersFrames one: it applies to your whole account and changes the game's nameplates everywhere."] = "Modifica l’impostazione di gioco di Blizzard \\\"nameplateShowOffscreen\\\", che decide se i nemici fuori dalla tua visuale mantengono comunque una barra. Questa funzionalità rileva i lanci osservando le barre dei nemici del gioco, quindi con l’impostazione disattivata un nemico che lancia alle tue spalle non viene rilevato finché non ti giri verso di lui — anche se lo hai come bersaglio. Nota che questa è un’impostazione di gioco, non di DandersFrames: si applica a tutto il tuo account e cambia le barre del gioco ovunque."
L[ [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=] ] = [=[La modifica della lingua dell’addon richiede un ricaricamento dell’interfaccia per avere effetto.
 
Ricaricare ora?]=]
L[ [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=] ] = [=[La modifica della lingua dell’addon richiede un ricaricamento dell’interfaccia per avere effetto.
 
Ricaricare ora?]=]
L["Channel"] = "Canale"
L["Channel:"] = "Canale:"
L["Character"] = "Personaggio"
L["Character / text"] = "Carattere / testo"
L["Character Import"] = "Importa personaggio"
L["Character Imports"] = "Importazioni personaggio"
L["Chase"] = "Insegui"
L["Choose how DandersFrames reads aura data for buffs, debuffs, defensives, and dispel detection."] = "Scegli come DandersFrames legge i dati delle aure per benefici, penalità, difensive e rilevamento delle dissoluzioni."
L["Choose Icon"] = "Scegli icona"
L["Choose whether to enable the frame border overlay."] = "Scegli se attivare la sovrapposizione del bordo del riquadro."
L["Choose which groups to display."] = "Scegli quali gruppi visualizzare."
L["Circle"] = "Cerchio"
L["Clamp Mode"] = "Modalità blocco"
L["Class"] = "Classe"
L["Class Color"] = "Colore della classe"
L["Class Color Alpha"] = "Opacità del colore della classe"
L["Class Colors"] = "Colori delle classi"
L["Class Filter"] = "Filtro di classe"
L["Class Power"] = "Risorsa della classe"
L["Class Power Pips"] = "Indicatori della risorsa della classe"
L["Class Priority"] = "Priorità della classe"
L["Classic"] = "Classico"
L["Clear"] = "Cancella"
L["Clear All"] = "Cancella tutto"
L["Clear All Bindings"] = "Cancella tutte le assegnazioni"
L["Clear Assignment"] = "Cancella assegnazione"
L["Clear Blizzard Bindings"] = "Cancella assegnazioni blizzard"
L["Clear Log"] = "Cancella registro"
L["Clear Log After (Days, 0 = Never)"] = "Cancella registro dopo (giorni, 0 = mai)"
L["clear stuck auto-layout overrides"] = "cancella le sostituzioni bloccate della disposizione automatica"
L["Cleared %d override(s) from layout \"%s\":"] = "Sostituzioni cancellate (%d) dalla disposizione \"%s\":"
L["Clearing is permanent — Blizzard's click-casting bindings cannot be restored afterwards."] = "La cancellazione è permanente — le assegnazioni di lancio al clic di Blizzard non potranno essere ripristinate in seguito."
L["Clears this layout's Aura Designer preset override so it follows your global Aura Designer preset."] = "Cancella la sostituzione della preimpostazione di progettazione aure di questa disposizione, così segue la tua preimpostazione globale di progettazione aure."
L["Click"] = "Clicca"
L["Click %sEdit Settings%s on a profile to customise it. This takes you to the settings tabs with an editing banner at the top. While editing, any setting you change is stored as an override for that profile only."] = "Clicca %sModifica impostazioni%s su un profilo per personalizzarlo. Questo ti porta alle schede delle impostazioni con un banner di modifica in alto. Durante la modifica, qualsiasi impostazione che cambi viene salvata come sostituzione solo per quel profilo."
L["Click %sExit Editing%s when done. Your overrides are saved to the profile. If you change a setting back to match global, the override is automatically removed."] = "Clicca %sEsci modifica%s quando hai finito. Le tue sostituzioni vengono salvate nel profilo. Se reimposti un'impostazione per farla corrispondere al globale, la sostituzione viene rimossa automaticamente."
L["Click a color swatch to open the color picker. These settings are shared across party and raid frames."] = "Fai clic su un campione di colore per aprire il selettore dei colori. Queste impostazioni sono condivise tra le interfacce di gruppo e di incursione."
L["Click a setting to link it to your wizard"] = "Clicca su un'impostazione per collegarla alla tua procedura guidata"
L["Click icon to copy path • Icons are white and can be tinted with SetVertexColor()"] = "Clicca sull’icona per copiare il percorso • Le icone sono bianche e possono essere tinte con SetVertexColor()"
L["Click item slot to bind"] = "Clicca sullo slot oggetto per assegnare"
L["Click macro to bind"] = "Clicca sulla macro per assegnare"
L["Click or drag a spell onto the frame to place it"] = "Clicca o trascina un incantesimo sul riquadro per posizionarlo"
L["Click 'Save' to add current color"] = "Clicca su ‘Salva’ per aggiungere il colore attuale"
L["Click spell to bind"] = "Clicca sull'incantesimo per assegnare"
L["Click to assign a profile that activates"] = "Clicca per assegnare un profilo che si attiva"
L["Click to assign a specific profile"] = "Clicca per assegnare un profilo specifico"
L["Click to bind..."] = "Clicca per assegnare..."
L["Click to change assignment"] = "Clicca per cambiare l’assegnazione"
L["Click to copy texture path"] = "Clicca per copiare il percorso della texture"
L["Click to cycle through steps"] = "Clicca per scorrere i passaggi"
L["Click to edit"] = "Clicca per modificare"
L["Click to edit range"] = "Clicca per modificare l'intervallo"
L["Click to open settings"] = "Clicca per aprire le impostazioni"
L["Click to open the position panel"] = "Clicca per aprire il pannello di posizione"
L["Click to set branch target"] = "Clicca per impostare la destinazione della diramazione"
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = [=[Clicca per sincronizzare le impostazioni di gruppo e incursione di %s. 
Le modifiche in una modalità verranno applicate automaticamente anche all’altra.]=]
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = [=[Clicca per sincronizzare le impostazioni di gruppo e incursione di %s. 
Le modifiche in una modalità verranno applicate automaticamente anche all’altra.]=]
L["Click to toggle"] = "Clicca per attivare/disattivare"
L["Click-cast profile: %s"] = "Profilo di lancio al clic: %s"
L["Click-Cast Profiles"] = "Profili di lancio al clic"
L["Click-Casting"] = "Lancio al clic"
L["Click-Casting Addon Conflict"] = "Conflitto con l’addon di lancio al clic"
L["Click-casting binding apply, hover, PreClick state"] = "Applicazione dell’assegnazione di lancio al clic, passaggio del mouse, stato PreClick"
L[ [=[Click-casting changes require a UI reload to take effect.

Reload now?]=] ] = [=[Le modifiche al lancio al clic richiedono un ricaricamento dell’interfaccia per avere effetto. 

Ricaricare ora?]=]
L[ [=[Click-casting changes require a UI reload to take effect.

Reload now?]=] ] = [=[Le modifiche al lancio al clic richiedono un ricaricamento dell’interfaccia per avere effetto. 

Ricaricare ora?]=]
L["Click-casting on a unit frame fires when you press the mouse button (down) instead of releasing it (up). Applies to mouse clicks on frames only — keyboard binds are unaffected."] = "Il lancio al clic su un riquadro unità si attiva quando premi il pulsante del mouse (verso il basso) invece di rilasciarlo (verso l’alto). Si applica solo ai clic del mouse sui riquadri: le assegnazioni da tastiera non sono interessate."
L["Click-casting will be disabled only while flying."] = "Il lancio al clic verrà disattivato solo mentre voli."
L["Click-casting will be disabled while mounted/flying."] = "Il lancio al clic verrà disattivato mentre sei in sella o in volo."
L["Click-casting will no longer change your target."] = "Il lancio al clic non cambierà più il tuo bersaglio."
L["Click-casting will now also target the unit you cast on."] = "Il lancio al clic ora imposterà come bersaglio anche l’unità su cui lanci."
L["Click-casting will stay active while flying."] = "Il lancio al clic resterà attivo mentre voli."
L["Click-casting will stay active while mounted/flying."] = "Il lancio al clic resterà attivo mentre sei in sella o in volo."
L["Click-Through Icons"] = "Icone attraversabili dai clic"
L["Clip Border to Frame"] = "Ritaglia bordo al riquadro"
L["Clip Health Bar"] = "Ritaglia barra salute"
L["Clock"] = "Orologio"
L["Close"] = "Chiudi"
L["Cmd + Left Click unavailable on Mac"] = "Cmd + clic sinistro non disponibile su Mac"
L["Color"] = "Colore"
L["Color already saved"] = "Colore già salvato"
L["Color and opacity of the empty/inactive pips."] = "Colore e opacità degli indicatori vuoti/inattivi."
L["Color Bar by Duration"] = "Colora barra per durata"
L["Color by Aura Type"] = "Colore per tipo di aura"
L["Color by Dispel Type"] = "Colora per tipo di dissoluzione"
L["Color by Time"] = "Colora per tempo"
L["Color by Time Remaining"] = "Colora per tempo rimanente"
L["Color deleted: %s"] = "Colore eliminato: %s"
L["Color Duration by Time"] = "Colora durata per tempo"
L["Color Mode"] = "Modalità colore"
L["Color Name Text"] = "Colora testo nome"
L["Color Picker"] = "Selettore colori"
L["Color picker hook installed"] = "Hook del selettore colore installato"
L["Color picker hook removed"] = "Hook del selettore colore rimosso"
L["Color saved: %s"] = "Colore salvato: %s"
L["Color shown when in combat to indicate the handle is locked."] = "Colore mostrato in combattimento per indicare che la maniglia è bloccata."
L["Color this stop by each unit's own class."] = "Colora questa tappa in base alla classe di ciascuna unità."
L["Colors"] = "Colori"
L["Colors appear here when you apply them"] = "I colori compaiono qui quando li applichi"
L["Colors page"] = "Pagina colori"
L["Colour picker handover to/from Blizzard's picker"] = "Passaggio del selettore colore da/a quello di Blizzard"
L["Colours for each dispel type, used by the dispel overlay and the debuff-icon border (when Color by Dispel Type is on). Reset restores the game's colours."] = "Colori per ogni tipo di dissoluzione, usati dalla sovrapposizione di dissoluzione e dal bordo dell’icona delle penalità (quando Colore per tipo di dissoluzione è attivo). Ripristina riporta i colori del gioco."
L["Column Growth"] = "Crescita colonna"
L["Column Spacing"] = "Spaziatura colonna"
L["Columns"] = "Colonne"
L["Columns Grow From"] = "Le colonne crescono Da"
L["Combat"] = "Combattimento"
L["Combat Color"] = "Colore combattimento"
L["Combat Icon"] = "Icona combattimento"
L["Combat Limitation: All groups will not update with new players that join mid-combat."] = "Limitazione di combattimento: Tutti i gruppi non si aggiorneranno con i nuovi giocatori che si uniscono durante il combattimento."
L["Combat Limitation: Your group will not update with new players that join mid-combat."] = "Limitazione di combattimento: Il tuo gruppo non si aggiornerà con i nuovi giocatori che si uniscono durante il combattimento."
L["Combat Mode"] = "Modalità combattimento"
L["Combat Only"] = "Solo in combattimento"
L["Command + Left Click bindings do not work on macOS. "] = "Le assegnazioni Command + clic sinistro non funzionano su macOS. "
L["Compact"] = "Compatto"
L["Compatible (%d)"] = "Compatibile (%d)"
L["Compatible Bindings"] = "Assegnazioni compatibili"
L["Compatible Only"] = "Solo compatibili"
L["Completely enable or disable the Party or Raid frame system. Disabled modes are never created, consuming zero performance in the background. Requires a UI reload to apply."] = "Attiva o disattiva completamente il sistema dei riquadri di gruppo o incursione. Le modalità disattivate non vengono mai create e non consumano prestazioni in background. Richiede un ricaricamento dell’interfaccia per essere applicato."
L["Condition"] = "Condizione"
L["Confirm"] = "Conferma"
L["Conflict warning disabled. Both addons will remain enabled."] = "Avviso di conflitto disattivato. Entrambi gli addon rimarranno attivi."
L["Console"] = "Console"
L["console page"] = "pagina console"
L["Consumables"] = "Consumabili"
L["Consumables (Drag items here)"] = "Consumabili (trascina qui gli oggetti)"
L["Container"] = "Contenitore"
L["Contains"] = "Contiene"
L["Contains: matches any character whose name contains this text."] = "Contiene: corrisponde a qualsiasi personaggio il cui nome contiene questo testo."
L["Content"] = "Contenuto"
L["Content type filters configured in Party tab."] = "Filtri per tipo di contenuto configurati nella scheda gruppo."
L["Content Types"] = "Tipi di contenuto"
L["Content:"] = "Contenuto:"
L["Control"] = "Ctrl"
L["Controls Blizzard's debuff filtering (affects our display too)."] = "Controlla il filtro delle penalità di Blizzard (influisce anche sulla nostra visualizzazione)."
L["Controls how multiple defensive icons are arranged when using Direct aura mode."] = "Controlla come vengono disposte più icone difensive quando si utilizza la modalità aura Diretta."
L["Controls how multiple defensive icons are arranged."] = "Controlla come vengono disposte più icone difensive."
L["Copied %d settings from %s to %s."] = "Copiate %d impostazioni da %s a %s."
L["Copied settings from %s to %s."] = "Impostazioni copiate da %s a %s."
L["Copied: "] = "Copiato: "
L["Copies these settings from %s to %s."] = "Copia queste impostazioni da %s a %s."
L["Copy"] = "Copia"
L["Copy %s Settings"] = "Copia impostazioni %s"
L["Copy %s settings to %s?"] = "Copiare le impostazioni %s in %s?"
L["Copy all settings between Party and Raid modes."] = "Copia tutte le impostazioni tra le modalità gruppo e incursione."
L["COPY APPEARANCE FROM"] = "COPIA ASPETTO DA"
L["Copy hex to clipboard"] = "Copia hex negli appunti"
L["Copy Layout"] = "Copia disposizione"
L[ [=[Copy Party settings to Raid?

This will overwrite all Raid settings with your current Party settings.]=] ] = [=[Copiare le impostazioni di Gruppo su Incursione?

Questo sovrascriverà tutte le impostazioni di Incursione con le tue impostazioni di Gruppo attuali.]=]
L[ [=[Copy Party settings to Raid?

This will overwrite all Raid settings with your current Party settings.]=] ] = [=[Copiare le impostazioni di Gruppo su Incursione?

Questo sovrascriverà tutte le impostazioni di Incursione con le tue impostazioni di Gruppo attuali.]=]
L["Copy Profile"] = "Copia profilo"
L[ [=[Copy Raid settings to Party?

This will overwrite all Party settings with your current Raid settings.]=] ] = [=[Copiare le impostazioni di Incursione su Gruppo?

Questo sovrascriverà tutte le impostazioni di Gruppo con le tue impostazioni di Incursione attuali.]=]
L[ [=[Copy Raid settings to Party?

This will overwrite all Party settings with your current Raid settings.]=] ] = [=[Copiare le impostazioni di Incursione su Gruppo?

Questo sovrascriverà tutte le impostazioni di Gruppo con le tue impostazioni di Incursione attuali.]=]
L["Copy Settings"] = "Copia impostazioni"
L["Copy Settings to %s"] = "Copia impostazioni in %s"
L["Copy the string below to share this wizard:"] = "Copia la stringa qui sotto per condividere questa procedura guidata:"
L["Copy this string to share this filter. It will import as a custom filter."] = "Copia questa stringa per condividere questo filtro. Verrà importata come filtro personalizzato."
L["Copy this string to share this filter:"] = "Copia questa stringa per condividere questo filtro:"
L["Copy this string to share your profile:"] = "Copia questa stringa per condividere il tuo profilo:"
L["Copy To"] = "Copia in"
L["Copy to Clipboard"] = "Copia negli appunti"
L["Copy to Party"] = "Copia nel gruppo"
L["Copy to Raid"] = "Copia nell’incursione"
L["Corner Length"] = "Lunghezza angolo"
L["Corners Only"] = "Solo angoli"
L["Covers both normal debuffs and boss debuffs (private auras). Limited customisation."] = "Copre sia le penalità normali sia le penalità dei boss (aure private). Personalizzazione limitata."
L["Create"] = "Crea"
L["Create a simple macro without opening the full editor."] = "Crea una macro semplice senza aprire l’editor completo."
L["Create and manage setup wizards that guide users through configuring addon settings. Wizards can be shared with others via import/export strings."] = "Crea e gestisci procedure guidate di configurazione che accompagnano gli utenti nella configurazione delle impostazioni dell'addon. Le procedure guidate possono essere condivise con altri tramite stringhe di importazione/esportazione."
L["Create Custom Macro"] = "Crea macro personalizzata"
L["Create Empty"] = "Crea vuoto"
L["Create Filter"] = "Crea filtro"
L["Create Layout"] = "Crea disposizione"
L["Create layouts below for different player ranges within each content type. Layouts only store settings that %sdiffer%s from your global settings — everything else is inherited automatically."] = "Crea le disposizioni qui sotto per diversi intervalli di giocatori all’interno di ciascun tipo di contenuto. Le disposizioni memorizzano solo le impostazioni che %sdifferiscono%s dalle impostazioni globali — tutto il resto viene ereditato automaticamente."
L["Create Macro"] = "Crea macro"
L["Create New Profile"] = "Crea nuovo profilo"
L["Create new profile '"] = "Crea nuovo profilo ‘"
L["Create separate frame groups to pin specific players like tanks, healers, or key raid members, or to track NPC frames. Add players using the Members tab."] = "Crea gruppi di riquadri separati per fissare giocatori specifici come difensori, guaritori o membri chiave dell’incursione, oppure per tracciare i riquadri degli PNG. Aggiungi i giocatori tramite la scheda Membri."
L["Create separate frame groups to pin specific players like tanks, healers, or key raid members. Drag players from your group roster to add them."] = "Crea gruppi di riquadri separati per fissare giocatori specifici come difensori, guaritori o membri chiave dell’incursione. Trascina i giocatori dall'elenco del tuo gruppo per aggiungerli."
L["Created new profile: %s"] = "Creato nuovo profilo: %s"
L["Created profile: %s"] = "Profilo creato: %s"
L["created when you switch to a talent loadout that"] = "creato quando passi a una configurazione talenti che"
L["Crisp Font Rendering (SDF)"] = "Rendering nitido dei caratteri (SDF)"
L["Crowd Control"] = "Controllo delle masse"
L["Current / Max"] = "Corrente / Massimo"
L["Current Health"] = "Salute corrente"
L["Current HP"] = "PS attuali"
L["Current Power"] = "Potere attuale"
L["Current Profile"] = "Profilo corrente"
L["CURRENT STATUS"] = "STATO ATTUALE"
L["Currently can't track: %s"] = "Attualmente non tracciabile: %s"
L["Currently: Percent. Click for Seconds."] = "Attualmente: Percentuale. Clicca per secondi."
L["Currently: Seconds. Click for Percent."] = "Attualmente: Secondi. Clicca per percentuale."
L["Curse"] = "Maledizione"
L["Cursor"] = "Cursore"
L["Custom"] = "Personalizzato"
L["Custom Border"] = "Bordo personalizzato"
L["Custom buff and frame effect indicators"] = "Indicatori personalizzati per benefici ed effetti delle interfacce."
L["Custom Buff Filters"] = "Filtri benefici personalizzati"
L["Custom Color"] = "Colore personalizzato"
L["Custom Dead Background"] = "Sfondo morto personalizzato"
L["Custom Dispel Colors"] = "Colori dissoluzione personalizzati"
L["Custom Health Color"] = "Colore salute personalizzato"
L["Custom Macro"] = "Macro personalizzata"
L["Custom Macros"] = "Macro personalizzate"
L["Custom name, health and status text"] = "Testo personalizzato di nome, salute e stato"
L["Custom Power Color"] = "Colore potere personalizzato"
L["Custom Sound Path"] = "Percorso suono personalizzato"
L["Custom Spell ID"] = "ID dell’incantesimo personalizzato"
L["Custom Static Text"] = "Testo statico personalizzato"
L["Custom Text"] = "Testo personalizzato"
L["Customise"] = "Personalizza"
L["Customize class colors used throughout DandersFrames. Changes apply to health bars, name text, borders, and all other class-colored elements."] = "Personalizza i colori delle classi utilizzati in DandersFrames. Le modifiche si applicano alle barre della salute, al testo del nome, ai bordi e a tutti gli altri elementi colorati per classe."
L["Customize duration colors on the %s."] = "Personalizza i colori della durata sul %s."
L["Customize resource bar colors per power type. Shared across party and raid frames."] = "Personalizza i colori della barra delle risorse per tipo di potere. Condiviso tra interfacce di gruppo e incursione."
L["Customize role colors used by any border whose Color Source is set to Role. Applies to Tank, Healer, and Damager assignments."] = "Personalizza i colori dei ruoli usati da qualsiasi bordo la cui Origine colore è impostata su Ruolo. Si applica alle assegnazioni Difensore, Guaritore e Assaltatore."
L["Cut"] = "Taglia"
L["Cycle Next CC Profile"] = "Scorri al profilo di lancio al clic successivo"
L["Cycle Next Profile"] = "Scorri al profilo successivo"
L["Damage"] = "Danno"
L["Damager"] = "Assaltatore"
L["DandersFrames Auto-Profile Overrides:"] = "Sostituzioni profilo automatico DandersFrames:"
L["DandersFrames Color Picker"] = "Selettore colore di DandersFrames"
L[ [=[DandersFrames doesn't support this version of the game.

This build is made for World of Warcraft 12.1. Please install the version that matches your client from CurseForge or Wago.]=] ] = [=[DandersFrames non supporta questa versione del gioco.

Questa build è realizzata per World of Warcraft 12.1. Installa la versione che corrisponde al tuo client da CurseForge o Wago.]=]
L[ [=[DandersFrames doesn't support this version of the game.

This build is made for World of Warcraft 12.1. Please install the version that matches your client from CurseForge or Wago.]=] ] = [=[DandersFrames non supporta questa versione del gioco.

Questa build è realizzata per World of Warcraft 12.1. Installa la versione che corrisponde al tuo client da CurseForge o Wago.]=]
L["DandersFrames for normal dispels, Blizzard for boss debuffs (private auras). Recommended."] = "DandersFrames per le dissoluzioni normali, Blizzard per le penalità dei boss (aure private). Consigliato."
L["DandersFrames Mode"] = "Modalità DandersFrames"
L["DandersFrames Overlay"] = "Sovrapposizione DandersFrames"
L["DandersFrames overlay handles all normal dispellable debuffs with full customisation. Boss debuffs (private auras) are not covered."] = "La sovrapposizione di DandersFrames gestisce tutte le penalità normali dissolvibili con personalizzazione completa. Le penalità dei boss (aure private) non sono coperte."
L["DandersFrames overlay shows for normal dispellable debuffs. Blizzard overlay activates only when a boss debuff (private aura) is present — private auras are invisible to addons, so only Blizzard can show them."] = "La sovrapposizione di DandersFrames viene mostrata per le penalità normali dissolvibili. La sovrapposizione di Blizzard si attiva solo quando è presente una penalità di un boss (aura privata): le aure private sono invisibili agli addon, quindi solo Blizzard può mostrarle."
L["DandersMover is disabled. Re-enable it in the AddOns list, or turn on Enable Permanent Mover under Frame options for a basic drag handle."] = "DandersMover è disattivato. Riattivalo nell'elenco add-on, oppure attiva l'opzione ‘Attiva spostamento permanente’ nelle opzioni Riquadro per una maniglia di trascinamento di base."
L["Darken Amount"] = "Quantità oscuramento"
L["Darken Behind Gradient"] = "Oscura dietro il gradiente"
L["Darken Effect"] = "Effetto oscuramento"
L["Dashed Border"] = "Bordo tratteggiato"
L["Dead"] = "Morto"
L["Dead / Offline / Ghost"] = "Morto / Offline / Fantasma"
L["Dead + In combat: Cast Battle Res (Rebirth, etc.)"] = "Morto + in combattimento: lancia rianimazione in battaglia (Pronto Ritorno, ecc.)"
L["Dead + Out of combat: Cast Mass Res or normal Res"] = "Morto + Fuori dal combattimento: lancia Resurrezione di Massa o Resurrezione normale."
L["Dead Background Color"] = "Colore sfondo morto"
L["Dead/Offline Fading"] = "Dissolvenza morto/offline"
L["Death Knight"] = "Cavaliere della Morte"
L["Debuff Bar"] = "Barra penalità"
L["Debuff Blacklist"] = "Lista nera delle penalità"
L["DEBUFF BLACKLIST"] = "LISTA NERA DELLE PENALITÀ"
L["Debuff Filters"] = "Filtri delle penalità"
L["Debuff Group"] = "Gruppo di penalità"
L["DEBUFF GROUPS"] = "GRUPPI DI PENALITÀ"
L["Debuff Icon"] = "Icona penalità"
L["Debuff Icons"] = "Icone penalità"
L["Debuff Icons Click-Through"] = "Icone penalità attraversabili dai clic"
L["Debuff rows are set up on the Debuffs tab."] = "Le righe delle penalità si configurano nella scheda Penalità."
L["Debuff Tooltips"] = "Descrizioni penalità"
L["Debuffs"] = "Penalità"
L["Debuffs applied by dungeon and raid bosses."] = "Penalità applicate dai boss di spedizioni e incursioni."
L["Debuffs applied by enemies and the environment, never by a player or their pet. Use it to keep boss and trash effects while dropping player-cast clutter such as Sated or Forbearance."] = "Penalità applicate da nemici e dall’ambiente, mai da un giocatore o dal suo famiglio. Usalo per mantenere gli effetti dei boss e dei mob comuni escludendo il disturbo delle penalità lanciate dai giocatori come Esausto o Rigorosità."
L["Debuffs Blizzard flags as high priority."] = "Penalità contrassegnate da Blizzard come alta priorità."
L["Debuffs Blizzard flags as important for your role."] = "Penalità contrassegnate da Blizzard come importanti per il tuo ruolo."
L["Debuffs relevant during combat in a raid context."] = "Penalità rilevanti durante il combattimento in un contesto di incursione."
L["Debuffs relevant in a raid context."] = "Penalità rilevanti in un contesto di incursione."
L["Debuffs that can be dispelled. Use the dropdown below to choose which dispels count."] = "Penalità che possono essere dissolte. Usa il menu a tendina qui sotto per scegliere quali dissoluzioni contano."
L["Debuffs that can be dispelled. Which dispels count is set just below."] = "Penalità che possono essere dissolte. Quali dissoluzioni contano si imposta qui sotto."
L["Debuffs your current character can dispel."] = "Penalità che il tuo personaggio attuale può dissolvere."
L["Debuffs:"] = "Penalità:"
L["Debug"] = "Debug"
L["debug commands"] = "comandi di debug"
L["Debug Console"] = "Console di debug"
L["Debug console module not loaded."] = "Modulo console di debug non caricato."
L["Debug Log Export (Filtered)"] = "Esporta registro debug (filtrato)"
L["Debug Log Export (part %d of %d)"] = "Esporta registro debug (parte %d di %d)"
L["Debug logging"] = "Registrazione debug"
L["Debug logging %s"] = "Registrazione debug %s"
L["Debug mode %s"] = "Modalità debug %s"
L["Debug Mode (print to chat)"] = "Modalità debug (stampa in chat)"
L["Decimal Places"] = "Cifre decimali"
L["Declined Text"] = "Testo rifiutato"
L["Deduplication"] = "Deduplicazione"
L["Default"] = "Predefinito"
L["Default (Slot Order)"] = "Predefinito (ordine degli slot)"
L["Default Frame Level"] = "Livello di profondità del riquadro predefinito"
L["Default Frame Strata"] = "Strato riquadro predefinito"
L["Default Icon Size"] = "Dimensione icona predefinita"
L["Default Scale"] = "Scala predefinita"
L["Defensive buffs from other players, like Pain Suppression or Blessing of Sacrifice."] = "Benefici difensivi da altri giocatori, come Soppressione del Dolore o Benedizione del Sacrificio."
L["Defensive Filters"] = "Filtri difensivi"
L["Defensive Icon"] = "Icona difensiva"
L["Defensive Icon Alpha"] = "Opacità icona difensiva"
L["Defensive Icon Click-Through"] = "Icona difensiva attraversabile dai clic"
L["Defensive Icon Tooltips"] = "Descrizioni icona difensiva"
L["Defensives"] = "Difensivi"
L["Defensives:"] = "Difensivi:"
L["Del"] = "Canc"
L["Delete"] = "Elimina"
L["Delete Binding"] = "Elimina assegnazione"
L["Delete binding for %s?"] = "Eliminare l’assegnazione per %s?"
L["Delete Current Profile"] = "Elimina profilo attuale"
L["Delete Filter"] = "Elimina filtro"
L["Delete filter \"%s\"? It will also be removed from every profile that uses it."] = "Eliminare il filtro \"%s\"? Verrà rimosso anche da ogni profilo che lo utilizza."
L[ [=[Delete imported macro '%s'?
Any bindings using this macro will be removed.

(The original WoW macro will not be affected)]=] ] = [=[Eliminare la macro importata '%s'? 
Tutte le assegnazioni che utilizzano questa macro verranno rimosse.

(La macro originale di WoW non sarà modificata)]=]
L[ [=[Delete imported macro '%s'?
Any bindings using this macro will be removed.

(The original WoW macro will not be affected)]=] ] = [=[Eliminare la macro importata '%s'? 
Tutte le assegnazioni che utilizzano questa macro verranno rimosse.

(La macro originale di WoW non sarà modificata)]=]
L["Delete Layout"] = "Elimina disposizione"
L["Delete layout \"%s\"?"] = "Eliminare la disposizione \"%s\"?"
L["Delete Macro"] = "Elimina macro"
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = [=[Eliminare la macro '%s'?
Tutte le assegnazioni che utilizzano questa macro verranno rimosse.]=]
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = [=[Eliminare la macro '%s'?
Tutte le assegnazioni che utilizzano questa macro verranno rimosse.]=]
L["Delete preset \"%s\"? Anything using it reverts to Default."] = "Eliminare la preimpostazione \"%s\"? Tutto ciò che la utilizza tornerà a Predefinito."
L["Delete Profile"] = "Elimina profilo"
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = [=[Eliminare il profilo '%s'?

Questa operazione non può essere annullata.]=]
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = [=[Eliminare il profilo '%s'?

Questa operazione non può essere annullata.]=]
L["Delete Step"] = "Elimina passaggio"
L["Delete Template"] = "Elimina modello"
L["Delete template \"%s\"? Anything using it reverts to Default."] = "Eliminare il modello \"%s\"? Tutto ciò che lo utilizza tornerà a Predefinito."
L["Delete Text Element"] = "Elimina elemento di testo"
L["Delete this text element?"] = "Eliminare questo elemento di testo?"
L["Deleted Filter"] = "Filtro eliminato"
L["Deleted profile: %s"] = "Profilo eliminato: %s"
L["Demon Hunter"] = "Cacciatore di Demoni"
L["Desaturate When Missing"] = "Desatura quando mancante"
L["Description"] = "Descrizione"
L["Description (optional)"] = "Descrizione (opzionale)"
L["Detailed"] = "Dettagliato"
L["dev build"] = "build di sviluppo"
L["Dev tools (alpha/beta builds only)"] = "Strumenti sviluppatore (solo build alpha/beta)"
L["DF Chase"] = "Inseguimento DF"
L["DF Dash"] = "Trattino DF"
L["DF Flash"] = "Lampo DF"
L["DF Pixel"] = "Pixel DF"
L["DF Proc"] = "Proc DF"
L["DF Pulsate"] = "Pulsazione DF"
L["DF Smooth"] = "Fluido DF"
L["DF Stops"] = "Soste DF"
L["Dialog"] = "Dialogo"
L["Different color in pandemic window"] = "Colore diverso nella finestra pandemia"
L["Dims the frame underneath the wash so the dispel colour reads cleanly over a bright class colour or a busy health bar."] = "Scurisce il riquadro sotto la tinta così il colore della dissoluzione si legge chiaramente anche su un colore di classe brillante o una barra salute affollata."
L["Direct API"] = "API Diretta"
L["Direction"] = "Direzione"
L["Disable"] = "Disattiva"
L["Disable (set to false)"] = "Disattiva (imposta su falso)"
L["Disable Blizzard Party Frames"] = "Disattiva riquadri di gruppo Blizzard"
L["Disable Blizzard Raid Frames"] = "Disattiva riquadri incursione Blizzard"
L["Disable Buffs"] = "Disattiva benefici"
L["Disable in Combat"] = "Disattiva in combattimento"
L["Disable in PvP"] = "Disattiva in PvP"
L["Disable Only While Flying"] = "Disattiva solo mentre voli"
L["Disable only while flying"] = "Disattiva solo mentre voli"
L["Disable Overlay"] = "Disattiva sovrapposizione"
L["Disable Test Mode"] = "Disattiva modalità di prova"
L["Disable this if you want to use the same profile"] = "Disattiva questa opzione se vuoi usare lo stesso profilo"
L["Disable While Mounted"] = "Disattiva mentre sei in sella"
L["Disable while mounted/flying"] = "Disattiva mentre sei in sella o in volo"
L["Disabled"] = "Disattivato"
L["disabled"] = "disattivato"
L["Disabled — WoW API Change"] = "Disattivato — Modifica API di WoW"
L[ [=[Disabling or enabling the Blizzard frames requires a UI reload to take full effect.

Reload now?]=] ] = [=[Disattivare o attivare i riquadri di Blizzard richiede un ricaricamento dell’interfaccia per avere pieno effetto. 

Ricaricare ora?]=]
L[ [=[Disabling or enabling the Blizzard frames requires a UI reload to take full effect.

Reload now?]=] ] = [=[Disattivare o attivare i riquadri di Blizzard richiede un ricaricamento dell’interfaccia per avere pieno effetto. 

Ricaricare ora?]=]
L["Discovered"] = "Scoperto"
L["Disease"] = "Malattia"
L["Dispel"] = "Dissoluzione"
L["Dispel Border Inset"] = "Rientro bordo dissoluzione"
L["Dispel Detection"] = "Rilevamento dissoluzione"
L["Dispel Overlay"] = "Sovrapposizione dissoluzione"
L["Dispel Overlay Alpha"] = "Opacità sovrapposizione dissoluzione"
L["Dispel overlay binds and colour resolution"] = "Assegnazioni sovrapposizione dissoluzione e risoluzione colore"
L["Dispel Overlays"] = "Sovrapposizioni dissoluzione"
L["Dispel Symbol"] = "Simbolo dissoluzione"
L["Dispel Text"] = "Testo dissoluzione"
L["Dispel Type Colors"] = "Colori per tipo di dissoluzione"
L["Dispel Type Icon"] = "Icona tipo di dissoluzione"
L["Dispellable By Me"] = "Dissolvibile da me"
L["Dispellable By Me only lights up debuffs your current spec can actually remove. All Dispellable lights up every removable debuff, including ones for someone else to handle."] = "Dissolvibile da me accende solo le penalità che la tua specializzazione attuale può effettivamente rimuovere. Tutte dissolvibili accende ogni penalità rimovibile, incluse quelle che deve gestire qualcun altro."
L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled."] = "Dissolvibile da me: solo le penalità che puoi dissolvere. Tutte dissolvibili: qualsiasi penalità che può essere dissolta."
L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled. Any Dispel Type: every debuff with a dispel type, even ones that cannot be dispelled."] = "Dissolvibile da me: solo le penalità che puoi dissolvere. Tutte dissolvibili: qualsiasi penalità che può essere dissolta. Qualsiasi tipo di dissoluzione: ogni penalità con un tipo di dissoluzione, anche quelle che non possono essere dissolte."
L["Dispellable Debuffs"] = "Penalità dissolvibili"
L["Display"] = "Visualizzazione"
L["Display labels above or beside each raid group."] = "Mostra le etichette sopra o accanto a ciascun gruppo dell’incursione."
L["Display Mode"] = "Modalità di visualizzazione"
L["DISPLAYS"] = "VISUALIZZAZIONI"
L["Displays class-specific resources (Holy Power, Chi, Combo Points, Soul Shards, Arcane Charges, Essence) as colored pips on your player frame."] = "Mostra le risorse specifiche della classe (potere sacro, chi, punti combo, frammenti d’anima, cariche arcane, essenza) come indicatori colorati sull’interfaccia del giocatore."
L["DND"] = "OCC"
L["Does NOT work in Mythic+ keystones. In combat, results may be slightly delayed."] = "Non funziona nelle Chiavi del Potere (Mitica+). In combattimento, i risultati potrebbero essere leggermente ritardati."
L["doesn't have a profile assigned."] = "non ha un profilo assegnato."
L["Done"] = "Fatto"
L["Don't show this warning again"] = "Non mostrare più questo avviso"
L["Down"] = "Giù"
L["DPS"] = "DPS"
L["DPS Icon Path"] = "Percorso icona DPS"
L["Drag"] = "Trascina"
L["Drag to move"] = "Trascina per spostare"
L["Drag to reorder groups. Top = first."] = "Trascina per riordinare i gruppi. In alto = primo."
L["Drag to reorder. Top = first."] = "Trascina per riordinare. In alto = primo."
L["Draw above frame border"] = "Disegna sopra il bordo del riquadro"
L["Drop on an anchor point to move %s"] = "Rilascia su un punto di ancoraggio per spostare %s"
L["Drop on an anchor point to place %s"] = "Rilascia su un punto di ancoraggio per posizionare %s"
L["Druid"] = "Druido"
L["Dungeons"] = "Spedizioni"
L["Duplicate"] = "Duplica"
L["Duplicate Current"] = "Duplica corrente"
L["Duplicated profile '%s' to '%s'."] = "Duplicato profilo '%s' in '%s'."
L["Duration"] = "Durata"
L["Duration & stack display"] = "Durata e visualizzazione degli accumuli"
L["Duration Anchor"] = "Ancoraggio durata"
L["Duration Bar"] = "Barra durata"
L["Duration Color"] = "Colore durata"
L["Duration Font"] = "Carattere durata"
L["Duration Format"] = "Formato durata"
L["Duration in seconds for the Pull Timer quick action."] = "Durata in secondi dell’azione rapida del timer di ingaggio."
L["Duration Offset X"] = "Scostamento X della durata"
L["Duration Offset Y"] = "Scostamento Y della durata"
L["Duration Outline"] = "Contorno della durata"
L["Duration Position"] = "Posizione della durata"
L["Duration Scale"] = "Scala della durata"
L["Duration Text"] = "Testo della durata"
L["Duration Text Color"] = "Colore del testo della durata"
L["Each display picks its own filters on its own page — the Buff Bar, the Defensive Icon, and Aura Designer groups. This line lists the ones using it now, across both Party and Raid."] = "Ogni visualizzazione sceglie i propri filtri nella propria pagina — la Barra benefici, l’Icona difensiva e i gruppi di Progettazione aure. Questa riga elenca quelli attualmente in uso, sia in Gruppo che in Incursione."
L["Echo to Chat"] = "Ripeti in chat"
L["Edge Glow (All Sides)"] = "Bagliore bordo (tutti i lati)"
L["Edit"] = "Modifica"
L["Edit Binding"] = "Modifica assegnazione"
L["Edit Copy"] = "Modifica copia"
L["Edit Layout"] = "Modifica disposizione"
L["Edit Layout Range"] = "Modifica intervallo della disposizione"
L["Edit Macro"] = "Modifica macro"
L["Edit Settings"] = "Modifica impostazioni"
L["Edit Steps"] = "Modifica passaggi"
L["Edit this filter"] = "Modifica questo filtro"
L["Editing"] = "Modifica in corso"
L["Editing built-in filter"] = "Modifica filtro integrato"
L["Editing custom filter"] = "Modifica filtro personalizzato"
L["Editing:"] = "Modifica:"
L["Editing: %s"] = "Modifica: %s"
L["Edits apply there too."] = "Le modifiche si applicano anche lì."
L["Effects"] = "Effetti"
L["Ellipsis"] = "Puntini di sospensione"
L["Ellipsis (...)"] = "Puntini di sospensione (...)"
L["Empty import string"] = "Stringa di importazione vuota"
L["Enable"] = "Attiva"
L["Enable (set to true)"] = "Attiva (imposta su vero)"
L["Enable AFK Icon"] = "Attiva icona Assente"
L["Enable Alert When Expiring"] = "Attiva avviso alla scadenza"
L["Enable Anyway"] = "Attiva comunque"
L["Enable Aura Designer"] = "Attiva progettazione aure"
L["Enable BG Carrier Icon"] = "Attiva icona portatore CdB"
L["Enable Binding Tooltips"] = "Attiva descrizioni delle assegnazioni"
L["Enable Boss Debuffs"] = "Attiva penalità dei boss"
L["Enable Buff Tooltips"] = "Attiva descrizioni dei benefici"
L["Enable Buff-Dropped Sound"] = "Attiva suono beneficio rimosso"
L["Enable Buffs"] = "Attiva benefici"
L["Enable Class Power Pips"] = "Attiva indicatori del potere di classe"
L["Enable Combat Icon"] = "Attiva icona combattimento"
L["Enable Custom Sorting"] = "Attiva ordinamento personalizzato"
L["Enable Dead Fade"] = "Attiva dissolvenza per i morti"
L["Enable Debuff Tooltips"] = "Attiva descrizioni delle penalità"
L["Enable Debug Logging"] = "Attiva registrazione debug"
L["Enable Defensive Icon"] = "Attiva icona difensiva"
L["Enable Defensive Icon Tooltips"] = "Attiva descrizioni icona difensiva"
L["Enable Dispel Overlay"] = "Attiva sovrapposizione dissoluzione"
L["Enable Duration Bar"] = "Attiva barra durata"
L["Enable Element-Specific Alpha"] = "Attiva opacità specifica per elemento"
L["Enable Expiring"] = "Attiva scadenza"
L["Enable Expiring Indicators"] = "Attiva indicatori di scadenza"
L["Enable Frame Border Overlay"] = "Attiva sovrapposizione bordo del riquadro"
L["Enable Frame Tooltips"] = "Attiva suggerimenti riquadro"
L["Enable Group Labels"] = "Attiva etichette gruppo"
L["Enable Heal Prediction"] = "Attiva previsione cura"
L["Enable Health Threshold Fade"] = "Attiva dissolvenza per soglia salute"
L["Enable Leader Icon"] = "Attiva icona capogruppo"
L["Enable Missing Buff Icon"] = "Attiva icona dei benefici mancanti"
L["Enable Missing Trigger"] = "Attiva attivatore mancante"
L["Enable Nicknames"] = "Attiva soprannomi"
L["Enable Offscreen Nameplates"] = "Attiva barre fuori schermo"
L["Enable Overlay"] = "Attiva sovrapposizione"
L["Enable Party Frames"] = "Attiva riquadri di gruppo"
L["Enable Permanent Mover"] = "Attiva spostamento permanente"
L["Enable Personal Targeted Spells"] = "Attiva incantesimi mirati personali"
L["Enable Pet Frames"] = "Attiva riquadri famiglio"
L["Enable Phased Icon"] = "Attiva icona di fase"
L["Enable Ping Icon"] = "Attiva icona ping"
L["Enable Raid Auto-Switching Layouts"] = "Attiva cambio automatico delle disposizioni dell’incursione"
L["Enable Raid Frames"] = "Attiva riquadri incursione"
L["Enable Raid Role Icon"] = "Attiva icona del ruolo nell’incursione"
L["Enable Raid Target Icon"] = "Attiva icona bersaglio dell’incursione"
L["Enable Ready Check Icon"] = "Attiva icona appello"
L["Enable Resource Bar"] = "Attiva barra delle risorse"
L["Enable Resurrection Icon"] = "Attiva icona di resurrezione"
L["Enable Resurrection Icon Tooltips"] = "Attiva descrizioni icona di resurrezione"
L["Enable Sound Alert"] = "Attiva avviso sonoro"
L["Enable Spec Auto-Switch"] = "Attiva cambio automatico della specializzazione"
L["Enable Stack-Gained Sound"] = "Attiva suono accumulo ottenuto"
L["Enable Status Text"] = "Attiva testo di stato"
L["Enable Summon Icon"] = "Attiva icona di evocazione"
L["Enable Target Marker Icon"] = "Attiva icona indicatore bersaglio"
L["Enable Targeted Spells"] = "Attiva incantesimi mirati"
L["Enable Test Mode"] = "Attiva modalità di prova"
L["Enable Text Designer"] = "Attiva progettazione testo"
L["Enable the checkbox above to use"] = "Attiva la casella sopra per utilizzare"
L["Enable those only while reproducing a layout or sorting bug."] = "Attivali solo mentre riproduci un bug di disposizione o ordinamento."
L["Enable Vehicle Icon"] = "Attiva icona del veicolo"
L["enabled"] = "attivato"
L["Enabled"] = "Attivato"
L["Enabled filters are combined â buffs matching any selected filter will be shown."] = "I filtri attivati vengono combinati — verranno mostrati i benefici corrispondenti a qualsiasi filtro selezionato."
L["Enabled filters are combined â debuffs matching any selected filter will be shown."] = "I filtri attivati vengono combinati — verranno mostrate le penalità corrispondenti a qualsiasi filtro selezionato."
L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = [=[Attivato: giocatori organizzati per gruppi incursione (1-8). 
Disattivato: tutti i giocatori in una griglia unica.]=]
L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = [=[Attivato: giocatori organizzati per gruppi incursione (1-8). 
Disattivato: tutti i giocatori in una griglia unica.]=]
L[ [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=] ] = [=[Attivare o disattivare una modalità riquadro richiede un ricaricamento dell’interfaccia per avere effetto.
 
Ricaricare ora?]=]
L[ [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=] ] = [=[Attivare o disattivare una modalità riquadro richiede un ricaricamento dell’interfaccia per avere effetto.
 
Ricaricare ora?]=]
L["End"] = "Fine"
L["END"] = "FINE"
L["End (Right/Bottom)"] = "Fine (destra/sotto)"
L["End of Group"] = "Fine del gruppo"
L["Ends with"] = "Termina con"
L["Ends with: matches any character whose name ends with this text."] = "Termina con: corrisponde a qualsiasi personaggio il cui nome termina con questo testo."
L["Energy"] = "Energia"
L["Enter a layout name"] = "Inserisci un nome per la disposizione"
L["Enter a profile name"] = "Inserisci un nome per il profilo"
L["Enter a spell name above..."] = "Inserisci il nome di un incantesimo sopra..."
L["Enter a valid spell ID."] = "Inserisci un ID incantesimo valido."
L["Enter any spell ID for range checking. Press Enter to apply. Leave empty to use dropdown selection."] = "Inserisci qualsiasi ID di incantesimo per il controllo della distanza. Premi Invio per applicare. Lascia vuoto per usare la selezione a menu."
L["Enter name for copy of '%s':"] = "Inserisci il nome per la copia di '%s':"
L["Enter new name for '%s':"] = "Inserisci un nuovo nome per '%s':"
L["Enter new profile name:"] = "Inserisci un nuovo nome per il profilo:"
L["Enter WoW texture paths (file extensions are stripped automatically). Leave empty to use DF Icons as fallback."] = "Inserisci i percorsi delle trame di WoW (le estensioni dei file vengono rimosse automaticamente). Lascia vuoto per usare le icone DF come alternativa."
L["Equipment Slots"] = "Slot equipaggiamento"
L["Error: %s"] = "Errore: %s"
L["Errors Only"] = "Solo errori"
L["Evoker"] = "Evocatore"
L["Exact name"] = "Nome esatto"
L["Exact: matches only this character. Add a realm as Name-Realm."] = "Esatto: corrisponde solo a questo personaggio. Aggiungi un regno come Nome-Regno."
L["Exclamation Mark"] = "Punto esclamativo"
L["Exclude Self"] = "Escludi te stesso"
L["Exit Editing"] = "Esci modifica"
L["Expand sections to toggle features. Click label text to jump to its settings page."] = "Espandi le sezioni per attivare le funzionalità. Clicca sul testo dell’etichetta per passare alla relativa pagina delle impostazioni."
L["Expiration"] = "Scadenza"
L["Expiration and Pandemic are both set to Tint. They cover the same area, so only one will ever be seen."] = "Scadenza e Pandemia sono entrambe impostate su Tinta. Coprono la stessa area, quindi se ne vedrà solo una."
L["Expiration and Pandemic both draw a border at this inset. Give one of them a different Inset to show both at once."] = "Scadenza e Pandemia disegnano entrambe un bordo a questo rientro. Assegna a una delle due un Rientro diverso per mostrarle entrambe contemporaneamente."
L["Expire Alert"] = "Avviso di scadenza"
L["Expiring"] = "In scadenza"
L["Expiring Alpha"] = "Opacità in scadenza"
L["Expiring Alpha Override"] = "Sovrascrittura opacità in scadenza"
L["Expiring Animation"] = "Animazione scadenza"
L["Expiring Animation Frequency"] = "Frequenza animazione scadenza"
L["Expiring Border Alpha"] = "Opacità bordo scadenza"
L["Expiring Border Color"] = "Colore bordo scadenza"
L["Expiring Border Inset"] = "Rientro bordo scadenza"
L["Expiring Border Thickness"] = "Spessore bordo scadenza"
L["Expiring Color"] = "Colore in scadenza"
L["Expiring Color Override"] = "Sovrascrittura colore in scadenza"
L["Expiring Effects"] = "Effetti scadenza"
L["Expiring Fill Color"] = "Colore riempimento scadenza"
L["Expiring Indicator"] = "Indicatore di scadenza"
L["Expiring indicator tracks the trigger with the least time remaining."] = "L’indicatore di scadenza segue l’attivatore con il tempo rimanente più basso."
L["Expiring indicator tracks the trigger with the most time remaining."] = "L’indicatore di scadenza segue l’attivatore con il tempo rimanente più alto."
L["Expiring Threshold (%)"] = "Soglia di scadenza (%)"
L["Expiring Threshold (seconds)"] = "Soglia di scadenza (secondi)"
L["Export"] = "Esporta"
L["Export Failed"] = "Esportazione non riuscita"
L["Export failed. Please try again or check for errors."] = "Esportazione fallita. Riprova o controlla eventuali errori."
L["Export failed: %s"] = "Esportazione non riuscita: %s"
L["Export Filter"] = "Esporta filtro"
L["Export for"] = "Esporta per"
L["Export Profile"] = "Esporta profilo"
L["Export Settings"] = "Esporta impostazioni"
L["Export Wizard"] = "Procedura guidata di esportazione"
L["External"] = "Esterno"
L["External API callback fires (OnFramesSorted, etc.)"] = "Chiamate di callback dell’API esterna (OnFramesSorted, ecc.)"
L["External Defensives"] = "Difensivi esterni"
L["Externals First"] = "Esterne per prime"
L["Externals First: defensives cast on this player by others show first, their own last. Most Urgent: soonest to expire first."] = "Esterne per prime: le difensive lanciate su questo giocatore da altri vengono mostrate per prime, le proprie per ultime. Più urgenti: quelle in scadenza prima vengono mostrate per prime."
L["Faction"] = "Fazione"
L["Fade frames or elements when a unit's health is above the set threshold (e.g. 100% or 80%)."] = "Sfuma i riquadri o gli elementi quando la salute di un'unità è al di sopra della soglia impostata (es. 100% o 80%)."
L["Fade Out Duration"] = "Durata dissolvenza"
L["Fading"] = "Dissolvenza"
L["Failed to decode import data"] = "Impossibile decodificare i dati di importazione"
L["Failed to install hook (already hooked or API not available)"] = "Impossibile installare l’hook (già agganciato o API non disponibile)"
L["Favourite"] = "Preferito"
L["FD"] = "MA"
L["Fill Color"] = "Colore riempimento"
L["Fill Direction"] = "Direzione riempimento"
L["Fill Pulsate"] = "Riempimento pulsante"
L["Filter"] = "Filtro"
L["Filter Designer"] = "Progettazione filtri"
L["Filter Group"] = "Gruppo di filtri"
L["Filter Groups and Debuff Groups. Their icons come from a filter rather than being placed one by one, so a tooltip is the only way to see what each one is."] = "Gruppi di filtri e Gruppi di penalità. Le loro icone provengono da un filtro invece di essere posizionate una per una, quindi una descrizione è l’unico modo per vedere cosa contiene ciascuno."
L["Filter Name"] = "Nome filtro"
L["Filter registry: custom filter import, scrub and reference rewrites"] = "Registro filtri: importazione filtri personalizzati, pulizia e riscrittura dei riferimenti"
L["FILTERS"] = "FILTRI"
L["Finish"] = "Termina"
L["First Party Frame"] = "Primo riquadro di gruppo"
L["First question"] = "Prima domanda"
L["First Raid Frame"] = "Primo riquadro incursione"
L["First Unit"] = "Prima unità"
L["Fixed"] = "Fisso"
L["Fixed at 20 players (Mythic)"] = "Fissato a 20 giocatori (Mitico)"
L["Flash"] = "Lampo"
L["Flash Speed"] = "Velocità lampo"
L["Flat Grid Settings"] = "Impostazioni griglia piatta"
L["Flat raid layout and sorting"] = "Disposizione e ordinamento incursione semplificato"
L["Floating Bar"] = "Barra galleggiante"
L["Floating Bar Anchor"] = "Ancoraggio barra galleggiante"
L["Floating Bar Position"] = "Posizione barra galleggiante"
L["Focus"] = "Focus"
L["Focus → Mouseover → Target"] = "Focus → Passaggio mouse → Bersaglio"
L["Follow"] = "Segui"
L["Follows one of your filters"] = "Segue uno dei tuoi filtri"
L["Font"] = "Carattere"
L["Font Outline"] = "Contorno carattere"
L["Font Settings"] = "Impostazioni carattere"
L["Font settings for icons displayed as text (Summon, Res, AFK, etc.)"] = "Impostazioni del carattere per le icone visualizzate come testo (evoca, rianima, assente, ecc.)"
L["Font Size"] = "Dimensione carattere"
L["Font sizes are not changed. Adjust sizes in each element's page."] = "Le dimensioni dei caratteri non vengono modificate. Regola le dimensioni nella pagina di ciascun elemento."
L["Font used for this settings panel. Does not affect in-game frame text — use the Health Text, Name Text, and Status Text pages for those."] = "Carattere usato per questo pannello delle impostazioni. Non influisce sul testo dei riquadri in gioco: usa le pagine Testo salute, Testo nome e Testo stato per quello."
L["Font used for this settings panel. Does not affect in-game frame text — use the Text Designer for those."] = "Carattere usato per questo pannello delle impostazioni. Non influisce sul testo dei riquadri in gioco: usa Progettazione testo per quello."
L["for all your loadouts."] = "per tutte le tue configurazioni."
L["For expiry colour, set the %s in Appearance."] = "Per il colore di scadenza, imposta %s in Aspetto."
L["For expiry colour, set the %s in Texture & Colors."] = "Per il colore di scadenza, imposta %s in Texture e colori."
L["For items/macros that need @cursor, @mouseover, etc. Consumes the keybind and prevents action bar use."] = "Per oggetti/macro che richiedono @cursore, @mouseover, ecc. Consuma il tasto di scelta rapida e ne impedisce l'uso sulla barra azioni."
L["For nameplates & world units. %sDoes not work with action bar binds.%s"] = "Per le barre e le unità del mondo. %sNon funziona con le assegnazioni delle barre azioni.%s"
L["Format"] = "Formato"
L["Frame"] = "Riquadro"
L["Frame Alpha"] = "Opacità del riquadro"
L["Frame Alpha (Above Threshold)"] = "Opacità del riquadro (sopra soglia)"
L["Frame Alpha (Out of Range)"] = "Opacità del riquadro (fuori portata)"
L["Frame Alpha (Out of Range, In Combat)"] = "Alpha riquadro (fuori portata, in combattimento)"
L["Frame Alpha (Out of Range, Out of Combat)"] = "Alpha riquadro (fuori portata, fuori dal combattimento)"
L["Frame Border Overlay"] = "Sovrapposizione bordo del riquadro"
L["Frame Count"] = "Numero riquadri"
L["Frame Display"] = "Visualizzazione riquadro"
L["Frame Fade"] = "Dissolvenza riquadro"
L["Frame Growth"] = "Crescita del riquadro"
L["Frame Height"] = "Altezza del riquadro"
L["Frame Layout"] = "Disposizione riquadro"
L["Frame Level"] = "Livello di profondità del riquadro"
L["Frame Level Offset"] = "Scostamento livello di profondità del riquadro"
L["Frame Modes"] = "Modalità riquadro"
L["Frame opacity when health is above the threshold."] = "Opacità del riquadro quando la salute è sopra la soglia."
L["Frame opacity while you are out of combat. The preview shows this value while you configure it."] = "Opacità del riquadro mentre sei fuori dal combattimento. L'anteprima mostra questo valore mentre lo configuri."
L["Frame Padding"] = "Margine del riquadro"
L["FRAME PREVIEW"] = "ANTEPRIMA RIQUADRO"
L["Frame Scale"] = "Scala del riquadro"
L["Frame Size"] = "Dimensione del riquadro"
L["Frame size, spacing, growth direction, container resize"] = "Dimensione riquadro, spaziatura, direzione di crescita, ridimensionamento contenitore"
L["Frame Spacing"] = "Spaziatura del riquadro"
L["Frame Strata"] = "Strati del riquadro"
L["Frame Style"] = "Stile riquadro"
L["Frame Tooltips"] = "Descrizioni del riquadro"
L["Frame Type"] = "Tipo riquadro"
L["Frame Width"] = "Larghezza del riquadro"
L["Frame-Level Effect"] = "Effetto a livello di profondità"
L["FRAME-LEVEL EFFECTS"] = "EFFETTI A LIVELLO DI PROFONDITÀ DEL RIQUADRO"
L["Frames & Layout"] = "Riquadri e disposizione"
L["Frames centered on screen."] = "Riquadri centrati sullo schermo."
L["Frames Grow From"] = "I riquadri crescono da"
L["Frames locked."] = "Riquadri bloccati."
L["Frames unlocked. Drag to move, right-click to lock."] = "Riquadri sbloccati. Trascina per spostare, clic destro per bloccare."
L["Frames: %s"] = "Riquadri: %s"
L[ [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=] ] = [=[Addon FrameSort rilevato. Attiva per consentire a FrameSort di controllare l'ordinamento dei riquadri. 

%sSperimentale:%s Questa funzionalità è nuova e potrebbe non funzionare perfettamente in tutti gli scenari. Segnala eventuali problemi.]=]
L[ [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=] ] = [=[Addon FrameSort rilevato. Attiva per consentire a FrameSort di controllare l'ordinamento dei riquadri. 

%sSperimentale:%s Questa funzionalità è nuova e potrebbe non funzionare perfettamente in tutti gli scenari. Segnala eventuali problemi.]=]
L["FrameSort addon integration"] = "Integrazione con l’addon FrameSort"
L["FrameSort Integration"] = "Integrazione FrameSort"
L["Friendly Boss NPCs"] = "PNG amici boss"
L["Friendly Only"] = "Solo amichevoli"
L["Friends"] = "Amici"
L["From a Filter"] = "Da un filtro"
L["From Center"] = "Dal centro"
L["Full"] = "Completo"
L["Full customisation. Does not cover boss debuffs (private auras)."] = "Personalizzazione completa. Non copre le penalità dei boss (aure private)."
L["Full Frame"] = "Riquadro intero"
L["Fully Combat Safe: Frames will update normally during combat."] = "Completamente sicuro in combattimento: I riquadri si aggiorneranno normalmente durante il combattimento."
L["Fury"] = "Furia"
L["G1"] = "G1"
L["Gaining Aggro Text"] = "Testo acquisizione minaccia"
L["Game Default"] = "Predefinito di gioco"
L["Gap"] = "Spazio"
L["Gap between one column of groups and the column beside it."] = "Spazio tra una colonna di gruppi e la colonna accanto."
L["Gap between one group and the next along the same row."] = "Spazio tra un gruppo e il successivo sulla stessa riga."
L["Gap between one group and the next down the same column."] = "Spazio tra un gruppo e il successivo lungo la stessa colonna."
L["Gap between one row of groups and the row below it."] = "Spazio tra una riga di gruppi e la riga sottostante."
L["Gap Between Pips"] = "Spaziatura tra gli indicatori"
L["General"] = "Generale"
L["General Import"] = "Importazione generale"
L["General Imports"] = "Importazioni generali"
L["Generate Export String"] = "Genera stringa di esportazione"
L["Gets its own independent border overlay. Multiple custom borders can be visible at the same time."] = "Riceve la propria sovrapposizione bordo indipendente. Più bordi personalizzati possono essere visibili contemporaneamente."
L["Ghost"] = "Fantasma"
L["Give this aura its own border"] = "Assegna a questa aura un bordo proprio"
L["Global"] = "Globale"
L["Global Defaults"] = "Valori predefiniti globali"
L["Global Font Settings"] = "Impostazioni carattere globali"
L["Global Fonts"] = "Caratteri globali"
L["Global Frame Fade"] = "Dissolvenza riquadro globale"
L["Global Keybind:"] = "Tasto rapido globale:"
L["Global: "] = "Globale: "
L["Glow"] = "Bagliore"
L["Glow (ADD)"] = "Bagliore (ADD)"
L["Glow Alpha"] = "Opacità bagliore"
L["Glow Color"] = "Colore bagliore"
L["Glow Style"] = "Stile bagliore"
L["Glyph"] = "Glifo"
L["Go Back"] = "Torna Indietro"
L["Goes to: %s"] = "Porta a: %s"
L["Gradient"] = "Gradiente"
L["Gradient Color Alpha"] = "Opacità colore gradiente"
L["Gradient Direction"] = "Direzione sfumatura"
L["Gradient End Color"] = "Colore finale gradiente"
L["Gradient End Colour"] = "Colore finale sfumatura"
L["Gradient Intensity"] = "Intensità del gradiente"
L["Gradient Opacity"] = "Opacità del gradiente"
L["Gradient Position"] = "Posizione del gradiente"
L["Gradient Size"] = "Dimensione del gradiente"
L["Gradient Start Color"] = "Colore iniziale gradiente"
L["Gradient Start Colour"] = "Colore iniziale sfumatura"
L["Gray"] = "Grigio"
L["Green"] = "Verde"
L["Grid"] = "Griglia"
L["Grid Alignment"] = "Allineamento griglia"
L["Grid Layout"] = "Disposizione a griglia"
L["Grid Size"] = "Dimensione griglia"
L["Group"] = "Gruppo"
L["Group %d"] = "Gruppo %d"
L["Group %d Slot %d"] = "Gruppo %d, slot %d"
L["Group %d Slot %d (header)"] = "Gruppo %d, slot %d (intestazione)"
L["Group 1"] = "Gruppo 1"
L["Group Alignment"] = "Allineamento gruppo"
L["Group composition changes, throttling, sorting decisions"] = "Modifiche alla composizione del gruppo, limitazione, decisioni di ordinamento"
L["Group Display Order"] = "Ordine visualizzazione gruppo"
L["Group Frames"] = "Riquadri di gruppo"
L["Group Labels"] = "Etichette gruppo"
L[ [=[Group labels are not available in Flat Grid layout.

Enable 'Use Group-Based Layout' in Frame settings
to use group labels.]=] ] = [=[Le etichette dei gruppi non sono disponibili nella disposizione a griglia piatta. 

Attiva ‘Usa disposizione basata sui gruppi’ nelle impostazioni dei riquadri per utilizzare le etichette dei gruppi.]=]
L[ [=[Group labels are not available in Flat Grid layout.

Enable 'Use Group-Based Layout' in Frame settings
to use group labels.]=] ] = [=[Le etichette dei gruppi non sono disponibili nella disposizione a griglia piatta. 

Attiva ‘Usa disposizione basata sui gruppi’ nelle impostazioni dei riquadri per utilizzare le etichette dei gruppi.]=]
L[ [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=] ] = [=[Le etichette dei gruppi sono disponibili solo per i riquadri dell’incursione. 

Passa alla modalità Incursione usando l’interruttore in alto nel pannello delle impostazioni per configurare le etichette dei gruppi.]=]
L[ [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=] ] = [=[Le etichette dei gruppi sono disponibili solo per i riquadri dell’incursione. 

Passa alla modalità Incursione usando l’interruttore in alto nel pannello delle impostazioni per configurare le etichette dei gruppi.]=]
L["Group Layout Settings"] = "Impostazioni disposizione gruppi"
L["GROUP NAME"] = "NOME GRUPPO"
L["Group Number"] = "Numero gruppo"
L["Group Position"] = "Posizione del gruppo"
L["Group Roster"] = "Elenco del gruppo"
L["Group Settings"] = "Impostazioni del gruppo"
L["Group Spacing"] = "Spaziatura tra gruppi"
L["Group Visibility"] = "Visibilità del gruppo"
L["Group X Offset"] = "Scostamento X del gruppo"
L["Group Y Offset"] = "Scostamento Y del gruppo"
L["Groups"] = "Gruppi"
L["Groups Anchor"] = "Ancoraggio gruppi"
L["Groups Before Wrap"] = "Gruppi prima di andare a capo"
L["Groups Grow From"] = "Crescita gruppi da"
L["Groups of debuffs picked by category — boss, crowd control, dispellable and so on — rather than one spell at a time."] = "Gruppi di penalità scelti per categoria — boss, controllo della folla, dissolvibili e così via — invece che un incantesimo alla volta."
L["Groups Per Column"] = "Gruppi per colonna"
L["Groups Per Row"] = "Gruppi per riga"
L["Grow"] = "Cresci"
L["GROWTH"] = "CRESCITA"
L["Growth"] = "Crescita"
L["Growth Direction"] = "Direzione della crescita"
L["GUI reset to default size, scale, and position."] = "L’interfaccia grafica è stata reimpostata alle dimensioni, scala e posizione predefinite."
L["Guided setup for configuring which buffs and debuffs appear on your frames."] = "Configurazione guidata per scegliere quali benefici e penalità vengono mostrati sui riquadri."
L["Guided setup for the frame border overlay that highlights boss debuffs."] = "Configurazione guidata per scegliere quali benefici e penalità vengono mostrati sui riquadri."
L["Guild"] = "Gilda"
L["Handle Color"] = "Colore maniglia"
L["Handle Height"] = "Altezza maniglia"
L["Handle is invisible until you hover over it. Fades in and out smoothly."] = "La maniglia è invisibile finché non ci passi sopra il mouse. Appare e scompare in modo graduale."
L["Handle Position"] = "Posizione maniglia"
L["Handle Width"] = "Larghezza maniglia"
L["Harmful"] = "Dannoso"
L["Has Aggro Text"] = "Testo minaccia presente"
L[ [=[Having multiple click-casting addons enabled
may cause conflicts and unexpected behavior.

%sUse at your own risk!%s]=] ] = [=[Avere più addon per il lancio con clic attivi può causare conflitti e comportamenti imprevisti.

%sUsalo a tuo rischio!%s ]=]
L[ [=[Having multiple click-casting addons enabled
may cause conflicts and unexpected behavior.

%sUse at your own risk!%s]=] ] = [=[Avere più addon per il lancio con clic attivi può causare conflitti e comportamenti imprevisti.

%sUsalo a tuo rischio!%s ]=]
L["Having trouble with buffs or debuffs? Run the setup wizard for guided help."] = "Hai problemi con i benefici o le penalità? Avvia la procedura guidata per ricevere assistenza nella configurazione."
L["Header show/hide and state-driver changes"] = "Comparsa/scomparsa dell’intestazione e cambi di stato"
L["Heal Absorb"] = "Assorbimento cura"
L["Heal Absorb Amount"] = "Quantità assorbimento cure"
L["Heal Prediction"] = "Previsione cure"
L["Heal Prediction Color"] = "Colore previsione cure"
L["Healer"] = "Guaritore"
L["Healer Icon Path"] = "Percorso icona guaritore"
L["Healers"] = "Guaritori"
L["Healing"] = "Cura"
L["Health"] = "Salute"
L["Health Bar"] = "Barra della salute"
L["Health Bar Alpha"] = "Opacità barra della salute"
L["Health Bar Color"] = "Colore barra della salute"
L["Health Bar Texture"] = "Trama della barra della salute"
L["Health bar value writes, including Reduced Max Health"] = "Scritture del valore della barra salute, inclusa Salute massima ridotta"
L["Health Deficit"] = "Salute mancante"
L["Health Format"] = "Formato salute"
L["Health Gradient"] = "Gradiente salute"
L["Health Text"] = "Testo salute"
L["Health Text Alpha"] = "Opacità testo salute"
L["Health Text Anchor"] = "Punto di ancoraggio del testo salute"
L["Health Text Color"] = "Colore testo salute"
L["Health Threshold (%)"] = "Soglia salute (%)"
L["Health Threshold Fading"] = "Dissolvenza soglia salute"
L["Health X Offset"] = "Scostamento X salute"
L["Health Y Offset"] = "Scostamento Y salute"
L["Height"] = "Altezza"
L["Height / Thickness"] = "Altezza / Spessore"
L["Helpful"] = "Utile"
L["Here's what we'll set up:"] = "Ecco cosa configureremo:"
L["Hex"] = "Hex"
L["Hidden"] = "Nascosto"
L["Hide % Symbol"] = "Nascondi il simbolo %"
L["Hide Above (seconds)"] = "Nascondi sopra (secondi)"
L["Hide Above Threshold"] = "Nascondi sopra la soglia"
L["Hide Auras"] = "Nascondi aure"
L["Hide Blizzard Party Frames"] = "Nascondi riquadri del gruppo di Blizzard"
L["Hide Blizzard Player Frame"] = "Nascondi riquadro del giocatore di Blizzard"
L["Hide Blizzard Raid Frames"] = "Nascondi riquadri dell'incursione di Blizzard"
L["Hide buffs from the buff bar when they are already displayed by the Defensive Bar or Aura Designer."] = "Nascondi i benefici dalla barra dei benefici quando sono già visualizzati nella barra difensiva o in progettazione aure."
L["Hide buffs whose total duration is longer than the threshold - e.g. hour-long food and flask buffs. Buffs with no duration (permanent auras) are also hidden while this is on."] = "Nascondi i benefici la cui durata totale supera la soglia — ad es. i benefici di cibo e fiaschette che durano un’ora. Anche i benefici senza durata (aure permanenti) vengono nascosti mentre questa opzione è attiva."
L["Hide buffs with no duration, such as auras that last until cancelled. Hide Long Buffs also hides these while it is on."] = "Nascondi i benefici senza durata, come le aure che durano finché non vengono annullate. Nascondi benefici lunghi nasconde anche questi mentre è attiva."
L["Hide Casts Targeting You"] = "Nascondi lanci mirati contro di te"
L["Hide Cooldown Swipe"] = "Nascondi animazione del recupero"
L["Hide debuffs whose total duration is longer than the threshold. Debuffs with no duration (permanent auras) are also hidden while this is on."] = "Nascondi le penalità la cui durata totale supera la soglia. Anche le penalità senza durata (aure permanenti) vengono nascoste mentre questa opzione è attiva."
L["Hide Drag Overlay"] = "Nascondi sovrapposizione trascinamento"
L["Hide duplicate buffs"] = "Nascondi benefici duplicati"
L["Hide Duplicate Buffs"] = "Nascondi benefici duplicati"
L["Hide Duplicate Debuffs"] = "Nascondi penalità duplicate"
L["Hide Duration Above Threshold"] = "Nascondi durata sopra la soglia"
L["Hide Duration on Permanent Auras"] = "Nascondi durata sulle aure permanenti"
L["Hide from Main Frames"] = "Nascondi dai riquadri principali"
L["Hide from Main Frames Tooltip"] = "Rimuove i membri bloccati di questo elenco dai riquadri principali del gruppo/incursione, in modo che vengano visualizzati solo in questo elenco. La modifica viene applicata fuori dal combattimento. L'impostazione dell'ordinamento dei riquadri viene mantenuta."
L["Hide Icon (Text Only)"] = "Nascondi icona (solo testo)"
L["Hide in Combat"] = "Nascondi in combattimento"
L["Hide In Combat"] = "Nascondi in combattimento"
L["Hide Intro Flash"] = "Nascondi lampo introduttivo"
L["Hide items when 0"] = "Nascondi elementi quando 0"
L["Hide Legacy Text"] = "Nascondi testo precedente"
L["Hide Long Buffs"] = "Nascondi benefici lunghi"
L["Hide Long Debuffs"] = "Nascondi penalità lunghe"
L["Hide Longer Than (minutes)"] = "Nascondi se più lungo di (minuti)"
L["Hide Mover"] = "Nascondi maniglia di spostamento"
L["Hide on Tanks"] = "Nascondi sui difensori"
L["Hide Out-of-Combat Casts"] = "Nascondi lanci fuori dal combattimento"
L["Hide Permanent Auras"] = "Nascondi aure permanenti"
L["Hide raid buffs from buff bar"] = "Nascondi i benefici dell'incursione dalla barra dei benefici"
L["Hide Raid Buffs from Buff Bar"] = "Nascondi i benefici dell'incursione dalla barra dei benefici"
L["Hide Self from Party Frames"] = "Nascondi il proprio personaggio dai riquadri del gruppo"
L["Hide specific buffs and debuffs from your frames. Click a spell to toggle blacklisting. Blacklisted auras will not appear on buff bars or Aura Designer indicators."] = "Nascondi benefici e penalità specifici dai tuoi riquadri. Fai clic su un incantesimo per inserirlo o rimuoverlo dalla lista nera. Le aure presenti nella lista nera non verranno visualizzate nelle barre dei benefici né negli indicatori di progettazione aure."
L["Hide Status Icons"] = "Nascondi icone di stato"
L["hide test frames"] = "nascondi riquadri di prova"
L["Hide the built-in name / health / status text on unit frames so only Text Designer elements render. Used while testing — turn off to restore your existing text widgets."] = "Nasconde il testo integrato di nome/salute/stato sui riquadri unità in modo che vengano visualizzati solo gli elementi di progettazione testo. Usato durante le prove: disattivalo per ripristinare i tuoi widget di testo esistenti."
L["Hide Tooltip on Mouseover"] = "Nascondi descrizioni al passaggio del mouse"
L["Hide when 0"] = "Nascondi quando 0"
L["Hides and unregisters all events on the default Blizzard party frames so they consume no performance."] = "Nasconde e annulla la registrazione di tutti gli eventi sui riquadri di gruppo Blizzard predefiniti, così non consumano prestazioni."
L["Hides and unregisters all events on the default Blizzard raid frames so they consume no performance."] = "Nasconde e annulla la registrazione di tutti gli eventi sui riquadri incursione Blizzard predefiniti, così non consumano prestazioni."
L["Hides Blizzard frames but keeps them active for aura filtering."] = "Nasconde i riquadri di Blizzard, ma li mantiene attivi per il filtraggio delle aure."
L["Hides buffs that are already shown elsewhere — by an Aura Designer indicator, or on the Defensive Bar — so they don't appear twice."] = "Nasconde i benefici già mostrati altrove — da un indicatore di Progettazione aure, o sulla Barra difensiva — così non compaiono due volte."
L["Hides debuffs that an Aura Designer group is already showing, so they don't appear twice."] = "Nasconde le penalità già mostrate da un gruppo di Progettazione aure, così non compaiono due volte."
L["Hides the ambient spells idle NPCs cast while standing around: casts with no target, from an enemy that is not in combat. Casts aimed at you or a group member always show, so the opening cast of a pull is never hidden."] = "Nasconde gli incantesimi ambientali lanciati dagli NPC inattivi mentre stanno fermi: lanci senza bersaglio, da un nemico che non è in combattimento. I lanci diretti contro di te o un membro del gruppo vengono sempre mostrati, così il lancio di apertura di un pull non viene mai nascosto."
L["Hides the default Blizzard player portrait and health bar."] = "Nasconde il ritratto e la barra della salute predefiniti di Blizzard."
L["Hides the handle during combat. If disabled, the handle changes color to indicate it is locked."] = "Nasconde la maniglia durante il combattimento. Se disattivato, la maniglia cambia colore per indicare che è bloccata."
L["High"] = "Alto"
L["High Health (100%)"] = "Salute alta (100%)"
L["High Threat (Yellow)"] = "Alta minaccia (giallo)"
L["Higher numbers draw on top of lower ones. Every Frame Level in DandersFrames uses the same scale, counted up from the unit frame, so you can compare them directly."] = "I numeri più alti disegnano sopra quelli più bassi. Ogni Livello di profondità in DandersFrames usa la stessa scala, contata a partire dal riquadro unità, così puoi confrontarli direttamente."
L["Higher priority wins"] = "Vince la priorità più alta"
L["Higher values render the bar above other elements. Frame border is at level 10."] = "Valori più alti rendono la barra sopra gli altri elementi. Il bordo dei riquadri è al livello 10."
L["Highest Threat (Orange)"] = "Massima minaccia (arancione)"
L["Highlight"] = "Evidenziazione"
L["Highlight Color"] = "Colore evidenziazione"
L["Highlight Dispellable"] = "Evidenziazione dissolvibile"
L["Highlight for User"] = "Evidenziazione per l’utente"
L["Highlight for user to configure"] = "Evidenziazione configurabile dall’utente"
L["Highlight Important Debuffs"] = "Evidenzia penalità importanti"
L["Highlight Important Spells"] = "Evidenziazione incantesimi importanti"
L["Highlight Settings"] = "Impostazioni evidenziazione"
L["Highlight Settings (comma-separated dbKeys)"] = "Impostazioni evidenziazione (dbKeys separati da virgola)"
L["Highlight Style"] = "Stile evidenziazione"
L["Highlight the bar when the enemy is casting at you."] = "Evidenzia la barra quando il nemico sta lanciando un incantesimo contro di te."
L["Highlighted Units"] = "Unità evidenziate"
L["Highlights"] = "Evidenziazioni "
L["Highlights an aura once you can refresh it without losing any of its remaining time. The game decides when that is, and it differs per spell — auras that can't be refreshed never light up."] = "Evidenzia un’aura quando può essere rinnovata senza perdere il tempo rimanente. Il gioco decide quando questo accade, e varia per ogni incantesimo — le aure che non possono essere rinnovate non si accendono mai."
L["Highlights each icon once the aura can be refreshed without losing time."] = "Evidenzia ogni icona quando l’aura può essere rinnovata senza perdere tempo."
L["Highlights: %s"] = "Evidenziazioni: %s"
L["Hold Alt"] = "Tieni premuto Alt"
L["Hold Ctrl"] = "Tieni premuto Ctrl"
L["Hold Shift"] = "Tieni premuto Maiusc"
L["Holy Bulwark and Sacred Weapon share the same aura signature and cannot be tracked separately. Both buffs will trigger this single indicator."] = "Baluardo sacro e Arma sacra condividono la stessa firma dell’aura e non possono essere tracciati separatamente. Entrambi i benefici attiveranno questo singolo indicatore."
L["Horizontal"] = "Orizzontale"
L["Horizontal anchors lay pips left-to-right. Left/Right anchors stack pips vertically along the frame side."] = "Gli ancoraggi orizzontali dispongono gli indicatori da sinistra a destra. Gli ancoraggi sinistro/destro impilano gli indicatori verticalmente lungo il lato dei riquadri."
L["Horizontal Spacing"] = "Spaziatura orizzontale"
L["Horizontal: Players stack vertically, groups grow left-to-right."] = "Orizzontale: i giocatori sono impilati verticalmente, i gruppi crescono da sinistra a destra."
L["Hostile Only"] = "Solo ostili"
L["Hover Applies To"] = "Passaggio del mouse si applica a"
L["Hover Highlight"] = "Evidenziazione al passaggio del mouse"
L["Hover Settings"] = "Impostazioni passaggio del mouse"
L["Hovered Frame Only"] = "Solo il riquadro al passaggio del mouse"
L["How far inside the frame edge the dispel border sits. Negative values push it outward, ringing the frame rather than hugging it."] = "Quanto distante dal bordo del riquadro si trova il bordo di dissoluzione. Valori negativi lo spingono verso l’esterno, cerchiando il riquadro invece di aderirvi."
L["How far inside the frame edge the highlight sits. Negative values push it outward, so it rings the frame instead of hugging it — useful when the highlight would otherwise sit under auras or text."] = "Quanto distante dal bordo del riquadro si trova l’evidenziazione. Valori negativi la spingono verso l’esterno, così cerchia il riquadro invece di aderirvi — utile quando l’evidenziazione finirebbe altrimenti sotto le aure o il testo."
L["How far inside the icon edge the highlight sits. Negative values push it outward, so it rings the icon rather than sitting on it."] = "Quanto distante dal bordo dell’icona si trova l’evidenziazione. Valori negativi la spingono verso l’esterno, così cerchia l’icona invece di poggiarvi sopra."
L["How far inside the icon edge the reveal sits. Negative values push it outward, so it rings the icon rather than sitting on it."] = "Quanto distante dal bordo dell’icona si trova la rivelazione. Valori negativi la spingono verso l’esterno, così cerchia l’icona invece di poggiarvi sopra."
L["How far the dispel-type ring sits inside the icon edge. Negative values push it outward into a halo around the icon instead."] = "Quanto distante dal bordo dell’icona si trova l’anello del tipo di dissoluzione. Valori negativi lo spingono verso l’esterno in un alone attorno all’icona."
L["How far the effect runs along each edge from the corner before stopping. Small values leave four short brackets instead of a full outline."] = "Quanto lontano corre l’effetto lungo ciascun bordo a partire dall’angolo prima di fermarsi. Valori piccoli lasciano quattro brevi parentesi invece di un contorno completo."
L["How fast the effect runs. On DF Dash this is how quickly the dashes march around the edge, and 0 holds them still. On the others it is the pulse rate, where 0 means the effect's own default speed."] = "Quanto velocemente corre l’effetto. Su Trattino DF è la velocità con cui i trattini marciano intorno al bordo, e 0 li tiene fermi. Sugli altri è la frequenza della pulsazione, dove 0 significa la velocità predefinita dell’effetto."
L["How heavy the moving effect is. Separate from Border Thickness — the animation draws on its own layer, so it can be thicker or thinner than the border underneath."] = "Quanto è marcato l’effetto in movimento. Separato dallo Spessore del bordo — l’animazione si disegna sul proprio livello, quindi può essere più spesso o più sottile del bordo sottostante."
L["How it works"] = "Come funziona"
L["How long each moving segment is. Short values read as darting sparks, long ones as a sweeping tail."] = "Quanto è lungo ogni segmento in movimento. Valori brevi si leggono come scintille guizzanti, valori lunghi come una coda che spazza."
L["How many groups sit in a column before a new column starts. At 8, every group shares one column."] = "Quanti gruppi stanno in una colonna prima che ne inizi una nuova. A 8, ogni gruppo condivide un'unica colonna."
L["How many groups sit on a row before a new row starts. At 8, every group shares one row."] = "Quanti gruppi stanno in una riga prima che ne inizi una nuova. A 8, ogni gruppo condivide un'unica riga."
L["How many separate lights travel around the border. More reads as busier and costs a little more to draw."] = "Quante luci separate viaggiano intorno al bordo. Un numero maggiore risulta più affollato e costa un po’ di più da disegnare."
L["How much larger an important debuff renders. 1.00 keeps it the same size as the rest of the row."] = "Di quanto viene ingrandita una penalità importante. 1.00 la mantiene della stessa dimensione del resto della fila."
L["How often aura countdown text refreshes. Smooth updates ten times a second, Performance once a second. Normal keeps the standard rate."] = "Con quale frequenza si aggiorna il testo del conto alla rovescia delle aure. Fluido aggiorna dieci volte al secondo, Prestazioni una volta al secondo. Normale mantiene la frequenza standard."
L["How often to check range (seconds). Lower = more responsive but higher CPU. Default: 0.5s"] = "Frequenza di controllo della distanza (secondi). Più basso = più reattivo ma maggiore utilizzo della CPU. Predefinito: 0,5 s"
L["How the border colour mixes with whatever is behind it. Blend is normal. Add brightens and is what makes a colour glow. Modulate darkens. Disable ignores opacity entirely and draws the colour flat."] = "Come il colore del bordo si mescola con ciò che c’è dietro. Miscela è normale. Aggiungi schiarisce ed è ciò che fa risplendere un colore. Modula scurisce. Disattiva ignora completamente l’opacità e disegna il colore piatto."
L["How the Filter Designer works"] = "Come funziona la Progettazione filtri"
L["How the text sits inside its own box, once Anchor has decided where that box goes. Only visible on text wide enough to have slack — Anchor is what moves it around the element."] = "Come il testo si posiziona all’interno del proprio riquadro, una volta che l’Ancoraggio ha deciso dove va quel riquadro. Visibile solo su testo abbastanza largo da avere margine — l’Ancoraggio è ciò che lo sposta intorno all’elemento."
L["How this renders"] = "Come viene renderizzato"
L["How this works"] = "Come funziona"
L["How would you like to configure the filters?"] = "Come vuoi configurare i filtri?"
L["HP"] = "PS"
L["HP Deficit"] = "Deficit PS"
L["HP Percent"] = "Percentuale PS"
L["Hunter"] = "Cacciatore"
L["Hybrid"] = "Ibrido"
L["Hybrid Mode"] = "Modalità ibrida"
L["I understand, enable it"] = "Ho capito, attivalo"
L["I, II, III..."] = "I, II, III..."
L["Icon"] = "Icona"
L["Icon Effects"] = "Effetti icona"
L["Icon Height"] = "Altezza icona"
L["Icon Offset X"] = "Scostamento X icona"
L["Icon Offset Y"] = "Scostamento Y icona"
L["Icon Opacity"] = "Opacità icona"
L["Icon Position"] = "Posizione icona"
L["Icon Ratio"] = "Rapporto icona"
L["Icon Size"] = "Dimensione icona"
L["Icon size, scale & border"] = "Dimensione, scala e bordo icona"
L["Icon Spacing"] = "Spaziatura icone"
L["Icon Style"] = "Stile icona"
L["Icon Text Settings"] = "Impostazioni testo icona"
L["Icon Width"] = "Larghezza icona"
L["Icons"] = "Icone"
L["Icons Alpha"] = "Opacità icone"
L["Icons and squares you placed yourself. You already chose these, so tooltips add less here."] = "Icone e quadrati posizionati da te. Li hai già scelti tu, quindi qui le descrizioni aggiungono meno."
L["Icons Per Row"] = "Icone per riga"
L["Identity & Roster"] = "Identità e roster"
L["Identity gate: park/hide verdicts with reasons, latches, recovery"] = "Controllo identità: verdetti di parcheggio/nascondimento con motivazioni, blocchi, ripristino"
L["Ignore"] = "Ignora"
L["Ignore Full Health Fade"] = "Ignora dissolvenza a salute piena"
L["Import"] = "Importa"
L["Import All"] = "Importa tutto"
L["Import All (%d)"] = "Importa tutto (%d)"
L["Import as Copy"] = "Importa come copia"
L["Import Buffs Tab Defaults"] = "Importa impostazioni predefinite della scheda benefici"
L["Import cancelled"] = "Importazione annullata"
L["Import Click Casting Profile"] = "Importa profilo di lancio con clic"
L["Import Current Text Settings"] = "Importa impostazioni testo attuali"
L["Import failed"] = "Importazione fallita"
L["Import failed. Please try again or check for errors."] = "Importazione non riuscita. Riprova o controlla eventuali errori."
L["Import failed: %s"] = "Importazione non riuscita: %s"
L["Import Filter"] = "Importa filtro"
L["Import for"] = "Importa per"
L["Import from Buffs Tab"] = "Importa dalla scheda benefici"
L["Import Profile"] = "Importa profilo"
L["Import Selected"] = "Importa selezionati"
L["Import Settings"] = "Importa impostazioni"
L[ [=[Import settings into current profile?

]=] ] = [=[Importare le impostazioni nel profilo attuale?

]=]
L[ [=[Import settings into current profile?

]=] ] = [=[Importare le impostazioni nel profilo attuale?

]=]
L["Import String"] = "Importa stringa"
L["Import Wizard"] = "Procedura guidata di importazione"
L["Import WoW Macros"] = "Importa macro di WoW"
L["Import your existing Buffs tab settings as defaults for all auras. Compatible settings will be applied automatically."] = "Importa le impostazioni esistenti della scheda benefici come predefinite per tutte le aure. Le impostazioni compatibili verranno applicate automaticamente."
L["Import/Export"] = "Importa/Esporta"
L["Important Debuffs"] = "Penalità importanti"
L["Important Spells"] = "Incantesimi importanti"
L["Important Spells Only"] = "Solo incantesimi importanti"
L["Imported %d macro(s). "] = "Importate %d macro. "
L["Imported Profile"] = "Profilo importato"
L["Imported profile: %s"] = "Profilo importato: %s"
L["Imported!"] = "Importazione completata!"
L["Improvements"] = "Miglioramenti"
L["In Any Buff"] = "In Qualsiasi beneficio"
L["In Combat Frame Fade"] = "Dissolvenza riquadro in combattimento"
L["In Combat Only"] = "Solo in combattimento"
L["In Direct mode, all active big and external defensives are shown per unit (not just one). Adjust max count and layout on the Defensive Icon page."] = "In modalità Diretta, tutti i difensivi grandi ed esterni attivi vengono mostrati per unità (non solo uno). Regola il numero massimo e la disposizione nella pagina icona difensiva."
L["in Hybrid or Blizzard mode."] = "in modalità ibrida o Blizzard."
L["In My Buffs"] = "In I miei benefici"
L["In Range Text"] = "Testo in portata"
L["In Text mode the timer joins the status text and uses its font, colour and position."] = "In modalità Testo il timer si unisce al testo di stato e ne usa carattere, colore e posizione."
L["Incoming Heal"] = "Cura in arrivo"
L["Incoming Heal From Me Only"] = "Cura in arrivo solo da me"
L["Incompatible Bindings"] = "Assegnazioni incompatibili"
L["Indicator Info"] = "Informazioni indicatore"
L["Indicators"] = "Indicatori"
L["Indicators & Icons"] = "Indicatori e icone"
L["INFERRED TRACKING"] = "TRACCIAMENTO INFERITO"
L["Info (All)"] = "Info (Tutto)"
L["Inherit"] = "Eredita"
L["Inherit (Frame)"] = "Eredita (riquadri)"
L["Inherit (Global)"] = "Eredita (globale)"
L["Inherited value: %s"] = "Valore ereditato: %s"
L["In-Range / OOR Text"] = "Testo in portata / fuori portata"
L["Insanity"] = "Pazzia"
L["Inset"] = "Rientro"
L["Inside (Bottom)"] = "Interno (in basso)"
L["Inside (Top)"] = "Interno (in alto)"
L["Inside dungeons, raids, arenas and battlegrounds the frames hold the in-combat opacity the whole visit — no fading out between pulls."] = "All'interno di spedizioni, incursioni, arene e campi di battaglia i riquadri mantengono l'opacità da combattimento per l'intera visita — nessuna dissolvenza tra un pull e l'altro."
L["Instanced / PvP"] = "Istanze / PvP"
L["Instanced/PvP"] = "In istanza/PvP"
L["instead of Command for left click modifiers."] = "invece di Command per i modificatori del clic sinistro."
L["Integration"] = "Integrazione"
L["Integration (advanced):"] = "Integrazione (avanzata):"
L["Integrations"] = "Integrazioni"
L["Interrupt Settings"] = "Impostazioni interruzione"
L["Interrupt Text"] = "Testo interruzione"
L["Interrupt Text Position"] = "Posizione testo interruzione"
L["Interrupted Flash Duration"] = "Durata lampo interruzione"
L["Interrupted Visual"] = "Visuale interruzione"
L["Interrupted: %s"] = "Interrotto: %s"
L["Interruptible Color"] = "Colore interrompibile"
L["Interruptible First"] = "Interrompibile per primo"
L["Invalid format (expected !DFC1! or DF01: header)"] = "Formato non valido (atteso intestazione !DFC1! o DF01:)"
L["Invalid profile data"] = "Dati profilo non validi"
L["is already bound to:"] = "è già assegnato a:"
L["is secret-tracked"] = "tracciato in segreto"
L["item"] = "elemento"
L["Item already in list"] = "Elemento già in elenco"
L["items"] = "elementi"
L["Items"] = "Oggetti"
L["Join a raid group (2-5 players works best)"] = "Unisciti a un gruppo incursione (2-5 giocatori è l’ideale)"
L["Join the DandersFrames Discord"] = "Unisciti al Discord di DandersFrames"
L["Just Reload"] = "Ricarica soltanto"
L["Justify H"] = "Giustificazione orizzontale"
L["Justify V"] = "Giustificazione verticale"
L["Keep Buffs"] = "Mantieni benefici"
L["Keep important debuffs"] = "Mantieni le penalità importanti"
L["Keep when offline/left"] = "Mantieni quando offline / quando si abbandona"
L["Keep when offline/left Tooltip"] = "I giocatori che aggiungi manualmente (trascinandoli, tramite i pulsanti dei ruoli o con Aggiungi giocatore offline) restano sempre bloccati nell'elenco. Questa opzione riguarda solo i membri aggiunti automaticamente in base al ruolo: lasciala attiva per mantenerli anche dopo che sono andati offline o hanno lasciato il gruppo, oppure disattivala per rimuoverli dall'elenco."
L["Keeps the resource bar exactly as long as the health bar, following the frame when it resizes. The matched size slider greys out while this is on; Thickness stays yours. Because the bar is pinned by its ends, the Anchor only takes effect along the other axis."] = "Mantiene la barra delle risorse esattamente della stessa lunghezza della barra salute, seguendo il riquadro quando viene ridimensionato. Il cursore delle dimensioni corrispondenti si disattiva mentre questa opzione è attiva; lo Spessore resta a tua scelta. Poiché la barra è fissata alle estremità, l'Ancoraggio ha effetto solo lungo l'altro asse."
L["Keeps the resource bar the same width as the health bar it sits under, so it stays lined up when you resize the frame. The Width slider below greys out while this is on."] = "Mantiene la barra delle risorse della stessa larghezza della barra salute sotto cui si trova, così resta allineata quando ridimensioni il riquadro. Il cursore Larghezza qui sotto si disattiva mentre questa opzione è attiva."
L["Keeps the wash inside the filled part of the health bar, so it shrinks as the unit takes damage instead of covering the empty section too."] = "Mantiene la tinta all’interno della parte piena della barra salute, così si riduce man mano che l’unità subisce danni invece di coprire anche la sezione vuota."
L["Key Already Bound"] = "Tasto già assegnato"
L["Key Used Elsewhere"] = "Tasto usato altrove"
L["Label (optional)"] = "Etichetta (opzionale)"
L["Label Color"] = "Colore etichetta"
L["Label Format"] = "Formato etichetta"
L["Label Name"] = "Nome etichetta"
L["Label Position"] = "Posizione etichetta"
L["Label:"] = "Etichetta:"
L["Language"] = "Lingua"
L["Last Party Frame"] = "Ultimo riquadro di gruppo"
L["Last Raid Frame"] = "Ultimo riquadro incursione"
L["Last Unit"] = "Ultima unità"
L["Later"] = "Più tardi"
L["Layout"] = "Disposizione"
L["Layout (Direct Mode)"] = "Disposizione (modalità Diretta)"
L["Layout Direction"] = "Direzione della disposizione"
L["Layout Group"] = "Gruppo di disposizione"
L["Layout Groups"] = "Gruppi di disposizione"
L["LAYOUT GROUPS"] = "GRUPPI DI DISPOSIZIONE"
L["Layout Mode"] = "Modalità disposizione"
L["Layout Name"] = "Nome della disposizione"
L["Layout:"] = "Disposizione:"
L["Leader Icon"] = "Icona del capogruppo"
L["Left"] = "Sinistra"
L["Left Click"] = "Clic sinistro"
L["Left Edge"] = "Bordo sinistro"
L["Left of Health Bar"] = "A sinistra della barra della salute"
L["Left of Owner"] = "A sinistra del proprietario"
L["Left of Party"] = "A sinistra del gruppo"
L["Left of Raid"] = "A sinistra dell’incursione"
L["Left to Right"] = "Da sinistra a destra"
L["Left-click to add/edit binding"] = "Clic sinistro per aggiungere/modificare le assegnazioni"
L["Left-click to select"] = "Clic sinistro per selezionare"
L["Left-Click:"] = "Clic sinistro:"
L["Left-click: Bind"] = "Clic sinistro: associa"
L["Let Masque Control Aura Borders"] = "Consenti a Masque di controllare i bordi delle aure"
L["Let me configure it myself"] = "Lascia che lo configuri io"
L["Level"] = "Livello"
L["Limited Options"] = "Opzioni limitate"
L["Line"] = "Linea"
L["Lines below this level are not recorded at all, so raising it keeps a long capture readable and stops chatter evicting the part you need. Lowering it again only affects what is logged from that point on."] = "Le righe sotto questo livello non vengono registrate affatto, quindi alzarlo mantiene leggibile una cattura lunga ed evita che il rumore di fondo scacci la parte che ti serve. Abbassarlo di nuovo influisce solo su ciò che viene registrato da quel momento in poi."
L["Link: %s"] = "Collegamento: %s"
L["LINKED FILTERS"] = "FILTRI COLLEGATI"
L["Linked Settings"] = "Impostazioni collegate"
L["List"] = "Lista"
L["list debug commands (on/off toggles debug logging)"] = "elenca i comandi di debug (on/off attiva/disattiva la registrazione debug)"
L["Live Log"] = "Registro in tempo reale"
L["Live Testing"] = "Prova in tempo reale"
L["Loading..."] = "Caricamento..."
L["LOADOUT ASSIGNMENTS"] = "ASSEGNAZIONI CONFIGURAZIONE"
L["Loadout expects: %s"] = "La configurazione richiede: %s"
L["Lock"] = "Blocca"
L["Lock Frames"] = "Blocca riquadri"
L["Lock Position"] = "Blocca posizione"
L["lock/unlock party frames"] = "blocca/sblocca i riquadri di gruppo"
L["lock/unlock raid frames"] = "blocca/sblocca i riquadri incursione"
L["Locked by Auto Layout"] = "Bloccato dalla disposizione automatica"
L["Log entries: %d"] = "Voci di registro: %d"
L["Log Viewer"] = "Visualizzatore registro "
L["Logged Categories"] = "Categorie registrate"
L["Look"] = "Aspetto"
L["Loop Interval (sec)"] = "Intervallo di ciclo (sec)"
L["Low"] = "Basso"
L["Low Health (0%)"] = "Salute bassa (0%)"
L["Lua script errors and pcall failures"] = "Errori di script Lua e fallimenti pcall"
L["Lunar Power"] = "Potere astrale"
L["Mac Limitation"] = "Limitazione Mac"
L["Macro Options:"] = "Opzioni macro:"
L["Macro text exceeds 255 characters"] = "Il testo della macro supera i 255 caratteri"
L["Macro Text:"] = "Testo macro:"
L["Macro: "] = "Macro: "
L["Macros"] = "Macro"
L["Maelstrom"] = "Maelstrom"
L["Mage"] = "Mago"
L["Magic"] = "Magia"
L["Major defensive cooldowns like Divine Shield, Ice Block, or Barkskin."] = "Grandi tempi di recupero difensivi come Scudo Divino, Blocco di Ghiaccio o Pelledura."
L["Make icons click-through for external click-casting addons. Not needed for DF built-in click-casting."] = "Rendi le icone attraversabili dai clic per gli addon di lancio al clic esterni. Non necessario per il lancio al clic integrato di DF."
L["Makes boss, role and priority debuffs stand out in the normal debuff row."] = "Rende le penalità di boss, ruolo e priorità più evidenti nella fila normale delle penalità."
L["Makes this binding work everywhere, consuming the keybind."] = "Rende questa assegnazione valida ovunque, consumando il tasto assegnato."
L["Mana"] = "Mana"
L["Manage"] = "Gestisci"
L["Manage Filters"] = "Gestisci filtri"
L["Manage Profiles"] = "Gestisci profili"
L["Marching Ants"] = "Linea tratteggiata animata"
L["Mark nicknames"] = "Contrassegna soprannomi"
L["Mark of the Wild (Druid)"] = "Marchio Selvaggio (Druido)"
L["Marker"] = "Marcatore"
L["Marker Color"] = "Colore marcatore"
L["Marker Corner"] = "Angolo marcatore"
L["Marker Offset X"] = "Scostamento marcatore X"
L["Marker Offset Y"] = "Scostamento marcatore Y"
L["Marker Size"] = "Dimensione marcatore"
L["Marker style"] = "Stile marcatore"
L["Marker Symbol Color"] = "Colore simbolo marcatore"
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = [=[L’addon Masque non è installato.

Masque permette di applicare skin personalizzate alle icone di benefici/penalità. Installalo da CurseForge per abilitarlo.]=]
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = [=[L’addon Masque non è installato.

Masque permette di applicare skin personalizzate alle icone di benefici/penalità. Installalo da CurseForge per abilitarlo.]=]
L["Masque Integration"] = "Integrazione Masque"
L["Master"] = "Principale"
L["Match"] = "Corrispondenza"
L["Match ALL groups"] = "Corrisponde a TUTTI i gruppi"
L["Match ANY group"] = "Corrisponde a QUALSIASI gruppo"
L["Match Frame Height"] = "Adatta altezza del riquadro"
L["Match Frame Width"] = "Adatta larghezza del riquadro"
L["Match Health Bar Height"] = "Adatta altezza della barra della salute"
L["Match Health Bar Width"] = "Adatta larghezza della barra della salute"
L["Match Health Bar Width/Height"] = "Adatta larghezza/altezza della barra della salute"
L["Match Icon Size"] = "Corrispondenza dimensione icona"
L["Match Owner Height"] = "Adatta altezza del proprietario"
L["Match Owner Width"] = "Adatta larghezza del proprietario"
L["Matched (not applied)"] = "Abbinato (non applicato)"
L["Material Icons Preview"] = "Anteprima icone Material"
L["Max Bars"] = "Barre massime"
L["Max Buffs"] = "Numero massimo di benefici"
L["Max Debuffs"] = "Numero massimo di penalità"
L["Max Health"] = "Salute massima"
L["Max HP"] = "PS massimi"
L["Max HP Reduction %"] = "% riduzione PS massimi"
L["Max Icons"] = "Icone massime"
L["Max Length (0=off)"] = "Lunghezza massima (0=disattivato)"
L["Max Log Entries"] = "Voci massime del registro"
L["Max Name Length"] = "Lunghezza massima del nome"
L["Max Slots"] = "Slot massimi"
L["Max Text Width"] = "Larghezza massima testo"
L["Maximum saved colors reached (%d)"] = "Numero massimo di colori salvati raggiunto (%d)"
L["Medium"] = "Medio"
L["Medium Health (50%)"] = "Salute media (50%)"
L["Melee DPS"] = "DPS da mischia"
L["Members"] = "Membri"
L["MEMBERS"] = "MEMBRI"
L["Menu"] = "Menu"
L["Middle"] = "Centro"
L["Middle Click"] = "Clic centrale"
L["Min Stacks to Show"] = "Numero minimo di accumuli da mostrare"
L["Minimal"] = "Minimo"
L["Minimap"] = "Minimappa"
L["Minimum Log Level"] = "Livello minimo di registro"
L["Missing Buff"] = "Beneficio mancante"
L["Missing Buff Alpha"] = "Opacità dei benefici mancanti"
L["Missing Buffs"] = "Benefici mancanti"
L["Missing Health"] = "Salute mancante"
L["Missing Health Alpha"] = "Opacità della salute mancante"
L["Missing Health Color"] = "Colore della salute mancante"
L["Missing Health Only"] = "Solo salute mancante"
L["Missing Health Texture"] = "Trama della salute mancante"
L["Missing Trigger"] = "Attivatore mancante"
L["Mod"] = "Mod"
L["Mode"] = "Modalità"
L["Modified"] = "Modificato"
L["Modulate"] = "Modula"
L["Monk"] = "Monaco"
L["Monochrome"] = "Monocromatico"
L["Monochrome Outline"] = "Contorno monocromatico"
L["Monochrome Thick Outline"] = "Contorno monocromatico spesso"
L["Most Urgent"] = "Più urgenti"
L["Mouse 4"] = "Mouse 4"
L["Mouse 5"] = "Mouse 5"
L["Mouse 6"] = "Mouse 6"
L["Mouse 7"] = "Mouse 7"
L["Mouse 8"] = "Mouse 8"
L["Mouseover"] = "Passaggio mouse"
L["Mouseover → Target (Harmful)"] = "Passaggio mouse → Bersaglio (dannoso)"
L["Mouseover → Target (Helpful)"] = "Passaggio mouse → Bersaglio (utile)"
L["Mouseover → Target → Self (Helpful)"] = "Passaggio mouse → Bersaglio → Se stesso (utile)"
L["Mouseover Only (Helpful)"] = "Solo passaggio mouse (utile)"
L["Movement"] = "Movimento"
L["Moves the effect in or out from the edge, independently of the border. Push it outward to make a glow spill past the frame."] = "Sposta l’effetto verso l’interno o l’esterno rispetto al bordo, indipendentemente dal bordo stesso. Spingilo verso l’esterno per far traboccare un bagliore oltre il riquadro."
L["Moves the glow to the opposite side (no HP side instead of max HP side)."] = "Sposta il bagliore sul lato opposto (lato senza PS invece del lato con i PS massimi)."
L["Multi Select"] = "Selezione multipla"
L["Multiple bindings on the same key may not work as expected. Save anyway?"] = "Più assegnazioni sullo stesso tasto potrebbero non funzionare come previsto. Salvare comunque?"
L["Multiple effects color the background. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."] = "Più effetti colorano lo sfondo. Viene mostrato qualunque beneficio sia attivo; se più di uno è attivo contemporaneamente, quello con priorità più alta viene disegnato sopra e le tinte traslucide si fondono insieme."
L["Multiple effects color the health bar. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."] = "Più effetti colorano la barra salute. Viene mostrato qualunque beneficio sia attivo; se più di uno è attivo contemporaneamente, quello con priorità più alta viene disegnato sopra e le tinte traslucide si fondono insieme."
L["Music"] = "Musica"
L["My added"] = "I miei aggiunti"
L["My Auras First"] = "Le mie aure per prime"
L["My Buffs"] = "I miei benefici"
L["My Group First"] = "Il mio gruppo per primo"
L["My Heals"] = "Le mie cure"
L["My Heals Color"] = "Colore delle mie cure"
L["My Party Frame"] = "Il mio riquadro di gruppo"
L["My Raid Frame"] = "Il mio riquadro incursione"
L["My Wizards"] = "Le mie procedure guidate"
L["Mythic"] = "Mitico"
L["Mythic has fixed range"] = "Mitico ha un numero fisso"
L["Name"] = "Nome"
L["Name Alpha"] = "Opacità del nome"
L["Name already exists"] = "Il nome esiste già"
L["Name Anchor"] = "Ancoraggio del nome"
L["Name Color"] = "Colore del nome"
L["Name Precedence"] = "Precedenza nome"
L["Name precedence"] = "Precedenza nome"
L["Name Text"] = "Testo del nome"
L["Name Text Alpha"] = "Opacità del testo del nome"
L["Name Text Color"] = "Colore del testo del nome"
L["Name the duplicated filter:"] = "Assegna un nome al filtro duplicato:"
L["Name the duplicated preset:"] = "Assegna un nome alla preimpostazione duplicata:"
L["Name the duplicated template:"] = "Assegna un nome al modello duplicato:"
L["Name the new filter:"] = "Assegna un nome al nuovo filtro:"
L["Name the new preset:"] = "Assegna un nome alla nuova preimpostazione:"
L["Name the new template:"] = "Assegna un nome al nuovo modello:"
L["Name X Offset"] = "Scostamento X del nome"
L["Name Y Offset"] = "Scostamento Y del nome"
L["Name:"] = "Nome:"
L["Names on frames decided by"] = "Nomi sui riquadri decisi da"
L["Need support? Join our Discord"] = "Serve aiuto? Unisciti al nostro Discord"
L["Needs re-link"] = "Necessita ricollegamento"
L["Needs the current game build — these sound triggers aren't available on this client yet."] = "Richiede la build di gioco attuale — questi attivatori sonori non sono ancora disponibili su questo client."
L["Never"] = "Mai"
L["New"] = "Nuovo"
L["New Binding"] = "Nuova assegnazione"
L["New Feature"] = "Nuova funzionalità"
L["New Feature: Frame Border Overlay"] = "Nuova funzionalità: sovrapposizione bordo del riquadro"
L["New Features"] = "Nuove funzionalità"
L["New Option"] = "Nuova opzione"
L["New Profile"] = "Nuovo profilo"
L["New question"] = "Nuova domanda"
L["Newest First"] = "Più recenti prima"
L["Next"] = "Avanti"
L["Next Part"] = "Parte successiva"
L["Nickname"] = "Soprannome"
L["Nickname Settings"] = "Impostazioni soprannome"
L["Nicknames"] = "Soprannomi"
L["Nicknames are account-wide — shared across every character and profile, on both Party and Raid."] = "I soprannomi valgono per tutto l’account — condivisi tra ogni personaggio e profilo, sia in Gruppo che in Incursione."
L["No"] = "No"
L["No %s effects configured."] = "Nessun effetto %s configurato."
L["No action selected"] = "Nessuna azione selezionata"
L["No auto-profile is currently active or being edited."] = "Nessun profilo automatico attivo o in modifica."
L["No B.net friends found."] = "Nessun amico B.net trovato."
L["No bindings to clear."] = "Nessuna assegnazione da cancellare."
L["No Boss Debuffs"] = "Nessuna penalità boss"
L["no branch"] = "nessun ramo"
L["No built-in wizards available yet. Check back after updates!"] = "Nessuna procedura guidata integrata disponibile al momento. Controlla dopo gli aggiornamenti!"
L["No categories selected"] = "Nessuna categoria selezionata"
L["No changelog available."] = "Nessun registro delle modifiche disponibile."
L["No characters found."] = "Nessun personaggio trovato."
L["No custom wizards yet. Click 'New Wizard' to create one!"] = "Nessuna procedura guidata personalizzata. Clicca su ‘Nuova procedura guidata’ per crearne una!"
L["No data to export"] = "Nessun dato da esportare"
L["No default profile set"] = "Nessun profilo predefinito impostato"
L["No dispel overlay is displayed."] = "Nessuna sovrapposizione di dissoluzione visualizzata."
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = [=[Nessun effetto configurato al momento.
Clicca '+ Aggiungi Indicatore' per iniziare.]=]
L[ [=[No effects configured yet.
Pick a style above to get started.]=] ] = [=[Nessun effetto configurato ancora.
Scegli uno stile qui sopra per iniziare.]=]
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = [=[Nessun effetto configurato al momento.
Clicca '+ Aggiungi Indicatore' per iniziare.]=]
L[ [=[No effects configured yet.
Pick a style above to get started.]=] ] = [=[Nessun effetto configurato ancora.
Scegli uno stile qui sopra per iniziare.]=]
L["No filters available"] = "Nessun filtro disponibile"
L["No filters linked yet"] = "Nessun filtro ancora collegato"
L["No group members found."] = "Nessun membro del gruppo trovato."
L["No groups yet. Click '+ Add Group' to create one."] = "Nessun gruppo ancora presente. Clicca su ‘+ Aggiungi gruppo’ per crearne uno."
L["No item equipped"] = "Nessun oggetto equipaggiato"
L["No items yet"] = "Nessun elemento ancora presente"
L[ [=[No layout groups created yet.
Click '+ Create Group' to get started.]=] ] = [=[Nessun gruppo di disposizione creato.
Fai clic su ‘+ Crea gruppo’ per iniziare.]=]
L[ [=[No layout groups created yet.
Click '+ Create Group' to get started.]=] ] = [=[Nessun gruppo di disposizione creato.
Fai clic su ‘+ Crea gruppo’ per iniziare.]=]
L["No layout set. Using global settings."] = "Nessuna disposizione impostata. Verranno utilizzate le impostazioni globali."
L["No loadout detected"] = "Nessuna configurazione rilevata"
L["No macros match the current filter."] = "Nessuna macro corrisponde al filtro corrente."
L[ [=[No macros yet.
Click '+ New' to create one or 'Import' to import from WoW.]=] ] = [=[Nessuna macro ancora.
Fai clic su '+ Nuovo' per crearne una oppure su 'Importa' per importarla da WoW.]=]
L[ [=[No macros yet.
Click '+ New' to create one or 'Import' to import from WoW.]=] ] = [=[Nessuna macro ancora.
Fai clic su '+ Nuovo' per crearne una oppure su 'Importa' per importarla da WoW.]=]
L["No matching text elements. Try a different filter or click '+ Add Text Element'."] = "Nessun elemento di testo corrispondente. Prova un filtro diverso o clicca su ‘+ Aggiungi elemento di testo’."
L["No members yet"] = "Nessun membro ancora"
L["No nickname rules yet. Add one above."] = "Nessuna regola per i soprannomi ancora presente. Aggiungine una sopra."
L["No nicknames received yet."] = "Nessun soprannome ricevuto finora."
L["No override matching \"%s\" on layout \"%s\"."] = "Nessuna sostituzione corrispondente a \"%s\" sulla disposizione \"%s\"."
L["No profile to export"] = "Nessun profilo da esportare"
L["No recent colors yet"] = "Nessun colore recente"
L["No results found"] = "Nessun risultato trovato"
L["No saved colors yet"] = "Nessun colore salvato"
L["No saved position to reset to."] = "Nessuna posizione salvata a cui ripristinare."
L["No script to run."] = "Nessuno script da eseguire."
L[ [=[No settings found.
Try different keywords.]=] ] = [=[Nessuna impostazione trovata.
Prova parole chiave diverse.]=]
L[ [=[No settings found.
Try different keywords.]=] ] = [=[Nessuna impostazione trovata.
Prova parole chiave diverse.]=]
L["No sound file selected. Choose a sound from the dropdown or enter a custom path."] = "Nessun file audio selezionato. Scegli un suono dal menu a tendina o inserisci un percorso personalizzato."
L["No spells available for this class"] = "Nessun incantesimo disponibile per questa classe."
L["No text elements yet. Click '+ Add Text Element' to create one."] = "Nessun elemento di testo ancora presente. Clicca su ‘+ Aggiungi elemento di testo’ per crearne uno."
L["No thanks"] = "No, grazie"
L[ [=[No trackable spells found for this spec.

You can select a different spec using the dropdown above.]=] ] = [=[Nessun incantesimo tracciabile trovato per questa specializzazione. 

Puoi selezionare una specializzazione diversa usando il menu a tendina qui sopra.]=]
L[ [=[No trackable spells found for this spec.

You can select a different spec using the dropdown above.]=] ] = [=[Nessun incantesimo tracciabile trovato per questa specializzazione. 

Puoi selezionare una specializzazione diversa usando il menu a tendina qui sopra.]=]
L["No wizard selected. Go to 'My Wizards' tab to select or create a wizard first."] = "Nessuna procedura guidata selezionata. Vai alla scheda ‘Le mie procedure guidate’ per selezionare o crearne una."
L["Noisy category"] = "Categoria rumorosa"
L["None"] = "Nessuno"
L["None (no clamping)"] = "Nessuno (senza blocco)"
L["None / Physical"] = "Nessuno / Fisico"
L["None active (using global settings)"] = "Nessun elemento attivo (uso delle impostazioni globali)"
L["Non-Player Debuffs"] = "Penalità non del giocatore"
L["Normal"] = "Normale"
L["Normal (BLEND)"] = "Normale (MISCELA)"
L["Normal Dispels"] = "Dissoluzioni normali"
L["Northern Sky Raid Tools can also show nicknames on DandersFrames frames. Choose which one decides the names shown here."] = "Northern Sky Raid Tools può anch’esso mostrare i soprannomi sui riquadri di DandersFrames. Scegli quale addon decide i nomi mostrati qui."
L["Not available for Debuffs. Use Layout Groups instead."] = "Non disponibile per le penalità. Usa invece i Gruppi di disposizione."
L["Not Available on Raid Frames"] = "Non disponibile sui riquadri incursione"
L["Not available while this effect has more than one condition group."] = "Non disponibile quando questo effetto ha più di un gruppo di condizioni."
L["Not Cancelable"] = "Non annullabile"
L["Not in a raid group"] = "Non in un gruppo di incursione"
L["not in database"] = "non nel database"
L["Not in use"] = "Non in uso"
L["Not Now"] = "Non ora"
L["Not Set"] = "Non impostato"
L["Not used yet — pick it on a page that shows auras"] = "Non ancora usato — selezionalo in una pagina che mostra le aure"
L["Note"] = "Nota"
L["Note: Cmd + Left Click unavailable on Mac"] = "Nota: Cmd + clic sinistro non disponibile su Mac"
L["Note: Font sizes are not changed. Adjust sizes in each element's page."] = "Nota: le dimensioni dei caratteri non sono state modificate. Regola le dimensioni nella pagina di ogni elemento."
L["Note: Some imported spells may not work with your current class/spec"] = "Nota: alcuni incantesimi importati potrebbero non funzionare con la tua classe/specializzazione attuale"
L["Nothing is displayed for dispellable debuffs."] = "Non viene mostrato nulla per le penalità dissolvibili."
L["Nothing ticked — this indicator will not show."] = "Nessuna spunta selezionata — questo indicatore non verrà mostrato."
L["Notice"] = "Avviso"
L["Notifications"] = "Notifiche"
L["Notify me when a newer version is available"] = "Avvisami quando è disponibile una versione più recente"
L["Off"] = "Disattivato"
L["Off Mode"] = "Modalità disattivata"
L["Off: this aura shares the frame's single border. If two auras both want it, the higher Priority one shows."] = "Disattivato: questa aura condivide il bordo unico del riquadro. Se due aure lo vogliono entrambe, viene mostrata quella con Priorità più alta."
L["Offensive Cooldowns"] = "Riduttori offensivi"
L["Offline"] = "Offline"
L["Offset X"] = "Scostamento X"
L["Offset Y"] = "Scostamento Y"
L["OK"] = "OK"
L["Okay"] = "Ok"
L["Oldest First"] = "Meno recenti prima"
L["On: it draws its own border alongside the others. Give them different Insets so they nest instead of covering each other."] = "Attivato: disegna un proprio bordo accanto agli altri. Assegna loro Rientri diversi così si annidano invece di coprirsi a vicenda."
L["Only All Debuffs shows every debuff: all the categories combined still miss some debuffs."] = "Solo Tutte le penalità mostra ogni penalità: tutte le categorie combinate comunque ne escludono alcune."
L["Only changed settings will be saved"] = "Solo le impostazioni modificate verranno salvate"
L["Only Dispellable Debuffs"] = "Solo penalità dissolvibili"
L["Only highlight threat while YOU are tanking. As a healer or damage dealer the highlight stays off entirely."] = "Evidenzia la minaccia solo mentre TU stai facendo da difensore. Come guaritore o attaccante l’evidenziazione resta completamente disattivata."
L["Only My Buffs"] = "Solo i miei benefici"
L["Only show buffs that you cast. Applies to all buff filters."] = "Mostra solo i benefici lanciati da te. Si applica a tutti i filtri dei benefici."
L["Only show casts from enemies that are in combat. Filters out idle mobs casting nearby."] = "Mostra solo i lanci di nemici in combattimento. Esclude i mob inattivi che lanciano incantesimi nelle vicinanze."
L["Only show other players' casts of these buffs."] = "Mostra solo i lanci di questi benefici da parte di altri giocatori."
L["Only show this effect for other players' casts of the buff."] = "Mostra questo effetto solo per i lanci del beneficio da parte di altri giocatori"
L["Only Show When Tanking"] = "Mostra solo quando si è in ruolo di difensore"
L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = [=[Solo la disposizione attiva può essere 
modificata mentre le disposizioni 
automatiche sono in esecuzione.]=]
L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = [=[Solo la disposizione attiva può essere 
modificata mentre le disposizioni 
automatiche sono in esecuzione.]=]
L["Only the aura on the caster can be blacklisted. The aura on the target cannot be blacklisted due to Blizzard limitations."] = "Solo l’aura sul lanciatore può essere inserita nella lista nera. L’aura sul bersaglio non può essere inserita nella lista nera a causa di limitazioni di Blizzard."
L["OOC"] = "Fuori combatt."
L["OOR"] = "FP"
L["Opacity"] = "Opacità"
L["Opacity of every unit frame. Multiplies with the out-of-range and health fades."] = "Opacità di ogni riquadro unità. Si moltiplica con le dissolvenze per fuori portata e salute."
L["Open Aura Blacklist"] = "Apri lista nera aure"
L["Open Aura Designer"] = "Apri progettazione aure"
L["Open Cast History"] = "Apri cronologia dei cast"
L["Open Edit Mode"] = "Apri modalità modifica"
L["Open edit mode to preview the Blizzard dispel overlay."] = "Apri la modalità modifica per visualizzare in anteprima la sovrapposizione di dissoluzione di Blizzard."
L["Open Menu"] = "Apri menu"
L["Open Personal Targeted Spells"] = "Apri incantesimi mirati personali"
L["Open Settings"] = "Apri impostazioni"
L["open settings"] = "apri le impostazioni"
L["Open Settings Tab"] = "Apri scheda impostazioni"
L["open the debug console page"] = "apri la pagina della console di debug"
L["Open the Profiles tab to manage profiles"] = "Apri la scheda profili per gestire i profili"
L["Open this setting's own page and highlight it."] = "Apri la pagina di questa impostazione ed evidenziala."
L["Open Unit Menu"] = "Apri menu unità"
L["Open World"] = "Mondo esterno"
L["Opens it in the Filter Designer, where you can change which auras it holds."] = "La apre nella Progettazione filtri, dove puoi cambiare quali aure contiene."
L["Opens tab: %s"] = "Apre la scheda: %s"
L["Option (Alt)"] = "Opzione (Alt)"
L["Option A"] = "Opzione A"
L["Option B"] = "Opzione B"
L["Options"] = "Opzioni"
L["Options:    [S] = Link Setting    [->] = Branch    [x] = Delete"] = "Opzioni: [S] = collega impostazione [->] = diramazione [x] = elimina"
L["or "] = "o "
L["OR"] = "O"
L["Or enter Icon ID:"] = "Oppure inserisci ID icona:"
L["Orange"] = "Arancione"
L["Order & Limits"] = "Ordine e limiti"
L["Order Applied"] = "Ordine di applicazione"
L["Orientation"] = "Orientamento"
L["Other"] = "Altro"
L["Other (%d)"] = "Altro (%d)"
L["Other debuffs Blizzard flags for raid frames."] = "Altre penalità contrassegnate da Blizzard per i riquadri incursione."
L["Other Frames"] = "Altri riquadri"
L["Others' Heals"] = "Cure altrui"
L["Others' Heals Color"] = "Colore cure altrui"
L["Others Only"] = "Solo altri"
L["Out of Combat"] = "Fuori dal combattimento"
L["Out of combat"] = "Fuori dal combattimento"
L["Out of Combat Frame Fade"] = "Dissolvenza riquadro fuori dal combattimento"
L["Out of Combat Only"] = "Solo fuori dal combattimento"
L["Out of combat, a frame under the mouse uses the in-combat opacity so you can still read and interact with it."] = "Fuori dal combattimento, un riquadro sotto il mouse usa l'opacità da combattimento, così puoi comunque leggerlo e interagirci."
L["Out of Range"] = "Fuori portata"
L["Out of Range Text"] = "Testo fuori portata"
L["Outline"] = "Contorno"
L["Outlines the whole frame"] = "Delinea l’intero riquadro"
L["Overlapping rule"] = "Regola sovrapposta"
L["Overlaps with \"%s\""] = "Si sovrappone a \"%s\""
L["Overlaps with \"%s\" (%d-%d)"] = "Si sovrappone a \"%s\" (%d-%d)"
L["Overlaps with rule(s) %s. For names they share, the rule higher in the list wins."] = "Si sovrappone alla/e regola/e %s. Per i nomi che condividono, vince la regola più in alto nell’elenco."
L["Overlay (on health bar)"] = "Sovrapposizione (sulla barra della salute)"
L["Overlay Source"] = "Origine sovrapposizione"
L["Overridden"] = "Sostituito"
L["Overridden by Auto Layout"] = "Sovrascritto dalla disposizione automatica"
L["Overridden in this layout"] = "Sovrascritto in questa disposizione"
L["Override active"] = "Sostituzione attiva"
L["Override Border"] = "Sostituisci bordo"
L["Override Details"] = "Dettagli delle sostituzioni"
L["Override the addon's display language. Auto follows your WoW client language. Translations are community-contributed and may be incomplete."] = "Sostituisci la lingua di visualizzazione dell’addon. Auto segue la lingua del client di WoW. Le traduzioni sono fornite dalla comunità e potrebbero essere incomplete."
L["Overriding inherited value"] = "Sostituzione del valore ereditato in corso"
L["Owner's Class Color"] = "Colore della classe del proprietario"
L["Pain"] = "Dolore"
L["Paladin"] = "Paladino"
L["Pandemic"] = "Pandemia"
L["Pandemic Color"] = "Colore pandemia"
L["Parentheses  (name)"] = "Parentesi tonde  (nome)"
L["Parse String"] = "Analizza stringa"
L["Party"] = "Gruppo"
L["PARTY"] = "GRUPPO"
L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = [=[Le impostazioni di gruppo e incursione %s sono sincronizzate. 
Fai clic per interrompere la sincronizzazione.]=]
L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = [=[Le impostazioni di gruppo e incursione %s sono sincronizzate. 
Fai clic per interrompere la sincronizzazione.]=]
L["Party Frames"] = "Riquadri di gruppo"
L["Party frames are currently disabled. Changes here will apply after re-enabling Party in the General tab and reloading."] = "I riquadri di gruppo sono attualmente disattivati. Le modifiche qui verranno applicate dopo aver riattivato Gruppo nella scheda Generale e aver ricaricato."
L["Party frames are disabled. Enable them in General settings to use party test mode."] = "I riquadri di gruppo sono disattivati. Attivali nelle impostazioni generali per usare la modalità di prova gruppo."
L[ [=[Party Frames
Drag to move]=] ] = [=[Riquadri di gruppo
Trascina per spostare]=]
L["Party Pinned %d"] = "Fissato gruppo %d"
L["Party Position"] = "Posizione gruppo"
L["Party Slot %d"] = "Slot gruppo %d"
L["Party to Raid"] = "Gruppo a incursione"
L["Party: %s"] = "Gruppo: %s"
L["Party-only feature"] = "Funzionalità esclusiva del Gruppo"
L["Paste a filter string to import:"] = "Incolla una stringa filtro da importare:"
L["Paste a profile string to import:"] = "Incolla una stringa del profilo da importare:"
L["Paste string above, then Parse"] = "Incolla una stringa del profilo da importare:"
L["Paste the wizard export string below:"] = "Incolla qui sotto la stringa di esportazione della procedura guidata:"
L["Paths are relative to your WoW folder and must start with Interface\\. Pasting a full path works — anything before 'Interface' is stripped. Leave empty for DF Icons."] = "I percorsi sono relativi alla tua cartella di WoW e devono iniziare con Interface\\. Incollare un percorso completo funziona — tutto ciò che precede ‘Interface’ viene rimosso. Lascia vuoto per Icone DF."
L["Pattern:"] = "Schema:"
L["Pending Text"] = "Testo in sospeso"
L["Per-aura overrides"] = "Sostituzioni per aura"
L["Percent"] = "Percentuale"
L["Percentage"] = "Percentuale"
L["Performance"] = "Prestazioni"
L["Permanent Mover"] = "Spostamento permanente"
L["Per-setting reset is not available for Aura Designer"] = "Il reset per singola impostazione non è disponibile per progettazione aure"
L["Persist (sec)"] = "Persisti (sec)"
L["Persist (seconds)"] = "Persisti (secondi)"
L["Personal Targeted"] = "Mirati personali"
L["Personal Targeted Spells"] = "Incantesimi mirati personali"
L["Personal Targeted Spells: cast pickup, target changes, and why a cast was skipped"] = "Incantesimi mirati personali: acquisizione lancio, cambi bersaglio e motivo per cui un lancio è stato ignorato"
L["Pet Buffs"] = "Benefici del famiglio"
L["Pet frame lifecycle and visibility"] = "Ciclo di vita e visibilità del riquadro del famiglio"
L["Pet Frame Settings"] = "Impostazioni riquadro del famiglio"
L["Pet Frames"] = "Riquadri dei famigli"
L["Pet frames are grouped together in a separate container."] = "I riquadri dei famigli sono raggruppati in un contenitore separato."
L["Pet frames are positioned relative to their owner's frame."] = "I riquadri dei famigli sono posizionati in relazione al riquadro del proprietario."
L["Pet Spacing"] = "Spaziatura dei famigli"
L["Phased"] = "In fase"
L["Phased Icon"] = "Icona in fase"
L["Pick a Text Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "Scegli qui sotto una preimpostazione di progettazione testo per questa disposizione. \"Eredita (globale)\" segue quella globale."
L["Pick a Text Designer template below for this layout. 'Inherit (Global)' follows your global one."] = "Scegli qui sotto un modello di Progettazione testo per questa disposizione. ‘Eredita (globale)’ segue quella globale."
L["Pick an Aura Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "Scegli qui sotto una preimpostazione di progettazione aure per questa disposizione. \"Eredita (globale)\" segue quella globale."
L["Pick an Aura Designer template below for this layout. 'Inherit (Global)' follows your global one."] = "Scegli qui sotto un modello di Progettazione aure per questa disposizione. ‘Eredita (globale)’ segue quella globale."
L["Picked setting: %s%s%s from tab %s%s%s"] = "Impostazione selezionata: %s%s%s dalla scheda %s%s%s"
L["Ping Icon"] = "Icona ping"
L[ [=[Ping icons in raids need the hidden Blizzard raid frames running in the background. Reload to apply this.

Reload now?]=] ] = [=[Le icone ping nelle incursioni richiedono che i riquadri incursione nascosti di Blizzard restino attivi in background. Ricarica per applicare questa modifica.

Ricaricare ora?]=]
L["Pinned"] = "Fissato"
L["pinned"] = "fissato"
L["Pinned %d"] = "Fissati %d"
L["Pinned Frames"] = "Riquadri fissati"
L["Pinned frames are a party/raid feature. Leave on to keep them hidden in arena and battlegrounds, where the constant unit churn can hurt performance. Applies to both party and raid pinned sets."] = "I riquadri fissati sono una funzionalità di gruppo/incursione. Lasciala attiva per tenerli nascosti in arena e nei campi di battaglia, dove il continuo ricambio di unità può danneggiare le prestazioni. Si applica sia ai set fissati di gruppo che a quelli di incursione."
L["Pinned frames are based on your Party or Raid frames — choose which below. Change any setting to override it for these frames; use the reset button beside an overridden setting to revert it to the inherited value."] = "I riquadri fissati si basano sui tuoi riquadri di gruppo o incursione: scegli quale qui sotto. Modifica un’impostazione qualsiasi per sostituirla per questi riquadri; usa il pulsante di ripristino accanto a un’impostazione sostituita per farla tornare al valore ereditato."
L["Pinned frames init, layout changes, boss handler, test mode"] = "Inizializzazione riquadri fissati, cambi di disposizione, gestore boss, modalità di prova"
L["Pinned Units"] = "Unità fissate"
L["Pip Color"] = "Colore degli indicatori"
L["Pip Height"] = "Altezza degli indicatori"
L["Pixel-Perfect Scaling"] = "Ridimensionamento perfetto al pixel"
L["Place %s at %s"] = "Posiziona %s in %s"
L["Placed"] = "Posizionato"
L["PLACED ON FRAME"] = "POSIZIONATO SUL RIQUADRO"
L["Placed on the Frame"] = "Posizionato sul riquadro"
L["PLACEMENT"] = "POSIZIONAMENTO"
L["Play Once"] = "Riproduci una volta"
L["Play when the buff is applied"] = "Riproduci quando il beneficio viene applicato"
L["Player Dispellable"] = "Dissolvibile dal giocatore"
L["Player Frames"] = "Riquadri giocatore"
L["Player Range"] = "Intervallo di giocatori"
L["Players Grow From"] = "I giocatori si espandono da"
L["Players Per Column"] = "Giocatori per colonna"
L["Players Per Row"] = "Giocatori per riga"
L["Players stack horizontally, groups grow top-to-bottom."] = "I giocatori si dispongono orizzontalmente, i gruppi crescono dall’alto verso il basso."
L["Players stack vertically, groups grow left-to-right."] = "I giocatori si dispongono verticalmente, i gruppi crescono da sinistra verso destra."
L["Players you add yourself (drag, the role buttons, or Add Offline Player) always stay pinned. This only affects members added automatically by role: leave it on to keep them after they go offline or leave the group, or off to drop them from the set."] = "I giocatori che aggiungi tu stesso (trascinandoli, tramite i pulsanti dei ruoli o con Aggiungi giocatore offline) restano sempre fissati. Questo riguarda solo i membri aggiunti automaticamente in base al ruolo: lasciala attiva per mantenerli dopo che sono andati offline o hanno lasciato il gruppo, oppure disattivala per rimuoverli dal set."
L["Plays a sound. Nothing changes on the frame."] = "Riproduce un suono. Nulla cambia sul riquadro."
L["Please enter a macro name"] = "Inserisci un nome per la macro"
L["Please enter a profile name."] = "Inserisci il nome di un profilo."
L["Please enter a spell name"] = "Inserisci un nome per l’incantesimo"
L["Please enter macro text"] = "Inserisci il testo della macro"
L["Please select an action!"] = "Seleziona un’azione!"
L["Please set a binding key first."] = "Imposta prima un tasto di assegnazione."
L["Poison"] = "Veleno"
L["Popup and dialog config errors"] = "Errori di configurazione popup e finestre di dialogo"
L["Position"] = "Posizione"
L["Position & anchors"] = "Posizione e ancoraggi"
L["Position managed by: %s"] = "Posizione gestita da: %s"
L["Position Overridden"] = "Posizione sostituita"
L["Position reset."] = "Posizione ripristinata."
L["Power"] = "Potere"
L["Power %"] = "Potere %"
L["Power Bar Alpha"] = "Opacità barra potere"
L["Power Bar Color"] = "Colore barra potere"
L["Power Bar Height"] = "Altezza barra potere"
L["Power Deficit"] = "Deficit potere"
L["Power Externals"] = "Esterne potere"
L["Power Type"] = "Tipo di potere"
L["Power Type gives each resource its own game colour — blue mana, yellow energy, red rage. Class colours every bar by the unit's class instead, and Custom uses one fixed colour for everyone."] = "Tipo di potere assegna a ogni risorsa il colore proprio del gioco — mana blu, energia gialla, rabbia rossa. Classe colora ogni barra in base alla classe dell’unità, mentre Personalizzato usa un colore fisso per tutti."
L["Power Type String"] = "Stringa tipo di potere"
L["Power Word: Fortitude (Priest)"] = "Parola del Potere: Fermezza (Sacerdote)"
L["Pre-configure players before they join the group"] = "Preconfigura i giocatori prima che si uniscano al gruppo"
L["Prefix"] = "Prefisso"
L["Preset:"] = "Preimpostazione:"
L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = [=[Premi un tasto qualsiasi, un pulsante del
mouse o la rotella di scorrimento
(con modificatori se desiderato)]=]
L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = [=[Premi un tasto qualsiasi, un pulsante del
mouse o la rotella di scorrimento
(con modificatori se desiderato)]=]
L["Press Ctrl+A to select all, then Ctrl+C to copy"] = "Premi Ctrl+A per selezionare tutto, poi Ctrl+C per copiare"
L["Press Ctrl+C to copy, then Escape to close"] = "Premi Ctrl+C per copiare, poi Esc per chiudere"
L["Press Ctrl+C to copy:"] = "Premi Ctrl+C per copiare:"
L["Press key/click/scroll..."] = "Premi tasto/clic/scorrimento..."
L["Preview"] = "Anteprima"
L["Preview placeholder (visual mockup)"] = "Segnaposto anteprima (mockup visivo)"
L["Preview Scale"] = "Scala anteprima"
L["Preview Sound"] = "Suono anteprima"
L["Preview:"] = "Anteprima:"
L["Priest"] = "Sacerdote"
L["Priority"] = "Priorità"
L["Priority Debuffs"] = "Penalità prioritarie"
L["Priority:"] = "Priorità:"
L["Private Aura Dispel Overlay"] = "Sovrapposizione dissoluzione aura privata"
L["Private Aura Dispels"] = "Dissoluzioni aura privata"
L["Private Aura Overlay Setup"] = "Configurazione della sovrapposizione delle aure private"
L["Proc"] = "Proc"
L["Proc Start Flash"] = "Lampo iniziale proc"
L["Profile \"%s\" has no overrides."] = "Il profilo \"%s\" non ha sostituzioni."
L["Profile '%s' already exists."] = "Il profilo ‘%s’ esiste già."
L["Profile '%s' does not exist."] = "Il profilo ‘%s’ non esiste."
L["Profile Actions"] = "Azioni profilo"
L["Profile imported successfully!"] = "Profilo importato con successo!"
L["Profile imported: %s"] = "Profilo importato: %s"
L["Profile load, save, switch, full refresh"] = "Caricamento, salvataggio, cambio e aggiornamento completo del profilo"
L["Profile matched to loadout"] = "Profilo associato alla configurazione"
L["Profile Name"] = "Nome del profilo"
L["Profile not found"] = "Profilo non trovato"
L["Profile Settings"] = "Impostazioni profilo"
L["Profile switch to '%s' queued (in combat)"] = "Cambio al profilo ‘%s’ in coda (in combattimento)"
L["Profile:"] = "Profilo:"
L["Profile: %s"] = "Profilo: %s"
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[Profilo: %s%s%s 
%s%d compatibili%s %s%d incompatibili%s %s%d totali%s]=]
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[Profilo: %s%s%s 
%s%d compatibili%s %s%d incompatibili%s %s%d totali%s]=]
L["Profiles"] = "Profili"
L["Profiles include both Party and Raid settings. Exporting and importing always works on the profile as a whole, no matter which mode tab is selected above. Use the 'Export for' and 'Import for' checkboxes in each column to choose which mode's settings are included."] = "I profili includono sia le impostazioni di Gruppo che di Incursione. L’esportazione e l’importazione agiscono sempre sul profilo nel suo complesso, a prescindere da quale scheda modalità sia selezionata sopra. Usa le caselle ‘Esporta per’ e ‘Importa per’ in ciascuna colonna per scegliere le impostazioni di quale modalità includere."
L["Pull Timer"] = "Timer di ingaggio "
L["Pull Timer Duration"] = "Durata timer di ingaggio "
L["Pulls the border inward (positive) or pushes it outward (negative) from the edge. Thickness is how heavy the line is, Inset is how far in it sits, Offset slides the whole border sideways."] = "Spinge il bordo verso l’interno (positivo) o verso l’esterno (negativo) rispetto al bordo del riquadro. Spessore è quanto è marcata la linea, Rientro è quanto è distante, Scostamento fa scorrere l’intero bordo lateralmente."
L["Pulsate"] = "Pulsante"
L["Pulsate Backing Frame"] = "Pulsa riquadro di sfondo"
L["Pulsate Border"] = "Bordo pulsante"
L["Pulse"] = "Pulsare"
L["Pulse Animation"] = "Animazione pulsante"
L["Pulse Overlay"] = "Sovrapposizione pulsazione"
L["Pulses the highlight in and out instead of holding it steady."] = "Fa pulsare l’evidenziazione invece di mantenerla fissa."
L["Purple"] = "Viola"
L["Puts an icon on the party member an enemy is about to hit, so you can react to incoming danger. It works by matching the enemy's target to your group by class, role, race, and sex."] = "Mostra un’icona sul membro del gruppo che un nemico sta per colpire, così puoi reagire al pericolo in arrivo. Funziona confrontando il bersaglio del nemico con il tuo gruppo in base a classe, ruolo, razza e sesso."
L["Question"] = "Domanda"
L["Question:"] = "Domanda:"
L["Quick Bind"] = "Assegnazione rapida"
L["Quick Bind Mode"] = "Modalità assegnazione rapida"
L["Quick Macro"] = "Macro rapida"
L["Quick Macro Builder"] = "Editor macro rapido"
L["QUICK PRESETS"] = "PREIMPOSTAZIONI RAPIDE"
L["Quick Switch CC Profile"] = "Cambio rapido profilo di lancio al clic"
L["Quick Switch Profile"] = "Cambio rapido profilo"
L["Race"] = "Razza"
L["Race / Level / Faction"] = "Razza / Livello / Fazione"
L["Racial"] = "Razziale"
L["Racials"] = "Razziali"
L["Rage"] = "Rabbia"
L["Raid"] = "Incursione"
L["RAID"] = "INCURSIONE"
L["Raid Auto Layouts"] = "Disposizioni automatiche dell’incursione"
L["Raid Buffs"] = "Benefici da incursione"
L["Raid container position writes (jumping/stuck-position bug)"] = "Scritture della posizione del contenitore incursione (bug di salto/blocco posizione)"
L["Raid Cooldowns"] = "Riduttori incursione"
L["Raid Debuffs"] = "Penalità da incursione"
L["Raid Frames"] = "Riquadri incursione"
L["Raid frames are currently disabled. Changes here will apply after re-enabling Raid in the General tab and reloading."] = "I riquadri incursione sono attualmente disattivati. Le modifiche qui verranno applicate dopo aver riattivato Incursione nella scheda Generale e aver ricaricato."
L["Raid frames are disabled. Enable them in General settings to use raid test mode."] = "I riquadri incursione sono disattivati. Attivali nelle impostazioni generali per usare la modalità di prova incursione."
L["Raid frames centered."] = "Riquadri dell’incursione centrati."
L["Raid Group %d"] = "Gruppo incursione %d"
L["Raid Group %d (header)"] = "Gruppo incursione %d (intestazione)"
L["Raid Group Labels"] = "Etichette dei gruppi dell’incursione"
L["Raid In Combat"] = "Incursione in combattimento"
L["Raid Layout Mode"] = "Modalità disposizione incursione"
L["Raid Pinned %d"] = "Fissato incursione %d"
L["Raid Position"] = "Posizione incursione"
L["Raid position reset."] = "Ripristino posizione incursione."
L["Raid Role (MT/MA)"] = "Ruolo incursione (DP/AP)"
L["Raid Role Icon (MT/MA)"] = "Icona ruolo incursione (DP/AP)"
L["Raid Slot %d"] = "Slot incursione %d"
L["Raid Target Icon"] = "Icona bersaglio incursione "
L["Raid to Party"] = "Incursione a gruppo"
L["Raid/Party"] = "Incursione/Gruppo"
L["Raid: %s"] = "Incursione: %s"
L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = [=[Incursione: la disposizione a gruppi ordina all’interno di ciascun gruppo.
La griglia piatta ordina tutti i giocatori insieme.]=]
L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = [=[Incursione: la disposizione a gruppi ordina all’interno di ciascun gruppo.
La griglia piatta ordina tutti i giocatori insieme.]=]
L["Raids"] = "Incursioni"
L["Raids, battlegrounds (1-40)"] = "Incursioni, campi di battaglia (1-40)"
L["Raise strata or frame level if the overlay is hidden by frame text on short/wide frames."] = "Alza lo strato o il livello di profondità del riquadro se la sovrapposizione è nascosta dal testo del riquadro su riquadri corti/larghi."
L["Raise to HIGH if boss debuff icons render behind the frame on small icon sizes."] = "Alza ad ALTO se le icone delle penalità boss vengono renderizzate dietro il riquadro con icone di piccole dimensioni."
L["Range Check Interval"] = "Intervallo controllo portata"
L["Range Check Spell"] = "Incantesimo controllo portata"
L["Range fading checks and cache decisions"] = "Controlli di dissolvenza per portata e decisioni sulla cache"
L["Ranged DPS"] = "DPS a distanza"
L["Ready Check"] = "Appello"
L["Ready Check Icon"] = "Icona appello"
L["Ready to copy"] = "Pronto per la copia"
L["Rebuild the element list from your current built-in name, health, and status text. This replaces all existing Text Designer elements for this mode."] = "Ricostruisce l’elenco degli elementi a partire dal testo integrato attuale di nome, salute e stato. Questo sostituisce tutti gli elementi di progettazione testo esistenti per questa modalità."
L["Received Nicknames"] = "Soprannomi ricevuti"
L["Received nicknames"] = "Soprannomi ricevuti"
L["Received only"] = "Solo ricevuti"
L["Recent"] = "Recenti"
L["Recolours the frame background"] = "Ricolora lo sfondo del riquadro"
L["Recolours the frame itself"] = "Ricolora lo sfondo del riquadro"
L["Recolours the health bar"] = "Ricolora la barra salute"
L["Recolours the health numbers"] = "Ricolora i numeri della salute"
L["Recolours the player's name"] = "Ricolora il nome del giocatore"
L["Recommendation:"] = "Consiglio:"
L["Recommended"] = "Consigliato"
L["Recommended: enable 'All Debuffs' to see all relevant debuffs, especially for healers."] = "Consigliato: attiva \"Tutte le penalità\" per vedere tutte le penalità rilevanti, specialmente per i guaritori."
L["Recovered %d raid settings from interrupted auto layout editing session."] = "Recuperate %d impostazioni dell’incursione dalla sessione interrotta di modifica automatica della disposizione. "
L["Red"] = "Rosso"
L["Red X"] = "X rossa"
L["Reduced Max Health"] = "Salute massima ridotta"
L["Refresh"] = "Aggiorna"
L["Reload"] = "Ricarica"
L["Reload & Disable Blizzard Party"] = "Ricarica e disattiva Blizzard Gruppo"
L["Reload & Disable Blizzard Raid"] = "Ricarica e disattiva Blizzard Incursione"
L["Reload & Enable Blizzard Party"] = "Ricarica e attiva Blizzard Gruppo"
L["Reload & Enable Blizzard Raid"] = "Ricarica e attiva Blizzard Incursione"
L["Reload Later"] = "Ricarica più tardi"
L["Reload Now"] = "Ricarica ora"
L["Reload Required"] = "Ricaricamento richiesto"
L["Reload separators and init confirmation"] = "Separatori di ricarica e conferma inizializzazione"
L["Reload UI"] = "Riavvio IU"
L["Remove"] = "Rimuovi"
L["Remove all bindings from the current profile."] = "Rimuove tutte le assegnazioni dal profilo corrente."
L["Remove Offline"] = "Rimuovi offline"
L["Remove Pinned Set"] = "Rimuovi set fissato"
L["Remove this condition group."] = "Rimuovi questo gruppo di condizioni."
L["Remove this pinned set? Its members and settings will be lost."] = "Rimuovere questo set fissato? I suoi membri e le sue impostazioni andranno persi."
L["Remove this stop"] = "Rimuovi questa tappa"
L["Removes all Aura Designer overrides from this auto layout, restoring it to match your global profile."] = "Rimuove tutte le sostituzioni di progettazione aure da questa disposizione automatica, ripristinandola in base al profilo globale."
L["Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved."] = "Rimuove i membri fissati di questo set dai tuoi riquadri principali di gruppo/incursione, così compaiono solo nel set fissato. Si applica fuori dal combattimento. La tua impostazione di ordinamento dei riquadri viene mantenuta."
L["Removes your player frame from the DandersFrames party display."] = "Rimuove il riquadro del tuo personaggio dalla visualizzazione del gruppo di DandersFrames."
L["Rename"] = "Rinomina"
L["Rename filter:"] = "Rinomina filtro:"
L["Rename preset:"] = "Rinomina preimpostazione:"
L["Rename Profile"] = "Rinomina profilo"
L["Rename template:"] = "Rinomina modello:"
L["Renamed profile: %s → %s"] = "Profilo rinominato: %s → %s"
L["Rendering"] = "Rendering"
L["Renders text with signed-distance-field smoothing for sharper edges at any size. Applies to None and Outline styles only (not Monochrome, Thick, or Shadow)."] = "Renderizza il testo con smussatura signed-distance-field per bordi più nitidi a qualsiasi dimensione. Si applica solo agli stili Nessuno e Contorno (non Monocromatico, Spesso o Ombra)."
L["Replace"] = "Sostituisci"
L["Replace Blizzard's color picker with the DandersFrames color picker for this addon."] = "Sostituisci il selettore colori di Blizzard con il selettore colori di DandersFrames per questo addon."
L["Replace Buffs"] = "Sostituisci benefici"
L["Replace character names with custom nicknames on party and raid frames."] = "Sostituisce i nomi dei personaggi con soprannomi personalizzati sui riquadri di gruppo e incursione."
L["Request"] = "Richiesta"
L["Res + Mass"] = "Res + Massa"
L["Res + Mass + Combat"] = "Res + Massa + Combattimento"
L["Reset"] = "Reimposta"
L["Reset %d %s settings to defaults."] = "Ripristina %d impostazioni di %s ai valori predefiniti."
L["Reset %s settings on %s mode to defaults. Other settings are not affected."] = "Ripristina le impostazioni di %s sulla modalità %s ai valori predefiniti. Le altre impostazioni non sono interessate."
L["Reset %s settings to defaults. This cannot be undone."] = "Ripristina le impostazioni di %s ai valori predefiniti. Questa azione non può essere annullata."
L[ [=[Reset %s settings to defaults?

%s

This cannot be undone.]=] ] = [=[Ripristinare le impostazioni di %s ai valori predefiniti?
 
%s
 
Questa azione non può essere annullata.]=]
L[ [=[Reset %s settings to defaults?

This cannot be undone.]=] ] = [=[Ripristinare le impostazioni di %s ai valori predefiniti?
 
Questa azione non può essere annullata.]=]
L[ [=[Reset %s settings to defaults?

This only affects %s settings on the current %s mode. This cannot be undone.]=] ] = [=[Ripristinare le impostazioni di %s ai valori predefiniti?
 
Questo influisce solo sulle impostazioni di %s nella modalità %s attuale. Questa azione non può essere annullata.]=]
L[ [=[Reset %s settings to defaults?

%s

This cannot be undone.]=] ] = [=[Ripristinare le impostazioni di %s ai valori predefiniti?
 
%s
 
Questa azione non può essere annullata.]=]
L[ [=[Reset %s settings to defaults?

This cannot be undone.]=] ] = [=[Ripristinare le impostazioni di %s ai valori predefiniti?
 
Questa azione non può essere annullata.]=]
L[ [=[Reset %s settings to defaults?

This only affects %s settings on the current %s mode. This cannot be undone.]=] ] = [=[Ripristinare le impostazioni di %s ai valori predefiniti?
 
Questo influisce solo sulle impostazioni di %s nella modalità %s attuale. Questa azione non può essere annullata.]=]
L["Reset All Aura Configs"] = "Reimposta tutte le configurazioni delle aure"
L[ [=[Reset ALL aura configurations to defaults?

This cannot be undone.]=] ] = [=[Ripristinare le impostazioni di %s ai valori predefiniti?

Questa azione non può essere annullata.]=]
L[ [=[Reset ALL aura configurations to defaults?

This cannot be undone.]=] ] = [=[Ripristinare le impostazioni di %s ai valori predefiniti?

Questa azione non può essere annullata.]=]
L[ [=[Reset all Aura Designer settings in this auto layout to match your global profile?

This cannot be undone.]=] ] = [=[Reimpostare tutte le impostazioni di progettazione aure in questa disposizione automatica in base al profilo globale? 
Questa operazione non può essere annullata.]=]
L[ [=[Reset all Aura Designer settings in this auto layout to match your global profile?

This cannot be undone.]=] ] = [=[Reimpostare tutte le impostazioni di progettazione aure in questa disposizione automatica in base al profilo globale? 
Questa operazione non può essere annullata.]=]
L[ [=[Reset all bindings to defaults?

This will set:
• Left Click = Target Unit
• Right Click = Open Menu

%sThis cannot be undone.%s]=] ] = [=[Reimpostare tutte le assegnazioni ai valori predefiniti?

Questo imposterà:
• Clic sinistro = Seleziona unità
• Clic destro = Apri menu 

%sQuesta operazione non può essere annullata.%s]=]
L[ [=[Reset all bindings to defaults?

This will set:
• Left Click = Target Unit
• Right Click = Open Menu

%sThis cannot be undone.%s]=] ] = [=[Reimpostare tutte le assegnazioni ai valori predefiniti?

Questo imposterà:
• Clic sinistro = Seleziona unità
• Clic destro = Apri menu 

%sQuesta operazione non può essere annullata.%s]=]
L["Reset All to Default"] = "Ripristina tutto ai valori predefiniti"
L["Reset Aura Designer to Global"] = "Ripristina progettazione aure al globale"
L["Reset bindings to defaults (Target + Menu). %d custom binding(s) removed."] = "Ripristina le assegnazioni ai valori predefiniti (Bersaglio + Menu). %d assegnazioni personalizzate rimosse."
L["Reset Border to Inherited"] = "Ripristina bordo a ereditato"
L["Reset Colors to Default"] = "Ripristina colori ai valori predefiniti"
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[Ripristinare il profilo corrente ai valori predefiniti? 
Verranno reimpostate ENTRAMBE le impostazioni di gruppo e incursione.]=]
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[Ripristinare il profilo corrente ai valori predefiniti? 
Verranno reimpostate ENTRAMBE le impostazioni di gruppo e incursione.]=]
L["Reset Page"] = "Ripristina pagina"
L["reset party + raid profiles to defaults"] = "ripristina i profili di gruppo e incursione ai valori predefiniti"
L["Reset Position"] = "Reimposta posizione"
L["Reset Position to Global"] = "Ripristina posizione al globale"
L["Reset Profile to Defaults"] = "Ripristina il profilo ai valori predefiniti"
L["reset settings window size/position"] = "ripristina dimensione/posizione della finestra delle impostazioni"
L["Reset this setting to its global value."] = "Ripristina questa impostazione al suo valore globale."
L["Reset to Default"] = "Ripristina al valore predefinito"
L["Reset to Defaults"] = "Ripristina ai valori predefiniti"
L["Reset to Global"] = "Ripristina al valore globale"
L["Reset to Global Order"] = "Ripristina l’ordine globale"
L["Reset to inherited value"] = "Ripristina al valore ereditato"
L["Reset: %s"] = "Ripristina: %s"
L["Resource Bar"] = "Barra risorse"
L["Resource Bar Settings"] = "Impostazioni barra risorse"
L["Resource Colors"] = "Colori risorse"
L["Rested Indicator"] = "Indicatore di riposo"
L["Restore this filter's spell list to its defaults. Other filters are not affected."] = "Ripristina l’elenco incantesimi di questo filtro ai valori predefiniti. Gli altri filtri non sono interessati."
L["Result: %s"] = "Risultato: %s"
L["Resurrection"] = "Resurrezione"
L["Resurrection Icon"] = "Icona resurrezione"
L["Resurrection Icon Tooltips"] = "Descrizioni icona resurrezione"
L["Resurrection Incoming"] = "Resurrezione in arrivo"
L["Resurrection Pending"] = "Resurrezione in sospeso"
L["Reverse Fill"] = "Inverti riempimento"
L["Reverse Fill Direction"] = "Inverti direzione del riempimento"
L["Reverse Order"] = "Inverti ordine"
L["Reverse Overlay Fill"] = "Inverti il riempimento della sovrapposizione"
L["Reverse Position"] = "Inverti posizione"
L["Reverse the sort direction."] = "Inverte la direzione dell’ordinamento."
L["Right"] = "Destra"
L["Right Click"] = "Clic destro"
L["Right Edge"] = "Bordo destro"
L["Right Edge is not available in the Blizzard API."] = "Bordo destro non disponibile nell’API di Blizzard."
L["Right of Health Bar"] = "A destra della barra della salute"
L["Right of Owner"] = "A destra del proprietario"
L["Right of Party"] = "A destra del gruppo"
L["Right of Raid"] = "A destra dell’incursione"
L["Right to Left"] = "Da destra a sinistra"
L["Right-click"] = "Clic destro"
L["Right-click to delete"] = "Clic destro per eliminare"
L["Right-click to save"] = "Clic destro per salvare"
L["Right-Click:"] = "Clic destro:"
L["Right-click: Edit/View"] = "Clic destro: Modifica/Visualizza"
L["Ripple"] = "Increspatura"
L["Rogue"] = "Ladro"
L["Role"] = "Ruolo"
L["Role Colors"] = "Colori ruolo"
L["Role Debuffs"] = "Penalità di ruolo"
L["Role Icon"] = "Icona ruolo"
L["Role icon show/hide decisions and combat transitions"] = "Decisioni di comparsa/scomparsa dell’icona ruolo e transizioni di combattimento"
L["Role Priority"] = "Priorità del ruolo"
L["Row Spacing"] = "Spaziatura tra righe"
L["Rows"] = "Righe"
L["Rows Grow From"] = "Le righe si espandono da"
L["Rule #%d (%s) is higher in the list and already matches these names, so this rule never applies. Move it above #%d to use it."] = "La regola #%d (%s) è più in alto nell’elenco e già corrisponde a questi nomi, quindi questa regola non si applica mai. Spostala sopra la #%d per usarla."
L["Rules are checked top to bottom — the first one that matches a name wins. Drag a row by its grip to change priority."] = "Le regole vengono controllate dall’alto verso il basso: la prima che corrisponde a un nome vince. Trascina una riga tramite la sua maniglia per cambiarne la priorità."
L["Run"] = "Esegui"
L["Run %s again to turn this off."] = "Esegui di nuovo %s per disattivarlo."
L["Run Overlay Setup Wizard"] = "Avvia la procedura guidata di configurazione della sovrapposizione"
L["Run Script"] = "Esegui script"
L["Run Setup Wizard"] = "Avvia la procedura guidata di configurazione"
L["Runic Power"] = "Potenza runica"
L["Runtime"] = "Runtime"
L["Runtime: %s"] = "Runtime: %s"
L["s"] = "s"
L["Save"] = "Salva"
L["Save & Close"] = "Salva e chiudi"
L["Save Anyway"] = "Salva comunque"
L["Save Changes"] = "Salva modifiche"
L["Saved"] = "Salvato"
L["Saved Nicknames"] = "Soprannomi salvati"
L["Saved nicknames"] = "Soprannomi salvati"
L["Scale"] = "Scala"
L["Screen (Free)"] = "Schermo (libero)"
L["Script executed successfully."] = "Script eseguito correttamente."
L["Script Runner"] = "Esecutore script"
L["Scroll Down"] = "Scorri giù"
L["Scroll Up"] = "Scorri su"
L["Search fonts..."] = "Cerca caratteri..."
L["Search Results"] = "Risultati ricerca"
L["Search sounds..."] = "Cerca suoni..."
L["Search spells..."] = "Cerca incantesimi..."
L["Search textures..."] = "Cerca trame..."
L["Search unavailable during combat"] = "Ricerca non disponibile durante il combattimento"
L["Search..."] = "Cerca..."
L["Seconds"] = "Secondi"
L["Secure header creation, attributes and re-anchoring"] = "Creazione intestazioni sicure, attributi e riancoraggio"
L["Secure position handler trigger and snippet runs"] = "Attivatore del gestore posizione sicura ed esecuzione snippet"
L["Secure sort handler, snippets and frame registration"] = "Gestore ordinamento sicuro, snippet e registrazione riquadri"
L["See Also:"] = "Vedi anche:"
L["Segment Reveal"] = "Rivelazione segmento"
L["Select a debuff to hide it from this bar. These are the only debuffs the game lets us hide."] = "Seleziona una penalità per nasconderla da questa barra. Queste sono le uniche penalità che il gioco ci permette di nascondere."
L["Select a destination"] = "Seleziona una destinazione"
L["Select a spell"] = "Seleziona un incantesimo"
L["Select a step to edit"] = "Seleziona un passaggio da modificare"
L["Select All Text"] = "Seleziona tutto il testo"
L["Select any tab"] = "Seleziona qualsiasi scheda"
L["Select Class"] = "Seleziona classe"
L["Select indicator..."] = "Seleziona indicatore..."
L["Select or create a wizard"] = "Seleziona o crea una procedura guidata"
L["Select trigger for %s"] = "Seleziona l’attivatore per %s"
L["Select which spell to use for range checking. Auto will use your spec's default healing/friendly spell."] = "Seleziona quale incantesimo usare per il controllo della portata. Automatico userà l’incantesimo di cura/amichevole predefinito della tua specializzazione."
L["Select..."] = "Seleziona..."
L["Selected filters are combined — a buff matching any of them is shown."] = "I filtri selezionati vengono combinati — viene mostrato un beneficio che corrisponde a uno qualsiasi di essi."
L["Selected: %d"] = "Selezionato: %d"
L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = [=[La selezione di un’opzione disattiverà gli
altri addon e ricaricherà l’interfaccia.]=]
L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = [=[La selezione di un’opzione disattiverà gli
altri addon e ricaricherà l’interfaccia.]=]
L["Selection"] = "Selezione"
L["Selection Highlight"] = "Evidenziazione della selezione"
L["Selection Settings"] = "Impostazioni di selezione"
L["Self"] = "Se stesso"
L["Self Position"] = "Posizione personale"
L["Self-Target Color"] = "Colore bersaglio personale"
L["Separate Combat Fade"] = "Dissolvenza separata in combattimento"
L["Separate In-Combat Fade"] = "Dissolvenza separata in combattimento"
L["Separate Melee & Ranged DPS"] = "Separa DPS corpo a corpo e a distanza"
L["Separate Pet Group"] = "Gruppo separato di famigli"
L["Separator"] = "Separatore"
L["Set a font and outline style, then click Apply to update ALL text elements."] = "Imposta un carattere e uno stile di contorno, poi fai clic su Applica per aggiornare TUTTI gli elementi di testo."
L["Set Focus"] = "Imposta Focus"
L["Set per indicator. Can't blend colors — always steps."] = "Impostato per indicatore. Non può sfumare i colori — procede sempre a gradini."
L["Set the per-dispel-type colours on the %s."] = "Imposta i colori per tipo di dissoluzione sul %s."
L["Set up separately for each specialization."] = "Configura separatamente per ogni specializzazione."
L[ [=[Setting: %s
Current value: %s

Enter the value to set, or highlight for the user.]=] ] = [=[Impostazione: %s
Valore corrente: %s

Inserisci il valore da impostare oppure evidenzialo per l’utente.]=]
L[ [=[Setting: %s
Current value: %s

What should happen when '%s' is selected?]=] ] = [=[Impostazione: %s
Valore corrente: %s

Cosa dovrebbe succedere quando viene selezionato '%s'?]=]
L[ [=[Setting: %s
Current value: %s

Enter the value to set, or highlight for the user.]=] ] = [=[Impostazione: %s
Valore corrente: %s

Inserisci il valore da impostare oppure evidenzialo per l’utente.]=]
L[ [=[Setting: %s
Current value: %s

What should happen when '%s' is selected?]=] ] = [=[Impostazione: %s
Valore corrente: %s

Cosa dovrebbe succedere quando viene selezionato '%s'?]=]
L["Settings"] = "Impostazioni"
L["Settings Font"] = "Carattere impostazioni"
L["Settings Font Outline"] = "Contorno carattere impostazioni"
L["Settings on this page apply globally — changes persist across both the Party and Raid sections."] = "Le impostazioni di questa pagina si applicano globalmente: le modifiche persistono sia nella sezione Gruppo sia in quella Incursione."
L["Settings Panel Appearance"] = "Aspetto pannello impostazioni"
L["Settings search: breadcrumb resolution and navigation failures"] = "Ricerca impostazioni: risoluzione breadcrumb e fallimenti di navigazione"
L["Settings to Apply"] = "Impostazioni da applicare"
L["Settings to include"] = "Impostazioni da includere"
L["Settings window internals — slider drag paths, relayout"] = "Interni della finestra delle impostazioni — percorsi di trascinamento del cursore, riorganizzazione"
L["Setup"] = "Configurazione"
L["Setup Wizards"] = "Procedure guidate di configurazione"
L["Shadow"] = "Ombra"
L["Shadow Color"] = "Colore dell’ombra"
L["Shadow Colour"] = "Colore ombra"
L["Shadow offset and colour are controlled in General > Global Fonts."] = "Lo scostamento e il colore dell’ombra sono controllati in Generale > Caratteri globali."
L["Shadow offset and colour are set in %s."] = "Lo scostamento e il colore dell’ombra si impostano in %s."
L["Shadow Offset X"] = "Scostamento ombra X"
L["Shadow Offset Y"] = "Scostamento ombra Y"
L["Shadow Settings"] = "Impostazioni dell’ombra"
L["Shadow settings are controlled in General > Global Fonts."] = "Le impostazioni dell’ombra sono controllate in Generale > Caratteri globali."
L["Shadow Size"] = "Dimensione ombra"
L["Shadow X Offset"] = "Scostamento X dell’ombra"
L["Shadow Y Offset"] = "Scostamento Y dell’ombra"
L["Shaman"] = "Sciamano"
L["Shape"] = "Forma"
L["Share now"] = "Condividi ora"
L["Share via"] = "Condividi tramite"
L["Shared"] = "Condiviso"
L["Shared across all your specializations."] = "Condiviso tra tutte le tue specializzazioni."
L["Shared Border"] = "Bordo condiviso"
L["Shared by all duration text."] = "Condiviso da tutto il testo della durata."
L["Sharing & Sync"] = "Condivisione e sincronizzazione"
L["Shields & Heals"] = "Scudi e cure"
L["Shift+Left Click"] = "Maiusc + clic sinistro"
L["Shift+Right Click"] = "Maiusc + clic destro"
L["Shortens the bar so it sits inside the frame border instead of spanning its full length. Leave off to keep the bar exactly as long as the health bar, with the frame border overlapping its ends."] = "Accorcia la barra in modo che stia dentro il bordo del riquadro invece di occupare l'intera lunghezza. Lascialo disattivato per mantenere la barra esattamente della stessa lunghezza della barra salute, con il bordo del riquadro che ne sovrappone le estremità."
L["Shortest Remaining"] = "Rimanente più breve"
L["Show"] = "Mostra"
L["Show a pulsing yellow glow around the frame."] = "Mostra un bagliore giallo pulsante attorno al riquadro."
L["Show All Roles Out of Combat"] = "Mostra tutti i ruoli fuori dal combattimento"
L["Show Arrow Prefix"] = "Mostra prefisso freccia"
L["Show Arrow Suffix"] = "Mostra suffisso freccia"
L["Show as Text"] = "Mostra come testo"
L["Show Auras"] = "Mostra aure"
L["Show Background"] = "Mostra sfondo"
L["Show Border"] = "Mostra bordo"
L["Show Buffs"] = "Mostra benefici"
L["Show Cooldown Swipe"] = "Mostra animazione di scorrimento del recupero"
L["Show Corner Marker"] = "Mostra indicatore d’angolo"
L["show DandersFrames users in your group"] = "mostra gli utenti di DandersFrames nel tuo gruppo"
L["Show Debuffs"] = "Mostra penalità"
L["Show Dispel Icon"] = "Mostra icona di dissoluzione"
L["Show Dispel Symbol"] = "Mostra simbolo dissoluzione"
L["Show Dispel Text"] = "Mostra testo dissoluzione"
L["Show DPS"] = "Mostra DPS"
L["Show Duration"] = "Mostra durata"
L["Show Duration Numbers"] = "Mostra numeri della durata"
L["Show Duration Text"] = "Mostra testo della durata"
L["Show every buff with no filtering."] = "Mostra tutti i benefici senza alcun filtro."
L["Show every debuff with no filtering."] = "Mostra tutte le penalità senza alcun filtro."
L["Show Expiring Border"] = "Mostra bordo in scadenza"
L["Show Expiring Tint"] = "Mostra tinta in scadenza"
L["Show for Roles"] = "Mostra per ruoli"
L["Show Frame Border"] = "Mostra bordo del riquadro"
L["Show Gradient"] = "Mostra gradiente"
L["Show Group Label"] = "Mostra etichetta del gruppo"
L["Show Healer"] = "Mostra guaritore"
L["Show Heals From"] = "Mostra cure da"
L["Show health bars for player and party/raid member pets, anchored to their owner's frame. Pet frames hide when owner dies."] = "Mostra le barre della salute per i familiari del giocatore e dei membri del gruppo/incursione, ancorate al riquadro del proprietario. I riquadri dei familiari si nascondono quando il proprietario muore."
L["Show Health Percentage"] = "Mostra percentuale di salute"
L["Show Icon"] = "Mostra icona"
L["Show In Combat"] = "Mostra in combattimento"
L["Show in content types:"] = "Mostra nei tipi di contenuto:"
L["Show in Solo Mode"] = "Mostra in modalità in solitaria"
L["Show In-Combat Fade When Hovering"] = "Mostra la dissolvenza da combattimento al passaggio del mouse"
L["Show Interrupted Visual"] = "Mostra visuale di interruzione"
L["Show Label"] = "Mostra etichetta"
L["Show LFG Eye for Cross-Instance"] = "Mostra l’occhio In cerca di gruppo per cross-instanza"
L["Show Main Assist"] = "Mostra assistente principale"
L["Show Main Tank"] = "Mostra difensore principale"
L["Show me"] = "Mostrami"
L["Show Minimap Button"] = "Mostra pulsante minimappa"
L["Show Offscreen Nameplates"] = "Mostra barre fuori schermo"
L["Show older releases"] = "Mostra versioni precedenti"
L["Show On Current Health Only"] = "Mostra solo sulla salute attuale"
L["Show on Hover Only"] = "Mostra solo al passaggio del mouse"
L["Show only friendly boss units that can be healed"] = "Mostra solo unità boss amichevoli che possono essere curate"
L["Show Out of Combat"] = "Mostra fuori dal combattimento"
L["Show Overheal"] = "Mostra sovracura"
L["Show Overlay For"] = "Mostra la sovrapposizione per"
L["Show Overshield Glow"] = "Mostra bagliore di sovrascudo"
L["Show Party/Raid Side Menu"] = "Mostra menu laterale gruppo/incursione"
L["Show Pets"] = "Mostra famigli"
L["Show Power Bar"] = "Mostra barra potere"
L["Show rested indicators when in a rested area (inn, city)."] = "Mostra indicatori di riposo quando sei in un’area di riposo (locanda, città)."
L["Show Shadow"] = "Mostra ombra"
L["Show Spell Name"] = "Mostra nome incantesimo"
L["Show Stacks"] = "Mostra accumuli"
L["Show Tank"] = "Mostra difensore"
L["Show Target Name"] = "Mostra nome bersaglio"
L["Show Text"] = "Mostra testo"
L["Show the animated ZZZ icon on the player frame."] = "Mostra l'icona animata ZZZ sul riquadro del giocatore."
L["Show the DF color picker when any addon opens a color picker."] = "Mostra il selettore colori DF quando qualsiasi addon apre un selettore colori."
L["Show the login message"] = "Mostra il messaggio di accesso"
L["Show Timer"] = "Mostra timer"
L["Show Untargeted Casts"] = "Mostra lanci non mirati"
L["Show When Missing"] = "Mostra quando mancante"
L["Show X Mark"] = "Mostra X"
L["Show:"] = "Mostra:"
L["Showing %d of %d effects. Untick any you don't want this indicator to show."] = "Mostrando %d di %d effetti. Deseleziona quelli che non vuoi che questo indicatore mostri."
L["Shows a bar on each icon that drains with the aura's remaining time."] = "Mostra una barra su ogni icona che si svuota con il tempo rimanente dell’aura."
L["Shows a bar when an enemy is casting a spell targeting a party/raid member."] = "Mostra una barra quando un nemico sta lanciando un incantesimo contro un membro del gruppo o dell’incursione."
L["Shows a border ring around the entire frame when a boss debuff is active."] = "Mostra un bordo attorno all’intero riquadro quando è attiva una penalità del boss."
L["Shows a colored border/glow when a dispellable debuff is present."] = "Mostra un bordo/alone colorato quando è presente una penalità dissolvibile."
L["Shows a glow at max health when absorb exceeds the clamp limit."] = "Mostra un bagliore alla salute massima quando l’assorbimento supera il limite di blocco."
L["Shows a group member's ping on the frame of the unit they pinged."] = "Mostra il ping di un membro del gruppo sul riquadro dell'unità che ha segnalato."
L["Shows a short letter code on each debuff for its dispel type — Ma for Magic, Po for Poison, and so on. Uses the game's own wording for your language."] = "Mostra un breve codice a lettere su ogni penalità per il suo tipo di dissoluzione — Ma per Magia, Ve per Veleno, e così via. Usa la dicitura del gioco per la tua lingua."
L["Shows an icon when an enemy is casting a spell targeting a party/raid member."] = "Mostra un’icona quando un nemico sta lanciando un incantesimo che bersaglia un membro del gruppo/incursione."
L["Shows an icon when party members have a defensive cooldown active (Pain Suppression, Ironbark, etc.)."] = "Mostra un’icona quando i membri del gruppo hanno un difensivo attivo (Soppressione del Dolore, Ironbark, ecc.)."
L["Shows crossed swords on a party/raid member who is in combat."] = "Mostra spade incrociate su un membro del gruppo o dell’incursione che è in combattimento."
L["Shows effects that reduce incoming healing (like Necrotic stacks)."] = "Mostra effetti che riducono le cure in arrivo (come gli accumuli di Necrosi)."
L["Shows icon when party members are missing raid buffs."] = "Mostra un’icona quando i membri del gruppo sono privi dei benefici da incursione."
L["Shows incoming targeted spells on YOU in the center of your screen."] = "Mostra gli incantesimi mirati in arrivo SU DI TE al centro dello schermo."
L["Shows on a friendly party/raid member carrying a battleground objective (flag, orb). Only active inside battlegrounds."] = "Mostra su un membro amico del gruppo o dell’incursione che porta un obiettivo del campo di battaglia (bandiera, sfera). Attivo solo all’interno dei campi di battaglia."
L["Shows the ping wheel & party management menu when Blizzard frames are disabled."] = "Mostra la ruota di ping e il menu di gestione del gruppo quando i riquadri di Blizzard sono disattivati."
L["Shows the ping wheel & party management menu."] = "Mostra la ruota ping e il menu di gestione del gruppo."
L["Sides Axis"] = "Asse lati"
L["Sides Only"] = "Solo lati"
L["Single Select"] = "Selezione singola"
L["Size"] = "Dimensioni"
L["Size & Orientation"] = "Dimensioni e orientamento"
L["Size & Spacing"] = "Dimensioni e spaziatura"
L["Size Step"] = "Fattore dimensione"
L["Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Height slider below greys out while this is on."] = "Adatta ogni riquadro del famiglio a quello del proprietario, così la coppia resta allineata quando ridimensioni i riquadri unità. Il cursore Altezza qui sotto si disattiva mentre questa opzione è attiva."
L["Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Width slider below greys out while this is on."] = "Adatta ogni riquadro del famiglio a quello del proprietario, così la coppia resta allineata quando ridimensioni i riquadri unità. Il cursore Larghezza qui sotto si disattiva mentre questa opzione è attiva."
L["Skip for now"] = "Salta per ora"
L["Skip the highlight on tanks in your group — they are supposed to have threat, so lighting them up is noise. Everyone else still shows."] = "Salta l’evidenziazione sui difensori del tuo gruppo — hanno già la minaccia per definizione, quindi evidenziarli è solo rumore. Tutti gli altri vengono comunque mostrati."
L["Skyfury (Shaman)"] = "Furia del Cielo (Sciamano)"
L["Smart Res:"] = "Res intelligente:"
L["Smart Resurrection"] = "Resurrezione intelligente"
L["Smooth"] = "Fluido"
L["Smooth Bar Animation"] = "Animazione fluida della barra"
L["Snap to Grid"] = "Aggancia alla griglia"
L["Snaps sizes and borders to exact pixels for crisp rendering."] = "Aggancia dimensioni e bordi ai pixel esatti per un rendering nitido."
L["Solid"] = "Solido"
L["Solid (BLEND)"] = "Solido (BLEND)"
L["Solid Border"] = "Bordo solido"
L["Solid Square"] = "Quadrato pieno"
L["Solo Mode"] = "Modalità in solitaria"
L["Solo mode %s"] = "Modalità in solitaria %s"
L["Solo Mode: Show your player frame when not in a group."] = "Modalità in solitaria: mostra il riquadro del giocatore quando non sei in un gruppo."
L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = [=[Alcune assegnazioni utilizzano incantesimi non 
disponibili per la tua classe o specializzazione attuale.]=]
L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = [=[Alcune assegnazioni utilizzano incantesimi non 
disponibili per la tua classe o specializzazione attuale.]=]
L["Sort by Class (within role)"] = "Ordina per classe (all’interno del ruolo)"
L["Sort Order"] = "Ordine di ordinamento"
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = [=[Ordina i membri del gruppo per ruolo, classe e nome.

Ordine di priorità: posizione personale > ruolo > classe > nome]=]
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = [=[Ordina i membri del gruppo per ruolo, classe e nome.

Ordine di priorità: posizione personale > ruolo > classe > nome]=]
L["Sort your own auras before other players'. Unavailable on Default (which already shows yours first) and on Order Applied (which keeps one fixed order)."] = "Ordina le tue aure prima di quelle degli altri giocatori. Non disponibile su Predefinito (che già mostra le tue per prime) e su Ordine di applicazione (che mantiene un ordine fisso)."
L["Sorted with Group"] = "Ordinato con il gruppo"
L["Sorting"] = "Ordinamento"
L["Sound"] = "Suono"
L["Sound Alert"] = "Avviso sonoro"
L["Sound Alerts"] = "Avvisi sonori"
L["Sound alerts only work when you are in a group."] = "Gli avvisi sonori funzionano solo quando sei in un gruppo."
L["Sound alerts play when anyone gains this buff, including your own casts."] = "Gli avvisi sonori si riproducono quando chiunque ottiene questo beneficio, incluse le tue stesse aure lanciate."
L["Sound Channel"] = "Canale audio"
L["Sound Effects"] = "Effetti audio"
L["Sound file could not be played: %s"] = "Impossibile riprodurre il file audio: %s"
L["Source"] = "Origine"
L["Source Mode"] = "Modalità sorgente"
L["Spacing"] = "Spaziatura"
L["Spacing X"] = "Spaziatura X"
L["Spacing Y"] = "Spaziatura Y"
L["Spark"] = "Scintilla"
L["Spec Default"] = "Specializzazione predefinita"
L["Spec:"] = "Specializzazione:"
L["Specialization"] = "Specializzazione"
L["Specialization data not available."] = "Dati della specializzazione non disponibili."
L["Spell database may be outdated."] = "Il database degli incantesimi potrebbe non essere aggiornato."
L["Spell database: %s (build %d)"] = "Database incantesimi: %s (build %d)"
L["Spell Group"] = "Gruppo incantesimo"
L["Spell Icon"] = "Icona incantesimo"
L["Spell ID"] = "ID incantesimo"
L["Spell IDs: %s"] = "ID incantesimo: %s"
L["Spell Name"] = "Nome incantesimo"
L["Spell Name Position"] = "Posizione nome incantesimo"
L["Spell:"] = "Incantesimo:"
L["Spells"] = "Incantesimi"
L["Spells flagged as important by Blizzard."] = "Incantesimi contrassegnati come importanti da Blizzard."
L["Spells you choose yourself"] = "Incantesimi che scegli tu stesso"
L["Split (Mine + Others)"] = "Dividi (io + altri)"
L["Square"] = "Quadrato"
L["Square Color"] = "Colore quadrato"
L["Stack Anchor"] = "Ancoraggio degli accumuli"
L["Stack Count"] = "Contatore degli accumuli"
L["Stack Font"] = "Carattere degli accumuli"
L["Stack Gained"] = "Accumulo ottenuto"
L["Stack Minimum"] = "Soglia minima degli accumuli"
L["Stack Offset X"] = "Scostamento X degli accumuli"
L["Stack Offset Y"] = "Scostamento Y degli accumuli"
L["Stack Outline"] = "Contorno degli accumuli"
L["Stack Scale"] = "Scala degli accumuli"
L["Stack Text"] = "Testo degli accumuli"
L["Stack Text Color"] = "Colore del testo degli accumuli"
L["Standalone"] = "Autonomo"
L["Standard"] = "Standard"
L["Standard buff visibility is managed on the Buff Bar page."] = "La visibilità dei benefici standard si gestisce nella pagina Barra benefici."
L["Standard Buffs"] = "Benefici standard"
L["Standard Buffs are also visible on frames."] = "Anche i benefici standard sono visibili nei riquadri."
L["Star"] = "Stella"
L["START"] = "INIZIO"
L["Start"] = "Inizio"
L["Start (Left/Top)"] = "Inizio (Sinistra/Sopra)"
L["Start = Left/Top, End = Right/Bottom depending on direction."] = "Inizio = Sinistra/Sopra, Fine = Destra/Sotto a seconda della direzione."
L["Start Delay (sec)"] = "Ritardo di avvio (sec)"
L["Start of Group"] = "Inizio del gruppo"
L[ [=[Start: Above/left of groups.
Center: Middle of the group.
End: Below/right of groups.]=] ] = [=[Inizio: sopra/a sinistra dei gruppi.
Centro: al centro del gruppo.
Fine: sotto/a destra dei gruppi.]=]
L[ [=[Start: Above/left of groups.
Center: Middle of the group.
End: Below/right of groups.]=] ] = [=[Inizio: sopra/a sinistra dei gruppi.
Centro: al centro del gruppo.
Fine: sotto/a destra dei gruppi.]=]
L["Starts at"] = "Inizia a"
L["Starts with"] = "Inizia con"
L["Starts with: matches any character whose name begins with this text."] = "Inizia con: corrisponde a qualsiasi personaggio il cui nome inizia con questo testo."
L["State Overrides"] = "Sostituzioni di stato"
L["Static"] = "Statico"
L["Static (No Reorder)"] = "Statico (nessun riordino)"
L["Status"] = "Stato"
L["Status Icon Text Settings"] = "Impostazioni testo icone di stato"
L["Status Icons"] = "Icone di stato"
L["Status Text"] = "Testo di stato"
L["Status Text (Dead/Offline)"] = "Testo di stato (Morto/Offline)"
L["Status Text Alpha"] = "Opacità testo di stato"
L["Step %d of %d"] = "Passo %d di %d"
L["Step 1: Click here with desired key combo"] = "Passo 1: fai clic qui con la combinazione di tasti desiderata"
L["Step 2: Select Action"] = "Passo 2: seleziona azione"
L["Step 3: Combat Condition (optional)"] = "Passo 3: condizione di combattimento (opzionale)"
L["Step Editor"] = "Editor dei passaggi"
L["Step ID"] = "ID passaggio"
L["Steps"] = "Passaggi"
L["steps"] = "gradini"
L["Stops the raid buffs tracked here from also taking up a slot in the normal buff row, so the missing-buff icon is the only place they appear."] = "Impedisce ai benefici incursione tracciati qui di occupare anche uno slot nella fila benefici normale, così l’icona di beneficio mancante è l’unico posto in cui compaiono."
L["Style"] = "Stile"
L["Suffix"] = "Suffisso"
L["Summary"] = "Riepilogo"
L["Summary Step"] = "Passaggio riepilogo"
L["Summon"] = "Evoca"
L["Summon Icon"] = "Icona evocazione"
L["Support / diagnostics"] = "Supporto / diagnostica"
L["Support DandersFrames Development"] = "Sostieni lo sviluppo di DandersFrames"
L["Support DandersFrames on Patreon"] = "Sostieni DandersFrames su Patreon"
L["Support with Patreon"] = "Sostieni con Patreon"
L["Support with PayPal"] = "Sostieni con PayPal"
L["Switched to profile: %s"] = "Passato al profilo: %s"
L["Switched to profile: %s (%s)"] = "Passato al profilo: %s (%s)"
L["Switches to a second color while the buff is inside its refresh window — the moment when recasting wastes none of the remaining time. The game sets this window per spell, so there is no threshold to choose. Buffs you cannot refresh never have one."] = "Passa a un secondo colore mentre il beneficio è nella sua finestra di rinnovo — il momento in cui rilanciarlo non spreca nessun tempo rimanente. Il gioco imposta questa finestra per ogni incantesimo, quindi non c’è una soglia da scegliere. I benefici che non possono essere rinnovati non ne hanno mai una."
L["Symbiotic Relationship"] = "Relazione simbiotica"
L["Symbol Opacity"] = "Opacità simbolo"
L["Symbol Position"] = "Posizione simbolo"
L["Symbol Size"] = "Dimensione simbolo"
L["Sync"] = "Sincronizza"
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[Sincronizzare le impostazioni %s?

Questo copierà le impostazioni attuali di %s su %s e le manterrà sincronizzate]=]
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[Sincronizzare le impostazioni %s?

Questo copierà le impostazioni attuali di %s su %s e le manterrà sincronizzate]=]
L["Sync from WoW"] = "Sincronizza da WoW"
L["Sync with %s"] = "Sincr. con %s"
L["Sync with Raid"] = "Sincronizza con Incursione"
L["Sync: %s"] = "Sincronizzazione: %s"
L["Synced with %s"] = "Sincronizzato con %s"
L["Synced: %s"] = "Sincronizzato: %s"
L["Tank"] = "Difensore"
L["Tank Cooldowns"] = "Riduttori difensore"
L["Tank Icon Path"] = "Percorso icona difensore"
L["Tank Text"] = "Testo difensore"
L["Tanking (Red)"] = "In difesa (rosso)"
L["Tanking Text"] = "Testo in difesa"
L["Tanks"] = "Difensori"
L["Target"] = "Bersaglio"
L["Target Marker Icon"] = "Icona indicatore bersaglio"
L["Target Name"] = "Nome bersaglio"
L["Target Name Class Color"] = "Colore classe nome bersaglio"
L["Target Name Position"] = "Posizione nome bersaglio"
L["Target on cast"] = "Imposta come bersaglio al lancio"
L["Target Order"] = "Ordine bersaglio"
L["Target Type:"] = "Tipo di bersaglio:"
L["Target Unit"] = "Seleziona unità"
L["Target unit when click-casting"] = "Imposta come bersaglio l’unità durante il lancio al clic"
L["Targeted List"] = "Elenco mirato"
L["Targeted List cast pickup + why a cast was dropped, stop, interrupter lookup"] = "Acquisizione lancio dell’Elenco mirato + motivo per cui un lancio è stato scartato, interrotto, ricerca interruttore"
L["Targeted List is a Party-only feature. Switch to Party mode to configure."] = "L’elenco mirato è una funzionalità esclusiva del Gruppo. Passa alla modalità Gruppo per configurarla."
L["Targeted Spell Alpha"] = "Opacità degli incantesimi mirati"
L["Targeted Spell Click-Through"] = "Incantesimi mirati attraversabili dai clic"
L["Targeted Spells"] = "Incantesimi mirati"
L["Targeted Spells (on frames)"] = "Incantesimi mirati (sui riquadri)"
L["Targeted Spells can't tell %s apart (identical class/race/sex/role) — their casts won't show on frames."] = "Gli incantesimi mirati non riescono a distinguere %s (stessa classe/razza/sesso/ruolo): i loro lanci non verranno mostrati sui riquadri."
L["Targeted Spells guesses who an enemy is targeting from their class, role, race, and sex. Members who share all four can't be told apart and won't show an icon."] = "Gli incantesimi mirati indovinano chi sta prendendo di mira un nemico in base a classe, ruolo, razza e sesso. I membri che condividono tutti e quattro questi valori non possono essere distinti e non mostreranno un’icona."
L["Targeted Spells is back"] = "Gli incantesimi mirati sono tornati"
L[ [=[Targeted Spells isn't available on raid frames — too many members share the same class, role, race, and sex to tell them apart.

Personal Targeted Spells still works for casts targeting you.]=] ] = [=[Gli incantesimi mirati non sono disponibili sui riquadri incursione — troppi membri condividono la stessa classe, ruolo, razza e sesso per poterli distinguere.
 
Gli incantesimi mirati personali continuano a funzionare per i lanci che ti prendono di mira.]=]
L["Targeting Fallback:"] = "Fallback di targeting:"
L["Targeting: %s"] = "Puntamento: %s"
L["Template Name"] = "Nome modello"
L["Template:"] = "Modello:"
L["Templates"] = "Modelli"
L["Templates can be used by Party, Raid, Auto Layouts and Pinned Frames."] = "I modelli possono essere usati da Gruppo, Incursione, Disposizioni automatiche e Riquadri fissati."
L["Test"] = "Prova"
L["Test Count"] = "Numero prove"
L["Test frames stay visible while frames are unlocked - they will hide when you lock."] = "I riquadri di prova restano visibili mentre i riquadri sono sbloccati - si nasconderanno quando li blocchi."
L["Test Mode"] = "Modalità prova"
L["Test mode disabled."] = "Modalità prova disattivata."
L["Test mode enabled."] = "Modalità prova attivata."
L["Test mode ended — entering combat."] = "Modalità prova terminata — entrata in combattimento."
L["Test Mode: %s"] = "Modalità prova: %s"
L["Text"] = "Testo"
L["Text Alpha"] = "Opacità testo"
L["Text Color"] = "Colore del testo"
L["Text Colors:"] = "Colori del testo:"
L["Text Designer"] = "Progettazione testo"
L["Text Designer is disabled"] = "Progettazione testo disattivata"
L["Text Designer Preset"] = "Preimpostazione progettazione testo"
L["Text Designer render and mirror state"] = "Rendering di Progettazione testo e stato speculare"
L["Text Designer Template"] = "Modello di Progettazione testo"
L["Text Elements"] = "Elementi di testo"
L["Text Font"] = "Carattere testo"
L["Text Format"] = "Formato del testo"
L["Text Group"] = "Gruppo di testo"
L["Text Groups"] = "Gruppi di testo"
L["Text Position"] = "Posizione testo"
L["Text Scale"] = "Scala del testo"
L["Texts"] = "Testi"
L["Texture"] = "Trama"
L["Texture & Colors"] = "Trama e colori"
L["Texture and atlas resolution, including missing-file fallback"] = "Risoluzione texture e atlante, incluso il fallback per file mancanti\"L[\"That binding already exists.\"] = \"Questa assegnazione esiste già."
L["That binding already exists."] = "Questa assegnazione esiste già."
L["That doesn't look like a filter string."] = "Non sembra una stringa filtro."
L["That filter string is corrupt or incomplete."] = "Questa stringa filtro è corrotta o incompleta."
L["That filter string is too large."] = "Questa stringa filtro è troppo grande."
L["That's a click casting string. Import it from the Click Casting page instead."] = "Questa è una stringa di lancio al clic. Importala invece dalla pagina Lancio al clic."
L["That's a profile string. Import it from the Profiles page instead."] = "Questa è una stringa profilo. Importala invece dalla pagina Profili."
L["That's a setup wizard string, not a filter."] = "Questa è una stringa di procedura guidata di configurazione, non un filtro."
L["The Aura Designer bar."] = "La barra di Progettazione aure."
L["The binding will be saved, but it will not trigger in-game."] = "L’assegnazione verrà salvata, ma non si attiverà in gioco."
L["The Buff Bar picks its own filters, on its own page."] = "La Barra benefici sceglie i propri filtri, nella propria pagina."
L["The buff bar shows auras. The Aura Designer makes the frame react to them — recolour the health bar, ring the frame, flash a corner icon, play a sound. Per spell, or per filter."] = "La barra benefici mostra le aure. Progettazione aure fa reagire il riquadro a esse — ricolora la barra salute, cerchia il riquadro, fa lampeggiare un’icona d’angolo, riproduce un suono. Per incantesimo, o per filtro."
L["The Defensive Icon picks its own filters, on its own page."] = "L’Icona difensiva sceglie i propri filtri, nella propria pagina."
L["The expiry border and tint always step between colors."] = "Il bordo di scadenza e la tinta passano sempre a gradini tra i colori."
L["The first image shows the overlay border active on a frame. The second shows the standard boss debuff icon only."] = "La prima immagine mostra il bordo di sovrapposizione attivo su un riquadro. La seconda mostra solo l'icona standard della penalità del boss."
L[ [=[The frame border overlay is rendered entirely by Blizzard and has some visual quirks that cannot be fixed:

%sOrange borders%s will appear for boss debuffs that are %snot dispellable%s. Only dispellable debuffs show the standard coloured border.

Floating %sstack count text%s may appear on the frame, separate from the icon.

The overlay is not a perfect solution and may look rough in some encounters. Enable at your own risk.]=] ] = [=[Il sistema di bordo del riquadro è interamente gestito da Blizzard e presenta alcune particolarità visive che non possono essere corrette: 

I bordi %sarancioni%s appariranno per le penalità del boss %snon dissolvibili%s. Solo le penalità dissolvibili mostrano il bordo colorato standard. 

Il testo galleggiante dei %sconteggi degli stack%s può apparire sul riquadro separatamente dall’icona. 

Questo sistema non è una soluzione perfetta e può risultare approssimativo in alcuni incontri. Attivalo a tuo rischio]=]
L[ [=[The frame border overlay is rendered entirely by Blizzard and has some visual quirks that cannot be fixed:

%sOrange borders%s will appear for boss debuffs that are %snot dispellable%s. Only dispellable debuffs show the standard coloured border.

Floating %sstack count text%s may appear on the frame, separate from the icon.

The overlay is not a perfect solution and may look rough in some encounters. Enable at your own risk.]=] ] = [=[Il sistema di bordo del riquadro è interamente gestito da Blizzard e presenta alcune particolarità visive che non possono essere corrette: 

I bordi %sarancioni%s appariranno per le penalità del boss %snon dissolvibili%s. Solo le penalità dissolvibili mostrano il bordo colorato standard. 

Il testo galleggiante dei %sconteggi degli stack%s può apparire sul riquadro separatamente dall’icona. 

Questo sistema non è una soluzione perfetta e può risultare approssimativo in alcuni incontri. Attivalo a tuo rischio]=]
L["The frame position is overridden in this layout."] = "La posizione del riquadro è sostituita in questa disposizione."
L[ [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=] ] = [=[Il nuovo profilo modifica quali modalità riquadro sono attive. È richiesto un ricaricamento dell’interfaccia per applicare questa modifica.
 
Ricaricare ora?]=]
L[ [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=] ] = [=[Il nuovo profilo modifica quali modalità riquadro sono attive. È richiesto un ricaricamento dell’interfaccia per applicare questa modifica.
 
Ricaricare ora?]=]
L["The one-line greeting printed to chat when you log in. Takes effect at your next login."] = "Il saluto di una riga stampato in chat quando accedi. Ha effetto dal tuo prossimo accesso."
L["The same frame changes, driven by a whole filter"] = "Le stesse modifiche al riquadro, guidate da un intero filtro"
L["The shape each line of frames takes. Rows run left to right, Columns run top to bottom."] = "La forma che assume ogni fila di riquadri. Le righe corrono da sinistra a destra, le colonne dall'alto verso il basso."
L[ [=[The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.

The 'Groups Before Wrap' setting below counts the GROUPS, not the players.]=] ] = "La forma che assume ogni gruppo dell'incursione. Colonne impila i cinque giocatori verso il basso e dispone i gruppi in orizzontale; Righe li dispone in orizzontale e impila i gruppi verso il basso. L'impostazione ‘Gruppi prima di andare a capo’ qui sotto conta i GRUPPI, non i giocatori."
L["The spell's own artwork"] = "L’artwork proprio dell’incantesimo"
L["The Targeted List is a party-only feature, so it does nothing in raid mode."] = "L’Elenco mirato è una funzionalità esclusiva del Gruppo, quindi non fa nulla in modalità Incursione."
L["Theme Color:"] = "Colore tema:"
L["These categories are Blizzard's and cannot be edited."] = "Queste categorie sono di Blizzard e non possono essere modificate."
L["These defaults apply to all text elements that haven't been individually customized."] = "Questi valori predefiniti si applicano a tutti gli elementi di testo che non sono stati personalizzati singolarmente."
L["These effects open with a one-off burst before settling into their loop. Turn this on to skip the burst and go straight to the loop."] = "Questi effetti si aprono con un’esplosione iniziale prima di stabilizzarsi nel loro ciclo. Attiva questa opzione per saltare l’esplosione e passare direttamente al ciclo."
L["These indicators trigger no matter who casts the buff."] = "Questi indicatori si attivano indipendentemente da chi lancia il beneficio."
L["These settings apply when using 'Shadow' outline style. Use larger offsets for more dramatic shadows."] = "Queste impostazioni si applicano quando si utilizza lo stile di contorno ‘Ombra’. Usa scostamenti più grandi per ombre più marcate."
L["Thick"] = "Spesso"
L["Thick Outline"] = "Contorno spesso"
L["Thickness"] = "Spessore"
L["Thin"] = "Sottile"
L["This allows normal clicking on unit frames to select targets while traveling."] = "Questo permette il clic normale sui riquadri unità per selezionare i bersagli mentre viaggi."
L["This aura's border always shows. Priority still applies to its other effects."] = "Il bordo di questa aura viene sempre mostrato. La Priorità si applica comunque ai suoi altri effetti."
L["This Battle.net friend could not be matched after an update. Remove this rule and add them again."] = "Questo amico di Battle.net non può più essere associato dopo un aggiornamento. Rimuovi questa regola e aggiungilo di nuovo."
L["This built-in filter has been changed from its defaults."] = "Questo filtro integrato è stato modificato rispetto ai valori predefiniti."
L["This category can fill the log very quickly, burying the entries you are looking for."] = "Questa categoria può riempire il registro molto rapidamente, seppellendo le voci che stai cercando."
L[ [=[This feature adds a border around the entire unit frame when private aura boss debuffs are active.

Important: The border will appear for ALL boss debuffs, not just dispellable ones. Non-dispellable debuffs show a solid border.

The appearance of the border is controlled by Blizzard and cannot be customised — only the size can be adjusted.

Would you like to set up this feature now?]=] ] = [=[Questa funzione aggiunge un bordo attorno all’intero riquadro dell’unità quando sono attive penalità del boss con aure private.

Importante: il bordo apparirà per TUTTE le penalità del boss, non solo quelle dissolvibili. Le penalità non dissolvibili mostrano un bordo solido.

L’aspetto del bordo è controllato da Blizzard e non può essere personalizzato — è possibile modificare solo la dimensione.

Vuoi configurare questa funzione ora?]=]
L[ [=[This feature adds a border around the entire unit frame when private aura boss debuffs are active.

Important: The border will appear for ALL boss debuffs, not just dispellable ones. Non-dispellable debuffs show a solid border.

The appearance of the border is controlled by Blizzard and cannot be customised — only the size can be adjusted.

Would you like to set up this feature now?]=] ] = [=[Questa funzione aggiunge un bordo attorno all’intero riquadro dell’unità quando sono attive penalità del boss con aure private.

Importante: il bordo apparirà per TUTTE le penalità del boss, non solo quelle dissolvibili. Le penalità non dissolvibili mostrano un bordo solido.

L’aspetto del bordo è controllato da Blizzard e non può essere personalizzato — è possibile modificare solo la dimensione.

Vuoi configurare questa funzione ora?]=]
L["This filter is empty."] = "Questo filtro è vuoto."
L["This filter was exported by a newer version of DandersFrames."] = "Questo filtro è stato esportato da una versione più recente di DandersFrames."
L["This game build does not support refresh-window highlights."] = "Questa build di gioco non supporta le evidenziazioni della finestra di rinnovo."
L["This includes druid flight form, but not ground mounts."] = "Questo include la forma di volo del druido, ma non le cavalcature terrestri."
L["This is a curated list selected by Blizzard. Additional spells cannot be added as these are the only spells Blizzard has allowed. If more are permitted in the future, they will be added to this list."] = "Questo è un elenco curato selezionato da Blizzard. Non è possibile aggiungere altri incantesimi poiché questi sono gli unici consentiti da Blizzard. Se in futuro ne verranno permessi altri, saranno aggiunti a questo elenco."
L["This is a World of Warcraft client limitation, not an addon bug."] = "Questa è una limitazione del client di World of Warcraft, non un bug dell’addon."
L["This only changes who controls names on DandersFrames frames - you can change it later in Nicknames settings."] = "Questo cambia solo chi controlla i nomi sui riquadri di DandersFrames: puoi modificarlo in seguito nelle impostazioni Soprannomi."
L["this option"] = "questa opzione"
L["This overlay is rendered by Blizzard and has limited customisation. It is separate from the DandersFrames overlay above."] = "Questa sovrapposizione è renderizzata da Blizzard e ha personalizzazione limitata. È separata dalla sovrapposizione di DandersFrames sopra."
L["This page designs %s — lists of the buffs you want to see. Change what is in our built-in ones, or build your own. Then pick the ones you want on the %s, the %s, or in %s. %s are Blizzard's — they can't be edited, and you pick those on the %s page."] = "Questa pagina progetta %s — elenchi dei benefici che vuoi vedere. Cambia cosa contengono i nostri filtri integrati, o creane uno tuo. Poi scegli quelli che vuoi sul %s, sul %s, o in %s. %s sono di Blizzard — non possono essere modificati, e li scegli nella pagina %s."
L["This page has an overridden setting."] = "Questa pagina ha un’impostazione sostituita."
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[Questo profilo è stato creato per %s%s%s. 
Alcune assegnazioni potrebbero non essere compatibili con %s%s%s.]=]
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[Questo profilo è stato creato per %s%s%s. 
Alcune assegnazioni potrebbero non essere compatibili con %s%s%s.]=]
L["This setting differs from the global profile value. Click the reset button to revert."] = "Questa impostazione differisce dal valore del profilo globale. Fai clic sul pulsante di reimpostazione per ripristinare."
L["This setting is being overridden by the active auto layout profile. To change it, edit the profile in the Auto Layouts tab."] = "Questa impostazione è sovrascritta dal profilo di disposizioni automatiche attivo. Per modificarla, modifica il profilo nella scheda Disposizioni automatiche"
L["This spell has %d spell IDs. Click to choose which ones to track."] = "Questo incantesimo ha %d ID incantesimo. Clicca per scegliere quali tracciare."
L["This step automatically shows a review of all the user's answers. It's always the last step."] = "Questo passaggio mostra automaticamente una revisione di tutte le risposte dell’utente. È sempre l’ultimo passaggio."
L["This warning will not appear again after confirming."] = "Questo avviso non apparirà più dopo la conferma."
L["This will capture %s everywhere — even away from the frames — and replace its current action:"] = "Questo catturerà %s ovunque — anche lontano dai riquadri — e sostituirà la sua azione attuale:"
L["This will clear all of your custom blacklist toggles."] = "Questo cancellerà tutti i tuoi interruttori personalizzati della lista nera."
L["Threat %"] = "Minaccia %"
L["Threat & Range"] = "Minaccia e portata"
L["Threat Colors"] = "Colori minaccia"
L["Threat on Current Target"] = "Minaccia sul bersaglio attuale"
L["Threshold Mode"] = "Modalità soglia"
L["Tier Set Auras"] = "Aure del set di livello"
L["Time Remaining"] = "Tempo rimanente"
L["Timer"] = "Timer"
L["Timer Text"] = "Testo timer"
L["Timing"] = "Temporizzazione"
L["Tint"] = "Tintura"
L["Tint Color"] = "Colore tinta"
L["Tint Entire Bar"] = "Colora l’intera barra"
L["Tint Opacity"] = "Opacità tinta"
L["Tip"] = "Suggerimento"
L["Tip: Check 'Create New Profile' to import without affecting your current settings."] = "Suggerimento: seleziona ‘Crea nuovo profilo’ per importare senza influire sulle tue impostazioni attuali."
L["Tip: for the crispest result at this resolution, set your UI Scale to %.4f — type /console UIScale %.4f to apply it (it may be below the in-game slider's minimum)."] = "Suggerimento: per il risultato più nitido a questa risoluzione, imposta la tua Scala interfaccia a %.4f — digita /console UIScale %.4f per applicarla (potrebbe essere sotto il minimo del cursore in gioco)."
L["To blacklist specific auras, see the Aura Blacklist tab."] = "Per inserire aure specifiche nella lista nera, vedi la scheda Lista nera aure."
L[ [=[to customise
this profile's settings]=] ] = [=[per personalizzare
le impostazioni di
questo profilo]=]
L[ [=[to customise
this profile's settings]=] ] = [=[per personalizzare
le impostazioni di
questo profilo]=]
L["To fix the ElvUI compatibility issue:"] = "Per risolvere il problema di compatibilità con ElvUI:"
L["To reposition: Unlock frames (/df unlock) and drag the mover."] = "Per riposizionare: sblocca i riquadri (/df unlock) e trascina il selettore di spostamento."
L["Toggle Solo Mode"] = "Attiva/disattiva la modalità in solitaria"
L["Toggle Test Mode"] = "Attiva/disattiva modalità prova"
L["toggle the test mode panel"] = "attiva/disattiva il pannello della modalità di prova"
L["Too many combinations (%d). Simplify the conditions."] = "Troppe combinazioni (%d). Semplifica le condizioni."
L["Too many to show here."] = "Troppi per essere mostrati qui."
L["Tooltips"] = "Descrizioni"
L["Top"] = "Alto"
L["Top Center"] = "In alto al centro"
L["Top Edge"] = "Bordo superiore"
L["Top Left"] = "In alto a sinistra"
L["Top Right"] = "In alto a destra"
L["Top to Bottom"] = "Dall’alto verso il basso"
L["Total:"] = "Totale:"
L["Tracing is in the debug console - enable the COLORPICKER category."] = "Il tracciamento è nella console di debug - attiva la categoria COLORPICKER."
L["Track Highest Duration"] = "Traccia durata più alta"
L["Track Lowest Duration"] = "Traccia durata più bassa"
L["Tracked IDs"] = "ID tracciati"
L["Tracking %d auras."] = "Tracciamento di %d aure."
L["Tracking every buff."] = "Tracciamento di ogni beneficio."
L["Trigger"] = "Attivatore"
L["Trigger Mode"] = "Modalità attivatore"
L["TRIGGERED BY"] = "ATTIVATO DA"
L["Trims the matched size on every side. Use it to clear an Aura Designer border indicator, which the frame's own border inset does not know about. Negative values push the bar back out past the health bar's edge."] = "Riduce le dimensioni corrispondenti su ogni lato. Usalo per pulire un indicatore bordo di Progettazione aure, di cui il rientro del bordo del riquadro non è a conoscenza. Valori negativi spingono la barra indietro oltre il bordo della barra salute."
L["Trinkets & Items"] = "Monili e oggetti"
L["Truncate Mode"] = "Modalità troncamento"
L["Truncation"] = "Troncamento"
L["Turn it on only while reproducing the bug it relates to."] = "Attivalo solo mentre riproduci il bug a cui si riferisce."
L["Turn on Others Only for an effect to ignore your own casts."] = "Attiva Solo altri affinché un effetto ignori i tuoi stessi lanci."
L["Turns every category on except the noisy ones, which log many lines per frame during layout and sorting."] = "Attiva ogni categoria tranne quelle rumorose, che registrano molte righe per riquadro durante la disposizione e l’ordinamento."
L["Type"] = "Tipo"
L["Type /dfarena again to disable"] = "Digita di nuovo /dfarena per disattivarlo."
L["Type:"] = "Tipo:"
L["UI Scale:"] = "Scala IU:"
L["Unbind"] = "Rimuovi assegnazione"
L["Uncategorised Buffs"] = "Benefici non categorizzati"
L["Unchecked categories are not logged at all. Disable noisy categories before reproducing a bug to keep the buffer focused."] = "Le categorie non selezionate non vengono registrate affatto. Disattiva le categorie rumorose prima di riprodurre un bug per mantenere il buffer concentrato."
L["under %d%%"] = "sotto %d%%"
L["under %ds"] = "sotto %ds"
L["Uninterruptible Color"] = "Colore non interrompibile"
L["Unit Frame"] = "Riquadro unità"
L["Unit Frame Sorting"] = "Ordinamento riquadri unità"
L["Unit Selection"] = "Selezione unità"
L["Units"] = "Unità"
L["Units + %"] = "Unità + %"
L["Units at or above this health percent are faded."] = "Le unità con salute pari o superiore a questa percentuale vengono attenuate."
L["Units Per Column"] = "Unità per colonna"
L["Units Per Row"] = "Unità per riga"
L["Unknown"] = "Sconosciuto"
L["Unknown error"] = "Errore sconosciuto"
L["unknown error"] = "errore sconosciuto"
L["unknown ID"] = "ID sconosciuto"
L["Unknown Item"] = "Oggetto sconosciuto"
L["Unknown Spell"] = "Incantesimo sconosciuto"
L["Unlock"] = "Sblocca"
L["Unlock Frames"] = "Sblocca riquadri"
L["Unlock this layout's frames to drag them. Changes save to this layout."] = "Sblocca i riquadri di questa disposizione per trascinarli. Le modifiche si salvano in questa disposizione."
L["Unlock to Move"] = "Sblocca per spostare"
L["Unnamed"] = "Senza nome"
L["Unsupported Game Version"] = "Versione di gioco non supportata"
L["Up"] = "Su"
L["Updated %d macro(s)."] = "Aggiornate %d macro."
L["Updates instantly, including in combat and Mythic+. Each tracked buff that is missing shows its own icon."] = "Si aggiorna istantaneamente, anche in combattimento e in Mitica+. Ogni beneficio tracciato che manca mostra la propria icona."
L["Usage: /df clearoverride <key|prefix|all>  (see /df debug overrides for keys)"] = "Utilizzo: /df clearoverride <key|prefix|all>  (vedi /df debug overrides per le chiavi)"
L["Usage: /df clearoverride <key|prefix|all>  (see /df overrides for keys)"] = "Utilizzo: /df clearoverride <key|prefix|all>  (vedi /df overrides per le chiavi)"
L["Use "] = "Usa "
L["Use"] = "Usa"
L["USE"] = "USA"
L["Use %s"] = "Usa %s"
L["Use %s nicknames"] = "Usa i soprannomi di %s"
L["Use /df debug overrides for the full list — active layout, or Edit one to inspect it."] = "Usa /df debug overrides per l’elenco completo — disposizione attiva, oppure modifica una disposizione per ispezionarla."
L["Use /df overrides for full details in chat"] = "Usa /df overrides per i dettagli completi in chat."
L["Use /df overrides for the full list — active layout, or Edit one to inspect it."] = "Usa /df overrides per l’elenco completo — disposizione attiva, oppure modifica una disposizione per ispezionarla."
L["Use Class Color"] = "Usa il colore della classe"
L["Use Current (%s)"] = "Usa corrente (%s)"
L["Use Current Value"] = "Usa valore corrente"
L["Use Custom Colors"] = "Usa colori personalizzati"
L["Use Custom Pip Color"] = "Usa colore personalizzato degli indicatori"
L["Use DandersFrames"] = "Usa DandersFrames"
L["Use DF Color Picker"] = "Usa il selettore colori DF"
L["Use DF Color Picker for All Addons"] = "Usa il selettore colori DF per tutti gli addon"
L["Use Existing"] = "Usa esistente"
L["Use FrameSort Addon"] = "Usa l’addon FrameSort"
L["Use Group-Based Layout"] = "Usa disposizione basata sui gruppi"
L["Use In-Combat Fade In Instances"] = "Usa la dissolvenza da combattimento nelle istanze"
L["Use recommended defaults"] = "Usa le impostazioni consigliate predefinite"
L["Use Role Color"] = "Usa il colore del ruolo"
L["Use Seconds Instead of Percent"] = "Usa secondi invece di percentuale"
L["Use the + button above to add your first element."] = "Usa il pulsante + qui sopra per aggiungere il tuo primo elemento."
L["Used by: %s"] = "Usato da: %s"
L["Uses a single border per frame. Highest priority wins."] = "Utilizza un solo bordo per riquadro. La priorità più alta ha la precedenza."
L["Uses cast tracking to identify spells WoW marks as secret. Only tracks your own casts."] = "Utilizza il tracciamento dei lanci per identificare le magie che WoW contrassegna come segrete. Tiene traccia solo dei tuoi lanci."
L["Uses party frame settings/position"] = "Utilizza le impostazioni/posizione dei riquadri del gruppo."
L["Using highest duration trigger"] = "Utilizzo dell’attivatore di durata più alta"
L["Using lowest duration trigger"] = "Utilizzo dell’attivatore di durata più bassa"
L["Using spec default"] = "Utilizzo del valore predefinito della specializzazione"
L["Utility"] = "Utilità"
L["v%s loaded. %s/df%s for settings, %s/df help%s for commands."] = "v%s caricato. %s/df%s per le impostazioni, %s/df help%s per i comandi."
L["v%s loaded. Type %s/df%s for settings, %s/df resetgui%s if window is offscreen."] = "v%s caricata. Digita %s/df%s per le impostazioni, %s/df resetgui%s se la finestra è fuori dallo schermo."
L["Valid range"] = "Intervallo valido"
L["Value:"] = "Valore:"
L["Vehicle"] = "Veicolo"
L["Vehicle Icon"] = "Icona Veicolo"
L["Vertical"] = "Verticale"
L["Vertical Spacing"] = "Spaziatura verticale"
L["View Imported Macro"] = "Visualizza macro importata"
L["Visibility"] = "Visibilità"
L["Volume"] = "Volume"
L["Waiting for this player to accept the resurrection."] = "In attesa che questo giocatore accetti la resurrezione."
L["Warlock"] = "Stregone"
L["Warn About Untrackable Duplicates"] = "Avvisa in caso di duplicati non tracciabili"
L["Warning"] = "Avviso"
L["Warning Ping"] = "Ping avviso"
L["Warning Sign"] = "Segnale di avviso"
L["WARNING: This will permanently overwrite settings in your '"] = "ATTENZIONE: questo sovrascriverà permanentemente le impostazioni nel tuo ‘"
L["Warnings + Errors"] = "Avvisi + Errori"
L["Warrior"] = "Guerriero"
L["Watches whichever raid buff your own class provides, and follows you when you change character. Turn it off to pick the buffs to watch by hand below."] = "Osserva qualsiasi beneficio incursione fornito dalla tua classe, e ti segue quando cambi personaggio. Disattivalo per scegliere a mano qui sotto i benefici da osservare."
L["Weight"] = "Peso"
L[ [=[What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.

Default: all groups stay centred together, so they shift sideways as the raid fills up.

Fixed: the first groups stay put, and extra groups appear to one side of them.]=] ] = "Cosa succede quando i tuoi gruppi vanno a capo su più di una riga. Richiede che l'Ancoraggio gruppi sia su una posizione centrale. Predefinito: tutti i gruppi restano centrati insieme, quindi si spostano lateralmente man mano che l'incursione si riempie. Fisso: i primi gruppi restano fermi, e i gruppi aggiuntivi compaiono da un lato."
L["What should '%s' do with this setting?"] = "Cosa dovrebbe fare '%s' con questa impostazione?"
L["What the tooltip attaches to. Game Default hands it back to Blizzard's own placement; Cursor follows the mouse; Unit Frame pins it to the frame you are hovering."] = "A cosa si aggancia la descrizione. Predefinito di gioco la restituisce al posizionamento di Blizzard; Cursore segue il mouse; Riquadro unità la fissa al riquadro su cui passi sopra."
L["What to Export"] = "Cosa esportare"
L["What to Import"] = "Cosa importare"
L["When \"%s\" selected:"] = "Quando \"%s\" è selezionato:"
L["When auto-detect is OFF, select which raid buffs to monitor manually."] = "Quando il rilevamento automatico è disattivato, seleziona manualmente quali benefici da incursione monitorare."
L["When disabled: Click spell to open Binding Editor."] = "Quando disattivato: fai clic sull’incantesimo per aprire l’editor delle assegnazioni."
L["When enabled, a new profile will be automatically"] = "Quando attivato, un nuovo profilo verrà automaticamente"
L["When enabled, all pips use a single custom color instead of the class-specific default."] = "Quando attivato, tutti gli indicatori usano un singolo colore personalizzato invece del colore predefinito specifico della classe."
L["When enabled, all role icons are shown outside of combat. The filters below only apply during combat."] = "Quando attivato, tutte le icone dei ruoli sono mostrate fuori dal combattimento. I filtri qui sotto si applicano solo durante il combattimento."
L["When enabled, click-casting a spell on a frame also makes that unit your target. Individual bindings can override this in the binding editor."] = "Quando attivato, il lancio al clic di un incantesimo su un riquadro rende anche quell’unità il tuo bersaglio. Le singole assegnazioni possono sostituire questo comportamento nell’editor delle assegnazioni."
L["When enabled, click-casting bindings will be"] = "Quando è attivo, le assegnazioni di lancio al clic saranno"
L["When enabled, click-casting bindings will be temporarily disabled while you are in a flying state."] = "Quando attivato, le assegnazioni di lancio al clic verranno temporaneamente disattivate mentre sei in volo."
L["When enabled, click-casting bindings will be temporarily disabled while you are mounted or in druid flight form."] = "Quando attivato, le assegnazioni di lancio al clic verranno temporaneamente disattivate mentre sei in sella o in forma di volo druido."
L["When enabled, Masque skins aura icons and borders. DF border settings will be disabled."] = "Quando è attivo, Masque applica skin alle icone e ai bordi delle aure. Le impostazioni dei bordi di DF verranno disattivate."
L["When enabled, shows incoming heals even if they would overheal."] = "Quando attivato, mostra le cure in arrivo anche se causerebbero sovracura."
L["When enabled, the group you are in will always be displayed first."] = "Quando attivato, il gruppo in cui ti trovi verrà sempre mostrato per primo."
L["When enabled: Click spell, press key to bind instantly."] = "Quando attivato: fai clic sull’incantesimo, poi premi un tasto per assegnarlo immediatamente."
L["when switching to this spec"] = "quando passi a questa specializzazione"
L["When this tooltip appears while you are in combat, independently of the out-of-combat setting. Set this to Never and no key will reveal it mid-fight. Press or release a Hold key while already hovering and the tooltip follows immediately."] = "Quando questa descrizione compare mentre sei in combattimento, indipendentemente dall'impostazione per fuori dal combattimento. Impostalo su Mai e nessun tasto la rivelerà a metà scontro. Premi o rilascia un tasto Tieni premuto mentre stai già passando sopra con il mouse e la descrizione si aggiorna immediatamente."
L["When this tooltip appears while you are out of combat. Always shows it on hover; a Hold option requires that key; Never suppresses it."] = "Quando questa descrizione compare mentre sei fuori dal combattimento. Sempre la mostra al passaggio del mouse; un'opzione Tieni premuto richiede quel tasto; Mai la sopprime."
L["When using any spell binding on a dead target,"] = "Quando usi qualsiasi assegnazione di incantesimo su un bersaglio morto,"
L["When you enter matching content, the layout's overrides are applied on top of your global settings. If no layout matches, global settings are used as-is."] = "Quando inserisci contenuti corrispondenti, le sostituzioni della disposizione vengono applicate sopra le impostazioni globali. Se non corrisponde alcuna disposizione, vengono utilizzate le impostazioni globali così come sono."
L["Where the border colour comes from. Static uses the colour below; Class and Role read it from the unit, so the border tells you who you are looking at without reading the name."] = "Da dove proviene il colore del bordo. Statico usa il colore qui sotto; Classe e Ruolo lo leggono dall’unità, così il bordo ti dice chi stai guardando senza leggere il nome."
L["Where the coloured wash sits on the frame. Full covers the whole bar; the edge options leave the middle clear so you can still read health and text underneath."] = "Dove si trova la tinta colorata sul riquadro. Completo copre l’intera barra; le opzioni bordo lasciano libero il centro così puoi comunque leggere la salute e il testo sottostanti."
L["Where the dispel display sits against the other frame elements. Raise it to draw over absorbs and heal prediction, lower it to sit beneath them. Show On Current Health Only ignores this and always stays below them."] = "Dove si trova la visualizzazione della dissoluzione rispetto agli altri elementi del riquadro. Alzala per disegnarla sopra gli assorbimenti e la previsione di cura, abbassala per farla stare sotto di essi. Mostra solo su salute attuale ignora questo e resta sempre sotto di essi."
L["Where this applies"] = "Dove si applica questo"
L["Which audio channel alert sounds play on. Master keeps alerts audible even with Sound Effects or Music muted."] = "Il canale audio su cui vengono riprodotti i suoni degli avvisi. Principale mantiene gli avvisi udibili anche con Effetti audio o Musica disattivati."
L["Which aura data source would you like to use?"] = "Quale sorgente di dati delle aure desideri utilizzare?"
L["Which corner of the frame area the groups start from, and which way they fill. The area is always sized for all eight groups, so the unused space falls on the opposite side."] = "Da quale angolo dell'area dei riquadri partono i gruppi, e in quale direzione si riempiono. L'area è sempre dimensionata per tutti e otto i gruppi, quindi lo spazio inutilizzato resta sul lato opposto."
L["Which end of a group its players fill from. A group with fewer than five players leaves its empty space at the opposite end."] = "Da quale estremità di un gruppo partono i suoi giocatori per riempirlo. Un gruppo con meno di cinque giocatori lascia il proprio spazio vuoto all'estremità opposta."
L["Which filters a display uses is per mode, so Party and Raid keep separate choices. A custom filter's spells are shared by every profile on the account."] = "Quali filtri usa una visualizzazione dipende dalla modalità, quindi Gruppo e Incursione mantengono scelte separate. Gli incantesimi di un filtro personalizzato sono condivisi da ogni profilo dell’account."
L["Which filters a display uses is per mode, so Party and Raid keep separate choices. What a filter CONTAINS is not per mode: editing its spells changes both."] = "Quali filtri usa una visualizzazione dipende dalla modalità, quindi Gruppo e Incursione mantengono scelte separate. Cosa CONTIENE un filtro non dipende dalla modalità: modificarne gli incantesimi cambia entrambe"
L["Which incoming heals the bar shows: all sources, only yours, or only from others."] = "Quali cure in arrivo mostra la barra: tutte le fonti, solo le tue o solo quelle degli altri."
L["Which part of the element the text is pinned to. Offset X and Y then nudge it from there."] = "A quale parte dell’elemento è fissato il testo. Scostamento X e Y lo spostano poi da lì."
L["Which point of the thing above the tooltip hangs from. Greyed out under Game Default, because Blizzard is placing it."] = "A quale punto dell’elemento sopra è appesa la descrizione. In grigio con Predefinito di gioco, perché è Blizzard a posizionarla."
L["Which side of your party or raid frames the whole pet block sits on. Use the offsets below to nudge it from there."] = "Su quale lato dei tuoi riquadri di gruppo o incursione si trova l’intero blocco famigli. Usa gli scostamenti qui sotto per spostarlo da lì."
L["While editing, each setting shows its override status:"] = "Durante la modifica, ogni impostazione mostra il proprio stato di sostituzione:"
L["While in a raid group you can only edit the active layout. Leave the raid group to edit other layouts."] = "Mentre sei in un gruppo incursione puoi modificare solo la disposizione attiva. Lascia il gruppo incursione per modificare altre disposizioni."
L["White"] = "Bianco"
L["Whitelist buffs take priority for the expiring indicator."] = "I benefici nella lista bianca hanno priorità per l’indicatore di scadenza."
L["WHITELISTED"] = "IN LISTA BIANCA"
L["Whole Alpha Pulse"] = "Pulsazione di opacità completa"
L["Width"] = "Larghezza"
L["Width / Length"] = "Larghezza / Lunghezza"
L["Will auto-create on switch"] = "Verrà creato automaticamente al cambio"
L["Will replace existing Mythic layout"] = "Sostituirà la disposizione Mitico esistente"
L["Wipe"] = "Cancella"
L["Wizard"] = "Procedura guidata"
L["Wizard '%s' saved!"] = "Procedura guidata ‘%s’ salvata!"
L["Wizard Builder"] = "Creatore di procedure guidate"
L["Wizard Details"] = "Dettagli della procedura guidata"
L["Wizard Name:"] = "Nome della procedura guidata:"
L["Works when hovering frames. Action bars work when not hovering."] = "Funziona quando si passa il mouse sui riquadri. Le barre azioni funzionano quando non si passa il mouse."
L["World bosses, outdoor raids (1-40)"] = "Boss mondo, incursioni all’aperto (1-40)"
L[ [=[Would you like to keep standard buff icons alongside
Aura Designer, or let it fully replace them?]=] ] = [=[Vuoi mantenere le icone standard dei benefici
insieme a progettazione aure oppure permettergli
di sostituirle completamente?]=]
L[ [=[Would you like to keep standard buff icons alongside
Aura Designer, or let it fully replace them?]=] ] = [=[Vuoi mantenere le icone standard dei benefici
insieme a progettazione aure oppure permettergli
di sostituirle completamente?]=]
L["Would you like to set up your aura filters?"] = "Vuoi configurare i filtri delle aure?"
L["WoW 12.0.5 removed addon access to Blizzard's party-frame aura data. The Blizzard source is no longer available; DandersFrames has switched to Direct API automatically."] = "WoW 12.0.5 ha rimosso l’accesso degli addon ai dati delle aure dei riquadri di gruppo di Blizzard. La fonte Blizzard non è più disponibile; DandersFrames è passato automaticamente all’API diretta."
L["Wrap"] = "A capo"
L["Wrap Spacing"] = "Spaziatura a capo"
L["X Color"] = "Colore X"
L["X Mark"] = "Segno X"
L["X Position"] = "Posizione X"
L["X Size"] = "Dimensione X"
L["Y Position"] = "Posizione Y"
L["Yellow"] = "Giallo"
L["Yellow=high, Orange=highest, Red=tanking."] = "Giallo = alto, arancione = più alto, rosso = in difesa."
L["Yes"] = "Sì"
L["Yes, set it up"] = "Sì, configuralo"
L["You already have a filter with that name. Name the imported filter:"] = "Hai già un filtro con questo nome. Assegna un nome al filtro importato:"
L["You already have a filter with these spells: \"%s\". Import a separate copy anyway?"] = "Hai già un filtro con questi incantesimi: \"%s\". Importare comunque una copia separata?"
L["You are not in a guild."] = "Non sei in una gilda."
L["You can enable or disable the spells shown, but not add new ones. Create a custom filter to add your own."] = "Puoi attivare o disattivare gli incantesimi mostrati, ma non aggiungerne di nuovi. Crea un filtro personalizzato per aggiungere i tuoi.\""
L["You can re-enable this warning by typing: /df debug cc resetconflict"] = "Puoi riattivare questo avviso digitando: /df debug cc resetconflict"
L["Your bindings were copied to this new profile. You can customize it in the Profiles tab."] = "Le tue assegnazioni sono state copiate in questo nuovo profilo. Puoi personalizzarle nella scheda Profili."
L["Your nickname (broadcast)"] = "Il tuo soprannome (trasmissione)"
L["YOUR PROFILES"] = "I TUOI PROFILI"
L["Your UI Scale is already pixel-perfect for this resolution."] = "La tua Scala interfaccia è già perfetta al pixel per questa risoluzione."
L["Z to A"] = "Dalla Z alla A"
L["Zoom Icon"] = "Icona zoom"

