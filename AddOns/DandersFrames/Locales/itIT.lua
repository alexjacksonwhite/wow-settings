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
L["— click to edit"] = "— clicca per modificare"
L[" indicator"] = " indicatore"
L[" indicators"] = " indicatori"
L["⚠ Note: Click-through icons will not show tooltips."] = "⚠ Nota: Le icone con passaggio clic non mostreranno le descrizioni."
L["\"%s\" will be overwritten."] = "\"%s\" verrà sovrascritto."
L["%d - %d players"] = "%d - %d giocatori"
L["%d binds"] = "%d assegnazioni"
L["%d blacklisted"] = "%d nella lista nera"
L["%d overridden"] = "%d sostituite"
L["%d override"] = "%d sostituzione"
L["%d overrides"] = "%d sostituzioni"
L["%d players"] = "%d giocatori"
L["%d received"] = "%d ricevuti"
L["%d rules"] = "%d regole"
L["%d-%d players"] = "%d-%d giocatori"
L["%s - Position"] = "%s - Posizione"
L["%s (Copy)"] = "%s (Copia)"
L["%s (currently %s)"] = "%s (attualmente %s)"
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = [=[%s rilevato.

Quale addon per il lancio al clic desideri utilizzare?]=]
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = [=[%s rilevato.

Quale addon per il lancio al clic desideri utilizzare?]=]
L["%s settings reset to defaults."] = "Impostazioni di %s ripristinate ai valori predefiniti."
L["%sGlobal: 80%s %s— Setting matches global, no override stored%s"] = "%sGlobale: 80%s %s— L'impostazione corrisponde al globale, nessuna sostituzione salvata%s"
L["%sModified%s %s— Setting differs from global. Click%s %sreset%s %sto revert.%s"] = "%sModificato%s %s— L'impostazione differisce dal globale. Clicca%s %sripristina%s %sper annullare.%s"
L["(none)"] = "(nessuno)"
L["(offline)"] = "(offline)"
L["(skipped)"] = "(saltato)"
L["[Linked]"] = "[Collegato]"
L["[Override]"] = "[Sostituzione]"
L["[Unassigned]"] = "[Non assegnato]"
L["+ Add"] = "+ Aggiungi"
L["+ Add aura"] = "+ Aggiungi aure"
L["+ Add Indicator"] = "+ Aggiungi indicatore"
L["+ Add Layout"] = "+ Aggiungi disposizione"
L["+ Add Option"] = "+ Aggiungi opzione"
L["+ Add Step"] = "+ Aggiungi passaggio"
L["+ Add Trigger"] = "+ Aggiungi attivatore"
L["+ Create Group"] = "+ Crea gruppo"
L["+ New"] = "+ Nuovo"
L["+ New Wizard"] = "+ Nuova procedura guidata"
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
L["0=Auto, Higher=On top of more elements"] = "0=Auto, Più alto=Sopra più elementi"
L["1"] = "1"
L["1 = High"] = "1 = Alto"
L["1 received"] = "1 ricevuto"
L["1 rule"] = "1 regola"
L["1. Open ElvUI config with %s/ec%s"] = "1. Apri la configurazione di ElvUI con %s/ec%s"
L["10 = Low"] = "10 = Basso"
L["2. Go to %sUnitFrames%s (left sidebar)"] = "2. Vai a %sRiquadri Unità%s (barra laterale sinistra)"
L["20 players (fixed)"] = "20 giocatori (fisso)"
L["3. Click %sGeneral%s at the top"] = "3. Clicca %sGenerale%s in alto"
L["4. Scroll down to %sDisabled Blizzard Frames%s"] = "4. Scorri verso il basso fino a %sRiquadri Blizzard Disabilitati%s"
L["5. Under %sGroup Units%s, uncheck %sParty%s and %sRaid%s"] = "5. In %sUnità Gruppo%s, deseleziona %sGruppo%s e %sIncursione%s"
L["6. Click the reload button when prompted"] = "6. Clicca sul pulsante di ricarica quando richiesto"
L[ [=[A few things to know:

- Party only — raid frames aren't supported.

- If two members share the same class, role, race and sex, they can't be told apart and won't show an icon (you'll be warned by name).

- This relies on Blizzard behaviour that isn't officially supported. Blizzard could change it at any time — if they do, the feature simply stops working and there's no fix. There's no guarantee it stays.]=] ] = [=[Alcune cose da sapere:
 
- Solo gruppo — i riquadri incursione non sono supportati.
 
- Se due membri condividono la stessa classe, ruolo, razza e sesso, non possono essere distinti e non mostreranno un’icona (riceverai un avviso con il nome).
 
- Questa funzionalità si basa su un comportamento di Blizzard che non è ufficialmente supportato. Blizzard potrebbe modificarlo in qualsiasi momento — se lo facesse, la funzionalità smetterebbe semplicemente di funzionare e non ci sarebbe alcuna soluzione. Non c’è garanzia che rimanga disponibile.]=]
L["A layout with this name already exists in %s"] = "Esiste già una disposizione con questo nome in %s"
L["A newer version is available (%s). Get it on CurseForge."] = "È disponibile una versione più recente (%s). Scaricala su CurseForge."
L["a placed indicator to remove it from the frame"] = "un indicatore posizionato per rimuoverlo dal riquadro"
L["a placed indicator to reposition it on the frame"] = "un indicatore posizionato per riposizionarlo sul riquadro"
L["A profile with this name already exists"] = "Esiste già un profilo con questo nome"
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
L["Add a nickname"] = "Aggiungi un soprannome"
L["Add from"] = "Aggiungi da"
L["Add from:"] = "Aggiungi da:"
L["Add Group"] = "Aggiungi gruppo"
L["Add Item"] = "Aggiungi elemento"
L["Add Layout"] = "Aggiungi disposizione"
L["Add New Binding"] = "Aggiungi nuova assegnazione"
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
L["Added"] = "Aggiunto"
L["Additive (ADD)"] = "Additivo (ADD)"
L["Addon Language"] = "Lingua dell’addon"
L["Addon nicknames conflict"] = "Conflitto soprannomi addon"
L["Advanced"] = "Avanzate"
L["Affected Elements"] = "Elementi coinvolti"
L["AFK"] = "Assente"
L["AFK Icon"] = "Icona assente"
L["Aggro"] = "Minaccia"
L["AGGRO"] = "MINACCIA"
L["Aggro Flag"] = "Contrassegno di minaccia"
L["Aggro Highlight"] = "Evidenziazione minaccia"
L["Aggro Settings"] = "Impostazioni minaccia"
L["Alert if anyone is missing the buff"] = "Avvisa se manca il beneficio a qualcuno"
L["Alert only if nobody has the buff"] = "Avvisa solo se nessuno ha il beneficio"
L["Alert When Expiring"] = "Avvisa in scadenza"
L["Alignment"] = "Allineamento"
L["All"] = "Tutti"
L["ALL (AND)"] = "TUTTI (AND)"
L["All Buffs"] = "Tutti i benefici"
L["All Debuffs"] = "Tutte le penalità"
L["All Dispellable"] = "Tutti i dissolvibili"
L["All Incoming"] = "Tutte in arrivo"
L["All nicknames"] = "Tutti i soprannomi"
L["All players in a unified grid. Sorting applies raid-wide."] = "Tutti i giocatori in una griglia unificata. L’ordinamento si applica all’intera incursione."
L["ALL triggers must be active"] = "TUTTI gli attivatori devono essere attivi"
L["Alpha"] = "Opacità"
L["Alphabetical"] = "Alfabetico"
L["Alphabetical (within class/role)"] = "Alfabetico (all'interno di classe/ruolo)"
L["Also make this unit your target when you click-cast on it. Overrides the global 'Target unit when click-casting' setting."] = "Rende inoltre questa unità il tuo bersaglio quando lanci un incantesimo al clic su di essa. Sostituisce l’impostazione globale \"Imposta come bersaglio l’unità durante il lancio al clic\"."
L["Always"] = "Sempre"
L["Always First"] = "Sempre primo"
L["Always Green"] = "Sempre verde"
L["Always Last"] = "Sempre ultimo"
L["Ambience"] = "Ambiente"
L["an indicator on the frame to expand its settings"] = "un indicatore sul riquadro per espandere le sue impostazioni"
L["Anchor"] = "Ancoraggio"
L["Anchor Point"] = "Punto di ancoraggio"
L["Anchor Position"] = "Posizione dell'ancoraggio"
L["Anchor To"] = "Ancora a"
L["and"] = "e"
L["Angle  <name>"] = "Parentesi angolari  <nome>"
L["Animate Health"] = "Anima salute"
L["Animate Targeted List"] = "Anima elenco mirato"
L["Animated Border"] = "Bordo animato"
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
L["Any debuff that can be dispelled, regardless of whether you can dispel it."] = "Qualsiasi penalità dissolvibile, indipendentemente dal fatto che tu possa dissolverla o meno."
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
L["Asterisk  name*"] = "Asterisco  nome*"
L["Attach the handle to the container, the first visible unit, or the last visible unit."] = "Collega la maniglia al contenitore, alla prima unità visibile o all'ultima unità visibile."
L["Attach To"] = "Collega a"
L["Attached + Overflow"] = "Collegato + Eccedenza"
L["Attached to Health"] = "Collegato alla salute"
L["Attached to Owner"] = "Collegato al proprietario"
L["Aura Blacklist"] = "Lista nera delle aure"
L["Aura Blacklist reset to defaults."] = "Lista nera aure ripristinata ai valori predefiniti."
L["Aura Data Source"] = "Origine dati delle aure"
L["Aura Designer"] = "Progettazione aure"
L["Aura Designer Alpha"] = "Progettazione aure opacità"
L["Aura Designer is active alongside Buffs."] = "Progettazione aure è attiva insieme ai benefici."
L["Aura Designer is disabled"] = "Progettazione aure è disattivata"
L["Aura Designer Preset"] = "Preimpostazione progettazione aure"
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = [=[Progettazione aure supporta le specializzazioni da guaritore e l’Evocatore di Fortificazione. 
Puoi selezionare manualmente una specializzazione dal menu a discesa qui sopra per configurare in anticipo gli indicatori.]=]
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = [=[Progettazione aure supporta le specializzazioni da guaritore e l’Evocatore di Fortificazione. 
Puoi selezionare manualmente una specializzazione dal menu a discesa qui sopra per configurare in anticipo gli indicatori.]=]
L["Aura Filter Setup"] = "Configurazione filtro aure"
L["Aura Filters"] = "Filtri aure"
L["Aura Filters only affect the"] = "I filtri aure influenzano solo il"
L["Auras"] = "Aure"
L["Auras Alpha"] = "Opacità delle aure"
L["Auras displayed in the"] = "Aure visualizzate nel"
L["Auto (%s)"] = "Auto (%s)"
L["Auto (detect class)"] = "Auto (rileva classe)"
L["Auto (detect spec)"] = "Auto (rileva specializzazione)"
L["Auto (detect)"] = "Auto (rileva)"
L["Auto (Spec Default)"] = "Auto (predefinito specializzazione)"
L["Auto (use client language)"] = "Auto (usa la lingua del client)"
L["Auto Layouts"] = "Disposizioni automatiche"
L["Auto layouts can only change whether pinned frames are shown (Enable). All other pinned frame settings are shared across layouts."] = "Le disposizioni automatiche possono modificare solo se i riquadri fissati sono mostrati (Attiva). Tutte le altre impostazioni dei riquadri fissati sono condivise tra le disposizioni."
L["Auto Layouts is a Raid-only feature. Switch to Raid mode to configure automatic layout switching based on content type and group size."] = "Le disposizioni automatiche sono una funzionalità solo per le incursioni. Passa alla modalità incursione per configurare il cambio automatico delle disposizioni in base al tipo di contenuto e alla dimensione del gruppo. "
L["Auto Layouts module not loaded."] = "Il modulo delle disposizioni automatiche non è caricato."
L["Auto-add DPS"] = "Aggiungi automaticamente DPS"
L["Auto-add Healers"] = "Aggiungi automaticamente guaritori"
L["Auto-add Tanks"] = "Aggiunta automatica difensori"
L["Auto-create disabled"] = "Creazione automatica disabilitata"
L["Auto-Create Profiles"] = "Crea profili automaticamente"
L["Auto-create profiles for loadouts"] = "Crea automaticamente profili per le configurazioni"
L["Auto-detect (your class's buff)"] = "Rilevamento automatico (beneficio della tua classe)"
L["Auto-Fit Border to Frame Size"] = "Adatta automaticamente il bordo alla dimensione del riquadro"
L["Automatically add players by role when they join your group."] = "Aggiungi automaticamente i giocatori in base al ruolo quando si uniscono al tuo gruppo."
L["Automatically detects player-dispellable debuffs via the RAID_PLAYER_DISPELLABLE filter. Configure the overlay on the Dispel Overlay page."] = "Rileva automaticamente i malus dissolvibili dal giocatore tramite il filtro RAID_PLAYER_DISPELLABLE. Configura la sovrapposizione nella pagina sovrapposizione dissoluzione."
L["Auto-Populate"] = "Popolamento automatico"
L["Auto-profile \"%s\" activated (%s, %d players)"] = "Profilo automatico \"%s\" attivato (%s, %d giocatori)"
L["Auto-profile deactivated (profile deleted)"] = "Profilo automatico disattivato (profilo eliminato)"
L["Auto-profile deactivated, using global settings"] = "Profilo automatico disattivato, uso delle impostazioni globali"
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
L["Blend Mode"] = "Modalità miscela"
L["Blessing of the Bronze (Evoker)"] = "Benedizione del Bronzo (Evocatore)"
L["Blizzard"] = "Blizzard"
L["Blizzard (Default)"] = "Blizzard (Predefinito)"
L["Blizzard Click-Casting"] = "Lancio al clic Blizzard"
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
L["Blizzard's native overlay covers both normal debuffs and boss debuffs (private auras), with limited customisation options."] = "La sovrapposizione nativa di Blizzard copre sia le penalità normali sia le penalità dei boss (aure private), con opzioni di personalizzazione limitate."
L["Blocked"] = "Bloccato"
L["Blocked by you"] = "Bloccato da te"
L["Blocked: contained formatting codes"] = "Bloccato: conteneva codici di formattazione"
L["Blocked: contains a filtered word"] = "Bloccato: contiene una parola filtrata"
L["Blocked: empty"] = "Bloccato: vuoto"
L["Blocked: too long"] = "Bloccato: troppo lungo"
L["Border"] = "Bordo"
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
L["Both"] = "Entrambi"
L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = [=[Sia %s che %s sono impostati per mostrare i soprannomi sui tuoi riquadri.
 
Quale dei due dovrebbe decidere i nomi mostrati qui?]=]
L["Bottom"] = "In basso"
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
L["Buff Filters"] = "Filtri benefici"
L["Buff Icon"] = "Icona beneficio"
L["Buff Icons"] = "Icone benefici"
L["Buff Icons Click-Through"] = "Icone benefici attraversabili dai clic"
L["Buff Tooltips"] = "Descrizioni benefici"
L["Buffs"] = "Benefici"
L["Buffs are disabled. Aura Designer is managing your auras."] = "I benefici sono disattivati. Progettazione aure sta gestendo le tue aure."
L["Buffs flagged by Blizzard to show up on raid frames."] = "Benefici contrassegnati da Blizzard per la visualizzazione nelle interfacce di incursione."
L["Buffs flagged to show on raid frames during combat, such as self-cast HoTs."] = "Benefici contrassegnati per la visualizzazione nelle interfacce di incursione durante il combattimento, come le cure nel tempo lanciate su se stessi."
L["Buffs that can be right-click cancelled."] = "Benefici che possono essere rimossi con clic destro."
L["Buffs that cannot be cancelled by the player."] = "Benefici che non possono essere rimossi dal giocatore."
L["Buffs to Check (Manual Mode)"] = "Benefici da controllare (modalità manuale)"
L["Buffs:"] = "Benefici:"
L["Building: "] = "Costruzione: "
L["Built-in Wizards"] = "Procedure guidate integrate"
L["By Health %"] = "Per % salute"
L["Cancel"] = "Annulla"
L["Cancel Fade on Dispellable Debuff"] = "Annulla dissolvenza su penalità dissolvibili"
L["Cancelable"] = "Annullabile"
L["Cannot change frame type during combat."] = "Impossibile cambiare il tipo di riquadro durante il combattimento."
L["Cannot delete Default profile."] = "Impossibile eliminare il profilo predefinito."
L["Cannot disable test mode while frames are unlocked. Lock frames first."] = "Impossibile disattivare la modalità prova mentre i riquadri sono sbloccati. Blocca prima i riquadri."
L["Cannot Edit"] = "Impossibile modificare"
L["Cannot enter test mode during combat."] = "Impossibile entrare nella modalità prova durante il combattimento. "
L["Cannot toggle arena mode during combat"] = "Impossibile attivare/disattivare la modalità arena durante il combattimento"
L["Cannot toggle test mode during combat."] = "Impossibile attivare/disattivare la modalità prova durante il combattimento."
L["Cannot unlock - container doesn't exist!"] = "Impossibile sbloccare - il contenitore non esiste!"
L["Cannot unlock - failed to create mover frame!"] = "Impossibile sbloccare - impossibile creare il riquadro di spostamento!"
L["Cannot unlock frames during combat."] = "Impossibile sbloccare i riquadri durante il combattimento."
L["Cannot use this action in combat."] = "Impossibile usare questa azione in combattimento."
L["Cast on DOWN"] = "Lancia al MOMENTO DELLA PRESSIONE"
L["Cast on mouse down"] = "Lancia al clic del mouse (premuto)"
L["Categories"] = "Categorie"
L["Category Filters"] = "Filtri per categoria"
L["CC effects like stuns, roots, and incapacitates."] = "Effetti di controllo come stordimenti, radicamenti e incapacità."
L["Center"] = "Centro"
L["Center (Horizontal)"] = "Centro (Orizzontale)"
L["Center (Vertical)"] = "Centro (Verticale)"
L["Center of Group"] = "Centro del gruppo"
L[ [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=] ] = [=[La modifica della lingua dell’addon richiede un ricaricamento dell’interfaccia per avere effetto.
 
Ricaricare ora?]=]
L["Channel:"] = "Canale:"
L["Character"] = "Personaggio"
L["Character / text"] = "Carattere / testo"
L["Character Import"] = "Importa personaggio"
L["Chase"] = "Insegui"
L["Choose how DandersFrames reads aura data for buffs, debuffs, defensives, and dispel detection."] = "Scegli come DandersFrames legge i dati delle aure per benefici, penalità, difensive e rilevamento delle dissoluzioni."
L["Choose Icon"] = "Scegli icona"
L["Choose whether to enable the frame border overlay."] = "Scegli se attivare la sovrapposizione del bordo del riquadro."
L["Choose which groups to display."] = "Scegli quali gruppi visualizzare."
L["Clamp Mode"] = "Modalità blocco"
L["Class"] = "Classe"
L["Class Color"] = "Colore della classe"
L["Class Color Alpha"] = "Opacità del colore della classe"
L["Class Colors"] = "Colori delle classi"
L["Class Filter"] = "Filtro di classe"
L["Class Power"] = "Risorsa della classe"
L["Class Power Pips"] = "Indicatori della risorsa della classe"
L["Class Priority"] = "Priorità della classe"
L["Clear"] = "Cancella"
L["Clear All"] = "Cancella tutto"
L["Clear All Bindings"] = "Cancella tutte le assegnazioni"
L["Clear Blizzard Bindings"] = "Cancella assegnazioni blizzard"
L["Clear Log"] = "Cancella registro"
L["Cleared %d override(s) from layout \"%s\":"] = "Sostituzioni cancellate (%d) dalla disposizione \"%s\":"
L["Clears this layout's Aura Designer preset override so it follows your global Aura Designer preset."] = "Cancella la sostituzione della preimpostazione di progettazione aure di questa disposizione, così segue la tua preimpostazione globale di progettazione aure."
L["Click"] = "Clicca"
L["Click %sEdit Settings%s on a profile to customise it. This takes you to the settings tabs with an editing banner at the top. While editing, any setting you change is stored as an override for that profile only."] = "Clicca %sModifica impostazioni%s su un profilo per personalizzarlo. Questo ti porta alle schede delle impostazioni con un banner di modifica in alto. Durante la modifica, qualsiasi impostazione che cambi viene salvata come sostituzione solo per quel profilo."
L["Click %sExit Editing%s when done. Your overrides are saved to the profile. If you change a setting back to match global, the override is automatically removed."] = "Clicca %sEsci modifica%s quando hai finito. Le tue sostituzioni vengono salvate nel profilo. Se reimposti un'impostazione per farla corrispondere al globale, la sostituzione viene rimossa automaticamente."
L["Click a color swatch to open the color picker. These settings are shared across party and raid frames."] = "Fai clic su un campione di colore per aprire il selettore dei colori. Queste impostazioni sono condivise tra le interfacce di gruppo e di incursione."
L["Click a setting to link it to your wizard"] = "Clicca su un'impostazione per collegarla alla tua procedura guidata"
L["Click item slot to bind"] = "Clicca sullo slot oggetto per assegnare"
L["Click macro to bind"] = "Clicca sulla macro per assegnare"
L["Click or drag a spell onto the frame to place it"] = "Clicca o trascina un incantesimo sul riquadro per posizionarlo"
L["Click spell to bind"] = "Clicca sull'incantesimo per assegnare"
L["Click to bind..."] = "Clicca per assegnare..."
L["Click to cycle through steps"] = "Clicca per scorrere i passaggi"
L["Click to edit"] = "Clicca per modificare"
L["Click to edit range"] = "Clicca per modificare l'intervallo"
L["Click to open settings"] = "Clicca per aprire le impostazioni"
L["Click to set branch target"] = "Clicca per impostare la destinazione della diramazione"
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = [=[Clicca per sincronizzare le impostazioni di gruppo e incursione di %s. 
Le modifiche in una modalità verranno applicate automaticamente anche all’altra.]=]
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = [=[Clicca per sincronizzare le impostazioni di gruppo e incursione di %s. 
Le modifiche in una modalità verranno applicate automaticamente anche all’altra.]=]
L["Click to toggle"] = "Clicca per attivare/disattivare"
L["Click-cast profile: %s"] = "Profilo di lancio al clic: %s"
L["Click-Casting"] = "Lancio al clic"
L["Click-Casting Addon Conflict"] = "Conflitto con l’addon di lancio al clic"
L["Click-casting on a unit frame fires when you press the mouse button (down) instead of releasing it (up). Applies to mouse clicks on frames only — keyboard binds are unaffected."] = "Il lancio al clic su un riquadro unità si attiva quando premi il pulsante del mouse (verso il basso) invece di rilasciarlo (verso l’alto). Si applica solo ai clic del mouse sui riquadri: le assegnazioni da tastiera non sono interessate."
L["Click-Through Icons"] = "Icone attraversabili dai clic"
L["Clip Border to Frame"] = "Ritaglia bordo al riquadro"
L["Clip Health Bar"] = "Ritaglia barra salute"
L["Close"] = "Chiudi"
L["Color"] = "Colore"
L["Color and opacity of the empty/inactive pips."] = "Colore e opacità degli indicatori vuoti/inattivi."
L["Color Bar by Duration"] = "Colora barra per durata"
L["Color by Aura Type"] = "Colore per tipo di aura"
L["Color by Dispel Type"] = "Colora per tipo di dissoluzione"
L["Color by Time"] = "Colora per tempo"
L["Color by Time Remaining"] = "Colora per tempo rimanente"
L["Color Duration by Time"] = "Colora durata per tempo"
L["Color Mode"] = "Modalità colore"
L["Color Name Text"] = "Colora testo nome"
L["Color Picker"] = "Selettore colori"
L["Color shown when in combat to indicate the handle is locked."] = "Colore mostrato in combattimento per indicare che la maniglia è bloccata."
L["Colors"] = "Colori"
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
L["Compact"] = "Compatto"
L["Compatible (%d)"] = "Compatibile (%d)"
L["Compatible Bindings"] = "Assegnazioni compatibili"
L["Compatible Only"] = "Solo compatibili"
L["Completely enable or disable the Party or Raid frame system. Disabled modes are never created, consuming zero performance in the background. Requires a UI reload to apply."] = "Attiva o disattiva completamente il sistema dei riquadri di gruppo o incursione. Le modalità disattivate non vengono mai create e non consumano prestazioni in background. Richiede un ricaricamento dell’interfaccia per essere applicato."
L["Confirm"] = "Conferma"
L["Console"] = "Console"
L["Container"] = "Contenitore"
L["Contains"] = "Contiene"
L["Contains: matches any character whose name contains this text."] = "Contiene: corrisponde a qualsiasi personaggio il cui nome contiene questo testo."
L["Content"] = "Contenuto"
L["Content type filters configured in Party tab."] = "Filtri per tipo di contenuto configurati nella scheda gruppo."
L["Content Types"] = "Tipi di contenuto"
L["Content:"] = "Contenuto:"
L["Controls Blizzard's debuff filtering (affects our display too)."] = "Controlla il filtro delle penalità di Blizzard (influisce anche sulla nostra visualizzazione)."
L["Controls how multiple defensive icons are arranged when using Direct aura mode."] = "Controlla come vengono disposte più icone difensive quando si utilizza la modalità aura Diretta."
L["Copied %d settings from %s to %s."] = "Copiate %d impostazioni da %s a %s."
L["Copied settings from %s to %s."] = "Impostazioni copiate da %s a %s."
L["Copies these settings from %s to %s."] = "Copia queste impostazioni da %s a %s."
L["Copy"] = "Copia"
L["Copy %s Settings"] = "Copia impostazioni %s"
L["Copy %s settings to %s?"] = "Copiare le impostazioni %s in %s?"
L["Copy all settings between Party and Raid modes."] = "Copia tutte le impostazioni tra le modalità gruppo e incursione."
L["COPY APPEARANCE FROM"] = "COPIA ASPETTO DA"
L["Copy Layout"] = "Copia disposizione"
L["Copy Settings"] = "Copia impostazioni"
L["Copy Settings to %s"] = "Copia impostazioni in %s"
L["Copy the string below to share this wizard:"] = "Copia la stringa qui sotto per condividere questa procedura guidata:"
L["Copy this string to share your profile:"] = "Copia questa stringa per condividere il tuo profilo:"
L["Copy To"] = "Copia in"
L["Copy to Clipboard"] = "Copia negli appunti"
L["Copy to Party"] = "Copia nel gruppo"
L["Copy to Raid"] = "Copia nell’incursione"
L["Corner Length"] = "Lunghezza angolo"
L["Corners Only"] = "Solo angoli"
L["Covers both normal debuffs and boss debuffs (private auras). Limited customisation."] = "Copre sia le penalità normali sia le penalità dei boss (aure private). Personalizzazione limitata."
L["Create"] = "Crea"
L["Create and manage setup wizards that guide users through configuring addon settings. Wizards can be shared with others via import/export strings."] = "Crea e gestisci procedure guidate di configurazione che accompagnano gli utenti nella configurazione delle impostazioni dell'addon. Le procedure guidate possono essere condivise con altri tramite stringhe di importazione/esportazione."
L["Create Custom Macro"] = "Crea macro personalizzata"
L["Create Empty"] = "Crea vuoto"
L["Create Layout"] = "Crea disposizione"
L["Create layouts below for different player ranges within each content type. Layouts only store settings that %sdiffer%s from your global settings — everything else is inherited automatically."] = "Crea le disposizioni qui sotto per diversi intervalli di giocatori all’interno di ciascun tipo di contenuto. Le disposizioni memorizzano solo le impostazioni che %sdifferiscono%s dalle impostazioni globali — tutto il resto viene ereditato automaticamente."
L["Create Macro"] = "Crea macro"
L["Create New Profile"] = "Crea nuovo profilo"
L["Create separate frame groups to pin specific players like tanks, healers, or key raid members. Drag players from your group roster to add them."] = "Crea gruppi di riquadri separati per fissare giocatori specifici come difensori, guaritori o membri chiave dell’incursione. Trascina i giocatori dall'elenco del tuo gruppo per aggiungerli."
L["Created new profile: %s"] = "Creato nuovo profilo: %s"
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
L["Custom Color"] = "Colore personalizzato"
L["Custom Dead Background"] = "Sfondo morto personalizzato"
L["Custom Dispel Colors"] = "Colori dissoluzione personalizzati"
L["Custom Health Color"] = "Colore salute personalizzato"
L["Custom Macro"] = "Macro personalizzata"
L["Custom Sound Path"] = "Percorso suono personalizzato"
L["Custom Spell ID"] = "ID dell’incantesimo personalizzato"
L["Custom Static Text"] = "Testo statico personalizzato"
L["Customise"] = "Personalizza"
L["Customize class colors used throughout DandersFrames. Changes apply to health bars, name text, borders, and all other class-colored elements."] = "Personalizza i colori delle classi utilizzati in DandersFrames. Le modifiche si applicano alle barre della salute, al testo del nome, ai bordi e a tutti gli altri elementi colorati per classe."
L["Customize resource bar colors per power type. Shared across party and raid frames."] = "Personalizza i colori della barra delle risorse per tipo di potere. Condiviso tra interfacce di gruppo e incursione."
L["Cut"] = "Taglia"
L["Cycle Next CC Profile"] = "Scorri al profilo di lancio al clic successivo"
L["Cycle Next Profile"] = "Scorri al profilo successivo"
L["Damage"] = "Danno"
L["Damager"] = "Assaltatore"
L["DandersFrames Auto-Profile Overrides:"] = "Sostituzioni profilo automatico DandersFrames:"
L["DandersFrames for normal dispels, Blizzard for boss debuffs (private auras). Recommended."] = "DandersFrames per le dissoluzioni normali, Blizzard per le penalità dei boss (aure private). Consigliato."
L["DandersFrames Mode"] = "Modalità DandersFrames"
L["DandersFrames Overlay"] = "Sovrapposizione DandersFrames"
L["DandersFrames overlay handles all normal dispellable debuffs with full customisation. Boss debuffs (private auras) are not covered."] = "La sovrapposizione di DandersFrames gestisce tutte le penalità normali dissolvibili con personalizzazione completa. Le penalità dei boss (aure private) non sono coperte."
L["DandersFrames overlay shows for normal dispellable debuffs. Blizzard overlay activates only when a boss debuff (private aura) is present — private auras are invisible to addons, so only Blizzard can show them."] = "La sovrapposizione di DandersFrames viene mostrata per le penalità normali dissolvibili. La sovrapposizione di Blizzard si attiva solo quando è presente una penalità di un boss (aura privata): le aure private sono invisibili agli addon, quindi solo Blizzard può mostrarle."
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
L["DEBUFF BLACKLIST"] = "LISTA NERA DELLE PENALITÀ"
L["Debuff Filters"] = "Filtri delle penalità"
L["Debuff Icon"] = "Icona penalità"
L["Debuff Icons"] = "Icone penalità"
L["Debuff Icons Click-Through"] = "Icone penalità attraversabili dai clic"
L["Debuff Tooltips"] = "Descrizioni penalità"
L["Debuffs"] = "Penalità"
L["Debuffs relevant during combat in a raid context."] = "Penalità rilevanti durante il combattimento in un contesto di incursione."
L["Debuffs relevant in a raid context."] = "Penalità rilevanti in un contesto di incursione."
L["Debuffs your current character can dispel."] = "Penalità che il tuo personaggio attuale può dissolvere."
L["Debuffs:"] = "Penalità:"
L["Debug"] = "Debug"
L["Debug Console"] = "Console di debug"
L["Debug Log Export (Filtered)"] = "Esporta registro debug (filtrato)"
L["Debug logging %s"] = "Registrazione debug %s"
L["Debug mode %s"] = "Modalità debug %s"
L["Debug Mode (print to chat)"] = "Modalità debug (stampa in chat)"
L["Decimal Places"] = "Cifre decimali"
L["Deduplication"] = "Deduplicazione"
L["Default"] = "Predefinito"
L["Default (Slot Order)"] = "Predefinito (ordine degli slot)"
L["Default Frame Level"] = "Livello di profondità del riquadro predefinito"
L["Default Frame Strata"] = "Strato riquadro predefinito"
L["Default Icon Size"] = "Dimensione icona predefinita"
L["Default Scale"] = "Scala predefinita"
L["Defensive buffs from other players, like Pain Suppression or Blessing of Sacrifice."] = "Benefici difensivi da altri giocatori, come Soppressione del Dolore o Benedizione del Sacrificio."
L["Defensive Icon"] = "Icona difensiva"
L["Defensive Icon Alpha"] = "Opacità icona difensiva"
L["Defensive Icon Click-Through"] = "Icona difensiva attraversabile dai clic"
L["Defensive Icon Tooltips"] = "Descrizioni icona difensiva"
L["Defensives"] = "Difensivi"
L["Del"] = "Canc"
L["Delete"] = "Elimina"
L["Delete Current Profile"] = "Elimina profilo attuale"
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
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = [=[Eliminare la macro '%s'?
Tutte le assegnazioni che utilizzano questa macro verranno rimosse.]=]
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = [=[Eliminare la macro '%s'?
Tutte le assegnazioni che utilizzano questa macro verranno rimosse.]=]
L["Delete preset \"%s\"? Anything using it reverts to Default."] = "Eliminare la preimpostazione \"%s\"? Tutto ciò che la utilizza tornerà a Predefinito."
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = [=[Eliminare il profilo '%s'?

Questa operazione non può essere annullata.]=]
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = [=[Eliminare il profilo '%s'?

Questa operazione non può essere annullata.]=]
L["Delete Step"] = "Elimina passaggio"
L["Delete Text Element"] = "Elimina elemento di testo"
L["Delete this text element?"] = "Eliminare questo elemento di testo?"
L["Deleted profile: %s"] = "Profilo eliminato: %s"
L["Demon Hunter"] = "Cacciatore di Demoni"
L["Desaturate When Missing"] = "Desatura quando mancante"
L["Description"] = "Descrizione"
L["Description (optional)"] = "Descrizione (opzionale)"
L["Detailed"] = "Dettagliato"
L["DF Dash"] = "Trattino DF"
L["DF Pulsate"] = "Pulsazione DF"
L["Dialog"] = "Dialogo"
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
L["Disable While Mounted"] = "Disattiva mentre sei in sella"
L["Disable while mounted/flying"] = "Disattiva mentre sei in sella o in volo"
L["Disabled"] = "Disattivato"
L["disabled"] = "disattivato"
L["Disabled — WoW API Change"] = "Disattivato — Modifica API di WoW"
L["Discovered"] = "Scoperto"
L["Disease"] = "Malattia"
L["Dispel Detection"] = "Rilevamento dissoluzione"
L["Dispel Overlay"] = "Sovrapposizione dissoluzione"
L["Dispel Overlay Alpha"] = "Opacità sovrapposizione dissoluzione"
L["Dispel Overlays"] = "Sovrapposizioni dissoluzione"
L["Dispel Type Colors"] = "Colori per tipo di dissoluzione"
L["Dispel Type Icon"] = "Icona tipo di dissoluzione"
L["Dispellable By Me"] = "Dissolvibile da me"
L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled."] = "Dissolvibile da me: solo le penalità che puoi dissolvere. Tutte dissolvibili: qualsiasi penalità che può essere dissolta."
L["Display"] = "Visualizzazione"
L["Display labels above or beside each raid group."] = "Mostra le etichette sopra o accanto a ciascun gruppo dell’incursione."
L["Display Mode"] = "Modalità di visualizzazione"
L["Displays class-specific resources (Holy Power, Chi, Combo Points, Soul Shards, Arcane Charges, Essence) as colored pips on your player frame."] = "Mostra le risorse specifiche della classe (potere sacro, chi, punti combo, frammenti d’anima, cariche arcane, essenza) come indicatori colorati sull’interfaccia del giocatore."
L["DND"] = "OCC"
L["Done"] = "Fatto"
L["Don't show this warning again"] = "Non mostrare più questo avviso"
L["Down"] = "Giù"
L["DPS"] = "DPS"
L["Drag"] = "Trascina"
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
L["Duration Color"] = "Colore durata"
L["Duration Font"] = "Carattere durata"
L["Duration in seconds for the Pull Timer quick action."] = "Durata in secondi dell’azione rapida del timer di ingaggio."
L["Duration Offset X"] = "Scostamento X della durata"
L["Duration Offset Y"] = "Scostamento Y della durata"
L["Duration Outline"] = "Contorno della durata"
L["Duration Position"] = "Posizione della durata"
L["Duration Scale"] = "Scala della durata"
L["Duration Text"] = "Testo della durata"
L["Duration Text Color"] = "Colore del testo della durata"
L["Echo to Chat"] = "Ripeti in chat"
L["Edge Glow (All Sides)"] = "Bagliore bordo (tutti i lati)"
L["Edit"] = "Modifica"
L["Edit Binding"] = "Modifica assegnazione"
L["Edit Copy"] = "Modifica copia"
L["Edit Layout Range"] = "Modifica intervallo della disposizione"
L["Edit Macro"] = "Modifica macro"
L["Edit Settings"] = "Modifica impostazioni"
L["Edit Steps"] = "Modifica passaggi"
L["Editing"] = "Modifica in corso"
L["Editing:"] = "Modifica:"
L["Editing: %s"] = "Modifica: %s"
L["Effects"] = "Effetti"
L["Ellipsis"] = "Puntini di sospensione"
L["Ellipsis (...)"] = "Puntini di sospensione (...)"
L["Enable"] = "Attiva"
L["Enable (set to true)"] = "Attiva (imposta su vero)"
L["Enable AFK Icon"] = "Attiva icona Assente"
L["Enable Alert When Expiring"] = "Attiva avviso alla scadenza"
L["Enable Aura Designer"] = "Attiva progettazione aure"
L["Enable BG Carrier Icon"] = "Attiva icona portatore CdB"
L["Enable Binding Tooltips"] = "Attiva descrizioni delle assegnazioni"
L["Enable Boss Debuffs"] = "Attiva penalità dei boss"
L["Enable Buff Tooltips"] = "Attiva descrizioni dei benefici"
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
L["Enable Status Text"] = "Attiva testo di stato"
L["Enable Summon Icon"] = "Attiva icona di evocazione"
L["Enable Target Marker Icon"] = "Attiva icona indicatore bersaglio"
L["Enable Targeted Spells"] = "Attiva incantesimi mirati"
L["Enable Test Mode"] = "Attiva modalità di prova"
L["Enable Text Designer"] = "Attiva progettazione testo"
L["Enable the checkbox above to use"] = "Attiva la casella sopra per utilizzare"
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
L["Enter any spell ID for range checking. Press Enter to apply. Leave empty to use dropdown selection."] = "Inserisci qualsiasi ID di incantesimo per il controllo della distanza. Premi Invio per applicare. Lascia vuoto per usare la selezione a menu."
L["Enter name for copy of '%s':"] = "Inserisci il nome per la copia di '%s':"
L["Enter new name for '%s':"] = "Inserisci un nuovo nome per '%s':"
L["Enter new profile name:"] = "Inserisci un nuovo nome per il profilo:"
L["Enter WoW texture paths (file extensions are stripped automatically). Leave empty to use DF Icons as fallback."] = "Inserisci i percorsi delle trame di WoW (le estensioni dei file vengono rimosse automaticamente). Lascia vuoto per usare le icone DF come alternativa."
L["Errors Only"] = "Solo errori"
L["Evoker"] = "Evocatore"
L["Exact name"] = "Nome esatto"
L["Exact: matches only this character. Add a realm as Name-Realm."] = "Esatto: corrisponde solo a questo personaggio. Aggiungi un regno come Nome-Regno."
L["Exclude Self"] = "Escludi te stesso"
L["Exit Editing"] = "Esci modifica"
L["Expand sections to toggle features. Click label text to jump to its settings page."] = "Espandi le sezioni per attivare le funzionalità. Clicca sul testo dell’etichetta per passare alla relativa pagina delle impostazioni."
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
L["Export failed. Please try again or check for errors."] = "Esportazione fallita. Riprova o controlla eventuali errori."
L["Export Settings"] = "Esporta impostazioni"
L["Export Wizard"] = "Procedura guidata di esportazione"
L["External"] = "Esterno"
L["External Defensives"] = "Difensivi esterni"
L["Faction"] = "Fazione"
L["Fade frames or elements when a unit's health is above the set threshold (e.g. 100% or 80%)."] = "Sfuma i riquadri o gli elementi quando la salute di un'unità è al di sopra della soglia impostata (es. 100% o 80%)."
L["Fade Out Duration"] = "Durata dissolvenza"
L["Fading"] = "Dissolvenza"
L["Favourite"] = "Preferito"
L["FD"] = "MA"
L["Fill Color"] = "Colore riempimento"
L["Fill Direction"] = "Direzione riempimento"
L["Fill Pulsate"] = "Riempimento pulsante"
L["Finish"] = "Termina"
L["First question"] = "Prima domanda"
L["First Unit"] = "Prima unità"
L["Fixed at 20 players (Mythic)"] = "Fissato a 20 giocatori (Mitico)"
L["Flash"] = "Lampo"
L["Flat Grid Settings"] = "Impostazioni griglia piatta"
L["Floating Bar"] = "Barra galleggiante"
L["Floating Bar Anchor"] = "Ancoraggio barra galleggiante"
L["Floating Bar Position"] = "Posizione barra galleggiante"
L["Focus"] = "Focus"
L["Font"] = "Carattere"
L["Font Outline"] = "Contorno carattere"
L["Font Settings"] = "Impostazioni carattere"
L["Font settings for icons displayed as text (Summon, Res, AFK, etc.)"] = "Impostazioni del carattere per le icone visualizzate come testo (evoca, rianima, assente, ecc.)"
L["Font Size"] = "Dimensione carattere"
L["Font used for this settings panel. Does not affect in-game frame text — use the Health Text, Name Text, and Status Text pages for those."] = "Carattere usato per questo pannello delle impostazioni. Non influisce sul testo dei riquadri in gioco: usa le pagine Testo salute, Testo nome e Testo stato per quello."
L["For items/macros that need @cursor, @mouseover, etc. Consumes the keybind and prevents action bar use."] = "Per oggetti/macro che richiedono @cursore, @mouseover, ecc. Consuma il tasto di scelta rapida e ne impedisce l'uso sulla barra azioni."
L["For nameplates & world units. %sDoes not work with action bar binds.%s"] = "Per le barre e le unità del mondo. %sNon funziona con le assegnazioni delle barre azioni.%s"
L["Format"] = "Formato"
L["Frame"] = "Riquadro"
L["Frame Alpha"] = "Opacità del riquadro"
L["Frame Alpha (Above Threshold)"] = "Opacità del riquadro (sopra soglia)"
L["Frame Alpha (Out of Range)"] = "Opacità del riquadro (fuori portata)"
L["Frame Border Overlay"] = "Sovrapposizione bordo del riquadro"
L["Frame Count"] = "Numero riquadri"
L["Frame Display"] = "Visualizzazione riquadro"
L["Frame Growth"] = "Crescita del riquadro"
L["Frame Height"] = "Altezza del riquadro"
L["Frame Level"] = "Livello di profondità del riquadro"
L["Frame Level Offset"] = "Scostamento livello di profondità del riquadro"
L["Frame Modes"] = "Modalità riquadro"
L["Frame opacity when health is above the threshold."] = "Opacità del riquadro quando la salute è sopra la soglia."
L["Frame Padding"] = "Margine del riquadro"
L["FRAME PREVIEW"] = "ANTEPRIMA RIQUADRO"
L["Frame Scale"] = "Scala del riquadro"
L["Frame Size"] = "Dimensione del riquadro"
L["Frame Spacing"] = "Spaziatura del riquadro"
L["Frame Strata"] = "Strati del riquadro"
L["Frame Style"] = "Stile riquadro"
L["Frame Tooltips"] = "Descrizioni del riquadro"
L["Frame Type"] = "Tipo riquadro"
L["Frame Width"] = "Larghezza del riquadro"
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
L["FrameSort Integration"] = "Integrazione FrameSort"
L["Friendly Boss NPCs"] = "PNG amici boss"
L["Friendly Only"] = "Solo amichevoli"
L["Friends"] = "Amici"
L["Full"] = "Completo"
L["Full customisation. Does not cover boss debuffs (private auras)."] = "Personalizzazione completa. Non copre le penalità dei boss (aure private)."
L["Full Frame"] = "Riquadro intero"
L["Fully Combat Safe: Frames will update normally during combat."] = "Completamente sicuro in combattimento: I riquadri si aggiorneranno normalmente durante il combattimento."
L["Fury"] = "Furia"
L["G1"] = "G1"
L["Gaining Aggro Text"] = "Testo acquisizione minaccia"
L["Game Default"] = "Predefinito di gioco"
L["Gap Between Pips"] = "Spaziatura tra gli indicatori"
L["General"] = "Generale"
L["General Import"] = "Importazione generale"
L["Generate Export String"] = "Genera stringa di esportazione"
L["Gets its own independent border overlay. Multiple custom borders can be visible at the same time."] = "Riceve la propria sovrapposizione bordo indipendente. Più bordi personalizzati possono essere visibili contemporaneamente."
L["Ghost"] = "Fantasma"
L["Global"] = "Globale"
L["Global Defaults"] = "Valori predefiniti globali"
L["Global Font Settings"] = "Impostazioni carattere globali"
L["Global Fonts"] = "Caratteri globali"
L["Global Keybind:"] = "Tasto rapido globale:"
L["Glow"] = "Bagliore"
L["Glow (ADD)"] = "Bagliore (ADD)"
L["Glow Alpha"] = "Opacità bagliore"
L["Glow Color"] = "Colore bagliore"
L["Glow Style"] = "Stile bagliore"
L["Go Back"] = "Torna Indietro"
L["Goes to: %s"] = "Porta a: %s"
L["Gradient"] = "Gradiente"
L["Gradient Color Alpha"] = "Opacità colore gradiente"
L["Gradient Direction"] = "Direzione sfumatura"
L["Gradient End Colour"] = "Colore finale sfumatura"
L["Gradient Intensity"] = "Intensità del gradiente"
L["Gradient Opacity"] = "Opacità del gradiente"
L["Gradient Position"] = "Posizione del gradiente"
L["Gradient Size"] = "Dimensione del gradiente"
L["Gradient Start Colour"] = "Colore iniziale sfumatura"
L["Grid"] = "Griglia"
L["Grid Alignment"] = "Allineamento griglia"
L["Grid Layout"] = "Disposizione a griglia"
L["Grid Size"] = "Dimensione griglia"
L["Group"] = "Gruppo"
L["Group 1"] = "Gruppo 1"
L["Group Alignment"] = "Allineamento gruppo"
L["Group Display Order"] = "Ordine visualizzazione gruppo"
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
L["Groups Grow From"] = "Crescita gruppi da"
L["Groups Per Column"] = "Gruppi per colonna"
L["Groups Per Row"] = "Gruppi per riga"
L["Growth"] = "Crescita"
L["GROWTH"] = "CRESCITA"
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
L["Heal Absorb"] = "Assorbimento cura"
L["Heal Absorb Amount"] = "Quantità assorbimento cure"
L["Heal Prediction"] = "Previsione cure"
L["Heal Prediction Color"] = "Colore previsione cure"
L["Healer"] = "Guaritore"
L["Healers"] = "Guaritori"
L["Health"] = "Salute"
L["Health Bar"] = "Barra della salute"
L["Health Bar Alpha"] = "Opacità barra della salute"
L["Health Bar Color"] = "Colore barra della salute"
L["Health Bar Texture"] = "Trama della barra della salute"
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
L["Here's what we'll set up:"] = "Ecco cosa configureremo:"
L["Hidden"] = "Nascosto"
L["Hide % Symbol"] = "Nascondi il simbolo %"
L["Hide Above (seconds)"] = "Nascondi sopra (secondi)"
L["Hide Above Threshold"] = "Nascondi sopra la soglia"
L["Hide Auras"] = "Nascondi aure"
L["Hide Blizzard Party Frames"] = "Nascondi riquadri del gruppo di Blizzard"
L["Hide Blizzard Player Frame"] = "Nascondi riquadro del giocatore di Blizzard"
L["Hide Blizzard Raid Frames"] = "Nascondi riquadri dell'incursione di Blizzard"
L["Hide buffs from the buff bar when they are already displayed by the Defensive Bar or Aura Designer."] = "Nascondi i benefici dalla barra dei benefici quando sono già visualizzati nella barra difensiva o in progettazione aure."
L["Hide Casts Targeting You"] = "Nascondi lanci mirati contro di te"
L["Hide Cooldown Swipe"] = "Nascondi animazione del recupero"
L["Hide Drag Overlay"] = "Nascondi sovrapposizione trascinamento"
L["Hide duplicate buffs"] = "Nascondi benefici duplicati"
L["Hide Duration Above Threshold"] = "Nascondi durata sopra la soglia"
L["Hide from Main Frames"] = "Nascondi dai riquadri principali"
L["Hide from Main Frames Tooltip"] = "Rimuove i membri bloccati di questo elenco dai riquadri principali del gruppo/incursione, in modo che vengano visualizzati solo in questo elenco. La modifica viene applicata fuori dal combattimento. L'impostazione dell'ordinamento dei riquadri viene mantenuta."
L["Hide Icon (Text Only)"] = "Nascondi icona (solo testo)"
L["Hide in Combat"] = "Nascondi in combattimento"
L["Hide items when 0"] = "Nascondi elementi quando 0"
L["Hide Legacy Text"] = "Nascondi testo precedente"
L["Hide Mover"] = "Nascondi maniglia di spostamento"
L["Hide Out-of-Combat Casts"] = "Nascondi lanci fuori dal combattimento"
L["Hide raid buffs from buff bar"] = "Nascondi i benefici dell'incursione dalla barra dei benefici"
L["Hide Self from Party Frames"] = "Nascondi il proprio personaggio dai riquadri del gruppo"
L["Hide specific buffs and debuffs from your frames. Click a spell to toggle blacklisting. Blacklisted auras will not appear on buff bars or Aura Designer indicators."] = "Nascondi benefici e penalità specifici dai tuoi riquadri. Fai clic su un incantesimo per inserirlo o rimuoverlo dalla lista nera. Le aure presenti nella lista nera non verranno visualizzate nelle barre dei benefici né negli indicatori di progettazione aure."
L["Hide Status Icons"] = "Nascondi icone di stato"
L["Hide the built-in name / health / status text on unit frames so only Text Designer elements render. Used while testing — turn off to restore your existing text widgets."] = "Nasconde il testo integrato di nome/salute/stato sui riquadri unità in modo che vengano visualizzati solo gli elementi di progettazione testo. Usato durante le prove: disattivalo per ripristinare i tuoi widget di testo esistenti."
L["Hide Tooltip on Mouseover"] = "Nascondi descrizioni al passaggio del mouse"
L["Hide when 0"] = "Nascondi quando 0"
L["Hides and unregisters all events on the default Blizzard party frames so they consume no performance."] = "Nasconde e annulla la registrazione di tutti gli eventi sui riquadri di gruppo Blizzard predefiniti, così non consumano prestazioni."
L["Hides and unregisters all events on the default Blizzard raid frames so they consume no performance."] = "Nasconde e annulla la registrazione di tutti gli eventi sui riquadri incursione Blizzard predefiniti, così non consumano prestazioni."
L["Hides Blizzard frames but keeps them active for aura filtering."] = "Nasconde i riquadri di Blizzard, ma li mantiene attivi per il filtraggio delle aure."
L["Hides the default Blizzard player portrait and health bar."] = "Nasconde il ritratto e la barra della salute predefiniti di Blizzard."
L["Hides the handle during combat. If disabled, the handle changes color to indicate it is locked."] = "Nasconde la maniglia durante il combattimento. Se disattivato, la maniglia cambia colore per indicare che è bloccata."
L["High"] = "Alto"
L["High Health (100%)"] = "Salute alta (100%)"
L["High Threat (Yellow)"] = "Alta minaccia (giallo)"
L["Higher values render the bar above other elements. Frame border is at level 10."] = "Valori più alti rendono la barra sopra gli altri elementi. Il bordo dei riquadri è al livello 10."
L["Highest Threat (Orange)"] = "Massima minaccia (arancione)"
L["Highlight"] = "Evidenziazione"
L["Highlight Color"] = "Colore evidenziazione"
L["Highlight Dispellable"] = "Evidenziazione dissolvibile"
L["Highlight for User"] = "Evidenziazione per l’utente"
L["Highlight for user to configure"] = "Evidenziazione configurabile dall’utente"
L["Highlight Important Spells"] = "Evidenziazione incantesimi importanti"
L["Highlight Settings"] = "Impostazioni evidenziazione"
L["Highlight Settings (comma-separated dbKeys)"] = "Impostazioni evidenziazione (dbKeys separati da virgola)"
L["Highlight Style"] = "Stile evidenziazione"
L["Highlight the bar when the enemy is casting at you."] = "Evidenzia la barra quando il nemico sta lanciando un incantesimo contro di te."
L["Highlighted Units"] = "Unità evidenziate"
L["Highlights"] = "Evidenziazioni "
L["Highlights: %s"] = "Evidenziazioni: %s"
L["Holy Bulwark and Sacred Weapon share the same aura signature and cannot be tracked separately. Both buffs will trigger this single indicator."] = "Baluardo sacro e Arma sacra condividono la stessa firma dell’aura e non possono essere tracciati separatamente. Entrambi i benefici attiveranno questo singolo indicatore."
L["Horizontal"] = "Orizzontale"
L["Horizontal anchors lay pips left-to-right. Left/Right anchors stack pips vertically along the frame side."] = "Gli ancoraggi orizzontali dispongono gli indicatori da sinistra a destra. Gli ancoraggi sinistro/destro impilano gli indicatori verticalmente lungo il lato dei riquadri."
L["Horizontal Spacing"] = "Spaziatura orizzontale"
L["Horizontal: Players stack vertically, groups grow left-to-right."] = "Orizzontale: i giocatori sono impilati verticalmente, i gruppi crescono da sinistra a destra."
L["Hostile Only"] = "Solo ostili"
L["Hover Highlight"] = "Evidenziazione al passaggio del mouse"
L["Hover Settings"] = "Impostazioni passaggio del mouse"
L["How it works"] = "Come funziona"
L["How often to check range (seconds). Lower = more responsive but higher CPU. Default: 0.5s"] = "Frequenza di controllo della distanza (secondi). Più basso = più reattivo ma maggiore utilizzo della CPU. Predefinito: 0,5 s"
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
L["Icons Per Row"] = "Icone per riga"
L["Identity & Roster"] = "Identità e roster"
L["Ignore"] = "Ignora"
L["Ignore Full Health Fade"] = "Ignora dissolvenza a salute piena"
L["Import"] = "Importa"
L["Import All"] = "Importa tutto"
L["Import All (%d)"] = "Importa tutto (%d)"
L["Import Buffs Tab Defaults"] = "Importa impostazioni predefinite della scheda benefici"
L["Import Click Casting Profile"] = "Importa profilo di lancio con clic"
L["Import Current Text Settings"] = "Importa impostazioni testo attuali"
L["Import failed"] = "Importazione fallita"
L["Import from Buffs Tab"] = "Importa dalla scheda benefici"
L["Import Selected"] = "Importa selezionati"
L["Import Settings"] = "Importa impostazioni"
L["Import String"] = "Importa stringa"
L["Import Wizard"] = "Procedura guidata di importazione"
L["Import WoW Macros"] = "Importa macro di WoW"
L["Import your existing Buffs tab settings as defaults for all auras. Compatible settings will be applied automatically."] = "Importa le impostazioni esistenti della scheda benefici come predefinite per tutte le aure. Le impostazioni compatibili verranno applicate automaticamente."
L["Import/Export"] = "Importa/Esporta"
L["Important Spells"] = "Incantesimi importanti"
L["Important Spells Only"] = "Solo incantesimi importanti"
L["Imported Profile"] = "Profilo importato"
L["Imported!"] = "Importazione completata!"
L["In Combat Only"] = "Solo in combattimento"
L["In Direct mode, all active big and external defensives are shown per unit (not just one). Adjust max count and layout on the Defensive Icon page."] = "In modalità Diretta, tutti i difensivi grandi ed esterni attivi vengono mostrati per unità (non solo uno). Regola il numero massimo e la disposizione nella pagina icona difensiva."
L["in Hybrid or Blizzard mode."] = "in modalità ibrida o Blizzard."
L["In Range Text"] = "Testo in portata"
L["Incoming Heal"] = "Cura in arrivo"
L["Incoming Heal From Me Only"] = "Cura in arrivo solo da me"
L["Incompatible Bindings"] = "Assegnazioni incompatibili"
L["Indicators"] = "Indicatori"
L["Indicators & Icons"] = "Indicatori e icone"
L["INFERRED TRACKING"] = "TRACCIAMENTO INFERITO"
L["Info (All)"] = "Info (Tutto)"
L["Inherit (Frame)"] = "Eredita (riquadri)"
L["Inherit (Global)"] = "Eredita (globale)"
L["Inherited value: %s"] = "Valore ereditato: %s"
L["In-Range / OOR Text"] = "Testo in portata / fuori portata"
L["Insanity"] = "Pazzia"
L["Inset"] = "Rientro"
L["Inside (Bottom)"] = "Interno (in basso)"
L["Inside (Top)"] = "Interno (in alto)"
L["Instanced / PvP"] = "Istanze / PvP"
L["Integration"] = "Integrazione"
L["Integration (advanced):"] = "Integrazione (avanzata):"
L["Integrations"] = "Integrazioni"
L["Interrupt Settings"] = "Impostazioni interruzione"
L["Interrupt Text"] = "Testo interruzione"
L["Interrupted Flash Duration"] = "Durata lampo interruzione"
L["Interrupted Visual"] = "Visuale interruzione"
L["Interruptible Color"] = "Colore interrompibile"
L["Interruptible First"] = "Interrompibile per primo"
L["is secret-tracked"] = "tracciato in segreto"
L["item"] = "elemento"
L["items"] = "elementi"
L["Items"] = "Oggetti"
L["Join a raid group (2-5 players works best)"] = "Unisciti a un gruppo incursione (2-5 giocatori è l’ideale)"
L["Just Reload"] = "Ricarica soltanto"
L["Keep Buffs"] = "Mantieni benefici"
L["Keep when offline/left"] = "Mantieni quando offline / quando si abbandona"
L["Keep when offline/left Tooltip"] = "I giocatori che aggiungi manualmente (trascinandoli, tramite i pulsanti dei ruoli o con Aggiungi giocatore offline) restano sempre bloccati nell'elenco. Questa opzione riguarda solo i membri aggiunti automaticamente in base al ruolo: lasciala attiva per mantenerli anche dopo che sono andati offline o hanno lasciato il gruppo, oppure disattivala per rimuoverli dall'elenco."
L["Label (optional)"] = "Etichetta (opzionale)"
L["Label Color"] = "Colore etichetta"
L["Label Format"] = "Formato etichetta"
L["Label Name"] = "Nome etichetta"
L["Label Position"] = "Posizione etichetta"
L["Label:"] = "Etichetta:"
L["Language"] = "Lingua"
L["Last Unit"] = "Ultima unità"
L["Later"] = "Più tardi"
L["Layout"] = "Disposizione"
L["Layout (Direct Mode)"] = "Disposizione (modalità Diretta)"
L["Layout Direction"] = "Direzione della disposizione"
L["Layout Group"] = "Gruppo di disposizione"
L["Layout Groups"] = "Gruppi di disposizione"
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
L["Left-click: Bind"] = "Clic sinistro: associa"
L["Let Masque Control Aura Borders"] = "Consenti a Masque di controllare i bordi delle aure"
L["Let me configure it myself"] = "Lascia che lo configuri io"
L["Level"] = "Livello"
L["Limited Options"] = "Opzioni limitate"
L["Line"] = "Linea"
L["Link: %s"] = "Collegamento: %s"
L["Linked Settings"] = "Impostazioni collegate"
L["List"] = "Lista"
L["Live Log"] = "Registro in tempo reale"
L["Live Testing"] = "Prova in tempo reale"
L["Loading..."] = "Caricamento..."
L["LOADOUT ASSIGNMENTS"] = "ASSEGNAZIONI CONFIGURAZIONE"
L["Loadout expects: %s"] = "La configurazione richiede: %s"
L["Lock"] = "Blocca"
L["Lock Frames"] = "Blocca riquadri"
L["Lock Position"] = "Blocca posizione"
L["Log entries: %d"] = "Voci di registro: %d"
L["Log Viewer"] = "Visualizzatore registro "
L["Logged Categories"] = "Categorie registrate"
L["Loop Interval (sec)"] = "Intervallo di ciclo (sec)"
L["Low"] = "Basso"
L["Low Health (0%)"] = "Salute bassa (0%)"
L["Lunar Power"] = "Potere astrale"
L["Macro Options:"] = "Opzioni macro:"
L["Macro Text:"] = "Testo macro:"
L["Macros"] = "Macro"
L["Maelstrom"] = "Maelstrom"
L["Mage"] = "Mago"
L["Magic"] = "Magia"
L["Major defensive cooldowns like Divine Shield, Ice Block, or Barkskin."] = "Grandi tempi di recupero difensivi come Scudo Divino, Blocco di Ghiaccio o Pelledura."
L["Make icons click-through for external click-casting addons. Not needed for DF built-in click-casting."] = "Rendi le icone attraversabili dai clic per gli addon di lancio al clic esterni. Non necessario per il lancio al clic integrato di DF."
L["Makes this binding work everywhere, consuming the keybind."] = "Rende questa assegnazione valida ovunque, consumando il tasto assegnato."
L["Mana"] = "Mana"
L["Manage"] = "Gestisci"
L["Manage Profiles"] = "Gestisci profili"
L["Marching Ants"] = "Linea tratteggiata animata"
L["Mark nicknames"] = "Contrassegna soprannomi"
L["Mark of the Wild (Druid)"] = "Marchio Selvaggio (Druido)"
L["Marker style"] = "Stile marcatore"
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = [=[L’addon Masque non è installato.

Masque permette di applicare skin personalizzate alle icone di benefici/penalità. Installalo da CurseForge per abilitarlo.]=]
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = [=[L’addon Masque non è installato.

Masque permette di applicare skin personalizzate alle icone di benefici/penalità. Installalo da CurseForge per abilitarlo.]=]
L["Masque Integration"] = "Integrazione Masque"
L["Master"] = "Principale"
L["Match"] = "Corrispondenza"
L["Match Frame Height"] = "Adatta altezza del riquadro"
L["Match Frame Width"] = "Adatta larghezza del riquadro"
L["Match Health Bar Width/Height"] = "Adatta larghezza/altezza della barra della salute"
L["Match Owner Height"] = "Adatta altezza del proprietario"
L["Match Owner Width"] = "Adatta larghezza del proprietario"
L["Matched (not applied)"] = "Abbinato (non applicato)"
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
L["Medium"] = "Medio"
L["Medium Health (50%)"] = "Salute media (50%)"
L["Melee DPS"] = "DPS da mischia"
L["Members"] = "Membri"
L["MEMBERS"] = "MEMBRI"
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
L["Monk"] = "Monaco"
L["Monochrome"] = "Monocromatico"
L["Monochrome Outline"] = "Contorno monocromatico"
L["Monochrome Thick Outline"] = "Contorno monocromatico spesso"
L["Moves the glow to the opposite side (no HP side instead of max HP side)."] = "Sposta il bagliore sul lato opposto (lato senza PS invece del lato con i PS massimi)."
L["Multi Select"] = "Selezione multipla"
L["Music"] = "Musica"
L["My added"] = "I miei aggiunti"
L["My Group First"] = "Il mio gruppo per primo"
L["My Heals"] = "Le mie cure"
L["My Heals Color"] = "Colore delle mie cure"
L["My Wizards"] = "Le mie procedure guidate"
L["Mythic"] = "Mitico"
L["Mythic has fixed range"] = "Mitico ha un numero fisso"
L["Name"] = "Nome"
L["Name Alpha"] = "Opacità del nome"
L["Name already exists"] = "Il nome esiste già"
L["Name Anchor"] = "Ancoraggio del nome"
L["Name Color"] = "Colore del nome"
L["Name precedence"] = "Precedenza nome"
L["Name Text"] = "Testo del nome"
L["Name Text Alpha"] = "Opacità del testo del nome"
L["Name Text Color"] = "Colore del testo del nome"
L["Name the duplicated preset:"] = "Assegna un nome alla preimpostazione duplicata:"
L["Name the new preset:"] = "Assegna un nome alla nuova preimpostazione:"
L["Name X Offset"] = "Scostamento X del nome"
L["Name Y Offset"] = "Scostamento Y del nome"
L["Name:"] = "Nome:"
L["Names on frames decided by"] = "Nomi sui riquadri decisi da"
L["Needs re-link"] = "Necessita ricollegamento"
L["New"] = "Nuovo"
L["New Binding"] = "Nuova assegnazione"
L["New Feature: Frame Border Overlay"] = "Nuova funzionalità: sovrapposizione bordo del riquadro"
L["New Option"] = "Nuova opzione"
L["New question"] = "Nuova domanda"
L["Newest First"] = "Più recenti prima"
L["Next"] = "Avanti"
L["Nickname"] = "Soprannome"
L["Nicknames"] = "Soprannomi"
L["No"] = "No"
L["No %s effects configured."] = "Nessun effetto %s configurato."
L["No action selected"] = "Nessuna azione selezionata"
L["No auto-profile is currently active or being edited."] = "Nessun profilo automatico attivo o in modifica."
L["No B.net friends found."] = "Nessun amico B.net trovato."
L["No Boss Debuffs"] = "Nessuna penalità boss"
L["no branch"] = "nessun ramo"
L["No built-in wizards available yet. Check back after updates!"] = "Nessuna procedura guidata integrata disponibile al momento. Controlla dopo gli aggiornamenti!"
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
Click '+ Add Indicator' to get started.]=] ] = [=[Nessun effetto configurato al momento.
Clicca '+ Aggiungi Indicatore' per iniziare.]=]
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
L["No saved position to reset to."] = "Nessuna posizione salvata a cui ripristinare."
L["No sound file selected. Choose a sound from the dropdown or enter a custom path."] = "Nessun file audio selezionato. Scegli un suono dal menu a tendina o inserisci un percorso personalizzato."
L["No spells available for this class"] = "Nessun incantesimo disponibile per questa classe."
L["No text elements yet. Click '+ Add Text Element' to create one."] = "Nessun elemento di testo ancora presente. Clicca su ‘+ Aggiungi elemento di testo’ per crearne uno."
L["No thanks"] = "No, grazie"
L["No wizard selected. Go to 'My Wizards' tab to select or create a wizard first."] = "Nessuna procedura guidata selezionata. Vai alla scheda ‘Le mie procedure guidate’ per selezionare o crearne una."
L["None"] = "Nessuno"
L["None (no clamping)"] = "Nessuno (senza blocco)"
L["None / Physical"] = "Nessuno / Fisico"
L["None active (using global settings)"] = "Nessun elemento attivo (uso delle impostazioni globali)"
L["Normal (BLEND)"] = "Normale (MISCELA)"
L["Normal Dispels"] = "Dissoluzioni normali"
L["Northern Sky Raid Tools can also show nicknames on DandersFrames frames. Choose which one decides the names shown here."] = "Northern Sky Raid Tools può anch’esso mostrare i soprannomi sui riquadri di DandersFrames. Scegli quale addon decide i nomi mostrati qui."
L["Not Available on Raid Frames"] = "Non disponibile sui riquadri incursione"
L["Not Cancelable"] = "Non annullabile"
L["Not in a raid group"] = "Non in un gruppo di incursione"
L["Not Now"] = "Non ora"
L["Not Set"] = "Non impostato"
L["Note: Cmd + Left Click unavailable on Mac"] = "Nota: Cmd + clic sinistro non disponibile su Mac"
L["Note: Font sizes are not changed. Adjust sizes in each element's page."] = "Nota: le dimensioni dei caratteri non sono state modificate. Regola le dimensioni nella pagina di ogni elemento."
L["Nothing is displayed for dispellable debuffs."] = "Non viene mostrato nulla per le penalità dissolvibili."
L["Notice"] = "Avviso"
L["Notifications"] = "Notifiche"
L["Notify me when a newer version is available"] = "Avvisami quando è disponibile una versione più recente"
L["Off"] = "Disattivato"
L["Off Mode"] = "Modalità disattivata"
L["Offline"] = "Offline"
L["Offset X"] = "Scostamento X"
L["Offset Y"] = "Scostamento Y"
L["OK"] = "OK"
L["Oldest First"] = "Meno recenti prima"
L["Only changed settings will be saved"] = "Solo le impostazioni modificate verranno salvate"
L["Only Dispellable Debuffs"] = "Solo penalità dissolvibili"
L["Only My Buffs"] = "Solo i miei benefici"
L["Only show buffs that you cast. Applies to all buff filters."] = "Mostra solo i benefici lanciati da te. Si applica a tutti i filtri dei benefici."
L["Only show casts from enemies that are in combat. Filters out idle mobs casting nearby."] = "Mostra solo i lanci di nemici in combattimento. Esclude i mob inattivi che lanciano incantesimi nelle vicinanze."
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
L["Open Aura Blacklist"] = "Apri lista nera aure"
L["Open Aura Designer"] = "Apri progettazione aure"
L["Open Cast History"] = "Apri cronologia dei cast"
L["Open Edit Mode"] = "Apri modalità modifica"
L["Open edit mode to preview the Blizzard dispel overlay."] = "Apri la modalità modifica per visualizzare in anteprima la sovrapposizione di dissoluzione di Blizzard."
L["Open Personal Targeted Spells"] = "Apri incantesimi mirati personali"
L["Open Settings"] = "Apri impostazioni"
L["Open Settings Tab"] = "Apri scheda impostazioni"
L["Open the Profiles tab to manage profiles"] = "Apri la scheda profili per gestire i profili"
L["Open Unit Menu"] = "Apri menu unità"
L["Open World"] = "Mondo esterno"
L["Opens tab: %s"] = "Apre la scheda: %s"
L["Option A"] = "Opzione A"
L["Option B"] = "Opzione B"
L["Options"] = "Opzioni"
L["Options:    [S] = Link Setting    [->] = Branch    [x] = Delete"] = "Opzioni: [S] = collega impostazione [->] = diramazione [x] = elimina"
L["Or enter Icon ID:"] = "Oppure inserisci ID icona:"
L["Orientation"] = "Orientamento"
L["Other"] = "Altro"
L["Other (%d)"] = "Altro (%d)"
L["Other Frames"] = "Altri riquadri"
L["Others' Heals"] = "Cure altrui"
L["Others' Heals Color"] = "Colore cure altrui"
L["Out of Combat"] = "Fuori dal combattimento"
L["Out of combat"] = "Fuori dal combattimento"
L["Out of Combat Only"] = "Solo fuori dal combattimento"
L["Out of Range"] = "Fuori portata"
L["Out of Range Text"] = "Testo fuori portata"
L["Outline"] = "Contorno"
L["Overlapping rule"] = "Regola sovrapposta"
L["Overlaps with \"%s\""] = "Si sovrappone a \"%s\""
L["Overlaps with \"%s\" (%d-%d)"] = "Si sovrappone a \"%s\" (%d-%d)"
L["Overlaps with rule(s) %s. For names they share, the rule higher in the list wins."] = "Si sovrappone alla/e regola/e %s. Per i nomi che condividono, vince la regola più in alto nell’elenco."
L["Overlay (on health bar)"] = "Sovrapposizione (sulla barra della salute)"
L["Overlay Source"] = "Origine sovrapposizione"
L["Overridden"] = "Sostituito"
L["Overridden by Auto Layout"] = "Sovrascritto dalla disposizione automatica"
L["Overridden in this layout"] = "Sovrascritto in questa disposizione"
L["Override Border"] = "Sostituisci bordo"
L["Override Details"] = "Dettagli delle sostituzioni"
L["Override the addon's display language. Auto follows your WoW client language. Translations are community-contributed and may be incomplete."] = "Sostituisci la lingua di visualizzazione dell’addon. Auto segue la lingua del client di WoW. Le traduzioni sono fornite dalla comunità e potrebbero essere incomplete."
L["Overriding inherited value"] = "Sostituzione del valore ereditato in corso"
L["Owner's Class Color"] = "Colore della classe del proprietario"
L["Pain"] = "Dolore"
L["Paladin"] = "Paladino"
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
L["Party frames are currently disabled. Changes here will apply after re-enabling Party in the General tab and reloading."] = "I riquadri di gruppo sono attualmente disattivati. Le modifiche qui verranno applicate dopo aver riattivato Gruppo nella scheda Generale e aver ricaricato."
L["Party frames are disabled. Enable them in General settings to use party test mode."] = "I riquadri di gruppo sono disattivati. Attivali nelle impostazioni generali per usare la modalità di prova gruppo."
L[ [=[Party Frames
Drag to move]=] ] = [=[Riquadri di gruppo
Trascina per spostare]=]
L["Party Position"] = "Posizione gruppo"
L["Party to Raid"] = "Gruppo a incursione"
L["Party: %s"] = "Gruppo: %s"
L["Paste a profile string to import:"] = "Incolla una stringa del profilo da importare:"
L["Paste the wizard export string below:"] = "Incolla qui sotto la stringa di esportazione della procedura guidata:"
L["Pattern:"] = "Schema:"
L["Per-aura overrides"] = "Sostituzioni per aura"
L["Percent"] = "Percentuale"
L["Percentage"] = "Percentuale"
L["Permanent Mover"] = "Spostamento permanente"
L["Per-setting reset is not available for Aura Designer"] = "Il reset per singola impostazione non è disponibile per progettazione aure"
L["Persist (sec)"] = "Persisti (sec)"
L["Personal Targeted"] = "Mirati personali"
L["Personal Targeted Spells"] = "Incantesimi mirati personali"
L["Pet Frame Settings"] = "Impostazioni riquadro del famiglio"
L["Pet Frames"] = "Riquadri dei famigli"
L["Pet frames are grouped together in a separate container."] = "I riquadri dei famigli sono raggruppati in un contenitore separato."
L["Pet frames are positioned relative to their owner's frame."] = "I riquadri dei famigli sono posizionati in relazione al riquadro del proprietario."
L["Pet Spacing"] = "Spaziatura dei famigli"
L["Phased"] = "In fase"
L["Phased Icon"] = "Icona in fase"
L["Pick a Text Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "Scegli qui sotto una preimpostazione di progettazione testo per questa disposizione. \"Eredita (globale)\" segue quella globale."
L["Pick an Aura Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "Scegli qui sotto una preimpostazione di progettazione aure per questa disposizione. \"Eredita (globale)\" segue quella globale."
L["Picked setting: %s%s%s from tab %s%s%s"] = "Impostazione selezionata: %s%s%s dalla scheda %s%s%s"
L["Pinned"] = "Fissato"
L["pinned"] = "fissato"
L["Pinned %d"] = "Fissati %d"
L["Pinned Frames"] = "Riquadri fissati"
L["Pinned frames are a party/raid feature. Leave on to keep them hidden in arena and battlegrounds, where the constant unit churn can hurt performance. Applies to both party and raid pinned sets."] = "I riquadri fissati sono una funzionalità di gruppo/incursione. Lasciala attiva per tenerli nascosti in arena e nei campi di battaglia, dove il continuo ricambio di unità può danneggiare le prestazioni. Si applica sia ai set fissati di gruppo che a quelli di incursione."
L["Pinned frames are based on your Party or Raid frames — choose which below. Change any setting to override it for these frames; use the reset button beside an overridden setting to revert it to the inherited value."] = "I riquadri fissati si basano sui tuoi riquadri di gruppo o incursione: scegli quale qui sotto. Modifica un’impostazione qualsiasi per sostituirla per questi riquadri; usa il pulsante di ripristino accanto a un’impostazione sostituita per farla tornare al valore ereditato."
L["Pinned Units"] = "Unità fissate"
L["Pip Color"] = "Colore degli indicatori"
L["Pip Height"] = "Altezza degli indicatori"
L["Pixel-Perfect Scaling"] = "Ridimensionamento perfetto al pixel"
L["Place %s at %s"] = "Posiziona %s in %s"
L["Placed"] = "Posizionato"
L["PLACED ON FRAME"] = "POSIZIONATO SUL RIQUADRO"
L["PLACEMENT"] = "POSIZIONAMENTO"
L["Play Once"] = "Riproduci una volta"
L["Player Dispellable"] = "Dissolvibile dal giocatore"
L["Player Frames"] = "Riquadri giocatore"
L["Player Range"] = "Intervallo di giocatori"
L["Players Grow From"] = "I giocatori si espandono da"
L["Players Per Column"] = "Giocatori per colonna"
L["Players Per Row"] = "Giocatori per riga"
L["Players stack horizontally, groups grow top-to-bottom."] = "I giocatori si dispongono orizzontalmente, i gruppi crescono dall’alto verso il basso."
L["Players stack vertically, groups grow left-to-right."] = "I giocatori si dispongono verticalmente, i gruppi crescono da sinistra verso destra."
L["Please enter a profile name."] = "Inserisci il nome di un profilo."
L["Please select an action!"] = "Seleziona un’azione!"
L["Poison"] = "Veleno"
L["Position"] = "Posizione"
L["Position & anchors"] = "Posizione e ancoraggi"
L["Position managed by: %s"] = "Posizione gestita da: %s"
L["Position Overridden"] = "Posizione sostituita"
L["Position reset."] = "Posizione ripristinata."
L["Power"] = "Potere"
L["Power %"] = "Potere %"
L["Power Bar Alpha"] = "Opacità barra potere"
L["Power Deficit"] = "Deficit potere"
L["Power Type"] = "Tipo di potere"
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
L["Press key/click/scroll..."] = "Premi tasto/clic/scorrimento..."
L["Preview"] = "Anteprima"
L["Preview placeholder (visual mockup)"] = "Segnaposto anteprima (mockup visivo)"
L["Preview Scale"] = "Scala anteprima"
L["Preview Sound"] = "Suono anteprima"
L["Preview:"] = "Anteprima:"
L["Priest"] = "Sacerdote"
L["Priority"] = "Priorità"
L["Priority:"] = "Priorità:"
L["Private Aura Dispel Overlay"] = "Sovrapposizione dissoluzione aura privata"
L["Private Aura Dispels"] = "Dissoluzioni aura privata"
L["Private Aura Overlay Setup"] = "Configurazione dell’overlay delle aure private"
L["Proc"] = "Proc"
L["Proc Start Flash"] = "Lampo iniziale proc"
L["Profile \"%s\" has no overrides."] = "Il profilo \"%s\" non ha sostituzioni."
L["Profile '%s' already exists."] = "Il profilo ‘%s’ esiste già."
L["Profile Actions"] = "Azioni profilo"
L["Profile imported successfully!"] = "Profilo importato con successo!"
L["Profile matched to loadout"] = "Profilo associato alla configurazione"
L["Profile Name"] = "Nome del profilo"
L["Profile not found"] = "Profilo non trovato"
L["Profile Settings"] = "Impostazioni profilo"
L["Profile:"] = "Profilo:"
L["Profile: %s"] = "Profilo: %s"
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[Profilo: %s%s%s 
%s%d compatibili%s %s%d incompatibili%s %s%d totali%s]=]
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[Profilo: %s%s%s 
%s%d compatibili%s %s%d incompatibili%s %s%d totali%s]=]
L["Profiles"] = "Profili"
L["Pull Timer"] = "Timer di ingaggio "
L["Pull Timer Duration"] = "Durata timer di ingaggio "
L["Pulsate"] = "Pulsante"
L["Pulsate Backing Frame"] = "Pulsa riquadro di sfondo"
L["Pulsate Border"] = "Bordo pulsante"
L["Pulse"] = "Pulsare"
L["Pulse Animation"] = "Animazione pulsante"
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
L["Rage"] = "Rabbia"
L["Raid"] = "Incursione"
L["RAID"] = "INCURSIONE"
L["Raid Auto Layouts"] = "Disposizioni automatiche dell’incursione"
L["Raid Buffs"] = "Benefici da incursione"
L["Raid Debuffs"] = "Penalità da incursione"
L["Raid frames are currently disabled. Changes here will apply after re-enabling Raid in the General tab and reloading."] = "I riquadri incursione sono attualmente disattivati. Le modifiche qui verranno applicate dopo aver riattivato Incursione nella scheda Generale e aver ricaricato."
L["Raid frames are disabled. Enable them in General settings to use raid test mode."] = "I riquadri incursione sono disattivati. Attivali nelle impostazioni generali per usare la modalità di prova incursione."
L["Raid frames centered."] = "Riquadri dell’incursione centrati."
L["Raid Group Labels"] = "Etichette dei gruppi dell’incursione"
L["Raid In Combat"] = "Incursione in combattimento"
L["Raid Layout Mode"] = "Modalità disposizione incursione"
L["Raid Position"] = "Posizione incursione"
L["Raid position reset."] = "Ripristino posizione incursione."
L["Raid Role (MT/MA)"] = "Ruolo incursione (DP/AP)"
L["Raid Role Icon (MT/MA)"] = "Icona ruolo incursione (DP/AP)"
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
L["Ranged DPS"] = "DPS a distanza"
L["Ready Check"] = "Appello"
L["Ready Check Icon"] = "Icona appello"
L["Ready to copy"] = "Pronto per la copia"
L["Rebuild the element list from your current built-in name, health, and status text. This replaces all existing Text Designer elements for this mode."] = "Ricostruisce l’elenco degli elementi a partire dal testo integrato attuale di nome, salute e stato. Questo sostituisce tutti gli elementi di progettazione testo esistenti per questa modalità."
L["Received nicknames"] = "Soprannomi ricevuti"
L["Received only"] = "Solo ricevuti"
L["Recommended"] = "Consigliato"
L["Recommended: enable 'All Debuffs' to see all relevant debuffs, especially for healers."] = "Consigliato: attiva \"Tutte le penalità\" per vedere tutte le penalità rilevanti, specialmente per i guaritori."
L["Recovered %d raid settings from interrupted auto layout editing session."] = "Recuperate %d impostazioni dell’incursione dalla sessione interrotta di modifica automatica della disposizione. "
L["Reduced Max Health"] = "Salute massima ridotta"
L["Refresh"] = "Aggiorna"
L["Reload & Disable Blizzard Party"] = "Ricarica e disattiva Blizzard Gruppo"
L["Reload & Disable Blizzard Raid"] = "Ricarica e disattiva Blizzard Incursione"
L["Reload & Enable Blizzard Party"] = "Ricarica e attiva Blizzard Gruppo"
L["Reload & Enable Blizzard Raid"] = "Ricarica e attiva Blizzard Incursione"
L["Reload Later"] = "Ricarica più tardi"
L["Reload Now"] = "Ricarica ora"
L["Reload Required"] = "Ricaricamento richiesto"
L["Reload UI"] = "Riavvio IU"
L["Remove all bindings from the current profile."] = "Rimuove tutte le assegnazioni dal profilo corrente."
L["Remove Offline"] = "Rimuovi offline"
L["Remove this pinned set? Its members and settings will be lost."] = "Rimuovere questo set fissato? I suoi membri e le sue impostazioni andranno persi."
L["Removes all Aura Designer overrides from this auto layout, restoring it to match your global profile."] = "Rimuove tutte le sostituzioni di progettazione aure da questa disposizione automatica, ripristinandola in base al profilo globale."
L["Removes your player frame from the DandersFrames party display."] = "Rimuove il riquadro del tuo personaggio dalla visualizzazione del gruppo di DandersFrames."
L["Rename"] = "Rinomina"
L["Rename preset:"] = "Rinomina preimpostazione:"
L["Rendering"] = "Rendering"
L["Renders text with signed-distance-field smoothing for sharper edges at any size. Applies to None and Outline styles only (not Monochrome, Thick, or Shadow)."] = "Renderizza il testo con smussatura signed-distance-field per bordi più nitidi a qualsiasi dimensione. Si applica solo agli stili Nessuno e Contorno (non Monocromatico, Spesso o Ombra)."
L["Replace"] = "Sostituisci"
L["Replace Blizzard's color picker with the DandersFrames color picker for this addon."] = "Sostituisci il selettore colori di Blizzard con il selettore colori di DandersFrames per questo addon."
L["Replace Buffs"] = "Sostituisci benefici"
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
L["Reset All Aura Configs"] = "Reimposta tutte le configurazioni delle aure"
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
L["Reset Border to Inherited"] = "Ripristina bordo a ereditato"
L["Reset Colors to Default"] = "Ripristina colori ai valori predefiniti"
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[Ripristinare il profilo corrente ai valori predefiniti? 
Verranno reimpostate ENTRAMBE le impostazioni di gruppo e incursione.]=]
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[Ripristinare il profilo corrente ai valori predefiniti? 
Verranno reimpostate ENTRAMBE le impostazioni di gruppo e incursione.]=]
L["Reset Page"] = "Ripristina pagina"
L["Reset Position"] = "Reimposta posizione"
L["Reset Position to Global"] = "Ripristina posizione al globale"
L["Reset Profile to Defaults"] = "Ripristina il profilo ai valori predefiniti"
L["Reset to Defaults"] = "Ripristina ai valori predefiniti"
L["Reset to Global"] = "Ripristina al valore globale"
L["Reset to Global Order"] = "Ripristina l’ordine globale"
L["Reset to inherited value"] = "Ripristina al valore ereditato"
L["Reset: %s"] = "Ripristina: %s"
L["Resource Bar"] = "Barra risorse"
L["Resource Bar Settings"] = "Impostazioni barra risorse"
L["Resource Colors"] = "Colori risorse"
L["Rested Indicator"] = "Indicatore di riposo"
L["Resurrection"] = "Resurrezione"
L["Resurrection Icon"] = "Icona resurrezione"
L["Resurrection Icon Tooltips"] = "Descrizioni icona resurrezione"
L["Reverse Fill"] = "Inverti riempimento"
L["Reverse Fill Direction"] = "Inverti direzione del riempimento"
L["Reverse Order"] = "Inverti ordine"
L["Reverse Overlay Fill"] = "Inverti il riempimento della sovrapposizione"
L["Reverse Position"] = "Inverti posizione"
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
L["Right-click: Edit/View"] = "Clic destro: Modifica/Visualizza"
L["Ripple"] = "Increspatura"
L["Rogue"] = "Ladro"
L["Role"] = "Ruolo"
L["Role Colors"] = "Colori ruolo"
L["Role Icon"] = "Icona ruolo"
L["Role Priority"] = "Priorità del ruolo"
L["Row Spacing"] = "Spaziatura tra righe"
L["Rows"] = "Righe"
L["Rows Grow From"] = "Le righe si espandono da"
L["Rule #%d (%s) is higher in the list and already matches these names, so this rule never applies. Move it above #%d to use it."] = "La regola #%d (%s) è più in alto nell’elenco e già corrisponde a questi nomi, quindi questa regola non si applica mai. Spostala sopra la #%d per usarla."
L["Rules are checked top to bottom — the first one that matches a name wins. Drag a row by its grip to change priority."] = "Le regole vengono controllate dall’alto verso il basso: la prima che corrisponde a un nome vince. Trascina una riga tramite la sua maniglia per cambiarne la priorità."
L["Run"] = "Esegui"
L["Run Overlay Setup Wizard"] = "Avvia la procedura guidata di configurazione della sovrapposizione"
L["Run Script"] = "Esegui script"
L["Run Setup Wizard"] = "Avvia la procedura guidata di configurazione"
L["Runic Power"] = "Potenza runica"
L["Runtime"] = "Runtime"
L["Save"] = "Salva"
L["Save & Close"] = "Salva e chiudi"
L["Save Changes"] = "Salva modifiche"
L["Saved nicknames"] = "Soprannomi salvati"
L["Scale"] = "Scala"
L["Script Runner"] = "Esecutore script"
L["Search fonts..."] = "Cerca caratteri..."
L["Search sounds..."] = "Cerca suoni..."
L["Search spells..."] = "Cerca incantesimi..."
L["Search textures..."] = "Cerca trame..."
L["Search..."] = "Cerca..."
L["Seconds"] = "Secondi"
L["See Also:"] = "Vedi anche:"
L["Segment Reveal"] = "Rivelazione segmento"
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
L["Self Position"] = "Posizione personale"
L["Self-Target Color"] = "Colore bersaglio personale"
L["Separate Melee & Ranged DPS"] = "Separa DPS corpo a corpo e a distanza"
L["Separate Pet Group"] = "Gruppo separato di famigli"
L["Separator"] = "Separatore"
L["Set a font and outline style, then click Apply to update ALL text elements."] = "Imposta un carattere e uno stile di contorno, poi fai clic su Applica per aggiornare TUTTI gli elementi di testo."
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
L["Settings to Apply"] = "Impostazioni da applicare"
L["Setup"] = "Configurazione"
L["Setup Wizards"] = "Procedure guidate di configurazione"
L["Shadow"] = "Ombra"
L["Shadow Color"] = "Colore dell’ombra"
L["Shadow Colour"] = "Colore ombra"
L["Shadow offset and colour are controlled in General > Global Fonts."] = "Lo scostamento e il colore dell’ombra sono controllati in Generale > Caratteri globali."
L["Shadow Offset X"] = "Scostamento ombra X"
L["Shadow Offset Y"] = "Scostamento ombra Y"
L["Shadow Settings"] = "Impostazioni dell’ombra"
L["Shadow settings are controlled in General > Global Fonts."] = "Le impostazioni dell’ombra sono controllate in Generale > Caratteri globali."
L["Shadow Size"] = "Dimensione ombra"
L["Shadow X Offset"] = "Scostamento X dell’ombra"
L["Shadow Y Offset"] = "Scostamento Y dell’ombra"
L["Shaman"] = "Sciamano"
L["Share now"] = "Condividi ora"
L["Share via"] = "Condividi tramite"
L["Shared"] = "Condiviso"
L["Shared Border"] = "Bordo condiviso"
L["Sharing & Sync"] = "Condivisione e sincronizzazione"
L["Shields & Heals"] = "Scudi e cure"
L["Shift+Left Click"] = "Maiusc + clic sinistro"
L["Shift+Right Click"] = "Maiusc + clic destro"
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
L["Show Debuffs"] = "Mostra penalità"
L["Show Dispel Icon"] = "Mostra icona di dissoluzione"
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
L["Show in content types:"] = "Mostra nei tipi di contenuto:"
L["Show in Solo Mode"] = "Mostra in modalità in solitaria"
L["Show Interrupted Visual"] = "Mostra visuale di interruzione"
L["Show Label"] = "Mostra etichetta"
L["Show LFG Eye for Cross-Instance"] = "Mostra l’occhio In cerca di gruppo per cross-instanza"
L["Show Main Assist"] = "Mostra assistente principale"
L["Show Main Tank"] = "Mostra difensore principale"
L["Show Minimap Button"] = "Mostra pulsante minimappa"
L["Show On Current Health Only"] = "Mostra solo sulla salute attuale"
L["Show on Hover Only"] = "Mostra solo al passaggio del mouse"
L["Show only friendly boss units that can be healed"] = "Mostra solo unità boss amichevoli che possono essere curate"
L["Show Overheal"] = "Mostra sovracura"
L["Show Overlay For"] = "Mostra la sovrapposizione per"
L["Show Overshield Glow"] = "Mostra bagliore di sovrascudo"
L["Show Party/Raid Side Menu"] = "Mostra menu laterale gruppo/incursione"
L["Show Pets"] = "Mostra famigli"
L["Show rested indicators when in a rested area (inn, city)."] = "Mostra indicatori di riposo quando sei in un’area di riposo (locanda, città)."
L["Show Shadow"] = "Mostra ombra"
L["Show Spell Name"] = "Mostra nome incantesimo"
L["Show Stacks"] = "Mostra accumuli"
L["Show Tank"] = "Mostra difensore"
L["Show Target Name"] = "Mostra nome bersaglio"
L["Show the animated ZZZ icon on the player frame."] = "Mostra l'icona animata ZZZ sul riquadro del giocatore."
L["Show the DF color picker when any addon opens a color picker."] = "Mostra il selettore colori DF quando qualsiasi addon apre un selettore colori."
L["Show Timer"] = "Mostra timer"
L["Show Untargeted Casts"] = "Mostra lanci non mirati"
L["Show When Missing"] = "Mostra quando mancante"
L["Show X Mark"] = "Mostra X"
L["Show:"] = "Mostra:"
L["Shows a border ring around the entire frame when a boss debuff is active."] = "Mostra un bordo attorno all’intero riquadro quando è attiva una penalità del boss."
L["Shows a colored border/glow when a dispellable debuff is present."] = "Mostra un bordo/alone colorato quando è presente una penalità dissolvibile."
L["Shows a glow at max health when absorb exceeds the clamp limit."] = "Mostra un bagliore alla salute massima quando l’assorbimento supera il limite di blocco."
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
L["Skip for now"] = "Salta per ora"
L["Skyfury (Shaman)"] = "Furia del Cielo (Sciamano)"
L["Smart Res:"] = "Res intelligente:"
L["Smart Resurrection"] = "Resurrezione intelligente"
L["Smooth Bar Animation"] = "Animazione fluida della barra"
L["Snap to Grid"] = "Aggancia alla griglia"
L["Snaps sizes and borders to exact pixels for crisp rendering."] = "Aggancia dimensioni e bordi ai pixel esatti per un rendering nitido."
L["Solid"] = "Solido"
L["Solid (BLEND)"] = "Solido (BLEND)"
L["Solid Border"] = "Bordo solido"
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
L["Sorted with Group"] = "Ordinato con il gruppo"
L["Sorting"] = "Ordinamento"
L["Sound"] = "Suono"
L["Sound Alert"] = "Avviso sonoro"
L["Sound Alerts"] = "Avvisi sonori"
L["Sound alerts only work when you are in a group."] = "Gli avvisi sonori funzionano solo quando sei in un gruppo."
L["Sound Channel"] = "Canale audio"
L["Sound Effects"] = "Effetti audio"
L["Sound file could not be played: %s"] = "Impossibile riprodurre il file audio: %s"
L["Source"] = "Origine"
L["Source Mode"] = "Modalità sorgente"
L["Spacing"] = "Spaziatura"
L["Spacing X"] = "Spaziatura X"
L["Spacing Y"] = "Spaziatura Y"
L["Spark"] = "Scintilla"
L["Spec Default"] = "Spec predefinita"
L["Spec:"] = "Spec:"
L["Specialization data not available."] = "Dati della specializzazione non disponibili."
L["Spell Name"] = "Nome incantesimo"
L["Spell:"] = "Incantesimo:"
L["Spells"] = "Incantesimi"
L["Spells flagged as important by Blizzard."] = "Incantesimi contrassegnati come importanti da Blizzard."
L["Split (Mine + Others)"] = "Dividi (io + altri)"
L["Square"] = "Quadrato"
L["Stack Anchor"] = "Ancoraggio degli accumuli"
L["Stack Count"] = "Contatore degli accumuli"
L["Stack Font"] = "Carattere degli accumuli"
L["Stack Minimum"] = "Soglia minima degli accumuli"
L["Stack Offset X"] = "Scostamento X degli accumuli"
L["Stack Offset Y"] = "Scostamento Y degli accumuli"
L["Stack Outline"] = "Contorno degli accumuli"
L["Stack Scale"] = "Scala degli accumuli"
L["Stack Text"] = "Testo degli accumuli"
L["Stack Text Color"] = "Colore del testo degli accumuli"
L["Standalone"] = "Autonomo"
L["Standard Buffs are also visible on frames."] = "Anche i benefici standard sono visibili nei riquadri."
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
L["Starts with"] = "Inizia con"
L["Starts with: matches any character whose name begins with this text."] = "Inizia con: corrisponde a qualsiasi personaggio il cui nome inizia con questo testo."
L["State Overrides"] = "Sostituzioni di stato"
L["Static"] = "Statico"
L["Static (No Reorder)"] = "Statico (nessun riordino)"
L["Status"] = "Stato"
L["Status Icon Text Settings"] = "Impostazioni testo icone di stato"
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
L["Style"] = "Stile"
L["Suffix"] = "Suffisso"
L["Summary"] = "Riepilogo"
L["Summary Step"] = "Passaggio riepilogo"
L["Summon"] = "Evoca"
L["Summon Icon"] = "Icona evocazione"
L["Switched to profile: %s"] = "Passato al profilo: %s"
L["Symbiotic Relationship"] = "Relazione simbiotica"
L["Sync"] = "Sincronizza"
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[Sincronizzare le impostazioni %s?

Questo copierà le impostazioni attuali di %s su %s e le manterrà sincronizzate]=]
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[Sincronizzare le impostazioni %s?

Questo copierà le impostazioni attuali di %s su %s e le manterrà sincronizzate]=]
L["Sync from WoW"] = "Sincronizza da WoW"
L["Sync with %s"] = "Sincr. con %s"
L["Sync: %s"] = "Sincronizzazione: %s"
L["Synced with %s"] = "Sincronizzato con %s"
L["Synced: %s"] = "Sincronizzato: %s"
L["Tank"] = "Difensore"
L["Tanking (Red)"] = "In difesa (rosso)"
L["Tanking Text"] = "Testo in difesa"
L["Tanks"] = "Difensori"
L["Target Marker Icon"] = "Icona indicatore bersaglio"
L["Target Name"] = "Nome bersaglio"
L["Target Name Class Color"] = "Colore classe nome bersaglio"
L["Target on cast"] = "Imposta come bersaglio al lancio"
L["Target Order"] = "Ordine bersaglio"
L["Target Type:"] = "Tipo di bersaglio:"
L["Target Unit"] = "Seleziona unità"
L["Target unit when click-casting"] = "Imposta come bersaglio l’unità durante il lancio al clic"
L["Targeted List"] = "Elenco mirato"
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
L["Test"] = "Prova"
L["Test Count"] = "Numero prove"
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
L["Text Elements"] = "Elementi di testo"
L["Text Format"] = "Formato del testo"
L["Text Group"] = "Gruppo di testo"
L["Text Groups"] = "Gruppi di testo"
L["Text Position"] = "Posizione testo"
L["Text Scale"] = "Scala del testo"
L["Texts"] = "Testi"
L["Texture"] = "Trama"
L["Texture & Colors"] = "Trama e colori"
L["The first image shows the overlay border active on a frame. The second shows the standard boss debuff icon only."] = "La prima immagine mostra il bordo di overlay attivo su un riquadro. La seconda mostra solo l’icona standard della penalità del boss."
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
L[ [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=] ] = [=[Il nuovo profilo modifica quali modalità riquadro sono attive. È richiesto un ricaricamento dell’interfaccia per applicare questa modifica.
 
Ricaricare ora?]=]
L["These defaults apply to all text elements that haven't been individually customized."] = "Questi valori predefiniti si applicano a tutti gli elementi di testo che non sono stati personalizzati singolarmente."
L["These settings apply when using 'Shadow' outline style. Use larger offsets for more dramatic shadows."] = "Queste impostazioni si applicano quando si utilizza lo stile di contorno ‘Ombra’. Usa scostamenti più grandi per ombre più marcate."
L["Thick Outline"] = "Contorno spesso"
L["Thickness"] = "Spessore"
L["This allows normal clicking on unit frames to select targets while traveling."] = "Questo permette il clic normale sui riquadri unità per selezionare i bersagli mentre viaggi."
L["This Battle.net friend could not be matched after an update. Remove this rule and add them again."] = "Questo amico di Battle.net non può più essere associato dopo un aggiornamento. Rimuovi questa regola e aggiungilo di nuovo."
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
L["This includes druid flight form, but not ground mounts."] = "Questo include la forma di volo del druido, ma non le cavalcature terrestri."
L["This is a curated list selected by Blizzard. Additional spells cannot be added as these are the only spells Blizzard has allowed. If more are permitted in the future, they will be added to this list."] = "Questo è un elenco curato selezionato da Blizzard. Non è possibile aggiungere altri incantesimi poiché questi sono gli unici consentiti da Blizzard. Se in futuro ne verranno permessi altri, saranno aggiunti a questo elenco."
L["This only changes who controls names on DandersFrames frames - you can change it later in Nicknames settings."] = "Questo cambia solo chi controlla i nomi sui riquadri di DandersFrames: puoi modificarlo in seguito nelle impostazioni Soprannomi."
L["this option"] = "questa opzione"
L["This overlay is rendered by Blizzard and has limited customisation. It is separate from the DandersFrames overlay above."] = "Questa sovrapposizione è renderizzata da Blizzard e ha personalizzazione limitata. È separata dalla sovrapposizione di DandersFrames sopra."
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[Questo profilo è stato creato per %s%s%s. 
Alcune assegnazioni potrebbero non essere compatibili con %s%s%s.]=]
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[Questo profilo è stato creato per %s%s%s. 
Alcune assegnazioni potrebbero non essere compatibili con %s%s%s.]=]
L["This setting differs from the global profile value. Click the reset button to revert."] = "Questa impostazione differisce dal valore del profilo globale. Fai clic sul pulsante di reimpostazione per ripristinare."
L["This setting is being overridden by the active auto layout profile. To change it, edit the profile in the Auto Layouts tab."] = "Questa impostazione è sovrascritta dal profilo di disposizioni automatiche attivo. Per modificarla, modifica il profilo nella scheda Disposizioni automatiche"
L["This step automatically shows a review of all the user's answers. It's always the last step."] = "Questo passaggio mostra automaticamente una revisione di tutte le risposte dell’utente. È sempre l’ultimo passaggio."
L["This warning will not appear again after confirming."] = "Questo avviso non apparirà più dopo la conferma."
L["This will clear all of your custom blacklist toggles."] = "Questo cancellerà tutti i tuoi interruttori personalizzati della lista nera."
L["Threat %"] = "Minaccia %"
L["Threat & Range"] = "Minaccia e portata"
L["Threat Colors"] = "Colori minaccia"
L["Threat on Current Target"] = "Minaccia sul bersaglio attuale"
L["Threshold Mode"] = "Modalità soglia"
L["Time Remaining"] = "Tempo rimanente"
L["Timing"] = "Temporizzazione"
L["Tint"] = "Tintura"
L["Tint Color"] = "Colore tinta"
L["Tint Entire Bar"] = "Colora l’intera barra"
L["Tint Opacity"] = "Opacità tinta"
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
L["Too many to show here."] = "Troppi per essere mostrati qui."
L["Tooltips"] = "Descrizioni"
L["Top"] = "Alto"
L["Top Edge"] = "Bordo superiore"
L["Top Left"] = "In alto a sinistra"
L["Top Right"] = "In alto a destra"
L["Top to Bottom"] = "Dall’alto verso il basso"
L["Total:"] = "Totale:"
L["Track Highest Duration"] = "Traccia durata più alta"
L["Track Lowest Duration"] = "Traccia durata più bassa"
L["Trigger"] = "Attivatore"
L["Trigger Mode"] = "Modalità attivatore"
L["TRIGGERED BY"] = "ATTIVATO DA"
L["Truncate Mode"] = "Modalità troncamento"
L["Truncation"] = "Troncamento"
L["Type"] = "Tipo"
L["Type /dfarena again to disable"] = "Digita di nuovo /dfarena per disattivarlo."
L["Type:"] = "Tipo:"
L["UI Scale:"] = "Scala IU:"
L["Unchecked categories are not logged at all. Disable noisy categories before reproducing a bug to keep the buffer focused."] = "Le categorie non selezionate non vengono registrate affatto. Disattiva le categorie rumorose prima di riprodurre un bug per mantenere il buffer concentrato."
L["Uninterruptible Color"] = "Colore non interrompibile"
L["Unit Frame"] = "Riquadro unità"
L["Unit Frame Sorting"] = "Ordinamento riquadri unità"
L["Unit Selection"] = "Selezione unità"
L["Units at or above this health percent are faded."] = "Le unità con salute pari o superiore a questa percentuale vengono attenuate."
L["Units Per Row"] = "Unità per riga"
L["Unknown"] = "Sconosciuto"
L["Unknown error"] = "Errore sconosciuto"
L["Unlock"] = "Sblocca"
L["Unlock Frames"] = "Sblocca riquadri"
L["Unnamed"] = "Senza nome"
L["Up"] = "Su"
L["Usage: /df clearoverride <key|prefix|all>  (see /df overrides for keys)"] = "Utilizzo: /df clearoverride <key|prefix|all>  (vedi /df overrides per le chiavi)"
L["Use"] = "Usa"
L["USE"] = "USA"
L["Use %s"] = "Usa %s"
L["Use %s nicknames"] = "Usa i soprannomi di %s"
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
L["Use FrameSort Addon"] = "Usa l’addon FrameSort"
L["Use Group-Based Layout"] = "Usa disposizione basata sui gruppi"
L["Use recommended defaults"] = "Usa le impostazioni consigliate predefinite"
L["Use Role Color"] = "Usa il colore del ruolo"
L["Use Seconds Instead of Percent"] = "Usa secondi invece di percentuale"
L["Use the + button above to add your first element."] = "Usa il pulsante + qui sopra per aggiungere il tuo primo elemento."
L["Uses a single border per frame. Highest priority wins."] = "Utilizza un solo bordo per riquadro. La priorità più alta ha la precedenza."
L["Uses cast tracking to identify spells WoW marks as secret. Only tracks your own casts."] = "Utilizza il tracciamento dei lanci per identificare le magie che WoW contrassegna come segrete. Tiene traccia solo dei tuoi lanci."
L["Uses party frame settings/position"] = "Utilizza le impostazioni/posizione dei riquadri del gruppo."
L["Using highest duration trigger"] = "Utilizzo dell’attivatore di durata più alta"
L["Using lowest duration trigger"] = "Utilizzo dell’attivatore di durata più bassa"
L["Using spec default"] = "Utilizzo del valore predefinito della specializzazione"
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
L["Warlock"] = "Stregone"
L["Warn About Untrackable Duplicates"] = "Avvisa in caso di duplicati non tracciabili"
L["Warnings + Errors"] = "Avvisi + Errori"
L["Warrior"] = "Guerriero"
L["Weight"] = "Peso"
L["What should '%s' do with this setting?"] = "Cosa dovrebbe fare '%s' con questa impostazione?"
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
L["When you enter matching content, the layout's overrides are applied on top of your global settings. If no layout matches, global settings are used as-is."] = "Quando inserisci contenuti corrispondenti, le sostituzioni della disposizione vengono applicate sopra le impostazioni globali. Se non corrisponde alcuna disposizione, vengono utilizzate le impostazioni globali così come sono."
L["Which audio channel alert sounds play on. Master keeps alerts audible even with Sound Effects or Music muted."] = "Il canale audio su cui vengono riprodotti i suoni degli avvisi. Principale mantiene gli avvisi udibili anche con Effetti audio o Musica disattivati."
L["Which aura data source would you like to use?"] = "Quale sorgente di dati delle aure desideri utilizzare?"
L["Which incoming heals the bar shows: all sources, only yours, or only from others."] = "Quali cure in arrivo mostra la barra: tutte le fonti, solo le tue o solo quelle degli altri."
L["While editing, each setting shows its override status:"] = "Durante la modifica, ogni impostazione mostra il proprio stato di sostituzione:"
L["While in a raid group you can only edit the active layout. Leave the raid group to edit other layouts."] = "Mentre sei in un gruppo incursione puoi modificare solo la disposizione attiva. Lascia il gruppo incursione per modificare altre disposizioni."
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
L["X Color"] = "Colore X"
L["X Mark"] = "Segno X"
L["X Position"] = "Posizione X"
L["X Size"] = "Dimensione X"
L["Y Position"] = "Posizione Y"
L["Yellow=high, Orange=highest, Red=tanking."] = "Giallo = alto, arancione = più alto, rosso = in difesa."
L["Yes"] = "Sì"
L["Yes, set it up"] = "Sì, configuralo"
L["You are not in a guild."] = "Non sei in una gilda."
L["Your nickname (broadcast)"] = "Il tuo soprannome (trasmissione)"
L["YOUR PROFILES"] = "I TUOI PROFILI"
L["Z to A"] = "Dalla Z alla A"
L["Zoom Icon"] = "Icona zoom"

