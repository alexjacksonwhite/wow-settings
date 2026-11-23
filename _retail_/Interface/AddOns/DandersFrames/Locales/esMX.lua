-- Populate DF_AllLocales["esMX"] so Core.lua's ADDON_LOADED handler
-- can apply this locale's translations as an overlay if the user's
-- languageOverride selects it. No AceLocale interaction here — the
-- overlay step happens once the SavedVariable is actually populated,
-- which is only guaranteed at ADDON_LOADED time (not file-scope).
DF_AllLocales = DF_AllLocales or {}
DF_AllLocales.esMX = {}
local L = DF_AllLocales.esMX
L["    Show Frame Glow"] = "Mostrar brillo del marco"
L["    Show ZZZ Icon"] = "Mostrar icono ZZZ"
L["— (shared across specs)"] = "— (compartido entre especializaciones)"
L["— click to edit"] = "- clic para editar"
L[" filter"] = "filtro"
L[" filters"] = "filtros"
L[" indicator"] = "indicador"
L[" indicators"] = " indicadores"
L["⚠ Note: Click-through icons will not show tooltips."] = "⚠ Nota: los iconos con clic a través no mostrarán descripciones emergentes."
L["' profile."] = "' perfil."
L[" then "] = "entonces "
L["\"%s\" will be overwritten."] = "\"%s\" será sobrescrito."
L["%"] = "%"
L["%d - %d players"] = "%d - %d jugadores"
--[[Translation missing --]]
--[[ L["%d bindings"] = "%d bindings"--]] 
L["%d binds"] = "%d atajos"
L["%d blacklisted"] = "%d en lista negra"
--[[Translation missing --]]
--[[ L["%d changed from default"] = "%d changed from default"--]] 
--[[Translation missing --]]
--[[ L["%d custom"] = "%d custom"--]] 
L["%d filters"] = "%d filtros"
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
L["%d of %d IDs"] = "%d de %d identificadores"
--[[Translation missing --]]
--[[ L["%d of %d on"] = "%d of %d on"--]] 
--[[Translation missing --]]
--[[ L["%d of %d parts linked"] = "%d of %d parts linked"--]] 
--[[Translation missing --]]
--[[ L["%d of %d spells"] = "%d of %d spells"--]] 
L["%d of %d tracked"] = "%d de %d rastreados"
L["%d overridden"] = "%d sobrescritos"
L["%d override"] = "%d sobrescritura"
L["%d overrides"] = "%d sobrescrituras"
L["%d players"] = "%d jugadores"
L["%d received"] = "%d recibidos"
L["%d rules"] = "%d reglas"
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
L["%d spells"] = "%d hechizos"
--[[Translation missing --]]
--[[ L["%d spells, from your Triggers"] = "%d spells, from your Triggers"--]] 
--[[Translation missing --]]
--[[ L["%d texture files couldn't be found, so a stock texture is shown instead. Reinstall or re-enable the addon that provides them."] = "%d texture files couldn't be found, so a stock texture is shown instead. Reinstall or re-enable the addon that provides them."--]] 
L["%d%% and above"] = "%d%% o más"
L["%d-%d players"] = "%d-%d jugadores"
L["%d-%d%%"] = "%d-%d%%"
L["%d-%ds"] = "%d-%ds"
L["%ds and above"] = "%ds o más"
--[[Translation missing --]]
--[[ L["%s - %s half"] = "%s - %s half"--]] 
--[[Translation missing --]]
--[[ L["%s - %s quarter"] = "%s - %s quarter"--]] 
--[[Translation missing --]]
--[[ L["%s - Full ring"] = "%s - Full ring"--]] 
L["%s - Position"] = "%s - Posición"
L["%s (%s only)"] = "%s (solamente %s)"
L["%s (%s)"] = "%s (%s)"
L["%s (Copy)"] = "%s (Copia)"
L["%s (currently %s)"] = "%s (actualmente %s)"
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

Editing a filter changes it everywhere it is used.]=] ] = [=[%s son listas de auras. Las creas en esta página; en cada visualización eliges las que quieres en su propia página:

%s
%s
%s — dentro de un grupo de filtros

%s funcionan de forma diferente: esas categorías son de Blizzard, son fijas y se seleccionan en la página Barra de perjuicios. Los grupos de perjuicios del Diseñador de auras usan las mismas categorías.

Editar un filtro lo cambia en todos los lugares donde se utiliza.]=]
L[ [=[%s are lists of auras. You build them on this page; each display then picks the ones it wants, on its own page:

%s
%s
%s — inside a filter group

%s work differently: those categories are Blizzard's, they are fixed, and you pick them on the Debuff Bar page. Aura Designer debuff groups use the same categories.

Editing a filter changes it everywhere it is used.]=] ] = [=[%s son listas de auras. Las creas en esta página; en cada visualización eliges las que quieres en su propia página: 

%s
%s
%s — dentro de un grupo de filtros 

%s funcionan de forma diferente: esas categorías son de Blizzard, son fijas y se seleccionan en la página Barra de perjuicios. Los grupos de perjuicios del Diseñador de auras usan las mismas categorías. 

Editar un filtro lo cambia en todos los lugares donde se utiliza.]=]
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = [=[%s detectado.

¿Qué addon de lanzamiento por clic quieres usar?]=]
L[ [=[%s detected.

Which click-casting addon would you like to use?]=] ] = [=[%s detectado.

¿Qué addon de lanzamiento por clic quieres usar?]=]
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
L["%s or %s"] = "%s o %s"
--[[Translation missing --]]
--[[ L["%s reset to defaults in profile %s."] = "%s reset to defaults in profile %s."--]] 
L["%s settings reset to defaults."] = "La configuración de %s se ha restablecido a los valores predeterminados."
--[[Translation missing --]]
--[[ L["%s shown"] = "%s shown"--]] 
--[[Translation missing --]]
--[[ L["%s style: %s"] = "%s style: %s"--]] 
--[[Translation missing --]]
--[[ L["%s: %s position"] = "%s: %s position"--]] 
--[[Translation missing --]]
--[[ L["%s: %s size & style"] = "%s: %s size & style"--]] 
L["%sGlobal: 80%s %s— Setting matches global, no override stored%s"] = "%sGlobal: 80%s %s— El ajuste coincide con el valor global, no hay sobrescritura guardada%s"
L["%sModified%s %s— Setting differs from global. Click%s %sreset%s %sto revert.%s"] = "%sModificado%s %s— El ajuste difiere del valor global. Haz clic en%s %srestablecer%s %spara revertir.%s"
--[[Translation missing --]]
--[[ L["%s's settings for every linked part are copied to %s now."] = "%s's settings for every linked part are copied to %s now."--]] 
L["(%d found)"] = "(%d encontrados)"
L["(click header to edit)"] = "(haz clic en el encabezado para editar)"
L["(Empty)"] = "(vacío)"
L["(Global: %s)"] = "(Global: %s)"
L["(missing)"] = "(faltante)"
L["(none)"] = "(ninguno)"
L["(offline)"] = "(desconectado)"
L["(skipped)"] = "(omitido)"
L["..."] = "..."
L[ [=['?

This will copy your current settings, then apply the selected import categories on top.]=] ] = [=['?

Esto copiará tu configuración actual y después aplicará encima las categorías de importación seleccionadas.]=]
L[ [=['?

This will copy your current settings, then apply the selected import categories on top.]=] ] = [=['? 

Esto copiará tu configuración actual y después aplicará encima las categorías de importación seleccionadas.]=]
L["[Char]"] = "[Personaje]"
L["[Cus]"] = "[Personalizada]"
L["[Gen]"] = "[General]"
L["[Linked]"] = "[Vinculado]"
L["[Override]"] = "[Sobrescrito]"
L["[Party]"] = "[Grupo]"
L["[Raid]"] = "[Banda]"
L["[Unassigned]"] = "[Sin asignar]"
L["+ Add"] = "+ Agregar"
L["+ Add aura"] = "+ Agregar aura"
L["+ Add Indicator"] = "+ Agregar indicador"
L["+ Add Layout"] = "+ Agregar diseño"
L["+ Add Option"] = "+ Agregar opción"
L["+ Add Step"] = "+ Agregar paso"
L["+ Add Trigger"] = "+ Agregar disparador"
L["+ Create Group"] = "+ Crear grupo"
L["+ Drop Item"] = "+ Soltar objeto"
L["+ Import Filter"] = "+ Importar filtro"
L["+ New"] = "+ Nuevo"
L["+ New Buff Filter"] = "+ Nuevo filtro de beneficios"
L["+ New Wizard"] = "+ Nuevo asistente"
L["+%d triggers"] = "+%d disparadores"
L[ [=[• Having trouble seeing certain buffs or debuffs?
• This wizard helps you pick the right aura settings]=] ] = [=[• ¿Tienes problemas al visualizar algunos beneficios o perjuicios?
• Este asistente te ayudará a escoger las opciones correctas de auras]=]
L[ [=[• Having trouble seeing certain buffs or debuffs?
• This wizard helps you pick the right aura settings]=] ] = [=[• ¿Tienes problemas al visualizar algunos beneficios o perjuicios?
• Este asistente te ayudará a escoger las opciones correctas de auras]=]
L[ [=[• Name Text
• Health Text
• Status Text (Dead/Offline)
• Buff Stack & Duration
• Debuff Stack & Duration
• Pet Frame Text
• Targeted Spell Duration
• Defensive Icon Duration
• Status Icon Text (Res, Summon, etc.)
• Group Labels (Raid)]=] ] = [=[• Texto del nombre
• Texto de salud
• Texto de estado (muerto/desconectado)
• Acumulación y duración de beneficios
• Acumulación y duración de perjuicios
• Texto del marco de mascota
• Duración de hechizo dirigido
• Duración del icono defensivo
• Texto del icono de estado (resurrección, invocación, etc.)
• Etiquetas de grupo (banda)]=]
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
• Pinned Frames]=] ] = [=[• Texto del nombre
• Texto de salud
• Texto de estado (Muerto/Desconectado)
• Acumulación y duración de beneficios
• Acumulación y duración de perjuicios
• Texto del marco de mascota
• Duración de hechizo dirigido
• Duración del icono defensivo
• Texto del icono de estado (Resurrección, Invocación, etc.)
• Etiquetas de grupo (banda)
• Lista de dirigidos
• Dirigidos hacia ti
• Indicadores del diseñador de auras
• Marcos fijados]=]
L[ [=[• Name Text
• Health Text
• Status Text (Dead/Offline)
• Buff Stack & Duration
• Debuff Stack & Duration
• Pet Frame Text
• Targeted Spell Duration
• Defensive Icon Duration
• Status Icon Text (Res, Summon, etc.)
• Group Labels (Raid)]=] ] = [=[• Texto del nombre
• Texto de salud
• Texto de estado (muerto/desconectado)
• Acumulación y duración de beneficios
• Acumulación y duración de perjuicios
• Texto del marco de mascota
• Duración de hechizo dirigido
• Duración del icono defensivo
• Texto del icono de estado (resurrección, invocación, etc.)
• Etiquetas de grupo (banda)]=]
L[ [=[• Recommended defaults work well for most players
• Manual lets you fine-tune every filter option]=] ] = [=[• Los valores predeterminados recomendados funcionan bien para la mayoría de los jugadores
• Manual te permite ajustar con precisión todas las opciones de filtro]=]
L[ [=[• Recommended defaults work well for most players
• Manual lets you fine-tune every filter option]=] ] = [=[• Los valores predeterminados recomendados funcionan bien para la mayoría de los jugadores
• Manual te permite ajustar con precisión todas las opciones de filtro]=]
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
• Pinned Frames]=] ] = [=[• Diseñador de textos (nombre, salud, estado y texto personalizado)
• Acumulación y duración de beneficios
• Acumulación y duración de perjuicios
• Texto del marco de mascota
• Duración de hechizos dirigidos
• Duración de iconos defensivos
• Texto de todos los iconos (resurrección, invocación, etc.)
• Etiquetas de grupo (banda)
• Lista de dirigidos
• Hechizos dirigidos hacia ti
• Indicadores del diseñador de auras
• Marcos fijados]=]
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
• Pinned Frames]=] ] = [=[• Diseñador de textos (nombre, salud, estado y texto personalizado)
• Acumulación y duración de beneficios
• Acumulación y duración de perjuicios
• Texto del marco de mascota
• Duración de hechizos dirigidos
• Duración de iconos defensivos
• Texto de todos los iconos (resurrección, invocación, etc.)
• Etiquetas de grupo (banda)
• Lista de dirigidos
• Hechizos dirigidos hacia ti
• Indicadores del diseñador de auras
• Marcos fijados]=]
L["0=Auto, Higher=On top of more elements"] = "0=Automático, Mayor=Encima de más elementos"
L["1"] = "1"
L["1 = High"] = "1 = Alto"
L["1 filter"] = "1 filtro"
L["1 received"] = "1 recibido"
L["1 rule"] = "1 regla"
L["1. Open ElvUI config with %s/ec%s"] = "1. Abre la configuración de ElvUI con %s/ec%s"
L["10 = Low"] = "10 = Bajo"
L["12.1 AuraContainer factory (build, filters, capability gate)"] = "Constructor AuraContainer de 12.1 (construcción, filtros, control de capacidades)"
L["2. Go to %sUnitFrames%s (left sidebar)"] = "2. Ve a %sMarco de unidad%s (barra lateral izquierda)"
L["20 (Fixed)"] = "20 (Fijo)"
L["20 players (fixed)"] = "20 jugadores (fijo)"
L["25 icons from Google Material Symbols (Apache 2.0)"] = "25 iconos de Google Material Symbols (Apache 2.0)"
--[[Translation missing --]]
--[[ L["2D Portrait"] = "2D Portrait"--]] 
L["3. Click %sGeneral%s at the top"] = "3. Haz clic en %sGeneral%s en la parte superior"
--[[Translation missing --]]
--[[ L["3D Model"] = "3D Model"--]] 
--[[Translation missing --]]
--[[ L["3D Portrait"] = "3D Portrait"--]] 
--[[Translation missing --]]
--[[ L["3D Rotation"] = "3D Rotation"--]] 
--[[Translation missing --]]
--[[ L["3D Zoom"] = "3D Zoom"--]] 
L["4. Scroll down to %sDisabled Blizzard Frames%s"] = "4. Desplázate hacia abajo hasta %sMarcos de Blizzard Desactivados%s"
L["5. Under %sGroup Units%s, uncheck %sParty%s and %sRaid%s"] = "5. Bajo %sUnidades de Grupo%s, desmarca %sGrupo%s y %sBanda%s"
L["6. Click the reload button when prompted"] = "6. Haz clic en el botón de recargar cuando se te indique."
L["A bar that drains as it expires"] = "Una barra que se vacía a medida que va expirando"
L["A condition group is empty and is being ignored."] = "Un grupo de condiciones está vacío y se ignorará."
--[[Translation missing --]]
--[[ L["a debuff shows if it fits any ticked Show row."] = "a debuff shows if it fits any ticked Show row."--]] 
L[ [=[A few things to know:

- Party only — raid frames aren't supported.

- If two members share the same class, role, race and sex, they can't be told apart and won't show an icon (you'll be warned by name).

- This relies on Blizzard behaviour that isn't officially supported. Blizzard could change it at any time — if they do, the feature simply stops working and there's no fix. There's no guarantee it stays.]=] ] = [=[Algunas cosas que debes saber:
- Solo en grupo — los marcos de banda no son compatibles.

- Si dos miembros comparten la misma clase, función, raza y sexo, no podrán distinguirse y no mostrarán icono (se te avisará por nombre).

- Esto depende de un comportamiento de Blizzard que no está oficialmente soportado. Blizzard puede cambiarlo en cualquier momento — si lo hacen, la función simplemente dejará de funcionar y no habrá solución. No hay garantía de que permanezca.]=]
--[[Translation missing --]]
--[[ L["A filter cannot drive this effect."] = "A filter cannot drive this effect."--]] 
--[[Translation missing --]]
--[[ L["A frame links to one other frame, so this replaces their current links."] = "A frame links to one other frame, so this replaces their current links."--]] 
L["A layout with this name already exists in %s"] = "Un diseño con este nombre ya existe en %s"
L["A newer version is available (%s). Get it on CurseForge."] = "Una nueva versión está disponible (%s). Ve a obtenerla de CurseForge."
L["A page in this category has an overridden setting."] = "Una página de esta categoría tiene un ajuste sobrescrito."
--[[Translation missing --]]
--[[ L["A page in this category has settings the layout changes."] = "A page in this category has settings the layout changes."--]] 
--[[Translation missing --]]
--[[ L["A paladin is reminded about their own blessing, so several paladins each cover everyone. If you don't know the chosen blessing, Kings is used."] = "A paladin is reminded about their own blessing, so several paladins each cover everyone. If you don't know the chosen blessing, Kings is used."--]] 
L["a placed indicator to remove it from the frame"] = "en un indicador colocado para eliminarlo del marco."
L["a placed indicator to reposition it on the frame"] = "un indicador colocado para reposicionarlo en el marco"
--[[Translation missing --]]
--[[ L["A portrait on one frame's left sits on the other frame's right. Buffs growing right grow left. Up and down never flip, and shadows keep their direction."] = "A portrait on one frame's left sits on the other frame's right. Buffs growing right grow left. Up and down never flip, and shadows keep their direction."--]] 
L["A profile with this name already exists"] = "Un perfil con este nombre ya existe"
L["A resurrection is being cast on this player."] = "Se está lanzando una resurrección sobre este jugador."
--[[Translation missing --]]
--[[ L["A ring can't place these at the end of the health fill. Shields and heal prediction fill back from the far end, heal absorbs from the start. Turn one off here if it has its own ring."] = "A ring can't place these at the end of the health fill. Shields and heal prediction fill back from the far end, heal absorbs from the start. Turn one off here if it has its own ring."--]] 
--[[Translation missing --]]
--[[ L["A ring holds at most %d bars."] = "A ring holds at most %d bars."--]] 
L["A row of icons that arranges itself as auras come and go."] = "Una fila de iconos que se organiza automáticamente a medida que aparecen y desaparecen las auras."
L["A short guide to filters and the displays that use them."] = "Una breve guía sobre los filtros y las visualizaciones que los utilizan."
L["A small coloured square"] = "Un pequeño cuadrado coloreado"
L["A small marker on the corner of the icon. It survives being shrunk better than a colour change, and it does not compete with the dispel border."] = "Un pequeño marcador en la esquina del icono. Se conserva mejor al reducirse que un cambio de color y no compite con el borde de disipación."
L["A to Z"] = "A a la Z"
--[[Translation missing --]]
--[[ L["A UI reload is needed"] = "A UI reload is needed"--]] 
L[ [=[A WoW API change prevents addons from detecting which party or raid member an enemy is targeting. Group-frame Targeted Spells can no longer function and has been disabled.

The Personal Targeted Spells display still works and will warn you about casts targeting you.]=] ] = [=[Un cambio en la API de WoW impide que los addons detecten a qué miembro del grupo o banda está apuntando un enemigo. Los hechizos dirigidos en marcos de grupo ya no pueden funcionar y han sido desactivados.

La visualización de hechizos dirigidos hacia ti sigue funcionando y te avisará sobre lanzamientos que te tengan como objetivo.]=]
L["Abbreviate"] = "Abreviar"
L["Abbreviate (K/M)"] = "Abreviar (K/M)"
L["Above Health Bar"] = "Encima de la barra de salud"
L["Above Owner"] = "Encima del dueño"
L["Above Party"] = "Encima del grupo"
L["Above Raid"] = "Encima de la banda"
L["Absorb Amount"] = "Cantidad de absorción"
L["Absorb Shield"] = "Escudo de absorción"
L["Absorbs"] = "Absorciones"
L["Accept from"] = "Aceptar de"
L["Accepted Text"] = "Texto de aceptado"
L["Actions"] = "Acciones"
L["active"] = "activo"
L["Active"] = "Activo"
L["Active Bindings"] = "Atajos activos"
L["Active Bindings (%d)"] = "Atajos activos (%d)"
L["ACTIVE INDICATORS"] = "INDICADORES ACTIVOS"
L["Active:"] = "Activo:"
L["Actually, disable it"] = "En realidad, desactívalo"
L["Add"] = "Agregar"
L["Add #showtooltip"] = "Agregar #showtooltip"
L["Add /stopcasting"] = "Agregar /stopcasting"
L["ADD A DEBUFF GROUP"] = "AGREGAR UN GRUPO DE PERJUICIOS"
L["ADD A LAYOUT GROUP"] = "AGREGAR UN GRUPO DE DISEÑO"
L["Add a nickname"] = "Agregar un apodo"
L["ADD AN INDICATOR"] = "AGREGAR UN INDICADOR"
L["Add aura"] = "Agregar aura"
--[[Translation missing --]]
--[[ L["Add Bar"] = "Add Bar"--]] 
L["Add Color Stop"] = "Agregar punto de color"
L["Add Filter"] = "Agregar filtro"
L["Add from"] = "Agregar desde"
--[[Translation missing --]]
--[[ L["Add from a Filter"] = "Add from a Filter"--]] 
--[[Translation missing --]]
--[[ L["Add from a Spell"] = "Add from a Spell"--]] 
L["Add from Database"] = "Agregar desde BD"
L["Add from:"] = "Agregar desde:"
L["Add Group"] = "Agregar grupo"
--[[Translation missing --]]
--[[ L["Add Indicator"] = "Add Indicator"--]] 
L["Add Item"] = "Agregar elemento"
L["Add Layout"] = "Agregar diseño"
L["Add New Binding"] = "Agregar atajo nuevo"
L["Add Nickname"] = "Agregar apodo"
L["Add Offline Player"] = "Agregar jugador desconectado"
L[ [=[Add players from the roster
or use quick add buttons]=] ] = [=[Agrega jugadores desde
la lista o usa los botones
de adición rápida.]=]
L[ [=[Add players from the roster
or use quick add buttons]=] ] = [=[Agrega jugadores desde
la lista o usa los botones
de adición rápida.]=]
--[[Translation missing --]]
--[[ L["Add players here to watch only them."] = "Add players here to watch only them."--]] 
--[[Translation missing --]]
--[[ L["Add Ring"] = "Add Ring"--]] 
L["Add Text Element"] = "Agregar elemento de texto"
--[[Translation missing --]]
--[[ L["Add to my frames"] = "Add to my frames"--]] 
L["Add Trigger"] = "Agregar disparador"
L["Added"] = "Agregado"
L["Added #%d as an unknown spell ID — name and icon will show if the ID is valid."] = "Agregado #%d como ID de hechizo no conocido — si es válido se mostrará nombre e icono."
L["Added %s."] = "Agregado %s."
--[[Translation missing --]]
--[[ L["Additional Filters"] = "Additional Filters"--]] 
L["Additive (ADD)"] = "Aditivo (SUMAR)"
L["Addon Language"] = "Idioma del addon"
L["Addon nicknames conflict"] = "Conflicto de addons de apodos"
L["Adjust For Frame Border"] = "Ajustar al borde del marco"
L["ADVANCED"] = "AVANZADO"
L["Advanced"] = "Avanzado"
--[[Translation missing --]]
--[[ L["Advanced: stack up to two more textures on this bar. Unticking restores the plain bar and keeps these settings."] = "Advanced: stack up to two more textures on this bar. Unticking restores the plain bar and keeps these settings."--]] 
L["Affected Elements"] = "Elementos afectados"
L["AFK"] = "AUS"
L["AFK Icon"] = "Icono de AUS"
L["Aggro"] = "Amenaza"
L["AGGRO"] = "AMENAZA"
L["Aggro Flag"] = "Indicador de amenaza"
L["Aggro Highlight"] = "Resaltar amenaza"
L["Aggro Settings"] = "Configuración de amenaza"
L["Alert Below (%)"] = "Alertar por debajo de (%)"
L["Alert Below (seconds)"] = "Alertar por debajo de (segundos)"
L["Alert if anyone is missing the buff"] = "Alerta si a alguien le falta un beneficio"
L["Alert only if nobody has the buff"] = "Alertar solo si nadie tiene el beneficio"
L["Alert Text"] = "Texto de alerta"
L["Alert When Expiring"] = "Alertar cuando vaya a expirar"
L["Alignment"] = "Alineación"
L["All"] = "Todos"
L["All %s movers are turned off under DandersFrames in /mover config."] = "Todos los elementos móviles de %s se desactivan en DandersFrames en /mover config."
L["ALL (AND)"] = "TODOS (AND)"
--[[Translation missing --]]
--[[ L["All Addons"] = "All Addons"--]] 
--[[Translation missing --]]
--[[ L["All bindings, custom macros and saved consumables in the profile, and its options"] = "All bindings, custom macros and saved consumables in the profile, and its options"--]] 
L["All buffs"] = "Todos los beneficios"
L["All Buffs"] = "Todos los beneficios"
L["All Categories"] = "Todas las categorías"
L["All Classes"] = "Todas las clases"
--[[Translation missing --]]
--[[ L["All Content"] = "All Content"--]] 
L["All Debuffs"] = "Todos los perjuicios"
L["All Dispellable"] = "Todos los disipables"
L["All Frames"] = "Todos los marcos"
L["All Frames lifts every unit frame while the mouse is on any of them, so the whole group is readable and clickable."] = "Todos los marcos resalta todos los marcos de unidad mientras el mouse esté sobre cualquiera de ellos, para que todo el grupo sea legible y se pueda hacer clic en él."
--[[Translation missing --]]
--[[ L["All good. Nothing needs your attention."] = "All good. Nothing needs your attention."--]] 
L["All Incoming"] = "Toda la sanación entrante"
L["All macros already imported."] = "Todas las macros ya se han importado."
L["All nicknames"] = "Todos los apodos"
--[[Translation missing --]]
--[[ L["All party and raid frame settings, including positions, pinned frames, auto layouts and synced sections"] = "All party and raid frame settings, including positions, pinned frames, auto layouts and synced sections"--]] 
L["All players in a unified grid. Sorting applies raid-wide."] = "Todos los jugadores en una cuadrícula unificada. Ordenar aplica a toda la banda."
--[[Translation missing --]]
--[[ L["All Spells"] = "All Spells"--]] 
L["ALL triggers must be active"] = "TODOS los disparadores deben estar activos"
--[[Translation missing --]]
--[[ L["All unit frame settings and positions, including the Unit Frames Settings page"] = "All unit frame settings and positions, including the Unit Frames Settings page"--]] 
L["Alpha"] = "Opacidad"
L["Alphabetical"] = "Alfabéticamente"
L["Alphabetical (within class/role)"] = "Alfabéticamente (dentro de clase/función)"
L["Already added."] = "Ya añadido."
--[[Translation missing --]]
--[[ L["Already added. Remove it from the list below to change it."] = "Already added. Remove it from the list below to change it."--]] 
L["Already in this filter."] = "Ya está en este filtro."
L["Already tracked in Any Buff."] = "Ya se está rastreando en Cualquier beneficio."
L["Already tracked in My Buffs."] = "Ya se está rastreando en Mis beneficios."
--[[Translation missing --]]
--[[ L["Also checked with auto-detect on, for the buffs your class can cast."] = "Also checked with auto-detect on, for the buffs your class can cast."--]] 
L["Also make this unit your target when you click-cast on it. Overrides the global 'Target unit when click-casting' setting."] = "También convierte esta unidad en objetivo cuando se realiza un lanzamiento con clic sobre ella. Sobrescribe el ajuste global 'Seleccionar unidad al lanzar con clic'."
L["Also used by: %s"] = "También utilizado por: %s"
L["Always"] = "Siempre"
L["Always First"] = "Siempre primero"
L["Always Green"] = "Siempre verde"
L["Always Last"] = "Siempre último"
--[[Translation missing --]]
--[[ L["Always separate"] = "Always separate"--]] 
L["Ambience"] = "Entorno"
L["An icon, square or bar, wherever you put it"] = "Un icono, cuadrado o barra, dondequiera que lo coloques"
L["an indicator on the frame to expand its settings"] = "en un indicador en el marco para expandir sus configuraciones"
L["Anchor"] = "Anclaje"
L["Anchor Point"] = "Punto de anclaje"
L["Anchor Position"] = "Posición del anclaje"
L["Anchor To"] = "Anclar a"
L["Anchor To Frames"] = "Anclar a los marcos"
L["Anchor To Party Frames"] = "Anclar a los marcos de grupo"
L["Anchor To Raid Frames"] = "Anclar a los marcos de banda"
L["AND"] = "Y"
L["and"] = "y"
L["Angle  <name>"] = "Corchetes angulares  <nombre>"
--[[Translation missing --]]
--[[ L["Animate"] = "Animate"--]] 
L["Animate Health"] = "Animar salud"
L["Animate Targeted List"] = "Animar lista de dirigidos"
L["Animated Border"] = "Borde animado"
--[[Translation missing --]]
--[[ L["Animation Blend Mode"] = "Animation Blend Mode"--]] 
L["Animation Color"] = "Color de la animación"
L["Animation Colour"] = "Color de la animación"
L["Animation Frequency"] = "Frecuencia de la animación"
L["Animation Inset"] = "Margen de la animación"
L["Animation Length"] = "Duración de la animación"
L["Animation Offset X"] = "Desplazamiento X de la animación"
L["Animation Offset Y"] = "Desplazamiento Y de la animación"
L["Animation Particles"] = "Partículas de la animación"
L["Animation Scale"] = "Escala de la animación"
L["Animation Thickness"] = "Grosor de animación"
L["Animations run per-border and may impact FPS in larger raids. Use sparingly on high-priority alerts."] = "Las animaciones se ejecutan por cada borde y pueden afectar a las imágenes por segundo en bandas grandes. Úsalas con moderación en alertas de alta prioridad."
--[[Translation missing --]]
--[[ L["Another effect"] = "Another effect"--]] 
--[[Translation missing --]]
--[[ L["Any"] = "Any"--]] 
L["ANY (OR)"] = "CUALQUIERA (OR)"
L["Any Buff"] = "Cualquier beneficio"
L["Any buff in the spell database, from any caster — including your own."] = "Cualquier beneficio de la base de datos de hechizos, de cualquier taumaturgo, incluidos los tuyos."
L["Any debuff that can be dispelled, regardless of whether you can dispel it."] = "Cualquier perjuicio que pueda ser disipado, independientemente de si puedes disiparlo."
--[[Translation missing --]]
--[[ L["any debuff with a dispel type."] = "any debuff with a dispel type."--]] 
L["Any Dispel Type"] = "Cualquier tipo de disipación"
--[[Translation missing --]]
--[[ L["Any look, driven by one spell"] = "Any look, driven by one spell"--]] 
L["Any Target"] = "Cualquier objetivo"
L["ANY trigger activates the effect"] = "CUALQUIER disparador activa este efecto"
L["Appearance"] = "Apariencia"
L["Apply"] = "Aplicar"
L["Apply to"] = "Aplicar a"
L["Apply to All"] = "Aplicar a todo"
L["Apply to Frames:"] = "Aplicar a los marcos:"
L["Arcane Intellect (Mage)"] = "Intelecto arcano (Mago)"
L["are independent of Aura Filters."] = "son independientes de los filtros de aura."
L["are secret-tracked"] = "son rastreados en secreto"
L["Are you sure?"] = "¿Estás seguro?"
L["Arena"] = "Arena"
L["Arena header will show using raid1-5 unit IDs"] = "El encabezado de arena se mostrará usando los identificadores de unidad de banda 1 a 5"
L["Arena mode %sDISABLED%s"] = "Modo arena %sDESACTIVADO%s"
L["Arena mode %sENABLED%s for testing"] = "Modo arena %sACTIVADO%s para pruebas"
L["Arrange Groups In"] = "Organizar los grupos en"
L["Arrange In"] = "Organizar en"
L["Arrange Players In"] = "Organizar los jugadores en"
--[[Translation missing --]]
--[[ L["Arrangement"] = "Arrangement"--]] 
L["Assist"] = "Ayudar"
L["Assist Text"] = "Texto de ayudante"
L["Asterisk  name*"] = "Asterisco  nombre*"
L["At least one spell ID must stay ticked. Untick the spell itself to stop tracking it."] = "Debe quedar seleccionado al menos un identificador de hechizo. Deselecciona el propio hechizo para dejar de rastrearlo."
--[[Translation missing --]]
--[[ L["At most %d rings."] = "At most %d rings."--]] 
L["Attach the handle to the container, the first visible unit, or the last visible unit."] = "Fija el control de arrastre al contenedor, a la primera unidad visible o a la última unidad visible."
L["Attach To"] = "Fijar a"
--[[Translation missing --]]
--[[ L["Attached"] = "Attached"--]] 
--[[Translation missing --]]
--[[ L["Attached (into health)"] = "Attached (into health)"--]] 
--[[Translation missing --]]
--[[ L["Attached (overflows)"] = "Attached (overflows)"--]] 
--[[Translation missing --]]
--[[ L["Attached (wraps back)"] = "Attached (wraps back)"--]] 
L["Attached + Overflow"] = "Fijado + desbordamiento"
L["Attached puts each pet beside its owner's frame, so you read them together. Separate Pet Group collects every pet into one block you can place anywhere. The rest of this page changes to match your choice."] = "Fijado coloca cada mascota junto al marco de su dueño, para que puedas verlos juntos. Grupo de mascotas separado reúne todas las mascotas en un bloque que puedes colocar donde quieras. El resto de esta página cambia según tu elección."
L["Attached to Health"] = "Fijado a la salud"
L["Attached to Owner"] = "Fijado al dueño"
L["Attack Ping"] = "Marca de ataque"
L["Aura Blacklist"] = "Lista negra de auras"
L["Aura Blacklist reset to defaults."] = "La lista negra de auras se ha restablecido a los valores predeterminados."
--[[Translation missing --]]
--[[ L["Aura Colors"] = "Aura Colors"--]] 
L["Aura Data Source"] = "Origen de datos de auras"
L["Aura Designer"] = "Diseñador de auras"
L["Aura Designer (incl. sounds)"] = "Diseñador de auras (incl. sonidos)"
L["Aura Designer Alpha"] = "Opacidad del diseñador de auras"
L["Aura Designer filter groups and effects can use any of these filters."] = "Los grupos de filtros y efectos del diseñador de auras pueden usar cualquiera de estos filtros."
L["Aura Designer is active alongside Buffs."] = "El diseñador de auras está activado junto a los beneficios."
L["Aura Designer is disabled"] = "El diseñador de auras está desactivado"
L["Aura Designer Preset"] = "Preajuste del diseñador de auras"
--[[Translation missing --]]
--[[ L["Aura Designer settings in this import came from a different version of the game and were reset, because spell IDs differ between versions."] = "Aura Designer settings in this import came from a different version of the game and were reset, because spell IDs differ between versions."--]] 
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = [=[El diseñador de auras es compatible con las especializaciones de sanación y el Evocador Aumento.

Puedes seleccionar manualmente una especialización usando el menú desplegable de arriba para configurar los indicadores con antelación.]=]
L[ [=[Aura Designer supports healer specs and Augmentation Evoker.

You can manually select a spec using the dropdown above to configure indicators in advance.]=] ] = [=[El diseñador de auras es compatible con las especializaciones de sanación y el Evocador Aumento.

Puedes seleccionar manualmente una especialización usando el menú desplegable de arriba para configurar los indicadores con antelación.]=]
L["Aura Designer Template"] = "Plantilla del diseñador de auras"
L["Aura Designer Tooltips"] = "Descrip. emergentes del diseñador de auras"
L["Aura Duration Update Rate"] = "Frecuencia de actualización de duración de auras"
L["Aura Filter Setup"] = "Configuración de filtros de auras"
L["Aura Filters"] = "Filtros de auras"
L["Aura Filters only affect the"] = "Los filtros de aura solo afectan a"
--[[Translation missing --]]
--[[ L["Aura icons can't play the intro flash, so the effect always starts on its loop. Only the frame-level border can show the intro."] = "Aura icons can't play the intro flash, so the effect always starts on its loop. Only the frame-level border can show the intro."--]] 
L["Aura row drivers: rebuild vs tuning vs style, retargets"] = "Controladores de filas de auras: reconstrucción frente a ajuste y estilo, cambio de objetivo"
L["Auras"] = "Auras"
L["Auras Alpha"] = "Opacidad de auras"
L["Auras displayed in the"] = "Las auras mostradas en"
--[[Translation missing --]]
--[[ L["Auto"] = "Auto"--]] 
L["Auto (%s)"] = "Automático (%s)"
L["Auto (detect class)"] = "Automático (detectar clase)"
L["Auto (detect spec)"] = "Automático (detectar especialización)"
L["Auto (detect)"] = "Automático (detectar)"
L["Auto (Spec Default)"] = "Automático (especialización por defecto)"
--[[Translation missing --]]
--[[ L["Auto (texture's own)"] = "Auto (texture's own)"--]] 
L["Auto (use client language)"] = "Automático (usar idioma del cliente)"
L["Auto Layout"] = "Diseño automático"
--[[Translation missing --]]
--[[ L["Auto Layout \"%s\" is active"] = "Auto Layout \"%s\" is active"--]] 
L["Auto layout \"%s\" is active. Unlock it from the Auto Layouts page to move its frames."] = "El diseño automático \"%s\" está activo. Desbloquéalo desde la página diseños automáticos para mover sus marcos."
L["Auto Layouts"] = "Diseños automáticos"
L["Auto layouts can only change whether pinned frames are shown (Enable). All other pinned frame settings are shared across layouts."] = "Los diseños automáticos solo pueden cambiar si los marcos fijados se muestran (Activar). Todos los demás ajustes de marcos fijados se comparten entre diseños."
--[[Translation missing --]]
--[[ L["Auto Layouts change your raid frames by content. Party frames are not affected."] = "Auto Layouts change your raid frames by content. Party frames are not affected."--]] 
L["Auto Layouts is a Raid-only feature. Switch to Raid mode to configure automatic layout switching based on content type and group size."] = "La función de diseños automáticos solo está disponible en modo banda. Cambia al modo banda para configurar el cambio automático de diseño según el tipo de contenido y el tamaño del grupo."
L["Auto Layouts is disabled"] = "Los diseños automáticos están desactivados"
L["Auto Layouts module not loaded."] = "El módulo de diseños automáticos no está cargado."
L["Auto-add DPS"] = "Agregar DPS automáticamente"
L["Auto-add Healers"] = "Agregar Sanadores automáticamente"
L["Auto-add Tanks"] = "Agregar Tanques automáticamente"
L["Auto-create disabled"] = "Autocrear desactivado"
L["Auto-Create Profiles"] = "Autocrear perfiles"
L["Auto-create profiles disabled. Profiles will not be created for new loadouts."] = "Autocreación de perfiles desactivada. No se crearán perfiles para nuevas selecciones."
L["Auto-create profiles enabled."] = "Autocreación de perfiles activada."
L["Auto-create profiles for loadouts"] = "Autocrear perfiles para selecciones"
L["Auto-created profile: %s"] = "Perfil creado automáticamente: %s"
L["Auto-detect (your class's buff)"] = "Detección automática (tu beneficio de clase)"
L["Auto-Fit Border to Frame Size"] = "Adaptar borde automáticamente al marco"
--[[Translation missing --]]
--[[ L["Automatic"] = "Automatic"--]] 
L["Automatically add players by role when they join your group."] = "Añadir automáticamente a los jugadores por su función cuando se unan a tu grupo."
L["Automatically detects player-dispellable debuffs via the RAID_PLAYER_DISPELLABLE filter. Configure the overlay on the Dispel Overlay page."] = "Detecta automáticamente los perjuicios que el jugador puede disipar mediante el filtro RAID_PLAYER_DISPELLABLE. Configura la superposición en la página Superposición de disipación."
L["Auto-Populate"] = "Rellenar automáticamente"
L["Auto-profile \"%s\" activated (%s, %d players)"] = "Perfil automático \"%s\" activado (%s, %d jugadores)"
L["Auto-profile deactivated (profile deleted)"] = "Perfil automático desactivado (perfil eliminado)"
L["Auto-profile deactivated, using global settings"] = "Perfil automático desactivado; usando la configuración global."
L["Auto-profile evaluation and runtime overlay"] = "Evaluación de perfiles automáticos y superposición en tiempo de ejecución"
L["Auto-Profile Overrides"] = "Sobrescrituras de perfiles automáticos"
L["Auto-share on group join"] = "Compartir automátic. al unirse a grupo"
L["Auto-Switch by Spec"] = "Cambio automático por especialización"
L["Auto-switched to profile: %s"] = "Cambiado automáticamente al perfil: %s"
L["Auto-switching disabled"] = "Cambio automático desactivado"
L["Available Profiles"] = "Perfiles disponibles"
L["A-Z"] = "A-Z"
L["B.net"] = "B.net"
L["Back"] = "Atrás"
--[[Translation missing --]]
--[[ L["Back to Effects"] = "Back to Effects"--]] 
L["Back to List"] = "Volver a la lista"
L["Background"] = "Fondo"
L["Background Alpha"] = "Opacidad del fondo"
L["Background Color"] = "Color de fondo"
L["Background Fill"] = "Relleno de fondo"
L["Background Mode"] = "Modo de fondo"
L["Background Only"] = "Solamente fondo"
L[ [=[Background Only: Normal solid background
Missing Health Only: Shows colored bar where health is missing
Both: Shows both]=] ] = [=[Solamente fondo: muestra un fondo sólido normal.
Solamente la salud faltante: muestra la barra coloreada donde falta salud.
Ambos: muestra ambos.]=]
L[ [=[Background Only: Normal solid background
Missing Health Only: Shows colored bar where health is missing
Both: Shows both]=] ] = [=[Solamente fondo: muestra un fondo sólido normal.
Solamente la salud faltante: muestra la barra coloreada donde falta salud.
Ambos: muestra ambos.]=]
L["Background Texture"] = "Textura de fondo"
L["Bar"] = "Barra"
L["Bar Color"] = "Color de la barra"
L["Bar Height"] = "Altura de la barra"
L["Bar Style"] = "Estilo de la barra"
L["Bar Texture"] = "Textura de la barra"
L["Bar Width"] = "Anchura de la barra"
L["Bars"] = "Barras"
L["Bars & Overlays"] = "Barras y superposiciones"
--[[Translation missing --]]
--[[ L["Bars in this ring"] = "Bars in this ring"--]] 
--[[Translation missing --]]
--[[ L["Bars or Ring, ring size and portrait."] = "Bars or Ring, ring size and portrait."--]] 
--[[Translation missing --]]
--[[ L["Bars Text Template"] = "Bars Text Template"--]] 
L["Based on"] = "Basado en"
L["Battle Shout (Warrior)"] = "Grito de batalla (Guerrero)"
L["Battlegrounds"] = "Campos de batalla"
L["Before You Enable"] = "Antes de activar"
L["Before you turn it on"] = "Antes de activarlo"
L["Behavior"] = "Comportamiento"
--[[Translation missing --]]
--[[ L["Behaviour"] = "Behaviour"--]] 
--[[Translation missing --]]
--[[ L["Behind the Bars"] = "Behind the Bars"--]] 
L["Below Health Bar"] = "Debajo de la barra de salud"
L["Below Owner"] = "Debajo del dueño"
L["Below Party"] = "Debajo del grupo"
L["Below Raid"] = "Debajo de la banda"
--[[Translation missing --]]
--[[ L["Bevel"] = "Bevel"--]] 
L["BG Carrier"] = "Portador CdB"
L["BG Carrier Icon"] = "Icono del portador en CdB"
L["Big Defensives"] = "Defensivos mayores"
L["Bind Action"] = "Asignar acción"
L["Bind Item"] = "Asignar objeto"
L["Bind Spell"] = "Asignar hechizo"
L["Binding Tooltips"] = "Descripciones emergentes de atajos"
L["Binding:"] = "Atajo:"
L["Bindings only cast their assigned spell"] = "Los atajos solamente lanzan su hechizo asignado"
L["BINDS"] = "ATAJOS"
--[[Translation missing --]]
--[[ L["Binds"] = "Binds"--]] 
--[[Translation missing --]]
--[[ L["Bleed"] = "Bleed"--]] 
L["Bleed / Enrage"] = "Sangrado / Enfurecimiento"
--[[Translation missing --]]
--[[ L["Bleed effects."] = "Bleed effects."--]] 
L["Blend"] = "Mezclar"
L["Blend %"] = "Porcentaje de mezcla"
L["Blend Colors Smoothly"] = "Mezclar colores suavemente"
L["Blend Mode"] = "Modo de mezcla"
--[[Translation missing --]]
--[[ L["Blessing of Kings"] = "Blessing of Kings"--]] 
--[[Translation missing --]]
--[[ L["Blessing of Might"] = "Blessing of Might"--]] 
--[[Translation missing --]]
--[[ L["Blessing of Salvation (Paladin)"] = "Blessing of Salvation (Paladin)"--]] 
L["Blessing of the Bronze (Evoker)"] = "Bendición de bronce (Evocador)"
--[[Translation missing --]]
--[[ L["Blessing of Wisdom"] = "Blessing of Wisdom"--]] 
L["Blink"] = "Parpadeo"
L["Blizzard"] = "Blizzard"
L["Blizzard (Default)"] = "Blizzard (Predeterminado)"
L["Blizzard Click-Casting"] = "Lanzamiento por clic de Blizzard"
L["Blizzard click-casting profile reset to default."] = "El perfil de lanzamiento por clic de Blizzard se ha restablecido a los valores predeterminados."
--[[Translation missing --]]
--[[ L["Blizzard Flags"] = "Blizzard Flags"--]] 
L["Blizzard Frame Settings"] = "Configuración de marco de Blizzard"
L["Blizzard Frames"] = "Marcos de Blizzard"
L["Blizzard Mode"] = "Modo de Blizzard"
L["Blizzard Overlay"] = "Superposición de Blizzard"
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
• Refleja los beneficios y perjuicios de los marcos predeterminados de Blizzard
• Requiere que la configuración de banda de Blizzard esté correctamente configurada
• Puede tener un mayor impacto en el rendimiento en grupos grandes

API Directa:
• Te permite controlar qué se muestra en tus marcos
• Algunos filtros pueden omitir ciertos beneficios/perjuicios
• Otros pueden mostrar algunos no deseados
• Se puede ajustar con precisión para obtener los mejores resultados]=]
L[ [=[Blizzard:
• Mirrors the buffs/debuffs from default Blizzard frames
• Requires Blizzard raid settings to be configured correctly
• Slightly more performance heavy in large groups

Direct API:
• Gives you control over what shows on your frames
• Some filters may miss certain buffs/debuffs
• Others might show unwanted ones
• Can be fine-tuned for best results]=] ] = [=[Blizzard:
• Refleja los beneficios y perjuicios de los marcos predeterminados de Blizzard
• Requiere que la configuración de banda de Blizzard esté correctamente configurada
• Puede tener un mayor impacto en el rendimiento en grupos grandes

API Directa:
• Te permite controlar qué se muestra en tus marcos
• Algunos filtros pueden omitir ciertos beneficios/perjuicios
• Otros pueden mostrar algunos no deseados
• Se puede ajustar con precisión para obtener los mejores resultados]=]
L[ [=[Blizzard's built-in click-casting may conflict with
DandersFrames click-casting settings.

We recommend clearing Blizzard's bindings from
frames where you use DandersFrames bindings.]=] ] = [=[El sistema de lanzamiento por clic integrado de Blizzard puede entrar en conflicto con la configuración de lanzamiento por clic de DandersFrames.

Recomendamos borrar los atajos de Blizzard en los marcos donde uses los de DandersFrames.]=]
L[ [=[Blizzard's built-in click-casting may conflict with
DandersFrames click-casting settings.

We recommend clearing Blizzard's bindings from
frames where you use DandersFrames bindings.]=] ] = [=[El sistema de lanzamiento por clic integrado de Blizzard puede entrar en conflicto con la configuración de lanzamiento por clic de DandersFrames.

Recomendamos borrar los atajos de Blizzard en los marcos donde uses los de DandersFrames.]=]
L["Blizzard's debuff categories"] = "Categorías de perjuicios de Blizzard"
L["Blizzard's native overlay covers both normal debuffs and boss debuffs (private auras), with limited customisation options."] = "La superposición nativa de Blizzard cubre tanto los perjuicios normales como los de jefe (auras privadas), con opciones de personalización limitadas."
L["Blocked"] = "Bloqueado"
L["Blocked by you"] = "Bloqueado por ti"
L["Blocked: contained formatting codes"] = "Bloqueado: contenía códigos de formato"
L["Blocked: contains a filtered word"] = "Bloqueado: contiene una palabra filtrada"
L["Blocked: empty"] = "Bloqueado: vacío"
L["Blocked: too long"] = "Bloqueado: demasiado largo"
L["Blue"] = "Azul"
L["Border"] = "Borde"
L["Border & Tint"] = "Borde y tinte"
L["Border Alpha"] = "Opacidad del borde"
L["Border Animation"] = "Animación del borde"
L["Border Blend Mode"] = "Modo de fusión del borde"
L["Border Color"] = "Color del borde"
L["Border Color Source"] = "Origen del color del borde"
L["Border Gradient"] = "Degradado del borde"
L["Border Inset"] = "Margen interno del borde"
L["Border Mode:"] = "Modo del borde:"
L["Border Offset X"] = "Desplazamiento X del borde"
L["Border Offset Y"] = "Desplazamiento Y del borde"
L["Border Opacity"] = "Opacidad del borde"
L["Border Scale"] = "Escala del borde"
L["Border Shadow"] = "Sombra del borde"
L["Border Size"] = "Tamaño del borde"
L["Border Style"] = "Estilo del borde"
L["Border Texture"] = "Textura del borde"
L["Border Thickness"] = "Grosor del borde"
--[[Translation missing --]]
--[[ L["BOSS"] = "BOSS"--]] 
--[[Translation missing --]]
--[[ L["Boss"] = "Boss"--]] 
--[[Translation missing --]]
--[[ L["Boss %d"] = "Boss %d"--]] 
--[[Translation missing --]]
--[[ L["Boss Color"] = "Boss Color"--]] 
L["Boss Debuffs"] = "Perjuicios de jefe"
L["Boss Debuffs (Private Auras) are special debuffs that Blizzard hides from addons."] = "Los perjuicios de jefe (auras privadas) son perjuicios especiales que Blizzard oculta a los addons."
L["Boss Debuffs only trigger"] = "Los perjuicios de jefe solo activan"
--[[Translation missing --]]
--[[ L["Boss Layout"] = "Boss Layout"--]] 
L["Boss NPCs"] = "PNJs de jefe"
L["Boss, role and priority debuffs already sort to the front of the row. This also makes them larger and marks them, so they read at a glance without needing their own placement."] = "Los perjuicios de jefe, función y prioritarios ya se ordenan al principio de la fila. Esto también los hace más grandes y los marca para que se identifiquen de un vistazo sin necesitar un lugar propio."
L["Boss, Role, and Priority debuffs stay visible even when their duration is over the threshold."] = "Los perjuicios de jefe, función y prioritarios permanecen visibles incluso cuando su duración supera el umbral."
L["Both"] = "Ambos"
L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = [=[Tanto %s, como %s están configurados para mostrar apodos en tus marcos.

¿Quien debería decidir los nombres que se muestran aquí?]=]
L[ [=[Both %s and %s are set to show nicknames on your frames.

Which one should decide the names shown here?]=] ] = [=[Tanto %s, como %s están configurados para mostrar apodos en tus marcos. 

¿Quien debería decidir los nombres que se muestran aquí?]=]
--[[Translation missing --]]
--[[ L["Both Directions"] = "Both Directions"--]] 
--[[Translation missing --]]
--[[ L["Both frames match. Change either one and the other follows."] = "Both frames match. Change either one and the other follows."--]] 
--[[Translation missing --]]
--[[ L["Both frames put it in the same place. Moving it on either frame moves it on both."] = "Both frames put it in the same place. Moving it on either frame moves it on both."--]] 
--[[Translation missing --]]
--[[ L["Both frames share its size and style. Change it on either frame and both change."] = "Both frames share its size and style. Change it on either frame and both change."--]] 
L["Bottom"] = "Abajo"
L["Bottom Center"] = "Centro inferior"
L["Bottom Edge"] = "Borde inferior"
L["Bottom Left"] = "Abajo a la izquierda"
L["Bottom Right"] = "Abajo a la derecha"
L["Bottom to Top"] = "De abajo hacia arriba"
L["Bounce"] = "Rebotar"
L["Bound: %s"] = "Asignado: %s"
L["Brackets  [name]"] = "Corchetes  [nombre]"
L["Branch"] = "Rama"
L["Branching Rules"] = "Reglas de ramificación"
--[[Translation missing --]]
--[[ L["Brewmaster Stagger"] = "Brewmaster Stagger"--]] 
L["Buff Bar"] = "Barra de beneficios"
L["BUFF BLACKLIST"] = "LISTA NEGRA DE BENEFICIOS"
L["Buff Dropped"] = "Beneficio perdido"
L["Buff Filters"] = "Filtros de beneficios"
L["Buff Icon"] = "Icono de beneficio"
L["Buff Icons"] = "Iconos de beneficios"
L["Buff Icons Click-Through"] = "Clic a través de iconos de beneficios"
L["Buff Tooltips"] = "Descripciones emergentes de beneficios"
L["Buffs"] = "Beneficios"
L["Buffs are disabled. Aura Designer is managing your auras."] = "Los beneficios están desactivados. El diseñador de auras está gestionando tus auras."
L["Buffs flagged by Blizzard to show up on raid frames."] = "Beneficios marcados por Blizzard para mostrarse en los marcos de banda."
L["Buffs flagged to show on raid frames during combat, such as self-cast HoTs."] = "Beneficios marcados para mostrarse en los marcos de banda durante el combate, como sanaciones periódicas lanzadas por uno mismo."
L["Buffs from your own class, and only when you cast them."] = "Beneficios de tu propia clase, y solo cuando los lanzas tú."
L["Buffs kept alongside Aura Designer."] = "Beneficios mantenidos junto al diseñador de auras."
L["Buffs that belong to none of the filters above."] = "Beneficios que no pertenecen a ninguno de los filtros anteriores."
L["Buffs that can be right-click cancelled."] = "Beneficios que se pueden cancelar al hacer clic derecho."
L["Buffs that cannot be cancelled by the player."] = "Beneficios que no pueden ser cancelados por el jugador."
L["Buffs to Check (Manual Mode)"] = "Beneficios a comprobar (modo manual)"
L["Buffs turned off — Aura Designer is replacing them."] = "Beneficios desactivados — el diseñador de auras los reemplaza."
L["Buffs:"] = "Beneficios:"
L["Bug Fixes"] = "Correcciones de errores"
L["Build and edit your buff filters in the Filter Designer."] = "Crea y edita tus filtros de beneficios en el Diseñador de filtros."
--[[Translation missing --]]
--[[ L["Building the list of settings..."] = "Building the list of settings..."--]] 
L["Building: "] = "Generando: "
L["Built-In Filters"] = "Filtros integrados"
L["Built-in filters are curated"] = "Los filtros integrados están predefinidos"
L["Built-in filters can't be renamed or deleted."] = "Los filtros integrados no se pueden renombrar ni eliminar."
L["Built-in Wizards"] = "Asistentes integrados"
L["By Health %"] = "Por el % de salud"
--[[Translation missing --]]
--[[ L["By Me"] = "By Me"--]] 
L["By Power Type"] = "Por tipo de poder"
L["Cancel"] = "Cancelar"
L["Cancel Fade on Dispellable Debuff"] = "Cancelar atenuación por perjuicio disipable"
L["Cancelable"] = "Cancelables"
L["Cannot change frame type during combat."] = "No se puede cambiar el tipo de marco durante el combate."
L["Cannot delete Default profile."] = "No se puede eliminar el perfil por defecto."
L["Cannot delete the default profile"] = "No se puede eliminar el perfil predeterminado"
L["Cannot disable test mode while frames are unlocked. Lock frames first."] = "No se puede desactivar el modo de prueba mientras los marcos estén desbloqueados. Bloquea primero los marcos."
L["Cannot Edit"] = "No se puede editar"
L["Cannot enter test mode during combat."] = "No se puede acceder al modo de pruebas durante el combate."
L["Cannot rename the default profile"] = "No se puede renombrar el perfil predeterminado"
L["Cannot switch profiles during combat"] = "No se pueden cambiar los perfiles durante el combate"
L["Cannot toggle arena mode during combat"] = "No se puede activar o desactivar el modo de arena durante el combate."
L["Cannot toggle test mode during combat."] = "No se puede activar o desactivar el modo de pruebas durante el combate."
L["Cannot unlock - container doesn't exist!"] = "No se puede desbloquear - ¡el contenedor no existe!"
L["Cannot unlock - failed to create mover frame!"] = "No se puede desbloquear: error al crear el control de arrastre."
L["Cannot unlock frames during combat."] = "No se pueden desbloquear los marcos durante el combate."
L["Cannot use this action in combat."] = "No se puede usar esta acción en combate."
L["Carrier Text"] = "Texto del portador"
L["cast a resurrection spell instead."] = "lanza un hechizo de resurrección en su lugar."
--[[Translation missing --]]
--[[ L["Cast Bar"] = "Cast Bar"--]] 
--[[Translation missing --]]
--[[ L["Cast Bar Alpha"] = "Cast Bar Alpha"--]] 
--[[Translation missing --]]
--[[ L["Cast By You"] = "Cast By You"--]] 
L["Cast on DOWN"] = "Lanzar al PULSAR"
L["Cast on mouse down"] = "Lanzar al pulsar el mouse"
--[[Translation missing --]]
--[[ L["Caster Name"] = "Caster Name"--]] 
L["Casting Text"] = "Texto de lanzamiento"
L["CATEGORIES"] = "CATEGORÍAS"
L["Categories"] = "Categorías"
L["Categories shown here are hidden from the main debuff bar automatically."] = "Las categorías mostradas aquí se ocultan automáticamente de la barra principal de perjuicios."
L["Category Filters"] = "Filtros de categoría"
L["CC effects like stuns, roots, and incapacitates."] = "Efectos de control de masas como aturdimientos, enraizamientos e incapacitaciones."
L["Center"] = "Centro"
L["Center (Horizontal)"] = "Centro (horizontal)"
L["Center (Vertical)"] = "Centro (vertical)"
L["Center Left"] = "Centro izquierda"
L["Center Mode"] = "Modo centrado"
L["Center of Group"] = "En el Centro del Grupo"
L["Center Right"] = "Centro derecha"
L["Change this layout's name, or the player range that activates it."] = "Cambia el nombre de este diseño, o el rango de jugadores que lo activa."
--[[Translation missing --]]
--[[ L["Changed from default"] = "Changed from default"--]] 
--[[Translation missing --]]
--[[ L["Changed from preset"] = "Changed from preset"--]] 
--[[Translation missing --]]
--[[ L["Changed in this section"] = "Changed in this section"--]] 
--[[Translation missing --]]
--[[ L["Changed Settings"] = "Changed Settings"--]] 
L["Changelog"] = "Registro de cambios"
--[[Translation missing --]]
--[[ L["Changes stay on the frame you edit. Use it when one part should differ, like buffs in a different spot on Target."] = "Changes stay on the frame you edit. Use it when one part should differ, like buffs in a different spot on Target."--]] 
L["Changes the Blizzard game setting 'nameplateShowOffscreen', which decides whether enemies outside your view still get a nameplate. This feature spots casts by watching the game's enemy nameplates, so with the setting off an enemy casting behind you is missed until you turn to face it — even if you have it targeted. Note that this is a game setting, not a DandersFrames one: it applies to your whole account and changes the game's nameplates everywhere."] = "Cambia el ajuste del juego de Blizzard 'nameplateShowOffscreen', que determina si los enemigos fuera de tu campo de visión siguen mostrando una placa de nombre. Esta función detecta los lanzamientos observando las placas de nombre de los enemigos del juego, por lo que, con el ajuste desactivado, no se detectará a un enemigo que lance un hechizo detrás de ti hasta que te gires para mirarlo, incluso si lo tienes como objetivo. Ten en cuenta que es un ajuste del juego, no de DandersFrames: se aplica a toda tu cuenta y cambia las placas de nombre del juego en todas partes."
L[ [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=] ] = [=[Cambiar el idioma del addon requiere recargar la interfaz para aplicarse.

¿Recargar ahora?]=]
L[ [=[Changing the addon language requires a UI reload to take effect.

Reload now?]=] ] = [=[Cambiar el idioma del addon requiere recargar la interfaz para aplicarse. 

¿Recargar ahora?]=]
--[[Translation missing --]]
--[[ L[ [=[Changing who draws a unit frame requires a UI reload to take effect.

Reload now?]=] ] = [=[Changing who draws a unit frame requires a UI reload to take effect.

Reload now?]=]--]] 
L["Channel"] = "Canal"
L["Channel:"] = "Canal:"
L["Character"] = "Personaje"
L["Character / text"] = "Personaje / texto"
L["Character Import"] = "Importar personaje"
L["Character Imports"] = "Importaciones de personaje"
--[[Translation missing --]]
--[[ L["Charged Pip"] = "Charged Pip"--]] 
L["Chase"] = "Persecución"
--[[Translation missing --]]
--[[ L["Choose an aura first."] = "Choose an aura first."--]] 
L["Choose how DandersFrames reads aura data for buffs, debuffs, defensives, and dispel detection."] = "Elige cómo DandersFrames lee los datos de auras para detectar beneficios, perjuicios, defensivos y detección de disipaciones."
L["Choose Icon"] = "Escoge icono"
--[[Translation missing --]]
--[[ L["Choose the frame linked to %s. Changing this asks first, then copies %s's shared parts onto it."] = "Choose the frame linked to %s. Changing this asks first, then copies %s's shared parts onto it."--]] 
L["Choose whether to enable the frame border overlay."] = "Elige si deseas activar la superposición de borde del marco."
--[[Translation missing --]]
--[[ L["Choose which frame this link starts from. Mirrored parts are flipped relative to this frame."] = "Choose which frame this link starts from. Mirrored parts are flipped relative to this frame."--]] 
L["Choose which groups to display."] = "Elige qué grupos mostrar."
L["Circle"] = "Círculo"
L["Clamp Mode"] = "Modo de límite"
L["Class"] = "Clase"
--[[Translation missing --]]
--[[ L["Class / Reaction"] = "Class / Reaction"--]] 
--[[Translation missing --]]
--[[ L["Class Buffs (WoW Forever)"] = "Class Buffs (WoW Forever)"--]] 
L["Class Color"] = "Color de clase"
L["Class Color Alpha"] = "Opacidad del color de clase"
L["Class Colors"] = "Colores de clase"
--[[Translation missing --]]
--[[ L["Class Cooldowns"] = "Class Cooldowns"--]] 
L["Class Filter"] = "Filtro de clase"
--[[Translation missing --]]
--[[ L["Class Icon"] = "Class Icon"--]] 
--[[Translation missing --]]
--[[ L["Class Options"] = "Class Options"--]] 
L["Class Power"] = "Poder de clase"
L["Class Power Pips"] = "Indicadores de recurso de clase"
L["Class Priority"] = "Prioridad de clase"
--[[Translation missing --]]
--[[ L["Classes"] = "Classes"--]] 
--[[Translation missing --]]
--[[ L["Classes and Cooldowns"] = "Classes and Cooldowns"--]] 
L["Classic"] = "Clásico"
--[[Translation missing --]]
--[[ L["Classification"] = "Classification"--]] 
--[[Translation missing --]]
--[[ L["Classification Border"] = "Classification Border"--]] 
--[[Translation missing --]]
--[[ L["Classification Colors"] = "Classification Colors"--]] 
L["Clear"] = "Limpiar"
L["Clear All"] = "Limpiar todo"
L["Clear All Bindings"] = "Limpiar todos los atajos"
L["Clear Assignment"] = "Borrar asignación"
L["Clear Blizzard Bindings"] = "Limpiar atajos de Blizzard"
L["Clear Log"] = "Borrar registro"
L["Clear Log After (Days, 0 = Never)"] = "Borrar registro después de (días, 0 = nunca)"
L["clear stuck auto-layout overrides"] = "borrar sobrescrituras de diseños automáticos atascadas"
L["Cleared %d override(s) from layout \"%s\":"] = "Se eliminaron %d sobrescritura(s) del diseño \"%s\":"
L["Clearing is permanent — Blizzard's click-casting bindings cannot be restored afterwards."] = "El borrado es permanente — los atajos de lanzamiento por clic de Blizzard no se pueden restaurar después."
L["Clears this layout's Aura Designer preset override so it follows your global Aura Designer preset."] = "Restablece la sobrescritura del preajuste de diseñador de auras de este diseño para que siga el preajuste global."
L["Click"] = "Clic"
L["Click %sEdit Settings%s on a profile to customise it. This takes you to the settings tabs with an editing banner at the top. While editing, any setting you change is stored as an override for that profile only."] = "Haz clic en %sEditar configuración%s en un perfil para personalizarlo. Esto te llevará a la configuración con un banner de edición en la parte superior. Al editar, cualquier ajuste que modifiques se guardará como una sobrescritura solo para ese perfil."
L["Click %sExit Editing%s when done. Your overrides are saved to the profile. If you change a setting back to match global, the override is automatically removed."] = "Haz clic en %sSalir de edición%s cuando hayas terminado. Tus modificaciones se guardarán en el perfil. Si cambias una configuración para que coincida con la global, la modificación se eliminará automáticamente."
L["Click a color swatch to open the color picker. These settings are shared across party and raid frames."] = "Haz clic en una muestra de color para abrir el selector de color. Estos ajustes se comparten entre los marcos de grupo y de banda."
L["Click a setting to link it to your wizard"] = "Haz clic en un ajuste para vincularlo a tu asistente."
--[[Translation missing --]]
--[[ L["Click and hold to reset to the default"] = "Click and hold to reset to the default"--]] 
--[[Translation missing --]]
--[[ L["Click and hold to reset to the preset"] = "Click and hold to reset to the preset"--]] 
--[[Translation missing --]]
--[[ L["Click and hold to reset to your global value"] = "Click and hold to reset to your global value"--]] 
--[[Translation missing --]]
--[[ L["Click casting is not available."] = "Click casting is not available."--]] 
L["Click icon to copy path • Icons are white and can be tinted with SetVertexColor()"] = "Haz clic en el icono para copiar la ruta • Los iconos son blancos y se pueden teñir con SetVertexColor()"
L["Click item slot to bind"] = "Haz clic en la ranura de objeto para asignar atajo"
L["Click macro to bind"] = "Haz clic en la macro para asignar atajo"
L["Click or drag a spell onto the frame to place it"] = "Haz clic o arrastra el hechizo al marco para colocarlo."
L["Click 'Save' to add current color"] = "Haz clic en 'guardar' para añadir el color actual"
L["Click spell to bind"] = "Haz clic en el hechizo para asignar atajo"
L["Click to assign a profile that activates"] = "Haz clic para asignar un perfil que se active"
L["Click to assign a specific profile"] = "Haz clic para asignar un perfil específico"
L["Click to bind..."] = "Clic para establecer..."
L["Click to change assignment"] = "Haz clic para cambiar la asignación"
L["Click to copy texture path"] = "Haz clic para copiar la ruta de la textura"
L["Click to cycle through steps"] = "Haz clic para recorrer los pasos"
L["Click to edit"] = "Haz clic para editar"
L["Click to edit range"] = "Haz clic para editar el rango"
L["Click to open settings"] = "Haz clic para abrir la configuración"
L["Click to open the position panel"] = "Haz clic para abrir el panel de posición"
L["Click to set branch target"] = "Haz clic para establecer objetivo de rama"
--[[Translation missing --]]
--[[ L["Click to show the full banner on the page again."] = "Click to show the full banner on the page again."--]] 
--[[Translation missing --]]
--[[ L["Click to stop watching this player."] = "Click to stop watching this player."--]] 
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = [=[Haz clic para sincronizar los ajustes de grupo y banda de %s.
Los cambios en un modo se aplicarán automáticamente al otro.]=]
L[ [=[Click to sync Party & Raid %s settings.
Changes in one mode will automatically apply to the other.]=] ] = [=[Haz clic para sincronizar los ajustes de grupo y banda de %s.
Los cambios en un modo se aplicarán automáticamente al otro.]=]
L["Click to toggle"] = "Haz clic para alternar"
--[[Translation missing --]]
--[[ L["Click to watch this player."] = "Click to watch this player."--]] 
--[[Translation missing --]]
--[[ L["Click-cast bindings for every frame."] = "Click-cast bindings for every frame."--]] 
--[[Translation missing --]]
--[[ L["Click-Cast Profile"] = "Click-Cast Profile"--]] 
L["Click-cast profile: %s"] = "Perfil de lanzamiento por clic: %s"
L["Click-Cast Profiles"] = "Perfiles de lanzamiento por clic"
--[[Translation missing --]]
--[[ L["Click-cast profiles are managed on the Profiles page."] = "Click-cast profiles are managed on the Profiles page."--]] 
--[[Translation missing --]]
--[[ L["Click-cast profiles are saved per class and switch with your talent loadout. They are separate from the profiles on the Manage page."] = "Click-cast profiles are saved per class and switch with your talent loadout. They are separate from the profiles on the Manage page."--]] 
L["Click-Casting"] = "Lanzamiento por clic"
L["Click-Casting Addon Conflict"] = "Conflicto de addons de lanzamiento por clic"
L["Click-casting binding apply, hover, PreClick state"] = "Aplicación, pasar el mouse por encima, estado de pre-clic en los atajos de lanzamiento por clic"
L[ [=[Click-casting changes require a UI reload to take effect.

Reload now?]=] ] = [=[Los cambios de lanzamiento por clic requieren recargar la interfaz para surtir efecto.

¿Recargar ahora?]=]
L[ [=[Click-casting changes require a UI reload to take effect.

Reload now?]=] ] = [=[Los cambios de lanzamiento por clic requieren recargar la interfaz para surtir efecto. 

¿Recargar ahora?]=]
--[[Translation missing --]]
--[[ L["Click-casting conflicts with %s"] = "Click-casting conflicts with %s"--]] 
--[[Translation missing --]]
--[[ L["Click-casting conflicts with another addon"] = "Click-casting conflicts with another addon"--]] 
L["Click-casting on a unit frame fires when you press the mouse button (down) instead of releasing it (up). Applies to mouse clicks on frames only — keyboard binds are unaffected."] = "El lanzamiento con clic en un marco de unidad se ejecuta al pulsar el botón del mouse (abajo) en lugar de al soltarlo (arriba). Solo se aplica a clics del mouse en marcos; los atajos de teclado no se ven afectados."
L["Click-casting will be disabled only while flying."] = "El lanzamiento por clic se desactivará solo mientras vuelas."
L["Click-casting will be disabled while mounted/flying."] = "El lanzamiento por clic se desactivará mientras estés montado o volando."
L["Click-casting will no longer change your target."] = "El lanzamiento por clic ya no cambiará tu objetivo."
L["Click-casting will now also target the unit you cast on."] = "El lanzamiento por clic ahora también seleccionará como objetivo la unidad sobre la que estas realizando el lanzamiento."
L["Click-casting will stay active while flying."] = "El lanzamiento por clic permanecerá activo mientras vueles."
L["Click-casting will stay active while mounted/flying."] = "El lanzamiento por clic permanecerá activo mientras estés montado o volando."
L["Click-Through Icons"] = "Clic a través de iconos"
L["Clip Border to Frame"] = "Recortar borde al marco"
L["Clip Health Bar"] = "Recortar barra de salud"
L["Clock"] = "Reloj"
L["Close"] = "Cerrar"
--[[Translation missing --]]
--[[ L["Closed"] = "Closed"--]] 
--[[Translation missing --]]
--[[ L["Closed shows each tip as a small icon: hover it to read the tip, click it to open. Hidden removes tips entirely. Notices about what is happening now still show until you close them."] = "Closed shows each tip as a small icon: hover it to read the tip, click it to open. Hidden removes tips entirely. Notices about what is happening now still show until you close them."--]] 
L["Cmd + Left Click unavailable on Mac"] = "Comando + clic izquierdo no disponible en Mac"
--[[Translation missing --]]
--[[ L["Collapse All"] = "Collapse All"--]] 
L["Color"] = "Color"
L["Color already saved"] = "El color ya está guardado"
L["Color and opacity of the empty/inactive pips."] = "Color y opacidad de los indicadores vacíos/inactivos."
L["Color Bar by Duration"] = "Colorear la barra por duración"
L["Color by Aura Type"] = "Color por tipo de aura"
--[[Translation missing --]]
--[[ L["Color by Class"] = "Color by Class"--]] 
L["Color by Dispel Type"] = "Colorear por tipo de disipación"
L["Color by Time"] = "Colorear por tiempo"
L["Color by Time Remaining"] = "Colorear por tiempo restante"
L["Color deleted: %s"] = "Color eliminado: %s"
L["Color Duration by Time"] = "Colorear duración por tiempo"
L["Color Mode"] = "Modo de color"
L["Color Name Text"] = "Color del texto del nombre"
L["Color Picker"] = "Selector de color"
L["Color picker hook installed"] = "Enganche del selector de color instalado"
L["Color picker hook removed"] = "Enganche del selector de color eliminado"
L["Color saved: %s"] = "Color guardado: %s"
L["Color shown when in combat to indicate the handle is locked."] = "Color que se muestra en combate para indicar que el control de arrastre está bloqueado."
--[[Translation missing --]]
--[[ L["Color the frame's border by the unit's classification, using the Classification Colors."] = "Color the frame's border by the unit's classification, using the Classification Colors."--]] 
L["Color this stop by each unit's own class."] = "Colorea este punto según la clase de cada unidad."
L["Colors"] = "Colores"
L["Colors appear here when you apply them"] = "Los colores aparecen aquí cuando los aplicas"
L["Colors page"] = "Página de colores"
L["Colour picker handover to/from Blizzard's picker"] = "Transferencia hacia/desde el selector de color de Blizzard"
L["Colours for each dispel type, used by the dispel overlay and the debuff-icon border (when Color by Dispel Type is on). Reset restores the game's colours."] = "Colores para cada tipo de disipación, utilizados por la superposición de disipación y el borde del icono de perjuicio (cuando Colorear por tipo de disipación está activado). Restablecer restaura los colores del juego."
L["Column Growth"] = "Crecimiento de columnas"
L["Column Spacing"] = "Espaciado de columnas"
L["Columns"] = "Columnas"
L["Columns Grow From"] = "Las columnas crecerán desde"
L["Combat"] = "Combate"
L["Combat Color"] = "Color de combate"
L["Combat Icon"] = "Icono de combate"
L["Combat Limitation: All groups will not update with new players that join mid-combat."] = "Limitación de combate: Ningún grupo se actualizará con los nuevos jugadores que se unan en medio del combate."
--[[Translation missing --]]
--[[ L["Combat Limitation: Players who join during combat appear when combat ends."] = "Combat Limitation: Players who join during combat appear when combat ends."--]] 
--[[Translation missing --]]
--[[ L["Combat Limitation: Players who join your group during combat appear when combat ends."] = "Combat Limitation: Players who join your group during combat appear when combat ends."--]] 
--[[Translation missing --]]
--[[ L["Combat Limitation: With Hide from Main Frames on, players who join during combat appear when combat ends."] = "Combat Limitation: With Hide from Main Frames on, players who join during combat appear when combat ends."--]] 
L["Combat Limitation: Your group will not update with new players that join mid-combat."] = "Limitación de combate: Tu grupo no se actualizará con los nuevos jugadores que se unan en medio del combate."
L["Combat Mode"] = "Modo de combate"
L["Combat Only"] = "Solamente en combate"
--[[Translation missing --]]
--[[ L["Coming in a later update."] = "Coming in a later update."--]] 
--[[Translation missing --]]
--[[ L["Coming soon"] = "Coming soon"--]] 
L["Command + Left Click bindings do not work on macOS. "] = "Los atajos de Comando + clic izquierdo no funcionan en macOS. "
L["Compact"] = "Compacto"
L["Compatible (%d)"] = "Compatible (%d)"
L["Compatible Bindings"] = "Atajos compatibles"
L["Compatible Only"] = "Solamente compatible"
L["Completely enable or disable the Party or Raid frame system. Disabled modes are never created, consuming zero performance in the background. Requires a UI reload to apply."] = "Activa o desactiva completamente el sistema de marcos de grupo o banda. Los sistemas desactivados nunca se crean y no consumen recursos en segundo plano. Requiere recargar la interfaz para aplicar cambios."
L["Condition"] = "Condición"
L["Confirm"] = "Confirmar"
L["Conflict warning disabled. Both addons will remain enabled."] = "Advertencia de conflicto desactivada. Ambos addons permanecerán activados."
L["Console"] = "Consola"
L["console page"] = "página de consola"
L["Consumables"] = "Consumibles"
L["Consumables (Drag items here)"] = "Consumibles (arrastra objetos aquí)"
L["Container"] = "Contenedor"
L["Contains"] = "Contiene"
L["Contains: matches any character whose name contains this text."] = "Contiene: coincide con cualquier personaje cuyo nombre contenga este texto."
L["Content"] = "Contenido"
L["Content type filters configured in Party tab."] = "Los filtros de tipo de contenido se configuran en la pestaña de grupo."
L["Content Types"] = "Tipos de contenido"
L["Content:"] = "Contenido:"
L["Control"] = "Control"
L["Controls Blizzard's debuff filtering (affects our display too)."] = "Controla el filtrado de perjuicios de Blizzard (también afecta a nuestra visualización)."
L["Controls how multiple defensive icons are arranged when using Direct aura mode."] = "Controla cómo se organizan múltiples iconos defensivos al usar el modo de aura directa."
L["Controls how multiple defensive icons are arranged."] = "Controla cómo se organizan varios iconos defensivos."
--[[Translation missing --]]
--[[ L["Cooldown Icons"] = "Cooldown Icons"--]] 
L["Copied %d settings from %s to %s."] = "Copiados %d ajustes de %s a %s."
L["Copied settings from %s to %s."] = "Copiados ajustes de %s a %s."
L["Copied: "] = "Copiado: "
L["Copies these settings from %s to %s."] = "Copia estos ajustes de %s a %s."
L["Copy"] = "Copiar"
L["Copy %s Settings"] = "Copiar ajustes de %s"
--[[Translation missing --]]
--[[ L["Copy %s settings from %s to %s?"] = "Copy %s settings from %s to %s?"--]] 
L["Copy %s settings to %s?"] = "¿Copiar ajustes de %s a %s?"
--[[Translation missing --]]
--[[ L["Copy All"] = "Copy All"--]] 
L["Copy all settings between Party and Raid modes."] = "Copia todos los ajustes entre los modos de grupo y banda."
L["COPY APPEARANCE FROM"] = "COPIAR APARIENCIA DESDE"
--[[Translation missing --]]
--[[ L["Copy as Text"] = "Copy as Text"--]] 
--[[Translation missing --]]
--[[ L["Copy from..."] = "Copy from..."--]] 
L["Copy hex to clipboard"] = "Copiar hexadecimal al portapapeles"
L["Copy Layout"] = "Copiar diseño"
L[ [=[Copy Party settings to Raid?

This will overwrite all Raid settings with your current Party settings.]=] ] = [=[¿Copiar los ajustes de grupo a banda?

Esto sobrescribirá todos los ajustes de banda con tus ajustes actuales de grupo.]=]
L[ [=[Copy Party settings to Raid?

This will overwrite all Raid settings with your current Party settings.]=] ] = [=[¿Copiar los ajustes de grupo a banda? 

Esto sobrescribirá todos los ajustes de banda con tus ajustes actuales de grupo.]=]
L["Copy Profile"] = "Copiar perfil"
L[ [=[Copy Raid settings to Party?

This will overwrite all Party settings with your current Raid settings.]=] ] = [=[¿Copiar los ajustes de banda a grupo?

Esto sobrescribirá todos los ajustes de grupo con tus ajustes actuales de banda.]=]
L[ [=[Copy Raid settings to Party?

This will overwrite all Party settings with your current Raid settings.]=] ] = [=[¿Copiar los ajustes de banda a grupo? 

Esto sobrescribirá todos los ajustes de grupo con tus ajustes actuales de banda.]=]
L["Copy Settings"] = "Copiar ajustes"
L["Copy Settings to %s"] = "Copiar ajustes a %s"
L["Copy the string below to share this wizard:"] = "Copia la cadena de abajo para compartir este asistente:"
L["Copy this string to share this filter. It will import as a custom filter."] = "Copia esta cadena para compartir este filtro. Se importará como filtro personalizado."
L["Copy this string to share this filter:"] = "Copia esta cadena para compartir este filtro:"
L["Copy this string to share your profile:"] = "Copia esta cadena para compartir tu perfil:"
L["Copy To"] = "Copiar a"
L["Copy to Clipboard"] = "Copiar al portapapeles"
L["Copy to Party"] = "Copiar a grupo"
L["Copy to Raid"] = "Copiar a banda"
--[[Translation missing --]]
--[[ L["Copy to..."] = "Copy to..."--]] 
--[[Translation missing --]]
--[[ L["Corner and offsets of each icon."] = "Corner and offsets of each icon."--]] 
--[[Translation missing --]]
--[[ L["Corner and offsets of the PvP and elite/rare icons."] = "Corner and offsets of the PvP and elite/rare icons."--]] 
L["Corner Length"] = "Longitud de la esquina"
L["Corners Only"] = "Solamente las esquinas"
L["Covers both normal debuffs and boss debuffs (private auras). Limited customisation."] = "Cubre tanto los perjuicios normales como los de jefe (auras privadas). Personalización limitada."
L["Create"] = "Crear"
L["Create a simple macro without opening the full editor."] = "Crea una macro sencilla sin abrir el editor completo."
L["Create and manage setup wizards that guide users through configuring addon settings. Wizards can be shared with others via import/export strings."] = "Crea y gestiona asistentes que guían al usuario a través de la configuración del addon. Los asistentes pueden compartirse con otros mediante cadenas de importación/exportación."
L["Create Custom Macro"] = "Crear macro personalizada"
L["Create Empty"] = "Crear vacío"
L["Create Filter"] = "Crear filtro"
L["Create Layout"] = "Crear diseño"
L["Create layouts below for different player ranges within each content type. Layouts only store settings that %sdiffer%s from your global settings — everything else is inherited automatically."] = "Crea diseños a continuación para diferentes rangos de jugadores dentro de cada tipo de contenido. Los diseños solo almacenan configuraciones que %sdifieren%s de tus configuraciones globales; todo lo demás se hereda automáticamente."
L["Create Macro"] = "Crear macro"
L["Create New Profile"] = "Crear perfil nuevo"
L["Create new profile '"] = "Crear nuevo perfil '"
L["Create separate frame groups to pin specific players like tanks, healers, or key raid members, or to track NPC frames. Add players using the Members tab."] = "Crea grupos de marcos separados para fijar jugadores concretos, como tanques, sanadores o miembros importantes de la banda, o para rastrear marcos de PNJ. Añade jugadores desde la pestaña Miembros."
L["Create separate frame groups to pin specific players like tanks, healers, or key raid members. Drag players from your group roster to add them."] = "Crea grupos de marcos separados para fijar jugadores específicos como tanques, sanadores o miembros clave de la banda. Arrastra a los jugadores de tu lista de grupo para añadirlos."
--[[Translation missing --]]
--[[ L["Create, duplicate, rename or delete a template."] = "Create, duplicate, rename or delete a template."--]] 
L["Created new profile: %s"] = "Perfil nuevo creado: %s"
L["Created profile: %s"] = "Perfil creado: %s"
L["created when you switch to a talent loadout that"] = "creado cuando cambias a una selección de talentos que"
L["Crisp Font Rendering (SDF)"] = "Renderizado nítido de fuentes (SDF)"
L["Crowd Control"] = "Control de masas"
L["Current / Max"] = "Actual / Máxima"
L["Current Health"] = "Salud actual"
L["Current HP"] = "Salud actual"
L["Current Power"] = "Poder actual"
L["Current Profile"] = "Perfil actual"
L["CURRENT STATUS"] = "ESTADO ACTUAL"
--[[Translation missing --]]
--[[ L["Current: %s"] = "Current: %s"--]] 
L["Currently can't track: %s"] = "Actualmente no se puede rastrear: %s"
L["Currently: Percent. Click for Seconds."] = "Actualmente: Porcentaje. Haz clic para Segundos."
L["Currently: Seconds. Click for Percent."] = "Actualmente: Segundos. Haz clic para Porcentaje."
L["Curse"] = "Maldición"
--[[Translation missing --]]
--[[ L["Curse debuffs, whoever can dispel them."] = "Curse debuffs, whoever can dispel them."--]] 
L["Cursor"] = "Cursor"
L["Custom"] = "Personalizado"
L["Custom Border"] = "Borde personalizado"
L["Custom buff and frame effect indicators"] = "Indicadores personalizados de beneficios y efectos de marco"
L["Custom Buff Filters"] = "Filtros personalizados de beneficios"
L["Custom Color"] = "Color personalizado"
L["Custom Dead Background"] = "Fondo personalizado para muertos"
L["Custom Dispel Colors"] = "Colores personalizados de disipación"
L["Custom Health Color"] = "Color personalizado de salud"
L["Custom Macro"] = "Macro personalizada"
L["Custom Macros"] = "Macros personalizadas"
L["Custom name, health and status text"] = "Texto personalizado de nombre, salud y estado"
L["Custom Power Color"] = "Color de poder personalizado"
L["Custom Sound Path"] = "Ruta personalizada de sonido"
L["Custom Spell ID"] = "Identificador de hechizo personalizado"
L["Custom Static Text"] = "Texto estático personalizado"
L["Custom Text"] = "Texto personalizado"
L["Customise"] = "Personalizar"
L["Customize class colors used throughout DandersFrames. Changes apply to health bars, name text, borders, and all other class-colored elements."] = "Personaliza los colores de clase utilizados en DandersFrames. Los cambios se aplican a las barras de salud, el texto del nombre, los bordes y todos los demás elementos con color de clase."
L["Customize duration colors on the %s."] = "Personaliza los colores de duración en %s."
L["Customize resource bar colors per power type. Shared across party and raid frames."] = "Personalizar colores de la barra de recursos por tipo de poder. Compartido entre los marcos de grupo y de banda."
L["Customize role colors used by any border whose Color Source is set to Role. Applies to Tank, Healer, and Damager assignments."] = "Personaliza los colores de función utilizados por cualquier borde cuyo origen de color esté establecido en función. Se aplica a las asignaciones de tanque, sanador y daño."
L["Cut"] = "Cortar"
L["Cycle Next CC Profile"] = "Cambiar al siguiente perfil de lanzamiento por clic"
L["Cycle Next Profile"] = "Cambiar al siguiente perfil"
L["Damage"] = "Daño"
L["Damager"] = "Daño"
L["DandersFrames Auto-Profile Overrides:"] = "Sobrescrituras de perfil automático de DandersFrames:"
L["DandersFrames Color Picker"] = "Selector de color de DandersFrames"
L[ [=[DandersFrames doesn't support this version of the game.

This build is made for World of Warcraft 12.1. Please install the version that matches your client from CurseForge or Wago.]=] ] = [=[DandersFrames no es compatible con esta versión del juego.

Esta versión está hecha para World of Warcraft 12.1. Instala la versión que corresponda a tu cliente desde CurseForge o Wago.]=]
L[ [=[DandersFrames doesn't support this version of the game.

This build is made for World of Warcraft 12.1. Please install the version that matches your client from CurseForge or Wago.]=] ] = [=[DandersFrames no es compatible con esta versión del juego. 

Esta versión está hecha para World of Warcraft 12.1. Instala la versión que corresponda a tu cliente desde CurseForge o Wago.]=]
L["DandersFrames for normal dispels, Blizzard for boss debuffs (private auras). Recommended."] = "DandersFrames para disipaciones normales, Blizzard para perjuicios de jefe (auras privadas). Recomendado."
L["DandersFrames Mode"] = "Modo de DandersFrames"
--[[Translation missing --]]
--[[ L[ [=[DandersFrames now has Unit Frames: player, target, focus, pet and boss frames.

Would you like to try them? Yes turns them on and reloads your UI. You can turn them on or off any time from the Modules page.]=] ] = [=[DandersFrames now has Unit Frames: player, target, focus, pet and boss frames.

Would you like to try them? Yes turns them on and reloads your UI. You can turn them on or off any time from the Modules page.]=]--]] 
L["DandersFrames Overlay"] = "Superposición de DandersFrames"
L["DandersFrames overlay handles all normal dispellable debuffs with full customisation. Boss debuffs (private auras) are not covered."] = "La superposición de DandersFrames gestiona todos los perjuicios disipables normales con personalización completa. No cubre los perjuicios de jefe (auras privadas)."
L["DandersFrames overlay shows for normal dispellable debuffs. Blizzard overlay activates only when a boss debuff (private aura) is present — private auras are invisible to addons, so only Blizzard can show them."] = "La superposición de DandersFrames se muestra para perjuicios disipables normales. La superposición de Blizzard solo se activa cuando hay un perjuicio de jefe (aura privada); las auras privadas son invisibles para los addons, por lo que solo Blizzard puede mostrarlas."
--[[Translation missing --]]
--[[ L["DandersMover is disabled"] = "DandersMover is disabled"--]] 
L["DandersMover is disabled. Re-enable it in the AddOns list, or turn on Enable Permanent Mover under Frame options for a basic drag handle."] = "DandersMover está desactivado. Vuelve a activarlo en la lista de AddOns o activa \"Activar control de arrastre permanente\" en las opciones de marco para disponer de un controlador de arrastre básico."
L["Darken Amount"] = "Intensidad de oscurecido"
L["Darken Behind Gradient"] = "Oscurecer detrás del degradado"
L["Darken Effect"] = "Efecto de oscurecido"
L["Dashed Border"] = "Borde de líneas discontinuas"
L["Dead"] = "Muerto"
L["Dead / Offline / Ghost"] = "Muerto / Desconectado / Fantasma"
--[[Translation missing --]]
--[[ L["Dead / Offline / Ghost / AFK"] = "Dead / Offline / Ghost / AFK"--]] 
L["Dead + In combat: Cast Battle Res (Rebirth, etc.)"] = "Muerto + en combate: lanzar resurrección en combate (Renacer, etc.)"
L["Dead + Out of combat: Cast Mass Res or normal Res"] = "Muerto + fuera de combate: lanzar resurrección en masa o resurrección normal"
L["Dead Background Color"] = "Color de fondo para muertos"
L["Dead/Offline Fading"] = "Atenuar por muerte/desconexión"
L["Death Knight"] = "Caballero de la muerte"
--[[Translation missing --]]
--[[ L["Death Knight Runes"] = "Death Knight Runes"--]] 
L["Debuff Bar"] = "Barra de perjuicios"
L["Debuff Blacklist"] = "Lista negra de perjuicios"
L["DEBUFF BLACKLIST"] = "LISTA NEGRA DE PERJUICIOS"
L["Debuff Filters"] = "Filtros de perjuicios"
L["Debuff Group"] = "Grupo de perjuicios"
L["DEBUFF GROUPS"] = "GRUPOS DE PERJUICIOS"
L["Debuff Icon"] = "Icono de perjuicio"
L["Debuff Icons"] = "Iconos de perjuicios"
L["Debuff Icons Click-Through"] = "Clic a través de iconos de perjuicios"
L["Debuff rows are set up on the Debuffs tab."] = "Las filas de perjuicios se configuran en la pestaña de perjuicios."
L["Debuff Tooltips"] = "Descripciones emergentes de perjuicios"
L["Debuffs"] = "Perjuicios"
--[[Translation missing --]]
--[[ L["Debuffs a player or their pet applied, including you: Sated, Forbearance and the like. Show adds them; Hide removes them."] = "Debuffs a player or their pet applied, including you: Sated, Forbearance and the like. Show adds them; Hide removes them."--]] 
L["Debuffs applied by dungeon and raid bosses."] = "Perjuicios aplicados por jefes de calabozos y bandas."
L["Debuffs applied by enemies and the environment, never by a player or their pet. Use it to keep boss and trash effects while dropping player-cast clutter such as Sated or Forbearance."] = "Perjuicios aplicados por enemigos y el entorno, nunca por un jugador o su mascota. Úsalo para mantener los efectos de jefes y enemigos mientras eliminas el ruido de efectos lanzados por jugadores, como saciado o abstinencia."
L["Debuffs Blizzard flags as high priority."] = "Perjuicios marcados por Blizzard como de alta prioridad."
--[[Translation missing --]]
--[[ L["Debuffs Blizzard flags as important (its IMPORTANT filter). Not the same set as the Highlight card, which marks boss, role and priority debuffs."] = "Debuffs Blizzard flags as important (its IMPORTANT filter). Not the same set as the Highlight card, which marks boss, role and priority debuffs."--]] 
L["Debuffs Blizzard flags as important for your role."] = "Perjuicios que Blizzard marca como importantes para tu función."
--[[Translation missing --]]
--[[ L["Debuffs Blizzard flags to show on raid frames in combat."] = "Debuffs Blizzard flags to show on raid frames in combat."--]] 
--[[Translation missing --]]
--[[ L["Debuffs no player or pet applied: from bosses, mobs and the environment. Show adds them; Hide removes them, leaving only player-cast debuffs."] = "Debuffs no player or pet applied: from bosses, mobs and the environment. Show adds them; Hide removes them, leaving only player-cast debuffs."--]] 
L["Debuffs relevant during combat in a raid context."] = "Perjuicios relevantes durante el combate en el contexto de una banda."
L["Debuffs relevant in a raid context."] = "Perjuicios relevantes en el contexto de una banda."
L["Debuffs that can be dispelled. Use the dropdown below to choose which dispels count."] = "Perjuicios que se pueden disipar. Usa el menú desplegable de abajo para elegir qué disipaciones cuentan."
L["Debuffs that can be dispelled. Which dispels count is set just below."] = "Perjuicios que se pueden disipar. Las disipaciones que cuentan se establecen justo debajo."
--[[Translation missing --]]
--[[ L["Debuffs you or your pet applied. Show adds them; Hide removes them."] = "Debuffs you or your pet applied. Show adds them; Hide removes them."--]] 
L["Debuffs your current character can dispel."] = "Perjuicios que tu personaje actual puede disipar."
--[[Translation missing --]]
--[[ L["debuffs your current spec can remove."] = "debuffs your current spec can remove."--]] 
L["Debuffs:"] = "Perjuicios:"
L["Debug"] = "Depuración"
L["debug commands"] = "comandos de depuración"
L["Debug Console"] = "Consola de depuración"
L["Debug console module not loaded."] = "El módulo de consola de depuración no está cargado."
L["Debug Log Export (Filtered)"] = "Exportar registro de depuración (Filtrado)"
L["Debug Log Export (part %d of %d)"] = "Exportar registro de depuración (parte %d de %d)"
L["Debug logging"] = "Registro de depuración"
L["Debug logging %s"] = "Registro de depuración %s"
--[[Translation missing --]]
--[[ L["Debug logging is on"] = "Debug logging is on"--]] 
L["Debug mode %s"] = "Modo de depuración %s"
L["Debug Mode (print to chat)"] = "Modo de depuración (imprimir al chat)"
L["Decimal Places"] = "Decimales"
--[[Translation missing --]]
--[[ L["Decimals"] = "Decimals"--]] 
L["Declined Text"] = "Texto de rechazado"
L["Deduplication"] = "Eliminación de duplicados"
L["Default"] = "Predeterminado"
L["Default (Slot Order)"] = "Predeterminado (orden de ranuras)"
L["Default Frame Level"] = "Nivel del marco por defecto"
L["Default Frame Strata"] = "Prioridad del marco por defecto"
L["Default Icon Size"] = "Tamaño de icono por defecto"
L["Default Scale"] = "Escala por defecto"
--[[Translation missing --]]
--[[ L["Default: %s"] = "Default: %s"--]] 
L["Defensive buffs from other players, like Pain Suppression or Blessing of Sacrifice."] = "Beneficios defensivos de otros jugadores, como Supresión de dolor o Bendición de sacrificio."
L["Defensive Filters"] = "Filtros defensivos"
L["Defensive Icon"] = "Icono defensivo"
L["Defensive Icon Alpha"] = "Opacidad del icono defensivo"
L["Defensive Icon Click-Through"] = "Clic a través de icono defensivo"
L["Defensive Icon Tooltips"] = "Descrip. emergentes de icono defensivo"
L["Defensives"] = "Defensivos"
L["Defensives:"] = "Defensivos:"
L["Del"] = "Eliminar"
L["Delete"] = "Borrar"
L["Delete Binding"] = "Eliminar atajo"
L["Delete binding for %s?"] = "¿Eliminar el atajo de %s?"
L["Delete Current Profile"] = "Eliminar perfil actual"
L["Delete Filter"] = "Eliminar filtro"
L["Delete filter \"%s\"? It will also be removed from every profile that uses it."] = "¿Eliminar el filtro \"%s\"? También se eliminará de todos los perfiles que lo utilicen."
L[ [=[Delete imported macro '%s'?
Any bindings using this macro will be removed.

(The original WoW macro will not be affected)]=] ] = [=[¿Eliminar la macro importada '%s'?
Se eliminarán todos los atajos que usen esta macro.

(La macro original en WoW no se verá afectada).]=]
L[ [=[Delete imported macro '%s'?
Any bindings using this macro will be removed.

(The original WoW macro will not be affected)]=] ] = [=[¿Eliminar la macro importada '%s'?
Se eliminarán todos los atajos que usen esta macro.

(La macro original en WoW no se verá afectada).]=]
L["Delete Layout"] = "Borrar diseño"
L["Delete layout \"%s\"?"] = "¿Borrar diseño \"%s\"?"
L["Delete Macro"] = "Eliminar macro"
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = [=[¿Eliminar la macro '%s'?
Se eliminarán todos los atajos que utilicen esta macro.]=]
L[ [=[Delete macro '%s'?
Any bindings using this macro will be removed.]=] ] = [=[¿Eliminar la macro '%s'?
Se eliminarán todos los atajos que utilicen esta macro.]=]
L["Delete preset \"%s\"? Anything using it reverts to Default."] = "¿Eliminar el preajuste \"%s\"? Todo lo que lo use volverá al valor predeterminado."
L["Delete Profile"] = "Eliminar perfil"
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = [=[¿Eliminar el perfil '%s'?

Esta acción no se puede deshacer. ]=]
L[ [=[Delete profile '%s'?

This cannot be undone.]=] ] = [=[¿Eliminar el perfil '%s'?

Esta acción no se puede deshacer. ]=]
L["Delete Step"] = "Borrar paso"
L["Delete Template"] = "Eliminar plantilla"
L["Delete template \"%s\"? Anything using it reverts to Default."] = "¿Eliminar la plantilla \"%s\"? Todo lo que la utilice volverá a la predeterminada."
L["Delete Text Element"] = "Eliminar elemento de texto"
L["Delete this text element?"] = "¿Eliminar este elemento de texto?"
L["Deleted Filter"] = "Filtro eliminado"
L["Deleted profile: %s"] = "Perfil eliminado: %s"
L["Demon Hunter"] = "Cazador de demonios"
--[[Translation missing --]]
--[[ L["Desaturate When Dead"] = "Desaturate When Dead"--]] 
L["Desaturate When Missing"] = "Quitar color si falta"
L["Description"] = "Descripción"
L["Description (optional)"] = "Descripción (opcional)"
--[[Translation missing --]]
--[[ L["Detach"] = "Detach"--]] 
--[[Translation missing --]]
--[[ L["Detached"] = "Detached"--]] 
--[[Translation missing --]]
--[[ L["Detached or attached, and latency (Player only)."] = "Detached or attached, and latency (Player only)."--]] 
L["Detailed"] = "Detallado"
L["dev build"] = "versión de desarrollo"
L["Dev tools (alpha/beta builds only)"] = "Herramientas de desarrollo (solo versiones alfa/beta)"
L["DF Chase"] = "Persecución de DF"
L["DF Dash"] = "Guiones de DF"
L["DF Flash"] = "Destello de DF"
L["DF Pixel"] = "Píxel de DF"
L["DF Proc"] = "Activación de DF"
L["DF Pulsate"] = "Pulsante de DF"
L["DF Smooth"] = "Suave de DF"
L["DF Stops"] = "Puntos de DF"
--[[Translation missing --]]
--[[ L["Diagonal Pattern"] = "Diagonal Pattern"--]] 
--[[Translation missing --]]
--[[ L["Diagonal Pattern + Gloss"] = "Diagonal Pattern + Gloss"--]] 
L["Dialog"] = "Diálogo"
L["Different color in pandemic window"] = "Color diferente durante la ventana de endémico"
--[[Translation missing --]]
--[[ L["Dim on Hover"] = "Dim on Hover"--]] 
--[[Translation missing --]]
--[[ L["Dims a priest's frame while they are in Spirit of Redemption, since heals cannot land on them."] = "Dims a priest's frame while they are in Spirit of Redemption, since heals cannot land on them."--]] 
L["Dims the frame underneath the wash so the dispel colour reads cleanly over a bright class colour or a busy health bar."] = "Oscurece el marco bajo el tinte para que el color de disipación se vea claramente sobre un color de clase brillante o una barra de salud recargada."
L["Direct API"] = "API Directa"
L["Direction"] = "Dirección"
L["Disable"] = "Desactivar"
L["Disable (set to false)"] = "Desactivar (establecer a falso)"
L["Disable Blizzard Party Frames"] = "Desactivar marcos de grupo de Blizzard"
L["Disable Blizzard Raid Frames"] = "Desactivar marcos de banda de Blizzard"
L["Disable Buffs"] = "Desactivar beneficios"
L["Disable in Combat"] = "Desactivar en combate"
L["Disable in PvP"] = "Desactivar en JcJ"
L["Disable Only While Flying"] = "Desactivar solo al volar"
L["Disable only while flying"] = "Desactivar solo al volar"
L["Disable Overlay"] = "Desactivar superposición"
L["Disable Test Mode"] = "Desactivar modo de prueba"
L["Disable this if you want to use the same profile"] = "Desactiva esto si quieres usar el mismo perfil"
L["Disable While Mounted"] = "Desactivar en montura"
L["Disable while mounted/flying"] = "Desactivar en montura/vuelo"
L["Disabled"] = "Desactivado"
L["disabled"] = "desactivado"
L["Disabled — WoW API Change"] = "Desactivado — Cambio en la API de WoW"
L[ [=[Disabling or enabling the Blizzard frames requires a UI reload to take full effect.

Reload now?]=] ] = [=[Desactivar o activar los marcos de Blizzard requiere recargar la interfaz para surtir efecto por completo.
 
¿Recargar ahora?]=]
L[ [=[Disabling or enabling the Blizzard frames requires a UI reload to take full effect.

Reload now?]=] ] = [=[Desactivar o activar los marcos de Blizzard requiere recargar la interfaz para surtir efecto por completo. 
 
¿Recargar ahora?]=]
L["Discovered"] = "Descubierto"
L["Disease"] = "Enfermedad"
--[[Translation missing --]]
--[[ L["Disease debuffs, whoever can dispel them."] = "Disease debuffs, whoever can dispel them."--]] 
--[[Translation missing --]]
--[[ L["Dismiss"] = "Dismiss"--]] 
L["Dispel"] = "Disipación"
L["Dispel Border Inset"] = "Margen interno del borde de disipación"
L["Dispel Detection"] = "Detección de disipación"
L["Dispel Overlay"] = "Superpos. disipación"
L["Dispel Overlay Alpha"] = "Opacidad de la superposición de disipación"
L["Dispel overlay binds and colour resolution"] = "Atajos y resolución de colores de la superposición de disipación"
L["Dispel Overlays"] = "Superposiciones de disipación"
L["Dispel Symbol"] = "Símbolo de disipación"
L["Dispel Text"] = "Texto de disipación"
--[[Translation missing --]]
--[[ L["Dispel Type"] = "Dispel Type"--]] 
L["Dispel Type Colors"] = "Colores por tipo de disipación"
L["Dispel Type Icon"] = "Icono de tipo de disipación"
--[[Translation missing --]]
--[[ L["Dispellable"] = "Dispellable"--]] 
L["Dispellable By Me"] = "Disipables por mí"
L["Dispellable By Me only lights up debuffs your current spec can actually remove. All Dispellable lights up every removable debuff, including ones for someone else to handle."] = "Disipables por mí solo resalta los perjuicios que tu especialización actual puede eliminar realmente. Todos los disipables resalta todos los perjuicios eliminables, incluidos los que debe gestionar otra persona."
L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled."] = [=[Disipables por mí: solo perjuicios que puedes disipar. 
Todos los disipables: cualquier perjuicio que pueda ser disipado.]=]
L["Dispellable By Me: only debuffs you can dispel. All Dispellable: any debuff that can be dispelled. Any Dispel Type: every debuff with a dispel type, even ones that cannot be dispelled."] = "Disipables por mí: solo perjuicios que puedes disipar. Todos los disipables: cualquier perjuicio que pueda ser disipado. Cualquier tipo de disipación: todos los perjuicios con un tipo de disipación, incluso los que no puedan ser disipados."
L["Dispellable Debuffs"] = "Perjuicios disipables"
--[[Translation missing --]]
--[[ L["Dispels"] = "Dispels"--]] 
L["Display"] = "Mostrar"
L["Display labels above or beside each raid group."] = "Muestra etiquetas encima o al lado de cada grupo de banda."
L["Display Mode"] = "Modo de visualización"
L["DISPLAYS"] = "VISUALIZACIONES"
L["Displays class-specific resources (Holy Power, Chi, Combo Points, Soul Shards, Arcane Charges, Essence) as colored pips on your player frame."] = "Muestra los recursos específicos de clase (Poder Sagrado, Chi, Puntos de combo, Fragmentos de alma, Cargas arcanas, Esencia) como indicadores de color en el marco de jugador."
--[[Translation missing --]]
--[[ L["Divine Spirit (Priest)"] = "Divine Spirit (Priest)"--]] 
L["DND"] = "NM"
L["Does NOT work in Mythic+ keystones. In combat, results may be slightly delayed."] = "NO funciona en piedras angulares de míticas+. En combate, los resultados pueden retrasarse ligeramente."
L["doesn't have a profile assigned."] = "no tiene un perfil asignado."
L["Done"] = "Hecho"
L["Don't show this warning again"] = "No mostrar esta advertencia de nuevo"
--[[Translation missing --]]
--[[ L["Dots Pattern"] = "Dots Pattern"--]] 
L["Down"] = "Abajo"
L["DPS"] = "DPS"
--[[Translation missing --]]
--[[ L["DPS Blessing"] = "DPS Blessing"--]] 
L["DPS Icon Path"] = "Ruta del icono de daño"
L["Drag"] = "Arrastrar"
L["Drag to move"] = "Arrastra para mover"
L["Drag to reorder groups. Top = first."] = "Arrastra para reordenar los grupos. Arriba = primero."
L["Drag to reorder. Top = first."] = "Arrastra para reordenar. Arriba = primero."
--[[Translation missing --]]
--[[ L["Draw a dragon gripping the end of the frame on elite, rare and boss units."] = "Draw a dragon gripping the end of the frame on elite, rare and boss units."--]] 
L["Draw above frame border"] = "Dibujar por encima del borde del marco"
--[[Translation missing --]]
--[[ L["Draw the glow around the portrait too when it sits beside the frame."] = "Draw the glow around the portrait too when it sits beside the frame."--]] 
L["Drop on an anchor point to move %s"] = "Suelta sobre un punto de anclaje para mover %s"
L["Drop on an anchor point to place %s"] = "Suelta sobre un punto de anclaje para colocar %s"
L["Druid"] = "Druida"
L["Dungeons"] = "Calabozos"
L["Duplicate"] = "Duplicar"
L["Duplicate Current"] = "Duplicar el actual"
L["Duplicated profile '%s' to '%s'."] = "Perfil duplicado '%s' a '%s'."
L["Duration"] = "Duración"
L["Duration & stack display"] = "Duración y visualización de acumulaciones"
L["Duration Anchor"] = "Anclaje de duración"
L["Duration Bar"] = "Barra de duración"
L["Duration Color"] = "Color de la duración"
L["Duration Font"] = "Fuente de la duración"
L["Duration Format"] = "Formato de duración"
L["Duration in seconds for the Pull Timer quick action."] = "Duración en segundos para la acción rápida del temporizador para iniciar combate."
L["Duration Offset X"] = "Desplazamiento X de la duración"
L["Duration Offset Y"] = "Desplazamiento Y de la duración"
L["Duration Outline"] = "Contorno de la duración"
L["Duration Position"] = "Posición de la duración"
L["Duration Scale"] = "Escala de la duración"
L["Duration Text"] = "Texto de duración"
L["Duration Text Color"] = "Color del texto de la duración"
L["Each display picks its own filters on its own page — the Buff Bar, the Defensive Icon, and Aura Designer groups. This line lists the ones using it now, across both Party and Raid."] = "Cada visualización elige sus propios filtros en su propia página — la barra de beneficios, el icono defensivo y los grupos del diseñador de auras. Esta línea muestra los que la utilizan ahora, tanto en grupo como en banda."
--[[Translation missing --]]
--[[ L["Each frame keeps its own size and style."] = "Each frame keeps its own size and style."--]] 
--[[Translation missing --]]
--[[ L["Each frame places it on its own. Moving it on one frame leaves the other alone."] = "Each frame places it on its own. Moving it on one frame leaves the other alone."--]] 
L["Echo to Chat"] = "Mostrar en el chat"
L["Edge Glow (All Sides)"] = "Brillo en los bordes (en todos los lados)"
L["Edit"] = "Editar"
L["Edit Binding"] = "Editar atajo"
--[[Translation missing --]]
--[[ L["Edit Cooldowns"] = "Edit Cooldowns"--]] 
L["Edit Copy"] = "Editar copia"
--[[Translation missing --]]
--[[ L["Edit in Mover"] = "Edit in Mover"--]] 
L["Edit Layout"] = "Editar diseño"
L["Edit Layout Range"] = "Editar rango de diseño"
--[[Translation missing --]]
--[[ L["Edit link"] = "Edit link"--]] 
L["Edit Macro"] = "Editar macro"
L["Edit Settings"] = "Editar config."
L["Edit Steps"] = "Editar pasos"
L["Edit this filter"] = "Editar este filtro"
--[[Translation missing --]]
--[[ L["Edit this list"] = "Edit this list"--]] 
L["Editing"] = "Editando"
L["Editing built-in filter"] = "Editando filtro integrado"
L["Editing custom filter"] = "Editando filtro personalizado"
L["Editing:"] = "Editando:"
L["Editing: %s"] = "Editando: %s"
L["Edits apply there too."] = "Los cambios también se aplican allí."
L["Effects"] = "Efectos"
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
L["Ellipsis"] = "Puntos suspensivos"
L["Ellipsis (...)"] = "Puntos suspensivos (...)"
L["Empty import string"] = "Cadena de importación vacía"
--[[Translation missing --]]
--[[ L["Empty Pip"] = "Empty Pip"--]] 
L["Enable"] = "Activar"
L["Enable (set to true)"] = "Activar (establecer a verdadero)"
L["Enable AFK Icon"] = "Activar icono de AUS"
L["Enable Alert When Expiring"] = "Activar aviso cuando vaya a expirar"
L["Enable Anyway"] = "Activar de todos modos"
L["Enable Aura Designer"] = "Activar diseñador de auras"
L["Enable BG Carrier Icon"] = "Activar icono de portador en CdB"
L["Enable Binding Tooltips"] = "Activar descripciones emergentes de atajos"
L["Enable Boss Debuffs"] = "Activar perjuicios de jefe"
L["Enable Buff Tooltips"] = "Activar descripciones emergentes de beneficios"
L["Enable Buff-Dropped Sound"] = "Activar sonido de beneficio perdido"
L["Enable Buffs"] = "Activar beneficios"
--[[Translation missing --]]
--[[ L["Enable Cast Bar"] = "Enable Cast Bar"--]] 
--[[Translation missing --]]
--[[ L["Enable Class Power"] = "Enable Class Power"--]] 
L["Enable Class Power Pips"] = "Activar indicadores de recurso de clase"
L["Enable Combat Icon"] = "Activar icono de combate"
L["Enable Custom Sorting"] = "Activar orden personalizado"
L["Enable Dead Fade"] = "Activar atenuación por muerte"
L["Enable Debuff Tooltips"] = "Activar descripciones emergentes de perjuicios"
L["Enable Debug Logging"] = "Activar registro de depuración"
L["Enable Defensive Icon"] = "Activar icono defensivo"
L["Enable Defensive Icon Tooltips"] = "Activar descrip. emergentes de icono defensivo"
L["Enable Dispel Overlay"] = "Activar la superposición de disipación"
L["Enable Duration Bar"] = "Activar barra de duración"
L["Enable Element-Specific Alpha"] = "Activar opacidad por cada elemento específico"
L["Enable Expiring"] = "Activar expiración"
L["Enable Expiring Indicators"] = "Activar indicadores de expiración"
L["Enable Frame Border Overlay"] = "Activar superposición de borde del marco"
--[[Translation missing --]]
--[[ L["Enable Frame Fade"] = "Enable Frame Fade"--]] 
L["Enable Frame Tooltips"] = "Activar descripciones emergentes de marcos"
L["Enable Group Labels"] = "Activar etiquetas de grupo"
L["Enable Heal Prediction"] = "Activar predicción de sanación"
L["Enable Health Threshold Fade"] = "Activar atenuación por umbral de salud"
L["Enable Leader Icon"] = "Activar icono de líder"
L["Enable Missing Buff Icon"] = "Activar icono de beneficio ausente"
L["Enable Missing Trigger"] = "Activar disparador de ausencia"
L["Enable Nicknames"] = "Activar apodos"
L["Enable Offscreen Nameplates"] = "Activar placas de nombre fuera de pantalla"
L["Enable Overlay"] = "Activar superposición"
L["Enable Party Frames"] = "Activar marcos de grupo"
L["Enable Permanent Mover"] = "Activar control de arrastre permanente"
L["Enable Personal Targeted Spells"] = "Activar hechizos dirigidos hacia ti"
L["Enable Pet Frames"] = "Activar marcos de mascota"
L["Enable Phased Icon"] = "Activar icono de faseado"
L["Enable Ping Icon"] = "Activar icono de marca"
--[[Translation missing --]]
--[[ L["Enable Power Infusion Helper"] = "Enable Power Infusion Helper"--]] 
L["Enable Raid Auto-Switching Layouts"] = "Activar cambio automático de diseños de banda"
L["Enable Raid Frames"] = "Activar marcos de banda"
L["Enable Raid Role Icon"] = "Activar icono de función en raid"
L["Enable Raid Target Icon"] = "Activar icono de objetivo de banda"
L["Enable Ready Check Icon"] = "Activar icono de comprobación de listos"
L["Enable Resource Bar"] = "Activar la barra de recursos"
L["Enable Resurrection Icon"] = "Activar icono de resurrección"
L["Enable Resurrection Icon Tooltips"] = "Activar d. emergentes de icono de resurrección"
L["Enable Sound Alert"] = "Activar alerta de sonido"
L["Enable Spec Auto-Switch"] = "Activar cambio automático por especialización"
L["Enable Stack-Gained Sound"] = "Activar sonido de acumulación obtenida"
L["Enable Status Text"] = "Activar texto de estado"
L["Enable Summon Icon"] = "Activar icono de invocar"
L["Enable Target Marker Icon"] = "Activar icono de objetivo de banda"
--[[Translation missing --]]
--[[ L["Enable Targeted List"] = "Enable Targeted List"--]] 
L["Enable Targeted Spells"] = "Activar hechizos dirigidos"
L["Enable Test Mode"] = "Activar modo de prueba"
L["Enable Text Designer"] = "Activar diseñador de textos"
L["Enable the checkbox above to use"] = "Activa la casilla de verificación superior para utilizarlo"
L["Enable those only while reproducing a layout or sorting bug."] = "Actívalos solo mientras reproduces un error de diseño u ordenación."
L["Enable Vehicle Icon"] = "Activar icono de vehículo"
L["enabled"] = "activado"
L["Enabled"] = "Activado"
L["Enabled filters are combined â buffs matching any selected filter will be shown."] = "Los filtros activados se combinan \\226\\128\\148 se mostrarán los beneficios que coincidan con cualquiera de los filtros seleccionados."
L["Enabled filters are combined â debuffs matching any selected filter will be shown."] = "Los filtros activados se combinan \\226\\128\\148 se mostrarán los perjuicios que coincidan con cualquiera de los filtros seleccionados."
L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = [=[Activado: Jugadores organizados en grupos de banda (1-8).
Desactivado: Todos los jugadores en una única cuadrícula plana.]=]
L[ [=[Enabled: Players organized by raid groups (1-8).
Disabled: All players in one flat grid.]=] ] = [=[Activado: Jugadores organizados en grupos de banda (1-8).
Desactivado: Todos los jugadores en una única cuadrícula plana.]=]
L[ [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=] ] = [=[Activar o desactivar un sistema de marcos requiere recargar la interfaz para que los cambios surtan efecto.

¿Recargar ahora?]=]
L[ [=[Enabling or disabling a frame mode requires a UI reload to take effect.

Reload now?]=] ] = [=[Activar o desactivar un sistema de marcos requiere recargar la interfaz para que los cambios surtan efecto. 

¿Recargar ahora?]=]
L["End"] = "Final"
L["END"] = "FIN"
L["End (Right/Bottom)"] = "Final (Derecha/Abajo)"
L["End of Group"] = "Al final del grupo"
L["Ends with"] = "Termina en"
L["Ends with: matches any character whose name ends with this text."] = "Termina en: coincide con cualquier personaje cuyo nombre termine con este texto."
L["Energy"] = "Energía"
L["Enter a layout name"] = "Introduce un nombre de diseño"
L["Enter a profile name"] = "Introduce un nombre de perfil"
L["Enter a spell name above..."] = "Introduce el nombre del hechizo arriba..."
L["Enter a valid spell ID."] = "Introduce un identificador de hechizo válido."
L["Enter any spell ID for range checking. Press Enter to apply. Leave empty to use dropdown selection."] = "Introduce cualquier identificador de hechizo para comprobar su alcance. Pulsa Intro para aplicar. Deja el espacio en blanco para usar la entrada seleccionada en el desplegable."
L["Enter name for copy of '%s':"] = "Introduce el nombre para la copia de '%s':"
L["Enter new name for '%s':"] = "Introduce un nuevo nombre para '%s':"
L["Enter new profile name:"] = "Introduce el nuevo nombre de perfil:"
L["Enter WoW texture paths (file extensions are stripped automatically). Leave empty to use DF Icons as fallback."] = "Introduce las rutas de las texturas de WoW (las extensiones de archivo se eliminan automáticamente). Déjalo en blanco para usar los iconos de DF como alternativa."
L["Equipment Slots"] = "Ranuras de equipo"
L["Error: %s"] = "Error: %s"
L["Errors Only"] = "Solamente errores"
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
L["Evoker"] = "Evocador"
L["Exact name"] = "Nombre exacto"
L["Exact: matches only this character. Add a realm as Name-Realm."] = "Exacto: coincide solo con este personaje. Añade el reino como Nombre-Reino."
L["Exclamation Mark"] = "Signo de exclamación"
L["Exclude Self"] = "Excluirse a uno mismo"
L["Exit Editing"] = "Salir de edición"
--[[Translation missing --]]
--[[ L["Expand All"] = "Expand All"--]] 
L["Expand sections to toggle features. Click label text to jump to its settings page."] = "Expande las secciones para activar o desactivar caracteristicas. Haz clic en el texto de una etiqueta para ir a su página de configuración."
L["Expiration"] = "Expiración"
L["Expiration and Pandemic are both set to Tint. They cover the same area, so only one will ever be seen."] = "Expiración y endémico están configurados como tinte. Cubren la misma zona, por lo que solo se verá uno."
L["Expiration and Pandemic both draw a border at this inset. Give one of them a different Inset to show both at once."] = "Expiración y endémico dibujan un borde en este margen interno. Establece a uno de ellos un margen interno diferente para mostrar ambos a la vez."
L["Expire Alert"] = "Alerta de expiración"
L["Expiring"] = "Expiración"
L["Expiring Alpha"] = "Opacidad cuando vaya a expirar"
L["Expiring Alpha Override"] = "Sobrescribir opacidad cuando vaya a expirar"
L["Expiring Animation"] = "Animación cuando vaya a expirar"
L["Expiring Animation Frequency"] = "Frecuencia de animación cuando vaya a expirar"
L["Expiring Border Alpha"] = "Opacidad cuando vaya a expirar"
L["Expiring Border Color"] = "Color del borde cuando vaya a expirar"
L["Expiring Border Inset"] = "Margen interior del borde cuando vaya a expirar"
L["Expiring Border Thickness"] = "Grosor del borde cuando vaya a expirar"
L["Expiring Color"] = "Color cuando vaya a expirar"
L["Expiring Color Override"] = "Sobrescribir color cuando vaya a expirar"
L["Expiring Effects"] = "Efectos cuando vaya a expirar"
L["Expiring Fill Color"] = "Color de relleno cuando vaya a expirar"
L["Expiring Indicator"] = "Indicador de expiración"
L["Expiring indicator tracks the trigger with the least time remaining."] = "El indicador de expiración sigue el efecto con menor tiempo restante."
L["Expiring indicator tracks the trigger with the most time remaining."] = "El indicador de expiración sigue el efecto con mayor tiempo restante."
L["Expiring Threshold (%)"] = "Umbral de expiración (%)"
L["Expiring Threshold (seconds)"] = "Umbral de expiración (segundos)"
L["Export"] = "Exportar"
L["Export Failed"] = "Error al exportar"
L["Export failed. Please try again or check for errors."] = "Error al exportar. Inténtalo de nuevo o comprueba si hay errores."
L["Export failed: %s"] = "Error al exportar: %s"
L["Export Filter"] = "Exportar filtro"
L["Export for"] = "Exportar para"
L["Export Profile"] = "Exportar perfil"
L["Export Settings"] = "Exportar configuración"
L["Export Wizard"] = "Asistente de exportación"
--[[Translation missing --]]
--[[ L["Exports your active click-cast profile: %s"] = "Exports your active click-cast profile: %s"--]] 
L["External"] = "Externos"
L["External API callback fires (OnFramesSorted, etc.)"] = "Disparos de retorno de llamada de la API externa (OnFramesSorted, etc.)"
L["External Defensives"] = "Defensivos externos"
L["Externals First"] = "Externos primero"
L["Externals First: defensives cast on this player by others show first, their own last. Most Urgent: soonest to expire first."] = "Externos primero: los defensivos lanzados sobre este jugador por otros aparecen primero y los propios al final. Más urgente: primero el que vaya a expirar antes."
L["Faction"] = "Facción"
--[[Translation missing --]]
--[[ L["Fade Color"] = "Fade Color"--]] 
L["Fade frames or elements when a unit's health is above the set threshold (e.g. 100% or 80%)."] = "Atenúa los marcos o elementos cuando la salud de una unidad supere el umbral establecido (por ejemplo, 100% u 80%)."
L["Fade Out Duration"] = "Duración de la atenuación"
--[[Translation missing --]]
--[[ L["Fade Spirit of Redemption"] = "Fade Spirit of Redemption"--]] 
--[[Translation missing --]]
--[[ L["Fade the portrait while the mouse is over the frame, so text shown on hover reads over it."] = "Fade the portrait while the mouse is over the frame, so text shown on hover reads over it."--]] 
--[[Translation missing --]]
--[[ L["Fade the Zs in and out. Off shows them still."] = "Fade the Zs in and out. Off shows them still."--]] 
--[[Translation missing --]]
--[[ L["Fade When Out of Range"] = "Fade When Out of Range"--]] 
L["Fading"] = "Atenuar"
--[[Translation missing --]]
--[[ L["Failed"] = "Failed"--]] 
L["Failed to decode import data"] = "No se han podido descodificar los datos de importación"
L["Failed to install hook (already hooked or API not available)"] = "No se ha podido instalar el enganche (ya instalado o API no disponible)"
L["Favourite"] = "Favorito"
L["FD"] = "Fingir"
--[[Translation missing --]]
--[[ L["Fill and Cover Corners"] = "Fill and Cover Corners"--]] 
--[[Translation missing --]]
--[[ L["Fill and Cover Corners needs the innermost ring's Gap at 0. Until then the model is fitted inside."] = "Fill and Cover Corners needs the innermost ring's Gap at 0. Until then the model is fitted inside."--]] 
L["Fill Color"] = "Color de relleno"
--[[Translation missing --]]
--[[ L["Fill counter-clockwise."] = "Fill counter-clockwise."--]] 
L["Fill Direction"] = "Dirección de relleno"
L["Fill Pulsate"] = "Relleno pulsante"
--[[Translation missing --]]
--[[ L["Fills in the layers below with a ready-made look, which you can then adjust. It does not change the bar's own texture or colour."] = "Fills in the layers below with a ready-made look, which you can then adjust. It does not change the bar's own texture or colour."--]] 
L["Filter"] = "Filtro"
L["Filter Designer"] = "Diseñador de filtros"
L["Filter Group"] = "Grupo de filtros"
L["Filter Groups and Debuff Groups. Their icons come from a filter rather than being placed one by one, so a tooltip is the only way to see what each one is."] = "Grupos de filtros y grupos de perjuicios. Sus iconos proceden de un filtro en lugar de colocarse uno a uno, por lo que una descripción emergente es la única forma de ver qué contiene cada uno."
--[[Translation missing --]]
--[[ L["Filter imported: %s. Find it in the Filter Designer."] = "Filter imported: %s. Find it in the Filter Designer."--]] 
L["Filter Name"] = "Nombre del filtro"
L["Filter registry: custom filter import, scrub and reference rewrites"] = "Registro de filtros: importación de filtros personalizados, limpieza y reescritura de referencias"
--[[Translation missing --]]
--[[ L["Filter: %s"] = "Filter: %s"--]] 
--[[Translation missing --]]
--[[ L["Filters"] = "Filters"--]] 
L["FILTERS"] = "FILTROS"
L["Finish"] = "Finalizar"
--[[Translation missing --]]
--[[ L["Finish editing the auto layout first."] = "Finish editing the auto layout first."--]] 
--[[Translation missing --]]
--[[ L["First frame"] = "First frame"--]] 
--[[Translation missing --]]
--[[ L["First Name"] = "First Name"--]] 
--[[Translation missing --]]
--[[ L["First Name + Last Initial"] = "First Name + Last Initial"--]] 
L["First Party Frame"] = "Primer marco de grupo"
L["First question"] = "Primera pregunta"
L["First Raid Frame"] = "Primer marco de banda"
L["First Unit"] = "Primera unidad"
--[[Translation missing --]]
--[[ L["Fit Inside"] = "Fit Inside"--]] 
--[[Translation missing --]]
--[[ L["Fit to Bar"] = "Fit to Bar"--]] 
--[[Translation missing --]]
--[[ L["FIX"] = "FIX"--]] 
L["Fixed"] = "Fijo"
L["Fixed at 20 players (Mythic)"] = "Fijado a 20 jugadores (Mítico)"
--[[Translation missing --]]
--[[ L["Fixed Health"] = "Fixed Health"--]] 
L["Flash"] = "Destello"
L["Flash Speed"] = "Velocidad del destello"
--[[Translation missing --]]
--[[ L["Flat"] = "Flat"--]] 
L["Flat Grid Settings"] = "Configuración de cuadrícula plana"
L["Flat raid layout and sorting"] = "Diseño de banda plano y ordenación"
--[[Translation missing --]]
--[[ L["Flipped left to right. If it sits on %s's left, it sits on %s's right, and growth directions reverse. Up and down stay the same."] = "Flipped left to right. If it sits on %s's left, it sits on %s's right, and growth directions reverse. Up and down stay the same."--]] 
L["Floating Bar"] = "Barra flotante"
L["Floating Bar Anchor"] = "Anclaje de la barra flotante"
L["Floating Bar Position"] = "Posición de la barra flotante"
L["Focus"] = "Enfoque"
--[[Translation missing --]]
--[[ L["FOCUS"] = "FOCUS"--]] 
L["Focus → Mouseover → Target"] = "Foco → Pasar el mouse → Objetivo"
--[[Translation missing --]]
--[[ L["Focus Target"] = "Focus Target"--]] 
--[[Translation missing --]]
--[[ L["Focus Target can only be Blizzard when Focus is."] = "Focus Target can only be Blizzard when Focus is."--]] 
L["Follow"] = "Seguir"
--[[Translation missing --]]
--[[ L["Follow the Frame"] = "Follow the Frame"--]] 
--[[Translation missing --]]
--[[ L["Follow Triggers"] = "Follow Triggers"--]] 
--[[Translation missing --]]
--[[ L["Following the Triggers tab. Changing one of these stops that."] = "Following the Triggers tab. Changing one of these stops that."--]] 
L["Follows one of your filters"] = "Sigue uno de tus filtros"
L["Font"] = "Fuente"
L["Font Outline"] = "Contorno de fuente"
L["Font Settings"] = "Configuración de fuente"
L["Font settings for icons displayed as text (Summon, Res, AFK, etc.)"] = "Configuración de fuentes para los iconos que se muestran como texto (Invocar, Resurrección, AUS, etc.)"
L["Font Size"] = "Tamaño de fuente"
L["Font sizes are not changed. Adjust sizes in each element's page."] = "Los tamaños de fuente no cambian. Ajusta los tamaños en la página de cada elemento."
L["Font used for this settings panel. Does not affect in-game frame text — use the Health Text, Name Text, and Status Text pages for those."] = "Fuente usada para este panel de configuración. No afecta al texto de los marcos en el juego — usa las páginas de Texto de salud, Texto del nombre y Texto de estado para eso."
L["Font used for this settings panel. Does not affect in-game frame text — use the Text Designer for those."] = "Fuente usada para este panel de configuración. No afecta al texto de los marcos en el juego — usa el diseñador de texto para eso."
--[[Translation missing --]]
--[[ L["Fonts"] = "Fonts"--]] 
--[[Translation missing --]]
--[[ L["Fonts, colors and integrations"] = "Fonts, colors and integrations"--]] 
L["for all your loadouts."] = "para todas tus selecciones."
L["For expiry colour, set the %s in Appearance."] = "Para el color de expiración, configura %s en apariencia."
L["For expiry colour, set the %s in Texture & Colors."] = "Para el color de expiración, configura %s en textura y colores."
L["For items/macros that need @cursor, @mouseover, etc. Consumes the keybind and prevents action bar use."] = "Para objetos/macros que requieren @cursor, @mouseover, etc. Consume el atajo y evita su uso en la barra de acción."
L["For nameplates & world units. %sDoes not work with action bar binds.%s"] = "Para placas de nombre y unidades del mundo. %sNo funciona con las combinaciones de teclas de la barra de acciones.%s"
--[[Translation missing --]]
--[[ L["For NPCs Use"] = "For NPCs Use"--]] 
L["Format"] = "Formato"
L["Frame"] = "Marco"
L["Frame Alpha"] = "Opacidad del marco"
L["Frame Alpha (Above Threshold)"] = "Opacidad del marco (por encima del umbral)"
L["Frame Alpha (Out of Range)"] = "Opacidad del marco (fuera de alcance)"
L["Frame Alpha (Out of Range, In Combat)"] = "Opacidad del marco (fuera de alcance, en combate)"
L["Frame Alpha (Out of Range, Out of Combat)"] = "Opacidad del marco (fuera de alcance, fuera de combate)"
--[[Translation missing --]]
--[[ L["Frame Alpha (Spirit of Redemption)"] = "Frame Alpha (Spirit of Redemption)"--]] 
L["Frame Border Overlay"] = "Superposición de borde del marco"
L["Frame Count"] = "Número de marcos"
L["Frame Display"] = "Visualización del marco"
L["Frame Fade"] = "Atenuación de marco"
L["Frame Growth"] = "Crecimiento del marco"
L["Frame Height"] = "Altura de marco"
L["Frame Layout"] = "Diseño de marcos"
L["Frame Level"] = "Nivel del marco"
L["Frame Level Offset"] = "Desplazamiento del nivel del marco"
L["Frame Modes"] = "Sistemas de marcos"
L["Frame opacity when health is above the threshold."] = "Opacidad del marco cuando la salud está por encima del umbral."
L["Frame opacity while you are out of combat. The preview shows this value while you configure it."] = "Opacidad del marco cuando estás fuera de combate. La vista previa muestra este valor mientras lo configuras."
L["Frame Padding"] = "Espaciado interno de marcos"
L["FRAME PREVIEW"] = "PREVISUALIZACIÓN DEL MARCO"
L["Frame Scale"] = "Escala del marco"
L["Frame Size"] = "Tamaño del marco"
L["Frame size, spacing, growth direction, container resize"] = "Tamaño de marco, espaciado, dirección de crecimiento y redimensionamiento del contenedor"
--[[Translation missing --]]
--[[ L["Frame Source"] = "Frame Source"--]] 
L["Frame Spacing"] = "Espaciado entre marcos"
L["Frame Strata"] = "Prioridad del marco"
L["Frame Style"] = "Estilo de marco"
L["Frame Tooltips"] = "Descripciones emergentes de marcos"
L["Frame Type"] = "Tipo de marco"
L["Frame Width"] = "Anchura de marco"
L["Frame-Level Effect"] = "Efecto a nivel de marco"
L["FRAME-LEVEL EFFECTS"] = "EFECTOS A NIVEL DE MARCO"
--[[Translation missing --]]
--[[ L["Frames"] = "Frames"--]] 
L["Frames & Layout"] = "Marcos y diseños"
--[[Translation missing --]]
--[[ L["Frames are unlocked"] = "Frames are unlocked"--]] 
L["Frames centered on screen."] = "Marcos centrados en pantalla."
L["Frames Grow From"] = "Los marcos crecerán desde el"
L["Frames locked."] = "Marcos bloqueados."
L["Frames unlocked. Drag to move, right-click to lock."] = "Marcos desbloqueados. Arrastra para mover, haz clic derecho para bloquear."
L["Frames: %s"] = "Marcos: %s"
L[ [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=] ] = [=[Se ha detectado el addon FrameSort. Actívalo para que FrameSort controle el orden de los marcos.

%sExperimental:%s Esta función es nueva y puede que no funcione a la perfección en todos los casos. Por favor, informa de cualquier problema.]=]
L[ [=[FrameSort addon detected. Enable to let FrameSort control frame ordering.

%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues.]=] ] = [=[Se ha detectado el addon FrameSort. Actívalo para que FrameSort controle el orden de los marcos.

%sExperimental:%s Esta función es nueva y puede que no funcione a la perfección en todos los casos. Por favor, informa de cualquier problema.]=]
L["FrameSort addon integration"] = "Integración con el addon FrameSort"
L["FrameSort Integration"] = "Integración con FrameSort"
--[[Translation missing --]]
--[[ L["Friendly"] = "Friendly"--]] 
L["Friendly Boss NPCs"] = "PNJs de jefe amistosos"
L["Friendly Only"] = "Solamente amistosos"
L["Friends"] = "Amigos"
L["From a Filter"] = "Desde un filtro"
--[[Translation missing --]]
--[[ L["From Any Player"] = "From Any Player"--]] 
L["From Center"] = "Desde el centro"
L["Full"] = "Completo"
--[[Translation missing --]]
--[[ L["Full changelog"] = "Full changelog"--]] 
L["Full customisation. Does not cover boss debuffs (private auras)."] = "Personalización completa. No cubre los perjuicios de jefe (auras privadas)."
L["Full Frame"] = "Todo el marco"
--[[Translation missing --]]
--[[ L["Full Name"] = "Full Name"--]] 
L["Fully Combat Safe: Frames will update normally during combat."] = "Totalmente seguro en combate: Los marcos se actualizarán con normalidad durante el combate."
L["Fury"] = "Furia"
L["G1"] = "G1"
L["Gaining Aggro Text"] = "Texto al ganar amenaza"
L["Game Default"] = "Predeterminado por el juego"
L["Gap"] = "Separación"
L["Gap between one column of groups and the column beside it."] = "Espacio entre una columna de grupos y la columna contigua."
L["Gap between one group and the next along the same row."] = "Espacio entre un grupo y el siguiente en la misma fila."
L["Gap between one group and the next down the same column."] = "Espacio entre un grupo y el siguiente en la misma columna."
L["Gap between one row of groups and the row below it."] = "Espacio entre una fila de grupos y la fila inferior."
L["Gap Between Pips"] = "Espacio entre indicadores"
L["General"] = "General"
L["General Import"] = "Importación general"
L["General Imports"] = "Importaciones generales"
L["Generate Export String"] = "Generar cadena de exportación"
L["Gets its own independent border overlay. Multiple custom borders can be visible at the same time."] = "Obtiene su propio borde independiente. Se pueden mostrar varios bordes personalizados al mismo tiempo."
L["Ghost"] = "Fantasma"
L["Give this aura its own border"] = "Dar a esta aura su propio borde"
L["Global"] = "Global"
--[[Translation missing --]]
--[[ L["GLOBAL"] = "GLOBAL"--]] 
L["Global Defaults"] = "Valores predeterminados globales"
L["Global Font Settings"] = "Configuración global de fuentes"
L["Global Fonts"] = "Fuentes globales"
L["Global Frame Fade"] = "Atenuación global de marco"
L["Global Keybind:"] = "Atajo global:"
L["Global: "] = "Global: "
--[[Translation missing --]]
--[[ L["Global: %s"] = "Global: %s"--]] 
--[[Translation missing --]]
--[[ L["Gloss"] = "Gloss"--]] 
L["Glow"] = "Brillar"
L["Glow (ADD)"] = "Brillo (AÑADIR)"
L["Glow Alpha"] = "Opacidad del brillo"
L["Glow Color"] = "Color de brillo"
--[[Translation missing --]]
--[[ L["Glow Important Spells"] = "Glow Important Spells"--]] 
L["Glow Style"] = "Estilo de brillo"
L["Glyph"] = "Glifo"
L["Go Back"] = "Volver atrás"
L["Goes to: %s"] = "Va a: %s"
L["Gradient"] = "Degradado"
L["Gradient Color Alpha"] = "Opacidad del color de degradado"
L["Gradient Direction"] = "Dirección del degradado"
L["Gradient End Color"] = "Color final del degradado"
L["Gradient End Colour"] = "Color final del degradado"
L["Gradient Intensity"] = "Intensidad del degradado"
L["Gradient Opacity"] = "Opacidad del degradado"
L["Gradient Position"] = "Posición del degradado"
L["Gradient Size"] = "Tamaño del degradado"
L["Gradient Start Color"] = "Color inicial del degradado"
L["Gradient Start Colour"] = "Color inicial del degradado"
L["Gray"] = "Gris"
L["Green"] = "Verde"
L["Grid"] = "Cuadrícula"
L["Grid Alignment"] = "Alineación de cuadrícula"
L["Grid Layout"] = "Diseño de cuadrícula"
--[[Translation missing --]]
--[[ L["Grid Pattern"] = "Grid Pattern"--]] 
L["Grid Size"] = "Tamaño de la cuadrícula"
L["Group"] = "Grupo"
L["Group %d"] = "Grupo %d"
L["Group %d Slot %d"] = "Grupo %d, ranura %d"
L["Group %d Slot %d (header)"] = "Grupo %d, ranura %d (encabezado)"
L["Group 1"] = "Grupo 1"
L["Group Alignment"] = "Alineación de grupos"
L["Group composition changes, throttling, sorting decisions"] = "Cambios en la composición del grupo, limitaciones y decisiones de ordenación"
L["Group Display Order"] = "Orden de visualización del grupo"
L["Group Frames"] = "Marcos de grupo"
L["Group Labels"] = "Etiquetas de grupo"
L[ [=[Group labels are not available in Flat Grid layout.

Enable 'Use Group-Based Layout' in Frame settings
to use group labels.]=] ] = [=[Las etiquetas de grupo no están disponibles en el diseño de cuadrícula plana.

Activa la opción "Usar diseño basado en grupos" en la configuración de marco para usar las etiquetas de grupo.]=]
L[ [=[Group labels are not available in Flat Grid layout.

Enable 'Use Group-Based Layout' in Frame settings
to use group labels.]=] ] = [=[Las etiquetas de grupo no están disponibles en el diseño de cuadrícula plana.

Activa la opción "Usar diseño basado en grupos" en la configuración de marco para usar las etiquetas de grupo.]=]
L[ [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=] ] = [=[Las etiquetas de grupo solo están disponibles para marcos de banda.

Cambia al modo banda usando el botón en la parte superior del panel de configuración para configurar las etiquetas de grupo.]=]
L[ [=[Group labels are only available for raid frames.

Switch to Raid mode using the toggle at the top
of the settings panel to configure group labels.]=] ] = [=[Las etiquetas de grupo solo están disponibles para marcos de banda.

Cambia al modo banda usando el botón en la parte superior del panel de configuración para configurar las etiquetas de grupo.]=]
L["Group Layout Settings"] = "Configuración de diseño de grupos"
L["GROUP NAME"] = "NOMBRE DEL GRUPO"
L["Group Number"] = "Número de grupo"
L["Group Position"] = "Posición del grupo"
--[[Translation missing --]]
--[[ L["Group Roles"] = "Group Roles"--]] 
L["Group Roster"] = "Lista de grupo"
L["Group Settings"] = "Configuración de grupo"
L["Group Spacing"] = "Espaciado de grupo"
L["Group Visibility"] = "Visibilidad de grupo"
L["Group X Offset"] = "Desplazamiento X del grupo"
L["Group Y Offset"] = "Desplazamiento Y del grupo"
L["Groups"] = "Grupos"
L["Groups Anchor"] = "Anclaje de grupos"
L["Groups Before Wrap"] = "Grupos antes de ajustar"
L["Groups Grow From"] = "Los grupos crecerán desde el"
L["Groups of debuffs picked by category — boss, crowd control, dispellable and so on — rather than one spell at a time."] = "Grupos de perjuicios seleccionados por categoría — jefe, control de masas, disipables, etc. — en lugar de un hechizo cada vez."
L["Groups Per Column"] = "Grupos por columna"
L["Groups Per Row"] = "Grupos por fila"
--[[Translation missing --]]
--[[ L["Groups without assigned roles show everyone."] = "Groups without assigned roles show everyone."--]] 
L["Grow"] = "Crecimiento"
L["GROWTH"] = "CRECIMIENTO"
L["Growth"] = "Crecimiento"
L["Growth Direction"] = "Dirección de crecimiento"
L["GUI reset to default size, scale, and position."] = "La interfaz gráfica de usuario se restableció a su tamaño, escala y posición predeterminados."
L["Guided setup for configuring which buffs and debuffs appear on your frames."] = "Configuración guiada para definir qué beneficios y perjuicios aparecen en tus marcos."
L["Guided setup for the frame border overlay that highlights boss debuffs."] = "Guía de configuración para la superposición de borde del marco que resalta los perjuicios de jefe."
L["Guild"] = "Hermandad"
--[[Translation missing --]]
--[[ L["Half"] = "Half"--]] 
L["Handle Color"] = "Color del control de arrastre"
L["Handle Height"] = "Altura del control de arrastre"
L["Handle is invisible until you hover over it. Fades in and out smoothly."] = "El control de arrastre es invisible hasta que pasas el cursor sobre él. Aparece y desaparece suavemente."
L["Handle Position"] = "Posición del control de arrastre"
L["Handle Width"] = "Anchura del control de arrastre"
L["Harmful"] = "Dañinos"
L["Has Aggro Text"] = "Texto cuando tiene amenaza"
--[[Translation missing --]]
--[[ L["Have a Hostile Target"] = "Have a Hostile Target"--]] 
--[[Translation missing --]]
--[[ L["Have a Target"] = "Have a Target"--]] 
L[ [=[Having multiple click-casting addons enabled
may cause conflicts and unexpected behavior.

%sUse at your own risk!%s]=] ] = [=[Tener varios addons de lanzamiento por clic activados puede causar conflictos y un comportamiento inesperado.

%s¡Utilízalo bajo tu propia responsabilidad!%s]=]
L[ [=[Having multiple click-casting addons enabled
may cause conflicts and unexpected behavior.

%sUse at your own risk!%s]=] ] = [=[Tener varios addons de lanzamiento por clic activados puede causar conflictos y un comportamiento inesperado.

%s¡Utilízalo bajo tu propia responsabilidad!%s]=]
L["Having trouble with buffs or debuffs? Run the setup wizard for guided help."] = "¿Tienes problemas con los beneficios y perjuicios? Ejecuta el asistente de configuración para obtener ayuda guiada."
L["Header show/hide and state-driver changes"] = "Cambios de mostrar/ocultar encabezado y controlador de estado"
L["Heal Absorb"] = "Absorción de sanación"
L["Heal Absorb Amount"] = "Cantidad de absorción de sanación"
L["Heal Prediction"] = "Predicción sanación"
L["Heal Prediction Color"] = "Color de la predicción de sanación"
L["Healer"] = "Sanador"
--[[Translation missing --]]
--[[ L["Healer Blessing"] = "Healer Blessing"--]] 
L["Healer Icon Path"] = "Ruta del icono de sanador"
L["Healers"] = "Sanadores"
L["Healing"] = "Sanación"
L["Health"] = "Salud"
L["Health Bar"] = "Barra de salud"
L["Health Bar Alpha"] = "Opacidad de la barra de salud"
L["Health Bar Color"] = "Color de la barra de salud"
L["Health Bar Texture"] = "Textura de la barra de salud"
L["Health bar value writes, including Reduced Max Health"] = "Escrituras de valores de la barra de salud, incluida salud máxima reducida"
--[[Translation missing --]]
--[[ L["Health colour mode, so Target can colour by reaction."] = "Health colour mode, so Target can colour by reaction."--]] 
L["Health Deficit"] = "Déficit de salud"
L["Health Format"] = "Formato de la salud"
L["Health Gradient"] = "Degradado de salud"
L["Health Text"] = "Texto de salud"
L["Health Text Alpha"] = "Opacidad del texto de salud"
L["Health Text Anchor"] = "Anclaje del texto de salud"
L["Health Text Color"] = "Color del texto de salud"
L["Health Threshold (%)"] = "Umbral de salud (%)"
L["Health Threshold Fading"] = "Atenuar por umbral de salud"
L["Health X Offset"] = "Desplazamiento X de la salud"
L["Health Y Offset"] = "Desplazamiento Y de la salud"
L["Height"] = "Altura"
L["Height / Thickness"] = "Altura / Grosor"
--[[Translation missing --]]
--[[ L["Height, colours, texture, interrupt marker."] = "Height, colours, texture, interrupt marker."--]] 
--[[Translation missing --]]
--[[ L["Height, texture, colours, background."] = "Height, texture, colours, background."--]] 
--[[Translation missing --]]
--[[ L["Height, texture, colours."] = "Height, texture, colours."--]] 
--[[Translation missing --]]
--[[ L["Hello, %s"] = "Hello, %s"--]] 
L["Helpful"] = "Beneficiosos"
L["Here's what we'll set up:"] = "Esto es lo que vamos a configurar:"
L["Hex"] = "Hexadecimal"
L["Hidden"] = "Oculto"
--[[Translation missing --]]
--[[ L["Hide"] = "Hide"--]] 
L["Hide % Symbol"] = "Ocultar el símbolo %"
L["Hide Above (seconds)"] = "Ocultar por encima (segundos)"
L["Hide Above Threshold"] = "Ocultar por encima del umbral"
--[[Translation missing --]]
--[[ L["Hide and Reload"] = "Hide and Reload"--]] 
L["Hide Auras"] = "Ocultar auras"
L["Hide Blizzard Party Frames"] = "Ocultar los marcos de grupo de Blizzard"
--[[Translation missing --]]
--[[ L["Hide Blizzard Player Cast Bar"] = "Hide Blizzard Player Cast Bar"--]] 
L["Hide Blizzard Player Frame"] = "Ocultar el marco de jugador de Blizzard"
L["Hide Blizzard Raid Frames"] = "Ocultar marcos de banda de Blizzard"
L["Hide buffs from the buff bar when they are already displayed by the Defensive Bar or Aura Designer."] = "Oculta los beneficios de la barra de beneficios cuando ya se muestren en la barra defensiva o en el diseñador de auras."
L["Hide buffs whose total duration is longer than the threshold - e.g. hour-long food and flask buffs. Buffs with no duration (permanent auras) are also hidden while this is on."] = "Oculta los beneficios cuya duración total sea superior al umbral, por ejemplo, beneficios de comida y frascos. Los beneficios sin duración (auras permanentes) también se ocultan mientras esto esté activado."
L["Hide buffs with no duration, such as auras that last until cancelled. Hide Long Buffs also hides these while it is on."] = "Oculta los beneficios sin duración, como las auras que duran hasta que se cancelan. Ocultar beneficios largos también los oculta mientras esté activado."
L["Hide Casts Targeting You"] = "Ocultar lanzamientos dirigidos a ti"
L["Hide Cooldown Swipe"] = "Ocultar barrido de reutilización"
L["Hide debuffs whose total duration is longer than the threshold. Debuffs with no duration (permanent auras) are also hidden while this is on."] = "Oculta los perjuicios cuya duración total sea superior al umbral. Los perjuicios sin duración (auras permanentes) también se ocultan mientras esto esté activado."
--[[Translation missing --]]
--[[ L["Hide debuffs with no duration, such as auras that last until cancelled. Hide Long Debuffs also hides these while it is on."] = "Hide debuffs with no duration, such as auras that last until cancelled. Hide Long Debuffs also hides these while it is on."--]] 
L["Hide Drag Overlay"] = "Ocultar superposición de arrastre"
L["Hide duplicate buffs"] = "Ocultar beneficios duplicados"
L["Hide Duplicate Buffs"] = "Ocultar beneficios duplicados"
L["Hide Duplicate Debuffs"] = "Ocultar perjuicios duplicados"
--[[Translation missing --]]
--[[ L["Hide Duplicates Between Groups"] = "Hide Duplicates Between Groups"--]] 
L["Hide Duration Above Threshold"] = "Ocultar duración por encima del umbral"
L["Hide Duration on Permanent Auras"] = "Ocultar duración de auras permanentes"
L["Hide from Main Frames"] = "Ocultar de los marcos principales"
L["Hide from Main Frames Tooltip"] = "Elimina los miembros fijados de este conjunto de tus marcos principales de grupo/banda para que solo aparezcan en el conjunto fijado. Se aplica fuera de combate. Tu configuración de ordenación de marcos se conserva."
L["Hide Icon (Text Only)"] = "Ocultar icono (solo texto)"
L["Hide in Combat"] = "Ocultar en combate"
L["Hide In Combat"] = "Ocultar en combate"
L["Hide Intro Flash"] = "Ocultar destello inicial"
L["Hide items when 0"] = "Ocultar elementos cuando sean 0"
L["Hide Legacy Text"] = "Ocultar texto legado"
L["Hide Long Buffs"] = "Ocultar beneficios largos"
L["Hide Long Debuffs"] = "Ocultar perjuicios largos"
L["Hide Longer Than (minutes)"] = "Ocultar más largos que (minutos)"
--[[Translation missing --]]
--[[ L["Hide Longer Than (seconds)"] = "Hide Longer Than (seconds)"--]] 
L["Hide Mover"] = "Ocultar control de arrastre"
--[[Translation missing --]]
--[[ L["Hide notice"] = "Hide notice"--]] 
L["Hide on Tanks"] = "Ocultar en tanques"
--[[Translation missing --]]
--[[ L["Hide Out of Combat"] = "Hide Out of Combat"--]] 
L["Hide Out-of-Combat Casts"] = "Ocultar lanzamientos fuera de combate"
L["Hide Permanent Auras"] = "Ocultar auras permanentes"
L["Hide raid buffs from buff bar"] = "Ocultar beneficios de banda en la barra de beneficios"
L["Hide Raid Buffs from Buff Bar"] = "Ocultar beneficios de banda de la barra de beneficios"
--[[Translation missing --]]
--[[ L["Hide rows remove debuffs either way."] = "Hide rows remove debuffs either way."--]] 
L["Hide Self from Party Frames"] = "Ocultarte de los marcos de grupo"
L["Hide specific buffs and debuffs from your frames. Click a spell to toggle blacklisting. Blacklisted auras will not appear on buff bars or Aura Designer indicators."] = "Oculta beneficios y perjuicios específicos de tus marcos. Haz clic en un hechizo para activar o desactivar de la lista negra. Las auras incluidas en la lista negra no aparecerán en las barras de beneficios ni en los indicadores del diseñador de auras."
L["Hide Status Icons"] = "Ocultar iconos de estado"
L["hide test frames"] = "ocultar marcos de prueba"
L["Hide the built-in name / health / status text on unit frames so only Text Designer elements render. Used while testing — turn off to restore your existing text widgets."] = "Oculta el texto integrado de nombre / salud / estado en los marcos de unidad para que solo se muestren los elementos del diseñador de textos. Se usa durante las pruebas; desactívalo para restaurar tus widgets de texto actuales."
--[[Translation missing --]]
--[[ L["Hide tip"] = "Hide tip"--]] 
L["Hide Tooltip on Mouseover"] = "Ocultar descripciones emergentes al pasar el mouse"
--[[Translation missing --]]
--[[ L["Hide warning"] = "Hide warning"--]] 
--[[Translation missing --]]
--[[ L["Hide When"] = "Hide When"--]] 
L["Hide when 0"] = "Ocultar cuando sea 0"
--[[Translation missing --]]
--[[ L["Hide When Empty"] = "Hide When Empty"--]] 
--[[Translation missing --]]
--[[ L["Hide When Not Casting"] = "Hide When Not Casting"--]] 
--[[Translation missing --]]
--[[ L["Hides a category from the bar when an Aura Designer group shows all of it. If a group narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras), its debuffs can appear in both places."] = "Hides a category from the bar when an Aura Designer group shows all of it. If a group narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras), its debuffs can appear in both places."--]] 
L["Hides and unregisters all events on the default Blizzard party frames so they consume no performance."] = "Oculta y elimina todos los eventos de los marcos de grupo de Blizzard para que no consuman recursos."
L["Hides and unregisters all events on the default Blizzard raid frames so they consume no performance."] = "Oculta y elimina todos los eventos de los marcos de banda de Blizzard para que no consuman recursos."
L["Hides Blizzard frames but keeps them active for aura filtering."] = "Oculta los marcos de Blizzard pero los mantiene activos para el filtrado de auras."
L["Hides buffs that are already shown elsewhere — by an Aura Designer indicator, or on the Defensive Bar — so they don't appear twice."] = "Oculta los beneficios que ya se muestran en otro lugar — mediante un indicador del diseñador de auras o en la barra defensiva — para que no aparezcan dos veces."
L["Hides debuffs that an Aura Designer group is already showing, so they don't appear twice."] = "Oculta los perjuicios que ya muestra un grupo del diseñador de auras para que no aparezcan dos veces."
L["Hides the ambient spells idle NPCs cast while standing around: casts with no target, from an enemy that is not in combat. Casts aimed at you or a group member always show, so the opening cast of a pull is never hidden."] = "Oculta los hechizos ambientales que lanzan los PNJ inactivos mientras están por ahí: lanzamientos sin objetivo, procedentes de un enemigo que no está en combate. Los lanzamientos dirigidos a ti o a un miembro del grupo siempre se muestran, por lo que el lanzamiento inicial de un encuentro nunca se oculta."
--[[Translation missing --]]
--[[ L["Hides the Blizzard player frame only while you are in a raid group. In a party or solo it shows as normal."] = "Hides the Blizzard player frame only while you are in a raid group. In a party or solo it shows as normal."--]] 
L["Hides the default Blizzard player portrait and health bar."] = "Oculta el retrato de jugador y la barra de salud predeterminados de Blizzard."
L["Hides the handle during combat. If disabled, the handle changes color to indicate it is locked."] = "Oculta el control de arrastre durante el combate. Si está desactivado, cambia de color para indicar que está bloqueado."
--[[Translation missing --]]
--[[ L["Hiding %d"] = "Hiding %d"--]] 
L["High"] = "Alto"
L["High Health (100%)"] = "Salud alta (100%)"
L["High Threat (Yellow)"] = "Amenaza alta (Amarillo)"
L["Higher numbers draw on top of lower ones. Every Frame Level in DandersFrames uses the same scale, counted up from the unit frame, so you can compare them directly."] = "Los números más altos se dibujan encima de los más bajos. Todos los niveles de marco de DandersFrames utilizan la misma escala, contada desde el marco de unidad, por lo que puedes compararlos directamente."
L["Higher priority wins"] = "Gana la prioridad más alta"
L["Higher values render the bar above other elements. Frame border is at level 10."] = "Valores más altos dibujan la barra sobre otros elementos. El borde del marco está en el nivel 10."
L["Highest Threat (Orange)"] = "Amenaza máxima (Naranja)"
L["Highlight"] = "Resaltado"
--[[Translation missing --]]
--[[ L["Highlight Animation"] = "Highlight Animation"--]] 
L["Highlight Color"] = "Color de resaltado"
L["Highlight Dispellable"] = "Resaltar disipable"
L["Highlight for User"] = "Resaltar para el usuario"
L["Highlight for user to configure"] = "Resaltar para que el usuario configure"
L["Highlight Important Debuffs"] = "Resaltar perjuicios importantes"
L["Highlight Important Spells"] = "Resaltar hechizos importantes"
L["Highlight Settings"] = "Configuración de resaltado"
L["Highlight Settings (comma-separated dbKeys)"] = "Configuración de resaltado (dbKeys separadas por comas)"
--[[Translation missing --]]
--[[ L["Highlight Shadow"] = "Highlight Shadow"--]] 
L["Highlight Style"] = "Estilo de resaltado"
L["Highlight the bar when the enemy is casting at you."] = "Resalta la barra cuando el enemigo está lanzando un hechizo contra ti."
L["Highlighted Units"] = "Unidades resaltadas"
L["Highlights"] = "Resaltados"
L["Highlights an aura once you can refresh it without losing any of its remaining time. The game decides when that is, and it differs per spell — auras that can't be refreshed never light up."] = "Resalta un aura cuando puedes renovarla sin perder nada de su tiempo restante. El juego decide cuándo ocurre y varía según el hechizo — las auras que no se pueden renovar nunca se iluminan."
L["Highlights each icon once the aura can be refreshed without losing time."] = "Resalta cada icono cuando el aura se puede renovar sin perder tiempo."
L["Highlights: %s"] = "Resaltados: %s"
L["Hold Alt"] = "Mantener pulsado Alt"
L["Hold Ctrl"] = "Mantener pulsado Control"
L["Hold Shift"] = "Mantener pulsado Mayús"
L["Holy Bulwark and Sacred Weapon share the same aura signature and cannot be tracked separately. Both buffs will trigger this single indicator."] = "Baluarte sagrado y Arma sagrada comparten la misma firma de aura y no pueden rastrearse por separado. Ambos beneficios activarán este único indicador."
--[[Translation missing --]]
--[[ L["Home"] = "Home"--]] 
L["Horizontal"] = "Horizontal"
L["Horizontal anchors lay pips left-to-right. Left/Right anchors stack pips vertically along the frame side."] = "Los anclajes horizontales colocan los indicadores de izquierda a derecha. Los anclajes izquierdo/derecho los apilan verticalmente a lo largo del borde del marco."
L["Horizontal Spacing"] = "Espaciado horizontal"
L["Horizontal: Players stack vertically, groups grow left-to-right."] = "Horizontal: los jugadores se apilan verticalmente, los grupos crecen de izquierda a derecha."
--[[Translation missing --]]
--[[ L["Hostile"] = "Hostile"--]] 
L["Hostile Only"] = "Solamente hostiles"
L["Hover Applies To"] = "El pasar el mouse se aplica a"
L["Hover Highlight"] = "Resaltado al pasar el mouse"
L["Hover Settings"] = "Configuración al pasar el mouse"
L["Hovered Frame Only"] = "Solo al marco señalado"
--[[Translation missing --]]
--[[ L["How a 3D portrait sits in the round middle: fitted inside the circle, filling it with its corners covered, or drawn as the 2D portrait."] = "How a 3D portrait sits in the round middle: fitted inside the circle, filling it with its corners covered, or drawn as the 2D portrait."--]] 
--[[Translation missing --]]
--[[ L["How big one repeat of the texture is drawn. Auto uses the texture's own preset size; Fit to Bar makes one repeat as thick as the bar; Custom sets it in pixels."] = "How big one repeat of the texture is drawn. Auto uses the texture's own preset size; Fit to Bar makes one repeat as thick as the bar; Custom sets it in pixels."--]] 
--[[Translation missing --]]
--[[ L["How far incoming heals may run past the end of the health bar, as a share of the bar's length. 0 keeps them inside the bar."] = "How far incoming heals may run past the end of the health bar, as a share of the bar's length. 0 keeps them inside the bar."--]] 
L["How far inside the frame edge the dispel border sits. Negative values push it outward, ringing the frame rather than hugging it."] = "A qué distancia hacia dentro del borde del marco se sitúa el borde de disipación. Los valores negativos lo desplazan hacia fuera, rodeando el marco en lugar de quedar pegado a él."
L["How far inside the frame edge the highlight sits. Negative values push it outward, so it rings the frame instead of hugging it — useful when the highlight would otherwise sit under auras or text."] = "A qué distancia hacia dentro del borde del marco se sitúa el resaltado. Los valores negativos lo desplazan hacia fuera, de modo que rodea el marco en lugar de quedar pegado a él — útil cuando el resaltado quedaría debajo de auras o texto."
L["How far inside the icon edge the highlight sits. Negative values push it outward, so it rings the icon rather than sitting on it."] = "A qué distancia hacia dentro del borde del icono se sitúa el resaltado. Los valores negativos lo desplazan hacia fuera, de modo que rodea el icono en lugar de quedar sobre él."
L["How far inside the icon edge the reveal sits. Negative values push it outward, so it rings the icon rather than sitting on it."] = "A qué distancia hacia dentro del borde del icono se sitúa la revelación. Los valores negativos la desplazan hacia fuera, de modo que rodea el icono en lugar de quedar sobre él."
L["How far the dispel-type ring sits inside the icon edge. Negative values push it outward into a halo around the icon instead."] = "A qué distancia hacia dentro del borde del icono se sitúa el anillo del tipo de disipación. Los valores negativos lo desplazan hacia fuera, formando un halo alrededor del icono."
L["How far the effect runs along each edge from the corner before stopping. Small values leave four short brackets instead of a full outline."] = "Qué distancia recorre el efecto por cada borde desde la esquina antes de detenerse. Los valores pequeños dejan cuatro corchetes cortos en lugar de un contorno completo."
--[[Translation missing --]]
--[[ L["How far the shield may run past the end of the health bar, as a share of the bar's length. 0 keeps it inside the bar."] = "How far the shield may run past the end of the health bar, as a share of the bar's length. 0 keeps it inside the bar."--]] 
L["How fast the effect runs. On DF Dash this is how quickly the dashes march around the edge, and 0 holds them still. On the others it is the pulse rate, where 0 means the effect's own default speed."] = "A qué velocidad se ejecuta el efecto. En Guiones de DF indica la rapidez con la que los trazos recorren el borde, y 0 los mantiene quietos. En los demás es la frecuencia del pulso, donde 0 significa la velocidad predeterminada del propio efecto."
L["How heavy the moving effect is. Separate from Border Thickness — the animation draws on its own layer, so it can be thicker or thinner than the border underneath."] = "Qué grosor tiene el efecto en movimiento. Es independiente del grosor del borde — la animación se dibuja en su propia capa, por lo que puede ser más gruesa o fina que el borde inferior."
L["How it works"] = "Cómo funciona"
--[[Translation missing --]]
--[[ L["How large the effect draws. On %s, the size of each sparkle; on %s and %s, how far the glow reaches beyond the border."] = "How large the effect draws. On %s, the size of each sparkle; on %s and %s, how far the glow reaches beyond the border."--]] 
--[[Translation missing --]]
--[[ L["How large the mock frame is drawn here. Changes nothing in game."] = "How large the mock frame is drawn here. Changes nothing in game."--]] 
L["How long each moving segment is. Short values read as darting sparks, long ones as a sweeping tail."] = "Qué longitud tiene cada segmento en movimiento. Los valores cortos parecen chispas rápidas y los largos, una estela que recorre el borde."
--[[Translation missing --]]
--[[ L["How many dispellable debuffs get their own symbol. 1 shows the one the overlay is showing."] = "How many dispellable debuffs get their own symbol. 1 shows the one the overlay is showing."--]] 
L["How many groups sit in a column before a new column starts. At 8, every group shares one column."] = "Cuántos grupos caben en una columna antes de empezar una nueva. Con 8, todos los grupos comparten una sola columna."
L["How many groups sit on a row before a new row starts. At 8, every group shares one row."] = "Cuántos grupos caben en una fila antes de empezar una nueva. Con 8, todos los grupos comparten una sola fila."
L["How many separate lights travel around the border. More reads as busier and costs a little more to draw."] = "Cuántas luces independientes recorren el borde. Un número mayor resulta más recargado y requiere algo más de rendimiento para dibujarse."
L["How much larger an important debuff renders. 1.00 keeps it the same size as the rest of the row."] = "Cuánto más grande se muestra un perjuicio importante. 1.00 mantiene el mismo tamaño que el resto de la fila."
L["How often aura countdown text refreshes. Smooth updates ten times a second, Performance once a second. Normal keeps the standard rate."] = "Con qué frecuencia se actualiza el texto de cuenta atrás de las auras. Suave se actualiza diez veces por segundo, Rendimiento una vez por segundo. Normal mantiene la frecuencia estándar."
L["How often to check range (seconds). Lower = more responsive but higher CPU. Default: 0.5s"] = "Frecuencia para comprobar el alcance (segundos). Valores bajos = más respuesta pero mayor uso de procesador. Por defecto: 0,5s."
--[[Translation missing --]]
--[[ L["HOW SHOULD IT SHOW?"] = "HOW SHOULD IT SHOW?"--]] 
L["How the border colour mixes with whatever is behind it. Blend is normal. Add brightens and is what makes a colour glow. Modulate darkens. Disable ignores opacity entirely and draws the colour flat."] = "Cómo se mezcla el color del borde con lo que hay detrás. Mezcla es el modo normal. Añadir aclara y es lo que hace que un color brille. Modular oscurece. Desactivar ignora por completo la opacidad y dibuja el color plano."
--[[Translation missing --]]
--[[ L["How the effect's colour mixes with what is behind it. Add brightens whatever it crosses, so a red effect reads orange over a yellow border — it is what makes a glow glow. Blend draws the colour exactly as picked. Default keeps this effect's original look."] = "How the effect's colour mixes with what is behind it. Add brightens whatever it crosses, so a red effect reads orange over a yellow border — it is what makes a glow glow. Blend draws the colour exactly as picked. Default keeps this effect's original look."--]] 
L["How the Filter Designer works"] = "Cómo funciona el diseñador de filtros"
L["How the text sits inside its own box, once Anchor has decided where that box goes. Only visible on text wide enough to have slack — Anchor is what moves it around the element."] = "Cómo se sitúa el texto dentro de su propia caja, una vez que anclaje ha decidido dónde va esa caja. Solo es visible en textos suficientemente anchos como para tener espacio libre — Anclaje es lo que lo mueve por el elemento."
--[[Translation missing --]]
--[[ L["How the texture repeats. Auto uses the texture's own setting (DandersFrames' patterned textures repeat, everything else stretches); Off stretches it to fit; the others repeat it in those directions."] = "How the texture repeats. Auto uses the texture's own setting (DandersFrames' patterned textures repeat, everything else stretches); Off stretches it to fit; the others repeat it in those directions."--]] 
L["How this renders"] = "Cómo se representa"
L["How this works"] = "Cómo funciona"
--[[Translation missing --]]
--[[ L["How visible the frame stays while the priest is in Spirit of Redemption."] = "How visible the frame stays while the priest is in Spirit of Redemption."--]] 
L["How would you like to configure the filters?"] = "¿Cómo te gustaría configurar los filtros?"
L["HP"] = "PS"
L["HP Deficit"] = "Salud faltante"
L["HP Percent"] = "Porcentaje de salud"
L["Hunter"] = "Cazador"
L["Hybrid"] = "Hibrido"
L["Hybrid Mode"] = "Modo hibrido"
L["I understand, enable it"] = "Lo entiendo, actívalo"
L["I, II, III..."] = "I, II, III..."
L["Icon"] = "Icono"
L["Icon Effects"] = "Efectos de icono"
L["Icon Height"] = "Altura del icono"
L["Icon Offset X"] = "Desplazamiento X del icono"
L["Icon Offset Y"] = "Desplazamiento Y del icono"
L["Icon Opacity"] = "Opacidad del icono"
L["Icon Position"] = "Posición del icono"
L["Icon Ratio"] = "Proporción del icono"
--[[Translation missing --]]
--[[ L["Icon side, spell name and timer sides, offsets."] = "Icon side, spell name and timer sides, offsets."--]] 
L["Icon Size"] = "Tamaño de icono"
--[[Translation missing --]]
--[[ L["Icon size, how many, rows, borders, timers."] = "Icon size, how many, rows, borders, timers."--]] 
L["Icon size, scale & border"] = "Tamaño de icono, escala y borde"
L["Icon Spacing"] = "Espaciado de iconos"
L["Icon Style"] = "Estilo de icono"
L["Icon Text Settings"] = "Configuración del texto de icono"
L["Icon Width"] = "Anchura del icono"
L["Icons"] = "Iconos"
L["Icons Alpha"] = "Opacidad de iconos"
L["Icons and squares you placed yourself. You already chose these, so tooltips add less here."] = "Iconos y cuadrados que has colocado tú mismo. Ya los has elegido, por lo que las descripciones emergentes aportan menos aquí."
L["Icons Per Row"] = "Iconos por fila"
--[[Translation missing --]]
--[[ L["Identical on both frames."] = "Identical on both frames."--]] 
L["Identity & Roster"] = "Identidad y equipo"
L["Identity gate: park/hide verdicts with reasons, latches, recovery"] = "Puerta de identidad: aparcar/ocultar veredictos con motivos, cierres y recuperación"
L["Ignore"] = "Ignorar"
L["Ignore Full Health Fade"] = "Ignorar atenuación de salud completa"
L["Import"] = "Importar"
L["Import All"] = "Importar todas"
L["Import All (%d)"] = "Importar todas (%d)"
L["Import as Copy"] = "Importar como copia"
L["Import Buffs Tab Defaults"] = "Importar valores predeterminados de la pestaña de beneficios"
L["Import cancelled"] = "Importación cancelada"
L["Import Click Casting Profile"] = "Importar perfil de lanzamiento por clic"
L["Import Current Text Settings"] = "Importar configuraciones actuales de texto"
L["Import failed"] = "Error al importar"
L["Import failed. Please try again or check for errors."] = "Error al importar. Inténtalo de nuevo o comprueba si hay errores."
L["Import failed: %s"] = "Error al importar: %s\""
L["Import Filter"] = "Importar filtro"
L["Import for"] = "Importar para"
L["Import from Buffs Tab"] = "Importar desde la pestaña de beneficios"
L["Import Profile"] = "Importar perfil"
L["Import Selected"] = "Importar seleccionado"
L["Import Settings"] = "Importar configuración"
L[ [=[Import settings into current profile?

]=] ] = [=[¿Importar ajustes al perfil actual?

]=]
L[ [=[Import settings into current profile?

]=] ] = [=[¿Importar ajustes al perfil actual? 

]=]
L["Import String"] = "Importar cadena"
L["Import Wizard"] = "Importar asistente"
L["Import WoW Macros"] = "Importar macros de WoW"
L["Import your existing Buffs tab settings as defaults for all auras. Compatible settings will be applied automatically."] = "Importa la configuración existente de la pestaña de beneficios como valores predeterminados para todas las auras. Los ajustes compatibles se aplicarán automáticamente."
L["Import/Export"] = "Importar/Exportar"
--[[Translation missing --]]
--[[ L["Important"] = "Important"--]] 
L["Important Debuffs"] = "Perjuicios importantes"
--[[Translation missing --]]
--[[ L["Important Glow"] = "Important Glow"--]] 
L["Important Spells"] = "Hechizos importantes"
L["Important Spells Only"] = "Solamente hechizos importantes"
L["Imported %d macro(s). "] = "%d macro(s) importada(s). "
L["Imported Profile"] = "Perfil importado"
L["Imported profile: %s"] = "Perfil importado: %s"
L["Imported!"] = "Importado"
--[[Translation missing --]]
--[[ L["IMPROVED"] = "IMPROVED"--]] 
L["Improvements"] = "Mejoras"
--[[Translation missing --]]
--[[ L["In a Group"] = "In a Group"--]] 
--[[Translation missing --]]
--[[ L["In a Pet Battle"] = "In a Pet Battle"--]] 
--[[Translation missing --]]
--[[ L["In a Vehicle"] = "In a Vehicle"--]] 
--[[Translation missing --]]
--[[ L["In an Instance"] = "In an Instance"--]] 
L["In Any Buff"] = "En cualquier beneficio"
--[[Translation missing --]]
--[[ L["In Combat"] = "In Combat"--]] 
L["In Combat Frame Fade"] = "Atenuación de marco en combate"
L["In Combat Only"] = "Solamente en combate"
L["In Direct mode, all active big and external defensives are shown per unit (not just one). Adjust max count and layout on the Defensive Icon page."] = "En el modo directo, se muestran todos los defensivos activos, tanto grandes como externos, por unidad (no solo uno). Ajusta el número máximo y la disposición en la página icono defensivo."
--[[Translation missing --]]
--[[ L["In Front of the Bars"] = "In Front of the Bars"--]] 
L["in Hybrid or Blizzard mode."] = "en modo Híbrido o Blizzard."
L["In My Buffs"] = "En mis beneficios"
L["In Range Text"] = "Texto en alcance"
L["In Text mode the timer joins the status text and uses its font, colour and position."] = "En el modo texto, el temporizador se une al texto de estado y utiliza su fuente, color y posición."
--[[Translation missing --]]
--[[ L["Include Portrait"] = "Include Portrait"--]] 
--[[Translation missing --]]
--[[ L["Include Realm Name"] = "Include Realm Name"--]] 
L["Incoming Heal"] = "Sanación entrante"
L["Incoming Heal From Me Only"] = "Solo sanación entrante mía"
L["Incompatible Bindings"] = "Atajos incompatibles"
--[[Translation missing --]]
--[[ L["Indexing settings..."] = "Indexing settings..."--]] 
L["Indicator Info"] = "Información del indicador"
L["Indicators"] = "Indicadores"
L["Indicators & Icons"] = "Indicadores e iconos"
L["INFERRED TRACKING"] = "SEGUIMIENTO DEDUCIDO"
L["Info (All)"] = "Información (Todo)"
L["Inherit"] = "Heredar"
L["Inherit (Frame)"] = "Heredar (Marco)"
L["Inherit (Global)"] = "Heredar (Global)"
L["Inherited value: %s"] = "Valor heredado: %s"
--[[Translation missing --]]
--[[ L["Initials"] = "Initials"--]] 
L["In-Range / OOR Text"] = "Texto en alcance / fuera de alcance"
L["Insanity"] = "Demencia"
L["Inset"] = "Margen interno"
L["Inside (Bottom)"] = "Interior (abajo)"
L["Inside (Top)"] = "Interior (arriba)"
--[[Translation missing --]]
--[[ L["Inside cards: %d per row"] = "Inside cards: %d per row"--]] 
L["Inside dungeons, raids, arenas and battlegrounds the frames hold the in-combat opacity the whole visit — no fading out between pulls."] = "En calabozos, bandas, arenas y campos de batalla, los marcos mantienen la opacidad de combate durante toda la estancia, sin atenuarse entre grupos de enemigos"
--[[Translation missing --]]
--[[ L["Inside Left"] = "Inside Left"--]] 
--[[Translation missing --]]
--[[ L["Inside Right"] = "Inside Right"--]] 
L["Instanced / PvP"] = "Instanciado / JcJ"
L["Instanced/PvP"] = "Instanciado/JcJ"
L["instead of Command for left click modifiers."] = "en lugar de Comando para los modificadores del clic izquierdo."
L["Integration"] = "Integración"
L["Integration (advanced):"] = "Integración (avanzado):"
L["Integrations"] = "Integraciones"
--[[Translation missing --]]
--[[ L["Interface"] = "Interface"--]] 
L["Interrupt Settings"] = "Configuración de interrupciones"
L["Interrupt Text"] = "Texto de interrupción"
L["Interrupt Text Position"] = "Posición del texto de interrupción"
--[[Translation missing --]]
--[[ L["Interrupted"] = "Interrupted"--]] 
--[[Translation missing --]]
--[[ L["Interrupted / Failed"] = "Interrupted / Failed"--]] 
L["Interrupted Flash Duration"] = "Duración del destello de interrupción"
L["Interrupted Visual"] = "Visual de interrupción"
L["Interrupted: %s"] = "Interrumpido: %s"
--[[Translation missing --]]
--[[ L["Interruptible"] = "Interruptible"--]] 
L["Interruptible Color"] = "Color de interrumpible"
L["Interruptible First"] = "Interrumpibles primero"
L["Invalid format (expected !DFC1! or DF01: header)"] = "Formato no válido (se esperaba el encabezado !DFC1! o DF01:)"
L["Invalid profile data"] = "Datos de perfil no válidos"
L["is already bound to:"] = "ya está asignado a:"
L["is secret-tracked"] = "es rastreado en secreto"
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
L["item"] = "elemento"
L["Item already in list"] = "El objeto ya está en la lista"
L["items"] = "elementos"
L["Items"] = "Objetos"
L["Join a raid group (2-5 players works best)"] = "Únete a un grupo de banda (lo ideal es de 2 a 5 jugadores)."
L["Join the DandersFrames Discord"] = "Unirse al Discord de DandersFrames"
L["Just Reload"] = "Recargar solamente"
L["Justify H"] = "Justificar H"
L["Justify V"] = "Justificar V"
L["Keep Buffs"] = "Mantener beneficios"
--[[Translation missing --]]
--[[ L["Keep Health Bar Inside Border"] = "Keep Health Bar Inside Border"--]] 
--[[Translation missing --]]
--[[ L["Keep Health Bar Inside Border is on (Frame page), so the resource bar keeps inside the border too"] = "Keep Health Bar Inside Border is on (Frame page), so the resource bar keeps inside the border too"--]] 
L["Keep important debuffs"] = "Conservar perjuicios importantes"
L["Keep when offline/left"] = "Mantener al desconectar/abandonar"
L["Keep when offline/left Tooltip"] = "Los jugadores que añadas manualmente (arrastrando, con botones de función o Añadir jugador desconectado) siempre permanecerán fijados. Esto solo afecta a miembros añadidos automáticamente por rol: déjalo activado para mantenerlos después de desconectarse o abandonar el grupo, o desactívalo para eliminarlos del conjunto."
--[[Translation missing --]]
--[[ L["Keeps the bar inside the frame border. Leave off to keep the bar as long as the health bar, overlapping the frame border where the two meet."] = "Keeps the bar inside the frame border. Leave off to keep the bar as long as the health bar, overlapping the frame border where the two meet."--]] 
--[[Translation missing --]]
--[[ L["Keeps the link but shares nothing. Each frame keeps its current settings."] = "Keeps the link but shares nothing. Each frame keeps its current settings."--]] 
L["Keeps the resource bar exactly as long as the health bar, following the frame when it resizes. The matched size slider greys out while this is on; Thickness stays yours. Because the bar is pinned by its ends, the Anchor only takes effect along the other axis."] = "Mantiene la barra de recurso exactamente a la misma longitud que la barra de salud y sigue al marco cuando este cambia de tamaño. El control deslizante del tamaño coincidente se desactiva mientras esta opción está activa; el grosor sigue siendo el que hayas establecido. Como la barra está fijada por sus extremos, el anclaje solo tiene efecto en el otro eje."
L["Keeps the resource bar the same width as the health bar it sits under, so it stays lined up when you resize the frame. The Width slider below greys out while this is on."] = "Mantiene la barra de recurso con el mismo ancho que la barra de salud bajo la que se sitúa, para que siga alineada al redimensionar el marco. El control deslizante de anchura de abajo se desactiva mientras esto está activado."
L["Keeps the wash inside the filled part of the health bar, so it shrinks as the unit takes damage instead of covering the empty section too."] = "Mantiene el tinte dentro de la parte llena de la barra de salud, de modo que se reduce a medida que la unidad recibe daño en lugar de cubrir también la sección vacía."
L["Key Already Bound"] = "Tecla ya asignada"
L["Key Used Elsewhere"] = "Tecla utilizada en otro lugar"
--[[Translation missing --]]
--[[ L["Kick Not Ready"] = "Kick Not Ready"--]] 
L["Label (optional)"] = "Etiqueta (opcional)"
L["Label Color"] = "Color de la etiqueta"
L["Label Format"] = "Formato de la etiqueta"
L["Label Name"] = "Nombre de la etiqueta"
L["Label Position"] = "Posición de la etiqueta"
L["Label:"] = "Etiqueta:"
L["Language"] = "Idioma"
L["Last Party Frame"] = "Último marco de grupo"
L["Last Raid Frame"] = "Último marco de banda"
L["Last Unit"] = "Última unidad"
L["Later"] = "Más tarde"
--[[Translation missing --]]
--[[ L["Layer"] = "Layer"--]] 
--[[Translation missing --]]
--[[ L["Layer 2: Pattern"] = "Layer 2: Pattern"--]] 
--[[Translation missing --]]
--[[ L["Layer 3: Shading"] = "Layer 3: Shading"--]] 
L["Layout"] = "Diseño"
L["Layout (Direct Mode)"] = "Diseño (Modo directo)"
L["Layout Direction"] = "Dirección del diseño"
L["Layout Group"] = "Grupo de diseño"
L["Layout Groups"] = "Grupos de diseño"
L["LAYOUT GROUPS"] = "GRUPOS DE DISEÑO"
L["Layout Mode"] = "Modo de diseño"
L["Layout Name"] = "Nombre del diseño"
L["Layout:"] = "Diseño:"
--[[Translation missing --]]
--[[ L["Layout: %s"] = "Layout: %s"--]] 
L["Leader Icon"] = "Icono de líder"
--[[Translation missing --]]
--[[ L["Leans the texture's stripes the other way."] = "Leans the texture's stripes the other way."--]] 
L["Left"] = "Izquierda"
L["Left Click"] = "Clic izquierdo"
L["Left Edge"] = "Borde izquierdo"
L["Left of Health Bar"] = "A la izquierda de la barra de salud"
L["Left of Owner"] = "A la izquierda del dueño"
L["Left of Party"] = "A la izquierda del grupo"
L["Left of Raid"] = "A la izquierda de la banda"
L["Left to Right"] = "Izquierda a derecha"
L["Left-click to add/edit binding"] = "Haz clic izquierdo para agregar/editar atajo"
L["Left-click to select"] = "Clic izquierdo para seleccionar"
L["Left-Click:"] = "Clic izquierdo:"
L["Left-click: Bind"] = "Clic izquierdo: Asignar atajo"
L["Let Masque Control Aura Borders"] = "Permitir que Masque controle los bordes de aura"
L["Let me configure it myself"] = "Déjame configurarlo a mí"
L["Level"] = "Nivel"
--[[Translation missing --]]
--[[ L["Level (Difficulty Color)"] = "Level (Difficulty Color)"--]] 
L["Limited Options"] = "Opciones limitadas"
L["Line"] = "Linea"
L["Lines below this level are not recorded at all, so raising it keeps a long capture readable and stops chatter evicting the part you need. Lowering it again only affects what is logged from that point on."] = "Las líneas por debajo de este nivel no se registran, por lo que aumentarlo ayuda a mantener legible una captura larga y evita que los mensajes secundarios desplacen la información que necesitas. Reducirlo de nuevo solo afecta a los registros generados a partir de ese momento."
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
L["Link: %s"] = "Enlace: %s"
--[[Translation missing --]]
--[[ L["Linked by default"] = "Linked by default"--]] 
L["LINKED FILTERS"] = "FILTROS VINCULADOS"
--[[Translation missing --]]
--[[ L["Linked Frames"] = "Linked Frames"--]] 
--[[Translation missing --]]
--[[ L["Linked frames, back to just the default Player and Target link"] = "Linked frames, back to just the default Player and Target link"--]] 
L["Linked Settings"] = "Ajustes vinculados"
--[[Translation missing --]]
--[[ L["Linked to %s — %s. Linked settings changed here also change %s."] = "Linked to %s — %s. Linked settings changed here also change %s."--]] 
--[[Translation missing --]]
--[[ L["linked with"] = "linked with"--]] 
L["List"] = "Lista"
L["list debug commands (on/off toggles debug logging)"] = "listar comandos de depuración (activa/desactiva el registro de depuración)"
L["Live Log"] = "Registro en vivo"
L["Live Testing"] = "Pruebas en vivo"
L["Loading..."] = "Cargando..."
L["LOADOUT ASSIGNMENTS"] = "ASIGNACIÓN DE SELECCIONES"
L["Loadout expects: %s"] = "Sel. esperada: %s"
L["Lock"] = "Bloquear"
L["Lock Frames"] = "Bloquear marcos"
L["Lock Position"] = "Bloquear posición"
--[[Translation missing --]]
--[[ L["Lock them so they can't be dragged by accident."] = "Lock them so they can't be dragged by accident."--]] 
L["lock/unlock party frames"] = "bloquear/desbloquear marcos de grupo"
L["lock/unlock raid frames"] = "bloquear/desbloquear marcos de banda"
L["Locked by Auto Layout"] = "Bloqueado por el diseño automático"
L["Log entries: %d"] = "Entradas del registro: %d"
L["Log Viewer"] = "Visor de registros"
L["Logged Categories"] = "Categorías registradas"
--[[Translation missing --]]
--[[ L["Login Message"] = "Login Message"--]] 
L["Look"] = "Aspecto"
L["Loop Interval (sec)"] = "Intervalo de repetición (segundos)"
L["Low"] = "Bajo"
L["Low Health (0%)"] = "Salud baja (0%)"
L["Lua script errors and pcall failures"] = "Errores de scripts Lua y fallos de pcall"
L["Lunar Power"] = "Poder astral"
L["Mac Limitation"] = "Limitación de Mac"
L["Macro Options:"] = "Opciones de macro:"
L["Macro text exceeds 255 characters"] = "El texto de la macro supera los 255 caracteres"
L["Macro Text:"] = "Texto de macro:"
L["Macro: "] = "Macro: "
L["Macros"] = "Macros"
L["Maelstrom"] = "Vorágine"
L["Mage"] = "Mago"
L["Magic"] = "Magia"
--[[Translation missing --]]
--[[ L["Magic debuffs, whoever can dispel them."] = "Magic debuffs, whoever can dispel them."--]] 
L["Major defensive cooldowns like Divine Shield, Ice Block, or Barkskin."] = "Habilidades defensivas importantes como Escudo divino, Bloque de hielo o Piel de corteza."
L["Make icons click-through for external click-casting addons. Not needed for DF built-in click-casting."] = "Permite hacer clic a traves de los iconos para addons externos de lanzamiento por clic. No es necesario para el lanzamiento por clic integrado de DF."
--[[Translation missing --]]
--[[ L["Make Own Template"] = "Make Own Template"--]] 
L["Makes boss, role and priority debuffs stand out in the normal debuff row."] = "Hace que los perjuicios de jefe, función y prioritarios destaquen en la fila normal de perjuicios."
L["Makes this binding work everywhere, consuming the keybind."] = "Permite que este atajo funcione en cualquier lugar, consumiendo / ocupando la tecla asignada."
L["Mana"] = "Maná"
L["Manage"] = "Gestionar"
L["Manage Filters"] = "Gestionar filtros"
--[[Translation missing --]]
--[[ L["Manage modules"] = "Manage modules"--]] 
L["Manage Profiles"] = "Gestionar perfiles"
L["Marching Ants"] = "Hormigas en marcha"
L["Mark nicknames"] = "Marcar apodos"
L["Mark of the Wild (Druid)"] = "Marca de lo Salvaje (Druida)"
L["Marker"] = "Marcador"
L["Marker Color"] = "Color del marcador"
L["Marker Corner"] = "Esquina del marcador"
L["Marker Offset X"] = "Desplazamiento X del marcador"
L["Marker Offset Y"] = "Desplazamiento Y del marcador"
L["Marker Size"] = "Tamaño del marcador"
L["Marker style"] = "Estilo del marcador"
L["Marker Symbol Color"] = "Color del símbolo del marcador"
--[[Translation missing --]]
--[[ L["Markers"] = "Markers"--]] 
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = [=[El addon Masque no está instalado.

Masque te permite personalizar los iconos de beneficios/perjuicios con texturas personalizadas. Instala Masque desde CurseForge para activarlo.]=]
L[ [=[Masque addon is not installed.

Masque allows you to skin buff/debuff icons with custom textures. Install Masque from CurseForge to enable.]=] ] = [=[El addon Masque no está instalado.

Masque te permite personalizar los iconos de beneficios/perjuicios con texturas personalizadas. Instala Masque desde CurseForge para activarlo.]=]
L["Masque Integration"] = "Integración con Masque"
L["Master"] = "General"
L["Match"] = "Coincidencia"
L["Match ALL groups"] = "Coincidir con TODOS los grupos"
L["Match ANY group"] = "Coincidir con CUALQUIER grupo"
L["Match Frame Height"] = "Igualar altura del marco"
L["Match Frame Width"] = "Igualar anchura de marco"
L["Match Health Bar Height"] = "Ajustar la altura a la barra de salud"
L["Match Health Bar Width"] = "Ajustar la anchura a la barra de salud"
L["Match Health Bar Width/Height"] = "Ajustar la anchura/altura a la barra de salud"
L["Match Icon Size"] = "Coincidir tamaño de icono"
L["Match Owner Height"] = "Igualar altura del dueño"
L["Match Owner Width"] = "Igualar anchura del dueño"
L["Matched (not applied)"] = "Coincide (no aplicado)"
L["Material Icons Preview"] = "Vista previa de Material Icons"
L["Max Bars"] = "Máximo de barras"
L["Max Buffs"] = "Beneficios máximos"
L["Max Debuffs"] = "Perjuicios máximos"
L["Max Health"] = "Salud máxima"
L["Max HP"] = "Salud máxima"
L["Max HP Reduction %"] = "% de reducción de salud máxima"
L["Max Icons"] = "Iconos máximos"
L["Max Length (0=off)"] = "Longitud máxima (0=desactivado)"
L["Max Log Entries"] = "Número máximo de entradas de registro"
L["Max Name Length"] = "Longitud máxima del nombre"
L["Max Slots"] = "Ranuras máximas"
--[[Translation missing --]]
--[[ L["Max Symbols"] = "Max Symbols"--]] 
L["Max Text Width"] = "Anchura máximo del texto"
L["Maximum saved colors reached (%d)"] = "Se ha alcanzado el máximo de colores guardados (%d)"
L["Medium"] = "Medio"
L["Medium Health (50%)"] = "Salud media (50%)"
L["Melee DPS"] = "DPS cuerpo a cuerpo"
L["Members"] = "Miembros"
L["MEMBERS"] = "MIEMBROS"
L["Menu"] = "Menú"
L["Middle"] = "Medio"
L["Middle Click"] = "Clic central"
L["Min Stacks to Show"] = "Acumulaciones mínimas para mostrar"
L["Minimal"] = "Mínimo"
L["Minimap"] = "Minimapa"
L["Minimum Log Level"] = "Nivel mínimo de registro"
--[[Translation missing --]]
--[[ L["Minutes"] = "Minutes"--]] 
--[[Translation missing --]]
--[[ L["Mirror"] = "Mirror"--]] 
--[[Translation missing --]]
--[[ L["Mirror All"] = "Mirror All"--]] 
--[[Translation missing --]]
--[[ L["Mirrored"] = "Mirrored"--]] 
L["Missing Buff"] = "Beneficio ausente"
L["Missing Buff Alpha"] = "Opacidad de beneficio ausente"
L["Missing Buffs"] = "Beneficios ausentes"
L["Missing Health"] = "Salud faltante"
L["Missing Health Alpha"] = "Opacidad de salud faltante"
L["Missing Health Color"] = "Color de salud faltante"
--[[Translation missing --]]
--[[ L["Missing Health Gradient"] = "Missing Health Gradient"--]] 
L["Missing Health Only"] = "Solamente la salud faltante"
L["Missing Health Texture"] = "Textura de salud faltante"
--[[Translation missing --]]
--[[ L["Missing textures"] = "Missing textures"--]] 
L["Missing Trigger"] = "Disparador ausente"
L["Mod"] = "Modificar"
L["Mode"] = "Modo"
L["Modified"] = "Modificado"
L["Modulate"] = "Modular"
--[[Translation missing --]]
--[[ L["Modules"] = "Modules"--]] 
--[[Translation missing --]]
--[[ L["Modules page"] = "Modules page"--]] 
L["Monk"] = "Monje"
L["Monochrome"] = "Monocromo"
L["Monochrome Outline"] = "Contorno monocromo"
L["Monochrome Thick Outline"] = "Contorno monocromo grueso"
L["Most Urgent"] = "Más urgente"
--[[Translation missing --]]
--[[ L["Mounted"] = "Mounted"--]] 
L["Mouse 4"] = "Mouse 4"
L["Mouse 5"] = "Mouse 5"
L["Mouse 6"] = "Mouse 6"
L["Mouse 7"] = "Mouse 7"
L["Mouse 8"] = "Mouse 8"
L["Mouseover"] = "Pasar el mouse"
L["Mouseover → Target (Harmful)"] = "Pasar el mouse → Objetivo (dañino)"
L["Mouseover → Target (Helpful)"] = "Pasar el mouse → Objetivo (beneficioso)"
L["Mouseover → Target → Self (Helpful)"] = "Pasar el mouse → Objetivo → Uno mismo (beneficioso)"
L["Mouseover Only (Helpful)"] = "Solamente al pasar el mouse (beneficioso)"
--[[Translation missing --]]
--[[ L["Move this ring one step in."] = "Move this ring one step in."--]] 
--[[Translation missing --]]
--[[ L["Move this ring one step out."] = "Move this ring one step out."--]] 
L["Movement"] = "Movimiento"
L["Moves the effect in or out from the edge, independently of the border. Push it outward to make a glow spill past the frame."] = "Mueve el efecto hacia dentro o fuera del borde, independientemente del borde. Desplázalo hacia fuera para que el resplandor sobresalga del marco."
L["Moves the glow to the opposite side (no HP side instead of max HP side)."] = "Mueve el brillo al lado opuesto (el lado sin puntos de salud en vez del lado con salud al máximo)."
--[[Translation missing --]]
--[[ L["Moves the lower piece (the tail) left or right on its own."] = "Moves the lower piece (the tail) left or right on its own."--]] 
--[[Translation missing --]]
--[[ L["Moving frames needs it. Enable DandersMover in the AddOns list, then reload."] = "Moving frames needs it. Enable DandersMover in the AddOns list, then reload."--]] 
L["Multi Select"] = "Selección múltiple"
L["Multiple bindings on the same key may not work as expected. Save anyway?"] = "Puede que varios atajos en la misma tecla no funcionen como se espera. ¿Guardar de todos modos?"
L["Multiple effects color the background. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."] = "Varios efectos colorean el fondo. Se muestra cualquier beneficio que esté activo; si hay varios activos a la vez, el de mayor prioridad se dibuja encima y los tintes translúcidos se mezclan."
L["Multiple effects color the health bar. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."] = "Varios efectos colorean la barra de salud. Se muestra cualquier beneficio que esté activo; si hay varios activos a la vez, el de mayor prioridad se dibuja encima y los tintes translúcidos se mezclan."
--[[Translation missing --]]
--[[ L["Multiply (MOD)"] = "Multiply (MOD)"--]] 
L["Music"] = "Música"
L["My added"] = "Añadidos por mí"
L["My Auras First"] = "Mis auras primero"
L["My Buffs"] = "Mis beneficios"
L["My Group First"] = "Mi grupo primero"
L["My Heals"] = "Mis sanaciones"
L["My Heals Color"] = "Color de mis sanaciones"
L["My Party Frame"] = "Mi marco de grupo"
L["My Raid Frame"] = "Mi marco de banda"
L["My Wizards"] = "Mis asistentes"
L["Mythic"] = "Mítico"
L["Mythic has fixed range"] = "Mítico tiene un rango fijo"
L["Name"] = "Nombre"
L["Name Alpha"] = "Opacidad del nombre"
L["Name already exists"] = "El nombre ya existe"
L["Name Anchor"] = "Anclaje de nombre"
L["Name Color"] = "Color del nombre"
--[[Translation missing --]]
--[[ L["Name Format"] = "Name Format"--]] 
L["Name Precedence"] = "Prioridad del nombre"
L["Name precedence"] = "Prioridad de nombres"
L["Name Text"] = "Texto del nombre"
L["Name Text Alpha"] = "Opacidad del texto del nombre"
L["Name Text Color"] = "Color del texto del nombre"
L["Name the duplicated filter:"] = "Nombre del filtro duplicado:"
L["Name the duplicated preset:"] = "Nombre del preajuste duplicado:"
L["Name the duplicated template:"] = "Nombre de la plantilla duplicada:"
L["Name the new filter:"] = "Nombre del nuevo filtro:"
L["Name the new preset:"] = "Nombre del nuevo preajuste:"
L["Name the new template:"] = "Nombre de la nueva plantilla:"
L["Name X Offset"] = "Desplazamiento X del nombre"
L["Name Y Offset"] = "Desplazamiento Y del nombre"
L["Name:"] = "Nombre:"
L["Names on frames decided by"] = "Nombres en los marcos decidido por"
L["Need support? Join our Discord"] = "¿Necesitas ayuda? Únete a nuestro Discord"
--[[Translation missing --]]
--[[ L["Needs attention"] = "Needs attention"--]] 
L["Needs re-link"] = "Necesita volver a enlazarse"
L["Needs the current game build — these sound triggers aren't available on this client yet."] = "Necesita la versión actual del juego — estos activadores de sonido aún no están disponibles en este cliente."
--[[Translation missing --]]
--[[ L["Neutral"] = "Neutral"--]] 
L["Never"] = "Nunca"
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
L["New"] = "Nueva"
L["New Binding"] = "Atajo nuevo"
L["New Feature"] = "Nueva característica"
L["New Feature: Frame Border Overlay"] = "Nueva característica: Superposición de borde del marco"
L["New Features"] = "Nuevas características"
L["New Option"] = "Nueva opción"
L["New Profile"] = "Nuevo perfil"
L["New question"] = "Nueva pregunta"
L["Newest First"] = "Más recientes primero"
L["Next"] = "Siguiente"
L["Next Part"] = "Siguiente parte"
L["Nickname"] = "Apodo"
L["Nickname Settings"] = "Configuración de apodos"
L["Nicknames"] = "Apodos"
L["Nicknames are account-wide — shared across every character and profile, on both Party and Raid."] = "Los apodos son para toda la cuenta — se comparten entre todos los personajes y perfiles, tanto en grupo como en banda."
L["No"] = "No"
L["No %s effects configured."] = "No hay efectos configurados de %s."
L["No action selected"] = "No se ha seleccionado acción"
L["No auto-profile is currently active or being edited."] = "Actualmente no hay ningún perfil automático activo ni en proceso de edición."
L["No B.net friends found."] = "No se encontraron amigos de B.net."
--[[Translation missing --]]
--[[ L["No bars"] = "No bars"--]] 
L["No bindings to clear."] = "No hay atajos que borrar."
L["No Boss Debuffs"] = "Sin perjuicios de jefe"
L["no branch"] = "sin rama"
--[[Translation missing --]]
--[[ L["No built-in spell list on WoW Forever yet. Create a custom filter, then add spells by ID."] = "No built-in spell list on WoW Forever yet. Create a custom filter, then add spells by ID."--]] 
L["No built-in wizards available yet. Check back after updates!"] = "Aún no hay asistentes integrados disponibles. ¡Vuelve después de las actualizaciones!"
L["No categories selected"] = "No se han seleccionado categorías"
L["No changelog available."] = "No hay registro de cambios."
L["No characters found."] = "No se encontraron personajes."
L["No custom wizards yet. Click 'New Wizard' to create one!"] = "Aún no hay asistentes personalizados. ¡Haz clic en ‘Nuevo asistente’ para crear uno!"
L["No data to export"] = "No hay datos para exportar"
L["No default profile set"] = "No se ha configurado ningún perfil predeterminado."
L["No dispel overlay is displayed."] = "No se muestra ninguna superposición de disipación."
--[[Translation missing --]]
--[[ L[ [=[No effects configured yet.
Add one from a spell or a filter above.]=] ] = [=[No effects configured yet.
Add one from a spell or a filter above.]=]--]] 
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = [=[No hay efectos configurados.
Haz clic en '+ Añadir indicador' para comenzar.]=]
L[ [=[No effects configured yet.
Pick a style above to get started.]=] ] = [=[Todavía no hay efectos configurados.
Elige un estilo arriba para empezar.]=]
L[ [=[No effects configured yet.
Click '+ Add Indicator' to get started.]=] ] = [=[No hay efectos configurados.
Haz clic en '+ Añadir indicador' para comenzar.]=]
L[ [=[No effects configured yet.
Pick a style above to get started.]=] ] = [=[Todavía no hay efectos configurados.
Elige un estilo arriba para empezar.]=]
L["No filters available"] = "No hay filtros disponibles"
L["No filters linked yet"] = "Todavía no hay filtros vinculados"
--[[Translation missing --]]
--[[ L["No frames are linked. Use Link Two Frames to link two."] = "No frames are linked. Use Link Two Frames to link two."--]] 
L["No group members found."] = "No se encontraron miembros de grupo."
L["No groups yet. Click '+ Add Group' to create one."] = "Aún no hay grupos. Haz clic en '+ Agregar grupo' para crear uno."
L["No item equipped"] = "No hay objeto equipado"
L["No items yet"] = "Aún no hay elementos"
L[ [=[No layout groups created yet.
Click '+ Create Group' to get started.]=] ] = [=[Aún no se han creado grupos de diseño.
Haz clic en '+ Crear grupo' para comenzar.]=]
L[ [=[No layout groups created yet.
Click '+ Create Group' to get started.]=] ] = [=[Aún no se han creado grupos de diseño.
Haz clic en '+ Crear grupo' para comenzar.]=]
L["No layout set. Using global settings."] = "No hay diseño establecido. Se está usando la configuración global."
L["No loadout detected"] = "No se detectó ninguna selección"
L["No macros match the current filter."] = "No hay macros que coincidan con el filtro actual."
L[ [=[No macros yet.
Click '+ New' to create one or 'Import' to import from WoW.]=] ] = [=[Aún no hay macros.
Haz clic en '+ Nueva' para crear una o en 'Importar' para importar desde WoW.]=]
L[ [=[No macros yet.
Click '+ New' to create one or 'Import' to import from WoW.]=] ] = [=[Aún no hay macros.
Haz clic en '+ Nueva' para crear una o en 'Importar' para importar desde WoW.]=]
L["No matching text elements. Try a different filter or click '+ Add Text Element'."] = "No hay elementos de texto coincidentes. Prueba otro filtro o haz clic en '+ Añadir elemento de texto'."
L["No members yet"] = "Aún no hay miembros."
L["No nickname rules yet. Add one above."] = "Aún no hay reglas de apodos. Agrega una arriba."
L["No nicknames received yet."] = "Aún no se han recibido apodos."
L["No override matching \"%s\" on layout \"%s\"."] = "Ninguna sobrescritura que coincida con \"%s\" en el diseño \"%s\"."
--[[Translation missing --]]
--[[ L["No position settings"] = "No position settings"--]] 
L["No profile to export"] = "No hay ningún perfil que exportar"
L["No recent colors yet"] = "Todavía no hay colores recientes"
L["No results found"] = "No se han encontrado resultados"
L["No saved colors yet"] = "Todavía no hay colores guardados"
L["No saved position to reset to."] = "No hay posición guardada a la que restablecer."
L["No script to run."] = "No hay ningún script que ejecutar."
L[ [=[No settings found.
Try different keywords.]=] ] = [=[No se han encontrado ajustes.
Prueba con otras palabras clave.]=]
L[ [=[No settings found.
Try different keywords.]=] ] = [=[No se han encontrado ajustes.
Prueba con otras palabras clave.]=]
L["No sound file selected. Choose a sound from the dropdown or enter a custom path."] = "No se ha seleccionado ningún archivo de sonido. Elije un sonido del menú desplegable o introduce una ruta personalizada."
L["No spells available for this class"] = "No hay hechizos disponibles para esta clase"
L["No text elements yet. Click '+ Add Text Element' to create one."] = "Aún no hay elementos de texto. Haz clic en '+ Agregar elemento de texto' para crear uno."
L["No thanks"] = "No gracias"
L[ [=[No trackable spells found for this spec.

You can select a different spec using the dropdown above.]=] ] = [=[No se han encontrado hechizos rastreables para esta especialización.

Puedes seleccionar otra especialización usando el menú desplegable de arriba.]=]
L[ [=[No trackable spells found for this spec.

You can select a different spec using the dropdown above.]=] ] = [=[No se han encontrado hechizos rastreables para esta especialización. 

Puedes seleccionar otra especialización usando el menú desplegable de arriba.]=]
L["No wizard selected. Go to 'My Wizards' tab to select or create a wizard first."] = "No hay asistente seleccionado. Ve a la pestaña ‘Mis asistentes’ para seleccionar o crear uno primero."
L["Noisy category"] = "Categoría ruidosa"
L["None"] = "Ninguno"
L["None (no clamping)"] = "Ninguno (sin límite)"
L["None / Physical"] = "Ninguno / Físico"
L["None active (using global settings)"] = "Ninguno activo (utilizando la configuración global)"
--[[Translation missing --]]
--[[ L["Non-Player"] = "Non-Player"--]] 
L["Non-Player Debuffs"] = "Perjuicios no causados por jugadores"
L["Normal"] = "Normal"
L["Normal (BLEND)"] = "Normal (MEZCLAR)"
L["Normal Dispels"] = "Disipaciones normales"
L["Northern Sky Raid Tools can also show nicknames on DandersFrames frames. Choose which one decides the names shown here."] = "Northern Sky Raid Tools también puede mostrar apodos en los marcos de DandersFrames. Elige quien decide los nombres que se muestran aquí."
L["Not available for Debuffs. Use Layout Groups instead."] = "No disponible para perjuicios. Usa grupos de diseño en su lugar."
--[[Translation missing --]]
--[[ L["Not available on a Power Infusion Helper signal."] = "Not available on a Power Infusion Helper signal."--]] 
L["Not Available on Raid Frames"] = "No disponible en marcos de banda"
L["Not available while this effect has more than one condition group."] = "No disponible mientras este efecto tenga más de un grupo de condiciones."
L["Not Cancelable"] = "No cancelables"
--[[Translation missing --]]
--[[ L["Not everything is listed: a few controls and ordered lists are not tracked here."] = "Not everything is listed: a few controls and ordered lists are not tracked here."--]] 
--[[Translation missing --]]
--[[ L["Not for filters"] = "Not for filters"--]] 
L["Not in a raid group"] = "No estas en un grupo de banda"
L["not in database"] = "no está en la base de datos"
L["Not in use"] = "No está en uso"
--[[Translation missing --]]
--[[ L["Not Interruptible"] = "Not Interruptible"--]] 
--[[Translation missing --]]
--[[ L["Not linked. Each frame has its own."] = "Not linked. Each frame has its own."--]] 
--[[Translation missing --]]
--[[ L["Not linked. Each frame keeps its own setting."] = "Not linked. Each frame keeps its own setting."--]] 
--[[Translation missing --]]
--[[ L["Not needed"] = "Not needed"--]] 
L["Not Now"] = "Ahora no"
--[[Translation missing --]]
--[[ L["Not reset: %s"] = "Not reset: %s"--]] 
L["Not Set"] = "No esta establecido"
L["Not used yet — pick it on a page that shows auras"] = "Todavía no se usa — selecciónalo en una página que muestre auras"
L["Note"] = "Nota"
L["Note: Cmd + Left Click unavailable on Mac"] = "Nota: La combinación Cmd + Clic izquierdo no está disponible en Mac."
L["Note: Font sizes are not changed. Adjust sizes in each element's page."] = "Nota: Los tamaños de fuente no se modifican. Ajusta los tamaños en la página de cada elemento."
L["Note: Some imported spells may not work with your current class/spec"] = "Nota: algunos hechizos importados pueden no funcionar con tu clase/especialización actual"
L["Nothing is displayed for dispellable debuffs."] = "No se muestra nada para los perjuicios disipables."
L["Nothing ticked — this indicator will not show."] = "No se ha marcado nada — este indicador no se mostrará."
L["Notice"] = "Aviso"
L["Notifications"] = "Notificaciones"
L["Notify me when a newer version is available"] = "Avisarme cuando haya una versión más reciente"
L["Off"] = "Desactivado"
--[[Translation missing --]]
--[[ L["Off (Stretch)"] = "Off (Stretch)"--]] 
L["Off Mode"] = "Modo desactivado"
--[[Translation missing --]]
--[[ L["Off: the helper watches everyone. Your list is kept for next time."] = "Off: the helper watches everyone. Your list is kept for next time."--]] 
--[[Translation missing --]]
--[[ L["Off: the helper works wherever you are."] = "Off: the helper works wherever you are."--]] 
--[[Translation missing --]]
--[[ L["Off: the helper's effects only appear while your Power Infusion is off cooldown."] = "Off: the helper's effects only appear while your Power Infusion is off cooldown."--]] 
--[[Translation missing --]]
--[[ L["Off: the Power Infusion icon, on everyone worth infusing. On: the buff they actually used — one of them, if several are up at once."] = "Off: the Power Infusion icon, on everyone worth infusing. On: the buff they actually used — one of them, if several are up at once."--]] 
L["Off: this aura shares the frame's single border. If two auras both want it, the higher Priority one shows."] = "Desactivado: esta aura comparte el único borde del marco. Si dos auras lo quieren, se muestra la de mayor prioridad."
L["Offensive Cooldowns"] = "«Cooldowns» ofensivos"
L["Offline"] = "Desconectado"
L["Offset X"] = "Desplazamiento X"
L["Offset Y"] = "Desplazamiento Y"
L["OK"] = "Aceptar"
L["Okay"] = "Aceptar"
L["Oldest First"] = "Más antiguas primero"
--[[Translation missing --]]
--[[ L["On"] = "On"--]] 
--[[Translation missing --]]
--[[ L["On the Health Ring"] = "On the Health Ring"--]] 
--[[Translation missing --]]
--[[ L["On Top of Health Bar"] = "On Top of Health Bar"--]] 
--[[Translation missing --]]
--[[ L["On Top of Health Bar draws the resource bar over the health bar, wherever Anchor and the offsets put it. The other choices run it along that side of the frame and shorten the health bar to make room, so the health bar can't show through when the frame fades. Frames that don't show a resource bar keep the whole health bar."] = "On Top of Health Bar draws the resource bar over the health bar, wherever Anchor and the offsets put it. The other choices run it along that side of the frame and shorten the health bar to make room, so the health bar can't show through when the frame fades. Frames that don't show a resource bar keep the whole health bar."--]] 
L["On: it draws its own border alongside the others. Give them different Insets so they nest instead of covering each other."] = "Activado: dibuja su propio borde junto a los demás. Dales márgenes internos diferentes para que se aniden en lugar de cubrirse entre sí."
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
L["Only All Debuffs shows every debuff: all the categories combined still miss some debuffs."] = "Solo todos los perjuicios muestra todos los perjuicios: incluso todas las categorías combinadas omiten algunos."
L["Only changed settings will be saved"] = "Solo se guardarán los ajustes modificados."
L["Only Dispellable Debuffs"] = "Solamente perjuicios disipables"
--[[Translation missing --]]
--[[ L["Only for position and direction."] = "Only for position and direction."--]] 
L["Only highlight threat while YOU are tanking. As a healer or damage dealer the highlight stays off entirely."] = "Resalta la amenaza solo mientras TÚ seas el tanque. Como sanador o DPS, el resaltado permanece completamente desactivado."
--[[Translation missing --]]
--[[ L["Only in a Raid Group"] = "Only in a Raid Group"--]] 
L["Only My Buffs"] = "Solamente mis beneficios"
--[[Translation missing --]]
--[[ L["Only on My Frame"] = "Only on My Frame"--]] 
--[[Translation missing --]]
--[[ L["Only plays while the helper is showing."] = "Only plays while the helper is showing."--]] 
L["Only show buffs that you cast. Applies to all buff filters."] = "Mostrar solo los beneficios que lanzas. Se aplica a todos los filtros de beneficios."
L["Only show casts from enemies that are in combat. Filters out idle mobs casting nearby."] = "Mostrar solo lanzamientos de enemigos en combate. Filtra enemigos inactivos lanzando hechizos cerca."
L["Only show other players' casts of these buffs."] = "Mostrar solo los lanzamientos de estos beneficios realizados por otros jugadores."
L["Only show this effect for other players' casts of the buff."] = "Mostrar este efecto solo para los lanzamientos del beneficio realizados por otros jugadores."
--[[Translation missing --]]
--[[ L["Only show this effect on your own frame. Use it for self-buffs such as Inner Fire."] = "Only show this effect on your own frame. Use it for self-buffs such as Inner Fire."--]] 
--[[Translation missing --]]
--[[ L["Only show this while the mouse is over the frame, fading in and out."] = "Only show this while the mouse is over the frame, fading in and out."--]] 
L["Only Show When Tanking"] = "Mostrar solo al estar tanqueando"
L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = "Solo se puede editar el diseño activo mientras los diseños automáticos están en ejecución."
L[ [=[Only the active layout can be edited
while auto layouts are running.]=] ] = "Solo se puede editar el diseño activo mientras los diseños automáticos están en ejecución."
L["Only the aura on the caster can be blacklisted. The aura on the target cannot be blacklisted due to Blizzard limitations."] = "Solo el aura en el lanzador del hechizo puede añadirse a la lista negra. El aura en el objetivo no puede bloquearse debido a limitaciones de Blizzard."
--[[Translation missing --]]
--[[ L["Only the current click-casting profile, %s, is reset. Your other click-casting profiles are untouched."] = "Only the current click-casting profile, %s, is reset. Your other click-casting profiles are untouched."--]] 
--[[Translation missing --]]
--[[ L["Only the current profile, %s, is reset. Your other profiles are untouched."] = "Only the current profile, %s, is reset. Your other profiles are untouched."--]] 
--[[Translation missing --]]
--[[ L["Only used when the frames wrap into more than one row"] = "Only used when the frames wrap into more than one row"--]] 
--[[Translation missing --]]
--[[ L["Only watch these players"] = "Only watch these players"--]] 
L["OOC"] = "No comb."
L["OOR"] = "F. alcance"
L["Opacity"] = "Opacidad"
L["Opacity of every unit frame. Multiplies with the out-of-range and health fades."] = "Opacidad de todos los marcos de unidad. Se combina multiplicativamente con las atenuaciones por estar fuera de alcance y por salud."
--[[Translation missing --]]
--[[ L["Open"] = "Open"--]] 
L["Open Aura Blacklist"] = "Abrir lista negra de auras"
L["Open Aura Designer"] = "Abrir diseñador de auras"
L["Open Cast History"] = "Abrir historial de lanzamientos"
L["Open Edit Mode"] = "Abrir modo edición"
L["Open edit mode to preview the Blizzard dispel overlay."] = "Abre el modo edición para previsualizar la superposición de disipación de Blizzard."
--[[Translation missing --]]
--[[ L["Open it in the Filter Designer."] = "Open it in the Filter Designer."--]] 
L["Open Menu"] = "Abrir menú"
L["Open Personal Targeted Spells"] = "Abrir hechizos dirigidos hacia ti"
L["Open Settings"] = "Abrir configuración"
L["open settings"] = "abrir configuración"
L["Open Settings Tab"] = "Abrir pestaña de configuración"
L["open the debug console page"] = "abrir la página de consola de depuración"
L["Open the Profiles tab to manage profiles"] = "Abre la pestaña de perfiles para gestionar perfiles"
L["Open this setting's own page and highlight it."] = "Abre la página propia de este ajuste y resáltalo."
L["Open Unit Menu"] = "Abre el menú de la unidad"
L["Open World"] = "Mundo abierto"
L["Opens it in the Filter Designer, where you can change which auras it holds."] = "Lo abre en el diseñador de filtros, donde puedes cambiar qué auras contiene."
L["Opens tab: %s"] = "Abre la pestaña: %s"
L["Option (Alt)"] = "Opción (Alt)"
L["Option A"] = "Opción A"
L["Option B"] = "Opción B"
L["Options"] = "Opciones"
L["Options:    [S] = Link Setting    [->] = Branch    [x] = Delete"] = "Opciones: [S] = Enlazar ajuste [->] = Rama [x] = Eliminar"
L["or "] = "o "
L["OR"] = "O"
L["Or enter Icon ID:"] = "O introduce el identificador de icono:"
L["Orange"] = "Naranja"
L["Order & Limits"] = "Orden y límites"
L["Order Applied"] = "Orden aplicado"
L["Orientation"] = "Orientación"
L["Other"] = "Otros"
L["Other (%d)"] = "Otros (%d)"
--[[Translation missing --]]
--[[ L["Other characters using this profile switch to Default at their next login."] = "Other characters using this profile switch to Default at their next login."--]] 
L["Other debuffs Blizzard flags for raid frames."] = "Otros perjuicios que Blizzard marca para los marcos de banda."
L["Other Frames"] = "Otros marcos"
L["Others' Heals"] = "Sanaciones de otros"
L["Others' Heals Color"] = "Color de las sanaciones de otros"
L["Others Only"] = "Solamente los otros"
L["Out of Combat"] = "Fuera de combate"
L["Out of combat"] = "Fuera de combate"
L["Out of Combat Frame Fade"] = "Atenuación de marco fuera de combate"
L["Out of Combat Only"] = "Solamente fuera de combate"
L["Out of combat, a frame under the mouse uses the in-combat opacity so you can still read and interact with it."] = "Fuera de combate, un marco bajo el mouse usa la opacidad de combate para que puedas seguir leyéndolo e interactuando con él."
L["Out of Range"] = "Fuera de alcance"
--[[Translation missing --]]
--[[ L["Out of range and out of combat fading."] = "Out of range and out of combat fading."--]] 
L["Out of Range Text"] = "Texto de fuera de alcance"
--[[Translation missing --]]
--[[ L["Outer"] = "Outer"--]] 
--[[Translation missing --]]
--[[ L["Outer: the portrait's side, on the edge away from the frame."] = "Outer: the portrait's side, on the edge away from the frame."--]] 
L["Outline"] = "Contorno"
L["Outlines the whole frame"] = "Contornea todo el marco"
--[[Translation missing --]]
--[[ L["Overflow (%)"] = "Overflow (%)"--]] 
--[[Translation missing --]]
--[[ L["overlap"] = "overlap"--]] 
L["Overlapping rule"] = "Regla solapada"
L["Overlaps with \"%s\""] = "Se superpone con \"%s\""
L["Overlaps with \"%s\" (%d-%d)"] = "Se superpone con \"%s\" (%d-%d)"
L["Overlaps with rule(s) %s. For names they share, the rule higher in the list wins."] = "Se solapa con la(s) regla(s) %s. Para los nombres que comparten, prevalece la regla más alta en la lista."
L["Overlay (on health bar)"] = "Superposición (en la barra de salud)"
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
L["Overlay Source"] = "Origen de la superposición"
L["Overridden"] = "Sobrescrito"
L["Overridden by Auto Layout"] = "Sobrescrito por diseño automático"
L["Overridden in this layout"] = "Sobrescrito en este diseño"
L["Override active"] = "Sobrescritura activa"
L["Override Border"] = "Sobrescribir borde"
L["Override Details"] = "Detalles de sobrescritura"
L["Override the addon's display language. Auto follows your WoW client language. Translations are community-contributed and may be incomplete."] = "Sobrescribe el idioma de visualización del addon. Automático sigue el idioma de tu cliente de WoW. Las traducciones son aportadas por la comunidad y pueden estar incompletas."
L["Overriding inherited value"] = "Sobrescribiendo valor heredado"
L["Owner's Class Color"] = "Color de la clase del dueño"
--[[Translation missing --]]
--[[ L["Padding"] = "Padding"--]] 
--[[Translation missing --]]
--[[ L["Page Tips"] = "Page Tips"--]] 
L["Pain"] = "Dolor"
L["Paladin"] = "Paladín"
--[[Translation missing --]]
--[[ L["Paladin Blessing"] = "Paladin Blessing"--]] 
L["Pandemic"] = "Endémico"
L["Pandemic Color"] = "Color de endémico"
L["Parentheses  (name)"] = "Paréntesis  (nombre)"
--[[Translation missing --]]
--[[ L["Parse a string first."] = "Parse a string first."--]] 
L["Parse String"] = "Analizar cadena"
--[[Translation missing --]]
--[[ L["Part"] = "Part"--]] 
L["Party"] = "Grupo"
L["PARTY"] = "GRUPO"
L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = [=[Los ajustes de %s de grupo y banda están sincronizados.
Haz clic para dejar de sincronizarlos.]=]
L[ [=[Party & Raid %s settings are synced.
Click to stop syncing.]=] ] = [=[Los ajustes de %s de grupo y banda están sincronizados.
Haz clic para dejar de sincronizarlos.]=]
--[[Translation missing --]]
--[[ L["Party and raid frames: layout, bars, auras and indicators."] = "Party and raid frames: layout, bars, auras and indicators."--]] 
L["Party Frames"] = "Marcos de grupo"
L["Party frames are currently disabled. Changes here will apply after re-enabling Party in the General tab and reloading."] = "Los marcos de grupo están actualmente desactivados. Los cambios se aplicarán tras reactivarlos en la pestaña General y recargar."
L["Party frames are disabled. Enable them in General settings to use party test mode."] = "Los marcos de grupo están desactivados. Actívelos en la configuración general para usar el modo de prueba de grupo."
L[ [=[Party Frames
Drag to move]=] ] = [=[Marcos de grupo
Arrastra para mover]=]
L["Party Pinned %d"] = "Grupo fijado %d"
L["Party Position"] = "Posición del grupo"
L["Party Slot %d"] = "Ranura de grupo %d"
L["Party to Raid"] = "Grupo a banda"
L["Party: %s"] = "Grupo: %s"
L["Party-only feature"] = "Función exclusiva de grupo"
L["Paste a filter string to import:"] = "Pega una cadena de filtro para importar:"
L["Paste a profile string to import:"] = "Pega una cadena de perfil para importar:"
--[[Translation missing --]]
--[[ L["Paste a string first."] = "Paste a string first."--]] 
--[[Translation missing --]]
--[[ L["Paste any DandersFrames string: a profile, a click-cast profile or a filter."] = "Paste any DandersFrames string: a profile, a click-cast profile or a filter."--]] 
L["Paste string above, then Parse"] = "Pega la cadena arriba y después en analizar"
L["Paste the wizard export string below:"] = "Pega la cadena de exportación del asistente a continuación:"
L["Paths are relative to your WoW folder and must start with Interface\\. Pasting a full path works — anything before 'Interface' is stripped. Leave empty for DF Icons."] = "Las rutas son relativas a tu carpeta de WoW y deben empezar por Interface\\\\. Pegar una ruta completa funciona — todo lo anterior a 'Interface' se elimina. Déjalo vacío para iconos de DF."
L["Pattern:"] = "Patrón:"
L["Pending Text"] = "Texto pendiente"
L["Per-aura overrides"] = "Sobrescrituras por aura"
L["Percent"] = "Por ciento"
L["Percentage"] = "Porcentaje"
L["Performance"] = "Rendimiento"
L["Permanent Mover"] = "Control de arrastre permanente"
L["Per-setting reset is not available for Aura Designer"] = "No se puede restablecer ajustes individualmente en el diseñador de auras"
L["Persist (sec)"] = "Persistir (seg)"
L["Persist (seconds)"] = "Persistir (segundos)"
L["Personal Targeted"] = "Dirigidos hacia ti"
L["Personal Targeted Spells"] = "Hechizos dirigidos hacia ti"
L["Personal Targeted Spells: cast pickup, target changes, and why a cast was skipped"] = "Hechizos dirigidos hacia ti: detección de lanzamientos, cambios de objetivo y motivos por los que se omitió un lanzamiento"
--[[Translation missing --]]
--[[ L["PET"] = "PET"--]] 
--[[Translation missing --]]
--[[ L["Pet"] = "Pet"--]] 
L["Pet Buffs"] = "Beneficios de mascota"
L["Pet frame lifecycle and visibility"] = "Ciclo de vida y visibilidad de los marcos de mascota"
L["Pet Frame Settings"] = "Configuración del marco de mascotas"
L["Pet Frames"] = "Marcos de mascota"
L["Pet frames are grouped together in a separate container."] = "Los marcos de mascotas se agrupan en un contenedor aparte."
L["Pet frames are positioned relative to their owner's frame."] = "Los marcos de mascotas se posicionan en relación con el marco de su dueño."
L["Pet Spacing"] = "Espaciado de mascotas"
L["Phased"] = "Faseado"
L["Phased Icon"] = "Icono de faseado"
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
L["Pick a Text Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "Elige un preajuste de diseñador de textos para este diseño. 'Heredar (Global)' seguirá el global."
L["Pick a Text Designer template below for this layout. 'Inherit (Global)' follows your global one."] = "Elige una plantilla de diseñador de textos para este diseño. 'Heredar (Global)' seguirá la global."
L["Pick an Aura Designer preset below for this layout. 'Inherit (Global)' follows your global one."] = "Elige un preajuste de diseñador de auras para este diseño. 'Heredar (Global)' seguirá el global."
L["Pick an Aura Designer template below for this layout. 'Inherit (Global)' follows your global one."] = "Elige una plantilla de diseñador de auras para este diseño. 'Heredar (Global)' seguirá la global."
--[[Translation missing --]]
--[[ L["Pick two frames to link, like Focus and Target. A frame can be linked to one other frame at a time."] = "Pick two frames to link, like Focus and Target. A frame can be linked to one other frame at a time."--]] 
--[[Translation missing --]]
--[[ L["Pick two frames, then Link."] = "Pick two frames, then Link."--]] 
L["Picked setting: %s%s%s from tab %s%s%s"] = "Ajuste seleccionado: %s%s%s de la pestaña %s%s%s"
--[[Translation missing --]]
--[[ L["Pill"] = "Pill"--]] 
--[[Translation missing --]]
--[[ L["Pin"] = "Pin"--]] 
--[[Translation missing --]]
--[[ L["Pin settings in popout"] = "Pin settings in popout"--]] 
L["Ping Icon"] = "Icono de marca"
--[[Translation missing --]]
--[[ L[ [=[Ping icons in raids need the hidden Blizzard raid frames running in the background. Reload to apply this.

Reload now?]=] ] = [=[Ping icons in raids need the hidden Blizzard raid frames running in the background. Reload to apply this.

Reload now?]=]--]] 
L[ [=[Ping icons in raids need the hidden Blizzard raid frames running in the background. Reload to apply this.

Reload now?]=] ] = [=[Los iconos de las marcas en bandas necesitan que los marcos de banda ocultos de Blizzard estén ejecutándose en segundo plano. Recarga para aplicar este cambio. 

¿Recargar ahora?]=]
L["Pinned"] = "Fijado"
L["pinned"] = "fijado"
L["Pinned %d"] = "Fijado %d"
L["Pinned Frames"] = "Marcos fijados"
L["Pinned frames are a party/raid feature. Leave on to keep them hidden in arena and battlegrounds, where the constant unit churn can hurt performance. Applies to both party and raid pinned sets."] = "Los marcos fijados son una función de grupo/banda. Déjalo activado para mantenerlos ocultos en arenas y campos de batalla, donde el cambio constante de unidades puede afectar al rendimiento. Se aplica tanto a conjuntos fijados de grupo como de banda."
L["Pinned frames are based on your Party or Raid frames — choose which below. Change any setting to override it for these frames; use the reset button beside an overridden setting to revert it to the inherited value."] = "Los marcos fijados se basan en tus marcos de grupo o banda — elige cuál abajo. Cambia cualquier ajuste para sobrescribirlo en estos marcos; usa el botón de restablecer junto a un ajuste sobrescrito para volver al valor heredado."
L["Pinned frames init, layout changes, boss handler, test mode"] = "Inicialización de marcos fijados, cambios de diseño, controlador de jefes y modo de prueba"
L["Pinned Units"] = "Unidades fijadas"
L["Pip Color"] = "Color de los indicadores"
--[[Translation missing --]]
--[[ L["Pip Gap"] = "Pip Gap"--]] 
L["Pip Height"] = "Altura de los indicadores"
--[[Translation missing --]]
--[[ L["Pips"] = "Pips"--]] 
--[[Translation missing --]]
--[[ L["Pixel-Perfect"] = "Pixel-Perfect"--]] 
L["Pixel-Perfect Scaling"] = "Escalado perfecto al píxel"
L["Place %s at %s"] = "Coloca %s en %s"
L["Placed"] = "Colocado"
L["PLACED ON FRAME"] = "COLOCADO EN EL MARCO"
L["Placed on the Frame"] = "Colocado en el marco"
--[[Translation missing --]]
--[[ L["Placement"] = "Placement"--]] 
L["PLACEMENT"] = "COLOCACIÓN"
L["Play Once"] = "Reproducir una vez"
L["Play when the buff is applied"] = "Reproducir cuando se aplique el beneficio"
--[[Translation missing --]]
--[[ L["Player"] = "Player"--]] 
--[[Translation missing --]]
--[[ L["PLAYER"] = "PLAYER"--]] 
--[[Translation missing --]]
--[[ L["Player (in raid)"] = "Player (in raid)"--]] 
--[[Translation missing --]]
--[[ L["Player and Target show different icons (resting, combat, leader)."] = "Player and Target show different icons (resting, combat, leader)."--]] 
L["Player Dispellable"] = "Disipable por el jugador"
L["Player Frames"] = "Marcos de jugadores"
L["Player Range"] = "Rango de jugadores"
--[[Translation missing --]]
--[[ L["Player, target, target of target, focus, pet and boss frames."] = "Player, target, target of target, focus, pet and boss frames."--]] 
--[[Translation missing --]]
--[[ L["Players"] = "Players"--]] 
L["Players Grow From"] = "Los jugadores crecerán desde"
L["Players Per Column"] = "Jugadores por columna"
L["Players Per Row"] = "Jugadores por fila"
L["Players stack horizontally, groups grow top-to-bottom."] = "Los jugadores se apilan horizontalmente; los grupos crecen de arriba hacia abajo."
L["Players stack vertically, groups grow left-to-right."] = "Los jugadores se apilan verticalmente; los grupos crecen de izquierda a derecha."
L["Players you add yourself (drag, the role buttons, or Add Offline Player) always stay pinned. This only affects members added automatically by role: leave it on to keep them after they go offline or leave the group, or off to drop them from the set."] = "Los jugadores que añadas tú mismo (arrastrando, mediante los botones de función o con añadir jugador desconectado) permanecen siempre fijados. Esto solo afecta a los miembros añadidos automáticamente por función: déjalo activado para conservarlos después de que se desconecten o abandonen el grupo, o desactívalo para eliminarlos del conjunto."
L["Plays a sound. Nothing changes on the frame."] = "Reproduce un sonido. No cambia nada en el marco."
--[[Translation missing --]]
--[[ L["Plays your chosen sound when a group member's cooldown makes them worth infusing."] = "Plays your chosen sound when a group member's cooldown makes them worth infusing."--]] 
L["Please enter a macro name"] = "Introduce un nombre de macro"
L["Please enter a profile name."] = "Por favor, introduce un nombre de perfil."
L["Please enter a spell name"] = "Introduce un nombre de hechizo"
L["Please enter macro text"] = "Introduce el texto de la macro"
L["Please select an action!"] = "¡Por favor, selecciona una acción!"
L["Please set a binding key first."] = "Establece primero una tecla de atajo."
L["Poison"] = "Veneno"
--[[Translation missing --]]
--[[ L["Poison debuffs, whoever can dispel them."] = "Poison debuffs, whoever can dispel them."--]] 
L["Popup and dialog config errors"] = "Errores de configuración de ventanas emergentes y diálogos"
--[[Translation missing --]]
--[[ L["Portrait"] = "Portrait"--]] 
--[[Translation missing --]]
--[[ L["Portrait Alpha"] = "Portrait Alpha"--]] 
--[[Translation missing --]]
--[[ L["Portrait: on the portrait's top and bottom edges, clear of auras and cast bars. Uses the frame when the portrait is off or sits inside the frame."] = "Portrait: on the portrait's top and bottom edges, clear of auras and cast bars. Uses the frame when the portrait is off or sits inside the frame."--]] 
L["Position"] = "Posición"
L["Position & anchors"] = "Posición y anclajes"
--[[Translation missing --]]
--[[ L["Position & Direction"] = "Position & Direction"--]] 
L["Position managed by: %s"] = "Posición gestionada por: %s"
--[[Translation missing --]]
--[[ L["position mirrored"] = "position mirrored"--]] 
--[[Translation missing --]]
--[[ L["position mirrored, size and style shared"] = "position mirrored, size and style shared"--]] 
L["Position Overridden"] = "Posición sobrescrita"
L["Position reset."] = "Posición restablecida."
--[[Translation missing --]]
--[[ L["position shared"] = "position shared"--]] 
--[[Translation missing --]]
--[[ L["position, size and style shared"] = "position, size and style shared"--]] 
--[[Translation missing --]]
--[[ L["Positions mirror. %s keeps its own size and style."] = "Positions mirror. %s keeps its own size and style."--]] 
--[[Translation missing --]]
--[[ L["Potions"] = "Potions"--]] 
L["Power"] = "Poder"
L["Power %"] = "% de poder"
L["Power Bar Alpha"] = "Opacidad de la barra de poder"
L["Power Bar Color"] = "Color de la barra de poder"
L["Power Bar Height"] = "Altura de la barra de poder"
L["Power Deficit"] = "Poder faltante"
L["Power Externals"] = "Potenciadores externos"
--[[Translation missing --]]
--[[ L["Power Infusion"] = "Power Infusion"--]] 
--[[Translation missing --]]
--[[ L["Power Infusion Helper"] = "Power Infusion Helper"--]] 
--[[Translation missing --]]
--[[ L["Power Infusion, their cooldown, or one per cooldown they have up."] = "Power Infusion, their cooldown, or one per cooldown they have up."--]] 
L["Power Type"] = "Tipo de poder"
L["Power Type gives each resource its own game colour — blue mana, yellow energy, red rage. Class colours every bar by the unit's class instead, and Custom uses one fixed colour for everyone."] = "Tipo de poder da a cada recurso su propio color del juego — maná azul, energía amarilla, ira roja. Clase colorea cada barra según la clase de la unidad, y Personalizado usa un único color fijo para todos."
L["Power Type String"] = "Texto del tipo de poder"
L["Power Word: Fortitude (Priest)"] = "Palabra de poder: entereza (Sacerdote)"
L["Pre-configure players before they join the group"] = "Preconfigura jugadores antes de que se unan al grupo."
L["Prefix"] = "Prefijo"
L["Preset:"] = "Preajuste:"
--[[Translation missing --]]
--[[ L["Preset: %s"] = "Preset: %s"--]] 
--[[Translation missing --]]
--[[ L["Presets"] = "Presets"--]] 
L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = [=[Pulsa cualquier tecla, botón del mouse o mue-
ve la rueda (con modificadores opcionales)]=]
L[ [=[Press any key, mouse button, or scroll wheel
(with modifiers if desired)]=] ] = [=[Pulsa cualquier tecla, botón del mouse o mue-
ve la rueda (con modificadores opcionales)]=]
L["Press Ctrl+A to select all, then Ctrl+C to copy"] = "Pulsa Control+A para seleccionar todo y luego Control+C para copiar."
L["Press Ctrl+C to copy, then Escape to close"] = "Pulsa Control+C para copiar y luego Escape para cerrar."
L["Press Ctrl+C to copy:"] = "Pulsa Control+C para copiar:"
L["Press key/click/scroll..."] = "Pulsa la tecla/haz clic/desplaza..."
L["Preview"] = "Previsualización"
--[[Translation missing --]]
--[[ L["Preview Frames"] = "Preview Frames"--]] 
L["Preview placeholder (visual mockup)"] = "Vista previa de ejemplo (representación visual)"
L["Preview Scale"] = "Escala de previsualización"
L["Preview Sound"] = "Previsualizar sonido"
L["Preview:"] = "Previsualización:"
L["Priest"] = "Sacerdote"
L["Priority"] = "Prioridad"
L["Priority Debuffs"] = "Perjuicios prioritarios"
L["Priority:"] = "Prioridad:"
L["Private Aura Dispel Overlay"] = "Superposición de disipación de aura privada"
L["Private Aura Dispels"] = "Disipaciones de aura privada"
L["Private Aura Overlay Setup"] = "Configuración de superposición de aura privada"
L["Proc"] = "Activación"
L["Proc Start Flash"] = "Destello de inicio de activación"
--[[Translation missing --]]
--[[ L["Profile"] = "Profile"--]] 
L["Profile \"%s\" has no overrides."] = "El perfil '%s' no tiene sobreescrituras."
L["Profile '%s' already exists."] = "El perfil '%s' ya existe."
L["Profile '%s' does not exist."] = "El perfil '%s' no existe."
L["Profile Actions"] = "Acciones de perfil"
L["Profile imported successfully!"] = "¡Perfil importado correctamente!"
L["Profile imported: %s"] = "Perfil importado: %s"
L["Profile load, save, switch, full refresh"] = "Carga, guardado, cambio y actualización completa de perfil"
L["Profile matched to loadout"] = "Perfil según selección"
L["Profile Name"] = "Nombre del perfil"
L["Profile not found"] = "Perfil no encontrado"
--[[Translation missing --]]
--[[ L["Profile reset to defaults: %s"] = "Profile reset to defaults: %s"--]] 
L["Profile Settings"] = "Configuración de perfil"
L["Profile switch to '%s' queued (in combat)"] = "Cambio al perfil '%s' en cola (en combate)"
L["Profile:"] = "Perfil:"
L["Profile: %s"] = "Perfil: %s"
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[Perfil: %s%s%s
%s%d compatible%s %s%d incompatible%s %s%d total%s]=]
L[ [=[Profile: %s%s%s
%s%d compatible%s   %s%d incompatible%s   %s%d total%s]=] ] = [=[Perfil: %s%s%s
%s%d compatible%s %s%d incompatible%s %s%d total%s]=]
L["Profiles"] = "Perfiles"
--[[Translation missing --]]
--[[ L["Profiles From Another Game Version"] = "Profiles From Another Game Version"--]] 
L["Profiles include both Party and Raid settings. Exporting and importing always works on the profile as a whole, no matter which mode tab is selected above. Use the 'Export for' and 'Import for' checkboxes in each column to choose which mode's settings are included."] = "Los perfiles incluyen la configuración de grupo y de banda. Exportar e importar siempre funciona sobre el perfil completo, sin importar qué pestaña de modo esté seleccionada arriba. Usa las casillas 'Exportar para' e 'Importar para' de cada columna para elegir qué configuración de modo se incluye."
--[[Translation missing --]]
--[[ L["Profiles include both Party and Raid settings. Use the 'Export for' and 'Import for' checkboxes to choose which mode's settings are included."] = "Profiles include both Party and Raid settings. Use the 'Export for' and 'Import for' checkboxes to choose which mode's settings are included."--]] 
L["Pull Timer"] = "Temporizador para iniciar combate"
L["Pull Timer Duration"] = "Duración del temporizador para iniciar combate"
L["Pulls the border inward (positive) or pushes it outward (negative) from the edge. Thickness is how heavy the line is, Inset is how far in it sits, Offset slides the whole border sideways."] = "Tira del borde hacia adentro (positivo) o lo empuja hacia afuera (negativo) desde el borde. Grosor es cuán gruesa es la línea, Margen es a qué distancia se sitúa, Desplazamiento desliza todo el borde hacia los lados."
L["Pulsate"] = "Pulsante"
L["Pulsate Backing Frame"] = "Marco de fondo pulsante"
L["Pulsate Border"] = "Borde pulsante"
L["Pulse"] = "Pulso"
L["Pulse Animation"] = "Animación de pulso"
L["Pulse Overlay"] = "Superposición pulsante"
L["Pulses the highlight in and out instead of holding it steady."] = "Hace que el resaltado pulse hacia dentro y hacia fuera en lugar de mantenerlo fijo."
--[[Translation missing --]]
--[[ L["Purgeable"] = "Purgeable"--]] 
L["Purple"] = "Morado"
L["Puts an icon on the party member an enemy is about to hit, so you can react to incoming danger. It works by matching the enemy's target to your group by class, role, race, and sex."] = "Coloca un icono sobre el miembro del grupo al que un enemigo está a punto de golpear, para que puedas reaccionar al peligro entrante. Funciona emparejando el objetivo del enemigo con tu grupo según clase, función, raza y sexo."
--[[Translation missing --]]
--[[ L["PvP Icon"] = "PvP Icon"--]] 
--[[Translation missing --]]
--[[ L["Quarter"] = "Quarter"--]] 
L["Question"] = "Pregunta"
L["Question:"] = "Pregunta:"
L["Quick Bind"] = "Atajo rápido"
L["Quick Bind Mode"] = "Modo de atajo rápido"
L["Quick Macro"] = "Macro rápida"
L["Quick Macro Builder"] = "Creador rápido de macros"
L["QUICK PRESETS"] = "AJUSTES PREDEFINIDOS RÁPIDOS"
L["Quick Switch CC Profile"] = "Cambio rápido de perfil de lanzamiento por clic"
L["Quick Switch Profile"] = "Cambio rápido de perfil"
L["Race"] = "Raza"
L["Race / Level / Faction"] = "Raza / Nivel / Facción"
L["Racial"] = "Racial"
L["Racials"] = "Raciales"
L["Rage"] = "Ira"
L["Raid"] = "Banda"
L["RAID"] = "BANDA"
L["Raid Auto Layouts"] = "Diseños automáticos de banda"
L["Raid Buffs"] = "Beneficios de banda"
L["Raid container position writes (jumping/stuck-position bug)"] = "Escrituras de posición del contenedor de banda (error de salto/posición atascada)"
L["Raid Cooldowns"] = "«Cooldowns» de banda"
L["Raid Debuffs"] = "Perjuicios de banda"
L["Raid Frames"] = "Marcos de banda"
L["Raid frames are currently disabled. Changes here will apply after re-enabling Raid in the General tab and reloading."] = "Los marcos de banda están actualmente desactivados. Los cambios se aplicarán tras reactivarlos en la pestaña General y recargar."
L["Raid frames are disabled. Enable them in General settings to use raid test mode."] = "Los marcos de banda están desactivados. Actívalos en la configuración general para usar el modo de prueba de banda."
L["Raid frames centered."] = "Marcos de banda centrados."
L["Raid Group %d"] = "Grupo de banda %d"
L["Raid Group %d (header)"] = "Grupo de banda %d (encabezado)"
L["Raid Group Labels"] = "Etiquetas de grupo de banda"
L["Raid In Combat"] = "Banda en combate"
L["Raid Layout Mode"] = "Modo de diseño de banda"
L["Raid Pinned %d"] = "Banda fijada %d"
L["Raid Position"] = "Posición de la banda"
L["Raid position reset."] = "Restablecida posición de la banda."
L["Raid Role (MT/MA)"] = "Función en banda (TP/AP)"
L["Raid Role Icon (MT/MA)"] = "Icono de función en banda (TP/AP)"
L["Raid Slot %d"] = "Ranura de banda %d"
L["Raid Target Icon"] = "Icono de objetivo de banda"
L["Raid to Party"] = "Banda a grupo"
L["Raid/Party"] = "Banda/Grupo"
L["Raid: %s"] = "Banda: %s"
L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = "Banda: El diseño de grupo ordena dentro de cada grupo. El diseño de cuadrícula plana ordena a todos los jugadores juntos."
L[ [=[Raid: Group layout sorts within each group.
Flat grid layout sorts all players together.]=] ] = "Banda: El diseño de grupo ordena dentro de cada grupo. El diseño de cuadrícula plana ordena a todos los jugadores juntos."
L["Raids"] = "Bandas"
L["Raids, battlegrounds (1-40)"] = "Bandas, campos de batalla (1-40)"
L["Raise strata or frame level if the overlay is hidden by frame text on short/wide frames."] = "Aumenta la prioridad o el nivel de marco si la superposición queda oculta por el texto del marco en marcos cortos/anchos."
L["Raise to HIGH if boss debuff icons render behind the frame on small icon sizes."] = "Aumenta a ALTO si los iconos de perjuicios de jefe aparecen detrás del marco con tamaños de icono pequeños."
--[[Translation missing --]]
--[[ L["Range"] = "Range"--]] 
L["Range Check Interval"] = "Intervalo de comprobación de alcance"
L["Range Check Spell"] = "Hechizo de comprobación de alcance"
L["Range fading checks and cache decisions"] = "Comprobaciones de atenuación por distancia y decisiones de caché"
L["Ranged DPS"] = "DPS a distancia"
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
L["Ready Check"] = "Comprobación de listos"
L["Ready Check Icon"] = "Icono de comprobación de listos"
--[[Translation missing --]]
--[[ L["Ready to add"] = "Ready to add"--]] 
L["Ready to copy"] = "Listo para copiar"
L["Rebuild the element list from your current built-in name, health, and status text. This replaces all existing Text Designer elements for this mode."] = "Reconstruye la lista de elementos a partir de los textos integrados actuales de nombre, salud y estado. Esto reemplaza todos los elementos existentes del diseñador de textos para este modo."
L["Received Nicknames"] = "Apodos recibidos"
L["Received nicknames"] = "Apodos recibidos"
L["Received only"] = "Solo los recibidos"
L["Recent"] = "Recientes"
L["Recolours the frame background"] = "Cambia el color del fondo del marco"
L["Recolours the frame itself"] = "Cambia el color del propio marco"
L["Recolours the health bar"] = "Cambia el color de la barra de salud"
L["Recolours the health numbers"] = "Cambia el color de los números de salud"
L["Recolours the player's name"] = "Cambia el color del nombre del jugador"
L["Recommendation:"] = "Recomendación:"
L["Recommended"] = "Recomendado"
L["Recommended: enable 'All Debuffs' to see all relevant debuffs, especially for healers."] = "Recomendado: activa 'Todos los perjuicios' para ver todos los perjuicios relevantes, especialmente para sanadores."
L["Recovered %d raid settings from interrupted auto layout editing session."] = "Se recuperaron %d ajustes de banda de la sesión de edición de diseño automático interrumpida."
L["Red"] = "Rojo"
L["Red X"] = "X roja"
--[[Translation missing --]]
--[[ L["Redid: %s"] = "Redid: %s"--]] 
--[[Translation missing --]]
--[[ L["Redo"] = "Redo"--]] 
L["Reduced Max Health"] = "Salud máxima reducida"
L["Refresh"] = "Refrescar"
L["Reload"] = "Recargar"
L["Reload & Disable Blizzard Party"] = "Recargar y desactivar marcos de grupo de Blizzard"
L["Reload & Disable Blizzard Raid"] = "Recargar y desactivar marcos de banda de Blizzard"
L["Reload & Enable Blizzard Party"] = "Recargar y activar marcos de grupo de Blizzard"
L["Reload & Enable Blizzard Raid"] = "Recargar y activar marcos de banda de Blizzard"
L["Reload Later"] = "Recargar más tarde"
L["Reload Now"] = "Recargar ahora"
L["Reload Required"] = "Recarga requerida"
L["Reload separators and init confirmation"] = "Recarga de separadores y confirmación de inicialización"
--[[Translation missing --]]
--[[ L["Reload to finish turning on Unit Frames."] = "Reload to finish turning on Unit Frames."--]] 
L["Reload UI"] = "Recargar interfaz"
--[[Translation missing --]]
--[[ L["Remaining"] = "Remaining"--]] 
--[[Translation missing --]]
--[[ L["Remaining / Total"] = "Remaining / Total"--]] 
L["Remove"] = "Eliminar"
L["Remove all bindings from the current profile."] = "Eliminar todos los atajos del perfil actual."
L["Remove Offline"] = "Eliminar descon."
L["Remove Pinned Set"] = "Eliminar conjunto fijado"
--[[Translation missing --]]
--[[ L["Remove this bar."] = "Remove this bar."--]] 
L["Remove this condition group."] = "Eliminar este grupo de condiciones."
L["Remove this pinned set? Its members and settings will be lost."] = "¿Eliminar este conjunto fijado? Se perderán sus miembros y ajustes."
--[[Translation missing --]]
--[[ L["Remove this ring."] = "Remove this ring."--]] 
L["Remove this stop"] = "Eliminar este punto"
L["Removes all Aura Designer overrides from this auto layout, restoring it to match your global profile."] = "Elimina todas las modificaciones del diseñador de auras de este diseño automático, restaurándolo para que coincida con tu perfil global."
--[[Translation missing --]]
--[[ L["Removes this link. Both frames keep the settings they have now. Nothing is reset."] = "Removes this link. Both frames keep the settings they have now. Nothing is reset."--]] 
L["Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved."] = "Elimina los miembros fijados de este conjunto de tus marcos principales de grupo/banda para que solo aparezcan en el conjunto fijado. Se aplica fuera del combate. Se conserva la configuración de ordenación de los marcos."
--[[Translation missing --]]
--[[ L["Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved. Players who join during combat appear on the main frames when combat ends."] = "Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved. Players who join during combat appear on the main frames when combat ends."--]] 
L["Removes your player frame from the DandersFrames party display."] = "Elimina tu marco de jugador del marco de grupo de DanderFrames."
L["Rename"] = "Renombrar"
--[[Translation missing --]]
--[[ L["Rename Current Profile"] = "Rename Current Profile"--]] 
L["Rename filter:"] = "Renombrar filtro:"
L["Rename preset:"] = "Renombrar preajuste:"
L["Rename Profile"] = "Renombrar perfil"
L["Rename template:"] = "Renombrar plantilla:"
--[[Translation missing --]]
--[[ L["Renamed profile '%s' to '%s'."] = "Renamed profile '%s' to '%s'."--]] 
L["Renamed profile: %s → %s"] = "Perfil renombrado: %s → %s"
L["Rendering"] = "Renderizado"
L["Renders text with signed-distance-field smoothing for sharper edges at any size. Applies to None and Outline styles only (not Monochrome, Thick, or Shadow)."] = "Renderiza el texto usando suavizado por campo de distancias con signo (SDF) para obtener bordes más nítidos a cualquier tamaño. Solo se aplica a los estilos Ninguno y Contorno (no a Monocromo, Grueso ni Sombra)."
L["Replace"] = "Reemplazar"
L["Replace Blizzard's color picker with the DandersFrames color picker for this addon."] = "Reemplaza el selector de color de Blizzard por el selector de color de DandersFrames para este addon."
L["Replace Buffs"] = "Reemplazar beneficios"
L["Replace character names with custom nicknames on party and raid frames."] = "Reemplaza los nombres de personaje con apodos personalizados en los marcos de grupo y banda."
L["Request"] = "Solicitar"
L["Res + Mass"] = "Res + Masa"
L["Res + Mass + Combat"] = "Res + Masa + Combate"
L["Reset"] = "Restablecer"
L["Reset %d %s settings to defaults."] = "Restablecer %d configuraciones de %s a los valores predeterminados."
L["Reset %s settings on %s mode to defaults. Other settings are not affected."] = "Restablecer la configuración de %s en el modo %s a los valores predeterminados. Las demás configuraciones no se verán afectadas."
L["Reset %s settings to defaults. This cannot be undone."] = "Restablecer la configuración de %s a los valores predeterminados. Esto no se puede deshacer."
--[[Translation missing --]]
--[[ L[ [=[Reset %s settings to defaults?

%s keeps its text: this frame gets its own template, and its text look is no longer linked.

This cannot be undone.]=] ] = [=[Reset %s settings to defaults?

%s keeps its text: this frame gets its own template, and its text look is no longer linked.

This cannot be undone.]=]--]] 
L[ [=[Reset %s settings to defaults?

%s

This cannot be undone.]=] ] = [=[¿Restablecer la configuración de %s a los valores predeterminados?

%s

Esto no se puede deshacer.]=]
--[[Translation missing --]]
--[[ L[ [=[Reset %s settings to defaults?

The linked settings on %s are reset too.

This cannot be undone.]=] ] = [=[Reset %s settings to defaults?

The linked settings on %s are reset too.

This cannot be undone.]=]--]] 
L[ [=[Reset %s settings to defaults?

This cannot be undone.]=] ] = [=[¿Restablecer la configuración de %s a los valores predeterminados?

Esto no se puede deshacer.]=]
L[ [=[Reset %s settings to defaults?

This only affects %s settings on the current %s mode. This cannot be undone.]=] ] = [=[¿Restablecer la configuración de %s a los valores predeterminados?

Esto solo afecta a la configuración de %s en el modo %s. Esto no se puede deshacer.]=]
L[ [=[Reset %s settings to defaults?

%s

This cannot be undone.]=] ] = [=[¿Restablecer la configuración de %s a los valores predeterminados?

%s

Esto no se puede deshacer.]=]
L[ [=[Reset %s settings to defaults?

This cannot be undone.]=] ] = [=[¿Restablecer la configuración de %s a los valores predeterminados? 

Esto no se puede deshacer.]=]
L[ [=[Reset %s settings to defaults?

This only affects %s settings on the current %s mode. This cannot be undone.]=] ] = [=[¿Restablecer la configuración de %s a los valores predeterminados? 

Esto solo afecta a la configuración de %s en el modo %s. Esto no se puede deshacer.]=]
--[[Translation missing --]]
--[[ L["Reset %s?"] = "Reset %s?"--]] 
L["Reset All Aura Configs"] = "Restablecer todas las configuraciones de auras"
L[ [=[Reset ALL aura configurations to defaults?

This cannot be undone.]=] ] = [=[¿Restablecer TODAS las configuraciones de auras a los valores predeterminados?
 
Esto no se puede deshacer.]=]
L[ [=[Reset ALL aura configurations to defaults?

This cannot be undone.]=] ] = [=[¿Restablecer TODAS las configuraciones de auras a los valores predeterminados? 
 
Esto no se puede deshacer.]=]
L[ [=[Reset all Aura Designer settings in this auto layout to match your global profile?

This cannot be undone.]=] ] = [=[¿Deseas restablecer todos los ajustes del diseñador de auras en este diseño automático para que coincidan con tu perfil global?

Esta acción es irreversible.]=]
L[ [=[Reset all Aura Designer settings in this auto layout to match your global profile?

This cannot be undone.]=] ] = [=[¿Deseas restablecer todos los ajustes del diseñador de auras en este diseño automático para que coincidan con tu perfil global?

Esta acción es irreversible.]=]
L[ [=[Reset all bindings to defaults?

This will set:
• Left Click = Target Unit
• Right Click = Open Menu

%sThis cannot be undone.%s]=] ] = [=[¿Restablecer todos los atajos a los valores predeterminados?

Esto configurará:
• Clic izquierdo = Seleccionar objetivo
• Clic derecho = Abrir menú 

%sEsto no se puede deshacer.%s]=]
L[ [=[Reset all bindings to defaults?

This will set:
• Left Click = Target Unit
• Right Click = Open Menu

%sThis cannot be undone.%s]=] ] = [=[¿Restablecer todos los atajos a los valores predeterminados?

Esto configurará:
• Clic izquierdo = Seleccionar objetivo
• Clic derecho = Abrir menú 

%sEsto no se puede deshacer.%s]=]
L["Reset All to Default"] = "Restablecer todo a valores predeterminados"
L["Reset Aura Designer to Global"] = "Restablecer el diseñador de auras a la configuración global"
L["Reset bindings to defaults (Target + Menu). %d custom binding(s) removed."] = "Restablecidos atajos a los valores predeterminados (Objetivo + Menú). Se eliminaron %d atajo(s) personalizado(s)."
L["Reset Border to Inherited"] = "Restablecer borde al heredado"
L["Reset Colors to Default"] = "Restablecer colores por defecto"
--[[Translation missing --]]
--[[ L[ [=[Reset current profile to defaults?
Everything in it goes back to how a new profile starts, including Party, Raid, colours and auto layouts.]=] ] = [=[Reset current profile to defaults?
Everything in it goes back to how a new profile starts, including Party, Raid, colours and auto layouts.]=]--]] 
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[¿Restablecer el perfil actual a los valores predeterminados?
Esto restablecerá tanto la configuración de grupo como la de banda.]=]
L[ [=[Reset current profile to defaults?
This will reset BOTH Party and Raid settings.]=] ] = [=[¿Restablecer el perfil actual a los valores predeterminados?
Esto restablecerá tanto la configuración de grupo como la de banda.]=]
L["Reset Page"] = "Restablecer página"
L["reset party + raid profiles to defaults"] = "restablecer perfiles de grupo y banda a los valores predeterminados"
L["Reset Position"] = "Restablecer posición"
L["Reset Position to Global"] = "Restablecer posición al global"
L["Reset Profile to Defaults"] = "Restablecer perfil a valores por defecto"
L["reset settings window size/position"] = "restablecer tamaño/posición de la ventana de configuración"
L["Reset this setting to its global value."] = "Restablecer este ajuste a su valor global."
L["Reset to Default"] = "Restablecer por defecto"
L["Reset to Defaults"] = "Restablecer valores predeterminados"
L["Reset to Global"] = "Restablecer a la global"
L["Reset to Global Order"] = "Restablecer al orden global"
L["Reset to inherited value"] = "Restablecer al valor heredado"
L["Reset: %s"] = "Restablecer: %s"
--[[Translation missing --]]
--[[ L["Resolve"] = "Resolve"--]] 
L["Resource Bar"] = "Barra de recursos"
L["Resource Bar Settings"] = "Configuración de la barra de recursos"
L["Resource Colors"] = "Colores de recursos"
L["Rested Indicator"] = "Indicador de descanso"
--[[Translation missing --]]
--[[ L["Resting Icon"] = "Resting Icon"--]] 
L["Restore this filter's spell list to its defaults. Other filters are not affected."] = "Restaurar la lista de hechizos de este filtro a sus valores predeterminados. Los demás filtros no se verán afectados."
--[[Translation missing --]]
--[[ L["Result"] = "Result"--]] 
L["Result: %s"] = "Resultado: %s"
L["Resurrection"] = "Resurrección"
L["Resurrection Icon"] = "Icono de resurrección"
L["Resurrection Icon Tooltips"] = "Desc. emergentes de icono de resurrección"
L["Resurrection Incoming"] = "Resurrección entrante"
L["Resurrection Pending"] = "Resurrección pendiente"
L["Reverse Fill"] = "Llenado inverso"
L["Reverse Fill Direction"] = "Dirección de llenado inverso"
L["Reverse Order"] = "Orden inverso"
L["Reverse Overlay Fill"] = "Relleno de superposición inverso"
L["Reverse Position"] = "Posición inversa"
L["Reverse the sort direction."] = "Invierte la dirección de ordenación."
L["Right"] = "Derecha"
L["Right Click"] = "Clic derecho"
L["Right Edge"] = "Borde derecho"
L["Right Edge is not available in the Blizzard API."] = "Borde derecho no disponible en la API de Blizzard."
L["Right of Health Bar"] = "A la derecha de la barra de salud"
L["Right of Owner"] = "A la derecha del dueño"
L["Right of Party"] = "A la derecha del grupo"
L["Right of Raid"] = "A la derecha de la banda"
L["Right to Left"] = "Derecha a izquierda"
L["Right-click"] = "Clic derecho"
L["Right-click to delete"] = "Clic derecho para eliminar"
L["Right-click to save"] = "Clic derecho para guardar"
L["Right-Click:"] = "Clic derecho:"
L["Right-click: Edit/View"] = "Clic derecho: Editar/Ver"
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
L["Ripple"] = "Onda"
L["Rogue"] = "Pícaro"
L["Role"] = "Función"
L["Role Colors"] = "Colores de función"
L["Role Debuffs"] = "Perjuicios de función"
L["Role Icon"] = "Icono de función"
L["Role icon show/hide decisions and combat transitions"] = "Decisiones de mostrar/ocultar icono de función y transiciones de combate"
L["Role Priority"] = "Prioridad de función"
--[[Translation missing --]]
--[[ L["Roles"] = "Roles"--]] 
--[[Translation missing --]]
--[[ L["Rounded Box"] = "Rounded Box"--]] 
--[[Translation missing --]]
--[[ L["Rounded Corners"] = "Rounded Corners"--]] 
L["Row Spacing"] = "Espaciado de filas"
L["Rows"] = "Filas"
L["Rows Grow From"] = "Las filas crecerán desde"
L["Rule #%d (%s) is higher in the list and already matches these names, so this rule never applies. Move it above #%d to use it."] = "La regla #%d (%s) está más arriba en la lista y ya coincide con estos nombres, por lo que esta regla nunca se aplica. Muévela por encima de #%d para usarla."
L["Rules are checked top to bottom — the first one that matches a name wins. Drag a row by its grip to change priority."] = "Las reglas se comprueban de arriba hacia abajo — la primera que coincida con un nombre es la que prevalece. Arrastra una fila por su agarre para cambiar la prioridad."
L["Run"] = "Ejecutar"
L["Run %s again to turn this off."] = "Ejecuta %s de nuevo para desactivar esto."
L["Run Overlay Setup Wizard"] = "Ejecutar asistente de config. de superposición"
L["Run Script"] = "Ejecutar script"
L["Run Setup Wizard"] = "Ejecutar asistente"
L["Runic Power"] = "Poder rúnico"
L["Runtime"] = "Tiempo de ejecución"
L["Runtime: %s"] = "Tiempo de ejecución: %s"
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
L["Save"] = "Guardar"
L["Save & Close"] = "Guardar y cerrar"
L["Save Anyway"] = "Guardar de todos modos"
L["Save Changes"] = "Guardar cambios"
L["Saved"] = "Guardado"
L["Saved Nicknames"] = "Apodos guardados"
L["Saved nicknames"] = "Apodos guardados"
L["Scale"] = "Escala"
--[[Translation missing --]]
--[[ L["Scale the settings window."] = "Scale the settings window."--]] 
L["Screen (Free)"] = "Pantalla (libre)"
L["Script executed successfully."] = "Script ejecutado correctamente."
L["Script Runner"] = "Ejecutor de scripts"
L["Scroll Down"] = "Desplazar hacia abajo"
L["Scroll Up"] = "Desplazar hacia arriba"
--[[Translation missing --]]
--[[ L["Search every setting..."] = "Search every setting..."--]] 
L["Search fonts..."] = "Buscar fuentes..."
L["Search Results"] = "Resultados de búsqueda"
L["Search sounds..."] = "Buscar sonidos..."
L["Search spells..."] = "Buscar hechizos..."
L["Search textures..."] = "Buscar texturas..."
L["Search unavailable during combat"] = "Búsqueda no disponible durante el combate"
L["Search..."] = "Buscar..."
--[[Translation missing --]]
--[[ L["Second frame"] = "Second frame"--]] 
L["Seconds"] = "Segundos"
L["Secure header creation, attributes and re-anchoring"] = "Creación segura de encabezado, atributos y reanclaje"
L["Secure position handler trigger and snippet runs"] = "Disparo del gestor de posición seguro y ejecuciones de fragmentos"
L["Secure sort handler, snippets and frame registration"] = "Gestor de ordenación seguro, fragmentos y registro de marcos"
L["See Also:"] = "Ver también:"
L["Segment Reveal"] = "Revelación por segmentos"
--[[Translation missing --]]
--[[ L["Select"] = "Select"--]] 
L["Select a debuff to hide it from this bar. These are the only debuffs the game lets us hide."] = "Selecciona un perjuicio para ocultarlo de esta barra. Estos son los únicos perjuicios que el juego nos permite ocultar."
L["Select a destination"] = "Selecciona un destino"
--[[Translation missing --]]
--[[ L["Select a filter"] = "Select a filter"--]] 
L["Select a spell"] = "Selecciona un hechizo"
L["Select a step to edit"] = "Selecciona un paso para editar"
L["Select All Text"] = "Seleccionar todo el texto"
L["Select any tab"] = "Selecciona cualquier pestaña"
L["Select Class"] = "Seleccionar clase"
L["Select indicator..."] = "Seleccionar indicador..."
L["Select or create a wizard"] = "Selecciona o crea un asistente"
L["Select trigger for %s"] = "Selecciona un disparador para %s"
L["Select which spell to use for range checking. Auto will use your spec's default healing/friendly spell."] = "Selecciona qué hechizo usar para comprobar el alcance. La opción Automático usará el hechizo de sanación/amistoso predeterminado de tu especialización."
L["Select..."] = "Seleccionar..."
L["Selected filters are combined — a buff matching any of them is shown."] = "Los filtros seleccionados se combinan: se muestra cualquier beneficio que coincida con alguno de ellos."
L["Selected: %d"] = "Seleccionado: %d"
L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = [=[Al seleccionar una opción, se desactivarán los
demás addons y se recargará la interfaz de usuario.]=]
L[ [=[Selecting an option will disable the other addon(s)
and reload your UI.]=] ] = [=[Al seleccionar una opción, se desactivarán los
demás addons y se recargará la interfaz de usuario.]=]
L["Selection"] = "Selección"
L["Selection Highlight"] = "Resaltado de selección"
L["Selection Settings"] = "Configuración de selección"
--[[Translation missing --]]
--[[ L["Selection, hover, aggro and threat highlights."] = "Selection, hover, aggro and threat highlights."--]] 
L["Self"] = "Uno mismo"
L["Self Position"] = "Posición propia"
L["Self-Target Color"] = "Color cuando el objetivo eres tu"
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
L["Separate Combat Fade"] = "Atenuación en combate independiente"
L["Separate In-Combat Fade"] = "Atenuación independiente en combate"
L["Separate Melee & Ranged DPS"] = "DPS cuerpo a cuerpo y a distancia por separado"
L["Separate Pet Group"] = "Grupo de mascotas separado"
L["Separator"] = "Separador"
--[[Translation missing --]]
--[[ L["Set 3D Portrait to 3D Model to change this."] = "Set 3D Portrait to 3D Model to change this."--]] 
L["Set a font and outline style, then click Apply to update ALL text elements."] = "Establece un estilo de fuente y de contorno, y luego haz clic en Aplicar para actualizar TODOS los elementos de texto."
--[[Translation missing --]]
--[[ L["Set by the active auto layout"] = "Set by the active auto layout"--]] 
--[[Translation missing --]]
--[[ L["Set by this auto layout"] = "Set by this auto layout"--]] 
L["Set Focus"] = "Establecer foco"
--[[Translation missing --]]
--[[ L["Set for this pinned set"] = "Set for this pinned set"--]] 
--[[Translation missing --]]
--[[ L["Set Frame Style to Bars to change this."] = "Set Frame Style to Bars to change this."--]] 
--[[Translation missing --]]
--[[ L["Set Frame Style to Ring to change this."] = "Set Frame Style to Ring to change this."--]] 
L["Set per indicator. Can't blend colors — always steps."] = "Se configura por indicador. No se pueden mezclar colores — siempre cambian por tramos."
L["Set the per-dispel-type colours on the %s."] = "Configura los colores por tipo de disipación en %s."
--[[Translation missing --]]
--[[ L["Set up its Triggers, then add effects the same way as any other pool."] = "Set up its Triggers, then add effects the same way as any other pool."--]] 
L["Set up separately for each specialization."] = "Configurar por separado para cada especialización."
L[ [=[Setting: %s
Current value: %s

Enter the value to set, or highlight for the user.]=] ] = [=[Ajuste: %s 
Valor actual: %s 

Introduce el valor a establecer, o resaltarlo para el usuario]=]
L[ [=[Setting: %s
Current value: %s

What should happen when '%s' is selected?]=] ] = [=[Ajuste: %s 
Valor actual: %s 

¿Que debería ocurrir cuando '%s' sea seleccionado?]=]
L[ [=[Setting: %s
Current value: %s

Enter the value to set, or highlight for the user.]=] ] = [=[Ajuste: %s 
Valor actual: %s 

Introduce el valor a establecer, o resaltarlo para el usuario]=]
L[ [=[Setting: %s
Current value: %s

What should happen when '%s' is selected?]=] ] = [=[Ajuste: %s 
Valor actual: %s 

¿Que debería ocurrir cuando '%s' sea seleccionado?]=]
L["Settings"] = "Configuraciones"
L["Settings Font"] = "Fuente de los ajustes"
L["Settings Font Outline"] = "Contorno de fuente de los ajustes"
L["Settings on this page apply globally — changes persist across both the Party and Raid sections."] = "Los ajustes en esta página se aplican globalmente — los cambios persisten tanto en grupo como en banda."
L["Settings Panel Appearance"] = "Apariencia del panel de ajustes"
L["Settings search: breadcrumb resolution and navigation failures"] = "Búsqueda de configuración: resolución de rutas de navegación y fallos de navegación"
--[[Translation missing --]]
--[[ L["Settings that start out different on each frame."] = "Settings that start out different on each frame."--]] 
L["Settings to Apply"] = "Configuraciones a aplicar"
L["Settings to include"] = "Configuraciones a incluir"
L["Settings window internals — slider drag paths, relayout"] = "Internos de la ventana de configuración: rutas de arrastre de controles deslizantes, reajuste de diseño"
L["Setup"] = "Configuración"
--[[Translation missing --]]
--[[ L["Setup wizard strings are no longer supported."] = "Setup wizard strings are no longer supported."--]] 
L["Setup Wizards"] = "Configurar asistentes"
L["Shadow"] = "Sombra"
L["Shadow Color"] = "Color de sombra"
L["Shadow Colour"] = "Color de sombra"
L["Shadow offset and colour are controlled in General > Global Fonts."] = "El desplazamiento y color de la sombra se controlan en General > Fuentes globales."
L["Shadow offset and colour are set in %s."] = "El desplazamiento y el color de la sombra se configuran en %s."
L["Shadow Offset X"] = "Desplazamiento X de la sombra"
L["Shadow Offset Y"] = "Desplazamiento Y de la sombra"
L["Shadow Settings"] = "Configuración de sombras"
L["Shadow settings are controlled in General > Global Fonts."] = "La configuración de las sombras se controla en General > Fuentes globales."
L["Shadow Size"] = "Tamaño de la sombra"
L["Shadow X Offset"] = "Desplazamiento X de sombra"
L["Shadow Y Offset"] = "Desplazamiento Y de sombra"
L["Shaman"] = "Chamán"
L["Shape"] = "Forma"
--[[Translation missing --]]
--[[ L["Shapes"] = "Shapes"--]] 
L["Share now"] = "Compartir ahora"
L["Share via"] = "Compartir en"
L["Shared"] = "Compartido"
L["Shared across all your specializations."] = "Compartido entre todas tus especializaciones."
L["Shared Border"] = "Borde compartido"
L["Shared by all duration text."] = "Compartido por todos los textos de duración."
--[[Translation missing --]]
--[[ L["Shared UI kit"] = "Shared UI kit"--]] 
--[[Translation missing --]]
--[[ L["Shared, but flipped left to right, so the frames face each other."] = "Shared, but flipped left to right, so the frames face each other."--]] 
L["Sharing & Sync"] = "Compartir y sincronización"
L["Shields & Heals"] = "Escudos y sanaciones"
L["Shift+Left Click"] = "Mayúsculas+Clic izquierdo"
L["Shift+Right Click"] = "Mayúsculas+Clic derecho"
L["Shortens the bar so it sits inside the frame border instead of spanning its full length. Leave off to keep the bar exactly as long as the health bar, with the frame border overlapping its ends."] = "Acorta la barra para que quede dentro del borde del marco en lugar de ocupar toda su longitud. Déjalo desactivado para que la barra tenga exactamente la misma longitud que la barra de salud y el borde del marco se superponga a sus extremos."
L["Shortest Remaining"] = "Menor duración restante"
L["Show"] = "Mostrar"
--[[Translation missing --]]
--[[ L["SHOW"] = "SHOW"--]] 
L["Show a pulsing yellow glow around the frame."] = "Muestra un brillo amarillo pulsante alrededor del marco."
--[[Translation missing --]]
--[[ L["Show a soft gold glow around the outside of the frame."] = "Show a soft gold glow around the outside of the frame."--]] 
L["Show All Roles Out of Combat"] = "Mostrar todos las funciones fuera de combate"
--[[Translation missing --]]
--[[ L["Show All Textures"] = "Show All Textures"--]] 
L["Show Arrow Prefix"] = "Mostrar flecha al principio"
L["Show Arrow Suffix"] = "Mostrar flecha al final"
L["Show as Text"] = "Mostrar como texto"
L["Show Auras"] = "Mostrar auras"
L["Show Background"] = "Mostrar fondo"
L["Show Border"] = "Mostrar borde"
L["Show Buffs"] = "Mostrar beneficios"
--[[Translation missing --]]
--[[ L["Show Caster Name"] = "Show Caster Name"--]] 
L["Show Cooldown Swipe"] = "Mostrar barrido de reutilización"
L["Show Corner Marker"] = "Mostrar marcador de esquina"
L["show DandersFrames users in your group"] = "mostrar usuarios de DandersFrames en tu grupo"
L["Show Debuffs"] = "Mostrar perjuicios"
L["Show Dispel Icon"] = "Mostrar icono de disipación"
L["Show Dispel Symbol"] = "Mostrar símbolo de disipación"
L["Show Dispel Text"] = "Mostrar texto de disipación"
L["Show DPS"] = "Mostrar DPS"
L["Show Duration"] = "Mostrar duración"
L["Show Duration Numbers"] = "Mostrar números de duración"
L["Show Duration Text"] = "Mostrar texto de duración"
--[[Translation missing --]]
--[[ L["Show Empower Stages"] = "Show Empower Stages"--]] 
L["Show every buff with no filtering."] = "Mostrar todos los beneficios sin filtrar."
L["Show every debuff with no filtering."] = "Mostrar todos los perjuicios sin filtrar."
--[[Translation missing --]]
--[[ L["Show every debuff. Tick Hide on a category to take it away."] = "Show every debuff. Tick Hide on a category to take it away."--]] 
L["Show Expiring Border"] = "Mostrar borde cuando vaya a expirar"
L["Show Expiring Tint"] = "Mostrar tinte cuando vaya a expirar"
L["Show for Roles"] = "Mostrar para las funciones"
L["Show Frame Border"] = "Mostrar borde del marco"
L["Show Gradient"] = "Mostrar degradado"
L["Show Group Label"] = "Mostrar etiqueta de grupo."
L["Show Healer"] = "Mostrar sanador"
L["Show Heals From"] = "Mostrar sanaciones de"
L["Show health bars for player and party/raid member pets, anchored to their owner's frame. Pet frames hide when owner dies."] = "Muestra las barras de salud de las mascotas del jugador y de los miembros del grupo/banda, ancladas al marco de su dueño. Los marcos de las mascotas se ocultan cuando el dueño muere."
L["Show Health Percentage"] = "Mostrar porcentaje de salud"
--[[Translation missing --]]
--[[ L["Show Hover State"] = "Show Hover State"--]] 
L["Show Icon"] = "Mostrar icono"
L["Show In Combat"] = "Mostrar en combate"
L["Show in content types:"] = "Mostrar en los siguientes tipos de contenido:"
L["Show in Solo Mode"] = "Mostrar en modo individual"
L["Show In-Combat Fade When Hovering"] = "Mostrar atenuación de combate al pasar el mouse"
L["Show Interrupted Visual"] = "Mostrar visual de interrupción"
--[[Translation missing --]]
--[[ L["Show Kick-Ready Mark"] = "Show Kick-Ready Mark"--]] 
L["Show Label"] = "Mostrar etiqueta"
--[[Translation missing --]]
--[[ L["Show Latency"] = "Show Latency"--]] 
L["Show LFG Eye for Cross-Instance"] = "Muestra el ojo del buscador de grupos para instancias conectadas"
L["Show Main Assist"] = "Mostrar ayudante principal"
L["Show Main Tank"] = "Mostrar tanque principal"
L["Show me"] = "Mostrarme"
L["Show Minimap Button"] = "Mostrar botón en el minimapa"
L["Show Offscreen Nameplates"] = "Mostrar placas de nombre fuera de pantalla"
L["Show older releases"] = "Mostrar versiones anteriores"
L["Show On Current Health Only"] = "Mostrar solamente en la salud actual"
--[[Translation missing --]]
--[[ L["Show on Hover"] = "Show on Hover"--]] 
L["Show on Hover Only"] = "Mostrar unicamente al pasar el mouse."
L["Show only friendly boss units that can be healed"] = "Mostrar solo unidades de jefe amistosas que puedan ser sanadas"
L["Show Out of Combat"] = "Mostrar fuera de combate"
L["Show Overheal"] = "Mostrar exceso de sanación"
L["Show Overlay For"] = "Mostrar superposición para"
L["Show Overshield Glow"] = "Mostrar resplandor de sobreescudo"
L["Show Party/Raid Side Menu"] = "Mostrar menú lateral de grupo/banda"
L["Show Pets"] = "Mostrar mascotas"
--[[Translation missing --]]
--[[ L["Show Placeholder Frames in Test Mode"] = "Show Placeholder Frames in Test Mode"--]] 
--[[Translation missing --]]
--[[ L["Show Portrait"] = "Show Portrait"--]] 
L["Show Power Bar"] = "Mostrar barra de poder"
L["Show rested indicators when in a rested area (inn, city)."] = "Mostrar indicadores de descanso cuando estas en una zona de descanso (posada, ciudad)."
L["Show Shadow"] = "Mostrar sombra"
--[[Translation missing --]]
--[[ L["Show Spark"] = "Show Spark"--]] 
L["Show Spell Name"] = "Mostrar nombre del hechizo"
--[[Translation missing --]]
--[[ L["Show Spell Target"] = "Show Spell Target"--]] 
L["Show Stacks"] = "Mostrar acumulaciones"
--[[Translation missing --]]
--[[ L["Show Tail"] = "Show Tail"--]] 
L["Show Tank"] = "Mostrar tanque"
L["Show Target Name"] = "Mostrar nombre del objetivo"
L["Show Text"] = "Mostrar texto"
L["Show the animated ZZZ icon on the player frame."] = "Muestra el icono animado ZZZ en el marco del jugador."
L["Show the DF color picker when any addon opens a color picker."] = "Mostrar el selector de color de DF cuando cualquier addon abra un selector de color."
--[[Translation missing --]]
--[[ L["Show the dragon and the border on this classification."] = "Show the dragon and the border on this classification."--]] 
L["Show the login message"] = "Mostrar el mensaje de inicio de sesión"
--[[Translation missing --]]
--[[ L["Show the triggering cooldown's icon"] = "Show the triggering cooldown's icon"--]] 
L["Show Timer"] = "Mostrar temporizador"
L["Show Untargeted Casts"] = "Mostrar lanzamientos sin objetivo"
--[[Translation missing --]]
--[[ L["Show When"] = "Show When"--]] 
L["Show When Missing"] = "Mostrar cuando falte"
--[[Translation missing --]]
--[[ L["Show when Power Infusion is on Cooldown"] = "Show when Power Infusion is on Cooldown"--]] 
L["Show X Mark"] = "Mostrar marca de la X"
L["Show:"] = "Mostrar:"
L["Showing %d of %d effects. Untick any you don't want this indicator to show."] = "Mostrando %d de %d efectos. Desmarca cualquiera que no quieras que muestre este indicador."
--[[Translation missing --]]
--[[ L["Showing %s settings in the current profile. Click a row to jump to the setting."] = "Showing %s settings in the current profile. Click a row to jump to the setting."--]] 
--[[Translation missing --]]
--[[ L["Showing the settings on the Global tab: account-wide ones, and those shared by Party and Raid. Click a row to jump to the setting."] = "Showing the settings on the Global tab: account-wide ones, and those shared by Party and Raid. Click a row to jump to the setting."--]] 
--[[Translation missing --]]
--[[ L["Shown"] = "Shown"--]] 
L["Shows a bar on each icon that drains with the aura's remaining time."] = "Muestra una barra en cada icono que se vacía con el tiempo restante del aura."
L["Shows a bar when an enemy is casting a spell targeting a party/raid member."] = "Muestra una barra cuando un enemigo está lanzando un hechizo dirigido a un miembro del grupo o banda."
L["Shows a border ring around the entire frame when a boss debuff is active."] = "Muestra un anillo bordeando alrededor de todo el marco cuando un perjuicio de jefe está activo."
L["Shows a colored border/glow when a dispellable debuff is present."] = "Muestra un borde/brillo de color cuando hay un perjuicio disipable presente."
L["Shows a glow at max health when absorb exceeds the clamp limit."] = "Muestra un resplandor en el máximo de salud cuando el escudo de absorción excede el límite máximo."
--[[Translation missing --]]
--[[ L["Shows a glow at the end of the health bar when the absorb is bigger than the missing health."] = "Shows a glow at the end of the health bar when the absorb is bigger than the missing health."--]] 
L["Shows a group member's ping on the frame of the unit they pinged."] = "Muestra la marca de un miembro de grupo en el marco de la unidad donde ha realizado la marca."
L["Shows a short letter code on each debuff for its dispel type — Ma for Magic, Po for Poison, and so on. Uses the game's own wording for your language."] = "Muestra un código corto de letras en cada perjuicio para su tipo de disipación: Mag para Magia, Ve para Veneno, etc. Usa la terminología propia del juego para tu idioma."
L["Shows an icon when an enemy is casting a spell targeting a party/raid member."] = "Muestra un icono cuando un enemigo lanza un hechizo dirigido a un miembro del grupo o de la banda."
L["Shows an icon when party members have a defensive cooldown active (Pain Suppression, Ironbark, etc.)."] = "Muestra un icono cuando los miembros del grupo tienen una habilidad defensiva activa (Supresión del dolor, Corteza de hierro, etc.)."
L["Shows crossed swords on a party/raid member who is in combat."] = "Muestra espadas cruzadas en un miembro del grupo/banda que esté en combate."
L["Shows effects that reduce incoming healing (like Necrotic stacks)."] = "Muestra efectos que reducen la sanación recibida (como las acumulaciones de necrótico)."
L["Shows icon when party members are missing raid buffs."] = "Muestra un icono cuando a miembros del grupo les faltan beneficios de banda."
L["Shows incoming targeted spells on YOU in the center of your screen."] = "Muestra los hechizos dirigidos hacia TI en el centro de la pantalla."
L["Shows on a friendly party/raid member carrying a battleground objective (flag, orb). Only active inside battlegrounds."] = "Se muestra en un miembro amistoso del grupo/banda que lleve un objetivo de campo de batalla (bandera, orbe). Solo activo dentro de campos de batalla."
L["Shows the ping wheel & party management menu when Blizzard frames are disabled."] = "Muestra la rueda de marcas y el menú de gestión de grupo cuando los marcos de Blizzard están desactivados."
L["Shows the ping wheel & party management menu."] = "Muestra la rueda de marcas y el menú de gestión del grupo."
--[[Translation missing --]]
--[[ L["Shows who is worth infusing, and goes dark while your Power Infusion is on cooldown."] = "Shows who is worth infusing, and goes dark while your Power Infusion is on cooldown."--]] 
--[[Translation missing --]]
--[[ L["Side"] = "Side"--]] 
--[[Translation missing --]]
--[[ L["Side Menu"] = "Side Menu"--]] 
L["Sides Axis"] = "Eje de los lados"
L["Sides Only"] = "Solo los lados"
--[[Translation missing --]]
--[[ L["Single Bar"] = "Single Bar"--]] 
L["Single Select"] = "Selección individual"
L["Size"] = "Tamaño"
L["Size & Orientation"] = "Tamaño y orientación"
--[[Translation missing --]]
--[[ L["Size & Position"] = "Size & Position"--]] 
L["Size & Spacing"] = "Tamaño y espaciado"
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
L["Size Step"] = "Incremento de tamaño"
--[[Translation missing --]]
--[[ L["Size, colours and what it shows."] = "Size, colours and what it shows."--]] 
--[[Translation missing --]]
--[[ L["Size, style (3D, 2D, class), zoom, border."] = "Size, style (3D, 2D, class), zoom, border."--]] 
--[[Translation missing --]]
--[[ L["Sized as %s"] = "Sized as %s"--]] 
--[[Translation missing --]]
--[[ L["Sizes and positions are not copied from group frames."] = "Sizes and positions are not copied from group frames."--]] 
L["Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Height slider below greys out while this is on."] = "Ajusta el tamaño de cada marco de mascota al de su dueño, para que el par se mantenga alineado al redimensionar los marcos de unidad. El control deslizante de altura de abajo se desactiva mientras esto está activado."
L["Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Width slider below greys out while this is on."] = "Ajusta el tamaño de cada marco de mascota al de su dueño, para que el par se mantenga alineado al redimensionar los marcos de unidad. El control deslizante de anchura de abajo se desactiva mientras esto está activado."
L["Skip for now"] = "Omitir por ahora"
L["Skip the highlight on tanks in your group — they are supposed to have threat, so lighting them up is noise. Everyone else still shows."] = "Omite el resaltado en los tanques de tu grupo: se supone que tienen amenaza, así que resaltarlos es ruido. El resto sigue mostrándose."
L["Skyfury (Shaman)"] = "Abrasacielos (Chamán)"
--[[Translation missing --]]
--[[ L["Skyriding"] = "Skyriding"--]] 
--[[Translation missing --]]
--[[ L["Slide In"] = "Slide In"--]] 
L["Smart Res:"] = "Res. inteligente:"
L["Smart Resurrection"] = "Resurrección inteligente"
L["Smooth"] = "Suave"
L["Smooth Bar Animation"] = "Animación suave de la barra"
L["Snap to Grid"] = "Ajustar a la cuadrícula"
L["Snaps sizes and borders to exact pixels for crisp rendering."] = "Ajusta los tamaños y los bordes a los píxeles exactos para una representación nítida."
--[[Translation missing --]]
--[[ L["Soft Edge"] = "Soft Edge"--]] 
--[[Translation missing --]]
--[[ L["Softens the end of the fill."] = "Softens the end of the fill."--]] 
L["Solid"] = "Sólido"
L["Solid (BLEND)"] = "Sólido (MEZCLAR)"
L["Solid Border"] = "Borde sólido"
L["Solid Square"] = "Cuadrado sólido"
--[[Translation missing --]]
--[[ L["Solo"] = "Solo"--]] 
L["Solo Mode"] = "Modo individual"
L["Solo mode %s"] = "Modo individual %s"
L["Solo Mode: Show your player frame when not in a group."] = "Modo individual: Muestra tu marco de jugador cuando no estas en un grupo."
--[[Translation missing --]]
--[[ L["Some bars in this ring overlap and draw over each other."] = "Some bars in this ring overlap and draw over each other."--]] 
L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = [=[Algunos atajos usan hechizos que no están 
disponibles para tu clase o especialización actual.]=]
L[ [=[Some bindings use spells that are not available
to your current class or specialization.]=] ] = [=[Algunos atajos usan hechizos que no están 
disponibles para tu clase o especialización actual.]=]
--[[Translation missing --]]
--[[ L["Some changes only take effect after a reload."] = "Some changes only take effect after a reload."--]] 
--[[Translation missing --]]
--[[ L[ [=[Some of your profiles came from retail. Their Aura Designer setup has been put aside because spell IDs differ on WoW Forever, and comes back if you use them on retail again.

WoW Forever has no built-in spell list yet: create a custom filter in the Filter Designer and add spells by ID.]=] ] = [=[Some of your profiles came from retail. Their Aura Designer setup has been put aside because spell IDs differ on WoW Forever, and comes back if you use them on retail again.

WoW Forever has no built-in spell list yet: create a custom filter in the Filter Designer and add spells by ID.]=]--]] 
--[[Translation missing --]]
--[[ L["Some of your profiles came from WoW Forever. Their Aura Designer setup has been put aside because spell IDs differ on retail, and comes back if you use them on WoW Forever again."] = "Some of your profiles came from WoW Forever. Their Aura Designer setup has been put aside because spell IDs differ on retail, and comes back if you use them on WoW Forever again."--]] 
L["Sort by Class (within role)"] = "Ordenar por clase (dentro de cada función)"
L["Sort Order"] = "Ordenar por"
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = [=[Ordenar a los miembros del grupo por función, clase y nombre.
Orden: Posición propia > Función > Clase > Nombre]=]
L[ [=[Sort party members by role, class, and name.

Sort order: Self Position > Role > Class > Name]=] ] = [=[Ordenar a los miembros del grupo por función, clase y nombre.
Orden: Posición propia > Función > Clase > Nombre]=]
L["Sort your own auras before other players'. Unavailable on Default (which already shows yours first) and on Order Applied (which keeps one fixed order)."] = "Ordena tus propias auras antes que las de otros jugadores. No disponible en Predeterminado (que ya muestra las tuyas primero) ni en Orden aplicado (que mantiene un orden fijo)."
L["Sorted with Group"] = "Ordenado con el grupo"
L["Sorting"] = "Ordenar"
L["Sound"] = "Sonido"
L["Sound Alert"] = "Alerta de sonido"
L["Sound Alerts"] = "Alertas de sonido"
L["Sound alerts only work when you are in a group."] = "Las alertas de sonido solo funcionan cuando estás en un grupo."
L["Sound alerts play when anyone gains this buff, including your own casts."] = "Las alertas de sonido se reproducen cuando cualquiera obtiene este beneficio, incluidos tus propios lanzamientos."
L["Sound Channel"] = "Canal de sonido"
L["Sound Effects"] = "Efectos de sonido"
L["Sound file could not be played: %s"] = "No se pudo reproducir el archivo de sonido: %s"
L["Source"] = "Origen"
L["Source Mode"] = "Modo fuente"
--[[Translation missing --]]
--[[ L["Space inside this ring, between it and the ring or portrait within."] = "Space inside this ring, between it and the ring or portrait within."--]] 
L["Spacing"] = "Espaciado"
L["Spacing X"] = "Espaciado X"
L["Spacing Y"] = "Espaciado Y"
L["Spark"] = "Chispa"
--[[Translation missing --]]
--[[ L["Spec & Character"] = "Spec & Character"--]] 
L["Spec Default"] = "Predeterminado de especialización"
--[[Translation missing --]]
--[[ L["Spec Icon"] = "Spec Icon"--]] 
L["Spec:"] = "Especialización:"
L["Specialization"] = "Especialización"
L["Specialization data not available."] = "Datos de especialización no disponibles."
L["Spell database may be outdated."] = "La base de datos de hechizos puede estar desactualizada."
L["Spell database: %s (build %d)"] = "Base de datos de hechizos: %s (versión %d)"
L["Spell Group"] = "Grupo de hechizos"
L["Spell Icon"] = "Icono de hechizo"
L["Spell ID"] = "Identificador de hechizo"
L["Spell IDs: %s"] = "Identificadores de hechizos: %s"
L["Spell Name"] = "Nombre del hechizo"
L["Spell Name Position"] = "Posición del nombre del hechizo"
L["Spell:"] = "Hechizo:"
L["Spells"] = "Hechizos"
L["Spells flagged as important by Blizzard."] = "Hechizos marcados como importantes por Blizzard."
L["Spells you choose yourself"] = "Hechizos que eliges tú mismo"
--[[Translation missing --]]
--[[ L["Spirit of Redemption Fading"] = "Spirit of Redemption Fading"--]] 
L["Split (Mine + Others)"] = "Dividir (mías + otros)"
L["Square"] = "Cuadrado"
L["Square Color"] = "Color del cuadrado"
L["Stack Anchor"] = "Anclaje de acumulaciones"
L["Stack Count"] = "Contador de acumulaciones"
L["Stack Font"] = "Fuente de acumulaciones"
L["Stack Gained"] = "Acumulación obtenida"
L["Stack Minimum"] = "Acumulaciones mínimas"
L["Stack Offset X"] = "Desplazamiento X de las acumulaciones"
L["Stack Offset Y"] = "Desplazamiento Y de las acumulaciones"
L["Stack Outline"] = "Contorno de acumulaciones"
L["Stack Scale"] = "Escala de acumulaciones"
L["Stack Text"] = "Texto de acumulaciones"
L["Stack Text Color"] = "Color del texto de acumulaciones"
L["Standalone"] = "Independiente"
L["Standard"] = "Estándar"
L["Standard buff visibility is managed on the Buff Bar page."] = "La visibilidad de los beneficios estándar se gestiona en la página de la barra de beneficios."
L["Standard Buffs"] = "Beneficios estándar"
L["Standard Buffs are also visible on frames."] = "Los beneficios estándar también están visibles en los marcos."
L["Star"] = "Estrella"
L["START"] = "INICIO"
L["Start"] = "Inicio"
L["Start (Left/Top)"] = "Inicio (Izquierda/Arriba)"
L["Start = Left/Top, End = Right/Bottom depending on direction."] = "Inicio = Izquierda/Arriba, Final = Derecha/Abajo dependiendo de la dirección."
L["Start Delay (sec)"] = "Retraso de inicio (segundos)"
L["Start of Group"] = "Al inicio del grupo"
L[ [=[Start: Above/left of groups.
Center: Middle of the group.
End: Below/right of groups.]=] ] = [=[Inicio: encima/izquierda de los grupos.
Centro: en el medio del grupo.
Fin: debajo/derecha de los grupos.]=]
L[ [=[Start: Above/left of groups.
Center: Middle of the group.
End: Below/right of groups.]=] ] = [=[Inicio: encima/izquierda de los grupos.
Centro: en el medio del grupo.
Fin: debajo/derecha de los grupos.]=]
L["Starts at"] = "Comienza en"
L["Starts with"] = "Empieza por"
L["Starts with: matches any character whose name begins with this text."] = "Empieza por: coincide con cualquier personaje cuyo nombre empiece por este texto."
L["State Overrides"] = "Sobrescrituras de estado"
L["Static"] = "Estático"
L["Static (No Reorder)"] = "Estático (sin reordenar)"
L["Status"] = "Estado"
L["Status Icon Text Settings"] = "Configuración del texto del icono de estado"
L["Status Icons"] = "Iconos de estado"
L["Status Text"] = "Texto de estado"
L["Status Text (Dead/Offline)"] = "Texto de estado (muerto/desconectado)"
L["Status Text Alpha"] = "Opacidad del texto de estado"
L["Step %d of %d"] = "Paso %d de %d"
L["Step 1: Click here with desired key combo"] = "Paso 1: Haz clic aquí con la combinación de teclas deseada"
L["Step 2: Select Action"] = "Paso 2: Selecciona la acción"
L["Step 3: Combat Condition (optional)"] = "Paso 3: Condición de combate (opcional)"
L["Step Editor"] = "Editor de pasos"
L["Step ID"] = "ID del paso"
L["Steps"] = "Pasos"
L["steps"] = "tramos"
--[[Translation missing --]]
--[[ L["Stops the health bar at the inner edge of the frame border instead of running under it, so the border sits over the frame background rather than over health. The resource bar keeps inside the border too."] = "Stops the health bar at the inner edge of the frame border instead of running under it, so the border sits over the frame background rather than over health. The resource bar keeps inside the border too."--]] 
L["Stops the raid buffs tracked here from also taking up a slot in the normal buff row, so the missing-buff icon is the only place they appear."] = "Evita que los beneficios de banda rastreados aquí también ocupen un espacio en la fila normal de beneficios, de modo que el icono de beneficio ausente sea el único lugar donde aparezcan."
L["Style"] = "Estilo"
L["Suffix"] = "Sufijo"
L["Summary"] = "Resumen"
L["Summary Step"] = "Resumen de pasos"
L["Summon"] = "Invocar"
L["Summon Icon"] = "Icono de invocar"
L["Support / diagnostics"] = "Soporte / diagnóstico"
L["Support DandersFrames Development"] = "Apoyar el desarrollo de DandersFrames"
L["Support DandersFrames on Patreon"] = "Apoyar DandersFrames en Patreon"
L["Support with Patreon"] = "Apoyar con Patreon"
L["Support with PayPal"] = "Apoyar con PayPal"
--[[Translation missing --]]
--[[ L["Switch this on under Triggers first — the helper is not watching it."] = "Switch this on under Triggers first — the helper is not watching it."--]] 
L["Switched to profile: %s"] = "Perfil cambiado: %s"
L["Switched to profile: %s (%s)"] = "Cambiado al perfil: %s (%s)"
L["Switches to a second color while the buff is inside its refresh window — the moment when recasting wastes none of the remaining time. The game sets this window per spell, so there is no threshold to choose. Buffs you cannot refresh never have one."] = "Cambia a un segundo color mientras el beneficio está dentro de su ventana de endémico — el momento en que volver a lanzarlo no desperdicia nada del tiempo restante. El juego establece esta ventana para cada hechizo, por lo que no hay ningún umbral que elegir. Los beneficios que no puede renovar nunca tienen una."
L["Symbiotic Relationship"] = "Relación simbiótica"
L["Symbol Opacity"] = "Opacidad del símbolo"
L["Symbol Position"] = "Posición del símbolo"
L["Symbol Size"] = "Tamaño del símbolo"
L["Sync"] = "Sincronizar"
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[¿Sincronizar los ajustes de %s?

Esto copiará los ajustes actuales de %s a %s y los mantendrá sincronizados.]=]
L[ [=[Sync %s settings?

This will copy current %s settings to %s and keep them in sync.]=] ] = [=[¿Sincronizar los ajustes de %s?

Esto copiará los ajustes actuales de %s a %s y los mantendrá sincronizados.]=]
L["Sync from WoW"] = "Sinc. desde WoW"
L["Sync with %s"] = "Sincronizar con %s"
L["Sync with Raid"] = "Sincronizar con banda"
L["Sync: %s"] = "Sincronizar: %s"
L["Synced with %s"] = "Sincronizado con %s"
L["Synced: %s"] = "Sincronizado: %s"
--[[Translation missing --]]
--[[ L["Tail Offset X"] = "Tail Offset X"--]] 
--[[Translation missing --]]
--[[ L["Take Class Power off the rings to change this."] = "Take Class Power off the rings to change this."--]] 
L["Tank"] = "Tanque"
--[[Translation missing --]]
--[[ L["Tank Blessing"] = "Tank Blessing"--]] 
L["Tank Cooldowns"] = "«Cooldowns» de tanque"
L["Tank Icon Path"] = "Ruta del icono de tanque"
L["Tank Text"] = "Texto de tanque"
L["Tanking (Red)"] = "Tanqueo (Rojo)"
L["Tanking Text"] = "Texto de tanqueo"
L["Tanks"] = "Tanques"
--[[Translation missing --]]
--[[ L["Tapped"] = "Tapped"--]] 
--[[Translation missing --]]
--[[ L["TARGET"] = "TARGET"--]] 
L["Target"] = "Objetivo"
L["Target Marker Icon"] = "Icono de marcador de objetivo"
L["Target Name"] = "Nombre del objetivo"
L["Target Name Class Color"] = "Color de clase en el nombre del objetivo"
L["Target Name Position"] = "Posición del nombre del objetivo"
--[[Translation missing --]]
--[[ L["Target of Target"] = "Target of Target"--]] 
--[[Translation missing --]]
--[[ L["Target of Target can only be Blizzard when Target is."] = "Target of Target can only be Blizzard when Target is."--]] 
L["Target on cast"] = "Seleccionar objetivo al lanzar"
--[[Translation missing --]]
--[[ L["Target only exists when you have a target, so its rules usually differ."] = "Target only exists when you have a target, so its rules usually differ."--]] 
L["Target Order"] = "Orden de objetivos"
L["Target Type:"] = "Tipo de objetivo:"
L["Target Unit"] = "Seleccionar unidad"
L["Target unit when click-casting"] = "Seleccionar unidad al lanzar con clic"
L["Targeted List"] = "Lista de dirigidos"
L["Targeted List cast pickup + why a cast was dropped, stop, interrupter lookup"] = "Detección de lanzamientos de la lista dirigida + por qué se descartó un lanzamiento, parada, búsqueda de interruptor"
L["Targeted List is a Party-only feature. Switch to Party mode to configure."] = "La lista de hechizos dirigidos es una función solo de grupo. Cambia al modo grupo para configurarla."
L["Targeted Spell Alpha"] = "Opacidad de hechizos dirigidos"
L["Targeted Spell Click-Through"] = "Clic a través de hechizos dirigidos"
L["Targeted Spells"] = "Hechizos dirigidos"
L["Targeted Spells (on frames)"] = "Hechizos dirigidos (en marcos)"
L["Targeted Spells can't tell %s apart (identical class/race/sex/role) — their casts won't show on frames."] = "Hechizos dirigidos no puede distinguir a %s (misma clase/raza/sexo/función) — sus lanzamientos no se mostrarán en los marcos."
L["Targeted Spells guesses who an enemy is targeting from their class, role, race, and sex. Members who share all four can't be told apart and won't show an icon."] = "Hechizos dirigidos deduce a quién está apuntando un enemigo según su clase, función, raza y sexo. Los miembros que compartan las cuatro características no podrán distinguirse y no mostrarán icono."
L["Targeted Spells is back"] = "Hechizos dirigidos ha vuelto"
L[ [=[Targeted Spells isn't available on raid frames — too many members share the same class, role, race, and sex to tell them apart.

Personal Targeted Spells still works for casts targeting you.]=] ] = [=[Hechizos dirigidos no está disponible en marcos de banda — demasiados miembros comparten la misma clase, función, raza y sexo como para distinguirlos.
Hechizos dirigidos hacia ti seguirá funcionando para lanzamientos dirigidos hacia ti.]=]
--[[Translation missing --]]
--[[ L["Targeting"] = "Targeting"--]] 
L["Targeting Fallback:"] = "Apuntado de último recurso:"
L["Targeting: %s"] = "Objetivo: %s"
L["Template Name"] = "Nombre de la plantilla"
L["Template:"] = "Plantilla:"
L["Templates"] = "Plantillas"
L["Templates can be used by Party, Raid, Auto Layouts and Pinned Frames."] = "Las plantillas pueden ser usadas por grupo, banda, diseños automáticos y marcos fijados."
L["Test"] = "Prueba"
L["Test Count"] = "Número de prueba"
L["Test frames stay visible while frames are unlocked - they will hide when you lock."] = "Los marcos de prueba permanecen visibles mientras los marcos están desbloqueados; se ocultarán cuando los bloquees."
L["Test Mode"] = "Modo de pruebas"
L["Test mode disabled."] = "Modo de pruebas desactivado."
L["Test mode enabled."] = "Modo de pruebas activado."
L["Test mode ended — entering combat."] = "Modo de pruebas finalizado — entrando en combate."
--[[Translation missing --]]
--[[ L["Test mode is on"] = "Test mode is on"--]] 
L["Test Mode: %s"] = "Modo de pruebas: %s"
L["Text"] = "Texto"
L["Text Alpha"] = "Opacidad del texto"
L["Text Color"] = "Color de texto"
L["Text Colors:"] = "Colores de texto:"
L["Text Designer"] = "Diseñador de textos"
L["Text Designer is disabled"] = "El diseñador de textos está desactivado"
L["Text Designer Preset"] = "Preajuste del diseñador de textos"
L["Text Designer render and mirror state"] = "Renderizado y reflejo del diseñador de textos"
L["Text Designer Template"] = "Plantilla del diseñador de textos"
L["Text Elements"] = "Elementos de texto"
L["Text Font"] = "Fuente del texto"
L["Text Format"] = "Formato de texto"
L["Text Group"] = "Grupo de texto"
L["Text Groups"] = "Grupos de texto"
L["Text Position"] = "Posición del texto"
L["Text Scale"] = "Escala de texto"
L["Texts"] = "Textos"
L["Texture"] = "Textura"
L["Texture & Colors"] = "Textura y Colores"
L["Texture and atlas resolution, including missing-file fallback"] = "Resolución de texturas y atlas, incluida la alternativa por archivo faltante"
--[[Translation missing --]]
--[[ L["Texture Layers"] = "Texture Layers"--]] 
--[[Translation missing --]]
--[[ L["Texture, colour, overshield glow."] = "Texture, colour, overshield glow."--]] 
--[[Translation missing --]]
--[[ L["Texture, colour."] = "Texture, colour."--]] 
L["That binding already exists."] = "Ese atajo ya existe."
--[[Translation missing --]]
--[[ L["That doesn't look like a DandersFrames string."] = "That doesn't look like a DandersFrames string."--]] 
L["That doesn't look like a filter string."] = "Eso no parece una cadena de filtro."
--[[Translation missing --]]
--[[ L["That filter can't be exported."] = "That filter can't be exported."--]] 
L["That filter string is corrupt or incomplete."] = "Esa cadena de filtro está corrupta o incompleta."
L["That filter string is too large."] = "Esa cadena de filtro es demasiado grande."
L["That's a click casting string. Import it from the Click Casting page instead."] = "Esa es una cadena de lanzamiento por clic. Impórtala desde la página de lanzamiento por clic en su lugar."
L["That's a profile string. Import it from the Profiles page instead."] = "Esa es una cadena de perfil. Impórtala desde la página de perfiles en su lugar."
L["That's a setup wizard string, not a filter."] = "Esa es una cadena del asistente de configuración, no un filtro."
L["The Aura Designer bar."] = "La barra del diseñador de auras."
--[[Translation missing --]]
--[[ L["The Aura Designer template."] = "The Aura Designer template."--]] 
--[[Translation missing --]]
--[[ L["The bar runs the whole side while it matches the health bar"] = "The bar runs the whole side while it matches the health bar"--]] 
L["The binding will be saved, but it will not trigger in-game."] = "El atajo se guardará, pero no se activará en el juego."
L["The Buff Bar picks its own filters, on its own page."] = "La barra de beneficios elige sus propios filtros, en su propia página."
L["The buff bar shows auras. The Aura Designer makes the frame react to them — recolour the health bar, ring the frame, flash a corner icon, play a sound. Per spell, or per filter."] = "La barra de beneficios muestra auras. El diseñador de auras hace que el marco reaccione a ellas: recolorea la barra de salud, rodea el marco, hace parpadear un icono en la esquina, reproduce un sonido. Por hechizo o por filtro."
--[[Translation missing --]]
--[[ L["The buff they actually used — one of them, if several are up at once."] = "The buff they actually used — one of them, if several are up at once."--]] 
--[[Translation missing --]]
--[[ L["The corner it starts from, growth direction, offsets."] = "The corner it starts from, growth direction, offsets."--]] 
--[[Translation missing --]]
--[[ L["The Default profile can't be renamed."] = "The Default profile can't be renamed."--]] 
L["The Defensive Icon picks its own filters, on its own page."] = "El icono defensivo elige sus propios filtros, en su propia página."
L["The expiry border and tint always step between colors."] = "El borde y el tinte de expiración siempre cambian de color por tramos."
L["The first image shows the overlay border active on a frame. The second shows the standard boss debuff icon only."] = "La primera imagen muestra el borde superpuesto activo en un marco. La segunda muestra únicamente el icono estándar de perjuicio de jefe."
L[ [=[The frame border overlay is rendered entirely by Blizzard and has some visual quirks that cannot be fixed:

%sOrange borders%s will appear for boss debuffs that are %snot dispellable%s. Only dispellable debuffs show the standard coloured border.

Floating %sstack count text%s may appear on the frame, separate from the icon.

The overlay is not a perfect solution and may look rough in some encounters. Enable at your own risk.]=] ] = [=[La superposición de borde del marco es renderizada completamente por Blizzard y tiene algunas peculiaridades visuales que no se pueden corregir: 

%sBordes naranjas%s aparecerán para los perjuicios de jefe que %sno se pueden disipar%s. Solo los perjuicios disipables muestran el borde de color estándar.

El %stexto flotante del contador de acumulaciones%s puede aparecer en el marco, separado del icono.

La superposición no es una solución perfecta y puede verse mal en algunos encuentros. Actívala bajo tu propia responsabilidad.]=]
L[ [=[The frame border overlay is rendered entirely by Blizzard and has some visual quirks that cannot be fixed:

%sOrange borders%s will appear for boss debuffs that are %snot dispellable%s. Only dispellable debuffs show the standard coloured border.

Floating %sstack count text%s may appear on the frame, separate from the icon.

The overlay is not a perfect solution and may look rough in some encounters. Enable at your own risk.]=] ] = [=[La superposición de borde del marco es renderizada completamente por Blizzard y tiene algunas peculiaridades visuales que no se pueden corregir: 

%sBordes naranjas%s aparecerán para los perjuicios de jefe que %sno se pueden disipar%s. Solo los perjuicios disipables muestran el borde de color estándar.

El %stexto flotante del contador de acumulaciones%s puede aparecer en el marco, separado del icono.

La superposición no es una solución perfecta y puede verse mal en algunos encuentros. Actívala bajo tu propia responsabilidad.]=]
L["The frame position is overridden in this layout."] = "La posición del marco está sobrescrita en este diseño."
--[[Translation missing --]]
--[[ L["The game applies this limit to each category separately. Your filters use %d categories, so up to %d debuffs can show at once."] = "The game applies this limit to each category separately. Your filters use %d categories, so up to %d debuffs can show at once."--]] 
--[[Translation missing --]]
--[[ L["The innermost ring is at the top."] = "The innermost ring is at the top."--]] 
--[[Translation missing --]]
--[[ L["The list starts with only the textures made for this layer. Tick to choose from every bar texture you have, including other addons'."] = "The list starts with only the textures made for this layer. Tick to choose from every bar texture you have, including other addons'."--]] 
--[[Translation missing --]]
--[[ L["The lower piece, under the frame. Off on Boss frames, where each boss's cast bar sits under it."] = "The lower piece, under the frame. Off on Boss frames, where each boss's cast bar sits under it."--]] 
L[ [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=] ] = [=[El nuevo perfil cambia qué sistemas de marcos están activados. Se requiere recargar la interfaz para aplicarlo.

¿Recargar ahora?]=]
L[ [=[The new profile changes which frame modes are enabled. A UI reload is required to apply this.

Reload now?]=] ] = [=[El nuevo perfil cambia qué sistemas de marcos están activados. Se requiere recargar la interfaz para aplicarlo. 

¿Recargar ahora?]=]
L["The one-line greeting printed to chat when you log in. Takes effect at your next login."] = "El saludo de una línea que se imprime en el chat al iniciar sesión. Surte efecto en tu próximo inicio de sesión."
--[[Translation missing --]]
--[[ L["The Party and Raid Aura Designer and Text Designer setups"] = "The Party and Raid Aura Designer and Text Designer setups"--]] 
--[[Translation missing --]]
--[[ L["The preview frames are still showing."] = "The preview frames are still showing."--]] 
--[[Translation missing --]]
--[[ L["The profiler hook is on"] = "The profiler hook is on"--]] 
--[[Translation missing --]]
--[[ L["The rings, and which side each bar sits on."] = "The rings, and which side each bar sits on."--]] 
L["The same frame changes, driven by a whole filter"] = "Los mismos cambios de marco, impulsados por un filtro completo"
--[[Translation missing --]]
--[[ L["The same picture on everyone worth infusing."] = "The same picture on everyone worth infusing."--]] 
--[[Translation missing --]]
--[[ L["The setting is shared. Editing it on either frame changes both."] = "The setting is shared. Editing it on either frame changes both."--]] 
L["The shape each line of frames takes. Rows run left to right, Columns run top to bottom."] = "La forma que adopta cada línea de marcos. Las filas van de izquierda a derecha; las columnas, de arriba abajo."
--[[Translation missing --]]
--[[ L[ [=[The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.

The 'Groups Before Wrap' setting below counts the GROUPS, not the players.]=] ] = [=[The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.

The 'Groups Before Wrap' setting below counts the GROUPS, not the players.]=]--]] 
L[ [=[The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.

The 'Groups Before Wrap' setting below counts the GROUPS, not the players.]=] ] = "La forma que adopta cada grupo de banda. \"Columnas\" coloca a los cinco jugadores hacia abajo y distribuye los grupos horizontalmente; \"Filas\" los coloca de lado y distribuye los grupos hacia abajo. El ajuste \"grupos antes de ajustar\" que aparece más abajo cuenta los GRUPOS, no los jugadores."
L["The spell's own artwork"] = "El arte propio del hechizo"
L["The Targeted List is a party-only feature, so it does nothing in raid mode."] = "La lista de dirigidos es una función exclusiva de grupo, por lo que no hace nada en modo banda."
--[[Translation missing --]]
--[[ L["The Text Designer template, fonts and colours."] = "The Text Designer template, fonts and colours."--]] 
--[[Translation missing --]]
--[[ L["The Unit Frames and Unit Frames (Small) text templates are rebuilt, so edits to them are lost"] = "The Unit Frames and Unit Frames (Small) text templates are rebuilt, so edits to them are lost"--]] 
--[[Translation missing --]]
--[[ L["Their cooldown"] = "Their cooldown"--]] 
L["Theme Color:"] = "Color del tema:"
L["These categories are Blizzard's and cannot be edited."] = "Estas categorías son de Blizzard y no se pueden editar."
L["These defaults apply to all text elements that haven't been individually customized."] = "Estos valores predeterminados se aplican a todos los elementos de texto que no hayan sido personalizados individualmente."
L["These effects open with a one-off burst before settling into their loop. Turn this on to skip the burst and go straight to the loop."] = "Estos efectos comienzan con una ráfaga inicial antes de asentarse en su bucle. Activa esto para omitir la ráfaga e ir directo al bucle."
--[[Translation missing --]]
--[[ L["These frames are anchored to another frame, so dragging opens DandersMover instead."] = "These frames are anchored to another frame, so dragging opens DandersMover instead."--]] 
--[[Translation missing --]]
--[[ L["These go back to their defaults:"] = "These go back to their defaults:"--]] 
L["These indicators trigger no matter who casts the buff."] = "Estos indicadores se activan sin importar quién lance el beneficio."
L["These settings apply when using 'Shadow' outline style. Use larger offsets for more dramatic shadows."] = "Estos ajustes se aplican al usar el estilo de contorno \"Sombra\". Utiliza desplazamientos mayores para obtener sombras más pronunciadas."
--[[Translation missing --]]
--[[ L["These usually differ between the two frames. You can still link them."] = "These usually differ between the two frames. You can still link them."--]] 
--[[Translation missing --]]
--[[ L["They show alongside DandersFrames. Hiding them takes a UI reload."] = "They show alongside DandersFrames. Hiding them takes a UI reload."--]] 
L["Thick"] = "Grueso"
L["Thick Outline"] = "Contorno grueso"
L["Thickness"] = "Grosor"
--[[Translation missing --]]
--[[ L["Thickness, colour, glow."] = "Thickness, colour, glow."--]] 
L["Thin"] = "Fino"
L["This allows normal clicking on unit frames to select targets while traveling."] = "Esto permite hacer clic normalmente en los marcos de unidad para seleccionar objetivos mientras viajas."
--[[Translation missing --]]
--[[ L["This aura has no refresh window, so a pandemic highlight would never appear. Use Expiration to warn when it is about to run out."] = "This aura has no refresh window, so a pandemic highlight would never appear. Use Expiration to warn when it is about to run out."--]] 
L["This aura's border always shows. Priority still applies to its other effects."] = "El borde de esta aura siempre se muestra. La prioridad sigue aplicándose a sus otros efectos."
L["This Battle.net friend could not be matched after an update. Remove this rule and add them again."] = "Este amigo de Battle.net no pudo vincularse tras una actualización. Elimina esta regla y vuelve a añadirla."
L["This built-in filter has been changed from its defaults."] = "Este filtro integrado se ha modificado respecto a sus valores predeterminados."
--[[Translation missing --]]
--[[ L["This cannot be undone."] = "This cannot be undone."--]] 
L["This category can fill the log very quickly, burying the entries you are looking for."] = "Esta categoría puede llenar el registro muy rápido, enterrando las entradas que buscas."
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

Would you like to set up this feature now?]=] ] = [=[Esta característica añade un borde alrededor de todo el marco de la unidad cuando las auras privadas de perjuicio de jefe están activas.

Importante: El borde aparecerá para TODOS los perjuicios de jefe, no solo para los que se pueden disipar. Los perjuicios que no se pueden disipar muestran un borde sólido.

La apariencia del borde la controla Blizzard y no se puede personalizar; solo se puede ajustar el tamaño.

¿Te gustaría configurar esta función ahora?]=]
L[ [=[This feature adds a border around the entire unit frame when private aura boss debuffs are active.

Important: The border will appear for ALL boss debuffs, not just dispellable ones. Non-dispellable debuffs show a solid border.

The appearance of the border is controlled by Blizzard and cannot be customised — only the size can be adjusted.

Would you like to set up this feature now?]=] ] = [=[Esta característica añade un borde alrededor de todo el marco de la unidad cuando las auras privadas de perjuicio de jefe están activas.

Importante: El borde aparecerá para TODOS los perjuicios de jefe, no solo para los que se pueden disipar. Los perjuicios que no se pueden disipar muestran un borde sólido.

La apariencia del borde la controla Blizzard y no se puede personalizar; solo se puede ajustar el tamaño.

¿Te gustaría configurar esta función ahora?]=]
L["This filter is empty."] = "Este filtro está vacío."
L["This filter was exported by a newer version of DandersFrames."] = "Este filtro fue exportado por una versión más reciente de DandersFrames."
L["This game build does not support refresh-window highlights."] = "Esta compilación del juego no admite resaltados de ventana de renovación."
--[[Translation missing --]]
--[[ L["This icon only. It can show less than the Triggers tab watches, never more."] = "This icon only. It can show less than the Triggers tab watches, never more."--]] 
L["This includes druid flight form, but not ground mounts."] = "Esto incluye la forma de vuelo de druida, pero no las monturas terrestres."
L["This is a curated list selected by Blizzard. Additional spells cannot be added as these are the only spells Blizzard has allowed. If more are permitted in the future, they will be added to this list."] = "Esta es una lista seleccionada por Blizzard. No se pueden añadir más hechizos ya que son los únicos permitidos. Si se permiten más en el futuro, se añadirán a esta lista."
L["This is a World of Warcraft client limitation, not an addon bug."] = "Esta es una limitación del cliente de World of Warcraft, no un error del addon."
--[[Translation missing --]]
--[[ L["This layout changes the order. Use the reset button to go back to your global order."] = "This layout changes the order. Use the reset button to go back to your global order."--]] 
--[[Translation missing --]]
--[[ L["This layout moves the frames."] = "This layout moves the frames."--]] 
--[[Translation missing --]]
--[[ L["This layout: %s"] = "This layout: %s"--]] 
--[[Translation missing --]]
--[[ L["This list can't be built during combat."] = "This list can't be built during combat."--]] 
L["This only changes who controls names on DandersFrames frames - you can change it later in Nicknames settings."] = "Esto solo cambia quién controla los nombres en los marcos de DandersFrames - puedes cambiarlo más tarde en la configuración de Apodos."
L["this option"] = "esta opción"
L["This overlay is rendered by Blizzard and has limited customisation. It is separate from the DandersFrames overlay above."] = "Esta superposición esta generada por Blizzard y tiene opciones de personalización limitadas. Esta separada de la superposición de DandersFrames situada encima."
L["This page designs %s — lists of the buffs you want to see. Change what is in our built-in ones, or build your own. Then pick the ones you want on the %s, the %s, or in %s. %s are Blizzard's — they can't be edited, and you pick those on the %s page."] = "Esta página diseña %s — listas de los beneficios que quieres ver. Cambia lo que hay en los integrados o crea los tuyos propios. Después elige los que quieras en %s, %s o %s. %s son de Blizzard — no se pueden editar y se seleccionan en la página %s."
L["This page has an overridden setting."] = "Esta página tiene un ajuste sobrescrito."
--[[Translation missing --]]
--[[ L["This page has settings the layout changes."] = "This page has settings the layout changes."--]] 
--[[Translation missing --]]
--[[ L["This part has nothing to place, so only its size and style can be linked."] = "This part has nothing to place, so only its size and style can be linked."--]] 
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[Perfil creado para %s%s%s. 
Algunos atajos podrían no funcionar con %s%s%s]=]
L[ [=[This profile was created for %s%s%s.
Some bindings may not be compatible with %s%s%s.]=] ] = [=[Perfil creado para %s%s%s. 
Algunos atajos podrían no funcionar con %s%s%s]=]
L["This setting differs from the global profile value. Click the reset button to revert."] = "Este ajuste difiere del valor del perfil global. Haz clic en el botón de reinicio para restaurarlo."
L["This setting is being overridden by the active auto layout profile. To change it, edit the profile in the Auto Layouts tab."] = "Este ajuste está siendo sobrescrito por el perfil activo de diseño automático. Para cambiarlo, edita el perfil en la pestaña de diseños automáticos."
L["This spell has %d spell IDs. Click to choose which ones to track."] = "Este hechizo tiene %d identificadores de hechizo. Haz clic para elegir cuáles rastrear."
L["This step automatically shows a review of all the user's answers. It's always the last step."] = "Este paso muestra automáticamente un resumen de todas las respuestas del usuario. Siempre es el último paso."
L["This warning will not appear again after confirming."] = "Esta advertencia no volverá a mostrarse después de confirmarla."
L["This will capture %s everywhere — even away from the frames — and replace its current action:"] = "Esto capturará %s en todas partes — incluso lejos de los marcos — y reemplazará su acción actual:"
L["This will clear all of your custom blacklist toggles."] = "Esto borrará todas tus opciones personalizadas de la lista negra."
--[[Translation missing --]]
--[[ L["Thorns (Druid)"] = "Thorns (Druid)"--]] 
--[[Translation missing --]]
--[[ L["Thorns on Tanks Only"] = "Thorns on Tanks Only"--]] 
--[[Translation missing --]]
--[[ L["Threat"] = "Threat"--]] 
L["Threat %"] = "% de amenaza"
L["Threat & Range"] = "Amenaza y alcance"
L["Threat Colors"] = "Colores de amenaza"
L["Threat on Current Target"] = "Amenaza en el objetivo actual"
L["Threshold Mode"] = "Modo de umbral"
--[[Translation missing --]]
--[[ L["Threshold Unit"] = "Threshold Unit"--]] 
L["Tier Set Auras"] = "Auras de conjuntos de nivel («tier»)"
--[[Translation missing --]]
--[[ L["Tile"] = "Tile"--]] 
--[[Translation missing --]]
--[[ L["Tile Size"] = "Tile Size"--]] 
L["Time Remaining"] = "Tiempo restante"
L["Timer"] = "Temporizador"
--[[Translation missing --]]
--[[ L["Timer Color"] = "Timer Color"--]] 
--[[Translation missing --]]
--[[ L["Timer Offset X"] = "Timer Offset X"--]] 
--[[Translation missing --]]
--[[ L["Timer Offset Y"] = "Timer Offset Y"--]] 
L["Timer Text"] = "Texto del temporizador"
L["Timing"] = "Temporización"
L["Tint"] = "Tinte"
L["Tint Color"] = "Color del tinte"
L["Tint Entire Bar"] = "Tinte en toda la barra"
L["Tint Opacity"] = "Opacidad del tinte"
L["Tip"] = "Consejo"
L["Tip: Check 'Create New Profile' to import without affecting your current settings."] = "Consejo: marca 'Crear nuevo perfil' para importar sin afectar tu configuración actual."
L["Tip: for the crispest result at this resolution, set your UI Scale to %.4f — type /console UIScale %.4f to apply it (it may be below the in-game slider's minimum)."] = "Consejo: para obtener el resultado más nítido con esta resolución, configura tu escala de interfaz a %.4f; escribe /console UIScale %.4f para aplicarla (puede estar por debajo del mínimo del control deslizante del juego)."
L["To blacklist specific auras, see the Aura Blacklist tab."] = "Para bloquear auras específicas, consulta la pestaña de lista negra de auras."
--[[Translation missing --]]
--[[ L["To change this, edit the layout in Auto Layouts."] = "To change this, edit the layout in Auto Layouts."--]] 
L[ [=[to customise
this profile's settings]=] ] = "para personalizar la configuración de este perfil"
L[ [=[to customise
this profile's settings]=] ] = "para personalizar la configuración de este perfil"
L["To fix the ElvUI compatibility issue:"] = "Para solucionar el problema de compatibilidad de ElvUI:"
--[[Translation missing --]]
--[[ L["To keep a copy, export it first: %s > %s."] = "To keep a copy, export it first: %s > %s."--]] 
L["To reposition: Unlock frames (/df unlock) and drag the mover."] = "Para reposicionarlo: Desbloquea los marcos (/df unlock) y arrastra el elemento."
L["Toggle Solo Mode"] = "Activar/desactivar el modo individual"
L["Toggle Test Mode"] = "Activar/desactivar el modo de prueba"
L["toggle the test mode panel"] = "activar/desactivar el panel de modo de prueba"
--[[Translation missing --]]
--[[ L["toggle the unit frames test mode panel"] = "toggle the unit frames test mode panel"--]] 
L["Too many combinations (%d). Simplify the conditions."] = "Demasiadas combinaciones (%d). Simplifica las condiciones."
L["Too many to show here."] = "Demasiadas para mostrarlas aquí."
L["Tooltips"] = "Descrip. emergentes"
L["Top"] = "Arriba"
L["Top Center"] = "Centro superior"
L["Top Edge"] = "Borde superior"
L["Top Left"] = "Arriba a la izquierda"
L["Top Right"] = "Arriba a la derecha"
L["Top to Bottom"] = "De arriba hacia abajo"
--[[Translation missing --]]
--[[ L["TOT"] = "TOT"--]] 
--[[Translation missing --]]
--[[ L["ToT"] = "ToT"--]] 
L["Total:"] = "Total:"
L["Tracing is in the debug console - enable the COLORPICKER category."] = "El rastreo está en la consola de depuración: activa la categoría COLORPICKER."
L["Track Highest Duration"] = "Rastrear duración más larga"
L["Track Lowest Duration"] = "Rastrear duración más corta"
L["Tracked IDs"] = "Identificadores rastreados"
L["Tracking %d auras."] = "Rastreando %d auras."
L["Tracking every buff."] = "Rastreando todos los beneficios."
L["Trigger"] = "Disparador"
L["Trigger Mode"] = "Modo de disparador"
L["TRIGGERED BY"] = "DISPARADO POR"
--[[Translation missing --]]
--[[ L["Triggers"] = "Triggers"--]] 
L["Trims the matched size on every side. Use it to clear an Aura Designer border indicator, which the frame's own border inset does not know about. Negative values push the bar back out past the health bar's edge."] = "Recorta el tamaño coincidente por cada lado. Úsalo para despejar un indicador de borde del diseñador de auras, del que el margen de borde propio del marco no tiene conocimiento. Los valores negativos empujan la barra hacia afuera, más allá del borde de la barra de salud."
--[[Translation missing --]]
--[[ L["Trinkets"] = "Trinkets"--]] 
L["Trinkets & Items"] = "Abalorios y objetos"
L["Truncate Mode"] = "Modo de truncado"
L["Truncation"] = "Truncamiento"
--[[Translation missing --]]
--[[ L["Tube"] = "Tube"--]] 
L["Turn it on only while reproducing the bug it relates to."] = "Actívalo solamente mientras reproduces un error relacionado."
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
L["Turn on Others Only for an effect to ignore your own casts."] = "Activa solamente los otros para que un efecto ignore tus propios lanzamientos."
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
L["Turns every category on except the noisy ones, which log many lines per frame during layout and sorting."] = "Activa todas las categorías excepto las ruidosas, que registran muchas líneas por fotograma durante el diseño y la ordenación."
--[[Translation missing --]]
--[[ L["Two click-casting addons on the same frames fight over every click."] = "Two click-casting addons on the same frames fight over every click."--]] 
L["Type"] = "Tipo"
L["Type /dfarena again to disable"] = "Escribe /dfarena de nuevo para desactivar"
L["Type:"] = "Tipo:"
L["UI Scale:"] = "Escala de la IU:"
L["Unbind"] = "Desasignar"
L["Uncategorised Buffs"] = "Beneficios sin categorizar"
L["Unchecked categories are not logged at all. Disable noisy categories before reproducing a bug to keep the buffer focused."] = "Las categorías desmarcadas no se registran en absoluto. Desactiva categorías ruidosas antes de reproducir un fallo para mantener el registro enfocado."
L["under %d%%"] = "por debajo del %d%%"
--[[Translation missing --]]
--[[ L["Under %dm"] = "Under %dm"--]] 
--[[Translation missing --]]
--[[ L["Under %ds"] = "Under %ds"--]] 
L["under %ds"] = "por debajo de %ds"
--[[Translation missing --]]
--[[ L["Undid: %s"] = "Undid: %s"--]] 
--[[Translation missing --]]
--[[ L["Undo"] = "Undo"--]] 
L["Uninterruptible Color"] = "Color no interrumpible"
--[[Translation missing --]]
--[[ L["Unit Colors"] = "Unit Colors"--]] 
L["Unit Frame"] = "Marco de unidad"
L["Unit Frame Sorting"] = "Ordenar marcos de unidades"
--[[Translation missing --]]
--[[ L["Unit Frames"] = "Unit Frames"--]] 
--[[Translation missing --]]
--[[ L["Unit Frames handles the Blizzard player frame."] = "Unit Frames handles the Blizzard player frame."--]] 
--[[Translation missing --]]
--[[ L["Unit Frames is not loaded."] = "Unit Frames is not loaded."--]] 
--[[Translation missing --]]
--[[ L["Unit Icons"] = "Unit Icons"--]] 
L["Unit Selection"] = "Selección de unidad"
--[[Translation missing --]]
--[[ L["Unit State"] = "Unit State"--]] 
L["Units"] = "Unidades"
L["Units + %"] = "Unidades + %"
L["Units at or above this health percent are faded."] = "Las unidades que alcancen o superen este porcentaje de salud se muestran atenuadas."
L["Units Per Column"] = "Unidades por columna"
L["Units Per Row"] = "Unidades por fila"
L["Unknown"] = "Desconocido"
L["Unknown error"] = "Error desconocido"
L["unknown error"] = "error desconocido"
L["unknown ID"] = "Identificador desconocido"
L["Unknown Item"] = "Objeto desconocido"
L["Unknown Spell"] = "Hechizo desconocido"
--[[Translation missing --]]
--[[ L["Unlink"] = "Unlink"--]] 
--[[Translation missing --]]
--[[ L[ [=[Unlink %s and %s?

Both keep their settings as they are now. They just stop changing together.]=] ] = [=[Unlink %s and %s?

Both keep their settings as they are now. They just stop changing together.]=]--]] 
L["Unlock"] = "Desbloquear"
L["Unlock Frames"] = "Desbloquear marcos"
L["Unlock this layout's frames to drag them. Changes save to this layout."] = "Desbloquea los marcos de este diseño para arrastrarlos. Los cambios se guardan en este diseño."
L["Unlock to Move"] = "Desbloquear para mover"
L["Unnamed"] = "Sin nombre"
L["Unsupported Game Version"] = "Versión del juego no compatible"
--[[Translation missing --]]
--[[ L["Untick a class to stop watching its cooldowns."] = "Untick a class to stop watching its cooldowns."--]] 
--[[Translation missing --]]
--[[ L["Untick Always to choose conditions. Any ticked condition shows the frame."] = "Untick Always to choose conditions. Any ticked condition shows the frame."--]] 
L["Up"] = "Arriba"
--[[Translation missing --]]
--[[ L["Update available"] = "Update available"--]] 
L["Updated %d macro(s)."] = "Se actualizaron %d macro(s)."
--[[Translation missing --]]
--[[ L["Updates"] = "Updates"--]] 
L["Updates instantly, including in combat and Mythic+. Each tracked buff that is missing shows its own icon."] = "Se actualiza al instante, incluso en combate y en míticas+. Cada beneficio rastreado que falte muestra su propio icono."
L["Usage: /df clearoverride <key|prefix|all>  (see /df debug overrides for keys)"] = "Uso: /df clearoverride <key|prefix|all> (ver /df debug overrides para claves)"
L["Usage: /df clearoverride <key|prefix|all>  (see /df overrides for keys)"] = "Uso: /df clearoverride <key|prefix|all> (ver /df overrides para claves)"
L["Use "] = "Usa "
L["Use"] = "Usar"
L["USE"] = "USO"
L["Use %s"] = "Utilizar %s"
L["Use %s nicknames"] = "Usar apodos de %s"
L["Use /df debug overrides for the full list — active layout, or Edit one to inspect it."] = "Usa /df debug overrides para ver la lista completa — diseño activo, o editar uno para inspeccionarlo."
L["Use /df overrides for full details in chat"] = "Usa /df overrides para obtener todos los detalles en el chat."
L["Use /df overrides for the full list — active layout, or Edit one to inspect it."] = "Usa /df overrides para la lista completa — diseño activo, o edita uno para inspeccionarlo."
L["Use Class Color"] = "Utilizar color de clase"
L["Use Current (%s)"] = "Usar actual (%s)"
L["Use Current Value"] = "Usar valor actual"
L["Use Custom Colors"] = "Utilizar colores personalizados"
L["Use Custom Pip Color"] = "Usar color personalizado para los indicadores"
L["Use DandersFrames"] = "Utilizar DandersFrames"
L["Use DF Color Picker"] = "Utilizar el selector de color de DF"
L["Use DF Color Picker for All Addons"] = "Utilizar el sel. de color de DF para todos los addons"
L["Use Existing"] = "Usar existente"
L["Use FrameSort Addon"] = "Utilizar addon FrameSort"
L["Use Group-Based Layout"] = "Usar diseño basado en grupos"
L["Use In-Combat Fade In Instances"] = "Usar atenuación de combate en instancias"
L["Use recommended defaults"] = "Usar valores predeterminados recomendados"
L["Use Role Color"] = "Usar color de función"
L["Use Seconds Instead of Percent"] = "Usar segundos en vez de porcentaje"
L["Use the + button above to add your first element."] = "Usa el botón + de arriba para añadir tu primer elemento."
--[[Translation missing --]]
--[[ L["Use the reset button to go back to your global value."] = "Use the reset button to go back to your global value."--]] 
L["Used by: %s"] = "Utilizado por: %s"
L["Uses a single border per frame. Highest priority wins."] = "Usa un solo borde por marco. Prevalece el de mayor prioridad."
L["Uses cast tracking to identify spells WoW marks as secret. Only tracks your own casts."] = "Usa el seguimiento de lanzamientos para identificar hechizos que WoW marca como secretos. Solo rastrea tus propios lanzamientos."
L["Uses party frame settings/position"] = "Usa los ajustes/posición del marco de grupo"
L["Using highest duration trigger"] = "Usando el disparador de mayor duración"
L["Using lowest duration trigger"] = "Usando el disparador de menor duración"
L["Using spec default"] = "Utilizando el predeterminado de especialización"
L["Utility"] = "Utilidad"
L["v%s loaded. %s/df%s for settings, %s/df help%s for commands."] = "v%s cargado. %s/df%s para abrir la configuración, %s/df help%s para los comandos."
L["v%s loaded. Type %s/df%s for settings, %s/df resetgui%s if window is offscreen."] = "v%s cargado. Escribe %s/df%s para abrir la configuración, %s/df resetgui%s si la ventana está fuera de pantalla."
L["Valid range"] = "Rango válido"
L["Value:"] = "Valor:"
L["Vehicle"] = "Vehículo"
L["Vehicle Icon"] = "Icono de vehículo"
L["Vertical"] = "Vertical"
L["Vertical Spacing"] = "Espaciado vertical"
L["View Imported Macro"] = "Ver macro importada"
L["Visibility"] = "Visibilidad"
L["Volume"] = "Volumen"
L["Waiting for this player to accept the resurrection."] = "Esperando a que este jugador acepte la resurrección."
L["Warlock"] = "Brujo"
L["Warn About Untrackable Duplicates"] = "Avisar sobre duplicados imposibles de rastrear"
L["Warning"] = "Advertencia"
L["Warning Ping"] = "Marca de advertencia"
L["Warning Sign"] = "Señal de advertencia"
L["WARNING: This will permanently overwrite settings in your '"] = "ADVERTENCIA: esto sobrescribirá permanentemente la configuración de tu '"
L["Warnings + Errors"] = "Advertencias y errores"
L["Warrior"] = "Guerrero"
L["Watches whichever raid buff your own class provides, and follows you when you change character. Turn it off to pick the buffs to watch by hand below."] = "Vigila el beneficio de banda que proporciona tu propia clase, y te sigue cuando cambias de personaje. Desactívalo para elegir manualmente los beneficios que vigilar debajo."
L["Weight"] = "Peso"
--[[Translation missing --]]
--[[ L[ [=[What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.

Default: all groups stay centred together, so they shift sideways as the raid fills up.

Fixed: the first groups stay put, and extra groups appear to one side of them.]=] ] = [=[What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.

Default: all groups stay centred together, so they shift sideways as the raid fills up.

Fixed: the first groups stay put, and extra groups appear to one side of them.]=]--]] 
L[ [=[What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.

Default: all groups stay centred together, so they shift sideways as the raid fills up.

Fixed: the first groups stay put, and extra groups appear to one side of them.]=] ] = [=[Qué ocurre cuando tus grupos pasan a más de una fila. Requiere que el Anclaje de grupos esté en una posición central.

Predeterminado: todos los grupos permanecen centrados juntos, así que se desplazan lateralmente a medida que se llena la banda.

Fijo: los primeros grupos permanecen en su sitio y los grupos adicionales aparecen a un lado de ellos.]=]
L["What should '%s' do with this setting?"] = "¿Que debería hacer '%s' con este ajuste?"
--[[Translation missing --]]
--[[ L["What the tooltip attaches to. Aura tooltips are drawn by the game and can only attach to the icon or follow the cursor."] = "What the tooltip attaches to. Aura tooltips are drawn by the game and can only attach to the icon or follow the cursor."--]] 
L["What the tooltip attaches to. Game Default hands it back to Blizzard's own placement; Cursor follows the mouse; Unit Frame pins it to the frame you are hovering."] = "A qué se adjunta la descripción emergente. Predeterminado del juego la deja en la ubicación propia de Blizzard; Cursor sigue al mouse; Marco de unidad la fija al marco sobre el que pasas el cursor."
L["What to Export"] = "Qué exportar"
L["What to Import"] = "Qué importar"
--[[Translation missing --]]
--[[ L["What's new in %s"] = "What's new in %s"--]] 
L["When \"%s\" selected:"] = "Cuando se selecciona “%s”:"
--[[Translation missing --]]
--[[ L["When a group shows all of a category, groups further down the list leave it out. A group that narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras) does not, so its debuffs can also appear in later groups. Turn off to let every matching group show them."] = "When a group shows all of a category, groups further down the list leave it out. A group that narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras) does not, so its debuffs can also appear in later groups. Turn off to let every matching group show them."--]] 
L["When auto-detect is OFF, select which raid buffs to monitor manually."] = "Cuando la detección automática esta DESACTIVADA, selecciona manualmente qué beneficios de banda quieres comprobar."
L["When disabled: Click spell to open Binding Editor."] = "Cuando está desactivado: haz clic en el hechizo para abrir el editor de asignación de atajos."
L["When enabled, a new profile will be automatically"] = "Cuando está activado, un nuevo perfil será automaticamente"
--[[Translation missing --]]
--[[ L["When enabled, a spark at the end of the health bar shows when incoming heals would overheal."] = "When enabled, a spark at the end of the health bar shows when incoming heals would overheal."--]] 
L["When enabled, all pips use a single custom color instead of the class-specific default."] = "Cuando está activado, todos los indicadores usan un único color personalizado en lugar del color predeterminado de la clase."
L["When enabled, all role icons are shown outside of combat. The filters below only apply during combat."] = "Cuando está activado, todos los iconos de función se muestran fuera de combate. Los filtros a continuación solo se aplican durante el combate."
L["When enabled, click-casting a spell on a frame also makes that unit your target. Individual bindings can override this in the binding editor."] = "Cuando está activado, lanzar un hechizo con clic sobre un marco también convierte esa unidad en tu objetivo. Los atajos individuales pueden sobrescribir esto en el editor de atajos."
L["When enabled, click-casting bindings will be"] = "Cuando está activado, los atajos de lanzamiento por clic serán"
L["When enabled, click-casting bindings will be temporarily disabled while you are in a flying state."] = "Cuando está activado, los atajos de lanzamiento con clic se desactivarán temporalmente mientras estés volando."
L["When enabled, click-casting bindings will be temporarily disabled while you are mounted or in druid flight form."] = "Cuando está activado, los atajos de lanzamiento con clic se desactivarán temporalmente mientras estés en montura o en forma de vuelo de druida."
L["When enabled, Masque skins aura icons and borders. DF border settings will be disabled."] = "Cuando está activado, Masque modifica los iconos y bordes de auras. La configuración de bordes de DF se desactivará."
L["When enabled, shows incoming heals even if they would overheal."] = "Cuando está activado, muestra las sanaciones entrantes incluso si sanan en exceso."
L["When enabled, the group you are in will always be displayed first."] = "Cuando está activado, el grupo en el que te encuentras siempre se mostrará primero."
L["When enabled: Click spell, press key to bind instantly."] = "Cuando está activado: haz clic en el hechizo y pulsa una tecla para vincularlo al instante."
--[[Translation missing --]]
--[[ L["When it shows."] = "When it shows."--]] 
--[[Translation missing --]]
--[[ L["When My Buffs in the Aura Designer tracks a buff, your casts and other players' casts are limited separately, so up to %d buffs can show at once."] = "When My Buffs in the Aura Designer tracks a buff, your casts and other players' casts are limited separately, so up to %d buffs can show at once."--]] 
L["when switching to this spec"] = "al cambiar a esta especialización"
--[[Translation missing --]]
--[[ L["When the frame shows (combat, group, target)."] = "When the frame shows (combat, group, target)."--]] 
L["When this tooltip appears while you are in combat, independently of the out-of-combat setting. Set this to Never and no key will reveal it mid-fight. Press or release a Hold key while already hovering and the tooltip follows immediately."] = "Cuándo aparece esta descripción emergente mientras estás en combate, independientemente del ajuste fuera de combate. Selecciona \"Nunca\" para impedir que cualquier tecla la muestre durante el combate. Si mantienes pulsada o sueltas una tecla configurada como \"Mantener pulsado\" mientras ya tienes el cursor sobre el elemento, la descripción emergente lo seguirá inmediatamente."
L["When this tooltip appears while you are out of combat. Always shows it on hover; a Hold option requires that key; Never suppresses it."] = "Cuándo aparece esta descripción emergente mientras estás fuera de combate. \"Siempre\" la muestra al pasar el cursor; \"Mantener pulsado\" requiere mantener pulsada esa tecla; \"Nunca\" la oculta."
L["When using any spell binding on a dead target,"] = "Al usar cualquier atajo de hechizo sobre un objetivo muerto,"
L["When you enter matching content, the layout's overrides are applied on top of your global settings. If no layout matches, global settings are used as-is."] = "Al acceder a contenido coincidente, las modificaciones del diseño se aplican encima de la configuración global. Si ningún diseño coincide, se utiliza la configuración global tal cual."
--[[Translation missing --]]
--[[ L["Where incoming heals sit on the bar."] = "Where incoming heals sit on the bar."--]] 
--[[Translation missing --]]
--[[ L["Where it sits, offsets."] = "Where it sits, offsets."--]] 
--[[Translation missing --]]
--[[ L["Where its text and markers sit, left and right offsets."] = "Where its text and markers sit, left and right offsets."--]] 
--[[Translation missing --]]
--[[ L["Where the bar sits on the frame. Along a side (Placement), only the Anchor's part along that side counts, and only for a bar shorter than the side: left, centre or right on a top or bottom side; top, middle or bottom on a left or right side."] = "Where the bar sits on the frame. Along a side (Placement), only the Anchor's part along that side counts, and only for a bar shorter than the side: left, centre or right on a top or bottom side; top, middle or bottom on a left or right side."--]] 
L["Where the border colour comes from. Static uses the colour below; Class and Role read it from the unit, so the border tells you who you are looking at without reading the name."] = "De dónde procede el color del borde. Estático usa el color de abajo; clase y función lo obtienen de la unidad, por lo que el borde te indica a quién estás mirando sin tener que leer el nombre."
L["Where the coloured wash sits on the frame. Full covers the whole bar; the edge options leave the middle clear so you can still read health and text underneath."] = "Dónde se sitúa el tinte coloreado en el marco. Completo cubre toda la barra; las opciones de borde dejan el centro despejado para que puedas seguir leyendo la salud y el texto de debajo."
L["Where the dispel display sits against the other frame elements. Raise it to draw over absorbs and heal prediction, lower it to sit beneath them. Show On Current Health Only ignores this and always stays below them."] = "Posición de la superposición de disipación respecto a los demás elementos del marco. Súbela para dibujarla sobre las absorciones y la predicción de sanación, o bájala para colocarla debajo. Mostrar solamente en la salud actual ignora esto y siempre permanece debajo."
--[[Translation missing --]]
--[[ L["Where the shield sits on the bar."] = "Where the shield sits on the bar."--]] 
--[[Translation missing --]]
--[[ L["Where the tooltip opens."] = "Where the tooltip opens."--]] 
--[[Translation missing --]]
--[[ L["Where things sit on the frame: which side, which corner, offsets, and which way icons grow."] = "Where things sit on the frame: which side, which corner, offsets, and which way icons grow."--]] 
L["Where this applies"] = "Dónde se aplica esto"
--[[Translation missing --]]
--[[ L["WHERE?"] = "WHERE?"--]] 
--[[Translation missing --]]
--[[ L["whether click-casting is on, and the settings every click-casting profile shares"] = "whether click-casting is on, and the settings every click-casting profile shares"--]] 
--[[Translation missing --]]
--[[ L["whether Party and Raid are on, settings on the Global page, and designer presets saved under other names"] = "whether Party and Raid are on, settings on the Global page, and designer presets saved under other names"--]] 
--[[Translation missing --]]
--[[ L["whether Unit Frames is on, and text templates under other names"] = "whether Unit Frames is on, and text templates under other names"--]] 
L["Which audio channel alert sounds play on. Master keeps alerts audible even with Sound Effects or Music muted."] = "Canal de audio en el que se reproducen los sonidos de alerta. El canal General mantiene las alertas audibles incluso si los Efectos de sonido o la Música están silenciados."
L["Which aura data source would you like to use?"] = "¿Qué fuente de datos de auras te gustaría utilizar?"
--[[Translation missing --]]
--[[ L["WHICH AURA?"] = "WHICH AURA?"--]] 
--[[Translation missing --]]
--[[ L["Which buffs show (Player shows yours, Target shows all)."] = "Which buffs show (Player shows yours, Target shows all)."--]] 
L["Which corner of the frame area the groups start from, and which way they fill. The area is always sized for all eight groups, so the unused space falls on the opposite side."] = "Desde qué esquina del área de marcos comienzan los grupos y en qué dirección se rellenan. El área siempre tiene el tamaño de los ocho grupos, así que el espacio no usado queda en el lado opuesto."
--[[Translation missing --]]
--[[ L["Which debuffs show (Target shows enemy debuffs)."] = "Which debuffs show (Target shows enemy debuffs)."--]] 
--[[Translation missing --]]
--[[ L["Which debuffs the Dispellable row means."] = "Which debuffs the Dispellable row means."--]] 
--[[Translation missing --]]
--[[ L["Which edge it sits on, offsets."] = "Which edge it sits on, offsets."--]] 
L["Which end of a group its players fill from. A group with fewer than five players leaves its empty space at the opposite end."] = "Desde qué extremo de un grupo se rellenan sus jugadores. Un grupo con menos de cinco jugadores deja su espacio vacío en el extremo opuesto."
L["Which filters a display uses is per mode, so Party and Raid keep separate choices. A custom filter's spells are shared by every profile on the account."] = "Los filtros que utiliza una visualización se eligen por modo, por lo que grupo y banda mantienen selecciones independientes. Los hechizos de un filtro personalizado se comparten entre todos los perfiles de la cuenta."
L["Which filters a display uses is per mode, so Party and Raid keep separate choices. What a filter CONTAINS is not per mode: editing its spells changes both."] = "Los filtros que utiliza una visualización se eligen por modo, por lo que grupo y banda mantienen selecciones independientes. Lo que CONTIENE un filtro no depende del modo: editar sus hechizos cambia ambos."
--[[Translation missing --]]
--[[ L["Which icon?"] = "Which icon?"--]] 
L["Which incoming heals the bar shows: all sources, only yours, or only from others."] = "Qué sanaciones entrantes muestra la barra: todas, solo las tuyas o solo las de otros."
--[[Translation missing --]]
--[[ L["WHICH KIND OF GROUP?"] = "WHICH KIND OF GROUP?"--]] 
L["Which part of the element the text is pinned to. Offset X and Y then nudge it from there."] = "A qué parte del elemento se fija el texto. Los desplazamientos X e Y lo ajustan desde ahí."
--[[Translation missing --]]
--[[ L["Which point of the icon the tooltip hangs from. Under Cursor, it picks which side of the cursor the tooltip opens on."] = "Which point of the icon the tooltip hangs from. Under Cursor, it picks which side of the cursor the tooltip opens on."--]] 
L["Which point of the thing above the tooltip hangs from. Greyed out under Game Default, because Blizzard is placing it."] = "De qué punto del elemento situado encima cuelga la descripción emergente. Se desactiva con predeterminado del juego porque Blizzard se encarga de colocarla."
--[[Translation missing --]]
--[[ L["Which side each text sits on. Mirrored text is flipped when drawn; the Text Designer template itself is not changed."] = "Which side each text sits on. Mirrored text is flipped when drawn; the Text Designer template itself is not changed."--]] 
--[[Translation missing --]]
--[[ L["Which side of the frame it is on, offsets."] = "Which side of the frame it is on, offsets."--]] 
L["Which side of your party or raid frames the whole pet block sits on. Use the offsets below to nudge it from there."] = "En qué lado de tus marcos de grupo o banda se sitúa todo el bloque de mascotas. Usa los desplazamientos de abajo para ajustarlo desde ahí."
L["While editing, each setting shows its override status:"] = "Durante la edición, cada configuración muestra su estado de sobrescritura:"
L["While in a raid group you can only edit the active layout. Leave the raid group to edit other layouts."] = "Mientras estés en un grupo de banda solo puedes editar el diseño activo. Sal del grupo de banda para editar otros diseños."
L["White"] = "Blanco"
L["Whitelist buffs take priority for the expiring indicator."] = "Los beneficios de la lista blanca se priorizan en el indicador de expiración."
L["WHITELISTED"] = "EN LISTA BLANCA"
--[[Translation missing --]]
--[[ L["Who Cast It"] = "Who Cast It"--]] 
--[[Translation missing --]]
--[[ L["Who is worth casting Power Infusion on, and how that shows on the frame."] = "Who is worth casting Power Infusion on, and how that shows on the frame."--]] 
L["Whole Alpha Pulse"] = "Pulso de opacidad completo"
L["Width"] = "Anchura"
L["Width / Length"] = "Anchura / Largo"
--[[Translation missing --]]
--[[ L["Width, height, scale and frame fading."] = "Width, height, scale and frame fading."--]] 
--[[Translation missing --]]
--[[ L["Width, height, scale, spacing and border follow your Party or Raid frames — choose which below. Change any of them to override it for these frames; use the reset button beside an overridden setting to revert it. Auras are not affected: they come from the Aura Designer Template below, or from the group you are in when it is left on Inherit."] = "Width, height, scale, spacing and border follow your Party or Raid frames — choose which below. Change any of them to override it for these frames; use the reset button beside an overridden setting to revert it. Auras are not affected: they come from the Aura Designer Template below, or from the group you are in when it is left on Inherit."--]] 
L["Will auto-create on switch"] = "Crearán autom. al cambiar"
L["Will replace existing Mythic layout"] = "Reemplazará el diseño actual de Mítico"
L["Wipe"] = "Barrido"
L["Wizard"] = "Asistente"
L["Wizard '%s' saved!"] = "¡Asistente '%s' guardado!"
L["Wizard Builder"] = "Constructor de asistentes"
L["Wizard Details"] = "Detalles del asistente"
L["Wizard Name:"] = "Nombre del asistente:"
L["Works when hovering frames. Action bars work when not hovering."] = "Funciona al pasar el cursor sobre los marcos. Las barras de acción funcionan cuando no se pasa el cursor."
L["World bosses, outdoor raids (1-40)"] = "Jefes de mundo, bandas al aire libre (1-40)"
L[ [=[Would you like to keep standard buff icons alongside
Aura Designer, or let it fully replace them?]=] ] = "¿Prefieres mantener los iconos de beneficio estándar junto con el diseñador de auras, o que los reemplace por completo?"
L[ [=[Would you like to keep standard buff icons alongside
Aura Designer, or let it fully replace them?]=] ] = "¿Prefieres mantener los iconos de beneficio estándar junto con el diseñador de auras, o que los reemplace por completo?"
L["Would you like to set up your aura filters?"] = "¿Quieres configurar tus filtros de auras?"
L["WoW 12.0.5 removed addon access to Blizzard's party-frame aura data. The Blizzard source is no longer available; DandersFrames has switched to Direct API automatically."] = "WoW 12.0.5 eliminó el acceso de los addons a los datos de auras de los marcos de grupo de Blizzard. La fuente de Blizzard ya no está disponible; DandersFrames ha cambiado automáticamente a la API directa."
L["Wrap"] = "Ajuste"
L["Wrap Spacing"] = "Espaciado al ajustar"
L["X Color"] = "Color de la X"
L["X Mark"] = "Marca X"
L["X Position"] = "Posición X"
L["X Size"] = "Tamaño de la X"
L["Y Position"] = "Posición Y"
L["Yellow"] = "Amarillo"
L["Yellow=high, Orange=highest, Red=tanking."] = "Amarillo=alto, Naranja=máximo, Rojo=tanqueo."
L["Yes"] = "Sí"
L["Yes, set it up"] = "Sí, configúralo"
L["You already have a filter with that name. Name the imported filter:"] = "Ya tienes un filtro con ese nombre. Nombra el filtro importado:"
L["You already have a filter with these spells: \"%s\". Import a separate copy anyway?"] = "Ya tienes un filtro con estos hechizos: \"%s\". ¿Importar de todos modos una copia independiente?"
L["You are not in a guild."] = "No estás en una hermandad."
L["You can enable or disable the spells shown, but not add new ones. Create a custom filter to add your own."] = "Puedes activar o desactivar los hechizos mostrados, pero no añadir nuevos. Crea un filtro personalizado para añadir los tuyos."
L["You can re-enable this warning by typing: /df debug cc resetconflict"] = "Puedes reactivar esta advertencia escribiendo: /df debug cc resetconflict"
L["Your bindings were copied to this new profile. You can customize it in the Profiles tab."] = "Tus atajos se han copiado a este nuevo perfil. Puedes personalizarlos en la pestaña de perfiles."
--[[Translation missing --]]
--[[ L["Your click-casting bindings came from retail. They have been put aside because spells and ranks differ on WoW Forever, and come back if you use them on retail again."] = "Your click-casting bindings came from retail. They have been put aside because spells and ranks differ on WoW Forever, and come back if you use them on retail again."--]] 
--[[Translation missing --]]
--[[ L["Your click-casting bindings came from WoW Forever. They have been put aside because spells differ on retail, and come back if you use them on WoW Forever again."] = "Your click-casting bindings came from WoW Forever. They have been put aside because spells differ on retail, and come back if you use them on WoW Forever again."--]] 
--[[Translation missing --]]
--[[ L["Your modules"] = "Your modules"--]] 
L["Your nickname (broadcast)"] = "Tu apodo (difusión)"
L["YOUR PROFILES"] = "TUS PERFILES"
L["Your UI Scale is already pixel-perfect for this resolution."] = "Tu escala de interfaz ya es perfecta a nivel de píxel para esta resolución."
--[[Translation missing --]]
--[[ L["You're using %s. Running both may show two sets of frames, so turn one off."] = "You're using %s. Running both may show two sets of frames, so turn one off."--]] 
L["Z to A"] = "Z a la A"
L["Zoom Icon"] = "Escalar icono"

